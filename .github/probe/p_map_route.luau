local PART={map=true,route=true}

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
local all=buffer.tostring(E:DecompressBuffer(b85("D77#BpsH^l0MxYts?$|kRIrYQxDEWEe-*n^`bPcCCL}gHtW*SD+Rlr~;Rp2O!p$c)#RIC?B%>wJv#+>BNwj(qRrMvLxVV%;0spz&!iI=Mc6WC+h2C0h!t|%~r`nwk2WbVJ1)~KZY{DRm!7$pSIg^wU;<D9VOlulywhYF#Z|i5+TbW@MMcg7gq9lO}<Z7{OF@AmLycSoC-{#M<>u(694tU@K6A2}d_&`YmB$Or)N+Tu<lsYJ(L@kxUgqbu<854%7W4bVHP_^34t60S|gC!c@3D0AUmf5s*R?T9oYt^^bjLp=HzFM^z4I}T&w#(z|wQ$Du(wCaCmh_NWJMp!cM73*^vdXPgv`Z&_tj%h#*BE0-mWTC0f*${&>a@q1r940Z%OGIjgAogOLCyAxFaimUwbyxCdoScA$~0qb=U@H$vNWSuRHJkjwYct)9@2Yp{;Xj%YmBvAHA{9gO*Ndg)~Lo=+j~FDwqm=HHV>p)g!RoRre$oki)CLiI<bncee20zY1JBA{gd3h?yJ+<S*zGLcfQ=JuM;h{Z1wCd+xd8dbKN2eg%L_5NEpBa4lGb2QNlnegpvoPsf3aRN)<4nM17``vb0th_@GomX+$Xl115tBqag!B$At|l%PMwXq_z1n+bcw6(F++uPmS+=Z01@ml14Ey_76Y4uUQrEE!rcG_?U*#S+C8u+I+L76lN)nQWoNaog(Hev*6D%CB(H_oAT$Y)~xf@Hq#bUt8u2&R*N;JGv~ipV;a`5tm5o*RxQpK)1>86YAwy2$2$(zne^6DEL%&_f!9+VEZ_yxG+i)YGBQ&KhXw{C0|WKgW0>C2Bl&8nU}pXdYgX#{_czrh<Rz-;-k82M*S#evXFBt}EJX;{h5SBtFYUgqQrBx#Rhwy;PTD13G8k80FXAkb^i-mTg0E~lOfrq)*`h7t{=L4=HQcLn{(I|RTp!c2cI_r*itW{(Wmu+_@XgmPqqlWHu`-1gxTguX$@5GGYph+YEf~(1i{+wSM6~34&-Ogt5lN;_$j3RZ%fPd_kK*E{q4o}q-4`M?*H&qy#@ecCtav&j*Nwd9w~BwASF$(BZ@N+3JPw_)_s_=6VDH@gDB|N6(n)U{d4`#xn#k=#w(&Qjt_gjeG_r*p-+014GLcW;^3pTmyq*css6s9ha&fZ3sqWE6{I-yTi{8fBolU57d|N0SH^;-?*?bkwX77y&&PjpDV4${!364~?5x<Nr!RI8d^Ewr7A>ZrFQu`u`X~v?Ek8}=7`|RSY@toMi>HS*l;#svyuV%5mRl}<1Z5d?q^W*usVofc6s$FU`rqzyg57gJU^=Zxab*(vPTBfzGH`5y5i=`%g))Z0aOw%-1lFWD3$8RUS6nx)$-6l&aNhOBe26ofeO`Pk*2l4UFI8n`F3(+=Ftl51bnmApZmK<@EYSkEmL|R!WoXt~=xa!-+jXte7C^ApVh_gnYtF<|s(Ix4%IFa>rAzj#~Mm26i+}4RqjXk3GX?F3`oY^gs6t{H^>M8d2Ev?#qy)rv}_8+2B`}q2fLg}p*%^D6db#AIpcUN_IX?cqKLOrxVO<|v^iR8Y{^W1lS<VinzQKi{DQI6e*zeeTRaBfy6+{b0-b+!{y-<&l?rwV)bI2DEkjZY6bUbo0jr3neA4xF8F`|J+9m|~d<u4L_2Fih8+xnM3DzF=fB+Rf~(BKj4K1*0({y1Cv*UKBSk<UP*EP4}PeJ$&psBi`19eB3h3Pw2z!3?lbJzRC^zxZxdsgnu*4ST@IZc#D)2RdHU|v4lM{cAJNa@#EpfVOD!IhFsHOC?VOE$=f#Fn@nUiNs)WH$k#o_!X-lk<1ZRAFy2Cj2FGK-P{C+qWWIyO##;dKoX)|~_&n@FARhh*cHu^R{@FsRuXp3-3vs3|42?VtEoeXq2$XoQcTl|aQ(JSTI@gN9V0b#sQ@w9Q5LM%vk!NErWMGu6ph5~FD5)^L2vRVqkirV{03|pWfz4BA8Bc4qOlJ(k7Sqsx!?Hm`NT=bO{;gmIBv@etDOiC4O0=NF0uD+{kAji|O0b}Wf)togwd-}oHq$1}uFbU8JZY$8U@~ys=i55|`4TFH1E`?X0tJ+CfB{OVP;x<Oia-e!Oe|1ANdzSoN+p=)0ZJI4L<c2OC`~JrCKQxbD5ao8f>H-1DlmC0_007e@y=Ms*INvA+!l6W$bO5r=JR&r;&&nVl$|_m(9o!G;NIAc9tewl*pW;=^Z)bzyYiOr0CtP4<fQVcAoc?UxgQpg`T=&}#imT8)GT@{%0*XYe03GowBm}x$B?EA$FcGxPkFp;g!*dkty;UQ78sB+J+IUnc4_S*o0QOn>55^OMQD>`hCjpC%g~i!Yq2{m#@1Sz(&bELXrc24Rut3P|G%X4hTT?6Y0Y2R4J@opFU=S9;_HcBwsT)(%wC8_Zcj*4<Ud@ZDI!PiMK+pg(!;T$6FZTwrjS)F#g?JU^1+!%EN5LY3#B^IHdactjBl1*n`x#!R&D--IvLjbKa4(>YcVK>>W#%N%@>SJgUK+MmM;&ntu;TP{(akPN^{n#R<*_U2F}mdr#9rCje`@;={#@ycxN+;9h|`ZA$~@lvq3phaojei#ul+T-X7U-zR>0#*g5ER<I`{RA{)v6Y?0#}I&V`cb_1F5tn~4vH%r+<*WNUmX{}hj_P)ldy+W1FSZ4ZKotHK#R)`X!;E64X>lJ!hiM9_HskI2vYA41W;)t>uRfv;+LSFBH*-81j35T;m1H<g*q$nsVxNZ|^!i*U{*t_>!_Z=77B-gR<`JID{^b8&^gi*0Ux(^=84Hv&|ZsRs~jY*Lnio80pSCwUZ8;}oiGkGW*&r$*IEduO_JOfo##Ec41%4*w)`~rRn=Q*7I;>M(~Q$Cf!XlxD-L1;SMn~)MmE{c^)hlVkesgT<S2XY?rjgecZ*c=|B<YKj@)`Gal4)kog<?W?nv1~EqI|jJ##CaX#vsswq*E6zyt@wuhbQcYt!oa~b6zknxL|X=mit<+6L_C`fgJW_T-u4N*2C(nU44HHx3w*P2!q7&Dh>Kazx<!$HA;#V`rZ;&Kd<sLC|5XQ4$i0zea&Qo<+}q5n=iE9Qqlj5}bWlFb4O%9nkcSAs!D<Y*i6iT__TpT1j<Jh$94bIC@Kih8HX8(k36E7jwntuVk*i6&SWCrd3<D!yo2iz|1>=&9Ul-ZJ?jy2!I%BtmBbyM8X<i3I9`f;x#+-WUjvzLjNVlO#ws<|x^$eSi!`U9ov*s*w@6A@~YGSp`S?kPVjb&P`OUV<RrLCS?Xx*B3sA+d%)mE(KOLf**(^hMmVV!+n>x9H8Uu9uSIhC9iutx7i%CLn630n&(ni!6Xg->?IFQeMkSku?qS~Ur0YOlSzezqE4iK~gXmy9+^SgzZeVD~E+S(D<E=oZ1x=4JI>TCw%M)pXWhwbeAMT5DFbREjM|ueIpC7sXf0cKrB<i)<XUO2xn!*kX5I$kEt&TL?5QRJ$WNukjYDkMl5O=B#4(>WlAdJ29=8rd2M~6hbKjBa|qcbG;Lr*24DEI$N79t{29a)*G^cRO?QJ_>d(SHghpZs=uG-4Y5a$Ye*~^%NC4X*;jil_`!%02P&nodVL3K8n%|^6Dm+AP!geoTr0E@CS2gs5f~UjaYaVI0-#W$2mys#|7vebs=oTZhA&M?I={}D%#!7-V!>ESb=5LEk>x8-TI+?Z8o*U!STGigMMSGsGdsC(>zZs`Fw4alI%6lYf2r-PlyvhJV_<Z2bXZ+SN)Hc@PT0LX-_!Y!`mXaOeDfz6IhXvI;~cD?ZsZ)vWr?iwD>g|q@cOxC5Z~aU$SINI<_81^q!33QhB$_Mn+{`=g3?kW9{|Ne=xV9Pd3UhR>q@atHe$!U#tUiawBPDUnI8(}d7%!-*n8M14&i3mHq#7Enoiix$<~cIT;qb+4en_|{nB^eVDEi~!l(P|K=D7JkA+Z)*KL_rYF4qXq3yMw?_j_cY~1+9q*m&eTz-C5am7%QePP1}3>zLD|A8YiWuDd8Z6kGaTxEmPfuV}UI^Rk0T(x>EJS)axHRhhiUIcT4NkCUc00AZPV=d(C$jAsqfecV1(}?6DkMm_vyhF}G)P+nEtGCkn_4P|k+xB9yXgjmN^I}Y9Q+rzTi+YE0bzWPFrgLqYty<UXYgK>A?2?c1m01s}I@q^1o4UTOS!UU8P@|Z|Gf!DY%X_y;Up{`e?sCyrYdO=)T2+<Sx>Ri`E))=jD;Hm~`E?^o(+Qi0gmhA4K81i1C1`*Os1zQsLJKg3fmUe7>ib!q7quBimg~eAn^`=$5JWd*Xt2TAAZpYqV&@J+mkhdP#4l{9%y1Gzmg$Ygjmcpo>LG~M5%+uuP5<pdj9@m$eGx}oM`Y(e8wY_vAke3eW5?JX5C{YU^$ur4Wx(Z#+8gBmece(ay-^HlC?0~4pE;AKJ{>fPTS$TlApl`2@%S+7<X#<f$`hk-*6zZumBM{R*YQ*oY{@O$&^apJRvrgMu2Hh-Ox{L>nIjIb%S<qo;%6JhZ8O?5HW*4z38k^YJ^!hE8I)&|qd0w@_nOzdvI8l$nwT7VJ4lbq&|rcOdeY@_eV8FAl=P}#YcsyA7ilD#oTnzb_eI^-$i3z{9DQLyqM7yK0$(32MA=#wqwKO6m5{cGWNR>;7L#*Hi+LrDDo*$v_#Zj3lu*sfO6+_5(cT{tDRO|H1{E7ngbh@{10qZhcrXGA7@+fWAvbL=NZ1<9{vx(TXY@9nLGPii`RW_-h@%JbgAxcKknmtby*NJ>BM+IQPshxSq$WUt4yG9b5+x9nLZE@kgc1czC`}@ayl(?Ip(c9*@*y?tM<LDFLr&ry!i|3&hLNZFd}iFljazislFED=I2(EoEu#dHbz+==Kp+l+=yx1Ro$!I5PM9P>acaWg1H>qH9=MH&TjI%87Rcr{zRpxp6qNz^!9Tq-H#|CigJAG6c{J36^kH7TgLVhE2#~Bm-w1NpbHn=Z{}jICID$O&+vX{8qXL|CaZ(l3oLq;&M+wJ~>}p{#w)Mi<y_c>JVy~pzHh*)!bw>JEa?bf+e?IMwt5&r|z_BxDXMZETvpai+-~<AGaC!)aU`4VwsF9ZmKMgk2$Tdhx1oPn<BmX#vAqQV$ZuW=Q*jP!el`Z6GgsU}j6kBJde6|INB$}G7+T-SNG{5~PgnN=idN~@s6p6l%`$GW$WKM7s9|E|zi7Ein+9s+Es28iwW>aFtZ9II6b1kRNi2!gD0T3ssYL09puG<#VxAzy?5*&@)kKNaCI_{f38|3rx;W9=Vt?CWb`6bn|x{Wf^4qGFm!U3b9^}b-iT&DY36ymO}_I0*nA9-r_R%aQ>_I#WRw~*H;uDM>4jcc?@Z5?r@zhYqre)yM^Xie{Zdp&U!b~ay<F(ujdVvoi!O>uVZ*F`SW`4XJj49hewhI$9g*p8g;alU4?{-yRYi!YKrij?NMEo5LUm1-*$4O=oyGng!cFB!!YS1$MU4Hq$0)7nJ>SXQwX4w!H&_`<;iECvCCWvoTWGNnjlp!5M&YY80C%!Q&r355_!GOOL3X&AG&YK*JZ8fIy&H(#w{*kannYSr~#tg);!5~>8HQv@Xjs8BLN2>~TOF!}#{R;ePoxwKhd*XL=sdv~_i=HKT1t#x1CTDv{G=ARlXTSEb$0;KtkvOs==4>5$};+zx!sNaD4Iw84<imEgrF{DCPJggYI+#se3oM2xqu8ABsh^ot}&TVmVdz$9nB1TY|ofMg;B~FlF0tZSIBupHI;z>+&aKZ^AI2RPn5<{Dwk@PL-9XD%-9hY+lJnvOi9d>S^Wlla9wzJyO;%P5JC}H{wDW8g#95r22Cx>E>5W)z0^AL_-$k*m`QwLtM123#r*JXFUz--3u6erTdcfPYPNijwJ-MQc+oQ0jh7uVQ(bs5EQ+mMjDr0+oq`GSNCgunyS2_EcmazY>fOi3}`WkM(sPACBd4wR<XfCmx)p-)0Wz8ymK4u_}2Px#49%P1GdHp?)kfuaAnd)3ERTPp8FZMGQ04o+ERs7wnW_Q=PHUByY8$z&A&Nh1*v5C{bNzB|d5q|t+n6}(;+AMxD5LXk4$9L~urI~#BNN=Sacl%H<z5UfD#f(T$hi4%k!1cDT}K`N{FwjMIOv;g|uOFp0PT~5#z!F3?e$ZmkIXiAU>aPx0okYKg>Mq+683hW`rFVojM-Z-VKLU4Pd7g+?rT-&>BfEsuhbyO}1a+#j0vMO;CYD^y6vlu#Fa(mR_z;%8lbcfzkDss`ZH}_#m_KzFMmR43=WaD0Db3c*Qnlz<zUlVRypWe-$VcdHH+8}+pHps_)d<}hoUemi>GtAz7TL{O<=y;kbq3`N=TPMfudLb>YDC8wODoeq~kk>^`MQZcu9xEce>+qiMQxTf%yp<)zYP5;-g4azZ@)PPfp5bK$gKg#n7&JI63P|AqB`#Ct1S}}Q#^ix|X{{AU(sC^cTy3snXa)3s^gfk>1YSUWmOZAnUUlF3S`*4RyVqkGc1wpTv&4@z?OJ_``uucr8jaRy`WUL%snKXO7+)X9aT>>Q{5l7Jo*Fash24@tcjr{{w+`rywij&=zSMGN!Cqdf9zP7#;f9g(uzw*L8{dYJQ=2a2VPDuDINuTf-$Drdy1yVPZJpD8mM<@kh0#g5?7TMK*?3wqR|?%0`>E9U(k`lPVTBv~gft#gzLaf=tiJfFYs-;EHHD;H=qrD|EUw)#>aaCRhRupHY0Wmp4YD{7qHy+4KvL$J$?BhDDIyZ*dJ=~s;!rl|rMO9)7j68KBD?cLnIcIfGT9%Esy%v<I4Kn<;<cj4tFrp0+iKGSoE~2MPX+SPgLd&A9v+xwAwgSe3)c{q#|Mz}zQGW-BF3%r^^oU0-gz)Ifj}M|uxSxeG_W4rpm0w)50b|m`Hn5E(5fiahKJ5k@lEv-d8B^fLHh6#FDddislVtsn-?vtiw=_aq8~@j*~I@UrSl43qc0E-;^~hSk!z*}YFk`*;=C+8OyNsQ^kC_mYL69Xdhh^t9`W;`KHP?eNm)1>UW4oUw|zeQH|0KLb<r6@-f=ol6vOdC#s(KR4DQ2qHeqFMaev;^w@&xEiEG$AXnIwP&3iE!k93WPsae$~$=;xL^6$d+C7EP{T?QH?n<HZ*B&Gbiyfdp8lb+gwV@eJ9R&#2qJ$Bwi*J)ujIxXz16SW#guG$_7%@)NK17`@Fvz?c|AxqS3l&o4(f2D9+MWJMRTJ}y^DWt9Q@>F$BCKV_`BC<o>6JhDR@K8&smg3nHDY1G<J1Iuay4X_{(y_9Hl-+fey*V3jleq#zj-g^3VQea(t$rKyZINoL@zt_=v8UMQt5IDsYHdcfTQ~nk5z0djF7jne5fKrQjq@OW({&L|-^bTdUQ_ClJ2djc+#2Ug(y!aMa$dA*OKMNm$$dF)0i439lv3=KJ?qQ>000001mi#$Bp{Uv#ZviT*xU!yWsK4Y&ZLuA5`-a^G6p$g$iTn=00e*l06;f{oDP-I3Q*lTbVVw|wtB3g)L2m|{yUBL5C3F|ovt5YJnj>^&wX7)(O)uJ1merWunGmVv~&{v0JqDQJ4jpBvB%x@6{k*>W8JT+YwnO~4P*3HBHg~<<4d%5KF?V!8!nnH+YT`HZGlVSxaUv}A0tlq5gu2*i%RfAGxaU%3e4dv0^{Ke@qC0^{EWr%d@)x>s~(E}G#F|5uzVtbL@|@pegt#)%hzPRk~z%$s%**fy?|A{mX}f;__xN$+*M)Rn95Q@X?Z}B7N@-qF2si3lLMjwM66=f9cWS$0iYNT{5DQPlb-)rE?V0Ur+z;_nHjIs5M{3i;`4h;8y(a~p`VWKt+xRwo7?dmy!GFN@H-J7<PJ!;DhTuXGVYe6hb%^@13lhxub+&>e0i3vT`TP%eOhglS-?xejm$4Z47?36<;ogz2}zE_4Yvu)J)v}G6_Qlh(d|w`3+%}<2s+wu1K|ye)w})2w%j`y`6fu&hfYtsEcstsQt4s#acl>3vaYUr+zc7=3lOOv7MaJkoHjqB<HDQaP<P$Aeb=MZRILL;5Kz$85d#u7a_+N7eHuf50CWY^@=?s)ZMZ0+i&uZ|Gd<Z2y!>FSz<RKNp_eD9&+ylU6+a%n;h@y37fGh~`<PjLZw|ySL-k*W*!RsaPu0#NjrTz%>dkdE`#g^JYUVv{a%I%+CpcHz%G4VAxL`Mz8gO$9(U(hqn9c#31+<MP8+fw_YA3wZj#d=pS_UQ4Ip+bDwLSIpucajW%-(MH8}UAq%e<M;I1eyx?}dS*E{vh`xb=Z-aOcZ&sq5UPuy3E62(m4<D6f#e`4EX*HS}|Q<gY}X7=bbK-xBOMSo3gRYw~(iNqQkauIarGr1-g8M2>UKI!G&Ip(dQ3ZUsPEl`c%+R3OgxFLb3m8|TtUCgar(DAt%up%j6NVZSi%7%w9*+7#Te>gCGOJV$C81ZUHKgZ9HBIf3nfh?t`1wB7|nP1Q+wc$A>z^wy3KYD~D|+;l$;Ro%Oi{e|Asamy*>$C^VArzrh7+MhTf5s_gsJcgP?_#S_SNDN(T$RK02ica}XS3IR5ELCZNI&7YInRqM<1EI}#!6PD};84g;i?)^)H9A|d5j{8Z!buZ~QbyLWP<grV(ikP>rn7V5u7T62S74Qq6@)l{#q~<ANKU8hp-C>4K8?^=%F_{rGF8GAY{SbX{GJpua?IAKqJx(g0O+|;K0smZ@^ov%YnjUz=izy=ncjVWF}aCD9>{aEwlM-Ri$0Q$_EW29{hr&Bc3s6Rxrl+*sBdYtg!-EJA^4{c!C>I7`1A7Xm7GK6PN`|p+sPXVOqP*k%aZrQMI;+Wlmpckj%`}>+)GGiCJN9ejJh*iiAg>bIgSwf!BqmDI+$~9>7%G6x=OQ?eZw+yA2MmeUMtWX_~#?q+vs6;TFDi6OZyy(4ZU+f*s(|S&}4ZoCYNhpvpmLT9|O@x)x>y;SZO5>NdZ`qmnqbp-VDC!V~NX_Q{#T#odcOZx?XdWU^nkQFUUi1k7`q;l=qyKFk6&PU}lbQ+NW}B(M%o50&#kT{Z$tHqW}*z8P1{|(517el>VE;>a8i9+FWU<B~>qxfXEC;0}fh!wEST6paZ`QJ7G0!lmbf{%!kQ@gOG28lByx_rw~@fGs*FRFUqYdWpe8N9f-i=XcMKKF5W`kJfdJi>EC~#sX<Lss1KkeoYS5Q*FS@T-7p0`7r^~T;^1`t_hg}!ZN^VsO$5!ge{FLp$C6XyJPZ>9XS}KeKTzvqad*7m=+Pg1ViPc(&(3;nxk&AK<Q$L&{hY^Pl3a_JM@*qD5x~MCB@3>EDovF<J-8zPMAC^VL&;wf0WNZEkb#s}*G60_^{N`{A4)ByuK|U#xwjoKPpS$q_f4{=Zp^WpK@T_VmkqyW&etW8#TO9M!}HzE^{Y6nE!YBa$T!}EY@v(vv5gj%4D--X23elswhL@QP^8XY2Y^k+Xz(WgC~v}XK7JTGEHFy+TDQZP38;%&4Gy!~bwP>1)#m_G5g`GDHU}A;fIsaRNNt&>vaw^7Dym(Y6}xCK{mC_i=n39}3y#6y^q>4XDyW*R(t8zsNPQCkT?pEZ{f)cN-7Wz(FX~QN2%m>YoMzN;4H5=a1kmwvaSoz7P3mS~r(%GKlv0BixjEBv9~mmDUC}_{elxz@U1gNBe&KWkyNbat-TV6p8iaDXl`^I{9I9E3J-|3O+O}sF)+i<{fX^20qH>c(W{+bOSPvNC`u$6nDL|_E7F*md?AsF(Ng65Wz|#TN)dEoaOziq>;=0~^3*yN_HTLeFv|m#buXG-{J-Y{hlw#Y+Eo|yFfL3Byp;Yl5fXaJpw;|!!e5ktiU{#f1@_?(X9|ax7OnXmusYyb1>r6}A*EVakNnF=<Vc!l+`fL?>1F>Qt{EaG*A~uZZB&k^-RuxLosijiBMlC8WC3fsla&a~$fcZl*KsA`a`LG%a1Edd&D)FYMdG`SA0he5S28qc9mR@&auWgr924B*>jWX7W9~2HisMN^zPlR;qPdNNft+4Q$o4(B~GMUTA%O5=aBx;6z+$QCrEaSx!6FRQmAz&tzeEscDvp=h1<O{1dRt1O^osUDy74;pEIt0*~Kl3yoC%9s<z0Bl{CyB!XN0-NE#>#e9@mTXwd`Lv|@!AcW`KF7hVdqoyISzw*6naN3Xz1TlQ79V;L_Zug%~Pa;gf2;mlFTt~|GhB2{JjX@YkV$(@ZRa0mguqxJg)vs<S|2Y;Mn?6EINzFt#<U(#nQ4lMB|+)NYt16>qH=Gsn&Vah}hy$7mXNPOGPnz%;OB$OKidf%YMngx!sDNk;M4xow3X5Wct(D;~V+lfSj$R@ppL%(t(heW!LGbqAM!1p|`$cot;eII-p(GSLnXu`T=4c)EWwC*r~VR{d$mtIC>ChZM`SW;kw>1#7Bt&Hq(N6N|z^RH768~DUXz6Plw6fuBumW<tZWWvoW@}KdsKaDsLBA^^mgKhsBe2ub@Qnq%jSV!3QP3?6in-yF`VC=Ho{LUwUwu3BT3S=!Ghp*5Es_cJE9v6duJb`DhNNyM$4b`74;P@Wr&SIbCQY^Wz^2XQ3pAl5F>>ttqd)7RCQ%#T1zXBUsM21i1(duRX$PGk3eI;--Ifyz5j`Ln5Oz0X6!CT2w#LUl9A1m|4S7NHiH9siXqmW_aTL->&Ib+PGV-U*)~9E{C;qSyr|A_+B$-KjS+92|#|qpD1Sy^Pa|<*PYR#b1b1<ebR|FZX{kuyM#{XHHxHrMT;bCOD|F(I^m42z@{n`xNd8@E;<f)4R3v0q|U-@sfp|GjiVlvTKvjc>XGQH;d#W~U5>Y<c5myY#}ix!i9)zlB9<pD4_y)q#gCL6#2$|T39QWcDgpk1W$%i}+){<CQ>1kIY`rX^3Rq$SR9}<0ce4E_(6|#=MZ!vHl5Nl&0LDmq_W7_jv&uYDW)VfS=E*H^0IpoF_6XX`WIT$IZDuUbp}z%amipZ>f&~JhRiIi{7NP75@NcJ0z%9Jls4ELk=H9!Kt`f$9_33mvo7pQIu<UvhD&g(BnT#ebkd&fs>t+rMr&al(Hl*yT-4R}`@VLS>uPZT-1wGYGZxZG(Ty_(o*hWg;_|2v^#PeF+s=z8?ZXjsAb0&Ekj8KSYbo?_?5%tq0;#&f~KV1=kW8XN(TdsLfy(yc)bdHj*!4`3pAhj9)la9lX1HEbl<$l<o7sWXmzMi$EO$e$|d-djbWPq^l(3rGT{{}haSf^X9)VS}pslGwnoR3q~9c4ycPebi((4#`}t3d_a=gN33^)Gs7vW;dh9Y&P)t*Gv`-@ciw#Y-sOlFS9+bgcLk(@A`K6lBY&dw2k_!*G%J%*#OqYV2PB{;vWh_#Kw}Tv%Y2RN*oij%gjtKU7S6x!~?6$w!E@I%Z2}6u9FXjDckT@#`bg0#Z{<#Zqm~wE`&gve9+%N+ncW`K;*FH1vUYu)x`F`4u!+mfvO;rOXAq3B3@F<*bhNU8Cs+1Mi%Bc*qH^F6R<Vs4+gMpgo`uhLfdk`mUU6_5n?R9y$hdV;czH5c4VuT_-6mBMX<*Cx(}GN*Z}KHP2&D+l#2lt0T*DC-KsNPzpmmVO1%!=_;sPeB)KhnBQK<3?KnQ{lmJQUCY&Z2u<w44Q$hosFl<B1(UUZnp7d0!@#bKgUEf|Vy@w<ufn3A8dwG+mR5PGPKr&W2KxS}$R<iO`XfTATw9HdRYoI;S)}1zhml|G_z&nF+i$OublE4oFZ4lO9*&m;5aQwEr7EpBM;wjMf`-(w-W2fB24+!$GtLKwmP9@&XC1}$bpnw%sJxs6Ihh}OLDQ<V?MCRo2T2n}uvl!NS8K_O%Uj`CmNOl-N6P^9^EUP&bbJnceeq*yq46AJIsGw((Bz-{nin?z|NKYS%NGlP1gVg(+8TeCtDJ}yBpaZ?TIBpRi+;*Y8|*)+EpH?^?EsrXbpdfhZzSgIEQ6-rt^a#`*TH+;i<K^A@Y}DDQI6+LO?%;kIRI^qU*5V)MBuF+rRrTG5ZgC-CsrWs0Wx*@LED1eFLyxOUXnk`?ubE*U^f+woD4OIG-@Umb~L?Wf(RD8r5&RpB(zb`w8^GB@yKRVAIG02Hl1V#fn9Ku{A+9k0Tf#5QpE^Jj>eY=o%8pC1PFL=b2P17Xe0=swapb2y>J4W)J9V<;W_k1Dvy@n?L+>23OgMgLk5w1NDUVxqCF)PCS}#X|7M38CqHz+6cj)FHy>qD_ww0v_bo)lON5o!tt8qZ8wBp70J1XYiG&#_|LF~z$_Y=m+Od>6kXLxhWgr9eiqF|%AIoE!s<w_dAW+q@k^ZA$kSeb)8-45M;Ik5b?m6%}W~EaSc0!}VCkbHUG<<LY3#%!?y<`*58`ga5-U_PaPnz_GQ!UW$!AizIs2oyr)9J#q>q*JC!677$BwV`fWS4sjPgbD-==fa5Q@32H1(MX<Cg(L;n-F58ACZiT_<1i$TgZHUv78)CvZ%~vBLLJ`u1G*~CrKe#<Qxdn1)bm<M9J|ArNS?vG;vyKD<z$gwlzvS0DQ%y+j$J;IHOZ|Xqhr*Koqr#zMQE@D!$jLjr@YCLKH_<o58hb+}U19gIINc?i8U^2^+a1&_PFV;&fq&Q48{eU`hUs$~jITqlMfCGB9NAOj|%m#%E1P(y2>&2Z|V{C7MGMOTfY$wo~Sy&AxZvIdTZ=jwD_MN26PjU9<7HG~N4lEu=fW16+umBuzxMjt*xpqFgBWhO)#Re+bR4?t$Kj-P(-s0fDAQer1yfyxjQ|L;`DDNi9V8oARY;rmlE0_lGK0j^>U-C|Q;M3$Z*@b}xI9pB|N`75uo=t~DSyJIEn$UkJ)WBs3vCW%E|d$blUJJ=jPGdy&>IC;e-_QgW^cygB>DP(%#TQ<fu7`7Yt#-bH|pP(r89iu5I$lmNa$;R|S{`r5xK&gh<!3{g)8oWJBfgEUWYxn?|gIli^nstjvhvxJ6AOXGw1QMFN;Q~)oDJC|?A<9y&+{5kcg)J67=aLvX8`M^0JAT#htCK3Rw;&T-iJ?fLnJ$YOtN=G5+b>^);$KZEc3WPZYW_a=eVt{>q11Ym{`x#UVnu(!^>h-qL(OM<UJTgvlk@v+h$X`hEf?;G3Z*6X<&J|zl)e!9el-d64%#>*1^)d))wE%6~W+D>Am7?qzc3VSjw2V*lt5^*jR(^#~`I(Vx%kfy60yE`U_0epFSp+znLtrcwFe*~u1dHm@Tz4YtyoiQcV2e0xH|D-PwD?N9s%FN8BmUj%23&zafI7+V$~=O-{)@DoxnT~c10*(3d|PNrV`Ik_vD>?C99c0c>gKdGi3n3H^;=SLdxmzhcpidKwR$vp0U<rRiQ=<cF=u1H$N*xUJMRg*(i+yn-*8|ZS}o!^bY#Ecnotkot}yd#Dq%&NT|K;kF*Xu8`U61Zjs4x5Py7{7sAbTNSon~JG^ejwrC#GWixOY8B;4p-yqR?&y+$){T8AZh?Cjb=6d#zat#FuJN_TLtKqv5#QFjiEpo5G`I;^V6(|?ICrDzjUR{a&Fj^l#d#eF)d^_1!<r8jUVQpQ;}IXGnr?vvCcr^ERE*5dbM>{GGP)n!Nt)zHHWLKC0y!5gEr1l5gG1`k?NGTzU(U=gqxMpG}cl=@|_72?RWBc@8J%?t()PLD0z@r2=*ZT4AV`IH7uhu)uF7(`p)l6bsLgOHXEk(THUF?_8fi5D}(aDZoOE`150F99LBfNFgKbV^c{z?CFOV8wZ}tA$3JzFh9ni0orDE|e32L@NY^q?>bof9!lB2jv5BeHrIlL$IjV-sfFCnx@3IZ6R3!f-%MyG%U>NVB||<`R!I~ALSMcoWF^GLu1G~xjY{t)urzrw090gJz4MtCkvBGPZQssn-(_~!Q>~ZxL*)%AUJ<kB#|-C{J8yO<?ZGSTipu*^RC3sB)7b0=lCl6vWg5;lXN09b)s2SG$t1iw9Ic1)I|tvvj(aVuDbY3iOmZ+%xj_^&kX6LK%{9juPE;%jU$JqIFC-d>6v_ZDQ1}?i$|COvdI*`ll652bjw6KouZ8OP#Ffl%3)TtK3I$vVOS#ENyBfVjq}Psjz}PO??k6lK{Q1(lL|AkAk-aYd}m3iT@Fc5{V^Vag~e#gbVM|1?5wl{4Kn<3(WCG*#R9gn^T?L;<lbc(0jNF?Tis0=XJO^xUyhrY!mKP*$*(G*(PJ9H#0V1TorDKym~8ss;$VPs=+*khlYNsk$IDFyxKMb2G>CuKB{;&c5xm68317Cgd<;?VO5dSF3w+{3{^v-Z1A_;4l!1jh0^230iCm+`f8Aj_t*jRBJ;Mh!-cuqPy$_lxnHxQ|ckg#jo_{k8?FH_!KE}1Z?-GcQcM?0rBB)e_7kHfTU&84T{;UcU98kCj61I8N3K67)gUSj{Iall70-=e`2q34;WU|)`!)UOtnCo;dL;q%wHojP2f18-iX^jSnWs4b3#@+e!$j59?@nC)Nl)KUdB8yNe8iwjH!`r=#3@CyT<q&BmwK9|n;M#<py;?MjL83zp69^I)Ji+(@#duIeZzGmBA#<h^n8gjOR8o7fw1A=#I>kKaa*ayl(IGGhEHaAzGbgsRxG=bdQ_b|c&xUb5mk8V>KLf770KMDV`D%n`=-yzOEfoF=S}PE+nga-#I4<&|2rMSTZAZN&ih1cSn6B90u5GWZoC%D%uA>KyW<|c1<|f3NpZtyC#^4C1Ss$zQcLAjoFu%sDffuLUf>J6zx2*LZyFDwWi;*xyJ7v=WL?<nHou*OdbXEu}b&a^%t{w=V&!2FPS$D(a0J+Dsn!@?Zq3cexXnN0ryz{zjHoMJ`yV(3V+@FVd7GI3kRSK1&Q{4p(H(QbI?#gLX{o^)hc;JHEg;4iOx6wmhP6Fkq4njThC>A}0jHjSRIHit@XZqHBgN=u0QN$lxVLV5mMJoDADMlyxeB1y)vUw>OfrwV^20rk>g!FexG7}X)l76%@XHe`ik7I6&rbbyIxdn5bXnDCn7!6?IVUKiwJEA_8yH~>Dd68eISk4<E@J9n>g}MTIzi$vM$UqQy?1@-r4^h-F<3b`s#HAZ_6T5fsZn2fG0mXY+T?(T?6(6{x`$$=DjvEm{ne56c5!1lXQ~zF~Qumr2h`E)Ver`8EpP<eHmFoR6g<w>!uk%JoGY7r!MC5OMpxI0ZGLo<Uf|b#dA$l*@X;*6vw$=3hI5*-Shx-*)zl%B0j$Z>Q5rqBSkMTtjr1ukNN79yJ3NZLoR#1?WoH@gohkwI3UOq6233D$>=Ap~w74#&QR*8>tnDY-9(_MO{Y^)foo<YRQE--{<XfZvHCv%n^RgZ`&;1y$@B(oyU2O7mrxrO=H5%Nr<q~{te{~$G<^MvaZP7U83=2-$vz-J}+&KxDM+fR~XX?C?`IWq)vpH$}y&8wC`_%IoVE(7v#01f-(7=7=~AQj;_LO0@W+;N4@*bS+U#pV@t)V?c2ifIiT)Q3%5_iptdTUT1Wm%*=E*x1;MMZf=Q;%uDR8l%}W#Ww5J9@)9a$D9CgB>VV;d@p4VfzL@^8w4Z{u(2Q6o^dWG85vXxk___gN>Gynz1{4RfU5uu&gvTX`milIpmdp=<532{C^MzjM?>gwezlPb@`4WVLS|o+dP?pkh|ZhO)5cIXQv1NYMcmya=9#9WQw5?#9aT&H&F5VPPZSHDeT>-n1k}x3IK|QwD6o0gu*_~X2s@2lQ!mR!VU8J<x#L^wcY%_wg`B1ny>p<aqI_cwe5+K`G6)oQ=j(vDCI9Cvs*aCZAExEqHj32^;OZRqx4z3!hKKIl^%ojyIEEvN`3N{LYYT^2$TtklsPIgO%b$QLtMn&!%*INhB(<{1=nIY19Q#SF3k1JfEI#h3W_a=DQPu9NuHnVr(A7TM(j(p{Bt6$O8>F*}DDhXlwO}zrmm3R#fG20>9cFmkumufG&kyc2Fk%Yz#z>e8LidCKoEvLWs-(-bn+wn~&<mhH&5=uL=)$T3Q3Vm=R4O71&6_ZiFtNAN?w_Lx!k_Wl`lSi#wk(km$yVeW)Eh!X2n=A@QU4zkzGgp*nb9D=wxm#}Rc;`x1uQV-H2<0gZ-y9r$POwXMr690PFn6PEXizW;NAhMU}=K7JaL?qTiG8|%rJfWe-B8I?=Z;Aq>PDm8p%Q8FX2m0V}{RKw=*onXQCaLD?0%R2V+Acgye-(!;+rBrb)%N!2+cu<xsER4kFc=k~oNF+X(P!)R8%ZDIAuPD6-)v!cV-KmU?OfP)!dB*i=ESGY4pn!a1bMXQjD)VJBewOIEDLMjeF4DC7d~TuUm;^r~FI&Cf@lU}Kb_Cchu>p{PDzVT(!Wq?7iASoR+&o6vgIz6l45NIBOx`&ht(gmk(11RNvt`Quy6g;qfww`lFESkC|fNR8ndP2yOR-%680ta=q<>0v;g+df8W&CVuq0BG;ODe7f_5VKUB(vo$GQx9rG7ZJK#vYBaJ9v&bU&Bdg;ZxW84NTrg!-q%->s-VY1=0=ynCgtv7sf}fuFb%Mab5Vj+O*$rsXA~5E-2Y}kth=1*ak&BpQ2+w0tfN5}7x<<4RK>AY>k`B%T6~v>C8G1bUMgi=CsPCO%rtbImpKsZ)gBGcZhlxhvSh(k5NR-gXEP@_9*Ph3?Jd={1^ZTLh#O5lQTs%Zbp4|{4W&O=dqk|(%IE2Pms|+)nV@v6|DNQ)Nr{(Hn0W7RB8l26)e;{R6lWoSBopr&R;`>$!X7MnQgGI3sMhG3aA$4M!QYw*vZKeMwH9Su0O=}oC1oG|X&_%+ByIT#jJo>;Dr;@<@TZhE__Ks;rW;~vTmkt6*Ueb8+WKm|a4iC`Rv<FIL1YrNJwE?h09lYY<6_Kl-Wm0)p&yhdv~+?*!q@p>Df@-7M+em6Er_#^7zU04iB`M?(y-X|1#!c0e5svFnDFfD=hW}`mcX#3)T-_Z&iXCkc}Br#T#ury@E|1-VU!pyCeYR(dP$^b1=upCb|sEc$D5xvGIy=eksq7o=3&7qE$+mXcph2ovl6LUc<x5B7HzHW7rWLnsz8uV072<QtaF^uy$|~MwL4q7GdRqP6J*@&pcCkn<OI4mCs2tJCL2f7>471#I-fN|?|9$=fl<5^i4Dc|PCH<bTmybYhh*J1AalGHI?W8C(|WNJs|cTwlH+OK=D;(1N|)GSz>8Q@F)+KwH`aQw{#d=_p({mRDL8SNdb4iUY4*O55>l8ZTpH0ls%(Dd0eSVpj1jKt$hrWa->%ZQ@AQE;m?o|QwUdN4(;`4jBSIladT3hk-%GdX8k8FY<;vOV*zTb;jd)N7K4sdS5*Fp5v$@yyb}cRn{(6M7HN5d+pLE&*RC7DE<dG)_DLD)BiDH0Q$d6!Q(&SHn0r;Tx^S7MHBJ=a>a*KNhZK!n4e7jz6jnRh#jZ-eX%yOyLxsX)ydkH_Av@A&|E><<;Vj1{_f=HovmIDz(X1rq-*dKu9)_G7Uy~<oDC2zsb4t7WE;7B4nv+PI{-)2pv`hA6nE=?dQ7#QV-jmRRldnjfS)b-^vcf5ckj;3-kYXfp_RJaBghgLMOXlyq^lLNQY;7hfI`e(rVv=Nbug?8n;DFb9#y)5By4L<z6Kruh&d`)uw(Qty{1`X)GCGO^Og^bucH-nrIL+DFWy{EBQKTAz)KS`;h0&qh~$@Y)J1N(}lW+Z=N-w6fF;YrP4O55u*LUM4eS86V2nw?wP>9YkAXnb0*<rIpvXL3q%z<~M|DdIG!PS4P;RlebCV_(cXUd&is)6xz8l}2MSY~YedW@Hu-+!Lc8cpMNqezI-~;a?>bMes#n5D>nSYmxXVQGq4M4iOPKh%H`nD%}$M<e!Xg<itqv2ouDr$8JXrnj<;vvO;)c0Sijgok=ldxk5CfbR%XI+JcsxvPRk!-I|M+DRlRjj{)(LG?7?ECp)~I&ISO&*sb*l7=toIGcZ`?JWo0tLA|}Wj}o~xFJKuDk;-a?u=*3+AMV>Uf<)X;#Nc6f)v@7xHuqA;<k5ySu~?tH*kDQV$meKt0|C^S0ik}f*4UBtA1=<UD4JZ3?j`%)yGoZBzC^K+xTYZxNckF-y?n9K<*bWYRRh*SP0F-l%07m&rpcsXv^g0^#{B(H9%3MD6vDI?g`JLj0WkD%SQm5T{WXgBPl3)80%W4r7<HgPk(zE{UZARJSZfU0HOGsWA#7|t$Uo#26_X4ZA7tjSViDG&b4R?r&n;>>dT&umAeqJjerKtUA36Z>SQmZ%@6G>bX&zP1n?4T9{AxxtEC7)Wh&xysfM`xo$OIDPl;vm+PwJKdI%FWDGoxYu!vCXD_9s3p78u)aFWYAO)F)rkB(5FRz);#|=BBH_?Cj(z{?`7{IqB9tY6e4qv(bu#P%wqQ%$>nq90yvryy_~Sbp{jCPx{ui)PX%@zbD7hKzGZ+@4j4cD`unJpy}h>ZFBjfwKli19!H8&POwETFSmTsbwAy>HWE7j$01Nhd@m_XR`9Eh*4Yh|9-JGREJSFkmzhj_5f6Yptgh3`&n!$I{CI`0?I4k$xDr~XW{IZ;>oSOfEFjBZ&~*2a_p}-V>zsDVP_!}pz?%W1=KZUA0p40}k92zbu}LN5I8*r)V#g4YV+M9KTjHO@e{SJ%1j(x-@;zmNij^nvRyF6KqDT4!f(W1yjhT6dpl=eJ<<S_d1}He-I&k;m$GrqR8BnsmS3pp(j^|W;1N#!e>CUq&V4NAoM$7<&7$rNZugjY~#u05^s+rc9YxbNDnc`bGS0-cQc-}K{W^)$BGa9bY)Z>J2pqoSl9^e5{F&m;mM(p{+V#N*?5vDztcbHF}P{Rh%JhZ-)HZQQLz<JP13Ev}NT`Eu2@^tlN4+FQ`kTB~cSwGOwzQBRx%;6f8vo>2z1cur$A{!~IZokh+1xNs2O;<*BZpAk_2xhV^pU{kO;xa%R&?>9_cY|7>#cfME=P%l%>e&2wpeJ106W_PfjO4C8T9>U6xO{y5Obg+!8{7L2@nC-#`ql}fV&KreOI~GJ_5ja-$Rr*kZRPHMapj(b&tQ=DN1I6#U`>tlGei*r)7g%&v1MG*@o2u+<1?95Dqc^-;P1`Z?{tYzInA#0-vktfwoq7r)Q_k;RmiGw^bB+ahBC9u1)Zni^g%-zjAmlz*>L-Vsnq?xuDOH;of<S!NW&;W1ma|t7MR$|<`R_S9$;-srPDuD-Ig%<VR8gPef{oJ)im=~5&Wsbewdb^LWS7-*=Uw>zKEtr%%r{L?Tv~o)3=->DQG{Yov0CA^4#P^DiYtsENZaCP;Gx}5n8C;2|d3GmF~lK4A)OTzq=j-WC!3WvQR<!{RdF50f=ROrb5DBUNNOj_uW{<=o*}PSfi#6#AlA<7Tcm`Co}cB$D0(G%0roSs;ar~Pi}%GkO~e`4N0Ut-)4|e-1Us62kX_Pjps1s2F|{|8(H7537&8b1jcHU%$DcTCnai|EKrDpdw-(wMgot)u^Qa<nqeu6=a|EUZaq@e3M*15;DX*PGK8F??P`T4f~w{?DB^I0a0fUQKJMacmR9<14vji~YBXSqLW*lKQfAV`@;48Adjv2U?UE&9asgd+6BWc$c$xxOemYKTr4H=%XYA5=+Nm8=w+rtNtOEtL&XzspX;0+c2D>yy7KPqrSim;hvA4=)5|#(Vy-WERgv^{S5lmspg~ad8rTl^c<yf0sMvy0G&h7`H>Sz<Vk`H)MRbwVp>330XJAYkPXy(+r7%?l%d!YcO=`=PD2Tz~LcBQE!Cc^NWz*|)_Dii>~WuS8rs46jQ0&gc3qu0_IRDT5*8m@mHDbl#n59uB%vFH0wSs@<S4VJhRg5k;!wQ7L3+w-M1xp+jM<%^4c)j{fx?vTvB2<L*DDR`pdf%wHtzXXh$gRVmABeUkhL(t?1Be|=ajJG6!SVSJj6q28D&U2SGuCs6!Q$7rEW<`vGq?kNi7&J8>>cL=rGh2H`+jy24!H?;Ug-fJh?U2kvlPDCKNJnk&4u#R<gh<iA%y6raWP<VlZF2cj23`g2W=_{sF;);I7H?NWsqyC+wrtDBY459?w*+}@m!DAuCX$+6+FVqv67!(pJXTa|_Ci`X5KJNlG0q3X0{zldk-^2@P-mW-eA}CUk5xbv=?h=PepB(EXT)hnzyhfG5**q0Y`!_d=4$&wvllg*!c8@NHgnv3wD(x^?J!j0e>^N3l_(cfn*7eC)~RiW1?+%(j<Sx0>}oV<sM+;hW7PK+ZzZyqZjl94f5&gb9-7I&p!Mtd>Wwlp<7Sq^KZsB?NM=yvMRwBYzB0{g>Q~ja>gvBK9Uo9Egt1U-8=wV?o{n-_F7{jaLFAro+bqV5doqZrwvSkEV2|Lnzje#r8i|B|_1E%3gO-v^7^9hvWN#euCmNkC7_XE&0+Mp+RD2rT)kpi20EM0?6o8zrWw`&gs;S{Sgrg(OVDv{FVvJRI|8t7WCt<0KYS6HO$Rw~)DlCnv)$)BcoAagUf*k5AvRIhQ2}z|XwA<vMqF(riWHo@7RiT$afh?p+oqlY)fM*<j>~wxAxkP9Kpai+2e6{hmd(IjfAD6s!IWU5{-(|r2elujd9JA#ZkvK}tJUjDr53@zZrBDOFXx?r(;fbsT&mxk_Rk%XLv~G3_nnvqA1h0|;^i%BLwJC$J#|GD=@xv__b_gu7a1!JG@wcJ_*u;d`iZ6n-2`Rm(If}EX8nV)l)VSujfpt@|0Pv-_rnCyTN@MJygD&wiTdA9o*PR!{P0jlQ8@Ava&7OgH3_>uV`Y?EuShEIW3_?d&Y;LJJk?k#-bHN3zc4NtcNf5Pk&BrZJq<27UFNricb~+cdAT*j1f%AN5I-}!;m%iays<)kw7#({0IW!Qp2I2QdB=aj1RxZkLynquF;bhc3`ITIXgslk7$HNb44I<@`*mBAKoo+aSMj437Ng8xn2LqlD4A+RLjcc8*oSK}ma`AGWFS1R$B}Xq_QWQ2AsiqLl1XxLlBUU}rScaYDIs_v&^#Ulas3sPHxX@4v6N<{Rk500X@xsc^;_<g!bYL&GhX#x9Rgw>XccYiYub~gxce=6eh^T3cqV%CeVk4DXy7xLBx3cM!rcgTxSfKZ&r}l<@x&89B{z4VD;QD=E%ps!<F~t~05k+I{1w)SzoH6SZCQETxUOS=Q@u%b_G%G3bfK75wf2MltXyySmFdH-~`pKBO<Y_<4LTGHPyRg|o?5|G3@z*yetI-`}O<4L%_A#l((aR-(-?R=eG)D25VMX(SulV(^Uq#P(JK%|)Ad5cSH>r*>5w2s?+X^Eb^fudp{c}Z`x2KS3tqvn}Oh@DYzcG__&RL6A(SRF3L#K^)nxJ;rv1^^f0y~E#w;)_}AMk2cLebS<ZIXX@-h6<2M$lAI?4NThX3nT5fCN_wQ41vza~h(lA%YlsXT>ljedj_@y3UpAoiWN5I{NNNtas3l-V3h}M4?-qEzLAuh7iFJz;Y#~uHGDc{a{Cwqa_C=lt^3T>Cc7@1sejxu-rmkgaHx6xOy1#OPkAXeG3WM=!1dvLk%v<@&Qc^IYR`_aKe}OK*6<LFu$`-d&H#&jcFRfJi!CPAT;h7HjMd>H1xy1?xR9n@Jk6{CWI2c%;S)06m7FsF+p}cs)4QKO;NU?@>v0`kUpc>r)__DZ`h}CfjnBuvWPrz0SEe&f%$JXQNYPLfV6_DG5GkN(uJYE$QwJPbc6j$Z6sWB^*HsLOl?~?zCa52462YCIvn@H5sB^hgrcCoGqftc^~D34UF?bYh6U_*065Wx4rh0XXv}jmp)|!n6YWt;u9vXRlnZeSSb_`gT-BM_ug>6()){+ZKoWofk%IbRX`P$T3k7)^7E8AtN82LK3WWGKs+w(z7<XbT$wxbf4jDTkcX;49McWW2JcUJPcPIn|$U3Ra+A?6_h(T${P_RaXF^hl|A33MHNbWhdh&p;}DzvMrQ@3r8oM<LFBS=BJF!{Fy_5X$`m2VK$q3*V4%(Y5>0YcIlXai*0_l`oG2l&njDgfer_WPu&H_-$}3J%4%8l8H@&LUIPN|4-!ouriDBc?hGbpMhu1-1q`mc{~XVfmdf7j4|d9F`M=pvHNnyR7KR5-)}4MU@ETMy4hCV#$_9lG8m0FFT8f`*##Kyub=|2c+V(-fH08ODAI*bVT)Ds(50=gZ;LrhPm3~Wb@4oi?@_gn>w#%7iOO$E=WaDxo8T2J$+R%P#2w3GY)Y)-%MaQ62{xau|~4H_aUbw2P}rpBTJrz{x#Ba^c}$K^ha|P(@Da$ON5!U4~u}-{CXEk>QEyEgo{B;*q{}lNt95JOdKBXit`2_$UI8a#&3*Eq4macAMy6;PhL{I*oHBfOJw_($4(pE`G7&hg)(F9NTrC<DB!h&jOaK&;nQ1zi~#s{sGMG)%+E#EFcUJ|bKvwxvUqba6RS8a&2qFyW3VpLaLQqnl&Hj(JKt0#T)#2LtzU-or|rfK7M2oc#{g(CPk^F~!*3p?&b5ip_)>cLOi&jW3Lc2>vJZ!nu@RXdk3IZE`0}P5BhEQBaln&;-|a?s!Nz#3evZ#31yF;3t_A+?#N+1xZ1C1tppB&~&D@k+zE-MyeP`{xVfsUaOF>u*Ih{1e1zMdi5NdBmRQYOx8lKC^Lj=vdgz;Q%H$zKwv6(hF5xK$BykTK3epu;Q?`W6fQ+MNF+8rmennYCI#jr&vrjV#=k-+R8Lte=-A%4Z7CJLk4BBtwc{*(z#jDkP3k)9g*#wa#lBj=JvcFR$K-E<b64NN(mw3Bu3cYzRrhQgWJPB?_Ys*qME7pUKh5l*cu(;4r~CE79Yin$|8DK4}z^^$3?xDF!ZJo+vfZcM_*p)lke^m#oMZvHFNc26CbXS;L9#E1c;gOJ>uSb~KE1@=%StlD@Y4F1%B1{=@@dKe4MJ(C`tWhQxm4>Sk}!i@%IM;&n{QuBG5u%=TsCF=N1l*?dJI+%y&I6yw~{I3?x_-lIt_KqKInEtWYz(C&4!x|V%kcpKkfhFbkSz)UmNajXvl=Yds_&*z8lcpRTJ;Tj?yVHEKH|4-#T*gOdX;lC5H7GimhprzLuIkd-+L}j`{d#IfdtD?!xo4Fc^4}GJRH6@;X%^j_F%j>n*``{AyV-@y)R@-Gz#Kj}c6KTXtA&1fOq%g-j>dGJ|G<j989j@;l?u3np?h8wA9p9hgu_aBVCuq<Lk7pDBV)(grJoXy0ouEAE*=Y+LRda2k~#!w9F#XG9)&X*uWp3aDQc3v&Xy=rAD@|B|JDX~Wv~J~D}#(=e4-6h1jJ^yS3Hd|e?_~x%-Nm7b|=m3L6(rsCG%f9U5mJ9&IdmW8J*_RSkof-MGZdnue4!OIVz-JL_ZtX%a6Re#^xpba?b**qZ%~oKUV8=14a|Xiq#E^w9A#;Wrf+Q^s3CD7kR5YiDA)2*Xp^=e`#l9Xl`<4XjDY>08QNy&ip~<21VcQ-!9U|zhmKCccmbyFTFX(-~nB`dl9%aWMLcVFOSla^+8bIs4?24*oOwv_LmC{7#w2S@|hqUakk?f;G5cUC_biQ<7u@45V4;x;eiv1^F#**m|!RzRlxjJTL^mv)LIN@Pp7hjYB-H$dAuNGh*50PIftWHO~$IP=Kq>?FBxB^kQP?XHJHLtUo~oGi{U9Bo{1D6P%=|EK0}%Lj$S%{xN<!?_zGH}*HW5X6U}Dy4<?s+xYDY{oA3r|;_R8EvH+;2c)UZ7H}jVyfNHj(u^*dXJEX>NQOw2^_~itkBhk#~*o#}}2Wg={hII8fUdPbAZ)=22mo@(Rn{DlKZAJP}z+bUJ5Ixy(Q4;2Ch7hh2+<tLJSD<H7w$|%o63$O;MH!xp_rIxbU>=Z`)9hd)y(XN9`4?8^dW!w_8_^6`Gn^fKK*(=;GKyyKv^Bx>aonJqr>qGB(`j8RdUuSN;<L>7)nF`x-IX$p7Qcq>WfOW})0=+;TxAU=iTm{fUaHTv8s@|lCph)z(w>*zR21kC`jKb_)?)FHE0JsKfB|KafO@gi*gS{N(aIZbjEH}IiZ^3m(kcnX0j|d6%o@Y`=3c62_G`%sby#2G$#&1<N|gG#oY@>6(ya$rzIU$oqQ5s;v3n;)fdD1{$j5AU^Y|uVk6Psl1>7w)c#Z@HrH<dZR*TF3<cWdthPZUglxf@D$(GQK2liXvEneHfUKWY>))EYxm62YLn`dBd$96m4S`BXvQv4P+Zq-wDN)qif!pAerd@0rNoyg;DBxNvB#b5Q)rVRk)_sJb2>udOhwlJBeOBDiJ;!wQcT?Rr4mt*?h_kFm`oC8Vem`Ap0YVwDaG~$v(=T%UCTw<uIl|v<<hB6!JDMelZ_-0aEOKNrl_}Gx#x{iJs-9!clW#xwelaSp-BZ586s#tGaGK8fudTBD=-(-^7MKB4(ihrwPAA-L$8lY6d%ff?&<Ii-$>~|m+;~Q1KW|F?v^YeMVp`BEY=n{~sI7p}tev*Zxme!~zHKv_y+V*<=<sNU7nP-XpgYU%sZyGlBqN>^^dX}Ul8s^+c&yaH-ibAv_Q3E$r^60l$rQ!nF@SCa!!E1giZrgHCIVpFE08gKB7lb`Za+pnykBE3h&r#uYos&=M3mc1Y&~$`6y#f+aJ4tkfRu<Na28CPDI&nJGBd^yPs>^eja$hJ?!=ddK1~pEDz=w~+K)m+dsMA5!6a<>sE(6*GEWEWXi}hRfvc2bL+?1=4uG+icjfa2NyIY#|x$&*GPQx1-zbk=JgK3Zf9;*~6`J3B{&GYpeh8h*}_81zi5#NgjZfC$CCpbQ~AmZbPOx)c>^Y#vJwQxn+(c9IdjAW8(-ni}!oxeJtEmwdo?Dj)bf$<p`VwTQiJVz2b)C$9Lx}@S!H3~LINxHz2)F-<`Q5Do6e{6G$EBo?J0C$Ri)+!m|A@sp}rzC7CpBgj7zjcW=gGb2PIdD#*`O(yKxD|QiX=0@<H3!klSXK~*3mjFY;dMCU0R8$DHocK!+Q5%5r+DAHL{XxdOtgK*?dPP9K`$oyQ7^%Bm-kF_cVj<3sq7B70Z5hv3GHc>OKkbomD(BmgGk_4564ddC<*_Q?-*}JWHNU#6_Tbt3GI^@q}2{9TAg#@JFEmY!)ZU*_+z#RE#v!|=PjMidw3<ALlKb%$|;2ksK`l>!bLN#+gq2Rmn+1a-9IBMAE9~%@$x;sP7s<2D2jNy6%uNw7%2XVsS{*R8t=p1l2sPIVrJ$Q(X$TU%yUw3CypnEwE`2MJ3REk@zhKUL{g;{um*X2I1Wa+$6;!$piXV<^u}v(7@12SZS7hKne2yzM46=rLr&<KME!t_{4f#CCjEWIJlL?B!AC$8cxj|n`rDa|(#ifx7Z(A{22!R!ij5nOwj>L9@0l?D)d*J|J~3%E1wh`KFi_di^T|4MPr3i;(ZfY{G_6g9vB&z6fB{rIWWaNUfAoJ-n}B7l@m75Rb(*>4w~z%ihS^vHQY(DYn^tDJC5YKuFC-A*#wvo06NymEEz<$ss0C<(u?LI&iUgWH+4CT!P0<c)0?2qLRlwqy0ca5&Fj_fEl*xLxu)~O15`oW3#~}s7dDj#b40V6RMoQ7kf-6Lj!S58F8)UX9nA)EyAJKv<S-X4?-lxP6Y%RHqF3ppa0nT$ptkFQbcoW7gN$RdKM?xn-7N1$2K=HR~VsuC&%$BBv3g1(Im53G022_TBBaT@U39lKEE>InEJCm=6zSnsk_xM%JbrBE}*|fzK7Ve4s2%{JZ{%-xAXMuRi5MWD&VcPyG!!AyG@y*o#x2PpL@0A|T|8BZT%MyTI;oSV~30u;aZ0ZR8>%L^j3$wZT0Ac>t1SW_FOt3E=ow4KEMCRMCFH9Suv!{2ks1Z%8)O32&ContLUQx}$go1y*HbcTGemOC_(S1QFt)a}H6H^`mXjD%G7gS?Z6h^_$<3B7Rz@5tI=}+K8v*Xjz#t8Skuk@vN5~fp#E~s{06ynZiNU-Wi;9pBTb<YFwNxZ1U=Q!M&)_lA|kRjS)DHciK<#qg&b4xKc$nvtUnOHje#EdHCg}Lfw2xW}VTV(rlJQs19V~^j{A3IUyfl+R7ud&0cU?IxBU&M2a$e$ZkbGXz&{{~%7O%nro?8a5qiMRy%=nbe%p`zs%B{kG=rAP&kk#S%BbXceBIRbFe0e}IUv7QPx2kFVzZh%+hjxe%i?PK=u>NW$Vd1O_&3C@i990W42)((U+_jzm5Rgm!WS&wBI3oQc?nJl~Kw}y`h9FF9PKPSdK5G0`7$-+9v?KR!asER;TIz0oSYT6Xz6sN7TiI79fp*G1sk69CQUI~3%sd(Po#fIh~&DVgfcXM2!tefi|1ITXKTy$UswmA(Vf2|ZN{5a6L=g4`!on{-Shv5QXovP1p+GpCuvEtck9`k|09vvH*G*Y9@@3A_-D%ZcyqqQc|7gePVonk9|KacbsjN_{6l2Dt(PloDQil{p}8lcxX2c|+^(Th0mUwKcl1*{i}KLdyZtVxl|++pbZ9AQP2W=d53G{VRFif#fTU#4m_?cWmh*vZRaiN-OCU+EYGq!@?Tye0dxi=-7QBm}m4<_h!!HoEn+jpc!0fs>{(f$sMKvQFM#=vR@2un;rugs8hO9upVZZ_%GAg~Q^SkqE4}?(V!KQ9j}sJ^Nrp#0LH1gLQg7Bh0hRnA=M7{fHvH(=~?cd2t$7`oGxjbgrCtJrL~@Bef3If%7HV9_bjf?oe5l@;+TE;LuPdiG?tmT+&)0yON#olJB<^onh^<1Pxf)+A&$C+fnLQ)rC(^L3@I@)&ERtjm+vE!2z@0eU0wfal0lyVPOpBU8kLwIl^@w57@@Wdb6H+EW2ohp+{c6M<<hjG!CV{0w1rB?f7fjjf(4N$`OhvFy?S8V-jwPZUO}k&w!A5A$N{bOe><r)Cw7alTnTdO1CUw(JK@42VyTan`vj=uMu&-mi+KF?Y3?KPx`8g$o|KZsEwT$a83nU!31v-2%xqNM)SQ@Z!8KnjkQY6dXs#eFeIh`o!mNi+T>F21kb%h4hfERA-#qaMC&+17UZA0$&zE<h1LvwMVfjSNz@u2KA<dNg(GrS)RdV3tzo?rECgkOm*{)Ta5cHI_5aT0rv<+g*y_uRGH9dAmrC@W*BB6W&T;P5ND`ez-Em!{UPWklC4O^(1BiqwOa_wUC#1&iq)>@^EpNLG!$-p*|2CC1UWVCDpe)L<hvC|Evy!G|3GcB?*5T;+eKwD^nWzxRrYyU)w!^g<xB$c^PH^g4>Hs&izY_NVJju9bmaM2lLtPxXpe!+PqNa=#1p-*J)v8q*!6-4uDsAn2*?Yw_LMERrJSjFb;4dV}4D|~)xa!#f25wrkOoWGt98mhhgH;?pQm0jh5Bd)PN5ntT=y=BHv^AX;(d0C8SSjk)eaA<fGknS?KYMr}!3;Vwg?7PzhRYu|{X`@!wd*u+weKgei*Dtke!4Dlh;o8koad0Sw9#j{SzTx^8H0@Oq;z7=G3}o^2GE($Dz`@?9)roa2rzCR$#x9HSNj`Dzm#fnjwb<R=t6t4Y!oa#`N@<t-N_S*D+UaGRm-Ts&~VvX=nec@YKR9kU24`g=0pO9xjf+JJA`yH8P-NhiHm=L9@DXBh9`I9h<4^+YgJNo%D*HXPC?H1Tm~^ffa=y1T(E0f%6hYD5_=WMV4Krkij;1Uvh;=<LRN%xelgrvuUQ1c6H`Zd>X5TT>SWB|24Tt1g7S4LqWIR(Jy_SAXWoo))5!Ky@?I9}Ul?t<x)V*^tm9t>EF{`7&}RABTp+?jRi4QuRpDp-8J?`k?<5X6{|{^LSjP+^LE(cFkMO%wbKoRlYEgKBQR|JX_M*ve-<Hz7`h#UCfs=xsEChootQ)mrh!G|kdk7q}+>c%Gb_=?es)XZ}O-=O2tK(3HJh!Ggj(@8DA|}&AR0MeG%&Ww;&p*0~Kq>(lOuBz^TWn@Y8raTVHEErbnPJGrmU?T@<lvTdnIVo@CqPZ?_52+D?4l|<O&6NUC1IyE2kI@{i#yclk?w!f+`FO`$9s4XLM)j;ou-+E=2F9LrrP~@`8K>mmv`6G5|_tagt{BU_BqU`mfk!sbm_Jw1zuK>#NHyZZ&6siQ|zD7jZfO~=t2^;4q-9~(EqG;#r*KDC->|-A;;Adw@7w`q`kVdZEbsq?c6EULw4vc-HZ`Zm?sJ-F!@T^(CiNTr+TXG2QLV`!J~J2gqkKD1xsq1LPi%VJR79}R4I{-pBy*D=iXC?i#?d5i31Z0jiTVnc~U;#rB~YOBhzgZ$GYGn^vRwU3i-va3g3SqR&sm)Lo5>jeRI-=jld)Cy8XuW_s>ax0VF@q(xe-t3+X9MO0R?me4#3JtlnNiFQIpK$9DJ=;rxxgeHR1^ANtXn_<r))<%+^MzK4tXTE<a0gbOZk0P)DUg~y&i<$aAn)||em>-+3FXd<FgO;O}^vwKVH<g&=-^kd>Ut^PK#1df08*m35tCJDY>+WT(zA^Ul{t$;}W^S50-5Z>fPmv1rK;9llgH{~SPGv8oUAbzBV0$LC~HA~=f#yK#|P&2HDkXvddD`vu~Dz2)kD*ERF=|OzQG?9#J?YZCO+YR&s;{-6|!NErc2Z6t0_@ld5_Lfp)OUAzIM(G)5n1vXA0WSkM14jeZgrQU_%~FTcQ9-5nVQ5%)u1iyg?cBngh>mE+^}enfc5S^wGKr`i4~3vdje7)+CqTGjTtStto~vunMhPyv<))5QskhZF`?{BZalD}A$2AoSci;8pXO)+YX6(BaDk6dzz}*aEx(_g}rJHdv*e3uQkig>BQt4CnNp4d5a$h7w;pie+RUcVpp6>+>(HUkd61YFRZXPxAFucNWJYjX-xeFG8Mteay_mRmju73Z)OGEhz6)90IzyPPXmfas%ELatQAYPk`&X;nVVH2^U^F!A<@4jo@y1kzA)SOOD#DA;vhhRQ7qx<NnPerQZl<LtGBii-tnp~re@eu+<=|%1mCO&<7EY25Nsv9hO#<WE*tn}<C6Nkf9%9Sg&8J_d6C%1d)e*HM|R;K-?`ZCO>>Si@xnoLC`yIOW}T@;$-i(>tTqvl>+FW~j4eY?6J^A}cjwaj{Pe<UZ|@4qg);~}~YV~Plb@feDTY@Z_#b2SX*sc5notJ`-$Ne~5j=~NuC>Jfg3E|MR|l$a5yD}`R8aI9>RB%OrKPG?W|5tXEFE~E`oKa^Trx~<B~Th#(Z`vZP1iKOAr-m)90ekx0TA70)yf&@qJ!>GKn#K;-k8P#pOCpnzim$$cnoD||qx0ieDjQ#<~N{S(;5_1Jb;za~iAS=V43Xmj)`nx}dAE#ZF`)&OyouXata<i?bj&+a5?e<9rAM|&xDtvqpiKJt!n~^nE7^DtzfJ_Bd58{9zkn;CO`I&Wem7u4JAD`lA{)p4$2)ci+(8Rnd5J>zuAkLFWB+_-#wm*@PK_WHn#+9QdnLee@i^)9T=ySW4C@e`(Eb%eo<7;JYL{8Fq`a}#lUgSu2#%&ToqI|bFvs_qdDJlb+wsln2f#%c7Km!d@Yye!iV3N9K-*mf2Wb$Z89kr71uPB!3D+-QGe}e57M-WK_c#%FaeD_Iy2qXbM1wC|)VOWN)R4QlnTI{tfo~uCuSX*cUmd93~EOgl7fDe`&e0!D8IxC&p<*IcYIkn(h@wiAx70Ye%wVJ{5tk6NorvMB15JNF&G|bjQ1gvE=+Y1^R7&C9MQV@9)1I(6zLk}%Hg*y#K1|}5=kTkLhK>|}I88h^tM5Bri#1WCU3M)i<qtGLntk5Wir6@9mNYaG*tPezC5FA611D-ZGG9fVT&K^IHC89o%_<cU3=?i(*{yNsouKi|HqC=C~I*YYTXE@7Q>vYDQ*4w7DhB<4wjKdgPooQU|ww!fYrn#)^HZEIjIon};HLPuRvzfj*XE$pZr*T))R$uMfF1wf8?#+19?A6<~H{&dKGtQaQId4{LT-IUdxQn~3+jNJs4c|{O@0}whaHloA+1zP*v-d5=8h4q^_-0!78xtLx5m>|I_sICbWSzCW8T$<o5w|F+&kpD!@Z-2+1H6DODlu017udb%%99GHcILAMD?|k@<cs~u-j!CN#=5ONqF0D-L_J0*(&V{Q4_K@iAp{mGaFD?T?lVLSA2<sq-Q&RW1^AY7HA)p-RV2c`^8Lw0$@eG6?-Y(k+}kv+>onO1rrd<fHmz-3z1pqWJB)$XdvD?tXAmQmq#4^;&Th8znGwN6N<0L0QsLi75{4X->}t-xN0UE!occ9A7&^MFu!;z&gQm)nnk?k66G8v>=pKv1DW=+Xae>jTmOn%Dy6WG@uuQwOt7HXwl&4*glZ4~=BrQSGNlH$io#_|((MpD5DTbiUM;e*Pi*nye<+v^-^z<kCyO+{`NxV47@&L~C>sNNEBn|Tz{)tHa|Ep=W>lSA?>$XbBxurUDeQB;!n90ywL5(GcVP1Mb5E+&`tWu?qKWPj-r!>3xCS8@y0Ko;*1_~0;p~Fs$lI3}GG=(Xx9pgOn&h@s*lX^Hl%W8DgC(aFNJxR%u^r@*Fm7}Y8_4~_3`8s?2)USf7yM7*_$VHzDx1XtF@*JEh<zXAU6e}#TQb~lfN6N8h%s1>~(~(M1ZL!C**42d-o}!%2IIio1=Eg*a#|VwA|HDMeV(d0w%|B3NnE2RS{|yl%HXNj*L`6|6gq31sUY?KRN40Bl_i|YsrqRW^e?CcAc0i8J0smI`q4)_u_<~3!dR^a(lygG1C_<~7Ed?NahibLbv2?7xf6;MI$NXA1IboonffhG}DhCAxLMm`bPDPSG!w*S@AM)P|2Qcy9sa}Wx=^B^2**)Eg+Z!^1Pz>X6#bT|3F;>ZUPS+LJ7dw?$=cn=mBr7cyj7bjVILYBM2F>I4@YI~3+A-YO4QefxF_D6?&U-?f#kd$8qJDk8PL;XUo-3%!@9C;MvkWmjR_5{0t|MtBrD9JWk%ba^%l&*Gzo??Hi@K*L-O5Gz6)g&cU$PWIPLo9X6B3D3(JF;~f9WU`#^k2jGu52a9CeZGMP=EuxJd#-kFeuaU{_{%x>q^><dg2+dnO!`qdn5A+(jz+WaVJGN^4uE-N8S3>*R#2rI%vlr?^M8#HSbmKcr%lzLt2<r$Qg{P#&Ue4Bt@5qM^_ACmyY<mr`g7QM#h29#80k{<7TX08c2$g{qL2Q;2zq@|B}N7#;Ztvrv-1ko+mEY(^0g`Bo{;VM>BxwW}{n#u{f6wL$1bg+ifH%UItsm()27C1KB`%W4_xoM(r#&kaUcQGyBCau|2O<qR+`%P{6FOz6Pc4Vx<}K!G&=<>`G+7?y14B}GuAnFd%G2C~6vm9nuxL9oU)TObdjO>uLGlwjEDI@Oz9+diO|Wf?75?7c9qPh#T&@?}MVH8!Ks;IvF<u*KZHSMwuK6n&&EZh(}0!$C@vARTnit1w74SK~JCLDE8rL=mG^(1&(4Y{rrwO0(<QKc7*==bO_bKj4W!0V|j1S|LI4%XckH_64ZKyOit;l3G?y-sM!w(xTed>j}wv;<|W|^!(&`33&qal(F(96i(%Tn_$O&F&e@-8<q!^PBKfpp0KPDB72u$my<YQSIXp1l(;?lN5K)`1%eo)6v|P!07&(n!}r1-^eYICsOreqkdM?*$RbOy^Zk?8obPkK&-wHJPjqZ-Iyz@$x{S7-@|1>#&Uh+oU}S6=8cxg5p2B2U^C**zkB*EH1rQLDNr9oK&?C}QXr4j;kx)pc$}})&n}LDB$R?n{1dM^!WDE@)CML5tn1FQ#$7Qr`!2yS{7@KB;3?Pi*)@5WI@Zkj-x-G*<fP{_&K4f5EXkfC<1Q@8`Z5NrgiUX#1cI8+^n3Pl*nMjcZ7MGLO7OfULh~R>iS0qsS3a;3_^j1!EwN5jwZk3}$J9KKelGUv;C-t(+Dmlg6Ex9hX<hl^q?ge8PAz3c>m#%nC&qxH4D7`2kzN{oIaW3{LJq9Z*2uVt<wp=p-4Oo<}53G{iuo5-l@1+7-8+acQjbM6|de^Qz(!P`4{>!6ah{6|R*IBEWU&?92wK~<<I=0nb8mA&Sq?UNT^_E-)R3#+$ZAk(`QsUrvIFyp-1ATIc7bSN`G<i%&9*;ULkqA^yNj;S3g(4N31W|?^(BoFqC}hdWAHQ1iQYHTHl*yAk*4*^JrcBCRZtFn~;)sM)6{70#ozD|`iIJ$~Ee^l+l+Ro7uUsnm7g|16{aRbGzqq(1|HWl#xN5HPb6^I*_~;nnfsqU7@Sq1Q%N+RDWz1s1=}zm6U7%go7n^Ks-A4uq4-ChHBQQ)r0Sldj1vJc{VXFqaEr7vjBhVrOA7Zeq)o=zaP8b2-989o*0Ui8?9BKe<I5Iv)d~7m2vg;4=@W5z%BLb7LQu=zwiCX;zwW!v8ltY3ip$a#Jp9+y;=cLt<oG6MT9Q5K)k?$K#np%QXdrC;zp`dWr6^ufiP85oTD&3#>#^r+I0!0<StQRB{BcbHK9fc?xL}j$=#t-n2m-~d{Pvj-y_5-x6Uj8H`q*FmrtJ1}HYU%z#oDlr4s>(q>{G-IUfA(0VF41#%q0;a`104J?IpD#vG_X{#tVo4~MZDZ{fTd+JZiaTj2rM?p7>Qcy8yKz&(E-&Oc=|?*vlMj7U6s+2)jLfd#i5)yA&UFSw}&oNhT0R1>PnW07#Jhd;LPXzKI=ned~UNIWoz}v>av0w8RreZE=xL{t6++~A*=wbwpOf=S*&?T+8LX1iz}IeLkgmDw6CC2lpq{e_)+C}@h+az{iBPX?~;}x5heun(a1a3T6{4lA-Q88HAaH54)!E5Tv{XPSUMGaN0MaJa0bh+qnz}}9%Mvg%V>-hQmt&<8Ir>=d|hi?8N-i;qC68ERJ(2kXEtQ{aTja6#GKCM3JIL+>l9a<eJACv(+fk1u#Mkvi=y-joWrOT7AwMJ1OOBi0D~|9BtS?el1PMd@lX|hRAft%$xr2@*eFR;G^Y?^MwtPD0T37n0t5i2qfKaqC}N?4Tu{Z`7&?$X?F_J2TP~}tUvlT=Vc<@#G>Z%EmOz@=pw@U^%{8lhDozc=hlQ0I|I^2J^6za1wRrJ{(ob1bzG&(wF#5>!%w8hacxPH;cjRUtg*@Ev(1bQ9irX?WY(ktaN4}7TXvC1%-dh$o*SnK!zD9DJ!Jf0=X$y>EM9A7a&?l$oIw2~=3Wx*Q2_r}{Ot1BAh_&j#e)KTVU5bz58Hm^-aLGF?YX^p%Jj4?gllAcG#@fEhLHIl76yZn$!UdWbcS}MJR2Cp<lO!w;Y$Lpl@_q9zCdLLepvzb24S)@oa&@IIGhvJZQLFh|93?^^lr)q@VS@RN0@<h2=AW%}K8Px{?j1R5uB~$!(<TdM=BY_}g;mfMm9R!gviw_f(CgCW#D`)$UGa}1!TXm>fOag`N(wF9DilowGfEs5xo(GZ0dXj+ARiM*;kfyPbw}o>L6x2HlD)Ob=|seQNtNrF0x?!IO<TzB0M-})u@dw;YbJ==FBVs^JPycf%J5XEGv?(HQ`r0J*~Ui2m-b}!jT8?DZna{m`y*wsInAWXlC8sE&f!^|<~er@V>?^3ZQrZ}Ill%_FK19CK0OtJpOdl;VYwbgt_h-akoK{Ha8}AvlNma6jg17BI?7DycojWL-eTFl0H*J_`C}&^pzxN6{Y`U#st#IhGm4kNukVyR(gheOIvFLm7`SK)J*flV*$Bkz7)W>WQYsrWJEq$c?qVOZ4MU;G9Zg90vb?bB3~JqHcVuUy!~LCD!#WbNxQpbbv08|~!uzQtbK%P8ivX!U@vfc@x_pN~h2#tK<dImyWQ=yoY=qAvIjxcom@Hv>@pkCsKhy-P!ytzA125G|ccLN~(LO<0aOa5JTZfkbR76v57Rcc0n(J?IJFBqdB#iHClBgWJkeSg0h3i5{KxRbe6-*hix#dspo<1XRXcv8GZIqfokZ4Q>YBH1wpNP9m@^Yj<B#9NV7{VFiRlFE-HUfA2QNZ{hp;Sw{xIn^O!t@jHV{N+Bc>&xyC1_<T&x;DBrg#)rC4rhcTaCWZ^=bv8mtU~F8EFQ@b6t1C>x}ZaEr!$8+PZOsh9ryUtOaS2JkLDeoZ_#DZxUMh{~TuD#s7zuUq55zNAu>)yWu`y`C_zgIdH52mIBNFfN<t%Y(w0(Uf}_ga<m$3tLHl^_({0I&KVAo3EdU|F@RX?MilIVvrL|6OIUOP`GXzphf;<|a}?6&6G%lE3$ujV5Y{qSnxoarMx@>gS}!-d;IS)cljkJrL-vVJ$EYN#;LO@IOs;&DPVy;uW|{L3G1EYjYEbxdt4c}_$B}fR&6|VlKQ9QWdPBTwqRGMlWN6U$-t}!>v}iW%d|XSXg+U%2TDw>m3h4R81vCw3&hM^8kAi-faBIG%B49>omOixDVK2kyI7P^W*=1kpiw%H$!zE4WsxFBe19aUaz<8;`+7&Iv_K$RlwMWFw6F-eatTJJ6W~C@i9S@uV>1Nb!e2_p9SO((^$uJJGT@E8sAsXw<U^d~Z9(Guyk<}p#eaCh@=9fCj)I-1yo>U+cvw*TyV1ft+qpF0$x(<{&;WMRY1OmdBK*&6p)=_a*o~y)Yn#Fj@8l6z&>H}qyQ3g`}M#8<R>NPi+tj+l|CouuY`@ID3^^U}&A9Q4>@gcw%dNW=6F#L-dRXJf+p%R2Eb|{MK=B7q-i5k-1qny+~PeW?haIa2LMR7lU`z)HcirT=9Ff==u5Q+eSq4Fk;GtFZ6#0=K$AQ}iFeu$b~(A1``<RaPCYN2&`i}p#9)_}2){#|o%p=bakdD>}46zzAyr;_^l_Ft<NUV-}KlpFZ68f=oyM^{F#y~8+J$*F16**{1NMBQfp3Z8v@i0+I7KA1+TeQK;AMA$K+ieC=!5}?t!+yQAPQjw165uu9xL!W>KcdN8GN~+Nejacx8{h4D+YKVx!r41=yx&W@V{R55*oHj-h+=W!7P8WoT8v1mU`A|~ZZ12E%5ir_IFT>TY6)cCWbG@L(1Xz<Pdu9%g6|ztb*`88K;g{yFEb=pkY0V3&kBeVaq2>DY?BKzNegE_1f)<+@0YccEXb{*9DBPJam_fK<?~}6Cp?o+{$exb@JtQRSfiJKTP6a_|*i?gB)pX!}gf?wQq?;tx`WTKWSJu!eaj}|lG7+F`&K;u{C*d$;gUXAb8V=ePcLM~Y1sg-``!ZqTZG#x}Uy-E4V6$?!L0uc=m$Yz2ynG4F+b;`5MGps!dTfLMb?8pMmEc;W&;_mxap*H?5+OA(c1E39O7Ej=5=0sV=>|qDUkW}$JXG>f)exP}x5K8~%*MF0fq}A=phL-rP4rh7{ILB1jfbSD`<(3lu)YAbf>`m##e8TjmdRc|dVurP*eyn02~+*+!!|xp$x4^kQUXwHqqM@V^P3wSOUV+Ei_7cOeW}#6wSMAi*&h8X&6?Lpzq}L%7;46>v}1j8cTcHz8Xw9G@y;nzcD{HBx|4dQ$KPWrl0wL7<|HZF!%{3<F@~-e+q8#lt=$PX(O4xw$9pNOO%R`!ac4EUlP+F4(llw{6AgX*rjxjdD6#r#B`mQ5KZUFp=X=LTHeVi5F-9pB%9GorDWM-w(-NU-Gx#|fdR_N7jCg@H4%f=%8kdwOD1<cFEV-Cb8>4CLas`nTfLMv2u^WabQj1r#kAF2_<S`p91~@Upt74!gfNV*KF90msX#+ci-(B$~2c!{#1T=-I1jOKx2OqV(b7`e&wkXbWf=0yhjYv{ZtvvTfQG_mldjOy&i;bu5fyK&<55gW6O-yFoE3?V4F-v=ESoGWU`qcy7CtTQw00dBRNfIR&;u9`yjc7t0ESiYk%0Vl@MKx-tP0wUAHe04Mz8AElB_WUox94^x{MvO1m{Oea0usE1=4Psdj+DjNtP9E*KGKBI(d`awiHegQ)ZL|MR>H6aDP%ZAcVlmP69L_?DfY{z7uJXxQok*JIBN?~w|HlL2YnIp&9;s4<91vpyL1vaBUg4!M2*~Wp*@}cExzn#lRw2K0^>4@@LsTL+NP&;MaiGTGLS8Tgy9e3kTM8Vs+I*hPtWfq95>qg`K*G<88}9ka({l34=D3Hr*q}#l*5-PKQIbJTtvat%8B5bNl$`}a=)6?@FZ_Q4?t|TLlD_qJYw%^s_ECUbY#huSSKha{~}FPE{Uxt5&~cjmP9K3-vYj#SJRsAvQTwPp(yD<Xsn6C>+L@>Iydi@noU#>BC&*=pxD@<PCIP-`4Jux-E=nW*oG>QCNeVE=iM?-t70=QEhpxQKfu{{d_7MqSW2QP)v#heR_2LXBdj8kgW~#b#li}C=(#Z+M&o&+%)_r!Pn;;VZ#q(cJj5&=4b*2x&zXOi$du)8@lSXeq~fdTI+oTRfIk-lTf8Gg+mB?}I*Bn^4;t;QdcWqd-*~l$=?npGq`HPM0CYR8Z@1sgl*$zlsaQ6S@fpe0*3>z$V=nykNvdkA#a0C_-r51eOwlij3@;fQ#S}cr&|!@f`==M%cc}y30K{ubOqpkc6Q~9HL+YuRK%wnvZg@0Ya*2o0kPPf0X!24&=&~Y@gJ4dek7yi<wDWdK_WS4>#P&p$<wKu*`U**OW<QM&+%tt}Z2*<lLcuE|T^G2+IWQiu_5$~H*xj;1NlBNUd0fSyl?cz+;V3=bBq^`6EJ+r_HA4#mO16c}GXIXj$Z|5MgbIY5jNk<dSzejV<+^f(&u(6rVC9ANE2Q$0QoA{By#3#}`xl3(9_J?{$>i$tHF7bWEb_Bfw*Jp@N5pc>oEQsp{IaEZse{g?eLYe68s&E2`??iVw1={Xt6|Q1-pnNAp>Ta5UvG|gD&A8{xm97kvV;JvA<7F=LdjOV<c^<e2{+x3phieX&=k4K5vx0<N^%mExpJA4DnUZS@D#PU8`i6waBVzY9x~z}Op;!k$_{bO#}J87#BOX?244(+5GKT$r3i?ehihU8MNq=)6>uRg?_@q!7VTE}5K3g(&xs43x2FTo-h~dK(;XB6%sCPBY>fLM&Ebxw`ct^xJVT5T(3Uf4YF4sC1_HXNOcA-jnpAObo05f`p1b|`S9z`ABZLk9tB^FDwq_trhs1P)I}Vw5la!8un6BtyO%)Bim|^Dtm&81lb~2^j4|tjAADdS4fLTveD^k!6QYj}XE``RSjENDY4=b3RS29V_zAQYDVa+Z%3A@Rfk@|!)$Y0F9+H8TPD}-kk_M$@Em8d~OU^L0rRIbIweT|wdW_}0$il%pbnj7ROLO@3{1FqP9=+$iln#MdiVEvYn2vVZK)nB^F89t%^oLsi<2r<~)&na!)<XVt(0ADMg3X5MKpt2ESe!g`e-SR*T30wl{C5JX0ZYyTKXdHBjrheI75YK#UMeQM#sccuDwEv-rr+Abf9YHP?FTohjB5*WF3Xlw?uK28ikf0nKNeX@-rhF~s!osGE_LYnQ9HdjLxaEm;5=r*>IA4!H%6ydLmlprz-FWCOLbx_`9Yr+~(tlmUPs2m!O7m%{hv8bc@ZPLO3<&1P=bz8$BiG1g133Pa808=!g;3{2AMEZNCs%MTKzABynti#ES{kra)BkzrWa6N8zssSzGx8K+4BYuLTb!a*GFtZtRocUKoW@t;wC5&82}prbV?E;Gdb<!T8sEep=o!U7tiH<XmHuW#T0J31mavDYwXb>9(S-Hhc7b6k_ftKt_ArGk^%3T-EBdk6B<e~I<!XIb0(J)<uIfpuoKH?m2dh;VH7oifrBl<8iYKX-tsNvSl<BAUw?tO@E|>`Zmgw%oIGh%-&EWVTeNkheNB_O!nWw8GQ@{)yD@9F8ybztVC>isW?Xy790yI1Y0GWpKH8CK(Zh9!aKc6nCG+WK$_XRWB<XNA3GK|jq?^nblU2+)votYF&>m6<Aw9l5a)4EZ)-pB9*wm!hURDevE1rB6IL*RQ{QSb4Mjr|3O=qDm?e2PFnDDvKVV19Qww>qI(ZSM5Y29=UWcv`{$AOFRo(^(^YnISI#S5n?=5D!x*M@vRH)MBIZF>hn%Dw9P4MFo`jjm#zkM}|mypzbfj_+p&26x~a0sG9$B%>_N6vQY!oPMj#Vg9v;J8o_PAe|)})*8*bF$wbm><Yo1iIILlGrnE$t0zH)Y>V?08Abj>qeh{9h$9R?8dOe%MwT`^&BNKNt!1dk4pL-f{?>WW|49-DM(~II{4Sh+xr@RGm`U0WAGC=7|<ay2V7lBqoAOMB}z<s&@^%OSL6ErshvtTQPR`<c-$MRn!Dwupweu*Y1xf;64KSovTWH6&&?VBK)1W=Ine00k(G$^z{VcbrS>ix%l=8br=<)Y}Dlnb3$lVtrH!w*O2GCC>}4H;OGO|$+O$L_Gl;IkmZAF31LZ6O{S;L-6Zx}-{(NWS5sSQ{}L{Es^wj7OOsRdoU@8Jv8p_gAMFo_X0>(X+^|#jGyhV`bwZ=d!Vy-fnnT5aI9rj~EO#-CjE5KkrTL9XI1f&yaiHH_^Sl^u`sXg^vO*GDuBWw@pKq-GPf-&{(HcovAGiMRmH&k)pBBqi46?o?eSjZ7qw-AYLO=8UGqnA|*^vUj|zX6%TqpD)&zxkmM<WQ}lQ(Bf59hI{Xq2VUORV9MMCz4_4s&sKJAm59-0IEFt)?Q}1n-{vPEYpM^!}S49X0#5SwCBD!K=f!M1=Cx=G+8#K57#B=}`!OCUK0Xv66nJdh1IjLycc`q)@l&)I+9a-6eg_u>s6f|Fjys11dViZwnPo<{wF(tt%h44RN<vCzog-ly+2`dv*#p$e-0>eW-p#bli>+4W8Z9Ra2+EE?X2h_9x2p#uQgSl~gWF_!?bUkjF-n>GVf`Q`O@yCH0j$WDX2PRrgq`xbrFiVjZLi^Mc@tSiSnLW<^$E(43d38y*Q>KY^*@Gl&XV2fZ^z?bzu6@78PgZq}X3bne04(T|d1yIpk0>-;sW`#$c95_ARzl73%6`oP?d+IUPI(;6H+YF#{Owg?xEN6S)Uf&W&G?DlJ;Wdlhm#^q8d?dwm`=P*@~z`0p^E3)QH1D`l7p_PugD}yC;AbH5;n!(nOX*k!qx+EBgsa#gpr^wl6PE{`!vH*#*sD_=E`iRMlYC#&OxvXBGA)OW43EiK%DUvusE&WYAn~mV_U8jAbiYS86<BoEb_7P>bvMbH-+#lp)(h|m<4<4h24iKD?_t-vT5L&%}uyPKdH&o?g&T61@Ud0!17srkrCYS3@KD7O$qC)yxg1Pzs6=RGnH^V?L8m8m_@z;9)YaEydbI4ouYmNv%nc<*S6x^8gkeH|6vmYG`W)LR7b<DqC|GUy&Nv&>nZp6r%Qy8{9UytC0Ht~O?hJ1ip4LL99XGkkt!vgYy0+|i7!eqZ4eQ1HQ0>c7kACB@XW%~Ic)f-)w_#snKW^!NZi((5KRt~>tqlebz>ak+f2VsH}}-+Zk!$U<(dA3r8*RyjR@E4!c63ivW{y^V<9>f>w*f!z>p5dam@K@2U$i{Jvx_Wn(_hl5uaG}<8&dFM!Wdi`}=Rlu)VG43|eJOcjX}^TB5k@Ivon)9hSogW*JyE2?#5s7!(7458EUYp_x<|xX8f{v4EiJfC_hoEA5xH)at=p1Bs@hY=PJ6J@X6K&M!>NqPSg<v>k|9bxOuUp|rT$Y<Q-<)cN~MlPb=3a0F=*XfmtxPz&x0U|!xfA6auqOB};wx9Aq3e8A(Kw&n}JGDdrmEVo(Xqd=2_<1&1ykl}R3^G<cihg*RO_cE!xBy@efY8*f}0W*rw%XN__``dfiK+|DJzd#uOP^kr8Y-rR^I_SC1lCm;C^p*R1#N<K^V+UULCU`X})Adisu+fj5+Qknz*GMp-7!{x@%z9_pM6q&VY|j4cA1{+8o_~%_^mgU0a~AggFli-N*7tr8BA^ctn}IL(0RuHGbRliHz1;IHSkFpW@bQaooXrvJs3I7c(>@weYSVS|<!zz5bVgS<QWvDSC6Pkb09T&C+ZdMxh%+N38_+--S^tzbBlS~f4a>qaH;M0A?-3x*z#8i?*Y;{#wg`ZlTw<0&sbygv_dAKJ0HJEIIq83msv{XS60c)nGLE%3f%mZD+f7nU4LyJ1A%&_%Wcpfm#V#a;Fvq6H7Xwf;YNh!)&x8<z?P-%U+9>j&{nB<J*EUxwGeWMiAXWuwO%XI$D%6X~F!<YyIyCbv9Rkhoj{F%PfEN#8s)W#)7>o53_Qj)=VM#l`z`eko>`7?yGzRmGk#Xu%BiR;!HOPh@YX(odBG#O3h)E&E)0=nOtS}Qk;*HkaFG%Wxwg72pYaOk5>CFP0sknN35V;Q{FzkDOOIR)G5Xy;{r-A=q9G)~4C(N1<Cc+F2&XE4gNbIlP#n<J>%N3I))?#9=<ge4=){s+1wQ_Y<XVH8qsYI1KnQvpujkOE1z%*S~rK3sO{ZqS*)2k@ac#85Wg0`tH?x-Go0a<F*!xueYcK*L=|30X)<5C>qql_M);-&4>JO*}4k{Vm`>a}}2`rbi1#DRbx40VF^$AzyADb{#-0tQ!|iRh;opdBp8$ZdL1N_@XfQyj$j&m!+g1fNk?gsqg5-Z>s^js3EHZMGM3%0y<#J((YS6&3K1Ta(&rL^xi(y4S@Z@Ei1zaXssDs?$9o9pLr0>Z)a|Qn13t+Xa*uM$?PNszl^G7mXSWa?1p^3o!!p+7eCV;i?JcFLL37V7i{YIJ#Fag}#T<H!&emk}&;fYL9$hsWjQwQSdwqy!IVZeIA`YqD6(+E+3k5D@~Jo0ZH=tND#7E^0Ih(a1})!_}u7@Zo@kKCM>L#$1L~^*SKL=!1h_d<iYG}t=GXQB9(3iX!*7CS9Fx_+0t1#ScjRMd4(`78-PbgJ>`g9RRVlO*o2c=3y#I={LYcJTsF0kPC$%NIPWb=Q?QswhNDs(3K%(RC~in7F<gJ5lxPnu-~u1^{S(s(|D)BrsmPiwLx(TszB$%48<y`jyepz00Ea~Q!WPj5eFX{9YMl6kRt~2Th+~DoEFf-?A+zFNau%_^P8+}07Ay<a($}Zux1LHv;R5-1r4g6PIsXSgv^%PW2lTn+`SX)(NClU8{M<$}fhtP45Ibg>4~|Xwxn)X*2VfbRgz;Y}FQG2@zXGelvsFpYap<9$2_8!zA+Tm1eI}(>qVo~xEd*Q}>Il=A;Q089f#RaexGNQrKC?8%;CzQ~ZqIXg;T3%Pv97FPaQkQ2>zSay*%Q}0Lv=AK>C$GW<%l7*BG!mX0LfgL9m{4FNU;N6K@|@`U#X;#O2!pFM6;OXYQt;x1|AX!D&bX--@hNw=4!PfFW<J3|LMy&xkN5uL+>o|nF!F{qnT|_A-~$c{49tG_77)y91<!G1zuxS({=Jb=@^1|vjL3*_H{I^TsaE;J$WZhtP)$<Pz#OXb<aoehpu?^v*;zPl^lWp@M)&%3eNFJ&)>`QaKJj#rcHG1-Y(fT8Y8aI^5BeM<LG$w;j3VnRID)cfZ_i)TZe0OfU!8(t9ECzli3xQcX#b;0z`tYA1~7pV%OvP1B@_rL>rcU9gyHUfiEAFXo&-DU5;a!YvZEYH24R6$!~=4zAsVP>kd!~11~Zi7+n5Z-9VU3xJexi$V3NX^Y~3*i|H5yW4#M}7@3nf56I3J(Rav@0`QNgeC8ZRGLIAji5D^;iilsCzV=)t-Qyo<PEL9bo2VmaNKI2!oXS*?M+~X3J*#))E8C`E%&b;yi>Nf|js_u9cDnqRtWO7j!#JNXz{p2Gy6gmOP*CWMlgElObMogWBQ^F2qST2r&vnrpM~}T%9yn7V@hd4glQlu<BlmxObyFN9WcPlS!0@GpFB3;v6ZU*(^57wM?0du?YW}#C_YM?e;w|Fo$9K4+R{ofdlP$iOA1e?iGgLByhAf_hQD#U}MwQFaQ)WM4<i6r&wf)?BxW6=sn_33@X)UoNNX?48Zj7r}*3Lf&A6%Psi#sQH1+;lj36mX-B~Fi0iqLJ%)khUsD8Ly2<v99)JBZWMHj@LfNit}(+BR1mRGF$t9e`axNyqc@&c`YDlw(Si9NP)fk%$mxu3e0YF7*L1vd|$(_jcL&<p^V^`fLz$Pa8#V(m!4=(+(Lyr0T(W45oB$`AqCDmmz2rI$8GFHZr2$7@`3QUfajQ<wT0kq}JZOWKy(O33-PFanHW@-*8e0BYm?|K=oBpK6C|01Sm*UF%tf8jQYe6b~8MkY#?gQ*baSHX<gI<cbVeA*Mrz;MVVo@HD-hoA+&8$;sRx|aZLQTlQ7^5iaH?j(LwzL^QCCnXV2lQ2Bsf~e_snUd?^UEbzBhSZJC)iG$61nP6DNgt}7YaZhl}BzU&)C=*yPKYTJ}0G~^*E<A48x2e#zBhR-&nyz?i3j&K`nsb(l4*`mIYA4R<yGs+B!3I$wBucrsF57$bhPa-mgae^=?+FI5Jl2pM=R_sO|MzRYch31pdiKb9#%}IIQ_M^m?vtv1<P2qM13%;3S!xW$E<v$2gApyfqX;0-rOH!h;?7O4Xhe~ANzy8UfJhT?dqLhTtcMx;vvB?#CW+I7w$_T*AE)I^+;PiTj0-C;|0W2>A^DT$MTab$Sk~|hw@%t^AX8&*1?5{beyofOB1sio^(7CEFlzetZ|C7Zo<J5HtnK5i~{leHT;NI~ZSWlV~jj1T1sF<&yLn)E`UFC+<d<KNIBR1rA3}f=3oxSp>CV?4yeidigP=Wn>W1LY`A1(5xaf^)@>Q?|>4}wKDN#V`xZ%)<0Ms;4K8l4KC(UAzCgJs^?%AiH5st&FeLv|FefQ<$t!sFnQRnU6DZx7v{49N9!g3<qL>}$vvDEbjxt9ZUjn<dFgGz}(FcW?_4Ypycmfw3n<<X^DJF6_^f^RRrf!BlEt#UJi7(<vl&1S5V-c_%VUVHb#n7u3<1b!qCL!pF#tG1m1v)H_%Lw>kL?6JGcu6kRr?4!B&V#Wu))O#A}w<T`D+ok-?w3=mh91T$gj1vOQ@DiJy(fnksFhv)--W$&0Z9sS4+M-to>_wsV#1Mg!g>i^3rL@gq&6Up2~5l*8xUm!<3;y)IVtZhD<|Gyo%nUlyzFA-&^{Kz0Sj5$iAq35-lHw=LbI0>Mw^9T3&2$4N>8?LBAQS@t@2`scVvAEBDywu)B9*_>*&u^g2FGRRwIAQHQ^k;gBtGG{FFFV>6co3eL=zMefIT}oEigDqPw2Dxc_~4`BUn6+&eue?aKB%^#nWg>~bz|t^2tx~xu@VHZdj?l$XKkSO)hJIyP`POV#F)((W4WGbU8o;!w31$NxoVx0ZUBTD+~JNy*LF2s!qQ&SmvE56<cXDBiK=5)0IYS&k-XJL06<D;13>q3;Q2(g>~0GD0T37u6Zn%^+vueOj42ZKtIRKO3(jB>BzP8>T1#y~xnAwamkO1(U0`Z_qk2I_2r9TPns}NzqJ~SOH*q6nR=djse>yWP{n^LmQ^WVq0SoV7woPS{-wKD(&<d;cCt#q3C%(LaI2mF+ID0T;R97amz;Pb$Ao7BKP?lCqX2O8KJhci+<6Mz6ksy%R1~WVFg+5Fsf(;exf})-oTe3^_y!;1n4_Ww$yQE}W_7oh-KT1kB7EAm6!F$BF(IKU^Z$tJ$wfjE)N4j6|w6l$p<U!S({Bm)rV;u&Bm=x5^;VPL{OVko!{PI;pt_>V-?k2^e73JE+3GFq2aLp9Vkm!%{TfN+D0c^ttPNPLOUU)}GF|`ZdaoZBt1>Hb^?IHdNkj?o&{Ade2Y;*Q}`6)vAq)i|V2`ud_0wI+k`?xIHIU9M{gpVUUSV?0UMq4-*1@N=XGx;9@4<dHtN5VG2PsqKcYT$&#00k5dKgZ{#KbH3zZM$<EY7f-daO2r9D8X0<U1ewERa0DHu__m37|BzuAlw>}AQ6nb-VC7zVV|Nz;>qrjan)3AV#}Iace|Iszbr<9V&9aNK0aX9^O?AYaP}c^(%S=wYMm3FyyK!16A3v*gR5l14U?C(^e2t4p|nP!uzk$(AFyMq4y#K#_w1o%Fck9rGbtu>!>D$uXo#PPe_BA9YE%-Dq=2ni8GwMou6O+SVCGK%Y_eF0UbS3t9@f}~tCJ85iERNAMi<%w)!8IbQrgM^<q@VpUK(&<427deg$kigLOkpvkId_Z3<#<b94Pg1t~}%X{PEs9WM$COGgmyeGnxtdgT2}h5Ck0Fxya39k`_ku=4Xc4fGUXX#(CYLR}#<nKhUx`i>1|QR>vR+5!k<aX|A48tdRDYUvM1Hvofz#00bdpe2PFf9j%#OXs@$BrdPvmxCdS-%esf=|EOMVIg?3VDDn>M7yh`r`h>^rG2;g8Z4F<210h&5O>vXXX2+bJ0vJcP=m_esJRtdpf!K)%nD@{0PV<PhAyr(?Hx8h-p`L4~t+qmCeQ=Exm(;U1ogyK@ldal<44(3NfCqLiedAwWCL6IgX${3l2{QjpKNki;<q!d<1~vj<ky1~O740rq!njRTH_jDaf{Zv8x>#yBO`8x<lz~{=d9$0hBu}pN_!>O}dVQkXcPw#U(-NF~4RLHNL|Z6lT=n(hel7_{T>r)ipqq|M)^3y<aIF!9!~1C1X9li??~0ZuwRzc>^G-3w8Nd}5n1hfxRXz0NEw>j0eQ#fC3xk5CNCFPP48!8wXc|V=jwhuFIbKQaNPl@!Jajf(%r;L>65>A&k8Yoa5<)Bkro$lQ_u`Znk6!q;4#)uejh$0e!BbLC4^yA((hf7FAkH~=Rd4SB$Da<B*3-{QvCDz}yOIis?<Z9fjmHv0O4v&hv!j^3gP4_0+*ECI3=t_3oG+BtHh7h{jZu&PWuJORS)R@FDT_gvotun!ROL_s?|mXm{8XSI_WfH`MVj^j<^f2IChO*>Ub&I98+VRV+ER!O>z7q%+!kzbRO?%h@(>C=ckA8|1K4=I{>Sp7U-wY(!;#5hEcl+w5+$Fj`h%^`+5RqI&B5b0j>7SR3aPJ`(|ql@`x>~5iq6)7-MQGfY}oE;Ut~qC1Iy`JB(2-?aLD;vLJY-Y5$7CkRV5;fwjmCM>i-<y9Oy^xfQ%LS+?mCZ*^bD0f+l62bEeTQFTqq)UwNpUCVie8{{Py{_l(%taj&N{+}=V@q<n_b6M#3*w!Vvvm5K4P`LAsR4n!r}cuU5H9@VuyQeqa2Ae^j={W#Zd<WzyPFnd~2noof_XmN5i2Xt=5tMc>I2&piTc<fR=w2!j-y89!6$$?1m_-&Wm%Ii+OJ)-=eRHOqmY-;L_q>$mBpa|#ou?<74{L0v-ZE`lKs^H(3!Y;~m_f$B4F&mEOJ8GEDwI8d*K52L;Y@-HF5FjT~q90l$3UUsCXnF2gqpVo`n7iiB0=NbGtHM3=Q$xv$AX6a>$AY$XO9U+0>-cSM)>lvj@w>>F<*TX|B46-fd^L5<^3oKQzLQud(cDx<@5JnkUqm1p8=T~Mt*UmH?6s!;9peo#J0uM+ImK5{>%6G)GWF&Z2++WumDIX);akJo3s96`ZGVP0!~`$E@EAzBnSf|Yfi1g-8VOofLL+y1SJWoD^)NpbzpIoE7jq{>AYd&CH}2JB?d?-{4(J(yBC_7AbRa_+g;mfayyctoziP6-NUPZ(HNo-!9+Qb6_@`4EPCWmxDa$B&R3u`tnn1Dl#-BQ!Ks;P|5fYNn%Z^0HY|;z>Gak*b2LwZlO=x~D3Y6O=gW$Jg`J}<dSjnQIt8L^<0YJISEML7z>9iYckm>WlWiEY$d%G6Dr4$e~@NnNt*W|-_wNiE$?r_nT9tz;K-^a)636t!!Da4})2La%EXkx5nh4!wHl9zI9r{^nTHCqnGQMw!<EP*!}AHu8lLJY+g-t6+gPY~dfBT1`(f(eh48!MVGV2^|q$Oxs`jrcW2`NnpJ{>2!&4i$wO6l+l?I(d7b1#05O9D*g4^6tnVH|JJsj*>L!QSy#~F0xEla}_mO{PvxHfqty3a5gmiH`@t5YTie)WshO+=)#8VMlA+n9-uIL>dc!=+QMh1(I(G~<gN{EE^f&aH4(OTb1h*fG&X_Lgd`NQ0$*@U%L<XUw*1!=OQ{c*mjIjS4@ecP##zy`F7DJje0YZBO0o;JSW0s)_H-}mN@1jMp<&#eZuKp~UVU(Z_IpR>j#<xWsOY*YB*%Yna`iQCaG1<cX%DtGkuhVFGa^20g7c_1(p!6u8-~7phFwm;G70vwLbYlqdK!U`^^U}?T7(TEVjn>|c=1ZocrH34yvzl4^M)cmm8LAt`@T*Y+{?(#L2X-0C?^6mX-7c{L%}^kc-?iIcKTopKEycZuORnRG_m<`ThBh|rCf;|3$25i?7H+T*@m?=!T1U(?$8xCXqbMFon*+A?$w?ue4guQpUxEmz>v!RX7XHNXx~XzN%_=8I4<4jHfa>ozePJw?AN4%QUsZnh+YfelW%wXa!up>4)NaL&u){X$6XRb^$Og~nw#b^jXclQf(f<xQoEw4UV6lAIn`a#u#04R1BV}i2*^sVweU9tSyygTA?6ON!)FlVSpSsFOjNBtIF`GAvxlKAJm21FFjhpOajfBGFxcSnzcJwlSi{#!%1>>e^SKX!is8(C%8h5`76R7Qt_{gD{)mg$I_(NoTA%;T>_W=~=&CuY^Wsen;ggD@q(igpMbWQ$CA&0Zj}aVW+amC+r%(2PC}Lf{7NwK4U|5u$WN2J79c7AjLS@lnRD#KnuG$h2sc?S7Xz1G+y0x;pH(x(VkjtnMcGLCyd<(VCAh}_R-)DNu>N`0Wt7vq8_;ZsOT_DB{k?F6wF+lk`OIIE~R9ZsKmFwC;f#9<UW3o_&yfkZ_3%KhO=&Z{eCiosaJ_Fi`9x|M4;mXVL+>@q27!z2F@`8w6@x>A8pqTCV`>pa4JXr?lz)uzCQV=@_NIcT{6Vy@bZ+%!ZKjSHTqm7Obyc+P_eum=5X}qhyRD7UxTGnJadtN1wXH9cpn7BE4)?TLe?0c&NXKoXaD{p970LxUrfDtMMJ>-%|1*Bb;g{lP9^<{4>KLxW%p9uwwE^+(?o>2yKc2o<wlpCqtfrzZcH8^82PP$ck3+8%(nr}*P5MmKCLsXI?BEi~2Yj)iTIuNuq-_{hyIL%BM>P#VN^t$Qc#%C-VP~=APH%Yu2pV5{!V2RUn5mK&{1rb;BkKOI=3Edv0C{ZFTpS3LIpQDSwugmYp@p5==S(?Q8K27m^&uZ8xNh#O|_#=*Op67M^XJJ{l#zq^R6)U57{NCQ^K1dBHy20uYPm~9BEF8(!>;CFP&svrEcISl0QBzB$(RS^QPM%NYZp%%7u7|u9(2=HV4@rwuP<IylPedW1{~+d#aehhw1Pluh%y+UdRZy%>Sni)VG{GG~A>i1x0I0?J+=0&^cejGoGTX$|u{BmX4tFKBi0P7)y6*xIe-_nOpnNF)LJVliRHJUvHUwC}dI3io#)3466GZ6Qq+5<<p#azSQ1zi<gp`oAwn(mpEttZ~@BqTGEF9>bV#B3Iv3kE*VV|`lRJ*18Ms&ztZ7OmAD7Jv;Y?94IsN{&SkrgEbGx6z(K^XW)0#i8B$~!O#bkWBogw)E55|(4hN!M!~XVSTA0#G9rW@#1Df9c<D>cXq4yd<GKddzTCW7xLnI^v1Hp+3esPl_I(i&H*B6mFCF8x%(qj9egsUWw9A4nL%M{{`5dWrItEj@o1ozJqS|KQ@W5Ao%ua!*eFL3TfynEybcDaT)VB7!A@Sd-KtDM`5q#8Y~fbJB6y+6sb9HN?$B0B+s169Z+a)z+6|*QYIplvjM6Wxte;{XMG0p^7&GS1lTc$wKdq3=k5I!rs&Hyh8gE{Fr`ytFsK*yOvxw_ATqBL*Xc-;-nxB;Vnat&8C=L<ArUmTI!#|{*feb(8gVoqPbNz>mnYLdUWvxy<+upYzI?^T<v@SycF!K&A&b=knJMQuReWAS{Xe%%v0=!|=WQ#+n9CT=Z!<qy&Fa>AaJ-cr&v6)go+TqOZhFKpJ`zRj-KPgT0l;90i-iGc*xFR9P@)<dB=nYo0cmC4SKgh!S}AqfO=Pur5#ZeO9E8l5LH)x>O3sp%BL4#k!<g7huE)Bh8k75fCkqd+rYO$L5yBi%xLyjkmf)$o#!!#4LXoZ7-~x=-T}MHw9)#(d^-alKugmC~+FUtwwcJOUy}4GcD<b4Fz&<VxvMk{3O}&&JLlQl}O3=iQc>7S`BYT9GM-a1Ift*Q<|G(IS*<{O*`ea)qttQ(%KH=y<J>Gc$yLG{3KOMe!v|~jV048!TB{19xt$eTWZ4WDl-dqVEVi;u7e_*nyPf>(yCK49`$Q;eR;R@tL633;2V4IQiX(m<$*K4<q@x`X9T&}Qwko;@EM>p$cuC8&LNB$RxlNy<|Dx@GCG_1##i{*}4Pk0dGqR;5ueM#o2(hS74#D>{o>G-(CuzMU{4g#2vg65OmvZH6MKQx_Ap--k3SCB}E1r9?f7`5dvu*M4ZW)F3RGIS{8>Wk)Q<01-wguxE>hVcTIK?la;3gpZf!s!_NCYNsJYo@JUztVtis{Q_xu-dV&YVgS68*tzA#`;DELT;*5ldRTlQnG9Yk_E2JBT<EG;5rOg?5l6Ua}D9X{2YRk&4+{?Dw|pnblQ=q{L!)qxNvUttwPj&5@#CYAbn*+#u^t`Uc??5AT-h$<RibOWEJlqSnr(JMskO`lemuLl>eg&gD_WGlj1FBZy;CiybTbQ^v1Yvj600q*{78^cnGwl>L8KV-J@qqbBpOJo4edtnjN}8NOgDaloYa;k`bMcK9c5t>oBQ|IgQ>`@xi!WW>HVy&5m1bN%XDUwD+K!Dqx>t-DhojE6wk}&)%Z`_N8eGl~|!-jbmge(tYw<q9|M#$+OqK0w~-74)osA6yg7)({!wL|B4Hk4dqpPuzV0VO-RqoR79m~sm!sko_+r&xAl$Pz}P}1+i*p!EP;)pygZm`#IuWJ)TO5u{V*bM7vW!+J)qshuH!&N%6;#3yrtpBefX1DI&Bk?_6njEe*V=Ma7fuQoF1o78Hr1+Gxl(3bIMrUd{ZiBG)QY|zzay`g29qh3<NTeSWhnC>BP?h0`DcGl!7NHI&WB@4gw&MqC7xiPXGbpRx8I6w-Mx=N{fBw`?j6uGou{+G_5b74r)v;Sr`!j_i$bFi~!qDpjiuAylhI#;zG$t-r%aa3Ify|XRN4=J~jE);%)V=l|zgPtNVaiaihW^!@i4g?$Kde{GmF4{4}2G!;U(7TwkhrR(&wAMHcCgv|vUI>Q9iba&;CHa4`NtwEPX%9%{#603qAFO@8c7+NOjdG9KoW1)PR>N6KtFMvejGFY)2CZcMEB2yp(nk9>5=diB<rF5v(i1=n12PV`*Xj+hdh6-QM|n=%Vb$k#g2taS}c<G9PbbYMzKeF?I=T&Qe-uop^DM`M@r?}|hSy<-$@K1C{F8tt`8cK#YR#OJXAtN&U_eadZPgjYp#lE&BjTCW!58!MvG=){Pg*W08CJIG2Gb#hC3kF8MbkQkY?Q%7yzM%B{^*SRW7DAS5)t*;!K#@#UD0#XR<%{Z86o$0`XG6tjfu!1=cb71jc9k^~c#;hZK`Jl(li#mA{xvLO+zq=DS2kODug41X4^psLmC8AMfm^^P^7kw%UfU2)NVsnH~Q<}>AX1Z@um8c@(f^HVkmKDPUom?M&KPv_m^>w1u1jWaC+%C(>AvC^>PBJ4`_H%e-$m@W`jJloO(kLlu_lMd{cjdZ6c^3lo=`HJR2d&x>x=GxeYFT``Ev<NT$MXGIP)>Hq0CD<3_sMS5OFsX^#^*2siUOw>{UIe+n6WP#^t2X^HR#f8j5B3Tz+iBrGzOE=Xty#)|D#X~2Eja>sr?&ZWb*1Ipc|sG9CUU?C8c{DLxhQ<%rOZ%O)s6?f0b$M)(?qN&HcoDcBWdKb{fQr-3~Zp@cvaZRPOfmh2lk7GhKTpp=?WR{CBK0nR5wLbwn+iY(rz^mYNNEY3I&MZQ?e8@~?X`EO+LkH9%djoXnOw*lDZcs&s;l@r42YlF|lmoQN`C!NdzN-dp*R%M}faoA$<Fs$-aNcER2zO4Dq?RRrR?o3*r)H_DZ79B^<joXfz8CD!a3ycCfA1)EE@dt(z!B~4cH)W#t#l4Gw$+}g+U3g8~#&7fP*`m?+%BU5(G2i2+y+Tr3OS(mM*M;8s@enfr>a1m}C$J_w{y^yAe+Vuvxb3KX<K#E3*2wVUL|KA5g$5_9!VIPz;X;PMt_5*o!qsa7E!vxyw=crNbt=8^@pZ;+xyOxvT4N?BKIHQG$lM9Nezsv|`_CXM4C<P2mMfo|3szTHH!eB>aalvq;spX3TsGY%!?IRBRT9;o0fnQK}R_jjROGZZqII<YGULRU9BLWpq`(Z$uVOsePFZ%(BA^wJ=TVvLD0UWjAkh0W2=}vJiYPHBIO%sngG$l#6EpdVEf{{Rc_@8GU4o^nR3P+|UB|>2@X?4(3g|#5e8%!|HmZTdL$(j&0CSE|%|Du2^J$4o@%bn~gL?z}$^bZUfs{m-CI9d$7%n_FDCODJQE<wkVrzh}WR0@})``OfwMg6c9U69J5SG2bt_e3XU!;EbwXMSXeC_S6jFfanO#%=7b9M!FUyQ>8y#43o4>L*-~ZpPRq5k2=~&4ww1_2<{HA^`%%L5^Li!;Bv)<e#EE-S8>ks#VfjK=>7(kA%%DK`lt(#)?=3Kyd?(pmeYl`s8Me41fIAJ0XY}m$fp{fN;2hs*43zL!9~F4K#<3a{~JbsM_gh1yZjYP}Me(ekh_1Qp<hH32FjNY9Z|0M5YSD4Id>s$oyh&ikO6Q8)0kur$Sae$e{;dD~m98oKmj!Z#<FJBFnS&DQSUAxFVe)I@%->W<SJ`9OQa+l=-_#Q)=uYAq;@QvTGRLY#lO{z(Ac~jg@-va<2b~@<*}}55AS$!I=S^=loy{(fLQD*lw}uinZ*6AXf~N=V3lc?3O@#W+H!rD`(HwB01)tVvXwTJ-}4Z3z?>s;uz#6YOw+eFwM(h%~8_>#+f!w9HZ%Ko;)nd1!cz57-i)K8y_7srrcN`lPH#=z5NNY;SYL81}UJ%zv$aQY;jeP;a_?Nomp(uJRObqi4$!v$zcp{<v0(Ds|%mr&+@A70}1K<!c#FbkX$;@TX7SMaz0wj&cIkaOS)_&Cwf@ne|;u9<YhX(&*SOCW@@&=lIwLLn`HkDH4C%jYP=vNs>%;fRFN1>@r@Q%jO0Wl1UsOY^;O8CDMATcH`GS#P|i*4Ka+EryO%$SM8pt;{T{%#yh}E~FqTEXLxI5Jz0L~X!y8!QCumOgW9%7ZLdGi*u_-K0-=GNeF?qZ=OZO0770G@6mOtqL0bBtDg=MxcPqNqs9Q%&wG1?6c6+@GNUU&6mZbmEzxL|pap?0o%J84DRE9%X$dmk%x48m#c^0xdu#JM>X!`Ezgl9Xu)9)4R?`!v9oyo{6IWp?1P&b!2P7B`S@)ELNfT^3DcfyAOHu5`#wKtx1o?nfjEsZ?|q@D)|V98YnA%@05fhEX~buItB>{Guc&LBy1w;&CWlPmPv@;9{FqhYsH#w->Ouz!bpC)nTtgu2p8k<shTsvmKxec^w0sN_!uU9vbfwt4xvLY%0cFV6;ZyQvFlW=`2h&J?11X(%h*dZKN)~8OyrQ%O0zO!uQ-N<5fR~GAj;yOFiT(eiS|9JdSVEGSn4x_m#2EF^JOhoXAcA80$*_la-$ym(bIxS&kP=;&xiN+-sb&j?IR*#w(4rcJigKj+c=rY6P>%gv&v>6fQJQ1};H!y_?hYZ@Y3hP!Dv939uqbOA_$D^2+VnH?EP+W?>OX6sD8IY+gl@<oTC=>_%K3-mJCfHzCOQm?jBq!`y2SJ|x?~(70uy#q*`?tnxg)qQwT|3Ia?`0#64=Ahph=^XHp&Rh0^rFm-hMYwdx;6+8BQ-#UX72g8^$Jk#tk64%a%@3U7(@1?*dg>)PS3wwUWiEtv*zz2W7+Nft13QCjJjNA>J`<OKtHMVy`n7QIB@^b9Cmg&ZXvs{1drvyzK8#8@qoZ#Tq2jn)Q=y}L=&}m9VmSr!?nyi;r3_hJF=fP1^*a`Lp%>)#RQ*DHA)Kh_)?ARO3kq&ooiXUrijR1+;jQU?Qgp=M+o0_oOg9}$48Iwo6qzi~$z?iQyK&ts;$pC=wvLBPMwOFE(^#21K?0RBBfmUD{oh}sD!}natB;j*pT?|aY95juUqa@PaLYNh2=1~Q2oc1KN!Cp)_#04);R7gf|a7vxHCU7F<W@_bH1}<lsff)&2!)HOZqfih|JRehXCr|Dqd_aW>#4l=vMhNwuRvIN8eJ8CUSxG2bl=|J*iYXA<$PW%1a&X_D4@wlO6Xi6cSZl-TTQ&L0*m9m-tnjg#aogp~CnNk-D>s!UcFj%*aH?Obe$F`)1LL(9AW+d<2xM=&ozoeO;~A@A>CB~9W~hzMBa3*+Nf{aT14@Qqapijxev<t4(*aiGx1#79=;!QA@Uw3&L&|4rJKdlK!a?OZG#JOkhEz+)Z}Dkm2L+1V1fM(2^G|f^aBNLpE!ssU-qv=e68n_)gH5iYuHCLZ?lol-Tg<0Tq`%kTmul^SNFfKklahdg37dput}7^~D*kGzORs0rJ|@%TFy7}0R*Pqc$80ek#i6N+Bb}HgU^+BLrZea|Nv;IBjiW(Vo=y<dRe#Cc=B-epXBe*kwu*Tu?~G!&E9R_N#b%=R;P4Eg9w>{IU)MiU9JlsPKv9UN9VPpynVXCeTxc*Q`j@LiEW-WKMRoHrkkd3f7grvixaI<X5nN_V|Bf)aIucJ&NqeYMelXh2AZ+(#5iAxo{pwH&*Yw34OI&CNFyGEYf6>rm;Ffc<@Yev=Luj44?JkZe!=Tyu>nCRj-X^MEAjrCS1WhsHNY*mO97q{BXvlnWcx-9J7b7qNV^z3m(S8dx0(`SXsE*ZkdrM$Ssiyr&3}zt*<iLtv`6<>W;4Z!Ofs|<Osz8|U@{uW_<X(k`B;@1X75PX{{YUwHV7rY+?G2GKbvHWJBD<|iV{Q066i}8btwkbbOb}X3VB(kvawivMMO)?g)>iKaUb)uziX!Re><r+_<VwyRTq=`#HR0&7v(?zOL<i6#bvCdALQ!Bk3@1O!8S8`8SM7)y@Gx-{>lHklDfL27i16@zkbxde$r4t0T^OywP1A~lUF?Rc>p>P(lx2@Tt@1j}{3IrAK69;QPbV>Ns{Blwgt@1LbZ@~gnhJGrQqe*b`>&ycl|B1sIG3Sya*53~pLJr#&wzBJ-#OKW1qhyQS@jFwE5%pmw_UiOp(B<U+E{h3@KDCJqU1Ip+=l?wcy<U(5)qORvc3HjFsPE_v2IN&Q19fAvoo5HGny<*Q4am^DHN(?i*LD2p_riOQ9n9di!ii~=gZHC{k<&;gVvz)hgyZHVpaqp!Q(-=VOS)mM^VnqT6kDzxlMmYt(Pn#arZ;gls!Rb62iwes#-^(ve-{~R(<pI8Eq(J&@xSZDkQ}~_;X*jsFg2MNA^mh98t2K%njC;e>yWQib23({Zv*xpVt)ovR+%nP}a373EXxg7=eKt^+i3TE;GOqC5Tr2ZD#HJmhC3B@=C)WAXeHgA&R=7Nt7I5UVx>biV8VnTp^pNLT11j)bOXnAsYk1ps#RNtH2uwa5|vmd(L$$gxBtKI&0eFMPM(Yd|7NFC&(Gczou~&?O(7bu(_^-Co^{Q6y7BHV*Mt3`%Td9b0X4PwHYUth<`;;R>~16tSNKwJI<Tw3NQMjiYB0iL^Mc?c&p!T*x$N+j8)%nr{NF<lc9YyEXW5cN(W9`wjZ+qo563dyPv0G#xHKDsj=JnTI4o7u@djA={hSvPW_~0`7gudTqV+%FG<#)osCWVP6ntQVZEibISp-*<^UO!k;d253^VDJxoA9l6=W)?)dlICP%CV7rp!edKz1(BG}}-AYXGig|9_nZQ`VS#5|my?TmJYb^L@Ah9)FD>`rDzKW*pZ_7`YRty5V;WPDU#$un!e3wBxmAg=8ksTXc6+6&UQrlJSi2<8Vmn$c=|m2RFz_`@BH6xe`nV<m^a-ypFnkZY^if7~Hi<M~3&Z1%U1JP?y>rlOXWW<cIV&T8OFW&^J3etOO*I)-*in1_pN^KMcS%v9oX<Cq7|uOHxzV-B$~>dm)7kFs{S1u{}&|3Jy1A(L&XEVmuy$h`P$-WCJY?#V=I+N@d1GXiO+m;0i-`1?RtP|JvDBo51UzW$s+mz|wcd5T%r#CM9fZD0U-#CavWu&PGZG5-9w2>yMAl-YuVSU&_A;-8gC7>)UriQb)nk?@geVpdcFMxV(pOt}qMWU&l7=xBbqFVFW9UB!;qFHZh9LyW$wM5iboJ(4`rc1yfG>Iwni8i^pJ_?tGR!QBZ?_6V+a4f{%h3{ApB50bqTwg7pPiML5}8Q8;R3Ck(R-<zr;6rPmIBkIQ5SszXzOqyi^t1ZvaO`>$W{319$422RIF?_2-#<+lCNah>hK5u@BR?>JUqUS+!PCqNztJ1hX<m!pe^fCb7!5}TH||E%pqh=tujxj1c8w-gv4s9bM8xDML_7>xAEPr>^-z1q620hZ^c%pioC!EcTqcD~s{Q-BxYH?F$nK~L;y<;$_AO9~#_a9AKq&6<`86w)5!F)-sLUew<bHD+lGfcJOpIiWjsFL%N7o?4ku#DHSZLaML@my`W#Weo({7kd$7geuKRjj7!M6acTJQ`W@X5GIcPu)@sCLk6DEE=uKp&=(xQB^kQU<U2e_<Ih1Gq!;uTg;I+~=j*<RAxQYqy=W&FhF~}G(FZKzcy-z;fa3)oa8-cU>q9t*7smx(sYd{Gm^0P=&|&^=Xm3D(U~s!W%^dLaCs$?msubDi!=o0>{>@=pU08RX#mB1(&`_l+>h$k=FYqo+>JyOBNsCZ2t|7KSANn>Qb{mvkS63-e6}eso)g`${E<Re!Yf9EGLi40DluH>q*qkZ4x+Gs~sj2y)!}2&qcy-w2D#4@{VAEPQD6sEikQbw7Bvz{}ND)u>@<pTwykw5*v9K3aU}V7V?H4i6_&@Ryk?3*Pr2Uy1gChYp9s==T$^dc9+7;4l&2WeOjFOI=@>RccUyPHHq+esrC=9z*?NfmitJa>do{EAfLl)2+Z4qdA2WuPLyOY6w$^`Y3F^nx=qv7>9429rpZg4<~y_{_Xig0B|OQ065bHMBH3cMEZR(yk@Aq6uzM}>73;fQ0tM*aV)yW8*o?|9$$H3hwRi&QI~x?%nA1Lf-=Nu-oAiB!4St;f*5@p8NzodvH{Wdu(IUj!nfQU-%(q)o~nz;KC4%us@cona`@kTIZ;7YNkqV4V!(zz7V6=Y^i0JF=t6ER)`}IM8{?5BsEBIbMG1%b1P6$4&J@O==|3l0-=oe}5lVVt-1VPKpQ!VyEv*LHcMdRXDZR>xLI9EYB-M4NJb6^SG+#rsuWWON!_J%EnV?06gw=&Trj%#q>9i^XB`@H!#7z<i6W;ZaMsOUPLM@F$eB0O_#@*>+0rSf`SgioMP<X-HW~JT!sWjNbp(X`_}Wk{(Aku!wxcL1T{3kb7jT4{LH!M_wLMpW=z(TODRq6F-etA<bU#d(&jcHV!+4Fcw;lhncHQ&ARg$Dft8SPJ1~clZA-;aw-US58qJI3zsuUm%t=wx_GWo3Lo$A)jQ#dbefe|M`Z{TjY(-@-UgV$AZdZ|4>hb@rdaLC#FxO!S9<mp>d(n(TB*pRre{>uV&+dI9?mg0CtK8-~_GlS(YL-WGjyTyNHJz8uq)AK@H%;1?jZ&Z(cY7>-vUI`pqMuIgr>Se9tv(ui1s&WcElj``vNPaBiG2!vRyyl(KYqIwz2QqM)Es5CQkT_dQ<*=bO)tG19{tg_ynH*od9#|QyNs`W7Aq7`kpKcIPM8o0IRK=956(v80g_^cNCCN(;;}m<)lgqOm9>Y>d|32G3P)c@bE^f}3u@rdfeJxje!;z<u2$|l&U@~==g>A2RrtS?LSK!%HFDM{l$k^73+8lQwYKdyYt*u2$@)&7Z)AoW<R^ND<P$$^g})aA8Z;*M!1e33Fq4?cOpu@lhJWRp?pDiY@<m=;yJ?cF)sW#kI939~<^~yau5aa99H~XggOHhLS>|0v+nj5MdcO5FIs>}3`suScuW320+QxPu0Y>qCtOV6H*Y8|o&cECE<-5#TXQUSH@A+=!uqCy~9_K1apCz-4S$@50t7ktDF=K-nh^X40fZgmWNpHw&1!sNlR#`eV*Br!2D@%r2usv0nYOA!B){<oww9UlO3fa}W()@N82nt*XryS78?^koH@3eJo|4S+<1LVqb?`mIe^f7z*=Iqkr=}25ZTaVZ8@7?MdS|6)ECC^kurw@mi!b3C$h-j{hHOo#o5_vEe`N-p$y+<Mn1VIo4O{Q()p!sr`M2rRVgkLG-q45j>QH^5&t<23}cM~HhJ=Jkg=Mxz{{8F;qbrerjDRn|gDZg@dqEbLq$3xB!hK>}p!v@3y5F*?_(lS&4A$=oxvyc-Rj}jc-Gv^zHQb-TGL5CXhPR}#CP1161r{`%4?SNw#ev$<Vx=M<nmV;sn1UpcvoZbxzNpNqhC5nKFDXO~dQRyRNxKKI);qSgf+qnY-L=h%TF+}CJP^Ya>ntav=3SwYmDrIL*<r-FJ)!Q<%FdO@7*LZ{Z-mJ!qnaOcaF$1E9Ec29<ozkIkqlRyX*0GP_I$?^luCiEm1I4vtw5Y`D0>y&SuN_$VU1F;rQ+xGX>5c6=Z|1I!GSl8J|HpgS&RJfyv#UQjj6bf&#r3<~eH4F~rWO#jm9E~je?Mow;`g{Z@iunkTcp=&@1)(-)^fhquN!;xayXn??fvW%n)&IOC7sRO)tegwd(nXhE<2Yc7H>YD_%|C3$9qgcVfb<BS37O3-PHHx%P0M6t>vfpm(p|EEjH&YHLaKP)3>_XvhLcbOIH_5lk&R^mA9LFg?eZ*IdiJNuSefbuk)rjO4K7eoJYfc-aEg$;N>SLZeE@)v$p6?v&r~+oO>3Nc@MAZ>K@J)u-=W$So_tbw%SYdt&Fo|mblb*iQHfy7u|it!!uUvF4JlLHy+1+RQ<1E(H(Na01?g#FL4tZ-*B|nG<$@jIgzpC>oxBUwe-$g_itFJP=IzD34^I}2UfWc^N)L$X(3T3G%`_K(x=2pwlWzp3_}V((6&tyq)82va=RFfJmn?2X`8T3BDtw<6Z~mGw_x8EKk*}tFf96b6NK}w&dYX@G|#%n&?xLY#(0x5&%dm2dAV?4dD=~Z?V?@&I|;%;-zA4saiQLH6&gtNdw0iGe#NJS!VT@icUg+c-S@1A29Cg<@y4mN(_CK`xEC5Y!i4#yuwUg{uH^xDhehL*l24Mxa~$W&wd}Ul$Z_eo?4$$>FL*whw2r$v{@+?_2J_Wf{<m7^+hy6DpSJTut3UR*tLi>l=0ND*|6pyqo+V-5S=0P575hVxlwwaZX4vIPwwy?kxVNZT+|yP}dO49Uumwe$%%AVz7FC=E5`E6DW1Bo6NehuA38V7Fp<RBfzA+~d?bz5LO@k|qbB@KveLCB6;zfFNl&?^Qyx?m|WpKwmw%}?tY3-eIbwN4mVna{nJ?o)I>u4F73O(*9f6mjf9=b^G8)=&*nqXVhFk%K@552LP-&9RV%-UW4GJjw?U3(KdeU25+!M!$2Fw$6}Lg0gaSB{v-CkO&{Qixt8x>cmW{M3AJzD~Ozi7q;(vd~JJAS+R+RMW%Grju0KoAk;?GS;KDn_pKyZT&iNhb^6z^S>(=EDK3Mm?V*O@L`2X%3L@pO{u58tdQ%c6N0uG$3-MDQ5s4Np}MKv&iC%Jji5jw@}ZUXG*P_s-5al+iWT#t!X?N@CP@3n1i3gr8fO&eh(~^p&WZrg03w1NwqvtKD^yL)Qey@Q8W^zwjZAb7f*wrRK!XRc5;#y`ApiqnLNFtn7yvU?_6Q0U9*f7bVs<<MJUgnVgIQr53vX6!>`>}byJ((r6PGOs#{>!xJb!aeWJIto&s;Z1Nea%!Q*cPO3zbD~@J=bW=wj@sNU~HX0Tjxy&n#S;l_}140dDOR+MGZ^azKf_U939(KR<<upJzA441dO!dfrp4t*usTr(LBP<ENqU13Sjr|GSrIC#$KO82f97A%bWDd%+MXU<a9f3R7zJ(kAn(HTpTP@!)ueKUPTctw-h{+-AC{;INgoZm5%F7V5dAkKMH8#g;>In%}D}he~B!p;9Rc5lf(#IDMxs$8pT8%FFTYtoF)Rwq?$(UuGPhTBFgLtMQ;RpCws}EcBBQ`;>g6I;QEtm^>4-K|5rAVOS!>lk#{l>{c-(63r4;Dm9io;pZbt1IhapQ#+MKomLX5ly>TbsZvWNb1X;GVGqrDO?SJG?D^|&swQtXo7A^4hi;W`zFWyaBEA?mW_*M0l-?&MA1+0eYLZA8Fl5j$mc`QYY*KopS1x3rYFzcOTH4;*<*F0RP*6G>fJp-SHwwehBDoVVVR%6WC?Gk(4J!HQ0~V{*@@L5`%lzdlm<)wmg(|(WY{l!`rqTVSrM&jXGRl1-hao~6St5NW9CEOrqXtR?0tsNuPqtlzHYR#f=BG|ieJk1LN_9-x2?VjN+B<~uar}II96=D=Fu_z*_MD?snLd{#KY6%MzOqAbgP{C~o{2jJ<b^`{C*_{PDrS;nxJg{2G~2KH!<|SvFWcv-T}qzqZ^OTKd>fyCugug*>5y2VQg~M<8zvcp*<5G}cQ{ElG!!sYqXZH%XrV?A9mLS#haxgCB6EUOQVNOt)$)W=%lg?Lr{m}%+)wS4r=+;bNgdw_Be$b=XuC*Jg&3%`PfSisq-cIB2~TaA;`zdq4hj`I?UU%(sWVBulDN!jD>QLBb?D9dvQsF)c})zX8}w17TzWcYC&XpSQB<~yYbnu2@s!9B2+dFy@Y*W7qXL>FD_Mpr%`hBKOkBiX-rg(EPVM#RF3DsNOn^D1;Lgw#<Dt&ou`|BdqjzphsF6NW%8Mpiu*y-c8daaGa8V<Tm%J^Q&duR`P`gQ1*sXwNUu$1Jog~pV{`Pj-($;09cH;R7ts>9voV3`is9`B?Ew;OH-jppaKesxoCek)cx4<iV0k;!f_ZDAt)yA}Hll0QnE${7aKRb)Zp-SKa8ZWZ57wJtE#(QeD4o<@)ixZtF8wIo)Lmv5ZDZ7;|=az@*yN9JZCPJQ+5{r~K`>iLH2;8mL7VDKDU>?+2uh#c=*LEk?a(A|>$78EAZ~yPTr4DENZoS)KZYyoLk|=2$N=x36q#HUP<2&^~M_+pubE-=M#bn}f6-G+cW|1QYO6P8rKe_j2w~xK9(2era8Jlxn*`DQcwR6jwi=X2$K7BXjyyl!ga0Z7oYrSEz^Z&#y?`-*{9oONfG=Q91K&0ozwYSJ^rEja#6qP=<VFb~Np82X=F?{6tceqyX0&W?*!5{B(Icsh*DO|M3F15gl5(6|7g$Yi~JZhKg{jcM#+}O!pKUaK*5*TC3@y+(JG)ekSy=<|Vhlg97tt8lnLsI8^#+H-st&{>r5zZ!~FoAJIG$#<qvvxUWC;8l2jwE}2dFj9PK7V&+T(hos+IlH*8Q-5Z3tC8K65`n@5sR`|EY{!0ELK<lW(z81ZmWZyeIyl<zUv8|To}r!`%^ugQd$^V<bOtcPN_BFYegcO`MgxV!QLq;jC#I9cg6rARl=CN=+gGi{5qD+y<M7~@4*Vg!DBLcN7F!b+$ERsNu|DfNuSclOP%dFf>%@uu^q3@hKU>p=-|Md2+)BsNp)lc%sD`Y89);i$dtqeD@5{mq$%sTm>$zNdP(av*WGc)7>P<P1j^LvjYe6AXS7{tT#{zUm}y?TV4Ym(pasjcA@dlSr?$(b;mLs1HYju!E|vozOQAMr44U}a`<s|$x}+-vOYy2ZCArbFkEvqr?Ru%)<zB(m8#Vn*N<G@$m%dU*+qkm1t{wCrBTr0H+QrUoo2JfJ7j}c*>OM7>$z;J|uCx{AzF~4vC=cdyF&opePn)#zal^rljaCc{Eo={kDbKR`!7jQ-qZHCe_0#OM-i!0Rn#=y;_67-)O}l6#uC6?{6o;(t<G07pwJE+xiaEB4#Tv~}o=P5%tEOvzE2UM(<XH+T^BPJ4sf0Y6)SP6a^f3_B_Qs~^l0upvaNIl8A~^^ubwm#p3}68un2iAXXK%5JV5Ej&Uc#xxN?45aJT3%+CJl@jVuKx|Z17Vu(HDYxo3<-(Q6mL{3S!8S2jI@&L`L}0z??=1SqRiYjrPk#BL|ad#^_NBrIb|T=%{fdV+xBabd6jt60GB8+5j;oaGSu=2-2|w1b52xO-GT78{_CCN3QbtXi_JnXP78{9?xhrNjw;Av^VIgk^3YGg+@fBlxd`?S6`gLdkkSV^F%UNL}r>yV>3E;yq{GF5<)1ISeG?(9n!YC;8kaXAoo|(`V-fm8?4;b{6=p^@W>iwBX73+sr-nZx;9T0_UY{M2#5XUqF?{3<D!sQ>V&f+K^B)Nl$nUaT-LhobBsos%S0S;*$wi6@!TaN2!On<0hDgvoRCb(NVXlMe4<xtCILn#M7^8x7k7V$uwsE}Hi<|^gF@tb{C70-LA_1wsK#FFp~;%hXl%VZg5q_<3O2wP;RYIFU?GGPv}=WtoRrQ=;Kaj7IWM7y7pZM`F(i&v=ptY9bhP_zqBaDgg&|RtrcX6W`tegHKMoQ@2_nbO(veyWxjQyp^R{g!IQpTBJhuupj1_+N%5GMuQbBF2sJuEmKX2xX<usLsSuD4-tQ@nrxL+N`UvMvKKtW*`O;@*FeW@CiJnnzpzB)<e+O^c2<~mir*v0aOMAAvV-#jA-4KU|ioLX?bpUD*mS7!#Jf+I2w9LQ{?xpFI)|1u;)2kAH46WC2j(VFa@4|&F^%s=7|E%+mTL~6O!iPmj(+E}MtJA2Zc)Ho2*X9KaWx4NBl^3}<AxTUtem09-HKQ>v{kIM06-d3zpX3lbG*weYLMsJP&LZL*+JT!>FQX5V;D&?N~mismn$^3S>+UogcADGZ_stL-&6^;+Zg-&62KmKXvR5;E+0kWy6bT|4fqX8g*0Fyuf7#fgBMDmbKB9i6d2Q&i<(T5PEqzEOFiD-_(Fw!8Si~<8AFat2a004R%Z%=9bxIUU>pmgbV9Mj@pc-S&gi;TA-IS;wAKJ;9evsXytL*wK>e*rOdU!GKa)4Qdt2SxOyV5Ox+dz>W=L51Wa#^E2sgY#K<FAx)NP<?kHAZx^<MFKmoecvFG(x<gR4KM99m}fw@G(vmgn48`5-{>U8?nnxfS1V3Z3ngc;BijiDjti~1s3DmyoLhX$RzRmLKO7;_A#veIHnamAsM{SAy@rzsWpn@9`!TN$ULc9-WZq)P{3cWAJEh53zd4Da)ShPcF#MMmH`cX)@;KXFg`Y^mpNu>(@c!<p27^o`k68k<n&e?s7*SS~<L%X3f*V4l@K3(v{e*ViAP9NOM;vbrTK26%V>87qT3ae(7~5xoXvwk=?vq9YPm9aq^HQ?=QLyD3DT4DuEz}eunm`_+4GJKD43{+gITH9_A1hw8=GC3!V8J8c%GZf^^F9S@(?%k||JU&`hJUuB(k}5$@0pA}AV%(hU@SI)WkYowTNU`Ka|b8($PH#<0JFXsW0%FZtbk(l-5igQHAt){(&Z|ix1grYSEG<^0pJg^!4qT!6dR9ue9P_jBlohJUp8v@U;c4Uq8%G(E2bo-6&`$?63V=p=k+o3_k;3G9SKdv^Eg(MB;1M=rjYneMq@OEsAfMVBIa?4hq=W*X)lkDxV$Xg4_G!#b_Qn8B`p9h2$O?c{%6ejE!c9PvN<G$A)3i)@>$hqn#<r~TOv{DBe9B@NmA(=*C)Fadot2P^FbVHwZH+up@m(1m0Y;%VIav?lo!c27egC7dwVSokYRrO#*e$ajuqur+`8|Td-$LY>y7rgKWymCrm0riUSF)M%E$eg5S{snl93l5uq*(yN#O4>5pQ{C3u!9M9!bA;Bisw2T7FP?H-`3P(fIgw=2H}Zs+;W6mt=2k$SDH6I#$1FNw+lWHB^uZV7_YI(>hNWW%!aeq=_;b)?C$g=hFT-v??vw`F}i5JOgcA`eK(UQ4qVECdH|ZC|yJC8#i*CzwtgCm34PD_$lhwf&?aag)o@lBK|9KPl0+rrr+A#?+4B}qD=dj5dvkQ-V((94VW?;L?``3BXr$(#l}NRLx;hmm691Oom}JQ?X<iO?1l~?F2@NegN7{WgbfB}8#&{%p&u?FyXd@7uSAO+fiV~>I8riWNmsXpP#o*+ct24bmcxMaN$R(IR>YbYK(YWPgU)HS97M)Sv$FmQry=~GM&S()24VW&uqzTwS+&A+Z$=Llu|Y^2fjx2|DJBjq-~dzN-&3Frd0B(XkZ<L&3^`1s3-#|Y3roit^69qN!y=>vghLyETx2fh*JYX-iis~%olpP9XdT%UMyCEuuc{9ieV0|XNY_Q0OC{Y0_kv;Zk%*JcE0lB4g4&7^N3r8Z0pJjXWH3hcyZylAf5^MLFmO&hPgO@h)QUxV<&P}9@gYQh*Furs7T%v`ee)od#QEYWdbgbt1sUKbeyfUtHY^MQIY11^{Xy<O11hzu7xnzze_f4?hO;?9xa(Mh6~6Ofu=c$X_SC%aJ26!>Zva(voUXb)?CQhTPlwA9yVDBPSMAxNMtdn|g9;FJLQFbndM#J3_d?_9HOak=W~Nb8v4l>%{7D`VHACKK)Ebd<G{Svtb1bs4HEoaDEiw(unXy*#neRqroZeVcO}Lvl2!mY5S3jlzx;Ew>$roAiFtJ>(<&zwhu#><9DU(3}%Tb*SYosf*>~Oi{*r_Agp&z_FF#~1(((a^5k1tmIKuov+!ec-k^?hdkwhES^^?bWuv5+Y^tXO1%Z)$~psVZt80mu5pnlKmjt~y?aVE1y-VzKdr1#<mz@7i=LT&s)RJ~0k_Mjd}4J{W|3NXrO}F$P%P8+h_6QNu?-I~rYuj_GwiSu-|(n^x_@gX0IahnKzFc694(yrr|tHs`dg0aXVQ1|W_;6Y3oEE(L3ZLc^9(^b=fqrHd~}-f*8CN0yeh{9n6H)k}C6edZrlAlI!IEq8_-xTJ|PFu~t#kA1G&&x@x9>YBaTq91(DSio*f-sYm8ks%m`gwJRb{JYzp7)ECs%``gaE!NlOCi=&)<|O_8`UDo*j2b{Sh$+VBdb}3XaOzr*R3+6KY<IL089k4jLu|(&atF)()|VMgW|9?iCm~0-jf-?BdfR-v00q4!q8q?cg%*#5S&SR5horC08?3kR7`vd~`+MvM`g<5R1wSO9@x_X`%ksw!ma45w6~=08uGQu8fB%EEts%@<>sT1(x_y>B0KdP(I4})O(D0Q<AV6FjSLIexeLn0h?dv9|&tV>pxtNzNS;C84N4*DXaZepp`5k~!v@+-bW<@_GAp#ZQ%m-l?_FC5c!!?Q80y~M!L2N9(m)#H5aZki*<vw2BMU5{SmxO=0cvGVwjMy*k{oQud{tkTU@$!l5TW$5+CUZKg+l9>F#k0dIffrnXK?yHN>Tlo@P@JhX0VLCd5^6ehJ5_XxzZ0c>pnrwjQQ?~1S2c3R6+(U|Fht|yO+jG2>5(`B`+wqC;zDMW=1H6~gKs>I$dzT>`Y)qagYBLyNxwYCNofdsD7T+;v#D4qu~;@)EGEfgNK|D;jmMpr2bB{iMgM&*K(&7=BQQU6ry7zHq4same#NfTY+nF@HIOgxz*Z^gEgBBylo{?=>E^{dJkjxq6i(8h<NsAOPJz!a1Q!$0RBAcF3xrXdb374rA5htxIC7>qX`OonhiFT5o5>jcZ<BypbCQ2)^?ng6Kldr(hgOb!s&fZ2I7GQ!jcI-`8L$(-N%pGQ!&%Dn<yQBH!!nXv+hsn%yG5+enHWW&!=eI-)@>fIuib`h&=MI*+zw)iGra4;f-wguCYQ(Fr$GLs%w7UrU|#O}zbJgHj2-KAR_clphFJ9rFzDLh4o6CCe8y^-^o++35Ar50$f>GU_Kd`!sYk?NY;RnFSp{en^YMUui6GZ*l-vR)K064vy^4aW)6=!7R)1bI!6a%_zSSqdK}^`&JOUD`ART>a^}n)eo=2C-;m%*c&*S<=n-&uos-E85=`w=<etL0GsY?lTAU7C3S&?y_4--FfPmDas#HO=QO#JWX>&w?slm|}VwCZvCZ4P{R*s<;+F4r?*gvLep!_|3rPqtVIhB}5YM8b5>?<wNNzLc}LH=*OZ&`N#f`@75!;cybkZZDc+jCP{pWM<_F2v_y}Bn-2U@zl)cYHMk~pX%BwS31$-h3XV5p#|=rW8w5V4MASl@x%?$6=n_w#!B2nq_+e!TIwx8VC_SV?(7q_EZcyT+llfxl#b58m@}SE4>b0IADN^>mE+|zO4hrkWP<s2lWqrbm~a=*hM;vA9qbV9sYZ;D*yl{KDz(3S2pkU0HuWctH+@yK;-Zne<sV=cI+Cc&@FFtKtS(#ywHs(0RyU|t8~Ynq?LS>&(5g=XaMl3aLa>||4Hc&;obYVi6xU%+2<7NaxYNsaa^vBU-blu2HJua3Ey0yX!|^_7JBPGH*=oHY*K6Lmf0|)k&WIwhTpf*39?+;O)y2TZ#YY(Q9}2ueHlqXTL`Lw+DN}t(fs<?shi6v>iZS{I`?IZBkC%=jdc2MK3!(!wG>ba&ig~yk1)nrrdwS7B>;!ilAY<olT3<O>j)VIZ)T)mQcmUcUr_XJb2oo-FDRSyf-n7?y^H;2^-#d_X)F9ivWp6WlL~1%D&+XONm<)B)DLehlfULm{{8C!YXGz!{voqEx*4eNpFUd)1vi92{FG+#1;{qO6LAE1mb_OPL3$`qj2=8GfU6E`7t)Ber*0qV9*v)VyaIFfs8l(<OS2U3AOBuy=HhKbQvglrrrAJ5ACd}MuB61KO;6^sh-H$O!qCW&dL~S!yj*Xj>9Gh9dn8p#HAFvw;xEw^Wf%ou}aNGa6le2~TNH=JWTiHOllg-y<H?3`>km~v@f|v?b0-=Ie_`}pujrgRUo=@bU0Tn;KQJ2;!4W+|xB__@gS&^*&gUAP*gV`3U%yacXP{E`b=AXn>53TV4#IHmS6*0H)XzOe7W8Xx^6q-Ak&iSS!yQi|bO{)7*y~IX5tCP;M%Fp15onBIjT)>X!VnAsi5h&fd94+leZ)1*547~xROLM%zTP=I#tL8+2x?}TraKq@mbnWe(n66_|N4c8jN4=$^UQ(1%`zK1B-d;OX4hipl1yATzxKY|wb9?_2|4@d5t?NNqobSx?_cmo6^&C0ohou#!O&X28cBmh0shxhQ<Y+<aRbys*kYBz_m1p)P`OBDZciu6VDF|XM1Aoh4GUx4QrmjP@`6ndRn=EZ@e!!)}0v)1$eBR7);-!b|rP{)>lX@lEfVZ|C#6XCScS+UfP)hQnN!#c@C@09Jd)dT8#m(H7MC7<i3sRoNM+wM}(1}Wc{J69~PJM6>@5LWOZ8}-u?j$0y)I1&A-1`U*JB31qHNrZkG2Nz=Gu$gVHOnh`q>4kwsLLihM5p=fgaa0If_Tuugkr`Q%UPn!wW<%+GwWCy6;KlLhK^?SZCW4aj<Vu9e%*cCB{#o(MD`SWF1g}qi&#1y$;Adsz%Cc0D*=2t7wH-|_n}96?}}-$?@=4o9wSBNhj|phM$N;7@Bga@KCCnJ7JHW;z#5$QOEAg++PwqXCpwuOI)PUdL~<tOJT<Le*GbbaL6zMK*J<~kiZ+0G+Epl%u*fa^c0zNgy3TZY3NBVjHa@RAj!g}V6x(N}>(<=k1!k0(R?MHeSDTnYb2N{UqV7sr02h)d`p1Cl1h{qeBQpCO%o@pU=xFwSH{-VH;h=zZa-!pKGP_bB-*&tl^3DAmpJe*uojo+M6DsM&!g&hrM_26tJf@Q7TxftQ3UC!oDdboMi+Aj=2OmCzZ6W<+PvMM5;Ck#-E3zh<D>4{nU<O-TAJ?(nq#w2Kq?}$F9DG*U#m4j<?CXg|Ojm$$BAC0^LbVJgQ^JKTgFn{8%S`I+q6*IbOgz-lKdiqGf3@34-&+e^>&0tFqc4Zr{!}y0B>MHME~Wf}{OQnjwj*6BXHt+fm^JF4vAy<3y1J|YTB~oJSP5uzJFt==8yfD)=};H`L=BmcP)Oe406@v26uA}>y3JQWr~r<siUU1`UmCS0)e~7qK`4+nzRKxEJJI8}1_zjbsSqGfrrI?1WVuqp#2b6VF@4*F0Zk-Xb}kSH2gn<^!|Z7wJe-&*MJPcSNmznmq9uBFu}DNoCLJG1s{<D!+Dz$7K;A=X1zH^BuC;bB{Z=>C?Je>;+=(j2=}Ucl;+F~kWe@?<gube(43FRH=4`o94HlJ25UEgg9QCk5i3ZSyHk%$~`O0lvtyHw<^Q<i<E9WcV%0<N922klvb}w?UM&_ec^`F4qVQlt{INpRq^UF-kcxAEEh!A`0LC?dQR>x%kW4Hbc5kPTZc<HY9PFD0&Gapu7n^Gs4WRgi!-<uxMn<Pl_-0w_D^5^D>v|{0C5gwwAp2Qw<t^6UU$~a=zKJuUPPR2_=*-mJ9Fu}UdekfnhAWz0tOM?3)J@(7jDzA|pNSCmUOge2>@4k%iz}UqYviNUMXc@w`_;w{v7tX>a_(X(ZeDoF`n9tQku|G+eShV|@oW@niZ&9juO{4x>V6(`!?Kqt6E&i1lCZgLcF>lCRIK$i1XrrZ7{c>0#0M86ExKPNFR?G$5=!@*nx)7y*{r07)LM#R8N+CNnl0fq+(s+PafNb74DF@&-!Fk+oQL_9p%oWOTsqTN6%q{Il+T34XsxV%6R-%-{((O;6r2?|d?z0(8)j*dCKWK~=IetgrYgoy0z>0mZFM|Dix1CWIj6VFPpc5WFD?%(nk}SD|&9W@~8m71BvN=3ywL?EMUBY+w9XDVHO8$~~H#0t5uAEfM)y(OOyWCLsUUHBp>_+O2dgVtNs_xMM(;Ns1w?w7(nHu%gc16v?&cLFNS#768rxO$}X_{8beMik-2U75}EX1~Fo&~)l9?n7hQS$ocK_4_b=n}-&VmWD_h&<wYkx4&c7I3YkgHm^7!n9Qmf~{TdGf{g_uuDh*o=}VVq|95}ndZ~Siq@~5-SnP7h-^T$k5>MPf&4*-43*#fbdO=doPn?C&3f8AiMtCE5T4uqoCE#Ec^!!c_g#><eXW9ehbjP?(cCFZPN#8X(=!<Zw(TMzM_P%0_X*+7-0%B&Z<O?dSw3f<vD)A0XutLoRc9-KG9X3p4I>q^lpEuQH#mMMy{^-Rn?i7wlO^^8&6g4RL{w;fF)?oynRevn=jl^9(-P$~<B17e=`pThH{*3LOMw@5fv)Cm!yJ)L?VGbE?9K3cRU33O<2fEn@*0g-<SCZS<Iwt9LojZzvV;_bZ^N#=5htL(W+2UE9f`-HhDUMkw#oG68gFn=hE!d=N)fI)Enl22E}Vc8l>-lo^y`iwP_s7RA$O3`1cf@3&zlRN*m%7lPj4w$t%EppNl#rs8Z!63O_qOPx;2b=ca)ltZy;mPQy*f2vp^F@QgP9wU9fs?h?k7w2bqgF>VCI-3<|Sr9s~TlCP3*Sy|klTR(j(NCzz$k@}yG$#AaDM_RMp;dW*MpGqcyeRNy(|&xm%|LX9qCu2z%xJ77;*7?iW4N^5eBkTgTs{Xe;sCk#|g<qcfTYZ51k@&Yv3X%g<bmBmcOUlktRb&9w-%AuV;PB3|>D8e;c;J571EaA`7)QVi~%;jvejaUX0fCrj-#&;`KFvogaN$d5_Hri>9(7q9}%wbkj5ZJ0U*IV9d@iI-<e**lYC1!OktDqd~o!|D=FzM85-d6<liFMEq>N7SB^$+u;d4t79k|mV706q^#&|<`1t5}4`m-krnS!X<~unBNUSBucBwzfeMsj3Js`{q21#F;G;>-mfFth)k2^8ljvT78^O>`{`~JtK0{szsCKNVo#EBjVbA6Wfj-Bcj9KY>8RBvWDQPA`pVcJyuM^-AkCn&M5z>E>6cOUh-T`Q}{*wcPX?+u>oFBkW5{xy}q}!<tug|x(S|4x~2Ib!}SxuhTC^-TFlU#mtOr5cBF+6|1cVWl-S4&J^XUg{rJ-vTxZj65)tE-uCkZBE9jT}Yp>E$nc8>6_lu&H|A?6NC!+EE#AG=rv3{yOLDoi$&X!#Fu$O0nHYplhL#ep$inFTMf@>Ios}BrzdWl`axk`Bn{IKVg@_EC9IpgOwDX76+>3w$gl-HAD6&sOS4*wdzH$Ww>3<ng+yqM}|5{zus1<RO!391ehDkF;akTUl_lXz3^VyUqtz&k^^pUe=#XpR9*pW<Uct4CeKFi0Wo)kQVsi0`sS0bUPyCaL5M86B<=m0pfvuo4W`?J%e!K*_2u%Ly^p6-#Ny)Ht<pLSpsJPLP>tJHeE7g5;>YGwcHtS6%6$jh~+2k8y{{k4b$ECyc)ntTF}JkWm2jLTBDI;ZL3PKE&TkX`kq%yIvien?V!@Z4>&?5J(vDU$5QFaX~@|TB)Ig*x+guJRhkykIwlysaTC3_OdwU=z4)OxCJH2^kHSZv@If&DxJh<aEWz!PXncQ;t~|SfC!%QH`$;8TbNV~aE~SD3_R0xj0E--OdEoe!`Z)%bMgC9(&OrA5RZMofM#ot07F8SXQ^6G&u&)5ra?O>$Dj9scL;|30W^*l8+Q<(H%ryz&=MWj2_PwHzP4#B{vR1h<Ur$L_ai;n^2xE>HHkC@F8Qok{5|}?St{X0T3KwbLBLcW%!n>Lq-VT`jin_hOTU5+`?;?=Sz#IHl_O1zp?SoakbDx4s+S!zvc!76MX7)t?hD-l+%uYL=_k+k&5Cj|X3G$#d)_PKg<UjdkeOd+_2bhO_tfEg*fUJN@#J~`iSso#G>;||(0QeSJY~T<vyOYv=m2oFm;O3IgSKq=U(jhg_1mkli^`skR%PIxkOKRalp`3$ZiD;`6-^lyTgp7g%zVUQPhJOnL~}`V9N<X8jbS<Gn316w=L3+wV3u>_OpMJd8fYMZ!x}E<@m63Cu#ilkV|6!}NYy(5SahjD)2P>L^yGsFzzq8V3N>e^JEw+!-vze)$GfJ>E~!v40LWI7yZDlKa4;52q+QADC%Lc@ALxn~et<d8w;kCP;WaOipP3bxt${kDA2Gm-a5mPa0>n0TR@7C2Lw=@1&Lj9#zYmT2^poJljvsqCNf}HEg+NDMw(&_LP%3=!F;n|HX7(P10q2VfMpDoVxR};zg;f*$KS!k|o?Z6sU|}~*2bRYmZkx-G%+e{DX(CJP;m-;^9(geXE7YWs_UOB3og#0~sG9*z%S*#7bR$2Ef_7>j*<U|Up*{#qNh9A;F$`1G%APpbSle*t<)CA#&v3a8PNuUaH3?i$E2dh&Yv;sD%i!!Bwp$4P1EaFhm8Z8ObSWfc5w6oIPtu8crD>(;FJfr{aiw_S5*_SVt5(*6D<~a3V9iVa%Weow1Q<)Ibj^*AveCtMZiDm64j5w+AuYp6PCW9w$qT&gMyO?wNSc;c$0z!1xp?~lB|MrXMU;S376+5yGJW!JPZAzwwEyVmiM&qKu)K?}q(~jJ;yAzLY)?BfyGA}{DmY}_A%{?}OHXdOL(EB&-=y8lU;~6%e2j<6OYyhh(MeaObY!x1SE`|s{nVpS@$$KRoN;w$i#~&_`e~tSeOqY=XL3443Uoqg*CEE$yGymrd<O05X}S<jwqdTrnJ0uFfUjaY`)JT|z3q;FE6A$;v3Jyu<qnH#Ds!Rtb_O_S4CAQtbQ&8J53tx`1-a%f0z56U`sb3}EZm~yC(e-+c-PcqTQrD~l57Kr$JUunM!Ibx=2KeM6CD}KW|Z}F-JP0RKD)*)d{R8&Y2Z3)7(E5{7y`2@+l#yiffcU+w>tKJKpH=_4kKtnG^Hhag_NO_MCA~B>WGlM{qZg`1DY`HH{XQa8wcEh69~%%YDCUv^LSNMb3PddZ`6CjEQ9Z!`?fLnuz31zPwK)2KeN^Ba!M0oPcz+RfmstIR&`NiBG=u_#F`~^G(SpyWJAyxMOEXUlLm&`;fhWP!x;G+8)RzPON-Vo?I&+^m?{!ISJ`wgftcgADVR~pv1SKQe#2bKtj|=?#@Cbgw#}iy61lF>et2kJ=uF6r{rLynK`d_+BVy}H;JX432#Ld1T95)vo-$u>h&lD23JvDU9Ygw{<3VFBd#r0icj#y-$K9EbgG?vi6dUeVqv&|f&2w(2fGP;PY<+=WGvqYNVnu7mInI#ZtiN;GT>hNF$IK(f#*bq4u-QYXyz~c(n%p0<Ny~1XWTY^#D&-N6HCOJ1C;G!$$(o<5>1z94;H_#3P7tT5)?MX$Cg*RaxBe0v<lWY6zf}*8-fLHsJjflc=D#1LyfE{QSXvNa*m`jnYeCmwC=@x$<l0Dgz*nP2yc^d8FOEK*M%F`lP)hQ>DXhJ?fKhb%hqXSg93%icg501faFOi<JzZ`=IOZClAU8Lk>lcLXznCX6et4C0@CIJSdsn{FvF?|a$vxmCq3To?fVz@^@JF{KvpEWfoqS6;mW_$<%{S(0P)aAHWR42Zot;+(%)blKbc<o3DUW@oXAXQ5)aLCoGZgj(2Y!!c=nm|nsg$Zb?IfQ1{2~MbJL9t>FEC|^|NPyuA+8gzjne~A2KG9bT0}#|9#N{>1bQvNmle)V>)UQZT%mTmF_EW&v3J(%Wsh!c{M<6m>Rv~S9H)90AA@0OAn?i8&_GNWJC6V|6qQ#?7UletD7m9$CH=v)jyEWO`iFx$r^+v#nY!9=i|Jw!|DFWeOA>)VFi0Vg6ib!?@?JS0%OXS-g||~%)bcy0+EjhW@*wz#(H8yOi*hC1^*vgJOj`HT;XMcXjBAH!dRV(4CtQ0uAsdu#I|BrWjxNl4-U>X5yF(f(SuF7G=k8@)Mc|M}@Q&4xkK!ZKT9xbB75*{Ny44_(8h1NKA2fOLL&Sni9@q#>2hvgE)ZhwFm`+4cpCfmmjo>^xMr#DAYq2Il=z540mk?s;Y6f!%5Zhl6U|NNj3pM1mSSN69T0%j(1o=`pqP}T)0K-;5CWAFc%V7EG-GbF2D-qRtvrJy92VJ{OdHOVV*jK5jht<X?LSW{6x}WcEoQrt{&GRLXl;M^!c;9I)Mu6kFuq!A&6vcTg?$LxutWFcNe7u@&h8w1-ft6=ISTbxK3N%1jV4~WF`vo5FBhLZRK+rj|tDXqEW8*nw|3*lsDl5rtxg=zP$e<A%*s?(ow-*TiW{^<vnq(90@#E%DKJ6E4?dB<$ke~*vI6QMT0G*ICLAb{}x8a;p7W?ulr!<|G>?&Pv^6);|{q*H0ErV2H@=O-;hI(kP3Ee?5BtPRZ49wVt2e4GwznPgoV8C#&G33brFgOtK-LBy^NUG<iB`dsCg~qt(_UWb+4VYKbFMS$Mnt0tlGuRjRivu9Rhe-}NwM(WUo<znAxS8BPW^BS;|Cur}nKoGd!3#d1`0PlUVGB6}cL({M%$oE-!eb}Q9~71`it?fb4)*r}Z^5MwaS^GG4f8x2W{k*_(Jk5Vt1-1@lY*WH-#f78%CA4<W7}=Q0;MsfttoE{xK1s(H#SCp8$CYS;tl1fp?H-_NC)*`DiO4=um$Qgr0qGY+SrMW_dUEW7{aF&H_u`(>FEO~V%8HnVUx5Ql(A{fC?$v^<!NO)lIig6nEm)V>L(=pzi1N9(0vTfhKm6%&XiMQK^l$&nEas?i&vr3HV-Uu@|)RNm$?W>uz3q<XDi}{{rHgjeKY;c*#KCiV*{H28WMw+H}Be9&Nr=3JI!%?i^sI|)d@2ET(8tF%eiWWrC~^^)XKq$uuphA3!VWQR5T6<y!Y2D#l?`z37ajny<WPPHKtn0dQr}Ff6S2%$)Iz4>?L<aWTZf`i0KZ^mbOI0J*IRDY(TSQzNS@LDV>062$kE3cCMIaWNe9^+IqB~8g8l27#m4JRYwNu_}<0dVHfc>r&A6Wg(rr{fKyzZQTX7z#hWvx8q^G%X5^dO-nyq!1<`XdidI=NuB4<=J#`Wuv=?fY4e9&z+h+TBIHfqydTs<L@GT}7iCY(MB~;FIzivcG*4cs&Fy4Vrx+_-s*b1%VNSL&**3_2CVVhlUphxu+7P>1ItXz|O@`Z?!xweGE5J?5nz2UTj4<AQg<G>G~tMIqZwVQ5ut5#JLr{y@rrFy5R2?u*uSvaM8v_9FE59>9aK<(;{=R*iPH-|*;8uMNPyBZ*iO-Qs$d~UA~+^6~rpW|%K;+$qfCU#|h?AttDGq&V+V*3z+pf10MhFfdVVqc4O>&l)~>O_TDfG940HUuG`-hg_jTM<<lqd{$kDS2`bc;oVi*VJgG7bn!)%JWXQWVoCq1)6-*%wHbMtj;rMMr9^BB2CTM;_DKghJ}Y(X1y-hc$5Sk)FbawemAsoUOY{T#YKfk4YS>~^*jV{09K;qE8Xb6+-UsT18}5?I4TybJ+<LxrZ;~_a63~iX*70h&abw+nlW!^XCTd({5AonHl@3^Fv}mXONn~_=^Cukvog<1x#kg#41o}dwZ#F4+7yY`>yiv`m1?HvjB8*N=ht-tvYtUCwkmXQn7|lU%PTR|4pGpkGynbdyM=rB7Fby=DCkQxI0WD_-r<wL#gtAL7BN`41$`3|+$+wDor=A$cOG2|kIk@2u+(zdKc~i7!X~<`-9SoF))h3zXf3-hg-i{0mu2Nrzl(2+4_mbx=dhHow9kkj0q9T-%X!R6RzyaC18sy}Qn^K?l%<JxRNpS3zz=%`E%Gav__U8v2EVwzqEt>AAJWDUsBlgK#7r=G>mJHpHt8wU45WoO5MSW}`s5X=QwPNSi0dL(oln9%t(3mE4DoU@u!TrKmySGA8tH)TV#_~k-yPJ)2%-m4wLa1kZ0B>7FpRt17wdtL_qh)ERmll_@n(5yIl0r&PE*FJX;iv|7`vOUu_d^<sIO?EprDUYb^seWv0}+SfuGiNE0F8ruk?Dui$6-P^(0p{xF1n`+o9vDtguA0M4kwUkw2=q+nWen8#M06I_uT9lkb&lBW27u=%C&%1?|<4Dg~YH$6Pc4XY*l}HFr#WZWXDjgJP@N#bkRPvi2gUeHdv5DWE8V5`o4>IWKo?YDbPw0M_&?@74j_)!llACp+~dq6CqJJ>^7>z0Nt=w72r|qTy`4GIbG`&V%0XIQDm$SF**F;Gy0yhbX5dJbK($!$?P8H1TSXC4L~>%i5ersOGz(Y_iibR(f(BtGgj;%#QK%=xrxFgdq8Fa~j?*t^>GSAM?gf+G;nKvJ7ClF9@cyv4~Q)fp$bddUE<5F#+GnqqQ{ESl`~g$=$p>(vEzS2$qG%<1vki|G#Sg&i(|j61%e3q1C1PMR6@bFe_~hiXqb5YDfsdfQcbYsr|1{xEtIaUb|R_rt@@WPXBtWAm4VJ3qL3LS$k9}r!vvDay%dVHQE3T^laJ&D0dL(t)5NVO6mG=5%ux_FwOaF)%iZiO%I}uI_If#bY{Cg*va6wR~}oiv4i{^+Blr+0jZ9RlwyYd>o->4XuqHB%ExduG1H==^h$(siW+*lH3~IwAh|e<fm74rHTq@_nKNDOaHP;-cLD`ka`Gb#OwT0aN^#$9Bod*`CV&U=p+%?0g9CcbR^I7hkg3KPqW{KG@G#7f&E^1|OTH5twGI9zZ-QLc(zx6MR=6Os*Q{*yeRcE-yAN8YfJjcnKJGlWnZ|m1K}?eTs*|Q*;`Mr&`4skLsnv`Bkwl{m&KHenEYLFn=oVo`vAoMnl1BUP+Cb(ljF}de4oI+iN=Wg14S*$n#((?ZSDA&)%TnmW%NCRQ4;3slyTr$bwsdDGb5`JVhwm{Yxfrq<lb0pk^A=|qH1RnD=RdziK98BS%*44=Rf_K2StvD9K+~Fuv+H{rW(<nC^wyk<#o*B3FXe2M#^s-UA`x}_V9yqz_<GMq23v?GbGR1Wg*;=tEd}T9w~CfsXIW#XqJFdrNtDgIBUShsc4Zt9lwq~(A>R)UZsl0OPl_H4GUV~`AmlM-N9shNB5HRGMb1)#b>gQZnUy%-#sHY#(dPFaAx9jvM$xRu_i2$G6AG#e)j?=f^?mvBNGnI<;0v8E|3$kMEt`O~Qv~M?AR@EUl|bMNDz6<-fmEuZXbndMB)H~z>MRp6rZCi^n?V$qYn1mExzB0AbWhU5A;(4G2kG%=u2~UGrvI8QYAJtxyJ_Hy+ICTsaEL0)kCWlC7>7FkBt+H8p&9LC_d30jB}unuD0p%Yi_=$dIxVoP2yswFmnBkManWTx&2bl9;7}0-?bAt@HAEin)ot8Ehr4yA^+fvc*2tVZQGSJ@k6=s(P*CITWY@ksCKIJu?WdBkIY^{L{R4@QP|T9{%-hQU$GVJg26iZtfV%q(HbAms@9EAWSEH{UXuRw(X$@m{c`kys!6I3nQ~)T6{F1QYfsSrx4FZ4ie%4M>$*1TQihnadMPBbi5wZeFHI?UP{<I1$Su@r%)ewIDwG*HUpa_azNqET3p1(SFUig=Rs~OGbc8N~`0$0@2GmOFil|)47KkWJU8GXUQiW!wj?X>Q+Xj!+x^+ZgHoYKJPSWD?k^7Ww;r2#T<EKA(`*fm1Y{$@{N2g-TK(FlY*EFWjshb?ltZ_0<pLB1roj^D!zY&ec8^S;G9c*oFD&>Zm`XF0$c{ySELI#0b2p#k=v6doyiYSdc2DiY^o9@QyaoGaA)G>UkYN_Qu<j-~kE@F^H)%{eHt4nm`Xm%<LuWaidd61T^S3sl(?O&*6tL7Mx>uCp<Tf+3ZwPwDuotje(J@~Vevn?}VRD5j_#!#}@;soA@~ss#pD{Xl1ri_8zzuT)NO3vyMej0x4rF<1?;TaAkdqB1JWZ*tcFqGNxoz}x0zn|~Nom_?H2x?f7&I8)TR`0tYFVW@w8bh~h{G7o6f1DjCiEAN+3f0BWCbz<%Yf<}03kQ;{P7y`4rO1XN3whXa*qwQXsR1Mt`0XxC-_K+fi$HrHxAHr*{F`aaR)3)QWx~;Cs$Hz`prfn4I@a+CaFP|co6h~pAsx7lLp{;hZHA4NU#*c}0?ywfaEqbX9mx!&}&Dd!>dl}2D*UfDvKhbmYq7Fde_*QiigmR#^+KXvv?=N;PETihh^(<!$>|x7$?qqm6^+GkW2j)s<Z!%EKGGG+U=3rf5t-{u{^U>8&WXe2QQG5vAO28cQPl=i1762G5>J0Dv@zX0_O3L@RSAllZgMu>dZ~N|`2?v2<{{`3-a2eV{aCkyx1Hl$O#k_sLbzMM5H0D_U1K6DHBTCeTJ#z}NinL?marlZ?*t7~3a=I%vSQ$t`udqP&bhW}ED-q@)sKM`#Lm>tAa4^CC$eLn8d}KSioa?2~TU4@N<6F;+vu9>QnUrmrp?OVJD?7-JT*Ea#6&%L$KTSSo?i-IgDwPb0Fg9trr<9C0;dw^N#!zSJ&!Z5;;lMx_`{X|78V9kHPn;(X9yXI@)<DE06X0JDqa(91CFLJ|k;lMKs&)kG9{CGHm>tefg0Bp15E@+JH)B$5U`%dN!`}n$i+s~%#TVF)z0Fl9$FX~Gk(G-(4$B1=Mnny=jcn0trmI<8_!4-`Fgh0*RE7%bW?ON%1kwssJ#XMDk&?Yh{HZEexQZ6vZ45?2iT=zMY9Vux_n<Z)P~qV&&@dCsw{%vo*TZ0dt{|1Cx-}Q`&cyt-W4M|)*BsywM@;3)<m|Yc#yVkKE>dxgex1EMfTqB2A2D>Pv&uMFpmLqJLsGAq#B7bj{Qzvxw2B^I&uvB^7qRhF9E;F~;Q5+YFpY<tA*CfTu@86mllBgNk+ubwSfFilAgBEYL2L{wkF0(Jy3>N?Rsz66D0AGqAvJ_gVJ+&!W17Ehnx<sN<r>~DgNh`Jxg5J~&Q9Qsk(xSPhq{GOs*kPv<`=4=v%%uQ(c(sUgr4RLS{+CZYbxcQTa!~(NFIq{P1ul1=<1A8ANyuZA<Wp*&J52M!<sA9GEzIqUb$5Q_J2du2&*M|Cz~tziQRmE@^^v3H;g1CZJ{*sco=k_Qp837_7-B^JIG*!$v3p_->IiOyC53@s^4&Z(>t#J0AN~7=}LH+po0pj%uzYCWbRT^L82aX%<dPO;~_egfUM$7ENO*UoZ~X9d}#yZDE5vi`D<1qLttFzfwY^_*}${gkbaT+Wl`K<xWS!l8mEz}Jaa13bhm?QE2s7mwFS*a#>rGbW?xiZ5O^4C1%?*AV~nKyMSmGIthGK509KA-O!y$}gD{Lb1SM0SC1}fpC^U34$5Ub+0T#07ypQZQ+SdB$(0A)*K!pza`FbkhSy>|7;e0fv{$d=iHp2k^M~gX@hDTPbAKyDww(#3ZH49%QA~>+-Gfu}V4r>GmfOYHvReLs^c{b#yC*Vbv)%kzXw(<9gk%9y-v(5VtRMnQ@KE)+tZPP{PbN}&Zd_u$l=kLt^XfiJD^mUGLN$Tpp{5;(T7L%<(Gq0ZCB1yIS);O|<;d6w9*^%kywzh?5Huu^MkJ)Vr(_o3Cpqw5R?s-*zB-c}U=+(K*uKPteW)IIxb1;j)o3>?guZ6mn`4cc8x4kJ`V0AQ_wtK8*+ElD=Vh~8k%aO#1z={9PnIcnC48?-zKdnu;j>hvg8M_87?;D}jg@UWr779MO^$KvYEp94~7XxWby-vP|l6X1COaT;dfxq*GFHnp${>O&tAc&MLyTzctYfQ9_Xr0-9eH%8R3owfAAueXj`0#j46qxH0oNcP4&$`G-hEnN-6@)*#$>kJGPML&HNq?;lrye|L23nhB08kG2zy@?mAC*gmCrADCSly$_#T^PxU<;_cgO!$(RH{371pRS_pcM15d_KekH7IA-540Mtcz6uoWeaxyjJMelweY5Iw^^e0CyES^OB1{j_47PuWJWIE)1NC9j|48KiM^zH3s-5#?)=r`K4+w|e|=V>+0wdwk&L=X^wYp4-I{(wo5Hvd$=8zhJcRnqu|w;9)!}YqQ_Cqr=>Yrbfr{G}YodD>H7~#_LMBz}k;*<{a2+Ttw~9oNMg>QUo^Kx~3mpqMw59A8Q8UGB)?o~=)-sH8jjD=ndVDL2A*ARAFmK7Cu}G4G>emg)^tTTAWy8SKw5Kg>VEsJ+0)OP}vyrX#Tc_4mfrjSJp<B{&yv!wIOu3P;5C0her5R12P;WSAQ={8e5_8lI5_m<wfl`vAQ~(>ap8~4y_b-Dr^n9{0>U{$KqjVYCS4EalX2W|f!lZ!qY#H^L4e#HW1=_jTGB1G%0leTN9L!(ULjS3T1Kh7)rrzp&^XdBxmsTgUAmUcqg(q);ytlt<I;*HpZdnhqB(%5{dCfX(AP0J!cC`l661>Fe>c%~in~*DgV8DikhfAsVx0)cJYOLnOE4Ewmyg^=rSN(9nQxY%SHt^sVw}DsG=Wbb3OX>wBtu9QCl%gOc&Ix0q_`B_OoVo446gMPXFk0(!5ZXPkIC8LJGh^M}61n9CUqBxs{-Dyf3Kjyv102leYQ#MqqF5Hh1EAk1SP^U;ffSvLPp|+Ved2I{Mu7%0ia*dC3@1u_es53LCkSRFDV3xL?;yVW9trRtE2=Q0!22H{-IsHhaEega*(@&Q-q<r#k~$V*cNHi8rw{^44e?i2T)W?lL?k>*_Hs=76YdO-;)?Yv)VA~@sp8DdNk>GjafQdS6HP1^QtYFyJF$DVx4VS~Og-H>AYqRm7-f_qKs7czMN}iziEeNPZgk0>i)%<$UAA+&RemLeGIOQ2xBpM)Fm#k+7)+nd+#LfKM&gCg)1o`7h@mD>Nv_(=8kgU2dD>dzd=V$_0wiA8f}78(SqNOVDGL+8N~9??`^vmS-UcW+YmsxQgXlpZ0Evj}=K>(wM#6d0x;=n&HWN_8Ie_4uOt7=Xj9<)HW}ubWil3sqZT*8Llh>N~0KjNf)3*hFKHv?5B_Ieat#`0_ZZZ-wN*Bj*z#kde+6*mdvYPdEpg)LOAj<L?^Fnq5*<YR^8j0gGKjW6KqSku+in$nOO%Ho6P+DxbIUa$?=Ou?zXmAvPo2R3?_B_3iZuw^DhLb|!VHOZDK|<kmL2gt|8qcO&6&1@}0Eg8bcxzwQ(jj{B$?{M<(Mf_>hK^sQU*8ezfk{y{kT=Jc5_Y8f8yr!a3ZR0Cchj6E$Wud(rqk3Dh&lECw?Bk>)3I^+Y?ce#y~b<@$;Scz*?gdA#rg3BCqH5NB(g|pLl}_&#BbSAi<JB<$fBmxsu4L-ph2bS&Mksu2`x=HVaqwd@oPfBuqHj*5hQv!I=jvuU8S5b`?Lt{+Ov_fV9^`@LTs}ZKFIqIB7o*mInZb6M0B9Mq<qVydbG>J07`X81w#!+coVjm3UGVUQ1tOLKxbIK`P-?~0R@OjlGjXA!F-^<by+<8qhb$JW!`~NGpu_!&<Y`ELNN`GHg>5~%SGP;4E(+u7*NAP!;d2{(nw5WIHYrWEK$ZUL+k-&PCF7slsHj4Kom${6#f4~DH18VoKW@ag|v2xZxm1yBb1=A3ii1mF=;qeu@~Vm1!JtKC_#@E<UR=uRCo4)9&v_{u}Gk~V0!6f?jn5tLM+}Gr;Wb1!kfd`1RP}pG)keP5TU{+PKkdU0VCxP1@Jw1o4MtA;~oXiLPBN<2o*F0%<29`FXSQ7?vhjW;Z|8lb=O2x(pay~`ao!c2^)Unj?K$fFNO!sqN*#5hf%8>OJcDP!PQb>MoM5^w1$@WE1$=JA2>X^eG(mE6RkB`$wIOQ5Bx$NB=2C!5sj@3s4dpJP_>XN5{mAgfLrALpj2?B5ucMR4wyTEc4y3YYp06LTGPJP8EC2ucGM6oO)RD)Y(zAz5ZMj^A;$^N<2(gNJAVw<o?$%O2r?zWT&!X~x+tv>;VgJ$BL$}4Ei^4WKNZ2#s>&1NRkclMylxJAU!@YQ8pkt%f?m$V><<L1dVaCL0)JE`7Zp%n1=mI?GjNuxtOlq~VR6T@Yq>{onN&rCK!rTvkY;(n<pqd~@J~8WBV#op0#7joXEU?q>jCcF#~sieElfkiKUoUvqn2npJ`m(LqJS^6X~<wqf|I$1tjkK=&y=vmd|NuaM)Fg<rb-j7cqe5I%TOY+;B<2?#ki#0NeSPNKr@erQ5<K)+Q9hyV*Gbnix&__9oPq|J*gxUmXWP=wuh|C=W`chcBte?93H9WrHlNI01$dODg%K6pQxaqxD3U$ycQi_<UB7-Wu)pn#I6pEEqw4{H9DumvyuaQAlLaQ?k8c#(xK!uyQUP&a54v7cEg37g<ZU|3l8PI|1bfKD*a*|4xiNzM2oo%<9|Lff?gX39qnwicN;kpdt{}ontW9?SC#WH<00i<ny2(RAnFxESfjQUIEj{WaGxR2BE35^UAvS+RuI1HL?cC_e6GNFTz_^vAU$;Fz`W>Zd+`N42sE;v5>kcRIq%#$-3@B9c7F6ys_yjU2cIMr`A$ix)K?Ii%J~BFGotNvKIK?wLnINc16{@55xBtnB*4g4%q(3T#QM+3_B+_P`g<!X0#_4lpbwI4mT+X;xtxQlTqjXU(r-|N+B#f@{n_Pok4YIh4Py9IA-R~15(jtZ<m=tb(gF#e$llupEeoa*6O#6E+h{9V0XRQ{XoAbB3_(CkzK8LRhpVDl0Co3BPhnK$MruoWz`?WKAjc2Z4+#NfbDGyHjNoEQV3k`nBlh$Y)McrN*ikACZB0*QhnF7?i;{n0?(>fuA2f2!`6}RG*Y@A*Ck0%_#T+Uvw>!btySL<=@6xe#<4WTdl|+W<0C?V{DKRdgg{@hZ^VuIxfD%7=PXymA45a@7mkwJvUQOu*W;VH;Aspwy83p$EB@+yx{!rZQAZv^+<1T5Fs(NA0EA^(?n$-CL&W&#i{PZtmP`!zocUW@%0Hwols1`!1;`bvI2VHJrPS+whb7nbmj{d!i3TVY>1NPsb@9l?HL^-cILZLZI47lJCaFv`DwqSE@7QWq#1hnoK9`;7-##Y?uKl$;I_k967#yuWtD=(l27{Li-&C))3+dK-3R{$AX<Z`=sIL2SeJCz^Ep{PFN0alaV0uqw>i{`~-H!9<-=f*U?>;`~J2!&Ijds^N?iK=_nBiAKntDVHhp(KiqYs-Xf!2n2PQX~G8lLkO%HHnw#W5Y^6ABp6ELIbw)ThvI<u0_c0`yc0o@Ivb#PYFCZ5gLlve!)MfWv9%xS7(j)pP%?Z^_6Q7gZ4#drnunF{ma%;UqU0<C%A0@XkAuakbheyVeY_t!H_g!9(wMAlQVals~7oquGbS#CXO6Z)PP0y;k;p|xPE=C8a+492wVI%#pVtZ8&eL|63-`>u0G)_5OCYM(PCqA+7;cJ(gL`AGJLdW^ldpPcK^o-1PgqOxO-a6XRBPrz~e5fzakRyfBqr}AyUKSz|9*CPp#q@-USMsOc)ML)J57>h_L1*fi@05D*VZNTHI?|z&LV+Mm7el2^%BNkpSgHm1VYvY)Mo#a%lIe_KKh&vVoRVN6TI3d5tR+Xg!z0JgL0*V)%>78O?6+_6zaM>xQ0%xl+}iWTDe-9SEM>>@{C6SO=88DM}!VHc1P@ERUG0dtFF%bKt;<)FpO1`sr+L>O60gJzl_?;aD-ScQ6uDkd4KwU`W2<#~^G>?+<i$x4i#{2?gKGY;`!A#?Qt=EOC3$4-}zvkGwKAS~qnn=YxkwV^tA;A7Ezf9>D%r3l`>M`o#ND`?cpI4ohk*#j=P_-SWa(F@#Tv$nkuHW_+PE2d8pPYA|s9jTY&B1mKJf1joLyB`{*K?^XP7pczs+zVr^X$DroBv&?%i0>CKo4%o90x|Akz7b*}mzw(-i#0RG3?W^yv(zcI649&0LB7|8fWOd!hhRN()cqfqxM`NXOuF1jgMV0qpJv3oi?ZPV^MIAvGnt{!_%5q3Bv>k$Fc^Abzo}nCos}EJ6tHA~wCWGd8seU$HBXzz)u<ItE&57tnnMHg~G_MS45c8AyqGt^NS^MhL`hoi6@2kkgju>j(39sraYED7blq8Sat~IxuZ!)>A0<Vt}1t%Y9WGILAYtsotr0f3~V+DK*eL5_-Th`{&`A_LmtK2uRNzM{TX8mdh35|^MVf!+Qy2_NbxGCL5S~}p-lToFQEpc?dx=vSc-#EU-)HW|tB{$=TI=&a5;qOKiR<o*_961`YMm-yt`qWYBhovA76bZkJ!5UzzklVvVR<8bheql8=Hyfoatf#+0BPlL%pqW)e)x}WhI?iSgGEcBEe;qCnw1Pzr7g#kBoD(aWjC)-O`&I~Pv8|?Fvl-Ei<4F#+qhP{kl#9H5-{sZ^uJ7HT;Crwfr6=C48G`~-%1^_#&ToqPp4d`7B=d1hNVi03%qW2S*HU&Qhi5a@2uAN#A%53cod$*pf8wIXmXp3P)X|4japaQ0(lGQ^2*|mh62-RIhmX7E)Q@AH;6-FGXd`!s0czVg9v%QEuje-%##!;X5@96XyUf?I#OG=`II5gz^8if@{-i%yI#CIdu<C8#Cn;x)E7;9S;kpu#@1T?YNWH?Mbf*>mBonmeKlMV}T%*hklVS?fn68}_nl|#PlWt;tijK8fV&Nn<qJ0u-*CWouu#)Mg@cp}aqaIu<^D@UHJ#uY;4Q@9_c;l`uSBOqER;ve{k-tIsb;*=MP(pQ4R44@{OgCx5Q58U~pUi)BE53{iDiP3%C^O~|GQ+HcXx}#SF9pL^t1lJ&?=)#(#_Khnl~8$eVBlV}s`VWM)Y_{6dBU9mBWJKdQes`om39$zX*bRK;fb*xDjZ17WR26dX4&~4a{HEvYLF@$Ow-zYg^G(Jl&|D%QOd*7Qczk0ZhkRiqj7@Jf!Tn%M6D^cvq5hI8jIW8+5(X3I+Qpzi9qx^Iwx&Yoy7cc(uK`i+m3Lx#iL6h1H%=+m#M%#e1CPk;lMPE3XPNaR(R(LvOc8H>Yf8YlWCjCLsc8K(;mk{NExQ5JBme^;6B&GAYZ*!Fn$ew;zaz}6Vl`=LTgfq0<Ug>Y0MsYuCDPxLTQDa8*gd-M;Zd?H^s$&X}g!~)bbPo_C?TG2EPh7$#%n3z5GF_jG&WPxp)ygm~-Oji2>osfU>ywuHlKnD9Zm&urr(tT}79I1sw)_4XXs_3u{B{m>3iLZ4-QH>qg=8)?9Op?U<~&k|r-nL1ek%==}o)z`-!mf!JcpXk4r;ay(L=seBT!nrf2;bec~PJYr<*C-gwnl9)_S<KSC^(`M&rtmCxO#z%<G;H*;US8#=K>CUvNkNp%WIu;wxg!YiR;@xRX#V?-ZLM0MQNM*{pJe(~|5zLV-2Am|i|NJ8ayk`-#2N6b{sKCJ*@*bpDObk4&c)4Cer8lRxG88YTkQ^1^mk_ysh4I$z=|=@ewPYhz5~k+Hg^a-FFxMz&c%XR+hlNKv(H#%dAG~{5SCSoU+J*#=JC1iH6W{3N|I`u`Ay+=x4pL-efy|^nXNKcGw>#jIj!a)-P#NqN%ZzY>b6oDEI(N~lLpTnai8?L>aPyvb8fQ4>J-sQNR0Ol#uCq?*cAN4IefHqr9Cw@QWkufv6XYMaNospurpm-5WO<n8n6b03Fiy#9okzpgfAuZt^DmsZuAqm?a^r6p1<3bSrYegCI%?#PM66YUF8M4pbD6RtGXAI6j60nMj+_Y0(<ggoq3B#3qn2^(jhQiuoH>~Imo-i!SE(#PH0Oo8zLyrdCCdL+m-dL8*I%9HxPL)WyOl4XRhDf4pExhg0hdoU;?y&O&w5O%ojZNHU2vfKjMYmOroCsiYC(GiGN_e%0pbn>jRPHN9R`TAVphT_7)BwK;_6JMM))R0Mmh|}@?YDvG|?t&ToJ8N#gX~eW;_&-5aG*mB+gb?ocJk3^f$I!PRPC_GG-`m3ERF#lXFyMDe^PEhPda`{~}>zTfe#F^R(c8$ZFH_=&pcF<FP*thELle<~nY>sc{Eajun2!?R<8(C6-t56yUz)a*Cr;4;qy#trbo)rr+%ZaKQypJBd1O@O-aFw&PB-fN{b8UlZvQswIxess_O0P7tdFOZT!w5;-IYlZ9Kemf^JulGo&OQ*$Ey{p*)wI7NA+R<XqITM8j+rSI2PMTjYvHBoQ0xg=J0PBBKy7Qv@Zb7$NkTTUw`_a6n-)~_>z_tQ_?uRV~H_@n5mfB|1C3h4AWwCNDyJ{j>fnfW#qw9&0JohB_Uj&MK|qE1!sXqgFrp~sUff&Dp5Kb1Xb^l_e8HI%w|a&BD+3i%tzqVYA-H2;ZEB6DMTffL%wVordfM(?`SaTVS?-(6bd2n24d*2`W8qoVXFJ8yYD|LnIv%7IJo)!u>AJ!Tw!hhhrJ6|8Tr=;gDUatd-&h(ROI(tCl|D!&58#w2kg;14knlik6<BdYQhvhyS3`YL0ssJz|yJw;KGcY^eMU5T%ay15kB@l{s;*+$2<Y+`I5^Nz5HB?w0qJJicrXf!nz{uMv;4rUmK38S;WOBprEl{D1^6cO}Dc%Krv1+MdBk{U1MGRN!kj=Wk_%6ubHh$;Rr?~DJyJs}qv4|mn}A14@t4ktpfR%9CI<Vd9V?rEn0Cy<i-_DjEz3G>x!GfAg6954!}k{L+2WmMSRF9BH$3VsD9-0tT1nke)_!N=Wv*R7&U6d-WHJI}xIWT4l2o9MVOR(F{mQ@;~|Or5QjcTpuD^gQi`;K1%osGC8V-UQv+GE5bZmA+~c#ONeFk11M^LUhaI`*M!49`|b&$c^&JS`JzhC`Z>>wN~-0>Q+xOJ~S97qVoAvO~|0WAXuc6F^WGBPX%<x;>B6Ic=2)31i#=M8NZ;eYy5F`wTAjP!$<X^V~F`DafDOqkN%LmO2Y(`08i_!V$gF_6aH45@$~Z1mrqj$+eLPwJsdn_?iOOXv9LniF6Ml(tI366{vhW;YS(du<5G0cKyry3^mc|pxc!vZasjn5gOksJu3Nw~s<eVA!-&jV%(D1`SgdR};*-CVZ!Rbh6LS7Hn&*c}-dOq&=HK~b+F}$qSPUYQpHEf9+A{@Z9R5zC3RCO|P(;OtDAphG(0Ux|<rkL5v=ehp&s``6s`MN2jp<V{O1Ey#y@rlcM!53}kKuZ~>(u!=O9(Rim4$e1Jmw8}_@iq8y@TF$t~SUQ=ReLDDSILsmy?p0Gn{cwIj@m-6jS=;Jmr{f2jD)I0W!-l+x7JOji9HmTF+zSKat4E=Rr^ly^YBTaBIJt5+O_(ElaMnG=#KhuJ@L{`6z3FFf&xdH=fUVX)wq>?zjsbs=s=A59n>jVQs$GzZUi$`){`8mUN)#Wabt}yLrt(gWuHfLC@pHV9eH(#8Qu>T$ViuUuJU3zE;1nekm;;xOY(O7?^9Km10O_$;ku*X_lxd+DVpUflD-n(W+BQr7M80@dj?f5P)3U&FbxnV;`1-=}2{Y$$gFL8f=R^L1nt#A*8I;3%$Z2BN^UG!JMpuYrLMH>US6X4HRJ3jywJNS}l}l9=KYa_wGWz0fv5Z3rn(5S{bnc!l!ntdKFw;wPY6RMssW>X<S+iDyyTsu8jCinWYw}qw?2((I%GY8sQfrZYj_O6!4cSzo|B#7VP-6|MGJ+pCq&^L@9V{%ZW@4K!^sYmwKqD(u~%IzaQ&}wtx9y=~M!V02)*)OElm1QTdZTH#f%%dU-m^7uXr?_>Lyk8x=&K=c0y1OStA?^D&sZ8ZaFb@%^h}`gqEABZ}IErs)sd0K<@*_$G?@Q=B|lOQSi28R&##dT#wPNytiQQ<wxOCK^vaNPdnl`ge?L|3~Or$K*QsDT!Zku_{)N;fByX?>PrK>syzlW+5JXW?tG6^s;{#wAl?BuEie84m8M(DGN0^mT+wqErWbTB+!jhs>7I#9o(p$>@>R|-Dj5)HGum%UrQ$V>nJ=`3m~d{lLFzu6Y8tw%Do9N0$cZ6nnw@5CbEo}sjimQ@Uz=yHM%G6dmF9yp$9p|F&F{5A(q&~g;FxJ{h>ojLGDPPKbxMuSrLEgTV`Ly2|@fQpd-2e_sYa8FEMkv1uPjixV0kTPV$H%3Y(@-?Bnk@YJ?!PhuwjRrl!&{B$6hq)}!oM%mFwCcaGh}gT%5@L4dkC65cC%*6hb#MSeHITjl1#;N1NjJpQz<OqC3k^WQjz!~_9FyPQ-_fFNQH21nL5e!<IE(vv`;#qoo+eV6D?nYdqJeXwQ>I@17zged?Ig|mf4j&-OQu)XgEW@H?SAK<Olxs$B%2&{uF(`$v*FT!(`6c2d6S~9L6^&01k!++~0Sw@lsAm^!pW>rvgv8ZOBT*8PDN6WTdViUC7-lWk?6T+ug?JPA<ds)zm>469R&MLIrCy%7E2+}3;&6Wt1@j^%mlJ4lKf}O6igdp(nEF+s0OK}-VYwkssC;c~CkA|}k^0~IVsp`kTxkAuek|e@7^r`eMIbrr#>ji6cn-n>;^{?zVQ%M@5jY=Dy<KVwaDB4uQU>rn-U^2}n9NoX8=!WmO$2<H?uppa)9mIjfLX>wx#JP3q3__d<fXnh<fq>-2g8A;#@S5)p=8Ila$Y5jw_+H87=O?g|8z1-JVkak>AGwyCN4;$|A`F7LX$nQd2k>+$u-2q4ZuNHuxWP1ch8Z!-)O@p?bO0zf*ZxsEuWU_y@^UV4ug5SMC-Fc|Ze)9H<;Xh6awot4uK5}cJcr<<V$nq=2fiLzRSzqdAy!{Yt2!YokD}~Njll;xv$uNPBy(`uz4EWA7W3++Nslc(xxq?M##puPsle0LETUqLlr1x8cIi^&$On1<>Ja()_CDVu(fvz*)Z<8OdgcU9qlfbgFH?^~eNd=+a>rVwr^3Fip9v+je=*|`pXY{gz$LAz^WU4HpDd7-np%D0L94pfuiWH%R(CAcTv$Fju)qNg*TFDfmIs@&!LlB^j|`=p0&kAk|7~`5E@U51TM8KhZP`BWs7NnC4kU)+oXGD}y<HpMzRCZQn`$YU64jG1*Se^&EiVi;H_GhDQ2{NdUm~j791@zny+vapOz5Kgk=f{YUsxiE3&)H-f29yI{5CwZXuunAhrL>CYbgURl`#V&I1<u9H%cZ>;Sg-yj3X%kUbn=zyK_nf3p8_ro5@rJ0gPVE@d?6@s4Wt0@Qm_?S}yCU?VPSZwt&!fZc5k~*3*ue1z|zH{h<M!RDV)^;Z1355uI9c?Bwbg4CM^zsONb;iV{ah)4ZrN34lW1Rs_lk?>Qy!)xKn%#d>m&h@`UOpQDHphunD1^<rEkO#*L54NmcT64!G@J;MhfMKwCfxNs_ryQmn+f+Z`-JwY_UO@CcQ;*T1qk*R8vtGcey@vrOrrqV~jp@>~5d&*j{bJhf;!33w=5O(qYf?``ARG@8YM=Lk+NZ>0)z1%rvlG#D@H-H?=gWD<pYey$FvwssC^0gm_LMZ5|f%scZbelr@-bP8Y!=scKK<#t&rP*Tv_)U+LfD%~66FMGVzfH$K5<X0Ts_cazlBR873c;@0!DLMCq$qknfKH!6-oFt=Mk^-MWy?^1<lQimG<yS;vW&O3;NGe)JqSCT298Mko(cRh$U|$vMcN><aHr4fNW%;Qg9BW4>+oj!uP-j9l$SgdC9n_53yB|jq^nzGE3H5~LE__BhasWU3T@9?k_>%&T`B$7RS2IN3^ZX2iF>f8#d^(Jpi4$)sM5L5Tkd-X5w^jGCi~dCx%b03z3$iIkaW_e732MdWTp?ZV%oj|xoT$LBuscAB$|0VaZir5R$6HMe9I!Sg}ep?I#D+f5^V-&)6f&iGhJX{JQSO2W%0t8VC#Q^Ape3<N?boIc7cr)vA$-XoL6G|ka1C4B6k?~Jd}G9ngNR}@*2$OURX(w0n<SE?bQLc;0%GpYbZ%L`TxwXbrTmP8pHdY;6%seUA|;<Y6#m{m~jpc-usZW5n|`=HJsOon_eKKU@8l!rG}FP3@GXos$KnXSK&|9$kiU(K_d61+;!5nSBYG6J=sW;d3qgro9Ce;#vq>1ftJDubY$8~i48s-3UJ|h5;l-~gI(_eK^vvEsbyxnAQk)`K@4RsrtwFhi!b#NypG~EhGTjDJ|#(Qyr`aOS~CUr(FtB`;Hyhq5D=&<U_*SvB-Avt5mdD$p;!=pPA)=ANDAcW2c<X(Ai!6nX%SNKW9R3i2$FUf3JByPK%N>5Y5YzHS^llf4$_+tZex+8y%pgxcWErt2<?n&Th7*iMJNerfmFg=QoUjWXyD8Z4m2q%0W3sH+eF==UaNHeFY~sXYklZ`+Xr&5#B0BUU>{h2Q#wss1Qt7}ma!oHhqM-x|04o=d!R4Qd_Mgk@CJph;hyQm)rEb2!CH)tcs`~ZfZbWG8B5?diLbZ@+B9m$hJ%`475p?4o$h?1Vzj*~(dWBa2XV^^%-Y*JY*=bL=MYuWLAlGCYR^n~a|nN~_^y;iBqo0z7cXo$`DKCMOGkBN4$%^fJ7R`F{h$j=fyfMd6YzdQV6^@QMeulmGGSqX<!LLFfH69#o6KW&>wPP}#4U0loFuCMY)697Y*}o4#96^Qh(Yb<z?VXz*q2{3VYS1PAJBs?be#!xA3ad6u@Uk;DKO->Bg*bH2rjU=^WVdBl8Z=xH2O|#FC!`I3>;OT+Y&DfD0RNgx|roEK<U@%S(tJ<uM6a;IEM*r-%*oNVtXS*bd2Ch5rY`F{EDUZBZ7xUpXK0z1>_Wss=TsKAxA|#Qcm8>WKr!KM&P*+6u|eDL{36SA3E6Ok47FOTT@#;=r+}9C(;4JuX_Z>ww2HXJ;&okuirYo*5R+EF#{Mt+fYdjbF7Amhp(8+c3Aj)nRE+R^RLMSOJJ1(8Vb3b92!TgNb-F9zv!4NIX1X+G~k*75nLRw!`^`>OxBUR6A7#tJeC~^_0uo77`qnw&)`j=rFXP4!sURX$7u*Q-1DMU!a$iCbfCSmB?VJjS!VHS!Y!7{1sjuyk&VH~aOb)DSm$64ZrLMuI74I}oz|a-E)A(eBw*Utv`_P67d<>Hra2UhF6cTzTN6QW4S2IIJ9{tubc_?z&$J{j-CX`0r^&w(aEh+&t^`Y~J_F9H6!nPfGH98lTwdAU*F4H}s{MekHo?XK1R!fK=i;u$kyoA~wBQH02_dYU3Dua}mz&b#LDT%08!Xk8_pjg}yY#OVIaHiDfHcsL$Y_~~x)rF|+TN*ddSbV@0Auqu{M;yOx*}_}q6}_OM=u|5=B7to#pq+ZynWZlMq<OQPI*AIjMTqMa$rrdxzbrba`sKOW@Hm9ah(nZTk}vJs?aLw*|NK*txEsPaMd%JPUBjDitOO>^XX@D32X}s&lS+}fIF#``?7bdTkXTOk>bv6=^8vr#*if@T%B$D<mu6-!VJFRotc(&Lmwxn^bh8rQlB4$P_<-7CF!Hh{;U!n_4A_HkKcn6AfWaNfHXR2?0IB=Yy(>Dd?WX6!~^0Vf0^{H=2f)oYDt7=%m|cAtd3ka012mw{!o$^G@hT3-2sf}%}=6hYXD@n7{R!Z2CLnc5iAyFiZRn!{R;z*)duY;J(V^OyZ(JTyUoL`l(h#+k(j*O9JFsp8&1#ZWddt^Q?b}`)?|-@#C7R4P}NzQ`;x-6q~&1#yxZbcdMZ)0q%ff{dHF;zAj{VSMFhXYI)ex%z$y{9U0AANpxM<*3B3Fv>ywEq{IywRKc+qew7Yji3MNJ=M->G%{Hq^7Vpj@nDYTuE3*vyQF%vNg(kgD$?+N%0PdQZ6g_;5LK09Grko+;<3r{S@TJ@CQ#Vc(K9tbjB`i&HWFPn#-zm9=#{sL4U&6t5Wz5j8+66kV8*hz9>A2sUJ@CY9ml6r`h0@}NaGI+-baqpHW?;hlVFE`Q_v+-I>%T3YAgPP?cJ%XA^i<P)A6u@;G;iE+8o$0Je#-~>y4?y2Fr?7`JC^kM3Lf%vji8Pq{galv(G~&b@eE1)=CT7NUB9_wOl}=k3e*sq=9ssnDV9~**8D69#-6RJEmRa7`I~oJ)=)i6&V21X60|=pn3X+T32bQ(~8<?73V*_UbeJ6=qHTxw*&x83X5uRdM@pK|WovzjdtJ#_SGdXKf8|MV<o1y7v22t$*7%Uh*w*`ah?{Vr-=rXc!M|>#wC{LPoF;wpge6>apcsVMtA&Kcvh9}6D#p)}0ecO6Ge;b+=@HR#`^;9{~j*AnS$3*-4^wMqF{m0D_nT-Af4%HYB@swjMGzG#b<to_B!-v<zXbOy&_kHr!^uPB;MBxl=U4H!>!R$o{rAYdQxNup}HP>(Qpe24S^B`_8dxG{&CU0=4z(K7&+%Jin`gK8fez8~H$@PT-MifG5F4}1s`rViMAkDVjeJkD0qtZZIk#LwmntBK0tU(UYudMyQX_#QlFNM9H@yCR6J-r<atOCtRqr3_qd_^qwQ}05T>*)El1vak3(FmKEeU4@fh)Bq+3q7N%6^zssEM}iVTQTwxNjL781>3LI+D+)@YbcjjRx7^1g&~36bzGEGaBG|&z)N;tfK2BDx4{I4KH=#0p{`b5?#*=a&(^#7OB_a&-&Gl{!>YOOd6Ow=u7wpTam8_*1o098e4b+^kR!lMdu@X~+myHsXcO$UZ<&rj0AOa9M+XM_j)Ovj48lnBFwHm=;>!VwnGH@JD)WwPEqg#^B?D^fx%bfJFhost!`K83NT8|8imQGzoGtfah}j02hptj5;+*I*nqWFl<g&g=A}Bp;`=mq2${`v%gu@|ZG&(5l{hqp?MejL|DDg5ORt=KFOwFyS0%o=*R?oF}(-opQF+r_ldwWHvqCW$rwB*Ftf}zzm8#cC`eR7^M(;;KOb}dEIYY+e?{L#Ylzss;>rjyJ>8qH9me%Cx<4-i(EeMeZtH-egOlci^Sv{Gj#dXkEtb0N`!-0kwnvcP7nTz$A+p|S9C2+}Lv=~w1#t==~KpFKcnDhT;=SnwYV#33JG*=>Me8?3()CWd9V7o5d<)HF(v`mqnN#<fJTfXXwJ_lyqiL_h$L?N=VsQK!r1#ucCOM~lT0*#W!Dx?_6Fum@Uem{B0W4+^=Vz2(#4a2veU{|#>)Z<jKqY$*%(Qtd4vZdoA`dU5ra*rJg!FngdwP#ye_Jq9h$5qc812}k`4Nv{c_?Re~prWga_u=)F@(PEO6*$BF7_p@JB`V7|I4{HPy>kK*r(JU%5*3<UXIyk;)D1n9miDhr8Ro=NdneVgql5rp#{rop#ZJwwvQP9_C(pZ>)>}>#bAB?T(M5fJiX1GXkzKLHvUG#l1Z!R@}hd<0;VedqzDLAigXRFQ_jP`x5@MZ9c0U(K}Y8`5VWs<xveS+ZR<<e53fGxB^WOQK8kcYd_<|?Lk2hjON^e-oeeMd-jsnnT=89l#dI2~)itmDNRNW?S8^0SmpzVjQ{U^K1Jr;<qxS+`%9u+C$0V196a)AmwrP~cr-_(IWeVlAF6!2MI^xsb%1uDT&fz&6+6uOxvr>+%ygA^ntV?~0N9ltrMD`0*lJmsK@+H}Z-m7pokghNzW9(kRWNqSoRvn4hK;+Ns5v4tZv*aBB8@hSZQIKjOBq;TQXJ6Tzn|N3BQ|ZxZU^k5kw6eS>ur)|(;f^`q^j13B=y#%JM)W7xVwec>;({S%?l|H~R)h4I*wimpTr+Hzpl8hGZp#!G8Ah}f%q$Q<FYB<k0t3|o|oZ5k~#tvS3+;QaW|v~2QmsR>3$T&CixH|mivg|OgH^6EStAjX^f_*}jYt5xYcaUAH|!c6a7<lL(vY|7}I(Ad$Zk+7FuTFjxnOQl!04(8$Do@U>f`v}9?AywBCR$3kyVdPKa%I~t7p`oKd9@Fi0BG<vL_0{iXw2|P~x-geqElNRq9U`nef9~rt4rV}TOKPDDnchjF>7{}{5EHWwJ#jc%@G(6Rm_(Eop*JMPyR->4+{yE^4cE5{fUg~l`8J8=Xqu>tKU~hWrE@U$r)O83_fzQ)ZhDsv!aC;U6FBD{UBUn*gK!A6R$^}Wb9M}4JbZE{cA<vftM!~VK#2cQ<w%1H!G|@yEPt^p9+BwA4(Y}NOG6j<v2<JhFRMVydVP@q*UwQpHY@AgCFWbUS!WE_rJ$i&RO;N+EKgGwoav}2$aF+d45>S4Nd*~E_8zHus6M_qw4uY|(hfMI;{tqo^rl|zSEll1Y;gfVqnZI6d4k?d#N&Tp@$zf@bPCzQQA#F$3ZTlk<qUa;9#Cq_MAe^8iP<R=arWHjdSCwvb*hZNM1o)pn6n(=ej=&MZQ~e^_QCW-ia^@`WwJ{Bv^8Rq=CGo`UiV>-W>-##CpB5dhHSsR;BGKwriz%lTIy8Xf^(Ee)or=|^Bj8Gq>jZnJ)@+5Ihj}Jh78$%m_E>8yDr1fG+>_vsQ|OjV(g;q%Q7GF$aTt8M8AJS8aK8^bvZRm*`QnL?`D+AY$rvd79)?bVI{8$x517mQUoY1__F!HMo?zYrjg+~*1yVf9Sea;^wg_m{24A!BDqN%hOV8g7I7et-)<)uQ(G215~H$at!`D@QJ)InirO@NP`TcxC2+geQ}{@Sl4yyVb7Uqir>A*67~}RS9_yzf>TvccB=!XsZ4M(!^<%zJ@F9mcM-UhlJE%Ur23N|Y*4M%`7e^e$$k@|t?*<WYrcJlJ$zpftZ(bn-#;voScC4nY2J!e9Tp&7NZ;I|@xr-Zn`m+NaFmcn8`dSc5!}tfqe^zexi0h6qmo*X4I4@!(d$7HfeF>@%R@pyA1q~NBx_m}4wolc!iQLAl(N=kqC7(I2PM%{bTVQokN{1S%x-sJ<8=*wt@OU`A@_12Q9uF;q&EpE=Xy`;8EG=15WstE|mqy8x74M{a^-prSF-se{Gah3UUt$(7Cim{352-u+3{AzXd2M3ZN!lX$QfnH?$xZ8NC$rNjUf95Hj>n@MzBu`3bHw8{r-e;E@Z>kL)}%oLmD-aG^jPJVA43!cdGT}Cg0K^GbUMUg^vAnPKMP*Wy_5mkBzw&8p2T1)X1LLFTt}NW>(lo)Cw~nzUq6~7$1sufVwn~jmg=YIWP-eSO7quK`yoK$0MeG5y;|8S%-M@HYgEl%HXj$`n{LeB_E^(fuyqQSTeU<i?}-!Fj^QISM(U&K3Vcfc%@+`88MDj>xi3x_9GCxBkdQvEosb;fu9@#IB<Kg5@wy<EQ}YPHOD%Rmc&q()``;(pk*=!7@?qPB6K2&;T07TWuo>9Z1Cw+sR&an;w@t&ljRO)^U7W8-U+6l68#682qQMm(D}q5_hEZ)Y<X`OvT7DUtHWhQ5mKVS8xg&sHbqOr&|C^y<P^$oVEEuUGV=mm#g4ck-TWPjz1t8j}vr(O9Jjp~TE&#^&#;(0JwYxUw?7sb0E|`?`Bz@6RA_M4jw}RF<gI&lg8o{&e<Tq!)g28+HCbo7fTru=5wKBMEIWblWPCdX(MjZI}#x;!st^cWu`L1U%sTdhY2dy|`>`dno=>R}O&3Ql~{%?x<Hz6@qJ?<Ie-GC+c0+mTR&jO|}y6uUXrC2Q`Svc<FgkZr0`lYCn{?ZO(J+B48o;`yXZ02il&O4Vb!QCsbsbG@D2;A4zg^DdC${>mq$mA8{RR{vTEri(CCYJ&k=u*lqE6kOUB|lR%FSm0UMTc3C58kKOL7LBT3)Y4{?o{qBKY71!eYPs4;g%d?XetD=QnuP8SuOO*nP)7(0SjQXHL|<vQ&b31{(<dQDZ+lh626j|X8PHT0bTv<Y`nL$nMmj5PyKs93s&}iWQ<Pls*RXl?^*G-cZn4?GJb#`qK6X~@L=Vt<sZi6^36MY6$VRrZ~3ERpa)Q%Kw8Ay1`SK1NmO95_ws|uMz3p)F)vYuDSk7fTSbh^KOp3KBGQl>QEcSpZNQoqvDYiFgEK#Y2o_>ufOSjrnxdUp)C$~{WpJXoN8ybybRt@>H|d#3lLMFAR6?6|YZU>vti%DGk-9QPl1~Uq2<3Si;T-5dEca5ye2cjk7y<m!&&ttca#t1)=UW-lCF7P;byI#qd02pS@PibFawhu4;0b#)So-{?$I!4fCA^eI$6{b0IJunSq&6U%q#I0HP=k|E7VDctYg@*(_m`_eYS?PsTf$cdwWW>+-yE-mQl*gj6I*}dYr(K7{vB&#Me{dD-@x;DNlL^Ji$C6Ojmxf{WOorYXjRbl!^5*udINp!y$}L#BakDlo&6FZo3*KfXMIA6Rm0O3hHk3bqp1)Q{E~CI+PWE<P0)bc`<RZ{0||d7;bn^zGY)$EZHa;a#ezU~?^fz^KYW)?y!6v@o7hP39jUlV4z!d29Qa9RhQ%H~@8SJ>O|wSH{1~L9U3#e`nu!gm66)(Jv3MzaDyqWqRrb9o@p~8gy=ikfGX7dckqMN{ViveZ#t9nSIZ~^xJAFQgW^mODkN2m0N0wO%Poa9HIQ~Ht`)UY9HmPz7D}tV$n5fCLmWy1-H>2g_K&Rc*syQ9^x_%M-1}a<0cI>7a-_HPNF*U`iNQ-Q>V{kA;3Jld;4NzW@^h$F%&gSG}Fp`JwQ_qF)TVTbqihE7#6(!^2Bp|_2MUwzLScY!It3l_UpU`u5bY7jV!kzn3p>Mg2Lb*4r)xGugY)@-<@FI@DGZ|h(bXMJtN=<@rW1|gyg{q9<)+@F<+)CN8B1*NpE9hp#CK8S3**73T%J#+l%B@`BxsJ4flTf{$>7G=XX6Cor8qJ;n0B<3n^al3u!8mBkjBPk5{S;+1M%>X;-hp{K_d#fpKV?*>2d;b=s*yp*4typW^z(*9$CO?}`Vi;a2!bpnAt?mV*O3PqcuW;R21*XXFUsV37=c5kNUG|_tYsfs7NHs0UEx*yJhWj1){AQ>&se$0iKD2T4NtmRfjA!f^@aDG8;SIy*9y7!s@d>QM9CeA2}MWl=bONFgsU6CfLtw=9w<A~A~L$czyT~GdfF$V2r?@UK8#%Rn_=$nCtwcuw<7MLt*JyokosPYgasw{3Km!_7)<eZTSU24?U15%#}2Vy#MYov4et<*1Bv7x3ctey$`^6mnkOfZ5MA12sO5qMCCDc5;=PNsrT3M3(e-W6=E%3!1DU@NQk1iFm!EazM!*ALsE9vKmMSU_Lws5FXTYQ|hFCI+?!epe3NgG8TNUjpU{|oSf?FUWxYG}718iKwk01`*y3jakoEcQiO#|TA?)<AR#D8Op<pbg538+Q9Z!neu_&giDhSa6vFgLdGzhl<ZP$o%;4BlAOv?_DqbcT?t=^p^>r>0JOeQ*CgKN>^17pbgZ3x}9Ixs~n**hI1EQ6<+(W~$|~DqD+bsuc7p%|-FWgQ~zI0$|P$W{NoYL}D?6>3bPQ?feQyJ%d{><~SCQPB~J6XgiQcz2Fgxc_F3r@+JHG->xRmVzsT-QWV=0&87=|S-HlBy?940qU{QJL7v-J5X*-Ei>Bp73^DK2pfz|;(O6`3>68{{bYnO*C`ZNS(E^T%3cVp;zfvG$4ca7FExb)3X~Y0b{U6i#7!u1v?HQxYMjEmaaZew!q7v}-D;Ssx!%r$_W`2x3&;`Kwi*J=3$%qpf^W(Ag%!Xh=K&%5&R6bcBC-JUBZhah?&ElIBH<wjLZ!fj{vI9LQ4K;s`erw0phB<JFVlyjPqw9;tKS~GCw=ELC<u~ysZD~mA5pD5@rrpZFH_v)(?&(J%ff$yTa<nK0YcN&z7O-&8jEm%=VdREn63x&PQo3F;`#21|$PS~`>#7P{0%}syOrafs`W`hLvq7g9qbaiOPE-rDWm+VrfRq~u&VcN^A|b96V6M^_S^3{MC$=V7C2TR=azH3ZnVo)-P02!usVxUtnQIIRYWBN#NXIxNP!KI|1lVj7R-VJB7SVZDCia@44}yM_bMjTTv>kCR)}A{7hy&eeSb9KdEE7N7MbVeVz1|UZm>ecxau6!&IT(`>evEQ)xYK6>cyKbMTdUo!zpD{AgKIqbcBpv3>%0@PC0M-8e++#96KBLDR9DNwwtw@g?p{*-w<NEA8+Rszf7kznZWr_OvTN3Jsyz9?@K;*CP)B|0xnMZQ+1&hSHMzQuz88v~5qlwASdHat|A*s8{%}IaVL*(dJR-Oj0<X{)L@@p-%(JrF$1+Kl?KgDJyo&F(Gb`}nA^wR6I4eZ0Wc?7|*a)fU5D4u9s{=!btY_{B;)FId61BUb^87Mn979AAbWTV<D-^L9U91+tf(s^`vBvz3aF0(fhkhfagNzyIf@dHtDwNkto;as4`YDOni__92N40@jw%n#Nl5R-z94130>5-KyA#EfegWD!4Q)}0zV=o&T@q2BGDTQaH5|nV9A`bGQN%I}hzT}le-$T@X<s7ABKpihlD;2spKUXrB=fA4Y+|Gq6Je~pbE2TX9tED`SL({w#kUUOIo_Lroc5ISqE_2-3ZpC@QYc2lyq@8u$zg8a!*HnT#JFo?*?bs;l6jy!^fv)QirCeg{%i$yAl)6_%kU~Y~PEpR585gKSm$kSwz_0MSWJPdgOnR1wkepFsqps&6F20eL;Y%;c6h#bTTEqN`kCIN~_xWuVzJ7U<irJV>cD$)wKD_KBq*@HX>$IuyyJUufp9&>Lr!sATXDl_8JliF|@lZsPwH|gU(<=iHY&>NHf<8>!18FQ`U@5*8cM09r#TZ^rv3To?MSX+^{=kG+7+sg(2v}&qZC^`APiAg+i`8Vx^C5Uh_AZOJqTP18qs+R}^5OFc%7U#rp7^`l1xwzsgrqyj{%&6HDXh~wxzcrl0j`oUMMPc$_A+x~F(WeTOTn1dq&<5m1}bNJ@E;>+wviITp1`azL{gWY_&B<V-6G}cS%k=5xyR|I-Qo_U40}wBI)dFz^={qVkSa4^i$ofdfV=k55sPOSK&WOA)6a+^zP;0$-09B6T^_1J`K_&8-4quwRHN6NACpUzU%<d@X=j)5h)g(<Gg_!SE(@9m{x;cL6j_F6Y{iSPxgnYF{L6<NbX<K1M575rkmrVmPqfKRA?j}sJk@H|%_=DUVS`(kRXNhaO72A4A%wO{+SrIK@^aPvpXQj=4idF<^!qiIO-FtC{0i-jKJu&5XA6%>KxP|{m#Os3e*^amWauD%Fsd6vXr;DCGT2^;iN<gf>gTBBB!GFhN4}*P#uZ#3CL-vPryv%!p1*Sp0!5PnQf-Z7phK*Q+0#Vsq5zPJVJ?e%BXCwDN~-*a=j31+grMuoP*sW~I~<y6xFaU<>U$LG8%iCij?gR+KF32bwf32<4DOM5t{$A*IAzj~CZJL%S!ZCZS%QtBmHUg2t2PFxcxAU*a~PU}l2Z=_8PlBDLg)IXdkjaG%nyuE$_O*SGZ*}eb^*P_@887_aN?(aghp1~IWReXsFF=9*mT9DVL}SP2#0hr1d#bZ9#?b8!mH|iN8`JnN)HT7cd7VGoR^^-N#({fGRh~odc%s&u7#Kji1B66@TK87#RJKXiKqf0fh)q^T%}4ovjZdt+JO;y>Vc4D%q=pBYwS=nuLH!1K~Lic8F_r&OiO+Keuz33oL@VZjDJp75QL>>H<4`%U<2Vye_%PrCZYWaU53wh)&K$hih^CWlzcw12eK7U<7s6`$9xVF^>dwEr7Bot!Mk};)N9@=uirv($2icN?Z|-<c?(m8`LP?0|E-AQeX&7&LA(A!II#W{q1jS}>u=$nfZ`t9OW$9DIfYSae!$U%Vm3(1bBXfl7J--*UCX=O=^oZ5IzC@*=twMv${!$H7{dOGf)%e1NP!PUpZ?JHVkxQyl1%vIQ+2!Iq$||n&G}ZCIs)65k@h{*;V9NBZeF|-#v7<BNmvphW>>+X{Sd$)SUKtHimNd*c+jAssf$<~=Z{rqdvfbe(ea?vpy!DBp>bwBUyI-i^uG>v$^iv^y?>-gjSFcBX@j5H<DRl#yz$sfOwY#5l|3!IYScoBl30(tk5qopP;_c}4QP&!vWYc)hJu<7g-BE+^NF(x-?YInAyPFC(6zteS(6rfizVwEMDTEl`U^^&+M(898yx5eu$^%HdqxpyRrV&|uKLGW)1oW<6r+XBw#__an;tQ$ID9GwwF5*kd^kxqU@h%?bx^T0zC(_tLCA}oOVcLjB4E;<ERT=2%%JMg4|G^)OhSOV&`k(g_nl(o$`H8QL3c;Nac8>t;HgkwH6vy2En_qmi{fX!XGmwlRF#EHC>>HO(0fCx#}|Vm<SOYsL;00>s2$iiA@N6%qKNYrzxF;AK_7!g?~kw)o5gxuHI?f-4OR%gG*1JWI^VeZRq^Cv^JbnQibIHID{W8C-9Fi1Lh;Srx*e}PJSnZno?fOTrgh2J9=<G@3#k^{&%PMvGJGuf8cG0?>+~X(NO@odQ+ya=8p+PQz_BP8&GgZOpZg1a9k%m6i8*K;d(kUg%o8)_o{9BH>q3?EpO<1vS6|nqn8}0iJ6VG<<OGb>2+;p!tq_~HLXK!id)*K-Uo}y*FrW&OSrAs6|GF7S&YQiLs!io4NrFXE^*Yu;))l+vQ!on#DT92hhuW{MfiCU)=sI^2rWlurpC*bbG3WFy&fpBZooLo5#rv@)f<r2#oR&#00b98piZ}10H?o839xyd@81c}XqSkK)R{_UiU4UwZ-UAkTNWCi4h|n351%`>dlszoXzU_Pm^PJh@3B}(%uE);}3AITU+#UBlcoTe>g(BnGC^8~LjJ8CYu*aN_R4_rA8Letgmozt!k$p9|X5Kmd?N}hy>u}vMFpTNlPN{5w#)i&6=}SwJg>-Jiw4^eQM1#<2NN%Gb4S@L>E@e@xw_Du`yjlFWm;sp0eLt{fG=ePNwLV0IREr08L}h<0_CgAUsUh6j0q6D=Gt2piI?l123A4&i**@=!u*B_VdM&+Hc+7$zbx;hm0;?H-Zka<Mjco&+yB$5I^-#t5e=l%`vy^M;{i9Vdu%VDA00a*J^ZpGsOEx*8MhRT!w{UiUnCW5+&+p>t_<W^DdR$ZOjFak`1%dcjuei)%7@jT*Md1l%(tWAKRMll3dTg}T&lk#l0(@^|%m;&X;4LI%V>)@RTuDw5?tvGNx7x?(2QTI~#!4!t3;_w(?h?UsC8vl=%{0CBUp$K*$I!w7s&Gzplf?=4SgBR<s?<WeyL{%LY2{iBlgRwC6%-fa&%Y8+LW?}pvkw_nPxe7m+eaMr9tcVLfQ4o-GZUs(g^R0_vqr*m83Dw+Uh%;=cm9pR^h)Pp=VXoX{2zcAfvfvy!poWYz(iD`=DI=wyfS@B3S9snhf2I#N5i+qM_hGtcjg3B`5VITrHvzF-=@I8mzTB%u}IMX7gJG>04*M2JT6O_ZmM`DSLVDZ5h+BMBZ47|b&v95wT$#A?WQ{f>Bz|TXVel(`q?ZKWoK6KWnxoD#ckr@XruV$Hw`5^apKp(wcVDL>k&E0qntzU&T?Z+I@`!(&ANT@q|jkZsz&hQO2xYAL55&ZvI~vIgwPNUgke0a@!Mf6*WrvsJ$&V$F)H3&s;_<8z45?&$oL1P#B>u)X6R%)YZncRgWL1>xXe7eMTJsn5amh*x_diFtHo}Ou>++`oR&kEfqAb&&B1w3WajP>;zB|+RKtwF`gw3Gh>in2SUQgbp&xsk4Wz)3ESWweje*2IJg1Z30xx-z_}Ixm_@=_2!E;Im$};ewDrsYjnMOE-lhF=wE>;a!rUb+};=gCIBpPQhu;GS2-tnXur}!R@CVuQ`OwShZvNyI+Jp>MG-u2K1&P@_)RtWg=@n;ZsUdrH;du9^NElxKomKCbyxok%cYvAEuSz3_kWODXc<73vQz@tpZ2kAg`1eJg_o^P1%1;JuQ*O#3`jdmQ!N{p|U<-Y5#VH}0wROJdR+cRNu>?%@^o2e}mc*|<*DiqO%l^t`rSOK|V`|-2iGO6_mc$6gzo;8vUfPqFTh!4hjVD{3uMpXN1v1^kLzT|(j@bG-bb`tp>R<=VElRMx9hOhos&ucT6xgJv0TvieSJ@uC}Fl2$x4w!YH)nJ9>0*GG|zdI)&^Z-rZ!j}-75+(rPeaFcQH<fAFV$BPod2OgZ>Teo1)?lk)PREsg7}&V}oQ!I;Vb2At>`)GwL#A1VE<Q#>m`VqQ>NeG_X=`S|KsI$S2dQJZJTaP0_?F@LslrxM;3?gq&s?9I$O1tIxf2=bTZGsqFGRmFjBq5_BP`MqiLe2x53sUlph6A)@!%nVn0*sIXsos`49b<kAPj@jTZ26UQ4@KyY>AGo<ZCRW{ymfH_S&?-q+D24chKpcQQ_JMCz_P}EUQmH&DcI1I!mt{W)Z8;b6V=MiqRbyEVxc>Csk~-D+b*_>xzkdj?Z$%06KAC0mZCuOGktQ=&b8BivUe4fCnIP&u66r0S{N%VAbH<gG>}<m5+C4!v&pWVFy$jVWZDrF<Vun!Lu3me~-@310q1W)PH-~K+Jh&=)fe1xuNTfKFRw(`RE;*<Rx<ZA<*JRe)+g1=pgQrqoxy6o%V?x?u5gdxANJy-t9YzrL7HES0ac!KQjbmY1n~S%^-SF8$@ou(2mbBhhHR6)}s&S8T4fH_`(;<Dz)wr5tn~9l0;8~cSOR7I9E!TYerm6i9(Gic7f9q^+(e(|82bY%<fZBV(S1q8qkA&&tn{dO3<Rc5iNNf=6sVkwr(ZdI9cY<*_a(MW+Fbfxjp<NIC7;A>i!5YfepCtMBO);Fy5bwih#?ccelqepE89?MFpHTJ~$15M}M&E(xhqnCe1ibplW+Kq8__6+@Kf2eO)OWH9g{c4f!j6?6KS&zKNeX<VD2KLppfRfkCKNaitUiFZibC;3G>4WCg)izS+587nQW^=EDrc-Si)<AdC>#2QbHpwUj8rWrhQK`Vd^wKM@J0j8w6kF6_5hnj8itw41k!xq5}adlmouG0GmeLqEHrIj9vuO7(LCu46U99A#d1%-->v4#cL2uL91?8~`Z8tOo!ggr*Ka4i9YA=H3SV7KkT|THvEYA=V`TF)eL~#f?9@$y8;(shLg{tDxydA*7P_r%kYwPax-p-A1}ygAzj;Z3@tQ^#qM(sVuwpBT=VMwJaw0T#$7)l>}vjs3T@-RUOcv3(XK(fx8SY9Yn0vA!cXV#WO~5FhW5-52r8p9fwIyLtRZWn-0U0ch@S^Gw6xekRVF5I0jj*g<S>mgxzLXB8e#S@vnlN{F^Vktxu|L@XBMJAA`ULN9em?y*i=8&c5b_GAi2wtCb-^%oNFrAm)R`cI>VFy3M`T4lgGRRK%$rx?*aYbR^^}ox58%ck1GzJ$3FJZx~juhN|2vpr~~d@w58()I>2h5&!XlmIqCWak)@@nyhwBvkYy!e-<KQz=r=^hyHVc7!wi3WX8A1`h5wUj3c!P5{M-5MzOpm<b0@zi!dkU6t;zy3o>C~Rv?N7h#645hznvG{J!s2(c0NUP!(2aW`Y|fM4i<Xsb-7)BwKQOaSP3$QNjxeu&N+%Nf~_pn%r*?heXnrQ&?dGLavZBRM%NO?z8HH#g75#A}TeR)D$%SG<Q6v<VF|Dp^V$N5yK;>wkEQiOEMbVBUI>FG$AH*YBNhgM9u<MzVi_6TGtqGgP=#@TIkE<m1yJ}uqdO4rc}tmz{m_xu+?ch62~|dmE!=ZZ=fS-?uOA1#tS#f3jH)1P}YF$Liv`7fge~#L?v^Xj*+N5tdiok{F(32F*unvoOpFW46K1*xTQjj(sMrWExPauupZ=x$qFEh1{hz_WHL)z$^jq>r!V^n?XH@nQ?3MKyb?hz5aqkgSMQd}os;n-i-WsNS))p~a@e*$AdV&_DX43IP%VMys#y4_E8WBAD4=i#zu~~pFM_QFtbKs{rZGW$;`-~*-_Vq<Svm=fqb%s=eDVtxzB;%f$4e4j(c5HzP?gnF2NY#e+7T7g#2m2S(+j8+hmNXq*Egk7HN-VCRRCPe%4WK#?8;eZfLc7@E83XX&^PD!ciTxv_UY>0Ls-2)b_nAN{#O0E*u5w>F^ZEkL>vNmBG~1e;dK~^oUi^nb4IStL`3R=GM)bprQ#N4d$2KMkPVY6TrJ$xroiW3*w0a5gz5w!A3HAvu`9bnVC@=|K6%y(-GW)5T5!YcK%r%mQ)=4(@N0U|KO6STw~V3dxU;Ew$;^Q~);b}C#SHlJ6aO-N<8<%w{d&Dz&hIDPq5`M0S8b&zQw9iRjaqZdPSp$`ZTXGho_o-;_Izoeu{oq;o;NKRfGJ$GEF}-PV(Wq#`M?N+V;V>kumaQe#cnsTFYUE8n3W7G|8#Q$2nfQ`Wy`6ej6BhT1moAhATWS>z2)+^+;CFVN$oB6#j4ylt|a}Ngf<=F<HY=7mkBJmLe@0fLQ)OJw5;T6$-GdeAE`g8#-BO%&uDcd!Ne<R^S`3V+Md)sd|1Kn#M#C&og7bjPcxo&KXC?Gu!GGm@@&0uHJnxAfB?O~DPRwOub8|SLBPgOW63kosXLd`jvQF<pHs#uJJ?OtKa~(qWXxu)knaG)>K>p*GBLYNAI}gkBP*1(3G1gGJ)&4oF_S)Nrr9_V^u#8`op)l70B=F2<MQ-$baFqI)iDS0f3fMdi41};_n$Rt6n+)|HGTg?PaHAdY>_P8xgF-O((YW<sPePCHdW)`lmnxDGz`v$&uoM9um*Z3hnfx{Gpf4AKf`j*zq`M<oJcqtdmI|!u3(Y)b-L42j;=?RRJC>Hky9$p<o3wAHoAp^gO--<HVGtg#5XsQV25kA>Kx9Kv*VLqYMw>@3=A&8!+5(yIgsmg4c@}jlXztxMog{k6s7HWAMTcXM~T9KsL4107nZ-Vjmw-y59l`o^8Bs$NHHttfz%Rfe<vsdG3Za7a9u@UK~@cI`tWcz2NEQzAkT0>(h&~2v5K~LEwd=$!U;W4oDH>@>pt=WmRTmmjhKy5V*JniZ^SG%(bbP9n(^{yR4tqvuLMR2PnQ&4|I18!pP$*WfU%%6px%xsz4#pfGXhJcczS@%G-+;FPztozK0k^FQ?M1_Z*?cjBgXg?A)+vWGw2Y6M*+KHkP<8bC;>15*kYPHT)XVlgSw0##upxdlo)V=Qtg31DyZQ!JQ$(I3pxCt^YyGMfQ_sGNx@<9qBI<xejXA_3RQ|bJG5lCyUDwiRxWr@V&&mhp1ty5*W*YbbEdq__NjL2eg1Csy||Q*z0wcgcRN#Dp8egELQ#?;vU06l9!mKzyjP!h3-jnpu%RopdjnxQcP^$VnJ-8BimgfWd|#$K+4=nNhqu<xe2%fxZ(<G9@DeopMN;gP-ukONY8<7d#<k;-B~u4`m$=W_<tB1S@si3{UQXNU!+q;E1*@9`x5`Nnlp^2bzItb5;%)uN4HDW`_x>E*;D!lkZ!MgSMqi0%t}6^3e8~1KDKiBJHjn_qe|@ErtyU{zN}!p-Z{<?V6wznOw#byx1`eDMDH#AD2u`})PilL)SP7GwCv!dQZ>K$4y^{qnVuS49tABW04=-~o&R?shV29$mJ2^|u{kGCB8=3-=lWWHBp0S)c5d5z5ciP(O?~!S>I&kneWbX9q&6wS?#0qr(K!gX5!4BBmor&70`JpHl_XQ<AHV6blQA_V**e9YslNX6&wM`qFp4{$yStBZ;M6d6>oSQWq5AE^SX8ysE<e(M1ed%@cCAOLCfv<C#*MA?|pHHtSIhNw?R?)M~m%|D#tk5NTE7M?dqGl*jo@wH&zWV<@>7Pu|u1kGFMeHN=2~$#Fa?eTv3gV};_ar$H#ZC$_)Y_QbegclN^Led4&~Fgoh4!$Xrla&L<`QrtoDhuxA=-Kzy#oj^NJ>UfeBgQm737rbs64R4t}W7o{tc~{yf@oymdwmlF<0V9289QAr?)vGELhwVC=57p0)df|U4kM315(h(8$|OOoqp|j3@iHt0tHNq+%B+3>0Ih*CEk)Jx2aXq&S|GBrBYLoR@z3*6$4x=!8Q`5U6Ps0)j7cOvu-Zs>ErQCPXwMH#jK?I%uOP5_jx8mf)e?v6$Bs!v|tzk*|_0e=LC{*<ARMCtuLg^p5s6=3+3uNu_uWpY79f+u7=Y{C*@FkS@%{vyA|`y2#OH|Hd(gAEBdG${E6ug1Vx{nVcF7azk*IOHUYs-ch{?T*=Y*M!wHhF4mLqqXM#YX?CESP{_I`r*Q51Xe0B9o>8;qK|5sz`)r@I%jc<4Ft=QI;tucTE0TY~$5zdJd25e>+A|)<=N>Xc<l+@pH{)^$y^tW0!YuRpR^Ve(ZrS{IQKBq07FLoB_H|s3V?#80lqqSQ9tX)K{X}#EH4sUkbG|pXf<k)i0v6>@}HAmaiOl|J!bZw=+_GD?*{`g+k6aT!LW^C~@fH^K-w>z_Cfi#gwy_0IJxr_pZ$LsH2J$;OI_lj6FuPqkY+4SA)S+5XTd?h756TC>Ra<b#Jy=i;93s>>)tNtQ|R9YQ7_fCOk%1(L5_RW-|+T|iQ>2lWeU{05g$&;&wktH^@w&N6z*rhXeE3jmNxeD#jMkCQ@Wcj~dNj?q3P_&1XLdO<S<WxLIqm1rT>GL?ctvvkrWm}}SP0U|9?#8Jxvt4vv(xtp?7Y~j$tVDRZrJ?}<fCPg;02mmM2gLDcKpGB7+xh|22Lhgp7OVRj|2?u%<$~}+b`o_D&A=P#;s7GxUmzi@9Mta7RXdE(1~ci2!roP)r`pr665Xq+Ngry`?O7jf6m!BfHb+Z5*?fGqcps`cbmo+;L?`&OP6twpIu~*IcB?ns$ugWZbp5<ScTyUit)!Y1WX9VjJ0{fV0zWue@#f=e9gEE?_2!vCobNC|=lVse09&gLEpEN;@|`6pqhP(TTwdxC-ZOh3I612MDVyt5V2Kw1o}3K%e_UJ!TU*zleRDt@y7n$=iwcMUhHFFKdz;qT5TL&_WGl@NE;$QJB}tmCo0X>ogR}&Q15vx=vwRv@s(JdH8*<FDz-Kqqv7aP5IQtG@k8AVbl#2vxs8{(8&K2#&h-HBLLOj3^_y27|$%N8h<jV|>+}{%tQAz4-!9?e5l)^J^bU};WElnQ9AcT`pe@9D-;C?Yx*p2cCF|5`+kv#lNKBW<l7!l2b{FHE?e46agZ&R@T#X7Ml>7_3hcXY&H#~6c8K|A{0r=K55>0EuVYpRQks8=3f4(%dFDHQ}_-D6`WL4|!<V#gJs1tdzMB`DL|sN!rr))<51X5N(k_+s?%6m*CdO!Vq}u_5_Cgnv1Yp5BRE%Dd(Fml~>3I^rb~#nbd{2P>iP=}5yepYfNyc43L=T^>|4Ow!>Uu4ai2#!$Soq{}svbS&l>=7~5GF1xj9@d2OUk#GOQGQiVyzySy6G;S?qOOlE7>GMt|)*pL;J7AgKvBcjUPct~FdG{QkaXY>Gp`DIK=+-Span*x)X=q;_POr2Uea{70B%>i08sq~Frk;UDr@HoifnqS9q4Q#dzMvc18T#%Uu0%T{bDamlAOBX;8=t0u?MKIajeTCpT&YdN4HO@B$3Mq0#~1EJ3ycFjMtfv8Wa5u2`EA|Y_M4q}Oatq3XSH6v7z{X%^l@SS4iG1a#uv?785LXB7kZ}M^}XqdmX+Sgn+s~hnC^t{!0FSY#r2+$=kl&EA`uinAuiVe+O*gNyJOJq96r8yb5`@rlyZ0sncw@s1QZaQ(Pmln>@McSq0kZK`ta)Dtg<BQ#-TIK#(R9F7#cZVV_(8#wIkYA%sb`9!OD1&zFaqf>4gY=CrqM5kIx?m0>}Z$e<2R);(ShJu>}K%mcTvLth$rPJZ9sJ-hopdky9l?8!C%wPRUk->2GOED6Fv^LNUT95OPEjz{yq`9htv${CP)>3&=2Pw&<%k&HcbgQm31mM|N@w0Dy>>#8~C~7IGUPjh;A_i8r5af5JYK+#Q_H=5FpuwFCq@7<yMQ;g2EZL(dKXuIZkCdL>j~Jverp3(j1j{o(OG{a^zd)gv(Ke&qOCSXD?%`<O;0J~C;HDzI?0<AuUtY`_)}3CEJ8(SL5LAuG`T6r<|Qw;_Ox3{z(rDMz^3w5C|V!_S-j^svm{M|~#nu*A)f_hE?H!mRG|z?50B9u%C=yHB~<aGG5kXWlK_;19;HE2GbBG3vw|v9HC6y&iAeZIn)7RB*5;)xT*~n@?_2z`a5E&Sp7-K6NjoCz2N^N{nQY3Y?IH{Ql9hy8Bo5lW!C@Sz=i@)Y_`D#fssQ6{WJf_fEXdsSg&T3KpnVF0UA7rOdR5nKxVf5uscc%86P|SHS#{X$CB+5@iMMJ!WwH%(!6e8}NLGOM;tRH+FmQbfRu)%KqKrig}YF!}X}YBu~dhzBxJC=eFx<cE>0~YR}9D4<)P?Y9s5)s2L=ck(2cHqGCqB43}GA+gDWUTrsgzbNA*}wjx@CZDeSvuXsSAP~+Pv&E8k78wzKbQV3uqSm|bk<|l@PYS(Xn%-<*umOXHZw|`#Y_C-B3J^qo&YaUa3M%e|4dB$)1>wZHA95kunrBsH0D54ewTYM>!6l{@);m3O-e$0@P)EI2D$dDB%0Rw_%cxuWMM|`&nKRF%LFxx63F?FRiS&RQ5R&7{A&rS<G{{_yDl5V2)r$T)Mh(zP3zc4vbS2?f9<Z|9!N2<~?&wwCPtZJO;y|}!U!kxlw2(2yF9zrcO|AgGxi9ZNQ4DO3m{#FoiylSxV&4vh4l2HpVhofg`!~$c(;L7Yx)PB*kLRk#?xjl)nEdk%hoSzGT$0*16S$i2$af(We7Zc2~rhNPND(3}Z#KRjA{78yQeyOH3`Bku(-w=OTtY-<bZxJ<_#BjZGcZ`5e2MMS&(Y{|ZN=v{dUVjo42sAtVen?^oaBL@tPN6|ClEEk|$!p@Os%s;suym$s>BjJV=Jay7CShc3a7kOVXXM(SV!^;zX^;|>kn8%+TPTnd3@_^)+l6M5sdDfW?IYPzPC3i_cb>2%qOJj+0jqp)!3s1VpvQ_A_SxOUEN4if4q3HDf&onp2P09}k0?5jUBM(uIU_V^FykS3+7o{rI{`D&!F+y)upUfxv-BP6%6jFyh*cON@pvp-Fp`<g1oKYVzaxb8nB?tj(l>`Xxz;({Zm)SoD$wUVnhxwFblnP?Ti2(S|49i$_zOy*z2g?kY|<cU-9A_nInZCoyE(iS>HQ_iCIw<<*p({BKK*kEyKb`S=rdvJM^u@b0&;M!B}o?WQA2MC4FLWsAu1^0z;TmF)7C!@;}Ywcf$ISLw;X9WL3L|)?fAkEi)M}0**aDGQjgz2bWlnXTxvm!{uQ^hNCOPL47GH@ut5_<$R4MZ25jqxdZtJjw+kJ+#KjkCXt$O6`v#BUsGpAXH}EATzcM;eH-)tNSslc)&wB{4s!<?k7S<Uz8V_J5cw`~}4SEDXNoB@Qzz`xqocZ7rFAC+e4?gE+Rc^0WZsFWQG{9!%Asz?Dr5F%DPJY-F4)AGhCPH!>9DZZUccWAgMTDv2{|e^y+EIc>I)CSk9fcgM|2XKrO_z&T(H3eL9aavHyKSa@Z~pB8nS5qVgo2Hu4RAd2xeNYBMuL3=uTcWqcw~G5s9u7)Y=3%6t-e_M)lFB;zr8)VTrdICmr(1k^%*YmtK&9A<&9BebYl+=Tbu!^+WmyB&>jv{9J~tPP)~{QgmsbdfF&@Cye|>0ACRU*EIvgU;dVz$<jp|@4c`ERp8#$}1$RdRDr{s&SsN!LgyTIzPy?grFd?c#0a40yS7aqA4Lr*C_eZq;FdLQ?I@hGv>Q;J4OSA2*DE7N%3`$3mxkfO2)DnY~2P`$5ivm(VxCCpon79t?RB>JL!9S8ZE`9zpa6n<>gaDd$mCD4w|A^gZ^|i2Wa?fGKu3IyZhlsmr;|HJc=-xB>rfJOsa-`&1!e$kvt`Q@BbtX)yi5SVQ{OjSDl}iX%+pd%*?!|wsueWt~Oz}Uxz4egx<omCl>W?|e-OIR<!sA8lQHDj*_C++V_JfYMACdtrPi*|%eyubO_bIWkt6z;azx>y+HxseFZeJBCaj||g^$bpWWzGFN;Ik<s2;CVgw*Y<=n9#uY4HWSyA{s=Lpff@7F!Qe{8U&EN39XxSIzq!sfFJ@drhZ$9C!qXTpSgsAWxYybA_AS6$s6VElOr>}2m-QYxP4&d>2?Rjvia`xGxMn=Npy5woE$PRJ@yJo+2;7{LM$bH9ERlrc&!3GZv8C27>8O?5MQBeg7GALp<&r&7mu}Mv8HwL@?;Vx^*7HJQUI}HtKX``cf9|BxqT;Iz&>rcBKt?|A%xX{iF2-cw6qZeRsl}@#1Pd}M5hp?pK3Fx5xi)C739(`HKqmGM(nv9S~KQEAZt5GI{26yMULeNn(hU}qb{*1v*TlB)oJ_Cs$ou>w#+`zWdBYYjYJct*NT=QXgqX2a(dS^tEBd4t0epfR|&FhAznVPu%w~l>yAL{N~!{dD@%A+*}RQcg1-W{A^_b+Iuv&r?768WGyw1KbxAJy>c}OLwe|x{<PY$tc>sS9qw&phRv4JFr%QH(i?8ua(QWUTg5dcTd?*{e>XX=l-xN2C85HEmKv<xN_4$)HveHFdk^H4hdyma#pH*VcY+NOA#cIqqSI8h&`)3T*?M+s&p8lv&Qdu8zD~4_L#}d_t><KH|Q)q2C9qU!hak)OppyS#~Und6aRhMi^M2BG#IJven$_ZBLsQreKLSq$KbC=hW_5rpula>dqbqYdrTJqFQjBa>A9n7o}lFPm+0-+M(Cef?&g>rO@0fun;P1T_BQ7ta{t>+9`ylqZ^Uq3O&OO@gNocn*Tw)JQv(5!Q01G3|ocfuqQh)kIK+d?l$YWA!wg-A%F8cC@6AylQ5fgn7%a4Vib$w_=odSVV})Yg#$3GMPx6&WRw0@edG9dmEQb+}>EfE@M-Wmo}<JIF{kejuJ^Q-iB?G&;Wil;kxQJ%a_T)(KHj+Uv&Xgt8yw_BbJa1gL#>4#T?Ah_R60eCKpz0EoRSMa6CCUBJWU(f@qdbFRgH5G1C|l&w7J31B7XAPK~4nza(Hc<RBYRP6rZoVMT#w51<n;NBsGntuSJ`^VWu$U)WXhLp4K>FajXK837+UQW4Ix!NBL;txsHZvxfo;uqpHwJqq5Y>z8hf3nLh#St7I-@+kzpB^(NMv_w`*?U|6`H>~DgC4||gzPQOF^|!eo-F-`mySu#q-Vsuk%n4HjhRUR2&p;9I1UB^0J+CYp7hNUn;ZP!`y~Cdf(H(bL6@uoneX7iq5FzuVivC65KkVRy;~f^NM&_NTLd3Yssn+2XPw<?p?}z;Z1}LY)zD42XZJV4dEi);oewUn)ExIryUy)nEnFAmHw`I?cW>c~#*9Q0sAeicyASX~sZEdVhpyxsxr=2(P)%j|BI6+pjWP=0mD4>&Dg|Q=isM46=4Esj>Hz(ngD1*_Uf~IhB2giq!;Fr}45x-o`3Lvp{Zu}rM-MU8&tGf#to+;8ncjy|%*|+cGTgV|V*;OsFSgNGsSS<8*@}3P=ksK8p>x-G3(?d`Ky74X{t#qdQ=2GRg${9&$KUvt9&i^>G}D(M70Baibc$$v9QGqu8jT+w<a)X7iHokcIvK%G#bo}F^u&Z5pni{eNn?t5XPMuq5qTl@>)wmTHu}z+&O~tN$P9peJd>!K7M%zO>7YwUM*b;8s7j9&Iu-dzR5jfUqCL*{+tNA=X7FytozlH4AbnP-_U~)H$-W|^f5`;>LEjw7LHwN|)8DEy2QTxrC<N%FS+`=y;jtKUZ2QS@2jlgX#OnXb;QlJQ|I&o|9TO0}JJS%f)H5;_MFK-yn|Kci<X8kUfr97JxONs(J41#2a^(H_sn>xhFjtR`S2`V8{U+3*%+eV*r%uqsZi<+!pwqJiVx->UTUZ<hW3}FrGZG_lgt;>;m>ls2Dfs4Ka$ERI^*z~k_mIuK-;tcLv=?-vMp)XBq&09Nc$%@sQdMY9I7zoNF)d4%9b*+L*;<`ll}0PwF*l>eU;>QD1_aek)bX?-w)fw?Pg1mFAK2G?)lK7fKX{>^v1Hs>SHXX|j`aQdG0&ym*%XMgON}R2##!HQH1xs`)TW6ZEA_uzvx7}z>PF<wil!d3nq=JUrx>rI%Nq`otl#HSwd*Pz=~aUK5Ifowy}&@cQ1C|?!O8l~ILyr6)X5gNO6U%Z&eDxqWbo-yLbtAqpf=oH`^r;g$)KSZF>wd5)f-%&c#yv>k8u;fLJi2Dq%t_5>JHgVGqM%_9}d&XR+dk*pR2UklLcY%L0LYfws213hNq_i&80G%fN|f_ThbH7>|DP=my4i7IP<90WDKu%`-E*p;?zLSl3(LM&=a3VMlm|exMhj7Jj;qyk!xp(i-ox2!?!_CyTMR04AN?Y<g4cf4`Jl{l-H0&(k_r$A4u0C1@#-$KM{zl=KLTE%ywK;EpKaPMU$Rt28r89nVaa8;LB@Y=p?1cd!cV$G%=xl{@!4YxjW}Im?1``)_4C)D!nU%k<gI539f4_;M%JE=7mLQ*%VcF0hPiuM9^SIvV9sSCUEc2FHJtTplOuj5!1Eu5;M`q?eR#b>#{;QUcI0mVKRqPS0i)ZOt2e@1K^=K&@-e*A%*~HVT&+OY%831S{{RGC1g&TB$8u?pAZ(g#Vrox{lwX1T%YiBiN$p|euCqt2$oh?M^&@Lf_jectYeYr<$s)-i)S3hr;sNPubXflmOZT2J-9Pk0WS{yr6a?}ihj{rW9JvFSa+OF^U6r0u4?H7%wi$ad`P%~!oUJ%>qCcnvD7%`4)wF?FQjXXXd3pPeBjyXhMrInbIs__9Q_AL6CRH|e|OnvabFip%@Ko(T9+JwwG>%)Z};fq@KK)9^BtH1<sL<<qzAO>ULS&q=$@Ohs<Kl)HhV@#c76?-9ah;3c%vVCp>PHhm$aaJd+BeT%Gg?NU2uv7NT&|go)dMzhL%c)WdsfgfZQ=eC*WaIWlZN&4da?Lw^Vd{X07Od<5tD<3lzP~D{^M%QVc|v3JdRzq3gw*`URdpU;)fgLf$NnSQ~R64}jA`DS<1#gHfDQ2%qFv)2yX!XtY0EHoSk*5Zl#o$%Jr^BwPY%Vue|Ng7X%4jqq^SsG?2!el~Z-ikF~|yr{e6@mNc<mTBojt_>iIH4e$ibVmwMuxt*ar$mjEUS{dWZ|fBDLZ^t!h@gFb6hM7tjArbBai}e_%sCq6u?)xqv3p`2aG5z@+i|?32bl;WUr64)ufA10SUWnk+7!q618NFe+Ig?z5V^2~k_`QVi&6C)jLKK!POp%x_hk0c5wthwjeva@?X_CDK39epWN-a%FCFwD>;FyFQY`N!+%2}NUGL|;1?L30q4%O9Du=%8F*{e2@(an+RIR5K=Hlh7-?i*n(FImbsI)u&%TL0o{~WmA1WJ4yn;;E#FpH+s7aCTO3A0kcaZZlHfmtGKJ)ICE!%hVrm8K$qmfQbU9AH&Z0N2R`SE7@T?Vn88kGm@e!}fD0(W*jiSNy?zCz4<nsV$B8QPZ2Qm}L?iOh5`h%Nf#VbK;#5us3v?)O}ZwF%-H990hTcX^TL%&(k?yQN|Ue{PhCnxPq7`=Xww1U>x56Z`o-Iu{Gt-*CXLRg2ZrLv~ARF<Uupz-uIY{Q}y%?0O}s6&P81?%4L|D%ac(XDzg^uRwIl?PwGGu(lPnEeLW^2rjJ`4Klo5kE&l>37n{~2uLx5@vUR`wZp$i|mo46*Fy)EMw|!Wtb1m>)%XdqzQ1V7ip|TdpCz3JZulv4M;B!=7nH}mMv72ZvDH|k+$$@mtItKc1aTrl-x#X2gJWOdx!pr@Pi>AEykII$VJ0>1@!Ov2EIqQG*M0+{NB(>!5;UwJ|t`6w?X(1EorPQ)SP0{XR(5vp48x|;?BVzb(+}#!f(E?xhT-z8$L7A!Rzk2L3AlCTU`a!nZ$_qSC|4OQDp<_{tY0_wTK;BwCS?~)5Z=@6#p_8{|=Eh>uEDhg<2{*?}U*zCr_+cmO=J{ku{fSQ?*#S+=5W7VJYK}#9sfX(J`vc8;I34kk91cKB0s6roLw>83Bs*{3wolP7iK-&t<z6vIZXvSckR9Bj{6VgeksErT`7S!Ass=s7i&y4Mufz56_(Kf`%{?;@;1cSX0~#IPK|P;=W2a{paGsN#4ZhqTi8G!9wXlVWQVx5hP<|azm`S47Q|&%b(5jG&$|-XtWjm#{f^sAdYMqX>4ho~3HxYe>PIZ)HPY?q3D$1NK2cu_JK*_;+4xb4aJi@0cge18oyQfxL2Gj#*T^b5E88GzWWS;Fib?!&sww@gRAqd>YC?O&gyph)5@qf#%m$DvbgM1{d3JZ1gAXCUa^y=SQcW}|Ej%sggMUH_^F~g|h6F8h(RGT3W^P9mGsq$pPi+;|CEt40Tvoh5NWsZeBAS?LVTcKW(@`4$j<|e;|nVHlhlQCFXq^lpsN?j%%_Q|RsdVy5DsgS%hV4>h=*z1zVW@D+gts<kP8FPn`O}nN&_=kay3o)b#jUcK=mex=aSgBKl9!Xnul&qS4*Nk#(Ht9^J(DN6RGvdun*uO$a8=@F`-@jBFbSylq{Rk(4SWAs(N~InLJ&!%|SfxX_FD!B|>Gc1)fkD7xcffYgy1>SN(D5x{V5Po1FWA%1ticjZiuoc3h<}4hVN$Xtc~+YpWzA%&%;rYIV6g#!lUJG=`?|R|YZms|Nn7p*<Q`OOB~mRfy(2fZHWOn{tF@aiQyi{oh?mX)d>4@***T6_z*k!1Tt1$=y+tcx?4;R_gNTq!w4`LP1bVJ*P)q3!mK_DUWL|IbAPCFO4@$G=+W#vq=<0K`1&6@;+_%<k8=AI6Krp&-WGbz09#^{n7TWjxsvj-NNOu!mreq^#aX-gT+YKx;T{KS~IFvx1X8TQ+%LbaF4C=k|lCoudG?Dur!^X!-`3&Ps87B*_PfQ}^b6qeybvS4wt9KP7pF!@?wPnUK7kwsoi|WcP?6XW{-Lr%%FMG!w8QPfA675ETYd_e|k2QA{B;dJ@c6#Rr@h3eItlvsj*mWJmUX!6<{9b5v&M%0`Lbee2n%=bz!NbA_u<|32xDby!Co}S!Ukbq>4eX2`@%QFJfn*#6hcX=S%>}w^G?bm%@(ASLxd1!#Jl=VDOrqVBa31Qbeo>ARYs&k>YbDrNAB1BVQvrPSi5(s974B1|y^D*uQLKNFq-|Q=vsVvePAAMS#K0;&oll?JVVrAluPHd(d6H95Bh6qPU>4TJ%UOS!;phGs{{tezIz(WCAFUIhK)GRM**ENvygmw~#a!ppobmi=Z&E>h<tvb{c$R*}c_u$=)NUq1l-zm&ELtr%(`Z@@Eri#RL@}*869ln8;Z!&!6(BFcIpmmS0sxm>xWbitXsF}b8+PB=<%28^|2Yj4n#@n9{S*WQz7cDF-`Z1c-sr2y*b+MH8Y*wpU=tp*5AjhBO>cpm<$+O7Ck607jZSGT2y$6qpI(<I$0VlNY|0J~EoV*+TZEfdaVInp^~4D@u9pS9?lT8Yxj%i2$5yLkpgi$F=CKyQpzYm#5h_c-=PtIja6txN1@u6GZB&FICl10HMqHOIac}wZC0AWM7pUyT!2zVsnfi8Lvh3B$O@<xfGGZ<5*F0}%%OM<83sgD0hXj<Aq$(22z=~?+FMx$%UX@ffHQOkzgqN+$N|vg{8ipUB`K^ihd89s;g55&p9-6Jv+<mZc18DT!ndPqvz*qTEi-SE()PRsETnzDzR0yO_ktGM>jn702M=1Y#4fMv4cDo2q7d~2U{pBUZxY%|Pf);$C0BV%t4=2Y!I5=4<Nef)f8z0G*rfiR9CGQyul$c{eIdvJd$UHPXwsQWe!4RSh81lz*KISToxhr9bgK^jDOXR&v#LPsPF@aiD<tpo9(rOFd-mLA$m&x+JB!BtigW3G(yb5%V!z`v$PTwL^#7Y0J8#FKrK<uq*k#eG&<p}wor};7`emw-^wEXueCQzo-afP#U_$Y;1Y56{gdSQN!>3|_MAsZ5LeHZ+n1&r~rymIOrY1`yTVHaLoq%ZLsDt+*N?1dYL-Kory)68bVdqJf<upCsyLp+OZa=w>G<!{7KDJoPlk{pnUG4iD%FO>>(ejKonNsk!4Auciq8R`A6rGom&ur}g%_)<VACv2c%l@Y(UMFIh(r#qriS#h@pCVvQq)aovfic8CakU51^nNoZ(Niy3g60lfR7jj%W83N((;yN9I>boll2c)~e6c_%Py|ZEV+t3CakIVjsLnNTL{l;?AOVLM{t6%vo3qq-jCDi~!KqTJfylHG`jfR!2wGkS$n>o|`i5Zd}ecx(&b=;dZ^L$3LHQa?)cCESi#Xs5X06Qq$Y$DeWsmS)79Xc#|>55BV$IHuv1Oq+QO7IV0$OJ&%S&d~t37USC?Xz5i=mRC~s4~0LnE)!$dzsT09sMr(Wf2#&Jk5&yf?3^5y*s*aO6jd~81pHGA`%k;_5}4Qfqy>Gfav)>z@AJturx$p@<|XlmO`hRRFeW{m*pEdF$h`}?5I5M{)!bJBKJ60OMSFKEk|~6qV+`BH0D4jZ;yndR^M1<P~d>g=WcG>Tjw?|1@!che5=Xvp%z<SDs6=tTZX5_r`y;opV|?cHqZ9njzRAKfbYW5Uv*j!H-&YM03h~tu`u1PjOvi69f`Y>QCAB*fr1+vxVpT6^;<fmD~xTxVR@Gc;_y&V@A?Fe&xgCJVbh*}A<-mscR-0TuItasP%s+9Vqj@06P!L21{tmWA;Q2;s@F&=(L#eIrR?rSklL#uj<Z8>Fq(Lc4eV;1jsvT`S8fyg{cXNoqfO@I6wr+A1Bzhi(5@6YD#DWMSRergAxQS|9x8Z}xm!C;?iKa&4cNG;M_(E;`-2~6{(48CE`d)`>O9Q**@MUoM(D9T%--AVQ$$M$I0vXFMmtTSeF_4j)FS`6ywpuJXOGu^(q1V;L(S1ty+@P@7+~ciCbL13K^B}1nE68En{*B704fX|CN_PJi!|ui`^SImC@HVOrT<EXy&mNQYdWtZ68Kw1CBU86*Nf1AS<>KPR%|>1Sf$LDv&iDodT3a1AI&CG)WfM(3OVTw67qHn+_T)+kz79VAJvY^I!e;1wRX#*S2nu@x?UC-t=-GVNg`WWlgP#Lxi<hFWOeLp3IQ=Cb1rVryUr%{2^pX3ScuA!nE3%tx5^p9_jRut;is~lRfs_pHgKGIpt<fG9}7YN!D!-P6%S`|UCt*Crlt$d*@w=#)fWL=7E*_7tXVclmhRx9lP*YH4Ho?$tLW4XL3(nBAgY1)4~=dX(W62flHUePRYanU`mxPP8ssZ!0VdB3Ic=_Au~xwzH%Le`^&t8<3iXb2uP_Ez3>=aSf132bw;dbWLRl?hQucN=zW--ig}~UVS_dBmLv~ITl1`ax{T>PWfjDt3fK2Gmv&&HE2pn{$<ZYyWgPoJD#X@EFt|DojV(t!Dbgr@r0b<(A+Z(GLUYO*pX<z{PyaQ}Li2CU73Om6eCV>11z9)P;#Xj>CF8?b__R~di>{8~=ipdy?YSgmX5_RYB#WPqDIL%EF!6A4Bg{O}>iqpwL$b6o@C&S&DO-DHb4I16cINNft;}ignrjuRTC`|%3L}aTFLHRH_5^mom)Yz)(njILYLLNznWO5kc_CY6_m!OqNdBy=3Ns0(*B)zfIzxzORj3_d_4LJ3cuPf$`Y&;sPnTEFoOrb&iYGqgW#7p4|L4^DFEkL*#0r|VaCqCd(d`p{%8QoQ9yo_e|AmY-1me7)oD<h++ayDl|^{u8SKsfF8S;r22psOBtKrhZ)9R9205^T`3TK(jMvuZO8>BaI#Vfz;k$amcSNgIOBV^hy&%`R6FSd<z`t`t<P4;LBpgH+?*I6_Tsy`xx8+QtM^S6DzSp;1XA-;8!vOB6bZv!H%O*hDj;_mQFiX9f`;UUK2n<7$Q@w83%01&-EEw*d011CtSlX!@BKH^QagYCUE6?_QMfQbYTRv<5q>y{1+VBdWS6t@hR>&y~rk0}c^379E-RpGW{>mPM6rj(#-FgmdiIgjpmhx`&6aVVBq<p`q^P5P`NB3hfa$d|Se_!lp=4>J+)@(z?8@(!X!_Bog^J+}zIP8Q1mJ%0}`vHAzStnXG^|eFn;33lAi6|NaMdO9sV~^lg$N(pB~0@Sq%H0Ez&xO)885zDT`_x#*zWs$nFESMBC~=u=j4tI!xv;|WvipGYH$5Rn_80o)RGtBF}(x%0Mz3e3$D_a&<WRMKWPLiM9Wm#P#DQJ<%9*GjO(t~gs*QTsJPOM3aXB41}Z?BS0KfpYb&+=1d;9_?!V9uXC7)lY>#Bngz-Ln(Wt(Q7_mnb@-Hhwm;0N=o*j<sQ6TRPMR4UNA0_ZVTd_h&<dItP@Njd~uxRQGp4F0X9Zo0R0o83w$y?PY;lJ>8<k(a6mA#he~vR_*Ke*WakAs@gqSbMwMB};WKFk0m-(sMTAB9Gn|cdahID&j%ft7en-tx7A;z&Jg;gW0(=I8&Yf8+_5q8V>eurcCAmN)h1mcl$xK;B-w3&&tEVKLnTm7#QXxqk<-!(URO2&>s*Y0fUI^YJ@lVH6AqRA{0jj*1AVC0+I34`2Bi8*M>o@f>IKv&ualKq(AKb}!tblz0%>kL~0~?wv)*sIi5uw%6vrH+alv2`{E3KicWF`F{{f83Z0RsXV0?{+m#q>O>9KJTpjdE+af|<(dPJB<)+#oZ_ELUHubu;VfuYP37R0p?jpOrRcj29zsuHUV4S$f{pJi0S~sGQXBYFyJKoF-i!LP7<C3Bju!#@+N}##5=~k<9}q52c<>Z#;SHEDKyXE*q-ET3~gkv+neL<}}@=g%a<_=S+`hX`;$prKi5-<5GSBk$ScK&1VK_9OtNt{u(DT&8!DCH`{LO#wM=FGs*HjVD>Tr#IOaW&LU*NfLIVvC+bmc4SU{`n$LKcgPXtGa^+vM@-%5~m9t%Lrkcr4X6L0wS8mi==zR(WE+7g>9=*r&x|)+5%_*=}$1l}hvo$CgtmAtwK1U6Kd9+;OXEL^otu;!@mqHEXbaHP`<$p8-krW^>sZj-Y(l0I9I(u}}&EK%ZQkD!uaXCd%;`6_9#ozG|OTLw~qp&7o-{Y%qt*fmRHf`4Ey#L0PskYG#GX7Pnk%9voZ^LbtzC4dRoegWqii(@w_8DZCw4g#@J}k*B%z8seAv_z-=D%&EvrO+zWzWrnwwmqcag$w#vs5n}n2naq*|+rGG)=#=TjbyZWGSgiBt;)YoC^+-rqaDyW4gZ724(f;Il7D(C3_4d%j7I=t1&5S1t*+vFZbf&OU4hK0HA|r;6ub>YweibE?&2ljTNO6&m7P7R(-^W2o*#DgkS;%C-6k2YhLX=gqh|tt_7?)6)U#@^fkU-C%0PVMBQ?FqUR=qp@1lx^#syjA-SZa77)va2!=b=frH4UL<hw|O&l;JZly#*V%ic1cu>e|U46Cxw_uQG7wIk*l*rjxV@p{~OiW0o4k9qEq9m2b23#g0t7O#zqz@~UWdn0M#V=X33Q7ryM2QqDl;uK#1O^d9sltS0dre5B5)x&pur4H%i3pNaGEvUa!sMD-lqkoH_;AyDcFUKpMN6}ZWRV~*ro;%2NJL2GGQ3C}Or>-IVH_NxD8vQ`Nqlj2f|*SY-9%z}cz8Ha0Wl*iE(=_iBjbohQ2eu3g-SI`5~nI5r559092~ktvhzkZA`I7y#A+2JBHl?)(c*)`C8SMhF~+l7nlN6d?bv+I{LHC;$()YudRJ@9-g&8Zub7n0riv3{S4K<}yS}Qb&XuSi9#v+|-bOpP)Hm`ADx1yB6i+cxWPx0kTc<L^R}3@!tT!=mif%z}&M*^mNv!eoCb@N-mov6X3%TQLJ)F(!W~Au4%Eaw2eiUM@s!F|@)6sNVf77{?cWNVE+fFuS{>(W}PpKA6G+icEls}nhOF442_hY5EXgM3(Q|Ytanv4q#=rf6gCT>K=tD2mR^YfT4el~W0$MbIciPxI?vwmCkX3L$+x(^kVy=sox#6j7TjkV2k9iH^_ha7SHl=a6jv|Ok4i!(R}crr9JqP=L0G8q?}%G4pl=RyXQ(a{*e33Dt&9i~MBYqI!=q7|*FqADTENi<QS3ptrEghiAJ<)+E9d|8I+W=lz^0Tg{QL;wr``f!L2=wzT&Kwx@cE0`#uP*ewH1G`oPQ5NJr{bP-l0YEs3!e-pq-rXtd%x9lV^-2d~ovPL>&M=Dv1PO?*IA&~t5z$PSh{(vuT9k<K+M?lM<CiZ3VvS_@St0J?hP4zBi&7(!g^~<IXNf>Iv_fK_!eWEsu+ib6HKr}nGBIh+Dg>}tEao8@KUyBRWtk`z7O4>HQ0qgfjDtuR3U6ZAG<8@g7vix(JUT=uAs!s~K*xyHu|_N%i-jx}5{d9o6cQ1ViR43Lo6@q8Z(#*vE1s#`&N3^T_0>`0hz}7;`G~33E06Q!c_j<2YVS2%sWD7lhT14pa+GY9nLV@Zh5Jh(jac+qwohKFVL~WImTHWyjGGw~vLR~wu2EPPa~a|v|9XGBSNSicm&VHo<}M>rx`HesYMG!|++~3f3sGcHT$02Dl0g9yG6Jd)0SFVE*g#vinQtW$MA#9SeYQ*Mve}6fYl2;=hb!HF%iiq})(8>=DU@JA6p5L3$hQ4czisbc=l(alI%ACv_<(lvtl9sp4Us<^eKS88_yF-F=R*JpbTPnjveUYKRhjv3f8Bki{^o9oiAl&vcZ)Ke3=El1hYp{N-Zaj0`@ZXT@7|in(sLo=U|eKiWO6;YoNmv|rH%^~SNoOh&zqg;T*99V5%Yd76p+ExB%iMI?8ZFB_W6w0xxuj!+Rhv|4KkX{YQ~%2*}d`C+jEt*zJBO>>xLZ+8I4UYe}^~s`n$h*WA4+&uMz!gl=0EXfG!Hq@Y!Ui)BNzbwf4HUyZJa<s>jENkdP;8WG-Mt7%nh296lTg;{pWAAizZj)Y150D0Pw?&gM70+RAI1&b^BHy!iK)!v5idhqsJ&BmoK?3>^WME&|vDf&c*{>*IuSa@dNf-<ynys@O}tAKO3G9q}`_^|L?ociz^Pnd$%RiPxF8A38c3FhOjg-f$xSXh0gG_C%*qMgbhqCqvuIef877_wM`S=C9b<t$Ez;TkFi@|F)S<bJ#h%>8fUTpR-nFKJ8W6O!OO!WSy<S!})MFWZ;0ITWUA%%>HKFbzf|4KU>=)KWjJQ_oJkl$LqhTjgxg>H63(*_r;pN-w^_0KcoR2jHp4c5gpqM0SNejG8&naS*$dbER9zLKms#i02~^SNJ9deM9-o;?>^|)>Y~z{H1w0A?5hB(WNC6;3OIA{?E#xnO>IXj(rxAG&`+v5anVX%kVUGJlqsTE`2OH*0v*d+0T*snmnYfdUg;4*SFG&auXWhOU~!((E1y~6lg7yi(0(BTwyg}eNs`d;?n)fv?;{8ha@oTPJOKyYA9USnp_@3K9Mq+u)9l4^k#bvM;8bR0VKqhy%=QC-+7*ruFnbOcxw-&unPS7`s?n50Q=3+-tbqlz&^q68bFwOVuPgzE>~c^p7xV&GzUHzm7p(|gsvfqrA6Y~4qYCu`gl_8}u0JTc44fArJwS!H#@qs8{l1KBW{^@u#4jMSAyNmq7EnMyFVflyBNg_d5_RICdhuAZ#;ITIB~$K8>jJdrszXx3qS}-WC^}T9h?S&AjHUw<3nIH-X>w(ZSH*8RwTL`@yh=|Ir^%UD4O2kV*NJZa+b6=BVZBPg?VYe)8jp6!fF$^6R1cd;=B$cEjI9?@&fc!y|8ppLJ@Jhoe}re3{0*gk8TEjSd=jE3+`EK|c^6XoE5LqfBg)}Df_(_+R;Wi0=X!9$`4&qmyBoY;RbLIsYhR1?;ehmlSS)2ff(P>r>k|06@M=c*N-6G&f)ubw6$2Ut^<S~f^d5kP@GwQ#bLz*G-~`G}!4P>Zz(NEUBMt?aoQBdu3cFaf*2ms^l?m^NB&@K3M|7GXkc%DyN?0^I_RM%*;vlGXh#cS85O4INoaO$&56Q<bI#KO-m6KUj4fk<-;~H=hsBEIGT-;5gF+v=Vc`I#%-8?*d0P8g>NRF003v52I2JfDqGnJgoG6Rb*+u!@0+#l_p^pIK4j&{c=834gpW5VzJ;%R<w_4QIZm7teGJc$1FFq`a{WEZxl1e7wLjyOkH6tloE4&Cn-_Dr)8A;bNoCisfCXsfsjDMsVrZC4i|<-<=`Hmx~ixRnHlN-E?zB)E00G0z#oJE%GLLgYIzQ*u#H#J9YK2v}R!(g19ZNs&>1RuG?xYrBl@yV@B%YlHhY#i9>$V^DtnWQ|oDPNSTfCX(t^&`AM)bRAvfzeyQn)Jrrx>^AZPjS^%)S;$G9AhGP0*FDX#mffWJ=@RuqUG5#=2N=kj=*K&;JHp5<h4|%Mz4q)yWEi|WD=_heVN(D#C9J#IB~O8Pip)0dZXZKL!hUvlye;6@Ghi)6H1rECE1E8@4A?-Ph2^Ahcgn{MT<&P<F4$v({MjOkplH$Ms__0bF(Jb@N_j7u5s;rW2l7^y^SO+Q$3Wtk6k?EOJd^Y8+!lq>#J?VRgo(r>L}U+5#Q8zsO;vV%3~x*&@M-4rRH{YbH)o*O6U`QQ4&nEXz8T(Ld+lzaGDvXltst#pd43+R$a-&bnAImRkeomsQu>`7<>~ycctHq$k%t?`ZR85T=UT`XTLf&pQ}TXiGc{7sfZj6rgBd8LikQS*L#8H;ffZ<;YP}K*yMy4JITo0~yQmpvU4cj;!U-dfMJ>nw26OJ`Xlom`By2;_&8Lfno0<GAPSO6GW*eOxhu6^zZuA5+ZNj-Tf9d91UGcEDqY7>^H$FRkDWTFIes(U0J93W|6Yx@<XLy9{a)qA#{|GFz;VZSiSI$t`lMSa>D*&{5iTm3W68rppf@cvMgD!4MAWYP-EjDeEY19^RQA*fPnntkA(QK`@bMInZ$cR!k7i5S-zk)AgJI>xmu@|3OI7MozFz8Tn(4gC+vOs9C=OTTToWaKtb)OlqZXTYv?@gKkpNnd<-s#Tj?2IbQ-3{oHbWpClam)2CqQ^HR%+RFCFEQDJuGjWj%RHFj-(n;ZkQIEA8*J~?w$y5F+ndLj4OGX_li#5aN)ys%N5%6o0O*;&@=|VXO~^zO3<AP7h4qG`x79Kovic=KOBHOIIc=7&=;GCl;A@*m9@Ap)hr#pxfp|c#A;h4VS#?}+a*eitd>)O*2H!f)0h^m!A{Pb`(hag6hMVr_@Uz5JlAs$Q#<5QwAQn3zHIC%#Fbpae783C!u*2G2H9^+AUs5<NCznNEu5Q=cWEVmdR{KC^=JX1#xYe<RJ}?usG(bTNKhde24*Zfa{QCkTB|aPS*5Im+E^<<xHnrUoW%>^QuUKE4cM&oToVCG~w5+az2m3{?5|OyGgvFipUkPOBEOG#cHYw7IB5qs&jg8|p(pRUEJH$@W1k&Tx6{jSSjh@KMY<-{=aB=Wh`gvEE(Jl>x<CsLuk$~xA@lSlmJ_vOgU3aC$1TWX~#$k+#9JwpkWFj5dmRuHNv?(ib_;iQN>BZ;QaYsFrzbe59+6Yko<szZmltUS*MC=ne<dd#Dx)epAl1wqjcIbDk%G+?pbjUfwpMDZKw?{NMwyRLIGwD}wqR7g)4mJFGt~9{mF-a{-R2FC{&2lo3n!Kjr`42gaD=e7$EZHy0!crT}QIrI9K^KP2h2%r&NFQ%jQ@-t$A)2B6H8F&yNSIn{A=QFpz(dgoLt0^0fQ_Q5)3-t;!|8`~JQWL&hk_Q7XuQNV@kCTo&F#Jb9TXp8?|cefW)I)Sj~AX&aHpFiOq{}{&^m;sQ@7TwV_6i6i|90IGWY`_BaSkF3Yjb+gC7f4bpEUL^v$(M!4|pkC0tOF18lA@cE$Uv;P$8`uuG7JH;lGFgek$s;Ba85hsb==bs*LVsjHeham0vL=Dqk@zu?$fwM}l7G`f}hZmiH$4mr#99!r)kKG26q2Jlz!Z8i2m`K%U=Se*tQti2krfJJu!Auar|EFbv?j5+|=U<)kytjsmhYS^-!Ce{}*J4}hO#!VB0@w-lFP~H?-E)REG`&<;!Yz`~ziOyA&6=_Uo%!XM}y!YDwbKqY2W84IDNM<a}MqXWC*3l6x!?FB>mkvOvRMR#crgqCoge7|+-Fq1=p;WD@J|mO6y{oIyV+ARH2&15StiI%|RTGCh1r4*3M3O}nDPZHmKbd%c-BaZaxYU4Px>XLgRMm-mbYJp?vD*}w<X+cYU71)3M`-q#&>nPo?bOi+eK&R1t<FRlT89UQ>o)>ISqz=IWfuVOQ-+%AnG9>}CE*mx;@hBKxz=#Ww2VkIS@qV`5vmA}R)Q*Naekzx$8R7rJGZ~0QSA69ZZBnBhV%6y^CG?#R8j9LB({nkFj|K-9+km|Zj?plzD~HAfNcw@iSCyhY0gGws5WVPIx_a2X2z8+(JW~IvkqXgFTypm6;uP+Gz=2A6NAV&%~LpFD!3tP(q|1UU7UznWaMaUbr@it_VUh6bw6$S&$(~U%WW+;@kPFJpnOa_lP_IR2nPwD`K6_Otm{4O!aKUZK{_aigW?*|i$7BGFKQK|YD+|%``tUCP%!uaMJyew1&rM8(G#wrP)$#T{u$)dAe54@8-B{Q5S8W5;*2=x913%}vOTi+TWUXA;9I?I<ygbyg@_aMlxMux*h|ftNmbH_1HyAIA=l7^4+?--PId~j;Y9&i<gSIhvdaR3p7O>+V;5<FxF;u7Wdo9#MoUZW@;uq0?E(mP4Xxb9dkxS1ngg)5cY11H)H_Vj=q&b8&j;9e<~WthR2>SYG_5^-y;GI&?}csYlK;qDqiYBLsp*n;+zvM3M7<ijI~c}ymHCO*NnawY260`NzIhL(?fkNv3`{=Io4xYWc0#km7^W3}MSO8CEs$v7s=lVUYjmp^eZ;=%qOHY1$vzn=W-oSr7VaX01|8^Zfg6-NKrZsd$gtnBbG&0;WFD(6hko0=)Yl!cGg_URf(otN+|_OgNzpSode8`@1Egqy5^s8(wO(2mQ)Ij4utp!)(^}NhI?@?{?BjVZfBCue$UwO))+^?Q0<o@e%JyX&Un}~r<xt{I@@li#Aj)5bDI_oD5LX0~v+`eG>Df}?_KsIsfpnySGkBHzfQ5Dg0nG=t!nS9xk$C3Err48VT8kCa=T>ROs!%nyunJBd?L7m&z=hFaj1X8i4^iL2WkW~f4f-qNkyVW;w9Z>_*4d1d=u0fRNn8Vu0<7{B0l!%C#6YhghDqYK4J4%2F`sv3s)Q`F$|WSD!o1W^VI-f_>f_ly0m3{z7aVHB3ELDbrp}Tg$6|4=nb>!sA{uH6`5L@isS3=%YP$_U<WQ!?ApsD9jNWAblfw6T2;#--rc>}~OjMWEABV0Yz#lxZvC||lG)J+5Hc?}|ckp6*P<A1x;|lJ6(90R6fv>R-;mbvpXBnK;Ur6a-V9KrqKjlvmxw?RHI9O7nz$Hc|zIv)&JSE3g^0UBQn#gzgrrK?=aQ`rv78T{?eBw%k-HC8T%|fuf`?U&Jfv_NHKl=VHB~$Ypnm2Y+lv-^90z(baW4_2R_8?p51y{Us@dqBdw$T1>ix_LnN31-1&(d4kQk02d;R}x=g0?Bnb{B~Kb|ldBD<)J<Kl3C7^}`1tW=~?2Ewh>0P`M3;YEYC)8jfNUNoHF>Gc{zKLl4lAQjU=fAzuui%B4bJhY??A4K+x?cY!*YDQiH+u+`o|!U>E~te!W7dJ}~TPcN>V_1h*@GC{~IvxcLaxIm+a3|hXXHuU--|E$A^;AnMbZh0a-w^U6-di`Knet41EegWDet65qkeW&KmrfnRwLqxVs-R0V83{k)J^p?PJamTJB0svGP`!cR7?H3eEPYlF_`=#24!yyC$kSw+GeC``iDUdD+FSik{nx-7#us7=9bhu-p{fdZLYuX$2M8s9i&V?7WWowq=ZPJ>%m{%K4hcF37v7B6L4fDDf4)VZ&_AyFrF$!iivxj%1&_G=ir*H~*63#OKFK_x~VeGuZfc7}YFy0Yt(?^X5Ef!;3C&SUq^L6nZa|O<DannyK5)d$%xTcyDbp2RtP_^V)$ErW0jl)11S47c<%q^gmDxDZZhrK2+z#^57fWD@N5C5rT^aD2KOX*U9Ch_r=)&8T@&ZcV5V)V`=(3bxbH2viPL<k(tRcKRD`XW;1;~q5(4IP9?d#7NVjXCa~u~kUbqItXFXdRgwPx4-b=nG=`sARqSIUujZ66O&n{Sb6Rqv&a{E$BpLuS$GWIV!udiwNzMu^sw>t<FRYEM8@$*K*M7T&4dv2;;eM&^>s0Bc5!f8@j4Fo|dh%p<%&auJl$l(A2jmXp*libV4{r?`qO;s{<or=;ye=9B*RUvBBwBihzN$2y$|5{z;vRPqykqkt`l9kHa*fbY&7h=Q{+BqgDYG<SskV=s49xfs<b!>;w*D#M%T7TLoK4;H2P}H3El49yq>76dddm92SvbRDx4vCpfrdzYPoZCmxWj%-SQvAy?PsOx_6_^a`Y9S&4dA4EY0`N_ix3wi2GUv0-C$&6DU!Y?t!5@Cn=$=k`Ue_`T2^e_}92ogRrig8qfQj}&r)!AYTm5~O)4Uf8C?G+K~rMpHf@G|a-Jx;Cv`Lk%Owxh$$yk5wyKMF@a3nKl~nk?u+BA-NaWy)*Z&4#eEUd#sy;ODi<Alwt5jqZN6mp~?_@SPe<L4)NSJ5#W^C-f?VCpL;P+%RQSs*Z6L2W~(K3@e|pkYIhfF4mu0*@j*XI2O7TG8xht-`Brv>5<l?g&CusM*oVrKt<8t)YS%Ce*mtHAJJ{}OEDDH!E4Q}OUW^)uVg$D{Q<hdW#{ExOENbiECyiks#(;CCs$!#%;h*44(e15iwm6iQ_NX<j4Fq1RMK=bZYuyRPA4nVgOfX7QD~|$lc;%&sO5L~f2^$JV<Dal>C}&@>-IFDkI!>}BGqeGY2N3GRAEs4H<Itq2KxCWJ3*)lkylD9jgNsEYRfFj6kGk|h9|8Kr@~@&UdyLUolE^CYDg`rO&taOff*&7-jox*Q!nc@@mUQ%wbPXBlxp?Lm>v($@xYb1!InYuo9cdx|o{yS&ZzN#a@j&oR$^Uwh8i%t2yl(q?7PozcKp!1Q5+ER{*umRTYG_W-78?xe1uH@iSR$gQvO+-}S7C=@^rMDL((X%vC!B6xTUn>$F{r*fpHQySx_JDw#MI<x)6~T&Ua(}c$wKd&!aZ5spgN0c2yywhw5os-pcQlR-2`xZXY%;*L-y)02R=h*LL!=@f_2B1K|B^#9RdW|Wa9DQGLr{Q%orO@I8tD2evn{+a2s}j<(6<*CXvuT@BEU%3R&7^5Pql6m*HBhCPp9VUV`8Lpch;A2)~yau5}sXLc!9`HN92mGKc{8z4SE)r!Nj_zg@NFh;%GT!s!LJ8jJrA6j=usZvwM6IOvV?Ax7yQDuciAhK4l7`G?Bp*f$vk$%h^83h;xUyx`R0F0$}zJbg<TV_!wb;=ozMkX|fQG+qC?)74?CJac;#O$YR}DGH{_V{3i3i@QbgqIHW(=g25zTOQaCA2{iviiNkZa&qj<G0P$@g(hR=ZA4Be0C@&UO~W|=!dPqZ+@Wp+s-UlpgazY4HGUAZv9n2)RJzVhA8wl&2NTP2l4P-FYVVb7`(a?JjRJ@)Q>T1b_sd@xfK0=Sr=j!xLCY;FQlSATyf00NUJQ=sE-!$U`+gAklX7X#V$VpR1~=o4P2DMrdQ$#D6u)=R^Q#wupR{{_crV&aMS;kdBV#Yd2P9D&<xpw1_8_Ml-wY|NUa$8mYw>OEHqmbMPAxb8A*-K%3nS;72;Yv=n-MZUL0oM(=<I3n@-WW*Rv{0azstH79}vfJpT&z2|7nGX-Mx`We+sU!W%2re+8Of6`(WqkC7N)!PNy>L9<+I$%~16z-PNE3xB60F25ja;npICM`=}fl*u;&f&-42cSEFW!*z5lze-7Xy4^&e!0_IIeVXqw_V5gWu5W@vPl<lkiZAl>*)_?^)QSz-|8_vdQ=7pcgnU_GL*&R4sMm(rM-bNeXsI{IkJr{xQg+sam-}DttG67Ejr4lN0_OSP^Y_C+mVXUg|qI-}sKOoA;#ai-^NzPgNUo%2J!P&HjFgG`W>;X-uYf8QVa3=<8TObV!PzgqAr=Xzj8iUv{^0PV^tNEm=B-KMQ&lkwwdVFq&{^M5pT^@t-QVZ=9IVn`sV_(+!*`>ORRoF`_w4hYW*1K(%xm9C-c;+}p&`vbb0Pz4Na>+5=tI!Ay&^`qhbaw+r7=ERi4ajX>A&c!bn|VD>Jhh>#BT45mG?-6nQerT)M+kknC#P`jDvRZYrnoZ<j^^DbVlOflf)U})S6TbP#UhmTtr)G$H591e8&s(?tYoTp9Iv!&N&MZ(kVP>E+N5`+YX?YpGH!eh<J1;^Asnz)q?l6Jf#*%)29nQ|z6NVfSQ|-Kr!)_uGyMSOeJ2DB(n^0`L0HmEuNj>Ty!oy<od_8TD@>qC*S9!|5*|8?+?OlpO)Zg#b$AzbXLy+r8K;!Co3q2X#bE!_bQY0+WSFdTe5<LR2*@<7T=z2iM)cRI|0SV49SsUlX!uGZi84!WNJ|(YOCi+zcR+;jQ3R0s@IkW#>$iD4OvuuYfvOKP5y`Q3JihVjx1AWG%FVxx$bqWlR*?2c^eQTrNaT_+)Ly(C-(ys+t{YZBs`I|?krKnOuUl-S7Roe$B1MF77#Ro}%*b;x>hg(r*Dxy-Bq=!tm3#XIOc}L=afEqdO%;w>z@I^-Fy5E6Dcd{-Wi)v^Se;jvqOH%P=dVOXv^rOQR-o;h51z+T)>~W%#0`q`rx>zVWaClG2ru@@diJ;u;x8j~kN|>vRNz&fOW<2`KS?@O$ds=vn-+_CIT_L$(b8T^ur@-l6K^E7feEdQ;oDN$xSIPzb{ZHqz%C%Mo9bc}Rcy(twkBnp^|Ah3sHygW*LsntEs<Q=7h@a6C4R|&*%pH$iGL{fb@VYvKNnjlQZZsSwVKpu=5;$R6y6`C<DaXzqYWD1Qn)5YWf({5a0<~2OoEthb)f*IEA$+c=(?p$Xh~=MDPFQ=P2kQlW9>(4ByavZ(!_Q&415d}AL2I}p3|?&rNLQr&HQ#ozR;&{RdpzrO5ku-X&@2hh}UQ&jZ9OkOmyqgea?xma5N*lB!Vj)A0bG4V;+T7VA-yO2pF1=hmGR&;Cp<VcOB6?Ac02}h9}6bEFV&I{qu%?8~*Q2dke@>$RDlnP$?LX`euAT^i=4-!{nf}MQdXf8z863bO(^}7D=SsmG#R|EScUA$P;DEyuWhlU|{!|F9CTB&8H@QYgG36KJ;p9B<cu(xb-zQQ_qdHjF?0y3-ahw5X5p6q%3h|y6(U!3BSq(EDdEn=}=__`6b}jl}Hvi6*)7hKCqg0w8HiWe}BcWT#$uMl8a__S!5=8z=BJ)my8r35X4qZ5y8)l41r2{?*e2l+3czV-0)%yVg{4TU|`%07-l$l-CKSZI&jJZ##&YftswgdaK>8IoW6p=d3;UeUAr==Y?-}l1fiYS3v_KHkJMXt%4$VN)$np|7pO)<OvTaKy|5MiuBX)R%we<LTfYj8Msk&Cp<_xOB33k-AXJnY!ph2qaU%>}9tV>DZe)t^ApuM60lipX)1Jivr1e$C4laWIk3S~mI+$vJ6b2^TdJ*fv{EPIG#Uot3rGF>XP~D#p(-VVl_#X))%;&-0P)Lne7kXz&n<}HGRWAzNpGUlqIXNQhe^Ip5qI0eRJK0HNkJ=EzKt41lECx7#;2NZ?sKhEh95T?kV+~puJ|Nvo`K?GA7ZOl$;Eixr7huQS$-1B?M;>|w6fmjy2JEyy1OG}_es6!l#Bj6pbrGP#Q#ITUI{YEDv3m18ic=ueiEma5&Cmk{%n&7hyjwk%){P9SzQNzPTE{f)<^^cxo!f<n&_uhu-afX#8!NKd#+dJUES0_M*Ym~x-*qxWCr(udJLNK6xpy6J8HK8sZ+!PWZ(yjQg=@+k`@iN4EtpLYj*L=1n32usZJu{B6I2vxjm@CXG)m;bYp^R4=;6x<tKnHI(jPZ;NyDtGi!kB2A+CcM{1+G-q4oq2IBEw4wg$t!_9@smMPZ7+nNv&O!Q*X~ymJMh#%?FH@KfpzYjA;Ppcs+K8S;2DS-HH5HGbhWE)P&c-iIGdva&-o(GHcOM3ACK`~DQ4;kC4zNFSGLknKKZ&F(YnN1Nb`NM|&w1S;6C6qMXqkDW&j%r`4B<`!fUM<Z}h?g(S*R@o2gVjG<mAZAue3UU?8x<R86++SGXZ)0bET<l;0F+0)uDK|>M2W!&#FuHmskNVm)ItByLX;`lDF_jYdglNOupAZ>JG%BVGyUoVFW~wJ6=?cGMZ^9aM5DS{tCQ~*v8}|lKgEA}2aChC#b_y+ib?EHtSEOy35`sXw6kqAWfUr;WNyHXY{AmQiW+bc<RWpoN?mlhWFw4F9r{7*k-~zz}bH?f;1#nB-vuw|YpAd9`xsike%lnITdhq%mX3#id)7J^*6^I9~kr-_=Rx&_OXfZpe7*_`#7VC9hOn}j>q9xEQjv4hU%=Jcuz5=uy6>qV=;zI*2`%WquXE<$X@LekTy~dhTK&d#CS^kpnRkHvb$QW2%XhXOBOUCLrW9Tz_wEmIrsNRY@)-iFVW(4O~w==EpQY~cs>MpA3A`MRaN}2abiWqCGU(PtVG{=WYLpo|rRikGmxfdD!U1fz);wkP~JCu8_^Uu7j2O#HzGr(`!s=oQ0aSttQX~0Jrk$D7-_8CG{Xd~;Hf_@BFhm~lFXmr$Py~&1^3D#aiQ$bda(P<c1R;h$hR;Z@7$A$m9%M^%s-4dzV!w{Pvu1M{=;kbc{dUN1G3Im%f7+o1CZczGwjX;`{Qo2ocwZ&mDjMq^=iOdgzvchghUOoBF4ugCj><OOVI=QztT6sJDEhL;AKn+MfSqEvf*{?%O#j$?cnBI3!TY8_3Xc75J2G5CD>H<sMUNx>IKQc-{@H6be#C=u<qMDM<Hlu#f4&EOUsaU4VEu*1cRfYuQYT+uREwMv4VDV;SQ^0I|F;(Z1LE!Y4zNt}!?8#HhF0xy8R?xqi0FO44`ndu2Z0nQl4o(0BV>~DWqfl9m382!hv4vP=mD#U$rGMD_y`ZselSAuxXhEd@&8ajIGd=VLA)O3n%gZ|sumI0{_}`&zk2kg}Q<plq>!^nSHdK{1<QxC`EI;qEk3c?2fN*h2lP@|b^Pg4MWPxbc3|&@y1_Q({H;*o66V^7hyDX<baAHpPOO^UjhMfIP!3GZ^8ua?MOG@~hbf+PF5gVNJ0AnC|H9`xZ+C~u09Zq;v#|S!M$2N_J_vv={lA3x~G~IVq8eYEO9=l=Q?^S$fq|k?n|D_#X)n?&U716gID|SyjRG&K#r~QDC(puNQ<C~6%eP<X5U~}ep+r^ySnDnsL@~NL#i7x7Teq`!(Z!3>Jx9ob1kDL6LSOfc|4U#EZS5v8=Q3W6LkW0w~Mj8=a8c$sk&E4Id%4*m3+9*zylwuK^61w7CL;Ft|Y(qJ?)G#s#w_umWvHyw#fe((9&5qC}CM*UW@hb*VV(In+5MGt5GZehL>UJ#Y$7<FT7c!1bCgL}bhAErNRu@Y7b9#Fl<0x$(89qKbyoU-tAnNQc&FuVj1&yt?z`9(XGV5)G5fF*#)bTuFy~=Ov&!L>R8>PYfzA-e`+wXxvdd%QFuE+?>I%zjOkB_R-XB-#TO@ITMdA;1$rp==N#L^b3p2z4HVOp$u$z_pYCe&~c*wv$c5XZz}M6WzvzSXhb<v3V9R}e6UC)vllgpe-jU6l@yI|U^O>MTv0C(elafmXZz|DP(CBQ{fxKDAL(3x36^^4=L-)lTxUh%9hcd>k%^dxfL$GRfWLbYnhtfc(W_9`<{jp8S0_eS&M{+!k^b7HT_RIAWea=xiR&H<zt9R9%2)^IiLE**-H%#REPHljH|7RQ8IKIoxyX4OU!J9}}g3Y(^156}+@%Ap}ppZ$HZEKdee>&$rli(>N>YY<5y))>v@Au-}qAIXWhQOk;TFSx~B#arayJ4cb=8ia~^391eP7f!rO_2WE@(o7)JneL_=6HigZr+T8UK7}<1Y@T#Ivm27su#E2sMGs<X%&&qm5eNLH`r$QnD%EUNN5Bv|a_)UvS3xeZP^_%Vy2jRku4kw3=$wXeocn6>4FnO|Rs7I9QAo7In@vjr<*vkFM3?@=%??PbKnLw|N+M$O<=qk&p=U&UUau6L<wmHy-aa?e5pBb4Pf+b?{1_`v`nCbc;1}2<~$$|##2Yk)I)s$<!YUO_H$?v(<3hko+A}y*J)(Tz81bDQR16`idh}ct1Wd~|_3JJJ0l5ZqH6pcmI>^_p3WTSqzS<`jHdB1n~Gh6jF$j#X7LN?A8)JKk7Grbef3%kMS-V8Vry{GuIUQwaNS5tgL_@@yYk8CMgW0-nD7)3GaX+C4hn6v<TbrD^TtB|f@#6~Vzx?vGtf6Ip=mz64F_Ljad<TyjsrhG+(;ItLSEozuusi{skEn_HDBnRwa9z=FCvo<P90sdDi$=jS3K9WaaLHOV1MnGMH<!1seh(DDRovyNsMw*ebcKK>BC1eN^C1WA_1T>u5A8;1mu2e6a@9?L7Tt|&KysXDve2nJFnUF<F^Tk<P64*hxHO46=4d4|6E|OB-jHDH^?i>3cU=xs0<f02T%I2Q(q3-0G26-(vKOWpR8FC;P>V?Az7{cQv^Ed|zS9ie1$MI*jI3Z^W3<gmc8qGo7nsxuY_K@hfee0nO84<pO6<O@(-rr3s%i&l-b0=rXHw?YIy%Y9<oJ&lI*+78<OIuk|+CtWMBAs&oMgimd?kAdm#w=ZXChX~o>u+b%=-<eJPKISAa7iM;WF3U~)yEcmJi_^8?1gS2?N#Xw^|QO@eZ&fEZj}<`F0{>el8J3$0)x}?`c>61-_CQor|l3w9>NW38-z!tUJ({Uaem)TWYdPzs+bqMuMgxcI*tmlVFs(2t#GQLnI$(>6nCrX@P$mYJxRu#>*J&y(TDK9zTPo;K#R?&9Mn}6A-qmSf}^YxT$^K~3~5VmMD_9b#wE1wIYFX0oP|#pP(jM>D}5+A;YvjI7}Y2E4W{rZ2h?DO2l9892$C1(U*)V#cltJX6EI1UQB9yZaqkvsHzT`0vQfh>O#Se1Om{E`6;mvBRpOf&ZpQI^C6d$zLl{7byp{_4R;T<4G*mrb49xW(WQJI(EX`>k9TY7Z-+(Gy%MEi<lO0*cPo;Gbr<u+6d$CT6@4~MJIA+!kw9_gqw}rCfpDh2w8Q;KX9BZyQU29Lob;x;46S8wE^OhUQl3lo`C-q`7B*?ST>(zt9tpxu3^tD?v<n)(aXyt}i2p4%DGEBT0KMWJSv=OnN7IH72d(zq_2KV~@JVACWg1x3qIaKE8;sxbdD)zTCsovb67D|Ci&CpK*KSy?()fSA5oCyUTvYGTEZmaosP^b@sLgz7HlU_lb))q()*ocpvi?FoffTO*R&=N`RAfvYO#GgiY^(h{81t^m7N)w{z-A-i4#&#kh1{GG8q37~f`(?<ja<#&b)QRS}VgySPSXkkJU)e;o_gF$%51x8<*?C38W2e|@DRI}I6d8Xm?KdN9<Dx(2m7$o#kz>k;SCu<mm%vAv``7>tpzooz7~fXwB!p#14czkdiMPf1$Eg){b=0S4fuD3!lo-i~E{%uVE?J8P;=+X{*rxYD%m}h7O3w$1SC|1>va-mfCRA`-fhXrH%vlEP6SI41?>+XKbrcCL4MZzrD}vvZ0*fUeIV?8uV`o82TZ}trZ>$GagCw-e`AA7BRzr-Lc_djGHpJTNZkp@MR2Q4*XQ`x)3~<enuQW4{2-9^$EFkJ{e81rm>k6D18<kER7utT2XH$b+FaLWNoLi|QRB#J+rxU7araE*AR~N6jzwdAJf%xNK%tDs=Ncfcta@BUqKUX0{)kTMEdSqYBLCndWRNhBsDjszH4Wv3nqXGb+CDcyp$Uf`{I~LjJu9%#%liL#u!G8>y)Cwk}ep<JCnurQRvC{RRTe*{*TT8Oj<iq$k?}@g1NLHY&y^p2nBEXAUr&lN5(Og&8C5Fmwgh9mc%?4<OOP`=lb*{2moAtM+kDTHMFjcCeA%IuT>k8tx1c`}7odAH#h&K*fdaXjx!SIF(4E57h3OpowYO1K^g;IFTyW#=z8(P?&g>jyiP2VJb`KgDUZ5rS72p<+Do%8S!b0NJ(<54@GffR{AixOMelNVhYXP2;W$8+?bk@a9NTPbGVl;I9E;%v4oK@<q<Meu$&nBd}5SV0@(=D%`AzWCiM?FPgnU(u5{emOUgm~wY8v~W){OWw*{3m9C$qR-i@b7PPHqh7uaOP&|AZA_>_Cb{OEK5UliA{2tQu;X4Iu^6qzdY)_OP?WF@YVPHx52AE9kjqtxHT9oW|2Xc2Cy{Le>&oT!Ru5Qrp8%c;0si#hLkTU_bWX|269K0Yx0hc7-f)7noRMH16u%<SBe4h_t0e5B5L?=92IRpA2`w{g^Yu!hUU+;Q36>WeN|(;|-QWHPui2$UTxxx|nhdIygoxp^+1kn)OnWp5ey-E_`0HwscetR%2At0YIgoJ2Z%OoZ-0MV_;47r-=%F!aUyIFU2*2)kW*edG!>wck-5Zcl=|b9R#sA>?#wongpB$OaAa&5RcO2OY!*spx{=)>>A9k#<bptDuoS>pdyCr$pcZwEy-NOH}cy%7i?FWnc-78;6pDK1qub30zxHSN5Wx#}Bt7z??J3d5+6k=DIN3n%V(XrV_^?fAT787<V5@d>_l2P<4^Koqrn7Lqwd1q;|y{?5`X2lsH1YA@vg#u4jKPr>_AI-xJ`$~ZF>e}k_ew^~%k3Gj^El9WN1Un~ehgJ4`?|{p<BG&4GF&=gU_Z?0Zlg1&(<%USkwtznSRAn3>a!H~+2-!ZY{w4QSW?j3u>YO(3@n#4++|cIGA=;apXIik3l~Xh>k-QgzVfM9vNq0Gs%w1?Mw)lr4UHZ$GIk_z;-WLUiHTO06dzR6!yvBQ!^r07}-&;;<8(1Q5ZGQw>8q}#cDbgxgeswa@(HVd<&^?GrMJ4AvBy_R^w7OW~LPk?_eO9W+^FvfLT!oYJS`a3nY~&;oKsD!~XsS;l8eKiw2mFU{X!`@Xzx-IlU3ofI(~+nXMH9Bb8f^>pgg6Q15*84G#$4f;t=6lSK+t^)y(O-i3%<U1lCp}646<@~__O&Bli7)#<$+x+XH^Kfx>1Tr(eEpjCFsd=OuT0ceoGCfe6|K)@fvPLh$yp4EDQa`ne-EyE*1==e&Z?c-g!)-xMfVZ<s$xsCpp5_ifqqhw60B#32Igq&n&*p=K5g(=+=_RlzQxJvg&bH@M!Z1or(fFhP82p_2U`rA$S`?F*hvLu1n^-7)w4YK~qcsRS=<C000k-CxCgf4Io`W7XyfL0Li=;seu2_qy7fw?0KJ_Adcw?@-LAf_{Y+cr#-73X*Y7X9bMcGP}WVI1_bZ>eW2*S=G~Ld)JLp2e?k>mX4IJQ&cko$vK41iha~yYjOuV25L|TUhz5UfD1ccBBQsP5)F^^d<nT|WBb8S3K9%JOj9CtzZ*+M>lm>YfYW0MEL7ZEdg<aImEPSq8B-<58GmbA0h($x32Lh)7!H_)5W-+{s{^BBj%geIjvWntB*}*a>6J>|Skzm`f>Gt?&s@^8OYxM7c7Sde%a(m`XomcuCZ<yw5@$>_)eZ((OFNz(92m&eu`}LTMgeALn%qzvk0?Z+7oI3!qbodW#xv!UK{pqU%wkIfuR84jOw4R#2xboK(5VniyAPNWz>G{OfM`XwXvw{3|r+%5<l*Mw8eRZNqEP6aWXNndIS7@JZW+S74Z;5GbxVfTjz#lkPx&_O?B%{uSBv7rYr`C@GdclG1WQe#QU<WLi)hF?4s^<?700;oRVo(aVvg;+4SvlIxuXg)f2>V=+tWwegApzX5WtE>nb3(3sVp0hO>wsWe*|i_TXBE1#%L?uh{Jn%w^wf={E_y(yv4L~-IWj{n*?_)EH8^^m>f)5E{mYI?o~?risg%|W|ECVHhTgs;$R{?K@B>%p)RxOKJ5DE1VFSYy8=GN^%KlNIcWE<z^?}+c$}cz@H9_!H3)8|(vd|3F$>iw0PHZ2KW$;H64@4GIq$gNjT;9Nx@82->kcIXjCFg<|=+3sBX6)uLclLxQh}^zDtk&JQHr~22H$?{zbxVZ5vF7s4Sft=9$S!KG6IXnqe)d+7_GZ_Mc4ss&ZZ5SAGr<_tP1(4zQ+5t>K~cSGj|~*f9t%2mJ%R<MyfsOX_}*1HRR5oG=aaC`LED*m^GJ&4W52OZ{volL`Hgq(_TFPo@Hh?u=>R-D4uAT5440+<V30bf?^0+8Wyuj<YHDhG4vM{%6ov#WGtLGkIred;&X7W>B^g&*YXjWmcNiG!3kZ0q)l8O;1%$KIe6o+R6SgJ-wLpG)GrP8<jKMwc&f(|E&5{M&;s6?g#1}pwX^J`kW*}f(VB~OUBs2sSa^FtG(*Nh1zW0`LQPa`BB$hPN<qd6{J3Y_qWs)hSlu~Y2jKpQr6#&y>6HftU0a^h*Z7eI*a@p+boA1t@+|T|UA&%N9LWmDn#_{M{m<zlle6C%ev-)R#Mng2X*tz;cm<&gLox1O~=6*0V(c#}mh+)d&{M0%2=UnS3HsDiseOwH@nzB5G{QTIpI)3}ub^jCjXiQkcgu&ti2=M`0SQVzHb9Z*99WEEpWYM}fu_Mf+s;}y9d&di3^ZmjN(Z$Dd2u&tt*FRtXeRY2C384?@9f+&py5uGIlDe#(znZSxFJhd>f6DOnHfD$Z{$Ogv6yeD>4-sp>oX|0B&2{j3uD(kU3ZF?S2PUAL!s$EMC6QgR{UIw{cW2jKR_6f8>_kXh4cVpx5hWgT`3$?Z>*wCC^|`0q`+j{^K!OP(W||mP_b<;ae7^d;!BypTnC>QsFiP(!1PvMo0+KPAf0?e$&$+MdJ9qzbK7=CNZ+h5tB0LZvq7|wlOWpS69gCV)nC-qZok{M;{+>b+jE+?}IdC%1gRWD!JrZ$<KEBH*FwF+jymqfYZy(W#=s4fhXO54uI{i0co7m7j2mQ4NUwGnpI1-Nohz)!P)_blg^!^HK-D>~D6AS^fxpew35V}tGw;ZJ%)&rXPCx}f$eDJ`ZUAhOMAZe;GuXaDh%OTUmOb265_c)i8T^$Gww#hn?^9!F--$OVg9glTQT$+d2uxZa3E)02u@4}Q$5HKAKwsDx)T$Eo^-O@WHO*KgTZ@#a8E|RBmg18<$m;|#8zI2|fOSCkok$cvvIfhv^2Q{m#G9*=-R9kU;ELT~HP!A(pwXH^0e2cXcF1zdrj6=F+{xj_Tk59LT6ER`eMV-aDOXsQ&VRtWduSY5{I6@#GBMKpH<f6fQiOl`y=^G&A7QQY)n?ykhVvvM%SmxqD!fAdC;kN#}ZcS8W5NIS}-DPJ=C4?`(N1VGNumB<DR`qFCe7>e{TR-ud4-l;|mxbq__Mm|5@w_kf{pac+^K;sh#O0QwLWnQ!obcJ-yHo8wHMlZD&;R;derGCKlX)``p3L_@|FS-B+<f(&r%dK*YPt0;c5~gv&dq(D?u1!9U!di<{r|a}D*L+C>ER)2#BOTD^<gJ3r5q94W?cCRd7Bz}4>J-@18kEW6Aup!4-d+N^7z%hFoaPie*$msx5MVW?bP45tsufIE=ZjSY$9}ZI+O&~09D9jP(dmw9)(kUI|>J)V3*9jZrArW7jlBx+;djV`OB&`*Pm5Zt!fA`P%H>^LFwRkHvj}`==u7f2HS98=K}$~)xer2Y*pP_`Z2q({|A+lPzb5ea1NN~@}Rk%8P%r<m0desH9FpOJ#eA}Z+q{djo4RWnIvjDn}!RbU0?Guh{%GME3UIhyn_%@0lk~6`u^cA_<Jt9Q&l~^n?;;sXsJf3Hff|vsYGd%l7)p*DU~WFAPXjzs$wvrL>Ltj1_O*%Riielh&m>gOp7l=Rh1g)g2B?N5hYTpDiS4t6Df(R6=@SKF<exniG_i(78Itmg`yt|h=Bq^X{xfo0H<0p5UEyJD$Popq@}WGpf-)HhE%X9CBy=NXsaq?WHD*YLZie%DRERt928Q824V@Bgep)WN=S(cSxBMIP?k0tX`>lXs*pZyLShI35P`}vsskn>A{K1{sUlf~D5VOCLMoN0iqV8p#W~LfBug7r#Ofm}9!dov7*2pJWB7C^d^Qqj3>}_qG|Ghe$rwGrfCCX&KoF?1NhJW5W!RKuC?AnNHmZ(}*in5JI2?)$i?9iC@WD~BP!OUZB7%ev1rrJ^i$IZOA}~BCpaMxWSydJ;S_aTGC?ZTWMhhbv*~dnkfJ7f2DgwkH`WQ_<9iK@~6p<-q2p_Zm^HleTF^jP2y0YWtIJx{blB>>fbIHoTPk9xx=Y#je>oS>mSRVDx4pJV8t*B%YE_bOr2mk_uf&eHOj7NhKiCk5aSla_+gp1M05M}kqAjUEzhZtgn7z73g0A>&X00df%3{7<b=j{`yx}U#re9xaZAB4J9CCwXGEwu2f<{0FF5y#szG{4D@Z1Zs#?!iX`JVj?asbxQv{HcQ-4JwkoS>+5>k%Eeg+l)Ph2X?u52zE}gcygg?F!U}po53LcS&)V<gbxR=TpfwliY|)MrI#bH{n$E^g*f59@9ZW<JKwAuEg%>aY0?=i*#nF@kTvp{D<|vkO29&5a3Bf~$b{El<Exg8H$1=tV@tpyr_QMp#_+zJ$%OZ*l{B^dfyXdR)Icr5+Vpc#`C{t)bbDbnC~qx;UYXyYwbTLF|6B@sQFxyfO$0xVWQD|<RjyU~ZXoy#F_oL%|Mm8!%QDZP`6LSM;6n<6SN{Wk)RZ8rSlLW&f!Yq@pup*Mul6vrj;6~pJxDY};+wOR@fuBfPr8ET*7C~K?KP)2md;W_evyo608*~rEVHf&xvM*nGR^i~MVLU@1-9X=eo{Q@thtH=b?`9DeQ+gE%X+F&&(*$hT^{}Mi^$ILOmst5i3sL)ALhfh%+y&sPH{L9VS;kHc5-kd(%e?=qCwd3V%)GQ@|RUAFT7oaDb)4p6O7_B>)`D}om50{pk%JV4J*12B%#DHC}$AP#!{$Ki%z10sQ~Fr9Jd7wc8XeT$$$l4u1^ySd`D6THl>?1k%ofZEtqXRy0cnt^`Ah-6euLoC_0)Ssy`~V%<<E5I@|USwSMMQda%`sHZ7v3t`*eEUGC~hOu6VKf5gB;3G;GiAQq1g(CVL}P-Qur4IB-3LDU&A^V|m+$kk_AM3F6k(P5N<n16I>xdw<BdxvS^VHzA4<N&8PF;fkD`Z(lZVua7%0KM~~@-fHq9V=cA;)gIp3s{3Nfn><;4{S_?p90iUntKi|5s84o!-0-U<E-E20M1NJaCB$W&kA582M7z1_aO{IKdUqmwbx(YgvosfM-H?QUM@j{&{;r7!gK%L7~yVKXa**rfO_&_L~P5sXiqZ25Lfxng~c7&$WH4PTDIt}58(|t*UDjLbv8_#aN(@Cm-@1b3jj$W<W&GZ&s<8>rRx-mucYpo7A_NNg`~>`@u{Yndof#VzM$FR1r&0H0fpTI&iX)=Frk^Y%N4rIf^D=}>@YD~xPra*Y@v@s??D9Uiw*q~kfSnkwRJNuQpK5`^CkOh+Jy-o%hO@Rts1FBW7Lpc7?GkCo?Gf-Ot@)YvIHvYa5yVX^+fIC79ag891xN2*vn3Bc$v*00HsvH0lf{T-I3B$m=sz`IeiER5vQKgR4GX!kOWfL@OY<n!df@ap@7%W`0>yUpXXeUON%8&2E}jK4S*xO(~vbUnBff43R;{2mMXB4noG?dT6M$D5~>9<1mUJOb*s=(T`$xTGScRfh8_l086tJ#Zi39vS|E8LSnYO0+jLW2#691R30OUHlrUgIEUmEsGAEvsUty6OUL$0^%2A?CPZR0?$5&3~Q{!rOL4U7Ha$?s55HKr;KWzFCa-d+kg$1CR&h(-NWNo~JUbg0cKv8?FQZ{CTMYI4V)xWlo3F|&y4JILLQ_CYPgM~3E3jy2#jmJ@1=ZSC`qF*3Vu@0Qa{9qw%WnX<>MHyWkhzZj|A;RtWzb~x1<E1(Il!am(sckmDYs)VV%>3xf@}Ui!c&htlP^ca#6S<Q9fm|k!%khXo6)rAQm8HAgzg{t^K)ZrXhNjQak!f_Q`cEe<aSZ?B#%7^%iOKI^ChS7;T5K*q7B4)q@skGKsyZOscM`D?g0_42t2tK|a^g-b2gGerh-yeM>{>+GpLv@{!-IU&kQX{1s@Xj<X8m|w0M~#KncWO?>QqklJOUxr5D_7@zzNLp7UO@Lj^s>OuzPjy=hc6S*8W!r)}a_c=A36fWC;RAKO5nL$QT}tfV0w(U?*AMEqRR!AVW$+5TadO^KQ7=>5kx?ur#CsFEkE-K5FgcEAYDvH!R-<xxa9l>!{K5CAnJe;JM(3^aLJv<UD*GcgEskSn^<zm!$_{c?0NA<Hz1^&a5j`QiOIJBgg9;S8e}7veCVnY*bQJr3rlQqqp5)Ee+BsKF^Y5rmUB|=X-{h+&SkLG?K>YNQ=At(g_L_X99e9rcT|l+czZOLkCC_8O#|gGAS`{Zc*3T7QWRWILCm3nj`EpSav7n<8w`n9g>@blqN252aPM`OLbLma7hn7I2<QZI4)}DxlVM*5spnRd%c6=x5d$Kz=$aUaZJ~!#0S!-XP*;@bG$8XJw2FPSRbH{=V3!Ba_G-vqa8(T=E38nQgX_U_X6+(3OrVt%rAaHg6dBmp&Aj$#C-jJ#LdBWo-H3(Un_mtJv>)VM0nSyp4*3ZpLw&i!c{o}=s|aRv$CY}R~5`#_p8l;+R2R-6qqMr5cmybS*Q0cA0eF}E}(&CSd~_ew;t;BP)rSc#{Ia{-Dj~vJVpPCq;Apwiy1OLPgF!-3b_W00}RC5^fZ!PYWmM!<`g(K5&D%S^{Jycxkr_HG%6b+3wj`^Gt?gj%)Ud0xyfgHp-nx1n9F<H#HV!-<mf&-=XJL8_b0QJCd}1~xZ7wm_oF-OJr3CgQ&iPgn(33e3qVxTai4}za-A4P&mZ0fh_u!&)0iM_w8J<!)vjP3Ap4zvAv16(f@H^&?ldoob*e?Nqhwr|1Uvx!TNd?kQ(VGvXS6BcOLfJ#G1Ru&PKN|bpqla7pK6v<bRYpT(G?BeIsX=DGkv~V1E!6uzGza2786S<CuP(N1BEvt%cptR(nJ#=pH4y+x8+-5?46l<6Q-2#U-5_y<wM)a@%mOm!2`<KmrI>@fiX4bp<^4ZamvMyhV7^PuJycUN(bQZQF@a<aFc>JgpBfb`^f-hFQsgbWXLLqVK}aQjr{M*5HwG;6dC>rl9N$#ZQ~P{Nn^^_JG)@Jk!UNrE71@fl^8N&KxB?^%B$dJrv98xkUWqrB<@lIZ;X(^xE8!wst&Q2azIuyZwrXhrTDFYluPjoEZ|*<xGAIUm~?|0Twe2Yd0E3V_rp~hHDOr@jX)eHKzs&;&Z~+Z?OPT{{oftE$?8BitHG1~3%wCo@#?u7X%~0pabt7zMy-vifZI~58Mrl=RjC@otdrMAdo4$DYRVuJvs+HtJZ$=KZmQtYeg2wrY`@--+T1F>2_mKgPH3J1iSWh5X8yoqMbZH1o{<BDP*3aE+Z_74ma9UuAqJJ<le1Xj7YwQ%@3n8<K=6=6bApH9?z?~m_%7Wr;z`IyKR{60lpOWLRVe=*f-)unh^&is{tR)lYYVt?#xatD5<o&pJa~lrQ~(|)8B31~qm4qRU&r#OPA_RTO5IO&S9u(ny5S?am--K3+78r0I<e&ma7Yh=;Ekiy$l<i~+4G3y@Y~A*>+|AF0WSCMis7*10a$O=tiRBI`fLJ9sB+`8Ho@Hn{m>!950?iy{2^L2pg8sHXLbx6tIwR&atJeBL3_wMu_}6If}e3gk)}Pev??J}PC-RY$JegD_)r`X)#J#q`y(XdH{g21E|(fe5z#aJLQNZq{e>XcSw?9NRZ2{~n6@c0@jP=F2?OcgK>vIEAksb%z~XScN65PjTr+I#j>pvs{bt8rWcXWor5YrHr7z9wZ>`ReJZawAmL~;EZI?$u#svpac&&6*5$n8!n;YSwz60S+BZ-}KloJz<*BW7py$@-&3)#aSipEudi%juEE`7Yd4bp?xg8pS(rMG0@SL_xR_KTd)L_l>P&!l-c_G!=yVv*W%C621K_KXNE8?;#haiBoCWsa~9hT1cQ65+scB^lCOq2|4*6fc<fjprJH<Z)a{42~s8IJ$SwYU2{~LB?WOW5}>wGP6^(+2X%M@<1dVO2eG00|G4aCujR0v$E{NZs9tZ2R6OMH!|&B#ExyHKbk@@^-2!haebUM?$_vG*;O0mP?%}eHc2!Xi(I_V2eOFL{%aZwKNO1$eh!P9#Eu_WWO8K0^23EG0StUQtNBHo{Ec|B&|H~@j>+8d@d3h!9tJ1<k3q0sXIl#gp>`&4NDNBL5veztv_-Mtmvs$lDdo1lrFNBVz>nl#oWF2?&!h?Ue4^nEcfs^w7bZ2)#Xw)VqZP92q<<BMrlb9{?+thDB>|a>$|#_LU+4-<=HYGP^1DQ3tx_bb^~k+!alrK)H%)Q)EBqEELyh%t>8X;nAAi_fth}+pDa|RxGSCSwGqH5@!Z>lH>>ajhp)WKl9!g)9X7q$37TeC3%D_r7HNcZJ)hPypdo>wg-(-WV^nd2{c*E_cm1!6o(q*B8QbxiU&*UN3J&MwF0H*qvzreupjW|s=kc;9QMln1!;<w_9fPt^H37MgZ69@Cto*5Ngo>P@^Q`)>DqF%S!p}9amj!3=|(RcnF&;v!K;3}DSOmN*TMuJ;(7$AODhjj+A3xl9LjHSqY!HS4$^OOOz{*iUu16=1Ko)wFD5JH`Fy%j;5=C$8n3jc%Y62A!%%HRTJ2@f+h?DAx1k+)jYkI|($9CgBj`G{Tya*CJ<%sIZmBzH<c1Tu=oN8Ekj>pyL|sE@&*WKX(;iqyQjy*`IY&sNv8SI2%$`LprP{o4Q4Xl+CF%kqmV$F|%`%-E&4_!FZUNGoQv+4jLh0c%<Uk?KtAt_ni?sM0_d4i=1of60e(P?~B_ahC}tPFL-YpX<=+TS$6R2{<$gWU!l&aQZ=~_s4tp_54c#DwBP=qUq>pMdFr6*gy%EXyCBhHOy<70%D6~17lR0aar*?Pe))SSx@Z+7MP4ZDgg(&Q6xIUNuc*-OGL43@>KhHYf{i7`kT~_e+SGObQDLoP>wBEo$fN}t&?4zUmGO={(T;n#=|wxlaS@;&fi9L4X$tlc`*)`3+JisuOFeTCF*(T#3`jf>C(qHsD=$fjDJHtK~i5f8v)%7{zYW{_GxArO7{v-LIJhB_L|z3j=4$^@q6ZYwA^51sOh3v0Mc&Y6cUb}!#e+}MLpC=5gpoAhCy?j5<E;HVU<}ANw%VX(@dF_eGTosSk2%-%M?RJT^ZY%iWSeZc_fn|AnC&EXa-sCl=kr>DT*F*<G8>wqlKD%EvFrIDp8GH?w^+af$xV&gVs+@x|37M>(|91HpK(Tt)1q2_nj__CGfIr2hfpw_Z$&!5OhMir3k0!6$1lyJCePrva~|W{|5IaI2LRvUIiO=>1+1-JBt3J!LWxZW|fJO6v@x7=QEdyfp)|9dO@n$|G@LZQwsm6@L#t<TM6qUaXbrO>dSbKH_K#Sfe0h|WVXt-3ub&0`qOCOWlPK9UobZ5E2b<m9VcMdi^()OX92UUEdJZ{Q$E{bXXh-)kk!@j{=}ui-05hFilSGkiSw_NXT|0Nq9aTzFlnkkmO2@q!zvdU`S_dZNv{==K%BZmpNRO5SXEBUxsu?ECaewLH1h64hEZek1Xg5v$+$;TXy57dkLyasW%7QkK|^ZKIDf@$dkr_UAYpQhaq-C(LAOsCGKsv@x1LuerUmJ9O>!2m@?*Fw_8Qa32*7{~sF<yajN|$MG|;O_)J+6bhB-dq`AS}A5(CW6*nwk?DJu(~e{Uj$m-o}yl`eJ6Bm$8@-@i;GNxJPGQ$6OLSiPX9&o0A?NDc?<1x3DvqtOr?#3pr^UqrkRpIMSEKjd_0C4<~(8^=d*_2tDXE=j_JaHZDd>6U{SN0wVMQU!7(5UJMexwhwDIYE8IN;(U#56Ra46EEOv93ny?7u&l!U+i*&*LXCTUDBqw!R5SRZG_91;QN;N2uC<W>bVWXyvli|^hq%1LCQZerC!l7`w|L=khm{2C~}eY!mUFK;XWa}iu8Hsem+n4ni`U4jKRd@_u7iG7@{ce_xfCx-b|4yqTU8jTjd^rQ#RvhN?g8^8N!A9>Dxk@{Vl5|Sl9+z$}l}b%aTiSL)T$cK+fhubk=<CGl~QonLk5xTj`}?ANtS+dVv+T4^k8SgQH4)(+8$7vE~V-CCGDYcy8}s?g8+9o>CrT%#q;pJVlc9xK5+BH%6^36lqC5po1+RXP?OsbV$||BziW}v`kgXkeig**{vq-|K;H7cY?n%2RW;JST#N3wL>85a?3yt;O_Fr0`?N-Yl;lyn;ZK?4`P-?1&yXY7rT#VjklIZd+YX5aI02vz)$$OnL@|($rUDiFhO>2E}NwDW;2R}et-JO=|2qve@?zh--v+{IA7N`^K{ObZ(%l><^Ac-FNrQE5eix(H&64IBGdv+JhiOH3VU(3b;hq_R8-DDj)Oa7=u)<4{AJ46I$<WAhPNu3@6O5Z8b3y@#CgDZ$AloP%d7lWw1z1SHsC(RQUxI_t>9{$g9S)3Y4bZ^atKM*cMxLg{8QZHE!<?wtw}`+fuXO<wv;FI778825Za;YknI|F#3uq?@=OXtWUJz!R==Oh%4G!yE<uA6fGAJR8bW~I#M~yZACP*7+sgXo<#F$fR&y}kc*ezt{)&h!5yh6_A;<0?D^vMhtGl*q`jQmYDrtG-3uJyt6}HQJqj%$ZNAq>+;D}f2#XRRh7z~Z2rhy%#!`)UbN@}n0l4tg^QNyYW97AixDw^KCDZ{#2($KtDuh~I-xv*xy5CZmU#$xz=_I2rhYetjC2fl!|*w_^&I1&(q#klte58^SywDE=wg-^Yq33@9J8l*);M4>S~!0TTR6pB#zM$%Pc@|!N#CQ0Vo8lOiU_lS8$a*hbAJUDvY5!I9qOM5a1j!O3CFC%7`ZLufo+W~>(0fAlM7e^1Wfx9E!(OGyJtF2<yqHFGC^Giuz^a5#kRyi~M(qZ<BjJysv{yyUBHaxpr2fm|8sQhK>T`g|~JsY}s`~mBYhlBpOBo$EW*EkmoFipV))+HQTAc>&sUua@RoUOc&7NJ<(K~H`INV;M4O){HE>1#^Ee?$j39!|GPV;dmxChHV{yFJxVGX$F$7GpC(tH$dW-|i>5!z`&>#!qDIN3o2{4!tch<iqQH;)W-+EgQYtX1oOby|X#aecVSmii~%&$4_EKG`uNadNWv}2~tM3#jPn7Iw&*dH}+s;dMmRC3s-IDBNOlG+hE~3sw~j^5?__z#3180_&8N?H433R*}TQROaEMji;LSu>upu*h8fUVF#|SJF~S+-uyqvXwB;}(E$FjCi)W~WYfKgvTBP8$Of?YUzkF49i7le=;%~5b9cn>?8wyJMD=|ZnVYzI1&`Rx`&DQ&h0<r#8uK+JRD7bEB+MVs+yY)w|6~$+*K(DHAEv(XV%oyk=XkWECYpbEBL>P2EuAT-8Yne$GT0OuHVCZXt1bJGET#UpF1ciOKT$P1%Wm&-bf9hZ&LYT@V2Ea<CiYuIqj;P%X`2zm-DILAdBHX2k0O>`XiWRfFdWBb^L?3rPAPIIF6*)bD15~O2%3$COB~W#i12EHOW+UIa0@*bB2c^cNQMe>OnPielCh|6U3n{8b5C#STsQ{+{HbraeTo1|d#gh|F^1Joe5a&L9M#Rb~$MxWgKH?unxp8<Rw@6t+LbO|@9p~)rsxPSw6m-$yq5y#q0^~+ug8)aFMF<*Mgcwjljt~_aEF2p`ID{k|GvI^?61T!wG2{qP0b@c2MuQCl9L_Rc909|@0tBTE3<(b)XcUHp1Pyv|fgxi<LqUWKH8L<3oI(JH%!RQdL{yA$h>!pij3iJfh>$=-2m*zJjRR+e2?`)kOdtXX5CH-O8zDnufioyJG7`*CXkajCV1PuUp$c~Bpy8tGu&TlEp~47qT!4^^3v^M!1C?&YsoKodQauvmjYvCX&hMyhsB8c@^BXdW76F|3RO=G$*VXz;=@*s6*F0k0jP!1WyorSTkkmzJu8UZGUEOlIZ7)VPA(!;tj-DRLcSTH_)Q3l@OJde5w)=}C=7%bjn$3AMosVVA7iT(B-i;|z|JXgev1F3WaA<mpRF9OTa}Ux_M`x_IM7OK0oUC-AiC8ZxnaIlwOEo0xq{|!0-Z7ipb=SpXNun{!m*_(qTG6TZi{`;;&twjXBlL=U_n!eJyT$X?c!VZ7lW+W!EZ*ei+WeQfs=Qq(+FKzpX{mIRq?<1-w#Rsp*5tE3y2`|HUs9oniF>--DyrOl(dvDNLZnMv^|xA;R_)%ZOUf>bgf?YLQQuOPw8;}qDCCDHbcb>!TWW|zmwCF$_g=d;bbYzDC!T*_p^_v|N2Ega`wx8!S_rQ)G9tJ0>7Soe`1)tH&#83Q&~j{lBWIymZ>+m==><1t*He;CVr8X1EY{Q!T_$Vc`Pa?Lt|E~LD|eLeK_vSSlV44b@*V%Eo7YTvMK@BDCe@O~A5v%DdS!Upyw31Js})&V8MCNq$RsqB`)_!xmU}aIB*MDws2*<rp_+vHshcVzo^FrgEgZLp+@^k%9><$Inwz`KgXUCAt)8O?5k2gN_IUX*_QU?YL;i6#A{qz%il6GsMwzKA?nP*(JTcDcx<#V8ycmg`FGTMR4Vh>ciLIz~RoT5O=m0aq2w;f8d?x6D);pqg6avhV#+<{boQWV9L<Ck4$bud@;genUOZ0ophnq~g5KJqtGw-HowAfBV$Os3h-NkP~)Jm8ZZQ6xMo9r{B^2_By52~K6_b%QI_qq&xeEVlk1|-ZT3h}rufVyffFg`i90`4c_y2@_+Pe-t!5McO(2sEc;hz*hCIrII>saf!F?KN|jdXaIVfg9B!4N4uVOkyK6q6@|Yv+sERKXsj=$T`+>=LCT?h$rcK)q;Kb;A|cc1noe2o3LV*2NKas>o}gt#Xkg?Gy~on9!z8?Y7>4IW;<%jU-mUpl{Yq1#>1I)z#njzYtuD>2BLOs7$9kapkwj<Ep$YFC=UyNXJA;+r7}Jsf*yM@y;;%4-X`VAlW_KUjklE-CgD-ZJPJE%yXvKOVZOTs{O#b0qLUsdxBUfcs-q-o`7R8DF^6s_z;-aLO4h_dAG!Hv*~CMSxh_QJa6n<-PUn5UY-uHj1OE$kMHGWxus#d>{b1-F95qJT1=LnR8LjG@hk<ML8FlH(z&udx0C92UBQziC$gM`jFm4jXB%q-Zx}OwNm0%1@t_|E{%@eo;+SW3D?9gI)c@oeJ@Eqp+O``;}#vj11GeY~kBjfxhw3|SUm>7Tr>?Dw)vk`T!KEFm_-K^~`?%AqV<Z-N<UIS6zMC=LjNs(Ktfc)fb@H{c_$o<BLfeTVX($t_u=gplkbIaF)_lp+;r?NZx>aNckSs^#ZdnI@+cM}x_&XSvv8m^OTd?vb?RaE?lgGye&Yn5`o!xrk}2!Br96)lH92x=U7z-1SL6o$yOxZoD@ry>%bG1)fJcQmA*&DRBwLVk!MUxE9Li18cw_Qcd2X{6Y((@98JeAD@&D;@I;#ugpC&)BX9<lX9#__;?IhXg`Ghqz&fZO?n%NU!Xkr-&~C^l`o12KFAg#@YXtV1Fbg`8wI?Y}iwhhXMln*%&s?;!T@^=CE;Sm!dmqp8$i0(ww-hKh$1jeGh8<0Bb-Lpc2AC_#IAgCZ&GWM1B;$s;Q0KXjPtxSfI4wxN30SI!n+^8ECcJ^ABC20-B%Gb_u*W#3JDGVNo!y4kP5j4U@UXFp#l}8xSYaEI5oNwPkP^Fa|WbLZ2zvw!V1x;YUD1-)G)M<ROhB`W#P0bDAJxnG9=(i1!`ZpxHmecm8uT*MI2~^gpCO-~SQD(FBSM`nQW*{lMG}gMzCHV!ZC)@s9M{h2y`$eQ9hxPVsPC1>z;-^Io79^aPBCUWS<H1;SflopH><S@g^Y2Eu<@EB4HO`^kXc%II4AmbSI}Hq3|lCU+DP`|pJ$LYl;IaBKQEh-PuN!6x0_(sHe=_g=HISr0nC_5M@gdICn~^^#d#RS)+~!M0BTSEGGwDc5ArU3!?iB0NA4ncigN38k4DZg@w}$Bs9bgB~>1C>LGp3(=%?Rhs6k6I;j2I?cC!jocWj`t~@pKeudmY|<Or3X-J4Y+0K#5wAYc|Dxo=r6=-(H5Q2zGc7$32R{_l@9|l9d}Q5S+!eGRD+u!V0=z{?$sM30AN+d-`FVC$F-b{8tDbS?tWKu%vZsujLnBSO4&c3DuAn)lZR7;l^Y2N%I@*8V`Zi^lfvl82F5gX&(j}Beo38<R3BPwmoz%tJDkzeI<?WH%D@5$l&E?$IjM+DipH{$f=;=GH`Kh?)=bFuizPiK{stbo=(VykY$o(0^M=;?91S>hZJX!>+z58*phVD-BWu@){fT=q>i=D;hRZhgZOvsI{-%Kzt?1;ijZGl}UG%`gSuPm-$fE0j^GE2B`@l*y{e2A=~;)XrlDC%qr{H^yXH4%<FTD)x7%!r^VajZOqmcago?=;QM6y1n-y@p=X+TI%Qlg^PObMW;}S0hcVSjo<xkn~K;F3C8Ec*Yi7qsiEiAe#7h2M}@3-J=H@h$^HYpY7t9D#d}snq5`Vmxt*;ksw@Inxu`3WO&Hkc6%}%?>jLuQW#X}HsY)K?xiseb7IUcS3MwoQjm{2m1Q1@AhNw8fBrs<V%khI*Cz)x4>JL~Yg!oT%WRo6l0TBLuhc$m7mei0E-*Bo?~Q#ilLcpvEjwV^36ZolteyPZ;gkfPcJgpU(94Cs7=3%$%`bI5^~;Kgfc?@IkiSEiPeC{&Isf4DDOAv^RSOG1LMMc*z4And$RnBN9D<HEjKsKOkfe<iIrEBgG!#t*Q$JOq&wCvIGKn(+L%(O^KSQ#kfaf0^VnVL(h*PuzXFI-r&BAr4EDV~zcIbkVHQpmc2EL6uyPa!q`Pw3m>j;H8$3YL``pzaAXTbY}kxzOO&nW{WoTg*0x(iCqFQFE4Xi5W>&S<sR&W_)AfJ|JcqhXPiuWcfM2YK798;_+bR&x{Cs5Ae5yX4ojG?5WtM2W)mB3}I+i5>KR<8agpHTQrve@dP*!h&0=ePNam3a6~N+EvadY!{`pYU4r~NRpMAwZz>%iD1nPaMiFD4V9GngaRwd!pr<`4D|_y+*(xfw<%mnD?m>St+O&hpZ^wHElPv!rw-Kg7>roXU5~da9L5jh`Ti=jdlC&Pn<nyzvrTsV^pc%+=inMf+>OYrEF03EEe{!L%7<=C<P{MRTdpmh<Bo&y^ZjR>3mna6i^}@wxChGFj7*)e$CNt?e40F@8;5tc*nOb;8A}1(J3F@A4n*Tj)XNnteU+G6V@4P*XrH3c<)*sL)crIEif#SmttS6zX*;R$$=Rh+4A9V-?dQsQs~blIg@$gaW)~JMH@YWx7U5RNdXYQvH`MWLvf{A9=1K7K>&jOBZ>XhPOtnhc1u}$`ulf4K?;)E!d!`9hmC&8ybvnnYFOQo-h(pmYATfuA+B(<|eVqZltvn^+2Gm*Gf0nSGc|gYc^TMAcP#@1xXP6z~MwO)m`qMF^eRGmem^Jf~)ElVc7rrc=_of`$Lj2IhYD!EN<+&ox+L9v6;Sk;Lm5b7J6t5WHxeIR$9+!jK?~VaJdyNQi4<Jl1F3gc!Jg0T}H|-K#qdqMJ#dM+X(G|;UYVea&wS#~GC6w-`3*@5lw_9I{F+|Edu>nkzr>^RMA}}21Gkl1m^GfoBa;@DDp+_<|kDcMzqYH+c7MhBzMP2&SVRJl2#yb0^IT%o-xXW*=)*?mAUrxv^AU%Shu>?!wfUh*|J>Iq|XQ{xL()9PT3XSar-&B6-A0{D>mK(Uf#ojh?-9jwPB%{JX4k{}r_498><bP1Ec`l}rn`&nYkp(!9HE5~1@?wiXqln$V*qa5{>_ZLANs0u>Ro@Po!p-I<1(fi%pPuj{#&;uCalv%iOh#PwA#pA6;zO_JMRfr&XG*9_yy+cdpSpt9h0G->AqD=;+jiz2RyZHqls@v7K>18MlR?sV<kFIe;n!Vhk%M~^uAcW=@Yn=^16-C>Ts&RoW9KI8A2jd`7Gu*$sg@m*tWyI}O*d+>t1fn971BaD!yKzRDXFPB+Z(dk&|0Y@RKs%B**Hj~3=BBe&8PQz)f-pFegZ-F8fwsl)q`=mTO(gc$_yo{uDZmkpT<eanL8E(s>&#7VOGQ<G<!$_I38(W(!veA`Pm!FKafYSC>TG&ZzlUBJVY6HV(DfgW*OumSWQu`xUPgs#cByn&M^iMssU@>r8lz+EAV^_1pW$(cd>_I^sDa>hl85p>Ayw?r+<M4EBVzRs1O+lBD3|f2>l={%AQM8Z!FB|K-d!1Fw;QgVk8(!n*irV_HY6s=jP#|F4gD|JRPTpe2kCDiuo@HPanM)Ee7I?s#atbOP-@Ph&c4PZ8NP3Jx!e~U6WSwT<wR)W4Qa*SLu1E1__sk%tOZsgf7XWNMV)+lh#v-s3rU|2e^6uNLHJftCw?#VGl>mD#U$@1x{Dv4i{1jaq$SXP4;*Y9E%P(Y!o;E7dg8$bK#K$0C{xwMP6O)nB4lkUY8O(xP%@S>{{s`#9#}$2qe|DOc*pBffL9w0o!y{QvYc7(UQDwZDnjq(;B>oTIxlxg7C9uf7B)JBbU#x^!6%Y<||sSu>cH0Oz@FBw1X}1Vu7A|R~1BU6xdq^1d86cW&zAbGs~%ig(HHF%NE=&g6w8YvmiVzx&7U5GM;ZDG#n$*3k&Zn2mlv1)WJZ72(dLkBlqvvKx;YRKN(p@^At)gw0#5~TFadL%|PfkC{SI07RMPVeU+>4k}b0ls}K#A{Dif$V4mGH1}tc;UIh){95*OvF@`Kt#UUZ0g<JJ#V1Xrm12sA;>8``dVFrCLi}142H5cG6Ig3swuxJTli|E~dBUS1498yX#S}e=rCz<m%3(*S92hD(q1zdevRpxmlcuUNViZ}6I@uI;h{|{XMHWu(Ncl4^upcz|cO5k0!_Tz0Gti?`Mf%ER%r4YE45_|Jnf*Ph>i>DK!H5aM-I?ZYFfVM5L;X=iq0h?`>S1hwsh2BwJ;vqD13oC?6lX6MbkIx%wI1nFBtY8=j{4EH<2Iw(lvY24F#z%oAn-yEFGjW!mO&&)8_$L%*V)pRe9z$@Nb4v)q2_c<x>NG215I7Pwhex^>QfaS5Az4FT`P4h7`k*T4Avi?ZvH(i%EKraD$_32;3k>-Vrd{^K(4~0wM4aMYD6%j3j|^c-%SYHk*ZiuOY0X~55fhATBnT%a28+&Hy}<x*{Y+150m6hC$Fl@S#gcA$TPj=fh4A)`D3BkWV)WmlsFxZ>?FN99urYbJ7gV;$A$DkB*4f`hqHTYv9K`+AQ~+WL%TWNi2<xKqR=-%no0X^ypTdu!@O9w4K~ekfz~4c60(H{CC&;#vSE>3e6uqD4=*8a~41bGNI)x>#h%uWD4QPSdwqv3aN=RU)>9#J49-GQ#=;Ph(_)$*A;k&pi5qFnJ2|6(eG>L&yUxCP)kO;R>kX5m)qiNn=&oZ#IIJE6W(=H3+H`*eA=a(!d5aEum^G|P{<!1hB*?;<7gfX*J3LFP<oJ&!#T-?5C?Yw7u;u6Ul<!~11h0AbrdtF01!K6S+b+#$i^>>i3&1lg|^s-D<wse)(am9U2$blqO?dJxQ!e+FI4(B!r9iWY2#8>^}qFGgn=vLH}pirTKo5ZkaFB;G?G^QgJbTedg#iq@nW~8B;cvX{~()1*o82D%H`IY?^j$ut|#I<;H)!yYM#C?Nof4K9JxZOKN<uT@^_C(<VCZ>x<BM3#>L-iYS3HgPVM8vf;m<3uPEQeP7MNRGrXnf02vc*>^)?wzZT!5B^<5U0NIhSz39`rg&Fk9yLTLnL84?IL|HYwKwfTog?ap0M~YD~myjX+%V9eK>FW!aX!l`1#TjycR+my2(2^iI)wflfssd9ZpVPmmHM_bFK9Au^PP2Q9#5YdxtUNoR-D5Cdn$k*OtB3l}3aJ1-O<*6`w@tY*MYwy(|P6R(h8q5)4d0&drlv!dlwmDaXMT`nK~K7+*!kngIIr~PYD#zBqfnoQR$X)OnXh$0#?O6pMmjXxp{Q-LrIyp*p1e$MU*)QHWp+u7nNDYaES=~aH(XC<dZPk6LY#I-U5>_m%yb~8)bO?cKVNJ+@-FDklCE)Cuv3i740)2*ayi@fLV;U?-xAr57`K$6n!iZiBHbeu1*{Pxb0?Q^+Rg?g0PdHH~|lL|`46bCde*`H_>yDYbLRVKX!>l^E+f9vP=iG=xs*!v%k+h>WQ^;_ASsm$X!Hb|kUFI-bXNoYisg_5PM&kJ>?0hJ9PrA5Z^^+P0K-+p2sHFq#V;LBP`W*Kq|&M8_v0IMf;E(?m{nVk+;lVV5-pquEXRWf=s{4C5DU_QXVL&w{y=A>O*J5nKwy6b{i^tjmIAcp#IqtpiQED(2DD24&GkRlINo4{Wu?$E`ABxWVM^!LMQsKZ%TkS$$3fer!-0+KqfnQgir{WdiDgRR6=+1&biBg_|gCW7Fr0b~1t;v=pyi$I-Gzc-ET71**d$9-0=$u&N#(xt#7xQMhm8gck=g$|EDN(JPg0LpDJ4kbWUvK+$!$9P2J;@!c;Xix?kb&)vq{7Wg5OerPVj;NniG0cI+0Kx#o00&`MVyJ}N<K@U!(Zg!|OgJ$=n`+g{t1FU&$~2p;4Byw!(JG0_86308BPO>oGYyXu4L5X;Yh!eZXk={R8m7I*kyV3v8byhOXL1KmO%;bEjs4GFN7Z18%xnGQc|Mzp{W6)gbKVD`!_DY?r+E$?9c<PN;%J7Yn&mY7=XOfQ9;Tx<`7TwmN%bZ<v{DfaUq(`o+_9gAmw5-O`hlboiYSBZ%T!1&ZH8`xiMZDgZ88#+k%Wgv%ruFoN=e$o$6^W#Iz!2+ipI^(VPBky^2s$+L)jgq5uy2|CH2UH)p}9UDEmJ>jOg2x6eV{?$RuZU1(|Va*UN!|or^`BRl`D4j*!M8nPTqI9jD8t;ju_cPa2|zIc`+DiNo;FrVJHkFV&B{4x^ovHnRkg(-D2h(NvC#8B2Z>LriXyA}_<up)wOXNqIahKQ&t?^4c6$^@<{_Qh64632V+lKJLc#F;g-mXriQyC{;bvne&6Z9mYP{+$C%1<V*E3oyZ^C9CUf?KI5AVN>n{ohb|rB_;v#~v}&NGAzooLE{;({sasFFlo}>etQV5rv+SX@;UZqVW)UoFdfJRK9k1p0!<l)OBI5?{84f&44ztc4qk|CX#dT9zT@Ev|B^7(V4IIbGv$)dy=Q2Wbjg;t-`NQvo8deRhd@~DSX<9<4UUZU~Or3}Op+>|g^SmKtwA>{`s6v{YCZRdiC9!5s@+%2-R79o6l=ESUE8>E}+W6LpH=Z#JsoN_L@zk(ew*RZ=0X@tB2Mkc*gbV?M&kHv&0SSaqf&wRGP+@=u4h|{E-HjJC;L3o33Mf`e11G@*7Fh5L7!)gzL4gwtFu(x-Gzb8Lg9r)$;6Q^31PC!oLVQ4gyOL9)lv4u<h&Fgo00BaP6c1=XK>!gt_^p5fA0bA81qk2<bOr@HP~flu2qV~q01NXr1{W-lV1fuLc)$S&f@A<Mz~BM~4^Y4WM}hzm2&~{j3&cSX$C0&^3Oaf+N#WboAo)IH5)I#3d`PHfE+%Y0Q_=1vf@o%y6eNvTCsD+U7**PkuMFNdp{k*b522OC9CuQ|vgAlLyI-=#jzQ<7q}MgWl3z@n(2K5*J0g^B6D4noSdK-<^_KHh0f(-rBj_`)84g2o2r!T^A{9+&tK2c@?&I)ctF#cQFr}n9C8J3}p)kw={5f-M=ekY(!pEG-xB&-Q`n-zZJ1&-qx3#op*Z8Hw$b3qfPa%LfZ~>Vg5E3WE3m>S3G6Aw_M5y<&;z^}3*-ujT(=nrO2%C6AlEP|5CE9f9DSWur3(_85>2W@FC%fXOZAeCDdF1)RT1yeNzy{r@SknL+o*Qb5;=DMnLio$Y{+Kp=HI<oO)!7J2tl2fD4B%ddY5@FsmgW=A^1b=pw4`$>-~SfaR?Jfu3Oh7FDPm|&RIyqPRMP)FpRa-Vcj1@gLLetcC6WjmCn*)HNbq7*Ed;|H;m^Z?*K_?yY+_=1>!v*~=cI?G7QMkt6;7>G(4IzZssOlEU7%u>Fgr8Kvw<W3?S<hua|Dk2yAGqSxY-%C)Z}QX&rdMY-hb0)l7P)HQO@9@8t|gfH@$HMj)CfRn2>TQDY>^I`+h*k9!@*R1v4L!k*mLrae7SWkrVGYd42i<W)UVlq~imJoaH-%<mucbB#5_#@L54`@PqFpkRq}roo1BK*+p#|_rYn2(%4p8`sVH=Bi8~@nS>A&(H}aIU$B1gxqJlV7Sycm2fyG|w2hItZhz2?W~O<!*`p9TN#%mqWoIiSkr-za?S#_oWnPJ~mE2?j0Ksz+Rh;{1@D>F?d)blZk7$@QMN4%fd3aMdMWK(i%Ego+vXT+7VnUoy7kG0KD2KrjG%NgW(EoRig}U5Aq9V*dn%r<K_!$mR$8-IT<#cL*(`r;i#U!FXtSko-BPf6r4NkD}qQDAlA0X?nU8!f?a-g%eq3*zYu`1aBrMFV08BTm97tz+St_?wp?zPahYL2BdT)LEZGW%{wfva+acfo~j)Z)+4^1=6#`cTP0E1e)pqfkm3_f<w;F-mw3H!j+I=^2Q@QfxPhCk^`PN48%%{?h<*Kd?G2!(jnKO#sBVrzcM+y(ME@dh<W$%>Y-h8*I?&mN)ba@yY8kdz$ji^{plF%52FF#s?2P)*Xnb4ihCji#dkoN9_$t0WNOAm+0q-Ry-l#vS_B@vQpyGvBEowQwQd5+Duv?Di8ow<@vo7@%)BgmeHz2rZwkfs^9LWh-d>p6%GupC{BO)=DP~<{pp(WIc%;iGNtJ`k)XU_L6N99Z&hN8efvX=Nr1(JUk<_p0~&d|VDI%HX}<K4kugRj=UDWC?m;4+8T@hrJC^bH%I%Y*FS<YQx0wZKhXzbT7m!45O8hJ9casP}E2aJXT&QEF8@loD;ch#{<eS5!M04Bqb{LZ-IxA0-R{`!e%Uwdp9=Od<I19Xl@o8y>HUt?m@+p<`vF;0Es&_hZaBip4rW$}LZI>`dY-|>-%Ju&|-87J?XC}d$C@-h^{GzShrY4y2G%tZ^_`MR}TZQ*Sr-vQBds!L8+O3AAAWo(8tK%-o`zI<sio833ek@!I^a}44{N&37!*=yUuIxZI)BGhVw5W)92aNb%53Np`+l1D-582cU-USe}iOtxs5C3>^9ILd0iv7=+0WP5fA^U~>pQD;FN5Hcz8S7TlRm!}<KbX-8T6Ta+XT>l&4F~mgY5*_g=DpkECC}Spu1b*DjCU_5zP|a2)we@i;fF~Le8j3Vsr-tZLxPZK%UykURODffn6;4vi@I8^KFYnprpd_v<}I}8JJv%yS0a#-80QpSuXLu(HxQ_?Ej5C4^hVi3417%f(4&7|y3g2puO(u>P*AZ`8&46JW_;3LJ{HC74Z2a)fIXuw<6;il4J>m~u5Ao<FWURGR^pb`FMuEAd`RDm%5avrrCqSW#QNQj1AWyZfF)0EOd2yeUQ-Rk516Y3KxNykW9^R;hc7G~HFMH}F%FV?Pno1^d}2ifye0bowMGxy>nt6k!k4Aq(V+sg#ep}XimFW0PA+o*x^a!OSC9bn9b<<af-aKg7#K*M-&+~VK{30h+)GLqMnj_SA>iQ7ZqBX0lN1ZBM+QbO|0327)|s=%+uFRmxkADi-UTFYRq=0eM%|t8j^7iQ`gq?E1yGW&`aw>p<@d;;%-(7U7JxB!^9V*62btt8yCM#LS2=_9Qnr10w#M_(7Vy|&ru=cFcBF8=!6YOP;q*jGP`y-~^(%dWgpRp?tw&mF<jnQhzDB9;0LBs^yn;YU?PFm8<FDdY6-1cf4I${j2t0wJKt7nRozDke`&z}=3JlL76o-Bd<i+lz>AKp5BWd`4fA3<<;f8dFRSz$+(`Y9GoXzgtW&`{iB%A3DNPM0JI&44Nm^3gO_$WQNjCOOZWhB6eoITZOHFl~hNX<aW_avoQMX4&0r72Z{B*afp7h9&r8~Y`LaOUUqwpBj5CU^^;06r;lb9bFG%mH_e7WKh2C2H*{jbByiM-Xs}aQQSp^UM{&kE`Jfe@yPS>;=XcY-vhe0_0M(=W#Jb1o8|a{ncV;Ze*gK6l&j@%<vqf^?aw9va3VeW$;OJlg_|u2@2I#ftAk9@EL|=@wZrv3WRbo!f<<6ZmOF+<ZLdEyN+VXq^Up4{8KU)a{c|GShL>hHHzeEu|j_v{Jm{lTl+upJ52mu*CToTYO&Gy_)4Zl3?P;m(}5<0p2RE&GR@_4HS11*W7lL1ri|t*Kh?vx-rD>iD8L2iV_)j}{d&$sraq8H1Xc?u_DI80E&*h2XjID%6(V<WVM;jO$p`;)jaJClz`h4)BaTO{Jh8INUS0j+)XZI7yM1hGdJG8oH}=~O#sZxgD`nZ`gK{z)DD~|j7$8<8m~@jO(D)Pw79(RiF`uUk_V%&ZCh8P$Y5bXElrN!*chxl)yB~tmn2|sF&(jLH^$jdCW6+Z5nj2`yRDQpqXp7wU(-ZCE4T<j-Gq>O?fu<qh?67e)Bx_mTX4rl{Uae<vDiEI&v=qJ->+;-A@dCLi%wrLrW@-i4>^wc*zkVQiCM|R7+S=X%<~k8OL(TDUDN@}#5gq(QKEsZW?I&hJcqpx7!#@R8%KsMPX%goIxbYD~Rx|WdMfzdYqL)AhdfR%&n<L-LQ-?%mkrnv)Y1t+t^*9n=N+)Chjj@MJKgpvFE@&IFob^5#^}*zd)y8fgN>*9&-mghhQAV7(AhZr<5qFhs&C9)zKs1ts$kkX1p@=gHC>#Y_G>APqkb2v<ugJD5MdHsgJ*TV)h5wtv%sqArOvrF{y>4-N5Q8^_ujBb#s769isZ71{)bw0*JS5l}>W&xWJC2+A>7|-BS{`3LqYyXUGGIlNQiEDQZ%Vr)O2kF3Z*UXhU~Vj%#ta7uB1+B$vV7d6yo+~)Nu{G9--eF#h*td|KFUJ74cXuh4+0h6zpJJoH$zw$KW*$iCma?EKPj7o_{u}L>IvrXR|c9$+Q%LeSgn7z_(K&HOV5Q6dOmB=0zvdVdXA(pE-^}pe2EP)+y0g{u@s+Zt6E|}WiH@nb=UQp*=O+T%a-^SL(OZt1DbneVUW&rs)oIj45gD;ED&-?lkEFVYpot#bU4s|a+8ix#ZGGg0fz%EC~eTg9yD9O{gC-wnVQ=dQRl)82*q_Z9X0Xa`WMoh?|L0<MCVQC(L4@8o7Hep;&fChp?MHdHO4mYF`<X5dkL4OrpmZ79DQ+~uwg%pqT2$z20CA+!zH{x5bgDE9qpD*kixJCp*<TPFNrzSXx$h#IlH^m6KL$k1$oD7lgU_G8P25})ssut7g!Kn@k~oYRrX<bJ1NOJL@J3eFw1u^-`))S8kzBPXw_|9add7)<zWZ_2Mv<GAs)eLn&*o(S?8SN8A-Sfq~_?xCEog=3;TpEaT)~o21z=@9{;_*$%jDaEV#-E%$B8^2{97PS6g7`ZblSuw-e&?PVvezi_!5Hr4EY$?FK8r1bLZ-rK6qzm>hu+eC+2QX{tqaHG-46lJ(~RR3#v$=IRE@UQm^c&y9z@s+t-V^JLRfEd=E|eG8Bx_hZrw1ZA*`QON3dub8`6j5|hnLvV09WnEw`u4u?e^8|)bnn9|tpLP&VNu8lJOpyhWO4xO$Gcy>mhIzOt$h8TWs+_D<zG@QD7GagL=7SJQCr*5bIGi_|3;{3_d|cWD8_;>^?>(rO%UOF<d}vEGST$?C=2<`)6|=1eCKQ5tBjF;u?pM685N3Y|e9(_oNE!m#eA8^uUgJ_aL888~i#Zon=zF|%g>ZtH!xzFNYo}KvTMqou0sR@2pKeG(pqdoed2RK7Flt*UKMk>dK?kgtN)^Am4{0hz7fQ83UmL(02g2V#hTS|105Tmx;2fMEG1LXLrGOi~DCAu?s&7FEC6&4ig9A*;&W7hcQAEsq&ziN>;wu{4)@neHCk`>`OYCl_!p?6Si)t}nFoTlDu3WFLT`;Q`090bZO3Gu!hHo-8ZvB|lfiwW^*-hF4Mb+YDJ!>c|P5PB#@LB``QNN*dez*%K#scn-Sz|Bg4^Od|{CoVCY%eypeT3sn+Pns|`I!ECT*hOa^r*%~xk{u(nH%3s#Ecr5UxQN&012IAV*6L{(2KgsU$_%T0MtiMei+aPB|vVGTAJvKI7iD-$@K9dn^WN^1yPtb_)q4iO=H%wZmwWJlJ)I+V>lKvi>X}#qYb5hf)1;PibTB{tqkBQHuy>E^{Q@Reu9wr<8V99K^$c|bRc4W@k}c-CrEh8n(*kA!J&5K>P)XaN{vmcKl6xm!@;9K?_3cv7xt1RdvnAa4_#fQ&f*Xdo_xBj+RVDLsXtlnieqpQoM>T`W6>BMDQ=evk)H%hsO?_G$XWN8>>Zl~l}v~zdECd%eNwp-OPFK4d)age#P|L8=}>DWN}4-0@y8V=__i5Q&Afn32cc+(LtJh5CJ%)=Mdd^+(r6eM6rfh4Y}&X@xDmA`zq>Mz)mE22d%p(pqkkrLLS-H%Qp_m`zB%v6=SoGnD&yvK@hklf$IZ0WUUI&!oqD#`A!}`KoITZH?TMx?1V$A`!GgQV$r|3pk5b?DZDSP}<DTRT;q6ws<qib}s_VfNQGBc&zykxRBI7SINNi}Opxt71K8ZAS{_$}DV}I&8Ww3Yh$MvI5s+w!i3+@vn%<OwPSco`4l6JhCf5Nt$V?-favru;*OHB{HYaS|c>ZC~;e}r|p2ha`(dIJ0Ei_}et5XiPgIB_L#*R5*zS{a0;N0_OgT2bgAW-(YQg=nn$p!Q@>Sa4pWz~)NfV)?Rj)*O7pVv~dC3{*m}im^YL9cxqBa(+NqAwb=ip#S~)Lm#-1ry4JZ0TLcQn1a9dtxbf6KkDaWP$Tb7u{2+(wNQvf=3*bUE5TC~Ko)JomCi#|_&WRcm_d+PRH*T!4U4I!IZ$8lWs)zA-Efm2svMD_ZhAYP$VmNj?|lkck+L1!eF_OW@jkcwr@$x~aN;OQ6L9+vnmdwR-4<Xbp1u>pH7?EQK7fvXylrp&b*Ff1v5k#P{S<ETMX&caLGbg=SJ5eOhwDiW9gq3L0%Z|<i_hpV93?E1uB`4z@m$e;rL9Oa2V@cgYT67aJ@9OZ+lX8@C2UbdXnjWZ+bjt5!~p)7+GaM`cS;_!Xzv_8QqG}Xff6{j9}$V{-dx&}D;JYiJp)gJMTL|CU;<eJ@+DsKs<j&o)EDcLp9Opp!mvnAjdXPsFT$|Lo4DeVlbznW*qPnbNUk-J1cr%^rim;XjRw<bTB9eL3FyC55xdwMl8&M`9r+vu)Z2Gj((Vz1Z;KavFTpTvo}H{aE+5qDG*aSl;JsY^VO^VQ>zwi}?9)RlT3PAv2#V(scC7~L)~oZaf6q%uTC-#qo};J>l?tT75F$h>NF-7PQ02+X{SaY-WC$4K*AOA&D#8OK;!PbC?FSs)K@-5i<l3rHC7#u->XdD4aEG1f_hs|RP;4kM#-_;jIJ!nkjFuQZk;^FZBR!JKngUhHgGst+0bt@~h!{tCCG>Nm;-ffIs>;+UjNKg)F1%ZD1xTdgc4JaANQeSXw{^dk;tbQfn%(B?vMB_G1tJc&m1nBf2^J<u96;fQJF}%60my@cV}Pl)Q(9eWR=6un^FxJaC#Sipc&hbQs2~ACp6-|0OY<zQs-^U1>ZlM|Kmx_qYHOv~DNMPdHNpgln>A=mwP_m=S->3|?-hf(`}6<*PjmKsH2rA`_HmeMYuMZql_T)=iG85BqUPk6Iz)wstl>H}T{^kPjjs~D4d1r~)0Edb4PY`FD&^Q<PTU(pb+8Z|F;)2CLckEJ1p^`vQ$r@mg+wp_sV>G;go6VCda3G^r7$G{q0kxAj!>%`IRJutJLGDbJOT`m2&ZhWx~h?D9UvYSh~SWDuT<4JQ`fDm)>2$m5KN%*L@7H-w>Cgrn2<o{iunnyaf1oR|9b=gW<(Gl_-xM7qVW~Z86S=Vtr}GD3LYF1asvb##Da;C>&?LNFjZAfz$u{CN`yo6`+=oGd*Jv$g9{=YoDSrKEkGn(|2;7*l1Ko?6O>5POluAs59)8r|7Y0itgy$4u}@6BYO=Gs)6%dNg;SjnRGcQHstK>{NygH?$;2ihz7saxyrJPuRN^eX^R+B8-nK+qXT+JtN?B<wb!T%juucyr7%`msoa&d}4@D)yFss<5XWg<umbX*$c$CD`Mh4@d8yXpurr%q|=U;3v4b-$Tx3I6jY%5A<^l4f;KfX+3v)YY!DVtpY?ZRM9dtyHO8Towb<8mCmkC-Q(T+~G_nG+l@#E;G*aI(<5M3Td3Ne84vQbvkk$7Loyk6@gb^`uPnotB$PX-C{h*24NGJN-uz2XZ`@r7^AQj2;CokgKqTQZD&J6-#sPkbIi3isA;gOF7~|C_mo2*OEk>DpmQeg{<)Su!U)A>6B-+IQQFVWXj%tUe#G6h^-2zDs?lY@y*kv)jt%Q-=Z^J$*^lu(KD-POh(Hx27X51<wYu7_-p-D3-6@5oZN}c8durXLW!@1FN&h$*_UTT`_^e*YRdb#!2eWtxP37Bsg+MD--^(u%8vt@y#E^gTq4>3@JV@kN1=a-(RmHs4_-TC&eI{JE`<!!%<a}0;i{UC*so<vEW)i*AK3Ml;ykkRXxVq32suxD=t(c*N$RF)C60?#*W4GFI<f4cmO<)5qISa9c|09w5#f6n7@hmY$GWThgR97{(j3-w#cy(I@>PhC(aGeL4(immZO%=*bY;tEI?n1g*lqBAFsZGK#M8=9Fbu=GWnZxq$qX&S&>|Q!INxf<Pg75Gp4K8Ryv>F2xUzi;kOU&;1q|!(jFg=LGEeX|RZW~KI+PRzpL`eR9Q`Caqmxm^+CY?E$>L%mwa<JlB7D{zP7{lzo*IJk!3bVHI>q%`w>LsNt2lXl**-c|kJ0lgf>U(wTUGrmqoSlgbZfziN^Oepb<IvLA8vW1m{3e;8UPQ9mk@L_w6EqFMG;ri!guSNCiT~{UDHU5<pN_Asn``ZuCNwCNG)LZf7hqk5u~V32))i8p;Oqo_-Aw57+)0U_xE>XQx=FR?}{s*@QmPmRF$Gw`NkpiES(S7QC_|ZU*`#4w0Au3p6wS&BrtRyG!_VWk7l4hO}FlIKwxS<JRWO5Q`34rHGSRT*&LKeJLk32$}XeE4I3LMpS*6xC|@%W`Ddq<oM&cera3jul1HB*sZ+uykpb#t?A`&6zE>qM`Ciw>w^=mQ(ZkimWE|A26qMHes=n1{XZZD9q_#OQ8yFT6?78o_hMr<igKb*}X|~#xSZ951(}<+?h`fxno)H^N#_J?xd5h_tb;^h5;{{T)digGSUW@B53(I4<=w#FiQ{O1BH%dlRF*zlhxX4SqMA)s?Z@bmKp>Rz1DLC%*PEq+9D3sPE>JI!DPbylSt*(4YglZs6?rSinj+vV1&BDfYTe$=c?M^jV&>OX4Ypt2?Rf;<NR4U>q@j^VGe6GSz2Pu!LSK%2e^&rf3MoUH9xo2n`v{cP(@RXVAA~>-bN;NUW^wD`Pm%%2_u~wgEm2iTnd10*ZT^n6mZ^YHzR&U`7Pg!TyeK<$|kE+$*if(75EYec>tX#-^#q%do44D!EqOe?)Ov<dj*RQz?0e=m_#`Qt7hw+|0M(1Dlu*=g})>%epuWma2m)<}P6KKEodGVXSc##Eydh-BG{A(a+cUm5OKI8yo9}PiJ!{#5u0;fA_QX<)W<|mIq6YMdI2}ecD6}=Gij>u`Cs;)mC64OHxX8}+JM(y8@kLay-YCY=Hs_G-6NYb~qc~BgY_V0kDbT<&8fW@V08#^_=fJi&--o~@_I!ur6&d!@|Gr?P>2P=HfsTplD3j-sP-ecH{B#nnak>!Z~;atVH;Om%ccmF><9c4S)yzHcOy48BolU(N=w3v0K*`9WuHItZ+!pF2{TA=H~*G^auh+tnt7p5_X=-}W0J<j6kERwUx@9r$I;&lboAf{=u)9G}yzBCR8%Yax$#9SHh%5ac8UQCGO5q#03ufVRyYL)7Y`5zdO!;l;oyY7NS40^Wd@STI45b4kmtR<cCBnSx-hD5DxgKD>lH9q2l!>OI*w4@u@L<|_+4(lH-A*EOpIz>{7^e9Eb$SIUcr#yY%wr$(4elc4VNFp)F%5_(^U2IURU01IAx-PcvtG9lOLU~;#avA7h7=~q1%Utnk7wkGQyCCOjiiBOvW|yqm^_}KAl&HJpB{>Ycu-357uGT6TR=Hy3YR^Mh<-#J21!l2p%ad=(TB|NS2niKlkPt;*55OdjmZ+ymxhQ>6<a4@l6tBLfhmg=0B-n}VGw^uCPS<rjP?J#VHV>(T&*i<5nl^%$mM`g%o$h!%S7U3-XlpO=iVu0cl#KqG4r?{x%Q>pmjS+i9>!h@@)1!5-bVeOxqz(g@_o&2`>y%g%Kmo%*04N}lN<|{^Kuwb<_#V_FOBM@|WTfCMi9=EuMi>|X5D)+W01yBGWa`Ccg4#kx*=3uJ0{u{PN}*=NSfsLa+L)n76&gt3)~OJdzw}F$$Bw&W33>iI?ed@W4XcGCO;^emtO>z{K>X1zxSZer2^?)iWcHOTu&1RW^-^(swv?)xW^ZRwIJbKM>0x&ehvWRsMMf<qUlzzS>}5lS6c~3q_*!xaFD0mP0UiR(Uq!)f3CmNy=J}wJK$_`d8q94w@Fe`DlB3{3;`uKHWMx57NhAb8!}Z=~=&qL%P*a_B=HqNREH$M+<w51&z);)ums4O2My2;4DkqnQN{dMYTayqOCju|F*+RY4c>fIRXT=bI5%-+fk$>XHR_pN%6fY8s9iXu8^uY~cv?0aMDF*R5=kMSR#A9{$%FcTVE$4MXD>gN88;q)DenN}Mln`hIPx3!Zw6}esjJ4^GtZa_XuwWQjKb)2yPl>y@!0kVe(H1XxyauvI#z9}!s?YS!F;2s@3w*YFAvN=?4?|fl^nBC!DA|s|!i^1HI>LNco1pX&8CnL348Gh=LjiH^KGLt50t*L$^|!L<oeUMB!9l29pw9}L+vJ%f?-mV3^B*AWE;rZc`hr#_*Clx8v({yVahw(VpUa!^3WrDJ>Gex;8`o9!Q(;&Aa!6i}CPv=}5qTrm4kO~~V!09{obTI<+^jH4ybFrCVn-rMZ^8XWQAAZR2>;RW(+u(}?LGHs0-Dbm7}fX`-DoM(DM^F0UVX>Hk|i|t*JOaHrpDg~QpxZkeL1a7Rb{bVDdO>*vOdqp>n|L{-ouW`N)GBAI01I>?BtBhy(E;wx+fmT-2nfvRD>YPfVDAXB>Fb{Wit~MV2{LCvZ9?ztw$sIEk}?8lD)myU(~OCgpC<8-ZtDtxKii;^S|=Cb+&3nrjH#%YJwr&9S4>e6p}OZ+{SBWGqf7%Q)_e=cF$s2ZfVPyEiXgn`h)cjZ{7nzytGuPK%%yi8;AWIhQr;KIts5_%rqeWikMX4izbAOr*GMmV6$~EuWeSxmqbS$INRKUtkbpB-(^1=@ye^sUSnO>PqCajA~XBS@J9JdpxjI%WE2lanSu;|#SQIbX0R&##d?j9$9+HG<^YUcjgWRVq|IIJT>|eQ*|SC)J>*(z`i)6fFcA71G_|w^2k*-3v0f~3nKK@@BXy1;uh&V6D?jzEar+e4Zc9kn8PbdWDi;656iwTI%4mf!J1Thb9A};#D%>hEkmLTw%X^@G)C+ecE(`mb=wj@I2H1)+7zT~BZ=3^g0BWOv)8XXE8T<$UCk5bnbALVPsg|$0=lRhRIgOAV&A-&?R-Gjft=G>uj|(iy^2k_eV=k)1W!WMWm+89pr64jVeBcRd0WD{F4*S7|*+}@P@*pjXpQ?*3=^d;rYf0<T1gezZ)$<w75YBuwI!_MdS9C{ESivu*8@3uM@wjYLAlW4=f!hg-K;4_8;z2L4f;}RJMHFnBaDj8@x}^!A`c?cPjx3%8CedFRMoT<Nz#>4X1}i%I5x_eiMMZ`HhY6+#)k$xC2jQH$Os!hJ><u7Q8JAR8zmZAu%xoT%z%=(OOPqgt7wRl%nr~Lq$kXT=yChIdM-N+TJ(gwgH)1)W0D=<X{qt-nnhxwtXXH5ZmBLESaPW|XyZUiN@ZC$1^$+mH@8TndvqtO0q^^7i&Bb9|qF5%|m>-4-iA={$z}EU;#pH)2c@TnNrJEt*Vl9I;T3{QDyecr{kF6yxIi~H@nwL%SOU{d1PHm~(@S21a<-y^dwP;9t@*_wk;pGG2R5YUdnpkzPa4&uQIez>oOW(bf(2_Q=l|4OAQl$9eUv^V6Whj2u#h-O?XcEyu6Avn=6Tb$iDx0GfcknATstBZv<^f~GG*Q|Hu2-3>&EE~gzQ(lM_(`y>3%T@14F2j`B6>!}pPtTY96-@g2z&;j;O)D@>p}lXM5rTjFx7MmITG#EAC!!WQGp{Oj<tS8EY--hAg&fQH(_yjD{lTbq@kB{81~$_J@i<VZw84r!q1y?%tFkg@R)Qs`jW=2CXIq2DV3I)*B1kXFh<-mv+7N4w%Yc+^4O;B^K-%eGzNAcfp^3CA}~K^B4|zU*iTrw*p_rKUOR*l8wMRb!)dDts4$5%?13%<l6K5;xC8JHYofZgOJ)x4eKXfMc%CX{2_14*7EUXH49_!yXSZtr;TJU0MNg-YR=hzWbob;e$ft|CAj24RW;JCM{3nkdcgr<H5=K40RF}p{CPRgMq8PgsEN$ZPX;?LAsMYT&%CmWGbU0H1X8jc+h*Y4X1$S<fAzi{K<N=8puZ434im?86Q=klc5;rU_3T<I+3I+gPu9WpcoHHrPO!9amEfkwF4FDSLwl-Dvm0Pl;dWW%8Sv@d(hcVk}oIz}fr>^Zy6rx*3-}O5L6#*un)rJPrOX9~EEBM2#1B;Sc@$S1K$jE`mIFP1nwxH}|$6k_PMXa)ZA2S6Wq%l)`FVm$@<2m&x7QU6gutKt?gYW$bkE$|`e}VtQfjTQ(R+c|MIA-7(rZaafwC%mY`C{g(Ihp7@nZhfx%y-&!35)p{XXz1`-O>VSJD3d!8eee$GDs2GD|W7X({&gNJR_qSSXSWWI$$8*zK#u-#fNve#a@_0NGf;&ND_5-IlTL4Enm<?*Jodf*hOKQA_51`5`j`M5zEGTY)c1Ujn{O&l~5^U)j0QG86;K03Wo@NP#<XU1m7DsYF*C=;)or7yg=_Fv^uH+13GJ!k38Vozp7Yp3jiT5!ABd;q(FPi-~Gc6kr~YGco3t|pjTdD{B|^e()FlqXE0m)#08aaIuXxFd*SVOSP<42p3`{{5S4|kp^d+=^*~>R>oCQi^><}+G77Hn{=F%s7qe~9u&MX4XXFV!pj~t#?rpl)=Lu*WIJ{-x(@jhapRx?hagDZ<UwioZ*|r}F<KN;lY5+bHZ<gTZh~ygdXI<3}=8%{Of(w;el$HZCqhgShLb08v5Z6*M{3RLgVpQ`tryj4Oi53$qHUNwWq_!Jdl3vbtxV4Mg5|4?`$V!D^DR1Th8@EjK-S*&4)-y>>e1yA9WvUyX2x|ZPp9W|{Txn&<e&rdxaVV9Q705i9_$SWTs@eKll?<$<i3en3k~-zDA2jMza5~;Ny0#WzF0~NLy;*<@eyG`|AgI~S4C0z-eOrw*0@NoASm^QVi(WR8ShuT0cK9xvbz4KS@)@!|0iK$=CI$r*qgsuGDB|o2g6!iQ-<zk;#Tpfgy$STd{E(6R%}_V5OEsSFy1<s-8TFC01^0}qAjw6m)98t*-N7EYvt5tYU)^$KAxDA42XGd+jht-lgBs`KL=HIYTNQ5NypEj(!(saQ;DZto>_{J^dec!6-AnO56APFCg>Txw^aVH(iQj!`_s0eWR!63tpdzFQS+^QMR}WukfY>nr^<2cg^hk4tYC5<4y3{qtz%ZlKl`>-Gr1Fm0CY@*D&X(c7k^q3#vVXx)TpUI+_K=QVvA1Mk-VMvH6qPOqwuyl3*Tk@r2Fj#Mr-QP&esBz&x$*%(iqv)!=ymFXifRdh21a@pKlWRN?5ixgwi|32`^s;O6vv;W-Z}s_PnQz@&9Q~}X3Ao>4)!-HFR$Or47>BzdfjLJxbpef;OPoahezH6A4Wv5jeF#w?d9%G%y+hB;U%zihkHj0l~K<ztj}fJz6B--dpRXszykLKs2ZS}FyA0O@bPpJ1=wb0bYsmexnjqg|1xjODI#d(hoI<BJZLmc>Cf+tk<W10SQ;{mI%%val}64|WY2>PCFi7Bkk)~CPc-KjlLW|19`@v7vy46@_;O3apl62IwlRl8RB~8;sk~Vr&85~_u%{x1jcd_)5w(~egVP=PkaJv_!!f_fua@@5nG!00R@kSqnb`T}Rp;tYW^|I6QzcTUYU}wP6E+IRR)UAeOU{cML&pCo{Iof-`;AiXH!Q?)5Wc&eN;_c#5C`Uj9wUf0b_rIa>?BTv!AZQf$VkYxzUKL|2b_6PK5Pl~MaMOA2V1Z32E`HQ!IdyV<JKVGZ|(+ii!N{>T~mq)h60s;{EH4hyZK{MPe?`iRQlp_r&bPzI#Z3z;L=%rZhr5$^gm&zNOS4aNS#|h2FIpMnM*hGIuwiHP-f|=ON(pAaF0JqKjB`s*k<JSI?P;jh8t+FY4`b7kmwJQVgC|jN=T&M+_C)$pG$@v$)H%NPBOzT-jL<pF0J$gpN{Pwkhb6#@a5eLCfZLz1-_uA4ggVBY+1Gu6%rp+)s@|iWjCOwjZ#^N_2`PNNE)6e4ZrB2P@Db<i(w9S+IeRL-lQC?emne{5DIv1Lj+w51Pfl1u#xa%k2Q1)v(vplnwXKrayLe3^Q!sfA~>0CtipJiH%(w+dq#OT@_94E%5$*K4l^3wTwWBz(}+rolY@mTofQrrW7&;%W!bwh=V)$St8+tvD2_?^Afg35l8c)c6q}U58Mk6N1|euH3wS?RD6jmG%)w@hC!{S8ZUkkA^{`tZes{;VjVcFEY0jj!iOl!6htOP9V6FdH5z2Sa&zG}cEuoxW@+yn36o%&PiS&BBG}T7H5xB{WvqX&+{Jg82z*znvCr5`+kzYhcueFb97Rn?|5YJTDz|otQ&YQj{EWHlRBCOquC_EV0iw%o$Xd55rPsKy|_#xFU%HL4-3XicWk1sM*0YqrHTgbMchG((#gh#(nJZSdJ3_u#_NMN|^b5C1-8H0=$`D!}V^`G{oKHO$Vbo+9vr@pwK61s)N$~jgOb0NhES@7l>OdGCQnV|*@Eb_}q44D5Ycp%ctrj^Vel&U{hF`5gp<FJ|otu()EKK&BvBa_xmx@Nn3YVI|859+f16tX6Iz7Z8>7TQXgfP}`G4LQXm{F|B-g~%0rB|w^_8|I`=?ErvLHxh}zkg8=PRTmwK6#+cybEYPqrbwv<)<d1jyW)Q$D0ZyWR{#NwS}F6v*3#nMF*(J3_++mK8Y2eW0IiA|%`jE{q=+}hiIOqRj9?-pcbXhH$N@<*tv=cs&f9a&l%ij<IC0*8HDpeeva_nd_!r30YpA{()m++43|);W@H~0hGLgGffElU<AW7fy&`VSseyjN%6@eVG#J<xYj>PxlI=%xRRo^5lw+ezc!L)!jyD5YPta;oix*t>&+hx>}qLK`Q9$jgR(s6amBbOzle7h<Uc#$k}KVqm{C%i<@mUaiv4ggs>ix5Z?{}+tmwkCal<1Vo<P&g;_VJmgtDikF|$3-lL{E`@>ag>WOkOKY=ylA8TP<v{sZ2xKSdxgCrtnB#JJj^&NO*Ni`^mUN_!k5-JV%316zNQ8<xUUij{bIyB-U7v+q3-Ao20%liQd@gITeXUo5^m-W7MJll;U@b#;qSoLD0FWy)2)t7y)Ng3bAYKa9WfJTN3H0xa&bn?h6U}pgDm}&P_Xn3lSX++{Oj>S(v$Oyc=S11Ad#C)iN;yirgzf&0`j5`4Jl2fyRw1v(SooN4}&-yTLbi(**0;HxZy{-9pm8vh#n-Yu}J#VFoKkJM2X+ntDGt%@a>Vad@M*UR03Db)}pg&JB3o&1)?B2DE6|)I+8YEZ8&0dt$HUuu}gt%lojBF3?FbUiOq(U)^~ycK|)Ap=8T6@Plm=PbrRzaGlA4Lf2^F?CLu>~$su;lR`<H*W$xrb>0OFJTD0~l<)-@(fV9et;&A{XI?5KK0S629+}JLanBh@CpS(Z#7EDJ`FnmOw0A{{0uE2>~@f02ThmvCNb%L=RU_6;<JOB`{?6g4y@5iqqI4p(eEePB$jJ*UD5U9Guh{$^8_)Dgp8dL5tptYH;UrsWfjb?+-Z^H}@67AsuU{?2=L?BTML<SWoRjF$ej{Kw!52tD{VH%C<9|rbnkdmoKV5S5D`DZBH5vXz==jFL)FfUE)+G$A!&L0l)gGFyVD}p#yd78Gua||5k!X6H<l*>lt%xZ(@9oD-Df@s5Xt{gFAUrvLrsnV)%U+-x`1N?25>i#>*O9lPGaa0raIy1xb0*R{-%<)QnZPR8yLMtr0f*0SABkarr3w;nPjGLZ59p}PF5WoqV0G<q<-M|qwe=hmLcOv*QHQOYwoQrS+2)F}=J>IE@_gz^;!>*@O(-p6h*JVS9GmFDRZlslL=296)=LrR;A^$yQiEvjfWEn$xc*x$NG7?LTc9|^V4`B9{CPVLz@f+?J{V4+;meC$zT;X{E3#jK;Ggvw+5geKSglR;#dMKfkBDv9RRt)H~>TwO?04M<t3Zej#g9yIF_yxx6MIo>Y4{W{!8>chHroU!@Dot}1gd99;Gusb<SCgKp6v~#VbH3F9aHenqu;$TM-1`=N*D+9CY;={b7zqd<R`eeiIPzVF2jq()GR?S{_I;~HVIG&`P5AY^BwkNyb9bPIHVZrp&SQ>DxIhQMZve<j;-F9^vA|;%xd0(+{*}ixb7+a!Kx1vJW2#xu;#731A&Em5lCtf1)-w5EEc~a`IQzJDJ}#Om4grSjN}R8foF_*IGv_R#Cf2Ln=I=6T5C+HOW_=*kwlawUL8KD-BGx^cC%_G=D+-O&#MSaaGlT*soB^f6Z9ffXmq>02KrCs_ZfLVSMq^)Mj5>bg<M+;68Iio;jBa~(#_K3BD6WZTSV>C2-sjXI(L0yJuZ)-g|D=X3=<}U2@2__(o}vj*0pzH>Z5cH2tVh|?deYyPFX`p@P0)agYY?ng9Bo2v|64a~8Jpj|tPv+!CU!ZS?oanL;i~&+F@4q{`8e$iJT^D(`Srb)fBaGMhSw!7K+Sx12#c`5P%KoJj)2N^II%Q;>(VIQJv^zPIr}BvJyHQb2I;VGWxrhUX45V&;U7nfgp10EZgmEaN7e7<J7)pA*DX8T3u4WQJ_8K-ViH{ahTd%DjLFcTJjgY_Us4QYXv__7_NFki|LiyxAGoq4tvw-jH9E}tWF7NefaRMDMg{#%iEq!<qIRDj#u+T3CUmod0NY@I5k`u@GKK77l>;Q>*iM<;K5A8mV|kU!9w-J<dkSVfY#U2?D)c2aBzGz>;Bg{F%6&3T+KEd_;=?LVT}eD)XY<9&PL;ZGAXO_RCce$1S{yphhyo=f4AdSA6Ml!Lwl2jWkW1~R%YlhivY~MH5U>|CKIPP}6dSA)8u6n~5IG=N|L)8iuEbH{F!&*Sf!(g(Ee7#e(sE%3uab2Dqr1>!^5$cfK@ri)T*q6gBkNUQ8HYowhmwPE+iD@DX$R~%LA@3_)BM>q2>lizu9scvGVBT(LdtdbN$(%(N|it`mvDv3TxUY9LvHVE9kv^BOQDWt0YuG|-NwF_OmIjVj|?D1{%)dZxebqTK|Iyyi2%sdio+_kJrlRhJY59WxL6~x)4_v(uv5L%0~)b_F~=MpsY^ZGVO<<sf*4;I<;{h=)uDA#&g6tpazdq?DOe(}XGI~zvl=A=iG`;VP$Ho8pLHGZsa4pGtR{pe^jsHcxEkqCERNT6$89hj>s1_zy78bmJv)<@0{SpmBAejWY8nWv!L^Zx{+=&@+z4iEYYck3$FH-8nl{4<QY6ig882kPp!yW3?exM-NN*l(Uy`~Kbc|-b$;N!uWEUqa+f9@gj2loywjkEsK7FPQU7+q>KeYlR63h3Xv0vGtB)&NjtTYp+wv?MihZh~hI27D}2U(7)DOSK!xv`jV>Bx!@40auKxAvI_GEOF)E_ogOsZWreXxwzMWNXyS226l`HwZO;XPL(71m1U6N~ouZBFh){9ECFQysl%lTjoW*9jj16a@3t6kk_94f8GZ_Ryu3TCQcC{T7x4iu5RDL*Y=a$<4XFrqOZ=nK!_Y2u{$Vil<Q;gFxvCv#uZ2Vio-V}72W+5(FHFm^Ztv(*j@%s;IHol2bG5pvjZdx%SI>7YKxd=-AuY44sU>2Y{Iwo<-2!59?4CGY6y`dsX`dzZ#d}wt3k|W^CnBNj#hjrAeD0kmtSj^9y*3zN{i@jOcI3YyB-G%U48xA?8^N!jBkr{&ly=HEV{a3D^bF&s&CdRK|z76a?>H1{@nSgaYH_B&(9^FJ8f?lXc8$n8q8h`yR=u*&dTdRBPq$+2z%-O62$MloCRE%GVTy7F09@Y&D_l$?#n8wlS{+BLyW{O7V^q*&Tp9<?LuDY4q`bp44b5cxBD#Mh9TDk%!BuRZhJy5wN)OYV-I=B&#~l{o<iX#cz}T*V2jG60}o2-*alibe7EE#W1S5G1t>i)@5a4gm-RK0!5$%EdNnvR2PlRPdT<$!6XAiN)2Td&_7+~0NtD2+xG~!oqxY|9hLT?7&y~nf5(s)wstx;XaYX@_D-)4b@o^xE%88-okUI^(%aZLD$;mT~wLG1IX-~1>#Ca{Q^IHe$jnEJYjMw{t081?(K2F$<amQx|6))_Dh$XSf<ap*cx4cBNH`;6AsLFW#TXV{j<Rg$&SK0|K7OacOO8^xS7{r@#S+w*;e)DDXmO=+km)}YzX^@VXMj7N_hg&Wm@Z?-oz>m?q;TZle11m6H1Hxq~@`1FroB0B2_!7hchs72$Jh=S@biRGM##8Yrd3U#z;+T9yD6)8+j~PR1f`Omosqf01n*>=p<{~(geIQgewzTwepP@#T_>cAj_zw&!T@qA5S#W~e2C7+z=%Wl2^k-X=F<lmKRr(T(^07m0p$Sa}dUHn0xb@UlshknnH6|n7q<8p?3d4meHIwpE8A}SR$MK*=H@Ol)+DB;TG#8Vr81RsUT=7(EQIKWrepAM^K}gXfohj2cn(&!f$)13S;xkdQXYDlvsx5_GLraNfL(ah@!{no74~1z_z@M+7Tj(4OEchh*DFl$qgS;+N9svRN9Eo~1tVjq>ug3E8c!2!N;SgL(&4GLsn!%;a_vGyoDP=6vW%XMFW51$ExU95uZW^*om-N15<zkbM_q@|8Ny4{r=Zni*kW+OIiqs~rYQezN>cp57`>+9?x7yLVmWE-BJJ)r%PwcKv&DS>CK6@X`YKhPqfJ`IUPBGxQhYa!1mB@U8tzg83{3Md3lUBM;$|Hd)#f-R|m;~>Kg&u|4-Mu`!_O#e77rF6fH1p*SB)p@1#)|5H&`l@L#%*^hd7zk{yA$Jd%A(3Nm<;BsJ0%H&QK2;zYW{5lY|v+S75R~{6vZI#32J?*IR6Uc&Y{D=^<PdT<NxdXF`4_dL=HOplPvEoy=46$J<f&20Xmq#97nwkvmsnxbCOydYxmt1lT!NTpyGq8L<$rc$wfuixv5WKXe{^=oeT5_#{sx0Ue~#@Md!v)fT+@t58V%AUP*tX)+wDIVW~+u$io<bQ*g%lPo-(g$g>gY;G_q)P*qb&2knMnamZu3H10%7c#CeM7xeD=-dEG}g_nzglX!$=_tERbzzX}))0NffPey~9dK=E3c8?qLRXq#3gZIvR@B`ckjHz;#>LT=&bZwwrW5nDD05>sus_#J8aTI6G;G?xp2>a1X#reZLj8<Ol;OTkbYJ}yepz3YSQ}B7k_I$rh5SD6Db)HWp=`4pP0R@~4NnZLr1;+AJ{|<|uFGfraWU=9Nc4V~-k*Bt4k2_{fkToOSeT-&2G4eMCJIe}6o}>b$2-b}WAV%Tu1aQN27iyl0)6}UuW9gH9R2-RhT!{x2B~&)D<n;n>yH2Nla)VI_i_BZ%mx?8ZUMan*dDmsx=mLI25@IQo#=<+WDbhaHUWzV0&{(k>&F{sQ4#SuNBSa7=+*;29y7fb$fNx|*FCwE(F`mxJG3`WQC{}1RS^m!<*xg2=2u*61L%Kz~8a<7EUNCg>VH1^cQb7Zy4~~T}-u32F$k74`#>U9ATj^SBxwqh`dSdd_gC;2)XZi99i0)>z7QgJy`!AWC+y(n7jNI@TzL04%O~7i?z*r0t#k0mAzr!U!5*~6}r1zsz<RZSJ2fCgS8~o5pQaPp|KqYpvN1`}HRKWYbSL9B@z}O5tv_wZ*3{jPuDi?2<iQ%3hj5;f-C|mzg#PoYJ4na?l5HcWyd$;UYJ#lwi!nqc?#JrJ@a&*5&LEQFkmzk^#^V`VcK3EDchiq|az+<!zBhH56S>@?~kidz`hlQX7t(2R0z433+T%NcPA~3Ao#sq7NvSgqM2;N-Nn>#L+Lc}x#XTHUr5l@(<1?0{{_siZ00H}Xg>t-&{dGv^v5f-h63uW{RS2mj1pMZImA>qDlOwASYf-bY097q1@$o3=C1HK&Kz%K7KWIwUBfGGk|Rl*4f3~?1V9g20c!=;-y%b6r?cSydpu$I=?%V)ds>O?<8LkcOqeN1VnnV<^sKx6Mk&L?imm_&rMI{;sFy+7v#_+`$Sh&HftyJdf3`F#*;SYq@gnv+N*)Xb-(d_-Q87br>~Y{uDmfkTwU>~KXl#3ta<*y}he*>L&sWH{gPpoL%YJd55zUO-+sja`76nKA?X(H6ym#l$~f$W(HoRB8r&p#C#BdbcfHT{nCWyr~X8f2^esupt|Y5YYRs6%ru1%>nt(wc4VpQ;C@CT<4ybu|%=2!mtaHYK=NimcmdIEwc0%LyoAsRplCg6Ir<53B$B9I;?q-oNsW(%D*)?TOfxZutw}t6p9r<ify5PSd5(qm8<fzx@mHrmiRCOx^E8=m6z;r46Q%%V3LWdfFAcl!$KNogcN@gQsI<Hm__F3eQJc4MVuu7ScO#u3QrV`pZ`awPNF#c(gMk2ER#_A6CIrF_(MlVg;<y@73f)6cm(9Eu%&1ELb(q^5)IrGY7w49UkEvZZnH8`q73byd=$Xdag>@bl_&fKR8a@Bh%*=&mAepEwmN^&1Jt-A=r-I{L!0`{w)ynS|3I}_3ArH|c2>SCZZRKH)(j9i$YIkT*&QaGGu;xvPvdfE4Gr}%pD}uMqqbCT$0i#8*zW9a$sg_Ymxyq{c(%_koTmpC^6==5opwHEwuVJao-q|TVwwkoMv9XPiDH#S@NfV}OO9c3`*k3{y-w#Z7tK8m2n+<W9SNYr#h8vJ$Q#5qG-~8909+9$9`*{(>%a)T7*i}3-*e^nPG&d=i`heC#D64XB0OqrXwGqOg-u`c;<6$1a=EASb_Hyd-tRmFX(;{~+f#DEw-((UHMdj&6b^NqQ|D7I5S}A!p#B1>1n*9rggU5>p}>={#L$7juq*2-vAk<#l2bf9LIYUQD_J<iWPx{zGM!EFpk}=V8h^wYH3Tfu3jzIyU}8^-BM1S&w>GHiKh28Jq&gWGOKpl_R~hEq18f#eNXE#WpD<H4u4x!Z4`=Z*LA~03jPwW$stmuPSD|Oc{iiY_Es4e`8rC_KN_x#9vDfl~6D7J$C&7Oo!%t#F8t6b+&@wk13R)R-IftA}>GLP+(*3Hb_w7ZuW)Z`)c_4xnYpo3TV+b#fk^3=)?Z!Ya$G7{8Z#>d|BbS7Zi&ntqOp~)5WSbQNkUF>6iEuW(b7@-wRy;9mxeoqL79AT=|6#$}w3D0#P|ek!4s2(K0->p3qi_24I~0zAAC0(xNVW#Hm+w!7SKuy*s%EAyJ~>3+4evV30tRFtrHZa>srT0JYeJD9aunO!*wKARK(8ePRcJ35Kvi<zb|f(yy_M~uwbsz&I6;NzV&b}HtcaXgF6=;@9A7dhHRO0p3V|AT_f;kDCZvxwI&H%vzil5DHP-Rf0GF_f)P3<17c>|{K|AHzr!gp0+icTKpRfBBcKRO1I&_ht{K{61ip}W`z<>b!f~lp{t88bbDUH_+2>@ac$so;+P<tmp+rmBG!K&1Mcyc7CHd{AM?K6Pa^)XU1IMZ@SmKd(_ZxDrpUn+MFm}V%vCE5D7-_W?j_~Be?I#5>tyoV5`?4TP#L6jX`!1xa9r8s32Te_ERBw%0(LI8cd_y@&YMLoYbj740flKAoEiqiudC;}Zb%WLrj6ZOBCH|yO4WObiNi1YHe6O5pWBzoKZf(QjGr(XkTzQ5CRGnAtlhB1bYI<XAD+>KJh1_TaAkK+pouSHe!&ix_Uchz**5ZhoRV+9~b&?U-rNxc{p+xH=^rWAj5sEWoSMaH;2&pXO<dQCI>iqQcz?1_`4N+EqY?4|6_NCVv(-Kh*sTnP#r9qolQuySJ7GS>+=!%D^fIOnP8fFZW*S;ypVPttD|BwGqJB|Gi=HJ(czYmA;uCmqeHQ7werrmKJA#RL{q%3Oiy)(&kmq*kYD!y|EEe5sgj*<o%&rDbmj>B(&qqj$UPIwX<W@}nyWg?R8Gvs>LGCe*b9tOMW$Apiuh@J%>&H?JD|-)NZyyaIuzouv&iVv3pg@Jgh0gQnId^z=#vFm9d=PZ!`-2f~p~9O1B$W|bIb@r@O-0SDg+HX7xd%v7&uynorjlgn&%r8ipAPNcfU>BL73LUlMy>PwQk#~X*FF$rvh2L$vI=a+ehVa^MkZOnd(=EH)`z}%Cs5ls8%^+^I!(dmREp1^tp;$lYIUSaLqN5~1n#7{$o_HHT|Z<E71L}4SzLvh_9)S&1o=V>*L=E2LxjOPT7+%G78GG#FZwE|NLJ0Y5|rFtHZP;^Ny+{0lTup0)K^SHZ&Wf%885SYl{6L%RHv)E_o0`&^a#X#HsD(8NPP+T_L<NELjE$2dfSK|HvnZ$M-CC6AnK(5PtQ#=+ZTr1xQI7P0*3JM$s8KcKs%B5n?0C;(>j0JS1DVydP!Mrv4r>An__>}Dl{}b#wF<11N%Zna#6mq(;FE@*OoD}EsNTd11RPMl?E|8m%znqP@bC<;>7WK+6spGo+j3FHYxU1Nra10-$G_3Rs>tz}D3sc5AC8dGjeDWm^L=>FsjRRw+r_VAzmR{=l(5_RQb|1~S91VbJ@@JX=4YN$)wM0lZhza}STg9}!pkhcZKGKoPoTO79uYR=oYO9t{<#;18(vVEe6i<MQ^+F<>WpqGI?2d>x92OC;gYuD)<)hKMnJNR=r;<Vs7-!jt+e5dCEjD6Nw2TnDIodq_X&AP5d3xD6!WA-l5jv-e$GbYY7%Fg^QJ65Kh)l2)<=ibJYp{Mh2at#LZrL4E)A3o0ctDYaRwJE)I)nSp^T|gPjaH-|S|M3px#6(1<+*~^ROqNE*)2`{%@HXKjL3x~@idACPSyi*>9J!l&aOt87eQJ<cEQ+QX{4GNBius%rn_rV)+R!6^w6+of0|2Sgyv8Rjp*<gBAsf*rgWT~@#g5W&|3JHW0)Rf-6@Bb?tDi}CAFZ5lE34TtQ~|H-*tvb8s9VofpPKRi?K6-poaVNz8{y*Ejdj=iDXa<a|EF@1y^=HF~gvD<@&M>4dUhBtG)tXU@vzn)&)xak#PB0hG_nP2K}Fw*FF&v^E<(hjn(;9=PAi7u502he|JX202tw?1oaUNlRXvXFxbW^CMv3kMsY#}cPLon3sG_$Ndr3Is|c)cC<X|Lg>WcrqXakx3xo)f0#F8yWI}R8nV}z(H2#g=lE|Sqnrd!lV#l+bGOlckaI0nC@k&ms`9AE|m)7Tib2cT~;q9&=c9WS~x}BO1=b^c(N^LW(Nhdwlx!Hq%>sS!;RVhHU+1ggBNNZsa&5cM$kv?oI5dmO2!ClZ{s6MAeYU3K~l8O&Iv-OrO@V<vVOdd%{eA^ycX9pd*fu6y0z;<CdtdHNg4V+PO7-A^I)+_St598w)h+-d+Cjx?kIU~oz0uy0H`Wj5|>Qz`emz{(<0ztxF6-6~${=El25pl{E0GSf8a9DWlVwB*vEb=&k@ej+r18L(%@>WKDW<luLBrohvpLnwH8QgWOOijucE(TSJDj@u`OMVWOp+<d;)2xqC>lXE=*N@N3-_E7xAx7StXm8w=8cfHW)Yw#8iwRcs4Fpk%k{z^wjy?wO@`6F=wT_O6b~=chqsr2SunZZfYHltfbHoE(3=_U`w`vK3j>R8UQwk{U45=?M)`C9i%;XSIj&=lVAakyiY4IpgVqy)<Wa{690~Gt9H2aFs{0e^amucZthRl(#P>RM+VW`e=q7u|{23O+FY#q#`3-6Tckq!WCXSve@PLS&j_i~$Be#Z<>67Vvye3U^I>(VWD1C03IKKMowS?#d^yls&L58&Z4m3}&Hc_)w@=@Yt2idux~OE(}+Qog2_@<im{??{5fQ}<M=lBXjIj2cVzm*r+=T8W`T77=A*IF%bu<{y?xwK=`Ou!-isWVpCx5H!x#QyOyN0~TfyHnRr$U}G9Gs5svgDk`QN5oVC}4%rFCoDsCAShNx$7lr=kDH??}k95xuYPCCe`~=-*AiTpY-LENf3Ef_K8zi_HGe8W?Xgwg~T&vc;f6CELfS$PdM<1G<wwL1^LY0sJ<{6_Gtxt1UHVUVZFc8NBZY{dOr3<J|mmD*9H7e%=0Zh7C(;GcFFQJW~hBuPtEKV>&Y>$%(EMa%j7x#708dFhyK^`K^G1#nfH#*KJ`Kq{BUsP-2>$r56<<TpVIiq3N=SvQXDDJhfPOs}(tnC3xC)In&qk6y$xgG>{mMWRV!K4T(FPeZOTLt2HCI!MkF-NaXsmdq#OJ(M=Jw!_1>#Fw0&ed^`eSvU=nO2E!Qx0lDOu!AC<G-jC9PMl0FYS^5*5qR*4cJ>IMiw%Kv9)s7P2F5Ju-UP5<)dp5!)_F0Ru$0jiRa&chH=maEK#`E6B`gYv+z{Xcd$ebl0q&;Zo)O{dXbCBWy?4#nvZ*Y-A;|USw|OVMVjE-O;~x=H)cuD+N>;js;J2ogj>bYMPq`>b`Cpu5VyDj6ui_+0ZJwDqEuJ;zZ6f83kleA2i{5*j`i%wUs&%_<oD?16%Ayl+@uY@?x7n#C$a~MALAn(o4h*lZ4?TahiH6;qYSPf0=N~RXjuZP_V)%8-~+kq1e1RfXYFo8ONt}wiqnQjBrYVfD644smJ~sK3IQ28c#p6ad1(X{%@YR?KtQ~|Dj(ShT+F9HMU-%Fel%i~*5l<!x#dnz&4#YWmST(K!<S@*I&B`(1wz4NFKG=CO>xB9u(7M8z3~fkc`9}I)(iLEsymR2I>ggWio|%GT*VC|q?QDqJ-|+&nshKDTv<6#KrTFW$2hC1l(5d+8SYpV-^AzwSi+2hc&KQ0X~=ggu+5kmh!Wriof1^icsbciABlgd<#^cV5`vZyi~?At>0SOpz0)e({=99}8`py)Q1{=?Mx)b|WhMb*L3T8)#l#OA_p*go<rqHj$kt>;GNKWlBM9Cvq)6O>#zaKRP|@K^Ueb<2G>RYF)oqC)S{87$ATlql%Z8)gH#e>VLU)+P0aPO9gGt<vM06^HBTjS9utN`a;(DE3hr*~1IB+UPLV{FDF=Pbj9P*hkZ`H;5?jF{8m9xVeus^Z`0)>zS(1eRW1k-?TB%RhO)PV`x^(-^{|3waN8LRsqkll($Q}rp4W8Jw}N)6&3qIEM+aT_q>Mv;-SHP}5^aUIOd0Gbxlh@l@=)t^74eM8*ucpN2tC&ZZNnaD7jbNpcmq0kS{voai`o+q%l=s#=Sa?wX?7=<J4_bS(ey<(L@W8mS*gw>%p4pdB)D?6qk_+YHnpN`#*8=aT1t07L$wf*1h&oup7X1o)1nS_8lfkQw;AI8MvO`BV1^_i27=F`Pdx%sz?Azwzv)rl=QW(s3R4pRaA9M%VQAW51WVN5#!?G35WWkw^3CHw_glFCp#4h175((yQs>D^m5`|bg>whkkg%eqxKPEy9Gf!Qdua*Cg43N__gbZwmlll3*?rwYduYbdMnj7T$+5n*2{K`SXc*nP*`-Q5!`NE@fppi3P0Enh9#KY4bM^QV2Cl%%|)qhL=->zA1%0YO}Nc*96fRdhXDs*u5e^`3Lgp?Hq&`rJzzhWIPZl@`I1D)`UZWMjkP7I^Ke^LI7Qbl9ZOxz>iy`pHaPDBtwrv35$dHK|iOA!Q$$ZbKrA%3e%j8-31POZU}6<j<+Ud}vd!E!@(QhI6V#bkH>pEg>mDMM6KJ1hR3<$@W-Hs2DCs$k^AyilZ4EO8=!COJTLj_MpItWrF75I|+D@7f<}Rlf&K%LRBc7&Sawsp_N%O`?*?BILA)ZC~{gQcwVIaV<lsA5?_40a0GMljj2tO%2O6<xl8Y^DWpuzKAX@?zg%9_7+WJ6uv<ZAr{uzrSulyiR7^!oRHKJ<Q?Wwhzy2`*=Z+l=8wDZjj|FU3+r2b`r9Mm2A5wX$aEM+Kj-g;KSU0!vRBLAhI{snJD`*fjF<w0^OW>$Ue{tZ9XA{%%q56Ew>rkn!*VV-T0Smo!7%2&!#i{39n4mS0g&r{B=#+*@`Vc_nQk|_dvyEE6O!o8+k8Eo~f+1|aem@cTdasOKqc9&2|6XeQR~-mR#>m^^J*|87@FdHb+?~sL2W0@d9q`oVOy%s+!xi|jvMLjR^HTcSL?E<wf0oA=k~fUpmntQFZ(=oSpw%FjkX*~2?N!eQ|HA#waAcVIh`#a@P`O3KAp|AySBJNkkdHti>$%TpT!0!{d*)vrO@MyaZLD2wFZ9dRHDi0(&=kw>=jg5vNTEzkQL&bcj$dBPcK=#ev5H>XUtZhSBLF<`JBlxITi>iYbvD(nk}#P2#<(r8jpAiApa+DjqFK1@QAvZ5=VA>h<oPJtuMMul$<o?If|+0N6$NnSH#W7p5=w;?M{|W0_Me4?obzp-m+%fZ5Vq_0OlIT#d9uL_w%6b<>qCp_LW=_cGuvfkTfai;s-M+KmOAN)ItXNj-5Hwgp>J9`vu`Y%z%Lxzt^%iS+R*Ik<P6S?h8MX$1nJk{#4pX7Qa^halcDRyUE8@+Mv>)=Y^tG7-}G?DQ2wJnKaoGPkWi(+aF!<F^*(sfWsZ3yzCmgP=cm!TiCtwgrfFp*Aqsh%n)T_QTGYF0j<l)`Zwgjs5zLG=TKw1RiE<;}5*YihxRwm$&WEUBQ5GZfZWj<*4T_0nZ--I-3;|Wj%pN_xxfDjOIzc%tERuO7ByLZjg(IP>`$GzG=hK11D*PgO!bHh9NXbd0eN}olv%lM)D1_8lGjtIkBe%gk07QX0Pq1;A%KVNDwpX=nkghoe@gEz{;$jLrkbw{36&u=(v>sa37(9RdF!w{5ZqjN)sUdiqxv$aMd}I&zjNB46*b!6k_v3n(zvgKCH{-z*9ylu1+<L<)PGEA*zPT=EC*31mM`H?$ezmeyAZVXfsYT|#MEiM%P}Oqy(Wvy}`{tsAjP-l-@uQFU=FF~3WEJoJM$J+#TpjsI`N~bm&n{d65WV<#Oiv-}&OWcE4bR?J^QMjvd@$}Nc%+u|!jo~v1sln6i<UO)BE`#x3Pr_Sn=7jb=B<%ps{?j=CZD8}DP$QZaG-C<#<ywt<#!%x>pOn_Vkb(S16PwkCOue>6-?_r*)RP5x!{dhcB@9`B-^Ag%&@~~&|s0GONZW|6D+{1Xw*}<(B?y{gi`goQH~6NDg_l0YWs-80RuWa2LMT^HWAudUEXFEV?HFYV0k{h1j^(W8iC{Ffp{Omx>2~n6#ErvXKLFE;n)dNB-=(Y3>vJ5m#I&y^~s8oOw6caT-l5XZtErIAW)*1Mtu%Ex`U4Gmk2b}$SHadCo8Di_4wt+nn@vU)cDng(*#JBc~!_sZ!(F?2pehs8C*gu{eG4h&t_x-JHi&gIem~gzCdB&vwZfrVv5@OK4x7CRX!kMs5hwgQz7pq@JciZyXt~Bs2THUFtU9Zvy<<>b_WSm#sbC#gg_1=jh4!Onybv%<b;PQbV?D6dNKq-s*kc5=6F7sD<<Y1+kVN8=AKp&8S%lXOv)4x3&oN!8SOjSOkWT?I;fy%fjx?pI?V!#&R{lOB^fc4six|!<bfFwP_H)C70M?JR$21u+^DEl9iXsJ5DCApK|ofbYTw013;@naw`sIF3GjWuL%F&acgkkjZS31nIX)cVUSo&O!kT>0+hUB`C1G<lhtzJ*t$n&F(I1etG_e)RkALU!*gZR?OwTRHPZ|=T!xVg#z;t@Lth0|+M5iZ{2aMu17_6+L493~fqzG9CZ^S)iiq@kPjN#<cih?5K8b%kQAi5b$zXTo+EX29HCn44=#L^&$Ci7%Jbwx4)gw;-Apf7i!tfzQ!p;ULovwu92TTF$Q_bPT+$7P(dui0Ou;26NN@ai?|0P+@-bsehJ(y|)lO((dw3>AGcFk8V!)FEFE0en002}q+jFGXK^E88HIi+9E;W^aA1u01K7>eOb-HHB0Ma(4c3H5X_Lgn+OUT!aG@mNz?Nm>QCa!*|e1uJJ4aU3Uv@AR$VgtOOAUsnhlJ5v2;@00ff1%j!b5>%r0*%nym|_aaJ2VmwQug*a3<2Mr!`8s>jw)3=p0Qkr98`=MU_q6S0yZS7G*q7MPxqeYbs$#3wwOp3DFP1Ew6N$0_YMCs=l8rqhqp&%PxnUP7rh=*{|r?l3VhrF`bb{fEns!kKQwGE*WC$dTsf;s?a9ps<2i!Po2AEZTe;uaf*q|c)RbSEsI8Y%`8N%a!<(V`IeW2Ca$pDtKOHGdqo+B{uDGWeocPX6{<U)(S{wS1}a4idDPV2KA!+}LD;-b_iNnJCP#DN=H}xc5A_EbpGQF2lv`nU`!<xrsRS31{n^n&0|^50T%nY^R5$4;l$@FIqYb6}U7!up$UE9&HDV3>gBd<wz$guuQ29*}JPn1TmYXXGb8~(xJy}fUcizl$4p7<;jQ!*x=%y(w}1g;9Oz?lmfE?9i9#*oucb+x6T(G5>PmFhQwz@;x=Hug9ielr3u{RhhLx&2c*}A+z2UTG3x=qWRNV31%?$Ebtshpnf0PZD4G|KhXTR_@iImxWbj$mhhhnk>Bzje-=^G-PPxAwFHnhyzqgj2oW8E@-+go2$jRGHxjAQaxvo8P!}NE_&H1*kUFBYFm31a^YA!qfvZp7OJji{v$;<u7&gtte(-U1iceQWZ+BN5GtPE4RyRmng?Cr9BbN0*Hc7Mx#Wro|_(uS;xkGqKZpS~lX%Gyf&Y`AilA!oV9kLk;td23lO>dc;m#~w*|BHjgt#6(1HGz0uGJcf?~qHZz_C9m2t??k0qs3t2n>uoHMl>r*ZHjL~kr{*;q{1_U4fDTZLAw5_FI5u)a5<q&Z8P15L1Rp~c6BCn+gg|v2Dyz3<-~G&riw*<{9uP!ysQ+{NzVouWrs~_=TJ?T(%5C+#x=#0R&j3LxA}gA1Y(dy4CzSC8)dHy2xN~lmL!ukyC<{@6LN?2?F|`z{8ZDi80R&ZslRU}QZjRc?HH(krSM%|BF;9zM^Px$$)>6w|sihjSiss{SY<y@Qd}uhBV^uXL{_$A7xOV5>w$2`+ahVxu8VATGH{NPkBi`=ZL#S(X%+|O2*1!<`j0KjPy8F&f^yVD%dp5tfI&S|CtKQMpu6bjJ?%!tTb|1RAF)q;F-EO=6ZqC_7RHo0$6XD3Wp-M#7k|c;iNHS9fWH;-%r53cXv}j0JEF7Af$Fh_YssKHx4+mx=6-pk6B<Y`-toH!GMk8y0odHX!&*bE0qn2+{KFU;jO~s~qX<{;vr*^}@(HQVahP7HX8_r1h7^&uInvkOl990dRq@cmfG))Rht%gI_QmQkfSy;?47SpsG`|!m@$_uqH3WK5Y(NUw7k}f=jCvhxQDJUv0OBbZ2sZncX^CGz5b9kC25oWnaBob1yd?p$tg@oV=33;5=$>EG%1Q1XP=&jWfp}}DxOHyE?rPk;|HE5R6fatIg7BaGU;Ru;`iUKba7zGTtJP3ydltd89azX-$LV={DGa`L1Kqe%VS{Ou$*Rgz{@?i}OC58P)pkPd3;0TDPq8H_(GfhevJT?zDt?NMsds8Y%DpO&S;8{U)LuND#VRt4|w1YtCp$_$~ukybpu7y+0W^9c$CzzXEvuSo(^Ys9ITy}=Oai6y*H+l1F+lS6-W^!wHGBTVga3b+_yP*LzO>RmS<&+-Y$luwFnci8&lu0c<TUmj-bf91SWychaU8jLtHj!_qqujhT(;qyxH=E{WG+-P>B6Y3UygAX#6MJWO+-9fKiYXoXA(tO*BIeb0%pK=YtK-HLP5q(avD4{*dRoo=#ovsKjE9T|MAfCZQ0QI$4}L<<(G@Lzn>I8^9*<|jgYijZ2fe6m`|R{=nF(4{OzfzbpnzbY;G1!wkgK3QYLN~dB`y@WAFy*VF@aIQfXBjuVxnU)A<^+Du$bsjBv3#Jj0FcGTr74%!cjd`K3YEXQ1M{wZWKerXN9DSP6mT{1td&R*;5FGHbVFmEPfITA4bNSSX}Ws4-W<|G9EBeNfhXyhyX3{r{GB@pwU|<2{a_Md>#Xf#(FIu(S(to-_)6#>ow59xIlNz*68S78zvPSmA$(){)U)~3}cwldTM1n9=p_-XLD@T!qI9-uvS!qhe9n3CPSl4Bwp2W^+<+<L}i|c)2O$R7FINvt}Lvmq_9Gg86gNhh0Nn1ksis4hzY+)(&NYt0FjYMfvopLJ|>@)3pIiZK?%khG2v)V-V;fpk&1<a!cqzX2#U!Tz*IDrn+B}Gg<=?*1<6E0$r3coW34a`4*(kq6c8Q=&%#i6AQr|$0pXHi7#<Af<V0c{8Uh^-N?sVo$jEvl80#^hWI&iZGWL4M_}Q-}Gi(^vo~5pC$ubwOvR#^vIhVIE-k|>f;2?QoKKy!Fb`Gdcq7u=$sqQeM;_#w)an>49YjGNAyoZ5Ek<VKv>_hrEd879+QVMaiur8#NlM{{NWHb^3g;awE8X7Bug)Ciok^qnoRUzO+O(3B+3aLJL9wZPXBqYy-B!sQJtTkG2pExBcO6q0JI4D}rRM~2{K`&p+)--LDqSR1gz$e17@hqolnw%}3x@8zRHdd$1GH@mq62c#33gn?tkOm40Kp>Gzjar_gUPfzqSV$AH0QvARc^`~{k;-la2BI(`3Zs{ikjqF&!GqXj`PTAyE*{Bgk-!2{3~->OWwl6PVJsdOA<YP~VfIiE8QDfLGJd)QGx|#D!e0xW=SfDx(Pa!Gm5H!23cO5u@lduK3G*OH_&B@?@!?u4q)aXxKqV<7n3YS{T2AqjOoYh40T01?S&gHPGdVz+hNC?5Og>&K+sLK#GmoJidkh)ru{V0AEM2H$o8lCPr`DvFM81`V=A7L$KkRfpT}#zvx9{>%6pD(2hLgHMS@kw1D9dE2Y=9q`4;J#?N(je>D1mxN{wV2sS?RK-l2=mlDZ+duDF!1DmIeuHIaqx_3&VeLD$7k~D;K)>+LgM0AxfB(^(;9HJ)J}BlAH5(-Q;D))t1<j-&ZbbL+ys0x{S=vdSzp$if+9rdpcxa$G)4r=#ROb4L{qnKiwv)H`b=?8rhv|?4CE96(747+t;pC=4W-<K9{@sZo_o-Z{1IB#(r<z{#`bQ`q}Mpo3A6TH+9bCZ2Ib6|Jx>SHoB@?ZCmSa)^_R^n|9;x;$t#%Tz0+g`|t1@72P`K{8#ke*IlQ*yZr9$E!CA**Y{oT`uk$KHgrelwsD;IW^+Vc%w(_2`kCC=k$LOp{)@W(_>S#bYGcD+#B`t7jhAbBCKh8NBMV-1LdZ>Bm%pvU_2qB$<we(cIUPHrYdT&2Pj|j;JKeSR_HVn(>FCWJa=-U>YyFPdp510@qI1r<^mnddvRiljh7Ma}ZJF6vek%Sas!Mdo)-Ol*rjB?2^Kl=Ms6{Gb|9H5^cF{Cd<Pq{vGe%q>bF=e)_bPV3dsa>M<(#{}Hm@$bb~7t)a&lvCYwTRNSKn84H&<Jkx1Ig58~W?2)6d7%#@u+Fz1wed%v453C;BAjdw4{CIYSuwjzn4Ay3kZpcIE1ZE*(i4V#D3ZrJH|qm(sTXRn`5wZ)0Tlo>at_Ez7BA%gWX$TwY$-F>5P(v9)aHlHq=~mcH(A+x@k*e)q~OyJduqT`*b|nwR*fv=!^Lj0gY%Kms#z7$6#uM<g<dG|i$oY<?62OHxTr!=nf(5*6b~2xKsWi~<N07y%j>O&AaW{<4+{cnqEK$lcW(zRYrY<=*gMVmyaeh<m;2V{hPV2hhN`09dv{0IRYx9HMncPl;73aF6l)hZF?5Egk*pU4U#}h+w#e{M9lr5ppE+3G@{8tMNMOnOnp+F5P~SHo1T>{y>0B)e!R#%Qg#ra=Q(*5GyxDqZru0^P>SejT#+aNuwvs-XV!I(TCTd?qR@9N6GQv8}kWia0H-nQtmmUpwA3{8NU}$M_?8Nm|j5w1XX~Ec)2}d?qopIaM{3rG&SQ$hD3OsW)c~JZ*`eulp+w~tyOP^0Ae0ojJ$x^t@=O#-Ix@9jAg_O$*8Q+#PRArW;ScuJ{oJD+s?FMSUV=a6z^)5lgB0NXNL&)b-EH2Kx6sz8Ud^1aW<RgG9ZVcsSe;u_clBN0GhS?imT3++|PC5)FAA?<7<u3RcZtVknsNomqWEpWaEPAkg>P{D(WYf0Oh*w04h&kyEkBM%V|P`H$k?#k*@ILaR!1KQe;Y`c<CQi>;lLc=Mkj=q-a3n|GnFdozeROffW+#$d@vM9tWuW?J%!@z~Qx|s@9A;J<&>zSM%VXE(VICxIB?6gAM2YgPuPK{qVH^qh(E1I7<-br`IMBNpE+syq*qXz&qwPDmf+W<x*DW7#f{MQKkP4Y4tBhpzNF0mHu+BUv)@|f8kC8SEjQpOO)T(pJ1-0Mc>r$McY|{>o$~5bMX~Z6&$l9gPb-<p}n5yz{fKaa!YtCV&PszbtO}^yH|Mc9?yI@*Qar2COF_?G1`i{NiFb_l4!FwG1+)?@@10Ha3U7Y`}!!5ZW-4-iX(RtWg=emsq9-X!S_=-+9aEaJ?zzHtZjY}44Ph7!c+(z<@hqJ-U&`9bp^0UB6Jp{q97n)T{jKqFb!&22Bm4z7-<Lw7lfH43R{pY%1ijiEe-2Uv?x)@!|G!N8O4bXOTh}sDvtpal}w-p)1Ra`o(>SoGwI=`T$)GlL+ld2)b#863Va!ni1R_H7@1F)2bl*MCJJCSmRx7FvP&xbM@wWx<_if5=B&mF?JHgly3peLP?f##vvz<GI_%ToP7j9zz2UA*jgyFIYXU!IYm`OK`ApO3t^000(!ydv2Va4eSUd4c>1T=WS#S=H1bsd0q&YaKh%!iN>!>xHOvY(Q!^2E;1aw~FtUQdB9<P>?uY6OORD6H<wwAUe0_*C;PzI6*-qG9%wnl5{2@q@hmi4+-<58ff-&)hx$&J;K8&+)h4u!|cw8QktI$DQnd_qSuvMEV!`iBj@Spi~hY)9Mw+)})COTsP+54&?;cVIc-$|R*^3ta_^sGP>^z$FOMuP;Ce-W%j^p2aafX!Gx5vXu4`>SKjFX|Gp>L>_rR_Ywp%inDM?SMd8K_EIhM^euyRl@UvbX8*2QDDGLS2sP@=gDVcLpYhw+tNuM-Y$b}9i$<gRyPm7-2$8t(c5zT??@J&J=BMN;LiaPn$m;QqEsvu^;Pa<s24IHC=0-gu0t6$tT*&lPFfaNMd`FLcE;Wbv&}aEl4R;Gc_Gdu+=xzKR_hCYFo5fHNiAyXqkNSjf<raB|jVrkKs2e3RUPN^%b)3V{4zJ8splEH{$}w_C;@G#L`~9f?LdICof6TmoW57yV3SekywX$~hd^fm}+)@@nl>pGc=BMcPkn2)JNd#|Z41jmiFkAnl47i6J+1{P;Y6nqwjCH51VF#A3Q%Wquf`l(n6=a=?%T$6KZ94uQ7tF6axiM~7-Yk*;*w|m%BGI5D=>Apu(om#e0wKf{=f97`(b+W9mTDFj4h4-IK*pp;5=!oNcgi4Q8GUf<PktSgas6P#e9v9<dyA+%GI6h#|8Z{rF?EImdN{oUAPnYu|Mo^%%ps2Dg=+Yp#ddF=ooB4W-s=K4t%p-g3<6nGx$8t%Npb@n0cBFYVV>omp$A?o)kXCqBn}$4uQkLR(L+eoN*#)3AjNJx%dERdszBT4GP+&}_;k;}gzPI-BRjORhrb-fmQ>)+cB~FXqho@*^UbshF=yCc*6;eDEO4kVVZQwP5FA>(uk%5ClfsZF!+Inqf&TNJD~Y}qQN)MaWjCQt&M+!=gacG<fjb2|(dR!|qiM}qMx0S`$zG~;J=|yw(nK698XH@3g+nrv26VAROz_S=WqF*Qjo{M;POxa|XN=XHuzY;e`n{&4;)oC=f2Wy%abWV39y!vatgQMrMmkhLgoV<Ij0hyfJUTi!6Ylu=hD79KRx?a`8<cCy332RUN{|l&sxHWCSyj7et{N<uYaORQ9+;z^E{!O(2GIn<6v0@TI@Z+Z!h}+%4*jrPWh^bIC1SxR$QLy=?&@!gxe@GER_5^gx{jB%jdLS^G;bg~kT)97OKZ>18l&He&1yUEhFdWJM9lv~J1Q|q$$2zjy%QU!cMAuGDEBVdf0VT*{}9)n&;Ep$adLVrRV$fcp$@Tx$@!~Dd~|DZ!SS^Ei7ZUbAmpn&{I|!0fkI%!*j#+5{owI7H>N=;XTN>b*^XqH?}l!6zESc9>IrhO;M7t_p=L|+#)$QvC}8{+sUNW_h1K0N;G5^YR7p9tplH;LR4$=S+W2xtbOqQ!YH1&I4*gd|5ZC}S41WXMZ^XiwwdR@?8KN_soEp3`Ub>7kTu5GG<JaW=CwH{qI`Zt$eic8&qOT1lze`>pzP!<8;W?=D#ShuS%^fW!Z9#r<NoMl{^*_F-U<1-zPPmv+xh~x{aw`A@f++CJZ?iW94<4qm&qt~#+NiN|o?K;Ow-8~fol|gz`lf*%w5v*P3x*KCcJ?rhznX1n+JT-gQI&0<7IIhcCxN~vY;&;36T_$cHRe^R!;w(n=T7f<h?ZKFjt^F>V>oq(i2}Kp@apiO&@u+4Yzf^rlm&i;f)}O=Q)?#d`xMC>cq4EV^aX=XOahk`<G3sW&)wXtx8KaG!WbP}US;Bc;@B^B;6E*a00W((GWGY6Lm+<Op0R9>qOslVKdBL6za%YhX||>w7!}A%v)3DRUtF5aPeN>tcw!;7i4o#Z*$z3I2phTf7A8m>&-k`FmVt3xcG^Jo-D8^Ik9C!b;3<(fpJQq^ZF75cY1X8Av}QhVYP$)KCZ>7P%gn%J27mVf6Znf8o1n}RgBwxA>8C_r(Xb>~sv#xkB!a0|qvc3Z6<C@fM9%lNjF`0yu3awYdC;(FySGh?6iy*1^wate9Sq9zD`KX!4MM<Dy=!T+zeh<wF3a{=N{=zG;8F%^aml`1JN&@_N*Hv+LJ@!}e#m2~S`VyNLEpS3Tde}XbqGzaha~KrS8-<E&0RUrDxfR{W4U7NQd8*wl5qk8sX}GVgC3aQ4O!O-89AH`%{`-ZR*GlFFLjTKi*6qg<OzSm=usIPA80j=C`?p^M<G*{o`u4_2!dGeP&A`~ela1Q>yRX!^3Qe~sVM@X!61ZGSOkuw3`gHGCly1OeVm_L3>K9!3ATe$pREDv)lqxoNgJzk8AaFV67zRNa>ke?+sM^NhD-9JzvYE)!^k}8?%HW8j98?ljn#14Ee&=4HRSO32Eh1+JpwL5ChEiT1-e4&I%7i9j|Ov)*c><1u}GF;`85!^pPwx};gGG0->FY_#@UMcLa+`!VNg&nA|sL^aUVcrMz+!pjz?(8*<|QiRK?whw_@A_iy8rE$q4FFr}=1|KLj^Ny3$@M?bM7~4aJNytmu>~`x<H=6tJxkjJ1rBW97prh26~{x$kyW=p3a=ZXIuH7{&^}H`0FSA=>%7^AChV&<pE@uuo$nH%||g)Eue`G|}Gx2c~Kpm117u^ClG{dk|xZlya58ZY(t>n3XXii0-yX`_e!Z{qeiG?mF*fW>(r65VtEryTbr<gB?HQ#bFk|Ng?s%3lMZ-ryyzHrO9PqO{*?~GP2t%!^kf4!!cwzgeu0`&j@rX!OI8^%_KRKQ^Z}SrzB)#Xylx=y^Oec((|XwL+h!`t01kN=gPywM^N^#pU*?OkO*ozSC~zM;KsRijNtB`L|fR>a3<Z5F$$7hspJ-lWl=R~U2jAzhWehL(egq?)HASH81X>GaJzr*TP^Q5L1Bae)$ob)z=6%p<*Iyx0t4N%fi9dp9lxjhrofm(JS!7Cb5RL4gc-|2mJ3998$!t?y$3lD2X6(sOM=l28b6h<v%_5~0}w~NzVrYGT8)Nq*_uvCoiS(YCp!Z9&;Y+fxV_qfiBUGTTei0hDh!&_K^5cd?^2{ok#Vj&^<&kq8=W3i@h0yZ2gKwFkBW7VKJj3CW@A9B?N+F84ZK3?v(IqNb_}qn9hZlQMD9bfF7`QYW}e7LD*f<AB_rW8sEC%Bmt1yd!@1O2p(J$TXGEo>@TOY$4j7bSW5ywVv`JkIjoGJs!ccQ3rmu+4N_nn^R+`3$gACm22Mn+;weq0dRKbAms?r*)Ng`AA2BqJDtxKa2$Wx%YocK}3mc%Wr7qaA>>;!@owA~r-SANT7*Xc!lD%J~nxd0)Zf@{pP>oCa<d*>Zy$Y{YCx76lGI|dm)(4nKj42nTD>P_ngbM~E;C}lG>xH-E_2az=x8Z(4eQ?XQ@TNn0k|Be<aVvCxS648iH%q;$ijIu$V)?w&9$iFh5^crq;Fl*Lggqh7*Frb>5$clBTXGG1BS)lnd6g@}}jJD#7u<}&u(Uz>>Df+}ntsOEs1<4%#BD6^`1p!_bUT9l1lEUM9m|TD}?xNT_k*d*|NfZG*|6BXkA{$e<5!sb>LlE=8Q+2X$TCaMN==VxuEMZ={#eq&AY=t}!WZ)jzmB#t)A>3k<Eh0PqPK6}}dIlVTSngx~<lwqbC-XbE0AQ?qb*DW;7(F^CIdX+nx9FlUn>kTCg?C^JG(MYbiV9Se(%n@=%zr<t-#UiW7=cIkLxuY}DppaE0*EYtr6^71uTOE^hK{RT3By<%C&WNjj1N3VncMD$$Fnpbmjk%KT?Mc8UKZVMw(orOyeBnfRomUYS#g3Z%vjERCR;lFR*T(xDjD{MU)pCcP3RuvM-GHU{l>WQoulYL?2Cg+^=H7UBMrqUwbe-MN@1t#a?n-C!6&l-5t;_{=1D?Ahz@&Qo^AJV6PfjR%=+hLqh)aEMLFgxiiAkh*vLXbNDj0flq+-j1d)sv(~=#OM5^0hr^hEyS<)`<8K{>mv`V*m@|VCsqG+QqLEdLX5JBg9`-5PzL|}6K#{Llk^Nh26`~1QI>Rg8k+MyBr(DBM?yCxiF)8x!BgPKbuUU)d71KefLVTo%BwYWjqv<9A5(You*>J-pfpYd}2OxA#N&}R)2oX{<-v~>>m6w+;1?8b%|`sW&jteQiBWi;!Z3d{e(wn{vYW*9g*gbVjZMZn0Nf7PRyu#CBBW0j^G&Xz}PfkOrp#Ms)5X<fVnGPf~ipNUP_#|<W6+{wuT3A7`#F2eRu6M*LH_-_c7cP7oX6>V>>E6U+z4VWT)aljW4`lANc1zID}A#x7~C3JjRLHlhcL20e+JA?P*4#0M7unXiG|0LtHVIYnblnS45fdhev8D@w))087vOp=69DIM=!LThqjKLV=xq+gHZg#J=a_)g;!_Gge1-%*aGoIIdI0mTGHB5;oiQb_5>s>;oPiY2RYv`=MDDS;rSkhdP&DUVMru(>LjdY?)|$#l1va6sV;>n#jWTz|iQnuw`WgH5BpLbyC&*Eko4%M{U~pC>sLVjf{btOSUK5eIX}kXcs2&_af8EuQ?Q-qUCHCcJ34r0%Ip>|lT*c$K4rC!>+kKM?3Kf}C_Yq?zgc;Fh+HUfk+*hZZWX%1+$a{E;L3@uaLdHb;qa!WgA94TJY)1>d&wCR@odR+fRecvYNt$Gl4_9)3$M(oC&Kz|0ZktSB^?hP&jjP+FRlHcy#+R-w#FaNtUdVzi>=8et}3>MQpZtsBD!y9fk`kfQ5=uQi7cR2LbsS=#C)M58$ll0hJS7d~dGcq$B~Ja)8bm1J)sP2G^XUb&3klBin+@;pLof`>%#{q15188fgwNj|_+mE@N=E+aO3waPVHZuurwe$b2b45g~)x6jO9G>Rn?gfCM-R~vmI-qsY`RypOBy5<z6L$;T}D4bCpHfM>ZSMJ)~Z+YWRp!caj_)qP$8#fp(#7Iwucqqoa!7Z#!=2R^2Pz=lpOdp~@kyTvN3J?m+dZhSP^=>%x=59F1+Xr0*Mmc{nG7TAnq$WMt&?K?TQ7qP+GNE%jC?Ly-D&ipFW;U<AF{*FzE0lf|Y+FnYY@Rq4X*IutI{!dqvlNnp^YVC%Xk_tj{wPeX^(;>{%*#Y;BC>*Gp>`VLIo47w=f#hUA9z>V(-y}-)!fhVUZXZcX+(<1y#SP){ij~BPf`3Ef3eYYDXwkbY*<&%UJQLb#sKp$ftGvPLm^e&xrP4(3QEnX7zPp<6`MutOj~Ro?2YePAe$3Vb=WW^(vkR^C~;9(WC;Z{Zo>~SaMv*)3A%=U#;|_9s~=ZM`wgRutNb#+lNM#0)#5O|F-?-uRM4TPp154~-i1u4z(`}?Cq$|gZ_Z+P^(X;Oa77Nm;}JltAUA>QvIN(WniKrP%mz-`^W8jZ7Ou5jI#q;_92WiBoiQbhJ+!7Nvt$d*!V)~QKa@QvL77_T0BxL1P)TQ$1#^?w6SceL9mm<Q`GE)A5_Cg}Ktsrq|M~!MX*0^moOtK|Gu?yZa#-Cb%-GK|UfPY{8J=Ce{}Zhn=&$FncuDIiu8_0eYhYnMArlw=Ovj261A9w>@CH_TUR`2HC9o|{`?CCb9|D$fVTCA>kz2u5c>GbDT3od}Ay|Xpv&|6HFBJd1uu$3}6$-J~uI8s)mcM05-?R&fZ14g1A~bWU^~W`Z0{nfYdZ0GQ9l1IH2vRH<Ji_Ga9MG1=ha#Ti+xHNEnJAk-gAt3dGa;lYP)G;eTcx3uGInFvGzf%;pWWAm3DD4Rj?jch7j+B`$f%@<Ri6RJo-mIRTAT`tYHkLOxA6}y>%y-YxJy@Lks<yEpc5sekiHiPmg`qr4KV#Q=4zbNRoQXYTEtk0e~#MNr-XExq9oG>{*$|Lu}~!R^&<5#DJwbengWb6+-#g_CFw=yFU^R<r$&q{jqO%@u?8wnL{2bGU}d7by-?OSZW#bDx^TzA0kwSmpN4}Xb-;ek3?&?0g77RU0sI?h9{NRJn#6OvuoIJBrxbp+BR%|o>-ca<Mn}sftGaXy%*siE&q4joT$n#81UAPcWspyZ5(62Ev2|QG4aL|dk(-mX;VnwGIOipE22_2y%%e>4^G}n+(ao35pIjQu>BMz7#xYat1jb!gJZwRJ!XRGLmeAE9W@}|1F{w_Vp-Dy_OJGuTl2cb`a}pEHEhk4y83j)fxjC4}ER@=V^hoISDob!ax4INdQC<BjOf(G)NLRovY3*AFTY2plFA+GWG3bCk-63O(Nr5UU<JN1)j?Zzh9c{-g%XwzFn@}VKrMqxH$sDiUBVFBH91)W_oZbv)thDv|qVNWb@c%w3U$)Xg&@pw9+o(29^?@QvlcUr=l&|(A9GsX4Co-38zL#ZP@3hP7F;=47bTZ+&(1x4w5xEbg$ET203U_Py+ct})mjxsfP&fjtF+PFN460#pR#2F?JbpgZW~cCgQ<~Y9-vw&jPJZKUwl2H-Z#kkk36m2Aj{LE(lT>Ck&@5#rLx_6(GMI3Q6Hws+F#-_+0`kDaYOheNi#qVaba4=NJMssM*wQrk=5nHlHX)+AU!^;@c9P;Nny@@@Z;xlUyNN)=Gkt=)Wg`<U!oBFX|2#oysIqvWD*2IOUQAcS7i)SmhKX-Nsj{oR^c|5J5X)!;6vABA0@l?wVp9}bBGB>Jb+0NeL?|Rv_UFYH)7<AL0+Sm*;B@!Z3Vw1r##XI{55We2aC&iF8<Fy%jn{Q8TrcNWX_WZO_yx_1I_Kxe((($Km4*<DF#F<MRt>xO>XF|flV-lYM}GpEB^$>}?72f3yMfQznT%r<Z_or2AHF6;B2RUqgI{C(#AK;;&m?<p^W0l@j+^|t&a>$5c1!?^%}NpvDZz|2cvLe4%J@PSJp>0%&hpO2P#ze%8zKN)dO^n{Qht<p{QD~O!6Z~4uKavh6a(RFdt91Zm{0<ZSqKS19lVMQe1oth55yui4MAUYgA#6F^#`wjL_&V>-@k`aC|zhYil_=KEb%1hY1`(E6t3i1&DBM<JoO$qF1T_rtBphrL2=*c;LzhI4dU+~r#h8Mg4#0pv7pfPN{(H5*HTRRjzf^K0V21ZyURk0@0#n@s)&I7X0EZ33DFM~c0Vyd74>X^%QPDnk?JkLt<11pcu<?tih5Y2p?iyEo&>?%3XOK@wf;G+&f;!HK{udh!1?AbUS^${CV3Sk538n3xUAC%MVlz|X{CMUyaWFXw1~pCe@K)UF}flAdQ=itp%hw#jEbNniU~2bd!8(>4ZoF|7w5*36cW57X09!Msrm#8eb{{S<cFk+iL|lxI_lAQ2YYZXxlD-lyBvN(YVltD8N2}y6Y1TB-X$5I-c&ZE;L-t=taJ41WzsT6Ldn5IgLqp^Qxj<55>61Jaa0BkbIf>bXAUL82|slPe*V?woO?4PmMG>S2@8=?!Xa(UT~lYbM<U`78h<rk2n11cN^L-3ou98=<Z5kJU0^Av*3B6ml)>iG@IsxtxL2uEdrhRm2q~^y7m~j@X%G?WhGAzpYmu~Te*%7*f6Aqp(yia`*QzTp>FntJWZSaA70S+9XiAWzIvo6s>D3$rsO0^p;MU*|S(8jz9t>JCUpG%wp2+~)NaX3ZQZXK*D1Fe_hxi=hgJI`FT;vtE62gpYhgZb5j#_6+<t<f~o8$G)KrH|mWFNZ75RoY1o|g#_30ZctxNh!qy7|*xA!9f3&J(!mF;bfz{er@zRfUGeh?`s0ozSX^Dami$ssI%TqJ|2Qcr_V*qpbdk(aqw>GV-CvLzE^KDl_oqEf72a;h`g-q7e{&(ih7Wl`+fZ(>zCQ{FNAjFY1eU79ECdmA;&XxeZ9&C{dgqE`N1Ox%FBpnF*Gyj}v*g#-SW-y?$p^HV_*C(@Jm@eOC(s2L-L|+5`l=n>!>ehP)%qdw&@nx!YR~M3^BWn=eM!vNSnrT;g-U4VZEk#OB2HH5g}<g$arRRBA$HcCckduLIp-<91VJ^uMg;7g#%88;iC_(1ulN<#zbC4E7ji6NLqoER4qC5ORJemiS0tfxqoLl?{=;i4xp5(A+SPZeo$7l5b@%ozwlAoQMT4WT2%0R_OwqayUbr*2vUk0KEM38~f`0tpo}hz=eN8O&n2x1sDm;3{V4l_y$qCty<sXOmqBQIG!3Et8>rb+Q%l&M;OXs<Y)^sq-ojEA^qXk5a$m@EjhrlmKAY$D0m~y*XQ$x$B(fbHE}-Erc@;s+Yx=mV~t@6gLJ$)s1-;fMev%L^~SRTPd75A9qf;#*b!dMFzHTtTXBm!CAEI{NtS*(-U=zH>~-nd>n}30RpFc(6bla(47YU|Vtl!EqN0NDzV~3?$3Tp);(SR2`}-YGFo&Hmj7*dHP;3rBM501kGg|eY)}}cP4fmi!=QNC!s#)hrEY1CAZL;%h)$mn`wT1Y0;!+72y9(XvdQo=a2iYogD>mjCTo4fAi=U6^tK)x0eLtmiIl&ME()@FI%LEC<Ff@w~&L}bka{j_cDnj3mR_KTC>4fAUAkoVbX!B<nxDG@7hxH;rcc^=9-P6}NcZZmF;Zl8Poy*h289p-K0Xl8w=Dt28SuXmWig6GP1V2Ldcg322gbCqJZc4%byA|;TZ)NKokZ=>0SjSuOYIie?YGS_}^!nb3eP<sicKF&6bI@bcODmve#^4}x{d4pdSAd4rB}ng$i^jz)eMROH?cAlAY?>H5djTqh(>kkdgtJe6C-@9)NQD)+QyJW=bS{>!d8k%3i&?K#Dje<Y^pYf1Cj#g{7L|>d$UsuU2N!H+21#EzO^n~<DsCiaWT#&kSBGu2`~>cCm*t$Dz4hqHKM?NQ{{I>*L+5lGCA4E(l)Tt*WUG*^FkcaBJ2wie?k@}Awpd5)wRQGfatt5w+!=zLa@ZJj2mp#A3ws3@%`OD8%(xDumEtdAZQbn0(&{rvtLEsv4{^m*UcHSz-%{bKvXlQXUbeJiD@o+s;Gc@dFlc1YQr()kCj&Y@m3$NeAv{T)CxSS@xx5e=X;l2OY1gzf>I`~G+tL-vi6s~Z<=6_~Or3!nbS=qZWVhHP=PrNXGLqe*oEiwb_aKAVI5X#FVtuBr^0OMId+TAZrmNhHY|L$g=<(1I6~c!m{fCiV0K|5MI%}5V5c`)zB@djp!xxpx6RvLCh%;irGi|3cVGKJCACCT9)g+?HA$GP_2OT8T{^4%a0*7?GX&#w{w27yyka)V2cXVdaj4W`mdE7OZKk5)M9Kn7G%a|nY`q&8D@2AFoc4Rjq%)ag*Yg&OfQLB#juH|(wa%_iipjtUW`=vMO;+0~FAR^;i$qro+P*g<<66v_&ZfnFxZNVXAM{ok^TsusTh22q5W9-DjU6*?Flpc>-Pnbtm^&6=Aq=}y)5~nA?D@@-6L+z4EXe&CIO{mmIO4ZQ|KhIIt3aT}P=IjB;XZj7N)h{T@MwiHODk-x?3S&_O04G9JDYny#ZoK6@on{;B)M#`@3CWl{sQ%A#Rw1h>v<E-B3!(q!T_t1eGBM6DF8<PJ2lV|;l3=)dAi+wsf||=r@k{~iQ^=&*aMARSi4jmew9QX6jRutcv4$gF&C$djX!!;}iyZH->7)Z8d}1>NXkz>ppWMjZL>HCGf;?5EMESDt*S)a<`&VFAUutMxyV3KF#${8jQL$aGMr0$gYB1~Bk9y>@g<#J54Xo_n;D7?s8s_k@O}}<Wm^}hj9zi{r3Z`@;hK8}vzi*FSYY$hLk_8KbUo-I|qU5J|_q=yWGyGP1BXrqa6S~cdzr#xnBy1^NTD%SKq(!QD2NCkTg_LFsGA|Lm<$4~sutlxCmm?lWrMli8P@WA4Bv%zJUDw+s{q$eDMamV_wRA}W+@JQaYYt{ypt7xDU-r75dkp#eehN+p9tC=3I<V9(<Hq^`5g9dGenrWhmq{!XY~^@hqxT9fQM{ld{>5%I<Jv6c2KE65gSMFVcTI+C$YU81dwposRG2H1$C|LxoFyt9SJquE1#}A*eJRyDr(-o_1^J4BS#>^JqkJg=+1O_}jghtEI@4!`bDJIX!J(+=h1sMp161hG88YKXBE>j06A*`Msn)G8_n~X1D^rcPn^6@LuQ+FBE8aiYM(s1utDqWv_hbq?GP|eJqJz}42=@g13XA==WUr`j4Xi1xDjb#wUknzBl@zcig2fLG(yULRae<Huu>NS(F`UXkWbcVa%F<z2x+t9dTCJcw#!DTS_0+#WHl-C@ruQfagvnEOgF~EIaY4t^kONT9x`~&c(~uwyHmV3BmxKoqp>cuwE7<MkBxfV0k)KRM-0_VQG(4M3+zD$i3Pp!yIYBHzAIpHFEc7KK8X;&$N702PR_~5!6TJ0*?_zI%W{1gUqX00KR$fx;Vyd6J0039tr<7TJu*Y}uQ;&S_aTtoqjbkWIRcreN*@;zQT`LpJ9zj%?Y`w^SwaMs>lKBqv3<jRKb%G-WYuD@1Gtwa6q{y^@=B`xKDU^F9>13#vx;}&j_ZPy=r@89;R{VsUJdwd-2owsh+Ekkpc$ul*9@3k{?0iDH6Z5v$XyT|#b;tKuSZ*$2Oq#3H%5X~&T)LXPUXlo1HD!4Z;+pRCm_-muq<8~xW9pT@cb<rb2rR=1y-&yLh>B4Bvaaedun4sFA@tIX`KD*4?`t7Gv^WT9p5z@)^hc-1ooX#pM)ay6d>DGf%k=r6XF}uSreqm*rZL$f!f%?P2Mxa%9}*C)5Y`A5jG@}AUF_3RTpD)h|22|02U>vw6DZ0=|87J_Kt8m&r1OJ>O0~Hz`0X|{FHM=KM<FNy_by)N165>DRG#a9ZmLrO2?n}I9@`a8KRQrpg7E~8q%EpBi)KZtMP$}Yy_6+p4s>XGGc+doVLjXiw))MT%UaRbpBs>!F<?d?bsDlmu|o_mxLD%KO-#$9pMIl~1oU$$t46BfTN!&}yR1lO=G*<qCQlrJ`VMR`hc{*#=4IRHh;c_zG`xMMMFGg6hXdnb+o+oV_lrq<L}TEj1seK~3}wH=30$yD=vbWvmkb_Fdxe#%KRgiz%_ynR2T!%WQbt&NgvFiN&bG<a<}Gcv;^irHk;8ZE8!94js&o1GB?k<F3F*3XXSaSJ<axe|QuBnVT_W;=#=HEzw}x-t!#*$3?2boUAb<u&2)}u{jn(h28gDq^L2<OBn*nw8uTPmLt0>AVo{S_R0GSEm%H8>dL`F2$Zx-NCh`)Odo3i>b;q7Q$1pSl9oJ8;W){)SY$UIwGpovch>7xVHX~dzdi(#Gm7p#%6Xo^$q448D^GnX`E_4%O{8&lSbeZkkXrr@&>0XCb2XrkeTs9qG9%Z2j|>{)@f4CvYZ;e?9>Q9eimOG%)5ImUqEJFqdl)FK+SKE=Ig5W3s<%|e6WWFJkH5~H!cu>6gGnij*Z(tL<P?6S(1eWa-<;Xw%!YK<C9lTg)p+zh5ywR$!4<r}}jLwIzDWjE&APgC-qCf-9B8)dvFts+g7ak=};sE~<)gK}pGNFyzd724aF0aUb*M^IEpDDo7RqY3glCWRB*=mKD>dudi0r92esHf<Cr?wYUk%DH3WOJ(z<Zrdpi2*v;&U(660=ZX(Ettu_D)}il5)$Z^+99l-g&~{z)4-g-MDS{@(eh;v3<I0EKc}I~HOAs*2DyEQ+hT&QrFNKUO{;tGw7G`#s3?9|UFbDe?ZWww9Q}WW5jI>wS1?M{A%7N;)2N&uAiUkCFh(p=ZIiOR1_I(<xlmts0^A0c;yPO@7&pgImqXN!PYeeOX-iSnsL~*g;Wc!>e0Y_r@{78bkFh*lc4#$iM>@&EAzwiSRE|=!`n%Bhwaqnf28n#V*3_+e!*p6A0^RGE}XL*)JNPP!oQh9ibAy`df{{ae3Nr16vumuR~tk}wxP*`qpa@7MDZhkxZWCHkYN_><Po6p_m->Ol1Z5g{i`sJl7->jA7C?;Wzzf?nPFr%7MF~iOMH2a+1`}ryC|B@qNvn${_l=UA&-Ko0}rXbO}AL4hC#m}(B$eQ-<imB_s0If1xfd80O@D7cDq;j@!-xh($x?PR$w5Mt$A&@H&pR+>JnJeVNHM$(j)4sk%Z39+hi*BPr1<sSB9}$WYg;BsXf}}ye#{qpTeLvepW!AT}{o)li{GDxkon2SchV;QvT)R~5%xa2h4bQ(S2xi^@q+2oglK55RN+TxIiM5VVw{b65n8BlPYWTZCTYxjUJ9me-p;r=PR7EfRgE!PyD~Q;y<Rc7OqQ)P*bKiH2jEM@k6>>AE8)u@0{P#xuUuBs?s2Nhd6y(`kb1;&7CTSoOpMF4b;=a+gBe<lS39o^UsQlZQlhD^lC|p5^HXaxE()DVBg{3m6e6gY5S&U<w{vT?}M7+el%7{XRbsc2~pj%rCA#N|1_Ug-`qtuT0(Y*U{*OMm&K{}=QyiBV69+CrtLC9dJcE2roZ0kS1i>*H9Eqda{_SDy*?x**UFG@jeZk3Abd6{Z}rs|8C_P>o7PdjNjv~q!`dthfWXY3JP4L#GBDZ`Lj+6D6#laLH|QdUJAaOh;vPI#upV^GV5NFX@xPecVi<?rj>ZghHU;W!B8I+rtRV;M#|w*E98UU;7BGlIK8(2_e-()Z9v_j1W&j=?guB%nG6T7$HNH+Pn&9gcvZKbj*>Y!Zdi&Uy_OYSbgm)G7g%?fJ_x8X$E`?>=10OoG}^LE^6B{@3_ZW6(xKffy7tt6C7#fz~FQK(SX}2u~KjH>=pRLLw%0#MFF$t7_kZqW-)pa}}~=*3H?2uOOhCc|G$<*qVNz$a3Nno>oV4Q%XDIF3Yt={c=G$j0ncOi|u_%OlyW<)v;&xXJ){P#B!9W<nY_zV|OY$Ayk7kEKbcb-Q?t114yFf+!TI+(`4eIM+~hMc)FuaoCw_qDXvdfRx8efQFm-9V{Tev4+0N5;eXr(@QGw9RPnGm#=ilpd7v|bLKzerw<AUbS&B*~xf_Je05U(*O2FVLnf*}qn(+LoirpQcZHb9<9qf#u1PJVRRn>|^yi|?TL+3OGmfVn>sNB8JL1aQ0HGMX0TGk9#93+loSRN`W#KnR>xz57zyn<i+f;W>06o|U_7DDJ%N+EMMmi)7#v83Hn43m`EW--LPzL_R=B7ir^Kd}8Tl4?slXMXti<9Z)jrD{Gn6o?UO%JxH3WipsHvfs~rdu+XOH*f8Knid;{o$JYjtDdCYBg~%(DbhCO?x7F#9Md8Fz%|MP+fBTJ^Cly4<tUI(O;thx0iL`PaP$6lY7rMu&F!G>l&OZ|7MeBeu@V;i4^I;y+dOWIBu(NXPE=U{cJ;^?Bhjr2=y#EGF~72@++~j=6*e?RMBE;}y4okiKU2}5fsN`F(-<~bLU!!nk4C!2OIulNF1apUHzz-W3@xe;|8X5vDDd|zKJY6ulWnT{MJuU5b_?XXA!|jbm9lxXphq@e<Jc#!)YF#w1EH0&2^AYB0)CMo5@9$&yysUq7P$c7OSuu@r^?us{H$=f40A9L)qT76C_@~LZ=JnR;O7uW+t8w&ZU`;}e7}MzD7kT@i2gSWW39nN3)(3cJ}qEqoKI|7j-~iR0-y3`@Y9j66@cf5RYwZ0#~NkRF$aU}$!MaQjHp`P>e%9n{)@>S=7tOxmo?Uzo&>}Rp&YqaR!kj*!X73VU`Y_aZN=heR>mZGvydN{uWOZIjBv^LIB`M`EpIZ|zy+AKiPR>tUHYs#M;zHM+5C_}28}3NJWiHD!1|@UaE8RZ7rFyL1WPN|q+QDRbK|D58p_>>olppw(s7;3*1j~=1=*p;bDHOyH-wzijBM;68l}s$ZseLIY{qBqqyW`qUcX<#Z-10B<P-1!oa;_eEge89za9`#y{eH~PgqM<G2!yQhoR4adUsNDdeB6@mJB6^*Xy<82)`Ft@~c<oj=~@z<_+69Z9<sY80s47bSb5FFXtfQRlu>O>hHOK(>G*UFK@7jXy<0e_=E+q3`FE$0j~9%f~A7uW>fFqJgf?^NLv@h@kq<<WoDjp4VKmo2v1`1m}SFPV!|;bS0Ah}J|Vg%AKS;kjurB{)dn{Aa2_Yi+&_5yT`SgKOLf&A`#Gu%8y*Axe#xG)FFzCWmxwn8l2G4d2pNUiX;P=!eUQAmp3}=HOSM;KPF1SD14S{>lPmJ3&yt}B)nNB}3-#|i*fuO?k`_5TTe?wcguzlfZ*%&ZSDbG6ED+DtN2^=$`3U~`Z~%^1Abu)!^x|i%;~O!ul?;6eWm9Grtyx&fdVp^T>d2iJSJCvJr1m~cz!KqGIY9<R7&<5b<H1kEU4>JjJvKyL$-z{l%F1th@Ra$gIHkOuB`Mz?)w(s1C<-LeQ|b~a-g-8Q(m>DusI*m^<q%qX?~9!ii%u9E`FpkeVQeSSEVdDvlH{CQ5OycONrA)Ce)V|2!E246Ib>uS4D(Uq_8jhLLjs-KL`&8nAtIe>^v5y53}Q<prRNuVs^7#76zfRpr4mpSdCpZkGFAfYrFHiqILVIlVN$c44BAK2o_h_#iOF4-f<n*5ymBU9CnuI7<s(?vI@DhGlX#Ay{yB_bgrfNKr=X`rr%_WBva;2e4lxW06~+VPM;5)y+D{EuDpWsKu|;Xhb?u1yg06rMU$e;ze%*2r@0CGDlzhyH1%4z(3W4X|C_OM3g|q_xlnNYyVMa?XtIeP6$m8qr0y>omrIT@+I3DI-vx6du4p+t{prYvQH`2k`{g#Yjps|oveE2u!$0G#VWYkiU!F(%Ht7r=a7x1~l-BPiiPC`}evkq8K_<X>};-HQLOL8}C(Bt93qD)Yrp@uVqsj+ZOc^A4stZRkk$0Bv$550y+o=tcuNT`Dm<TRaZ^iS&n+>?53=JZ;<QFSy-HZF6UOOcXX+uZ^N>mg=SH>#%KpUI7dE;YoPD5P#-Zs2NiIqp+a342`9-la69YmVDUBE<@Aa{ThwHy~wCoEp752cnZA?cBpFbFArs+MJ%j%@>bYq>kS7m=MEGHOx!xo3^e!F{F)=DodlNLxb2A)`RM7*4YNOQZx!x&yuL*?4}PG-d8m;n)sC@rF{!RZi0G(TXRknN^Ne_UoZBeaszGP+y#r7pABe|Qr%u-S{%wMtan$UNJ3RYsUXcqv`;67oD**2FeXO<tvcH!96`!#qXEgL)UAp4W;cxcSr5QCv~-!JV@niOdvNZkcP-?77_bWm2jN>r%PyVa5&<*m=1jPw>P7wsuDK_w|DjEc_i@|E(cBcX{AANV8g<DLmSn*%nBZ#r)LiEXc@vikAJ~frQ*Z>LDU{<pkq3wj{cOl-93K)C7o6%Bz;+aA%x{!ai8m@_omCp){2l-*PaSwLhWNO<RK$)AVq-wy=tIZR97|0V@hlnvPJcrpvtZkx0~&-Y_j$@UkV##B-3#>hU@7GE)&IQtLz_Iqn45Fn(!UD6h2sDO;}I=|0XtI!RAW3t^;Jsq((dsfzrhrGk)}j@+)bFqnfk)=;jzk}4rim~Vir2iu*kE2q_Vmc@*c%m_BT1zlOM;weP&GfX<kU%wDGL$`nhp|fY$}FV8=)e<x;IRx&=P7vF=u+-0=Bi54a9(5&^#$aO@Qvgtzz*-eJOs>nhE*I?yhOZPqQt3TRDgd_fh5YerpEcRWY%RMSQX(2DF!%Ft|$s_|!yq1-QD6@;C|jo)2;J7vuCC8B`I_`Si1*?j|91z-?e_ybj0$jXI(#v&87Yk{<J$bg83{`kSOzaSx&gJ<zftPr_~A%9$R18Cjbl`H0+g8QuPCbnsiOrF#XBgEgPB?V_1b{kjKXl@wLn&(et3Bgmeh>L1^2D~zx@Xcp}9aMyUDg&*6I))fK-cu)z+7LR~e1I8Wyp11oFH+QZ#RFI>{#<u%`Pb{FP{pjqd^lsrmcdw$*02WumZFwlJ<{25C*gv^xV!(D#(2(Hco8`9mFyw_&@?Jr@?9roQYFF-<!P#AOfWk)VI!?xxaj=*U_(*j5cmT2B91P_^5E3iI?DD$Cv{-27BquQ)EHJ=-mO7K$Gn^&hR1hWQi>L!Claao<P3bnXIx2BP%YIj(Xa~2tin=4iz&@gJ2oxwx@HqFcSF|uy^RRatI`DOd$US_BnsfJ$&^PDJK-_j5;ys`#6q_ht;=C4?Xee&5gh=Jhz?qHNdY=jqMPSNzb4FL#$?5xs9jfzEMV%S##VTwQGbg(tvvxODl-SGYFeWFV{Y-<Mjc$qKYSKRtAMv?xT;_^M}VF+eSmt%J0Qy)cpD{x@j!<a+xnnYxS1d42+wXcgn9oox&=m*6t0yvDCxG=gW@Cn8nFJc*u8IvJ1gSee^Lk%SF2Ybb69~Y{*&dtjch$P&JD}Ztt$$+#Wbj(bg?enk)p^yin{rxrTh@d)=qzkYGXSqR*`uBy*InGI+m1KGzZwf7eIv`vmLim&Y_1uZ^O4Z=ogZ453W0GU<{{{x&M_!cmej?Lt{#wr#gHr2vC50M_t#&2?h}|gTuan$8~XYQ4Jzk4=)55FN27SmVNSwXy3+m;xPWnWct$u094CnI4YUuKWS&P6*9r3Ia&YL;dbbWu-!E%YGZ#bY8I<PdvJXR%*5V*VftP45t~6>n&`_64e1Du$LV6uNMWQdm@?pc&Yr=M?u*Z;=fvqD+2H$4=u5Gu7%ESsyl`fa`fqxk(d#A6OWmAW!pbToLkVGw`7>6J;xXR!$J|i(5$=4?h*OUk=Xvu*-HA=tD?rW@ND9_;A}<X3qC#x6%nt|J1`d<N5)D`4{a<ZpqZ_D(AA~}nb^$fQ0i9KlAU0la{U8V{M9Ni8Pswt%ihT5$^$iDg16^rlKkLNHGA{)%Nvj^EWnSDI_cKabDqDHA3w5nR6}H};Y=RK_<g`3-#NOm8V8|5URMgYikSmo7;Daklbb%aQEo><7P*NligV)BC5utnk-XLeC9N5O+cJ~fopNR@w@P4d6h|}^_)Wyo}OV-O}_X{ZCTuOwWQyQqu;-qRHU>~r;_KH;`st-Uj5Bvz^zAucaMFckwx$^9!{R`H0BL9313TTbkv@PjKB&S7>(alEa`{VDK!T`CbLX9NqFBdgKLsn1a<d0D|MDHq{I`XN+v<evMVMe5kRdeGCpANRAl8_q8V;jr+taB2-s;guPyykXf=FygO2EVIRGYRI~i|u5OV}O?oy<;_5nCCLU#;|ECOB%*)S27LmMHmR8%f=6`L4?!DpuSW;B9KX^f@Fi+7!mmt`2T(mn1*XfM^9(as~|B2`6hDvE1FU6D{t+RC4VpJdc3j~n(+-ERub@5)-OwJSo5w+=v=3o(DCCe+_uH=U1Wjw;_ojhLaV%)ua5V$4oNg5cjkF^hjg^JX2EfD0rVcZEtsR4tGGf|otDK#L7h^kvvU{<cKGcJO%-hUgGG2emPm`{?Ioxs-#!vglT)TEJHppQQ@OIwu7$crDiY)<^~T8HUkOk)rq2-TLs8X_ZmH@F6Z@}e*U2L5YEg&or@OltN2zg=2cH&9s5|AX1xHmn`&yChi}riEJpm)!qn1-a|AM>~!NG*Y&UeKYe*S0s8(nW&LGj85k$+o_GHlEWWem>VEhj6ib?JX0V4pywvtX6uJ!vM^)>K;(9oXBM+sB*YD(WG<qC$^yd&ZmU@gh(4loUb_D@)+1Q^l2=R`%;qWEe01thHVtw`}=vd>xrjX{l@;#8ftx-ucV0cCp|Fu2N?SvLsjIg#A~Q_;j_LV5C;OcecVY`u)|fD0^<ozFCOI0K~~mBoqN^1Q8z{5M7uKQENFukF$!$hBM|#DN~Xum9`4D0RSKXaMc0G0m=cDIcM5&#hqD+a4}u0!C-6n{p3^R!&-f{QCE&)Y8ooZ=P(^b*Qo!oF}3P6vSSn$k<aZAZE?cUBsx;tM3nn8yx_VNmFVafGFRe#I8o%cNyajryH{&gr&@zk;YekOf;%6mCL-ngIeLURE7GMxtwoeq-om+zqcNUE<x|esA>E8isa)vfcC8@}aSy4V9%N~9Krf^8RW5slDk84ZNMaIitY=LKMbX(wNmq&Camp0Zi3n#X-mgmW)w;Sui~W)4n?HQ%XOECiS|JKqp2jkMqDr-SX*^EJA44QU;<Ac<>0a2C30d=LvFry;kLJ+v$c7X(io_m77A3vxW=}GN!=Y0*dekcRIh1qG_D(}r5oc_vZc3t+O;C9Ng9^Ud1~UmpMo5qlI*uBiDTMlc_C9uQbd_9OwnsiL3@iCp*ux7qGG?8MJ|;3LqdPE6MJlTCBO^m|F64EhqJ><9QRRD1_U!LC`tS!WMh+8Et4HVXQ!ESBa&vXRWEEk3e8~>-X{}iwi3gUZo5ge=KRSj(i1HZ|aX53n$|MO-4kW?}5t)UnN-yZ}e+{aBf*X>^sbt2DsR=z5nzfW-O4g@b{5%Z$gG5+nmWm(;o=L~EdAL$SW7?z#bsu)#i}N^GmMtPWGh@6`#Q!l-B_kZtJ*M8PW-ILAaUH6Z%rW15&vdTvw2%}_BmdEEX!(#ROhVGCm~|l%Bl1*G6%99%%tO+qY_l^J6E)7oJ#8FC49BY>wiQ9?=_SsD9yzOVY1|9nwVmb6`cq8ol?<n6IVP;CX9;Q0OY2#)vd+=uvQcBsL-ru5+Zo9>o3K<on;D6l^6^Mzr;vITC9Tbf!zooC^KM+K2s@2Qcs^$?wGheNwTmTFdW`kSiYksJW|=8%H4ap#mTzford03OUxwp~&?)Mx=VX~VbD|mfE9Az^NN_Z}OKq0STr6x)$*Ik!*zYoATGDlY<<(nQ<Yb<bnVO2YxRJRQn?@N|30*}WM$to~L~M#eBSNuwC!9@7ULoa>)J-8S{wvDVXi6j%p{j>w^|}KcMyK&14kU+}v=g<l;=<GQsI`xjq-3P$?64O?C9<Wch+-^X(JvDvNyW^oRLSwQ)2*}Uxx-N;ryPkMA#*7TR%Ruxjdh<<!}T&FbBitIlQF9$EZ(m8<BG^scA_^E))6$GCzTc{a|n{DeHitIxYl_!TIZoLL$9@T*KOPr7U6iL!TBmg^@9&pVwR*ME|1ixRHGI~joT5u!l|(cX;YQzl=*OzREX%mSg7Y@v^D%Vt43&31yxuq`cJ}&V;*JBCDt#W?1Z6HYDi3Vo~gSMx}5fhOj*Zv8a-Ib5?#U*nwe$dO`I+f+H32#(~IQP=zq>7x=A8(pyA3RJSRhnJWR1<`}|QwR3bV3WM&f&K8W=cl{G{nqLh@_lsO8^t#}j%HiRTN{CN7KSF|?O1g)Hk89#awQ?6nyxT?7Kc$-Gej8WDz!HM1+l_!&T2vU8CO<FT7vzL_)qt~hKOQZNb-y)36LY-+kb}6T7pvQ$3^|xfChDFw_xUn`hi%IXUE2_fid7_c2*E;@)Hj{Yt(~U&i;;Z*)nI%TZm7*#M8H#C)bXMKN%4%XnrY*kC|Gh|!Xd;SaAzhtl%y<mq>o4&u_|~&<DK;;$BsN`yBy9&{N*tfYFI~qlMogFGiN?ua{xGQaih^<n2~}!ZeY_U)sf65jiKNP@R=-sxG#2tk3u$Pde37Sh>a^0L6ZyYJKMZ|1Hv8(yn9s1)4vE-9<Oh+wY_D8PqTFcG5c+G}t1hYzhXEyogF|I_K%g5mysBw%2Er+OndU_S;e(2pYjG1j{6E4)_2&Z+h+-mw7%gKTfZ$Fz8fPfn2MSnFfrAPF*x<kd1^_tJLlY=~I!K^^KkNVx3TOcV0AgSv01iAbU;qSe7y<=Q@L&Q0DhMzOKtKZy8Q74*2{gA0(ib?w8pwcx0A4g6(kfzN2rv*q2oF%uKnN3LKn|7=Av7>S1~!mDBG7b%l`?|E2*jl@0R|Wh)nTO}7!g=%!b%8XffiEGK!FJy2%&)mP=Ejh2XQC?71V(j&_RF#R#<_6n(#sgHk6|p^6+;p3^o*JE|Q;(^>TxV9k;Q{y=mw3HclSTEk&1^a)gPfs+Y>nkO$hFUX9tLzO*W2;*e<C){vB2{9Asb;r*J9Og$B5lmV`}JoUjaRI(3^L|Ldv<30!{RYK(XDKf`rlXk1XAQR&_F+`VI%SU9mMU~tX9KTcbl!vU!=66u$;F-mwqIAX9#ud~5lY9-2A%vlbh%Gb5vBqJFzfUqX@~5R*)md+3ig1NoQLoc|A&r?ZX{s+06^aW(hh$+nmlYrK3eD|HohvytPIM`;)|iB%sC5%w=;koH(h{*u=0*s8c9B$VhQjVuBI%f6Dk*AsO1p(P<>`omvgudBlC<Gj<uG_EChlk|Cc5xY(5T9FtYXh%lBgGRqD_oRS4TERX#d-rrgD;kH2I_>lX}~fs9!=AN{faiv?wBnvzK;v>@^wU>=fdXN2dXev8YrGk8NH6B0)d^6J`Mn5{bfiFpea-bLIo|f=$xN3Pr=17!VQS;v5b^L;x@b004m)2mt|O0zVHn&S8nbp$HFLvIw#R+MB4f*U?hB&wJy}<L<E?k7)BOgLodvUZJARu<n?7`H|?G$I-<APuX!zHis|JaT4dm86Yx=d3<=}4+S^|#%MukVxzwblAZZfP^f`pHKiz0sy{$CUX}g^E2nY9><IxOZ&o{NN6CXnM$zXT5lQIwOCCGLTYFSei|?4nO9y%XHbQ@v(9NGkF0x2%-0@EH#ViGb+p5MB7zy8^RCI+(!VA&t8Zak%pf~3QlOuJly&gVEq`r8p76hgIr!O<lN#o(1Mc|(Ry@-Su#%PA7a&c)$uK`Z-xq6vSq!J#o*r)PHKey%D1vhIZiPsRT021X3!_@Zxgj!59T3*yui7<3;4%yafj?-EaHq@LoLPp@fFLZ>iIm=;opEI<4#OmR>ji({l&NLVH(TY?MMj=1Cv>@Js5Be@-R)^~pej9GdMGOp@IgT&+Cyw;1j`&Q>Lv>edle<{Nw1#{r<mYfXuC!98eOZ7T1v!7OPA)S=9$&t8e|@_C_1bXFN6O`~=sVjFaSa9VY#99m<eI!#aa{=|PAr^V<7Ir`KA!?xk#8Su1u7eYK(uMVXrj!N#vvzx9I0rxF)R}BEviQ9bie;v6fT#WKr*P9?mij)=Z^ZXBo*P_2wqm$D<6?`RpD5Dbk4euzS`Xp*zNlT3^_>Rxb{5Q?4CJpEvV~t016s*Mu!cRG1g>=;OjxH82crP|E43QDW?|u!;O}M8FtQUM<To%YUIj4Hc1=Q)wLEgboE6VsXJFZG}_9gRB?l|+8@X;&X$J?x-&^NOg27ZNO?0xma_6>aygYoe8=QpMBM}#k!y$qUAH*}f69>B8vf)&ww<Z*HH7yY(TXi5IesztYKXMxC&o43B8311%Ek8lv02U3JWI4GK3`O$plfzNu#$S-NB3es%uFpWkWnVHdegD!VI-JSwa)+ZHhjq<)P@#5`~XfLj)%+(7B;2wKGL7of^GoT=|+N@tdoGKIMDmGcMzq=QZb^OAd9&eS^C|PnI|ykqU9QP_sW`XNM&iB5h%8mO^;GMk%#SPMTbzE??NgG-W4K@WkNPGbRei2#MK-+8r0VcW;Qa6w(vL8=2?!kyaM#>U*R;SD!dSCRGMBj!83Wj@-msz1pe+PxN6O4yBZm2XH09HDxT(nXC*&8dKaNHcKUEkp$JkW%gn+B%|v1vtrl-T7j!?gkjQy=k!VqtE`o&+c0^K05`fK4xyL7X>15%JXLx_@J30Wh+b+EYqHwG9uX>G>q35mF2eZtFj-1VdxXS02F#FOAt+LbvC>gJh-;sh%j*_UHDh${3(rMKUthV8{J=Y!7no0oJLeAN$B1QWyMh_-+wCd|mFa2gK^zHCz>!!fNemyxn2)P4>oZ`(<YXHvOEnKa{mcxAG-!j?HW%Tice-f!rV&*-GUtl5B)vlv?9hVIw?Y{GB8PANyto;;&bVne+J~Tw7^Hx#O9e=f<oIgM<b4JLI<9ZnSzm^69V{P0~yNQa$7xI!`F)PFUTc%mkR%pOLaZ~vNPzpAvu$HP=JXu-<mI=aDiHHc7SmsdZ!eOGn`gw;<9__WhB5vdlBvA^+RxuL$>Ttf#PPMj14>JpQy=tAUj~zD2k8%9!Z?{gD%s}n6H^n^2#Fp1yzfyBCdwq`kh)bmic?idK&(ySa;~fv(Y;3uGjs}+#gJ0)I6eM|3C=C!@FDg(VeUt#0AqCcpd>s!emPc*^e((wOFAM!u08a|gx|0(#?0RMHN+o2d9{e-6?-W4EiOGfKv^vx^s}3D+#bcoZ5}D^Y%<!ywxRTi9G!<YFk09~^MnK>PTAGE@qFP<;Fe_pw+4wvBwD8GXgzjBBL^LEac$Q$WoyrZpl0-Y*#N*Akqvmb-it%sP&mEcD)1g8D0nO=Bjs?q0MW2E-Z};pl_WLXrH+g#TW0?MDF~pI!stM^}@R_6xl#c^sLw(twL$7)_D~#PSFjkgHw3lBxTmaL_Y?fpnaI!yFv+Xet$vdXlPF~%5ga&UQ_d#V-T_@*_wMvk*janN6;~&zGMCoY#)G`ZmS3`ulo2KdWa`h53=ia`t7pYxZ2s*?4ohUT`rK`b}ig4Z!B=H`UKE;1@PS9X9f9%gDUeHQwD-Op6z^*?p{y+Vke1BgWSfFpiw6^~VUmDI4)MM?*`izkBNpYGhWLM4$xQB5%m|9UO5w#kAt64x~fKmfF`FSfL890BF-EDe9Y|Wh>YXOAzZj(&ncRjuRRHIgMwgAH!Q79BjIz4P$=xi~hhYoz0ePd~Sp-Br@hNlq#Z~c$NS1mcgxL$tl6=k?SkI~h$#tbL~t(#=QpNzRtxniA)9|GMS_H|Yp&A>&V^NATS(`!msFKNH=%yHvS5pcJ!OZ|2zzc79YETAHq+D7ndQFm@*!W(l0z`bkSe((-*=gR=e769sUH4R<}XLd$f_;CpC-P60*WZWK>T74{D<M49Sj^D__8CfSM!KUV@VdE7*j=6UB^YBdk5Haq~Y0@3Q_Ih7h547v!HzOjhRJ+A+@4$VwdHkRKpX@vQT*^JB%e?M*`Ik(HL|Lv^*mabdBZG{h@RyD1Rc}WqSO<!anFLut64VES{@ya+?Kep;qbQZbz30-uxjbDBnx&VSJE2tT3=(x;OJd5|nts^=7@RMOHlEr_OPbX2_4cFXvsI83<1bb{QUTSJ$tc_z;ZN7`oi#UQKewS`wzr(K9w5n*B@O8UtP{L>(FS>~K`u?g%;mzoW<=p;{ut`*crtd+<k%%d0cU%Fi1>b-@=l2aw(`om<vW+BzUV&a_bEU-3azXBsV9_7yOYk%A{XSr3&bnKjKm*cDA|~FE<fri5Xd+OHs;~D;xj)0>I+EmK^bB;o5w$aFpcp`3Wq00pajI2`^vfgljRszu#-I9EtWELt@5_*kWNqw;_JY3u0+-hwbbXrmjDjK`vu@dUSCkI{6hrvWIUqevcZK(hX`!KM%Z%g<!7#u&4Mjws(NUGEZ@HsBs5`ZvY>5rWVkZi6=<e~)qCcV4Z_+G$68?VHeMqJ*W^4*_>T#Du*kDm*a@2{co1C<*8s5&?y2`PFSZx09o+O&BcH3?^(kg{LL|p5y8(k>Ju8Qfk+=f$3hK(m95HP!1;mLGWHFnuR$RZ&elchNv}98sT>+dZM|w^PXbHZSwXd-^NJtPelF1qd)Zivt<m7<v9|kqU*-TJtki~Z2NE{6-ylh~zD9UOyHcE^wEr4g9tl|}=v7jdUh^C>^X+&t>-bWpFhUam#{kQ~4g=P=e>u#O<>;eY>E9|*-c&Q&{T*-{K=g8qCLHk&|5UUB<#V42$UJ<m-Gf(#a{YBiCz33zzF~}koB+rST9v8XSJO60gLqx>RolU1$=xliM&+uRcHG!7RCEFt=%p+r;CRo2O0P<LylKK4BQTWGF^Ul0y4tp&4ZFbWXplXz0O$xRiIl;`PR4KFwg)dRB6o+>km)Bs2Y4N!Dq}!dr`{rY0z8q!%tfq?12VLC&*{#e31!r=dW>GrXkg2BmgJqg=LYb`m3#Me&YPKC7(I`+YQ|qrW@-3i1M$MH{hGT=);VPd;7S^J=`9GXy#uEQsI(hxV0!TMup4sOsdkRC1f~4h6?nJcPGHO%RsKz-40HY||rQP8NRmCHqn)_~g=HTcP<7ikG3$6}h`WO)5X3lHP;|~%7lhd5MP*dtN2RQc}J27S-Gj*}YUZSVAFtD;aCvx+ffY<8TshzD5?_a)vR<Kf|2sd9~(=t9X2rLJw@&;f=JEl#_y-s!Qx{96qy!x7c?Q4<PJb|EY*eEMF)xn5%?$TU2MT%=w!@*9=;KUE?L93mE<41CX6*F4Q!^H2lAE_3v2C!w@<uM7^W|Nb*&-SyQd1OKsKbsuhP>kbcRo~kPDi`{!<{AJJsyU%#TUcHN=3NEjMD}R8@Cn6DIrY*rq23?a$o%Tzub7kQ(z2Iea?{xWu?HPj2y#_ptlfri)W%b88((PTvRvDRTBXcnNcqfu+7U>4P1{Z&OA!yvIR_zgV`{Hek}7|cX(e+2nWWat5_5s=oToBl@yLsHsw2NLE^ZO6q{2kB20+$^fF@&>OF*VuCwrHYUD}n_E7V&Le^E(Kh$}j&fL!f7I?3)X_f>OxF0xIQF=uHZR5&d~r$b$)_|>vSqZX)yJW`;E9f*ja;}ez@3EdMwy^>Yu5)<g`-=k?3d-C65tm(>GWEx}e?1W`rMiXW$RSL<<AV)37cD?Vk`Ba^v&-s|u`~!b>)*O7~N0T-#<0*C)g@~}`BS$?y(?c&;C}QPhOIFs^V%3JO#B_M4UKm}X;+ly3my!JkTN}hSG<7|`yEz+ZlU|Dwywn<#k%y4KIGN2z|4!6*nr!S}{sfk@cog6^8FF1{E6WLz-7>ir(TWqm!r4JqAg#puT4vwGFt|LD(%MZJt1n`<!w=%1Gc0;ZZhaj9VcA78w9c@_03;?0Ws_t1RgKj^1{nXH)|G@UaXvE|qJ6p3IA@Ym)F{}Xy)U8Ru5JADUJ;@lM~F>4uX}opWy~M)-r(<-{D?3K6ar4Cu7yTUYbYijt5h8JDQ>JSt7LfZd<<m)x_Us|p>nKFqAm#jeIWB{We>Wyst)ieK4mA6gYjZ_+1#E6nl{N(2RZxzw=n$6?r1GHw?`-lX#@j|0Tx!MF_bjrLMzL0wfku&#`QZ_F5Cb>4ZBD#@OUAQuO0WpyVC$~)stE{5hNaY<?wIOi`<?o<1EjWB>mg1C+xuP3l-&1D}dsYZ)+{al<am(%d+uo1lw%ipu~g(srkqIKgt$k@Db*%%Un=1Cf|OG5*2s^5!t`P)&|bGALShrgtHG=&l^sKX{U{E`VG7dfEC0myXaGd`Vwl8)o55e@~i_?0+;o*VtDvN?ya5mkphw&WY0epVNLio<%<2o1{At6-y!LHo1n8ZuMqc`0mwdFmbE;Ul?7f&wNI6+6<cQBJNz7oH!ifhnz7W&{7=m+TmYX1o64j{%^VF};sofPHyl5dU41`JF?83NgHI-ayk962$K;@<e5(r3m@oj<CQmWW$1^;b$MEMxzyHZ@dNLL!@EZDPxzmp{q}6)2kEnIH+)4z3)H=makG-(;&-Xg}|Ah5L>q(9M=3Yq=_~B69aZW<>@6k5*(uWpx+mJJPx?k+Afo2#rl^#-Wr$UP+90Ik?`m*WuqdX(nMFaPpK7=e}>Bap=If~y6pR^u`*!))D=eyl@4c~J3gDs(Z=P?i_JNoVzo2e_l(mWOO{%(I3<4DwoZ!^w(w1;HbjEDm<3lyEPG%!P!@4Fi10T=(6Dzvh$)>`eof`_fb&Ni}=!CDRKlW)MEt{D|5OshZK_OIoJ<Ic(B2ePK!f-xs<1a^+_&c}#dL;qKT6|`yh!>4A)_?<vMxJTt7m<qpW420epD(`Jfu>$|QxX;C(<3w?ytfb3dyYWxkh@k#21|Tcvz9qWHZMI2xdt2e@R10(;|DxMOyv@cyqP$lPi}Ms0(SM%7+fOl)OrnVSlSrgL0z&cXk>dd;nACai(&bP%``s!)YiD@2MpadQw_G|ZV+JW-O7vI@C2MbMSK3JR|05BuOg@<c2K`oypE?AR1wD6s3b1}vJZI&tPVH+_ZbU$+wu7l`g3F)({NJylxMM^Bj}`a;G_MU_)nzdOJnR>p`!~sa<(U4pKi1*TYb_ZXI4VdoE<XV%Pb7!-EU2GfxV#6-XtG|p2V570L)+i`=t|4tToMgusuti}7m4o9bREyAYkq(Pz<lK6FGAE+b4{22B{t>;aUa?7lf!5=@TCESnR#=G6-Q8f>H!>9TWmuvr)&t*u!401Sf(3bB5f*j+yUg!EhUN|%}$!d)iV!Bee^<gsNYh8JO8OcrPcLEK$;J=r!YSwvmZW8QLn0Ap%}6}&sj8}iT)6Gf&4)r0=n&F4)A&U*w;$(y<nf#gc;`HS{lbF_C{G7PM;jM6BPrzwBUFv0W#=jC++^d6y{B7tKAYJkT+Ih4=NexSV7igq-$(x9vm||+mr9ucC}f$DQH_qhX}d=-#q;*I>kJMAG`VDVDCo3cOYGshghQ}HR-`$+nXaNAjK~0pV%RzKe9C5n!ZNuCzdKumqi~vS5;t{F99P{W^O2R2=__<6qi=kT3gE{!1+2k2Q`i?%%ninkwmq!`|8N>1=Ov}&8{_xBdG30VM7jh|GI7S=3>(qN&@e_H1Qgj0ki-&tuTX7#O=Mgl%G71fq$?i+d?4ag?HG0q`hi5ccvN-V$T%Jd^8V3xVv<5Pd2mT<`#i(*C2Zl!K4&Dzo?s2)Rxi=G+WpK)A?r$pdY<q@U17-$<Nrjc-mI2H_pOglUvRd-xCnYyUm&cM!G*l<xC<Il(si<%Jkjv8D<D}$ZH#bTJj$RtVoK}I-Gmv{|tiWURIXo5{IfR(|ocms>F;_VSiJWSQ6;4{$^>ucZwg(@N~k@KC@#sJu5lm)-@fz1%(A3(c_)6>_{%28a&<eP47me(VU8T3@BO9gJRuQ^AKdZoX*v9Pb5}4#l`z37LR%*z*G$afZ2i`j)jQ&X}QAZg&V&ILFLQkCl8F?dCorB#6}#MkHYVo%qGyPUj_-V+QrEn=FyzlS#TSqxH^H<4#E?~;6HhBU;Z-CP@3fXtP@Dv=m=w~KEQ0p18oe(jLrI0k}^!V)tL8n9!x1lZWgT_+%sEwx>R{u!Xo0Ay<5%PCElxpnU9f62=0oCXOf&b0;-#khoQOyaQXjH<g_(${vt&L^FrqXY8Cwnx<)0>T0FA4t-7VY{a3KhEYn8fILo~92iwD__yRt#N5C3_So5L|P;$@k)cH7O?f};lNj$)x9?b29CFFoVm9!*`4wuP>QDDUMG7wQ{zUi6Lu2U1EBoKOscabOSO!@ld9QS=bJ~r69@dPQV`C!p)yo4R^=RxLU{G%pD*^xc_kQvgzIL+F@J_Jx23<W>4{A=tqpz_F#cS?YYIZd2U-<yQ&pW}682r|ERV1gjKP}W1Xe03Cq*hEIjZS3^^w@{>`o&YNBO<1IsBnTdcoa=iM-?V6qh+)F?pUlwOphwDLVxlZ((2)oyvUvZ*FfZ)MV$It9GVPIpK?MjJ<|$uk-zohqZye0SH530hN0y=_ma%N_nfX&bt>cnat|vn0rArIZ)eT0pu3gSH?xLB~oLk(ZMb+f|izphakjV<mw`3(ZQ%l`jId316VXVm!2I@ZHkG^AT#VMA_)vH(hoZiCY{OTxD@I`W5BW;~zrE$&`;sbhejpHKCg?SJz2*heg5c<g4<`w866QkF2tk7}o-|#UCXqPq(z$J`!aZ+hwwz?KqeN0XPGEtt@AKTSJC;H|Y5;5?D-mcZU9zP_ix`~}}Hc7l?;aiI{#ou1^=0bG&2@hc;C5z+zH!p*qqE#Fz6q&N}nWxg9e1tBKd;-g|C7H|%O#tLMBUmmc(n5&h%zV*!6=j92Idae@QH%#Yoz1O^!8w0O*J+!f3M8o5!G>tQZms`vj@zh#MV>|dK4|W~K&uhiUOEGPU9|X?3e)>f%EDO!<A6q$62C?ZD~1NN&ocuEdkYs(MAydvYUm<g|6jl~XOOmQ9r?T^=03!nDeDQF-hDoMxsZIWjojM<014a|>{z&rO;;_&GAE@C5hrHukn1iDK_G_H68XYC>30L6U4{eZK{o(-#vtG2jQ~S-t}>tP?2p=-O6@qOBo{{L^00B?cS{s6mzFI7V#aC0CXhf#V+7ZjJk83)TJ4nECoofO5ar(F{eKdxUQ|Tr&}Qm`YpV5MJpENEK`!aXrOYzwo;c+Yz)N*OBI280g(L==W{*iEN})^&Zlgvi=akZo(h(<~2}qH?F^`)}7qfTt_Y$r=W=NBvA7ef#9(C|p+fS}QnwU>^bF>q%N}fdJ0VPH^w%UsO&nniqW9vDcUGH*1s>covX)WWJu})c>xsfL_LcnM?48yWu&XtJPpmK?{nDi%K6xU&Hwah5^IU%(+yDiJp7W1}yrs$upoVChO3SBi~ZJZvG>c04Ypgb!qrE-ZlXhtR?<}B-ISW7>n({l`}&~3C=H+x^wXRZ@F1pyXIfX|l<K_X^=Nm4uO^a}mT8=!n9jMEsR^E1J46KG+<3^XY+xz@OdTnpA-&;4hs2H?E36ad-E`;&qXwwzxDSrApMfV83F_y|F_QA`S#JMGW_1Kim*KC$e&F9F+K{berQ3%4T>X1o3JP?MhbehURzT&Z<2NQGd1EBQC4177{Gw~iEd({BFERTKKzt_fN+6PI!WbvpRYr-0q}D!m%cd;Nrc@SjzD)%|?vHH`GMkB|R!a74^2WLUeTQMM;BO)*DnIzxcmC4SM~S&z(RmkC{cS=nj8<B0$0HOI^M^RcjAe~a&rooxaJ3Og1y&7|1>Qbw6ikpTQ`J@0e)$<T`h9rd52Cn9<E%(;KAMz=PHq!gKt&t-|UPq}}%biks$@G^${tNmL;$|o(k(@Q8reS|uXFHZI!wCMw}{1snPA?@e4yyFn5{Jpgi{B>LdS=Wdd+|KqHaYIc;P=|vi9{l`*OaH?FD^*P23~V`+BdLwmCg{h{ow;e~9G>wT?wahdkr2X;BvWM`eB9y<fbDaumr}cmANQcR0ow0N=?~mRKwu?Cz#ByO-^4HV0NNG#8?wHoRZzhdu1YiSPb?Rl@h+`9tgk*!^_M}&?ZcY16DPy+QyNPt<qxp8*=~xK8`OVwsIb5hKD(lagUdTOkcbFE4lxEHg<%hGDoy$o1By#haa57Qba{;%MdB8G_yTGU9WOQjX^h%D-KGDdIrMLQyBWZXf$^-zH>>l4bMXtl!Vd+%Pf*dV+_Y25$k>#G)HSI4{~!8)B_{*00=WVm5M7mJfrAGT3QV_!u35qmVW<h-pfDP3D9ccTXp%mDm~``3;3#GU%Csi8tS5|OTUL&u)yS=*H~4=2Eo>>5QPP4WBAQa><Dr`ZUGE{S72Vsp;PFh4XYx!>M`1ls@!?E&RMSWt3#ASjPBiBQW3#AE#iqp-@Ss&lloUn$o5EJi3f-^?2?+~^v7j(hEwq6Hnb9RO(U^)@6hyOVQG`Rnkw8(sGzL=_s8HBtBO*Y9yY3kY(GcgNh}j90sSc_I;eY{4EfEENK}*pA{f$-Jc?4h>ot>eEG^{F>ARx1v57vrcP6Wh*2nY{zW87Jd8&zp;5EDlfq87<UC%JiL?B?A_#KInlBoLa2!=Rfk#+4UWJK5_r?k|KcHf^)YOu0=}ql(ZlBHxLQ2c&1<7j9Mr45==g?dneygtm?-fik6Rn#`mv0ll&I_Tq96zQy71<bt&DUdOE5MtnwS&z(-^xpk|psw(1^N9C@fs$xnKy#_lWGP5Al(ta+)ryzoQVDzS$U8X^_>^Xr>j;is*KAwK`6J0li?c>ljOMaIQdsnjiuU|&EZzTc(FlYqCa=r|YmpQI`yTH;HSCS(9W4Fi=H(A}`>g(f3#2a+}bp%A-mhl|O;^M>D>K$3ktSdzjodyOA5v^lDM<UUQjRF$7CL|~+V=+}iCG>$#6j}CWN(0tFCnl&VF(-P{tV>CNN+1D=CD0&&)fKX6KuOGnK&&7Ev>}Rx=3#y?9v&Bu$0A8n)hZZ<L8)BW1*Kwnh%gsR=%W}CAP>Em9!i&5kBvU)Yz#EA;aL!-4+IH9^!a=~6M`yyrsY&-rB6lsgh1^=d3boRBu)_0fHWVP%UYF?h7tlPB@_aIJ~WZZnV1MkNPu)rPDnW*<$P!oD9ZywNgqzbkwQYD3tJYgs!AeYVnRY<D!@=3OCMu~sj6rxhH6GZYN0F%OVTQVLX{vBp&;p{Fe*!=AOb?tiV7Lw&r4=fCJv;D#(^#o&m%MkEMqRBl}N>b1}F{8`Jw11T2jX|BLE^GmSh0}q=-rnRDz<Rz|8-)xogMX7u%6}H^z#RtBHQy_4@ku>Y6O*)e4ch`8MvxAiHG4(7{n-xG-WZ??WiN{rO*9{7c{NU6yYBy*^*oxH|aH%8y%m^IPY*{rlHS85cge|6)Vm2f6uOKlk16QSzg+{CIDHzr(muLfO2%aQ|0X*TJQ8+_X^_6Z^<Qze2n23pTahE=m_MT+*CSry?p{JP$J5{%?DQPzu8Em*sRtYuSaQasFHq2NCXj{_Xyk-Qd8`nxvV(BfEco4W&1~^;Y9{YuRLc-rw%%aXU(P_wRN^*z$Q#2A=HL@xQQN+iv=CBfpLcA?QWd1Dunn^Y+&}AGVFW`neZl)F+*c;KT$y|HP8p;^#R2KgZ56zPCU>*Dy~()3NIJdL8Oi43##`EHS8gQ3o!j7{4(YJ2K1N;YnV1>H2+be7!Cw*QF6s4Fei*v};7}sqs<vE^c@F+Cs`T_Gb~&b?uFvrvq7pyft^fxxOB3k9v<xTJP1V=Nr-`-BZx;lCSCR^7`28x3T6GU!$Zbgkx%mVqkc1I0Yf)&^70htPV$NNoom{*-_3+SR3iI%_wBf)oH#$W~5<JP)4N_3kSb$C(a{u7u{~USnakw=7_KOFEW&n+q(SaoiH@4WtJWtZ13$TnL?L@Fuukyy{2GrXa|N#H#o-zhKJ{(eEIfG;KWTb3{T-=;_cZux}3Qee0H8L<U*IRp~J`b_$o1^`@)9(+uReDF+vP|e*7R~;D6dnae45$?YPTJI&PG@HL-q7ipcI8XL`eBcv#@zu)n<$%IK5seqONB*TKn41_%Sv$Xb#P3xnydt>3nc+tT0><p0+l9kV0D!a_5YfuzxLIwQ-1y6xZeBg4=^u&tw3VxdsnDyl>@G(r-la@48WJ*CO=wgK8IoadA#RVG4`L`d_Z6&U65GD@pRsF+a*XGSoHXn@cFWO3*?XkJWfl-5+@VB*tu)KpE}T16DK7%zmXYLe?!wRZI%WX7KCyG{0q=m&m2YyD498b1-W+NXV@Wh?%IYzqq;R|;Xd5xx=cctWUSp6bm4{F|&_CmGHI5ze_W=f<`##o+aA89qs@hw-(Etx1xm>EUoNEuEM*o=+`{#3&2%hC*VS$lQ3SMrIV55sYZDsH=n8c-Gsd7+}+KH$fU2vvLS0n#3YLGt-3?*s6$Hg;b$gz@ovl(O~sNO)6O^q<iy5cFUHstF-dOlr+89D|vHeSwsWatj*311m=c>)v?`-iK>EV>(!K$$z(Jz<Y#Yo{zh%E3}YCMX|d3ajg3bm1EZnz8&e<=nQNmfvXp^#Th@%wHtg)un|V8Gd7pXR>Xpy&Ip$6_{MQ(}V{`X*&^2@PjSxoZQDKCweHk{x#m`TrY`GTywqv17e!I>vbfq2lgWRyZyWn5S7x!0pi{B{S?w1?mdk>vi{=RoC`y=;r_>rIA-%I#p+x>*JBkFqJ6X?`EzJB)zV}$&@^1*f-xnpnqx1Qs;IQsZ8^p8L&-9fmk;kKnVswF<=^8Cep=o0dS)Fbo-U961qJIeR4!5x(Dc-P-MUhm>tcNu-~`qk-PhO*_d3zG|%TekPsMPiRV*p$ttvP@lB88Uo$aQFw^z2yGw=k5BRi(aqD%?}Bqa}us=tioI@i{s;$9pV4C?2Xb{y7x1L5N`iVxBWi0YzZYdv%Hx4?QY!XmcMl9D?L7DZhmHU*mxO*be=jo`u!vPhmM{1@pA=@#M<5T?ReK$;q}#(;l9Y*d_s8HEU~Yx02v5%Gc_0auHQOtZyEM$R6jS#8}LlL&ND#;4OAF8o=z1SGeWb>S)pt;k71+SKKpLkMf~jhm>X={2wUqG0^x?IL)*cP{O<95ju3wI+rttG0AsO@=6%yd5jL~4z#@uV#6?T~gCX(tL+8HA8@oTs*pFk+R;?AX?$?=LRY6*eFWdJ6bN6d^osb|}5(y`=*=#;iX?M=a@0aL9$Jf9to5UqM^ym_0_)<<@9emi3yp52=7{4VDmU|36;ff4|Mu*2|kPbSrTx1lpEELR4Xbsk;!z07u;G<b!9L!HeCE#d0EI<qv8O=r|0EZJ2zd?S4lecfu@Fwl+4erGU+Z`U<$Nu6s0|UcE7qmYa<2yu$C>x?)7Oe~?(h5yj7FnicVJ-_O5LqD?5S2KXi&iWejb;G_JUku}wVBYRZb>2%)e5C>U|ke|6kKMs4s<-Asg?wS$XceVQKLv$kY<Hz7DW+mfF0JE7+c=58`M<xEi89_59M|@w&eQ<MdYSnH9K&7jB-OSq>H@l`G;j%g^*M4q*S@FY%Z1-DwGH!5k(ZTq^&5H#LFsEn%XEVis1;Gi;^TcEmY<5LJ_7ylW!s_a;-qZvQ`93L*I`?tpf_pMghETNp9@pDfHXH#*_PV>Qiw~9SY1o3rZQEiZlC|V5_B~VFseK_bqk}t%mLUV;d__5qdwS_MSlQvRNko$&x{-e1hHjT}5I`T1%~n@tHo-|Hq^{GNcTpdJ`|sO@&e{UUdvm45)|4<5Ee}qoOcu<7s}cm~+i8H@3+oRwwErjE3<<O-qO|<~}ww5sDTh0g5aPqz=?N6bcFoi5<rFwsE)r$oigq4q<c-3J+(&_FU_C^~T+JdE;%3NS8!I(#ob`!^Z;~1N?)`FrdFc<Dd-d`YYYHHpkula3HgiL@q=@qNP#;gaBCEAM=LmvSm@t<SIpvMt5K=ub|OPkUkmvSHgHM636l!l~!VrSE;uY?C{%$A0wN9x%2YGo+k!(TTY<qgTdYj#1?u2Pw>GB7KknXR9vtH38As5gmy|wn*o3T0OLRa92^q~L;`t0AZJOw*au`H$`VSAq|_)a8We&$h-9Qe27v+tFaQG#BnSX^`4dN>-fD9?`Hj7>H0fIysNXLOzvCgSV+G9nMvr;>t|;MFt0xa=?f2N>rDD2uI0~*ZV*-3JI>uTnL-NF0dD5<lQPyR<s*BDlT+Dt11ncxcFDc+2JpTJe|DL?^VX2w#s{XsWs3@iB4Pf9@e}w~Ng^XW%$^+AZYuMtl3_}BPg9tD8@GS)}x>X3gM5iu1#T6-QsdHzI)LxJYGmE_TT*ivy>4sUF%gE+Xs><8QZXK4+^`X^5BkcP<K*y1Zc2f=7swg2<6~yn!R3s{OZNQT_uK4uShd$4nz^p1<Y^3awms^T7q$%1uK`p%i{#=C@SM&=CwN`L!eOS$w5#Xf@k`j4A<}tz6eHjUw*ndEii(nnU7uayMrR+U2$o^r42Hq90<N8eW=w8ybFB8B5R=jWps5Lg?kXhWXQSfeKfJCv8OxuL!e4*yBpala39-waA8Fh5zdve=ZFNy_^W5Q9bP?*hEiL5_0Ei$x-k++8wzPQI?!XC*U-eMk@`8Le(3S~lP$W`r*!lWFH>ISz`tvsmmgw%`(KT!H48OV-JdAm!wxY&2*=m*)*)M(}n3a05EC^v*u5LzP+l`>}vDMRT{u`pr`>_PqomwX;vGIjUTTQcN+hcR7tU4FY<GqGuI6RyY(lb~6{SQ=Iuue{Ca=96bcX%%rhXp@FTiqn^A*Iy-6nB$+qN<$n*?AiYtsQE+&ZT$&;yRh%h_d!zqyruD4P8lB}pjnDT7(wg1+Ot%94Y?Mjxi3q<iQ8yz3aHn(1v=1Jf712Dkr>JjzI=`boeu{p=N(Y9Hy@dLk9|f{sX&N(wH~WeB_S6^3HJ`3Uh-8%WJ?LEaiG$V)9DWSp6ni;4swK;^kn@H{s>~dG5{tlLV{uz$#Fd`DiL={&YTijJak6GLE;!nc;He6{;gvY3+=KWWo@6bep}5(B^O&=0%%3nUj2Uzomh0Q$N);_ZrlBU!)Bqw5(^XrnFI}kHU%JtZ=Jx<fK?^nR9Y7}Dl2@Trgr@Jywxt;?7%Sk%@$BBfj`^o8zc-LmRM3j@a?6P324^&aOC%7u@WbrqH9M-+)&+hOH&Un3f<xi6Rz%tArP*hQ<D?)MrxzV1$UuK3V6GN+4dxL14L0-F-db@@>igmUlHEaTc+c2lO}uyn}+v{N1ya>C-XD+;^pRQ05p$O)k+A<f{B`%M}LUZQ`d~NVf4ONgXq4K<^*uwCOebR|47;>ZqY>+gfBE3dPmF<-Js$UmaE}f-f*)nqOn19#j`t%6+Iwy%i@@)L2K<x)>8x6jvz}167tl}DoO=Ef1a!bx~J}5)urfIBWzfj0fg`syPPnrdAI=4_lffK5)gRO1z4s<a?j}5&`(0=9E}u2$_oY)OYJtGM5|$1wa+KjamqhVbA1R2O<i*-t=uf)@E(2ebk;4ihDd9GN8E@=?>)_?aZ(vL{Cf=q7<V%azoLClR>jI+iw~DiqKu%DBx*@a-~b_{clvN!ED1i<2O5#}o!SB*#ia?h`t+kC4IU~PMYOX#1IfL`%iv}{#<swF3j_z?Pz4eoU&wxtusu@G9g02&MnXwl=m%~S#lJh2CMZL~00;z96<MoCT!+2T7=s!WF}6!-#xWKvvuX}kExK)`u#M-oSYkQaC20uKZZ8X%)}+?cn-pZFN?PmZBq~jziLnv4@!;~m-u3&wNx@C_oL-=~UUVz8&<(UjL<zuIajQ~rnMMXa>NzAg^En5I;IqJP;ofIbOUIoIP0lV-249QT`80!Dfw?69CAlF+R4Qi9@{vu?#JS00u0@QG0*Wh=4{P{Xs5BYu3Bar~*Cigy7Zx2ciK(10`lhQN!j__4qKp+&yJAa3j#*ry+0#Pf9Pr2HklU8&?67@8w$3{p=3aEal7XG8sXi-DNuW}ACdML<uLV&n5Av=*e}HIGM4av)V~`WdpyetB{>+CXs#D&RqPE<Qn$Bl!QR=Nl?oqm7aPGXpdr{#?<(l(3s>x5D$PPm+n3^<O))j>hpZ#AeE{R+dgF-{{xF!yyIA8ps&3}bXBO-$NcfPJPgmSG5D$kGW^y4@Wej8NpQy-x4Ztb)TR!(d~L*2sDD`Yxt+;v2Qk;_k5tB`D{{a(g6NUst1FE4@;!RcGK?zLGhp)Y?Y97jkwj?uPzMFdLhiUrB3s?H^y=ROl!a$AzIgjR^y%d@m?Q!(l<S;15sXA~{cCJqDgrQ`3!t*vTsi9=vh;c(Ug02j3ia8Mmj56pxcp2EVir!ea&_Sl;34;3|^;9wM5epT(II`h*WmoQy>4bc0oSboXqOs~3(5?rDI2_SqG(*Lg@HoOu93S4|JX(j-Q+_<F+;1E{tkGVR6-vXQh7Doo<bzAHM80VcwHQsI=5=bGk?=+r3U>y>k*tk#7;UHSHtgP^-OxW7fd8O0bHp~>U1Yh%KaO8P2@Wa@g>6HqGdfdj9JLNGNbqm-K;F9(O=x&*;0ePvpUbX7w^<id2++<Msz?Z6UnbHZPm<S_sJL}IvP&Q0?{4c1MI?7ri4<cXwzN;Xp!a>_HEH8=WAh4R4NaHGx1pim0YVh42SwzEEq`)qz)=r{@xow&RS0WVOP}HjXS+VkfBOjJpOl_DpQ(0Uauuzmm7X`3Al(V)FSi(_nW<(R2Cl@0C>z_`okeZU7wrPgy)h03b*2@z{66eb%MHPd3EQ+W&*&gmd-5lZ1{2aPtD-rX`%#arnW@%cm`|y~d!m^gQzv3RjfgPVr7Ol=hbbps)O)5AP19#L*t70lcUkJ#iAQy@a@%A1z@l9Z3#(!A2!!#nwSGq9GQ!&VVK%**%X>6GjpYhKEoTipilR*;Da*gJz-a#gJjiKic4nAtg3~6^pI#bXIj+Zx82U4}uzl#bnK>8${;?Jv*hHmG*BHa>WjXVX=$Z3_l@g(1Hio-yr$JO?Z+p}q0Btad81KL61$pee<%znCOR6LA9`Eg+C$gS}AF@dF%2ASjH8I5njlurbo;SO;lmJ%T;i^we{0>Lvw*#fr9C%-^J;of8!I#jg99aoGP;#U~k^Zx?s0hXax1T4Y0kr1mkL$_bK7g+;L3N{y|yXI;oa}mg2&6dNbze2?9=PrD*8RtgJ`JtkO`35-tn?z}igrQ#m*$VWGdf}a_-cryun4gZc6T&`|{P~39+d4m)HNghwivt1`iKnzyx%}nT(sBM$ZR{)A^A4L=WWuKxY6A^}2Qa}~ZB{UtJShbiewM;!Ap6i7x>O?AoU=BT0b^KO-{}j}hkWkH$St7!sWnqLpPFv4FO+sh!?5r^+%%jVI<Shz8QX?$@9R_To@+Esa0^tm&wvuV{POAcc}^E<PEl6I<L;To^&ENKR}zqi6*)_e7^nOkw}ET(NI){L(-d1U#sPg^{IiCYqvTs9o_`6#=!o2tl73`Yai`3SRLYp5x2@aKBO>WZPrteBY-+Wg{0A1=%rU`ym<r|dQo*&{+}3#@0N@H^j2~9fuEMy?Fsm|cwu(X2k1|pmIZI#S+#k>i+~@wvP#%}Qkl5nuc!!mu09~HXla>iNN>0kEd3St<*2twH<U%Q5*%tDfv|61or9TVHc#67ldS|kEx07cAXqR2FJHZ7!0O9+M_kbE|xI@a`$q=GAAY%#+0rbPO7BE2EYTOvsV|@>Gd_rG17kp|Aa(8>kw~!{4QF~w}GD-1ec#d>(vByT@-MYE;1^h37b$B^`_3ae&-#NGNGyCKZiJYqG>TnxzRDd^H985+5|NFpF+kR^$;){J|>snZpxI&N1tzJOZ(|2Tf{EP5pj4Q=AM{|Z}y&q29b-?Rl4JdO;)s*d!7BmcZ@lH~7+&@?`h6e;PpmVjJmJiwhVF6x!$uR+ndA?S;g;;iN<L!3~%%ZWg`A!JrNRgZ`n=s;?cbGnhD*LfOd3_+54+Z3_LshLIPd>m@;IwYTXV^Z)?2pA>BPyUhMalB@XrD8ibF0m4yh!BK^UG~XM7hoav=wf})GotmA2J^xOfHv-+Nes&B_$FYG&hmemPhVQ4)gx}7pokh9Uzm(2<ae*^>u(22l}$-RZ=X%9GqYw{7&VBIp=)o%po$a1r5vpQqWat*pc+LAxe-*i?2(9j7X2g+LU97tQ(+P*P-38yxoFZ`kn+4LNz>Dtkp3s7q3zgDBtVOZvAWqJud)KzE^k<k*|Z5;YtcI(!&g~_9syBu#uhWBy%+$`NhyuT!F2x?$*cv*CY*vmenmpN0a)@9+GM8P+R}SPbj`pulBZ2LLJ&Tx8trJ8^$Hi^A6;J*ccc4A&4h&7nP0mz;kOjgqm^UuxN>NH60ep*fSa`&)*ebEdc??R9>|W1k!%YYE@rv)`1!pU-+;^Tt2RyWV^*IV2QCX`7!EuG=lYdp;FxQxuT*nbbTVNR;kUcWd$!!*f@L8p8uM)0u0m7Zrn6`AaT|5u*)uL2{W(;6oyo-j@OvvrdYWlbn*g1hjgK?HkO|0=cpAs{-((=AV+iM<s)7eibX_^Q#wNL^uv&Bg7K7HE1pumnYE%4U}@*555Q6Mr9mpgJC#Xk_y<!zP!c0W=`0h!veux%av^F)lkO5BR<=o*uZM?%bc=f_AmX%9gsj1|ptf0jhF;`CqyMS~6s&}MS&Gcujz@DA#Z&AIU!pCOTM$`HmF`S!{j3Ok=Wz?Q9RIKRju!a4_5@Y5XNfMB{|}5*Qq$z?g`(;#;qujM@>;$PG|&IpG6a?-TPcB~Tt9|;Vxd8v=8^Lu2_=9;2pYd;1Az4{2r=OciL{^?;-+Pe<#-qe(9F3fryDVp;QJ746lkAtF;V8Eu^%x~Utl=Kuc6y$W9W#!2$*>Yd2FzOq((@z%2fb&osgrLYoURFXx|2)4E15=)KBH@a8z!Z`m-iCh{h@Lpwd#DCK_FXSUgTrMx7X!cEY9<d?7_a&el;H&`5^wjHhy#qyf{hj6ZgVN_MDQ^;JfZaF`WOogvyGP-VW>JR3q#PvExl&V-J;<cg=baH+>&u%vZFyW@CtH^>err&x7s#v3;~mv`8p6?*{qQ1i%&?{tq7T*OI(I{~5gtp7kj3m&qRp2o*4Rzw?oADoltxk{@zEDP>Nk4EevN!*bo$v&QL2ZIIyKxs0_G*EHKCl-BdOKfXe#)9!v@!BQv?}{vI_puEqtQuzkj>2Lxv^4QFjIx{8Il1)EpMwy{<P4=Cn6T$qRuU-LPza!7dpHP_eHB<F7j_0$F9lSIbI0Oo$FLJx8_*~szL$D&fCj*cF&+H^R|dgK)kb`r9F9UmnvM*~uQ+*Hi-RGU)oJptn!&WJR<UXYO)d>yrufl&V@2r(h`oc*0)p^KN2z|E>1dUb_B8x!vE0DmM&L61M;GKCbKV5Y(5>x+*9A>{E5uJO5E{wFOk7A*E>tl<QRVW1vVBeR8=hi5?Q3Vi{$7`5kuj%fz2||GD#<g~w__V0Kna`HKi6p~R*)a}p;mMIfMkQt!@i4xzk@j1j4-Oa3Zr9x$gf8kz_pFIYw`^FWs1E4g{(H@hPDd0W92|Z^lbr$gRWHRCBdt8pC-ZqVVXAy59E3V{(04dDm!Ci#qklX1ej*AXkrH^i>R^ao9mm~cP$UF=L5f!$`er73K1?an_8XAD|kqR<ipW`rO{%*?n(Sg>!uFruWT5`7ni+GL3XE{B?}eQ{DG)vy9P}y<yxWwYKDfjg0un!mQwfs9XK-wI8vwrzrt*lf7xyiR>e@$8T<V5q34Fu-M~d)QNZQtLXi(j=Bjg@-8Zr2!(fO6D0PfjItwA=)F82!W>AJe!UjIs5D+H#Ra?G%g{d~DLGsMx@AcU#{Z?>9$>E;=c<gi5j2g$2ZJoCTE(_M=nx|_w$92ZmIsuaY&#RJckGihOr^;jZb+m;6{1OuGc(bsnl6rt^g`S%Cy@p!~2Vs}S$cSsD@&AjU*Nj6mP5!=NBqRJM?5ewGgmrLoYw4;*qiSJU%GOAT_SGWil??~rxB=V>>bV?0`q3ueFVGlR7t^IhKmP_PE-QDI6^0(1po(0px@bnvZ}w@7^_2k|Bl^?>X`FhkQ(wv93PF53pz5lP_ZNlILuSJ3g8b(w(NF*|pt0cx+!f=X<P!NpU0T{9aCK*Z7rgg)S%kU$ugJba5Pz6b+vjoqFZewe)c)R*+pkDVSfx1^Yg^|cCL-38XW))|F#Rq)O9v+x;>4K54iyQXvVtgx9YoLo)vyDk!50fV{NzKR1RW}N54d7`eR%>NzRsngsB5l0;&e$I;z*pDVsOBOOo(gcs}6tc;fW9?m`nG;f#puIp}MTF2qefXSe<vf^o^2`1StAR5m4vKiYjUons#sENfz}>?T#zBxCm<x#_e@k^BEaRn1aoTFt>c@vWCF#_@_zTv4oO1H_eR2XO8fV11b0fJca2|Dqv2PV0$dH+u{?95f@G509JWrX&z=p8&N-pD8T)t+6<HtfahF>Y%ldqD>RW*qHitK!bhomcLQOlAu6?niKz;h9Z|?T#Z;q$R7HF+Q3bX_K7_|M+eB8Wm;F@=QqE8zbOHyoQgM*|B$LZ-I*R0wU))86XjZE!=f_~ZzN6V~MZVEOGgB!{R`&0;m}Lp5x{B8hB%rX%w%;TkXYDe*BEK-^NB^Qdr-1~K7GXGlwsqLeryG+2gWyL<3;yG4)zEIFrZtYqOd=)`N@1XU;9KtI7*g@Eu$uLWJOGL?7Oi&l3AxTz!31;OZyDVwm%cxDz!J124b2!P639DlCH(H}J)JsXs$6^e1B3Q~7YdVUI}hyUB;=0QeLDfmkDh-|#pdiSbCP|82y!>3!k{agW$bOzJ9r(wqHCfUc>+DGV;ogHn23`K%E*zYMlck_7t#OSywG{-2>#%<K5`w4%c&FCHXthnGS)Z=%F)A*)DjA6C=92kLtaW66R{3yplvn@G7z-AJ&|jBz?~V27VEJDp?fz#a(LW%7GKVXhh|KQ46`m6S=4S!o{xCOYHtJRVvi9goN9Qz=e-gX<`hneY2-jSwSIZS4$Yf$c9n&2{MWsxLbV`BI|WR*b<8MYb{I7cCYc%<I306+#QuCL%jEL-`=2TR!qJ<$;s-=(=P^w82pq3Oh5kU7TXWNt_%*Y#)y3z^E-&<D&7%rGt*Ur91@0CyuSVL@@(7k$Ab<+e)Yw?anowIDN;leQU{ffvqA<2V1v+DmEH7BMuNtMa>3potVC(g;qg+J*O0YhU**pJxe$sw=AEtPNND8<;?i`IrqN4GJWlf5+a2RY`?Vm7t`kv+AKa^=d&HbLN))bDH_F+?%8$e$|^eB90Z4AS2_?cVF4uQMFf}v#!HBFeglz^$^lg@zd>tzc=3TUfZMG?Ef6EnK}z&yml>?f<xK6Mt>89AMMAE>-g@x+wAH`)wr1p5OMBKq-};yznq_-u3l&VGW9Jm@Jk?`X$ri9ztR`wexk73LK*Ejh@lvBY5Mr9wUa4}nUKW4tnp(*sC~5=*>1o*~>r`=j)Sy6K{XyeODfKOeKl`)4Gg@dZq-RXQWi-%2qmx6*N0gg8Enj|OvD2^ZV2?0J$thJV+E2oIGJ<cyY7*7f@b+==7Edh;wo7Jz{`oFkca9%6r#wLo>ae5_9Wk?5#tLJgH!>qEjiR0%!wrm(*#egh4JGNcSYGhT%6&^fUG!Ms<5orUa~;XK{Xzj$tfzpRPNp-2wO6%)Vnq8I<h{*Hj4COQi%3y;{BN3|fUP*SbVj41RceCnuF_j?50`Oi0CEh-f%;+u4W+0?zikl<~lJW`)T3YN}4Y$DPY8pjd`E6)M34vnm%@Ptk42#LVaBPraBR|_+oN2*d~A-FY=^;np3|N1I-RgJd{`GufFrT!$Z>g;-3coPM$UILihcU%*0`(8I~ztsvVYFoH?KyC)jut7h7Xi>#0a;7BpNK+(K%Z(v%j6y}U&)P2zEZDuG1GlXZ6m9ltOYDJlDvj1*!g(q#AZMoL7l)+7I!aW%%ZQJ~x4>`quKd;>bymUjG3_>neE^tP$o(>!&F!yoY$7?Z+kJG1;wmI-!FbtRk_*e_mmdFZZkw**@YF=AJ0J9FX8<EH=hHmm<fZ%7_`sPRDJ^Y@tVT7{r!H)^k`|12GNEWjQXYF0p4qVqMV4re5DWrR8@k!5!>*|A*^M4Az4Y8ZbeGHtNd!h&B9OkW<kEbTyU^t99bj)5y-yRrXh%@S*EyCzO^Do>$;>Gr_=LLS7(Q_G>ZQ3Q9Us{WiC4nNSOs|y9$h`7N84~z#L?m$IWKS2jEC^TRd@*l5t-D(GC?;l90Y&-<2+m8>sb;*REZp`ZQnKE>g=9oD%u(ll8|c9GRfqz)4;GWD7iN&PND`P&D({NjqoTLB0&7(_E?*4CYLn%09v*;tp=q`P<!M(WYj(h2AcLb%M?bCWyYpEWyd{`(V8<aG^;{>7jia>*eX_{WDL!}o(PUA73}Ggs-XUpGFdPH96m;1)WSDPTyr4+J_}lh>ER@@EX`F_DOO&%t+>&JQR(#rGOq|(!WlQ2V&g45l2hAUS6XfiDo7by4PjW(^B`&Pa8db@4oX633bzDPxZ<}zms<m7p}5fVP!oE5?Y-fdj0UFVr}CBuo@%vNvd^;KJ@5!(fcaG^OQuHubRASkQ^Ynt;-(PmM=}Y0FxBmDKuHf{vn*unC&`@T{duH~*IO=wk`Rsu9P}3sVBm-E-2X#>Q0N^)bc&D*bk$}$=fQr_K!lO?R4tT`W-BcGchrhAi~gB~ki}w+!E>JocNMGH(KvTRp|c}occ9)(T@zO#G1krj*EHc6C51V9FggQ%7?6Qv;J5Sxoq{ePsJDE~kTcvek=U>shUMs(Z0z2?Vuj{8T?{5B8mr9_j_+mk%o~S^Fxbv~+?x9O(ZQDS6Gw)J7@qJu7+@F?iJAI!0m?OC77)(3d;Ae-f~h8=>Ou>Y*XmNipwV1Y9g;UEu*NkFwIr#a@6LzI2;ugIrbmKQ91^`heeP(jks&*;Df;2J@MzsgPpm9N!|aZ2!n(a~f}Fvt!uvK8Vi|s-frFj_td5n+nkKU(Wk^ya`yG5Ng-;U<fa!eXp`h6CTC9IQb5L`h5_Fd9dU(DLqA(!kJc<#z#MoF2C>mp`w$`ULzEBKF!n11CH}i?-Og~a<E_FeRoD;pSKIqgU7PtXqF^^b?I*RguDlwNe#mE5Wc-wrijyv_o{_GMR^coN9Ij}64+=vNc-fkETHrLh_MG!g=5E^oPzp9J=;2YyT)ke7Z&tiZc_GC!-Dekqf^HQ+x^zJ1<-e845>-vL1Lvz?Y0-N*NyZRzUE#X<-G$7x_$K@~QfFT-fbrt!AumJKBI?_`%L)nS30uIU2UI1ck`!XEMkGui4IxyE^sxx-Z?6`GfOYUro7~aXt(gBcIq*wnPvza)^GyqZuh18B|(k8NKiuQQa|MFI?9mv`)qzL$2c77oG;vMg^IXH8&5UsH!FSa$(Ex*^&M@aG+78LbNV~2tE$t_C06U#Q;%N0pJ4mN!x3gyr`t)Uj8dx>;3>bIv)=yP?(pu)=Z%X`V;6P$~}=YJ1&&Rh8&cdyTE+*$U)9lQqak+PIej(Khey(~E+BWIcPL~kv4^SCY&(G*yE4)tSP%GQTQ0t(nWL^TW&=bSaBS0C5TDrvvCxDafQ_YKj$?9_eXDwTKG!#)9rc(;lGsOJ}Z(v`%@`e;;vqYel(4--<!7={o4^hDsJ$rTmTKbdml-1*FE%7=fuy4sy|4=n&Xgb$v}6^jk?m}s{s!?K8>+z=G3{H@cSY>^1;Ql7WHy}(N?KTiu!57nHU&(3E66H`XjMP4CF?v8(z^wuGja-Me#O^X88s1W6a{t5~B6Deby&0myT8iK9^5(?^ofJt2?+hyXD;DVDJBAoDO%L|sQD#}WTi`vLQ_a$t3^lWs}AjA#BGcC>EUt@M_O(|6I$Av1TvV1Bt9<mOB&ylFNrr)Ino7Yw=r>LB)gcwt%iG$?H!peHMH%&;Wnl9U}Y2Y54#@cMtr@{4B-153vPi|Vzg+EiNO7X@9mK03vnrr<!C*hrXG>wffz!u0oQPYOtjTR`Ww_ltJ>g(&SmA?M+!s702mpxxUbgh*0v7GX5j+kC$%~wW8z0gPR*5?b6$MtLSG5Tx}#_1{zg07dPLu7yTOr<m1508u@wq2_d@{NYks|Z7dFRZK;CB@{AzAI5e<v=~D3b$tzG7=9rIjihsGUsCG@;RX`in;<+c2$|;U5kuo<vZ8%m@&Jl*r5JQg$-VoDKa6p`#RR!ya>+V7aEDyN0;xaf`!pL3KGR^f~o2ILE-1dg%XDXgZHq=QS%MYw4%LD3k0Y6#KWTPjUS?tAL<{|kf3<W#`8cV^n*lVnIIf#RXW=OGykshH4ppW*ZWxnNk}im|Ju0O&!)XaI@&IHuGC-SVbsYfz9^!NT^PEL1lX^Heyhb`?Ros;$xRqn!8<<?)#_JOD_XWXb$>l@y)^|;gbe_l3CO4Cm+P45L3+vf6Faw(d(Ozvm$oTK)cRzveifqbUsN=nxY?*kQS(r&0L-6{D0C4;gDwL{f%~GxfRjWpQ5LL%U2z@HA_#1^3eoa}8Wvvm9}h_$AA4&IN9F;wVA^T8^Stw8>O6j{VQ8j$IziDtgzKhqB1(0M!9S(i9{xx46%!DHjH9Pwtxb4C<CdgUoGtIl1C8*n_$`S$tx6n^1P>|~;&q+zc6ij4Rn<oQcSK;6SA7C=+PDw|2~G<|)DWY?krntBc-0HcO3tgIu+QZz!x>7Pgn+cHTQ8NsF%%d1oTRIgN{JJd3K)3c5C6j`(H3q}3fp=?Ewx9YJP3AJFM*~dEzc}?#iW?<NEU$)7IuhCZ&0*-+*>+}X=jMm5a@3eXfsQqZR&qWu`3vOFm@m?W?-8bfQQtl0T{$h&6KYIl}Om65u6+PxPgYy*p<Q@Ztj6QEKuBg0}r+`XHdh^^HMk>wM=l*A^wt%-FA*S1Eh`1Di`lgRBEmaXUdAozFVjlI{)nkA3}<F-W@5f^)1e_EUUH8a#3lX>I)4FXC|J5@Re-?sH@YQKunX*tOk>R4ZDL(vQyEp!Z{=i2?jE&i_k?u*uresVBq&r))zj1FA78Zj8a9(QgeO_Uz21|S9WH-cT~7!k-&%r?01hapr_XfBz;6Td~uWNg<JTTl#~+Cy#=@gn5JoN?8|z-h82{Nl%WXehHmX*=rFi1<rbtIkcUL=Qzkd8Z!hnzTv^brjf(|hTVC;KO70_zZRfF;iLt1;a&bdP74Ux^56(9l1GJsmT5Ow#+;3m>LwYI}cz8LJHfOHsKX}@H-jl`NW-s8rpAluaG=1l`U~_HEvC~qrJ=aK;)f~BBk9l&zvR39{XCj-2kNH+kbmU`A2ahD~2h`F3^poGu>+w3<Qn3FM0wwj4;rwK&;WiHyMt*)oiuafy+kzoW&FZ4{B3Gs)+{TV9-I3VAo_+;4Eh?$)IW%>;$eFI0@Z|eoGf}w_Ci}ai<;MmtefBp8Lpe6eqtEga7*%>x#*{G+?wJH$%WMEY2MH(+J+Y8x!Xh;-(z}aFQWLH2mXvL*L>>Xe7pndjL*`2?2Ny+S0%|ufX~sEu8fI7*9OQ$?`)1%m%MvpoSq;${{1I1+^1Lr@KI+Qt<WmHUcZxPuW+gToq}U5x@#l(HBFB<F>_>BNGKQ0Z60*t>ooGa_{+=LAS1RAm?$u!GZ*9F?dN`wVw48g8q9O_wl5=wVM|Xy378GRHmWmrXFMrr7UxZDaT{3_7;&A|REhFJF(p0pZ#vF11gXgPow(!je`1|0d3bHP{Qq`CGCLh#ouK*V-QvjaAq-9$oHl|`nvG6OrM4lK7;v}wMbnbNHHOt7wSAWCbSbgqtHrZYEmi&AeV&P9pz2<^q_SgN3Nq8+wzGkS^DZh-FWN8wPM8Tx&YWXoer*L;89Uo}zIG4RsdXZWZr2ZHT1ad8i5VDEB1__Twf#-v|CxY~T?{!kZ#rL3}Xmgx{Adlh2mu_vq@hj<B0j1Om`?O=%;xe$iK!R4=2Hn>AJIC3fZ^x!JGBqgFbD5yVM6?h;*IXIx1)to^e$uu2nDb$&twxExuhqHbgi~bBSJUKH#@VHuWqv48N|uEC@5gf2vCTEMfv$m6287rQsIdQ$u7qoDA;gNX(u-)0DuxBU3Ku}D-INfk$`9E|RVJeuIV$F<Z3%+RYz$}oLE_rGhAIUVwu<ST1io~J-2pLf?y-$5mX!_nAE8f%vg+kV$wEju_*w?zD8Ms=9awutNroe4G^F#b?NFR9bF05-9MpxEO4}InN4ZPpKzHcP2`ChZLw*VVzWG8?CcFvk-LWsLykbk0u4T(>TsT<RXHmBxr)@c6h9ds#wj&9+A-Rf|tj<fZTL=_H8d4L_E)!qm&PYAakaCr()FG2BGI-q(HcLm~1`*<pz-6mL&aZY3bo&nz6q@-i#D+Irq=!Xn`P|k&lOAWOl;XH9Q*!$RFPi|=z?RTgQj}d0*yI;mVS8p*Yr}8Ni7pN>f$^~1wBfBb%1;tH=A%Q)gYX;ODE^OQ+yTu)B~K+4^L`n*Dy2M7jDyy@lRlu}D>)mHqAe(6xe$AhiT--#1q-Q5bCme5xhFdj149+0XXfJ-fAt{ahnsZvpqlXHu#yWGMSvfS$-n4$rt_ssFj!K1M~tVtf}Kx3VmAYZa^MA-fzrfN`s_}++vD(~^`NN$&}q>2Nhel)gn=Fh&pyawpLUVa08C!Ioxzmu<K1hDS$>+08UQh*)LeC=;0$+q@rI!b*;ko0Bbct#gB^;1Y6w8E(<ONS@}Kg|@n$R%gL7nIW&Y}_pvPgt!-sy-PZrUz*53m{bQ+`h+zu(x*Zti<-m5Yf@MxuHyhjTJ@ECSNG5Cil_U<ty^bHAJfGbwI6BcmiQXe-=2G;*PW!*;-=a_|hp`;flb^L77kn%6HV}F1gF`lhD__AzRi-uwCBmvT?&0$PGT7QtnUv_=Po_q0u{zh9$R1I=YE(8fPZ4U@<?f=YAAz!Jm(mcJs2-vB`ctWPe1p9ZpQp*Z_RFnA2JH2=2l2n`Sr>M4=dMbUe`BqC#OkV8Brp~h^vyuD`pf8<doM&a?+>InkZ@&aJ+)!l@o0$Ook_{G-U0T~M*pX0*e*X5+2q$b3w*~3L!2|)8;6nfV3Q;@2wafD(WID2d^+5`LMLU6|uCVuZrRQ5kk6ME^THXLcDHUQpT03OW0ULt!tJ-eX`h6K=dX5eb5Wj0a7n?p(bS+|j^=57inX+icI|B=pKE#3Pvl&P=^z85=j}T~h2a0xUBui+y%v5j8YHEtO8v}xe{2a%Gw>+c>2u^{x1l<eJ7J6tbf(?eDC%>|1C}zI}w<yOhj5ZfrEkUHn<bn5v_K=P~1g+%c)S!$M$}t_>lk7m07^ZO1Z?d%OR5xv>j#@{XkWlqJa1nOrnhQYp=DSMRx1V<cc41@|iC}vz#@BS&Zg!&5$@qaxu5HAwqi!yY(zzEy9K*tsL!ekc_|&mz<H4LygWocju`erW2|_61oK$o`8oRoDpjqI@GlZu(7r^BwW+aq@N$9&GA=C%o7bsmDpmEIria+1cDTuC&6^pmg-e<)SB$iDvk3kC@^H*dHcXF>GA!U*FI!T;kVYq%S;VPB-6RFj!tuG{`N4fCLN2c98fxm^l*X%j2Bec9o?XE{#oEES>E9&m-M8S1F3Cep=Aqr?EJB|@(#P~B{V%_neG%FOAXzeFzlJq@{sKk!{-=!bnQmI&mFwyqWTaRx~GMu-lro>lT$s4B<_`V?xREn2KU*8zyo0(j90&nTWQ!6l^=BR_l&+aV?b)ep0CT8$`>ID?ibOQUxjm~Q->!s8B|H&RfA5j+5<fBSFx1Ml6j<`%JW)f?wMyhpbDHTZ)Di@&`L#}Q;rcf4J4fFzOAz^8tXrz5h@N5v9{kob~ZB~>FUL*jFvPb%dEY{yxx!c$>lPFN}U6yVyBQFl~QlIc<Xyo;Y5;xGrN4jDw@QB|po!|r*G}TMwUb6{;m?9SivdDX6`75~}<@^Y7I#bkAX&H-ywUAUaN<W))in*GBU!!`@7Zd3E89^k*@1)%x<O2GoHE#&|C9H2$u_qeyj11wx&!6_Ad(8T4;EA-2a`VyJkOGEF1Y#Wb#xff)TBRj5yUrvNk!mfj7F8f$Guy=zX(iP#^p^}o8|55Qg$cY%l3O^~hLsP5tBGxtE(xzz6hI@i55HF=i1e@P2UzST7+}J`2uPvqvT)jn9-)eBQL8rUkGl2b@oS<fWJ#2bFd6TlxtxG=V#G6WP~$=#tm)d2moeY-<G;|={WeLAt{|^L+V<GS5LS!{N82k6C2oY*D!wtucy#I5fYHh1O5iNzzlL4-mcQw(ruBE4gs8LZ4HO~E0Gynrx(`vJO6wV!8t@_!5yG*yW*5{fG!gbmko`oAS_*AewkTRXo@SR+h?j^OoK~z+58w{^#~$Fys;bJlI-Fu2G<%N+f7u;2X3Srzda!5FZ=o^kcWyvhp1?D>hP|gwv>J+7vq&M25Eq2ikw@A0F7lY<e*l;IsUt^PcJ%j(Vl{xgNytkmkKopnqO#Yk%23sq>fi!cMNcq{+=H1&8{iG^<6iW^PH%t;=@hA_-Gzcz1l8j)yktW;IHQGhRkO*pOJTth$U6zbk>^{pZ&<<H8fK^KGl`@PDeoPRMXCbG(UX$U-ky~llH=ID%e2b}jkV^ex!+}didEWqscblG!_vOkob=1S_whtxOD{S0;2|gDHc`W<0^B4^>EXn9{ea;PH?<dqK`#eTK)~GTQ=0XPy5Si?5f$f>JLj$dD<tVInLX}}-j8XOXu=dp+AhUe?;UjOZch#X(C#XZvgcgsG&HhNq(%(USlqkag&>)AC1?IZY8Zl3@`l7$-Y*zu${r|>AM1-BZa8xGDntO}$@u}M4qzBmw#xo~{v(Z0Abv9TL@EG4e5WjTkk97I8Gw4<-X+Hc63T>pm-Y5`@vv=L30NVO%E%XRw|KUK)zsYMX;7F#oR^*(Q3tk-fH%ab)}zsFn@(uniyLd$cAY}W#QG1m!7>1ZBE~Tg6V$*uqy*@75lV0H6ashX&lw7IG$svQsV)nSzlNn^Fen`)>-}}1Dm#Y5pTbg?t-3r#a_n6|VI0Y0G^t^AiA?PahzEiUA8~B|t7d&Ug(19*?aC)f#%7BraDRb51?0u+0Fip_C58LKS<)(&N6m{ir~3A=Bwau2fXU_sZj)Rg7mnwefXc3p?v5mrfs(Vj)<Bx#RE<kaCx&q--<l+g36K>(VV?X6Z#bIH@H;za${PAhBOBe|{tXz(0KeTXl7!&io!S)VG%TO`LBbKw7P)}p#`I`ZZCHi&Zhc`9YS!(#h=f@YI<blym7HKg*WyFfuAF4Nsg_t!J0I&3rmto|$jwDk)^&5fPDH>RP=C9R7HOq&Z1g4EQ*bE2y!@$}H1%l6R60F*``QSEoMZgsMS-Yk&H+Yz>m50L(j~pQG)99g54l=9h)mLh&*BWhuNb;JJCw-Ko$O0zwnBWWsUQp*b|GyMdHf%2tMnvs&eW;p%XSW7s7o>(eUugZ@9)V>9r%?ho3m{KFX%)P<c2*mAtWSSsc37-5Shj#QTL5bwTBTi_<hR*akSOQZwZ!W%(u{&>2}bl_|#{%rLH{Sh0&_{6xzF1inui#-^o>p>hG&edQQLa7#oI(xTGeIf8(MkQGa$C@wabx<VVXu)H6#t$yA~~LxZMrD}FlJ$lkw&-sW_kJdu+SguXQ8^H{-D%Q`Iq*GXwt;lQ_J^bWy}+F?T!)7us`;3tViGPzsIWgX4;(RG-7TA>d_Z0GO-JPqn3xXUGJVkWEghT;}mo5E=#uR7J|`T^I^^`UiV%WVixJJ(vFNf3S)Q9QGAejrLo6u}hr<Z?PH0mLfJ<6%Lv*2V-h4n_^Q>4G)ss!EvN|68qFSz9#>y$KMSsL}QqN!(8rg7{+Yj~qNmjOH*uU2F35IU$$+?FFB?2^NSu5^?~vHI9BW>~TjUT?Ad4AgWgIPul43x43GA#GNLdYY(Pz{hDHGL`V@Sxn!ui5v_0<+Z&F!T?8h;f?ZesoYDkYlD8wHkOcukROGj%-f$cM$R40#HpC}C^C_+bLmVSYu7CUng-*KqiH2i*0`pCxP2~U4cyEg*DurY{if<F6I=}N<D1mxT#OocF9uS<-X}?Jhd9BZ4t)h5xy0r14&*c8ia&JUG><G{X<aQysoy)p@R)36ptxwYn<2dzr0&$aIFnfxC@AH+aTw6YSM7oDiERki_q*}dSigKE*$Cc9GWbN_KMFS9}o_AeQ=pZoF^3gL-S8~f+fHW{WJ+3G-)|l{G)#j00)O*z(Y}QEW{)N~CAANwF#Xym0FQBg^Bt_`v(<>o^LOoNDxku?W{<tv~Q88uny#CO{k!~M8E_jK14~lSz8^bkCl+2x|FfmPdQT^FuJNPsSDujtxt5kk|F8li*r0xW&Emykq?=8*Ia*`CUJ)*#{SW|==D@eSq=j=@kO-RtE6<`@%IVHS4>gmcl>kR$r@|{l=50#HXTgbu4=f54qj@e(u3rbr6`}Q7S0BO+GNYeN-?S)+my{S(cjdCG~!`5a0HOsZiPcUvJD+Z`4)TCUk`-<NG9X`H*Sml40M!%ZGIUT&th_4LEBWZ*acCaSu9_#JU>9@G{h7d9;sTsCrs@nZRd$+?6s*NcoC0Kf2ETUz|CSK?&0DA@?{mZ5gV8o&<1es5)>lbY)L+5cXpU=y7^P1X|4jjt>s6$SIDST$b9zaI0K+0D|<2N{3BvWVxgRqGR^r6q=&djxd$4h##ENA^==Hvlw17WZ59?dQ2Ve00ACjM({g2&Q{2X!y$bn3>fUP-}xBTzZH2L0Yb1Dn12{&B*Ug6Yt|VKlot1LK9G{RC+bh0dq$j4hjglE&}pRArn9lyvb*S9h#}XQS|!O=ALN%9QO$-2_R+N@5tiUH<|Ps}NbWO$}dTbfg;l2ZZw%AnaaAv-opM$U_YDi-}}4hZ|i_AZ{AI>Di$RFPX2wRp)OhIqfi@Nl)T#OE&IIH|X)k@lq!^3E21OoX=R2T*y`ddpTk=??1PBuYyme{dNS=&cM?~7C-=OJV`ayjHgdHozs(bT4)h!#lz%wg4T@gqYwR<liARN(7(-y*d?Ll&;)0)ESkm;Lo*$;yJ!f$8+Tu!X&u^=i)QcVj9Fif43519<Ng3_s6g=|l&ac>9v3iN-XC}jPFrdG!$ce4v}Ds&UCYu5G2B`S8AfA2Jv4nq+jhf>fG=-r)ilAlnB5Xzk)KvMb)J)?H#4AGkrZl?q_a{#s2jkQ1T#YZd#^nC!crgW;WUmnox~6@V^4(iJ<q!of?<U!zXbRZC3-!?utAjj^`{Kf4JG=Pw6Zz$6H4@8mNyBGunGUC#MjS1n5IcbC+9>1X69$?h*g`IYP(jY!y$050UDh$7R!f~e-3=;sENW&UeAY10)`=b2+fb8!FHC%O-k)4yCVZi$y_2vykr~rZ+oaL8j<2Mjg!rtgM&_smdjaOT0|&BULB|0zn+*`zt%Vf*ac}OK9{9q=|e$~l+Z!CJA}sL;#q8Si&5AX$?;82e^%MP#J1t8j?SlBq@~~vd#oV~;t127><m4sPUUz2W)2s-c&QYQDu<N{IV34`FCf^9n_)~qluKE<7Uy?*JL<1l$bLw#0goqYP7nY&zW^^z;#UlsQHo!!z{pJp%;QHoAb_St!L|0><C-R<W$Ker$s=I8;H$?i`2jt6;5a1{MkcWW0c_hk>T=0g$@t%uk|ZuL%=iKlo2BX<c~jlc7c?1>Ls>?&VUZSx5^0h5?w$}ei54p)j*b63`K&WdI0#>TQD;{X&^acSu&hW#ptXN}pFUT9h{{s9phd(DVBGw&IDt<353F2}gA&o)SBBrVT9mKnB>X5T{|+PqWcZJr9t#LU$oXR^<Sab!;y6ek&}Lj1)MPkiD$4Mqh~c*J<%?hnZX+=swq3DS1TzM_1L~^i9b4A)St!{BSwxqgf;7|K4<wad4=z(C+!!W^@&X9tt<rq(WyjM@=%xX+E=uC?VMbG&V<?OSd_4<L%ZuMNKN_-G6ep#up}{iY+lgMM_PHB2TK6n?6QZ<FLZmn2@TN>xn?6fGan;oDcQENsa_f||h0)#CJCr0{fG8OZ)o^ynR}i9!*Hxz0i?In4Yt_fcX}Vg?B1jxXDW*M8LgF#r>1#i;-naO=3^hw$b8cgqpYS2v>wZE&Uzc6wEIC$rHl%TA1C9RZK>8Ph2Zm#eC)`+4G6whJlSSyOQv+2XU@jtg-_iU#(Cgb)J1Wk4m6?cURIA)9a~w)b<<`Gvo<E{7A{kKG?L@*76^qR_!{@m?SiOPf{dO<5IB5Bq2yLKUUi0!gqT$1d6T!_iBc(dn;mpC05mW0Tsfqa?2^W26h-eYWLtj%7R_Ue4>xpr5rIO~}?oQP3>UrPQ^B~n{Y1v5%b+1g2`kh)!+LJACTCg?}J<W^g@c}D0Wk+<3l@|QpD|NWyD?5<t84e=7YFA{y`=&y_2<k*b{vtM?r-S-3n&FI@p%XcYw@~mAZKP9(T1e6>5ZpA5KtTUu?$iskK8duY{cd_1iMGm<WazakNjFy>F6>B)_J%`M#=OA7BJ%*u(w{<TnJCLNQ>ThsX{PT~xp6MEPc~J;ZO6NXgl_z;^z4B@UUEH(l?WMh0+-=Q*Z@r~5Lu$AMEVVa@-v+XV>{=+EYyFaJ+X1$@EBk_I5f!sj$x`s20&rT+ctLJqck<QJ804$qexh?B0C2hXoGt&RnPj5+blci&C2P`jM(?V0Lu(ap%nw*VgXs<(_g#*VJW<T<T72uD<NIyr|GT;#KHBuJjT$xvA!CKQH(Tsna`KNTm3&Ol*@xRjW=61%&T<av9>5|0M)P%g+NdcJY-**k~z=2h@e(3^8pxS@>i2}uTOc6ii1J31|=$W(;b8r^m<*^%NTUV;^f9_9I;H`{#|U<3sq$ogM87W&+7+c;QfjDg5WFJ{qx<BeE3I%J2PtN(`s~->oDO%?*gky5dm?ECQ?ZLK>n_m^}jF0jtho#|6jc~z!_SQHa&^1ZQk=s9^EYl;Jw0R1zYJL?C(kG5Gn!SCpo2I;It2g(#0MTzh}i<<w261l3D2!k0OXNRpkGY8Zuc~^x=S6`bvScOeN$L-h##YLuK0WC6inmVSI@ogc4WS=s@8+^5M(WBfrdO3N6H^p&-)2{}J(GaP4sOfk>+WQ_v<IJ-kyf$6%F!63$nZYGO!Sa40Z#+zo8=u^7PHDU9CM9)Lz0fqC(;`HDyCSAqS@P?iR5UTq_hCAsCi*Dse|>9WRfZw_x%c^$m60iPJ*(-JUyPH+0j=JlQK&WUs;zbV|y1|Fx>t{K@-5;~VYE{E6l|N4^zRAGrPM3&A|OSRmBnd}nBT*#vCNNcml)5J6P?RYMD-^Sw8JNxO<RWw>x`SXw3AOXt<(8T8??Z*LANyL$FY&a|z$y2x)T-@VSr@>pO4W`FutbAI9?*^~3ro|g&6qNbUPMm_%g^To6Bo#%(uDy_rC6HctT6!x2kxsyI^e?v)H1QcE>-z_R*+rGQkb%#~ZiKS0fXX_-jeH50(6!B!U`|vUOQw@hT%B)JeeKF4bWBDk%&;Lq$<Zs%9SH6u!)ag}uB&h*X)LcIVGjRyWJy_{OF0-YvKU{GUa%a}m~hmFoacwO?}jnCl}Pa)qDER6k2nmlk+)#s_03``MCygyoTOx408s-~0FW6`=CYS|h_Z=t*J%cPw=c)JrpbE8Cb;2WC{-)i7ZU80Z%3LA{fzN4kslzjAV8c4LJ65djh9-u%IyUeDnG$ynA<d23^fRu4B;}xk)Z36hcI9@Jm_bIWq>{suLQ;6fQL`9ju}-g9g<OIMN4!eXkuo9+ogawK<>KqZY35s*4mNkP8&=ls9zEAC}kmAa>sO__`g6Ab@!O^IK50wG6*#hJQ?Q*%=uOkkOx6h-(N=hM_X(^J|gLd76>@>&p&s~E?0E9FifULP`NHGKBt+BCJmN7y|ah{Q?wSRE$0@Uap)Pq%fwkSBi8p!1Y<_F`f~!q*es44Sll}YiqEtP4XF*cT`GA~)nXW>^7*x$VbS7H^cMhcj=Ey7YgX+TDWZ;Fdudtttq<@USObsmiSE`wO_CN^CpLC;LE|WBUZ{?amA@jqpcW7#g%kJ}k3sk+H(X}Gx|%xIU|q}y^{7}w%Lf=RHB}d6)7+~;15D_3xD(mZ;`HZ~*(2%qiATR`1nvGJcch!AegNI|-)y}J&=g6OvM`6&_giUp*Csk4b>Y1ms^((Aog%F&pynv41xFPLsyO}wLSo9A&SDulLOT+_J8D`n=XL*lIb!MbQIRJ>{3L0o=KTVumEG!%jKG&k>%*s^sqAkqrzm)XqfPTtdfVu=o5}x~W0;r_6JiK2VJ;U`4b5;R4wZ}cy$BM;e<)%*THpHDSURC(DK}1AeeqSBC&&d(bzjT;%6PwU+?H6!+v^pU{8FVFGT1$NW6v3Wg9jp!2_IWsLz!H?Hw4*@fQNdZS-GuNxq<TvuwCO2zAHfXYNBB(sG`WPzfMjK6y7$811h&X_>H3!fGP4)heFJccnFcrh?>TeNiF7Yu)DOyPyNXUy*|E1izNyYvsQbQJREQ~c&5AUVc$HndyDrkTzwV`vMypo6st#wNGUZ-x^Tt6PE`!yFfv8t6(@-p(x6A5%^D|&mlV-l=rw4@IY_B$5LzzD+-iljz;e<&*4J(Zab19U=k}K|CxLiVVCQ;eMj$LvJo(0aqS8tzQ6rzeQ(v7qP>P+p`!s`@Pb$8wIny9GR&>cS@=2s}D8EPJho|T7tyY101n{0n)>RQ7z!_XgnK!0lvskJyCxaKzklO%7dDSfWH49s+L|t=f8$ycMv&CfvK6pM9UqQFK8KcQxF4Xl*KCzYMl8?6942Gvf9TZbWq?mM&55#0GQd$j=2aA-=!Uo#H>5^obb+S!z3UHZ425%v?Nkr(tHlsVFN((ckP!wa59urd;W_^<k2Y8XGW<{#;3A;q(NadJoBYZ2&ni~ohOi%+0x82h*7U*y<QZhFP?L8nypqMaFML;6NkFm+mG0FD*#3#kd<PSt{15=8hsvr_c&*1y`@N{K7<D0PC8P--Ms;ilji+gbpkTx&1+yo<nAT>?F2FNCxap%qKh32xSS!qu)1iH3@V*j*7NnHoShI*2!E@f?%J*9_tjvW#loNh&;DV8pYyrdEwq3?(Ud;@&hDCntyUbnznpimK-zP5wMnIx<=fdaQk3WX?{P@*vMKs$x=4w)biN!|lkxBuun6BU4kkltFXjEj1+J6RDaab+#6mx+S?+Gi7@B97B|ox&fKA4Ykb9Q)f;ka5OALipg1+6rv3)pUN+mDL}S+*?iALnUm9=unmcT1%#pH6d}38M-P1JcgGLMQzM$0w!jqIsvBO+ZxycJW(gf1IIiL1Cqc72L2Y$5Lp;aFx>S2Y40L-ElXBDm>K4_%fObY)r<vMiMAT{c1<P#WHkRug63G0pvEIt>V3U6oFZLsFsIb7z}`JQB<wDdkd@grGfZJXAHHVN>Tj189HFMT&a{fwJc~z{L2$zgjrclz65N$ea&*9_p^Fe{4ra`;{yGm%49Q*S0CpS^*G%LMm$J->T3ya~b2(843Ih}yz6k>|dXG(H2G;FlxuycpW!b*K)RYaE;0Wi05PHKM(TO2%Qh0fkxq3<1k7SS>B_(-SKy6douM52wdhH0<$a5`ZLC^qx=zXOr)ERY#5pSYnS<mSQBEoZkCh~a(Xm9juV*Zu2*M<u=lvB1Y9}O_1|FAjXmJS@~ENmJhuOnZzXBSSKxFi|w#11rPFfp@;I2eW3Ivo~Ibx>8Ds3C3r^v)w@!FHx(+L8E(Mn0w!rUnne8t?fkX;zl(A2o~r56F<}KNp2e(W~K_9RC2ctzvsz|HRh7hQs<MyGt&IG^|~$DO_AI-%4nAY$fyD^c1J~`sj<B)gC)))No*p3ia<_o{y*UM;m}Tkn63?zS;uiK-6EYodOAKb^JcCKJ*^zHP>$A(SwtSfU1RSV}RDKIODNNzvf^-?4mwj`v$3@974F4z1}oz{h-pAs-!4)HUP7+>&}D{IfAjcEC?qNN*`Zc<tR~o@T#Y)Gqx*IR5uxmnRax^Q{1>L3X5Af%i!&EK){1?q{q2fGroyYr&*|Zt+#Sc=9N@K&qT%9ACu_sn+}bbV~u|?A6<wH&hc{k!;9ksRF|_6zn_ja@DfZb7_We5gdhe1&h1XX;3Yg5XhXb6hD!F}SCad|vh8s@*Ftz@FEaYGPAZ*Wgkeh>1i^o=#-mePVk2}`;Pwi)Z~WtA<aOv&t^^*QeIE8ED*X)t!i_Z&o-f%hlI%IDNAy}$Kno!lDL%}{=lQs8Fq5QV<nzX#y3Jgs;)rpV3$t}?p;$>8rk>pXu3TOjXO7mUfZH?a6AY4LKuCl_ic~;OnhT*zIOFtS6_2AZFS|u@>{`7kc--d;)4rn2OVWT>MPh+bRkR8Oo_vUK$n^9U;Sx)>vjr{TdW#cTS7lVp!&6oAyUy;cDi+tM(dd4Q350myja5|!pgVv+s;F|{g^2V!*(4Fu?~pDApCxs20NLWCaJAn$Gra4H0`Dfii{I;LD7{;Tq{jusl}E+rmgr#E!D6`gX)Lo#SB#Xq&&njB)ufWd^TfI=MMNCQtPdFSER-EK#@f;@24zr#2T82m_RgB54=(~C=1x27@27X~`Oh8yN-v=eLm?DC(Nx{N@(vXsfE@p_Wg!v-FHOW;s}3J;6BFQ%N_d_|xF$M%4r9$2A!%ZmOhspsk$FMdbCz^SckdoHr+kzI#XuB_{FDaq*v-DS(du@}(Pufu$Fh{#(<GTD)FP(RMwVQYOhT9HfN6E08#1-t*HrR5dw5;2Xz3jTYoBAtw@jt(*X)lv&I0sSg5)hba2}Gq==6Az3T@L0LD<>k!}9oYh8OVeyl9$Dh*FF@Mj=&ZfN5xLkAS@OJ^)@7Y(kn|h}J>zw|BKGz?n4W08Rr<kqM1}A?=K{^_|lg)tv|(y$MzyVZ&^vma+U#!ksk%@7RPD`0UtkB>9@zGC~U~u9i^!u(Tr@0)}>v*^E}2PJ)-eW)gr%Wtn5X9#Jy=$4tWjOl`{&$&x2UF&*I4C$f3stkJN+)C>B>@|3En30%rp1OaNav9ku)S$7`*kB4-V-OZ9{@~<^TzU;_kgQAP#u^@-_zc{opiWZDNJ-HZd<kymxk|KF1tSu?IWwF^K0`($$p~NN1pxX%=RJI$4G?q_?PcC&~BYy-$isZloscU>Fvcr;UpAUqWUfG7HBJBn~-2Sx#9TA4OpKpjpZ|>(WRrh0jc|V2x<nf2`?=bM8uJxlk1Xw@zG}^3thC1$O0ilR=q-5oC`5RVuk1dJLnrYJb1fFOCzPWIY=M)+^fY;C5aubLs0enxZxXA%qwYrI~K-t6!#?n%JG8xvloFc{5pSors$deh*U0)pAaF6N%_%V?Wqs|gC?)gzIoN@dC62mDBORWw^eaG0KbFCB*W8_FQ>p&#}1)L#-+zJjn$D=>pf)+E^W+hgWyuLGKNA5X}F&&Ow5!@<Jffmk8%{=WWAAm){KuIi3fr+)b@%frO7)*oxdJeLw2KB&0DQ6s-j2HK}U_;ile-XC4BD3iam7(&HTVZ6PUo1F)nPgJ7{O+vROW?&u`E@DV!9lH|stsuL6aF+pJ#Mh9$nu#QSMF~Y(HM6%4K;&a8!<ReI+G;6xkVgpy4^)9kg6_FpR`oNzlETvj*+xB1Y4!!^<w0h2pwnlQASisF89e@oOxl8<AkYiA=i!$2+?va-IH^N#IAq<;(_IGWfzxDk9wZbYeKa`=_sI_7>T3OOh=>b&_|o0xx%)Yh+ZbmO_Q6tnF(4b3(K?{R5}Il)GG`Kn#Rcf6Twq+QH72Kq3VbVctq6*)JvT$OiY}qx(Y#rse}cjE4seUM&q<}wcLxa*_SFk^7INi%po}3(Otr!6CMi68H-#H1!dI?(v35n4BFqx;~vt(?3K6}AMk`UcVS0!_GvVA6Va2dD*J0>^Drs$lGa;N1yGt);+!H^q2#Rah-N`^Oxg)=#X9h~<wZ0!g9jTD$>z>RMDtMNJGJRTJ^!ci2sO6W&G6T_0a_JonnsQ_ZVg8^X)mvCERsyITy$chY8MmNlz{jW>4`Y|`Y7m^Ql?esRqgM;#MWT!!noLd3PUZ}pYY@d2=uPFt%HJ?WR~+hM_2+Rxk~`|NABP<W8fznp6RNRk>Rm9AtWq3;j1SKBLB2^I>K(?qi}P&<dPb$soK0W=89LbfjQR+nt{7`|8^gQ*o~fC2^E)>btBI5@o%V)>Q7E!G13P++qj~9ra`ZuX6qetJNN~!Yuw&hyC~MdjQr9G&r4>N*^uwa%pYpi-n%ic%pncwr;)Jv{EC;W;+RARUV2YY+msSQPkW`RIe-%A)C?@Sln*jLH2i`g6tKYAm<oe1osE=!Tz(>^uZ~@Y9JY+o1wJIi#3r@|;O0h+J147S{zmQXX0w02Rj`PYz(CrQlbIgdvh070%&C-WY|je*B6Xg;&6xA#G`P}3&0@VoLFTEnZ=xzazY69bdCp7Ffu_LwI0M_I;>$P2Ke>?<cRxW8K6eB30%me@sXiP9O4r98AXe2Gv^z{=j<PS<mK3?x!6|BVy_w3y=#fFkCqh2X$b#2FZpf6d_n0y?(oHF}DwT=|7f~A!dy>J8uh4{3;({_WqKL)rN)iv^mo%Ntc<t(+=q|`JlN<O7IFq?*%4}lyW+crulFtJ3Bv>d%r%b`%tt<COP9M(594MHtMl@}oTp<wuuG~}_n02?rdw_jahA=mBC*fqbj&(5KFng}JX6&U`*R*wNMG{hbYf5+f8q^yh!CjCTCpG*rb|CzS>@}4gM!Ed{nteJ1Ff~|Fq?9eN4bU`e<#u0qT}<F$Y+*S|f&yV6V16oa>&)Y8gE9;56zu)>cp?9{Yz4OOI2@}rrpyqP;!$1du0xQyim6#sVtx*A8PrpvAPsG@$Ee222B#DpX5bJdg}{MwJ9Exx!QO`yULsF~#sdtFzl6+$=|<<fL`63X9ZlJTTgem7aHBHWPPcNOUxV)WSn1zuEfRNu5NRzG|0A#V+3+4$!IK16v}|+HhnfX`=!ot4@B@U`La;g?#i5eIp2L5>j`9#OBTl3mDH)M}cQhfV8lQkfZ{)CnC0a#!$76PZM?sUhjzlrM@E}Q82w@DnD0Qfef@V345vci<yHJu6?OVHKtKAVW{&aPOr^0I|=?&R#M=}KC2fOw}pi^_9`i=wMpGO;*r*uv5M%qodSYqe~zxMjREgs(m&_q&4oBTA8!(V$Ym7J#<Ey&B8S`__#Jtv&{$&bd`UlbG`Bc2z^N|UkpQf}%kjIoKKC6R@my<72vhQSoPn@WUEXx>OQMTRSq?7evoKf5>~jx1GCIu)V14#4vnBb_}S8DU!%!9J4q`S9r0)ChR@!&OZ>9E;t*GAY<_vxsDl48nPfrnh-vS+=n+aQN~qN0UAs9(?D`|C9V5-SdLc%p7b1%0F%d5JA9Lc7UhkFH7FpG-kWjMJ!A`jEa}yfDJ;P=5)n1^TOSQbPd^6omR9{@b+3~aN~m(iRQm~JG9UyyC?|!7rG?%?7S0$&3y>1No>p3kKdXfwI7#E{TGO+2c9stYojNrxYua|gxih@H2S-LfQ~Box?Y>Xn25#rupJ2TC>*Y}QyC5K%*hD!TrpZvFkhiowY(AQPIWj`W%Hshx3I3Uw}Sh}fMYln2L$gjdDqWC7>-hwvEu71InJVdq!}(>{(TL?Q_j#9AR9dZcyA#m^fjyoAkyo6EA<3`wDyI+%m8_t4e?)pE52U@sg-BkLn87G8@-oB(2493PS$mZ_zvNfY)S%yWnS-$i<vXu_l+P$m-1z&(4?Pc0vktLCgHXH%iRo{L`pQlfR0p$_YtiGR6OTShiOd+l5#Ue2%giksJO)95j-bf7v}Db5bBUa#k=aYwh-_nj6>ni6>DR<)fpGq+U)bE`CL*b6FytEyG#{JXX>Zff!1i3%eSNZ<5hI{-wB==py6OXw`G{*-0S|t6#t+!QV@S+GomY__wGTlsQ)0)#R0rW>jHpG>~jB*=9!~HuBvtqSnU=xMN+QK{R?_aob^%QtHIp-K;DL+K+4MKr!b$Qu9|0jeZIL;aFv-N+d1d-iBx7d_)B1UFosHie~7zceBttRDD*ZkP5GeNnPkpT|LUj84@m8jvE~JocU9GSRK4WhJgi>xuuMUkCpU<TfpCfqZ2g2R;&sA}qW1ZvGU4*3jVLw!LOkf&sp3Ow$%)&({ynNBcI^{*YE5q*vS1yyZiHyC+fyzd3qtHb{iC%qRjgs2od+yQ-o{%z%jPNwcW==yUzr5jP0UbXT-C)w*ihs&x~oCj_MCtVUe2prJTMi}tg)pNN393JdnRi0(U@cRvCh?%(Rq_sx!REla36!e$)WZ9WZDh1Ew)B?s;$AIEXUTg&fY8G<QDgwW@p#ibw2MLS?C?~YKIThxVgM6@@`NQmO1>f`#y<Tu#suoGcGX2zW*i!t9`;v<m6DOxTsC>-1QUYB_ep>MB{fjugG)z15&R4iSC|jeqobmFLglo5lscF-qyd1q^Au;-vEjW9R2(ym39!qf=oTI=O!ZTk!C<OsZ{!qc$j8(?+aT>+M04l->?aucY`}TkTuYPTDt$i&nnV<&_YO-&NL9Uo{T{3QiXD0tTwbaikRJ83Iw|ud~flu5nFdHtnKCa3lpBS4-4z$G!Q@85PBRJrz<jB?H$B+d!cJgje35Ygxm!gm=PGf_8$MWKj<w>fLUg<G@qGAHI^f|nS-CfcfN>PJG$IaB&Yazq%ReG9uURI`<ho`?pBI&uH4}qu(Lasv;LZIKmblhGHB?vGG`u(N)%Wdu!9!~I3nYmAs!v4X(R~+NcwZbOEr=8Z$sGxKb;L|UoLW)<VyV%JE^K1cMc?YR8rXait@|FD&JPmS%2cI5YD=$Yk3M0&bjAA`8!bszC0swvRdQ4{#F!pai|h<K%OVtb;W0MCzu{zu>A)@+Q5G9(G;Nuw-4MsP`N-#)go<<JG;9$E+;CMh=`OaX>lXugNzgM4Rl0rEZi;lU_?Bn!<+*PYuNqoM%v@zTYIm654LU;KE+d7M0{I-gGKlMq|Q9>K*@8&>%jy&1Gd;6nj4k#oA4Om9O4ZDXPRdU^Fa3{qQU*e@vXn>O#M8VxFHTT;s_d?WrQ4U*cig&E3vEBGGj^eUuJp9kfIn7<orqn7Yl2gx=%Vac9NsP1t__ltc6$59(tg?FeTc9cjKuGWd1+5LR&3~N_^&ri9N&yENV0DeH?WggVyFd2pkfNmV``k%Ofy$0{g))!F;`~W_GgVft(z!E+?I&!&Svc6?v^$wU9z4b%GNW_Dm=W1MI>C3gBr_MIcFt(*Xbs05$`hK!^oO1O+IOqQD#QkDx}d=R9jVBZGM1Z^x>fxQ)nAS{aFm%`tsmCYe%7De}vm_Llw7YzP2L!C_Yg=LFmYx}3VoMX|Lp7{_dC7pv8%^?PcYX9E2qr45v;Ky99fKNnjrnhUi(^JJ+o>O@RY>B^?7F|w2Yw_B!c+$zi+!I-(bibeTf(v=98m8r5XGU6_7aet|Zbd>Uc#n#2X8aL!z@21IBF7Ex}+m_p%rUO9*2s*fVOS+s)+BqOEHcv%H4n%aVPv-UVW!{#m%~{-L>&{-yZL#mh-A!IjU#0$RRYj-Ex@l`)#8vDCDTfA_2M!)4i;j6pUXHP0)7)HFWZcRdw=?Q%sxRjLD~shXl{}Ik)N|yK>6Ln;jOth*h6)X`pSV(ZfRuBi;y!WiBgVomV00!xs15!+RT9sXQ_mBrVvSM{Ak$~k>(y(^<prTz)osF)NQylOiD$yIlr&gEJQQY$c{xe*D5K&~l@FTsMKQsr@R{&bD`-#Dok?-*NeTrYMDbKgPY2%y1~DPiNFwo|UWMp!pfBaf2N{DnfO;TMLXu26$&h0M13sKQ2&E(>B<Vp(4?f`IphzAN6(}|)Fq2@SoAS1|1yPnBKto~2I+X8sN!fvPu|=3>rt~yl<m*9&gh*7!PF|n4u)z^M#l%y9@hBWV*W=+N7=F<yGKPsYWQWF2MTHRv1aQCu8h{T#089wroTMfX1WG9>iX!zeYWBm+R6NT?6=HgTL6kT}^-Z2gqe3JWgXl~gk@yg?yeG+69zK!xutA<cO4`_94?+cxx8cErvV;$SSZE}y0hB1rcp!(P;&Eg+?{T7!kdLn*fs;W_1!^P-CLU+vZE&*^OgyDDdLDn++c@jfs0YPZDZL;zo=ulFq+hD>n4%td(#J#TbXZxVjO3vd`q;njYASO&TYkINQ+*Ip5yoTjNIjH&3h9QTBE}p<$WlPLqsXYO^8c#SsFO2a*M_BU?JD0#=G*YmjCZkFGj;slSaVsEDeJx$^1KZp%w<wSyk%zF?N1TR2;X}T(1yfeL5emWLP8!mR-gXxC>-ukuZJnthm=?qL=J*u@}j43NF0&kR1I-RjG+&-pxTzYE(l1aThN7eQlOR+LUxXQP!d~Yt3WZdi8dM?R9_Di<)jr{SZqY#p4aa=zXA;PjBHpF4h;+zn@LYN89_$Vrji8540ODla7ZF#M|N;HB*@`#IBX$+BZmmhg^7C*9Sj^5P(2kJrE)}M<U@kO`uLb+e27d`#b#o`LNQdSIuA2+G7mze5_4Nn?-NOpYK*;&3d*YHKjw17N>4P|s0X1c@F~^kfzXYL3Fooqg`qG|ZFVI(o(&FsI#4fN%58x>kc=Wmp;O^$TS?*Qyh%qg()>%aQL?%cmFCKaVZeaO27ync;z=+u=`ci1bm++0K!XtnHoOfR@ImTvaA4@5VURD%Cn=5^6nQ=f^;A|ok_a?j#Dt1TqvI-`iUFt$CBej-NYFqOLDnvbfI)$L6&4Ed0n6)1QY4A8kx`=O)EO$JP;%x?UyA-IDsXdg0RaaDn+p#EN(Fc#%;KmHgdIp-`=fv^l?3~OfT;?#ha!n3ViZBr<FMF3kwQ|0DWOJE3D47)>VX~#q;Obkg7Z9ZaV83SSpK3gh>90M1}h$J6om!_gP7!bC<>;rIFCb-$|5t@>pW>B5gjCw5!7I8;_)UFiOORnAvP*H7!O0E0!vE90xKS?z|3SM5G>GPkjV_Ic$q<#!Iu@tDn>FbEHG08ADdtkFDI<Q$b`KO>*C=+%wlmQoM%MhfFtN&sgP0NsdyX}MsVbbP&^Co89;?(!)xtMm*1(BpNV20t9a|-;Ao}+v`Q-8`K=pE$o!YjU7gbLF(3wQq-O!6F?TQeyL`KMjJenEsU5QKdTwfCznjV3SwiM6p^c=Ms<-HcIC|hpAc$e2GN{o<c_Sj;?JS=iCP)tKb=JzjA$b!M5DGa@f}lu=!-*b;LZNur=~Sr2$b?muy-My*gb9-<U6Di~GbM)#j7^%-nmciU=-^s%w{FXB&jAC|0+bN3EH^b!U!aoS>Bes&7pYRTiS2kEq-xF_8Y8d5>vTKKmW(S~S>`rXGwfEtY51tvNe_|TsN7dFl_>Xa6s4(IY|sEZI^G1u0r7L7qvK7Oa5!XR&uz8a^Dl`?&~g2aj)rm_uYLzx(Z$27k2PTDf@5bYfvtL@STEm(nvp}zY~`hj8yT}k!iFBJbn$w4*HIn69~Js@TT556++4}a=>maTbv;DCQ7>nx6Bg(zBV}x8m6<s<`h#fb9%>Fs4HBzCH9X1?5~^x7plZO>fSF7tqu5C}IYZj!Uf*pQQZCzS3t>dNy1qdn(YutOfEo!whK2Ve5=at6$cRAXQR?Es17f|CuIt+P*chpBHYnnJ=!|4Up(2{?Kp7A*k{F1xq_H492_mVBC_x?uqAWa-biq`*fZ&J%BI$srjQ2EXc<?qL#mI$fAi;!WL_~F5sJBO0@G3Gm+%qD=fyQPPV8Nu*QQG>c3lJvoRa1eo$-I&0;em>=H`R@pW_~;v60*^Js5Wl~KsIbHn7@yuo(=;ezS%nUTR*w|^C#!JR!ye-&(L|YRrdXE^Iw&*)aJ6aGIr_7``P`DHEw+GedqsdS$8#;zd7UP>N3@R+kd9(wEZ_(vv<s$=f5lKM%~u7%<b;^wXI{^9BZq*+E^;PbJleCU$eRWf7h?uym_`?X3mcBbMxfYSKn0D9P@5hb>F(GE;n;?pWC}Hv*q7Ub=A~ob!TPWeABsEyI!{Le%ZEHRHncB-MQ?VbIz~Z)^)ul=Q=yb{;N&>S2Hv9lV8<!U7xkLUgp-DMaBjU9Fj@G`n=9srUaG4HaF&Et*Pgeh@>PXcrQU_DUA$vP@$!?|FhQTPR6aXfWw1`4UA3%8w(mNm`z0i$#WHF;Y+gHe@}wSLn49)mCj>fwxDRKj;F$cuDtkyC-KYkQOMXdupk111`Hw)fVoVTDPmD*AemYwCIZvVTxXC%1GN*i&zM6{SPuaYLg_L^-pJQOim`v-Ngf5BCxDKF08lw7%V)mGo}~l^G(&)2nn18ek<dnzo&^i4gR2`552S~^XG5{~HZ;tZ2BtESwIIC7V|by$rBkx6GMT&T66F#Oe4k5|VkpvzC;Fr)<_ZSzE_8TJu=7eIeddEEMblE+P`L3bo)LVgpno3gFu)BBd+#2>1TK5E`fjZ(Z70lXKFk%&rBUgwb#_f*HYT%=mmj?>S7U8mTPkDy_dw@6j3{Gu*+%Obxty(k)7Isjs`k26sn5#T&X$YCqV9@S>VwqCT;=;Ojr%8^D$}>Swpvwb<-c=TC8{!Ecx5hM)HTyVbpZ*OfV1i1fPsm@#6cHYTq&Ky<b7Wp$VI-qx}|Duvb0LB338xkPEO2t*yV7ZsM}RGwJ~<ft)k+0wzZj=t6O?onk$u;Zld1TT-!ds;(_Y1VSIQVRG-JH>*Dyq`RL}&S6ly%)pFy<fU;Zids}ABCcd<8``pqirq12o?Z3ho|J<m~#;&zp%e`oB6FE(rHs<c}xjh)!lvP#nW5I2us>LU=%69rTxSibR(#^~Vhx(~YLbO26#@o)xt+l(kEk~Ns5)Hol4a)PgwWRLLj9XW_#n5F9J`B&rZn+CXl={-burMf;Aj&665I~S1o8woly-oX^ec|->#@9HRlkzl^mw`euPjjM10&*-V`k)wQMxBbC{?0U=zMIK>Klg6pD*jv*F$?TFDb(}#E0kcO022oj2@PN-7YPp7ydMQ~PKZ2;k(Z~cYDDr*i_r*O*Ot1y?>Z@S2Fyo1W7Zd&Mz6`~P$6Ve+1-gN;j7BpkP_bk^O2&9=c&>M4YG&Y4=*H{6G<_l;K57q9>y*1-xKpkIQ!O^e<i|V;fYm#at-r3rOOKQjac=mP3@dbjA2Z-OEAIOQW_$JDP<yQ@7g<m>ggz_mCLlBE-}+vu$dy`yJ(wL{YK4Kaz50Nl%o{fUY)vjRTZ1DS!;-kU!{`+IJkXK>hfVh+|kvmbLv=Y%9hqV8S_LN?yK%%{$}PBLk`4?%GRdK3ftfHy!g6mxZ7?NyIkp3X00r1${4n6ekX7tNU4XRg*4jdQOZt{OIc0R1&dqj{4Oj{J1J(TcD$OEGjauLo9P23+OTJ?v~+`(<ZCA?WNL0cIal6U`tq2b_Tp~p3WmAAQy1ZyrLoCXcCt8Ta-ZCCL}L-{o-59Mo2ClJ{#t31H@b)(bZpyS_c<f)MYqZquDQm|_^g_Kw?-Gv`O-R9m(uJ0v#YoM3)CRv?3A2KRsWTd2yVDssN7#%TMd<v56wocVoUt;bs9wj;TojgFVtEi`|K{<j+@=JZ>?4N7g!oFh`>a!FkpZ|gb9Oz5CH-Nj06h<2@oJGc(A~t00}5CnM{}o3>H`*Oba-0P-)=6U_k^2B1{%&z+f^lm@uI*fq?`F69vn(-~ogJU@Q!#iv)x~1R6LrfZ)JEr2)%?0nBn>nFPRLnlOkknI;$s?0T_l|LV@nt(p1ya);d>;f<YdJ7|;nnA@K7J^Q(v^MhjUs<p(KkxG+p>hFV}zQkH)C$45|?Ul>zb(6cOx|Eu|tT)T(H@UU$u5az=c*x%3I<W&=YIO9~^ZM2*uZ^K=rb13)eISdQTZ23UG*OB%tfr2kvhVLs%Bbzc%)hCHztxjLoY&4WIg@?UWUbMHa)dwf)GC;Y<E(f-EBET!i&%3_iG&Kd^@mnKo!O;iU<KGf8BGwG>votrb|!N}rM8(@)n7euaEXzGZe2fw(Msv_EKF!DCgPH*I43ymDC_lI+!ki<uBN*fy7t-;+nTRVn2K_?T@)CM6rG6?Zyu@x1T%9}1Rb-;RIsMIx%1b&L|oL;&zH?-U=jfY`HFFNoLAg8n}4z-6>y@|Y*IRoV#mA-!?~hvu#8e#ZHT6hZSqf+3R^VF##H#imt@S_Qx!5se_B3xU;}9k0m2&W_9Z=S5g#Ef)Zs*JS4Snp-`>{qyBasswP&ZdcG)l$&P;__+@cs5%BT_pgB`|cSi&r?HfFAAQzE$ETDp5JxoyOpdMMgw>z2aUCd39(rV(>?ngRM&K?dTx4EC;RMj_FL-6hvjTlc5pY|or?3F0TYshWmpTk<N{#&o6HqZ0L;iS8M{`FdNosS<7L*0C=-XUS!W$s{2gD#w$>xkhKHMV!b*9^4rVmdWysTRYo4kBW19Ar&?nopROu)y6F~mGx>ew#H8k&~wzB7$gjp%3dy+xURKq?Ckixt<ym1o|<jt-qto5|F*&3P+OZ^MJ<}GD66NlhK;35KEnVKG7NypFu;Ti12D)i0LJSuW?S;Ma-#b)uBN1*2Oil&Di>;rXMza}OW`Pt3mK_-@?LZkwXut*#W9z6&MU4l%<Y@oxN$SSsQU#Dv>H80NiCx$Z6=#4Q(O4F%l%(9KRqWJwq?v_wH+AA>6mWL>6SH+OO5i3P;sljrnWAsxAh`ubqr`TN>=9(;|)>D-oM@ke^C6aO@hw4@&ps!`hc1psnT|6uC8g*UvI`ZoBPK?A))~X4knWZ4je3y;81aZ0n22vKm-Ra5+Y0xEXgcbQ>8i~;?flTv-!de7&I`sG_^R4YbiDI#+G$irf;~b=+4r!){fl`+HBnGq~Eml)wxxAlg!%EMcvx#zw=6Kwb18k=G;)Mt<icf2JvJno(Z{(DQz}qiLRS3;(SGo-<jAP8JS=A*$UTPiAbH~WSjqYil|KO5^n{Rd1uGUp>i;C5fds@9H=!)S5bi*5NosnDSvReq<<iea>E}myiMR{$L$^~B9@(xbsd{*rmsg#Yk7;aYoAav7u`R-ty+Gckt=Pnn=vl7bhq2t{@cX49>P$}ISX6T6~e>;%rt2roi~ZOl)bu<oZ@e`fwH65=igU-H|6SYx}NqQ8Qf7lYv|1B-K!U`R@6C9+V4IkQ??ha%Xv7Fvn4{=>at$#b(#zge2uHOdjBTzkVGI4<STjc-e?fIc*Z+fE*EcY;fZ~nuba}}8zg$Pt>Xqs=l=h)P`xp~l7DK&ExNx}AEaJUN*T*-o2n*1bEa)&n=X}T7o^gCWJsJ05eBk_FY6RnYAsrbmZXbSsxv$pG9X8}p3<e_e<pCW-`b~hHeI(&SEX$~bp)@5lr(T$EtZP=I*sz%9fTqMPrj8saia}qk|wVd?Xyu)vyAjX;crMA7ZA?|_l0_R$MCq&b<d#BKA#)nbf;G&#;WB5KHF60%OQ~k3vKD@zRh*>2VyvFRj!?9h$I=YWo4}HHg`9rW>%`X6!Njz`7NC@ex@nuCR6=&k9M=s-O^=?(`lV|(J7{SI*ipQQk|LFUNt50G49RD2BJXaGCL5?h=c4k6*(<Jm+Rfi`9z8n8ER2RuMB0teuuw_!P@lL(7hvO>y#fmRki9`k$RGPqzX!rAVM?<^5F50LxSR7+r1Qt#*{Uu&;9GOwOiEFx~{&2jlC^?e|Gw<%A3OXfLd28oEp#dinGRut*Y1CH;YOH0g<{h0(qL`&K&DHP7F-vnrj=zgNae2+vc*Os+_62>Py947_&ZC+ox{sWY=^fbek@xyc~Da<y~&a&Z`e;IDOgW)}8z^M{+Eg)n{B6^(p7;cHYh65u9fEi!&Q*NpYZ-p6fK4qzkm{s6@6|R;UO7fB*yuqd)){8kC6y5`jD(kK-_|JLKVs)rwE#!#FJ*6(JcUjU)&eAP|573;+NK01*Hf0%&$OUFTqcc(tO~j{Ikz0u@+0990FOld7Z<(WH4!P&UDGCFWAmk6H2B-P1B5jBTDOk*H8zhL_h;J|)GQd+2x{7aiF$A%)ES=b))c1WTZ$h)|5HD@t@W!$G$Kw@T+U+qw&!@>M#4cNExg^H`u@0$`2TN6%TC`{#6p47@YJHrA}^vStL?aE<f6YsJeqI{npl`D2pAw)4WMtSvLMtjtd)v9#g!E!8}~nzibC&XyhQAY!qQHY12FoAQ)T-XTB({Yc?DnnD%WKgjIoQuw+DDu?)WgU9GU(b#zgc(ETWC5aBF_e(FTrv@YNWH#Vttb=$E7)~TiI+QTX8D4m@Q!Vb5fyaFE)xZ9(@bDsnb68VR2q7Vemn*uqE|hSesWv=3a?LXP0N3m7xvFiQPK`!wNwjSNs5+hiSwKI8U7DekHcgAnLDTLEs8k?by=8oiZFLCQV5Cl=i+H`%9lx26uIgm70ZxvvHtWBLfT`ITH7C2uL+uKsM*}{?vNAZdjP6{Zvif}g!uV++A@oiU6P{T~;|~2NDD)FhoB14I@0~Ok^C=qt)lX8I5&hH}2G5*fjJ_r`8&o*)`-9h$BpE)~__VqgZg4-4-+`%=4)Plc`c>pcbU6f7=X9`Fi;GkLts>*fQ!m+U;L6vud|=I*6f29hcP)>u1hr%NfO{4pF&R<}()UiC^l#2e2!g40nY}}RMlCePX?Tk34oWM6CcE7m4I16TL&tIZIuN9ye+etm^Gb(Uh^47VS~3cT^<EBdvnA296TQnGzx2<MIDBg@XN4|wZPgv!Xo7Q7GcXaM&A;|Y{3B#e7s%rpyrQ<%!h478MlgbaY|dUxwW3xmkCao>V@hysUYpE<V1&_vEKnzFDpgaKF*EnscZUT<0MyJ<SqK=dE1gIg-xg5rJfU#R1XzUrlY-S@=%9vxcF1!uL?%RgAJ4`S%KMjIwpd9yAB601^QhWyP<|<h8y)wf0r_&3?*+*>)LS|Tz<WuHGVCICHq*R|v60+quayDpnuCuC)1>G}Lz=`?a3vs<M&GS*S=TJnFNef1UnA*811igvDAfX%<4&@!3RzF{>)%LIKs_mxpTijXAg8BXu}gY4Dz(6w>u~TKTo5yd%*b_Q0dFtoE(2B=j||ta>My!J{~a?Tzbl|*nPfqJj?|w!-@sxUZ;(?L`cxM22i^vVz{mw9&<R;2I50!NtY*$W@M|_XYIuQS<T!8IAV)&#vH9;RFcN_^uP)n!3gTSwX+{|8+T22(EQ-!+q{waO0$SxNv1M*6ms0qr$~XgMAUF{kPZ=buY;QlL>I;TM`cfZZ2(O@ZJ6126-LQ=tt7Ie{f@^BceUadQKS2p=L7x(?$%=7B2|*rzKP2*xi4}d^uT7!=b~c&9Q|c%->Hh#m%Vb3EZIX2Dm76fH_It~#2p3e-%LQldRZXzedclr~%;sNfiTBSdr>29i4*UVCs6!?MXw?*rM<syvl9ot8WSOk5aW>I&nF)&~-NX>&=rL+Qs)uYdfCYu<E1!!PxS^Bai)8|@L6(MQyt+L(yDeQinn>DSg*y9ZKDXt{en5@%mMcufj+!2^4Emh`5SqoHFe^++2T_nChQ6C0Ja6Gu{?lKGccIQ1|6M~xN&HLV4OL@<a)S_5>^QJM;-@D8)q@p7t%QVf(?ZKpiz*P;jV{Hyc;LibnV_#$I<Ph30jp9Pcu^A!5Db2LJb@Z<K)fUzmV1TRU6+^~o>}(czGD+XW4+ID4NDp-CEp296fC0&Hk&vUk~L%hJQhyq^MLFHMK6MKD~c+pS~Fj0ZaELmf<<)Rbq=dRn~eveZr;r@eMLrFPKZE1O7H|gle&g4{ef5Y!b+*F7>?Ys_Ur$FZNWs7`;MHb-Z@KTqhZ9DBjj8KO5uFtIfFmcXKiq@v%a}1ORzQV;+}VZXqy5gItU?!@FXXl{JA#9yc?d;;$2S2KF{Z+?UB`TUH$wtHj@zI@~l?P8bHSM&oihLT&`JSN^^mjBm!gpX(K}uPVf!xU`1x{s|U(&NLP`FA?67tQkVMPWzo78ksq)c8O9OKt4&cflN$C9inI<2u^{R$|FhK>NLx!4h@qn)ZWwrj2lUVxwtftp3fyHI<$w?rpTdf9Au6AO2ShE}KhV~^hJEdoHf?7sO%1t(FsXhICO|a8X}J?sW{}p)M(v`l^c?S2?M763a3M3t>0WV8JO;WTRNoFNS8%qTlQdv^7-5&X^~8xZ!f-J~G_U?-sJVp6$UL`O+})3cp{>nI?=R#9-Br*Vm@ZRt4~xE6OhMo{5`;*ct_TTu=jw<t17P%j(J(-@(hm?Y)boL6ez>fb3&k>`wWt+yX~GW*>{>8vVkmP@YIPm_sC|0<SoyW>mL41@)06T&A)nGnbGvEBwyHyU*1F(Cut!>HJsn6q;N>f{!9oqCk|K7lqpn)Zf~B|lrED6t$o0UkU5fj&jBr{Aw+;o3KHW{v>zcG_NrF!h>|4D|oh+Hp(||g&A<agR_LazA)~}#2oHgmwpVG_C0`|?khRzy&2}`{@O?$HI_h;$?S3edD4(bV+^N<b|uGX71yX5v3I`7-%^uo)56I_|yLwwL_L1-xf0CS9!&Kes%$aPi(wt&u4WHh}zYN9FnFzliTZON|<B6J}n4Kokd92uuOHHp_TJDWccl<jpj9H$i7u36qEGBx+|q0YF;Qz)1p)}^G2M`4`xk{O{c7M)oX;sDt2;ok8`$9AK-m9NW*r6Gy$onJ0hLDvqkbAxxOD-n)`2L6x6%L>m}#8|O-g!Fx!f}|*4ebBRlGJRiIhHVCOG}mX=_&W$lP-V672GdmRl;oPw-7s<Z?fY-_UtM=8`<E7JIL&fTNasaz#%_UfT(q8bV4-=1Dey{`<%T7|t?XZz@Dd9Oe$R(hb`WGiF<AgMWnnRje$*hc4nZSCJ8z`pAGwHU)*n<cq>X?r6KKoC3Lbwfs~o^2POP<=5(jP8*kJ69OJR^bfRE%i(6jAm>jO;N=w6JQs_RdZvPu=~hhspE<dI$&TW|2iegTi1;p_!^MAc^k^FXLVpBWtAq$CV<6V~l^oa3@q6V{4ES*Z4T6mXY{Ak`o~00hJjXksA3g}71Vr4TZ}GDbJ90><sUX@cc|9IAw9CQ#f*s1EVz7O@#ow(qmDJm6+Z2a-vR*y^bB^?aujlXe4pE}t(%Vu0Fq;fBT;KVXzwvCJtySBOJpV_GM`0=l6+Dx1!_LJl1jl--<vt|iw>lmk?m)4}!xlGTRWg8ZoAz}($bl?=c!*Wh`mw8k<(bho1tz27Cj_esZ!vZ7zd>{8{ye!0G(dQcdFu$tD8$7QO71|nm{{BQpZHBIJ~mq%s6o*_M`8fL;G;9m*T>`FL?kGq6o5Y%>2G&re(vz@q!IODtTNb>RA#9;TWV;V5R>ONJ|Z8W_riz}#kuj&2uDCZm+je1jOlpWe0NbchRP?~1;p(F~+$SzzDpxtYEOiMB7X7j>04Uhhn8NwBw9kgNm<LQvhV%6OV->`?MOEd>;LjxgvKq}Kt1Dh<E+G@V{1y0YYh4YPykna$F2pF@j0Og^ZOF_82aU;4u=<};&(ZS1UnpqvZ;Fg7$m__fWizCee9wxp>v$ICk0N6JN6o8mD0HUWyMmTZ0D`I&DG(R0lrwezprt3TxFtw8R#314?@GFK-8Nn>KZD(1Dc}AFqngo={7K@E@1-9%5dHy}Z7);=YM6B)j9c-CH!VIU|wjfP-joD|i&iFx~Q*9Y{q$9$|o?ENg@#jqu+ChkML%=XN$w&y$9;!lQ4(zBZ4Kol#Go(R^sGlDUB{o$-Uo)-;q2e0=a_Wf3dc%DYVElV@-pg=ymgQK)o5m=54<u{(E2pyz--J|9t(DhWv}JWpQb7q{=bTwF?F%6hRD4Z;hlzhTlf1Fejt^SbI4!Wmc&cu?z9i(z)wbV<tR>SP`Zut&Y{akrvCJjEj-qt*?mBRgUK>D4ncEQxu-nrey9^lcD3L&-InR^2Hd!#->=O1MF+TYlzUxNAjiRRZ8bhi+#KYO1c?Bf+%_+Ix*v;?vR=<2DiC&sYG+DunHE7VL@4Va&z+kt|w5dMVkFHUugJ66BkI&1xl3sOYy(A^<NDIb>H5{)k6h2#dg|2ndN6_AInLVZ=35KufhVoA%<W@Q}(fZB~B~U&+XEQCUYkaf&LYsFtn|2eR-IV_|Z60mS%8irILG~ZVZ@HJDCY%ZVI4uC|5QQ_QMmE6H3o>z#@-^Au&c+xfXUy_@Ux}JDU<kyiiicuhlWI~=!joFe^jPgbg2o{AGqopX=Q6jwl2^=4KcwaA@?nY2qjqcYX~eqdHajb3?_s69Q5>}Apg2wJY$iVbeUx#UzSTH38`Eab6b|rV_8zBusyCvW;MBsia!x5M-H2ag23=^Z@>Hv~<<h@1TBk>Gzt^_2IvSWGsiV7kH6QZ{>^LTm?<pW-xU@Oe9`-waDXq5zO!qVV56H;x3!AZ@goB3d;dH;RM-iKn>&p9PK>R$@oqkA1OYsp(2i<3LbC7ozqBTOi6i)FN_=}k9Jm;gd=O{eiU*{SFM!i3NKrs{anuVJAu^^pwt{S@8DyyxWZfZD>Q0>-eTnbO3Dx{Mg>B;M6r%BG}J#AUmD)Q7|%Pd3+_O%LRJ$}#IZ0c!njfh}7wMesEQt7Ty%VZ*TSW7L%VbaC~xY$nByn%&OX#^mVBKd_FS#dS?VY~sdLX)$aoA-iqn(qp^<Ooj~%a##szdUqw6I+FPN*7Qq*xdPPaW~X+cXUrzs2a(0>Q>L}j;-4q1d{T8eHI-!(-JG0N#u<r9f!_uokj?U2MXe}&;DbV1oxx5VRwG>Rm@x(j+SrVs15WUf&!F6JdEdPxb!!K*uZu~^}C~iq>3?kQZh*QTpU<(T!x68cO%58A2SDR1R-Qc;e2h*AVQ$x`CmdrMIj&{*E{UiQ|_gC_UYXc){3GChbJX%XO)qluXkm0R|Rl%X?v9tEE6EmCaqT=OWAnb!(jUo>QatY5~lw|%e>B8uI^F~BssjUklmIh>ZDWgq%nJV$XHMZD_bjM-jk!ch?lYk#{1Y>p1fPxbdfE!HyuFw(xP2*&F5CO4_wm&^0zoo6JM}&mM&;0|5Mm+OB<e0^08zL2MH(%($$)W7+ruprF4^K|A>L$Izh)IF!><1G!R#di~W@SY>T*ZRW>V8$kh1_T1UoXUf(-ltCW}Qav}-nhW_k%OAJ{6b`%rPEtwjyU%>A&sNt7R06$#u!Lwgpd+X+Y6tyLtBnQFxebwm6jiUPk6S_l;5parZ+62w6p(p*Nr3P|xOk>Md?m2#)cX!mK7ft!@vzI^&CW;lU^Ka#bzTszuA3((^DNKCdU+@XND&&JcAzW{U>wUUVz913Ow`?b0SJRCa#1uG*2n|`R+i2CneWfv=49s0ts8<uzQVe|I3IPgKV&>(kGm6Dl>_(Ss2Fp8-`{k4mi`H7xAxkZ*xWxe<kuG}c<*3wt;e26A>JAj>iL*2ka$!HEG4~Ce?!o7eA&~&*4^Gi9%T0eExyLy9h&&v)9|C;Aj<)d8dI&4;9nLTLtMF|>#oZoH;&Z7;m-&s7XMf7lPyV@6;?f8H83nhm>&pj{RTJ#?x&IF{V4dclD<ed7nrwwf#f1k1+Z;JL85zr!I01QH&Dl;kCTG!oB(V`BUIx%Jjdbvje#407G~=O&1YB@&rr;bfjfaL|jM~G3&jkx=*sHKg<a3crP6I2spk+A+2wgP>c~2T;E$2^=vp~FK_o$KD^<xkYp@qUDw^Q!H)Ns<^-{E|<kPt_vUml%=Q)Wc6)3Ds<_Arq;dP(Bwb@PkkFhDR`s)o5LtpY7u0*(vpCQU7EB31Q**gZoF52^FJ>GPSv!%Zc{EJO15p^zkDeb&>f2>yPS`>d7Vp@{4!LmsW?1~66$684JaRVjVr(q;+JB+vf>aXt|6J$4)1;QiZu(qFqW_BnWbyJf*;jq$ah;6Brsq}#zF0>byDv52d1toK@P!BU0-cM(8C>yRpoCz9GJC)UoEHAxSQ$ecA1c1i&d(h&f-^gDLf;aqwh0plsEo+KpCAQC`_E{ge<xMX$V`W7G-jm0K%*Zu6h4ConQUF{UQt1bMWA9Bh!3Lwq9jcz+!#bAWT`SkJsDy3+QSKsg)TVn-Ua>J_*wv+RHu^Q;b0fz*Xtw<TUP12d^6#6OLl!J!I66>+~dWfCWaMS>Q-5<}auDQKLmkFKWL(JwGWzX^#FTV@JCsoig!3h$UGmVw`9pN0LVo0Q5X^tIHNp-eIt#>0fTzc2Z<8u2iNslbhLGW@CG_*ATW_D-e4P3jOTg95x%ok!@Bfx=pGQII2o{^H023X=h@B^eMIy+<nM1o6EZcHIpmffl`e}gN~BIm)VHN!Tac1YsWMr*S<2JV8*3|`7gwC7TBhBVqeuCEE(M8j)p4~&5XFAhCgOBX^Z(6{mYKU6);_#aHt+!sd?&K|9pr>eUf7S6Q?<*@lsC!h8vR`%@bO|&_`(`mPY&7pfz#Mkl7=dj&UfvFp7ke)qZg3SF|vpa&ilhe@`Uz-&oP$|0l9`%hxSry66iK1kGdaj;O)npu)NmdH-?@FGxu|2lCEBYvxquZhC+@jHb%M`&TQS%ka!lglC*3kH(+Ap7Zo+1DUwZjb{Pv9gg58(KORVeJI8N(~EKa7@x6KHMq>%d|p6U4k?Rrw>B`0ktL{Pje#w;x`f6UXB|tKcjzSNo~6;$~Y6v=lG$HgP;j*Nteh1-&A_Kg2jQRA1noX1A{^xn<YBrzGWqfEMN|=~j=zTrUX}=tGPc8JzT*lZ=$e|AzzARFWcwUKpC4GRL~mcB9A(qf(=bk^E0#?$V@4YdpX(5o1>UwUp5(saog5dj?!Ox*uMXGyP*@32??MzPpmi3h*$iOa-X#>!u>KHZtsc4{s^7O&zJgu;*smyrfgAh6M-ulUpJEfn8dv7t@wC!3kHR*iy}WEt3%)*>R}}h|kCqZ|cNk_Q9ebkO<oYPUUY-HA$aWUs0+*@5f6(Jn}2Ydb6v{paN|?m)NLQiKlq^azlx@xx}C9*9<~74#z&lk(liVl&xJe=i;%1gW}OGBp<rn#Y9#FpJk#aQELV$O<<;b=nPt)O~+igDmdYk-7Y6E00_vHy6DtJi}Zu+%w#RnAC&3ivhsb1?bx60qAqIAf$*w$Ncjtlp$WIuZAbvEWUb*wC8tL?r{e#kUE>3g4`*z4wh$$~xG&u-qP*{;+S-eG-5S|F4pAEtvJAv1eTst?B}Oi^;5s&PRzr<SZD~XtO31~%KlfxE*64op=OQK)$gB^-A426~I?~$Z0N{-CZRiXgv=f62X4xscD5F&(F9DOiO(nZWVV-gQyWRHhxnkoraKwhBGMm%Fy5j!{h@P$9PZOu`ti#h1IcZhx=?#P&63qJ^R+)F<pR!$_S7yBokQN{AsNYER9vf%9to5u^MlZtuzKUjOq8fMFHJSp)nQd4yRN0_*bme#qzL~xVhDX3Aa;{=unhDTU*k$&IW|5#l^4s|vTyJj>B1KIC*YGp5fvB+h|0O(>NY;ocZXiH=kqKR7<2|`1GNeh7h;9^zHV*gu^hPgKVm(t?kwCYd9m|n)N3ZkcFks`1syyF-8#C^LB~)Fo=pkQpmbTvHyfyo~Ma-Kess|@(LmUGb*SixL%A74~P1Zm#D@#V=rQtmgN*0sO7Pu?a_i;#(Mp}?dfDkm~itoSk4(&7qPtTDf#-Jyv`E#!F8eXsArz5a@zGEO8Ej>!CUm$)P*JcS$&o7Elg}x*AP)K}Aq1+~^HBwKIFrW+iu{cd3ZuO96Og<^NDfFqru}0gnDgBP-TT6~m0brT{BfN5(BpIiR1B0kDZpz1ik;%>lp<0}R2s3@|JLh0L+kA_B8Z!KBKl8*yg@{jiy<jn-2>^B$X#(lzwW~f3y^-BAVK%xTZrHEDX;+)XL_pPLMmJ36Q7;lG|0Vrq@#~ht23nZ6-$B8QRMFnkQ!YmCvKR{j<=9u2HeZ~0EU;3Swl`VxXZ<l4DP(-;H=pEnS#oH<$QB#oYswf|4xslKlfsXfMt#HBU>RyxjoGhM8qyL;BX)BwJ`l1db_K`WDef3gv*MeT$F-i<K`4Gp;=E*&0LwGCKtsO0m4ftJy%&)LUues*Ly9b4^Q_@%asJg80n^MQ3U80@fTp?wCzNm(fSPMJ6+^bQ5_?rSZ)K|O#er~u0hn?j_cD`0bN3I7onq$$cmo)L(7^pc>{!Cb6hyG%y97CTur}ieB!)j|PjOr+5<dvO3{xm@PhBhkez9xBl(CZYEw-yX{Z;!s{5W!$#_y&i{uzmoB&OLOX4=<{Nod*h>TGiJ!Rdj^GYQgJZ89j)-cSa>mUG?WUPsbO8-@?jE{x8=aJ>E!M+IC5gtrg7t=H!L7bO^Rv~|a*f0pC$gS_Sq@(zMux`jw;Sb9lU9CRtFzcIm+O*`)sqeOw#!c)BG)v28@K$Sa^kJ@FJ;Zbs0G<S*MLoFaJV10r&fbl52(V@A$oeGq(%cuBj-eeO9mF~(3s~`@H=6N%W62rbd8pY5d`N1A`4CP_ekbY9C3r&k*$5RBfaSle6R^%7~23b^;%#BwfibOm!;yiBkojUMaB7kn6Uzr=W4VcGbC41_`>n^Y;jEn=tcR1BW8B#_z$&`Ewz0BE~%|3!+)19btt;3XfPp<O9J!femR%;fuHIaKnudiXw%gl{`;=7O&uyYgkQgf$J?xq@kpkEevIk}B^8yCH!=X1@N(ldfE@4sqKm-AhYhnc?syO2Sc#k~dTmJ+fT4nWXZs1{V!{)FopHs2RzyC+X~QH|pbFKP%^Y%-+Jq}rI2P(mJ_>@5iK=8gYeRT-MsJHks4lYVkj_SkIOFQ6akyG3xKkeVSAfZ&2}W9qqT&tyTl8LW=V^9jF4!k#?--w;OrQIU9hd&L`)juh#=|KB?E<{-(|L^YGK-N1+Pj>OuL&wxZx3Xz)y%{tXt`*05T=>7}|kj$fcE{T}GH47Dhl&^iSw`8T@XWMI{Rg7%Da6fCZKU|Z$L2IB2l5~H@B46C=WwB?8FqZ7oS(HcpC-eW(7Lv5Jfu+dy{ba!S@S;9eS9;6`t~ywNnY3_0F|re<D4^A4VN#0(uZeAhPpT0}hu!jyfSc7jxx8A8;?gmD{A02sNnEI-$ie(Ef5@f)+M2fpq{iCgXdDEqQY$%)9&y*^@1?H@oiAX3B}u$l{exKDxYpccq-|tNqJvkPYOpaq>nW~WY&w7TgN_2J)$nU!afZTp?3!T#)Avr>A@#&p#JL*z$?5RJJw`{V6{oPHBK#0KoqpFLhS}Ue0G3))WK|?}m}*|KOf2GY%7DVyI5*w}P0DJ4p%#_C=y84G6gtF~P-s`Zw+0t?MK@b=Gr~n%^Kj&sK`{3g2kfWzgTk}4ou$+J*Rya|@{v3<xil>;Dn$|(E%$h<AC_Su2<z5*<1*HeaQ2k1Psip3MxDeBYG7|Bm5xn=WCOw}2+Y&m)1pToU>IaC(#-MX0UL}uGBCqT=kp9s<^F9J(x}ftjg{+TpO#%d64LvG8gB4NHcm+4IvyIr$8Nh2<~{pKYC-Q<+q?P_hk>9YHT2q~0D#{{cII~0iknjLYmgn>I0VLoHakM0w*&w<sSm|B9pB)1d23@=G2QJC6$!C;lAmY6+_6vu2Py`@1tH)*B9Qp@nr2WjBm#<X0%oe$Kn<&~JO7$W7=668;6cKn3cLXG#5^P)*|8cHa_<*vUN8aF@#U5Ej-hGtZvM$-&6r~`DDw?V&39pvAW)=V<w2sU5ytsCDL^oVAb{~Ys|>+EFO}ow+(W~{V%tY;yXYLVGVH|J)uTL0(^co8mcXG@Cw0dkXg=N(&xG&egd6bkSq44O@K!?g->xmItq;~WCb*s+5XL2PpDzI5s-OU%*gsFAS<;+H8juwtpQBcuFBa7Hi3{u&4s*iZ%EeX{=d%+DsojTDb9KW3?P014#eZ|Jd;F{Zi{z9>TJ8L?mLxY2T}l>V){masFj>TmEp-k5*waK=ey;)QteAd$qcmujcJLF45Jv6Z8#IpCEhM9GMWu4Bw@&swL=GO2Oq_E5UVxUJs~yJIGS-T;U(%)Jc|X_53Ge$tR|q)BQ#lh2p3;+Y8bPAJB`-3tg5rkqq?9&qD+2sU4oe^EFgX7bP9W@@3|}-Zq8qyjq|xCu`GLUr^9c3HLTb%O)pj{|8{Eh?<82v&KL#FHztS}0WdwG*o}W`9=ey`f^9==bDKdF19)p`s5>UR3a<|J3U`Jl+Vx(Sa84I(hOR5NnpoqYS$t<Y`ILr?F*b125#P63OaFmpE#vE`uzHD?-LH)qanh+X88KfBZ1EK1>2}Oi~FB%wz77N7P>gQd+KUsiMiV4f}Nfv-BVeqrO-ydV)l;?k(%a5C6PgUP<RKhYCV%Yx}=<<Na)lmN&56$LpS%VB$0~V_&2$7)z7WjwcY~)8YOXe`4c7vcA1BozZ-6ag>R#1`w(ffH{F-J!33G!n@slF)A*zQpj5jhXg@ZqgEf%Hm8^Oz`2E=&>vtl6<NlM3W9)8B5Caw)p)?O{_b9{_nS3rWA^e4`bZdAe3T^m3jML>rZgJwaEYUcYAB&c{V7s&`;cr5lT|?Y|aHx+GVlkv6ilpy~I<uMA|3sHbov7t|K4%E%aV<{cktV~T{27h~mHi|vT*<Fvd*$!DIj<Pw*2#qdQ>+AKT8CYAM%q}O|>lg_}TQ}e)195&Gj_Z_zmH>ObXb>@z<VwEpXJ;?JMtPAcPbyLzuqw9>!M>C{{-J|!F?i_Jxs7V4M0IJYmxQL%FZE>z%x0OsjYYcS!Oe%!qw_nk_R&qQMV0d|{={vbQ-g>Oxj(dF1T=TcxMOjluVxrhN#0}i(2;$eS!SiKI=s1B`>3%Nf6y~V3AIKsJ-~|SDe_UHnNf_{HexoaZ2ky;Eo;Wmbo(hCR^C%0a&f`MBR7Nt~5+G6gvicDr5d>C|52V&apfD03UoYjnl{!q)!R^C+_u4|tv&$e1l!`hyOro&t7~!P(LM^=s+OC-J{(V+TN~CnTR86x+uK3O^6RAESjwH;=*|*3OQY<7!#f>@ZzK1QSx4HcsoK?5Fr=c{hv1%1vU{{AM{Nd8j)&qC4%z#qCa8`XvS!J=@z_QaoN^*D8eI7Q>01jyfg;NlynwY$*z+`>J8-j>%&!ou}Q$;XKV5*{ElBZroHB-el3&Cc^`0l^k8XC0R;!%u|Hr9YyNDI8PGnrj4$%P6z)n(K5-`P?sezvvv5|B8G$NQx~@WGP0q1=>*$1On%{R$)Em|me5Xq?QwPoV+QT@wr;*JMjDBPb(fmQ(lwNpS={mK_|6a1xy2ghw`Dpjx07zM9Kyr9QSK0nP_?0E`K^qxWh^YPx{bcDTlggK1}2zKeK36-Lb>meJYL*pKa=5t5~0ORZ>QnP>aGFsi^(D-g<N8V9nyamkL3$;^5!psoUqV3fSQ64=hpyOW;QXAh8ML48ZA-5YfU*n{_XF^B%1SCI|0z!#nS3Izu+53MPIqMci2qXWJ0r2b=)n~{!T<c&t;Tq6ZuyDnoQWSHnsb%#6mi>s0D*)<~t(>vH0b(5?cvydfPH7LEhF~A1LD!t(=2ErrvhD$D^z%pRiMtB6!^oaG{4phf<3qCkE!Muk34(WYGFZyFc_C_=bJH(UA)SJ~p6nW<xOoNFZ>840#fwcc0nC?!S-T6&JNM1ovT>KH%vJ21t4s6UJ3l$_t__#r{T9lrVF9;o4d{O9hZbf5!3aYHt?QA(Bx7-4A^Z_>&g~Ok#r}9*y`GuS9`}NK2L%BDG+{^OG;PUVw%0C}mo7HFseN?)UH;6}~PQ)wG!HRjTxK3dKIk%jUvrI+R5XbkJ5Z)S8D2_Lb1OVnpx=?`a%wptDgRrC1xaMi!`B2DQ%&xgRfD8gW0%8QT>l(wuA=2YwKtyx4fxE;HnoWgC4o`jL1>5938+3gnI11GF61xhpVMI?41xgmUiIdDaXstuiGl-fB)?Ve6heZ9f0bVv%mw;EP;uLIrPas9|O|kJ5;Z-|r5C`vWmUFR-ib2Gzd7hL38Z^F)Uf~|^F#-}6&k)ebic6;pWB(F8AiKgS!W=jz=Sz7C(GdnJo1<zhl9oX9*hJ#qfIv>RtV}KJHCxL$et)M<frOjF3R4lcpTt|9(TD?lnyOPwkF*1gN$jyiTnkC)heuy*$NPk{Ad%d80nCRI|0~HQZ*l`tj4ivk5h~GJ-e>{jtjy~33%Zuo88C|$7?7Ai^n_**dmJ0fu^)Zcr+_aDAD33P@`>*Ip5QI+Pr|zBYAwKJ!so9v;bpCBk}(ieHM}vGyy3;8r{AUnJ*PNoKe=3h39;xd-<1%E1y#xGs8jbMZO-<HEl$<rTD-JglH!~+7E@m=3u}_TQaL5VN;?7A(?SS9pCwu&r-L4Wi9<17Fq0z0wzI2%nTa0gv;B{DAHne!OmP<*fUwA|fA~wFt*eY{+?0)P+6||7$d@0>b-!*tHa>q943^iNYkgSsn}{J=p(wLt^xzW!q?VnG&`%*-v`r?cW@!@#5J`)a8~9K1(VgwYK3WkBW43n+1H9(-Nbnc!S=VgKQK-r9&|l`ozvvx}cY53;k5wG3dcjO86yRgos1eLTs;&6d=Hs3`tvGT>3so5+yO7RldD7#&R=}vk@89qBx0xlttWEqi7EL{%&XBs<Ww&cWm!%g7G)yrGiX(0sN{?rR1CkAmllH=P7*%-<dRWg71xz=06a}VSstqUJ&_V4vr6-$lv)HPbCPYx4jfjTu($1SRpK6|bk3B!YVM`=@g78|UJ<YG`FZ5+(5s+Fg)Vb%Ze69>GLMpmW7Br1ukYq~4V)FJt!8f<&!rAVjjM_hq98eD3GxIac$y8DEO2C*(o*u7e$&E*q@m3wxk*awx(vWw!u>m3rxDCXM8KaJMEWW(2d~3Z5-zz?o`vCsDJu2f^rWC-+N!ef%<H81pLy(XZHYA`RIMyI6M|f;m;jO{{-X}kx5p(J!Uk{1GiH^XsPbXQ@W>8|1N|{{sGRCAe6QcEgKk#qwBLv{hS8H3xk0!MZvYzYpdw@|rjBS@06`7J<+Wt1vu*%T(e~{taon6bluFM-J8=L9I-}VLpmi<aOMWyE2styQI4s)@>1=FrcuYWEIEXh*ldmYCz65xT2PO2Ww8C5@Q_gJ=9f|RWRTA-=c)(^LVA7e|*5+s)S`dR6GO*)ytIlyv`KEHnf!`=%@X}F9tVq}Qs4Q;Z;TF8lM%y2joRvv$BLZ*}ji1i<anX6yue!T@PU@BSLh+w=S2OvKEEfXC7VXZZnJD&Vju+oU2(jQXR*3FpJMY^ONrn8_{RUE9%CUm5mimp^>)Gq+?Ks<jMUZTNOH-lljOlA4cln}s!EQd4z|2k}hV%F_dN-8WD90Y~0Pf;V5dx}xNulYOB?rsm>$=#sd-x9^VNs<z5xJBk@obdKKIVwcEyVNzn5H~Hbm{7-x(@}eglV~dtKd8v4z=kRDr8`M61}l-;MEuoAs<#m0%l?>*0<)-La?L+^Mwu3FSx|Kaw!npUp?f7d(+dN`K;T6h541VfyL)^<TnDa#_4B$Vt)V=MiP5dQo;hq^y-prOcaXNaBF#x<#y83`d@bNOzN~!-YpsYPuH)K|U9cK)86$xrO=}X?Yj6?A^-TVF>Yj)enZ=oEp~sb{Romx`@ta|({TQr$)TfnBC^ms1G$X6?aziNDHVOz!c}wtnBdxU_eZqCC0*=2{fby#P2}dR5d_^;^M*8f5JqGG4>h#K&O_(1$mN+t&@z4kGDE|Oz{Q=s|So*0M(GPG76&!FGm}0o-2GooK)0%XzADlNmny0jZBR;=Qges?7Pa#crt^zjyEqyOUPxy**NIyC7*&C=z_}}GV?zUho;XT7`=AI7N^Q4K}k_V17E-4rJ7LEhJQ@_eZr;#IQ9YQ|}1rgwiW*7Xnli6E&`)AMqsUx~pesTWhjDemK_m;&>LRC;{y^Y%z{tWYpVA6i@8B_EaN0mbg;lHQC$mHIOo?+clW&^$nG9FMm@KhFqI1V<JDzRaSvB7*H$ijuVoOuqjUNCGjVNM#ol?=a7XGm_L`!SEA?Q^wmlZ?o5U!R}}fMN9o97qS!Th{F1$FpgeFfc(Tr+Dn8x2lb;{l@8d0m$<x0Dlye1&>ECEEf+$$dX7q2WJgO&eY;7WNq5iGHX4jE~Ju$c^5(Q(9x8^Kx2LVHP1FM6-Gb%^Ur=A*t)r{VR2W)UPQ#@P09#?TE5%x2F4>W;WcIyr}s5WGhi98x~|zPr^2|B5&~UHATy1&%5p4eLt~uhIlCsA>UoAAT~cmy84fp#_Mwm;0d1zm%^88J%E@<5O$X&H3dv2QQD8IL?0#%F?XgwdteX>tB{ACScboJQBlye37ZEW|8Ok_&a-603*(OxdE`x!iT!gdG@L>gF!=5W%Hd3N#>?kC4r1Mw>y6Dwv5OJL={#$#XV;66OXQN_{%HuRDw5~%VK4SX2VC_4|AOTG+Fu=s)+U|<tUPe%`%B7^R5xHk073BP+KJSe<%(JSF!u30{S^xVRW_+RUoj~yWhf+wn_F`wi^Fvmi@7LI7opgyP^t@3I@*FE3*dSF5A$+1(&}RB4MYLoKjH#$mDu~2lZmkE-%z2K%{tX9kI9raRKyINUrob5hBZ2N`FAwPE+!)3}DvT+7G3d@$8;f4O#-?hzGQi&VZr~A6;oJ*!GYc0XERmFuyD3rWl>=%Xs`1V#s1Df>ufd^(w}P9nS)>Q7y;Kr*X=9VPHxBgnMt%dzH!{=`Bl~SE=@S)nvY+H5iQv++LVWx%`+_#sf6EWm4num;rvMKm@4vD&$oqVsz@O*ATp$b&k;m#f9LDnq9JEh}T&_l2wlc~O<`S4RI>Zjp!WfRqg;4;o$(<2Vq&#;U2+z`0kTcpEfW6fsBJ1Uo$!8$rmarQGS^xfMyq3DpN=&@j^r$R4wMboYM<ZX$DmS@PV6uHdD34q)VMv0j%WkN04y(=@W&AxpDp{kxy@8{4Sa}xVVJw64f&4`e9dMsuVSj&%jR5ujU=>+)Zyl$(Y!ouA?^NDKqo9-phyukL;ZS>amk(2{+PMa<sO1FKfjl`;Itbm<)YWR=aFN~)KmaBn`vZ3Cde?^Z9g>N-r5;R~aFr0rhjG}P__?{*Bk${~8`%pbf!av;ZEZrH=Ii@bdg{gDZ~p#_eT}hO-P9z91h0LCys35^pA~mjH0j9IF0B9n3t0F1J>I5^YHy9i2rw)e{UW3p(W0lP;@bfVK;BliGF(UxZo^(kbIf}~oTSV{rhaWX)QPDNge&YLOsC{d!Qle|)&#vGr9v30|5RNFt`;|WsH&%QxSLA0WhEL02MlH)(+$>gF=X~vB1uU6snmK|PPCO6qGRc_CoJO~ier3vIGmuA@|(>RjDo%of5@u`4+WZl_DWvAgrjK<3E&PZ99P@zkg*~$Q<)WMnU{S|&$F8gn$FCgq=~zVDp*39WxgX_TEE>Hx6ad{5Y!tuCmJQlPg8^LCWUsoGpjc6=9`ki2g?1M6Exl5gk1UZm<&LX1jx>B1k09uwU7@@DE%Rs8<)RQuB0tm_1)r`SUvu^G|Y9h$$PmgXjo22`TxyiMM*+kQ8?Fy_XPZ!m8}I1u#MLzMU$SHydop2){aN|xSle^ix<%I0$%ITlz;764v!o}8ULKXxHlc78OLvd*cps9xDuC0Ef3KD|LZb?z*TV3ED018B#MauCy@;4x%h>K28z}>_ft*_zxP_gm+Zs60opGs$MLZLZr{X?mc2<HCs=e%1&CJ!=dhvP;(u9ouj0?$6Y{@4aAA?=9MWa#*1rmg?%i#R-)58`BhucNCM5Rh>d+j`BQ~68LKKYXRAod=?wgAVgxQBB4p<uWy+nd^7$fT4puwD$UAh6;hrrOYMOb$uXSh1MIatTv=NZEUA_G@w6Q}-v8WV-4r1re-Y1BkB`>;ju?T!cse;27lCSCZrY`=clSrIf&=@a;#Ux0p1zWFakzl*~r59b8=OI|>BVc9ZTlCDdJ|N4~C&{*1Nw1rxPOV}6$kqg*XipN7P!7zCO7n(aYCevv2l7XW8{EZSK&(>P#hI1I5IlcLj&uze3%lYhPAP0LU50S)0>Y3YN(hn@!n@bwym`lau-;FZCy2UM4+6cWc=f<Ol%*XB>7?c|#z{!vfr6N|maKZZqdkENpZx(W}<g?0!s|vyr4R?Y7W~Z)nxyByjSiHGZ;bNu6Hf>q9U<B<zsz98KLpRJ|r(&?k|5Wek@1$)d>L99MZ_y$|H@GJVVa4^`Dp8(<J8!)m9-5{?-T7eI{$vBMS{ubDihc&;zM|X&QVD5N6ZMcjIQ4XVb3Pvy#qy;9l#~gV$Kc7>6z;G%gBZkXbrPe}u~Z@=WGx_@=R{fYhvq_4vn&&#Dj9K{Y08S8`c#=!gk7p@VFMQ(t0i>gkmysP0|=sAOI744sVuO8KzgZ1JnEmQ?hV!i2^Ia?GPa_ox~=0zMwQr!jWznwfJ6ct%{yG2XItlu(AX?xez8>!1WdGT*V@Itf(DEtE-c!zt>W<IW=0Oj>FG@O#^W0ON*Qlq_arf6sV+E1O#+!@I@7vwoW%{_OWF8@A{Weez<W9qz5l=*5NS`uLzPy6Cu1<cQ)&AU1%B1A&U90fIMTm&fbR(uqx+Qw_rC}8oq8Dv0G|mTcFDAldaS&;xY}xxcPN^<T>`ajD|p#`?m*Ct5K%oi^s0;x#;UH2IhbT3+Rc?tMxnkq5P2R{^HIBoL)j4y7dZvvqq?G#K9R(T+8WwOq6;GXHS<(GP&_S=&L57)vL9T)=fqVr(>aNA9}l1)6{T3Tk15?jIz<{BlF#-x&m|5QVU6WFs!*w|2@kw`91P{rL3M@kq`>*$#=gysf{X<amcA{TxZm(68b0_F1K#wFW5O`}hct2lNU}Tw-zLL*{1g*Bz}`5{T>XxaV1ceh5cR?cH@%dB#TkiCvoqTYsTwNc2k$_-$?CkDX$<|;VeIbY62ggNZ%!zBId$|G=bMoDsg#Q`20JZ@C|vMIcm52Y_Q4afGUml@I|hT8LWe>r*Y4G4{WU5CuIj$`?u+o7gZM&5_!#g2cmw}0HzJs2Ss>=WP?TbjOuyL=%(BR{Zy%flEtTryB#^a?>ry&`a_MhAHABL&t}4O1F<IYvO=riNRV{6SV{~5UcnQ;qgwaUp80!bX%6MvTS4%}gYnx3eOkcQ`>Vln_ltw*0ao+MSR&VKt!^b*;Hy|>J3;1VM_hQ&;76P(k8%<~SwnrRjLo&a_idt*c4otfhUrQ*$kT-~zF<a?28J?Jv%i)IhYxOoy&ihJ9Y5tW)8SzcKfw#}a@jJQL9)ag<SMGp9%}}8Mf}yb6+kP^YYZ~8lw)C#>yn>s-mtwdMJcBD}l*RPn#HH@)G(C-vnd>Lp5rBsEn8aEyL~7<MTyuDxFeXJHg`QO|3Ky797x`ffy?58Zjt3qh2wU`F>wWq*rSriDS)$ApBa(6l1a>~$fr-o?^g#k~Cn-WZySL_OQ1yJ^S)P~p$y$rVsVCYdD^i&ylR^wG|5k;@k_Dv~<#yJ95E?4fPM2aJ;(`^@>);L;gggAnr5TJEsQQNlb3uEfYt+zhF>)cj1MSR`gR~%ADK(%tVFa|ZO`;poAVsZxrOJ+ALP)OdF@ccVp=C%#5(@KNB<fUaZzePIx*ow%T^Y`;GBXKWNcPydubNC0>F^*?#%U=^90HG9&q7~;AH>&mFycsEw~WjKOwi_bpoFxK6=gSAE2}W{rjT-`K)_o}=Q(w<wR}zRTp~Y}#(v8ApplDiDl?imsu7HCx0Onp&qpAGIkX5V&Y2)SVI9-4o5is3-ngE`fZBFC6x*^ex$cRu97DQw@#PzX@hLPO&te+}B9MZQ+bp#@#J&s`Ew#5C0?twRMU2o?DV2o{#cXO{DA8)tOVEvGMOnoII>Gf8j~)9<Lp)lBGAX2{WFq{erhG%-Wk5?NDWbmbd1c};DuGf9M#?MjBTbcNk~uwMuc?{Tw2*8_ORKKPUaof6y`#Y`js3|l!sbZ!k&P@hf*kTO>CoxL7I87+F?!T<N{ZG<JIL$j3Mu9BB)oS33s6K_(SaFL-_8irbK-+06MqLx2HTo$8gy;CNi&0W*EWz{nS@yQp`nFDnsnMi0SQO_5C5*SkH}G+1sJcX_5@mXa*i?j%CWp!`BV@-82AqUOOb1mI;>>^?Lx~!Ne=vU@w26QZmg~W(nqZ$UlauA+<n~>wB(NzoJDAnFmWocnY)%Avy%2dt0<gP_O@i-B@hafgGwEakBLFJ`0Ur8W77i8W%6lWq;slhp!P;^>mv;LC>29rpBC{n$s^m(KiezU<1M}+8|iZv;+jrbXhuKVOz%u%gp+@<4MH_*ov}@aV3nG$XN@sL(=OoK9&aw1SV|YzZGIz^Oq;o{Dc#eJYx(50XVoe6kg{yniAsRjwa>_EsdU{8F}jNZkWVlGK)`4Zrw|r4IhFGG@js1HN7H$;T!b{IBabWGBT)v-RgfwHcyM$KN2(YrrR(flik~W<Cm8!M46fUH=RbJi2RI&$B_QbLZ*HYSrM0+F@vy*jlP?4m?czkd(cE=F6(@*%X;cb>(#SB^KM@V6A}q}?8H1B|U1y8`3UW0gEh30&H%Nc9-GHOArDs%TWS5nG|D!+#*RWryBWCLy>Hxy7%^;It4%sL)<QGPnyrw#2mznQ6L*4`k-hfsWgFMjfxwIiU>HN`#d@zS+ni(^VSiDiF(@!v0`Ixdl9X!M^w(L?NB-b|VEli75OP*ehmQU4K(q+JY@nY7E_g&@mS(Ptt2!GA#qcMDMA1nfEw%ctf>QRHn|0O+B7SE;_@R9W3Mxu&~Ej<zZpzm^IARbPmF()(tv~x>B84k-%FzYw}8_DhFr&59d=UE{)pj4aNbM?Qr`>KQXntjkdHx=EgjgW(qqq{$-G&&5zohAXJaM{uxtr=TWk-tRG&J%46_n>N#-^ef-G@;pa{N9r3b_gdVWB(32_JEJB=qUPoZ)0enyH25Hu6>fnIi9cZm!7m`5k>tzPX4B~`v<-Bm2%H8RC<HAE!31_x0Rg`2<9L0>pmY<as%@ImG!b(JX=b8<Chx_k05~f1gm*k{4F4F{f8FVFnHb?UxwjhG!h0vb}qxf3sr`Yv@r$Ysy3eAwPUn1%)(qr`jax5N<S~y`RtEn4zUN2XVM?LFNn#t10fs(nJ`TF)L5wqCiS3|Fyo9zD4*8eL@PqyvN*?xN3*C>r>UW;b7q3iGYplL)(S=tVmZ<VRBAChLs!JwL}CwZN5I6qH-g}Ukjk6R>=xJ;GDm?WsZ3DKM1AMqqwBmUum1a{s82HfUMuch`%3=MFQC`96rKtYLkEtw(uW?@7i>R~7-|oxj(Q2m{qDcm!US%b_FN>fRL^EyCkBjTE0WzLUf)}VL}7GeH8BoJS8<O1M@9d*-q2qM2l^*tFn$7#QNc_1^t%2ZNAR|R1Q4#cm_79-k4B#lMR*AHkV;wM53j@t_1S{2b>dR7(_c6?Wvm?G29MHtLkhs^dTh2LSnCqx<QIjBOyKn#<uvL4WOBK#Qw$SBdsgL-vyZF#05V3~c8~`igQ(*|DkAMg|JAjkP)VUPM<R>qHw+D9Gl9@r%<+`u@%X6@1-}-t5FI`F{yMTi+t7pCUv&Ytd=HRC5Qnq3*aoGSyuwoSxk5^jI9d4ho6=g*oHNXt5=B8Viyy<N1ae7=Ozu<|SIq74tdLP)ki*JOj5XU+7fp$ujM9ZRE0jg<q$X%-s=RVx9cWcK-(*R9u*ALLJew#q-^DA?&{_Hs)Q{1a7I>gyn*N{cfwn!K;;~A_zc(s41O;ay>h{BJLkT96*56qonrm=5$HBEKsq0IF)^5OV5!stbk3kK%RRwB60a0952n@!NUvhSo5^}myCq|_%GC@t_#LVo5DKb)qr5CG2-ZvNST`F@%BTLZX`c%TJU<xhrSYvSEbYq#04c6kq34#`B$^yZpQJ%mg^ryckpe}d29BZ>N7EYe5X7jGdh`#oO@B)4u(RkA6T@ZZdmHQH4?9wS>(-0RQPgXIGy#x@Jma#MB&1(>?#nhP|&N$em-;Q~D4ljfD>s=2aMmlR+jb;=%C3Ek$9ET5;WLiR|#p&41y~Zvq@OSSKBr#JfCjS^z!$3kQO@b|UvIYcB!qlgRYNwIQhqe%q<%IwaF$BtNA_5DgBCFPugI*K4OY7xLsHuW#(lca<H5f(dCkCmxevhq4WfmMDDy(0;AMmGk2ZwEEG<j(yju`M*8U<uTlf-)Xbt%25V7&0rKmjBt$T`I0qa0RKqpk^y3iN~8XDfjNuQQ9Uu$BolQdmO2vA7k^Aa+yg-ur&tj&8WIV!V&KBL*=Xv!uu`Q#K=8U**r@FM=A_<J?rt7*3v4cRLbf4ZUqY*)FR!RQED1rI%s)#H4y47}838f?r6c7@LUC+!J|$cU!eYORozewX<2i@BPG2)6e%|tc`A3lCcA`;3&inXyIUe$UDPqrV=n%wjd#yzBeLudmXG*P(=&MJe8D&4F1U;g9bQPK$gY2q>^idasdF5K;7X0zULKm8;n2AVuPI!f!ZWl=N>6Nc#o#1FFzd_Prq?N-~3?B22~sDsr+2d`Zh_G(dX{QrbPM}cn~a0>?%BQ7|hF;GcK#%*f$~LHZv>N$yc!d<e`}c%1|Yx%|i3dw8oO>IyPni!U^RKwy7I20g$5QwDddyF1!SQJzMZ5$D~i2?2&Tkh)HVqKUC&pid>MS_<QNk=F5hF_(m9db-n>a0UXiWq|J3*t};nw0-rR&83UM0k(i-V_`Arzw-W0*N>KCvn9`g(LWkW{OV&I_Sm-YI#I8_VIBLMu;=m*;rkvKj0Gvt7uENZ3c==SK@M0<hZ>_kw88bBHTmjW8JK?JzDYDei+rJVem_#TQ5w97^P$}vZHV=3YIt@QDRnL%-*hnwZsQ2HsPLm8*JnVSJ1W?JpGBwaaIG7{ixvpCP%Fl5|QB)Z*kuS6S{xuahAZyCVjW1AnBAZTU6O8ur#9<GgQNA|*hYbN*tMjp5j+e-&@&XCei8AXYrXBhQ0DTG6t{Kdl8+kxp0!b_;J>R83{`^V5){rEpu}27F`*V8yLuMVs_+q>fRpkue8W62RT0>A~RSo<AVEhPila<!u90a7gDmc&-h=nIf@S$StP3`9Vmk2Geu8j7S8qh(IO%2xqx(49gc(}iGmg}dS9bdIY3kwEL*|GE4XPc3cR!#gS^d_S9zNy#vZ7lsC)Nqku%+YKXPzW6jb%C2K4apHCbDl3Xmc~yYc37yh_>ejZv#vu0Dux9!#XRWG*4a>?uM6+m7#fziD$q3Ig$E%VP!lu2JWs<hp^JPSR4fv*E>`Nm=askkfEq8<C~$hN(_5;`s$rY2A_=g4C#N_BWPUD?X-(T8hZ4R@L`WhuAYJCalrkNWJuWLq4Y>j8vZ}N_3oLs4F0DcXis2tP-haU&OSU6am1W1cyr>ATat|ub811wq6D)*nt6zdgS5^wu;-c<qa{{r-XAjtxHOgvhdq`<ho|IsYZa8WbOmym?0dGDHdZ_o~vvxuyl!|j%T^L)&x~c18-j%m_q-`1*<LQiA8PQ*{!a0rwUQ@ot1Re;z5X4;qkTIB8x6pmJL2>xmnG*ZQwh0GP^v;tAMp;o-0Kd(J{6eh%u+rnDHr^eHN>?*POPX3!K4(QY<-2Z_kW#fDR9S&o1`VzOvC`%0C{aYUp&1w{+NGLhy#PzWCG{oe!^q)4LD(Y}W>uE$w8KIFczd^z-NqbAVzeoELoi(tdMe-f-MF-qObE78EIy)rCm%4|0t)~KhqK!VC@Q;lVgQ7lnDAxdiyH!b^fz!!d1}Ug(fmk?wA`CelZyE`f=lvxrDR;hE10EQQ32VlW>Pcn#nN_y=G=^kcTG9lSoyNZ3YSBMU=%^qYuE$;VKs@LNg6Km2-@zy1)$tcySi#)jW!9N2+-Rw$EJSon`Edokj2|+^aZ;xC2Ro%w_E|q&(T6?m~BOfPl^<1!Tj+^qpf%>DedN!n(hKZE$1A&&7N|zh{{305^L#9J}A}(0^&Ua8aiFO1U+@6EWHNuXDMz;!{b0gjPO1ezW6+Fn%a$u`UCYQbds4^0H}@M4x<FsdmbJU(8R#YO^o>IHCD$#c7at|T}E7q!sZe*2`fPSJ|N1TdNAv1aSHXXb!PuSjtV`!Wm=?RnBWrtOAriWNg(?cj)9BRaQ|Jp)00eIpm(Y+0m~VI@6!3v9zr#=<{|8Y4(Ja@X(23TN;J5`SHGb&Cx>RIZz}v4fs`jbpBxrtJ0B!H=XOhYVK`_i+pG;|Ea<DsHMaGa%CjWqr+~9X0yakL&Do;jQ`vuaR}wI5$GC#}$G^ah!y1kLJ@3(Zy5MXCF8-CJ;)F^g-9INwcF&RRgJLK^lhKTk9ZD)k!GtDh7dfu^!^$kHUOh-2KU#)<Xhg@Hx8%$NTih|5q`D}QlzXeQ)q*`C7{QJNtYyx$LZulEI9v&0XGXZB@UhM6vW(7&Q2hWOjU}oc0043$p)(vClK3sV7Uh!>qSPEq+HA7M=sw`>ZTk2bfv_0z1DC#zy==aUa=Jvh$UEvRXk%cr3Z_p(3`S&N8brw2|HVa|4lBcK_zuv6DTv%zoHNJaREK0&wOtvyRvDN)^lK`&s4WcZ=^IF_kbIvG530YOEmHJ#EGpp?EO5&f8NW@cksL4rG$Ytb(?Hh(cF*T*y6Uxly;TT7bf*#9V+DuRVGa~qIV^$f*Qx=aP0WTdB?D(IPA@1bm9TP)2_}~)t^gS3<d!6kkR^&;E<G`Pinj!-RwZrtDl7$&JN!MN-2T_o49wwj6%2$GUqW6@V?%`u76I|~;BqK@0@?s&b#yf-06G7zt)OQcip!nlNhwCr5Q-M8CM@<Ff#cJ^s!r;ngb%%71{31ErMfOFS!8ipF@yU{Yp#p$Pn)K<D6ioP#1R~<awpYccr=R7C)?sE<%in5%7akXD%we!Xi3Yury%rDzedw_;*<)&hg|s@opqY)pY;O;cMX$b02K>U`%p!UwDFw~84H>)#^py_w?jbX+`_b7wNQAmMrXM<y_6dEBedvvg1*a4h|i-f+*wN<h%oe99^!!>bgAz?j3H@XG1G@4%V?jJX0WI$2-Lt2kZ4u5X@pX)iO#E_c$peLbdsSFbl9Ymu$>BoL!&jv;M-oO48Ve<Fo?D#-1%gZ)yjd|fxOqQyzC1JlkvE3pxhIG>}vzp7cXo<%^mp6^hD>&HgE>yy3PY#y^|o&yO@FC?Wsot_~U%t1VedjITD?bZRXQA{Yw3fblope?Xo!n#Q2e?n{hy2Pp#^o<F<SlyzVn#bGE!cyi*4>o@s12Eg_mrV-%-`i^n|_O^(LrI+W&eJEt!G1pYx6TQ^p*!YYK!tT_-lnb)X|NI%gV4fVHhjZycr&~A<O$qEHbpAT1F7VuQH5_mQ7wN(sYn!+FwUJs|9VPEK}5|8|l_0A_r@+-`bXrN7zU;_kB(}PMVWc5)Qi}UeUSkQbOq-9m@3U7M?jciQGXs#Z75w3W-XA4;VR#Cyo6OIo!uKA*z9dpfo9Vpwk6OZS_fb@F-PeeTwnx$)73(GP5Evf+td}_|{6-kkwR*(|F_&tAFQBXCcKb@eo_^LDQ?fVIW@^H0P2DW}g30HTbEd;Oi$wCZ*wIZp^(go32x+*&yh8Xv2j>8K*cfv9~X^wm#VWhBqSv0;n8tX|WHsQ>ik=kGfeXQGyjg})pP5*DQkBsuGlwp}zf+KfU-tH6}ew_iNh{4n%&OKt4W=Tte!wNTU1{%a|3(kp$+`9I_mQ3&SYz4?2D&}C_HfNYQ%bc(9`BSeNh+yd|r;*F#VLa$`9WKV%peF}r>r86qOT%QTnY4GQazU?vTiN<99EVu_VbA(siXHK4U(qar6%01>uIkH0iF6#M{qSp#LlmxUj=NJOH$1hlqm8?p-}MC!REyF7v!C88i(WH<GHCgIJSn17ZTl*zlxZ~MC!lU^df!2~v6O|G8tXbI0XR4$kQ-^G9p6TNJcPNDxxtXw_%rw0^Ulkk#B)@~Sr?j<Wx6qKkvM))imqNN0AZ|Ga&Tb&Nt-W(5^~um5jpl=pr&OpR`$?*ZNQJIavMgR3REIE=_O~uJ2b*CQPKmnwMZ1tbCn((t`9qr8#`Lw3Cd&MuOdIx;F<v<lCzD9;<dnrG4J&782M-hS5jO}ed-L(i2TGojzv{LPogS94`6Tbe^MLA$E@ZEY$$htC=J8dyZ+1p9l8X$PJ_F^FEY-h(HV>lwO^dO`&gg>ITJ-2=hMj6uINQ~IT5cS@9e!uSGG?<zC=<Y<gLR`-#bx};Az>YmwgA*ypPV&Lp$2G8n4(-3Ib8+3%Cvn!dYwty-1BDSSPI@VZBy&47ip6>lT90qcL(`sGVrtnPx}Z5vpL<=1AN^gJ@==Rz?^4ta@<Pr_Le+$p6vLNC@OcoGd6wRbgU7L^SHr!#$~YwtyRG3C8q_x;_blV7MG&!Gx_cXFb8d(MsPu64dl-2Oau}piOapz7f0{nv3>#%#ri(T~4rc0a9!2uq`QIyXBXe7F7ckYG0i6_B;Vs7noKiE<VI3iopV57G((2;22Z;jHHI08p8ZJq`9AP<$`wqqq(wL*1-Gz_l*F!%Q7WkF>;a0y>)pv(dy>GtUl1&lulgJm*zY)R#H+>@Y2xY91iyqy^L-JQAtaF-V4GF`W_v&JV(OEr1F@q6{vb!qKAsBilr;n_Uad2F+%O=A%Itnf^vxZoH%TkB?<6HMBc>1;%4r$CJ~ek69jIW3M4lv@hX<JebHTXj(!q_Lsvke;sFGhub*zaD>w+Syq(%5)s;DAh<cBuv+|5hRHK(~Mf+Jz=77XiSqY-i3M8Bol2v9Fs$M+Dn5SCu(0n-My-9J5r2>dO9Fp0Vw2sJIRQMAA7p0uRH{Hn(DDWQVgvwrNmoh^H5}G&LrV-?^VD{Pd)T75BSn(`k+IG(E4%YFw>3VXYp?zgaj+~j+)wA2hRwiu*hgjJnwOC)?s!5qXlM(d8FBZUzIBedNF5=UzBnj;a>lp+!J_YsJFDQVy6xX42jeO2CAv_TLPQo4SZ;eZc?OJa%0H>UEo}1swl>jTd>TPCv8h}mj!dC5Z2%kFg)&4g*zX0gn?QZAAlf#6nfk$A#+XSJG-iH#1c(*HXV^5~1w6+27^99bq*~2AwG1G&-!o@d~`za!ys)v3r7((PR69f)HhO8V$;VJ5D&CO6oC<j$~mRn0A7unHeb`o9DZ6(nTG7SUp_g|(+w}b<s-?#H^NjGXI*W%{vzw~<qpSe%kcY&7t_f7C{uP<?{W)FnCYXnqYHJOrU5X?%p=%Zv)o)a<>{}2)DNP{$&GNt9`%GDC|5;wOG>@VRGh!HGgT<r9D4DG0o`&7<J0XY0sRR}ay)&yftD<~B*Y-F=G{1Nj&-_2tpEFYq~M*rrbS+gSD7)_SQBy=?Iv=~xHorL-;7$u~4o|C%NjIWVW(GUk>Q5LTPSi1fbsn!k2l}>IfZ^}KX)0&J_6Wq*x>1bYteG-@sM90UFl)_O-&k|4%5SmJh=$IZP3#x=PNPO3(k;XzwGVBIv07Id2uw8rvuT^|SVcQcWI?Cg2(MoC(WOgj=NI`=?=-SX)h%|thPc1h1<+SMydGTlWT$xnB7t_keA5S9npu0SYpz1mVW#pz&qG3UDN-{|fV2K!NY;54jXK)BmL*2koQp}o*|1{EK93xEinE*_G_j9_@P&RwW!ChBD0rD`AFx0WQPQUzLFbs05(+hB+o`@gVwL(x)37SfmLOcXZD)Y{2AwSS396o0APrbvsoyn78ZgGW8W&2;SKUDlX^}*B4g_{suFa=f}=xTtNP^+s87<LQAd#O%Sku(jJp=pBsg1hg9q1OU$su`woU;Q&f`s@7U=&5s+o~C5`sPMU6yT)=x*q!KECrQ=1`#ZyCYmYK^EYIWZJ%Qi%b^x*{`gR0<uOQfvIU-AI7VwB$U@e-og!Z@_7eqn;kvQzuqY19I_(`!@J{<flbu~~14Q&CDSOJ##2f>1&p`7uG?BVYAsQoK#kR!5_$9=1CeO$UtK`1-V6&97;dZ(xOOw2#Zd5o@mBIy8nAMtGw&!RuYg-gYU!S)qt(+#7QY<qK>oBA`7n~5o)2kxg7VVl~i)_#;(_}Od?c=7+zn$iWTvfBV5{W%J=BjIG7@tI+#q#*lDts!K23SRtmHv?=Fz;JMZbU+FQqd+RXrmLqE+FZ|7f2Rin>E{c&>PdCb^?`X6!7WAFU6dv`L)6U^n?druGWIgVC_WK|%zGscHc~%xa)4FR00_5vFcJ-OYzOpQkEsL{_m#}C&E0j{cF+ogCrBd9k5kLRM*gS|VWX&u@FRRZeal8<p5xVTm-tdUSV}6MlgVwIH|FR&kkk;_b%}uaRCO{eg+UVBqeI10UkqHTxLpOC>No@31t0P?1zf8U$!g9BMBt7sLovfQb;s`(53`k|(6bCuVszdN6n#(APRm;+!D*vx37#n_RaeO_DAHaFss^}4&k~<poI1C@BJS(46^Me<4~_}9{n$OBes;~V`ArBM_3eox8VU>Kq&I8H=*Q6d_isXZ9oos9H@}|n3>UMrQ_9B#R>YehXmh*Yz@uQx5EMySWF}sur-f!EB<EHEwv0c`lH8Uk$Usq@&&HUK1z(-xL%IaRj39`7RPiRJFizyW@m=wUS~5ijgceb^ju0iGkVRv)9QcmZHWDkc{yp*o3~a(=Qmq@mibj;&_l9V2T-yv0c|ULngHW>=ksQQvsix(6`0{qz!=rVf$dY<Ol=SFL*<%olX?8WVo7|E-_7t@VFt`vbgbbSrVPJ&$Re*(!ei^_6ZQFmIOgLy0_~Q;JAHh9{ah_ps3|QdFamw7v9)vK^o{ww$6%S-Q1>P*HiYaCYDEZk%n+U#tb=jFO^4Tn<`FPmLTbqh%g>m;YjF4TUX@zziIz1YxQ<gkJnDZ@eKW~cdn++&f#abd<A>wl9=^hnIHk(<$Ajc;e#~=na1<-^DtR)4+z*r(tLI6M{NQ>WEhF7k5Z%S4|KQ&*3)xAdSPXjqh**CbTOm{xueeB!MpI1i^z7l-lo{odvzy|#gH3@WSdXNf)Xmb-q=C!L6VZZdCQpg@2<7PXjE#BHX&Ck#&sY_JseN{U+UsWTk!R%ZQa0FIXOd$!KlbC$hzY>YhfJtd%)CokuN|VgJCSc+eS7yj;u@xnqw3PpK8;gs&E1rj(qu-o3(BopCPwSmi{?Ma$k~@rqu0(XpAQlHvEievohfJI(<a0*~6rtHItTT~045d5ZQ)rELrfbz!O$X(MIgi$wg;18XUEAhLA+wiR5YX~0utV=xPLqsMP$g!<^!}}-6g-+BTJD$mHg87Byqx<30G`pQ9g>fM{zl!X0@N;sWfq<=WoXFThH8I~zm;%aX<_!!a^IZ|l(?*lYykO%0Vo1m2Q<nI>X|>jifl&Z_KS{Wm-1F9tYMNsHb>)*YKnm*VHak?^`LfmZH1LF(7qzPi{c`F7yAFfR|0&<lBKYsrT|PVG->kE#}p9*WBb^uC4p*f+}A>1zYK}sZ}$%$`#<Z~y1E7t+F9qamo(!gJp<1<EK3my>9ffOi$Zh)tDRF>HB!6K8&2`{3dnYF*1|DUUVF}0-^7c#gr{eY0cXXQGIyhn+LAqmNBlO)YQRc4M>Hx1NL8#ItcV)f1k?ilRXH39L4j87*)bJfP3=$uROp;yLrCFPKAFWSo_>)~#Gnq+$nAW!@=oI6Yr44t)HHb|658b?lIf4qd-&PA7Xs!KTSmxfpBbLtb!{qtsA&*6;~LaOQBxM0uT$?BwN`pV5^F_Dszo|$yAGj9%4!=WApeFjn<&XzV!*u+tG&c`4a2S)r}(VTd}Xg76Msq-wV^ZNMOBFG?Sp6qaI;tukkQ=yicSdww`@SR_vCxl!$Q$h&Rn868t6bN4th4z5cya2YIfCnZ^2=GcW*LV3kdxX(di~HPpo9%hHj7^8a+=hjw(j}3_k_xyeZl;>Je1VP?GZ%ZTi*i8jd9}vSO9vT!TG6Jmm>+lBGJD%72>h30hhmj)8xy&dxBKLkP;Hqk^Q9yrux>;$qKsCgJ(dC3Ps>=1gr%JQiprXM*QrVAs=NiSV|9u2`)c)xb@_os^TnOSS*D50Lj_T#wuN<$=jPISv4)eBg%Gj-28mte>ckqncTO_>sgqi#S=_b=Y|zwSYpMkCPBZj6nwD?L`<JnR~qTBx$XUTA<g&NSj3qAHMz8PHMiqn9J_Pp@Qvwrf6plBlfG%+7qYLij|_xlRVn{HW3_jb9g>*#(ygg(Bv?yc^-7!PFlAdXs(2Jcx)iRKONxvG02#|pj1QrYZK-18Gc^)|7(z`8Q`0KKotM|LRnP}Qjds#*#*$xCv2&9p>N^vZlgX}wMBb>Z&yNi*w@(=006J87GhsRvVR&f$NGf()p;+FMjL}_*h`CESkZw1Fa_>*6`))P4?NMpp2I2w>j8)0l3-PEXg3lelHS&YII(|A<7`vViO#1h)F4XRt`I^C&YieN<_*oad;(7L_fuS)CSZ#{wV!jlPdn`iA*g6G?N`<D2=fbH0L2>OUamc5-P-DU)J!}<%_1E_@WS!<_T7{_6z=_riAny=YXCQY4u5wR2xL3aS*n2Tvp4F=35Tc|@7=mC1Rd0=4i_8Fj{-H@V;M-_ChxB}G%mE@)8M}RCJ1HzCO<7nah5@S=-;dyRdWmvchh{&n;I5gCm}WkV8fEa?!5@=Q=*8OEm)_+WhnD<_HbNZY}3=kYhaQE+F7F*1{EIisPEw~Ua4T?%{{SLYuBKtBuJ8zT1%lD*SeG{Yj+z$g6bfx^(Z@QmJQ#690e3fjt&j<!;ld@TpULj56xT5rO9k~j?ol9&x7t2g_%9!7D&e33y}H=gP=U(@bZz@B#8K$TplGlZ2;scr8qX@Vq=RkT*%?iFg(b-#G^cM_}&^sg&QyJHWD1Q5@xmTSC2n@896vtEX+7Wro28-v4+kRQlT-0xCI*CR{XQFi$+C+SuM7<gs&P3HAMJ3xhs`uKPj4Hi~;@Qm=ea$=igE1z(%n*L`Z-y2e^PX1$)@JEDS}z)bXPxd%S{WnzN|{gA^DqbWpUdL(jPG{w{Jd6v*8~&W6+rER=atcrHQK4zCJfP=b#roETEJ)uJubd(GVFw;g?jf+P3QaCtqrWnJYX?;A5|m&%r@y!@uW^~vz1cI2p5X~TqNs0`&XlHqqf*U6H0GPRl15b>A?R4;Q+U|s;c-neiR5I*tfdj7WOX<yKvCt9>hkrY2%=xin)G2~?chvLXosxf-Bof5q{R5UwWcv-Yy7<u&MF1j^?(mUXjFBF#VN;h2r3_V4|CybA)d6Nf+*t+KIW`AwP(hR-5<PMo7*+Qiu{%i()p%eZ?_Eg^2ufX)yDtvit0NJdJvm-BDbfd&#fMpzirkRC`?rRePqp;g5h;BI4JXO#k;9l73y;cn0rZ0{Oj7s$c%kk?)_E<vvDV>YWw?J{&>j>fP{0w-A>h@^0TUP=p01ibeHX9D6U>@q;JdBnK9sZKGH3zJ2d9Wv_@s78vh#KZh2!V7JMM$4NTm2%Fku8Wlho1_@tDX2aC1W0dvh`IrTdxtUSfPTccccyb5odjPP=<ykk|W!N!}{KCCos=v9&Pco0w1bP^Nx}(h6oxSSvMH|${!uGn{C`v$mP0;7#~4AgRIaHR)OY1kJu1J^yf=Xd9aUmz;;!Je3up$)AA}4Fz!#2iHl-}-y{YPzUhc!zU5Phi5Ejrv$89@QoteVfWs4Qv{O_1sfOsU0B@NeW9XL27j0hf05G<`cv4m((g#-{h#|1QgnNuWxhInXYaL|sW<yQoYO;h~cjfA_%Y^rVzCM$)w2(iOE_Q$KNLx7z@<rb&75QlIkE7@EjtPy9?@%9b03)G*c4C#Z8-WhLsPuqdCnsfuI@lAcTrv3dD!(t59G^tnSN3mOJau3yvXgFsy!SW`RvOnJ{rjXEQJCSPWX`z%7I`GeQz-6RbKIA21~@}R!DD+0U9U#sO6Or5@xvq5hrHFHY|Xx9N#lpJ1i70<{B0<1VOJ$6aSHe+WE7C%w^E?yl<-O6!<FJ?4}L-orG`~ic5IQYMLhHbIgc|qCUO4i73I&E%GqoEIgt|e3HgPmT^7a0kTf>;_?X~->9vt<UCLJ%deTFx@M;>#7Ag^Mi5duW4q;WQU_m3MXIUtw)QQ4!U2Wp+70*?{Cx||cgbs$E@=P+q7*c>8up(J-(^cV`z|a*~E;whA4InV5;-zClo6#L7860BR64OB#v=AOgy~WgqFY#FB)5Yp!S^+gsD~Ji#?yi)IbVtH3BBg{;m6$H3Qz#NHutN}pJ9L0CJg^z5aMpD`#W(9_j4$1oH-~ArbGFpVl|smWW@TBH)1?_WxKsuz9C?}jw~#Lt0M$`Ko?-=T6kB8dhJx!4Q7says#abOHNXYj4V*o+hr6T-%s8i^33C5LN)~Wg!|A9Q(b6lDJ0E{91%z!pr&9!OOMTJK;E?;~4Rsjp#Zl%IRV)VRqcCk?iYpJ|+qZb}hvG0q&&)}9XU0v0n^uYBBs;L<O!i`Gh#G}08&$M{Kr{y(&RGh^cDRJT5owZ`xQoR1qMMTZ?<m1jt1(AXgXRn?=GZ)v+@ykq3wcP%8s@^?49p1~RrUArt5fmZIa+dQjo{=~S`k;xyI2ASf5%(RZY^O%D}{v5ASr(0b3gE}501w)6=@S8lmF@m;ZTUq2>KW~WQ?!%_2IaVQ;RhWnVhEp15tbYF@Fv3Gvm?lmf9-tNz!sCDr|5__~|{aI9pmV(nMX=&+#mE{<A^930<`>+nx&?)UBNWV{J3-<+WPS?mB{Cbjc-mdb&@uu5R2$?3eWJTKWk0Vvk?@CqZrTVp%||=zjc25wDx^eCURNexVNbG>+{AluoNNiMl)E*nOOOL(R_wLdoAA)fb9}7n3lKIvg?F(Sg<XEI~LI%Ve*>eP3UiIxsJm4Cq1wrRCI6vE>!8gWEmp8CT4Ev=Zec@<DCvnBPb8p#wKF8aeUw%Cf}9rxi#B{Sv(5GpDo!UCU`Kf%jFw#$BwMn!nW`(G0`c@pHIX2NziMRwi-G?j!n(US)>Ou)B7<z2oAGbUhuN4g~GjPqcP|UDIN<#aw1G@|OX<gIFdGQ6IvM-V{zriB~{RT(v<t1P86;w&-~qFW>H8ASoY|8nEF~ZRvnpape4rUc%nH@YqVs`GRG~2iA7?oBG&cPC7K<DE_d&b%vAFh0&6_mbJBDs_Oc`?uR()3XXtUlf3AFJxqRbdH{p3rhs(YA4(Y3dEjjx);Xfl8ytetMx`Fw-^a7t3f#lnSvT;tpDseY5kMrf8Qfcp+S75ubIsvMKHk(Y&&N$U{?pLBx05ml88u+~Vm4ux1F7hY5^4_}^_P8?<P^epJ&;Q~R}shLRS2f#7Gbrl9EA#aU=<a1<OPA?jDZAVOhXV8cDi8uOtzf^)l~@?YI-96=zuskNu-O$VEXb7X!f`Fc>%`por*fM;_!9-B1uLUcP$J2uN=j^%g-7$Ro>^_gKii)&vGf|P4$*ZCugXN_xYu64bmi8X<H4~>k}p>D<q+nCdx>7iiZ|JB9?=FgiV5G37i?U3ixJ0h>n|N+=w^*!L0v*HHacRUUE*cU8>KDy)w2$w~G56<Pp<kl-MpGHj0b;NKS+1&M{=w%nc0Cf~veA5dh(Y;I(@&nZ42sQzO6;4#&w;o})*!d{xivt4|nRA?lpw0|t)reXjcH`>^x^8SnE)5Q<+MpY9}*-tJIA&`QG|K$^WseR6P6e8Xkr&Dr){jnK4%Evmmep&+wlXiUuE#)N0hQ5`77WN;BF{~>wNGh=JJRyDl$<l)I|h>1S8cEfL=)11?Nv81b(5_2v_)@TxR0g`qQY871{{qu4_3gNs0v=yt?g9dg&Qn+Xm#elj%macvpaB{8URP6oUu<tj|)6jfj{3(T$+!p0^+!EtYedB7cHOo`4h%EPTV&FQq*`967a*L!QXge2Ja}M-B7iKgG7WlE<8Ez8Xr_M}YPdcxumQBpo`n|I-E6Z07nw!qa!9qXpb;0#fc$*8#wYfjq*949BwoMs!@@!G1!MFqIGWKOqLj4ROO0E05tRABYt9zsA8E=NNL<vJRc$yu6puvTBoS@MZ)S;I>b)q|RyDG_snkBOUCtJkTRo6}H^dH^36-*<)`I<4C(O?_SM_{Csf(->4{sKJ7|IGi1Do*vNkpfs*UrI#G7jSs|6u9YH!rWt+m_HEo(_2NOA^N;V#{=CfkHUq-ZUGhjz)-qdXQOqOrxyQT&+0vwPAGRJn<#j;9QbwY={1jE%>))RqsJm{Ld}q7G2bE8J0;9uTRo4wXEX%|QtUb=?mgzC7~?cYzCoGr<qL>9CD5awhEHujdJnO$9?l<$8ACYVoTLd#&X{#(tGGFE8Ibt}uPsk|<#`Hv2yjJ2QbUUgqFIri0>i;mLnJD)7oR_niK3Y&%BFZ1RQnHtzVm}$II-Gkp%|hM$d>vuxFeI|Ta{u}t|f5_UNHN^h11Tyn;0R6UtwcR@w4?PriW=U^8$%ypF{|sfj($Ou4@TOxZemE11E08W(RH!Cput#$$tJ0F^$^9-Bmd_c?(+5Co?iZ@q^7oQ*~BjVu$o%Mc@F=bdCS}i<}PWtBj$Qh#i_RlU>6j&>@Z>SkwjkF#oz4DQ^KeZ;Jk%bX^h(FKNEWo)Bah&F2X3_K+X9Hi>wf83iK6hh=1x7IVFnN?W6MZL=ZGi_tTe1Q8F_bME5aqce-8@4dOglgt{SH#s@Cqxmb@QUZGX&?2vx0HYdeGKD!NT#FysS?bYUp6Lb5925>Tu_@e1nH{mDG_nTg0P0l3{<gC3%}&mAP!wga{f0juJOC2fT{X<AC(j=*29i(Bb)HQ@15jf@#*08qYGa)Pl=vK1>lww7p-|o#+g=sG?NR733Y-H2Z^uZCpirk1DlEr<%|&s=X|t#%HnQM_Vm(94MfT&E@R?HwMOlRZp%TpF3*qYU>IQqW$@oZK|0Ga?5K9rlo(J8P$AitJ+3fvp-e^n!{3xvIfp2DAEc2hT`isW#D2DkdRPz^?MCGZrcNsyUeH0)>W)x7R0Z|a88llkQe}edg02*$T#Dx%C*IwKFXX=PtvA(nz+7lmAl%3u9Ds`yZ;gO*4P#08)u1?L6n2RvJ%^XjTa0OdTl0C<v+0OEO;Kq3&lY7BgOtMC?$Vs3iQ~&rae`^j&t0{=KF9%TxdZ$+{71?{3WvRl2&=~s#MT;I;;L>Uw*9(_^Af{-&>TiqhdrCbHN713dMT3LR@|13rsy~>MNwGZ(ORS!Bvz?HYGwGzY(SEaF>yu5U7)M>oX~-LX7}HuRJ0!}$Mmw*&4Gfwo!~qkrNNm{B98VsZT72r~BOv0{jZ}MZaQrM65wtMG+v?5X+JtF98ZO8w#e9h8XZ#`{be!xndu4Zro|n%Ho%o(IRP!M)_`D#vR1%`zjRgzcT_WzUb{PI9y#(zQNY4n5kTYpUMCR*&f;RE14a9&swK;*IgV}7+i_vmVkG%UWus{4rS+MOWg>hE%xdSlaRD0Q5db)#LBd_?ac8z=)R{@ck7amZ-c?iN$$m^ZDobXmT$%>y;*Kuz`><$7lVTmnu9s5wQ`T&-sK#U`;%e(}=kZj_mIyFq(Mlvz+>&h8xzEH)_3J{ooV$-`gQa=`AceuheBflSm+ChgcZ~5Q20zHGDrRu@kp}P61t=(Sk=JRRpj<res%Yoz*dBT!779fTSDOZC0I>m$?^qU1gzPS$ZWaX=k2r*FzKRsXfv^qpy`pCp7ejQC8A`=Alhfjhl3;a`Q&L5;GzrorvOk+m5>QnN+@EP12_i#!ZB8#HwdKACNVnSZOL{hK@0>rNv7Q6iv`zaI2r^|-1rHnq(-9hs2w97ThKc~8Sn0nkW>f)#$3mE$gI32PPwTGazeHl8~A@yHGJ{2bc9J+@dVZQc~kvgIsK{Uy)baYilRLpG9h5k6*NP$@(XpuJ}JuHL<PcOo|ehN7+6z8@GTItdtLc0bd+REyIw<0W*sKJgGXn7Exq};Sk<?LXj=a>%*W_8{5;l-gxgJ<V2f0s;*IIlz9374~Y`PE<<ft`ONpo)*>3t~X@ZNx%QZ|D!@j7uB|k>AbpRj5gKp7swGnu&5oRfP{BYji8<?LQPC<1S2)#y`Os?i>y&yW=%N$Rxw6AW0-l{00@Tw#`l}X6T5K=1LTYI}HKb&FgHdghk_Q19LOQbZ*;=oe!%YN7F$p<+mR1q~p3+juMX1oomXV9YY!zL?aV_cgGG61n&xw3T3M9p-Gl0gKlic_}U;X;Cs!3K)YWI02M<Hro6dz0s=U+C@_nEpHy~I6^dmd)(V6y5<&|sT<A=1Z89!NSNV*0pybIkrrlg}LUtth$hI>$5=(Lpw(X~gZ5<{#EW^NrPt{?;E)sR|(4W0lE<#<EewrVCjA(SD@I6Q&ouOm#y~Yb#8wJ{Hz&vG{Ar1FLV1^cI<Qg@gsx~<rNPZ*wY@ON>*w`FQDV{3Oz|=9dIc=P>N;xZ%5jDL78Yt+R-wylod@5<@Z8x^7LnLeM`q?B}=}?Acj&=x%H_DPu#VLJE#*A5d+ji!@-Q&PJm=jz8#(&uXw8n#63&l_WEJM8<FJUEoKtM?@T^yeO#?ZlGEtt*tIiOHJt9G}{AfL{8*M{Ct9m;f{Hy-^f97v+W7+m#<cnk5_9d-RSm#XT4h3R0y^+EzD2e;#nxQUSr^FdY3xwOQbi#8nMS7N3YxG~2MNlbS<2N(ZP@eEkmNYAw{m=Z4QFa%e?+HA+}G|_8UM^1^sZx0p>uA2M#QJ8LSh9B7qIbFNhO9(#u0#g#Z-PB~NPXe3ve#Q>wsMRWxEuMfO9Hjk+Eh*jaeJdnSMO5E|Y+7K)hzSMcCWQe$TL1A6I9tTP6`Sc$s{*gQrJ_)zWi}(<``JZe633xD*o)x)S_l;=gdB1Us$W-&Jk74Cbqb?Gh{(>CI~9X@ZC0@X7u4Tv$ihXocEJ_()KrRlbERf-$p2CAI24e<6A7Y3Ok72?L^5(=4*LVASvpkuB}$6M<Z#b#2!W3{f7iqd5?*6z5V_EVctAUF%HedQl*AQFujOVZ2Y*en2*s7!CyD3?fskW9MFrB^6e2`KP*vwEJpBuyc(TLnrl>!(MlPG0b0%^+=e{$h=^&>pTSp6fQlbR(x(3{4O~hf?{?d?d(IekKC~FaH23W!N=X0%o+G7R@C5}z~uo(|HY}7ml4X+c?Y8p34k4^|v3UqJ@gWS9dUxj?yhMm(vrT}it#i!DkoDXEA(L;v?;LRY{vqLoNPMhWCruy{+K-^~hb?IoEJNF4N@6t#?2iohT*bFNaI6ldM2$id($VXoQl7psltwyaSfz(+UJ=#&q8fW*M``bfTJ>Ja7P_A>C>@Q&qL&Piw1)w!xkw6XuX63P>Bp2?uurjFCx2@&yH@X8FF#HOsmh0n|fxC|QLW~WS2Tf!6km_>9#o$o%*OBM|nh+^*FRSWQ33`L@V46`{qRQ*?H?|AXm5v?kiJ!!Xg`j8GyPl>9r{Wp)`EAJW#fVd`TxDieSnrCEg1MB&jL6ROKKqwC&pWCF%a5buK0e$pQMtni&*h8^_atP|xaF+<i3ml!<qQb_h499vB9SiMaY>bzPX)ZARL)GO!b5?D?xP+BqpWb$n92mkZvbu4Zw|Bp_?5$DR|wH%8ek4iB_R$<R_kYXN<l`9rU5#T5ZIGVBnu*PHv13qzDS-!6l78C_Dk4;Ua5x@g8rtOj8qfwR8w$<IRb}uT8C(Kxd4OJEO~$#xw2|%D{TrB<-05?GSmmcN_dR1_S7qp$J6&sp=k3sW)TGD#yU7&FkH%kY;|e~r2wPE=Io<;JKdjz$|EYgSUbiF$uGp8yCjzBVHNq#b<l;-D!)fWSxfXE)B*)(_#EXe71y9WdK#|4N?q+*^jW4n12|BV>r84H_4-SC0F0PN=c2I2qZhljc`$&T<U0Jd0EQaue)`=`fp*0*w6ITTrKhNgUbFWSJ1JM^6badXG07p9^`cpk9ip?_IB|8-fF|HBt7Aa^Nq`f-2;(g_z`S$)O70|t+0q;b>XO6-IOl1Hv1k}|SPxqb)mrtOQefrx!APsF$D6ppNII_K7-H(~GM;vRfd9?cl9txnr5Y_P4FfiZRY_`y#)K^MjNk4Ipr$ZJS_S+y9(33q!kx|f&1Z6Jg>-vlwaay*CbZ)@iF#UX)OuyA!?a7|ps=lYGAK6O$$}7eI@V*%l0RyOju77(?__WEm9Dp3i6A`O8j&C3qhG}#Qse+XwdaTdb<zS5^>N+>hr=uQj7*1<`gsJZgSW2xS`fvHOy5)kS>j|Kb01(5qgFVWV4Y6u=X(9rZD6GyF1HpqW|i?$oIg>p_oj8O3Eu@f!X7C`)NYtR&Gy+3a#_nClc|x;IG;FpvO^_4B`|G5=?GI{;4X^RC6Np(k>Os$ro&m2ULZuZZhtP>|J#1_9+BB=!x@gE(L|U)m5XWrnjeWxS`>{XT66T25n56w3JD4Y?nlxNmDB^@Wl-Ao-@{-1_-~dE6K)fn8N<|4zyt{M5ddoxga|O2On9>5{q#u}6-7Bb4O#U21Ouy_GP+zxbv9ZW)etcjjJh|G*?w614Q7ZNaHG{U8MHKL$ZpH*g_?PP;-fj^&jpX@$BJA6(=_G}0UX@ODFXg&R!4=39fwv&A5nV$_S6VVndg*I#uWM5xzjXIe7Eu1^2Q)_pn}E&8j&5c6@n$e<$)B~PRI2;!(tJXthLUF;tadhOumxEz*C6+0V}c=j256<WfxKGx@Ot%9*yaC`SBsJCP@L0jvyi>Sp|`c3W3Ol!*r0s!ae@sh%~o%m3CsEU(gI2c&>z!=FJO3T<1mS@mB<eP&0a}9u}fdxmj(_1%{9$y~U<@#IY^)=ASQ83%>c|R4E&PyN`03O3aVf&qMejWKE=H2b^mplFQF;%ozb99WLvGMO-%{&JIHeCPv(NTzvpf73A&mJo&QjUsOSgln3Y1kc!L^VoL8CKwP-8122I+Sq@!PG%uJk`S!kZ38(R#*rN{HehWbwfT^1HcPSpkt`>FY2|q+(YTZ9zRh|~CD-G>XqM{xj^-Jy5$&f^JFKjh*Yp;#U%vcu&ygIHV<riKLhX#ZnD@l?qJuJ^w4lssmR>7mpUHO$Xx1Zs>__~3Zn^An1lOwnEtEXU<@n|KiJ-)+IbgQ`~xcpKFd=KL)i?=kyViJY)*Yd+8*i(F_*n`i#^c}q{CwrJziU|EblfkW@%<N;)i1NS^`{h5|tq=t-Pk{hc(Kb)?v*qBio4`E^7@LpiaICOcUYb<?XhDV`i2^b)^M1Muxyrp1LWP~KtYWEH5M<9Oq+I>UBXCiVj`A$riTF~%veaUAUjWDq0oI^Crg9G*l`f^TlUGbYrnhJY!a9E$TJXO_qJAQzSrTU$xc7SrS}gZ%!xB1zmcl!tlCAx1jce{!EU~g+Yw#~9pg{|cC`4#956w{*EzMwNH%sN5qzlwC9YB8ZygQ7fe@(ul*JZ>q$wRmVWHgM;OHJO3LQwNARJRPKDY$CY<MaseRgC|+C!h~pA^U3u48IW!y|emWEOar<VCZ>j48ACZ%PbY8xnW|pJOsdtqY0bU|4e2~sWMF!crG;M=>^u8vq$z>S2)R+!C=vI!^09mfCsaI1Jf%YAjsA7iXN%joiI5pNA3iAtOh<92)7{vmYAI~+5mDvZ5nwqM#aT>v^qX|1zDy!*ZWJd3r)nqdBl}>%t;(<2-9ajG?NBbKQacYrY$2DeBGQ!*M#8H#impa1h$td2Q5fx@c^}%322$K97zb8b4#{OZ>wWxS%xy~xHt9^wHi1v^+M|`Ys!Gp@j72}RkKhaV43VTc>_;FrwY%rS+riBhM@B3g=!||-XS%Jh>KhT`iu~Vsl~J?TA}nRQLXV9dL=x}|32&^@t^%|@dLnL24eX?p8AqoQDLIqiLS?kcm!)EgiI?A(NIwsB}^G$3u~N-Dzs_Wsvgk#pdZ}sgA`%$K678yJ9}5@q1m}Jm@KC>El-3S77W&Ih}EOwNdN`L0SgGqgveSyE<BgsnWg8Fa(@etDvoj;JxxM2%Wz2gYoNXkVz&-dayM+_9j1xGa$rm9wKA9*4>1xVTlLL94aOn$1pJ`st_%pQQ_o_-{Z3xYQzP9DZ!Y)W9nFD`ef!!<;7Z)~*$~v0(Id=IqETl=OUXm%4_E|ZqJS_a%=)S61`KNrugGS_U;hG+;4<xM62uOZ3dtwsqJ<)O;b;3QzirU{Bjs?dZG+RtxDzYMdp-Tw%qc}V*Z9j(u3^u?@0YJSmYK1e3YcQ^j2eQEw%A2>isHy1Um}TDz$bVswC6J@v~~zHGz>bfs`n3elJ$LewLoW(^fJRYo?Z$aTeo%Hb>~uM8X~KD<J9Kh#0mlTA4<X-jslx62A4DxTTyZeo|%r0eQrOLH+No2rDfpG1qVy8359xHePv2dd<?lDG{D;cUx%>lVb*$HDCZh!Osvamz?I`WVQ9WPvxhjGN?jJWOuNC@!HNERrri3dOR)z?G{$t9e-sFeM354>m<yro&+m9A1$g(qn*{i5v{qr8dM2i84+36&tfe-D&6MUoZ!eUl06N2+j|6xfTQ2!YdR%6VjSx~&XEgj>gS$y0@@*M#g-KEZC4r2deS1Webjgr6!r7Q!Nq$<bovFnnzE3e#jisponbgo%M-0a0HZoyX_>;|(Hw(ykQEKhdnP^SID27RBw3h7BTC&P6$0&^Ol*RT=N#ce33{BRlkEkXTsC(bB9Hp=>*Jy7<iMj&7OQ0wNX+FFf=s`=4_0O5bZh>#$thNu^;s67J!jAOtsjvwxo?r=ZIMYdxbHTvkrI8h-oqt*z>y*pB0?cZ2+}r;>&KSJV22%g=O&qEq<N{vt3yZ&D88YNF9AlD8G<I%10z!riJIAKtE)Dt_&=O;cX`eDl(;nqMVC7%gl`7>K3V7r%h4(buihK{vPW_Zb8p9W8#a6|v8@~l~o)0k!eVlN|%gdBq5@WWfTolt8mx*sB2>sw?6+3|<Z~Tx)=%p+Sy*AvKW|{V57-9`Y$RO%~xXsy!_;ozkGvEax!UeQnTK4Utep&W>4%PI2kZ9WURoj)XcA{u<yj<RKOEkPwDPJKKu?X$4a!N$3qqa%{9}7W>r1~7|eoT$SDfYpNFa)1VJ>l3{z)V-LV#KC;M20)4<xoHh5s~=1NvAGSqrp?bC}_Ay{&IS@yQ4v#4Z_H_<6QpTl`G%(BEXx}Yu~t&gvZR6+~X!fon%TS{W)Zk++|3l`{mu`;VvOts%98i;@SzX<Al}eqj81UORlMiBHy{<7A5Km;5j{By_G5JdU`NDz+cBF@<9Jy!h%znwF!dK7I;c~i6PSx=YWY%;-`T{f#NIO)}(qC+@FoAp80)&dfuEw5~Mm6$|h)f#Jv5=e0<6}ecg-?T3Gr?za7QQ+q`pWcGN&AQ6v%T8>I#wx|c~+8k((YYI$6+|AN~^Up<ZG!OXhHWc77*K+-Mr)HXNqrdYKYWeE1!kj*Pmw{2vsRu&vVP_h#RkEmggyMb@jK`OH?_{!bIn}S{XRD{V#2CSKpupKxt9o)iK%b30UY4l`Bg}CTkhEV?=QhL$!rkn?d;2mZ$-BGJ`eQ2f2*+|yPg+SOwc0o44nYb=Uok2Ci%3$b{o7D4+_5t<^i$fd~XhS}{O~wTGj2CedtDeKDN$BgaB6%bhNHZN$d_XDkbhUpy0TSIQh7mjh{_?r)>N-mfj+#KPebYw3sd@+^9%U*cPc5T%dq5a~S9{y+i>xmxiMu=|v?hQM>B!Hvp=_#`lgyF53UR5Hw?|qMHhI{~u2ny@my|-SZK?>0grXoncYRKnYdi6n`$)n=6|$0wwI3zZ(d~Z^n;P&-W=3M=OJ;GRQ!kk<)XD_UbdMKDx>>?DtDr*hi;gG%&Lyjk(WwJ?&f0mhQkTRpn86g+Ny>zOqtxQhnPb@~$H6N&N@NhvP;Tnpm?Tz|*F12XIUCFkww?)-hfI4M2xY@3_r;+<0M*#bqBtx{?cBCWMS|k_-k?OGDYQWM{G)T-ejqq!#XmWu2~@*V9-QEs%vC?YOQ$YgF15$)TTGu7J2fYqK*?Y6I3V_3O@z&v={&cDie*qMa07NmY0?OSV1~>gf6Lz8Vi^43Fb1sbzi@m%jXB<Abxj>m%F!^^vl?Q%GNb|^On^W7`)U)F+qZp(Q<xsf(EFD_b$pUa)dZF_NPJ<<Bk4_4pp$t+1r1&AsvDUoiLxdGDt(TVXf(u=K86y`$123B&lz2$aA8x4jk$g3wpDUn$}s`G%kQy|t6Dk+EH}ZeWtzdGEY5?A-f&wVyH!HNBqnP_Fb?V&a9Ge6NM$0&jj#q0-a2t$mGgH1nWip#fID;Cl?RSJaTwcGj<!o&K@uNTx@?3X9zRYHS)6~x9I_|-xKz64i?myz$sH1qCY<m)<ab!G=W62?qZ0h>cplAse7VQfO*sVDwYfhGkM-yTSwsO!YFudd-&oM3BK4}&f^0No=n_owi*U2pD{*h6zku{yF_|g@y#0s7nmpuY_avP`)^W9PA#{HDD(My&H&XYVZa4XZ<{uW2fQqZNE>&)E{FO){56?cdZ|WxR8pJ2pHSw04!NOk~MEon&zdF{gImrZDx*o=jsmYKrX@t<<jtpdh-VP^gg491Wgt&Li@-F`wdM?t_fxsz;k5X}tFAzNvU+7d1!;BY$YM&B&95@nqP8R2Bt~*SusL2qNke#_TGiU`aIC0Iuuj2cRv6elht+tNS1R@Y=WIYPL!y1RW#fe_@+Ax%QavcGP%sOWUm}K!haC^gF3F-7?+rn*>`gg^PwoTZ7q^h=p?qg8NbM(v;d_@-7!EuB*JeGZ6UO|Tz-Y64ryR-(dAV<s~1JxM3H2CC?6y)Z8e1exNz@Vw}{W9R_EjeM29tRrN>FfY1u#z1gF>B+A%LbovshsWlU|^k_hlI!1IlL&b??x^p0Rs|DESdvY$l@Uq&B7FvoGcO$kdHE?b<6`^042*{Zw_5GR^$9JCw38fu#W3!>&$En<0iHOPp7}{l$_`szFzQnVypuPK1gU;j+_?^-F&%Zld7?#LzouTaHsRG<}xA46y!TZfLK~dU@bE&^Cv7K_rhDqx#awj6mOotITlceQc#V8$vn<q5zHG1Vmm=mGeT6<&@Ej>Me&G3&_X_2@{SnpX~zw0k*XR-fJeJGa5_8-7$utUeHE(+UJT+w=wAc-gYX&W;i6^4P5HZXhIhuIz@qmUEf`bZDnKFO(TP8O!CgW)p{-YXZOE=o3G~n0%#c#y?i1x1HBWr9>rx9b<%^Xm%z{r8`thsKaL%k>&aDA%Wii*cVp4l7oYMS?9M+HNtG!nN+a7EzDbdAVid>(HaYilTH^y@)EkFx^HfCs)6$ed=HRmEA$+eX4uHIX>?cu2cBFN7fQ^4v6H>|$wx0Z7TU=X-{85Bb-6lhNO(G=4ZYW$uYFGMk$Dk%S81pwa-kfL2>;ghe&jX?)hPI1d?WZJ&6K_qcrRX58op_s_eFP7hgiy^stfl~Bw@4PR>*wcf#SM~^OLcz!)d&+OpYXqbp)6FLx{S*mD?2gq5967ZvCSm|nlc(Eb$+|&%1Kxs&ghh|9s~%T?M`u(;MO=HHu8V6Jgh0a{u+Ta|K!;|y;Q%6|VSUPjp-0t-T(EY{a&avWCC9GR&Vr7&@6?OxsCdQ#x{{XS7P47*9HDz%vz5<lX-vVmZiNToknA*bi4c>AR8XhQv4h2q^=??vqpX{lERFF=eAjs{HI#l(?6#I=Zc}F`lih<2pME=GX%bbJn$&4%y=5;p!4F%rw6uE40pw5_=WWFS`?P|TM1>O@Eb70+NFvq^KJk}Xim#QEeSVZ=&=M+AsxeC7fk@&d01dDbp(e;l+{L83m^LXNOSp=VlgU%HTt5K1W)P)3!v$B|Ce`8w10yvDw?AR|b`O$tJsVx*%xuin@Ot`a6Sd*Ggw>~3$%g5MXHzryn&^UlS8*Q&1K+2?fWTY4m88P77tFdrMnYaW$TUV|^iT&v29ieo@l*7b$9kZsMcMfu%L?6x(}n%qgLS^|d6k8Txfs3YuzRC!mc<ib6m?l?2QL_7=fj+E0jvssE;jzaQdCG1rY97mR<whIHMbK%yh?PhBJD++y+@8Lja5hvAW9Q-taa|f>|}(rvJ*7k#Pcp{PmO47bY#H6aEXV5UaF{cLAQ6_Zbn$52?!u)FF!^2x_8smD}U2L(L39udE?pU;xG*7>NB6I6r^9_OI%vdUF96Ch+E~ES%A8)=qf5*?()HPh{rU+)cvAQ1oU`FL5{Olo6z-rDwCUTD^E()$Xf;&grOoi#ZX`2{=HK4rlpnk%)(U+PPX>)51j$$$G`}jwObpTKI&GUmDUpT)l!SF&yg%mLe3;uxY?CCh+p`5nOqi+S=ZCIgZ<J_VPZ(<9R8e{l@Pmf?%GtRp<YLM6PR?&I=QG$T50$q8$GH@4GbxImf3jcI934p%xvxq8a+Jt>8;nnL{&{AFrtSJD7Xb!-~=h*z)Rsl)r_PZ@k7azy~Li4fmAr;yXCo-4c|Kt4Q`BDqED_diJAm~OFTea;KtQgwuQLTn{zayc$lbs2%8Zff4%P0JV&a3V`=|Y*^|1H8z5Jnw8?r95x_Of*T&Kc!sS~{a!L6G%#!4D&AbL}Gv?G!C1J9<bL3XY#RPPnXv$@0NjK)S8HCSbu5Oc&#|u!_1Gq!MzEMBkAq@xobd}~D7rMw-#$12u|0sj&Xu`a@)1!o^VuB!>d#D#4J`<mDa@<3`6SqCOA}nhMXZ7)o?fdqwtJl04Yfn(|9e0OP{y}rdue;*EKGE(^M897BXORKhui?>lz^5ZtbY6g^7H^nk(Cx0UN%<EqyxC3f!o?4dWF{++=keFatkEI**5Yk`yqrnel>(Gs**I-;7b}}Y#Zs)MHsFQB?x?%QF{ognEJEvB&_&RMPJ|gkEBw#I{jFY(=)DbHuvPd@rS7uzg+g)QjYR2zelwC8F`!&J8!yiD($@XB@4~xe=XfNnmbL5+X5C)zix1L>B_k%$G6=41&n-$McKWqh>^r~<7s9++Mw_4}SIg!VFC#*A_~qfVugE~CGXxoBZ*XnnN%hsERIq(XLpUmW9N+1~&<#L?A3uFI#wXnK6JW&w4cZpBq1z5hEVGH3Qql-A_twf{4eysuztXTwTAW4hsu<(vc2;>zj~srw6)lJ|@D(<UTmQYus<ASG)@Xg$1)iaDw!tz{k{r#TBhuzE^$tpZ{EyR$DOUJKPWv)XqvuY<Uy<a`r#uk76BDeY_6C3Ih4hqb<$TtDM@rUYm@oO*3n~y4Gg<W87<jN^&>_7zQtG_i9~^9gt1Zw+lk7-L3v6%%N_fFQJRnI#)CK?y5G0_0Aoqw_6soQ2?#CLBYoPk!hiH)QB=7Z8t}3aDo|ElvW%o`gBfmFoQpqYD2#66V49)}d0}cfIm{Xb)E&fY@N;fS&!S&QENTpQhmqfg0go5S=gJhGhS&|T*4rR_>ou<`>uFeOVQ#~R}T9Hu*DgZlmpPe!mfnn-SjVbZ$QdbtsqeG!|IJ1FL9Y|Fn3C1)rG!Pgf35xXSu=HqfOVAov&N4JjPG{B8*~cO=H8?!iv%ze@Gzumt0T~7mpwXAEUBb6^?cMrdBg+;ek$%nn68gD&iN}Ym?X9x4*cwOzNB7uk>{`lp=a8YhK-#~-*O0xr=<u7p#hD=s?$2$%_6`pe74g1c0_@nbu}ZiQ<I;slByyAvUqg>C>Tk=aOvA?{E4M(z>3)y3we8+BgWUW)Q@?CWygiSs)iCm&QVZyFt1mY$-MHRV9c$1_TpKe0iribE7uearfSuCCi;yUZ&w2MYOlXDMO&X1V5Qu{$H2*^&F20NCd+dE&Udu)Qi;4);8`u@}=g!bM93aBi8uZzMH#i@6_k(hyeq?TE9Em^)OXsW|3URLpBYdl2K|CG^3F19lk40fX7!wyEke^G266nz#zvx;=82dX$b`1OZp=-#Gxf}Na5P`+H_uhVd?EU}j+&OkHZdCt$wY;S456*Q%a{b>AcIu%@@G^~{AyOO)ufS~$;-leGA#r;ftzC>jNksAw!tX2sir}f{V>&E^h$7TkAucl43)!*uB6IJWbI!$n)m*aZ(&L&%#tmXgcQkfxI@szk9S|H5kw3df8v5gAhwYl1*Gimp&iS{GvLVl2gI}_%kNCUeA%chxEorwGiSU9yTl(6?#=P3+ypYXGVUuFkk!!IVXz8IYHjC4VI2{W6p3V-M5EDf)5l3|}6h?%hps76<>t0KU66g>5QhrRq<;eXC&mCL#d;SEE&;0>hvp@4Tw|1W3B!UPPBNQS;HppdReEGZ@B>lX_kF2AFVM||!c-#=!&bb2xZ1Z#P*vXFEE1!LL<8{8^9Uu0(2Kn~dS;nQ%X9IQ7oV(bF-7we?2BQo`%__Qt?9U$LC2<hvF0ynd|G$-t`_yZMS<IRa%o|^Jw-KQW68Vuu$`(Z+ap5nk%)D92_6V6J<oP`V4d@ySIB?DTdtWOzQ|K5M+!boG!|;3~XoL~UZI2t>>j-^a(+RZSkI)mBe4NZre_O}+u^+?d)+FQBcu36d$w-slZsV`lCMUco*Wc>|s37H&k2OQGWk(kmOLtCjbbrS0%)9NlsYj{(@V&p+AHOvMKK8savU|OeVYfeb=#g%iWru4QuEe}U-n2&sdAYY&bz(6S6Yf^_Q|VUj$8C2D-=K@{b$h#Swb4CuPdWuYXhfi~zi}rZrA{^`y(Uep><1yq#7f7UGCg0OC{{s1p<6)FYYu;hOSr(VwM>ve$#mB<;yredNZfx)_0#6g6XMM33>00c*lf0TMsa4M%+4%l8goA!`~QY!dYTr-_gcO`FX%dw!6(JY3iHx^Nf@2vRmY8&x<V;=AG?V1<a%ymBI;MMH9}s;{0a+F`n&d4@YmdgI+xptA|lj#jL3xrUfI&EjJ{s7$LIq2ql}p*N)#I_*;qDzrQf~&RGS!v`kqP`fzq9M#B+oE<U)*%)4o+iiyv9KF*BCD&kWJ-h=@Q4d*pVk8IYDz0wW$_h_={Nq!z@(2&2Dq?f(s<ufx{P&!A-Lz4OE)VC9_=BM-WN1^M!0MnVEFIDat$X$laDLWE8}$KOvrhdkVm4Q3oPGjNaq14LYFu#4@<XLsAu!Hp6!zc)YJe(up%bQj}ut}eoL(496ZLON~So{J)!fu3A80s3<c-#_UdE66X?;Cdh>f+FhXSTNeW?<>L*J&!0*Aidc`bx=BYuU8`$dt}_*y)T+rvh_;m)kN&8S&M%Vmd~aO418&2>};5ups7&MQ=_457@Ty?^FY_GN#ufT`J#Mxz_8YKCFoZNRNZ5%y`?srfBG`e!;+B{%S>sZM%@;VMoLr|Ta1u(n=kZp^?h;BdsedovFC@o+RLp979#xzsbnzX>7Mn-U?WxW{lgUGi(NX27pW$pxS^S(Vd)Y<X7g!uZg^yaYiMXl&@_D8?|pxxMspD1Zz&_N6&SWD>DcWWLfU(y`df*l6CC5^UP8uPz(Q8iz=B>b7f9+A5n-7ODzll_G3#@^uhORFXEITtOpb20om?b*dwKG1W>6SV_I<n7EwZSBiC}iBp5%|nk6kY(LZOLS4Z?C{6;K7Z6<Dh_@<a(3Mbr*mI4BBiWKt$OW>af^hs}ASOdbOS$xtx#UA!nGq%JseYx4n#S1Z@UQ`7U&fh_l9R8BtW;PW1FKNum$G^01dgG5%s&Jphk@3yyo$$<ie0}I4H&!f;Zc|Vnh42K5Icwn&eVaCRa!K_Op0jZ3n5|AaaPeeiHMi$brQf4dy(1qA$z1K3CcyFF(VzxH1II|`;qX|n{278H6b5fZuYkEKnn9qZd;K1?l(-MG3Gv-VHdY|Y&10_-bp;R}U4Nnx%N=UGR1x*DG?LZJcP1X^0R8jFT)k&;FT{_X2SjjDMn2sqZ3mP^}CR5w*1iH{X99CO%U`VN*&m%q3!+Xw$^myE`CfCn7*ziGMc-A~Xf=F8o>me9G#3?bW7%kVYjt05`-;~HWV&Hf>8S@bxoi!gG4u`=?IO-Qa$7S`h7I$>EHAfxDk#st?u!tH!84MisU^4LRW;bh9)Z(jG2m|9>^QL&anVrpqo#jXe%;)?cCC<c7Z0mF)g%oEU+NgN23POV`Dz;*o6G6p>f?$HcU{TU{qIO|}kX`a@?A#;L=X0Xr5TV?y<cER5z%=d0qM%{}HB`AVXf=tg%3P|l4wbc;QiVbowqSzbold8-&WU_d&53$a%!zo4+Vpg1b*H1PlsT(g`983Td@Fp~o)$-TT;>Cj8-{X+;J7<9A$+shIL3NseX6z^#sgBix-gDQ^sw_e)Gjq)3lK8qYSe>e)2$H{sYg$`i{2gdK%Gy;beKHXq{2Z$qOC+@!9t)k8femsp)6%$axOA1b|oUo*fC*f#*C*r<6i3#nbc5@g4WbXtT`80EI?ryrK~j_ItVn|P=)P%w}VFV#)@OXN}RPIsw`-9)FURL*2HZQ80MrnIAB<tbGBsJm|btUybRVGtn}qJGzW7cFj(}UqQN0qGMib+K9;qrlxd<gPrjGKc^r(&U&i-Z)e3#MLe4nzFd)nZnayluk@WC@Ac-Hk+Ek6^EF4nl8T62i<_k)v6C1;rc&dn}arA*&zsguBC>h9dfSn-Bf@zu@gMdC3&a*qalc1Y9bIwkuv+QWjGRLBgrS_N&I?;h83&aU}xq&t<1W=$omh1r{6qwc?2R0?QD+q%oryy&}?ChJ<Iq0zv7*;|7;1i1t!vhBkO@;)fq+ul>8i!qoAjXNGn8;)(nTl=Jl`pn`@AZF>F<jo2%=)U~oxuN*xiuu=8N%IJ#;W~YLlnH7yN6Ilv!hu^b3-IEbdVRiUAC6{o$1)r{WF)4pNYtsEd{-e>({np?md4pvSum2Wtg8cug1iC(#p=x7Ud$DsrUcbYwg`E*DeP7?B4I<|2qeC)V1j67=(?**I;R_BP@Uh9&Hc>XPM#9^nOY>B;#!G%$a}#k^(>$9_xRM6DWWIB7@nGog+K{^?m#8fP?dH8R3)9yEu7YXqXue4(6mWC@6e{7kr_m1Va2h^nXc$OHhEcb}m0M^!6^c*ZAQE$UzfDqOnZP`aklMjk)yZI!4CN!Nwpg@e|;KgoA#}GQ!u=Uu=9Z6;Lp-iQUER>(;(6_BxL5&fCA<Brkt*UnBZ!&T)ePZSi~8Edc>2Bs3N<faC#^9X@6#8%Edg7`-FE<=#o?o}EM?(wsNr$M#`6DB_OsL8k0jYzYe=c_IH=_s%_MkdjV9Rh1E|8BjWhJjD4!7gr<t-8JW3ZPB@JS6RCh1x1r`AB8r5c4+2Q23*l8J9T`<({n~=f9bRfS&|<f9@ltV#n_x3{|))Iw%O8JCF47iczEbwAc;-`LU9%%n)?1xYX$KmlhIT(Qjx^b$APuaO0f3PgUv|bSZ<W(d4mmdj;$t`2_|Nl9YBFvo1Hc}N>Qa#VJwXIC@3gmL_yIi6RidpG}R_N?9{#NPM1sDj7wuFjmB2ntg~jun<?=E$-$uuED+KH1&<7Go4nb!VQMcFTr39Dlu@B9#&Uo{>8$0f2Tjmy7N^&euJ=-cNt4lx0!V2;6az!Sg~8>y%m$Z?OXG66JPkcC8JXQqCZoC-gn@G7r7l|Mg;9pa^@)aNATpo_)WWr|RhDLDGK`lZV=<rSX=pnfQ1o!AQU}<~Xo8E!v4$`MXf)0Ez2GoVT?bf$J<QI0E_Pn*qn*wJG&z_Frs9!LV`$^gxerfRv$C;5xMW-|PdhkRD1s(GST{?Zv$g8L0=7M#8Hh)FpT>g$8mi9!ME=H)mYx<LsI9R-<bxi}j6EjhCC8S!pDpQG(Vu??AKI@yn%8c3WUW}8liqw3hz?4!(OeU7*s^o4N8_2=VDt8fbU_j1`1mz<QoF}Ys%*vLvalBvJ*HlKIEG7A-8N>bp!Lxa>Do@iOMs>Z&!ZCB=p(nYLrEnY?|J6_CE2WYS<@*pfAO~+KGemBF6iswfN5!DjvGU(VMY&B`ppKE1}~~q=JOagOX|>!5X9yr*Ry)?;S9a22S)Wdg_#fQ{m@3Iad{MS=!IfAJe7vt9W%=0`7AXY8V<aGf!PMl>E41uQOyzsY8cfrQUiyEg-djn9}<v6!PF08^H3rVh*}q9VG+&VD5=yOD^|SGL~D^B8hs||KIz%Sbea?t&5i0zaqXHql}R(HDo8z7nvE)zwVLU+BDD+)R>@FyGnrX=GMP+fZKr|L@K~f76Q|Q~Q4vb234!5RJEzSmR_ip5PG~8H&Do()4;PQF>cg@?(Sv}9+Ef+LYQ^IDWHOn|bFtezSzs>k*khBE8V>!BjnoO6Kxv>n8F8wH&BocfSE<_AYScaWXjuBp@mR%oY;;}L4cCwurA0nqs_~=dYN3q#hdu^LvjN+wq2AwfUXeWqa);A-e>AMFhK$qODy_BVCX0_wMaAY3VSbv-pkEx-8m{P~Vkf>zr-hj^(~8sNka-%-@-Ycb$Rt&4R=NSr;G+{EHLynGfoRZZFl_tBPL!Ea*;qMlXg*8Pgo6O^QXlO;pyzr1A(N1D$J#Y}`xAy|pZUxM4d6m>kV51m4<e-kFK~puAe(K2=VCPzYy*;mgNjH4a@%#ly8ep}$Aa;cz7>=JJ$M=$%S2Wji~pD;Ll2TH9OT*tTa%BTC<4R$eZV1TW>Z&n8_R|bvEHbJw;4v`fF7eT03aTcN#x;pG#U;BJyL#@p~zFq&jiS^T0ANRWem+ogNy+M27mwp0D=HT^B}kgTP!Wh^fX@xNKdQM!3f#^-lrJes2qa|a8zOmgh{eV(JL`;XNoH^6Kb!x4WQwLeAlMcC${}nKI1volXw5a@t$HipGH8<rA)<qbpIHt;hD-=O;ga23?x{RFxJ&|r^9_}Ku#&3(?n+h$&M)}+~!ab{S)$YIut!Fa0-qiP^C8)mTVTM?yw-<{o9)an};>Ji-?j$fEC1SX#}HbM_U;y7^uEB%@e3ME>JXog#V!qYWeUanH5BgJ;o1?UN;70Seq5iT7gRt@C>3S5{HON1h2#)0MsLrnZ+gJwOKM3Tzk{%+$-t1YB3<Xk4fAvZ1JMPjc~m}YcD<6wV&vacv9{d0**tfzU)^9VeDt`(`d0G2ZuI=oFG$&i=Uo{8ODMYPpl=T8!?(Vk%94_H?uZZfWK&ojwV4=>L1R4dlaWE1kGe+W@G1vXh>fyb!TeadJba|!7*+{l~gF<X`_8K=j7w4+Gu%-k(s^Za9YA!&{<=a%p1&QUz*n4V3piZhQXidJb(`K#?V*vHPoau<2ghV_|Txu+8g4)W!47I_))7KH%_}t;D4g{K2&YhKowBvj}jyN7DnWc9J+{{i6r)(Q*C8>&x-iUyyt!sQP#EZmZOB@YYR9{@C<YKJc4IyV(-p%@bAqs7;>9>@@f~fdoi)gy+_U7k^0<~m$HGnla$10N1&2W{Z$-O<iBTJg&rhF6qyNMIE1l7)8hf&DaPB%SXTG4$Xe6zPNHs5)kSj(u~E8THh2I+)^h@JQ~+(DZ!3%e5`@S9q31uUld7J5G<#k;sevsmR*hT+s<l=vi+0#PG|10Z$CE5SYqE2PwbK_^#m>elS%<~XS>ffZLPTa^^W`pRH1`?K*eSS%bjPfmp5aV`a{d>+?>zkUXARl*28p3RN2OyX+KWih+7n7M)uvRpEivAn1<k9A^N|J3=}mUJO<K$vpldg8Zo4tj{ble^+h4Z9RXr5*Zx{ryV~3ANbG=xMlvc3@ZKdAlp?YrqK<shN9=!E4l~n0~ce$WW1ubdMNV)+o=!2zI_RbG#dkS5_BK&rdCVH)d)Flwh8(fy&A{SuX23Zg)w?L`-zH{u{a8}&)L(6KhdXQfe1yB;Q)vWO<y<@_BS>pVpeNLWOfSVsamB<-Ki!LGxq{Jx}JoXg}n?A;(5JKI}bb*6D%fuiY@rAmGgy6D9>}f__D6XaI6Pt~$(Lvx_0N7H_biM6NZQjwU>t)FdyWx;Mz$5z(H1^Y~bS^jZmWhUdqeIT*+ud3YD4jUsTyK2#(M5FFawi%a!q6dUAWTa-ylEVk6QVgR=yh2JCgg_xVaUZCDVJ&ui*Z^OGIhV+?|as5n66>mmx`@^-*Dxrb@pk)8)*c#6}Sph$Q{6r4O!r?E6TGINLzzUzMYx|1QToor(O&+GGrKGD2nMZxl!q~AWF@U<#6-p^D6`)Ptv3D@*ugrI8Y+3ELB-CJ*#yp8AVGD((B%BONF?{x{Mu(U|C_gD+W26<4aNmP%b%r421w45_5ysXktjfUhL2aYelO)VKqnWSCMGC5G1hq?9Cn?v?x-NxWd%1P1t(0VP)P-j2I(kIG2IoF@{;l8~#c>H>kzf>@?KpqK7TU;4It6`2R|OBSX_GF9VsS=^2=gT0Cc_brPuR>bLm!038DHm_%`^$_o(rJP%ps<6K?<?^#O4%i^)MHiFq^R(@fIaSF<FeflJ6wKY--8?vo3!%tO{Ph+gpCeff4NPmKH%bX7~x;E^ki=lCcCfZ58#~&Lixy!kF(yi^Y*$CRsJwz?t_g)?Jrho1ANS^rJd~UKocizSS+8{fmBr+M1F5(#{I_jZUSvJgemEulFG82?5vv^)*F`EEu#W_=6n~t2%@*u5|{K*5YD9CV}XLPDiKLf$mba8qF0>A;Nnp8rfi7HZC8De*GIoRimk#57;rqf0+2@C`pRIHZQL42O5f*lg9%Qs>$Uv9u#n5H1TKRro;`f?nH(?>uJ@gNJQ|Jx=yaB6Dj>2;dZ_2-d03$~73T>Sa!HvzU<28?=|Z?C2;;M8ldlV2;Rxon|L=VoC9?8_{y{v*Ex=82rsKBvjkTo0c@sRFUOxnLi{W_4bya=@*1(0P1BHYKnjGNFe#noOiUs$AmScY#68x}_)wIb_lAK=kp7=Jz@lxRZ%n_J5`z`@e~ae+bZQLNS5CCeN5?1e!(ft$(srVk3D%x8_@Y6rVD7Wcwjf19t}@@%p$6D|bq*9WT4h!tji+l<sHM$u~D-72tqSSJZw(yLSWSH-ZR8=8sgR(T7qimJN1JzKyBiQEs~n8*b1P$KyvC<{xA&@Tk?!+r<jp!n8XQaZ?bcWA^GwhG)R2uP8w<l)B+uYCl~@)#`c(r#|-2K}>z<HFz9;hXE;f{ke=V@eVLgs^~Z955@?Ri%CePTg}{X>$YUdETMHYG1Us~=+lUBj>!h~^XLz>uwr>8G<eiuYXa3_cC?+UQL&q9Kwv^dm=4yG6>$4n^b0ZFkrCH#{2;|DKt^OEB8XXz&O#V^MEN2E;u8Ms`_G}`S41y~WCO2azMTFH!6w{(y<|{-dF_?l?J_B=sd5kl{{fh_ua6uaB8Jcom-N8TCdp+&(m&}Kll=MEm(AfMqRbMxCa~uH7dB#iUIO%O!gdlG(<Z&F&i+rWLu=W<-+~mmk&4~=oa-1L{(6-KbdMzOr*s(ulfntzMpwF6IEdI?`_4>A=BA{}9+huqEQy!p$S)dRE;f6XnhBJ7VDECKzT9S7bS;=o|8#6c<O;1Xz|Tzaj3-T^Au4!CW$<%$r@XgPA;U#O>o@5k-PgCNkSSeO3Oy|Ho)~<8TgQ?B0w^0e<1Y@U$B=9RD)M*_jRB4@59XsKnMFQf$qq#Fnz+yo8#@JC<F^BQ{L%0Ev;6o{q)9K9XykDO1E+L?SBRN#&{d>hgh3XpOZOz)1U}&<7R3(9$dAquDw{Oe<^fFbj%zzXj!>=W_&S@*x|Mw}0ay$uuFQz@RB)m|Kp-$obp=B`W62mD)sOh(g5|+X8aOI@|Gb=>F?V2f6&U&CYAJjJWwYUYn!2WB-ufK7oyE;J&*J`GGW@DIl{)J-{48g`iagZPLfN^g&-<DZS?PEqSC-{U$LA<UvdT-IqNIr<F)#DB+Q0<-(~8gw<jVtaaBHI}P1QE^)&u&MMe&G-%l3!gXayGx-T?tiEGz>SStFM@{OH^F+nIEkGh$sHp+eaQoipWz?t|XnvevjnsWC6axNtH5$glj9_1umbwDC?OPvR%)W_Iixt;!1xm`kdh;bt8@^s<Ep<64FjU!S8S=`K~jDZ#w+XDp|{Pt#v6EdS;8z{&H1^s@1ii?6t==SRl7<ka($*ZSYrhdRqfr)(&*8^qmZ6%yP+L*20nL_?O<#}y5G<Rz|zKI>*?yjZF$_J+8(b50TO1<2)(&wl_d;)7}$e1M+jqRC-dIN4{BJaOoZ35UYar~EGPi@^{X?f!@6lMGDTq)24u^`v=Kad451n;(K@8z2|R8!hKG)Ww&O4L84p5?FbAP4!X&V<IlC<jt_Jk)<r|k5`fw3tqO(&CXfi0Oi(eun&-`6Ur}NB5JV#V^YUN1)(2ZNH%!qN2YZP1|N{~h&WK6-(%>WSW^16Z)JW}Lc5pN7X4FYZBgq6W|3>n;W8$J*zV>w7uduSy`=%qX?HwJvl#ExP4~8DTK#rk213nyIMrD3jLI7%R8(?g_@X_fw)`mmsP6bhiE<;1SCXXo8W~FYoc^^+OuBe7wZ;<0I1TLRS@~30MT|Yfs+magJKW(&IC3b2MRR35z9xoe#B`Y|HZ-k^5}_m4##jD`Ch4E8R^@{yFUzbTK$Mu4mS!0-y%$Sdlp7g)-<FbFwr<4a1(`<y4^($-0kR;RZaxxnhnB*AHKy+^`^0L4#Zqk?KU3;-4#4+FD~Kkx>?E*#2RE7D2IEl^;*x}xwR4l2p4G@nxT?=!-EBQimV0c{HfLW}u;uuYsKeQbk?Ogfe~eFW&CvS+N4#>@HFI6lWm{?J=O#niM1D}YQj?g1R>8f{vcAgpmSB>4v7`($gU+a1i`2m4M9!mv_p%Mx8zN3EWF6f1TXr`<Jz*025-z@|RIrM@Kl7~HFNIsCrLIIH^n1l5J~Ll!PEw%7+TEF4FWf|neJJK=$_Z#zjz4vkN`>}t@c*PUtn_q`o@B7z`}7sdme?Yz8Im|uGW*jUstjgl7nf0g;120_PCE_nyFOiqh@I&}(`UAbF<|+{(_%;YSa?EU#%x9YvzrP8&S9$m_Ee(cB;83lKL0xVC4c1&jceuogujB(SL%ccn+fMdEY=#%$3>G~Zoq{iRM5KA$)6zB^8h}1Y@knr<zCCBB8K9b5MBnhVl11aRy5m|nW5>>GHlTmjJz<!ZpmQ&4~aN*^;SEfer%tMw|~qlA#u$+n#_O%02Q^3^0kPxV<YwLh%isoj?&kAJw3Q5S50wO<CqUg0j4uz-PKKAYDN~*jr8CO-TlVaWIrP3itBEk3qBm`0UQy+S3NiqtXxn2f^Bb_31{317{P{G5#EGDpvwK0gVG)|nwu|lz;0Y@2Z<6@vc-1*L`vA%rGp7+=CM%AV;GX7_C-vvmW-JPrdmI-8?gh^i8gX-UQf|xZk1PICL03SQm>C|`^*jq^&*BUvJl}J;}AIb0qnDbC&{O7d#|p;K!s1R1n9MAH$H_cc|1=MTnm-nHK~IBauxJ7sdt{=z;VJwFwcrXxC!a993P_`Cx5vfs1P1do8ZA~EHf&z^b;1jRU)#{zT^}sE^y|x!PkHNWOi%UBtl`X2b4q)0s{1E;w8F>Xpt0<Ckq2^_Kyhr!T00nkLsoPk->IRR*5i-RPyuY9}milC4`g05GVc0UHD^oIjeZ3QhnM_0Zh{+M5-bZo*Ad?P76=*Ax#-c6}usnkQf?_$P6_cLfgwxzaiD&wBoEm4LKb<|B@s<pIuLYfEDHfq;vT8Z_aacVlMzkDo($=u=%{CGo{ugr3Ls##4MF0R07Tf+xstT57~UkmwK1`5&g;Ze&L(3za}tZTYG)!msqx6n?@;VxoQn|sz5Sa<zVZ7^5ivM8E`nat=54htUi>cNE;B2X189EYUZRVC9KRaCveDAVCrt1?5iPjXHvyL{U`9OvtC;iog3U@ETWuaUFQQ@lhFclq}M?QWa(}HU!t7iURYPDrYFxiWo^-phvS}f1>jy&L;u%r{Sq4jkbEK>9kz<uaaTyx(}4_cLRP8>Q^0Rs4wX=evL7ZDC1!yg+MD753B(@J8*>_e|1(9LPESEcztI(2Cj-?8>?q^$h&xC;a7J2Q1&440a=)`9vQ!4I8Zzf#gB<`eq`$XiaGvlOZ@9S0iwL6KK=rf|=<9IN!lr0cNoeYnF*(ei8)QQbxOZSlxaHDPZ0|;pJ#!58=mMkByLQ6lFV(1~BgPcAXcY}h*}q}??^6`E(g&qTuv~v4bEWA=suf<6Q%Z5n%O>sX>7Eh4eUxb#Q8WalQmEHQW{p~X@b4n%^adHJqAM&lndzY__UA9>*?V73>eLgVoFp0gh>VWZ<k3#+a=4rYF;gU9d-d?f-g@``T#Vrn-WJ2|9l2!|9b1M4x^q<@<drzYA>c`jlmP+n*dBVHV?j%u{1O+kdtp)hy-U$@UL=K>r8T;X<u!AMvpzk|!v4cMH-&%$V1HyO%Cjfx43}dMbvzX&cspF_?#bhF;#S}W_3(bLW>{1WP7@SiSlF6|bq(pw6sC!rZ`e{5pXSAg9kDAAatjjz6#QDwqT{RK;A6W-EP*ttE?dma^*>q89Mgh>tnP(@Gv%VBrKW4q5oV)}I3Hc2Ss;*49s$T-FHGNM<nH6XpfsMZJ`R(?pE+?FH8Ifc!e1;u(*>hak=feIlPTT>Ap|-w4z<56nft(Qo90t6V+W_z9hy>}D0NoI3IT@A!Tq`}1Hov+mk&+Q1>rJ7H`LM>2(_UX)FW`>0e*~x&kFP@b{Ahj6-!kTn`<jLegCkU3Mq|Pdh$)C))Mr^LQnXt2)-hJqmkx1;72Wg#9Cf%`Yt3jM9`4tDP*=nH`3Y??pC-tDq`yZb_WiMg({9sM3VoXo2+_VxW!9wHDdWma+9H}cbU;rhRQaI6M%>yLsLcDC4ToP*q6ODy_yMg&18)fGZ(H?hiYVT853*oHwX`z$gnBilIRzf(|Jh-MY>OV*M4T`rN=i*-INDV)&M6ODIr=J_GS_E{e?hb_c3jS@4Ho=RXI|7EG%^U>`V>fAHy0t^8GsX2NWB3xQ>spUQzD82>Xkn{|EYN|1xOnx#?=gc&*)5d}r?e3D5lcm8=JNFiTS4)(D9&YK^;x6HD;XQMqe<g;6?pha8Nczx#2rrp86`ruiu)ax3we6IG@%Hk-J<y_8@VJvRxMZO60epyx_z`iJP`_PbA~v0z>M7tdWV@2{AU13mDueth@AI;cClt#of_p)kwRKkT!Ud{!r~-tiMCZ09Y*qQ3ST%f5?A@kHPy2l7ZSeXr0c+CAwIr~2LQ^icp(r8o{&Pf*%p6md8KxAolP<6cT#HSJ28m*S?hBqW9gT-f}b%-_gr6x(R(Wk;wZ$ON1OI)p1eM|<xL(TIZH`(J@n_p=o21>6Y2dV+Az?zzIbd8D}buqRL_!!z<0igMj>KyX<XcK2F3*O7pk#HSO&o$h$Mf^eqjA4R%2UT$>UUx~{LM;h!k==LA$_dlc+0CNv4V;y)vlX*K7S(|+ntkM`x^{RII^#FlXUQ%mZdaq;cNOL>&(Gi~|iVn@uKU88s7^?5FH|Vtmh?gCNw+9VJr<fd1so`f@9ls6W`5n$T@#jUik`s1juPIi&Ik<p`)X66s2UF5?HTazJxDygevKr2*YP6BO>?AZ(o?+Zfb+LnBdidQFAIB9!E~Rw6ta!)Vi#gie;S9T_?p#+LE7#^(fsc<K;&uyhmrDIgFVztm!B5_mfwh846Rp<>!2oGAJ}5odZam~k*=tiNOf4w7Btz#H&B`3t4gp|0xLlQtln&`nHV0|{aMv1~Qc+>|NJ6K&bL<k-^4UFY6fF7Z8iVg>%|iF?r6e+u!suK=@pFHVvue_1lor_^uu-N2Hr3D`)2Jh0-GD?WxNsj2u9i;63^1a-M70*fASmk7g^*~jfA%-^5W&_15JNLktM&)d3EiI_9sES_Gg+-BoLt2muUxeUm&C!Ixad^ajbc?p>)|QTP4(K#IZ31BMrn*IPj9m$N#^B8ZF1e#yKrSv&TvO|Z~YD%9&nIwASIyHEAA|}>Y##j`5`jV4wmsKpc^$LLJ#$YZKasf#?+?mg$!-PLn!3}nA1<w81My09?V;ST7NvTLBquLg!hSn1oa;Mzy8IyoBSZNyK>ds)6nR#R6<LDGa?0)9ISQiGW9@&2YdqqMt_#^8-fmK8e`Xgg;hv3mZtH;hLWGhc@P|E0$oUkJjEp5=B)QG5#~}__ho7x6nlVDZQG9pa%Yx{q(&rR^PRHatU@?0DX=et6Wt6CAxV)wZGY~B6S+vyJ3M26@^vFhCc9Kn8JFZ~qHhxsZOt1QVl3bkd%hzH+29}fzO9O6JwaS74|t$aUErbU_TPs{e$EzPd#)s2GtNLCOCm~cwsAnigu(v`3BCEhf~fheB*9^eXD3+RL;9^{{Qu~lR3#N2+RLI+OyaYw8OvlSBNI&?;(3<1r6Pp<t5<i_r{G-~dA@a$rMFM2@F}c2Qwr46oWw&TCpv+x$eNN>@l{H_OJY2NUUWK4zC0HNskIMi`R9|_(F0p^*Jx154C2>6G)HCZuEs#e`G}Y~mz5;Wqpo5f8@_{w|E+W#G0mJQ6$X-u;hpHHT}psmUwe=O$lvIesU?Y3x@mFlY7n}p<8p;jZdYGUqemU5^t{z)P_+)>kbHw@Lb=)P2uoEVG2tOY;PuV0FYBFDelg*edt)8s9I~PwWH(-QSV?on3I(cFjdk$q%lKtFi$D_K$l&y!%>D6g-Up~E9et`Qwobn@RxSA|<C!QL#j@kB(!uS(I-L>P-|b*34Oni#R}sctrd{fk2tO?UsZgM+Gf>&rSbiPznN8~Ka&*_sNpg<pmfY4x=1V5}h|ZCrwt!e4q$s+~qF~girXmD4QN}}cDz(Xf`h}BOZbk)>>J3e=1nf*o6HGUHG!9Eq*OJmNN+r_?onU<5%Y~ef|4v<w<dKto!>b^IH9BKkf0Rt$;yyqRYdEcFDa6vLjz9ayO=ZgZOg5N#*UA&HmBL!eshL%I8urgi_;OqVr<NgZVw!#ll1kLRiPkk#R<2vN(A>QlQWs!L!i8<de~Mn#<F72>oP7o6a#(dy25QLtQ(-uzTJ)3p_U8dIt(3xaTq$M79~PkC-++d>M-L<-#Z5Wzd#m;UAW-1J4%g>P8*WQwGaOi~@}Yrq3$L2+{cKF?y?ZZ>TVJ&r^q&g;jfCBLs(L{2e&EeADEcDv+9Gh)rmJ{uLJM~L;Nr0`!B?Q>F9Mskei#_edej_R23B@*1t&izQg$ajpfD9o@bwg0XFbQ@&@y~cJvU1dpOnKxvnybiB13NMbxXTwbRRjacY7VA*0QVx2%2*&tQxECA+V}t31TRXzRDW-iNpg-Qv|)Q+NTgnJ4CEnaui!rK<xVXxbodhyMs%u_1DR`Z`qU0s@>C@Q$Yo`N)_%EQC5n+WYx;k+B4y-VGC5;0V!kPv^HdhQDdTcXpXt*)~wplHL(*X{`R)^o<PIi*FkTYk?w65vBxSppVQW9JK?YC*_2i$8}V?RfN{3USaM@sq0J|$f$PlXx6Y*0($tA>9X=h_^~S{#>_@JH-VNznOjy&V|Dm{?8e(QZ=&}7pt*AR&A}Skp#sAK_14|5+-r5K86Q+%6VFKEX)aUowm46N*i?FDO@xJKmA)5cZ6_JDwhG!pm$h~9K>(6pBf%zl_Bt9O0g*$f1LsvVl9ap(v(RH7lCM)f<)Jpqr7y(+qe!BNE$&|V+kpU6giNZO8*Z;2b+pj|J{lQy>p2B?l1ID1<tnm$|TNSOmMp&k<@gzC~mZj5;)zmcU=j9E`G#)K3ek7{oHsII|xgmoMop-R~Rr<vPL_%wB?4I>IO+H-XkJm@xY%3IWgs_#pv<?f~!J{{ME<>%-oBh(LRh|9f$MPGQPPE#>f@oq3M)<Vy;;Dq9EWYY^TrW8yf60%Km&QGVffKT2N@+ofC{Qiw1Wp1OYU!mgJ@x=N*RBLyp}LZ^p9RI0$eBwUugbo45axSKcv?NGQbo~Tg(`9*S;^ulMSH9mH$`WU6+LhthCh(?Y{MO4QZPcGkB@|=yw?ou$dZ<_-!Dmdg8Eii;0@vZyQBHqU@dBh!^zUc02V+EBR=btP<94<BFKB49G^a4LLVGbsED-m6`>%LGU@!0f<SV?e%||Y7XZg?Kb56^h4oOIciG5QLqo+9cSo8Po+<;P@p-Za2pH@!BMK&>A{J0d-Q^UnAJc-Gsw_<|Qo41J3SKo#>$&!|f~W3SC%l=$H=F1Wyg<gt(cjYIsi1aISH(4fvJ$RS0N5JSCgJJu@sJOiB*`TNC+IqX(2U=rDy*<R*bIi$|M$lN@oEtWo6#UNpbXdZ1(r^#80L~Ly+-b8vw!gC(t1P@Km2}d9ONYe$`p8XvZdFs2A+FqBt+)02vGw6mPe&TH5W|r!$hJA#}z&se|VYFL#0!Q0GiVJRV4@VZ7?An>I{{jR7}%hZHVLw=eZI)G=c%GltfoFpFvkq;zFsCvFY9|j9<R<piCEh@xWDr_EkEOR`1(S!l+d_m(9(cS;*^?N?S#7LPCz!E_vUYGMvhc#<=j#ErLqYfNr7UF3fosPRg#L+1V3MbN$(u5v=Dsklc8#g8ba+1XpfrF0kn*CE{(VAG#F+$|7OspU>L=%E6}qIh4j(o>kqh#n;0#u01x1K=+P>;4+BF8sA_8ZYQigUYV@Z#kyw|VNvVu1@-fv^06QVdGqhrB?P%`znQ9w5RxdB!uV;=$|Q@|OWXpcZRaHU7vRF9Qx8idh>*Qzib8PJo`s+_<l8_|tI>Nfmq`5S2Q$#(HITp!agZlH!Q~7?Dsw_b@r3OJS<$8zQK@?X`N-?>_(~+vaw(gpTBl#?IlSGl@6Ll)M1MSj0VU5yKd_F8d2N|UABqv!cG%^5_Wff<C=QQwD;Gr_4%p`So1;@8e>;`p!D(lKIq6|};m_=Q<e3)?nL!yqZD48%Dnx!6nEn%k=GniI_H6M8AT1JUNw7k}tN2PwLaaHF#lAd$X<5GLov+mmBvg%EWsr3uS}RV_ZC@FI*T4_1m^|BHD>p-GY+w65)k|838lC2|0WLv+`Y8nY%pu||WBs2=+Tv}YY9Y&`lpsnC*6H;$Gci`^IHrgbtpPZP)Ic<-bbaof9rT3)MwDhMTngND@MX7^IQ3clVu!C!*Ks+nB%+w|i0E5ojMq6B8J=D~NJ=ebWrbd>V}%e6>4T!PRwp(khP<Ha{{JuNbv=qpN(I>D&~44<^gfiS4A>~JGMS)81+fv4#?aC<b{*c%sLa%EggfL<mM1K0rRh+ya_6C*ow5|{IE@Y!9%w$N9%yW<JQ(sZ%K7y~=SL#pPq8zUmipLahA6o|)*nJMJi=GDRkX-RHFUU$?(|X(ScDi<cCDl(%?=jLd&WxNpy6yGcBdel+6UJH$(EF!6#hvnwbByt<6w-^7oQSPqxTTwWz0u=g_)fM%T-|xWd#sS;8qqXEzzFc_rk%aLN9x!1NCKP-=(|^WcyPD4^IP-fuB_8JTDrZg9G%T%2RT;7W;s$%jm!ZNsn)#BiwR2QhX@R40PA{4GH><-!Vc{cu59J_i|s<_Q3o^<%}r)_p%v7fu|7(&g7I9^<eThJK?(R#7H7p_$KtJHw6Nlb48ta<j2!b1wVj?p$rti^N9D~?K&7jsL=O`65K&jWFa}$@e710p**eUUo3T+WJF@r==rFC<~}*Y@||rufSpqyZwki3LpVAj!~&S$*8ymKkl0Boyy6?&TD@l0^LM%@=jF<0x(Vfy=lxu?wN3=fjtLU5F8XE9HVgz0SK6uOVf+8Gt~{_Qhw{z-f_cnYRnkk{Li^0V3tw^pcCJf>wSCnPk++l>glT~1|F*v&c_F^{<(~DVV21*Fk)m}>>8I+`eIBzk>j73v*R9{vO6S1qXvx|B%ln?#0<`R*@v%^m80~a~JKRt5MMFXb?YM6jfps*+#=mS7{2ndLC)Ao5ov2ChIoKbxnP?wUM`JP%kmmt8k8aR$2*Cp=LRKMdzx%<)$8S@-a8$qkkVSg30$N<078=`9zXd^IV$Q9VwR0pL0kF7ZtZfc;Ql)pD@sXO>+y#*PFpj8;hclZj5$GkDPW(Xv8mLLJI3z9tGqMr{xUzt5jXwL|+4nJQh+9NIHSbOrmCJDUs5vqs^S2jMKyN}~2{nR<aRn-dwG-=)v3h}Q=Q$VGX8W%}wbPtrm>2d51N5*5l&Y|FZz8fAh*BmH0aw$Ra#jzS4DR?G$BpVpPVkBC(hsGl2ohB})g_q8<4Tnpv`;-QL@6wd4JeWzyOVNH#pXis^$qq*kvCYoWFtoh+#P6XK_(dsYMq}-MESUxuuIsPW`UdD70pzqu3@w1uOy{FgK=}Pg_#y(<h!R)$Z}QJbt{sap`7vQJ>IfxcBq1HMbHX9gPAl@nTB3!h=0q|Au~8hN}%~j(F>8ji^@W|CD`(q!1Hc|=^Q>!@zb#A6V56o!S_HTee`ZM?gLR5$ze#%r1CLJT852jqM#DIOMw4W$7WJzG+wQt@!MW8sFUl6*wgXm@DqdK@L#ZLSt9$m_it+q8Qh&9)(A2gIY5p<JJaHl&T=jFEuj3D-GKod`%7<cId3;dj}qbDLgMER%|S;sVOHAc7$e-WtXgfjS10XKe^5Gm0pe1K2C7Me{QB_+!3<6D%46DCH;7WSERnFX<571ZyHV<<=p*?HQ7S3jVDIwh;FQ4yPLqH8PR6v|{b>`5D|D%zTn!Tsy}h%U<q6l-j;&(F8vzj2xjZLPsavUD3uc8#x|77e=Ma3_!b&z}myrZ(wsQ)Z0Y_#%F;m9K-(2sZ+()%rE4nTQrm=Vn2eK42H7eRohdf!oN9R{GFe;U`z2dW;#qO!Ma)+9j(K7BfFjWImt*0iguf}b~tlBZ{3&4Iy-o@gQfC)x>AIYkH_Cd|NCGJ<Eg%1vc*>|3)i|Qb-=Q!CR$I^LbI_Z`4NJ<MIKI}h4nwTKM-GmA0499_DB1XcY4SiHYXNI%2n>2X|{FzT9Pu2e&2C4e55r(~lK8GI%jKd(5!*ZULhuM2?xoY_6x?M?VTC1A7NHmDGNxKBf**1D7n^&-?x50u8hWev1NN_)&DAE*;5K#b9{XvVl^A1MoNZqgis+~<kf28bo2kVaYBIeB^H0h{KS2QT|j`yMR<-1a}#!Ft7gfA21+HyiK@a3Lwb**XHpUuy1LbbovR^mw_WXA@><klw_{MR!eKg=x)H8fC;gs6m_h0`;^z%PKjkHCH#$u>^R(1d|8<&iR;F+MnCTR6yvw}23dVPj-MDeEACB1$BH*|`Ql35f@_cPZ|FRc(8IJV1fgD>vtN6M2h8*n#3KT8)hPAbg9puph-_nPdS8w4R_aw%$=WMZgeRjaNv}xViLnB|y%BYFsweP0MuR0Gf^Q&XnT!h0|A!4^9ZyGv5s$FBq*>(`n2HZW^Gs^eW7y{g6~HnEns#yGk{b1TK=E!M0|8tlgmlbNvD`zh%c1JX&R#mo>Cw076{j-*e2YSM*l&9)u4iB0WSC#_bMFE4?EX<v1ubf)G_BV(`3Z+0co(RD`+^y&+7>wOmQuRI&G#5~}zQ*93x<8~68}DV54#8KkOF*e-iCKZ%1VgAD!Wnt`s85Vg3wEyA8B9n6-dljyI8Rn^w+T*lbs!NXqR5T$@q!95FVYEYx+G?b^tdk2g-nvE}G?2{vn#hiO*Y)_0B!ke|wyc1T*Qg(?;`8Qc^l9$8R79d0dEgNYQrA0C*3qbl?#Mm56@P4jtCvhvr^t-4*dl~tdqM9%_VEzwgozO!c<u8~ozeUiRQOqS<Da&?LUF^AYpa<y(31q!D!rh^pB*!X}DzDrg2lc`xtluZINQZySSJ2??c8aUQyg8sl*)e}DSki7<OkGaiK9T{b&96lZXt4%;Ocn-`rHQd?tlsjmaS3v)u{ME7Fp!1e!=x_zJl>T%p!u}n@P3v(0LKIag1)Ya?FRb>Q=P-NAQV=d0Y@V$dYv7TSAdonAb<!OFaE4@Hj5-b#GMIhx6nRAydO13jFq(?boddss)`y?&=wzhXKpCS?6z17Ck<BvS=5O15nH}7`mCrSvxUhB)|a}dF48_!NsL-9$BPrS7=H&rN@KZ?Ls9Cq*{|{kiN;{C%zl9yHsr1}MyrEzj9w1xg0@TMMNoqm<7W^b0~K3YbxZi0$^Re!^omO-1BCEgic~jlzHIjSxVSdD<iabJ4@lF;A@(JlaqT0txaEv^+wsxu6<)?P@iN#~pkAnr^#oqF|HnW2pxcep31YxD&s5bxiEA=-iNG>}hBI-c?#%M1jQhorp7X4_@f5x#fgg*U1z2|SdjuWKsq&0#hTH~j?nqK_T(Xy%P(*`hTfsb0^1RP*b|ykD!6p)&$5=`1lBvX+u!ImsY_wYr9FEkw$#t|ADS@dG*uZ@(lxi|bDYL%;6CR4r1ExvDDQYCQMu`!oN4h?@92E#{e>iO!Eodc}Y8Wju0;fw-!30aaRlT>Lw~1-bkVfOsf3DxBOu>tM=`_e#TjWhz5aUT2HIr5$`Wl3Y!B#Ss#V5d9SYl#@Cdw5ej8BC+V6Uyoc2UZoFxH8ciG#T5NU=q%?1G?i4o28-mx98bSSK+(2WruB_Gb({pPB^SlN}n(Y6-eUww1#%oT9$~mUK2ldcB_gIwyCyM|6<c>?Pw2Yfd(KN_Cy$C4HFL${_8T`~A77hrIF%QQ-A`f;(n!0%*bssj&6-w#E~)skfMP8Le<g3_<7;9U7=D75<5{dr7W8(Hz*qXR<{UcNSS^V%0wV41#Z45fl5u#vg}vxV)7;BvuH@8zbe=D4J1Cz-!eoRq^t=dbS2YTZ0vD=O|U>E2aAOWIw+^oAz1tl}RZNxU9bJ55P}Lap^i)2nu375vbQI-|fWVtSe!=8k5p4ErIjgat;#NWLE<pO_h)oIjh59tp_uP9$WzgA32ECk+qpO1D*u|&5d+`$aczCRZtGhlPSL~8SM(p(#y}-w<(MXQegiLTU}&w@k+%S4Wfaiqd%(%(5Z4@)`J-i<~BX*c@h&42?#_PrLvEWKSM*_$bLS5*cbTDhzI1w#xwk6!&s%A<bjinjK~B)IeKY|3YIDwI{8Q!jvjYd^MPVebqyEg)`spM@S^%^3x4icNRG!?E_d9L04Ao!XM3eY37O&)>cMakyA#)EL~Fv!Mq|aEa}^KK#1784MF~nt-u{=3ye$_|<wNZsrm7n*w1>b^QM*=_^%roV&u?JLHJBvp#Y*aiTuFTD%B8`lAOWOJjVQ^T;fX;VwY%gL-ac^8yNhOhd;Y`~z$?&AcEW-sxLB<R27a5wX5}vdMZA|9d4Sx{YtvTyoonx?N!U9i*fa(F?^PduLF|z($p?||$fhWs0x00uLSADG=NB}*;88pUkF0Jyps1RhuhD_D%-c5N9W__&&VfJ*5oHrcrd!z_o9WDj^VOc|13Owmo>)5>i9pAaUs{y~;k7to0C!T2TCsW}fPdurZw0|0CVWiH4}va6FBF6~X6jHbOi{1AG%PaG5w5-Q>;iB&Dg%MDiq1cbV*@A>p2(;iHk~?iIx4=PR49eSu!)Yy+#z0wTg6CcEoo$TxBDW)EdG3|Oa;t=MfWlXo;Gcod^OSyTA*bn+AR?qFlsjt_N$Lx4p22Xz*eb#GG{sQE5AsM4t?HEibUf=uT5`p$#h(?F)L<>B!Pj}Yu+$9?FJ!O;li-AR(#Hk#n{(-MdG~Sd%uVa-YgHWo&~ptO&>~G=n-ji`Y6M#l`@97QYYwyw%uk@T#9zDYJ<3M_TxuMU^2X3CN=>khvCKRfPz~G4r{ZeAy&}pmOy5`$~PrAh4UM-%ED`apA9%7zun#NKRZjZH*TqoAz6{c$QwdU)MXH*c*QcaU90Q3G*Ac&3lOWM)C;C#o`Ym3uSaDPdZ)5m*u%T>m_;$tTZB^}4Jz8g>7STtm0+rQh=Oe{_n(tZgE#{9w8ADtq<MMh&N`f+Jtr4WsCW<J4DJ--LkfI!oWa@52Is)R>d_Z>gJf3Kpn_3^W~w%Ob)%lxtG%_Cyg<(NU&xO);bjI22+^hI3Fs+EDrPL`q)@n;t07RP@0?iMPSD=cx6?<X+Ry@*f_tCPfuMFS60`CgI3|snzjX2nuy=bu=E1Cy6MqA`v)zl`y=KqbU{qw^Y6^rGqC9{o<>2|iA?`7`|0(^xX>+{tLPVVNMTa0%NW2qC0h!H9q5nOSElK7xCrBG9hhAzG-V-PuOW!Vy_3yM>p01~yM@{zljnmBIeSQ77_cgKk3H*=7l-W(mAO;r}eVnnOL>g%)@r?dc7OOonXl5*wHj0~-0BCeCAb_ho6gLI_7*bx>^X3qkFKidwKng~p-gqBLsRux;kdml>4Uwu8aA*0N5W&9*FLYIBtF@)ZdhxA5{Hb>coj2!6;N3}=k2NkUB#~~@R_^;@ZGcL8o)KUH_ZIY&xG3ir70WT~!F)94bSn8Idzv?@s@&U_ky6Z)M&WH*)V2}w4aVdQiR2&SDtV?j7E5)gba!nOB_updgr^A;z56P@hpyKq5|ejfxfEb3-bQn9AEB?ox=en(ZP1bHqtLALN<_%kBg{}6qz|J4q#2#_RL9AzRgllf0+U&+HwDPRR!_KmLYG1=U_%?*`upMQAA?1VOsPS~q|F=W%IG$8PY^!Z<=4G<RK89Oo&A;2)0w;nQqA|GmOn5BXcxzvxRag4iS?jCkihU$l{C9Pel6{@<w@JufedaNFi>H517H(f&J9zhV<2!*7FFV}A$DhBJfL?n&pZdWx3{T$>|KWo<Dzncsn<%9!o^nadk?knW9H)h)?!~DKt2rDR!u}Uh#;78X!lJQeIYZ{>P6N!x(vEsxX)yV!_r==ONtEBuLX(0HNK^52*QNTZsgxz{zBA1J3oC|;16EE{F;7mLdblx+pxtiqd>Hog0IJJd>=}KbC^)hK^!aN4<Aj3lt5;pv@L=8cax3Q3(t2@DN*)|DIq8g4e;pv$?~thuVq+45i#dWoeh~-UJe1!i$<1JjV%GyC@^Thx%c3%2eZaXqg_V|cz?l{s4%njUl{9N=V1nLbTW%m8<za~RE^Q|@sIh&VGAh!&)r82v{E=+6cZo1fv8oby$vB+<;eNNyVobIxG#FOlO{TDE7Jx*umlC8T?Wj`FJu!_Cle?c;X7QcV!DL-KQGM<D`X-rHUImbe<*>rrsM`PK#NACx{oBL0f2%}DA5*Sim=KwamyAoKpcP(*!h4ygvlRRai_WLjGc9bLe)UYh70Kr0Z`FVcsDW^Dq-=VQlBUThy(+<p<^SbdlGK<%n=i$3agCkSz-cdhg+zQ10-P7Er*Gf!lmyM=-uPLP0Kos{4<8!`SK@+b#PAg){b}Vut3g4ZY@cuB*1is?X49fsCM|l{XgF(xFG!87h%}T2|l5rV=JH`3mj4_0>dpRyHHvah15_R&g~XaL&SUdiZ{4>GeZ-NU~(KE%+HBfu=cT(ycc)X1;W3O?(v+gK!QnRHqhm)PL3(#n-Np!D7sD)Gnl3R`o~HMgAlNQ(gTjLuqH)VMNCzo=%%{2U*Qn>^X|L<6?vWR5C9~%)+JN^hooEQ`m{LZ=Qtf3ftxZ05{Yby<3Fu>se#BAGp&koYfK(>OnbIal7;CsEr>wiM({)UWkQSRhWJ+4Kt`Xyo(1=V%SM_6-@eQVuG=TtrQ7KD=-osW0s(yYxZ}`@gBg^twjhG~`40{1yDV%i77&FKc6@;UKN#JdjZ1SLZQ~!B4xM@qav^KZ>>1RGc)bm*0Ifqj#!X5Op+Ju<mTQ8QFlCMg0($aQ-w}QulV7NU*e~L-Id-0;@*sLPRYf&BZ}UvR?~S-bL_7u2@}s)^E?W5)6M8=nsT!<tHXnfyk<^Huo(Kx_hu^k@1`h{l<g^v(a(*erzm$W(^z=@Bh|b+sZSbQY`LEs9xj_GY6!%v<ZC|c&delDlkE>RF*IJb7lNoh-=_lK*fQ)Aoe^fWg?v@r~HBh@Sw%d7f***LZq(zj}6s#0n?_7X+gfj)%DUWN5c1XimotQp0RZwk;PBD!(ThX9smU*z9flY+N1WYoCB~MwVfOomGdWUL}as4Foo$HcP*<PqJqL24gw`WcuA-5fvco^4OVfv!%?n>LXrBeP8a6>+ywp8G6p6ucSBq&)0$ny64O$&JBcJa&Nn3;6HjzQJzmqC`G0027*cX%K$`OCSh=$xnsHberTTlaFW^<OTDN`%)I&E|#t!Z8Hkukz17!HYlA*Th1OQ0~7eXL#|@|5Kf0L(WosUav&)81A87=XRW0E3=wXIIyIsB9$wmI$(-+2JfW&dg;oSCnQ6|zET>Wndke<*v_o|xsm}w`Qx?2urpH{R73Uw8NLjl<JrPwE~$g}$qVd?{^`3R#RGvl`g)nG;vM+LR&bBy5(3Muu*W8H*fZPe=GqpBNsH5MT-;y<i>2)Z&I79!<nw#CZR})wKw7rHGLBp8)nqI=Vqsp$SXZ=JD_d(iLMCw4nDaq)zWcon(J2N==(>MIz#Z)aSM*_%F4S0XjVd`tSKHVr!*EWQXUZ(4up0`E*=g~?94RZMoaj{~yLbxbgI9bU{R^)gP;MX?xn$Gpk4a+v0ZCfdc*mbnOB-^;zbL7k@meYi!_T6EbDW@hI49wX=O;5j=_N{iwU?iNcjJ4nldE~;YDhey5Jnhc=(maOMBo0=asAa-Nd_kJYym~_>bA5TxtVvDgf{Nr(a#hRn3$VsGqi{^V}W1yWGu-NI6_8F1{ZxyV0az?Zhivwd|LzvOT1%Omd-Fu&AU|BClICXyIV!)px2Zsfp)RFt8xzeVi*gi|0LB_O-(J2!t_AyprMTk!&Pfiixq9^-0C<n$=IV^QSk2}aYLb)sGZT7zbsFvaSa~B%@$OJgIN;BQhT7PTCc)P6(dHoiELoZ<7BZBYvd><^?}9Dc}SM(hedbv%<SOGS;MEo?1=PLj-t@Cbqd@jMo4k3;g7<i4Yv>7FOMIgy!Qs)r8{($pE&LO9VmXu1W-?!#X@?azyMa(UmH;UP<AKj{tWD_i4c40!To2Xzd5&zVxsxaP!ql=oLHK{tHRg6+G7k+Uvya^6WVt9pYTCk!&anT0U<h?#t~?L+Z*l#`!L7+fT0}R+71p3UB?K^eLzANft&;|_&|@Qm9Sg#Y>-+fKcShe_5Tz;{?h(_e7z_$0`PnAuEwcV1aFAWTZRP$1B01U>on<=?UV4qG@2S0a9qPo-}n$<msklfk+Wf{WNaIBOSNK?jf56Di@2P6^q;idQ+K>imk0;<@u1Np9h4TL1DftjbF%;9SN`u)W>~``c-kvq?~<s;ps-iML%rNVF->m$Lk(QL$byC=I%$9VM`CnW?00&XoBzZX7s@yQ=x+N?%H^io5pP(qIRSKCV6*Q5k_4@aqUyWBT;eIoJM3Gi8oXkcQq=jz!~n4@rKU?=1{9l7A>_KF?zNw)KbpXd*`9Faa?3At6soOcL7(*kx<8o!(%J5_O#Dw~U@;rKz|Os}LUHN`r=famdsxKbvjvWkZtgFLe*KtJvqZAwvb}0k;&)RSTUad8v|1>s1tqz7*dj;h2PE0ptFCDw2{F4h-tWyu17=Oa{qh7rub)(^kVus|N(69^*h^AmZ$=if4Yk|F{|t@c+^j81h&Am6v4-fs3xAw?ozAj0Pt9x<i9gDU=drCcLvFc#E!~_y@a{y^0JvIy$v$}mrbD7e(QF#s_D&q09?+3KMN}+vE%%SgKyM|S^j|hB^i(?GRE?NF3uFRAglj1cToNT<=oDIb94B1}^2f<QWcmAJPQvESGI{2!EfRhy#di*yBN2!vDZZk=%pi=-?C-^J!_7+fNlClePov-Z%6+FbR}L{?a=>UV)*;ZGZ5Kb*;ZOgVboR~>5WUh0V5ka<Sol!d>i8h0TzV=QT;Wp(&5$UzG(54&W`DA<>Jw#6MewqYtZ%hY=WQDUU7dugnjI(D#09q4#C?N?OYzyVd-y@*YMfTbg7X+aW{b`aK%?X;(#iiYjG{U3JCH#gP<_u@63dE>v-l85sqViP%^hCtj|&?!V+h8l8X*uAT@3N}b8y|n99hjp1#gH)h?ZOy`hbfz0zjS^Jtb>gPf5TJ+mP`lv!mA(nRsuIQ9Pw&u9zZK^%+3&Ari}GHW1<uPR8@r;8#anouYynz0C;Y*AzB@Pwg98wJ)yB-Y!M>Z7rLjm>f~1i^(7I7yX#dKPl8k4RNB1Zj~s<Z#tD$UF?}luT+%Jy9aYCI@gt_ltm<1K>%39cYkP)q-t^7tn?m$>rNp-<OMhgvH_U)r)Zh5O8$}XUn!8Mr^Gz8l4z<=HU|djQ|26qrTJN_ZI=3KXD~~|j)aZdu&5K|@pj#+e!jqMw(l``V1xjX!O_QPC|ny&v*$>tG%%WhAvM7(6o*Qhaj)7|@NC(Iw*M<Y88x2l$&&>92fc>+f^oEfwVh^m;}^VZrjdPX9By!7Og{v0ue%;_2bu?naz2K{zHv|n82Ba`eo@z~^n1OO0%ffFX`SH#%BU!Y(HBkVWN{%L+!aeqMBSiN3u;Ah^>c?P67|m=l4c}N6{*IK(d3VuQ*?GNXjoeWHq{&td`VP)YG#hM&N2bqDjb<6`AvLdC`{z0FUvK(E|D5!5r-|-*b&)UpzA(Nv<smIz=>Ujoa1vgQT70fa`0dII10t|Z2CZ3cory?_BkyxBQfl2=s)<U&#LA*O->J_4Ttjj@q_*RNlnK_2A0|UI1c1Q>-I6T)mi_Qe&-XW!8pZ4_?x6tL=mLI>E*+pTsMwMmu{EMg8tB<Um`mr7N^XTw5qzp*t*bCSAC=f;lS;>#PoeJkGi@+*7I2mfO;|CH3I+o#<I{-K?_QO5GQ?K*1Wbk`l0!>I&7?_uU|71M*o#U!E9xIq_&VeAQZBDz$^@gR(4EX)+f-UfD#D?@d+o?MU-m%I|OL((;z&XW?Tv$8xaelg8#wJ``{GwRd29#4%vANoKQqKKj{kiaFMHm1(z55FA**z&#7I;s|U)SS=)?*B7V<I6=5sbiEq_%tLaS|pUU{rVbtkzM=FrSbf){zn)5t%NX5i*${zp`9cz-I%kKD;eFzWJ3Ci@@OVm`9omx1i`u8t}+uhU&Dp6GF+1+^wD9Y{m63^d8bL`-yGPU$caX0zo9%$RIJ$D^DLEdNy3(unJ<f3q%5?v`pUHaM9`uu8cTtb;i@L?BUf`Rb<HuTk;HehF>M=d4_;zkeVgtaYMS0biBiKQLyLy=V^HE8sV;gF*&5NH?o4d8LIGJ;vb<Ozz5*QkI})PX!afCT8fWy}|7QC+JY20<%VajlJC{L`TnRmh3<319Qay7)lRLwF_`8zl#x&(3q**k=R*kMDOSY#2!7MQ&dupawEtPykZD7gm{NTDwRkKo!j<*1b01U&4exsa}n_B^qDQDC|PUy)iT3>x*hvKI!1k;hM#BKY43z$K+r6*Yazx#NaHcRZ+z#rteNH{;$)+R3j`h+i03lA4|&4-}1&wpWgz^vNu%WGmujSbd($Ze6CSv0|jdTvdVIHh@`&x;S0>5BENRn6bFv+_)M0x-U4JVL9-=?naPmg<pX#q{#Yv1Z^YQOngZY8#pl?Jk+Sg(>VL$O&)T%HFN#PYVpPX%da(gQ+0t=d1Re5|LwSka4|+w*52_;=%8pY29i$H7(@DB$evXow8?A%%v5Jp;0g-r_1WyR`uosPd<ILvLtun?>!92&?9DZ^F@MCf-zB7arS&O=!MpW}lK1YFYLBAFiJ^J)M4W{}(0i=V+&(Q2228o;6KDub>e3TzuR*$vHAMd9+!RDT&&{IHjbjcOM`V;Yq08OtOnS9JAl?JPncoO$0rgCJc@I#_teSQAFeZw_8X6>76RgR;$Rf@dC@O1-#mvad>%G4FoaR^&q1eiXcn1fX6OUzL}^G%}S)$Ern2bA*%yRvj1oO46>C-Oh@y!m2*4tn#=NdgOYo!;Tx{Zf(itCHAmHG$svDkWRv);aA?gB22`D;ohdK@T*(Rsb|yBcVkhvG2*mS~!AMk!zh70_ci^x=3qNlPsy@JWL6Ur1~OQCFTbFuxoipW^{UxaueiK#IIvYX<_NzN2JlB2McaI1DDnp7PmAiplvaQmO&J0Pt;WH94k(Z#J~UzVJS%xf0GU(c_e3H2v)eS^%p3IypSZ=xNf<R^Hes{KoU&mxO>i^1aWL>!5kb{GRySO!q@cLK(ZT{x$A67?_qIC@w5}_K@Y0rC8}VZjJ+ee&4U1eDbiMRvZ{6yo}AqJ?_<MJK6iG@pT5!AjYnXCL-B6<(=TJ(pQNkrlsJxbBxbq(WH6qIIZ9Qv*rpozk|;wyzz!}6NS7|ty5Rzn&U~G&KaB$aM2@W&&D{`lKF@In189$5&TrjzeWpW<j*!fuVVM!h0KjVTJd*N`cm;P09OO(I7t5dpjo$*=MnRnjALYg!uEen3=TT<&sZk7DPb;A>MJf8QYLZsNE*pS0HKXYB7uO=jj9aK2dbpl*xAboy1H0U?Qm1k{Rq!#l<3r<6F~BnVmVWUUz&fqmuFGmnTrW&Lc8e{)tSxuOCa0(1P9S^61)@3A`%J%+JuF!Y;f;o;R1(TdCGZ}M8sq?o<lNeiPhcRvi6x<fU^#x(`ZOl^-~SB8)&B(X3`eL%T29yGOkteNJb3~jeYW&@7dd2yafJxBjIRYO_Nj@1(o`t1+AB8ew8HITJ?dUn&8IUa*<lL|Abxh+dID~j_oT1Glm_|hkQjY&n1v3YETEt{L~+0{*L1qe@-2x6fEi*5y;k&6YSUL0V%(n=kOXg|@&y^+q#D(bLq#tGE>Qu<K`g&HaO-G};7YcZN7^KvZjU}1r!xAj0Rd4$gcC_ZxTlJ_JRy>ZUD^#OqHPWl1YRV`N`aS#!#TCir7M;svl2`LASG>8X<av#z@YF*m%oG?p7NY#(ufIyVq%-5(c0`Co%H0GNLM8MXdNFClse_>fZ93E{?#&H31L98HhvoEBP<q^2&Ni05+n;qCfDsQhY`1$9Kjl#VsbU2S)R6D;0lp#!^<mVL(J8&Ipm)ur_fL(NDWCIYM_^j$IIrxVRk7cYc>(z0%h(S1d>@1enVUrwbOo*MCc_qK9P4&NWwWjmVlK`Y>@Nr!IHQoqO>Ns$<fZZ_*?2((?lqp^Dkc!Twa*$Tcqe&9zcHdajGG8Di2WFl447+O@wyJG+LykeDb@Of+FL3fx>+Ph9$1F1}x($e0-+|SA^*_ww}c3t7S>&5aBG<H@w{A#Cp2^63j9|_*i)oRplaI#B5gam;~CndK`o+5V5U|KJ}&wfXYcG!N4Nn=u`qiw}|ABr|3f;4MSk)>LBl#UU>ryng)iFcLtZMxKyf=!eeZ{5)g(1UQ-D%Zz94bZ5Ex+;RDNL)DZHMcTs|lKI0uP1hEz({0X&y=vp*{UC`ezedR`7y3f$h!iSBLj}|z)F&+zo3>ptTEWVH@^bJe<DwUK5lPYqzQq$kkS}**XEW8AanRiA8I8+e)PM`~E76MLlBLz^(Htv(9A=yUKe#Y>-33XPa;ZL{Unt~K2J(TGSC<Di{(gWzpC!gi?Q-F)s9p5X8xe^drMA6fbpVNa^U)sm>$lI2dA;4%6f>rP)K1d0x_D@Oud57zoMwpVGt=qKoRqXUX!(}BIXP%Av9HF+k=-bSpqWdwg3IEForE(QT*)UO;9Dd;j-&H`L>`{r$ej-d0Dwc~jW~#z=S#D>M4)iji76RoM;)+tDu}0PxGn~!z69S+a(-{*6bP_GKt-6uK5;JLv`LJH!+uCjrUoHfR;TepzSZmccGJ!rvcvFz2m1DzC8TM~!y@5iq^H$9ttFIcQs{#kfL<}v_d03*-pD6W?M-?gnju7mEDv8fHM;=J1d?6sz`L2`49_2=r^f|U_;6q|;urPy2=q}n~KE*mG>@bg|$M$0HXbs8Zhfz{CPG!sl8x&|W%So83o}LDtsgnL#4>Sm<(JIStR~w_9ije~E?z_B2ZCNI|U2!*N2$x@?!ZO{ncf6w-la;C5^1PIbG+v28m!I#wLsze+L|YYUtEvL`(J>Qn!Xe8JTTSH>Nd2ulH;BEDW>m)hxK=B<a{LvZQyRe&$}N(_ZF4|O@(7Lq*$w%CMT^m<4d3d$PSrbc87C(v5l43-1K@uk%3RWfbyi(fnk{CX&ourZhKMG&J0)6U4gvMDaev3W%}7*7&n;6J1;w2S7%u}^NH$9v1RX)lPyyM=n4(qGH!8Y@DP3r_K0Ik`8Cf}!1;naGYJ5#b0fGx;vLEFDPp1+8umrg^3C=aw=ww{xnwPS8^We|%C~C+v1PU>Mkd{cZG`d4H#<Go*#|FOh%>s+{nPq8+_s@e((KgizuuT%0Ca?Du3SWYkPtc%CrGi5_Kd>n(r(~J&nB>{<XwU^1@=rFBW?!}2u0KKbz3?<MtpcqVsA@psH8R%q^ug9O-mE0dvz!!VP6Z4|$K1_e-=TkZ%g{Bd<B5jJ3sFbg>J7RTD}%|hUi)D+9yNZdoWW1TDF5%XVOP^-K|VEoMsid&@aS_N)-V?bHwfsad-xyRU~HsF#TmLle?^G81@41Lo|nS$TNP^dV<x(yEh!I>dq)sEzcxl|)`H<$LD>oi2yY}aT+%wzE%C_5Ec^%cIz`=}*8C#6QNN~o`{hq<Dy*nfMC36w8M-QgFBfz#2=xSND3nwePcI?n0UQbUdvrMkDqR7?BtsDFfd5W`_d_lP%7qhB9GXFc_RHM)AKe|^tm&)bN>EAFX+3Jv^@%fR;a7n{mykNa>)|*`r_5E$ETiw^5i1;X7X)J%qZ(8@*v*or{(eOb2j;dDaF{RQ3~`J$1xOzrf|PQeb#SOf@tqT1gu<ZbYvgqhR?x74@LU;@=vh0}$qo6$M!`z2Jwn!x>(g;knHEdVLr(mVKsznqX?ahYX0!t*G;0;d$m>>)jkUf42xY(se=Ihc`PHtZk>*$McFfX~H8Z-C^E~X;rL<B9Yw?CU(gI)b#@K8njjUmZ$=b8AhMTNT9r(H-g+m=w$8an!xhnuUgVbJB0-9N;fSGYmkf0d(adBVvli~1qn_b0;72wTMuRAV6PJ-O7i+8bau>MHu^%dE4J$c3zVADVi^YzOyVevec?Q)d|82!^dV-v8Rd7C}K61Z@?S-lu1;(m8&)>r1hN`?N+Iy8&INPzsez@bOa$;TON6^w(o&8V+>1q?UgHg2G~+vvUAgI`53w4jeZhVJ)xl-2EE8VbvMlybH(z%ph9$Q1`n*macCID$U0uS1^mKS8k(7w(Oco)uNUDI@7~6Tskh90SI6KH;{y{|~=l5Lm>xkvy3+k#xX-pNM=ojZXLmicZ_c|J7`aJoOx~hvjM)0vV7gix&GD;~qzeVd=oco7^f;LyB9<FyweV5MrP@w1t(z5%?}=wT~6|GDv)P%1ZP{YSLpq4T+ii{vs&&hsC7>p9a*M%jZp?Ujzh6JP(~pUtv^63@>CS_*=(gk>XUdmSYSWzXV0W_w!g{kRBX6r$pScj}$x)5sG6OJQE*dzk(oQ`z#kb2uriY{9+7iL)Y=ia4{D53H6S7`yJ}gIR5++Jrp&^;%Tci`?;i{a>-%=RDr<|#ioe8TD-jL`6#d=p@djj>q}eSei!R@zuF}iU?P2yazyscmv{bmUN0Hm`U>j+tWHc|R5wDVY?oX>-;x2J?LakcW8!DP&Ho+caQH=~M_>Y0sd3?p3|2u^g|{p_sRkv9v+K;MKI5XA&>i5GG7&>35#^VUzQ6}}ROR9>-v3a)3ah73Rv&g(lBSH<=7@e+53tXH)oB)UCHR_4nq1Q^BS&kXA@yJMWn0?=FG9Fdt*3;$PSj_7NvQf3Em?o8A>L+}N;l*d!H2^cQw>Hm!sxN9#zhbvxJZL9US&sm6coJc<^YRv{Y$m&-2kUGmj?~39Koaho)62Ah-}^(GEei`sA6<QwJ-^4t@Uy5s_Z)@xqLQ@5NBdx<|u5(QO;gjD`&w;-=9aSRN;k%L1pzcr%CEGrxAj);>%hcdZO3OhE}r#-^Si12y<qHOY$2_T#|iJtOqYK467wb#)xunI`#z5Pm=g%YG|jmm^gu`j2wmkYq@6^6GUFzh}*PQGSWBM-0I@%CED6c_WOMs%)!{R?l>gzWtmC}hU*F_(FBX?tQ8+MbKJ6Q7Wt>zQKy~-8(3q9jpNnp4-&g(08A?YFg}>pcr`D+gto?w&MBr{zG^yHOnA(IA}b1(H%qx;(n!2wP~NNXt02_Jv`I3gLv;>OLU2balZi4|4`UnB4>|wA7b$R^few9A@(fh6K#IRd<gQR(10-QJ8I;uBfF~i!nfH~{0pq}}kkULQgF5aUHb^Cq*ys2+=aVA=gLQ3;XnN<6=Zs$@DMyW(W}kP4@DrWhLLcOLzSE|joy-UTvfKYR0KGj;DA19`sWcwZBE>>QF?2s_X!G3iBM_C00_9cr?Q;nN0E%46cnecGL8J2x5YXAIVULN;w$VJpDx#+hTWiJaun`v`cY835Xd4Fh4A6BDy@NT&AK~E@1d!R4qgYfb4*-`^luc*8oXrI{BT*Q}+c$ESAgJIDw4ol)F2+Ec1+#;2Y1_{;TF$3s<HL9mY(LFcK)&a&AmI>nQ6{8fG1-}X^8qU0^bBUeu-_xZdPRJ23(;onW`S#u3rZ4siKjlElj0_moM^xl2OGX8q+|UB*WiQ@^{gloMn{3mn%Wt+?}igcz+LX>O6KRn_^fDq5**G%AF%>33RwI=SjxrW3%C+I!R;tTdIEGN0s#>2+5hlyXEql_1e$Jsy0sTc_C4L7VIpv4cXK$`V#GR3hH<90i;|@WlS`6qPU<)2Xta@YoozOT^Fd~FXF7a!SA&HtoTZr;_oN1Mk=O?tghZ%_f-{V>o)wqNVE=sftN|KgJt7A_=7c2LFk=(et;Y856hJo}l|BghPAuWz%CIk{%_9ZAvdROj0R}kq8QWB&d>kN^dt}E;`B$EGQ&S;kIYNv>J)Z6Y0u_QTmAn(y79?GsI-Z$uq3YkZ0S1)v@}lf<rkWs0pP7~XfX+pD2~*~kz=quddlti8uL$B$;0vT+xzHsjMWjSNy^W}KonQQW!C?SRZj?3<{HLV=mQS?6MlNm#ERXnG5Q`<1`o3~yi5`I%QB8@I+XI(O3lEay!dG@Utk>lC_FQlBfydPEcD*7S^83<(a`jmmrXdea-gtzeJ_dZh{u02kxN*WU)TbOQYmdcJH?*c+gyIOF7o5?+x+2`^A~5oljk_ew{eew%c>*HJVk}P+|5moIIx^*Hyog_8-IURfyW@0j87mr60-azL)Vq&mG(!aw_+7LN^~VV@?7-PJL^Z&CFkXpUGy^;M<W8{&mDJ@M^cuSB%$Q3)4jw37YL$)rAu-ph>jnkkaC}0D?zaa9AvKDCo8ax^nH}*3h)yRdTas?ml7Tsw_i<lM6jk;{lkGPK{iF9y%*gJtMV$JEEd~s~?7oYUm<e=cOc?i~QYe%#Q-p(=_8RBzk%lpHKnDH=eWl<eIZz;SMqrK{%VF51frW2>br3)z_rQHw?5aw4q&nBS!HzODvuEUWfN}@YWOvj?JAtUjqg5NG`6srA4g4pzmLuj=DF-6Ore?&Q+QU>MhHygpXliaK{c$LImVn0QRGd5PvK(q{(4kg!53kGJmrHc?@1&(&)`B^z1|a;dZR7Ss$%;(e-w-9nq9-1EP1p!HBHB&HR+3bG^vhwrzL@IB$N*Qd*?oY3B?>`Vi(EEj1iOu)29^}@*@2>GZ=+S90Mkm+#5^>CEiX+$Gk0%XA5oY}*up+7N%b<Fqs#mk5>`Cg5i!qC&EzDy8xJ=8s;1E#=jm2ReAXG*c~b46H~h442k(}lyzFIxhf-Tnmi4s5PFRkz-E;={O=BWI48&;QG}{hXVsz(E<dqwoAt$YbTsi}O;$yXfIO26G@=D`)4@Sg(Arrq1bNLZ5(Z(IUEc~!sZCEWraXYWDFq10a7-l8xL?Bn1!A;>raR66(Z4tyNTDxK-v64ob*pUiyBG9i$@WGfroVEAsqPX)sLIQ)6&;4Q_ghtvi#+6hHikMabbnb?sQBmry*=Sb)2>pb^xEVc)cFR*i@Y-z&UIwF$t%Pl;JDKg82I#gLB!3KgY0722b`EH%2f-kqHJjlkAYrE59HJ4+M`p+~2vM##EAWSCDg)Jgc$Zlz-yBZaV`DiM<g-Ck(6~iId#)>YTvMI)Jptv`9S$RGudz{`vmFWLd!wdFl;?KD*sv{=c>)EL$FVE4Hs{0%9f~R$S@rtRrp1QCKn}L8VmNJxUN|rC;U(wK2;g!xY50(C!Hi7;+}FTQ*8U&D+!+$+<Lw2^E$WV>`~Xldpa62;>;NYC=Up}%3{$SkZ0eXxz1w34d2P^GbsaX>z5v>&23DvkX+PSC(M~M=Lftvop3i#A*;5PFGZ4;G7lvAqe2EQkWd)BT8&=|}PXH0chD{86R9Iv%9OKi=vEN5Jzh!E_*U(yy_OKW?;kuDJG^;%k@di@Fx+KTof1KR#d@VN%5+Q2Zpv$0UWh+ZR=wS*#%;`h8H*(|~8`(U5Y666{;QCm)an<l`+{$7@pX2NP^y`JbpTf&uAV0_0otD2A4e$1#-C?$--4uD24Jd7Gk-vfa$jhtZg!`=J3hFGVCT#Le+2ZXEc>UnHKYJPoi+&L30!_0ra3uxK48FZ=$4WA>BsvikzRUxE_ccIWuzN>e9EbHGP3{KK&DwfcWa1&94`bhbgYTfCTZJ=E_3<7?;{So4*0L}rdeSgPJVRlacEZX;Q|r(uJ%CH8!=@~x_k{!{nuiW<yZrc|+JSY$QP;&$V0Ij1PG%Td3T*~#=S>geB0f3{Vt?-aS~?=>xEHEXcAxO9XQW8w+G_;Yx}EpTv8cmJVn+#ey`8UY4{0{v)!aZDQaZK(jH^`fy9Dx%axp1lu6^@cYkh-%YttdS<UL)~8WU=f4NMJ4z9y^o9)All|5xh*PgTR<A)--G0IK*huqH`tvU!gL1Vcd~=qZPtdwI_^Z97JO_h8{`t|9^U%r7G9WAQs9HDt%*E4294@`BpJ1eBxUoj`tn1sz|8z*+p7K)dA_hZ8CHYC!jgyG;*XcYC^@gg8h%-*6$ddAQJDd>rN_c_>*5I+v^%G*b$KQx5xvSrBC{MF+B=K?ATVG3$2l5D&^UMW(T&2c*WlOGxJFg6?z-pSn$l4qjC-+y+@PmL=okCQ(mS{S#MIzGPW)c~dDJyy#ZHB(=yGDgX>)0?E5`V#~ihxPz|6A|*Ac=S-B@DuhKttD0aTg}DTfy`P-U?8%*z$Cg?MUlc+>1mgV&KW-ii3Rex6n<H8AkpRM~sPCJvD;OU17rJ5SLg+|*lC&p=#?(Wv<uxaoTW}5tEoUmOn~g)FTWs)^>`U@Hhj?#rIMwi;5G7(bWUJyWiuBlnF+ZEY7NlluQi~V?e=A4ZC=P(JAYqHkVTW8=b2igp^v$n6!uQ+~2;4P{yzfXyr2bcjJ3wqrrF3Q0#$P+OLr0yhA^go~$6>CUaHwk278ybJnbyY{M$`$&8e;+^@NHAV<9MXkM`5VWTB5KwN3$Hi11O5wujoXH$zT)ffJH~82T<xmQ0VllV$iBwEaMV8;D|xA6}!8Hj8hSl?2c!+Z&)eU@mm%WNF~_`tZ8<O+L%#)!w*jb&kyV>*`;?K!Zf)Q*e!@F|Ch{r1(TU4ITeUi$L+Bk^eJDSad;GxHi$PSv(TqWYzLod&5bro7QfkV88(@Xq0XC=Am&?J4&GWe)l@ATO2wDkFOCZ+ZCboI00EuEgv~<$RBv&=HstO=VFI)h^$!n(>&TotIK@kfHRzUOhYqw>D7UO#U^YyvgcJ>I9FaEaz$B)t@hoM|c<x;J<>ZRxP}GZby?8S^{RFaeK@?F|$MhP~8eKhn1Hhh6w`u;wd`F0K#AsH)gW|QESId>L<pGd*a-CIg#LK{vBd%C1&fkkmQ9=?}Oxkiax<G$ze^XGzjyW2vWIYKK)N!N@f+8o-{K5B<3PN_CVc=;$CCA?CF1=Rl{NEPv90)Kcr$}nFJHVh=iEVO0NiX~r2vyRRwW8k$Yxh-k@TUw#Ql^^UC_{c7(JPb?y7mHZ%E&W<95aPyVzfxhe=da66BtMEv*mIp0Uj%hK{4(j&_6Nt=xK1SP)@z@s9B*Rmo5F(`RRbI&$?!~xnh3_4wR^K?Z>+c2V51P!|5q^H;A~^Jqg_`mZ+7jiN6IMJ`0}ucuWTYH2C$WjDoADVowGYLq}Sb)cuZ%G<;+?l=^jRIl?l*QRilM96zXo6EDX+S7_38h}WAt0;5rIA*W~<*%zc+>e}ATu^RhwaVv$yNwpGVDJ0%EVX+&QshGy=ObIRhrhhFwZ=`9B-{&Bcs_zztKJ)^_s_|917X^nnh51GkQccIePTWP(p1ndhD?&n+QLfuxA4Ysrc&vue!puT&zY!oGTaf7DLZc-Ra5}v|oS)p5Hb4j#MzHEnm@hdlb!&7W<t$$$dD`WZVM6sRB)%^bChDF+)<rRpBMR>z%9NP!a2zZ6<rmlMscN!xuJ*uzlbQ&HziioV?!aW)AOg=#6kAu%7*(~|MCx?jF+n+6D)Z^ry<?yNgYx8Cpq;~Bk}dWf^p~eNr)$gP0LI0u^b7Up<}L`}dOZ})s(+cQ`6Q4yX16rL1>2g17VUYab8b5(eSmf<JDPv8rC_ARSWGH`RfZT-DvHqARDCmRgiJCMReanfc4x=g5del9QX~gPXvJ1Uug7sD@>BNU>L|5-KEtBffQzHHbTPa{c73gJjgR_!gf0xO{Iv^TV$M69{+<_L@L8WtQa~~!FwHE<A9wUODPS7*g6G0{kHVeqxLi_Rj^SRAApO&XXJULeNpoaLu<_9b_|sAviX8I0^i>*YVzZIutqWoiV|7xVqzek&6fSOQ>+6~L=e1Dz=3awM(57V_H#ey%ktZDitiXO@o;jr7RnJEQPJz<8#J}rqnOmXU>~7cb`#tg;mGnk<jD?$TSYx^u4Hw?D#E9;mt>tt8pdegWbnyZ6BaDg{Hh-QXp94IlykO#ZFbI0eBQXOergAkQXleB_nDDSc9bOf{R+!5T4KMxhCQ?UaR_0S7UTtr+#2e(CiLrPF3ba6vsHoCVN7_c05eK-mvMf}w>JfPk5XO|5#|U#_+`F3g>SsQP9h!m@2Nq`zSB_7K3lkK(ixGfQf#@lKq==OYBA)(3IqZn3U>qv9Uj9NiD4bQL@gs^8*8KVg&b6#ll_+(T?F+m+I(iD2r>k-7siPV}BOxy}XBrF&m|z$KF}(SVYUj*C)gCVR%()zdjcYn{!yTB|7;23q_MSpX+!WVo)+k_(7#BO#PN8XHmIS2A$*eT9#kfAW66lqR;thMyTFFHZczE{aj73UPYnfEK8k;$~j9(H<h|T2dyipfOgxpQ)Nw({7tj&^=k`nj&`OZ=w^+e;+I3gtyp`B(~y3potX0d}UERH?1KNiU!_M^!0^JmE7fKJ0~V@q*FwVk*W%kh&oTThw`YCsC|z^(hq6;q95qv!MlMFsm0Q;G>(0HG2^2M}wqaFS3d?5Ky5Q}7U+@I+2oR652P)XK)VsiacaVc1hK6nEiCyXVggvPkl^S_51>L-Ip{O|3>mUc2(s+6kjgWRX0nC=E?=wu^y78L)s2rCtZXiEx1Sa?fNr^zOxbwzm+T*OznaoJ?%hd7A`G+x0_qUFE!3Ge<Hex>my*h5R8xD5f!N{c>yUB)T=nzjGo`0jk1o%0|}Z&zng)L^NsG0cB`H9qBRmk;d?xlxmU*Me(GDU{7j%pVasOrIyMKKQf$z8J{#S|Eq?jW4?h;%4HeuwZns5)9cZ$2Nd!mk6NPo7s-7!Z$I(=$Eb9B+}B{^=)?3SD*F<=3r@VJntKtg4QLO$1yc<haZd!nFP8T%4|TisUr=P_^*D6=vn2z03Uat12xc{@RIbIX;>j*B>d$a8;;ZnO($tF@jP_+ziUXmhjsat?3z@+Bzmr>!o??|@2l8G~yO&h1G<d44kldbtH^mi+WDElaBb>!xYEvA+O!=eQ2i%cCHZS8R=69>(xwsM)V61&Rw~PTmG)^6Yj>6H)>{%16y@!fLoEOvh@?*8i95V!lR+(RJmq1-NUl{$NMUa;yE0^FX>)}-nN%SjlnHy465sVptmVQH6H_yjcqhvV2Jc3uM(JRXgmA{`s?z?S3d2cQbNfJ<&n9Tszdd=0AERbRlbNSJvg(%WXZ+A%Aq`-pQ=2D5|d>%+5?EA*2SM;Ap)PIZn<Pe9FS3!#7+g*D6UgWc|7g(i${UF9Sm1XrFOXZf5p#S=&XsVD+V-Gwi4%uK_i($sM_10=vD<JK^One#_q9z}#p{amte9rZ7&~*|kc(!JDZ^L1BXOb&$c2?z?;%%p^iHT!<JTHZ&`${uUc!H=InR@#Lw6PloQs6LOOc}eS`7$bs&7DS7*&nO2qcjs<PzLI%PK&*@e+-?Mbl=dXXFvK0bi)p@R~FMio5Rkkzy1?2`aEBPIi^(H;o(tY!+10BT{GbY6$;z*$t|!V8zPideCp#`Y$B!XJbCg#vI}W%W@;Eth#Zkzn;gXPuc}&qlr0dEYJ6@81rR)cmMh%^0oH|2`mh8OsyTqeSsZ`F--<q9JFNmU->&`-Ch)Y18WRip7!<~rO5^JUe+z3T*r#7F#Wx36pYyQzz_q}__?Z9@PA{$=q)s*C)lSNm5!~9u1o;uyW+ii?SQ3w=-1Ok?KT|BI<#WZFvVZ%rJAP7q_rfJu)6ant0Yd?*^_hjAbLHfun%6-4OR%3Nxl<+eROahZoxi)K@<Mr}&HXIU`S4J@SNPEFdQ$WiZT9uck?HMxt^J!!qZ_PdKSpXQ;ryx(QFdBT1RPT1%ud@R*cI*uyZz$y3tYgd?JK1@RSNpqCRF>f4O^69f=q~qGcmmA2E>2&Qr!5AXK9(Ct$~rC%^!PS6<1Y18^rc#MP;(FyT({-ozxXijem5d)kRi8^3dr1+dL}Z*LwJBR7WT44~)_r{msta%=B+Qe75qrdu#!!m3x#xrQ>_q%b?i^G-b@ya^KL0=isyKP>4_$Xn1ea!sTQHZm92$@RSwyk4+kG8JBz2LNh+eH%gCgjQ+S4R{rulFY(F;XDd5EM*XB&sk>T3)4!VyhYEeyQ|yFgUNioAx_@(<)MY&(8Yje=C<U$Moi7H6nAqJaKENEGK%v}=HyA-Qsu3&m+E6830ivF-a2$a5UXHzNlm~ot_M7?*?aW`KQvR-G<5KusOD=}BVyYDSZ0n62N0AKsH~I3PT2TQ6{E$WfKOnXilI61H7>D9Qm`c0(u1ey-qC47&KcAvYHFz98WPu&edk?s9ec35RprJMhoOq8U6ngXEQYG~VR$RZ5$X5Xe!1UKN)CdC8QM#Hzm*lH~?Q-Q0bgKeiZM%m+stDrUYpxr3mo@yBJh_m-lDC#FKgS5EdMONpzYO?6rk)1^<WSDQUzo4}#>r=OZOhAXPV36{vQo}rkl)81Q}tL-t;63j@ig!4k+oXXzVb{aPa_4u=;CVxw_K<ui2U>ds^<1%jT=gdm?CPe43;`=|I_JJ&win7jgUpzFVZMdwJ5Um(URd#WZ#LwX4Q9^B^nPZHK?bH%0eWCeSs^L;+)w)d{WE*iYJ_{KA%k1M%)ofRk4TTYyh3Z;JJBtRdy*cg0UyZbF~U#%;@-H!bLSjfl>-Q9>uEZC^~2u4XmHcTRHQ4X#}Qs*kGZ3WufS{O%o$(Qa~L^TT6+G3h+W8^0d^<o(+Ez-!v&5!eVM0>0UK~nJpKmHMEL`dyrxwp{;K{bakR485XA4L%RE!CLnz+3a*UVd%7EUYGl}^1^9DDN_gnpj=G5)csiTaPf=el^`aq{PH|-{M8BdMc-q&#u(UJArX+MYt-oRahEE@m?$Yt_eJJw=fFc^|U?*xIFQ%54=4$@IAcnUEOV6PmC4c}DIw3`z6dXPJr|`&4B?HL#8Tef$f^dRnWk@jBtU5KoN*htAyPbO7Lp{L0AIjbYw9ir0`FC~{ncBx$Cy#kbV;Ws;qGOb5lqsIQhNw)ITT=Pg>uvu}V9lRBhNsCkrF^Ae4Z^)u#m+GUjmgN)200(AURqF1mA^DuFC^GV76k$O+G#i6LYGOVWe~4&sL48}1s)w{hR$j5TG_=0Bvvubz=S%_<{~AH1mZQVt2Fd4rH}-+UsAtJTqFl?jLiQr0hF$>4{G{;bF!rON`aYn0>y;EtLIcBBIUtH%CTr;Q&SYmvm#Ly5iqaO0WP|0v)!sal(DokXck@iyIvm;41iQ;UCA|qpf=USKmLjJUwtO>=#TJ8BSQ!3^;Q<Lc;<M8mJxTF>-P!}g-tIEZQ3Y|P(6uBo{cq)8c2FS>CPjj`&z0YiP9Tu51;-rP7lAOu~|jTu3!bsHssy_YB>9k^gSb&E66HvTxKXZ^}qykK+YUzMhHtv%TX2_f?M^9N-m2K1Z`s1PkR(=0Pn#p4lW)lUz>>n>W^fHZe9aXL-*JNqh^)fN{`!4nbwv_eAYkf2XgV<C({ZVIICUr)avvh(9SvyYt!!VFx0olTeaMKS@X-VsTpE9^V%z8R6xpXEIAG|?>$C=<*mBaT!-6y-7?Z6X81SnjXA%^9JudLD@U1K1us>{AYMti6l%KR;}H|*j?28T!kAu}O1GqW(_|u`Q385|I+PzXs$UZ8aV9*on|rpo5F{CchM6vpL4xZ!Qj<ib1xkdsDV#P~dWllCiV3NAbl-+j^hCoVDi$!1wYLX6at!09`iVBtZY+p!1UqyOM#9(JfJrr~wV)dxqswSul7of0G4iqdgtaa`B`B^s(ENi4U=%gtE}<bENFgfg^;y&5B`C*po*ah)xS19JmMaAthg4qAB0(77;ATgiO>Zpt?z8u_$qo*qxcQn>OtC~m`=KSvFE)OP1&Pr}<HNYH!dC)!mqTbPAoy989ISC=G~)_9kCL7Yv>Z=%zcM}XE9FSiE(AaMliG*Or#mzuhl&t6M@=Y1*MT=ZMRZRsu#|-mRJ{w(B<G+n2wtIKL|61XH$R0WkwQjR^>gr)l?901h=Tp&ZhEYM)wWfb<s$B}*TBLI={uH|lJ91k#gW|Z$zFpq)OR@jr*4}cyCO{Nl6k5u=SZ}azS-42)X#A3VomAT^_?ccx+%=hj-hU~K1Yx(mDvL(R}M@~=0*yOuEt~Ct`b*3S5(9bgGbWk0rKyqneh+{R@B?3w>$jRxj`~U81yhszPk}YmbVElbSW;$y23}I981B?Z?`~A%pz_f(j=h&c^YT$iyHC9GQ?{*k;n*y$cl$;Z2IaH*lwn;P*Q*8XQxKvzr2;`+Y%)8`wpIjf&}nDK`b)bQ&mAX2)X<WVYWrc^$w1CVcA-?JCDmSXl5e3bWV0i2#bidcQnz$&VFt#R2J0%2FBmA!OCLl4!m-ZU|WwMRee)$m#`9?0jIwVqvC7*%2QYwY$p3sKkdcTkA6UjO6)zCVB?t{9yrsGW0`SB%R0lO5tb6D@=TlaSCp86DFV$xb&+#qvV&Y(A{OZDW=8lcdjsr33j#gvdAZq;le~;S$3+FOVBJT&vqo-sk3S%*vqBaaEsfDqTHHYE%g16{pnEr)CX8I35Zdnel?rahF5JUr;LD^@luvhPs*Nf9QnBTr{WkaA)>|TAsR#4!59|{EaD{a7QiwYM$mxtDk%R=)jjKzUsn!56n#a9rD*)WsP||WQ2%U6(>9Q+PkN3ZF2)3>Im7K#!b>&<_YE870H<;PaNWoC3+DM(J%CAeu8!=Q;ELYGFqqzJCvKsi=L4$5X_wB32G(K@t$D?aia8X;pyaryYOJP+Q!~75XB4ve31)8ZcKxf$|+!MHT1r;hm2@&%>I_F#&>5A*~vU{2VRUt`qS_uAuQa6MDLM|DcbcL{cCQ_}lcoAzx{Tw0(OlS$Pu>DVb@=O=EAXut4vOWt1sP@RVHZ~bBRv*0FX#~-T%NB|W7Tcvyib-e;5@R;ukp@CFzgJC(=3DMHl^|UZKQRrJk_97c#f1R8H@z_2z&0Jnsf|ogR{=aJzrMuK;tw#MI%^cjN6YQ=n-%4qs$>jO(B@Z^pcW*9>YaTxmF!ZBCIT=($A$HzXVjwV@*ewRBAcanqA8RXMy?kDy?K?ZArirnRUROR9yTN(*Ma$*ya#?CpssMXd-WCoYiErrbP)?zpUYFAEc`HhNEBL3H#C3~v_jyUCpZDsVUp<!z0#0aCbMdUB%bt&kZB2W*e<g0qo%c``3dn#R=t3ceG=GQ^T%<{1VxE^bRuT}`;|lP|Hz&SR`L#k9D@FLT4%mX%2nRYouLDKT(POS-s!q8>mncNTQ$Ck*z7mYas;sQ@U2Y5b+gwwURp7qYM1*;1Xz<Z?@heJsvAQI&W`=KI|`*W<njSA3LKIHJu(><0^rBWOF>wQUq^>z^birZoN6O3^nnU2e7hWL#oVLgC`3!JN>CUS%C2c3rH^wu`7f`T=Y?l^B~mJ{;?SYNV8nPS!oG|u#R*&3<V6mSykGk#bEFM5p+C+07egvLC6)aRa>k0!hYig0TKzX1CY|nou>)I8hFXNZ=oP@nU`FPRJ1U`O5R*)8J{a98Y61Z>*(n2J$cAO1M*nN>DYLT&FNx{eGzY!Fl@z0N%4KLxBY^hdBOm#pe8Zvi%XZAVVBM|_s}P^5l}19gEh4=T0^#stYhwXQ*#3~E&zcW$kvs}Hf~d7}q|cPm$;NaK20bEluY@{g(#K`>Cfip`55+Fc7EqYNhcRVdCQR^`QQQNThGPM^4UM^tj_06ruXa1M?t>y*K8mV}`DjUQh)^DHi8s{<q$4v_fp_P_KDIKDN{ao=qR|r0rXPn2hg3K|3uyuhLc`$~6A8ECbS=ZQih-`+v;UcVySxILP6gzp;42yEM*<QD<_rT&8U0Z7R@h4rY5rc=Q(Vz~pvQ$kl~hVs^6s^gf-_dz`l*2>K4l~8`o&A|KTlm3@KoO;(FVe0$9k|y*8tp|{w$)sG8nKr|1;`*ZNi$$!ZHffC0`Tf?h>h8|5Pug0zH*Db0q-Hq2;K4VLIAlj>DfO$Ay~Xt_7v5?Jc8;6NVU&aFWunb%{eLCydupc%r%tS|MoVv^-zW+<~n@zJNs~7)kEgdk)<xB;9N~cL=nu+pJbSH0IveR{fX|Gir;lb$wi)Dkvo2ya93lojz~0Pm;vy4Y$=tF7T{OI+fH2iU=lIJ9Hf4Vlu#y4B!H+bB_ZK`_!79#VA1S6XJ-4oY7X85c@u0*tpbV#;%=)pf)y=oq#n1rj;W*k=^D{M_CbQ$*z{YYO;U`%Lu+%*)U*TRRa072XMgCCP-ucS8EovS37ZYo&R*}N^i)D6aRB5W=g;g(KE9>`(igW9+W+2i-zG%_0G*9^v=`EC%MIQ@?X&d_&;~?rnnfLM%nPZp*JPABLx1>-R&PHFOWlYNg45{FR7C#;{^T3OSnNi&?OyYKpvGbDe+fkhh(GM@^*GoFj5J*G5H<;A<!qd_Op4BsFWJPBj<~we<uURFYzd84)E880b4xX!E2QWcsye^qOM(DD~3h1w^;gC{EQWR*yKW&4m#Pa*azDn>OEB3A4Ilh_<nf6LAX0CWV!Ijj<uBw!yKFL7Df~-x2OPLqR#LYC0T#pf+qY*rLa(DL0wHxXQRy~M_JtZsjfW-!C2(GB;9>$^E8|w2x)~PK?~5#|HAenc}MS%Y&0od$jKJ56A%239T&PFs_bx3vtVKW-vwD2jsIPqe!yKQYr;dO*3Vpf7-0$c1cdq=a|2S))p*XQN-<INB^9t6_n0?mKQORx^lc>)p}nANc?cqd_=7+co#L>3{~jk9Y7~Ks1(>i8Om?G?=&(hg?nNKNSM8UgQo;HJ7so(!Snh#IjK5Em#T*T_!9@2tBC;Ym*7~%MXd%z<T!fBsvO;tPJ--v$UY=s181VP4a%d*=kxarwg+1d@r2TOSLg+*C&tAo>Z4v`U6Y{XO6^dKZ4ge$3l9T6$9?vJ-1^Z&Sl&vC-3OO7O1_)YMm`Oct&IH9=O-+fseuZC#QJ!7Kgyt4OAuK2$leVQpMo2!;CA46Em4;D8?sl+X2B4jFi>!@z&`2(v0Eml324k$((3jXsGD0?0Br01(06TFI=I8IlY&DPwyP6-C9(FL5=1^oxw$vw>s$FO13biVj(`%4rZbY`l7%~;1C(=#Q`IhLh3D?`=nzL;i!-P~oED|ktZY_`q#Cv7#L6%J;>JY<@R6~SFyPir~Y>q7*iXv$o?mQu8m;;I>OkQ-_03w5tCx-9`lejDw3-&h)U~p|iXm7P57n@_LW<JPGXNy<|VI0d3<B&(ORsg4qNL$%v6tzV-B^3sBlQ+i4TLlhwMNF+}43-`;!Z2lI^uQoy3nkk+%)7Ag#E4cszwwwA2ivLJ2z=8RfniAC)F{V}tl+${NgGWlBD6ex;0ienFD$Xcf;O-Vk4YQnKQ$R{z3IvpllhA3l2~;hlCO{>5IZ*z{dp!rbuU)ezZg`u58OhJcLH*)sc?XFghh0F<3W(xZi}w2H-|zJq|iZCVb=D;KC`*kRAP!1%2DK*^`cfc6MrnqU6YU33S5Xf+x@zf$)B8>YtXFHs$HjRdx-^)l}KfBFuwBkDO)yHCE!Km*myP_>Kooj!eiX3+1rFmkv!R$;vgc1Ek3UCiZO#>1=E)7_^lscR9i7M8h$My1M($Ec}8GiG4!wp6&I#pB(<W$UIdb$i|f2A^*&jF4G!t_Vs&u-cs`%GJB5U#LCARq9Sq?5_g+{!ZwVK6fP@Qpo;Rp2{A<ezr)FR-QCb%;;1Mhnm2PY)pNqq_oEETd+SMmIc=lCOCuQw>8Judid7I#45!@8nA&bbeLe2x2CiF~)(*6W+`GE)vYV;G`mu=1HXF`b#_9zr(z#bBhGH8wx`s5BPH?j^iISnkAAG9Udx|A(ssBSt@2hVMvEN<0z{9X5pu+D2BqqPb=Y<@K1zd0zktAONemj<24i5YYYh_eKW4Ru3GT0Q8Da2F|G0xd@y9HhW9@W;Uoa-q>#v64y}<t|Zj4$9OD;Rr1W=$QTGhtJGq!666&De4#;+i0p-Tk6IFKZg!XFDHoAPh=}&Vr%T0I!w4z*zD73vqCXMm!!Q=oSmzOC9Ba&ttF)uoxa>gSEN9U-O9OYjTDZ{X{3#n!*`+Wi*Odh9NK)q2v4P{5U2}5ju^O*YGB9kBa8>pQAGHHM}2^cez43la<vt@loZ~_hx$$~&>iRCNTFLp@<uL82Q^L8Kzc|)1O^GY1kD!a1E?1@E7I82ImWJgwM+1eRKwf4y-bA!`VaU9g?`(sQOf0MLgthpL6hM|#V>T;T1gGbZ2jWN_~-h6HQ_q;$3RfJglHZ)=QWBqWK<Of`Len^Q71^WbxIpD;b4<y6<S?w8_1`u%s_~pm_0ksrw++F={jGZl_p?KQuS5LSiGS8qB$5%`e0s~YOi~JTVkg_2m4U%DF9<LIl-^nW7ArF#n1$BRZZM<zrw~2*fcA{+e6Gm;XdbH+u&74lE!m{<6hQIfvtrgv9;7hTg90veR?0AViL<dHsGdi{eoy(kRmi}d`&Pxaq-7ki*1B!)7br;L`&JrNf5AS>WY045DJ$CY4eLtG|<SOh%$0=FU7DKlxsq@AMw8I1U*<>4EG+dXDs2Fi8c>2r*bI6bn@tMiLTdEIP|63>XZ9Rc(#49Mw(xuSHGE%6EGuRlcSW!EXulOpZgH{V+CjfWN<-J`dmrJ4ln~NAx9u%whSahh$Fm^o6rMST$b7hL{ruXr0*CtA|A0w8D=T7xhhOBZslwVKDdz;v@T{#%cwEEB0x)H?VuT0-j-m5cP<UAoXl*BUhn*ElZWJI3B1XZiZYOF7n#ncj37e<L<4wji#*@nH>i4D-=Rw%y7x`qffLaRF5&Zr6k*FIS=f<Wd{-IGLm!?I2%?&U;H@E!_>M}#J+LH1O~pasK&#o*KYsdd%Xj%dwuuY>kuMH(f2nagY;bax+36bxM<Bc=c4e&oy8&SgM$BCBz72<nFj*UbPxli47P99+Z<@`o?oJnx0YiHPS=7RhIgkgV?5Jmnhpwrrk0P{^0#_{u3Cl<Sjch@aP;dpk9T_yo2c|W;y3qm1t_AqNr|$=bd2JS%RC$FP;^(;#(A<D-?R&B~%L=GPwHW)eC=`xXv$xfo_!}FKwPKy2Yq9>I_F!R@<=UAScPHSwrzU5L)W)a*?!uaGhmg{k8fv|m8EEXh6>&K&7o9(ILowzxcG^Uk0FB%WKM)2y*}M<&GxHXMyiCJ0$(r(Z*92ag*|S)}`uTqx&nf_Z@zo_pE`i{^6qlhyjR=1$AIm&b2G6}GmJ>4o#gTwu7)kX&;9vK<#4Q+NOpb7UL(K70k&d?rh)mft_>5L476Qxel~YaWOhpnM{+4xMGU*Z>nJ_Y#rDe7pNAX+&4Qf%LI+t1r7ey6_F=p72P=2s0DxdA4V-Fz4tkPJ@Dz!RSp17i|TJhclex%)=1EWo#caPGVkjJ1)H5!#G!SNY>gFY8@OgS-y2I<JpQ-rU-7+!*9ViCte?>Z?^ez6HA00rrdu%4lzhH`m8Xh&<(0q@V*hVuu-IMBBGu<$x%LXaK2x10YvmA$s*WR}8n!}=90rziwyqS_M5f2it+1sV+@47YCXdO*Fbcn1>iB14`RiR%cU3du-nlBG7ZFc8~J1+HZ80z9G?+Yg`Ol>1)LqvKS*@;=xXdQA1-_}gax*iHqSq3UnKoEh(jG$i*}LK(=nKfL4S$5@n5L`mY*-Ca4iVK)UdDu>(M3Ph}9#fzx9TNi=`XiIiM@Nd`Z%@&}n^eCeQUqs@FzbBO23w<4^(-fz*fCDJfJKt!!6yre&u2uT50w9=%V(*$w4f~RrY|!)arhxF%zS2hO3-9Qj<1*oYW9Iw>Oc)d?>DM)OqY6TcOg5gTg*?S+PjQ}BBDKEC$aq&gMUWa%XQ3LjPwLiIkCp_po+7|YZTUT&OMV(X5VuZG#d;&TuGVc>P*&=ryS%GH(8{^##t-2BO1j);qJ*9C0==xc1K9X2#l4DO72*ZbUQBUKav41<58_kHl|^en>FW+aqQMFMCFxUl=O@2M8YY_S<TEbv{27DG0IKmn2^=}{tDgjL!M43uPX7T8B?YHuUXv^20UY|!#71McNnzh5wgSva5j9xr_;O?&Dh_6~uth;(ZPh=7`YCR)5+2jgV?%yCEC>VH_C4Y{;`{)||7B!?f2#p){#^2!A^snq83h@jm(meV;hFaBHnX87WI^M7s{rhe3yEdRM-0h08{vDsGMtsoudsWB;RPCx3;7rDGjY@$CqQdI5oo8_L8j4kv&O>fcP$d3RL&R4pw0FoV*zVgc|HL65M?^OJy@WY8=sQ`H?|)txOL$X(2696ZPPo|4|WY!r282~D6(J>O6D8EUt&TzN$Z<ow?iFLek3(2csxo0Y)|H5F+D1IJLmPiS|K(@^>>yY4fo}+KNim2lu9WUSeC^5L6v|tGh39TjZ#1z^%u{m&R8T1igM$mQwBPczYGk|6$q*m-66{z>E*+AQZxeZt+H9@mkPJyHw7@68xx7+Xlx`S9*(dUEL@OJZh6(1gEerC;cxl<MMS=_oO|hX(LZlgP4&jqh|~l%*`Y5ZHhN2Q^ZHDD;I+w-;pj3{pO05~rkw(_czmY?739sA3IP(5qCm-x2Io4SHnX7O->?n5FE{%HC<*hyzwy~!sx2ioG){)eJ8A(w+Xl@B-+y71YCB3+E-a>CG{#&ykXks+T`n?oD2$UWvxyik<3RHROi(PzbOo{pXeL6&(5(qdqxP2~@7rrT1cUZU_PxYuIB6+%df5UZan}|@8473R@6P|Dp_W<ga&B!`AY^0J7Hp#t%?}C-zC!c>KbzRq3gFrTS}RJ>`m9W^P#{px6%&JdqQ&7V30UWDqOjO4P>31#Lp55hSXqKN+i=V%cVQC_H`rlR2;Gpn7D!f%OwCa@*9X5aVJm)B8`@0Us))rp=cY@)Z6D1Y5OF;Q>sTzXp{cZ-;@Cplm=Q8q)iWtEF;{#E6akR*oWIHqE1g~r?OUxecALHY8CDZW*EFZ{^{OU1X~cTQGYIb=aQ?(LGFKep_?=52rZR}6^UltN(_+Sw*sLj=yG(^L{AL>+JSy3WIrW*u&)%E&bisek`Uc?_r6VHq52&sC8Z=-5x^QR{D$rC>4q?OaV+|>e1pirANHA|D^OoJVz?Kye5y`lemaOV^Jir%o3V$Fz0RRCk0lwOKS8+dA3(>f=b}bTlj-r8#jCgL6Zjx@IKoZEqAwwk7I7Vz<n1X|3Dg3E8STQ1f+{L18D*-8$+6IVbL}V5Es(6)$H=;o#1B9*fQYOQZE+QEOGVaa+0TB@y8KI;o1ONx6fpCaWF3ndzV?NKH>*2LlLZ1z1)00wHDk_en+pj7TIFF_p;h>C+jBrrWqtBG{X_DUtWt7p~T~<<B$SbH-Laa2YzCuw#xT2K0VFhB*rCaH$A559cL?^k`JbhY%)c+|7LMLrN9<_~%sA42U6!OTJVmuGBX9dS`I0vRV*hcUiOS_ER%B9ugU>al6gwrHg;5LqWM@Pp+lax=w&W1$mxJ&CmWVjoh##QAmh#M{!PF$zKU^*!{D;g)I%CstytBS{Qbalo<Nl!b9M_#H+N_CeGQ|}G;M*Q8q%ap3zCgNg~{^}-^32QhC9&G!&Gb-XbrbOlCZx*vvZ`rMuUsGAB=O(*v*T1i9#-1y6wSQf%vc%qy5g?weYh{1Ej-JY{uB?o`-<{>IC;Bf<O)_0P-p9XOWL$Jy?yK1=vo~vUx`t}AF78XF+Rm^1jGq4tap_WAEJVX&E!FgH)x3_ZS9?0*YGr2j&VJ9H^{(e)T;AJc$EA#V>wB>(zpqqemJ69O{w4<dzGTT#{j&W|<%`LA$!o2@Tx*fUaj##yx!z0PV+4t&&+D$69J;~70in0?4G=cE>d%|2wwb=lmTf~KU;tZfW&5nlmPuAivHiuB%#p2Prkd;7O#NzCzDje^Td~LGRPV(aqLrCaC`p!yOOd<VpaeZ6n^n|A_Po9jpRt>j`QmlSyq<mL>#=4FS@|6(GrM2D%RQ43a8O~hTA6ig{yAIej@{@>`F6D<BkvL*fj|HZMm;cq92kOxWwE1Ps!2qYgo%by5{t!0Mjbkc*uWo66z?RN`ll){=Ex>+bPB_Pj0lAdiHlazT*A;ySb%sC0E4-c5LvXsfPsgC0UslrO>3<Kqcsj14G@5I7|39Z7yxM$i6Y~iMx$s{vbD=RsZlA<58}f9^EeQ}08>v=CIC!W(l6y<k<s^GDqBol()b^e=B~N=0b_MFxBGFU+Z4a*zTN!ai!>=D<RN2gFc|JHO*S$*Yos^pZFU0+Dui@L>2Z+hW~IVIZRe+YRGp^;on<BD&_h}9x2hRir7P)@^XyAiGgW2EW;a$!v6RB7r8C-xLXqL`4CHYJJQOL)cq9~!N=9ZV%Y;R%$mpkKB#Sm@l3IyYqC|@xN^@9R46RzPT8Y-cK>`90WTQNq0tz&iWzkwf2wgy`9_N8B5!B1!{Ls5dtXkTTP}thVWkUoA^eR17v>uAZGqQA2h|-{h!6X7idtDR{r6fqxINS%ug^z~G4@*I12sA2{5rMhD@JTLCiT~AUpk+mQn&u*D8wQjGNy}`giN%8n7!1bIfKt*5qv4aw5bE0b>8uj7y;sK|beliVx0yPv99p4O6z;GbiT@&dNEaeyx;0bKE>lc9<Rqg}d^8F_6-rH5bZ9C~(>C1ZEc&EJZKYf`8`oWXyaJE`tRz_3wSs^E0symM0303^3P<9AIM1UrZPf>Ld%VR<cOw=(_rlou)AwEigMXX%Itj0@iiQA>!^|{GS>e}iGPQw?&3(D!xw7soHl*L2ajoXtuq0sSkD_Q!h|iCD(eXYbABE0PX}khaWW%f@R2%pma=;vS<M?}qhGf`#-|(1;u~n|4W0?<xpsyUp4E~dRvO3Np<vFUhhjT~;=5yi>&9*GJCTwM@qo7+LYIf3OmtXCpYYU`^pm-#R$S3{9|GS`Ssf9sOT98-gB!Wr6_Vb!IzRIHF25Cnmm`=~g05qh&RI4UD&`Mp<Nb7Z+XzP$p`3pM=ID1S*=ZQF_NAaT=)Nn!R?o+y-3Ajol|1yiwR#k4vW^yCFCkO*+*+JNXgC7I(KT)M19}V6&ZBm^Qe7r{>1(I*09O0H2Onic<P<S)xNE&Wy1)>15N2F%f>gZ&MfZY20TOHEq&Z}4Ef{398iiYF9h4P6D+=!}>V2_Y7`hV`x@$JY#$A~4s^ZID)57>2^h`i}RR)eB~&XxGfbu8h%iy3hj!dWYF@a@jdCW$RwjbU5y(@oec#fGTJya3)khylx5?>@2eGb$q+mw0qe<yb982rFD7a2KN(W<bXPYzw(aBkdGPNIEq52XlQhzdMs{#5t%$++U3t0>ehqWT)KbU`&MKHxah!vJby^muQBh5sSB%@Bu#^e`k$oxFf4aT!LM>_!NgIG-=&+0o7e^BXko`z}?EpK<5<bUf~c0qRG95>N&vvur|ibNZv$ln1}bx08RHIvyz!WpE>2I)u(?)NIPuz2<*2+gX-uF{GRNfvnU#h*3Ql#@)x}ae^L^BJd{+)W`h*MU{8kvwm`9ki_gkYpn!dEfhYySgI~8Uz|@+tVGsYQ-2XWQNkA8avr0Nk5h)15okyjTUk-~0$5KG|Z$Q(n-wA;7{jNCuGYeNMu*FeG&RvbjD<8$e8sCwop-lq)*6r-v&Aym%@jLI=jCy6d9$76|;%TV`5P%x-GfiX});pbPuN``cfbv*H;e8MzT0mYBP=|Zu=`wlQc?a=epHy_Ob7sBinPYX&SCQWa1s2%S&i6BhgZ&2juo~Ym2Z--Bpo|&|yHzk|mLV6;igZC@;II-olYFkdn`tO;;e*ppeDw-f<nU|K^F8h;FbUdZW+cqT6H!`(pCRO}he#)!Z&O)&TW)AX00$BYxqhlp&On6z{ZeYXkfzA5BiK*qTOo`|NM~a#<vW1F1_t-pg)lmhA8E>mqVaExb{M9fD2sDlEL7&yZln^hl7JpH3(ph~$DAiwI?p0qL#I^40Cj#`U~I%EsQo?*9OL^*eQlXFxMn|3J;oXipGWUqkRH2(!?C=?CdKi|2T~ISdXfS>;SrI$`$ef3!3k*Bg<(9u<?5XoSFfw!<VfK8F7xHpQCqMq?);(5yeuJ{QNRm7Z33s~bKw^Ev*enil@t&AWWtQl&5dcXV@p$zCl5IBr!)mL`S`7lzON}PXZ1jTgxrm~F(`99#JUdjY3L~3dvmS=8%q=Ak&@`n`IIOJUw$+Wt$!dFD%8wfqZ$YX0gdc2DjL2_F1_w?o;sJ-6N#z>_oQ*ia>!ABoz-$a3du|K^9!tYSHF*M@8rm}3%~MGUt5Vz0oN4HUMqc<zrB!Qe7AfH1n|(V%nj)KYgOMZSdShyii}%=a2;sZW{HB{05A37svq~<(*buoc~NI2GzAr(^V2-4;N}lE1g<)C`g5EP99Z(F<G6_0)6!z};)04>Z(QdBShHw0hk22tu^)xj?U2@8K8hMu{z66^%gs4D%N^6y3#@c;39uhMHfZP$cU(fekNCXO8hqf5h|2W&kJ%Fmb*3{O@HvtAbMRaWx8scT<9CzxvgOo2xlPjOJqET~4YJ9<ZfPEC)4tSt3z1#hNFX7MQ)YmM0iD2M$ZBW($6U+m1()JiM4IpzK{e{jWDUP07E&S6cc`f|XYnk=5TYxkr*0|09XV~|){Xq&`X8NDZNg-L>noh_X(0U4`Bfh_wHCh63Do9rh0zxO*54NDb_YJ@VgO@%#Sk<^v`!7Qpl`>$+^VgIYTXVYwrL5})fEf=;d!@3B~4Nh&nR}HeziQn<X3Pa)r&l9!D<Af@_<PQjoG$W#zJv<+Q9%jT)jaa5JO=_zAiMWc31AUnwSR8T`Ef`Hi5*tVF#OM;$%_j1KK62SKv$O30$Iix+$GMU<w>L=p;YL_A2Z%mCKS~ce3@^5ArAotSyyctA2GC)v-EpjnaSB)8|UP8CaH8v1QCTAW81yB)x!GaK1~UL-KHxf*HmnV>nq4(ox4@L)M}%9R|7Oe%4k=;TD83^|>5?4P&xUoZXWjAVmhjS&@28l3!z%d$(MpK`;5oNspm&M^uOKl~=-{(A7$Y?lE=9dxXO@&xC0;m91a+Rcb$4J2z_9s&*_@ple|u!&4FTPLa7WW~zsZYaoB_!mrwHuuddz4P%w@{;Z9|)c8ZUS|UiZ<*D)@)C=5ft}asb<cF^jiTs}h&Bvh1Is`Ul*baM|#-q8j<wWX&uxdPIY<Ws9GOz*@l71kyaX~kn0>F5n*N(c=W^3p*|Gb4QL*F*BxLZqikw6|$RAlPWA>p@W{k9LZ)^n?Ndo8ba2NbpVd4Ab4@nP#MbVy>eyusraZe*)9u#jAT#M6{m)YFS1IxOjT7T&0#o0<sY_TKa)z>0IV<e*{JgQ_gQ&1j3heBBlTnVE(zvbL5jqs-d-zf~%}KK{>6M66-#b81Xi5Y0Hba?a93T4vEFb_P~DU856Uy2_M{;wp0iKwG=e#A`aU`FnU?huQ@pmh+g9L(*#L9HG{(rbJ1Lm<wOS*2(!F^>m6hN@<(UNtUz6F$N^SuMRkA4Ebhdylc==kIB!6BaM`4?bIx)PzhOq9P@l|aW^{Bh@zvx?yd@QvrteI)3F)^g<g(_6DSzty!6nQb9&Xy|B>>FV#yN^PHyK(Cs^<4XGH_|a*f52hXxL|unraYDB(wSg%xemhsFq26m~?=Jd|+e>7X%ow{x2@A4f#m+n{zeTeZ!aCcTW$^c8J=3hVDZbDb(*uYx<`)E@2&EE8QeQeISvquDus4)7v%a@s@vyQ=_(j}DU4N-1rl(zU>6b1mJ!3h<+NCq~vDdg}^Q4{m0}eHy$2HD-@?&8vn_aOjN;kLg|y7Ve(1fEP2S=^kPN##MgiM4kfVLq%{25voZ~4bN|z5tMIX=bP+>Npf$)1TKw;WlJ8X^y*(lKiIXg`GqlPYmAJb*wMTi#d7Ub5HVeB8GH>x#{1M#A*8?`nP!+4zh?YNm83w)ZS}h0@eiV-s<t}7<dyER0N__*k;LM)4dnZT4pz9$*njJmb<#r};9#nAE-v9HiX1lMnaPPkg6L0v;(e()?e9Ml6*%D9WFRJnn;Vr_sVy{N3&B)KT|R-xK>)oHdPnEg*|Mvpl<8nqh_K>AL3|`t751bWeCta(cK#Ee2q%6-s>vgBzq9%lsLnCXEXlK0Z)K^BmnB_<umH&i0zuy?ijP4F<3%ue1L_1BtS63l!P-%k9>x=I8)aXSjzvl3N6>v3H|xndf7k(&QNwn<Z(0(4HJmG%{kpEV1(zzmCca5?uj?oaTE4FB*GW1~k(!PZT-v?m8_hHN5YEG;;SAph)1maBvfMr>chy`IQv#V#0+Uy|g<yWch)-={NszTm!ul~_#<ErLSjpdC43l0oqQ2m$9s)yu`V}(Q>}FC*dszS)TSk>)gl|L_8pUctKlif80{p$>8To?%^?Y_?#93<#AjuB;M<*-RI@4neMVVP8c8vG~zUdibfRFY$jR;}D1;7G@!W9Q8+jj!I@y^T8_>*hajJL#L8S<u1t|fwl@1}yXZHq6s_IbOXl@058^D_$_F~>+Hu9&(e3wTK21ltnU^Xb!DbwCh;h}q3h;UAjDF>x87vR*^l3;S+SU6|eqmqxY-9;fh@b^0hb4|yBenBU;ACEQu%M4^w4S9<HpJzQR`Wly&E>-s^^BHqf6TgiO(D&?LWeRIcv;lqn&9M^y=7=<lJI_aRus2DTyKUi7@y=Z?CL-<sv`yADMMlm=Zw6pZc#(@sg7W<=C&P77v05O3z@%T|82z8mgeMw1DfmsC4rIU1>v3a#*+ztqEN3cEK;@+FrrFiSiCy_H9vPnx|hKLajMytJT7cZN3Uvmm>Fy(<#!{!c^U53Zpx{RJCsLNXx)#!2)l;F7x^GX=l{HJ!Kda!Y&O?ZMGYSsHtwBKH*^ECvwD>^=FtRS~ovw_W7Re&_rk13F;N9yc<6qQvUO!isF(npUjCvUw_g|*9+>!beT<hY4@^Ey%d&;wAR?$YG=3A~*-K<tzxa7)&+u)%zxUe|KJv9i*$cGGtfgNexkPP6KJvfj7og};79=32k(Dq$4^0$9RW!C5}wjZ-+lO>wt1p2R<XXh%hKfTC*JK>+^dlE_!;r*IT;9lc`lZ^Civ;UFj3w#!h#BL!CRK*R7w^Vq=z0=liSTLO@M{_Be-zp{ERBp*;+JIhoZ1~NwvO^+GnM2y@Au4R2AabJsFLMp;OGbZfHKn~&R6J<hDvGZ_Lavr0)kpK+*kj(!Wd4QId%rXcMK~GM&#=KBYtb-XRNay?qju#Wbus0HPY1`=T;X+XXkwKxA6GFTKn{<AnOx6NPJBN&oSXm~WE;GRL4O{Lo%T?aHson1U?ZG5VaXbfs?Des)p}2YW+vCI{IKQyrVlBqWiK9dCBHGrV=1b*w_IJy@tVvL(Ms#cJG`ry053r<uJL<k(FVaO9JRySxdPF8W`imf^RWt^2gZd~~W*h8kO{26jkKisiS=<bSq;X^T9znOihXy&Ovf1)Wqb$teuk=an<(_~a^YqpDz($E>XbEWQB#eZT!c>(_ls<-78muU<1{t|$Qbz|jLLWIbY>+91BlxH&Q^QqEZVAPH9Rq*uj<_W1Uu{n!;p*Jerh6{r>-cXK=wWYIo6&~8LM+e12+K5*h*Pk8&Q6l6_Y}22LhD5xhC)4gPJQobMX-neCoh{(#+P>epR)g^t<n7$hV%4qR1_Zr+AE)~@n+TZrVgS!BP1z22<tOx2udF&U~bW-03A6fh)I~>&*wx6MH!SY#G5J@8|?Ia5=14S+u<t>Z{A!^^G@#mtegv6n3rRJQ;U9@Znhqotx1{9%SA{QP@K>w%iI^nv2c{*H>k?&`h<g=A8rgTnoeVEfLyBp%J=T*J50tBKR`O)Gp*Ph30g_M!~~_jx8tW!W=D?eDkc~JIr$!8cBX1(+}^4G!?M#~UDVSZv^E$SruT{N9nzcLWQ(R;WD}u`8{oiHV8kls!>&&u)*qLK8vJ`8{@6IN&&$5y`~E!pwLNAMxTum_T3A4t6Oa+#K7zM35T21QbY(F^G*I-;+CKk^^hi}xtn;wt>xbL^6_EixgUGdh!CY4rJKBx}Mlm$$qXK>G0|AwYZ<{-Mo9@lTkj8Em9r#`^lPq$8;&mqWF^i(2W^dOO$AY0~#G#a8`-wX-JB8y&wRlR0W^1YX($Rcm!Nk)*0s;*N1JA1k)h-EOAb{~*R2V8zd0Xm9mo*+{Jg(oupmjphKoJKBnZCL12!=Hn5zwKB6n$b72upKbks)jj)$#xKrAx-e6V}}W;(Eny=Fs9yNY9A>rSz7R-ahO=_*#sdlJ#l<6GNA!>2VF-xH44jubQbzCP>xJ=N$Dt2-e8qMsoefRXVw6F9o<o(A~;`1Hrd;>5x^H7Xm!W(z;nZ&OamlA`guY0o+P+D9M;`ldE+wREy-+N4(;FhIDMnc*xh~Qm9aDS%`GgN-|{y8p`>E7<x5=g)$p7&0;aC+@AxAN8GqOumKPa2ogC`N2W4TC@Ikjj%W`80;jJVZep7s&~JOg$59LF3{d9T0pGvMaoJjmf1G$w!K&aqsiBJ*d^Z+E#FEr1YPSW;xwJdjGGSvU39~OFg`X?)gxYpsmM8QEUO}-J`VNs3<_omb`1?P*cC<$ao*6*~;euW;+r}2W!s-A$_g!f_&{pKAk6LuatMl7YwbVteF@cc2lFehh8EKqCYM!)`ATkLmYeVt3b_^^wcfN8-wz{ofsx`$!Rz{Y_9xzF;C6#yZd|nB+3p`S{4A5N|%D#SWt-Ox{>SO_zr&y{bPO7$tCvr0-qV7<8)itU|3T{o>afvcN3wl{0b98FCns2#CW^Ta<cH6`Litkb|XKu`+wh&a?#e$0*4XaxgJaY!yVw5ZgO4Uv|Sl@h<FL&iza5SO)kjNSWU8As3*ikP92wF^zz7g(XDY;l@dpe{VSqQCytF-mYFDZx8a!r^aZnS}xXZaaXG#a0C+@4Pmx9t)<w-32vdK5e94Jr5?@nt@*1t~s(QA0XYFxfEFItY)HmOh%lGx_&+0wcfn6n0Q<QQA5H==G~QEs_#hK_FWU2qn`Nn8~nSk|~_qh-R7+UYAW~Z9?3D%9F@!vn$Il9LE{i<pn17vtlwr5#Aa><ReO2$+(aA@6}IaS0<w}G`SuQBRR5&KNTbMlOxo>B(1ptjC1F$JgRia!8T9Mx55E~)UKuAT1>#m>*07Nkj$j73J7Kv7nCNv=oKgP-WQ!u=IYE4*c=swzdT!sPMGJ+`qwk<1SnNAD%pjc+0aB`p9j>{(lr&FW%IEBNj!v_3K;pdQ#VV4#=@;GPPXSv_}0&6wuP+?h6>ZG3^55!UIe>Gt9z0DM|=CglYqRjFnVO=WQ^_o4C}^7s)C_J8KY)uV<}s41Cixhwb-zZy8=&ex2QiL<=e*?MiWu@+%h;d%k63frPrm(g(tRB!G_qYkSMC^;VCpgq=4{QY=j`1^vj%=(TQy`X>mx!1%&gq1+$eZy^sH>gq$Fd<LofS42rN277EFik_+mbgNfOwe{+eL<b$-_T{~g`;uu6_HEKj^BgZp!4gZBmft^$ZE_;8yhLJ7_+f`d<jgz;0e6?K6M4zXzMj8Q8C51UJ^5et|X8_7B^vdlh=}IGcef(DCzp;hasL=lzN-736Lr%IQiImL+MxAX_B!V<1BCh(VJ|DRc1_`t=Ohx~1B#fR3f9eY8FxQz+gex!zJG{gQ$Q<{6;mEQCTYBlJidF-uS^PI-hwm{?jf#cIO#<xuvz%&#q?H=o)in_l8<oxB0-zFo|0<BLS<gRFMu9s(?oop62*#3K{cR}yWsj8s`|ZsgtPUAk!+)WMN9sd$K&c1O1H;}T)LaKhGJT*=qlc%`;Das#YoeR!Gf(4MoS8JHIXF|{WwAdb;0wrlV|e>wKj3$Vdyc$c+Q+`a(jby%hnR#KqQ%%idI_@Vw@K)9J6x2BHHo~`8cH&VzH5+5GY9LHPE7s==AZ;OK=;bJP`^oSdpAsr7MU99{jA(lfsX8Ys&;~+)Zh9MP&x#PZWyR?H$re)2X+wMo-rD$-5jKN-R_`3oVj=%{YpS?HIS%l-?&(Bn>8`%;-SC->>>%NX|#W+psZ-zIRs?p22o`7Q!K7OX%&_#AUc0fNd$y#Do{_1e5e9Gu?i<d>hyo?)bSifAd3>Sj9W_Kp?ct6U<jJe0~4Hq03D0+2fbVNn+DJ-09Z<O5Pc1bisC>Uew7R<1x{}y<YgEM(WtFcHsn~)khho`Mig#H%yF;UuQz~-Is#-`H>QMd(f*1+*B#FWu?1nC;5$5`QW=JCc*M)TI_@Op%okQ%Jd<BQ5Cz_pP2H!&*V*-|9f@aT&lUu(`AlpJh3ptOuX{NAi_#>6_K1dH0rZgRIZjXNe^W+B*TcZGNZ|=W?YFZ$@&7EK2PV+a_;?~)(Cz*oUA_FD9<{naE!GR!!=G%0TJ+LB*yz65Y{w^c#nExr9K&8^{ywE-g>V$pTi*^>Gpp2Cop*b;T${7WDb+x31bN9y>$r#q#kri?5hk8Nkg*R1not*7oLb`fQ!k2L?30XvTw*cvrU2%B%|T4CTL7PuH8El?B+C3O`5(A5Xj7WHwLY>YsH-udUzXm$)8|LNjo_y8L{7JvDEfdNZ)(^*)@7KO6(0+3eu<`qe5)PX>*Kq^@ZEou4vhScbpZvD3K|5?nq?$}-Gf){D(L4^WZS|MjUuxxGLVqm*HT_Ad%21Qo_#S<+NFBPcm$2XK&_a04DU^LseZ0628L5Qbf?DmxLdUILy?I7S*;AJMT)U@tYWq|s;%3unL_9NlW3Aj2to19*}I%*i=5Cyx=4HbXo2MLpduHe=RG?qpiq0(?5NF@B`>x_|Fy9$0`nKjo<Q6#8MydXLV>U{qo5Qa*rbk|1PqjqZAE(lT@f}svhpY`g2?`IQ))Lz)nRBje0aS<<>#~^9ss3{Q~fnorWBUnz&=Ira&A^D>|59w2-}e0TNymFjLaoQ!;+}3=?YZ25?%M@ScWthZDyasETtf(U)}ulKbCC%$$7fC-OcL(A8=l29HLLe<|8#tQDUMsR6_?yK@w;?j~AoLAVzHwpk#6RiH&{YIK7u-R_57o+yNjo)e0QH@sXmWKyyB$#Skp+U8d~ZjVy1ku9lo))&etjt`&3z9-m$@Q?r)aQimF~0Swss9<<oGtPXvqxaeqS(gF`KjqOEjP=bwtquDL^z?s61llqhE&!jF;yVSlkzU5(eW%VUhf6&GGVlB<9M(6QW*D=Ft<*omqLo-B~C5oYGB~q?}>Y9BL{h55jF?ir;31+#D3jCWa{YEiNL83zbnXbR)VJh#lC9h*3u+qn^?bV$t$s}}It)ECGfwWqsDJLVgYz7rcD|MPKou|6_N1PSv^Ao^@gx*?cJ3a3}GZO?coNdTbAI}kH<=5G%2D$(R4!6RW=c?o6s-bpnn&rLc`ry~G+dAA%5>7?C#AfCHPWY0DgB0?I!PIHFi4)1;WHegW+}QbWYz5YOk+!0*(&Y&V3R&&lH1l5ROWnys@ntRrr(K^;JtY;LvIHfoC|jXe69^4fv;=HVFgtR+C3JMPp4xq?0;JxIw4>7qG1b24WLZ-B1JJoDEFf{I1XnpyysQwu38t`oKZ`{ZB@f$r9F4suS+7Wz65HyrB_=ik##ns|4uDA6t}>1+Yd^k-)Lv&VtEZ5(=nfnto(()8W<jX1E@~^UjIaMJuT+df$y_6l5JG!nzX39f$cqILHn`8#K_*e*{0xW0l*`>0%T`k8%2AEK1#b#<WS$7*TW7NSLw<pIzQMW6pAZf9@kIU)ivjbTtXrwaZ1FA_aJUPyj+4%k0?QTa8vJt(&WFk8cFGvy!}Ca~IIz4+kX2A`bE`J=Rh|W+y<h!_aOuhXr%UKTouyGWj&fLqAA6XyTcsY`Uj%JYkt+f-#_CPx0TCptK9b2gh#5#7M2;D98|iE|rVC$-zr%J=yn}aHP+cY?hP64YRQqPRYZIKzPe`|Zz+ko3cJTHk|5VHkD=wOp=Y%>&n0I-}-t!ai>o;@yjx^VbgMjhx2vk5!t20)h9G~dV7^<tqY94fpl`hv7zUYwKNm%a|E4GaS0o4VYqWGAQ#p4S#G#5^pSPnbEM+?3;1r|oW{QTuEXRr8{5k1UOE|-q5(IAd{tj3P@oB%Me<CyTp`WVh$=jh?OJ00v7oMAU<V%~2kQvp06<tG-4-rn&#BtZro6u_#NCsm$c4F`qNV=&>V+>F?&%CR-eaTM}lQ40%5XxTe^7IIB%6SwGPKh`N0OKstU-n}lxEG%WwN+UE^rFt$5-(kdvtt<k41=n#;O2N+tN5J{Bl5t(2=3wa{ta@DD=Pkk6%K456?{MA4;9?KB^cQ26rg&pyH(WZZk1zd`N~D!3i>ZE&`Jkrf6fv7HYH~sX(dj0nlJx$e2d!!?c<c72#L&8p1}c%nbC&R}P96^u9)$ZrA9f9q2v4htPz`dK^gl*#-^$VRJ*4eKL$Q|uV<GwzIP92KZ?CVh;o?sRMgI#JsenfSRTsK*tz(}fxI+hFOb@O$zvd9O4#8pi4YXsDSQn={Oh5=~j2xTS&JC%sn?H=-j>!5Ulch!WVuxByL)$ve^X;4g?XN_r7wo}6B5Bo4VLqym!rNfk0Zo>>K>2W-Hn%ki>l8>m7y6cu<Q1$5i~jl?gI+kwD3P4Zx`56pzd*Lmm%4We%#xGx&`=@p<*?_mGx^?rA`?JS#qoq^%q4A(Z7FXVUpTMETRa^gwDD+$aF5j}WLWtl{=xf_EEa`H&-YuZAjK17JY8f7Dz%v<sgvg4KJS%@Y@k;RT!>`BWYr)+EIz>xRDoE0K#4Md+t@^RDb+*T&q-+*Pf58ipk&z3tBNf!s5_!P1fouD2SBS|vdQ14y@impN?0*OQVDvi@Tj;qF!1FdPzgyVQc#01DhieUw>wS-S2wDimE$f<cF<8DKbxq)NqNswg>fKTUc2W*;uKcTIo1LlM3=b1S96UKrVv5e&}Br&jE)@7>%Xbvl{JaDv{70>Utzv@4JuTylKF9^0WLb_LYh1cZ(MT`>L=ZJEc=So1&KBZDaVLqGL*N5^JQMxPnV(}2I`p60nyZbqs6|tRF;bL=Tx{PF6F=qJUD`})Cvi>$s43qlg=?RZyz~envOTX@o3g$e1(Cx517~3<_4TY$sh~N;!Hx+K;0~L78e&GKrXc?sms;YA}RSUje;|OuZ74d%t==cUR3sd13UCB8(fa{v}xkd94LF6hkuRIP*SC+o5XJjqe%)|Irp?+0}5eQRHq5Lt;CfPchR_d1#ue)uMC$46!D<{kJADw{B>v{BO2N0R{j-Ax1($^r8Tu`uUZR@&DrrF*Twy0NR@+Zs&zm#TjmqIBeKyAh<cuh6$yH&4sFbqgH!Z_4=5nv!MV=D<-n-lL|ljQh;+Aa$t^At47aE6jxe_DrVa=>A-Qe7a7UmR^6F~KQSS-UY25!e{heMW0s4gPN&%^7qoR{=M_D@zau^?je0Q=JO)EU_83jg%q&RW9lE4|%av~ZJga+Z=D6Xt&mb5vs3dUKkazZlD7@<R*f9b~uN*nd^LV{0#=OU`9;7H_tNXeF=1m^S#5P)CvCx1;}NdaOs!i`Xx>!q>T#WMjUh1&mn`W_24v?(++#^-1dFK$K9Y+l}9$bz5W6d)9ItT>0*#0H8<1bxnnjERG!E|y{viY`lhE;0s2{Nkm+&rvWU!V=rR82$)_`YAW<a>%yr{`p~1zqauEO~^OhI*^u(Yz@=()Olm)oN4CwJMIu|RNvhn#ik@CdSB8PO22g0B2_?QOgC8C1d$bL<LS{{_JaWIWJsO7CZbD&DjSR%3PWCW@HErs*#{VJ;>Mw#MZKYZg%N6M<36&h<JDalf=_Nu!S9!n!ORwtb>L{hn%x6Ed5byC1BDJ^Se>GV4dq(})Q)(d-b`Qq+zu_buXIo9+N4E60<S%VFAp}LIs!6KKG3M-O^pB(3bg!*>$szP4>?f{X5BR{l2O-!lEEcb-R0s)#OVMZ>MXxvn0^4b?Wl!9H&#-{b|SVx+*%m&ymvq;%9Z3_E09k1MtCY5?x|3uHn-v)(jjiE;Ol8rvJDL~i3d>X>R9s5NnPY>Hcz_K_gJVp3X56d8yGsp-1SY=>*?$Z54~1hyk>?SnaD*Qb^K4EOAJuyvI8>lB0mM$&<bquoI;;Oq_#AInd%EJ991W!5zN#N$bbP(Uh^g0kmRa$^i<wrRF~&it7UHEr45bFqt*J>X17^i?d7cy&Nhr5BvwXO(69^`J*K}2Wz#p(^**qPw&x+1PB6SOgX5fB7#mW=>-3t7BY;N_`m(I15fw=%Q{f#yIcM||ailHWdC+k!{e+n=`-xlI9^Nz1{7#R!@>n*}NAj0krp*??<JY`@2EF~F{G78!G;D~BDuuPF)dPwkxNs8h+Pjx5d0+A~{0^9>4Pds)0As=el7+D!f#w%=8Uxae6tbEJiZV~LwS1LLbnbRs4)JhYpYs3zg#%qG(mN-%ycPVS^}MnfdTH!5n^P4m(jkCiN0UQ|@yQFc;-y_hU-2Kgfx4x|(&olP{*Y~OA!1^S!a=xx^&TZlqt&~wf%N!WKeF7sr`6FA%2*etcQG$X+p6^Oz5K!gS~ttVX~Eq0HEeHM$GLs&FBvvTzm`hWNpI(n<omUfs-Ygb@LdV8Ue-ok4j0gMs`SL_Qp5+E!g>T;JI@Sq4eN+=;9$eMfKxcgo;eUP2ERgQlQt}>njmIWl;W$Qb+Ml9wXIvjfULP@-}YWP4IS(@XNYzMB~LO!ZIJc{^=`Clk=l=q5RR4K782P?J8v4_oPhnX>2Gg~G-G1>q!nRgoi>LSz1e<&9tPhY3WLL@7aJC6ePW{-^%JLXr3tn*v3D5QNZV9n<1MWIdy7<X$la0qvdtUDpB?M;YLx1vd)<B|B0*GdSSa-GE3w-NC}wwL=XA3y*_v+9Wl2Zt88-@O(2z(~71;epmt${oaTB$1AFpQ)kbSKA#3;|8I@TvlYbp`+8xl??<ZizYrPap_2GU!5#ia6s?A$6V01#urmnj`izbYwa8A<k-f#plRRFaCP!1dLJyU4Jc&Je(Jf>P{O=fy}#VwbN(rmp`mJ$UxRuY>Fp?LjClK79VJT7`->&WnsYpz(=5d*M@W;2&|Z8?#?}8Ew3MLbqMiAT8>g^|dLT@zoaXn2&qs8(uEoS>OY{8~OLL<CYEVDfx-T@KbDluge*+$BMSk3TC<9h7Y(|L_BYT+u*ewdiZ&x#CtVLT*;12D$s&cbw<SHLJ$1s{Ip+lozE=6-F~9DSfr^;B))SC03xrOW+ikt84+Km8mJTn0l*?~@_xWg!q@&b*{og{a?{XJKe2F#t273QBt?f@j6!sMeDWDbzvA6omZoNKnLKlMxghiaTCRH)1Pr||p?thw63UPhlCfh?4A?Z}l^5@cX%H1lIF{JC(x2ht-Uv7bJIhfVEg>C+uh=Lw>qhm&*TFE0OW|GDlP)i*y{k`lf56TwftM+Cwkk{!p0UWapf&Y48PgRINt>4%g!4h_4EHbf;r;Hb9|1HH0~+1zC`;f>h_($d%rS=nJso+to``vN!FNIyDIAjeVA#)7lb93+EPF(=nduUuwjiqdMpoU!3)A>2)8B~f?%o;E-AP1yLes!7L!=QC0)GOb0$u`{i}ctcK+e4$n2lyU7Y@eS20EG!Ch^z(rv+(UmIOLGU|2xFC>02%k=VoPY?y|*sLHBH*i;;=quM4^VB58ME|TK|o9NJNEKH+NF=2m#MFk2-Vxj{k15#yl95o!vgT>>qfm9tIIy^#Xn8l;QIxrNfYrCq981csHz&0+MC!>*o(KH{b#Wo_PnQDXSus$}8mf<l0VtLqD777pz`dbQbRfc}BNGV@~3Gs0P)1gHm2!)^@fFMdpKyO0@l8}g?2<HZJAsa50>DzMy?$YB!7(i2Y$0$y!*2q7Axj!C+=#C-NC-8sUW$pN!;~-s}-;p_MSLxQTjKmg!b$^sLhUQy-^5{O6kjwMX;=$3&bqw>eCGDF4d#(KU=~jBjDBIG0$JJ%m>Ho6gOW|0(=d4poG!yPRx!279<E`J3Z+kD`GxD|8zV9f~@5H<tp~3z3v8RJ6%@a*Ko}?yAcm9+)Fqc=I_3BdA3*m)FAuPY~HLqtHfHL3!DI@)M{`GfBCB0KNwe&h#Yqi}IZvFB9^r(P!8mWl!Rx4j(T87`PoYH&gJA}0E(<2d(7dwvADFrV534$IV-`$H;cWNbtf$Oe-=>FZ6PJDrVx6|vSUFFO9p;a1c4En|iML-w)Y>PdS1WXX!^AM3eWoMr_BF-t{&OVLtTvBM1O7A(H@;G|m$I@@7(&v2J7~6iT>3rF-W{e4_0>}cY0BwLEC_|)O_N?FZJ+iLTRHtVvZQOU-2|YUL)>&=+c?8KmwCB#!x-H8?WLcMcE;>h{Ejj|Mz~CTO2M;<=r!nLU3Kb|SliEokOh`;rDijnB32Cq7Q~~#1P%>PAX4fmPt&>*!ftC~3w=ZwB6~1+s5`V4lqE~-QD~$4U=I)iVp?=^I_z~Bi5RLXe(&JnIiKl$%;hMH%37^K>QARsMJ|5pcIGixk=oEDQT!BHeb?l}R4nzSI0Rw_2E>JR5APvxk6y3WY<Ho~xflGxtWH6ck9temAIZY#js86$I$%|Ne^h#W4kqZ@%K7q-zR3zpEzLW`%m7kQC6Mv_Lla4gOf_oHP!XcwaXEdX!>#{ERx`+E6q~*84L>G(zHyY~RKjoF5MgC|j(?A1+oAAdfsru8~(2>qLp%<@(qIe;P2Z0R~2m+LW%YXq9)B+9YhzH&^rV2zn6$b|~I=v2N{R*EZXN~0~zs})YDbkcibO$^T34ojp-iudy)T>k!K{;>`qhBU>f#dLGu6qLXFf`Y22;VB<hV;?71a7!@;bAu2)w@*0i3$=dDi%HlkU8LFaaufw_mO~M0)`0@5goZ;fx@SJi8>Y~>#+K9G<hzG$1`=V&b7f4O`VO*Muev$N;K&|N?pomvB#fRLQduU82`PNShoEM_MwOIleC>a6=A?}Vu}4<ofy~m?Da~`7)cqTef#xdkC=+jQaiy%>Ds+^uS#3pGq*;BkmUZ)<eUkSvvXc8kwx}TPYMy;*FdAYrC)!Uw-GTX<d&zB@G38I00g}LbaQAb7zp6S2%7HTut1GnP!l$o%;jOV2j&85j|+wZ2(xLB36S6e;{XXT7_ecQj7Ph{JROj##tth)b?Lyaii!#in2iJTfw?LR4$pkBFpNh99aV)5n_z(j8z%5*9fMYRIMs*unQcr9B6u=PKmmovX0v5FR#j!559`8nVSoi_Fj)l@Ff^AnD-RCKl3gfx$Swih(rbqwr}g<4&ui9a<?9>W^{EeOh4aRC=<vRt75l5S<?U)Wp7n=b8Kt$?W2DwLt#ZQ6y?)mQ(fd!YTdboo{>?V7=d`tA2vH(dqNOn1!AAe5(7JT@EdDzLN}oPTW1YQiy-^^YJAC*6Sz4qm?SbHUQT5+Ion^G^RY_Q~wDfZt5GOnIIBlK7dGtB1b9c^>L`&S(Hm%p^y{0sKX){<jut-0PNWwwcS>)Vp(HhzIw(Zj{l3$fwZu;*<6D`NSXw_3b`^d)bBu`DH_vU-iqcYs1c)A$V)c8$`qi5*(+d!*lNKwWrr59<9FQ%bnD#|pK&_z>+m~2sJN+L~J1CA3~t#-kroT~_vC`g2Hu__C7->6LGPM&l++S;_rM<*|%16f;?Benh}7)jJ=?CL2`dh0ByHj<{QUqxLg;kHF05N=uh3Ct5XZQBOl1tTe<CNoQ-*pf=scLZzq=~DSpMOh@#D#kx@2<&}&;%IV_<S-&~M$-smvLS{<u_+Q}W%`OF>I&)Wc`T8N`n01sI(4~>cA@Nf>Q9XC&KyNqLs`bM$VUznIf`S4wvm?$m=sNpMiXY?6tfh01oi3{i9VJ!-R@nw^V7Ju!H)KDuPuy2jCVS|((Q~B(;Dx^?-gT8@%%fl<92^4>%EdX#?|9j_ezbG&Pn;GX|{~U`H)1VQVYQ)<a9}ya$f1QGUJq>l~zeHDHD4lv@vZhmC+&A)CI#XJw+N&%TQ}9f3R2O4h;xDFpbDfTdTEi9pCqm>^=ziz=I1)K>zWSn9d8`1{-g-zm8nFEgMjyH<*ayt)rfO4ZHl0%~dFJL)h25G6!jttb>Qx+tkvKJDc9mhr}pDvP+&s(1^+s{Un+;a`e;AwqL1`Ou_hgU#Bo_du_e$o^3eB>P|8G@bd)>6e?6IE+`fxD4>fMmn3VzA#2c}wWd_l*xB>Wo=&JpM*eV+rCxp!5!8Zk&*FV*0#FX??1z!3_>elhoP(hFo(zS;SvRG1_htQbD5Zp@$)$JY`;=F!+{fj(;C{DFC)iR-=S#l!y%X0P)WZ&^OJOA4$WdBhpG+v6RQ!KfW$wL9C8ufqXj)PbHY10{M?8Hp!IO-fGuIkirbRiD$T9oGT)BI+a&mJfPR7fKk<`gRI@k7{)}gGf3yPPD!}pB%v2)OXBrt*k03c+-qCrRyAR=l4A*mNW^#1b{Ss9VaxJXZfn-Y|!$RCQb&()c$v_?y@j51z3qsvPrl~?{-9I5;5M|qw!@^%4!sHe)%6i`AOg5CoG$rD`NVTIb{xk<jr)T6T2whY@M43o}59lJLk*ON_KI!jgQ#hy|_hV4tExR1U*xF3bKU(}Hoc^*Yj3)mM;hzCvP$ykso9=I1Lr50zgxW7A!WzQ<9^!cR4|MR0=^qhe<SWfBpSuPTZ{_(SX<w=wY&{kV%!jC#ql06gF_b7w7$x9iobtO$LD}AZ@)Gwg~<oR?foOqs7Ae{(GAXVJ~i0uDg)D-58`^UlUbeQ!b4JhYV+q*xkm(<jhd-Zxm-90IKFG99*g-%7?nd%MJx{Z1n)KjnFw$-naM|m1(P#GYe?!b7r4o*)5qEo1Z*!Z!U0RRGnKmZsZCX>j+(O@(hCQ%&e2lPS663kD9sNqsHq~b9MW}IOJ0R;$v00s~S0DM|+BQaL&i##L%9AACODrHXpHE(lDq`}HI4M=Vx0CNK}Pbbq2@qGbUufNB^AA)*hI2D=86@#Mzy5>kl=vY+Vd;ERSx$=G_;4-o|k7Zd5rN27SXLGA0)@ASp)s}tn2fz;crqDUm(m;-&HWjw5vaPl)D8@17P{L3=AtR9t!aCE;S!#DpeiY=NH7x=@trfQ9cF$2N5IrRYzj*!Vafs$Xwm#K{cPEHTG&f)fyudN1?s611`Ujx>vAc~hdP<v^Xk0fx{N$89S$$h&g}6DDeXb=E9?sr0yr*lu=^l*LH{Ip4a;)1W!fp~*L{pOJCpz6DrHmWphjKh6%24C#NhKHHSghNCMfh>knI!f*&shUrP6+xIJctwd*Qd=|gE&)M$OKlCH(>pbStERLU8RTI{}>boOJJF7D7PCjmW8MT)m9&zWiLo`FMl3vvSO?bwOJ~9c<x@@o$e4sCuq@hdWJx!0;7dN5mOLd8>yA8$vJOg7DO?X$Zkk=vb!=IZPDfgU}7nHY(3Le!Gjq2*|-eWzI{>QwE%kQSN9G(?_x#Co6gJqV1{iN3Z8b`qO!R|rwI!L!_#v1M^}-p_RA#kE4)J|z63|%q1xIpB3%h<T`V6s0MJXZeeAGi?PGE04{#KnCruySg{2N=lY*UO<7`|JEJiJ(Ddx7jl~FHaguMfSCqidw8+UjRnYW!X?{56@J-VDvao%>ioTaOJVrA$xxYNt<DPk!uXCh$UNeGuShKPj_-QaSTMr=7wOw@|7&iN-PwZHPFXu1*LJG!c$FzfQ%o>73p&0$jkCkJZt+RRdh$BvpzHb_rvM=Gf_aReg)y<|sB52Sz9;OGyHAKRD{R(ohPX?2M$8A>djJR3mlBYvqZ>yH1+w7G#9p#6&<I18dppqRSY&c-K7q>k;rQo|Vfx(UZ<Jxi4;N+y6xSP@L5SKTKJ0Q<fxN_e`M6#_P|-2R_}CucMsqZ0tbrV;XPMZ9IUIVgYOvw%#0B_x7nDPt{+%aO8tQ0=gFW^B2M3&({tqwgbXXbB_N(VP%(@m()Uj1plv5*zT=I>nOqIDv{mz-D`}rGifq+cs=IpMGF*KDrf|VOL8yY!xdtl2W38#;3LVW&j<7cKv-^F1tSEr$fdQ`iO#tw(Aqhf0vc6akD#!!$A`Y$g%YtH6Y47WP_5*B4g|0{`gmhYxFr&E?BaAV(-1o+mI$0^!rgN&V|WU7rI-nx(H~0WuW^Dba}JJ(=wad4{VMwXu6&h9h8f$%9T4p*>$XP9xkKD@<<Uwu!RS{2BZsEGBij+rwPq9?F@Z%#Uk%6*n;IV$0W%0b8VsCywd730QF!bM<!avFAalb*+c^o88+hoady8<NgV_zL2{S|{=a0ORK1hKK3;s`IhR3Y`c`-&>wCOVEK{f-680SI5c#vAd`Y-aBf_i>Ia+2anCk)5o$(SmqW>-m^2#MxXjPA9ws^t&WU9F&7`x4n92V5Z`j6Sm@ti?-$3+HfHJofS{~21nR-&H2g7^1gWl8zkWI^fIH7MG?swl*;Q-aSdClJyX1`u0LI{3w#RjPr!m8`sY0b7`3f8?>51um51N<vgibQtmFrQr^o&>`#Ii;$LjotY!t@pgIDxA85EU<WeF1k|7{R-V~m?rgzO;la2Y6UpDGiAWyb&mkTRR4S@&2(mvu*VJw(L;9y=YaPLwhHD%hV^U9+C<<J$re?W~yinVEF^ht-zfaU-6zm(L+L<g*g=SC)u;2~+-|t^E9eyKYkKtj9yb-|Lu+ev*$8i+SB8ldPO{E0Y4!Vu`$^x|&*$Ny!c6ph@zIu?^r97$(*kUwfwp+q$4~X&eb`WkSl-zumzZtPkIf^t-+SfBged>4R(s}8a09)D7<X#uUOB>hFA6j0(&rKwRW$&)%OY!Am|JWF$6$g0eJm*>I@*!$A)(;W#pi^Z%>WNEHHK@=f+1cc$Rgg)ri#o}qWMik*@YY`h1mU!2x&)Q*RGOQcHHhmST+e+a!$mTsY}194hw&Isb%Fcq@Ly!ohXGWAbf-=X>6s(UM%tV$x9mJ-*0oE$awRSK+!6paQVPB<IY49fuDvYYB7oktGm2BeQu3}z($&23f--Xj*J5LMiGA$SZPG}X(#n^3t8#icU%QyI$>UZ$Rn^YaAJ+_(y37e#3n1u)!spWk|9L^$_Pv%=*vVIw7@@$5YO5FO+Jn$lHazi<qOJ2`G3WdveEF~jR>^2tK;JJMy=NQiZLHqWqjm={);My3<g7^fq{|bIS2PYYnKLuWbqa|A-4{4dW$J!8t`Y#Z5IkGuSYZ-OS8tWiunMTlj=?FcHmKE<#<fdmToYusrhY;Ewc4kx!t4{MZLU$h0L*Dj>ilT+@*5~k6orxkJHl2l!^I!E$Afq&FqCph)Hb6JyufQm3K5BadR^9fO$(E(Ghfa~h~V<JV7WcP1o#Esz_5=jc(cJ~VBRV;4o^U+C_Z3t87R}p+I_N}8JHpj6wQ!&!oSG~V%h9+iy7uEvaULvY=c|*rFr@D2<+gmyP`&*0!;u{KegN525fq7z{b$Vs9_qKjG@Cpcy0*|eN%3OIo8FJ6<WnK>x0RH*~-60`<Wh^sM@ND2eUmEBtk@(-8B)4zX{!kOWw~1h!UbY0l9{sZlfjE*adP@rY?Up`sL2CKtD_exJ%_nNZ&K~oO0S^S*{~hId}=n7FxdGOfiX`JRz!k$YGvvIcx^uFN$1KiLiB_>sHLTV@ZveBB_k2ZUhmV*G*B`-&IpOv0=67g{$JQ6wsdbN5D49Gkl1hzK)eWP-EhQnJ%*sCrK#+=vsYLQz&9*jVxaL=IK>>9YLHbP)p%6>92{`fIugpC6)FG0897-33P<%HU$GV!^pS8z5-~QTC;s)6HKUCQnyf)qULm~U)f6$C9d-@K2bB0>a*-X834As#GJaSoqbT;n3}aU#?&8JU^LV@O=Z-O*Fo|wk-*m;A}ENQd8LSnT=k=5dC7oS5H10Ecl$o7<daS#W*PcfMMFQttA7N+nG9hJ4Izl=?9d9Wi2CjJTQ57vt}#yk+nckhc6Fj%bTiwSwiqE^WTxcS^>$HQw~F^4P=vhp9>}W_!~)wgBeL)+;qKJ<yEk2e_K-k^DYrldB)(?dZ$ju~N-fR)xP<dt>J?OMX91#<Vfg|5sp3M&&la200z>K+?cuWLN^ZD8Y0eZ2oTxMLE95e#n}hKl4e}fD@3Y_>po}!v_Fgn`%v9lL{8c7A-cqbhBu@0L<Qblx8=tMO?N7=Z-!>b)4l1?2aUd`qLZOr=pJ-ZJrER;<Id1JJ1Luss(~Uuj9_OVPCr8--!r{!iRRO2Uv;EG#F3Nlmsa1xIgRl=HM>*h!jXHi%klkJmcn826<h&f&*#YNZgn)C`7ja`||ALa$&SVn9f>pE)&^`Lw6~QS6HZgRjjS-9QI`Rn5J{K@xak+KVIu=OcZW0^L{r4XXcQ5F8Rwf32ZAE`obZZHxY$SK?ntjY-C6)BY>}q^R6G})R2)Fgp7yTDG`_6WOyR{D9*npG#hO4y>HNGsm-E2?3Lq5&bwhC|ig1}lIjQ*I9=xl0Y&yWbGSvqwqrG;hRw=R!WEAoAUZQtPfpuFnhYG@MRuqI+TY3L%!<Iik?v?iLK&(Fs&zyeD0D+pr~_dtICH}vOkZ43t5$)4c}jvBiK@1t=ad?Jr_?E=8FPhx|SbhHbjse>dflHUAsJCSgrpsuF?&7H5wXI%!80<Ur(5~E#p&C6xZOmK$b{u}h!h&iV+{Y&g#MF0TqIzzt8OKb^J(B*T!;~}5?iw9Pk;2yP<JCRAKOBWw;D9>&exL1h2GFWZMYwGebsL(D_Bun%AQ(H(1L&T)YOQHwdaHjAYVW>U)tFU}isFl-1rNg%YH#*FWaw*uYS=?3t5EAw%r9^N8`z}8L>9;bF09Ul|C?ba%?uYFDkrHRTsCtOecOTBpXE3+sM2e7vKNJ8HdI-a>G+;8&SeL!cL$u^-Pe7ieMn%<mCXq_7sPmuLp>$+IK^AjV4@t(je6sxoDpHr1@qb<~q7Y9ohSV>jwH7ePV@TRErm=ph<4&$Wda0FZ;6GpWqo55m18t4N0T~wvb&WNXbUZGTLxUsBSrw24B3!c1N=ggdTB+-sm4a7zat^=_RvL6c98w@*7$C5X6ex6V4#ba<fwl4{)5cw2RMJs)RVKIl2nt|^V&kp}DzK7IJ8%Gqs)}L+lNsT)C^qo8cwCC+KsUQJ*ZlIBbOMSDC08l5mcXqh0714q1~mYP%jGwCUkuvJcF1d&5oyY>B7>n8G&U8oRmkJY)Xv{kXjP_2_S1G>_rk<Jv3`gwhM%Kl_8#^VzsPc}^!?7PxOk1*8O@K&bo5XH+y>=u_r3qae*eOGU$)?F*Bf_L@sES6HHTohY#8pVvP=44`hKsGO1b7gWz!;2v@LMZS0lJm*pnCdV&aMGR*O*nd|VzTW3Wlc^~vE#9kl0#`N`Y~DSwWD59V!$;X)`ZfUJYG)Q5>O6nXhtIkcuckUzp!lE2$}4VXV*>k$~dGmwr=c$IVE2{CxT4#)|iEA#V6Md_t!W;&ap$s4uo8EXOx>wmHHx9aj<V|RAtX?CtaHCA+_8F=GsQWay7D>mP^8_$F-bn~<=5SS3@T+;c~ipe)^#qu%`22*n*?GBETYUW23Fa$w>xdnrIRcA%W0RMs}#GzjC*`nJ20R{kKk%5hMIE-5}2d1hq+(2%tOWQVXTyFTbuW~=Fv~JZ&Nl7}@J;v(M{4NVG$M41mTlg+2Y=+K+VbnspuqcEbxOOb01bz0f5d98=l&A&0TZQ3RNKw(Ox}PlJ`fq&XByY7IyPM%dt5~(x-9d(Q6I7IKD~8=vgYtm7EFP*HscJ)l&qVu-`Q5&HLp;)ax-L*hzkg0mvrT&U)=o`R{f?RNjfj+2l)`)ymxuihWXl_AWWx?kwE+AHX$=P=gx&=;?rzX=Jt3qqm6ix;wRj-2ASDr&*;ASO`ny2|9HC#8`nMttG{+gU37gqe<yPqW4^J`oezVESyY6C+*EInv;H2ehnp#hh5xtN<`Tt+h<#A<dYF!2BXfah6iq#%)Wa5oF=?<G(%rCTYo3T=PP_bnjl1<VD_YfqxS|)_#gm4%9L+_fuB!agkXrmp=&jY;k@x3+C-F8SBptC9>zY{b!(!`E5n^Zjsh{Xg>Ymn4R3{!B5QynxqmY{t{2Zj@jzhZFX0;P3_eX2$rcEO{hieneEH0yfMziwqvTf7eG4YfYE=0I|Ylx!q7IM_m<`XteGky9xVB-siM9u6+yfYU2SlMI}Ex;6*M)1ENC*1|1^7I(KG!J2+}i6Q=?<k?U^F&=7B6T|b_S9)cdC(aDN$X^2XJfiYoRy?K|uWA$nzr0g;YL-Qgw=*0&cx!K4i!Aa$`!{)z{Z;@#KZ(L*(45&4kiSX4$~#tD{`yKx4C^BKHa+$`Dizz+C?<(2OT9S<pa1ydgC)5FXk=)z6${?n)GP138kfGMZG<KZ)iYu)G4Wqno?q=S^zk|}%)y-|804D27DQrOAXRrn5`$@rXURP`=jk|*EgD!}$_b5^d3y0g8ZG5Oy%u*n_?Xo~xBYUnmX0Ljh1@0vJs+UqF|I24r7}(c$Ye%{u89kbR3Z^#)o(8iDTMJ87!V_TbDz<Vy{diL;k~nX*a<WpL$gk053F))Y50QPLAXTpqu77sBIpDJ>*}}>P$gi`8??kb6prte44!F-{6uUyPLO{O;a=-p_UI(A4z*yK5<1kuP8c)3H7y|Z5)CU{j=nDuN-;3eEC}~T8CrW1F?(;E>OPSB=j1H|s9P5prs-`9@Q|BVqs1ctxNn$H4%{hJzb?AK!XYL?-@%z8-HJ9{XY58y2i}!A^YE)G9Lx@|+Y|UQvd}C^D=<($O|ZB-VQbV6cK|Q$V*?i%pc$)=Ge8THia8v3g9)NFW_Q{XEKEJ1T*gInyFN>`py3az@VFpn@rFetc0}?)KFKy|_#~`n^a~Y>G_y-PkfuK`2->UkiHaJ3*ff$86NE0);~yVyDiCtcZv6nEFSF?T%i@_G>Z-X#et&z+zBB0ukE;qiP({Yk<q3L3DdBT+8#-kL^PeX^Ql87i+kYoKwZY>x)Y|~HH(ZFSE4|ip=v<2sj0Ok7VKQETX0Z3Ci)s>DvsX<)v$<PJ1$Iu&8Wlo2Wwg?Gd_HnqhLg=f|9*w$QVZ@YqZV|W^h*zcwC+0y1Nfu%-!o7wpN_*>gE4`65G9CM(6{#7jW!-@TTQ#HqBi`=9RyKqaOb!MeACnSb+ZhIdWY$+5a%<ZXe%4^qmIjMdi1B8)9M$vIo<M+Y!C=!53s!bMf^^IBpdze?+9EGIxU)^)BO0Y)mS0?8+UqWr|3^+50^fvgDz1T4Rr<jzfQ04bQlxSBrB6z*Ka`H(9NZd$l_ljQQm0r82k{N^lW@V9^pP3-vGDd9dJ}xp(ofAn;Ao7U->btQ*6-%{XQ@)wQeW}+&if^k(GKgZT*?xMNe@i-ZEQD%R31dWAFKwzDBypr)^5o?VHwv{~qnBiD6KweuA90W4`)0t)q@RPd2hWS%GX|6MesTX_D`IPdPbz<1pjyak`%4YT5J3ihX7WAZU0AXEUQ29trJW%>zOyAj=bJ+FfBU={DQ|q^S)VDEO2oJaR?g%yD&aO~o5lIlp2JT2jr5dtLj7FWo=T3vA7DGeH1PL7Xb#JA&bq_(_N@rNHbBqoIMrtp||F>*ABnTC1#EW1N<eyj*YE#cxstzT1bnkd8>Fvrlr8b%5Ybp0%?lRlYEESO13=aH)3_T2x2KIMg>Zdmx7#ci2f5FJY5!>Ibt?9cPjC{*d>mNu|a9DFDGMhS%so_MB6S?O)uM#`v9Uzs0n}Mt$v_A3`S6LsX5zQXXar%RbCPjB5-oOJNv~&5HS^Qw}?B{4sb*V|kWO?G&n>wWwVhFpG4_a`5~gHzz4h{3%?28Dn+N(;!j5nAEPR=I+H5T*C$^*Xe8n7<=dhld$oG0$aoK6oac#fTKOPH7uVux&^mtH1!-;kWhg7k@FfZ?sE<=R~`GWJ%gF^hbj>Dxk~>7^AZB(tIF=XOz9*;o|-hG%!W_~Dsy#*L_%iPOAr+uEKv>K;E>NYIYS)?78UJr7-*=r6{Tl&Lt`Uro7^1jIy4_p{cwFs38n^nOiMd!1Hh2l42{bg88puFkuKyU`{4JPkC_Va&|rMK;+ZUoCyiXSWEsre**!&O+_)-K?H|oJ+5YVio=F{VcqVn+$j_Mu%~__sAfo&{qZJ<>pVZ`E)@%|8hoPp#ZAP+dKo77GNl9?|E6@bz2@Ip?-rH=`MlJH$NUcnVphg2wq0LAI!jhe^sTVrDN&nUU>+Fk#^qq<0mWOtgAk5v<q!h*Qw%=QC{dG(YT~C75ULp&<5g!%f2V{&T_64b^e)1Wl&~NPKM}14O#ST)+cSB=V#-SnJ!3Zgtc+4tKakvi@jYiWrs`#Nvkot7VXrycE+AbMVRih#G3**yqt_g;9Pj8~-maRmeyGOrlL~!U3>V=|%fYWYlHC<%pmyO-nTw&q7uZ1&Q1%g}+Mto!+iHSvc@sz-!XVqrx($_x+?(|DA+A5)V4y3e55zjAyXY0_VDdOGNjzqWC9^Jh)Pc(W5IBrqYJdtXpUHRCqt#Cd;_{7H1!NxA7UiDB%Io#o*bVihZ3akm?%r1TnFib|)sYo>Uv8}nx=%MK$%J~dG-G}vxV;!)Mq8yNcPcc{Mi54S*6%He}_hB{SBgT-M@L2VgF!rtx7$$IqVoI5`6?o8)qM4R^i2DnfKRf$R0E)&sM|BIr<{)`ZoTO@6m7<Kw3r)<z2GNAFK{1~Dtc2PBXkqGuC%OywV4ooEJi5Pz*viPEj+t%ki%`;#Q^|L{X9NWiAoUe5RdK5Q)1yJpyKNZ+ripCv;R$DSpLlE*;u-gEgtPKz(r2(1;sZ7iKBtqF7@bemR^oB4#I%=?Jp;cZ-}Z?Rb)!a9>%#qMV$!XS$L!NbM|0F$mji=v&=P~)uX7V{aJBM4=;zCsjE={#1At9vW6`L8E@$177j=!$cdU$(0EeVDOHX`@#i1*7)c4y7X>VTZNn5DtBo$eM&W|7J>7a~Z_frNBUx2YmB&%I@-oWNtRdavv#i&$kejb3CxEGcP7@IlC1<uXp9^`eDmTjw(t{&b>%}tPee}R90Qv?QW?U;RW37-=8LY%><K=`u|k3@!Nx#v%x`e!N9DzFsZV@nnEQ7qqoHp5y~ki*A_*lmeO&B|!0fc-y^7Zh&EBLic%N6o6G1=?GIX~3okF`cjL$b10aR0l$8H!(B>Tot`pa7ry`Z3bg~vjSN1-&!i_IJ((bdO7LCtFxQYphm6drq!KZrVjZFvg%9gsgE{Sx!xbAc(%@fH#t>#<iCG?D4oNMUa=(jbc?y;Js}aE(>^{%U-;xnSF&UsdiaO&?4mf*VBv6kxJ|xp@G+8|W;=m1`(L$3o1V3wXu*(Wg0aLB2?&+@`RsJEA+f@mZWAc@CB7-ujF45(ERe#}>0CaztPe${a-dD%$V9q=oe^{Y$w4W_Ku$Xp!BVXFYJ~y0m4mc%RRjV+VhDEp=+Ylbrx+2R?C8mAyef>)dZ2Phe?ZwFk=!UR)3Y0W9OCE`h5Dn(^xdXE_#1bCW$6!dU#2V*iy%nf4C>Q29jyF+P-QU9MNn|>{HT2!L?yNaucwI~C8$e;?t9@QVv4Lq1yRw+8~>WmLwt5R^SLtIg10`iONJ6Hp!mK}YS2Hurv$<jkTJQBijB<XJ8i5TdkFUlPaHF%h4s^zre=a!(LGGrYE9i##VpP@?ZPw-8SUyv^3^spO@vetTY$t!7ceu~nTR@DdV>%8Bu(<v8@c;b%9bL80j`*Koj`HwN1w{zYJ;peWrGS=Z?K4P#ADxZK*&GO3Asp%CTK1615gJ6)>3#P;3VRC-(&8{DFi?Re7~L&5I&b!-WFg_f5)vP6e8wc0`cO%2n0CPg-=Ocjum9NSA0o=#r|5se#VFs9_@Qtv1Zv3wyri0ehR!t7z8|4j^x5K!I#m~xo+m00LVXm5#f_8O5}|r$YP4*>!x(t*NnxSg?DeLkPyiVsGzET*UCjUEC;looN+|udiqmQQDE?+Uzic$;X|&1T<>`nN|C@8T}a4I7TzVIC!*s8j61s8TC*MYXf8rn7&;Y{T1_3qlrmmX_F&@0lSTEE%`;%j=M<5XcXW^Zxza<^6$Ov*=xGhUiqoD6vp1qIA+(W;GG!iqW1v7N+%9&=09e3ZZtK@hry%9TB-#Mc2FN)mSmzq;(-`uD!0M!}MTj(epZ73_Qg1<rTJ|``_ZkTf{=80hPuR?LF!CO^L3udLtQZ%6bYEPi+aft+^(%X;2^#rP0yaULS-%z@A>Z&U40_c`Ps`Taj(bAVqSJ%dDE3HEzLom=(tt0va?@ATK3M;@sTm~y35V6thjJ!hbW|Fc@)Wp3>dQ-X#^Bb0u>k`!18&;<LbF9j_WE%72M#*l22<1d&X~NF%Efd2jf`~W1AZ*PtGe*nexTGk2;3Z<*+tE@66IWZE5O60glBNn#~?LUq9EFT-nRwX<Jl0hTVYZbvNy>7wr;tRou%*Tsn60&nrv#2@OE>78i#Bmz`#1n+1~@?yRxybi8UOO92fUsVRn^^7B$9=s;ftsk^&?7fZ_ftm1<BY;+ZLb%N-joJnmhzxexHby(>P%Afg#Fb+fGr@$Mi3iG7v#U;A1L<(l-FbsesL>d)tG>!*nyUBf?RITlKHTeT*{00N&k77)DMUIU@GIT{v4_YxWn*+nP^o%>w{XYdiyMGG17b#}B!JZc1WN<d67Pik_2taeH;$Xci7r_4D6kJ5`8_Hvz0;q_y0k7)<_pbXA=>hwD!Qq!DBO+C5ny{p&N5T4>N%*J@-DE{qKg)$3o0Kl*fCNLaR*AEXc_u#0e_U#E@7_=02>CZt3K%Iye{7Q)c+9P};hpaUzARA_J+&@Jr=$yrKlT6%ic;&yY!NoU*7t@}3NCkVm1|J9zO%`0`zd>_z7#o2sVDq&q6HgET|9{c#mK;}XuU|8&F%SY&7EfOC@}>6)jx}#}`EG!M9=@PtjRJgC%4L&H0bh+2D*Qo#ujS5!0Bs4Q)O*nS>P?g$4{~}eZv;=SxiYOVY$IBFu+9T)$t%V@6cEG?2mLY3yKbxSFy~ls3IS1i;LM@s+YN>hmV}vFDi(NA7<q=DC`)4TVEY@SnpN-B|D5TNb!m~r%i;*Br&rC|t8R6med(inUHgc=r!8|~D88btxGigm6gQ|?S?-IOu{ou_*=qe@-+j{p=!am6B7YK!aZy+UYV`aix8=*4-cG+f32!1^$O{O4k}N;q(4$%LYg8w-j!@hlcF3yh#hSHDqn{}-=unIq&^vojy6+;#?)gtm0IzajkI7E&>PZ=6xwAl@R@LT{de=b_uw}2>;A|fS2d7A4uG3<|TW;jX{l2jXIsa`>rWw?BF_0OTq>s{aV(;7d=F^-}zhyNuN%RQB68r|JIYy~`@Qz;?cCtd5Ngo|$kJUt}(5w0qHd&1lta+pAe^AZBS4}*M2XUD!8%Ge_DHb;%Dq2EJ5U_<~!k^k&yl?c0b#*W!Kq5WCXDNGDiYWH+#NEuy#V)$o0Z`W#Y&{^?haWEO<_a0CSIJ=1k(g^Eg-OM=g>mFKZq7)8?U4!Lfic9}GU`7Wp!^?gpiy!&ARjMbK%Gy&fY4^Xz9+m(&aEgL+n2>50TeQ><A?f_LrgW{8^^R6wcBmJ_e_lJxNCtZr>`(9L7)hB+!et{crAFPgQW#3AF{es*>QV(Zo-RqoVyX7%ixZ6p?h@9ig*#reNIYJ0gTp?R-8e<HVZ0-p2SJm1Ml8eNs|K4y--=@98YPT#6iwsWsY9RDW4(Rc+_ow`-Mo(n?4=-biv)~G;_|<Y|6=<guZETR5*e4b(M}F;uN8xyr`NvYTD}gAlAEP&K#S0M1NN1gB4Jpev)ft@l;Y<&*_KDgR1o@*O+>H>u>{VE={vF;Bi2B$Ojpf;qtjnzVXI&_A04D^9_Fh4TVq$!kQWY&E4<KjtauRjCLn8c`#aq@t9Pc;%6I0*ddoyjy|K;<#bxYUetnA7=o)2ymBsF8`aJ?(gKZUa6pFC%H>9Wo49<Z6|yq&Wu}Aqz$ZGGO4JK+K*eZutfuo3kixHi*lRg6RHo4^K#-Tay%nT;Tcnm0mS-SRC8(SPt9&yR^of{AHHfW;*XXYexHx$_hKyx@j+^GzT!6}ij-mP&VyaA=w}?cOTOpy?iaa<OnriK#tv!Pkejj?aX5YOoMOJelw8`?OqG+54e$DeU?6L9g*>NxbR_Hx{#8ceqbQu=y^VYehOid=m&<zFfB)?IfPk%?9K#l_wqY3HLO$;Av$==d*G<Z3ivIZGZw0z0R3|lUnKP;u)b?Oy_VDmob#Vw$U4*`2>Qn7t0_=nr4_N4r`k!bwOj#SPsdkRfvYeYf`pGoFGZ%B7X3Pi|8rOH#0s)W<0pM2eu23;5mtg1+VSyDFx!41C36j9w<F+biw!BQk7l8osJUE*%YEiR?)26ym~hqaD_B{dD6G&f%DJ5X!TN=#~8^@=Qev{ylVAU)kBD=m3Q5gTuw{t(API3G{KGuQ<kr?8G|u0oICceEm<@PgxMbafhr-C+#7uXGp$Eo@Ct>kVUmK*N&offYs3#v9;e;Tdn$Hko*|BAFOW?cqY|TFH*&Rb;Fj37nTH#o2@DBd&OrmzOZ)pZYC?t4-cVkZ$L|1#5{t_}}`;OIwsjwgOepa{oE1b94|J(!v`gQNMOu<}Q0zmPx$a!0YK_oa6IVio8kpj&~*X3ic+u)rwcmjo6Ox{^lxzIG%|s8^4;cd_(Sq`a{8pxL2OOa65eEPI5vcsc`b4CDZL3+ZP&`mLOQ0U4#tPc1BTr&q8;E6k*a>@x-K}{r%mV$}*`L>})y(G0Zn@6N1-~NxDM;-g5;2RuZ&Il_^>b1L9R}$;cgBxe;>3d^(9Sqh%aMm6>CP2Eh~_=I|e`HgE8UJJh{FC>W6`Q)|1;-p@#d%*de!KA;?kZ-@*RP`yPBWwO7<-Aa0Uf%tAsje3Z24Z0$#&A#a(5Flp<vOC*2RQysecMUbWoh#By<zYVJ@7XC!BnsVd4%cfSQBGA7{*Skj7Ao+({V*K<@ebWo86KjdMkN1nzw8j5NC?Wu!92AoIj`r>AZ8C-#cV4}_eJFkyC(`Npy<{0m<Oio6S&N?^>M9Lg*mQCLbx;_a(EZ0CA2SK;WHtG5|VO}V$Ho0gIkjZBw{8#CiC4T6Mn-`Ys=Yeyv>TqvjbHVX)XGw$;W-jp?&j72*V_HTV|O<_h$>YX|5zqjcI10k;AlD*N_}rbI3Gkfg{=c>~TB0#!3!qHIB(~a9XcL(C!G-NDvG`;ByyI4_?IFU>_04->X9i7pf<0M8bF3();~JF>!h~(7Cu|F9$9%0!_&3OsFZy`O*XP>LfjrQ0UC~#eG>UujydLggH7kH-NA*FnB-I<(t#K3C`gu9q>ImD7NrG)ZG#=Got%sp6r&m>d_3c^k7;0bfT2^N;&`Kav#)oO#YieVG)nYY`9-`1eVD<Vu<V8n4;&DT46>k($o!wq*mb(35?E}5D*(z??6B}u#4@3vMSZ1T&p_Yv^*?Nr>$DQL=XEJ9%y{#zziU36Zs*iE)J8*of^ID#2N@_o;a~QG#QhU*!?aWaL_DuyNDC;TS)Fsg97prDFV<cg6%0I<iL25Fw=h}jm?p<h#w<L9a#%7o2xS6I%j>vT}N_8chAF|L4>Sr1e%`lM?Srn8PE#@IjL4kYF-DkQ+XqSB;^Quphgg)DIjfMrrrNdqXcB%$~PD^uGKAdKWO?w101mVPG3om86g|uz)-n>G}e>0#z(f-16}uYLH@y1u>#26TaBrHQ?Lv}zc&NWW)4$(Y^>-IlFwlw>dz~~QN-D3`l6X%byXdcMN9xVWyezPB#Ms?bgQm=*!qB;vjMD8^%dx;duB}6T47wL0VI~AL;HuYsPV8#FAs@$HlJI?L@<A#2|1LV7{q8Qd+N~~nvP|_21(d7uSm&f#+s89Z*2xW4q0*nTX2L(yY{%>(7-Nb66XVrDSQA-mduzcs4f{vJi{xT^1j`gnkcN<qtWI8cyPWc&AT8NKe*g5TR&vPf&)TJDVKsct1a7??omwJ?bOuY&0MRrR^`1VP=3<pH~6X0+awv+KYGVY*AymGqKKmYn1C4l^`TXtqw{8&!MQ5ByeJF9V0dDxKQG)p1-RADi|xSFuP{1yV8tqcJ+;>a=tDfBlUO{Ut~C4SDk%}YCAKG%VF%n;MYaWFrR{ef9FcD5D^DG3!`M@pRX<IF^IMB4RJHI-;gf+r6AU>Uj_AxTjkONR{zwandhh6>%t&iT>hsMpFpkF*faHgCo5l&VES$vnHT(ycyHt-?`4l%2WMdOj^CPBFfj;9G%?kaCTpk6MN|4}-CuD)br;c*0-3fG=HH8`P{Mxg}U<F0xkPTTPmsiYXSLGFlQ!|SNd#nFX>)wXNv(UA6x3)-Y)cT==n-^`{=L*33;%sTsn<>O<j0J)uJU*)tQP%}7YWIB+k+{QzULluNg17VnTe0eIVMF<{mW>k}7gib0#Y-)O#o>){(w#+V@%S;_h^SM-yfpfb`Q>YuwJPY_$L?UoLM{g7$_aU)?X7svc2jvh)9l4#DIw!2dFMY6zi+@hU+{3vySCD-$eQB7x-l#ulu$8vFY_vow)7Px6SJS*B*8ptp#pcxJ8J0g_&B-on;vfBSX1kE*fj8RGLc~dcWzppRH4zRU<qz{Gv@WiZ*{|{r$k)wpMp;nMs$Z7y&JW#lC|mj#0^Bf(1AG&npXSvr~&y9Fg`3%%A+9ZxiH<8`^qe(7S~Rw(mz#sJDhC>)@}fzpEi?6M@<@S*&PEkqA<$*`b8Ji@J&qdSK?-Ev<QboWx$`dKoN9Wb4Wx3f8ctd<TM&}L<FD|D|<P)P<$aYiUTkob~Qp4XUS~w)g?P3Go|Ba5l)K_9FSRk6cELVeXwxn%bj5>rq-jQ=56Aiv4XxPp=Ua6{e`e9E{S$qQXU$LIPKr8%!KyPT~g;xT`!qpn;#&RaDGkOf)khqqSe4Qmlu`~IxrU%rif+?4naO=<-aj)l~K<lGAM0g-nDWIzcC|?koR#_9OVjx^4<BBUX-d_SXCPVsWo2ucKwGiZi&^73o&?a#z&mVV|C0sd&d|d_m7N4Q_$<4hgT#Nu%><P0;WDq_Kca@(64A!?=nLg{k}agA}MTJxLqoK4cwC}AfcNEGSJY)mVqu1)&c5hM3qWP<mrBqYpC{oi1mGRnoFqd5lk~vKclpnL@YPz=~C!v)U-Cl8jXvjE>Frne-7cWx-+psD}b<LF$^Ux5}I|banwI7<v)Qk{_X321Z~g_p|0p~Nwa$)Y)n_hMA!`n+E%H}+%OQa_p@<F5=VH3d${>sECNoPx&U~zaBcwhbQgRa>OJNG**@KXJA*SMLQYggu~~&SlhtizFp(z~hi%mRH<S#@@%u!GJ~_{+bskFhT?%<8-*ZK-OKC$&x*7WjB1nx}`QT~j(IELq+ttV8VG3@XJD_>oo&3%e#|u`>B?sXW5zf4j<!LErYHJ+GryYU4H7#G+`wPDA&*a!Gk@tiwzS8H@UOKe<7Wrbk=Efi?gl_VM035P>!RwZ^f}dN6^LOAHWOb6c%i}h7CkEXo<VH@^qqU_yqtP`#H<wiHz}5QL^AgPYj&_AwrnHk!XJHBl&Ax<T^(SVCRV)#x4Qt@9fN8`)Sh2HIvI6Id0Zw2X$ki+(A8z8DUkUfBaP&~WO(;zlM2&BZu%HtL4E(8=_$E)Rs-qv1l+BK+yw0bvVN#SEv|JYjmnFH`k=v0r$jKsu1vuw-+cwASxIv6T04Ye73|2y`RK5q8Wx+o1`^|D7$j^abo&%cEv~f~DQucGqpzBSx%yj$(IwOf%r^%NG%tzVgHM$~1xAzmD{N~4^Prg3yT$}OWTgnWmPhen1k;G{2`&f&b1F8N3Df2&`Eu7M1wc*{1P0WGb<kv)_nVv#u#IXAJlqEN4)!xr&!Q+J{BJ#5#m=5hQIRWHNwIsh*aWj`#eJalOoqNy;GB431{`_!jQ5GY()OHK_RJ<*2lhWY@%O!9p6ua^~C^foQ*C0gEh)<<rC!IBu+L3N3XB78)Zzu3e`ED}17u~6DP$WUQZFwFh<k<`v+?v3Tvilt-uSVWEm0H*6>VzDT(($>|RE6eGNo&0u(~~}6%&4B(c9M^XO!-NVpueF~Ik{mUj+^b;+_(x@0bh+~OaJ1u{Hl?E$10Ex3r1unw3x?3A)-K*cG(en@p7`UJXPfClp;um1;w?N4lGoR7+j0+(-1#C?V16;B1FiQz_ikU0;*<jL|o{t{Cs!jPl~qtubrlzr-!CePo+ZQyEyapXW##yd-eDvQ1(dEwn*-W%opCP*NROD(2kCQ`l_(>=Bi$udJO^x$F4be0^1a_r1P##z>Bxq9HpO2M;GEXr9cfj0yt&0974@=+<_YF()n3#{(uDhiDG7hNMr{tLXQdIO5ZN@jkj2tgTJ2UeOhMI^-i;cL)jEaxK`bz`hNzr28W_#{m#TKhYN3VcQ4~otT5P|owfLIbC`v@b~`J8KUe1cE<fwX(5Xsw0^{v*Z3>y1(!*~nHF3uaB{qMl&r`(b{0`cki^1z8X>1UHqCC#92UEjlF<L5H73BXDCY9ZR&sKOkm?0SY;0n@QZ8we|2r{rdH-p8Fw})WbJ%1KFMAU`(3&a9PkPM_?Yv1MdPMS&O&E)ER(TRRmBcnGDybtCtz==~y3DK$+0H#6@+}5;&ylHz+addb3zy>8j5n9BHu(ryzC3yeCt;_jYR|(xFIl}znp~>GbBwC7aLNLM8l8l9F@n|AQ_9HwuD#K(kHq>36)c&s_zB>0?;xD3hibj6Q|FT}{o&JST|7he{-pIxRs~0Vv4F_@r%nO*IZH6#csYlN}uupopR$&5^0?f8k^+heSc9zN6fY>k*Ui2s?m$^6lH&j8>{V=~klx*K{0PKP`6gw@ug0@CkuQ4b9(bpy4f(xo&4~kbXLx5_%&k>PQk&soKo{-Wn_2`X!khCo>Fn9C?rsCxz^@Gg9KWrt$Sqd_TK--JJo71s>9zbD~a^WjL<^-7-9TC}}aL#k6Qr6<ck&M(gQ2W+#quc!L(y~3u1+y&#@i|pJPn#Wp>FK0Xs82qZa#9Kk^igqeu>&!Yjtj(RvDulIGZ3qsSb4=m2c{)*;zNafw<vg*V^exm^d9IV^hx{Nm%NtIQ^njI3UxIIDXQYIuv}MM$9o07IgBmyB-1_LYSbh77#;D!;V4=^GcX28*=%X%Bs4S!Of@2#zWL?_(HptOR~KPmq%pu4jAWs<g#Q9Bug|H#QH!@5X9$b}pC|M&@l3VEz}5Z5{B%F*Z&Ms_Q~?Wer2_~IY_2Xdv>2fsZ+w9_Z{BKI&PEPj4#Fc{gXPWOj&xbO8C;<8`4xBph;&CyffxAoQOjT`P}E_^!5#C=WO{XvO`x{w5lHsh=vP~!DubvkJJaK`Dlp&Ao>rkZDByauMQf038Xkny)e6cP2#DMOLQt2FI4z*gS`<rp!<P#*H=(m_3E4Q7M>m|$=2K~X^T9`Ip+-G*3jL+mK-b*L-1i@fLjfT5m+o#>rUbVYnx~hJLd&P^z%p5{lX&*Rg9b0+R*g_jLvi29rX9HjF!Nh~4{BXEAvEh-g8hB3Ukk0=_MtV(m$fKGi=&tno1f1PGnJVsPgR(Xq#hLdA5-W`dWdj`2%4mmQSXjwXwmDGhO23lA{+br$IURF3MR<siODuToHEwx?4kjM|Kj`>qz~6e`_JP7A4ED@;&Ns^Mm2IkY-7lOTvjbf{s#Ie5J$9C)U9M!@2h>Q3_em_&G%{t2#m#&tlAnV)z;mk6x<_x#4{2Ct)2Db|Nf9GqVawv<W&J{y^eyOV1)}>Dl8XE?<piSUKlA2Q*!*ZVsoH)Hw}Dc|C7EK)&wRF#NN}d1muJeYSD9)(^g@j@hAf4^2o029(XXKK#ssfPx&y<!#A#h6x8nkYFtrPTwU9f?*1x(AXZ_}lXZ!ct4EP%+H0RrTf+WIy;boXm3|)VK)x6`H3>k0u;cVotem)zZddXG(d%%%llLu@cyh00;B-KjPsB4JI97%`dZ8W2*O86EG%u=}oD5HHCKfB~(vc|a=gsrbZtQKySD%IsEvY{7z?oJ%s&S~vVu}Wp`{<p{OH855LE<R`^o4Kztx4bE3wW(z^vmXfV~B>ZW|GDp6Jv^(w<aOS%?zQsjJc}@;Tk1_HXE%4I<C{+$!?CHffCz9@|w)A&NRMr{XVi2Hsb9s;3m7$5X-t6t*sUQh&Y>rMfA~$cZoHJ8lNo0!Labn1QtJ#>N<6GNyt=SaxaU$lJ<h_GpVIw*tNUJU5?xCGuYjhs8z|18m7dE#X8<Rg9owqcvPVs?Qpb~&l570)bBUQoQtabuj$}250to#S7$^?(fv`)K=35&!YN=5lnGR1g-ZmqEBnf&fih6@mX)vDMSiOKW$jgi4GhnDAs*k?+`hOG*e1ty=ms4)I#$7W*}LX<no(_Bi2>iGE8&lBkgFG0pIQ3N`9#<DAk?L~s+><o-qDza(NCf*)!JS&YKNAkMRfQ^Sy+{mJ!(?zEvQhU&-^%y0967q7esTewc-|Pwx|NVwC+@rmrl;PaeX}=b#|M;s$(&Nu?#6vX)u1Zo_5K;t>US9t8;c(=-u%KKOf~cL;@@5vnu3r59k`+;0A#*OVxyvPJZOcHEcl)&7dwx94LO~Qy7QihUKl`*<>$4&HK7j6UfkY=yVDOjB!i?MV#tX-Fi+Zvq(K+6~u}t*aM=!O~I;{VB714f=sJ;uA0?$j1(_|r9E<<Omicu3!-RC5y0=T%nn2VF{JgQ2Sy-@#Mr{{FKbdC-OeQ$Pqv!@mgIl=KrI<v8;+QN*(!3xHYSuThlW*xwUupbNXd+d=daDwWt@@IGwHG~mB1tZakcpXO<gh9&QLP;-ry<>GpPn#UrNzQ1Lh(j7_2?eH2f?9rO?7Ivn<>tpOLB#+L1&861|$C71zRME0=U}rJZa{z5T+wBkGNb4ZUT4DK=<1OJjK@XQf#4+N0bgYc-L(WF7r@EhhN2=@W)iWls9SRVX-_Ek$n{T>8jKNwgY_nErC^x!ygobEGej@HGPCc^3F3X&}Qe3iy4c^Vs4*-r!6t&Z>14po@`6O5-;=&?~xh<mHNluW)V`68FOk37k%F;LWg6hrxW~_|Ry30MO|!-LgX+X*)2<m&hT%i!747a|t2j?gK?RtU~{E;}OFfg6%c8M)V5*T(RDGqEl3CP?krpVvR>6)`<8ct~w8qjp|=XBZ7DSacGX0unnau%9q9ar1`l4B8WP#m0~uJrjg+SijQb4l&ojS5BcT=_@-FdCq8Uh8b}y*r%9<}M&JPD2JFje;9+DG^<?U)!VmSL)%t@UKWQ^>{^Gye+Y2eHh)lW-QovM5Zh>f<w?u<nA-e#H!_Z*gj;4uhA$pU~$F{((>Q(B6#UdfOUCulaZZ9MDW__9`;96CN0q2Lu-&`$3@G9d~QKPTFT!^3+#fLu+Q_L+6YaRz<2ZFgs2`Ah}q4$Bu`-+&n7TVM88^5U_M`*I^CQ=9td~L>S+bUjz+jeE~{Xi8viVScF(9lE9o`^m{6&E5G=CNX_7CF?E1w15~&H~{(N|Y$Q>yJB@Z3pRUTqY*jC7YA9G9>S(-2y-=pl@~zaVhjIEX8W5$G?6+lJTb>7(wFnQ@dT8E8k9pIqgf}2?M<e_*s)iiLk9q1yL0yg8r>ChEKfh_$`DfsP>XMb-V&If0|tSB(H`s^()LllcrQMba!62bMErOG%yxKG`&^4=p0xfJA`TabkuN4uQ{@~^Y2bfdE+xwE2ue*sMQ1yAu=<1cmFPN&>;R2<8oHw>_dBT=%T2%lH5<9t*Gj4Sd8B<{Uyk%DdJ_t_Q{>Knua~<GMrGtH5(CtyatmaJB8;U(~)?}lu)fN$Y%33cmhS|;Q$yf01&<s_T}z7lPyh!7CV^!k9a$=gVmsWv;kELMkUIfroEYq)M_@Lak}r04%5*_4dM{s&NvOpa$UB$X1s(i^umk32~aj0+eEq-mu+d$XQBE>+B=aM|Kw)6#95~ZE&KHQxy~LjzA(wqF^x7!y#r?Kl{J!PS$bI#R-~+W0Kp;%N<Ch*>j0>-o5O*t^+;#d5MOMr{F0P?Vw{T&<yI^DW+v!wXEL=8#G#YiLtf))hl|6iZ-UuDY$E9zUg`4~7w%A!e*Z*<Z^r}jw}(*?&&SG}yVcKmuQt<^A~!O60`_YK#Tn5;b%*P3i<;u?UkC{64FH}em(q@v^5AQiws`jDX6;hu7qcKJ2s<30&F#}tSar=O^-;Jm7kV1(drfsS9az#%^{mPW@uQ4-HcKYhhem5YA9_Y>j>q-ZG-`P*Pye8n|EEw60|%});y$zN!}W?XZc|Jl-8=3?Mm||<$eYa01IGz#Ffjv7X!8U`Oi#B5mN!5@(H8y9Bc(O%0QLCTn}N&=TGSBEDg)vE@k6aF{lv-!>JEks&)QT9Jp9#zEn85KlCz3=yp;uA;Gfv!XgOa%O+09Lt7UIcYBE`)2%-SXvEDlj;^O6MKVyg+F&FxhuUN1JG?5-MkEGB?uPZrs=|JQ>F_QBX(;FR#qBGLXsLhpN&p%Xn?570T9)s@`%IiSgS^&IR`N&_+^3hIO4%=0e_}ZseIN=<FJ1p?T4%pe-#sZ#$vccMEu&k~Y$_0;|SVr8;XRKFl{xQDY6KdiyZEz7ltM~fBD*Rjnb51I&#WZ1KrD!zelVFQqDwvAf(`IqN8cH_0_FVgIQ;6+0a<#cNb_kf{)Z69|JR+4?o_o3C`gqeQAS*Ra*&sqM!I3ach;qJn!IC{ktC-cCJ@=lob$f4HL%&){mQ6WTA$ATDtjJnpRvsLbdvn-fru5Aq-fS-`f?b{4WJBX2mCB;Rqx(BPAwY@jed3gZ5p74vFkMoE)iJu0?5l3)R?1cIF+z*6(SgScKIL{HrALX#<BFC6gO`(81HvB+gYYqisLkK}rg`_{j-s!*d<*(`<0bneH-xoSVZ4BaFg_T!jtxM8MQXMShNyD+uoK{p_jPE#ISKMbL39-_$<#w0yeZ6TrFbLJIIa?hif~VrZ0J=|Nq2qtR0V5pEp*F8>f*CQVlj#ZnU9~@d(qdLf!jd(mV8RlWb{puo`f$eyO)sSOSC|8!=`aG3|`gBV^VTjp4A75sV)HHmX5>_$NU%*Z+>wTOZ8$9i!hl(PmC-2L!wR4ESO+W@l&Gbm-_403m!HI8^rAtL0vYwNBeMe;8ufiSA<mJ^9=8GB>yr%wNmoKUoc+t)OiULWofs3=NexN`N%L&F?Bl&ATn--eX`q2Mo>tR9hTZdZu9y&!oo#@e>=n5_D(k>!5*TRFq=x-xM5KOm#rhXn3^V4;*5;ImZ}jfW!!z_h#Wu&UPlLfw#jL9^fygbAc2cnV(AHwjN|pu)8G<nOomSmXt7snI=8WkR{u7|qMwD|mghbfCI(|}n#}4d^z1V_9^qZV7Yt^WY6?*1HRC3E7@W~L69evv3zP;0CG$}FyNqrXZbz^GFM(OR*oS<McT9Ut3VS1=A4vhE4Q=T~=;Mv-mOy7zr}J)OYS#7y5NPOT&=M!6D}_e_MCHp%U2Rze-<)!c-Dv3eh~xzr1J)Y9zdHUg+3$Np>QNcOfrzdfZ>rCZI2aU?3m-PdCVJ@TUgYJg{LfaujfU>-T-d1VNa_)U(QL`(2EpP^R#DM3^Hy+$n(jse38NMO4CLCNOkI~A-PYo6qrMoDbRZFiE;Og8&mx%h%(4FRNw9H67ol#<Je(asrLdLv3JxW^6!gpce^JBdU2GbB`vkP&A#Q03^2Ptnq#}~&B*{6nqA{83(jE5Pfx2b4{eIeH&m18*{&_11n$H685l7RnZ^UT)n0-tEj(1TiGpFkGdNQ5GSxPR8WEuNFzd<kR5<I^^e+i9}kE}0oD|tXY=&FxV*TOOMR_aaY=*9Yj6SCW8yb-y|$i~jkYTAbLL2tsRze)`X7K02B{4T;|$yIlnn&Wzg?Wc_d9xR$GW_j7+flf6<Kw0T`nTmJYIfSnZmh?zf!G|-EKYofQ!jYj3d5mnGm<JSeLM%F{)v}O$CKM{~8LiW^18-eU?H5}8K&xAP96$+Oi;I{a)?4)b%Sa&aQBT48@R2;WGSo4KRVKYBaSX}O%Q-d`v44#qo`(txB;+pu)Z34Qt-#>HanY!QWmUkM>g0}!Jj)=+dqU<K8a>d`?)>J#|9>|EL{;A7mOI8M1xDe{IsZFD$cswcpxl7-77*HR7KuT@gN=2+xRa?RtOgU7@M|=D!tPT-BX3K#U>Ok34EWAWpnWWB$`O%{iXhS*qI~Sv;{mwq2v$^=T^+9m<C4Ha*IQb6^qvPb-o?j14bk5yV;xIEH}_w_MDF9g>&!hSl6s8#%)}lN@4C%20+D?d0>_J}3|P>DUZ`}OrE6@_Fg|qxu4+XJ>gZ&S1ei02fR1bF_;Zbf#yC$X>BnULNyGO!_=0{k$8L!hYxD=EQw&IeLKsLP%mp!XP8(hHFcJ{!8)^&fJoczEmueOj1eiU%+R%420){cCGFV>KyNmTN06_dPrXxiXKm?vS%rNZ|-79ud8fUJPtOi_d8uK$xHy*!}+J<@_XzyS^%k|)4T0*^r4kg>1aH=Gh`gK_Y8_bwRrV#Xrvy2pE+8~~I8(xPIv`?uP%vy?#JQ>-0fZNg0MA(C6KzH6yFz#5hAmjO<l;}TP!$i~aKbjxviQ?4^ElD^-V+PQ}wy^<O!e7VaM^@8mFOny;8Ss#t-)Tbgi$0>H=?AuN-65ad1u28m&uXL#d0;W6k-yA^&Rj@RHFz(}*Bn41_^tKp_v9=zk&PMD2lolGpUIwMNzyU#(D;_El<cV^fFLxU94cKkz<&oZ3}%R5)6tSMsU@nVD;^Cr4;GBttr#9~A(X8Lxed^kE^9&8Fl;80Bo*@T1ql33eu%<(;c-~{Is82a20_?nE0B{#xjDO1MJV)T`Vr3q&@)IiH4V_TnrlWj^{$LeRVQ7Mo2HGWWino|P#ckD71CH3_@E>JM{JM2sqc?B!B!;m2w}j%QmTQj38#j1jyz25SQ_tJ^3&<4hrN7DQ0y;xK^0$!(4$5k&)0>l6N(7SKhgq1H(yp3Z3wpC6h36jO)dd@Afu{)b1AkVhRb2;ePOmZey}|tOs3#>m2C!}&b^Hr5q7EKjX+b)6&=ZB43RB7R_bzf8SQ(=+pM3-hw&2n|Ai>H4zB^ERG7{r!qgp$XA#RvXh$gqv8A2^_|;>N^;8m0Tmw{)n~9k}ch_9QaFpS$2GyyOMF7<$`h^^&yF=JOnrSN-FC<y0fMbdZ@=(qsYe>5{m!dXw<%BMCQ4`jvjUq)$)U);&&04D=hxTS^Tp0ZihpCPCLkhAb<xXlMV;C9lX6fdOYHO$y>0z~r_kLfuK2nLo4WHbFf2tgU>*SN10by3$n738>Vn#C1*2q)CdO%%rc0F**VyCG%2SC5iAzXA~LH2)McHK>2M=d$JMD~c;<~mTs@w`_?f8?N-$+$9!e0C;V@}p$e%$A_Zjd>*S2ZSL&7g^wdI7i4)F!AR*5ymRqCaE_B!nQ`-j~=2utS}JeRtdF5<{BK~Az%x7e7W;6*}Vu@6%h0Xn<6Zox8Xfe7P38NCvApvt+was8YUuw#F>>U87o#~487zDztBa36GHt1vhZtD|D#Xc&1P%R9OmNF9B5F>&KVgsK;Y-w->wB;TR5LhH6xA6@C>(<{D1#nOmzi7qRWK`M$IUZ%BA5v+^@#f>!-zGT^Lf+$cH~znLpjdSwvc+uVX=%ox(HIC=02T+LSH@y5vX=bm^1REFdiR3d%VI*C!2>jFx)LrrRaY1Cu*j%pYNYcBa6csJ>6KZIcCCk36=<tV|uAeBJ6yBx7r99wH+e?i?;1;861Vz(3<lscRdY+d+r}ifsZLY(Wy>GOr<=XScpNJ{4!>RLPs!zInY$Fl;#YA5#uJI5d9iHKbI1(i7~Yx_u;Gew1*b-AI(68ZG5ykxD8X{AD~Y$e&wJQ6P^hVW?HJf|jhFKiDB}n8VBL4ulTX9v_&%27dS<o63JklC0FbX;h&>k;5l~y=rdcu>}kHfnYRp6F-CGDd`zQQI4bIPhmv0DzHiNKWSpc3#JS8^-?BK7;Pae{G78Ql!>a(hM}F%JQ7u6BF?7anURcI^}HmoXV`5xhf(uoz&=H*VxG{W1O=0d-oyjdLB^CaI{ir>?~4Ni#BJ=9gcT?%sAp$Y3&-rN6a(5e|DPcU%MDThf$!x`D!YdhYEmy8wtzl#jsBAebE368j%0$Lvy**p5Ms$Y9$^t}KSN6BD^Y*9J|)Z3ly8+i`0Uh76iNwc<6ei0<A2Cr>^Z29lI=qBbB=hPOST}5Fxtn$;d<?vMhq0!QJ7gLZHl1ss7o+zvNS;^qLbAgVwv<ao)y3@b{i?xFx%mb1qy4404RkeR@e?6kdv(>mV=gB=)K&dvic`;%FWC23ZYE<r3A43Yg^xv%SP)0^c^Ym2hbb#%_9oRANh77HAWXp-#6<f$%1sQy&Sg02F*mqKDaFEunq9;+oNU4@&kd6uqDW1HzJ0L-tXp*$m);)@s|gseB2~zSMt|(vV4ak>I7{<cp0GvbkbZ{R%(}YVhcy^nOaaFGc4_FwF*F6VJupof%A7li+}Bf;9jR#SV_KeBC2%E4nl{EQB)%o4s<ap=jJ=yenxbYJPaJDW}sC{>T=WT0Cma>T#x|w!w<=}?046jm8=_^xUDB^2M-J*AQyq5R{=LGPRff)@4URA&S&dQ@yFs`s2OEMg+fVvd&)O&nB$u%oXW!HU5sXbe-Sf5s?|&6O+<*!i^V#1Hc-9|pF|^2^GFxk;)nk=LC!sj`~;S{WIbVy(69KwaYzxtLa$ff%A(|CdBedvOGwMFLQ}p0aUDV)hDr6P4K#YL3S*OPQDjpgU@hN38hq{<if1TPhPjU+Fxp;-6S!IB`ZG1{G5?2BkIZj}GRpmsa{5;d`XK=H)*kqxCn<YcZJ6f|*V*S4JUBqkf5%8?W<dMJ>na3*w;VowYUgbNvSq!NOHEaWcBp=1O(=lsV5HKDLHC_hq$J}kp3%SK`(3JbMcr((0)e}I1kM?_vUKY3TIDP>09Q1LDJ1@OHMzDf1<Fv-uwE;1s}$Vz+YRU1f+ePuhLa04A^-@S>R?|_EcHrS7B^c?_p}0nBWf*6?#R^+0gPhhE)DDda;xE4Y;Lz<w<1sgEq+(>in<?9$V+r4_+Yn;R<?DyvKdcbfoc}s=bLgT?HShb7*`k{{=*k-jGZB^H5`mJ7ZY6H?0PTe0Q(-opX!8jq4wTt9(sx`xv(JS`#P82i_5JkMoWmc{wiJKAfPeDp+$5Wg`Ak)Zh+90mQFz~uh*O>k#4;RABwQpj4Ht7&Ol=6#SmUNQCSoG<Z3tGF42uRzg8|mTLZC}jDD&}NK{tQ)3Bof76&(+h+U-**x=>b=iL2A>VJXS|9L$ajwiA8!2z;Sgfu;>atAx(Yl59{5GWSNAweAf!Ds*ZK!4>+l5js5Gc-Tv7fcnhgB<U|rm84s2l0?ULty`D9HyhAtrLYXS?OGr!yF7g&1z|g=_T1@e~qCK6+ZntN{?|6(y-b#C3hRh*Ce&lnx`vMLmZaIaY2+gl|+;pl|yRPMN{ZT0BKF?ML=t2nM8q1Z;Y%t0G}GP<l8(~C)H!Ae<S-)&Rmqxj*FAGRcr#`>Fm(J8a=l{>@F)uY&9k`11pr&RQ`S`VKX?;5rOmhbZ35Yg4lkgznp9ps|96}oIhFru?M$Ue1I&Qokc-WV+9!zVwq$q?|T=LLZONtDvR`g^Jjb+fsv$<%@V7q{Y02$CeMI^MLK~2#ts}|68lr)h0SY-1X<j+c`TrW!u+sb*L;-3IPf8AL)9NSR=2=cD%=>2up~Nv*weX{ADd}DH9RDGLkMwOB0he3)~ux(s7a*=3MX*5targV*55Pl7NlQPCEUWi7%pXM3lH=V?yU(#J6?t0M&BkVupVn>>16;x0UV)0JSc4pOw2%D5$}kBO7?q=W-L3%O>G*Cn88L!kNG;(sND0qA5(LgNNZ3-qOIrKq5%hdH4yp(jie4LIIk&2yHV9yi<d0(wi=eCpWo(6Qu3ou!5?AI`NSE761hKjKOPlD!T9cupLckkmV|yxePUxbn?WQ{*pQo_o`)?}Pa|}WbuDW<+fT)OpN^AxtlK){vcGXSZHRA}8XW*rY(LqCFg@0N+VOu!r((IK94n~Ek<CqI$>$Z)DFDS_t&(G-fW>2XIE+Qyc+4}*cLGW$kmWs*Q|JoprFk$e*KYrm`a5obT*Hm#3=UKeVdvY{xj=p`^L+f*_-u6yX{8CgyAau~>j1XPCP656MM$jV@p5YJwvesDe2~hugUq_(_6XyrJ6F0^7ws#lVUiBcT&#Hw!FG<5nP7}K*YPofP^v-y>!5SWoP{$(EusNu_+HB+j;A_>!L=-dZmsr1yg$-4P*2?E!-cl&cM>I%hM5h$V;>HpjRv6P3%-fp)>m#{SWRlCHDssMHG<vI)9F}**Uj6kA{C;byJaj%v^BdwY{wIJP`^erV!fgU084LG3j()}nN-w-V#NTE08HJNDGCBQ%v8S}!kvwmw(LNx7nHTCEBB{=!p!|)(YkUOwAlL#C$0pM9I@S}z=8B#dj1~RxyFmG{(a#F@nw2S%74X2@Gi+<ohf1Zd(M5Yuu0$BJF;}xJ?VsPa%n`j44!OsX{4{v7VMt6hbo!0M+1~YglidyA|=NxGr#ONgm=U4Lh;#VvUouuvt(HIhR>rL_NtYk#fn6{K-)<g+7AZ8d))1_2034RX}4R-;@)o00Nsk>r1qi0ytR##<DwtOuy%v>-M+@EJYJz9HPAr)8@2&yH%tW9r)>kevG6Hc!pmso9kiBuOf=?Yc>VLz_xjDABo9Svs2DCL#2w-8jdS6HmY?eAhEl#r4Z~0^Rma~^r!)$S7qieQ`-&6*@quuh+nT9R7s~NZN4l#`a5icv2lGBpit$3pc>++E+Xq7X29YTjUudn=9>RyAUJT2N5z;Gwj}{hPVa1KnUFVIoE>r+Bvxkr<6RB5DgY0c%UovT3U(_!g1{ozBq6hO^eR*Voo~y85rGGxh*okV7ZGA{KIsU+|Bz}R%VR#OdcZ3~pwA>OI#7&QT<SeCjIrh8(PJgaiA3Kn?N@m2zHD_z+>S~;;!F9!m5uon`qoXRZj)?ry{x~b2@g{zysrp-?DN#o!1m(N1pB!)FlIT7PLV?~N(^GiJc}R#Eq@>RLV7uxYPtMnyO+9G!)=kbZl1yq<NZEt+PULY~HPh?m3D`>h>RUw`1YV1(xs{rM!1pfcTMTo|e?Q9iW!$%;p)h5BPpAg|$gnDZb^00=nyMnrQq@%|OIPKr(g{M}i9h_63FYxRj{F8dN}~?;HrRtrZe_y9vF_?Z2n|;gBlJrl{3*e}A?<kFV!ar}B!!NxMX{DTB{h^Z`Z@wONxHZtH|AKn<tOaC9J-w};Y{h+tWF{HX2_2sTvKDqM|$M4f7Li(#`9N(d?9kbZjz0fx2aWgm(_O1B*bxJWlu>#@D~a&N~t89Q`xYQ_Nsz;&=hbs-(y@23)Fc|f!wGITTn7{M2(S#`vlE60XQ9op*$Zjm!Ras64b+re?iNQL20MiJZ{lK>?S&R#{{4N@<Iw~tec?^gPs<e93u*i<&O!(X)0z_GT+w7ECk}~C8uMajRZXjgV7+$jAbLolGxyGMkkr^eqE2c_{CkeK$x202-o;T$csSo8mM$4Y+N5zbdBXRl)@mf=H~t(GIi9*ZnlxC+EMii>-LIJGl2>5-JVrrI{}G{??!J2B5YL@%~!fFOT5`;p<S#c<p;%z17;Umbr*{-%!Lgmki0zSneLa@In{g#I;u_SDE+5l+Z8k(1V!0r0tvQ<$)v=!%??YJnqG&%EQuD^cwP?jsU}my+&!>*s)-tpv!_++2Z7PYm7K;VF+a*6YcwVJ=|kIA<(7u~q)HbDPpnqCgQUkQbkon7mf*t-$Zqb3PyF5SG$yy)0Boj7J~I)M%jRJgNfobeSjCNm4M;iVV1mL1m9bCnxB~;xDQ#^`iOpf4O@$?lp_?2L+vFlVR`eRkv}#|R68LM1tRl#y1%eFKRD6eH@_zHnP^lIyo>I9E;Y4tHSf(PP?j{`Hm!^qZt6A+ylXV8ZrJW>a-;NX62~?k~&L7#lcftrPJ13LSu$$WheuMoHAUOe~ju_$-XqS1qcbc_Ar~U+L3L^>`-*a?+EeMkFAhKh_qmFx}x57;p1aJ)Eqr)Of)&`!A6^L3UmT|eub(t8fRrq!yQ?)o>J*Ywb=iTvSkskFi2?3lCOr#`0H#-#xuW(GlCbTrN@&+MF+1#e>h@aN7CM%qNJIB0cIkD!rC;WP|jBj3n`KWT)IH;rg;5SvR<jx%->=6y?5`D%7n+|;N0+I~o0GTMFEu~j9Ho^jnkGv@U6kO=tbFx;B?l2~j8j2C%hvS4Bx1E#jpxZL2DH&nNVAv68e`2bcV~*oOj>cA0X%jFxQ*L!|)J;Q)&iQ<l6v5}ZSbTyO?PKufjp0o>DXd>Eaf%ZkNl(|V7jygSXj)Yyg9hU>4T2%)Q0CD6^|v%CbCva-twoG<c<W(v^ta;QA2XLQ249qz4z;=?{4X7V*nMA7B^U)aUKzHQP{2G{c-N3KZ%X>&mfe%jBLYRWxM#1~1jDz!Kmg<^OOAAw|E9Ideag~TV7t?NcV>L$2JlMe44r<lN<=ZCshp9KG?FqM=~&yOYgzpkfL6W$BqYvW=;^Z=D1)(Nq1GOo(!=xh03`|W6bI{^s*XQ%?3BuCv$wGJLwW5Q7~aGaN#n%Ds9}3*>u4RB$Tq}1X78xSVl0Wo-QO6Tn<{Y?|EZ*m6zLR1*<?a_9W|{nG|(eqjfy>jH*=8W26Z<YlsCQ8c!jWD)`{OS@pL4DT<<%{L>u>cxpd`+>AqHLHTdGO$h;y`c41<V(hf60o{*tfP+dL?x<=E2z0<%wJ*%%bJ8EkiTq(?`zFPH^nUe!yzr2NSnGbi9z6dYCGo2_I9k#Nl0|>yYV<uqbWRLu+!DMq&h5%YlOw>G(Am!w=omW52rGG5Zx-A4I<jL-=;Bc^wJ-3QsOh2Xw;r5Yc05_KSp$pc(6K4M2h<D4A-Mi<e>uxY6Ast$q4rB6gQsEKK?vEQ%idpn1EBv+(eJar1z*NPWo{gn7fE`?7Z+>}!=<9Z64i~>{>Ek30%5Dv6J4=2<fv$_i^~OXXQrwm5O^nPuM}=*Ke!_(Z?Pkbh<m~_(2gYlk!&azTkRrJ7N$0f6xcxbyO~iXogceZ=sVHPVh1Hlb_#9fbKufGp7$Jw5qqjnaDTsow!GRCH%Hv=cn*s`*C5XUK>+NPzZ&#UUOh|PBS+qNfCQ@^^!&I7zqh7{bD0~c@reR}!P<5ZleeTZ2E;$LuZJ*r2-Nm5usy)}fzcI-v2H~q+_!ozvw^O=Vajz>>XEpQ69<<u+TRc;6<pD)B?)GnacKg`M?%3_)L}tmoP(~Yst6_<gE(T4NaWWcMKp=@ElZhcDVJ~@{$^h=qA_jiiDpLasGT{=!tOCU3)h|Yxxq7n7NLk5YK}a)gTWitK$_^3$C^`4lf>nf^EPsGDBXj{?njy?{(+;Ow_~Afq+Va$hJP!cn%UAMaa1Rq{aA$bIZNeLlyd1{P^WTxv<_{6v%DO)LfFXF;&LK1BI1x#b8Na#xt|LXv_$C*HaMYm}K8YJUkS`oexMhl8vF#4u3`0p5vZ2;yw{jgmG1C{)W@dAGVRizHE(6-ZbR<mBkcip<Uzy+vFSx>|bjuIy9~fKzEKlCPX~>G==RS=BN?ZL-3H??d)sq4XAalw3E<kAjJz_R%cX#*B$nPEU10E#F!V9jB7f%pC0yF|80@=yCAm~dZvItyBd3-=X#0I@MAw+Pj0OY@OG;n|hkPso>!J1mpmTSSo3>b!j?ZOPU+5?M52_Yk02SW9S1w#ujT$Kp?>XNRhKO-=?(XsJr231A{@BtI54_0nCFhS&S;er((<_5iBgSXK!qXh>eWWeGC3|?4(>gaeJ9d^YAb4t(w4V4TOfKUVKwyc>nn_xPysjC#~{=9ri1XJA~ykMA1r4FeU9*r;z`eY^!q82OFf+Axsd5$?jfmtc7oTy+}R9HoYWU`X=W3uj?a43<|J>uh~J$6B9S=K>R;x&gjEA;!(-)r^i-l-JzH^2YNza%<PcY}lDgCj2p$Y#U`hhs#)7d;~6h#l2yMA=n=W!0s;m54N}Oyz%`LbdnpYT`b(^{mCuc6U(L`&L~M=~W6-m@U%%C@uW?4tf#PVx=ak0iY7PJ6)Y{QU^s+!by9>!{tNgFQuf^d1R&iCgiTxt^9m+_5FT$MvoJ|yPHhvYx7a-H<cY@ybQ2HSR3nu)v!u$`x{EBQ##5%o*<l=$>X+lx@;@wX4(xn+tFD4sjc4D=ew*ZoNO^WZGHdh_lp-9-?sG{pL_UGmk&oU3~orfu@YL8PKuEc(Z+-|>h$Suz^~8j^dyWdy?y{+#|9x1y7V*A<lqk@w5i#kyTp>neII_=UcTi}qB`p+*XTaIU&5aBg!17yC0AE`HPSuCTE`wSgabagir-&Us8zSjwVrpAy7^wLvaE(>A)i)X1`s;a&2U>5%Jp}7KfgmNQ$Lb55mk4xc^rl>(`B-8^K+15w%NV1de`55?ul?CH`U*B#Ym;n2-6A4hlH;RTSXfcF7zDB<zx0vlw4YycJ_%9zc6ej6bpp35DW!>R!~%$c~eTwM@`i%iEbe6;rFooe$Z37e6Cs8F8M3R+e;(VDI+X$S~257VU@Rx?OryyOv>G0ed*i6l41Wfr2*{PAnUy<U`luT#N&|jJ#ug=c0{+GJE2m#Q!4I}>b<?kEa77w%uFS$4{@+_Aqxf<)w>rArM$&}&?qp{aURrbeCJYnpdH?{7<(~Y2eK^}BesAJJPQ?Amh%ffY!C=ErDbt^nDtSsxa>x5Ww}1!gD(=-s7D^%*!8qdgOy2SG_phuXE3(0bYsR%tnCUgSt?8wi$tFeD4hd1<xzF_?Y>oagSZNGd)xw0mE}=AizQ`ousEcot!ol7N`rkx0E31LJKbxg19IJ?w3gE;m0D?wNvas)pHNm=S?@+~o^n1<(fP3Rod*Hm?_Wiyv7f)^emk#!`S!Xrs%!Q?jIp1`iWLY{f$odf28aiH3(z4{i&XB40Yo6RWFg&Jvd*)aOy$3NbdV^9)GWKQxyCB5Ra8=dZ>@d*CLukYh#ZE<g0@VGL?Ed}UX~cSh|mEU-Fo)2oxZN{vR-^^wygXw?MOZh?jJ1}+%U8WC8SWok8!c6`P~6vbyvqyVDYfFg)1hsV)W&bKDa`y0iZXV0~FX_Cgg8k8828o`95>1+VYHvn;&<JSlpalO~$>hXo1~Pze`=dd`yk*@_ABXw^X0hP<(=g!3-?Jf&FHu`z<rN?&i%r=$M;bD{AhjgcmJ5M1KszH9LJSGQ$3+*HvlnA3k;9)kuzK9I4T$M;uNE2uKCOB<hR1<;3DMiTZY55$Z{anHU3?3;ShaICl78bL7LJgs3r#Q>WL~$AjG~VozE<unk*QN#oVu*6MgqCA9TrzZlZM$;qVR(d}_RS4YC=NZMhNj|-j4IS~;$BOMZ~ckfg>r>b*ePv@WCvbrq`<)T>D1s-5D2@JMKOc!4yWW;~0)TKLW?l_UIix?+lHY8)i1{JF6TGp-p+nShE-MDoOCVM?&k&L*n2OHB@XVzwzU52?NsIeaWj$tV*6Bc9FixwIe61q$YEU_<ReDojwn-ab^J01D5ve1S+&!PEb0}*44p7~;E!Z>^Ktlv^_bXl8y-Vb}vI>w*yYy1hq+<UKz`&j@)D^NGHYRKxMQzzS*($;+G_snWsp3S>jYOo!`mUjcG#&q-lWwAw8W*KS5t{NY{x_9-Kue}x3CL2PBO(oCz9j{ScdW=!Ne1_7!nf<Bb@Ok?d5kE{razMDTRD){7XALX<=Kn+U=h$GC5u-({(4%7Ihx(M>5*Xv;*mP{j3g1?@u(I<F+Rm*JV|4w&>_u9~|J+mlZSLxF-3;zhzO_A5)V`I^r;Joehx2KQVZ;0*-BAj?Mmr^cIz_!f_yHVsPRS{W>Nzd!iArUp6|9lobKA>GJrYY8mrhC<DMM;61xt3ity49#Xx?T{pK-!>7ZhJfse~h@B#R{{CW(SsX)c?tIbaL5^vcRgXoS8{^O4X3p?)EZ(|l^76Wyf7(F(K(PIE3P8t0M{a+Nc{88DyJpz{5Fh#DIl9}+@@0UHs$(HtQ}#13taNc<EnEz#W+^fj<$Le05N-$B102u#Ph99LQKay%T``7;tp#BX*<CN3sSh`6rQOdz5h_L>JXe?R11<sEfb#eHt#X3L3P=m&G+)FzcXH;wjP?)Hp$L?fOrSv_*ENt^F-xm-jf1I$^yTwn>!NrTZb*zM2l#_jWImTg7zep8<=p<*WVyi^L!c>!^qj|%DibWNMw`b$ccLFbsQra99kg|dOBHlbcBJ-;On&vw07wf0rY1||F|Y18%{;hd2};<9l1v@yPy@+k>UlPEy8kL64ilT@y&Q{P86oVHaw=U?yhAWQNcYNLC9h3^4@zF9sLQqTN%AP^)0(d+v7^oQ<##gXU%+32Qx=lTB;clA@MpyN{YB^HwEqZ@N8E7o(2oN@z=$Yg0Ek)>4?%LW%4K({#%=vJw(4M7<Y&zJ#rFO#D9&S*2AkkKd=y&r0<t3slhx+Npjd>YEtpj-``AXm1(wRSV@az9X`TujqqrUZ*P=BfyznyeJriX{mI0R@vV02~^R2;|{-Fc=JmX`0C&w@1j}M@9U~xNjTumAPX5;R_vPS6ozU))K;2;6FXzSel62WgH+qjjy8x!wzM?A3e6iakGmG!%55#G_f`;%KaLy`?W2lf(!V~!WpQ!VIw?CyTBH$?c=VwhcV>#MA$3UE^${&bly3@M>sbzW+eszHmJTGG}!@I2)WgO;b`txZ14~e)I_)>2Y+r1;7kQ09bfMI=pG}Ob%1&vdp?O$*;FqXh2esw3Is93Z=em8_Qi!W#aB0#jl8_&He!`Xiki6|#hfnYBclzIjMfD+LUGO2l>cQFv_Khn5!vnPED~oQeGV@0&fug%yB>@*?;ZyyHK%Ly)Z6e^+kp|z@O%%<>@qJ2I>n>^RfxMA><4ph2CrBk;w(pt7{RSFYHzpkxANxJH}(IuXmLXX4;Q^a6O6}&Fz?)&pj8*dlz?2gAW=3a{gp64?UvFKPYN5DVH76lMOO5%=sM^%r)?mvEd4noTEpj}8o+UBR#P<B<17-N)RH<nAmUpg{Cu+CyVNXW+D+fU9WCEN$I8>%3y`A-u{Hv;xu(RaEFo&gYee-iWRu?I4>Ar+7Mvs!BntA*WK-ROQ@6{rUa9xOC72F|L0Q>>#`YwQij?!V4l#oTUfI(cZhhD#apXKlHZacPq>aEC`pBkD#dCY)AYdAHHCWylF;E)kYOXY8qGA{plzs-5vK=yZwwoN`d`7%Y@wW%%E@i#4Nc)F;ae~E{^BtS<ZaterJ#N*BU^d7g99I<6Arr#*)o0f#Zdpkar1E54L?b(W{Wo&!M1*FcXQN2f1&n`Hlm}}AMRY@}E)liKaoxkb+b<1Q0qKd*J=0vsW95pwdz}ZsknF*CJ>X@9^LC6O=q~&&iev+N)#%@4J!_QFr5m-#K}HY-St!O|y*{+Gcxh~jD==sqd;fBP;T$Y`;_x%Qgf50|th=_~ZL*%EBVsmL=&}NLQV>o-mq2_zE36nPFVopz_gp(tuKd``>`OgpD&9Gz4LhSRcsm-ou_!$QI=(BxY7|4v#J)Xel;g9^6YM}s0gnz3s(r=~I+O{-s`?!Fg*hkD-xF>1%A%Cf>rz8tg?*U@C5W`gO#l9l48%bsY0P98>i{((s{`RF-%<E-hY1LeOO`W#0h$rh)%ycbY0CdW!{Oz?RcSv&W|dTi&EzuL#kzX4gYi?i$<Kemw;FHfW;#L$Xfa}~d)}G+wb?W>@L&Ef0q-cDl#WDhWfK^?L}3=3KnJXN-3Nx7Vb2aU0ABX&L-yNt9wDHZr-&X1f)4aW0@7nD#t2yQ?dzkmnHiguvh(E^bh31@{bah>t^AP{nwli(b|q{1ku*sUi;zGU*kiCc!AT3}%wHamSxal9y|bDuiB1`P4nhDw^p6^?D7B~-2r<y?_(RDPY0%nC`KN~i>b5BXOFx4^0gE8paieZ|m_fB963DR%n1op2rTmqqH+-79Y4-rDyp99Y^}EuB02@YX9Ri2=<+u?RDZF|`A4CSHn>rOt`PnKSi}#{uH;Y^VPTKS<X^ij}axzw1;E)eobM*CoLcr<x-PmFtn5u*a-Vin1<scjsYH~{QAVtBPlYr=BVud#v=E&a!#RGTUbxiiaKacS_5R_qa8K^(i%X94NlDT3&#4@&jLe*L~NR1rilN+-4r7*)+=-L1{co#XZ-pm(*>7*BGEODah)WtH~NRP37bkq4buCp?8J$`e^h=oX85eP*ib$nF2i)GbhX5zS}ofr60%OQp#CBIm_6kSR`Iqc~MYT%fl{;)<at%YXhRTb}$$1-0^m;Z{nvTlUDh!@@;5vD7C_m%->LID!RfmywyPTmo-nj&_i{SX9l1*pwN+5aL84>AHHc{9=h^cl4alE$`}k;GN{9e?f`G&gw<>qP6LN2^$*>v+(jff7;hK;k&LldWTCxrc%v^(!A$?)y5)@uWmbDOL~B+fmSFrX(f&mO^{BCEpPGTL@-2TV*#rF!^KyGxd1E_v6-r3aInwKqlfIw5nV=sN#oz31>J@0C5ir$bUk?w!rwaCX7=UQ|I^>I>`U-$p~(OA>@F;G!__oi{);JSe~109;-^w#^n#W*KS0z!n2`z*vP0kQFSN;ApN8u=_8ii;<#C)Z)iMeQ1!_}q=sd_fj-vZ+5z<&4c&F?MF=l$9a@OH#c#8Hv6xmDl9Q)Bq*A%dBTPmPWJ4GyVDaA(jAaTXqIkL_;ZA?%Y4152Qp&ypAJ*UMWnn5lViBu9tNV6zjw7m3{wyi2aSiL(Esk-&jQCy<rlp(6x~1();_Yew(s}cn%;Yppr&-XSU@h=UnVrl;FVq1|nZQ9lK0ghpHzrd?&<5}@9sKe;&2xOYy|MW@7*9m*l2X`30_67vxfRf4q-Pt}P|uag-m3JW=MdE$)2FFD@KvdS3FWJlf0+QnUlCw~w_tC)b4*{9aT}V4>Tel#Tdp(dTzH?>6~|3{=ToqFb54(>cG^gUp(e{{AiB`9Q_IPfhMWRx27bVh^fL)LdbDn`x*^LrMTcB5SXi|bAD1-j6V(_CN|ud4e@w)SrWlpeP>BIhNFX!Jjl`A*NyCME2NC1023_twct<A_O$?-Hfg|4Q?vf*&TD4$A420k}RX)$z3KWvs0sP6THGAqNisZ=uI{-gi0j}F<%yT#<@`&Jn#tI6}zponvwn9vsMemsFG<u8cj_~DVNx@5-UZNg1<VRCka2fr`IDvKO9BDZmwMFJ22mbLoP2IJKA;xgFfPiY+#-pvQ-Qe?Eh;5d!LZ3!xl+84}9P*+d=wKVN_5&ePO(24pr^UE%i*Z>noA*5fhU(j)jw3e!LT)TpNf{BsDxTXs*|)P(;TRYVTZ*Z(NZrBn^m!1qjecbp>VdA69a6oH&xR&Gmo_*s%(jjZ`W9s|r{J^@9pg^oQ*(%iB0QaeSOPuyl#~|fX6)=1U}P4-8I!=i8w!H1j{OgX)BrLfa$KuOu|qWPh;=>(G2+%ZZTsc7!I9-D9iRdLj3J=3Fb6|5ARYj`?l6TEdr`punAv>I0#7PgreMq<+VKTfs}A#cSJ=7ls9A&TrS?^27gktUT&P`#M;%FY;dfWBC?R3)Qt6n+c)dyR{8AWiWGkYWtqVm0Q=N@tdZlakT8z2DmE<J3=^cKS;p{1GgOXWftY%v&Z$@Lh0%%!Nxm9O;Wesg?Mxie)r$J-|uRk#<-c}a%)EceW4{lTl7ock#GLMED{}24;M7aZAlA<_fvWoj<D|7Yk!Unh8?CTtbX{;n5kpDj#qJ<3&%n0@$utow2QUWte2&=iqyR~7qrSD~htqM)mE8Y9r=Erf>DvOF}-9Sn^33<!E0ysAvWp^a8^EdpohrQ$UE(n}Vq5&$ZvRDD{(%9w=L~FkyZHsy?a>2$&d=iP{tz~~&{|~<2+Ivd9vMN!I^bxLL0yblR7lbo#R{2~{jeriF-xQ3JGdMn4@_s&+MgmqVq_WCt#EKva4hTh<T~h^5L=T{Y6{R3|77gn_Oe~(wC1e*ju%xD>Mk?^d5mwW&nUPb+p;^J&-EGhsV4Z2-Lw^F*hn7_JZG)F;QZu;cTM==t{z+^59GyUVF0sA=0&&B~FeNk(UKmpMHPa|oeP)_Dbhpn2sp^opGz^AYF1cS{#noui=fPkwMjo*T_0u0G3m@X11=>O>joU6Jq`1bu2k-_7=^n6?y9c=<Q7#0*R$E9I<Z0oL)*w)H5y$i^C?KI$UE@4jxVlpvj;Krds1y?b<(nzd8ZPLD{sCouXcKlQ?@y;sSzc5N8vYBtO>(&GxcO;PIthKar@}6N!KRV|@FVjmgP)#%3O_O^Ky$-u@52X3Y<^DpsEo5mY-r*4X*X0mIK>t{QR1Wu^U3+t7>h(x&Q#&-!^R77Duh~vi?#}**Ix7VVa-R-0m4>U(Ji?N$)pwpd;UbdZp0LT#lnOgJ&D<Oy6N~(mmmF{(eSgW@qg-{gh1=spyZxm_`+W0Dh5(^+Zd7Go;+C?gpaD9YiwsptweRjhnB1PZ2m<Do<xC<sv^tmrBhR$nP39fJzP#)K?oi{vjSwjL?4`(mZRv+lp>~%>6qYuOhY|q<z5{*!X-P2^m+eN+E5n~_3)jnI3el6J3KLW-gRr2Iq#w(=#6<xyf9pG>3otkp4v)=;tI;^Y~@99f98hBD#k<fTF6)G+t?Eeyi`-#4Wn3p;wFfyf~(hbSJ!r`%+fvf*t12;P8Fyl2lH@Gc*Z3^yURGL6%V63ji=?uRQK{JywmR^&%@30>k$*!Z8Ofe8Sb4dOD-h{<;8@NEZ-U6Kr(3YECzs=>luo(9498~TQ8T~LuVs(vQxPHBGzM#+>OwvrHFs=R;fDD#}de0(r#ziW<KHi)gbkARe+-Td@)U)jpWEq$q8H60OiP*2Umj9t8PYUJ_Q^?#hG>NA^U4uQ+^EC9Wqp#Cir~IBUv>NF==Xl6p&I5Ic$co6dqRFueQ!we>d*PrOv^II<r1N)a3R_emKLOPEKBUh-kB^*Tw~($-ZG2m)D{aUQ9~LoT;DfdJ6`&xC8V<W7zZNgEuH)m|fYnqv@16;>TGGUzfj?kFBMN`87ur1lk8m?svxgYC*k+0R>qo%LOYSXrb+##qC8Ib(+oDw(Usc)WK5}V{6cN$cqNn8{@(EU;O3P7wl<$eGGFY6qWDkX#Gbmj2Ds^{ICQ*2H1tgckLyU>5CVnTlt0V4Zsjo;iGphINBV_L09}DW$2$ZFviGa#1|k&lDz5A)BlvAPh13F)XFDA=_f0Ha&r{X?H~egQ&Q0NkQZ3EZ=JN6+_3Fj6_Qt7m)vimG`YvqDIEQTB#WBtzfV!(8Y@~U9GP~%4x`|W(y%FG)>Le|u+FemH(-(8EOd^xo5;{b!%~YbK!1(TW0N02Ech&ls^A|ps}~BuN(gc=8JY|me1HiVwu_o?qp$~Jz((hFPjAx+=p8j`&gqJt(-<Wh3brayAP70>khSEER|msz1R4wl5^pX1%yJ0C^XVDGH&t{_jj=!frBB)N?0qD}x~MQA3?E*8S@Uw&>5J+DBC_4YmR~(5<-E1o@UXW?BJFxO(<1rKhuf}yegY|TVN+6guYyWbKo7Od=^&RLR_?nV`#8#3BvP8TFni1PN>ryjT3%8Gz7*7jq(Tt5n5wf1pEpop4;y?N25Btn7ddNXd@0Jt#jWruy3oj~7tUv%z2J+)YyAAKg9;YFB#1XQNQF~|xj;hqz2`o%wpHVSt(AuHKTU7}w!?PXK6n8w-ekDi3*&!8CVwc?JrT%ZPNxvhIMKdMJFVsJ_8(7@3pA<I^mhNn!KDlcv#vW2n5{5e>i@_Iv8o(l?}AVZuY$?}jO@*MV%M!=#4N)w0jl6>&5wv++SP*k>S)VOT00}Y&6n1_3B)qU)j}80*;;m$FDtlX-Q}XM-;&C+6)(b14C;<l)rp>%oHI%Gh=972AQ!=AM4|i&Z5XTT$NW-|DtvylggID--rKLXJ2ta*C{%Cm%jj43fe#)uXM;9%YN{s`*BsPl94Vv}p+*!3h}FT~{xQFi*_vwfRyC;w4-F;=eC3<ZZL`Q~jLU9i4~P!E9hIsiE%fmA&;GMa-hT8k9$FXq`jE1DE-?i8Wjw6Y{ZSVOpZU<^#D5H(_PbHjjV8EW&U+RdsiXg!X}Ggf9~b*C@@}Zb6XK&g93xm9j=k80RfSQs&%2eFA5PPH7?(;F5ulh~MCWZzcOhat3-E`G+`>C81FE$=LxP9DXW8zQakna@+UA|IV=VU~Nd4$wmP_VM7a_6Deq1cE^J$;R{t4umLBwwnTj=2)CE<?FgnK{^@EyE9Dy<u2c~)bT;XJ;+m4awJt>iM1wqlGeSPVS1X9+m`eK!=$?r!iBof8X>$C8?TVwq%cecCcIiaoza2-At=iE)XjrOxV(Dq)|P68jTF;n>IO8k!^d)f?5T55t5{YPvt@K1y9o!8hU@m)OnIOGG@zK+ObNlfM)|?n7XU=vi2yH6J23{y<BOQDjm*0F!BBhXkr5Lnx<F(=iX%Wz$ucAZ4!oYY^!pqH#L>4q+8ky4Xh~;4w+tbT8z1OLw8d6n~Lai`j#kNseZLSIT%w8qpMQu^vO9=Pz@iP{RsmGr-WDRg;{s24Rtjx<6W^|7<m$ci5}s9ZbuN5D}eES_M9svR|q+<>#UD=BhGcPt_s_sb%xOspJEBv#VrR!1+OO!X2nv>}@c3ZPQ^m^Dqg1t*~&PyZtDH8#2wWmOP!S+{3@1>S;op4>8h*QG65(8fM+KyGkNj%9tW01r>Pzn`OvA110|u?Hmu5%=MK4v}cjDBc?!2r1mO%d%^6k4VToX_4vL1z+?_+WzWGpb25m=KcZiw*Xr6&V9g`Ec0e&I)CngMCg0ZcVPYhY_EhHPhqFBkklF!l26m8yOSXbaIOLSj&jg5?&tV&wTq*<viVs0zsx3KrxRvo`cXq+iTj77@w<Cas!ouFv@+6g=oW5od?rDn=n%)I$T}(BH+o?6GGIx|A+tK>^CAh}!$Q7zO1IPq0C5U*a6?N$dQZiKy*+?x9{!`ehRce{d$h$NA!i;f?ia-J?$NK<QJ!&jQ%z4t#kW;6oq?c%KjZ_qnMIMbYOU-<c0|*h{UJ>6~qBh@fbHMtUhN1=m<ebPr@A9T=#R8ydW?guJEauiXxv?3)C<3~BxF5ii53xQNbvxXY&~L={!3P=sTuF|pkSw~&w{T01kE+JdjGJA{{gk7;qPQww=Ak+R#<zfx2?6jwpiKW>^^5=D9F9bz51k3fG2v)N92JmSh{CU<OsJ^G%ObfsVioeZp}AMM>q=9VDsac=VAa4?d67_iLj6t@01uhP!f?z9b8A`jo@9767OgtaYfAJfoxQ}C1p8cuw>#eF`(un?N1!d(@%ipRzvpq+0bRXU!X3L=z)E4Ub=pWpY5zu0MM{g1>gN>o>25M7%a~bjCm@By*C5!>_~BD1w~%9p?|F((aYx<|Wk}=PG|mE;0t2{7#m|nIUy1>NkV{X(M(6Bq2)DJu;ae8~01vuSTlOT!ETN?dDZ=&{C(z{RHn~gI(qI7mwV*@nLM{r?+nqKREn{wQZ;OKeynb5}f{zFgEB1)f-^%6^fexmV(=H<iL)*hDf5;i~KmJ)d$7&{<lZt|Z69*cyU(p>fWgC!q)<N!qRfnY9DHd-4#HzkcTP^d&qr9BdFHAp*vH8u#M#X>I&a0RoG7q+D<<XexS3V#flF}4AF-7<Z(c!t^xnCY{k8ipdS4|5=1A|}=Jn{dGYmAF>&_$xfDR1)XIf+?{tA<grIzWe!<SASI(7jS(&~NA!SviDk$HCexIt`%39w<eH7Vp&SizqF^)StVoh56bo^B?Z*zZ*FX@mq{DR!_~Ib3QZTfS|WNY3)k5brkn4Ai`*JD;zRgK~&k|Yjvt%NE2lTDkGZuHo#m+&xIY?;7RrxT3vp68p)u7(+FhH<GifMBgLWwu*iab@ex8yJ@Rl$rk7OBWVYuEtQa3$PGoIL$Vi4ql_V(|J090BF$s^6G+UgwaSk9Cks_HDh?wE*09AVCwTpX~Wg*$(fWVa%mOv)eI`YRkz~F?i{$V~Q!VEwZbN6W+T2UaH@JXRDm7qQxU-!tBQzId@T5%W#wVwmb_u&eHEebgh8kENFrR4B?kMVHaJom*H6(MOd58vdun2lg((6jDd#bOP%K6W@>7UI^bvv`VO<nD4<VgK}?Uju=b5jYyNF1Bq(`Ceh=9&NTO+aqJ9f^mHp9Wj8>LE4i<c5~9Gy2}x(dppsfvk)k9q+t$8mCMdwOlgVY?zG`G$q@jCTw2FY3EVpJe%aRawgAynjv2+LqrO?7$%xuZWkNV@e4o~!coESQW|UExF-YyaYNmf$W8Jr+OyX29G1s`S9@r!k6FMC<5neIaqAf3wIE01X#`SvA5A>`InH&3d;`b%vF!hCE@X;dy|D_*k75Js3n^LkFY!7DnHaxdO158*RvS;gxRuxr|N};^H3D;0MoKxk5gnh|qJMGWmorA_ewGDvrxA}Grr*g2o<A{pP7Nyky&xk7B`XLu6G|!@`LA>+}4k1`oP!awy$}wpKFm|Dr4gYBDDKe%cm&LxlFsj_e$2q2>(MF*>vxWg~3hdWjQr7-B9N|{t(U|LP9{>Xa59We*r_Z!*m@<yoI!<ue!3!Xw5mYMB?*oeC)od6NIH&f|21`n#V~Aq+0I&<V-VRkfGQWX?Hy^I?z_^d+!pZRpFM~@4Zt#uP0&D-MD;l}^2&!CH4l2%vsi9ls?`Rn>c&)Z?;g!bqH6*Rs+pHmr%?ST5h5i@r&H8_~DNQ&2ZNh>eEf-27vWIHN71Q^y=d3(|jreJ7pldZN`Ss{|lJC-5U}4k!|HGkQFl1=NM-?T03|`j|wCGEVTz~*MVqWVQkXic(*`-3KM2@U;KM5un!>x`;DiSP#+=z;PT`m|Q$sRoF{=y}uHV@Hail-ETRa%1YsG;JyOy<&XPgqYj&0lpK7Ig#05rw4d1O(YMz}jrYk-`FmfXRRkP#=`kt&=e>4a8K3O1c3O*>k_vB++unV9>GwuiDWRnpN60TlInRit&1}pS*Cz!sHGEs4QEPUNP+e%1?9}l)gLO>RZLw@vpKRtRb#Zu8_dPWy;M@<%Dz6Q~O2rtsr>ur+(COG4L35lO5DQD~w0if&QLRF^a^~qHpfkE}(N@d;}@^+IAFwgwgFko@9sP#x@4BRsj%7p53cVMWM^No~k3~X6!f+?cM?C^7vmF;a=(!?Y)iXb^PnB<ceQhEV8+{ugky^YdakpPY}y`4H7s7tCyjH(Z^OC*25=IhBzPFut7Wun}C-$wo^|TBpukuJCDf8m@&A#HcwSnroib0$%bVN8;_+ul8QlrOq4S`y8@7@>zv(~q4B`k#wBPcRCmsGQQk)tcnvVCE=NWQA(2iUK>gL`+;KNAI#8WXN4?gQd>aZ>p5V=Ubc7;KcGgUt0iC|ttb%-B{Co^o%5R?DYxuh=^yL4%KO)T|xX0Sz-9@&58)UVg#}lD_^NIO@d>EHZE%ARjI<q#4!g5BV&>`{G0?}%9#P2d|pYp(TxBu>*PbDi=s5&7gjZ^kR&HH5p+kKN~c8h@q7Iq#!y5L`S!pTbo*{Dpv`BWZ30qYc2)6HWN#;Puy4=vvkUifTVdAGn}R|v;w*@E>THq+gP9CsRRvCwKIj-6&3P~0{b^5{F)?NTw1#9eO^9?UZuBV=bE&_xz99FP%a_OOp3F`J<^m658tpzfg2Y^E6J8fL0m&i^53<rHe3ss<bDG27b~ILx_PWbvtMM2kj|nElP}Xnq2t!*>ka(10|Xq`aO++ZrDZj<I9jy7L5LGyH-$lFrs$<U#yBKZ3>m{ol%B*=jz;65$3EO78SWpa2xB)1P9+rPVc_AmSjVLYF-lQ=z408Vp>>mb5-V-ZMb~V>wS;Jw5w3YxoAb+ZOk;%X7$#Y2Sx^S8a@Jl=&1x=AVb3u8a&unR``M2{mS!e~K$Ilqal9nfE;{=~s_JBTv;*kJCiA^<~3>P;>;^9HPMrUDyg-aOn7;cbVv{d3UQJ=(_?OgAp}xx8<!x|B5LLD|mC+kR14=)ZrSNxOCInIkk_jRhc|-mR%{r84w`zc!m?~)1HuH!X$iW?CSmm@mwz_LqVNFzbOi*UUP3mT8%8opQ9_!ecFEwV~oDvf>$$^T}uRUMj(U12u+jzC}5i3uso;HZ+!{!B*%4AkQ&)RRDVur1HV0u`JE{hgG?~P=APBYK2%x7pH*$fOD4JgSn>bS{9wecBI;07x2DhGSZIUi1a}v(g>)QL{#&bZV_HmlSh$5&@723NTdzSs?Un5XotF~H2w`+o0z|{3SzeMa70xAIVFzla%aZo85L}?M>N(eJ_a?c(_!~G>=nt<h=?-X|E~$1EbLpNNvdeC*IC5G7#(ATJ6Cu9mk6Qj$%|iK*Ww}#u((Fk?*#BBps#@KsxkR0V=$KskJVHWf_zGVGNB|*-?tiT3b>tm~$sQb8^aQFTkpl*TYXdFWP|blmef1cVvviBF{tZeC%m-wlXsYhVHf#-I(^^=5yh{b_!)Mk~w?B1=pw@NSC+c+o^jM8$b2D5}ZFC#J!4JO(d-_o-vA7pRo*!qI{-UpAJPq#q2e$)M#BX<H&v{UQ0?`rWp`HwPA}ud}5r~sFnah~EVrfdZ*s)ja*7ryOj-OF&_973sgQK)^)YrH;#=0zWmZ`KowURbjB*9*Grv%ZrzIaUpU88hP;3XI2eNL?8_b(L69PEPFVGT<ZpxC^MyGDP14b6iO5p<!O#)c7796uchf?LH*5KZUihg1zrWEo#xmaC&aA3A}wIE!Z+s8phP>xbYbPxbo%v)FQx?tq5g4A;|CIQ3Y9YWj-OPrBZ4_pD;S?v=!5X!A4if(8#8l75yK1oW@FwAa>EzCH7S;E*3M6Wpo9G(6P~hXL9F1eLzc{YN*P{H}j(9G4AZx%eEk^LLWjUu9~cdoXO}p=mYKeWRi|ix*N}#w4amjKO>J&O+r+a%ed2TnH&B+I21y<kPZ~vYQt$Kymbn$>yIk6Afs0VviUT(~~Xy%2~4m-2C32v>=4(W>7A(DWB{PA>!jE5<_CgwJhxiJ&(E1xwz~3p_#3xE^^UE;iy*56~6b0+knh0Ddmd_&Iqa4Z#zH#n9#r58)d(|X>&q#B7yrA-V{&|k9Dr>TdgVV%=QJh6J_V0jcH>HjSsV7S=#%oEwVIr!&5WDxrB!mV+{NViETDT3fq53pnwNsoAkFKO~4FbTg|9Oct2p_7nP+whmW#b)o=qa#+gsrn1MH{NrmX_-zJ#3R)7)xh-}Zd<LYT}bMkxv-s3Vn9fvakqr2Fh5oqaK-h@YL?|ig^BoZoJ+;;rZV6Fy|&nM&tTsQ5MrU&h3(4;NFCK6mL)0Uat3GE#TNk($V3CN0{9vcZJo9S!-P|}>19dj#B;<>nlx|W1l-!**oM;-_c`ZBCNN64QfpV0I(@&@hx^tXNsKzv%k-oHd6<g0L^d@)GaeuYm6xuuvXdx&#Y+F^s62?pO*)MpxX!z*W<krp!oWTOUF`7<X#0xPm5;T`BeWD`;6xs#?0bD}FnzI)=(2);lV%mIZsC};>dhK@FEF>m4|ZQ-mX;%H&L&Hke@k-5FgDkM^($jg00c8kI#K%~JiL3(Z3kZI+#=!<MRf|SwmszGq#i!f2PODsHoDhs-nL2RNHHeYE_TbgO5oYl}75Q`kf!E4II@?lKDFlTLlEar=H{v*#V%d6u;%4zWTjeiK*_XQXcw{(h{!iFL?rJ{@8!hF~AY@m7KZd=QX4OukNg<s?{nrhFxOHVrSFFTsf)^qNT2%YXXV^bb<4kjsSYjzLM$f})@o8@<0;{OjOwZdY}#EdmU`PFm>Tq}CJE}Dv->$#Lk@I+UXbG7!MIyBy3><F_04Pxw|gz#JRv<Fxf)Go<6H`;y#lqJr8j5);f(B52}?_43K`F`?)eoDP9A%`0*6Hzu$02eE|?I$R{??8%4QVWcYaB%Xb$Ad#iBB1A-Lc?>*$Y?Sd?0~baD3RGz+55z3W}`7vv$j+u(~V*2<eUoO0BDOb<lCCB18%P4vQO(oupcUUcA&MnH|@H8Bt_lHvgQ!+0znJ+b(`F=aH>>Pm^@i|>amNGDln-#%|Iwl20OAOuvYTh6_(!_+W(Rx)-TSdJt{K{y2ZonOzHu3KUaU(Mm#-Yf5xN9&ps%L2{x<|d9Ht+u9)eRr}(N+($llMtxoB|g2VwPx~x@+>VRd1v$VFyqY9$x?-b-qCq*t-`)F?Ro@c&WSj7(X`ZsG4RR8c)bYgYs7T(utxT6gXHNcZIMHMEQq~6@wWL#ZMo`vxjZ~|>!v2IvBTmJWd;+4jW;OXJqb4<v@&KWe}dA}HUPlN80uGNRPq2Fx=>s}t;;v2g7J>XXXEN@SCj4&609J;OWVvkyQ2gbgc5`U-DqYUFgcT$tNr42t!VQC57ITDPl<Oc}|i*V>_C#tW#|JN>IYMH7x016bJHe+M?5Z;^=<#-`AH_&=aKrgg`!=y|4i*@b3x5zNBE5(k<MFKs5g@&ait)|KKAAqnFMm+?S#kTB)Q%fHQ0Gf)JU?qV%VKakf8jQoXch%)yTV}yt7MNA=6g)AF8`>sb0of>30vKH)n6`qOr?W*D1EAsz@6NYSG%5`g3gXAYi5l#J2i~NfaX0tP^^fNwRy68s7CakGv!vX1zAG<v<3C|vx7a`%n*q0qb?ErH%M<s8K1=9dt_rp(xkoB>=lwr}Q^`Y%-z{e;KSDwHefJgSy31T2OW!ABeq-&{nY4{~?kIhRZzbnJ3D762?>6vuvID-Z7@CP|gEM5!6$-aL^e*UFRGq;4z&Jdf%VgXnL9Cn{Xi>#8P89Sp*b3Zh!S`Y4_zp!9lLj5F7j$(K5k&>TG==z61@*V=%d;n$gR+n9CjFXc6?xB&=p8llzY?E=Rv8)kC%bb{w9BOfA+)Oo+~}IEfYxw2%-UtR2-=_v9B@Pj*Yrg(p*~>J-ms1Ea-t-DQ*5X8*bnGhIM?;;gK|sf-$OGoJUEsuR@GP$FkNi8aLgsJO`Om>DW?V0!MGP6IIh4jw{@~uN<<knM%BrF(tZbk#4e{+Y3U;@!dO`tDnPX)L1S~u!W^Esh@&wZP3&p1WCv?yH8t}jj_cd!8xdN}rKn<Fc|kz*l^<vPFd>oV*{LGYg*O5GwpC{mmH27owl{!7=ngK3&-vzDH$ZAAXCkjjy+k<feP88j`q8jupTe5{9Qz~X*sB7OwsFb&>z0BY`vr#@rtl7lGy71xK!<==xvJah4rj}x6qdT;MylYfxEE&!XyBw9j<YwEH5}mVMb*q%&fka%au-V_qOBBZ8D&0`L5)`yV+%mck1*SgDiF;wM0)%!a+kK9+SC{`>Gpjf0i_#zi9vIs(qHbrf)%=S(h7g5)lSd%n*PF0H>YeSh#^attq|#w|8(@&WI_c>$BWF*xxovIQARg+S1jfr)M06i9G19)^z_?;M`$rB8#>lmLSJ<t7|YYUOTq&r4Xm(qVK>NfK~v4~zu2w6k|NBBB@?yXuaHbYoCv0m!&ywY|Msq{*&-e0z}&ZHQF}*9K0;=;l++77%_CeDv@^3k*Zd)D4QU7PDR7hd_=n{5K=F*r+d=%7iA{a-RW>`_qAT+so?7j_+}uNX?I)@w$_qH04jF^jTdD#jCixc!lD9<Q6YVy9kQSF3KGUEkeV~O6UrACK94x_BS;+8_j2O5;wCTRa4IEkn>VujEs~p>JUdaxM<X}jBf<NOurmx~#6wY$Zi5d%(Zshj{&o;{$C8ZG7&fDM#F1_5G5Y~|;f2?$Qai-zy$)-j3P_=m&*R?DJO%Cvv45f)Zg9$8)ognEO7Ujm2FFNH;&VnvV*_Ro)%}P1N>*MX2EZvH6T!C<Vx4((wUVQ%B7i(l@XsV#k9K8TsulYLwbE(Vzg7+El<yi~q3Y(3}7xWU`2XP@Za*UUovls?uDuYVv{76hw4^OnAKN11m!CVls7ByAi05;KKJ#>A;l~K*|9Itz=D)O>hsld&cr4lTBXZluiGE=^8j3N0VjqvXjgAw>yn{Z`HXl4eqs4Cm)>Y7XuhZjJdux3Jo1(2Q%S?|s&;*)=0vSAd8N-?=&r=&02Pu=#Qd=yPIlb5)-YOFn9E*GuLWRE0ysh~@Qwu?j&o`g_nvfyi9PRvI|ngz}*|0jZ*oRG`ery;f-?Nj}%;}kM<vQ%j*<N;%2cHiq}HCPU&iB}FyC&p$js!aIxq|(_6@#CLw<~FCsh*#FKVQR|7`bYtZqHiD5wDf|qWPnaE$p`;ztnCB>kwO4Huslkscv^8a0j=}3QT7`*9C#AJkJ-%JDDYBU&g}za`z!|KM-CQRF*FuBeywv`8GDSKuINS3sl=5N62LCkG71UEdOxS?OuyYjwS9n3MjGUBsJxx;9@bQ%@5JuT;p_lFxt>I;d{14wLDm>%Dt|UfLeT5X=nePbEJ?g{u~C{J)*RT%;PshQ{P~#LX)ribNos>~qW?^R5FpkF>=8Pm?l!kSzyO%KorW*8s!jAI93)`28l{BZDJq@Bi|wO-GYrF)s${3`u*DxSY`{8#q;5Z%DAK|CDmcEx;n-2o;D@CEz!2x~YEcUGU-d1#L(Mx___9IKy~lWF7S0)k<%b0Z?4Q;afKb3R2y;aBu=4Z=er>p|Ujc5b8L1k4p^K~SzetU+5cx*yc5Z1dIB^7%--2$vX(|nYqC9H<lF9(c6zYj4@rf*0GgE<AjYZL&{P=U+bx@QM+Uk)C8EBB%!D421XdhgEbijp_jP5DIfqA`{Gh((_LVpBA2Qfv`B2u^;2FUEl4?&JR0OJdoN(|>xFylXv+VTgm6O2$Wh=SRTwMSDY_HHQ^O}X5!GRL4;%!#(q!Y|*VDcgKKkMMY1?<r^oitrluxx^013t0<fgB9<#f@U5vihIubpa$<sZ)goA?y=iDQ8Xw3r)Bq`f+wQK_N?n<8_M$ImBOq)Hq2;%3^HSY<o}8$Ryr+PdxR4Yq2LoOD}=BvN^so0k-C@nK_Lf$`;w^s<1qx5!>}tlrQ~3RL+EIbv@$0EGY9MMtTRVTC^|BrUXw#&uFnA9>Vff1f20P<oHUzKZoPZ3J3uJ&7GK)iW4@%OG2uNCpZMqcLe9Sh?d^(I^$)`=zdFkTGA9!_)`Ydv?%&xv6*F`d!1IQ`T8HNX1%p(@agylG*#z;H`o7b1pykE%TA`K9kUDB64qjvWF(XQ?widY-aDE#|6cqinxeG-9M4+%d*CGyk4v%hI`AuWgA)tp-u<(SEMhxm4y(6gi)3BqQtf?7bcz^SwRnO&@TWj#V+QZR7xgvbEXL^{eLihVYUKl6y(>g+t@ZtNu)UkP29Sp7yafJWm39!4om2xXD{oy>RHO>IXjix!iyklb|g8nd$n6=<zl|bXBcDKbIb}vijn^!gNg4FUh$_8FaKasj;V1hat6$q0MicnizS>Z8gLZh%?rb7|<Hnv{t%;Ys1!mDY07b1J0hgM)LG`6)U+;bnq4|HWq0}K=BjOZ`U1p0ec<G|L=6JS<5G%vV?rE@$|&%z_KSLvc+X^%ZmVM5el5!vPtoj;l#X)rkFB+C7&_F&DWt$f48U5H0KS_gBK9|gG}J2e}cKCisB@dY-8bxPLaVwp`M#0(>mnM2XUn@=GFF^}|Cczy(!ahLR;nAK&JC)r5uS~CdGHlf9qr3jU6Q5|(%0L#q)GuJ&pl`9H**Y1mQhm2_=%z`litU^Pi8gLC=oteYt8ac=Y0cT6bd$~$=2mV}`k8)~T4+7tjx%~X#Boz$!V2Gdn;O!#vMhXx!5vg5*->k8_9t6$P=a+YQ!eWB+ECjaGOj&T~vaD@-NN_TPHr7{L1IYbn-OiI-6tg~1RUMotP>YK%Q;q32XWejd3fuX00bOnOSywd(`E_CV*A60a!D?@9RRXu2n(7ly`_FLHh^KYuiS;7n47748iWmh29q_S18Ef<(y`UkO9s_vHL{%ds#3T%%fX<b%zjL?Ex6II+oo_pZVL1nNq`teJ<(6omt0S6TqethPjQ2`s{LZR!Q%^ZaWxe8sx#eKzczE!1E<5oG{lx1CLwG#pCHP|`lZy<FtdFwi`gucf7Yt7TmSFJr!wTMLrExmmzSfXO<2Ju&T85nNTMKLbBLkaW9ch3r%^$@9fZ~z0krqu7D*1>46v2=nZQryM5m>qs{*{R0KU4NTkYwBe_Spf2GiinWd4;Yi;H|<eVGhD|AU7dD=M^&yGMvgzp7MR=c{M=c%jn{g35d)1w$}B{+eoI2Cl4FAL=Z;44oU_&-HX~Waq($>r5C`Qd=2o-P{m<0aAB!>xWP@@7e~z1`5d`7UIO!>`<U-Lk9&6JfqvWuH_M00X=Ma<tH&|G1FJtGjlsIlPDbV6e=#K#>2^mSqHhzW|33}jM^KKQv`&t^Y;fN8;_FOuV6P}<M%3~+w^vZFRRH*d?O|szC+yh?^9V`rPh0+Z2=96AtBvj4yoE7|1udOgh+1SQZHM=Nx(T7;5#N2kWGyNahtYe{!Wd7a-@+gDz;=5!^g-JI`k`9p)b#jjO1NL_`shUD*;yvI$REwXzh>02WpC@I92G-8MY2pJl=u{8JxUE8`{n>Z(tGa6h>!6aQ)XE<R1pt|gd?;pM%DPdw1v^y<71hPfsSq?+?>se84IFynl0ms#b40pcz4A?TM2e;?<o@lKKhlYH+`fr4j!MhXsQ?@33KDBAUi&4whorLBnwl-CU~_!a>lP67(F<2!CmQn4T_x#*Vz*quP7+o*N~W?B9f)McR2{pWe~rp3@diLlRT%CXmfNVHDIoQO6gtf>7dGwaOlKW<pcs)e{3H&Quzr$rzgquQ1~TfToID6@9io>n*`ZuyW{exwv0X&b%EOhj!u2A-6eyeHASeXckQ#LZk5%<{?JSuYE`hota~i)@p_Xijf!&S4c5>gu!jmppY>aQnFYQyc>oqvp(RWQtI1eg+dza<oKm4I1o!Ikmn7Te1)~Go`<y9HTDaJV-pDOlE}tS+Dm|(c5XpuXt5<`TFZE`|hs*RJHH(|%=++lWTcTm~?~WR!2=_-C95s+2jE{ZN_$A7QumEsYcO)?AAbHpm;Y>mjc|V;uT8t{~=3=gwCMiI_$sleQ(qjs6lh41=RyI<nr>_K%2n7KbuGRbbAU_80;aZTE`=)@GT}Q8e!*=uDPY37pbD4HA(;3$hGZDK)AO^0b!k4ATbBm}}nkxo!1nA-RYET`{?SbgpK9Ai>!Sm832XUrgwViy9JHg<^lCzd%6NLvaz>$ndXMn~BYtJ0}e_eH^%5wC|!xF55b?K%`Wjp4T%U50T0%BXk@tq5w<L2cF$-&}pK3nwfdN2ecFv}R@UtA=a06%pu_q?79iUKt(XU%0}(oZgs6cdG9I8A^qxnD09?eb&b8j#bvjr^J%ij&FiS&+w16=Nu~vcNM2j;NRG{PO==$P?5Gw}zG>W~LUn7rQd&wWcIZS&5kSP+m+PEEw!qGLbne_G-ne!1CnF9JCtK(YeeyPqDVykusg6X%d+F--0?^Pq1tac8HW7%y##NKECHRVb2n?YGxpxii!NUGp*u{L{o#kw*9cJMmzRXIh3{5(aFgGkJ9YHZF~(pReI{ZDr~f;gUoT|Eegh3Rw*xjFGG^@p141EB{xREDxW!6vj!y?-PN_&r!gfzz6pC_r5&@wJmeMP?ON^?{G3nT3XBs_c(ExSeNY_IlOj7Bj5q|Kos9kJM{_aQ<B&gUgi(qoCL2^OjAVPqXszoIK{^tIct7xuSH-SE*Q55+_xh_&x<kluDLgR_CA+~!-p}gPcPc_3FXj&f3kRvN2LE30wu5UQf)?vcuZi1NP`_{EY|`k}!+?iWFEcI4j>zG^3TdVa#iM-DkkwHGX`;g1hdV4=Ttu6lF#D@T6HA<df%$AZjBv#`2F6~_-r|8`y~l>LeKr@qGZ7PcR$`YVUv05xYIx(OT1xd$S!(aF6P1iCGsOkYDnr7r-p>$7Rr|_WHG&<$%QUZD!T-g==?i`XshCx7-=`7NUJNZ9Q^df;)I%2~fJ@M}KeP3lZRRVcgyrD}hDkPQmTAxBNoYQdB^CTgSVY8r9c1-GB&U1PFBj+kZ5(q^GE1Q3w{_!?X_?lfS<S2_>PYz;Pkpnh`v!D)?g)5B?G78q<Hke*mc<&ih#Wc#`|?`-So7r05j*c#?ttY6pAZl)ZS9|24KRT&PdqR88GKbW@)*&P@{0ZfqkXYd|CLT!QJ@^U-0#$270m7Rg5gGwlPPAgGp^etP}4P|!DVs-!0Ew0l0^#}uK9ElNo47fE|IptF(Pw}y$F3O>5Md>@`$I&|6k(Tp>=Sz1i`=)4i*CN#Jxy76FwqSElUsr8cbf#bKF281Gpnq6qYeSu$!jH$qbUj@xDdWqo|^@JMl&09Z{yS{V<pOh{r$!7Fo^B^uoNYJc+$2Sc%XDm%et!x7WNu40yvoH;B5dlDREqv+HDnkOyeYx9W>WjDsg^FtA2yHDx-)>6b|rjVI*ssS2Vr&8Ra>z;ZIM0Z5~wkYN)}er~psOOmFfWd}}da^7i+jH=@r@4QbF6xWC`S5rbw8~~6WFrgvRBUJn>cO=v$r{|M(qDh0KQ6f%heEk`(y=gcQf8)lO7z}5vw=^-R>6cn1eCZ!@kOB$M2_0?0O5CaQ#^Dm`wWMoR#<djiX7!?PJ5QarB{FTp)F*PUcC_C1o>9{)sclwnE>l<~lqKXg(feFcm3-0X+hS~=1-aJc%3{w*o`9@<!A5fJlNM0Nfvvuu(m9cUV{Gn>O#|tjG6CHO<~Aa!<xziNvmXzx=HMg4LsU%sbb-sHM3j+D5Z_PlCP%T;MOyuG=$-)U9NN2hWIgpY3#A~8rk+9vb5L+#7hs>2NmzRG1et{^E!e$_50wqZ^H0|)trqZ63^>|*e>+oIna|Kf*XY)mO1Uq}iQ;CnURhq-QH|lq=K@`xsxOs5glC7>@_+NC(gQIYoJE!x8DQLj4`^g?{2B&K-znzrY$qN^CurAT0$mIA_hB@X4*lJeI=alGX$lkZsh1Tv<Iq?#QP0DG0TpDdews|?QP~|^0G`YjE2VN-@5<~0{qKXoYu5ht%pPVEhKf=ox_Lv8kjup`87uP&N(rZ<*&G?r$OH&fmCp-zgNQQ7LIs{zb<!&Nh_Vv-C)B-95>$#y*){lb9Of#y5$DyhT+7`slFO<FV&lLnGDp9Nt2+G+)~IXjci(vvxI9eGt=4wXORS71$qeUYW2ouOeBr(HwWk!EeAChG+~<Mf)WBTw*6|E1^C@v5a%i3r&bB&a(gj%l-qg=BRh!Jbuh}(}v#Y-O$ZGK45#@uh!i0~Q9Iy(-Y@M4p(j6;wmIAHU3=%JCX(6L6Z_mI)>FN{S-g_MSb@tW!00}&Y)^yYaZAXJ13~p*;t)0d(2Py)CP*;?1UUu|o7VGgdfa&m?3AfkA{Ho{48u;N5U^+qGaZB9tW*u7&F2(BCq3d5RO#NzkCJ7UHhLY%)XM@nT)+WJs@eBo-ygUx@$nOiu2KEq0%pvhbQNG#XGErB(Ts8<HP8bLc*p5=<xPK={8MHmiw7D2xqENy1Rb}@pRA@#-6}bTjD4N0I4>QVb9NdF=fcQ9dkLItd`iCXLeK8lQD)yI<?-P%6DN<oYBnC_vGR7!5+=aGY6->KFQ&y)1qG2?`yZVG<MLq@#*4Sv3#7xqHs2%(qJ1+mz`vp0(QMXPE<^ZIU+VSrrq|tDc4=U+ATVW1iGiS2fM;DG7gK{p4Uw*#t{nn6yH%?>B@r((O<r|zE$tL?EcvVuaD4ng>g_)yp@f18dIsoQ7>Y-=6QH=H}YpPRdI#T)&lrXgT<5@ZKdzgp2nQ4L%(OuM@1H7QNi+y+lgDPnh^ow-1t$=k9wLO!^6aN#BopIw`YxuCorL9fAxEDHU)N%{Wh<Hv>Jy$wuH`Z@5`bn6e({Wb)4&iF8@v`=ZMSA~X@N&?noFr8t`?Ji=$_q<zlH+jve#DWUJxUD5(TDy$k&0;|*TaA`W(Q6Q3fID)Egsw+38n^`CoXz?vtjg>_*n+68cO5PH9e?e0iQ_nD+R*>exp=)ErVBn>dFgP{as6jZ$T2d;_HkrMVLJf@W~g6#b#QRW}mvtZ&RP!$6@e5lLk)&DB!RY>~j!6`%K(lJw?>qv$@F<>2BOB3;Qw(8cZaeUhlKm$Vc|Dk)I8mCR_^Ww|3=2IpcIxE0M~TS^xnW<BE5Ay{QGZGY&ZfuQ)rhB<3I~HlA1_z5$Y~xqu1<s@Q$`+WNKgg-ru@aX)NJK0WzX5<q}jH$ib20Vwaj24I@b8V`ej;dw%mA!14!_@Nco0|NZIyAb=PH(ug07UH*P(6?*H8n{Eca{d|4#*lD0tP+R0>Ndxilk#g*ah_Cq=icvtRIyUMBuBcl6&&DWFDAz7UDrVN#UY|<I|tmD+Rjhi)HW2bk&%|JXQFy}Qhn?%sk_9dvc@)z<LVv;E8Yz&-uyBX{X<G~dAU8o!0Q{KSVALR@&`I`UUvS)&WO81Z^m1*UahClpgAQe8B*^MI_4<USr~*+HXM$yBO}ikQr7yeI=0~t3%2yJMz>ZpV2a&J-w|Cz8+m=feL#I6fq5|Etu+UOgGOG=;2-Vd6_k@lRb_y~4_cdZb!aWjZz4*O8e-khS4#J!cM7F=4P;K_C29!@J(J$RH}k9CN$;I6?x=yu?ifjP08>ZNQV24Fz>S;+KI&nY?qU9o?u#G56aM9G<f`d+Wr@K7P1(+7UFs#bqK1KmihL?k4vsR^RWbanAN~ZJv&X@~oVL3Ol+SNgG}d2<w@)g87)dw#YnQWr-b2NGM63%Gd7;pFr;^EvM9PnK6?O-JklNS+vl{MSHaGz!-R_TY_4_!;RJ-H9lWgIY@lh!uS(D%VL{uZcZ>1^#?{#Ij=_I5yy&cxDT-!h7v()+$?_H@UJ@6_a;>@iG!VB5DywBoy%%LO#l_f)#9dT6-JQZ8xWVZj;;u}gu)YI8#SLj6T(TkP8+MRgt!uqlCR!iNdgI{BK-UuJ~zg2j5FLU-tG1kQmZuoth$1Bv?O}&jNt0;vQ2pB9%*+YZ=_T@P22GiQnD^n0K7&=2Pt0Kp~)HrfE*Gg#KX;#AGraBG)2N|i^rxj0L^y}?dV+~b@LVX_T*8t$>C}zUlyW<yMvNPKC9)q-RG1BPR)Oe<Fb@F+=Htxg1$lWM2E3vFbgWZ`+Kp=+{QA480##DzDu2>;;{87{okPwO0V>@UTQwg?1$q@#PilAu}5`w4@*E7G4<T5>C+XM+yd$)m0Tem<K5(lvF;|seWf?%PAZPPonN|NS$lLYpl*A~y&ZqsitlP{l3pLH*nz9>c_X!#Csq*caZ^$~OIG<{_mft>yS+<%$?+s?IorDN_wlS-~*+7t=yMEV<j-|tY=#S&j@>j?dAj0#EfdpEIMd&*8A1vRll&`h8`Jnjmi*1#DEXW@xNol?l4V^hl*s`40%yV`(U=_QxoQ6vU_F(v~c+#=8fd{*uhCz7rloEBO$&mH#^K_vRsY0LBejkP5U^kk@B{6~+slAqgyF2Z}{V!Q|bS3LX$^hn<0Dwzc56IMhg_^Nl|kn>f4DFdlBPbXMNu2umbQJ3*v_RBF>zM1C{Dd|mX%zCl_oKOo^ah#$cC;Gd0>yzkOZ*ksyu9h2mq2TKxm`GO>x3P(p*EomIbGYs0#<juL)n7{B#ASq7EATr+=bUMaGArJf6KCWkUP4@B1Y-IK_VU;oNh%D3VF8Ty)19}ISX?1_>(4T$5qNBNDb4};w<}TdvN3XqV4Yy4T`$Rm0Mz(#nGEFw?)Z6uvJ2){Q}D;0Vq7{CZ?jzK<R(h0-3;=VtES@TFYCS~+fETnZqF;SR-PL9cxoAAH{DF*lQ0!=f{w|dDN4=VZQVQ7W{Mzv^78bVhNj46q`Jl7l#AyEYekjjg03^>0gwHTsRknE1rqV1Lj?2gRL@iha(bzD5kMq1_RU;B%d<(D000GpP(41zVsp;KcXYYFqJX<OC))R8hb<dBP5@LBZe1IolAOtZJN0w?A!*L`I$Om*3Zf=A(}31?IdhxY510h1-M&S^)zNq?(}j9(ai#{Ej(s+Yt^1S8Y)~|0-JliehCb>SGTltG5+4sW2XSs3kNZZu>N*flsGa=X7EMec_RF_r{Y!9P^s?mZwoFmyFTJhV{2boq=WSg-twl0Ym6f+8G;pVKt(dLD;N{4VvRnC&w>?pHC;ReH(LeeB?Y7k~*^zyp?#Ro5V5*eUx7#j0S2H&1g(MmA8#6ZPXc&0HN4EWOT;BIRFNVP_@0fRlZ!`-3c-3`zWTZaIi&b7wN^UtB6i|Z9WNiDGI1BEFxRobb<Xtou5zSS_vy~<)BAB$zp52Cb<mKJ)TN)3qN~M{t!2GmUYMQBl|LF7WwI4J+gh)WZ4Zf`XVu$CRRS=xU&hfo*P{WDP{)5j0qBg@8=$sBS@l8KLPYT0!$goE@ONUGf*?8bx*yIiRoxZqxfVPV}0{_NQmb?j%{hHlg+D!bm%%JydpNMi>+nSgy50aqjMOLw_g{L9}9QBi2a-LfRrEf&;j$jNeHrP46`pA(M@JwRbg&u?h#49WT>i4j+jnrQNK5{WlWE>f}IleDz0`;U%=?vc0qw0K!O%H_%lJ;DCtv{3cdM*`C#0w!qvMCYJLb>r(X-&N;Q6*F;v_DaniolHW%c}L|2}Rqi(b2F##;eIFX*KJwTc)y%i4<@<^g_J9zl(7v+!FH3VaFA7QlGe9?;~7kT+!+DZAPTn8Pyp82FfTD`S(Y1f_QNzM5Zb=LaG;zP|}K^`VQTRaxmyakq*E^DfjqhOSXi~4m~cK!LsbhM?e-mlSW+|yRO|LwNZF(h89`A0XQNSEC#$9&r?<lqvgX05@HIJwynJ|N$d^9P(+X`ceBB9*6L&76LG!@Lv)CpmW(Lb-4M1!e2}s<&|$REyEaalJe{j$kqiooU#zF*S?hw1$iwJ7n_d%b9j44azFc^a<!sLmm<J`2yXh5t)`){;MbR)g6)p?;9^}IddkFt=7~+ucwk*se8?}=4;c)*tSyrDO0wMKo@B*TRg!gZ-swWoP{7owXe2DNhBm=9=2=U%%Fy&eeG-~7QOcMH4Pqcxk{sK|>o!CC;pWzK<W5ur)j|f<*p2^^=tAjxX?m<Hg2AVDy$!kiT>tc8}4n;Z+MfNQ73ozn3k_3QR1}n6_Z&)r93xzY51}0IDj9S#twl@-hax_T4{udLj3(Zi@8cK!5!mo;G@Z#9|6ZUM#YhHKgsuck^74<n84e!*WAmV!47Qt0Lohc!`2y2ChPVa(36$rA0VAT2s&~9(9TkvJhJ`DzO5lZAY)l3&?-N>L$GRVChV-|;rzIcMI3hZR8qe<(bf&p;LiR6Tl5Xbn~w9+nSY$Bp~I(CyT5$6&RDzP8|qyq%|71S&xdhHgPIyNns-uBmfcz6wz`=Ax6&?n?~=Ip@>78&+)IRs!^j588$6Vi+Ui1m{)QI(EQ&Gyl$>@?6oVAH=8l=%ZV@Bl3eVWc?C{QiL7E?y{WkbllGaUc{yC=4_}qzSOeYKmrm^6_)i0a=wH`>*g1uqE5DoMDjvJcGulo+Q?Du?u3j_XA#(2M1<~7!>lOyG@o&A8XfSABbUq?x8ZGRwV6cCXk!Gp`%A26^)k0P(|R%D8ZYw{CH%4rtrW!{bZaXMwHTB;A+O`D)z%04yn=yqAP~_^=hijRp&dW+hM5Za`kygFuF8PfH<rMdy$=()lXL|eizr$%;80Zp_LgU8PgphGH-3rv_vU(nQmWeHmD3y?UspDf@m2bJpD<ZdJ1M6r%mm(xz!0Z$%4P_Jf349;B*5;r`cgZosiZ;%4;pU#f{&Aymgt2IUORvnGZ|20K7kvNf#5ZMSDpZXK~Z<NY~w4n}GYfLRsGHp=ewC3Z*%2gc)$I<|Nwr{(qM?%{O!Licl;Ay<I0e=(0dATa`Ter73gtUWe*lgTYaONVzk`?l$!$2S<e7>IB=K2(r!ZXI#3=f~|7sK7*b4l8X@Y-|y`_0e$%;C1ItZm*0G5e-BB|ng?8556ZE<sm1jWoDo&Qmg}3_JOd&cR)H>%SW)i~Pz2}eTb;V<UmNd)?U4V4xVz24ZQ_OJHF{UZd#qv$nWkarXv7h`#mm0Mvmtj`@Y`iSH4J%!XK+Y7PR4PExyC|cdmMG($vL*<XTmqnjxW%z0MR|YpxjO})T^=+oZ6c@7&o|K9<?OG-@U|xylwXF(z*5A_ZL{1knHEar_TKnd9`_X+%{lJh3aX#EyqwQe`NHcqR<5V4?5^Ca_A^}P&@vAACtxuJ0jNsGh_f-bH7il0q4${qCCgQkUHT@O5u3%wTiElAmY(@iWrj<2tcy1+cfSlWH#t9T{l?{)M}g`k}DEzeYbxW+*;HySvpWm`$WvKg1&92>p(S4YGmmSUn9w0Ic?gkVLK<x8G=D1P(GKoW?foCJX>@|jlyjIe3NrQOWuy?N${p~o0iX_D|>uvs9QelHRv>PBY9lsHPtSA%izlEAtiC4fhEhQyxpe32Z?i~WN|<QO4|%jhVClERZE6a8;d-K20=_)TVev%wBKD$3t1R56u0Tjus|XB>~%=m1@~YfQmK<tA`X!Ym$05Sqj!Wu!$)JlsmR_ZQX#hKFO*eg$R!{eFv<juJ8dg9D2o;4GkcNpIWLoJyGL8TgP&mG8o&#SG@M`-gkD{0BOM~%SZZBpEPBEx7WQnxcb$CjK}>;pg%wYj63^|vj@SFF>`=i_Sy-WsN^}%>T9I@7WXBDeDH7U*C(7^0bua<R?LZA&(aRIK16N_lvgsmLaAsG?yYOaxLnZjYO4`AwR>^+g?oCrF>z{qgF!^BN=^%~o)pOoZV+(D2W2+eQ3FmGvx`JFH;)}k6(yKz+yK0d1Huz4vgyc+?=RUp6HIHq`xxN@!7Ui_+2PkU2_b_vL8dQ5T(4<TRP-vV_92Ld_7vA%HnvUPoSLQW#_t3<XrgeC7ANhc!D|YwpfkT{^Y0iaQu4Mv<p+Y8!g|_ZDGb@beL`zSR%{0xD#(SZ-npG5!tMyGkRK3nkF`f9Le69kXD5@UMBn-<yNV4jMRcM5!Owlx)L(@cCU`S_}oC2|km$3~Sw*^&m4Qt<KoD?A$V^^1r3_yRoITo|dav%`C(&M5@cA6!di(p|wa&Vv-ei<U`@wj22Yd?+R4?wv(nZuQevRS~-iXQwG{TVPEt?MWc4{mM@c6w5CZa1{^sbv=ci+T{K)36GHhiXEmL<7b+mrAV14UNqExJyNs^&B1*BS&XcrBBbvtz@ed3D0cR!tmjDwUjbot)ZsH>=B>}<Rm={)V<L^I>)7D56gi!W1_fIm9G(}8eYm#RJO0_zj+8_TWkxxg5-wYaDUkN7?x8GIQGVX)dRMi#LIxhXlKNs@i3jNo^aLTSQ3*KC+ezO&4%Seq!~;xKr@9A!K@qm-T5O!$%r>xn&YM4+o-)Vaj*F=lMbf3tsv_U?6r3IG=c5e4%dt5g^%@T?+p}FSFUtJQzcLKM|hp+mXvq2Lw?Bx5Pox9Wde4Y1h{+%UqyWct6Webt9WNap>a{Fs5s&{frk^T_^YB?L`D(^`D2(UspFHsk$i3oOpGuDXn8B0HDK+?3JdvkQ9Hxq6uh;XNpELI#HrQlHMJ}35`ak2P0>Q<^k|Tz8n9juuSE*~fD=(!8Ylk>Xxdcgvi@Mw?ZecE)nA$%dAA^85ER7xXka1>98>L<LfUU|xKe2c?7>U-N?8dyMawU<`wQ3+@d4|BeQ@a<nLB=g0;D>75LTzPGQDRFK`E-3G;xO5YT#vjL)f7~-O8x!IS*|KofAB*$z}j~GSM;!l{j6B=sGHNf*QCD1LdjZMg{+%%{;cFWTs|kCcZ|nwY?>Hn;VO1q{xstc%-h~ckV^>miC;dnrMx92d;95lKmf3tIdcQHl!p3gAU!}kg-2bh?ar}v$`A-PZxWwk}u?BVodjrm`kwa^i0;aNC@OK%}#wO+)x`oc~)+6a13n(rjpbu%fMt?g^^%#gR3{r4UjYchUEMZ^a*{O9H|ossFO+sN);85<T5$nG878~QFg&+9Z=W63&4qVXcGXx+wZln+jPy^LQMy-va`(Fw-iYWii~z%3Z>Bu<XZNj<kc+)w&JGpa881j^7^cimg^1nj771J1<__$ZVXa<KZ$92@u}cGUDo37gu%`>VJ+hvvsYN~w;W6z1zhzQX7cnXR0n=cfsPwtc~3c#Dy+^v6ulR@#_E97!*f<wsI0y)?C9!BMdpA=UvbrfMEy`QkNpB3D9DqoZJn55xwHmc)iqgFfP_`HnEj!m3t2#wNN6On+GVr(x5l9>_ynr@5~(WGsC!W!01jb6?)o4a10(_mi0no*B9qt8Rl{TRtJ|HP{Dp8HYY*Vi6>u}}Y3}7Ez^IHspSGhHY_jC0fNH;e{aU>I;bV;9rTZgW6w2Htx%8b^fBj~n5VNvw1`%7x&{5OM{yYMKoro;Dcm1RhkA#NflYvfkVsx9p6OjwE=4Jko!afs7q9(EW25v$XCCQt&NI;IVx4g`@QwM^QN!o8|g#NZ8I*D)h-(N)1m1vbdr;}L3@=l0<4e?SnS1?=O+p3i>o45|~J}Fo+Ut=FUAXMV6ZO0ZUJuA2dDKt5g^@)Kov);^_S<Uf?%vHtXR2K#9W7{71@(}Da3VN<UOco1N&X2cx#+816rE_O3R5!uKGCKX*$*5AC2};33;rlNT#bPrCTzmEf54AZhHe%sKbF4!0^4YAh)gP>ip!`FDP<nC&x8Wh8wG%xVjr9!IiVC~xpcD(3q=eN8<ABeAp>lDCSKoHK1Z1VL(kK*wOhOb;2~ixy>Tz>NA(c<+_*4l*5kiRXhwDSzLAPPVNjERelJxtgW&ci8Qlt)jF=Q=y$}+TTi%ypF$6u#bxFzUPFj%=QL!I(5D$m;FEIN=J+<OFxg<y7e4&2AQkV=AHaq-BzQX1#Pk0=5FFUOJuO3UCx#3?a9pMtQIDhpp@EZhGD7k{&SGsLv90jW#%DCiB-_BR3RgxIGSIydJjMuPdNYxlkfFzJd8e123cxmAX{;!~C>^7HHK(_%xWnXKsI)N{d;kkqm~|IL7JlRjW-;_#t|wUK`EHuk8_!(Y1SXrqsfv8F>n^IG(uGm6EBtB!dWU+3e4Pn3`QmOVSoz@_0gPhVNFn#V(T#V+Wy6@%AEu4eJM;bcRck)x5Bi(>AJ$eoQ%PXMZVJo`^4_#w|*7}NHQJd{Yezs6p%qM!`NAm@j1icE`l5gJ@WBy+eV8HVApgagKb`jov1uOmvq2k*hJrCwO3lf<c6`rk#z{We(a(QEb)rMg3^dmHhU1;|(L(>&rIt(T!g@_CU{5R{gC;v5KN_^HB#$P*wg>EKG=el5KjHtGagy9CLM685p#R7nF)%QiFSnU{Ti>%nlnDTj7-iQn^%lE&uFvca|5$@bW9VuRtep{IsZW8AmTLP1e&WW3}BH!q~ssY;xfVKybaF@c?#_$krXFE}FbDv*ga*3;#H6UPOF7Wnf33_PH>Q#dW9i&=fIuAh{I+^DO;`C6*S{s3OV&?G({{Y(E0cug+JN2lh+koaEMqzq8kbw@rx=aFS1e!ZG6t@*8a<g<i8u?FP|np>y)PYlq$wIA0bThW1rwUtp7fF`vSbG?hHO2rUrf)}@s&z-4gH{D%+a3}-QGiaS0WyHc$Qod0UkSiyEyw+M!)1A6&bWVW4CuKY`z8}^%+5cRtOvC8vf|Xj}Ky71Y2ohvm2{tH!eJ<An8V*(z2T{D}&)Kq|eUUY*@@T~bph`KX+DDzAp@SoKunH?U13tqPK_|8TL{}8(7LMLos;8iFuILP6G(8$IK89i)`<aaqNGTQ|>QIM3Ycd0zF>+CDSUVf}-mBbrbQruRfGff?junMHSxx2ll$Mivz6O@EVQp=ttjmDG2Ck@^uqZR=<4-fme11TePz!@Aq5S0-fOafBFY5S8U`pX~zyr`yQt8S@%<xd|>W@>=REJ%Y-lHOm6&L?%jYo>4gF;;Lf$G4z6?OO<oe6GqPi=+jjTB2HA&Jy84er%qzrnsN2;ZGeovLRv+39GUX332EfZ`AWY)|6k4lZwS2j>~8yPKac-i~!V@q;@uqN5Kv;qYP%|Ki2$2ms|4d!c28F;whJ0@Zm!ow#3`c-92x7Ok+CI*)mg{sEYws~72x2fE(`pu(zoumAD^qYt?b5H*+w7I`=^?6aIKZfGlWb8tnzMz0YVJhr>_@j>3O;G!k53uX&i)3wq&eZM106Qo$oQOyK{a4WcKZfi$TM((WI_vq)*p%ZnjuVq_7A?^v%2B}2&t1NQgQK5?r2$7P9&sg3(dng!DV6Zg}iXu37x@+<}sL$qWx;7jE5|=?voN$@%22F(um1b2a_gQBGS!0NDQh(^AIaE4rNB*n^Ib!?~*SL6%c|alFoV5<;9@9yqNyYTBAhJT|t`~dHF@8r6K5$jmPaimiqYLwR5I^fLWS%2wMlLzCE>!!%AUpz)_Zy>gL!K0!8^V)ipRH*2e=&5*I}?-43O$Ln(Wlg-nLwfQtT)PBlh!9&XW7_}Uv9Rxc==X{DJZ%QG+N3Ce-*Sfv<6P(WKuE2arPAab=`)|x(`2e)_o?QyHk8kfM8TFd_+8#Q>p{*o-Y4#Nxl;Jn+zqI*5xP3i)|q>6U<=;E?hfcP+&Adf^^D`1sHi<EZfflSD*r&1fIBj&7P_5aO@NQ`Ylax?h~|ri+*^<SKW8Nf7d5Xce2p#7wK`QUA^wtK>r^YvXJ9k%ee5n30KQdjtRa$@a(Ch&@q-ER%1j1gcv}8sMjo7sNZS@^pyQ(6;NeFLWKtemL%-`ID}xO<j=G9BlU(L5BznS+o;0AQ!b_#p<{n@fn?z*)2C^n^3-hawKS9c81N)Wl%{m;kRB4ngQDOMB)nXV!UU)9Q3~O};QUkbD|nHGE<}3Acgaj)@35qHgf@?9dlo3^QJZaN!h?2lo_)|cKi9VSA`)_$yI=GCF;vTCW$w?eX+j!K;ESSu+lj9=w|UO<!xB_)F|TEd&iw+r+_cw3dT93V&K-+fB)D_HXUs&gn6s}(i44rX4iXno_I3PQ5|)Oz9*nQg(0Pb#`|7gBmm~*i=>PGbMXD`BvF-wBNRLsuH|<*y%*N<F!)Vo;h@~H-A5Rz`?!29j>ET>}?6~o42wArxXHb6qAfDkc2FqAVad2%zxtqju_<N!B5%~Ee3y+Pcui=FPon#AD9F!Vq1iI>_<862xIaqT_^;VJc=q38TUb|>25{PC@?pWdjgEF)2dTly%jJ;^&8)=bmqzh7?GZA9y%FpS1L)X>OU#-+->O+|d7;vlI3qpKnzlidG^kpf!VUg^OG1SWvAZJ%s!upVumCpu5M@wrd7#};eRc$AwsYap2{;UsLHAxkYL$2qxVxfo|gF1c#g!eJ`pqGGySq@QXLa1s7f;1Fq2(ELM@d?iy%Ag_J4m;dsTS*2HM(Yq_p&Qo7Y;Cym#GT0*%Vi?ZBI5}{c2L*@U;r}n9nTV!CKF>PG*G7A^(MRX*!d1(ZtDL&E3semTy@-c{pJj!yE0yLfPf^e?3g9;f9)PmCqNzLb=DRo^}97)$j^8@3zb(4g6UA*N({*oPZ<hlgBqlD1_F3|LS{+ix7gY2Ht41>vII4lhE=AfD8WhWR++yK(MA6Zyv%e{q;QNm-b^zeJmo)E=|?C%uUgJ__p-yRVkseo7JA@WGfF_mIkPB}65|r+<KmoJYV^v?w=<@fsy(ks2y;3=c4+wRJTo>Ca1UE5eX``3=nA&cH{i}zS0eZNY4)?pOELcj0L}3Dt*dUn09wQhuQJHf;X}{K3miY*Im)|qt0k<W;?FS#U`0=&YKW>mPn#1A#g1fv&!?PG(cj;?6(M@vAJo}~aVZ{cL+TPsX}TU;?yYIVG(|Xo1J}%Kf20rI>pc4Rpu*FOnBG21HH*^7Cpy!TXfmAw+tKQ7w&HA}yCLStE#$70$^C=nqKRgJ4^gF1ZX;}TM0Bn}9Pv3`H$?$T7Y|TO5#Fu%006HsD!Isj>(5hdr;v$k&7lbIEk?mrnV?DC<)7%dIyOE&pj?34zswePE)t6bCD?YODmNeOjs!OUmq_D4<1v!K**==V!2g%5DfWT!9K!zJDLtI1$OS$|0gM6G2=|R@!lgv+@m(Rf|BF(!J@c9BNxThS*b`Kw6A>+|`gMQ9kD*Z!{mF{zXgd~?(~mOPty@?Vpd^*ESW@C~8<|O;Zir_Cy#yg|nqx@l1jKj?CAj7$Scv|Tna8DA_+h0W5!Pi4>Z=sYFy{z@W!`2u%u-4OR`ZpcrI)^8oIBNXGmWQ>If?U@$3!>cEMd33$wM&N6#Y-=SR6Zl^OAhqaK~qmoGGF{RGXxlb?j)(t-h&KcW90gz6;Y54o*H&wQqh93d!*e@V>1cdEJ<s`iWD7j<FkfvQ;hZWLC3Y08|1c^lfZPY?m*lUo+H)O}~|h$A{lsn(pUFzA&V^q)i9JAHdwd4CAp}r~L5%#y=I>S$G}rkNHC&0maRo<J+0FQ5Gm152C*qXjls1dSeUzLnuiiXye#nJhqaLns%>~XWu=wn}ksXt;yV`H?q7Bl3`eOcS~n)CA9rg_Ic}FsWrOXLzw|+@XwT0B|RCjSwtrxEJ<>E23%8is9-vZqF{g11fbs^Fe9Ggtqc<Jw1Pl3J~Gt%U|Js^;k;tNonXx82hRz2{EaIBr6G|m6SzoTuSkR5m$h?XBP5i*(=4EF@q|10(6~j-5Mgvkwvld(gq3yppo~T(>N!P`mLO%)IjV-hu&DkKZ?Obs_^r|Hh662q%XRQy=_+i+_US7>1GO5>KlQ93LB=o_(>HO0?{jn8>C#P74zY}JOzUizA_DADV+#+=wrY(R!PPjx)@#|41Y;q#t@X_MR1hBT|3F3EHxjv+Z~st@bMo6QeHX956S*_qXwqE4{$2$9ECKp;Bor|qjVK2I3;+xOoDG_`YoWiqf>43_i+i1V<Lgwd_O)z+?%b4=l!TVZZhwF(0Sd{$Gyy#UH~|*u10xp<l(<SMGqr<roha&TI`LMteFnvocaOPPq~P$|gG2fkub>v8+g3r4a($A2TW%rmk{9OaLSg@tR*x{d)WJB6$H7BlcjC%kD&2YKG?wSxJD-U%CC+%P2p^(N=P;es2nM1H2ngZO!2?o66cJJ+{|DFip{?W*NsF-F?y_Js4pc}8Zhd`JfmgdPt}X()!QQJHEwMM~sjlQ)q+N<e^t};dL!)Roh=b^mp!5`^RM;b*;G`+{C=ceI+^Nn47F{P4f9a!F@>1XQZ5xs_A`VJkh_loJh(ZvJCsSfoC3>j@Z>DGe1wG6Y3m~m6NWZ-zpgi6qxzqB>OUkf$Ysv1oi>)kM)6JzGoU1rl<#M+ABg)#%k~ve-{gm-MlL7{u4gEu6%j@23odFRT+Dt*J!u~9opfDQ8pQ(+t)it7u5()IJ`YSC_MtNtL2!$Ppg@DKcZ}WB(bBVc%3JX>aj+Ch##blF(-?Ke@+Kq(#N@>n3!+$e2!asq0so0+JkX$*fgxEqJ-v1-qm#N6CaV@6DseEl)(k6OhS;e)_8HPlmh^WA>>f4QbY3jg8m{cSc<~W&5I8(Erj-d>GXXoOQleq?9AsZQms!&@qOJv5rkE;FstehjN+8>FyrXx+HMfz8(dvw8<vXPgtLp0I`0UAAdmfZo-fG}hL8xe{EN9PdpPjWC9lBq!t0ywS^#9?0kQh^AAc3Tb6K0R5pm`HXyAR^WI58&jiEK^b&485c$T{fG$U?dAhhoR0Ux@=A*HW*L`<182nUAR;k2~~;8?xtZ%X!9H4&GIgPHWUKOx-RW$@r^SY39J(%$vvk~K0Ttqx|Hgs(?&z5<sj4}lQs^6gp9_bGNQKGr;u0Ya>eSOS4($hh$Gl(uhh1df7kJKnB^-DtEl1ugkuOXourswni?O?#B5qhmk$dEx+IR}L!AdlT{sa33n#jK+=X)%iD#$hY(NT6(sw5oQa{!pt$1!OF6IQy#;P;npb2_G#*Vaek4!V0OD0;RvXHmqW*IQU^4Ez*_6+edWHWsu0Hl3n0Fru4r3zs>QAa^if|7Q^bQE$(!c|It7yfb=7p@l<{CdtV={ve~XkbV8?qcO-mS906USrkCt+`zjEMP5DE~iR<5>ISP=?NC8q*lm6gH<Io8;&-+G}n)^@7il-6mAU1K_CYriZV(KN0GrWRt%l5SE4+G@Q_$>sbCEl3mlibX!GRtE=$|HicV=0Ol@XHlstR?W=iMG<#wig%eu-A!Qy<5rMJl|$Qi#T2$0UYfpT5E`stN<PWg46jG!MwhQkAshm182r%ybTT_N65e3P$-`LrMY#g$KD{Xa3`C#_U%d6TFwZ~9W4sCa8;8V9eJBx8P63PVYyC8{C9RW~b#*R%6UP87^0^|i+J%pKaXdxu%hjZH|Aj?#X0JZ2i-!dKIj`JlOQA+_d$rRE~Df)xDJ#3z#}bM*&nHUrz~8ZI@!3>Y4s?4)zGgaIDe{^OdC*>I%>x0M0sk9M{nThDJYT+4bj4Vg6>&$OVf-4+ZPx6KQcmqZ39+pq-{>H~s4RFs^`fNvGaV-DiH5u#N?SX-UDbalhmTT%UuO049R4t=#j0pm~r7!VVWBodKSsA(~!I1e$J5<|~er<A|SxRk-vZP)YU5iS|-zA5Fc>;mWo9ZYi*Bx99LA;{{PwT{C0q{LZ~xCt#@V+pJ3iV*m1lZFsH5z0eR0+k%1%e}1`Gbz<Jd@*4&RbN=J__e7QQ9&`-dr~xE{16<0cE2pv(G!mFZ9f|_F+~oH8KtFqI*!r&SkRa7n|W2b)w;Fe6eE?vO@XA9PIS<!*x3wA8;E#`15hw)3!Cck+65e>d1^wb$eVb60jLHzebo#PaSolJVu2=`m=V^oZ}T@sYHzwL<hEIZ_Ke<hEyg}LasLhb!ptr}4}v|x0}|{`b+;B4Gdr){tfVG)6sc$+z8n1E^FDbK%8O9%6*&63Q_FH#syqOf3lNReBze3<=?wR<!XTQtE1PsN3~guc2mqJ1NE6k&#rK&OXCB@tIZf9su%Hc`Gd5}4^%I23NJOg)cS|N|!@)%awc0uKONtP^{ZT=<?k`D{R!ei*?~OKf79v5ZB_8S6SJKfpMDe!!r^3TyCiYLzc6s&!20sG0mQ8Z8nQN_K4sRXcV6{&JRmQ4wAWq+>leJxUv5<?KnB`5R-43!c-woDe2~G>5J}m~yn7gJkV%ysX@PpaziUWCdGpEh{FaOUB&g@dqTLXJ+_|}Ti;<`#h0OC(XjspaMocUjI311E%@8J39II!~h0=X!cbRzW=X!41;5-k7&L9-{=sT<Fk6tHr)9I(M3#o+0hBK`#Wllsy>+nV;<J3R&S<-DTUNfW6h&R98(X4H#!;{zuY)mRra^Ig#mV1~MD9I}5iKJ6Nxkz>p;t%c}BAP{hp52)@yKK9*4AQ<%_sK{RLT<E2IRvq0g@d~*Fjp=CRT_}q7KK@ho*HkG!)gm@Mp%m*$im4$amT^fCzo#~U<S&S+kUd8N;ng7xg1|9~+>jkS>5bCJq28g8oFl55q*j-a7XDf#3yU&X585}CfzY52Kv7Z@Kt_Q^vW0R7=cN-RqMGF^Q76`S;}-*Ut4@&+Z*JpHY~petJglc+li5s!`J~ix1KDsFSC$^wU<(l(QHR6xl^k+G0D#4CCIWlvHcfNu4fL=#Pc&faP#6su-l^FpQ@uBDf^?zsbBGLi)&=@ANaai6TGv6{*o$@Q6v&OCP*|30!L6)A3tAECMEr;fELYv$%WYjwstg1fEF#jhs)(B?*PdL|%F^s!?hDp|%Kj*@=T}>Zp39ETf$#Fee(TtJ6yiQVw1NC89S=ug)iQ6<0<X8AA-sJGVRV2c%b^n15|~;Nxv`-D^pre>B!)dh9}=4<?3~~pmEJjX$Wb&dR7s;lPBegB4=rDM{ad`4cpI!EYt$dsfMw+_X;faBc1k(`>QiYUCG_}?DTXiyY;*a&WD)4%d>~g`$7?$XPHp9dWa!e&mr)i{NrOHE`+plC`J@SldoUklywalF5FLw%FwkS_a<L^M7kKewrXne$Zs+hq;a(S5E^_F`<_Q5+So%vAT7Jij0v<8lk!8<v7M9%>|Mqt0hQ<iQ8CJB)9=al^zZzXo{bcnIPPlOWjcX#|U5o<^+j{A|o;wxAr@Bgq&s&-CF4pJ{Aa)+VkW|ha13`}{Y0Sebyp$f|3f~oiD{>G5#_6O3D#SQFS$@Dtv(3N%(}m2?H2`r(nweywYuU(#$ZXiGwE_4ZMIC{hDwxt_<lF%iKMPmD$RZkg{pi#rOANq74p9q46bVL}I%;`)>MB!dxhyz2=M410tm(HMS*s{MtcO8UVNO7zOjdwf$-W$P#FO5{jJt=KwFZ=JM37<w3lteD@5P=5|H^NqX3ZIhxsdVL=jaqi89$FGbO3v9SjXx({2;G;PpJC%w+}J$JF#2k-2Jo&-N@<1hJ2~^wuaa+i(0JH<rN!z4Cyo!pd?~ae$#kRTIq-pq~k&n<ZwK-IEl*;*rV!zmVnd5w@&LAEgC?+DCA<nfvSRkIDHSd#hdC<NNS}*EoK*z1EElhO^kUw6~$wI4*`S?!Z#bdc%QFy_<2b_;8^$<5|Be4OZX?X8=K0c%nfX5pHG?%cWRGwTXr9bu=B4@X>KoQCit*d<)N$nu_hrU@;2oYMKQy6u<M0RM8%V#vID9a`z9l_LB2Z$8eYJjcPe2g6UCKa#jev|@F>Pid+sU|l&aiFg;S-j^bx#@RZ9K<O?+I{o}P1m!%UY&EY?Dwv!-fjbGbCb0ilIwQyE6brMNc0F|FnV=22qUQlVFH<n$vE0uz5jm#A8+@Z3MN!c5`j7-5tRKoM>ME`-`Bo%*9bgD;LBEP&KjNyD|{%Mc2&X%T}UwYt>+`H=~c8sCzH&E<+514}PFVO}wH9N~UCQkKge2QR!2)Ox%mS)_E1?gd^PJHBsD)IBb5RUQJ^@?oTGkaGhfSl+T|j6fB{tYv}L8mJavgh)2TFEd^?EH83bvRE_xst$-XiOd>#RYH7}pqxySbuIz>aI*>@2tya%X#ykYJyW-DfE11kS#j5(7~Q(7iLm)k=Uf#4`u(-5%~fuT-E<SgKwZILWQUpJJI5ncZnRBw0zXq@zDe7;jbSo1f>^-r_3d_PZQ6HLWz!Zv{;}vHwj}JKHj)5)&S^+aa)tz_^#KGhU$PrMa%7e1A)_g(;{SDqRYWWZ-QZp7*#pu~cj?8rn6-IIwz7+wIf}Dzr~_a)vaiH4zWeH*izFE!@p+ofe>a|DDp&n<zZOvLZL{e`7|?WD+MAwgFoocWd=EqmFhLT>%*<Uk+F%L)0;Xa3I@u(&Mx&^Tx_ZEL`ad_CtPgu|i3}_;CXaL3F!hcYxAf%e)a+K_Wjj_oY|ednM>I{q_$Zff$YL8TB7DV^8i82o7ya}s;`+QgE&kFlaRl+Ee=^|yae_$=WMuX}dUtBj34@n>M2y<YGBe*r9P<^Max{171kANECbNS%)EWu`K&D*TEE>m?UcbRk5@1f(apISOR|YRHR2jP+<h+@UJS&V2LE%lw(ftuGPitoVq9_tFC<F~yDj*YRzWcB@kua@`bYij4sEm+cRt{XeqT?&vbZc0|B}(j5H#*4+ak3<LSFQpmXq(u2Hwga3=^tmoH??)$<B&*RX{9_#>U;sAYChylPnKsgVQ%#yTzhk#{9^xS0RgiTJbn*z_J2mkx!dBQ{}ziD_yly{;|=uLDN;}%c<${;=}mQZ%<4%YX0w``LsK1%E0TjTmW!ULrUY>+vV~CvOLYYYBQ7@^T8q#}=Vk#AO1h|5BC#;4SGn|)x%rFGw*zT-uS)`!&@VTYHob?dm2U|cfsv>{r&8LoJdfxe<r&hb4iV_a)iqO_0GCOi28aPLB|Tj51(F=?Qbr@WXz2>6rOvjT16fsC2&cWbSyw0f#vF7bEgqs$TKUZ_x`|`W$g7jj$QP^Ve?gYPVw6zD8YQ@-a_w-|!NAO^2dweJ%V!xwF+q7VGGvP7o59!~s!0@fAq9ecoT}a5E9r^=^woLDg=&t;!&H1~P95wPZjO?nDJ0JcZNR)AdCj;+pM^6Lp;3|X$bZ@!RJr$5VvmURAGH3Z($D#4WBQgvpQSNfh$}*B!EC7ibpU%a9ElCpLeRJ{pC$&h5~Y}58(!X7B@dy+r{b0}t-$Z;i1L-Lq9Jnesu~6fOqi)0op$9uOQR;mO-Q=+k8s5vDWS;J^XMoYul2orG>t;zD^kVKjm+FOi=voN2}l)`C^29LZpEyMUSUf?(sBl2dE8aGo$7$c0oPZ%iP>>r2r$tBmisp4*CwkZ*+~fr0KXY;M-U~yY<*awz4U((4K|y|1~z7YZfdy|tGInWOkam{@0+h3#&#C*6yts^^w@uTT?nUSsx_)di535OWbZa%#OX)x`6-<sIESpbEQ9CL<P$stn;?M|>en`4@|v>?EI2}~@~VTM6Q5c>PDL+4F!kJahuxJg;WjGF03zAXb`@c4La0epX>n`<!;@%uYdW7|gzO`3>$W*E#WAe&Zj$i!qP&U>Za=G1D9p&7v#zLDzgU_yyBty8xeU_++!RmG2b=x^S!^6&3~fjt15+#oVTS5|1m9O0Y$fZrIypcqSOlC`2?&d3ksh6<S(`n(O}-2u$KeqXn;3L+!y_4rIM%1zLMcin$V9H-r(c2hfs5tt`z7KZi%rP9gfH%4kfI;KR-`qYJ{^C+5xZ9Wojex^mBer5O?iSYRCVj`q`3wK4MrgtI6Fl5Tbx**B@g0_8O@;G)_E&`8I=4o#{3YEL;}>r1GVO2qJ8ILP7Uy=>(<4d5P7#{xEyWgtSb|>(IJb7rb~nVk+$^@!QT99K4i+Nxa~R)sICJ_j8qfbp+BA93^jDJ>`LcnRK&|E?Z>rJf0$02BS$u6w0Mq4NLG$HE6`<PnpiG<=DnR($CM_RNVvMU6Dg|}fAw0le!pD7<Hb$mSsoHRW>bBD=2KDilku#$zHU2qt~YF!2rO!{DvXo(KA2SsqKvP<a6}W*4y&mBnuveKiG9Q-whdAXX!zTc{NY=`AvG5OLL&R`%63O|0KFU7h@v0->Imq@bQob(n{?YZ2aWIGe(~DF!W@&++D2q{ZI?xeqk>L)RxJ&=qb0l;P?%hrrw?7}D?1)h4haW&0ba6~9K%k8uwRph%SsWCz7vMV=894S3sqd^2++StNW7An5br~SHQDys)>~1Ym<$}x`T{APm?`H(f{076si0PH+rPE*f&E4z>U-^`jwi_%3@y_vazWOs-gbCArQ0^%CnN4Ho?c1{`~Gb!i)SZ_t_UJ-sp0}GlsPY&!QWZ>FA|nHJj&3@j+JpO30|o1b@r|;;T(@h{V~0c`yMgQ1M(w)eR?Y1hFf#G;})0C9eddCFvYbnk?Q|z3;H=OeD1^48tO2p*kMSPlif=g)x^`##Y{aE89>`!$NEZPm@jj@HYg)&=0jn<bIsf#KFE>fDPgZs2P?I?pspKy*E69mME;Jz%;+M&h0*!SdcK>ypm}}rd=xxtNu&Tii@Hp`{?j;Y$H?0~5YWa(p0*RUVZnE49zk{JRcT|r)XV6>^&7Dfa!n4QgDMh5Em{8U5uYjM@X|b^5XeLJud^_CBlg02W++|P{_$zVzTs$5{?J!Z-U#=a=M2Z?ew*Q?hFid&SxUMk=@h!m-h1rgPgNlMH1vS}{N|npq6v%z{6cbx;5d?WVR(8BIhQXP$n#S_X;6yDW+&tfBL}(FElE5p9F#YZY8*jvOcnvHq42b#Ge0>}49{YLkdy(G{-B2OChpN!wg-0aJE?>*Kv@4kAW6H|{0D-h>k21jsZR$|_-gN+8n7%ZHoDz)sb>w9;jCA@D&Y<&@r;H;HaHY{v-vtqxShoF5qA0W%57Wa(9p;XcY)gk%i|$4sQT<tJf*(cG#I=U5rdgc2wT-4_zO|l?dd~DQtYC9ThQ~4)PPSHYqDBes9_|Amb5&U-7_uvK^<BrOp?O~oDniZPWs8Ky|s(lHGm(xMnm$JRIOPrq+^56C9RVTA7<Gjak;3l*m2<}4Z%c$`2)X@c09zufJhGdL0Xv}2HgCEC@B58M^y*7oKsi>yNU~j^*Vzoh<a}vKuM?1k5KgvDL&YR#m0JW#%*Lqjh#FP??ATCy4-2vL=s{<6jtOjh^EjSLoz#6I$bp@7^S#E0O2)R2Zef=xP9ZVu#MX5|IX%xnckci0MoU>Zs!T~y#fZSRe1;e>x3j;h7(cshCm5Yc6ZoVD=M<>{&?n$D!UA$d3F78c<?hiyhKJ?Z4iUs<Vi+i_^DPn!%?7VqC5haGW?CD+A---ptWd4bvsWXkT2wr^C{4(i^Oa0Q9Q`DB92`pzEdLvEpWu(g^J)#;0%=^)0f1M-og*WZ-M?=a5EC!R97vdkpq(Td!$wdh}{?D>mWO}Wf>kL(Ea~<2CQ)D>E&@to^|z0(kmCCyad8W56wSx$id&&7O0Pk6a5J8P8fwz!`u0y`!gz2fN0;ZOM`8(cN-`@7P43=`!d68V2SP4e+`G03(zQdRR)Ye|8Fhy#U2z@4;=*Sm5;07#LF(Pars3q@7*j1i~gqR$6OC7)1YsGC-&1HPNxx$Q=)*~8xOvLip^py5^`&J-b!o=xkF26OElg6D0qr43)_GwTYX|+21r{H#ywpEJzl7RQ>ol}Zzz^yus7BGxHRErN_qoi^X<PL;J+3ojVqxjvJ}YcNa6G3bIkL_Y)=Dlx+)rRw8N}<6xl8Y^S>04gcKcRN3##K8T`)JU$qQvhJw@Xn(ZN70Ld9L8^iTno45K**$A;K;q88tyMnrj>n+0wW&hgx&nZ7=b8_K_1$*=^&rEnO6D;rMr9c3gLcDEMzBEe&=<vWC7zr9iS~=fTkkHYL<oBTs?~|k9zkTZSctQeCCfriOw6-u-A5(D_zr}uN&<^KpHJry7Ohw_{VqT0<Pxf#;=^qSRYOH=Mlo_=U@h#i6z=B@uR<+k3lCeanD$JY2gO`_Scqv9B7&=L907MMov(EmvaD%<J*#|T3=`s-_(Oi|;AO)|+C2+7@v!%;e^LA5H4r;#9Ifsq0UB0bmV4HtnTZfD@V%~p<*<zMDQCse!w}qTotMp>sRaL)Z<z7$QgMVZuPIMJ5(Dn|#{O|%@eUUIfZWHNs{DeDB$_ceeQ(M{D8@Pu1;3ZR-v13BzGwW7~qr~0Szy!Bd*vp`R*adO**Rh{jgkJyBWRlqOk{537zdK8iT4SU3VHDwx)D5Bl_KV*yNK6b^E4GoPGyYaM(8#LM9@8J@aP%Zc`Ai2~rg3ym_0|HIBw4Gy{6aIpEm8fH^2+jy#X8q(8kefOc@?XEU-F8cac`d6IR$z3B)6y3^^vV~*`!<kmz5oj-+4?FUKM|~Egm=Subi~DF2p!#8_<l@emCa^OK4ba3}}P{Y2WoMo+eqYn7`dyimL19b`I0P`uY^&o@6}8A`3R|%$2@YPv%Lw*^l@@NwWs(o;$rT)^Kj(0LMfBCGq-rT5I2MM@^Zm!Um^vMl+twOr5xuQM}qLs<>(FM2)RsskW`RdP9XG;MFCZIA(<uC7yxI0FhGamTtVO+GP6pxm=>z{DFoJ$)qjVq?`tis_zd4KUz#;e9v?G;A}^S^C*#sn)rVNjDAoQGW)LAiPbf)Ko#Di$hm8ODvzGfJ4f@#<qH5d;_3Stdr~J3OTN_C;cawm+HA&oX0Lq?Q)VBm(VN(JBqDtm(khJJhuyjM3iELWp6ZPF16Uv~AkFgF#$P|A3m^JgP1A`RfJ?5AA%eT2q+sPIq=|S??1ce9v@P8V8TOVP%qFiid;Bos(7)g;J!(1ldu)BDJ-l9~o^CkqUIH7d(pP?*r|ySmn{vco<GKz{KwD+p2&!naw2gin*79mE-)$jMvp9n=RU5@pr8X!5b0)NV`=ANnmoh)I-PC3Y_Koy06-h&fBkZUDsCws(w-i0qAfeEl*0_U|5QhraB5K+N>78eMwTtO8f=P%h1D->4EG60nVd12%(YDzY2V^%4PyjC)mlt@_#>pCu>|uy1u}eKZg612`J@w1CjpCEPRwVmLTpuT!z&?K{4@wM$F1MmBYPzyRfk(-Oo%<vsMl>F-Hy}Wg!F_z^r(A$bPB1Tu^<9NU(SPTCVZ;x%s;5i*{s{?R0~TTQ(~j%WZZ;wXWJ1OnQ-=|Wm%v?QT=I5vqm3B*YF4keyT{<nBa~YAo(8JeOMPXW2l134{*+7mlTu7gI5V64G(jV(eu~!cV8jsf0qsVmDiyw{ztFg$#bQndG{y>F=<UZaKgN<kiKQ{fV*|i=-!1yFFvxP$bVzE`3QD0^OKE};DCdn`w*iCXc)>l;_Zt8s?8tfUeXuvwIhyItt_&s9fqER^y{If8F7Pk66*6a!oRGJ-*AVvhmB5y_Ch;c_6{aNs&jt=V^13B<A=BD1h(_X3<AKWN^O_lN6hCQgjgxXV9wa|jCI0Bf0q6Mm)4K~{>qq0?u}3cZc0VdeK=y|L16$GHrg8nQvsFqENRr5Z<C@?zC*dLv^UIvtBn)h0@Xg*SI}KJl|08#{wtnHs&?Olmq^+e{+2OVbchHkcLN;XQ(bLBpa3FTkNrQLX(ltAsb=KBdyPlERJ9%8%y{X|#=C&EtdGLZ?lJT|Gwq*Jp)*^kiL_%PTV&*3NS*KK46wA0G6F9m+{Q<^qwKRJ_YqbMHN5Z?psN)B*S!nm86abEa6#hy;h5Y8rQ-;%ITDvk3P<+99Tnq;Pb|mxQ(MIt;+rgw&>a#r=E=oDQ(heBzrF2+rfw8u0lXf|m{j?Db<?>7pc-ag*6F#f#yX@%TjYcyO;C^G%p$!-zlqu=mnPMGDZnd3z7V#1@y#MgzESUp)QOeU3nPSOKI5hg&DJ!}l_d3_ftMBL}7d+T&&%7YA`~N^574h-U!0aP5B&nK%Qa-@j&Ej+P_`d(Xno>9yn_nS#(~P?IBI$s75s`k4l&XQKL`3j0R3x<=TnI-5e*m0eOgDb6ziO$pGY@S8q9(`f)S`t5unEWkUW=j;tnI*=?P!Bb>8Q+xy$Xcv=7lHY0@#8=^g$|)<EJ@`KuUVO*7{&K!?&tceC<N9l73NmyrB0#CfS-)N0M@JG7S;&^-C=Br}@!L<vR=LMPYf}>OM6&tI4%Fr(}@1`x2GCMS)VjKJ42^v1t~=w`t+QpIZ))Os?L}y@{gcWvqWqS^S5;Ff{_fZ=9sy5L|G(6V8b5bzn>(_Oq2p^9iyj#iKE04GqU)_9AGN-cy8KnN*muP|V7S8G%L*N1zfaMRaK0Dx!*?Ww1L}=9t2Lw2_6bdr;fl9twF~t|I!TDDuOaPn~)#y{xa0$b5DMM2|%It>+p_NkG@e*LKJ_vq@%_Vh(Q;`A33fNF%<VshQUuo^9i_5>P)2VQzOh=yv3TH>fzZ_(dqcr9;XpVOeK^csuS?!v;1^r$(zzr&0TPX7N-=I}N9ej7We6wS)FU$1I{U1!`!y<r!^TZpH*>@@)L7#{L30mZQ?ObD;CE>;&M45rCw{Ol8v<Nv9&0YT&sTVNdIMDQnpPO*-7!{U;6%TL;>ta)!&f9LO%8szu$`{urtFd5a0pUK_l(^j2qWMo^ak$^U7;4I*Gjq)3Ukbny3B1BK6ymhzZ*PHGC=sPs9HnaPUOP6Nn(G(TxBwLtuVsDlQYE?HmcSf=eIcDR)jd0iqO<Ww}P@W(M?21yI=a4{=#Cu@i~5=5qP>2lBDA>RILn2g?G%w<yYvDe?nJM6Oy-j`q`83*3iY4*zy=9<MZ5Pnzky9xCa1V<aJRtPC^w^p*uyfm=p9n?S5TlbeVU9bn!<sl|jhLra1D~C{UfoS6fMHc|8n@>|g$s<82C~_T|^7dB2en^`&_Ib`aNjCnwkQN(Xx`y^FziO(Pz=esrKhPE0F1(6Tkx<{~n%akpm;KD}0|iX??^*$#cEBK}W!hmR)c@BC$Z5H~|47s#S(^|Zyn?V(;-#pX!hmdODuhRhj)SGvaaL!YgFs*}dX%yxpbTMCA4MJF|20q=7&a=WR#4+sSsIgDw&{X%^TACFbs#_83S`yj_r&}(3_WRJc^gVj4u5$|)n^bCZq->00#IA(yhrj?|0wtXL32s-`2WHev-(bIB4=~f82PJK$ypY(Oo`bxEOG&ob#a};-6g-eq?BB}93nx4@X^m%umZG`rK$fPC1|Y*42#t6mNO_800Tf5#J?&I!%V*xz!e9Mpds$z)+P%b-DWO@<i(1Z4as505uN~u&rtGG<`NEZgspwd>cD-j$uIZRRs!_P4;<$uY5t)k<>FOde%oZuYmU**1^PL#ROK3?qQBb5txatzvpOn^K>8acMe+l1(Ki=%#UElS`e4>bmZHCQL~Xmzb`Chm0t9thYWLiShN+y*qd0h?KR>sK?&B%ax=ElU#HLayS0V%Bz{E5R(Yzg7Hx5Kcn7=*ChS>=Q%_C3?7*G2~*l8gl|8LFy6iPx{xcLpiBf=zg!w*nockiFmK^Z0nki$o*snBbnn!tMe+lRyw)^qJC1j7mhtMwQ*X3F{v4d1p#7tAwkTJ11bp9H(G?&SZFFDqj)J)`SzUS~IME@NvULhYDKEA395p>FljrBc(Jk<MCnh4S$B5%J@^47u-G+Q`g61(Onw-{78F-)gMam-Z!+8V4harY06&ZYrITqPT2Zqp4g4l>D>X8T=rAiVnhyHKd|Gpy|~G{T@2Uka<|5H?B*XVA6R2gWjJ$fV8_O-cH5|8X)>byXX)kSm_U$U+ud!4mD(0%Iv22I;|#2kXlaauh|;cE7z`dP@s(|H_jde26M>tr!*@LfUNt3+D5KFUg4f1?~e*-R}Znv{(wd2p~>QZ7=mpfsq*Rz!qRClXg&7dA6F`>2GL@qfVO;LT+9dX_^vr{Emllx{ga<g5u6>#N-h8-hffdKlu*`itZ}tNJ8iPkqs3lWq&wS02pR=~+HcfXIKXm$$y_OYyjt_s(IJQI>=j1h7i-PWlh-?L0?2q=fE6@=&04PzLac}GqDm&ufe)S4B{jh`Z(Za-@1IWf5*UL{@`cvCH|VYr7jeMo)wHw5k*&NrsJGsTFpnu<6vM%@4=ZWYJUl1)2`XJ>oC)I;-%L|ID^Tbqh?o`6KzBx{8^a-X+ZQd?F3#*_%3sVa>_jW9xoiy$1*8I-g&sbOpSn9%s8BwtjnTZ(HqCHpN}*?1q{2r~F#x*in|uIPelzS{PK8OfD9pGGvHL+=|G3wqau`e-enxIcY)Z%njrfzcUL7ZTtVP{8++{bcb~v|hUWN|wkTWjMAhm0Ggn3*Su>Jrj5R?M~+N^XPJ0OcFZ2*{(a*-(L5CBV4v76_Hy<rN&k9=E$T0;m<RGRm}+Yw19z4{<>r<77gc;yoEWVA>S01N;I$N|RzxB;&5l+Zu1?W*hx@77fe$bjRVSMRRQleZSKZprWcC^uy0Ah+d)-jW;j?cCekTe&@--NnyKad04em-E$IsUB?5`}y{3H)W?%LJf-|c~pPGzj7UL`vrliILltYO5+Aqf)5(BS^GX+tc%w*dr^Vq&>9Sc&hG7-LJexFt$XD9Z7-|4b&Q+RjYN%CwarS|;t0{DX$Bamjc?63))+nTVfXeZ9lQA~{dKKlx)P`Fb<@?~cdL$>71CA?6~Y4uf-1^7>o}BjslXLBLQQM{6A=Qt7%42G0)>c+hzpSOfp9X~wi~H)=(eXu@8{&F>{r%qQ(rz4!bAM#ROZb#>WeNfL;Ij-S-R!9&o+O{*Xq)3zU^l^$UQCtLfGHFLsY2?gspyP@9(p0Jsz}44Y=?2V;1KhI+T=-DOSxEJMYk7;i<EwOgkX^WnzRNKrj#wApwz`a?TN%R~)IS)HW_65snQH7Y=Nw4UUi~5h<{65TnP_q^GY;+elFhx0Rv~j`m_YEU1m9HsZ#E%A#;8i%}08E5u0)1Op?bl|+y{yk2ghIMJc`2&rbGSGkX_niqr84w21E$cH-3!J?T_@j}p<IpWpz_I8*0bhq~7T{)RN|2&Rfb9R%B9>}Mh@1h7s{J8mX^7p^-glD@i%LkwK&wG>iJpOk&eHFtOJ3JHT(ml|Foy0^gT)1!{ZP<7$l?la!2^167>H~G)9#J&hP!l8?$8i=|6cZRlF@ZyZdIeMg%d;$&m@E$<mgIaikW@sLij0TWmS{;4ONJ#T4+SD*cp?+eQ+K}av~53Yl$a3_vZ6&z(-`oyHS(6P4_}wHe144>65UsY3jR9_EOi1{&RHOGXd+NE!52>D^|5QCUtib9&*6BNF>6b=kL5zj6SDNtOS~+?A#*D1`Yv-Sk5wv<DSu*BAMM{96a;Zr{d~K+O?tf9_rxd9pl`%8udt4_#ziGYbZlH)L#k~yR=4xf{n`Ke`uAD3dOjyF|93fh(DTvrJdgTGXW624?CLV*<tgbO5TsH{xhGca%+FbPyE$>HDlU?*O>a>otacm3ii;?ElLoEM`FZ3R?vrO3^VR1?Kbta6+q)I%q;n8f-v+tKWK|~wAE?h;b$ZOYj7DMgkY?yuH|5q)aX*g^=@NqaF=cO7)#0d|3-{MmSwGHndT#spJ+9N`VHD1;<*cd%r%8}BPF1OLqEe_vp;Uqs5|Y|>M@^|4$Oq)y<!K2?tjaUp6(QMF@9Xb>_P(&S^;J4v_g=qi{<>W2(v-1WGF6D9`0_JC)*i}PuM;a&LmUu`iWb5_LJ!2Q-yLITFLTbn?Mu|IzQ>?*&R3oOyW7?ax@W)4ACH}VH{JJ7&10-%@1Hq?kSROB(BRlIj;;lhbb(mxoBSktPTRJ2uV2NxKDF|?d&jt$O_g(Ln|sgO-G%IZa^3Wp_w_;5wUgG0xp{6(-5I;+F>_SaCEtG@t9Abv#O`e~gA6v~=L%aDH!%YO61prOExBtJ5yEd*Z(Af+)K@MFJ2V~vEpPvE-HqW{N9W$J|FOi(C?M_LYf!)JAEc+2F%CN%nDkEirSTq`lYPLeD=afh+n#;<ZXNHgKf^lY`95t_nQD)5Pu=4642i?p29PeQ*ijG#aeWR*F%NS)4W-fhx@<jCM0Ia^ha5dPSgh9vFDS6chNaPnqy)0B-=i?>*kCRWb88by)!C~zW2a4AG`nI`6xBHDF89A?@VV1yapxEJtRjN^=XuDr7e&q01sO4>NQZ@IB1tYHk(d!>z>p|RN>fRc$5aAXR2~3;Lge7Mz@lWNQH%u!IFU$<52U0d1Nd&}h*2d;MO`pK6CYS`95i@fLo-1I5<~$!HZam9RuTo-q0x~lF{Ta)0TAgDDU5|^L1{!1t9V>6ti}Q+ARwOBI7%4MIL9e500IRJP$3a94-jA(Z_DUC&y^oSb55X^@U`5wJn3DkcE9Cx53a;9Q~uHHsn%<E_qE+KeAs@zbkDkNZR_s$u`mBCW7)m>te5`8-<hG6>sr+<Ty=Z5S>>Lt^~buqC)A*;<GP>vUE5bTf?8wu@8zaTAy<sy-?!8-sH+HzKr$&^G}@gRXHXd;^SDp}016pccOT=e>2T=~Gh%$Sy)VVA-CO(TG!p2?8)+g+!HH@JA#+osPjK03tkVCsGKV$qtbb9SDfpN_U+2A*@p?A&Y;{ja)LHdTujWiK3&;ix6i7|5NKpzYouIV;Ni-egKIddPC2!MRrY_#Ci+*l<E*-Uq)C++=<W^Vpc8#6WY@a{BFLJG&<xXj;bd}`uE_26NcRAnZ2(gH3A&E+2rkcK|#h$Y@z5iBDI3I|ik055$Ylw%hMzMA^3CnS(1(rXo)K*KjA_6T16JY=p5RHw*;dnF}5JfGg@dM<SPsY$X!Ax0X+FYLmT`a;YDruw8m^)U$^#`BnGB=&MD&-v!g3Typ`J<QsgigH43T`p>e)J6{vAj0k`3ChOZx@76?MmCAuL#wTX4qqz(i5E%=tKe{D4~>IdMqGLhIA1afT>XsSX=X{H?W{EWuvEwjWOTF3+}Rj(j;%*ri3x+JfZtMLj?K}86nX3#@u`L0VZ?E1kRv~KHqM<IVuqr7tyeu^3<?CZuIsE9`BqmXm3#Nd%;DwV%yi!QC~Mh=k{TEDXK4)`!`y1h)yf`OWBW@n&rKFHoU)0w{|gyE5}+_JofOOyNBN@yg$94Z@k>^?br&Z=zPB)+21$JCm5<bOFV6*JLmW0%?%@-qtb(EgaVT)M`l#&Yxl4&Z{RN~+bP!R{;N4_290(50s*--GiMr3(f=4l*a_&l|AfqMU*TbUMO(q1l*fbb)__jls#S{!M5OY0%3do<KOp>Pn@1d;c!u&`pmCh6TA&trt9*<T9v9qzfvW_ht#>s{)c6hjzlpuw`FMft-cV)(1`mBYXrwbo)j=Mo&amdz5xUXP{br4SbY2rW7Y&5FK($>3MD55WiW&!<jz^!!R?!Y2<e030LnAGCfe&bqWS=Aw!5AHz?s3s~4(43e<681|WQ`_i2R(D%{?fKy%zT|;7)^R7;7!^}(<rBEl)HGlE{Q#3>&MYpteV4@?PNj6B<^ZG^FK7*r&fuUB(;s;@hLKpg;+?vn`vYbVCy--m*rLL*~%uziL4^i+e^(CGZy-(kD#xJZX%k_Kv#~HUhUf43i6^1eoos!Y!#*v{e_R+ib{9nml$}4t3XZ>udLaGQ}D0b-B~)~5-R|swRrnH&lit>kCSI+G5(%nFsy+<;cNng3^sz`n>A>1`37GgtjHeb{EE(2Dzze84CjP)k-7~DrOp_`hU9U&PPpw~gI8UpfN|ui76V~~=uuyrz<9Q+$2~S7mUKhcCKu&bDho#fcrl!UCw?6a%3Hgk4+{2M7`p-+c&jB&vb)SX89;V4AnoyQ<Sjr{H>3Rc_FK683wB7iLHX@~H?Dm;yc5kJ#2<Ix?*O6#s6WSm@1FDc{AHl}q;n7rh>@)F5Rr{y(a<r0SdP)e@|akDLJ(2zZptRUDNm1#T9y#Vz-Z=1abh*IV@$(T*R6{Wemx9+iJ=W~637Bs1kqtu)G+KgDk%SzJ@Nry;)+^}`=@2Oh%Z4tv)M_$xi~qKXo@=s`P8PpL&(bWQqbzSycA{6>Ayjx{#O(J|G6gMjvguGK5F~k^t?`HW0rcTE~PdV{?}|!zS3XMx)IM`eQ*KzkW+B~j)<Cj@4xi>yfwN;=66MAO+Pzax4){WRGAGe+MC^C658mb%RCfM9xFIE3qy|&qHv~CPnj#nU*AY4G>O@gI~um<MkZ2LQQ2<L|JM9DRXwM~jSZd9=?umAoqTK8NfhSx)@*~~3T)DY!e?`=c|u#Ia9xH)>lSr`QUl)9>n3Vp<$?NhUkHBL_6p#0n_yWpm|iPX{r}4$bxjp)FM~u%AOVYelOgHd=FwTPJ0gMg#c_3Fp;~aouLf#V6$9rjUK!jK9p_5A2P@Q#lusv6#WdI-foPa=pEu%bAj?vG-v#GA(=3TCb82G*sn;U&!@LqOE3B|y_fmmntg@R6$FGe6Cg*<~Yx-q9+Gn^^7VWXC*SCte0<+Wc32;gCD=`zgoAB8kg5}sX`9+;GNqL%J=`Tt~gB>!n4iKO4e?hC3AizTb>#z+wD#KRSCT+0L4_%@_HREK1yjA@i`kIdxzE^qYkIj_MN2*pQTM!u0T!25mX&-j6o&HwdeG?L%HLrl44g^Smm5%deIqbYGg3m;r`Y2g+XExj=`B|iMz+aN=KjAVDa@XJALo4-S4yl){iroeWnfcwA(E@{Ym#$ZIjN?hekH?~-AyCDpZs}2MMfG61WOrU?dblaHI4*IyNwN48`y88l7n$)eso?9T<jD>Q9AD>ih~?a8talYC$RjWyVWO7ZQ*)fAZS^P&AePJbVq%;rCXkERvPiF5=5HLcs0OI$y8lRexy4s!L%oZcX+|hOP<Dx5(8Vzy_86?M9DopM5h)W13<F`fyTfjdLpSFQZf67pVe_xJTNu_Qd$RcAh;Q`&+z2=;>TwXA>t6F2An?~=AaQ*&a8y-F7UXCN>468(J$1P;^MNfeX1tx9>tlXR$)m3`&0WkFAXD*s%5SEt`@{|JZ&><0iP(X7XaUaa28D?v>`3D5%D_1M8vXH_8$t4<<biqXWerg7#VNda(8q3yQqH#d@tZSaswqJ;>q5wb6ox}_>i3XvY%fkh+o}qEuZANC@e+qzY;pnK9BvMry4wu)mCoL@|J`e9%dq4bZr}V8!~hmB>dkV(cXscAW9PdPW(O#uR(wzh4Ye09>98#bF7?TM?wvN7-Aw(bB9qAoBNR6=Oq(_Ia}IS3`OE(%5rR7k<=n5{363Lf@D4$5U!6~Rx9dp6Ok@P)^Mdn%Ja+M3LWByAy@8zFYq#Pdu@U$U?&-sggry~DKjV(ctll_vS3xWH_Y6buFOm`0sR)O%{<VYLtiRF6(j0ys3~hPS|AvdqqKlMD7yuvb!pk(WlGJ*}^SJ&Zv@$}~1#+%`^IA$qkl`*au78i!fWo3+gyH(H%dkDIU4LHMPzg!Ee6zy99aR0yn!a>`(1fwJ8l47M9d=8%(ic>lwK6kVQoJ#t*OB-r<wS6aIcYo_={oxq8jrbPyX@axBZxp<BgOL;+_Ph$&j5j|{Q)bYBre~+sIe<6dqzgdE}s!xE-?a4N9mQMKY{`FeB{nw^`HB11X>osd97eK*}o$D@%9&}agWC;J`y$d{Vop{6$c5Kp3`?2MRM3a!>R%AQRZ5qy!C~T#)m_J2KWXz1PSQniAD9_^>>}OOM?*g!s7`HSPg+lAg~%@IqGXfsqoZr5;6cD<ol||h>cxZe(cv#y-ORheMPxD<`?XciLv8%w6)P&{Q4Aau5E{VoixMi_BXz{4a|`NjGAyo7xpUXm6JmR2cS=a6k;s9G)k>hX*KA_I<hFVw&ZedR-~D1(q{D|g_1!8r?DP_1`t=;@UVY3X(#)or`K5;I!GZh;Hf{S35A0iFMorJhMo_+D4^7PHzt|jD-K^YNZtd^Bm{BhUIt8aB@#y_QL&k0qw-Hh6C6&?+U6mOx-12%I73NX=bdOO2gT|+nQ34`Db+S-n$@K)Z}ZUPyBp=fQ@EYf@j;X1KO>}_lLsRmzmSY8lJ7(c=yu*`QqVgAKgovq0xIOmVzCejn#bW8s0l;uXH?O??`1+KI_SL!Qji`#KvehhQ*9BfK&t0GW(zesOksgBd}l^?sSM?!b%Lw~GH%m*6ypEjzA$5<%rNflfPu+pjTO?Vz4aMR4+bbw8<H@H{IzK#NE<b!$<((MVy1ph>2qk<+qtIjIcl<|l`P^krj~nqke+m4jay_pu6SK>iubakmx=3K#>;U-w+SET_UeGlTmN3H68~TYurw-s;hMr=l<Y^TYkvh0Xxw6m$zzQIlAC<_t7k0PlL=!^JJa(C=NFIXn@ic)zN#j*3SQtcs(@o6k0;^I`NC_vUB?ykiI4WL9cIQq9{xKQbr^2CG83oe>o<k+HK*CN^2c?lgPsBTLp8XdZtz5%RNO`AduU01{kpZLL<G_fM42KJ1K!{C-A%=Pw89<%fl}o*gE5G9PW^b}N_UmBjOeHB{&j&_#{+bY--7H7jyo)*l3&V4-bS1F+yDY!9f<Y+2=Gs&Vg1tq(X0o18V5c|WIeD<(UyPDF6~W$(oOf=-y^(M&d%=NG6_W}W>9XX?!^F#HCCWZv}t3*ou|q_q6)Hboj@Ye3H{&u?p$p}UuY~gJqQxzEU9LZWaPif9H{*t#FzcA8BK@)bGusW0h)LCw#5wAdA1LPu(;(2Z6y*70lGOf@~r?Jww*K@kV!vS!8Z;G3kVJsQnj&{zW>ro+!RDsJH(A&Kiw+KgDO8pKrkD5o~6BWLkqZFUi>oA{qyWNMW0y_a1yMx@L}0w0S=}B(}~59Wv0+=g}98dTmRP{3%P_Li^NN{gO$k3Ik@nHS?jgh`Zb&TTPMLjo3`DchSqg?J+Y#L0(0+QWN7TVFzJ$29wZbX;5}A!0?Hc&6d?5AVadP=F2i1Sa?`-&iVDK6zBzJgsEW4ktj@3~#IrEEHvtzAtzkd$NP5i094@U7jb3t(<ODw(8YwP)9@{t_0&xe_Zr7(4A&XqySZ9+J-Uxd85BGi7ujF1q*q=k8*S=|9?FjRYic*uf+*t#g(XnGR8(+`Z>Gll*was87XZi{bDi_2Ya;X5|Y-1}BZs~Ym)yOlm*?$=uRGe0F41jsS^wHXKCV9sH%n9&B-3ZaY_||_-J+OZ=VW9!47c%=V7tZ<8{}G6QM{qsGB31q?&$YMJ60BCvzt>eL<4yBUHGsx4^3OjrYKo#YQC;^eUH7wnu0Ovo6%p}sD2CWtKfW{00)PIZhj}(z_)89R+F$ACgVwLfAZhIJ-sX{V8>aFW{SnkyGp(XDV8g-SWOAtx1;=cFd6>k6tZRXC2R3vt2cBerI+wZxJEde4T{rqOmcm>n7k9~nR*n}9Jks`@m~S{Oniu^lAzGys0n84c=VD|G5Wm+642wB=gjj_{IM53v_fQDvhb}<Bl!;AN_C_xS`HHtmCh`a<sh95tIxm_696r3$k~}5|7$}f{)1hU_{Fxl3OE!na8GR5QUZ-u(t3LX?8xdf{ZO~3?lokKdPhTSXL4l7k(<&pFm4+NMj$9x9!6^dEAz!AYK`Juv0inJF#ty)6=iocY%Zf|JZRBmA`D(o3IlZ%lW;-6FO#cwdCeWS4z{UIIKNJ!R5S8ISAbt7$rcvx?a078ZV5$R~K8&-7tQ%}%^f?1b*o?e=mXLgX{^{U9wg5UrGI!&Mpv&JqhxCu6Fs_<gf}R+ajPf?N_DW)ic!#f>g(K1$H|q#KoID+JZ1FFh2*f9Z_x4N&!YRL<_OFEe<KOUzdl6Y^Ny^DWb^hP^`9uF_`@=ifp*o0M`HBq~Nd9-H6^MH(=Lra`6bQtdeGWJ^d;pthFF5?thM9W$a_9LpQ7##8?j-n!Cb=D6f&IBW`5=e4b@sUE_8xLZ8G<x6fj@3`>_$i=genE$>KccMVAuw8qmW{#Z69UX%h0X^=))?^zu|y0)A@C<D|QN9xd4SV$xDTu!#W2QuiQS!8NWpAJE=sz+{rBRv?Hc7#icRb4(<c)dd7W}sT8bl;NFgKLuOS`m>t6##!Yf-H&C`T;<UMT`T~u|z=|=g<B;E~mPQD9z&|H8B06vM7g(as(CGmZxYGCJArr#~nmDJX!5YE&e<h;UD{+qkr^l-~d-3x%*wlS0o~8;_v8}ec?COy4NCZjo5?r6#Tn<!_s)GB|xps~}o2ri)(hZD~l!F0N*K^H8AY07L!^nM>eL+rUIz>5iX7=(|1Y(mc0TXc7X}zh_xDGI`#j$(7`LA7i(;hTMc1{W2G$-S+{(1SyiLmSu%FUq2Irbi(RAgzl>rM4FxjSh)M*l^Hl3^2_eyI15^A_jIReNz9EuzsUG_YEt!FQw}goU7U2+0)B91fP_>WLT+81$WN(wAdr*X^pL#xuB<2f`!_?0vs7)a(Q9e~)56Wm1+vB@(yeZpdpom*EAf)id-CJWnQbIXolA8e^M{(7t8;h8|PhYw;TAC2hqonH>H2VWC*h>P-zx!td_=R%4xr?uoEcf*&~N5v<5?_q%~tx}XowXTZ332+Oj9eePnDak{GT+(N@tnZ8LOkADy&uH#AWgWc1<ZQm<vI?If|940ffhJ`+_Tf(oq?Aw|;0iri`#dZ<YaCU?ebUCjQTD}zdAbGZ%^my418G#8Svu}IAnS?2HzpJIV{6@{jY>w`cd@nOvceHic5yG~>T%>uP0DFMP`@;?;M4x8hbP0?kv5R8?ZY_qNKdXnDk;%ba${(9EbT(ga3|IuMrORk+>M^CPDEsblmq=}7bYbbYTQEHSb`B=+lkSSjV@$?IZQ|id>`e~n&wqX}`*duNC8p5wVTTM1_=@m`7q@|21MWB-$Zy!Ah3H@Oyxwvj4oQy^=mI53QKP|_6g2{#$1AUxtIDJ>o1i)|<4a>rWOAeaG+Kbyz>d&}k6Ss7tmHYKzA!@KcGs0-XRO1ybR^b!e~YwCLh=T?btT(_@qEkI02yhJqdddL%}2IXK>72%{81(i7woCW@Zc?&F1w#N$5w0z)ds_ls~~bQ)|Ioo4Lp!cEcdYy>_~otbW<o2FMsJ*3Z7ZfK6BTD7PW2hR$o62I<J9Xxm~oKeYjgo;JannFuH$1R8#BB8-u*rNN<aptYiLF2nGaBdu|CTzQ=6OnD!9HR{}LqdU!S9$F%{FmyH1I_^#)wU3>bIwpB2NDqgt&gRg($;#0ZIt*`!(dhZx=pJ`}Nwi2~JgSt3!DeS<hWBd`7qbP#OoBPzA%r5|@xk5=K#c%k!>O)!#l!(<F!{%>D%P5+U3yzF8PXb6kh85cdEDlu6E{P&vix|oMV1+Co8yA1iUy$z8kCVm-?6u8Lydz_IDeA-aeg(E~jL8^ayEhmrMy$%1+%2}(b9!aTZ~3XCN^o{!-~qEUiDd*>!wW2wqOQH|!FG@mVJt%Q(h|2+)AkYHs+`KV9`OM(Jm9;<j102$xqG7_a0(|+FJ6=kp(?mvBP41JkWy@1h*NqX;KlMP(}NPCzg9d6icq%+O_QYwrok|PmV?9|V-bf-`&4k{o8or()iXbSeFBN!ujee`8U)k*S8{Y;BPeZP$h%`_KTF`rxoBbpwOiYPg}Ylsbp%PmI0r@#WJTcWiJgok9W2KOmX=Kx??|M^cFGkZT_luZkC2Ni{x)p7#aC=nD&9o>qwQ+&?Ah1W!a4hx0h$8FS+z#8DoGIm{7%xL@-Od(I!q)%vvxea+-XwT<jT1O8KSj&DOy0!Ew6?w-;kM$FqP-e6G($`#>nTzlnMtB+ko9C5U&|x%LbZvItws=d6B&u8O&|3o*k?^WAlYW>Y260z)QT;nhce+ro<7Ujt76wJS^)*3TZ(;Hgqe4_${|+Z%MCJ1jlr@bCUVd&m*P;WnORTGad{ho4nM^m-~!6PCvbJcS|pBr<Z}d_NP}rBwp|D<;_0G=`elJ!+OO8e6he1apBgx%PU-OLEJ=9G*$aNFbr#32`*enUV&$8vgDOh$ZRYt%<`oyvWQ}^oi*%;5R5+_E#rSN!W&2ltYw5SD-*5I<vRmVIt88^U>Z8Ac7CtE#{7zslDMl|eDaPYuMjVUG;pn0-Wgls9<kB%>scH}Qu;s$tWikX)yNV^E*7>ctITb&LO^ybCiBPi={QxiT=v&NY$+PJ)coNzWTbw9$qs3M*3EgnKq+=y`9g6ixdlUHkIDWqi3*Mh>IAAcUKq3dw?NKPQ!2q1kCv-Hl}B9;6X?Y9=~Z9!7T9kB2~kb}H2SLt5aL$=Jn2)yL_9K-mM0_-D8+SrD{;bIMN^B4%=pJmiRBCOn+~~_pj>J!<ay?TC6al%J<hx-BHI#-#IQ(2{%gIvk^B%BV)aco7(nzk!eZa=yW8GV#44tlLB6r5F%_HWi$+Gr@g9>rjvi|Ep7Jaq(cpKNFu?6{w9<KWM2mV1+9X^Hw%90+A_BL{@T&-)2k@k_(4GtD^3|eH!OC{4GI3rB5AhuhVuINTb=B_;cjAoWkZ}~M#a#@nBCWpI#A}qURB%4!tZg$&DgBkxTAAT6++*^DS<v;PbU7VoekSChJgT;zX;lZPD155+m8m*&S}pUkl2sP%uSz={RlB#Lv6OXGC!Xkc6uHAeu@^43<EE{mXVx6~aavm2)h=3tQ+s33YSo^^fu-|VC1o#5mpEdWZgjcRIp0Y}^dUcCgTUXJNHjjm=fzGNpKAHYcBc@vsdUrb-I(<`^Up&LiH1-hEklsTY(C(u!@oqAya@<8a=<dAQD79Llyh#05<J!!CSf!%CFhVMTeKRrN4zkUCtMO?hXwAaBLsq`h`JaGb*Hho&IBrvkb6{DhVcP()2`3Up&|lRm`{DICHwog|E`F%{MRTFKv`?i|5RT83BVTw6l7|OV02qo{y%$Pm>`Nfgpz}VU660sdG6u_iRLTI2R*NJnBzlKe?EYM&<XyeouVpvHh3EAUcTqg$*r$IPByN<iCGZ3UlH!7huY4JXxIWYa!xuI1OJL$_%DUY77*LxWB3j7*Bxv!fOrFoCofBSxLCN>(fr-Bdh}JQbTU2KT>y!``?!7zrNklE&4U7@$>dx%(aV_xZ#JIs8*$N0jIYcwF!9faA6aI6hCehJQF8RWOey))u8Kp#O9GgWhmR>anZ~R%al}Lz#{qiDNlJ`8Z~roip4X<eQxgCIQFeq#LXS&s(Pw@CNUcD`O|A{t7m6csUnLWc^OpVKhoU3_5^`ur{WAQ9jj{U(vxqx~zE9b_W|qHDPznnGVs4wg2vP(t?+IT|ucgViX%__#y<U`{>;*qfU55|E-EYM|_c%5BNVAA4NM+oc5wXO}&WA;VSx5-vfVy6TTRP<*EU4QyxHAt4F$~FM%-qOkVjp1=0(SKwq`q5dyhM;)toP6i1ucPFgTK+?D6#6|<nn6ac(BA|Lz^7H<XX>H#f<8@FtWUBz7$u{G}LB~FkEemi{W4dp1$B5nsA68tMpqxj;(6aCe)~xM%Ga}>zBwX4n1E|<#29vyf!xr#cV!r*0;ElehO)%R)But)poI&G>zLp2U&^4(FdX#QFDd*9R#BKce=G}lm&|#9GCp8DdljzHP5hUYfxk?V{B_f5Z+|pTtD=8;&Zq#C}TP^%P6{W;-$)O@$LJh<fWrvv4Y~Aez_f}Bc42(a*ouI;H4aKycXJzBB_87>ydZs6BeH9vq3J`qsaQJ>5z&%1%Sc+p1dyk3f>;0PXFe|$Tbwg;I{_0To$rMQXx^uz|cs~n(n#)-3PBspOfKej!u-Zws-%=rZ+!lZ)OZ`Bf2-%A>M563Q+pTH*DXEn4x3iGfFHlPSL*UEZ+Z);Sk5LHYEn#3kY-{{oEl?7SR|C9Mcg$@OK3$Ul>n$Niuy%j`}dL^Ox>r>jK+JwaP7UI|1oQOSXBR!brXSF~NNJ2th+yXn=vZ0+zXM9#UlMQlaf|^5y3Mzka6b>r5dQshW=&24M~Yi}UAZ*IT~V6!l7o{+#cZ^I;+|H0}UE%i0wm>bhCMzN_;4?%@cBaW62!E-qp+16zVIIx@Ail})FfTI#McRA%GP{|QF^#N15yl+B>qtboE4LenX5`H|@YPOLY-HXN3c_E}7nd2Tff@qVNEK>j@X>1$|Wq#Au!82BxnPHvHH^;hZL%Zjm4CmxR4<%uHtbA;qdJEgjelQh6=mF4o--JqYXWj&``jjw^j)s<eCHS0x?qZVpw!rkpRMnk~YE61M)H<3S=v8K<umRRU+pZ^t+)<<E|h66Sbqw&+}KP2gKvyNH%@8j(Np-hS8Fv|!I7c(!Qc*6!fmYVJ1Fbm$upM?E?2SBwz3409&-0`eZYKkJcSR;W}ee9MBU$9UcGvbLQA2NXkB-$M(&zt?%o|a15IJjV6T!s?;fCA)>K1~|^>{R5U5gffmj^O}Uz=~%d$B-PZpq{R_B4>g7LWU!I71*<LeLCao;RKLFrXd9K2hId$rB2^M9KE)ps#hNKD<6zxgT$~YXmV-YE)!NlIrG$?k|H?FKLUGHK}?1BF);HJp8VJin9bq1O)`V&1hFVw!X}6pSX<M8%ytQ2kNyJzA40C$?PEkoxd#Tfzw0I2@VHeE(ZwENm_W<aRHfm-rgJ}-0#$V(KrGHXjRC}~Fzf*0(jUG~*jUvhE)W-D{Lh1_HwjywD4$Em$?NIhd3ANB;>uFGz1FI#lY6+^nZ;NF5l$y8ZUm0M>>`YM4dJcCYIJ3?*yx6)Z35$<+^7<KXpppq3EWUNOgPD1xq?dUr9;sGAlk1s7#<{t650$8u2M)+&1HDTvaJy#84IQG%{>$t%4{Oe-Sgk#@<y(uxJiDQ22h~_gWndcEsPgC+HRE%3wbdHIr!bS6Z1~A@$nW^MO7{LWF67TVNz9u1<8DQbed)%umnkeG*qeA-!Nlc5oE)WFv9|;xT=TlWYwr^#go(L43+>YjKb}ht^q(qiPn*u2iO_x%QlEy1^T@^_F~euu_R{lJ9K5@7?X4rSO0vBrrrL;)avM4BL+DBxQ9HY$|tsf!Itf={Rk{0an2;-HW-_Nf}V|SZ&Kp~;p<$K;c0oRo>PGQ4&s!mBt!;7*7DF06uv*H0^V{LYJ-diP~MCOlN7mYKI?=?3T4Lp>F~uP9_SPm{*;XrbASs0dVPmoh8s!_w4Px6fPUdt6s%!5<p&{0*1J$J^p=VBNe#h;rWtoXm6bbPM9)Y&1HxWgwH_NhGQNM!x23cN{E*{*Sr<jIP!mUv72-@|z^AfydBLtN=#9_af!12P0nH(L;6i{EcXqRNDX7kf3qmqQDza4q=CkNp&&m-r*kPp#Jve<a-GrF+4lkch{|q#V2};B3BQQG9<}h_{%fL;Wbl!+Gx8)0A-J(1k04#b;lKh7=c5Gt-<xy~LDBI9*v4Ru)lC;-Q?rBoHhIDDv2w<{N`GR7ND|Fl0s53{MUwJ}&Ew;cJg?PqNJvx~z;<6AvKwPR?iD3np=*0`Ls@;Ie!^2yCu)NKbn|brzA3(h|qcfm_Dr*{eG4>KmL?aBigu2RO0!?2MU5_;+zE}yx)Wg3c7=LYy82X|SU0+Wp%#h;EpQ9}9h~zkPq;5HR`0Oq=kzrTGE$v>In-WwaZ4u+dFyd9!T-$LVih8Lqwk(3EjNr^&7wHC+tI#+7#O8)hUxTro2!k7*iJ@1(kBKH6+zbYGnbidD5myqbMqD<x3GGY!cd0O@p=B0bMZ>~7o$CG!-dGp_=VT#XkDzZ6v>stw^Q+Y(FkR{qORjxVs(xFy41zoa!F6cDcu@Zw_(r)a1zw~)M8Kou0PR4T?dia=wNU;%9ZY~Hlo|(bzPTsV){JU6G^}pTdZQ^2K6)0eTWkM{j@}^iK)9AjaOf4aiSKN#R5&wQKTm!SV=8+~!|Hzp(G2XO;1KCLD~JlmO|67@v$#s!P~HrVK|q6pszf}j?Zb)M0u`arvRIUF=tELX&*2<7(1EXQQca7-gFkQR|K6}Esud<I)bNDwv6+`ku*qJ>rsgCN{P*p~Abz=W=thp5f8hyWfs>NV;NW$&;R^{2Eq+^-V+%_BHbU${b>UwrPJeZ5wx1i3IzT>P&2V6xKFem88w4P`(c73~X&aFEK5RUwSaAg64d@A3^<X-g?_Rma%@aLj=VSf(p_ve)Z1ma@9T%8P1+_$Y0RiaYMHbp6^@(9{6aVA%%l6S?BXBAHbV=GHwZu6>0!pNX;+O>G!mZ2v0WSuS<}i;1vbL$FWdW&d#i~^>3X!QPqej(r3c+=fjMA@F>l-cDMb1)^W%$mt%5BlxifAR1>;V+0z~`1xkCrP8wp%7*vnN1SYS1*Ww6LM=9q_l1z^<8A{n7q;*S~=w;KjaMOV8_s4(*os8)Q!HqF}%nqYNw(`H^rLLiad7lWDx3%zpSc1s6S7MrIPKYaUEu<63p9jg2{guH4Ude<%HwV=Rd)qO{`B6F!7V$DYN}_IGfERIO>h!$a$&pyU~|6rDucTNb17QK|5;Ov!v0?gXo@G+rYz7NoaEwjT7cj%RMY{kwrw8RRNX>vZ361m%DLsu4HI>Pg9LV6D=)G$Y)rCHEz~T3|5Gx|-{Ln_TU!NS^YZrXHQrRx)jykJb3f4Lk%^bMMIkTF9l;&lvd>fLqNHQ@_vFfu_=c7aBIaTUWC+cORLQiY}c<-uZ$+eDR{h`j)$=VdJX(KtBSL;wWcPB~=Qogg54l#S4U5;+RHK;T8LyN7v?N<fc*p)(&euyhzT&kK}XM{*HK1CYIJc^Ng$^Y#uBHXQ%|qbtOB}ngK=APJ7eF2PncoBsjtq*seJIdPfKyjV|KM=0XG#`5!>hxmt-zFM8F@9Ad5TAwp1|mnerJE8o6GPF>;qxFr2QQfyQM@r>=v&YA)3YL;_RD0oBQ9w4VGEE^DRw01MGvXf>za1pO{`F<CCY7+q__{>~-Po+g^6_%Iw8%6!tJ=(_@0NCfEkzqP3U0?j`C?uEUQIJYLz#|C>j91~<F#&;mDJ6hqfFd-hDUu3;D%r{j%-lVIP{<z9-!1#5)HbY&Cm8QAZ#$v9f2jvPSTicGmSjwKG+I8FuQBxN4hEBeLBLnG6E`xhB}SbuH8s(}Aa*{wft|)2q*A{!r}i4BXV^r23n|v?rZ!#KTgoS)##C)xB=4NjWk;jXJjiOBPaIK$cD^?|eodC{3OQ9b(qO3_@N*2B5Ic}dy;L+;17x!@rBX<XBuKxokIcC-!ImR(hdL)q`@2D9=6_e{hcjfjQ6qVU8rg3eObVR=j=fCO`2HdfL#$Ve;Nu5ovcy}y?u<%-Wfp9{`OdX+f_u4_I_60UYMDQFie^$y=bPF(BHy}RW0u!w=qj5NW1s~OKFz~mW8;i_;%iKbq)oRzK}O@Iq$o?qjodFZNOSgOBxcBmDdq0%@&oVH=U}FX1?)fMB^GU#MedsizW`zVn3877b+fb*3ud^bO+Gs@?R=@aY+i)*ep-192crby#-}c3md=!6``lNMVxRRU@M%W5P@n7CEiG2I;yTwEGu_wHRmr<zY0ze->x6e)Y50(p5WlU1>+N!2iWgrQeQSPmZ7<wJ`_2v%nGU?*IXU&u*mrNIN9T9cX+9FY0&hP&=JGC49{kJ8>x$?fjIZ#NW`vuKBMfE=iq_vf`4|J$U@SGY{8u|-MYZSzKtI-eHeZ+cg@eBi2o^@YnQr$OlCJYBW}pPcotBK^PW~b6R3sdzC6z`9NoMSx%l9sEikJXNWC0&8>|;>afh<yaPmZL&E`>eGgSiZcL_M*)L<A_2!>&O4_ALpN{t|_Uj={kTNX>jL372cu7pT6w%?TGipvux;@v0#P%|W4Q?wDD)G92EA%2;P4KqbO4Ex4RdqL+S^DO1w(LXY*0brEd^gu3u+Bm|A7r1$qNn+U2%F_=?`2JNiQc>HJ%=We|5`;`L-CLR7nJfHY1*GRk?WP}^`WbSXYuv_wCpGk&I2n2{@Mf45E&ERSf14uig*KW;I2Cz*ljQT!o0}3{<J5>~uS#k|lFyOfHo9f>+!TvUDXYUGWAzQ}3W$Z5;?J_5lq5u{Jgv<arB@F-AXWbj7&P)W5O&wLTs^%B&BN<W-W(>Y-<$oP(ItCVBLb2pR8O-2$Cp^tU&EkUn=g!m<Ku2$<pIR4?@TTtL&7RCQsnqJkcDrkcVltHGOoidCc&@~rrH4jduiVyV^JGn$a>a+oaSL|H=YykdXXgRKWe{I}MQ#v=!dK<5Py+wb<zb=R>Jk{%K4y_k#4B476s~=^GSIEjZD4B5ctFnL2<8I(^kkqzh(|>j?#?2HVm#81l5jbS1HjA`D2-*(bb!qDL6dAHMi7!ogzJf-5u2)Ara}?6M5X4mmLFR`-4LSP{%R62ARb2py=Ma51^E?isX(AcbIL~sIGP|X*vzsq*SBWiX&OOnrXdQ3aEDEI&bU3lB~tKfMA<1W6_b#Z6H*ZOem}ZQg!IoYTgYdmI#1L6qhQv&@!aI;8pFR%W8*Pr0W6Bc_;2!yPWFGrH(2z0V8%!j$W2Sk5EUcJ;5c1nz_q7AH2wk7`B0;;bik%O1>sV3k#CMHi$rMAP)WEziE#mI)4o4!W!!nFx@4Hpffrfg+oNtH04u{>ch{<?JG^#HgV77iB)3YdF9f$?H4SFGCsz2GCSI%<nY&Z(k{;LcOz4vy!N!h^k(G&&eXJ*9uHws>Hcws%m$Q&y?h4xII|YdytwBav&GO|+dmeN?Z@JY}0ZHfPbxD;A{Hz8Ez+hYxt}RB3g-jsul~FqHi{Z|l)e+AuCDMZQryZ*}&hkSxtpH+ezk_`&d{7L)DmjYrkqX_%-!8Af{sW?zMZR&<fBUn(BM6o%u5J+<^6@ltW4&4+I2H*#iP6$H6!?TJC+3b|8~6gzuapxwwcy#hBUNN?ifw6O6pyCDkUT!&kU5CeuEQ@v9oNxSWIc|cIsQQ|xVuNM){p^g-xXzk+ENai$J|hOVHKb-Z25cWPlCRI;w4~|E(PGkgP!P4n~5ZFkq})biG=vE5fQT*?vGnRuu>F*>kVkfYnlA+X_h?ZU`k$_s-@f#OoxURZ;2S|FH~Gs6d0cd2dqrr-g1EOxfZ_$bHVh0G<<LKazpuTX(ZC=pvg{d(JAH<g5i=T{Mc=-ixAG}4jQ6#OA6P@{fL3*uHdCjXK-*sdG50<Q6(IJ@is8b-vw4xlM6KP6h`iIzsk$5Lw?jiohlmAmpT!$ScY0+*OjCNrmS)3YW2JPVsHa_WNH0T-G^+AIGG?u+pyD)zd1Oe{eK6LyU=BiRm0_~wbLiAIBd%OEefH=636U49l&$Z{4yua#DE{vO*^iqD&xgqP)+oqy8aT?aq|KWV;s6z(Pjecn$6ymYVUz^d2?Q@(_E3&kO4$7iZ(OkvTYXADTMWB3>$?px1s?uhl>X<ArQ?a7&#D_QDBpB)db$|>z~32wYbCiJi|6ev43Q|y1^GwIZMrqV74YXOtEg`X1!#Sh=96<-hskLFn?C-o1^Zb?t@?u4luI*2<DZ>bRZNEaW;-9xD8Y;6eUe8OOANp@3~uy8^lFQ7$L?|DBhZZu~83!vZ;B%3eKZu^gH!j8D)1Ew5Aev{(m}B2$~4J5S)H3s=3=xfo$0WBy<!&xfg93pIA~p0=`@2M;(Te0n)d!77+}Wb{rJsx7^OZ>4n8}yhkVA=bWtQt;U0f;9jqdrJ;NM>!L(t_EvylyM7a`qrE|_p&K6Qq`to0vhrJ3lRMcr7Z*ZPhD3)ZK)h}lfKLXJM?XTx$bKsKgq0c|qGkWI(fam?WdKJq9|DG*bZ6;Ku=ITzBq+)y?`)O-m>E=Y)dP1!!_xDXNr%O-=%l~+3i*U;$6-2usGIt-%$DJrh@Kccy=#LAVfL;)L2~h>N{bi<IxiLS?jby=OHtiE+xWD`46&-Nc=c$pM;v=!&t#D)DEdQYs|RLxA%nc&fY~k_k5*uvBgjo4WBu3SK5t_U>9@p9ATv4u7cV51BUb>QKbQbXO393=CqRiqms-zoNMtWKm?WFHQsZHe^vTd0p1My}B~_4gb&BZqRe*SHLI)^&j<EeFT^E_o^=UhMDBKxg)RV(@zz4!X@*B~JU`-Q*2&3S)APwAGqiUGVCSg#x;3+&hrF!?5j3#~woJP69hD=MmwdXkUn!>gmlpaLorFli^6}$NS1G0{MW`l)f3faRpxV{2NQB-HJ(y!Vms2<Q4fj}o1V*1TqPln6nFoIWjAU1;PNVEWu!nW8G4t52E-N|Tav43LKqlvXvA;uPr&S4EKs*B$V8SCH)azXIBc_W!X<!!r@{qJUcrp=<745RhT@*|mUgVQ)T6`P~884qwMe|E9GFw4|CTc+M){eXn}WmB|EQ0}hNd$oSxq6bE+cOuv_F@>1R@IFOSN_7TIWAa6#=Pf%AjP*aD)UiczN}auuXhQjO0Dsk`r%36V9Tb_!*^yPxTJRwEKrYlF-RL7Ag%t{hnB)tMip8VsOA1yKDx5|9RnXT~^xmGi4CzA~IQ%XPbqcr)T!f^OAmw?vM9&kKV7t)J0}gWM^rMxk0@h%(O*l~M*pG~h0|E^4t^5?M?ZiQRx9c9<THUf^&b)ZCqgB7X?~fQQ!GCZ639+=qnkJZ-!HkVR1-`CuIDjif0fLXnLeST<tUz4Yqt9FnU*>Y=#HvqX4H1zquE)!z?_~}kt<eUEuHa+EBPhIahDkbV2il<E#wJ|BXi?h02OZqg<z+C&YgG}u1xUMFTyQ{E4hK;>n_Ht1C8-%Ap^@EMS!|Vol&IAy@-`)LcV{05qUb(3D9DgD^2KS$K!I#&PeCaptSp#B9?|@z^F-Z18iqvl@GpE<Dfff5qI`ko_?TlNf+=B-*q{UzdQ#1RvuOs7z2*NBM5bNUH{GhWJnjVpMr||wu;y(6R5*DrN<0?y?zrl_8b!@>L~Wx-!9^5a+OiO9O^_~&FvI9ybMGjoJw{SCySenj807}na(L8R%wY!+orq#MipY%F@c4W$TH?SD2BPzL)`=+i>~Us|U9?SWx1#ro>-AV&E(=c%hVl_D<sZhg6dDN{RQ#baf5xftoD>3C)WluySZZBg;gKwGL)$ZJpou+@PS&BK^oN077D`aUz{prArn%7^8dvcH3|(QkW<R}XnIe#JKqaKfTTziAM#J;Bi;D~jE?VC7_l-S|n&e??NQc0({D%$<ME9dFd)>9nLAK%mWJ(rU5OO_TWVL||!n~SseNuuv1`1mld&U|%hbJ{EShGP|6ViVYQ3G@>7@vZP!ZChuG{n!y-Rj&rQYdOA4B@^v6+73$<_~wNx<AV;Srn(cr-Mo~<pW+A9<m)NaYs_^hhJ)H<Ef||?le8Z2H2-XXRE+`lb`+A8hJD$MQWSDkyt6LL-<*!PEgHLa$$nU7_u>oTB)|P$O@JRRK-z!uYJPCGlT*on3CqqeBNG!%X;r$&y)f^_duY?{z=l}G=0>uk?7UP?El~?5&L)PN<IR2&I>8X;9+_Wd0+u=EZh%qQb+}PD7BReTzy;Y7dcLIBCdQ2tN*h&5MeC9Zc?Z?j;<!bW&-SOH{MF{dBm{q;St=NGRm~&UYgA9Z(KAf&{phi%X=IZ12zKUn;3#xiLRC~dbs`C$JjFPT6*#L=1gL#{AlGwjm3ZV*j(wvM}^9RTf*0IJ3UP^+YhLmJDQbW2A{SWD-W%%ypSz$-yG>qoc3d+ZiYnxI3v=n)Ph4=+=Jw<6xcULZaWh-H;FkcKhm|2GNwhSB@z~)Vg!9#%Bn~rL#ar}TJG^kL3JACfA-;Gho!Mcv;r47lvTfU&-cWAq7R<iQbf`sq=?0B0%gu-dpamsx{6eW1YRpv#}VW+0xPw7;d}gS3E12T{&g=WV%My!hob~HR*qCoJx+X}9n!dr@<{UUP1nqAe^?9YS(>u_^~%YI9Y6uZ|KYbgS78yjC2!Cu19&x9h)GR>|KsjE4AN8>{>Pszq`T%28j*vo+0NKWWeWV{7#{<4n!{bI&hV3ANd9Qje{fRFz|Z3XK`XLFe8R*}ov*M}#3z&VFNP}>db7YOY9=Pi1(7ZJ#$QyW?MS{?CB-D3{DusrP)XUuc(L8`>D6uwKom(&(=*rol-~TMG;AcZSbKWu9gP0zQ+F-1ELWIH;nHz6kRx+)=O`v9SSq(~l6i2%v_RwCwTB_fa|N;Ruy(>yJnc?JGSlV&{K1}kp_JOE1cf{sLP970H@F<LJyNOVc%eZ>?jA>udQ+)af{oQw6k8faigv3?Pts}j25vdAXUwSLp0^9+*;34TrJIe%K21p2hn?HPzXBUvIcP4vs;~v(?&9INTbAJL2g7goAn^U{j0;|u7hvF|WTLk%-Iy+nVo>o2-~s?CZ?^AkOBreI%B3d)9#E4aAk*w*t3EZ5j_1LfB!4QPKH_w;(@#K=8>j;HF;%6wm+mQ|(-x$$SzytBHjA!e3Hx)gHF6++Kv8uY0P4^6Eejw44F$_f(ajkEeRDjpFC>`}Av^?Ae2jw%ZAQ+&Xz?Wbem6j5J+r9`tc(RTyuNF-NW?D!4V1i$Yh0GsK-&c-(%ix50F5CILmT`h9>;)hPfm&Akb=-m)V)PQ{nIQx@-$NTFBYtsKVRWdL~Bdp{OTG@U?oY<`Ce-!*iGjv)ssQc3RXHj=;R_aOFX$>Uv(-4UNKu2TS6p%Zz=?nn@c4PDB`Ph*&K08N=H|7z%`splL_En9k&$(z6Lw_G9!k%)m(01v~5hpv$(TM{f>qzYVV0e&Jd<o^oV8KDl4NXZVHMWi2(}SJy^B<o5i`tM@tS#ou9_sndngg^mjD|OWKw;^RD$!@gcFZXtE$3o8fdHbfj;QHHPTSJ7oH@_adF021;@=^{Ig(lCDS+!n>~3G*?D#+JskU`drPjf_*dl5Q!7_9qtbRv$u9mTA<#NP+;^TSk2CAM7_?-k=f0E@kjZUL(LQu#o<S@UYM{i`TvqLrrat8WNNG?Nt;r?3$gVcaztGo{ARxM(QZM|^6Z^XYW*QUAFFgk4*a1Z!i^sFFS7{Q@o|$|7MabYN-<}JrPA{5qa-G35&1sCY<HIWqGJD#RnzIZ_!I{-zq>3(RUb;e#j3?*NFdGwDJK)hE;UCViK#&uiWiz0P+?o_XKNi2c6>Asqp<fNs{s+Q2AW#?*I%AVexJ;h)Ee}(%fMZ|h{a)1>yQZp;OBM?CzpfWj3Ks&%wSto!_THy+Fu0;8)h64bh%~J(v&N-nZVr)xrmjj`L64va)g*KE~LCY;aN4fqvcaXk;4gg@>axNs!4V3_O3m+Z~+kMv6QvbOwa}XFn~FGypxE4zu*s_#REAlB&gf|obvOiQk7J<K3Ym6_vOpJyBxGhc9&bX9N!4r8WnS^3ywCdt6Q3EIGI;uE3U?QrxQ$+?rPjR|0i1_H-0sA8iF;hs@U-R(^7(1L)Wla<801__@Sb6s5OKX$L0_ET;&r(90Ah2X$?At$O%VB+oAKA>rTFvo4?)hbk37kYUfce1B8{XW)l4=rSkJW@yhAO{|=JIyC>2jGA0$syWZkTN~T!c&y;yH<)tVBZ?Pnn3<tjOI*J6pM`mp~{S5d1P2MD{Qa4taIsPn0fjcCy!ni@$a-)Mqw<%=d0V-`=6g}{C)CSDJrE40O%vOPv!i<q3n5cvNVco!AvLB2835%kU?7IVqO$ZwYoR!_1b|wd5HbxyuIV=tzwxR(>0XYFC0n7>>SMOETvoLv|m7(-ywBAxhRq>@Z^<O@<8#Wu14KkB23$ZEh6I1>}TK0T*?-7c+w`Ihx<VC460RwMU@dlX{uu4^3=uT>YmclX*Zs!hNmhF^fS=HfiIyb0iaVYm%JTzA+UWNsV%F}t&<G6R9hc`amjXfO`m#}7XK~C$q%|`P;;bKP#kw-dquZS_H2N_iOB<qN1RZI1l^ivj~oDQ#GxFGF$aNCQowo3tlJRnz9(mB@W1%sRMh2EzR88Om*vU^3vo^*l!7@d?D@a$|pMA+@{#?$ZST#0%nDmMWG%tWN(sFZgvDfBW}SA<JnAkYo*ZIP_v+=S8zpG>mn`10lJSmc0%kr6)0{=inQXRT1}_v7CCV(faazLfP+?(L5TdnXnJA9bGWv0$!SxyXpkssy4gU%t%u<T?Qo&ie2hW+49|A82F`FeaLk23bjc`R?8Quzt06c2`?#Z14a0ADgH2wvbL6t53@DZH&{}IH%j#>~ea28L6y{c^Dzj5K)~R2FkAW7oSYs>!eZS=~p9_ul+Yrwc}sp50IBhA1AA>Rie4OfO%aCly3728F80;1#SyF!{_Pe_$0x|mk)TMyCUbvT?@|3#%jqficfCLqA+y)qg&YAtUq}^KQK!8Y(KF8Cewz2Y6lD4@tEMA$_tSa+c-moxy@ly)(5nFy7EP;<Tm%5Np9ovnPytNSEI<W562IOx3OM`qFm^bNE@?be%OST5|c<G7i_`CCd*`*D9mJXBq$({hXVp_w9wPwF+s#&K}iK-+1*g&L!oqpm?)M;QJ6-pFo6V~cRjAcY?!!lDeV@}vdC`Z669}xWuiPj5Y>?42lA~0Dn08~?ns<tv8vPEAneOatYKt(osISp0`csV{?IfHnnwe0DFx7Oh1V=3470q4d=hMv!HqEQF9M_LRTVe^LN|oL4T%)*158GO1Pp=;w!O+aA&u2a>hpbel<(9=2<x;n$_d|oNX_Pf%%w??(k*L*kUE{z*0<dK{<dNDuPu^8HtblZ%ldR$ehTBebo=wGgwaw8C#|#JBc$>%^Fw4LaZn<%5p`mGe>iDVI%l=?VYNM@wY5q+W3+8qS_-9n8)uc$qpa`Ny<$Loo6y3KQ!@QJrNdacdPBFcsr(q5GKgdBHDZCrz_s9jffdll|LwP>lS+rMzx^kiGDb=veA`k&$~Ati4J)kP?*7(R`2pQnJEcDB{OK4pu0E$rw@qzZ8e2lz(%-hET5bE@(%tq``u>ti7=LB{+xb#DZ1<M`K2bvNv|GM)hqY2`z1w#Gd;N>bX6cY2q{%2afRS8m<gsiX%=b0~O#%>236+8>@!s3MKK^q2iI{+A;PL^_<T6?AetGW`0UKfJp7=Go%jN&Mj4&pQ^QF9f#UKGAd%OGPIfwf)55MQd!BzUQzg~*ndkMW_iv`1BgMfhs8cl=DK>`pF1rY^I2E|bF`&S={G`D&p2P|szJsL5rHe}Fh!{~m+$WmHv-TM@^0(!iANh2m<B(Hfp0T3`6-4Oq*a1I#ok!ibk%-%Z1ocaR(g0@K*Nmb)SiWOQW<06^gXb*w|3{zFCZh(01+5R3^5clW1p+=)ol=Q6hc}H(V002k?1POyc02msNhh*|_I2;ZJLA-Y#|EKT2(sD)^9k%MdyFj*BdH+Aat3L`*+V#r8RoH+ajHMJbSuR}&u$4SZ3P(tmLlTe|Ix8GXJ#QQ{Z}$;Zt5v1rm75vEpzmS1y#s{;J&Td$MjFcbqTMeGKHZM<V`~fOKOI2q&Oj6K12bvFNvJyGf?dYiIhcq!+mQ?qS{y3uFq_?U$#dxRmvni~#G6S0s+WLJF(Wgua*R14E=rVYD#pFHE=wjKb_o@8e45NxcS^O0=&FIcNi-i!m%39R>E+;*KUwiW>rD)J>@&7&`66c4AuLbYsArZXmYG_3gKBvkDG&-MBUitY+Pk-x$`L*^(ZYi~E=Xe_1b^Pk2tCVH`irSyH(J46aRs9!ZtRbJU-Dgw!NxNhHI|lJ7ND&TES=M<EC++S2_s})3#8ZZBuixT9FL5EXiI`_<0<*<dADgI!WAXFENAt}V=*viQ+ERf&Pz{4aK$o1=HoRy=FM(tIQNs?Pq6}%o;dlpyYY$W&~R2|c7jiTGr808Bzf6rP5dEerCKE6;}4-<KiS<QWRdY<$LGM4QM6ARUG9)s+jMN-0&iflDFF5yD*I~d5mN=j-L<-r-jU#}nCy^}zpbJWICXDGKo!K}qtSBnghDB$0;WMUl>R@=7ol=^1<bfW8hsrUwI1CBGURmfAP9wccM*j)vizG36Rv(_UuBM2%KmP>l+_AuYm*t{rU=+jWgPU!<itlxSluY`cx>e}KQ|Z(#CZoOCMDZV4`fzM{z)eVBy@J87{OW-TkurB*c?tMahb(M7StjVBLZlog)@Lsru0-4pJ}Jp<!|{@QF3+TupZLdeH~-z>7uCnnutTBH<2B<mM%fGc;^VzA?Vsc66wp^o^rzH?}rj1tZVhILOg#J%O%C&FzoRdL?X14oCI3Pij(<yowOvh2{Ft+ZY7j9s9KRt%%hH&2N8$eypO5tnoQSyspg&@`m9_rAe$&p2&H_ljdcmv@~jbn$YjHYOG`hnz9&xE=zANyYeoiAK3acRNu**>b)o3!o9~UkdmO~KwIyI=yj{2yim9wndzJvsNJpeV2@{HMET1EU*>^W3+0jbVI9_nsbDeF73g&H*B4mMegq=qAg0LCEan9#F|NM9m+G@Sfb121RrD9}jeEOQ(_33I0?=%<%A0XkIvKb+b4!}mqw7p1TT)>Qm7S;nPIIHNMp22z20Sk0CcV*l;f%oWiB{TsHWsf%nkb4vcFRS3_8s38p5+J;7H^w;ZHwQ9n;hbg+9skal#pxBod|z%BG4X_$K2Z>$uVzZObdsTpZECq*rhp*4AvXG*RK;gh)DXc0j_2#$a-D-YNJgDbWS|@0mYqQE=sQ`sK%kBo2o18K*X!;&a;Er~IQdQ73&fYZQz^jg3xHS`H)8B!K9U=&`fR<(A)FxSm~zpAdV6SFOkSv!##krmsnGG4uc7ZEc~^8OdKzQObk!iB5$~H+iN)!A6aMQWbNe81+y!hOoUSt2v;o%{bLcTwkq<{E+_rv`0AVkZ-n+QO5$QKKn|}lMvjonsp>a%_`y7k7X-55J?_lYnkjsIGi<xfNsKw*z2}4({|FlE<bNZ}22)Ufr5|-T!+W?ix46Mi@{{lMxmyyQG4_;0Wlw>MPc5Ifv9NOhFA$eCNFEv|;5l1Wq2+*<wayc^z*hZL9yONq;Sm7X;A=Fv!o=mQmFVjJf<L<5lRbs9D1vR!}S5q!PINM^~bj4X7#ToYa{(dUNS1YI3RMpQ@q;uqMQ08M*gMky9fQX77=#B-6>fB?7P&m9`m2x3?B8)6>)Ef^Sto){!`!I7-SK_&otfhmD!u=V|VBit^Jt5pyK*~E2*$RVS<_j-b#u2k7Zz|Vl5+AhA5YM^fI=LJW-{Z~}OARQLHiG`cf3T&XrQ%X}dSiB)-#x2q*F>GTYw{}hH6UBA^<Z$q9S}y7Y-$mPsJ`y<XH0d(*C8qnYh*W7@vj@bcGk_7?5-u@_dor@qZC?;eBfWrYxImj*1w*WAF4ZcStpff=WJ|^n){J3N`E=mp?4vx7bF9mOQ^aRv%3(Rn5GdZ>7l2-$Mi{Q7;HaN3`x-!QpCE{WW9=+Y*oI6xB*9S^(NCK&HeH|jcMA9jQz)gXxt&Sv55<l&M0->L}0!(L{pf)Wub`25I7nQw8D*k-wFbr38{bQxAtvWNxmY-RYYH8H^_lB|4Z|<OV}P?7Z753;3~y%ob;x|S^R#q>I~wo7>KuuL!UlK&G>bXT^`@hS<va}106S^J=8*}4|2EF_(=re<8Df*g2gfM(4l*auF4J$_ecuKC1WU6JP|?e1e&pNgVj~^=?{3a4UJv6O~gpf>szkT;9PGGq1Z{IU@C|nSDJP+jc2;Zl;sNm586e%JmTs*Hw~&ARaXN`;q)ErVv9cW$^&{jLp~CvBK~Wf`a;o{Bc0kZC}>zehupXyL&b#2KhxpdI6pG@aiXxGc?-=~&BHu&CS{oKJ;+}TY%_`1pW7pMi6Yt|x8rzC`JosJnt&Aw2zkMEIRK(=6|pJumgZ~t>zx@N;6_nrP<ogm1=PJwPtG%vyEF1ka_;t1lIB&z7NzuMRla0djJd@mFI+L{uPBw17-jp2jf$TdLCydSmLDf9uzdchg|%Td$<oJu^!TIY-|xdpdz#_hv`+G`a6d)C>a%0QK&fAQz5|()mr0jOu63m?AtlPD{04;vjzc6Eu5ItepkbJZVM38?mZqm@Wa>ndc3VlIK(Qmy+Aol^QbmTATO2fnAl)y9zfsU<!o=TTs~B7?YEU+e>g+e@J>eFW3LT2&)9IGNTmvxu2A8`armXOOfnmIrKsW>&(#TA^9-FD~uLkKa8NqerVwY6Cy{pDB{a&H~tvVk;B<Qlk8=<-dEI5un84QsuwZ~jQ1VbEO_ram}uVQaRG9lr~kS7m755ccUn3eRgrTO3a0Mr%8&195h-Px!jd*MKrlyXI!hvISyb2us#tEF)(e;6dxP6?XF+OHPAp%Ft_Jebq7->pOt9t^WvVVMnlPxwQy_L{|GsP(zA?zW4?Shh-_7=}|x*+2Nw%{lW&`}ZQKupHSgaXyoeG`l)ppDvm&qU8}?D6yRna50~-zoX}PbfFLVLKP8Hx_3Gk8mGXUUAtfCo;?nN78|Se2%*d%z+zXhVPfR17m4n)6(zB*2rD&M&JXj~XiRjx5mgjTzE)zP>*ZIL@DY?L<}<!v_L_)1@IS92;o0E*wSq@@BL{IAQa!X+$?*4Vg)Ak4JJkSHqO`v=>QSU9ZAVszrx_B3UxMc-oF-$r!xgiTDEA9vQRQm>5c6F_5AF*j%C;`V92l#_tgdB$gK5)-yvU&~PJ5*`A$$26A+gw*Ok4fOOgkP9Sa}s?di-#a7_!cow&~TA={x__w7G9hYZ+WN?YVIZd_nu8I=JkIY!iS8Rsv8Cqaf%dNKpIWZ%i5fMCLHU(wg?`X^11XeEpZWWYiz6Jn}TZa2j6f^t<0UuQliH9fvRDXVITp`uActTS}2=zu9(|Tqo6n?yBe5!z7zNnU{%t7QG$`s{tv7z5r5iwmxI*c5SBb4*a1VI8#U*uuDNIc1Y)PyPZdUErP9`6>}Z}uOYr%d!o!_xK3Ev6>6=cvK@?L$QAa)c$`cZP&q!>D=yUC5oL=|m~_O}%^a{@=;WJwWVDMp8#TbeSn1H6-Vql-=|pKqGk2@d^`rIW?xC%<4K{u|XCyQwp^z^fL=(-41TZa51G*~Zp{M^RaK%7Q*=H3gS*ek(Hb=D;hxWI;4)$Dd)&SCr*0q!+O4-}5OPx0Aj;To#Mo$X0KIYO&6!OjhcB$!dH#E;qi;h~dkQAi>A^Swc(UiJjEA~fDJja#{Cixooya;dFa?Xt`-VduD&nlpv6`1i+{x`lu;OA%6SN<bf_s4DfQySbc>^iCiNsQn}bbI6`#MUvGG)IF3<x2MGF|oaFP@U=cmb61GA4B_MbAOL$;ry0;X<dl(5AXH8@9(rUJ&f!*^>C{S%_+$+8u_Mm8DK&G{ZbXLGdX(Q^DM9{@dVQAf~IA_otS4$?`qUOeenq*iC3qW+8TP+>+?nL7;IJVN>)`1kfw(`B>8ba9_T)@DLt0*N^VS+oZ#+(r&i4SEnZk9U1r;D0wVDv@gv4N5BTDy4;4=;^1zU1;d*Yeq9MdAfA7laB=o#PMnmRQt~TnDxTMIV5Y;kAg>i6E{kMfUq?L$Tuxx|#>|FX@!1!#ur$v}i=O&kHyoFq(%Dvw8bd(>cOD^mH%L}tAn*~FUWWg4q1RbF?;)E}8QFsv3IKd=JCRjt_ftHF=EM0xsKf4`1({2;yXq@8;X3M>3#t{vs!Le;V1O+310XGWCylME@;Y0^XUfSa*H{W4XLy+kU`VMCWg;v~EQ6?i7fft%Q9apU7SpY*Xv3DsD!9nqUX|U)^@bG%Bl)z-zlX)_0C&D8Pvmb(iT8}5flh9Sk)wD8kY5|V=WSs-k>+S+=EnwexnHm=Ua00%-0c;f15{76t$ncg7$G<Y_AUp+tN^;Zbi%WOe!AW@HInSbQRA<)_4i6X|!Xb5MvL431Om?BXUNNb=R$k3o`cW)j7p+fSUNgZJ(ka{d`l^B9>6f8ft~d+dY2a>47RCR)OwlPee%!k3%aKe8B_%s_bv?Ot)(3>R0xwN1n?{2fRoN_|L5toU(nWqxvl|`ZSLQGzKQ8&nyu_}H5VX2|cY>aE5r19cP?qf=RZew<p`gER0C*5_50-mtOnE2QNim+}k$J118-jj=Id3m*Ckiz^AvuEerha&+L0?spl|1;RIvPF`V)5yi((r)Y8$H>{f>gx+{~_vM2yJYeu9D6_y4Rl>igfiHh_FHxHX#PrTi3`)<20UbOo8<E^_9@~+!%YdE+h2$XNpfzU-e%~NP2*N8br^~fCYiE=+m7LO{l!<M>O0zhG4Ll841J3`D?|3B;G1xtY2wxOWKOoh7=>_%il-2SJsf`uQ@fqTPbK00eV#P-`BaJKX$2fvY&=%2h-5&SmG}l9?_c!>FMfe8#a2mCh57h9ew`X8MYIrSf+th*PK2Sn*&1Ufslu>KhA&dOT~cwYY<cS+gZ4FMA}D|lt@DQzU8^pR}sz(?Fo#1fgLP9JDH?f-y3t_j8MZKeg8LQo3ASKa?~GPS?i$l#5QX@4MDbg6Y(m5+EsyD4CGX1JIBN*>Ln=e^?7GB>^wrT(1XapxWH}!BVC}YT?33EiBUZgL=`rqef*rC{|wp~wf-c#-bKA0@BFk-vHCr4A5m~k*d*t}y5`dt-nTrI);#aNE#+!8bFx>n+L)!wE!pEs2rdDJfVw&*VHA@Il(1LJa*2rq<x@!MmI|ZB(59er!pCf4P6_I(>|+K7P&H#KxE4$d{RMNG;X%hW4M~W4cE@3ZNl7+Sb)|#+0y6>Afsq^`W1*n$haO_$uogZS*}bw?5YhAxCLK=`GRv0%B+B2&=&qe!r~o!u`8ST~AJzRkBal?Ds=51HV2i{7mlncC_2W(Cz_QLMkk(^7E4lUg2;I~d`lu>CyzAxYFxAk8PGLNKEf)HlpV8DZl{#nM7BSb!$rCVY2#RcnzaxQB8f7>U`bg17qbZHAGlX5a7e_D+`zI>C>aiO6H4PbTUXQ*djtFY0V+aB%dB~I?*UE2)4hXZxy-3P03nbjJx-JNX2#FJ4SlZL)KJTzwp+VP;wrmgK&ay!{bsXZDtHp&3aD|$;!Z40p0m$U-F%MnO0Z1pK*c*i5n!6|938sX_g!h?_YAPIJ;apSb?_vOrF#1XkNKGk~N*)<0sX(5V7t$qNQ3WLnyhtRsF`gTo_4cH!eJr`ed819`fu$*mwHZ;?{@+!JCbP7(Scl%z#~qaG_?o5f^R^Q`qwV{-rYful^ft&3I(xV)4H<<JJ~TO&Y~8SO_*kqUD(9@U*F8X1sn&8<ymNfzA86hASGMnS?sIm(obxPt{;(c-P<8Byrc=_(V?+64cyo(y&Frl|-f^GY2jyI{s&%`SE;593_4GpXn29a_U|-yq6XR+hxq^*=A$h`eu~fZMz>YXeh~3gCHAEy}6xhMUBYGt>P@%FJV59R_3g!rEOBSld-56x^LfKw51|$bsIeOy)8P#;2)Scgn%Em)lmLRrJ_YL3&f&16M^fS8KrQ*jjNxCdn|Jv9d^8-EsD5e*ppwU$Uh`8p}G)ZR36j=33a&R?_eUaE?fWtQTK;il@^@;9})fU^f@ta)v>lQXyQpZJMJLCAOIatNZxQgQWjPXEdkzz`V0BfsvtzQB48`x3qVdrmcu<)DhaMLl)?NCUN=fq(?9U)XH;85*=f~1L&A@Qh=5IQrXP1+!tk@YX>=CZkfb*pIkQ7BZxK|KkDZ-5%L>wiFcAda_ul@zG<{7vKHphz@&$*D2k5a>3S?kGQDsw2vW+=vXrrF{5o^~o;kBP7Rj0$Lb(jlqJdLhOx$j{|6vv*8S5ro*W@ZEpTSM8*+l{D0<#FCBql<e}97_%Y48hKPj;w!H|TQl9dsQg9xndWvRhvbw~Gt8g`gocNeurkY{{i3^x~z@MyALko5w8}eYA9y{kCM50%0acEP=WvSGT3+)}_{5s0<dYm5&O6!|pH_t=AmyU`EsI|Xdm^eUR#8?#jyndNy1ZMyzKa*IxEzM{1j8e32K6lHS@rpU`aK#X@6ls|knt(Iy(X61$(%&OErM%PwW(GGaZCo0Mt0cU;E})hv)leTlqPTSK@oZHXTCo^Y%_3E_EKlh1&hTL1P_RaUt!a{1b?h$lQHtxPJ5a~h10L>(gEu;7fTRYj9+b5*_o1Skr|-SoFNHW#W9Wk;rPCb3M(>so1G)1-_G#4E(jm$pC9JXE&_bl5eFc4z=E>ynkEngZV(9poRjdD+6Hy^|U&0~j<MW^>mbMW|rH%(~@C&}^zids$-9b)oBZ4b5gq08E_}Z!qCXWZEx+H4TJBX}gCG0Rs2}=S6pc_+eeeFcPI9rN7#ZU135X(-Mt8Wg1+rCJLaO}}l&}VNyP&^`hAJ?G^f|-POYuLPQi_joZaFgxNBN9<T><DCF1d?Qa;65!MI)z7mX<QoSdE`UirMl<hRY4zbPPh@f<^ueIPm(jF)aVufj^ot*8Pugy;uG<*W;tW`u`)C57-^b2k+*Gb)3xK$MYL#rhm9bdt_tNy9y1pQ$5-gzpG}###_{tvUzlPYbl~!2uZgS<s`&wi)eTn8#<41H1+Z++$BAvFbN@+M<G49R$5n%%%{T-4(tJfwZM?ho&uwlnx6ZS+kL4?@G~?6XjmEXOLUuynZ3IIE8g@NDzU1n5wMaD$d!WoGJ&r>I|FpO^?jxl74uC*N$8^IuhC>SggxATM%AS$0+>Q9!G4=_U20!Wpjyfai*`}!m{P2cM<q$%5{C{uSj+tA7jx3UjfuXE|$(UhCKDqoD^3;s8O!8F0`|rat#+(6F#>fES_7TA#+&26*KeOdb)9pUE4{fqWQSk<5ChF)AqfbLssNP08(TF8!p(1|eukAiE4HSW%+-+PNhgu?%Y!N9$HvxEnfL`X|huaO+8u+VI@UB74v*9})u4Vhlr)v$8X|=A*jt1Jec&_eo7yPl2kfj(Dp$}$RkmY;+(xZ{g9+Ds!@t#27eXIFKOX?Ou2G_8F1Z4=lC%6-I!KYY4JT%z1s<ujhs{+5e*?SNj3tcqbq6~yL!ZNZd76xfTMqyGPru=L}tOJoy31Div80iJQqcy*chq3_1wwHN|fJv&oB5t6NsgsU647Ju;U>muqeoVr<s89Y)y-vs5W+x9{&d1%8mVHB$Mf{bsG#3dF+OzL@kO-)H+x9^vM`{_>QlZ6bFeuJ56bGx;(|WUhZ9H~qX}y6kFH|tkB$%nBq-r!Tfcs9?75!SuuEE|Iw8{l^pkDam*at-M(x!z64O>!<QN@!DhG>(M(XZ1T*?PP5Y;l6RXhiaKm!Poj|J7v8)&+h_Kmwu{60qU4ua`tfvST~X>}>F}w2AhTALs>YTaWcc-c&mWbK)gF_=rf);M)P5Y|<zo$UoFcaVK^Ukcl5JeK%ebjo;}_7i5~->spcQ)^#gy7nQ*nU!m3pABDlED%7Ejb+bmRoM^f&?#@W)Y2D;)ti6SNRZGj_K#~XY-fV{TTq4H`0{yQ{iSkf<@$zt51|jn)j4;bw{Z$dvV&`34g^>it2tp$-DYoV;YVmwZK=}i)ePfYHbBZ{5^_W$PRmat!&LRt$k1pP~;ET->@ttKs0E=k4RYnW~yUZEliGbAp5QIH1dQCNK$}xWKr4B`Bir(UAq@|;S*nac#-_+xK<zJ_j;B=><u`MD984n2fa(rWoM$YDu3Cowg0x>Nn|4+)PEX^*Op5SxG1)X9y+5zXgjv%hJl)W#+{wZ<jMHu?V7q}tVYnc)7N((5B5^B#OcJ7UNhvW)9m{Quw+JR~?<>3*AO{<7Nx&fVWkc^RHdN^prs$=$Fc()?$zN@DRQnhcLfJy|I{<TjaH*TFZ-5vZ?80g|Ny%MG?Hq&mqu}gBKtwuM-iOX#hNlL{6+Qrs4hRrEvl9g8(I*=Bkk9W5weKb)Y)#yny6#OR_4{A6wwjG$+HsNlJUU`j9XeQ*uNlxhJR?l4ZOCXU?bTzM+bkUFyNjRr`Zwqk1kWa`d+%<w5JIx~T{71rmZ6-aymh@Y5^wat&yh|MSQ><)DK))~<-H<~>;mGth`A+z$;=jIZW2GuKAk0ppjH$&brKk7?<jX_nGbD*C$T-TbAKd>JNTNf%bFWB;wt|9<L{H&}R+lG|dBX3gW;RFKGcDpiP%|>`oh5T%BT@im-jx_-j<=lyNq`Vz7|aCgPS^r{^!&kg!uxFjot!U^7h@VvpNKhf^oc{cD2|YjLYu_Nr$i3P3DDdWZj#y`2hgJpoJj-(hz2>0Gzu3v*cQeu7iTc*O?+lNorP)_!IeFFG?AQe7(#uST`Pn9sQGT-nOV~84>}t{{Xx&{A<`bBC?W_p^bq?B<2*#n-jZaYLPQAB&ttn}VP2~ngtJTo4IMM7I#bbr-$w8v1|^fo(sxe$(*jiTe4;o{HvxS_(p)h>`+BJQ1)SE2%S{aH$AnoVv|^RKv<%{^UM`|!7EcvIEpJ^dViM=qgVx>ehz!uoO3L`=&o}puOc?`0&{BLoo$8?*jS$<MIhc{q<RM2VXD*d!<|GbQ%~8|wp{1Qe5)mCi)~z5(F^g8(D^Wv~AbY?|)fOFv0eY$}*e*)MX<yu<TpJ*xNNhQUXm&Ao^Uz)A*sI|9*G}SGiSqp)l=2$kQKSUnN1f=;(LQ;IA2_+P&aC;x>i$bk`?PZsKaUUH5C0tmg)KZ!By>Y?h(os5R~!@=jyY2(<jmvf-#mS=FmSu7WL1%_nIo&DG2({Xj3qa-9z>Nh5IE0Jv}bCM;<haQ0)v6o$b@CKs53(vR(#eff!sa15s3ly#m9N&mbSdsp|WABco2XwkEQ6-XzJarHTY=TV$)a^#KeZ%&Kfj`F{CcDS2$m9WYyGPj6&Mdk&Mn7Vt6xC>RLdh3wwKjHElo<Pty!x9D}As1A}xI#v$!EVK^NVE#;I7D9I?FLj^%7K@w48G=j5(s_C&Ob<Eu=x`;)GQ$_7uE&^vh<2n&>*NFe77RV=vL$+Nw-0ylp7SlTYM0iBf0fpHN>^A(aJriI}eePzO0U&PAlih$)ed&5UW=qqY-Hn=WaZLqglz~7#3t=*c(;SKrkq@R1zc$0Ufz(r}!NX#h8$5?iksDQDc8o4;ka206NTVhcMI$r@FOK^Qs4`ojzJh|{NGWEN10m?5;s{Bu@UfrHFc17ktXoao655mL8GY7Jx-7Ji%}iorz<cKdQ1SQ@%=DTy*{nry=cLt07d7V&$eOZ7C3nW9#~e?D@o=$eqfTNKGNNT5Svm5_Hv4bs1U+`ySkuGb5G>Qt9U$wNP7P;u55{ECqVl%?P=~U?%Ev>-$<&Q2lPBpz23+L?BqB(WOlYl&_i>xE_Q4PM=6dEJvEdsohr#Pl!M*z|q-}&33{bXrH8=ew%RL^28N~h=*Q-?e55r1Ci172sBB|^s*)$AI%-Wza=D$sT)FH{`2!O??UWe*-{sXrcaY#%4EOKnhdK_6EiGi==+Vg7rhdpa2=ADGdPLf}ud=QN}da4_yaA%Cpi_!7-Z?3GzScufX`x`DeFYbUcD)7jKkIHo38E+->i&ZFfmBM~XWD3(|WDo`xf&RLah|DC(8+NIgY(LMG-C4-ofl_^G*{MQ841zEV(bP<FdLvE%TslaFN>tU)ze3$0LhHxGN6qgB#zz&w_B(1!RoY~val)xS&8K_)ps<Ga)szdEDiV!7R=H4`xC*wn*+!3K5e6oqw<@C~lnueaQP^I(&}eg$tZr&;JnAMS#5O3}a8K7T9HgHTv%i##`3T6aTXMoYp!zecl(KD|7bH|TNRkR0-Ze^}4mQvjAej*lf8n31GKE7qE~E&X5a+@P;g%K~!md33q4lvqqG(s?Tyv~RJq!yHZmvc|)bbh@=`_p)G=rm<6HA?7JuTZz51=rdO&pzbRzNko>=xk(Vel`aDHXZc7VQ=`oNBya><;zM5#iCSQ%Ha6Zj>&#m*S`TDX&O`mfjdKXYNOREA}VM9;;6ysR*9{acZh#(D5t6nSo-)9hYjLs1W2+j&ZFd>gS<eASACz;&T&8Z__{fstK6AMy_bGOS|zPpRiy<M**k%2vMj!+r~(3y98wTbwZY^pN>q726up{w|?Qi^?D3e4KAnRHcN!I17RXg*I;K)F+LrO9?Qibbc9GOIjfizo-$C#h4SYg_br3Jd)$iH;C+@seijdKZxxY~AL)DwDEZRNmU?}Hq|SW>N+10zuD~B}bjU@mqa0Egt#EL>9nCQ2DpYS42HWMwpAD%QAtjHwpL6~ArRNdxD1`h5!-y=H6y>;qKkub<pk#+Ey(3=7ef5>soMM8tpu9On5+KHWR#bJ;om{=IrS2ub8#fUfY7%)Nl51IYqA*-tF-$jaZpZ0`X-^P1u~6eA$?eElh-$5bBntJF7E}kTyA%yC$tT%?YHt0|2e;qT0bBnFy>-TX`;S+7uwWxspOtAh=7zjCz|JGRJ*Qh}N6BOamx|V&oif7;>0gX?W4W%-`VWhKpPtLzv3KZgU}CZwj;%0bvzgqjU+iTU!MI<~7B^8J-VUZ{+MD)O;8<}l*oHhwONTQ#(|;!1jpq>5^E?y;1)}@uj6hDE$U!}Hy<=`4K*m>~IviY$_v?S3OLCH|-yl<O?%%+eb4xK0x*;#e@m?>H$VwLN4RKqOBbAj`t)=8=a!hz6LKv8*X;NrNyo%pY-{y1?5Vd5AdFYcJT>F~X<3H;~zPvj|-i|LfU$xb?ur|2almqr+We##j5s(Ww^2=a2Z-0WsP}eA^D}CF!8;Kyk?RmcR@(BMjxh5t5$KtCEylTZKAXcW_?8E^t+G>73#kW#E!Jp#RY+n>OsQ@<u)eRhr%QC$S1{tTz`=5E#VU(0u!6bAOXhZK@rtUf-rT$9$xczhTd$p2xdp@6<wWOXzCFjjonHk1cBtXzRP4@hafLtiFXxzGV$d(fQTZF{_bNek5<Xf~8kZ|HY2u~}&y#+hi-j|g86`)YrE*k8=y8*&nE!j|%a}+sf8ZsTlJRJ87Ug6$ET$xvCeuwz>T!E6n$exR_y-=wL^Ao^FDA*&EUq~3}bWVIYiOuWwIZvD;|9L{|jz-_?-nr6(Ctx!=5Dst;Q!q`fSS$y6!L#sm>VQhvB;VVj?KCl(S;#CNmvTw1O@i};eg{R?H!wBE{phGj7c+1RB2S?f;GD+}_G7tH>axG~5Lui^&;lGY?n!{$4HMmqLeBgIe4&2xY!vL~V!mP*0b3{(CBZxD*;z_Ok8c91jKpQOvDOqzT5q$yrdlR58&3EgM`}~{k0#_14Z^J!<^kop>_|6ydu8a6Rh$<08B?X<xbqoGYaC<_;=D9KViCK4T#T}XON88V7JZx^Oa?i^y}k&9tB!Q>tRs_k2DXFgX!}>dFyYFH)5+9Mnb6cyIm;JxBloY2nZjV0Vy1zAhY4x<R^U!Wj=qc8F|S7aLxs?j$_=#DrQZU$zia6vla1B+rNc0}=uyqa&A}Toy5?jH8m}S?Rb{iHeR!O#_;5`HFY}O)f}NXq#-saqq@HdG#*@U)hyu1CHcfP<J^G8MnjGx%VE;Gfb=w-Pv#AP&{qOD*x2Snv(Om>2_+J`PS{#KU$gb7(qPPEQBco{h$SBaHXn#PTA{;Pf0@!6if2PAjt03p!0?$zr%__4>mozLmd7I?J45E=9Ct*+F$-ks<FBrD-NNhYKURerjwvZ!5kMQYEzxFR_Ha%s#z@hV_25I-%I~LRo0|uV{BsKv2y-Qw7)ghZ2oE*Pgl2`kEl1FV6f4#m&X+E_ED)FNYCrh})0}?xV(p+&)VHi#a+;IJHk{}I@`4=n>w|KlujR{RO>-4Mtcw_{Gooh&zi`NZPe`15)8?bEals{@$Q2G~!K@~yh<(5l7TZZD3W-Z|~7>g97|4x;=i~?KlK}vm{IssGA&xcr`tbV}p9l@}!j2*v`DJcg9J7*qS2P9P1Ml*7}5#~IHvxDkd-bd~m<cK0V@APjH*rJ`?z8_E=s^O-x_D@%eG>YjkM~4FeM#jwNRlG$)V@1~MVVis&p1KbUUdF^leZe^>=^WGMiE=KioP}dlgGzm32E{`qqBf;2KQ5xysAd?A#|HFM*?>4$C1|2Oh%=?RzPM>~Aq-V1f~8Qnwv~h3|6>*4V!UTCS?}o~wy5_;$sBy6D~3(Q`5+(7*LIM@DKcDnm>to2D|p&}=zY1n#0`RU&79b^TxbZMV-RyU9tOlmk=^Rg<VErnLJ7q7K9AOBN0$BOJ+Zrz>6{FW`loj-soqDkcirA-z>VETD>qrt@3E1-!P%!@BMIesPT1@X-07y%BG0cW!|s->E(k`zj{>gXI?H_<K011$I$<uo%bSm>{kR({W*J;>ZQ%;V$p6J)e#(*Vvej%%A1*x(&JGgt{Tu-`qk_iyc{qDmB`cpFF%fpeEGqy5iWi#(%9&uUC}BXA^4%?EY^|O&zHXWr(pB_{>k?-Vp3^jI${<8ER<kIe5kDjl-VrpR>&9F#qvx(W$ZdP?rmKf;XEFe<g*6~0{`o%xbGd8je(oBK>=?1fZnoJPp4WOt^?#-tcd&3yx{G$WnC;y{8Y;<)$W1ra+gsrKL7nmfrA(A8`E+l}pce4gZN%y)5rnjfR@qEYIg&?%vXi>X&KOCj8x*<a6eWgarp6JoCb)&4o7V^XYkN{geUD{wZc4-j)g3!i11Te3w6TW?%FOl%+$FC|9b&3#uvGWj>5z*Iv(#~m|Nq^v`*?q6ELY@qSE0(kt-oL9yA-*L`zJ+#jtlzZ5fLA>Wy~O0Dx+rbjiPCRya@v|;~hs>%Kn90*0MyYU9YA);-LiEOVX<_z0D2iU2xWM<$|<VsN<=Mnsjx7uYFv-%W*D0P*QAW(JQveJ~qR*(RP%8nK$Y5!>3dE@q`1e$$7Nfl*$_n0b3T^|H+MfaVovF^sIMl$ycN-i4?!+-Mk}#8}=4)GDN&$j+nln)BI1{<@|+6DDJa9DnJ$fSS~ymEr09_nFt2WJcy!k+Bl)+ADThar1fE7?4eTJ@Y0C(lsAgi;hPFVWP3fPZ_cb%2zw{qqkAnGtNe0_zDmR_T@c>8f>zL;JTM}0PpL!Z6s6`#To6poxpt*M%L58#W&_p3Rc0R7kU+4vBIw!*n2{qzu$W8N-@?veK`i+mVlNX12Uo#CW-8%o|4B9r*I2h7>9&~7K(shB^hIpqs*^xjp``o_us&=J#jO$UDZ(VhB@Ui3mr$}`N#ooE&zFu*Bhq^Bd?B!-!305n$mb6dN<=8SxdCZZZIhIuv`j>pRU$8JVAvj%*AJ;8#rStKOtg_+db}m*&!|tTtA@Nj3r<o!6S%qmGK{7;?42j)?~4!9WZJM72Qr@x7AGKtwkN*__*|rPewYf|i2L?|ZX&pA*p=MYc!DGbWS_;QL>)&RLF(~^6pm&@8RUTHN4^!#4DQutPdXt6gu)zhl6hMLJmO@h;ohLIG}zl5%QoX-2o;GDHK2wPqko01Nq$9zr3Re=*dy=@T!Uf--MA>JIMP^>xiR}539ybM;sp*WhJvkkA@F@P$rrZEk{o^r@+n8%OCZ(@yHacYY#BTX`Oq~y)w6jHSN<$CxU13Jdl1y*WKjP5VaY3$wWwPS$b+mG+2m78N>`UiGP`erk9P|Idp;toCR#xvhVSPmKybp;S)2UfFNMU@b9t!An~nn|>ZS#t;uvAf`0(;`I^Wd<rEj)cvd6{)cp2k4T=%taN9#4Aj&w1;W`NZB@hoW6wIp|N)<Xj<oc={43pqEFo#11?C*^iEJ~8l^G7Sx2GOPo6(D(oXZx?iRZNsifJsnPx<p`Yt+L_k*-h{>=$K)O7v_2|-f3_{{gdP_cmM50|OO5cGW7&%%m;9sU;Tk~{^plPZfPbrn+~ZvUqhO`lnHaOBa!aSc9*}<Wl^E$G7O3bafrAnt4rT(Q?iI{(jy)!-0v)t8#KJ=?B5Gn>_}T)Yq?hXhHG`r$Yw*}WrW-Li=w4XO-V@LyoY0ol-{RFGWF7JZn_qZ36D>H1N}PMx7IbgHUh2w7a4j610r2>Pbc)si&B87~n!x|jyTsu0QUaO|*%n$%B<eA1;m(N$;gdk9o&loh-)-5J1wgxG>{6V5U)Hq4Rek*hA6#|PnhBZ`3*OHO{QgRM?KLtqLWWuU|F0M?K&^eA9Vh_nUj+#6!gN|dK`M)djxAH79P={ce@wIJ3(rW+BbE=UZ$;pU%m~pC;~_SUQLYzkz(%@XbA8tCzpSiaqg%R9sr-Nw(?#&;wTOt;TpJO-r9fr;RMNACoO><PL?iuABb7tY#dFo9b2gXJ@_`N5WD8mP<ON@#atvB(jHy}bN#$k-tCOHN68QEmhQif<D!oK6IZMMj7+NRmGN%jpczX&lB*Fe*F+pHv-v9!^04G2j_zn7W>z~H}KiOceZ-G~S%QAjuoU|Qn%rr}y`#bpxqFJ7J`9ud~Bf(WF_5{8N$Q5f5P-+bUi9Myj*eQ)=EfwPO^&#|RhYmfXStGM&WfpPHhu+Eqd|#Xa?guxXKqT)W;IC)*VMIQNy*Y_owwGkl;-aBHJM{qWq!W9$0!tAWBYG$DFP@bb4_5qJ4P;5<!tv?4=QYV4k_H7S?k~wffMW;mf1arC2iCN(>@mvENCITbGYE?ofbA4Y&g#U7dtPiWXB=Tv8nG1S&OoS28Nbqp08p}qsNDJWo@@@khrop{hV9?*e=SUEXOqgaF4JFG^mStJU`p9mmMVsT$0A~gL#nj7|Na8%UKjA?9vOWG@{jrqVbQLjZis(O?kuTx-<?tss7D)KB0RUsw4*OpSRb$=ri}aa%#IvPpSgl_VcgJ?Rt(OI&k@@EfN*ZmCKg#DO)vl;uh*a*#9W6Jy=5J~OUX&rPVfAvbNez){$d5b&2}IrU`{M=vXD^mdiMG5p^?%&^QhK6ryLfgdX`Tj7U1R60v2=KM(%}e*2l0oElcgYv%yD=I>vQlXJHv>^NpE8T!M|-^&D7B%BQ<5(>5w_4+;$YYydh3z;YNEFk+7o8SM$LYf+sc(%hX_0Q~<=c6hjId}`UAtWq>g29$h|-b?qvC!EZnpRh7140f1qtJ+L$`Nr8Qv*|bHXh=P1pYaU*Qa0zj{2<v$XnzNjrz!Wkn3H9iZ(tju!fqa~8c3Q2FLSG#$ddAm*Gf5;r3;|CIKSCR6hI?Gu9VEQs7@bN46SfA>dqSRXfLrFlx9jk;|%g!J|?A0{Rx(5&;>Cu2Rs%s5~->|ls|KyY(FQq9Nq1Jl_F=oCBz@j*4b`cLRlMr9vt<woKu$djL^0ZXDVs~I6KI200@&674G5}2wq|g)204@9Jb)WWBKgN_!N{pM1OlM0yP=~#GT=HzSXCP(^E`FNkjVYn$&&19yp;kn6h2}UD5^ekLyoLxygf)<dK9A2fa_gXG2fCs=)?W#^U@kJi2&Loi*@+DuIf4T5al$I*|f>x5SV-Cnq%H^pv5oQvPEpCZtBP<bj3o4__ehh#VIZf*uFA!JZVo_dWN&gfI76hYp?%d+(R{JN_5@d(1aRMBVpP_dc%v#N#LMQ2!I>6o=LiAFxa-C|-ZC0LWsYCMnd}3^2sBsWJv{NZWFyA0n~HV(=|CD)K|>AtM##xHEI`SLa$V%JYi4FWwGx*wMV$DbD}kPh!&?x6kuH_d?||E>?S4)l5&uI)tz;pEA~NH*Z{6_D=_I4@m&mfp@oDfy#)Re#y~0jPSH0v-@Coz6n;(5BE*Y5b~&ecc7jsa!j#>viB**WL<d6GGJlYaEBbc`8CKiveSh@V6CU&Y$UMbi)ct-ca}u^z7A{rr+FI-toJQ>3j6@!w~Pbp=%CcI(NQOzbwl;+=q(p*uR5@^_nJJod>fsC=I0#P1TpH6z;w|;e9Dz)kVw6H`O4C_HaKivS-A$B)~amJjgC<0wg+)wDaj8fT%8jet18UH!;T$F>~j|NS0bXSi?DF*ZqL%7O6dy`^aq6amYlhZhUG1RSVq#!!55ZVsJnJ7zOrnc#q+Skig;^{BZgXpKDv1NfIUP4bGk^9iIpAk5*wo=;jXIz%PdtHS{F7K!4HS+=O{C224RyE;z_4XG||X9j+_?z>gSdloSsJ+l}EXOGg_2|ibRG}87;K?-xPf}>b%T%^Thf_`RIEz#%bV7hI6ix8&*U+HZj<upU3vjY5Vufn4RaWRE@;Xxo|>kPZ%U8(7hUx$6R#qr>C8u^>G`0C(pV!4xYgK7=WhjL33Qg(nUI$OT-pMB-lXF7!#}Z-rmcxX6EQ>Kncce->z(Eeh-`CdqU>>!Mo6X{38Rnvz8KC$C0LZLn8G!&WvI-ci1HJir+mK9L1vGD9?lpFD^4)M1c<gB&b_|qn7SwknXgvc(wrmis&%0dkB%i-P4yHiJ6(y96D14(lUI~7tYDs6PP~XZ&~_5+1M~r_Me2fMyXa;yyYGQ0p7bvO~8_T*R%f5L~h^<%K7M=)YNNz<FPRu!x_?!wjRD#68mLqJyB~tNz@?+=bxk#gKFZ7+{E0B{W}3o%zuZcxw|objq8uM_c1JLM&RuQ%}h_B{MHR}9w=EHl53J#KxCO>osM*e{x;rFh|Z>%#UfZQ9+3e^;7dhAWq4j|^)NwrZ#fSK1cZA&x2UY}hR@#afZNBnW;3GEWee(Jmxv|pLNRRRCe1kN`|3Fq7*GQ947YGRO<NskaMKs*Vdmq_L(Z{E-?&C3sd+r2bjywKNGXfz7i6_2f(Le0Xtl}0$|c&eyMd&YXfYr3*BLaq6>u)~MYuQWl`nvCGb1rGklk|I(%_@E+J?&|AwOyXQ$|~!s_Tymyu8`b)GmTjEu}u6SfmAXXCNYmI4xd1)P)#O13#jXWtn0WX$t3s(2;xt2=IuhXx!V+ew3pFN8|qEc#GR63<|{3#e}V^t5^O@VB0}le$^<TbFn4z<b&*m&u|{T1OL)!@cM2qIL1uLYPj=FuXHLX3&t~syA48k5m}3CY2-2Nt^e(H4PV>>7;mP*0rY83lz7=6Z$E`(IuH`jd!>^T#7flmm90LAHNWG467VbLurqKSIzc5=UkU-rE@352UZZ13RjyHS;h3YTz!Ji6W~(uqO}nOu|F>J}rRe$-?mR|sXU{Yw=5^GVHiN);`j4m64M<KXSOwzDbyp-l)@3a?q^M}VPLjG2NtYZ`*mSOs`ZNrwrzA{t6DH|E1$G%CTi8MPOfy5YrO|w*52ST@#`U7ZcI(X^kd@HfjCkV$yOjVMCFjHH>mC>BGdLsOV@6CQUSCNd6N!JdX1|AWZyIOtiJ_x9zoPIKogbK6yllz0Ek~@rbQ0R<QDAOZnSrRrdn>IP0Yp>oYwz|T3)`diB<^%|&@0ufKd+h5KP1kP*ix#ReX;~==Mvy<WN^d~5pJV=cW2m66KRTzD?{y0_2_PIOcLiFErwPZ0i?1BxT_^Qh}qYKP<~fB2YWjU;LrKQaDexHra@pN=suWjUFXgwRcF7GjMR}kC?B}H+?;A#a}z*n^ImFv8GW{vx!*ZhL+_OR>FBRJG2B%E_Gx)65S4Ok4j)99pK&H9aCRFWzuOA_7w}0S=X@Z3?^8ONo05|9Cjk&uRaI5pU;tVGdjN{9;U#n9s^?>Fc0<pw`^3G~Z_a&ZUjE)aba*y(JOmCz10w_h##Uo*2IqZi9jaX1OFqQkKU9ZC-gk1gWliVyMb78NT}|FpZ~iUoe_YguzjM!qudS+>m?l*A*BlEZu8xVSb(z}U+OWNL-eUT;uKzjTA?o)xDrYw{>U!hG{OoP<8b2LdGwx&ZYNqyUa<=+4&h6%2iih@@jQH=*x7#$|@pApYY2PV6Zf48A<J83ZxxH^OcR47giEnq=#>|p7w{s+=!TN2%T^SOG!1xRSR2Uvb&I(j2wbOl>y)T#old3~b5E2U`5y<IcUcRf@h=jlq*olx3NF7#+#oj67BB98L=yv?433tt2E`@f@$T3P#)Lr)-!6>b|<s%CSGk%Y|=Uyrq_Ni!Lm<<*g0}1O4!#>%?Y2pKFVHk#C*n$B8hIt4ukTO<6hsA0LZR#cfOXg<CSD^tA-$1ZXCC5*SnkHL8Zt?L3xqi4Y2^cm#*+)xKJ^A9U6nZjIr%g$-L;f`#7A)QYZcb5YuZO;mnK#2gRzd_=!s4tlmrPGCd;>lrR4Y^|gS@OF#ZrkTNzwtLC<K8(mdRNdW5}36b_ZJ!v58kxm#=aUIv3|5CtA-bus>V?FGvE@>9~VJnqDUCjX%57K@u+bdj;s`$dk1Vm8f$cX}$|@aG0dJ|CzXjbh!Bd{Bry#52P&|C4ZiX=M<7k&SPF?sUJhs<?xBmb2TQI^fB0zu_)v`V*os-LoaCiQT>g)a^2RhQ|mrI02`q#Yse!GFdwQM4_E4Wr>Tg7ZJ7$0EXKL7vx?j*$t(5g4C=IilU?iM@tB1>1E{@v5#Ylpx9=w-%u|Bo;U6k((0T&gZV~*7gw}JE$SdMSN0nFB5VVI%$<jY!?R?S)fpsc1D<)_)qRKf~4|b8O(COHr5ud7D(mpJTY&pQWWBrFXsCgYFBL?WcTJ-Lf#7j}RxO>XgMiAv+6%%BcMAhI}ndLpkJ+n04W}#_U10wN>*5D7?>)k5+xK#0vv57|^-bf+T5MBQYGYRbfRAd%t)*qI0{nid`y*lA{XDH}0C>UGTlau2*_k%E*GiMBOw}&z}Afv<2H<c|!@L(B8I{if65-5YH`Mt@Q`Yz@jnj4!{TjN|q?unvU14ohXqRN3>QPKUQ9cS>5#HN)c%+@dL(SSW)D@zpas6_%j|GO4R`#(@Bv5C#=dKpuS1XMshwEdOVnCf{iDG!**+Ev8BcIKMeNc+6QV!Tu<c2d<}IiOJB4pJa@A6xjT|5;tj#U`^}LRA0?51>ZIgaSy~B^&vDHmr5IT;Wt_Yt1y(*UfA3OYVuBmJE_?feepOq3<-uN@L3TfMNe;uh0yOC6lrKY>@K?PH-zlTea;UHyib7MjZ~UK@ur=y33Hk8AJg31xG(7`7(>Rr09XLd1=>L^`El<7$_R-`c(Os3=fJ$wAKt5QoH{1%F>vVhRbi+e_=F2D&1DeuRJ9ltWsz$4b+qIW@pBepwGXgB@+q9#t6~`LcwwnhE~&gw_=eZ`&$}MzeD8nijXCDtuV6B-QGzUQ^o$|F!DDYEx?IHZ?py<oj%*?LF|72V$A;PfUicw7?MQV^g7TAw{@*$1#d(SE8TJTG$UJzFygA!m}W~^q;una;lL7bTqg(5B8|vMg&wk0q}*rFz8B#PSKK`ICVk37&y}?B5xFh`R|i-pT*-!wSYlJw;y-5uL)uTvgNDxp4BQ%D5()@s|G$w>R>!Kl{e%6tTZKZnPwfv6NX%jcM8L&^5OxnvlS-&sFYFv&oQo<7<D}JRL3}3_6lU4D&Pjc?`a(<@iq1d+xQLaGP_>8^`E!hjWC9tVZOl)4+z(n$vW~E78^n3P(OPCx{ZDT-{%$2e?`xWSa}V)ojRfrc=G>N|$^ppek*7dSp$a2lq1h83DI*G=5o(i28W8N~a??poL$QPT{yq*QH8E~&Ffrcp27PPM9MJghF9mXc*g0YMS><p$?Q%9)+t)@42Tic-K<5Z}>uvy)nxsn{-zf?tys$9t`Uqc9`h?6t&;^C(j32C0uk#HZD}t%mHTgB83W!Hejou*41jX0Q3ltA2tPN<WkH2`Nv_a*#O`D$CDQftaZ(3DxvN)ec7W<lm&d?GEUb-2Zd#m~<@FyJFX~ojW0mdMwL810T&On(Dn_nRl+VfC3xzPK-O@6HyYCxB;E?W&P1elTcQYDRc)$w$ok9`E|02KIy>1Al~?@g={pa&woTKVss-17MWUOJlp)cQD^4K2m)GLRk$1{<!l+DW;g?#V>=*RC7k|29uwgl^^ZBhSd;hAZ_xH@i8vH+S?n^3I(2P#fs}yo~&kCx-TJqgaRjoeL%@-0<#p8xuxY)DD<^m{g}<)PyCaa?p=sRAg+jY=Q^<kc*N818c4q-%h>k!yRhhP+Z8KjmN)1i@GR(l6J4eZi;u?>K#i7=qbOLzve|FC$ec*f^|>+rcA5Q&E_KD%(lwjc3wYmKuJvvCjglIC!8$3QLRAi{zv!KE6R5#Y=0F7W2J8Op-c2ve)y#(J9)s~CR9}$iaT!*!FLji$T&WaQaT0qDLlVR)SC8flC7ycJEL&GY?u0dv1NK11$OVmatrj!2(;$qhQI{cZIhA!<NaO{iq(e)Ny$*?|DZiH)A`xF$Do_%nOJQlkdErf(vZ)L<e~b7mZRS-R)|}9jUmr?@NT^XSIT&JKcg&~o-GoQw@Ukp?&Xu#z&7b?5{xhr^*a(KMLe;{v^s3>@(u^Ja3%pr9241RS^gDGEdl#$mr6ch0a3yYa(JVX3r2je2=p&<1CjimyU}-fW!TUf$$p+}k7OrPmKjJ#-q-4;mujoGvR(((l=8;r7rFwesmTYTG08+JmfkdzCj{QyRIicyNq|8V4K7b6HxR+BjOm4TjIGWZ-rQbvz0A|rcCF7Yb)4%IEJmr2i8qtk#Nca%Z{p+$F@;B>{wiexR*&cnD0LtfcZX|lq)2JwUxS2gx)Dc1b3E<&Jn(w8eFsq0XeXQ7l+THvhS#6$PcwvY9Zx}tHwV*88VO$n^2vM}g26VtXBaq|e4v{UjdL43{MLSgfkoEHKaUG0SxB{!29Aeh(>IJjBV9;|2MN0ZL$UAO6-O{($v;uw7H?C!`cf^8tavP71I!ys`9-*tr8_r3$G{ekF?#%pA5M9f9Yp`ND}uZaj)wi6g|+f@AfsM6#@n!*Pp&Nc44O_F?wSwGP(nXa*E0oXq+&oU>ZTaQf;eUTGl0KX%XBgCqf!8Pi@}$HaRlBdbI$X_`kUpV?ahjsTknc&r&Yt(0L8~jL@kR=UVtBw1edFAaXgIb^Onl%NO5_MeLOHVo}tzk$1=}q_3u%}SGnHW;qct}>Sc=TnjxJPe4Y0ekb>u6+@r`T^A#cz_!uX2MqvLbZMwSGi`A?~y$=gJ2o%l$_!Jv#p`bo!1hP=@Cm%ks-MKz{;s4X6Fr43mgttw^<Re~N&=cL<F9gaOVKhg;ZicE2z{&+1)-aa<1j>ucPX-d9x`nCVV`|Hys%vbnt*p3<n&P@*nyyvlbuF>3Kn<5mD|=_8w@ieDdqk2T2!ex2C>J#YAOkZ4?HF<{pA$xAr@*6w6SOiUMh5kgDn5sI=M-Gkhg=L<AIYjLt6b<qmWLuCjSE#CZ~3YZ-RPnFO%w5ORDa#l$55qGjMiRGpH8nAq*hX=mvpZ^sY5v{tkK5H{=2>C``2sEuX5H&uLv!San|T1Nc2hL+pk{fg-#i%!)RY#6#ASMVx{z2Jzf_k3=f6E&05XlFjE9EM(JMupeU4=Y$%)uzGGxCT?_@=yJ0BpUEB|eYv(Mg(sN1+yA;w(ap5P}%oIjSQW4ZVOu3D-EGqJRx0=wwc(-#A!b%(*?Q%@N0XOP5v=cI@P!a&)w61bi>aPkVjoopb2xB-cNUz8<0Euo{6j1kLf(s2Wny*89NSthL=`AfQouySN7vYC)HMR8Rsz*~R={hVRs~gZLpRqeUeIuPt<mqVgMIup?A`ui_y8mm_ehZ@H)60q6Y%i}UlkZ;LMGM6tKE3(0{0m4z<Y{d_6rGM%N#)(#&jy%#Js9z3sEdpRQxZTQ2$d)pk9A8f9}IFo7*^4N4K66;!Qt-!2+WsG-^Q*G_^Ydu)(Lth2nX_IBS$uKgJeTN(bMDM%Q1l|6bL{r1!<Q8xq$AYU@j!|REiM>ObMTY%!{%BgbqLAJOb$zJ>m|f!w1oT;pGvCOFF3eFyDB6H<U-QHX{m0p)um-CT&KoF@jJ&7;@1AphB9?&|0R^$JE4aPr~G?Je?u6-%W$LUQj;Af0j1IXa9ff=+ZBjUildzgi>YbMcQoWjtw1}%sHVEmyEEKOSu#e#{&xpVHO2IAP^5gAR}-RHa09OT2tMZ568ykLc%7V2*QK~kO|NO2*g0J1iQ_PISK<x0Gcz^L}k_MWtvj)DjGJ1N4W_D?A_-4GRW-`2kQ)%r)B4>EY4*9C2Ng$;^!qJ%nO1}CQztU_j)|oy{}Q$tCV_N2nvV__mEDIP#@)b9bav?!xNL=i&bDWDUwD%!oaYUY`mslGQ!fV^Fc^V3jMhVAHw%<!U=`5v2io5tS?gCsw0EW*D-a+1gW6Y$zYJV8Fr6H!gcrd>(vKgA={V`yEN&owmrB@0g+9_1N)O0nT$vzViCNi>2gMf4DTG}?z7ywSqFCCXB|)n1ZtkFnd(d#jkn{%j#Ri7o)Tuc9gBSu5QvhPgjiNpE>D?djXUqpX~rDJ8Bv*)&95@ba{S5ApzCJ%fipf(gu-<fG!2!6gvB8tVUe1npe{IxcNzaV%(!uv(_DWrs9;k?sJWq=Ul+un$n`Gi%<B6tOQ?@VB3)cxNEc4SR2XB8xyCpgR$UPD1s7av1LlI}DyA$Bi^F2kOH)i2j9Eek8&!oI6dl$EH*%Vmmgi+m!hnH-f~qduP$<OJbsd=FNCk^DdX|V|xED56Tg}69d6p`#Xs7hc&I#)WvinRZZI!_*Vp3mR)zPF;Z>TyKi>X_6O7L}N#PHyfC>~T79>B*LC#??U*j|rfDF23kF+6CB2Yul|d)uij%@o~K-b_^*IN$2c?S@x|^Ed0$z+XqB2|$JAV*lpr`L(vBO<r`qZ$en+en_q?nTX6=)WVsMBY7I{fqLSM`kSM{j)5481A}P}F&5LcDWAs68M!WHc*LIWon?%1V7F;bqdDT*&AfLzqCY}!&ty@r3h5ID%R)~lly9kfPZ{s~j*xfx5Q1{!#4*aZTwc;Gr<JuKBkca%S{fNLRNR?NrLx4y7`iV^*K!cH>qSDYbV=C{0#!<NO6B=7mkjc$$))Z2-qMzpiOa8VKBSLM_Z2Gm@~u$ci7`j<lsq58B#hEd**_^0V#15|PwUC({C@YKY@7cVRiZ!_i<MZZ7pSNE?8p^=@C;uaIpg69rF~R4jPL#|c!G+@9-U!~4(W@py1z)Dgwd*hwTyPc`O(7ovS}y&_x?cEvcr#5W#Ivt;tq8XeMlc=-M;NRDvVUiNS%WC8L3MvN{$nH0kO9RM&><B$zrL1PeH}8IGjc?nD#c_M#<5iLX(!46Vl+xKY6Is#xP8&Q07JB!`FDC1SeCU%o^#}{`wfi(I@RmIbPRgpTZO7^S;{T2%Fz>Ln0tu^5)zOrAT5pm}+uP=T){Usu&DQ#G^nR3LX!Mml}@D1)xciEE-|36qlqusbjQ^?^dVX*!G!pjV80`)A6l;jFM*Bsgo*>HTA;;!U6}bGcu}36}jS^^ip@w)H8tAgx>t$tf1Ih3tc!`YqMIY%+Okckf0A^q?kZ}c<A?w!Gd?8F6A)EZ+<TZR|gDuRgkix^{+ZO-@<pPL!{Ss2+iL8@s{gzQG<7GZf8NtnoyI5sn7!fP$1g<fMAe@Gt47*M-}BTszwwP{3KAnhc<a4D8U9BTvJjQ>-#mIO3GsC@f~OUj4tOyE1jCBx!eL&_D2uN`!p7K4Z{(0HI4o-D%_&7qTZwY&ePD(zox(n{EthgUXg6$BwAWo+Irca{C~x5g|OqPTMv11tuE<L<ioryrJqu4t+6kM5h6m`GCr*kR>*T&OQ{eQy2b{?!#`Y=C>=+P4+zTYAgl5+V#e!gS?Tq4_Fp|?1){0cz@kr>*XgikdYYc_EEpBqDGM+QEFh5}(X;V-;y8gawqz}1|GdM4HtkObhV&i8f#8+cD{(xf1JzT-&_Z}wgdIDE5MZRUUhZNIb~FfDRKN)TX`GKf_Y0D8g2&z5&t`KyQ)A|ESZq;2(HS2@HZgG_jr3Fd%Tr=OaxO^^j#pB05Yc=cbVOf`>8V#>Isldm705NnT~Ngqvqh4lyUB2SvW@I!rH+RuOQ!m0i=HHH>gZ7Oy&0!d@<19Qu^jHFH7G7{hR#Z_lT~CL5E)1~@F-m_{392QNF}-<k+O`@DD!COk%sp;i!Ae0JX{f{A2KY`h|?m>C5awJ?v6;8+cqLs;(XEf|DkGr46#>k#1K*oCzO-jsH2Kjg~4EGQ`(!tbQekSHM9-a@RbIGz_Y?k8Y`nLL_`#=t~JtBl{MN_nhJ9y%mjh@=MZkjRqRL*GW>2e$BJ{KhJFq08t5H$Jd{6j55{M~sQRxMY3^vGK_uU^l~hDSH4=qpi^U?+R3Zv35n;+%h)@;u2!|6<q=z0owCG_XjWiQXK<Nn5s4od)k=RftzHbh76n!{|M3;&fv@S*`d$Vm<vE{HSRAVScI<dw|@<AHXrFcOWDiG<4NOE%nm<7|ITe=?4(|AhgDvGIy3y*s(AQc#&_Yra7fdrKy)T)-LvJ3)%?818%759Mzgswzfpj5aOkB{(03j1{T$GweZCYFHQ3YB{uKDT8Ypu<DS<33Pmye7p;4g8eS#sYMlJX{bJ34E8{r&9?XXOt808Y}Q3C_n=cFx@B8HVRzz033J;El!$%R=@@PBL_S%D=+{k6EWX8fRT{^3~(KxQHU@nS~Wlg8l)p&h4vNe!K&@R10Wu3lR(afG-koJ8AlUb0>Q^_U;z_ewnXg?K?N-W8kM$zhCn9B?Uos$=OI32Pf$S;H3W4T5mBKJv)jTI5hEy6QX(Fzg{ZP(V1a^PvjPE8kq@ylnY0uq)^boF<(g1=Rchgs5c=D9{q*Z#LPBUt`*cF<)j`oEyresYFvb`!c@f&sL~AeT{c+Z>(;sHgU{pIlLOS2Roj7=yP|`V_N=PZZZmcflC8NDxuUQ{XdM~%qP6;cd^J$EJ=k?Mhq}J<|lEx@yj8}D!*99$%Uf;qAX`K)K!Y^F<Q#$Qe=#jq5`tmP_E-8eN&P(He)@o;bzv@+IY+7xllRmua1#8BIoflXA)XV*XZ|AIWRx79Vmvve@;lo+2q!qfg4Y`QaX{A@qP$tcm2p9+fED_KEV=kHIz|Sc{CQU7TM^!ai2S{IQuEo)@WJhtS|NZ@Vn5i+x3<mwn(`qe3r_*7Ix(?Hu9F(*ME$A6ssorqhshb<q;Fvt0&4|J-7!{#Q_o8mC?-N{^_C~X${1jv;Cn*IUozLxXr&D6t7lVcFM<niZ+Y$k*G|vqWq|<378^OT_-`A<&jT&9+Kp;~~Tw2pC%Wh*Z7=$6>R+dp#bLL%Y8P{WyG`<ZGmM9DJAkAp-pIeeRloL!xz~F>91Bssa;?q&9#KMqb+WSx$FqSzVYaR^4K-L+Il8-4PtH7pg97*PG#@WDtfr6slyMeM00m`WCUHySU%4OzYbSB}7On&wv+>T3@Wm%S$CRh<(OVT>mbsV>MXiQlg!bEO};}(v^J1t!b)a6tO2@W7oP>>J-V!}dGpjgrs;i*|Z%VxgjKXYT!Xg0%Wp#iR{s8ragB^m$-06+t?KmZ&Z5l95`XgC-OqAbreKU9K=(+N-|#7HHWhkyuTAx5B4L;(UIfB^;q004<N%dh)0A`wBa&IyqAyylpl4t72v;?T8+24kMh%KwuD5)4`#HoF^5IA2Ajm9Je{s$-3ygtJXvm~luynkuMNn76#u916<1WI=9z<!3N|w_hJbk+)~*^rby<|1=Wh{NTe&<@g4cFi<?=)$6&SlEE4}AVSeUB$;Am3YCEIb;4;Ev|70vtNz|eLa(;Xv(t;TR&CM%lk+GnJ2REeV45PCcRZI`ye+|Sk@lS|J4uNQN%PFU3d1!E$?JW|GE{AI<Hm6s%s?C;!)2?X3gyD~*?SvemuSjz!=aNiVHQ|sHmx`c_)L+E{hWy4SBK{sdB*|+Rf#Sm!3xSS*C33}-NJw;e_+#6*4WFNeS?`3zBauf3+g5vp}PSroWtZTjSP970%Oh?NFx=b)~d+?WgZ$tXyq}b=MA~{2Zg0L3r0JSF*tj9uI=%h6qrB(2&)kCa#sSJ-Ldp&(%Lw}D_sP6vrKFZR=%Y8IeEec@<j+$Fj1YI!7U~V>Zi;Bp!bS~WUodO)X{wv$iHwn%_e;Q?ywSZ(ioxKvVY1Bc#h}I+LaX#BD~JBJ@o*27%gsWfgy)n<M>;zGQv~^pCt=#19A<xjr~+Z>DV|1Th*lp%_z|OQG+4_zm1lf@Ax(n{?9x_ag%8O2ZzbGJFBxOZEK#(!n4dlfVEAgSQ@OwD8ASEV?4KpSXe2liO)E-q9^}~m9Y1dOcnJiMqJAuj-e?KR7Klh(_evblYVjBfZV1#&xoWY^PJ&IA|xx&Lb4RTlj3*U*4_MLzzcOWwdB4>ams8q&g`ipqOGb^hoPe-u*r9ujHNp%GU328H=T{q0EtSm&KA}pp$bkxfFUol5S#w3Ip-Hnk3Q8p?=p1T3IJSLD}A^rjP>u8TRG84iSqu+1j>IMV7W;nkkSVjPBg0Q3qTN&Q+_sA!HfN3rtc}sC#sg+-Y^8bE8QHHXh2RPq>ep^V!CJGWF9S3_QE^Gd7}UUWfgS9hB{n`nYV{Q*J9v<VSK#l(o1l7cIU}pk^AF*%Zi4??12O~4p>bhq(@Jm@B`=UC?M17YrlaS03<%3xtf3f4vrMM(-B?^QKEK4&QpP2>q;O$k7dCgqh*xtV(jG}h69FeheIW8DAra?Z(AqOJilxfi<Zy2bYZ<AIAtHmh2L;{VDks7Q?~WOm^bM$3N)IiUN!%Dv#{3?0B+nXs%yUv-9yI=+8kxP-AK+v8JPP*#Qy%ssz9Dd2|YQpL=<Ev$eC&P1b(6QHjCdc1wDsOaIxSc!ud*xsJAAC7sGG1q6Y@!U;ofa(H<d6RK@+X#uO2LBDn48NyE5g<AKk?TqereXJj^gVzf5;P6)+|^96NbbAB~Ad~lAOur?-JoskB4M@dT-MQ`qDPzMOUDjuN`s}Ic!&8*$8NN+PSxx?KJ`|iskw(Pr0xaqRFH;`Bvij{q*9A%K^8UA#@3;{}he)!9Ew%?}79T2R^YJFjBsluqLU`Z|Mej0dJe6x6h0Q`>7ifkpz7m%2Z%$_xcXfY-AB;2)@TAf-016Ns{jn*}8L{lt)h`4j~_O2aI=;=406N&Q=0f=V}f*^j8qE+J$)V{c4=wqibGz?1SN?rQc=4!SXKpSp+s!*%qp+O60ALoZ+!hg%}tFE~B)Bn_^d+j@iVlfg=uMTtBB%Z*ax|O%zo};Ryo(9=X{iNfmy%}vtlfG&_$pF-eP!-iP;5iv*oDD;hD99R$$=xu%Dz=g@_pGl-w&v&&jxA&0#nb>nkY{4i<IYIGD&Lj_6B6`PV_EE=Y~L#_e~4isxQu$<rAZR0m8i>|20jkgK9_R6pwu(LD~8BA{35wjK!!Cn7k$vRF~u%eNr{&iMIha|r~Y-%o#6QBp$&CtP|3nc`+mF!Ml=bYT@)txVlS4;#)9a|i2x8x45)A$OKKyxlmb=pa8{)By&==|%Szs$g;<+fWzyxzl^fOpHm^2E1=BHO>NP#|=dPzUy$D-sCOMjG122t$!t0)PH}CHIAi%P|$`fIQEoaDb-FyZnxAT~NUY8EE3<)HQ!4q0KrZfpA5Kc5nwwzp&j=#M;dpXAY7sbhL__;4MB@C4mr8!yIoCdpGLr(a1&gir!#>dz}Z|*oH1O-6y9c1xIgi8e^Pf4PqpvDI(JkU{2i-$C{Czlj{mG2_cc1gla#5m?<Gt0HRJ%yySGx`leLP^Ui!qmNt&gJ3vc*FRpK5s9|<XN%DELYVUvjsch+yF<TEQi#qy`oSEgt39?rn~9$HBU7jC>muhy;N}(Xkw|LM*maKqIPblneryXyBWc>G-I&DfJ$Aebi=ho!on-$4&9&u9HCfq@CHhzqi00)L)pgsX0h7Yg`FG(;OkASd6D`JQatS4rFS)<zR-&rZGR>n0$P&_cW?a}YGS)r!P3yBMGoe-8j~$YZMDVu;9z<J9570p`d~;?^}Z8=mpd=>>F)kUET9z-fO)JwzM6;x^(Gfc5+ifvE5=EC$4?w>DW(bNP>Q!6;$TDNau5@>X$t4t+A+)%(^@?Ii?aGr28uwzKO+z>mnQ=#Pteen^q+M47=KLq83>)1e4?=s3;|eThnv25nH?zHtTR)%6K6rlrrm<84I7LJb9?dC3k&ilhvOyOHV8SEkclJKeF^D%9+&$WQNW_D7+x>{wVw@o{|Jzxpl{OdIN@U>9KX+DKUISae&31geDttJJIvy&8aAK-o3ZjxA|Q(~oFz$e;2&~W#=<Gbg9N;XxU0N+3zf7r2Q2{S!;}3y3hqHu6GfQsuhmuCAe!dWdEt;UDjv2gX3XtB^<!B!cVF?c_*6v6i=n0*MG>}pdQ&it(KN}CYNH|Ddiz)KNe5Vl-SxRb3I&XQus6AR#!gGBS9-`>GiQ4cSK3+F=aPIY9K@IPt$sm#i^dP(_A%J=2Ip}dF#uVN$hCo!r$_0xoyrq=1WgC|9aW_NQ>^a;uf3Qf2Y|5SJdr8G{;=i&{Jt|2ByGy3PU9GrU2}mbRZ2dSI?Kcbj1!Z~!41jnH;PI@TCCW^!a$O-A@X7lU3%Dv#H7+jcz7RSYY^Y#2{N&<3D_S7TPhPu!sC0oqU0I8M<6J4BW_O?A2GhH-&y&^ny$~NM-G|<u#@=G2rY$lO8s5teZtnmjRxFan--e3YT;O-g{teh(_G<ra-12H7~+bJRJ`%#F&l4|uVM^v<Bx4Ge4T)!*`<mkJ(CLR=~J8yKGnim<pk_exAugX03hn>iCT*3jBitkh&aHs1m*Mf7M_|8zyP*iwFHzbOMs|C*)dj3X}D+BEaM&XV^JnKRR}kAf<ZkiY|t3N3UG44*P}fk(@r$HEqRh#ImNvjT<KR}TGWVC;?@#IZnGB@A@6;k0&)3Lo!(~OV@Om4j$c!mPQ{dH_Js6;3p!gN;narCz-zErV^x3HbH3ZVI`~jw1?E%qTbsGqKrUoz&LTyN*Ul|F<X_l0Y9Lr@mrQ=|*HiR+`eLks6V$Kd+bm@42&_5;%EG><GMNmy4TU(!ck9=OSl7-gYAQ4!-yo5WzJM|Sj{mFi=+h!!NapV!n8ODpwFq=>XIoX2to?swzsUsB99)_fgxUaAkvC_ps`kBfaor3~!|XBt?n$aU+Hdf0?v-|>at<wCgxv%Z7ZBE#=3E|7e<AVL9RodoaRFf!#SvBo<QB#u8be7-CjwB5sPu=#*ua}HYzBB`%o+zIuW{WUW^kzx={eBm91`UxzW2UT5wy6C-z@kR4{(OnoZ);4)V|{(ASd*cZVe8J=+y6!1-GDz^OKXAD{D7D#boNwG<Xwr16l6~`%fImA$G^w#d_I2refrV2IQx$*_;;*Ups7sHcxM6P`2{|T@Zk1zP1z0vH0H{P<et>{;!AYMhEaYlnc#z7^QZ5=y?b@S<sisw2reT35{YYKc5+^VnOVic0`ogORbbe<T8U&N<;rS>n(n;NS*?=n1lzr8lB#;WHtrm$b?u9P=W~W@8VF>_&W?qX{n9ypWAxetTI&JF#}$C>ID0*{M;hf@9?X3-xt|nIWp^Dw*+8}sO^e5?W-b`zDO<JduAeAGd{0K;iZ>#ly%rxCy~L?ZtM)=?qon>i)TbS$a}5%e9P<m=W<5w39t#>>tn#)RtBckcQPUf-Hw2-Q=d3PYHaX4UZ=?s^+j)Z0a!Jw6_dtOR2M8br)C#%KKKPBgN6eLMBhT}<4(-WU*VY9lKjR1PTwi~xo+EjN5Jh?Jv8EmnpvM&;}xyCWMy-x=!Uu=SDn`L4LBEdoHj7#fssp8!X85`F>W1+Ogz^<>ov0XLd@ZSxf)O96NVfeOA;-jGQfG*;JCw#LQ!Tn{b33Wl^2~$OApnO<U;WeX65}yqkC#72*F!J1IIYlKCn;h)^rYV9)+>CuPEqnHO*_(W|L0#L>bmT+59@v1{sLib-Eyt^z$dOFcMv6;Xps9#xe)i<b2^+qJ7TkOXbJ%5WBxUtW`uznxv7W$`&OzaCl91{L*}3KUBOe*u#VC9tb%uhmp+@fi<3vCYZ!DOw)B0JHWETD?~Gg#}q(+5VfW+HX3~d$Okor?4agSv9+ZtFKi9`ihQEc?1gQl7Ep3#+6HB20e6bOqu(yAKn<L36U9roCXM@{Z^KZ>+3hb~-DMWnww-=G_#$`RPK4q<U+kH3$@8a3>i+}O-7E%!ISh<*iw~4B<jB#JiNg3?L(sdy;(Rwa2mm}A6QRn7o4(%wWbu2U%QEej;4&ClWBm{LpY+L-EA<AHmWR-OB5khWErBQSv7?OG)pSz6*`$i9mk+1C(m;fwC9k^CqxaypcnI27;O6E_lqx*Wp+hrd5v5I_V;GP;zE=VlW|Zi*5%>sm6_D8>LtcKAbmRN9ka@w&-bu=0FdtM;AuJ9>wd&`>BTojw6)=U$1437~Tt51YfE+4~H*-aF=!UbQ2Ucl#;2DOB^=wDSSxv@QNFBp5%QejT2>fI&pos>BKF4fljpo82a~NR+Z3(-r{mjElG~YXP_6g*95MLJ;hcch8gzZwFb&xqRk%?JpiLDL(DoJGn{te#Oxh>U$_v$5QQm<5BCyK0<=jiiycX$Ph4S@|zZ*PaxuYabP5;pu;9+k(`WyFAWjFVjit@ZVA!zgR-u2bQzUuCzV0)}3qj9@tjP-{LoB2#)h+&9=p9U*W<;RJM^k<e{Pwn2i`G6P;EBP+ZZJ(5UBTuIvZo-s*pJSmxZ{>VYMCD(#@mABU>6mtXpr$S6OAZc@lqS$|S40eB`pl5h%kSqORI3yasg}dk{;`?wEwBddu+e>zb|71|auNzaEzWX%pRvK%YWHp?2xmn>ujtI-1!RD_I;N*(a!1E1{M*gUD=FeIFJ_}KGi~Tw*uhuDXn*O~aKy1o->!YMPK|=J~v~EF%HR@X_$>SjUdV_(?ew|Cwd5AH?mr1L>oWC#+!t-#ieA(dgVhCo%tn%6=XsWTkjcJ@#Zf?Y2&Lu(p)sg|}1b}JvRnfh}?*_?T=6V<fXH=fy$WcVIyQu5Nn}$Hrp_l)A&L2yDvnQZT4Bzq8ZSpzyQ8x7SE|}<bL>Q(ji3vi&LKFlmupyByC8{fyubEtiKZl}v^LcjeAIrhTiEDP^L|$n<B3i7h-6IwaU|&(r_|lMO;<R2Q2oF9+6-944egkNnK%W-s2!d%$oqepijOE2eOnkni2O9yE#~YAL9em@Oev7H=qgYgR8fPNln4i!h!-YgG@E=I`0~KG5uS3#yqJT1zSsX18v%||LYq$+@309*)Qw(Rml*1M$U%^Iz?jW+zUKtjCSdz$70nRWNC@aZ06}Wxi6@I+frYY8BaF|Vg?)W=-@xCRQU%NIf6b1`Lq7b!%m`c^`P-K3bg!4xWcVpV<6E2jjTXTtZ;j8xFD|KRwwn$kYY|J_<o?@Xxq}8U0$%sG?Qs_NXD(On4KwYvA<g<zHv?E#qEbgoKvKXHvw&q*XpKQhekI@Bn{`YyBgh9~c0Gl_m*A|=#Sq>)O!pINo#u@@6Sb#_rKf)$_RQ(_65lmwB^M`T>w3zSl7H5it9i7oDSvvC=8~Q@Bsz4g_ZZU|M)s;ZH!57Nojkzk&iO`tQ?d!bFD%4u5Pc)mmkuB0m^~%0X{}ZP6-!BbFM#H~<oiz9@fK?}in+OdV?k<k+Iwtqb_4{G~;j5w+V7MGom@+U?TZTa!W?}}?*x@Thp%<ZFTA2b<ScQ!JMHM4=HM|uGMlKwLgN<A1#{0xxFnKq~Rymo-fn~KLl}0yD0TBeq$l@%Ww^Ns@)(e;1aedM9gk`|^8jN8|wC}_N<cKlHFt=FaAOLFvi3sWkewSJl*8V1rHg>||vX?eRw5yxThLW*HGRq(o@3{h`inoL!-o)tT?hy(sXNYM&YmbEnol?T-hhFlQ?9r&f)Pz_-qZH=$U959-Wn$0!dHJhtQ(O?lgQ^aWP|Eg+R1e^(_XG>Fu$H#jM070CH3w<MVZ|Z3C9d79)A#U+y_-H%c2>a<PdRuk<CpL$ROEE<Q3*XE+?7WNM{F6DTDVJ7S|N6I!&Kyrfo*?$g|mc9MelW3C$I)pXw}%O2=IHpVh^$sL`B5%r>H+UNXB~ug;F2(nGRdS;4D8^_BPrj5>w?UtI@M=ZU$zifIQ1>yMme?u&`*AE4L+;kbJ17fE>s1Qxj(;YSKnd95gL#Gd=wXyFPSV=-?+3jTmXQWljfYYr=S98yChNqB5OtGl87|S|P;_<A4~_z~qVrpQ<vvb5Ulo|59C~eA9pi+cG&mn!J6Fjs$T{s*rc$nvXC{2G`}{I4<YgoYTCvBGfu<c}bMFj;SRTEFrhdh>plb0Vko^B%<hT`N+CGcqmL5USB;D*@SLklR9Z`pE4&8k}6J+Z}pbjCBiL>L$6~}@6Gs&-w1LtbWx$$E@(+O>Nqzx*A2q?kQd=u=K)FX8_y4~KGthOf{a_1wQQVI9X^u*d|4IJs&=biLQ=K)4<X99CUrKy=l<>ZRAh37SeIc5fg$tyfe1kUQUTvo8H+U&3tT<Ikgp}=F&zUcRj8Kh1k;pwKo24}y*Ur(g}VkDOU`*fihGi~!ew)lUOQL|1mqz-cW5~<13uHQ#A}Z|A(4aNL=s{2`jfCVIMpc=*@QaxrIjfD(cmNs3TnA^HYP~><fitdIk9G>ye?%tr8bms@itt6Q>*%{L74g?I8sVxJkf&EBt50KwB?j2*38ULf|IKG><9)W2<wmFJ$mRMK{Rt;6rU@eZz+6P=i`zoFxkW8TXDioM*;%_@7o{LA@gI$fIwrzK$zwdmRN-B4rb}6;6TGHO!L~-OjF5Mpz+Lo?r705&0^czL7bFip=USm3RGcd{-Z(__QC6Dyp63zo<@Exars@@+o-kaJf3JDe@lyML)&W;jyiOhPp<&e{f3C84}?jUg%|Ww>4oAyU&mH=E2?B5F0!R5fNDU|^{b`9MS;XzVaiH*OIY)t3MU@ENZHl3b-)E~rz5_F0wR1zO+YNSov2+X8%+I(@0Tm;hA&^?v8(W4qTD_H-G;I_gv)HFh&KO?b$<Q03V2s}gB*nMe2-Ppkple#sDPt7%6DWf(a^;^WWN<j?IZ#eTLRVjg|yez@H_jvJ_igx`H#{o+$Gz=F4<E5`M-ccEK(ea(ARlr9Q&K3L~<iOch#{bVxB*?X9L_qM$j(wcu7~;j_kfqGRHEqim>T+ckIY~U)vpEcJSCS>bBLT1jtzRs?-zX6UhuK3Mi(q!UKg_Xu8lP_%qJ-5#Bf7r8-Zhic8ts_)(XA-W>}E^;AHcuAm1HAV8#-|GhbQRsqS7i;TCRWTAN2q6GdTr-2ZB5AVzKOVx~iReBOKS$osVb0XSa;XXE%metDuC)%J?m|LMBpcM9TXmfRIqG<D8T$?xddV?C;<#rO^hk>=cAs-=v==3cnd6>e7FzmL*9?1xRNBgK_4=4sOuqz)huz%^1aCBAhChQ6MLmaw3@m@0#?w7jd^_gJ5k;~8E5Um+2-@gN`b#R-E5_sj|SHO(Z*t=|Z&)iqHl7#33lCep1!0lcKua1EKxbg3hkCE_`8Oz}V7_tCSW(jPhIuH%*bH?%!&j4oHYD-nAAb5s+O`r)yVF0PGq@cvhf_#hI;0!}HmP0|%R~-w8oA`fuYD{>he|lB&AODchC?@h}jWhb3TX*?>plZ2iNflPIul<%?OYyWYq^gm~PVTmROMO~+98Q`9nGm@`0*xXdUo4vcZjSF?!GZRNU8z-;176sY_ZZib@#UGPHTYD^9TBQkJ^12&yuxX|rXKb|$muSGtM)}WCpnHV;UYC8nL2MD=n!t=qf`ILg%U{LvuJPX$?vuf!7&UBwRxZI)ii&Z^8vrtDlt+VaEQhFBPSEjYSZ8sPe^^Hz-{nxe~?xch}<!1s<Ug=tP>&fd&i!NgV8k8b7>zv3B_I^3F-Ko3|z#uTm>7-QlAFd;Slr30?Gv{<jGu%AiT&K@_WS|`XBX$DvzdadPaYeoiuZILUDHMycUFlmjong0|>}1x|4t^tzim{^QW>AiUdov1-H(T?tR69S=_9mB|r2q1unDOXE)KGdnZa@Vf`y-yy3qT;Gu;v$2|%!D_FuwR{an*V&4r3bGf(&cb^~s1O6U@NKkLP$^n0^+5!Bra_S$=)i9pms4m3Dci!~nID*rd&3p=Aop{JyxIJd0j7+mxk8?5|vZxCWyQ)+d;qlt(6yiEU!TTygrn>QdE_9yw_Z?b+_)t-)Vu^koQSp_%Y8?yp4d-Dl^nBMGmv-ai!1}fn+Lu0Z-OtuciiFA^QnF8U$9RjKx+hHOui*Tfh(~G-QvqxBIV+CX-!ApOn9Q^gtdZ?oe&?6rxY>}8t8sf#3d?k4H=i(@F!}|Ds+BFHi`3?fOWO2f6VTtz@T;LG&si`y1u+kI!trn|4(09LW0(EXD424TI*U9RS1br${6=@rTa~03RS?@C&fN{OSQ{=0I|yrZZ~YmX&c}vxQ>%TBj#1c)AnxK2;az|}V+&=8wvoqu+8E-TAd&G(_jAyi>o@3k)I*H*9d8u$P2WKNMwc}uDsHiArIT(;Eg^qEjDc?1<)1ju3teGaMFaC_wwaF({tya1XX7?c4s2#!gxH${8^@Cht6L)v_^>WiE!2WIsV198;jZ%;CQC`+mM>w)W$e&l5=rcbKrL!-O1~hbDS=UOV-{5nm#xDIvureeqB#tgIx%5=nnGi}VWLr!|F9t?9K^IG6T*+0qtVed^G*gLKIeiJf5@;l^a265D)W{n!bZXdV+bF{JBX*LwV{$aAtfopGj$eeMtBWV-dN&RFu+(@ti6q};i0iSg@m=87vO@q?Qh1SNHQ52GX-PLx4N~p8CryZ_ej)SeHjTuG7gj*4i*a17g-_sU1)acbZh|4t$rzIPv3OwQ{}B9G4(X@^$nemD8!X)Hb$`~mV|q6>E5K&<~<y+ZX<?|sU}K(LqZ_kJfNLk@mRJij5;9<w1oH72%Sb;cDsBY^oNf7v?ar{7v7lav2-s3;DO;N^{SF4$09L~jz@qEITvr#G`Z-gL=|;u97$kv(fMkRKpP)TT8R@<wFmOYhlt<B9${=X1Omb^a*SN#Hme6OTwzT0pax`Zz{acR1Cf|-V4gsY2jLuvgu)WoE>s-afHat(3Ng+Nm`corZazh2t28`icK{UfL&_=C<()sZ{2O7j9Usg$2XA){PbJcxoD%1c#+Ay1_V5hxSd%!9Th>sVh=o=g-$5T&51#<l=I<(P#%>CbT4kZKa)eQ#%HTuaVFO{AXWp9MH4mbZ0vvJ$Z&Gyd@YOZiu!f$B@UzcwnUWU<EouKNsShnZM%x4fIHa5e=r^xpZ)yk{X=Gv%F=#uw9)8e{KaxJwM<urft>zPo;>`nRGb1KAK+?D{K4(D$qjQXn2W%6P@kTS_LCG&V=p*$q^NGpBC?yrQk-+J{hC6j6P(*Lw=!V>&|7vM~=pA|jYiWpX1UGR8^}m9rp0O$JherI(6hjtIVG&td%?KKtO)k)(iy@v&pg17m7N}x;IDEwOairS@tp%pTZCu*%Kfvkm+FGOoalRw$H^RsB+<BHFKk|W~qP&{x75wUR!Xh6YC8%S<kLc;6)qAPzxfY)mFsPLpuFHtxa)*P7>~AH7YfxMC#GqD5d90?pD#0K!X(50TkEK+pbHXJkS*2&6JZGv!HgQ$99Sq-5s1=|AP+(#8eu2N*yzNHenVr=sJ-Y{y4JoNlrKE2E5#cCBdz-Jz#F{Cv^LiQz0`W8)MBEu#U3<Mj1Af17$)nHLqnot3!NxY7Q=XPWkLyW!8eXRWirvi^IFrISInzI{hlIg%*lLs6B~H46x|;OvEQ-t_O%)x~9wK@8F-WKE81Tlepq;ts8_JF#t6m=i%YSi(79{0)Zdj-kr*i8uTB9DwKR%9xhQZDEAtq$3oQ3$<PC%k}%SRA@VmzI1ToQ%65ZDfMD@Zm_@=kCelpQ7e9gkH9cy(>gT2KZ7GRq7$Oa3PXmC!?-l*rWxD+A+}Pj2-ULRRb~>Dx+6*ggyi4}go)Fxy#f&7KzOx35Cs@L5x|aIQ<nQy~w4flKfp2P!M)UFVh1fSl*vf!Ot4OS!a2=rHl*`t^lX6rL$|)BghF5Ij2;sk$MHTvH)16ObmO^kx%fP}!U;_LlAiwgxYa^eO2Wz5?#BNLjF)Z;yF2Za(*04K~yu#SiwJ9s;mCfK|ot$v1UZEu#r^NyE}cXGexxXsZDzH+$7%kFRP#*m{*;g@%rkONHnud&^kar_C8~rd!(Itl}0&h8$+aKPLi`B>AK(ft{#Ge%q0Ge4|Bp`*Qjq!>MI-gWh%%BEVQiSh%Rk&KlKj$wzBCUjOJF47aB_ZfkQovx!n#JSZpMA!Z3{&}KRbXy2W52K-t3sw9Y*-uH^wr^&4XVQNIeRzNhgctI>+Qy)9w8#ik8faa=@qU0AN($|*SB3=mqbVFWtQV6RSaNfO1O7$v+ojj)%7y$~1gG8T5-V^ng4x)(NU2+LC7b@uM(vA<>^sm7v0#IH<ApGW7I?u3wS7y%LOl>uo43yY{Z4Y^i+qs!k7`n4YN+6;7k!~?%Zu=JC*Gb$n4l(b33r)#q)xD5VN_cmF{t4Chj}de~x<vWc5=KH=dS+wBK4aKds;X%xDOf;=2c=aGL;2N)qby@dkpeMzTG<NOdIP(_)ql&xRl}w?aZW%NGFaS{Z0yo+`(T_M>}2Xvv+1TIl_bAeRD&wx*Q%gass!0mjIT2=R${E07=&2SZ76e_-0&<_`cwyvsJvb3F7?P6^&#InTZmv_wDX&YxMKXv{8|M3f!Akp2|Z6f=OQsn<|BC-UTBU0*K>p>$c~TLjnI+wjhNlYV`rCY<ci9#R+>V(M7d*DZ#vl7G;^!HWhPkNu`F*IfE;Y(eDBGFPLWV9-V9{=;a)l`ewYsgFIbxBpQr5YF6pp=cRuI`G;RbHRKpnwnkaplphDa6F&ryFMQ<-eZwO89i(dI9|0l$QjwBRZaF%xAsKj4PUv!p3-)MOg?SkESRL|iJMN14cVTdz;Zoze^ulIz{jLzN2jaZz%t*8QRXVErn{5UfxY9Y{1rfCJ6H0_+~n32V9NHjz^6jIli%?m}~^-p;+vHmTB(0ww`6aqP2_>_d@5Wd@!`O-;2%W^<lC%5snS7)O|ql2~@*&QrxA`0@xGM1RG<|m=cD|lx=(&{*Tpy6pBJt%7CGLQg{Holr`N!`8bD6nwV!U(Q`ABzhOs3nk08SO)AumM}Z5$Sqr1d)bf*JK&`vmhQTg4P9^FA9N9R(4red{bzNtOIqvSi=(U1|UfvmpoHV*5Wn}#_UWbDO5dLxvf>MdaAa?5JuyVHqJ-X>F8cm>Mv~xscL}A)Je8!>r1xiui5!91b-vn6*f3|lgJ@Nh1YOPuUb8nxD^9aBDeVAK<%Mfp629zA;AVkFpMUMdFUo@wDN?>yE!cN*YIcx@1vc`SZ+(!D{3JA-3!_Feh7ZYK@EEWqbVlJ!(DV)TZ!e+<U1i0z~{^Q-ngpWS56_i2;wFxzz$9lVM<Q3OEyCvb7C&X^_oFuvX%Mb+FADB0WWY!J^wQIMO+coqAC~*$}gjSJ)AMseNS(n62CR}rX=PI*E7*`@cez{2AkMfmcNkfW!Y}rT}&ec^S9L1>QgC*o|>EH|H4T$yZ5q`)0o0;W)R%azpBTj#)I_mDAR?Y<nA2<CtUyF*#smdMKzT!;Mk6mu46<RB_%5?uMat+WWRPnJ)9{v7%n@wMQrjEj*jP`_?r!>yu|R&fM;|fupg=-;B(Ze`xsSJjC(beSn*yjGMmzNG_m1+g$)N5rDA9*6WV@K+Wrna3GT9RWSI%4bHkh7-Dgr`!USO4+Un~5G;z>?aBR0-NEtBJ`fDH?E=Er}$~I!NAq7^ybU66dT1kqMZuW4+UARgT(MN#Jl3qHrdv)~GFA8PhxzGZzfvg{lMFB9W`P$b2t3YB~PeO(!B1UcR1yGM+G?^smO2eJy5RxK2bruB`rs$1KVX{5(Nb(uj3#8qw_6KbVo6M9I<E#N<HlaJi?(3=HcK%p{Bn0XxsIBo!YbQ2pVUu}Od)re+3#cQMYXkkU!iXKy+_J*>m$P@b|I}s!V}6+E4|f%nf?Det3$>+%)C!2VKLA(Cy8Eqh_|pJ8B^y_RToWk#q%$7;zil(krJ4h{skCjC`d%{Yt&e?H?|IC6K&*6;g-zuDWEPx$8GVQ)iR+B-z%wX@R*rmwhApeSvaMt^M8eGoRi0mx>#nbXVCV)o2A#F6<Njt%^P$aeo(me9H=pM+kYGq`*P|k$Dl!-Ao<m_DR9<?8qsfR3ieFhey9w%+zYuK=gy~#v^vQnxUTPN?5FC(jNs9TTLq<vs#{7Hz>LN83V!TE)@qQ2?9K*~V{S$)1rur27UH}_OHxu6fENcX(y4G?LP#DrgD{I*hk1m`U{LDxU<#7F~iCnT*zVx6Zmq5>5$)`HKaZH-P8iQQ0L*!vV7qaoG*lz!<HtX69@0*JLt$0Q(I2C){lp3?$R2I6M%3ZVC45eo??etB>)8xlprjjFEMNUJ229`FJQH)9|PYDEcdx-PRKd&XwY&Pd=+!2juUJkN!07a(zR%Zp-DbFun$GG~}yzBr?NC9U)Z*lRg=tARA1Psi0K#IK`qVj_0XUD>n#Zc^6OXxxX(J_1_kaO|i<!6)LUb62Y%z!Z)6^xHQTuvM2omeXB;jF~q(SXSDtMNi)nP=tvxEb<e{wv2IP00TuxV{`drz$sj`fVVzKqyrjM);7k_gPWOIcSl>*Tz1dZSNyIn`m4#CKwW>?DCmdjSch57jg4^QY6RNbSznc%EV?<%S>Sk$($h8DNT#P4#IfFH=;iANP`u$+5^TE<OpZE{Nsb(FCzoHr)W4`HJ2~534DDSjh@8*OZmWfNgOFt2(NvIKhyLo8#x8%g@j~fyq`(ld1G^xTN2zM<J;g+jPPw}Z((D3pk99HK%a!oWv(NI1mKL8-f#mYPiq*9@$+niWq$hsdbQ|Rm7QcM(=1fb8+#_)We(%WU8`K0(4lgO+<VJXvc7hw$FDOpKfTteqoo`aCzlZWp_TY|vvsIX6MJiX9u)DEGsXu!<0IiKxIzP#&X<nj8HG|8hUzDd`Gb@KdjQyJUwT|0rlo+a?V=~RA<FdVcy^ZB2h!uF#=>iqg+)#-HW{$4lfTC2v#{q|rj!LOVk~@nj62$i4gW*Lbvoof96uLth{RE0OR2|`?5%G?fUe6y!rSJQ^aaZ~c;3i4h>$4%f-+DyB}Wh4^0@bSN`5<HNrrgaXQQgFUSmubIpp<F;=8*JlQXho#4gtq%|j1hT(IR4pxk4L04}F_ODWM_S`s!G#bx*^Xq=07Toe{L*;nynQOOZ<FnVNBS`dEP9zzJrw4@l9y2q=zraZ2lXnAk2HEU8=thO~D!8?SdadcAlEW<|&e+x>aXV`4|M1Q*Z<0l9KuSS*J-g%%{?2+G;abAiA{NJ5%BwfgEB_qnVMxp&kS>RE|t6_U1izrwDRz$$zyFA#K3-FtBzja0N&L+$_S%cFL{2{}xZ7_%^=J<zsUSFCOX6>!Kz8wuT4HbG1kvvGe-NhB%8iY&dfb2a?Lnp6(c~mJwct@l>GJO)6oGc?#H|~xQ3n{8!D{R@BF`){CwlR=-)5J!|d<AZu!oq-*H3eH28z(IaSyJoitA}r_YVEPHbf63w>q~d1^dNu)DNRx%4;2HI`V^W)BUF(tP=0opI5ZoEPHOt!Q?@Z2GtTC>oN6C>Y2Kxg!h&TRP7a9*abeh#fDX>69bI;Rd(#;7J^&H$f6dqQ8)UvL%yV;W%nXg;T0hws5=W9U|9V}2J`D4PML*c8ht{c}-ag)X@su&ThmGNIG3(1~0|(0s8|PkFu_VLQJP-1+4}|Hs8j%=2RWBs?h|E%Xk1_^6)|aX{cXFg@YrL^FD1nX)rYbwdoWUf5_@d=d^{$`Zx?$+uy3raZ0j)Z492{aygr3bFLA3XS3;cgr1LQQ>I9_Dj60@Cr*ABvT`VpSt#{NhZebIU*BVlXD^4C03`s1U+2OjHhNZDyj89A>hc$)tshE|-qQ!m6Tp0L8Cj!}Jd?Eobbb&NYeLmji`7g26-_7yvZhQB=S{xy`MRfEU6easm~!wi+<$A{za48L1^)d1}-9&|0vBv;53K=3<_s#LPEq9H=SPO4{hXb4B$Ng{y?1E2i6Zh>cEN*WzDSj+x@1&7b55G_GB2lB^e=z;U^l9X%@qz1_i-&8E7eO*P(ND9RVbI2fjszZiV*DFIA;u=g}gq%nB_z20BfA0~J#<27L>{d$i+~Xb61-YPA^$-d0A1q!2$jx?{8+s5;IY@zNNXehJ-AWRBY6@<koSf)WKRqY^CFs{4P^pXfBs{)mXunhmoFh;xH*!~Cw1t))4d~SykpZ5;e~p`4P1U0$x?wF5j;E^W$4|tWe?%Cclc1dtf$|leR;3;gs%hU&5Bb^Heu)&Sg{3wo*6u*JzHFj^k;rjt5oq%&pJo``ro_mDP2M2S$8a3Ip|M0ycdKfgznoHy$~oGTtx~z`zqP&>{H`XI3Moa*BBk5OafZ?$d6?9+T==VbD}GO>C5Ja<{Lx@ed$OpY0ul|dH}o5~J=Q&5Vz$UAcutL~BhsN*H_x&<N)!wpYlWtE0s8dbnBAtry$m+X(i?y64{n;B96lTipdy2X8_B}Jk;q`ovF|sm@piyOVRm?-*o`6G<_OBvfGaJ$c^872H&>4uKMcPH9kX{Cq!t~2I4(8{WvE|73?k{qz1m8EQ^RWh9V#}rnx1(BziCWN4FZJHptx}$>kPVF;$tS?YI~s=HYCt5z#$6+n|_G!!dXY9VR$V;pe5TK>O*~N>yT)}>!fjTITw@h*NW+G-N?ib%!K)&Q6d(vh4CuyL{^82%~Mx&ykFTYHB3yg>L80C$)*C0%g(@K`I#Gld=V&q3!(CM`<Q(!$gA}s>3b#h6s%k{m3Owi65o?tl)v>(+DB?#aW(>R3as!wIF+2ile<17X-^V&0}@V-9c=EafhPPsNwg4*y!y4S(7<lHz;gdj>0qigun;Dx+E0+-x}Porv)}$3Jj1YyjKrHc3J`qchw)$1J22O)gN?Rp=L3gcDw9I>!`~~Z0fGATKb#a7Aa=j2BfYO8zSMo#GUZjFc=<Amfo<gS)TG)i-K6YqYW)beeCw@4(WkOWXZyi~raR^-d`VGn#6K&)wTHWxI*Zrd?^t0bQxd)zK)}s*xIaQm#St%Tmr#c2Cee_gGtGP`&=$u)Yb|2v&iw1+KHB}^#5&a?6Pkw$*kl55K{fl4C?BYJ^NtsrZq<uLp6Kfvol))mDC4&PqPa|B;N*Sf_wpa%7AQP<6I=g;)fHi%dtpO!-?unoQR3pvId#;L&H4Cnp6+T)tl{sGmA6|M$=BjZEiT030`cBtU^%`E$^wbNG(<fV{Gmfn7DU7RB4mJeumTGjJ_r=F_yO=Eg}{^Gs(pt&`DF$Nnjd`cgE({tC%pp@_-u+38lM_Hn>-2R94Z6{TQMvL%A%xtiuQ&)v#`_WzV0@8K-?YT<XWF~*Ai1*3A}CN9Q}tvIK%Th`HE0a^wL~g5SC3e>oqKQ_bcd7IN~-A0i(u9gE}L6qi`axh<1j$t#s;XqRBcu_1DH@S#Z#}=C6hR`K$fLFW!D7?kHK4pL7%b_2@hO6?&|{I*nQvbL+2eEG>mV2Y2NcArU?rgJ8XYHzr{0pJUVODnL=tUK)|RiydMN&{&l^>X!kj_eHejGx5O^8lK>%TkHC3X#%(eR34r7UD6mW(TS}k9#=7ZZ@FrT=cAxtLDj>GKA4IKjE1UY;uL05z}k7;kDobz7yr=kpxmRAa`_Hbq&KY~5dZ7^9W=48(aLVED@t8NC4(fR*&m_ld3{Z+D#S-YlxS)|E}az<ICZ-MS7H-S#4`D(yb@I=gp4m#;DnBCy|_U%lk@5XERCyUjsg~^1v3YjV@uwOjTQ-SY-H6tOv(!fk`Fl9!2*scd`uZDby)->>cnxd#T9)8%R0h)Czhy;nwDS)dILK$Iu)N(LOGtk3Wec4VYx!CS5<&OmKbF*(FE4$#X%`MGxD6Rh#x2FgoL*x<7QRYwHH5quY8M*V=wWYPx5l$r@?Ms1*iX&me_LhDoci5qnm<nJTIR}?N&k75*UN_iihz(2)_C3-{@U#w)hhlio={}gR0X};tRh3G#7`&Gx$u0lp~%wum|`O*?7e@2HC3m%m)-6xX*isl6>^T^nCIGpVn5dY<n=e_h&cW$t8(YQrfSN)bo|r**k2x{{MvVHj`2ykWgJct+yC(R$Y*hZ+<J)Fs;K2!Q}c1v8OSJWExYi{1?Q8?*pWz#Uim{Hloo^1rSU)R04x1jnd<Abt(1e=ZmX|c`nQcEtHl71X4U`obiSsRGSnAQqI!DkAKj?;p68s#w*B4P0rv<#=)(z#vZWU&+1m-Q<VziKi+k2f&I0US8EiDn1hsN17p^hZfsEQc^X%lL_Qyj*v&NZi6A;|8t$Xi9nX>nzfkJHiBjd_OA6_e5^|gO0WGx2bwfyR;TptB1h93zR!JN!zq0(gTu+k29<d6>@iMysUpNv$xOXx7x+>6IiHV{III4h*J0J5ITN{KcbKfHix)D0G)aQ*ojYna2;V;||Zu>{XV`IYQI_`Ix_jhBw--4gClB|^;X3(|6`80^k17fSKk0oBe0*`+e&8PaQPZetV)GKo}Zbhix7*5>F5h~-g;rLUmJnM=x!~qZaJ;18*+?K+81RSfzEB?)QCY4WgV_H*V6*rnP`c_!^gg-u@c1S+Gep#-He@oi~I(>fgNc{bFD1#5SP`<;<b34gn$Z(Ic18Lm^egVrn$%h%^+Djj|hq2|*eBt+QOEXsb&Qtj9Zatq;>lxYZ27FxD_q9kCmxQzRJaNJ>d8f-DABd13e9({Mm^Q>yddN4F#dx$!>^AVBI}`)&%!6e&m)+shac=D1<Ub-TnAZO7tg^a%wN5b&z69&Xz&qVXhp(6RH_#+fcvy;0mpkq^badBk=cw$lNSmwNb10Bg@Ub*<tNY`sw1f?u2>D0fR5}BN6<}#-pL&prLN9x*;18Au)1OXc0QHb^&3+?<thf{-cW)i3&LU_(xZ@#=Z~RkE^FEL&-*^OikZ!+kFxKLsWuwTJH2gpZZ5nDW$gBckK}di~Y_9k=R2;RpB*g^AV0+t92mT&<an&~XCV%pLk*?tRWh3}lH76--7l<QH$g}!0g?<+qG!(xQAkBdH83lkr^ux{$59L7Rno#zYEAK*jN~PAIJW)*cuWa72XVGltCiKFQ!G~roR_UWgw*C2+<aNgMVnf<G{JuJei=s1Cf!x3!02UWQuikW00z1T)(p;w?=i5)43{fK_1XdDc9w->W`3NZ(2&v_LZ``0!O)ZQntb(wjj@>l=S(bfM#et2CJRxFq8NB&;Mc`-<6D~45WP6FFbp$ngdOCK~dypl`yiJWADIC0P%m?P9nT0JVWG$C(`OeW;bLVm52ygGwS(#8T%u~Un^AWOrQ*KdUtIIiwWi(UhH>M^0P}$Xl5ubV5*{c8>S7uhqNx65RD3kgpHW`YPM@&^pnyqwud+2To0N>8u(R-U$RiW-AGAag%ei;{51a7RuJw*xqI?m6L_f?rh5a_jqX%<@+roUp?_;cEJqC-*})ND(R@OTd)k|)hB3fcer632sL(HSZnR>%4~4QPie5^kH7zM&sYXHzm#Rsxk?%&4*0?>%}<Cdsa5_IlYDRcQ;ERORXQ6hA|1nh7_@(uVsoe*?pzM_SyvooR>}NOwUH@_85*!WgNf1`81I2VqFzIkxnD5%mDH-$_r3G+X`#|1XwkwW1p4BM5F2OmFpcf9q~nLgt*|&Aps+Xr?V@w*U#F;5(%YneFN(5w~6t;ne_DE>x;GT*n`{=LtzYht}hNrVY%FkG&-mK4>YaZb6rJ4BcBd8;m&kY_YNMfzpu;G^FkZ^v>=0_S&M;-bqKw&a1{1-{pg7$WibNN;_m-*2Dgt{a{8H6-R9k|MF`TZd(_>KPJk!Kvt_){a2Ud(Ao>Rqnc>t)bGd|RY|NfiX^$Rxs8ps?sp-ZB(^$wA8O*B6djucxmhKMh7$J;+)Jv79wQ+0H<n=(cD+vQH%5t}ufU+M&+-?=7PTSd1t?LvIZs335aQB**^j8ltz82!_wwO)ji)34iodLt^-f@-)d{Q*?=laxBw5dDD=!k_NDiOx>Q=3C(`l^gXCs@-oYZz04I05{z>tE2fTk+>)0NV%JS0xitfPT=bZ8yW;A@zM&VP%OIg-ng8JaiF=?`+B-AA5>2w(=xr1H3^SP;S*_dmi;aNXFJO9!KMDa*n-tpU%f-ie`S-qFw32!-QS!ahU@*!G8{gdVNk%}}29$Ku01;jp!&Rso$yE(uh;<?fmQFT{{WSZ)1NF?$vjcx(0U5+M-$W(%Y@Q62~2p`{o_ht{nAs)n#53NT#`1+Iy=Zy0?t8B}Wia@tc&@3T5d*F2Jrapr@q_D%>C_AIUg1<ve}LH4r3s?zUyd%tulKqmhg<O8LN+jeYtm1H|hS!i25&{wc@ipq48<r2OpIw;Cw7Vw6jVLP$fS3_3o&%toIhv`3VAK>H^rktChrRb;966NxfY_O(aNATCm&b(d|yN8Q*kjPt{veZ8{u0wRN1|I43)c$KIYl75R5;kI3s;qmK>RiUupNgv~EQkdh@}bhxxud|lmJ&1u_7}3!)V0Py`XS^wr%iGvb!Nw|0`+<3(cu*<=ta;#KJt0^FV47pK0?~Q$hTOEU-Q&;lGX^$$ZgF+(7ikuV|ig(swZ3LvvXpn%zthm+!uHbzL~1t>>ocVCP41A#qvnu0ycw<`uip9U*pqD+<R@25=+qsEXT@moE-?TXUeR1^!?7z3R`}D`jFv#yNA7)7Iy9BGJYbd+Ni13vM6=-SP|ZkQKEex<iq%^U+p3{L*oWY0t$%Tm<K^13VAH@9ir<t!-p#wyTDmd>)Vb8)JI5w(U87cA~zG&?eG#-Dt3z>sp1A6XFwE{A)}^)Au6R$V{VxfM6bKR)J2yK4pp!ojWQhG8J-pFI7OaVu-?zx!@qdY9*q^P2sV9RzTs}|f2%hFKy&*DsRUx)My@DCoej$e&Ly^jW21FVRVnHT8ny_9RwQGS<dO{jV=$;h>sCcb%~vWYfJJ9n>Pmqi+LNk21wAVqYo7YOW&8tVZTTbM&zAYnzbtM^7+=(M9yi;7;i~xgBU4ar{>PjR@$k-iEnfi7+GZw+Lxg@yo;h9UsgmuxdqUV|qCfJ((O(3_-dX6|_Rh?Mcvh-rfoH7x-SDzQwy0=a=LhYCGPxwkfpcPfS94F>kut=@qsob42m=gz3jN`<kZnMw6R1u7txK(zD4^1UM4^@#Isc!4Y6C`i2Km@v<dp2ECRDMv!|cU#h0mA7BV6Y?^vtGCuq%JTqe=fHJh5|02S12n5un)606~eA8esK@<!qt?e8wDKzD@2XvcBHo=6pVoEfPw7Tc|OCqZmZ(_;W`fFw=C?cEM(<mJ&uH5i3yQzxXgvN@{TF9oVKp4%jKW!r6hO)U&Tm(#2^a>Bp_#(bemaP1>#igwP~D95KXzVZuLub*-ig<K63VUOL2*Lx5TmKv*}v@!m3WN7&)ADzHNOzS+XrbxAO^3PFLe*8}_jNPPe}0&f)W-ElQ&BHKF-(WD}Nqtrc){VC0TTQIK?6|@ka0QYV;goesGNlDKqqw!dx`u`Eot7v7)VRIBlMiIE1`^u<1vdv`nG+95<a((z}G8eWEg%Rg%<W@36c%rU&S%Q-xD8V~_XWuj^kxY35679{#g%KQaGJxG<@JcB)c89H`WyE1)O&dM-geoCj2+^~;e`sZ1pr~xDhGHxI2$pos6D-TmR|{ZHSB%L^rD@0%eH9wJ9l1>+;e?>2jn}(Hq}0xLqSXr-9+%`+nxGnB7|5x+@pj}=#(+h2ds=1C1{Tk7hO5k^k&R2-AfZO4WnD`~L!Tfz2wfW5H7ucs??c0(Elg?Aa}PI^b8;=gV;N0XITJim)X+wlV097@>L#2C-cP;nuzW1_Fwg^fKFg)(L=Rv$7CMbXXh{Y!*_5@e`5BrkAkttCC6V0_mLrsk1B--_0cyH!DHiwrp!q9lAM$z|<C3n&B5d4c=yf0qO}S$y^W)i*>80-T#UylnrVA6)LB>?@6^&5sw%h!gl9XF9QsD#|YU=l_5_}Y(84(mbynG8S0ks1O#whMxGn`W0U5x0Zu|HUe>&n)9RBm+Yu^{>`EvK`S1SQom?CfnD%8TeCer+22Z6ng3s|7$$<ff;Ie=>)d`)RQ?qMt**2P-H%Bl>N1kt2*BQBk&6W}yf}dH%;CjXZS(c4bwnUk&avU;^3(C(#OewwN{UhEK`<H-nd#cR0{KtNqA`!o&qo0H*;8`a?)Y=-L%odYTxOult1J#?YqlqWT}Hk+#PqX6d468lI_V`e~usLmYKJY21^^n9=85N@G2%S1FIsEccwG*P}d<nN9FuM0-t}c??xqX&j)NRk@fL52=amKLBMYyp>ftg}7i2?14;y_pyim`My9e<7tAdyu@)(QPvEe8{Wb|pFe*075b~m?Em4F<<+&&M6nWOmkb_yVHY?5RCxm=H7CKv?TxTB+k6+Lz8Jk0kPLe#)4{FaGn&rMf&sJ;v5fG$y(36Ii;;W_%-U;y&5?Z_BB=@}F?sQ;t~gkYqB2z)#AN<c(^PHj@}vPAIf2GRo)np>G0pPU!06YY!@~pWa7x27j}C0*a9?jXqLN-t=^GAlW%7FOF=6+{@mSeAOjmK}jeS4=m4Mt1MBTYbK(s07R!fpI5_`EE%!_)AqaZT6nqL|svaP+4L>rUs?udLqXM#R2z#AV=2&DEf-AFh1n2Bq*C9;9mPfWvAxPjC<ZXWQ|Dr}<Cg0Q(U$o|Y>nH8+9Zvht=X3SBx%wNwBrg(Ip4Zbw>Ndn-Wf=nH_i*L97C#5bJW#6#A(Pczd3kgebrTATs9)QDkt}q~T<sreuQWp)7&94mZJ7{UR?}I|f3Hp2gRRLLWFlRjpX!RCasw);FwiXDD2N4D^-@xmVotYctBpnx>^amZje2TS}F%Os~4=We?r^HpFz%kJe5dg??b4D1~S!@t+&vFQ%-+gxrhRS%s`6nSK!|C`{X9azg+3JHTq}32?VH13gWgV}sIW7na#IC<ZkADS=a2qH-Uo`Md`$bt;YT;-Iz+iM}(O`qgsZm9|&PVwgicjekFZRzn>?IZfKn;h+@Pi{V9P&BMS0eua7nKvFu$+s}w-Ab1T2;sfnR{N#;0kssfc|<n&FK%2imc=X0j1`Xou(cPNkoFTnhi-bJ=oSvmI#;@jAWw!<`m4B7-xM}!j6HM?+bfNAmlH~Q0W4anFeaCaNq$~1Bj!lUliVmJ|=IEbJlPk?C&D}#}xM>PS^g9jpTTqGjK$rF_Sjp7h$O7jWwEq7WO=TPv!%x-%a-i-IIXMfS_w2z;9a)%iB$f5g~^)5(e6Xp<epVE9((aH8;wiy%7MOJS09-$@#m<dUq4(ryW(vpgOX>i;c+?A&d}+BE!8OYBRV_c^Qx^56^cNY7Qg(f@#W_)2E?uue3Yj+hM`Ubwt>uG)u79aEwlJt?z(IHrhkt8dGgFx@ewcR2Ntfa1fI*n}_wk4Go?2Cs4jAoso&EBr>X?3#MqI##@Dpr4LRS(L*c%UTT7UY*`j9FoP`?{r%Yg1RX0%I{)r)!ty|d&uxK8DShN<BMW#&x^&Rkz{sRtBJi5MyUwrhTP1Y*@#$8h%m3YlMc)bcnY_Rpg2}zmAm2DswT__eI?XQUu+02qa9@>R0_A&2so{isOA)Q*jDhn|RcZeG-W2%XUT(PY9`C^pyq3uW+_Pc739}8bbZ^hlOx|`}%&j3#(%NG@3NVJ^91NmGPn>V%HLdrjXd5z9<Y#js!fox)nubsqt5J6&VXakdO3)}-1h?5*=nTP%mR)8NSz0x@PIDGW4JlI<G>+E|vrvjNOPb7^Vm;FbBmg1nfTuCcOVi!F(6n9;h2&Hzn*5=<KV<n<3cRzF51s}t2q?kHlm=SQ8G5Ul_qu1=dqGC7H*$mm$f?j&$LK84hbV(CuV66e5j*}euHNl6DxDE59xqynmGx*19ydOSU?-V;<Cp>Lmc!e(+=W3|sv)GM07<C}fkHoGApdtmVtn{`W>;KKpY{=*7Y|m^NCqXtZpCGgW{NYrD@89tN`8D>%GAvm!yuvnK`4;ojv_;C^GJk(BMLVJK$md2lM8pYj|ycvx#i2Go$G=%1mo@MBEgjEBs)iC6W<WDe7~0h5QENf!ODA124n~h+-4kh?=1LA6kN4t+ih;W{2fS?Ye`!5HG$J!La9hdc6H{QLFux)6!>B0c{lvwb^ivUY}*@w@DL{o-cN?6j98a;f5L!WWQBCE^43D<T0Y^%3zeL0zX<dpArJsh5;xZT9l6C?>}SK~^19Oh1Dl9fwKm7?o7Z1ph?OrA0D2^%=m*sH$PM9-ANKg#7;%^qiQQ?w_<9UR;j;4|fbv6+h`5Ckfm@;_Sx-_+-L%Oc5DW>sa6J`&1$>~$)C%M3HuisXA<1LY7G0Rlw@N=nCrMXqW*OhKt?6dqclrgVWz2HQz5*l%T=st|5>(;~jA(`H`)Sj8aO#4n8FzX_m?Y)_orzRjEOW|wg#MK9jUm#a??g}byfAEIV_Nyfc5@xvOg%-IEPaATFR5=`fL@R`HfX94HlEV|NIf1pU;uA9`4@+wx8s$-P(^`9jmC7^>mg+h2eG4lv}#!)qo{yG6<~b!D-+V$@g9R4&~%;h3k=GH$cELJ2NJ?jRj@qL4@mr_09QYir<am6ZFFZ_v<~B?@C$%W+O^Mq2Kt7$2&^DBUtb>vK{eNlF^7&+z~MEDL+aOFw`)PMq)O+~Q58zA>6R53BFSVKV&iM<oBsR-6-0H|3r_Y%cHA@SD@T=pjEP<9N$4O3>>y@j)3;d8Y_OYx2%o`OdzCZaA(`~`*6Y3E0HL%&5amd81nHQxKYTvF4W*{^ZX)+SeC;Hx7W+h<j&y#?C2(V_y3GJq$#jbrGv4Q*3YI$YYj}Qchce4ob4$P);O947v(<zo%X=df$aUhAI1W-nhV{Mz;^<Wja%e^rKNElvcx$sF`Aub=M>W{RN)Vh(xY(c@2$@zas<-6)C_tdFO$l-njSr|tk8mR(2rD2!y|@J$hCPRYS`@YfemaW8msI2{VeH{wRPe^c$Pi~8G)lpkXHRC1(RBGG+1H5ec>zwq`(r+%U@QSeN0^0iW3!gbkv+BtRvk7o{}qytxPF_0BDbG{As`p7=1iH*Gl!?0gDvM?8;3Hzen|GYuAhF<1VNZNf&C9@%=K7%Uv$v!A;qv})RmfUY3=(xw`-MEEV}gGwjY)uV?(kAZGeG}k$mH6AtYIJ0!w=%)TQ$<VN?mgvmB;&tkiEL>|*q!=CVr&(64O=*7HbZD7;KapD$Q?CfoL4svm16od10{*T`kQ>bEhHx#z#lk*-rXg!|XqMACGsQi!o;*t>)`XR`1YpPJM;eK~$e*#xASKyN)qiK4%;Rg@<f(TP_v0Pq24>I))P#b_ljp{<!^RX?U4Q;l&ALaf6}%{h8Z+%o|)_udE3s14>F>^`+BfIlaDa=^MH(sjo0h;9X;L0&J1JQP5uUKxr+9SzQouwS7So#YhtE4>tC*Vj|yZWcY736{awLP%lux0C{UL(9>x#H7KhdGMiU>@l^&*;k?=KDp;63cHlvKbzrJn_x=(HPawz6l=!LY%_zNzz0jSgxxE49UyzTntao8&099mj=)~bGh$cYnA=rAp!W?AWcnP=Ho#5|9X_CbA^G8_aqvTO9MXU|OzW)J2;eak;mSJ#fKd|#g9m$X>NaYIqXYe{IRLJ{RT__Q6Q2T@e;%EjM#$qIrQ+424|GsrhU58YA0d?%Un<A3ka5$^zo0CsLCaaqgbDoTS2vSE#c?g53@{PXUn>oXtM*@06`LSXK#%^JnN*ph?tmS%=>s{yDT_w7ah*ZU3;<<g?<BBO4kVh{mgeCJ1+3dOs9vOQqTpkX-oh?Kz`zp+Da;6=N_Nc=hN-H2LCCeoj3O6l@fQfZI!owMXk66kNsP9%a2CLNlqqo)jpmP$XjGN`&!~C;G%azZY-99pL*TyA`@xTP$_oOkj`i)no~|InZTaz(PXQf?kLNrokjYdRC(CNhbC%n8QpLsP%%%f{<7_iDYF)qYx;6nI1S8m=`rhH+vi+G4eiSbgGSbt4Z{E=^M#_m3m+cGajr0A1&b-EkCSJraDJC!34P>dC95M6e1ITVga8ZDutG$u&7r6%xug(noeX3*d|M%PT2}y9~r9ljxb6f<J&2-=mP8AuGs2GRq3ufLE%6ME*-TP$pTiRd2c!9Sy)UUujWSGY8*hF|Q?$hRb*%0B4cCX<yGWs>rmD0m5Rj*A4(ZL`V!T&3+Hu{%!Zm*L<+S?zV?G;*<v@d(xW>W1HwIGzlckQ&d^zPUBG|!uP_Wnv=?R5ju+q;a5eLeNhm<(<1%83azD}ahe*Fq2Hj_=v(o`Kof|GHNuO@8QN)<UurSI4&JlS#2$=p_UNQxI`?G9Tbeks|9FXw`-27&Ed7zotMcVKeWo{2yIxect?4C}wH3ED(&oHd<TCo*uxG+l5al({NBF%2mX3tUtodF?T&l43!Z;5H7;y!>n!%#N&9rdA(_JJKtzb%s6cg8iByABUAb#Pj_bTZqB}ToJq4c-T;r60U`{fenyOHVdx{RqC<{Z@j%mV5iyuWk#EVKJ)`W1RQh$g1PcUzv80}D>kn#);!Iy=_B^RKj@5V*nWlE#%OxKWG0-A@>j|P7>X5<Aa-_WYUL&WRVmOyQm2{xeSt>Zh6+8GPkqa1FQWrxlr*wrZZimqs;S-SvKpdfTz4^Cx-`S(B$`kLsJ-D55cD6Y(2Is+6jvHW>ElSYXKzZ^&H?~Ch(@CjsO{{JB$g@wo_a$w^_-MPu5WLduuWJrE5P|zR_8bOr*`xT13ATx8JxWbQV$5AaM{lMVyfRGask&~Jfu>fJO|kLqOU#$}+@`|7_(|f{R2XYn^s0bPFr<>|qoLn$DEx9{LJh(^TWKhqK;!y&8Hco*xb;-^<j1f`sCd6_Cbx;;h@lI_LW;c#j`p*8Ai|?jk3HaG;AQN~LQ~^;B2-87@$gd0K7H8i7D$c*paq?#MF+`eu=5E7S~`I8t=Vi2E5Jw_x7<ugqqAo|qhPftgyka^C|DLGwOXEgJ%TysEgyhIy5U8&YV$0Tnkl=n`S3k3jlZDdF`V|JwQ+1(zuuBql+`8)g=DiNuP=rF))(?E*TxST0sF|$7Lc?VqIpsI?vqySi3w$6WKAVo1W)Qa<iE%PVxGN3p(StrQ}M3@mkbhH?SH5Ou%1ZbNK1!k!W2z-8NrgQzRaMj9~RBzc;SPn{&8tu&~)-Ig34eh0W9Ww$f(g7Y~cZ~Tu?o#!v|&6@T8Am^($(f8#>w(@qm_$47pLPlaBuk7}auOL$KjbZZV$Lo{kCvs0;GdmyDiY4p6KLa=j~P)EBsS&$|vHLHGPxQRWyK9_7bN@}*uWr+O{y=N&!CWXbVU*<$3O(*t&^w@fU#N46BWa*LZL>yuOUx_T~QPMG*&tzyhICsYN{cQ2i-w}F_>RMmg`omzv*g~HBP>JvegCo0rEunvjU3f<uD5!N7Poizk22_D>foZ%074pI90yLbV2S(R-Gv^%)lhsq%nZ7c%)X)X|BADws}s?nqE7(n!KItOEliuw;qH<WceQ2pFlsrX6ea{JkkE4;zt1*s%pNNt1F8gX9*67IwbKv5xYlRT|a*#`?390?w1*+GGaQJPR(hQ<5;2{otOE@+=^BsRx(9Z7%&9l2g?Epb2<ryxbrE;<a0T+q=DP0|&J!*yte)e?mEj({7nRaA+q`DHgoVkgDD#?}RrRG^?o)vVmFidf5<YLBvVn3Kxq3?K0Vb|)>rSsa}7VT)5}qGJI~i9Eh}kuu(|mrqR&K^V}_5U4pgT5g5p(6LX!f;Dz9WQ=gz;J1d7i@9qee-eV7fFdyv6N=N=kSI_mxYW#rEEJ8zwlcVN7)Qgmz7TfDB!Xd9fKW`f6p*>n2efZ={G%rlsG_@o<~h31ThUZ<@D(%^i>MLA_IQPh*H$BtpptJ3<f!#lAA;DMGQ#~*oMLYx8MN4&@`m`G5!suv!yQz_N}6o)>D_EzY5&u+g&cwQIIDe5&rEp8&ZMW58zh?LaF8&Uao>&uQWc<_PBLsFP+Ip|uEK;ozeGa-EO}8$%h?ws%>0zu|FdzJ_{qka9k=K+%fE%+WXh6X(#o|iR$_cZw_=z1zmfUL(sLE?B)~lq?S-vFK3V;DnLT7`kq>4Y$n}Qg_b{MKk!xF}-=;xW?eMDGvK~`5-p~ZNvGegmBP#D&Hs?UWXvF4xrMMTkWO_Tj=Wr-^2~&ilx&pWJnK>h*bY_-Ej}g`%R2q7wU?5IdXeJS#jVLDWZ(*ddb&OLHPMi492-%DxKfP4X<L7bmZUDFNhuc}h%jGyL(Zs6~4^Sd9lC<YVRlx_7c>#JAw7Di@2^iMZk`VArPPx1OMzMZ?v!6P$L%X@6jb*HP6&?c1Dbwt`OF|4x@A|xHr4#?DTz&)G7Qx-~<d0Z_nftkPXzGF&3lNm#st{Z&tA7x-1^!@OBjtCqF%2cnk2<@lVxb_l7N`)470rz^8)pW^pJgheJ%7qn*kGdx{{n+qI=1N|5MRA5R6a#!Bn(Jp)O6O@2XeHp)5ur&ZyPK`vTCm-V`}pm5x3w82_n&hb&6sWLI3aLo^kP2m9sOV4Orr!xv^WBrIrpsyGP!hLbtMjry6AH{%rUw)f_5e#q0dXTC^+#i8C}m>dT)XbqK-!u||kf0}}6?PyqG<r{L21e<a8JtCp8-&T+i%f5*Aqbd47-;r0;SoB0q@ex7i}{-YI<Aj@EScS!v@wH<V(RvzLC?dUJ{*A)OFl2q~BL9BKbI{LB&C|R<p>Rx2IQ_+G*s4bueASl|L#D@^FUa>6j{W{*}*>cjquyFasxors~3!PI*&LD&9G0q!~oW5YbHlYPcq*b^*dvXDD)fd-?RT_b}k58%HNqC-UNe}GjA7)s%F<D)kjlE&_yOEp%G{H7pqW&G&;B<^*cW5gkM0x}vuY4Zo&+hnccNVYhc~=D}WmNJ=hzA8S!4#g)RQa%gNVZRkHlrAi&Tv1}N}-CC>vCFtWo}3~SWSt%|8(Vlt;ZZjBkaB03V)}NP^KX!-+WAa(RHLY(yKLRKl&W?KU5S!+Og0X$`7a%LzcGKq2@8JQQgnJ*86(^LB+QA3b!*8Xe_n(e%@$!)%E~T3g9x#0h2B%Zc%IQkoT5R$sgsvk*QX#s^QyOAjA4_hND+9JdQVNmJ9nSjvZEe5k#MC&1u_9fyU32{-KW_J@G5>K$T_X*W&xeJnrn*<PV-fALa5+kKIz7zBKwGOt3z5z&{Ix^Y<Yhf!dE!aTocCOaX~Tvj@Pv1E-wsl#-k>^t%1LJ;`yff+t6iV-Ra9a1Cld9l?|<YU5_Fmq7l^v1Hs4-g8PpGRcj;$1bWr->rJ2NpDv$*%>kfU=W3eZoT3aYslx$_hZFKneSZu95&L#g(3{KM|%AWB$OI3nOD?i3<ps2`TS?^W78GedE<AbGiG?us#od_WF}aAD0DFqYN|6eWgVOwydCr%H?61)TOX<QNO?ZZTsP*={zNrj49kzZ`yIU6i2U{`7sn7kP&k`L;Rct|hP1*cKFaOVB}Cx&l%bsM;(e9k(>wS<y+On_#Y|KYV3r!w@u0h99%f;3WW}ouT-BZVB6P~r8hri*>VB4~-4C8(nELu2@T2qS)K|M4dKhD0Ppio05=DBN*7q<Ur;-L+7M%;wXqv(X!5T;Hiz$J+YS!V8(0I_lfv2zsjF2vnKl9T0@e|%P*=gvgZ0rx72;UBlO$P-wGhj6dB-w2M^$A`OM2`1DJC14Qbw}tNTWS451)XOzCV*`ot7g>lg0SaRbfz6AJo+UsZ}SFi%Wz?QDRw-MS6YS)UEYl9%g?4la#KJ->(dK?aht~U#U0-ZXprta1Msn3ZqnU4-8j-IcWPG~Ia7m{6;qo!CKJDr3+$vTz-yHH0EB_0U_Ob6Ask%7Dz*zh<J^S0B-qz$Z*Ix<0dwyR!FnHf-1IOADuqa@S&Vx^ilE2zsjB)5BD}8R=&HbNY=}5B&$a7$l9>3yqU^kWAPTIAA{3b8;WmV3j0xTgWg{*+g-wJ7YqM&)`+VHZ|BqF|J8sBFp*yC`{}ccqrPSnV6zlQjPGL$<O4;Mq35sF<4f+Pk|FbRt^z}zQ6`q@b7HkqeQR5FHzRJV2A`1K8gSoq?=~ALypdcV)?&bjp`=DBaKp|<rH^Q}<hHMcl_GOHXm8TI-r``a$u{oDa&I4mwH;OC1Ll&pruU&Qed{RvMpS{Zx%*`Z>z$__11?RWmCE;hxjD;gFEOJA^=;r5eFA&al@A*2;eRu>=6lN}I!^N+)V8(a^63}|m?6kcOr{h{as{f?HI@Ec|WOXX$y155|^L|m)hwl-DP}xc?E#746Sv66Lim?CwzONL%t9)_Jz6K~!?c&1^=;NLsYBYY)$*mGawgo`BZ!BrFgg<KZ28hUEwoz{fRJIGrto<+I21&heqbkmLYd`1cq8H!)pd~;>+yb87JMp5=)-revMYr0cM-=sN?xKfxFs{heZ&Kkwbt7%^7OiQ9df&9(Re?&<)VGGV;|zDx4s&m1y9Q#cXqdb27O`sL{so{3VUz3;C_(oP$mpX;Xd|6rF4|G`D5aIU#vi%4{_yvm#e$1Uo|FQVo=u=My%gAS^ikH0i8|ldDvFx;jIOd|__&hp;vIAdoX)e>NO230LsNyL0Tq{H4V|o@K9fo<f{KuGAk7z}?Rh9%gwHVc%WvxDQA$->tvD@i%EhX+o@031hFJ*m--hbt0YFU!#(<(nl5M(?(R^sc{w2?Py2|t3WFedUx&0!i=*>tM!;PY=;CC1Hl}BmWSkGgF1V*W|aK$PqLn4VEk6}q-tMzoWUX>rL5`>Q?iLIrTAAKx11L<6;@yEZZn2X)1nLc&qwbH_~w)=`UxMW=pob$UN;bxM(+w0{~YO%o-IwGMu5n)Xk2hD_12v^I)e4f)k*Vt2-Tj@5s10yu=B5~RXK6%W)P2M8bqcME_wat(`{qxj0SWx+EhB_5$l5E{qC>(aF<|m*Jnv^l1CV*#3%27!?S#kjCSX?6pnRAkC0|ySU#lPD$*v!!er++MT-M93t>Yl>J<nWw86{NGOaZ=}*V^23uWY&VLS$Hw9T^YnkHJS9`R^fvUA;LjTwN$8(%m_k;UuwVeQhsyJ%_TBv+`>&5_KfX$!5Q?XcG^q(CuAT1avs|ai=6;9r1t@v3Noiv$u=VH>+!Jb%e9w)r<CWuM(9Zke--f5z$&0AUR|N63_Msxdbz{03`0(ePLp!#mYOoH)QaFvhsE7@3ly~)N-)|HG0_!KwQMXvS_EBfy4cy+F!*BF-DB|m5%Zri*F;`XmW|k_fI*UJ{{G5w#xeDuys=VN>wFs<TNAUpTdV4bC0ff_k$15a!yH~)s0n7p7U$&+cRR!~i}OZIii6sB8M&WGa*ZqDC|P&t3kt?x30Ue>qSmqji*vG0LSJBf3Bb>+UmL40B(n<8Z^L=k9>)VPbqZ!j=$Ew$U)&*~osc-G59J4AfUSmR6WZ)b)M_h)gJqlA@i`}vP`M1Y+z+e9UZRyQpqdue|8WLjditIUWwpP7z&v^fvH;!e-uU$+J;9ma9`Rnx@r3x(o)9h>NGY6b)SO2+X{@=g^kzVAs`|4l0RLLioPp-U_dqk~jWGdy*kR-`PKR>O;S&vd_a@YC2GngkM%fE$)-`I_xZ%1DYkt_8RKpCy*75G_mHrmtYJNpHg=nA9CucK(%N~17o+<$58hLRxTXdd?qCRLki0PLl_~kdUxusEE0>t9wRC0%u6ZDALo-Q?W;E;-?xgrwyZ?oaw#5l<sj1Q^ccze{-Tv0~*_IB<WZAcpE3+&iUrt0-r)AZpTu`w7To8!f=?1$=nU1h$&xRu6CTK}tZCKFAdrj(U`mGn!&QG5xpvpG2mn(T4_i~UQs^$a8+{y8T=SEnE6{K6>6T&r|3B__a-{wF!<HuO?y9)sZan~3V)h<7NNoh<k3C516mCk2iQL%;^kLIn=Qo&pEANHM{ox31S2+>vII<DNp|u#0ySWV1e*t-w*<V7EX?Y}#w9=iEuH{H20n;GkEoM?zR{5ne7W&My}@$*dp`U3g@Dodm_-wj*eH9N6pDo}{U8V#JS22!-akGPKEG4b9mq_ax1BDMc@1#e<m4$|yStrH$(2bsnrNmWNQVRIm>cL5vY5VoI$n5CM=j0%&XErBKX0sj=~VJ&xWZWtNn=KnxL6NW&w{aRDN@a3=XT647IluhbqZ^+^TI61U%_E-0-eAIeY>IiPS-zM_yWlg>WyigL3pY6PRRHM2z>Wl<iWY7P}EaIZ2pwPNIAHVylkzc6vn=ZUIy6n;bw@(FQHFoh{4KAo(c`paDkM(c3R(%&;)EmtaH)2KEypO^_D!4ivPWkJKE8wtlk_bG1p%?~6wj$ER43u`vvqL1!E3Cib>ZaR&f;gu|Tkq8%r!Hed}F@SBTH#$88_Cv)^DzS|${n0X6{u6QJf1-HL0F2ft$YBuj+<HZXKn+=l8)c&e3S*RBl`sG#4@$JdZu^4Ij4gCE##hjCzzsB_Gh31ndf@ZXm1v)knN9i!yIBMnocE!GT~~b_h$D8{opovF_AAo3%YiY*9$&#2g}+)tKNZWhY!m#ZYRL8Otpt(5?KL#~%oqeKvArZj;fQ|bOu3Zrrz%sWj`P<(l=AD3HxRI*urWP1bTK_aK(+quP=Ysu<sCo$+h+cVHV2w1n@8Uy%^h8%J6^H%<=N;+#`e9qOoL-yDv*IKY<tNHJNE~mfYx%PK_O@J_E1F6D69La(>HbA6gw89e<dOsKL=PP0?rnzN<?;gw0NV%CB{S_hWq+RDyKX9r&Twa2E!Gu%-kzTXxR#*1S4A*!S=HPodeF1W_(cxv<8Tg4TSeBHv?HAdlQN4B@ehe*ih3XS9wWr&W_uyK4sV(plz%l0~@@3&VfiIYDLMq>*uJ(UbF2va5DmmAD65*lhsR-OwOZxXLga5l^E(~XAVgXrF!B$etM#v?|^aFhzugn)hm()*+lFdugm*u+5ew6|BVav{1$fLynw(DW(YIa*(2tK9C5u?{7=3wxc|+MX7e@bIyFP7YlkIU8ewdXP>r%06-=w=BNl&Hct?Kcga;X6<DvDD{~5y3s9U2Am|R1S>hvTV=B=<eZN{!KpbV9kmJKwR+?_y(rkBB;P3z%&iGGDnD77noWv~*US3ja;V`l@;y;Q--4b&S^PCP~AXat`Ss%SnVOI<8I%HrvZvo!4ZHpPlJ98f3wBX0X_G$F_^umHa=^_B0}m5m;&Hb4Z2yD1YlT2N=JK|O_dBo@O~Ey2VI;uMg{nJW<Hq`1$8#rA`Vc1FUiT42~pvJlQ0Jyswc-Xmhy$M3tr<Ue-i)PqoMDRK%DuM^@V<wGTK=Evf+<{ZKIC3d>DzgFCy=zGUz(&7qBdjwR4YgIy$=N3Z9ix388NV&=$L=zOUH%OjkIa8i|EPH3lD4i+14d_&AU5yR9DqWOFDkVQ`jh(}CGdL{QoMmJ@Uk5lTR*CHbk26T8#BT~djXNk6v|9312oa@DkQRV+ESm~_-?5Apm76`xkNy$Ft%wH1%x}AMOz$)P0>3cAEb)^R9v6Mv(BiOvY?&DZqS4Zyj&-Oy?Z8PeYBC?_r9dgeUh{1v0o#<UK#qtvjz|pi7cC(S4K%Wvx?x-;v)0Uxr0fbJM>Z9N$RUEJvr=@yRivNB;up%7b7~vi8Ej<0fEztgSRW>Wn(IRDBfq*QM6GuVDty`>({+0RSh3;{@oYUasHEY+Uh2@<FCzV+iFdjnf{d|}*{<P|U;%|<uMI)<Sbx(;%$)CBt*M;~<l9yHrtIthBU0pm*YXck${F(?3XeTAvm$TtzANm(ibD;j2nK#c&V!IpNwWDk6!9k|`9;srF8DHT{f7H$>=$ZWqP3dpm>w1}=?cT7#^<6oR=DAy5<#dh#O0DBY^`ykuLTc4mNB@(0D+Xua$mY&0clv)76cgL1zVQ%+U5ID-IfNS14BhioOJ)SfZ(5^%82=X6|DCZ`PEqjU?9OshY45K^WqGvS5^%?+aiuuemlRMRJUfY4&;cH{oxsK|2<gaRoTEPQRx3x;K$+#7O(vi+hpO^;GNe4+9^5p*T6s9Px}xn4Q-9;=Fp1bM4f_0{26=CH$^q1%mTWxU4VYsc2pd1JcS)3;8P02cRGd1DnZ4{L3Il1OQB&O+QCvGPbynu7_?Xti_)9ow7!!V)uYv7Z~D_fm_=9BSaqNW(p;`j!3l{`DTVtsh2`O}_7Tx)mKvxc>(|<g*SwL*U(j=~viXDj<XHX%<`bJh=LtSH?Kq2AK@Tly!e7_kF_TCg0t^Pz%0yvAHCreC5epv$d`2y;!f;doPSN9MAav8yi;T><XA5@(G9_jG!k}rBtPie|b{C49^~d)H*A($GS1;7?8A*7kN6e!|xPYGo23R>0QgcRdu-{gMb5{q9!Q6|!a5*8*ky}I}E=sOM4M=Oxc=x#CeeA_7m)(z@o+_!pXaGi<B8MiYc44aAvDkQ^G2lumh(CRm7N6thU<;kJXOyu4;tX$_y-O`A0AYlh^zj(w9biasQopOvDaeS&u9%IiXJSN*WA%B;1)Kq6zzC?|Aqu8$lQ%3bT{;i;VlpKHzIAcpESW|$LXTL&v38Ipo77pHoK$%-I4<L+y65Q?K1^8903uGVe*(>|VI)N~NkNdp_Hu@$X8u>fWk~wz`I7=15Xdh<KwT_NaW>4#QWIaNFhQ`bxlfpmfxA-&FelW!;Cx<B4n4Fbs*g=0;-E=N?$b5XD%3Ddo2U~74$fY}<jr0(MZC$;&2w%8SOh@R2?C>Ag|~l6ii!YX&-n@vuouypj`%uR;(3bIVW2}g5reh$`4#~d27GM9vXd9sZijC-Lsm8e(bof4LW6YE>Eat1)ZR|sog>d{re9s|YO#QvVlLOHUbEU^2Be8a^U9Q9s7C44-B*L9zl%Wx!b3?WT_0I9bPgYqZ0y)`(X_PO4qV^#fj|&oQ}bjf#~|SprcS$02$!=6bY^r0duo#=aJ)4ASKw#IBHxqN7f+7)1MCT`1er*O-MUb&uX{iq*a2|apcfwQVZ~w{knRi{h`kC*mFvpbK8`Ds<ScWVbQ7E_XC)4WwNOwp_>`otbdClT`1)J|h1uLGP~a~jMYjffY%AKjKL_}q<$~vof54)$vkq82OC(|XLZ*9#nCQ7J-GI>BDMU_i!UG)J;1g2xh0S?(0E{lQa`^G7TYQRk50H61uzz-dMtt+VRT3L&;SNx$DVpzyAEPL#T{g!T{EYYK7Zy;dmpREbUv;FcoI)e7YuqKGF~nFy8r(0{8b&vbe;-S(q76=JmsENN$NA_2(4?eH`#fo_e>s`V@Z{bwuSNI%7hDBsTBehl-}Ob8DQIvkiU}jQ%3yk2G^~0MZ*wF%g*Q?(_l_>lRD_hoj|l<3_#Lln_XJHeV|MS?E575)r4APB-c!+FU_1)$+ckd3W-eD63X^dSsTm9KLZ!8HDb_55t;Ah*$CrWpw-HPlyi<Y<y@qxDM(NGZdd}P-B1x(ra*-cUrU=ymypR}gZmL3I+j$ceFP<m@FYsqE9ehEtiF21$&k$?84W4v)upWc^Qm_f;dIYQ~#gpN9hMN)i5B5TnT8yE#spB;TI96DjuXC=WM%sZJ{23MXO<^d3$g(FAM_^`d1gRap7TtAQN1|&*(g0o0^{qgRM|GB+0#1^Tblefsi2f~3+qnZ$pk5ovb~M}TH%ef2A`~GXqT~|16}e>vSW7|VY5jSojn36z<Eq-~j_x=ZHk1#<deRg^Tsir%Oube}!muxjR8C5-)1P^;V3?3av_w+HF&UJ8Qtm)>zG}leT7*s4VrkJ@x^0L63aDuS&CI<B5?uzi_mpSN{z8-qkX3bcC`2$pR)!89V&%ku%$(K%Rb+Qm{eq-z;vF{LVFWmzdse?0UU{j9PYwW_)?<RLdRPCxMGqKRe!MUMI|d^2*&$%CwJRwE_t`xB&KlrHcGBiaevrDZfu$H@6){AQsnqNS1}enP0M6|NHsjTfX+rprq!;)C$u%*tuuYwYwWKsXfgW+C4v}S(%pn-n=myMe8>%<9zi;Go>y{sHXb#+CSiuEvH9KNb&PSq<WvBySl^7;@98LAWIi&njmNMGq<dxv;k@@Ju$yW*hwUcA3ezilRoE6?!0rR-5J2B64;QI-|TML+%ftz%4Evb;Pm2p;|4F_TUMem-A_-*|g#1M(6C?9#9cuqM3e(3u*eGJ}4+&Olmn&xDnPb$g~WYfdqhr%YNp@E5?AXp)SWw6wH8Y+uK8#o*s>D188v-?MiX1sU0UG~A?QA{+&ILEdC@U1OoND&@RgbMovV}L0`JSNw3N*m^s)vzWL0K*DCRRSlk+Wmwt#T%V0@@0r#R+BZf8|plLdogb_*gN++Vqq>{bap1mjDNcZtaZZJ7}gMIcX?mZkk<Di$Cnu$(9H-l=TcUjuZMRUf`?}XSO0)g7aj4CcWPyYOB@^z%o@f6<`3JMxJL=5sF4iw*WzmK^RcHPcoie|7uvBz!6D%C9{*-s(qf};qRZ0!mEGDG%&Qh|m+o_eM~gkC&L|u3do>yWQ%H-kGdOMY82(#_cInH_)j%I23{c<DMYqW7w^T?#k^~NDpHhKuL`H)sN|Ymy84Zfv)k;QPeXPY`UNuPuOi@<fawTeK4Z4jOX^jcXLHEjrZSK>UiRv+n#!WTRCYmgx+aH3vcaL}y0~i`<dt<e3)r;pP_%`;G(@YS=$^}6E!+}W)4krx4RY{6`#8P*LTDe=m%4U<1NUvbbacr0LN^PP)(HOE6QU~h(`r22U7o6<7m6&1~03;4WugvK6f#M3MZsVg4Wrj;|>&>=?oh-kU4S!=tW-F!JGcu6hbJM9l$A-^39MzakIR)!Uuv?a<DI)IG@6M<sR#S#*R91nEJb?`C0wl8;DQ5{3go2&^5D^Jxp-qrPOLts2>;*}`)=ipPGtm;-?<L8(z1*%kLs!j1!!*Q*o&_Ix_m>^GE9Za@{@&-)h1ODf4NF8268GSYKSg6MQl5&TRe%Dg-|c(HVKsABV$CY#mAyUCElHt?-dTRnQ5&|Mujn#TBq5z*kfJ8NNB@?MIVl}=<h+gQ9Bsd;xz$kyF1|`iEe^#*QCbK=;*QSDWmkePfddFxv;8vY&e7`(`l~94{qaj;ND?=~Xu+wZ1PEM#`W;7r_(I+UBzSrMKv>^n-W+`<(lZwQGln4h?!IHXQCs0`DLVd(9BYF!&M`pI@Nb5@Xu8B$<+vPdht|VZbOIM8=Mpo{?I}fa=*<U&nX&BK2h2!-RU96^F~|=<<2I{!l6{E0_-SULaD~V$u9_zJ{m+pc2m~#%S|%_l;A0ntOO%aqt-xCslD&3POS~5{p>kF+^%tqncx~8UhA8c~$b}Lt0O0`u<Hw8~WH6sG4_a4ly5@fd5i1TJ-0{iYax(jl<dl`RcZQvlhi$;%m59^4Y5$wkKzWchTYIu_GnPey!+2GcR{ncC$^)x6RWu{#JTK+Eur@;e@+sD)y!$V4Lt7B&22X8&0d6#oskIo8drbj}QujE&tDHNZWc_Vu7ZXpM=(zvm|If$>QQLrq!eSgtsr4k}jl=6!O-HDA8R&v4gZ|+hbxV*(De((5O1}Ql7<C~|P95a@()~3{hJe@@S66dPt3rL?lcY6>DAD|L=nGhsJLABigbosz!$g?P&%*OUQMO>oqOemqfszdVlf%}%U^A`G_gbiee|@t8S43uF;zW{^Nr*Iy$6ZbQZiz6$lx$JcJwN)v<U^KbmZXmd{&W%hbW8A(?mRi*&|am1ds<L#mOy1o&sN{W#em6Yo^&fF-k%;@y8wvmfjeSOA8OSr#19l{KvV;wgEJtycBd|X_&vz!eK@E1AchjzxOl^4j=27^BP0Xr%R|f9vT95n&T}2I)DdYE>^fO|!m{+pNYXZ;-?Xdu0_=UVfx`kPFrolWv^CNu3H1V+IOey3lJg1A+OmH;U=zAOCT88|M1tT3^Za!o^U7_VM)cZqd0sLBB8}?mMq~=Bwc*u1I<^=8&tb4|5DKR3P3)T6Y7hK4Yu~v2-)5#FJ_jN3Ac?;07?{o6l7J-a?MGICc^zhob5+gL!O4Ni-ibr$0$}2kZzykLuqwT&mKE(#v>aEZ;lM$=Ckb_Wqku8IzCas0P{`ZtQk-~GvoIk5*W|gd_69PuT%+0>6`)=ge=qq*B?NM;DZ<MlPXn}2A(^va%j5_HZuT525`L9M+^=PB{dr0TDDxt>P27KHLw9y<UXq>xtS;vxRP+d)#({K4v4ampxU25h^^DoP&{^&vR<eQ}<PpVm)O%G}X(qBiwhzQe0Gf{QRNMXxc4>NJbz#*wTr_?2OpjQRa1~EIuT4)d*6Jt@Oab(@-6kf-9y~Tgrkbgy!*p@|>8QEg%MlC@d@MlZ5e=)mfJP|0czCk_3*_}~V}M+Uyu|dh*VuEp3p70ATSk^#X85aX{tQ<Ltc|Y+`U>V*R=U-Bkwg0MQGkzOQn_&ZfR5H!7H4=?d^_%xi(^Yny6{{D8S*$3O~01dL=%Q$QDx)I*G-nrEdTW60azMZHUVh;adbKbX{8`@8~(_nJ=h~&FAIHUYQPDjToibW4H)`P7lC3id&t{CdW=`IV_nT(<ujD_IlXzTWF!DxP*35R<^idR4Xcl&n~oenz^6?BDS{l!%ncC>eRLnHuB|e}WY|<H^Wx0Ef2JNVt+T}QVRZ?sQqW=Y^6;$aP>Ov3_kNcd<;E)H{?Rs>Bp`1aW~&NOv6yhPYN?roA+`u0obf2caw|jrg3|QZX(kTPdIC{xl_7$aC#$`xUzlH^;?!htuOf*9V(J433c@_@E6)Y&*Qz<@sNPO6iEdcQwhj^)vigXY{#G~BwVto!v`e(8`h?f>3_jPg-}RSkvw^F0DBgF8?)f9>-l=ucTkFJ@gx>1Goo6hgJu3t_Am80%9mOCR(UB=f?x~qaQQlK5d$n;nHFGYp)!GlDTg(`WzgXAEnDAm^o^8keRCCS{v|_Ow>ig?H<WBdI6}?XQkNa*}KaLjppT*9Cw5)>SjtfwDF=!^JCL}o+yzX8iwoLFhnF#`VfIFnV*?uR(Y_|QLfxSUkXOP4{<gnb=;=Jmjs4rNH5z$!JH$)tEMPLp<mom!#^}+{f6A%cD<RHQ@Uv*>{(5*Psu#=zA@uUtHJf)<OoSl9Qa;E(JPrd_X%8>Jie)tU|XB7s9!tKgy>g6;oO}jPp-;dz>b_RO?5>w43VBntBvIbEj=!L~E)u*g5NEGICOr?Z<E~T9Q3P`TbR2M<9DE8%`OpH3Kur)ZVNfH6pt<@WkF_H#cYw?Hg1f;R>uGWDyE^3EKTLFcd;Gd^Gx$T(d`<b{eebCvWjf7fupKO18bx903>CL?0@c*Q)OW0sp6==|o!7j4DaWP5cS;r0qGm{YRC0Okz9Nu->lwaE(jafu+pdeSFB(j~-?||Tc5>mKA5EK+bMpFwvz!U*OKvtskKsaU>6bub$zSe%nbOW4FYk}c;ae*y?yN?ZNUQ@AL3s*#?JC;mbD4eQtO&>mq4)`{xB(xb*RCcA`k0>uHikn%Xgi)wlw3w-U30MZrqUv5!8a)jXn=(5(+ILuy9myY0zE?Pr?P~3@XPJd4OD=|=8)EfC&_UF;zKTCH)a;+V2tq(}CxSmvG%&;r5+(F(1;B@giXLQ<>K63mjxDkHsvM0;88fP<X#$|)bTMO)b(0pB+?IxG<^RurAls^87Ai-iH1G|=0T>x04^*;I2}8c7!S0&l-%7OZzK{xtxn`(ue8l&xYaGTDN?;HS2Ki3vI>$h0<}A!TAaeC*&7Rm!P+u6$Nj&4406u=#H^50AU{*MiW(ELJ?mpQ>qcAbGf#?-)zs8KAIJoE0skXB<$NtWCuKO;@RW}gqzMFo}9_~O4c~9xX9SRd^d{Jd;PJtJ{vO5!X)cSo{Nh~dE6rbqH39o#arB;JI(}8v(gB>(kztv8#*8!ansh$w}ZoXPl-$E|7ld()xsjjDG5pkQwB<^jsdd1h7*qthH@{ZdeZfL5AoNE%xEXJcXLjrRvs8H_E3tvH&?IAu^3{SQgFDXXf@CzjTXE^omkOqGpj#PY;03cAgPX=*#@PPLj!;0EIFqH8|it%r8b6IihBdTPI9|A#6AbNxkkQs^|?4$ZMU`X1abK*G@z%xjRLLo3-kqH|UDQIlxd&M7|H@{1BnD@E3cFO<YVcw%QvFnn;V2qa(8C-UjQ~6FJosFQ52?-U$1qS)Z%=U#<S9M6IcrdVaK~}*14M^m&KrYbP1VDu_de5H?<MJl)5z>`uWS3-|c-<W@+Tr#87KQAP@1%#UF~9u;D0$0fC4&Nh^n(7>az^dJGI68P5k*#5h!xogU4(p_gJyw}R&kVrNie{1s!-B!43vVaZD@!b>n#rp7y11WFKR5;(E`2`es2<CQT@6|-v=Wh!2bW7j+AB-E~m3ZAyC|Q2@YVKy4jeY2*V_QUesS0mcs`3a-uK*)z9j5Cu4bfO;xGFTu1i@NIqZ<0Od<V2__1vrJ-J-Q~(t#UGgNritE}{zVb9_PI}nOn&{Vk^*d7MCg~#$ll3yL5pLohu$CPucvR~S77k92oVK2fQ!*^G7bOqO)!~BW8vefCU2XsfYZgurD!{eG?Jkr_G$&LR9E4%jTEHmAH^+La_ebWFi1_XV@=HI*s#3)eTujY`F>-?)+AT%s?!8ajE^Hse0hwY-MUxNhvj~LC5^y&p%vsPHVAd{U6NtO>DMJuO0InOFF0Obb)QB+bn}nP9EBYS2Bg&^+YFEh7h)qJoqH|Wg8S^=Ir|1Nwuh4IC8_0R<0jhUX34#|~2hBE(#TeKQhgwRql$_#%k8i<vWxt9PRhs9CcN}OQVJhQV1iaV75XqP%>Df9CmNG7ppiSvYXy{j;b|Cnx(dzH#@^}+=9@ck)1^X1L{Aw1dbs8kiH#OJJ?nT2tM_o)XL#qQZH<$mSH7L@57J0)peH%@Wcwxr+(4>nTEeq3qZT16j0@Mry3i6OEJpgN{+MKH@vb(Uqy#>Isc8uybV5@#de9YnUfKo69NzV+-q`<4SZNZvQ?(Xj1DcK}Rgrq15{QqD24<*C`oC2%@^#4r>X~*|HseF>kcQ3xC{$iB=&Y_(2Ign+ta8^6ELWZYS`LD7%fk2&Y8K+)UkZ7H1(K=1)YJtHL2M-v6GI@|BDP=ZOQA(SHQ0=G?5XxFq!T30FlLw#VS+h>YH!>HXO!8?I7RGGAXa-rKP<1tT<qW_u(A~$l)n}Z<XEHpJ&R;g1kn+3ePoJCZ9ZQd{aZsuYR`Oa|Rc>K@R9mgOxwtU%j686VK}cW-1x#Q99<l>s<yaZ=s~diX?%#m~jtLDQModu@#S}+v(nr_;c92cgVXj+4OTp==?wXEiI~P=tpmtEwh;o%`t;`nIIeu$ffwE<)vhc5pkvO#bB{MR(+y5a=*!MgicD{#L1kQh<`fjU;qzOIV#~VYpGeWxWo_m0?)pH0a>OIAHuU1VK4yXUF)zi?z;9lpc?m0iUiWvOYH*ja?eWAMOGU2;KQ|J<T)rdr*<qGphV*er3+kFE(sg2KHC!j+__aG{W1{6zEJV4{ZJ_z=uE*p!2f<n@0M9jxF&$*uM<b%5#T8()r%7O(dkPHG!D0L7>kw6-q%qWnEq$d*kl6UU;zb7Fvll>qsdw0~oD^rC#jfD&j5+g2?&<s)>WEYA4TXDw%L9Hc<;0@4&C9JbmghRV^tyKomMuw`Y%TYP%g9s21qY4rnb;K1Flf+j1hgX_v9d&S2NGyc}g+-;JqGC`dv<`^_^VteW9Y7pZ92n3byDL=|Jdz-7s6ZXLBSrA2h?GbjUaB=_4YR}}P=|v?wNMjVr;gh3PO46Vnrd_h3m$P)?wFWU!SJDQhda9g;?GJPg{}^vPzRKJz(fIotsUOsscHoY$ud~1s#C44PP^MCj#^a@A4>xY2@1~Wkf^m|sVo+YrB=<RBC((`Kt%=QBf(&)iTUw55&Jy@><P?1+zcC!)xxV{IKtV}X=ACwxx&G?vQKT5ZxnMzjZSJ=#>C`d@}RP3;)pOR#uCY{#X!~JVO}N@Mbw4{8g-1=!qN`T>0bW0FE94T&|@rYls7)P`^gy!PR;$8tw+T`Ua#4#=nW3m!^bW^uLf+XwogS0O?@@RV%4>9KImKR5fM#sNfaWOLWT%Ygr-+M3<gDcCJ%_0odpMl9IM<6ZAb!CiLifQ8!Z7WleyG-!N6&rXk(jwF8W{^OoOS*51Za4NgLnQ(M^r?VAYTh>56#YG3r=+_w#zE-qCCQP<%!Y(|$qco@~jeV->x(@%-abZ*h;{&t|g`yxDYoYR#~z8H;J16<r^z!ZiG`Fb$06^U}>29W=ZfR5oRm%DkdhEYCu&sE~4Auy_y=0UH7m#KgBFe0)%{5zg=4$2PiaR`0QvRc4NsNi8APISS)vSSZk=f7Z{bpm=ObXY!w0vV05Ql;Cp@9cFp>(jGthIGoD`w!cfCFjfy=GA{4&_JqiObTIM_XRVjVU|zoI4$^l#;X38{6Fw@P`&DPh_+hdB+e_J(W}w4vlH^Q=dgeWr&l6Z^`cJ+g>C^q$a5!%*gcf%#bamo*pHhp<K7U1p=X~Nb((<Eh{@OytYBU<nlvU0@lb@rX&!^kEs)IWRVk5KsSy(fcYAdd+wo-HDRL&Hip==eTYA1~*Vw_{aK+N<O%k1oYHN=tE?-xehfs;6aY&IKO7||$!m3v=15@mz(zO_FFNQ7PhbrcG5=xfNqFw#mEVTgwa5Qg9YqJRhtvInE+TK4F<md`bO?`NdaX+|<qhc3qXq@xo`=uW5n`2HXQg!8G4Q?}2i4&#hZXa95#LKi>6eix^M)V=Hn{lT9BOnJ&VDMJ?_YHia>xL~GULv=7vOu_lFy@UcRt4dP>Qv%IG#j1sC0v--d9q~n#!02al21{pyRNBXs3z0S{Vp+VqsjP<7Jt<X<P1U~}&tP?93+}tacFu||S%fQiUuszF@m#8=%DfdQ1}#aL)JUT?7SUO_Fu|>Xx^66DXI;H4*pyLq<x)K=%q@|HHt)#R(Ws-Uu^vobWObrbz@~ZiX+tg<fPkAI5$wSs69N++z5ooQ5wO*dVg-gQUgc2SYd{bnaqT3D?%yH4XCqcVtoa(QZ5|G%Y8=mGbu1X8ttM)fs?CPd)CN&R#wH@7ay}C9@w|aq-iB*aF^ol1-4?+JEU0A=Eo;rf!Kf7jf^=J5gu2~mzc2jirQ=~js+C2VKv5D0EKOivxl~KBhN>bt^mYH>o6tm;(f-A$z$)htqI~$k`o;Jf*2=e!(X}4Sv4;lI#)YrqhSFl6CcK_PPv!AI3ZZYi8C!1jis-_!p*=zvyh#tg{^{6T5Kh;-7OC5c5>^>w*D{CNo5KiQbLtE&){9tVfv&1<@I^;xK7YJbndll~|4VhbxLnlGg%@K=Bm}p?WTqabKkU7xZxc@G8*P?G%ptB56c24i7QtOm+wr%8+X~MeI9jr6(C#MvvrqYMLMVHunz0l9ASpHb#ewuMuVKu)?`0PEafS>4NMsmsaEO~eAnZslhP7JkzbPZDSvy?J>+Qy`s=vC{iRYX=g6|hY_Zq%myC#H<<FOFK%+Dn4d$=Y4WBPgcu~qeK^K=%5AyklNB*K7yIbXKg&W0y8n_v!Opo8>PP*p$criJff*{(~}!Emv2-s#=J@cX#Jeznc?xx;Q?Zzu^%buh5Rd$Eo&J5(lC!^`{+whFWqXj%t~Xctcx7Z@=1+P5GNT{eqB+i-@hOh#&#Wxq5Inuq#Ofh>|Y=nk67!q?^EScS7)j$Z!Uzof6aW@Bya21Si13yP{EM<49iAKS_2+?*W@{Oy`j7hQzV-6`*5|D?=z2>ro`o37u4eB>LA&_{bR-+RO9o_?gj8F`eZ@#A~&wMpaqIs0jxu(Qa_-sHjNWRsAH`=;`}Y|eg^;x6$iJ2IPQ@<|w9{%o-)4!(nsj8d{ll=7d>*dDt<NQpcbA)OzceteS|+Z_e+XeObtW6SsW;C%PK{UM)CI*DYGpS-4I4c}Aw^C<;N;Dow1ql@nCy1PAuZDx^}%}7%qjT88?rF(QDr_A6(2t9s_lWb;F(%-G$w{$ed2!uo^&D>?f*N|*ZW<Py0ixd8vxNiO&obR>AqpXJJbJy-`##y@-fnZ?Z2y_|js^QpFvMhr6R!|w>(NwA3ryBF=1K@?sEUkph)DzdKV<&7m_3l;`qwaIFrJmdrtFFalRYh-WtLEt8k)_iuVqP))m(5|X$%-q=57ENcRIZsyhr;xtiwBL^MRT~Q62{_hSYV@oVez1fHkEFz>g8C4RSRq_9qTnrWlcCym^f1JRXs2dRTH7wAUKeg`(<QU*S^;(s_a|t@Xp(Bq5`|TI#IFls!0Ff*L8DoVb%@o=@eDrOvQYG_d@1EQCm^X0f$`-ikaJeCn}by@Rc0KA%{>yD8#$m+?l{&fUwhPzR$wA`mq>>gT=enAX@-+B}{da)-eSfUY(Xg<#;Qqx4wnl^5Qfx1hKhk>{mV2!_>r9fCnacw98*8aL+h!eU5o94tXz3QJ318fIAp2dx2Wkku5;@U^uXyv$8n0mMs=6B=zJ1t@fz&czUS;00aO8qd)){92-dl;$Sowi_<icn-BEi2U1B61quU}fJ6w%Ae_M%3NXWfGEgugAPoWlUHFm=v`et)n&m~oE`kQAunty(hL*`uYj<rl4igFZQy$(pMr8i~V3pA+6okm@><5zkKbTlA(4@Sixigtsa2hidDQ>6zAkN2f4&!;r_J!;+Zq%dUfkVg>7$>@c_eR`y#*}DVNt1sS96-a6q|`M`h@0ir@pHG_RrfT&o&+kfo3B<-IIt=egeYqW85K$(WeaYdAtQ`_XtD%9R>c0#lsS|Y60}(G+0Du{Z+Ze@umDwzxCiCE!(<!`f*NAKnI*m*|6W}=n$rrnl2$rh)Yb_Nomg8Kx$dzZLE;YN9K2NawQg-1F-Glr@605|QHtNE$D(V0kuESECPD)uLx~=APlA;xSCuWj-Nj5oJ~1Ao$^A9?P(G+Z(Zx&68q|xY=K82f*2eg9audlM5RSbND9+b>cKJAY{ASg`Jw-?2$?AJvJ6_~B4|P&HysqDWeR`)Zh3lFr8NMeHw+$vZ$s|b38yf5kplZH77&J&*+E(f)-fLGAq|fun8<bl`%bfY}C-+!qL2c9>TgR+beo22_wRXhUqOoSmpo~PGVJl;+V~RRu0PRF75{t-UG>?)ci@Kab#}7jzN4Z7T8e)Nm+yK5u0Z&x;**6cg*<3?-c9X*cs5KYt(_9<2D(!z?lAAN-I|wnsSi!VK`@66V9GU;s<qh|FuP~;0psF7Dt0hHyNGvxDj+(F%E+8uqY?d(iV_wS*1Pk$AfY}*uOp1RmJrk}-a^zt+Kn&Pj+37>UmD8g3fk0S!N1c#-=x^P5^9OOH;GJ*+xGL+GQTCj`<_(Pz={z<$iU5A6=4#lfib3PqGh%BR@&Iu~qt${rKDz5gj>;JvDdPaF<PqCz7of$V8yEQ^{n=rPn)p11fK%@wIHc(x&#-=O`6c*0*c&y!2isB)tBrbZ^b@}CGI7W%sjSW5!Pu$L+5>B8<LX|#yqMEI4ZC(T+v#?ASgOdk{Wkd1!Ve;Bo9RV3Bx2xH#s>p5Img(K)7dZjngFJWz&u4h8OPcf)u^1PK2=7DO)Cxn`}>!{D1YloWSNiJcjd>=6~+V%6Ji`Iy6C0vP}M&LyON?uPpt9(U_e`v7c(<HwiT3FFYVlE3fz*u7vhIB=Hl~?uit>v%04fQl%Yurv%r`TzvN>{W0(^@1egG588Zq9qVM3_gKvmPO7XrIApIv}_ly<lydco5+7Lp5hV_>%MTRgqXkbEehWcOmA9A=1Flg)Hlhfg^@8!*I*_eNnpCsn@(TsdXHouSE6Voy2C*-AhD>X`lN*8FJr`uR*+2|0T<~vaDBU_%xBg2?n$w;eccEK{;Tc`IhT4?6J(Nd`3%&Q3wf{#+pCdtCXcs4?(qFrg_stxxPY4)E+L2tlhiL~!A%nECq7Nkoc0#)E*Zm8wM55i-6EK5?C!dwc}E>jLb2Kka}Q52OG1&|<RPa^nBcePga9%EPI8TO;7xs_^VB8n@+9X_9`+i=LwQ!T9XZ<B1<5acplM?F<>s>X1L6>G$=w1(PDAu}vvkS9bZ(8CTq@0)m%FI^NsE(5ye2|USj5ngwBbjV7Hb(b>j54c6is{-aw;AaIXwbubrQy>o#f0u4pnh`9}CmNO~@zN74Q=0>s9#sG?+cO$G`7})dL`Ox2JvezuM|j#(m14jCMJ2XDsgTGCt_X~i*`S4Zlx2R%UaLyIE7o}L`r@Gjj#0q~U5_q<)&2p)Rj$nTq4M}h(N)#?on|>1agRo4yR`M1T$jj7<=Ce%p6Z}zE)o!tc`y6<uD;<Q`f0wBHd+`Fp-keIIi2pT|7?-qC!2)ye?AxjMAEHsXwvn<Vi#dAiiwCH<)k&ZYpRq6AApJXEb3dl@M6x0U?Fjc<wc9A{qH~Hxdd*^*yf`Oj7{Q3@+r^TtrR#8UOi9*1c8s>rM?0PrnvxT^Gw5#{#u9{JY{yXhZb0}<<_>6NAzH&+z%x9AJYG4RFmbu@pDjX2AC=xbAh_XuXThYS)XwT1TA~Wr|?k}=p-p?qmh!$I}T}ZVqp-96)OwOO~QcQx!U3NWZApRAI;E`Inct;y7MvWD5FT6Mn+N2xb|RW!VW09qxP5>bwdU|m>zrbDj{Tlh7Q>`p|ZgF6(3HV!FhKWM*1q-zyZP$P@~S4>wW?wZZbuJLBNuIMO=3<w~9uoUd?$m9$L65%l`Vetvr(S>9E4ITptm|tu<{I^u74~X8A|wx_*k<xP#)q1ieUmR&*aHQN;AiS^|G*z?t$7Z~4L;IobE@;5bOe-fmK+O9wmhYh?1tjgF8U4ft3GMJoq~l^!7peokTQD}+=Y)2X6y<<n=!CD6oXa^?eqjdO$^3D$Th>QWxmmZMy{y8lXuYPIYj!W#+;=kb6^g<fTb!rBbbVGX%B<h-X-VHd;!lXTeCfhiL+^i1uwB3!n(_{K4%qEHX8`pN(`<i<V^1nNXEv1C1iALWECY3Lda2obYz@atHLNCJXlS^*^)_>)IDYe^UI(I<$9Tl877!5^RNG86J!9AVMSSSracl?@qej)|qYs~sQZN#H16Sh^J;L7x~^r6n;<#zcx?8v!Q^S#eXNgVi13d=`hyY^VM-gU43LCF-<7V7N(j^k03~rc;ML>@4@jBNc2kaSCI0fa6ppnyL58+te4xC>#v%#$DLfK)<J(!u0+G&LmYuu8gr6lK;N=&TBcbG}*UoUvf=B6!WP$bfsmKqt98D54@1>5U3U;DIt%!W(Q|Ys^+uMY`R@$lZP@8BTw^}v-#A(lb6!@fxDreV~SuriXAcf$FC}ap&*cG!&3jz{)g9gP9ofb<3MQJLb>k<P(PtsvqIq0N*@T!bj<F%EN4q{T=kqY{AW*dV~UWAU5X7XIlUiSqM>MUjenHh3QEhC<+@n~Nu3^|crGO+4AygbHw{%i_fK_@DST)fkm8a+8?Xg(wwTw-2`vl^7^6W!=4tTU_loSN5^s+4mCzq+@Sgn}m6{}_R{r`gKv8Wd$~=0>mxKE<xffSLa?Az+liOLN=|kJ}LwC<Et9^_!Q2?J+ks|dATzcKk_^LJ1d|7jl=%|`Ujm~Sg<g*MHe;Y4t<dx%{0E)#28_IZ#V5+oy(@hBF*%WFf#s%RJK1xUq){^EihlTiF?o-KA>}@{vDP7u8R3Amz#*-!dAlhE;vRDvZ6HJ(;StmwBxX3Pn4h<?zI9EeQSt-Vjt?S1zcDtn=K|}zmWsZI~|C;0QlBbUE=_sDavBEW)4JP#DEDK%s02Zg2k$UlN=E%K+Op)!Yc(G*3CfY6y(34jMFQG(NrWDs{?}%dJwLYq}Gl41>_JMtGJfNiWStc|L%EV`peQrKQPA|_N#`~u<dgb^W6gU7?12OiR+=Ja1YOw(A@76XYsec*0Qtr<!0I~liw%xVaD6Yc>j^U!YLM#&5Nd(6%;@m6euQQ~4t>S9jRof%Vf*;YL55`T&&;-ZGOM0HwAOi{}VfPX!w#_pD=mCM4H{J~GKH)POu<PM$H({Wdvo9u>iL*caRMvy294I`Wi?p5eEqy8MGZ4;=ExmTpLEFbn^MG5em0<+}5u3#q?*b@&!q9&D9UY=XvBd)0=u%No!@$K%er?BT7MUNJuD3xSsS4w-NAK<$1@`lJ_USB-K43@=OW6@^#K5)Tp4vS0R)=l746~vwK?3(!rkxF|2HvlJMjB@P;6g)+c*^Nws?C;0l5V583>XF_X-DhonhNAO^PYxn>FDBiI}zW_d8Z!mhLvBEJ(_&|Hw@#bw`x_<l_gIe;q?$=e%rK=<(2!@8`h@nv1pxsxPbXg#s`U0x9bjK=(;b$Yrsj&sH)Mab+zM?<#~0a&8FDY3RRApxS3)roJ9yA1n+3tXh2wDuWWxFI9kQZ`eswpUe(==jj}R<qhBg<^y+Hpx6zz0w9PN>{PX@07=_5j=K|H^aOEw}u24rHib>!#>L`mEI{Xnt0a)DW(#kmIGo)yedPEb%P}A0m-VDQqU#WQXY{PQ|B27lL$03tV+f+M8$8PGOVPJZ&#213_QbEu37fO>Dl0*?%xpZ^vdDE0xbc-{EX#W#_ij^g|X{v=z4bGixeyYLls=R}(j6IF{9Y@6XDKL*wPnU`!L)G`N5Ns@`g0WdQuGiTWq+q^4pKx?_5=4y-GdksDWQXEhGN-K&dg6!M-WSncICATH)?W~gScvG9CzkJxH+fHf*c6XMqX4XQLc=_i==p$@|J6JCuhJmHes`j=oF-L?bl+1<ofsgPudN8<@-F<Zr5Z#ZlUYR+z0ndJL}H|W6($drVz1qWH3K>!VuXjd#2KwMMa^coj_^9dEAV;}su~KDa7V)B43V7J<~oUOcSWJ=bQ470y-ZtzRC<=nj$pX1SliVcoXHsaS@YKV^=xAV&d(^XZUcI9>%8!!(y2uQ7U5)vKUlLQKJLgO%Eo_E&U}wU7GDC8eF^lrNo9EnZeLXx!&TL}FEvB^4~Vrp+Dk%j>@4}Wp!Ccm+}UrSz`%^NYq(U(3pF7akJ<=UGU&tD>bwS@4y30QSc+lA6LYil`<78bD|NYL90C_^#0Jmy&bw1=ZGUW5oJuG$t34X@1Z;ADIEP5rt|n{+UFB})H@DprJht8a0>}R&@LF`5aFD|Hcp=ji=HX1?0%_9gsqy1ayfLlWf%M$v=m8J9eDkd|s(Nm|jsUMgrTozUV$~Y1_trA{YY51+ubN0|h{TZ_lW}>jF8-!aC(oK!bZ}HAVd`L(|416~3pRiCyBS)T{oOqV!i($r6Y{uoCm2wBDxA05%L*12hvQx=mHS7QtZ+J8MZ)xJS@Rs-+D*U~F8p<cW-5u{RcT9*0V3(IXScMtS{b#qNHgO!$_dIr<Q&y;`OU->7ZCFkz<E7b)<tf^BX;#s{t=}|Kr1UI8(5;!PD?WvW^`-N7EjO96e|aCn^a4pGg+Gl!7!4ORXA6GkTvu^RZO;*bFJV>KRK}av3&r=QhPk27?5Z!-Xf0pOwW{rD>`Y{bb1*yf)bV(@t>+yRj^RKo1dp<`eu)<MC72zEqY&{aw^F})tP>3PrW`K5)L8FSDfsG8^~9Wu}&w!f9ck|Y;R0nT{^KQ)8w^(wyr(h^U2rbm(X?`<@*&nMPEU4Dl@3rXBCcehpU>_Fx1u<miL4Mw?;nCal#`@YV0h{i9?>oadPWn4YJ>>ggK*YDdu74NyEp+QlR$S%KbIuGdVKpxz6c?cQb*}HI`mUp-|m|p&kuf5&f6(hFTI5eAr>J6I@|T>-d!2jPb}TuFMJ%^YUxJ4Zs>$dkY}N^tAhmmsr8RR}`balVw<iFS!U<#O4TA=Wlos`Wk}K_KErdSP^COI92_She>n^@tRahY&c9PW)U8iX3gZ}`K@)5b&<Sa;R(W0oYE48Y6gQmvmI*{yCX=0Z7cP7l@5>qbt<Y}Ab49<4U;E^>^BeHXM*gtL(zc%mA2I>P>sfPzyVR8!1;)tQQbXWFRlDQ2A7cIJ@X#%>Eh&y5aLONzxrK4|1%;X5Tv{>jKqjQ$!x4$o`x(4xRv@mtgVamdI5!y2lv!`<9t-mZ*YAQ*;$64!Z;@C{@X1hb@Jo16k2wbgrJ!tUT8f2%Bzu07xA9MA8x&TIgcv-tBYYO?Ui71iN&xg1D~}AOy<p8j2dT`#T!38IzHG}TP_?>1ry@#)z9wA8OJ|AWKg5e_H5JH(E_y|Nor65%HdBz3LBUlwzEx+y6V+`t3$ewUUg|2LP>qJJOs7C$ZhW;FgUaaF~e^j6$Cs#h;-!Wh!{}8P``AKY_kXYAl%F3bk`syyn$#6kZcwZ^Z6IwB)R)Uq4zFv_J*=|v_lwRCE;=SD^nM1bh$`;j#Q|lYUJt_BZFv?pl&m;O@yo+B=dx6_eCM`;u&v6PNx&aj0RxKk+;%SAKlP_72(!t4wLaCusMdSHH}@U4q@g0a3An-V5Qp%6Wcyow}6LLpr8t-xKIjbUK@y$%Py^%dFucQrKYW7BL->4I0+xndm1LJ(=}hh_78b0L5zs$CZ9yjZAy)*MN~5sBO-!uwB}o)X*9bdfw!#GmMP+I$vb7I#o`S9{X3M_o*;+AEmqp0+id}Vuf@El*S2<oi1z?9_{f5H@>)CUm20lcH=12wu|vx$Yf<k!9+|`iP?_rpD{D(w{D+Sf2%5lt?<LcmpETj8_3^?xMTZlWQP{>_Cp>2k@5FnBo)2@D;%@;9DBvUQ9|o)W{HH;&lJh#J{_`S5SLo&}4c)-a8MfiE@&qw@Dtob#L`qny<y(9yN+*=29}n$fVxP^)3p=H+0HCR{aDFnngO%2a{33LfOTVwCk>501?J>GsDcPKWJT)F@DtLh5i#phEE|8CV5q~W$V7%&?baA#GJc5E>Y_Gdy)wkZw20GDi!DV~3TM_D-T&WgtKLdmzytSYt?ktiuXgNfljJi$G2wK421Or!1gd2k<{$#aPS~>7E@(>rRgjDM!8sOnw*>Mu}6QQsN&kTUwP}<_A{q)A7PFEj^6u}}Dj#(HVt12?k63Ojh9w%nyVTQ(kj}Y!))e*w45=k+5!JzdN10Kc%1kA%-=v0bIJkiXRS7CaMm%Eb-8K(4rr6LjNYogYjmp@#3XLYXZT8Qbq!;zQ?E56nQ+Xeh^_mGoWTV`J4!Lt-EpauXRx-)?9puN$yyT)2;ZS-AZ8On93k%!a?xR*^G;FsbDYZs(z9pl&2fSfA-(!RMv>J58sUYbIaJ*3!$cIAq8Md>kej@ip+@5G`N(nl*=VWaouwwy0IT#3gK(8Z>pxB|7KWAVLI1XC|nXR+^7!xGYx%kd{<Sl8v(i?sb8Aky3IrZQXLsSRU=iLU=q03eSQ4UyggyIhD`tW`h|aT|b$OU8n9ii0;@(#7ar0vAzp0+l1!s@69q@X}O{P`Wm=&a$v2oqbUx5S9B>12adc0Tu5mL{Hay<~&x{XorCoc18w!1{VS(;UA_*8B4{H>6V-RMliw@($RBGN44j;NP&<mu>N|cN>aCJ4L7gMA#O@LYYDFFGZG*H%hJ0G=fR?!0^$DYsDdHT(Vh-~)u>K|VC<c_kE2infhw%)kaL$q$8Pk%Oh+5LrT{5ri@Va=mY^1t*=qSxZgKrY)=SGQkzb&+1Oun_vH*>cMN3!&Bf$9e&BJdVs(BETmlq<lM=#t}GbH62uiy-nd``M4x&=F0z{;VQ1V%c^N8k#%r{*9`j|Bl5UWPU<uf%65djODZ?{i+{GIdmI>aBPDAZbxdt(AgsMBvjM-`v3q<UW9la2*|@aW2Goxk3fFJZ@Z$mzX4?I_WOsgsWNoL8t#+ExaOiHS`aj&2&dClUM7&a~1?XDV#pL49cqvZC6Qw1aA{;I%T|9L6rzq6tI{r%A%Z0UJqi7gJO+O6r(tPGklyc|3P^k2!)7dEO?${Y>>+%z{yW}ePZg+y17y+43k;p9d6E#-SsXWQofORZL=1&Z##_!M15SE>|<YZk<xLlJD<MnaHLrhI0A=-E~j0!<nmk;#4yMz8!sq)W4_XXSYhF7e>=ORGR$i(r+G&GhGLEM4{RIg=!Fe*LquHEcN@FpeL8m8D761uO0)xD#6QkZGcD`Bv7Q}INEwFySW)`xa07KU@QTtUvg;@vAq7nh%vHv|dphSuIgATub)R9h{4}7Gt3=E(_bQ1dh;Zliu`E?UoqDf<vzp%}mpYm-#AU8Hu4|)%@on(IKwdyK`V8~X3HA<PdgpBHD>i4UI_U0>MTDP6r-=DdWo2@4^01+7_+R+)c#TvxDwgwIBeh$B+b}U6)P=$cOR)b-DiRn5bZQhMwZ|c-mT>Bzv08)vG5`vyKk_or);)I+zKj`-9heCRCR8~xMHM+8ec}xGJ#zn^WIgtT>5pFT<ai)5Qnmjt(KX04DgUC92xCZ?n1>jXc32^Q{+wkJIy#iX&(B5YtWm}#v<c>!U+q&dXoD+kK}jkZ%0MQRBz(W9%k|Gc!%fMMs*3b~oy)q3hdVSBAC(MvHSH&z(#{u7+IhB%17Q$B%))53>Zh%xaYt4qfOU}eR<jn1)|Ko%1zOR!5jvGFF#7!*5&Snp<Xhw@P%yD@<-<!on5KmM5L8VHk`7q(gs)J{3=NKyE0Vy%R~&mb&Dk@{aJ2R0V}xWpZph-hqgaIF*o$E0A!FSHlpZDT?q}wWYyx;)rEZc!SCScLF1X5k6o))$%us0NqP!tu+r6>%(L};F{Oy^<E=NHrz~9<&JO>@0jO01wB*V0c<iCT@>);61RH?AeuG|V~fHp=Cj$$Z9>P4QSmS38<V4Y3E(R5Bnlr!T#@V#zIr#yXemtF}GMzt(OAMI68eokNq8D*35Z92lNl1<ovrbFldd4w|Hqb!Y3IHnp}kZG)qw${374OQ1s;T?%RA7-#K?7(N(#6C2RHXUD?>`VWc8MHeH?2X-K+fwEctRG-AeIuUf2-+w;J+8J$^PmCCGaWyPLT*YI$PmOcoy=izrq6WxU)7P87(8zN`n{`H7obs*nS=zLYu$z1DnMd<awMhrnw-HBp`TreNrP~lYqOH1$tdzm)_&xWu%eZ!9K0YVW!6Rin;Te_L;FQN$~76>9NFp#wEV>{B07O2DGhfZhfB+51x^l<FGQ@g6s<@`R(M<H2N!(x+qH}{zR)_@5eBos9cHP|Uop)yqcC#w>io#kns&z*wiPH%p`!335O?YwbiT-1=@XH7>e$&_da6Q8Bc4Q}cp~tuHrCkhqHJ{M5m)?sQKITHqGhE7^K3nn64aXuaZ0(s{V1T!=eIV$9h3$jh-V_5-{_7)6jn)0jL6`C*_w=F;r5=hCWGkL?a5HE$}hhF*Ldg6(m;LJ$wIp_##olG7cMXXJ(J8#RW<t&-`2Xp2MM4%<z#Fhx?!=3lO0!pASz^LW=jURoNgpr!B@y|z@N;q0+hXc#_%F3wVq}X8qf<VRfw2BQ>eb|&`@ZE<3b&JSaYP&!>zmF?)bRDgSC_o_DA^LW(V&WW$oq{F-L|~U|!r7wDveh9ctbp+MO8%=2+Q};D%mx8EoK%k^Pb_4|rTur(4jGeApV1PQoZ?UY*6Kd?rKddNKv4arH<^fH)pRRe}rlT6aVI@HzE@Mt3-O4e#5!);iyP?v{>`h^*z$w{5ZlT&wiVzA7~5Hoj-PP9={8rz9sUqY>w~{t43Tn^ev=9E@yI;DIbal;-kN8E(iPA2aK>kF2#EVV10N2-eB?bn{pl;qMEKyF$!uD0^%E-dtV%Yr|Qi6R;=0&pel-;i{*I3cA1^4)NkCDF@Kp?v%q9VYBYt)(VGIXpATC3eH<qb-9}3xA#%RW~?<e|6j|43vjTTmU($k5J#;Z9gGh$Qnb?d-}Xe2R;FP48LoCjpu)Iu`{;qLY>cfHyvgO217)V6h=;R{h|`l^zrfMxnPHlhzog4s!Gu#k0i!)W!*0C^Pe0mM11M$<uC7kC<-;!f(7B~_S>y_1dS4ybt1HBT1#W}ZN4N3@(gp{qwM!o#J4$0~lV}C<Zsa%*H*-HqrLOz4{1!VZP<oDPqp7rn=Cv|H2}?ev)3{&*!b&!J$%5=>ME{u123mI!lVDsQO=l^#eR$}S?p+gxA8`;sg6!9!1&;HY^dT*S3ow-Irh>~;TkR@s1H=dBAcEqPTa=W-Q-@FNLh#o8-3Wpuqe7IL0(NNBA&)%A`Vi)#B^iTu5+ZYT7+M=HqaSBTtOzYXJq`&PCfo8qgy6aj4lf8eScsHP_fc}TvSJ$eGwuqCqR{@o;{)TFv5ptbqT(F;(ag?V+JB`=Gs8(I`BmSfwSV%$k+w;rI+#W0e@nUXvj9quj9~-&jY0hPUjY3Xma2l0=pQ(p)wCCzU~xx26t`g>Kj33dUv53!J;zEVts#-8+($;*6~GKdXWut`tmC_$W#Jj>sGF!pmr-yzOBI=!2qt&RPHy>?5O@EN<DkVNmR0;WfLN(P)#oSN!iN^drS0cj4KZN)DR~_XT+QZiV6B3#O$<Gs-b1y7O2d%jnB@w|Y25d#Ov5dXIT~!C`6XI@h8c97zy-QS>o{lmJ|!ute)}A4DF9kWM+C8x0|fv#c>hB-w(m#IC0D*d(A(<jN#tT*w@S*>3PCA|J!W0^ue?k%8<-c|u$~RJFWjzq-cc^Rf)BV$Ih_ln7Q(sq#Sw!V7+A4qZz1D?d)HsFAW9Jc#vEsFMIbHa%DRP<#4V4xQU`<wpJln-Y$K=LAl#=I?xP8X>&3S&Iy!8%Vcp=SiI-eU^uVrPIt?JE=E<V_Bpr#X2sHsBrF`y)66v-0c+!km5Wqr-RQ9*D=hq33E8gR6t1musB<7!nZ?#PhP7DYM=YtRtn#%r8hD;*%!w1$ZKxQWX?ciu+ShW-f0rLUre(?()phrehSuw2zE+rB``klX`^kXjw7kOh@$#PSjUQo*kfv}>Qqqoas3tLqe4tQ@9M;bz8V{*MER82<~KtGy-%h@kLz@wkwFRyfi56SBKIh4?)l7i?mHdogG!(Rv8_n+MyRBagA_CEA+7cGb={qbA4HCE(+zQfa#5u=uh0vgjqOf+@J-0sSseA7Dte!Z7fP(|-~rOVnIS(Gb>K_us)U#CL2hy)o!+kHD4q;^e6{sf3YVV-dNO_T&$w=sNIv$<@5-dt0%s?npINUNwgR%kHRo8^nbvY;(xo+B8YKGJN-_J?w~2+MROgO2Op6b40y!)Z0hX(%FG@fB5Rhc2>t?}h+DHjN03<n?+A>wvnTBd=9MHrc-N3w>hk?RFJ$4%{9xaXQB_#cXo2rh`#s*ZAeU*3Y)N<|N!AQqw%`U{nqau$Mx<=FB5&t|+StR0bL`eW8ssXEuMRb6s31*g%iB!W?S-{JKa#zsoMd?}0EbD^+$HACwvUs55$x*De9b8R*;+ig?W3GAp`vYCC#PM4N30$~S#egR5jLciATYaC>l$#qfZ*x{#d7^k12vUls<s=B`^s0Q3^^y_Wgaed2XYjT8T1f9XeB;(`yCr#=8!Qy=7ZWs}3`4nk&2Rhwx?eoM)Z*E!SVLzWscAsNg5)@ho`(xAYS8AickXk*Y|mpDID8Vg=ZdhNW|D8kXeDNs+A8^rpZTwQ-m%f-xKp~i}C=bUpMblnF8;hJ@+5Sd4M{9oe`3_#FGg)Ih}r@GUt6sg-F>5qYpzLE_>Ew@y0h)V@UQE}}Q*~10kkFw52?ihnNP7I34#MajvK)4pKHD6Ed3phaL|FpkUgO)2L**IT?#uccZuO<Q_Fa@7>;VtsbSQl-yA$<3G1_xoK%C*Jf12|wm-Wu$z%6iD?VkT1oedYm(pdN&0HO)7ZCbbKw?JXFhOI;`eTH;8T&~%Y3#Xk#r=`@+lfaaNDbO67Y^emrKy;Gf?O`=nW@N9+IF+ZgVf83(KW)+_M>z_2KJ%Hzc(@lS3ShKXz(bt&E*>~BdW|8W#D>Xn^m+njJFo8G{g%KFJz`vv2v{d+GY0_!H*vd|W<~9RdaGqncy3IP;OYL#8Rhnf)8g2gRKRmtGE3MYrRJm)o^rmBlcH(kI7EMe1O-b7_5UUKsE-o*y+6x82z}|+!A3ee?b$mbl=5jrs&t&<lBuACYtQf0JtCU17d{p9jJdN*3#rxtUY<yfM{-eZhDO4WdhL<RGl)Yx`mH(Hglwtp0yomBoOe`;)W9JvbI0U|XD&0dO2N7}droI`8dn)c<k!Em!vx2K=gtCpN1P2QGUZ?9rQ-s{_uivgenyWWs?%QEl1mq2d-0rLF7UV~d`ROcH{soBStu4?r1DTD0Y&6m}IH?rbs<5S>Y^gW3wS|L(M^dE6C*y_pnP{8x?{EKhraYpE)oGCpxzSh|U@H_xPF1<jm|i!z^(#4(-T^D;GLH}Rje30Eq|8|%Ez*-C0hjK->RC_YQ7CdBP|n_0W5WnuN)T?0IA_z_rL_6zY~4&Ik)Zw`hVf*C;pZK*IlVoKVr&2i0td4Y&a4F=fyGzKT1t^{#oWd^dMMG)wc0!@GO@)A>#3K3h*qQ99Q4yj8T&>oDB?F#H3k+k2g<Ux_Q;RcCp|^0#LPq0Ps9e45rOH*zZ}jkVugnuW`I_UWZYasM?@BL0-7qnAv2^p=cK1-Se5rbtG5vQS|5cE08xfDZGD!W2s97xir$?E2+xH>SwrQ#sqhy+DOpd(PmhBfq1s2satgN~P~c`QH${h(5EOJ!NEeuUKwL}s=#SEKec*|=PBFZdr<-#?A9zz_u;P18@wuY_W>aDy9-t5+5#X;80$2#(@<>L8fT-AqF|e`>Jy}?0o9sZb?qwi@(U&(R?EU!2N+&GB@pX`0sbitFWypGc5Hs?c0SK=!R5#6TTTrchjuI?XJ)+{3JcU<KE}w8PqrZj9XH18n;aL1zp$il03jygHlTR+j6iP$W;Z3QQNR&QJ*qg{w^fp-ejU>QA2{@5;0)o5=2!!ItrbWk2Vx9dV;#Wb8pc4jhhUA;&Ce8Uq;vOz}CnVPAaZVEf(gWzlcK{nQ1~uj^ZH4&)SH)|x`h}R>MfoU&nS>u^xH8y#Q)f|)v%Afs4SFmw!vV(bB71rQ(#^(MjZ)u%B;u4c&So-YD@UZ&K;{*fk$oN6MWkhDyZ{auuFOAC4(xZ(iw0SOFINmTK&iP^tWy))QUwHOJJw}!+`+}Xw+qlvQsm~wWuhw`t3=Ie%i097MEuBs``WK;1;(Y`{y~#DWvG^Nmr9`tlZ(pbHTvd_Z@fFn3e(m8UJL;QFjQ(fs0!UrG77OAWu5W;1e`2{ok(KPq;e3FoD8>VG&GC^juK}8j#xpS$}vtT{2I+Y<%b4s`x@DK31pZYG#Xx+0y3g~cWLAD#Wo{htVntA5`qJWl=LGjv4})LZvlR7B*Qbxao(jN7Aob=fA1ezFwLz8NIgC)6is*=zskS@G=Y_~3An)Pr5mkGOi<^7OjUSpHW9o}`}?PSAMxn@SQ_ow`l$lWRP{NR<Xr#`raG=nxY#I+aMARvUNO^mHeQB@%SSIwSj6Dz5z4;_vDo%1z_SSK*SH_|2^sre%6XX|yIwJUcT@!|WbeJwkuD=N=XpFJN%=n)_Z=)OWLupHgFNz&!t7X-|CcC1ai()AT%`-CWEVIF1zb|fzS)!j@a~2I%l>sVn!aw%sTY{V8XiCnvd4(I#6kU0IrJ1-v|Z22I@td)c)Ma(GIhc0$!0E)uN^BDBqAL0{LPK0+~UlS829L~igC}`z28TxaPT(~`g@ufOQIA51`tPfepl*MaHev0WpJ_9#c+TWT?KP%u9K7}`Dv}Itr0V99T81W6PJ}kso(=#{iexn_o9Q}v1r2V>Li0k=3_B4$z$4HY?w-f-BGJ6uI6Iv3J_hwr;d|ES>Q7!CRbgsAAH$LE~{+DU-b0`Y~xFPQO|W3D>On|fZ5vm&~`GH3Sbt5;KLbhq0=1+-{pE23(+ggr2;7Ty?oE(89Zk8b;1CC=WP7gfpqOA`6r3&1cK4LRE#Y-@>ahKHVqz&uFN61w2&Iggs5r1n%!}Kwb`-du_^ri1qM_Lsxg=WpLLj{8=@OiQWnC3Y;Od-8T&kBX-0fM_L<k^d|gxY_pn<)?OI|?bmv|XmvNW^6v7gjOY6uOQJMbmFqO<^Wt-{oaFZP5DZsV>6H8{^9Vo1Hd2=_erd+Z#u$g+C6-y9hDtu}r)d;17HZhKD-ztbX9hqX=P%W1liJ9c~p8_k%2;Br{OrBV%YY{%O<uHTGuxo(>{>D+?4!8t?44^+8PIdJzW`purPooGSzpO(P_dMprPc}_HM^l&~Abbi0vx*Mm$G1Jq2yl@#RP8AT)s(fm9B3~9H)FCQOsxVV`UuI0^%gk?TDG1e7qScl6YFtPViDTL-k6xgrx}R7+$I+XQpYyOFQ_2ir{G9eFbx9X-_b_rz=QUr3b|&lB8tH|0{1Ggn_~rS6_sTNjRRnLcncTq+xP81lBp5P&YZyIo(%Kq^F1t9ZeLsx>2{@xi#%(YSmV<mb=dR{-Uau9#nr5-SaN#@Ldk)c!n<C)vnn5o)!Y~*J6wEEQrudp!C#_87D8JPu!6~Ju}GB8%hNPzU+hk;2EH3iW$pNAi-Mu#K|yqy3;chzY4XylhkaiXF||dn3o0Cv$~W9kM0~V;)eA}~_<}1`o#20J#<YU{(;z@b-C>kO9BqUBx|ix{Qgs8*q~A<@Z<~ZFEb~VtqwBpO>h^{>tDOr$o5?kXu9YR;qf6XTp7|!6;2@4|o&I)bF+>odwvbT0JiU1T1{wJs;oN}BBz7bF9OUv|z2_Wnx7N5a#bHp*pFTWX^vtl9VNd<JT+j@jUAt*}k_y(LO4Eys`2m)Wz7uR<$}Fq*SAl_68a-gYmg$<lWA>~??-^-u!|hwBdbzU@*2*1KVftp1R|wWMF-u<LuPKrxMH^%BN_^-rTD}#ZRujQC0B-i_rOYx$_N}p6Bbm@0+Xw+kUyQ)c6;cLt?$C~;DdxQJ1kBjwLr_!+o4WKUbrkP&5{%qjWjx^h_AN0!yu0!G5c?>`=2`<x?<}lBvZQViV8i1|O4~(!S0)PO4G!|0_7m|w*G;!}glB~8KN@f6lXIJ~){#%1(E`+Z9o(|h8~ASXI9+xgp{%mb*rJ0N{07j>_P-E$JS6(zs~FH-&Sk**t7uv&gKwD%^kp2%oONOqLsUmKILRySg|YJ-=9UeB-6IGfvOy3Br2cj-t`jQ?{q5Mp0N2AZOyOd6n7+ZOXQz3p9u^;^_CMsbvs+crbzb!z&qbLK{1r-7ZGsaU1~*;`Lz+v;vKdNJPInAuHPYLC#cY+8?I9F-n?BEXPOKQW-26FBRoOVV+X$j-Q~jGsrKbjeTyOzn4aIJ25g-0va)#<uxVuF0)T#fG%LueH-K;r_pJ`yfn$u#fq8JBCRMak6OVJr1UkXINc?}uyLQ*4gLPEkmqF%5blMsT1Fc-?hiRc#}(-{Z1uYfA6Xv_`FIwYY#Ik067?7&Knv{XW};fNy#nw~jS$E9F|OUItDQAj$LybejpE76QJ#fjD$6M6(4CJU-X9a|R6I~Pj@97B%G{?UBL_(0AWxE9jR28DYJ=3{a@zf=`PvW9L<VmP4EFF2uYi&icr*o6j&Cw!om#;JgUcuA_;atdIryG@!6y+H&@KqB_cV;en5RBw7asJf=2U5TFjR){}~Bv6lq<!8azP<40jhvzFcvs*Yx2k31_xAR6iqI*2uaCT{VAn7h7+n)9)St?X;aMNim6g%jSk`m|wkgBIo#yp+c>6m0PD-mKFb9W5FqPDK@cEyAmX7L?pu$enh#^6f9<>l)*M0Ksj!z2BY&ZDMVHEOXzY%~wRohWeoxqOmzuW5d_CW+zcv9W5h>oe=cFam@c_<m6L$NLta^=?PVO-EovBC{ybv?$H)*}yQWlc^d!bzZirq_@$3tSa{aXOztS`c>ha8v$r^9S}N?-FP7Ek!QnCjxdh`V`sPU$oA*y2^%fabm%UkiPZU-aRqbiCWu?rNmylmBeQ8SM5*2}PE6PW#7H0?F;%ENgbjAILH(T6LT9-$bYLPb_AJIATcwhQ3*!l*F1C>E;YAwqp!KD42DZP_)#{si+ph6<flqEDHw#O0hB2;C&#Rn~FOFqth+!97ZBbczvqa-xM02nt6quWWy(htXL42eIwhP7n&dzQyfJ@=VjtGld4VcQIg%X=ECb{)G<G(bOY9TK~tkMLM?M?&&8E?GwxIr}n9C_uSsOjGhsI~*4Y@cJmG%>$!9O~$P=nH||P;V>5s|IqjK9vxm?i*GmHDunGhvTFY_FcOhlai1>bJwNNVUc@vJ?=V;nF`s=s}aj?5bk0MHZ)xsucOE0P$Qc{HClj$^9sToGFbDn(FQ{b#*oQ`>r)j)#7<IcIIkU$oQbp>C1|pi{0%2fr>!iiww6tDC)&S0=n!w!#P=g<bZ(Zo$;1tfyJG<gP|m!1)HlYQzZ?LQ>#NFOr|eT^4ir9a6M>JX6ns8u#DA`<0mbsooH}L;YM0jbv#O8r-3O0To|1e|AfZcFg*Q|xef8A0CC}*3Iz)jos6$pn0h5?l%=eS^O2U2ff&T>;3uQ8Uy*xfws=^h@AjV}U8PvJ#l9AD5VR+a*;3hk%T^9r@B(az*P{EI^<=@vz!PfAZ&w7l)u9qhLe3UK4Er+BeqN`#Nqjbm+s2#!2BZdGS6LxHgf!^qs?Bo)(@MrTI9nr_Na9|azpGY+`kS~32y$%V6ESsi3t3egFoJDhhga42;QT0d6B5>aX#)Vj23gY6((?H(ZbHI*xt@sC`9Z7<n+${H9m?T__HoN#%D%998yt9#5D~r)!5ZO4x6DQ~madHCe_H-*mdRStkan#>Lx2=m4S#B=WPa<T(Y%+CsPT1sQ?l=wC7vQ(BiWOyQIkK`3nS!mfPnGZER7UJi7^5HMuL*}v3j5YUxu0i?)?b+%(ZWIc(Qn55*nN4>m25aFFALbM8|pYvHOVynMcn(s&Lnl_?#u+unC7o%nvmw4T`sOY&MvIUL9sjVEd1V4GtvDf;$RfsBiX5}8m6tHrIArya>kl9RRJMdnJbW<Zeq6(I#dx9)xN=6wdlo}=y4(dnCpik{>g-jh90Tq;;wjTXL*n1mSZ2;feX41sg@#!go;y6VtTF-kcu-RDsxa(rDncoC6sz;WQ?|7kc21PaSJvQl@Dv2uaiLSdCM)E=&E}NQ~~;^m9>FD;Yg`jKP06)(1ynCpw>MNCYrrbbp@m0wa;011mt2SKsMm6U7w!>v}97O{w>or6X%>EAh1)z5-fg$c@g#J!Rl7#JPIkkXuu~!`wb%hqx9XmB*r9B<$}{+QG8;H+O7slEdbYr>>7zL-y%3bINZq;uIeD~WyTCFOB>mL%$9kY?WtMjFAdCnN_a*oVe||c&Bex^{<c_Cj=p>SKR~^xG3F92$^6}>RwP&$<56`9jj8>ueMImT{$|xQmR7_?*!9)D6ubl{4|f!930A{ztrIQopiu=k=~Xlfoq%8dVjl@UV%><mzj}}7_DJ6}@n&Sfelu)e$)+E<U^K+VugobgRGn{m`6^;!!V1L^Qg3m)K+?c<d5*fsu%jXg*qkdi#q<u8GpM_z%xNy;B}}^n{%9&1#dq5OqvmE+X_4QtG5Y<Il?8vGSxwf9X!r6|5^6t<fB^z4G1UhfSkC$K>Vr+=0#AGc<PbkNaRL@sDlL9+tu;nU%y6kpN_+r2`%s+`7VUY2y-9Upe{0uP1+G0qEuiix1S?YW$PMS~Kb8xo-OHc7k7`SBO)*+^5iIh&f})Fzi9Z_$(Nc+F&Xt(A!|(&K2eabfb7AA5t*%tf5L{-7r69aY5Ttct0%u`GkfZ~BajuoSL^1$jTH;WjG+u!1?Zrq5@?G!4nZ?SrVeOts=mNxqW8j=((vB{}tLR91(S3m?@=^+*ZC!uT!$Vq&wcJ1kCP&)-(KuwIQJ?Lzb`h>g!Rl_a9N3&pv@V(IB!RY|@P~Ez`VSn_LL?4uG2*ftfeno+A_-5SqMUbqjSayYE3#}Modp!6pfRyG?DHt&3l=)oL#Lb#(-N2X(At3XFw4b$EyhQ~sZz1DiYeK`hbfh;z6LiY5u)U@u~D!lXA$!$zVrWf9TGWl5XNpTdf_%6Kf+}L&0@)g<_Fv|myx$B2-G>mXMc%O`zk@}JI_kir+^B0F2JP%BAlBLC((u5wSwt8<XmNj=Fie~dhx-~#A3x3!fSdRy~YgN#}Q!}K`f1GHY5djF}|N?x2mp|J9^C3Ij3#RSx|(s>Kp2~zD6F_Q)I<1R#IG;JChtbQLVPzl%e_5(aLveO`}9w&cd{SgTGy(UtZjuS!VO56go!rJZt=R>!dPYP2s(DP!shym^bcDaEPd*xL-P!18;*|g&HojKhHnW-xu%_qaIolr5s{FlT&d!_HR@hoOT_c-a+0ou=80NrR%Ty0<k$kT}P}*yd!b0ZMaGe3&=Ed<*gbx&Cs6=8$NjCvXvn)HIcO<5i6o$M6X7EZ*V-~sT6XJt!4uKVo6?&@g>Na@#uQXw>9G09!mwjP846;ni}l+wkUp-i?w4irJ1YhfcGE9Ih(5%Aulk)*|tI8l2tG{hZAi_XDzJ>Z3aJFiG)oFO%aHkokdMVjWg5W3*kp6574Q>@S=LNiKvA~4G(}<&g}%>#1cQV<--Mw{uY{;dV%9I=8!-~fU&rLyF%!<7mp)eskyT~G0|lEIV^`zkymxl1*Wwy$rGY2aHQ=Ne2W*}4HXElNEMr&x6&tkTms`s)~25e>M)DNxp;>Lb+K(a`b{w<Y|m5>@!|PQ3Z=BeY8+D7aTGZO@SL^DrrNbA(tGNgC@0g|NJX|ejM^Zd9nnTT2D(z8Y7RLHa<KCIws%l4%_RRwL|YiTS^3k(d>eGz>O^FBNWfW4bkNsp>T<>Nyos-#h#*2`eP}&HMnF>RL%MNZ;+6qy#9B-(4eB8S0Uv?!3q90ha0iGUVw$1OPX+kDr2xI=i$7_$?^);&owV=p44bKEPZ(_heVYVf_z6n`VAE(8W|-r0?nrG%b@0Q;AyaFwSQq;AXYP7A$cU#KCy5Ta#pu}Eoc=+lpC`EhGiTk6fQT0Z;u93YC$$kS^EDX=r%$a$4P%dxZRr(%`CS_QU2K>OcxIx5$WHv<#cBr=?T`R&Kkrnb7T*S-;)M!g(wP)Am1Y3nITF-Z=0kjl77TK^M0;#BbEzdACbQ8iQC=8?;t%dvG0)+~xM4VT{%<b9{LE`X@jY)~Ki{!jTImD>owU)vLPA+>4xWm29!{QzmfuIX?`_X?J$|q{>*ClnG%Y*N#&&xn6P19DxG85&$C<bP?QLzbRaGyi&Y>fB4$W|XL+{KFcm4Pu#CC?Z5xWL@$k~7OspH6}K*L4$Q%uQZ)sPEKn92?k+pU`KKskWMwd@5ksBG-S7oUjYOk`MyE~IvbkK?a2NzEDu2bS|H&@Re}>+qy#<2MF2zW9Y2+4~D;eB2peZxK7;#&CT>t=?)xwRfxzg~^ToGH-LMsd+$_BnWdvk$Gwv-UzJSVLSP15UMvGhYNxaBGWa*<te(w5-oYsq^QjU(@FzPKR^#X$r5<Y*N{n^(k!_8aplcUg)UA@)RduypN+Ln*94L5AhzgdvC~CdW77Tn&k1E}7CojV92xRaff3col8i7=Q2X-7;!z4p)!GZf&iIaBM3Aef4o`kl+8jd~p)9xr62p{W7|C)YRu*H`UN$%_S2mf`dW&Yij+BBMj<@I^PXwo5?j7jFI3R92=_HoyODn_YQXd^W=r6@32g0O9F*+an*q!$#h~?`C%2Dnembc8X9+GG&J@b`t`vzbiHNzUL86ETarVLP+J8J-8fjnN$){#F}1nxtrhAIV_<^-4LoPaq=fT(FPwnDHPf<|=K(((xbxPg-?9+YY^wYtW)EkF~qyr+mhB~jwEHP6@){sWwuM81BMfzK1GpXWrcsumF1uAhz{Opk1+>Bayj&2@~t#yD1#Ra-<C0WFPdP`DR4Cf^VQr?*30fa~N`^BT1DsV9SiY@SL>em@r+0M$cffUSIP=&-1gMH9g8xWCBf_rpC$DBrjz+j%sW7dw1x^G}9Z*odqI#>f!HkEip!5nVbE)KjK@gzK$7EZ*!jc1P6G8Mu5M*GFlCW{}v6y~RT)J>iDeu*I8Gt|fMDFbYv}VFczuGC3YYVkZ4U%3isI%*?REWZ=K;Ie_#pQ|S*t(64e|--p|xf71*%LSH2BGJWantE;uaHtUvD0z|0U&FOl`uKLcaeG_{;(FISkx1KHN%ylXRP4n1KYdDH$;`lA0tU!=#-!~8rcfkIc*}HQ;F8F^CgAF^>yeZMZstD-vB=qLMmLZ}FY>?YzX1;@E0+O6PCk-zw<_(uE4bs@9EJat2wiXgcEk(<xJhB`x6~>Vz;P(Vi7gWR_EEC)-cZ);yW5M$B0dZ1C_V!Q1W?J7!YT56>@oBmDXnYvKv$&)yV^JfRmP}r1tw+>PTQZ~$2_D-;zoYYsvprx>r*Gmw(vv{{22O`gxkA@tF1kmXW<WhI)C}x!ImQ7)dV;iZav#j4Eund4v^0AmWKLa7$rG$Uh*S}9e)NE`m_vXA_}zSnWrm8nAr=aur?1GTnRTYi?kv{5GIr57x^EO>(xBb-w*w#|r+#Dj0gP<29>;3=mAp*~tHvbGm9YxH{ImOJxYo!v`_XhKP{GR{>#I3Zdh(Z7)L+VPWwfh}f{s(H<gs@66KL8AlHMm_-9~9JhKE1Ndq<<8F~J{Ke3#;JCgAF#2I!<F*lQ@l0WqjN_Ts7o$n`a9&!D?4-!Qh@Qk77mj5o+5@olmcsnC>KWFn>*mIXdzb-7)rv^n>GRUwW$D=36oYE73JT6z^nquqNqtDCXtz%w2U&2`D?5qRokG(pGsVT}Is>sS8%baiT~C3PZTfJItMY>dF7wnVWOzz?|P$MP78YMQC2S;eVeRNVBLU<#i;nBGHbT*~yEZ1q^46*e4xcaGUj42YE9J^~0}#^BbtJJ4FT9pVc8cAz(?*4pJ%M%6Ch8`SUFi!tdKg3usNN229cXdt9|-nclr+wT~A$ad12K5D5S+mGVIU>JCeX26-bN<?6WZnP!EsCZvAYVm;ne#-+8DxW)$b>GFX%^^2gWyM_S?AnwH+yZD_59e4&Eiu*8wxYfnR`3@=G+fdq3Y}VKR4CS1oZ_hw@@K(;^5vmV5-M8c7+ra;71*DoTn0t1J5!OdT_es5lZb(v*wW&A3%Rcsk7=6<W+9I)8<fw`+Z^c<=;MhDwHRUSOZ)FZ5*G~$4(WK5%aD$mlpS;jr#26Bx{*U*b4UP$wY&@_9o)i7UL!E7)8lDYT#wD$CDl*=7zE7S@cc!+#2cug9ppi}+zsrf6%5_`FLw0cR`K(YRYRe43nD#O7u1H87?-17;|y72>>fDyWnBl{bomh(BeM_sDZnSdIPGo{@X=FphVy-|U{&|Q{~)Z_lqW^IEj^|xGd95fIwlufeUW%so+24Cq$MtDDpFG-_A9L@#;pd^&>83Hvt?1LW4|$z6lfX$p=WZ4o9eGZDDH3PS^(W2e@L!pkUvjmbO8t)?@D#lW-LxM1rLS50bJ?K_xZ0)8<^=@DE#Ykf<M?`NDw8;$tl5d&=^8P81;QxRA58jd1HgfQ(3;^tdrJY(B@IJlYt2T)6^n>Ox6Gy=mq3`DRq4TnV;MX&9aZd#`|QEdgjCoz_<h=UgaC)Q8j4A*)ba#sbSS(Sua*L%w}nm9P2J2lbf4*jhFmL!7w%~`ZZ)LvSeT;p<A*-O(0yUfw(s)7W(8qIP%ycne5t5sK;u=93Y>Sk2s48nPvqTLRHUC0rhPPFDZ>%5#}#~T+Um_wWNR`1Tn{{P_T|cpa94X{|tp?gIx&cZ55-x#IHuYqD*y*h$X49UvfWt^&I*znjnDC1$8sgd&iIhFUsoldu1omVLC!tNGEzPH0K6`5AGc-&D73CG7o5(2m>ne8=12Y#qo8|2`R(a6eh{5wwJ771A#lUi_H+%hH&64Mj#9tw@<@hO(xtv(}g|Zh8idu<lNzdan4dSK+Uz48UGt=FxuOp@J2aY0>;A^$7{(QoM*ZX<~|J(K`DwAv*^vkR;#{*ZHh3iZdvcxP&|b@4TM&K`3&Q3wFqjGMUSyG87K1y;%d{i2{ilmmarB=A4r%EER#Pf#!}A{2d@P0KDS=ef}}@MKdRcN*bhVN#xmB100{Blm_>mAZv@~NH<Dg^ralO29$*YOe7HFG`hmriur&7=2?NfD0kIk=P37Zd2bDSS{Fi~mMhnkQ*hi1PH3!|pM<CHzsynDSG?G9tNR`M$-(UR9lUArQOd)$=_zW4D!4LWcW%kqC4N(51ed0v)R;R*{qUF&C-9I8uaoJNLfbacw`7edfX=c2|Upq7*eL2ABL4ZCJ@W|*#$213<`BE2YIfp#G?1PVJs&g9k9LV?OstnT)zA)BzxXj_A4KFmz0$oLUdiX0UM4Jit!z7wNkx936U(X<YL9d%*H#jlIZn9lbE>v<_ogx{7VTkrbeE9S%Ywj4X!=terC#PhV0Rzb`rNAhJVkLVY@x~;#O!U~jGY~St{>cYFX4lgdOl=I=;qD+?Dqr)T8>*t=KTiq&#`Nu3@W}Myv6PJ#x0l97Xl3Xnkz*M^lG2%g_N&bmV44`9XDjVUt_lD$v*#~Nf%ETk=EKRKKtHgNs5#KNa)@i5m$1X@tO{5v%I%=itz`XYvfwkV3ikV!NsikvjCsdt{P;&IJVe7um#M5SC1-&^^Qgp7KIT$EJ2Xi)N$yU+$9JFC#w>HDhg`vWU_aSC8MIdoMXcSQjLvX1ZL*(`IFQjChD=PzrUCx0v}1g90&)~HfDD1#crFyJ{KwuSbU`v#vue{9BhY*pUBSCsHDpZ+w)EiI!|8h@r#>p3;{}ekPMfM4&;8AzxCLT$Nzd-QeN$~8;jjPETgaVxJ?NE5Q+H$WOVc87yevEi2nXj8OS6pqx!4l>*zg`GL^y&qyK&DLk?wpZuUy@;MWXijvnT3cdV(M)5>B{GwIlbjPB*L-srG1!)>kYgMWU4Y++omI+ZjybAI&Z(F=c9W^H-HVlA^A2d#67CxYa2o1Gw-nM@H~ADo^MQO)yx=P5pOZTV2@NT&93eg+wGTV>l^+;<O`gc4R%O+kkVCkOR~1b~4##?zSI~jkQv%onN`p--Klg;Q^0e4Y3uz_#>_K2`}8SS9(=QBBt7Bj0~a)1?zzk>XMR`BfLPr-1O4aU{&^8Dz?W)!N)1bX~vLMKEL~s)tGApji=Qct1FC?RRcrX?>5WLsKGjUuGw49%)p&n{FZF!brqZJXN&PbEI%#L$s1hk?`!LLp}vTL31~&*h}&SUt=UA_O$b8Q+ja&T?PZGyy}&Z8JU)l{ZQT4PI$<qvyDa_lvalrpn}UO-1eS(2Ih?_Q!UzImhWmZCt`~^!{LNQ{h3`z-{tiY60T@E8gPHH&|Mu8iDE-hIb%=`F&0y(7W)jHf*Fh>@nZGob7P{C#&XQz|=R_U#52`0Zap&$<!bwXA;{l|>zQ=nHa7R9izroHwZSU;}48$F&@XpEZ;F$2rT+7boM;LW5#Azc#Zd=|*15a`Hii8z#bxJ!2$L_7gbuO8ZWFng~1hg+1MgxE|R_x=y%%~+xwUi97%uziuF6jtf#TzIm#u1xe!&mj*^IX3a1T}J4Ll`nPkc&oJqCq!XXG1n7jm=fvev5a4wk*esdT@vxW~>RG@4wbM=5~5WVZHT=Q>mRD>1w=#FMFQy7L5DB%3kZ_<gr|PXr_a!qp=~HTrJlOXsga|ItqAbl2!Uhj)z+xXXXtoxt&HHY8DtQ+k{=uO^|L0#B!{Q(xdkZNsIY)U|)fNDLOQ!OQyfGB8juf<dqyf1Z#kCYr|3l2M$?<A*J*kNCn26_zbK!UVH2pN>F}Nrl2d&3c3p@$qOFxL+u6RcTNl_`DYvo)oQ{fbRTex1htGm%Gd8Urxh#!d9;)%90-4pw5<$KAl;PRb>*Z!g@xK*#aN-S{)L1M{MO7Li6J`93aOtmeC%rBEh~$ZSXQc0JB)DzjYkQXlt`_0UR89-4<|fa&J~Wmo%#iHM(E<c;{KFHM?&9dsM5C%BDF;ILoioKjjNZ(OxIr*E)%ospfi>pha3`^?rb;%!G(8-u$S#BI;Tib=(Q3B8_`5;UDh;_q$v*esRvfZti)8A#h8tdOVUfp7Oh%xj~Fn{b2@N6U1qbud@N)NQhX!MmKa%cM8JG%fNWToYledm4NcOeLl!Q1n_Fhsv1uO+{7$}*t=G@9tO-H-zuHIg4_RmZ{<vG{bXP9O)%c-p1-Je|!SiSifUyV;Aa~8zv$F@RN!v&H;iEPq;G8li;Z8p~YAy-C15B3xLr%U-<PCj?b^3cK9`Hh6M6>KdwhvyDk%Omb=6PwUK@%hdYRXVFGeKt2ORc0M-_X=OCf~wQ3OHf6R>`iVWSO>V>=cp_`jsg+!Tx0F?*qmcj3OVA8GXcVF|beB;5`{9Qdy`)q+*p9DX*)Di8l(C&=s)3r7i`j5!NCBW<lKIaGJFwAirlw<9%bjgT-~D=-wNEIQbnxv(CLO1DsI^EbsSiK6W8yk}~?>-&FnpQ>-cwLXPO}oKx4_wUbyGNds4`<Rh+Wm_r<KF*Gk(hZq$kB@*BAj+}-hpL2^derG^&;?w{<24JRKO@$)>Bshb%z7;YlD6sE<i3`0Z!rw7KF@8E1t3Wuq!Z9P4-*8^C%LKA}T1DeKWD2$V)QFr&Y|_M@jM-9NMi8Q-{$IshF+rPqddzGVN3j1PM<JVp4q(iTf{$cCpweDT00J!S)Pe|y#4>!x7&!n8q~U_dWv114FtG~5N^i5Ps(u;wSXjYP4wu$WVhIFS%gzfTR!F3eQ6xS|=;7076wPk+zlP>@VL}1g(&Zii;Um#Heo^ZZi;Kw4VQj`$-L^!cX>ol8<|r{p12Y8zz8(8abj}{ce?@^a%e-2AaU1;P3B0$U+B&JD%z0qqby`#ZMj~;EG97vMsZc=%k-~T|djaeTizR4fZnYlF2}3!^r7`w7XHVh~>yrFM3PM+pK(^Obu&aQ+Br9Y`9RP5uCQj!akkT?I?B5;(l4+-DDWOM|;=#?1<|@Jlw>XTPzQx259+G$}i+?C4r}kQB1tMb)jd5k%DGyrW)sH(8Z$&cv>)7T^hFLR0<aM98X4?zyw=D=nji5$h9Sa)(@<>49q|CW3&!*%L%JEPB2=)X92HMuX&`eG1s0_h~OhKZP)qxZTT?jsGSBYLLI2~~-_(2SCD7ja2BF!|}KMby>KyZW~yylvdxID`ZfzBj(mn<(b?=4FwA&uY^K=1TgX_23$34W44nI#yU#ua3LCFh8=lkm+dkY#V>vsZ>>N9gyV_CSX?mSIMj{))cIITmIBLi}_VC6ESJ{zNLA<oxQFQ~DTIMV*8z=})uKCg-Cg=-!E(O>iqUk{e_0d#$))YodH=LQ2KMBc$%{8x6gh>hgZqZJAYxK<vlA<a=LjJ-GoP36V+xkk>{~ZT(possP)Z*85xddGs)rccsA}Rf5T+C(Dcx#A{c>7|<3WXT1oyK;ypG$J!fjNeIJgv{()iNILku83^k+48~R%nWt?BS`MU_RY9pU)_!Fc(Inv(&`Iov5NZDeYlFyt>=x{TNQ*5<5ceHg52=v*xf9DTsO=$6Lqr%NkBUGO&$u6*^n5YY2DeJ4QD>&&Yw8Q&6IHApJ?=+6>!W{#wu(rtz*!T!MEIZ#N13Tuf$f!*bKI5)`sq$hGWZZ%2+2_=BGpF-AM7c|@4mVG%-I+0b!@lH#=m$dBW)llsh6YpuCWheuW*>Lc^A~q9U9=YSp#s-{)~r#y!|v@q2TgC4S+itqbTwGiy3sxsr@Xi(dztU8(9P~h$6~*Qr*w49Y+e!^A5X_lgNZDm0e%RZ?d+r{^7dn%~Tij$y*Jw(dx~*STg;n-_YN)+`)SZ5)!#l1ljQ);taOR8rRWb6M~)lu?t&e$2<e#-aDEURn@((4kLh12o(=xM8KF=p<~~)bJ|gD6^)38l@S$mV&KYO{>LQgBGIhdN`$spQL$9W<2_Kkn9%T8eWu(js|pzMb<{<8c(pFOaoP=|th<nP5M<Je_N1NM)f~y^ei1x{j@X`*8-XZ^5dT7Uc0_i<E<}UaSH?E$H!{l>s~pY|(@{*R@>;J(M}syYZQ`(_G<>~^J~{RjJhE0TVo3*ie1T}*o|Js()yp)jr0z`M;Jv6Sg{;BQ>#~1DbpK`S4(CaPlM)Ah)zM|af+{ffxG1h?Qr)73mb02eKy#OoHjsKvpVM#~6X5l;fjspjRa4U|rcLJy9s8!euFOm60^9=IMuf$7vBeo*BTW{bAEE$ZrEqm^=XANdUr~|hbZ@&xhvwhcX>54?G9wVc_M%kRfom88kY*!9kz@MBQ`d*RnI(0gLQRwU;22dMuL%~tiWqi&7hz#0o$;C+igT5y6L1}kr7FAAj>t!41|n=?pN$gPVoF>lq$Td2f*24GOD)ZZhHy%>fARf1LQFrxFj#jfYW?{e7oh_(^VU)5(4r3chFrN9?E(Vu1aF<lY1VN4wGglW*)+#OPK$=;g&SS~`MB7W1)@_@BPO&`AnE*=@TUvsn9c2WMS20>z9Tc_fo(<Ph1v%jRTvx>F)rX04D(WPh9bHBt(!wMye!XOBb*X0IrSP&?qM0pC;lS7?mIB!Q6unE(iRDbtiH!xc%QKyRZ!sF&??$U048x1dYpQJw(r9f=yY}EfO}G`^Q}4QME*wraD~b36>oF*|C#OK_XH!-IoVbc%!4ixC5#dg11b#g3}rF;%WJ{h0DIA)3MNzeOEIITdBC~Oor98a0vKJ>DqV`YO`RB#*S*;mwCOF%eH_A|kGV7bD>rt#;h<2}-Yr-<KD>h#C>;bq5`zNsAtjg=ruvOK?_(TLNgqQmK;L}0=uaz=Zg|{1M;A5V)t%NOG$HTza#n2l+oLZwG4(oEKpPU^jg#@Dfnd=QD9L-nH+K%;w@Q$aubtlwZYRM;ah(Vxou_Ke1Zwx02P7}8dOKkuz`uV;xW%r=$*OLN^>Tq>J-F&p!O_}g-+HpBdy;sfp|HtmSnho<oF7-ewV1~OJPwI&;xWyW0hpX79JeC`pY5&mX(Q;3uZ1~7KaNel54(H-!b=2+cuyE;oZvLNN7c=$d79%_$c`32xczXuynFJ)9^Kv4d<l{&?MwR`xCQ(J;Y4sff<hRa#Vv`;Vt{;#?&=}TwO^f~EP(zl0d&IdBSkYJQ6sMR{klMy^XOrd2ab}rTIUn!{Rn28{uAS3021~sD01sRvM^QTOcNV>R$$+HHBxb^=>%8^S@-GowEce5t0)v37rpV>2IL$B{ZbFdj%l5BQ^0y%&=$<mWbiOhx!-+ZubGrIrQyOcZCE;iLZuPV5tw6u?Qw8Nz#jpL51+97=>@_9TCfXT3w2eo*M&pBfUpfYA|I(#e>m2?U`PYRQTV;!^Mbj_5XXb?f++y$PpAx#%ROZv{7+>N=qx#Bj8fB8%pt@N&WbBFwTDs(&tDR4j*`RLGI*=VK3UqKx=mm`ri2MCoUBG>9vCDAd-hieqY)P&5m=$#e28(#1RVuG=JYv<*|D^RJXTVC1KL_5A96}l%iliWI6C60n;L<cj$|cB<FENtHKP`Dzh9c`9cWL)b*>UM&Hv{4H{AHkI*`I><J066kuGNmVYgO*wKA@O<W`@cHv{BbtJDC)#K2x=^F!NnK#T!cbj~bP&UvRjlamPTF5opY;67Q49v5T0!k`Ioow=Z209;em54Q<NaRk3VjWJ0s=c{Yz?+kUjAO^>0X262;qO(})>gvJ<dPcO8T+cmN0n(6Lp0T1^7$e7GT!C<<D|&&AqI%!9l@<gsZkRUBD*;iG*$GS3%iU#VKVLg|f*YIlPYtdja3*k-G})>*g+nT~?E=a1tzy}_!px>*0ZKi7+}P#wrUPWF5#`n}5uP_;m=PE@1Cr+WEgx1)8>$k0O^bZJ^;Oc*l}b@^-=!^0KmEv0S<$tXX-bHXY!IItDF>+nu+I;xh#Lz+HPsTUPsspof=>yDqVH8aFMdNeES<;;R_rpNo7_S$(wIf)?9ipnRcUlVxAUp1(mV)04k*YsACVj1+Q@vZt-I9O6g>w>!I57f(D0wCktP9vkkq@RDd4xTdZVdcPls6cH0u{mt-!A`T|&V>hz}>W6{-Pxi+afebsi)aVuv;o=0W_$_z*xFxYa+$uBp-tuf})CaDXZgZGjytU!W|Qk1>3YD9kxVFsfqY&tKtvkogG+(<dQ{%O++IQWFUHYWYn`e>j-lIhK|1hBfz?^sfLqWZ1W64yzKk3(du@7VE9XSe9*xf9;x#j(k&uqw>i&);-VIFDRI$+G0sD!QOXVD7B%ujJ-DM1x}k^k<V&J8+>3J;x3n&HYCKI2Yd49^aDe*B9~sc44awLNxUm{nroNF4SuHpr9ertJr?Xd;2qAM>V+Uf&m11k%tC$6jbYpT_M`fqGzIEygC{svjyTXbrca;Iv;(~Aj{Be(Net`J9afPSKh1(M2fVK6KoYqKElf1ZhaGfU(~052;f^*|ar!vufL4ZFg0XwSIH#PooXZw~z|Fq3IM{wCMB%^_v+>v%&`nl`NjZp*`WrdP%6)&HoA4_GOp^6z?nH`%ED%ihJ*Ybq$_hpH{V0iX5tUtcBA#A~ya?FwN_sMo$cq=zUgU|0!)%dJKf~k@xhFY9oY`v{ZpqKDX;AQ>iPPI^mngUKyOj6nP^}=s2WH}R;O59a4~Slxe^|s!00|Zq^9Z1z7=q$MIsk~)>V6g(O%R1i0kh(3^bLQAsFM^QT`HF(9YKOZV}~4eT#3rh<pxLG<=k$!!UOm5Q(~b(dcs8^q9c44hCZ0XfF18f;)=h<@q@tOP&N2yIL<>1j*3^LoeIRjm{+vH9R=~7sBlMIWSsUO_#tBG*-f2vTeV6epmmZ&hspIOC8_;^pOV$l+kt<}zJh;(e+mwjP^k^gRi`@y|FKBL+qQ?Ur+vF(@Nv<nD((6va~HLm2)$l_4tmq2a3DQ(2rCQuHSvK1vNZ+R93C9Sxj<VtQ>k1g#oXCkF|y#&BT0Q{_unwHs$ed3-M%02=UV#{9KsZ%t0XIA)%$o~(>D%C7N^nQ4>2Sp1e;U<BTvEq@Uo$w!*eul&Vn@^c8sm~m`koaGw7pd1}{O0C@FxXvt^GA5p6(Uym)c)loDE-i+h6=(%f5UCl25pwq0{AZ3Y>{Ia(Zvy+Y8UA4rtz$@%wg=v)I$1lbpS&HelqK+vHJGz!71-a>aeru_K2hXD<Fd8Q$2X$-Kj61|#L*e0`2Ya!$|n!d7CoTRREuuAF;?+)FtW4Dxmzneazv@N<}VjC<9Zym<mJFQo5&#!_BdI2M)%2=w+rd_fTX+ggf2~V~t2$6Esp2CYnh%EWznz%D&XkRiR<TiFn;n+jqm}?+g-f!{}*w5RRLc2@${2@!tGZe>gLAsUel=L$#*2M<FPYduh%|fjI<S-J5|IAuzcp;v<Nc})5c{v(IIBqxDH-~(h26*9jc`yBYvE);?D>s4}4&Dh2b7X0<AWe?=kWbf-Mw!VkF<Ce_2IpoxX(8Yk+RJliBUP_Q9bW|dG<9cATMF3Z#pZ7)Y0--!WM~tStv?#Mm~;D4g>*9)ttBTNjRx%|T2eAc15v5cuMs^-Y9<D^AYCl(<E6F8=lv=Ur0Jum%g=hEjGbr5p+7dtojKL3)N=9}x4+^|kW0AIGaWM`@bJo@d<U(>YqI2Mw#YYoM2LSW;XRcu(Ghg9e5Y@1QyXh{5ybKS{!mEnTqKFT8tLYPC!M}77F>HM3LB!2KWQ!hhPs438nJBpUs>5m6kmS#H@s<pG?gg`X%-G|bdhMT)=2HZHh|-)Ll!5L<%O0bGOe@xy(K7uOM+g8Es$l-;gtgjdhPOwx>6t;9cyu|CUDWlLc>qO4wg<K0n?rf6L?%iVVcbKA@G{9S^u02FD-&|&|d9+>i*m#FcPRW5VXuk-hP!DRR=Li&wyu$wKK{dO9P_oQ>#?tYjMezGX^Iv5!Y|f;3X_-G<v+M2xu!PvFEdl`Ei{O>uexTG-%3xNAvS2>kj1KD(*U1_nHP>%2fxbsk-vM&bhVo-v6rPyDvb_0R6&qUO)~>(12^=&rkv(2eH4f8U-Y-SP=gChK}AW;je#UecA@+Du{=Ye(uYEp#0n}Tl+tqF90eP`uWzb0x%|OPE1@yfFiX3Mf-cKl4Yc0Nk8!cC*CK>5E_L(m5@LZfAtkY!q~!73DvhMwjko{%i#Hu)iVbBs}<z#sDUS;$@?EVx5VKiWn*!l@8s4F=Vv9J2Di-dfN`Ko;ezvx;zqUea=E^_tj#F~wZwA@fV9fi|Cl3`T1LLpQaXawXPamRD`o^5*F?ryA7^E%05U;k3V13W8YA+|WtL8;?yGKXNIAoWUy{6&RIL=(+aM3J7a>kpON}xFSWT)1%58zk%2mUqj<U1Ij8A~XcbPOJzZFb0|5ptAR)ipU_chuap8oMjIbf_|H+qqgQ&#<qaLO<&^Fm7X&-k5e3GJ&Tx=Z??u$xmPK2-1LzY`DN^q~U(xiZ~<Mp0cJ>rvHS<e;cqE|t_|>}XyQI_r8`)+?<l=ZJ6=Mo3?n&~_eB{dStAZN#^md#Zz<i4PhH^qR1EpzpWm2~f5jxZdo85H6Tn43`Fb8nDIUsc<2!VKTd$Sbz5*Q7$}2T~VzIA0TH%gSb0EfLz6FSxhyYjgr4kP`_>Av6J_i62{8@EX#JY_*Sz%Nxz{~hSu>a8?ruvDLKYhBNJUK|2`Ht#PtKcKeSQbrzc+rRe2cdxD5y=nIVeE=9abe*whR_VgiBTKisSmLQ>1J)PrzC<q-!D@GnNz96-hb+w*g8vd@O1=;A(Twz^G1eh*^!UIxdHVF%sJCCv>|+8_!HJKoigNT4gEzRSXJHXKTPd?u=YIlLWVhLu^+Vdt4Q&^{<c?#Ao5O-*}loS~?8W&(Dhnt8Y?h5-h)V56Og$f0mg5g_myri4d`l=2_rHChT7>1o`_<Vob#^sJ?Ne~`I|-I?lCnLrj-k)ol(yof-Ao`jzD_KeWaJ6VQoZ;4{y`e?dW;h2UK>qwq!M7x_X8d^MapLHkMZhBpNTV;Whu5fF`JtB|Qx!eko5&)i1hGQfJA?ky*Psy6+C9r%u&(fqFr(O4j$*OEb&b&pB1|)P14pqe(S6{TZkh+i{3bCyJQ-%z1Tv~!~3S;|3xp;6r5=fg=+oLO?hJXVg0dGa=on?!8_8-G>8tR}~svw%X!8sc*@o3F(5|<dtF_dsjBFmj1Id~?ywI=)nI|h8wzOG2b*=LP7e1^_StoE3?r}!|-EAD!cs3Le_jttg>3lNSc1F~$lB!`Aq+?DhBJT)Hmd~fbVRF>J*Py@vnz|^4nO1JSB%T;<QbJo1@-y^pZ!ix0`&*f$1F+gNf{QQ!#AX~L2^jh#$Ukhf=yN%&as>Y)%leYOx9IKcaz!#0)mxae6F5E{=VG3`1xi+y4(3&ZMV#m)3s1Jw1MPJV=v9b0LppnZD1+#Hme0VGkaQ0@9b)13otO5hPNXL233k->}T^*R*(IBrYNI3$np*NP~hRW{hb{8=SUlU^Gop2~n0oy2MTm(?0L|8O&3Q(6F9eAh83uD?O{5&!h5>JLeD8Fk+{Io~3<un+f{CYD=B0ec>%2ul=yPGiT7Pb1L8pB168@!iQq6zrQaj3A!O&%ieO#X>@*s8CPY3<VNo_|HVTEsM9L2<C^s7y&k757xhbB{04CDm-YG<EX3^^{`lD6rdc#vKuG*F9)pajGVPzzyr<>nhB8PNn5ln5F1(al|Ehs3E?fCB?k7L_<Ugjw~|ZRcF}VnRG{;B=@+T#+}gX?tiBS5yTnLA&XpCc8UqnHl8!gEJje=W*wN|lQGP<lX^eI&34AHyR^5~wd=J*uueX5gW0PkWzN)>pxl%Zj@XL-$ZNP(WMc8X^dKK;?yd7i&fC&L4w0{6TdLqc7slXz$$_BNLmLg2)>RtR;1H-~RT8F5p3(8Ji!blGDL;_wAeD~SUNDUBsVLh1+vo+y5Og&nu%^D28xhlbcs{3U#Sb2A4pCnIAt##!K#=S^fwD)0-+qB)t@rI;*Lq@<Sa=Q2od#D!q9c2=K!Z`+E4~eXe`H-1I@_4`az6bmtOY*=x;^7r5njG!tZ%^W)@DWe#q5(s$O8U&KNuHB_xrI~><5GDK^hH;BG#3i59ZqOJ9#W}XQbOeh3!)&VKIb?0IV=Yj=h>v*w^wRH04;c`>1YVU8_Q-@r09f0WwvdFRH0w898tX{~OkKqOW7_^g@v$*8vSFx3T&$vyb2~2HnJ4=pbXme~`TJiEV773&Y4uEvY7hZ)TX8?~t8_`GSMGGO+~dpnDguf%2QFtjIqiWAliS#-2fW1lCI63tz;GaJKxbJ~G(>1iIUq{FXq_yz+#U=}QHZj=GsbNI}WB1PL;JIYTIp@<Q*Yq+FyS;>Hs><znX|7}1fn<n2H&Mh?UL^qnRpgkSiMJ<qg_X!4YCRy!{OdZENiEe`S&eTn+K>;w&mE@?wAUWlO6%2+@^7psl`D;Rp=aiJl40(yS985-0GVVLl1I%q3+B^FsI=0|@PYKW8HVG4e*J&d3)*L|Q#i}*O9^DHO+6EKe5_#x7uU2YxB8|-k(BOUefx3(PJCdTmZSl$u6$JHYVM7!B9<Nom?>^jP_@6l<taE^c7!vY*ehjCAO*Gp6#@)pTRYKl`YeAl20ZhFpnV)WE2r&a-l1<iAY^fv)PU#dxO?*~UFcEE-eX=5S2HigN_|8Cue!2vBVl|tU=Kc}Wf()g;N74>@D<AOfg8Qt-jP}1ggiXSg-73WNQ#Yw;-@c0jwR#gd=+@Ky7EBHDp6KLRs)K;E-TLMU|%ngBj_H@JJ-(|-DV|0<@bb^pQSxF~sq>kfbdzI;X%?<-LMLImok&|}H1$-9jf^#BcVmmc6Y%kOrcG;8vdH`qjw1~`lm^-Rb51MfBWuovv7NXGoc60_jQ`-(1#vs{=D&^~94Mc9Pki(PXbPU$}4n|f-%Qp60A_k(>=&c57$1KC5%Qe~a`!CSBlpkG8b4s?ve2EPhzxS8m08O-);R3B?4r>aOTbawkn_yURT|X^BOp=(sDi_mx76m<$jCS@<Q1YiY+zBe%qwG&f_<;t1G@)+wSuPhk`&b{g_Kmsdo4@yQ&{vfYr9G@2@w0TwFfzpA111s(yH+o#VEi4xpUKN*($O;CEiw3_kULvAD+^tIemz|#%8@<Z!u`ehQDkKRlGcnhrJd=m-OIRa*AH2aP6ou5m=zue1kgmiT~^=W*7eFv?faDHI#YA!LjcqYZ_>3bQTJA~%?l@-wYQJzYT-nN8WW5a9Kv5!h4?Ig?z9BDK@<o=4D?$2B>n&}EvWD0ncpWm!vg?=dTf%9mh1jsWIJQBe=It6<tmbgw|27J3hEQt^;9wXM9_b|ro(S?|4XpSoy`SM-Bgw@CLle^2qh-44VIaN&^q)JVKx$*xCSERMbX4DXbolfcS)|RFS%g%63kl>^1UUf2};7^_K7TYg||oWf$pSC?53@V@yS7FpG41D${a0b+|srTS#q(gpmav4<2=RclKR{fJ9o`z1znp6q3gp_GJINJEL#s``jnH&=nsoApO9~YOecCM86t$pi*)2FzL{)6=?Wp4#2u%Zl)IOw$EGT(+K42gw-R$i6V;;<tS>|k&^Yr9whS%zP$(WvRGL|?6PtsM0mX39Noc-FzPP)*ZG<<i*96flte<hd4t2S0@zm9=qE+Ce&e1AZ{8P?rhAGLjc{4vd777?}EVM*SpKaOybd^uSn?I^7hom-o1ObUYHhM}Cs0&Ks=7lI0vYJb*l$Bkh;Mc(r^;OMfAqd~#RCB12N4G_8eWENSY=~k7IemG!_*nD*Rr5&#EgEG&Cg)gY0fhqERdy5UTjxa8OlR1;mX47u{L`Z-ZX3RJ3?;htmW5FP%;_KvyY(Gh>5Q{CQs&a3@dCAwx@*`2*a;1zzL$LwJB2(BMzS>mn!%tVRK8n3O+%qAGOIJTJyBlBiPXwWh%zlz5Q?3#{F)$t11fX&YWbBrOcfa5wEhTuc(<0<C5UV7j{}j5Wf4ajv3`-Cu|6aaXC7#f#$uHaiU7)nhAMhVFeO|C_I~o^RW>>ScD^ye=I~t;Bm8A%j}+2!s7Fe532Fb8@T!Jd-XDzHR4tDEIK{Gj9IE0c$*NBB_K0?~s=jEem6QW<aWV&SH<Y0&#lV=?AgIovRQG6}&>eiuXujK04lN-{!2D+Dx;jM#0d2qNe>J?g4gtvX*kxkQTq;Hgu#I3U(z^}{FHC96vu;seftGf)N%luWqrkPdO3f^P`5YsO3b#{x;_xj61VxczDUm3<`Gip&Ve!#?0ZZ9SV8TYWPF`fW2dkZTqQLL(h(>Nlv|zw92S_|;%j^#wGGJ!C*Yf8moqdohTj0>fD}uraAHvc3Nv^O<JK~1K3R`d(zI!k2AX^Cl@SHbz7mj_bVOpyg6w-<lOjbscyDXn%4S5DAI9-7s1PsrS-YbWIQ!nD@_ARc@8;gi7_Oa*057n=*qw;yo_-Te`%4R45`llOG+XdGw9{ddA2C24y=Ewdx{1Z@rr&L~R*sN>84XD6k&}LUDqJ27IMQ@E%OIQ!z7xd+sZS?>E{%V2uR<DBFN<>}$3ODp2px$L77vh2KL+Bt8$pIVMC?_AXGdJh<uyYWyK~zKibBfij-;kV0T>Nk*n~306klL~z@@0wN4|RsNq%J!)3c+#3n*}Lj_@ds5sPnKR*x?{MqajaO6be*0Acq=M8n-qSu=9N{J|HN(lmNPK4|#thyz-y=sHI70I_&^)rXwMMElxT|#WY|V`@f8sL2NiKbeC+eHp6M++}rL8p4K=#;`x)1l}WWCy5(1e_Izy25X0#wxJU|~qq1U&EI?@}o@;6THOSliGyP^&jmaRA%2^9Oor;*2IbYl9_yM>Y2r<^)KO1OE$W7PGErdOoxqn17p6@EAMffzEPxuUG)Cs((^w2sD9g{oLaQ8nIwxY5$dO&8HM3m1<j`rpP&pc7?j^DlX2qTyE5-cjrn~OI=^ZrUxMI27w2s2yk_mj`x-%)(k5c@AWW#QJl24YI5magfwH=0oCR^GgZUPph-Zhg%2ytr^+2_FAa=6SxZYt-6=&<}=SFEEqn4qhEFC)3FTS$Y8XB;U>_qBtgXjG+6D_+Knpp{OXI!QqseP7Mz{2?Eo7M8#!8GH2beE_79P{}}=+kYbF!P^${^vk?||)^YQ)IU%@P;R_-yATLe>snQ76k=7%-h##N)um*8t*OBYS!sEdM*!KjN_GJV$i*tmT2OO(4s6$zm0fs!RDzXBmsr-^#0O)_ES5gFj6_ja2V)o6^MhYTtNG;pw!Aje_f+XDtLp+2@0*?0s^|QdzKr3rU_9Hqt*Dyxgi#Ky40#Ha*(Z|y#t58WcF^5Zn{kz3p;+`V~^^jbClt~R9I2n!`;zflj!pp$F?8-SlN$@09fOo^sHYvyV>uAM8kV}sSlNlPUX{F^e^e-=w9w9|IcaXA@EqyWimDNb}+j{*C+-jMD=VDoNns!;x*7ThVZdvPltZt1A-i+-pXX*JXlgZKqMQI_teGO800VY-(g#C&ws9F}{B$F<lowcrU{y+=yT8MW3wcU*&vIAEIQ1_5DFG!MkZfYIVi;%PX&6htF-)XT<KppBuT3wK~r#XyDsHSWtD(0Zt2{BYIDP!umFV*<-guXWULpDsG!Xfl@(q~6T`1bILoWYyFfyQa8!Lx2!k2?!oo3yN^I;KtRN|mRT{E;tARyq2d5C*+2B@-YAEx~I1)SFt17963PQEmBGAg>56<w--jMUE2qpvw%I1u=fm>~d&ZiC7e4M%n;Z#uoHl^2RixyII7JEq=Umk@vuG&$hXjPvLz^l4Y&?)IsCNE8kWs9*t}Rn?Xo^B19-ARyocBaX1IsQL#{Ftb$;#HAdyg_+heG2oj=lTv=%j6%^DcOpe~6m?aOZDDM{}x*TDHkgoHZy!dteJsBiA%R95OJ6Ga<KV2H@W}bwaiwZQPm2#RZIO3ih!X$?k$xrP{x5rhyL(+LWZTykk04=U!g`X`QRSY)A$eXM?X1~sxsS}i(9&R`>Y2QNr^L{c&=LzW$n<S>gduNZln2x-%9n;}z9mG3)iE|7q&L6LsjyqjsFb|MvFunviy5Bj|p?i}-IiL?<gf$(^azW(%iHJ|jL`Dej8Gm+k%2B0BdqytAe+Z{2cJt3iK`}O%lZ{q1QP}F8__GY#?KiABT%~N6LWXFKTMfM7YU$8pXbz}lZCR`Ooa@CphtlbA0?P4X;*_iobmGqo(t3}+sKal)745ZHQKAl_|3m4jA?o1G3$A-o0UJaenW`ykMa61FOWRbXAYl8a2?UzK)`3_7@?4bH*E-@Mt)FKF8}V!U|1CNWUT9{#)kI89lhYB}v{gp8!Gey=s2Z)H!==5<bPVh45I}yGt{?0bLh7#ks)G{DD9JU>?m;OU-L&J*C;vl+(%OI5Ac@?NvXmqBkU^&wc7r|d>dmNNde>zJ*Kpt2L3#0;ZueFIF|h0|qtIr3&w5M3A@3^-J>CS?5=;aE%=%cgtRq9dLrP%0{EGY)+AFkV&726X5Ljk9+D;zPk)W0k;^2_#&ZX)mmy%j-<=ec#-ZXW%fnr#5sjpmIN&wT1qy}@QFu%<&$5lg=BFL@$tGH%}HgpZcAqDfBS^e;U(6)0ip~Bs|aB_43+4YD;l5C|_1%qOHQ`ngeifHY}TO8>36YTUcJ+E_Mx*&fdy8%|do+P;elmhE6AuC)^*)s<~OWuagl(x%;8gToWd}BZoIW+vi6ekN`(jI^@-5LDOYG3ZG1x3o2n|U<m1ek&j8eG&)FDknTXH(CS3N`%5;r$GdXCe*zgK6956`dp)EZfGPk;-;(jMdtOiesRHs4|qTwBkYA|B8s0um9Q-&sqy?ZLv4+_!``K{xpjyEtf-u1s7zBCJyZ7F-?rqEo}Zmq~QR7YjJ#)h#wXO>onD>RVqWMJ<MMvYP`@uiVF<SdbLZt(JSH904Pham1TQ`_A4(+!lQaC#)9Q@5_Opu%}{h*S8>$`DmO1Y2#BpAd8%w@(6T5WZ9a#Q`8l^iU)%eZMyCHb;_I>sDveL=BY#0qD$|_Ghe`5t6KU8TJIvwO68TV?vYu?5;hQ`OPv_&o(qTl&2v?ADvm+=6X3rOIWY&j&Jw#qwTjw-<f)`<6!rsefJu|t0*TNW+UJ<gVE?hEQnB8VewaPbffks)&LXXa%2<)!HcdMnBOLa}6St-}JIz_Xt*shD!n{!w*1Q@LmzUp2R4P0NW%6b%t1|iz;0!+&fvW1N{5{J2MbPJiRu3|l<Sud&pT!#6`lf)-^lZp>tG79%sx@ka{`JMFTbA!tInQORWGz57<F6efP%+<=o62kXPkW3l2E<K=8y2_l)jemTA5^!$A!%^xvb3sh#153iCL1MdBHF@#o(bOBPhBb#W&}XjQDn&{DiWQcI#1|dTupFMtHP0_zg{4=~NuF&Da(BUlat;Y$xEcR8Z-uZ^M#LR7R?C)Lqfjh-hHd5|bloBFTvrhby8!IbALb1$y#uOJB_Y+^2E(u~8Pi|Dhq2uK7u27!P60nmb-(#19pGckMgI;yzVzz;l!Omj&$>d2rc8KZHITwK5p%wbQNW4D2+}-JfVob{uTlB_vYLmrWayxypWB~Ry*d<ks6MPbt-(;nJH&#vp63+9EQeKlLKNEV+2{$jh<b2v@1j%+h-N&A8x@Wi*0|JDn{LAIm4iUoA+KLqh!Y?X5<ba<Xm{s}j-nS3q?&#Tz?GY8V-{NyKz5+ezRh70t5b)C`^=3TJt?Fo+t9w^I^1b%KS!rVjq;hhh?Jsj-loVE>vw@za;Eg+Mb{d(@?W@D=&m6$6u{365^V{!?uqxTigijKcjs62D&__%)E3dCx`z)^nqd2<lkC44{ZyFdf-X-JmlNUC_deJOX)xMNL5bq<S>QXQ9<rFukaaR_W$PP!BFzfCFkBcpj(k`g#KUY=X?dj#+Q^2YI-yUue=T!&BVyuy9KJTnXWB!YWxlJa!|)>UHjFP1_P(CkPMOk(*ni7`<Z#KWIYDwH)Ct&br!c(bZJXsVB>uBm;=-ZhR{o#)jxKZ(3&Zormj*`Sfs7?&+t<I0t|WPd4&wn*G|$NOk4(S>qKq`dAI%fjD>PCHAf8jmqi7H?vP7D`TGE2Rq6lv0s5?QzE#<ZZ|MrRdiJ7}SC~FV=2FiaP0MP#9_uzTzg%IOfVNX)WBKqF!Q3U^i2YX~kSQM{5C&)=zQZm6iFqrR~b}9xbfFjWCq3?wdpw4e+?B3O2jYUn@sm@WZpW5UL&O}Jc4{1MnD*OR+>}|}l_LpNIA_Rj1UI$EW3H^2h<4_f>cA%l#=#bmLE;42>UPZ}{_JQm6WH<6-{vDjdW+2T;A~djOp{5AsmZXAVbIV(xgwBpWR3GKm^pUn%>3&>ED`T#yz{_&03iB-^*-?IRPdd<05xqQwL!K1cd?~7ry0SH4>6kWjFjz#t_enVe0#8b%v52$tf(I4DhxBBy9%uqS%8htc;1=Ipq)}wocsSXvIe{mVr`b3Re>;XQY>qP4kf$Z^KL>z&+If$_x6Ff{fVWuXW?3U>Yz7yWUWF}`-^`<`SI4!O=YYz<|MYYb()S>h*?_H?849JUaaT7Ht#H5Avws;O3gnT}6~OG*H*RR1lz@49k|&)Eg(V?N0uLw89Q#lv#?Z;gLH5DfXvaiJz*}oZrA`QZTVfa7O((vf)nvM<)`M2KvhlRfxH6MEXuDlxlTZpvt+=`@pmOTKEvcdFi6K)KBk(BEg+`jnI##j^(rsTMcB}h-$jt+x!xF==#HR?5B~{-QatSs#1VoKJ78dk~sE_I7V5*mjZxsvX_eh;umOTPdoO}iSe5SCfftMo9TfmG7e~OA#dn!Rx!(mWhG$gPh86!w57q&;E`xQBaVx(!wP!j|ccrHWrd{XRxO)X@|nCsO+O*rf-;xrKqAS1y;8}F11y*F&Q2&b(Dx~whgr3;&;pFkH!j00<qdaeR1g6HIa2gM%!mQi9cRD{c?eRwVKI`G!$uIek<0zlk5b`Dur0Gv)g;&k*m_7pPn!oWP7<EEs&{eC~HyLZ&R>DFG$R@1@n^(oNnJ*b4XxoPkD_@!jf80EfDpW|F>S_9ck_mQVEKhkVgfHS#3<%pxPD_Hw-CBq$r=%d#DT~Z8U9@c}kQQ{u@PJ{(3W&m-(>D$L&I$o9_BEdYkXiBbw>AQk@q*EyEVdwy_|8g4|Bocccqm(17q)yj8S4Rcy0d<%_zjC+>Ed`q~X}rUKgc>dr%E51nKhj1X=<yG`LtGd?q=4=Lqrt<zDLoQeJlcO0E+2?MvHjK^(oAgV1P=(9Z4%vZ(!SY-#X%{%C}(;kmeul4m7?-Zyn2QcH`~qGKh!%+)^I3oGpfNyvwqu3Hl(}0d^6A>Ks<t$Ey5UffB95yGFn8=iLbz%N+Fh{={S4oJ1sJxk}8u~BC3#T<ivKAF=+{j@M;%qkLX<01Lzyb&!~K#0y?Si9zoztrl<|@5Mmez_!8}6(Ci{)g8N^E{<W4Lq9!k&209j&#efQScR`y#q3V47VM%0f+8O!1X_Mx-0T^S93Ff`u0ptPM0nf4SN7W8<9@A)4<(x)`3q^M^_oNX)ST#79qH(&ZNp~JGGG6F4MJwqft{a9q93~UrshscAzMp6qS6%f*ZM&f4MD0$ItxmMOETTAUCr_icF_837e4<)YA9v4o!`M3S`EI9aGD>qrOHtlrSCzX6)P_MoO{_5(rDQVoLAlMgt*kZOXjA1XS4P>S36-hZ`eYxQ4agW2my)t!d)*pil+wQL!uBM!AyL|XTlpIsAZ*udOzl%Q9V_BvBVOJQ2OU*v9feb)1x@^6X+4Co31nGr!9#^a2809|5E3|V?<jp^#_77H>!xsTR~0ZEz}hFN2Ebk%aItDQ-YI@dp}%v@73EUtscNStN!ndSCd#394RPsY!<}Lk+e!Nh4$odCX}P71q)3uFok$Z>LmW_CQ<bWM12;4@(CCqOmU8MU#cuYC3!QgG#o2rtr619ZQS`?m+>EsgE9DSXi?cAdrJ+ji0H{+&WwN~J`n~rNx~1+c?p%6sZgdcU^rF`m7fG10EKQpMe6x0}3u)Rg*lea6Jt-x35ix*Xg|j?szQ?uJ2Ok^^4h~w@0*(Y725=A=1sjEihT5=+$N|iM7X^^wd#AxgQHB8o2Ly`(!ve3hQ8^d^m}y4c&+eF}RqlE~DNkjeb$*Ub($9x3Wq%0?2>Wq2NNAT^zLxXlL%NaI0m%a&c)-3zRB;kxSlVbEtcWY(=ZydaB9Q<*utX0ck*T5qZDb*6EH&if_?1L?L@f)kTu?PrsckI6k%b`(tCNm|Ym*vc*-2WEqy#P?@dhGbet5t@NYg_D_lw)u!XTs_wT(uRvrHY!)3It~af_u{mLG!nd5f`wYh%@2?qRZuih8+7(-kr`M#ow@7Xx<|!=iF(C_=3kN7J~Zy@s7?%l=r?EIYRY3ihN=w3+AfCaHwgjI#2V61Gbu-}}v9-%Omb|544W;CnI?Pt~{wjwIkz-=_kZ2!G&1BjDj45-2WhKcDI2!Rwd(jTQ91ILuB8Bny?$;6=9)yl?2%`||He(p`S!_!Ra&k5t*TebYSM*IY2_CX>Y7tN6h*UHi{HXka-qmSt@=7#GX>r(8A0dydiX9XkR@Gvaj8-|Wyjlo2Grp$R<so_gk!c?dsZF)LU&QI$)eV0h6nidZ7iT%I(8X;&Sa>c4xHJcFMzn5<}MXiyEhn90~p;BJ#j=?t#8cn4t<ilk7X4VA4b=sF#jK+zrA*{%5Nr@-qDVW-oPE(;zDsT#7>hjQ*OZ#t?qtHMbgo6Sc0%<}8^m-}^H9E!t{)~(0nshng#n-ew^QJreY!iUMFRu9>x2M%|1bc7-qZ~#X*umFxQpaBpLfIzJZl}N2fM5+WoaM&aO9t)vv>9H^IqLf}F-KCd(*_M3Vk%(EVG+&encrNgF1PWka-+!b`&`U&Nql6-`vp4DxNVYlS)o2>+)7ioQrIP*=?%elSeFLGr6|6x7`*fW2$)(TNQpOU4ks1oT7Lc+OL|0Yr?&XFcrBsHr4bq&a^Xvuc8cpY)tC7f}vBriqc1pwJagqmh9?be`kNz;jfH2Jh!yta%Wvm-NoU8+2K=`Q&CYwb8fnX{yAc|%c7!3PM_S<!F^{la%)Tg$+<l_;rU?~{g>`Hn{)y;iZ4jU%&{z-Z^5J!6PgY&_Wjr#M5)R?{QN2PlOSm4Q)m1~pfro7y>v}wPC)h^h`m!B9#E=yQV6hEF`b>=QrJ&}~po9{Kuu^{G7!n=;BOGM#wxQ0SsFO=nVUDCk^DVKCvm-g3?jmI;&$WW28YItUds4%ECir8e^G2qSMr7<EstTvlXXWv(#mHc{6_xbNMdhG7_-u;Fum$AE|al#1Wln)_{bb42hF2$K70Tr~LKk~pUIOUYh5sR0!`Y0>v?yt~OC@IegtA6q&t*W090?tax`Q(#ToZY^9P{D(-DV$F!_w?>=uH<+Bd+t?@hf2_=k`hLL6asdvE)f2y4HbJ*P@qUGw1|ia2Z94Zk!*v7reNZ_9L}Ot-xJWJd@`c<c-SKZ!kKh91U^}YOrGc@P`FNJT9A<WjRh9}m0u3F6-pKs3n^0?C8b~{YCo+$SR9jqNaAbP*^O${K6`0YMcejVBt>sqS@y7pU8YO3SPyBZ25zFk0)FVRm!Z#v7-^nR_VkS`|8-LtpNHVP_z^ZEU4JKf&J3K9pm$Z^2<AXg%CM>u3*2CV@+PRfs=^4cUM~VrzS84A><0N9NX9RnQZtZk5-?Fg_$7c%NIsKP#ilVjS7_5WA*E7&f(rh^^rsCEFV0xULMbb80X`^Uh$JnHjIA?la{}m){zsAR2eNOX^+f9ilcYUEk5<@fbEJY#k|VNH&b*H^t+ltam_J8n5;6>BwT~+|veki9jyd?W>mzCH<1uv@s8x^z!UkY}pcH&5-J3<HUi~JH(TgI>VvA*2Zz3Zl4dbDNvD8s4Bs)=65)aa~?zE<GL>wE9hxo2zJGh591D!ssr1<GA0w4gBKmZ^hlnJEKU@Q`eL}{QYelRv+4wm~o?MR4Zp5xW?TJgIyR6$g3pm&s^cf`UIggYZCg8c7fL<fL*q4Fn&Zzl<ZRJFn&3UQw!db7rUr8<chv9=`agRSDw;cWjDyE7IBB9Y2}B8;1~paf2JXCwjw^4~sI`pv=sNSZ2zj}kNBM5+!ig(uh2%n^ffZlUw%7}vx67(=Ke3n$^rxhE#5T?&b`f$$+BD?!V{BnGwNAS-O6E{6nd{I#<ddbQE5x4b+i>IUSsB*PezG|7qS<L^1Q=Hw~I&XOVvAjN1k2#3R?a}^LjE5VQ{M$Fum?a&M5);x>;2e{z1CL|;ubEhlnt2=y7Qqvw19uVV6vz`^4Z_v!Sm{Z|<=!G@A!Q+ROQ_^Cag(&6gg6S_>5>baN{!(o)4)T4{deQ8r++?s|35Z5h{Jly@g&_|!N7sN5*uDY@eh9jw_M_a3(dSehFv7%VL*%fA{gJ<G8E0x=rhJ8r%0UT5w8-?EAOkA3XJ(H^u^_embo49{T{%<O0cC_OUxj7Lo+7%{LPx%4Yyto#HpLL@XJ%isA_98?1eABfvm6Zd)7#2I4<*pbh!=DMb)eKB*00E|5d=a|C$kBRh?$aw1KBv|=pvejGW3?$zL^YSx%H}|TAEM+l>@l{03?NcSWM5<nV9g!ZJIyH^vKG}8ymvQcxRvvfCbM2u%%-{77FF1!2VT8csnQ{FN{o^W{6)qPtC)Ge23;<+U8y1+cU`x^m4Ss2YBT*4}aQByLcLe-#AU33I-m#t5T8mq0vtw-F>9OG`1NKg$BNN__RSahbLF&FGQZSVHec`LDF@yF)@`W-NwwHafNTS5(Zn@MdISu7l{6dN|5b3i<dFE6$o!ZtLW;Fq`yz|pxGAhML+Aw+{ww<0<YpeX?jN~moQ2!3It3F?RF`kKZsy7z?jLGh{D+Fns*)g`MK5%9mL{1Zgj-xcu_H3Hy5WL^2S=xodBFC1HbWe;*~T6O)>(mxl@j}2Cift8r-nfDL7@BLw7sn5awZJlOPBfnI3~_m;QS9X-Mw>XiOST2{hdU)rre9D6KFa=F@EA*KOB{D#5N5k*=~V68DkvCZTx`{hR@_IESXmAZ|arbB=%YRydq@kB?dpGiMm+Kc4Y0ukWXqI*YyQ9OI3}zgm{yaTTa}rkf@%Hw4}dcj=Mw;CyO1Ro$a?>r`%#i63cE=v#4hvPuF*t_7OT(cz^Ua)sPR;$sN+v?Z+{taS6x?^B-%C)RB-x>RNW{!1VH4q<aizI?CR4Prg}V-6-!$da~!CYLSddI}_JJ6|Ib39j>yLWSkLE2_-4b~B)5DC7xTR^^eWrsl+q7y{%PY+s0GNOWx8@yxr_t_xHGn#_M<h?TkHyUtkDrY~%X>80loYnIOSm3F^b-Gxg(of5_L1ic;6xJTCIF@>mCi2k~Z;N&bgZ^x!P0p}`lGR}{qG|sm{@@h^>=Hf6TzxJH&V~G@CPug;KXG3?9#{+$_H|FkJ5LU|=3%vcsU~C+`n*(g+6w&$4?PXG@jH8ZY>u%MuyJK~{kOsA$x>SGZC9kD09ydWE6oh6G3223bHut9Q8%<~`>mfq@*1z2ybvW9O_(Zw^@I%`5c2O>*JjIJ}V89M#Kv(iVwC-_rFMW#!h=BY_c(H0_X3QcwwB`FknPb@z*)aXX+u7fWQfit0l4GG39;u>EXepFjHcGl(h;G_4AiRN!tj&K~O<|9abHt<cE-QN`#MU5^mUQEahhUjU!#}k`Xy%&?wQb8hg+xiu;oN0%DVml^D(Hm|BsTrHzW`W{z(~%aVx6ZW4bsRDwYk!5;Sn;XQE$*Q3)(;(3n+&obLLG<JG8nGzET;M4jO<Twy$zqCb*o5MhnR?QYN{-p_$~&&PGAonS4^P>{MD547~8wg9*?MTf=Oui8~6(P}J<ELAtw?dIv~Aox&h?{_+Swq?{YaQ*uIca;Xvt0j$N-<V0H7&LW4`2nzZH=5`>g__sw7pM;j2^<)hgCQunfW?z5Bg6)Ef#kKgWq(Ts{X5kqoyix>{puhv43`xnEEC2z03iv{>q+NFT19EmH4v~{oBmrRu;W!ulz#uKAIFEGs5`~6x6iG{*Cb(6fSr>tTXM@;=DTlZd`Mcf=HdX$F49}x_YT^7^xD|9L)4TAI<PqbIn<2j`zSqflcwU{<UQNSDjMFItO&yXTL!RRAr4$UDZq#U+Uw);Hxn*uq)1-{(vb7PWP1?-Gx>&mX2uxk=jO=hR{BMs9l1EuEJG}mo8|Gxw1k*SbV>ceo0SHk?EJ<=dcLK9xu}-!fkkpfh;v=sB#po;8y-J~eRw${PcJJstOh?G8z)4iDNS7unoD-Po>^ki^r&;>W4Fd>_{hJNNex0Zp-D%V*cPb+upzxx3M$i_Fj7$Dz|HY+du}hMPS&f7$%wzqViqG3*@lrh<r9(lHRKcw0FQMCXLb*|WcodW*Z?JE&5X^=yoARTm$k54X!&a~JiDCb=R&>B~N<RH-e9LsivJK2UBQa9EH<LuPy!G#V>q0|-!znrIui>#Jm5=UW-lkG7_SSN@z4iEhBR@#NjE4dZ@`eo;>g8e<ITA}+<)mQU!n=||GZnLmC-jgM9B@}ep+NC)mW$|a*+g?68dLun6Fh(U6z<5o&P6@Xm85J><umWqVLsVt6WP_cM=?q!?Ym`C<X1Sgh|;XBn?)QxM@3Fad#o#M4!dypRrl5cfbaL(yGOq)83<4+CK`zJfV9Q5$MV&fBNB&yZj(c5v2YrdNm(D%6|zrMlGwzw1YL|uGN}`YG|0~)XhXSef`}s2Paa@lWCPvS#IxLYAVny)_Z=&j9DoJ;QQ(?h`^^~kV>r~m@S+>G&bghlUu@{iatg7`%c=Pj@v|i9$ON^F-_-0(_gQ^j=DN+&=MItPCyxWE25;!qUHsB-aktX21jOK*wn&XuXGol=i5Y<(RdE>VCT?P7!I<Kz<KyTUQ1CJk%CGIY(}dg&D5t<1H!2a`DHzWuB&2dbjqHpFrgW$+k&~RJtu@|{<l;?!s7i20q+pLAk(~wfI@HQEyq9KHR(QOQ5{|gS{C+_+14eTi38j$2OVN0X_2)qJIUtC#;^p$&Vfb4kUa48}Cf?4=iZ@?w#gp2%;zfh~FY1>JaS*Dy==R!MFbEI*NY$tRBze88VmulpmT^K!d4b<iX@kyuuwDi)>?MK1-DaM2Q0S_Fs-;RH#|JLE5<ca-iS(UcYJM!li-OC223nf0CCmd#st*ash)Bj6BAPBPfxmPOPu4D35Zn6YEzkCvd3EqMS1FSN6F<G>)W@a%5W@jm4eV<?rP>QRk7f-*g*Rx^Pro}I2WSh67$h2><f$7t1j`vaZ{+Y?@f}+tllvEyRK|)jq~}snvT;8C-3!{VR7Ebv*s+V??JIrRAPtwy{o=biRr&v9Q1_y9jb08Cc&OlizCwF<iMo?~$V?~q(9NXy(&Q!5dB=P$EY4ccEVfk-U@$LeYVQKp;8Aqlt<ce;;L!O6fMZ9x39be<6}6sl9pY%lNn&EiqtFb!zu5Z(yQvDfS%7{a!_I1%(ax8g<-Vbs?MUUUpe6N4xaEpU`cQc&GJXx$GkN!^D?aqg^5%cW7Vd_XfIUJ54~_zl+5u`XpV!NC(fv}-rQN!`VFo!F^6|YCPf|wvZ+B1<$UJjVZK}Grh4m*HvP&!K4O!R=fMcp|MyW#%^bN#95~byeX4jn2R|kmGlQ6+iZcirP5M~MGMwq>S1ezNUE_7k)n6V)6FjNQpiokU>z``56(wM*UK`OuqfJAL5iou&xL5R-tfI*AitPDS)(&>-f(XK+_xp#Wi7)u<KQbhnvDT)eJc;B)HqRtgz5_C+V6%Se+Z?5uOaDiTXKo+<<oMY`it8MULrvF%JY4p-SOT0?}U3(`jPEwydNWB<L<q#I2Bnad~LJiBFM!kpnSoYe1BEZY#0?+shMg!+TOnV^&`~v3Ld@WK6&6ri#Uk^i$T3R|71NxgpO=5Y9>kfsmkxCR-O)YC8fUq)PTG2rIv6eSKGU_JDb-_4d2mq()m^8XGQhuLAF5hsJf@zU0bjKny?>n=4bR(8q^Scin@9>tIz+Uv92-%sQf?)S)lt%wz^0-xa_N3{4U<j>FE91;EoI8{c2y6ObMBlP|4N1qs2p3q22u0C=bGAUBQMvsiM+|J<riZikeh1m5R3LS7QVGhKUA1GHCs8r?F0H2_^v9Qgz?vJiRzR1-<r@Fo{h{!8VpGBuJ^<ab_l;cJL@81NSY{84;_@|6G>|q)_yB*NpSlS`dZe2I3kN+s=l?7#;ltc;%J={q$s@*d=gF9)M@*rVk6CB61QCVgc^_Pu4cy%V3Nl1XyU{_KH$ug5w*Pntx-epv`2kK|00Qc^G|0S*{$|!7p48TpQ<&O1P>G$m=mcH2K|FE=)Kh_%Qyn}Atr2Zw<5YW?V9rt80PeAAGHEUp3^~@5nHfiH3iOLWpI$QKNfsW44S1Vl_w8?$zlw$!<0;qvLv!|gmdbxxaOsV<r%pimiXp#ij^C-GNvYzt0->G=x-WcMyMB!qLA;>s&u>=3Y)KF}20yi)rMB_$SXql>2mR20?4#cJ3}nl{Y;?Q*@kN(jm$O+HS_CbO%uA}=BsHj%A?U0VWjMjVsYNw?I3xLW>sm?v&<WklVe}0|00~Wf3cu9z{c)4NL&kLYJ?14@q3xqYsM$ST>&cl(k0cWs)kZ)ZXqYvRo_kAGiC7=#3a?i-V=%RB^K<=$KevGax@GU-rUc#k6vO4~7}RTof&nvhU9dy)Nq6-An4qu>GLVob5<BxcmTq+tJMe&z)+qpZaDi`NMZW0`0#{meJin=#K>2Q$QC9QX6zSH>>}Rq_Infz;0L0jB7+8CI@%NY%@-uee?uI`R0Gv^Q#~S|$L$aXy2!=}{n2X|^lX!C@T1f6^xIUC)La?--5cPgg0k>LmXT$jMlemH%%Db=MU<w!!#EV!pti;}AG3nTlKk0`=^3<>x<)f^s0@tBZ(qDI%|LF!Y(Ut0Z$T8I44Opq*M)+MWm}8DX=7=+rAJ*l^us|ABFDWSUpo7u6Vp2If@Sc7=V)1`2c*7ziU;_A?ibKRO?%}$S$R-&L(G^8r^jcZJ19eYvTP=CT(53XPp>i8*C~7bV_PiBK7}9)CvyY`aIaaaq8#=N^VbWVsiH@RbVYJkpWIK_qY+SB~;gL7ISL>k5s^p{{JC`evz_cPN9TYs^nK&<`_RGy-p$<1Qo0jO8H|N+^Tb@{tT=SpmArEk}H>JPka(iO(zvo@qt@0YrP>L(EkO!oe)sK36&Na9)>Tv;Ig^Nn;=2RX`6+OPwZ_|oH#3A@=v8HczN-RQz<mst;tYH+}zavV6s79>dv^H{zUMZ7wt{&V_q@!ZN)d1dBn1S}z>8)#FBzj~76|*627yhL{mw8!O^DAKvbLOOx7_xPeD+sa(>@oufkbr@@P7@9gwZ{XOR$&`By74O?<U(gqlyIY5B2DVrT>-*vt{p8QWA$HZuO}cDT4i(S?C#dCzHjv<D1MH9L?YqsE|8`zJbzbbCUwA|tgNP5REB3o81GvECtw!#9NxnXOSZM#*ut_Ib6aoTQNin{lfHhT+_!NY*#WE3?6y;3z6Y;;Mcpbjh;=-Cmj_`4-6sQ~z!tVktcV@RYT7x2CyIV!IlOY{+*vSNb*G&vF6OZlecX(VqO~6|G_ZmcP#k`Vg?O^V+^$lYO;B+%kzbc7=)IH-%L7*9$AN}S5!}I(?gPiYIYPP~-K<K1o2{_bN$bztBrp9eYBftzct<e)D}3*Z^<|S91~231;rhyHappNn4Hmq7zjY@ORTPJdMg~IS%OyotG@vu+Fz71PRY{e0YLN%Dj{+&)43xq$B)GaIu2_uq*!>|tf7x?}#b-rbRBD*al{v|Z67ob#0j@i}qZ>T%JVtc)v!NLNWHbCo6Qgju_TNMXH&#oVz&{+@(C!4Fk6Du2F=i|ZfrzL}6k=###Ne3HTXT50Y1yFJjoQt79h*$o0XwD#ITS{X_3iOjkCd_ikU`NUz!$_&5)C*PeITh>6H+V%H(|8md4x-!bHY)7@;u=VwADXQB#i~zqtLG}=auWlt*$8fzrYME2>Dv9Cs*=BfRwTsNrweEpeUQ#p}a@a;IsDjXILo?svKCEO^QYfSGLN9+hZnN;@bYwgK<l=^3>>3j-??b8u2zNqZ;{*_qE(gd--8#wDMHOhMvmp^F!fDsgwx<gJS0z{kNLTXM$g?k!yC1O7d)gAxuW_w&xPuH%nkXQ!D}M&ZLT-K?;A!ogWKOS3Q`y&hvG%Z2LR^qdMz<=I&|t%c*UhPHNHuoRnk+$Ni;mZPdRYYdXN7oYTSOYvz%N<Ud;LgqttJ?Hsb-)M*ir*Ux3)qSwD`MmI&sL69d+$%mt_-B+si2q^Tx)Mnq9>NErd5#L>M+#-n>cWdmx*MyI!DZ#BUTgp{hFC-oWaa=^;$%^&CK$syW{{Gc<(rX4q0#B_ME)!GlY|WkNY}c}e`thjr*-}Upz$K-x!$r4Fn5zm}4nudKtzjM`XSGmXM;!&32Z<>YKsOcx1C}+~gjWI(8W0Ha;n_vb5;zg%w!)?T^CuFbtM-~%;&2m<;7tbl1P<7pF-y_Io$Wo?h5bTWPeGz~gHFEm*+5B7iMfaOD(o+>DFyzp)Qc@QT9?(}rRh>==s*y<b0p5=bC%ke?p#r3CNt7PP%qe}dGdQ|0mbsG?^qp32ifds<4GlV^QDjuKzeu)fu+oB&ja(+P!((m@e9Bv((ts%n3{wo=1GvJewjf==a0L7HpK>?cTW(9#!8i?rczIe<w340r#x>CSkT+#fw~DjrPnmx!bgc{N{EcOT?Jc9D#^9wB~HrB`!b!DaZ~p$P$4b2d%Z+CB-c4OP|+{ThRk16*+Z2UZmytd(e6{@evR9`lT)Fz8>k3S4ueeWXjO0*Pr3q)`e;?qv-L=CGCh$~e&C!2rsog%w0rf!j1zKUr<tCN7VAO8>d6FM3{)W%O8$1TgIOdIJv+dktQw7z#^H<7wSRRkLwkz*OHNtcsTotXi5+t;Fvu0vdT5>My{2GIsAG6W=WiCQ4ZhfeFd%wVr6k7pD3uP8CKO|7E1igs;4f%9{>S(mbdJ<ikQ!|4K#MtvikBW%)^YRMTpboAg@gS<2UUBp#yFscfn+Uj&5z_7Enp>uSA&Zi6!qM(Lr>U$d<xJOJ#eQhN$+_$QP8$4wIoUG;e`}>nO1wdg(V=1L}EGbU=#+Wr?<KlUnjgP-dAOPZuinCwgpniu7<|}u_R*TB!25p37Z9PB&HeE&A*Gr0j*!R@jemeuV4J~A_jS%MSj=p<2<RVpl+J{6n?i^;c$Iy3ajGm{2DbMcf;%9)Z##<es|be)&KWtavG*x)k8v+L#ew8Lxq)t@!2rbUiGcpdkID|qcab&;bjl@ZP5TxK0!JY9raN>VlyMAd<6G3m#^Q*w&QjI)JPt*V7=g;fh+D=FKbsHHp7!YXLuuxwJ5Dw55rlI<uue)Q<jG?Zfy9N?D}9+L%F7m-`KGp9#oR9wif-%TgUMVPt`TdJbC#{s>UD%y?$~K*8OcmM4{ab<zV~4&Hh2|or*2R0OqEEedeZimRvxN=kP#?bHu0|y|vmXIhikS%lyL2o&7>+g?tB-QpoMyKa5m&DRPA8_=(`)&sYePTORPr9<^nri_dm|91c-37SseMV(xEGB8#EzhLLp^E?)nh<F3)>N5ngc213z$Ta;HwX81J}E^Xn<18l9*({Wr9BDT{-^p1W{M&^k85N&qe{Tu92{#x*h4ISqp0oN@<K_S6~TsJ*df$R#viIIeQ7nC4H6$Dg{pVl-A?koX$yHs`3rJPL$UYhl2<_biTTLQB}=HaE;oJ%fgOvWgxYtUL7(*)!C3<g&)KL{#R%DE(XwC>qeBQu&&XSI8<2~7vPe11HH@cn_Qhvb>*jyX2QftTxd3dBs+YEo+6sE&l=e>+8XOC5`><ihE%ejNk7Q<yYL<1VBAM2D_W6To`mssjtdG~ixWkOYZ1jr{`3*S|%4Ow_B^`*<Xqx8hfjWEiH)4lqGtC2Qw|=m<U}-cR<y6CxHt{p88wjug+v|MS7V%;n}?c_(upB!+Up<?C3($x2gzHmUuARhvj!9UxKLFk%N~k2ze1a~>=qQ5Vq_qn3q<9!M19QnchV7aw{1EE$B}l4obV&qdD6CZGn-3BKSUMC)yhd~iHjUzWgu87Lb&GF#WL!tx~N&zXh<fjG_$4#r9JwlXV9FA+ag{d}NcwkgDfeuG5PpS*GsqG9QlXYVJ0V<=ad5`TPyz6;?`50l2htG?Pe^BoZ|xjEpdu`CrBrPMBQNrGkkgDiD}o+!>}Y<LixqaV#%DHftqtBAyO{X}yb&})AyocQ*~47jaRldB+j3-bA4jfAA21MIMo+7k1gEBFP^ZX4cCg&CWobW#P43{cr1KrvYpH2&)y4jfz9t$pi{%})Ez3<|nV)l0swH_rzbimFb!J9sv<n3odLh9W608Nw-~><cmbU$W{}<2@1~@<x6I7c_+V%r)enS0I8f4jGoC?XN&%`Xh%e@4y!*9YcTE`skvW{)1-7+@z?{8KCC-4=LjWs9dsc)QEAqD9z@h1rR|aH?bPc3X>>;pMo%wfw6;`v#Tul%W&?&Im+2*14NWR=FEt#BeJ6W1qVE?esaKeirkzU!XWwV;QK7K$QAkhxTBKLOOQerG3r?8fny=0TOc#V<VYIEenDl*lS3dLZ1%EZvb30m<WA9)XFMV>#wv4RgBH?0tTY?K`p8{0D99`mUW-N;2{I;foOA*LJceX7N&2q{CTf7-EoYqoaO?B1aBFvnyEZH&=GZ(lp_5YrQ+Gj*K`+s<SdhUzTz=)UD2mBlHwvwbM^f&A$Ww`3909{q7_Ct|TL;^L(Q|-i>qX+RyRf#YV-wpZ7At5_;6v8Xi4P_n|DbN5({Z$z!O|tnizcWK@)oD`-qEYkNpGIuiUAn{*1Ltp>0K|1iK4rdT-x4$3E@&tKlE&&-<A>{<Nr1mE`o-qHyQk9gEA%k1Zh$JM3_(wTAvf5)0Wnc3Hzo+P06R%&_tH0>(27_KG698`m4D1@t88NARe@8Z2C^w3$wa>p0|sIZ${K7xRImGR-kqa41K-$tZJxONLHtpIB@>Y;H`zso>fM;b_Njl9oPJe%TBV{vzK9U!JHwqtTY2R2uj>Oe2r4gFH<9prGqh(AtP!SZY<m>MWR_(J9$F{W3i|;l(HE$#=>z76D|;>04sA-oQ;N?yu~g=A9#{!w3&H$<?QN+1psR;0FY1~9)X2ZX`5G%4c4$9;wzILQQ~i5L+1q04!}?X{_=PmWyx$*;+Qt-h)w3Dm=d}XpH$;vA5%%jSX_C=;A(bJ7%-S(#@8*P-vGdc1&^~7%_+m>Rb@hgRoVinL%w5j4EdUCxQ(#uKU`u=a5Q~Tv1NeNhVSo`DoDQZ+hNY+4F$%jFfiYqOSbSO{4@mJHkF*BU?_a09yuzuJnXR|L+iWdnC6#wL}u}L-QracIcj5F`~Y9!F;?0kK2gC~A>Ni)r{(NzT7@(tEnLa#3dwV+dpQh85Z%AAK$O%KR48s%KJRjh{Bp{HLEZvx#l>p7(?t9$J=@kX2;bM9zCzv!jmoEf8%`Uwnh4~P@6;3>Y0mI8q_77RMxA!%C226EglM!LW<s>9yFfmEar27h01l@>Q0er)3Dv?R0bIF@0OD*2P`Tlsz#$kNdWwx;R59HFj{L)l>@6LpJC{a)L=JTj6M@FjXJAAx&eHU(DSo8E3YP~tqkRZa?Oyq0c`9i@R{HyRVCw-xexP6;<2XBGi-9oOV}d;FV|C~AJ+M{F3q7~WQFykmZP)SHVRr!rvWBP$O=raAOXFw=FL+iV%(eP1jen!9j30V@E#_2C%!K2TPkl%ZR39+~=lY>-LDV7}PRq9~_!0u`Z{g-{jfZwgZY{D9d*!d@@=UOu%h8?G`4hBf!F~MIL;C59YySrr#qaNcNmw75joO*jFv}s#gI^+(egnb?gNpNZAEd78g04-K{1XZ8IxYK?u!3LVuP4{gRX(BCJ#M54nqu)s+bs<<zKk@IHwF1gfIv(sgMGA-l_ncfR=n3+jDh}Asd+b(^zgIymSB_C78s=Vw~|MS+x;lM?xjdAWsqJ)<J3h1LSQr@9+>j*<tA^O-a>Cc{I>_p{&{mpZ2}|eRIByr=WCS}HKX(CAV_4J1$k|?{2>a}b2W)mZo>W(!6he_n?8=`df9qs^g>F4jEKR4apjLX0O%!ThICF&BvUOFIVD9Tj{YOTCOhUSM-cFJxDG`#2F+|`a7GMZA%Jf$+GiA5yj_JD8$NgkfvN~59ngx5r(CZmFCw^;f-C4hExT$R)g_ow&+}ZyGf_UpJcUUtYp{7b2xXcSWrnB4I^|;s+DS68B{Th93k^b$n!zGq6{;}ivmK)Jx<YI+%T}SBn+i$L_qFqL{h`c4jEDL`{WF^P!e=a$x5(l3M-u~nQ-O%65w9A_7v)`?=CV*-5wD$Sfc84hpLp|N`@2Yc9Y$ODrUVMk+L@c>Gu(HB@P6)ZVH1Bno(-ohP?N9Y`zFKDe!p4DvWH^YA0M<=D0D=^O`csqr>szT20)E$i*h>^P&;j8Ua`+B&9t*pqCYbX=!OGGhT&h4VGGjSXf#>KB!$?2s7fpb8AEZi?Vx9E!~K?B%MBhXH02WB6}6;xsJOhn6U-x4{7g@>6KcDLcGs`knF$QLuSc=6(8wVt)^L(K60i`O#Rm2s3=gQX@j-A34n3a6jC{y!4<)K|rU^YO2IHCHflQ{uFZd0FR=H~io6w!Gvc`{Y?VC!?Aso@bQa8vTh8M8HD(I4wI*O#kJtGzbF+0x@#Io8kW%U{ES!-gP^nTn2A=l;|1o48L*duM_HP<a>8?(J;v<F0(I4b^_17h;%B1NF2h53<HnJ=7rDEP0JtFXPoYPsPkEo<h@py<2XF2e*BR>F?=9C}h31vvAsycX5oCwGH2AhT>WK=aT2hvNC=0tNW@bK8c^`%3N*@R~4-#G58NnA-1>?pel`LgB;v^=UHF4VM%oX5eY*^%5$2UaAoNaz%Pa3SLStHPthCm>-mX`^#Z6Q=xYKS2TYq-;&tCjcH0(QiK)sT1J0JU(3qnqK*x}-LJC$k^j(;u?CKkQ8xo^*#n?!#Xc;S+TyG*W%^nLw!3r+?LfL&l}fUa*h)i}Erl(p&Y``g?Naes4^1?L$TH|aDv?M_G?6-8k;-2MhP=AQ$!a|c3}#FBZMuHy4)DQNcv@)&yG=Zn=Du;T)5zPT3wjn|Zd`*KZBjm3O%*K;b9WJd=TfDY8)c61uIpbmPz5W}ea67dF2?GD<jM9*Ea4hQCcJexkJT!(KZRc<%(BV(P~YB8dA{(3H^(#e`Wz=?*YbJ@_>JN_Zk9gNoPM5Kv9WJV9G1$K%*q??gvFiG>>bu#e;;Zk?;qG|egz0&$$W=MFa<bKyutA%GlD%?FQ~wqr!qfy#uot9G#D;es=O{jxXKH3doZXPRPCl5zo!YTR-Od+Rdm=$m)*KOPi?1NDw%(XzM5X9D{<BbtZhH9GOa7>!4lQNq$W02=2o6tA-HG@nN7?a?E7IKB6nO8VzeANmGD>KR%7&ddoB>n3Jt4at|t_Axu#&5K&0Ys!=^g~<5>bKUIsG9{+w9qapPbSZw&G!`f|POr)~iQLc{&G#>Umk@T$d(6aqS?;B|kMJRxD@0o3_L5f1VVN1VjCv8n?II5}riDlGWK!-%5kZQYB!U)nFQG3`)P+QGvEID-+|BO-i;#CY?Ls@RWM-+5AH&30TjVh?X=gW-tb2dejI9`N-OPwtd6!x<w~*!+u9*^pZ3ts;bpO&mJNtf5W$3Sqi;L{dahpA-97Zy*D@(rTnU)m6!oVcgT{cZ#Rf5#@-A5(`#JNW(m_w^1VIAPN(9ktYf`DXWswslfiLno1b0XqH|ml4IR9V?)1&S?D1_lX}fn*I;j!SVTg|N^-**Yjeg#%zv|%;OIop3za<siJMY8J9G(T3lZ@XZFAc)auwQU<DYv>VV|WAW`E%U>6d-CYl^eukqDHwAVV0NU3V<;Jg(rvyOmNA&-L7zn4rYD>K&r5@*zOgMRuT{ua_5K7!f)d(y(S%bNCHeoKxO(X&{I<oR#o!uW-*@)6*AxgImMA*u-SX&{fr;!nRL$RU%MWgi>%p1rtfg1C8wYaFQEyu&FgY98C!HAs8Z(=z+$dbvxA|jt!>Xb=*q}u5+>ypJrhSLw>a0B~um{1&oeO1|?WC`g!9P65uex>auqi+r?d?xOeX7I`+LP3i;zP`aL(?z%edy-d3>K>4=pc8CsCR9hb*~yf_ykG6$6mq{)WETLnZ)-Peh~cD|RhYGP1U)4>rrA7gOyKg!n}V6+stb1OM>!~riqXO+6P-)Iat6}q1HcsBkgbO>sRPB9tsuOKTy1pA}xa%l~qp$yiP5)-j7>_Y^8{Tueq$R=A1Gnh?*MJge^?fRwREcvj|t|XZb9(@uZa=%z&*A06?PNG1#yVx&Th(!jc#ZFxq4mCJ9(IiN6HfRt$b{(F}XmDy-P`zss9#nhE)h0R*FiuwQL<aX|Gy-`tsVZMhjKHE^@JVp75m-c^=NJ1VP&JI|qM0px01>=ySs(VK1a5L!xtH)XV*wrpW^#%|gy193?GD$$i~C<(TS<HkG`MKA*?jJ9r_oh@zw>nL->S2cExEm2I|IOs(poF%MF7xwk^R;oKPN??0!eG*8Da$v0hvNQj5Fp=z&#}`up7ANELkpoK;;7(E_r|%H{hc57_xaewf}9gR6P){zIMe%2X916*KbU`4rgSeS3qW|x4?!>5Uqi;6xQ|vJ<&xa0H)rT6Q(^O(6$`;uy;MeQc^t71}2j|nX_89AsNu4LbHyrU`;_GV01)q|3-?t{l98pE%+-O9d=>j>r}2>Ua+JjLMy;2WoN*fv)5E)yeSQ9YQitBrl9d6TTe;;SFr%p-f)wv@yKxPo6TaG)acz==q)$nGU(nne`&DMF>ny4Z<FJX$`+=G#n6aE`BZK*(rWD3##u>oU3|iW;CSN=e4SG0uZa73*e|$N99N{qsAgniRE_6J1*!!X)nPHIe2sMOmL-A?FWVu|aw3|=^$&t7ia;idM+l3?QmDR0XDGmfAAgh$()tmwe#mj(phIN5d&0sX_q4`5;ansa;$F}_PiBaeS9v*0(ZPxiSCuXxp9<I)v#xqo>wmLPcqCA?G99dB&i~~<PA^C&=(+-is*&sgw@B8x0=ugmC^HBwe-r685=+j|s>+>9Ry;24;qPr8PDwrwm(jbwXh1Qj;Frq|a^A=0LH9qs8um0;83d1V^A)477d0qVFc?+A0-gAMTR?3Bkf@>U%GCFqRN5PLLr~~@iZ)4R5zUIJnx@EFK*jVbFr0y7%B?dadz>2%V)#q}wJwT+IQ3>$1bhB?Q8<_B_XZ&L5sD47PDNf%55GDnDNd#zNgz=QW#>W-Fs87ZgWpx<>OnVIBnMP8A68O0OPVd4+)-H9Zsj8@kJEZ!r`vFK5wiwS&hk%hu%V6XiN)L#u#D!VfAB@eZJ9hnh$Cq#XAp)315qu-Yw;>sf^O(4o&B#}NE;(z%32^Gp^Ysb6mJp&_?o~}D8c7kRjat%g)IH%P!jc+-_Ip0bbUQ86)b{w?|lURylo<vX`A{=M!%*vKsvogtSg(sb-C`_zv$5z>l{|zbNkaWY!5zQSWAD-YJ{Eo!WHsF9l_<L&>vMAS5iy8W&$k4%o2LyG0i@webp7~(XGvFB@QDsn=dzfKod~9gJPC=OzbQFd725ha5@TB=Y<S9iDg=I{JBS}O;em$wN!@fL82y0(VU4UVD+|=#%Ct;9a8ui7G<Ls=K_ODwoy?ri6TyUai%G^<hnXp&0B>(p(g=UNF>qnA_sosM3V`BaY(wb{p+9|M1=E)Cz@Gzk7i#<`zZivVqub%xmQ}HvV)NQR;t_k8#sye{Jva5GALXQco0rRcWEW`@MHEii`$8NCJ+@WO;lw_M5&mYI?Ll=LLe~5!=tSE8Ugwi2L<X=VDxoR3NlNZ=CHIjBC6exQy+6)=8>P2#08<gnP1e69LhZg8I*s($=4p>yU#q&G~m#bTo=Y!FzZmi1{hR}q)hh-f=VJb$@a4EQPk%;p}-g;Svn^JQK)CNF=i3^-`>{P=&zZ1*jrP}=xW~H;N<W>9XXAV%;Nsf5#4rj;NX+r2ZHtksPZz%*TUbW`w=~3z-t&Szw+Tv&!n)7L2pE-FEe))#~zhMS%=g#eShx_z`rs0QAqK}JsS~WhaQc*SW1(VVkSckC*c7`JP@w3uxu))Tu_477{T`@!)=%;$ODH+JLr|b5`v6fPQIlyBH;HRi1F)OH7PWrI*}q17!iy*!JR#`l!#Z4kgrl;K@hT#1!{kq)624OO1yQ&YpmxPF|%upQkxs%6>=tg@O^G=0@Cn(@=Lj->!K;EH6$Ai=<`$^uV#-JlIyTZsl*BA3Gn)h*~?Imy~J?6MIMytD4lE?vpa3xMXEX^xF;m*76{>yK@euZDDu}Q#^#YIP!H=T>3LDop&-^}*A>QaoBeq&B*O@rM_-W1BwLKJ!6X<zu5Y7GLm7<jjxQ66bh44f4k0)}l(iG{MXv@oO`8FW)s{KC6MLbFW*tNJDPH?v5^T=!nZ6+{A4E<SR)T=rNl$puS>>WC=`6;GB^XNAb*E2RfRd$8fO~sTwq<bt^9>)9s%U#Nq;ZTIkOXeQtB%`LlS{osR_mc$&n|y5mE2l3pIUxVUxQGe>g<`^j&W|pEq^7uqd@%s73_6@LVc(yfnAtRq9+Yo&TLD4;#~||I&nVkG^nDolZC(mNt3^^5gz#!6P^=E`Bg<)K)PN;?uQXJl~?eG845{>NxI%}3Ki?f!Lm&Kgb4^fcLaF@?|KVf8_y^PNU7NDHW0K0ki!LCE{IE_{?^~jXNsVnNhx2QB_K&BK?RI2OA|*bFyB>3(2A_<xkjf*peX^61*P5}Uo7g;c7x3bGxar$FK8yuehb5Fud>D93=Uv{W({wuGNkHFA3}G{L6=dMo}Y9RrXRU89FaFokxRH#+Fb6C+#oc-iA-l(%`DXcBh_4S>Z5rWwateuL+s?i!7r7<`08z^erH)Jpv$=+MYYQ5^pX<<6|=*@&HT*`RBc3O4PXh9rwksbVsdI>Dn_Vk*Kh{`qo`6mPytCCl7k1M*ArVut?;;%$k<{*CX3li8u%cqhq<sIfqD}C^KQZ-nu*;-_?)-WTFHCz1@UZwKutt$)Uw-uaoVGQv_c(mag>5>;p4jT{LMJ{&b9JwJ&sP?XWv~dYc`u=slC_GNj(R<-%D&#X&j?havB3cVrrsU{W3FV>7xpWn6O6Nw5&CZ5@Gdbf(XyW1Mlehcan=>4?4#gE(OB099Ee`NwaR8QcM6Jz_RAA=*49IJMJvE-bYYwCTa~R#11P~A-$)lV4)e38E^wJgON7^CN{i`Gua7MAy(t`?0?KoPHM?(su*sVZC}jmt4q;wWq3ElV%}(&-pvS*9@PkscXh!^@{mbKsh!NV+3aP_U=2Bfi&P&M3w~c2+>p3v>sPFs=8}`ZhQw@HmiMo9uWKj+3}Nd&KlJYG)~K%KfTC6x;(Nwsdp`d<CSE1^eiMH3%4Sc4iV_Q`PDk#ol@F-amu<tm#es77FbQ$&5P}AZUh0G}tNdgRfT<=0IBiZUQ+WvAs}A^`v4yKdadkx&A9&Y>^*v0Lp0K~siR2C8XedJu%Z9ubo~4{w1We-qO4aePVm7Ttu{I^!`}GT=b$84aHx=~{xH{G6+XYzaqHmcnj<NESh}^EAqPHtKye@!)*{+IN<%#K^;e7w$aP*D0m5UGR$AN-p2~~~>J&j-|71g?TQ$q{bfzx_xRz=cw=I=4$$k8YY%{2qwde=CHFXlyd1z4-Wl=?akHf;zHbg~v3cNVY$i(ZTHugHgmpkPIOe2r70SicQM7{Jg50iLl2oj6I*V@b<i#v6hgHv`s%1fVKkJ8F!ySE_DruuJ}IK&JC^n{15*K1|Y)u);}IEkgKIGKoWZy+`4B7g}~=1J(AsBd;+S_I_BPvSj7VVvgWXDuuOYjRtoC-}6M0rX8dL97tfoVFs;{39Dtc06>^&Bd$08NkVdeT-OjO0~oQb0aeZTLLP=d17~mwHh%2{-2n^ja#Y;{q($Y5xgfNaqX78Opdh7MoC-)oq3IipF#IEV1=xL-&&e?>&%88*k&&|7GZv7e=6ij9gf|AxoiN2Q(OiIoDh&SS5lO)&b#$+`1fgiU3Of5c5dCz8&8P^t6aOZoQIQhRu+eHQbbO!kofj)B?#Qwo?wS6V)x)~Gzt3SO2c$nP2Pue$_;R4-Y0i+!19Qlscm7e=zSpFo4X8gksEF>IbY46R-M09@nG2R?h*oLU@Ikg9ny)*Dr1-^HKIC*{ZfTBTUg$owA8Cl5Wt4+%`F{#cz}ABa=rHm)1vRDVFHS&2^Ain6_1Z`}H8i+yFc|rH4drmt#PpD6APMBwmgY`b#bLyZU*9NR1(M|}x8L*Js=nPZRav4OFM{)s5u9?w+DQ$;{b_%cq9oCVf8g7PT1%t-A~YyaRsk8jpt0^|a{-C&SVw{eL~~7OBKoJG=k+pX#Jub&K`nuHyj%iSS|ASKa7uu;3M`pYuw6Xb*Dp8y2>O5B{G=`YL^Resc@nG*xUZ-nm}2~4>y*l&e@^MAF@9PEw~opZAUh_%jWkFSHD!49f2~Ef>8c|WgW0hnV|t)y&QiF%qj!;16gnbaV{Rn<G_v9g*Y&N4@DQ+-=QBc@l2vOV;=S|(d&3z-v`C-{8X;>mg36&L_gh=tqUUv>cCd985zh4&F&3&+@vY$B3HQ9kfq#evEZk9_p~umD9*QU5HPD~?C$PG}AdBIp8M?P}BB$d2h7;NF1gg{PIzBT#5DoWYe5n#wlV%2F!mM==JZ?slhW--X?>H#=<50S9Q;wGYyCE1q-{}x>YSdZoGVw9wApfdppN3xdy~)}}(SQRtuDepanK9U?UQZ$x3Df@~Gbo_E0Q(g|yx0OQq|a-;`@z+<w{e+|_T>vF{;5i)!xIhM#BETzNyl|+NtkG)+~by05cVoh_j5DnI{!Uz85^(GODse=!xcUV<&3611*ErL!h22AZPT23zq#3<if!>+V#uvu*#?s$mr&oAwqIW(Ki!2jg(chS8O=rx9}jM<ikuXytx{G&!kW+mL#$=2lSc;GbIto^)2u>?H~m0t%lK2KA-3=IA7i!f=n`LgE~r0yu&b*AuClqC!saI`hv1m*Id>o+$m_Ha>Ff2w{MG_^TJ%=e$8Pu!NvQQ&|Ll>N()Zi-I`$FtL^BN^H_^35H?ZnW$l8!kG*A3~JF<9Qk$I>qRRBQI6&n7Qc|)XTQ6>=O(C{MNJWW^2(`3@kO>{^3>SU*H_XmsXwPflR-B>NGv{2a<0Qt9XTqo||yV{Qc=W@DC@XB<zi?pf<u2B$F&II=SJ5IT2q*x@0^{$bn&I-jsR~=i40F4Bl<Dhm;dOkZBrt(EXt(o6dGf7u62sZ~`{Mpo}S~?+d<)lPZGW+>ex=xw*;j1BtX!~mSUNQ#cew}G;s~h{-w}Bco_ao|?XmZjFT;)NsET|KpCoZ80?imvW9br^QK*+7Mx|jZUcx;l%^VL;yXF1XXzZYwmj1}UwTZ8yRh5gfzDpcf`URgKRn1Q`S+v%4aHw24#3}$jv?-wG`Qb5$}<1&uwru$Rf-Dp_bu&aWkAD%7C;f_ZM)xw=SnXUpt@>#qhQFwzaP7W?l_CP$ixqWSF?*4lf9f0GSGuS@*C<c$VlAQFOr)1J|5x`(Y6>JsJ-_s_7Uh?g%$k#OAk2oM8E?4{7mbm;llcj4W2VJ!en+=|>QKy))Q=P;g*X)49K{>A05aEE7NZ#KIv3&x{s3!(;OsZp60(>d#mx7~<On~qFW-8v0Bhtb2*f)4rN+MqPM8<BD#^kc{Z-W#(S6oB#kvv6NJv9K90=x<>YUPVyLb?5cWvD+Dy~?vnhucv36oW{?1s*kMvyr@<GewzkvOJjpc^=&N=d9<)MjM^{zwna*V5<7)gB`9fFx|@3`ct1{q&LVMvX#ZElAI@XZO}nY`n0a4rK`x`(m-_aIbrTd#aCi^N;=Y$Z~#?b#r#Mr#^NwtnmW;4YIj`L@kGsdR!VY+0~k_;3NgZYgj7hr4+yL;YKj$}xN!>rBqNNpj@Qm<M^5K)srUIjo%J~Q)a)^YVjnwKc=pAB23?Gjul%}W;Qd%&mF^g(x^6UVw(k!Ljq5p=8#T94^ZmjyXz)Vgwp6GgY?I@R!u}?Ielz@hNZx5mRN2wW86g~?s(JFVSd^Teia9F$Zf2oRW`tQR$0;S1Ha8W@hT>m&sPMdz65{YmyPze7uI|v^DPX`4Q{%0PGD`oGTYrO6V6|$=d1@PGF}af;W+RCuy2{=QqeoPKdVMN91Rq@pfo@bNhtPCR{(PdAnm|~P`obP!%4jIK<LS&nhUS&{ONL&IRhN`m5?Ki~@D4GcaL~VQoXn+g;`i)F;p(U15HKj3cjc<)`jk-Qs9A<^afy_#pZN#_fLCJIDY$@xgIvZig$V~8Wq_xMYMQKn^mC^s<hJ)ZD5MN%7r}O3(8YjD(~#PyiU?Ptg#D=ke^DB#2;JED<4YKrsgUZ^kA3Py#opL2s8FjxDf2N#0ma$6#sAedlVC)~jqV*V7dXZt9FNr{gNb*AMKNQBna*0_Wk6wQVzj8fi=o%jI-n2bdgcgmDic<#a`TEQL?waA5(EJvUGXDDUlxj-N=lxc1_YYOo>+j&+VHDP<?2NTV2=`aH-*EQM3idYYVAThI&yW@oDiZU>gdluL-ai!3gdRJMR3y;UZJ|)B3MobQgm^)7ncF)!!`lU5dXY{o;{W0GBkDQ8=tvP-T9H6Q%qEe3ljW=-c}5IFKC*+V;8HB3r*I?RX&&(b*bvTZQ(u~iH25gAEaqNH!6olb*i@JRpDo-v<D%<BvwFMG@48S)GOO+lMheP*-1lXZ^u&Vu}Ms4`u-A3)d29|99;?Bh3{@tJ+@q0><?p*#%wF8TTlco?v}`ne|UF!A>6-BK6+(aR3^(SL5F}4CQSqK#F1R(?+`)hAtLl4ipq3RVaACPlEfg_Q|?cxQn+V5H0mslu0K)nBwIR6Xz9uC3gm8v*j2xeqI2jXg}gY;Lp8<+h2dJvPg+18VfVn{0w?XU(0X;8UWJ<D&X&!TeF^R`=2*I#F-z^|f*?QF=LanZ-^~b%=kjUJ%l6bln)K@dLWyQ3$97k#q}E(7)UX4#%!0yL=)r>#(zQt%01vWNo`Fee;h+r7;Q4T9M1zE4ZGr$Jwdldi$8rS-BeZ;`u#w(GQV>%Oag<{Bv?eoe1#6>hwxyFA4eH$}j$JJXs;UBMg0;poqeHwLBIt4n#BcR@4YI2_OjX}1^ccRxtfCXUmJ>brG1F@}Y}xK6AGBifWxkuRs^(I@)mS?dR)cu-I0GI=I^`48quJa&)&Z~9(C<vf+qrz-Lv%d=aBk*~di3!)hf`|?Vr=xx)1S+cc#!w>b&-1luP0og;A~j47sQ!&8ZTY#AkBRV3ya6mK*UpmUn%DwxN!VxW+y|Rw3k6BnX{zF*CCYk%K1ousm$lb$1|K*isqVDT;X~5M%H`sO4mH7hx<Yl8jk={akntPUw*X+fQ0%d&>i?`++;Y}Y!(j7942z2;wY!2R@O~d4*?zK5ir$HMebtV8s|XA1&YXzK{dj!*8~*(>4tNt0r-##vy;jG2m*4}gVbHh>-FjM4gv?|*w$y|(EeMk(ygyDU{xf8SCtI=;}rYrP+CVOLc{#Qs-Q?8psp@Rx@5vTFrs0XgV%w0V?}^b7p1&*_r7etPln{AnZLXg%rr_psR8_-e!48{ldrQyEcYs*hDYP&WhV9U>Yfmz@CD2>$TtDd)rvRG(SGieBlxEhzFz+Wcu$Xnl}{-M1Qbz|;%mp?uY;&0%{ICljCnYX@dOs(T?EuOp#ja1jk2U8c5X<k6NzV>0jLAuqyUCbgAzRRv+6H6GokqyUD9d1)i;v_NI*|99soK=U>KDjDTl4pMDGs=__MpqO!nBv8E%z^+0iX2BrURcKU|;rN?V<hNxDUEw$3SrK=}%0PP#k2j4>W{nZ4&2QcyBB&mBkglbIh+CqM)==?j6GvudhQr8lnsOutuyY926#P_rjlfPO*;#}vo45JM!*F`0xa9G7{I{l>H*hc>kk#G0e02T4bY&*^>WY`dHpF96~0N;zET_`;~?G<?rG5Gn;pi^l!npJo>5a!;I9-<xOmqT#M$ciW-GpK@iKa;H)$mJKkxN%1VxYcl2ffbaOhFG!_J9XZ3bEV$(6k|BnrjU*X-sUQ;PlAXqUyP^G4BPr$h0!>@6kG{TQ0|)j?pw^wvZxVecvFwK7?&I#_F{ifE2h5M_eREDCtDmQv?=KcG%WcC)5i=T{RZ1%IPWtPMA9}9VeMQ7yDTIAcp>qb^;Kns%lhVmW6$+bd_<%5!7bx`jE5oV=ZJz{wBp0$y<MJd#c-QWXSR5nq5Y1>U!wIZgSJyS<r_3dbLgIkRrg%vgz_G@=W^r8IGArE5d5N{FO%{=l=IH-9ZGa%03)3duX*U2;Yz-ZECcONaz>-%c+Ep{J$SA`CqdKeD=TB?Y)(d8E195}?LTQ_FQcMzizL?&k0g5@H!_MH^HOCHy3N)aeBcK^kW{g^3`RPsNd%G@No2Xo2!bhH<x?HvOJnFBI@fE38w-t8i4dX7k^;wMYIgjp!M{qIr1VwB2>fp5U`}DDsz-Bt{oVmzp-7lAmcrO)c+=$wWW9HdWsagCiU__%WYIoadV*^Dl9nEWG%U^`AKeMqEpYm_b)iLEh`ERH|b+3e+MdU8GLqjqGvzevoLQh4s`a<1Ia`MaG2oYE_NXhgT>`NB&=ak7#s;zcrS1S)T+*z<_rp`i$5#ZqV+s(pK)zgDvy2S26gydlXGNc(}n_g;-7)qApr~^YoRHT=9fB2hO9U7>I7n}igj1dLn0k|9!dA82X&4rjpR5NB6**>WT)m39kbGgSI^V@%wyU!$=bUX7cKEK{BdwM$TazIG!0UY2B5k+Za`idLxXe<#Jks*0@QmCT--#i}s3o$0is|zPyv9Qv$ouF5Ti$HhTY#sxQ967us$HV=Cq)X<Ae}Y4A31DRbJ|D_yg$zC92%s;2=z(3tv}D`~WPt+-V8i#v#h@x#!7*%YUdBC$M=``Btn>SvX#S<}q@nkS4=)G0^vwF3fG#V1%@(Z;C}8W6`LJgyEsh%!C4fIR?j%jKPs*M&ybcjAM}TT(2J6(L)tJKzw4#J`1_oV1kuN^rVuTP2{}TF9eX3b{sR4#zI(((wqUk!q6e!HJp8O7VgG9srq!U^W$lf`tdmYb|p(4G2LUeFcZG-uWv-k+qT~k<j`F*)q(xztnbhJz<fX2X{;=1FcKm!`094wm2Qv4aJYb;U<a+ceg*e9Z8o^C)C-$yM<7cI&MQhQ+WcIHdssSo`1$MIlw+iniK5ZBE>K@xs$OQlcYye;AsDTrk#F0UdoOSXP`KhSzHd=XmT)XOxABhP!$yuemJ?O@?Ef5;LW)nFW2Rtrhh6yPzUNvFW=ZV|*>z-`FRVSzIi-(!fl>URBduub}u)<gKi%<5u9`Gb$6bnGvsFx#u2Cup>;WQz2NVlMThcrzDU=<%C$i!4tXFeCVSfDsmQG1oKj0tPhO@G!6|6$HKQt!-X$rL9(7Bg7tN-)Sfw*CiwYikW%7n{>G-@KZ}IeoK+#eIB}mVVB;r@JUOG`<Jv|bxPlmMJ`)+r7oB^4lXZpk--+qU4RnC_Exr-!J$+zf(nLdhffuSN*0l|m65<GvY`hF=<b4w*EOHA9P0*^F4iWmR(TwYx#GKcPZ}ACy6o@j5eJ77q<ZJgu3PBwEKIAm7eEJ3!NqyPPCNZcs{wd>tId22pmz~{P+~ZgvEPj&KCt!NX>kA7vlYw>wfv(tgDHg3vJB`o$78$Xtm3%N-Xm;@jv3Av3;<OaQg3R-*@;}l0g7Dy%*Z9X%3KBsScauMCS~!qv8ziac3mP5*(Hi<mnb<!63woJ6dNDQ9lL~VuJIr*;lIRmO~&C8l?6-P23%jqqK7a>v5MnhVAkV+10XJd6%E0%r-~<=Ig3?2z2>-v2XZ1n#P`I;l%z2T7&_a$*++&$D|1TBVmEr>7`wL}FiNH_(I;toZd<k=0x7%c_#qKoBx(^p_n(u{(D(Q}C`@QD6XZbdb{wr6h$mhWWq{3j{q!T-!O&%t{VD&NImJ1(!2E~Jc#3NrwD6|LUToE3KOE;JdgniL`+wK+MGx#R$z_%IE`Pq5P@^mmRr69T3dty1@sDFCTQ1DT2{eHsNUvLTTxJerW;5x`={)3`C>(MvP9Q9a^$2sYoVkm<o5P;k0Y23(JQbyOb%j8|VAq0D;PZ@fUzq83(G$nF$cgu~%jh)_!o1wvmAE9`>Eci$`ZkL@CEn$YWc%pQLBl?BbijRbScPBL7tG|O6P<8SU5DfF<B`hhu4#Z==%fW$1dvP55{NMtwp@zuBh{hu@q9FFE1@03OrhdvzC^OCAd{oE(4+pe2!5zi3*qQsp^#cmGZPZ`HJAG<yV+nW!3g{SIi7%aWKE(=4#+@OP@5vTWpcu1i|3E&Foi+8B^Vhef<3e8I6bnwVLx)=#U((ucemw%6a;9pz6lnf-a(s}@uO&;YDk=+%Z4x!@_1zZoa#)tuO4`IB(|<-0C=)MKq4&l&)$e(q?F+_0m`hex01pO_kUDN6uM~MSYk6N@>o$GVkF$+0rv<h&0>9p9bPK(bZ>^5zJRf4qv9a^TRG{sEV+JYxHEX%nMJ)*K-%j{#qh({KC>wNWRBzlP?zhVW-KdGsBbzUG~RIyywJe`ZZ-IAwct0oFOC%%kzs|af;FlONqyrlKECXyX*i!9nW8yV^@L1AKkZ9!!D}<U7i}<$ksJ?fvRXUxO|c;`K^IDjPbH*(-Pa`Pi(~4F{a}pw8`EP@UMGl;d$?={btILx2yrfD6UzUG-#q4x&AyOX)wAbs$Jk%@o4Bm`9vuqn9NuVwJ|IvP=6&4@!Ia(()1N$h(_J@zmV;WHb~C6Tf<_%{GF__c6E?sMD4Xf$1~6KEHy0V6d@dcTk&sfAkPK^O!tQp>6v1Cc>I=HgB!)vxx5~vg$h$#(M2zA!eLE*pU5_0_xDDk|ym^3tK5~gq7vIqwpVZ5D0EFmubVfZbT1B><?PS*3zQ$Mqg$#{h%Eab={7Miv&?-flZ7#r-2-Qnnx!NR9OE#`qXGkr;272(ar6zAk^{kCpYI-G+z}L9~C=JQW<<O7LHt-j5^W^WTCps2><MSsW4qi7%9rr3ZNJwWXJnX2)jv8-N#&p7woIQmo=3E}m?*J&3Ja7ZTpRGr{>~TwQ!OgTWUEPg_i=xj$AD+nw=a@M4AX@_#EAvUgyGETXDRy{lcD|sBJn4asP<=agqF7c69>QXcBnDXnNnChDXKQdJ(SdLZ(x=%OkUia}2R0uJ4al<dp??ptAhEtbt2Ct8>r4nqYyOJ+a!ReYe(}<pY8G7*k|7?+9{)`+thnvuL%p=xg}weTY(ty7RQqW@c)0v%&AidjI*i02F9nHZs~daZQzF|U`6<9xAj37Mw)|CQK~5I2b7jw=K#N;do%jpY9xq%`H>Wl=2OlPVv|Pz6azJ1|$|eJvkKZ67eQHfa8KldW=fIk2yCe`APksPIaXGC+FC^{jEt~bA1ayB<7e(?1ctF-kgX8s0Q~_*dfepDtW>sA??xhO*3=#OD$p3ipz<4)=*n4`i)<CreX0*=VZW_``3`GvHexz@?;WDAW^aqCwemqF_OLf2n&UXtG{e}7kZ-RDe*y+K9c7yQ%s29AP2t!<WaW5sVxku|&pCg2DEvX>J46Zg@E7=u!ZidkhIL88^N#^qj{kbvR23bfQx7cOn4Qr&*s{Z#=S+9Xcs!}Vz#`?kd3fbT~U;m`fbDk4{lhRUc3uk6p(^xdeZ{%;|G#Q#h(DQpnzKizq_D86)t#Y5D@JC(EN4un%@a%@<ZTnYzi{}B#)-x~p)@KJ^DDD#ba#wRjl<?XJFQ^kjgP>28M&wNDSpgSrY#7TlHD6{XJRXsvJ@Q2@-|jD=?;jjUji_CaRrx}bFzeDmNfyUiN@kGb-+IY8XM!4jCF0;Ugo1PnyY9#)m;JOzawdSTLmoi7r`hWH1ZmKbvBu~PuD+jq0JnpbD8BJ9Pm<=(kr~!R_b<kUw4g>Q)Se9|P}a)~T$)kt6hx$h@*t`^NRAk8Hp3rTDJ+^zpZH*E{;ofcU=+eZD52qIr7d+vwcmLX{Hn@=z^ibD5b@Y(x(^Ui@r|NKR}xWpuk6R|0q6`~<RL2io#0K!WFeGF^9dU4gl<xhURxZFVC1V}R#bd^K496)l_3r85dtE7h7_b<Z4AEVvUfp8RyBqbE;3GvWS9JAV0>-M3Z0-$v}bsZO{Y4!cT>8$)w7!N;`IuvJAMeJ1Ou=R;W142Sa9@Yx!NP2&z=(7P|<ZRNwu*)-a7r-EXKn68+jXCOR<m-^j5eUl-nwpCJ^EnK{+n}HSnXe9cOjc--<VvQ}L^WU#*|~Xe2;$e^B|LfQ1Zk@`rR~VL}a00F^%5!R48dhZ2Y|b-m`ozbxZQ7X^J!aH;5o2j5S8+Y10Ar<|^&NlhQdxHI+B*tAthZ;o8RAv=A0zvKB_$qLz#;@tu~gYI|Azz-+5(da_lO$yw)$1LO9Nh=af8ppx@2S!Y!KDlVnAJzG}EJ4$Ww$iMiTM~*3-QWLz5JmS_JB3@r6X4L?|8Vts1bnfBVTn79W&gE1Bx~QG_kk+%I+CsSO*kS7gB}<UUf+Z|e+rruJHvP}3XgQ2UR%A_a0NE+<ZamVgt;npBSc9ZCt=4PDk2)k1<gu=rl-Uec9y`3(=zKD17sB)uK=fa>8P$dj~}jKAH=GS7TOdK-2J(cdu^1PO=NUN>s&l?OlxODoE!mq4oMyzP)m|R4l|9T)ih|pq=Qg}wPi)hO61sg=w@bS4e9~g0o4JcM^4ku=;_deM=`j>7Q`?w1P203B~cL>HI|r>MZHaeoXc{=cI6qpVe;My5<w9vVZm%J94gZ8V^8%y{V*Y%P$N{NTJH@f&d{-o;mFb+qIEJN!<x>31<o!)7^_R9b1S%k_Fx!IHN#Da*f<<wgM_*-CkYflYaOP%*LqXAAtq3!VizQ&!@}tL=oHN>5d0fFbIv%lZBRwnOz@x)2S`99A`+xR2O@L$r&C{*P?CWthfs7pVJ6hlayx1HgbW{fT)1gi1X0i+sIlTqS43;%{zG{tQE<UiX{0e4oeGB!1PBCR8lGpN`>-Klc|v>QJNrxA>>+r>j-gV>*g@%z37O%MFd+Z{fy5U)z!KaHpb?zK>jvql^IAjX1uGW8(pJ7Y=Y9ooh!Idi)&eEydLAFCgbCY~=25?!aWv?eBnX3J>Q014c0%^CFMX`zsg98T7DA3`-Y+yJj^q$QQ7{}-g~X3W`ydaUV*v_4fY^w#YXcp^qH31haj4_0F_tZlPd+Ma9Xt<5K^;s$S!@9UxcZRa?-ZKJf%^Fp=CQ)Ul*zB0P4Le>L|o};RS3-%Gg_#EKp^x$2qvzGZd|?D>X43zgEA7V@Krv6(vKRt6rqU*BxOuAWbP0;VZ(_&6VmRj*bWLkd~$w--$hh4e<dNLrGqhRCqaB7F|&wBe2Rq%x#01X%t(6tFIo+|DJvF5Fx$#SXn}<65*L~cV~O!~LWm7gaTfPEv53a;@$Vx9JqeYCb7oABuP}`^0-Y5{Bxsh)<-Cl!*nC^}a*?TGlL!(V49EPidZt1Tf_3<*EY$oz<j8VW3r|$y-%QY94E)D+WDz1^k8FgHPB5b$pM$(j{HQ|TaUB*01>%dhy0i$c8ft~ma{L}4Xrw%|ZsxNO776;K98=t|hz$x1*$FXCg9}Wt3E~9aBitszOIU~(L>w?!#r>h0n@!XWJ@@q*vcw&B+uuA04Hff|i2l0x&kV7OcwtV6%B8?{!eR!b>7|7U;cyZbiPN#eobKc+(MB(AOk;8wMJ8eeV#q3FtO{o)N~;kCk=!6tW`a9}%Sxbw(Qt5LCps&#nEsD>lwsd11C1UE^n@7q12Kh|QSEmR*U+;2T4#*Ixl+4`<&K3$PG(b9Q|u8P((5a#$grFU28!?=N&zt*n|)ctQ;(+S;uLYRHh=)(QOA9z_z4wq8R@GGA^t{ZQcl!<j4vp%ok=TXFqQ_%WhC1xfIVE5KJ*5z7FiJ?nn8wSWGuH75o4IUlM%(IMb<Nyel3~mA@d2AiLjtFiAi*ahaJ3*Cd7m=#6eB|DmWs^jhG!0W*SNIjHVhwNSMsRKm`p=#|l!98{*d8MLQ?V{`KDcQ&4lp%=d^nHJ#7~#YDJck@;Apzx3LUt_h5bC}vvRGmQZ+cX>V_S|YEARnFgasvrYf{31zYrt0k;Q>VovL^mNb)kd%&n;e?^&5EQFm6;+ndW}ssYf|9^YrLgg>O+(#8Dh^Lyt_YCobO37Ge>0@3JvWN#LNP`ObL-p*~Ko8nSBV4ks?nfw1^tp5gzw=+Ia_Uh=MPhA=N+`!Gl&Hri|t6MWmeeYsa5We+?^_7c!K`$dVb)hRERq>6kLW+0Ve3a&Jsfo=LkhPcED9hT^L|H|F#jj=J6`u^^!cK^Y>_F!$v%*qn)}S+JZ|LbN79hN!>o9ojQ>SI0zH_J5$1=Q4l5Bi(nsl;B6ilFp>WAkyu{4W4jLR0=ze(;M(0&X^E2LQ8oe^g~2#8t6JGNmj^UF@?I|{g)(BNTARkCHw9qXR;?Kj=DF#Iu!o2@j}JS=Am3jf{1%9xfq6^HJxlr;hugmiO5V|VbwGdU5E@IP8f=E9?A^o2<wbrpRA06)V$;&6OU!_YaU^u$e)UV5*e{fu(PQ|kog=<E3~n|%DW(Af5->%tp8(<lp_5rdt9SNAT!%GhNuiquliOQ4m}Q!{TNmg-hbHi^-J4}s=!CM!hV68f`IL{POtE&mrM6c9TP-BEyt9r_sm5?`oIW<OhY^TnDZ-PvIrj4;aD;p6hZ$A?E3~vxC!B1DMut;$2<gy((HqfL$Sy<Lpm&eetx^~RrNk%3r<Tde5ML<6%uR6HWG@RVmTM(Cxk;%@@VKm7-q_fKxCZDg#1zFKncUEa<PyyVG^w{JmPTBEE27Z4dQTJ3)evup{7{8U0AO%?^)vrY}v6oiO!6M_J63TNX)c4)d$He)T*$@ADQ}XC1%>jqT8ZLT1HGn^hT=e!IPz-c-52eAZYL;NW^}Rn3Ay$9*M7`nOHpZoswZpFhiNl8GO2&jNPsuh{6d?Wgzwr!7vRIipmR(HNh+lMSpWRM_tH8zC}cMt}-l&(IWj}7L1H6-^mDt7M5H#l$mOk#yS-VqEA8d4wVLnLkWlwL?(F_{s=l`8oNC64oP&jh?#}hg%Z&Zo#~~1^{_Hwg*cP%sgUy4ehnWJ{f9||1dV{G^h|9m%n1tPv;hDV1d74XFcB2j00=z<!AF%J8VHVqVqj1RlEYAnVaSMN7*GHh0001hv7sJPo%k|x)oW!d2n{qI!M|LO24w}!F?Bpx{g2D>YU*KZ_Z2HZcle`U$g2<F#&yPGsL}g7P)q{OeT+hqvHRmm2i`~RNt)NrKTKH(jkDY!l$DboB^Mh0!09Iy0<UU>BKV4NgU5PE74)tUTSnFB-;O?tC3_MIr3;CpABuQI$K4hFlPln}juJaXE^PW5@_8ZZb7$1NFcPtSUj;xDF=~dP(nor7d*@1|Oq5-_4p2&ctz_h1UAd3uYP_QnGgiy0Nhy#}AO(w`#_(sxG0xQ%F**cv?CD!U;j+2l_5C`!spTYK7YsE0O+nND%K#`AR7R(;2t!YIDb7ICeOh|PK1K{M&l7%f`t65d+5*r|C(VciB!;*Nfv^v5DGJjZlm#~~qX+N!%W^}|31S8fCrGY|glAu8VRNJ6j}5#d9%gzD9|_>emHUq;p?Vz%M5sM=N34({+6v_s;4(iQ`3x5#0ymYjTR?t}tpflsz}|TG!vsQ*q%e$12C(9384k<2n|_>&6JU!0<SJSjRs1Y{40|S+tiMNGMvSkKG$nY&9ZB^G3uri!#=a2ISahy-NjmQ19Y2C{uQIEjt9V82Xo%((T;Ul01)>~Q?A5Zzf!_isj&)Y*Bu;jJ=~I148WJAT?#C=lmKWw$QZ!ZwElAMQZLRqbz}_I{eBwoG_A)5^mRqMwQpO4g`9<JAV3K%j&>jH=MTuTQIB>g1c*W}!d;RZ}opyy~LYVo)%AMT7#p3nQOwF;j+oP5PW({elhtVq8XL0XVt)F!@d^i)mhA?jfBCxIz&Q-krZx<U6m8!%r!y|*D%o;8j7ZXr0z)+(Y(Aoa#jwdH+!&gR^Xmr(n4Z0M=#MiovE>y-JxGx<4(*m-YlZ3x*0PG0#UyvFi^KO5cC4ykX_dmVFgsUg6<NR5R%56bABecJnuEn~-q*ZkoyQj0~dwDQV>6#3aqMvY3P46BVyM_p^IAoNOmgF7C+L2U1fo)^iJc&4D+T*&3uhRs@eBq`H+1AW}grDYI2=YbGPLRDZAca91&OcE7u3%7)99c!XW9MS4ygv+kq~Q~&w_jMUNK}l16wpf(-#BAbUTNFcwr%SlO$Lr>FlVLU>?lB-v1Bw7eGfGGXnsEd1GLP3KUYOQOiA<^04#_w_A6muKTd!VC~BKsQ#sj)0H14Ek8MNM($}?$c5(XT<eybNq(&{Zz<C7oyC)_lha5!J=N(njvY$qqebPJgWb|mkE4)Le-kELmq25nQdm{l7s(i~4B%hgu6H@`*Ra7jac?S|1DgjzqUU;%Idh*$AMalTmT&yc!8YNK13Q9pW)$YX?)kwZ-BjV@>?S^PD59163q|VF>kzMo$i1dJLPFAW115r~)gw_rqNa|tfSgD>ms?zjY%Bs-n<+6G(J9i^fI)QxXQRYUGZZCIzTALmzN*6C>>ti4uG?y5x-q+O5JLptIMiD7A9whyUFLM^mo+d1s@@TM~J!r9iW6%7-J1vE{ImhR7;%~$7T<XP-R8v&d-&^kVobEj+aCP-Um%$s<mh%XRcaT!WXhJ71^{A_kr>dvw9awvwI7aCJ1QfaLuu62v$LMSnX+KpH<gejP71Oj4mm)kD#+?B^3Zbt;iMTNIB=G=+L1M!=v`2WBZHGxp`VkUZ(YI+h{OTRp>#8wJ-W-`t5^r1&9X7pR4k3f)%${C0qN|?L)TWG)i2<aQ(`v~h9K$?yE!R6G1AxX#RA7uzN%olG(|A_R@B{KLZ}|UHU$qtO13UUU(%lTk&%dR|OLvozL~Yx(sOvB`tu*g4JG#0H(&3j;(9TuqA-_}BhplbtfP2Pb(6I$71Ayt4AbRHPgLg`S58tNj^+AGVdnv)mQ)r^QAN84f7|m@9A!z@r{&xYoOsg1`SI6Hule%NSqHK<XX9P4wWGx0Vj<bN<{xy@j#!Mj@-}N+(nL<7tVCA7M#l%1!a`QYE#$#Bk<ig6)aMX?~FJY9Dr7&Q;J+6|uj+BD*^TfGt*jlj0?)4D=SmqMwE@S(y>ugBV&iXmN#VnN(je6n-rb^8!<zzi7G^0RO@8n|D?Q&MkoKzzbAiK3~1cPMEAK+9!Het2Vf#PF-7SD8}no0-Vi_isJufRHed1NbyqgeaX;a2B+K2aYzNfaQBg)fj)4E0pH{UYVSo&pk=BK?{20TdW2U}@%JNBT0d8DgOV4-BCJrVHPf3>Lt9Jf#M=Ssna3=P**+Q`7mUe;2u9>ML>t4EH%vB9gGeYn`e*eBsD%iA?8(?9B?>odeQ}G;sZTOl^Q8ux@Y_GJvVQ!mD%EXCqi6Y58EG*5e)wlPfBJb_)C4aG>w6oFXwRg}&X<{ohSU+*qww!iAf*EyBty7oe<S5-`_Dl5WxHrv@;1bQkbKT8+*?{K+JUqm0dTCNHXVy0sT9gYXX4cA-V1bnNIekUI3M5P3)gQ?(Is^uL)P#}aD0(%wd|G$>f@2)9Zmia@rGLo+`Lboe<==tBEpTb}>h{`U@=$p3W6B-bl$oN&WvvbSzR`<?S(Xhs=iOzk3?X6BLsktEmQ4=W@H8GI$!B?i<!NmT9bXSo2+X<$O3p`+e|;BZXvejv<4NjH-@(=-pf_chr3TQ{0}s&Oa`GUVcpJ=r-a5})+b>xeU%NDzn?SsRBH6q<7;i`Zt<cvDZ3x|dfK<6nZQ`Yq0H37f%n$-kT7=0L_2;R$Hk%l<TM@oyf50hJqaU#Rr#tLdETU87F?a;94WsN957@ixggL*vRZbuDa{U+)BFMmZzkuowgpz#<wq^kLr5zT{NS96j%SWxjZ?%oI8p(70#6Qy9^>L=i!H)IBbO8oS$Bt6uF1@820>4G*SRu;*1o`;61$UvRpLwolVnmJJ9-R>-2jT5n!wrhdxT=cYX0%3j3o|I9wtK$8_&*iPK`NBa3{kyg8<fD{b!-2)Xk2tyhKF<tx1f(TT;{*|f*Nl}dKYXDZB9)r-30Q;vp4vp2IKV1nnu*Z_tSCG8|6VS~yEr2R)ac#<=5-2Tn3Ca>`hl0cDexaUIMVs|>AS{LZe+c4Ir&a~%d^^6OK)P$N<LMZQkAQkyh85r%@=yn2qQE6|gy>g+lv-qe7ueo?(-%YoG5Dk$RodIW14lO+6+V%aN#s)6sz~ob`^R+#F||_ll3gGeCQ8ZC4s+HI1o-zJtf%%;5_6uF0MH^$z1xlCikM1lUZhkH5A4!O$ckrbo3%??sZ4W=`Q>##NfGv8XO$+OFG@~jgq0WN;(LP0=Dh&O=x;}3*@6U(mc&B4RoGnz;dX)fLu33^JbHDB99X=*$uLL;Q?MEVUgfp{WGxXy`-iCGRh>{m|4h4LJ@3d1K&6Nj5=#i|HOEiJ5qY{%x?YPJXRu_2GM_^PORMNl>}Hh_h#G~lBV1F*#VYYZI@DPpvX<Xjs)`h16r{lqwPaplS^8R`Q~ZTpc7M+(`4Jpqq7VF9a1L3bZ7u3R<E>ib`Hnnv-IifiT_=d%R|?R}gDRw#uYfeK{6lL2w2&QQ85C)=(dqMZPBg4R;tK&JCWMvX4_n9m69UmNR)7kL8=;;>$0u+I=~sXZ^xB;a)~^3=Xi=I!GxydR6>alJ%6PkOs@V37-{d9Y7fn07!zcZ9qWnDt>ajga7EW0#_<SLe>*}DwMfQvnQ=%;WX(LqOMs^UK>p!%Ted-+{4r0L3$Ixd8jf#`(H5ttrlY3SOhfj-!5*)cVnkRxq30UV)fD7qvbVfD4qR{S1#L={(m10U=eE=YzWCj+amQ$JXctevo3WTw!baWGuww$_t;dZ!_6pF#A<Qo;%!tguju>KhaR2Ubs3GQD{{eaXP6KWKH&X~Wx{#^}ZTjAfE<gnl{Aup40;LJ^}icH5e;Z@nbFQP%$5<{AyPF8oP#}@X9NKh$S+trQ&*TX6$s2quURfbE1Db3>-KygRv{`ShQ4Dwu!XMVXf*K2({$B4Bn9ot17;YU)6#+%^<{eQ>vnPrp>9U%h8<Qji=m(rGB)j@hfka+sHqkc(VA?a#1;*P8XZpa%kXQP(HqD@IwGRe_MBkNk7dqk`5YHU3%HHUc4-7#LY7g2;FM#VAviL?r>eUOZBa4z@r@`<Y9g{};`{NoDJ6?+2_tBB|#+YzCXs3tGU#dZ<#@g(z4u1cgJJ}ktjj^Ewnp=cIY<ApRAOHPsIa0#r5_Nr5g4&q1^^{UkKBM{Tt_=v-~coZs&hCCri=o+-1tyXDwv*&Hr^3o6Qekjj@^_^y>pVTw6J>D&VF3;w>*Se+Q5zxpN7Htf$LrCuwq&@3^%IJVCrB154oMIT-&gM~&UK83ZB(ni|0~@U)+5zYmolfRQcnp35!NLB=f~{0fY;Qx`xu|-5P_Wr?dTOL8%In|0UFMB}#^vUK?%NzL5``^mvNhvHWP+e^nM0>cR<xUYALRFfB^ixI;f<h1?p&fc%C29SXntZ4h@#Nu013j30@Zj;(Z4$kiS<s*J9J{w3_{?<;|Ii=qCG*O>3Zt~d22pPD!-U;l-?*L{XT#9)!y}t55A|Pb_QH1u%7x?y|n*ZBaSASAHXD0B#r1hUn&gUWBCe_jQx~S{?=~NwqTt?6@o}Xf{a<2cssUIn1e`Al!EV$w*6zC^^XF(rqV3C0ue|yp=?GlZ1-3=`)T#h&3LW17H_YE@&QlmMPz^;68BF_&UG`AEx(ZR9de$3H_Q-0Njs6+h%zW+_E)BBkIwt-L()fsejDTP4WTna!VbRUAMKu1Z=gub?;@|j69x0l;3%h+0o#vMy#PkND0=NH#o#9e30#G!p5T=oD)y8wPXEi$WvFm~bqRDbStqu%Uh?Vq2Tm&LepPjPm?b>I#gQtbjyBTj>wB(=c1O(-q!o#}ooT3yvUyb@gk|mu2^OkAp6$p??U-Yc_)xl<OI<KP_Dw?YUq4V@p0@MLQ4`B(9u}R@4nLgRb_eXCxFNXkkcpp{pI$qhTjNl{ii_p#gZNKDBJdG9^vMD?C!H~6JuuSK&g}QdI%8+4oIU_45U6>2IpL9%?CV@VctkZ+7^p*nepIk%ml@QL{27U<QS9>O7R76*MzCp`aLjz%K`}U|G?Lg%c=wA9^tOR$o+`4wbbjfWg6?Xq`#XZIO>z={x_!HwrUq|AB>|(J7|gSqeXI`zfm@h~)!<VheEd&z_Dd|0&FM{ypRv9_;1mWCn`k^*@eY7dfA&YQ#jrV)pYtD}wT}{s%bi~-cV+zlC&QTq6MPv2-#u2VdYWW2c*4Ja%+Jy?zXrUJutq_i!ydE;2ry3Ef~sp7EWLox?T?N@#*vQ0e7&6jpc>u)DJ><zbV-p5ghn#v2QRh&bc4A?F<S|s;sb`J^48!!oR85B0YG+sW`R2hm&-uKl$ITG{iKrmT8i!r5?`eK5LR-zNvpgrYY&-~X{HsV2_1+rrIlQ1XAam1d_#xQVa&lkt%Xr%AV@*Z2aewuzJu3?wlr<L0QKB6zT&P_WU+1QLl*hTtZA$sIrFu|X(7jEtV4zdGoF&OMFvp!4nZUN$SIh!3GZelQJ=)XHxRs8?wu=jlm(D}PL`S!^9EO1K!(z04kCE|r6fTls6>K6<f6!iM>_1_&$>hlSn;W35-txys}WV~1uoG~Pq8wiv-AexmSur0G5N1N;#Ur00(a^akoK5}&DFv`%VAGw%r^4%e<&HxjOy1r77i2#2%bWu9+nO#@|L*b+D3S-|7E$=_Yho#TxCa+Nyekh7&j=TltzNVdLN95s5}1us<INoInn9Pf`byQXwHUDb?-p7Zh3u9w9XfW>f7FP01#S$OqnZZ2@Jv>Ex+vF=`}Vo3I+o+>Mdc53SygoiTD3sFP^$;)JS=uRnzS6TKu$DvYermZ3yqcLZ%KN*W@+HufW>@wF(pO)|jd`s6c1rx{SNbQz5bYSmg<Iy2~E=k2p|TLd0J(zL+_=1FdiIzjnOH<d1)&*2rYE^6Mdy?ll!Imnh8;HfhKI>NSuZZNz=x?WNnA1oWtfy7uC%E#q#i0h7{frD%)s9V}GOdI0=pnRS(n0DYC<%a8+2GrucQOu<ob6VX64-oWnPdt4J5_EfZDl8?Cxb0PRR0QvtOxt;8VzLGJ()fy}X3@oLuLBAV26w3%r^^OmBa%dQMM<244*#_WNe@7ROAz`H=yfU6=N~*HNbuZv+O#mh_0KPf9UUCiGy)od{DYE1{)XDBWDpQ1k{ba822jzzz%1Ux>nV1OG2JaeW6uh3yN6vD%qD$uD3yrehd@IwE=fFhHudCx|25}HuMu9GyWI{;4XotNq-;3;70&<5VP7vQ)r_zlnG*Mh>=E+rn`FY<8kVz8&^a2~ED7BwV(vv1h+H@8*TY45gg>ZT1zk8C3I7ieV1}sUSBXANwzUVLvQ^Uzbxe=({f-Qpyf$sK=8z_ZS(pl2UY9DR_b&jWP*d|-h65<}WXMjNM`gE5=OIpaA^#s+-u~`4+PQky}N}`G^52mbEK|zklY0pwpF=2fao8+$_B#@;o=kluy6qjG<{q{;InF!anLgaXIbR8J-D)%SsB<-;;zmh#*1NAcZd!TX_yTwFxE_}y8+e01!0fk|Hi5@S0-jN9SNRyV+2yx0=dbCJTRRtAk;~^HD2b7mB+rXnELC$1=Cum~^z!PUNw+Iz5am4r@OKw|56^T{3k(kejmh|klIQ)>oa5HY@5;oQ)=HBp&1|uDuJhM2BM0cQsq)BT3o~C<Tfe+~o(Br`~Ik}+AmGFmcnXP=&sl3ChCQR$9GGdPtF<ovE&j%5WuUhb*AiS9o<@tGbTbjw&{iMVRUsvIM7CoDiR7^&Mca1=nOtk=gDdFz8<k1uS#>`^fs|g78L9}TS;<aWP9FH@crV3-??}0iw*gZ~1QT?-Qb!vm98+<j3i%9>sklq4DQ=$EA>1lL5U~r3F6*#KL&j?f7R3J&`3+zD5!%0L+`T|mWca^&RfD;f}(DHjiJG1yoymf*xA*C}7!)~#@3|ZcRPR|7|<25Y(m_M&+>!5_G7IJ)R=(znScpNiy#`Wku70-$azhjm6v0=T!no51!JRSug^Eo{FY<p*B&<VtlHdX7lA0K&8hG-*3)@P!WU(8oYX#?g0^oy1Da|Vu*G+8Lt8Ji7^6-To9{K0+_I!IVv!!18e#C9$VHfE1uUWPez3O$>64N&7DNGNbFo@g#{Nk<R`n}`VZI$&~bo=Q)i*%~&C=rSLir98CSnF*zN5=oGq?*j)QT#R|_A<}+RSm_f~9IrlsuE!bR#oLf9S2|;6nAD0H#DGnTP*_O+r2luzxlSvrJ)?CR^$A`<mMJ>`pn6AGU+W3PlzOP}W)A)0q+&8>%SI!SAIy?=)cLEnY~vlLHcgK+3EEeEAo{UmgvH1n!Mjg9_(E{i(D4llic_d!Banj))K3oz%8F5%#@}o#gGzPO-x#KSUpd8dpi3>6O$3OXkwVeJsdS!0QbG;>D+;ez;?{G@BckM&d)1!+gzQOs(UI*akauD5N$o3vvS6`;FSY7Gff){27T{6D)Hah7?OxU+kxJUG>Vj)R)wUBHe2aaHstUT55+x-uMB+xWy%<_-RX2%XnILguR4DVZZz1rj*!81KRQV)Dj8-s55s77oIa@@oh1jBB?<VX34j_5z_ZbN5XRV&%t|a4)&vKD{`ssl|oy84|annb#Bc-4JDruAtZmED!Byw5y$E)S^1s$TDI6a^4TTo4)oV~eqY?e-G7Bt2bOvC~zm^czljJgIQpQ!`sNZlHwYkCeh(pH|Ji<c@-JkahQaepJ{p2gF(L`*gC+A!w1C}<rgSKwG>h->u*jJi4&u8p|=(4n~=hi{FX97U9|4JJR(Ym6SZQ3W`>?1XazDlya8AIDD{EWE~O+&pPxOS9?|6?oc45EL_#q#<1*n$tns<YjH!R$N5@ljx|1a-2Ylvnx0Q?a|1rDrcqQU`Q&_v&NYWaHK@)X^{C!tV`nw?BO58eZqP=bMW<sAU=?8;2xNp#9LvTevSW^uw<;l5;bTs>>9?5#|+`i&bIyAHnn9{iZ6aXcjWfCu=2Yn>(P7FKhygU48W5lW}AW%DiaK^tSUR2S4BtkeiE1VXCr7AKHMnr?2Ar`bK*q=t-6MdcDnuT3O*Zdhy6$*v@T)Hc2qKCf;JKPefgjLbIm(#$!?jluVG;Grk0=Wk75Lh+K!%<;!aq*y;p)4fSWi|4Q#NyvIQZZc9tEsxFzy-Nsk}=g1$&XSQ|MzW+ZARE)4BCI^00kWEw5bZNz-Pj7x!yTV86nSC#t>`anaP;o7r@`+3jhxlrj`3UYi9x;mCR%nC1B<}+%ov=C;tLP3<ONX$u8!A&|h!SdE9XF!nPt3}wEi@3oZp>>T72PG{E3j*_4xyFUNr|Im*tPk~}sLjCU3D1@F`nsUIRCoFiEF{ackl>fqN&YAxz)_M`Bs4;<lF;@)n7*Ch9-Askmv=WblIduIe^uF(|5{FPM>T9${>c_lyX>s8CGc^?G0d*3*GB^hhy=P<I9JnxLM@Zfm{!0?%QA71lOW{mXC97WZ&{pQ6AFErEvH&bA89klC11$SEB|tZB=^OcZJlx34K>X_{6JTvdO^m%^V%#p4nQkXy(a2>U&@j7=7Qet9|RQpJ5m>?X|-0B(Va1=%{Pek4D&YB3SEMmV$7654HUuB)3(KK9?etlJ&QoK6@sa0k!VMj2-UeV*om~#b_ACe*=#;jv{eQZvmc7-(IIEGoz~1FsILV)V;-R;+j>hM0C!uo&5Zw#P>i;st|T)CNy{SN8?1Z}18!cnJ_RleQQ&$sn-=wvrdyEv4y+;x((#9M$xjq7>|bpvM12asqG1EDWgO?yZi!Rv@QYYLMAXk)F?5b`c6YM>hQ%zN<&<+!&nr9AC!Ni7I=K}Gog#?-!>jydwzKFEuUn$v3p#Spos>}~no$zJU(E4mZ$_`UC1qko_dQY3rY(p8;6e8k(Y&2A(fA%(ZCg+Um*QrccQvF%GzE)JtqB!=;RJQ9MWfYrkK3>4r$tLojRwc+xr6wmBU&+|(>%|euG*)f@O`#YAFsxvQmC9TAnikHn`c2~j2hmb#cx+V(lAC=3#rsFgrr0n+}a8%KZwE<pJ2NIH;w^5TpK4(=;6<(miNi0th+5g>0c|+2>ZKE;Zs@z(v?Ni2^cZZvQbI?k#$T6{K{$dFb~u*0OqAsA8<=jY=9SWeh|%C^PbS*BKtC=lqpl>Zn<HCsvBVlMF2(sL;&Qu$!3jJv8z0DcWuNoDLEXLS~N79(%{&Y$+FvCRkUkg+4Zx0Ri2B{P^x~zS3Y*D6HELf%9y$qkvH-k-Djq5ieV4K!+6nEwtDC_BRSukMK)S`v6bc+J9I)Gt7=k1)lvAWR;$U}{bua<=dr5gyONBl<slO5RcU0%h9smHZ&pH1y=3+h2P5^GFC_M?<{0$Mowl{-mgX$^{E$Cw@0)VSr<&EytKBK}jN?1kP;VzH6BCWdaPKu$BQBb9rWtRPqdjvZbCKGD2nqlJWWXVDaBw7uDL{eIGM^Za5F{voI7CP^Ff1q>AiyW=8qQz~Rw#o8iX)DBK*muE2sF+nh{YmdEHH2w`_^3{v%D@PB9%5H-pHhLhLo$)oLq@wHTU`-nl^$RtfKQM*I^D)QUu{35@JwDDd(gr;sNE1(m#~OTLFUVx^`p!pBFag7}=*cG2tQ@%QS*}WHUbA{?$R@@E(^TKl1hYWMFzX<P;}ngDmFU9&=bh8K^;vioW+HkI1yTsO8jEn*^@*$l_X7uLvzT=|4x!a9$G1NE@-JHhor$Jo&1hPaHV|Z%w-dbiJ9#v#iY*Ol1gH^~^&MWdI<@xeJ=xm`4LzSfVjf9oQ@jC&1w@@Jf?JATYbj2C6soXK-L80+dyj!-9`u(LW%@mwiW2&wmnSo(0gRidBFAoN5x9w@Yu*41zW&m7p~7_}Fykwa~B`XwaG(^(LKxTCatoQTECor&q=G$O;SU^a#STM5Z}v>LYd4zBsZUb0s?=OmZH`PftAH;Q10*-Fx&%07Y=+fFKyy`)f4lJ~_E=!_g%cWWX&mTxH%Ee3iLzYQ@f0W&+y8v$oJ7{uS{tKZ+dA=^en3D9mTb60Tg(FApB~3?BjVcQMVx5F8LaSCVT)OKHCmL-73Y{#p6Jk%E5$h*mW+T^1p5ViV6;vUJG;9{Cb+=(=j+F*Lc`!IIXJ(!B-hdAwY?LE<P6SCr`H?B#Ok<W3{Kt5TP|M1AAY@FJYcb5LBY)@;p;Ps`BJ0hwAZld)KFcL>D6%)u(-*5D#vhaw&x?F_5PBp2EnJL1cZ3kb)0!JbNfu2wqvwJJ`EcVH^q_2CaJd2ea+oqgWEOkx0~<dR|_RL7Hm^qU&ZA2aFrBp1tK4bCmXRvX>2IRa*m&MPo~yY@6`o`V3~EI_m?Q9ltxzBU)t`i(JJ3x+rAA)HQ(x3mmDIew-r@>@<zv(d}=dCtlyi@9i}2Ihtsq(y`<9NJ2x)tj#z<g$><mf)Sv(+C`*7COO1`q3PB^X;}YXpfP+5vf-^q-%(F7mU8Whc_lc&?jg{FgauI7k8qkNnJ$amZDVvo&+C{kwpq`X2e*DoEH8jWD~a_JrDmNgZ$u8gg_YCWCWn!7Udnt7PGaKWwInXgV57L!3Yx{=IG*|=dH0oZ2_sbu(M+=BbtY3K(hWoZ%_l2=@bYnC;`h7+ad8&?BO<MfK~#a0L}!WpKk8TH%zhysdO)g2&?knQ1HzThbUpn7E1pC?`yk!Ec_dm*2yVLG4u#E(@wFpviwvh9kG!sho!j^k5U`$lEauOesZ+74#;v4_Okk(bmU)XnF)i^Fx3m5J|fT{iKP!%?}CgaUEetjFE&(<u&m8OeaeK9FFKd#3fUORCvas(8S?yp!3(p(KbHWm77d*f7mAaf=a*$ACnWT`GUNKu?W8<7S`#WXlsGx=j`{Y9T+@W#UCVI~`34y^s`9+aKa5%Sql2kDl_#jP)7P;g1pU|m)>Z}TEY0R1iuw<I_lbjy!n|_uyeh>3Kufv`9HhDRHG7WxH?!TZFZ)rAB&+zdWmBgktI=X#>Wd)AXz*5&*1AbNd(>jvNO}U%N$t$h)=B6YRig-<Ajh|QTu|TxK5N3^<cODnB8cTx;oXW=2`4hYK60ir>2qO2?zzpQpyX+ni*9Bn#4F(6^eT26f{!3p3s6+?PzAwg3CqbNQwxz#HVM1P>|h(2O)ng(AIF#D^680NA<lTS^EZfLgpm>iF#?*tlp!(jj%pjsz%wveX2u0NG?owF`8k;KQ3VuG;Gh8K=M6$4d(%!ym79%{f1+pLY3Y>;_yOqwJOaK<L3iDKo~5LFu3dEK(KO(uAY2g#6hs`5kb%<R00qd;NHV9J;5PwGLCDyq@;_(*0^!ZfHPscOy3$gVa_+A&ue$5^4Z9(Hq+Vox6ok+v{3i{__g}GOR8;w;Nk%A}hu2tq@Fl-Xht94KA&kwz%VU*ZHuK&L<o}M$AKj(DlN>pQWXBghayQkm;akY?EkFCRLg!B3ZD@ZzPKg4RWm(p>FCX=h$oxCT8O}m@kr$1E2$whtX$ZyTxrvTXbQlH*(&X%;RhsCknxbHn{AB$2U^8SXUt@Vn{7sjQ$DPMuB!1l@NlMu->E?34c270@2>l@#mCYreBaH9PuGvC|pyGDUT`h#txgvnE9c(w7#DzAA022}pefDl=4>F9e<wL$Y7t1?{14xKz?Bj_OlD<6WoDQ)My=c6*+5MW&1L9@qWmVI|w3L!$qS-8KS_U9?cY=8KX7S*iYn1(3Hph<7wfm>oarZlS=ny~vK%jfBl2Ob~-CHEv|6Oa@en_ZgFUv(@FU3Tdo-`vV=A}j+t|m8i3VxIRHR|3jSfA7Q=KOl0Q`(PR>xr|K*WFtBjcM0CzC`MHUnR~)1?zAeO~a8ony}^xd<jRhA(EJCjwhQY)BAkVH1A1vPQ8V1A3E&c1dD+H0|UdNw>Jeeg73M=O*wCUz3+8=cO7kLa5U2rSxi_g?U6l7(dV&om!q=a8NffFjn4%6hBgb{RtnduITOsez-6>*VuH?p@morz`dw6wx3~O%_})@-<v)t|xvzvA9dxeWJs6?8ZYiHr{wUc_v7=%`mrlLt9(0f+`^zUGe8|lvPpJ3Y7rt|L{rDbVK1+8GcE0<$rW8OlV9>n`9X@v_9p(KHcm23M=i5(4jaQ@@3Yi2i`ZHwb$i45|QSBU~w*(B-bLr0QBs&%RwQJmvYIcrdmQYfVdN2Qb0(*zN+ueh)Q4mH)!3|~fN9P>noPq@iBzj|({3s|5Oqi^MwU)n(-9nUB;qConY<=+3&quGzqA?B0NBXqPN4s^^G7zstDKj$_@cmo5*SPQ*I_ACGAt5@Bj+B}?LeBB?T^JWq%kD73cc;p@Kh-DW@yTe)(X|Zd6t*E*0VY)6au@!VQX3acFQRw%$YD}%0nv7JhtAtxTx>_eVA`E!CtYHz#@14#?^RXO=yqrK*U+Ez&QkDoCjKy<EGIvep!a)*dXXeQZ+~y{zdQJv8Ouri!lirY96Co};D9`Exqg_F^Vl8rvHK|p1upgW-ybta7pH|HDUKT(p}W@Kf#17??&JT1(X|b8MqD&#z<^;wL@5E@S(e6n{+%Ntz(mBSX=6m}ay3m*pdmAXfp;gYg3yLKMBYifI}B9muumnjES9`-iXzE%fhdaEY$)$1W)rDWK$D4o7>M$rNDQ>><1pA#tcQ+F9ZSWs)|%F4<Dg6^5el6bMN(0zfGUi+PkgPjtD;L)s!kP6eF4$bkUmLM<*9f)d+|g(Ygx);(kyezN{rZTtR=MCiKvHpb~85~?o1N|QcL!AQFMo08VnBC+^MGq4HzfVAV7z0hLQ#i8ekq5UrX6J+3m?Y(l8xsHPhwL3k2G0V@+0P)rwe5(%D2dY{N2~m$lbsvk>ap&xQq<v!}@h%4R1Ky*Sr$CPF>EYn%}8hPcBN+RB6@RP78fvD|(lpr!-?3Hc;Y*Gib>r)m{Rm7&PMCV|)odc=Z#E?zgD9@=vay2khwkOdqv0XFdL7{xFMmQ<N*ay%d!3rAy_oW_X;s78<HLLgUyhf_TxN$;;dsWs-}b7_hueC%7q(A#HJl1_&<Yt9U|FdD@=>*wsu;Go_zNY$9v#P#IF1C0<pDjZ1Q;3BXPIs~wIZdLLuummO()sUfm`15&uK9`1ssc^fpOs!fq5jiZDi;GoNeS2LzYAvQ=+GKT7S&eE^gf8f2FV+C(wJ5^CgoFhMBDUHDIy;XwC>$X05eTS?`Mo_L<N-=)s!J!TPzU*je^f>ulZJo`5fjno!L6qUZMP8J&Da^Tm^(4Gecg3?-yi|csttP)WwOcFy5B;NIBBIf7m~Y)RGUZpH;Os-jB07p=TStj2mi8Lj;~j`2=~;ik`OWp`!~BP;KYvlSE?CCn2KENUvdXC#hkk34!Ufs4Oc|U-Yjuk3}eHt4Tk0|>}9<zdy-bdW$seBTX~z7N0Zf*w;*Mfa9T$wN*EB6hR3DpxmF^%#^wdt&*@@*TXC10AohCm@_1&2!AuVuHbm^2Qld7&L>mbvA)%S=os)GhubY~$<v5;!Vn?6^gu#4sI1yV=Mg?Q%;h$<bLd+Z`lc}D|u*1yAsF)cWQG0)}of*E+{5U9fX)Xldgu)e&3DJXXW?U-fRJQI@X@sfPhzCi>(%FtGFZ+T(tiwKW`*L<-VW7RH&jexi<G-*)9Eqcxs#47gl{7e%%#7!<dU5b%ikcP=I+;r40m6jlDo1t}iH}X{a8u{qHy3#bZ;)vfVaJ>#VzExsOjXlBL>W!PG#kFTW06VUMG~_lh|6S6RHZkQ?!S6jvr*Z~TFb#R#Fu5ws;Vqyf6+s#CUfemIVSJBnHdUQv*BdtOe4r<hjpr`V`&=8S~@$YX?jHLViwxG7S~P@Xelld^Rm&jy3V#&brk}mlnG^}PcFe>W*P+Q&cvTa`A{Sr)3Ov|gOO;^1kK5xogFAB1q!=5NvFUnE;dzAG_ximCMM`-!kB_6lt}}aeW=uyiqaDR^H2aBAQ8?3GI>0n#TXLD%@5=O$Q2F^g(NX48j5HLVj)B*QG|g37#IkHBmlo)Z8U_b^Eyl)+Xf)<VB4d}>@WQ6iU+X9b3SN^4{z3{cU+cGqYK#*`zwS0vJz%Z1H0#YkAi)YfqUA#bt(}GHXT!pjIc>C@n>gU<}$y6%-0M%wAvprql*{{@;4I+7T^4<6vHm5g)?%AdV(cGG<R3G9d90ux<tFlx7IV#hm}f0o$1ahCYeI~7pnjva!wrFm@mWt0G64pd4_cydSgXc*`|{#<bBBU5X%RrY!VB>UF4N_6c+#x@+_k!EL7dl8FH&XG&HQ$`@RJd!iI$dHPNQ~x>wN}G?C5Kc0V(M^_3@Q5j0RRN=kgz51Rg$mg^lEn|vetlt}X5Grjf!^P~v<I2UHte8Q8hC}e~8g#=KNLmD`xt?VB1qa}JIltOOOj22&Dtz)hCc`9A@)0yt*0s|mqdY|)`KGaWZn{Aa{g^w&6zCVdC>9h7<4^UITi*ndJ&7fHMHt&MzQ}2zk0enKzn20ZMC|EosxLqEgaba%*NUu}(O(O3x`>gN~@3uUP=hP0Xr^C$Dd(26rx;Ly~0iJksrv!Bw1KqXzt(;E|we++AwU1en5#}j?Moi|)f{H$hGdT)`j-6gC#jLER4h#FgH-y1_3gznNE^cnIM5Ju7#hyy?*&l``$h4l?YbQU-s3;K?xs)>HMjXiE%tpCgfdR*ZsF6NZr$92wP=6G8*aDttF)VL^T<=M!>|i+Jp=#P>MY|3Ia=@K&y`*FgxY2T{xa@a-MD33>rZcN$49kqY3ocVKZ@MOHk?}eX+)IgAu`EULe?$LYV0t9{_*@-`{zUy*|5bxw(Mzh(VAud7oXZZm1~Tp_M`8))vh6zmu}iIw90e?kNPX_4S2p4|rI8(3sOhNQ1`0jiU6#3+N!2~{sTiqi58Oyy`y=I8oqTN(zD_G=p#E7!7JsG;V@6Dy($=n{_$3>z)!VL(l?NW)nQ>>FdTPW(mWsqECwe~1Ef#h3)^DPIYvLv(UvMgig{TDh8OdtFwf)49O9J4BVc6M-vYLA}izGw&ct(bEe}(VhPY9ZD>qR`o;t-n9^6s+LhwOIO$+j0K<Q3(*qQ1H4qo5sYD6Wv$C=WmCJ(CQeeI4F#f{4H9bYA+?_{0CPGOG*s&;j?C=u%Rr_N@G7`6TsP)l4ec|Chzymn%!8(PHUw+cUZB@bINm#ZzUSyaIEMX&~v93T@iqHeRR3)9h+aqLVp%URT!UgEN&8`o;7ZC&=a&dCg8zUnTI7&*%{K&b?UH^Vj9D+f)aZ`LQ+5h2o9>!}Lp7Xx-N<AV{*IARJ|vjkDAExpe)ZDN<p)hHoAnCJu;>jF6TNhK?P-bIN%~W#$2T-n{9PgHwmJop~fhGJyBI-90_d_u?Zp$S16=Eh-}pH%4_H4%Zff6|tuA%d({3RP>U^_z0$Sm+2vjSpIw^Bic>^C#9xeGlDXQr{0~0lk%TAsdTkX@RX1fPfmCrjRZU*&qe4kgBZ6OlBmd=M1o6Ao<2*-e4Y=tXA=b$mb3X<Fy&&RZFzNLE`c{N`7w>;cqO@^rzG($l$UNI?ey#QzgY)a(*(f%^p6aM#UaSj>cdbt-7~uPiIt7JDX(k|<^QL#eN@#OtrnrI%hosL*xd1;vB`J8{<jw6Defag21sBW=41Pcz<-?(zmXG~xvZ<nmJ(AN^2;8UDe3~AK}(r2EIN92^l8vl3N|tnHJpIWYsmP+s}n5s)6yxi{q^DT5+pJ9JU*T>4`r_t*m7dzmW#^Q&RF^if%JuSgLH$I9a?bNim>_{w36!!WZY^8)%>lp<;0;+$vI0Rxri#xb)aPG?c7FHWcIOVX$x2thw?7NXqs^jn3n$buV@Dt^zQ*QW`W*aApXNboV{Aj4-syh;>j<QZOXd;KUGfWP5BuN-U$d^j!)hagi;~NGQLA525U8vJf<JdjQ7|&%GP7$8lP-x1Cc!;B*4$whBXPj#8~qV_=IqcA2ylOs`VrIEYh-&BMK?Li1-0}8rH&dGu4C7_yOd}lAOPQs_HkfIjq)5uzCE3kGYB}7fliAxQ~<D6dzJzfpL5kzie-*!anl2li#11n(jn;=AV6F_nr-VmC35go6!hO+^Zp}3CV}J>5p60q-AepTX1#Qzk)PkCT}gS1bvggMV<a|A-);k9VazO8xK{0K)T>Fdqkfdu7gu}W4ZpYC!E89=&Q8CXIC?E>VIEh2S040#zV?IVzNH*E`$asIu!H`P;7sqA;?yw5op9=uq1xFbszdh1_87MdVcoL2J->x=F5{iQtM6d$PCqtrAOq~w6HMP9_tvx#I2rliDmvnIjouAun1$-yD-$@_dZ&&V1K>P79oWuu84&B?3Qssyf6hi&!ZI$3(vhUgwOe)=GZ=RKbpbnTSRK>LC_%*^BSK68GEq(yPx1Rivy*-C{;}N`#UW8lt{<pvRB+%gB!5cCNYvp(Vb0fr#Ub7;!7q!Qdyzqj76HH8h2|p;^FmLJXQts#$>!(k}D&E1J>;b>SlNeZ!(_)GL|wsb>X&Oj8>ugd+vP)JagVI1C?czQ)4vbsp}|t@**GXTltg(()*yn^AH#28e3)QzW2}<chf+GA&2VtHBCDFZPg_ecil7KSVb<hdulp~*9jxd&3%wwaL)K&A=73od2Ip6TVRsIob3}xl=OY~k12k7qbt>x>pYPk6N=LmOdINwMbzn)yEljSfTpQ(R}E3rchpCzMpFJ7ow(bKC9)2Zw8-3s4IdGM0rR6^5Rt73&0y=F$Zk63ISPt?7Z!ubEB9$to5xvQMPK$X(Geh?@ZNLfkS}9NSgX6xF4&4PA+UwTQLQ%Qv{;l@%6zm8X{mu;xEHXk9)5mfNfUVao0NiK6!#}dh)WC=(j^M};MoO`@Z24nIquw9X;r}PnWyo=h<1Bxi-Q%}J#3Ax)e{6&LTICSjj&RCQ^J0{2rk4jYj&dCIvrinr=%{5We*OS5hPM$lA?qH?M`z1Fu6NLX2|gz5UCd8gcAlb>lk|$g>88nY!8a_FtvM3+lY2r8V#&)X0l<A=eeVB;JZuf&5#Wgi_w`Y_iLFAq6DNX^qDT)B-A?3l9W<J3BhUT4lfU4n6^E@#2z+2T;rMa!pQ50=mGD!8;+Be8sfc*8crf_D})r^-0>1q5tdL6$Cz@O{w_w$1d-ipYUJEfxvX#+8eI5;5<e(+FvdJA=+9xpIXiA-E2|P#<1<Qh6wBno(^O3Ej}NLuq~=hEBhM>&lBSV`O4_mYX!0z?2BkrJ?reDuOyI?rb8I@XFAgNA=*TKge}3(Of>se?G`+h<8zZQ+F?yJ%&<`a|ndZGl{>YkP()ax<E}*&=Sy3zD`|a}uMb=efKAQYa3Y-l~WM!nJs(AG2!*)XK^Ag@h^2UVgCBw~8WQhogK0Z}B0*h*_nBJ@M0C9SRJ2^0VPTc8ID+7@#KeidG@J6$cg9=;u9OS(Y)ps172lAtVKd2dWFH7zo&VBAK9gqi1<oIhb&}H*w{+q=^n&7#u8l{8uW;*INBZ(M{%b5oTl!CHBM??T;&u(c>axC$rey=Fb&K+gAbYi>4@#&!bG7Bg4hr15bJjW`RNNn+mKPr@2^FSHVNMdSrV~#dt))u=lqY;_u+a&`O%8?X!Vq)S#<)&dXtkQWke6~LAzJOtKSSu4Nm5l3TgES*e?|Q81Bnr>M$Vot`l!-&l0*3%?Q6-vAH_12Q<!M0^h{c_}W%E?<96CaOX|cj-6xpoHPe52%*zGp#e>Mg~{SngB2JKEbEBgKc#A6@5pNZ92Scx3L+vP#IGx~|mX#E%T4@d$osHifVbOJ8(*x1|*vJ=!qbI0?!dj3B-k26yaXL|DS_J)T+idz(yXpBu@&mLvG*+-~NRGhcH>)2JSj%&MmI6pVlYXyb58fD)~bJbrugSi)EZ1*dM{?bBKwIC-LW~kMZ{lJWZ0Y&5ps;=l0Q(EgNE@rUKR&t{C@jvN;69=moLj<4KI>HJ&Rl>hj4lYz{U&KB$)E!t20+czIHbw1F(9B6roou-~NK+?aLby`dW6{0!Z?ruKW*19(9gLZuLw=gtc!-Sn9j(VRp%ea!WeqYU=uu>bobJ>|f3Tua6F0!rL6UO@a8yg$njc?qQ>;x=bW-hL(>NmodmvoqY(Ls@FExaJ_Th8O*E>J5d*N^*tt{>rb!u7W1%2{U*+kE&!D)NAJ<BPWt0?l6%v4QLlBDF}-{(j+>&d3T@_DW@%`n}tbOVO_6PNZ5;Tc3c)gSbpVc)-^vZ+*kVCIYJ2wVL`<!oAuRUj!c(ge38Wl^qIDlX_czkjMzF;{|2CPN+@zDZR-hCn)&aQXrgn2NjWgBejPH!gLviifPKZU3iu)<^Y4ki<6cOCMcEoSfGYGN~8<=HmaQJruSe$Uz4Lh$<0xv^{I6x{ZM%U|cQrf(>TVe23YUPS@pw+6g8*MV2AU5TXm{%vFBfdE_7hS;IE*yPObXqNaG6^r-9x``jFaLw#g1_af&aG3_X^s1kgTP^`+cosLWgRh0Oua`HX0C6cdfHlEDe4{9x+&Ik3bX$-uOHt30sKV)Gj;qe8uPTv6SV^A>7C}HZ6(W5K>)o0x9_{Gq_(yf77PW<$g3UnWPQ%t5$=sd1TXA#M^VBFVB`t!xaJ21@DHk#Z44e=1tsLU+j+tHmi0hH88PU5B(TdNL7nLg`%7Ds-1G_FHDaTOBGUubAZHdMmlDE_HB2Oy*r4LJKK58)vEJf7i-`6Q75DoT`iHf$nN!2o67R^LezGxr`%Q^7p40~}G2mgR;@ne>#DT6%9^{x}hRhj&siOx~Wq4y00YQaDwLKM*jh6pC)e`miN%S(_D$0n*>dFG`lKubAg^T9l{Z(>tjls?weLcQoN{qNNG<CE$}zFOn3=)T$y-NInriJ<qTmNW->(Hwn?`#5N&rv=^l5R8#_|n&M2$@|w%m*G3d%2tlw=)ZwGBDh;rC5qp)!I1w))S4)Qq@y-$1wR(*C@Bsjmh9P2w^dgzq-cn}2&TiZ|`;HK4YscwHn}H}=9+Yz+sFZxLP&v#X^%vLxYqq*#_FHKh?Z5pgT#yER84oI^t21yyJe%3#WPqOYW(Ph(sLlWxz!ttUon5Vh<!{s&cJHK+K_skFGlNMY1d^m^SJJ*1CjzK7tdSvU1%*I=(uC*U_Wb=eB7lt;NQ=-XY-?mC#}t@S(ZETw$8Q`fYWzz@Qmr<&p5_D-y_5F>>7aD6)OZYcD-bw47byvTndp)ITt4RX6i)Y1644CX%nirwU4DmK9S~9`4}^M=O!>idT3uDEKHAmBTG@<)L@-5g3IigW_CfJcTSz1Zk6MY|`j1R`JB&n9D6*nMfrj(y5GgF#Re2+2IQNIRfWmq-HWiuYjoa~5mY4~d)xFix3aOs=pK<|8`Xl-e@G&0F7>g^lu$wW9%AzXoQ}V?Nf=pB+@^~|ftJx>c`$~T7J`8Q(9#W4cIF`zd7@|CMRx%=Dm_Ek1I0ue@wFs3~JXFBfYJ|ogb{Z0<O@51gwK^oQR=cWt2YGCN$^xM<2$1Y9m_k4^G=~U+y%qEbCUub6ae$?&PL!A^PGRg$m5Ed)OcoZ69Qh3Kb2>#Gk%gv1Z7-|C$I=@1?Il|KCQmtMNc>7}xYlhT-XrL|aAdaOdg~Tdt6(t4lYNz|+3~%}_FY~mN@8!5z)=<zCG3c<^c0gZ)FR(WW}Dp>6VISI65>1LKa5`LQTP*z?hH7*iZ(fN^M#heJ5eO)&}3riOv5-fjzHiD;y~BJK>BpbyvEqR-EcL_zS86FrD|s0s~`b8uIg+s5lJj>(yI(Y-U*P>?7rwmMxt;A{qUgi_SFeGbQFdnu-^@qZ9}igVG^ND8tkY5HH)l~SR~>)i(d)T*A%gse<RGA<n<!`$vu_FFGcG|y?B6`J7*@oJ**ipTM%7Qlq2T}a^}Tp?!=xW!nT=g?FY+dH^rQ0_w0M-z<B#zX;NbGn9Lr&N$p>%Eelz&EO;WWQh?brLmklnYTC0?&P%)ewaqNhl_)Ii1Rq?G#)PVX3D+K%Oe5{L%xE#$*@FKGsa?ZcWHgv#3GUG1+MCCQYAo$ja5b!QL47UL?*_KzKklMRWD=$P8zX-XMEs*sK}8)vfZb0oG!n2PHqLypq_d)ld2X1*2dZgbbJZV};}m=baLGkJ>?AGMAobNj6l6q{QlZvDaf|vi$8}4U&Ej<sAuaUMDH#casfdJOdz)EnVACZ`$)C}GrluHOUEwwz+_ZaWCp}wNRmC#Vf~u8=Kv9!S(zLqEXnn*2`=N%iP{2?O8AGFUJq|A3YIP^TPj{uU|C<`laWF&U8-GZH?1hBWt26iy0~e^;+S@qF30UOkumsBhf2BAipnTePazZ;+pMjf4E-Z!7fMD+en*JU=K#m0!k}M_{QVEIP$Dci-=Q7kKIT&NRg;4EH=go*9*1d`|WYE9FKB<oHFhMM2`-tR=v1;~$3;i~$uK?m2hPGpi%YTXq$%GiC{iwpA9a1n6j2Q2d<zi?;L-211fGT2Uh)NU%BQ|dhh7)f|Fa)mt-B$>O>7j;r!oHA&)di{YncbEo<PNZo$*m5M1GBGUd8LzaQ-okctxK>I)1LIuiY^8j6z}Z0rkn;1!+j>OCq$H+?+C2%+gPaTXc!5Z*!2N)D6Rl`GFiTplb-6_S-=eXoq8$nieA&!j(5Z?scfJEgXJ%<)wAvR!Ei-rKTX!JDc5smhmBgcs>!}$C}^RJgyRICzQKPS^(dHyA93?(3IOayN_ku}Y+G(fT3e)&HkXqzjlsQOw4xzcpvF`=<-Gy4Jq=Goj*igOu!Dp3gn^+R_fk2TEE{!W8YpjL;-mdM{&du(OX6OMmX9jCU~v}zYdR|fLI_2umL(bxTU~2v>)sjq(=;{d%e6&JQo&MwlqEQ5VG^kGqqukKt9y*mk3vQ(mi)3@UGlGQD6bVDC#Z){N7xgN^EMS`xg>^;GR%aS<AkhveTlMg>Ua0~tNcra3=fS}!yg=HsfzN+>HVB6Kw3?tq#=l0&~%TNKx36$bCk;qagrr)5C99{K*KTx$W69w4rip%1KS9Zj_zzXF_qA)b_l#gNWEwiBD|;*ip%Di#HGh!g)mYpT+GpwtoH<4d+zG{b_HK<J7|p>Z-GM7SD()G;=>@GIhPvoTq{3(atkwqg$){$a;qqAVIFqxEWdu1q^BZNQr$EqHKP{JoJh4A=sqr&K|Xzi<H0#2d=la|8~2WOB?d+q!bk8bot9Ir0!~rmAHBp)Ix&JsIEIsOZ<3}v?o#3ie-J+5x+VN_VjO*YF?7-$J@DT3Opk_=H8HU%up5PZ`Q`2k2u2jNSbFAcN$U^n&pj#v(cai*VpM*-GBAiTR|rK81VP9XxQBdV^#$rQ_@I#Ou&RFc1{4k<!@g!(crc^DJ}jHtDi|lSFH(w*L?rb8Nzbi+Tau#TMZirIZ`Lgwc?OSk>Y_tbTkSAZK<{)JNQ2aSxB^h@OPY?h@}b9(HNBar0{2YCqZ2nK%u~&-Uw6~tc~d*ZUxz0N1+sT}sMLPjV=h!UVY42yIsF(d5wJCOE4VF#<7>R~eObGI@5@uk9RTj+YSYG(uv5RHp=(@jN5DKRcr>`MtD>z<3{fHdkQ$g&yJaQ*SqP6yC@z}Bbf7z9EoGGxI$YddzGD;~NcQ*)RZAFD808#M21_2=&dO{>?T~IOhn|~RfE3Dc+eJG6v?nhD$K>AAO+KIosMbOssinBD^?heC@dm9T%mcO2TvUlWqTyzM&xr6$p%9mS)-uo3o_e@FmI&lgrDxk}8)H0PUAJ{Y)aq*3xB=)>rO_YtR0jMxm!qM`Plxq1FuNZ{AM$iVG3I!DX(nVyE5+!X-B-<00h*3nr6by*i|C1L*1A6*tiqW0s6KzA&HIP{z<L6pUWoMbB6Yv&WLT2V`vTS_sG98UH&FP(E)pA!l02A_6(|@+w`Ztk%%iW#>d{V?9u%!N2S;(djG$>inuU$fO))J!6Ob=|tG(CYt;4Zsi5SlkXqw1{?fdrC+6b4u9=bV>R}=XK*8-Vn<rf|6COAjOF&JF?{bx_=Aeg1YJOa7ratpm+<60P7BcpsSJ#2tm0U<Od`ela2Do@t*(%Gt$BrYkFpZi!J#EH^R{$;lbo4`uBKSN!Cp6dOwO=QE%aKzlFkI{x_$hPOCK)z)Y!m5z{!>Rr65YP(im6SZepaCH|=fT*e=1{dm4XEh>eH=UfQOil4@@rU{)eW?!AIsme0;7}Fgfvyw0ZHK+S;3}pp=OzKQP_=<Krs^Hi;;$`MHS({ZVP$`&bLlk=c*VqWds_8B-Q!+>5jj{Ure!IgOLKc2oj}{9j6-j^xQ+h8zN*$ZYnD2^0WcM(;hw2GgK3<UyHpzElulCoLGcK5tcF9(GmX61!K}&F*ou+wxtB={5?kiE`H|hnq+gisfhU@$iFk|u76Qn`amf@Nk=c#fOE<em=pJ~K#IPRe{JZRBMP$ESfEgkFG1{<y@K-osit2QAcHQlYgquBoz-tO2sl!j+(vOKPo*R>9uF*S{CqVgU0k${B{=H}=ue@H%K4S`pCy7yERB6}PzF_o+qb!h`1pZ!DFX~#ea`o+YAYnilafKLxknm&XV0Vl;bDu2EA#ag5AKCoG-!NP@c$i;w#K`<RETP;5H>Gx4F}>Lhss&^+xeaD`MLpX$~{IcNA1V*i7XH#iY5QW|1!e>SRNP(zpQJI%)6vfcc^_#m@`KK{KCcIogLMfTPnZ_B{+kSQwo5Hl!}p^bQ#uUq>expYkh3_7L_70lrW;wYw|JFZ9VouyACwH$&zZ@l{N50D-dbQ0DashpbKn)dIz%iE>mADSHPo=)1t92qUIxVDFG4+rIa|Qc*?WwD_5shd5c{YOcS|a6nL@=<VHx~QLrj+<&z~E1LzZ}NX1@c`?sn}ij6_pE+D|r%lidS=POfoza|qs#_S_6o+AREOTiuQP=$nizo^zyjzJT*;;@XMG&IgFkTk&dzp2}0yMoaxr5&YX-65PpOC#PtCzK^pfD9R&F&nTSFsz^bvnnMZ$|i9zF&$#qO`_8>l>b^(QI3JnTH()uKt!(ulzcuoex<#$b7lkPdxg8f%Hia0JVCk63jt84Hw1#dvMI^pPhkK+0~6NN^^)ym%Tpa*LNsYb?4+&5L#SE$Q5qG8DRh3W`2g#8<$R#llgQ!WP#A)^uoO28vKF6!_ra{rnulyB6hAHO3=fe|t5GkqT(=I)yA0Z3YXxFq#@eb=#Jy4w)6z}daavX(t_edfis57q!3ZAE=Id-6*sgYh3(?VgN)N%{|Kh&aoRUDA?6GFEx4GXTGB?K!H=Ab12a7GN0ZG5hQr1+%TC`jPcsX5LF!NZplRWOAV`<s#K#;g_c5Fs$L86>d4}!2DA$v>TSOp1tE;Cx3I3M!dX4bX^d;o0mXlqk65W#-XK>TZ&4MmZ&#xtyT10bR0UW;Vjo`-4-;)nhEur}M=;ma9q>xg^L@H^$o&gSDAmRB2G`vrYkv?0;bxi4R65zfI|hGw*AM(-zA>P^WM6S^v`kcwM|h1N7$>Dwkljg66^wiFz<KzYTmuHb2v=Fu;4ncBJFEKQ<Dgc#eYVZ7<dJc;=kj|@GU)5A(op@84%L7Dza-GftAp&W??%KQfbq%eDgqbW(DfXg1C6yzPV!c}EI61)?cRlxmt<RP_bk+&ISVte?Z(4vjExpR=3b0$X+NqZ>&s-R}Q0%#LMQ%U7=4ZcL<S^%RA*vF9&X>=>LDsu{3AI+`QP*G68SDmIvCY44R?y?PaT6F=HE!D<L4SqK_)w1NF@BehOTwY<JyBYdojzO<+@>Z-aZ(Fz}&svgrs@lIS0&af3PhdVNU9I(JV7tOrjt~oy1I>e?Vas0VIU0;?&dbPZ?+vHqde$bfJUIoTvxy!O`Z-_wEdg|~Ip!A@vVy&|Hi?!;XP58p9~Ul@tC>S>bf*{4St**6$#C$LOU-b(!Clt<Zb*y$6Y1Qxj~ku)TA<Yhr(+h_#Y2w1ei#I26y2!aRK2p;4D;^rH3Kpcm5mFKmBXMY@U1&IJ^NB>0Awm_-F2hEe^Jhj2HUd3?qeFsX{WQ?12x<he8NBGt2Z6k5PBHP;R3J_%n3S%Q3_oUr`o`r&3h+4o?3@<K&_)pvsANvNv)Z1g947!j=`2B5?$IeE?X!Ml^^Lb#+#f<0l7W_5AiBy{B`cOf^b$wmKjjPNfcB|<;6RqjHs>54Wiv(T!-aZWCk1sweRutPGJOLG)Un=z`FsuevjDf9e@R2plG$8%UR_UPzX%03Jl;eWX2^!$+b!2t$^6zBX1=e@FHu%pY2w^fd~SFUIA<h5m->KUJ2dO0%RjPq>0hz#{+e<Vw6T*4HFMGisG?6Efi=YuZ7IU0Y+G4nKzmjM!K7ARUisY`-XGYudsi+yu($7Qr)zTC}bvSVUQH$yX&HHq~1H13i|pJ0Q;yrx^ik3M3}2l_(PW|)1*WA;l+^|Ij}Rc)=bwN0#?5BU19uH&@1I?Z@Lp%P!$$2*gGib$S;-%B*zJ5UF*4KFY{H1!{UQyzcERz)8bqBdp`*KNcX?w=lFXE^8yJaM)7KC(PI^Sb0QZs*w0)$`m(CoYr8#uUEp~%5d`6X8nN{?@*GI<M4FhuKl;90@9{Fy`$vcq3x%y18~k&d4vw3;2&)i7QuJ3;(Eh?y6Spuf(3lbK0SDqFZA(J+L^{ctd=i9BBHTKiuNA4KF1LJk((r2PXf$!v)=Lgz+S->Fa~;g`Cgw#g*s^n!bIC8c>5N9vOPklzap)z8D7S%x8^udQ=9X~MWI)yVk8s;z)U#}xMf1YC451U<C%T;>R>hNsU9l@PEW&<cRn_YPx9T~rb)InS4(Iydu$5acCt!{mycNQ@Ch}HOLFD7=rb4amt+`j77Vrk~vEzavKW+3kjjSi^_PCmz8-|9VmxTy~yjeUIHOLG1!YVGzc>}u}+S_9`XN0&mjB(u^GD?C*LRvgRX;HM7>aGUPOllO^B3!8)JDf-?sT=|L4GhWTJk`J&_J0aD-M10p2l%DwQH~yzrT1Lt%YR!sIzihDqYFcfcroq68}sBi>*yt<paInB^4Jy)&BONtB|b71fXSNRyc~-hvB}a9mNYF0^)v)ol)-NmIYU7r8vCkX`g3Zf@x}v~oA;h_TbW38Ad`Gw4F(9aqo@_2iaf^)3-<S9<e5YKsp&Z1(eHI~IE-Cm?YR8Oa;HXL;A*fod5qq_cC;WOlG(L0`h9GUg>EP}tEgEJ?h-X?8Usc|V2|VlEJ0d)yLb?lY(&rNg61fum`%bG+@#wn@4T*qTh!WUIB!~#?>*^WM8-@(nq}E@ceqTDTBqJvG@u=km^2#<fxn};acX*>#VzTmmR4qiD(W#3-e_g!N1Y)=IoD*txaDB`SpTj=*wXm0q%jPm*Gr1=>~V=zLUCc`cDWv8rBS4OL`b3llIo?&#s&uiMEMRU(}f4^eWE)qA|4$k(|rCjs_o`jsSh|_r-beg-hf1%B^bn&jldM7AS(YnHA{@H9DhOBo?)xSr}gWv2JfH28E!9H*v0Kz1~S?X@XM7f0m`tZoTgL=L$19|07YUxQFJ6kJA!H|ctzY%oc$7eRujtw=S2BRk!eao6GJ)g+wy+tSG(*cg%lQTfM5+o0ke@Qh7jF<0A5GYW|#k+UKQ(|@>V*rAgwSl5QDXxo3E*RBW>3sWW-M<9+wW35fYnT6s@oK({WX4ADFKBJdJ|yF9nZCo<$BkoCCGoJ+GwQy!-i%mEeoP4g3hM0f{T1%J&{!!gI7lxg9{)DDmo5x&gfeSnsiE{_cmaX=)s5^B(qJq#{CRtf5broH||Z^(X<UpY6?~BOO;`ko{`Ra*P2|XK?YNh}yUh!~*wL_*k(WPRi}ID^A_iM*2vNTtWOM6QPF>bU{Y6?*n~f;)1@e_jANT9~eH6{fEVeY5cN~D@6d7gnk>b0dRtc`W%>ET3ktU_Jl}En7`o;!HDaE%Se{V{s7SC#jGv~WvY6tpKye>BUrG>rl@QZN#6N}W3B$M2R=O1k?R%LCbT&oSm)X?onxN%`Imh?i=}9{oJ6xHF3t+_`N*3HwFl=HplLK)q=|0VRusbTE{Ki`to!w)(SKZO{m;O%|6$^{-8qk9rRBN|hQ+UpyYzXov^vVH{-8&E9#nykjCoqGq$9P1s2QsIx@B);h0@c8F=BJHhQxp9_=P!FV&j*^WAo5aH@mOLdg}sCal{Y?oN!rJ_(O(5qOsmB3$HPPc{;6_JOzt1SZYj~y<qW3MZ~-a@)2XiNW^f@VCh&lnkB7d1F*2jzJ_x!Csmd}F?#%}VV*$M8NBPLup;^55I`LJOl)%@Lwbno*(z*}Tf-OU9X%|o&eIBPKd=PY&1?B12!8#O#@td?NWo8|jB#zUW4#@@94|ROgfP0BWo=nShKxv8GsO!Lpt+1Hq@2A$AgPU5gp(ZBZ6bmQ0HKz=O91HjnV*00@a(3j$3_otKB1mTZDXvjTTUV(6R^VFhTtK2dV9Q2a@T*ql=ejS0XwwtGld*u8t2IyAe1!+1ESIR$HMN=r{j8XD#r2BR=ShZD-aM;Yy(bp2xn-BLw5kh2cWvm=<7$-3ggJKoC2P|G>_S!TQQo*<<M5TRUeSjwMhYXPBw*6y*3uVImcNeQK%c`h+d$`OI;~ZGziIZ@zk7(yT5J>33IuF4T9I_0#0|RftmhR4B?euP`ZcY3F`VXODA8{`5*QI76&zInM47fvGWokeRXLmb1@Lc=oYO!4_YQ91?LN!v<qGjK-Xw5yQdaj+^Y@*@Oc-UUSiSy;-IL?A?yjl<Ex0T2B64Hm#ms&eaaRI*C<!sXb+l}Ls*UVHS29h*@9EdGT68i{g`YyJmIN93LonVD{$32{95PInkb@JTSsYB8R>@Si;ol|v3?)R(T^a0QMg5sX&4TN*_k5uOq4>lu4jn%AXNHLA+EK!@ZRirCwiXZ;EAV@00iOQMG%;D2NGWN2*g5}(GIXmVJ(b1O*_aiVGH(<p<#nV^fE@<5A=9`HU_mHr0kxbTA`>eQPoNfesUTqt&#NbolqXZKS0trUf16<3o2Zm@K;3_d2sf`Z5bE>pV;_8P;OfyoCC3+K^c$e=u*_#mBwVlBLGx);0hO9%QRax_v1j~F|czn8h;?}K%_C`9D(7t32S;w$w&kxUkb3x9$=y?3U8j=r@eMfGOL5M@wFCk4acE@*Xr&nOplf&{VOAG`fSgzJZ0~#tICw&A2^(dc_R3t2g>X~)rC-q*Y4_NWf?|V;XRIKgkjSfU&;kz9MqHDtZ+iDigL{2KpI&uLb?@OtK~j_Ng0Py@qV(CzV7~I(>zzXW_bXsY|<Ecj*{my|FU`tPNNX4eg({dGvW|ho*}d6kY=&4G(EHuI{idVCN~L3Dg8lfVb{7XSOh3HcB#A?aVSCVi6&lM0*GiGGi27ZhgA3q@+25~#Ys{~=RJtEXHZO?0H~FGh^IiqR1qi*>xpbU)G6VtP45IBgJjUGMacHQ&;fuF926t83d9ApN(%zgAh(;Pl?W|pU<*$p2#DAyqhXWm%@oA~ii6svP#CpL7OB`C3M7YdVI|1Q25m-me;suoJJ2>ay75IJF@m28!*bV+LvT^$fD4m9MNAl(0wCdL%iCk#H1V5AkaR*z8he5tnI)%dRbGY%Bua~8?~?{t(a&zxOd?Wfg{7yZXMdN?a{+#qn)Y@Qs@fsltUBs->Qf4mZv!r;gNT*D?3~^&*=O!>3?^3QVZ6&kyKuc;G3OBi-uMRP9p$PFl{qFBMKjU@h0YS>Nt?m{1Ylk%#kD!$wc~5<!Lxz!E1O&~VYn`bu>>w`LlH4LH7IQz5)`Z$h}K%xcEm9820efygdWGaofZ2R^vZ3xpF~wj<b2;}(SZpekia_>0;-ZAxrUC~Z_eGnFfA<`ksVdDn=@g6P_}FX8K&)FXAo)^3LrP0=00zIM9*Z_`9nDh@Xt#VvVc3oqsdM4xIV(Jxr^ofoZwdE_o{FN1QvE)4y`I!Cw&5<GON_Hq1S)ZY}-qt<mXSR)Qr}tbzc*l#p|NHFlXUvGC#AEA!xz_KUfF^f&_%}Cxne_hv9|S?+j+~1uc!CuYxusca0@!wOvnj*gOQaF}w0LctgijBAjWxH6E6FaewEv3Qb7)rqJ_9iEciTPCzm0t4B5|hjK5YsJiOG{X9qG(82FJE++6lasw&+hHNnwoaeoS0S$kHE@^@qhk8N{#X;Z5U71P3hlb5AEp-$!>89?8<xf~XbWR2%Rf)LKNoE`hRy2iBKL0%#Ic`^gk5nTpCf7t$K_k-#7gV!xG>Z^ZcmNoRb|Cj2bFFerkXVc+?&9rB+Y!=Q81!=X9CkV~Ec~W=rPswyObTfvUZz@Hk7O^J3bKPEPVtHBGYF6fOB~EIhnot|npDds{Vaw8{W^W7ULZ?k%e#z>9QBd_6g`jvRVBcout}69Cu0gUrEn^o&g9y;YvZu8;${?N+vFdtia_{Z+b*RVKf?ob7~x2Yz=73eEj?{*2O`X{iLRmc%A$ZL8vh^az*~h1s9#u!g#tr#D9Ph|M+jX9N+5$!=s^gJ<>+Jf+BpNTdAi&OYRzmm5Fk}*VDj35yb~Lpi|%)}5w>WAZNeREf#mw{d<vyaHe;ppn($x^Y!zX(*sGHGWH19<9c3R<c_9)OS%?h-W-}CBoBcNGQQU?$8kd7NEKCBO3AI`xf7rA12XMQBkeB#qFNZ28AZ9V_p=3PbfOAs7;oc_(xiB$eSypR=gpWuS6w`+cs>~0tU@qXY_-afZ#G%jjteeFUZqR<R-HeM0D0rv;EzzO@Sx!-k19W|wm*ZPZN-!ca-YINBak2rEi#T|tP1J_iRMtoBO2v0fu5&t_Fh|rmIVh}QQPRY+iIJs@lfa+mFI9!!SjlkxKDM8OTaBwwr({%NT>vFZHNr%$T?PdgtWN;+N1^|sNs%x?jt~Px6MIggp~A;zXUKGaodc=%Y&uDtO<rfL6Y^9tG7KR#b0X$*;LSw=mz&OzQ>1>wybYNtZ1p0npiF4aky_JEkvQ;=flsU}7BJB9bd$!rA!<zyUU(ttS!^p@DsBD8MYAaF1#3sG!FW!p!X_TiQNeGVgO;LmeJ+iiAsVzaYt0ivzvPjCP3=;A`gKbocL*H?V=6|Cho$)qO`{Y3eP99qpaF3!^!M(*D~p5EJgZ-q^I`cO806XfVA0^p<jW7PXzn<4ay{~vbaql=KHBZ1uw^5BFeiGy{cFH|P`Y}j<ba`K{|{YfQ*u0c4u$I*jCAL|h+tlKaSD;Fos2=KWut7-IBarthBcZuO$t-|Z{cL~S89MB(5PGImIbUmGF-4EQ+xHqyR(sI+I)}Acqd3SKvUKB`wZ&nd~nr+@w4XNUs3xOU(Ex3o*DS_+hT^GiL6Nh@~mfIj8;bC(A}BqfZOmH7=~(QC$y1x9*4-!vn~(|2LDO*yWn~{xSd`-w68QTWsPs+9Us-W|LGY|(>FhI(0yn3Y=Ba8yH~_wneOSmH}A=j?GKKHKo*2$w*Ib_PQDfGk3G!A`{zo4WWC1W@^p=2u!33;keLy!&+i`XS^vZP0r}R=;56>ywHFWo=12kXw!%IY+V<gi)cW6`^NnueJuXm^iaHm07^4*!QyKED*FSY(9i`lt`bN(4xpN;AKv49kD&yB7yAD4_5ju1WyZf?m{|}2mgmyc@9Oz60oS5}}8N&C>hW>ifjGl+SPsG~FB-~X<PE0?Ekrd4(?~_e&sY&2TVOs~yxqd`40BTxWPtKYirgebZ!(v4~bt*%NlfqN%Eg73wM?cF#)(MqJ=`6RffQcY>sW45-RFz0%2T5BSPcG?NEq`!w(vIPJGr{UYeI&Q%tXtr<fD*r0Ksu<P&LV8qI@VT|Qk+x5E#9i3y(bI1MP?VL4Xlmphi$8&ApU2mkjhMLI7Ib#?MYt^>;^hEAux<hwQJ}mnkL;%%DQo*;@FG&i*lHkzDuac6j0!MOiDxBqOxf!_vD=vOU7X3E9pC{YjXzIP9jO55N?t$M#RCz6_?gAc(|t@COsZVPwc{(%mR<Wkx@3Z`Q{+k{o{gyR(6}C3+Rnn7|7U$QX#^baQj3ko2o&d#XGUOCnxdC-J~-xZ0S`l{A=nsgEgvMpM$Sj`yjUtloEn!(2WqB&-S7ofv_O~4A1Ibdde+#0%yQrWrlP=e9OA#bpTS1i-oyqIcSy18*^c~^%MmY*}I(!)Ii}Ii6)bjjziwpCpUbC(o_X*XwSGkc+EX`8=TvmPiG{_gPb?o!X!lhr5+s0wu9eQt=-?cV6E$fapoOveV%2;V-$fBv7v0nDyeOG=}q4C05M5asS0V1;-smjye$lsDkh?kb<!E^a}bnrk0Pf%(`{GUkI`(sF)=OJ{j^!uQ-Z><*O;r9yzbTFsqqLrQMLpv{aLF1M>W~`bR4T!1Wx3LjCF!BN!w)n0-^5lnn&)5Gj+uJt=jaBG$EGj!w6j>WfB?|RrBlKx9iE_oSvMC4KEO{gNI1qI0<28AP=IWP=dDm|HiYDTU=x3!trvG>W&x#@D9A@z)zaM1n$yRTAO^15pgFKSoI;61v)*8lh)|rrk9w`u0M(F8F4gkz{Xb}tz6J{{5NP&<oakCpi*zsIpyH}I7vxYR&YcFi=Ak*hY?CrVu1_$uNgK2vIW9JCd4@Oerx2>uO_Rd4|?HU1GsV2IjpbnN4S$)_C&;uSy;<Nbyjss&Gtnz;2KLeZQC$$;qghT3}ywOGZ>vBk%l<aY8mP9To=AXt2@Gb8VD)31N-qwF&L2_?~sf_o*72w(e>&J12fp;kGPb`m^obRbKY8_XM91CG0h<dAFt>T*m7x|J4!tvKL_dCwLs^_C3Lhxqd0V^a#mF3?pTZjjZfbR9gy-y#?iqM|7Zz^!oZ1mT~zw=f#wOkTtKCx?n^*cCkd_{L-4G&JZ(G|1p*j6cqY=*icSj(ZG*gCSFGPa&q;6KL#Y&w0lj&e2(dbCQk4cr(+Hxp!DRD+jM~Y>n?c@RVHD0oh~G^j08NuF`*T*V(&GH?9f5P&?+-kC@#Ew*i;;1icz}vY(iJ{%PRshn?3zx#q0!?C*l7P5BQ1=+Fl-3hQvqD243#+ZHJXraw;Rd(r+aC5BAF|Y@}iHBu}3^Q<mHhdUDxd1k|3T@%Tr8=;ZrmafbZ0XU)ISL!+GGp9^z0s_MwJ$-uN1%D)R#87a;+&7uzMw>uI|aFw;Q&$<MnY8<@I{G{%ri($^!uhb8&;Y^Y64(aET)C25)z>Kz(W7;wqFOkwP(*Q0iYPq!Y|w6VYvP9=w6Yux7{XhThcfIO%M@sNQGn<}0vx8gsMF2{QdZ*i?tLdFtO)bYr}ouN9!V<`=bP)HICO(<6?KP$RogRsw{e2WNuPDfDeECbQf_IAc}hU4|_@Re@fuz_!q6wvTzwg88)ClS!u*W`>XMbi2NbL%86<4r#P`vJxc$BRtVW+H3Gr0)3b>cGdd&)?fd%WORdW2!0AoI^m6+JJrGhMgd<`PJj<ZPTd>MG*39pj1b@2B1CgMkJ}^HzTx_&Z_K2>3ds#7YINrEiv4wP_fSHpT=(Ak^>Kc73ZEeY=gjHG0`(>mT!(>$&!LwN+JE!Y9lIvR&qf=Iy`Tw7)3YiZl~5^B0`Pam!4ix;Z6vFSonTdY~_|x@97MRQ|tGaVe1g91j)!8rpZ*>3n+adOG4}LflE<zh-=wmeimDICF*M1Cl%$S@%>-aC&f~AI1jdRQi1kfphKS-A7AUzl@3LSI}IS?j9^M5R^2b4{M?eaY;u)#kYD|NCTF!wf*YI-nPRuW11AfeDajP!mRD<~JA^HH3(`{OGqjwiz_{Rz+A-In-9`wPp?5d$DqF+*;Sm4OQRC4^KuNa^QGdHFzRqcKonom#b${F)tPlHjBd|xjhXY819E{bDEHo>(a@aXB^dx_}dlPA7D(VsN4%=f=aR&AA@>R3V=1ZCB+LeofRGAIW;=LC2{l>(?^28>9$pO<w4wj5anNpx2DsEI?)tNabBcsGOLA5?qk#dTKC=?jMo3E>WZ6IPwo!HadTriBvSV&SbS0jG7m~N*I(33}EViCE+)XA7n#8F((Q9X53V~qZB9#5+xepzhNId-t-y~Ye_zQa9zCQwm(bFW7L51FX|PA3LhpqzJ+uINx+aXzyu)X&+A*@ZLcw{Aec*dH4bU3-Z760LaNt2ZG>NLgeg=eKa@2U@BSQA%<2SBEU>(2Z6-Cew6J-?aiL0;bnqRj?|d2ppVm%N9_UP!erGxd9pB(Kf!Z7OE0`wu+>nE@fjeY{w<@86%>5+SZbdZv`9eCpb;F3mFLEwRH%!VlU?w5+-2jZvkV*TB9SrIfP}1o_HL###sWT5wL}5QKVbwG2!5yd0nGrCk2ngCg%@pmnjkAPA;KDAh>B?XWg{qrQSvI<z(t>YfxPg8YsW%1QKj>YWHr0`*0_fGb0)GJ>EMlkzN0>U9&~>Ott*L&kzgEDP*ewrwl8CP84jI3CGT`mVv0HD5E(dAK!1Xj=w7CaA%ew<;bjwt4cz@Ycqj;Rhp!`+wjKc0&yO=a;N7_)KV^T%*cwdnT9Usz`9-BJSbJTK`Q6_9uLzfzPmWun0)M9Dc3x5f}q)r-F!Jx<(HmElHxY#PIJ+|*^86T>q>f`-k3MJ=As5;2`Y+*hXj)qtedp>#u`oP2_2Df8%qW}?2b>rxlkA0UIH_vtXf?e=xBCQTHf>V2OLFR*$2VLZ~ZsCK9y^?S`x|l{Rl%&)O0gn@c##|c{j({P1R#Uf`xhXBw@SszfTsE4r4S6M_*p997RVY%>iyACbxvBf4!|PqXxv}OEW-+i=SW$*N{$_pI8L<t#{uA=X}Y{ClqxEW{vnu=VXwq@iRAjD?l3Lqu^wPMNElq2d?x((|FvvA8R9wtu1sj+F<VXK>-7FF0|X{L>YJ?=o=%D-+69qJMRcYSHCa0`!xU<Hw2^6D&W3*ueOlh+>ap9K=h9hBqzq{KP(`-tFPfj(#_X{ZR;QVh%^Wf;i0mVq1j7tZL)$mb%Urt3vw=hew5WEGwJ@o<Lh;|djLF!%4OT+tD`Y4VJeL9|K-t{Y1<H>lv@r^C%eOed7w_-84|+tDTUSs?m7R^_Q0?FepJ<<vqY=l$DF4r9ns~`A;ZC;CSSY!`=5)%!FjGe<qR#5_h1=by345NnG9&_UCn(gaS4lKV5!#Ttv^s9Qk@|GR6-<FwWCh&`@571gry*Y(sAMZ@(~6r0A3f9s!f8LaHN28X_p9=C;<6+!!o2sIMhNfBU5l=KU=~>9XA$+b)zb<Q@f5&c*5cR901m%pC(YJgS0K1ZlUa)voyK?JEfGuiXisL@qA&>RsVsXa92?`)tZm}p>KE4%Aro&+cVkn{$mXCuPct=*+n5Un7hMt$*v1ZP9P6yMDkq1u(Qq+r2x|Lm{81SKz_(Qz1A!&FbJpCutrse+$fz^udXpqK)Od@ym>11J`$Supb|qZR;^)8Qmqb2aNlxG^>1hEzQ>XdX%$`_7(%=U#6w|i&|^-`<5tN};3rwc%(Z6}HJ(iTL`V#9p@;2CXT^I_eAs9O)hWU82C&8)3)jnTEWtcAH6k4^B;h2BKa<-XLtPAp-Tyr<)P#aqLUAaV>1*;3>AZ$q-3v#62sT2q&y~^#8}ri><!-rs{LQ`AQv%Ts(QSP2^CZnJ!mnll7tT&x&qKt3G6lD&Z$^FQRFyDv50{~H=`K+*PZo>9Lf~q&^AI6s6HyijSv+k1D+`gWCDH27j*inxz<vZ#s}OT+pv<;H8PCctS^_f3qSSLq<?_Cc1+I{FwQW$aQ30akSV5&4?;Z)inq0G7A>ysy3oC+0Q_Rg9&zThfs$c2eMrbUPMBEH8IJ8j-M@dKgFPfJKdrj|n4*CzCO^`F-asaKm0e(SKBCk#iqtZ7L&Rk<qjf%y!DYzfWgF&WvMB$rF<{_7&I_a`loVo+xkA6YKfq$wsl?8+y>47PbDdON`_ZGAO0q6rPk<JbwtAU3#{|Qz<fYdZ(e%eP%7ctx4Kr3b3xzhn$P*u5neBZP~W%7WB(5g{x>^xFkX-E__BP}v-A<wNP1kB3G;%-h@+zZj}l{;yhIoj{eM5Vpv(0DnK3cOnXi+x;l&&%leP?q!BA44;Z3p5$+ePd}Y!Cj%ZVtflEN~#`jJFM{3VXox4brV4+y>;VCYhib5epF^pe?ZU=wPOVLIWB*JaN4HTDK;4`Q_w5+smD6s)lBSwk>h4DP<w0Km<V~rg&*&yuqE^w0Xj<n4mU7wn*)GR<^@XTufWwB(>jf<1qr(e6mf%!+gYc;t-`;T<Qs_vB1Fn0Wu_)2H_53E8BqwZ1j+!=0MG!^1B0==W*=|$q5;(ysZ8U+Xgrtt(SpO=QmkmTnEI&8MqO^6_^wtYM2|E%d}@=C(PY$>BKwimB#XJG?*7Z|`><GOyso`!r6$*$qo8H!DOu+2=&fYv725fda<2NRTKD`p)1)GgddC{+d+!xXkSBbexVcG3$1=-_Cx_@yc>JK~CS%U&o_JeEjY&qcRm;F2)U-;g#U^!Vt2Sz@6OFORF>9p>A5T_#9(kAF;wEmKww;KQk<zOFxd&>V+JEQkR?erM0T7!05n9PVsxWxb`qU*;t0VQo?uaK-b}xNOxK+AlwmU{M*AW3k>Xn(@0Ru`m)p2Lpx@~7Mo!Vh7l~`!J&N^cNDA{lkUcM{CJtHfdCQOJT>lV}*>td+(gwj18|I<oOm8q&wSfLX--Huv1sfyTiS(a6*{Kw(&#KOdaL*f(qqu>@r!E$a1$;YoL_tGuqqv7kiKGy1OcT_Eu%$04%uI_V_!PF1_$ZD;yS6P->7|wGQ&#M-TJWSSXSRMnTy3B|<E?UaU;V@8h0`S_{A|cC|`NIQK6>J3Y@;{7au*_8pjwzIyHCFTBGqHS1aAD3i1Ehkbgmjd^3!ctt#-8sDOU+!FasjSrE+75V{-|Nm;e&ds+l)bM`$m3jM5kG;GZkpV=wT{jbqNYU>PuAv293shyOqv=iqiCraRwmpJaF&^SO_>E0D%B!83J)tS}YHxzgj7ger(_EmzdO<I<cTMl#h^!bND_or(`O-<Aktx*sghCam7a)O7FlX^HGA+1Zm{)`(OU7AN<j)IYnNF?j#l70T-G=ic%Bk=0K$ZvqFgM;=%(12+hO^NOy21`;UmEQv$+Mgm^6Bh#(QYdywV^e|ko!dtxx<@-(bglndqlHrz8KsHgX=3@#dq?TOi9jUU!$^RU2*Q>kniZ_5#9HS6$^k&@ga+byGOnj~=&xsf~31SQoIHGCC<Q-bqJpodTLBI|fYT4aOPI+VD_7DxCtNWmMV*yh9f?Ys~)&@k+HunT}Gq~=q?_Y-uuEd){lf(8uqrddEus}X|5JsHu6PIJRY$>Yb!RBFhC*udcfY-;AZu8cpZR2bSZil7L?FaRVTkcb1)fG`x0rWhKi{gmN`lbW3hl}Jh<sSL<47(zgTF$5zZfj|IZ002{HM67#APRHmY85O`sg)x{W0mC^CL`mY@XLaDX*0@9-KN+8$%naSpUEB|-87G0UzRi}Ye7%q`<4ipuZpj{r&G@a{0kE-f$<!lKP67qkyR8^XKeY7QdmWhGqZ89d9kYK65qEB31~R3bLr4lAGV>wNI1RA!`uUJ#Omt4gPM%9QHM1`7vAOsR&75b;2iig53Gm2B_S)Qhv3;$ixmyXFb_y=2QISEdc9<R~?~~FY&9~$n$=BBT$DcLEFXxDniRuT}JH3)E-}tZ#u!7y3vN&4Sij5AK)_*M${<AL&<<qC?0H6vn4?x;JE%%f37F`Nzu#Y1EQtzlA1KwJJd_n_w_p238tr$N}N@f?$8%S9po~0oQ#zZFGAiF#Eg-1V>MaXpo`MnBYe(iNgJ<SvzWdNESx6_m9{=5Qj`=p&~=2g#UF6)H^Y0dcwsqEWLI@Xh5aBM=JuutTWkQFt<88BLyK8$M=MaWI=KMdk`7k(#*X(nO#1^~;!G7;Tz4_;DeOd-2<e<ev>8bQ*meF*q>HVtse=O$3^Ppl#ra`ka{)Z`wZ|9C5pc!4p|L!_bQMX3qv?&WWQPH9{b`Yh-fmq;goTGOeYY{s{Q-Dfphdw@`+sh9Os(qIq_^$v<?L&KsJKaf|AYNa<u@khX9>CFa#iis2D(R_lTCcwCGc|-6m6jVr2Pju)K7eY-4*p&3X>k-)#mT}P)QB}yJfy0F|){=5fU(4VdLUau-2fkQ9A+A@_mDUnny3(`kIuUqCb*JR8l3U~m`4k-IYudI=2)2?rSa5W>>R0_iiQ@?U*EWvUn>qmAjleivOce7quMT?pK=JK#_%EbEm$ht)(=UH{*H}g`yAY`6_Q*L&WSFOUu3-(x_`y2fa82y3qbCKrldF|?V2En%C{~V?F7(~GX|NL7k65B_3#+H=WaVTG#|<#AS!TG=DDhT7iYfYnidHc|6LvMi<}jsb65a$fB0<?os)kWUxukA!Z`Ak|KxW^N*U$6TR(YUA$##>cEPOfuy{o;FB`{E3CW<Iny(JP3JX#b8I7G9JODFz*s6r)?zgQVZsGv|aeZ~hfu<0@}tPMrcSdbR&qLXRHezK`T<ss1EbY%cm={I69l^pM%3(U(YtNjfiT&qS_8@37U*H%|jr_R=2-HEOo`fwx&s(|+2TDSRR>TLiJHHwe37uEndQdl9HzNX<?pswmrJu$4BYhbR#X~XtDl_gk4L{iP(ba-dOn_L6#F8z*$7eo!MW>r>1gMb@P{|%l@#9<Dr;RVN`nerOIi67L&ai_XJOBKa}3p9SPtGdJLl5RGeB-2E0FmnV0lOCCg5zmPL7aJm%HO|gxkcE`okxEP%TT5%+gdkEFPqIy|30x>t{wP08J<^L&(@teV>1d3s*oqPgGFc;6S>2S(IVogNoGNx@c*>Oqn$B?`*Jr!{%&7bD=?Dn(x3@K%apAhi*DYP}b_4!V9jN%}pzR=ZM4A#7@)2i2+5jv0XVOz$b`0uvlh9KkM@+McieHq$Q{elY*vRUK8=y*!dcD$nfx=tCA?o8?j9j_JY*Q>S2w5fP9x)O##59-Zw*=a*`J~25dKH9P9R(EH)cYld$s)z5s&W<X6mg~%zrF{T+)-$J-&`4nlUa;63J*60_0i=RVjCo_O<F0F#5FjcH0+FBl%Y3eiq@%-HHm-P3}3PZlLnm!Qv(>-E~H>uB*9GpQF$v*AgpvM=Jh-T%>B=H3EM6u4iw8OLR~<ZEcurIkA#2*M1nQ0JWq~Z<~ZJhOEDaX7hgls>Zsg((4n)@^c~s68TqQjp^6Iq#T)V#Pm(mtf8;{p;pk56Y8ldjDAZV%pg+;>vh^beuV^H%$dX7E>tKot*WJo0j$guR0rcuw>osLV)JWdB(%#re9yqIuvUQ_6%3pJ#Y$m@Bg{Rjgn4n}3r8f%%I6;T)$_EArRk%Jy*mrcT4^5FYwX(W=qdOP6W+vZp=#IH|ibnqX$aFS+${2O~cmKF_wwNbMS5wJadn?k{vdV94!;Wq`W8m5dpk$a%ghYa-P(VZ<el=_bm5&DK6Fyi?{j3d(@eM8W=+`-($8)@XbRJCVparX^8sKJ<2)Hp^J7$B(%@RmNmF|W4qGAoV!ph;N;X`?<bs&Q{fjI1s(GUu8D2V>35T#QDC5~M{E?^bGkqN9_<sz#Ri7v~PTFFWa)mF;^E0v}#n3%Cg^ex;|FK?<0@`@q(A+_H~dHu#Ai@t)!f)Nn%X_$`*sOK25xt|MlaYz02AFMCzw9NL-MEKyR@F-7<I!b>zPreZ@aw`?!0_kx6WKEmtV0C6pO3v;K>HjbGf@izcDFP47#fBrzOwB67E!vZrTg}#8I(DHO7H;SwKX^JC)*{$+Vvnezl)r4(;km}9kIX^wKuMQ>x$jzh=<q1bJh&t>XrJna>C_5?g9oQqq(RdFAmRh@Q4`(`47CkE!Q_d{0e)t0LQ{{``SThha?yVZd#*6fI1#Qq`2CSir9rrQmlLk1&fA0;U8=WGKh?&{xp%}I-mlfDF#>FS{~pLYL{vSH&in~()2F$An*6Ux=4y`|@}`bwyBwH8nJ*=EaX$j+a$_)vV&U1gJ($XT3lDy{xx}n^xRy&?u`7BR3qsR3HVb^?ByWNEl8#Ah;CD<Xy8Xg~kw>u2JPd3+X)6i)r9KCfv5|iQ#C2~$Ik@mO8kuQj5Dz^eP<_~VFzVFJ<nuwF?X}eH5m5yU6b%1_porPjAnJ&?$isjnUCXelgt(en2NDEPW^UVB@32whLN#V29=g4e`FyIdM4F1qpmWbDaZGD{Wfh02k|DWr-HPuMUXOVqtzlAla!zH=yYSF+--Id@wA(In2q>aORn{iS5l6S6?pLA$eF*{E5|n<+h_2#6gD}o>uJNlPP|EHQh%x@tT<#OK)Np&{*CUFuZMA#uqaIlzJ87MVw@nW@+8$&<(7bu|X*hnts03aw0N9X4ZxKenlNk{GGjxk)9{EPbyd4X!({M141B1^;Xaia)+LtARErcbI+t$1kg2s#Q@`Et9se~DOnJOhz>2ScBqo=XH?1Em9%QWwU9`^**W|+!HRMD=l!1mCwnbgF3IE+34Eu~ByJ_bR?OU`#ejy0oydJRRE4q3_0SwUg}zmws+{wmJ~7mOl(B$gEvC%)}XAt}T9;4MyoNCucoWb+GdTIh!XC23i&)(Nw+br18DEvVfpA7`^Cv^W4T#Ut?a;AFm7)Em`ixS_n8-FabltA}{L{hP&mSJb)AXW?3gQgW}<KbteM&Zru?o5(x9?ygmS;8quwEWY}P3>GH>4KIskO9TdQWo?{+U<a7wyCL}AP0>RO9z{VUGx#1*;5r}CQ}4PN!EklGE3{RjGEvpNTe|huND3NLtJTvP${q?y2l78|H)T7gGXNE)5UvA*-SEk>l(fO?`stnp<~o43$6?$KBCgQzzeIh>!pyJ@UAlrikd?dt{mDHx%SSX7|4c=+%_*^S9SP59>DtUwQpMPvk9Z93levSnHPpjxr@ggkXZ9nBS;T7M_myX3cHF^ZI=??p$zw!%$X4Sl_H)%QwEv3}rw`Svm<_~CXDIxp@MFXu^9A>~&TK@(&qvXJv|LAn<7@1vyU+1adxoM4P5)2Z|2xnH+z%v~*^thlk#+7TOdOBH#LRc}r$Ael6(@2Uwu|Q3I}-HHwgNNgheL?<Bwly|@4+C8gB2Ugyz_weAGRwsd`6~Dz7eFg{-!}gb_Qc=ShzAa;wqM!RHN7ztW9P_cwa6{AXP%l&-Of{+<r<2o(Jk=Gz68v3Mh{#vA_IW5FFF^dHt6C(3Pq|2;U6jcTV^Q!r>p887={cb{m_8P&F4PQ^6bRz&Rs|2$CSnOZ}3-X+7laobtBVV;IYcj@<Mvb2Kjg_TU9W@x4s7j1u9o=66kFw{c_BA!yi}aCvyMF%P9Lx3SqM0tc|F412G@0B4a7EH?HFa7@4gC5;W0em<TB$~Y*jn0hq-IF-TB+%rl9X{~{_I|amJ$ugO&Aq(ygqtc9EQMn>19$*&9#QZLBzT30ncs-Oc8FF$A59p|Tv*LJ*I=c-jCX7ZnLGHY99eibK^y}a>7(iHMi`2ue1|ncEnA<4!s)h=6Ne{ueI3R~vr+_aoXsqOEg7r7hdItjU*+BF%0jhb!jG&$cBQFIqwh)JHA<EOAS@oHj<4>6r>jC!A$v3|dHALG7yfm67zM8ZRE7kp4ghc<RY0WxIL8oj7Go5S$)oGXzy(il5+?>M|jqiRK^nylFlYsxgmQYyrL;dUIFa8zaSTkT=8oP_0j?HJ<OkC~RrFG5hzPahdoRdacZ1lS;Gm$6uzLr4HwQa=ZeduK=eK{~LgISW;G&<IV;Vc(uqa=$FpqKe;>X0H&-OjD5=FB*?qumL662(}WDByAH9A*(<J!sOO^MBL6pB$kE(o1*{3pha!#jg?GBsQ!)U7ixO;3hY8&u|OoS`Bhpe04y=i}cNF&6;TAOHmH9o%S1|=;#zFzzWm)^2&|26S)91?8R7Ah<lHdv1DqGQgF%PLx{32vh|PMFQ&R!^DA{8bf)<MR3%Bs8lrhx=%poPh${e$0>^M~TKPHdT}l47WK0AN3kIDd%N&WG>w;^m8<g&_rH6fJ0-g;CrvL6;aX=uoGx>-bDZCCQUyH~AaS#c#7nYrEHH=NTrgstTgG6|NbCbQ(^3&fXIkL=!vQTp*Ie!><etjZ1rHKvi9p;p>YYsGk#ft&bH3)rn4tr?-*aVl=4i}b_L7&Ow4$&kzd2X2EV%tKS%<%*x!gKxb7I=)2YH5Md8cgm(a49Pf@T848HQ{Zebo<vyVkt|S>Y?ox%~n8;05qS1tXs?9x^i;ws|2h`plrPX_>#w=$l-u^*lSUx$Rad^cu)M|OIcgiw&IL;|4c2xYPh_%PAkUvia@o_KDS9%x87Qi6InWBkPZdMczv(_lXk)9>W)&LN-U0si(?$2+yvIlw;4)cGl?>gs6yH;+x6%8p5+tJCv|TWVzTi`kHB89xjQ0mH3DH9M<j<)V^7jbb{XObM~s@^Pa3Ct?Z>=Kx=IvOx3ja1vODDst&)^JGU{L?cGaXMZHBm5oKkS?6b<Q@pSgx5=&ylt8pYZTitgpt$wk}9F}(6?X0nx>A({0zG7LmDZSSNTmf=$84?KKdFU}5OD_xSrBg2kkN<(V;I_2;K{(wG31>vU)Cuei>HwuDuFGF*J#Ai@jiWmhy!A1O{+A)@DTDfZ9a5`jzW-6l>1V6^bA#@mzv<l2M*Mf7#7XpXD>I;frz(RxN6tmUYe&wKz;)sjL_nwL-ttZeWM&LtpzFq+EHdJhb(WH@*;{S>SYB*+~HiwdqURS5)fF8DKCPO`g3S%#j-eT~}<_m%;gJ3*(6zxxOun0rB;$Wl!M{K%84(pdL7Yc$@)_6la6arrZJ;YsnjBAG=(J^g%;{s(vIB0pNnVpoyc{Ayt{yZ73QN$TWwC|rRT2fv=gr(SUSK}YhSiFY3ZE?*CD9+He8xroTlx4htdfU_8F1&cx$W2}ETTK_Hw;}vF6iVYr9=PyqqHWZMecAl%j*VLN<9#A`f|HVGhVyNgM|J;?MW?d;4~>IP#J-rh3M}*lJUg30gXQWLG_!Lj(YvT9^rgLR0{-rMRe`cvc#1)qqFwNgfa0`h7&$=7n=q&3b9*ix89_Y^C%k_uH6qolwL>zK#BY*|e&yw#aW2@Gyjxe6@Q3EX5qC+5uzUjGCoe2nFUiP<K}ZWV`eVP4dk-p*&xtHoiR;mypA5RpvCpA^owS#{hZIYm!`S>3er6Hzh%i;zMe-@Xi6Ud#$V+vmS+~!yDAKs0&C{ddax&j}w87iHq$M23F)My74+B^I=qgP|L|ESqWc10LoXoATHYgu{j;E}?+5atAVT{k&cgbRthTN#d%;v<rq>N+&qbK)8>K0AEw!W!N{jj*Hu0Xd>tL9U4g@ju}q7^e94Y}CNP)=DRIdPfDG8~C$7ubqy9_V#zYY=-dY9%<yf*q7}#lHIMv|!f-yzcm|AS+sM=lSM0$`-TfSf+&F9&Y_CShC9skrJBVC`%F1j#N&ne-R`#tKWVaFxWnH(D;MB5RzXLsK%9cjAu)f*#^F3xM`<cp-1inCQBoJN1ayV{@NKDDmz9xvR4`(1?7pLM3F(#Afs@;REiTwp0;%^4`;SsdpraGVN}zcJ<DOD?27Rt;tu~D+m8jVdnmR@tH)avrM|f;T+M3kO?Oh(FL<h!%rq1z`Ry5=JGi$lA8tW~Mi6YW5(ey&edYDDJCF2FX+V4!4SS9{=+ReWH+zz%A09NC&NWU*i8gQK{Rq>t``6iEkSdf0hHi7|b}m$I6UxaDbr6)pLPs91p>$xN!CTK&w8qSo#HjW!%!c`B<oZWC^bO&Kw^Z?^J3NtdQno{ijRAXpH!9KFl{_OG#fe5>T*260Dv91PnUNDJ#ql`2NOJ5t%ZEhRnG<~tMU^9_x<dlJeJe~XVQ5>XgC&92@#DN`^~a;5J0~bP!5Cy9y044h4Z%@RnRX5>)5^Pqz5pK75d+vT=}CzzYYLyl1M1<c(i)Chv&n7k@;a^k(LvKMl}a!su0C_+IOi>48oCLiDgxQ$b7M(4kG`G?;*bzdCK%XpV0(VUg>=aC#`|TzmNTqh#0{R#+|Z^mLq{D{ITTrFv6ev1`i16S8Trk^weAMYKLAyI%Rm9_vUv!bPSD=_r?*u$=S+SBjQk!XrXkE?J3u{L%35B*E|L1GC?#gH1*O*s1ll|U20l|cvao4jGu?T~!VS*7qaUF#j@7}SsS>Jh`PfC9;06iB*_hGRltlGnz?Z!Ggj&J3xmGz?h?){QyX+Lyl=xfjs{){Vnv(k><FO~4(wQ(oIHmR*bggwx-5zAcq@@51GS+At@@~SK;*@AQz4n`EHxU&oD9%wxlGrv}NO3zM#W0^%1tUz&&F9SU442^L&j3yza-`^M9zUr78K^8p)pyDx+vP8tQ6?ZXT};dzW2dkbA)J?)(KxRq-s_PJ)f{ek2P5Csez}xb)W`?{9T+Rb!d63G8T^TOwDDMUasPl<8N!)ncqFQ-1Q!zMvLfmPeHSTpQx^a?9UGt?@#2BDcBlNQJ=G9k9Ai4>n4T4AbSqZAT2P;5QaRIc@0Zq7maOyR>i#ECsfC-}U&omqkY&PU6f?KM?RXT?RPF(PGz25t!_LrPXUE=a?pur1td4s5xU?1bAB{5lIEQK}_rq0df^DO$aslKIrmm`M4u?avrhpcLc}twe3Wioa%*DpMK~;nSgu!3MU2^!W>D}tuV6<p#L^}Q)92vH^G`JMBTUT(YXs?}>ugzz92j<OZRT?=cfbsinhqF+RuB>Y$8jZR|Ja4S)W3`TRh<nT<GcA%<6!yeZVa9+vraZ;nQ@HoX*EL#ut6HY(@3s}f7eFl&SBd;AXsST|QQ-UC=Vf2!EK1?2N^B)O3QGQu<oYp&dE^g^UXX&WQHcm`<4#SKM;1v6rl4%uNl45@DvVzTCx3<aoXXvS<drcJ+BEAZoJgodt&lrfq^YJwrk$3JB*Tw%#HC?6LT0j)|BaObe;xIBUP}29g&L0Uo_yN)kp>B$rnOW<_CZ`%?AX`#e#RiN1#>k!TWH#Tj>T*PTx<Z5FBch5H(b?GuV!~6fYqxVVZ2grE`jS&1=Mi{eN<Gv91&);@J|{cpG5m!*&4BJ0n}0{<&%>zNkl4zxI;!}%+Jxb0q!jGSvUaBLZlL7ZZwVn?!RVELCYP4SC@F3p=4MhG_om{jj$JlONV%`CE`t;KhC4VlWMGTp2`mp_O6MDhp|DK(OTO}nO95cZuU}^700hpbySM_5JpArBXKM!TqY61{R?-u9@bJp;eO6L2tb+`tCvc(_4IFt0M?&<C3B(<zx7}B#A%0%G7~~R6qdSCi|@B)_8iLurv}MZ%762U$GezIP{t2I)sFf+J2j|D=g`C|1@M8V+}Gu|37kS;QX2PQbR8zf&^z#m3`ug`D>ey9;s2WZ`Mx)pQBx2!EGMcYSkWCK^7rM|qV+mFGPlAEKmqcV-F;&ShQG3R`e0@;0p!5%7#);_>+5cdM#j@O9o^1)^T3Bqe>wm<-=^aJHYLr`9OtI_V6}*&uBKIBxG^s#$gS2@B7O>$y;^n*wg!2cFwBBHJ+wg*$kX^8v0Qni(HL<vD;Xh>8EV!x;&@tDVnv=7L;{hg)x^vN0ORT8pbpXzEHubdT11{wo%|^;OF#m>Wr!FwYw@24dRk_Q-(#oV@|~yG(8g0O=JGUKI!|TQ4$@u~!jo~TZgRheF^Y~gZlS|!Qc91;z<S?UFr@<IdyLpq-3a0bAj5c9U`d?WY*B#3K~Pfhq{H7C2?il6fgdq_(!5dc_DM2~t}EVWrdp|3kqo(3G}Yaqio{m7%W5Hs#ZYjOwbx);w4F|fT6~$kVTZkC;NW#8`y{<5%p)tlDJ#?)k&I~(=K{8TfMC)ZG1D%HQk=VQ`PcQ?th}P0dMm{Zi%I0wRfb|>uGPv!h#g6$HK>>#Eg;#?dC;n~)@j?q;PBmt5CsIk5s3yCx{@pbV7FgHm*V3e4Cr9lB!+e~7ip%(Jbtb)cDcOj*&kb_Jpoq1O(&py@hgfz_#YnEusS2vfG%u41vERDMV?~G8j$8qzLV;rjI2nU0K;2!?@1<Z(NTje6U0$|f$d4NKQ~9=B37#%eq*Hg?DbJMoIDsxjg<*-1G9Wr@@KCX<W^P0dD+Riu2ir@<i6ip>B6=6WNGzuFnpBzIBo)xm|48E{CtMz!@1i<t#uU1{h0yj>}#(#lTrW!R8197$>w&RC(^$@eafoGY^#`lfz9BAIPbh>;KANM{hWk~gF?_(){o+ZS=fB%<@BV2>uC2gK@PetYA*@xD-JHoEt1rU9R%~RpqaN;5<(e7&&)tl$SL1pjKh<8)oeeITPz=xumUtksJYv^y#g&xT0C~@@5yT*Jd`Dw<lyM)xCoP`DiJkVkVycxaI-*gJr{cKN<upw9D@$;_B5&%c3fxr&JF$CMr1wr$PkA%XYMq_V;ga{;||8ATu`>sWkM^tSd^NdG*3k6)SHY3W0?Tw9}F6C$<Rl1Pp$GMOnB#6glsVd*T1S>#Y^`Tb6U4+r_K}b`?INb5*WD;ylH@(05*(@7MuH5)JB$&u}=drMyQB7-(PcmJqtvs@E19lWp(`M#=-ky%FX`GMREkRiTEdGD>UnRxMj)b+iAeaC1*}~jw2{vy?fH>*<*>R;(=-OMZI!BXAT7Mj~*-|H5+Ln!8m!X&g?=Elm#||)1`P)Jn^VVqX0H;CZ2edy?n;AT3T>8d~7yqPKb`cA;j1;`T3%gQc^adm<C%$=bu=?oR*P6ks6cbB`$!K2?+dMS~j${O<_Yf;1<cxgwd07@^0kq3JtIDxyn`!aCAuoa5$dHvxzN&+`&1F1AHbKd{%@d)1s{N#^#RH*F#1C{cjk<$HSCxpgP4MKA5;pv=b$^=n=zFoBYJyfbJ9ARkGm;$F1_QUFBofO%R?T3>G)&9TK=_w=z#{{x>(6o#<eG#p$n}ojM6+v_9G;px&$HEr&HATZ)}K_^#!?ah@hTz6Uq}o~PJQX&ao8rUxeEF3A8qbmU)=IH4MA!_#0gI-?$;BO`J^`nVG1U8~{qwlR~CtC~5Mm;eX^Liqap2!QMp=%v1M`sL@}wuNkO{iW_}(0NIiy}=CUrJbzkVCOJejl>+DlvYmaNx6^e9~&#&YJy$E`pQ<L0#=xQ+OpItWb4WVK^7biH)D(~1|x0pvYOxF<|(BqaGaggaoC{P+jc_^BGlQ|<poXXou(+xbn<T3&vCm%5J9yVuwDDUU(6NQ;XMV?V&=(O>fXoF(v&6IjXb%Xx>QsRs+G+pwlXz>-@~8$BGTvWLG@#3f>R|T;Od_emb1P(Se%TojXq7oF<5QwL3UR@EJQ;X+%&T8x~TYKJ2qe6I25h#C#!Gpe{#&;M*<s0nzx6ZfnaqzJ@cyjQCw>i=za>{;b5Bi0+!JLs9NPN1sgQ?8y*GBV%P&ZQHK@h*uf&=QxNKjJ5#|&RO7i16X?`Vvrxgn65_a%!63x*vqwe-1D~07Z^LS^_xHP(-(<icaqaFB^(9akVuITyrDF-Qe?FexE<$+c8OMlaI*?q@%X#xhpO_n;n_sxFvq-ojSC}?8dRC*k0%Ia%3!XD**WzYs0`DTy`P?m<GdAz90)+<&Uc73O|LGL%!NMft0d5MZl_B)lJhG1vH4l^^R1QZCKh(Vk!3fccF!35AXrd*(Z1M7i5zBp(-CYcF*KQsbGoCbDX=MjZD+6o1D{yS_vPadaY;{;~NGXH~T*~RdeD?a>Rss8NT~5gDUW;BJM`MIxxDL2H31gmkut$8mNRXNf{;!FFu8g}(XLUjAA_m)~`3q%i#`YfC@m+wBDb+Cqix(Jt1p%fgh&2GU+WfyI{f|i(gn{hRv%*;*9f0Au6oJkXEP)3AA^sKt+SQ+v$nNgV(*1lr1d{%5eFy=30CfO=04F$|j9!b;c}N$c&#zB0ItOrP*7kI_O0R5qvjD(<H!8)Dper?{PPp1fO~4}T>Yj29MynyVp!#g@X|8bUv1z+rs#-I~T4kyk-~*;w^^bQVC|W8@QNOA?r?5ut)yH6yEMf1B()n~@01`6U=vDBPG);A?@U*8{10RG<OX%Khr=okO(eZGRex^}h8hwp_)|YY6y`0OOHR5Y`ZYy}sk9kfr$${7V*a3mDgyYV`mM}&U-CeUdF>?P#UoIpFywquWKP7pTp!Cr2+~n!I=(D*f<TV*dRNQZ0bWcw@vq$M6zBy`36}-dFoAUuIfmvkzfr}Muxme#~kvx%0TP%s>Cv#+mCw0<h)TiLdh@aT(V#mi^^VaUCOe(!vctbBYJL&b@I7lvxx)8}-6ld;T8{@WE@@T)A8(VLcP1MK`jJxaRTMU9X3JxB)(yk;_s=e;<oKcpfz+M$T4&u^Q5|NH+vz(3E5*|M&GpC@;co*0FB_k^`sonQZZRxAwrfXv0>yIqDigAx;aSRMTf4LGML_B`Bp{FtJdp@;aYd;GZ(B}nQH>E5%oqxYm7MI^kDb;jaf2}!0;msD0M%P|%kX^i@$C>fg(bjj3;i8?J`rZDt0fGYri;O?0l$&lGPymA<01OO=MTDZsTrida41@&z^k7QXj8cTQxDkvr)BtAy2m~eoKtKWz0OK^<pk+6J|HVeexX8qu6F;;jCYMwLHOF*6P3r8Y;o6>!TMfhXiHC=nZ{)5C0Nsx=9wk?3ub`0#4{~R8pM9FNz{LlAYZWhK`8~WidXZ4fEO`VXn@zxBrcPP<g-OD`a0dm$?T|4m1RTEKQc~j(m;p6&lKNwr6jGnojK7YYkw%kwdP8o)&<a+p=ymz9sXJJw9Q`!Fn!)6o50Oi9uAOxyq%A&fv4)Ad(X`J*J-xR0^)JFL=yrQaL)pQJ7pHcKun7Fh$1w)|ZHXsM);`3Ku!OCxxvCF8U<IY$3nl8V8+ecBlJU{ty(@k+q9R|HRj@7sCZn>0PD7;%lW^94V_8A%z02w&suS_7XhQ87p)Pz?aMI<n&dAyu?=-O>P|t){y5W{VaIi&ld|Ya=QM(>Ud$R+(1UO^2HSjh+IcS^%`G)@jQlKH!*{8N<QvY-J8Ju~xTv5}vCSVD<i*8|oz|JNVqzSls#yjT*<WVyftsGHGxK*Ei$z0^Sg@w&REda_!sB&C?23lY>CIY+R^rXb^eL@VZ*mZaYY~Pq~-Z&00h2eLHri>k9k3T<0L>r)^5i5d{nyU+I<WjN*zx)HZPbA$3Pd=yGHRYX`QCd+}FEmN2cfk1yZpDvNjlw^EJrg1qf()hGg*F&4_Zpk!H2tD8$dHInelZWUu0)k=fX^ul2_upZ87a4<AaBtjH#RY}%fuAtL!vxRYnCS@2|D+(XOJ)!GNpvy$1@9f40nFHcdVFT|K0oMMRahyGf8q~*S<HHaNUceFVdvGRk{rzs_Wx=5GUPZ;wZy@j3I)iUS-M(J_e9F8(1C;B8kFQ1{Cl(Nt8hjOs6N}fMMnQYut5Xx!WEL_<M*Um&Um}#wvw|xUDf@u0#g0x7h-|KFY=I+5v_^G57$yxV2(~^-QRxFEpz<AQ&6%7oKHoZM4mc&um9zJmEs7gT*FvX+s_+b2+?y<}fQ*73v_93$am=cz;QSeO+c+z*#XY_6}h&S^zXKijn+W(dsX-Xid{utO$XI`qA+@&EZl-VM~rJX3H(-!hO=nv3`(l*3>25l+$61afDb~)R45y@+(U=`tKZ`7d6(M0m1zN49D*)WKp598NvR#Lg+6}&uvWoK}b2&lcwM{fMSjoPx^9z_1ZJ+nkXd6#4&L2zBrnI`~yuhT}fMo<)%fGz#X|7<+}nmTCE+?wWI_>qD?jxpWRVi|IxR4yWrlgY~s?`ZrM;)*PN}I#o;-Bd*y71hdpp(A+^8}JG-MSI{~(yg`FQAyQHBNm#5g~9x_~!wM`}WKX5I)?1{T$*T5oOASz49VHs?@M^+;Tw6`vW(z7|f$Vu`<r_J3j#cb;SMrs(cS`lNU)Rdoa4e~8qz{Q%k)~qW<jE0u`&k%iZsr6Hxc_po-pOt^swJGQGs9pBj>0FkIb>#mOnTzL<;c3@jR_1DIFZPPPxX4_XIPx`zozQC9>ur&2`!Y#1HB!>^qx=g5d_CG$Oi9$6KAF}#1*I)LG}k<B&F5l6bf3ya{@1D*O)zBTJT`B`T<AfnDKM*2kSnNT4FfX?RdoMgSy)q(w{xIdF#E!&CS9kN8-p59f$z42a&ye2b&2B51(DY+wkcsx<kVv=<MZxEb;KKrpHn+}nRtxM5!vGEO!rV0^@9uGIKv_^J>VSHiwaB@QS1#!*(a>gf2o3PO;9WSSVK6z$4NJp?y^<w?Pc`Nwl(*3ArO4|^K?@Xy2($~*b%){T6u2%j|qFehGlP|R%rvdkl0^BN>{`Zp;}sgaA_inT~7*HCQhPS@J&FF_UBWpbqNS|N|;?x)iR`uD(=O;L53q`q-%~Pg%vc1f-%J3p?PSVf~Vlsm>a78UM_t(Si0m0saSH$V%uyvpiq~E9J3mLb*eEqx2{StTzwTU8p0UyZ~E#whylz-q>9!Xn%CVU&~(!~2A^*;E0$?0a<?X3GWmRtzvl;W%0X_xx_O5b-&pHTK`x8}i^{}2f1x~kM|*7LwQJE_Kx^}+{E^ZRHnIfTLI)0DpFDwM0<yL~z@E{o<}P&9$0xX6vHnd`*+fRrh5eye$BmP&M>C@6r}>ID!}mWXc;;a0j4Wh|SzRJwCv9d52>T?T<m#;M&Foq9rcba5J-YFZa^ZPBD*9!ICb6z@`v6r}RqRv%5WXkduCFIK1`k%>R!N$c7nXo9NiTRD=Ic@+<nw;1Q^5V7Uka*1P9^V3zq{X!fIQW7Ccq83Z+};KwUV4;Iv0?>x9s?azWD(ST`0x0RbF_6&5=Ta>-c^vh7plaP9HT*gP032krsnqY(;L=Dn7hHEX@d`(yIjcI>ucamMQ7F<B>qp;MZGd6!NjS+3FNmX^I6+F3gNH%<U7Y7hX<9Bdh#;<~W$x_U<a8qF-r+gN4re0@kU}=F+Q_U0l5AUZcVAjQ&-=Z(H6wLaSpV_hp%&T~^wNTx(aCOviH@Fw9GiCIj6X?H3=UzBm?SD1a%8-Aguw4Tww}%2q#ay&vAR`J2!lG&wE}wft%cXxG;+2BYfIT~CK~UKzo*p-@9EHnCbe-e8BUyWi@4Lvw`&+msmc-n=&%ik0i)2bL4fa}7!*&o?hg!WfX-m?{yl{0`f&9$}G(-{o++lS5z;AAiTPhTg#1XElFdE;0JU&3z(KER-ya?6PRclBf~S=e8KL`2<^8tL2<lLF_kKH%9rmAO`s78cES~t6&kC*YIDtCDEhu?+MNU*k?UWc%QHdzUL&+SAd)|UjvLBD0Q=?znXxtXjGI-2cTGSn{Iv?4QRg-G+j8#2tTQ}ybv!n97f3WdOwc5EH4fhLIJ_?t`HSW-u6ca-*~zrhgpIz?MATO{iM~HkxiijkC{?|A$M{#VTxAJxos_FHK*ov%xXE>S{GS7N{!1RYIjU9@kgLF_rVO;%-*K!LqR|kbNXN9DFvz_&F7vJttMNY$5)1sWn$kZ!Z69Ey?CMN4p;d&c~>dHg?jvLMTH{u1|1|0K@qP$c+K9u)$ZyOa)^kHKe-iwaz8T^H$yxrkS{7^f#-*2b%(#g{pKOP)rb<o6DzkU?fCgyCuHf$ThyTS8VcRC)dlrMCKK4tZB`NcC2t{>eTXz6`^<?HnK-(_9-HRv{gQV%XBuP{{ep>)x`Kp@HHCHeXk94y>i5ls5#R)E)Ng-#3A8?)aTs9Vu5@?0rv=(n;wGJj#;>VIP`rSOS1-~n{a$BF`4ku?n*R=1QXxNNUgUT1kyF_`@4PF*i?=!saxtPci!ADHWg=)fi>*Z-ja@0$cK6aOr$$xaW<()eKp$%=6}EBv{4q68DcUUJlLh5j%t&aHqSp%NKuh|S(0%yiL>MkGD%^%Dg_2PUDOeuBUyy8=BHSiG4R{g(9Osd6muGmBV>BT7<GeUfc?7<~g(=XyyeI@dW%8l|k_+G!!Sw1xQ<2<-6NQ5Izj}7dH*Ft)y80S(+PKu@!Z&{(a#s1cDg_m&x0|opG_P<!?<kJOClYg9XG_0rfSTJ6Ooc;y5KVVoytUfChNKZ`R!vdKJl`j*`4&-4I&bfsROv*10<b8mmAGAZPDBTjjbYsLZT6GiReBxYx;C=)rVw8jk+2`UZrqs0RA2<kvfwPRi!>NJeme>W0KS_dXF%<PEd~Eym$CzWu)#2>g2*fCua8S@kv0LwQ@$~53U4!1DC~7HQDBkFR4swAxC_S%X&|bHN|2S+Z;2WzVf3i1kDIi{qRd?CVoYE<fUFIxHpGW`U^l!hYH05K%e+UptBEoPvR!Y&h`{l%4Qi&?KXA!a`Rh%rUA(W(8d1_ihc1VSN|-HdTyxP*@pMGIJluT}cfV8x_+6S)<Azx>#vO4aqPmVS@W|LqS%QFZn(wgX^}4)kwxr@(rD6}R(f$-2rKA$s<p#{$8y|eAI-V8gE-H=Lgvq!l0Qn+|h4~)Mgx4(f!AVTUQekcK6d7C1ckaQ%A`1~9xa{sd<P)1uVTuvduj7$kdmQ?0b2`6|M*U=A62Pux^p<jotk|3P2IchDGT7^|-hy3M6pFEBJok3BR(KRNX>hmClMm=RQ3}v;VmTH&8sUv-gnAB<>U4oe!lc1UJiO;24A<IE5AGdUb5keSAlwAJ;Q5HN>K7*okw;R?;0iUIU)f%`sFy=uV@XH>DaUN2u?Mab97hhKv8stZW)_V8Yod8_Y)K4-@KfkGp&32bw&;}Kr;4JVd1o^T?BvgKVsDj^*@z_4bluc%Z8S{IM>Xml0zs5hy{D`QlcZ{H==Yz%+c>{PHB9hAO+50K_h-94yoyCvQ;afp8R2*&@h6Ms0a94HNbsr-heD~((ocwdyk=@@dVZE51R1Ss7I#Do<Z2p-<^N>x$YrQH;tOlCS<c`TZ`e#wy+ek%ueRBaiDuunQkJ=j<V}0+UH!;GbG<jHj#=K~U3YE@%ZX!lwurbNF!016_d19%O>?6KxxRyF3>7!O5M=&T__qdHn8i}#F3%=t)UM-1Bg4d(O|^Z6AMjqP({EHQw|X|LZHgRLe8n;!6e+AcB7M`IgR+P}0{8+uJuK9jk|hX!H^cDaL%&F!u%fXwrYdIFfm3<UgT<4^DP~YwpC5rzHr;qwuyEaC@Yu9(mQ(_aoA*e&t%&6dG6kx28<yqveKiGz?6_jVRYxRcvZ~}f-x-#mw1EJD@7dVopIjOUk&e6GwcFfY7*zLc?=Wz>cIp6rqk{-ARLmU5`|Nrrv@aB*B`qX~b$+IGbkhv$3hnGlRt!9-e-83K!Ig_#E}#UBcsAbjfn$g-xqAN=YpnCPV&HGjSNhUFmu36h=zLB$gpUX~=J3SI^D2g=e5RfqrCxibu$89s)?6RtcbGokJ_MzP8Jv}H8|BT*B<O(k+%iB{<|X;F$r>YC;RB;v?7@$C*TVUrw533zx0Ez-S)3MTd<IKNN2TW?UNTP)Du5E^QUKC+)5>Dzh%ZD57~sXAD@**&B@<NO#|6R>VU3%)t<~6hCq|cL8W{gzX1wPVMP1kh@Ljq;{lle!Gbk6nSoqX8G--;uVk+!Tl1~Gl@W~y1To_f(=vCde%^Ihv4AvW*5XBNum*T5TsTf<)Hk?KESGy)gI?kv?q?9G9uO2MFLr5U)T&x<jd<hWcL-<!%x*EBqC#u+uLiAz}8Wxd?ZE<r=k8(;R`1KDmZ!4n`n4A5bo=t7Z>0_@5<Xx|oxXx^=UdjoVY>yKz0fq^MSJgAxhQhmo*<x9ltKTE`&Hqz-E<OpkJXbYB)BuxxCl%J~R^kY50TnRKuPbAsm?OFQ*4K>?;i88tWgU<*7#=|I%mne0%9piL@!+2Xk7u*$4CdF9ue+QMC-DDFx^uwO^H8_8cnsb0RMZwb>Fs)Hn(*oeYg#YB(o;+>3lv^-mtvq5W@X^1+9Vq}mXoXFK`I=r?vZU2UxyK8aMX0nw+X*;Rw`!-wvAanRceEF`B>b=xp2eZ_K^D#$woPh%5<-AKnSc#;C(fXD5YSYKxXc<%}Z%J3Ehv>$`Q!E&jzCeDuZW@NdCyFstQkPS8)7}_?K*nt)v^?V9T@wIf|9gA8sau?QD2k*oW<Gbb#t(Nwv$T?b^0{NJ+z^uoGG~rf-)rO3kZR+pGOK<Z>SDniH?*=JmI<8nw%{A?2ZnyZtukr7;}AzS?^W3YE#?*OSQYjO#fFwzrA#dEw8nwdE9GLeTaP4vM8(xfjSHK;^&~+s~Zz<}d`W$QcPuQUWrFmu*PgYH0sYslsKWAna|;WhC8lAPRG0@-vPpm;%?sU2H$peHz&a{q}<2f_Ho@`XvIqtK9EH4(b{Joy1c=3ECaG>NwOypY(Ir11#la!GV=Q8SDjm#1*3uN9MT+Z#4o4vgl62scMRh=_=|6fJ1zQkKnq(Avx^e*fYpi@AVpcdNcs<F}$Wz$b&PZJx%C?K=Aa*E0${0#NQ8vgM*pOBpTY$b1$dM7BbPw5;Bbkp4trJp#lWQ1~Oy_?v@gNw<nTh3R4Z4kkbh0Q4x(!UQjb!jCa{$LoG*G)FVaX&<`)Lo`i(bIBfI0<9JR2>TrD|2~#$bzO7W@b{}?i6u72k?VXj7Rl>`PEs5%hPU?ri+)h<p#?#UDU6n@9>cw?f5AB<|uhM*^5o7dd?#1`$k;OmK5v=CZ8~17ufs_7xB7Dgg*)G`oBM@;26Hbm6OHm&Rx~TSuAfYMtOZ&0WC1HAY&dg0IREt^9Qoqfd|NAwqI*;pG`3x%AM2uZBr-H(~jZB!pm$<!XnYo1#H;imGNHSknfGRZR+Gf|?m;evUxdErEUCUL95=PUo8-Jvxsk_6Ji5UPK>l}QLU0m7Mr#_{ZZy~GW+Qci$h+an<#pbqc_ZI6iGzA?uh2ho}5AH+Z2t0P2XQS3Z%lf4`v&tnFGP<c!86M^~7AZTO2yUzWmNAWR?r%*-Mn{1-V^=Y0y_eYbsqM)LV%X%CLXT(1O8AJWW%f3#Kv%0^#YJWn3DYlZG>A_p1~8~XE;_h{Hz858O7Q8e0G5p(@t`BR@dl1?hhV>ybZviUq;#gjO=i0V!^bFCiOdFW1Q1EFihTl){p~>jA6)s|IzR)hDRa5oJMN@=xy91wgin7t<X!@a4Yhp;#8&iBKi+qX!rW)%>QcaR?+7}Pr5A{3O(=E@NZRQRfU?oIBxpe&lpyaM{bcm2i4CYbLrU8pXo_R-BxhwA8{xGnJOgA%Bzn<+&(yaa!Kn|JSV{)sincl!!5Z{fyd(A|CfN!x|A{q6asHN`V5T87@u2rLkxL-Lj(}4IR|j4dhbU93*=Y!rO$LJ{0yG@fh}c7d_10u-ZYzk=Pj`d%RY*%Ej07e-a8#xXknyU9$m#9kij+S_f>UzwNRU`McJPw)EwcWvP8sVau4eHN(ZeWhYqds!o~UTG*Bj%1A+W+7;C>anNHN&_qlbIE1X7AUg0ebXgySJ^q|<&4?K&_`&Cup!yMz)>3P1t8c0m9}U8u6ixTFmb2(G#sxN>VTePAvgJ&h?;lA%0zg9NY-LKL*e?$I(b0!Z)qQZ%@wWMWSdI~QyQ^Qs`dItFG2Pg!U0FEEtHDv#b24Km@iH2+-XN!h);1!U}I>$t-vMIqv3Wg)>sobT5-O8x%`s-)~-{`!A9t4`z%R+u2<DkL;m0ogKgkj=i->USW-<>~<YZ1mbC<PFPaA|bpE?_%DE2+t}dz1ovR3aJecspb@4iCG@H1VU+`9(^Bq2!gd)SDFm))}xcFTU(K8-+y3UR(N9#6<$bnZGy0{-_x}mjp?-TmQBFj+(Kzg7F`mJE#>ZeO=KQLlSmActx6F367A<)txom{$rM!Ky}$lUbX*xsUIsO79-ezH&oiMx{IGPaCUZRbS_6O@G`&cPStDK(8UHB1YOON@TwF&3FDR&m*PWRu0BJC1bpJGQRTo^VcO1KzRn{81PUdL@u=)1_k`W46CP7Kj>vmFf6<m6jw?B5#n#V};?D4AnUlg1>uw#;Ds8Y84j(BD)F_|7L^jw-udpyZCVg_mkz{tPwK?EhO-Go(P7Rjr%R8JcMyAj!H<Ep+foxEIYl4_c<ex>)6rdQNOP@G7(W0Le`=(w9^5bt)-=A_T?u<t}{yv-#kQuP!a@|8{{4emy>Q4{1`iX2TL-0s#-S(9L)TvS>e$}P2<nF?DpmAQYZhd_T(u>ve20#?A;22^cX_D!m~ntS7?3iL6g8*mKRWNuT_;YabZD}7Xw_O>8-iiqXp1J4X2Hgx{8r8$t>GIWPBKza2Nk-7vYk>DUWu2sD0bxx?KC`Q_OepZxt+d5PC5@Pg-F4A~wE}bI;vvjaK2PN9~M^mAWa*dEq^|OeBE%KbxP@+>Lflgj97xIea^d#HprQ#eXQhJlu{QY8vrwO&+)ay71+r+O^0?Boem#fwkh7;f;Ukx1|(b)kd*H!rEm{ssMj|P~YvCwq|hB!i5lT5=$P~KBVY7rc?6?x?0^dwS`8w;X@Uf-FR;PdXwvOPO`5Xl#3U80Sr8b9_%wj|psKdOg4*OsVgY#TQq(BOyv9|Fl)>uxd_m#!9lBV#YF@#1va@54CD@W!`b#x+E4wCem^ZSoYS@6&LD8S$@|=d-<)6(!R~fN%X{8IBZbhYZQ=kf!|fr{Nq{xC*)$%5I!G|B;{K^B`%R6!Tv~>lynNt~BZShtHYHM%KOyPq<^Im4t#m>q-OcN2+EAiD9vkfL7zVRv^(ytFdgWnbe!d^$x+;BzN8pnl3IGdZMA7hq1wz^<Qd>Yqx+0@}&V%E4f(2*;F~(!elsz2-?epIVhk0^!li-R;)|Uco&8>&%O<_gc#JK)HWk||6Cs9TI@KXmJ<I`sD<qe!FQ`Mr*%!P5+76#?W%d*9i9c7bkxnh;19FK0iudWGaBP@@&idq4AugpU9;+GY6-=&W4E89q;OREfw?`S4GSW)??96`etD7&akXP&!8bJzPS-tiZeyj(Xv6Gw*rja5A6?|R60|QXr+*A`;*8s)tp@dw*CrO*IV(PXG3oeJC;SSY^)^{4F5}~mIkBeO><s%h1?dW1;`aVglGCSZ&uZ0x-=mcn0&*m-QweyU_FG^ed-6seD{~2&YH@sfBr}y~wbH|)v+^#I#T{VQ@STR$ZrIOW7>Qu>Qzn}H%(CW#Y!EuUKcp=wO_x0q$Rt@pnVJ&$cI_kO{zhF>Z|T!XEy6rZR7u!RPaHc~t?KhB(o{!vd>c5`Jj9tJSF7sxv&>|h3Yd;UIc5+ZG0iNJ)85;95YUg3;SvTnP?-q+xXk{B<{YJ4>QM+Rh^8qV)|KlEne`Qtnf_g#uk}5Bwvg!|b8tc&u{9sE-xdB%rL!lb3_*>Il{4b{SCWs52yzRsRxZHPWxnZ<@h+K{!A`AqM>cDGJAOXViyfT6z`TptKCbiRQNFJxFhKb4nVD8N&3O7uza=b#BLHahfp??uO5Updfs&9xaKqaPEE5yX+Rn{t^qFshnTHG6X?wK68=6$h8_}-Mu$00&E`5dqIm@!=aplAtc^azU;{<Olc{>ThF{M@+=cCC6(`hmQRg*;&I>%{7hb_XhEHO2tLGiE+mj#*0FdUdWOzR{Pf=jeis>y_+`_vN2Z~@!IYdg7!C9-+h>gp#@DzzXx!{<s$JoR`e;f0CB-Gw6zZKF1Y!x1dlfgX53WQl@pa#&ntE}5wtGLTe!6aj3+_C(<!LZ&%IlBO9Js%0xpK>DwPQOHJEb1lR<X%Y%gu)DV0KzL~?<-vT3<r8}rxEHp&1ZGWv3(q>;%YUd5USuwHL>i=CUfTJ0+WvWak-Dg>WWp4MbvPtN1vLdLNKO`G)IRsJ|B))`z%jb?98t{L-nOc6nFS$&N4A#N3aq9qvab)1Kk6#-4h8)|Q8!;BQcrP}b!3DS+BW8aTwT>bD5kan*&CyI@_<lOa+V-1F2qQsI2=-k;?16+pRJ^t0bHn!sQW=UUf)K&d4o{hW9c*GtmO$!eb(AEZepBO4_Ma}X-A7O^NQCE5lQklD5E)9Vil<Cy+ZI=%@(PzW;N5Q?0k*PP`p!$>T(0C+N@u3upDS%WSE%Acd3K$N*(qiFCm8=+6GE5D@kZl!QfIoSA^nZU?O?Hs0FV$`zEBJ3{fupfg|U2h5+mM>H~6x^2;V?<r%Tf`<!{R<(ypDUct=Q8(ekgMhAf-He$Q2SRqSIYw>O(Y-rEX<A&R@3&fR8PB7o{iG77SM4-?AtM1-m(q5eiKYB*5zI!NbrHJQ6n2^T|ol6?n>CkY4{+2PZc*)G$9rK?9CrgloSRi<NE<QL>1R&ma7(WXFxH68-MkeRn@E<h{1*<n0!J+S}BHuEsy~<phwTWeEzm3|Lx@|_>DOLRzH`<Qc%wI=+o%}^I1|(xgZ$2}P+v~F&I;NhRrY66s<iL&WcV(V40W1;Ii!Ai}Z+1p4HRBo%dk2H1<BTm9xYv$;C3aDlE17e~G6GCrYcu9;1WBq75=Nwp)+@XQlt*OTj}yutbX@lh31Oe^mgSSm$5j4+wNM-R(c--0`afPI*)JmC#7T$goFVm*|JIuyljpGJ3~@t1SW$j%0fbHfBF``+U|9#(2_$@0Hgfp~g4oi-GcRibS<qX`BvVQyB*TkN2hqv_qPQ(37U1QWAPn$Ew!|W`X};MrvqPSneY4s1O&T2cDvwCa$ki}?!GIuOKma5j^kFy!0MpnG1;Tssw>I}ul|P#u1$lYp)TkUG|6GH{fO(FWbKjIIl|Q3wKWURrz9U{<89#GoU(P_WJ04cXK0bE#R=@6ct9xI1@J-hay;9LN%Z1gsUdpH26pKsK_Pa3oKivxJTz<AuB$<Pftg>cCtpQRH1PBDeh$Kp~EKHN3(g(YE7y*Bq4&NX}1Ga_*=ludKO}LZ|E-sj^MmxF>V{3>DWARHa3R8C-Mt;W`;eXAJSz#RS2ovacg8*Q_w6{O-k^z}>`!!=ZR9c~ynX(B8Lr4*h*LaxaB3_kERq>Sggk6#9J(0IKQbXy=9QWmdtp1wF4xbe1VlH_X3`qfJn$w0mZHpx{S*Ysnkzv*jL>N)E<xHh<u(D2dqbeI(Afz%kaJNc84j}^T)?P4`>oiPrUQ5|zsW^YS4F7Ct)>3~D^K?@aduataOi<EicN+FOpsYBQwki~nu!HuARG50(Bt||exfdL=fJ+2<W`xXq28`LwhtaPTn7V%cBYMCyo}@vy^s)$nmVXVe92+h`2#0~FQep58XzSQDC4}B$66Q~ygz~mfLLtn`m4E0#_ffqXHQ}n50uHP8nWf7f#duNsQYl|R^$o5Ggb>5DzLe$PC~f*MuxF8enB5_kQ3Cp}e&0Ycx7difJ)vS3E4b6W)FL)(Sq(?1Qb7Q7ah&R6t;D7yPpi8?3AwDap+Lmq`<RkznB^UF!CfRuJkF{;Db0jQdw;QvCWcl=$Ci6;?(b)+lgS&4+GdObm3_(1$A7_h1OE2AWB12!{<fg5T1PLxZ=4jV9&@2&HcV+7UF8*GE>SE!faXoT$X?y2l~($t8`jCyGgUwY5w@J=fpJK8Bp_!I6Qj@P&o?AiTK;)_vmA$@Zhrln2;a>LH3k;OwHE6l-I@{QiD3SLUpk69P#e%VlrI3-FHLafcEq{>$~DVz{X;!HWpQRxC;(#{y}hm*o8|T(U1Mg!Q51<jooaMXNcA0-@i6Ll(vBkT0(J<v7^!m?nbWt;gf|~&0(2~IOnQrUiy$l#<K>85n;dsQPi%0@u5sE3#i)a&qh4JQ?|%TxD{0R}*4>Lh*bEE8=reG8Lm>!;*aY*AQ$vZLNVS}60Ad<9fk-;G{L!_6><z1Fht4;yt|;mjyXf#(>bT>d)mtYM#+$QPj-lEdUEyUk3>#gZFb>A!=9H=@1xHCSqTMC^ruSp9_m4;}MhAg2JI5eu)(8zp)&X}Se~vD!pWVV4n<l#+QK^(1jYM=hr;gOPteuZpa6Aha`gma`@*e+p@LQ0#Xf;$@Ckb7F_SaIb!m@gnGqX?AiD2GCoE|e-jA?s8hjVvpF_ACGH2zMwvi`*_4C%?K?_CqqejZE?5U{+2s`2|?W_WRDW*-8DIt!7;uuK98Xj`tpdlJ00oc*{EqT)+&id37cc~F-=0!m9C%E0<FYk~Pq+3sRX-Lkm&jNk2qD3YRH*Tw{TD4{&Jb%hmT(*h5>gDRrA9cyfMJx^I^A36I27bPZvg{5NZ09}<R&hbpV%L3O-kVqee88>=Z6yL{sH<2mTOLzLPBIa!LsC`;~sOti*lta^MJ)116Q!iRhR7vjM8379J3|B>moF8_V*kB?Ul_I>d)^60I{FL7&rxAcKX&u&XzLjgEV<6B}3+8qn<?S`?cP@>N#z*LdtC?>e<HZjl@<$?T#XW-a0S&UYVgY4(YvvDJp8lmiaRz0$z@E=^tlpNfQyOH(z(;ZLsn|zmoH+gRPHJ3t2-3_pIyTh_{du-;wP3(t@<O05h|sN=pDL?Qxdw&yVG~s^q0tR=^hYk4Mr2oSjlf-r18azbhEOypFRk|UYj!9Rumw?2fcD9*kRqNXA3hd*%Yh^J1?Z~t<b<&*(R;F^MZN9_R>pS<5;HabRq;dF)@&6EuI!rl8GEcqwekz8N2oyrk+@%o{f|Ia+|(8YKUxa#0+g=5QH#K;lY-<*Bz>D30pgSxkFw_ClEy}+u-T1b-9Gg4?GdEQtqZ(dwzn-u;~Jm9`<Z>*^%kF)ff<9QUj9!zpu^T)M8J};Cw#f=albMupQNF`z_0-l|N3k3(N3~V#daxTM-!mhaRfyvuajpyUSV>PW)9D24`M%8*GTsvVG35Kd0GI3t^5mwCivWIx-}g7akk>)Ad_A_d=0HbnDtDe0>FcT9!kwp0ip+p=(f2%SVVbb{S1?7o0me!XC<lP+|7eV^{E#{s9I9T5AvzKDTY<*f4KdE4`V_g6vkm)a{NAV1wlslB)HFg)_Eg)MemwjN@IF820bmp<w1rzqax}Gb4M;{W4_Y|M=&>0?_Sg$AgXopv))uFRiZ7e<WhCxi!IXuAZO@uSsEg3Wn4PH?t-Zj07Yc`85s~%K@!U3)4Kl(&OCfXR^ha^TzdzQG{MOr4zZ3~?FFDkX*}8#{j!k-b{tPeo4=9+q_p3=&kQR1m0Q8H5V$GaN+pCZRI;``wk0UiYlE4j_7qYCqs*cK$%xC#l3c3icDs?{Ax%3Apidp#Vi?-?QZ{04AHTh23M-GK{(W)KaA7u2R59W68stZy-<QX<b%8?R$F@>qv2yJ}ex&XwQYzCo;-WWMyx2Zjo4~dqno=$dBVV6FnCf)`kWL8kY8-jm;LSWL%T=sb<;-=wI7|b)sS*N-C9GQK<*>N{qnunB0|ftrDoX?wOg}UN0rGy14l_k`*OQW#9`bAPspdWd=P>vpe3~T9{?al3df?g4OZ*mt!F$%fvn37k$NK*qiQuz^gy+SjK-iM-4I;!svBi{8Knu9;xO`(O_la!)YDi~~%RdsE&gVswl;BR05JB~CR9ghh6Ld1>H<ou@+Kb5jJU8gYP|<IM$e)r`^+e_ba&vB-687m1$3hbxaef$?nbDqN_gDl!te&%>jFQD=|AyslC$e;V`!A8CwzwNUfmE|4EqxKQSXryJsCO9%WWlC4RQXevShc>M-aT5ZpJ$NXvGMG|P{O$V&;ungB3>5UxxZ;yDo21Y%N+Nq1v?T0GOFe;<>GNbj*n1;zZYlBOz?bL&BiD-V!Ydke_}oFmHNh?Xsvs&b~?4tcf^Qqn_VQrMiyEPW_cI6J!hvQZQ-nLdoGD?;hNh7<?@#g&?S8AL?A1NwuP?wCOD&ye8U4u$513k@Q}7S%)m47%s4-kD#!CU9IZpNFe-bg?G6uX>F%$+{a*}+(Qh^1_H)EB;XVgPF@xNaaOIXV$&}fIl5|w_H7BxpG@&6x0wDq*0{{D!_k-(Q6h&BQA=zHtyJXF?N0(B)L6+o_?{H+=U_+CB4=Uu>o!54&b4`@#qvMfn2g5k)qMcO|t~(X>r~|zYc}>$irb*;l-fVP4RXLtD2{B?qpPPL`x)Cb59{&ny(dNi;E27YxlV)Z#7}0Y)mTI{%;Ack6%v(NBFdPebL?_lx6AaZBQp;#f&D6{&S{%3y#%2ToWo{^=(O6BJ)0~hl)J=~^w-vEm1$E5bC6RqN<FM?i5`-HN5R7`3i*k8S-45hpWJKD|WmlKGV&-XzfJ|y6GxA<%r9Cav#u2JyrnT|bmCZzXpO9v!x#`|)PMzTIY82I^P9qLGwP{t~LTe+1bWO`f6vuOlqdV2CByCU2JfWa2!a!<ai^hFsMn^F+ooS+pVfomNK6Rd09U1qD!;(6r%SPMgQT3c?Qy_CaAS+EuElVS^O_1fHXzs+|;8fExi^7TqGNESLYTF!-Mr9li$D;#~NIj($oJb_?$jFF?wOJroGXl}DnA4(}s?)Stk)4wT3FJP{RkTS*!r@=uNZVS~vJP(c#ZBcn?!rZ%k&g4oV9%T$PsYRPc;@!G&^J;rzl74A87_Zwgr1^j6-^!4u7o%N3wk#rY>v#i%bCs?(L7P1(ghjKR8CaF3L8WsNRWEg#KK^-#jHXY9V)1K;XHhkr8_VcRaDZk$dJqv4X2Gzk>PyEIH05h$Jx!2c<wIqy*N9*qe8jNivTW}i8HyBbl`^nxcx-lAwVf52wcMi91(tGAiH|}XX()7_G;+PZ~b9wI<%Y_PW?kQZhW1wDj`G`l$E^pAvGn5qW#wWfyijwj|_z0zn{-0ZMJ!I-!`egE3LxECYa$be-813WLo+E4qr#@-#aCLIj6WzyeepR9$Q!-F+Y@@LIp5Oekq|599xZ2PgY1OP3qCJ?#X53zv5rCkluUYU#_yFZ*YA%e|~P4S(>U-Wr@(IAP^lud=-`3)Buq+tylcw^8l(zb+1<z%I^5}O7@QBt*f&hh{hcD#;T;G^&MJ|l8FqxUe)j0FB0hWhsu)m047NcOL@Tr$)ZHCC6Pqq#KeEMf?rbXe%ycQG8TVjgREGtNE{X<rbpLiSdkm$lT=cj4kby;UHefsF_`7&Q{|S<yM|#fqk2e{Ot3T9V9_wZ<eHKy%kGp@sFHQXKwj&OJ@}&Z3fuQUA~Bkm(WQUw9B`YCMs>7JMP-HI-s7`kI+I3(^dUr(Wu}&ykff<W!HGl@H&>FT$!aWiKa_xx>oOIAVx!1`X{tgIh)%mv*L7XjL7)A+ZoS*?rsws_j_<v96Juk6zTx+AmD?|tvVn-LzBh3czMg+Yw`7HgzF0oL7!~&^kE;@^IwvUcir#s;$kkhVcvO<|4{Bqxb{yl%K2h>Pi#nm3@7E3|<v*3gZW${SjS_>i<OGG`2m&wime}|93r4xkQ2}Aq{_FbEd*Swp2m=*I)k`AP=?VKKiWAVD%*jGxA)B&j19*Wlj_i}svUzb)-hGg2+KeWSXLE7cL?;#j5ub2qn)aDc1Vvh8ZMRbQdL;>pB)&RsMB06<_Uny!?=y&tgM8_sJ)?t$Xxuq2`j)vVx=umL#?r}`PZ$}9GtV(v*K<e&0BN#|h=`Dc!0&A2K+Jj)ayS;p+x>KzRjE2o3kLrLV>3Txr3pe4Bxpum2-MT<3MJAOYVpuqd{7H9KTRBf`SgVJ<AJ4WN3#StF6<0dVyoDR?+3U42)Q@k6vp^gyygaN>d^I{bbk5z*P$=Bx|}LsEo#%L5F02q{9z#`e*TR`u_2l8i{0KFqtsqweSvU%jqm<6jL)=WGVJ}il<%_=hBLuP@qf<GN4+9px%%FfH1UJ%j7^nlyhA<@bE9f1jf<(_k)m<Yt&zoEiSbpdX?fRx)J0<j2`jUgON+_X%N6V8SjDT_E^p<w4>_7d%0HE)m9)t+H>4S{t8D51B$i*01QfL3AD=S{D?@}E7q;ZS-m*#&eS9yH%`y77Nq2WBAx8-*(%(l?!`Sx4>jCHk1El>ZdBs}xPDmvEvHyC|t#Lp9hMZ%J(mISQW28jic6W<J`KkXIeC2W(s{YhN%EfZzk5D?q&nfoB;Q9md+HMox^Jv`Bd#`tY_{=$X*JM^7Fn&Jq8TQNfukrjxm#hkA{zV)>aDzX6?*SVXQS7Ug1FzSibSM||<rcgqH#e^oXDdFdQgNmVhoXspS=~abx5Q_bP@f=_uJD^7Cl`|`VK5&c6D2f8gxENNNx%b#*0k*6m)U3EocYUiWHe0U*WuaA_;SC$A47+paqX{%(&J@f<~x(YOv7R(N|A~X4ULJ(L?Ckjq}J|cwnWAOTf)S~h!-Jz5H9p*^7%jvi4-ON_s!?-zTNG?Rt2irb`=BlF_91U%W#OUA)ZTj*=UXxmyM0WK>xaeP&P!kPV=nTUeC@A_}ngeu@!%L|Mh&^WNv)khHxRq79mKE8b}hrcMdMt87bkx3>t<G{DQnBoFD>>P+lA{2v-6SMCceT?+2p2AgaLLQNHg$RuDpXS-u&3@P1is0tWspU-XrnS$6bRm4fsUlTpUTE{R<p-+KukOO6tS35j20kRxAGUKt+@ATa{OXD!ev4~z660Q=950Gj|E$D%{00aaE<y9;XP2VM`x*WJvVE#J1yf7`b0rEKWj7|XKRY%JQ`?9_}*k`fVdYB+@ND!$|E$8Wu^l;IS)vQHkQkPeiOw>F_gRWVv!O%;ywPO>J4g=J}IG@_^jTC4&8JqhFTWlhXZC|=zgxmR%%k7V5RsgivgMK9{wHp(`)3P{AFsZtf;=S{_BRgUtH@~<L=ah%6AxwJ+TF}dAcZi-L_c4Ab-gq10RAm|ioo4u55ZueC!t0oA8a*Fa$PXPs~Cd&ljh(S7OFhXP*d!<qzC80vE<kbPHEvVF)m*E5u5CD@f02COJ2gLDkI2w&+SrUl-1fj+e79NO}g%09zDJa8eiZU8dgn<Dd7#IvR1OPA^%8DjUPY_rwiLBu7&iF=r*mtsPAwX96cl8`<-<j~m<g9MhY~7Wj^}t3IO5)D*rlLh$39@oYiAG;5)X{aY48Jb1CEYe`BW8ZYDv!(qv3jgPZa?B|%9aZVpM`sQqQZ#B@E;rUSS^s&8?k<MzF#WkE#hK^FWa5z`D(xR*(f)W_b<$j@$`N0ok%4c)pwQlV{Os>>NO@Y{E>^H7f_lB)<}aSv*^u~#Q-i*!9v=AD2w|Pxg3(drvBthxMhLc?e+#ba<Fvqdq(g{h`=$*vgw};;idOF5~i#sH#d$SH3PJT!m^C-(H6wQaMRUb=Z4{C(JgNcQUVq6u{AfxK!|C2mUbTNJTEtB3fZ-p%mL5`#!o4mep=k=nq{q9{N@%1x#A_>7=;1A?Lc}b$koxv=|X)h?9{5Gb^*NyOPnL9b5xrJ{=KRK#=N*i5j)%tDiYM+YP_OoOmwXS!jn@<Q868*50RBHd#7466J(RC3P2HM1F|&hW4h8CkL-)o4-w*NU{TO0JSz8WUwo=J3|96Uh!+|SgBCfgx#AJeM|mSma3E=MQr$p#i5ulO2%Tc)iD*?eoj>O=dHt^Kij!N*PK*iXU?F`76vi&-UI7d>3A^zpoW8Olpo4M&Vlq8fE}gGf$*+chpyYX$dN@MUMXgsB=nv$O<r3?)6b}$4aMs7rViuluS6Kn1XxS7>Lk}6TY9lRYw$bXE^G-e2R3Y*d^o4E!zwU>v0#apepJ$iNBLno4Ss6P}5cESShQ&5pwAfw47_>$}9g5wF2$)47YUq|x#o30VC+4=X>d-<{q%ZMHnVxr=16${0ANY9Bt*O7p<$6;zAiO%xHdNb4Zc#$udr&nFI(a_5UvEM{nIK*+J%~h6kWs5^b~}q-%kyC^JIseY0;C>dfq~hyOfdd7a~Q(xT`>p%o3jT1Mnd(nv@6V>ttX>~8V|k0p$S|OmYP~0Ha8G1W?Rq+L4HZiuDD@cXz8QRi)vb|_<V+y7Q}E=CeN@QiF%=Z&t@8>CV~<=ZHHF};nxO6P8!d<MzuXj*CtU!Ni@gN>B;L>64%;^hH^t1HXI&4>dl-$Y8R|Q=c8sHdUu)juJW>atOOWI)pCO3LKt(xe$P)eyjVEfo*TfXw|C@kIo4s9oC(i>c!(d*D)gyxew|Aa=8QC(V^>XH)cJpUP7c;jt6EG4OXG^!mCE;jssF<G)<r{5O=TPDLW2#jm`lXdmJ#pL=me>ww#<ntezQScZL{z)&AMs<cU#i~2OWlgTU*PQhC@NdUqq|Onn1YnF$_%XAIh?a5n7>pl&YcYS?h8`X|eW}%&2^CYnW|X9^`_?KNQutIG9%rWmp@pj`ULm5va=+&N6FRSqq`%wTuz%pO^<*Z9OjSP^&sIA+kk{U3UP5ea)25+Glb@S<~1Z$z-j(5ooYpPX8WFLrF`Tq75YtU(GI~=t*j?h6a0E_F7!bN{Mhaox3+iRK?kJt0J5G8;b!;uY^X4<<lCAA~gp#sgR?3Vl6sqv4tf2qArL?h%&JB7y0=p32^~rYlj?*EfhzrmnJ`#-3>aSlG$CoI<m=0u<;dWIMLidj{)#utp0q6mK14#{j8#)>Ir(!?c1IY8M>@Jh5a4S0p&lc+p+|w6<g@>sz$A>Pj|X#{%G?t35E||Pzmq(W~xKF`!&`2xly__2zv7W`?6AFt+z~BbmJ%EOpCE>xwk;XQw(A>uIXjHUBQ<Ex#S+xpd3~iGkQ@j5byrl@m`O*&>{Zvz_xovVT4oLx<vL!t3&wWg80fIw>QB#jSUWPQihEmLXpz-ss-#QNwz=O6vujbT#I$)f{x_<;R2W2_CzBh2<Qmp82CRL(ylXeRpflAdasM`FT|=+5u3kGTquxpm9lP1sjWqILU|TqvwHwzVQ|#BG@7x)Udu+=X$EQfk*9W~EkW%O^YY?>g5-^NXue_G_gQ@Fb<uFp#6W`9Cnj916l72e2EEs5Rf=aHM}Zy%>*=sD4@6?gWKEeBsl5!=w3S#-WXE1FH^f9m@^q?`VK8hMK&nDy@ZoaSoSm;dKHz8tiZaHR?y)HldAQuF=HQ^RAf<70mZ+>G8I^TT<Q>GtBH?umh4X{=&?vVaN*0V}00$|c*~;F55CR@LTrT)=-k@z71m(9a>FTpkK!Z{Z&h2UM_0ATQujioWS?gEfM;b<C`(3AtYQv5;R_)<IeIjR~MPc88DyFGEmx<8&n@X_K(&XLd0fOaJ;)u@sWo2BVVH8jwL>d^tzM5KN!ei8w!aRxr6)O~lk=c<dzqGpJ9fVn7^f+;6=mrzJl+$eJSsiy6CC=O8O)=5PJeVG4JUUIK;U$bLh1yN=cL;TIie&?Pwr+FkHI30;-qq0&xlhFJFJ)T)+US9Rsk&ehB<tB_Z&-J0BopAJBz8dLG^pmH()VZPS=n7Q1@SrQ4cSnog{4KHLfoxdX7)LxX<#_k6Huyg6VkV2{v%I(FkuibFW~>FZ43_Iw6vjE&^Dm+{ha(AX<7?$;##1xfYpkJJnRqjr|+Q_c97&UY9FwcnL*Z^8ql1L?meP+|6VZe>d6uo`ZMYrfzn*|=m<%=yPukZ9rO5?elx_A7!zksga(~%=saZ;Fv1+1t`5@;12cxK(FOq%cc%Vhd7Y*N*}^w8TIFRqG>TrZN*M<2izeV=H62VK5nnC`5icg?042NCbqH}cMWyrpW=IYAA-8+D_Y+;mgoFK#OFpH$s5~yO&C9wLCvQe}w#5q>&b5;NZ1z2;CRYm{kx_g3bYsj(if=3n-c<oHBJnZZCb+XpWm)r_>Bo@CHJs9!(-VZX<hmmZ_&t?HRNmah87W-B0Lh%<%lWFqe!Y#3W!xnYkK(1@8TrV@*VC%CQan9V{dJt5gTh^gxN2}vO?O3e$rySbUXY!~xnY^cTNTT7Y`KN|1nG5kT+d^quzz!fh9}h&q|xTLnfifhQ(13pkgRnO(k&TcB$Q{IuKXZu$+#llgrT3T=zhHK+NO!=r9h{4yto4(2&0AgwK`)f)V$=l^|e?ahF^AAmNa(w>>ZKlF02;sPCa}Q3b~<etaC31k!D;<5_q5i1M2e&%ih^~3p>xJz0SGGWmr#(aHemkqE^P594He#k%`wWHo1F+>s<la!N09W*vWW^J|){Rs$pn(DJ$8X%+2GWP&}muh&xIAC|4ZeUm{%4OHof)H`g>}n`PzEi3C|ugZO)CNh1@%`1p|{|17f?Hy-S`L<&|ixZ?+8!U6V>svXpbmQ%I>_X*#IRJ8lO{kjJww?OtXi!{(l8xq7V4#MnU((06VZJO<EQc8)k1%LFN!7GSA!Ve6m(-mC>&-&5?UH!_4^L@t2+XwEmAveL>T!e}Y+>~k}79f)>5S|rbRirSe$G9^-9@nW>ibKnWBn1FQp}A$lDLh+v4K($BdNKhYd3M+0rQr-WY^iT(R{~{{;OdkjaA{#zAdSG*06K~)q)x?b?Q^BHVm<(y;AeFNhRk#Ajlz%ojc4uNssauvy;CUX7-wr-6ah}32Ys8j#BV=1ha%=u9;zE-^CNDqZcjxYYt=sv<qfQ=DVLJyH`#9txKvYB-@)z6+Dr;&Zhb)~ROD*Wrkq1JfJe{@qqJog(aD9T%N#&>A(NW){?*Va7McKdZ=F)EJSARl4{}CPozkl<;`LcARD*y`u(u9q1A5}-Etm_g*yxu9aZ&p$6FZ@AUpvoO6H%JqW+XNmo(Lw8JzlBw;xU>-KGu)C8{3wn&klg_D7>-kDO%uH3qzz`9K`dNBG-JMu;MlA4gK8hhNbX*K2#xM6I=8hiNwNXr>!hSj46mrT|y;jQyPwz8h*g#tgd?Sbi<ZYKVTBM$uOh=V~{yLEzZM>pLeBj4y>=c4adNEvt|7p{N8I#3y@ZgnE_0y3)}I59~Lz3&Fcr3qE})#bwg?73aK6hteBGnrxo8fIm+~Lf=k?1at7;lY)B>wd(d|S9`GXaM<+IYoiH-h_q|v|9GSEEz>r<%A$uS;F%aKSEM)s$@(-<aNi-th0}YkNS%A}+5mJ!A_HQ@L!G~@CL?h880hk|RG&$a4?-+~d_zmnLNX&#Rg1Bj5OHa%OnKQd3zsLl5b1r3UZLSVmR+QgCT_~6PYU5d#%OR*}&`&$ox>~6;?l0)lA$+v$|BfS2X2!L-%LaU<(>_1QL_nib3OF`B_VDCW0sWda9OYP8)sW*+X(ZC)*dFUxtf=(8=XdQAQ>g)j6wnWRpajlIjdWcK2H=?xcabhak4)8l7WWipoMJowCjL0t9n>`v!;EaTxvU(K*|gA)B_wfWU<#Bk40mSGj^%3Saa<$x5|N1N=z;lMVH1x|L%Syu(E0gJ*jI?vH_;}b-blY#MKu4=PhUE2c$<j~{TUU|<p;z8QbqRS8{r&ePt|xcok9Pb)%b*U6=Z-k_D{Cie5RA4wrK=b?_1Q^W4w3^47)ZUs#)vgkho~yUl?eJI<#-`4IT>J-!Cg6HK>Hjubh(nl!O}w61DfYGEjBq=0U7-$o1Dnm|jY%Y}>L3XxB7}54Sn2L(lV)_31^=wc$x31Ik}@(1^?5K$T09DW`x+nHOmfAU{Sdr-z_B)%c@$sO_672{<-If7zq{zG19T9q_whxy#z0KFYaVK#S&1qhMd66|IWJu#b@Sw@v!KUg&RWh%)dMMG#v{?hu(`;|5E4A!79>bv&StF2$yx>E<6>5d`STA@j@gc~WHrsEQ(39*qv+R}i5o6~rO5>p08xuUVF2Q{w@Z5_NkTX<7Y=I;wBA%dD2&R3E)*19+%Cdhi6(4saK}V-?Hbwh8ikybEhe2fqrLutyLuHClgo09hSJ%(mw|z$WYg1WQaKaLK}O6viuyG6|5b$nfA)#DSeVOGSr9))T4`hF4@O{gf5_H@Xj(yBLuZr{O?gK`@6xv6-A*6FrNEY0gE_`3Q@3a(Ce)-=kq=`5RL^kSs-D!lZn*auq`@dq=*d>GLlg=7KwCI&;+j95`tlaSi~y1{SeIF-pVTCvlikvm{81Ra9FB<*rRapw!Xtn3zLQWhAhYu*zsaw8znVyd*sA6MHSv?ecdtVa;m+qm*A|+_yjuy|#;!>LcT9K>|Dj1uw4!6S8mRGl@q!-5>+xMLYOs<$w<KC#B%Cm=DLxwLN3UfhkYP=4C5toy`jHT|VjU1K{7ww5kq-?3<R#*$8+<R5vk8syA8LaGf@*{9XoeXZ%Q;{qU*TZL1#|jA0<JG*IB``K%NE=_C$aMH)U~n4_PA3uwl~>@>J1vXpDz3~?gD4>etB?#hoQI%Z)wYJ`Dt;Pd+v$g4bu<w^sL2CNa@LWt^uhu)YY<p1%T#jmNSA_gF*2%V#R1&k<#^k%^`kMrnQ;Zymqu<8d<VxxbOJ^Sx|ugbT;Q34}Gm}ww45RzbK|5WgP_UUh*MF;6(rXvUAh7EUE3CNDl5oVrStQb1%Znz3ApL?#yrB=jrV@e<V*|vWpL2BhlYGrxRB>lEevP(-uALQh}=P50{U%lb?4~dUx$`W0Zr92;zeVk3bMp`W%F|~RsOPm?h2LNEaqi(D1<@*vKT{nkTf!98YsG^ta_$<vvm^rGz4m#jwT&F>tpt=N6W1uo%r)0G_)&7=N;ut%Xa6&eQ9ypACJ}LiZ{xjRz8pOa*vALO_9?-<u!}lL<O&Wth!kkjkCS8Vo$cvdM`3Qop2=)Z*F`_vmA;`V&jhpPDg5j;Yl<|(XY9R84;JIOoF{k!F4vUlNPo}n3jnA*3VlF%J@iQ5RLJXS{PO}tHOZr16$<K9~c;}D;pqhFpykuV=*YkWLo^k3oi?TxW^S^zEny)M@Ea3fmBv9_mHwviYV_ND1pMi8fa__(q8<wx;BZNhY@6f3j-cfN$J?5dZ9dAKF{dhJA$Zpl`0;<3DFN0OSqehM{!*}Ft)Rsy84*Bo=+3B%3?j!YS+lJJe>6=E4b>F(M4PcvcRI+Ak(Q&%`9Z``v^lQI4Qk7Uo47Yqv<>iFpe^bd?jQ=5k>UPY<TM|`&tSY%zhMg!+0F66_^h?4@TrZ&%(e-pw?~*uL6{TA=kpWn!9uoapg`+^J)kCc@Lg8i3%cKE$cBT5f1gdQphC6`%FyF#@EguBoo9nUu&>vU!hcJu_UeL14?fOF#OQC-VHyqhN)cP_6Vwu{<ATETo(fEWx{;&OC0!los`yR37z^v6ghTWvgx;?|=34>`JMpUZDH2Q%yil_(h_a}{FoT|m0XcXgy)hH^Ldk{X<YlTB_fR^h%1u$?)CkDY$G-<NP0p4ZdppcZ|zh<3$ZWEUx;U6wV651Y|`;RbLbXIdr8!p9IeuyiBeM`}OZz%%k!=k9f$XXPu=1<rOFTEU|bY)1p98KZeL_*QcgCsGE4eAui<UG?!<h1y{RHHLk;)^3?f6x!7o=r)%?2RJeCmKZ!w&00RWI^u<YZ*n6qJp?=>Z$q<$Jb#v4M2xT1dw8!1*<~{q-bLBYlDC8r>j(K?FjVoU)Vcyl`}l4DAIqe1TWpOv$7h^&T}z6APpTWr2fy%k_77%3CvDdLUi5+7ku`v1Svn0;)7If)%B!MY=%b%q%VM=mB7i5(o03+P-!NurRN`7TzEHZn*^oed|UqJDjHtq|Awn6DJxV~9dw+CRH2t3g>|>U@?;Ett|@rmvu44O6gpYdR|SD8CSk+N3s+KF0w(WUm|iU$(!C0FF_0^SN(}q&f3}@!6D{NwQ7Lld9Y|IBpS~1xsj&H3pvPB>mE@cdr+ERkBz5Z96Dt~UaRqwWYW|+Xadl2VRM+<=XDd{ttcH|<!|1$hZ#^uDt-3ytS^G$~TtE4cq|!D*<*lhsPbM%*e*7@@kRqwyd(=Nkk<CRZm`@g5Ml+xtnP~l1Uan03`%D&~Hg8H&E|i&ez@!u`7`1rCQRt5^rWnW82IL`pqH{~*luSSgfTEXR0(o_np?)Rb05VTej4rTvqPoA&(c}xv_j77?ndi%;hR4X(`F$YRXGk1k<*o=TvE3C_XLWARhWeBmOFX5c`5dKohJB!eAPGfW5)p)}-UfHlBK5Js!Nn8bYBVf@oLwb}y`><-(1T8M#x)G+1qcQ==~T<9qXbX_ll26DZqbc2OqV5XiY}?d7EpHn8h|OXkUJH^7<)jrv?XVxyl20t+rkL6&AN)c^DL8$R)x>>7c=BP+OgD)>&QyQRn@lV$DIe$Bi!S7TP1hAiY8AV&>AT*k&Zh`ExA1GNxM(>*+<CqNt6-nCylr-AaLKGi|wd75SVr^cz);hu5c{C$rYuSz%K2IQ8)93oEfe)0!Mkw#QH$d%c~W#5&C{qkdQoEH;5rYbO2HsR&)0PDGUXCzfCehnkd#8*AMRTqeM(C_T;l8VTyIY-Ns&lBenKaHMDnD#fGGs%AlwY*k@~_>6(>e2g7nM_^C%r)eEYoBE&~iyof`wcn1_N878W}qO(nQLbG)Bg7@n6OX~1a;ui#6is)$GeTPb>`w;6WQST%`bUvaYVdsf&Hj4YXGGWGntGf`Y59&z6GX{e@wQDsDF;0q`ILKq;2WNpvUIFTMks+h^)#LtSf0d*m4So!bEJ#|BiFP|Y#Xsk|tBDYC3zaeYmxW|~hVdma!_S1QF`RKn#TDwTd}9IFLrPh%PewcD6ok8b%gJb%zDpLIY&S`;U)?W8B}5m*kM7eE-n-6aPj=e^>fJ09HnPCfiem!>DzFZA12Moqo*e|T#L!P&br_`yT&8D-0}A=Z()JH~+9ptFiLFEf2v;bcRroeg#~AXS%5JSk*R&$y-~ZEb6>ksqVal<nQ|}J`r|K+YkYgVG&bz`MX@t$GXj%9Xs8>aEt5|Kh?@mfXy*rNWW(b0%@#%eY>zAM0(faV=PvG4ma$D%s_5lOvlqnNY7J=sZNSR3miYx9seeqEY*UM@5r148+a|#}dawHB-Z*uz1S&+bwUjzUHO2Xq%5FNr;wpNX5(OeI&5CO_~c8X8(+njMJ7nDUGyUL+%woKr3e#%gpzc-by=m8k0-#F$S1K7R*UilyGs|1ENCoqC)fFN}=vPqF)q~t*(3=OxviU`RgE$~BQcD}Z#&4k?hv@TV;Jg9nw1N@32G(if)mMkIO%=JN*-A$+Ab#V!LvMOb(Y{^0>e5rP?{qK<G7R7j05COFm64k2lSaOSNm4ePUZ|1zJ1L`Qqd&NT3)HPJ7PDcuwS&_|4V^IS~v2jF4UtwxV#h|l{6+9tRUCIH2ZMk0;<hX3UGPw2;*d>KZqhz2KBw;Ms1HVI!FP%Y5LRk2CU3M*N6N7AG_ugE3!PQ&#CZ}Jx<0?b1IXIQa1Rsy{IcOJI?0u66TB@;nATUL}u0J90b54rS@b>_UkB8-_KIxkb>7sUtrM8@P(#dTdMveiJUk@+GOuU@`*Wr&3cWK(biEi{kLE?8Al7#nNx$G~H{6??uGJ>*oO@Fpgd{OQU?!=4`)p(*??w~wnn)DCDgeQ6}EqDnfWnO1{H{#qs3Za(S-~v3+S-bMsQN6<r?tR!b17*b54<y_{djnRJsu8(NMqoLnunC{Kn+`?j>2#dI+eu2JOf==RF$(8AdP@t9hEI!nd|@7L@9h27gJi%WUeIZ!{Fy0&U{r*V|3nlK6RC8C0tvQaXUR2C%OLG)QiAD5aGpouLksId;U)FHF+`*7@<%slSf^9>BTSQ@nZH^VcZ`IK!Il_9xpl*Yn3Yp2=rVUYyXyKznIb9Ztd*=0BB{pyagmgE(RUUMs0UKY)c6NbY`pL>#Wa|^nmOlk7@~m<x9b`09fwmC3M{uk5aI_^<SOI(;y|M))`e1wa`2)0+Qg%O&NS7dQl_2*ATk(4^kfJHviS~tn-?Vd`Q~WMiBnG8&enPOSkropDC-T=lY=L^PttoFL?$W^En1F1l2#VpiT#pC{#W&v900<rlosa9&{(4eMKVEV7>ZboHsK*O^pEW!p4WvXJrD-YVjtZ=apw$z0#Q)*dYG^2**_MtSB(Fx0CcGxSb3I|>%gqx9SwqJ3enr}(d`2>+cy;M80JPGX&vh^`Ke2P<}+KLvJewY7`h=C;2Gt3zh|tY%Z;cKXq$NFYBlFkS~^xrhu6*jN?FGoA@CIznVnc*o$uoy6&pzaI}Z5}K!r7rmq%qCQcZaV^WTE57F0rwQ%=yFdLMc0JO+rCR@|RVg}+NsKM~$<yJb8dS4x|O1zQFnJ7~bdoJ&n0iHszAx}_C)qMB?`(iCPyXcc1s-R;wh4DOs*TJf`+iA{slpv`j^j3%%(=mKrqRb+L=&-6$T7O@w+?%YnK>3KjRM6d?}`~G1@xVKKLwQ1yBIl#_(1zJ1g{8pPCZNkNnw$%C=L>iVI%(%UWv9dmq->7F*tjt_PKRY|xPCpHE6&`og%pVK;|8OZ+_SMs<az_dLSM=5^usRVDaE=IVs2&)7jy=Z52Xds7y8l*H2;FTRkApl}b{o*<g@eGnxSMsxvU+iKR_PmXMlHlz*z3*k93><69=3fFg(Ic#58f<SA~3v8EJC<Rd|_6h08ewl*RXBd&B-opmDv6k#Di$JbjTpmYP!v*uM26!+?%{PUqmH_YeaW>EQLX2T}0@Zw85$9=s%Ro1<^)fS4S?uyB|yHR#>FF($!dmjPD(8d*{h;^P>>smgNknXAUXIam5)+0IuX73SQ+CK-S3r*koLE303NrKofD%$G?lDkY_XPe|Ic}4y$XpF*Obzr7+Hm1Vw~P8GvXFODTW1MLBF^uAehoRs6N%_-awXwMoLN;a@@eVoKibV0#ML`!^}bPD;DsXL732c*M|$%0TF`rq)L1wr#uRM`V?BXrepG>}Fmhf}N%yQ?e#2eN`*}Tt9oz`XWj2)ds8<NGI^QPH)Rq$VvM`bGL57<`7WAmkfE=I!}WwN3&!aZPFL2BwIoVxo-8KO(b<BO``neO`drWsr-$#Nvb*^j@DisWKYACO_`2Z(xXgJJmM70aE#Gt`4+kIe8|8jrLecd-^R?7I{Zgi&V6*9nUo<+`&UQP7A<1b-zg(u$=XyIL*P7`V|L+QKlc&##aDsg&P<a;>8B#($0P+=UxNGu5raFhllGu7I1VT&Naj<;W#b*2@(_5J)Cf-*m6`(Uo7)*~f*L12vQRoY$hvu)(Perb7w8y!I6#OQ7|np*z8s`sgY-w|!;b@h<Y3RXg0tL><y1e5=A^K{z*Y)|Kw1tTZM6M7Pq!;nynkcAFHqCsXujrXC;>0Q)h;D|z{jkc85@LG`GGr!uyZN(fhxv|T!)l*2qEGp$njK}h)OPinY3<t)|k;Z!Qq`9$Y$?Bf+8kC()t1&up>V%cTxYHrMoUtfq)&(l_H{LC0i>fbD&-P_YpIGRu-GZ{iwPy1<p<08G;H?5(U$uizcrax9?y=cmeo0nQbS0?=VrWjfs`eCS_0$8(I4e`&G~y0Wrn@jUAnTYb?5XRVqzyW#mO>%Jw9O5tx}y()a!LP`NW+I0wyVSh0{%d%Q53-r-i-=K(X#sV*<bHYjP?PS)~Rw;D8H4Vb|!*EpyO7_OVCVQtcd7F1>FQJ$u2moki_cHMCj(-RFczN3L;2#1$r?@#)W048OtCW%H1;pLwf>u*yGeU_DNw|tP!82IKlP+?gjtZ|I-cBJxxhX{98xvNOKaIQw9q{Ff6lUQ8}&BW^!VORG<tS-AF*C*@FU}&8JuuGEM`L^hTxW)l1@B!r6E{L`7>}b~1PPQ?$<jZ2EH7bI@plg@|5d58(ceArV(Rk@gNh~IGvE_?N6R=KcoZc^5b>bHN>EZ5(YXJ)VYX;{|*j_BLY;_k2uQmgz$vIUpW^ipX;H45*Y)ML7aL0pl&M<BvS$bGC^HA+OSVs`tQzGMG^RnmHe1plnUxH<kjVq{Ehz4N(bsoM;($8{7RSTBw5+3949p2<fPKwxmzyoNJ=LuH?q6A<B&bL9U`zrVx?b6r+$$!>TJ>?H(NvV>3IsU?3e<^2H9-!-Iu7#P$*mTKa>UbcJGQrfsSp&2T28`?$+;t81rLvabvo13jRqa4l4)iP!N-n%tEnK=fFJ+15zqh)KtDu43oIM($SLyRI)<#t{oOQt>?KoU&;af>tR?)@4^wmHL(UNOy8=>QZul@=YgZqczdaGoEf}Z9vJrc?bOEM527O_LB9~4`>qF^qKwukNNzvLY4C2lfNY$MHxMzP#TU6twSA|imckcerIDe-HfSWv+&o8Cau4^+OF$6U_l;b5tPXiNK(Qnl>A!v`A-74WZI(y&+X(`AfC9J)j`IqH|Te}Du*Wfhf5%c2!6oasnBWg0!WoGJG31B;d)GDGQP{G}%YWgTd+(A#fxf}0{X=F>*RSybf<`#|M>K<ESdj5MAO8$lwXO@JmySw~l@VbzlG?U!({c|O-v#)z8{U$vc1c#SO@?zc?m#X1;oqC11;#iJE`m=+~%7jtFvTZ|_Y6I8>A+VxV5?ReH5rn2=Zqhg+X?76hy_;|;SFleP-hjsBtEz=7*G#NOi(Idai6^B5!^VN)MmA`v~VhVD-Sh9BVNKEL9brKo*DG7nLMchDwpew%7lfQNiYyuaoJ5?{;71(acxb3xMwbyZ-jx`hm)z2k}Y51i51?a_WOZq_cLTtS=J#GwCWzyJEEp;7Q^C%;M)CAm44;EtYSzn()m=tqUA$=Vye^Y*Mj!HB?=XyLV_Sj>?ZjtvlznX*6aR*wZ<hcGSQmp_*`pAKh7-6HlUW;x#6yD702h5F$ENAp-LT{sz^EnyPFasca1HPD#{)O6kW=t1;C_g%YeTw6|+0l=Tktgbw)KPwT{NCF@UI8>K9Ux|rZqqpnnFkOhR?qy<Z+*{2X->pL<Eb*hUTmq+zNP(^E+j5_ghk{)(LbM?)L0TCL3(S;r!yBZf69MO=%eOXNWrVMe9;rcf*ua1En@^#pQ0|)t(vQ*M}qDuSnd{I<U{uP4SQnN25NV*=OBP03)jpb;e0S!pP6z(Ofy8`mpq3}t}j&%%?kA5J*0ziLBJS<+JF}ama_QM3b6B_#j6nm-PoR29zG4%S75v6olo2cKx_)17ePpt?K+L-W+-v|?Eqy-l%D>6=x(k=0$Y<?@F+@IWWz}CR*Gw)haFWOv+@2GkAcEc0$>#l;8#kJ;-h!`r`Wz@b)K(-CnGaHew2CU`=7@1)}ERy1o1r#bO#;1U?F@K+Wk!PKnepu!bv(~SLEDUljhu#vO>!kQ4ZF&I|Itn{^voZ+4~K^KvN8yq4aUVy_i2f+Re=7epxyR02q>`;NqID9~T<1Mv+NyD0GbBg}KtZBjW^eic;W|Cd8Z9AKm#b?A~gAPCmi<1%2|8Nq`F1WPfJi%On`a3I>Rf^-WMx!{bN_DX>Sn9H0pwVAr7Ta%cAoEhObGm?oQWH#u+U&4P<le4mi<Mf}o4f~K)puwpli-g-!2=VXfP7&Sy(iY(%sC)4p_l_HPgx;C=v2rKbGWQ1LTw~C{{2}1f1p#?7FFol<u8OP@16|N>K2({QI4=T+2y|cAICR$8tU-zv=bF0JyTH6tmK0U{x%KiclzCHIZ75y8e#x`<3%J-ReiEi+udOR2awU`iCNG6+W=;@L(AamD$WKV)-WjlMF`Kx1DHn-=TghJ$@c%Y~BhtaHjMzL}WGr<WkN=FU>DF_Rm-l$MEOO7FgsI8jG=l9S_;_^{vDQ(2Edy`1U6c@>p8kVjSh=5W{Tzs|hlKaOeTYeiSi@DY62A>#W&rn<X`Gg9776-y((!?N_(xOI10{6VnvC1{5xrtXPiR@xUfiSqk%7S~ta&a8S6gwY<+A{20o0rn$d|oM139NMXa72et>tpf01HjE#ZtOrR1^G=dcq%g(l{x`kJHwUK0Iz`DUmHH;HAwhUU*Tx@DFh5g1t2)4+b2o2`vM2@?cgOKdb?>+K>rCEJralxF)RH4fJwQAi_`lB$uREu=wB+tE}HHV!jy2S>rFV}*xcwzCaHdSZ8V}?7G6+7l?WmWv3P?VcP*1UKgTGAgS%U~`{9+}?x%K)sdowbMRV!hlKpS<*o>3cK8xwm=__TkDBJ08XS4A1J=j(ZZ;)=*X{da3JzNMq3clf0>6O_6z$!a>-<fewtO%X2Mk!;+m}R<GWAU)u^mRS9^+CVB72?MnF@aF-eLgEzagN$M5VhM?XxkxzHFRK-JmixpPNNIGRT+Z3+(WM=B~7P2o}>(^w8j}kw@~Q*n-@1Ad%?b1tHur0Yg0<M*ZbKF%>av5&^)rZz=YkiwU658=CNK6`k|Yrf%{4TBh3x-FUMj81xPO$*PCBMB75Cj#f;>=wef#dd^<cC-mx2JX7DyQ&l$#=lZ+8<S^oXuU7MRki;e(Vi!WuAdXi#&#V1hT68LFq&jCI41txtuOdeDOL$~1kULU{-0%IGQJgyAs9klVzEoB<$qC9;)6O^6~P!0-xDs`r!j(_s~stA?0ueoTRG44?i<=n}O;V=s+uU@1TWf+A8;|d9U-|3K6o@d?I0W%H>ApapJ*Bm}b$gr7gTw>gg%0X6LQd=8U{jhMegCFtMUO}$Vc%xdKR0!<N?b;#3&?U93_6jh?@wJ!xJN7{2_SUN}B8(`9B!e>+QTyMh2lfOgM-E*I$jErROOf}=C8&r*$Q@a=Yp@rEx0O(U<W3kelfmNltWK20=yRiQ-J<EFf3UG(2gHphu-@&SeY!Vvsv!df9UN|rT11)jdJMpIMKCQ^594AdBe|`?COtd;m*!pg4iv<wUs1`%zFp)(+U8Jm*;VTXO;XZ?Mt0DL3KCy{t$X)Zy-T>NAD(EUMnP~EsIa=myDAtrg|a?mOu`H|-qZ!%|4~$oi@ko;6`6>^oP+@A?IPc7;<^T)8af+da~Je(i`&xfYUe4=$hTs6X~dttezlJ&w+p9RX5);+xJ7!BGtb!mL~PQNA3M`nq?9eOR+#)pSmk15i&X9&Ej&UlLLLy;o6DjRwQNw`uN($F57|5l;o#zOv6<-i0nu_JbVEVkY3FG^PR(%VA+0ygO@~Ji?T@1_wGR#akZc)NSE2GF=jM~FVgX8SMlm$qx2Ys<ha#pjZ|)IfBD6gUTZ}G8=HoINZiVKOy%eM?=>sKR65+S5Ec{D#PuUf8ss#Dz)+!wq!dPqu-sCsCv98rZ=QWz&G2tL`_NzotX-k=!1i4TWm^!j2&c~V;k-wI!KeIPbskDGQ+8G;piT8xUBx>|{4y7)DJ5XWM#~oo8QFe1yP)J-vN)96F)5)zfDc?St_=47?Wa=)H$yC5=9q+20mG@18O(H@Zyarnyh=C;|@Mu+5>&~8jWFbsdy-X&NGNinu+Bf!+B;;%A`{Ze>UMWlJf|pduev(6*8~LVBul5}O8%r67;a@y?tOfpmm{h1M2lHkk;>d#4Q*&z1tZwPLCaL*6#NE%~EP4)e(8z!;pA2rYmL!TuFe$%34{042uam;1Woe>rYmE@%=*!zj6H-|}L}f?kI5ZHmU^l^{Pr}BDc^VKuzU>#cgdyLGKGzkS0BG&<6nfCMU_H*C_U=5?GAX*X5&)(H%aE|<*_rPmlhiobei#pobD*^1{l0&9mG}``mdF){{LV$dGgG-GZMPkSPuw(Nl5u*$A=W}!xG9J#s^-PxSn)cPvjuN8Vz>DU2K7+5^ZIZ@n701w!eQ!YJNeu>a3M$aRD?y-b9n^2*_IW*XnpmJra=NKDd4&!mR=YvCy>f{U-4l>5-DF5N^bD2kQ>pef7k%Lk9<waWYl4T$olY`KDr6@Q3`cRo$Rpzc_B9+I8o_T@6d?TCJ+sEKIDw=6^pA`4)g6cSJ_bVS}n1PR*8nwIW?{&OJOxgL<LqI36XAClja*%joL$AiK1?X%SbLDH#VRj?({h4LmsW(jaulyu7kLg#p=nbsPF}Bn8UC+TmPnAKPU8c=Tsg~+X3}NY&X7u;s{is0Fx0SE6$bSxC@|ygxkwjJs*I+^Yx2hCUrASDcx=y5Ujz3FZ)0Vw)`f(k7Az8q-8V3J^eiH(K10m#PIC_%?X=9H5<3iPx8m@nLg1nK`sxYgwTIa#{CPJ4Tjj71ClPI094ww<SKoaKJlh${Tpyr@um*L!)YTb>-5$7w}z<ta+hOj9o8JTy4+P1Eh-B$J8;4w?yxC3JTZq?^M$vFdK4tj(l;+vH)&?5P><V>jE;e>4yc7ab^#|VPrXl0ih?f)qB!NYc-S5Xa4KL-3@+i^04aHIZ+U1tS$C8ia)K}<@8d~t#tL%=5qyR<U<Wq~h;yU^)Ya9>mA|INk-<%P1<JFBGR===8D0fMsAKD{?1|y7(shf%px3gu0pk@@rms|*Cs6{r5#Wa}9h;oC$@tPU{>>2msUk6X1RD_CnuoZu3h!>bm8ME0m<F~#>9sQcc+Y|`+i~3$y4N+)T>IEm`;U9|8#K5Tn;R-jRSHsyyCiI)KIefk<|c16ZijctZSr!zf>d65KxDM-!?JZWKzWSUr<?%>cimmrq4IwHSgf#Ea*DDsY;Rcp=7ODT!F~v`_Pi7o*!PI*F214N&hC$FhZK-qD|HLgA5i{{|BhNBWgg&9boN{hWpSmg;){&g+5~x`?1-nOX6|V`)?wts?x}4k=sXjS+N@%buaDa%nRwxQ&ylS$k}tx*R;Uw247hOJV*hNJ%UcB4gdZ(qQRM>NVc7D=a!_F7-eq-`j=09`n`2f#Sc)iyXe^PnaXt_YhouJo$3nQSoYyxi#Ykw0rmWeM^v7O%ovtBPq~&(6GHgvYJ<IV`WQCe32_~sSVJIV4g14`2D7^Uev{$QxSGD+c5CvAJhN7)laa)eCQPr($(C|s4sVP8$;iP3`he|!9rCVkoyw^f|ilDk`M%UbTs-No>y_vD*gI<f$wK;Dz?f4&sDu_3w3xVs>r=Ehee;$gbPjtLw`5^jHQBtxajceSG)tb7%ukJx8P&$#mm8JW(snIqy<Fke^Fw98q8pU}#v}EC>lo<REMpSn9V#xtGAd9)hS372>%sBD&qa0x3B(lxhKR)VbpTI{SmyOe^Wo-D>Q$lWpT`Y+~9lrbs`KoV;=kJDM36L3~Fj7Jye*ZH&I+QBv(Q&V)sPAs1Xj=6f%h_xH$05?BLL^wdtLJ3GbX;bVWG^K*(^0a`=pf&HY(h}snN3&K$PrjM(&e+<grPv{j#gAgOj$JoOp40YVBLLemsg;Ur@tz>oOB%AG%T`t<u#TwB!6PIG<~P}q?7X-4Keox&ABg*Ae@U0Uscz_#s*2(EZ<^g?P{3K#}dF@dRUVv7zZmUT3`qep}~|Eqn8b#vQ3W04jsUklt;?2n*B6|wvF5+&w8lV+|Hukm5zwrjK_~@+l($ZGqkIQ#<$J+!W1kKX^^IMn#YWci`=fUaKE(Sv!#oWBnNbVNT!7YG<jxg1VKla1T#xONew)b=$%!Wsfll4+F+HdMcYbERj})FJR)Xie58E1s+l9)<?q|woWsGQjVa$DWNJlfMvcH`QZ!YdG!ItUsAZqhj%y|%&Y>v38ntLnATbjf)b_^0H-j{NMa~_c_H!GY(mO^SmTV2~z8Y|OE-(`!HEUu50aTdoel}Bs;H{6Hl*4z4MV#9PmSbg5!Lo;0E3>we8rY%cixW<HSBUO$ly8~`lTCq|?BeIgIuaGSV2Vmd6`SxeW08wLt%LB?_!@d*9(2u1hxQSDUiJMhmWZOX0&J4m8_ciZBkWeJ$ukFI(py|HiQgDGRjjF+2??n!KdpRFf0EqOeWB<bQ5ruTknY0@QR~5q;0=foKwl3ed_)*B$(62&t)lvrh49oiItw@){b$ROAYjS$nrc=KTb)@b5DDd(CMfX+-bmJ-16~+uUg=!pGvUTuPf%SV(I@%#Ee6<$D{mJcv7NWrWeHR6QF@)|>O=rel-=weOi@rb>KXBHc=qa!F0!da=@OveR7Hm**gZRyUNmv$LzL(tP{n3g>u9MJQn^}9r;e5>j`(kdRm7>VUBGV*ZD|s{D;ZBmQaq*W6IPM3GI}M+Ml!d?NHeWQUtPn9@_y5u98mbxr^`aNb1@z2(qBYEKps+Uz!bYW*B){aBEt<R?m)C4?{bxgKn-Vb=`U=8P&^E$WL||~4$`OH%m`Qdl4ph%iNiUmb;rE7Sve10IDXWEmVCg4R|7tE^~O)g!&7`{{5O|?tlP={CP_kb=kEGn{6Mz)IQvICOBkk8kwtq9385-+e)QK?vWo+qLxs7A@$!s>5t)eJhHSM(uI-jJ(wI3KJYY92q{qs9wCn`UFhG_dWNtYqj30nNJLHfT2oVV!K(DWP>p$D7y0J9Be$C8>AUe0rF}1R*%fk)SW1i6CAhj}N>V3AJ5Tn5l?)M%xN1y(O9jFI<BuaSa^x$_zw9>SX$o~B*=q3`v6CD$&lcG%c?=f+y@oB@47l)VtYLcWNAmA`<?QRvE8b86W)Z^Bu*{TANnK?HIHB-a!(#XkB!uo%qb_52lGVlWz+&bLWy?Q~KA<xN|afgDl>^y`@UhpPUH=@a+SUpC`LwscWP)GJI$(=F6MFly?rx??Z`V~;`_eXAvlG;Y213F$%$S!pfw`AW|<X_or6Q6>=NKK~>Z;B0Vm|<ksN6^>NM!`u||FIGL&i1_Ecb&_Q0^+H97h;Z+jk|ND)k^WDs8dV*I|7OxNC(Ang$nOp-l!G;1#~5{h<_Ky@pM&JfgQLcfHi1j>hLy{5<aFGlKmT-xPEXtSZ6^iQq|olkGhhK{B|lg&@QYb*)Wpp7FCpF_j#Q?evlU2L(aD>aXFKQm<UCERL&Mv+KoBjl2EA8#l5fts^Gje;^uydi{j8c4t;6$+ub)@z$SHto=>JjF&q^u0Je#o{meM=nX;fQ&e!RcwUQ9{X;UO^ptWY?g&a5`t(k~y%*{tYDns(p8`;(=9#$1bFm=4N{MBVIm1+nYL!9RIzb8lvJ&FF5Hz18*7#%|#CV%+s`i}I&+57H5@aA|yyja=`g;YX}A*9|>i>+Xg5e%owb+^5)Jw80-9M~20*7xx|H{1ZYy<x*458XGhzzyM@UF}3m?bVs0<b?tMEnM8iKnRSu{yXB^35i{f*=)YbBSzZR7uLfaBG|r^6J1?)W6!+zpp*$!-pRP8$-tDn=&+Yw))mzemq1))mdzuQ_Tj7e=g4SDfGlXp0K2u0r;VW_9}}kZ5hP2JS%Ft9q^(eE`&Fli7{w01QP@FgFvMd=)jLs&t1uPI3S$0IUPm~N6}dcVBW9x+BONg`?Z|1N-1CL9)awsCnZ)MAkPNwy+KLJ@4`*6*Z!ke%_eq1&OXhQm)Zhw$IlQG#Fb*FyB}d9FkWL9+iJ}WM>mtdwm(V|yB=!cis0f-pHof5817i)J1Z}S^sF1N%=YCFO=Zwlv;20f&Fc|)fxNR**tri-;*(fjx9QMlptG}#X9SeiPP|B<l17Dn%Hl(%@+~mMC2Fl~=0yzb$u6Kt2*v2HLEh?-XZe-nZ7X}RYD+uOe4+u5*SFRUT$oEOX<d~3Bx8Eelh!JWSHO3)HSdFl#&xOGP%!_d+S|(7|J=s>9rW}O+4@T8M<aGj+Kzn^m#AvQxcJnM|FBdwjkL5a*#F_@hhn+_G;UumWCHbYjd<zh(T@m)}9`Q$e?dfv=&xy%vax0U1RHkZC)%s*}9pzjWLQbCRGe<fS?rV>MImA{36t2~0_)yRzw~ciQI+ywv-Pa1(xsVDPBt_=H)}PcQnohgOkqfm+VY%iezf4>8(1yw3W^h8EzU>GD6xq0M0;H2i`xRQ@39<pri^BA0dKz)XcMyGywnKtPliF;<dXrCrh!*`Ypl8S!vTo?QeLii2KJZV-GLA92+^V7I%YL6=HhMwODnzPY&{hX19rnMFAS1=ZWn`hVzr7GaBxZLU_UeccHl&_@V`n?HNgKdcW{vxEHCnM7{-a+GR=jAgzBdYKNw#b~_AItzPr#bYjRM%v^W7}Ib-SQ}wxy-yCVXEJYdTNf4geDp)9t&LRELnr`PzDiF}8OvxqbnzZyQ2nhTLDD6ccMjzz%K&!3AuL{i5DD-TG#rq%m8+=*(`0#GXtUQ+UX_e0Q)eTEA(8TNyf0)~jp2tIV)*rPx2nTSWi{?m)$NBjAkR%{jmxsPD8$u<;3FSOx{Jq%e++XKbeN&Y3YM6M3uFK|4RMX{P2E?2t&TJ#h6QRjJ?(l!heHNu0ZYNxj1G&3uTro&oLvF$&lMDj1x}pU%l&)~f(xD_*<9Q7>VyM>&umHpQ&u4iqAJOUTYeSukc5cNEA|nip?a@(>>c7j8TsFj%9onD9t*W_Z>EMR=vTBf;4$q_WCFrYqZ{UZ7P^o$(>UkA<B+bR)`0xd1^(%mNu9?w>QEM_LC#5_B~|Myvmwi^UHGhgd|Yh@_ibPkmZ|d@KoFURyIw6Y9{<;G)kD`KnTT@GX^dC=4Q3cb`0{*>Dh|dU11VS;?Ddoic&j8crxe)ZBZ0U@CJ=hNT4~p{1f^M*Gc4Y_?XfZcovh3@yyoB<(=2G1EWXAud<{zw2ndUaBMrt1~hqT2G<j0titXLq(?QJn(dn`ky<OF=)1`T9(j*;~{ed_Cac{FIxICTMXP6k}0Q4yFjDWYI7NZ)x{ZAwJKQvD9&zGgN#9F=^>QfOwhm^n9pWb<gW?77npZ;c*$bG8m63xvnDJeJFa<{+Jy%UE}F>N$NLFN*+zj!hqA`~9PTj(jEG1;eP6^%lzGtTb#$LZC^&`O7As^SfLocGM^I6Nku)%);x(9>&mg)62;G{-YH4BYSNx<jIAHjETIPxdOGHP;y<k-;;gD8~T)PWLG;3n94pfZ`UpmLQvUzC6evUGi@2Z3Tgjc8n(8EP=ob)x4rKFhq=YgRjN#5}9@3yvggS)T6=6N-y0?Vk8)MW}>8bxFzHt27ZAvfstavmPPfl3=`DEL&8s}*+>d;4#&=r;>`+{kdlf<M|Y(SYN-A=ntbSwh1Hd;dgl0r(wUAk3rfcdDE+BmBx2UgaPpk9+{ADZSU8c^HMB3+EhLDy@jhW2-%Gt%*!@Y42-9#+lhtR8Y%+Vc6#4phy)%G^MdbBj<y0zzIW#RvUIT_GVx?Vz6STWegD1*9jA(Ay-pw9wO1?thW0gI#Plj90{pgI695<AVS}pG@`%(94Vb??9a%QOFF5!21*(H;T03h7`Bp#tHsBS$Q}@S2^NpbhS*pERtUL{s7on9;eJA7KW4SULs3X%Y#o8`G5JFwr|)$C_#2s%*wjPVdJ`Vj+Oq?KjvOlnjOhQ1f*xewan9{U^7sy5$FML^_t)m+A)zmI6cfX((MVN9rc@7@e^itaQ)6#z)0Biqm;p@s3yBPY50TM8#4I8Hp@G2}kvW5#1MTICl;ICNa&z$-{~OET0txcOBcp(xv@xC$?1W#<5_d!UA!FdqVnSTCfuJ=MaD@3vS7L@CF%NjK-8wf_z7qkA#7)HJ>^$n=w@@gOaE8b^jvYWbwheq!RFt?`yN+_C3O9}LeH7dOEDi|)x<C{m%82GGtNXl4ssrIFgeH|uKRIrV#1c8XNA$a;|Een%oN#vBbT^=MnJQpOVA+Nw+1B1bNf1P43~)Tkzf~a_soU3~s4s=#8Z@yQQZ#p-1-iqC1mFXH?6?#~FO9}C+gmbUh6?6yfZ1LCIwaHHkK#&QL7Wu4Ev_%TCG(f;{SBth9ORCjsymHSQFqHr*Td{Pz=!Z=r{uEOaFR<{6wu^{J`?6FH&hGrL(O*idCBk1Zb-lN-^U@!t%O`(&1x{SZ=*imVDD|jvp4eB{H;SRkeXJddLz{uF6j3_Do~}aj_WeH=rU_$_%l&7(%6@IzZ$VJb=|;djw_obhhj`k*XgL*3>(fZx3oQu8v8@CBPmke;ZURGGfXu#6vQ3jx>QIPe}_uP?7DKn^rFe$%z@qpG36}96q2Zq==5vfOP6K{f?tfC3@gBtMe!iu4y!1{A4OSGM$Hr|Y9A35*zw)c$KR(6tyB_q;U0mE2b+{~x4s8w!2KeTylwcg$!t6x%|22zP3vpZcSJ~r6U<%3MaLf;>FYXA*H<*84<>l#IgPxeH26nv`9rc96Z64Yqv#p9+oSAl$JXhk&zj>bMi<jGLl?yR#hBR2QU#}05FJZlyHkPM1j0aNmIW&Y?|{yAk6EN4<jxnsOf2<gOT8m7k*xX848;<DD+K$%z6i5YmJtSLw<d|AJN**Uh#KqXF-QS~*!oV0BGJ(!OM9X;WZwPZ`!2~*4dE6_LR82Rt-zwKJ_Qy%<;=g7|B3ySBl3$zq5`CG515VgcOjL4bX+I<jiSprCxc$2#_ldBwr+Y@7o_OLm8undkfzZj$eF@|klH`TY*@E+)exd<jq~CnQG)=D`0*6E0_`YcC3?+N_VFE3AA`m5l6)p!aWf2xXD$w`ss&Qu<D;!r3OSU?L*9~s5Fm>kG-)p<%*+oKum0JdPun2bkj3$&U^=oSAckn;MQ8=n@P5Pvsg25F-SYpPa=@IV?Uf$X)tRsQ%cqdPG*yA`r@8;!WDv5nkv>)YD0*F|5OT#`mU4Qg$8;Oa<vzO!U`C`ox^>LeJXj%{6RtRG5`^~)MBRgh`c&wu*gg&#_#@$_0jD-Hw(AHmdd8oZ&VZCnCtwtHITR9Yh|e-~q2uE0?x#o;tA9V%Gvw?x0-<E86vu1H8_x5=^*g$q+g)C-e}Z>z*qOkuYA_TAD*qrJbQ)tE0nVy?$<Ww;ke$*C4oSah8@}3<%oepO$#PXfjMk#`M*ErkLb4DD*Q*g5K)uB*5z!?54Yb(1;M0Bj+Y;d+$eeV&vSn{TK~}ZWxbO+2Pcc#lu_eXf1bcZhH>2CvEk||}F2EkF=dJ*Mt<p~uADs9l&2K5mAiiG4D#az4Mw)#t@4>|d54ew>+tg#tAZ^T(jBaK^H7U3<!r5c<2bmwV7Vk6YMj3>>$R9F`wJ1!+)bnjRt2az8J?S)gd!BK_An_b6RHR4McB#IHO5BSoPsTP<!SPDazr3-J?M7(>s2`;ro!)?Rh}o_bU$Dng_fyzFDTD99!E~2A(Q+(vTDtM<cHuw+q-Xt9M9Q*1=?GsulUYv8dV77uY%-AgaJf7n=peaklqu!MH9v>{86eo?F>a7+G6+oPDYx<p?MNUC^9w%E05P)v&k`-DGetTJCj}x8xV6H@0;QA9#(RQ*4h!mkoQB?-w9Dfg2x1ET#E<5(NeJWs9UI_CZ`fJ`Zr8*;IRK$lpfE7E@cc}pq?H0YM`JL(?vncyHv?8mW~wOB>5x8ndXVyOv(yvPcQ7beYodXPh5VT=przq7zbJN{&fK7T5&Dajz(fM!#7HPTpXG+bzL6~i#gxkaC^`Pb8z&95Ip}goT%fd7YV+?XN`x5n%Aa#ZK8q%2cs|Lmn9q)Zqgaf2fs_{%x9UP!T|e7aVdAY{*Yv4g^#-XhX74%9+X!63TnAt8GN*nY6-cLN!z)45{NNRa-CZHG!1Tpz_xIZUOCz<ekYqBhA;IGt)=8qF^{kjV(7u^M1-U)2$?_dPnY;;-Wn+&Fa81da=#B0D0tsvG?UtYjl_?ldqkZOv$8{qTqqAYgQ+=F*kcyw=P3Y9AGbC}`5d`6c1Lhr^704s%BL!98|7Xf*gd-Zzj6`7YePKZPVjOv{&Ke$YNB<o62#hm2GiBlLB}`Z*)T1^>3aQ5#&v(82RZ^(2iG6plLdoINSe1p>GC6bV8eVBaB-;P{-~?^ElZ(5L92{A3Y7~(reL;cvB%ZXOvw(_Tr(C4xPgF}u1s`V4vSyOxbW(c~3xiRtYU(~-LdG_$=3-}iEM$=iOIcdvTXSaI{18nJ0rIqu8ThZ!*NPd-f}SMhX03pc)S7_J;eZ_<(vl3COMUqWdBN{p$;ghvh#`&ypPnu~06KG+!3+e5#hX@`aO6YbBC2~o?1e#s%csX4Gv}erRTbbMqNt&LHz*4HLbYO|uwlrEMS9^P$q!o^K|!X{*B6gGKGx25Si{HcR7jQ|2a$rs9EguY^Ed)a%t*}Gh5(FAPjIs_@+s~P_qWbo7&#$Bh;4jp=hW6waZaaIzDDIjE&7@vJP3}RgsqC3{5QauG9MfFwn-g?>=j>g?0CJaF`e#Sq{aQ*Kq7{#YkKSr3g$I@&;u|NxMWkscQX6PySoqWM-g71prGj5JV)acsi3;~u#%{5FyL%zw4r2_@g_;6)UozZ#Tw1S6p8QOa-H^5mnxJGsd@~{GtwJj7cxIiGAGE3R-y)VCBtaU`dO(8RDGLl+bxNn3O?Wr+A(yo7-xEfMyofOt#_4$mgZjIkxo14VV)O*!fR=f0}kaWW3u00DxHxFJtOhEAfsL);44aA_Do;P8dA#EHQ#TZ7$$NG8I0lWn++c55elmq&V_vaR#6;UhHn75(4^I@SMNOiu!S^PACGjz{NDvEmd76KJALve<{Ay5`~!tpwDs^-(iR>@y}3gja41VUW*otNr=jhAj>WyFsI4!S%i<AQiGMV-nhs+fnP4jTQgT}lzX2q<cst>II^VnrY|T+f4_QmsNSKJn2Sg5sL{%r_;|^MP_7^BcK-a$2{SA+Yda(Y8jg?f!TT!RDxT;|hVzhpv^P7acgj56W-&Z^B1I(n0ggN?#iR8%LkRc-r4KNlLw2gz22}{H)4>`$A*u}O89NmK%j#+0%kJ_ai7bB$2A&Y^5>%Z&quOvT7kThG*YbK?=Hkg==;e7Bz+*^dQq6Dk9(E|U^$1!JJO_B02jM_Rb8xr5imiK=BitSP@hn0&=#07RBV1c7BoLf5~-87Vd&Uiz51Wp+!pi4o%i^a@u+fFzd9H@=8@W_5Y{l#<)D4V3*?-5bOntg9Vd;LjFD?#Xib6T|B0gD$5HxZhVET69Y29w&8yk9@3xhVzck2@QDNCE0oB{24FvMny)B53zLK|+9z1q*6Mfvw~~JF!VEe>ieA;Sz5=$`7-LH2R!rR#r@`#KUlN#WP9AqvMe-D={V$CM#C*x?Pb`<7Fib!~JDtsN`5gu%(7J076<;)DHTCof32Pvh3VP%ZSICGscEp#0*&hEAsXx@LdC3DM>IAu1oUI6_bliboJu^dfP__xiTIAQov@g{smf>z#!<FlK?`*vbmRZ&CRoXb&N1uxm3dqYCmY@x`88Jg=@Yg?CDJOPRG$9*{F%EC$IOj6^FA7>s3+wWZWF$v8_TBSptY;JzcriJZW~+726tF>GxBD@OcbGv0;AGWo#-cVtb3&9|{}<G4wg7aC(M27kETDt+@WNsr#T-9GHw3-J!>b6lFs502D5QzLXcnCx|~-5L8&tD$97MC5f|#Vdlw#K%`J@!=?>u#EBwvsI_3?2#K-cBO^W6Y4_PPz@RlAtI6TYj8K;^6l+NH9t=-#lE~6J6=Xbg8qljxyhf={_Ykb&YQqH%&E&smdQDO<Pl>j?RB~4YBVvs#S$Stk?Qb&ZET~0AmGL7bykIl(9S!t-_1wT(^9)T4L`zWoeVAiWnwQvm&X_MPS)~AJ;95yt6j)w7Q>vt52G{ddMCMAeH8kNq)9|QK9;;)ilHKF;+k2Q=RLmLqa-k6WYST-$nynsAW&J*!!Z5Z478{DRzTU-LZgIIoD%!scY*nl0++`&-Vrl>-ZG;g~gSyy~a%Jm?#?hv}mY{)}%)?+#9OUXh(A76=+fq1@T+}JLv<RakK&D7S!Bm==W1a{1U27#L`>{kU1+rwf9!toYu9(h@r)K`6X;!zf$DlUN1y3EM2pAu!YU#w*b4uvfv+~+?^2AHXUi_pOaJeYa$$J5Fo%w2GWq1!!!{meQ_fqowCW=r9C@lrMe3Wl!iE+?fa2D#8Q$!vls#W8faTr&}8jI_uomoYRD^)8YuA~f87F?abz;y=!uAd(f<R8m|vDsSXJ|MZ|z%zd-g(pIBHBTNQE?9)wgT7zvGPeh)(5xHHkKOwp0CYrfy0$4P4!~~Y!6|J>ksK4O^z71D*eB#EZJGUwhf%ZtCNZ;Uob@8Rl8S7R5eF~YnpB8)u$Ku6exzjidw`w#_}v21n>d;Iiqpw(f{v62$yg6mS&NV!pNk)-b^<cCAvGIM;8jpf;Adq~fL}5S(^4aCEK4v8?BDHQD#mCzDm$VuWlTYW4ZcvjLxhS~8}dSYTgi@hTfEbc1;vLAFeE;|CIWsT%hABKz2NitW%tTv`ncFRu~>q*`KpwuN?!z!6fk7_&lyAK@{;~JN<6A~wkPYl?yynis%2%S+k6q^n{L`W7w?;iwN=5e`~G`r1P-5&A-#Mev6wH~N`x-YWHe;xPHqz*4pF-V7@Q*H>+aC?3w1OFzr8E@6IMr@AJGj|(;xCSl#D0cU}tESG|eP8h5neeFdBEyiGngrf*>cR9d@L+uUDcJ&O}FC)YEXA(z-e8?mXGvh%>x5IBNQgipW&@;Gmn@Gb=R)pa!>8K);(x-6kP#4B%Q#n^^Sfm?+3Jp_#LXhwH*jNnB1%7%f``37c*}BrciNg+B?NZ_IP_z`^KE1EqDmEs2aAVhP$Pb4UWrtBHMtQ%TgJ9#%tiI36v6$vX!F(-pj_?av@&6mJ-uDycq&jJBS%*Dv9->JW60N1Xuea}9;8^-D@-+iY0(%`(exbdfS4X5yfUI20Y`VDv%T37OT8@nB~58pQHk9f*M5&To)!;R*LZZ?fVG*#-yfmuJ7fd4}e@?jolTG)c3M493&9@82kTgY*n`TZB}i32HlP`n2-fZ|kbU7`?;A^lUJ;J6)>}6^;6yNg8VV{%)NLvCoN+_Wke#d8Y$xMmMEeRpaA2cKo3|^UR{EE;pZW=$5?82Fm13LpBORdaT>KZ(R?-5V*H`s|DPc^^7}KfS`gLqn5mptL=^rfMD-|Yi&XfTLuEX3`%?iYs6|kNOexJba&z#5~IMCb8aLz$nbo$X3XOdGUP2!3J!lf`Hnu%#e`LK@#sZlTWk73pmt3@L7gqi$&*O2xOhw$#5dkG2USwQSS8l-Iuv_rV!Y(*=j7Kae0uvo9AyZ1+DYO>$x#WRXN)3VS4X0A!#|Eb%lbu0qkix~iec4KElT+ECmc$Gw$H+_%Tciq;i<X9%n;_axb&&bmS2j+WSikcd4YeLYBgIp)+BN$izlb;>LP4JNrrl#`2d?|Fyl{rtBfZcDok;SszD)NrjI=e(bs%&ES=b%)9g6fUP5#yxbizhDfg(gaE0WT&GZ`?m(;7FwerJ!9iqfs1V+ZV4`uPbY@Ob3_^yoftMldxYa^Fyk#BImwX8#rneClS8*f@3sIAu*_(+oTs}6D4uieUVaUz#O)2{pZpe{p>-8n$U*4yrrT__MRtCB8QZQ1y<(KU-v$<z;u^t;gxLcBfpxybk%qRkHL9s)r0Y-IQkkw@)~l{lx12=z8FL(}~@fQ~5mF1H=_rCDW?&#j82m?PzhGt=TV32ugwoq#DIV|P`y<!9||c|`LO`{3EvVo;$~Re$epjmKHXiCf#~1O2PJr={tsXiAQTJ11AZnbTp5Y>)-57Q!hUo_67j-QxEt5e#D~#Xv7WEHY)?Xm;IPy#_n;$qY|*0Z87+O$f*IF<w1^Eo}P!0JjwlS%)e1HgQcbxd79DCVSv)`Z)KH0ehh_QDJXsQ+zLRM53>)nC^CpRQJNzax<JF15+B!p^uO<sOJJdN5N~M>1^>u_Q%i!Ph8ZpY^;zb+O212y0!pPfRRB1d?8ph{_@?dbky1-7>F*%-5x^9V#!%k>79s$9eCXJ2Q`pbS|D$rd-xC6gF5etg`FKdKL?n$>val~k6sReFb+=1;ihWvg@iQ-iUoW+^*ImlGCgS(xI}=I7PX^<$n6jAI<nn3x@5CA>=*&In}VpeX5a!v40E8uYjfm^F=tn{^fp}XpZKizOMwAeV!INEL>nNEqEc;?Hq{>(FOa;U@lC6(DK_ede>5`F_-Ven>3C-Ib2bevH4sx@BRm(Uap8B{M~q@mC*b7|Mzhz{k{P~?5P4d%Qr}I!HXN)%b>dYl#6mTzlEGCGrGeA57kblGK^=IJ9P=0<9N7!G7fT{W(Q?B@Z@BY8qtd#U?h3yD90WH{#8YVIK7`}>9J1fmo`*?b#_XzOOy|H1=~?4Iq2D_(^p9N?P(4#ZWwK70^#$y~Lh%Gr7CxVbLcQa_VZS)k(E9bLq4gs*e3!#q2H4sJa7)&~Q8QZyqgSI*!_h}|%NS$2@7%D=Hh?rFcq`?e$T=T9`X{qC`t^TsE9Hs4kDT|f3BZSEodpHeN;wm`{g`Yo3^&Yt?>0!f4VWB-u|R%ln#;w)80&*7f?$%bu{It#c&Uv>1c$TImQwo=9M(==5%k=yOX%P2(ooGSPy}|p!E|AJ(PMI+uF`nT&8Qec4VjMEY`N3%wE|%*BG`^~csjXmY<U<Ni;(O6I%s0PCS`@pk!(UUdA}$!Q890$te#j!Y&T@{pAox?hS?+XFc3=U-&3bvYpQQ>=bs-G$3po<>^T2_4)L`FcC*%T#i08Sxq3y6ikTh{)a81i3oZ${hF+#2G=YD%*C?o&#%y6uy)WlAabS6z3%0E29c-q-#n}lJ)OO~2F;fsd`O<sJsRf5$fkWw+s0*Gj=2l7hLS+<op#k&TmQ(m0N&KdXe#EZn1O5;x*K-`n$kxQbJ+jmOEhTpklVt#(b*}4K_Vco!Kp(sc=t~?XSZY~6TF)Ohh!GDpg3W;_BEZq5&-9e${%VmLAQWDz4>6*-DH^MB$m4Ue(mqutz&X+d`3`ogM&kSkUN+{Zc*S+k3t-TVk7`9&DOaczy^*j;&>{-eiUO`#XH+Y;K(1^isI+UhL7i@p?XTe{!y6)aHu0zW%8Tf!J7Mb}JzndoHG)(0YKb#P_PvzExfW(Lq3X*T?DV7}A0Q^XAjM31r+=(J4k0zfz0Q@>%zt_|!E5xFrcpLy#vb!WY5`W!cQqdg8D#=9Z+L>v11m|BT<CjI1=pl}m;g2$;q%0}7YQ3lol1=m6N9`7FX2RUBV(l#H=zMBig0C9A_lLCfcd$O@D!6D-)<JE%6!T-2gq>pH{X(RnyY2MzJKOGSTobjkrnL7&mzUJ$1A!9ztAsf<!W=y$w|n+tCxfw<1jk(>w`|%#-_(4qBgwN7BBTjVuuaAxWtrO6a;rdPd?$YN<M29GpQ}|*Z5D8tyc;SDja-Yl$?Z~Onee>mx+hVuKzgZml-St;{&@yfy+=1q7NK(C9jL<lm)FNyf@swQ;PCSNL`cFxyM7V@A`kgzc3HO{L1+*=(1A*j;o4<=k2yr0ZZr+qjz%JalDx{B;Dq7FxCluqDVhjIpIvPKoD=>!2c1!#UO&Pj2v)*!-J_W1e$*KeBf1u-NTkc?oIre%CKbMsRrxm2FfVF8;FQ(`$uT$#=7-McLksXG}8=`_WjrDcwMsvLMVoG^korbk4Kher@k!O9zm2bFGAeqZZ?cv-xY<n)%pRS)P$Nck731eVpIFXWPz7G-AaLcEjF*OD5O!EJ{V8<x)_cZ`Ai6IS^eOGav!$xgzR7;b-p#Xb-Fnitn&5`IS7y*xI0=kB%K&82*m&E140!0sUSLbveRN3+jm0*02OY#qUdS}0GG8ubl#R5jqDWyC~XW;de8g!s;5S;=ZKWZivK^#KLJYJoGN(>4C%_IPn}kj3hcIvM2#^eQPat|QRurQj9msIvqf1ppv#_`uhzmKjndORzS3T*)42@uqJseXWmq7qGY)+6_X}Y<_A{_c36J2WnV3!Rio`7+${|cOFwQtU;#UbO3Ze=!z#yQS&Ilf3kPV~glwRyO0_We51{u9AhznmL!?^9Fr4>D!dZA9vO=p;!XOwr2lM@00tJ1CB!k>KGh?OnhQkBs!<w_Ma=gvhUQ(FQ)B%LOyiv7+~|4Q;vljxD{AMI|jxeKq$js|9`;jq7cJ?10wLE92uy25_DA?9B<xVUTc-Rs~;pO&lq2W3r79FGi$nnwy_8h0465-xned0oHgOb(p&6-n;ay?zU(eLFZ>%y4cBx;3clTh_KY27gNcs>Z3ob>Bf7GXQAon=CVBY;h-TQ1qf(EZrLiDw@bS_NIY1GQM-WBU*(;XObHeN=-YSMQua0fnnEe$tIioI7<W!vRuhhX{of3)~ZG0v1H>!0(J1ji#JyH@i|Y8pNR2tm(B^LCrXSH`YGfbB2NMB+%&%PzdqK)$^01muoFvv?yW1b5rK8FL%*;_#P#h;cNAyX?R@0mScx1{_-m<=<TOCY0Ot1;ArgJE1vL;%=BE9NuOim-rxJ^t^F27bqrIZ7f>#l5>rd73MKPiAn#=Wyx;Cduhojw>d!^{u`0%7l?p*YeRjmss1}N-AlC3BxL1{MG&U34)G*Sc&%jvf%c^8jbcHu~YNf!;~M~cSl%mdAR9jg8rp#Z9>dVq5!Y`uvp%#cn3b8~A8&*G_Wu(s83xGn}PlLRihFrPv}%9MD&wgnE~9=xsk>a@2eKO?a0gXz9#?0CGqxAbk;y@pY06;1T0ss<AQqd*qf3WdYwDTl-7!NNlRGs`N?M8<Zoku!`Zu;1g(NHO|I&iaS5Uuak4b9z)Ys7uJS`s^Q8Q2GA%DNud@7mTMoVn6^8LDlm2&2}+PhLyeLZ<!{6?4ba5X-US5SI?}0J;G>YfOM8{cXYMF3EyX?Nl{!Q>1-^^*5hu<Cg4PTq>r%m##t=xPa*bqP{!XyrG>o#7SXT7xqhr;g?tW;(p$;Sk%iMm6XeeJkRG{dTOXEC)$>pFO_pXrhc+W$%%rt_sIJ$4Q4`b5;xoYQ7nykksrNG%m%b&1)8^`v;d4+xlPXR%tSoK<9#o3tF~14Vd~0C<9%r%%E~%krL_fbT6s{|tj#^ZV5Yj8Fwix&yQutZ}iWm|VKG!^{=7NAaefTO`MV?20$}0|Te`AjTm7nd8@xNqNUuL@U&eRyed4|YtZGyC6{goslvLDd8@}*JQe5a(e0UfZEm7$lw!b{I0K?vC;SEFC33z5m0?r=ypRplSpEs#H{UfU8RzL-k*NB4VN$S7iWM7|YV5}fz=-WIhZ?736JPDIMN5o~mt#@q#dZp;S-U1cp%BQy<70s!WmH5&&;K$Y^!rkBYwIB(Y4<}v@J?Mu95pF)nY@w!FGN%2S>CWf=(@ylrSR;O*X-enD}t+QgwpvrzBqi-g4+yiL@lpS#^wT*-!{@YOq;~Ni^dPoccp&OM{cOszPTHicx`Wn``w7ZT8tuOgt#GNDbSn@z&GhA?YZv*97!PAN#vHIlOQPFR^r;LPmeJgGaz%TPygAE`{NN*kF3MwJ0GGQJVEnIKEy5#lSrUc7S5P-^tMTLdnQ$8l(r2JbD?c9_B++j)@35<=OURY@K3;0kyJhr=><sHeZ;KqJhoXlHbMJ%nVp+eaIm)K6ATezx1*^uc{Wg>8cB(mBK&RP#$<Df^7#5i^0wK<sBz~#-`=7TTtYgWhT13U)Z%ui!Z4(C239#bGgN%9k5@d9gN!~cr(?W2|kUhVrLN)OgY-_lBH19b`81NPixC?Ub%iG@D+m{S};0cV8Z#?^5zZLL;PU{a(&|L+>+4^zAjxx#FGUlPRBo#%<*H~wAQA=9-UFq_nC2f4#f6z5%n8;ShaA&_r^EcR`~X{?jm%(kYKMVkwM`BXfWwbo`>$`yQPgTwH&UJJAhQl-xF6vcp=>$~(?YXxud#GsAJ_Hm~*Daf)&rx3enL?S}#X!L;A?<mRmYE*_>sl+~l?Ha|XWK~7{%0E(!Upl{0$w%sDI<Y{-o6~j+lMSPavSBFANT$TxW>)mbSw7b@oCQ3Cm6;_p#1f(ehFvVzFCzd1-DHL(83~&NmW)CgfmuLZCXy0EF0dkP&;+CtcYL=By^>hdGdk<Dujo~}0XGDiB|lGusOGs!f(*Z4)IC5#;_)@I_iSaJHy5cCPPjA%hj+0T_ici5KmadguxZiv6qL||jVB}eaIz%?5e^-K;7X@)Q8uCLYSvyU$RT_hPzj)-0ahs8GoZ=@)`%A+_1e2l`haH24Jnb3Q+H`?sgtcOLQHCoyzSP*#(w$*G~<~jOGIze4?Da5O@&=z?x3U$f}_71knH2(ls`SL#U0NNt$`Ewn?%@;JQ74Syg+;9Lif2>v*CVfswT$^6Ar4dF1tCL-Mj^;As;fisk<6I+tTikR1oYO2mCCtc+$ST+7vmsw_eU*oY0w2B5i8xH>eggX2dRC0BWY4%nQ7fg@{zOW}F+evMohZSwUeUVh<JrijH3&N>Jf<N%lsCQ-^15u)fmc2FvXQE{n*?ki{3tsqaUd;QMHpstph~V<-$?w!#ptfFM(SEvKO61g`xv%1v;7)a&<jh_r4huk(tM8<E|-lg8aY0%wNxy>FmY<O6e|E7w+&F&-&Au&JR<o)rb&L*atl1!7*wF&y4FHb?y3-R(;6=pL4J+JPP}#2h>iEKo1FcOST+>&Naz+Md;q7b7mF@O85RWm#5oB%2p|7onuocM01n4*#<2KiYQ=jcnRX_V5s$j+ZjF9*?J|p#BGe{>rui8W^{RbqClqYO~_h?IS*U@(6^l1|y}ai=o&5{x$<q8p}B0!76(n!%-My?o1N#L4+{&6In*QdW^LX8CGRrp&(&uu%7Ts+EKu(A)6%pG{@6}*-7AsfwH*-Gg*K`+=5;-b8e*JAON#yjy>Bf&_b(iUNt9Zv9a->h_fd5rw{rFQG*=X3DTv??4?QU5T^Q2w3>5I9dzv?!RYwFs|Ok`iFSOgj>}fH!p{{0Vy&Y!z?>H)N{shH-*HW_7tw$gqMHl4-;yi(#<mEsCFOGv=r?>7to@36y~=JK^3EK$0a#`Ew(jIO!o0_*i|8U*Orb8;oM*f6aD!N8*CU>9^<Y^CQAOhL6l!TjW*auiY6f#V6CDq=@sATnz(q_RMm^49<nzlf!2qf57_(a7OVp@frw-9PS0gAs;)rXT8e4`yL80~r3CT7UO=6-MSmF(msMJ6sY3X5ox2;>q7wyzt?Y5aFQP;|6wJGaPpV29+tEt9b?(1I*cC^q3)bMK(I@tcfFm`YJu4GiH_W=J?iZD@_?V+}hUo%wtdid8qBT)lXMBv(e)}#yEnAz=*K9*2A>gJcV5Je>Xi`(W!5NcxFb(ZlXMsQ2_!3zYqHX`6iqJ;5ks~0`4RU>BjP#oYMdVvdXx?xV=(m@##j97*X0^VCEF-kbuH7q2sG&oPgFS$Tt-tb|INjOL9KxBgXAcPuaa2VRedj&N)$>A~dG?k2;{q>7X{EHR``;HQg9w%eJ#fsCI73coiVkB64o(O{UsUPy0hxi~}M(B-iAcb$elUig71@i5*9s+>ggSF(RR4{2Y=7!^TuhEzoB8=Yzx6WBoTL`<y)MSy@h|ZZMX|C*d&ad#d+q6H}k8mRz-T<7K0cK+oAzY-^<j7OPZQY0oS6Y;%&32FnCo?_tHgjsx9I=QIcI`*Y3pih_E=^KJW#?N<#_yZ}mOM5oCTjYTjxPW-`5j~h)95OpB3p!0*knF*bxeF3b88A38C_@FBw0z`lfi|G!|g^&=6J-YYos~q0~Fpt0?evYVh|atDy$QKNg=r>`0y~qOOuz@>*yaQKLoEbp3?$KS6F#tFkCxs+gq7-uPbfJ{hU%PRJ)IeIMhx&IjX|bf87xUjzPc?<c2->Hy)j;=8OnIs|<|pU>jDmF+nDe2q(!g>YRqVf(wg!ucDUUqooB)d=}%<(hTvAMZ)+pcpP^a<R4$4z4lu0kNmb4nt~k?-6Ej5&cH@-52wx<a$Rf8K$JNal^U-=8SDH`_F{etfKT9LNL@z3iWF5ILf{rQ^(1zE^E{2x;Z;Sg*I(QOtN9+=a&ZGM)Gq!yvLDCX@oq7t>Sxn|DcAZ`F*Y1E;+%(G`<tAH8}5XG2pgK^zy)^%c={nbC7n@W9Ysa5I48;|Rvj1KOefBmL~`5%#u=+HjvG;2bPe%sTLG70Mg}qnDwN=?U2>7Lc*05WEc(=jV+_TVq!AV643Pm)ZO#{RR=+XxNJ7;T2iak@_1E$}iG$_yXuRvh)-r%zgOBaK=qmZTGGU)&x8MjSKuyR!4QtloIRjaXVMS%N##hSfTV$&OYk!Yjo(H1FTzM@ex`@X{RJ=OZ8{_nf1t%kjkC3%{Ei$)>MsGs8f&_(r<KQ8Gd9YUfR$-(yYpOQ#?p56*9=sF-2gf%%8JMw2<;Y&0)tjJV@K`r9cq|-tTt#$aOsE|0UxH~+sWse=zN2;$Bo@o|opf1UGxs?~I(d0A;199^l26v9J%CGed40c^=#IUY?^E!ZUoQ&66pmpZ@tuKqn>-Taarq9W7}J^+i@;5JI6%&QAQ&b^*=gi!_L%D0Pl15AJwTipTq&R<ec9l_X>i6;rfIc!DT@#Tx6St7dWxqUchS)5?w&wgHM&w+*O-gal_3PI!$GJ;y?c@!xs)$dDtC#Z>@VO>fU^-GGbbUKcF-U?NTn`6(_(N__C4+PU&zm7r_kgg8FmOPh-l9@N8s_uX5ig(GA9WnswigFdrycfDgjjrpJq3<P(|<!(@cpVZS8qnvp#bv_6o%WYw@3KK@n1)p=1r>aj_pmHzIZRba<h_0!e!MA@&PqYM@u<y-IaNwCL;n#JqC(l$@N)w-N)=)`0{U5X9SVecf`49p!et%Pro#FcysLpf_H5(wj;VI%H9nG!ZzuCG|KX!LBU;J3}ba0B>RM-(=JwgOD(&DsUm`$iCQHv9&@f`VPE~mty+vcUZ3PGOQ{o!P=*l>viEKn0m8rnWUlcInn_8+hf87{IvFIgZy=6qzGf&V&}0>5)0>o3CZZlUHX)kD-+>WHR<FFG5v!$yIDql&P3g@SAd@!RH@Fv-mZZG9cei_v?(dHYrzeKqQoppzJHQl7({>yRD<SEDt_ld5mqp$3vYDJ{T!tV2wCqQC0fc4=k4cf1SF37onv`QYFOBZV#8i1EVl@g95BLBtJ}+TS_BC31d5)~+Bg>#f_-%sqE`f*hm#OIPX7A?ueM-i=P*%3I5W)25J9xAwv_y0r3=MXasqoi@G$@@Z^!!&VR@4=&$*E_$h87CRp;5h3KaJx^H?mIztt@$7htd?$Jspgbvz0k0^^~NXtkVYq5c$E3gD*k9_vrs%~z;EFwZ{v;OIh-ma3+!!@=FGIw9+X8&BcL!e>ra3RFYAzlFbd-G0iqglj$$oA3vyaul$_=HM&kDBx1a4W-wjfub$tYk;Doti}9nWuv3aKTX0xN0Bzk&dU)LaU*VltT~7qOn@|>1hoZw?N3a81dphoSmF5r_iuS!)52TC;h6W3a209!bz;$AimdEsl$WRzaw`35krIy9@-*z7t9-PStNau^%H?-z3pC_%><7lcOF)<D_42Vr?M1%_NgAszX)D?oaYR?$-p!rabxJ_T%@eYF*ugMQXBeu$Zq<71?$6TG-2oI;%<St@(OohapYPCNr|WbDBJ@vXWBzjFeXGpbfHEmgwgsZB;%&Nu3?sWoAiHiQe0eK~nk}nP2Ip=>%_5ozpO{Hb<DAq@>;T=2#J4douv8uRn<FU?_fY%Z;pg6s#2tTsbtqNuO+RQ*X;WacWPIVSs^MQ-LaQ!}NV$#p=>s2MoKdB8h5rk0h)z2QNc4PoLQic4vc!yh6q~o^LmKDCW{;PRNl&v8yd>E^NG@f7_3!0Z%6D0QHe(!SyrkqmBIqjb(pjN>_oS+=%NXSXIwapgtUhh(A|uIQwCLAr0Vw&exM$Ekv0XFEnS<w>FIRvL`;1^zuUR>f>d@p}^Iw&KPd+dk>+NtPeQFt@x-HRqcA<$G&xIApE-#)GJc&j-P*969hLSD=Z`XTdG-q4Z+`UzEqj&2fR(^*gUdPJ`NW3tx_hHO{gowU_=K}T}YK;P(YKKG%h{m%Qc*VIGv-z-P?Pl5kfW9N8Ww9vyAc*njgqrX@I!qE7XmbueLlajmlzmN5;wzGJRIP-{8<rePoFsoCk+L<97HJf<bJQSFwK{kRzgIWPP2IOz7aZMJ7CXKTsfN+0yy1atzsez&2w6lI3phxi+qj~ePn#U*SM3Ms-K)*t>Wy}E97`hsPgM)`ONzw2{Z;KBX&t9-S8|;X(qRjzJLx5MY=Mesot2Rso-l51A1|)VSBZjG4T!twc<qY7sT-Ld)f0_^nWS*E3l(}(n`n!2)-lgZ?P08PK`c{tKq9L<Jo>(WE;#eb4c5@@-=t*9^_r!VLCl~$U9O2{QEr7otax8blKo#y_XA_me;7y5jVETdMSImd^ZTM+xx#Pt<Qr&e@M7^Cd)uS!As|y_uEGPUm84iA1B<G+fI5Tdf-A}>f$<WtOO3viU^Z*BH_dc}v@LXdhrp^&?YxfXsq`oVv!y&%fCjt>+Ji(ehxgN1CIKxND<<zJRw6-QUG&YFf;%211FM!p55|0bYgK8xUM6H0^+soEEg2w(9|@?pG(~0=65^V{AWQNI{Jzg@KjwKUNA0o%D){j3NScJ0@$3QM+ru*7n6PDwehL7Hsn%aVX~0BbCV|x#80<s&=ZL;m&wdG{2;HEBm={+_vg(;4BYtZnh;Wq`HY-9Q+Z4KF#Kekg2Jxo39TgSiy7vT*Q<4nbzZi(bU55z7h2HRfFKF+_x2H6{{*xst>^$Gj;D9G1`Yl8!uI_+6Bwy>J^UGs=iFJ|5f)?8sgv(79?)+g+cez5`RdUCL#<p4MtUywT9Hmmi3aUI2_E{Y)6=bHMq*5LvrU`zW1bA(3bOC_r2JbF0wbY7VH0fjL6GXIb+s+%MD;pnB^B8@ZI)3*K5KJw*4be+(K2;FqP0~-Z(iN!4A4YFo5ZRVm)6+VFB*!JJZZb%h-t^={cxx>uQ5On(j*8<@2T~UzFt?~vTTZ!zD|v-ba9`T;=xQNzsr@CY*k;7Y+_WS{v<C}6IIO<kLLl|-+i6oZCMlw#0HxDRshN&P%36+rS1!_40*cJVkYveUvpaYpTtYbFAwl(tv2Oayha#Sk*pW9fK#_X`w0Kw~VR^LV2iHaY8Y0Xp^{#IN1p{omdYJW;jV=U^$Ax{zRCmF+LitA{N_4-Ce<%_bLw5CW+!FOv6Xe782I+R8YmyUUaC1UVGz1sQZaCHmKh*&2xY9_|dM9iT)`_rh8$7)*Nk3pd2@FY|%YkI;m}c^2ITP0jrc8cdvVBv4n5GT>4KBD4af0nI*`%88s!c$_bADw}M3R1|0bP_2T{*^J@eo$RU<B4w)M{7x71lgPdtw^P(;Ed`d>O{-t14d}s2mBN4s3v;HAu}_<<;Rd%PmMvn**ENnn}-Mt}#2iwv-w`dr?KpJSNQXHW}yYs{(ZE(|Enfw1(&JEID%3wSgP?jRh&}X9{yisMWY#h*O1<mqHC}S{8yXhPzsV4RCt~#x^|81B%?PV%4*a!ZsKwsBgG=0-^&3@Wy1+C`bX#up8mPMH!Zssnnc*>R#;P<6uQI7|oF}OO!nHiU>TFAu#3=G8p}_uv-n=l;;;;cpycYmNY*f81S6x3RdyHEkN-X<oz~g21$Uxi3}(ISp<|zNfqG@mF68>qIk+#%SH>oEsTc)%hpI<?ERyH2}gQ1G~QlMoIQ1ZaL5%)DVH#~1HP_Xrhr}F8bwW1uY<5dLXZ-8nLrAtfW6}Mv14~LeL?8zo3^&%sPzaros`dyHcuwQ(YP3!hqtwBig{6U!#&=l;wA%xqAbX9o~d@m65Du(K#x|4j)H76sVRy}<F%&7vn!KujdWzRHCDG31$BH$vsg7SIz%;YG3Q~s^z82bw@o}90mdnVCop#oz!sAW5(dT%M{N<(0#wLyn2JhlHmJ0Tlv0xS^e|q1D40XRcmQ+&c>vXGg{>9{)?WWLTB1>rBwFTEue6Ry{r?|(fPwXhx5YYv04o^=US3HjiFS)MXI)8)v%^wFOVQL$dioRM+mZ-T2n2%>poE`#{t1SmkcE?f@0o<MD7C%XF=5*gTP=D?bC&$v*R^E<*;ve?Cb7GA@`1JJ<QRl;Hr|`JXVP=lzOlvn>P*{goi~_vai;04@pi4nG1F+3oAK2flcU4Ndqu2Cw<f+BW9%VZY)A6$#++06ZWlif7DLzn9C>X02v)@UJM?w-uU6D2$VpT~EB2kMcL#4#lvY>xGnqV=M^m4sMo}<t-~q8$Z1d8*6e5YD5tc0w#SGaGOF$hM!V-U_!g2Byk%c8wQZ5R&`K`S_DHB`Km_4pmkPK<{bo{B8+!K{dT1BG&>Q6%nOw&P$;}Qky7lxrByS<pymBq?1Osy@Is^#9Tf{N>%90otI`guO3pZB#p-z(yM#e6*;vbw$ET`fwxAdq5CxQ|bYW!+)uh0pzT`q$5^r%qp#JP-Qbe??gDTOAhRWM5jtMGckS=Q{6g{`vR4NeAAiTo3%up--!$^YRbWP@#N4tIQn|7wu0^cwgx7QMFc^Pb3_?YxqE=7lh^D{cE+F3rv>#XFjeVjU2p$dwvA~SU{PYgC^ja`Z0^{DREg4iw-u<3K`#p?S0`HvvdrZ#V#^tm`0OT``c#n6I^jk$!LNG%JbVrnxlSK!H<Gta7bePD8Vm9tKkd1-E#xanL{Kvm~sfY=dOW&ny6EzWx|b^mgzpmy$7O~?}6H}c~$D0ptg*zcH3z;4@FF6?sy1V_Kpwm3c8gz=+*I{Z}?DKuHI^Z!UbdEgROid8Uc1A>B3;TV^hK_@Zq?Soq&T|9O{jm#*z4eX9f>|D7CQC-l})S<F@$cyCw)`N*U;WTLvj3RuSl6_u$6gQ##%Ew|QUhTnL%cMX3x+K@n~(R|~;jVh^QWnEW96*mRpHOrenHlx#gZOW6aPQ3a1{ZLtb{Xm!y-qu-NoU*)nd(nmBFAGHysQHTH2KCu0s1jtOO4esK^!4|2vP869cfCw}aE@at~AJ<Vq$+Gs+v*+LaaHOofTxRv7r(E$$%NVS~*sIBjYf5&3h8n2Xf<7C`lrA}kxBo0EXX7OAF~cJ@)Xqe+r~`Y-0f<D>5v3|-2|EHyhi%?B7-+Y^hoW0A=aTkutAvWZ1K6B)f{>1ghSz&Sx;ck;`qoWq0nr+YT2BpimYBcZuZ$&<efUbVjIduM$X8esGR2)P%>1O5`h%-s;t20XR)!`x@+m`mzLrfPLd=})Y-&nRt@eXqRHQYMRppni`V|5>@-<B9W!}QQ+sahPgH>3E${Q_q8EE3(&t+R$HxH)3irfJ>JR2Ybe8UbL1*w-0k&S{?Kyp|mgBOMiq79Y5{yMF^R=6L#ADy?HK_QZXm<#_zLO-bQv&sYF&K<_Jv?iEAJ*J`^t}sDCs5qf7=aT=Ib09dHffKW$r;0nb2bO|7i55qZFN5P;)Mml8tL!I`3dG`HJ(wa<Y)$x7FSj7EO%w4WPdq<EeR(5Vt-M+iUnPLlMstw*=)WvuKrx%u4uMt332mOxh6_YjoCEykR2;YlF@z2VTasW_F#$nb$b9w(JP8H@=O#(Oi+q0(xalJ2H){_NxCqoRaGAJ6O8Ihma{Qy5iZq$59CDzDjiZ~OIXlVDnk?lnEC+(;&3mJ@i(ZnbzCxuHyzqfAw2nt6CE>$oh3pQ|nY-1EPBI-c6&bn~@tV@x4^p64@V9A@V6*NM@{TXJOt3leXz-5^h0$`ee3%MNz!#CN&@CPbXGyL(+>w{?Z?an5{#Mw{uoq3{6cJT3NeZbkK-a7loB?AUM4D!rRHA)?VDelW(SHssx`JpXpkaZ~^_X_7a$GVj9hNHadToiP{VeugA66+L>Lq~UyddE${e6@jm!F9g^)Me<ajlU#xvy*K7PFL#gxf>YiFy4IWerQ;HyS3x+?B0ORP6_bCtU3SMy+>NkwpuLYk3r!Akawpyc6!D_jSibrpRp@I0zGv07g|9yI_BDA-(d5>4XEJWiWL?H0Cgc23cJ5`f4SM2m(FSF68PHp?b_X4D+JX@=fA~Tzf~Q-(sHJYzeoEO+0s=P6Y4&%3F(ThXv?9VlJ96YRB#MjK>C3ycsu%r&ZGfflRQYZiL+ybv`b*^?tqC*BOZleYj5fjC>ZoP(in0WAp?Do5N!O*NmRjTwhtIqdVKSJ{_C*S>g8o!tt_w1l<VEaA~mxKAqoU*@y&c(;5I$KN_$K+2MdB8!!=^1Nf93zv2<`{qRY9wl0Dju1HN8nosDBk#u}-z>BeI+6q6?SF%4=>dh81No;O6KU+HBsiQ{J&2O$XJAC(9EK&)k00W%V$Cn<J40%{r4Z1swSwC{LRvYt<agK28viR&!Ua3Jj{po`F7%h-qU1&$cZ}J&}!=Z4)#+goIZsaY1Wwp1md*}h{+C!ss#IK4vumerg)7X~spbE4~yyhcwT|*hDrabDLkyb+bM>=kD6!pDoB`Z(a^f3&ju2eYVNr8ARA75JasiMFpKb=-}W!n0_2I@{sR$BTnQd3C1v%A=VrOwclKF#flCv~t9l@u4$^_D7s+v`Q_sS&AkIwTuK@mJfuEB%UCU@N8uiWzE?2f#s1UMZvk_{f@r*@89uI&TbABOaLh_ZrC};=QB@c4OMAILZI{zQp_`p!=n)z_@Q5rM`x}{RmE}>I+=8Um<wwCcG3ZW;Sg!#4%@6n(lRM-?$eEpd5z3sY#X~yvOkLQ?<0#b^>Vp_{SPr<pW4-sv~E1{N)XgfO42d(qc^LOu7p&CgoJHlkR2(1W}4o=4T8|lpr?3QfT5+!lW5(oA`rpJ%MkcMk`=gdI16bo<S?c(6wBe$;zoq-QZ?ryW+v=c&a8AhJ9#)^ZaQMN%8bjdzH~A{1YOoc-UyiWUCuECT{~Q&iCOBhDymjebO=__Yg{LqG7^ORpfCD1zepG2I+0*D%=ndVg^!%FXCvN2S_t`c@O5S#n`QOaWov&Ehcz{cCK1KrFcnK*gb>~A=qjKH#LD|u+Npkrmd8QNS$?(kxY!wC?MI52qvFjIyY7SezdYvXcODtMoW60hO{eySvbMc;MMX7u~IUr(@8CYNpU2z57T=m^@#;nDaMlZq*_bVMYCX(M+rS2CFRfuq}-bI%SPKI;I+Rw`x#LOdPD2E282#PvG-u2GJ=D~Sm$S3!GUqj-UPtdz8UiCVf}Hhx!7Z%(E&83`S}y?Aw_<kZSN?sk%KC{%jUB_IJdz6sp1mJ64jMkw<OdzP+-98m4OTG&RwL<hMe?}&-rN3@aP1doYL8>8U|_Tz*49+11rbJ-Y=VeL6JpQ8lJ?5Ob5$-CriH*tK49*f-Ov}R$80_&g<M@O`(r){SPUy9=xFti(q{p;THO-Qizbm_}UTUVHpI=H*`FJun27K>WT>%6lyEb=kjqtGnf!Xm-6F939&Rj44yFvQ=#;p^*9)z`A5VQ|9@u97{4l)IDzLxb%tCRTj;PQT2K{4(U=NW=8_j7&r%0nzQHSpSev8yA$2>yCEyl`a;lMEk$k5mVbUwTPwAJep2>%Z`E%Q72$Fc&w_T2i!hDl>hDIQ>!MsGR!Dz&D<jqGf6Cq^Ac!RLhCLR17vBJ=G%)-3fe|xlNJR>uUv{a5S?3%3!!R!g9NcsmCCQb)H&$MB&5Ml8-V{r^ajSKl@naE1hKGOqc1P*A9O+&Gd#QwD@)IN9L`Awk#RQT$@e&RrwHDC$zlXy`Y;>LHq|D^{E)gln0TAo1a22~!7h^SI6Lfh1*5k|xjGVu6*9)%!HCq4B`ci*!&-aL?sR*8$DONrM)dv4lL>upmB0kZ+SW3^On!}qX$r1NxH8Ho(8b<6g*ACU<bR0|wRP}QY$Xe~ZQ+A`jMGfFWi*Tx6(wb;j43&5Dqhq!D>?UoS8zWoReXRJe^y?tIORkP}j$wQDUr0)VJ%Wu0mw4VS>H7*bsC4stdoBn<H8;s24*xZ-yB(VDVY0U&j02opr*f%-gVQ(cpCnHdT`h!mVN~QpkP@t^t)gls;z}0oCN5aQHxza;1P=SdCXHflA1-E^pyzN<UU@s<Y;*UT9hp%_tu?(R8D9s|I^Wi|*+ARts+JQ_>T(}#Nk6qQKr@wQxU`Pw01>T+XOurEou<Sl_?EroiornBQp;H^bh!1*9(K#v>#$lGMm_QycRh$(26|+C<_PqoY{v8oWua&++IBEHNc5--Ui3KPCMDt^d><o-Q38|XL+u4eirP9f4EfJRD^cQ=7A8!#{7RK^^diViIml!9%DJn0>s8v(UEASg${&ii6Pn>tlLcko8^%{ur`)Q0uO&p<J>3Z?@(*@KY1|GXvn}HmK#$Dg^s#iueKqWZLCxr2JHntjyLQ>aK%IU8|fXjU1<~+kkHAym)O-N3B7zv)l$;K9cRSwWbEa3sxJMmQSZ?lM9Fp&|xlbSmYa+LhYJ?H=Iav&g`B7#KyIq}COXW>Yjc6IQ(QZU&gX1p^J0gSE>D%WcB!g|OJ@co2#VKQ+dtT54-m+Ri3Nh?Dtvsx(;@IsNtWBEJlN>4}=A{S3JemP^Kh4NSp0%33Q-@WkMJ2TjP|2ju1qmD1Xw5u9zyVBSO(Og-CJ!=vR=px5%sTAFwq<MO;P_9q>XZ4lm4^D07^e&*WKb{(U?m>PaDT`>UY|E4cRSV5`vX?(uiHkcZWwY_w;R!lp4~?0S=G`QZjSIB9N}=*@FUvXyxFZ>V*O^jCz*P0lGBCx*+GJi;YE`8Jafx-QVX*(+mMq!b$K#l3U+K}F;IKZn0QiOSFda)nJ*J*Zkh~)cN4O`G+dzaJR3?8OgR!mWG=FsaD_N%=r#T?cY0@3)3&NeJ7F@)M+zJk0PRP~@$EwK?vP~|aan#h!_FT_EuDB)xu9e4R`;e9<Ke`cP460$L%uXoO?DjY^F#5t=kx7bORDsM^?+wrk03NxuOJ2}Ci*X~LhJt{T>`iJ%DwIdPM8d>iJZ)(1WC6KQr>UM#kNo`&D&?qes8GNmZ0E}fgos8>qt~Fy<vc9*D52JYm<G%C{nzxWL!!cmbB@g#BH4-D+Vylx0InM_@@mZp4suMG(ruea*`-T}gyXA3uv6(YS2~s-Sx?H5uo%#WCgR?S+#$lez9@@ID;l$}tOA!q^9Bh(I$UL?8pDw&i~xbBZvQfW|IJEB_k}>)$o<M92(8o~--{W!Y#VuV@d)EJE4wEuY7H2+SMU|?Y>Of*)0vm-vMT?Bv5P1P;V9@rPrr@>1H_a6tyW5FpbScJF7UlyCbCl>ND5{_R7=ryxsPbi$0Q{qd7$l3x4(a}V;A}<&|c2rH%uZ8HhFMOG>!@U;p{4nGUX^J;Aw(TIU%0kkD-tZ9r9ttqw5#eK?6zhFw8=@(goiaU2Rae9UQ$kx^}@8^I!qoNY|3<H-z7ZV5U*TGl;HK(!m{pl`HbG@RAy4<?Q-kNzAb)9_rW+7pgvQE3$yf=QA?FRZrSZdGaB}&UA=g-u*RMZ*@U{;A^q5&qdJO>F*Yektdh^$Yae1VGw*taVhy<rL6b*7Eg5jh8hJy0m*cm_xoPO6#j+}8hyZ4EwZ|f3w-K(l>ouq*bjhURFIf3xRQedSu}N1=ibhkiIUB}m@Z!tX7Wzo_N~^b;Ed0-AVd*$0VW6KwO*3QDQ03o@%kgJoCIf++T?V=5Bxm}V9i@e;#xMEhbgh>359i2&ql8LoEg)A^ZiSUkGqV0DK`^K@e7$m4dx1MUJMifIE89Sttv~vf$Ngy=<CO>)O8p&!}Wfww?+CRwA6HIa8{aQ5KwVV_3;cSC!BnQp84R;IRW1qGx%LNaXVc@mVE9M6<JyT&F#9*_bHs%t}UbRbD_2w{D4v$(u1u$7+V)S-SZb0%GDGvD>N`;{6F)2nuYyxnd!`NgRz@|citC(AoOjg8yqM@63L<*v{dcrf3!S};;H0^byPv11za=WU#{~ct0<n#efBKx5=9s9tD`Rj<_ymZ@HFja*UTr-U7OQ!J(rX`fo_~(7LUf=1N%3@999GRZ3BV;g_F!(FQzA84%{OuNEt9(%ZPdlvsnM2!m@ANqkc%r8#x+iBbh9ms|>ffwfqiq+?#7nB(Cu~6$>>9fxiSgYc@Z&>L>+V5wCI)q?yX=7pew11mk&<AZ;$W5f$MLwU^PD0PxYN(<=X+jW-tvtqI6sq;<Ey?$RfNHzZMch;)-L8iZOJLM;?TCcHYO%4Rk25`Ksz`~!TqkGlpw7~dBvwn?dH?arUuYUC(aZPfV2&fdn46e=EyKlBLQK>$_dpF}UYHrV)vs8lPNB5}a8<chfL@#}V|i(q*$d=4eT)IJ1m6L_5V3V%w*6_&!KbopM8^rH^}MFvhg^bBK5-69Of6XK7m?xI{<YEekwHG#AR36^)c={x}6LDR>AGsRLj;9t4~3eim{lfWgiBJ~&%TB<oqsKC%~$%y_G$RIaNfu{qj*-b6GH7kCtk2-%+IXA48$)vFbY*(wZ3$@)H9<7}Zi2di-Sh3)O5cBrNv8+>xCEu~W7fJV_CA6c^3ul~LXTs{zMse~}C@ou~Vu<RTs$djm*0Nn1!yo#%v>BU>j&VN)iNTs?oL~a7Wtg{P6|7(g4&_9%>ayOE%5SN+2;{l+DycD2Ba_?`*^v@tOUoj`OBafVS;J%+>RXt*Asw*iu_*7Uv?9D*ySpHt3DJ(b;D1@m4|s}z44%NO@7Cl$MDKyKpD+($z8#;v{XcQ+&|=jPM>l6!y>+J4A+X%~16#<FaTYmxh?=EiHdb`Vmr!dlTFfS=F98m!<_cjF=U_uc)hEYS2|Og^TA|*%LB*~qmyU+89c{`qKEadTo<=8lhoNwXbn#)<+N7PMerUW{+}WMt*g={=o*)<AcL4fCw6?&(j+6;Tf=mG!*sTH*xhBQRY&rl&^wns7R8dL*0juW-Bm^Y%K8!-)<^B}a9?e;OJBWKxD<^D)_YUo{eV^Fjv-1$JJC;N_nf5`JY_~u?0v5U3--#qJ$*uFRd?#{m3LKwH_hS9qtC_3=ek<IcQ6(pNcj-qP262<IH-hpO8CoW7Cj?ZAMlpp^-#L1I89X-xmJthc?cS-pOz*QokGnEFuN7SYfeW`W<gfk`5A}9`CES1b);y;(Ps=b>UOfYVeAvC)GF9Iv@K(t&)vas+<o3nq>eyxBCw3cYY5uSu?I5GVgGj`KGgxz3mo!h#$?`X#T>v|w>~7pY??U3ua=72in8*>pn|M3n4CfB*Q@)(!g)?K1%RO)(4P_6DIDDveYFSZ%k63!&z57hUly!y})yv+C?xy)nyasmj0rJh)g09zB{`0THap~Np)lcecr!F@AZ!~i|CDn5yKhTqjKmz@a6MQy@uc5gkPjYu#zSvSaQ1Rrdom~P^<f4=LUU6u7^fcVSr+l9Few{Z>9?xX09m@b~M!4`1Cq4ZL-Zr%yCk{;qE5Yfc<BI&7i*8O`+F5*qw@@*N7(FtBwkRmLK5-SdRTT-SMhUf;%>zI*fa~O4oYida-JhH-#q@%<27oqb!EfN4h`FA%Pk3cGAdBaahDaETyXSge{enGbfU_5~>v1UE_0TJ(H*&*)^2-b7mD`c`<sQFj|0YdnR1A9Q?@wJqg7XS?@1w}ws#Vfy+QXeZoxg0O5&gR`&TLden;+>GO(1)2ojiWv=1j*)n5Tq`RW$USx*LFdFygqO@rv5AUMd_kZ5OE}=Hz$}*m)YW?C_QoZ40wPO66UgMH^trzC$x00qoc1<B$JXBEqpL2J<xmUr`2?4lUl|CR`+zP$(^g&Q#)Ew1-=tn{&!3C5XVlWCReTNWIoT2viGY3&86>9a~xli*4mH-TPa}>7`}t)a^g6>jQwUAbJ8#vQo1hxb-;&rFD<M{@<O{Q`O@aH2)}j{iQpp`RCzMjs+Jg`lW*V-=pKT)3*mj0IkHHcj7%|kVFaYlf14ZFf_sbvSAu&@EuZIM+b8t0e<j#CzK}*%IIONd<^1V@b_!HiJP)mReam}CmGqoRLLt%0J*o+{uN}pxSue6dW9eC`4dyS8d-l4AT-XF2EZ@s4V4*H=VrnQcW>@HYolSId=ODj-LUl4ajkvdM}>s-OqXHTm5<e53Hq~;9W}L3VG{aX!rNw7cPJZUP6gfbQnF}dkVE%BDgl(cL3=aG-LKBtl)Ek@@iPa(8HZ2oof%jUOgbgyuvkzOfO2uMSca6h?McB--Q;^C=2t})>s>rPmO~GQ;jy#N19N#1i;58l{o^qD6jUz5k(ZcrCdndMAT9K3rksbp3GmUtNu+pLpuzhk3z*HVv4*T8I9UKtcz?Rbk?Ak$@xLrxNd$DGHd#~wm7!{v(XmM9xE_OJ&|_-xdGCSTVAxr>3r3p~RHwUvon<Xaxpy-S@6Zvi3IB$vq5O3hrmD&B_xIO4<9oE-OHe&?8b#DA>>8dYb=3Mf?z^s8FMEq{?x1gA8!%jgB);5X8nTh%tq#-WdI^ZSR^4Uh?XR@RUQYKfhb|5fF+{6+DQo8;?)`t@Z5flldGf>rVJF_Utgz1>dk?>+qDORKJi;vWLkGm~kHB3<$dhpy+hF>92<fG>IG7&aJ$7<-vh*OHQiO5Q3=odkfsN~v>#zQX$hB@@is)#9we|B_5a@~lLP-qupMuA}lH&FaUvw+9a<DVFMclU$EonO^{O~!==@_JRnmufj019qRmvvDIHGi8rmm1S$Uo8(;amlfC%K3!{DT<};q7!~ph)A}dH`UZ^dKD!Q2>>eFxgJ)2iK7%(no2m~2u@N;S@aPe8e|-6;}~?Vv3YIr=GsI+U)tFIim&ziDRJ9jI0!nFt$9Bbl!$%>S5mwh;koet5^=N}SI3w+Md}q6xvAuV3TO5ecKBZimdgVKi$1SF{{T^Zt=|DX27Cnj)R0KftNH2SA%RxCRgB1WMKI6$rfho2`KVams}DiypAtfcUmP-*#CWKl_B?@%51%-&Jk=k8v%dD>s2i_zHA@6@S|pT4Y(S^+A;y^16-=Q<26mH~OhL!1>SHUsmye^HI~Ja?nWKu2za}|IVqPBN>?ouJ#a>4;qG~Lmrf6HC-qyyvp4*kUg{X6L^B3A5)rISM4j5Jm5w__#WRe7;c66D!+PyN1V=*zgj|Gv}s7Q8-|L^8{Je&oLWo|Zj>?3hK`(#8WWjn1n*}P|*kczP^OZR%LUHlmP;C>9#*xf3qV|NdAX)_bMJt>sQ9yOAtfj@NGyS!^%4+^DJa%R!4ZbS*oVBu_ST+d}GgELeuBKDb}#!_%Hv2;1<=SXL~1IZ|#$YuXzVIEHWG8Dpt1Z?l)R<o;dP+FMixc+A94!NHAnSsWEpjR&*65&p+HR1%56@~nPuQ|pWSddn&zKZKwH5^u#hScJP%?TD^6y_ZU!TX$vLNd9^hFCLVhcnXJnorfjL}i$1Zuv*@{-aS@qRzRvb#x()1}0pJW^cn&2Pq=vBM6#9vigC>A_^S@yjg#o%`j!*7$=1cu+8%z=VPrJ_LoDQC<!*$bbUNQ9WKu-Jw*`;)&WYiZh|o?GixH683BzUXkSNdd$mF804I>zp0MM;3ppBHfagq?Kn-_TXTgU>L34t|OaTEB0WP3Qj&2kCV1|#rmC%VB-FQg-;Rub)5W49he1_vppv%W@r(A_!;N|SAqpPGYC(xywYoLIPZns{(Il_71;AG?`%^yvp)K|`99J30iI6*yTlC<ou=*#*1=GZlbiJ-PIX&J^BRfbKI-wD&iTMt(%@pUu6Cub4<1*D2?;(;WqD|r|YNd=ES(#5Aprf*VQCd`JUfl=kgzpiK*YGq^E?}n)u<rF9<$}Q8PF;PR~!bPhp2Q9kKniygKB*9~vQd(kdt*m@mv6N#(F;sh(bD{(w&>1Yfy-=+Ra^7FNzWV+>N%3rFisK82PZxRPL6j@YdJ_znCXOp1ME+V@E^CcjGot&B^_+eV<j5N0B4?xIL$_q{!{pMNsUbW^)Z=Ty&4Qe2khvd%D4TH+srZiYqd*~?k^t~lMwt?RgIlRfP5TOVhjwK{e|`~(={5HBKC;9ztA{WLjHBHSpu4%lAwAZLlXM}4eTM0Yon@7nZf(Vsgad1JH1v#Zj+L^TOmN`G*XCb6q6V(zn1#ievQ`(Q8MdTRa+g=vt|ZychGUUo?qmuCNI!)3;czqCcwD6-GtU7Iks{BoJlk)(Ms81+6%LQq=H9f_Bv??c__q~};BW(mklO07_@>-?u`7MDNvBp>bc67G0`SO0vJX5XHDq+gP*==PF;w~lY5p3~&mK@*k8h=Q%UzZnvm)p2{lKE0u~zFdpTtSb4JVKEk=SN3bq=UVn##)LCp)#h0&8;3s2dTXgu?8EJfKihr=nzN&qzH>YR_a0d;+`QhGEveR0W2W*e_P#;4i^-{nuZ;s!Ss7E!eIZmM&ANT5FikSGf62Y~PG1?N4{vWI1sYG+5PJ`XWbF1H$zQe0rJ-Kt<D|=-M5zx$~KmEeFox7ka2Fk<&!_)_2dp6kB$r_Er}x2SQZIXOxS`i(^nG6D0hk;7~*r=Q7RfKFnd(RB>h7+!3%phyIoS4PV)bdKe#Wc=keizJV~e3T2FI#qX7X_!kTu2eBB4yGiX7tweB1pEgC^FoWF4R|FsNx!=Tc&x7e^;pTm|PPs#~*}F#F(k|@;hxq}TFCg%h2YHYn(=;EY4jUVx_<Q*b4F3crwJJW4eV=i-5ixvS4X{7eVrDQR#KgfdL6=O6QB8MZ-oZ<i;^xq+y43)Z()fj8MBZ6X&qnU84#SV5N1l*r|1^BpX1$Ma+_5Y|mGnkdL;?(;Jznbui=RZectu$od5M3@KbY65K8QBgsH#BMp>)@-R;6l-UJEpi&+-V+sHCit)2u_o;=B-G=9gZMS1JOMu57{^nl<`Yq)<~Ex7XU*3BvSGVrz44o?~u3RMwQ||J5}hd|2R0=Dk!fp63Bhb1y~g011@L8tK<4g?I{BPVysV#FSxB(uJqtT1qbkZ(LX7(eD=-HhRl3<X4oyVfgW|#bJpxgr_Nu!y!XP-bZdHR9A(71cb6LGAX8!Wvy6E#n`XdSFONK?KJ|*$knCIOR5cp@Kn205myG*$8#GrkqL;AXA<$h7<Fbr1*QRRn0>viW)HgP>o-3pn!z8W)Vd*XWtivs&{BwM(--NZo57s<w2|}hcjco=K*08=zXx4X9!f^Z>LS??9qllXo0@k!t;DjovcRFK0I&y)_g@eY=pq#HVhaLok7!+ZEAgcPCF^9t!v)QwX0%q@73N~r)-35cx%)XKtC$+9hE;v5WIqM%7TXi1!Q+|KTf`$1!3BCh*Snfz?z0}M2udjnGt*}xW(qQ3m>?x1%pb+#pl&D7wBc2`nq<-@)!`(=*84R7TPd{5LjOTj(E?O&HUMM+kmyhTKd{XF`MbNhAg$&p`m)K`4`G?s1Xl4zFaDN$iQzO6l@w68hJ)pG0B6oE1qRP3YOW;E&zQi@kb{`;uX1+t4D<IN-1mc!Q!O@6#jYW1RFTI;9MlauagPYksd`TCvg`!&FPbbFlLItgQUKqmyRjgC>$!J1gt&3$cVnK|9LP=Uik<Tvq$)+d2f7HB@Ks(w4C>azU=wWWbIc%N4z`4Y+8k}l7Lj1DE0nD7;hclgfEP8_Z?)Nncz5I28Vp;J?3a!p#gkoobN?ywJnz#erAwbKjTiyyWgHGFU`<l!FbpFZ2DBgp8l|Gz2qA~o$8<H@EjkpLq?9rx((D-@rv(I@o)zo>%K*dx4F&D8S@%+gH%947huajRnz2}H<$AS8#!h0Y61RBy)xtqh#b5M-)-+y=o@BG<O&PK#-6}h=Zpe;)&BmBar1g(6ogw|Y;)+YOoX0f3yPF1t2W1u-6nch)Vb<_g8)9PG_7$C#3fe+qiZx_}nDuz(nn^5{N;j~z+D(IyZj~)px=4wcuhf0es40yaS@r&vXy`$K1;oH$f(sT17!D8!0TK`oG$cIOU;~6gsbG<Tf(8V<ifn$(iR$c@M(1Xh#%CE(H$*)qq4og28G$%@I~Tyi!vi9M1Q<Yof(2$_VS)n?3Jwqf$Fp(`L4k@&LwDCJitfO$aG>!NnYHffI(}v5nTP7il}Hf|7P(lb980xKDN(_yQ<hI*ryRNbFL?H{%-`sWj4D^$D`jOSeE#mq(%{)2FydNV;tdH!l?<ox66NY}l`%T4c+1yLB(!Q3)nz*9?AUwk`Mgf^Ha_<VNz!?HQ?k~#e5^T}E+Yet*Kr?BDrsT4<+gsjvh&N-7DF*4&XcBQb@<fX$BT;H;uMJn<CO>PtX%9EJJqOVC3DRiDN)s+l1cloY}O6G8=jTx8S>>jl;bS+CoH+-F;{|Zp&Ys#Wv3(^liR@Ns2P?2$cmn5b-gU=6n%!2pGNO;uBwXgsJLmB$J(gu4pNhhkEEK+Y`-dHbC5IfXQGlteY&*ua&>uh$I+mg7JlqbE1D+O5Zi)=E7wQO%2A0fu$V|Z@ySx3=H%Tfm5Mn%wx;O@5?L0j>~vi3jB-#>X-CJf59L`+jhSVHXLH##d7SijD1G-EvX$E=b(*iTQkA(xLwP(bW#zu!(vt!aAZ8MRh9Q9j42hxuz=Ik!S`-mPP$(Qs!oz3)F%cp_$m3a!#R9Q#00IH<K(SB&0|gjR#x3=U5JHH3mv*Q5Pr4(?u)u{wjpo(W)NNR8tiKya_^H0XyP=Zqha73Jete&u#@(PS8B}FC<ATjk)fG|Akc))lqmNcXF%E<FoGLec*&W@POpo)^;kh-I=1MhV%cGSMPeXV6SX*Z_Sma_J%ZgoYuS&a&ZkdGH#E;9D){}3yS*Majt+^lbSg<o{GdBDk72hM9Q7b{un|<1NRz;-~wdIW+sHFBxb0y?J0JEV03=Snr!||X{RHKL?$UWqshm?~UhK|EZArT==3WJ0|01aROlp!GwL@)#qOKA)Z0Lp?F|DoVV{Jj-11HzFUe41&uK`w(d;ma5#TEegx1RWm|s7wF5&c|{4l-qsoexL$va9A0uThS?}h4+)};Q86XE1Ujit*T_E4sU|Y-{5ws@j8El!BLL*MUB#I?DHSwb63TZUZLpxrLNa1hb}FKCcMgSPsRD(>-OE19}>JhA%?y*gjxEfeZn=#GslTTI-TTsYFmyRoh*e_k-U74Y{itd>J}@e`SV$=M++-p@MjKMP4v(KpbNaKb-zAUed;a$)Wo%%&Y`(&BCmqDV#oTv-S!8Vphvt$Vox&&9zXRhb;aVXatihNaQ9K9jNhkhfTrDJw2<CR4D*?%OyA8dsmr>mof%6Hd#;;sP*6tF|2%&|uf-J4-?XI2u%ZS}(fq(`pC_wA)T&t6ohjT2qVI2@!WDr8_)Cb5(zto=Zg=}$ZfoyeZFVVw&lWM06ZFa5HRK`|!V$iNx(l&+JfyqGg#(z_2>Bn*|MXllI0fi-9c|PnQ+|y^Cv}00Vx7-lB}0)?IflRcO+|x%dV|n|K0cjcG(<VW=n5%ZExfN`ufe?T%zb1zRDKH_G13g4R}9%Qm7ZA2`O_;QBd}0ip6dY9pV)svV5~bxbM`;6O4I+XA}@LyH$j3Iq>jyUps*vXWEv*y2fVh!uK0rkpBW~itaj}%H&Aps7rJ4u-Or4XKjA+8`%lhzD2LxIdgXfQw_`C}FMMkBY`@izT}9BAJA=B^LiV{6fF=j-y=0oqv$wVxkPF!Y>ZlaX@As=&j1r;jcPZuD5$_hxD;y20HU+G+1*DW4Q4}9kc7er4?OUt{lYUscjmfiQY>mDvw&~>lcQ~e?$b=kbvq^pmA}Bem%zGPmpWBO=lmto<<g1rGAgdKigiZOJz&{)u1mb+%f$Z^`mLj#Rc@IjQcNO--k3Fv;n&GgNDPxiRU#^}b6t(}R!SHDchDx!Mz@>9{=C|}tQ9{WnfmJ2Ri1+qnsrM`0bS0{cC)(DEPG@m~v*`yumCd7v-DbclN?U<}nxlD}TwPr`YWWbd<!5yG28|<QG&fQB9L860Z0=j;?>1~jFQAp`0c%xeqgXmCIW_E)Zl(iKtTLU-_ielQ9t`BS5$Y}W^uR5XU@tEh(70CB;C61XEzaS&O@_s^ocTODX5b9YS_c0pqm;&x+BOSWGwv&|v-LyoOrseAgo%zKNy+=id7CZ0l)wy2VZJJ4c&;k{$|`|mK8}kat1u82=cgzfj&LUzjcH~iAb1`%<>umPrxh8zz(hR`MCPPCrvxP3GZhuRoeqWc&f0h9kd@dHYts|NV3?8Xx^yv4+~+ACVKL)$VhcCA&9LgzG~8y3Fgnhx*D0S1jo|Me{vK$li+$w{LuY%xNx@(vSt;3}Ei9oqvS!9A)0m!>h<vqLOpjA~z1Xb*O?f4Qx9WPxx}!9^?0NV0)1kK(K2h@2RmXf^CMpD!S!!f3Ht{Pv<Mc{gLGYZ@-hSAe@y<T7{ZRnvrF(4mJXu%htHO_4pxgrxDNX@rE<g+vP!#bO*qnmErYR(|i!3n`)qC`Nm6-&>7!(o_ASI`v+<&D{ST;C^LU8!_`1Ef%tCNbXYY6<Z@ZHr2q=FcJzQYuw;Yv_#vJ0~;&4`K4PkwgKjHXnz5eHKkkrCsnUuD>_oaloMRyWNn^MC)N?xL0>fKaQYl`ez-5$}n9{10q6=c8)`k3Mc2zi$y*c}z5ML%rVXo@bQUbNL4R1In*AK{OhS0;4cQOD=I-mW%XxbkQyS{ZX`hnUMMesy`tOi8fQ3iBF;kKcWObWO9z1hhA=I&b!WEyeiLZc4Q;TE0n}_OV@}l`K{{fg`ckuCQn>9UWIWG21de<nDfJ0AubMYw9zvR$Q1cHR?5fjf$be(1P_3(x&%FivS|=t4!(k{<^%22_ySJh!<zj^$VO2I6gpEW!8F^>49eBKG@WyM##+DpAo)yIg?u1lnv(BIOrDv2V>pN=>1D9(1*Gey<uIqPRyZ-A-Uo@;Y^TBtav-cxxeG*`7ptD;)p*;jFOEVCGF8K@f^~e}er3Ttux%%%N@=%iTmDh5YN-zH50r+uetSb(|J_f9%K5AB-rjM<H~T?bDZSrqJTRVS#~V$m;nZh5flOb594p8YqZVoTaCbMnG<|s(v|h-`75=qZNS<_~n;w*$j|SpkaU*FDRQo`432bL=ES<XyLFTEC7pzr_CmCOKNG?0<q?hwmB3JnVWEDdH#`<}3NG?~wHk^GMp~odmJ@LobnqMgQ=;hmV9)zhn3E+BL%+OUL>MDwJ(177I(mC*CUL{^N^gQ=&s?4rt%<O!QMp+OKE;>|}Ut?ka!?RY?=r~y!?UG`M24wvHJ&8uSxMD~Q61cO=$N9RM**Jra>Rfbx2<(b9UL8b2alIVU^&#>rw#cag(~XK9#QSnTJRA0#n_oMobV*xJ*m#<&-c{_y*iCO|MzWo$C6IXWA#DB3$9#a}f#4_&7mQ^JLaDdYKG?_D`J<8(xrG*2f-+%eIxGrndedygMwUy9R)qVSvD#MDKtW8y`xw%eAnekD$C|&2ag_`-lKFTs{9w;$4UjeRh^Ey6RU&g-8nm7VWmwnc)3I<`nSau2i#s(y2bk*!Qg{GZb%>qFekSCn7nr)mwC(%To|1+9@DHJbp)3F50J~@e83-MxK_h2vo8aDWyJj(WpYNBBm;>nNus8f_zsw4JvCcjea4Cxl-ewtJdu8k><jM^Qiy%w=P2(K8g5)gz3MaUu%?vzm_j=k0Jp8vsphhIzgTM!@co4K$6z`wBB|xYNl!E{@#6<SK2Ic(mbm@?zhPBKG^q<AN$W5-2Y>ZdJ2Q%R5phh>i?Kf0s_DZlBg#1bs5+ZMByjjme*5WEhJA(^4w9x}IqWX3Bd(z$zO^v@DtAiBVX{rR^XfGp3l?*5RDUu_nb8%6S)Xgg2zG|xY&f%?}BL&T=H8fD!ji76!^WIrHJymPp{}*#S-H*?=n8$a<p(%}Q>UagB&9c;9l|4>`xW9rSyRsb=gdqUPRLM>ds0P&L1mN$-8(@wn4LYdL$qMc>z>!ms#_^QwqQ@-PF2H<mDYaQQ^Sp%uAu2SgfZU85g!hO)$eO9cj#Z_!G?Z!U%c)H4ZcwzJk}{(cNji=h(3!-zo1$CoZ7_w<{VM8M48IUa3E$rb1hVtL>f3^7Lxe{kK!au_;$;C?oUsd7%g|i(_uV0W3-=zWBeX6(!C?&NuRw#8wWg^#X>Tu&5wp_524l5Rjgr&hZ|b?!Vm62yqVXCXfX-m(mwyFrN^l2dQ-45taRV1fv2EFt>j_-YfvYcwxeGXot|BqsS$+`3#UNT;9R-b-jd}UrT;pNE4<XkSf)I}~A)wvk@lc1e?ensVb5^yWNDPuRS^})w38{yS@qa<b@;8l3)~%<_LK2oTfaf)yb@>{#IxEl!yq_5<Mc%+ZVAq<YXdZ9<!BUIyc#0<}Z|$l21ltxoc;Sos7%(%lz^yaAFoyUzH?Bz2IWwn@qvaJWz*#O61C(5h67bp6X~V+~ei2;CA7C5dLzmycR|8$If$id?1<`C%{-8mMlT!nKd45=?Hx^Roi~2NTS_R~wwx-<NT`4pN2|df!X04Ni)n|h_4j&jFJg_@?6YqL!bGx8Vyn|rVhJEA=bW%nl>+q6<7Iv?7X;D=vIQ=UC?t*MMH~}}vgVt;opWT@DWNSu+Rc7>(5xc+YvPgi(GY@}M>=KnUZI#M;b#!S163f$Og(6(<qc@I(LmVUR(DOH~Y>YCo?+fgQPa3~aEfWxjsHM;MA7owzRD((;i)nN4pYegEUc{%g4ucRMx*mvu`&a<O&f%1=Oj3PoHUIjvu|%{I9uv5&RaopC))}6XFQJ9T(QAdKF$e$-NbUrFWnh(h*&Qe64_Bq~Qe;f~UL%;u_UZ9`qoD1Sg)F8Z@?URuB5y^gsc5xRM{tTZ%VP5D!_7stmrowEouf9xT@HAN!lpy*5TPl>M^&ZYs5O5oxU?*v_-Lw6aH{Mkqp5%~nx@|&^XxI~<2tljrbp`Hl2Pzjd&uqvvi*OuHq4K<=U;M`E6DXe3$_fDxA5WY9Ctzy-xZJAUXs}_h;nz{R3rP*6{n>WVTl<Y;=*Kre9nVl*GW~79E5aR5V_I}Af{F^N!tY&h^*=INkt)D#op#O=G?=zgCU%k@!TnRqQv2$qBT-#=JwiwhZA26;8xo09oJScOxD<m#!nOh0?q&20RZ0#QVG1>?wfsJRrh5w35w6*xIe7~IbULGTa=9-PWnhmS)ai1_j0`BV=8K$prUP8z_<v0ra|Xe2qA#aT8!;#t3G7_`CknIGZPPva@W9!m+ForLRZ<c(5$BpT4i2P9{*pwJX?S0ync9?jffz%WWq24hg`KU&6DJ+gwbUe8e$z1a}*TJr~$RbVe~u9dN|h&_3fcp2(EI@#EfsHpY+__yrp0cD|ddD-sX;ktCVZ;4_S;Gu%J{@Pq1#(HDIG3L9H0uc_Zel**PwtQMFuo{dNV~EmmM}uVM6lm<4qn4}P(u?snObQGN^VsuZ3e&xxTF*#2XuFH}B$3yNKoxVyhfD3xmNXA{>G@hXXdR~l_J8x%^G6QSTZMn(>~sH9~Rt+#jxjeL_>X<)T*C{oT^Cb3gixg<XG$QwJ>?kng2aL6lUG3NJ+RBI%n*E$5?ltJshg~naymYg1|MP}Ff*RN!(mkdAYF~$u@OI+)rH%;+Aw#2{U;|g1mLW_5d2_zeL8$)6Qi(ikUhhs<7)-XTER0SNLn@p-qcC{5Wj|?RQrdBnCgFOE-lfllAlXn>o&Ua%N_O_G+IYb=WsE&WErt8)LtYN3_-@_5tm<*9EnilTVZi9PTPcC2*I{_d|<_Y?AUR!{m1ySS9%m!8N*3?K~G@6H$+B~HCI|z6E<1!z8JVUxJYi(^;)RpdVYxN|I_>fq?@hQkd|6CnV;|h3a++^t8;70>M<uQQVyEfj+v%oYWk3AMnK+O8CGdQV9l0a#(k|H4lhV8?QQ0iF;Nmp`?Nc5(@m%7}o!gAThXhj>dz$yeHm=sefV)4Z+mbwybfW<;uAd7Q%1n5kHXdDuAM%(P!3ZTZ-hL9h2Dc%t4NMklhN?8QJU!Y<E*oMJmO4LZg%I>)f)>J*c_UR*@N3Twbug(lu(0x(94m3DRmvNC(IHF>)9&YfWj1@NdZeKqWGDnL(I{S14Aa#;6KwFrsT{I@#^cNaan&(wYxN!1HT|i$t%a82f+%gAL@?CQ6&|HInh0h^a#9>!l^D~t8t@{C4he$(DpP5+K&fSW%t!9rTh==Jb<wnn}?TfRAh~_4oV`}Iy$I&vT8t0lL$Y)Qkbpc}Aon^|`bvAn^aB)}C4S2Sm1O<;bR(-pPAM$tfcwX+@mw+Ch-lTnRPJ5FKK73z|6XWWE^`h@Z_%W88vi`=e^Fz-sUlyLDp9&<ELbQUQlL20RUg9F#Ga>{wQhBr)4&^tDuwh?T>^T%+1}!$k5&!AbQtw%C5bvb70YYtL@m{dScG$pBPKPMh*Um}?wkK_?p+47xQ?H<(D>T!ePl`0MuvpDT900%naeXYrG0Szv0?QqAKRxdDg!ciY4P2ng(UVRiGrb*5tFhbp-!i>AKIr*K{geM$YIs7ZlTK&yn$^HFau*zAZ=jHCMD~OYr9}Zql{|!?8v8|Ki8`u_!GC;`-%LsaSd@d~^I~-;M@8>_1nzB%F9rn2Q7_!LJL5cd1~YPvlpi~VG18}VWqz6v|047lHFp8%F`PwVeXIgZb%6_uvq-~ujP{J*JPTvra>>ZG5FsEpov{A4+^grRY=nm6=3Z1Rr&^L{i!~G1E%78FN|?(D^t^Qa&C3KW{578#<-*I0ZJv5gA4%G&THR{vfDQ(_^mv%ovq&W~2~YawWVpYb$Q-;?L)#0AwMV3`#rmR+tci)n-P#tAc}ZZRccyD{`WI=fYdxQ6LG^=h%462t`L7!2-Pe3d;~cv38QIlaCDj7}WIs^IgsTbw-lRyVcDu?Yvy~uf!UC^lG`ZnP)m8AfijBX>EXy`Ybv!Z&C3)iNuup)t$SJ#?`+Wx?{&0N?Z^kgO_w?!f+(9q2d<enJq(+iX6g*V?{fP$dVWa9Bl=^yvP;Yy2<+}<b_jPhP2lJ<D&%>&FcRO|ZR3~|(5%c5UPHEWc36PbwV(2uox}EoDYgFaa$%f?Ghd5_@>%LWA7DDtRUbxz{N$gD_8|(fp5i9rg9O&k?4zFXWD=wOtg|`YLHG`V)>7yxMYSI#T7i4h}t~&aq;JTy^RY!~oklVY(?4zU7Z_^?H;4}>ko4CHkJo%v=^fc9=Wb{uOd%hAH_1Q9CtqXJ^Gs!eG1Am_*dXtUsJ-w5<cQ*WvVAwiMS9%S1MJelaSnytfXK2rBs&6i8ba&3^A$#k&(^CgQ!|!Dw(7Yr+MdRs^H4MVR$&8}X8fVnu^m!IzX$@q^vJ-!o@zRZ3-!U^0#;oW-Y^$Wu(s<E4#9N^+-v4c{QfU_z{g63TE07Ovg(~SBCaqFcX?H6jC#@)mSc9Jv5(Te=Lcw5*<ZX@+Hqdm@wu-_nG^8d4x0?gDm}<wWt9hd|a4Q7IW|~3SwnBwSNGKy>@RC~=n~8;|$>?-3)T?|Q%fFK#5WS-Hq6EKHdtnPDSY@tA9E8GQHAr)zTE`Wu7tO#fTCSQ?^9I_PH`8{-j`WoV+)$$K)(UuAqKnTD5c-~KK*Fa<b(u8^d1*jH_`VYp=>$qT2pJ+lC_v$?4A17L?*|<5RHmKg6ZO6HDG<$MTitOH?U4i31Ac0^5&(Lphy)c(xnvfdGDmfvVRS4D+$%@6r4bUS$gIAjb};Izu{l%p=~llpw9piT2XtEx{gV$aX(UU+X}#uIUwKnq$4g-mL~3pOu>x)UTR!y}nL3N#PcLqHE<ktR4tnPg{GtGU9kK%j%ga)7Kx9=2Bs7(=UIm#birX=u7pL1?%=B2tCVoEyD{b}-a{r=qRazGUq!NcP#Q<>fYrbN|xLPQ+?Bqk-opvW9WF*YlxUM1iGXq*oE=hZD!K!|71LjnEGFBmV!y)1NmB9$L2bSMkc`6ei@7iQ3vwWR9q<Zup*O#k{jDaX{DAn(4RKp7}dri{YSe(B(;0K%xo#1g3zz``Ow=gMAoniy0QTHjSqv0cRr$54UY=9*}i@`vL@EkxpnXA&6rx3B$<_Yex5Mh_hPDt&MD|1HyaqMIRZhI{GQo#q0y8c1LB1TI~g{|X~LPupeGh{t{Do!!X|73K*6z4lG@WE(=Sp*Ig5F8%5fe^qDqAslkTo=8F5RWB-hRjQYmG0h`>fqUN-lnA8i)1h*#|*Q~-uxC1{sjZZTu287X4N89{zp+My6|gJ+>4kaXa){JmtCCvhk{HrDX09jY6%wG<yw3q@C-N!j;l__WQ!EpW0P=5{PVC+?=y~pNfllq4toB@EW@z;9l|4qR*$e`I*FVPRlJ0YwF=V<pO|gmuj>1>>t1Ypu+O5oad|DJn;l;G^};Rear!sV3+-&_mJ1qF%KJKzk<fu=vOeK-)36WDeXc1wXM`f*y5u?MG|&X>6Io?YyXTJGs?tuw{>GJffXGS`<b1f6&UdoV+?os*B)vdMyB>`CqBQtJO%^y-hBGEktW}XLHfuBt8Y{L=7431~%05@Nv<{hLOm@F^VI*E9O=?G&S1X%<SBRzu^J8{<|MM)tJg0bA7VQ5=XcyZT)GZi*hiaIVo=0YbrLX(ipcV8(byyLi;Ew*?&>8NNN`_Cdx9N~84IpXx!N4p#$K!oA9YCb1P$j+OQ-MmLM@}iRMp%6$p*NDfBkvqC1-_X#RKk^u>ghemPj>NKNRRwR1Xt$8FJ`X-dFvb+W0sH3Zd=F!V;I_0tf{!?xwmzh9YljT7pH`o9dMZ`#F`K1OtEva1>^0>^Z{m5+gj7srT|wKh4UVk-dQ);ag5@8hET?Fjt1k~qMDvu=GdZTRx!Qa?d&&(9^p!fcQm)D&Lm>06cx>UO?-hCbQ3^AD!T@EZP+u_%{3UxrzJWc+Pb@gLDKGcwI~o0aCGq(*(kG6g!4WW!z+%ZBU>0#I<v?mNWhncsX~67o$&DT+J@KpXP>%yKmjB>uf@69&rqkv9{QixeGcHz%iL9EEs1*&7?nEq5|469B*6HV0<%>8T%yL(!x@6Q9&&$91GTqL*H8^RYobZbqcb3yr!Ovc@Y0Qy@hJ;mL4O;>9xEXZ6^sp!^@I9GA@mwVVb)=TFnn~N=c8ka@R1Ii)Hq7h_ly$7(nP>oj<@GDa@gK`_k--;|DOhO`}8x(2)his3ltCdYaL%ki&9}kg)W)ESky31;0sK~*<YUE>3|Wm(iaXI-s^_pPGQ_7U!<4ZF9Oj8_tpRt1Xs4D9@`mX3O5*o*S`B=0I*7WgDoMlW%5A$Z`GE)s~N|;*%{c4hpM~1O2`iA!%sCEgov70B_z<Yg>2hul)DIfU+S|`@M!Od-$6AsPzh-ATB>3V)wrT~ce=<84p#GDL2pYs?(GwyL$QG8|LMJVc+-v!zEuMN5;E_H5=xKn6G^{@^l+71oq5mB0{?qT(9CQF<|C0JdS@)gV!Vnb7bTggla+*o&8<zG742<MG)EmG723J1C||!p@gQ5%#6^|8B8l+P3AOnv5wLU)_Vw%pqF(+xnvczuzPDz_OAu5GbPvqtEm%CfR64H`)M|q9?=2L;XeHwthJLyuP$d_prQ?qOs#*gfVjOX3&P_IP(gJq#!@A$2Si)<(Gpl%^ZKjL^V%3d|PM?(INDC-v3LOHOJXzQv17UE{FZSv+TXFjlqXoT?!f#9jXgw1SUC(T$;&dAs61i5L%Abk(Kxq(>Z=aE8L*W`Lrz?lz*|>U?X*R!c2=ctm6PGlBPeDb@f^4BIssxMDKSbv4rmIn3KJnySbrWhWMjSVUTw+`w%21Ox0AuKm@N0jbuRv;8IS%6`9`1+w!O7pzOnbCE<)}6){Hm`L8u%*cuU|H6(XP`E%`#I-$JI%7aBx12-(}!O4uy)Go3<6G5{Xm1P+E+5J<?{*eDCR!1F9*CosLh79VWD%upk?00TaCQ>Q{iF5HnizC<8umuf)t;;sPGg-543_OGRl|m%AYo*tJ2!Dq)e!R<HEDWSs`qiWvmCKD0qzwN4?lzJk1M3_?YMItYb^q$yE3*EP-Q4aVq?uWoE8+Fh|n#Sks6zpN<9PKGj>N)5!edc>OEzOtwt$+UJ!=f56?u^p6J%->|<o|J^n%h`tBp%$`1F?hyVV!dAuRSz5Y@rc7@hLx7*B3I+A*%b278s<vo?XA=>u6fnSl`gpSDupll>-zJz7{Hy}M^uk~oiijY6Ny`1U^~OJUTdoN+9aPiU*B=+sHGdcs2P;s)W!g-&9Lqtwd(#g@1S~Ik7}qzUP~avQ5Itn#G5u)(7Bjw&rO#M?XZIl2H%sC1aH?*|Gj5%u~<VD6d{OeT7<}8uzZhCIx4$m6XA7OnJE$dOH&=$Y5^BsS>{*|Qt9QCr24P#^W@gd)h#%HBJUt=U@O-rZ4J9dZNs?yN`q*d2@opnYwsHl=`U4;zn1~%ND*a;y3?z4b(onsYly61Dg8>Gsy6y(gYhPQj17uB*BD0hFyv2v!P)gDGAda`r731DyjGcyxFaSlJ<|7XLg7_ZOe*vUJT=SI(h8~kS|^L+qWonaiCEn1SL?{u5S#BDQ=xzO&%QGd)nN=;91C<C<OVH$Ust;Kajem2Q_LLbZOUjZ#0&7nf{b)Vjo2Y(90MlHMDRDd3)ef?H$FC|#@wG-ShmVlF>#MnNK(v9N$1H?!-f7QLOnM9!eYfQCDE9~rYWuJhI@X?B<7=~j5<z(tqN5887}Se!>|c+cP0FX4qc$LGPDy@W7Q?%tsa>N0fxif=q;W=Kmi~>8%Wkr2vG7*F5)MdPvmbb&w0s1TrnW(JBJ``+H2a5N4st87p7RJ^h_epHV)r^6w>e1k9LJ&FfVLy7UXKJiUAIA5k4^W%XRJC&7ykjD^TG}ce}x?1`Jgf&gqHZ7a|-s^Z|PZ2!Tz#u<F-MHs5Zsgah@0#aNd%i?Db^-HAny96a&2<dA%FBAdQYs6568_>xDUb~~IR3y;qD#dR^|qpQ7)bA$Df?HXN~=$az_p!9!}3-B2ra789mf@)2Z7eUJjOyvwMJjxRSaRiH6-A_kweVrnFkGuYquotJc&y0*j7%fWiUb9CAN2c=H4gR~`$*3Ys>`ZYSO<Omb*ll~~kKZ1?VO0}L0hyU+=n~Xburnz~2Nhxip1qNjDc%QzA|Yz&FYP-YpulAZYLt$6e$N1m6M4*Go=oHw@>E)jZ?uPO9~boj",557536),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
for _,q in ipairs({{"Airport",20230},{"Copter",47618},{"Guards",16821},{"Convoy",11461},{"Atlas",25206},{"Heist",44655},{"Showroom",20155},{"Yard",14136},{"Market",33938},{"Gang",35085},{"Perks",14514},{"Aurora",9288},{"Armour",7314},{"Liberty",24394},{"Story",19570},{"Motors",24388},{"Region",57655},{"Dynamics",27658},{"Geometry",149141},{"Coachwork",28461},{"CoachMesh",16032},{"Peds",52607},{"Venues",15809},{"Midtown",99806},{"Shell",10074},{"Wreck",5982},{"Scenery",12130},{"Traffic",90009},{"Mix",24138},{"Display",29408},{"Force",31563},{"Cops",25333},{"Teller",19676},{"Life",49895},{"Hustle",20460},{"Shine",7097},{"Villa",38090},{"Estate",114361},{"Radio",14955},{"Guns",39183},{"Boom",14919},{"Lamps",6068},{"Roll",6068},{"Posts",3230},{"Dents",13927},{"Lock",13270},{"Ride",23753},{"Boutique",45994},{"Arms",92446},{"Skies",13849},{"Motion",13684},{"Photo",22362},{"Opening",3838},{"Moments",5081},{"Water",5644},{"Prompts",10854},{"Radar",10349},{"CabinData",56666},{"Cabin",43780},{"Chase",50296},{"Rivals",3109},{"Career",67473},{"Phone",67502},{"Rise",10341},{"Works",39053},{"Auction",20758},{"RoomsData",44402},{"Rooms",3190}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=all:sub(at,at+q[2]-1) at+=q[2] m.Parent=box MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
guard("map",function()
index=1 spawn()place({x=R.origin-640+13,y=0,z=1300,yaw=math.pi})wait_(1)
local L=G.life if not L then report("no city life")return end
local n=0 for _,s in ipairs(R.extra)do n+=1 end
local function frameCount()local g=pg:FindFirstChild("NYDLife")return g and#g:GetDescendants()or -1 end
for _,view_ in ipairs({Vector2.new(844,390),Vector2.new(1180,820),Vector2.new(390,844)})do
VIEW=view_ frames(3)local t=os.clock()L.open()local d=os.clock()-t frames(3)
local worst_=0
for _,s in ipairs(R.extra)do if not s.desc then report('NO DESC',s.kind,s.name)end local a=os.clock()L.pick(s)worst_=math.max(worst_,os.clock()-a)end
L.go(R.extra[1],true)L.pick(R.extra[1])frames(4)L.go(R.extra[12],true)frames(4)
report("map",view_,"opened in",string.format("%.0f ms, %d objects, pick %.1f ms",d*1000,frameCount(),worst_*1000))L.close()frames(2)L.go(nil)
end
VIEW=Vector2.new(844,390)frames(3)
report("places",n,"orders",#L.orders())
local bad={}for _,s in ipairs(R.extra)do if s.kind=="shop"or s.kind=="fence"or s.kind=="race"then
place({x=s.p.X,y=0,z=s.p.Z,yaw=0})flow.protect=flow.time+5 frames(8)local d=math.sqrt((v.x-s.p.X)^2+(v.z-s.p.Z)^2)if d>4 or math.abs(v.y)>1.5 then bad[#bad+1]=string.format("%s moved %.1f y %.1f",s.id,d,v.y)end end end
report("drive-in places blocked",#bad,table.concat(bad," ; "))
local s for _,q in ipairs(R.extra)do if q.id=="fence1"then s=q end end
place({x=R.origin+2775,y=0,z=1990,yaw=math.pi/2})flow.protect=flow.time+9 local serial=v.serial
for q=1,140 do flow.protect=flow.time+9 if v.speed<60 then v.speed=60 end frames(1,1/30,10)if v.x>s.p.X then break end end
report("onto the pier: reached x",math.floor(v.x-R.origin),"target",math.floor(s.p.X-R.origin),"crashes",v.serial-serial,"y",string.format("%.1f",v.y))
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
