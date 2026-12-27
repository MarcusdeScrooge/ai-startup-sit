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
local all=buffer.tostring(E:DecompressBuffer(b85("D77#BpxDYE0MxYts?$|kRIrYQxDEWEe-*n^`bPcCCL}gHtW*SD+Rlr~;Rp2O!p$c)#RIC?B%>wJv#+>BNwj(qRrMvLxVV%;0spz&!iI=Mc6WC+h2C0h!t|%~r`nwk2WbVJ1)~KZY{DRm!7$pSIg^wU;<D9VOlulywhYF#Z|i5+TbW@MMcg7gq9lO}<Z7{OF@AmLycSoC-{#M<>u(694tU@K6A2}d_&`YmB$Or)N+Tu<lsYJ(L@kxUgqbu<854%7W4bVHP_^34t60S|gC!c@3D0AUmf5s*R?T9oYt^^bjLp=HzFM^z4I}T&w#(z|wQ$Du(wCaCmh_NWJMp!cM73*^vdXPgv`Z&_tj%h#*BE0-mWTC0f*${&>a@q1r940Z%OGIjgAogOLCyAxFaimUwbyxCdoScA$~0qb=U@H$vNWSuRHJkjwYct)9@2Yp{;Xj%YmBvAHA{9gO*Ndg)~Lo=+j~FDwqm=HHV>p)g!RoRre$oki)CLiI<bncee20zY1JBA{gd3h?yJ+<S*zGLcfQ=JuM;h{Z1wCd+xd8dbKN2eg%L_5NEpBa4lGb2QNlnegpvoPsf3aRN)<4nM17``vb0th_@GomX+$Xl115tBqag!B$At|l%PMwXq_z1n+bcw6(F++uPmS+=Z01@ml14Ey_76Y4uUQrEE!rcG_?U*#S+C8u+I+L76lN)nQWoNaog(Hev*6D%CB(H_oAT$Y)~xf@Hq#bUt8u2&R*N;JGv~ipV;a`5tm5o*RxQpK)1>86YAwy2$2$(zne^6DEL%&_f!9+VEZ_yxG+i)YGBQ&KhXw{C0|WKgW0>C2Bl&8nU}pXdYgX#{_czrh<Rz-;-k82M*S#evXFBt}EJX;{h5SBtFYUgqQrBx#Rhwy;PTD13G8k80FXAkb^i-mTg0E~lOfrq)*`h7t{=L4=HQcLn{(I|RTp!c2cI_r*itW{(Wmu+_@XgmPqqlWHu`-1gxTguX$@5GGYph+YEf~(1i{+wSM6~34&-Ogt5lN;_$j3RZ%fPd_kK*E{q4o}q-4`M?*H&qy#@ecCtav&j*Nwd9w~BwASF$(BZ@N+3JPw_)_s_=6VDH@gDB|N6(n)U{d4`#xn#k=#w(&Qjt_gjeG_r*p-+014GLcW;^3pTmyq*css6s9ha&fZ3sqWE6{I-yTi{8fBolU57d|N0SH^;-?*?bkwX77y&&PjpDV4${!364~?5x<Nr!RI8d^Ewr7A>ZrFQu`u`X~v?Ek8}=7`|RSY@toMi>HS*l;#svyuV%5mRl}<1Z5d?q^W*usVofc6s$FU`rqzyg57gJU^=Zxab*(vPTBfzGH`5y5i=`%g))Z0aOw%-1lFWD3$8RUS6nx)$-6l&aNhOBe26ofeO`Pk*2l4UFI8n`F3(+=Ftl51bnmApZmK<@EYSkEmL|R!WoXt~=xa!-+jXte7C^ApVh_gnYtF<|s(Ix4%IFa>rAzj#~Mm26i+}4RqjXk3GX?F3`oY^gs6t{H^>M8d2Ev?#qy)rv}_8+2B`}q2fLg}p*%^D6db#AIpcUN_IX?cqKLOrxVO<|v^iR8Y{^W1lS<VinzQKi{DQI6e*zeeTRaBfy6+{b0-b+!{y-<&l?rwV)bI2DEkjZY6bUbo0jr3neA4xF8F`|J+9m|~d<u4L_2Fih8+xnM3DzF=fB+Rf~(BKj4K1*0({y1Cv*UKBSk<UP*EP4}PeJ$&psBi`19eB3h3Pw2z!3?lbJzRC^zxZxdsgnu*4ST@IZc#D)2RdHU|v4lM{cAJNa@#EpfVOD!IhFsHOC?VOE$=f#Fn@nUiNs)WH$k#o_!X-lk<1ZRAFy2Cj2FGK-P{C+qWWIyO##;dKoX)|~_&n@FARhh*cHu^R{@FsRuXp3-3vs3|42?VtEoeXq2$XoQcTl|aQ(JSTI@gN9V0b#sQ@w9Q5LM%vk!NErWMGu6ph5~FD5)^L2vRVqkirV{03|pWfz4BA8Bc4qOlJ(k7Sqsx!?Hm`NT=bO{;gmIBv@etDOiC4O0=NF0uD+{kAji|O0b}Wf)togwd-}oHq$1}uFbU8JZY$8U@~ys=i55|`4TFH1E`?X0tJ+CfB{OVP;x<Oia-e!Oe|1ANdzSoN+p=)0ZJI4L<c2OC`~JrCKQxbD5ao8f>H-1DlmC0_007e@y=Ms*INvA+!l6W$bO5r=JR&r;&&nVl$|_m(9o!G;NIAc9tewl*pW;=^Z)bzyYiOr0CtP4<fQVcAoc?UxgQpg`T=&}#imT8)GT@{%0*XYe03GowBm}x$B?EA$FcGxPkFp;g!*dkty;UQ78sB+J+IUnc4_S*o0QOn>55^OMQD>`hCjpC%g~i!Yq2{m#@1Sz(&bELXrc24Rut3P|G%X4hTT?6Y0Y2R4J@opFU=S9;_HcBwsT)(%wC8_Zcj*4<Ud@ZDI!PiMK+pg(!;T$6FZTwrjS)F#g?JU^1+!%EN5LY3#B^IHdactjBl1*n`x#!R&D--IvLjbKa4(>YcVK>>W#%N%@>SJgUK+MmM;&ntu;TP{(akPN^{n#R<*_U2F}mdr#9rCje`@;={#@ycxN+;9h|`ZA$~@lvq3phaojei#ul+T-X7U-zR>0#*g5ER<I`{RA{)v6Y?0#}I&V`cb_1F5tn~4vH%r+<*WNUmX{}hj_P)ldy+W1FSZ4ZKotHK#R)`X!;E64X>lJ!hiM9_HskI2vYA41W;)t>uRfv;+LSFBH*-81j35T;m1H<g*q$nsVxNZ|^!i*U{*t_>!_Z=77B-gR<`JID{^b8&^gi*0Ux(^=84Hv&|ZsRs~jY*Lnio80pSCwUZ8;}oiGkGW*&r$*IEduO_JOfo##Ec41%4*w)`~rRn=Q*7I;>M(~Q$Cf!XlxD-L1;SMn~)MmE{c^)hlVkesgT<S2XY?rjgecZ*c=|B<YKj@)`Gal4)kog<?W?nv1~EqI|jJ##CaX#vsswq*E6zyt@wuhbQcYt!oa~b6zknxL|X=mit<+6L_C`fgJW_T-u4N*2C(nU44HHx3w*P2!q7&Dh>Kazx<!$HA;#V`rZ;&Kd<sLC|5XQ4$i0zea&Qo<+}q5n=iE9Qqlj5}bWlFb4O%9nkcSAs!D<Y*i6iT__TpT1j<Jh$94bIC@Kih8HX8(k36E7jwntuVk*i6&SWCrd3<D!yo2iz|1>=&9Ul-ZJ?jy2!I%BtmBbyM8X<i3I9`f;x#+-WUjvzLjNVlO#ws<|x^$eSi!`U9ov*s*w@6A@~YGSp`S?kPVjb&P`OUV<RrLCS?Xx*B3sA+d%)mE(KOLf**(^hMmVV!+n>x9H8Uu9uSIhC9iutx7i%CLn630n&(ni!6Xg->?IFQeMkSku?qS~Ur0YOlSzezqE4iK~gXmy9+^SgzZeVD~E+S(D<E=oZ1x=4JI>TCw%M)pXWhwbeAMT5DFbREjM|ueIpC7sXf0cKrB<i)<XUO2xn!*kX5I$kEt&TL?5QRJ$WNukjYDkMl5O=B#4(>WlAdJ29=8rd2M~6hbKjBa|qcbG;Lr*24DEI$N79t{29a)*G^cRO?QJ_>d(SHghpZs=uG-4Y5a$Ye*~^%NC4X*;jil_`!%02P&nodVL3K8n%|^6Dm+AP!geoTr0E@CS2gs5f~UjaYaVI0-#W$2mys#|7vebs=oTZhA&M?I={}D%#!7-V!>ESb=5LEk>x8-TI+?Z8o*U!STGigMMSGsGdsC(>zZs`Fw4alI%6lYf2r-PlyvhJV_<Z2bXZ+SN)Hc@PT0LX-_!Y!`mXaOeDfz6IhXvI;~cD?ZsZ)vWr?iwD>g|q@cOxC5Z~aU$SINI<_81^q!33QhB$_Mn+{`=g3?kW9{|Ne=xV9Pd3UhR>q@atHe$!U#tUiawBPDUnI8(}d7%!-*n8M14&i3mHq#7Enoiix$<~cIT;qb+4en_|{nB^eVDEi~!l(P|K=D7JkA+Z)*KL_rYF4qXq3yMw?_j_cY~1+9q*m&eTz-C5am7%QePP1}3>zLD|A8YiWuDd8Z6kGaTxEmPfuV}UI^Rk0T(x>EJS)axHRhhiUIcT4NkCUc00AZPV=d(C$jAsqfecV1(}?6DkMm_vyhF}G)P+nEtGCkn_4P|k+xB9yXgjmN^I}Y9Q+rzTi+YE0bzWPFrgLqYty<UXYgK>A?2?c1m01s}I@q^1o4UTOS!UU8P@|Z|Gf!DY%X_y;Up{`e?sCyrYdO=)T2+<Sx>Ri`E))=jD;Hm~`E?^o(+Qi0gmhA4K81i1C1`*Os1zQsLJKg3fmUe7>ib!q7quBimg~eAn^`=$5JWd*Xt2TAAZpYqV&@J+mkhdP#4l{9%y1Gzmg$Ygjmcpo>LG~M5%+uuP5<pdj9@m$eGx}oM`Y(e8wY_vAke3eW5?JX5C{YU^$ur4Wx(Z#+8gBmece(ay-^HlC?0~4pE;AKJ{>fPTS$TlApl`2@%S+7<X#<f$`hk-*6zZumBM{R*YQ*oY{@O$&^apJRvrgMu2Hh-Ox{L>nIjIb%S<qo;%6JhZ8O?5HW*4z38k^YJ^!hE8I)&|qd0w@_nOzdvI8l$nwT7VJ4lbq&|rcOdeY@_eV8FAl=P}#YcsyA7ilD#oTnzb_eI^-$i3z{9DQLyqM7yK0$(32MA=#wqwKO6m5{cGWNR>;7L#*Hi+LrDDo*$v_#Zj3lu*sfO6+_5(cT{tDRO|H1{E7ngbh@{10qZhcrXGA7@+fWAvbL=NZ1<9{vx(TXY@9nLGPii`RW_-h@%JbgAxcKknmtby*NJ>BM+IQPshxSq$WUt4yG9b5+x9nLZE@kgc1czC`}@ayl(?Ip(c9*@*y?tM<LDFLr&ry!i|3&hLNZFd}iFljazislFED=I2(EoEu#dHbz+==Kp+l+=yx1Ro$!I5PM9P>acaWg1H>qH9=MH&TjI%87Rcr{zRpxp6qNz^!9Tq-H#|CigJAG6c{J36^kH7TgLVhE2#~Bm-w1NpbHn=Z{}jICID$O&+vX{8qXL|CaZ(l3oLq;&M+wJ~>}p{#w)Mi<y_c>JVy~pzHh*)!bw>JEa?bf+e?IMwt5&r|z_BxDXMZETvpai+-~<AGaC!)aU`4VwsF9ZmKMgk2$Tdhx1oPn<BmX#vAqQV$ZuW=Q*jP!el`Z6GgsU}j6kBJde6|INB$}G7+T-SNG{5~PgnN=idN~@s6p6l%`$GW$WKM7s9|E|zi7Ein+9s+Es28iwW>aFtZ9II6b1kRNi2!gD0T3ssYL09puG<#VxAzy?5*&@)kKNaCI_{f38|3rx;W9=Vt?CWb`6bn|x{Wf^4qGFm!U3b9^}b-iT&DY36ymO}_I0*nA9-r_R%aQ>_I#WRw~*H;uDM>4jcc?@Z5?r@zhYqre)yM^Xie{Zdp&U!b~ay<F(ujdVvoi!O>uVZ*F`SW`4XJj49hewhI$9g*p8g;alU4?{-yRYi!YKrij?NMEo5LUm1-*$4O=oyGng!cFB!!YS1$MU4Hq$0)7nJ>SXQwX4w!H&_`<;iECvCCWvoTWGNnjlp!5M&YY80C%!Q&r355_!GOOL3X&AG&YK*JZ8fIy&H(#w{*kannYSr~#tg);!5~>8HQv@Xjs8BLN2>~TOF!}#{R;ePoxwKhd*XL=sdv~_i=HKT1t#x1CTDv{G=ARlXTSEb$0;KtkvOs==4>5$};+zx!sNaD4Iw84<imEgrF{DCPJggYI+#se3oM2xqu8ABsh^ot}&TVmVdz$9nB1TY|ofMg;B~FlF0tZSIBupHI;z>+&aKZ^AI2RPn5<{Dwk@PL-9XD%-9hY+lJnvOi9d>S^Wlla9wzJyO;%P5JC}H{wDW8g#95r22Cx>E>5W)z0^AL_-$k*m`QwLtM123#r*JXFUz--3u6erTdcfPYPNijwJ-MQc+oQ0jh7uVQ(bs5EQ+mMjDr0+oq`GSNCgunyS2_EcmazY>fOi3}`WkM(sPACBd4wR<XfCmx)p-)0Wz8ymK4u_}2Px#49%P1GdHp?)kfuaAnd)3ERTPp8FZMGQ04o+ERs7wnW_Q=PHUByY8$z&A&Nh1*v5C{bNzB|d5q|t+n6}(;+AMxD5LXk4$9L~urI~#BNN=Sacl%H<z5UfD#f(T$hi4%k!1cDT}K`N{FwjMIOv;g|uOFp0PT~5#z!F3?e$ZmkIXiAU>aPx0okYKg>Mq+683hW`rFVojM-Z-VKLU4Pd7g+?rT-&>BfEsuhbyO}1a+#j0vMO;CYD^y6vlu#Fa(mR_z;%8lbcfzkDss`ZH}_#m_KzFMmR43=WaD0Db3c*Qnlz<zUlVRypWe-$VcdHH+8}+pHps_)d<}hoUemi>GtAz7TL{O<=y;kbq3`N=TPMfudLb>YDC8wODoeq~kk>^`MQZcu9xEce>+qiMQxTf%yp<)zYP5;-g4azZ@)PPfp5bK$gKg#n7&JI63P|AqB`#Ct1S}}Q#^ix|X{{AU(sC^cTy3snXa)3s^gfk>1YSUWmOZAnUUlF3S`*4RyVqkGc1wpTv&4@z?OJ_``uucr8jaRy`WUL%snKXO7+)X9aT>>Q{5l7Jo*Fash24@tcjr{{w+`rywij&=zSMGN!Cqdf9zP7#;f9g(uzw*L8{dYJQ=2a2VPDuDINuTf-$Drdy1yVPZJpD8mM<@kh0#g5?7TMK*?3wqR|?%0`>E9U(k`lPVTBv~gft#gzLaf=tiJfFYs-;EHHD;H=qrD|EUw)#>aaCRhRupHY0Wmp4YD{7qHy+4KvL$J$?BhDDIyZ*dJ=~s;!rl|rMO9)7j68KBD?cLnIcIfGT9%Esy%v<I4Kn<;<cj4tFrp0+iKGSoE~2MPX+SPgLd&A9v+xwAwgSe3)c{q#|Mz}zQGW-BF3%r^^oU0-gz)Ifj}M|uxSxeG_W4rpm0w)50b|m`Hn5E(5fiahKJ5k@lEv-d8B^fLHh6#FDddislVtsn-?vtiw=_aq8~@j*~I@UrSl43qc0E-;^~hSk!z*}YFk`*;=C+8OyNsQ^kC_mYL69Xdhh^t9`W;`KHP?eNm)1>UW4oUw|zeQH|0KLb<r6@-f=ol6vOdC#s(KR4DQ2qHeqFMaev;^w@&xEiEG$AXnIwP&3iE!k93WPsae$~$=;xL^6$d+C7EP{T?QH?n<HZ*B&Gbiyfdp8lb+gwV@eJ9R&#2qJ$Bwi*J)ujIxXz16SW#guG$_7%@)NK17`@Fvz?c|AxqS3l&o4(f2D9+MWJMRTJ}y^DWt9Q@>F$BCKV_`BC<o>6JhDR@K8&smg3nHDY1G<J1Iuay4X_{(y_9Hl-+fey*V3jleq#zj-g^3VQea(t$rKyZINoL@zt_=v8UMQt5IDsYHdcfTQ~nk5z0djF7jne5fKrQjq@OW({&L|-^bTdUQ_ClJ2djc+#2Ug(y!aMa$dA*OKMNm$$dF)0i439lv3=KJ?qQ>000001mi#$Bp{Uv#ZviT*xU!yWsK4Y&ZLuA5`-a^G6p$g$iTn=00e*l06;f{oDP-I3Q*lTbVVw|wtB3g)L2m|{yUBL5C3F|ovt5YJnj>^&wX7)(O)uJ1merWunGmVv~&{v0JqDQJ4jpBvB%x@6{k*>W8JT+YwnO~4P*3HBHg~<<4d%5KF?V!8!nnH+YT`HZGlVSxaUv}A0tlq5gu2*i%RfAGxaU%3e4dv0^{Ke@qC0^{EWr%d@)x>s~(E}G#F|5uzVtbL@|@pegt#)%hzPRk~z%$s%**fy?|A{mX}f;__xN$+*M)Rn95Q@X?Z}B7N@-qF2si3lLMjwM66=f9cWS$0iYNT{5DQPlb-)rE?V0Ur+z;_nHjIs5M{3i;`4h;8y(a~p`VWKt+xRwo7?dmy!GFN@H-J7<PJ!;DhTuXGVYe6hb%^@13lhxub+&>e0i3vT`TP%eOhglS-?xejm$4Z47?36<;ogz2}zE_4Yvu)J)v}G6_Qlh(d|w`3+%}<2s+wu1K|ye)w})2w%j`y`6fu&hfYtsEcstsQt4s#acl>3vaYUr+zc7=3lOOv7MaJkoHjqB<HDQaP<P$Aeb=MZRILL;5Kz$85d#u7a_+N7eHuf50CWY^@=?s)ZMZ0+i&uZ|Gd<Z2y!>FSz<RKNp_eD9&+ylU6+a%n;h@y37fGh~`<PjLZw|ySL-k*W*!RsaPu0#NjrTz%>dkdE`#g^JYUVv{a%I%+CpcHz%G4VAxL`Mz8gO$9(U(hqn9c#31+<MP8+fw_YA3wZj#d=pS_UQ4Ip+bDwLSIpucajW%-(MH8}UAq%e<M;I1eyx?}dS*E{vh`xb=Z-aOcZ&sq5UPuy3E62(m4<D6f#e`4EX*HS}|Q<gY}X7=bbK-xBOMSo3gRYw~(iNqQkauIarGr1-g8M2>UKI!G&Ip(dQ3ZUsPEl`c%+R3OgxFLb3m8|TtUCgar(DAt%up%j6NVZSi%7%w9*+7#Te>gCGOJV$C81ZUHKgZ9HBIf3nfh?t`1wB7|nP1Q+wc$A>z^wy3KYD~D|+;l$;Ro%Oi{e|Asamy*>$C^VArzrh7+MhTf5s_gsJcgP?_#S_SNDN(T$RK02ica}XS3IR5ELCZNI&7YInRqM<1EI}#!6PD};84g;i?)^)H9A|d5j{8Z!buZ~QbyLWP<grV(ikP>rn7V5u7T62S74Qq6@)l{#q~<ANKU8hp-C>4K8?^=%F_{rGF8GAY{SbX{GJpua?IAKqJx(g0O+|;K0smZ@^ov%YnjUz=izy=ncjVWF}aCD9>{aEwlM-Ri$0Q$_EW29{hr&Bc3s6Rxrl+*sBdYtg!-EJA^4{c!C>I7`1A7Xm7GK6PN`|p+sPXVOqP*k%aZrQMI;+Wlmpckj%`}>+)GGiCJN9ejJh*iiAg>bIgSwf!BqmDI+$~9>7%G6x=OQ?eZw+yA2MmeUMtWX_~#?q+vs6;TFDi6OZyy(4ZU+f*s(|S&}4ZoCYNhpvpmLT9|O@x)x>y;SZO5>NdZ`qmnqbp-VDC!V~NX_Q{#T#odcOZx?XdWU^nkQFUUi1k7`q;l=qyKFk6&PU}lbQ+NW}B(M%o50&#kT{Z$tHqW}*z8P1{|(517el>VE;>a8i9+FWU<B~>qxfXEC;0}fh!wEST6paZ`QJ7G0!lmbf{%!kQ@gOG28lByx_rw~@fGs*FRFUqYdWpe8N9f-i=XcMKKF5W`kJfdJi>EC~#sX<Lss1KkeoYS5Q*FS@T-7p0`7r^~T;^1`t_hg}!ZN^VsO$5!ge{FLp$C6XyJPZ>9XS}KeKTzvqad*7m=+Pg1ViPc(&(3;nxk&AK<Q$L&{hY^Pl3a_JM@*qD5x~MCB@3>EDovF<J-8zPMAC^VL&;wf0WNZEkb#s}*G60_^{N`{A4)ByuK|U#xwjoKPpS$q_f4{=Zp^WpK@T_VmkqyW&etW8#TO9M!}HzE^{Y6nE!YBa$T!}EY@v(vv5gj%4D--X23elswhL@QP^8XY2Y^k+Xz(WgC~v}XK7JTGEHFy+TDQZP38;%&4Gy!~bwP>1)#m_G5g`GDHU}A;fIsaRNNt&>vaw^7Dym(Y6}xCK{mC_i=n39}3y#6y^q>4XDyW*R(t8zsNPQCkT?pEZ{f)cN-7Wz(FX~QN2%m>YoMzN;4H5=a1kmwvaSoz7P3mS~r(%GKlv0BixjEBv9~mmDUC}_{elxz@U1gNBe&KWkyNbat-TV6p8iaDXl`^I{9I9E3J-|3O+O}sF)+i<{fX^20qH>c(W{+bOSPvNC`u$6nDL|_E7F*md?AsF(Ng65Wz|#TN)dEoaOziq>;=0~^3*yN_HTLeFv|m#buXG-{J-Y{hlw#Y+Eo|yFfL3Byp;Yl5fXaJpw;|!!e5ktiU{#f1@_?(X9|ax7OnXmusYyb1>r6}A*EVakNnF=<Vc!l+`fL?>1F>Qt{EaG*A~uZZB&k^-RuxLosijiBMlC8WC3fsla&a~$fcZl*KsA`a`LG%a1Edd&D)FYMdG`SA0he5S28qc9mR@&auWgr924B*>jWX7W9~2HisMN^zPlR;qPdNNft+4Q$o4(B~GMUTA%O5=aBx;6z+$QCrEaSx!6FRQmAz&tzeEscDvp=h1<O{1dRt1O^osUDy74;pEIt0*~Kl3yoC%9s<z0Bl{CyB!XN0-NE#>#e9@mTXwd`Lv|@!AcW`KF7hVdqoyISzw*6naN3Xz1TlQ79V;L_Zug%~Pa;gf2;mlFTt~|GhB2{JjX@YkV$(@ZRa0mguqxJg)vs<S|2Y;Mn?6EINzFt#<U(#nQ4lMB|+)NYt16>qH=Gsn&Vah}hy$7mXNPOGPnz%;OB$OKidf%YMngx!sDNk;M4xow3X5Wct(D;~V+lfSj$R@ppL%(t(heW!LGbqAM!1p|`$cot;eII-p(GSLnXu`T=4c)EWwC*r~VR{d$mtIC>ChZM`SW;kw>1#7Bt&Hq(N6N|z^RH768~DUXz6Plw6fuBumW<tZWWvoW@}KdsKaDsLBA^^mgKhsBe2ub@Qnq%jSV!3QP3?6in-yF`VC=Ho{LUwUwu3BT3S=!Ghp*5Es_cJE9v6duJb`DhNNyM$4b`74;P@Wr&SIbCQY^Wz^2XQ3pAl5F>>ttqd)7RCQ%#T1zXBUsM21i1(duRX$PGk3eI;--Ifyz5j`Ln5Oz0X6!CT2w#LUl9A1m|4S7NHiH9siXqmW_aTL->&Ib+PGV-U*)~9E{C;qSyr|A_+B$-KjS+92|#|qpD1Sy^Pa|<*PYR#b1b1<ebR|FZX{kuyM#{XHHxHrMT;bCOD|F(I^m42z@{n`xNd8@E;<f)4R3v0q|U-@sfp|GjiVlvTKvjc>XGQH;d#W~U5>Y<c5myY#}ix!i9)zlB9<pD4_y)q#gCL6#2$|T39QWcDgpk1W$%i}+){<CQ>1kIY`rX^3Rq$SR9}<0ce4E_(6|#=MZ!vHl5Nl&0LDmq_W7_jv&uYDW)VfS=E*H^0IpoF_6XX`WIT$IZDuUbp}z%amipZ>f&~JhRiIi{7NP75@NcJ0z%9Jls4ELk=H9!Kt`f$9_33mvo7pQIu<UvhD&g(BnT#ebkd&fs>t+rMr&al(Hl*yT-4R}`@VLS>uPZT-1wGYGZxZG(Ty_(o*hWg;_|2v^#PeF+s=z8?ZXjsAb0&Ekj8KSYbo?_?5%tq0;#&f~KV1=kW8XN(TdsLfy(yc)bdHj*!4`3pAhj9)la9lX1HEbl<$l<o7sWXmzMi$EO$e$|d-djbWPq^l(3rGT{{}haSf^X9)VS}pslGwnoR3q~9c4ycPebi((4#`}t3d_a=gN33^)Gs7vW;dh9Y&P)t*Gv`-@ciw#Y-sOlFS9+bgcLk(@A`K6lBY&dw2k_!*G%J%*#OqYV2PB{;vWh_#Kw}Tv%Y2RN*oij%gjtKU7S6x!~?6$w!E@I%Z2}6u9FXjDckT@#`bg0#Z{<#Zqm~wE`&gve9+%N+ncW`K;*FH1vUYu)x`F`4u!+mfvO;rOXAq3B3@F<*bhNU8Cs+1Mi%Bc*qH^F6R<Vs4+gMpgo`uhLfdk`mUU6_5n?R9y$hdV;czH5c4VuT_-6mBMX<*Cx(}GN*Z}KHP2&D+l#2lt0T*DC-KsNPzpmmVO1%!=_;sPeB)KhnBQK<3?KnQ{lmJQUCY&Z2u<w44Q$hosFl<B1(UUZnp7d0!@#bKgUEf|Vy@w<ufn3A8dwG+mR5PGPKr&W2KxS}$R<iO`XfTATw9HdRYoI;S)}1zhml|G_z&nF+i$OublE4oFZ4lO9*&m;5aQwEr7EpBM;wjMf`-(w-W2fB24+!$GtLKwmP9@&XC1}$bpnw%sJxs6Ihh}OLDQ<V?MCRo2T2n}uvl!NS8K_O%Uj`CmNOl-N6P^9^EUP&bbJnceeq*yq46AJIsGw((Bz-{nin?z|NKYS%NGlP1gVg(+8TeCtDJ}yBpaZ?TIBpRi+;*Y8|*)+EpH?^?EsrXbpdfhZzSgIEQ6-rt^a#`*TH+;i<K^A@Y}DDQI6+LO?%;kIRI^qU*5V)MBuF+rRrTG5ZgC-CsrWs0Wx*@LED1eFLyxOUXnk`?ubE*U^f+woD4OIG-@Umb~L?Wf(RD8r5&RpB(zb`w8^GB@yKRVAIG02Hl1V#fn9Ku{A+9k0Tf#5QpE^Jj>eY=o%8pC1PFL=b2P17Xe0=swapb2y>J4W)J9V<;W_k1Dvy@n?L+>23OgMgLk5w1NDUVxqCF)PCS}#X|7M38CqHz+6cj)FHy>qD_ww0v_bo)lON5o!tt8qZ8wBp70J1XYiG&#_|LF~z$_Y=m+Od>6kXLxhWgr9eiqF|%AIoE!s<w_dAW+q@k^ZA$kSeb)8-45M;Ik5b?m6%}W~EaSc0!}VCkbHUG<<LY3#%!?y<`*58`ga5-U_PaPnz_GQ!UW$!AizIs2oyr)9J#q>q*JC!677$BwV`fWS4sjPgbD-==fa5Q@32H1(MX<Cg(L;n-F58ACZiT_<1i$TgZHUv78)CvZ%~vBLLJ`u1G*~CrKe#<Qxdn1)bm<M9J|ArNS?vG;vyKD<z$gwlzvS0DQ%y+j$J;IHOZ|Xqhr*Koqr#zMQE@D!$jLjr@YCLKH_<o58hb+}U19gIINc?i8U^2^+a1&_PFV;&fq&Q48{eU`hUs$~jITqlMfCGB9NAOj|%m#%E1P(y2>&2Z|V{C7MGMOTfY$wo~Sy&AxZvIdTZ=jwD_MN26PjU9<7HG~N4lEu=fW16+umBuzxMjt*xpqFgBWhO)#Re+bR4?t$Kj-P(-s0fDAQer1yfyxjQ|L;`DDNi9V8oARY;rmlE0_lGK0j^>U-C|Q;M3$Z*@b}xI9pB|N`75uo=t~DSyJIEn$UkJ)WBs3vCW%E|d$blUJJ=jPGdy&>IC;e-_QgW^cygB>DP(%#TQ<fu7`7Yt#-bH|pP(r89iu5I$lmNa$;R|S{`r5xK&gh<!3{g)8oWJBfgEUWYxn?|gIli^nstjvhvxJ6AOXGw1QMFN;Q~)oDJC|?A<9y&+{5kcg)J67=aLvX8`M^0JAT#htCK3Rw;&T-iJ?fLnJ$YOtN=G5+b>^);$KZEc3WPZYW_a=eVt{>q11Ym{`x#UVnu(!^>h-qL(OM<UJTgvlk@v+h$X`hEf?;G3Z*6X<&J|zl)e!9el-d64%#>*1^)d))wE%6~W+D>Am7?qzc3VSjw2V*lt5^*jR(^#~`I(Vx%kfy60yE`U_0epFSp+znLtrcwFe*~u1dHm@Tz4YtyoiQcV2e0xH|D-PwD?N9s%FN8BmUj%23&zafI7+V$~=O-{)@DoxnT~c10*(3d|PNrV`Ik_vD>?C99c0c>gKdGi3n3H^;=SLdxmzhcpidKwR$vp0U<rRiQ=<cF=u1H$N*xUJMRg*(i+yn-*8|ZS}o!^bY#Ecnotkot}yd#Dq%&NT|K;kF*Xu8`U61Zjs4x5Py7{7sAbTNSon~JG^ejwrC#GWixOY8B;4p-yqR?&y+$){T8AZh?Cjb=6d#zat#FuJN_TLtKqv5#QFjiEpo5G`I;^V6(|?ICrDzjUR{a&Fj^l#d#eF)d^_1!<r8jUVQpQ;}IXGnr?vvCcr^ERE*5dbM>{GGP)n!Nt)zHHWLKC0y!5gEr1l5gG1`k?NGTzU(U=gqxMpG}cl=@|_72?RWBc@8J%?t()PLD0z@r2=*ZT4AV`IH7uhu)uF7(`p)l6bsLgOHXEk(THUF?_8fi5D}(aDZoOE`150F99LBfNFgKbV^c{z?CFOV8wZ}tA$3JzFh9ni0orDE|e32L@NY^q?>bof9!lB2jv5BeHrIlL$IjV-sfFCnx@3IZ6R3!f-%MyG%U>NVB||<`R!I~ALSMcoWF^GLu1G~xjY{t)urzrw090gJz4MtCkvBGPZQssn-(_~!Q>~ZxL*)%AUJ<kB#|-C{J8yO<?ZGSTipu*^RC3sB)7b0=lCl6vWg5;lXN09b)s2SG$t1iw9Ic1)I|tvvj(aVuDbY3iOmZ+%xj_^&kX6LK%{9juPE;%jU$JqIFC-d>6v_ZDQ1}?i$|COvdI*`ll652bjw6KouZ8OP#Ffl%3)TtK3I$vVOS#ENyBfVjq}Psjz}PO??k6lK{Q1(lL|AkAk-aYd}m3iT@Fc5{V^Vag~e#gbVM|1?5wl{4Kn<3(WCG*#R9gn^T?L;<lbc(0jNF?Tis0=XJO^xUyhrY!mKP*$*(G*(PJ9H#0V1TorDKym~8ss;$VPs=+*khlYNsk$IDFyxKMb2G>CuKB{;&c5xm68317Cgd<;?VO5dSF3w+{3{^v-Z1A_;4l!1jh0^230iCm+`f8Aj_t*jRBJ;Mh!-cuqPy$_lxnHxQ|ckg#jo_{k8?FH_!KE}1Z?-GcQcM?0rBB)e_7kHfTU&84T{;UcU98kCj61I8N3K67)gUSj{Iall70-=e`2q34;WU|)`!)UOtnCo;dL;q%wHojP2f18-iX^jSnWs4b3#@+e!$j59?@nC)Nl)KUdB8yNe8iwjH!`r=#3@CyT<q&BmwK9|n;M#<py;?MjL83zp69^I)Ji+(@#duIeZzGmBA#<h^n8gjOR8o7fw1A=#I>kKaa*ayl(IGGhEHaAzGbgsRxG=bdQ_b|c&xUb5mk8V>KLf770KMDV`D%n`=-yzOEfoF=S}PE+nga-#I4<&|2rMSTZAZN&ih1cSn6B90u5GWZoC%D%uA>KyW<|c1<|f3NpZtyC#^4C1Ss$zQcLAjoFu%sDffuLUf>J6zx2*LZyFDwWi;*xyJ7v=WL?<nHou*OdbXEu}b&a^%t{w=V&!2FPS$D(a0J+Dsn!@?Zq3cexXnN0ryz{zjHoMJ`yV(3V+@FVd7GI3kRSK1&Q{4p(H(QbI?#gLX{o^)hc;JHEg;4iOx6wmhP6Fkq4njThC>A}0jHjSRIHit@XZqHBgN=u0QN$lxVLV5mMJoDADMlyxeB1y)vUw>OfrwV^20rk>g!FexG7}X)l76%@XHe`ik7I6&rbbyIxdn5bXnDCn7!6?IVUKiwJEA_8yH~>Dd68eISk4<E@J9n>g}MTIzi$vM$UqQy?1@-r4^h-F<3b`s#HAZ_6T5fsZn2fG0mXY+T?(T?6(6{x`$$=DjvEm{ne56c5!1lXQ~zF~Qumr2h`E)Ver`8EpP<eHmFoR6g<w>!uk%JoGY7r!MC5OMpxI0ZGLo<Uf|b#dA$l*@X;*6vw$=3hI5*-Shx-*)zl%B0j$Z>Q5rqBSkMTtjr1ukNN79yJ3NZLoR#1?WoH@gohkwI3UOq6233D$>=Ap~w74#&QR*8>tnDY-9(_MO{Y^)foo<YRQE--{<XfZvHCv%n^RgZ`&;1y$@B(oyU2O7mrxrO=H5%Nr<q~{te{~$G<^MvaZP7U83=2-$vz-J}+&KxDM+fR~XX?C?`IWq)vpH$}y&8wC`_%IoVE(7v#01f-(7=7=~AQj;_LO0@W+;N4@*bS+U#pV@t)V?c2ifIiT)Q3%5_iptdTUT1Wm%*=E*x1;MMZf=Q;%uDR8l%}W#Ww5J9@)9a$D9CgB>VV;d@p4VfzL@^8w4Z{u(2Q6o^dWG85vXxk___gN>Gynz1{4RfU5uu&gvTX`milIpmdp=<532{C^MzjM?>gwezlPb@`4WVLS|o+dP?pkh|ZhO)5cIXQv1NYMcmya=9#9WQw5?#9aT&H&F5VPPZSHDeT>-n1k}x3IK|QwD6o0gu*_~X2s@2lQ!mR!VU8J<x#L^wcY%_wg`B1ny>p<aqI_cwe5+K`G6)oQ=j(vDCI9Cvs*aCZAExEqHj32^;OZRqx4z3!hKKIl^%ojyIEEvN`3N{LYYT^2$TtklsPIgO%b$QLtMn&!%*INhB(<{1=nIY19Q#SF3k1JfEI#h3W_a=DQPu9NuHnVr(A7TM(j(p{Bt6$O8>F*}DDhXlwO}zrmm3R#fG20>9cFmkumufG&kyc2Fk%Yz#z>e8LidCKoEvLWs-(-bn+wn~&<mhH&5=uL=)$T3Q3Vm=R4O71&6_ZiFtNAN?w_Lx!k_Wl`lSi#wk(km$yVeW)Eh!X2n=A@QU4zkzGgp*nb9D=wxm#}Rc;`x1uQV-H2<0gZ-y9r$POwXMr690PFn6PEXizW;NAhMU}=K7JaL?qTiG8|%rJfWe-B8I?=Z;Aq>PDm8p%Q8FX2m0V}{RKw=*onXQCaLD?0%R2V+Acgye-(!;+rBrb)%N!2+cu<xsER4kFc=k~oNF+X(P!)R8%ZDIAuPD6-)v!cV-KmU?OfP)!dB*i=ESGY4pn!a1bMXQjD)VJBewOIEDLMjeF4DC7d~TuUm;^r~FI&Cf@lU}Kb_Cchu>p{PDzVT(!Wq?7iASoR+&o6vgIz6l45NIBOx`&ht(gmk(11RNvt`Quy6g;qfww`lFESkC|fNR8ndP2yOR-%680ta=q<>0v;g+df8W&CVuq0BG;ODe7f_5VKUB(vo$GQx9rG7ZJK#vYBaJ9v&bU&Bdg;ZxW84NTrg!-q%->s-VY1=0=ynCgtv7sf}fuFb%Mab5Vj+O*$rsXA~5E-2Y}kth=1*ak&BpQ2+w0tfN5}7x<<4RK>AY>k`B%T6~v>C8G1bUMgi=CsPCO%rtbImpKsZ)gBGcZhlxhvSh(k5NR-gXEP@_9*Ph3?Jd={1^ZTLh#O5lQTs%Zbp4|{4W&O=dqk|(%IE2Pms|+)nV@v6|DNQ)Nr{(Hn0W7RB8l26)e;{R6lWoSBopr&R;`>$!X7MnQgGI3sMhG3aA$4M!QYw*vZKeMwH9Su0O=}oC1oG|X&_%+ByIT#jJo>;Dr;@<@TZhE__Ks;rW;~vTmkt6*Ueb8+WKm|a4iC`Rv<FIL1YrNJwE?h09lYY<6_Kl-Wm0)p&yhdv~+?*!q@p>Df@-7M+em6Er_#^7zU04iB`M?(y-X|1#!c0e5svFnDFfD=hW}`mcX#3)T-_Z&iXCkc}Br#T#ury@E|1-VU!pyCeYR(dP$^b1=upCb|sEc$D5xvGIy=eksq7o=3&7qE$+mXcph2ovl6LUc<x5B7HzHW7rWLnsz8uV072<QtaF^uy$|~MwL4q7GdRqP6J*@&pcCkn<OI4mCs2tJCL2f7>471#I-fN|?|9$=fl<5^i4Dc|PCH<bTmybYhh*J1AalGHI?W8C(|WNJs|cTwlH+OK=D;(1N|)GSz>8Q@F)+KwH`aQw{#d=_p({mRDL8SNdb4iUY4*O55>l8ZTpH0ls%(Dd0eSVpj1jKt$hrWa->%ZQ@AQE;m?o|QwUdN4(;`4jBSIladT3hk-%GdX8k8FY<;vOV*zTb;jd)N7K4sdS5*Fp5v$@yyb}cRn{(6M7HN5d+pLE&*RC7DE<dG)_DLD)BiDH0Q$d6!Q(&SHn0r;Tx^S7MHBJ=a>a*KNhZK!n4e7jz6jnRh#jZ-eX%yOyLxsX)ydkH_Av@A&|E><<;Vj1{_f=HovmIDz(X1rq-*dKu9)_G7Uy~<oDC2zsb4t7WE;7B4nv+PI{-)2pv`hA6nE=?dQ7#QV-jmRRldnjfS)b-^vcf5ckj;3-kYXfp_RJaBghgLMOXlyq^lLNQY;7hfI`e(rVv=Nbug?8n;DFb9#y)5By4L<z6Kruh&d`)uw(Qty{1`X)GCGO^Og^bucH-nrIL+DFWy{EBQKTAz)KS`;h0&qh~$@Y)J1N(}lW+Z=N-w6fF;YrP4O55u*LUM4eS86V2nw?wP>9YkAXnb0*<rIpvXL3q%z<~M|DdIG!PS4P;RlebCV_(cXUd&is)6xz8l}2MSY~YedW@Hu-+!Lc8cpMNqezI-~;a?>bMes#n5D>nSYmxXVQGq4M4iOPKh%H`nD%}$M<e!Xg<itqv2ouDr$8JXrnj<;vvO;)c0Sijgok=ldxk5CfbR%XI+JcsxvPRk!-I|M+DRlRjj{)(LG?7?ECp)~I&ISO&*sb*l7=toIGcZ`?JWo0tLA|}Wj}o~xFJKuDk;-a?u=*3+AMV>Uf<)X;#Nc6f)v@7xHuqA;<k5ySu~?tH*kDQV$meKt0|C^S0ik}f*4UBtA1=<UD4JZ3?j`%)yGoZBzC^K+xTYZxNckF-y?n9K<*bWYRRh*SP0F-l%07m&rpcsXv^g0^#{B(H9%3MD6vDI?g`JLj0WkD%SQm5T{WXgBPl3)80%W4r7<HgPk(zE{UZARJSZfU0HOGsWA#7|t$Uo#26_X4ZA7tjSViDG&b4R?r&n;>>dT&umAeqJjerKtUA36Z>SQmZ%@6G>bX&zP1n?4T9{AxxtEC7)Wh&xysfM`xo$OIDPl;vm+PwJKdI%FWDGoxYu!vCXD_9s3p78u)aFWYAO)F)rkB(5FRz);#|=BBH_?Cj(z{?`7{IqB9tY6e4qv(bu#P%wqQ%$>nq90yvryy_~Sbp{jCPx{ui)PX%@zbD7hKzGZ+@4j4cD`unJpy}h>ZFBjfwKli19!H8&POwETFSmTsbwAy>HWE7j$01Nhd@m_XR`9Eh*4Yh|9-JGREJSFkmzhj_5f6Yptgh3`&n!$I{CI`0?I4k$xDr~XW{IZ;>oSOfEFjBZ&~*2a_p}-V>zsDVP_!}pz?%W1=KZUA0p40}k92zbu}LN5I8*r)V#g4YV+M9KTjHO@e{SJ%1j(x-@;zmNij^nvRyF6KqDT4!f(W1yjhT6dpl=eJ<<S_d1}He-I&k;m$GrqR8BnsmS3pp(j^|W;1N#!e>CUq&V4NAoM$7<&7$rNZugjY~#u05^s+rc9YxbNDnc`bGS0-cQc-}K{W^)$BGa9bY)Z>J2pqoSl9^e5{F&m;mM(p{+V#N*?5vDztcbHF}P{Rh%JhZ-)HZQQLz<JP13Ev}NT`Eu2@^tlN4+FQ`kTB~cSwGOwzQBRx%;6f8vo>2z1cur$A{!~IZokh+1xNs2O;<*BZpAk_2xhV^pU{kO;xa%R&?>9_cY|7>#cfME=P%l%>e&2wpeJ106W_PfjO4C8T9>U6xO{y5Obg+!8{7L2@nC-#`ql}fV&KreOI~GJ_5ja-$Rr*kZRPHMapj(b&tQ=DN1I6#U`>tlGei*r)7g%&v1MG*@o2u+<1?95Dqc^-;P1`Z?{tYzInA#0-vktfwoq7r)Q_k;RmiGw^bB+ahBC9u1)Zni^g%-zjAmlz*>L-Vsnq?xuDOH;of<S!NW&;W1ma|t7MR$|<`R_S9$;-srPDuD-Ig%<VR8gPef{oJ)im=~5&Wsbewdb^LWS7-*=Uw>zKEtr%%r{L?Tv~o)3=->DQG{Yov0CA^4#P^DiYtsENZaCP;Gx}5n8C;2|d3GmF~lK4A)OTzq=j-WC!3WvQR<!{RdF50f=ROrb5DBUNNOj_uW{<=o*}PSfi#6#AlA<7Tcm`Co}cB$D0(G%0roSs;ar~Pi}%GkO~e`4N0Ut-)4|e-1Us62kX_Pjps1s2F|{|8(H7537&8b1jcHU%$DcTCnai|EKrDpdw-(wMgot)u^Qa<nqeu6=a|EUZaq@e3M*15;DX*PGK8F??P`T4f~w{?DB^I0a0fUQKJMacmR9<14vji~YBXSqLW*lKQfAV`@;48Adjv2U?UE&9asgd+6BWc$c$xxOemYKTr4H=%XYA5=+Nm8=w+rtNtOEtL&XzspX;0+c2D>yy7KPqrSim;hvA4=)5|#(Vy-WERgv^{S5lmspg~ad8rTl^c<yf0sMvy0G&h7`H>Sz<Vk`H)MRbwVp>330XJAYkPXy(+r7%?l%d!YcO=`=PD2Tz~LcBQE!Cc^NWz*|)_Dii>~WuS8rs46jQ0&gc3qu0_IRDT5*8m@mHDbl#n59uB%vFH0wSs@<S4VJhRg5k;!wQ7L3+w-M1xp+jM<%^4c)j{fx?vTvB2<L*DDR`pdf%wHtzXXh$gRVmABeUkhL(t?1Be|=ajJG6!SVSJj6q28D&U2SGuCs6!Q$7rEW<`vGq?kNi7&J8>>cL=rGh2H`+jy24!H?;Ug-fJh?U2kvlPDCKNJnk&4u#R<gh<iA%y6raWP<VlZF2cj23`g2W=_{sF;);I7H?NWsqyC+wrtDBY459?w*+}@m!DAuCX$+6+FVqv67!(pJXTa|_Ci`X5KJNlG0q3X0{zldk-^2@P-mW-eA}CUk5xbv=?h=PepB(EXT)hnzyhfG5**q0Y`!_d=4$&wvllg*!c8@NHgnv3wD(x^?J!j0e>^N3l_(cfn*7eC)~RiW1?+%(j<Sx0>}oV<sM+;hW7PK+ZzZyqZjl94f5&gb9-7I&p!Mtd>Wwlp<7Sq^KZsB?NM=yvMRwBYzB0{g>Q~ja>gvBK9Uo9Egt1U-8=wV?o{n-_F7{jaLFAro+bqV5doqZrwvSkEV2|Lnzje#r8i|B|_1E%3gO-v^7^9hvWN#euCmNkC7_XE&0+Mp+RD2rT)kpi20EM0?6o8zrWw`&gs;S{Sgrg(OVDv{FVvJRI|8t7WCt<0KYS6HO$Rw~)DlCnv)$)BcoAagUf*k5AvRIhQ2}z|XwA<vMqF(riWHo@7RiT$afh?p+oqlY)fM*<j>~wxAxkP9Kpai+2e6{hmd(IjfAD6s!IWU5{-(|r2elujd9JA#ZkvK}tJUjDr53@zZrBDOFXx?r(;fbsT&mxk_Rk%XLv~G3_nnvqA1h0|;^i%BLwJC$J#|GD=@xv__b_gu7a1!JG@wcJ_*u;d`iZ6n-2`Rm(If}EX8nV)l)VSujfpt@|0Pv-_rnCyTN@MJygD&wiTdA9o*PR!{P0jlQ8@Ava&7OgH3_>uV`Y?EuShEIW3_?d&Y;LJJk?k#-bHN3zc4NtcNf5Pk&BrZJq<27UFNricb~+cdAT*j1f%AN5I-}!;m%iays<)kw7#({0IW!Qp2I2QdB=aj1RxZkLynquF;bhc3`ITIXgslk7$HNb44I<@`*mBAKoo+aSMj437Ng8xn2LqlD4A+RLjcc8*oSK}ma`AGWFS1R$B}Xq_QWQ2AsiqLl1XxLlBUU}rScaYDIs_v&^#Ulas3sPHxX@4v6N<{Rk500X@xsc^;_<g!bYL&GhX#x9Rgw>XccYiYub~gxce=6eh^T3cqV%CeVk4DXy7xLBx3cM!rcgTxSfKZ&r}l<@x&89B{z4VD;QD=E%ps!<F~t~05k+I{1w)SzoH6SZCQETxUOS=Q@u%b_G%G3bfK75wf2MltXyySmFdH-~`pKBO<Y_<4LTGHPyRg|o?5|G3@z*yetI-`}O<4L%_A#l((aR-(-?R=eG)D25VMX(SulV(^Uq#P(JK%|)Ad5cSH>r*>5w2s?+X^Eb^fudp{c}Z`x2KS3tqvn}Oh@DYzcG__&RL6A(SRF3L#K^)nxJ;rv1^^f0y~E#w;)_}AMk2cLebS<ZIXX@-h6<2M$lAI?4NThX3nT5fCN_wQ41vza~h(lA%YlsXT>ljedj_@y3UpAoiWN5I{NNNtas3l-V3h}M4?-qEzLAuh7iFJz;Y#~uHGDc{a{Cwqa_C=lt^3T>Cc7@1sejxu-rmkgaHx6xOy1#OPkAXeG3WM=!1dvLk%v<@&Qc^IYR`_aKe}OK*6<LFu$`-d&H#&jcFRfJi!CPAT;h7HjMd>H1xy1?xR9n@Jk6{CWI2c%;S)06m7FsF+p}cs)4QKO;NU?@>v0`kUpc>r)__DZ`h}CfjnBuvWPrz0SEe&f%$JXQNYPLfV6_DG5GkN(uJYE$QwJPbc6j$Z6sWB^*HsLOl?~?zCa52462YCIvn@H5sB^hgrcCoGqftc^~D34UF?bYh6U_*065Wx4rh0XXv}jmp)|!n6YWt;u9vXRlnZeSSb_`gT-BM_ug>6()){+ZKoWofk%IbRX`P$T3k7)^7E8AtN82LK3WWGKs+w(z7<XbT$wxbf4jDTkcX;49McWW2JcUJPcPIn|$U3Ra+A?6_h(T${P_RaXF^hl|A33MHNbWhdh&p;}DzvMrQ@3r8oM<LFBS=BJF!{Fy_5X$`m2VK$q3*V4%(Y5>0YcIlXai*0_l`oG2l&njDgfer_WPu&H_-$}3J%4%8l8H@&LUIPN|4-!ouriDBc?hGbpMhu1-1q`mc{~XVfmdf7j4|d9F`M=pvHNnyR7KR5-)}4MU@ETMy4hCV#$_9lG8m0FFT8f`*##Kyub=|2c+V(-fH08ODAI*bVT)Ds(50=gZ;LrhPm3~Wb@4oi?@_gn>w#%7iOO$E=WaDxo8T2J$+R%P#2w3GY)Y)-%MaQ62{xau|~4H_aUbw2P}rpBTJrz{x#Ba^c}$K^ha|P(@Da$ON5!U4~u}-{CXEk>QEyEgo{B;*q{}lNt95JOdKBXit`2_$UI8a#&3*Eq4macAMy6;PhL{I*oHBfOJw_($4(pE`G7&hg)(F9NTrC<DB!h&jOaK&;nQ1zi~#s{sGMG)%+E#EFcUJ|bKvwxvUqba6RS8a&2qFyW3VpLaLQqnl&Hj(JKt0#T)#2LtzU-or|rfK7M2oc#{g(CPk^F~!*3p?&b5ip_)>cLOi&jW3Lc2>vJZ!nu@RXdk3IZE`0}P5BhEQBaln&;-|a?s!Nz#3evZ#31yF;3t_A+?#N+1xZ1C1tppB&~&D@k+zE-MyeP`{xVfsUaOF>u*Ih{1e1zMdi5NdBmRQYOx8lKC^Lj=vdgz;Q%H$zKwv6(hF5xK$BykTK3epu;Q?`W6fQ+MNF+8rmennYCI#jr&vrjV#=k-+R8Lte=-A%4Z7CJLk4BBtwc{*(z#jDkP3k)9g*#wa#lBj=JvcFR$K-E<b64NN(mw3Bu3cYzRrhQgWJPB?_Ys*qME7pUKh5l*cu(;4r~CE79Yin$|8DK4}z^^$3?xDF!ZJo+vfZcM_*p)lke^m#oMZvHFNc26CbXS;L9#E1c;gOJ>uSb~KE1@=%StlD@Y4F1%B1{=@@dKe4MJ(C`tWhQxm4>Sk}!i@%IM;&n{QuBG5u%=TsCF=N1l*?dJI+%y&I6yw~{I3?x_-lIt_KqKInEtWYz(C&4!x|V%kcpKkfhFbkSz)UmNajXvl=Yds_&*z8lcpRTJ;Tj?yVHEKH|4-#T*gOdX;lC5H7GimhprzLuIkd-+L}j`{d#IfdtD?!xo4Fc^4}GJRH6@;X%^j_F%j>n*``{AyV-@y)R@-Gz#Kj}c6KTXtA&1fOq%g-j>dGJ|G<j989j@;l?u3np?h8wA9p9hgu_aBVCuq<Lk7pDBV)(grJoXy0ouEAE*=Y+LRda2k~#!w9F#XG9)&X*uWp3aDQc3v&Xy=rAD@|B|JDX~Wv~J~D}#(=e4-6h1jJ^yS3Hd|e?_~x%-Nm7b|=m3L6(rsCG%f9U5mJ9&IdmW8J*_RSkof-MGZdnue4!OIVz-JL_ZtX%a6Re#^xpba?b**qZ%~oKUV8=14a|Xiq#E^w9A#;Wrf+Q^s3CD7kR5YiDA)2*Xp^=e`#l9Xl`<4XjDY>08QNy&ip~<21VcQ-!9U|zhmKCccmbyFTFX(-~nB`dl9%aWMLcVFOSla^+8bIs4?24*oOwv_LmC{7#w2S@|hqUakk?f;G5cUC_biQ<7u@45V4;x;eiv1^F#**m|!RzRlxjJTL^mv)LIN@Pp7hjYB-H$dAuNGh*50PIftWHO~$IP=Kq>?FBxB^kQP?XHJHLtUo~oGi{U9Bo{1D6P%=|EK0}%Lj$S%{xN<!?_zGH}*HW5X6U}Dy4<?s+xYDY{oA3r|;_R8EvH+;2c)UZ7H}jVyfNHj(u^*dXJEX>NQOw2^_~itkBhk#~*o#}}2Wg={hII8fUdPbAZ)=22mo@(Rn{DlKZAJP}z+bUJ5Ixy(Q4;2Ch7hh2+<tLJSD<H7w$|%o63$O;MH!xp_rIxbU>=Z`)9hd)y(XN9`4?8^dW!w_8_^6`Gn^fKK*(=;GKyyKv^Bx>aonJqr>qGB(`j8RdUuSN;<L>7)nF`x-IX$p7Qcq>WfOW})0=+;TxAU=iTm{fUaHTv8s@|lCph)z(w>*zR21kC`jKb_)?)FHE0JsKfB|KafO@gi*gS{N(aIZbjEH}IiZ^3m(kcnX0j|d6%o@Y`=3c62_G`%sby#2G$#&1<N|gG#oY@>6(ya$rzIU$oqQ5s;v3n;)fdD1{$j5AU^Y|uVk6Psl1>7w)c#Z@HrH<dZR*TF3<cWdthPZUglxf@D$(GQK2liXvEneHfUKWY>))EYxm62YLn`dBd$96m4S`BXvQv4P+Zq-wDN)qif!pAerd@0rNoyg;DBxNvB#b5Q)rVRk)_sJb2>udOhwlJBeOBDiJ;!wQcT?Rr4mt*?h_kFm`oC8Vem`Ap0YVwDaG~$v(=T%UCTw<uIl|v<<hB6!JDMelZ_-0aEOKNrl_}Gx#x{iJs-9!clW#xwelaSp-BZ586s#tGaGK8fudTBD=-(-^7MKB4(ihrwPAA-L$8lY6d%ff?&<Ii-$>~|m+;~Q1KW|F?v^YeMVp`BEY=n{~sI7p}tev*Zxme!~zHKv_y+V*<=<sNU7nP-XpgYU%sZyGlBqN>^^dX}Ul8s^+c&yaH-ibAv_Q3E$r^60l$rQ!nF@SCa!!E1giZrgHCIVpFE08gKB7lb`Za+pnykBE3h&r#uYos&=M3mc1Y&~$`6y#f+aJ4tkfRu<Na28CPDI&nJGBd^yPs>^eja$hJ?!=ddK1~pEDz=w~+K)m+dsMA5!6a<>sE(6*GEWEWXi}hRfvc2bL+?1=4uG+icjfa2NyIY#|x$&*GPQx1-zbk=JgK3Zf9;*~6`J3B{&GYpeh8h*}_81zi5#NgjZfC$CCpbQ~AmZbPOx)c>^Y#vJwQxn+(c9IdjAW8(-ni}!oxeJtEmwdo?Dj)bf$<p`VwTQiJVz2b)C$9Lx}@S!H3~LINxHz2)F-<`Q5Do6e{6G$EBo?J0C$Ri)+!m|A@sp}rzC7CpBgj7zjcW=gGb2PIdD#*`O(yKxD|QiX=0@<H3!klSXK~*3mjFY;dMCU0R8$DHocK!+Q5%5r+DAHL{XxdOtgK*?dPP9K`$oyQ7^%Bm-kF_cVj<3sq7B70Z5hv3GHc>OKkbomD(BmgGk_4564ddC<*_Q?-*}JWHNU#6_Tbt3GI^@q}2{9TAg#@JFEmY!)ZU*_+z#RE#v!|=PjMidw3<ALlKb%$|;2ksK`l>!bLN#+gq2Rmn+1a-9IBMAE9~%@$x;sP7s<2D2jNy6%uNw7%2XVsS{*R8t=p1l2sPIVrJ$Q(X$TU%yUw3CypnEwE`2MJ3REk@zhKUL{g;{um*X2I1Wa+$6;!$piXV<^u}v(7@12SZS7hKne2yzM46=rLr&<KME!t_{4f#CCjEWIJlL?B!AC$8cxj|n`rDa|(#ifx7Z(A{22!R!ij5nOwj>L9@0l?D)d*J|J~3%E1wh`KFi_di^T|4MPr3i;(ZfY{G_6g9vB&z6fB{rIWWaNUfAoJ-n}B7l@m75Rb(*>4w~z%ihS^vHQY(DYn^tDJC5YKuFC-A*#wvo06NymEEz<$ss0C<(u?LI&iUgWH+4CT!P0<c)0?2qLRlwqy0ca5&Fj_fEl*xLxu)~O15`oW3#~}s7dDj#b40V6RMoQ7kf-6Lj!S58F8)UX9nA)EyAJKv<S-X4?-lxP6Y%RHqF3ppa0nT$ptkFQbcoW7gN$RdKM?xn-7N1$2K=HR~VsuC&%$BBv3g1(Im53G022_TBBaT@U39lKEE>InEJCm=6zSnsk_xM%JbrBE}*|fzK7Ve4s2%{JZ{%-xAXMuRi5MWD&VcPyG!!AyG@y*o#x2PpL@0A|T|8BZT%MyTI;oSV~30u;aZ0ZR8>%L^j3$wZT0Ac>t1SW_FOt3E=ow4KEMCRMCFH9Suv!{2ks1Z%8)O32&ContLUQx}$go1y*HbcTGemOC_(S1QFt)a}H6H^`mXjD%G7gS?Z6h^_$<3B7Rz@5tI=}+K8v*Xjz#t8Skuk@vN5~fp#E~s{06ynZiNU-Wi;9pBTb<YFwNxZ1U=Q!M&)_lA|kRjS)DHciK<#qg&b4xKc$nvtUnOHje#EdHCg}Lfw2xW}VTV(rlJQs19V~^j{A3IUyfl+R7ud&0cU?IxBU&M2a$e$ZkbGXz&{{~%7O%nro?8a5qiMRy%=nbe%p`zs%B{kG=rAP&kk#S%BbXceBIRbFe0e}IUv7QPx2kFVzZh%+hjxe%i?PK=u>NW$Vd1O_&3C@i990W42)((U+_jzm5Rgm!WS&wBI3oQc?nJl~Kw}y`h9FF9PKPSdK5G0`7$-+9v?KR!asER;TIz0oSYT6Xz6sN7TiI79fp*G1sk69CQUI~3%sd(Po#fIh~&DVgfcXM2!tefi|1ITXKTy$UswmA(Vf2|ZN{5a6L=g4`!on{-Shv5QXovP1p+GpCuvEtck9`k|09vvH*G*Y9@@3A_-D%ZcyqqQc|7gePVonk9|KacbsjN_{6l2Dt(PloDQil{p}8lcxX2c|+^(Th0mUwKcl1*{i}KLdyZtVxl|++pbZ9AQP2W=d53G{VRFif#fTU#4m_?cWmh*vZRaiN-OCU+EYGq!@?Tye0dxi=-7QBm}m4<_h!!HoEn+jpc!0fs>{(f$sMKvQFM#=vR@2un;rugs8hO9upVZZ_%GAg~Q^SkqE4}?(V!KQ9j}sJ^Nrp#0LH1gLQg7Bh0hRnA=M7{fHvH(=~?cd2t$7`oGxjbgrCtJrL~@Bef3If%7HV9_bjf?oe5l@;+TE;LuPdiG?tmT+&)0yON#olJB<^onh^<1Pxf)+A&$C+fnLQ)rC(^L3@I@)&ERtjm+vE!2z@0eU0wfal0lyVPOpBU8kLwIl^@w57@@Wdb6H+EW2ohp+{c6M<<hjG!CV{0w1rB?f7fjjf(4N$`OhvFy?S8V-jwPZUO}k&w!A5A$N{bOe><r)Cw7alTnTdO1CUw(JK@42VyTan`vj=uMu&-mi+KF?Y3?KPx`8g$o|KZsEwT$a83nU!31v-2%xqNM)SQ@Z!8KnjkQY6dXs#eFeIh`o!mNi+T>F21kb%h4hfERA-#qaMC&+17UZA0$&zE<h1LvwMVfjSNz@u2KA<dNg(GrS)RdV3tzo?rECgkOm*{)Ta5cHI_5aT0rv<+g*y_uRGH9dAmrC@W*BB6W&T;P5ND`ez-Em!{UPWklC4O^(1BiqwOa_wUC#1&iq)>@^EpNLG!$-p*|2CC1UWVCDpe)L<hvC|Evy!G|3GcB?*5T;+eKwD^nWzxRrYyU)w!^g<xB$c^PH^g4>Hs&izY_NVJju9bmaM2lLtPxXpe!+PqNa=#1p-*J)v8q*!6-4uDsAn2*?Yw_LMERrJSjFb;4dV}4D|~)xa!#f25wrkOoWGt98mhhgH;?pQm0jh5Bd)PN5ntT=y=BHv^AX;(d0C8SSjk)eaA<fGknS?KYMr}!3;Vwg?7PzhRYu|{X`@!wd*u+weKgei*Dtke!4Dlh;o8koad0Sw9#j{SzTx^8H0@Oq;z7=G3}o^2GE($Dz`@?9)roa2rzCR$#x9HSNj`Dzm#fnjwb<R=t6t4Y!oa#`N@<t-N_S*D+UaGRm-Ts&~VvX=nec@YKR9kU24`g=0pO9xjf+JJA`yH8P-NhiHm=L9@DXBh9`I9h<4^+YgJNo%D*HXPC?H1Tm~^ffa=y1T(E0f%6hYD5_=WMV4Krkij;1Uvh;=<LRN%xelgrvuUQ1c6H`Zd>X5TT>SWB|24Tt1g7S4LqWIR(Jy_SAXWoo))5!Ky@?I9}Ul?t<x)V*^tm9t>EF{`7&}RABTp+?jRi4QuRpDp-8J?`k?<5X6{|{^LSjP+^LE(cFkMO%wbKoRlYEgKBQR|JX_M*ve-<Hz7`h#UCfs=xsEChootQ)mrh!G|kdk7q}+>c%Gb_=?es)XZ}O-=O2tK(3HJh!Ggj(@8DA|}&AR0MeG%&Ww;&p*0~Kq>(lOuBz^TWn@Y8raTVHEErbnPJGrmU?T@<lvTdnIVo@CqPZ?_52+D?4l|<O&6NUC1IyE2kI@{i#yclk?w!f+`FO`$9s4XLM)j;ou-+E=2F9LrrP~@`8K>mmv`6G5|_tagt{BU_BqU`mfk!sbm_Jw1zuK>#NHyZZ&6siQ|zD7jZfO~=t2^;4q-9~(EqG;#r*KDC->|-A;;Adw@7w`q`kVdZEbsq?c6EULw4vc-HZ`Zm?sJ-F!@T^(CiNTr+TXG2QLV`!J~J2gqkKD1xsq1LPi%VJR79}R4I{-pBy*D=iXC?i#?d5i31Z0jiTVnc~U;#rB~YOBhzgZ$GYGn^vRwU3i-va3g3SqR&sm)Lo5>jeRI-=jld)Cy8XuW_s>ax0VF@q(xe-t3+X9MO0R?me4#3JtlnNiFQIpK$9DJ=;rxxgeHR1^ANtXn_<r))<%+^MzK4tXTE<a0gbOZk0P)DUg~y&i<$aAn)||em>-+3FXd<FgO;O}^vwKVH<g&=-^kd>Ut^PK#1df08*m35tCJDY>+WT(zA^Ul{t$;}W^S50-5Z>fPmv1rK;9llgH{~SPGv8oUAbzBV0$LC~HA~=f#yK#|P&2HDkXvddD`vu~Dz2)kD*ERF=|OzQG?9#J?YZCO+YR&s;{-6|!NErc2Z6t0_@ld5_Lfp)OUAzIM(G)5n1vXA0WSkM14jeZgrQU_%~FTcQ9-5nVQ5%)u1iyg?cBngh>mE+^}enfc5S^wGKr`i4~3vdje7)+CqTGjTtStto~vunMhPyv<))5QskhZF`?{BZalD}A$2AoSci;8pXO)+YX6(BaDk6dzz}*aEx(_g}rJHdv*e3uQkig>BQt4CnNp4d5a$h7w;pie+RUcVpp6>+>(HUkd61YFRZXPxAFucNWJYjX-xeFG8Mteay_mRmju73Z)OGEhz6)90IzyPPXmfas%ELatQAYPk`&X;nVVH2^U^F!A<@4jo@y1kzA)SOOD#DA;vhhRQ7qx<NnPerQZl<LtGBii-tnp~re@eu+<=|%1mCO&<7EY25Nsv9hO#<WE*tn}<C6Nkf9%9Sg&8J_d6C%1d)e*HM|R;K-?`ZCO>>Si@xnoLC`yIOW}T@;$-i(>tTqvl>+FW~j4eY?6J^A}cjwaj{Pe<UZ|@4qg);~}~YV~Plb@feDTY@Z_#b2SX*sc5notJ`-$Ne~5j=~NuC>Jfg3E|MR|l$a5yD}`R8aI9>RB%OrKPG?W|5tXEFE~E`oKa^Trx~<B~Th#(Z`vZP1iKOAr-m)90ekx0TA70)yf&@qJ!>GKn#K;-k8P#pOCpnzim$$cnoD||qx0ieDjQ#<~N{S(;5_1Jb;za~iAS=V43Xmj)`nx}dAE#ZF`)&OyouXata<i?bj&+a5?e<9rAM|&xDtvqpiKJt!n~^nE7^DtzfJ_Bd58{9zkn;CO`I&Wem7u4JAD`lA{)p4$2)ci+(8Rnd5J>zuAkLFWB+_-#wm*@PK_WHn#+9QdnLee@i^)9T=ySW4C@e`(Eb%eo<7;JYL{8Fq`a}#lUgSu2#%&ToqI|bFvs_qdDJlb+wsln2f#%c7Km!d@Yye!iV3N9K-*mf2Wb$Z89kr71uPB!3D+-QGe}e57M-WK_c#%FaeD_Iy2qXbM1wC|)VOWN)R4QlnTI{tfo~uCuSX*cUmd93~EOgl7fDe`&e0!D8IxC&p<*IcYIkn(h@wiAx70Ye%wVJ{5tk6NorvMB15JNF&G|bjQ1gvE=+Y1^R7&C9MQV@9)1I(6zLk}%Hg*y#K1|}5=kTkLhK>|}I88h^tM5Bri#1WCU3M)i<qtGLntk5Wir6@9mNYaG*tPezC5FA611D-ZGG9fVT&K^IHC89o%_<cU3=?i(*{yNsouKi|HqC=C~I*YYTXE@7Q>vYDQ*4w7DhB<4wjKdgPooQU|ww!fYrn#)^HZEIjIon};HLPuRvzfj*XE$pZr*T))R$uMfF1wf8?#+19?A6<~H{&dKGtQaQId4{LT-IUdxQn~3+jNJs4c|{O@0}whaHloA+1zP*v-d5=8h4q^_-0!78xtLx5m>|I_sICbWSzCW8T$<o5w|F+&kpD!@Z-2+1H6DODlu017udb%%99GHcILAMD?|k@<cs~u-j!CN#=5ONqF0D-L_J0*(&V{Q4_K@iAp{mGaFD?T?lVLSA2<sq-Q&RW1^AY7HA)p-RV2c`^8Lw0$@eG6?-Y(k+}kv+>onO1rrd<fHmz-3z1pqWJB)$XdvD?tXAmQmq#4^;&Th8znGwN6N<0L0QsLi75{4X->}t-xN0UE!occ9A7&^MFu!;z&gQm)nnk?k66G8v>=pKv1DW=+Xae>jTmOn%Dy6WG@uuQwOt7HXwl&4*glZ4~=BrQSGNlH$io#_|((MpD5DTbiUM;e*Pi*nye<+v^-^z<kCyO+{`NxV47@&L~C>sNNEBn|Tz{)tHa|Ep=W>lSA?>$XbBxurUDeQB;!n90ywL5(GcVP1Mb5E+&`tWu?qKWPj-r!>3xCS8@y0Ko;*1_~0;p~Fs$lI3}GG=(Xx9pgOn&h@s*lX^Hl%W8DgC(aFNJxR%u^r@*Fm7}Y8_4~_3`8s?2)USf7yM7*_$VHzDx1XtF@*JEh<zXAU6e}#TQb~lfN6N8h%s1>~(~(M1ZL!C**42d-o}!%2IIio1=Eg*a#|VwA|HDMeV(d0w%|B3NnE2RS{|yl%HXNj*L`6|6gq31sUY?KRN40Bl_i|YsrqRW^e?CcAc0i8J0smI`q4)_u_<~3!dR^a(lygG1C_<~7Ed?NahibLbv2?7xf6;MI$NXA1IboonffhG}DhCAxLMm`bPDPSG!w*S@AM)P|2Qcy9sa}Wx=^B^2**)Eg+Z!^1Pz>X6#bT|3F;>ZUPS+LJ7dw?$=cn=mBr7cyj7bjVILYBM2F>I4@YI~3+A-YO4QefxF_D6?&U-?f#kd$8qJDk8PL;XUo-3%!@9C;MvkWmjR_5{0t|MtBrD9JWk%ba^%l&*Gzo??Hi@K*L-O5Gz6)g&cU$PWIPLo9X6B3D3(JF;~f9WU`#^k2jGu52a9CeZGMP=EuxJd#-kFeuaU{_{%x>q^><dg2+dnO!`qdn5A+(jz+WaVJGN^4uE-N8S3>*R#2rI%vlr?^M8#HSbmKcr%lzLt2<r$Qg{P#&Ue4Bt@5qM^_ACmyY<mr`g7QM#h29#80k{<7TX08c2$g{qL2Q;2zq@|B}N7#;Ztvrv-1ko+mEY(^0g`Bo{;VM>BxwW}{n#u{f6wL$1bg+ifH%UItsm()27C1KB`%W4_xoM(r#&kaUcQGyBCau|2O<qR+`%P{6FOz6Pc4Vx<}K!G&=<>`G+7?y14B}GuAnFd%G2C~6vm9nuxL9oU)TObdjO>uLGlwjEDI@Oz9+diO|Wf?75?7c9qPh#T&@?}MVH8!Ks;IvF<u*KZHSMwuK6n&&EZh(}0!$C@vARTnit1w74SK~JCLDE8rL=mG^(1&(4Y{rrwO0(<QKc7*==bO_bKj4W!0V|j1S|LI4%XckH_64ZKyOit;l3G?y-sM!w(xTed>j}wv;<|W|^!(&`33&qal(F(96i(%Tn_$O&F&e@-8<q!^PBKfpp0KPDB72u$my<YQSIXp1l(;?lN5K)`1%eo)6v|P!07&(n!}r1-^eYICsOreqkdM?*$RbOy^Zk?8obPkK&-wHJPjqZ-Iyz@$x{S7-@|1>#&Uh+oU}S6=8cxg5p2B2U^C**zkB*EH1rQLDNr9oK&?C}QXr4j;kx)pc$}})&n}LDB$R?n{1dM^!WDE@)CML5tn1FQ#$7Qr`!2yS{7@KB;3?Pi*)@5WI@Zkj-x-G*<fP{_&K4f5EXkfC<1Q@8`Z5NrgiUX#1cI8+^n3Pl*nMjcZ7MGLO7OfULh~R>iS0qsS3a;3_^j1!EwN5jwZk3}$J9KKelGUv;C-t(+Dmlg6Ex9hX<hl^q?ge8PAz3c>m#%nC&qxH4D7`2kzN{oIaW3{LJq9Z*2uVt<wp=p-4Oo<}53G{iuo5-l@1+7-8+acQjbM6|de^Qz(!P`4{>!6ah{6|R*IBEWU&?92wK~<<I=0nb8mA&Sq?UNT^_E-)R3#+$ZAk(`QsUrvIFyp-1ATIc7bSN`G<i%&9*;ULkqA^yNj;S3g(4N31W|?^(BoFqC}hdWAHQ1iQYHTHl*yAk*4*^JrcBCRZtFn~;)sM)6{70#ozD|`iIJ$~Ee^l+l+Ro7uUsnm7g|16{aRbGzqq(1|HWl#xN5HPb6^I*_~;nnfsqU7@Sq1Q%N+RDWz1s1=}zm6U7%go7n^Ks-A4uq4-ChHBQQ)r0Sldj1vJc{VXFqaEr7vjBhVrOA7Zeq)o=zaP8b2-989o*0Ui8?9BKe<I5Iv)d~7m2vg;4=@W5z%BLb7LQu=zwiCX;zwW!v8ltY3ip$a#Jp9+y;=cLt<oG6MT9Q5K)k?$K#np%QXdrC;zp`dWr6^ufiP85oTD&3#>#^r+I0!0<StQRB{BcbHK9fc?xL}j$=#t-n2m-~d{Pvj-y_5-x6Uj8H`q*FmrtJ1}HYU%z#oDlr4s>(q>{G-IUfA(0VF41#%q0;a`104J?IpD#vG_X{#tVo4~MZDZ{fTd+JZiaTj2rM?p7>Qcy8yKz&(E-&Oc=|?*vlMj7U6s+2)jLfd#i5)yA&UFSw}&oNhT0R1>PnW07#Jhd;LPXzKI=ned~UNIWoz}v>av0w8RreZE=xL{t6++~A*=wbwpOf=S*&?T+8LX1iz}IeLkgmDw6CC2lpq{e_)+C}@h+az{iBPX?~;}x5heun(a1a3T6{4lA-Q88HAaH54)!E5Tv{XPSUMGaN0MaJa0bh+qnz}}9%Mvg%V>-hQmt&<8Ir>=d|hi?8N-i;qC68ERJ(2kXEtQ{aTja6#GKCM3JIL+>l9a<eJACv(+fk1u#Mkvi=y-joWrOT7AwMJ1OOBi0D~|9BtS?el1PMd@lX|hRAft%$xr2@*eFR;G^Y?^MwtPD0T37n0t5i2qfKaqC}N?4Tu{Z`7&?$X?F_J2TP~}tUvlT=Vc<@#G>Z%EmOz@=pw@U^%{8lhDozc=hlQ0I|I^2J^6za1wRrJ{(ob1bzG&(wF#5>!%w8hacxPH;cjRUtg*@Ev(1bQ9irX?WY(ktaN4}7TXvC1%-dh$o*SnK!zD9DJ!Jf0=X$y>EM9A7a&?l$oIw2~=3Wx*Q2_r}{Ot1BAh_&j#e)KTVU5bz58Hm^-aLGF?YX^p%Jj4?gllAcG#@fEhLHIl76yZn$!UdWbcS}MJR2Cp<lO!w;Y$Lpl@_q9zCdLLepvzb24S)@oa&@IIGhvJZQLFh|93?^^lr)q@VS@RN0@<h2=AW%}K8Px{?j1R5uB~$!(<TdM=BY_}g;mfMm9R!gviw_f(CgCW#D`)$UGa}1!TXm>fOag`N(wF9DilowGfEs5xo(GZ0dXj+ARiM*;kfyPbw}o>L6x2HlD)Ob=|seQNtNrF0x?!IO<TzB0M-})u@dw;YbJ==FBVs^JPycf%J5XEGv?(HQ`r0J*~Ui2m-b}!jT8?DZna{m`y*wsInAWXlC8sE&f!^|<~er@V>?^3ZQrZ}Ill%_FK19CK0OtJpOdl;VYwbgt_h-akoK{Ha8}AvlNma6jg17BI?7DycojWL-eTFl0H*J_`C}&^pzxN6{Y`U#st#IhGm4kNukVyR(gheOIvFLm7`SK)J*flV*$Bkz7)W>WQYsrWJEq$c?qVOZ4MU;G9Zg90vb?bB3~JqHcVuUy!~LCD!#WbNxQpbbv08|~!uzQtbK%P8ivX!U@vfc@x_pN~h2#tK<dImyWQ=yoY=qAvIjxcom@Hv>@pkCsKhy-P!ytzA125G|ccLN~(LO<0aOa5JTZfkbR76v57Rcc0n(J?IJFBqdB#iHClBgWJkeSg0h3i5{KxRbe6-*hix#dspo<1XRXcv8GZIqfokZ4Q>YBH1wpNP9m@^Yj<B#9NV7{VFiRlFE-HUfA2QNZ{hp;Sw{xIn^O!t@jHV{N+Bc>&xyC1_<T&x;DBrg#)rC4rhcTaCWZ^=bv8mtU~F8EFQ@b6t1C>x}ZaEr!$8+PZOsh9ryUtOaS2JkLDeoZ_#DZxUMh{~TuD#s7zuUq55zNAu>)yWu`y`C_zgIdH52mIBNFfN<t%Y(w0(Uf}_ga<m$3tLHl^_({0I&KVAo3EdU|F@RX?MilIVvrL|6OIUOP`GXzphf;<|a}?6&6G%lE3$ujV5Y{qSnxoarMx@>gS}!-d;IS)cljkJrL-vVJ$EYN#;LO@IOs;&DPVy;uW|{L3G1EYjYEbxdt4c}_$B}fR&6|VlKQ9QWdPBTwqRGMlWN6U$-t}!>v}iW%d|XSXg+U%2TDw>m3h4R81vCw3&hM^8kAi-faBIG%B49>omOixDVK2kyI7P^W*=1kpiw%H$!zE4WsxFBe19aUaz<8;`+7&Iv_K$RlwMWFw6F-eatTJJ6W~C@i9S@uV>1Nb!e2_p9SO((^$uJJGT@E8sAsXw<U^d~Z9(Guyk<}p#eaCh@=9fCj)I-1yo>U+cvw*TyV1ft+qpF0$x(<{&;WMRY1OmdBK*&6p)=_a*o~y)Yn#Fj@8l6z&>H}qyQ3g`}M#8<R>NPi+tj+l|CouuY`@ID3^^U}&A9Q4>@gcw%dNW=6F#L-dRXJf+p%R2Eb|{MK=B7q-i5k-1qny+~PeW?haIa2LMR7lU`z)HcirT=9Ff==u5Q+eSq4Fk;GtFZ6#0=K$AQ}iFeu$b~(A1``<RaPCYN2&`i}p#9)_}2){#|o%p=bakdD>}46zzAyr;_^l_Ft<NUV-}KlpFZ68f=oyM^{F#y~8+J$*F16**{1NMBQfp3Z8v@i0+I7KA1+TeQK;AMA$K+ieC=!5}?t!+yQAPQjw165uu9xL!W>KcdN8GN~+Nejacx8{h4D+YKVx!r41=yx&W@V{R55*oHj-h+=W!7P8WoT8v1mU`A|~ZZ12E%5ir_IFT>TY6)cCWbG@L(1Xz<Pdu9%g6|ztb*`88K;g{yFEb=pkY0V3&kBeVaq2>DY?BKzNegE_1f)<+@0YccEXb{*9DBPJam_fK<?~}6Cp?o+{$exb@JtQRSfiJKTP6a_|*i?gB)pX!}gf?wQq?;tx`WTKWSJu!eaj}|lG7+F`&K;u{C*d$;gUXAb8V=ePcLM~Y1sg-``!ZqTZG#x}Uy-E4V6$?!L0uc=m$Yz2ynG4F+b;`5MGps!dTfLMb?8pMmEc;W&;_mxap*H?5+OA(c1E39O7Ej=5=0sV=>|qDUkW}$JXG>f)exP}x5K8~%*MF0fq}A=phL-rP4rh7{ILB1jfbSD`<(3lu)YAbf>`m##e8TjmdRc|dVurP*eyn02~+*+!!|xp$x4^kQUXwHqqM@V^P3wSOUV+Ei_7cOeW}#6wSMAi*&h8X&6?Lpzq}L%7;46>v}1j8cTcHz8Xw9G@y;nzcD{HBx|4dQ$KPWrl0wL7<|HZF!%{3<F@~-e+q8#lt=$PX(O4xw$9pNOO%R`!ac4EUlP+F4(llw{6AgX*rjxjdD6#r#B`mQ5KZUFp=X=LTHeVi5F-9pB%9GorDWM-w(-NU-Gx#|fdR_N7jCg@H4%f=%8kdwOD1<cFEV-Cb8>4CLas`nTfLMv2u^WabQj1r#kAF2_<S`p91~@Upt74!gfNV*KF90msX#+ci-(B$~2c!{#1T=-I1jOKx2OqV(b7`e&wkXbWf=0yhjYv{ZtvvTfQG_mldjOy&i;bu5fyK&<55gW6O-yFoE3?V4F-v=ESoGWU`qcy7CtTQw00dBRNfIR&;u9`yjc7t0ESiYk%0Vl@MKx-tP0wUAHe04Mz8AElB_WUox94^x{MvO1m{Oea0usE1=4Psdj+DjNtP9E*KGKBI(d`awiHegQ)ZL|MR>H6aDP%ZAcVlmP69L_?DfY{z7uJXxQok*JIBN?~w|HlL2YnIp&9;s4<91vpyL1vaBUg4!M2*~Wp*@}cExzn#lRw2K0^>4@@LsTL+NP&;MaiGTGLS8Tgy9e3kTM8Vs+I*hPtWfq95>qg`K*G<88}9ka({l34=D3Hr*q}#l*5-PKQIbJTtvat%8B5bNl$`}a=)6?@FZ_Q4?t|TLlD_qJYw%^s_ECUbY#huSSKha{~}FPE{Uxt5&~cjmP9K3-vYj#SJRsAvQTwPp(yD<Xsn6C>+L@>Iydi@noU#>BC&*=pxD@<PCIP-`4Jux-E=nW*oG>QCNeVE=iM?-t70=QEhpxQKfu{{d_7MqSW2QP)v#heR_2LXBdj8kgW~#b#li}C=(#Z+M&o&+%)_r!Pn;;VZ#q(cJj5&=4b*2x&zXOi$du)8@lSXeq~fdTI+oTRfIk-lTf8Gg+mB?}I*Bn^4;t;QdcWqd-*~l$=?npGq`HPM0CYR8Z@1sgl*$zlsaQ6S@fpe0*3>z$V=nykNvdkA#a0C_-r51eOwlij3@;fQ#S}cr&|!@f`==M%cc}y30K{ubOqpkc6Q~9HL+YuRK%wnvZg@0Ya*2o0kPPf0X!24&=&~Y@gJ4dek7yi<wDWdK_WS4>#P&p$<wKu*`U**OW<QM&+%tt}Z2*<lLcuE|T^G2+IWQiu_5$~H*xj;1NlBNUd0fSyl?cz+;V3=bBq^`6EJ+r_HA4#mO16c}GXIXj$Z|5MgbIY5jNk<dSzejV<+^f(&u(6rVC9ANE2Q$0QoA{By#3#}`xl3(9_J?{$>i$tHF7bWEb_Bfw*Jp@N5pc>oEQsp{IaEZse{g?eLYe68s&E2`??iVw1={Xt6|Q1-pnNAp>Ta5UvG|gD&A8{xm97kvV;JvA<7F=LdjOV<c^<e2{+x3phieX&=k4K5vx0<N^%mExpJA4DnUZS@D#PU8`i6waBVzY9x~z}Op;!k$_{bO#}J87#BOX?244(+5GKT$r3i?ehihU8MNq=)6>uRg?_@q!7VTE}5K3g(&xs43x2FTo-h~dK(;XB6%sCPBY>fLM&Ebxw`ct^xJVT5T(3Uf4YF4sC1_HXNOcA-jnpAObo05f`p1b|`S9z`ABZLk9tB^FDwq_trhs1P)I}Vw5la!8un6BtyO%)Bim|^Dtm&81lb~2^j4|tjAADdS4fLTveD^k!6QYj}XE``RSjENDY4=b3RS29V_zAQYDVa+Z%3A@Rfk@|!)$Y0F9+H8TPD}-kk_M$@Em8d~OU^L0rRIbIweT|wdW_}0$il%pbnj7ROLO@3{1FqP9=+$iln#MdiVEvYn2vVZK)nB^F89t%^oLsi<2r<~)&na!)<XVt(0ADMg3X5MKpt2ESe!g`e-SR*T30wl{C5JX0ZYyTKXdHBjrheI75YK#UMeQM#sccuDwEv-rr+Abf9YHP?FTohjB5*WF3Xlw?uK28ikf0nKNeX@-rhF~s!osGE_LYnQ9HdjLxaEm;5=r*>IA4!H%6ydLmlprz-FWCOLbx_`9Yr+~(tlmUPs2m!O7m%{hv8bc@ZPLO3<&1P=bz8$BiG1g133Pa808=!g;3{2AMEZNCs%MTKzABynti#ES{kra)BkzrWa6N8zssSzGx8K+4BYuLTb!a*GFtZtRocUKoW@t;wC5&82}prbV?E;Gdb<!T8sEep=o!U7tiH<XmHuW#T0J31mavDYwXb>9(S-Hhc7b6k_ftKt_ArGk^%3T-EBdk6B<e~I<!XIb0(J)<uIfpuoKH?m2dh;VH7oifrBl<8iYKX-tsNvSl<BAUw?tO@E|>`Zmgw%oIGh%-&EWVTeNkheNB_O!nWw8GQ@{)yD@9F8ybztVC>isW?Xy790yI1Y0GWpKH8CK(Zh9!aKc6nCG+WK$_XRWB<XNA3GK|jq?^nblU2+)votYF&>m6<Aw9l5a)4EZ)-pB9*wm!hURDevE1rB6IL*RQ{QSb4Mjr|3O=qDm?e2PFnDDvKVV19Qww>qI(ZSM5Y29=UWcv`{$AOFRo(^(^YnISI#S5n?=5D!x*M@vRH)MBIZF>hn%Dw9P4MFo`jjm#zkM}|mypzbfj_+p&26x~a0sG9$B%>_N6vQY!oPMj#Vg9v;J8o_PAe|)})*8*bF$wbm><Yo1iIILlGrnE$t0zH)Y>V?08Abj>qeh{9h$9R?8dOe%MwT`^&BNKNt!1dk4pL-f{?>WW|49-DM(~II{4Sh+xr@RGm`U0WAGC=7|<ay2V7lBqoAOMB}z<s&@^%OSL6ErshvtTQPR`<c-$MRn!Dwupweu*Y1xf;64KSovTWH6&&?VBK)1W=Ine00k(G$^z{VcbrS>ix%l=8br=<)Y}Dlnb3$lVtrH!w*O2GCC>}4H;OGO|$+O$L_Gl;IkmZAF31LZ6O{S;L-6Zx}-{(NWS5sSQ{}L{Es^wj7OOsRdoU@8Jv8p_gAMFo_X0>(X+^|#jGyhV`bwZ=d!Vy-fnnT5aI9rj~EO#-CjE5KkrTL9XI1f&yaiHH_^Sl^u`sXg^vO*GDuBWw@pKq-GPf-&{(HcovAGiMRmH&k)pBBqi46?o?eSjZ7qw-AYLO=8UGqnA|*^vUj|zX6%TqpD)&zxkmM<WQ}lQ(Bf59hI{Xq2VUORV9MMCz4_4s&sKJAm59-0IEFt)?Q}1n-{vPEYpM^!}S49X0#5SwCBD!K=f!M1=Cx=G+8#K57#B=}`!OCUK0Xv66nJdh1IjLycc`q)@l&)I+9a-6eg_u>s6f|Fjys11dViZwnPo<{wF(tt%h44RN<vCzog-ly+2`dv*#p$e-0>eW-p#bli>+4W8Z9Ra2+EE?X2h_9x2p#uQgSl~gWF_!?bUkjF-n>GVf`Q`O@yCH0j$WDX2PRrgq`xbrFiVjZLi^Mc@tSiSnLW<^$E(43d38y*Q>KY^*@Gl&XV2fZ^z?bzu6@78PgZq}X3bne04(T|d1yIpk0>-;sW`#$c95_ARzl73%6`oP?d+IUPI(;6H+YF#{Owg?xEN6S)Uf&W&G?DlJ;Wdlhm#^q8d?dwm`=P*@~z`0p^E3)QH1D`l7p_PugD}yC;AbH5;n!(nOX*k!qx+EBgsa#gpr^wl6PE{`!vH*#*sD_=E`iRMlYC#&OxvXBGA)OW43EiK%DUvusE&WYAn~mV_U8jAbiYS86<BoEb_7P>bvMbH-+#lp)(h|m<4<4h24iKD?_t-vT5L&%}uyPKdH&o?g&T61@Ud0!17srkrCYS3@KD7O$qC)yxg1Pzs6=RGnH^V?L8m8m_@z;9)YaEydbI4ouYmNv%nc<*S6x^8gkeH|6vmYG`W)LR7b<DqC|GUy&Nv&>nZp6r%Qy8{9UytC0Ht~O?hJ1ip4LL99XGkkt!vgYy0+|i7!eqZ4eQ1HQ0>c7kACB@XW%~Ic)f-)w_#snKW^!NZi((5KRt~>tqlebz>ak+f2VsH}}-+Zk!$U<(dA3r8*RyjR@E4!c63ivW{y^V<9>f>w*f!z>p5dam@K@2U$i{Jvx_Wn(_hl5uaG}<8&dFM!Wdi`}=Rlu)VG43|eJOcjX}^TB5k@Ivon)9hSogW*JyE2?#5s7!(7458EUYp_x<|xX8f{v4EiJfC_hoEA5xH)at=p1Bs@hY=PJ6J@X6K&M!>NqPSg<v>k|9bxOuUp|rT$Y<Q-<)cN~MlPb=3a0F=*XfmtxPz&x0U|!xfA6auqOB};wx9Aq3e8A(Kw&n}JGDdrmEVo(Xqd=2_<1&1ykl}R3^G<cihg*RO_cE!xBy@efY8*f}0W*rw%XN__``dfiK+|DJzd#uOP^kr8Y-rR^I_SC1lCm;C^p*R1#N<K^V+UULCU`X})Adisu+fj5+Qknz*GMp-7!{x@%z9_pM6q&VY|j4cA1{+8o_~%_^mgU0a~AggFli-N*7tr8BA^ctn}IL(0RuHGbRliHz1;IHSkFpW@bQaooXrvJs3I7c(>@weYSVS|<!zz5bVgS<QWvDSC6Pkb09T&C+ZdMxh%+N38_+--S^tzbBlS~f4a>qaH;M0A?-3x*z#8i?*Y;{#wg`ZlTw<0&sbygv_dAKJ0HJEIIq83msv{XS60c)nGLE%3f%mZD+f7nU4LyJ1A%&_%Wcpfm#V#a;Fvq6H7Xwf;YNh!)&x8<z?P-%U+9>j&{nB<J*EUxwGeWMiAXWuwO%XI$D%6X~F!<YyIyCbv9Rkhoj{F%PfEN#8s)W#)7>o53_Qj)=VM#l`z`eko>`7?yGzRmGk#Xu%BiR;!HOPh@YX(odBG#O3h)E&E)0=nOtS}Qk;*HkaFG%Wxwg72pYaOk5>CFP0sknN35V;Q{FzkDOOIR)G5Xy;{r-A=q9G)~4C(N1<Cc+F2&XE4gNbIlP#n<J>%N3I))?#9=<ge4=){s+1wQ_Y<XVH8qsYI1KnQvpujkOE1z%*S~rK3sO{ZqS*)2k@ac#85Wg0`tH?x-Go0a<F*!xueYcK*L=|30X)<5C>qql_M);-&4>JO*}4k{Vm`>a}}2`rbi1#DRbx40VF^$AzyADb{#-0tQ!|iRh;opdBp8$ZdL1N_@XfQyj$j&m!+g1fNk?gsqg5-Z>s^js3EHZMGM3%0y<#J((YS6&3K1Ta(&rL^xi(y4S@Z@Ei1zaXssDs?$9o9pLr0>Z)a|Qn13t+Xa*uM$?PNszl^G7mXSWa?1p^3o!!p+7eCV;i?JcFLL37V7i{YIJ#Fag}#T<H!&emk}&;fYL9$hsWjQwQSdwqy!IVZeIA`YqD6(+E+3k5D@~Jo0ZH=tND#7E^0Ih(a1})!_}u7@Zo@kKCM>L#$1L~^*SKL=!1h_d<iYG}t=GXQB9(3iX!*7CS9Fx_+0t1#ScjRMd4(`78-PbgJ>`g9RRVlO*o2c=3y#I={LYcJTsF0kPC$%NIPWb=Q?QswhNDs(3K%(RC~in7F<gJ5lxPnu-~u1^{S(s(|D)BrsmPiwLx(TszB$%48<y`jyepz00Ea~Q!WPj5eFX{9YMl6kRt~2Th+~DoEFf-?A+zFNau%_^P8+}07Ay<a($}Zux1LHv;R5-1r4g6PIsXSgv^%PW2lTn+`SX)(NClU8{M<$}fhtP45Ibg>4~|Xwxn)X*2VfbRgz;Y}FQG2@zXGelvsFpYap<9$2_8!zA+Tm1eI}(>qVo~xEd*Q}>Il=A;Q089f#RaexGNQrKC?8%;CzQ~ZqIXg;T3%Pv97FPaQkQ2>zSay*%Q}0Lv=AK>C$GW<%l7*BG!mX0LfgL9m{4FNU;N6K@|@`U#X;#O2!pFM6;OXYQt;x1|AX!D&bX--@hNw=4!PfFW<J3|LMy&xkN5uL+>o|nF!F{qnT|_A-~$c{49tG_77)y91<!G1zuxS({=Jb=@^1|vjL3*_H{I^TsaE;J$WZhtP)$<Pz#OXb<aoehpu?^v*;zPl^lWp@M)&%3eNFJ&)>`QaKJj#rcHG1-Y(fT8Y8aI^5BeM<LG$w;j3VnRID)cfZ_i)TZe0OfU!8(t9ECzli3xQcX#b;0z`tYA1~7pV%OvP1B@_rL>rcU9gyHUfiEAFXo&-DU5;a!YvZEYH24R6$!~=4zAsVP>kd!~11~Zi7+n5Z-9VU3xJexi$V3NX^Y~3*i|H5yW4#M}7@3nf56I3J(Rav@0`QNgeC8ZRGLIAji5D^;iilsCzV=)t-Qyo<PEL9bo2VmaNKI2!oXS*?M+~X3J*#))E8C`E%&b;yi>Nf|js_u9cDnqRtWO7j!#JNXz{p2Gy6gmOP*CWMlgElObMogWBQ^F2qST2r&vnrpM~}T%9yn7V@hd4glQlu<BlmxObyFN9WcPlS!0@GpFB3;v6ZU*(^57wM?0du?YW}#C_YM?e;w|Fo$9K4+R{ofdlP$iOA1e?iGgLByhAf_hQD#U}MwQFaQ)WM4<i6r&wf)?BxW6=sn_33@X)UoNNX?48Zj7r}*3Lf&A6%Psi#sQH1+;lj36mX-B~Fi0iqLJ%)khUsD8Ly2<v99)JBZWMHj@LfNit}(+BR1mRGF$t9e`axNyqc@&c`YDlw(Si9NP)fk%$mxu3e0YF7*L1vd|$(_jcL&<p^V^`fLz$Pa8#V(m!4=(+(Lyr0T(W45oB$`AqCDmmz2rI$8GFHZr2$7@`3QUfajQ<wT0kq}JZOWKy(O33-PFanHW@-*8e0BYm?|K=oBpK6C|01Sm*UF%tf8jQYe6b~8MkY#?gQ*baSHX<gI<cbVeA*Mrz;MVVo@HD-hoA+&8$;sRx|aZLQTlQ7^5iaH?j(LwzL^QCCnXV2lQ2Bsf~e_snUd?^UEbzBhSZJC)iG$61nP6DNgt}7YaZhl}BzU&)C=*yPKYTJ}0G~^*E<A48x2e#zBhR-&nyz?i3j&K`nsb(l4*`mIYA4R<yGs+B!3I$wBucrsF57$bhPa-mgae^=?+FI5Jl2pM=R_sO|MzRYch31pdiKb9#%}IIQ_M^m?vtv1<P2qM13%;3S!xW$E<v$2gApyfqX;0-rOH!h;?7O4Xhe~ANzy8UfJhT?dqLhTtcMx;vvB?#CW+I7w$_T*AE)I^+;PiTj0-C;|0W2>A^DT$MTab$Sk~|hw@%t^AX8&*1?5{beyofOB1sio^(7CEFlzetZ|C7Zo<J5HtnK5i~{leHT;NI~ZSWlV~jj1T1sF<&yLn)E`UFC+<d<KNIBR1rA3}f=3oxSp>CV?4yeidigP=Wn>W1LY`A1(5xaf^)@>Q?|>4}wKDN#V`xZ%)<0Ms;4K8l4KC(UAzCgJs^?%AiH5st&FeLv|FefQ<$t!sFnQRnU6DZx7v{49N9!g3<qL>}$vvDEbjxt9ZUjn<dFgGz}(FcW?_4Ypycmfw3n<<X^DJF6_^f^RRrf!BlEt#UJi7(<vl&1S5V-c_%VUVHb#n7u3<1b!qCL!pF#tG1m1v)H_%Lw>kL?6JGcu6kRr?4!B&V#Wu))O#A}w<T`D+ok-?w3=mh91T$gj1vOQ@DiJy(fnksFhv)--W$&0Z9sS4+M-to>_wsV#1Mg!g>i^3rL@gq&6Up2~5l*8xUm!<3;y)IVtZhD<|Gyo%nUlyzFA-&^{Kz0Sj5$iAq35-lHw=LbI0>Mw^9T3&2$4N>8?LBAQS@t@2`scVvAEBDywu)B9*_>*&u^g2FGRRwIAQHQ^k;gBtGG{FFFV>6co3eL=zMefIT}oEigDqPw2Dxc_~4`BUn6+&eue?aKB%^#nWg>~bz|t^2tx~xu@VHZdj?l$XKkSO)hJIyP`POV#F)((W4WGbU8o;!w31$NxoVx0ZUBTD+~JNy*LF2s!qQ&SmvE56<cXDBiK=5)0IYS&k-XJL06<D;13>q3;Q2(g>~0GD0T37u6Zn%^+vueOj42ZKtIRKO3(jB>BzP8>T1#y~xnAwamkO1(U0`Z_qk2I_2r9TPns}NzqJ~SOH*q6nR=djse>yWP{n^LmQ^WVq0SoV7woPS{-wKD(&<d;cCt#q3C%(LaI2mF+ID0T;R97amz;Pb$Ao7BKP?lCqX2O8KJhci+<6Mz6ksy%R1~WVFg+5Fsf(;exf})-oTe3^_y!;1n4_Ww$yQE}W_7oh-KT1kB7EAm6!F$BF(IKU^Z$tJ$wfjE)N4j6|w6l$p<U!S({Bm)rV;u&Bm=x5^;VPL{OVko!{PI;pt_>V-?k2^e73JE+3GFq2aLp9Vkm!%{TfN+D0c^ttPNPLOUU)}GF|`ZdaoZBt1>Hb^?IHdNkj?o&{Ade2Y;*Q}`6)vAq)i|V2`ud_0wI+k`?xIHIU9M{gpVUUSV?0UMq4-*1@N=XGx;9@4<dHtN5VG2PsqKcYT$&#00k5dKgZ{#KbH3zZM$<EY7f-daO2r9D8X0<U1ewERa0DHu__m37|BzuAlw>}AQ6nb-VC7zVV|Nz;>qrjan)3AV#}Iace|Iszbr<9V&9aNK0aX9^O?AYaP}c^(%S=wYMm3FyyK!16A3v*gR5l14U?C(^e2t4p|nP!uzk$(AFyMq4y#K#_w1o%Fck9rGbtu>!>D$uXo#PPe_BA9YE%-Dq=2ni8GwMou6O+SVCGK%Y_eF0UbS3t9@f}~tCJ85iERNAMi<%w)!8IbQrgM^<q@VpUK(&<427deg$kigLOkpvkId_Z3<#<b94Pg1t~}%X{PEs9WM$COGgmyeGnxtdgT2}h5Ck0Fxya39k`_ku=4Xc4fGUXX#(CYLR}#<nKhUx`i>1|QR>vR+5!k<aX|A48tdRDYUvM1Hvofz#00bdpe2PFf9j%#OXs@$BrdPvmxCdS-%esf=|EOMVIg?3VDDn>M7yh`r`h>^rG2;g8Z4F<210h&5O>vXXX2+bJ0vJcP=m_esJRtdpf!K)%nD@{0PV<PhAyr(?Hx8h-p`L4~t+qmCeQ=Exm(;U1ogyK@ldal<44(3NfCqLiedAwWCL6IgX${3l2{QjpKNki;<q!d<1~vj<ky1~O740rq!njRTH_jDaf{Zv8x>#yBO`8x<lz~{=d9$0hBu}pN_!>O}dVQkXcPw#U(-NF~4RLHNL|Z6lT=n(hel7_{T>r)ipqq|M)^3y<aIF!9!~1C1X9li??~0ZuwRzc>^G-3w8Nd}5n1hfxRXz0NEw>j0eQ#fC3xk5CNCFPP48!8wXc|V=jwhuFIbKQaNPl@!Jajf(%r;L>65>A&k8Yoa5<)Bkro$lQ_u`Znk6!q;4#)uejh$0e!BbLC4^yA((hf7FAkH~=Rd4SB$Da<B*3-{QvCDz}yOIis?<Z9fjmHv0O4v&hv!j^3gP4_0+*ECI3=t_3oG+BtHh7h{jZu&PWuJORS)R@FDT_gvotun!ROL_s?|mXm{8XSI_WfH`MVj^j<^f2IChO*>Ub&I98+VRV+ER!O>z7q%+!kzbRO?%h@(>C=ckA8|1K4=I{>Sp7U-wY(!;#5hEcl+w5+$Fj`h%^`+5RqI&B5b0j>7SR3aPJ`(|ql@`x>~5iq6)7-MQGfY}oE;Ut~qC1Iy`JB(2-?aLD;vLJY-Y5$7CkRV5;fwjmCM>i-<y9Oy^xfQ%LS+?mCZ*^bD0f+l62bEeTQFTqq)UwNpUCVie8{{Py{_l(%taj&N{+}=V@q<n_b6M#3*w!Vvvm5K4P`LAsR4n!r}cuU5H9@VuyQeqa2Ae^j={W#Zd<WzyPFnd~2noof_XmN5i2Xt=5tMc>I2&piTc<fR=w2!j-y89!6$$?1m_-&Wm%Ii+OJ)-=eRHOqmY-;L_q>$mBpa|#ou?<74{L0v-ZE`lKs^H(3!Y;~m_f$B4F&mEOJ8GEDwI8d*K52L;Y@-HF5FjT~q90l$3UUsCXnF2gqpVo`n7iiB0=NbGtHM3=Q$xv$AX6a>$AY$XO9U+0>-cSM)>lvj@w>>F<*TX|B46-fd^L5<^3oKQzLQud(cDx<@5JnkUqm1p8=T~Mt*UmH?6s!;9peo#J0uM+ImK5{>%6G)GWF&Z2++WumDIX);akJo3s96`ZGVP0!~`$E@EAzBnSf|Yfi1g-8VOofLL+y1SJWoD^)NpbzpIoE7jq{>AYd&CH}2JB?d?-{4(J(yBC_7AbRa_+g;mfayyctoziP6-NUPZ(HNo-!9+Qb6_@`4EPCWmxDa$B&R3u`tnn1Dl#-BQ!Ks;P|5fYNn%Z^0HY|;z>Gak*b2LwZlO=x~D3Y6O=gW$Jg`J}<dSjnQIt8L^<0YJISEML7z>9iYckm>WlWiEY$d%G6Dr4$e~@NnNt*W|-_wNiE$?r_nT9tz;K-^a)636t!!Da4})2La%EXkx5nh4!wHl9zI9r{^nTHCqnGQMw!<EP*!}AHu8lLJY+g-t6+gPY~dfBT1`(f(eh48!MVGV2^|q$Oxs`jrcW2`NnpJ{>2!&4i$wO6l+l?I(d7b1#05O9D*g4^6tnVH|JJsj*>L!QSy#~F0xEla}_mO{PvxHfqty3a5gmiH`@t5YTie)WshO+=)#8VMlA+n9-uIL>dc!=+QMh1(I(G~<gN{EE^f&aH4(OTb1h*fG&X_Lgd`NQ0$*@U%L<XUw*1!=OQ{c*mjIjS4@ecP##zy`F7DJje0YZBO0o;JSW0s)_H-}mN@1jMp<&#eZuKp~UVU(Z_IpR>j#<xWsOY*YB*%Yna`iQCaG1<cX%DtGkuhVFGa^20g7c_1(p!6u8-~7phFwm;G70vwLbYlqdK!U`^^U}?T7(TEVjn>|c=1ZocrH34yvzl4^M)cmm8LAt`@T*Y+{?(#L2X-0C?^6mX-7c{L%}^kc-?iIcKTopKEycZuORnRG_m<`ThBh|rCf;|3$25i?7H+T*@m?=!T1U(?$8xCXqbMFon*+A?$w?ue4guQpUxEmz>v!RX7XHNXx~XzN%_=8I4<4jHfa>ozePJw?AN4%QUsZnh+YfelW%wXa!up>4)NaL&u){X$6XRb^$Og~nw#b^jXclQf(f<xQoEw4UV6lAIn`a#u#04R1BV}i2*^sVweU9tSyygTA?6ON!)FlVSpSsFOjNBtIF`GAvxlKAJm21FFjhpOajfBGFxcSnzcJwlSi{#!%1>>e^SKX!is8(C%8h5`76R7Qt_{gD{)mg$I_(NoTA%;T>_W=~=&CuY^Wsen;ggD@q(igpMbWQ$CA&0Zj}aVW+amC+r%(2PC}Lf{7NwK4U|5u$WN2J79c7AjLS@lnRD#KnuG$h2sc?S7Xz1G+y0x;pH(x(VkjtnMcGLCyd<(VCAh}_R-)DNu>N`0Wt7vq8_;ZsOT_DB{k?F6wF+lk`OIIE~R9ZsKmFwC;f#9<UW3o_&yfkZ_3%KhO=&Z{eCiosaJ_Fi`9x|M4;mXVL+>@q27!z2F@`8w6@x>A8pqTCV`>pa4JXr?lz)uzCQV=@_NIcT{6Vy@bZ+%!ZKjSHTqm7Obyc+P_eum=5X}qhyRD7UxTGnJadtN1wXH9cpn7BE4)?TLe?0c&NXKoXaD{p970LxUrfDtMMJ>-%|1*Bb;g{lP9^<{4>KLxW%p9uwwE^+(?o>2yKc2o<wlpCqtfrzZcH8^82PP$ck3+8%(nr}*P5MmKCLsXI?BEi~2Yj)iTIuNuq-_{hyIL%BM>P#VN^t$Qc#%C-VP~=APH%Yu2pV5{!V2RUn5mK&{1rb;BkKOI=3Edv0C{ZFTpS3LIpQDSwugmYp@p5==S(?Q8K27m^&uZ8xNh#O|_#=*Op67M^XJJ{l#zq^R6)U57{NCQ^K1dBHy20uYPm~9BEF8(!>;CFP&svrEcISl0QBzB$(RS^QPM%NYZp%%7u7|u9(2=HV4@rwuP<IylPedW1{~+d#aehhw1Pluh%y+UdRZy%>Sni)VG{GG~A>i1x0I0?J+=0&^cejGoGTX$|u{BmX4tFKBi0P7)y6*xIe-_nOpnNF)LJVliRHJUvHUwC}dI3io#)3466GZ6Qq+5<<p#azSQ1zi<gp`oAwn(mpEttZ~@BqTGEF9>bV#B3Iv3kE*VV|`lRJ*18Ms&ztZ7OmAD7Jv;Y?94IsN{&SkrgEbGx6z(K^XW)0#i8B$~!O#bkWBogw)E55|(4hN!M!~XVSTA0#G9rW@#1Df9c<D>cXq4yd<GKddzTCW7xLnI^v1Hp+3esPl_I(i&H*B6mFCF8x%(qj9egsUWw9A4nL%M{{`5dWrItEj@o1ozJqS|KQ@W5Ao%ua!*eFL3TfynEybcDaT)VB7!A@Sd-KtDM`5q#8Y~fbJB6y+6sb9HN?$B0B+s169Z+a)z+6|*QYIplvjM6Wxte;{XMG0p^7&GS1lTc$wKdq3=k5I!rs&Hyh8gE{Fr`ytFsK*yOvxw_ATqBL*Xc-;-nxB;Vnat&8C=L<ArUmTI!#|{*feb(8gVoqPbNz>mnYLdUWvxy<+upYzI?^T<v@SycF!K&A&b=knJMQuReWAS{Xe%%v0=!|=WQ#+n9CT=Z!<qy&Fa>AaJ-cr&v6)go+TqOZhFKpJ`zRj-KPgT0l;90i-iGc*xFR9P@)<dB=nYo0cmC4SKgh!S}AqfO=Pur5#ZeO9E8l5LH)x>O3sp%BL4#k!<g7huE)Bh8k75fCkqd+rYO$L5yBi%xLyjkmf)$o#!!#4LXoZ7-~x=-T}MHw9)#(d^-alKugmC~+FUtwwcJOUy}4GcD<b4Fz&<VxvMk{3O}&&JLlQl}O3=iQc>7S`BYT9GM-a1Ift*Q<|G(IS*<{O*`ea)qttQ(%KH=y<J>Gc$yLG{3KOMe!v|~jV048!TB{19xt$eTWZ4WDl-dqVEVi;u7e_*nyPf>(yCK49`$Q;eR;R@tL633;2V4IQiX(m<$*K4<q@x`X9T&}Qwko;@EM>p$cuC8&LNB$RxlNy<|Dx@GCG_1##i{*}4Pk0dGqR;5ueM#o2(hS74#D>{o>G-(CuzMU{4g#2vg65OmvZH6MKQx_Ap--k3SCB}E1r9?f7`5dvu*M4ZW)F3RGIS{8>Wk)Q<01-wguxE>hVcTIK?la;3gpZf!s!_NCYNsJYo@JUztVtis{Q_xu-dV&YVgS68*tzA#`;DELT;*5ldRTlQnG9Yk_E2JBT<EG;5rOg?5l6Ua}D9X{2YRk&4+{?Dw|pnblQ=q{L!)qxNvUttwPj&5@#CYAbn*+#u^t`Uc??5AT-h$<RibOWEJlqSnr(JMskO`lemuLl>eg&gD_WGlj1FBZy;CiybTbQ^v1Yvj600q*{78^cnGwl>L8KV-J@qqbBpOJo4edtnjN}8NOgDaloYa;k`bMcK9c5t>oBQ|IgQ>`@xi!WW>HVy&5m1bN%XDUwD+K!Dqx>t-DhojE6wk}&)%Z`_N8eGl~|!-jbmge(tYw<q9|M#$+OqK0w~-74)osA6yg7)({!wL|B4Hk4dqpPuzV0VO-RqoR79m~sm!sko_+r&xAl$Pz}P}1+i*p!EP;)pygZm`#IuWJ)TO5u{V*bM7vW!+J)qshuH!&N%6;#3yrtpBefX1DI&Bk?_6njEe*V=Ma7fuQoF1o78Hr1+Gxl(3bIMrUd{ZiBG)QY|zzay`g29qh3<NTeSWhnC>BP?h0`DcGl!7NHI&WB@4gw&MqC7xiPXGbpRx8I6w-Mx=N{fBw`?j6uGou{+G_5b74r)v;Sr`!j_i$bFi~!qDpjiuAylhI#;zG$t-r%aa3Ify|XRN4=J~jE);%)V=l|zgPtNVaiaihW^!@i4g?$Kde{GmF4{4}2G!;U(7TwkhrR(&wAMHcCgv|vUI>Q9iba&;CHa4`NtwEPX%9%{#603qAFO@8c7+NOjdG9KoW1)PR>N6KtFMvejGFY)2CZcMEB2yp(nk9>5=diB<rF5v(i1=n12PV`*Xj+hdh6-QM|n=%Vb$k#g2taS}c<G9PbbYMzKeF?I=T&Qe-uop^DM`M@r?}|hSy<-$@K1C{F8tt`8cK#YR#OJXAtN&U_eadZPgjYp#lE&BjTCW!58!MvG=){Pg*W08CJIG2Gb#hC3kF8MbkQkY?Q%7yzM%B{^*SRW7DAS5)t*;!K#@#UD0#XR<%{Z86o$0`XG6tjfu!1=cb71jc9k^~c#;hZK`Jl(li#mA{xvLO+zq=DS2kODug41X4^psLmC8AMfm^^P^7kw%UfU2)NVsnH~Q<}>AX1Z@um8c@(f^HVkmKDPUom?M&KPv_m^>w1u1jWaC+%C(>AvC^>PBJ4`_H%e-$m@W`jJloO(kLlu_lMd{cjdZ6c^3lo=`HJR2d&x>x=GxeYFT``Ev<NT$MXGIP)>Hq0CD<3_sMS5OFsX^#^*2siUOw>{UIe+n6WP#^t2X^HR#f8j5B3Tz+iBrGzOE=Xty#)|D#X~2Eja>sr?&ZWb*1Ipc|sG9CUU?C8c{DLxhQ<%rOZ%O)s6?f0b$M)(?qN&HcoDcBWdKb{fQr-3~Zp@cvaZRPOfmh2lk7GhKTpp=?WR{CBK0nR5wLbwn+iY(rz^mYNNEY3I&MZQ?e8@~?X`EO+LkH9%djoXnOw*lDZcs&s;l@r42YlF|lmoQN`C!NdzN-dp*R%M}faoA$<Fs$-aNcER2zO4Dq?RRrR?o3*r)H_DZ79B^<joXfz8CD!a3ycCfA1)EE@dt(z!B~4cH)W#t#l4Gw$+}g+U3g8~#&7fP*`m?+%BU5(G2i2+y+Tr3OS(mM*M;8s@enfr>a1m}C$J_w{y^yAe+Vuvxb3KX<K#E3*2wVUL|KA5g$5_9!VIPz;X;PMt_5*o!qsa7E!vxyw=crNbt=8^@pZ;+xyOxvT4N?BKIHQG$lM9Nezsv|`_CXM4C<P2mMfo|3szTHH!eB>aalvq;spX3TsGY%!?IRBRT9;o0fnQK}R_jjROGZZqII<YGULRU9BLWpq`(Z$uVOsePFZ%(BA^wJ=TVvLD0UWjAkh0W2=}vJiYPHBIO%sngG$l#6EpdVEf{{Rc_@8GU4o^nR3P+|UB|>2@X?4(3g|#5e8%!|HmZTdL$(j&0CSE|%|Du2^J$4o@%bn~gL?z}$^bZUfs{m-CI9d$7%n_FDCODJQE<wkVrzh}WR0@})``OfwMg6c9U69J5SG2bt_e3XU!;EbwXMSXeC_S6jFfanO#%=7b9M!FUyQ>8y#43o4>L*-~ZpPRq5k2=~&4ww1_2<{HA^`%%L5^Li!;Bv)<e#EE-S8>ks#VfjK=>7(kA%%DK`lt(#)?=3Kyd?(pmeYl`s8Me41fIAJ0XY}m$fp{fN;2hs*43zL!9~F4K#<3a{~JbsM_gh1yZjYP}Me(ekh_1Qp<hH32FjNY9Z|0M5YSD4Id>s$oyh&ikO6Q8)0kur$Sae$e{;dD~m98oKmj!Z#<FJBFnS&DQSUAxFVe)I@%->W<SJ`9OQa+l=-_#Q)=uYAq;@QvTGRLY#lO{z(Ac~jg@-va<2b~@<*}}55AS$!I=S^=loy{(fLQD*lw}uinZ*6AXf~N=V3lc?3O@#W+H!rD`(HwB01)tVvXwTJ-}4Z3z?>s;uz#6YOw+eFwM(h%~8_>#+f!w9HZ%Ko;)nd1!cz57-i)K8y_7srrcN`lPH#=z5NNY;SYL81}UJ%zv$aQY;jeP;a_?Nomp(uJRObqi4$!v$zcp{<v0(Ds|%mr&+@A70}1K<!c#FbkX$;@TX7SMaz0wj&cIkaOS)_&Cwf@ne|;u9<YhX(&*SOCW@@&=lIwLLn`HkDH4C%jYP=vNs>%;fRFN1>@r@Q%jO0Wl1UsOY^;O8CDMATcH`GS#P|i*4Ka+EryO%$SM8pt;{T{%#yh}E~FqTEXLxI5Jz0L~X!y8!QCumOgW9%7ZLdGi*u_-K0-=GNeF?qZ=OZO0770G@6mOtqL0bBtDg=MxcPqNqs9Q%&wG1?6c6+@GNUU&6mZbmEzxL|pap?0o%J84DRE9%X$dmk%x48m#c^0xdu#JM>X!`Ezgl9Xu)9)4R?`!v9oyo{6IWp?1P&b!2P7B`S@)ELNfT^3DcfyAOHu5`#wKtx1o?nfjEsZ?|q@D)|V98YnA%@05fhEX~buItB>{Guc&LBy1w;&CWlPmPv@;9{FqhYsH#w->Ouz!bpC)nTtgu2p8k<shTsvmKxec^w0sN_!uU9vbfwt4xvLY%0cFV6;ZyQvFlW=`2h&J?11X(%h*dZKN)~8OyrQ%O0zO!uQ-N<5fR~GAj;yOFiT(eiS|9JdSVEGSn4x_m#2EF^JOhoXAcA80$*_la-$ym(bIxS&kP=;&xiN+-sb&j?IR*#w(4rcJigKj+c=rY6P>%gv&v>6fQJQ1};H!y_?hYZ@Y3hP!Dv939uqbOA_$D^2+VnH?EP+W?>OX6sD8IY+gl@<oTC=>_%K3-mJCfHzCOQm?jBq!`y2SJ|x?~(70uy#q*`?tnxg)qQwT|3Ia?`0#64=Ahph=^XHp&Rh0^rFm-hMYwdx;6+8BQ-#UX72g8^$Jk#tk64%a%@3U7(@1?*dg>)PS3wwUWiEtv*zz2W7+Nft13QCjJjNA>J`<OKtHMVy`n7QIB@^b9Cmg&ZXvs{1drvyzK8#8@qoZ#Tq2jn)Q=y}L=&}m9VmSr!?nyi;r3_hJF=fP1^*a`Lp%>)#RQ*DHA)Kh_)?ARO3kq&ooiXUrijR1+;jQU?Qgp=M+o0_oOg9}$48Iwo6qzi~$z?iQyK&ts;$pC=wvLBPMwOFE(^#21K?0RBBfmUD{oh}sD!}natB;j*pT?|aY95juUqa@PaLYNh2=1~Q2oc1KN!Cp)_#04);R7gf|a7vxHCU7F<W@_bH1}<lsff)&2!)HOZqfih|JRehXCr|Dqd_aW>#4l=vMhNwuRvIN8eJ8CUSxG2bl=|J*iYXA<$PW%1a&X_D4@wlO6Xi6cSZl-TTQ&L0*m9m-tnjg#aogp~CnNk-D>s!UcFj%*aH?Obe$F`)1LL(9AW+d<2xM=&ozoeO;~A@A>CB~9W~hzMBa3*+Nf{aT14@Qqapijxev<t4(*aiGx1#79=;!QA@Uw3&L&|4rJKdlK!a?OZG#JOkhEz+)Z}Dkm2L+1V1fM(2^G|f^aBNLpE!ssU-qv=e68n_)gH5iYuHCLZ?lol-Tg<0Tq`%kTmul^SNFfKklahdg37dput}7^~D*kGzORs0rJ|@%TFy7}0R*Pqc$80ek#i6N+Bb}HgU^+BLrZea|Nv;IBjiW(Vo=y<dRe#Cc=B-epXBe*kwu*Tu?~G!&E9R_N#b%=R;P4Eg9w>{IU)MiU9JlsPKv9UN9VPpynVXCeTxc*Q`j@LiEW-WKMRoHrkkd3f7grvixaI<X5nN_V|Bf)aIucJ&NqeYMelXh2AZ+(#5iAxo{pwH&*Yw34OI&CNFyGEYf6>rm;Ffc<@Yev=Luj44?JkZe!=Tyu>nCRj-X^MEAjrCS1WhsHNY*mO97q{BXvlnWcx-9J7b7qNV^z3m(S8dx0(`SXsE*ZkdrM$Ssiyr&3}zt*<iLtv`6<>W;4Z!Ofs|<Osz8|U@{uW_<X(k`B;@1X75PX{{YUwHV7rY+?G2GKbvHWJBD<|iV{Q066i}8btwkbbOb}X3VB(kvawivMMO)?g)>iKaUb)uziX!Re><r+_<VwyRTq=`#HR0&7v(?zOL<i6#bvCdALQ!Bk3@1O!8S8`8SM7)y@Gx-{>lHklDfL27i16@zkbxde$r4t0T^OywP1A~lUF?Rc>p>P(lx2@Tt@1j}{3IrAK69;QPbV>Ns{Blwgt@1LbZ@~gnhJGrQqe*b`>&ycl|B1sIG3Sya*53~pLJr#&wzBJ-#OKW1qhyQS@jFwE5%pmw_UiOp(B<U+E{h3@KDCJqU1Ip+=l?wcy<U(5)qORvc3HjFsPE_v2IN&Q19fAvoo5HGny<*Q4am^DHN(?i*LD2p_riOQ9n9di!ii~=gZHC{k<&;gVvz)hgyZHVpaqp!Q(-=VOS)mM^VnqT6kDzxlMmYt(Pn#arZ;gls!Rb62iwes#-^(ve-{~R(<pI8Eq(J&@xSZDkQ}~_;X*jsFg2MNA^mh98t2K%njC;e>yWQib23({Zv*xpVt)ovR+%nP}a373EXxg7=eKt^+i3TE;GOqC5Tr2ZD#HJmhC3B@=C)WAXeHgA&R=7Nt7I5UVx>biV8VnTp^pNLT11j)bOXnAsYk1ps#RNtH2uwa5|vmd(L$$gxBtKI&0eFMPM(Yd|7NFC&(Gczou~&?O(7bu(_^-Co^{Q6y7BHV*Mt3`%Td9b0X4PwHYUth<`;;R>~16tSNKwJI<Tw3NQMjiYB0iL^Mc?c&p!T*x$N+j8)%nr{NF<lc9YyEXW5cN(W9`wjZ+qo563dyPv0G#xHKDsj=JnTI4o7u@djA={hSvPW_~0`7gudTqV+%FG<#)osCWVP6ntQVZEibISp-*<^UO!k;d253^VDJxoA9l6=W)?)dlICP%CV7rp!edKz1(BG}}-AYXGig|9_nZQ`VS#5|my?TmJYb^L@Ah9)FD>`rDzKW*pZ_7`YRty5V;WPDU#$un!e3wBxmAg=8ksTXc6+6&UQrlJSi2<8Vmn$c=|m2RFz_`@BH6xe`nV<m^a-ypFnkZY^if7~Hi<M~3&Z1%U1JP?y>rlOXWW<cIV&T8OFW&^J3etOO*I)-*in1_pN^KMcS%v9oX<Cq7|uOHxzV-B$~>dm)7kFs{S1u{}&|3Jy1A(L&XEVmuy$h`P$-WCJY?#V=I+N@d1GXiO+m;0i-`1?RtP|JvDBo51UzW$s+mz|wcd5T%r#CM9fZD0U-#CavWu&PGZG5-9w2>yMAl-YuVSU&_A;-8gC7>)UriQb)nk?@geVpdcFMxV(pOt}qMWU&l7=xBbqFVFW9UB!;qFHZh9LyW$wM5iboJ(4`rc1yfG>Iwni8i^pJ_?tGR!QBZ?_6V+a4f{%h3{ApB50bqTwg7pPiML5}8Q8;R3Ck(R-<zr;6rPmIBkIQ5SszXzOqyi^t1ZvaO`>$W{319$422RIF?_2-#<+lCNah>hK5u@BR?>JUqUS+!PCqNztJ1hX<m!pe^fCb7!5}TH||E%pqh=tujxj1c8w-gv4s9bM8xDML_7>xAEPr>^-z1q620hZ^c%pioC!EcTqcD~s{Q-BxYH?F$nK~L;y<;$_AO9~#_a9AKq&6<`86w)5!F)-sLUew<bHD+lGfcJOpIiWjsFL%N7o?4ku#DHSZLaML@my`W#Weo({7kd$7geuKRjj7!M6acTJQ`W@X5GIcPu)@sCLk6DEE=uKp&=(xQB^kQU<U2e_<Ih1Gq!;uTg;I+~=j*<RAxQYqy=W&FhF~}G(FZKzcy-z;fa3)oa8-cU>q9t*7smx(sYd{Gm^0P=&|&^=Xm3D(U~s!W%^dLaCs$?msubDi!=o0>{>@=pU08RX#mB1(&`_l+>h$k=FYqo+>JyOBNsCZ2t|7KSANn>Qb{mvkS63-e6}eso)g`${E<Re!Yf9EGLi40DluH>q*qkZ4x+Gs~sj2y)!}2&qcy-w2D#4@{VAEPQD6sEikQbw7Bvz{}ND)u>@<pTwykw5*v9K3aU}V7V?H4i6_&@Ryk?3*Pr2Uy1gChYp9s==T$^dc9+7;4l&2WeOjFOI=@>RccUyPHHq+esrC=9z*?NfmitJa>do{EAfLl)2+Z4qdA2WuPLyOY6w$^`Y3F^nx=qv7>9429rpZg4<~y_{_Xig0B|OQ065bHMBH3cMEZR(yk@Aq6uzM}>73;fQ0tM*aV)yW8*o?|9$$H3hwRi&QI~x?%nA1Lf-=Nu-oAiB!4St;f*5@p8NzodvH{Wdu(IUj!nfQU-%(q)o~nz;KC4%us@cona`@kTIZ;7YNkqV4V!(zz7V6=Y^i0JF=t6ER)`}IM8{?5BsEBIbMG1%b1P6$4&J@O==|3l0-=oe}5lVVt-1VPKpQ!VyEv*LHcMdRXDZR>xLI9EYB-M4NJb6^SG+#rsuWWON!_J%EnV?06gw=&Trj%#q>9i^XB`@H!#7z<i6W;ZaMsOUPLM@F$eB0O_#@*>+0rSf`SgioMP<X-HW~JT!sWjNbp(X`_}Wk{(Aku!wxcL1T{3kb7jT4{LH!M_wLMpW=z(TODRq6F-etA<bU#d(&jcHV!+4Fcw;lhncHQ&ARg$Dft8SPJ1~clZA-;aw-US58qJI3zsuUm%t=wx_GWo3Lo$A)jQ#dbefe|M`Z{TjY(-@-UgV$AZdZ|4>hb@rdaLC#FxO!S9<mp>d(n(TB*pRre{>uV&+dI9?mg0CtK8-~_GlS(YL-WGjyTyNHJz8uq)AK@H%;1?jZ&Z(cY7>-vUI`pqMuIgr>Se9tv(ui1s&WcElj``vNPaBiG2!vRyyl(KYqIwz2QqM)Es5CQkT_dQ<*=bO)tG19{tg_ynH*od9#|QyNs`W7Aq7`kpKcIPM8o0IRK=956(v80g_^cNCCN(;;}m<)lgqOm9>Y>d|32G3P)c@bE^f}3u@rdfeJxje!;z<u2$|l&U@~==g>A2RrtS?LSK!%HFDM{l$k^73+8lQwYKdyYt*u2$@)&7Z)AoW<R^ND<P$$^g})aA8Z;*M!1e33Fq4?cOpu@lhJWRp?pDiY@<m=;yJ?cF)sW#kI939~<^~yau5aa99H~XggOHhLS>|0v+nj5MdcO5FIs>}3`suScuW320+QxPu0Y>qCtOV6H*Y8|o&cECE<-5#TXQUSH@A+=!uqCy~9_K1apCz-4S$@50t7ktDF=K-nh^X40fZgmWNpHw&1!sNlR#`eV*Br!2D@%r2usv0nYOA!B){<oww9UlO3fa}W()@N82nt*XryS78?^koH@3eJo|4S+<1LVqb?`mIe^f7z*=Iqkr=}25ZTaVZ8@7?MdS|6)ECC^kurw@mi!b3C$h-j{hHOo#o5_vEe`N-p$y+<Mn1VIo4O{Q()p!sr`M2rRVgkLG-q45j>QH^5&t<23}cM~HhJ=Jkg=Mxz{{8F;qbrerjDRn|gDZg@dqEbLq$3xB!hK>}p!v@3y5F*?_(lS&4A$=oxvyc-Rj}jc-Gv^zHQb-TGL5CXhPR}#CP1161r{`%4?SNw#ev$<Vx=M<nmV;sn1UpcvoZbxzNpNqhC5nKFDXO~dQRyRNxKKI);qSgf+qnY-L=h%TF+}CJP^Ya>ntav=3SwYmDrIL*<r-FJ)!Q<%FdO@7*LZ{Z-mJ!qnaOcaF$1E9Ec29<ozkIkqlRyX*0GP_I$?^luCiEm1I4vtw5Y`D0>y&SuN_$VU1F;rQ+xGX>5c6=Z|1I!GSl8J|HpgS&RJfyv#UQjj6bf&#r3<~eH4F~rWO#jm9E~je?Mow;`g{Z@iunkTcp=&@1)(-)^fhquN!;xayXn??fvW%n)&IOC7sRO)tegwd(nXhE<2Yc7H>YD_%|C3$9qgcVfb<BS37O3-PHHx%P0M6t>vfpm(p|EEjH&YHLaKP)3>_XvhLcbOIH_5lk&R^mA9LFg?eZ*IdiJNuSefbuk)rjO4K7eoJYfc-aEg$;N>SLZeE@)v$p6?v&r~+oO>3Nc@MAZ>K@J)u-=W$So_tbw%SYdt&Fo|mblb*iQHfy7u|it!!uUvF4JlLHy+1+RQ<1E(H(Na01?g#FL4tZ-*B|nG<$@jIgzpC>oxBUwe-$g_itFJP=IzD34^I}2UfWc^N)L$X(3T3G%`_K(x=2pwlWzp3_}V((6&tyq)82va=RFfJmn?2X`8T3BDtw<6Z~mGw_x8EKk*}tFf96b6NK}w&dYX@G|#%n&?xLY#(0x5&%dm2dAV?4dD=~Z?V?@&I|;%;-zA4saiQLH6&gtNdw0iGe#NJS!VT@icUg+c-S@1A29Cg<@y4mN(_CK`xEC5Y!i4#yuwUg{uH^xDhehL*l24Mxa~$W&wd}Ul$Z_eo?4$$>FL*whw2r$v{@+?_2J_Wf{<m7^+hy6DpSJTut3UR*tLi>l=0ND*|6pyqo+V-5S=0P575hVxlwwaZX4vIPwwy?kxVNZT+|yP}dO49Uumwe$%%AVz7FC=E5`E6DW1Bo6NehuA38V7Fp<RBfzA+~d?bz5LO@k|qbB@KveLCB6;zfFNl&?^Qyx?m|WpKwmw%}?tY3-eIbwN4mVna{nJ?o)I>u4F73O(*9f6mjf9=b^G8)=&*nqXVhFk%K@552LP-&9RV%-UW4GJjw?U3(KdeU25+!M!$2Fw$6}Lg0gaSB{v-CkO&{Qixt8x>cmW{M3AJzD~Ozi7q;(vd~JJAS+R+RMW%Grju0KoAk;?GS;KDn_pKyZT&iNhb^6z^S>(=EDK3Mm?V*O@L`2X%3L@pO{u58tdQ%c6N0uG$3-MDQ5s4Np}MKv&iC%Jji5jw@}ZUXG*P_s-5al+iWT#t!X?N@CP@3n1i3gr8fO&eh(~^p&WZrg03w1NwqvtKD^yL)Qey@Q8W^zwjZAb7f*wrRK!XRc5;#y`ApiqnLNFtn7yvU?_6Q0U9*f7bVs<<MJUgnVgIQr53vX6!>`>}byJ((r6PGOs#{>!xJb!aeWJIto&s;Z1Nea%!Q*cPO3zbD~@J=bW=wj@sNU~HX0Tjxy&n#S;l_}140dDOR+MGZ^azKf_U939(KR<<upJzA441dO!dfrp4t*usTr(LBP<ENqU13Sjr|GSrIC#$KO82f97A%bWDd%+MXU<a9f3R7zJ(kAn(HTpTP@!)ueKUPTctw-h{+-AC{;INgoZm5%F7V5dAkKMH8#g;>In%}D}he~B!p;9Rc5lf(#IDMxs$8pT8%FFTYtoF)Rwq?$(UuGPhTBFgLtMQ;RpCws}EcBBQ`;>g6I;QEtm^>4-K|5rAVOS!>lk#{l>{c-(63r4;Dm9io;pZbt1IhapQ#+MKomLX5ly>TbsZvWNb1X;GVGqrDO?SJG?D^|&swQtXo7A^4hi;W`zFWyaBEA?mW_*M0l-?&MA1+0eYLZA8Fl5j$mc`QYY*KopS1x3rYFzcOTH4;*<*F0RP*6G>fJp-SHwwehBDoVVVR%6WC?Gk(4J!HQ0~V{*@@L5`%lzdlm<)wmg(|(WY{l!`rqTVSrM&jXGRl1-hao~6St5NW9CEOrqXtR?0tsNuPqtlzHYR#f=BG|ieJk1LN_9-x2?VjN+B<~uar}II96=D=Fu_z*_MD?snLd{#KY6%MzOqAbgP{C~o{2jJ<b^`{C*_{PDrS;nxJg{2G~2KH!<|SvFWcv-T}qzqZ^OTKd>fyCugug*>5y2VQg~M<8zvcp*<5G}cQ{ElG!!sYqXZH%XrV?A9mLS#haxgCB6EUOQVNOt)$)W=%lg?Lr{m}%+)wS4r=+;bNgdw_Be$b=XuC*Jg&3%`PfSisq-cIB2~TaA;`zdq4hj`I?UU%(sWVBulDN!jD>QLBb?D9dvQsF)c})zX8}w17TzWcYC&XpSQB<~yYbnu2@s!9B2+dFy@Y*W7qXL>FD_Mpr%`hBKOkBiX-rg(EPVM#RF3DsNOn^D1;Lgw#<Dt&ou`|BdqjzphsF6NW%8Mpiu*y-c8daaGa8V<Tm%J^Q&duR`P`gQ1*sXwNUu$1Jog~pV{`Pj-($;09cH;R7ts>9voV3`is9`B?Ew;OH-jppaKesxoCek)cx4<iV0k;!f_ZDAt)yA}Hll0QnE${7aKRb)Zp-SKa8ZWZ57wJtE#(QeD4o<@)ixZtF8wIo)Lmv5ZDZ7;|=az@*yN9JZCPJQ+5{r~K`>iLH2;8mL7VDKDU>?+2uh#c=*LEk?a(A|>$78EAZ~yPTr4DENZoS)KZYyoLk|=2$N=x36q#HUP<2&^~M_+pubE-=M#bn}f6-G+cW|1QYO6P8rKe_j2w~xK9(2era8Jlxn*`DQcwR6jwi=X2$K7BXjyyl!ga0Z7oYrSEz^Z&#y?`-*{9oONfG=Q91K&0ozwYSJ^rEja#6qP=<VFb~Np82X=F?{6tceqyX0&W?*!5{B(Icsh*DO|M3F15gl5(6|7g$Yi~JZhKg{jcM#+}O!pKUaK*5*TC3@y+(JG)ekSy=<|Vhlg97tt8lnLsI8^#+H-st&{>r5zZ!~FoAJIG$#<qvvxUWC;8l2jwE}2dFj9PK7V&+T(hos+IlH*8Q-5Z3tC8K65`n@5sR`|EY{!0ELK<lW(z81ZmWZyeIyl<zUv8|To}r!`%^ugQd$^V<bOtcPN_BFYegcO`MgxV!QLq;jC#I9cg6rARl=CN=+gGi{5qD+y<M7~@4*Vg!DBLcN7F!b+$ERsNu|DfNuSclOP%dFf>%@uu^q3@hKU>p=-|Md2+)BsNp)lc%sD`Y89);i$dtqeD@5{mq$%sTm>$zNdP(av*WGc)7>P<P1j^LvjYe6AXS7{tT#{zUm}y?TV4Ym(pasjcA@dlSr?$(b;mLs1HYju!E|vozOQAMr44U}a`<s|$x}+-vOYy2ZCArbFkEvqr?Ru%)<zB(m8#Vn*N<G@$m%dU*+qkm1t{wCrBTr0H+QrUoo2JfJ7j}c*>OM7>$z;J|uCx{AzF~4vC=cdyF&opePn)#zal^rljaCc{Eo={kDbKR`!7jQ-qZHCe_0#OM-i!0Rn#=y;_67-)O}l6#uC6?{6o;(t<G07pwJE+xiaEB4#Tv~}o=P5%tEOvzE2UM(<XH+T^BPJ4sf0Y6)SP6a^f3_B_Qs~^l0upvaNIl8A~^^ubwm#p3}68un2iAXXK%5JV5Ej&Uc#xxN?45aJT3%+CJl@jVuKx|Z17Vu(HDYxo3<-(Q6mL{3S!8S2jI@&L`L}0z??=1SqRiYjrPk#BL|ad#^_NBrIb|T=%{fdV+xBabd6jt60GB8+5j;oaGSu=2-2|w1b52xO-GT78{_CCN3QbtXi_JnXP78{9?xhrNjw;Av^VIgk^3YGg+@fBlxd`?S6`gLdkkSV^F%UNL}r>yV>3E;yq{GF5<)1ISeG?(9n!YC;8kaXAoo|(`V-fm8?4;b{6=p^@W>iwBX73+sr-nZx;9T0_UY{M2#5XUqF?{3<D!sQ>V&f+K^B)Nl$nUaT-LhobBsos%S0S;*$wi6@!TaN2!On<0hDgvoRCb(NVXlMe4<xtCILn#M7^8x7k7V$uwsE}Hi<|^gF@tb{C70-LA_1wsK#FFp~;%hXl%VZg5q_<3O2wP;RYIFU?GGPv}=WtoRrQ=;Kaj7IWM7y7pZM`F(i&v=ptY9bhP_zqBaDgg&|RtrcX6W`tegHKMoQ@2_nbO(veyWxjQyp^R{g!IQpTBJhuupj1_+N%5GMuQbBF2sJuEmKX2xX<usLsSuD4-tQ@nrxL+N`UvMvKKtW*`O;@*FeW@CiJnnzpzB)<e+O^c2<~mir*v0aOMAAvV-#jA-4KU|ioLX?bpUD*mS7!#Jf+I2w9LQ{?xpFI)|1u;)2kAH46WC2j(VFa@4|&F^%s=7|E%+mTL~6O!iPmj(+E}MtJA2Zc)Ho2*X9KaWx4NBl^3}<AxTUtem09-HKQ>v{kIM06-d3zpX3lbG*weYLMsJP&LZL*+JT!>FQX5V;D&?N~mismn$^3S>+UogcADGZ_stL-&6^;+Zg-&62KmKXvR5;E+0kWy6bT|4fqX8g*0Fyuf7#fgBMDmbKB9i6d2Q&i<(T5PEqzEOFiD-_(Fw!8Si~<8AFat2a004R%Z%=9bxIUU>pmgbV9Mj@pc-S&gi;TA-IS;wAKJ;9evsXytL*wK>e*rOdU!GKa)4Qdt2SxOyV5Ox+dz>W=L51Wa#^E2sgY#K<FAx)NP<?kHAZx^<MFKmoecvFG(x<gR4KM99m}fw@G(vmgn48`5-{>U8?nnxfS1V3Z3ngc;BijiDjti~1s3DmyoLhX$RzRmLKO7;_A#veIHnamAsM{SAy@rzsWpn@9`!TN$ULc9-WZq)P{3cWAJEh53zd4Da)ShPcF#MMmH`cX)@;KXFg`Y^mpNu>(@c!<p27^o`k68k<n&e?s7*SS~<L%X3f*V4l@K3(v{e*ViAP9NOM;vbrTK26%V>87qT3ae(7~5xoXvwk=?vq9YPm9aq^HQ?=QLyD3DT4DuEz}eunm`_+4GJKD43{+gITH9_A1hw8=GC3!V8J8c%GZf^^F9S@(?%k||JU&`hJUuB(k}5$@0pA}AV%(hU@SI)WkYowTNU`Ka|b8($PH#<0JFXsW0%FZtbk(l-5igQHAt){(&Z|ix1grYSEG<^0pJg^!4qT!6dR9ue9P_jBlohJUp8v@U;c4Uq8%G(E2bo-6&`$?63V=p=k+o3_k;3G9SKdv^Eg(MB;1M=rjYneMq@OEsAfMVBIa?4hq=W*X)lkDxV$Xg4_G!#b_Qn8B`p9h2$O?c{%6ejE!c9PvN<G$A)3i)@>$hqn#<r~TOv{DBe9B@NmA(=*C)Fadot2P^FbVHwZH+up@m(1m0Y;%VIav?lo!c27egC7dwVSokYRrO#*e$ajuqur+`8|Td-$LY>y7rgKWymCrm0riUSF)M%E$eg5S{snl93l5uq*(yN#O4>5pQ{C3u!9M9!bA;Bisw2T7FP?H-`3P(fIgw=2H}Zs+;W6mt=2k$SDH6I#$1FNw+lWHB^uZV7_YI(>hNWW%!aeq=_;b)?C$g=hFT-v??vw`F}i5JOgcA`eK(UQ4qVECdH|ZC|yJC8#i*CzwtgCm34PD_$lhwf&?aag)o@lBK|9KPl0+rrr+A#?+4B}qD=dj5dvkQ-V((94VW?;L?``3BXr$(#l}NRLx;hmm691Oom}JQ?X<iO?1l~?F2@NegN7{WgbfB}8#&{%p&u?FyXd@7uSAO+fiV~>I8riWNmsXpP#o*+ct24bmcxMaN$R(IR>YbYK(YWPgU)HS97M)Sv$FmQry=~GM&S()24VW&uqzTwS+&A+Z$=Llu|Y^2fjx2|DJBjq-~dzN-&3Frd0B(XkZ<L&3^`1s3-#|Y3roit^69qN!y=>vghLyETx2fh*JYX-iis~%olpP9XdT%UMyCEuuc{9ieV0|XNY_Q0OC{Y0_kv;Zk%*JcE0lB4g4&7^N3r8Z0pJjXWH3hcyZylAf5^MLFmO&hPgO@h)QUxV<&P}9@gYQh*Furs7T%v`ee)od#QEYWdbgbt1sUKbeyfUtHY^MQIY11^{Xy<O11hzu7xnzze_f4?hO;?9xa(Mh6~6Ofu=c$X_SC%aJ26!>Zva(voUXb)?CQhTPlwA9yVDBPSMAxNMtdn|g9;FJLQFbndM#J3_d?_9HOak=W~Nb8v4l>%{7D`VHACKK)Ebd<G{Svtb1bs4HEoaDEiw(unXy*#neRqroZeVcO}Lvl2!mY5S3jlzx;Ew>$roAiFtJ>(<&zwhu#><9DU(3}%Tb*SYosf*>~Oi{*r_Agp&z_FF#~1(((a^5k1tmIKuov+!ec-k^?hdkwhES^^?bWuv5+Y^tXO1%Z)$~psVZt80mu5pnlKmjt~y?aVE1y-VzKdr1#<mz@7i=LT&s)RJ~0k_Mjd}4J{W|3NXrO}F$P%P8+h_6QNu?-I~rYuj_GwiSu-|(n^x_@gX0IahnKzFc694(yrr|tHs`dg0aXVQ1|W_;6Y3oEE(L3ZLc^9(^b=fqrHd~}-f*8CN0yeh{9n6H)k}C6edZrlAlI!IEq8_-xTJ|PFu~t#kA1G&&x@x9>YBaTq91(DSio*f-sYm8ks%m`gwJRb{JYzp7)ECs%``gaE!NlOCi=&)<|O_8`UDo*j2b{Sh$+VBdb}3XaOzr*R3+6KY<IL089k4jLu|(&atF)()|VMgW|9?iCm~0-jf-?BdfR-v00q4!q8q?cg%*#5S&SR5horC08?3kR7`vd~`+MvM`g<5R1wSO9@x_X`%ksw!ma45w6~=08uGQu8fB%EEts%@<>sT1(x_y>B0KdP(I4})O(D0Q<AV6FjSLIexeLn0h?dv9|&tV>pxtNzNS;C84N4*DXaZepp`5k~!v@+-bW<@_GAp#ZQ%m-l?_FC5c!!?Q80y~M!L2N9(m)#H5aZki*<vw2BMU5{SmxO=0cvGVwjMy*k{oQud{tkTU@$!l5TW$5+CUZKg+l9>F#k0dIffrnXK?yHN>Tlo@P@JhX0VLCd5^6ehJ5_XxzZ0c>pnrwjQQ?~1S2c3R6+(U|Fht|yO+jG2>5(`B`+wqC;zDMW=1H6~gKs>I$dzT>`Y)qagYBLyNxwYCNofdsD7T+;v#D4qu~;@)EGEfgNK|D;jmMpr2bB{iMgM&*K(&7=BQQU6ry7zHq4same#NfTY+nF@HIOgxz*Z^gEgBBylo{?=>E^{dJkjxq6i(8h<NsAOPJz!a1Q!$0RBAcF3xrXdb374rA5htxIC7>qX`OonhiFT5o5>jcZ<BypbCQ2)^?ng6Kldr(hgOb!s&fZ2I7GQ!jcI-`8L$(-N%pGQ!&%Dn<yQBH!!nXv+hsn%yG5+enHWW&!=eI-)@>fIuib`h&=MI*+zw)iGra4;f-wguCYQ(Fr$GLs%w7UrU|#O}zbJgHj2-KAR_clphFJ9rFzDLh4o6CCe8y^-^o++35Ar50$f>GU_Kd`!sYk?NY;RnFSp{en^YMUui6GZ*l-vR)K064vy^4aW)6=!7R)1bI!6a%_zSSqdK}^`&JOUD`ART>a^}n)eo=2C-;m%*c&*S<=n-&uos-E85=`w=<etL0GsY?lTAU7C3S&?y_4--FfPmDas#HO=QO#JWX>&w?slm|}VwCZvCZ4P{R*s<;+F4r?*gvLep!_|3rPqtVIhB}5YM8b5>?<wNNzLc}LH=*OZ&`N#f`@75!;cybkZZDc+jCP{pWM<_F2v_y}Bn-2U@zl)cYHMk~pX%BwS31$-h3XV5p#|=rW8w5V4MASl@x%?$6=n_w#!B2nq_+e!TIwx8VC_SV?(7q_EZcyT+llfxl#b58m@}SE4>b0IADN^>mE+|zO4hrkWP<s2lWqrbm~a=*hM;vA9qbV9sYZ;D*yl{KDz(3S2pkU0HuWctH+@yK;-Zne<sV=cI+Cc&@FFtKtS(#ywHs(0RyU|t8~Ynq?LS>&(5g=XaMl3aLa>||4Hc&;obYVi6xU%+2<7NaxYNsaa^vBU-blu2HJua3Ey0yX!|^_7JBPGH*=oHY*K6Lmf0|)k&WIwhTpf*39?+;O)y2TZ#YY(Q9}2ueHlqXTL`Lw+DN}t(fs<?shi6v>iZS{I`?IZBkC%=jdc2MK3!(!wG>ba&ig~yk1)nrrdwS7B>;!ilAY<olT3<O>j)VIZ)T)mQcmUcUr_XJb2oo-FDRSyf-n7?y^H;2^-#d_X)F9ivWp6WlL~1%D&+XONm<)B)DLehlfULm{{8C!YXGz!{voqEx*4eNpFUd)1vi92{FG+#1;{qO6LAE1mb_OPL3$`qj2=8GfU6E`7t)Ber*0qV9*v)VyaIFfs8l(<OS2U3AOBuy=HhKbQvglrrrAJ5ACd}MuB61KO;6^sh-H$O!qCW&dL~S!yj*Xj>9Gh9dn8p#HAFvw;xEw^Wf%ou}aNGa6le2~TNH=JWTiHOllg-y<H?3`>km~v@f|v?b0-=Ie_`}pujrgRUo=@bU0Tn;KQJ2;!4W+|xB__@gS&^*&gUAP*gV`3U%yacXP{E`b=AXn>53TV4#IHmS6*0H)XzOe7W8Xx^6q-Ak&iSS!yQi|bO{)7*y~IX5tCP;M%Fp15onBIjT)>X!VnAsi5h&fd94+leZ)1*547~xROLM%zTP=I#tL8+2x?}TraKq@mbnWe(n66_|N4c8jN4=$^UQ(1%`zK1B-d;OX4hipl1yATzxKY|wb9?_2|4@d5t?NNqobSx?_cmo6^&C0ohou#!O&X28cBmh0shxhQ<Y+<aRbys*kYBz_m1p)P`OBDZciu6VDF|XM1Aoh4GUx4QrmjP@`6ndRn=EZ@e!!)}0v)1$eBR7);-!b|rP{)>lX@lEfVZ|C#6XCScS+UfP)hQnN!#c@C@09Jd)dT8#m(H7MC7<i3sRoNM+wM}(1}Wc{J69~PJM6>@5LWOZ8}-u?j$0y)I1&A-1`U*JB31qHNrZkG2Nz=Gu$gVHOnh`q>4kwsLLihM5p=fgaa0If_Tuugkr`Q%UPn!wW<%+GwWCy6;KlLhK^?SZCW4aj<Vu9e%*cCB{#o(MD`SWF1g}qi&#1y$;Adsz%Cc0D*=2t7wH-|_n}96?}}-$?@=4o9wSBNhj|phM$N;7@Bga@KCCnJ7JHW;z#5$QOEAg++PwqXCpwuOI)PUdL~<tOJT<Le*GbbaL6zMK*J<~kiZ+0G+Epl%u*fa^c0zNgy3TZY3NBVjHa@RAj!g}V6x(N}>(<=k1!k0(R?MHeSDTnYb2N{UqV7sr02h)d`p1Cl1h{qeBQpCO%o@pU=xFwSH{-VH;h=zZa-!pKGP_bB-*&tl^3DAmpJe*uojo+M6DsM&!g&hrM_26tJf@Q7TxftQ3UC!oDdboMi+Aj=2OmCzZ6W<+PvMM5;Ck#-E3zh<D>4{nU<O-TAJ?(nq#w2Kq?}$F9DG*U#m4j<?CXg|Ojm$$BAC0^LbVJgQ^JKTgFn{8%S`I+q6*IbOgz-lKdiqGf3@34-&+e^>&0tFqc4Zr{!}y0B>MHME~Wf}{OQnjwj*6BXHt+fm^JF4vAy<3y1J|YTB~oJSP5uzJFt==8yfD)=};H`L=BmcP)Oe406@v26uA}>y3JQWr~r<siUU1`UmCS0)e~7qK`4+nzRKxEJJI8}1_zjbsSqGfrrI?1WVuqp#2b6VF@4*F0Zk-Xb}kSH2gn<^!|Z7wJe-&*MJPcSNmznmq9uBFu}DNoCLJG1s{<D!+Dz$7K;A=X1zH^BuC;bB{Z=>C?Je>;+=(j2=}Ucl;+F~kWe@?<gube(43FRH=4`o94HlJ25UEgg9QCk5i3ZSyHk%$~`O0lvtyHw<^Q<i<E9WcV%0<N922klvb}w?UM&_ec^`F4qVQlt{INpRq^UF-kcxAEEh!A`0LC?dQR>x%kW4Hbc5kPTZc<HY9PFD0&Gapu7n^Gs4WRgi!-<uxMn<Pl_-0w_D^5^D>v|{0C5gwwAp2Qw<t^6UU$~a=zKJuUPPR2_=*-mJ9Fu}UdekfnhAWz0tOM?3)J@(7jDzA|pNSCmUOge2>@4k%iz}UqYviNUMXc@w`_;w{v7tX>a_(X(ZeDoF`n9tQku|G+eShV|@oW@niZ&9juO{4x>V6(`!?Kqt6E&i1lCZgLcF>lCRIK$i1XrrZ7{c>0#0M86ExKPNFR?G$5=!@*nx)7y*{r07)LM#R8N+CNnl0fq+(s+PafNb74DF@&-!Fk+oQL_9p%oWOTsqTN6%q{Il+T34XsxV%6R-%-{((O;6r2?|d?z0(8)j*dCKWK~=IetgrYgoy0z>0mZFM|Dix1CWIj6VFPpc5WFD?%(nk}SD|&9W@~8m71BvN=3ywL?EMUBY+w9XDVHO8$~~H#0t5uAEfM)y(OOyWCLsUUHBp>_+O2dgVtNs_xMM(;Ns1w?w7(nHu%gc16v?&cLFNS#768rxO$}X_{8beMik-2U75}EX1~Fo&~)l9?n7hQS$ocK_4_b=n}-&VmWD_h&<wYkx4&c7I3YkgHm^7!n9Qmf~{TdGf{g_uuDh*o=}VVq|95}ndZ~Siq@~5-SnP7h-^T$k5>MPf&4*-43*#fbdO=doPn?C&3f8AiMtCE5T4uqoCE#Ec^!!c_g#><eXW9ehbjP?(cCFZPN#8X(=!<Zw(TMzM_P%0_X*+7-0%B&Z<O?dSw3f<vD)A0XutLoRc9-KG9X3p4I>q^lpEuQH#mMMy{^-Rn?i7wlO^^8&6g4RL{w;fF)?oynRevn=jl^9(-P$~<B17e=`pThH{*3LOMw@5fv)Cm!yJ)L?VGbE?9K3cRU33O<2fEn@*0g-<SCZS<Iwt9LojZzvV;_bZ^N#=5htL(W+2UE9f`-HhDUMkw#oG68gFn=hE!d=N)fI)Enl22E}Vc8l>-lo^y`iwP_s7RA$O3`1cf@3&zlRN*m%7lPj4w$t%EppNl#rs8Z!63O_qOPx;2b=ca)ltZy;mPQy*f2vp^F@QgP9wU9fs?h?k7w2bqgF>VCI-3<|Sr9s~TlCP3*Sy|klTR(j(NCzz$k@}yG$#AaDM_RMp;dW*MpGqcyeRNy(|&xm%|LX9qCu2z%xJ77;*7?iW4N^5eBkTgTs{Xe;sCk#|g<qcfTYZ51k@&Yv3X%g<bmBmcOUlktRb&9w-%AuV;PB3|>D8e;c;J571EaA`7)QVi~%;jvejaUX0fCrj-#&;`KFvogaN$d5_Hri>9(7q9}%wbkj5ZJ0U*IV9d@iI-<e**lYC1!OktDqd~o!|D=FzM85-d6<liFMEq>N7SB^$+u;d4t79k|mV706q^#&|<`1t5}4`m-krnS!X<~unBNUSBucBwzfeMsj3Js`{q21#F;G;>-mfFth)k2^8ljvT78^O>`{`~JtK0{szsCKNVo#EBjVbA6Wfj-Bcj9KY>8RBvWDQPA`pVcJyuM^-AkCn&M5z>E>6cOUh-T`Q}{*wcPX?+u>oFBkW5{xy}q}!<tug|x(S|4x~2Ib!}SxuhTC^-TFlU#mtOr5cBF+6|1cVWl-S4&J^XUg{rJ-vTxZj65)tE-uCkZBE9jT}Yp>E$nc8>6_lu&H|A?6NC!+EE#AG=rv3{yOLDoi$&X!#Fu$O0nHYplhL#ep$inFTMf@>Ios}BrzdWl`axk`Bn{IKVg@_EC9IpgOwDX76+>3w$gl-HAD6&sOS4*wdzH$Ww>3<ng+yqM}|5{zus1<RO!391ehDkF;akTUl_lXz3^VyUqtz&k^^pUe=#XpR9*pW<Uct4CeKFi0Wo)kQVsi0`sS0bUPyCaL5M86B<=m0pfvuo4W`?J%e!K*_2u%Ly^p6-#Ny)Ht<pLSpsJPLP>tJHeE7g5;>YGwcHtS6%6$jh~+2k8y{{k4b$ECyc)ntTF}JkWm2jLTBDI;ZL3PKE&TkX`kq%yIvien?V!@Z4>&?5J(vDU$5QFaX~@|TB)Ig*x+guJRhkykIwlysaTC3_OdwU=z4)OxCJH2^kHSZv@If&DxJh<aEWz!PXncQ;t~|SfC!%QH`$;8TbNV~aE~SD3_R0xj0E--OdEoe!`Z)%bMgC9(&OrA5RZMofM#ot07F8SXQ^6G&u&)5ra?O>$Dj9scL;|30W^*l8+Q<(H%ryz&=MWj2_PwHzP4#B{vR1h<Ur$L_ai;n^2xE>HHkC@F8Qok{5|}?St{X0T3KwbLBLcW%!n>Lq-VT`jin_hOTU5+`?;?=Sz#IHl_O1zp?SoakbDx4s+S!zvc!76MX7)t?hD-l+%uYL=_k+k&5Cj|X3G$#d)_PKg<UjdkeOd+_2bhO_tfEg*fUJN@#J~`iSso#G>;||(0QeSJY~T<vyOYv=m2oFm;O3IgSKq=U(jhg_1mkli^`skR%PIxkOKRalp`3$ZiD;`6-^lyTgp7g%zVUQPhJOnL~}`V9N<X8jbS<Gn316w=L3+wV3u>_OpMJd8fYMZ!x}E<@m63Cu#ilkV|6!}NYy(5SahjD)2P>L^yGsFzzq8V3N>e^JEw+!-vze)$GfJ>E~!v40LWI7yZDlKa4;52q+QADC%Lc@ALxn~et<d8w;kCP;WaOipP3bxt${kDA2Gm-a5mPa0>n0TR@7C2Lw=@1&Lj9#zYmT2^poJljvsqCNf}HEg+NDMw(&_LP%3=!F;n|HX7(P10q2VfMpDoVxR};zg;f*$KS!k|o?Z6sU|}~*2bRYmZkx-G%+e{DX(CJP;m-;^9(geXE7YWs_UOB3og#0~sG9*z%S*#7bR$2Ef_7>j*<U|Up*{#qNh9A;F$`1G%APpbSle*t<)CA#&v3a8PNuUaH3?i$E2dh&Yv;sD%i!!Bwp$4P1EaFhm8Z8ObSWfc5w6oIPtu8crD>(;FJfr{aiw_S5*_SVt5(*6D<~a3V9iVa%Weow1Q<)Ibj^*AveCtMZiDm64j5w+AuYp6PCW9w$qT&gMyO?wNSc;c$0z!1xp?~lB|MrXMU;S376+5yGJW!JPZAzwwEyVmiM&qKu)K?}q(~jJ;yAzLY)?BfyGA}{DmY}_A%{?}OHXdOL(EB&-=y8lU;~6%e2j<6OYyhh(MeaObY!x1SE`|s{nVpS@$$KRoN;w$i#~&_`e~tSeOqY=XL3443Uoqg*CEE$yGymrd<O05X}S<jwqdTrnJ0uFfUjaY`)JT|z3q;FE6A$;v3Jyu<qnH#Ds!Rtb_O_S4CAQtbQ&8J53tx`1-a%f0z56U`sb3}EZm~yC(e-+c-PcqTQrD~l57Kr$JUunM!Ibx=2KeM6CD}KW|Z}F-JP0RKD)*)d{R8&Y2Z3)7(E5{7y`2@+l#yiffcU+w>tKJKpH=_4kKtnG^Hhag_NO_MCA~B>WGlM{qZg`1DY`HH{XQa8wcEh69~%%YDCUv^LSNMb3PddZ`6CjEQ9Z!`?fLnuz31zPwK)2KeN^Ba!M0oPcz+RfmstIR&`NiBG=u_#F`~^G(SpyWJAyxMOEXUlLm&`;fhWP!x;G+8)RzPON-Vo?I&+^m?{!ISJ`wgftcgADVR~pv1SKQe#2bKtj|=?#@Cbgw#}iy61lF>et2kJ=uF6r{rLynK`d_+BVy}H;JX432#Ld1T95)vo-$u>h&lD23JvDU9Ygw{<3VFBd#r0icj#y-$K9EbgG?vi6dUeVqv&|f&2w(2fGP;PY<+=WGvqYNVnu7mInI#ZtiN;GT>hNF$IK(f#*bq4u-QYXyz~c(n%p0<Ny~1XWTY^#D&-N6HCOJ1C;G!$$(o<5>1z94;H_#3P7tT5)?MX$Cg*RaxBe0v<lWY6zf}*8-fLHsJjflc=D#1LyfE{QSXvNa*m`jnYeCmwC=@x$<l0Dgz*nP2yc^d8FOEK*M%F`lP)hQ>DXhJ?fKhb%hqXSg93%icg501faFOi<JzZ`=IOZClAU8Lk>lcLXznCX6et4C0@CIJSdsn{FvF?|a$vxmCq3To?fVz@^@JF{KvpEWfoqS6;mW_$<%{S(0P)aAHWR42Zot;+(%)blKbc<o3DUW@oXAXQ5)aLCoGZgj(2Y!!c=nm|nsg$Zb?IfQ1{2~MbJL9t>FEC|^|NPyuA+8gzjne~A2KG9bT0}#|9#N{>1bQvNmle)V>)UQZT%mTmF_EW&v3J(%Wsh!c{M<6m>Rv~S9H)90AA@0OAn?i8&_GNWJC6V|6qQ#?7UletD7m9$CH=v)jyEWO`iFx$r^+v#nY!9=i|Jw!|DFWeOA>)VFi0Vg6ib!?@?JS0%OXS-g||~%)bcy0+EjhW@*wz#(H8yOi*hC1^*vgJOj`HT;XMcXjBAH!dRV(4CtQ0uAsdu#I|BrWjxNl4-U>X5yF(f(SuF7G=k8@)Mc|M}@Q&4xkK!ZKT9xbB75*{Ny44_(8h1NKA2fOLL&Sni9@q#>2hvgE)ZhwFm`+4cpCfmmjo>^xMr#DAYq2Il=z540mk?s;Y6f!%5Zhl6U|NNj3pM1mSSN69T0%j(1o=`pqP}T)0K-;5CWAFc%V7EG-GbF2D-qRtvrJy92VJ{OdHOVV*jK5jht<X?LSW{6x}WcEoQrt{&GRLXl;M^!c;9I)Mu6kFuq!A&6vcTg?$LxutWFcNe7u@&h8w1-ft6=ISTbxK3N%1jV4~WF`vo5FBhLZRK+rj|tDXqEW8*nw|3*lsDl5rtxg=zP$e<A%*s?(ow-*TiW{^<vnq(90@#E%DKJ6E4?dB<$ke~*vI6QMT0G*ICLAb{}x8a;p7W?ulr!<|G>?&Pv^6);|{q*H0ErV2H@=O-;hI(kP3Ee?5BtPRZ49wVt2e4GwznPgoV8C#&G33brFgOtK-LBy^NUG<iB`dsCg~qt(_UWb+4VYKbFMS$Mnt0tlGuRjRivu9Rhe-}NwM(WUo<znAxS8BPW^BS;|Cur}nKoGd!3#d1`0PlUVGB6}cL({M%$oE-!eb}Q9~71`it?fb4)*r}Z^5MwaS^GG4f8x2W{k*_(Jk5Vt1-1@lY*WH-#f78%CA4<W7}=Q0;MsfttoE{xK1s(H#SCp8$CYS;tl1fp?H-_NC)*`DiO4=um$Qgr0qGY+SrMW_dUEW7{aF&H_u`(>FEO~V%8HnVUx5Ql(A{fC?$v^<!NO)lIig6nEm)V>L(=pzi1N9(0vTfhKm6%&XiMQK^l$&nEas?i&vr3HV-Uu@|)RNm$?W>uz3q<XDi}{{rHgjeKY;c*#KCiV*{H28WMw+H}Be9&Nr=3JI!%?i^sI|)d@2ET(8tF%eiWWrC~^^)XKq$uuphA3!VWQR5T6<y!Y2D#l?`z37ajny<WPPHKtn0dQr}Ff6S2%$)Iz4>?L<aWTZf`i0KZ^mbOI0J*IRDY(TSQzNS@LDV>062$kE3cCMIaWNe9^+IqB~8g8l27#m4JRYwNu_}<0dVHfc>r&A6Wg(rr{fKyzZQTX7z#hWvx8q^G%X5^dO-nyq!1<`XdidI=NuB4<=J#`Wuv=?fY4e9&z+h+TBIHfqydTs<L@GT}7iCY(MB~;FIzivcG*4cs&Fy4Vrx+_-s*b1%VNSL&**3_2CVVhlUphxu+7P>1ItXz|O@`Z?!xweGE5J?5nz2UTj4<AQg<G>G~tMIqZwVQ5ut5#JLr{y@rrFy5R2?u*uSvaM8v_9FE59>9aK<(;{=R*iPH-|*;8uMNPyBZ*iO-Qs$d~UA~+^6~rpW|%K;+$qfCU#|h?AttDGq&V+V*3z+pf10MhFfdVVqc4O>&l)~>O_TDfG940HUuG`-hg_jTM<<lqd{$kDS2`bc;oVi*VJgG7bn!)%JWXQWVoCq1)6-*%wHbMtj;rMMr9^BB2CTM;_DKghJ}Y(X1y-hc$5Sk)FbawemAsoUOY{T#YKfk4YS>~^*jV{09K;qE8Xb6+-UsT18}5?I4TybJ+<LxrZ;~_a63~iX*70h&abw+nlW!^XCTd({5AonHl@3^Fv}mXONn~_=^Cukvog<1x#kg#41o}dwZ#F4+7yY`>yiv`m1?HvjB8*N=ht-tvYtUCwkmXQn7|lU%PTR|4pGpkGynbdyM=rB7Fby=DCkQxI0WD_-r<wL#gtAL7BN`41$`3|+$+wDor=A$cOG2|kIk@2u+(zdKc~i7!X~<`-9SoF))h3zXf3-hg-i{0mu2Nrzl(2+4_mbx=dhHow9kkj0q9T-%X!R6RzyaC18sy}Qn^K?l%<JxRNpS3zz=%`E%Gav__U8v2EVwzqEt>AAJWDUsBlgK#7r=G>mJHpHt8wU45WoO5MSW}`s5X=QwPNSi0dL(oln9%t(3mE4DoU@u!TrKmySGA8tH)TV#_~k-yPJ)2%-m4wLa1kZ0B>7FpRt17wdtL_qh)ERmll_@n(5yIl0r&PE*FJX;iv|7`vOUu_d^<sIO?EprDUYb^seWv0}+SfuGiNE0F8ruk?Dui$6-P^(0p{xF1n`+o9vDtguA0M4kwUkw2=q+nWen8#M06I_uT9lkb&lBW27u=%C&%1?|<4Dg~YH$6Pc4XY*l}HFr#WZWXDjgJP@N#bkRPvi2gUeHdv5DWE8V5`o4>IWKo?YDbPw0M_&?@74j_)!llACp+~dq6CqJJ>^7>z0Nt=w72r|qTy`4GIbG`&V%0XIQDm$SF**F;Gy0yhbX5dJbK($!$?P8H1TSXC4L~>%i5ersOGz(Y_iibR(f(BtGgj;%#QK%=xrxFgdq8Fa~j?*t^>GSAM?gf+G;nKvJ7ClF9@cyv4~Q)fp$bddUE<5F#+GnqqQ{ESl`~g$=$p>(vEzS2$qG%<1vki|G#Sg&i(|j61%e3q1C1PMR6@bFe_~hiXqb5YDfsdfQcbYsr|1{xEtIaUb|R_rt@@WPXBtWAm4VJ3qL3LS$k9}r!vvDay%dVHQE3T^laJ&D0dL(t)5NVO6mG=5%ux_FwOaF)%iZiO%I}uI_If#bY{Cg*va6wR~}oiv4i{^+Blr+0jZ9RlwyYd>o->4XuqHB%ExduG1H==^h$(siW+*lH3~IwAh|e<fm74rHTq@_nKNDOaHP;-cLD`ka`Gb#OwT0aN^#$9Bod*`CV&U=p+%?0g9CcbR^I7hkg3KPqW{KG@G#7f&E^1|OTH5twGI9zZ-QLc(zx6MR=6Os*Q{*yeRcE-yAN8YfJjcnKJGlWnZ|m1K}?eTs*|Q*;`Mr&`4skLsnv`Bkwl{m&KHenEYLFn=oVo`vAoMnl1BUP+Cb(ljF}de4oI+iN=Wg14S*$n#((?ZSDA&)%TnmW%NCRQ4;3slyTr$bwsdDGb5`JVhwm{Yxfrq<lb0pk^A=|qH1RnD=RdziK98BS%*44=Rf_K2StvD9K+~Fuv+H{rW(<nC^wyk<#o*B3FXe2M#^s-UA`x}_V9yqz_<GMq23v?GbGR1Wg*;=tEd}T9w~CfsXIW#XqJFdrNtDgIBUShsc4Zt9lwq~(A>R)UZsl0OPl_H4GUV~`AmlM-N9shNB5HRGMb1)#b>gQZnUy%-#sHY#(dPFaAx9jvM$xRu_i2$G6AG#e)j?=f^?mvBNGnI<;0v8E|3$kMEt`O~Qv~M?AR@EUl|bMNDz6<-fmEuZXbndMB)H~z>MRp6rZCi^n?V$qYn1mExzB0AbWhU5A;(4G2kG%=u2~UGrvI8QYAJtxyJ_Hy+ICTsaEL0)kCWlC7>7FkBt+H8p&9LC_d30jB}unuD0p%Yi_=$dIxVoP2yswFmnBkManWTx&2bl9;7}0-?bAt@HAEin)ot8Ehr4yA^+fvc*2tVZQGSJ@k6=s(P*CITWY@ksCKIJu?WdBkIY^{L{R4@QP|T9{%-hQU$GVJg26iZtfV%q(HbAms@9EAWSEH{UXuRw(X$@m{c`kys!6I3nQ~)T6{F1QYfsSrx4FZ4ie%4M>$*1TQihnadMPBbi5wZeFHI?UP{<I1$Su@r%)ewIDwG*HUpa_azNqET3p1(SFUig=Rs~OGbc8N~`0$0@2GmOFil|)47KkWJU8GXUQiW!wj?X>Q+Xj!+x^+ZgHoYKJPSWD?k^7Ww;r2#T<EKA(`*fm1Y{$@{N2g-TK(FlY*EFWjshb?ltZ_0<pLB1roj^D!zY&ec8^S;G9c*oFD&>Zm`XF0$c{ySELI#0b2p#k=v6doyiYSdc2DiY^o9@QyaoGaA)G>UkYN_Qu<j-~kE@F^H)%{eHt4nm`Xm%<LuWaidd61T^S3sl(?O&*6tL7Mx>uCp<Tf+3ZwPwDuotje(J@~Vevn?}VRD5j_#!#}@;soA@~ss#pD{Xl1ri_8zzuT)NO3vyMej0x4rF<1?;TaAkdqB1JWZ*tcFqGNxoz}x0zn|~Nom_?H2x?f7&I8)TR`0tYFVW@w8bh~h{G7o6f1DjCiEAN+3f0BWCbz<%Yf<}03kQ;{P7y`4rO1XN3whXa*qwQXsR1Mt`0XxC-_K+fi$HrHxAHr*{F`aaR)3)QWx~;Cs$Hz`prfn4I@a+CaFP|co6h~pAsx7lLp{;hZHA4NU#*c}0?ywfaEqbX9mx!&}&Dd!>dl}2D*UfDvKhbmYq7Fde_*QiigmR#^+KXvv?=N;PETihh^(<!$>|x7$?qqm6^+GkW2j)s<Z!%EKGGG+U=3rf5t-{u{^U>8&WXe2QQG5vAO28cQPl=i1762G5>J0Dv@zX0_O3L@RSAllZgMu>dZ~N|`2?v2<{{`3-a2eV{aCkyx1Hl$O#k_sLbzMM5H0D_U1K6DHBTCeTJ#z}NinL?marlZ?*t7~3a=I%vSQ$t`udqP&bhW}ED-q@)sKM`#Lm>tAa4^CC$eLn8d}KSioa?2~TU4@N<6F;+vu9>QnUrmrp?OVJD?7-JT*Ea#6&%L$KTSSo?i-IgDwPb0Fg9trr<9C0;dw^N#!zSJ&!Z5;;lMx_`{X|78V9kHPn;(X9yXI@)<DE06X0JDqa(91CFLJ|k;lMKs&)kG9{CGHm>tefg0Bp15E@+JH)B$5U`%dN!`}n$i+s~%#TVF)z0Fl9$FX~Gk(G-(4$B1=Mnny=jcn0trmI<8_!4-`Fgh0*RE7%bW?ON%1kwssJ#XMDk&?Yh{HZEexQZ6vZ45?2iT=zMY9Vux_n<Z)P~qV&&@dCsw{%vo*TZ0dt{|1Cx-}Q`&cyt-W4M|)*BsywM@;3)<m|Yc#yVkKE>dxgex1EMfTqB2A2D>Pv&uMFpmLqJLsGAq#B7bj{Qzvxw2B^I&uvB^7qRhF9E;F~;Q5+YFpY<tA*CfTu@86mllBgNk+ubwSfFilAgBEYL2L{wkF0(Jy3>N?Rsz66D0AGqAvJ_gVJ+&!W17Ehnx<sN<r>~DgNh`Jxg5J~&Q9Qsk(xSPhq{GOs*kPv<`=4=v%%uQ(c(sUgr4RLS{+CZYbxcQTa!~(NFIq{P1ul1=<1A8ANyuZA<Wp*&J52M!<sA9GEzIqUb$5Q_J2du2&*M|Cz~tziQRmE@^^v3H;g1CZJ{*sco=k_Qp837_7-B^JIG*!$v3p_->IiOyC53@s^4&Z(>t#J0AN~7=}LH+po0pj%uzYCWbRT^L82aX%<dPO;~_egfUM$7ENO*UoZ~X9d}#yZDE5vi`D<1qLttFzfwY^_*}${gkbaT+Wl`K<xWS!l8mEz}Jaa13bhm?QE2s7mwFS*a#>rGbW?xiZ5O^4C1%?*AV~nKyMSmGIthGK509KA-O!y$}gD{Lb1SM0SC1}fpC^U34$5Ub+0T#07ypQZQ+SdB$(0A)*K!pza`FbkhSy>|7;e0fv{$d=iHp2k^M~gX@hDTPbAKyDww(#3ZH49%QA~>+-Gfu}V4r>GmfOYHvReLs^c{b#yC*Vbv)%kzXw(<9gk%9y-v(5VtRMnQ@KE)+tZPP{PbN}&Zd_u$l=kLt^XfiJD^mUGLN$Tpp{5;(T7L%<(Gq0ZCB1yIS);O|<;d6w9*^%kywzh?5Huu^MkJ)Vr(_o3Cpqw5R?s-*zB-c}U=+(K*uKPteW)IIxb1;j)o3>?guZ6mn`4cc8x4kJ`V0AQ_wtK8*+ElD=Vh~8k%aO#1z={9PnIcnC48?-zKdnu;j>hvg8M_87?;D}jg@UWr779MO^$KvYEp94~7XxWby-vP|l6X1COaT;dfxq*GFHnp${>O&tAc&MLyTzctYfQ9_Xr0-9eH%8R3owfAAueXj`0#j46qxH0oNcP4&$`G-hEnN-6@)*#$>kJGPML&HNq?;lrye|L23nhB08kG2zy@?mAC*gmCrADCSly$_#T^PxU<;_cgO!$(RH{371pRS_pcM15d_KekH7IA-540Mtcz6uoWeaxyjJMelweY5Iw^^e0CyES^OB1{j_47PuWJWIE)1NC9j|48KiM^zH3s-5#?)=r`K4+w|e|=V>+0wdwk&L=X^wYp4-I{(wo5Hvd$=8zhJcRnqu|w;9)!}YqQ_Cqr=>Yrbfr{G}YodD>H7~#_LMBz}k;*<{a2+Ttw~9oNMg>QUo^Kx~3mpqMw59A8Q8UGB)?o~=)-sH8jjD=ndVDL2A*ARAFmK7Cu}G4G>emg)^tTTAWy8SKw5Kg>VEsJ+0)OP}vyrX#Tc_4mfrjSJp<B{&yv!wIOu3P;5C0her5R12P;WSAQ={8e5_8lI5_m<wfl`vAQ~(>ap8~4y_b-Dr^n9{0>U{$KqjVYCS4EalX2W|f!lZ!qY#H^L4e#HW1=_jTGB1G%0leTN9L!(ULjS3T1Kh7)rrzp&^XdBxmsTgUAmUcqg(q);ytlt<I;*HpZdnhqB(%5{dCfX(AP0J!cC`l661>Fe>c%~in~*DgV8DikhfAsVx0)cJYOLnOE4Ewmyg^=rSN(9nQxY%SHt^sVw}DsG=Wbb3OX>wBtu9QCl%gOc&Ix0q_`B_OoVo446gMPXFk0(!5ZXPkIC8LJGh^M}61n9CUqBxs{-Dyf3Kjyv102leYQ#MqqF5Hh1EAk1SP^U;ffSvLPp|+Ved2I{Mu7%0ia*dC3@1u_es53LCkSRFDV3xL?;yVW9trRtE2=Q0!22H{-IsHhaEega*(@&Q-q<r#k~$V*cNHi8rw{^44e?i2T)W?lL?k>*_Hs=76YdO-;)?Yv)VA~@sp8DdNk>GjafQdS6HP1^QtYFyJF$DVx4VS~Og-H>AYqRm7-f_qKs7czMN}iziEeNPZgk0>i)%<$UAA+&RemLeGIOQ2xBpM)Fm#k+7)+nd+#LfKM&gCg)1o`7h@mD>Nv_(=8kgU2dD>dzd=V$_0wiA8f}78(SqNOVDGL+8N~9??`^vmS-UcW+YmsxQgXlpZ0Evj}=K>(wM#6d0x;=n&HWN_8Ie_4uOt7=Xj9<)HW}ubWil3sqZT*8Llh>N~0KjNf)3*hFKHv?5B_Ieat#`0_ZZZ-wN*Bj*z#kde+6*mdvYPdEpg)LOAj<L?^Fnq5*<YR^8j0gGKjW6KqSku+in$nOO%Ho6P+DxbIUa$?=Ou?zXmAvPo2R3?_B_3iZuw^DhLb|!VHOZDK|<kmL2gt|8qcO&6&1@}0Eg8bcxzwQ(jj{B$?{M<(Mf_>hK^sQU*8ezfk{y{kT=Jc5_Y8f8yr!a3ZR0Cchj6E$Wud(rqk3Dh&lECw?Bk>)3I^+Y?ce#y~b<@$;Scz*?gdA#rg3BCqH5NB(g|pLl}_&#BbSAi<JB<$fBmxsu4L-ph2bS&Mksu2`x=HVaqwd@oPfBuqHj*5hQv!I=jvuU8S5b`?Lt{+Ov_fV9^`@LTs}ZKFIqIB7o*mInZb6M0B9Mq<qVydbG>J07`X81w#!+coVjm3UGVUQ1tOLKxbIK`P-?~0R@OjlGjXA!F-^<by+<8qhb$JW!`~NGpu_!&<Y`ELNN`GHg>5~%SGP;4E(+u7*NAP!;d2{(nw5WIHYrWEK$ZUL+k-&PCF7slsHj4Kom${6#f4~DH18VoKW@ag|v2xZxm1yBb1=A3ii1mF=;qeu@~Vm1!JtKC_#@E<UR=uRCo4)9&v_{u}Gk~V0!6f?jn5tLM+}Gr;Wb1!kfd`1RP}pG)keP5TU{+PKkdU0VCxP1@Jw1o4MtA;~oXiLPBN<2o*F0%<29`FXSQ7?vhjW;Z|8lb=O2x(pay~`ao!c2^)Unj?K$fFNO!sqN*#5hf%8>OJcDP!PQb>MoM5^w1$@WE1$=JA2>X^eG(mE6RkB`$wIOQ5Bx$NB=2C!5sj@3s4dpJP_>XN5{mAgfLrALpj2?B5ucMR4wyTEc4y3YYp06LTGPJP8EC2ucGM6oO)RD)Y(zAz5ZMj^A;$^N<2(gNJAVw<o?$%O2r?zWT&!X~x+tv>;VgJ$BL$}4Ei^4WKNZ2#s>&1NRkclMylxJAU!@YQ8pkt%f?m$V><<L1dVaCL0)JE`7Zp%n1=mI?GjNuxtOlq~VR6T@Yq>{onN&rCK!rTvkY;(n<pqd~@J~8WBV#op0#7joXEU?q>jCcF#~sieElfkiKUoUvqn2npJ`m(LqJS^6X~<wqf|I$1tjkK=&y=vmd|NuaM)Fg<rb-j7cqe5I%TOY+;B<2?#ki#0NeSPNKr@erQ5<K)+Q9hyV*Gbnix&__9oPq|J*gxUmXWP=wuh|C=W`chcBte?93H9WrHlNI01$dODg%K6pQxaqxD3U$ycQi_<UB7-Wu)pn#I6pEEqw4{H9DumvyuaQAlLaQ?k8c#(xK!uyQUP&a54v7cEg37g<ZU|3l8PI|1bfKD*a*|4xiNzM2oo%<9|Lff?gX39qnwicN;kpdt{}ontW9?SC#WH<00i<ny2(RAnFxESfjQUIEj{WaGxR2BE35^UAvS+RuI1HL?cC_e6GNFTz_^vAU$;Fz`W>Zd+`N42sE;v5>kcRIq%#$-3@B9c7F6ys_yjU2cIMr`A$ix)K?Ii%J~BFGotNvKIK?wLnINc16{@55xBtnB*4g4%q(3T#QM+3_B+_P`g<!X0#_4lpbwI4mT+X;xtxQlTqjXU(r-|N+B#f@{n_Pok4YIh4Py9IA-R~15(jtZ<m=tb(gF#e$llupEeoa*6O#6E+h{9V0XRQ{XoAbB3_(CkzK8LRhpVDl0Co3BPhnK$MruoWz`?WKAjc2Z4+#NfbDGyHjNoEQV3k`nBlh$Y)McrN*ikACZB0*QhnF7?i;{n0?(>fuA2f2!`6}RG*Y@A*Ck0%_#T+Uvw>!btySL<=@6xe#<4WTdl|+W<0C?V{DKRdgg{@hZ^VuIxfD%7=PXymA45a@7mkwJvUQOu*W;VH;Aspwy83p$EB@+yx{!rZQAZv^+<1T5Fs(NA0EA^(?n$-CL&W&#i{PZtmP`!zocUW@%0Hwols1`!1;`bvI2VHJrPS+whb7nbmj{d!i3TVY>1NPsb@9l?HL^-cILZLZI47lJCaFv`DwqSE@7QWq#1hnoK9`;7-##Y?uKl$;I_k967#yuWtD=(l27{Li-&C))3+dK-3R{$AX<Z`=sIL2SeJCz^Ep{PFN0alaV0uqw>i{`~-H!9<-=f*U?>;`~J2!&Ijds^N?iK=_nBiAKntDVHhp(KiqYs-Xf!2n2PQX~G8lLkO%HHnw#W5Y^6ABp6ELIbw)ThvI<u0_c0`yc0o@Ivb#PYFCZ5gLlve!)MfWv9%xS7(j)pP%?Z^_6Q7gZ4#drnunF{ma%;UqU0<C%A0@XkAuakbheyVeY_t!H_g!9(wMAlQVals~7oquGbS#CXO6Z)PP0y;k;p|xPE=C8a+492wVI%#pVtZ8&eL|63-`>u0G)_5OCYM(PCqA+7;cJ(gL`AGJLdW^ldpPcK^o-1PgqOxO-a6XRBPrz~e5fzakRyfBqr}AyUKSz|9*CPp#q@-USMsOc)ML)J57>h_L1*fi@05D*VZNTHI?|z&LV+Mm7el2^%BNkpSgHm1VYvY)Mo#a%lIe_KKh&vVoRVN6TI3d5tR+Xg!z0JgL0*V)%>78O?6+_6zaM>xQ0%xl+}iWTDe-9SEM>>@{C6SO=88DM}!VHc1P@ERUG0dtFF%bKt;<)FpO1`sr+L>O60gJzl_?;aD-ScQ6uDkd4KwU`W2<#~^G>?+<i$x4i#{2?gKGY;`!A#?Qt=EOC3$4-}zvkGwKAS~qnn=YxkwV^tA;A7Ezf9>D%r3l`>M`o#ND`?cpI4ohk*#j=P_-SWa(F@#Tv$nkuHW_+PE2d8pPYA|s9jTY&B1mKJf1joLyB`{*K?^XP7pczs+zVr^X$DroBv&?%i0>CKo4%o90x|Akz7b*}mzw(-i#0RG3?W^yv(zcI649&0LB7|8fWOd!hhRN()cqfqxM`NXOuF1jgMV0qpJv3oi?ZPV^MIAvGnt{!_%5q3Bv>k$Fc^Abzo}nCos}EJ6tHA~wCWGd8seU$HBXzz)u<ItE&57tnnMHg~G_MS45c8AyqGt^NS^MhL`hoi6@2kkgju>j(39sraYED7blq8Sat~IxuZ!)>A0<Vt}1t%Y9WGILAYtsotr0f3~V+DK*eL5_-Th`{&`A_LmtK2uRNzM{TX8mdh35|^MVf!+Qy2_NbxGCL5S~}p-lToFQEpc?dx=vSc-#EU-)HW|tB{$=TI=&a5;qOKiR<o*_961`YMm-yt`qWYBhovA76bZkJ!5UzzklVvVR<8bheql8=Hyfoatf#+0BPlL%pqW)e)x}WhI?iSgGEcBEe;qCnw1Pzr7g#kBoD(aWjC)-O`&I~Pv8|?Fvl-Ei<4F#+qhP{kl#9H5-{sZ^uJ7HT;Crwfr6=C48G`~-%1^_#&ToqPp4d`7B=d1hNVi03%qW2S*HU&Qhi5a@2uAN#A%53cod$*pf8wIXmXp3P)X|4japaQ0(lGQ^2*|mh62-RIhmX7E)Q@AH;6-FGXd`!s0czVg9v%QEuje-%##!;X5@96XyUf?I#OG=`II5gz^8if@{-i%yI#CIdu<C8#Cn;x)E7;9S;kpu#@1T?YNWH?Mbf*>mBonmeKlMV}T%*hklVS?fn68}_nl|#PlWt;tijK8fV&Nn<qJ0u-*CWouu#)Mg@cp}aqaIu<^D@UHJ#uY;4Q@9_c;l`uSBOqER;ve{k-tIsb;*=MP(pQ4R44@{OgCx5Q58U~pUi)BE53{iDiP3%C^O~|GQ+HcXx}#SF9pL^t1lJ&?=)#(#_Khnl~8$eVBlV}s`VWM)Y_{6dBU9mBWJKdQes`om39$zX*bRK;fb*xDjZ17WR26dX4&~4a{HEvYLF@$Ow-zYg^G(Jl&|D%QOd*7Qczk0ZhkRiqj7@Jf!Tn%M6D^cvq5hI8jIW8+5(X3I+Qpzi9qx^Iwx&Yoy7cc(uK`i+m3Lx#iL6h1H%=+m#M%#e1CPk;lMPE3XPNaR(R(LvOc8H>Yf8YlWCjCLsc8K(;mk{NExQ5JBme^;6B&GAYZ*!Fn$ew;zaz}6Vl`=LTgfq0<Ug>Y0MsYuCDPxLTQDa8*gd-M;Zd?H^s$&X}g!~)bbPo_C?TG2EPh7$#%n3z5GF_jG&WPxp)ygm~-Oji2>osfU>ywuHlKnD9Zm&urr(tT}79I1sw)_4XXs_3u{B{m>3iLZ4-QH>qg=8)?9Op?U<~&k|r-nL1ek%==}o)z`-!mf!JcpXk4r;ay(L=seBT!nrf2;bec~PJYr<*C-gwnl9)_S<KSC^(`M&rtmCxO#z%<G;H*;US8#=K>CUvNkNp%WIu;wxg!YiR;@xRX#V?-ZLM0MQNM*{pJe(~|5zLV-2Am|i|NJ8ayk`-#2N6b{sKCJ*@*bpDObk4&c)4Cer8lRxG88YTkQ^1^mk_ysh4I$z=|=@ewPYhz5~k+Hg^a-FFxMz&c%XR+hlNKv(H#%dAG~{5SCSoU+J*#=JC1iH6W{3N|I`u`Ay+=x4pL-efy|^nXNKcGw>#jIj!a)-P#NqN%ZzY>b6oDEI(N~lLpTnai8?L>aPyvb8fQ4>J-sQNR0Ol#uCq?*cAN4IefHqr9Cw@QWkufv6XYMaNospurpm-5WO<n8n6b03Fiy#9okzpgfAuZt^DmsZuAqm?a^r6p1<3bSrYegCI%?#PM66YUF8M4pbD6RtGXAI6j60nMj+_Y0(<ggoq3B#3qn2^(jhQiuoH>~Imo-i!SE(#PH0Oo8zLyrdCCdL+m-dL8*I%9HxPL)WyOl4XRhDf4pExhg0hdoU;?y&O&w5O%ojZNHU2vfKjMYmOroCsiYC(GiGN_e%0pbn>jRPHN9R`TAVphT_7)BwK;_6JMM))R0Mmh|}@?YDvG|?t&ToJ8N#gX~eW;_&-5aG*mB+gb?ocJk3^f$I!PRPC_GG-`m3ERF#lXFyMDe^PEhPda`{~}>zTfe#F^R(c8$ZFH_=&pcF<FP*thELle<~nY>sc{Eajun2!?R<8(C6-t56yUz)a*Cr;4;qy#trbo)rr+%ZaKQypJBd1O@O-aFw&PB-fN{b8UlZvQswIxess_O0P7tdFOZT!w5;-IYlZ9Kemf^JulGo&OQ*$Ey{p*)wI7NA+R<XqITM8j+rSI2PMTjYvHBoQ0xg=J0PBBKy7Qv@Zb7$NkTTUw`_a6n-)~_>z_tQ_?uRV~H_@n5mfB|1C3h4AWwCNDyJ{j>fnfW#qw9&0JohB_Uj&MK|qE1!sXqgFrp~sUff&Dp5Kb1Xb^l_e8HI%w|a&BD+3i%tzqVYA-H2;ZEB6DMTffL%wVordfM(?`SaTVS?-(6bd2n24d*2`W8qoVXFJ8yYD|LnIv%7IJo)!u>AJ!Tw!hhhrJ6|8Tr=;gDUatd-&h(ROI(tCl|D!&58#w2kg;14knlik6<BdYQhvhyS3`YL0ssJz|yJw;KGcY^eMU5T%ay15kB@l{s;*+$2<Y+`I5^Nz5HB?w0qJJicrXf!nz{uMv;4rUmK38S;WOBprEl{D1^6cO}Dc%Krv1+MdBk{U1MGRN!kj=Wk_%6ubHh$;Rr?~DJyJs}qv4|mn}A14@t4ktpfR%9CI<Vd9V?rEn0Cy<i-_DjEz3G>x!GfAg6954!}k{L+2WmMSRF9BH$3VsD9-0tT1nke)_!N=Wv*R7&U6d-WHJI}xIWT4l2o9MVOR(F{mQ@;~|Or5QjcTpuD^gQi`;K1%osGC8V-UQv+GE5bZmA+~c#ONeFk11M^LUhaI`*M!49`|b&$c^&JS`JzhC`Z>>wN~-0>Q+xOJ~S97qVoAvO~|0WAXuc6F^WGBPX%<x;>B6Ic=2)31i#=M8NZ;eYy5F`wTAjP!$<X^V~F`DafDOqkN%LmO2Y(`08i_!V$gF_6aH45@$~Z1mrqj$+eLPwJsdn_?iOOXv9LniF6Ml(tI366{vhW;YS(du<5G0cKyry3^mc|pxc!vZasjn5gOksJu3Nw~s<eVA!-&jV%(D1`SgdR};*-CVZ!Rbh6LS7Hn&*c}-dOq&=HK~b+F}$qSPUYQpHEf9+A{@Z9R5zC3RCO|P(;OtDAphG(0Ux|<rkL5v=ehp&s``6s`MN2jp<V{O1Ey#y@rlcM!53}kKuZ~>(u!=O9(Rim4$e1Jmw8}_@iq8y@TF$t~SUQ=ReLDDSILsmy?p0Gn{cwIj@m-6jS=;Jmr{f2jD)I0W!-l+x7JOji9HmTF+zSKat4E=Rr^ly^YBTaBIJt5+O_(ElaMnG=#KhuJ@L{`6z3FFf&xdH=fUVX)wq>?zjsbs=s=A59n>jVQs$GzZUi$`){`8mUN)#Wabt}yLrt(gWuHfLC@pHV9eH(#8Qu>T$ViuUuJU3zE;1nekm;;xOY(O7?^9Km10O_$;ku*X_lxd+DVpUflD-n(W+BQr7M80@dj?f5P)3U&FbxnV;`1-=}2{Y$$gFL8f=R^L1nt#A*8I;3%$Z2BN^UG!JMpuYrLMH>US6X4HRJ3jywJNS}l}l9=KYa_wGWz0fv5Z3rn(5S{bnc!l!ntdKFw;wPY6RMssW>X<S+iDyyTsu8jCinWYw}qw?2((I%GY8sQfrZYj_O6!4cSzo|B#7VP-6|MGJ+pCq&^L@9V{%ZW@4K!^sYmwKqD(u~%IzaQ&}wtx9y=~M!V02)*)OElm1QTdZTH#f%%dU-m^7uXr?_>Lyk8x=&K=c0y1OStA?^D&sZ8ZaFb@%^h}`gqEABZ}IErs)sd0K<@*_$G?@Q=B|lOQSi28R&##dT#wPNytiQQ<wxOCK^vaNPdnl`ge?L|3~Or$K*QsDT!Zku_{)N;fByX?>PrK>syzlW+5JXW?tG6^s;{#wAl?BuEie84m8M(DGN0^mT+wqErWbTB+!jhs>7I#9o(p$>@>R|-Dj5)HGum%UrQ$V>nJ=`3m~d{lLFzu6Y8tw%Do9N0$cZ6nnw@5CbEo}sjimQ@Uz=yHM%G6dmF9yp$9p|F&F{5A(q&~g;FxJ{h>ojLGDPPKbxMuSrLEgTV`Ly2|@fQpd-2e_sYa8FEMkv1uPjixV0kTPV$H%3Y(@-?Bnk@YJ?!PhuwjRrl!&{B$6hq)}!oM%mFwCcaGh}gT%5@L4dkC65cC%*6hb#MSeHITjl1#;N1NjJpQz<OqC3k^WQjz!~_9FyPQ-_fFNQH21nL5e!<IE(vv`;#qoo+eV6D?nYdqJeXwQ>I@17zged?Ig|mf4j&-OQu)XgEW@H?SAK<Olxs$B%2&{uF(`$v*FT!(`6c2d6S~9L6^&01k!++~0Sw@lsAm^!pW>rvgv8ZOBT*8PDN6WTdViUC7-lWk?6T+ug?JPA<ds)zm>469R&MLIrCy%7E2+}3;&6Wt1@j^%mlJ4lKf}O6igdp(nEF+s0OK}-VYwkssC;c~CkA|}k^0~IVsp`kTxkAuek|e@7^r`eMIbrr#>ji6cn-n>;^{?zVQ%M@5jY=Dy<KVwaDB4uQU>rn-U^2}n9NoX8=!WmO$2<H?uppa)9mIjfLX>wx#JP3q3__d<fXnh<fq>-2g8A;#@S5)p=8Ila$Y5jw_+H87=O?g|8z1-JVkak>AGwyCN4;$|A`F7LX$nQd2k>+$u-2q4ZuNHuxWP1ch8Z!-)O@p?bO0zf*ZxsEuWU_y@^UV4ug5SMC-Fc|Ze)9H<;Xh6awot4uK5}cJcr<<V$nq=2fiLzRSzqdAy!{Yt2!YokD}~Njll;xv$uNPBy(`uz4EWA7W3++Nslc(xxq?M##puPsle0LETUqLlr1x8cIi^&$On1<>Ja()_CDVu(fvz*)Z<8OdgcU9qlfbgFH?^~eNd=+a>rVwr^3Fip9v+je=*|`pXY{gz$LAz^WU4HpDd7-np%D0L94pfuiWH%R(CAcTv$Fju)qNg*TFDfmIs@&!LlB^j|`=p0&kAk|7~`5E@U51TM8KhZP`BWs7NnC4kU)+oXGD}y<HpMzRCZQn`$YU64jG1*Se^&EiVi;H_GhDQ2{NdUm~j791@zny+vapOz5Kgk=f{YUsxiE3&)H-f29yI{5CwZXuunAhrL>CYbgURl`#V&I1<u9H%cZ>;Sg-yj3X%kUbn=zyK_nf3p8_ro5@rJ0gPVE@d?6@s4Wt0@Qm_?S}yCU?VPSZwt&!fZc5k~*3*ue1z|zH{h<M!RDV)^;Z1355uI9c?Bwbg4CM^zsONb;iV{ah)4ZrN34lW1Rs_lk?>Qy!)xKn%#d>m&h@`UOpQDHphunD1^<rEkO#*L54NmcT64!G@J;MhfMKwCfxNs_ryQmn+f+Z`-JwY_UO@CcQ;*T1qk*R8vtGcey@vrOrrqV~jp@>~5d&*j{bJhf;!33w=5O(qYf?``ARG@8YM=Lk+NZ>0)z1%rvlG#D@H-H?=gWD<pYey$FvwssC^0gm_LMZ5|f%scZbelr@-bP8Y!=scKK<#t&rP*Tv_)U+LfD%~66FMGVzfH$K5<X0Ts_cazlBR873c;@0!DLMCq$qknfKH!6-oFt=Mk^-MWy?^1<lQimG<yS;vW&O3;NGe)JqSCT298Mko(cRh$U|$vMcN><aHr4fNW%;Qg9BW4>+oj!uP-j9l$SgdC9n_53yB|jq^nzGE3H5~LE__BhasWU3T@9?k_>%&T`B$7RS2IN3^ZX2iF>f8#d^(Jpi4$)sM5L5Tkd-X5w^jGCi~dCx%b03z3$iIkaW_e732MdWTp?ZV%oj|xoT$LBuscAB$|0VaZir5R$6HMe9I!Sg}ep?I#D+f5^V-&)6f&iGhJX{JQSO2W%0t8VC#Q^Ape3<N?boIc7cr)vA$-XoL6G|ka1C4B6k?~Jd}G9ngNR}@*2$OURX(w0n<SE?bQLc;0%GpYbZ%L`TxwXbrTmP8pHdY;6%seUA|;<Y6#m{m~jpc-usZW5n|`=HJsOon_eKKU@8l!rG}FP3@GXos$KnXSK&|9$kiU(K_d61+;!5nSBYG6J=sW;d3qgro9Ce;#vq>1ftJDubY$8~i48s-3UJ|h5;l-~gI(_eK^vvEsbyxnAQk)`K@4RsrtwFhi!b#NypG~EhGTjDJ|#(Qyr`aOS~CUr(FtB`;Hyhq5D=&<U_*SvB-Avt5mdD$p;!=pPA)=ANDAcW2c<X(Ai!6nX%SNKW9R3i2$FUf3JByPK%N>5Y5YzHS^llf4$_+tZex+8y%pgxcWErt2<?n&Th7*iMJNerfmFg=QoUjWXyD8Z4m2q%0W3sH+eF==UaNHeFY~sXYklZ`+Xr&5#B0BUU>{h2Q#wss1Qt7}ma!oHhqM-x|04o=d!R4Qd_Mgk@CJph;hyQm)rEb2!CH)tcs`~ZfZbWG8B5?diLbZ@+B9m$hJ%`475p?4o$h?1Vzj*~(dWBa2XV^^%-Y*JY*=bL=MYuWLAlGCYR^n~a|nN~_^y;iBqo0z7cXo$`DKCMOGkBN4$%^fJ7R`F{h$j=fyfMd6YzdQV6^@QMeulmGGSqX<!LLFfH69#o6KW&>wPP}#4U0loFuCMY)697Y*}o4#96^Qh(Yb<z?VXz*q2{3VYS1PAJBs?be#!xA3ad6u@Uk;DKO->Bg*bH2rjU=^WVdBl8Z=xH2O|#FC!`I3>;OT+Y&DfD0RNgx|roEK<U@%S(tJ<uM6a;IEM*r-%*oNVtXS*bd2Ch5rY`F{EDUZBZ7xUpXK0z1>_Wss=TsKAxA|#Qcm8>WKr!KM&P*+6u|eDL{36SA3E6Ok47FOTT@#;=r+}9C(;4JuX_Z>ww2HXJ;&okuirYo*5R+EF#{Mt+fYdjbF7Amhp(8+c3Aj)nRE+R^RLMSOJJ1(8Vb3b92!TgNb-F9zv!4NIX1X+G~k*75nLRw!`^`>OxBUR6A7#tJeC~^_0uo77`qnw&)`j=rFXP4!sURX$7u*Q-1DMU!a$iCbfCSmB?VJjS!VHS!Y!7{1sjuyk&VH~aOb)DSm$64ZrLMuI74I}oz|a-E)A(eBw*Utv`_P67d<>Hra2UhF6cTzTN6QW4S2IIJ9{tubc_?z&$J{j-CX`0r^&w(aEh+&t^`Y~J_F9H6!nPfGH98lTwdAU*F4H}s{MekHo?XK1R!fK=i;u$kyoA~wBQH02_dYU3Dua}mz&b#LDT%08!Xk8_pjg}yY#OVIaHiDfHcsL$Y_~~x)rF|+TN*ddSbV@0Auqu{M;yOx*}_}q6}_OM=u|5=B7to#pq+ZynWZlMq<OQPI*AIjMTqMa$rrdxzbrba`sKOW@Hm9ah(nZTk}vJs?aLw*|NK*txEsPaMd%JPUBjDitOO>^XX@D32X}s&lS+}fIF#``?7bdTkXTOk>bv6=^8vr#*if@T%B$D<mu6-!VJFRotc(&Lmwxn^bh8rQlB4$P_<-7CF!Hh{;U!n_4A_HkKcn6AfWaNfHXR2?0IB=Yy(>Dd?WX6!~^0Vf0^{H=2f)oYDt7=%m|cAtd3ka012mw{!o$^G@hT3-2sf}%}=6hYXD@n7{R!Z2CLnc5iAyFiZRn!{R;z*)duY;J(V^OyZ(JTyUoL`l(h#+k(j*O9JFsp8&1#ZWddt^Q?b}`)?|-@#C7R4P}NzQ`;x-6q~&1#yxZbcdMZ)0q%ff{dHF;zAj{VSMFhXYI)ex%z$y{9U0AANpxM<*3B3Fv>ywEq{IywRKc+qew7Yji3MNJ=M->G%{Hq^7Vpj@nDYTuE3*vyQF%vNg(kgD$?+N%0PdQZ6g_;5LK09Grko+;<3r{S@TJ@CQ#Vc(K9tbjB`i&HWFPn#-zm9=#{sL4U&6t5Wz5j8+66kV8*hz9>A2sUJ@CY9ml6r`h0@}NaGI+-baqpHW?;hlVFE`Q_v+-I>%T3YAgPP?cJ%XA^i<P)A6u@;G;iE+8o$0Je#-~>y4?y2Fr?7`JC^kM3Lf%vji8Pq{galv(G~&b@eE1)=CT7NUB9_wOl}=k3e*sq=9ssnDV9~**8D69#-6RJEmRa7`I~oJ)=)i6&V21X60|=pn3X+T32bQ(~8<?73V*_UbeJ6=qHTxw*&x83X5uRdM@pK|WovzjdtJ#_SGdXKf8|MV<o1y7v22t$*7%Uh*w*`ah?{Vr-=rXc!M|>#wC{LPoF;wpge6>apcsVMtA&Kcvh9}6D#p)}0ecO6Ge;b+=@HR#`^;9{~j*AnS$3*-4^wMqF{m0D_nT-Af4%HYB@swjMGzG#b<to_B!-v<zXbOy&_kHr!^uPB;MBxl=U4H!>!R$o{rAYdQxNup}HP>(Qpe24S^B`_8dxG{&CU0=4z(K7&+%Jin`gK8fez8~H$@PT-MifG5F4}1s`rViMAkDVjeJkD0qtZZIk#LwmntBK0tU(UYudMyQX_#QlFNM9H@yCR6J-r<atOCtRqr3_qd_^qwQ}05T>*)El1vak3(FmKEeU4@fh)Bq+3q7N%6^zssEM}iVTQTwxNjL781>3LI+D+)@YbcjjRx7^1g&~36bzGEGaBG|&z)N;tfK2BDx4{I4KH=#0p{`b5?#*=a&(^#7OB_a&-&Gl{!>YOOd6Ow=u7wpTam8_*1o098e4b+^kR!lMdu@X~+myHsXcO$UZ<&rj0AOa9M+XM_j)Ovj48lnBFwHm=;>!VwnGH@JD)WwPEqg#^B?D^fx%bfJFhost!`K83NT8|8imQGzoGtfah}j02hptj5;+*I*nqWFl<g&g=A}Bp;`=mq2${`v%gu@|ZG&(5l{hqp?MejL|DDg5ORt=KFOwFyS0%o=*R?oF}(-opQF+r_ldwWHvqCW$rwB*Ftf}zzm8#cC`eR7^M(;;KOb}dEIYY+e?{L#Ylzss;>rjyJ>8qH9me%Cx<4-i(EeMeZtH-egOlci^Sv{Gj#dXkEtb0N`!-0kwnvcP7nTz$A+p|S9C2+}Lv=~w1#t==~KpFKcnDhT;=SnwYV#33JG*=>Me8?3()CWd9V7o5d<)HF(v`mqnN#<fJTfXXwJ_lyqiL_h$L?N=VsQK!r1#ucCOM~lT0*#W!Dx?_6Fum@Uem{B0W4+^=Vz2(#4a2veU{|#>)Z<jKqY$*%(Qtd4vZdoA`dU5ra*rJg!FngdwP#ye_Jq9h$5qc812}k`4Nv{c_?Re~prWga_u=)F@(PEO6*$BF7_p@JB`V7|I4{HPy>kK*r(JU%5*3<UXIyk;)D1n9miDhr8Ro=NdneVgql5rp#{rop#ZJwwvQP9_C(pZ>)>}>#bAB?T(M5fJiX1GXkzKLHvUG#l1Z!R@}hd<0;VedqzDLAigXRFQ_jP`x5@MZ9c0U(K}Y8`5VWs<xveS+ZR<<e53fGxB^WOQK8kcYd_<|?Lk2hjON^e-oeeMd-jsnnT=89l#dI2~)itmDNRNW?S8^0SmpzVjQ{U^K1Jr;<qxS+`%9u+C$0V196a)AmwrP~cr-_(IWeVlAF6!2MI^xsb%1uDT&fz&6+6uOxvr>+%ygA^ntV?~0N9ltrMD`0*lJmsK@+H}Z-m7pokghNzW9(kRWNqSoRvn4hK;+Ns5v4tZv*aBB8@hSZQIKjOBq;TQXJ6Tzn|N3BQ|ZxZU^k5kw6eS>ur)|(;f^`q^j13B=y#%JM)W7xVwec>;({S%?l|H~R)h4I*wimpTr+Hzpl8hGZp#!G8Ah}f%q$Q<FYB<k0t3|o|oZ5k~#tvS3+;QaW|v~2QmsR>3$T&CixH|mivg|OgH^6EStAjX^f_*}jYt5xYcaUAH|!c6a7<lL(vY|7}I(Ad$Zk+7FuTFjxnOQl!04(8$Do@U>f`v}9?AywBCR$3kyVdPKa%I~t7p`oKd9@Fi0BG<vL_0{iXw2|P~x-geqElNRq9U`nef9~rt4rV}TOKPDDnchjF>7{}{5EHWwJ#jc%@G(6Rm_(Eop*JMPyR->4+{yE^4cE5{fUg~l`8J8=Xqu>tKU~hWrE@U$r)O83_fzQ)ZhDsv!aC;U6FBD{UBUn*gK!A6R$^}Wb9M}4JbZE{cA<vftM!~VK#2cQ<w%1H!G|@yEPt^p9+BwA4(Y}NOG6j<v2<JhFRMVydVP@q*UwQpHY@AgCFWbUS!WE_rJ$i&RO;N+EKgGwoav}2$aF+d45>S4Nd*~E_8zHus6M_qw4uY|(hfMI;{tqo^rl|zSEll1Y;gfVqnZI6d4k?d#N&Tp@$zf@bPCzQQA#F$3ZTlk<qUa;9#Cq_MAe^8iP<R=arWHjdSCwvb*hZNM1o)pn6n(=ej=&MZQ~e^_QCW-ia^@`WwJ{Bv^8Rq=CGo`UiV>-W>-##CpB5dhHSsR;BGKwriz%lTIy8Xf^(Ee)or=|^Bj8Gq>jZnJ)@+5Ihj}Jh78$%m_E>8yDr1fG+>_vsQ|OjV(g;q%Q7GF$aTt8M8AJS8aK8^bvZRm*`QnL?`D+AY$rvd79)?bVI{8$x517mQUoY1__F!HMo?zYrjg+~*1yVf9Sea;^wg_m{24A!BDqN%hOV8g7I7et-)<)uQ(G215~H$at!`D@QJ)InirO@NP`TcxC2+geQ}{@Sl4yyVb7Uqir>A*67~}RS9_yzf>TvccB=!XsZ4M(!^<%zJ@F9mcM-UhlJE%Ur23N|Y*4M%`7e^e$$k@|t?*<WYrcJlJ$zpftZ(bn-#;voScC4nY2J!e9Tp&7NZ;I|@xr-Zn`m+NaFmcn8`dSc5!}tfqe^zexi0h6qmo*X4I4@!(d$7HfeF>@%R@pyA1q~NBx_m}4wolc!iQLAl(N=kqC7(I2PM%{bTVQokN{1S%x-sJ<8=*wt@OU`A@_12Q9uF;q&EpE=Xy`;8EG=15WstE|mqy8x74M{a^-prSF-se{Gah3UUt$(7Cim{352-u+3{AzXd2M3ZN!lX$QfnH?$xZ8NC$rNjUf95Hj>n@MzBu`3bHw8{r-e;E@Z>kL)}%oLmD-aG^jPJVA43!cdGT}Cg0K^GbUMUg^vAnPKMP*Wy_5mkBzw&8p2T1)X1LLFTt}NW>(lo)Cw~nzUq6~7$1sufVwn~jmg=YIWP-eSO7quK`yoK$0MeG5y;|8S%-M@HYgEl%HXj$`n{LeB_E^(fuyqQSTeU<i?}-!Fj^QISM(U&K3Vcfc%@+`88MDj>xi3x_9GCxBkdQvEosb;fu9@#IB<Kg5@wy<EQ}YPHOD%Rmc&q()``;(pk*=!7@?qPB6K2&;T07TWuo>9Z1Cw+sR&an;w@t&ljRO)^U7W8-U+6l68#682qQMm(D}q5_hEZ)Y<X`OvT7DUtHWhQ5mKVS8xg&sHbqOr&|C^y<P^$oVEEuUGV=mm#g4ck-TWPjz1t8j}vr(O9Jjp~TE&#^&#;(0JwYxUw?7sb0E|`?`Bz@6RA_M4jw}RF<gI&lg8o{&e<Tq!)g28+HCbo7fTru=5wKBMEIWblWPCdX(MjZI}#x;!st^cWu`L1U%sTdhY2dy|`>`dno=>R}O&3Ql~{%?x<Hz6@qJ?<Ie-GC+c0+mTR&jO|}y6uUXrC2Q`Svc<FgkZr0`lYCn{?ZO(J+B48o;`yXZ02il&O4Vb!QCsbsbG@D2;A4zg^DdC${>mq$mA8{RR{vTEri(CCYJ&k=u*lqE6kOUB|lR%FSm0UMTc3C58kKOL7LBT3)Y4{?o{qBKY71!eYPs4;g%d?XetD=QnuP8SuOO*nP)7(0SjQXHL|<vQ&b31{(<dQDZ+lh626j|X8PHT0bTv<Y`nL$nMmj5PyKs93s&}iWQ<Pls*RXl?^*G-cZn4?GJb#`qK6X~@L=Vt<sZi6^36MY6$VRrZ~3ERpa)Q%Kw8Ay1`SK1NmO95_ws|uMz3p)F)vYuDSk7fTSbh^KOp3KBGQl>QEcSpZNQoqvDYiFgEK#Y2o_>ufOSjrnxdUp)C$~{WpJXoN8ybybRt@>H|d#3lLMFAR6?6|YZU>vti%DGk-9QPl1~Uq2<3Si;T-5dEca5ye2cjk7y<m!&&ttca#t1)=UW-lCF7P;byI#qd02pS@PibFawhu4;0b#)So-{?$I!4fCA^eI$6{b0IJunSq&6U%q#I0HP=k|E7VDctYg@*(_m`_eYS?PsTf$cdwWW>+-yE-mQl*gj6I*}dYr(K7{vB&#Me{dD-@x;DNlL^Ji$C6Ojmxf{WOorYXjRbl!^5*udINp!y$}L#BakDlo&6FZo3*KfXMIA6Rm0O3hHk3bqp1)Q{E~CI+PWE<P0)bc`<RZ{0||d7;bn^zGY)$EZHa;a#ezU~?^fz^KYW)?y!6v@o7hP39jUlV4z!d29Qa9RhQ%H~@8SJ>O|wSH{1~L9U3#e`nu!gm66)(Jv3MzaDyqWqRrb9o@p~8gy=ikfGX7dckqMN{ViveZ#t9nSIZ~^xJAFQgW^mODkN2m0N0wO%Poa9HIQ~Ht`)UY9HmPz7D}tV$n5fCLmWy1-H>2g_K&Rc*syQ9^x_%M-1}a<0cI>7a-_HPNF*U`iNQ-Q>V{kA;3Jld;4NzW@^h$F%&gSG}Fp`JwQ_qF)TVTbqihE7#6(!^2Bp|_2MUwzLScY!It3l_UpU`u5bY7jV!kzn3p>Mg2Lb*4r)xGugY)@-<@FI@DGZ|h(bXMJtN=<@rW1|gyg{q9<)+@F<+)CN8B1*NpE9hp#CK8S3**73T%J#+l%B@`BxsJ4flTf{$>7G=XX6Cor8qJ;n0B<3n^al3u!8mBkjBPk5{S;+1M%>X;-hp{K_d#fpKV?*>2d;b=s*yp*4typW^z(*9$CO?}`Vi;a2!bpnAt?mV*O3PqcuW;R21*XXFUsV37=c5kNUG|_tYsfs7NHs0UEx*yJhWj1){AQ>&se$0iKD2T4NtmRfjA!f^@aDG8;SIy*9y7!s@d>QM9CeA2}MWl=bONFgsU6CfLtw=9w<A~A~L$czyT~GdfF$V2r?@UK8#%Rn_=$nCtwcuw<7MLt*JyokosPYgasw{3Km!_7)<eZTSU24?U15%#}2Vy#MYov4et<*1Bv7x3ctey$`^6mnkOfZ5MA12sO5qMCCDc5;=PNsrT3M3(e-W6=E%3!1DU@NQk1iFm!EazM!*ALsE9vKmMSU_Lws5FXTYQ|hFCI+?!epe3NgG8TNUjpU{|oSf?FUWxYG}718iKwk01`*y3jakoEcQiO#|TA?)<AR#D8Op<pbg538+Q9Z!neu_&giDhSa6vFgLdGzhl<ZP$o%;4BlAOv?_DqbcT?t=^p^>r>0JOeQ*CgKN>^17pbgZ3x}9Ixs~n**hI1EQ6<+(W~$|~DqD+bsuc7p%|-FWgQ~zI0$|P$W{NoYL}D?6>3bPQ?feQyJ%d{><~SCQPB~J6XgiQcz2Fgxc_F3r@+JHG->xRmVzsT-QWV=0&87=|S-HlBy?940qU{QJL7v-J5X*-Ei>Bp73^DK2pfz|;(O6`3>68{{bYnO*C`ZNS(E^T%3cVp;zfvG$4ca7FExb)3X~Y0b{U6i#7!u1v?HQxYMjEmaaZew!q7v}-D;Ssx!%r$_W`2x3&;`Kwi*J=3$%qpf^W(Ag%!Xh=K&%5&R6bcBC-JUBZhah?&ElIBH<wjLZ!fj{vI9LQ4K;s`erw0phB<JFVlyjPqw9;tKS~GCw=ELC<u~ysZD~mA5pD5@rrpZFH_v)(?&(J%ff$yTa<nK0YcN&z7O-&8jEm%=VdREn63x&PQo3F;`#21|$PS~`>#7P{0%}syOrafs`W`hLvq7g9qbaiOPE-rDWm+VrfRq~u&VcN^A|b96V6M^_S^3{MC$=V7C2TR=azH3ZnVo)-P02!usVxUtnQIIRYWBN#NXIxNP!KI|1lVj7R-VJB7SVZDCia@44}yM_bMjTTv>kCR)}A{7hy&eeSb9KdEE7N7MbVeVz1|UZm>ecxau6!&IT(`>evEQ)xYK6>cyKbMTdUo!zpD{AgKIqbcBpv3>%0@PC0M-8e++#96KBLDR9DNwwtw@g?p{*-w<NEA8+Rszf7kznZWr_OvTN3Jsyz9?@K;*CP)B|0xnMZQ+1&hSHMzQuz88v~5qlwASdHat|A*s8{%}IaVL*(dJR-Oj0<X{)L@@p-%(JrF$1+Kl?KgDJyo&F(Gb`}nA^wR6I4eZ0Wc?7|*a)fU5D4u9s{=!btY_{B;)FId61BUb^87Mn979AAbWTV<D-^L9U91+tf(s^`vBvz3aF0(fhkhfagNzyIf@dHtDwNkto;as4`YDOni__92N40@jw%n#Nl5R-z94130>5-KyA#EfegWD!4Q)}0zV=o&T@q2BGDTQaH5|nV9A`bGQN%I}hzT}le-$T@X<s7ABKpihlD;2spKUXrB=fA4Y+|Gq6Je~pbE2TX9tED`SL({w#kUUOIo_Lroc5ISqE_2-3ZpC@QYc2lyq@8u$zg8a!*HnT#JFo?*?bs;l6jy!^fv)QirCeg{%i$yAl)6_%kU~Y~PEpR585gKSm$kSwz_0MSWJPdgOnR1wkepFsqps&6F20eL;Y%;c6h#bTTEqN`kCIN~_xWuVzJ7U<irJV>cD$)wKD_KBq*@HX>$IuyyJUufp9&>Lr!sATXDl_8JliF|@lZsPwH|gU(<=iHY&>NHf<8>!18FQ`U@5*8cM09r#TZ^rv3To?MSX+^{=kG+7+sg(2v}&qZC^`APiAg+i`8Vx^C5Uh_AZOJqTP18qs+R}^5OFc%7U#rp7^`l1xwzsgrqyj{%&6HDXh~wxzcrl0j`oUMMPc$_A+x~F(WeTOTn1dq&<5m1}bNJ@E;>+wviITp1`azL{gWY_&B<V-6G}cS%k=5xyR|I-Qo_U40}wBI)dFz^={qVkSa4^i$ofdfV=k55sPOSK&WOA)6a+^zP;0$-09B6T^_1J`K_&8-4quwRHN6NACpUzU%<d@X=j)5h)g(<Gg_!SE(@9m{x;cL6j_F6Y{iSPxgnYF{L6<NbX<K1M575rkmrVmPqfKRA?j}sJk@H|%_=DUVS`(kRXNhaO72A4A%wO{+SrIK@^aPvpXQj=4idF<^!qiIO-FtC{0i-jKJu&5XA6%>KxP|{m#Os3e*^amWauD%Fsd6vXr;DCGT2^;iN<gf>gTBBB!GFhN4}*P#uZ#3CL-vPryv%!p1*Sp0!5PnQf-Z7phK*Q+0#Vsq5zPJVJ?e%BXCwDN~-*a=j31+grMuoP*sW~I~<y6xFaU<>U$LG8%iCij?gR+KF32bwf32<4DOM5t{$A*IAzj~CZJL%S!ZCZS%QtBmHUg2t2PFxcxAU*a~PU}l2Z=_8PlBDLg)IXdkjaG%nyuE$_O*SGZ*}eb^*P_@887_aN?(aghp1~IWReXsFF=9*mT9DVL}SP2#0hr1d#bZ9#?b8!mH|iN8`JnN)HT7cd7VGoR^^-N#({fGRh~odc%s&u7#Kji1B66@TK87#RJKXiKqf0fh)q^T%}4ovjZdt+JO;y>Vc4D%q=pBYwS=nuLH!1K~Lic8F_r&OiO+Keuz33oL@VZjDJp75QL>>H<4`%U<2Vye_%PrCZYWaU53wh)&K$hih^CWlzcw12eK7U<7s6`$9xVF^>dwEr7Bot!Mk};)N9@=uirv($2icN?Z|-<c?(m8`LP?0|E-AQeX&7&LA(A!II#W{q1jS}>u=$nfZ`t9OW$9DIfYSae!$U%Vm3(1bBXfl7J--*UCX=O=^oZ5IzC@*=twMv${!$H7{dOGf)%e1NP!PUpZ?JHVkxQyl1%vIQ+2!Iq$||n&G}ZCIs)65k@h{*;V9NBZeF|-#v7<BNmvphW>>+X{Sd$)SUKtHimNd*c+jAssf$<~=Z{rqdvfbe(ea?vpy!DBp>bwBUyI-i^uG>v$^iv^y?>-gjSFcBX@j5H<DRl#yz$sfOwY#5l|3!IYScoBl30(tk5qopP;_c}4QP&!vWYc)hJu<7g-BE+^NF(x-?YInAyPFC(6zteS(6rfizVwEMDTEl`U^^&+M(898yx5eu$^%HdqxpyRrV&|uKLGW)1oW<6r+XBw#__an;tQ$ID9GwwF5*kd^kxqU@h%?bx^T0zC(_tLCA}oOVcLjB4E;<ERT=2%%JMg4|G^)OhSOV&`k(g_nl(o$`H8QL3c;Nac8>t;HgkwH6vy2En_qmi{fX!XGmwlRF#EHC>>HO(0fCx#}|Vm<SOYsL;00>s2$iiA@N6%qKNYrzxF;AK_7!g?~kw)o5gxuHI?f-4OR%gG*1JWI^VeZRq^Cv^JbnQibIHID{W8C-9Fi1Lh;Srx*e}PJSnZno?fOTrgh2J9=<G@3#k^{&%PMvGJGuf8cG0?>+~X(NO@odQ+ya=8p+PQz_BP8&GgZOpZg1a9k%m6i8*K;d(kUg%o8)_o{9BH>q3?EpO<1vS6|nqn8}0iJ6VG<<OGb>2+;p!tq_~HLXK!id)*K-Uo}y*FrW&OSrAs6|GF7S&YQiLs!io4NrFXE^*Yu;))l+vQ!on#DT92hhuW{MfiCU)=sI^2rWlurpC*bbG3WFy&fpBZooLo5#rv@)f<r2#oR&#00b98piZ}10H?o839xyd@81c}XqSkK)R{_UiU4UwZ-UAkTNWCi4h|n351%`>dlszoXzU_Pm^PJh@3B}(%uE);}3AITU+#UBlcoTe>g(BnGC^8~LjJ8CYu*aN_R4_rA8Letgmozt!k$p9|X5Kmd?N}hy>u}vMFpTNlPN{5w#)i&6=}SwJg>-Jiw4^eQM1#<2NN%Gb4S@L>E@e@xw_Du`yjlFWm;sp0eLt{fG=ePNwLV0IREr08L}h<0_CgAUsUh6j0q6D=Gt2piI?l123A4&i**@=!u*B_VdM&+Hc+7$zbx;hm0;?H-Zka<Mjco&+yB$5I^-#t5e=l%`vy^M;{i9Vdu%VDA00a*J^ZpGsOEx*8MhRT!w{UiUnCW5+&+p>t_<W^DdR$ZOjFak`1%dcjuei)%7@jT*Md1l%(tWAKRMll3dTg}T&lk#l0(@^|%m;&X;4LI%V>)@RTuDw5?tvGNx7x?(2QTI~#!4!t3;_w(?h?UsC8vl=%{0CBUp$K*$I!w7s&Gzplf?=4SgBR<s?<WeyL{%LY2{iBlgRwC6%-fa&%Y8+LW?}pvkw_nPxe7m+eaMr9tcVLfQ4o-GZUs(g^R0_vqr*m83Dw+Uh%;=cm9pR^h)Pp=VXoX{2zcAfvfvy!poWYz(iD`=DI=wyfS@B3S9snhf2I#N5i+qM_hGtcjg3B`5VITrHvzF-=@I8mzTB%u}IMX7gJG>04*M2JT6O_ZmM`DSLVDZ5h+BMBZ47|b&v95wT$#A?WQ{f>Bz|TXVel(`q?ZKWoK6KWnxoD#ckr@XruV$Hw`5^apKp(wcVDL>k&E0qntzU&T?Z+I@`!(&ANT@q|jkZsz&hQO2xYAL55&ZvI~vIgwPNUgke0a@!Mf6*WrvsJ$&V$F)H3&s;_<8z45?&$oL1P#B>u)X6R%)YZncRgWL1>xXe7eMTJsn5amh*x_diFtHo}Ou>++`oR&kEfqAb&&B1w3WajP>;zB|+RKtwF`gw3Gh>in2SUQgbp&xsk4Wz)3ESWweje*2IJg1Z30xx-z_}Ixm_@=_2!E;Im$};ewDrsYjnMOE-lhF=wE>;a!rUb+};=gCIBpPQhu;GS2-tnXur}!R@CVuQ`OwShZvNyI+Jp>MG-u2K1&P@_)RtWg=@n;ZsUdrH;du9^NElxKomKCbyxok%cYvAEuSz3_kWODXc<73vQz@tpZ2kAg`1eJg_o^P1%1;JuQ*O#3`jdmQ!N{p|U<-Y5#VH}0wROJdR+cRNu>?%@^o2e}mc*|<*DiqO%l^t`rSOK|V`|-2iGO6_mc$6gzo;8vUfPqFTh!4hjVD{3uMpXN1v1^kLzT|(j@bG-bb`tp>R<=VElRMx9hOhos&ucT6xgJv0TvieSJ@uC}Fl2$x4w!YH)nJ9>0*GG|zdI)&^Z-rZ!j}-75+(rPeaFcQH<fAFV$BPod2OgZ>Teo1)?lk)PREsg7}&V}oQ!I;Vb2At>`)GwL#A1VE<Q#>m`VqQ>NeG_X=`S|KsI$S2dQJZJTaP0_?F@LslrxM;3?gq&s?9I$O1tIxf2=bTZGsqFGRmFjBq5_BP`MqiLe2x53sUlph6A)@!%nVn0*sIXsos`49b<kAPj@jTZ26UQ4@KyY>AGo<ZCRW{ymfH_S&?-q+D24chKpcQQ_JMCz_P}EUQmH&DcI1I!mt{W)Z8;b6V=MiqRbyEVxc>Csk~-D+b*_>xzkdj?Z$%06KAC0mZCuOGktQ=&b8BivUe4fCnIP&u66r0S{N%VAbH<gG>}<m5+C4!v&pWVFy$jVWZDrF<Vun!Lu3me~-@310q1W)PH-~K+Jh&=)fe1xuNTfKFRw(`RE;*<Rx<ZA<*JRe)+g1=pgQrqoxy6o%V?x?u5gdxANJy-t9YzrL7HES0ac!KQjbmY1n~S%^-SF8$@ou(2mbBhhHR6)}s&S8T4fH_`(;<Dz)wr5tn~9l0;8~cSOR7I9E!TYerm6i9(Gic7f9q^+(e(|82bY%<fZBV(S1q8qkA&&tn{dO3<Rc5iNNf=6sVkwr(ZdI9cY<*_a(MW+Fbfxjp<NIC7;A>i!5YfepCtMBO);Fy5bwih#?ccelqepE89?MFpHTJ~$15M}M&E(xhqnCe1ibplW+Kq8__6+@Kf2eO)OWH9g{c4f!j6?6KS&zKNeX<VD2KLppfRfkCKNaitUiFZibC;3G>4WCg)izS+587nQW^=EDrc-Si)<AdC>#2QbHpwUj8rWrhQK`Vd^wKM@J0j8w6kF6_5hnj8itw41k!xq5}adlmouG0GmeLqEHrIj9vuO7(LCu46U99A#d1%-->v4#cL2uL91?8~`Z8tOo!ggr*Ka4i9YA=H3SV7KkT|THvEYA=V`TF)eL~#f?9@$y8;(shLg{tDxydA*7P_r%kYwPax-p-A1}ygAzj;Z3@tQ^#qM(sVuwpBT=VMwJaw0T#$7)l>}vjs3T@-RUOcv3(XK(fx8SY9Yn0vA!cXV#WO~5FhW5-52r8p9fwIyLtRZWn-0U0ch@S^Gw6xekRVF5I0jj*g<S>mgxzLXB8e#S@vnlN{F^Vktxu|L@XBMJAA`ULN9em?y*i=8&c5b_GAi2wtCb-^%oNFrAm)R`cI>VFy3M`T4lgGRRK%$rx?*aYbR^^}ox58%ck1GzJ$3FJZx~juhN|2vpr~~d@w58()I>2h5&!XlmIqCWak)@@nyhwBvkYy!e-<KQz=r=^hyHVc7!wi3WX8A1`h5wUj3c!P5{M-5MzOpm<b0@zi!dkU6t;zy3o>C~Rv?N7h#645hznvG{J!s2(c0NUP!(2aW`Y|fM4i<Xsb-7)BwKQOaSP3$QNjxeu&N+%Nf~_pn%r*?heXnrQ&?dGLavZBRM%NO?z8HH#g75#A}TeR)D$%SG<Q6v<VF|Dp^V$N5yK;>wkEQiOEMbVBUI>FG$AH*YBNhgM9u<MzVi_6TGtqGgP=#@TIkE<m1yJ}uqdO4rc}tmz{m_xu+?ch62~|dmE!=ZZ=fS-?uOA1#tS#f3jH)1P}YF$Liv`7fge~#L?v^Xj*+N5tdiok{F(32F*unvoOpFW46K1*xTQjj(sMrWExPauupZ=x$qFEh1{hz_WHL)z$^jq>r!V^n?XH@nQ?3MKyb?hz5aqkgSMQd}os;n-i-WsNS))p~a@e*$AdV&_DX43IP%VMys#y4_E8WBAD4=i#zu~~pFM_QFtbKs{rZGW$;`-~*-_Vq<Svm=fqb%s=eDVtxzB;%f$4e4j(c5HzP?gnF2NY#e+7T7g#2m2S(+j8+hmNXq*Egk7HN-VCRRCPe%4WK#?8;eZfLc7@E83XX&^PD!ciTxv_UY>0Ls-2)b_nAN{#O0E*u5w>F^ZEkL>vNmBG~1e;dK~^oUi^nb4IStL`3R=GM)bprQ#N4d$2KMkPVY6TrJ$xroiW3*w0a5gz5w!A3HAvu`9bnVC@=|K6%y(-GW)5T5!YcK%r%mQ)=4(@N0U|KO6STw~V3dxU;Ew$;^Q~);b}C#SHlJ6aO-N<8<%w{d&Dz&hIDPq5`M0S8b&zQw9iRjaqZdPSp$`ZTXGho_o-;_Izoeu{oq;o;NKRfGJ$GEF}-PV(Wq#`M?N+V;V>kumaQe#cnsTFYUE8n3W7G|8#Q$2nfQ`Wy`6ej6BhT1moAhATWS>z2)+^+;CFVN$oB6#j4ylt|a}Ngf<=F<HY=7mkBJmLe@0fLQ)OJw5;T6$-GdeAE`g8#-BO%&uDcd!Ne<R^S`3V+Md)sd|1Kn#M#C&og7bjPcxo&KXC?Gu!GGm@@&0uHJnxAfB?O~DPRwOub8|SLBPgOW63kosXLd`jvQF<pHs#uJJ?OtKa~(qWXxu)knaG)>K>p*GBLYNAI}gkBP*1(3G1gGJ)&4oF_S)Nrr9_V^u#8`op)l70B=F2<MQ-$baFqI)iDS0f3fMdi41};_n$Rt6n+)|HGTg?PaHAdY>_P8xgF-O((YW<sPePCHdW)`lmnxDGz`v$&uoM9um*Z3hnfx{Gpf4AKf`j*zq`M<oJcqtdmI|!u3(Y)b-L42j;=?RRJC>Hky9$p<o3wAHoAp^gO--<HVGtg#5XsQV25kA>Kx9Kv*VLqYMw>@3=A&8!+5(yIgsmg4c@}jlXztxMog{k6s7HWAMTcXM~T9KsL4107nZ-Vjmw-y59l`o^8Bs$NHHttfz%Rfe<vsdG3Za7a9u@UK~@cI`tWcz2NEQzAkT0>(h&~2v5K~LEwd=$!U;W4oDH>@>pt=WmRTmmjhKy5V*JniZ^SG%(bbP9n(^{yR4tqvuLMR2PnQ&4|I18!pP$*WfU%%6px%xsz4#pfGXhJcczS@%G-+;FPztozK0k^FQ?M1_Z*?cjBgXg?A)+vWGw2X>*8#hoKpoxz-~q$|AP|aLdLP3+5%rn8NF1we+Sv5ucIV3)Q3)k_edp!etl@ZQkH0qa4~`@Ut=R2LubVHi&0G(BozuMj``G?`dPT{x6nD3Zo^8GyR(N5BF40?=29pytLy7WC6KD0+|MyA%WQulO>JutrAE8f}k^+-^RuWJUKb^fN$%!a-Qi!3}#^m-BaFm_TYxRMCg9tCQhxIfarC%|ZfE(e2XbcF^*5l|MK!8C~GJ@g**NZKtxx=-~PCcm0_+fnE0Z54fCn(h(_@javPQ!x{YP^uc4?17Zssh-^3Xl{W7B5P}(dp+Qv7}I?xU)k`cDtLrTWRHj2PIY>Zspl44|Y9{6f$SZ+iag|r{3r9R^N+D`PeJ{@O`&4#pT)GJt-6=DIzP^%H^Sy55s%)dABf+z62Y(QoA=0rgP_Fijw(qq_5bTG|%^C%9EYX4}W-T{mkbWJN+isKn*WJvtJ~|PU)?`%A>|nT54Q79$7MVuy=|3oLz1rhZHZVeC6e|tv=khZd0(jNpP#21VJhCJ?^V_Mke0YkK7=kZFTR@!3}PhfcDnH*=Y2Yc;>po(7}gn-;y#@a9{%oApF-?D%onaGNuHYDg0J0#Y_=>rfiE$8ExRe2?3r0#mHuJ7nSMpfTWmdmY1X=8xCiyxJjOM+Zu;w?ZDV}VF^p1kVI$3VN#Zs#RDw$Zn4+_83jmiOShhrs{jg*TcykGvb&sHOtBo%>V>vaL>IdQv_YPY7XUI%G;xd?Xazrt6eOO1w>cyRlu-K{M1y4$Uh-i;0n<`a?UG7`+%B+3>0Ih*CEk)Jx2aXq&S|GBrBYLoR@z3*6$4x=!8Q`5U6Ps0)j7cOvu-Zs>ErQCPXwMH#jK?I%uOP5_jx8mf)e?v6$Bs!v|tzk*|_0e=LC{*<ARMCtuLg^p5s6=3+3uNu_uWpY79f+u7=Y{C*@FkS@%{vyA|`y2#OH|Hd(gAEBdG${E6ug1Vx{nVcF7azk*IOHUYs-ch{?T*=Y*M!wHhF4mLqqXM#YX?CESP{_I`r*Q51Xe0B9o>8;qK|5sz`)r@I%jc<4Ft=QI;tucTE0TY~$5zdJd25e@Sk^umM;H2CAq_&rfl`yG!GS|cYcG{!WJ6QlDHpmXX`iIB$@G`gJ{IzNdb||j9le5&^Z!7Jxp(!9axn}(C8Oxai!S6bMr>(929+_6F0|$RY=1#xfjM*(qtU&h<M0nsB?10VPnW&ALABtjeUr^Fxg915Iox9G%f9ZFAz3h3NS3U35byi=SE3Vbko?A<+y_#ZbbN98n#-Cqn?7DW3ul-E_YsDIO_^Ykm|E1pb?mxC!`>T3gho@J^`gWAg5Sz6W7Gi=2A8;MWTJ7E-IFfb>W4}Y299v1dw7$h;5*yP(LMya~u;(y8F(piA<(MG2L6Jx#!amxqXedr{xuU&*k$_<UV0**l<!Z^6xVI>lSeY^P)jh$HjD_mC(Mzs){>2!(@1EF^#QB+3p{5E&M3LP^^{;KU;8{^2ktifeQI)WUL*(Q4dmU>Ol+Yuu*4J83cE5vSp;#|0(Tv_)4c1&b?mUowoep{dcjAj2z0PJkd%Ifo4e_RTrS_ODJgLpt`hP!Ld@rI!|0TJ_6k|KL_vA?@L9X@cZc0H5dZbIw@ngSPj?fa4nJQIAwL9X;VtpfBNEb_H0$sIX;;=9v#Iu|i&1jrCoNM1|Ji8hBOaJ_+x1w0Yke9wV({bLT8P9Gir>plpD(7-Cdegb~_<y^(j<JTLnHGOs$5zAXIF^&?wOsaB249WMbe_GV7TtZVdkj+w&`KbeyB%PjA!oXPG?_sXv;n7w`^GYOp6Au*dVf;R#;d&-&(`sNc2j$=XV*=7D~vjylNiQfHeeeAR$v}k&hL5C-p*ym;#s3N7T1d5`BRHO|2J;ET;Jj@QsVNbB(-KqN&PM7zZm{Zf2(z~mhE;n<1K%^wq9!Q>|}jTTRgvYmS=ZkQR~rKt$)@oqSmxtY%_;9yKNfht~qjSx#w8T5yzUN?P;bqd);+yrM@Rit9I8D|Gb)JTrGYEFvsQVc4xM%FPtLvPO7oyG71zPufKcs^fA`mD`L^Swpe6m(|5CHy+UO1m6Z5Q@FKNJozwOfqV4T2T*W*7B861E)v@y(+c#5=YL|=Lq{~^;gE?I~CQq(Y!^lmo?KqjROK0p>NEVo@&<<@h5`8R||Lc`R!!S9bXb&lcDLZs*5k*cNjj~he^EkSBm`eGK7O8C$^Op{s8Z*9KbY9Y>ylfY*AgA=w>7Z2fdSHiLTV%a7^Pqo2>m_ft*({lvsbcQ2vl3VKW+a2cgS*q)91#{Q?g<nIoH&6%35o;^NI@UJ#@caOKZcck0)Yai<uy%2l<bvZBDGZO?ozBfUAtZBt)4H{p6B82b+xv79(|23wzl)CyBw4$taP{8HKPFl06<UxlRy9*7LW(T;b1@>kqFcD1MD8Cvk=bh5?hihI$(4oPlbZWB9Z7<1kq1L6ixF+e}u~7jVL}pb#){H<@x}rs8tbpPLc(lNpsbqlIOU=KXpnwzQT`9Yfzxl68RjjPSWDqxxFHjWyq2A3x&Nm+!ytiL;HxYfoqcBqNnJc(<cnIX2r=Z4PZIzgmsuXUueqIxyDhTPTUIVXz2T6<~hNvD3Syn`N+o~9n=MD*;ZPVY&U6Q1v2o4r2?e0@5c;^r5pWPsHrEM{5G&G0!7@;0^#1|T4MVvXXbFQmuuILKuJ40F<$fa5|5cP(5{VIn9cnFED1;zayQk2neGnpl0!QJ|1;3nbuic^qRc(8V~1(x@^_+@lV<+O?0o+?S0ZB6kQot-DYJEmnypR;^Ma?JgTqemzmHXhX_u>x38$aN^}so<1xbIkQB6YxCA29B$F%IZQ|y$4kt86AMMiEWs52Vr3@%?7;&KK3c9_F_haoe1;XqHTraKk;3e+;Ud{%NuoK#&000KADaoNcoMhuG^#X>mmoq9rRFKI`0BgH?O;+<F!UTv~%wsa1Z+l&hkh5kYc@IRnuOQ%kEaRyG(kYahDxufPBf+p@!Mbe^b>6Rw+I*xgmP+U>5{W#xxHqevdN@VVL(9q=Y8Q!W&)I<K`0|;^Bo;ATNAq(HvE)Jx0u~M2B%M!CaIbxI21+P%*^39J{9gWRPbn{F>6YB&-&$`8`Fm9HIKv`ZB$^QjplWjh2xxeHf%o%t<2o74s=tQ#73oDTPAo}sRE`wA%M8l(Ta6EGMI@Jmt3ZVwm23}C!?C=bEuwx}XIY<g`{p{-7m~Sd!`+@U*erq%?B$MU2*F6^X!Q230q0kY_PcsxD@5d4yuABqN<7Kh{s$H$HLOmsJ(LKZ0#H`{F0<J<OfuEdE^eSq0<UKQFM$*p1G)Pe8rMWokXJc0f{doHxqlp~S1yk1~($I=Zj`5g3*K2tMd-G~GI37?wXL&>;Vnp$%K5<+kA2N0UIueNgUq{C?y{rNe$2(@5MsxTX_$S{X8u-zK-d}yQCc2ww_43)lp%G${Q*9s?ePG4{RM@3O<|{(RFJlDDL0_JaATPVIZp@C`x>N6aJE1Ml;MHd%(MVIHE=a%DVUUDdNx0Qvc|+!v-WQu1M=eIf)7D!=*q!y=;aD;x76hWI0j*4kIl63IrJK1{4|s{@%DwJ9(cIH-Mrm=%{A0sGc%0wt&M)--9R0at$hgl%8Lrwer|-3ZlRmxUyIP&B1;>uB+A$sVj#I=2!r1e&FNq~1om=~gZK6e7D4N%MyIY~+eMpIN2`%3U@-)W>L|!q*eBhfc@IB@&N}p6T8l_*KAuY2J7UGL`CcI%eL};qsQvoYqu#*s))ARX9YJZB7|Mq(&V^Kp8y5nCUj(Mj%cAj~sDnwePx6&iApc#Hu$!MDhqkgL=nrUDebXM-!AYkzTsBcZ;K-lREhqYuRRx#4`sBp@rwOe9Ac<DXASw`KIt_fVzmI8WoQ=WtXNcj5fwxf<Uh$2LQ`HxfC-GgZfFCSk=uZwwP)NXx@Q3s>RJE#*z`?B3La<}q5RA$93=;@NgN|qkoAQArn8Up!lp@EFkI?blK4+1o*ZNt1<SifYmkA2t1hy)Nqs2BKAqR6wRjdmtrU|%S?%{ZHbzODf65M!Vl)?9X?tEO36vDw#D$`pr{RlA{1Z1a}<FbR`3c7)<(hl5juGxkFBT46`B;>JH)Ub_CHjQ0{`jQULV9hh=I&?MApPs8Z-J<2*l%uB>LH_Ae8B4m&!em_M(tZV!k*7u40*`z8WFp^TmA&m|Zrxbt_9p3UG>$JXib$=<;$uok%L6M%xt)~D53GM7Ybzbkgf^px-?`uiT0xgF)6~KICW{f_vTo_t{CCtqsUc`9sPXBbQFKK~7cw)?KF4C+uBG(e=&cQWwbHPBsiW#mbOlWAeWhw_sh>#F73qDH1ZEp^$v96*EUu3<^L_HF*31JH(l@S)2>G&Se_QHonY3`Oj`B03v|I`Fm95#V6UfXSZ*C!s6&#}Vx@fy~#DTT5PTy7KCuQXL`DO;|@>a0$SkgTJkKWIYEypPCm#07gS)n|XAQCSpfQmWV*#rDaBQa8=wC-O<M>dMiTi$vk^GXPrcUn6#}NITEXrJ)?LC|y&+H{zor$f!<`jqhOJn>_kk@F(4^Pe;r1D#4^7yBqZXx?w4S?&d5TZ;FVhM=V--F76qx-@J#UB~Ph4q!<z(8F|pwVQC*p_4RR7Dv);>-Q<uLS=OD5jJttlQGn;ISi%H?V3Vq12KY=DBpPaJAgqwaX7KMn+=p_PTN9jMVIK9<e)^2^^BP7oR5*sl*NS`zg}e{h#!!Ebi$c)XCx2{$$r=m{+P`V%a42Wc?IbdE5Lczq$9_s{AYPL*d(TOGBN@qd%}r+LygSWs3DBd)Os_C3GGR0OnU4Imj6l%B6T@0$h8~kIU^WPa<#SYK54{;~Sk3gVk%ORkhpf0R5mEha3x5O#B_#A0_ET;wlV&ohdiU3{RC19MH}+V9lyg|z@y0qE0C-q6&9*QKh2-Dlh5U@k>FsCLvj(sxgt|qfpBN8i()y46nH{|=PPG{vRJW{|Nv}GC${P)3!InaVT?zjpo;(iIyGQ&1D3ArE8mA~uEW-qELBZ<Z-$OWr5D!0;)D?(}ZWc`jDxxk{;~oKnW(e|F5zt|wK4@WYQ;5jg#4a#g+!~QXr_+llG|+sQRwNUfj8N=ODupyyLm8mrzFQ|kzQLp&^K+p?)v@6HFOei5!ubF=4~tKuh8A)Sz}aoO*vsXVi;=BsS(R!dr^OVsGe*~JXlFZ>&^uL*G=D|JSu~N-pp@l*Ist|c*6?aC2iV|J`=Xr1{znp3{Z&dx)~)Id{;bL$Uey#F!w@2@v`$o36KoZH7dL?W^ycWAjLh=lB<OzC$Z}+1s5=RuffT%Qu{X8>8r<JN32TayF(F}c5s2yJsbkH^SEnm@nF4|z3KdN`uL~+KkbP<?U7E*bkJ~$~Vtc2ehbEf;WrG7v=-IJNrwr_NO6H5LI=WtNz?k>n*tmYZTG7)eZ=;n$6`^dh5;ap_Mx1169l7M-k;@_P#{*p*`D2c^MC2TLm7)J3XGGXGa6Nl^zeI3`P6~oroiy`F*xZn)DCqBj?gRao&<3q<&DdqQrTY_6Tj<pK`yJII>mF)RS+T$%2u<ezVeKhoY9OU-(LxvDQX`75nrda#qG->f?G1pa2KQ<Ws8kP|G_Hf;3my=`-=8eE8ibz8VPB829Rt@$IDfF~L@&=DXgj{1&#|pJ!v&Et@(KuzzZ;H-0|n3Bhhd$qgvUN&L#oJ0@2-~Sku$Skz{@``fx%DF9zSX9Cl{D(R+y{jGnBy6hOd7GOX^6zGj-qD!29Bt{)Mx)@`%VFc&(`rWNg_K1Pm)Xb@fbqZ7?E?$-=TDOdVnfr=RMF1MA|<D*-tq&`!?<gZnk5ywN~C6Dupln40799D?dr+A22YFrrrnuWeTNx{zDH(~5aFs}%#pra`Vld{oEX4fI4S!{jgc_+-?UzvaC9mo6ZMHfwyJp`aY^y+tr{q|lH^O1wFut~bq{hv7N322e56dLeMuU1<m|nQznCRo_#92^}^i#Wa*o0JeDdFVqt&Ktq|b3LkL(wQS!x!RV3rV=#aV`u$*A;aG|}y7g8U9d2P%z<o$@N{bk1C_@2$bZaab;Eiphjtl_egzUdKCadd$10yUZQ$=S<Xx=hEx&PsU?B}N0kZ}Zpc>{)GF^7rc>==!Q5c<LUCPF%Imw)J~pFfk90X3pxd?B0!hk-Nt&Ux$JqptL6m{5u{)XUyS_f~#EYfY?A7K4nrappylgDCWex@wpIXMCGB@mtP}zyWm<EavnmnlYw61OBNbMkXY!0V!v(b4v=Ko8vPE;V-Y#8BrMMClOM>$VH@*OT=lZNyPIHeS)Q2TXS*{&Ke*K(wA~fT`VcZwdgtN;@5XY<=ZX(>23kgPNbGEK|OII0-0|3HT7{08Kby*3tNfTv*at@a-U?{uP^yKSiuvCWqImXEap>Mc8#|Od2*6VBC;jk^cQ`yj-~0iUlKcRn8?ZDoLszL-w_UBbfPgb#Inl(Q%O@6LxKESuyxoM5cw-PlDbYmE^4#xyCtEkyrx}vjSMRkU|#{4R0@Ta4NVPVX2j(VEpD*gQRo>ATY1V$5kz~KX!eZ81YVcE<dU=s-LXfwBL-WL^geru1i9Rnh~4#z{TrA_S`|83z^j;l(d-vjF_Fo=OOhlUHqB)>9+j@;!!<3dk=GQN#-e*)d%}ytDW%{GlR={1`$jPj5#3rqdHrR8%tHBuz{>U8F9htV`2VJ4w_KfZsi6-57ecsN`T3&{!2kRkUf%|oIPt&eut`>D9l*|z#Sb+l>`<9P++`OP8)U1At49-X?x3w*bAOqBnFjxsji177zrH+%J_-0=8%z(-w1pa0dCRZP^!+1;e+1~Q+EKRua&#I`4nzs~31CiGWW3;xf>}{2BYwN+abiePBfLC_buyjAbptqP+P_@+@k3l$*x8(1`(0xa6S}I2P&`f1^qV!AETTwix2sRw=0i_92`NDxUsJLzP)6jtbQUT|KI|EB{=T0eHnq{TWrN$K9yHr$F7`18`^8S*`}C|{f%Xx>y?=Xd+>PgeZBKmi9D@O9MZEk42D)@OR1`ckC*mCL`L4YQBX|p2_Db#_jlUujS%^wYQVTVfGo47sr}Pe&SdQ`eXvGrF4EM3cGOt3?=lWp-kib6WD)=|5%z}$NFI}m|2P+SZWVj&Ct-}w`v8MoZbm7hfb%>0DRb<Gb-S(-DF<LUZ+DvgWDs|u|Um<Wg#7<1NdZ`IhyxVsy#K3A*e^CHhD&8WrEM5HD46u|~O9b>zDs%&oS)#HT4H{Dn3@>{`#W|}0`Z=A7B!6A7D|q@#x@c2zV0rOf=;BYj21;!H%ZFN!vC3$1$EoBt#WNW8mBS-vLPGzAPpf70=9wzd!vQmgVM-z-nq$KJ5t}A5jhXBGcF&gBg`<xy2vXrrA33V5{(qnZzp8)AN`I`Nv9AL;!jFhSQy9g8u_lt%w&iKnPg?1}b&NZNgfwo-Y=s7oA&~%yI8iY<uw9q0FpjpyunQaT>(S)|Y-3vK@7YC6Dpwu&yZfG2N*A}xwNN7AwB_<tBsRh~$ma25QGs8aS;3b=nL|Tfr^w<Qabk03yxq#!;kjfGpkoz$a-iox@ip%2vd6&UkJiOByb+VZDFNixSbi4{OaPH$AJ8kn&HpW51R$zn?nKW5*M*0&;N*leS&M6D8-@W66VH`u&+AhaSa4ra8ql_0y4$IZx>uMeWF1?vSx5&)T}N{lgjg0mK=XS8(TE&Goo;gTfYxg-ocZZE!dKj=FROK;+$=G<J8RDp6uibJz*67Jdq|+fKpmj9>Ves+FdUOec|KA$0abeL5FOVv6f#cZ>417?aoKbt&-2*GvVe2A|HnhO@xm<@Z)e(SRe(19CLVbL7q>z&@i5^*-_V*)-s42N%Vi=Vj$xsAO}X{U-Ob3TPzSVRHF6^r#0z2t|NGS#<kmL}4~rN#t5AiKzm@gGk-jyhU7u&f?3s*<F4qLC)}ncy{5zR8zH&g>7O=U?@PPz2y<N;WBx8>pm|8L49FDBdEpMbIGB;~%M-Cg6P4JYU1dj($Qay(VWpNP#5kg+*j@gk3_x(xmy(F{CrW;5vhiZuc0Fta*cpt+euA|GGt<GFB7*p`K$7ju=6eEuAgHqIBs(tK<I0dy5=!hukYXhL&&)BhsYgmf3ZVzJBqVM*5Mk<gsJ0OWDY=ED((jCYV0a4gsyaw17NQOU;0*#!k(f4a^I+An`i2)D;4cbMwd7hfVrlR~CH6r0l95TW+vZh|bSFG)UPSZDr%S&TzxJqxM-Z4}&VXN_L%iMI;w3?z4Uvm-}_GhwE(dj%0c-AD=Wgp~2{X@<lC`w}*PQd>$v&2vheINH2&sq3#=RCgN6A%T>V14$IF%(~4ny@rl+H~ogdnlC*<R*?n2;QC;`2**<LlFMLG`Ml({dW6TW7#Z48fERA{RRuBy(Lj4%%2#@v;a<L>~tec4#S>;C`O)C0qECSY+C@N!zwSn;P1&fR`g|C{Is|SThR!C@onPEqMUGZ1wzIig=mWfSi;V;^%Ui-?kf%Sn%<93L~ngh3I~9F4c8Dtp6P%bWG|laDT@hb^;D+BecO6ZuFPEW4QG)}i4Z^4M_21yM5No(^9&wAOH@B?phP;e<9BWOIuyS`O<69Xs(7f!xevc>F)!~^H)2Ea`bNt9ESbk6y14vc(E?NuGYO&xd_vETgp0MgjL}zj*qRa=5L8{W7k4ZUX!1X18`G~lKT5w5g_uOqwrLhG($rD5g=_cA9Ob<8Se&Z*DR7DJFhTFg#IihF!)r1;;B`-^zxVA#N1Ruftn|pRZ-kZ@f4@u|b2=3LCwPz9-nm*?^rjqcbZGAQTY-Lt|03IwvhG-9-`u_HNtlcICEP4$J=r%<scA_6=MrznFq4S^sV%Q2V7}HN74i=in8X2|+UX}HloA#GhZ$hbI|F6a{ab>0R-~DYO;CAQ4tJ3KMiL%9C2rsF)Evp<w_g9bPHbo~fhPnGE{!nUW6*uN{9>vr3)`_BS7jtW<VdC2noKY7cHn=>NfPY!tueq_{hHtD*)`a7tqNgGQ7_6GbeHc`PzMzQn5Bp1^<jv6Y8b+p@!)I$Pb?}5G-B?D2tGR;+AJ)?-;kN$wjpj$3+Id2dT4zTp$XfLZRV&UsjFV%RDmR|hVazU|F6mN+=RVr2iM2J{4~jtA2YSf9B<yNG*cv1Fq`J>G>`}`FYzvIJqYdDVq=^QW+ZO$(j}IX#y(b+8VWyHlN$D*un|1dxiQo|fIEvL)oS?Kh#UJOsvI#4w={<*m7qSjdZlQxZF8k&iefB@-Y_Mt>rA5x-@dmY$ST>}a!i#6sA9;2onyyB$*Sf1-b5sVi#t7ANw?J$QtT(Z!?Y61Xkr|nLqip-eh}zrj{HRi%OM4-u|+`VoFvgA=%<ZpllD)OqKJMmC@?!2h>vM@$_>`}&L&hHR)e1%)L}d-#*7N=Z+d=xpt@2HHD13l|0+ouIYbwUubAH99k<@??!cU!fk2h!$G1;in2B{TVZVduyJnHVBT!}cL}Tr+G_u4$+L5Iq5;Qn6&x#8+G9@#Itfk}z@<pp;{EqMIGISF8h`B6cL8Gs@N$>@AT{7=*BaFIi4iN*nVcpR+fF}i@rncrb0tFg?<ojlw^9urhLp^<nu@(;^B|#tq<QotdpVEd1<oZ8?mGC(^KeFCN^7w|QPbp(N**7~fh+fOgFQY+D9%6^y*jyWVu*T6$T?MLa(3_dUaN0w_o27{!MZ$ZTKGp5Zp7&hU3KsepqgNDBy{hhz&e#)WXg?p=bs%s4THY2zGe*XvXIR>9)mAq{1Go80BQsOW6mXU4iP9jot7NpIw$q|MvoX9;N^g{(MeaDbsHT?Vi$Ka$A)CJA8ctDY3FST%4h)@%B}dGJr#CvFVdYE%2I|=I5u^=gbvG3*&=U2_q~_$Jg!5u(#$>!{CIS}o>W|uUHXbk4GB0t>7TFE@R81>bOwjQumXzNxSK^x%UnN1?chp1x?Hh!W65#-tQDr^!o&k2z;|*T8`((X8k|(3RYp2XS!SbQrPxl7JwbtQdmU>)N;}2TO_r@?~NgfEq02HblF`t<rQ?CqTVG4K0ESSe(0aLk!QseRj$HDQ73HPxbeY0I5Q66kmD#b-1pqnL#;c83i;dRxtK|!NEnE{=3ZxV5&|8UCvlEV3|=DsSrfZq4)7{RWMpiKN&h9(1QIzQqr9#i}7z5$S^@eHHHP%hOEya71ebdZO19ZR@cH?we;fevis4TS1)jTJc(3={9Vku{zwoqA-Wi5(Tj83}g#$}mL)i%Xq=YAJ+it?JC)+i}!ernKutBL>FPNQGk@>|x9mNkaO{gLHuDDO895UEBNCCI;)V4pZy|<uBsV)SN{KyN(D@$QaL-X^62B9^ax(s<%=-9gw6>Dz1=>k-OraRu;I1LiUDo(3%yIG3#L}Um{#TU`>exeo8apXs5QwpMywR90Ts36>dZd<VM0(wDFCyMvjn>f%k~74veP5h^dJJqL9;X5t5|TV3haoA8GwzHY{s(q)D&nR(h6}X2n}q?03}|kB&qh6+!w@+XO8SO4@KPePsRc35MV@u@1o5V4d-UXC!@G`s`=vKw;wy0V?e-g^8cu5psX(>qWYWpTmk?ZOtanFz%p534X%Ed(ZG&)0zj#k?vc9%>_zPAx2vCOqMbdF|w-6@8NGN_h??*t(+$A$A7GgpLKVDVrF{#=^^dk_Rl>P9&?tvw_zid#EYUkgzwV!Kq#(uLC4!Ok^!%t*!a7BSuqXwDY39aKMieu{MWHJCSq&dek&<)vHhm%6`XlxnEQ9-+3Z6Q*cn%D;XMkP&_H($6!<G55=7LYGePk_`BwrB1Q5LmO*dgWLc>dd00fs&zj=r!aDJ?Vv5TR}dX!=%0y1kRFUs39m&{Zxgi6b>MPP`hn;w)!^F5RA<bRbU=WtybIb_>(?1PfE{qfC(gq-xD7}GVdwF>lj^jUm$9IB)sIz_Sxj+5X*!}7LWyw;+{n!?4)GfAx6-y9oMAB2^haH|rJ@Xim+#ZSBfdzIztY#ri(2&)8k&Rq4V(gqG#C7k%JK^*5Pox({!)qYT8d(i;UkUL#sObe15utPbtB+P}BYdeobm}z7bIl>V%+Y1p#-DacgkB{Y1=kG(ahB<BBI{SfU@^RW|B$+tBu4oxT;~~={=Xa%9CAELHN``-Mm5kLE;Bth8C5<Y8egs}u!W9@?S>n5u%{%xK{1>PdspvM&LUHV1-9ar01Mu>^F3T@pi!6!kc|TxFo<Oe4L-02-8gI5^g^`&(&DkMb92?J6Z+j;c1V2~squJ_JCt?d8Q`}69fgp#+!a^Wc$zR2hRTptU@{wTOJ$5(OsB$?nah1>&t3BV4LI%CsKQmOPZ?M36?njN7W_>9A7`E3VE`dI>545tMLTkh6Sid5U%lSz*oz<Z9b)vvtZON8Q6dWd@lWPm1oP4E@#%CBPG+U9~cY9fq9gv$diSVHPPC;l+%dEN*(+w}EGc#*Iaw+#hA*ck|B=+ijp%iZk0OMT0X*JOPs1`|o+dV_}cbg-?PoJ3gqB6RFPXCXq4Lu+dbk;e7nCzJ6oh&DkA`|BOw(tvzT6<OwMFi5cR#Izzh}2TrAQBgZxD{VQ$#IM(JuwYvTz90Q#O?Z0MT{nqD(eKA0dsdmb@-!cfE@M-WkdnS9cWB9S|FQd(}k*ZA32`>l*(&ddImSzsuRMZv=@xg0kYkQ+xrOd9Z>7+9E0nM0>(n*>Yanp0El^40u_U)w}8iHQ1bXNz_}LtL2#K8r!4JBZ@?=#8A%{E(=3*71w#)crK0y2$Fv1kpgrvn!}bnc>HGs2T0hn<LI730Mx>j4O<(t-?Nd$#bm%1KDp&r&VErL!{U#!{y7h(lr`qD~5$tj$z@J#zig*ME<7+r1f2YUE8IkZRlGMdke12qMj8O%!1tELOInHBr<tEGj;UzTdDd`zA+eoujPRGn70EEmOWHc9mBS3EOl2iI-pUoxy@4b-zX~6@lj6qjcft~Nr;Ygi|6)_7}j|fj5Zx2o!Lu6RFq$rLLN7jMJerKKS#87|Ow`}Zid$rh2$g}%6!g=VZ%FYiiyVR_6So`elV=Yq`#6JxQiFbS9g2tRgCQxQ7KzASDx2iV1)(@}X8!Z?62BDS8!ljI-ur<mipjS@x>=YEt`V@}KEX~94F1G{3H)lUl=JX0eFrtbJ`&?#pPBR>|Y|1a3hu%-+H$75_seArf%FoKzzRu}=D5Y*f!<3=E1sxOkbbPdpW=h-8__(c$w|PDfAy-<io41foISI5!f#nYg&Na2kl~t&)lDyu=xAB07Fh$c|3R8g`R-;oy!=jiEa^Gm|@>p&!%}#>S^{=xq7^)cN4w9abkOJiQh=(*L3hylUjT#+a2z}lA(YTF1^JZ}oJ9K0Qu#Lwgx~4@>!l8A>CFC>n6e>`r$BLb*{3NQHUIfvWC--e>P98IOch;Tqy(@5eR;c!`Yrf0ALPr0F3HpP)A(DgqJ44uh)n^V`-fPhe&`C?}iXnu{VhFQsC&L}2*Ds0H|1E?2yXgLF6Y6J7K=j-*4Pld>;i)LniqYBJJ>(&dJ;)Z6KPS_*vzXeM7wi{j-tW&|2V)_*dURst(~;0`LLKTX9ddK(5E|G`naPMcT}vP~>Mp*G#V~-a^|ocwi6=(}&ah}&#9zG7=3we};fLybvF$EGHur`jIlvO%Fh`95ZA6k*!TG_`OdCs4pjqN1yv)vNS^O(8)>Fxr*V$EKv=R;GU}_99z`!sd*j&O6rikLX{|@aWRU2!-KIT<18^4Rg3q2f5_GaBC|K&cU@1&3ETnf#mCYD{woP08!_2H(Wr+=Vun&`c&=ir)UY?D*>BU4s%@tD~p<6@uUTvc9aIH<6GDV4lMSK&yn9`Zvh&<4pw2C9XEZ<G;K6mQC5UiMWdTkMrVH(_*^Zd64EPnQ<Db<GT8!`<DkJRvKC209U^AB3&mZ29zq|DJe^n)sD3Ao)o8;lOG4&1RU9E#d#+I<0MG`IP&)N(Wn5Fg8A`<x{E_jwo(s@-(8kH0B8y{9Q^TJz1Gu>Nj|D5p)P=9<`bb;?=I5*jP)PD#%&#Y|RIH;?u}<j7}N1EGZ4oG9uM-?JU=7Ay|CzZ4lGlVE2Zhwc4P4(cEC*gLt2^8M3^y3k2^2=vt&~{RaCd0(8}!52BRWj{BnJZOyD`(o@YK;bx@t79A99G3*z5lG1Za$TuZQOqid)Po86H&XG-K5To++F8w8y*U4ZebWq*|$u$;mZMWX}!lG_jiYmK+!h$J9XuLykeaaIPyYJ8?Ckt;xYZb@irfVexX0ngjagm*_VukX(dO<V7WPYz!jm%+ZB5i06fT#BW&ya@V4AEAGP0FCLTj9NFIS13qopaUjh{BGa5Ju8IGdP;}!@J2ieZmiI6Y3`Z47Q)5SXx~jRn3M4wH)7D$D)y!zcDq}k9mksAx~bsZqL2Vdssv6!I05PxH#;ajuIA9^n16?j$fp)?mITk<dJ5&s_hHdrv*vZA>jrJ13Q?lA3D^)rLNInsJoRf$<AU>f7omChi8W~^fZl_3nO`+^d3l-cs%*MzR9Y^?Yh`e+!!uuU2+_*r3kflxknKLAFaur@8A?D_vj-fKcRK^`Vc0fdEA6mb&c|&*)x6Q;@9A{!%Dk=H2Sd@3m2GjNlTjBm;BbRj4kKV38shvN#(%yoLC2JaH&|b7{>uQNS;HK0$y%9&2)aM;aHPimzHkNtd0H{Zk4`MfuoapMecMi&4tL4V&nZWbUmHZzvKBQ7Kj}w%$wbad1L6~fpJ<WA@JfmaGk3-L6Pignw@kDjq1<phSzTz{<s=0j1X>tgd0$rtuVWwaNg%!BR%d~S80>JpG}>y@RG12uj?*pI2O>XU3U7MYXib!C5O;tx)KE_StN&XSE43G3$sMyLvt3(qNkv1#Lzw;=b+Ov1`<0i94d+|V~$4nSO)q)Y@JvaTqfu1cN~xCL1qS#Kah80sBaQK)sBi*E2Eidftp~WowplKQVKw*DAf;eF)GW&sC+^0^a{y(Pt4wMfc9SA4%_ddy{aq6=gN3R_LBeYjR!lje!i(H6y?26yOnlb>HT>x;GB^+^xmZe;t=n8%)r$QzR*2c)q2{(oV=WMx|TgFI$+iGmU6;>sR=pnKRfqZK#4D46PUrioCVVLg_;#)?N(aY<>Yv9V4jAp_mjlPvgv?FrK$+vq}Jbx71>f0=sKC?N>uW(-H{3VvF6Iv+<sFMtt<S^72lBWgi}~0wbw{I)$}JSW}PGllM~@5a}4RvPOxVL;tgF)>hcvtjj~q)_aJU`+A_%Yc{}GL+_*|1e_W_Mu0Z6$xw_>XWKG8ZyOgYQ%v$qD>XUE}A#r{eZ5wkN>DcJF$8|ckR6VT&0DTRo?4oWNWf2UFWyq*4RI?I(YhxIVMs^?y)iHUwyzZCqr^ju_H$N0qv+n}gmreheSA<<cvUNdzx4sI-lPzjlg!06wHy>8!xe$DZ#dlk-P%=lRP?;9UO_DM0tNW^6;PI%uJ{#&AV+Uxi3mYWJ<Y2qZY7F<`VvHy)QoN9oc$m?bgv<Sm%cnH&AC())J0c!<&CgN`8QcFlhxQVXNNVw6<w=S&t`64grxg~#rPTU}8mHamK(AUNYb;ZAjws<7ad%M&1V&%sy!Jf`2W2MLf7R`?B=(Wm=7VXqy%VUOnw3;rM8{PX(=^lgfV_o%vLL4lK#|cdLPge=IUCDJvoyL1v)vq-e&L6g0f(KetB)r`!V6x3WEe7WL(mohNK+k^p`MP-wo)4Ra5~^3C7gkhg6#)9MEq8JrRdnK$v#D!#A-*t%UwH--N2RO5Zv!V{y46XnH$@n`8GPIx&}JKYgf#fp2PLv@h2J%+B`FlU>52aKQy|#gL*sz$(^2E;5;We8~<{D9%noZRKpgg>N@PHLirt{Fe&+7&!r1M!LLeADyOWKl;!l+O3S%85UX^rbyXN;u0-@N=+uWC`-L4at0;3eT^Jo%0VId)b9ha_;3>W;l_Uv_>>gTS8BjYu>!Mh*$>2lZC;PnLtaC5=cG2YU4_)9kHVF@f;0?6?4*gqJzG&;X9LY!1s<1#$53&lmSC{5nUuO?GRZ#8iT#*}y^k5iN_yiJhixx9vV1C1xM5-)Vc)4F^#LVnMQ`V;1ropig2gnM(dMm(}<hWp_S97D^!qhDF$YdC-9O}9kW92Us2fJid$a;Z9xT)a05wJ+$6Y%SjV7X#hy{&qqC0KKZ6__^U9(sg<4+}p?1BxJu4=K9gBe1eh5t@azbSPP2yDu5#;B1naOrfAJXkpHqo3Qr^Rc%Kxw7-8}ZP0<>q5LC!6~r=Xo~f039N2oSkYkljVSS@0UCF2aR|f_GtGffXgX#jS|AVe?2?MM3?RmkTKC=c(R8q<pIeh*ZREm+3HM3{m{3vUBrpgpQvJ4h02ylX?v9Yh4TeD_wpPjVyzF_WyYM~_6_R>4*My)+E@>I1p^IQ@~XgcxIc>&)?Y{-0$2@8lyYaA9I58iLljxcU&HlQLRB+D#GG6;d5XB)^ix`Sn#0wbAjZ}O#uW%Ea+*(~k<7Z=p(^Y(&5V12%u)~zsFwTO%`x^##sT3tR?yA&GQ_x!3KT9g)dV^yYfMa=Gg&QIGVE^k~6mpposK)z;+%`CSEJ46{$yz-i2%lK&`w;jfgj}r13uybXcOkE#2iI&fH!Q`mJL!&Icukd`Hf(LgC8kZU9bNMa0TW*2Rq9JRVC0u>kJLbsM#vvimH;TRXhVA^Tr3*p=hU=75^?VUW(zC((#bkw5FF>?9834vlMXk=_^_eKh#so>T*R4bTu;>6*UIZ*I;_;<q#=rSRF&J2bjYuN?+*~Muj6?81#(`gR0q(jDjZ<3|gZeu+!49*JJrA1`Y4>zI5BaNKmrH3|HUHpR=_}TS;26ayfax}|qvLvo_pG#c;i7L710R&6xu+j$)WhiMH1Z=kw8~94>9afR^d20_6r63I<b>5mGhEIg3+v$JtiLSqb6>>&gb-y75iF@6tqLg6?y!>T3wKC<9|e*it}|%fIDejRQb~Q~JAkkF7JkKZ#y@M6Y$hs{x$*))%vGSKky!`@gx4k##acNNj1&HZ^WoGg23~^nkrT@VfG)X^hAVOrp^j^A*?nP`53)df=V_Qoa-B}=qaX<IL#^;*Yfr85MpZ>%OZ-_k(ehpf8}c$6@Q-pddlPa-9~dwl7Qp_~Xpq)|AfEyA?sZu?CRLivQvLAWa^B{!OS<DM>?DJzXP&^~dKuE|zBzEr{VBD0erX2{Op_dB9xve-v_0J{LS;(u{9?NbE}Y=2Ll1;^LzQ62Nkcfx5c*O}+#9}J%~iM0RVm|ga0aPsruHsZdAq9Pro=#8hOeY?HNy=p_81Pj0a+aGBZVeSQWZI6P(`&8J%GS4uYn*LH`|z|q%K>dNtUjC8;Bo**sKZsdAw4Wwyg!nJ)AAm+<dU`0?_EYnPp8CipT1wEe?j5@Es+gFc{*yt0<H@OG^&!8zU2~7_t2CHxL{1pxcGLT=;ys6_=N=z+&4~2wKpCN+?r`Ae{;W;(wCWBwXM=mv~gRG)31mD{aqEQ)7mS$WxcYMdqOSv4!(j4TnU^sHi^X^D)1wabJm=IM{DtzXZH-i<p!MvlhTr6%A!wNm}LLZO7W~`Z6irm;66}R8X5=omcVBahO4r%4v1T6n4^ocY`vN0vvl=@1~q6=JG-R@T^7VPp*e&oEH9lx(SpOI;zm_95|O&Ra$Njl2(NOF&!|aCIqHLu<t_uXTfKD6k9p}Mw@N&q_88eEpkTuvX&0KlX>Be#qL68=`pj3;Ju(y?nv&cQXx)@Z6d#yfAe?Zr&JXxH3>hc#2DF9kvCNp;CLFckgt!}-4M4Dg^X_g*N~uIVpx0dJA5^ulrOYUu}X>Gdn$p5s?;6Ps9fAv0+Txg`)X?!h=wa`L5N&JuSqEmm?XtD6bS&SwF`N#0trcQTXAj7f_Ci+)&tVDV2X=>&EDBi`)z1LPLIp`#vu~X+kR^~S*7UXi>qJwmLWl@izTaJhJY;ZvfgQIYeB<07PAo;+Q@m*{0Rw9AAQ+1x2oKmHM4wH*BXwJSAK1|{sp~khCn+n+-zXiKdH*}ogp3ec+wSDUx&-f!~_Fbstx2BVDJQhyjhjifI^yniuU2O2Hgi<+EHkBN17TX(RUf5M><-3^2H=K6nWZ>43X)&ORaNsaZ2f1<uGum4;7L#0xTHyDT8l3AP7<B_rNWgtf4eKujI=h+&%?lHHjt#PbJGgI<XOG)#<2k?EdN$nMBSwSbKe>K|n@+;0)`Dup!KWP2L^}ORPS&%7nlrn@_yCt+#H^9UIVrU-D3svqvnRyjJ=Ob+!yIi%)m4S3hchDD9nP`!<B!d86Nj6Z@)rJ?xd!X#zlmuZxZ8CPmdn!uw6!kxiv2@Bs?`*ueGj0<6~QkgINNGaQ_E!%F82fqK+4I3UnmRxO*({0kA2(76Lji~(JLR)&Jx7(N3_St-Hqqp-<n)sGQ&?4%kUp^7#dE*+oleF-VQ8Uk>32?xXI*Vuwx&FMO3WoIQefuFzm?=pI1PDTUT*eoOpf)4Exkz+?#zJdi3U=W&OALXH<r<l8^)8vMz_io0<?Rxa((AgLK4Aa*`0(D9Fl~U(%UJp8m<Y@#Q%fryUO+G~|GQe4YdSbM167wlI3Z-`V$>p(cqKzFd{geJm84zlYuIfD!CSW)#ABoHcnh2_(K48rkTCRy#NN1qJAS1u&Gn`06kKNz?$BwS?n)~{%GT5siALwT1Ve|ptDJBox_`Y5X?U|A$$Fri~2=r7$zC8;Tm;S3^(ecP_B7+`IH&Doyevpv2TkxK>#*Xdrk>Gec4%J$c4#wIEi_VhSALx16$LQ-`?mr1{WwAs$mJdAx$bi*{D^mo_k<7NZ-TpeC6i?syoM0hZmL$XvaJ$utA$%{s*2urg$gF-GR<M!7p#xnt<=hA$L=cR24YPPSgmpQ3vS4bg<lH{=oLhepz-5~{OlQrrLB8k?4W8U;qH19D|5c|G*9Ow_ZH1@|;(uuIvxtZa<te`(EOirrGRifbCux`y(h4k|Ax7F=e#KjjJ+2@j4eCMUag^yDtzJ<~onjy;5%x5h0o-<2XiL`uiAmbqRk{7YTNMK2R#hfMEEv)=RY+=OuJ!jwPzvG%+5$>a-#q&ah0ei2dmwLf?Pu`J)KV6@wRaRT)_HSx+)y}Web^x;T;86r+VR3<W=#w}$j3dvW`n4Y{7PX53^5(#N8o(|XQx;<PdVW~Q}T~4`U5U~bXH8lz;s3_&4Q^rH($IUD}vy{DRLabmZ0MFu~QrvEX17eQhYM3o!N2}XV9+Eg&1dB13PX4&S^3^rM0CQAVXAU6=D<<pd*CtyM!u}RGry@b(&>T*2pEph-p6XqInOrHz{Tua4Sg>XIjcPIX#<4M8^msQ*4I$u5jIF?nw5du^ni5FCq$!#$PYH;wN4PzmP@TYu`e{&B&9FD=6>)nc_*cNX)3cO6FyRyAvT61+<Bg_;_U$oGNE$rV-z38vz1obRTjIXn;`Zad+rNz0KiXIyk{*8Bo_reh>;9U|cVjNz|5qF+yUG+mHPaG`luBo3(fI5`k^0k@QYM-TJ)9*eq-qeZ?UvxrL5mE$OtUnWVxN5(teV4StifvocbltGGqwS43Jg1HF$V3czhpc<3S@k~%FS904sHce$Xrc5*8xKRqxtGfnfKdGiq``Bv>I!%z023@<gnO(ZhdQSCKtbueDl#g+<ZU9yZUMjd>Ju(Q#T$p1tI@Utx1D01jWP$rDaen!P2Nl`sY_)2q`5$O$OcMcykOhX}<DB-suOe@$GPfA_U&4#VZ%PPtD?W#i3kHhWlT$1rxV$In|ex@L4X(O8{gs09x`AOlC1gyWigGJq-IFi0)s)!`2I2<09V+_g?_zp;fHINsnS1}g_FSkOB1Tj*Wc^~$~D&8s@<L!8&)cPlBY!L$D2511cN^Ug~>#P5~eW*Y=^8~(RRREQBn2l0?9nqyK1!vX=Dco2^w%Fyy7T0ROAYVx@Un`PzO@}}HxD9BH-<1t$oJ+;s*WDw$W~_Rt@JA(q!uC)qk2Lf&pQR?YXZ6FjOTm(oJ<xIkFBB^G*sK?i7gx6hqn%P7ZVihSq7c4hknyO%07L;cMpXdCAEQgWbe&4i5O~q1lSVouu+T##t3Ui!&OtKg3v~98P?}<D7Fy^txk5m?Ti6mou)G`2L|)kCO{66>g0i>+hbc=JS|plRbshmY2L|U#tP%V0#Z6V}{u(8vKqb}eAtfnHSw`JRv!JU_N%C6@=QyPyNfqTnmcFROGpec_rR81-zDJ^;j$OM8d|Cned&CtvAaT?I0F0hGR)>TmLJEWMK!fO`fo5R6(&O`{i+w0QBQqPRtZ%QEQl^wrinMYQ*}g$m2S9ZNCO!c(0c8PBS+f}47!M;_oX^8j=An3a^TxG%Ig5GASZ-|G&})P7eulFy9c7{FR2dA!ul?p7+`TT>8$jeeKUC<u98U7;ZZmca#)X>fRUYdzF6@Qwo~U^mW)pPLR~uuRqrAPb`#Gamb9$I<3nx(8t-A||qIf9gFh7QKAZIZkhT|ITh23#;p?hb)E{sXO*3OLC&F-&L&dsn6@C_>zDh~zgK@JDzYgU8dC}e8DWD)W{1F7L#cTd@a0+n*BaJOA!e6`q1rmER&w_^)CzHw}YgR(qXe6z2L+xj_&Gye{wW=L)ox7ReSLWhuj@*wM`sv<CoL?=0~>N}_m#^>f|Oe4QD*uV!fj~j~_cG!%)RyrEJqxQFb`PTVnlW9?%Gv5(nHURV3MtS@8usk>!O$Nf4v9Iku@8t$P1{wemkS>*lDxX@IE>s|FkXtil?AyK;;@AYlShh~<bT~nN-L?#6fJ_sKE8spuGFn0=?~5Jlr9<)zR<D&#dHZok%~ScGzPsnpeHprS->1=iXN(%X8+@KDI>@?GZ)Da>^(Ubb^QR1%*>A2ghuIyYU4}QB{Q8NQ^uBvzb*!r(>8aY|$7z?nDRkBp<Ive%7#!=P)Z=SfVplgU$KZTsJ-+92eeP7>yw)5|26FGjYIQtrHsTt#!uH5!X6y4c8;s2}%={*Mzx=8$_GY8E2VLVde=P?XiJT)jz2?G%dX2>7&NhE{<i0qy@9V#13|sdEy>aV4l8IBux*7Jz@QGq3`M(O^DsM*H2$PRr>%Us=>=<g>#x~mT8am_Hymfl<G5lxSZb9#i8~+#>-|Rug)oT@^xGH4r;{+7T5$WP83!nz7D5z8$a(NU~JfBbk03A+vC?Ubm{q9b?traO+g*UkWtaSUWq$E9bE<0_@HH`b+k0MoA9A2;pF}Wb|Z~xYGx2_OWB7lR5$MC^`q2r@9#^}7cZgn4XqqABiuswB;UGuxpkpjdt07Z)rB}&4U`^^a7#~W|Ec8Ipk-<NgbTEM&L?$bHrgoL^FeXDOXm;wl<{q|Ra1(c{-izyFPz&Qrt0Z5er0(-!&2bArrGc=gM)UzMIj1a;La}R8l<*JJ`J%25>WYlOh5?v5JDA6La%)&+>4s-;PBFz_%^iC~|%Fw+Wb7)<nMG_HN(!^?ER2333VrptxMxy>6i7XKjqnx`c(KY&*L@9Df?&)RZB40!%??MH4r372PWR2NMeWOGo^`>;Dj}F^zT3MaO)~Y<M(*aGOMgU}a^%#j_dL87hklfhV2o^$mQC#~lr+bl**QH~ca>{GMCLoDK!!=#f<US;qe%d5Wqz$J*wO8FJ|1FuN3ldBR3`_zDBslP3YOpaNO-cZWaBXM+BO;Q-G$aSjJ*$UN>K~J#Yp)Xm98bjbo5$A9ImhkyTG-$w`?efMI%Y9auTfIOA>x1*=glvak8hkHAfZsEG`YH`7_e=y-C;N~gmLJsojS;tsMKIAWKq(B95s0|*kWO@TpVO*Oo*QLl&7q0YBY+kSuWWoY;&j-$Of0xC4m^#CI({J!9EnjFb<D}ktn{+dnxU@G$_gCXF~%-`fPM`LuzD5Bikq2XZqM+OcH^JE>Q=A{<yF1QYSrmyX^nk?j+MMe_FlJ@xc;oEPk%@C4rvXK+XK^qP7*AE_YLo6}CQYYj$tYTYqZ9u2><8VcQ5J<x>eIi>}X`zdPmAAJ*?&tWZsH>j9xc_YM04k8-TEcKbam1_TM?KmZ^b5s4!*iA<h`aUlBv-OI(+BG&`x!yt(e-Oe>Jkp{P+%Ysv!qlQDj$}Dnc?}s~T%F-u>RZ#H)8fCbLMy7~pt3n=F<WNr<e=J$l0Oc}@Fxm;f`Km-4r>-WMljx@<PR~sd4TS6}6zy1g3c4t=71yDLy`C3oRWXyuMu}vBY)Z9E2B#9&G`L`4G(rp8rhZHI+gVV4j#3IqLN9z^xHUB%t0FylGsyY3XH7}QcO{C+NS9u>nnJRIbgEtC4C}petbj)4zmi)a(nxw@>`x5><h`Ip<a|tZ4ZRVCRJSd}BL>9>uy$evT&9jE;?8?d@^P}8KTH%Mv*;Rjvs1K|*J0U~Cu1&^G%@5rlo5jjV1*1@$n3|$FFNCzwffDq$zVvi`(juA3IUtfD|Y4gtKe$Y`%xQGhBib?A0p6)D)4Y&)EneJ%{tI%hBTFaEIMKoR^+|-idPOOR@x?ON(@B{{5F@+r5tgRi+56|tgTWZQv<k`_kIlf_`^*Gjewj6Fku_ILg^5Cl|N_YBOn5!A^=EZ0slEG^Cno0SU^dArRRhJqf<1lOQ(zjCPD+{p$HP>++|SYq8H8DVVybAn~MIPn)#gJVXT_(J%4{r4@ZuSlh7Oj2}^4uRbUNvI)oJ>yM6%D%OeUUaG%4}Y&mJLtn}V<pFBF$N-uS#`}tWswVF)ameoy%@&lKzhQp6wc%GwwqU*Rmi|YKp58xscO~>Iu<X!gfkp;iElIY(s`0<Y-KLnE8dsj<#7nIB}N)Hn}?s`_SIymgQDP~%9v$7OHHsUBAyP9tIwcN4`1Nc8fqoVv&8bE|7g|hmNl-r%PzE30=k$t{Jb$+M_1D~LXb$T<=Z20X!)AIIL8c7QOmiCeYVK{$1#Oo&2SmOcxGPO1FfFN;*m>EIjA0pIc<hR>HJ+0^D^_akA)%t9BSD=*a=_+IHNm#kkhh`}PCrxWodl8;yixFv0kKv=-PBr*6Z=O+Z{=p4VRi8ZwDRJTfav?`dtG5RxYcG2(WMI<aU(D?~uQqGRnm_r<A?4$Z<rX|ap$AKT`=zG)$k#pTLU*ixG)T|-0$JgY1Nn|xM=PCW53IRqCqxhiC!k16ynMl0S&rVZiiMf`RM^iTTa`OY!fwDV7a=O1!~j^xGv`nakJ9b2@_*_3Q3BKIv6RCPlb0jP(yKgydBt67<e1iyhK|+PWeIf~+Idh9h{Z*$4?ErvkcHe8mzH(`KmcaEF}Rqf7l@nWq$+H{x6??es6n0|KX1DX!9qhT7yn+fQ@`>6s_l!P$_@2&)^~KrRnl__dYC!rydKq|F;k3-qy<Y=YU&43%W?eo&x)eK__xE!?wF6+gsXb_0qwBiyYqpl_G((*`9ON>eYC*4p10qh=X<p>pjW!`lXFr-N6I=-F_fBLG?xO%H@2&NRv*iU?ugY^_c~aEKlRB7X?p?Thrpeoj6oYjHop$~Q$P;##fT!kGiNwte`GzT7KHw)4a>KfkRm})YN8Xe8M=$#a`7oUIC{{l{K{~&h$L-%JgfY&USkpTrJ{&FeAD=-mO9eGK(>&T-oG!scVyr$oAv4hC!+pU4cWVH`D-QD6#`1UNMJ>amKXa_B7^bLh`0jeNcsI@rRPnl(>q)xC(@yUF?yi=VI=Jav+|a-VH=AskQj}RO|U0(JdV}r&sTBZ(x7Bef*?;vq0k!C1p<r?Gljq+dx*-d@6^hr<jw-`Wcm@MD2MWGbg|=AqR?1eD{(E4!iT%-VSZ6hadgwAZ|F5Ug<I@%r8`uqij2R9eFJi+LN4k(S2zcAA^0^NHKA`6QPzS2vzj$E1Mn0n(<+hr?SD$W>pllBST*xUiUmZCt=mj-djS7K8?$nnT*RKT%ODf=r@jL$rU79W9Ce(5-4l8_Q5ujn`#AsQVhb>cqDw`|7%1Ni{ykAK>AHO50JfyTfeVd9Z1rsRvg~>ldHGAhT$&W$Axt&b;BkLCU=zpX1(K85tldfEcql}$CosI8+lF6|_#ge{Ek)KmlRH0b1+~byMf>vK(t`*xtPQmOr?Gm3p7!X=YwODYNr*8gF4G``mXdB<466)=WnOq%?@?DQ+g&L3>|Bf5@0h6n&4Hp3>BCpDn3@x#mI_AR5V;LTb=lZ56|Z9Bm|<Zia|LOf3^KzgGRQ@8NSS+J7}M|eb{Kcq^Fgx|{0r2|5tIeq{e*OtBwWaz_&D*STjEK=u}r$o+Rgf7Mo$$xjwW&Lz>7T~`-;NQ`G)xWb@p4Vc^xDhy7jgdlAC)lP%}w2*fk3OQ9$u$zwboe>9b{&Rzr~NTFR44Lh>o)P1woEP48Hb6b`_J@gsoG)QJ-FDQM4u4B^JBr*tc5fe2WZY<WC=Ly;7tOM=HTzp<w&F?hvKa+WxX=zOXZ^Z1)Gte$|l+Sy5BhQjV*QRJ~AYPnfEa0(YwH|E!{i$=3&6nCH!2H*04D;9iW_{zxj3W-nvPKzahe)fWgIF>aEy8x*v^c;KQ`ALG04w6+U#^x@@(ZXd{@htWh4)Leqovcuizz4WH>fyvTW?wLy?6koki?foZU)w44{T9$lu}-jwgBV(@fdCs<at`;kZ+*a@M1_CA<`x`pDsagke_8ck<xh$&#hKWxwgUZmBMIugY0|#KgpgQK$QzRKXOF$!jRn++zq?Bu%{$!OICRL>*1XwZypGRJXDa?j2=UQ;R1&>A8ek{E5guRF{t)9rr=Y3-P>Cn>RweYR9OE7TMI<2uSN_V-3=!flf-<{BGv6bt%goiOJ{NlK0fJ`@pipr`3yob~Rz5Z~Qh42!Ors{Ax&s9@5V0AQv?}R+C)2W)N&UF+X#o=fxIP=RN}3gqfkYL}tj0|QO{D3Aku3hGvKmS{x-uOX*&WYu#5zEQI+7h~I!z_pRmoR^v8z%HZPrz(Rj4Ihl?qjMbX5`ot9Y|m#l8(mu}V}dj1Q}ZH?gWqfKj!${=@-}1=U{TDze%yXXp{ku+R6CWu-P?r#ZDMN<LpG+7M3Hv$+|vcw~Rah@JLQ9v8fqhD*79F<QS@nf|ww6w7NV!_i?BKni_3foN1#L@t+fF2&{cuRx;|$@7@z%XF4J{3d1h<W6cFTBJ+&7LnKsSSrjwU05~Im`A!wS|rJpiJE3E(VB_5Yz&1BD=$~&LeXJxMx)(4u%QYHpb3nmRgdt{xD4TpZtrkxudJEalEQmR<{BAaoZYI$ZolW%rtAdy!8&~K350^m9S!9M@;YlyIUvia=%C<Ftl<t3O4G?B`#L(RMBzm!(a-h94!4^c%MtnS=GJrC%W0XL5WKO3o3w@}b#KZOhE@kZDO|541LB0Mo_K5CKh%Wd?`;$hz?7)rq1go$C0}xVH!84e{Rze&UK{+N-QTO#XuCMR^6ulL-QPW6L%|4Dn<?M~s82DL(ALE|o?gi^Gy!MB9_pq_SXDc7*pk>F>Xo4j>N4ic=$w|pWmMzqNS@7sa^<}-?ApcF*HM94fFsG)7kx15K_LL|Ie1?}5S5bCz`HIXT#L92gP!7pE)di0X(Co~u}-zD8we&&n<JC*(a{oz-SZKeH9~@DeGdY-wfJu$arbByh?WocTr7YWprcCCn@~XcLhP}FeHcqnU>nSy3#bQ5`3Q1_-W%!fw$862f>K<Tc3%iQeJW|n)mn|i1~AzP%r1`Tu+-1{w<aH(rZ0BK<V#L*CXAmo6rkWDl{Dy^56$mOstS=5MKX_n>$=CC%wsC8->c8eS}L29{vhtV#5=YO?K>t$E%4|RCXNRzQ}RH>P)<X}BPluk4SFZS4LP&K_BGOQI#Zm|ZkLP}B(ItwJU;!tH@XrhPhOdA3I94nFH+`7{`7C0nePNe!D=U%TDL=4_DK`^+kPs5iYjb$tBw%7WY;5HMe#YaZWO5&LrcP0OJ<-_?K_WVfk%X&d;Eu##C`7cJl2}{=)>6KE`&dT;f2duTqVnViPyKpm`m3^7aO?~hV(MC?z<+D#jAuZ_-6GSG=2EwSv022%Xa!woqJ>&(VYt51#${mE}z(k4V<*7;=^0;oE%pem}L={1wLYBG$1Dwk30h8=5PvBfnCc;iRC^*DWms}g$4FNDSU9=@Yy6$&^4Z+Y*-gTIiLuJ6P`j@>HfCl?ZZ&0_5_GDQ%cEf;)Gk+0T~BvI{p58r%blDD3k`U_+t71dhs03Yq<4+z_}FoM|o+(a{n;kJ=lRT+gjHYYqI>SD0q+E7lKlo6&m<SAn!Z+;n`G_BuIaB>BaCN$-EO^zRk)63fF5h@k$UN)q5GW6x#?*#0b5R<)*XD`jE(Iuk%1ATSpR@5u~4hl^(|c_B;sEpJ>0;NCV~X@}kuT&~u1A?imt9mDL4ze=Kr8<s)n<9$g@P<{wK2u>FX_5_6QEPO8`~q;d8<ruqqe&27wEy@Vu4*mL3smyN|fcIrq?xe<BZyFcP>YQ~to{y(Nq1U}-}h(e-kP^Qzq*S?%!7Cbd`{s7Qp43tEcL>Q|Jf}%&1ASzd|^CD?*Mm<9!ErCokZ@BYT+RH%2MpHPN8kEyygg}FZ)m_mHQ_`TUYv3zNB}k8Z_->ZnbgI8ZtRi&L=A=v#bTRVTM@t0Bxu&rCk$E;gaW-8uaKro_#GJYq^QGgjTP7_9>QR7#4*fk43ZmBsLWXf8tNmD&1gHXk6IME3C<tK$vK_!wmQ5<<2Z=&T*a7~RY*NPu!76G`cX>E_tqOJ2Dkbw+oa9z4)W$OuW5guUXaERoC_|Ur#QnSFSA-UFWMr|^F^XPj*f!ma2^^1;%BY%GbYko_5uSP_T;G6$Rn5a7+@2-W1*jGD`e*?Z#r*%0$*RMn?I<|l1A(a|yI{G-1F|A~y6Bt^-fK>%;6hSp&KS&kj-M_2O#B&Sn2CZ6gqiZVRs@mmDHnM&vEo(KIN@Nmp^8s}xD4qaHc&+QY%;iqtrOty^%=jM-ui)SRK|#WL9%{*1>~nuI}LOS;7xbtWX8%Q$YBoGFTKUNl<?kR>{$tgUX>-2*ah$+?-{vfFzWw?Eav=1S^Qw{UFwWdwPNO24;%zB?_4Wc2R%HZshWte&Al*WNxp?LgyzsClSbi6^pGw*LMi3I`wvHiT5yqXGWG|x6s*tcfp|h2`ar9`?GZ^Z4r}F`R6`acb8=9IQPw%6v@S-an-ZlFmFlnOK;0xT57(RZFgPRzal5R>gfKuQ2G?(0C|z<uEo($p0>T|&0K#oY^F2tWbJAg(Fb72>HQS4`X!Zh?s0tT#D0b{Z1z9^y;A=aaA$=K+B2V?>h&jLnQD8gCULM}yN*r|7H;F9JRabr63Knl=Q^?{^$=4B)o#ibBc!HWJi*li!ssVU~WRs;rrCtTRoU}D(r)2f+DQX2{np^ao2##)i<Vld*W*~gnG0tmqBveQaWeQ^d<S>5~r{Ng^*uQEb)!)SR9X<~KS-sz*xUYW~3YGN)Mu2`67pq@;U@`6r;$~JNioyoWustk(YU8M=e6G#`vxS&V*lGl~Qi@2~G2VZ2ZZzIe*pM#A#gI*0V;H!E;*_GsO#)0^>4HU8Iw!eKbcv=jC>ezW0I)$K7=7+cJ8aNOeF%w@<#Z+k8z~RPM<5;b<Z>GHI&imy&q1l$2mSvIh(h5{vm;;Gb1J7bc}jVcWEJ3LA)o<~xZ23(!v8j-Q$K47sl`4Spe+f)N)mt&d_4Ba0igrxBElWL6CNiEM<)_Z4Gt+UpcT8>HoV0fe$9|WKR=+2<v(J9Wt#DQN>P~@i{OB6!)y5z8whjX{(J)BO)`XPI#<X=(5K}Hv`CeMf?tUi7+mbk*CBar#7V1SaH=g0{aMwh^ULDsFsH0u=tPLcgqTjqqvX(fM>3hl<er0i2SRKow&b(?m78Sn_cFehfUQ@e5#V9vwo|oXQT@5XrW(Titvk}xOg>#lIB{7ZIb<<``_)(A>OhMORaPPh(VrR<euAN(FeD;E4hRZnmcgL88!W_dbUL^2E@Y+892#p?9a2H|Bf&vIzdw4)z5Mu^BoB&CQYmBWrZ@A!?4<DKNhDHl-2rRx&ozXeg9}ua5tDMXb|!B}k3$2Tr^{xjw`K<n{`(bpzK&BMh-!Qvf?xRo8xY~EJPiWmejHf8xEY9aP$X=13t9nd3IrFgUe@H;`F3D0gg+(V<kw|@3IP#v7tK)RhSD2ndVUk#60_6%fD|U`*K32%``ISHX)GoKZVKXsi@Y-q3Fwb$$Q8KV_ULrTa*q0Xv3Qg2by!@$5%mneui6)4kPe#j6@$+|JU^*ADzL5zNfOLXxvmu+91z$`apeX~6f&&hW`f`BpgUF<B<DCZSHP+3fx>{U2~)99x>=?yeyKFb=OTpZjXFwQ!)>*JLkO}i53GU@M7}vLm^sfrFg$9*c)IoQU6&O%a1#0UlJm3-NW18Zc5@n{(-fellfTshqAG%cPOaTv)!Jv`>+Z1xQdmF)aj1q+EXx4OxjepOMS(g!-#qs4USPz3FC0*MfIo-xqgb0_1{sMGU>{A@+l!a=8XO(937eD8<1{tQHOS#GJKSZYeq)Cd>4F>DF4wN=ik-+BjQ6ks|5-YRw4MN8(P9k|gS2GCW;Ad(MWk@3G-<H!0Q+4_B<?7xD(x&c{Apdu3S9sVC@f@zm+llyzHwV-KU}N~E+Ku$+x&x}FB+P{=%M=TdpNy2s8_8{yA?Y}^5YE>!hKBc-AlUO%kr7VyZu|H=<VyI!5jTpoLcZHb~B1o35cU1uu#J=RY<GseO;+7DYJfkP7Q2a<7~q~gT@etbA`N(_R{LG;|=s|;^XJt)FL0Er}Dzcf~EC67^lP-1&B^&ImO3bOK>OrW>7S&xT#l>fw1Sa@HL~mri<uA`X`A=AV`z%(E3=%1~}9V8e9G}1-bHA_u2{DkN*!HlJ!Hk2dbF73-TvUoG>=g21&tsGe;aEC|vo{m#Bh<@tTuIe}f(=+@G!sdI${|{?Hp=mvmqZ2(v>yv#YTCx&)rUbSnzPUtTN=^B=qc;n0-}1I7q1E>4X^&i#(Tx-!SBj6mI7J$-1P*RX3{pWHt=zxZALLb2@KB%KMeH76cI9g7b+NEmgMkAB+HLU2<_^z8T3q%3nX>wk&1Y68G5m;{Ri?FucQ$=LHSHg3n2*2fOd<3tgwRU^gb$c5J1Sx&&mN#6MZ^*Rx4*s>2Yc>SG2W}QXP`lXD6>aNaAfKbP56UzB|CGR7n3RvJ{cEz|r4)DCqH9jhj5CHUja8XTDA!H;)3T~{0s~S8sY2zKOeTw1;6lUCXTWIJg$OMhob1I-v1kU^BCLOi|SA`fi#w5cKTGbMalDf(Q>T#S%b|{)=OG(6Q2E(cO?1+S}Qw|tZ);9|tUodcTh0!zvg<qTpz7b1vQl-PmuXY`S$$TB{p~f2<loUI5?&^tmb{{f#u;9S=ts~vu=*!>f4<g}yu);@)V;!4i*)PGC`g=Xwncn1{y40SHzm9xmLdS`y*PiKaZX3ta9~C5Q@L<G)^nJV>1UDsL+Z^>nJ9u@{8MhhmPNXyLkbtY^DxBN4!!4kxLKXoM%p>mlSgOiwr2X=>F8TfEjLG{;FS1`dk=$QRm`S#o)cc*22+Zw%O<Ykj(rfpYvL@@?0aTIXWz<$#0``Nji>@3^e$bq@>8WfUN^4@N%tV|QL6e4bGSD`5AAAvzn6L1^f^84qXnuTf)=BD3ZvpsFRd30+_3V9ERQo1LlFh#PbMidX1Tj5eGgu(GAwvX<Cq6|J`pwbR_Oj|#c2{RwBv*5Pnzo|fB$U|S7B&c;Q^|`owkUhAp_vBpr(X{D6?Y2C;ngO9d<zD1IP9E`4!IWWE_dh;R@k~%y6FM|r&EKfu5r(9BY%EJzblgtLdtZyRiM)?=QqMc=a`cUw9(vj$b5|-5^y%Z<_&u>P7u`5%^8jDIa`>N30~($>On8u()eH}h^~4-UQj4EeQem!gR)<SN^i8AxAPcWzrZ&gY}xTgMH8gUGO24q6So^%iLs!<1+xP;CG|O66l;gnm9S{g>^l$d#<_fRyzL6*>A#vn;3Ir&vg2v<Nj&gJLjV^E+B*JX{$721gTZuvZO2~2H(a0kmdjXW=eW;knCjs|Q=?R$+I%uOr)2x^@z6p8b|}aPh7N8uD&((AD1{aa{3Y^~vESzx;Dx`b^Nb{zNDq`Tp_~~x_4oJ93f6iv&Im}f?662g#!{A#c7y(P+*MP^Gq`Ruj<pIYnW;7*SrCy7y$CfX&_2YYrBUBpW3r_!bR2}vdej8Qv3D5kg~v;^I_h19rLN=$0>;Q(;bd17NgusSt5*_3<3b8*me;<V4c^jURL%M;zf}1;#Qhvck!p0QfL~dv(g41DHCQ)OH7)Sh`Pf{CU4`cJ+=<WS>T=Bb>qqeJ+GO@`+4rR%U#oqN<yXYjWN#aXRifD&AJf~kI~ZtHwwLE^v_z@caI#b#;L|Wj{XoC8T=6$dHcBAhO>~1>Q3_PBvAnFvtUVDb_ylPfQN9zL1AX_lV%z=jE(_7xNnP`I(R^k&0be!uh@INvN<~^wm?(oZT)1c2=FDQemn1PDi3Qc^8HZ&LUXBDjhPI37jnBlS{D{q*KGKCa%M6Ap3jdOA`*jWjus@F&t>3H^S2Pc63sNeCBtW|u)%1Ay@JiKO^i!(Nq+7@3W${FZ<->;k1XOXiL$|{z!=F?l;AQ&edrIiu{yK(ug-rtL!HDGO-H4deOyae`cIf#My8d$fbg#vwoTl@tZO->$J{MdtV1VtAV+B~8L&4hMOhkPM#)Oh$vZ`hJ0erpX>9qJ9=rj*q^D={=(|HuKC)(^x&}j{skQ^;FfXibVVd<f#y0033OacRGbYmn21$R+Yy9t>oxj~!2Q~bJNETOE^&-1!^8OJUvhoR}yk*ksnqtj5#@ST`sh(S74&?xY<3{{ISHugE<ry8SiYvfUHclTdLJ$S$ab<7o->@Fgian=8-k=XT;2~F7J*N5g`k&93jqryu+2Z5KVZ`0J`M(LXnW$D?4`AgN!Ov?>XIytZ&q9BSnFt@{^<dpwf;k+$qff+|{E(lU@vn(J90fw1i4dN-KvTWuMQK2i}R4-owri2ItD<$KLJ{<`%%mD?5jLZ?`pQ`j%HG=Qu96$Tm`X>>O$2ZlN#o7Y+HOhO;jxS~aS~1upWnD8D3UN)PL!z32kHu#ROjS1Q`~vFZ)=HHXa$)By=;}N;hCu^?Y|{MD1HC^*f$r*d*sziO={6^DSApRuGD9O7@3*$?KX-Teowo1%w-HCg-(khw>~+uo%_i$=&Y|H>VsUwnv`51})#b`K#H<u}b;%X{r4q@?n+9<nXr7py18RdZ&sf^Ebi!llxc+t~jsA%o=*YGVC7fC5(x8VBEBZKsk4Mg@adR?p%WgSTsbAtQf{*A2%aT?Tt}QhAJ3bAxpWVUGc#TyR%eNCoHfs@?AAxX_n=ZnkQs?liL2&+@O?2}Ik$15xT3tWoE&2=+Vly6#7_D%sp%^5CD2P4lbjTn=H2ow;&aL4jAD!(yOnePA=>Q>~F#}YAD#Cj$#0N8F)wwndxeR1R+X!X{DW!(1#da*0d$9}a0M*g7<Xnq4w8zk%Aj_c5d01d+P{XFGP>Y{>VOJ~4It)(lWH*766cKAem?rLRkvh<_wMQ+bJViCZ9YJarCZl4M#g0q9lf$hso|QzL>^y`45RuoCuv2xQpHQ>1^CiJ^-GdBbR<+9|JB42HPQ-7pHXQ4%=7c8uvdrH~V-UmL^Azv(V*ihWSygZpEIaU~ZLs(Rq5QG{ZGtmAGz|E(RoRpscZ$R;B#kPaY<8xyquq$0V*3wg<{&U3iaee@ml*uBR`T=G_w2fY({md1IXxp>c(C_bP2a12VK~XOCB)#ww^`d6_a3vHIl>LVF?{R{J6bk#QW@jL8I(CHmT&7)-5qMNrkz`$rWw4GV9SxVXSLcY0f_~n4#`ZK6}PUhEMfJ@%FquO@aGjAy|p>-fxBYo<fZOC9AN3!A!tv^oo3X2yl}pwY<ent^0o^f)qOb#k@9X<3b2`aBBdb?tLC@o*eirT$Wim+=0}Q&#&E@hB?<VjjRSt=l2P7c4X~a))a|nPh-j{ZLr6>Ed&A${_><CpvauSM*<)Ovh?z7orYwM{>YmvWuy_{CfRUp69&!uWo3Q#i!4m2^^f_9E7u5N%liT%XY|FwK=3*JTIfX=It}dzYGSZYn1M<TKAu^`-KxG7`6}6AQ>j7E-V_B(wsdvUIU_in6Dt4A*drJ0UyBScu1|PLU;SA&@qr#}QPl0J7z~fj<2F0F{&+3Oc<^V4#ljO?-Uy%eUWu#a(F-rGHzA}sxYrEex#}}zCF3}HZJ&+ji+L5g;p{kV4^+X{cXz}9{BPOgNI3tb)$ubSaU*y@Z!Cuh+{k$w|QfE|b3w1iZ%U`iWGbt$B@%xX>{XJn+4dP#eVHUKPGNhtNkgeTQ^tfsvRT%Pa@FRaQCu+`i5?l5$Q|&An2y2Rd2Y^o{*(NQSecA(x7gIl9N>Ua!YnfOc{}*Sjv<(*OWh-`1KdC${R$32!D|emq>JeB)6EsRUav5Ov{yliIGyGU$7eTzJ=HY+#ux^Y?fyy2PgZP0>12~dPnE+08X=P>9*kx|EF~uB!xu~iN7hGB2Qb_(%dCYJ5-x=5rdBdRfYc~%X3@ga+kUv1BkR?%6Q^+k(l!A}6_YbDZ(c<<580S$LS8Mu~zdiPD^LPm*`#YZ5%wLZf4~cC!Pr36kpa=)F$Z*O|(9@$kI}{5$ierBUE(bPQtxk8OOmsrid7civMd7es46op@geeYvE4VEp$Wz|rOTK%jZ9q8W11U1(SI!0!rsOA>cQ_z2J8sqfWB)y1-{)-V+SuoxsOQ11bWS?iIE+}~QptXfT(COTy->*7qK<q0h{qT$7Sdc%gCd7*SYuWRA4Kc$Ah(Uh(zW?ComdCUI+Q(OCJ!(XiY{UT>)(cExJ_Fme?-|9dL2CSkikoxeu4mGiJa4j-;nB$H;ib06F9JLN^QYNxGqM=T8UV1$gSAJyz?~1r0Cn)JQHltz%*KGLi+-9Hk>CiXnXVDN8ASxRZ|mTR5d79vU&|tgDx<M6($CmhhOsPGbD9&wmV#~Vx7E9--1kobGf{QytboUC$uAVldcnmMg#_<_O}_j?zgemv+U}vfJCrwNMvdt*-hC0esut+w9ub1GHj4q=d`0FvV4fIhsX(sW49kS5lm@6<T8jQP$8Uln=-!@<6|Wu3V+RF3-SbKn~R(jU%e0(vX-BoH0#pi=q-ld3?>zGMY#XT^dV-Xz`jaTg%(nxXUl=|3FH(XS=dRuAak?|KvY)-z}kA_;0HUicTQ(JCQLY$1pS;I(;Kj(UR?oI=dgTLxqJRK52dn?{co;zTVSBpx?S%EH$~urv@bQbHihM0<+Sa6b3?7gH9pv<hlzl@iB(}q%5O<-SQ+dh^!0F6q5+V*`qN`5K5+UWQix{M!i`wX`SU4m=0Qgb$sBa}esg;!r`(+DmMR)TB*z8TK6@PmMsGPWOkQX-w)l@C+4xgQIk`D1UiPbv73a!`?M=z3pL#F#NX~l|WhpO1YWpaOMArU@8g?OHH&KkLULfB@IBU+R6ay822w+swgLx?IpnezkUHISBu5iT-Ki`as0IO=GOjCpvC>S`|1klWR9F?I>gawJD-9Tb49Lp+Azy<_sxIbgEc~AW<t9sxM%%iO`JttMNxda8opju9<fuL6rVhh?^?;&yjV1=$Ph1|=z46=q;%Fl=X4E13=I;o{p_F_T!?puA0GQ#RE5l~rfPnNoidzNvKQiAf?9EnhpbVnjY=rtla=r0>dKcVSjfk5^(I`hJvXM8q)7BM$S^g1P_4$h;I=}FS-lH{PIu5Yt&dgCL;w>$;%HX_f{o1Hexj~@uX4ps(P88yU=f-+p$gW$G6v3uQPttIE@0c;+Upfe_bE{Nb;0GPuv0ge~hpbg+~9%%+R{Q#Jieoz7Scs}YkaJPG}^aMP*64}2*JMhmo$DAfCEm6CQ<pAnqJ3v?$^csM?fpJ-&-sS9`W4I|(4bw|~UVs9|f^->vR&85;iq~Z-e*~3e_OM_t{X6ezZ2d+75BhGUkt!vQCzJw*dFr33w3_z`tS30mLU<mL%QT`qC`sW>&uf2_QwuXNzjgz2PeiWty0Rt&Q69NR#iEkVGuP6HXy~3j*B~00zd(cx(m+`;Up|qUfTao;bDrEup`{7z#Wg!hsa`|h82mfq1!?ZD4C99?XCJi3H!SA0Isd?u_0n~g$zn(21RbCE|9ZUT8k*id%u$<f#jPG2XAGp>EB!$#hxG#06(@C|&B^tlsg^xhA&3E8Ul<npnGq05KSC&7Zt4=ywnh$CW~C7Cd|xmNzhAG^B}{8hv4XQ<*{Rnv0p4-KH++s{W@$~9rL;~&m=!oGE!$>KZIx16gakw~rd((ODwKcL{wSg*4t!3IfcXLFfmu5~uG2}qf9(qZDqy!5Oqu?eZlNNzyt?_vY99(^UrN=v7y2Pgz%_g4c4uu?2?gX_0lL^+B|i{rY&rly5dh!{z0AhPx?tf%mC4jYH39@sV7LMtgUA?)jW#B}4C41vQ}UdHOev+5QWES6qu$X50064s1|9-C0!IS>&8|MNN*JAMG0&Ra|Evv>KO22BKT1A8G@0p4T-WBoWzuThzN*apx6kfAQ-5<;WHb^n>26YGeK=J|f`rbeF)j1lzVEu-ySL^|sgaN}p3TQo<!W#<-JY3D9T_UJ_AJ?-H#^f=#2pEVc{>sn73L-Rl%;1k<|($%XS~i0j*ZZEb=)GTF4bz~&F}2q`0MStI<>xj=z8mh7N@$v<nmj*x!2$Q%^P!{HvS9gU!_myqPjK}79C7lR`bK-*4iuE?&jlcsUjgyyr?8R5@+MVWOOo?iy~rUUDid%Q>mn6CWCoQv(_}7do`aK|K2jNgFps&tF$EsFt9jQ1XDIKQ4=QYBZVR5uoY3iHyIOEv6*^5wtuQS;%9E_XaC9HxwU1c|Fh$D=IzM{v4t9wk-T%cETq;*r_!e)b9E@%Uhb=({=IkKA2)x+&Th@)cHdfO9{;zktj@4=cGFeO?(?ZtnNPQp9^=WWvn@24P9_3H2B%wUH}1^-X54jOY;8YV+ao_~H{$oBMKh1re^VPL>%Lwrbbfcnn!Zm#q{4y{g5{C=`U~l%{X|T3uIi$?d^VS>Lyd$eZp4XKH8~sS=S{l!+1ULZ&%5m>UTf;_s^3<<r{&I_x)0SS)#>$eJW(7BE81Y&Q?kR9#%$~vlooEEf&EPwVy+Z>#-9v^=5ui&?WR$xJ{wE}C4r(NQC%PFB9_FpsWczXE}mCdn9KT5Y&f0kQ&qgSU(D|l_6;8kj1|G!OjHpa=DkfDsH^6eol?rkd@`JlM1;;I*Lh-w&Dg+G#KphjxAw-R;U|<RtO*NFLq=J1?3FM&7v>T&h3+>gcFArVQtVnHg_Hsy4HT<TN{N){Qb?gp6DdkDr9znMF`JA{_mCrGB(M|lAGfi7$p-VL!XsVsEZ2wEnco^SYdhx@jtU|m6O#}ECoF}+1OJQbe#6rT0JTSJ7m%zWJF;Ut3c%xNE)W_jczs(_&i`ZHRGHh+5h_6Ykg=r>27`$?+}38r?_S2`-~N%4n^dYYstN0=ut>#ZF71NNk2}3L`w<_6DIQpRo&BxhwiNd5^|D))6Lq7)rjmI7s%3Vv^m^WH`yFSflAxu_`bsm+;>qIM_Sg3~Z(V(l`5k2=MB+q98BT?fQB5?<W;SfR?(4+u%aOweHdlq=s%bE@HB*)Stz!F6^w(zLgTe-;DK?twvff+!^|SYz4FHw2{!myE)&(!97fju3d`;|J_9}B-z2`P(WxL(_+Z(1w@>pD*iHgHs7u#*)M7`#Xnty15z=o951Q|@1&657Zu`VvF;{LYTw7a)cb+biG5I>#^E8^;WD5{IkTwb%CeC*wPd_SE(fBrUrfkaVVo2tsxzxZkM*7RmgGgtcz_^2>)PYWV85)yDTns>xb-d|K_`n}BBuZ!Or%CbunosY*NgQCJDR_$=w_D}t`y?dP-4j2Sb9Ss|#AQ&hxWFZ<8Dj^|;l#r{$0;_a<lvqrj4u_ADP-SCeqk@t~wNq|uzT5AO+5N4$s>V_~_g1%(4k3`9rJ&~Bvct`N^<2%ijTq8RZ&6v7N`=JY)AwGRIwx$+@j2zXQvrt7rqfJM<aqqVR>pjU-;|gnmANo@Z!ihTl6bR~t?!-JcKwp23+q(m0%$MYi|x1lyC-gz9#|kC?>|J{@11ZHcU41Sp?Ut_*G+G>tTn$^(r7G}n8y57%sQ2AFYDGzl{g;1mxj6J{{Ll`xvi%uO-xiF74wwR`HgXP%Jo!CK`d-+t30LnH%&vu15O7=DkLN%AtWRd$wcy+eA$eU2H${H*5_`lS^2X4nO^wdcu)|1Je&w1>+_ik*pQA3hz+PVp@wU;#`9@hhsGZ6vYu+|D>5`>_lp#}cBB|Pex#6M6jQ)KLpwSsJdEsjAJEakt?|>_hSRBNjLg_gIv(=?BS{?1JjLW!m&N&K?=7c>kdxq8TqY8=5vy#eYPp?^ogpJGSrZkN#47V|kcEmZ<XjEa=F^F=D7e#kbxl4n?P67WmW#jE+H{#8m^|gnH>cWgHspKOum+cX+dUgfg%QmrNmN`G6RDR?IrJg&@s(R0fwSpwHlNJe-t0Xe&*xe(e?>NO^YUHdbSiG=*V>t6FDq48R5VyXpy;%RfN?*Tt@$}HdYb&wM%au@=knpdw04Z!kGUy7n+fn%tJ#+*IuR8HM*kk(n;_7@GAp$BUaA7BpS}5>>c8vl_sw_uz0KKjGgYy3^H=pT9n)Ep^L4+U6{p1A*4l}wiKoBU+uE=Hrz5BDa_eo>Yx$h*UbFT7d$-Y16Te>{@y<7K6W5!ke9mr~KY8AJVz#^QyG=el&F<w*Z;7A#-guvnIV7b(C<hHl9PYh=hXZ4`kff`H1cFZ)NyWp$Qp6CV0tfVZE1nh93L{f>t_$dsJ^%VsRZLi`S7iagv*AjDrn3~4xi%7?zuaW1iI3304k^z~;G~iOJ88ghwU8uEJyOMm`OLtO@JJtzg`vsN@bO5wpUh^WGt!mOAWEBxqH{@=G+j|E2?EkV@iJ$|4Uvollu;uJL7`aC)pt(hb;P!PyiL!u;oUBBCw^<n4VBv&67d^qr>2EfQ8WF&DMPy-GGk^oHuIv~ZL?4*6ss^1#Ax)u9!4IP2Z+(ggrj02K*d5)4MNjL1&EId4Jt5-3b7Ex$4JG3XlZqzs1XxUaIi2cG@*<rN;Ek*l+g#JD6Enr2MUy^VsUs-kB5C=%R_EhOdfcG5a58zq#Ar=a#*ND2v$K0<-t0bl%jcZ!IBRr763k!0ttCk81o1ji9C!%AVeY$qR|CrVmYaRE=-_@lhFjSh(L@W99du@3+#XqglL0RL=GSTCQKIyl|TgrWkiiUm;fS5<N<mZL5LniqtV0>GGGL8*C>F<!Z=DqLL3!Uf)EYD08T3B;JO@25ZJJ=0CO0zxI!Vsh8rNEloSdgnBW47i2~GBp&W3oiz8i{sh4sP5|vn>7%D0>F3yC`34{_62#)|x0`N>I;3R;G2IrcfacL$5k8`M$vCgNhGXVes)3N|0Bn?SpLWv|uA+_=WL?n!oNRTB4*^nX`$BZ%xhztk}07eJ^00M1d3|f0u<0Z%_ZI+2u^EU)QodYas;QFSC0n&}m*h(M3&=Qh~nzpiULY46<4TqBg6s*4ZfpXyD3C{{lOta{*5+gme`sa-iyw%K7hiBd^LD0~ZZON>CngC#H)zS0x2RQIaraG;o(O~_tp1)SXlf>n&ehq+S#6Cr}X&Q!XFP?gWm$_AUA-iieAplDISc4S;kTEsb-pozxgY_tUipn`2@Xal>2vMAAm-P1da19n5&4)bK{@5LezOMxagDPER^is_jV;21V;+Q%A&fT*Kf}@7Fk49LM8AHGIkOi+jVfzK43V9Arqgj*DQG%QVt|DTm@SZ1W7%~Ft%Ew4dZw0ENHG~Z3E?H=oyMn490slMQJir5_d^~+x>1M+U+{>I&6W>CSKnHMMX6D>djULNpncovLS@YFemhOlkwCpn=Xrv8I2w1bqj6PdByq{&zZkLLq%d%STdov{>4<x)Tj9_r_xHHV3TW)z_Ejnz-qC8UNE3qIZ?;+OMk*sHb=c&yB;JhL|v3Uf}Zz~&pVZMb&-4viZtp7i$<Tw=@)+{>j9C)%BLM^+4046O5stH-}CHUcLFZIW;eV<?ST&_J}YwrM0`X-NK%+`$rv{*ws*6EE))D<}l^R=sy(P4UJE5h*<Ki`+m;rQ5hvh1rKlZ0>)T?*2~U)4VXXxPcf$1QkpP%QGM;M<s4hQb8=$!(Bnm$WmM{z6Vcl_L{~qW>4u-Ob~9=Kr#ZD!&UFLLim<aUz@q#}~O8yY~vvQncu1%KPZ>htiwFa6fdWGzKP>*HmF!i;a4QU`kICR3t$@?(MYDYHVDyr+#-Jbq)P1fXS<du~e?xq+X#ZzHl4q4;oc8HJa967<idU2`55>6P!$PSTtZ6a+;wGH<rz@fHucCq-9OCRiB+I;vkzl>QC1@DZ43%F}?6ozEM8Z9(YR(l{4F)2SHzii<^>q%;1N7qLA;JZqkC6Dx~Xn<A-A+tI*$sOGzjT>}**~A;oMqEa(%|apE$^bI@9RI>ma-)Giln$i(?H*moXV!(XA7fdmlCr2RGlkGH#rScDs(qX0Oj?6Po>)#Rw=LA+BM&9m*kvB|YdMzq}0RT)}8!^{U>9465)#i+k`x*0a<2W)$;1sP94rbFa$@PO~q_AajUQIfYKHL(Dq7}6h&MdFeLI#<a$fwaTS4_&j2?Cf#xG0#1fUxEO(kp=jqZjoP?T~+DZi)aUVv_6AI4dfd!No@b+PzqKH8lEW@yT`2*gVvFLTvWv>{Tm6ag40u*#E|kag5Q*T!j9M+xLrDX1VDz-{wh}OTdB|V43A1gHkP%q<1NnL4d5swVK4&^Dv%105f^ppwsRV-{~2Uh<#bp{PZsfnyZ0Iq4+iDt?qOKEXCY&l;MLj@8K&0k?d6^AgS!<%4|HF5Ndbt)J<xc>pJ)vgc2iYl5Vc^vXC1wvpYw`@VJG(9;xT-WZWHkJw9Y-Azt0Nx3^VP35ErWaUzRX@xN9^Z(*SE)fYTO+6G^OpI0lO14k;;US^F~!JhwQU+M<WUk}I|0f?}W-c7<X_hMZN2$i*tTL+LyP^BI&4h;vBSwbZenw74Tc<4N!m!~%~YHb%teG7ZdQ0Ch{;<+SKlRAJ;H)duuBc^S4#B~%Q;wu%o<L5UqsW{GS8*UxqET7Ha*dfc=&27DkkuyTUSe$$t@4-G0`T%REkJXW#gFR;kZ_jb_KSfkonT<(U29MeLZ%E>kNfIN<R8K#%(K;l?TYUCpWqLqC_jF*}`I{@g=pFfVBF^?u6tgrwj&7Y60{d|S8_dTMd*dv$hn_Qi3N)K}gKCKQ<nRq7!*#CfkH0aRyx)n`iCaBi1pz@q;{SzNxm#43Qc1Qb^=4o!?zQ>Z>#6@G-2*n6T2p&Tn>HBsC@?t407>gUpnx5d$_siJbd7PP3P0c{3n&g4g=;&DAvPO@|d9rq;wJS<YA;g6PUXcI2=r08G!yE7b@ep9n`kZ=&A>0o#`SCs(P1D;Cb_`R9YN$nEHrKWOuY0|zkrrkH&uiUj|M{U<8!!O)ucg4u0`D2wWccH}jX@=|w*5*a3~YO2=#S~wuj7)Cj{gkQQgnkfm^lSUtMAr&D~-siDcStA*q^Bms!w{9S9gDyf!75~{|Y71ceBwLj)g#vqf10?6)*bS=5=~t=`kb}x5*d?kc_I)7G*BxvGt6eF>P-vDg~J+a0gECa}u<Kkg0Oi>4w=cYIHL-!$>vy$u2o?cVKofqX`a!XbMRsVws~%-Gb9)rn?o=0SaL;)K1W~DS%<CknVE02Oc4vF{)_fdh4g`{9YC;|LacKrMhK?$J?zssY#rjnyJEESn)RegyhHUox#2~Mxn|$g01;s0@FfJYaeirDx;nImP-t1<jaiH!~oI`7LJ~DaVE(S{Gz=zTH88M%Yl*;l*8CYR<XikxPG}rrCE+&&&`RCzHEcx622ZHRfJ4S`kH9!QvvMfvK7>ujNnU{t1g8uzzjr8;wu{SxdtH1@wOeK@h9LNm7&OCNGSJF%OaTE4UDqj>co9$hKmYVTn1b0+2}}W28YCHoA79^N0v-SYK_qNZ=m7Cy=R586t!`Wiuh$_XcSR{$gixqvjVFjvibq)LTr|fb`kxG1?E76r622zCdg<00of9Jv2{GF999{*-G^JyV3i`G_L3@MGPx(ok%Jt9<EuxIvD*q<mlB6<49+(V00tf%fO>r2h|vj7;@Y#Zp_^ibOcJ4NWa*V}p|$7$-!eCptd)z*3-%3hg%w(xUMBPaU=qoyD53%k^NiK?YoVxVQp$X9nUcXgRw8w`i%)NwX((pnOer)Q@R%rV9tZ#m(b?CiLWE`v<|FCZ7GC{`v|1k=3*UD2ar!6aJY0N*!cOdX?`n}n4{)z>T|Xxo_7~rU$>F_y1^+2px16ylGB#%Qm|p7^>@X%g1-Dq{4eTnKmHJdcEq;q{Y+VLW?0o(;uZ_iwWl&YAOBhKtB}KF&Hv}H}V2RTaCyCQEG3h=)E2QxL;{)KSZSjx!NenaEOyl%xdMJF@vRDGkq9_fLDh?zZf>swz2*4TUS7itEu~cf6)YbKC>971Icq`B#LO^mYjx;S0PS;C0Le``6K7gJ#Rd1xF;*tU%_&bI1yoGDc)W&REr@%YZ1zN9bw!)~?X9&l%#<Y?-sh50&hAN^dyVh&JC0ayiBFUammwSGMxzO4F_X<c(3;+Ov?Ji9;5fwuA70hk19N5~K^r<0KDQT#yn6?d2ipvHiOKh+%3sCm@*M=aO#Y%_iV3k4Zj%2nUn`Na*#F32B#-!Ejzg#0$+9ly=%+ERv{g~C~!@7XEBo3Iy2>~NOjvPg<BS1u6B5UWOe#SPNUmxWcpDOv$N8`<q82&`wWl&MysEo`C;FG;sF@k_XoK@J19OqYa%lU?3QiE`hm-C`3(ahvCRs3JylrT(Vab&YZIeOx#azY-&*7=3=GAkRYYS6FB6J$HZK|V~03DU+&t|UAsu2btwoM#kh9}>Wz7Ha-$-jC6gG|DwGIOD-yc1*?$KJG3+B7ncj?uEHm<)eaTi-dm5I#QzH3+O|yFZ6#gTDQGIH4Y&Fj_26<@~%r4dKSW^I>U7~MvHrGkv&;PTKR2;Fayn{E$FZ2^KQKCgsdz8&eo->cLWCjFz#P+35*vFxyoml+#mHXlXUF408OPe;2xZb^n~)F3SqXWtB%W)((Pu)<-b;4U|Q%;?h`B<60-1)APH^vj2y~2uIV6LCWxr@ZfMOoDNR%uAN{%w!g3Ezx#F9X%)kYg2jM-+0d~&V8+bK!I%DFWa_K|}x|vhJB&rG>4L7$4;GVM^$s+XcY!j<#0YAWqV;lKaqj4OR7nCGqpMj}6S+Sqahn?TPt{L&&>sTlm?wNK_s0Mdfc;VA=0xu)rszo}WLk?;5l>F@_B7RF0eFRLH5~y7>B^b<|M!ocatNs9>MO{E(ddJoRFgy>YRvX~XnW}s;vRXbXtZnbHouv5`<4OdNgiJ;PqZh>6PeR8vf|m)b?fZc?2O@d4%)kw;Ot9$T2iYdV*)jD*6|?)To1IFH%8_{Kbyw3;L#MxjY0;OTE)EobZtS3am4t!D&ly{=F>hI9`viFf4fzaJ)ynM{_3Igm21CraQ?su)Uj%_qCw^s~+n@f*33>Jt)uC_5Ttj4F1f=?GDYA?E|JfKh1t(4PeC3J`z<N!-jY?t~<rz8=L`!~+LW2UP>7#XuQfkeA{$`f~Wa3C2=r^w<%}r0n9=RvpN>gLuPY?#hK6`W@Pme>w!4y@Gl{T2L-0+zt9skp?$Sx<M{_{7#0f3?xTilqXp3Pyjb&Hj{%3~JA@-K4fhS=KOAzKtb7}5^wk#VstaX{kVvLN&}1$D@ZcbkG@sjjaZp%$?1^lIQ2!Hq-y<guI}0f91impgcK`Z+-p^vi2aBbm!W(S{)lCl>6T6cmmUe8`B5P4lvvCe%`;xEgKQR>g&}6ei$JAgxM$E&4VT!Pb?neyg_c*%P?im)3Mad}@%8jxkyT*za95P&ehgRzW>&bpT?Hs^s|ty0lkAE_oZ9GnqGkS`w5<b{r=ogw~Z`BmWf)`A#6hk&d6p=VX*58d!0*G!*J>co&q7h^Q42l~=@EB^(<u2s1|@<n3@<uYN}tBca7Z4sbO=J4T>j+!pV7{ttmlxgb`vP78w5rNFL$E0=<XS%4uWBE*b>VG<Vlaha6w#AOZ0JPvPZD3xsyG|X^>0OJ|i`m)q|v|CyF`Wr9tCL(LyBnyd59_tMc1*b3FptcZHGB@syZkgKX37)-YHBqe*{@@^21E_TdeGI5&xGtRX#j0gPB%8~9C!Dm3T`FVLW(`|b??_E<8T0S45{<)%o<WW9anfcYS3o4|6wrW?_zR(l){lO3U`dt@g_=VhEF*}s_&agL7adi9->moAkXdtFhtSV=!G^lAinPSfLw+B-5Hd?n<Kbz<|AJf@3$~)S#oqfFu2MD&_@BoyT7s%V=%>Lsa_Te%KTbN8^q0G(`f`6A`bP!42-*l^Kl!?fd1T-XU;4VFb*RsFK%pezy}L_?s3#5HyxR5?2dd9LBX+_uUluGrFCPjFaPF==8~fKS9rNacLz11(IH0*(Zcw!e@7CIJ9}Krz9{s`}ltfPjrsvU2#=s-@8IanLcah}N{`F4ZMSn5!^A;%5BttIoQ0T-d{b_$s>*}cufhJNu?j4CfdQCE{!kb(!zCBw6XZR1b#-t-|UKTc;(o9kMoqB=Jrb@(<3}8e^q{{{L<?+L6`ve3QTE`29?5KgK#Ma<A)Ul**rsk6k|4Uv21{uBdXP7<jt0UNXf&sR{#!?Fi6eMWiV3^mcSyqU39N`w4B#h^QP_2>X!AfQp6ZQejZx?%8HEj;<VJ*)6DmE5b^ohXd@c=dmZx0%-%LtX;5*fducClctd_Es>S^YuC;Mi$HdBg&2>ntIVTd&QC468xALV@rvZEn^D`(dPgU`P;7x>j^fnrCXzjRAYXUgz;V4<z^E_KDe8iXOvs_x8mjC;o6)4DJywX_sA|WD2$@5s~R3lGmlBoT?52w!@!P^=+0_s2Fy8(zzd<^z3}QZF^!_Y>oV3S`@3d<OChAACBuoj1I+JwdG(6!>Z!@M1wtgTEBT9Eeo;Hax6Aiu`ueGu;56%@W5i^M|>qeqfSc5gKw|1ei0_$g*-WHuEOB_WI}yL7{Z7?41W5b-hepHmOLCx=}ag&G2Tv)xXBsH7L-C(wkA#~gKvG5+C|&Y!q5WcR0#KP*ErPq%n1Ux3u?mvF)4~F20(e8-VpxaY^ylh7A?GePqL$Q3DCXh!ZJGV9Y`w7JKPgS{9&i9Rf=J?4)C_)8Q^-{M@m4y&dx$FP@@oBKi((f<xiW>R5@0g(vkH93Uv)Zp>e&@bW|R)@D3-mkS{d95=ui@dgr=Ej7;5Mssf*isdW6SsjyQRxOc8^_RR!TC&k~qo>;iSawEL4S#X(f=qZ}RxOc)KL<VSS+M=1n?747{6ODYeJH^%TO{K`58ueP924K;v6@qGb%;B1uYqyT7bcd;OxvA-1`l4R!Ke^X|{!5ge+0wx*P11wPrl<*Jsd;yTuiavHyaikXsLTwp?jg2jAG^D^)b11v6!CD+cQEC8gcT=%YwL*Rh($30xsxk?fS{b11ID3`{(}jU_>i8|#;WYBNc{e=s}=YP8D~vD+Ekho(jgAEDrqgVO2&+T=eU|oa+L-2_oKLwuX+wd(o<|)`rIs(-=v42=+ZMlO=xjahU(|0lT3hT)ARbZ4~Nlu1l1}_Mb(p@+{DfFOF``q-WM-Bz-a7E!$UbOwPKMXqzbMGLcOSb3Ry6o;i2S3!<|8YihqMGP?>J`U)I^7bM2UJLRvm`=dQ6KL+6a}+Ycyrf0(kb#9x|HnH;Lc5XPZabg&17tvfXBfo^XXF|Uvcu^?Z0i51ZtMkC{#z={<REwu|+f-)qi_!(m2Nu5wgknUw5MsaIC_LGTlKhqNaO>4(b0~QT>|I{5j*UhW;sxfpuEX;6U`vxq34G-(FhG+3;(9yl#rrR3cjQ07WJvt7~mF-7SCW%(mqt8iP0zlcOt?X3D2%*-$akQ1qt4che7+hb}!OEYCY*VCO^GdK#RBPY0Z^bdk4kD^WgQ`VQ&!!R=2@0T_rbQt!rsp`7SB>qZjuc$cadjB95RBflY$mAEde|X)YJuiM`t0%$;l=U*6|@E>19gRrX06AbS+Rd6*?{DWcgYNJxf<F=RaGuO=D2Zo6}CyvWlPtN@|Q?wH+PzrqJZFs<H^}4<=sg&W~G0Vj-(h5x!p61M84eKVv~wMTX893e?LluJDpD5wkO1CqHZ#nW2bd*l2le4;b_2bw8zvfWdtU}X2uPF{w1QvMOQK^-vIHDpFQ9cTZ_?l6L!Zes+nxyZD|pO|MKA9#Gp|m!QkY0#-G=hfq%Ti*~v&0HoB8xVtYX5`%`~fa&UEfh5ZYVPBe-smu!U-knV^{<6$QRv%-YZ$zv;i`eISZS&V_(OpV#ZWlFe%Xu?{&Y|Pd3ue->KZ3sjlOddxyRgXBF%#TbXO)0)JXwQ&aS&TqXc84*MeWoUfKQSszg0M89I((bsBZGt7##VO}lgQi;t>b{Pv{g&js&EmIo;77iowq-?a@+FD=3`2j0AiBklca+FOqr2XER41uO%o1Kkg~JF-jDtCVh<jTOaqwT1M2wyiwgkIfQcwkd-zIkkdDX;m2Y1NG`g@C1{7M{gA$s5w?))1Z+UiR-4}1eF+#|`Ut%IZblb|98i{wp)(cYlY*LOwa%Nz?m&hmnXjp@T14<qE7m<62Z%oNH&^cUZwIVfeJJ*k3<x#^1sy?Vpk)t%H>J~*9XO~NNq_R&`fyl{5n`^KZ#|dU4#wcfz_E2E$4~_0&jsHS;c9G>w;S1Q@0GCTcSvGB2H4`iw{?TyBK=^JTz8?x_JkV~myUa=o<wOVUpyD4{cCYA~P=rDuq$mq5@42YBbn7_@VKuQ6iadMg#x4ec6+&MN2J9HaTAAO~6a|hDWqj^AhcCTjMVc!0jKn^y+#6dqB@QKSMX4{Xdiv?Hh2Q&+z7Y}H4HOA$J$hlu5$066!&pSl;h59q+1yvero5C7!Na{s$-RvG!Gr(IhwX#W9DkyzQl$kzQ<y;VK<EVI*BZXs`zQVYS{0;}@fhEs06af}B%QoYle-(k&@JF;Np?sFw7`fzGrOP*5~3i;e>0&yQ^A!2ql>q>f{bH(9c4rGwUjBsv&ze{j7QMksAS%4SrLQIE*m#sm(qNnqk-&(!9Jq~B&%uBB&ctwLZU2j$D&hvmCY-iRlPXuCsw+dPsTLU78Y!<0q<UGHd!{9jZq}n`_fPL{ZpCq&jEVU6=E=k4BZ;aJY@~Bo`dlC<-JU(E{U8tXb5yU&5O3`0!c`;tbTOTI2)zWFNQ2j&a#N3E0Cch+5YFdQ`jn&1HFegglO(WCwD<%jLH|coOwsAAWD{(VAB+lq%;mC<rIY@D7`eZ3*sEPl@H*{f5&_uqHj|cJ^R;{8~4l#$b)4sR<ZId(%+@ILN=?kMhDH%cZki`cDg$P$^~B2?Fohe`QuPmf1AoQy^aS8p`iiVl)q&SA%fq$FVj<n%!mWGmA3<)#}!-c?|`o^8CU50qj6p+oQ4d;ig&qECZsC@vbI_J4pWrv8Sw=(18-ZDHKUuCcet;61x|PaFLsj0lg7{#Y8oShI@;URM0w`5Rs6(W&ue%D;~2OG7LDh9n$R<=GTW=ghSnA8)pdw>gx2U8g5q9{p$vDOaW6f6alHEIT~r&R!G!t>h@+sZ{$N3%&9L)$uY$rs>7n`Ywo+>576D}n4fF<Hzw|IyL^n3lP9w&dO1X?A^=vCcc~rhh%#%aTi;v~Lpx1D#+Ld9DCqw4O8*ECoH`(<p)=1cn(WsHSvFrQ4^ngt2%FSDH=Cj6&Bdv;ejfHHZp7iBaAi2E07N(~?EPs)Cse={oj;Os2J6mplx}*MO{xZm_rfG%aY~WV?2i6N7`tRc%zJTba+6-7&IfZ};m(a@sl?B~><-yr|1|D--_*vaYJ~=Ij>IUz(=xl?kzM9+iM|FV1J#?#A+t7{&y>5-VE2<iXhQAZTXiNSSKdt@yraYb;re|_Eek)^-u4S<QaML3CvBl@{4GU{S9pSUhGzofDW}`m$aa)g!E4b4iKjAv3I+J}HplnN&G=ECme3CLOWp1h#%P;n6WEPun@LeRb!k$_I3a(mh0--F?>k@1cGLAFcN2;swO_s@uml>Du<}^-3Zv8hcmR>jVf^OWbmzmmxI73>tOkpb~*BSLvuPfY${Q|fiJ6OnaZ@faO0U&$82#Z2@%|)4bu?zHfh3oPSk@8Plw#1{na4$35z^qNJq}_X?K+*onDnMr#Zd~It9SQ{B!)~L~f^KKkk5`Ls-KWx$>KItaKwtelVymKPk4@bc`;2RqrNmk+m4enIun)lciX=h9*3=d2g|8%`Q>KR~OGyr(!P+nBfEk;=H;;jlQ^vscf#m$<<%(@n-;GUY;jY{W*#DNPpvG*MQ1TUaDo)M^gi?S+<?@E~)G8q9<%b!jD99@Ss|b94DTU@B5BrREcDh#T+Pc7qPF1qGTa8wpR8&jKLl3bA_`!aXi9#C&7dAC8No8Nv()TkV)^2h!rL&nR{;zz^3LPte0|8(yL~4;Y<clJq*`zCSz8;T2fZcJNkb!d$d!$<{A>Bm36A1RaU#?iz7m^a}_`(&esR)D*f8epMo;yGQ!W&~M00hK^epR<Aoc1^?vjM~cKGLeTI*eR3*2_z59$mq(a(P=q-I`)+s};3H)h%zKChJ6g3aJ+)Y4dF3ii~U;F)!9L0B&>r++uuvUoLItGO37!b^%z22$FJ*T|h%GBGv#z$RbMUJ_?nNBhKohUs7DAA*6-yY0q^xRKo;b?Eq~<RSy>IiUdC}X{g%8rO9by9Ju%v37yRohZoCv;#8H5z$v2YhEDOk&^|Sm7VMR`4|duL={?$6HeVb1IP8eb#fbWA`iN2{p9xcvL)B~BUp|kV!7zU(>OZ0$xF^3!v<A)aJ0&HgL0f^&mp)<-&A93ah&Cig%yK;z;`~F5A+f>vRb6xE6_&9KIl!_YQd;F)c(AZ1mcZ78*Z%3()@>IL@3)-afk;LS^^2MGdxV8H7HT^cW0C-K%TAmOykvmA5(nu3NstTgg1vU(0P<rVyfBzzr3(XU87mn<=e>zvpp-H`<+H&92RhX{Abo&s_h&E4vP?QDMLr)us#bArCPr1g-q*v8OWa8?U_{HUz%AL*P~w@zYb#BH=RQ{XdD5&!Rb9nSTF?Av4Q@Uk@G9Lh`{=|sneEPx*ZaQfAB`O8v$M=jt78NstKDVB0%c&+;!FtTiR&d{D*Newxus8*Ic!(<+JOI_^-X_1had~fOd-Qrb?>rpf&8jUEcp2z04Xl5SS4gq9eIaE&ZUveft%=-X-!eXR1qwS`V+w$5-PgpFriFJ+HIwPxCmebCuhkH+dd-)A2eK`{HzB{T;d9nBKuiMK@7j9T|^gd?bLb=(Yz@P^%2xp<@w(?gzcYEnz<6KxCE^hFum))MPhGK@g<I;$707dS<yQ|PAo%8>b=F-#TGxUFc>?;z$si6nu0SA3;~RjQR~cioWsL{En)ts+%tN%b<=}VUJo98p??(HQ~bI+Tyh-lPC>qHW4FoBOtH_K>p1-v)aqSs-@!6?cM$CrT7Z?~5|kl#Gz-2P<4&a?sLa=D;QTh~%^%cQ``F9u(V}wILH~FyLwp_~?n%9X`lP3m#|cSOe^k6G=<wI`n&!p(n#Z|I6p*36X5h`2@|-0qhyLQgGkAWgalM7NYxL@r8GJVH&*u0SJD8^A?m*tW<21wPXeI8hDgspJ{FPuT#K-KJkAU{Z1;6+Z;S#}>iT9m&l+mkqr3`X3k38-$^^mK4&(#GT>y!cCdEVC9GMyD9y0>QE=v`&12uW~qm^wPTPDG|!AUK=5{UGM<nCyG0xn^CJarcwwAH8?DoE;F&_0D~+AvvKxx_N}se7%Ksw}R3k?DVNcZ*0>E#v!joaGAkYD0Vo#@;A`F%?-m9ufXNk`Ce#D`6J!?vy)<QhnL4n0)Dc3=0-R+R{-zZ&H8G%ynaqjhONE8!_BP45?!x2`zD5hOPsq?5Q{-Bjs!^b2Fvr%#oVizi>obx_B=+2F}H84vca>N@4`n^7y~24s_S8*tjAeQitYZ1zGPD2B}fc%{&C;KVS)5n{LNxTuG_dnpEhC9ap_bXu8D8JXP(+f#ZpSS2QHc0O`uCM@)l=qQ=bYi(GLkVGil<NNWWunZ5L}zirKHXyW~Sw_!PO#JKwfUHOSg4VB8DT<j@MgV<p9cG47i2k_M}LS||-;)gM($Jg`A@?({p@pj(4c7E8TRI<j<aPS_wm+zVDWV(!}nRh;6m9|HBujO&4v7L|derCt-{T5Ac+c4Uep7;cPYlr3WF6xZ0@<@vVW0`5?EjkH^mpd3MuQ;aziJBs(lqHJu==dh36Nub?=R`z67pr))ijgZjtgA3vI3>P@7{Q_C|<BfWp>!w2AiV0!{@bx8a)+i^?74mG&3&a(cvmuRji#PAw!zzg~F_WWToKF1pbGDWqZq_~|Y5k|Ml0FsE<)@<*Z9Gbs2%DJb#QQBq>Uxm|lDKhD8GCN+Qd*}fI&;{Dc~#aiCmOgGz+zERf@t|WMpNjqI0O4@8;H_^>^R0Xwu&MW<?&DK#B0uGf(~op8Ek<7ic%m644@_HX-mSDfE@rhCy4-w0FeOI)#3I@>jv%1H1t*JOO#Ra4W7*DH}!5s-Vq|dkX&MLEkWsJ>Wal}dxdaNxQzE<=ye#rE13?Gk3&_otZvAZR}S+FC-aM5M4hRIuybPFXU)8D>r~Fnl;mHy#|Jjd(8kg9gi%iobrUfDnCJvb+lbpTpwd>4(75Ob$|V{O^4i!48A<!X3I(;%xJky%mzM1XUTPga>!C%Kf^#pbC<VEv#TALly?bGh_Z=0aMHcxhm8#M(uhg|gVwVzPn3$62+mMnr`Ct%5ejL#qH4R&`V9?#;Cf|8$H;k^YY5U;$_f@<k!|S9fUcdi>KMpV;PBl$>7(f1fyo#?sq2YTpP8qFX`<cdK2z{X30dA<(I9UyWIu;JaCO9?!j6<oov(1D=xx<76ZvRCcP(sm9W+IE=;~@|}{t)P4b<p8#CN>+2*MiuiRztmsAR>Y=V+bw|W(W4?9r<9U4iPaxe1xC47YAyqEB8`t<tT8c>k1?4@(Ll1uNd!mr(G<(1;aGLE$@|iqC?~G@bXVm_@D>Z!M_BHl(#Ekc-evW8WDojtWr_UCZ1(RHkoiQL4=G%*0M`9h^yHTw5$t0Q<@BNDN4Pygb?2Gg}?@&Kj#VmCP73QFAVOGR+gt19un^>5rIRc!LC;VWbsfqpk*Z=g)*7of)Q)+{N*8tEy4(i)d3;~L9&5@K6M1*89tENWh+NwrkV_rHY~#O#|Wf!d*#)5+MI3-7#buThq|b9YHFPagVG3KkYPBJ1VxJ4qyxhcQ)2KCl0;@mWJKh`q%e#De;f-`4XB1^kivZlNk6;VT*RVrE=sZ|So2MQU3Ow9j%<4&9mughFY%S;VaTw$nxs?WM(z-3aDu>Sev<}C$wkU#TNAdglH9y){QN5m$I{!}SOTILb#k$+$}lPLh}j1M1!@T^J+D!~@Ve<`;Ig?jaQ_W85k7$438uJJ)jqN!12^<7j}VB1vqV=ABwRnKOdo)d5gi4>=;<^-r78dZrj<hS{J(#8MkjKJgTJcEDGdtCl6ln!e`PNE8z@<nvez;XIpXVI-N&=;*NfL04~hs)#ZHw1udJk4+>`$(NyJL%GVaB#ZzAW(KUb&^Ba2i%27e%hXbxmvdw-NhiLjICl4b(d{ev7G16QOi1T}SiISUWGH2wE!?RcMV<9A9HIT?-Hzpzukj}IOFbQ2mrrL!r$HdmtKm>J_^u7C2314hgl!;!9qTI!2u&ai=N#~N$-0>7i2FZqq+;M&oK!1dS`y$oD8DR_az7QWhEsUyE>@jttIY3zKqQaQ67?Vws~tKFr|;Tc%w8~Oe&lF<ski@QLs9RhO(_8Z{P@?sbA_|xfR|49xTPyB_e5{)_~glyEe{Os^+DkBft`;t?oUY@)XAYpSz<%_qK8D+#JtoR=IXUFHCu<Kn#z|oMKAjr8S(MUs8z<OT6ZFx8dAww!`1PNac;%Wu2gLoc3|6jmB49s41@cK~vjG!ufX%u2vB2*z96DFShv&s)tKP{mftl7~U;Ijm>j#d6h=$!STDx^)wfFyvLiflv#=%^*|W~;^H+YAh+&%2GbAS~d6<g~9VM9p9Iz6J2xl_kQ`GJ<CPT6StrBxb*F4UHJ0{OO*w5nI9nrPStYutgtwjE;j(ItY}W+wOI5r$fACGwl~Nt%$PX7tV(|=sT3-%otnI86nA|Dm#Bt#lH^+B$Ny^19JmlBPSnYLCjnD7T;wUCL)F;ZcM1{$78CsHKUU0<L<HE33ym|fIBoBXneevl41rHOD^YMNe#%sS7S`5xn)M=^q<=Uh?sdGL4KN|=)?|1FBe|2!n&!$UG9IXEyz=|ZmkB@WGkUl$;TY0v4b-yybbfms0E#VLj@_tH8og3=Z*4@xeaS!ecTs=OW7O#D&Nlf{X?#XIwj!Bxydcm$Pzpe7%oW0@R^1->vQqD{gnhjilI{AW3${jP}ZC}4-v{SD5VGosZ7q(sef90z`Wy6Au0Qqyh?N$g5b89w1}*PKoH_57|pmCCWtXMrgoB+q*|QDgoN8C+ZRo5pJy2gIJn{2uE&rDtCuK$kI;w00TL2RVj8x{?|n9}Q)WsRB}te7fM^Y&8Ks0;FDaliiA7XdHeWV*X!7vK%+H1+K^6<l6f}e~hW14KrTqohk<$Fah&|Mz%8om9`2n0qWR--~5GHdI)R9vBHI<I)CpCMJ+lb1WA{OpeH~<(NoSfz2rZ-5Z+baxBR)PLYd%M=7g%}mk57SZ54x8ly8)mx38UeEl;?}Fjpy1GXC)OqmwgE|8hUoN<SQQTqzYGC=ANm#%^aT`gh$j&PrG$t*<(h{$^!ozW*gv0L{)1-hKk+v4KiT#7f3sPiK$T>;DjXdly_k!Fs%6A@BZH^e)!7Le!0Oi^y8jf9v+EJhc%K(RRM10y6ne@dqQ@ouiYVhU&JNMDTmuPW+oF}&Z%w)ITSvLxx7RB4&Hqd0+hhtU4D*cepB)Dd>M5ujoLw*4pk3I(()g+@seL~ItfvgO9`K8~-URjVdhPzNbi{q=joT-nf3?p)l{MMtwjP$Y2pggz(;Z6|oir;W72fs>`FQVL2!~URJmt04-jvoz66&n;nN3+YEtk^_PH`jO24&LjmTwORyn?oZ(o2}F9di!-2rgYpPe>mwy~|JdSU-<Mmi3GlcD7$TpW%31oc#K9tK52QCM3KK*)Kw#D}*7o2p0(w!1m%86PRd&J=5qyyGD(Lpsd}8zMW|}ta=k~!39jOcm)XZ_nExP^MC(kZ(5ie!k>X%dfP!Ni$@F<UvSsfdJT-aOaFn3!rhO~Uc=aJmVt9a8ml%Dut@Qcb9Wlr)7r!*C?lZ<Ja#9XmlA-$B4x1ujQZ84Pj7;OpE~tO1k3X9mzkrxJ9Nv+SOwryDRvxlip_~Q_tt?xRW!pkZunc*6Drw?1b|SvydhdLyqN&fDO5%L_pXs4!d_jK(Z<>@o;btGtDO5z8H7U?h5jTAH$YJIiEXNS4YqeI99^>j#UoV3E7w_?@T~;Zq!W@%d70jM*RXPLGFh}ob<WcAlZOK+KWt(3IQe8Hh_e4ZpmI3eqkn%_73h}FVI)n}<vPOfRzT?stg3NB2u0`((7q#UdNRmvqx2BBKulnW>G!)xc=rChc1&O41lG3W9f~h0+oOhO0Uwpb*)Gaq-iNSQ2C5+Y_8_=D6P=SsqtVL3m&tW<Z4%4PwW0hrNdo&Kf_(_G;TH3g#F=l^homkc(uIcn6v8(Fpq6`LUHIFIKJ|U4l;+n(P54g=k|6saMm}dnQotcxBTJrr9TbXcr4^MqAh6jW#$7+eA^ND-3{qfEn>DBJ04BKtP-p%;j`R|*AjPM-X}bYDo#!0K@C@4cyCFMh=j;pHK9+lU>lK}Vt({#r=ZBoty9ceW4ZvEQU(W=3t=p8bZn5@GuTYq|;;eb|FqX5QeiFhq2D}^%?4&~C*=vy4QFSG+yJZG<4QC=b?I;`R1Y2v?O)mY~2u%$+L0`L%5ueiKS;rbXT2?ayy^&A!1@4ln={s>lK$j9H$uHLZGZRAS^i8)=t7`C7<^KeDc*F-sOM8Mm6AA*!+-g#W(c54O$*Re><seBUqgDKNYZsxEk;iFZXB#N<cy$tU_o@%+Q4D1Y^KP-E;oEqubW24uW3X8<%#YGyD7AvYjHzpEdyE7r1Gi6w70z>qqa3`)?Y_tCmK`m5%59fMae8p4H6k3xNOw?<1!+US1m&@PnzGT+Kwe0_^309HzvFB4czt>2dPZ8a;bql++yQjqU|9~(F6A}_LQQd`b5vezK2SA`1##|+IyT+jMZ?Q41p!jIiazDb5vKjM=TT+hr%q<n;sFPBCC=*iCcDwPJEd%8u3tVH#I!t_cgt#TyAVv&Usf%(KSJNoI5%mJy`l9|gG<90@|P&?-s(PO-Jh=2s`nyWtA%T;)E5#65xzR_B74ub@+dGLPBE@`h*NnkAkRv$Z%D$DqG*@4aUIDIb%cT8wh{%y4a5`G{48OWbEAp%^FW`MMjz|=ohUqp8#Ve8zb9b?eCQm1Iy4zdegTC0Jy>?n+pKl>%5Im})G;iwc||J$OGsLe!+VHEj?;A@o-sYLlg@Nrm9$#fnE+??1`+%gH*6O!B{Op^&+3}rA`<l8hNB(K^l)?N2zRRJ8<XhTwO|l9h5Azq<ZAJgt*?O?B4i$FR3l2wR|TFP7{(t><0G`@6{mzEX(mnRg->e7&Uuc}m6N7D9Fd?$)1Eqpju}YnF2NK|18Nm_)wT?kt0?hr2{9+6@5aRHW9bY!N?T6ky~{Zc`ipA}xYvKs;8Spi0+NgeH=NTlLF>co<xRGGk|XB9Xf_b)loMwCeai9osLci<5V<UkrUWqn@{EaA!NC_b5i?fd{QJ@@Ox=1Y(;T`;GzyCKPYOd$Y(%-X>76j^jGYaWvhCJ|r|-CP(j>`jTAIpJiI@ThWJ;AL(P%xwvRzZ{ETcsWLK=OVY1_dSEP5`!>l;aym<dTzMnHCcER5X{qepWpB-i*pTutm1VLlVg2TvC0?E(n|z|5jrek*X&S=#5KZV5XqvX~8sJ57qhe(sCT=cY^6{O$}o>C#oLmSTjpMb%g{NYmzS$8w|~1_n~2n=5l<b^B$}8gfE;V>Ni!@=C$m1Qy@U4M!!W<)Zq~URF>vQAbEgU70?%*!+lugX&E9%&G5<E6?Ue8HL2J;YLHp%3k~Y9v;zJH{yusjI1Vw*JL9Ezj}!T|IWb&(6zyGJeT)g3M-IMI)v*Ao3DI7ICW-?5dv<t=jq4xjnln?hQxWLL0~U(0IIT;Qzm_xHI@vQwy-VCs*&K`tMSsqmJ6*QxHdJGGudTQS<ijV16a7RCYU%b3Yo-wBuUIKKm>irt7So?FIH8E6^Z02wJ{_PiN81Fi_p|CCPLTENS+%{2%5%yUYSnMw;HV|7e8MdA-p*BA8ZP&^q<6l%HS?Bkjb&l{$=vFji|pIj}-RIX_i7<x7h#L#@y%<)Hp6`p&KcW2tl(k$uNvsOZx@tZmL`WlMbMVr}}!-MbQ)H-@|HsVh%HqjoGeo%z-tTMrx$|mI|#;=kVBaCJaK?E2*e<KAJ18tC#QC(i9V4fR<aJOOTDnt{qCQH=EMOzp3UcZuTYxJ`iB(BWviSvB231G-RZ<5xZPqxx6T}=v_24uoo+Hr50us5zf0n7<Z)*EqnI`(xW-IpZ?(30H=qB^B`Vf;WY>cjI}&<Dp2u4T;cD_mG=<rRRD0B+&6TdxhD<PdV~(v!iE1q2#5^`JlAF_C@Fo_)HjhOyeX_+B<v2%YtMsp_U8Dr^sampVE|66K~<}vmrFybHk3;MXEa}50AB!H098y})Hl}l4Q~WP09g717w(46Mn#yvK|&j)aG`#lF~|l``imG5m0Zv;!$9((wbw580hA)^V(id0I4q22%jB~#i3p|}$OD&(;Q6sxLlAq=GD@9$m<C25@ma+WBA$g{6WvgR6Q8ak9$}Or5QoObg%v`O5<OTWK`B1b5X#^{91*Bd7jG&HZjeC&-LFL^EFmspYg+@MDheMV#aRvp*+vm;Mu!O}rPqEo5#osnUwz65zLqfod*KCKWeH1gG1lRnVH2u61cUIy_X_Ur%C{_pIu1!Q%!fZzj@xJM8K_1CwhxR-hGoKg7lDeH#1~f4$q@S;$g!Vl6vh#|=PxO_O@_2Aa3Kf@llw9a4GcO=*kS?PtidF`xIFgx<5ma;2gbQMCkkhd3DS+G0wv>i({TELxw6?_G<aeIBmT_Ch1r4OVF;S~o$v{ix#EM!gDo)<4FV7+PK@XCQD!?tuwULn@QOD=ke6f_JJuV6-KY{ADQ^NP0tDqql%|qgQfpGkU<pRpI5Q?yl61_#xUHq?%!?t_ix=QvuDhvl3A?2xPW51lVDlLP_=$_HC}2W8X{v6ye#LWs?iokx?)6I>>*%UKOQ*~N1T*RtVD;Y3Z~`D%)GbeGoKRMQaAqMUi*f^>{LJNWkI=Y}^hu|qe|qEst6wGx59=ZRqUgOmkU>}70IPNTeZlv@hun#}=8$Ormc@<TO>%4Dc`Ol29osLQ#217Wo(p$shfY9a7dp*TR(&ND`u$e(nwNzF0fGK<Laony&ydM<31m@Vr~tA@tCsEwfZBkqrXMOy<)1SnJI$I0!(G!Wqy(@hq_!eXRnu22;APKOgO!?XY{qRuQ}0+nh<#($?SHI<Hd!fU7Y+($SdG+ABbZ*SC>V!NE7i-zfoo6dU`x+q1S2t4+eh63w1%G>L@AH7c(<lE7jx2($65c0xN@<+Fq5lI7{k%r66;f$eRHB!-}iwP?VB4GbL^Q**ekJS^Eg{%=ptFtf8%7kJf7O+<Wj+QPLNW-8`gbq=l_D{6y~>xXwS7m()d04zkVk$Cf#(B+l<_zcukGH<++TdR9nnWe-HaTD^I&@d&H~@J*6>Y_~TubOZ39@5O-l5IwHOk{REmD_%#DyiRkFnXVK}nK;pYrb?7=ZSSda~jcx7J-;v-bt<QkuVmD<lC(jrI(Mw7K%b8@H!le0X(e5lIFtYSsuq1kvu`$)4h8CY$oWo^Bd5JEh&>A42bd^q_B<@UrW)wuSLBi4b;%&IS;xkv`jKyMn&Z<c7|Nmiz5_>f>7o2Rf+fp7kz+Ui?JkJk#<WaU<^ve6E=g#pcVOwxx-;yodOi91l<h=42(BmLNYYUO(Hl>EO*4`Ajgx}(NI2U;{gYYGnZD-+7OvI3iK&OeD+`8aE7+5;&d~5B<ETY-&%D1+lQB>0wfh4c%RpXEwuorp&)~(R2SjeoT?4kU#JdR5yD1h%6<RB?H_E4==y?28DR8iT3TuArlhyDwM(33jPkqXAu#-(~*Vti&FxNJ<U&4~<vB@I-T@;pYo&SJ)$5v=80BI_95YkUu=DajI#4qVh&y=x9-8d*%nx*$<<^i7YA52JoKgZ|ibA2_kI8eqbqz6H}8O4y?r=(lk>eom?JyQuj&#-7XDn-bao1}(&I^y}*gB07c611%nIf{EccaU;ww(P>bn0&@R*EOn^epH`YUY2$_A=r;0}hE*7WZ*AaB#rdKc?#cp7*=uNJb!1JDUs=TBp6S9AggLxw9R(Yl-PZdwXn0}f&hg$dX&mdt$?{eoa&<rG6O>oHYSK~#7?#>;Llz6EVo!lTP}{tt%^;zW<Dbi^?zrO9x&F!wkSLNyGz>Hzk2Fp5i+om-&+|vJn1kOO&A3QktGHGtEK}1Uy_W!(X7)Rrf0+)!=Hzi@3mlboqX~Qk=CfL?bI~-4jN5g7qtks^-7#8!C+ti|Y4-*)OyJ8bkbWWrz)uKA@KB!jY6?k}^%0WTl71W<Qo(>JT-}DUN_{2ax$Cea)wHWfDt1x5mbjt(t#5xRSw|%)LJ%Zl8O4SEvBL3QQFnCU4T)iI%HqK?LC|<4jRF|37|<YmgrCZuak4PwS_5Wdr>hxA(J+WMMNl_MQ;j^Trev!cBjUBJ#~^@GnTg}#;BDoHDi~caG2Vgg0Up*SrbHO-ETqwV;;_zCwL6UIS=!l%8Q+0EenCBwnvpeZK)kDnA%8zPh=AAS3~?>rxX1&z(k9I9`RoSG1)KN7-C7flhW)=}N^(~{x1>f8wgt4rV8L`tR%oetnw>AZ|Mv<&3bku+)i=3%Jy}Zn_l!`lDaw|5hh7#yT%78^PZ$;`F4$o@qreJYV8&3ndNoeUJuv`q88Nm<LlICH_2B@~R)T^kshQ`q#$Q`xMI(A$?ZWZsK-`>(orVKpJL7D*)WRGv+e!1GS+8qHLAVA1<N$(2D-S6f_;5YE=B)ZkIXl?_@Jk4^v=tAFlY6cl)^MZ$B|U~PIxWHhG2ca+GVH*K49YDw+SB@iKI=TrK6@lF`BU88HV79D(&iXA-D6|x@gD~}Aut%1$yFYg?!>rnA|C2*ex+0FJrdGlhWlqfRE%!mFC4*%b@cHAYo@*uyl*Wncj%{b*|Z~^4~?G+s!T)~+aRBuO}nYr{5J=;0H5_E`35-_E{j=Q!lO-y->AbQa5pbwcQ*iJjIBwDLO(5Gu7Nc{f86<Dc3c(?c^dE~GNR(~gr{##caG}G6yc~0Bi_3m>jV%zMq^~F-#o^C*Y_x`_pF$Ji%~Mw-Z0{bq1dkWSxg1OTL+hQo0lsl^poYeI4BpL#QMXHg*fC+G0rMzdnzaK*}V|US<PbPI}K7X85L31xYL~hQ=u-FaLss0yXo2#oBKnh^Q_fD+B~%=#uXpvYZFl8&8=P|0F9?|`!HE56e%_ku>+xrWw3(^I+L}P3Fn~J#&5q2k$BbTlkZmu?#Z7?H=*K&*?A1~jDL?`^696JUVw2rbkh|*?d@g=Rh!0qooCekU!1pdW)8usLzG<L8*Y7zb+|FXO0`>#LQ(76brn(LUiJkT+fMp?P3=zAVZl8I?zq;#LFx?k%?ENZsE5Mf`VzU-(c;Si?*1uulx1EaYYR*$0OsXK55N_2|L%xvSrNH;<9`4GLI6boK>+FqFu8}(GXa~1H!n<FXOCs%Y8c@=Vn<EM0SW+8tQm!j>nb4+4);ZU&vBGzL};Rp8NvlQg~%zp#G|K|kI!-s0k8@nOj$524IRK!qIV0===%^Y+f6UDa}i*v!eJCKE)0E*Cc~*1YI-*6JWgZ^s2mW?3nCbC<lxW+^4(#ghN55*OpS5erag>Ya|_z0#XSl4hM5JirKjW$Yw&PHCY0tOJ_r9+<M1ss6x2jlJcqD`YLsW{ZZU~!fpf8NzNuTlG*=(Qr;Ui5gjj=qw@2Lu#>MhX_s`5xcrFj3rjU%Z`mmOkh+kdc9^0o1-XG!cMc_4?L!h!G4`C*nL#|Nirj&$%?ySKv#xn+?jDSF+7=)~9(*a;zDruyx5_VOq`1D7OZ@RMIztof@hCOXj8#mJ=5|2l)XdzO}6TpzzU4Kww@4)itSM1;cL+fET^{x)21;{lr62<`5ISx*sH$x(R3`{vi9u0!;LtDfVSc<>tn_+>}p<vT+03_i^%5PUzB1w>khFSZWQfR|eYRCq8&&`p;Kld<|G>VqlzLJSTrvblYs)&7?*e>(gW8H?>V_}uhJ$uavo}f2Io)PJ66kgb=(C)lFa0^SDz5uJ=F1a1?oT0M{iRnkWoAzgFr3CP{$|PuhOVMQ5raou9yjR{d_mUGkt%~lq(8Cve+^n#`zI+YOB1WaNV~(eiq(2{VjtcO>;=AM8Y3flnloDU&ANFTI+{)O?hM$BRS}VB-W56Q++P!zuq=~TWzKX>U$h#_@%-Cu}JN$!!BU61BSOahv3~+(28iK#N|MjVfd3-#1HKE`f@jhQNzvS<(l<f&SCF-yVJ6)xoT<iegRHpQm8%vAaw!ihc30>v4^>cG(1EZm;3y!HG=Exwp@3$*}57d|DHmoA$QLU`TfpRDQG{GE)eD7=)#?qYw7fE6sNo;Tmud8&{>{%cpfq=qj$0`Z|z`(Bj0(uahAXo-=+9Z#dDg*&KwNs+l6XVVA^<!wv-qekXAPgF%ITpmBy+Qq)%vzbrtCN{a?Imtl{TKVuu@9a0gA6H>kJ5etF;UYiebCol<gnyrjY-r)jz?gk;efie0C?Y<by@i+lUP_h)GDVY8wb<g)1lJ!WC8CgYok^CuVYr83P$x9xl8TwI!0;XU~=J+M$ojQ4;{mXAmGf0cwFLqSsneZ4$U3nWY>2qBQnUbhUebZ-4G2&&l}0XUt5}sy(}PTcwi*>2d-bMnWD>EskzCV1Yxr80?C=`MOO|_c&VQzFro3rA&NS6uJQ#>m{@BR%JL)`QZvAaEnI>r#z{zIXaC3;or1{F&XhekM_ohw=>7O_MamaLT8Fgu^_AE?=(857Lvf%2O1};Ypsv{)VO_jMO|C+Z)fjKG*-syr@@H^m`at$=Gi^j4mp%|7=ih*&VIzbJ1l8DJ3WQ|?2kct=ZfSsLL`sf+s@=uHRY6x@ae%GRFYr~v{0}5{n0gQ(=f@Kw^K34$uK)pUasb#&HsI*<V9>ey^ap6LTppr4;o_;yAt|HrMAUlZQGq*xRmz(Y5%MH`S*B&CxHi(vmn|UVD>xN%b&d1Ek3nSO2ka(Ygy7upFp@9e<~y6@@BzFTaqWX}3W&6aH~x?MHVCjIbJ?B8)^2n#0Cti>C@^&!!qk7A+>l}!5fK6OD}Afc@cXKmA@nLWiR{gUn}ni4Xkd_mFgO4-05<?vmANR6B;uThu-FUsEw8_x>7b<((wZE+M4t1_k*I0I!9Y)Qf&ahGYLoL(en{dl9<*ezNLd3PHXLcHkUaja``1sNX96lJ&{QWNr~}MvvU_}-Ntk1G4#~}b<NTYC_btvh)7h?LH~E4)EfbgCFNnbeD2>j`VCb2i3SduP#hO3gZ_$?UDfQE*3S902rdXTnoXMA*22D~*bi`r)eFGp*V3F!<=KR~NI=MM1B{JYg!`N99Bj;SEa??5R*R*<y<bN;`;$H))qfp;u8}!;Lq>3!}i2;G{sIfAeENejs0bwZ2A%hSh#7TPM&}_&=(lA3LGE$ftg<%eJAunqe$Z*oJnFlMRJ`4#_pnr2jLqx&{7O-&l1U2auE24o$*IQ(>rIXuQ3xW>Wpa<^4W2}SUps^h>_Q$iF#nk?Imo|nZmr<B~dVkSN44;+-?TS)!IOQFgETy6REw*Y9lTPqI89Mbzv)M6P3t^3L9(1Pz5z=V-rD#zvunmGM-dUh{VwP60!eKqtA511pQGW+YJ8rldX!l4$Cb3H{xc~*Dvopr`A;`sH6Z{|`@GQ!-jukeN5RsKEtzJcs&BUU2Nde&pJsyB6@<LX;2ck7#f54pv&y<i>b0!%{ki&qP-uf{k^*JI8x2;4#N|NjFL;t`)ejC;K;LC<Y(2r6hPmbu#IYr$x7qJx#1QKUbU9QEL8%C{J1c)t6YGhbM4+~7IiBnpa<&?arVB4y=On9*{xc9gS5+@ZUQJFmaZ?=P!(E~5GS`YqW8A75*r(bNKA?+-AID#q7&$47xgDjCvslWw!jFhYWsoFZ~`*Apdi8n(sNJIO7KjPLG5+=XU^eZnfK?y>{d^&Ms5*rrI^jI_!!i<`ck|mUFlj&B_?#VDQT=<@S$)=Z^s+%J3=$z`s`ePtO*|6+OkB>g@NVs`J(qRhlZ*XVr71-d_ks&wAX=k2_O-Wbtf-RrDm)cpkE8eK31Ut&SAd~rw$RG_!NA}_G3=s?Q+F?Ub2%H%Rlka8aNH2{^dgO244D0jlv7tCW6jqQ*=tdWh?89pvr#<@gW(o|IV8uDMCurn69*|Mt&#C+-OTtG#W@YkG<#o$d_Jf$bLFD74(p=Rsf)eHFI$!yBKd%PBgJ)@fe=c_JL8NSy*K->};X$km;13Nwc#l(=)60SNQPG}H>Js%EqK*s9adOLis%)HM6)O&SK?@pV$g0)D;RYoP|JlTX^cL41jPsQ#9D3hi<2f991udN!E&{j}z^J(LQfG#l4Gasura<G&VQ@SPovG4O@`{#9aSBm;|JY~J_I5|0oCN@#(x6KD@!)_Rk9HnSh=r7D_f`n%2Q(26-xCHG%nOoWxth^<oj#{L5i&4Nu+x$N+#)nI#8n=+&{@hzAO5&WtRN6f449!3{6LaG1`(skgyC*7O<l-+AeVTxRrIy{iuoh}<RqjfL6={MW$Onn`TUKMYHvSq$Ez3-^<O1&*J8sfM9N7D;dP;Gh1X)7Rfm&Aqm^lFF^JC!#yiN-pBGhZ_GnNj0vMD7)ciw$EKSkr<;%lM2&@|^80dsD#1_mOD-wpN3-m4mHC*%4APSH)jlj_{UgtqK!3^YdXx8&HMcey}r0il&&A6DLB5I~($RC$mKBq0nML*Bhu`nNAy*?08*}{0MV3g1cAa(~3ySbME*}RhnH(L-`U0Vmz<02++B|NG*V3v7U<sF!J<x%k?>ydKhc=IE3ufq+sC54POr+86LxZ{HBx9uB}niXOqKW!F8{67@&rUb$-#x1;jF<%$85d?KoI`;JmfTo_F#q0&|;ymeW%^9ZVb<J`Wr1Ggy5uZ>PaPOX`1Yh5Xh3;TVJ2<p<-_|iiv|yq{<CtR;JU%u8r5zRm;)R&#n)6O{Nj|wNYo301`!avshtI{W7@~3ot{QnhaOYqfew7Wa%Al#f8Fm3=%K;kD;3Yc%Ylzzz09deK?GM0W4;vYQZygwprke%uzfC%uV3E15&9s=E^Sl6=vX@qNZ!T@gEhobdr2ilNhZ1rELIOGhm*xnN1SUiZRh8NJFpV%n<cOY>W-1=HOqSahu3^iTr>Yv94Kze$?O_z%s_N0vQXXP(<5%`JF^d?8Ii^8Wkmy*LR>5E}7>sK;M&ikNWAU=*8xa|WXErcn6pvqd;}QP<D%aPeT<3@ik>0qG_~s#}>|t1jffy#j@j&;T|Cp%Eq%%gCC;O2jB`Hzp_z4vKt*R4){HbTmQ_h^6AtHQ2Wej5q4}}7eYy$@o2@;7&0Z3N@>Gdc2x`TrVavNB1o58`gk^=`w<fQ{khrr<(xD$ZEM5R+>LMcsYMwdQ@chE@Yj9W6D3q@w~-t!4`j>G4hyjOXT^DxN-b|4305}!O1;#3h?tN<X<7M`^aR*13W7~$8_UWuhEA6xtHct8PzA-hg10TQ7+-I$mb;6p)%JN>UzS_|>Bd7s|<(B(sf1tN~8(qB9$1O*^K9DuC_h8i!$j{wA>!7)HI{iT#Dj*@lB%IhGZY4q|+(?)U5DnY`71~>j!NhwTID@`h8y%JA{gvbI9CUj0Zr?ej-x{{m@AUsqFgGMx6GC(jOvcNkw^3UpV_fF0^=Pd8#bTHoWN!4kHrfXb}@SR}mPf!PGB^;x#@*gBPNEqtlsLJU7ZR82b>aMd_DtwZyjRO@LhKU^)#EE}zFdHbuPKYGyP#f3=Qvm}a4iXwTL=K4{6*8fK1PovRB2{bgga!u!vcmb8Vv8Xl5&T-|4yIHi2Q>KihATzUOHcta;W53EOEXew!-K;D4jd5v6H9(Cu212lR9Z=j00O>|#598HWO$$eApyU$B2U=)E|75Koc{sfG@23@bhbw4@_Gh_jwG}fzTY}k;HzGFa>i$`d=pbhDX!5oE^bEIMebE(%$za5b|@&##&=EoP}9G0syvlUBj(W<+Gyia!I2tkLqjuhnf;=C%oj2h=5gtncPcQ|(@&k(Z+EFAWqcn+`&7pK`r=ibbfYV#_XV)1ipr(OiY&=7(&@}c#V}bP@5bme&ql0e?IYrZebw2AOCm0!Pg|hQH0a#~9d6Q~3)I}^;pO!=_hL0QbZL3xFcT;4c$rLuD0Q<V8s*%e441*7DsH72TVq#om}KLlD-u8S`Jq%C%Z^yJp3q0pN$q8vKXhA$d+wvV)+wT8OlZQc7ZAfSEdI5fDqK<--8iYe-WiSO-^H|gzck})&Q|0(Sv;P&UWnUzqblcjCiLbDzc@uw!3hhG5(}@mST2z;kYmJIIwFBWuJn6SSKGshIzc6FC-g}jw3WJU?KztEg<_LlXA~=rus$p<cjmvlIu-0p=_7=BdQWG<&I1;#Ia{)0Y0zEHuAv)0lTU^in`UrtS806r#&-_a2$BjDuVy7FKAyKjht+e}W<Dw^Q;cz7#<3(h<2;9PUVa+tYa=L&B84!_d)6oUyndl#MhmlNNgTcaNg7>e98QK^JlBnZ;n(}+$}>uSU=)~99J3g=$QO(jYzYoD8wrfiapf#u{&mH8Sr(^U7fgmt+2yj!b*F-Sx<DJJ%fw+-RaNfLskdoRV@WWq=HA8LD#h1v$#IP1mc%DuU?PRiP#6y?mIc6rBE#pY*U_Fgw)U(Psp~o~9Yy)=&|Rt#zJ-C6ip9P5@bl^1O4e%5Nd@eG?)p*m=CJ(ep7#4Z_tI@H<fhl@d);2lo;_={yn&7@&f@oJrH^cEE;gP}d(vkz@1CYIK3q1*u%~Okk+WFY(VsQ-ZV?a_HVzmC2<Vm;WRBubwH*%@#|MW)<D{Ya;yCq3F55F39ea;}G{#Ef)c0X?%dnBLKnEMvpWcJ*3`BC%NFl}nKq6`|QH)$(=v&rA%m`gWSa>q{vitxhyC*~iyR+<dSAJb&4(5-ywo-&Fuj1msaZ*%`E%%nZ&X0aQ&$dA8a#U<!TtrkE%NgcRmQ`b_>&l)y!CccRZ^o(dEMu2OgVQ6DVY56=$W&-LgHI(>D{Gt)J~;VV9F9_kZMm^tP?@@zIF$<<&6KSCYtnvAE*OjGClUz@v^-0z>ZD)&C-)46BdR%qqel6$gv}rwqz}n=*j#PIZ_21tVUCDMOoNG<F&L4*izWP0V52^jegX#n#|#zt#-wx3OV$(1x2`jB!zQmf8yjY9x=!ZsH>o8X-^A_Qo$*opZ1%6QFh}vcWNd^NXU$E}%j8PYIx8O;r(%~X`upbmC{F022gmB(bX{qya@J?(Kb2;ltmGI+8%bO;)wVZ&%enEKpQraUK3stn=_7^0B~KgkM0*mGh|7yx4IBM<_DarKVt+=-{)^Urw78{+MybY0gG$mxGd|!KMTe#6D)otLdm^uE^qa{tk*gDGH(mGR*fNp{1EWEmtEwBMks(i;94)uK(#w;L4Y>Aqr)N3m$jLC>T#=$t%Baq%TSIJ<8>}aB3FgYuZ=4c{*wW<+=fuiGQEe-YZXVE_UuaZ?R}HVBq2Xz)!pSNStHA7@Rh~t=g|l2`S#Y!2Y%Hg&jEqX-D$T2)G>+0VK>sd82=vYM`<5*#DpzwtGrpT27!SjM81}M^g1pLcuGo;X1{fi*!6B{k2-h_9@BqSq<aAxvGqcQ_*n61d(GqCAM@GiXV1`Gy1DRI=!`(6E$Hp}eot#Y4{RGMh)N%q{`-znBCt2pduIsuk$~)_Kr^yomE5M0ml(Q(wb>VW>%zR?*6m{Wpr~L9fO(vaP9(H-Us;Wu?tqb+qqFlCl63Ss52%Go>$|kU?6_rrXt!Ys?+c>tFTwvBR3Q`cODynj;atY-YrK%{@qfpMtPeq}smVv1_$;-UbFjpjQ&4>Eo!E_WJw3g=q6|}F?JfbE}O<>M&x9w3*Mfu@@Q+Pn5rI~@p<888R!*LeGG82?#9#H1`VXY5G+8kwF3Uc7aHyjS-cDgj)1ZYYvk9zs}Sut#xitnZrUEkZLRNu4T<cv~EH2$OiQ^w}+J^2pa$hBiB%8=eWh_P$f)!y531YMKCMwv2?loh(LTtNQu){EyHHfj3rB5EOz{Bf{dbC&#G+F9w-`W%hYi~jYcEu;Cb^-Ik~t=2qAGfOlQhM(Qj$w?AgQM2_e8a;gc^zTkkNCcFYs6>@(rO76M0>eN6EFzLhWishNPm?6q9>gPyRm)K1q}VLVQj!@(7#IK$5C8xG2m}B<*c7Nr-29kHL%3@ghTgd0_1GSx3^s3s)l1U3Sj<bhG3nXxlAdHudcxLJ6G+YLOMXHaL>!sH>!mi*Z~Fo1sae$XQwx9Eh5doWW8ioZm@;SdEEA~u6YgD<OZu4CF2slp!45v<-37{2)d?N;KxI-T+3>DB1Kx`@5i*v|Oow~p&9xt%mrB_Pg#3+#xf>t@{EQ#7&y+yu0qwOO(}C7D-pC1EMXCvM$ptOAFvgQv&9<`rk=MuFa_yCb<L4RbQl;bor;rgRMp(hrn_hsq&MOR6^?M3<?62XDaw<T3pMXel1>#?Dfi{27B?N^)Be8c)&h}B*p?l{7HCQvc+44SYi!W0YpkDHx>?Y$Jpoo<w8H%R61^`;SyG~_m<(A5+a$&?x_60`UVN53)hY(u=Mk`xU3egs8_c;v7M9P!TOG66?{qU+BD+V{)&7!0YuKR8TDgx>;?)=qWp^6yu@jQ80AuTGt=bwBFl8zML0q-KuQ4zwy3P0Hx^du|w;LAPXzE#FOyud$MOdV&J+0mbO99N(QX@;hDy1i%UbTPK-rA2f-OhL0*UeRf~Fk?QFSw4bLw`5z|k&`XjzO!E^Whu&mVn^P+X#~a?&WJn)-o&_aokWmrUw^}6k#pjxAuG(&lN3AwOd;wI4YLuS@6=?X13H;S>`$0#N|S@fNT5W9iDjozp_YQLMl{{yF{yA>!z0qJp;j995)}T+@}R*Jgi|*Xcs&I}hLh;^g7BWu;;Hxq;@Bz==6^Z=hQ8HtAd%6E&ki1ts&@6i%POBl;mmkJJDbq3-eh4kby@&V>fy7ULENX9xtqUqVqi%NLfdb&kiMZIrvq~!Y7bn(8xS1U0~T&I<>WsjcO}$h6i3!Edb92(?c1mcQpfS(;}bl8V9~?u|8$ed6VNzFyk#Z?|5~oTvNAAh!M2lwF7WwHb8iUe-wS2bTtB6%HHJ|x2|R=suu3{UlNdVWhfQTv4gs4%7bL;PP&WtS1QytYVa9Ade||RsNN6I##FLE~i@>P`!}g_@&*^D(zZvtmsxvpKlnB@Q`vy7_{%(6mN4t4a%b%D%Q~C8_@PkbL?k6eQdsu0@LFO6FKZo`26UP<29^2KGLIi1|m27#ooeF^mQ+4=DM{)RN*an!;a;!pba>Io)lx0)MYF;1E5c0hI+%%0K;|T+TJ)Y&F7Y-!wI|H#<zH>#bvXNIlLY65WQ)O3$L4o3%W<ku1c)#`|<Y4du^I%%6F@|=RhMv{=AyM7jTB;$qW&&XcCsd1!S#VcWt&?2hnTA&^&7tq&R&K<;d`Q3{3+7)%)Ux`RH*yHI|1j32GZ}D@*II94eO;a?hA#b_<f{x3Y*z}hvXrgh-HYHGj1|+tlyCnZ4Q095#8}_{`h$f+aU&;AYlgf;J`pgN9#W`Cu^A(J3g_OWNJl}HJKHIZ0BJ`OVMeHx;l%h{+>TlBl9umSUWOl%0FqnF-U358o2lyTp?|$1yCoAdZa}aLZw6ALa`x+TSZxDk(n+VAyS;vp3Jw5%VUuDcMglrJktOrgi|7T3?N^1ye9P8d-Q$+AQ+i`;MXxjEtV5<efd24<j#!KDeT!Xw-#>u7y?!k-Y?oN;xtrB{g<qN((3L!#N_Iy-jDuhUnZnc5roS=x6Jsm$OAv$|_0(q8CcR?_nG2BdU5fFXexB@F`~)es>;-no34}5;F4$ueySfxA){0aWVT`djC`uL&FGf?2s=wE09%#rI(@6<Uskr1Um&+eyxFARBf_$$Jc+Olvo|8Z(d6<&<6j1dcft)1<06p2oT{4FNQAx2Jl>#(@Rr#8Ug02LHd)H!75o3LN2-_p%JI-O4vts_y5IomIJ&Z1Y!XWzulMTB1n5sWnT1jG?ikU*@UDJD@zEKdg65=0^6)&cYj3pWIqjqB97^RclVEM#BNbfEn?Nc@&j&<^{3qcI9i*0y=kZ8;cPA=MFTSBG&hF_KXWq{{JU*oUT7l++KN~FG`9YiCH5AO2_oEu9#vUxVlJTrnFauCB#Fwm%hV-o*us(xquh9&RpmUkDIb81CqsEb#~Y_B_q>DT8%c&W2@+Ox`e8i4cokIlH0p|vcMMm4bt3^FbqY5(MM3@?X2O88*Lp#8mOnIFP13EDcvcoqvD{vpBdUt!Q|rnp~C&hPZktwSK4D^{GY;jsUCXotC!R>#6gyaMOa&{#V08TW$K_Y*IIFQ2J%OwbiOjuc51V%I|B$|}UN3iPyCUKR!&UBe}k7WPStKxLV`wSUS!+BB>l?~KA5xCblmxnEn_u3>9PT-U;!GwBb7V12j+;dEAfla4yG$Hpi`8EO`I5jmwA(=hV(b~$i$<}mMs`MkKOdC1e*J*LU+g=rCNdKt7(>0mKtXC=-T3p=${BpZ189Oc$^IX57PeoTrVB4Vgkm(+DQU0ext&?^?is(C%eYsi5G*!>mB3~xr+scF$eeqL{|KJM0U;_jktfbDtu=S*M=L1BMpAT(92`X^?$qmqM;zMPkEIpsWIY*}rh_!<$Og4TX<R5U`5z{qEuBP7a5!de*wM0qQn`kkZ1pIAniW}jDGiAhAjH5I&p(3>L9e?=q^UDsm~4(*G~91O0DA4NU14Q%mw;_=v+Ns$+$H$1)GV|bzQMHy9q7TU#aa$8{Gy(`TnRc=TgG-NRYs7@9VU~l%>1W0amgR_gowVo=y*l^b$m@_0OebMJrJ>5@Gj!|#roK(pMm*U{;uoroRm1tO*2L{Y>|8n{RS{*i6g>)XXBg^NC>V}J!rb6tvlZrrVS<7bDoigf&i2qIMvFJVdcx|KyYmWZavt|S|5)tN=u_*b(yw)lk!ejFHS4l&K=soyj3(v^v6a)aw4L?&(Rkakmky0K)F)2VdeWEs5&=gahWAV9Drz%OcB*MoIW?>nS^r-8ZkDiu>_N2*~=_5||CQw$X;f7Bt8aI=D%atSYF~a=9949vfAvs(m!$Go<k_pt&-f+e-XNnY=zni=B{<2WSlFIH|rSzX#jw2y-H{ElQF)nn~`rwxG8vi0+t~eN23nP*`@+_2m8-BpgJIaf4_$B5q2SF4=$8|#|K4X28gCjK-y2;ft*l<?}<1k<3r?~!5;cS<xC5=`x3_7}uEj;b&ijNhRToNTJ>q29)%AE?n3Y%1tyPLF2J3BgL^-vf>PCRg9?9kHl^)-Hp3|-kcZv(qj%63<@5at>y42Df&?B!@EjzK8=t?<f59H9nvs;r&TFZQ~43>f@4$voDdl{#uq;>Np5fBBTkdc;C9MWGBZW@KC?sr$v+JHG{Pg74tf2E{>B^ZmV53|MXoSY>JETI`NSHi4SgI~f<38CF(r<R)EjGR-W*fkhgDTogl%DkZ$0S$-_^#S|>yO!<*zP?LIB-w0`hN6>rS6Kg$pXQW2AQAu*c%9J?H=4iT~+84?f#j-bPqIp0!rbpYv>Ur4x`PdSd(yX<~Ho)WJ46FwP;QF8t$2z7|hEZR&hf4ggJ;zn)1pLQ=)x$Eh03#SMTQ{6xTl7*YKp;RRIz!wR>ln{Eogqh%Kkw~Q7z@$_%p)r`Tm!!W-%0~Z5G;)lf|yjs<Lc?o_@$mE7#>Yfqzw=iCATr;$R9Suq1l!_o_U!tdGfrA1xOodcj(;N9)gM%nOz;n9ippaG1_dfK<LMwfMOCnYU7h9Am2`O7#B>DbP&MaD2#<Vd8l|1v~?&E_Pb5)3_pwS5DgT1@-p2GqSeo%sM4V^B3TfTcBO9wMZk7-33`!WvEnZayHTuQy2ns6_`Y0x_jH*J<lh!Ks3a050qj8C&l%}?Er1Lv4^?MDn-JIwI*d+{U}|H|)h{(LAwWv^k3cXbP~4vZBuAj9@QN)zPjS2zU;LEw-;ey#|9GGiL6WNwsjWsG1IKc~g5!;p%Tu}jYQxDLkzK4s6tJA(uA6~?(*Pc*l&w#s_x?c*{ucQpe;wt41B!68Y@*KC%y3#@;wl0;PSamkTK11fh6T3Z$wf$pYI$Hqk78ltj#IDWEdLQGIzcnRC7+i#l8Zk-Uud2Pwxs4i34?zl+yMd0z$K42>BD=|E75TGbZWE4s|YXJ5LDwJxT^)UGLpIIab)OF=na6g$0H0!)l$hAZo{*-4h1DKZ1kRF(Q*rh;51?NI0L_Qujrd*Kv7=hpJPa#MNorU(OS&Xy*B6g^iLE<z11HGp)1mgZv0|vpGAy8#8DgS4mu15NDc=0688-rufLqY>N&7zB#oU;1DlJQ0bOmHzaVVvna#{TP`#RVra)3!rXCpB4**ocL5Vd_U-9-^WWl6_4r8RtXXPRwFht#Ytiq5#gbygqMr6K5@$NCJLSZ5K;|=`vb~D>rB;YPg7}_U#7H7x8IDzVb^+X+WsMP90ud$$gi>|=gFgZGp7IT6U%UIreR->tmV0vbBDkrpuxFkie<B4SQ#b3y#I1NuZ>3o<pGc5w_+Z6#PJvmR0MqbX_h@Pw`x0|L<01)<Oa#P$2wOInR!6(uV!$&z2ZeT;GJk=zw<_D!EG|l$+xC}CUG@M-`?Ij>(SrxlsxALm3z6@w}eBH9pD{nO>@&d8ZZO28@6+D&jx@SNoB}{K+`H+~hwkj&qIly0>um#e2dzsQT!o?GDE)5styltgW@(hBqgIcNEmVfEJa_ykEi);B<V;gOo(w$uQmC7l4y^#^?vNZ1|!BXfWr;%0nq{R#igw;I)7@H;cmo>4L3I0CtzTXfRr)I`K2u0dqs79)5tWD*A0xZ;fxf*45ch91rxp%v<+oV9n1}n3NU_U_dPSZ{)Wgd5q1YydaZov!2k19*^on{RC>Xw<_3wZ5RpTSJ3an!DWrsr(^jqK1s7!b?PzZC-*8r#U55o-Iy5oP2^U8-%X#Ol%Ezn<(c-<nvyxd>kX&6EiDq+6Wu!7yS9NBWAkauBEu21?_l2pucRE|Ur@8Q0<d=eA9Kbt24(xU9BVp|uA!`eCbBnx~v9;aSpAIz!0OQzY9b)RNb_L?_~{LYezA1e*b0Oj^ar8V6I=R$}5#9^*yXd4ec8>3~^0bByO(QoG!kyY5o8y0#)az@kuiU<lZCG~hU{uT+s>9Srfq6VeYCt$!0EnxM5~;xNz=zUADmM9U<2)M)t!2ah=zu+Yr(SWxrfgu#}zvU#$DlOZtR;n3~F2jv#sThnQ}3Xrsk!0S(Sg8;Ayti24VbAw%hH27clq<e?1lRRbybLl7q+I1vq9oP13PcYMn*8=!r0e2SjuK^4k)W+m2W~BKHvA5iY(dd&;)%4DFytm?owJK^PZd)g%(-K<a^wYt~KRc~@*8{#Spo++^k!b3fck80NB}n4Jac3^?t$tj0cqUII$z4i$=wq8)!hfm-PkofAO)T$Dz?6Xe$Y2wfr&emPW2MN7(7`y;a3U#8QB~^aBW_D{T#t1~33!r1dM2c_1nWZ!aj$!?6%o2vqrH(3{Y6*+r%}(^t}zCdsb4z}HG#qkK3|3E3SQ;{K{a5Y=;?*GH>k4PKBMF+5_{@&|BdM@m0gTkwmVXq87D$;GObv5HTgjcDS*0@9%__Gq@N!`V@Hoky>Z(C$dSxWZE9`?8ZYt*;ZQCGJ7^WfrdTHwAj@NFN=G?@K?OiK-|oi>P#2dPohJbF9}e)zI2s@H8hvJf2^n9iq0YFoOgf!D_Qy&|{XC873xw@}!UjCF>jBknxtN6#CP(PZ7<r9m_Xj)NFlTsM{NfaG5E=|yQQfv5KEa{(wO+}qZTIT-MQD+$F}#D8Rl7de97g<4cDQ0?Uh(W^?54Xv5&gsK1n;BZ7~9XFQ}pZKa1?!HlpWA0uncuRZ&<R=tVdGz!vO}G#b%sZ-${F6m7o$;Er*a0k{XJLlZKnzdmF@bfXQVP8gIq01JakL=Tfug?_o8#DVdP55{slaOvHN4uz=HRjM<rQPnLZU(!JN9Ch<S3+awym;a5`YtvsO-$j@$H%C!H^&#$}I_xB-ja+%Zex<H$e2+`;4HHgc3<?npm33(-hEIFi;tNUKO$>m53hAAn9Shl-5UQ*<4Y|vj;&>d_A+#RB4cG#6~&T8J2*}Ou}-ck@7L&LyIN`SSiI5+&*$NltMHVgyaBLr%Glvg&8#!ksjEa@q@eF7sGUIlE4CN=XQ<6^h16+|v3*G=o{4=60@S9-TSVa^tT5fi&;C*sur`ko+I89?BY8z)@njSi=Bkvw^*vIzOrwc^C;?}pyD$r);0k&>%1OD2$vximZWo2H6`D_315t0dt-j6VkeItVH0{Vv(jbCOdtG}=Gy8|H;#Z5k7{NH=7X^qbQ|piy3-fjvvDBfeO;DsgAO4nBddzePY|$C=}yH@67}-9{ALhmnKv8feXwxss1H$<Ap<vDk1ZlQ#ewBK5??aSOCGzH~EG<}FbNE}!42OcFdDF%Ze1Y-hejWy+HafmCx!bCAaHSq4_ybPe>Dr9=(VLfCW#yyrNGI2_ZBOn40Xqp*J)vc_k{g8c4YSnjZDfj4A<%-3j!R0}N!@~OA=1UCuWl-D9zCVMqh8@34ka?j`GF`gdn3HeVMlmTD>MO?szgAE#b3`0j5c>NQw<X{3U-pck-EXrp;M|rngcr^Va7(=Y5$EAib#jjhVU>cwYVeD=+XsJ-<kje-`h+%W*tR<qX4(2|hdahRSV+G<mfwqmhYCK(?(Qsuc;|V%m^n`Z8X&b8#xYe*HV4(O!YT0wNB5X^gknmEp7vb3|vrId8lxq~GAApj5W!&E7=x8%ag07UIcn@2@Od<kwvF#C6I9PKKJY5y*kMbrgGnOT)Nr40URmcRFfbYx1aeB7R2<h<P2F!j1**SXcrrt8hGO}q9k(FajK4dvQR+8Fm=gt9?w?K?hIB-^*oNdvFVdlj6JoaG&JcHVzRk?;?9hbNBxSK3Zo#Sh}&wj)Y?zdF62VW+)*-k^Kd<Z%ZiHS@PY~@f~%+F5J1!)Deq|yuYH|oUYMN9B}Vd!g6JKBqh>!Sf3gU^lgLNh~m8RZ?}GM453gA^JJjgt;aMIVZexx0Ft$||ai6DD5n)l=*ktRh=8L9N?1{04mtm&cF1OU(`ooS^8-*>j9AFb*L{*C*V>iJuP!u*B?65;?)COwzZvqZ9VLlsT7(1N1L~a~y{@u7m*lY)NXF<IbQ<4Pd-2RK=i~NDQUs1ZKRBYzjsgV#T;1&jn<I;}dSA*I`*%jdk%VUHuzcFxD>}pudaKTS5diQa)xFR^t?Cx{;_bMdib8kviD)Fbb!eO5TKSh$0RXOvh85*a<J~{`D2T1{-jkab7YBT+~E{-QQoQ0sFs8r#!3IlMLu;!ZsLt+7oV&RzV~bqrKmLFn_q6ZNujVri(n4#8W}LT4bvTKQ|Fns?S8%epESK_oGcuMDm+O;q=Ei%&-7W*wYVifP`Ivtm^FM3HIrJyEuf1tVh)%eqIkHIhCWmfWj%?DldEw1LGM~?uRus7jH}r5V75zJ-u3*$m7@a$BxZSFq>L;zeO@Wirk9<=CUTpW#DZ80|R9Ouu(8I@w9w8BlW66JatKqdDdee8AlKt3-v&T5@L-kJdc5stkYfSy`ecF4e-`lO9ev4FGnxoqp+(s`b7;RHCC4zJ6Mi>kg?I4dFwp@jr`dA`B~k<U>G5AL<o<<Gjz`!wSFKYa5>0Ik^QI+wWbhJZ(~Zlk_&YzCsv=FT@}KnP^Iv$6xn1~v(GfoWCoRlPPq3o-7Dyp_YKC<s<+vs3;D1x-*_hSdMm+em-Oa~QtVTn3TSCo#aZ6E5Tev9!5^1h_J&EpK@_+ag~aw8hwr&H!wz;^IF{0AdQU`~^*b~HLdRojlf9ogt%1x}KB31MlHfO9NGgXE9;iGgd!EJS$PXMk_X^E3ABb-1?Mq^$Cy1=IIluObnMm$A!tldE-SWi`ou*#|#<B304jc#wefu)Q>IsTl1uiwYB|{@GyCdQP$nhe)xn(U?`m)pFsNf8MN5G=mIL9CwX1pK8=jYV`A%YW_Pj|ru6)8Eadj6BA?mBTX7z1L3@(2wr%W_6x+_<@pGIzEl3W@Sa%)E;sA>J@c5abG5_vyV6DA(^uu_$>iB|Prw%}6xeAU8qu1t1$4mk(fGY9xKC?^W&lm_`fTF`rjLH*2ArQ^a5lWWj4pf2K9F$_80fa0P}w71c4tQrEO4dSA*pqqaLuzcjGw%I3?bk82mDpXecdNpC6UH<V0Jj(L<=dh4H!gDoWy0`3lgYPxO?VF50~NhnhrYHr7*Pbr7A5H)fc^B}BApM)CdsdG*}-V2gZH#xI0Z@*vr>2O8V*rm?Wcj|UlrsJ}DlK}*f1+UhORTlkWy?}fSjolAwHpJrnqtz7smMH#Mrj)g8sZbg8q4v)Z97XMMeQ)DldGkPh{%|Fi$LfxobVK)DCnQU;HU|x#Yk7<EL!g<9(*!RdV|fc)`7Y4&P6SI~!6x&yEiJkG$WYF>ZJ+ix1u3R%^PVa*r+C2I&LKSn6G*8M14UtS1%%kP;2+M|&he_mrEWr<cP>86a^1C0+;(sCe*y7FFt9zMDxt^h(5N!SY&*rD##J~2j96p>JVYAdJ&3bo1)Q*I;Ngj0<LCUbG?VCs|5~Qs7|S^-n?VOhbb72S7F<>_8x)~=S!@iuhBu8?`r2?Gs1r@u5Xu==qdN!{K}E4Lhi6B<mn;Pu>4@gO)b<lzqBeK|*dp^p2JLx>i`LFxqyaifG6!_^mZ9}`cE&tCZuQ`{p%$<WU?gj)^t{DzO1Yzh0&QcgvumE|ZlG!&<)SsR$j7{TQ`g*+UPRf6F5sU%-2OZMnci24*cFWD>_ANKh7Wp{iQbsk&V8mPoQp#Nr3~p~-jQ)5B~JyNSY(lKjDX{o`<fQLSjc-W#T!`$2?qosAF0sU(%s;B$Uel9HdW+c064zz8MX@6EiTo0p-{Al#~qIYHIaHacq`yTW9oM!W2B5~Z>kE1A|adH@}{#oM0W|Vl9<lcSdV$`yJ8PNz3u6c;k#~kf6o1@pnJy`$G&qN*I#7^>rgv|%z)_$Z2TVZV(4HatTcEgsKd&liY)JAofMf4$It+F@H*CpEG%$cQNd?35PDH>ffgTmhGVjsjVplOLQpv^1rCH(;H#TNEuN;@;iO?KxhRGoy+NuMK#Xg$jR|pnT2B?YCdEKXnWZlYxV4!Z;Rqg3X!vD}LZOQLUMb_oNu;5;+vj8|si8xn?n*#FNc3pOfd9$ZKZ%qy&1^1GV1b51dh{UYQ}p@4IwXG8dV0}|er92WH_gli8f(xE*J;gZqU26Bg;44ik<i;6h(|n9XCs$<iRIO}=8P~oi$Y#4bhs1gkNt5GSl6L%w$cN2NbW~qQhx~ei1vf?*i@yJ(xK;OAur@CSi;SzejUSM&11F;Q<5#twxjzg@rt@7!>SqJ3#Esy5ERY1(}{uJ5S$EcBmAf?{aT+rqXkOy_6=L}IHSv2wPXA*20>wRfBnvwnBGdsLoBP?<ZMtOCrEa6$BG_~Kd?CVIJu%^kkE=zBq<bb9O(U&yzN3CYjgVPBOlrxH|piV(E#7D$De!MRaFQRSiyvWpq#MT+SJtrH(Vy@!4zxGc{XlVw#%p36ej=-5bO_3KuNuNJPDW{yzYI>8sn9Kd||bScT#MV?D6vbb|+g+pgMEY0_3fK_`gU6@&panBxRV!XF+`qp1JZ?z+eC+dA8Qk1Da8a0}+j&bp@%Ssku=)-6+Wk6jC8y-{Cl5-Mg(^Gu2c-1@$NdpishJw^z&LDD&}K#FZq8AAPPEJFq>V(;;c;ERNW`u$pmP?-oHl`ia0epN{*#u$bTtkkeNzC`51`MH7rf;*HuAM>iV5C^}jRl^IKKl#n)ngPNBD*VwVB+OBh-di(D39j;&-Z3&S`>F~RqO1<upBiH*Pj*n5B!5LI#V^NneZ+M>5X7D&oGpdWe>KgWl6I!FFcyrj9<IgA)IZLgRsik9QtaGI9h16i;#Fz@M6W)RVc3426Q&AFwJY;s<sd$?z?<7gKWTcc>+Q&CMPk1Z|WMTzSsX0IDX(3|zB%gS*;BTY`EKqJKL%)aAg84RN%7hD_?WaRJVr)yXT-`hZnr-?NarLlXj~B#|orG4C-sMVI;F~7b8V{>K;RR6!0zvp89J?UjE_64jnB}WLQ0)$?CWu&p%rm@+^4Fk=TLXKlOMM6@ViKo|(v^$Qsl$>!Y*;KHLtuPkQ`rc_cS;y7{3cVdmmU(a?4XrP*HkL-vtdq7-Euo|Twka&xRip7qz+Hr)Ylj_IO!oC1^=rv_lM!tg^3$Geu}J7jLk6h)Hn#e{HOXL0a7p_h8f3hz3I8OqHQa<^lcG92#Cbb5uwU%PLDUxwH+F;ITNM0{1Ee_j8^A?nojfe%if6RR2-SE64zMLBltoKQ_47DfnoEV#|`cDU<=)zV9VJDM!bQ&yL8(Hv<8BL7y@-XXIRHhp;Ljm0^>1|JcI=<zH-=>?bNvZJ;H^#DCaBj6X2l}d-vs9c0E9@$K4(epbBrw7(hTF?}~$hq(QOkS&<S&m{8^!SC<HM<rJ`x@<F!=UHi)*0eV{Xr2p}D(MCcw#p5-MaR@2hxYe7*5lT{hO470X^?G+8Xcq{ZlV6TR+!2*&UKEYzh?Kr=3r4mM?|1NC0*Y8ANGVN870#GtWfEq}Ivk~euk+(2kMR{6*JjRYmQQ;#V3l4epk+^|nCiaFR~@VY)AN&B0}Z^UDT75YYrx$1w<U`2y+9?dRyGY$JoERZK8CA2IMtt2b<E_(FcL%Jm?_c#H|w>E%prr<l48X<M%pSO&VX8u33FoXh}r<legNL7fOPC17i}@AbW+)3HWoo;64BQY)&u_=I60TgZSTRfD4rLoJC%66(v#yr4cdAIhyYq#07ohH-BPi}4QT>Gc`hv4o}x6NK5Ll*y_0KeAf8Z6!0l3=e6!I2ou=i@67t0hhb1bPIf{t2N3W7yT;dNG&cPUn%ug^+DA@zhAGQkac@`-|QZ|mzSKOUdHdY#`Wo`-1C_kvXD@RtrfnqmkaHHGJc`;HvU4=+=!G>U`ilJQ{QO-I!s$ZNewDJe84H9F@FH83vY^gjvXv+E8p>YwfHX;|DA&jPa47uYi0&q+aYjXSEc;VNiC8HEXiVSEF@(`Dm!H6A4%nTfam|m8I29f_Y)<6I8?&bX_*i@w#$-v;VEsdSZqW{Z!w@-wqhQ!pfSXpYu9Ay-Xx`w~Sqt2WdDE?5fV&uahGEYVFrqejZK#MB=qNq7y1?64CLSiV6x`0880s%*uc~^v>bX|q6kyH+F0VT`Q=9CLVTTLAybhNcTYSf6dd>QmcFhF3`?0A+-MvZMyOllbiURi!M3&XDcs{4EbVpFmy-ujrtZlZHyZaGt>JT&C0)b^$|$-TyondRi)Vgz(vHN~*zTH6{|X>IoDmk}`v_7(S<qJm)G5YsITjdMzRZO|x~3h?DIdp!9{mD*Xi`1o!6Z;c&r#AkXW&V^g{%gLX-ad&V=zcIu#i65^hy??_;%P5L1km`s{1`|t;CI&X)QS@~}@WPo1Nl`org$9BjUcHMwwj#Y;ABN#t7QkovvXEW4?7~a9wh}(qZmNf_w*zTd*75eI9J637&##Vgr$_v>GK|&PuD{Ig1tZ2<Au9|2oK22)<wf&dgZ9?<t4#slKL~xN4(~{tm^U-<qZf)AU1A>9*rL{g5dD5f!-<5^4s|b49~*XA)u0CqRz5&wI*40lP`ZL@y9}P_F&B+F<bk?^Nv~yJ7X)GMxN&bVg^*T;(MOD_T>t*tl2Ao5L}5HAD6EvZJj&L^#A=Mg`Woc;;5hp#r1|y5pIfcMiG=b3c>NItA<ngJK|5zKDBZCBV0Jy=4qZJC2(WjSD>vXY!f6FnPC?}NltH2b82F`%A5{=8aqX<^itjzV&pDCYo)w^?9vSsO6{e)_CtBo`MIy5VLN#<JEvzzf+P_HoWxV7iX5N427G$1;$GPfWhc~c6u!6rJ_s--`3{^5P%3SDFb1j)r=-$d^^#q1{n*Zu0;~PP6YPLx6kdfD4m=o9%Jn*7Ts7_OfUsKx_Z1pP4ro|mZj|fvn5QU1ag+-{oc1FVbKG;XC76ry{tNVpr@oo+Yj?SvQWjnI24^X%`y^b%+wGJ>EXq0oG0G9aI&)SSax)<1lRjaT8uqkGz!#Y&DOi=hDiPtvN@+o&y6$kB3#c<5rLaO9b-tK?1?HYOzD-JY*y+CF)VsQ#OIPIC;VA<}w56WguYYdI*Ya+sL90SxbccZrC^GrJ`;3}n+xQ<tLEkPQ*8-}0zlZw3@6#3DijIk!JSFb$=N@JR~ag6G0IpiuT4O{So>nRR)#0vgpnTd21CQ(BQEC$8oUfWWYNANGanf>;_l0Ls%+%6kbN4fI_+U^}~CO%#H!-6o58z@|`QB+_#uJv=pMg#bHAXId;x8Pu;#T4GHl`(8;BiX>e$nGlRu1OenyCE~x5JZ4<&;8_qj~g&e`Tw8Hg~*8o?~=ZiO5}uB@F{ZZZdKO<JR)bO;wJi1e$v<NK<q~uk0NE;33_Mxg|hl)ED2Sc)d$aIB|4mtTgC4}^GaoV`W?Imb8$Bt7FbE*v9*&-(7hWKYb$watoK9M!+KakxJM5`ksw0@|LEe=M7rVSB6}kFF~ZSF$-Z&lMxhXWipJH#Kk14hCc7Bt))&xrC)`K`6$qD3ko|l%+kPXRQy5wL<Pag^M4@0&8NcNgm`IpX<jMHqeuO1*;|MMqNjw&S17Uw}z5{W2p$C9`USf08v++R^gfS9|D1H5YHr(Uek1a9<U-D|z<5MqPyox`(5!NL(#X0(1uL4cn30@e(6RC5ZUby#H-HTkzV1jN|ls%pE?!W=5Q%e9e09FA7U>Ew8B_x2o@TI$|JRmEIC?^2_{I}y*KZl1)m~pEQmG1eY&bq+Cs2o0cL}ebMFkU`-w?8A4)N%s*+=HOyzKW<+HN8W3Qt!SCwmC1R^_B<bKv*oZQ=>C)nYqK7CLE0=@$kdO3>hWYImT?4<T?rI8GFL><G{a`_{A;x__TIEKwP@IC2cfCGx4JW9ZTvEMl76~K)sH#g}Kok=(@w`CP4jx9?avV`XlD!Mpe!6mL1xyE!TRnbx1^v*KCv@seDu=%b6q$$|2Z@!PW$zNa<k({~p?K0~RtnCMbl@4o!&o<1rWbKGNB=Ljxwv<T(`ha0L-_z%ydsPmmFEJQdWZYsYZouyYuQc?{NFgsRzqQ5!`TBZFbr*ouoVvkct)Pa_%qaHKzf>Y|Zo2tDvR(&tAEG0$57V>hP(O9dBN`O8)YG8!IRl8gAWwpK2zm_4Jy1{>~t+wY29gvQQ-5Qy-)KtCa3imrvV3BekSi~fAY+mRVF7TLn%G8c&d4&qFY*D}eysf%6&Tx)20y31uP8AzAAZgJ~(kaU#MI7X$@KUR#*dpgHXNa7%<G<N(O9)Q-c<_iM((j>;(3POr+NTbZRS(8}rU*Jww8H$;qyD(@@e8^c~uGxtmz_4{dYq<hhU2#@3s~Pxlh1O7TbmpX2uElq3SSTKvF`NR5m0fD)F%A(aE6F9?LNREix`WMkOdPsqf~~TY)H~4G<Ms)H7yb91U6%O2uP<g)vDyj9m9+6AT`L}lwTG7#QmaCeC8g{c)>Q9#BhKsukj*K;+&3_KO4G9C{_+_9Pm21qVId1BflF>+jq@EgHUCE};q&V(bQelYn(&w(mEU%1M|K|TkEYvPk;P)O1+W?)XRh7lYT@(O)L-7(6D(j!)3TVBF1p#8nI+Z=FqOrgkU=(FeUdxY5%NOg2#I>Na4a-qMcGHn-4qC}oOw|vzD#J5R0Iwlv~xfIb`#ibK}yo{=rWn9!rIEJ%zmsEROeXfG|Hb1B4<i8I5(NN;k$w(PK$3xY#Ig6_Nea(y(^|zXR4*yhBM9j-Lt<~lW4HI0+}ZK!@*$z1^K5ui+EBaqU)w-gj)VzkKvj-<{mcHkVV1YY*+nWn*@_%A!H8#p@7ohhmgLx)<<!@8fR8FEI%Ur!x~kPD<Cmm?tyHgq)7(iz#rhIk_|z1tjo)Oe@|O!mj9gvPM|6u4t`68=M)T~EXXtu%5HR~@gkiMP^VPR)|%Nyt&b*gdO1lJxsdh{p3=JLCga1?VsC$Lk?_O#{QWUH5ZH|Ip5nc&ZuP_@i#d6_mrsLg1iEzzwz#dL*b9b>`Gaw*6oI>-NVdHI#aiGjo-b(G2fr`HS^B{za7t@|Gb<RmkiFAoj~{x%dtKmUSo2{h<!2stC`9v+INWIViwu#U0IeJ~nh_voZPxt$qlwxtv5mK@MXG+Ax@KfA6Jyd_8{5011tgfcDv;LJlJSoRvu$64DaX=lC&+6jzyi=Meuwj2Zq}QXugzxiF%kgt-;mp)+FjGTA-X?s6}Sc9J*v1EVO^|2N7!BpHhR)^ac=Zogq*q0Ued5O7uKehsj$$R)Liisp0i0ICvRP)P2Pe{*0MFeApzq3@$12<U1^}g)<bKq&{_jP&b=AgvTz*E)tFt0$0ipcY5{42?<D&E`HQb_{KkSB`~scR<<yA^P1c<pG?>x+BiwcdHM&k+rWqt%X792y`~;Po7BN;22|VOQ4fyn3G47bmGj(aC3<*mBT{+HAGZNnKgQq2P%!}enNWzfDh?q9bs%#4}t&|}ICXds*ckqGogjY>URkMK~<3%uto1<MhO{A3@5s?hAd8I2AiW{Y%2G3)s`nyCxDVHX$dN-Er{B@7XIgvN|9p(VYx~MY&IqC*k>>xtBKdc=HRoy3&6F46fM3nRwDVHWA11@DoVvg6dyP1x=013lV`CI5k0NH*>CXfV0q;siLh8sjqGL^j7E#xI!q7>gDC0Z97unTXQNK=E*&Zn8>l|Ky7O#oP^KjD|Ic_B?e*sS)+>3&vA%%1Uc{iZHrzW!LRcPrPl$6rJVJ@I0UQr}%SOymUi%Irh!@>r#%!^OrW&5BlA*-HN?Mg^%A<|9P=2oIs(a`<;tWaIm+qa-Q(or7cJkK0zuu7_j=@BV&g`72y4<R|5on@oosb_!FY$FsY73bQ+hc{Qaxg}CO@bc8El^nbHR-Q}H3*473#mgkl)ZP+A*Og>c1hdFa+XfFtDJ&a8N`1Bwk$);dPsGV1Vo+GR@4n{5qd8o<W$?_M|7A0zMbqj*qW7b&SX_<HX#n9JUiVTezh)zywB#MeM3_GGbm^O1r6vLoKy#9b`lnyRb5l4%fQuVu0iEKiZ(ufGMJ|a(KAb6e6hU8+H2!vXfguMW2Fr=$sxdgpLaPm2g;3cL&ym{n;DgRcaebi?ZD%**tLB`<!v>IG1M1y)!lw@E=GjL_;DR?hl^n*&*|1{P)#=LzgwBe)6qR*<4L7bw1+V$9XW2)s457zjr_0a^TN*7g}NpG^^%ZS9J`wZ@}mKPZBAIb*GWI6&vF#^{?4Sc~(3t!IJBMsAL>#dmCRop2Q{6n}wx6c<zU16(4uQ<JzZew6ftT8>Z{@5Ml?wdTz$}9^yE+Ard5J{veTWM|&vyOA<Pu3Y&7rV`93FcF^J7dn98pHxggR%WsvK7z6o(9_KsGnbyZJzW5_H0y)+?(kNq9zA5R<y8-a0g+YQRrqc^H)g^5SFt!(^m3l2IQkxqPiyGgc_?=UVUQZYgPwn>ytpj&|sEmkucM2u`yBra1v^o-JD)P>%-O%4Cpt3&2r+6-{8$HoZ()no4KQ$hR`nx2W3lwc#(%Ru+>@nNK`rrh)ipK72uD7PU-Q0=LpZoG0@{Q{Z?}7$V!1}zzJJt2(_@Bo~$4Prf<2ot&ZmyXF`*r<Yf?LmJIyJ0lKe<A1uHMO&h@B&r{!d_xWjrLFTm&RcQ4-2S9BjT3V8n$QG%ih6YWpt0-V73PAAz%>e)cks_jSQ)T)dW6I#ZM|Vul=0Zf_yf@~-o6k<tz4y)^^nV{6d?SkF%0z*jshFv80<f9zT)wEuB)xTq2~y%VtD9w`h$s#RfW;feb2=D+JzGRf!g22(t>NQia(Z)7mx4p5H6YMQWSSKWn1zQ^#~1lET$WG1$m@3Ddq4P~i~U^g?=I|S`0v5j58Ha&eK&G)?;CEr!`;|YE=vjhxhG|0Xz5md)97S`m}hYDSHU0llhLu`eNf8(_}G1XuI0lR6TDxhp_A~zPjD`}dnw%)oO{?_0mdiYo%HxFIw;@243DexF*7(kH*6zAl^T(%tHN+gr&P8;1Vp4FL_s*s)&$Y6fDC*VSclWv#AGAcxCl{HjIE^e0>H*?Yp{;rhk-JIE<&BpRjFLfm@);y;9#Z{MO|C=Vx-B}BzZvS=r!5JJe?2qTzYvr^kQA|;Mu8oL|URI2v(VL)0m~H!Kx5NX{ee2Hgj%dOy4eSahnu--!mliK}De4q7*eL%}JWzP_;~z1`SFxV{)d4;&=dfMjMF(>&blz#*|nb52SpySSp~Ufz=u)2OjonRWm|-4a(c5<-(TRr7hJ*fPkr{(s~Go2{Ogv^YW2Yra2?{NA-b3f>Fn0DtV(sRmR9{P*7eG#=JkFaS`_WhtfHL%!I_gw+!9Bm9gQ3d)@Xw=OFxuv53e_SoTU6opkwp6A(NkI0}cz26!E_91|iK7#yWp=U<2mnxOy{8^hi}jeMdLz=VRNZ2~cA3MLEY5unl&GjUK(5fKjz5e!qK+6bZ|1`?pMs7^9E?00Wvzl%;jyB8mX{P_9#YZ#-9P`caacL)2Se7}-i!uSuDUzGe%K6kIV_dA8&%`xwDv;X_(|M>Cxw%@p5kIni0UEF`q&!1#|yssa-!U!EY3Ew;XZp;17!4_rnKPMSR_*(P^-MI+aV}DzRQXB4fZ(R3Xj**{hMD7NaH!@sh_qG+4@Z<9H_S%CYdg}LWhQxIyhlmCTO#@pL%bS;Z=}30lsxBL`8&>lHqnPP-N!il5!RY7!eOP3(e%tJ4N~COlUff2@M_ZVKL^>H0)P-6&8@5ORCdHmB=~7il8#~*2luD(FI?(NM`};xn&pk35kgzy_VBtW6MZXxIpU3z9En)X_DAoJ9xUwIri?5~Q_acl8_VeLjQwLU8K-Ck#U;ySQPfF=sA+^PHmwiT-H-?QV6J2~WllJus9Q5S@KX~fxT!s1dD87>vT{K_+Fa4v{(X6QBO2uTF5HLP&XU9iks){sJRN6=>Ni!)^Q&sYiU=3WWV92x)rHxD`h|@!;;(JgyX(kj1j7)|E%u*qSZX5vt^&lZ_WHhLb1ct_eF`evE@3LKZbT~R%^ahRz&BSV8L>O?+A<A4A>x;*_uw3f}MVl8(C{`ILA&9TQJ%%A71qEEtI_7_H@AKIQav<mayg$a~bqLwb?ia#u*8IDF&9FHG;d9TYBiS)1y7l<(E_pro-q05^-pu^2U50|<{ljW_W4ps(KG!8L{t#d6d2T;CcE8Lo<GmeMLqvA{3Z7*7iN4Wa{sVlOd3eY$^gNU4htD<hTkyDZhRsfanY;~!TDo5M&KmcB{d4Rx(m9iHy&V=EL6SQSL;v1R{%78UT+4_50Q)Uq;$|`*cX=~M-{=$+6blp!yWRdEA#v^>JKF)tx33o>I&2Jviin8NL`-ye|9xTzI*jc2F=XbCZ!fQf0nGyg1Icp=2?@Ib7ts(bS0f>L>mVU{x3C!rjb=iDKm-KDgC+x^amYj{fY4+f5J=WxVnKn15eVOipmBKH9uE=ZxgL**33ZEI8am2B8OT(V$=q&J0s?J7I~C|p2i-YAp&ESyGqbQjK!Rd{F>_F`cxYJgrh-Y8KBlQ91Qj6}BAs~wsn99X$p~E&962OO=xQSh1Bo<Cq*41gshR}5H!nsxZ?07~q_K53r+fpaPrd1NS*(|WOI>zma5k~=bzRqM`j>;%g|qR#D!){&)<z@uoo(#nq4cMMV+R~?U}YweSYaoVYD5E3KoHbvF+`ry>`VxlJlr8P3^vK|keE&ypb-s_g2}**r>bX;c(@`G0`ln%P(VaPMM6R}1f+p@CK4m}i(!46lI{I%7W@6}xQ(qkGS<3Lb>(|dQ7Y~25@MA?&`R>&sFPdNWPu9lB+P4fuBw7qNh0C1(V;O>)>ifJcpFtiMx2&;Kuafum6l(zWuo0E751uG5>3}_!@6TNFHW|3si@heDYkAbK^6|#cU&gZi#hL=>cH~@^PU}S?!0V&EFpLMOOKKx2jlQaASsDb;kJyX#o=sPB`qoA1}myWZ8Yb{h_eYHXb<%wFV%Wd9?@%KZfr;*hn6GjFbGlSJnMXP;zfP##?IfAbw{4MQ!YZ?r6wKzl(EQMVasCrtd35%reZU5+PvH_CUfgjsjzfj`J(EYVtp0D+{f#>R$D-&Sp#`d63SNBbx9a=RmNOb6ao5e0&!i=@wulFikVK>WWqy~VJ7ONOtpY1nG{ExowNl|+Du{kVND1lb7SSN>k3VDgd#amuJJ5U7&Qu%mZ)_0I!+=20tF<~VHhMH5r{-0fiw-HERBBTLW|MIP=k~JDHc%?DZ??EVFm#L1OqZ60|^5HiZmx?|7t)n3z&k_L@K9{c&;{%xGRSYC-*eI>D0RPVTOATz@GUhp@zbI{FXEkzy@h#wo67IY3gUbxc~f>5zTDOxq|GiB1Nf+*9B0d5QlC7fp2OmJ+_u$*+fM`^(e<r3VP3GGRk@F$D+0$=fN1t5?COK`2vlc{>CV-a6w8RicS#_=R?x!Y?X2x7hbdw64>#)xManAGqG&`y<Cr$RP+)i{6OPF?=$9!hLmH6PR{HsTruxaH2%7bLfT`;?UB4{5(a9)Ea;qanPN&l2r(ybrQMDxG+PjvDj0h`^_vLNr8maV$(KeJDi*oEi+*^Kp<>5PGNUlzG+;h+AV!x-X0_3zN(?crWm~HRJOYb9k#FGKK*8REyXCe#OIhifXZ8wwG+c(N%o}zvOiet(5o`f&n6yevJqC}HpobtYElR>AazZaa?KcdVfpV++$(8-l+)pW{i6_pXG<CukvN;VJQEWWl64)kk`7&8Amb;iyoV19kDk_e2%SohJt&i#F2x_c6HrN1MGS%2*wwGeRrId_cc}-G2T&1x){OTf#m^anyd+V(a^T9#~0%s&JIf%VoDFoIsQ_<XUrps@t;vmRN!pwD2kti_2(BvO#fw*GmqX1Et8$8u6&1~uKR(&sztTaIbQ7XUPV)f8_*$h!WKxZYPOZ3k8mAwie%@%KdE0PMA6hp(U%GowGKt-c6kS#Gi6LNLpPn4VZk<@rmo`!32QTF95M^OK1OF5k-La!t%+3y79=BszBK;xe}9%z&xWR21zE1rk`OyI*BGXkLAf}iazj#C!Pj|gltshIZo?<1kms@{g9qwc)2yb(VEaloD+0n<cgkl;@?dnydSkQj@gQ+9E#@<LDfp~Mf<WH#Zo8XG|8{|X<XKm$08>!PglOY4DZSbe%IYjV3_p7AfbWhUu}_C^V{vR6Fud9A9fsrgz*Qw1vIfw5HM&+GJypCR@aiWY}Q;;Z`ES5m)n(g*>OOaO3XRMfG>o<iwomLA4*1!pneX<Y|T)*ZSK7z6TiA1zev$-ZQC$L{zG7nJp>R18EHYO^s?nLf<H!0}It$;=5c9X3qKLZlXml0S{nUP7Qi<`x1BPJ?cs2QAYNK<vClT(JVx+8GMnRSx8a%A%}hMFrhAI!R)alskmf6VYqb)sXx}Hqxkahe%_gzzCInhJx&ZD@P#&kFdWL6cV`3B`h4l*}*?xZdaW;+t=JPaEW*FuA3<bVG+EYv{%BAMJtywYi!#V*63z#kg}&DP=2d(KvmNUKIl<d=xh?ZMO^#|V{5Y6Wr)ndD4@YfBLDC4LM`YhL!Ln9|EJv<KPx4wKS=1`UaxTD9}N$odjFp^AN<#IXws<X71yS-V02xnwB4q=Vtx`qiP3YYz}|Mk6mTpth&YQO4X|pyd3^$FdiAjAsbO3}1o$B1WrYN_{Ko`_r`To~P!T-}Xl79=z3hirs?~e|H>}4}n)>%AYW$&r_;MZ<aHul{TmFMmQ=}xw19A}q06(svW7Q=mr%}zjs5;7wn2Iz;|Eiv`7Zfzc{zbfqe}^(KOah%)-IIK(kOsly@Rjwtbi+lwVVe?aba9P+!$3u+uf{h(>$s>VK|ED}2&3M>_@EZX30gmT13$guLR3wb0ZrR0_8irQeJ*`%^@#iR;>vDPOr_)ec!{V-eq+Q@mksHts$QNMn1apZ0>LFn6r^-oA!j45NDna7_?V7yB=Hy72%|DNN1P;xU3OKc7*BDoY#MfDBFvt6uSfY8U}dxET^F)l`iVg~;)Wy%pF@G-w1J6#k-`&Dqv8aKB>Eg~4@vqk0|LD0en$Q~>7zEw93{X~m3NH5WF!YZ8NbK-*ZEot_QP62A#p!0k|#)hGdl8v<a2)u4o1n^jpUbGo%4{KfiRr9_t0nYvvQMEL$Fkx{4gGSa#1*NP-E7jTwI(k7@hl`)<=a*2!O7F>w_9Ds`LHOWb4P`GwEfEkz;aY%YnAc$yX-g;AuG<G4e4AU+sxJlJdL?)tv9LE_~~$NB9a8NCN|_+Gt~?fwoL(E&GK*1S)D2ACT~ONWPeZStWs0iLrEiluU=vaAtb@SPFMzrG&_{3#F5!$8`gkvrNGefvo$}GAy8h-`J<%LoA&BV@c7n6-<QAC~>&P(@*N7#4A%ub?Hxljh@c&8Yyt%F46lMOV~~?!?_9gJ0YWd`J^wtn&A<d4mIQDRw~8SS^~f}a|U(BZn~5{lFwjKp)pPI&^KwYlzI0Ksm+4$0BS|YMd(d8^sEo7Z1G(-0KJH1J@t({6}_c*W1fPt+7VXPfsw3UX&J2krq->Q_Ff`w?y3;@I5^EJuqk$@PAV~79)y9ZRHCWHu4h-GQas)&N`@|1ImKn1q{tP`P0HO}$8-F)qBFLqZ^2BA(?qi#Ev-<N5GSQm#kckfKERCGG!pg2HvNpj$LCZ^#%o)@A5x=NQ9c2MFeh8UL3JH&3c)3Us2#iLRdYZHW$%>ztr&W$@C?Mame0rX?Zit#Pbb51048e)aKVexi=#CktsR~m9@m2Ia!!-%iSgkV5(5ClQRkEvJV-AMs}I<nlXH1&74W6~{ua!d;r{)=8J?w^HZM{4-j)cyopopHW3{9~`yn5+SDY0*)iDZwfA%MOQ!ALK(sM*6Vc9aX=XJPc@z-u!U}@EspB+Pq2tD>CwnG5h7e#EElzlHG(K|SKaIkLJ0eI_0fZ!^OQDoqHJdg)to<4*%^PvQ@jjv(h5uzDJ3BodHRx^}+4`qRRwPnKaPApz@zAyqM4vZDxJp30S`{4?*DTAi^Kx+h1I#5QDd@xWO<O~$9?wLAb=ys$wvhHqCxr7>@-LA(V(NfT3C=E`DkMmO+$2zS>M6sZ{dxO|hIiFJu-%4hp7*~<&-COYjD4SSs)_X)%`zzNF3JL9x3W0ui?M|JH4U1Z_i#Rbd!1!l?@pwRf6eh^n3Uc4xN&KgR>a9Pj_4X-p?xPvKa_rs(L>;>r+G)&69RacS)`#-RsT;;;ZKAqaD@`)_zkIdfCq!zhMzy@SA+zu!QERM<Q`kQl3E-pYNh-BJuZ&-|Vr(QY@ns%}gl9?PT;}*?^f?py%Y5CLyh$<U_p$Z+kr1Ur2i+8ra_4lD0Xk*+8usF(Xag)r^(V;x7D=Q$X3wYK0s&Gh%Xp@h>B)E!_02L3AZ@Ad?QTI4PEb$DFg|7G(B|2h5!eW4V(SbD*li4P92lLY#m~@5n1DlQ=rodQuN=Dlf(TD&99Nrm9VD>7Dno63BwwM%fId?7ft2IywizAdPiA+YK)qciL8-bZKGiXn6_>#Zw?(o5A|CP-BFrmo=LGIJU8YMkB};$3s#W`7(lpU??zS!6r__xHOF)q19u5#2<zNn0t*HKwc75beVZ2i|9`{1##LY{{^X_Jl+xY)V6+?U!Ef1pk5aBRBLZ4^X0oT?ADI0c7oV6AFcl2%8f%6mGaM8`iYGrdAgM9$v4IPP$(7b?WrXI8T*4_U;r<<R)ZTxE!FRV1S>X10eY7i9dk3dCVzGM?yYU*pT#C^f8(!5f;ssB@@U(JNyUe!MZJ3ezP6FIaqh0<uDGH=l#&u27ITQx*LR<XjCM#w?5V$Q}wiSg-4^;Xw{+2K_5fCwAFJ?gnc82z~XDS!qge0!5xFUu@ROOnlze6`EF$rnG(xRA%6;P`R|lx}Y|63BiGh$WgNzAe=dokp=L)g8H;aXEwRWzHfWQ-=F@DD}+WbDRS_c68NO(nyTi1>FKM8b$>&p^e#&Q{F31n=|!Nyymg4wBST}<|x{J=Z#aS-rE#vOJ@)In`k?r1UK!1LtO0Hq~;@p;+M4FQN|)~MOEA1z@x`t>ojIIwIv~7FF=4HIdv`GTvKNAR<S$d<w^}@Dd{Z{0K{iOeMqhMR|(9r7H9eibFQ<<v+peahE%~$SdK>8-i9$@Hb>a%_%Y}}bS?{GZ1)l#!9ot8MHiTKr@Q}DXatr{9HSVw<Upx<6wisoFrTOi&!?}d-S_hO5`Qzz)K$XpO`rrn%9u@xO~ljzTY-zD=+(>v0FwLg6he=!1L8q;g!)HCuCod<nKCzH!(`g2Uy>w7Kbp5HcUCTF0QW?SU<IsV_QK~ZhE(CU(G9mJS_ls+($Mc7*y-c`_*$AL3jBWG0t&V@?vlW9D!X^|;+@%y^CPBJiz}JDu?4u7Zy(3=1CqfYZ^I;qDy#ZJj;EUJDsPQVyRNG2w0`%{E!K-+7G8I@3iHy&g+U=^Haqy~o4%&T$|ZpPGz>kN??c?w<?S0$mKv2vJJ5YaAa(ksGY38Sj)GwS@sE~rF#%;Smq3y~L*#WD;y<bfjA}yNmrj1(+ieWxyd7uh$p<_SCqDSd>_3oqJ0<sDDutE%?^M7bB7Qoj$?po_V<3&g>t!q)2tvcrFcZi;r_F3Yf5<>GU&!2MAW1kI$4V^iFUsSARHjG|RSJ_bZ=-cGVS?Q5_-bgFTvmM^<u(`F&=vW=FDh^|bulsImjzG=-*Q$P6f9750efw<*#Ijb6-90U=`KZhY;np_l15>bc;N&0^Z+FF10wPN&32<n$*}AfNLnz$fg31fH5wmutK~?BqWeK6P7l)v^AqgjF8gzK_Q~f&`*7=9boOh!kIuO<mTMOiC3(mCx>d}Ln5Q^e8Sa9}PK}vi8oiK$P}F&y;i0(Z$LYIhDJLEpE3;E#`(Cp<chNKtOVf>YLxL%0Dc1B2d91NMr|oIZ^wSi(=Q=hs;B+Z-znW>znV^wvRu^n~da3`2KL($X(WZKJ>whF{?a7GhCxtw5!2yQKOPkq7bhvf9_DQR3BmCAtd~VxUf^?wJRRD_AnIWKS4=)xdi|wi26>tt7m|_t~p<<prh)yox-_hO`lq{lqcx%&Pio|-5_5dImC7m0Dx_JYGoZcf~U31wgUUTA5W7>1!JmqOkvSIR^bd;NUa;e+)dqzU}bKdD*W;{+|8y3-p20^_1@4#MkfUVNL2Aul>R^37s9zG3eN%}t?@tH|pCm638vEw;;KgBak=olfVA!EsjkJ_O=LF@3K06HsM>48SU>>mr!7`M2r1N=XB4XOig@tTsuUEMrWQ?{p?q(4dNY;u~Yzj7wJ0wA1<1SOWg?=C2!B3;@c<PqvIyP>C-=eNB^fd>g#gNs?}@mP9XBT3;Gd=sHMK)^{15211?3sS%&a@!0jl0yp`fC-DD^^vm5`&#;$!-lDv2tbY#op`{s;rR56Oxa}-Imb!Ljusjnp#cD=5IYgu^LFBvc2?46(>~NVbd0Xf?t`i7=DQUADoA`U4`lzElPLq_GD(YE;1|DS3>|7GX&QPQL--k5LCrG@T&D2)6z*x3N;FwvqI{XZ_C1wWyP?dOk3Cv92bK09-8XnzH1+<}vvlmqCubC(AOrXKoJOuDyQt_i5>%Qb(#Qf(JD?T%zm#+B>P882Kre!I?uHIb%<k`O$@IjkMAq9LDI#r9oH>J=4VB_WLQw@LyYD-E84w&%_5^oldVXyjrZlV}@!4lKax+P1p3!}C>@K^fu9}`IU1f@oX!6Cy;H7k5oF^{bZUa3^^eeZh6#os<@V6l2v(ST&XArplKh{h*qyu2z4+a<)#L7oN?)!SPuOCoXnp1WY!GoS;L-C^@0-V8}``(6UMwA=CXb-u2Hr*;+G|8oS{bwvOW1O3MKpjN#9ZKsXf!1CIm5y>>%pc0wFD_61%|YHLmWTd!bqNQxTTEqU4D2emv5bzr9z<%Y$X3d2Nixvn!@_b)L`AE5{|^>@H_baM&{C;EZ)G;?(~J2uZXF>TGc2SUD*ndJ4@v4=F2@FB6#c$XBMI834EvoS<9>!$oE9_7I3_4<y%4nO6KoiXRzbUZRcz2!IZmf-Hp8Y$weoxA=*VHFpSn-YwCm`fNZZz;SHUeTzU2;g#6)pfLA0(DU3*G6_{$)rC{JK47C2P$Q(>~;kIGN|%_273lPNRC6WPI1c&tPyr2XcoprnOj9g(Ente`L@I4+O(=zIqeQI^CZfCM=_-kbT*bgR?)^4ne#06<U`LNo}ZatmtyP=Bynp&as={8EJS3!B;Y6K(k8MY{!-n-mgv@VTqDlQv7WqZR2(*u=NV^n=Y~7EOlKybH9H;91@ob=){nQ$?fhMYQ`LZY%Ko`whj{8jBKrm#C0>9>=gKZXCn(cfr<;SpZhWt_K`l>V&h|_vM^jXj0dEY4eSXb51;ybT$S7)~M{uF@h%xqsZ=e*;P8zc_z1<a%JwH%P!#yj&Hls&RB6qV$zW4R!s0lyg$h-842&z#DDvF=6)WSxk{U)y#T+gQo~cRfRwtv)Df6%9yZ4{h2Y9*asmV>PQYp9F)3a0ppG(dJwg!+-W%2Wb7U2Z+nPqOVc}9oy36%sI#-9WN1$oo5L}MZw~^&}+6qr_)t}j->wFJ!@d~n6>BxOGqN9B#nC=nT^!*2Yivmwb6wH7wf~6s0DuAz<!cj|A)cC$8n<uN`VMA4%>*$uEaoJ(kSJga!=x}OzK!O+^`x|VQ4Y`vQ_!CxjfRr78vfF6x&oS|G%;-5rLW@ip)nZWG|J%HEnI&3QCv-RcfECVJI>9KX@vK7vFUn5&z>4<bgTdE$B6x{VF*Kjj5GJ;;m}{5<+UuRZjL2&bHqg$XVMh7-DY1k05Th%cQMg`sOpEF#%2Y`&`gxs^kRtW1)NnkkEQT=i^*+ds6GlRX2aV7+UZ@G%y5$&n6}sqxzpislKm=mbQ$I5Yw`SQb*3l8Q)REO}_IG5K?H(@Z;Pwi~tWYo+;5%pHf~so86M@j2iWi?srZuA<;jNDRc2ag0uBiyOWxCaO0<7OTUytWdiHZA|vlf=O4&sk<b%#c7{eM(^p6Ddm9oH@6ir989wkt!1fqEFa$%9JXg~|YiYK$^k`s9Hgg^oHKrR%vaH@~Z*G%B7*l6(M_5%kR6vCTv#4Quy<wP?k=KgUW@bzjbzv@VRklPHC}*I77661CoW+?T`?FN;YlhG=Iy4&^PbH1*eRBa)#hk-IbS=I$_D=MZ?sfGZ5;A6HntFB6kyxXD|wo?nu&F+kBJBF$y-V}lAUS5MTGoc(ErM<+YV{o-B{xa}8X@O*(b23ebId}ndo%ZAo_psz_9%!pj)FiH&N<q+;SJ1IIM+)7&-GT}${KiSW!74w6VpDiH7ye8qwd0-eO*Ot8+!SM}|bWTEbhyNGP+lL@|{TT0I$A(M1EL^Kb!?@&?WK`e~hLNi?d@j(Z0m*t>)&TnH@(coX)R_FEa=aVq%w@s}nYeIlfWCezjY*y%wTVYOcGuK)uk?nQSk@=?Q>S>#%MHl*6z-!DS^4o*|M{XbGabe;yasXzhtOz&+?bC!8bJ(9g?GoOfZ3g1L*H-=P)GGutk}Q|v@r!mXmDwD8Yw^*{GKKjbG58rvCdPIoOuBZs2BJ{CXJTv!brTr?0oJaehyS<{opD+pll4=mr!M^5(Zq|&EDN0Wywlb3-6d?E<bW}(##v>8u-D(X)hI_F@#8@l1zvdFgxvB9pApagGCyqg|U@m(sne~%RZ+X^};BbFbZk^uOVGLD${vNYN#09W0>-g&6dxC*aXe7E73F9fK(VhM2rh>f(ENw9Y3I=t^{~Mi&}sUX9YUBLWRYze6JqZ>4rq8&&~$FQ;+8*v#F?V9w*s1=a%Pw?K^I_^2xDscVY%==%s?u&o$~jE2gj9tKy8Qm%2YyufIVd9LihW3lLL4a~jG5F{Ymkv#9`5m>j{_x<k#4%d%a^HWQSgIsDOolXr#$`0Lql_w7<dc9?=YxFA&%F&?-A<a4C{IUB)T*vX~o=greC$`c?_wCGcSs6c;m0T4+IqTHbE9?vr<H}+h|l2ByZln+TiZJSZI4b8J<c_)@(`ynY0YA*+?wh{Wvv<LGqQ3Q8wAYHesy%c*YK+pi1>7XyiX8+y0jKW}SIc55%ppEgf#hSY`j@w>|ZL2VF`h~YLE(qe-WIY_F(HsZwHO>`rS|Iyk_sq%tt1bgS4L{!-bNE$QFNVA!)k-0ryfqU>;K~G|D6Z){V<+OvFCUUic$)AyFdHemg>b2TzJw<gw`dFErI!u>lOZf0Hq{c7eis8Ad*ZL5m=?s-*l$JL_tuvwTX|tE!-cpD3F)FQ%r?sR;u8(s%kDmT(hgDu#W!N9l0@g-!2-}Tf{yxaFbB4E;rp>wN<fK1J$9#jZC3S`)A%R~gW|duS7>Jn5ye#o^VNT)GJ*Ek0&4{Y&-g%K$(*r2Lp4~ZXHf<<YCC0Xejs6G?qM0c=zwA;uh{N0EKCN}U8p&N(`G=FTvUF%?}1j{-V1{{!mqgy@CL-dFJfx~<K9I{Q#2$0hX7hM=#=pvdP)>tI|d7^zYQs>)-kI{zoz-^coeZ23@@XxJBN}KF|&5?zEGh$QYHd5K=eK6QlplK5c&Y(m$Hz6tWuEG-PePuKLuD6fhcsm0gEcpXFUU&uL&3%_!(iG#bm)YK+;LdBvhE`uPXwuEhy{rv}}g*n9RK2eeM-hx<@WF9|K$S2eiO^2F`PGED=n(5bve{ThwGlxi5}g(s#f!Ar{EiG%V`Dv-ZqLV}rMxIMqCUD|zgv%FGK@vS!PvZ>Id5u-5?OzN}=!F9^Hay!(YQ>wmhwY9>x$+k#h@Gz+K}!;RBBTB~3ZF7XinKQiIZX$YXe0Nx?vd+=e9D)CcvdO$M*BN^r!xg!>VIMZt;->ihVz#4~crF+?W$NVenPMO_nJ!lxC=a=zw=GfiNgb4I{sj8yrcr@DDL#k@@l1n6+x#D-9<B=LMZTfkg>DC##hRBY?2p|-R6^9pnG6I`(cxV@K3~o#^DM{9UTTs1TiH3xy)2E-08GF|)_;5x7HN%nZT11+;@dCWx2(k#+*{Ag%4{Q&+Qk+8Tq%8geV7`QHMa<;L=p`S<26dX!GkVDz3cV-zuYo&UY%Vy|mgC`{ePDHjt1X%ug({*4EGYw{iyY+hA3xcXodvqKm1OOffgO|7;Tcn&1pQ7}K(*XHDpc<*_2j6?(R@7qpcQgo0CDCGksS#cx8#U)TkkC&T_P%yr;E>JuXpLU%UzCu)==AtXs4sgCr<YF>+0DMqyt@fKM;Y0-7r3?1kzt$Do!@w=2prb&r}3uu(c2VyV_|*=TjZ1Vo3($J*(O)u=m_DGyF%x!-{i}dU#aUBO|9#nw8k{yXQh%+mwH(d;^}5Tf}{5jIqO_7jekq@;L5uN{q;tvCBmY1niQ`;Xv&2eQhcKK3!~m3;?bF_xaW4$y=y9Zx96bO1aQHaZrgaZXcM=`_4k9Q%ms=1y18Qyfwvt0zT`Jn}dCFMX?qoUQN6*mt973Y11DuuGvGrWyp|J;khpVveNmqj4(Jd_$8?X+cPvEG>1IR`LbeiBnW#$ER>}*pu83D&j@p8WM-TEOS<`$As=DpuQQF*ERN=(D~*LqNJaV-%pH9SIuc#6`))R8@GOBKn1VxghycrJJfayW2i%qf?+iG-!^fkP^sb{^bv0DUh&=^nGl*z{mNV6^G%G<?sK?F@_O}gh&gmNaZ4gzlX!>`&3UpWrE_W!G6Mt?Mp@3?p7{Uc0fNWhVx=05Nq2$l^|8ZCvv}j=0uo)q=N0~pg|NqH;%BP7tn!H3zmZ#VX@}<V0&gG1e&&wc-y{7Ve+AN5VzMx>d*(FEa(ZWH5NqDm17@LeL@&4qnGX+Kx%`))?TxwVGGToN!>Q?N=g%67NUN1-<Tf3D{RD!TjuD=!QRcp=;xxf6ly@D}y?BLFi$~wf7Yn4tJ?;pZCm^4@kR$JHAhIN7NqqOc1O#fXT^J`h^E1Z>c{!AEY4nJ^twz3CaJU^~Vy9q?0=hIz97l|{x{XN=25+rTnPNDdzN)U-_DN@rgYC=yOK;bHunEh#7IhHK44eG(ZU>)(rChSbiB(QnSsM|)HHpcxN?oPkO+!&y`odusdaDWdu$L|F3%@u-*7t9U@#CWSnwl(f>_nLx4zc$F@(*kYK`6}_N=;!?RwlD!t1o)C>873?fVFu;LDJ^>KJ*Kr__>Yrw7cs%g%uRT*A3mHizT|U}d+%!5+fKr9StU!vgf913%1fH0sgfsWv3U^ZzRzIUV_eDc2Pbw|$v%3>Q$QALhlaPr4+u!@Py$eixR&*m{4U+#s*bB6r~vin9mhBfqaR5b+8icb#Xze^DCgVhfl2R!a>++*>`8Zen@cI0)JjxK`S{tbHceht8N)Dt51TTY`Vd=G1}~pR6Uv=9ZA!rmpSj+n{?g!jx`IEqeXjAr932#aU8!e({m$ZcG<usd^;4?p(;}%?nde=WEKkwpV_NG04a49T;cE`~$-cI2{p5hH34DKnPJZ-&0vyiHMh$#wuuUSCvo|^U{w5=(Cz%|v*U%{QW8#Bw13PUy?iK>7tji$SsSfwHo3{g^?{PmFS3Ea0{KXLzn(_?VvNP?qVE#sN2IfyP#s&jH!oZW{u#tIa`FjVdlEgiKI#g|1hQMTa?&7{x7&5xi0QR>Bz7nn;V6(`lBiNHn2wV2hTtO;Kp}}UIaA`(UO^M^ZxDW{ZQY(B#L|!MBkcEJGp8Et%BsA;-PtFA!gA?+Mgr5~R_j(W<mk>?UL6>>Jg<wvNhR#7?5dl@PZZeDF0E!!9gZ}#)M-(&U+`u&ia=2Qt;PSlECzrOZdlJi(i~(eFBuml3Zz#$Wpgsb2()TgBvJ*`k&G~7=0TV7hXV81x<K~i^5%j9n74%TQW7(5I8oK}KRO(e0C{|JT2=!O%m8QlNtwXJOM0yc>**q3f0z50-<Y+BMxd-E2gSs)?xP-x}r8)lmLP4?=I7k-~-=Mz(cL+#|NHy^+fCDa9n{wqlC$u`@YJ>kM?td4w;*3c?ki{vd)TZz!J|^S3*>Msvkfw=m1#^{ZAVlS{hVj?UA<6wvx6p$M)ff^CaR!ZI=k{Dw5(;dL7s`02WtrUdzZbbX?tn|H`#M3h&Qf~saVL&@ZZ13~)|azf2OA-86Pce(hbN@?GA34YPC_FM=b~&WjRbNPN=F{-<y#I{ZT!JtWD;rx3yWbUkD>^l0>zj|un57;=02StSU`Q2ndD*WeDAwxVn<jPsbzG!{IlwgmxtCiJDOsq4^4%y!0^)-?AO-u^>R^vx!PXmiIl|t6$bZf;BfhmjXb?SycnMDUJD%IY^x!dMf>F!(~mQCiBYUrs+?ZhdOQ%eTZJ@jP(lrm+Q}mcmS&c$HVVrsNYCKvr+kc>JBJ7Z0A!4lq*a^uxITDu+o<3f%=ORx0tyWs*Dmse5kl)IGCHBh!oSW%q`dJ}E4+FRZ4v>046sb99MYR~s4{L)PkNJY*}=Yk9=>WU<>p{1G#?h|Gp>VrQ{O(ZnbR~@1ZYA*OwSsaMwyoa(w#@0f0e&qAqUcb2}}l;H`_li9lsE$r~Uw%n?FoDABPHAmUt@+fkDfR(7}jmRAOo<pwB<aN<rO(pr9>V2@OCO4f#vZWV#qDj$3EhNq1KpIr1gAuO5NVHZ>ajI4Ik=BeHjKZGB!eD!yIRx1oh@TQYNnIssrQ3Vik4|APkV1eInn=Dmm2wk<Ps(D=O5zIY$ICN>*tLGiIh#ngi!z5kV)ZoKwV0#kqDGatt;meg?CYOjTdI(>ly&7pb@jAhE=C2N;VX3m2-=hXxi&QMxtMI>}8iNq_qU?0A?W3|3WovZK(4;Lbt01T4FOD`nozp-@Ph$I6jZQc#G_k4g?ItW~B5ygQ9zqKLmV@bAGd!axEa?})yGb`bfZn?w#7SdX>@3p3=kko<L^v_Z-npgg!Ka1em%F{?06DUu-G`%o4fD}`lm#<-aiEWYf+=wYcHTrWwWN_04`T|Wt(2V3w4Zxwse!C0NMhMoq-H;WZT}ju>u40EN-8#VNz>e!H<S_p@PR<F^Pf6gvCzW56RjjRSI#756ppiTjz#|&A2@_ltaZb6&(s0iRt4HKc{`4E~F(e*)$v=Eom6g`W+~FHcQ*4_p1`vL_W9f1iGJJ+!R6=rM=zrmkd1J?OPSCyfBadrkzm>lZ8RGs=#{4!;!3Q}fx65u@`{$aHP9eOf&^~f}ALgQiwt$n~L^7Zo#PRr79z?KVvP$z?2_np;B>TcSMZly_1sG84#%RE8DCf{SoCdVKI`rF><3-l}Hz0;{+T83-2X70^Kv|$po@Cu3d`5eKu=*!}^$^_%nv~fuC{S<qhq<po5^PivlD|S?@*-tlfb7`phZCysBTA;mFR()G2HXSRv^S$bG<X=l^H%07DERjT-0gz9s5X4PtF&H}Po_KNJ6CSKT1;%hsY9}`d_b$Sg55jCs^_mQU|$&CNI2TlH&Ud#H@@*_Npis4%i|@SC}Wl4Q!YE6W%diNRIFHEq^i?U=ctT>IpgzCp?s?1X=j4o+Gfn&PgYt!H_H;0oE8pGhsF_+rhQ6*?j%%@15V8~;IVNnzf)6$(=x?nlgN1HN@Xo~u*uvA!$x>yoYfi#k%?0<Xf-6LyLfNoE((LI^qz$-*hg}!n)9`nLkEdy_p)b(v{QTQYt?8z4c@N$4#;;P`Qiqair>Z5=SGPAJ{F5q0x<xMrW24joq^P3RT*fZD0b(G>yxIcSrGm1ahr%5VJe>4z#imqWjBD$r&J{ak~gpvz*J2X_DYfm+bZfM*N`4x3=w4%#)sLY*`?eqJELhLlz|&1lO6&nc*MKp&n?47q0$TW8(4|mNkX1c`N=I4`q?=zYEa5ouMNIB0v*{K$T)Yk%QtiMd|L7?I5Lb!5a&y8<j7!6%?7^j(FCKjHE3`o3me(sJV>tIr4UI>S@<rI2M8ddM+!*~wMpLP1uT)M%zdW_Le}d_((wy7!lQy0B0~~~ArfCEiZ+^0<V;{_*_I;Olv?!od0s<JI2lN!qOSe&hK956NnP%W?fv50($s^zEtjiTjq0l1L7PLvn>_T%sK6fWa=g~P9sTZ!L@$m<w~58!W~jFEqcl@UwPs~-zc+=w*&9#ZXC!;EpGc?uO6;59kE!N$-~gbz`5S_C@tI=h3LRbMR;Pl*eGY?x8bxIF^iot4D2==EV#Ia!>Yu|L%=1(uYl_}aw5JQMzx(Snw#e4e#2x;NoPpN#aOqK1y+|<_%=}aKFnQ!hx0DzCTs?{xAChV#62{4`LJAT?jAG`ZvOXZj7vw5I;CjJuuy~<+RU&_u%;>RumUPhLP8!-Ky!%Jg^(}r}*b+y7&Ad`dGC0?nuarlc)k4hzn7IoHCjr=UAH<#tDV<lmrR--%!>v>~E>{WV)@E9a_vo1rs~-(i16J?Fm<;!dv})--HW{q6L8_|(@1RtbE%ez>dl^fw#`MTZj0hksK$83wWL#vP`=7vD5qL}1wj8QE$(&Oum%4px@zRM-i#p_x0MR|E1?q-FDm`RMlEKS)d%2lS8V|e_T_TI4)49Sa-hZ=2XQ{$=rS0D-F<x3_WP47rEZ5DijGtLU1YW?^k;*fe%Z)(0`#v<V8k@vtV9ecF>a>wb`T=r>J4q4t0g9D)si3;BnP~<^;`EhoEVURMvQ840=H))PPz!w>Q@!ho^VA-STad}&O@Kvk$DHw86W~wSlw~#zlI_b*TfCS7LZDwkpsvV7J&1Kc`NSPbz-yBT=-MC<{-p0_p-*6wFg~jo<X03^MQs|*hZjMx_Wpd}AQjw!(N+)~@cginh~s+i>rAQ22QQm(%)$eM-{bb1$X<WZi(0JT+XRc^A)@;X%(0!XT8e+ia$cZzs%>R}PIH<0x1;+tqu|}VpjZDW=VgH$trRnoo{9||^9yah+<BdV7`!nNeo2!hc%Se`(M2b=-&VW7s77{e8#1jzDG~kT$!i%mGKYCy|3asn4yFN78%-C%aE-IMQHAt`h+XuEmKuzSKl2n#`GiYgdo$EbA)iO`a-70c<dQpZ<m_hC@2fgu6uLA)^`Y~mP7oCpe`_ws1?x43QcW)@%&`=f+ya-&K*}E70kxQ#Vk&^ZF>QkI;80zLH#gpyRHKp=!XGi{s|<ISTU*E~|0B<ytc7|E3EKT4mBP@2{XDf@-F>kKueyXX+oeWM+}T}<W}ic~+58;3g9$pjgL@`ZiENdf3rS&xyQVqKB{w02G@c!TIQ9hZt)P*~QxsA)rzYWGx2Zktp%Md9ee8Nx4BBdlgSR#oihmeMp+mVS2oupOw26gMJ2aNq;Il*RLmy@6OwfS%cmihNVeK|e0CD_<hXp|Rr$!KeTsygW_7ng7#(+$jiacgZh$Lz;^K5bsbI!`(i9)CMuZO!E6o<B+)tSMLIUfrW4CC8y<y!=-9gTs}gy)dv73<r8qdHu9`^dsIxe5csU`sPT42028J18r_m5N{l1Q+?NfXV2g3W$(MXxQluGVBJY+^N)_%1rRHF_iynvz3&Rexo5fdwP)xViL>i;abiiO>$o<8cdy7L4E_VC}4xtAm<q}a4pu9K7bVjvUBVePt%<r>DK-cOhWyDb;n%2sPH274!^h9-?@Dxr-5LjVWik#TTnTfiL%lGP+7&ml_iuhiMC={4Xajb{VpWut`BJlDnQ+vv6+v>oInJxLk^Q6-!_Q(*#3zo>!g>Uztqcv{N^ckT$9o~$|JwX%@pN<v6Y2A3pi$5eP6QRya||&P^Sy;CUqvot_J<6=nsc@96-<h78?z0Q%6(AvRL%xovkAE;4l86X(;~j8LF+b^<|tM;i{ZapHe7X{Gzv4^*{}&Qp=U}GCy-fp58;pob1ybP{h+1&~+E7Ti&rzT$vK;CRdyeNusl_?4=Q38IB287+83oh9B$R)|t2lrvXj!1r-8M<GlMjCwS8fzq69b#%6Eyk6>^g1wo2X&jYRNd)*C{6-~16=BcWe9tm0oCNb~XA^4`V%%a?NiAa!E>p8mRgqbM?i~Z+dI6qQyFbs6>D-NDFCpmyErY1aIyEeerT+k#h=NWJE9(vZ5Mm;K{EIevz(gwPWQF#@24z)@{>ytn4iaR6r(MbB0!f-S4JYz0ir{YswrG{^^R>bkR_3kbw&;qBbU`&XZy`Oh(&J~s-6C$MIQ!C4rHc;G5)QmATUt+MAJA>9_h)D(<J{49D|HHF1dNcC0{aWxz8sy)t#de^p@bmbRlc;#{7wX_HdI$gk{(&}IA{VikI{F`JH*R1{EkX)bpt2TbT859G=xV0giWY|05xAz{h@Ae+bPPY+kWn(0eI69<);me{m)&UfZDuu#Lq9b~rOJaFK`fQ!AR=gUJa)1SnL*6w=6fb2GAy&?%+Cq%TQubm7hOC0=vvB?uB~s^PZ)*2g-mCF$K#d0q66*<%l?GXVmdtjDZXfiMAP}pJLOWA3_M*YmT#hpT~F%EbbDG5+Wu6Z8jCE6^>kpi#FLBDvG)qEo|Ldhp+esyL-#mMolkE!M<E-0xmI@ybAWaZR8=_`H0_Q(wA&u^*+Kr`YBM=oHVFX$f!e;K#|(^T)b|YYCy(A!Od=r`!@y(#a>djdJ*%H=#t%83yxuZ}S=)z(9wj4Khq>>pB0`BZ?XZWm&@T_rcXVw?zIx0P^zRYgE}icH?$NbNa5H|RAU^7xMKNnabv^QMMIT_L&r%M{dch2?Vi4{~OKLu8My^W+qx~3Y?k}uhD|YK8UOb64nyj?pd@<SS1k!O^6Ps6X3#yP<fOL$}B*zJnj`SmG0R0ddZ^i(+V)E0B4GSp(;O_@==n9Ik&9o>s`-F9=cehMOOT<^t$amtOfbCpi6FzImb2Fa)Z7Tnz<86biNGWDFhN%Vm<wx&iHy>L|G>bN6d$#nh)#=?LR;~<_Le8o3sl|~mD+Q!7`O-eDf5N2n%gvP98Q;E7ne$ig3Y-&6v%wWkdHS)&1_u;*##2z!9`R=Qi+FcL$b6D$_Yc^OpAPalz{nfshvaJRH7hXz?q=+WTy`&&t{w`dVuOoruwF0;i=}~r(J*mXp~X_vjrmNnB2-Pk3DAH()G&v-Q0E9ilIdnhWJE3VMFX<OqNjUD$jR1nWV1gViiX}({4=Zo8qy2`Wy|YKVhHLKOu4;iu1V6_b1H~K_swM;ENs!oM~@$WBJ`b3uWe`pd-v&4CiR9dLct!q{{+9YE)l88AzSnh9pIqnomjMiE@dOqiu282cw~!q?s`BYVkAi0TxY7>ugxzGViAp<!2Wm9EakHF|4jp;yroL9cKqq7p2o2_x*fvtfxge%jY3`r>60kvj<Uj3v|G$b08@W(GEPAS9szZ1@M&XF8hPsCYE?O8Oh*8AR!SiN*A6ZKNdPNh<v<l^1!5>3Rh#VAWFt++oKgD!p)L;uKL9@fK>#i2K5e&Pr2JdpH8bDYJ=K#vS3Z4DYHgMU1|6w6XUqyNtonwu<4B?O#6gV*U(rJ8v5rEvq=fvG#JKYsGz5!t{J#CEJLlendV=Q{H%GXBZ*LlQ?c3aId_VtC-&Tjfo#!nQwY%9}c-xoAaEFo@+|@4b5+^B9QJ=C~it8qMHxuTXF1bcy0hOu&hG5uMBLv$D8zAa(F|@3lbFN;&4wy?Q<>J|Yiv0$_=qkPIvMuA<`+W1<)9~Fq3$-etSDKaCSJzw6YKpd0t#7#jfSGb^+5cwdN1{wAV$VlN>{BGb@;|3?QWB)9+S*S!61AqV90b3C(Z`5&5t9Ui61>vIM`<@&(FV&)Qp-G(av>*EJE!0S=$jTjs8t2l)+r&LcJ=`JKv~LNH3Plspl+>&#d>u36FYrxd+YTVIEGL0=6)uq)0A*pBj=MaWEZUl#Yb4=7~gV7Q{hrfDD2Ry5M`X3n>KPcRMjTaWEX&4=2TC3>GOg4@=g#7f`geQ&JuTtQ2;@}z%Db3cSz>8VXS~}P?_FOg!M}w_>Tw>P@utAnH&#t4hRI?b?g2p>c2I+rC!Zd456`HdC|L<Qh=e4M(=Jb^IjOeqa0TpK->#fd*BVmJ=hNaY!9PM`~T@>Nv=D8Tc^r|IlfzBl5~u<CipLi9V&RU65P+RlbZ%!`pc~~sgkc5L^u@y{EVC4JR~`T$YmgM2DuW<#m#b{+p_!3s5a<{5gTbH334oSYyPPgMYl#h!l?QzdMT2e?_owvd4&30B74u6wAK(-d|9rJhKXRSmD22Wgo|TpIEQ%D0lbe!`n#G0lcmw(tMVGnH6<=PspP82mo*MQ#6StcjTjsP@CBUQk*eLn5CnhjmON?-AQen#+B-zHb0LaTb~mcnwdqVv8%AjPTacF27)ZuF0#=orHFrEKS5x)tM6<_Exy&6z>53~!QBrk}*+usr5y;Ix;Wa2ajn7Q^LeyDRBZ4HW%8UzjQj#LV*u-ciw_o;?CVGcSCzxj|S?W5A*f4lwvET?nNiB{DW3Q;r**oxOZUIzrPG#ASAhw{}R0C-ANSij|T+WEDUWs{gT<(i8KW(wKU2mL1SuuN>yWWs_Fg*+vhkRlgoHowd(Lrgbpj>1iHXX@wx;i6(SikajJWN*rzD|VD^l^hZEH=jnnc;MWZci;l4)e3MLpW7^;*0B9#NbPjz7TxT(u^AwS!6n7@XQ(cA@XBO*}Fvrb59vDi+1DOSK_KRbF)rcz>3bUYE!f>9$e3nVxQVIG~}!05f}j;v`}5C#8_3Z2L+y8Xe6?ZW=c$c8iZ_49?`B!K~Pu1iTr$Hh~fQPIo>z=2KPj;A?(P{HnfSm1zXq{;b|_A8e~;nAN{QmCTb<6RLl$f5b0XXzNlDO8?z=U86r@rdNVmgw}ohKX?p9O_`t5akF!-dmv%s!{1v*PJ4T$pz@BUk6?#Vr5Kol=NZs~<lGe8Uq1g4Hy5N-2on0AnaBlyjf{e-pbSBd#I8cdY#`kJftTQ=DRaJXP!XE)izqPj42N!R&+7o%;oa?B-WWGhaQ#`;2%^m)@-O@#WL5;VX*wj*PoU>;Px?U2U#tZLT^dsLW6ua=rE!dD@ZqQZ$b8h;3)?v%bAMu_}wR4D};sNxa0kJIVOA%8n&GRvN0Gun|X7zvpT8A&=QsbT63-;+|D`@7xpOrq(Tq*@NgobrzEEmjZkdu<j=|8_`4F_9FTIHg98v!)bIlwNdxhj^uhIjxKS{V=HU`@|S9dBEcRt6e@foT9Xp*~#gz{D6qhSs`q_XeO<m#2FCrhn<8Q6Rtho+3*?NR9m$19<Fhh@&t$ab#sa4;YI725dmu&XJ6vvPB34lhSE622jA;@lDMFw~s^xUeci#c_NWi;_W<BdcvixMv1krKetYdbE%p_2_~mc^PY*K5Z|`i+fc{;-w?Hk;u`*;-uk?Tsx;3La&-z;t@^K51a{AmcTd_Swf<nt0L7!^MYhm7<f6LhEuRuuRCq%W4S(L4Bc@?xC~(V2yEaij)_qO}yiMg64`D2Hs@<4Pi^Ft1iaKxLhwKX8xMedR*x*pnfeu6(QBaJWq+Yek)a!TZb>+R!uvju=8$?#apfTfVHQ|QG)8HcZ+SgDLHOf(MOd|^Qi8=6ph%mTpvOStK^W(Y7zcTdpT1+v9*t=nbA(=boxOyW-2iC>qM7@dbVBYNm|2RA_G=Q)0&{YH!ZIMmz#Ej-->k3MdQb(Hd>sT0g-Feqrw8A1}T1IUEGulO^ISr^yG@o<^7y7L&HoRrh_lU|MFX--$M9X#ZZy76TN|d{jBuktu#35NhNXJ3!LO9+UFMm1QF9e}?<?G1q>2&&@(f$=;lC82x04BN!jTZ_2Y@MmWR{;u*iPhbl6pwp`hy%TCjnc#oBsK$RkeS(x7nQn2sSZv>^z!!r`OR;5(<s}`1V|hyM`cUENhMJO5TZ~f{`!uinBcWlj;w=ZcPqvXr-kY5F28sd-4Y^R2wYY0%J;H(=4LQ#ndjvQQdUuSSJa9v+;GNv@-xNg+#PVl@XL_ll>B;jROH(3!Exm<c>g%}$+j9kj{Ef6*tMN5YlZq~(f+0IX4l2HtI!Mp)CwZJ8qgIq%@Qhl$4isUbZdjZS;)tBJ})I&Zk1jzVya?xh!h$d4k(4>zO-y_sOCe+=n10Dt0ZeCKN^gR>5m#T{W#Vl<<^)-;%!#@6dY$1l>laZ5_$5Ls)#x+n=AvFAO{Em3IcP};eRjwicr*CV+HJtD>`)ZGWf2E6tkW<vl)=`M8pd$A401O>_MiN?;Q3Q3%V%4(<)x>={u?dY3mccIGB<*U?W=EOX3JpyD9CD<J7czW#S?Dz(c25lRK-%2(S{o1)ya4tHQP)k&y=sd{=`76eR%Sjw~H8aobQoTFsp1V!W&AVt3Fh+fAh1O8kC07_?9@o4>wD<N0<RB+c3(32DYJ=$r~z6~pl8INvuZoXN@9W8-+6_hFd1ZdHBVyNp}5*N1CnbPYb;Yw*m3O<Rn2ESdkllJ%LtY+o+7+sf?vwYK$i{0xI7BrHG<;#td)FjDw9qP75DdsYfl!hu1;NevDJg^r_ulm*b3;-i~9mkLEak>o)t3IGHXba@s_C&8ovfr-4qDw||DDDzi?RaU5mn*&EcP{-HKCSXRN)<A{g&k6M5V!tRPbY5h3x;vqyQ-w<ZRRACI5;`B`xY*^D4G8g+neG`_nWlyK4i`<^3`~UV6NQn?gbreNaqnD>(ikryWGPjc!*Cp430LmXij#=g#EJa4%~TFmS2nr}!PI{|w6>@%n30r%p{0b%a>JqT($V==NQCZsg?E`Bnxt;7k77SRV-3bK^iGPyrcqSd=pi1$MbN0=E~&U&5M*d5g5~Q|%0pp65HI-^q;`!<hXg@vSH?)FF1Ou>L);+n#G+GRqh_)!dhwA@wTmxhU#e%A4Jmm%OJo<6SDSZ?p1}$yvf8eS+ByO?CFL2RWR-NM#3U@E<OUK(b10)Hl}MeKyI6ml$+wWv;OKwE*MAf_s~-`x1RWHE@!2n|F-_)-$A&^RnWyrr!q@P~bCEBh2v0<V_JczgYpSBUtSTuRK(`4@f^6u{@(-7R5f!AUbTu?I%>CBNmLn<?LT+<I0U)@UH&SGFWh5|0W72}I`<~I7m2F4(N->ljm;`Si8f7O5=F}l<zM}C#>TqSE(=Kh!(9d#s*X_v}!PE`^O74Rwq2=H@BZoI>BS2+XJ>{eYJ}J&h0&xqC;=@V|p(!VGVB{CX%j&OyRbi^=<4~|h;jiMl4bEV6>0RozqhD+3H4zIbA~Qj`A~N}>VY686TJX*n7k30b+YHloH(<?IpBbu#F}dlc4ZMbiVmbjKf9HP!yuip$dc@MieOVQ4&2=z{2$yLqGBS|n++uX#iQMtWh79LMQ8Qe98>|zvzBjDuP1l&B3qG~1DkhRu!$R}h9xm7bG{U({^BS$OE1)wXLF%g=YgKe%LiE#nKdeDA))555S#TcY3zubX3cC>aaHcD(<5107o0k<qk;q>lZy+q>6@Sm`u_NEfD>lWZn|nU>HkSY*IQ$`*DiN%MJZxY+GK~`pg~LLWiWclfb<5vGoawU8KS8JEdp-?SOSWO5VX=gB{Z|q3=#JuorC5NBB229#<bWOiLVY|i-i4O<`DGzkhTB|<hHwQY3{@RJQv9rWuCrs2k}wdzwTqG`*mb}*Tc)WPIc~4&#NVVg5sDO6%e|y;Zr)2*${GZPbIyoxRc!*umxVzrz(H1vKG1XcUlFy24N%cCH^6nH2L=(;TzAR~jBFL}{3_$8lV@(0^l>9nJ6lXPoA=G^R1`05fM6FTDdpx;U$9xd@Sfp(SLwn+?AEBoVZn0I%4XYPKp|sMRR^SppKypq<v9m3alI8XMIJO3H*23=6bG)d&nI-k0lXssMj}TPuxU9*45B*^rkzSDlT0Zk-*1?zLI6PkK>!Jozy#mmplDMt3?>{P96>yRf*E9YNu-<z6`2g*Q1zcEF6&dorW=mvjO(nF^hPPPEB9$KJFzTM(8{sLy)Q$Z<2uUs&M4MI@p`8cuaV1X+B&|^YZkgxW`w>Nay5dns;Y`p)ht~7N3+_DIT103pcpImIvB|C{ljug1_ou25HFRqr+0DA{#A7V>e85R>>>`tniS#jclgNsRED!cqfcsrvKe)YqL_>gXAle+yqKr3f&hehc-Azn^)<;}cNGf@of;`bYMu96KfI%kA+d-=({Mv}vJBH1Au**`-B4uIjut+AbxHpc)kwxw%R|InN^FbL*7VCKc)DzXiLBAFmDL*25Ftnz!ze^SMDl35WTAnxYX?+h038^XB49geQ=(vBmvMe)0ho1fATa>M^Y1i9z;(m0towBO#DL|0G!IM(?7x&&A^eZwbBwk4l3FBa550K+$Lo2hQSKzvmQU-vx9QySm}qJeWTA4>eTcv(8$*Glc)X+dpwF1ti4uxT;jkalfII%rwtqWEB1E7CiG_=lJX-<8Yvrzq|0{WjE~@ntqsB?Jc9Pan<o|EElt=)R5*-Fp1pcM<FKR#7nnCre4^}BP8k5eQcp{OvZ-TgRYm{kKqo0MnUQ(tO!<~jRH2;63RRzcd7H?{D>5p4cmm=x-Pp$32#_0mfddmIjUo%&e#AEOqbY~W>F_lKl{pg`ZduG`T+1l{5UZ->r@kE!L5s{U28C<1=k|*w79)4XfYkukVySZg!6O>sbw<0&G>Amz@FkdMd?n(1yQbLgt6T-gIRiw!=eqC&Xy82|QXovb{oW%E2^JrGK74~+u)7w4}5HxL@&{VHa6TUC?cE}q_VF6DQYt6zby5lsgOUy8@4WcdCX@UXbL;!;tLJ$GPwv=4UbEAlu21!<nA}y}ds=b2b-7_*QJ*tdQAu@mh(*(V&zf(o#83^DrDUNt~fg*4OkwpAzdPa>Hi06sG0zz%<pD;W~GBOkfkokOo)ZFec|4t=hiAhJExP7wYCiZikvn*)a2fV^P2jdP7fJPP_KvWzk{D#DV8V+&8&R>dQM|EUzpP@qUy1SD}`r^S390?_^B|fmv(!LM3=K7TAi;vF<tjm%dq~99Og`vqfCDVvtzCDiTIZ8<Js{<+}X|%cIEuXS=@u1<!EPY4}b9GYBVDP~_n+GTC#6TCMsNuJiw(OugC`d?S`?R^g9C^yRu73p}JMY5S8!l`^H9H}LS$QH!6X_o!6c*>mzy?XxUyGLF)>SF?M)(GS`|P3FMEuB(d9cXxtyAwdjx7w?-bpV&5%$gaMV1c_s`5VGlu|yl8`+6Y=u$k$Q`}pzWNL2DTl^jbxR1wuqT5OzLuge5m=A6(h`oJki$uyi`Z{&cbgpN{N3oyzeFc+^!G!!)7OuCT#uKiU%~Nr3O#9K=Ie$+{iINfA$N*Z@=oc7pD@t;ZU>FDmG(V)IC+uAj5s9?^|9{?m0d)a%0aUrU9?F8X7)vPCb`cWJYbfCwQ8YW(zDBP2gI_-M5PFrYtQ&U;S9^q^yrVcJti|*XA<|0C&CI9V3O1{56Aymuhk2GLz;INPpf)II^$AS*>K?x>bg_^NC3zT4&=ug~lWkpMo{>e^9V(`QtOURY01#jR*QfxY05kzT05u6i1hFikQQ`H_`JhkQOka=f=)-J)xcw9C*gHkTo6E?<BHk)_u*_s+v`3>M@hS9kkr9Qy6&GfF$Hfl)3<m~(5CusfLKxAKFZP&?D|GK^?oY*bbL|v6h%X|&c{Bv01QiNFJ$!1x4y%OKkFdyM5#MLL$t57|BD4(!&u~^);J+AT_y|)>+RHS;3^D2)>^!=Z5ZvZ5o?VXcpdq*+cR~<{>s3HUjk!OnYy%exp~?edScEx(H8!*oIH2fkVfa|D2|cGLWrj--tq3At77f)sx>(1dpNWo?ns65+*bIJv0j*K#W+7r7CnM;)cofxLusj?hqYDjADe7lGyt~;{Ii?X4Y&}y{rfZAV@J#0!c`VEvqBR7?tP-sRg;QN9IQ@ijA(bbgp8XnXR!mq!$cXZo1WAgNt&HiA(C8CbKyuL@8khtk0-=%-M%sjTpJ@q4k5W2~@{=8GHG~R9L~eIvL_)aN$lnN@bYx_)!%e%y^~pHj%y9>Y*%q88@(>#DNEjQMdZf+$g^7u8L}kv%^=gC-r<>ho{a`j4tS%NCB&@Qt1%fn2kA=AehI&L<BN62gjg2pY46|m0rkz4i9EOE)V%IPJ+Q&xo5hWBS2|-H;rB@&*2^7Qp4+;xsE)qK^xb5R6136PCQ3Ip2EwbKs00TVl2xShuLS;6b!Da1lOT!Jy)Q1zAGnkAR7VM%t8zN!)0-;5=_18aYj>=+U0%h{D!chogad#JQI531Gpuj%32gEq6p{9btVXo{e7n2q*UFiJsuyLLN<XoU!?5nfFwjPS4K@DdR!$hcrkuMqv>m8)RPH_0}QHTc{df${y7<w6<VKY++S1iq)#O!Y$ad0jSvK+Z=|3@=tLC9laj~{*u@rZHAkk(!R0u&;C5b4LZIB^;{NmPc)Kbk)D$S@Xjs0@cV4E#!X_8ub-LOn)VpUL5{aitI%!b4z0XyNS0{)Y&|Ed+;B4?*igj}tl;<*_k@oys9D`HtYMqA|PAmCh&<|1TFvg%EQe6A6||ITJ#m4VpkAj!_^%W+Wy}D#s>Lh|$6xV?tQeyhxm6LWsps6Ebo_Sa~^Rq0Z577+!{3!S_fX7a{%<R9lS&H~if5aZooy%ME3aQ^apV+<cnF9K(bc57mPRO@^dbD1ys66cG*g`f!xhC6v~LDMuk$EGWZ=I2ER_9fLs)mcNLXu1Lf5G$;>RF#JWJFtc!j+z5&$IP#eb$9Fl3pv?IQMEn~Ivz1Q>Lc&~hTwHk(7m4W4iWwrJVVXz1v^SNfpkO<=#Ynyc{bn9(!oUs#-GvF05;?n=a63^9JB;yyTN(<Nirf``szhS&!#5M1Efa*@Y~;UmtV2AECsQ_muj*?6W0W&=Vi*{-MuDp!F8V`*ql0vj1TIIBH&~SjxvCZ6^R%MN5+9_?Bbbq182EoOMea>R0us|Wx=)R*4PsVTf7A{m6O0IDTkvXxB0TItCN~~pW{Cws6EYE5NqK8fjHh*Dvep_HLuK}cO*8`e;gT~%Nn0j@h>HoKU9%cuJhM@lhBfc76buug1&)pgi@<vl?&8f29tacq4N?_?n23$XSKNbqE;LV(gx~UwfT&!dJkLQd7xMslcsF6fKc~@&%{HN#v{8&)Z`Msu7<Pf*MWQhuF?@+A)bK!o4=NhS*~dJqxpG5P%#O@7G$aIrCg02*V>J<?4RZGR{`2ifBtn>pyLlLaA;Maaeg3IGVJ965rUb<)qtp%o<?XiF4huoq1AGZDIMX2(qMkYKBAWV-9}7Y|icF}4E3VGoBvY0NFi0SX!f~LAa#cE1!wr%N3#H?56by@k10f1QLjW)UAQ+M<A_N2g065xIaRT^wWJ&vUA;k${FM=9&ydtU|W?q@(nlWF2`5~%wP$b^Z|2i@bCg3bx@VVW4ncVzD!g8_Ad-pp}UQfFp1au1^)Iys+n85gYyYxRs%*$Pa7bY56B@#D}P%_-wTrRfjOTcsvc*)yVNT-MbYW!d|wG4ePV#mLxFhvwW3N4DcphSV##Fw*f=$Z^8D&p<NBZL55rYz<@p@Y@}4R+wUMk14eTB_vm8vudnof7cb*YDT|nZE)eOuZUSn6klXU=mv%tpR|T@Vis**5Pk?Chs3x#=`p%=C^!BE?MVX?PNxt(G9#ZuKg~gh1~k!q8A8J&JZ;5t6oqUFlBN?N%dpGT?gQ^AQLc7e@vpvp==ZDaPFq<Gn4q~;Q2l^<r)0bIiOd|<pNh^oR!sxEV!!m`k~52lUSoHy@-=7#bRC;=(sZ>3}TQ7SF&lFu7)H^6+IUiTDEn|YRga!lJ|rJJ~_Dt)L3mZGAuv`4+ix>-%J8&kR`L<2#F1wV!5&uw3L;=KW@1?tyLFFB^IHegGW4-7C<xa=l#QrkqPoLF$3UQcgmdoHaMWQu+P2FOL<t>COsN?v5s7Z@Q-Cm>~Ca$>4id=M9{fqeTU#_;|DrdYvd7A>QC}~1|qlJn~Poy5zoWd{hcL*gonKLUA`+Q9aRNPym<)hlNM`=0z4RNldyfG*R*~tT<>8%gBp(|pA))6=uov;_e41l^C2tbX(;uy`dhVZ{oZX`<zbIvF8;-FXKbM6PJ94|feWJ+ViTonh#lXm$@XJSfU0?clV$aRx3j-&PE|6=cgyIMtWmRz>j8aB)e3zB8xOAqWNJ!WNje;3G&&r27^7pY&r<zi95EJL-epy&7I(nC#T7&^U%?0(au%fiolNp7bWTD}RoTY>)2L#WFxG^lKso{}-qrA#!^pFT_ipD3`L=}t>~1DxWFAfekmO2pBv4AJ-x|`nt(XedK4P!S9D7;bSzut`d_v|oHvvQG^9Ogfd9r^s##s?g4V+25Kz$D<p9R+YRhbMn(O+Vg<sK4s?Z_Rcg;@ng(_+Za1KgCsY#W?f;1Fg*Z?5d!ak%mYWY2B-1n_V$rQ*SlZD25fbsFcP_HE5~<lvQ_prp7wP9SM^R;49iUos|ApP0vo%Q|76s8@EC0@vdOq?3qeycgVw3ufGcp;v)gHg9Hf(*U{jkW0rO&B7S<D2%F0G_rlkV7uvl5#iLJnmz72B1a@VM@2a1wsnUFXv-&rdm}2DoEe`XPsA9v*IgokxX+H*jCK%T&!)!Dlhp4N7*g4+nN40(wakUeDd@^UO^X+}KaMOIPMlv_iN(%DM5xy88wVn1KY)BIoh+kDcH`D<V-fp$d@m}_{UOOnr$P`}a<`?zL+Po*Z7QX8io#dZqTqB`0*G>#ivYU53>8U%Bz6GQKrT3}Aa&f10Hq<Tqp%9V{l90_9Q5RmVyqhFthz<em`1`bI9>`f3VUX<*gX0rZ+oHd^ecPGu@gnjBJqK*xH)SV_pWtI2u6>crL~u`=AWDhYKxgK1J+|@fF-M&^=IfhMXNn&TmxFIT)WDD(P3wV?IF(|rjDh^ZbFUP#Pf0mFUG|LYvS`DEpw&md!bt$zWde7t}SHi&;@QQ@NP%8EKei@naP2PR_FW9SRXAfFVcu?jZkk-Z)rW#8r@-o*B-{nI!{P1v!pWuP?+>6lGX)2J%EHyLYdR1>4x0p;dkaL$*F|#%zB9STXo|&I1ELzqm}lELPxE(m-#v&$=~H8&9{4tI@OlU4fCGN_XGWiObHOcET=wRkrSqL690VJHTV<=dRP-$dGFjsu>kmb$PPp04s;R|^fqCfD35;zWAd>q`R0L)0A)vH=Xr9zOes$TOIr%RgQUVTJi_jq7O&fL9fXwM0k(kAPpW9gn^q!%HDJ15HF2X90MKQ(^aT&)`SD#@KfL55coRtKdcqIlku$&vp<+Z$o-S*WygQ{I>GeRy=vK3B428CwPAt8&VvL*HAr~DTPl2<|_$pySlBB|BUx@pNA=V{c-JjiU+Qwkn{s^+(KTI|P<bGRC$Aks@v+Q}FGPGh-b>P)kIzi0la`_M{!%&lF8xl~+6JMDz1=SaIW9Q$bw<*>)nUm3r_cX@*2!*dHDlzUK<B&kVP0B-=+9~d_NeT88>eBtK-j$L<2V%OrZ|U7T$X|$8KeYSzxzyJzGzcYk>_qsCy4rWd^FcCX0|+@)VXEIJ^@A?8QZb9&j>XJJW8-BDrb1?*BgYsp484>i*6NYZhpdmA9;J>6<e5II;ld1tv@w)2k`!hKuZvnj>J;(AVJ~3%JIP}C?}D{i>jkr4uc+h#{BW^%ygSebXHfN*dNboNAZzR)UH6Mhx4oT13e<9Hw@Dm>+Qju`BU+5|&at~Y`v^EV{;gxREa`Vma2h`8OM<ESBgCf+)1${gx?h<^Sogkn(77G`<&Bz47Jt^}iW%v-Kg&2mi18<iD?XM&!W_}v7s(Vw>z4L7XY%%4je41#zwioe5YDw0Y_Ecqy~z%ZEE%xiO?^04m!>Q91`3wykBt4}f`PkplJSF1)Bl90DOMr-XVUf2#7+2raj-r<ZDIHX-mwk`(GNLcEOaRFMJYk3(xeLHL>-R(kM4ca_Z+WAM`fk_cWc3);zs`ZVFWx^E{oKKba&<^asLIo!bk1n`?MA<QOY)BzmCGaYOI~NjQNwo#~&QS0gcsM=>M4hdxWZ2L9PJ=%~LHu00Rt|fF90=XNSSg{=0=6RJIl5R!VF|4J8XjaJOzR^Z)-dTurod3hdi@j|n^r8p(L#VLh(!tQy|xOt>aem)0n?G~rSd#^`A3C_s$V!Q&F2zvkzJS3Tzopv+1FTK{%NzA{Mj)jt*ScUudm4cwP-8>txp!B@N7(DvR>L<4%3G6vNvgB#aX+Og{I*Be#KQd@}oH&u!_H^D?#eO(vZg+&jrJTRyKcxH%-d#eEVzlT3>$ofdIFdm`RYfAGIW`yJti+`pA>jMZ-jlT`ciJl=_LlA)mXeTwmU%;svZ3lo!w=@C?X=jEkM!vy>)YJ=wuKriv^c)J{RaXarz@W%#m)brfKWe|TqJ|=o@?1ddAIn2j0s2GoF3BHOEg<xr%s+6REbMDR(>i)un=rZ%SO_p58=G@%_!vZ~V?i1a>0%bBFkGwX%Uc2yd-qG+&#Q6OjuXq?E&$RIZ+N{y#j5-VR{OP97)}?&=jqs^BT+;6?=;Oe*wdl@Ni@rnbv4?rCT;%3(3~z{`q@p%K5NhD4X@rOr0*E_Qym2!Fy^z8*H_G2_=t&jdmKWZI-lCLOQRXq76|ZKCnup6QiSOup$;Ibg>b5l)KGxUy29JtlZ=VEehz+ifcjo*XkH%C^!+OF-YtovxlBt2NMePXgx-6lAt?_pSKAh1i)g$YNt2D?#kmn&Jj6guJl?lt4Po!njpBAQo9J#4)^{ylFO80|phMs*l9<|}8;#r+s>1+2Z3VzZZ>nzViR;ikW9<0+_SjLx-}`tuU+A8<An(~l3k2Zgm?@{XOfGrfIq`b;iH5md`XQkPAVCow)@3X&TBmh9VxyC<Z2A>SE_tHL@@Jk5d6m=}Fl<w0iGjp*D2P~A6&?^5MR>x)&$gKI_$4yA9sC-AYJvg{k1%~Fvu0!&&%sU89-~uG3MWr36_Xw%nFYyRt-~P$Z})j;%?n^7w{SY;ZMY~qgEKA-^qhu2FKnrobTCzmCNV4YaDEdJ&zvjKikoW~(N0BAeD;m6bG)du5nkq_%LhJl5L)4t0VIDzXs*XRE@xi+tcMf?BM?f2RGGQh{);QYuV}587361#ory*(S=3@!N{$C-49XEVKUB#P7HxK!_oE4$`x%j01UFh_mg#gM=K-|v<eKbgH6t?dK8lz@P+stsmHtDGFqvKW@nAWmMJxYbayiXr{x9;5U|zIvKro{}O4nFc%Yew}V^~Ikx@<xDj6WO6${B<!56X;NmXBEtE30@LA=Ve_AfD)%lQD&!c_+9Y?eV}FGcl(ND>6rTV0hgi+2M+|8--3xA6j!Z^PUSs$b!;&6Q*xmIk?E*G3y<jX`p8~*r0cbC$#s<3>LQY2xlmBgfcf{hniN|vajHTOoj$+n$8AW4{)MGjeO?&*9gaB$;glAwp9r^jVROv-=|#N@mUx$B2%|>P7n$F^#CpF8-*>KO*mf2PJhL4>PhIsZd`a3$;05mSdO&$*%(GSTub>UPa9YZ`qXZnO)UkG?Y(F1rN0xH*LixTW>IIkbx__tK(IkmY~H>TWv8i2x#>R8<-{_gc&8F4<s(~W0OgV(bnA3!eV=iDM62a;xwvE7k8-pIjX;QVa-xXg4^gA(MX1GNGhxiAmGE~aWP@3jiEi$?b2urnFFBqHQL+E&Ev57KnIg3>k|-Jp<Rm}FnN+JUT*9)CrtW(|u8KkYLLa*ef#?fU;X-4q5XYczjcwjK#bIL9?{N<|91Ku=944tXZKlB`r(tnBiJKm#McqDbkm91cY_)@SIbyQJ=B7lv-$6rlbyiCER?u!rF7Rl%n}hJhtx2&*%zEvN;|E#m-y>jIY|1HknY|ai4C_bUvX#kWJm0*tkT8K|ZAl{S=ZxVzzX6>qLRu3sIyV=+aRXi9_Z|;g2(m2*Rc>Y{2F<xcI$ddo&uIr~nHVAxXe~<9tlS9SA_?^2<0uvT1q%#_92?~$YIMbxF1NuSmc_jU(%*_I6?lqvU916G4Cr%j!IT$bqWi+7Hdmc!5XGF~Z`V@rdb#EnL!T)H2>Z!3k)mA6e*#Rk?PdAJ#|u8_?Ij_zA(r`9LLwN6c__I!OG9L<;nYbSZp0P|1c|$4c%3{T8QQa&`Oe)=7?0Sh&ETli)YnLA&pMV|P$6{^j;qQU$4dCc?b?(qUq7*v*OfpTc!_?RF@5*K`$+1FPwY-Lc9bKO@8n64b5VIH@n*mW&sgY>Z+gX3f>IIRrMzO4&R*>R{mb>1bS!42M2S;;rN=NtDLaxH#paa~z%iXyI)Ya_sfl#5d7RaBlX%~7FV3YvAuV?G_I?4Hy5-5*_D&sAmwcMt(TXQP=_dN5Q({x!)n0f1T*WRswvF1^w!l0R%eO%%kcwOXuvT<tEl*@31j~jgOt=MSd!zxC2LVrtwRpu$z6z~l5tvLR_y)%i9`3Xn07E}<DSv=+-$K_U>>#4|TV2eP;gvgcDa|Err@4&j<RDDWIzG?>%V=yl4qs>+?bQ<AXW}{(j(rJ%m=LfeCkH`YGk}(;on?~>{lzo@nhT4ar?&mfR$Kz97ny<0Nck{VpLiIB*BnJqncWSLy>w^*3X~@zh3%B|VihbR0u4?1P8BHzf*wN~C0wrAp(hNqvxOrpr|Hgh>lnLZG%SP9hDr$tpKf;})PpU(gF~SrS88$wA%)^?CI9p|Kp(%>t=a=_+E3Nw#TV1U7h)QA^Hp82TH+Kw_g)TLA<XX%3Kec=<*q^vR@#rKo`q`We|&P2`9_9PN*WFIWL6Y&xu)*~xa>(Q+U)CLaG5hPAaf%C58#ft2)$<1@&)Q39)X`G`r~jRkl3)}`$@yV{;<k)$*TmEHj``$4%Uo}xMpFi`pcl;4Wr-wLbi5~7?ReWIG4oEGpD8h;2n5s4EHiFz<0>oo|HhakWKF;l!b-DJC9ovZFMsTMEtFFlIHCfad^i?-TA53Hp|yBHlDjC#DKutXTc+Npe?I#LKTD`GEU8d{uu#QcG-K)1$Hb)A)<_?DB<V7-Lxhbl<`}-ws{zL2n~&pR;3%Cuz24A!Aw?QnM(L+4@D={{Z*I#kh_?2ti;7|L4V&Leq0#|SA=xU`eRoi1$Vb9r@NoX&s+11#q&!2i!Z2;7&6~}-J~Np-Oj%fDDlqUTlLL$6dlc%e>VX_2*>Mb1!UMmvK1kTLknU%L-b+_P>1i*6jMigxYsJ)`K)9{{k{&O`%g<20eQ=H#J;PQ%UGr?cj?O_fRBB>K#UoCX8=0m0pMp1Ea=sXc1~LO-R$NhLp|irCJ0n+WArO~0X4jc2Xm18Ltp?JQY`|04eGb3cT7;P%YXGl`)%Ch+EpkLAb8afA^4M7?MjY}0W%^-Z=xElmsHsd_=WsSv_AHwP|R)|Ng9OvG6d8Q8}Qx@&W?gS^I_BI3IfceB_P2vJYak})FLp80O1u-hTv2%pUc_c6);Vbz!Sm@xNtho5gY&5q6-4ad~1EAX#kK0!w3O8H);XCofH$4>{3q;T{5PuNIAa@*b#R`(@a+f<{Ot)_#yCDC^R$xRy1Z5z-Kx4!hovYn<|q`DJ3a+C)6L@TmW4FU;q`uPEHjRlPEndw}Gm<hK#M0J!6$1|3X2XX-#Gp#Eb3CJ&m4u%!L+C-uc{i7^{mPhpW>RFHwKNGjkI+#3iH;i63myF&f<^+ue2JQ1CEh8UNKWhAMV;ju;)^id9AvOK?FHo#|JTF%G-KXkN~SOsR2@hVpoFYnDff{=%Pb7_y?CkNV062oottJFZBULg^xSi?q%vAsWuawV$I-^u_w3w2R9RRcZ3aP-vEl*}0Kq^q~|dMwPEQbq0>Gihs!-QW_=^ZX)A>6f!at^r>s#N)t&V5>+(ZeGJu9D^+QxMj^W~ltM{rc3#6t%}S_aZ`+qeWnymN9P0n9WsvHGj7(91YV7)?lGn7oq{_33ypISgC=_O33IGQO0W&}#NT^0FXs{>SA)$t(H8UoWDOVT&jJk!4c7@J!xRJ?Q_@$D|x=B<KKK!qmIf_s6T?-Q7YOcojL-W(NqO-ahdmD?K#&yw%v{FSUN}wgJQdti4qL>1Llen@fyY8~kM2ljSQN|$RkSQ6FKmrLxf`TL|NTCB&V=<?TdFF7z6}pL<tGx@UiFw=%iW*Iq7x&kFS1hZ6<NNj8MLVb-RGB{Ax1iY~Xrt9y&d-I;9&F+w-(4j)or5mILWAyzq|XI_jk_GRL_EF!R3mtRT-##FKpD5?Ye9r=Rlrx^wq?+ty_noAGsGje?mb*J|1HdQ9kfpf1OlYUBR>RMQE{%J78C&qhU?^I0xOc?o}JXl$QpNE)e&Ad?lIeCjE>fIezkt{1GH1&lSP{XHu@V0(ftfLDjw)@-}@c#Xbi%YMQo&)FIj*be=cNxJmuNYvPIs{U55LSF1XQ?b+wR}6UJt!Cg*qF5B@#XYT|y1O`xM%%tAw@(wS8p<sT?-xC#evO#me1C&9{xW~+rE9AO)G4$q=`oHD;2JH^g$$e~H7wCpuZ$B>WuQRtOTKdki~7B5YU@HN5At3+f-xt2NG{DUxO%ls+Jrpell{E8^i9|%xLj_rCu?CW|DSa!GC{Cdo|maf<S&HCwK*M>ABRsWSbuZx^(FBc`|QN3+ndo@b!&%x<)^CJz{A>=nMuA8Nnpc~s00=~56GUr!v3S#~(esnmJ2Sq_L+Cl#ykS<FHW&on=W#2k$<%Nz7Rq?s_n{MS-V6X(Vj?0N5>}p$gg*7C6JzLJU?@B@m#gapThV`hbS-m)lMAiY1<{hfRMyn27Nl<g3*#oMPxWYa_F%W{9N_|mUTC1X$Nk?oQ8=sdy5}}!kLi8?-rVSDyDoapqr)7j*twyWNwI*2qnlHu<Wj^3`?${5MUX21LlONugVA<uYZk%$Q=HlMtV*hNh_>|uhpDE8jaU;%|RmH$1LsqcRI*G54Lp%p0NM=@6>X?toTTHZ>Sfj($Nr!9}$LE^0AXjTZC=XSRcL7cwLp>6M*RA)VsHw~|tOZw$AbFxD&&IgmJTXyh?>)68DDv@)(hC4L&da4e^LgBe|8un6FCle?{aeQZz-=|SLq$v+1(L4>T>^^#RZ5V^@D7XpRmI>n>f2o4srvIg{#}!E1u_&c7R<93z4zx3Qo~VIJq9mXZ$n=`1r@GBo)Ea|cqATGO|8;9O4Mort#+#nq)CG&I}b(jz!~-IPTYH)ZND?hEr6Q6>y%0UR?lyrcHMU^fJ8=gxxY)N9#cT%njxLKK@`JZkc}}!N(<ThY22xq_i*ByP)=}GMV6rPMd3d$ghMb)*uV3!dzp`_xZJp(M@GdlnC`cI?Y+_5W@32+jAWc=vyOH+ewNuezAG3(^e-~+wYNr>aSD_Ip3pj!z-zD->~7ai#}I%^^tcJl{NK#Sm;tC8i8|K5%>uyyAVm?aw$uCZ;#&qk0Em8-ZvCD&&1*3VmyhSWL@XMo;!6u4yVp*ozWnZfh(UL^zVz5(4c}X-_gQ+(uY(P)2&vF;0?RJ9d30#XpUeb*E*U?j+5<6K@*_4`j<UqM!agdtNxqR$pG<lPCA`x2HU<J6Q22>yMMwaHVvWpKk)pN8sE7O5Ie%#FPVjTkyh>&S3Yy@ZVbxvBraz&L++z;rOFlL9nSb&Cq3BCy1iiN6fV>)?-rl5qb}p|*h9##SDKe}*Fv>>^<fpT&+~&k9CgFk8x*c>p0A>|NAn+JHbX{A37p&{Am|kKb)eYj2BBYe7qW&0L92R|((>(w{05t%w-LZeTcx)l(W$RPps~v8f$I4_(##DSdt0=`hf8@FjXDXkje0sxHx_M2Q5RDQ9rwF%%^e{ZKN}53ec-HwJA_9@0%afq)lDa?-TCNZ(2kjQ#V9`YTGKDaTg%H@SM`5!+fVY5blOAj2WPI(YQqmNE^B&mM8CyJabVA*})|mRl58he-YMb%Zvx1*?f2-fG&H1{$_qto1slE6Eb9U_Rc{-)j{{t=kIzRu!0kYH48Q(2#_LuOo#ONxqv$Y!^uW61+5Cg-@ci9_5eG+vI2G<}fnf4{<xB+0|$S|2nWaS$<ne7^vlAa1Xf|IDi#WhJvh2g>wgdtfH1VN6Y2=Q1wa)2}lV<>|{3KEA15fTv*kw8R5K?;(j&;fQbW*SaAQY=fIN1g`z)u3waY2t!kc$L-z6JyP>Ej3`&JQYuD!oN@>Ejxh_QynBaaFQ$cJ(4dR_s~H(LvP8}ZhUPsd&4oqv|zv&tSOznAK~P*J*S?qFFMM+bB^Tl4mzU4a5HWK5=!0;yM^ix#mc@ZV|=iOX@F-lOtIpB<Ac>hM8}HZP`I+F6(ZgB6S<e5?!nc@K|%7W5Bmckt^b+wJ?Cc!sAuo%O!pd^23Eake%Gs>b~yca<WT5z#wGQvtim#;9@XPD(R9jkqQOR7N8(~LX5SY{iYtiR(Y9=Y6rCX|pZhh}K`l4?t7m=PeEeRMtlKnD)RUT;Fuza^5VfHhQOMc7Bs9S8-9ul#7k%r#`n<hlzw_v1s{sokJq-kYZAdka%fc)8?v_kqJ6cQ}GfRctCT)b+>|q!j)c^iUNfFjsiX*pv*7t~CZera*Zw?M(HTxfRx)bX~@xB+wOMIz7EK3rfYq)0Q$gg<Py<E8oyDhizn%uxl(~-8H!B(=E(WtruObpQSBF&2kDHza$t7vXb5(1K#H1Zlgk(}AUHTj2Q!?z1uE)z-WJkCzJD#xe~WRUtPCT7Kf<v`Ro<#Q1}!YTx^t_dc;HNv@QPSkNH>cVB5lGD{T1m;^&yW&vSG9Zh9?fUs_ngR>-)9-HqBtGo*IMyO`bbFTF?8@6Kl`qmeT=w1OaK}@D4I)wk(m*5R<%}8gh;^jWSez{Q?1%#Cu*`tk8iw|DT?Jf<_1Ne4U~Z|@rzd41d1ZiuS<l)?z3_nr<u}=0HxrCKY<HjNGb%UH80GWxwG#n|n`azGNcX+nu=!Z?h2=V9dt}Tu#G%e{VujwaG{+8{3<3R0F!Z``ENSvGD=3K-B|M<c2C399tW(!}F;fvB*(@&MC6^~dL<Q|df%c{++WU9okq~&^|6B`g5fV-C*%T9dC}&-%rieZchRuY2G|;e+{TAzkylw6ajX7CPSV;<BJ85S2FBK*yQ<V{?KWU5V@}(v%YJUr9Z}NOtqioQA9@wAn7Xg6q&}|W9>@Q0o+ClXLCe<5f@=U`?kTx%FDDvR<_QHC@?wEOPpl{yLz3-HrxhyBU9w!YTK0_ukkJ@(+h1=j|K`5{hDo6wVR4~^LvF4&k+V%lhIL7-US5A4w%sLSA7CLJN@{k>19cV{{C*6kdZ2C#tgEuYin+GEQ;;^f!%@WR5mNQv|bRNnr%=h8gLRzRQ<{8nQj&Q_Qp+d9*0dvFVofrvbY9a0QY|7w^ry2w$>`(bJi7Fk=c^_&3y@EkFM$_;Zf5HrE2tqE)v2tY7OQ6^Xc1B&b7Mg{uH7xNOVq_&}Ul{NvtYj_Hb?7QwfQS=x@M|@<>Z^sCixTo9Z|bP&nj^@{v!jHRT`(8Hc3}G!WSD9I3g@68+<ljY38rZz!8Se%V96zwMKd=-<)5gsah;!ulU9y@)Ij^VhVh{=94>c9Slr%l0fUMoKMeltN^mRpk1g2qKH6|qq+Dn9of09g5rF6FAHZhV1N1C-4WYy#aCS5m4UEA(1@^ueM5U=l6p;F+#I(qiKXgl60<_UE1YUvf0_vq8DT8ARrzMc=&zaxXe-7baLVEkx#v6~o%bn5J7+FDi{>z}iYA+)M%I+rs2T2^%$5p%@*sXQ8-j{-3-lW6+%$><lwjI?Hv0otPYIl^X+%l~@x#M|;uyghfrPmFWu9n}!PtF}qqPV_=K_ITV<nwg~&#%{%;u1?<iWpfb#(q)g&f*CcQm<peoVZCDbIZoc^Vo|QC%(%;1%UxFf@p|jnKs8@OorrS_(Kz0WEx)s|Bay16O+7ig~9inpO{f`P#y!Q?SrpYAL0TQSbIpM|Gq3h-Z@J12zadFxudb?5x{KZ1!83)x9TTt3?uocx;L7D#KoK}La2s;h6LjD0dS)mx1zJe0zt(>VGuOf0AV*0L9$MQRGhT>Yq$DQ%4U8jr~Bj~IZus;^90xzXQSJzh|~>P{g29zv>5-HJdvikk`08@Nqeq}L4=VuQh$hkN}NkH=pXE@V3ubN3;&eOGtaG5&@(*~oh|C)MYNp4fms0i_?2W#cmSp;f+66TZHTBgGFH=U=2j#B7+`*714-nzWRq+Fl)(&R7%v2T0DJ&+0OzJ;l<PdtQ&XI94r<;qpPd_frl`G;iA1DkSCE>hsWLCMT2hltQ76+BMO7xIP2-q~BI;F}Qa7P)Qkem=rZ8Kk;!KmOWTojvtEF$fcedC%9Y;~r1<Y2e-f36E?0r@DxMv*oaw`Kh^DQ83K?Xtq;NLvEyb2IT7M?Ly@4f!n#W*1p28ca1PCkw#qSw<Xnwo6OG92xqi!M4{*x!sV>ChZLj+++sh({=V{mIAncx2kc@p!K($FXG^m!h{2KtClpW<sBsRO*64m032})`HPIq~)S@NK2WxFqbkt-6NtY?`YKKzkO=t3D;KPSO`@qgC|y)`IRoMrww3NXn6{s${*l+xs2mA?+RR#NPFAsS5tL<`U!Fvf1f?`$Ke}ZFNgWV|A2q5!(Iq}-+g#+2%~cO58eHH!RNZ4RPVsgGD!A7Y{83h`g+dayXW1-ux!74z2_Dee0$$EJ{^aa9O!)@4wp%hvGuB5O9xiWh4?uKpYy!$<3Q_H?~D%Lx`TGhdanFqNtAgN@4r!Pc|y-2*8bfaYz()hD?nm846T_Nc=bRRzic&}Z3kAa`?^ZX9v2!iL)Vq`<{rzsWxabkoxF?v_wT(iu4d3L-q+rD16-Z`0);22BO8lGl0uEf6EP4VAQQ)95^*RR$&lcl4?|({iEt1RBRUR6c#bIJh#?{+5{QV1CP^|J)i?RA`9&Fhu~m5RFb)W^qa4?r%RL7KPMyh8^AZkahRkc9J;Q`5XZuoO>6I>a%4G64FCVRCWVnKt4;)@*A4p`Jr{MPoFKQLL{uim0+2a`gcy0+{U_^6rAclB7hWF>eza-wnvI)EWA0WH}8X5bu5fz(X1m%L`5KX^VZs;_vSbI9_{PrrS+x8_HOVC8qRABWv)roB4<TnWj-=yJrzQDfd+a(K5L=W0p<P+{kDq-5IKVL*P*ad0yjn9*++qB12Zy1|g7}d0e^huK7Jh`2_axpN@h<SLikl^cwSSiQgDgttfphGgvMWjoH#pQ>UJdS%TyXDY<s$!vVSnB%|3PnQF5ncdQ3CoPCLYX$Y=2KQpg7lWxDO7*2Lkqm#!X@iUrHau$RpromGt8<gwEm5L-cO1^=LhJtswx3=gfRIP=>}f7((jrj5$ooVPKVE8xg0>kIH^MRIm!&+8a@$Z&D`pp1M=@bLnh)*?rKI+AWHXAh+r{>%Vdk?(jZ0}y30x=kYN2wl7Y_+$BQ#KhFKrgN^g|B3&N?TU2zRt2Gc9nF56iX`tXP#;p?<37oXmF;Xg;?wYX#qLxBpj(1!0`RZs_GLyrH~GP?<a=!uxG>X7m_;Q)X5W}Zf%giA|54AK|@l*Fp4R%PXlyddA4C5})Ufkv#3l9^<$L0Kpwpzy1_-E8DG&~7Kf`s@Yp@j>$Hna0x2jw4JP=3EmJ1eWSRZgrp<NaN8LSmk%X^12*m(Rm2gbB;aUGUe?GbOUu87hta?h>4UPjE7`%GCe4yLVT?d=Dvej1{g|+xHB(W*@RGlaTk*Mi=Vk4ENPD{ddGGE=E&xZlU~Rrf`%M&daf{zW@j!)44Tr~;DkV~XYBBI4g#u&FgxlD));M3QlZK;)c@ob)&#1KZ`b3qUAU5bYKGznEjcMz;q*g@BbwO^Eiz^|SDN?;K6UcV1Vo(q_fAVuvPQ?Q!pNtwWy$Qz(uG1ZaRN?cyRog&@OtV6*lekns(}w&jD+S2f*Z#Rh38paJpgkwcTqdFC4uuf#wzliA(IG-MvCWxoXUTCXakvs9VnvCcxmLvx0VY&KQ@V>G^*Wr)FYbnA`7G6Ov3)`2xv^$1YjtZ&*vwB>T(+g2nu=3fx0AXe4O=(WvHE_QfO6F8^MZP4SdG^a|Rwog}5KXAqvynkHD$>u_*6{CLbPu%>QEG<Ez$>;QFzC9B7=Zy&4MY`5K|f^+*fEh{|PHLsMdi&MHRoLIO`C#_1a~@SHqtBls8*q3UlCB~<pbXy-YwbE})0K$+YQ#_G8qq{^dPPO5Q*&JeSHA^aJS55BnQa8Fuu_LGy+I<gPr9$+-eNyi@m*<N87mF?8(JJ;ed*Gg){$eR2aB;+FK1Lg=XZp8pL^Jqvn-i;mqXGf|@?%N&Nk&}veOpclY#ijx^xd1RVgWsolj5!8lOIw=#PX_0vfUjK@@oDg_osi6`!S>+O%^AleLDz1#fQXP%ER<FjD2u!#RL;vKw_?adzb;rt{$x^AD;F40h`Hs(rrA34c9w=(N5Gtu(9Nd@2mV%^W~OE)l1@NGe^)b50|vy18em-_p!hzIINH?QMUxF>d<>D6w(T#0JUW^nt>a^_5c6snIUB;+8Hp$ZJz@M19UI8o#XxXM<*M4zo@%U|I-%74Ueh&d@NMaJMFvk#k6s7az!6)a)E7gXcjBmC_meBUqqT4M46~bw>1C2C#(w)|rp`jCP$eCoTlc|3Psf-_I&=R?m{VI&p@Zb^?x<4i-92Nkx_4n>QWyfTfe2%274E;DzD}Dc>3{Rz(!5#BN{@Q4AQ~nUuExw|GW5bwQ0lyv15r>j2>|o?#qsL=ov=NmqO)UUnhW~HMv9Q;s2xq3X*5|*1dkK2dasc!4teR4b+IHbs4Z0Xog(l^$q@Y`DM!amy24ul31~!l5lJanx1k-XX|zQY4hl=EO?6)0pz(NXw8>3|*Ej&J25p)h4yxQ<B0Cl@VRsetQ)DcPtEhO2Ntcv3eMzz@K8wnQ2dV6TjU1eo{O3Yj8IvqdnNKY<*O<~e`Ah^$4mVe*+>%-9dXK^=5DAyS`H$R0i_2h`HgK=2N=EjDJ%#_l0)AipZjhx<XHJLe4bTZUIlv`_Rm|A@qndM5c?ApCRhYr-xc|8rLdHc;L_#6ms*TI3Ilh7EW5AL66Fe#xJNsBEbtc+LC1Ch`HWYtca7}BEg<Y7g1J{2s2G0xh^SJ&qiXMh)>)n{hvz>(aYCLV=UeU-Z6`P$*7XH)IlhVDAV^1$Ij!&nbfi*7Wcg)`me=~$)P@Y&;vy0Tpb7=?iD`0kb%s*6Tdz2ILi$ydJv6TZ(-Pm`3eflPD)E8$uyQ;ThN-~Lq(LOpEf^5%XR3M6}4XF+H%HWTG=Lu1voF{kNqDNvbc4`SFPXRud`g(G&)PQ;Y%O{40z>AR`+xdLdyj6Ijm6Yt-Lo7>XOz4^X?cu2;dlW9ae*S}TRF_qE7{DAQE!b*^T-Q29A?wY`iBWq8ElPweOGYkd2iYMbK;C0+Xe5agTANBmMHkUGAUY<4y{{mJAmV}tvsM5HHQE8r>7Rt4ub7?wqr4kGYvTrH;e3<YMbn>PrWwhxMv~gVppqac%ce|p;;m=>k?h)$gp+^Vu|_P|{$E1C?OoZAw}a*Llb3;gIfm6PS}TT|Xom!c9T~@0zV?a{16Oxy%@poffg5_eKByhRn!5mp_1XMS(Cm;|?9fzx1zPWSVj}5~y{ZPAE*>H@_h9Fu3oqdWYZ&R4Cma;7ETLahsZ(d}s!=#}u_nbcvOT_=L=HY0{0WC+cVg-cQFGH(Jst1YvW}QlYZS`l2x0c7q}KevD|?(hRu)q7<T?X~<1MBH%0oAR>;A}md*Zti(v=5aVYD1T&uWq|QrpOUAnRU?m5lk_-`vT5xs^HlwOhwWBI`C<+_*1fwzn>%k4xGB@g8@?GZ_n7r^bz6)a<!55ypN#1qj4b(xY>H%xmEG47(h8S2PP{c}=R-Vgz}OUo5R*91oBtjvT16pViaeDQDLUHIi9Riz-|e=UcukI@#rTQRoux^~3iCnL<NA`bn?a>`$RpW1G@MMm50F-k7*PUQ9DjMaaUh7EMO-d(69?Mv{6Xj5b(N+LhqHbS~k7z~w=Yz2ykZcr}M_o23q6_-O{i6T!Kjb{-~{>>h4Y10LkkbE4=2e;RF*5rJ{7;*q2wO@@!7T#GC`zlqyRWPyIKtN1~%!4y)nIxkt%FjP|>TH$lQgLBW>!GuUIRRQZ1riv@T3&=js0D+8<cy!W3lj`&B!fmM$7&iHp452aev<T&lSd%eAbe$1I;6zQadEvDTvsB>o@?nQEeH@g(-OL{$Hm<Jzpwa9ZY#Co>uo%D!VJz3d!Gdg0-aSpTUE_!a;SWUpEDrEShM&h4zGk~H_#xf9T~$N{GT6t~j0ab%mNYC`&fZzToB66%w7w8IIso}62G#C^VY9I<zmDH~JL>-0n+7jr(I6IfW~+@lN##LK8#}HECeX$={)c0$3f0%UQG#cZg^$bw3oYl6WbSXD=FS!wqMs{vc=`DX<~6|^AMzp&=b-#lG=8i0rRg=MA-91+0UUO}yC<ukaSJ&1FGKP5C3kF3`HExEUQpQ)s3h5AnIhvo0BE*|f_yos@j(jEfX$yul*N3j?@NG*VT19@yA}UVglc8=obDz2HJ0Gr5_C#Gn*KyUy!6aW$x=!xvSr>)5FJVX^n<`bHS-&%jHykT!0gf*Sa@ER5n+WSN)S!((2)wW_t%H5c+U45ru_kuLMm$_e-6$PVTt7{o)gLovxG*d<j`EjTj{mP9qA{myeiynvmG{pQD|g2P-iY#cFMkN{YR#@rSl^J-!1KEEId8IyAOEoad(3!Y#T#7G<P-3^-Oes`oTZwV+z9s+3d11vOHrf78PeiTO4#nF986Yv2*upi)Zc=a)GgXAk5C9E;B>yZoZ&?l7u(XqpeqhgvK@mD8hV3zv6rfhiaY|s02Yv%`P+5Ny*lii|))i_?7_l6Bj)J|4_4H(vo-6$;)%3Z<`NG7bbJc`*(@pxTC5pJZnCZ_%2uJM72A6^N>jMu+gfTn>UD2nsE9Y*fbWheyfu<cH8HnD03DxZOEzX4U+_&fQV0nmb!6|%lczWY9k-vk$g(Sn}>Dy3239-x0iGgRI?FE=pO)HQzZ=Z^!OJS;jPMxS7@{c!PhOa%K9Z8R0jhr(gDi2=pHZ7igI#;H0Cpj{yB=*w#f~Clp4ZH)kG{#E@q(>5fPDYy+jhSRvCd8Tw%I+00IaC!vU%R7)ci@&b&Aclg;$apUylLE^ADDXmCiF$@Z7)D(bVWxWwF_Rma0x(Ey<k4G-$D`3?;Wcs*;z$PfOo9w-`^0pm&3ram4Q;HAyf<eiHc41L+FL-hB4AIo67=<3?2sSnBiJ>xn#*`bDPKE;X&c3!BDn3&i~72Qfto=Bxte6Cg>ZPl@1K?DQ@HYze_zYnU~8G&pOVzCL0OeJ%ZlolAYT`Dyygi<LE+hjMZhlfV<(73objbq?klh(C{lKfD&)rnA~Z^jj_2pwo-<k8Ylm~3p6Bxv_>8#UGD+yn1Ft1v-GE?FoM4<Jk`Dyq<z=0ZbLQHdlZM^w3n<B}<8L^V*(aV~gJwJm_NDp~~kq-P<d&6`)4dD-B7D*aW?jmzlD7($VwU_qj34u!}9RRW}gz)9&BV^a_k(wY<!@`SVy5Qg-CMTL*1?TXaJ`JhAxLGjVFHj#lz5r_q9lvMx(W#O#IX(ro>0WDOsI1D5qLWB#bauHS9U7Ux5Mbesyi3F9AM2Z@y3)M_I7CI74xSLQ6+9^O`0yM!f8NgweYMYc?$y$xXty@ha9^3;<!UhgNc(Bq@CJA(eI?Vyv3UY3x|K_G&iMqvdjD)0F8idp&iIivnL83uOrh*bAsm$w76;aSs4W5ps<R}aHi=`&AS53spgpxaH78+av3i8|qOoNBA`fN1b(IpZlwmVZ@-p0V_W}9pkG1<c9K3>er-tz9e<WzQyYo%^4YM&=$?D3r$Hoy8JdusMlUajgJu}-G&H<>dL=7{a}$7jwoQ8C*Udn(6nygY<hwpJ=cbt=Mmus@9;?k3j=SJ$)EBvb3I)@c%MqsciFArL51w;45+L`Txl6KP#a2w^z)ty@}n@Q&QssM^ic0ir>v1<hP+{aoG2>TESRG2WvpWr}?#HmdsR@1s83UEK@QyE0yF3^3F8=x%gng{rO}KUq`ZpL>RXZ{dKo7H+LBE4FrppGkS~{~xo(8kf*Ao&6+Bm6A_aemAdGnVbI13MemCVTOyoMVS@X{nfS0I0vJdEMu`voC6roe=CT+2SwV2V3xScmi8umR$TV%#>j1C@G-zahwjFwwvB$Km{NBgEA(ioT)r4NT)HYZ+sa&wtkP8FhMU+GN4*a@DH-?Onry_2BgYmqTrx3MhlrV0`!zKxNHaaF$Z1MC+Lc^JMh65POMsE<xYp7_0{L*%aU7LkLIb&vmLOr+I@Owz))I)?)soh1P%fi!mV3B((75nnt-mh})%66YN=YpOOm6D3RcLiZnAn-Pk|OJTUeGS4-k8tt=db!|cXj#F%wK%>XZz>xN*B{LJ!K~!W6JQN89^?XGi6JyQZy(9U8(HpfQcB<%@{v+QdQq7I#g|j|IF>1$rvK{N~Zm(yxyOkz1+;1DOMFm&f_m}>w~Y`eb)Bf_kYi9MaHfxKlK&AIq}N>I8ILAp18AJ?wHh3VT6B_@5%%(KejLP?9A=^Vg>`*v({(a?y$?*u0&k!m8sV=?y}~eDUnQ_KvXfEDMM%iVyzy9j;TyBrwIpQh+QXOFt?YNo(|FMyPBmoDz7eWUJYw%Ruf_VYcXfKa4E=AnV_V;%;)81`rh5j6rXLfUF~#tN9|?{mHU+`bC#OPFdk*ZXN!-#(l%RP^yPidOwG=`b(I}Z1>2O5hllp|J5$!}D>rdhB_}V##esC!)4CFIk)f||FCF<4)wTs1nPvoJtlW_m4nX04n0A?9y>_8e#+8aOU0Frishn*f<Vjp1k275S{69iKEXk;L>B?0M)Xzlxw?ypHH11MdTvWXD5TQvKK2t5K)F6}%WuYn<zIrwS-fAirD4(cNMj!}UA~+&pq`^#tOhbV(w=xQ3LPbS|lk2Y-RsOB2Zd9Mg%y`{@J1RmxlAkkIyp;Cds#KL}Reqv2ZZww`Hk_k?QFjn|fP;Wuz$h5Fj<`Tv1MW4l)q0wbh$4%mSr(dAawJW192N*5PnR<}_7F;xyF7c&his@vh0+X{OUoRy*G8v80pfg6I?utxix?vZNk;Yl2?7A^CguZmK9D0Sdor$wz5px$A_+jsKxru$5R#m-*lf*tuuw=i3ldJlPzGoMCqfgHMFNY~lzcP^1`-YnILJ^SKptpfMX3o&o%2z7K3&mcc~Z~PL{WlL!HC78t&rhbED7<tN!qJwRSl{zxe8vPLQ35dqWcO>lvD*(p+P8pD_}~20(^8zlA*++M6YZOZe_Mx%>kMlq<s$*9}m2@#?cxF>ZZ#`TvQtSL`dz=>VeYZI8O`dc<`iqpjBDX(THU|Do7LuiYS?w3J1bW8U}*9Noyu;lF=mSFGZM;#HbMi(35tx%*IButh)r|K$C40&qOjn$)Zsfj>ScR3kMH}gQQRNoI|N#yPEj95K5Pef?j^4CnM)!R&-XA0z#7u0FyA-I1pIKV}KAfCLZpN<di0j9102zhxF`R&COO32Sfoum5xTaI1Ua>$c9Gc5?w1ufC!V8Cg~Uil$xjnmYQO>0dxT4Pyiepl1&5>c|;`0K`7S;bRvt=ijCyN_$(T!pbmmY8UzLq49I{$1`rScN)q6@4=nBjsNmUkxkZ*@4u}OmS<Nkaq#-(g;_d;C1mSleDrMzWIgXvvzY!&g1@g3A|J)r8EtV9bVGQd-a`TD;F7|TZh`tTM;R6+TZ6SD>yR#BuRN&)HcAdcj2k))=NR>%OFL6Az6=MwUERk5x$r5UemOOjJ_6@`Xe(}IRpima>uzJwTk4<gRc}43~CBvPyH1{pubK$DIyJkC6d<Qb87n8f6;<jwck`a~|_yY+toMxYVNj6cbHKURT#14T7OSSy#4uF~i_tjQWtKVaE_Z~9_R#d4ez^-uliF2TID&r#PBLx<^Xg#2l*?@C>^(|`oaQN^9hC2E<oki}pGbE&G21c&@vf1jkA&zN~E81DRHW|3&!x?C>RrWi#NU|$4FZY?}tg{*$o^1bb3!?M5+G{4_zrhw6n-dZwbyKKH<RI#dCU=P$1IJ+(_WLE;y2Q;cs*>u4YgZ|CHCV$XN-@IjTZ$0@SyJ_B|Al69PQBs15gv5ys%U3~T{%X(bXB`lEe2OHRw8I!Eo!W6Bm~FN;8t7Wa{McgHWj}>6ZAt5;;Q(S{Y|dB6YP6npenao)sl>!_d@kC*2*1N*GO4wQiO=GC$M%PF9fvRt#w@iPh6O#VrGIx3i9GpqC)_vt+D6?+!Toz^+f(6m$H$CEbR>Pl0Y0U4uQM>HH>u#GDbmj`@Hr41=|O7Ykx;VMVzS;cGsLc6|HmR1Ds<oNr34*^fi*68-SCmaYmrH2vEY$RYB|FBDl~n09*w8!MS{knB_w-OgdCg8*ufuz83SSW|T`~&8{MOL<|ddh-xw(YuolcnGj=@n!4#|k`p0~niJS3g(a*WX4ee1LMo<OqB_q<X*RJ}_ELP2B2dYdu~c{oS932=7+kRauNCbIJ|iLS0n*`e%KF7vNjTs)5r$=UU;MAj=l-cJlUkNUWc6!&4h|pV(t#9dXuwhem1>|<<HeNDRa**PXst&RIWVit6(4QH#s=5XnR!`H_t*@W6^x2u^ldMxO)E$`sYJzEct^uy9o7cJpoWLk7S0Vo;OMYIE|<jS4{}t*WA`5*jO0VQwjrXrmL(*nuB`ww1S^9<;6P5r6xokIU3Q?tma%(fFCvU&wGeWCH0w1xjeaXhk7x&Y<@;ol{a!y!r+Cy=p7s<<;vf0AY<pQ^?z}+L>&3;SKiJDp95|$8v|8f8OdG=P<i493Fbpw~r6^e1rGL9|NoygJS!0p6;;=6thZf^G@=`nwnkNT{po_Q+h!J@V6p^AE@bx$3y1ar3j0?YI<WDXOCf<o2@~<2;E6wJ>oSltWG}~JneA#SkB)bbbj1nqThJq7q4Fe03?A)>5ha?pELHVf3Z0gP>q6DebDb0<dF!_pYnf#md3tq=@(q1n4sL*e8jQ2D&rUU+m3FgeG5%dX)*hv7+yrjMV!Tknl{eED|9)Joe7Lb+hGQZ^uNc7<Yt<AzXl#+tz2rq5L0N70$_H6zI83@__OrEuEzK+MDrKPwnbo#}VoEq*FW%uCYOd}>~W629bt=f%1&!@~-^V^W8*eP;_P;Jcn$XCi0_Xd;_3pfBwF9ZBP-pXJ3vQpMM0<m5wC?y2;d-ED@iZj{)Zl#mxUh>8!Sg|Rb0B=cU%5n)NpRWKs(CAIL7@6jZa}3*iX2vTmp$|isudVG!1Wja#?Kb9A^(aoUwruWkVhtNk%esb`*9dK3dBht`A3(N=X%v@DUAf-{tr^WVfM1BLj+hsyz{Ex%%h%NJstz4Corm?Tkh31QC|4;U8rC;rT6xt^PX?!V9m@f7NX_rsg`$cjDwe#auE~@wx&#~4K84Au@BIG#piTD2|5;?UFyVN*564!l05(eWDEjzYv0(`<Z?a_vTX(L&P`L^<)i-SM7yf&SAfVg#vS}g(;Z0jdh}q!j#S;RCKk&#VRF4!u#VRbYJ$m*&z<#0Rh%su*YBQKB%1=Ycwx>0Ne6}aFkMs_l-C;WN+EWs&XopV3pq#O;7*VeZ^D;6ma|^7aT48Ci&`;>X0h*3u<T6pz1A!E}CCd8U5X+(c6Y^6buHzvf^j+K9N7Fd*69I*P*^vJ#B)RcRDVUGhRw(Zm2So5zKtw#+#aEJ$7N*bfk9t9bZ)WT_a!u-9I$xGMKBAj#Aml6<%ns*}VS0CVL)iyVowvtIus=d>HI0VBWtO&{ur5R~Avp?-!M*WEbRWu`sM^d25uPEl!H(mU)>gVK2xlhYc{uapwfX&>qp}Z615ja8wDZveyoTux2Z3^Q3hO9G<d#RJ5CW9wprb|<;t9)EYHRR4E~fK?io$({QVBA?UlW&_VD}f~zxB$4*ON$C>3n&c2vjo36UEb)!$OR*Mw%&HVbh>jijhz`*7V}V2s1okRe{ycG#)E;Sj7S+wpIQ-W=9yr3!xdpLW;hs!}s>bKRkGX3vJ2l_yF8?Otfj+R;ys5wlL`dA#Bhn4U-2DWEBsO*^;ax)P&Hap9l#fVimzz%dR-Mu$zL8Vw)nWo9@$0?DZ^_mZlCxS1LxA)lefpF5O`rlBmFCgordZZQpE-d0%@J-hhddWqeBa0D!Wf{WZ-d{Z}nkj^ALOKX;;d6ddRamYa(rLAm^($A9geeimo%KTBf&w<x{K0ERF(82-SmpMI<H{COK`Gc8nBQ=9Uq);YgVx=wa7K`e$b4@DN%aIAtNOKeAQs-!3!#p*a<U(`LFM~@0Gg>N4oDE;&e%*|W~6jBuB(zFxYp~=M_U^^duE;a31=0_Qi%~+x@5WB_)GZ_FfF|9iueB4cBm*%Q;H^@eaONCL91r-gWWY3%s)_{V@*#b3McTJneBV6GUwuIPfo@~W3L4tP;f(?J1FjYu?mIM(Y9>=2Xj|1S&(b5c{twAcdF-VgUlTeUj4G}@fJ&ibN=o%B$ES|d&4k{we?x)!VX45_1!Z6>Wb$-*DANBOMw-)H)8^zm(N{?9?$LPDv3>33`tRkaC0SF1F(%W+xW3%{PkvA(#o7a?pCr?6)x{P|R`BfMy-GXxqaRB0)PZ;p;v{ll>{+L*;t6Ep6!osEEMkJxqb5xM|qAw^m59ujo-onQWwas&-XUU*qDU)*0LI;m1(uPN_gGBg{uY{0CrwkZAMQUx<lU)TqZvOup+8GzH&@)|<@7iwVJq@gQ*J9NQ_L7Pg1c?9>H?-)x1o$aXQsJuP{`f3SouMB_iNjzzZ+Ckq{RlRxkin}xtu0L`P@1crpEoguz&YTcy<7<c$G(I6k9lN~JJw>Pqg+{6I*U4Y?iWBJCR!`e!YYzv6HDZ=Q5ng}PM!!^7Ob)N+{e$|UKN`Jo;#H0>^PY_2;Vf+iA%c~YpuYhvv3Teiv;MwNCtjJkO9wuU+@Ff1!*93xbm4RN7lPUG-J0X%a3rCxh1=bH_h|G8k{B?JNba%!?AkXjol)Qw=-2Yk-qY^izC>?j^VinX8b<EkRd#=?yu}cxlTyH&KWmAp5aSLH5RI_AW-Sm9SR0TL#CW2n*m|FYoS__hf*#fI@YMb?WLO@Pt<dkwm<E*0c&J?b+4(~;rIV&1PVQ(7dp-C4ht~$rEbb6ga48HkPERWVxj{>D-;Ac6lYC7uWmE+1tj~4ImpAjH-mdRpL!^awo|MB&vKqNM+=h3E`WWSw>c>cM>~&$NY~hF7Q>0bj8vBKX>DE<gOc#vwCZae6VE~YSeAmskj*&&Izj!Dvw_%02FRm%1d~)K>I7;D3~*A80sQgCi47ow?Eik><v!@W7n3>gAwb>SJ><CEa6cHG);SzOI3ggBe0*=JGXEhmQa<k+*TB#3TqTV5P8%jJSlD?C$UQ(GQR`l*3IWMFL;;h`VZQ-3au0ncJ|D3w!G5uzTpr1urxT6^5Gv{-`J!M4NEZ9by2?whu**v7TdWJm)RLKtWCxozpya`I9qy5_bH$GJ$=i|77ZJmAc~Kf%*C28A-(SM!1KVx@#K0{+xI*a6C2L(F@H)Rd$083X|8vQN3cBp{=J|`AHG)3axUh_CVZ!GQEGfi_?DQkx^#KLSde-?c(14UjkT2`9je3E-=n(ct!4QQqkPf6E%eY$6CC&V~&`bDSU5!D_<h)fQRqlN|RKjNxAMD?@{=R+3nc1Y+*x;^LgL<M~_|4f~2SlrvJfhL<O<KcSTi?8e*ht<AEQmuS7>ltD`<6Kc?9EWk9Ep?08Y9BT3m!t+-z_dOGs1j>*O$9`Be)9a4p9MUz)8AWbpR?@)~1vu;ph4<?cykI+}H!zlz#pZpulxvfhKtD9>oR;i8&S7L8deSK{DH=sNJdcu>Y!q?0~s?SZtQpkao)wmPwkjmO#NebeZI2+Z>TY%G%r88u$|P|Fl5-XvX1u9Dij9ZxK{s#6xNyD#E8n=ip0`;vI8t+Q79hMR|n2@&o)Oz{l@BFFKZnK-V$F0dzoNQnw_hGFg`3lD;Sg!J{cE3kg(|?o_ryoPlm7mgCX$m&gjC3jWWG@_+csvjY=ZQGFHnp_DT7X{>w5N(1PT$PUfQb&NN&Ry)olIoY|1Q#umo<bc4+wqnq<FPv%>Tk=|h7_-@BTiY;c0t4cf&*S8Av!DrkT&4RoV?^2IVq({>`d=J^L-hzW)c^rD4RE4<fVw&v2r`u4q^jyG)6-605wjG<ozU{0uU%SN$^o~W`kEuHjsfPYu``pLqo*`!LM2?k6OU=@9cWy&N=s*KHQhy=q!u$8-hQ}If@j^dDoey@q*wGHjlMjr75xh8kDguvy#@k2t||<iZKPCS+~gColl8t(p?`smYAx!D6S6C{gm;x3&sOMMO_;Iasn{U>ncW62wX%yQIQ9kCPq|dfY!J`U*GF%(tBMGtrxZXGvk;S^FS)|^G7b=b3dGjK(tx@<JP${EL<<n7so`NabaCIj5+T$Jb4(HIE&EH-Okv{C6f`a2NV_^YHl);aou_KpzpeL=B05NV;rUnnkbMQzandooNnEKL#$Sgg%sjM+_U&V62T~$GM*Y^`K&<DnbyZwo&saZx?hxy{szNoJ^!C-WbREd*cnd(yY5-VFKv6v(tYiEO(tC_QaZ;=3Fmj0c+9o)1)hA!{izRgzGv~>_&4!Yq%Y|Z7o_#(X=q`F{0orY~l=$TzoCMEAnV1T8+#FA;aj;!ZqGgtfWiR{652@?NUJrv1=S|E@5e)a_cV4W{1IcQb)~TK$QS@f8wo@5HsV>@uK&k%(|6_2)gtLN-wNpXK3#5f^gIg+AcyCGHyq+~2$Ic^{+#ScAvvl@CTu5i;e|S`l3uL1n2BE0E@`<UWs)isyDJ?tEmyA}6tXaEqsE)v_e*RPnGn})WVhD8-j~`j*GL`W5igNoZ>xvrb;~)$Lrt^Tq15P|>C=|k0CiuRHGI(5A*Bp&Rkmu{z=%n-bCJT)Z)*XVVXA74e_n^X3BMs3p1jen7Ze}dA%`k>pyV8ZHuvWqFZQGOwJb*s^W>B-xOoe_>`2-vuLAjwVn=yp`U#Vu;%>%(KFuV7b`bK3|u?BzhQgB3SF`#NgJgJTedX6nEq%~}nDDOQgomb{5Wz%-=CeTaG|8~}KIKV36nNhu~uf|!{PjVz4rAR#%TH((O${d8Lj7)$S$I6D5Y4U{{N&KC$eKIOLh=%2&129AkkY!y8EDB~T%wmIqfJYgbnfSOU&8Z|YD$1^2d<!qLr{Pxi0nBz(lw^_I2o&rWe+&rV1qh@O(ZToPAocR8pSr0^xwpM7AYq}&MH~Cxn6DW;Wo%@SLU^HD$Cye6`xn2}>t@JffqlB=MzZ$amz5I>`rG)L5E}|u9@lXn`6f9cUym~fb9m+rOsaq)2@iYUUIUt!TDTY{Pu*{i>VvZeEbxXelSYtB{SVG;JMYQc_st77{c~57B~8DzEjlSiGt88gY}X5^GBrW&r*7UbTvkU4`<^W4;YYrSS&RO(4h~NYPDw{WChrRxuj}q?*umy2OiFdJ;q-m~5HS!cRQ&t`1(INf3<7ul*HokPBR6MDxS0%T-Sz4Z*g*w17FDF}N@Lo-$Q7?yadSRc;YcncJ50wX#0F3LN^PD+IX>l4faMgpWqQLjiJ1pACc*VGnt%X8LRtYXT%b!>zNQg+Cs4^2qR(szImfba2y{{*UVh=!e7&0DO5SioZD2GrF63zqQWvVohsOIDaG{VU=6G6-%9+m*eTq`26%QG8;I{NB!hv^6+XZFy{taOFvQRhz;`MN_9w_#8+*^!6luHEw<Q^pA^@@fGChOY!c4S8m0>k5WS4(EjeIAoDc?rUzutc&xcQ5pghh{a2?5tHxP3Km_rt&RpOkY#~U6mfQCSn;02aV(;Wpaq03)os;Vd7$=<$$mcd#Y6FvOZO*s7L!CKYLrfXp#bZ`X|;~tk?)pJNCjSeTlq(FzQQmgAt6=X0Nx&MRp2bf0y{&r`c&6iYul57i!@oKq2751F7QK*d$D>CBAn4YMEaaO}d&$Vk8+H%C`O#9<&+bhpL^NvPYE&Q~NvAAAmqu?t}=qY@&!GL8vIeJt$8Q<aGB4lLCQ!wEBs#W}L%-;!D6D`Igk9fWm9VRpD5YSw_|t$l9vRpv5{*ah$2@+W-_r=Ba`zR|0BGnhP=Tx?0g*{Oo4-+o)E5HXrVk>$zeZ&dsdQk!<V~+4GgB-^#*vkI2mrfo#dHW&ZqFLpj!-#@eN829*+sofD=ZwU_(!h3c9M1YII*QTo_X|4~=3`aWruz5s7km7zSTa%8kLhde*EKp+H~4S~fG6To*ls#FNx0Mpes_>K%)04HSb#E+~AmhI=N(M=|7#pdSELi|WcExzH1j%Vgfvi6)whQ*oD<nf8$mN+Ycp?)P^hzsX}wmI@gU6-tJEzsY=lN9(O&su-*MZmLLJ&v7PS+y0rT5DM5u5rRs!d?UQR5<ObBLFvjz;3%7fYB9`(;2(ituhMg1Z@(19Ro7|=6O6z<lVK&AxALsdEMMI4P1bZ_^!E-OSTB-mrMt<gQ3iZE__$C;Y|)XV$oVY<NoKs#u;czVy=}-u3v#yUmt2<R{t`Evg?D9{5lj?SDSwg<ksrY9XL5cO3PE*WYre-Ne~B+Ip`jQM(9DOef;yN05Xpq?6<TGROKoH6uZ#6lcohKmy)Y!PWl7MSmS|R+}GACBugD5N6GoJBiThTtX3^IGe1|HsCOPeMbc4$YN3*AY)W4gSv;6>{#x-&zGb;!RPWFivf*zl`CmY6Ibf{<ekC(r0r80yy`(=A|G}ElR5IuqXr0qZ{yqW~k3&o!_-0OjscQf@Ue3=Jwfkt3n&STQ^P|$pyZvJo3S@Yv{fmVzeOzTEJ0m29GXa?i@v|&ABBT5S_gKJWEUSaGvZtHB!k$oB7|`KET>8-?8nN;7fe1zbN(B;hQl~Oq$nx%#QHPh4{`b@t2xl?Ohf>iG^)`Z_J^CIA-2jZcnj1^4^UbyOhw@+aiFieZB&CaB@jH&4DGfK9%dB*5kRt|sfPWc-9N$MHSt~|>5Vb*t=|B|@8ssml=73n&d2;t3*C5}M>yRcRW~}Yj9$cm@Zfi^Q_gnCa2%g#i7d5pzNOQN}EbQQK#r&0b62c6+q;uMaqgu~@Dp_Vz&7@Oays*V=JJ0^T(Xtez5I>~_p2atPX4fdaQYDPMp}^wtsQo_^BiKt76sul}k7;n<o~Uq9hd>iZ-3Af_Sc(huJTQTJNZ>0^wvbg|GbcbKJ{s-3pRSnyc40sdkLwMNmT7s{fKs-JMX+{~LAOzYv{|(=*&0LKDteCYr)7_FJ`bBtQU@-w7E6~9Ef`r8OFF~Gqz{jA`T_z?o}Sh!ia7+T?7*O163J5dF2hX0CO<XjM6fyFA#jcZ$@7-eQV=;oCDk5tMvVn$D|R!l43Xe)BScY_3?YZP*s*LlMRp*(FXw`ER1>t!#*=X)q<2Bn@$-}##LRew^H5V+*E!IP6{c#Phmdg9N#m~GUEwGIncnZ}vLn2E9J@LsLaTzj7GKveKsS0(`NsG$MRIP0$5HtgP3cUCVPRN`=d}`?U>(L%+=KNo*n&QnewT^bB4`vPCKUmZ2E1+_G@UT@j2HC<fnz7bs!Uleg&r3P34QRbJ|!#y4%B>5g!s-c)Xi#1UOY+r94qo5J~G882Q6~}0Qd*&eLCTaB!m!Yr%#IN0G8<I;8a*-kvPceiz^tU$3%R4mT6}m?f#K^Ed8!4-Xx-S?e1=>B$A$Sg|iI>i~1xq?}0@rBPzH!q@WRQ_bZBL#_>xgLSIR2KeI@ldI+h`JJ)(2q%VwIy)a~0i{EdsF`g)#x6w_euP7TqQv>1qYB5k$yj*zT#UN#j<l`3@&MgiLX~#Ole}$(h^a5o9vw9VCFUYY6d~$-^n%hlidIhx3=R%W+Bl6BfG=iV!mV1Gl8H)91ZL>{{C(pY_Wh1P8$o0fyqPK3;q;CK%w3kMQMs~489fC-92B>MxWJN>p21>6&WH}G{uD|#XWo&sJ(MOS}EWR)6yl&>DC*d8{h~l{tm)^xgbkAG*5Od`*fWc3C>B*TgL6B(?fIvnrJqo^(a2h5KtDMgZKE>pf!dSehMRCzu`o*MEy_F7rYS&l1ShFn=E>T*%)A{y|OA{}xYeSGSVGU6sJkbC!GROICyp_QLkHZKRcw)4XJ@2HAXI=&&4NYtO*?{SUmO8j)qsfSL<H)&qfmFWPPD`Z7sD@j;B1hUN(2y#XKm@rCX2B4xnju`D*=TY}vtpwXE}-p5)k;RB&$)WWV)sD85qc#cH5Eb(=SCP4DqV|0N}~wSO+enIr-C$$#0+V6JqNjS(!z<&oFQNB@%VZ(Vnak`kLO3)g0cIxBi-GDyni~|!_p9@H^WEUrstk86CN=<{QvAAf@5L2CFR=JndEN<93cL(&i_{1jOr>5)}c_d=##|{5kOOI_MSqf<xi#}s7OV`Yb?Sv`0xf69Q(+#Z;26Uf!fLlxmBaec8lwcDevI4Uh_Zyb`Thz=Z_yuIj6!gb8v_eKXS_=wShi=y!Id&(Hw#v>d(0WZh68t!Hj>;?9ghmT2tE~r!}gA;7H```+j*8Kpz;T%ygWd6kzqG?*c^rL@Oa1g$9%|%&4m-UsW9Ga5r0vVPN>|vzrLC@rFayi8geny{5u_3iqi?;q8h$)IsL==}@9(R2zjg=XdQYzvF;hCqeWJWHm~`6>a;O`PLtEf-chS9dAIYGM)R<j8HS4i#V1_U8b0QKxTnI&ABd_Q(tMv(a$~uW8QkRIZLkTZxLZHy{Om&sE&slL1xs{vQnT(;CNohfw95;ifMuNr3N|)SPVa<i(a)id?Y9gBZ`ds+_A7ik!~h)8{fWt`c_F7Q{Z74mB~8drdxN9WDG!i&*EGo=ZczUl#LSJT!#AMUP*<8I$2lJ%an)<tDGV?UVKI2A{M4BG0MQ`nD`-F?q#p32zvIHpP$tI0fSguMU7@ti7AMe3|>g70-({!mAhrIfqX`(2iZe%<qRnHUDn~3#zC=ZHCRz^Rb(%0Y0b2PO4P*TEeMAO`<0&8zXZTUG@4LURYmn6rgS#v#kFo2qBMj0&U!D~Dj9%D#H<9w1T|oWTZ~=TLZ{OjOh9x~`@_;<^rJY}Ezti;OKo9*G3coMB}J8;kAqKPT9?#W9&0%EE?F~9)8k6|yoib}<QCv#vGEayUTK_CpHboK5z)M=lh}&=;MZ|~(X&wyacmb+1Ra$?`I;Tll2miggI27H>S0R+p!G&;-U6n%bVzODxfh_es-fLcJYiHSS62+AElxOG26|!vhls6NWx;_=^YiMtN*KXiL<SJK`N)jD{}T1k4c%WN0|eM9>XbF5A*!2l55@9z`*Yg%Y$IhYq)k5(s<Bt7l`TjX0i(MiN+kTLtCKI>Q~N}xy2b?c7IsSg#k2%_SiMulX|I|A8J&wPuWLnoj!1zWzk3Oag0y05M)YMLQz+?m9`<xSn))*!O$|Mf=WTOC&WBy<I6|oG$%#dr_5tjN@Fl3N((@bPFY=vE30~5}7E4l?8&tGC;gv%BK!h%xsX%-%NDwxctVX6c#W{I#pY)tOx9q9qOFIo=n2ls&X>=R*gKtc;1i08M8{%Z*6eO+8z0v4VVi0^+fHW17p+y<heeY83iH%V@3pI-3Fay9wgOouy|KN5rRczPRwWWR>NN2SAXwq8tqe`{iBIAKOb-}vfl0whdsB@!k2s)QCBltfKC=>EGJ1S>*y=Zh8R6lbaCQ01sCh9wtWAPKDCJX#ccr{FilZu=O@#W&q_{{38GN;<o^e5%lP%g)b(Tfi|QW!Q1rpMjX0N)EsN@!~-QFQcCKe{;UC;NhkP$yuKmZ+2TyIhv$HW{xs;B5ie6b@KF)@Ax!%_{o2Y|!j%dxZdQ=kg`Y2XXiU7Y{Q(Rcxff^aH+arj^s}1jwyQ$Kea-TgxAIe28%2&ID`PuYwtB+_K_m^;tET;3jrxqLAzX&TCB-Zr-lbT0Ao@hP};{jS0rTZJwYbt08l*ut0bu<N(n49D`<PedLC_EL_m+)FyfLr1bX;xSmXp<UGgE3SM><OEDSbC&)BxZ&2KbO#O`P4b3!#1LDBku2X(KHX&Ei=@C-Gbdj)BMBWB(SVI$u)By1g|4((vr??BuK5|xO`ti9Adi*L8P2c#$1;G^dQ!7dnthk1@Y$@faxecvCRcBu)uRZZ12_F6q{7&L&;7P=`hCwIR>eh#3cRe8b?9;zF8zwFA<#2Hd2)j_@NbC^RS5u5T)~DPDQR27b3Fn6EV8S;hzA#q`ghp}}6_}?uGw%&YOL!K$lq2<5j|<k{>T8b}1`S|zYUZb{Tnzz*%ZDwaa-GEA;`M&)bYq##1~comj@vA`VDhR%rqYr2^)D_Gd^|uti-8QH?MI(jCFPCFOs}Z@i+YnZJ(P=1@5RI-<`-fSQa-di!2&Z71&`R?%tbg(;}0vClGC|=%&-ZYRlk{R34EHXLg)!4_Re*JUw@kiJ?VtEr`V~#n<qy^j2Ou4$irx%rif>IIJ~9*(Xkksn4k~NY_((M6ngsD)OF@tJn>2A9SbWqQkkg~DRrPiH0>?$LZvMb`(6O)g8Xy?OB%DMq|&j_7W=`#l#9PmJYB=TQZ7vX_;nkN4=}V2Ux8}XhlF49z6QXa=NCv=RQ*y&5AQ9;PeB4W9rrYjGDPjiLLNHJ(<U_%E(DN5hLz+dQk3Dn<Dm@I#xXM|_<}VS8yON34_%94r+!NRp!Bqs<SRv{`?KI$Q(KC!v)|v%=V57jqV}Y-XE9iG=#_2-V)K+owI2-l@>RL`twnp!RM%igZN}{>>n`b$C0!KWENAOy*Qo(i0y0#)AI}zqobvMMiXRR>fr4_v<9#nFy8z?2*XtlDB1}shLron9Y}Ov9NNlbY{AYCy7yX<A<JVxTCmahu`kFd6*73Y7jn}wIJYyb|Qml@Pa#;F6voodLh#Se#H9CAbVb_~wks;FwPisnC0zpv<>#L;GR{zyE%-G;lzg>4d$ui}L2tAQVz0F0VAec`h?Dai6=y@q%bYX}6EqL@Hnwm^VoQ|5|Mo3G%aTzNMcEcAQ6wc>YlH63!{kOoFru)|(i!R>_X}<+Yv|`|Cf(5|v8&69Oa>kP+92lpkHCm))!3KdtSD05<%Bpn|vEW+h@#rOww7M|lTj)$)saQn^iQx|pzCiroRB<PX>$|;)<2ma+CYw5lM>*l59jyNY5UT?9h|pKHGvT;^&U{m1;pq7Ys8}`QP0`RpioKqM7?kF4cePed465Z-y_#y<A1DH-dAq9YgUK`dP{@-!w#w~!kR|t+!5>7@mmx{tO8v%40SgJf0GZ%k@yvG|`&gMwq}`M!L-46Rk&5qm2BeVp6}XlZ)xX&|y=WY&L_@z`VcK4^af~>&qoM!IhAKvMZ^_j&0euE~WtM~jn)I4W98E9|e#TVn;lz|-S8f`gW^RB>qkE>4%rQ;C2ScSUESpz6t+l{0YUxAgN2p*>mD?qyjmqvDfO5!Ojv=1&27de=iljy=UGe5*LHa@SX;J5LHk1}g9Ff<i{-p1<SOgOFBLx(T0u#Ya%9bsM0#~WE1|2#CtmA?X1FpsAwuSDo6lX6srJRHZnZQKz6D?^r<PQ7Lkmt)0W}K{J^r%M4VFJb+E-0}FaXhL_t0HnuQmws!pai#nOt3naQdkY=_xyL%--B~Md9N`5Pk>Gkgq+_2S197|23#V=uU5dyiN77cA?^e8o4~C#tB+QK1Ulb48QmHIZXA47+)RFVg9pA-QaCcnHz5F+<v<-c8EY~A8&Q(v4u-bA0L*4V@{U|p*Wg<L8IhT?*0*7CfrpZ5k?HRcg4HCNNg?rI|BdCd#5Czais(zpTZI%7g;?N_AQ7#tEnby=)a!=`B*k)R5sd<j7i}$$;R*a9T`oqXMC9;0is)J4%GVlF^eZXU2_&j|V~R037CfMP_!y$$EbMr3Yk@!nZMM;@lVR^v7~)5H)6ry!RWM~;^cWLcQLO!mGzd8weaU;rpEUa{d{dZ^L6=W^MQXthNLok_G|EIzv;v~!0tBN5AU>$racHJQ6ML=xiiW6QMx%#gs3<bV^(?nh*>YE`qaoKsRZhwZ4K`bRJJ)M!AFh{;j-CZdn?u(pp}ox_aZ{kxrq(5(k^==hbP(*5v~-QypfcIEHIyjdlqflc66Y>Kb%SVv_1sG9zSzW_wMtIsG~JiWB8Z@Z9j4uq-gykT_1n+%#<y59ixo?rj@$IbPy7%aXFn;{(#x*WmK@EV&F>!CKtg|XAkr7(2rw~*3m2J}jN!fbWO4fH4GmS`CwG;+CYtdMG%DLO9~F47axFrVv<jwcKmK&79K#wC;r2YFp$w?NI_+ACO60fA9QG^+FlyAiUjt8Wi$i}7qYYG-@o0J77<@Q%B9NYDkW@Dd&Y<ZS;jk_^Obq%+VAF?Ch-M-W;c-P+buUI<k6CW6kObiE4p$pqJ=u5lERhydTAE3qawIBbpr+QBRCW=cLMRi79_A6zQ~$5rfW53TRyx0buLz7QzNUeAh2h}57j{Kv*f;F^11Pq*QnBvma|hJ;XgGtJp(BXITRF&K+LE6_lwUACjCFc&5r$#9?f<l&v%pgQ?s8hG1#pxM73fNmz{*>J{iyT<ilNpH8Tz)7k{vj9KZR=<2Fv`~{*I)wz~A4Qb}krp@^`AV9TP@ER~ioVTL(hC)U{L?DrD&K&0S6k0UWX|As)_2q|hM9FCQZ$n92K>#ouS)6XCA0cL)ZiW8jCt?U-ji1n4v6kc}Pf;iU$J2esGTX$qFC$j(;=;^Q8i=vn=}e7gwX$Z}3I^Nk8a5Rrk&u_#USfj}Dm_^X7Vh@ylbm$}Nu^)#V_fGl6(E)ODgJXx|b(J2N_UaYqWLEiT!F5*ZmIqi<D?lX{HLnACqbeG@A5enyl?1!dkqnsfX#KC1!01QGN(`04kQ;Nj@E}0Z60oEPB6|`nu*e_$8Cl&{Z*C2r*f%|lKrq^$E3x<uq|2two*q3&8Wo`5>x_{vrk`RB4a4@HXvtgZ*@&hD2q`A2|2_nd9&AAE*XpukVWl?U}*g>`-?Z4BY1b8D|Exjk7v=X8O%;+c!s^C5F?+Qb`sE~K*@(8H7gs<w9V(jPangiPeEPjXEbCo4OR?Dn3Njjr(OBt$|c#^<8Svf1i0h8*={dSqk2`bc~i~U1ox3QILa%~`Yhz{IzEHo3bIl%yiFP}b0i5jO+XX(F;C@rK75l@tBBQziMXccG(+9;ui*DE4q1Ey0jkN|^COw@J|0Ow^+3fso)G17D@jJ7o*z*>yHwRp@$#nWz3V7tyxCW#KAwpOI4+zsCAO*%SdqsH{#910tfc>Qz(GH{hcCE)Wp>-q`HYdtu(eyo#pu`YR0AumrgJ2bS0&OLOwQ}dT95{fhd4wkrIWY>9WLFw7pjuA%4g%GTp9Br0bG(<#QhyND5Z(@=4&OSpF%Z^S~a`;EVwgAgd*aYAN_v5hco<!?YHw>fiuaOY{j^jDJ=1Df#X6XaRr&UPIYev>|3}U!Mo6n;!Oi(A_OI#&5s1Li%g-@0Xde&)IUGa=`qK9Mjav{M3oQZ+@-d;<hO5%j%C$L*`8J?i>li-_Qf+q|)D*cB;y|Hq95yjQ}+bA-K9(l(;al%M2go`v&c?LstO#(a(`oMK9OOj}LStG=Zf3sM+cS=zPzej@I3OWUrLqjvq+RO9$&_;)__YfG{_)}t}b^VBY0yae#EP1?HUP5KPV9!a7Ko1aA0STbVATn{UO9zG%Mb#T#P|7|?+cgcn(~H3q|Dr3khJDEnJLP7isbi&hbXtp9WM$A0XC9%Nrci(j53ch4f-2BoQ!`*RO>9C9>THI?Wnd#v*Le>mfz`;MJS!{%`fR+CaU6~~d@|E9qgtggDLyM!L^p~VpT*?81Q&qTY4C3KSd4Bk;_wb7MC7}Eh42`PNOB0hG_2UkK`rX;HKmTQRc(^NArY))?1*Rc0gHgVoXojD4B0>0y8b|j$vq}QU^|X~wmsXdP?ow&6FolEMIG|_W-e+p8100?qDy<CwUll-9dzc2%>W81Mu5pgBDEm*BQyL+gHbli@wL_=dZKYNr=Ym%3$#lGHg#VNyCI<#9K9y!QeE_?51umW3bt!i<{a{)PBvM8%4=I6z0jZRI(wq%4YZV`h3~jGc64Ur*foD@jE<#xMVjtoh`1E&FRw$8o~}dW0j~%4ola!2n1OC+gvG54W$xP5wRv4{u($;d8XVk-*tGUmKltoD_pij0L=C&#--SC8f;BRn++{XfCkybf&r1I=rSs*YJhW?%JRt?^JuqLB9*z#Z*a=X3Noomz<}~P8vA=W5A~~>%PH?u~uMt%Sm`lJvlSOQHdhX;&$397fsYO`8=w`PnKt{l2^4oAVG@+l1%P9hXb3$TX(%UwQ-_11o>^w{i!~`LsSePXQY(pJfVV%k`NLp%#;&w%hpVr&`j4b6|veYI{TNU^)Ruzvdj=8U6eg(T<U~Wr*@~+XUycD%w4T<a?`mwi&-^1B2GVqSA0O5>WofZMI8(Kp>G^Q<Etw3vKIc?Z&JU`8DWUnvMqyiPme$tTS;lY5msb)ZB;dVbHst>@_czUw1^s5i&N9Utn{fVt;{{hsf9LQNNd+%S7*B@bt(qXR^PuU6Qkp(}~VRw(ro_V;D{okrti{+||G-285fhAG^&9XII$zG?*g5WVSMe(`~i3+4aC;rGf$^hNK(f)$hARbI4r8+`p4w6aMviypIMuqiX9|l2PKw<~uuaTpHh*|j0RlQ79SON$6MoA*rEA6h$GJU6HIkR&uc53v~{4}4`?=pF&k>JQ-#kmNvC6A%Pp12<#<A1-~Rq98E_cU1r%0&RG?UmGOOr@-fr2vr(DuG^KE)?bB#L2H&&{96?8jiLh6!MVgx~!;zVF&pYT5|s!P1@z^jc1Y=TN>YdJZdvsJtdS-j5Lvg|Ih$&OjeLz)Bu55q~sSi7$c`vp}}zWI?17_k2MPKl?#h6bSz0LFp!mw8E2s=a5p_Brn4bolgu#iqo{^(U*nVQCnB4b<0cw$tT6N3SXeNT8m9U-N5^>hBXLnC+>p2TDj9j42?GEHB<6!L!0o34PQRZX7Togtvygwt%Hk(-CC}*@^gb43uMFt?A-K!g+M+USH9NTYoO1+eWdv_35_Y?-G1>qIve{tc&7fe}6D{qjJidSVK=BHgk*luL3PL@VRhPiSDtm$+-g!DAI7oUSQjV}zOPVHI;b`!VNQo%|*XJ*#1CRafxYw&5@GU~??P-pi9M}X(QIV<>qJTn)($fP?5za}-#A+l72M}%l$@@&~1Yn)?Cd0}oYa_dpt*AoiW7m0^&+Io?Hi7nzPw?w3zoUGu5^t00`E6R1arPVNNlY{lYS?O>H_GKLmRdCe(%?|o5`9Bi+HWnZjC0~egBQ?s4{VJN6IyMo90{0NYCZ@sC$}}I3htsJCJ&P{Aj}5?@Kzj|r=u+F7A!XX{UCP{l29vFJ{Ze$8_U3!`f6quvU1%(?BPiH0-<Pr-hdRpCNUF6t}Og||3`Te++g;7v?A+y^pr4tMG~{hu327sgo5{)X_8;|vET@7itC)KsE=F#>`qQXm@o&bM*B2SoPa(&(fK*XU(+12nqw{NJoK$81mrx}aUibAke7PMGN;wj<&0l0=j`)qG_fH&Ap?xw&=8S$vb}*>iXpUt+51(`$5w(<&K3`G3U{6izgy;}w`AC=Q0VxP#1o^WCWHl=JX`(sPOJ3JBH<e4Tnl}6N%$Ljpf-iKJS0Ku-8z=l{C=PuJV)9@foI6MxIPl*A8@;e;R2lwW$x<I#nH!q4}>=EppVW1(QtVknP@QV1P~@Cb7nr5)(n1U_KkyacrCyXdPs+ivQhoxQ}HE~_l%g8Q8aCDC*~u%cuZ@24&H=yz~?JOlgMSus9DKflANgcXIDsr-WJ!S_*bG`1!f${K6~j9=zE_yiD+>3!b%w{KZWBU!YhHjxXLF^vzVshZX$X}z8>ze%YSq}zdVN=t5-$<dMfaDG4|CGDEGns>NRjkSeL9;|AbiHV{P`@4GwzfEYT=qBG1RDeC_r2ZKPjU3qWjOwxl}&snJDZ!-YI=Y1n;1C1k1sq}&;y%%e-)nE{IfS&Bb2V4b0{kgmFp5@qV<D!MwIc16H-lMyjffl6F_!vbpH{3k#lYesDV3;+yZ0wEGrI0Ar>o3Eh0@!hdaOrU=h@iBF#ff~=xe7Y{_d|`e0@A1m+O*<ohQ<4;Xh7SQkfIwk@0(b&v0;{T?i4cdXMy04rfGXOkt%43=)1I&=Y#uF%<yBYJwmce)L;&d2){R!xYKhPQ9lmUo>*(K`=OT~(4c#Mj>nU4%EhOcIX9GVcdwO)xYxF7QhvUPjBmpXxZ89*nOti77od*n2<Rlj@jZpGW7@F`!>HeF&=X-I|$Irp}pwCwuW;fI>_Pa-B*66f3BW>|HaDNZJch8|gv<?SH+H5vavb=ZB(fFc+9lQx2`aOwH+-Y+>^_M^2!7d}El*p9nq=O3wYzdAzXM7F@)<Mam_=SlBGHm!6CA7knN;AO{TSZh7)uBb$%?1pMY67TXkeE;>d@xjl3r+?D0|XKb6PXLl1cij701hWK<Ala3DX<}B0x9qNCk{?1-&de)=nrRn5{ZPu5APwJGgfA0(n<81MLWTX_yRjLi>g{}C2^s!fV82D1}~09;=-0HlgUt60K<dPsTQ??;AO{d9g>6j0#i6}fj}<2RgKz#4H`0-bxa^_Gv?)}Q8+|az2F{;BFQJR!#We2&-NdEO=c_&Bm3_#O4{!=wlqG7VtRw@^NPQplU}ffy6Mf}gQ}??8Baw=DbtH)b$vxF5fw;LL=lB{Y1Gyjie28!Qdgy*GBS;#QB*A9601wCMQcS_E-*uKDx>};q9XSo7OLHi>dEiVqIv>F=E4APx6~U0MGB73$>x)!4gSNYJ{W(~hKIAyK5cSYd@Sz_G|9)6CF2YNieJO^=Zt-_#Ru{SwecD>y?+w~|Fl)p$EmW2_$FU_(ODMTwN34;@Xz#FF@h?!!D3BBU?2pXb#s9!)|*`gssdwpFfN!?F))+_+jySG$1vxfe>9TO2-rw1&E)f+^Eq_}`@5&N_|%jzZdXuu-2g%N?=f`HIsF;sd%yQ~{{CvsSal=A(QZgal-(`ggR|jtGp@BhrVizypjhXTkr9FZ&W?`?@x(a6w%ooyntE@*Xv8B`HX$C$!}fdO<e}V8Af|Aa&7-%-v`yQD!C^xtNcF@YJ@2uUd+c6={VBsT8xDJHYho?64hD&i2D&P&HU4Z+v1_AAo{fb>20}^G8ZM+urxc)n07h-e6HRE0#?W{o)@U>u*Bp4}aDcfW(Hh}ccsRoZ@2WDp9nuJaAS^TxNV))NNLytj3W;^Ry`0JqTrO1tbLwBV3BJWBw$i!UsUXk2;jE7K#-kRKGFu~Cab0(|BHpPaO?B%Heyi9D-pqRt7^~yq#hGC9<}X`25XG3YFi~B$hIlwt;zS|%vw1^~p10=pZe1T99I!1TRij!C5faC-H&c%M-3%v$&;lEEV}t9o%i(Yjy0Wg+K9duRT_an!s}*V3R0k9)$%aF#RSB>ch(kn`6xc9pu!Aw0U_n6FN@AHSP%4L_Si~B#gRn|HI^JETqKnce#pbkBoWX!0gC|4gLbYIufyEx0W;qjcCZ{k~3ru?<J~j#5?vtDoqg*pH=6Is2M<T;~q8K;D7|In`)obsXmW3^j)*>|Z!%ZXYwAS@(5ErScbm6K}IJ1_G#Z4}%pS8G6(^QS6SE9RH<y0!v%#J7u@g{Ok`c%o%yq{1<I#or*X2Lb(BEeO475C*5WiWvA;L;aY)xNOf+7-Jh)GZ;w-5ahh!bQ}U9E6bM>PEw`G?SBPnn<%kk%L3*piEo{2$Y{Qf)fX{Cz8pV8X;PV6gn#t4bE<y(;0gE*yKz8Zj(wRbW))+R^pTIVWb#NhKURu&P+<vc1%be{QY7(KYN&&LSL5(Ta54j$#$2NLSIV=8#ef|xd|b^_xc;1(V<VL;FPg-Lw9HD&owAr!uXh<Gi=j3AUs4!;4%G|^f&q}xp}{S(b+xRC?CdWpWYsuqjOH0>)D+8^gnh!`&{6oFz~U<awOQI!myiCbPJEkzdMr{C12?``GMjtRB$Lnb|bFp3o+eBx@$4t$Lv;M=Pj}%*yc``Oy5FDp+?lY8i808rfX{BI<g@D)PJKCX8H4ae48h14-AaWB5_?_6zakTaxn<IA=IsgK)6npx=k$(*9{kuuyYncJho1->fzYj(~H+d8rT(K2r7~|O*!^-EV!~%BfAg~6!lnY@q?=eLVY3=mQDm;93r6fe=y26L7F$PS;lyA>IrqeMm1;h$56w0cT?57ve+J*kr6G%o6d9EH7PnCHZ2jgK}EGVX18TQqwo2cI$KDb<afwl)kH|b02W+O0bk$%fB}#Opp;r^W!PPcF}Ca38$Rl#s+5X*L=xeFIf@YXDlLZD42b3;u$w~=AdOB%sWrM#Dp!sA$neX`ktV8>q2sEAiBH{#5aCa81qdWCkwbu^<;#aPo~n8-np!mslmXf~p@8PXnu;-zLqyd?)C^~uLqy$mwpLuOX5xFr>|@<K1h&X}9jOjAn|Icx{<mh3txze@f^azR@9aW-+~Sq?j8CDz=k5O;-TV4ls}mXSi>GB3ixSx`$g4hi2C~e#QTF$XPwB_`TzZ_(ySv@rlk}&1^cQ_P7$tm;z9=OwHY_}mBzm9!qLbYbuj9d&|Lvso*fr8<igKvc;nH?<VGjHBATZA9pwEZxUUCd@L~zil;AqHDJY*&WM3qh`<tzR4%~~Vg4}^vY6V9T%YZGgWu__90U5N!$h}mLS3z+I6gFpcj9zb|dkx(QKngs}vL^kEY!2^Vj!V6zmfUr;6H=T<S3#~d(BkS+6*ygm(%?dSIH2{ty0A7c?o-RIi)3pK=z{lVxB}H6?KsaQkDh0)I_<1K1fm*Jv&2-jP*FbJBQEL*aR2^TKsKAci+)MX+9;1!Ui9B3qH{bn<d9~PV$hz1-fO>)RO=8Ym3^ltS-Vlszs>7XHtq@n<X|Ad|&I9gX+`kzi46y@k*x*hm;Zo$2Ja5`IKY6G?-sUb}d-17UZpi%(R2u}J>n5Fi(Pg`PpS1$)*L?a(E7-;J=N^0UqFZz?PU+AarSM62hmZEQ&-Z5-pHiVvJkr@d?r-~pg6!yI!da0Ir^F=_Ibo!-LHG5^oG|wLok$+Ob-%B8^lpc{1QBEqourb$0g?xj!{7AyQB5iLzZsimqAb2|Q1(hGp~#8sCb4Fk|NYGukM}g1#UP}U*Dl@DMxV3uge}|aZV8kfW%F+B-#o+Mo8Ilo*>mz?|74yY-{N|>*U$6l?Y&W_lZrER`0x<9<-Yd&oI#&ZLS<$}aKyl$nff)@%vwLYJ*DE^*yVJwT`w~ZbI$9nrN2$+N#dL^QY0;3PX3_-_bx^{37=J{<o6gln*k934TCTM92_VTi6jz%I1R%rlK1o>Nt23Cq|`V)9#b(P1c@Zd7(he-24FD20096}-?_XbK>pzU?+?=gfIe=yxGT0t$xX22U}V`n{|B*Dx|(i7OE}8Pr&(jbI-IcvSd-NO@6-S|_I={8U*5!@8xItKw%seS0bX!W->x7z>F+@(F2H~>Mys@m7lP@yg`~T>sE|Z`XLD<ED;)MC1@F9tY?7JC&!ZE&vtB#kV!&G-(gJ$$RS#kqW1LAMPN{$_BV&|is8LJ>YA_ri-3GR4ND1x5tyK^`nHpF=$q)-N(T)?Bj=6B?YJD2?v==J_TQqqF(ZNBVSL|f9e5oDmr;C5H&r6t0z<rr=Nc^BLTew!dOae7!jStlGN|){J8A{i64Jyx_#3SCt5Q2BF4jLFg&ekW;0dUJv>Wpkvp1!G$^*0)$eu<2i%>nK*MxM}*3%{NkukDQ6j>(`skL+!><pnT5b#S|XW5ZW3k<{9Txc6N=1j54iVxQ}FYc6Ltb@3>;B)UkkvC7d_;bnH~K;_xV7C)l;<Sv@v*us@kwT*@LIn*cX3K%SXziuYriSbHcTS$SsbHcTZK}^3Mex2b_peJV@`IYOPZ<6FA{5%{+o5GxPBsk4E$`@qyf&v-m+pj3w<~j)5s=*cB+6k0vOvy@LJ<Jz|`sMx%SQ4zF#>i7SK9*SXWiRUP!Sw5(ZapW>)QJHc_X46sqS14&Hg1~!@O4_lPotFrN9=ipVOn7r0OKivL(r1NVJ3gdzKhqG3E#?};7%`Bi?smS`SO6f6GSq^t#21%DAT~nZI&*M#M1S_kU879Upquz=*J{1rT6E^XN}^OW3PyYK#j&Ckln_NSzYXvE<@<`6)}q+C+q1ySEh-5ejR2k^T2?4B#W?{2UitIpfjQcS~n9-XlZrQu;B*hbYq}xyZPJUV`!ag1gxs`qs&%-qC@E%UE9eFv)#>;3efn}MGQpH<@$Z(GGa^>bV6evPuK{T10%xv0^-S|nY8Xw=Yk%B25Rg3=zv%q?nc3r5dM*pUmelJSJWmk9_mMYsPyHmiF4S<so2ZNGYacsjti=i>jF3&(Z)4=eis<#m1KTjX>ejbZo>3barOIn5~EU8>#Ie(OcNQ`0E!?U-7mq7^;w7lIPIYbz*!@K=#W-2#u{?Rhk`4q3`UZT2|~YP?~MFO|3ut^LWPWCy0MngS5HS!Y+V!)uu&rnYQ+Q&43)I$Ka?PMJ9Z+Zvn6TmEZ#>CeO((am?}Mlkw>6~B1UTBERdsC|D_R{gtn>@k@JX-rcLxUW+Md2Yb0vQzy~buOc@$#1kE6X<cCJfdF_)hxjXqiWIfuWl@zb01~cJAmVC}gp9VZ46abIA_Bvp{s-nXYL{@V#c9uH;^$cs?8!>aB21T!)UZF+c+mF0mKoM{9bpb5zc_WZZ&h6t;_y+m<qrW*WZO2Qdqdg!(L+-=Q2j`!JX*z`JsS}Y90Kp*j@6*9Q@6WtoX_wf;$J_r&DX2ou2PeHCqhTYfMOBi1oil<I^y>O#;3EP@S_tx{#%nHDn{nNBjXj7IP?}vcO5C&nqE+{|OuJNO^=aBioJBhn7Wa22EO81>MGWfd*(CpFe5msc1?me?kTkRnV?#wVpN=5N75|+Oq2R_)TN*&NVlthgKmCjmLcah=2hT4vVx={2N!{3?bsmoF1XCAae1j2&kP_J8zY<I6aw(eecsgqG;dnMZj8&<Fp_eEI8^qNRf~08!xY~!KjPT}Pck(~)AV1tt%oOS5O6shE(F5okK@lv_(O|R4#hUlC@NSgVF$1&uK%b@b@KxUvdHt>APeI}Qam_j0)=S_r^A|)zORcpA5HWywoU}YI+m}i4m|82bL(m2%h^zccfz?*^t5M8TJFf{GtD>NsMJGs{-mRhs&``nK_mLuHi&@r4#ZWXtvZg|mH+6_qZ1+CYT@d<7-Gjq3CsFkPa{t%Q<?aa_R9W8EJ(o^W9t*vCkBiPagiBO1mybsqzh>d6;;P69GHkROM+*^an-ycUc-|R*ZHs+>#PZ&5Q5rJ^fEx}W+t{=Q;w>(S@8^%88vAYK<TDEB#i2q)dTEmKCVC?@i?m4txt;JP{atgkj;^U3+K%VmM`-M5T9V7~c3)S>Nj=lDlf3z`mDtT-5-Yh;Yu?KXHYw`ou!4R%9|-P<Hkn9~)kqCWdn%+B&Y;BoH0$34xes&6Ne9(6FDw>Mc}@#B%Az*jlJ1n1%eklUCe!XbS4HnIL&awGt}_R;)y)zt)>a?Zrw;Pk|6b=8;OS=G(>yXcENj)Gii)pR;;C=^UxD6kS0szh6q&>usbnZLwZ6dp<b8$YF8-qZJHiv9q`IaLF4RN5&#_Xw%mjHykii9q(R7Nseq%X=Ae2*4!B5lTNIk*sGCL<%G(VE)<*a3ZBi^lQ;||1uxbW?iThc+tpnYf^Rh+nwfHU`w{w{c?&AthvT*I~AMAcS_%Wsw&R84;H3`V0J_W3AV$`gGfJ$8tApicsW%S^HL+5Zd)561oPTlA%M@>_z1&x%6-i_zNjwseqP7=Xil)gA`F5)O8RVnIcO(_6~G!;XRn;vbe+krmz!Q~jF`eS+aG2O^{AphsTgI!o8vuXI_D081Y4Q>WUHK|fMzpEytl$^si6<Su5>U4JYW<YQ&mWGI5g4Me&NStE^D2LW%)sloT>XHaDW+hhgQfeuVEdAr7N2X29LKcjClvMm$5B;oCvD`hL`BREL$Wx)2;?d{BryPcHO4DbxRv<HGF`6O!-W+74;;>omC0AZu|A>@-k)pBLR0{?i{pV*QL{6_*zDh#RXEtL_#MhUA42&k}0ays@zsm3NGLpuXJEgdBVhGY|so7idU2F%z$)w2OC{vOKd&P5#%GjZ<q3N9wq^n}r3flhzbzu;)dtOOPSSv_12ywREvP=PcR2q7L^2v*hKY8AJj!yT?h^G}|``W}<LJGQAR8|WmrX6fIh8~#6$ZVLQ@>9lh|7lFlu-l8tx*e&yW!8=_@fju|*ugCLy>?#URUaS06OQW(b*?lL1XXn??EzDIKV@k%MTI9C#8mn}KeWxBUMXHwY@5~IjjMTrw3%bwl3ry?xRu54o`lbr$-X7eNIl`gc5@?7DY1K{I^F59}1$iwYBriIEXjoRKev)VAfrI5wUENAwL(4(bt^ia1xykll);G__VQ_ciqm?Q##XWXL@jt0AT)O=ww2bHKTP1g+(~}=22DfhA#dYt>)TRlTCZ~uM#9S)g47L_dOE>%ha^qHUZc@}p_CZW-Jn;Xhg+A6!HTI*M<FJ)Ri5I7o)~7BPl-+O$>HI@e$_xB;#sQ$Eg~94z#YC*->4Hk=ZuXxyqoA`y3yxACEka{4KPQXZAfkHcU?6pThBal&F$kc}t_)mxO5MWR1Xm0SeqyXi#w%-G_Ng8%Bq1NJB%F-^ZBC}Pib|`Yd7gqq+Z@}Ho@-$$x&rG;=2PZwTx}b=!hi=N)&0i_NIf)R?i{o-ikFDu!ncP$8N;q_&SxK&13RQ$@;%pQ+gO$Hr_DAW*p(pQ`czd7OKV^zuAuAv)W^)w%FBIfBf|0WE>eB2Ccw2qfviJDz#!|`64VYb9o=dC;%R7Q0SbrX6s?>;vy5l~(@wsSM1>EdPy`_DRM+j2U7%=8;8<mIYn<IAxv-^P2u9o&HslfUo&F~#Tz0X05p{6Y)J7ONJ8J4jiD;iJGn0m^Wo18Z_rELj>~(@MnKp>&%+7{pAA4FscK*uEWqShyfvpF)pp@DkV<XE}SScatw>Mad|12!IR*8BIG-)6FxCvA+QanD?OC*02+9f|2H{mhk>f$ZYD_&L0SqjiYY*pd?twL90!E#<5sX0&PWX|_A2Ey6|S~9iD+EtXI<k}4_;fl6eL}dKHD+j_~!oYH>j7tG3*ORBW6C({yE|e~*EL4n--ZHWoM3`ophIT{4EI~X$EDr%h2&|dZ9>z&O(t>ErZv=RvZ8OcM34h;${WS;G9oz#vuAV}Vox>b-D+;&l!E6Rv6hRGw792=z3WThzin+G(iA>H4Zo?p?Uu{f+_9XeX&K?gEytSID3^nfIyfY*)LhjY7(IxJYR>zV^gt^ON_w)2(dpKJPhpedvR~B5d$P)>WY(`m6JJ2V&xItKAYC;nXv6jp`jA<fKk$|O<EQ?X-J+E97Zxla5VQa<--@T^xr**lH!ZYm|EMV@!fX9a{1oscEBd9CEeYmF=XE)H^;f{WJ;*WaZz^qPW0y^0tY$Xrq7m~(f+}qAkS+=&S_h;yE)g?3#Db}3zv?A}-kyEn}NJLOpgphQab5z-oZm<$Q;2IWYMiVIZ$^go}HhutUM`n0<ek)3mxF}KJHi3%(h#I_n*1l1H9FGfM?kDaXQJRpO(fO|tx`G_}hS-<QWndEG4m@}=;X!)x+!5;8AQO?vSGprRh5Be`OV)kW^m}f>@@Q#a2)jt<HHlnl2+Xn%!2r){Xy}yVwA58<UC&T4y?)^q=|=NKP5n~emaNg6m#{yW>lsbA3sEs5+^AClfZG4C?9&M|&AEF`Q*C7RhbEk!G|N60*tgYzg0F}p8-RIXyb|%yy73uCd*(-6B^*|{3ecI@wbI)|4JNlpk?8!WY1=IcL*pHe=oX4GD>R-o0XB`Yr-kf~pf4u)YJdw_YT$rWG#`!y05p>+0i}IM*wtGldEi=`S86%w7kFX=PyZQS|0MldK7=EuCf31hC5-Wbp7?VK^tK2?ipyj>+o7Dmh8Cb~n%;76+YnbkDuZ(`j@b?^%I7s6URTQ^?0XS7ku7DSMD5g1_7n!<|AM?4D)koOsGwACu~zUDV1)Ic7SO0F!66nD7;?{!1!%DH7|Q-a=aw7h3TWjwzBmQ-i!*-L=<tXlohy}f7>|mk(-k03lW9f5T~1w@PAI^KGrgN<9<I7)Bv3m#jZ$yUrf5Sw4I+82!ESVM%PRKO@*Sbk3Uo+<qezXlbhfrP3={z~`u&6emXSi0lC{8sJ0W&^(N$^~wlvP<v&`7Dy&^Px8><Kx>anB6cjDAEG$;T!-VBY#&jqvM?uUWru4U`tlLX|$4$(HwT=6&>F@vKY^t@130>st3YU}$IfaCUE-}G)>6#AjOxJ?Enu|UGPx<%_3bR(Tmsu;IA@Xt{*tkd?4M}XLyI?mSxDUh(M*n)z>6{}3=+PyyJJ4}G1D$LQG{`2k?V5tE`N+9{DgBoU^pn09#qk=LIyw3MSDV5{hR7LQovFaRjS5^@%Ra_vdoOy_kAz!cGC3w1Zw*s`<91GxN;iQ}qUMlc+Xn^>Laouv~*Dp-y<V0q%x`Bwac2tUMQu}j-LY033?nH8Tb}xd+31BCf6aWftJ_*7mF#}niw|Sv>!vA#Dr&7N*#G%)Qm^O@Sd@1!?7Yh8lL{V<Zf~%tq+7yM#p%n99XidVS)QX4EW>S3QeTy7;Cw|mFX&j&}m>Yd;He<9O2&NRWkF1q2b9e+u@pl|VRy;7~kHc)!-0<aEJSHZM#?Kjm;IDq<7LY^_yHJLPLG&YfFS}wQnc&(;-N*5;;Q2#Zu&@^Gfp1sN?y!$)tg{M6SbfE=n&gL^PGtU7dw?~s|LjjLGKkx!vZBu_%<OTl=TtJ3pN)jD4X|^lFi-_>lr5oF(V3<v5#qtyHX%+RZ#kuH3L?=BafNz!`F#shX#uv0d-&gQ`l1sABr{#b#XtdD3=v~<&UhMUpCp1cHa{O&$0NB}`I1<y0pjI(=+-eylLr)5wWeM=W@C_}(^xW77L3(9WRqK7XRZOh{yEUyZBT#>xz2?GEKf~UH$^xp%wEfFWbx}jlzO))cTPM|`W^zB|CZ+cg`<JAVZVX!btr*2{U6|`c^GFoqtE?Klp~zmz36V5uZz?%$GQh%4?sPZlo8J*NGgeV&cMPVmMjj{FK18Et7Ds<BEKHYUlDa+P%%nIeGk|1UWJz@=!wbNzXqjy!Y(Ikt)@1<C{oTM8G~DqMin1BB+G_=f}=WIQv3|+_t%$U8Qva81CMkfCeq{ziJ^y&Ub4w=1Qq|NTc7~*C_wgSzT5XG)QeJHv$QdI(tj-FW@g=Ek`mS#xktUqq~T$Fj^km(B|h{COm(C|L=Z<>a*cSP8}Q09f*D9Fe^@4IQLZbN0p7SDa5O4L=uCAgV|L0NkA|bOD%T*88i|cp?e48Pt`0I9^Rk~<mrAVCDH#GRWCi?VN+SuB?~L~jY?0-2s28k1R07(nvWGun7?B%6JX$o}$2`a@kso*CQYqqU14Zi{sVoo@K{=ibr5@suv;9s8pHsxYUa%3M8|~VVB1uu3$<8Z{s;de$zGiM)w;h-oGQ=^?>Qc6lRXFEMVuqRC4wzoov)|$K@gu6D9l1zRZ&gMaDuolV9<f~gGMPT}%=Apkv3N`Z>e<}GGx`9w8W(OK3-(iPJAzA#4ht%5lKs6tg6|J+H4DIbt*}RLC=M=#Fode9x2%{$;n?AlHH#LO()k}6p~pw*g&_Iz^_?Dj)0Jk_xk-$b@d0o5CG%mMz0Qu)))q?5%G>nr!iP)NY4guM)t4#6fAy!XzQPyN+p7@exdB9KWju_>aFIqS4+EAaTz$+eY&!o;>5PJ%^r<p2)x4LW$G|l#!2DXdRHHB038a$h1WTucj?OH{{ac;mn-8S8+TXA;aM&_n2&$8`I<Btdoef;hRBS5_Ch9!Y9(y>I3U&Saw(G{)zkB8cpViG)B(Yu21T&-oD5Av`*~%4pj%-c#fJ`dxMQu9TL}Zf-%AT!>SiR!0A}0kSIG32wfH({1+dnkc$bf7EG%Q^NX#N@cEeL7s$<3yPQL@5djBbhJ2H7`dtswG5j^!3IEaVd>QxF?vW$#9_?}rjDd-c|ahLQW1ec{2Zpo>jc4frlVzG0hJ6TtYLS|=_(&-zJBV|d$Pgz4*3Xb`oA`myp?%M8~<ny!h#+Hs{e`S}iWuYKJz2Q3q)fiFf}(kw6<zj%^IBH{&Cz{G~JzXJD&K6%LDU#y&vsYY*=mum_NyT;1tW0y1ULvx==M2?X^ldW-oeWY0sDS7qXUq!xK_h;vGxy1ws$9<>|A%Gz$v7NJ%nnoblTo&j-sUL^u+x{Aof?Sbpc-0+WWN-u7`d6`=784wpT<nZv!LU8n3_A_sAfY=ca}@S)kw2%={T9V0+9`T&-?Yb<>%pZV@_1|;h3+XMF~vNzl=$I3_93FxDFI@>MSJ5_vsk`Y-BC`SW8q#UDAkI*6Ee97PaIW}ABQ+wVdG=*T7wrwJr#ykaCB@1+NeAXL2@29aLj>M@V`FQ9#+O{l~6dw>x5{++Um<vta6WRLXJ!8jr{16OLcK1J*<WIpoMJFZSkq8S)sF9R=EWOl5i}RMI%ZN3QI86Mn<m@?p~e1?HDb$+c9<3WJG;P={g{rkoKpma-G0(6j&Z`vM5_dw5ZyZ?xU2^ppuNiW7uD&0|?MM9&Y}Yy+;hpZSTpA)tVR%J&@r*YcU5#DNS|9Qol%p(g9WBxR`dKORT_25OMC*pfh+#7b!BVW<K?sb5{(UZs;|K@7Z}fwQEQrluTT=EbBguhZrtds0#5fQ~9^{H+Miqig2yi`bPC@%-c}vsZl3I4z2pkXi>{kw06a?hl+JaZ?!SbIaGpTKaHsf?o#+yYKCLsW%Bj$*IYnM$J6dbXcpENTm}cB54{nlFL2yu4x(Z)<vt370obDQ5N$uXddlR%5Sy6?@R*H@5^iE8!W96pvr)1aY!P)iY>`whM@OUu9T>9|MeQ&p`Yxv#DRGz7m!vu+@c&VA*kBfqL=Gw$Cd_X=qRLzi>kB875*fysdnK52QK|Iz8KJXqK74F*X$o-C7kx#R_&dM=g9qbtP4!xWjg}t?-zZi3M2{bI)d%cnDK)f-aKkhEL6|K9XEZ(q4oUF~f0^NwBz4gaBdzC&(I8+4h1weLz1r4A9H{m@KDkt`iwY$Z3Fp`fSDcL2gHYM;JNoOx_w^CK34pba+a5j~2(I3Nac+n4@^1@_yMQ4W|I;O8ebuM7t6R#5Kz0g1jSMAh%N_^rmJI5`d(nc0qTBh|M*Mo89JzzU{NfKDBaU5SlxE^HDV#gw=st42LBZb~p;f=0>aU7cvq{KPhm+Ip{6)i$RKt(-GG+IOdZeVOJLqDG!S~eQTuw!jC%efG?)I!Co`c`JNz_qfK1Ii_x_@MCbNQBG%n5?)#}fLVP4hemA$UJObD9!b&5pAKSgnF0cabx-Ze?Kh8_cu&=a5<lCr0#E5@IUcN1qVAu^9Abcf#)W>jf^-Ejb=72okKHctC<($BNZ+)^7sXjTBB7gsh2tmu|FuIAvK<1Nz9S4Z<Nf{V2D!m$xskW<YzvK54Ch9apOT4Y-N3sb@BaA-oGOtwbFc>=t`;`|)pD$qo+bL_8c_hcm1jG5F;I4!^8TtUXX|n?JHY-ceWT2#9j>!Y(xSBuq>OjBZtNNVg@qW42Hd(zV=>1DaTHh$d~v^pN#V!H5?tym8Up>hGd<v+1=BB2+_xhB4}$t`G7_jw9uRkV-+``{wM^7Hsb)?1T(*ZTjlkX3|~M=c9xuhqx_eKPA@%J6(^WPDFl4H|Yw3ft-(8tqVsx1756dU<X663O*YMOAb3bV#ZO3GAz68f~X=ZF;mlZ@`rJ8zB|1CxPzkC1E9Htt$CX%l6K0}c?V~q>laG(9}8?*0CwdlxicL2L`~)U%zK?pDd!O`MO#xPF~yV_;_!)In!7;`Bzjyn(#tx)G&1`W;?kXr2ubnK0wjJpka#vWXi3$~U~a&t3C=q1*T!9XArEF@5BlURvZZnwDfXYjS+RSiEm5}`0opxW91$gakPp1Y-9C~~2TkX=xJuxLAJT#>yr66V!F}-Ba-T^y)r@p&<(?hKX(*4LBmQ2MNc-yhLhm?rPWl0ZvV`$raq7ubyiV(s9iq;XDNpyXu75}MZoW=ZI!m($6w5vgfm(!gDBX;{+a(5eFiiCmPN@DY6xx+J<hJnKJBomMF##^#Vwb2(Jwrlm&r}HByD#hrY{>kT;WwNGIsu%*ESB!Itabu4vbK<*>qEcyp({cFSUfMOQL*s~H?7#c9^AddmkJkM?_uaQvaH@uqbH|mJ~0*mZ`e13v=(b5Fn)1>3~r0%JC5U!R`<A%*E+`3tGNr90xl4YZ6CU})xJft7p^~-h9()5%?n>HfjUKWt7|4o5<m?(>q*0Fs>p<9Yo*_}^zQPNbaT5snJ?()4=;^7Kmgse?cm(JdpVMq_I6I06DgE~(m><jaI4FYR8Vtei3o9Ng$7L+-5a^j5O2sk6eBA1=2|!a4UPs!1C4Y+MJORP)Ce@x0XV@_I+@Mfoki?eHQuzA-~R8L$24-ySF}ay0GWtbV;dh0jd*^sd=TjifX+-UpTc`tzXtIBqK017w1mPyRdVfE(4S5J1P6vqL`A%`6ipeX+;d8Hvm$ZBu@t#0rj4~c!}0%Xt2gt}3B|p{f`X^`f%QM+BKRqR4MvEhMJj?5z=t$MIp9+7%wnHxr5YujGLH_zuystFD25(l46Kd}L*+qR!G$PQJwcfilB-9$NPKdq`r$M&<A?Jw*H<v)j8kp4ir5im)~u_~v3+Xn`jy@DgbNKR7A;Y~Rf3a-K@MwcqWcKjv>%X;s6ct5*b3tnGZ36{xhIjRqYQCE(6y6<lny{x`%KkMDnex=9FY)}^+5#!4V(tk*CuCz^?N2!<#>KaFH5r82QS#TQR<2A;@FX_6R09Nbz+v`XQ>loSaqc9K&DIfTh58*EiB@j{V-S|izlZl-m}fp;uW*iU`edkLd()H#$%OI-u1wb6;t-QEQ&N4c5zkI_h-aifHat@95nxZK%0yd@|8X_^at+zUUcN8zykXB#E@YuoST!+hn~Igh30K$aHQ4;Zp|^1`wErHk4Eps?(R!!qvv`FiXLjv+%ezQ*=?mSzqxunyrr=#&U!PVc~{x8HG2G+?LtgYr0RbP#2kr48}Kw)NTR!+2{)KIiVj$`Aq`2`&dQ|p>j(!1A5^EA5LTdQDHC>33b%XwhQ$jG09NfpHOvf0`;W;7%BSAwJm=5_pbY7ut3fVqqpSm$_}pk~O^wLlC6B<czC6I!7-ul%o~eQFVu}TH<w&9ba{1X(6pK!GhLU|Ei!D&9&d`5kKTZ+8DsIr&MSxnBxSlWm9S*Ny@M|`LKJALGp%Oq|%FFg#&>LqwZ)RcBly}q7W3a-<!}>!bF&!<NKYFTvF^*>#nCDZ~xL8coB56k#2#WBdC?RB{xK%h1RjO3W1zNMt7uN`&I|oTzIDrcQF8B$oPMaP8WEVUCo{?(oEZbKLY?UVy-h79kLj{hids32Tghy@WPdQ>q*o-8z@(j&BOQ@1IjsY2LA^>L+F2$<(1Ty&zPa{U8SKy4Z?E^;CBYHc?mWr$%`m#K6MKx&p;&S(yMJJ)-h<(xES78c@Yy8$?pVWlXa5vp5Tv;6d%aaPD489teOy|~3Sn_(B!M;US%w&tUO54MNEgrVwxE-?up#eECVCHK{ERlE_u|~pHFi2=%iy9JPNPt+x%U6<^8Jg<l5rBGy6IVbW5k0?)XehkpZPk33gSVT8W(>lo#2@YX&%gK)XeN9%UfJDE&x_|mzI;#Ft@)6EeSQosg9urK+|aK(NQm>*MZ>R!FLC$E^fNep$aT$#75;KS#U{SJ*#$81n*%X|m`&uI?#(cFzg_Ex8!2;_2mx5#>Zn`9Sf<)L-qNEQ7g$<FqcX7g#UKPaGxc%r4fi4Na1|g=BclkPm6Id*$uk{K6JnEY0oiq_1+@=#zy~lW#d7SVxw8XIBH4%<*r`4VG?HXIuInG*zc7g66^uc~iR5?jDt|1WuFJxe8-G8)+W8L4X!%%J0+9v}SoJmGP}?b4TZ>xmYUC5c9c#6IB0$C=lGTz5EQp87s;edT;;MD143!1@y+I7|JE6`G36ds-NY7t=DoU_}d?G0YK;WOD+XQfbP(^ST7ys1SSCxqK8~iP!FlHpxYo)n&G0(kj9!uI#y(oE3`EZ(#nUHfWkzTBUBJ(SK#qO=*8kLFdW8E+|GhebCcaV%dd0eCF=X4YtrrZkAojdB`04)B3Q-@hZjRusqQ-+U{DF2HrpyB|8Lo=&KD6D-o3arUjOH$kO<S)aBigShk@QD+B3Oo)%2-z{x^A9wrc|p+6rTBl9Jck2LOQ!{q-L)CfbVv-mHDlpS4Pv~Q(gW%wo2J<*PXHr0#*kRTE7h(EUK|2oa8>;HM;eb2q%q4uz@@{7@mOs_&2hwAsbW}2h7sU7IBrKdyFcJ4mx&~Vw42`$X1jK7_78@giRU)p73?+)`Bvb&l{qrT{iPrc41%-YCPP3e(wzvYlawhi^b%@;CouSl=KH8L*C$Po>t-CR6a<!=xA(AC3#HkHaI@~yx!<dqkL{07(-m{dmLXmp9ant0NEu^Ru1E8GzBDk6W+VCD$_^3;x;F$BuDwcTdh(TVY=ppcG+!Oy_s%oZT{jw?8n?0@0=j!Q(i>W2v;5yrezWe@!9EaceO<Pam4)pSZRXR%vm-fH`7@$R(PVw5RpCQ5+c>yQ+a=GFB|8TN@gvN3o_)RTKJnP6I=*1vChGIZ6vRLmQC;OcOC8FNm77sf-W;e;+rE*D;zQOZix!V%@UzT*gOO($Dhh+xqGDLZKh*^!6R`ShFt&TBxE)MBYE@9&K$=)N4M*G_C*}MHIm^l65>Wm&g-7s${?vGPRX4V22PbO{^}Fb_Qm0s|jMD&}kGmZY#RWg+<^wDZ*uc=<-s2c2m@-@p!oM0ZobS<b3ze%?u7X~s9>PW~;jxSy{=ml2!eLcAn?)Va={c)LY?%|6gR{wovMTMK1(qMl{q`97X=(`(zz|TnqgZRVsO)jDKmZmwUPy_ug8hsoTyoA0K<FdRefA7K+Thj2o+16oXmT5R205OCZ?dG(n*n`-=bAjGgrqu5`<9C~8}98*^!}>5)-yErkb4pb<ap@dO_ZBa_i=<90AQoi2KRBxxK#!)Ihm@#wW04%6x}{(SVbbKq`<?;S^uyZOE<7*5)x8bR0iV4nABl^LSZdeJ6OK41IG`nC+`3YN^%fb1vK7LJ5gjan;q{ZbmcLLa;U3|{c!I0QUy@J9MBikvPyi85}>FueVhiZ7|q5_U4%hnmTthdppe>`h=g?EAOrvw+Q#4_h0VNC8#b`q3KI#edn>%Gz(g{3aCuRMScW1HOSFO-;J`gQ&nk0L1Z)?=3(8G%G^j&peRzQ3Q1ftXQK(&O%VN3NW=Cby5D3LXZIk@fmjK4GDo}yQZGwpqe?zA-{nAmS*#TzLu0M3498Yy{hBMtjz6VmqATrGsM1<&+)C53X!!on@_b`0=G#>wjquF21MF}7V6^hH3b8T|kk=X@i$EI|#jSaAC{9Y6pUI#Z=Y+8_>h7j5*P;m*30?-yf3g<OO#-{xL1;q5m2bs~H8^}m+zPXF(TO(J!kSNZX&BElS`kygC;?4NDRy^&3k1}lDrAdNrx_9R{7?ZB?g_8lnDyJkxK9CB)9^_2LI`&sE6oo=AT8SJUr_mT)Z4U|S4a`UjPeNC9swlxQV9Wwn;#e9M31YvZscscVVr<{amGc&$_pnfY0UbW6VdVZiw4+WGVEGZYEACiu5S!eP9pPal3mkfp=M)9sXd*uD0*$Wv_BfeHOmpZas=8hNBX>jj>Ayjl!K47O@HlB=l&6EVxhGG@zuo#@vztLKN$szeU^)m$;V`8!kGhY4)i$M;YC4)4_<o?{j{r=m+}z>h=LLb(Ha2N>aLd{JiS#?-Sr`zi62jkC0*a!>AX3{?N(&6>&w}B`v=okiZZnzMIm)yt5-QOeztyx+B~K7f1S3x~1EHPWTOv7?N}>i7hg!eisehTTrU;n8LuCFw&Vy&_x>6JpzUn?VD5j#=%PfH?dZke((tA@hhXq(<UoF=ewg?{9!5>1a9|Uz)74!gU?8mC2`_p75N&#BZ1yWogbUaq9)$Vos@jUm9eYAO&3XK+X6CIr3SdDU^d7VT;0N_Myt~HuCrz>XR+eF_lihzM4goWqk?T4jStWv*&2L%zn@-fBPwM+j&_EE5o|5_fr>IIFsr*}&2s!PBpp9hW26<6Eqok`%Rmn%sRz9Z&Aw@4x4)rje{`2j#%vibP~@y+f2{(V##tVS>yl=;KySZj9K8|bNqG0N3KMeepZO&sR3yo#)MjBeyM4iYh?K=E*w&KLrcC%}(hgcB`BW13w%B$$n$g329t;z3OsxXHAOB~F-tz-~5W)I{o`Sy17}#VEmVUp9+7k^^|aF)Y>TXN)`f0dnvAmNZNHA7}JfS`XMPt0E}v8WZ``Gfs1Zf%*mqz^cw)6AfvgED(6n1S0a`7D$6tRy*80YPMn?CTUNb%(%QV$zUb1PRZB)PjrF}XBu~fq0V@09UhAHdy<mVD5kbI0@3wE(s_*gTSMYmoa$Hc#t!j-G3&v`?wkYwEWhsi=?L@dpY?R^CDKK?)@m}<cNau?g1|YYfUWyv%B+lF!l@PB$y-dP(YZE1Rb*R}GgE#yg2;+Ii9l8MNjU!;WsLlXkFW#94@Cp>C#~K0+gjEd7Cix{G|oqkFX^}?K6w1tCtJc)xNz4j)FmFnN`Y|iBGchiq}Oalwf_FU?b7WQy{DepbKy+tqtRp*+ntV){hHTen$|y-)Hl}i*NHxp)Qv%uLbLMegi|O-@SPS)TW1nZ>=GWI<sSuJW77lUzYH-o!ej)1m<A&PswPwGu#tRvxuT-@t|lo)fj$>+m6_2E^{dVYOQSRqABIVNgX|4tOB;e2J_K&GRFg5qLBrLt|7xI6lj0{n55PvyfyW+a#x;9C)INlq!IhjM{BN^B6eg%!^mY`9lH#|gk}QROQ${ZHB0w2}(11*3?`}Ud1{nk@ZXOVg*lDeh4*=k4mzo#aT+102wQ$uc^o*#*VytG8mMk+YFZ!o!@5U!vxOY)jC#HX=Ys1fJ?(VuDwE}BE1bBoq0#)*8ZptKxW?eW37xG8Z(Laued<EFa6Z=@<PS^mpsA3lR;lePDTy&Cj1w{zeR1NjIL`jvJZF5Lx2rtrmYzjRbQK_$g9EsK78~9FDjA7V)w1KC@*fQ24N<W10gyHiy+7m_H$MA$_gqDMFSx&U(x*0#zF@&Hp1hc>O0SKxfCQnk6FK+*GIb>WOoTdhQ+>C0bd)Lr$xl4ICG+cV2yCa%cjg|PC_|6HZRXMT89or(y0S<tPd!`(P$9&c$D(8tCQP}40XSXVA4Mth=!+sZi(M=svdv%!C8(9iVfNr(5v6yKIE^T;@ait=J29fJn<C0{&QmEzK#=M0bvZ_dd)|;*5*?x8~V(tbKYb?BoE;eR;FAm1W$Ms6Ud5XhQAA55PV}9vze6R2tnF`SmTSyeCDbicAVBh#`Tu)v1(xdcpnk*k(sYCm(n+%LvXRgyl12hjfSgZU;NkL1H@^lm!CGjoZ&%PSZerMfbpkq$I*II?e{n8}<FO+GKGV}w*%ro0v%vbKF5Sp;*<SKTV^*}-uh3suT1_jU6V=bP1bt2mgx18Dt-GheA7{LZr4vF%_#oRf1p?Sr;NlY7^Vc4_4zi0nTk81Bi*PXWVH14e<+2wPs4GWJsR4v{)E!nE?OcLxAklKr!jl;Ex3@p(R<pquQEpDepOZgFC&5{}l^*vsuqd8yAyA%KV7wb9t?TpwNc|S-%1~F5p)I_l<1Yz$&_eyV?Qe7ti%QzrTrufTh0z%;W+yB&I^vYo1AD!w&S{EZ4#)5BH;EOVGxl>V6H&>SHxd2dIhhfv{&tTTGE7MYe3xy^>J)?bzUdTQV3eETucu52{JWB82?Sou!!0LLyCTp<7(&JEe7bh{tkplvKGbdk~a2vb88h(Ce*(~2p`Xv)$w>;=OS=6INAr_5cis~d^7#wi`_03MDvc<!Oy!ZkNGL2*P3*#(m?&WN0{^l>Zc7$aY8#g&NY=@Ncv|%Oh2T<n>uqEV}@R!GB$&T2&;n-Q;LfM6TgU6v(L(Ha1X`MwtK#fjVM^XYd6AD6%$$pjx_KfRv@l4uAi+RWpm^k`X-Q3(eOnz25$Zes|l-xjf;Y0iudQ$go&8g8VealpwW*<pB`&+yRfOrwan12-il7j=nbZ&{3kB2WJnAwH|DXM7IC@dCCne)P$!$f+nGE35%SnnMf?v{3iOZ>#)tDUiT<vFxA*M*7sq}TEU`*4Cmp@w*7RP^#tKoDU8+cJTxZuJW#r28i0T(Yjuc&8;*iKC~9P|af<(&1iK-XTW=X6<)_uis(b2$o&<T;0IjuI2JL;-FOz!6#v?t)A9RR&i(Gg*vrQ1pjY^jd?oKt;7(&Z_vgcwt~GYcu&Qn8bTZ*TEavZtz)KgN}d$|OCW#;4hTcgtiQK%z*uaJy?X=v#lS_0dL~_yU`dz&$^0=dI$m5I3cFWv(FS_g8PRra+nGq4fMlHz*3*M!@)E$cy>cg67WVA={Q|0EnOt>K5hEX|heA-)0=rO5QH+D~T1et1_}p&Q{d^8VO@}Zm#GvD;dc6sm`tEz7dVA=kmu-CGZ=}%LbX%8m?%Y_Wp?_I#r_&PBeuopgOLQV#(wD$f8C<4NY^cj60OTHf0&@F-35eP;&&wby7aSQMIJ)VzR3R2nB4#K-Xj8U9f_LFu{4j^#ym;Um6;`YZ+@SDh#l!IX&MHm8XFxlEcl8N@_8*(OJ(FI2Xbac_WH)1Eoe4Htsbo&Q81J#wmrzCC6#{&){!BWa4MJ-|R_fk#0)v1b%xxf!ko~C>!rC-ODS+*AnV17Cez<39k{<1RF#SSG>(zvRF*4*!MHM}9K!!=V_NAbU%Rd(cFzp%g3Od-;0+ZBNYe#{@H2G63u14+&^Dy;cJ0~mW5{S&nicl2J;AB~31c*{<eK@UE7e!VH9oABOTAm5yU5quuI$(<rUfIOV+m|Mm*&lJbX^6l+bR4CuW0o`?QQj_;e8~qAJPjfq4Ek}szkZoH87=sP&MNpok`FNa72S}oq{7tG;(3)&;G0h1ZVCprKMhcnLjP&$n6fhpJ{rF6xMBV|&p6-vbsEil69}1j$$+oetbe5*4mg@YsD6RmdIaq3Aw!ByO_137De#gv)wECPN;!^FATZP~{$?=+9Yp{c*#$UetK1W)pH6*cAdU6~aIme$7mWWA;FAw=1s$h6;*n%pn#72?X%ESCn3fx~5+r@_ri+E3NMU{e5qcg&33+mZ588S^>L=D<Z<()-6wHKB7=w$4SR+?Z2w!aQrA7SD>cbiRAI!{*Nc?|)2<`OU4UJ#zP-s$nxy-|TP!mpcepo63BMfAPSP`ik+lGYwZ-<1LigQ~3m~w@y_bQ3g1-?}EoY`5a^jF!sAvV1b8Ti1;p<o{bP2%z<49dwy14IRrXt+qCl6PmcMh0b>MIeoibK-Z;Yx};g@n{{^KBVq;J!YA5zfZ)%q#4Tm=h!Z}%2?q{4C3XJ>O<A2#IPc^?R@uf@T=1?y6)}4)>N>T@3M4DiYf;1>^+CyT0LXE2{4^!U*|M7=;TB}qd#4Y38K>$OgIxIN7E920}D;!uz*Dkl{Sshq>L;$s*S3i_<4cwydy~_NSrF`X1+dXZ<R8OPnW{KZcF4sJ^D%ij)WLJ*lBPUZg7!g5=#4HWd{#L7e#dst>kGsjvxGIgWI3qU5#~NH{E00`MOOoy9LbDb``uS(!rtft$nU%^Q5TTUb(K7#ZMsU;Y2Bf8s_dD>B|pN`JJxuSzTOMkUOP?kbES=nu%eTq!WG@^zel<jPGU|-853Ux)g*Vvc3+46itbdA%jB!hoOL~)Jk2KCAtYelG<`%47L$jkPEb@?iS=>B-=^I6!GSMJ&pbd=F&FhM-K`}l@A%FzVwCh;&%<!eK@%q`WVh>0}`;L8RQWkn3cSq+P_a>RV#`)1#gR=j&7H}PI`A!P2SdiW>fT3g#e)g?VhDmzpCRturctfjcqT&(y>YcOded#HK1X-?Xzuvw#CZ==GdT3Tq^JF(MZC<A3U<Nmn^imsF06ss$@rEtC61@KPR+tz?=+o(Bxr5R<d9nNELKg`sc!?WBrn85eE2@IiDlaO9mUtF+tGo@xYNzUf3rp6(~N_@N3_v&gwH-X-IRMxA8Jv7>jxmQXnbsWVkkr-u)FgwvKXqULin<gzstOrnsBM!%A(<a>t$XCpXOX>{}jn(_=PJZg#nE@%#Xw!CrQM#$srNYnuQR6#wUut!1Xj9J=F<u3-By$MHPAI%aL5QkCN4WC>($ihy2zNLaa?f1=-tbk@byoGiph{><Zm_W5G%mYz$Chb2UW4QlTi@KTfxMc~WMkOky#%H6HQf(#C09F_eYfbU0^xtnpJ&xiD7xsCFyh9#{GaRNvV@IUuQtp<f=@Jg~XGrbDX`xk-g*GMW!1eP@Qe_^E{q*NJ!E`N&>H2mJhEi$1b%EAz6^!zo^$c{BWJ|4~&m4d7fd0nJn7)^;yo_vc_a5+3>7t!B^?6G=SUG)N%j>4_y&0y**j(<4erCpzSl@^#3Y7M}SgJK07C_3I!VaP!~tN{(HP8`MMICTKSS9d<Z=r~5@T!$r&wRc6)AS%Kop`wbO4a;z5AYdbu8Avhsd(ItKjB9*RX~|~?LVy^~gfl~?!?K<$#&0oEL2)1SnDX(3uvYwZ$c3xGy^H*eM*(C73&hi6zrTFBh-%o?twm{u$h<Br^0Rh8+Fps^VD|#nJn#f#EcW&v9yLYCr|d~;VJOIU(|BaHU&Fea4UH>0laG+%dG;U7{}5Hg)zJ3!vN*wt10cU;Bim!TNk*Oi$vuh#EF#FP`e-HorTQ3;^)+IdAd9Yt`EKGEV&Dzo^HVs6Mv&FvkUB3N2HMBoaLtb2Fw5@YH7F1u%#l@sm$MF{hve%b%VyZ<ivc{PYK~i_=+9;Rnagz#f~7K921>{xw;Ii{!2M6$LXc5>pLy1VN2ArQahk|OPUGnV<P%!M(`k%z&ehVOFd_F2Km<!UGGNH!d2(#tBq&<lb+&l5(ZKJ37B!pp{$Z-N>g`ijNk1*|8}y2L>=1B7Wj^F{)4@DcBJ!D>JJc481rag!e!VsifWO`(OV!80$EU%fc^IbE@^2(~j&T#IqQ`l}b(Xt+uom9!NtkUs1petAx;BLEay>NVwH}qQ<np5Wj$oNru?}Q0`8Nj?kzqrCm%S<EIawq#AUYX+WLFeYzyOQOw~wy+);Mn$Yrh2=SI13a>V!9}=~(Z;kTLNX9BZK<F9y6P<UXLy2MLq&<dcFS;megIY2+mx%CsoDJKbMmf{;ySEZ?PIuzyY1wOU|#vJn2c7uoT00rV#<?(_W2G0;M#poF-cogGx^Fl8Y~NCaahkf_j4w}>jb?hyy}3XN!qEaH@<o%n81xf)Oa_jMj=VmJ&iUNq%66|3reF`C5=e6985A^=`thGyQI#pV+)@9#&#W#cha*uB2HpfJuOrN8~f74<^NqxU4v7?qnJ>HpY_U!^kNXGxBFiTJ{XrB-As<(lI$3l0!EQB`PD$L24WMpsTYF>_im^&bBil(xN~K<N3^-XjXO2Mrb?Qg1J1<N`W65=s1;@dQdsF~!)%R&&0xT!L%bxll@!oATXD?~S`X7OH?G{5eUmfnIO}d&%5<z|H`3@!K;&D?|XJIo2HwpQgz5_sD9Yl-X2U@<S_N;D|yb+f^R#eK9G<3N#s%Ez6f#tYow5Dr4zL`_W}-CGcV0?Ufkbwik$=AHF-4vNxVCa#=+Hj5RBaG_vLX625kieqd;>Y(T6S+}!S1ba1rZI^u{HX30-i>F|c<?G1Mui+v~0cGpd>0AHO^<&U@~Kf)H*1o;aeJOn1q2CHLaxZ$V?7r7E3WUyP*2x^Ssx#qf-FUWCl8g)U(_dD@Mb*P-P04k)_zeNlz42RIQZrqh`aHXafpXPCofJk=xV-(@_CwYMidO48Mv0j!`^iVco&ORBr2j6w6N^RBm70uVOgtVzIFxkyF>2bE}ku`B0?%Gw>pn483wsH@R=5cA}lmpOEnTiL^5!-Hsr9_(&8<aiino!S{lb-k{vy^Bnr?EXsIvW&y^cG{3WWmG4OTJ8A$*us%VSCxq9huIQ|0Rr~A<y2aTD%|Nt=WLuf^cC1Zd+(&f`NGxp4(?m(hCZFA&&DISZNy5H@x28Z-V3_f}x|RRaP?%&)M*U!xJ6yJ1qBLF#mn7oF07folYupy@++=VH5K3Axt$QBS)=2Gmw`0CsvHh$BZEX!?LqKx++Ar(@^;(56bx6^QV|&&rNgB0g*?YDGS=cGU;9!rd|NX-UzpHY1jiy?PmNwFhh4RgB<0f(4i6zn5?;V1g1*7tYX!R#&M5SSW>3Y9H8<hu+|IMMTgILVu~aHZ<KLe{Ewxv(B#Z8fZ=N0jL@di>O#AFz352O*a<u!*!7<xjS)Xn3Rm*bp$VOBwS3024eKzB@aj{}RLZ4KxJz7r&mCAfSi)NXW|(3-X%6MtTJ9Wz>!v`OQ1|H3CrBG3DG2Ae)u!kAHoeK6Y9$$oxp?QmMqsEiq1eY2p1Rj-uG?Hvsae*D!3l3K=s_LeAQ2ex$mrHa-bdZaxWY?f?ptbcpML0MbqeKz1>PD0AK_Q$56PwUOW5@!I@mYcKgPFoo}=<uM!#eaJ_5JxG#*f?VwbT1trMszNvkd1`1psjqBJZ~%jO+-j)>|bpJCxh-S~&*AN`YcJUVr#!HxW&LsnS<Rv5u+xOts^RvqPJ%b|gO7%tYcNem}me8;Blb4%}*z-w0{PC$l3DUrp5K%wUv)7oM8RiXZ<1no}E438%&A3`%S<7Y2Mz#o!g<hJYORqVCha}E%K)^#8}h;VeNb8P%>1+KTNNoFy>{GcRBwq|~Y_JSGdr(7&m-5I$RbjcUeF5>pqS@O)BZo%N>ynQwqsJDeOAOILn_KmXe9qT*bm4!5ClDmt4cZ6~Y{$C9)i4*$jvP}{;mI?lBv5+#+Blx`hN3npSA1a>cW-QkpWA(uU+Z4UW>ou{(+T*<VmV`nw|MDEa*PZ{*e$wuDjnd2dR%DP%>4LN!aAn{bx+hmtD<rd=pyw68P@<(o#n>bgE^*>b@5}-fYW{X<jaXuTEvfTc;!JtI1=0S>BG%?Et*ijbQf)8%vSpzJitidbs4zpRg_eNPMTW&A!nQ;!^&XL`WWGCpEzBz5pi*bkI;TQ$a3j%RAgPZupkk@M&c+bu*)3}YZZ$lP0$$vdggXj5&+NwQ(c`H!5X;O7;EuwziDWfMBw1S9EYBE#!o`tKxFabn$b>t5k7zeg$-X3m>?=<Q&4vhG|MOtV@dQz&TZ&o%QW38WkE?eYF_hRi{Pw4gZG0nE0Ck5DXc&K#Zd;UC^d@HhJ~8swTi=8M-X=J;&aj0v?QPG|Ge-X1SmiNO2bkTg=x*QgOsI@od3ag`w{d_;bToc5<m~*d6p<P63>sWv-&J=|?YG}fUYJ6_H{y*SEG0#nomY^MaXt&vgk?;SO5GGNt{3+20*yXpWjm5v>tI63(%!IupwVQv-_w9#jY$X5#S5jDb63Z*F&*rh8BMCVLqBog{ibe$kvi%c(wJU)1YD#nB%?rBM<{RL8>Q$yxWXiE+#btP3-4RcOMR%8agb;4<g;m{$Ji<><3ABqQ;*ZNGoR{`5zRD4KPLik`qOJE?m_1rfv$g#F#o{$6s{K~C@RX-a10z!)yLv2S|R_M4t-#Jo^lXLEYoUs+#rf3_gO3zS(zmtFOj>erC6S2E$4R6$hmbndo?R-&jmPyv6x(q1;e&FU6pGy^}w>AV~N*-MkwMvfD=JqBUZ(=RUVM4Sj_Lq_-mSKD!>!IkpkM)hrT&)vJX|!+D7UXc^U3VLxWFSC(K1$@Gz{xi$C52<+&9ItglSXJ_LACf)o^AkU=MTckr!bGb_vK;!@Xr_NE&^ZYiH9DzhQ10)Z>8J?!sLPoE0(*=K=Au;SZ$QCvE849bFajnZeP`vOq+G;K3I=O6po1uYWf5_P%}2i4KBd{2d)`A@M4I5r*C2nvg5mFV%Oi3#Vi6d^yPu;x7$UG!*&;h`%v^DWHG)b)lQGgP(PH$Jls)omq(lJcM>A(cWe`~a(ybI2x|aHO%$DE9Z2(1$Pz5zV+r!NR)7p&LR&A&kz>X46|rY}X|!1>fk<o;_t6%KqY#|IJHR$&ku@nF}0A{w8jz5d?3;jLI7*!Jr1NURfPYdAZXi$bo{=w)i$^dZS;8@|U4QUZp9RV@||M<E;kgJ(u{COxSu!&Fu&z>_4keq2;xsD>OJ!h{ruz{AxR+!i5nARb#&-UK44!J-UOM#5Hx`Wj&F4&xJ%$cCeP;#eCLN+46v1-hA50dwe)jLWLmEt7V$rJ%k*0MBY0M_3j{Wq-F_maYVi^)9L=c2kqit2Rp6@%tijAtO(M6W!R7~CJDAxB&T=jOxwLAYOaMXR-Msym$-nk0$eK7h2HmUP?!A@m!y=q)WBhPYnn~$5&+y};}x(Fvi8vWBXgPP%<OE$!)Bwy68aW2utsVC4KT~brDpBWx~odGU0V5=C`)${rk497<*Th#gNBXV*`O+xG0QfB4YLJhFScn+x<Z!{xNPr}R2nC9qAT1-+>mBy(_Ifv0Nv6tn_$_M?~x<=Q0O-Gb8T?u*_Wa{liVgv!rr_`lG!97eBHN%YQBikDYHb6N0X#&k(<LSazL0(JayfT3Vji|nhv^>ssjIdnhsg91Sqb%lzA(koDE#l3Q+frJ>OQKIb{D#$D*VSc14=eRhpvNFp=inES)MY5rw#yzq&cbh=!7)t&fM|7Kc_Jj19EzCtrdkGpiX?M-Zfg&<-v6cBx?Dj}u0xd)C<Ny;P7zp~TX}EA&@vGU2yo#9%^>Fs{?fz2Kpi;t~+au}14de-Lzz%}7J4ye&A;V_^a9#UIRQ^YaOCmtDvkoKKLnDv<i|J<TG6$I*wcvtE1F5H$+*J0_9xH0p0!`ACct?*&5ba92SNSLL1z8b*n$rH0z#YqM0BT9TMv>!q|x!7@ik-C^YnH*6bsFaYWLwa111dJdyo{iU=$%Lwl6W*R96(MK0N?=3)vqJtj@0fCo2E@7Kkl{u7oR*VGgUFa~3v;H5;_Z0@=ZGbU>dX>~_^RJhVTp5E?z-zx!nmfi?Fv8j&fQjh_3R^TskJV$qn}}h=b_Z-$TR*I)#VE*-f_-hsNi;O27h^2k4pPhikk;?%ObYPXb8Q6$%c9TV=Fe?=fYKai1)M4cz|_b<8|1%IGauVP1Sbp371za?lyKb1a82|lxL4@9Pnr=_U=|WzIhh)YHHjH_`ADRvcy7iu*FsDLOT+Y?Kw)PsRBjIU0ARv1EwRK?D>}kYS~(%>n~J_0gQcdIGB(>G#@%ehId0-lx(J-|vEwY<HiOO%c1y?%S!8S5|8*nCVC0&r!O4^u(ZmcMB8{W7ptj0`TK&)Wq9pcAcAPSok<Z0mXFf2i(DGmqwas!=iMqs)(%yQ8Jy^G8(~~!!Uc?=tDxPkPY8vH<^2iX&3_+UhS~UsXbN#Q?Lq|H=l^{$W(Q6rM#TN-9Q?&*g`4vL{hING@MOznCel_S7bCOW-8@+Z+ouDw>ic1+3pK#o!>VlcCh?8>abVP&L%P*%Y(<5QOS6z_kYsB{D=ExF)PB4dDW7S0Zf^x!PE6SaY*6|hlQ(~=HMoe{OE@^)eJ|PxzP{tAx3a4)XIv|HSCM8+xq=I1-)tF5j=ip0E--(l34S9*<!lwS=Jm3|WS+Ew7{$$|F1U;ViW!Z*fwt%^{mi}W%#!qmJ#ow<S>!qfB+G|c2zMjMBl@`l05?r$@3Q?+<XiNb_-$L^Is%ASeL6t+d(LhK6kn!V|t{sP(yg#Sa5i*6{6x=s5$Wgat2e2r79tJ$-I_eFDFuvaL#L()HIIVI2r^CS_GEP}7MS(DDkN>LM26EACD+B`bXXM56MrempINMfg){PzanlR-tm#zZXkV_?rS%_pQ$be=gox+>c^7_OXv6R7j`Ct!$+Ft3zDjmY8*^Y>_5He*`R6jnutxcP$9R$2!`Aea)LbTq>yHF#5gPLO^A<goBWa|&~a?>vqW&JRWjfA?S$#&vuglYO3B8CoLof|?wt7A$V;N+vTm{l-sGTRvs+Z^$WF8Z@Mte&>s!je~S#zD)SCtD+cJdjQmiW=LTnrepJn-?($+RGC`%IwQ#MFB!RznQ45Y)_f>1x2Pj*NiO#Q^x!=FZfx$jidYg*yF&m8*w{vk8p?`i}%ka`Jn|9%;a05P(}<rAGh%{P`~<uuG*?{p}-KQ^n)S3ZyVvvpQzi&m452dZKRDs=JHPFRksaiPSY%BNP`>fqf+8nvH36>srn|F>@<d=KOFL?VKSup7}-G3yh<C+o2vX&Ee+YLQiT{Qm{b0eRYNaY#cAI%tfa3z8ac(2H%#yi72+`9dbr%ax;;QXi+bpYXFv{eFL{&+eRHKZBE@5yI_Q9dCbyVz&kUCDb7{yu%(2CS{U?r{;V#aNpc1j<FG9SOggJRT*P7eKUcWd&q0S@)4Z^g=dsmFe?kkB?{=bpfk^S_lE?XS8i|Cpum%(>00s|P#v<Ri+GjGiKQpShPmNGtlo*rdXyRgVJPQ5J0iHfRc*EzP{iSkBLqXGa@t9^~T;k|ObVM5y=#9?PQDq$=9`GVq`o(jYz<vwt71<?@^SXz6uG`!kQIVjauec3(lNG8Z>c(hPk&7?gb0o`hI;gvks4DO~`3P_Oo(3)7Or0IrhDV8fStZi`m!p4J}JN@OBML)H2r0P>U-0VlaosqD!{7wRN<LNi2OKLplo{a~lS`1vH0KpxI-Ol$5*4fKvqtA0(a2xuto=3-F<A%SZn+gfnLoA=gyA9rd{V4-Cj|9B}INXOV4C#P2Ui`s^l}yREWt>&1o{*!>lahR7saU`Bsy1cJ9!&$Bin@0xrT1wrljXA7LjD6w6Orl{A4s5lGZoy_O&*=c<p6HxW4wMUQa~67ptCBM$yOid=|>k7hmxf?aZV6ug^*gGWoYlAV4k#ZI{uuM!Y6MZK2Llmj9qd%N6pLjGX%a%Lk<_}W@S6GZ_-ykBh%OdBRc2b`buX)y4xksgfhQeN>6a22Ou85;yv(L4Og@*{|tHOfTB`x5TFPCy-*JXrt8FTf$e*$q!h8lxp3Uo!M>n}(@2{vM@0a$u1SC|Q#-22wH+(>ckZV3h3J1F^Wo)^mtOv01vmmXXkLd8-(xkeU2n?yEIyw&gUJWze;?LkZ?zId>mSVKv=k_7g<jTeyMT1Z=`e9TX7^;gF1<Fx9ERWDkCormA+L)VFyxeSm5771KpE~*`E)a;f8b#Z4G088=h{5&4cf5_gUrDAMwQuQ#}&(rY`nNzEWvMUm#=w)93#n5P#~KBy<<o@)$3#F$NNBJ9}48FOr%=#Pd=$sV28rPCtg-_z{lce5EYesib?X-({72)fkRi#u}I|LdA4CgjdO%05Fz{!qp=M4i)duQyV5Qdn-MFWl{8u0Z*J*VZQk8$J<L0J53IvN>j9Z~u^$I<)Q$!;KS63dDk=Pgn>oP>lHXN?73_d(0d6G;loBOhwoE?&qomLJ_|i=fD(UrD6FJ)aG9lXxbNVfV<EYZoj7e4j@n;hkYd&nt#S7{O%8Txdpr6^new!xc?+FBPn7UpWW~h`A*)k?0PBtno8#z2DSr78ahXcdK6$XEmutpTSwvFDj9BUy{HK~Bv<CzwvO6ot~;`7aIu-khQF`>V>VKW$;jN9JKJ6Nc&G1TpcX+7VIm5l|#Q?2m^H3RM{sU`GEvN(exBpNF`#dC43v<ry`Y5fM4(0+`)DzG=`KrQVr+}R>EAJ<xhPf-^01Q$qqjFKP2#?q!9R2J~eS5&)Q-_6Cft<zdc;PQk|pO`{gtXaNuJ9in^O&dd|tJ#8GJBnJu0<4t6Kvc-bYjEYJtlSVRVgd0*dbZWJvuC;;jLVMCG@(|=?6{^Yy?EKqMIw)nI`Dh?VQbs;_=Hs}UMXgom5(5M>EbB(j4SZc7|Sc}ASTdNiI5(6iFxV~)AGq}%^EB&(`HoJp*dn@L@9ss@GuN+m6gg!oY)5y``i{BH9L=?hq&$Zxk`EwEB!1hzh&kKM)BO8+e^u1$><XiQ~G|UKL4yNy{>V#ww3=2lKl((6?=zNh4e|c?%xweKd+_%;)O1CmPQ<mcW*M=xM#gSD~CW>UREiJ`yB2KOM?fJ2h&5+55QaqTAxk<4C{j>oX%gQ*@7a(d1Rrp;~6%9HlvoD*@~f8=h4^@K~=(KNXeuTUBqHvw{@&qL)6iR^&@k!2DT4JQGy1Y8rii~6#?P`5-0hb0UQXJ`!?iZY99*n_E(-Aj;2ERe*NTzsyS~}ZK%AIMWR76h|1#tchpH`$$En|$hlHL%9%S#?G%9FTluIQ({3Q57(?b>u*&LCu!4Il5~i`@u}q?UI<>mXhc+BTNcaSyRpv~L05$oX1_~2tSa4h-%LwzO3gwgKo|5EO-O};8-Ht>YHlW-d;5<;8ur*2dlEE@@Vn0&ASI>$R1oZcil%yxcFjG3(;Csh8TaBxP&tVyHw=FbM+H*2aRuuLIcRNTL1V|1bBBAX^2cIZ1?3bdgtr!aso{9yp?p;2z<lkq}fC53|3^MFICc{lr((Gmic`Z|SaqVclA0}r|fIK(#<Zu_uoJ2vHJ@zU?82#C}V^7!>S1<Fe63&msw+FE$%i4hB8}YsA1^R&%3l>WkpyA2~Sw(FG!i2+PxSXE^3je8g)^}XzLC#M2zG|fd&&GmPD^r%zFkrGgdM7{rJVjA-%r*sjfdMGh0rg0)Eq$DZA3w_t^%@7hS%prJdocr)Vyv4r@X=zJ;2WCFEj33Yl`%($MAJhRM{`v`k1HQEAKn;<;16(Z0!+~BS{5Pg^aDUo0aW1uTIOseIWUPRIglg_3=9mwfV>yBSzW`&@WCF`-hK8)7u6TdX|aE>)>;F=0LjeE%#{6?NJ4h-pc@SGQaMWkM*?619gzYqH78UGL57cKf#<UOczsKwjB<Tm+GV@Z=9biXHAcs8*Alb3g%F8(8_$yFz=3siFgGDV!02N@N5?Y(0zt&}a_z)zS62{e!G+N~I+nS7P4teXnv94hKB~bk47~C}3btuA(ptsYhS$8|-J-?(8daEdZK+xuYvYg!m8ytlvLTzVCu7%E3e~O4Q>W@tc`%D8(Renic%elFR@Z3AMJ7>ov90k#(e}>tGpB(<YCsJUR0;}+DK!{su+v}`5(5JRLmxs<F*v!p%C}RQ^w+90QF${S8vmn!fMv)AFj#mV3JV}E6o3U0FgWlbl2V2Q2WD+Tn2c&ehYcT*UNeoJ#O33f3;bZo3-f@PHO}%tbu1Q~$ay#^qdAYr@<<jUjgzs^$)M0?!UN*skuW@u1`P!~5!l5?h9v?PSU`MyNF5o-%N!;|VDKn_0RrZ$R32o|PzNx8TrLTFpTqzJ3v;wAFrk6*d}KTvI9OWBjhM~CyOr;Bh?oZt8jnT?#O8&lUIUK^G%^-H9aM^38hmhG@1ZaHX}hbRUj8E9LUmvEd@FJJ`scYLu65Xdy}0y`Pt$MLf3>bTA8z`y`%1-3yi|AZrOo(v_?_+x^Ksep)-M0W{(SC?Yu7LrJ5`t8)v@!J_ODLV#9oKW&#P^9G1DEdKi&P;F`JvOJ$14EQrG6wL`TlU)xUU`5#JXR@h|T(`SH@VojG--dio(F9=am4;@ajs)?JJ1H&^m|u54fEiN1TO-~X(R*~u8rS#pxR>l)9~Ud&X!*wOLWa>?&mhxKK+peI-5-I3$!?`4d4$h@QYcqm=%ZukKPl9FCfj*XnyeIZI`=Xb8@gmketO4Jwm7PIjzuRA>px4iLIuUSB?u$w|1QKHw2_*~OFem~9X#dr{oCDYyx=(v;u%wl9ttOGQdYanLq7%xUwczIdKws)#+DdnneBC;pX#<9;|XE-(`bRG*9mLVyX$t2-j(wp#j!L`Y$lx@G2-Dav*_Lyqfx8qi_n-d{QgnFIof<x`%V)4PvA$54z-Q|6-UllMEP|I%fv*S%F6O^p$B+pYs1Be3+oI|9gcX^JO^P2q>VxvJmy8~dOIkbe=&izKxS53w7jD{PU3!PZ!BrZkcue|ko>X0N-2{yNsNGCcuUOr5=)Hu>7!NJ<2mBK?Uw#&+Suq$41lDTYjs!KXXeYsV{Q?2FQ@4HG>e0$vc*OW*PBU%!cAO{DkrQ_hxr@Y0Xq+Vj{`o^}k(g#cLKK`dqJDc^%nI?VZ=fqlh6dDXJY!>U|@t*g#I;QFqzf6RV%{iFGXgH4rj#k}G<7eXg{%gIXFSKvUX;EVG<zX*R4TzbQ7ymID5UUUu)p0kE2R06tj)z@<Bn-3QGx2<U;9Xwl5gD;AN<9Dp#A9JWk!<5}C@#*~*l3=OiHQrmc<gdf04sbz6cLxFQ}-<0O9aS*NT?bIfxB}e7FY|i6N{G?8D<gRr@NSa+s}gr5CfA?Nx3eM*$hjLKW=c1<{QL|w#Xi!bh~?&j(LjI2ItHp>>^H+5qU77gvHilxQ}H(+*#mVSO8GKv*39sEP07D`$DQ-;pN?nJ*r3~3a!YYZ;B&yf6?NsB!!Wo#;BovUXVggQOfQwuvncFOW|SR1O%e}+n=8lxunNv0;S&{1#*e)LR0f^aut(j({^E4-Kx@a=HlQ6PFO0dJye;9XsfoXmm<S6AtZr_Pl<$o66vwa%*KxY_^TUL(#^M2A=s9hj+jc-SJ$Uy8;qvmQh9&TO3&n*a584#&+Us$jdoELqg;&=rKm*1)54NrG^L0#$zYR_NJ8a{Q>Y1o5(AP~$@(ym3MGV;g!WafqF%!Qq}+uP6OD%QojS=jgTd0aVwI5O0a|T_SR;SQPMoq(PWYjXBv3?I%>MY5Z%Hrcql6?(ftaC}q*i)W_FbcYZwQJw(p5T|O-2*3U%Bj<-g*sh+9ztp_qVQ^YijgeY%*B;+{tJBa~#uM8M)Up%wkJ#&-qWqSBUKDnh&<&Pg#1OeAKBS^3cJekrHhkee|A7Pgp2^IcFrLK6GDK`P;h}QJsOrK}CfUK~mA6A_7FAK!^YV0wsc^LIMN`3<_W%k)Q$rAP|T$p@M+~0yMyb2a$t_3I-7jhyWSDK?MY=m;gawLWKkf5CRg2K>-jBphzm9i3FQ~0tXQeAUt>w5g>sypr{8DNB|KKq#^<Yf>0#ruhMSi-|on)W>HgBsFc}QoUHh5mn+=*ocoN%o!e!*p7X8iHmgKh%&FJWy9OP|HuBR!A9QE+-CE*xx2M0x+<fRKh#Y*+k=Qh8?+)A3PMoD$XPwd!Gw)BLjcX48(xvKq=rtR*91m@y8~aP%MZHLq^h}v<u5nc60b76bJdV|nTO0E>X^$%()ol;cA}ZCS$4L=q0i19sJXp*_f`dO0NJzRWcXNV5FI@fTx~}{dx0{8MG0`1s<yPwK`sj;^JDGD}_L6ZiG19Z}B}cqk%@)%p-?z79D<017H6D?6RIOviSN)3ldK`Aocq*GCVrR|TXa7Zri5D`bokTxTigH|rc6Cp`SA<!?Y*de`UbitdQ}>lsl_ol4+1N>@E+)iNH=JLmX?w28F&NYELA~AQZ3$O44BdLyxzf8{>!b~)k1shGy~pO>I&5^<=4RE({WYbwItO#xr_P<ac0oGn?Q~to(?Zr=-gb{7op8T~pGMki{l)!0T+@vHJlkk&?B$X3ySa9R;~EtalSV3Nt3#~dXPRywp9nso_fwd6C-H`Us2sBj#(J%}tf#%WyV|J@Vps@^`FjM3&u^VIHDpd*x~T4x15+*baPXyVU#bhuDY~OBs0+v}Xzp>G1{zp!{p#ydFE^B~w-Y^HUVBpOsoun6c`z6c7?IVpRE~uL^Xn#1A}zaX_R#j&d0Fl_6N7zSH}fo$`ekaCh2?t}$<^19Szr<20CE820Ym};6v#wEgf;JTp?Ve{B1uhO@qIWdqGIJVp`>61ld%tT(-|RDeSqQ>S4whPW8-*w5eo#AU#KLNDwVY>5F`QPKmZsTlgZ=(c{Cmn^Dyl@1VYM`3y>qUNGZ@XP>2|Epvb_$00aOK01yDN74Bv{J7GYSo7fdaF@v%NJNz&UxsXz{vu*U_a1|x~c$~vN{I7x(jd{h_&hdy?fryPg-l01A&li`HUYvsHlCqWjkyDy<ww^*Eg_|qTP>TfhZN8obJ34<Zp}g;Uh4&#qc}81i>BCD-3lx(o`kwF$3D-;`!>~s<7Zfo_Q?SFaFRN5L*HVj4E9RE|$K=(!rJAG%(C8|7xezpT>%Y}TSE>ds+?lOXNGf3qt*<^1g**{&vk}j<k;({`=nnk!DTW_#KQV*gawC_=AvUW?5lmw_TZo$hU{uARH6LL}qJV+5afpH8;7sVO0*&^JZ-^$1rN<>Fi6I(Uq4tO{kZAd#r<H3VBvO6zn15nb&lUd{yUnH}AK^&Die^=|-$;b>#X>}EKBJT0dlQ!(ySk6dJeUd<SH?MXP73|t-+ZWSXAObbitU~-)Qs_3(>juOC&#z1xHhMXa20#?osk-eZ>5uqCyG4u)2kY+swUZi-?BO*=U3jkjdlR+u8Kzkxx|O6vtgqJJX3<31e32M3TF*~*-(wokQIAc;ej)ti4IHwYyo((Hu{O%(L)FSL}!Qs_lHPxJ^`-Hi#e>0q(C-MY%tHpVy%4j%v4Y0%?`~Z=Ts*0XC;kr=C)s$DsFBcm!V4JZAM_BKCjzUA?WJk{eg03cwOKH(r*9bX(GF-M@ecb0hQ-f0$V-Gh2F@k=)=>D42JX?dzDniki+3-DoIR+o@Vf#y2rW@woK&3Xr;!)NRdxrqG-|*)OdiYb#5ssZ9_X^OY3BCg#njJ_XF|Ckznje0m$&;z^=r~3V@ka9tNl(r%jo)uwdA7FWwSJo5Guc;hvk;yrAj>j1dQFJzb&br^K~Xil(iQ;4nmu(nZbvT09o1_MW9D<d%`kxvBHZEW1TNj|jsEINismdPraQUeP;{cYI2)G4f-Qr6U=cqvB;eRpuDE5)XQ+azoj+iOzrBmoP%AhU1*#OZb0%4WEn04h{-Lw}5--K7fhr7Cy^_o}5ZEfG~m8+5bc|fHi^2m8jtVrfiZqQ3QY^N3_RNSMt)Yz2lQL_dgh(@`bK@M)<JD?t(AcSO=m}C6ZbY7<mznliREUG}2nwjf&+S;fJD#kJchS@D?iUvXJKt#C^oG?(@Fk+FD(>I|gL;97k;k#AFZ{Cup0KovCacAsDxO2cn^dal+!Lj}mgh+@GFZO&Wl)r1H^YeZYKvohu+BYquT%=gTKC2>eg2pOu{=p4p-j@d-HVrkU(lU{P{?vYqSiC2WI6;G={!4Vy#XdX@f(Yu~Y6P4j#3%EFTrnPpWe!VT1P9tL?2v9Wi_1<2)s?`CP*hZdf2RK*az(Z&WWE1IobsW<5Vex}cXh%tA{h(;R6*{dw^Z_uDlzP^9>YMjvo16bg#j+ba(;s*#;*lq4(WP!<hzJ8MY4Y9Y&&=^I{hFAHS6M$%DN&QPyN+hm`x%R+^O{r@B+~YmrAQ)0uBFSUKa7gacpIj(@^fbNVgu**hl?E9DdS$D__=Xp%EDiu}*xbeCq3Vl8Gru@0ZHbd}xc4vKF?>o?fS#y9F=Rn>x<mVYvm^SP*Md`4mc@&>Yv{9_rT@gDN85cMsFINua|s{>y+`rHJ5Q+tgz#ZFa)=l-N;T%rHFgbWcKA(O`ONn{B>bg$iS^D}{fXi%A+q^}^;O_IayW$qr<Ad60x%=>4<wwhydDd0sOQ#=na|`C8HD0X6$UlF@B*e+&a}b<80!E7FOy9YTl~`lQ@RuQ@;P91Zs$5vtzqL~CguBnAB^XPIgn344Hw^EmNpF`(xLoW0EiR=+m3gd*aoPxUv>ZOi3~jf+30uTGjJF<mFRV7F&f62S1?PU``5^u#jlaV>b0;-f3|`dg0Q^{{#{VsY368OquR~#+hc)!T`}Hdo1OK4#z=vR@WHDjOJT{cw`Xjjf_JV$+bu`mJ%(!ccTA$azc)BT&0b@=S1K53$)6EhtQL!fOqSj9WA0#fRHOOu&D#1xpO+;BuGD#C*(BWU8MVM*y@^dhh^yYKkw#qLog;cWD_@7vjB1g8b<qHe<?;V2qdN^z5mJHL*@b88y8JN2cLDlSTcWMh+5Q>`W|&r{TmU2tEHu^sfZNIQ%fis|2}Bb2zifv9KIVH;DR`3M_h7BW8b}V@w$8(mq%8cze;F5&!97KKjAcav=36wEc$y-7`0($@p(}u!VgoS}`G88?9=~bdB$Gk4dDr<4tzXt7&NJyuXCBF(_ynHJMJu*hw2`y`_>gUe(I>FO>o3?;0CYfr?8CG5+91E{91=%AJ4Q-pxnDoX&EAlRC++b0I-~|W$&#n2jE%{iOxby@jS3R%7e3@Apw8PQ&?-;uKB~N71^^{nv6&}=H&ubtg82m37K5hPL+Q<JaTTp#SAU2<iBFcCq0+Nl1O>4>G;cJ+DBJse(I~DDa3Aa;(_rjTqxF+ruQn|_+&mShjq@L>{F`G0;$#I;Vs}=FXk>YYIeCTEE_C3@#5CP*x@IPfesBhh{P)yJ&>ewA6WjTUuW~AB8dBhHlDqkok1~f!hWXj7==9%{9G?;$$(3!g;w-<EYHePtagQ#_e2sL!O#h=V--YxBJ6~uor8seHrbhYI^fKBr$x#uHT+FWYd{`J$#x4k>hi9wv@qA~JG9xW8xnz*Ekj#PtN(l`Q2N*DBD97w&1GFo6Y_DU=SWh0j#xjpLNYGH+$j;CTlgb&AO$mK{LY_cqeYZMeZ%`?nV<d+f5S4p!Rmb}QbX(fA$hM+pGeqQ+P@rv0jjh_8?Otv!?-6@^BIxni{~SL*B7Q$AhaA)%HU`5H1id%(XUDvaSF*KIDP*j+O%bIN)Y=O&z(r9J$st9vYSdX!h7U%({)7gIxx9I`iO9b-TRMOgL;LVrvO2-f8p1@IpPAm_AZd&W_a<$F=)*Rs3H}s|JoB$Q#q1K$FWEPchM?M)-2MeyNocDjm!{q?!+?Q=7XesZg)(njHC!OWWr<}qVH_Hwfd7pJaxHQ`3A<5Js*y+2-O~KL8`Lb7UW-CpI_AVbrgo&_3l#+U&L10(rZ0eoy}3Zbt|tt@$z)YhCb!XRBX<5(Ta7~J^BQ1viIJ?|u%fPxHK!hFk}#LJ!K*D66k>XgS1_DII)B$dM-5Y0_?>KVVqrYO&G6djyKd}|^N9n*0pBFd8U4eBDWeu|tnyLOeh87f_v`R9)GIigsdrgaqKTSn&2J_a4>)b1FdR8I)`2FSSzy?U!X<hepAHHgc$HA+D<G$l=QI?}vSihUab4uXF<dU;R*RF_PyLK!W+^U9_wQd5<E-ed2d(7NLMbZc0$gy9?s1m}t<UXR>}zp%xP}CEuUCD#hbt)RyNytIeNvIIDJ_YGa+(8gH0?Fv(Vxf#c}J$_xJ<w{Q}zyY_WBDS#^{~`U$Uso)DrKw8hs442k;pnUY<bGlWuy%BdG(Y3~rcD1uzVsSgBX%`i?=(s&7abG&fS?Opz2|`hAJTxrn5y?(FP<cnC;ia<s_f9~=Pit25vUrMQCX@|FbzG%8yiDnevoE<aC)(ZoU#Y5tl11>um(m_X9n>k>gplhAo9iCWa|E^FA9?p(1{20}V7E(fn3)nNfR67$S`B)EaF%DtbYxyS@m4UPq_AdD5s``4e`(~RPsL75bmnmQT^7lDFDm8Z>lB}nvjb^$>cdI4|SSrwuGMN8!&(rQh;i!B9e+of{6Ys12wC7`l{o!y$s{oULBN0y?kJJzE4I3XUpy^p=_?90amdLYFMh3c4H8@aardcHB^`f)&5A(4xv1ArU_WrSkCcrvw;{zQ@(vRdYIz4BhgVqu@SY~8}IO4yTMZ0*PSe36g>{!ju0FaCg%7%;HIcksGLI1ZB%&PoF3v>)#Z;s(as?<Cdw(bE#(NzfaVIpXN;>0y>roB`?<ruT3GMx0AKd_-yvqaQEM8b|FGCKRqq(nN~ZE{Cp>%r>9D3ZPHtvWwAdadkx+UzAfjr=RiVocA50EA7}E6}Vt_aUV7Oy(opnY1k}F+E%KgZ0Xl+<(WU#XY>6GgTpgX1;W&1*ArlejSbI%sebUl=dR^?g~WxC^sA_>BJM|<4O&LXkAYEGKfp8y#)HybCt5stuBWo4M}x9+@ZUF<pyQ^q1(Zvq{Qt`hkRvY%#i*||(1khGC9Ijc6%oF~WSZ3g4cYOI?XRZS@q1uQ9wjubk_Vi6Up6aNP!?|`Cxog{R8mauf$;pBOd>+EF9QrHizVxh#r)#nA9=tp1<_jhv<N6VguzGYe!r2z3A$Z_+?$q?l}mkZ^@OE&h)MYv5Xd6~SA)WH{Ae_(mQ|G*8?aslJ;VnTu+=^qvyqcblXwo3Yn=ql7)XFI3k1b**ITB+5Dz~HE9R)>p4UDmW9ti+Gq#dN?<ePRF+RLoCy<EfXkHSf358K1_%Zuqv-p6l2J$0>Qdw%ZnR}wC_5di%W!vkIQ_@irnDyB^@kF{AF0)CcBBj>#FIX<ZZU6s5_pEms2e_LRzw=)cCS^{}0sjqcTG0L$;8!-<cGO*H%GJ#l3{_+d2gtkTNqMV@kE_GV_ZGn;w#5l~OHZHq9wH~dt}En-fN8Tq@L~$+AK6&%IVYXupQwy&QOS6svukH%ox^xulIzTh2k5H3Jk|BQRn#XFqizQK7q`xcY%D_9+C6Bm=-LyP{+P2E12YQ!ArItq#xBkcOS}>?^N@iOnn|-YersCvh9x-$47`U2k-n4ZbY$IezwgXR%Hc}~HD!F|;GSLVrcOtd7<?t*OTE%@lJH6Qfm_&Hi^PwlXdD{&<D3Ni<iF84z=Jun5^=+1Lr+EG(80{YZRha}G1X@>-0M86At$(z!w4d%Y4}?c2-G&BVJ*yxW?TIv9hNo}7Gw44+%1DDfzpP-F(wN49D@hV7w6NPxN^lt{P%&6rbNEVrHq+%=3F~>!$@y~?3U08%!Uv!A@wEk@G8wIbRITSdX?=RgNupP#SEoWja942s9ha_;j1l;ojsT&p9h2u7_raKI%~6HMwmKDQf|I-n4+J7?|=hB)ydwgiaBedykSLzExw`-t17~J1g7>1CJ697Qv(Vi(8zbiZ0<ip2aa2A$?owA1!pr0M;^^qLuQtxh*9AvRdG71B)Rg<&p;QSJtTyqX#J8BK3ul0HaD|mz^vi)uyT<&VD%oOE+;ehM@VCO*EGDyPckXY2%C}G%qd3!R$OX57783LI4O8>LOeEkp<1IRZq2DSxi+*U{~ZN&ARSHcFYndXYUT#1ZMep%%+bGcz6<_<EJp3lSVnwKlM`DsBP2^h@H2R0={INa!c&0Nk$_N9G!FE(ak)H7n0SPmZrEr}X|z|_+VRbuKv-&QqX3fG`IdWjZ&WL=hvtnjhn4EFk_|NKmreH-N=7hHs_AiP=jhSs&~JG1{^Zlm+G9XU<E}ZENkQVBGu#SyH~g#n@zwp}Hj>NiTAjc&4pWSJlJkwxo;91V3BCZZA-Spx`JI6<+-Acy7mZ*UP;4VO4WPy7xVaseVY)>r&dp|d-3Z(DKHdwxvGM;#41`nSVPz7@G9eJI$p({T;;+3aCjOv0|EKPD=fv(A(<mgb;8<M65#QZ~*X#~D=TL!qDH42!zE>Y1GQ1$VLzEZc<2)Bl#wV@HlDI4KBVZ@DfG&N+8o=l9>^Y6Rd1-!;v!#CC3=@%i!~gOMo=nZd=d0pobrQw}<Kxr~H86XO>O{j5saY{W#fiTxAR5aFE|it1N_U8jbnzZc75C7%MDVfFxd2;=7md3H!y2Wuns0n(oRE28Tywe&GC0Uth!NJWi%}1UmXEu&h~Bjg<QA1Vn<7mf8@0#_UMinAXze4zDb)KV)*-;w3ltfT!#)vX)<Jf4$iIcC<O%$Qt~@aJNgbdc{arPxy1*&^d67UI<D4f{{H)DUH;9(IoA`6F6LqkAu6askfFO*oI<Gybn-&47#WUpg;@;8;ara*$H)U632Vrp0$+<lx4xi*aKu%Y^iDUpM1y^fy8xZiomM>9<@CcUO2W;tT8jz+dtng9<`-%1<xTneiw!;mF^1>wVScZInBoIxiFE*p8#37JK?s*}+%mn#Y%aW%e15*5z-Q8G}goDpW8tdy?{(K3-T6F?u8Q^10HHIQK>DZmBv3#3;dYb`de;rmIM{hlJ3lG8lEi21VAfva$G~{JD0qF5;!5QAbOWp|V(Nj_r3O$J%)gZYjZ9*iv^S5x*{BKC+rcv4J<!s1Vh%I>3llh<NAPLKrgzpjJd+ft~E>Ox@gFENn+rR@L516fl>p;y<=7g*-*i!^7ZLby?1EU8bY{zf4k&zGY4aWk!fpgM7zEHGk{Oz3ku<;=Kj`T&`<EX8RzL~O7`|1LOyoQ+dR)<207<399m?h(q&xQ!KU^0Tk6duqf2ZO>bZ72Zrc@ga+%q0D~V=lOl2Em32^-e7WuLVC+nQ|vx?eERFnasE>s73a@w-afTQde;z)r;m(p@zJWjWRL^S#!lNwvRgn==0!a`c_ql>?gVsR!T$PwSv5^wttiP-<Dqi%zAzhwFs)e(Rq`N-EI&)MQs!4?qU+jkI3Y^{x`{ELW4Mj4cm4YRrfJ_kjf8pnQq1?3TARC7)~5O2UT#2L3&c5Vwblj1cN*q;)i-mJC&0=g#buD$q#U$eGi}D!mU!1=BGjZM!e4=&~mWn;=WZ7+2FFLedA%FX;dCbCM069qhMX@wxosT0*B7G?dtNEG%zGy1jCx;1h1&Mnt*#HCm%0?$&K2^cw679<5%;*sUc5`u>n04V-3XVj8WrsEV^~&14frzv8$|I@tO1p^IJf88{=j#z}k~G!6wFr4PlNTp%HBskiaJvYV0I`*%EP5yy|DEsjv}qv6A}_sKtRI9NS7reCg`2VTvm&bB%O7x83x$!0-3{tw98I#XsK0@c0K;!Hv|nr+yEL*uxlBB1xz!*^Td|oQ8#XVeiAU*<yDsXj|PU);Bg&$bmvN8Y=q(m><!Az!hp{qngacT1%)AC{6!dxMs;x94B7qyQS{7CGkWWr;XL)Vt%5%=k(Ne0!Ap+TIR!TPV-0@C#|GqzMruCE7i$_gafQm^x66gD46#mf`$unMvTE|9s`?fEjoQ-3Nji;0_204RpsP0HWo8iD0Dx<mPASSWi&c50J{e~NPWRr^vx-6<sFR(!Bs=bFRqtao$g8=6zCYKeDIjH*n~jnrmD&+G%6>+3ldK~jaLDS>c*L3mk6`GbxJ1poSwsZ<==^ooFoeiN(mLyg7ZUZ;weU5$nS20ct*V6*)8<oP2_G6_(TGNH$A3|9`1=bDj?iKj<gEVSC{%?AH?km#1iU&!0B*aH%Wo=z>nxVDiAXz-i%LDq75iLwrjr{jqEK{eCa>JQ6RG#rbeVDRFvP8p^d7m&<I>;6tzx%sVcMjyPLp^2@q(tSm#FCQM?a499#97JC2$>ilmLu;rN+@D1)82(3Oa~qP3(x;T!K56s^fbAG%xu2(3j(mAQ5?h1nzA>!^6j(3(K^8k>yscm@%YRc}Pc&EhDw^5V+Js<}Dir!zvB9|P!)&9wgt>%uZH;bdjG8|jd(uYe%UTfx8A+O^7HCIoa<fI`y>sIn@RBytJ4u(HS9Abkucx*<(`NT29x5?--m$wKs*27Lem@DK1De*odcOIMrS`vHi$g2G&;vSco(0A+e$dNtkae9oIq^R&zW$_HqJpsEP#SvlN&sLstF+}sOI3tzz$($9Yd)4{3|M7x|P;1*&fczb;1N6~3}o`|_E`oIdtCFewb%;^9STj*CS3|c4ZM}bZVe2^GLtWCSUecS#D0@Zb_%F0pbZ+^n)DYtIfHTpmWG*N>LYoR;LhaHp7htCAI_cwr>UI^rSDi%!c_tqlJOR^IX7<A7)VuRCT21pjzD5{nkmW+)f<xLiDk4u*4_u9v(AHB`V8^?w%C=^aT98J~DV%k2m2H}VzBJN8Ol~0l8MS)#`^d_5qCXd>6%&<gD#}27hTNrE8FdZEOc{BoKih{z)<C(~E5g72tMe~H<tSymGq={|DhfP~%<udjEEBQ+^2$IJcO~Jf$+1G3H(z&o&`q{1DBvRS24p$ZyR-IcXs#*S<j1X7&ZUAn;eSry}nYBK>7a`4{x?a@+)Gw!I1POtdB%phZwim4!xmjSi^IX3MnaFt_1(!r_bBV%@m9kJxF#v6Y+Q%8$RORj4as7zqEGEg-qj7!&eA8(gKv%Gp$t>h3gtcyMr+=HH%jnKS^obQQ&Wth+9yta#U^i8#eiRJ+t`W`}UY8?6z=ekKs!3Ct#(3ec5m3@5po`X~=80ptV%ypyANyD_ZAPy+N-|!j_~;`#^AYQ;xYfQFA;5(@4Vjd9M2B6`!exXmRwYYUFd|m;iAdI27*!d%s&0tuC$)wA_YcMR!b>`VK-@oohm>e9<^Whf+}7IAL~XXJ3y4A;=YLM0ll=p!R54z{CotSQ8-IDGCD}EUYG+_Nrtx5}2ezDgox%112f#R62B<)cqJxmYnS%KYQD-lQbaRRf@<1vqqy80i4Hrj^qh330RZqKT1MiKh=w85Qgov=h;_^_lc`L5e%&5k!Q>Zp%(^Vrxqh5kHNhhV9R(t7(>5_MoB@Y0c^#%D&J#YBfVu+<WSE;KC+N_@#SrW;lXTf~@fPesMp!Y35U>Q=<k);4!2>1s<qplC?6Y<G;&J`epC(A>=&L88^ksP#92qarc`nAmD$IK;~X<)?;d{1zaSGc9c7<Dz%>T3TH3v*I|k68pg<l|BSidTDQ#4ewV4hJ&Uo$Pkmw%#A&wPib2VyfIJCEVf*i!d;CG-BxgTRv2I$vz1*d!#;wQ3<a4Zt#<HjvQDL>F+C7zLKPkaV*vj>)ix-C}dDRvhFR=FyO?&SikpRPk(BlEq(g#t(}pVjW|Xn!gZX^07`ub(H^m;Fv#GDN-zb}l;*{au*R_Dgi<MV8dF`)K)<SwLy16`$ifd;8CR<f-szCe;+97lHsq?IB_By0>{@ekC64T`yJTd~C`PrByzj>Jcp9tstqBhG!f-|njdtW^Dxd<XTl@Q;;ms^QQD$*Vo!|ih{VQPkD)&H}G^(9(65G@;r29qbkrpHM4ddI5dX+3za#bkEH*WO3P&dqb+a#SfLZ*|NE7S?_mkU=IRd_;ixvcU$f@gwSbyE2a?ffh&G^bRJIK0tQc)OctJ6T1zfdeBmaOeiBDuxVRf)WNKcPbSHuaCB}eAyU!=PhK84^9k>J{(RtO8L#^6Az<u!=I6>=ShJkawcZQy`nT$Lt=P`vyZD|?GVV3rXi7)1X)bxXoqw)k}3nU2Y|Hbr3WlwB+PfTSz3?iWS74mz(75jQ@K%s_0y>6Zk48;9$nQgmT9V1ql_-1#TxF~TffSkV=|N?i4oaWIw!w)NTaukZb*j4hl1U&B+m{A%IGatk3cR>aUFK@-ckyZVNM+XUuPnQoL;phoUZacAx+J}mk4P2&?mi-)-ky%BTD}GMOs~tQiui#(A)_S;n+_eJJV)3-VtR`JYhVVda7oejs-nuaK3RRCt^WvKnFf#m+|1M$X7EjDJbwECW1u7Leg{A3a9TW?g;MJF<trK9d0Fp<KX{pzX{na`-wcRvLu)a2*e1!!a}_eZ{*fU@t49AZoNK_u)qYk=?do7KLbffciW8LE=x2b(zfpwB$m9x$h<{9FMbV28b};X=Dt~E?V4RI@%<vFv`eIj`@<3W{iSKL>^=<gD-C1k$ci&Oz!h^O4BjUPPYHxRpKB9m<%6`HvZCDXc};>EpfYhZY=P{pQVmBMh*woBO?aHAetk@A0~$zM2|S)(n7k$%<v&(`%!kcSG7EWLE+V@~2i{tvUO<MZf9}>K&Ec9#1}sS>#GNd1fwtXn)mX_Sn2%tH%u{<onw(xT4s@>H)Q8B+Tm7@p4zpD!SgC%w*;@UjV4kKqH1it*JQh_SzI9@KV9}mo(ox1#Dm*_wsvFj;#dVs7?d8SB&oE_vuXhZl947(JG?Y=?@%Vz{-#2g~U_XDe$iR{ZfE4~zP)ju25)?7JzS2`RZjRIQ<`OLzV>Gt=&a%BA2xH1h`junUU`A*n_8R%m@`U@ER70qNC>DFCiEMUoPYB{!*Sxhv*%QZl>jaC1O?-7{9gB~WnM$>`c!$ok8{=B3NP&D__^N~5mj@P20&mXu1BaMp<z&7xVQ~zkjLkzFq+<|w=QU5_^pvnI5n*6$RYoXRsrN^Yg;pe4HlmIlqwy(7k1NALm=|`Slu%!VQHPhzK`OKZf}G2!iV{-h3%C$;TIv=*?kAw`4dyV-)tk0dsHfCv>iCdRrQLUHhkpDgkw~R^xr^=J)+u!pZ3X4U7^DyZiMC@6Q^hS(dFW_A82Z?-4*TYL$o`Y$neGP9W2Kfw-okorVwg4_!`3N*Y~PU7szGOQdtRYzoKcax+ILnt+7z`N?ho+gMLXYi)Mb5GK;9ft;3?v+>oNfd>3<V2^2B<Qx45-t8ZljVmH_Js4eYS9kJ?Fj9bE0p$r~%m+%9g|o)?1cexfj`Mu@5&&UiI^ng&{zwv>_bO^n8sPJvKf4kkDcs`VtK;V^WB^+A%rLC~@2#8)JmQd=`YHtS#^zUJ3TH;N|%)AA(8Beh)yu!OjJGM!^~_x(U>s8T*fL737{hE9eChfBR(+_N|zM_k8pko11a1}0*<M}YC(%2DwkJViJi@Ud^2^FtH@a7(@bnwSFG*ejpEiGixS$~hF+>5mMt7)UajfzPA4@QCgSKF;44&RqM7N4aG+G&<_u2-mrksv0c{J?PA9A|kvh;!<~@eX`Q!4Ks$mbvUgr^;f#!=*@c+y_&q%i!&))efZ>BpW&O91Ytb}>C#k=&fmi+ROY0{+YB`TT!pBLa%itC>#xm1m{6|+rgyJ@LFd>E*1(St;hLF8uwi3g-oL9X0tBWv!qDT$&HeOH{pbb<m#s-$*F1SBcz^SKvk!}P1$or#+V0P5of&Ipu(Y>v%=0?gN|<Ja;>TFW_%I7AU8Y<=vaV2?x@Gxk7c^N{dv<0V8OZR7^UHVP5=%dpU*iZ4B#}v-pzd|cuVbsh5AYfrNxFwBKTbotf989ws83UE>$F=Awu~+fUBjR>v!!nnvWYplN4(H}Fc04o{9kcV`M=UFCl=2(%+_ZCk4^_8;2Xd1iZIjEajnoGIoRFp{aA70npQk5LE^P?wh3+~Tgve|9vDh7qb#PGduvhi$BP`u*!S7GRYx8*tm&k(dLggWU*Ye)=mc&OLkjqYO;M<2y1A%;j`ZF-28KAK5P=G!k6rJRtid%O49gO|93YVt1fXu)0|)!;2cTym5U0;G?P|SfrbUlWBA#8m?355qNL-omX`6qzZL&<zZCgZIm4L}ss9tTinUOCv3sBRs!wZ)etN`C~H%y2#@kcJ}LBjyuHzY?CQ8c=u3{8uX59ytVGgLcBi-Rj9w9lbOk9HCg-DnJaYW8=kTq-<<<cJSJ5Z)cSfKV=>P?L*#?%7(wWL~nmfqg5N)R`muNe;l|+qf<joWvwB9wcb_%c9d^n9}uZ?icuZt%eXIPTCmDq(2~GKDPr4VtK46ZKGRRg{C*9pED&3Ue1`$sqF3P9|R8r`KealPsyujZ7K&%9A9IUZs##&h|h-)fCh@fK%99XK0Y1qvYSWv_%`?{Z1{dVtv}m3C}?-~u-p}y-RNH2F!CuL^nBqCPYa~v%Qj2RAGy`RlI%jZ2u0vAE)#QT`jkqM4Qp$)uhnR^`x3N<W?Q4;RXV|_j|b<CPQw!|!x||^qGZzYNsYkP&;b-nCIyI+bmx`HL#REi6oOP<#WAKY&7|G*G_<B>0-{B&3BI&SBS%ftVBK3KZt38k{34tf!8#HVq(;1=&`df&da)u^nRtwkP@Zb-AZ(qrIkcaYmbxo8qI|oeX4TaFh{e$DJpoO={SL4NWj-ef@Wg&nOc+*7+d(5`k{E?6rP4IrZlHw%${)21{JXyqVxxe|WV|lyjcotOsN=t-w7htno`oLl>IDDIms<dJSX%)JVeg?NWcGA!umg+w5Uv4Sk6IV?DM%a3yA5wN<(n2#)xMlDar&-VTua$&CAXiZqRLp_nU*mofskhhS6V;15rZa+guRd`m=+KqCLge6nADO5+G~kh|1{*&RE%$ZT8+RYk0hV}Y^N06)9X_B920)N(Ud`n1lZ!dGvy5{5PMNEOxu>%ji*Csq~=~)V_Xu`uK%|EW-i)-VMx=E-w5WV&224r1S{4}qn(>{Z!%1{EK3^_m8|U=u94iK!rcu2^DYKaA8P>635y?2Z7!BL_2coMe@vwg#ph!ADa4#E{8zYJL>XXi4+`|7V-Tc@F)2ODj&mc*yYpZ^?bzWOwsm&+(e+$|P8{9*39ocS+Qt_u78Xo55sHBFRh)P%8og|}x(>}tv$^(^1{2i$6M>(p1ZajSF?eU!N3!_MAY}nHNM(HOhU8D%4K5W_dL+jg*&C$s|46n0*D$19M9daB)C@Lh3nB&t^F~l;s9prg<aVJ$wo?P4L~>1F>jreIVgLh{0hc!PB)ITs!&EQ_EE=AfMw(1f*ixr7ihPWK&-f&Z4Et@VTqFl~=eyPdMSHIZI+;ysEMH`XU;HM!;(a>h^tQqmSDwFS*F|Ia;LajhLfCAV$THfaM#lUHKGPNamSeyt*#o!8l#FQ6cLt)v!=*uwP_Y33$CnGa7|=Sw51;=_BsbRkLJ10-2MRgKP^Es2d-&S<xkA)yeorAvQ_-z&OcIpb-u*$_sLvqf^fVeNm#zNDk+ElcxX-42xTB)Y7kF9U<u^7bqf*DF$5cZ(BM*UqWVqn4!=QaM=yTiOJ3ciJZkiohw#e~KbmTc1e|S<fi|9e_<4afiqJY)QNGYuthB{|X$UV(*O31ckgJ76ZSXV|-WeY$$y;R<WMW3s*RlD5M@CF39o|F`2?7zMA*1upbmqVXhqsK7+j7Io@B+sET1waKRPNfKzRfh+-_UU)3I2Mzne=S$2^mD?TAN;YbDkp%PO#0j73kqL5poL=<+Jy;QZ}QabghDhw-j0Te@{REsw}P6BKqi-*nT;rQ2@S<BXEv9TBebl{k${R2yvQ|FQHvupC?M9hJN7V;T~S!?zKD;SRGw!(SfDJVJqko0$pm4b<3J$dzjMF50)(bWI*I(dh2q}JSDA)>R;)o5c`DEtI*@CWPI{ugfOG>CqIifpQm<6Fg8qj#Y}HK*sEewX8r^hpF;H=A9bz}(>U(?PeA=a~XGGX&)f{Mwwdf_+5BeMIKtf^+))9EEJkmzYKMvMbT%R;o{*68Ljz^oC58p6Uy`=n1_^Map<@k=lSF$)??;K*W`H7XFH{wTn_>ck&Sa({O^zHr>9%KSbK`z(ToM9qT1k@uP6QXRbkJF0_>ac90wxCAte5;7>I%7or3;fm1*7PK8Gv|q*DJ=}~ZnHrAe8v%y?7t(bN7S<CV}^))@<lhYKwl_`SATuZ+VUlr^cYU>)?y2hUgDgU?K2MvBZ*o?#y=?Si{_jmZdFqhJF@soib^16<fx!=#c|=+9uJr?77F=T_zlaZ<_OZ1^b*Bi)<Gd5a-~e_=9Ir`<sF7qIjfU><7^W5GI)x#g#HIA;@VmIyBN?aFfEWn)iaIIATl)edV|L*6Rd1hkR_y20`ZR@hYclGreHsOGia_J%egDpY60DM4FfYr(-TROA()0i4YgI>wp;^II93Qcj3Y}pBPdOr&g4OzCA^H3JMLjti4uB5zfQK5xhqRhTKdN<i&5y#V?BerWg44ztOsovB<zxrRZb8Lpz;K8+5U7y0ricylfc6oqf0x>XErZ`Trq1;kT2k;VUFj9xa-Xq<=hbkbvMxlIzPBL@hFRN6lGq<(qKD7e7=Tl<wrQvLx@3%T%>_5pR85fX7ZE>ebQO)PmNLJ)MW1MR2a9G=3t$=L8)Nw>Vv<&(Mzfr*tqDxH@zHZ6?)+$Z`PdFtRb{t4b_MtmmRebnClk;Xp12*e2EC4kBUq?I3<*x$QY^z*%7sPUeiB<E7)%NsgxxtHFulVid5dC52BIa>jU$M)$QQ0A&e#+t#l#HV@dS0tqD;;##9n(nW=)B8p!E_kLK7&<dbte`KX~yZjG|i5fzRHm6ELlQM}Ibk3}uBZq$_79!853RK8NkC;<v}Q)a`B1S4V8?H<G!FhxXuf&WEXQm<(i|4XPb3eGXbjImn=V^<`wG4bp;+ht}A_q<HW-({HInB)iwhKRDS>xEU7BoPyt-;pyT@$!$X>b0A&cJ_K40Vq7GuFv;nHg9^SHFw8J?0}c}YXg5%W&@EHBbF5k$s|<rzRX@%fd^C5f`U#}*~QeJ-(t`M&4cw)f#${s<emgNi1f!jjyHfi1!;Hjr_Ie^w?*JGX;9;yD6N0*%x5n@3u~o7iB;eD$-@S_k!nqOSkC_qqbje@p^fuJvc-DOLMTu-JP{Af3!1|&th&-E((-NAIjoc~78UJXGcjDF+R$d<=i8r+rQ~%o%mC~VN;bABVPXQ%rWI)+oB(ex0f1Xua~D$ORGaJ<Ip^rfbo<|*KWT_;Bvas6%B49%!|t*Xrk;9z0FgA0j5bPhUFg?NQ8mL;SD2o{IX4qaI%(CIAvarM9ZYq?sz?T{+7XJ@m2~SSX<ASjQ%~&5X$09N%xX?evI1@Bg&W80yNoK#9PG;{9Z*6;F#v1D6@{KTD(8ApBi>|V{mvrGFTGeR^kj07IK;a~8X&ugLS1~j9`pvU&mb~GzQu-Nai!kUFhHp^T%kU6HZ)l!KVqsO2i;@lwEjK#0tG*u8O54w#Kii}66)7<&w#9>tOEvuo{20|IvafGsXrd}*f&aQ<A-brW6R6Gz|Zm0D5_%N8jx{$y|mk*mvGRRFxsEs-&|+|<RuY2sPg??I{5QD|7$t<<&Pqvm0j7j`9C8IBqqx3c~!k(KuH7QV5BvhBeMGF2jKVLCT=!jn-2t}RC6slReAw0T79VC@upyM{=-2RI4_-lM|<cX`=^H24qaoFZam&!IHOr2XPGb0Y_J8GQ}*iE?+#_)qyZDZcoU0QItw?A-#|(KPd8kcaB$Ae!UANZ$5-H1p@CjslTvwpXCS&73w5cEKjb2YbqEu4)Saf7m)(L6^&IrI{I1`A!xCZz+DtDzOu`XQVutMVG#nDT!N&>}K_UckOADA$c|#CTQ;QmfUC*7hrFdL5!%SP^2evQl6i0+A$pvYxru)eOz*oulB!Vn-fVCQ`sy6ENqqU)i#265bmwk?MMUP%rR%l46_@Cqbvs+|ybc8-Oc1({K71b(tOvMRkCmTM&T3qKYHxLNBWmm%)%d0k56ss(8z`&|eey{EHDj;R0G<I~mQe!klp;|T2`4dP>z0XZFU|vFYypYvD*)p*`=x@<YUOgl2;mGKj<~S&0vkR~r(Unb^!$hujkGcO{0`_|L>Fr<xsz(hk2X@WT4Y24Pl;k7`Lml|dz#<Wp`VYq~$DqU$G*O8j%KX#~8Z@)VAex@urAmm9yMEXM4M5D>Liy?msqiT9HRKeHznUchS4_U8*Xv|~XAXyt#~#s^z-rU|9wz$7*wq@9&5Z?>`lcMf%Xm+yRKCUN#xYJZ3D`>Z_)zDaykxcovH%<z4rTj5#q3(}!2ot<(x(u0Z&2k=BI{h@x#2!g^FLB#%ydAS)cqq1?*BEq$yhaxYkux#fwQ!l>UxY9GujD;bjvT^pK&B(>tu&eCl6^d(tdks<pqs!_KY7Y$1r3F{@ULP5GSYItLsumLA>t<G_l9nOYTu8;TnO>`a9{rxE`k3TM+kFK0x;aPzd~HM-XB`iWB-Me{Z1Cg8d2wr{^Jt8$+jLq>F{eGjAhVIkUh#wL%jY%CWhNyeAl4tk)vJY>k$siQx6wj$5O8WDF47yz|0UoYj3*c9U&CPKL@26Vt$b<11hhK=M5UM+C^Rt#TD5zBxi3B(emcT-D9Rg<ysN621x{2ZZ6|FU>&Z)lb>_`rgcRfEHCqy<sOZ$^>iFfxHAC@~*<$H><IINwtVI=0ZHl=zxLKa28mKh^tHSVj@JXLB|ZS8SJ4C9Rh`<aVC*Vhb!Rqr$HTldOcq+jGE&~u1^jERikB+O8oYX{#R;U6=Fufh8L7p5g7gYZ}NVNKT^>8A`yvz{wr&+0LTCecZI<??Z}LP*Z+%JoWkBPi+O)utBZD<!3BN!Tug}a>OMYcmYZ@mAc~O|5E_N4E-EVwg(sS+o$g<QOfO(b;A4-L=s%9w;`21l_@~YdZWEra*pkkA^&ltM8^X>s%$+s3`7QGH8V8O{5Od#XWC{Y#tTa~jbqS>xaE$CJ>H!RhdtV;yQX)yr+_wte386A_EYz~dnnn)6tKPHYhX#WFtR<JKALl#MmdkMkxoGb6Y~0qCUJJ;tBfhK4R+{9(f_>CQV-3s2yzmY@#vViliH_27KCPG7K~<Np)5;0Jhd!b^nCHcO9R&j(Yy01!&(rb^=MYM#$P4T{C2NB@#Uy1D0`v}jz`7BH{%$q}^}NoxY~JYJe=Qp+ptptlf=kdaCk3h>ru+Bx3#e!Zvta~{?F7R!1W3vbtdOzl<j=x2kep8sV{!!T8QTO^ubnI$$q#je+K9baMnjHBR#Pzi*r$h?L$4~IXJ2IA{IO7zfoVZ-b8s0SM~gMz0U3p17a-_eYKF-%DBFh5Wgbkbo-M!(9R;jrVeux=lm9~n0j!gd>DB646op%~XC(BJK(0pyV*wX4t^(Yc1UkEcN;UvbL~Z>4x=SCz1#K;csKc^hY9Sv&ryIy%gAFz;?!f={7y0g;Qc4;5y=h5}1<n8e(0?caTLhm3Yy|rpr?&(FWp6Vq1XKD&)lZ#m-|M%puC+DDv^gLVRev~Xkk|9|`WChF4<`R_#Wg_q@YyN^7w+@76tcV0$J|VtRWsMMC4Mk%yKnyAe!VH<p0y@?>c9EaZDYHZpV{$bn<kar%5(`eoe#3pjOE9irfzPgbdj34kps|VQY6@#_Mlr;9fj%t1)Z*Qf0|m|YY_g5JcqI-)(DE7HnXRGO21Eft(x$4KKJ~NA?rTt7&7eV)D9`iU4cXLfVxbuB@_rfzn4=P1=U9T<pD)PdF^!D`8Q15n0&j~naJ>j>38+<x^``Ko3C~{&!-VXh+Zpig|Hw@CS0kgCPU}c^*8MIj-f=P{|Q+o*teaX!(9HkjD9ZHISHIBMS>^W`})nLYx>XASnz<xf(DHR5ojzZKx08g#PDulr_H{t`Tsh3b){&6m+eJKIr8U~;o$+NiVQBxy*5{tHP^MuE9Dz155k{7Z|L@CW!J8~b!GoE$V9v<uE&0<w45rpShYze636m2v;X&Y_37(FO2?h*omfJJwtj=VZ-v|v5mbrvsxr0jH%or2>&v<Cq6WTS5wR-mg&(!%PTGEdELQkOYKUPNF!<9mJiPBCS6yxM1@{Zxx_$iKTC0N(qBtO+fC3Ij0tzTVzyk{t2o9h)90oW5LFEAlBn>zm5{kBn<~Hp{;81a!|J1wE2^4^UqvDnV8=x;;^{#O*qez}h=FR_JuQ~s8cM%2y-%9qm-M8Ov;u!5-r%<_bZ{LGIah^DO%Dh`MQm?P#ch(}%Y6Qxix>$du`=<HJ`Zj>il;?BRbf2BwZ#e>6p!>u@R~_vA9!nf1693g~i7t-!4LiZyOe*N$9CVUQ>8li4ESVAYs*EW811eh&idt#LKPuiu(B7~ezHF+gYwTs%955TJKEH#6DUb3E{Uy1ooc~YX@lqbY&Yn2VPEMx}nO)s`PSTnhgp{V}Zvzep8YB(`780hycdPwU=fy0T`gy}d>gw(5$8YyRi86m~8RQ=4;y=@K`Q7^N%vtkJ7Jf_C-@ioLHm30943tsd6o+lR+?>}LN@z6l{l2I7&pjKDnh+<viB{e*&_N=R5yflG5=y1=%UUTdX$n8XXDETG|K2AkXdT1$2@2tRuflTQ8y>HJx|63YKgRo5&Xg_<w_~@vsu23MZ|j&kNoAs#MM)t?voaT|BAe0`hMT;cQylTNC^#j*fG#dFlb}l!YU&3?(2AdPPrubILvG8v*gc6mG)K@CA@fV2O#T_J(&rDOiuIo3`SxqF%J{Zco0nn;lax1A`$*Y3@-kKiMFh%dr$~?Y6&n<ACI1)u8qCMqql~-$#4&B1oIdh3)@{$-Q4b>4>F@vKP1r&A=41t2^-a*>U#Le_<KEW$kd>JqgiDuqr{sQhTouA$b$w3Zw|;GPEo<9-{I8hRHN81z&xdTeDR3p<%n3Jj0|X=jbO~6ga`HqKun5sIwDGVIkdtVMt4v+lrL8u*#(J?p`~xJ}SSF<OAp4Df@Ih)rpSBh;uxOQVJsL4KLOM=i_It|VLw8Ser2Fo1Gw5-NkC)*k6WH)5$~xhN(9GqwO<91@uz;b+=Xnxzx$r&_4=7AXBnl5U$oL?>rb(k&6_Ev`Hj!i@S(;~}Brzuv3E>7)KuU;ZByVCMAb2yL=OVUtv2?R8a+4})Nx4B*WK@KRxKwD?1p-A7pNFA>g~x+t7y+I{A;tlqW{A}NV2L15sFX4?GBWfM0ZI!Cg|MIq;gLEJ#a<xt5pATQ@gOF*NOozZ3&%x5UCKmsjbL%WU>698m|7<Uw1EMc$kf_|LP}+Pp2!n{@Wu#<Kwc%*#rNIax`*N6S#g01qST&3VvNL#_WB!0FiPl(Z^T$og0NwmGU1IG2&)jLAlTrqMple4JRM7no9S}N<Vcy~1I4HyPa{cVqZpI`8B;!ap^yv@G3CV(EuLJ76$S%QmX4)@QXMFz1W`1X2M5DLWMPRwIvRmEv{le1NKPtriJVTRM<*YQ#YJM`ePe}Kfnh+nKn-jhU;raE^z}-&_2q55kWXQIlga+-er2D1xheeGY5FL$ya~4Uwj~vP{_LCjLb&Yg)H%P$B+K30uTyUR*!8l;u&Ts?`91ert4uSyircraX@bt-y_Fm$lcx`|`*r;OrDnEKn|05iDnB6N>^^+fzLhy$eVQe%$fa<5o~*TQ@~_kZ={-}!d@JQkZYeoyP*XTHl>mzT57+}TN=T3~vhh#yDDRzjQ{o~;==$zMI2`>FiAyT0-4a;w*FO1Y-!FA7f7})7RVeS3P*#qg|0T`pd}4v;zDcBJ4%}RP-F=uZ^;2DDI+?JeD0F7~NRaN*jXd|<FNxe;ivsd=YlPyPtp}qfKocPRNt`}Ibri>sUH^I8=ic_dr><^Wb=&zmebsHc2RQft&wj7G-L1~<>i_a3?(BqV%{!8mAGoh0;@iCtb=6K)@S6=lB2t_P9O1H6cn}A}Bzd{%XzOp{C=*J*HnR+r(Wo*J5+~B_Lz7AD@EVfY`g=(HG2e9Rto>u&-rU{awrUL7<H+O79@9p#AV1hdQ}^g@(?pzLcw{1OWuC0#*Hw1wtE($14&9x*^@A&E_72!kS@ndKH9sCi6z{=CIBomML>;)<O27V^>ROI*1Fj|uyC`KFd3!s-Mj&b<V{tkWr(<Egk=3C{aj_&##8I6IYC<$YL6^3X{;l#Tj^FW0>d%x*eY)Myx^LlrYghQa_X57kt(vQCohuFl$f%cDNrS{E4Nn4_q$1sG*t#Sr``lhXwvVE2AtzJ3uEedoFF=s1@9pYvpKiitz1uXM9eCZdf9*ECb^B$7ZzadEg4$^A8=1)r<`&Xul0wm{dJLU%vv;~EE^+p!kR5jSwp;~YzUmZdQnTU&<EUv`k(rK6a-hJDFc7wAB6$v7kx3b^D!BYyZ$e4yw*wC64ha^#@%H9#(q#?%o&&RmoS+sv4^J;cdhR)x%P*gQj;YJdgsLkYOsyQe743eiZ6%dfiEd}PeI*Utyw2Xv!6<exQnI=dsOsFQ!!E<NFnc%2yBR~L&qc(_mV!Q4uUu#T&krA4g|OR3^;vZ}Ab24*DJ!#OsesDVcR%~KysL2K+90(uZ~N<R&tP9l36R~Hzcc3=doO`$Z6{j51d;|;NP(ftceG##zF6UjaR3S^2}m5CZ9mfi5>Vh(Hi+w#^{I0w=Vvbk6VAU2pL_VUzYFgMhU&w@LWF1!4Lwl@c34Pp68?7FO{sXLLDJS4_EX2L{k3oUs08HD#X`ZrT$XM3(}#^Q<mUSx(|6a{lN6ZO1L#6!VP6$K_Y3)7(}hR?1a`ToS9t!m<@~ql`kGmDJGnt!{4n3~_?x>r5NJ!kecJ#9G*lc1C_v!=D!W&8aNTnUzsLLZm$yUbtxjo}H0NddEZeO^k?wo%SW;)NRUG<hI_;I-?#~QT(4k8y!Hj$UcjsT1IJfhcDYMPqSTj?5?!6wda;XRr8ie@~QsdSKMvTb;XHU4FpeM|Jx$F+zoWK8FUhh@;db4@6X6_HYK^Gj3?0k6vspPP+$hXKv!hHu(E)qIp%jG%s5+O4=mH<WH9^4Ox&OyH|tWX>!vTw}%t4k&?`<2>Hjaeh4o3)#0L%n5j({7Y*E|$2P)J;=eh_mi?q|II~>E8ds=Ej*?m-7x}?j!H1(llgV&^?Em$+hW9oE(IjuO3+*ZhODDh_=<+^qi)vc7p?i+`jw_CELK?{31ESj4~P3{3g)BK@%?YgpXH4<rh^z{Up^~E|%yuRj?^++$!~M@~aj#>e7FLK5>wlai+C7edzFBQ*XU0(_TlIZK_P6W~)*xKQa?1QGU9viGpMyq__!BRFYm(k@`i^?zzY9zTCa;ak6X6+RQ<wzF99i09Cvc{`s4{^X>-Nupfm=MID^~O(d;BLTPx;;k))ee3rD!e$7!>Sao2b0R<-B9O|z<Y-P`d?(#vW+PvB>_n9BB$Nt_sCx0&8v8NWvKu=BEdz9gYsK|=rcXi(n{Z+YdZavPDi4g5_(rPxZ3?_P>K!5;wS-a#8I{R;?47c)Qy1SbnT`br(A!}kp%88K@`XvgRT{bkXBa1>tiI^1(4G0@CFf17l4jJQloUb<uY;b4}4($LJ{)5dE8rGuJ-Evj1ohV4jpRM*wWn}cH-#`$|CZgCTM$)BdSHhE?<+<11bDFZT!#=Ct3WvT`#R!PCw#!VLx(R|ql=`6rnTs^OKgn-{jFNi)`bmkIDTtRcbc>HvvrsCrEP|ntR1rDFP^2t=daM!;lyC_Ni3-NL&;91?d>9xQ3lr^yaN@Q>TcqsU^>vcv&6oI-LfMKlUH+4WtfZ$(Ax4mrq)gzDDk>_V$gWHV6E}#6tD3Hw-dB?!(JrYE#6^TYk1Zi8EI2n6qCHZuY+%Xn^|tM?C_<A_^`!olAsbI$eUp<>C~6XeA$5`gZWk0iQ~eL(>Q+k0vnfjoTKyi;%8tZWpi714Nf64YpDyb|K?NQEH1qBVTveH@rORWip7FoVWd}+AAZa;Xkb-1zS?Mv?rqGgz5e5<av4W+-eiRWApJ%!nNesmYK`dV2YE|zb?Ce3!3ZhBrU1{Qj<b^~eN5@g|B<PVMtcfRLp=MWRi5goYjtR$vI!w@HgJSfSV6mvxhy`jI)i#j|6AlS%(Mg3^Kokg<eTt07GRYv?2GW8gNQmO*i=;?%RjT5~ql?y_LNHRZNXm~iyRdY*C@6{<s&jcO*QFD2!MJ2f3R2GsBcq6jl^C%Tkr<v4kw!rRi`ZB)H=7voY&M(C%8mp_;#rg^TsR$x3YAe%U7B%ZcxblnX_>}qoyJKKS_z|JF?J%T2OCeylpZV$6g>q6MT<%U%A~P0KAX*E^K4|U?nWREhzC4-cJYW~VjGeX*;KJeSRM*bNn~U&OYa0zYAi95zk^7u)a>!9UO)12O12JnM3|*LU0^A_jvA|kHr|l*42r}GEH4h#{Li``YmU<nr_&6P$h6im&Sr~ft+nQnJxE7GBLfm?8iLB8UL4idt!P6dAvjgKEX`$eS#N2u%VlEoI9A~^2t~&ti76H%mN`f#6OmvJ$3s!U;dsc_tsx1Kl&J)pD%XYLla^Fj5I~peC=&ub&(o|OgOJi^4mw+3_Sp~*Pd@R98dPwL!J&ppPhJ9HgF5JQ>;RXgL*r^yv4Wg{vap~raX4+68KiG-bT|^2#z?P%8b}L|BLf2gBb>d4T%bY^MI=nXmCdyVAq$Zh9%3g39>6M#DO1X(P$E}TY(Vj1L{+_L`F46tuov`N9@A)p$J3z@A@9*y@xjC4Y>*U=>ZSjvh%!|qh98}5t5L^sB8j<5kPuaXC~Oc-q=o3flNp(@Qbp~x>I6;DxHsMipBb@}5nU%aFoXE4-ESkDi@eCz=|mhzaq^KI8W0x2;7|>XjKIVgfJTNT00@Q$jDnmHD$_ORl%d9^?vN-w#|y`kQS1rzCuk;UTG|H#K_dflq@;~Ot3}v~h)YG}M8wL75sd_Cm<A9G-05^W$()EUYB|wflyV}yMD6lyXKkmGRwd=EUB!t(M#QPXm)y(Jr;mz=!P7QDF;j4u8HyB~k&(d@k~_&!wbdp-AeAyL&7&fEkntZXmx5p#Fi?nzp&no|62ztmiV{Z;*`sEM9+%>y5htR?1)(uvVbRjUp}`73VPHTIn;J`69!TVDP}s<{h#=EP`;8zTmMPQ3Om{8FV-ZK<C}>3tixr~=5)QDiWLeA72>>G<DY^E&JAnZ;U&KR$jBu6)QG^DLPU47JsCChn3=c6{CNxaLT8y!|)`bdJlgaB+bAx1us?;zY7z;5nJYdp-hQuR++2kfE`Cv9HQ?gtxmR02uL~n99kGrS%DfF&PNh3ixLCkdXJTSxxxyi?($O8xjMHG@&RF38n7)p_55Cl3_H!PjbYiz<rqslyulOCvTD@+8-2Er_m7f7SQ<#OpDVK`4_+)f3%%84;{I;oH4q;fE+X{147h0dGM2nNy$Hg$p)F$fUQUMac2B!Z^3XM#nj%Sytaiz~<0@-e!*V~_>G@Q@Y&FocAR2MiVxiVp)siUeaK(*^L}MPFQOHkOS>uBL?lS~qWUf3nA@#I`9;R0IGh0<$mx92^o3<l%TU98dH(@jkTSNE8gv1jIlo9#l~oBN=KGL12Uc1|Sds001e1Sf~;HppAb<fhcr(zz(q!bJS>ikf?hlsqCgG_m~8b;Dq*QvJ@|efbyukxYVk9OAzsCd<vXq%LQzQG*I__M?U?dop_&um26p|MnnN2$4!I;^lI!KAoCyO-+?kiVtN}X=UX&+8^+CFeh`5kRAW_|U)%0t*dP_vxpF<F3Wu@HgRFPJ{JwVPS-z)ao84+C?@VLr^@A7>?-L7?9I=s#tyqajtY;Js%wC1>fAvOjBacv7g6%abnmcJ9sj_)ypHkiN4>l<Yr_W6K3vRxhM9mV4kLrFOZESSAir)*vGdt|aiLdOaxgikESW*4*cuxmtU1QG()#nf)lsKQVCW7pwTi%d!idl>>u^Wdnm>TbNo{PjV#VliZe#c^VVX=o;pea}7PrTAH-CmxGgtCS6ZjjGjac5{B#E+mveia%P|7&J#PGCtB^R<R=vE+Gfe%4_VJ3>RYaub+4z)6m*^qgp*S8(b2P)t<jL*R+OJ4P;oCypf?i5@afZHhz{`@}^7tPY3LK*#@Hqbhf~)r~^JVzIpdcW}F5SLjv+1?{hQ&UEiJJh$3L$9|LO>k9hg47f-h2xO+9Rjp?U;9N)9)&kgCzz_PTSD$9e!G013UU|K;9!ccD*R(;go-dUSbA#jOWREr1ee319c-bE{!)uXk=u1aY+z&#4yUZ{|FAkdFK%hN!Oab1QpYpvBmrB6uBLo&H7{bCUuEQ(^IW~N3_<~u(aS+U*bm)O6-aLOtazK9!&IOAGA}g@rK{=VK?VD?>NJovZ(t?H7EW3OQ1_Sx%vD^@HeFR5I<oHB$CipX!$Fb-GoInc^9x6Gyb8~sFNUy?H)6N(-dqqnAfjz*%)Pjpw{z$9-BXCw#q!n4PUzJRnvhP5&c}g>{vMPxaInfa0Y${hobz(f0l6@d8&AN$XuDRCW$Bh4udbOI7>L*|?H0XRWk<~QD^0XQD$i2dREx!zW9Y1sS<u@C$Z<)TbH6D_1ltxVo$#3g0|6Cx8%OefE@8t>(S@~{z*z&p^t){}!u?HXbY=0}F3QA3NIKmURhORhYmJnn7o!EZO`(;wrx9N_EG1t^mv}X!`!8QG|m7WJ6_Dfn)Y#6DuVROsBcu~;%ps{@&L6V`JL&gb1_1ohVC5~H<n}DDcQ?Vp9#Rr?Nb<W2UFH@N&S-N2Xf4f6ZM?IFfchonuVE-C8(S&WZFUYUK;hmVt4A{6&_69Gx9!@h0!@3P<dzfxH9P;d*3r5Nrm;HXc?finx-L^+swq1;-C(uvXk^jQtMm<VNyqBtT)!2lmE`%i2iFsr-6iW3_hzW*pUtU2D-N4kt;Vv@iDb)ZeLjug>0vl-uP4cnPDcxGWtwE9i;eQHvI3ljn4j;gdIQB*P#eW-7BOtB7XS-R?pt~3+UAUGB7M=_HI@`&o1(rR1xs-n3!TVDvdzmI@l2k20;zUW0J77ocoxQ(Fc}_>3B8^1mMC+v_=`?Pz|C!nUmS|zVOa#nWt05Rk%AErCXYUiMViR{NtATw+;9z2&2ssv=*tsFA0iD&6L??-S6Y5C%h4{}zeY5Nxd}ZnJQqlf)8PU-?&B1so`9W6O&w`bH@dt;z^-;S#!7DR1Hl%ket`IeF631qNDdAq-2~?JRX2Q@?31_OJY*jBG5xyebu&PWqvje5Q%$O(^OEW~2TdJ6?Se)ML9&N^r#xHB$>D~A%&!@CHYfeqA?s@*s&leUn)bb^SFZ-1;xyqG79dq^%kM3yFY<g9EJbg9AZd)ZxF6a^{1MBY)nR!AIsU;qo%M}YZ9c51qz9_cF3ma$@hU1Yjv!`tX8MkfO>~bWEtNb|k16t7^V)*8z*k|>PD_r<D&;>cyy0-5qBc1;Obce}=!yzk7D-OV$K@+c#UXSBf2f2qB{2}Fxc20vRZN%Ai3sS^}wxab2&(voim7OH}_xIp!Yz`mI=m}Uex*G9t;r=<0XA>VZ$U#bDrKG~X$g+<u&j+0D^Rq9dij5MD;$sM|_SM8B@1CP<=mI3-MUFe#kd4OSUN~ur031?+<PeUp!>4m+*;OE?|ATP!5=<Th%C(Tu5s@Fv3dT$OR-R@deB2`{LGKuQB<UKdQq@U5gf;-QtC}BA5~tb^(od%{Xp9H}@V2-u<j<}8E-^(G^o(xJiZ}x-Ac}zHNHEw6Mo)E0V1qNzdWF`&i<1G%7^5IctS{<SuB8w^1O5CYF?VpQ(?uS-oH=~}wA$V#bdr(+nZei~x<B;^d%s22UHLHrJpu@-eoA8N3J8@_?kx?><ueRk5(@#<*xt+crA1-=r(tic=!;RdBuEi24T*|kLsZYcw<*LX<taS5M<%?M{13i&yV^XvxJrr-qAyE*5M8=|ES&M7kW^NH)ckHx2O0AgMY$<!2Dw8j972oC?iZ4KnJp}d0lnByN#jn3U@Oe=e}t+AIajk@wnuS>pJfKItn|6nYsk#=zQoN(L*!4r0;4`f1>WV;8*QR|by5YW!kU{>YCWY&Tsm?pki@X8`S*@rR^ncV@ffzwr$+fwP*GB?y<h2n^~}yR+L{!DK{xHy%32rvRNLK+3=H{?w9RF`lFh~HG<3T$9pK<Un!Y>J^clLuASyj?-)GWNasidKgA~Z~jl)`|HnNr_G58K7vdd_jVz-pUSHaL7DBdakPCY@Z)-jBeZ{TY=_e1(<%T~G*9&WHi`WN<bc)OSXB;05y*nqSaO3*dgsj4nQQrTGOVQ96_(zN_Cunf==Okr_;nE#U(ALQ=L;IZZ!1h3H6bv|QPN`5b<@GOeMQ^%4H5}LHLuo?fxj-xcN&B)1$8}0<!<rt~FhMkz|1-ic8HvH|zuTH+ZAzvUzZ}&OD-UHjx9L&p|o_wCnWMp`OF|Sr}YxR(CbfCZ>Dcq#4^{M$6!Dn=z21l6`&iwJJ(pRP4DAhThi2<LCtu)=qsAMkTBpC90*_0DF-bvs{UM;hwd%=*wx&+(zMk(_zZi&%@4XPFGhpboC>1quJIciroW?wdcTX_<;+FV;Xk8kTU!?qgHJk;b^)=`P?nWmG1q!qQ1V~O_rmFtflnw@Qiz$b3)ys)En=ZA)^|4LV!(_A3z@v@6jQ$tIC5{9SMqTQ^rzb}Pp)yn&7I;H&k!~6xU1|*xSH!!<Wkp&0dwd!QB7Yc@0)+$M~VL?f2h7Ai6A0iO9u)PVT!p1P(qmI&e_f^Lp|BdX%kucDpdR&iJR+??7BHW5!^5Pb4QWi4^G<7E@t~ttySY;l6;r}Vl2V#huubQW2$hVWQIZ0i@(4Fjo)ATN&)>A<4SFS?}mi?~m;dl~`q=ep_KM%VcFqE)2YMm*H4w++eSI@y>OADD0#@q_Dty48Bk8M><l1FGGECR}pogQRr3LQLFsfC!JL$s`gQ^cD6h((VdeDYdF9b8~zUqr?YmfhEkK=k_%E2u8eRM9z(vDGDsuLA2Uuq!}VB^?5Z4hVEJW&m`8H}mG!yFJ$f@M4X3FMH4Ta#s~->0Lw<NYr<4D=PNu&n;X#bXu~Sujyq<%#sbG+D=Gw8)0a7L!Getm=tL{BO7gJ1d22T3fj)<4hs=n<f`3k+u1ts?hDK()26HV9-_HMI*g!k!;AVZJGNU@HhRTBpKT9T!2v1RHDF}?D8)qDyt~k)Ka3^^({-_EceuL<@_|{wJUx*F2OHiWct}WMh858|8PM}{1yV~G9>X14I$mt(tR2&GZPA&VoqV2lvft+Ww*vuNTbtIsdo#spON7DqcA{v`0O!K_e0kP-e}B-IsTP}WZGDW}`z*czd8-mRUc;8xHS9&jptf}SeJzkCJ?y=Mm9V6_6c5x)Iabx-P#rQXquAkYUN>1hz(uI<#`Zsd#pGBTe`h|5R#TXx!vn$XMR-`$9%Q{CLx40XP1R3}u>tq*{Lp+0-TALAK4>boAPGu)UTU=EDBeihQrAl)^3VNed1*F-Q{W-sM=3#2A|9$G<bV@2rj}4jw#VvTEdE`915j6T`Ot1$iPc=J;1#x@kb}{V3H{N0wXP_VuEM_0`E~n~KsJn;qDyZEJ={O2KF*%FuO3lSM8c{Pk94QEYgL5KlKiBJUlJ+7vU^y{8VcrgN4DNz*=jk5Q%;=%NCQom_*hdy$pm}>8Sil(UkX=)zF%ZqAkte`#F{Ea((BtBjLP-Dxa#k0`W&}ZS~~NQYl^mt8<wt~E{WxNA8AfHRdN`O*gr5pu(JnDR+xxJU_zx|T+Wn!OtDN>N}7I~&D}~vDz?=Cz;mr&6W$5ODv8YkgxP>UkO5&MM|iBo8-ePnZWq@!N`$x$0AM?ucBHr?kwd;Tv`BIgTz46*@oV+BsK1)nI1Gs)-Ts|5KoEZhvhqC0Jbdv7pOU3ClL4Pd>-3c)%h*3s{xtnrKu?Z-gdXH1f}6npIAwFI(H*L3eX-Q&a#3d_<(3~%i5wRU_=h2#3Dc^d4I;ZxA7ZJ-5T8wQVOw*8@Its}hr0CTlq#=Wtcb+FqQ*IG9U72;R`-ruWSl`qu2-v6DA@F-3J@;?9%OTc?*;=;D1F^dq(B;XlCW=8PG57wf2HO6$f3<u%pf73K4Vs>nsQHNx5mJ<*SUg<n*b$L_)c?L;eXksQudg{Pp%2=YgelIZY=kqtFZh!onW2`gFlew@QC;)>c`p&8?uP78|Dw~LFFJxfgFD0ELlX|M&s*o6|QY(3D9k;l|TuE`i$>{Jhl_nPhB$k`NeAW9l=2EP80RRy!;x|9%_g9w<6fMpuU;cB_xRtmD2xdw`3|^*9)zHXxKR+6O)MS=n@Ak2{vSmOwn#v61@;{!_79JwHm7h23U<_eHZ}u@4EyxJP3gi0$%ehQsOsNW=<JS!W4<M2;SWTUB|&5Z%~p=YtFUF(VX-@J_llb@YDIk%J#<#8&Gui^=n%}F*re>>5q&)+775)&&N;y2*v1;7T-l7!2u^p{pO4cWMME<<~!{sU|x6{UO0TiXRqCZ5tvXi(k|>8oLHnfdq?cVyMy*??4E5B0h)+on*=nV`zpTpQ3#D(XhmN#0XF9n4gG5m5sm6@+YGWAx6R=MGU}6Ic%}1$3X|6jw&1NyHTeq)Pxal`wGmG~jowRWs1G-vzAfa5rP=?SmbTVERk^|PU=u|B$8`-)0Tv4`t$m6pE7yP(OHXlAOkF}|wA>fc3>(c|Pzp8aP?jGkHOYs~#g0oqrSt2!)S{Ri5hicB`1t2cWDdQ2hLoBbh@Sd+j}=-=PH9Bv+&$2gGznz2U_`*lUf1x{Qw|W!>)qm<j2p9TVo|2;Qs4y2$d8Sp{77-CLjQet!<CutfOl9%ZCG}o>58!uf<qB0>piTE9Y?fKL5XI-qF0hTT~kRuXjO!5>2x6me~CK-x75ZbGo*7uvTmpn<HX{$T{KR1;fC%anva)aV{w|GlG#cvq*<`s-LpVw4;ud$VuKgjggxcvu|Y|hT44~RvSwOhQyZjH(gax{()H3}Fh}cXnBh)ISh+CFLYW<ctZrp_uB>V>$;V}Hs_q|K>W&gsstsiB2|Ki)Vq}2$-RHR}h3a5@G|Ag@^IHqOg6*Qw(M)Sk#6kzPULE^UmOMWBF7`VMdV{Y!LX%G^1E=>AGRhuc{wuml>`wm*YC(bDiG*eNQ9Rhm-Y-+oTUuBXv&J`7Po*mm@+24P#2`N}d@8{MxLAiEe^sEE|LY>`#{lH59^a>Ka0f>x9m+M2Ux7>s>(ja^g=w}#5m&~>^P^iv_(7trmu}NX2YU);eu!H&R-VTQ*%&71Isp3wNO;DD7xo3W7F;T8?VYYG)_AQIGYdBg#fL|=wPy&n$Amk;nts`21A&yo@a};4aP<GymFU>imInP^U=BE}8qy2+Q~Sg|ZC~&V>pWETj0V;ulD8-raHRlG;;y`bw@Nq|FGKChZNKC6qLkOs=`q%)W33`INkt4YlI&t+KIg4#$hG>X{GPmJWm%W-W2WNEcHw406asQ|3kfdTv(R3c?P%qVuV@s^AMxN5@V|NTP;_A6XhZUOL4QbX7RszZz81O-s!eN&U{R_w<RGL?d#c#bOKgfVqj%UJ(lSss5Y`2`g;H*J*eEE+%=xOKIz8?qJc~PqwM|)F%=E?`A4lfhx&SaA!VyYVCe0Bs0=N38^8VO_eW)TXj>i|lhzu1IuL2aHBSinnEL40}O)khjo4fP7$~AdbMRU0X`3rM*iEZ-663HnMiU?E%tCLobpt?@7P4hn2zWa0SYOh&7v16n<2KaFAQdKe19IVR15*C=`BUsCyhS|5t)Vn2fR5y^3oRKHUn8r;%p*m3<sh&+H=at1&$J_NF5G6vImY^5|*+M3tit7tS+&5rca^3(5q-}?eAa<aF1^$ps5^sJS5k=!x8Z%%=wFSKJZX*kz3>yP`6ia#qKegEyby+xxE-ru{om#G--f#^98eFWW=J+i_9z&Na(1=pi(U6u#K4}=R8rzq)K4f~AqzlQ9Wa<-Xfu}CyN7$~I!t>&U>2!8YVWtU-y`Fmj1u4@{)wsRGddEJ7>9)+{QBoZ?E&vMpZe23{t2!bec_upenydrvqk*_<9ecxc3_AQ+U^qe-tbLZ=K0f(Zk1_W|6fAm#;*q_O0K1!9Oc#B|q`ok61BOc=OvjEBTFIPsHddF`YbEpjf0Tx<Lyxf4G$7n6yjbvBop;1;@$z^dI&}d;9W)Q*mZrSNa~MJ!O{t#8tfSPR$?;hXSJS>hJsOW#`#eOOfFMGjq*T}*r$3{iI4cI7@81`*ZW}B@d9J?7^yKC!IYxF|3yGZYy&dhb6`xZPUC89QrAmz*$hOY>G&3WKpXWCCbgS)lR$WFuc5HVGnct3#XQHi)dHma+NV)G>#4o}v1|}DI3k!)WP=j9FiVj)p$Cu0PG;oMdZQD<*J#$0v&_V`^J|hy`jbduQrCOdT?i1rK#H__*cm?2^7y~5joEEdF@m`lzOE)ofROaj<DkgjtGa>`0p`tntQPntsRgb_t?yZZbbh&^jRt4FsMmkVZBzcorT0rc>N+MRoG#>VpUGRoQYqx252=iI9Mt<u5ohQ25>Eezt1xA@5H-2|z31K;A<!Z6X3#}T&G}tU@JFUOXU0@o-cTBq=3adZPlf@;1;&-Ed?8+XC8~Fr*k}9$(e21V9a{k(njd%yoEy*}czG^oa^WSaOy+;CQ6%^mu04p8e;EFba*%k<~y!)<DT)N~n7B%M6R2#LRC%Rm~x8PPy?%(9iKOrT-mIv`v5E5jA?c|n67x-6K6o7`2g^C#n9|^I?&giM(;NcfQi&&2@jes>yC4^pW?P?_JFt2|H***_?I`2q`O4wLD+m#4NSOH<?!AN=yY=i_ZBDpl#f8}upB!BpkA6QH0ZBx`1MHLpsIa;lcc{WEzKJ(8+vUrDp1YqA<urPg;SrM3oibqOFaFqQ$XC(;6xn)FZ;gDufBIaDr_&RRI&%&{&Iv$)!@E5up;3ycfR+G5B3ZnG2x9=e_*XH4ixq$mW_jz%RE*H3n8xq@?TxxBF2G4Z>&|Q{2Q`VHMr!T0`*T9)^oqN|GvvyNn42?V?c`$z{)xhn~FzweJQy=?4&|oK?huYvvL(BYb>SE_g9WRD3d#-jR^{I*@vXnFnL%8NQt=yun?;KLe2bN)To+2<Ks6mxDRIo7nuO1QXdD>YByIWV-J?Y}!(p75wnm)6(?L-|#vlr%M43{Sb90cyE&<8?Ko=~H7SKdV7nPXcB=2L??O`4N)4v*!bD@N(Ph1QnS%6ZH#&maD#E-ZOFXe|T?kuz?iZh2ZX3}s1XxJ8f8K@PniwmWI9=h)i|{j?YLPf4hzLu(KTLX=DPXdntA=G2oAw2DSL#C+s4j%Kg8-AT%Wbe04lx<KLH(`%DMiX>Y%x1EFj+$J3BlL3Lo*Wqgw@HPYjc;RXeKwkFAzW~emF)hm8mv<xa1!}_5j|DW7_~;>POJl|ER=rL~dO81Clj8zmb~ifX_#AHhe1wbOfvg_(eyT%2m;@6BeZ7JMBn(GM9gAt2uu`!EyA~~lI=i9tBCU~%M?`Nt9me^oTqKnt?rKmyLZcOdPg+L1_~#lZ=Hq77Zfe+6ifoFXV*}~4yA6FflN=I`jgh!Ukpz!iXT=8j$m=fXt{G`HNE?=#mX@MZQO-%l7!y<}%~ir2b*VGSegPk{vJAq|a|a!;<Tt`G!k;M_*X68mw9|>}0tdW=z94+~uDO+!w1n4B{`~ke@KVDWUWVsSq)NbtI)svW9CSm4T&Pva1JLwk48x=pLVJW<lRGOyyMA<xOU%ZyiP_c>NPYXN-%VmBT*rHC&~1#&6H&l_pY`&GV%G>9QwnAz&2w5_4BB^C$?%IqR`^-D<0(Lv{67{^Vd667_oxc6@a(fGBm6Mn>Y7dikH~a+6N(r_trpDo2h}Ow*>)pR63A(!3l=Miy<#d^5avqc2!Rlpn+Zn}G)Y%li$1Vf2W(hY3sD`ER;oex*Te=j0@!?y$Psl)jK;T{&6c`ey%ZH_ynP_EvK-JR+S?=}GkU1Yi*RPBdkcD}pXZ0Yib^ev&Jf)<=av#C`Py9BSg5o2&{X3Aur*6sLsT;Ee3Z*^R#9O2EwLbl2HzDb=ueD7#9l+%@!FG-q+Y95CZKZo5%@N*Pzx?bAdHY`mzJXdy(-dN6zrnI=JgnOVWSBkv!RMKqb2AZ*$S?ffr$Qk94L0sj|-*%4wN650<QmMNi_rZ%15myr_c;Ep=;kwTS>KcVSXKX<wL{01wQa+Pw0+$nFPJzgj5(^xvjC9d1Yj5m<q7_Nr<590;&iK4Hb=wv*4u)Lq&pe4A;vRo!nXM#pjjtL~^A9ZYy>IbZiPQXpiLWa6==a-#6|K)PiONvou@1W7WI7RH|*`YRfuWZb50RChMd|;&R`F!c71+*`Slfn855%?;zm5Tz1nlk`@|i#u4oESEVCZht2)~GHWE2<E;s{=N8yt%O;Z&D6PzdT#~bP2R41mVDNA`LZ~4p@35@00yNq%i_?u74{B&vxvytY7%9(XD{>h{E8TL}4Ewh>Rvc4fA6+bFYI1>V)>_I$gIbq)R^LFUMpKk4GboXH2K(-r>FttgWQ7h9W63_EL8dG|wI6nv`0$eeGR4NpzASUC@F#T;hS4nIzimgVyrR@nXqbIo>eAs1L6Rn<5MOm|l_LM8BcFIN-AaQyn;nwrFh-Y(sL3#JPUEr=iTMYzAcPJu7KtxXtgJ|j`&dR#=={^t5NSIO`&)MjTuIPBAM}Lb5ix^9vsYQQXSjNgj`3D@-N$MUs6`(dK*BZfhU<Gbb{@GB^MvfB0aQFls9i&tP#($6fI1hV<kXRG>}mINRfIj=?j4bI5zA0UuxN`Fn;__0wr$qcl3~T`StH{S0%cyy^~SjtK%2?X?IN@q!1ql|bW21WbxGc3`J{X#bMZh)gxrDDV>oiKPvPRh4mM!D#3OapWdDr|A}_()3c?8AZUq;FD~JFS;^4r_(=k)0VSR$pSsx(rkI1Axl$l7NsQn^TnQWF7N6msLMW{7dZ&m`4I{z&}@biQ(i#gt)&F)P=<QvIc)DjcG6-I{DUOM9C2&ZlV9FGFKv{r%{P^<0}#q5cM%VFWv;iseWvy{J5r5IkFBMBY4hqzRX^wWt(Hg&r<R?a%aaa9Q^M1fx~2Og(opYEx~zo-_P)<gp$su+wknT&<?aq<BD1;a{}ice(;Cp_eCy#PWx5apd{Lg*p+W{^z36&wCAL$UlAqk0a3$-jdNan`=>sh!Yg)ted9q_9ZO8*JCtspGHafsN8}Fl;*5*{Gt0uDd(wxWW><JSKJgOK9QUOhxMGxT==GeIGyWn+e0Y-!qnp2zE>ty+SF8nQ~a6pBhRBjiE$_*DGUFZYprRfvha_5n%3s<IUS44Kdb}MD*i6bv-^mAK8CHm_$?zVuJu`X9R0?REP<-LD2#f4=I)6=`H4<+!6dy@r8C)b_IJFw><JnjI?ZXY8^wZzhwI-P<k|&c5T+8x5^jK3ErSW3VXC+(<oAj#dPsLoT5D^R-RDPg94YnFRWM!74-NACz5^afhnuMD%_1FBT}h>QM|6$YU^Lr`eCbf>E5#dJnKKxAIHK|7|=lOoo>J6XQS;HS3u{Z!Ugn(07#ddKDEg+#?=dPKZYv(g&GPrdLkWyqg;f|p>tfCfckAI>Xj{T)_%%ERU=pZ26boMqQhIvj=xk|{=Osnh`{D#N;1iVJOfAE(aHVbi+z;ldh%kFsPn})wf#$MNTdin%qwEgAZzx9Y&vcyjSMrXIeCc>rTDVJJLl2=Fe3AXp0bi^5-23OD?KVV@<-3C+32QFOAv!HI!h)CblrgC+=^4uMz9G^=syx?1t-YSni;hB*o-xRG=B`iSfZ_<RA<y7gY}iMn??njySTYP2R8SDV+krhur@#)a_j;ky(y{#zQ8H2{+hE+lsXYNMt|BXZv~QVf={?Qz=grBCSBmexZ6TfCa(?2H0PkPuAK7>pat|$>Y-EUN*8Tp^0W~)_|xY$<uLjCydTcYNzyWCY_8M_fNA3@j8H5XPivTAfA>m$W>*tgbtqh?H%es^xHY*sVDjDuI$y}^_3wyDa!e%(X_X70_3`EQhn$!6*K-#%uKL6pAS0CscRh+LI7IpsSHLP#az|i#LT(kL8Qa2yj!~uisn}|W{cjqoum`6~X}Nzt=h9|_nbu4l5|TumFFumI%}@x0n_Zr<7nr*+=q!$Z6|%sr0Fn^x5Ni4Z(`e&TXMJe3y!@P}GzAhEL8{KquE(!6^CUTG%KDQ5YP*IJ3~zk2xNn#y@j5~9eD2Qjuco)b#zWywCV(e2|LzsJk?G(tBrX<Ba6|eMQ8-x6LF2m|e#B_r*DCe+U+crtMD;*q)X2jb2WV$>aTKXSEiMA5(aoxR$onGyI0)MNy(EY5`&y5<K^s;Y4`E86Y+F7E;{Q;~?N)l+QkLLl;@3iYQzP@sy@nSUZ3NDy6qp_J<xjf|G|q%P9M@P^e;a7V$uF6m%X0}lzTw*_#&8P;HH%^d-4b!dvH?UrKl}dueZN2FLLdu&4Z0Bti@N~_z3L!i0^)K^`2ho@m{r>Es>D#JB3f+g5>cTe6BVy${gzDV*nHwzo>{<-#ll}-)kLWde>;I9l3zvq!?%_uT@VhPRm~?9GHW$%ftdW4A^-=$Cm4!T+?Szh-83Oo%zD-#d;(k$D}a#Epf1DY<PbM?k-|F3>OViusp9R}<K@(U^AB!OXwN#??J|_k{6qIi#x#E^IGYl+33(4Ita;3`bi<O<UZdRvXgW+5$f`G1X0+Q`D^#NfDn>X=|2-%d@WLLc0pSrF2Az07xgetY&85aua@&)JfOGOs%Bo0n=Nc}iOuMCpD;z)oqf!N!A+lU7KY^G%MrzYar+R<JIh?|Ha^5n~5dz&)$EYpK86nUov6jTLR;qskZG^5rG7Wn{^9JabeH43H!&tKO33ePb0kiZ-6<-lS+@e`1pb||I6rg6|8x7UlL^v%S;eB4}jI%V{a_oCB?}@Bn|LiH*_&)h4#77Bmi8&R+;+a@C;>+2dptG_^k*m?sa^4<)F-ry5mFYPbVaO8XB{(p6PHO#HX5OHDo8jxc0u|Zvy3GLW@oM1L2mp62g!1t}f5()6uxXf|!!O8)wg?{JI<f_0_`TG4QfL0a6b4LR?^3zz?|Hk*H^xe101h$*!S6V_iK5P;O6#(g%#3|^1$3=s4r*$M|Al>YFF(<a#eqp*XNy$mw{UQUV!JECVwC-tTV?-nK)5t_;n`aEk||X0_!Ry?doXk2E-g0NR$r42r92{VVQ=P4Rel;VZx+GWO#{x())hgV{AkK@G00DK=D<Lnl*0CQyU+6<Y85*AMNykm<>P5#HOZTKW6sFiA``%@v0_Ah#IS=1|3p##d#>L*E@ddmeDM*$=bh?%;<JeY*2BLRRl&1^OJm)pX*qwN;uq~8XobOh-zK;>GZy?cO8z<^J8hR}NW*=l*W08oz<gEPxg<xc-mum|eoA$nt}au(>rO_2!5@{0WN&keksH)3WS4G!U#21ax6mRu<`wuC*swTY#tUA-<<orE&~{S67$fGq->ME?UkI~CTlT0UZp0+xpx^+(n1BJN26r;+NfJ*c6K<*+0$pRw(C1^MmGHGYL(yD!6>*z02P6V7Cr-yTdCZHb0N=ZIz*fqo7Ttv5(<~M0n<qQ|C<&&jfEn9!zjFm#+(!S>I8sl9ULTq{!_2TDC?L*`f*k&rn0V*hN%TEb1UBakILVBeYWj4kMG4^*)xh(jM8|Oy;ZOR{zw7BCdH0PK!g4O~jm~g-^?y{SprI*weqL0eI1=~X>hD&ZU8~eh2{p*FM<UgTDDE|LyG`Y!+<oBkaSO@f*wab&DN!1<lL8DfO2jolF8^%zzSvPHveh_0Aj!%wn3`MY!bSC3OFak<M1=JJq!EHl9Z9`NQjtcQ!(n~XD&&D>I(5?;a)4uTYY^nN7N=FB+hp8e`8!RcS%~uZ9d&YBVX{>Sscpp8*)7;tDr-8Ty{M?HFD<`HSi2?yAUW5BvryR)aD8{e_gzPw?*8$BTT80H*0yyttoh__Q(e+(_j9N8a}IxJ;zgb67z%5!r%?w}*>RxS##t>?3KS^h$1Y$afVFZ34J(9`2){l1n6!8<fOCi%*zn#=Z+Wv>v@VdJfsIqc$jqJKL|ah1#;wt{iMAUU-vWOv>!tgDuZF&JC&C`+8j^ez01&Pka<#d0I$eusK7Vx@k_A(hY?DQCuYH<q;_P>q(<3M7(QTXyn0REW8XEC4xPTwAf?Y@;aU_+T3^0zNKoC5r+~5gf@W~MvESXw0@ktm@YF?=N<VH~yzAHd<6sk=k6Vn~*TQxn?FA40ym`{pS)vQ*_Cd^D3JS-%cu;XeCVX>W!6mFdxQ`ukIhxP$%k&M?VCgFDJ-nh$VRz-&0NO(GGC&^t}V=8+9uHLQ+raC2N9dl0wG|-e9gJg|2im)b#PgEb0mGr|k&w@sALvqHlv>h_8_M2Kg@~nFfw|T26Mn3*Pv&19uhx)zY&{;O81`owexeg_ch5k^@_DU1*0W=E;Jqy7wP1f^UW2F+gg-w$vexTI}v02f$laF-d^Dn2CXhvRY@Na`KGL`iz`|CNM64&2X{m_xAZI}6`c|yGlD#{dRwd1Bi3$jo4jrhPmn_~f(jK5p$15oDe<pTdgwbDgLz5x2gq`zuKu)Dpckg&U*ac1-ag^AC<X%0Bv6Xi++{Jo7kt;dTphEfocp%Xz0Wmc~e3YXlx2!-I=$cB)-!!Wlt#tGOYItVa{kTN4;V1hx5OtY&(yg&h`Or?51{He-E?jV>`i68;Wlcx!N`85#^*uRYoM7N4R?f)bo!vS87w8w$H%kmyGVlN5*lgeYvB-I8$a$w7au3<Pxn0E4iq~E`jOAfr8A7LzdagRfPW^S}3Z*TgI*Z|8CC(wlp2t7m!Ya#LE>P}D1E*_1%!?~@hf!9J>ou&nQ9z-C$6mr+KgMy+J{Q3PDzQw2WN0WKG*r&1+VcGqUB6cfkvuAN3!0!_<C!79R>`9bq6h6c2EKPv!pWao0dT9iNx(!}+KvDw7c-V`&%znnVR2>oJTGg|YIrgTe;uV%H?i)!_!=_no18m(8G6l?r4`-Ke_YKc=YMsHa+B%L`2~X#tX~5rgju8JSav#EVpX>iA(Rcdzw`H~KivNoshVJ~Ol&E0gopHkoen-h=g*X$l66l%&DiRrG70NMM*^OKG^!y?|CFQ+eqXzBjLN5F(A+SMqI~{9d<F*%&M`VL;6{?AdIJcNIt{$1i40QQ%tB&CTO-GcITeYId&+?ll+(9-tLsMV`_D&&<tIvrKIS@KEL3aANhihS#vlJ)-8%Ocm)g}wp8R;d;M<>0S=(`x<)Ht8nF*oV1s<D;Cl-)M`e1y4c$_~uEA|?+a=U{zXoFjEX_jPFh|8%#H906ND4LSzMu)azk8m>MOVt}O&v7fA~F~A0NHZw-fDmUA+z}hZRBK3}G@|%Ur)llaVVi43z31w>dpJa)s*mBeVLPajS%ntwIJCUxoebEYd8Uc-1KvkeLiiEQc;UDNI6!94X-{?2iHBL9t@$E;Gq*03U0sd$y5sv?4u`xJ?#n9C}Qc;v;r?dFF5hYd=-EdU!ueeod8D`fWVb?}Pm&X&0L@`Z+@d{(b>fZdibbTnt2p<x09+-?cRRmR90HilW68IbfgvgdJqf$X)*GaY?RF25F6~Rb<l&;86bUs`uqF<)yx)4U&n7L819J<Y=${+G83^Ng(yZ>O0d8U<2m1H+CI(y)wj5FEy%DBLH4`%(iuC$ZsmZZW4IoYDH57W|<bgtbNQgvX^Mgs{t65!xx11xsYD`uAJ{+85$&F8EzwG>EOMpMPfu)@)g%b1gDso2GCZ>hg_wpn6-VB2_sMSIPn$jhwy*_&=}ePPODZ-O{{tWRc6(Wh1o8e=3?fYM_eA`1FKUsMvC8`L)0vUyXsUA6#r^kA|tW(#=S^;!U-(pwGIUz%BC!=MJ#M)-|zdE)~+BY?np*Hu>;0FMft3Q9nph~mE{iGs=R7$%rM&4r@T7pM^sHO0CcT<D3E!w68*92>ohX(khQy_RZ+S`kYU0`L^biU`04&5d#wLF<qK-%dHTl>NIv5tpMzWzG}ej>NiNQ;pSzRvn=E^T|;ECMpKz4OO+B?VgLHE-M|$BJ5gxbx4$A<)2}g5G;4iEgyD5Y#*OBHryqH@<ZGA<TR=mG;N>VB6JZ`@8N2h5^ckN6$b=bj@Gom6IPv=VI^ZG*N>eXkU?6<#tEGWqx#7?<I_p#b|K3dd_TJ1rD`3FF~me6^w!rAW7}aD%LfMjk%Uc`V!GbK%tIGnB8XTmSQ(+U>T(F(`uE2!DXN8@jWoa14EtkY?4p5NFStMpsz5A&8v55}xP{R#T;Q6FnCtO(&cm#=Ah0MJV$6M?y&C2)1+5e<;N!MN#wDi%k|euE)&^=wXva{hpMrMQoINv$_BtWdh*IR=ostHZ4ydyZ>Zi!sD6ya*{7~-9%&VAbdxWJk%T6C4oZ=+>lqvwtg^ni+bD!duRbm6AuJ3fP7s~ofo1j2(q2r|L*iX($NmWg&*G<|}WzUJFMJ}I%ltePC($CV8>O3%nLd3cJNT+dR-;G<m&p!0qr3FL1{3JHrXIryi6L$NfkKemh3Q44&es=C&0*WL(Ggtg4M6&lzsT(a(Q+7x{IhFYBq3m7aPL`KB3AbZW9dcVZqtdeQHaFc((;Rz9FHMAWSwxc%S;Ej(BLW=BqVWs0I-Ze+F~+dMpE9#*ZO0DSR0D!^@xWfOco7~PW;~`ihd8j3ecw%rp~JTk-U@&}D106k0oBvTK9dn?R|?FoaniDGt<4kyjN58#XZ@N_hYACr9q*T4c^`)G0cr+4>+o1dN0!GzZa9i$B$t<m=wc^)Cv8CPaS7ZDnd=p><ewnCOyXAQ&>jiT_X)$=WQ_~y08*?;i)?^Q;<yiunz(Gt1*26*zXW$p(>8#<r%hbO6TXIY%$PlcPrq^_=GbyuKdaP5_KSi+#&zqt)k7w;InmU>PvpS)3vGePCE5T+teWyT6E`^kMs4A9U)whV7ohr9tg3ol<i0*{BMS&YD!<;Dtwpf08JQ5CUnk(6akH+*+wGFz(Fb@as#5i+H)4*oP4N^0<dG%-)9Tmf^Z(>@J~>llXei=n-igBfG!`jHPD_7%$)f5H8&wl(-v-LdZ>WnB%I@R{?QT1S|C45d)C47XeLa8KTeeR_0q*urg1<=M@e>W*aVBEPS3$-BA$~sI9J)CT3F3tmryD{#Qq2QT<E&YP&#^>ai1$gkIga|n(Xg`Q1ai;gFDvnfQN3MU`_#R3!pIMTt4BKzAcRsi!NljK5J8xgbamBseUgGjbBW!(WCa%9aD`YmpC0lW|3(G{2T5PV?JoF_@qx{pwB~cQ>ex<KKjoI}io;>l6>`5D<(UeFXU5LNEvlbIchJ82Nbwj@W@}Ma^*^@LF$&fVTkNe<PMJ{dx&6-!=S*6YA<mgblB0q>&^u~&e-<c#!7)F{$)FF5HSD+g2HiX*SArh(d>_|&zrwLe!Xg6{kQl*aqM#yTglOMp4FUMBg~H6wsy!@A^89NF+)9vZT;1$OL8YuBaaDRHND(FotmqF=6&Jr-ydV72VwoP)xhM`2=^k`kz(8!1pEZL?4%VP@)GTWk77CPUu$L8aza=TZNolKjGMz;oHn^|)7g&`%v1I+Yc1@oYV`<C=R;ta-?pekO*kdb=zBq=?EdNl8Kk_vJiE2G3uG3L^L&X2Y&vUAC0&c@gP63)_3`JqvTcW5bQ*F)_7RpT?9AE2-j6K&Bx|-zvJVr-#76u<2i}$oY^^O~O(!ahFUAAOEV$)e~Rz^?EV=2N!Ap1aQB4YHAaJU4N0qQ<a4}PL`xOWotbPc{czOX@(2#Cy6qwIScfQ^WI4qn^6G(GPE>NJO}1=TF$S8EuEC@Iv4E09{CAU9~9L=|erI4#EaAL>;7sM=inN@jS5hGy2EUPYRIwPd<O6pR5}ZFes8c5~K5WE`d#<XQyUwl4K?4_0^OozWZRCcPA_gql`uHVM_8pk4qmnPaf!&t3CN;YwH57>Ko$ZZO`o_hT3TblW>&)A3}`9;thf#nAL<x0m9I8$@b~<r|o&aN}rE75(ip3deNiozGT1J{gBkk}PD<=Fp$&3FYXyK@ZWG?V+FPVZ|}m+nS>u>UC7ZU9Fx^<e;DZYvm70kTwt_la<io`1{5$Zpv(;-PJYg%JIEr^Hri=?Vp2!JY@?508#1<LIK#9Pja<zQm<@1W{z-V9!kqX78>ymu^li{U^=OMz}x46omE@GuN9FCyZJj4p?+A4NXObW|Dwgbbd7Gv>Eh}^NLvzf;LLwK%69NZRVnJzV`>_k1&kj!ClQL!1M#Tz4LoTf7$^BW4@+bYffT7&#ANjqduc{qdyzMp!-2GpD||hP+3Gv^l9lvS7G+AhWC>NHB0(ne2$evtCWe|mLZRcNn<Xss;)y3P5V0b~N<CUcL+OXq49w0z0*_4$A{plC)di6_IFU|c%)Eb12QBdlWgKXWoN;Aq3I+O@q>2VR=abmV0_3#H`!^1UHgUMEpzFOG7;#f<O`;oi8*4;$Dkg8eLoa-{5ES{1Fn%aw#aT>(Lk&m9W2^<lBuUfdI(>rgp!(EkZn2|0?^CMMV+TvBqljXcDB99?wZ&9Z-2SYBI=`RL6y5O3XjTG7UrYeC&>ylID9+Y^Ql=E!5q1)7XMxcYOzM)a-egf%E=5qPPhsS{slmlEBtq3FJv1Ytr(gA?SYUxA{NIAJl<8{b9XI@`{akG3ri>q`C!wERP|)5IG7sW}&dR@_9!C)bd2?$gO90mhGH~b=caCFe3mtNq3&vbOzE=H%USTL-#dxZl5SFxR2l#W7x>WK`k1Jm*C<P8sUI|$wna@#LsC!-v2$qvkF>R=QV}pAC5nkTAD#upyP;e?$XRU2Q03}>=EL!ZynH!Z9_^@&E(aO~<L$@T&Qm1HtSsZ~D`hgCLPI$Rdu0=nrS;UJs;%jALdeWKN66OF*9RigTh&pNy#@Tit0F}Jz)>;atZJjnNO!<3pc*PQbpna?9rE}I^dw~sU_>6Y!qYH0)78tQWYFZ8XU^Q<_WyFcJCvQIoKTkh3mvi^q{-`3v4G}6Ra`Qi=XjY3_QnzQv8BQbrre{H7+j+1$2;=>^lFDr%QU_<YZ2U*gRMEW+5v;J4pkb=lY<^GZ;>dAq`9Pfo53@&(i20MkwEAQTabswOEG}m|OKguX3$_rDpd!wck{WyD*~iS5$+8e&*XZ||K;G#rAyah^+bqWHEvA0G_S3E1kApCPA;aq#TT^Qlfim|$2lS>)R7+rkGZ}_sY3+eRuIt@4H`S#zINwQ*39c#n)Oj?eCOyF~g&qP_po$RM0xb~VHb=IQoxV7dUNvau#0MZ4o~?E4eL-8|U8Ui5jMiPOOg<SjY3k!nm$>cV^DzV?@8&tljIBzhX*?)yzRO9bR!><27f|JS?mlu5P>0pl_hCp!rfy7i-#Iw?&)Q)gxF>O1@d)S7QAruy9nic1=OY^?!sHoJm#eqr4KDA(1PDy223}hw+T7uZQ|MR(uu`;V+o4e@k^Tq!THfvN=ImA;KPx4-Fk1R2ghpq{a_dQR&1@Gdl46OiVqUI!QEtq`Qoz#YQ{73Z#>7&`^N5`Y6EH0Z8W-er(yDRZW)gt)z}z365kU;lRIB?K&_I1`?9g$4Gdu97Cu|Bcp*ZLRYDk3^nwljQVpxDZR6v}nvU(QiqoSTLZGJ5GFJRhZ#+Z)`04su#m%fJi)xt@c+@UbVF)$)#SPYIL(Jjq=YC9Lq@mxIK*oEkrR}Mgizz$}mYEdYQB00q2a2vD)C-7BZ)<LW-D@!uo)f;U4wk1BGe;hOov)*9&`*dHt77tCNssJOvUM$LBY<3nI#}HLlCQ22vLBNMt#kVh*F7lY^Pf@*?@dfQ#b*wJvG1ju;)eCV?w55m%6<}C@ZW8HaFiq$m0TMwo9@U9v?Xjq|BJVXOirvAp3^5-ARWHgmea}!4JIWn^;?SrWvmmVZ<I$GuH6;2d&l=|f1`2|<`DXr?FsOr+b^3<8)nB0`x2zmP{1;Wk@*#!w{VF1eXp6}c*`2O%=c?u3nkkP0?j^X!07wIK@O@n;MI^oqW5*Ar;}uF9lw3HXIO>(twf<X<I~VJd711C@ALCW5X(ZyZV<;(7Go*YDHM<45BCs9Yp3#Nmvt$KqWQ>N=!(D+1e%xGCsdS)_b_-1m^jpTu{~uQKt#iJQuEZ+A7weiyZ_`oHtmp;kF8k`l2j&qyohtY{W7zUh>|k-s>M|K8!`Ld&LDMW#S(0h!4!Jk73B*vkKE%vuH-K_D2~v8`-BHjr8r(T25H-`Kcjf%R>z^hU2L8$nk^`OdPwvty8{t*jc^VS4{b7-v61hMnR5e@ZAc=O>4lJL?<c4M*n8(*xl_Z0?qSWMiEMA}n<2zhDj6<`Dl}4_wuw-njmo*lNw1@bxZ5A=jVJybY{m8HXJ4&*)XtQSvkv<!s(FQlSf_cn!S$f|%XxjeBNYYnc`AwIe#S&=dodPlAJRp60_8a}y=98Pk<C0zSqcf0OsS#n_xF$<ET(!59=m2t&eDu|;VV|CjYihtw2`}~Ic41*0i#)k{0ia5zU-lagVD*ll;H+E>2ozd_=ZJoPWemi|Z0VdsgDQBJ(9ZyzL-h2B5+QEMonUN+Ne>p5aF@s9PMbSq04AyZs;jFHU3O!jY*Ff52OV>!Z{E&2cWC3<(>SnjK{8QvxS??f`h+45nUbHGDv=djk}`Wus{O`=(<fuG<3*xpi5u7BHpu@lOu_a*O}QeT@{>qp`v5i~Y|o7Z!M_7rn62Rs4R3g#GT1MD1!xhO(~@gpq4Ct?0`?aTJkc&&HEk=YWQVh<>5qsu>T-&WOA@kP4o4DLHw}iv?yr@6!biGpV&-pTbPE3mbLm%#2jSv!Qw;h`y9aQx^FdQN5$=hR^+g``fu;d1Tdr$Bmkc_vFr6q!qaME)q@j}SStGb@B@H$;hY;3`Ac{|wT+kltebz}CxF5AIe=WntyeG_NfE|ki)xG86eNmTaH<5q&56ZVPYMcG_cQMrUT<CA+v#^a~)l;lZEieCgKB;~ovxIRS3nT~pU&Fq5^2{ZtW+GwQLE66wfy06Hot&OA=FWM*TqiCWxi*3ar#DT|-^!i0d8(L#>>{w{#-)z_&IE(J5MlxgyK>{v5E4Ld?z#3QF|CuN2{26-eP>ZAkXX4-A+vRr0Nl*~qhQ}ns~ou4o&|*cCs#{|T{W@0I7?<)$wwedz85~{b*ER&g@}4)5O9tAshq5lAi6)|ZEd0FvUcEVn($LxoygRb*`62966~8(zZZAJWi_7HGX88b^8I1NvCB}eDFhnaUZ^m8aq3vAlc8C6H5|Z$=^twf8IVsky}Z_{%hn9t=QGz`(&m{hdwez368=YdRFz4Hg>%-8L#2yTi~4TVAlbxn#!tbIlblV<ikdT0d3Ul_QNU532Jux8NQJ&?jy^I@Y%U`;&nc~&g)PFea*?M_I@8<{j?VAQi7k}!U(>y6FwD$WF0O)GU-%TyU*n4VZQ$;?5V7F2OjZSZYbmgcHqfG6s8qh?6zN$&a1smqzN=m}*NyKRIVZQCCCAZ7+~thqGo0i|K_*J6&KsFkqsJ}n_lPa1RWsRBwQ)K$!ty7760Brz24E425<YW_cQvo~;HSy-&S`$fz3PoeZii}2lpO#|a!76P+K3uqK={1SsmPFz_k?XY@I3!ZqB+MHCd)I%2qR}LAT0iqFG65ykx>-GBvHy_iHjaXjIZFc0m^eW5s;AD0RI8#0`}qZ1Hr(LNv1E91}E-1*0|H40Uu|yj%#iN-q^h{;)I_=P-4RjuACV)!Job@@{a?9!+f;&1gD!Gc2<rAjBI<o!AB@+7!2r&w-H^9TTII4eXWJda~vLvRRWYFucvPtRy*9IDB~5l1O*D<dwhVmPIx`7D>gyJ)XLRSurt23w#8w7k2wI|18TO#ls&78qYR`ro$Mcz0uLw365LYuGet52Q`8+}H19VyivAiYd*cK6`?Ql+0mSF-*sMJ#yw>7ahss^fSI$5>cbAPi^+FiXHgExXp40k-rtDIMNNRBdJQ)TtD(gpj^@6D>Bt!Jq_!tXp3H6|WRS$)|H9HN&SKn<3pSjOVk6NKPzNgHXqhLfqft_DV@q{CZnX?RbeyH+|9VAYin;c+|Bhe`>eUt=e2`wbB00ak?#c*IJWju{Nfk%)XC8@XOnL`_}UkPeghc)_B3kuOGh?C})1Ch`-``$sMfTPXEfxcEK)|GpZLvgzde0*U2`rW8ajr;MtTbl{|hJU^<W>%-c)K|WmXk>hD{-u{Y(qQ0JgnFPKY$1=RakC|ev+){0?duO`4Q3FnU0X0LN0f#PGmEADR3hUI6LnKoQIsinpC#BTLs1DLQWwFi_h!|NoP#epwA}tyyZkZ9s@W%+Z`dm%;0x4lv$HQg(;h;1SpbhB3`p@#sx8OcxQ<bAy11rS;YW;J?XR@$)$%g=-={g)&57Ohb!tpZItU4J3ry=2-yqW@##Avc(wCH7uxc&0JR{F2YTchn#puRBFEawZ42HqBkixHRM;jIVhO|drEy=|ilsdfg&s2<d_*UB**_$GlqPqhuE$jC_ob;#obqufcd<xHW6u^F$HADk{WqC*Oj4-DMnLaS&VLw=U;2sx)%pSO!9YyHGFQtw@MEA2s79y*rPcOlv>6a1Qq%2sU^hT3}IsdTPw@-9LE2Q?>Fd{v}2B=^58Ci(*r(H=S==Kp|{v94&tLkgm^8d^qGnx~bE|5~Rd@BA)@QC3=wu=72CfLfvKa3Ld9rixxjOtj69Fm$mU9)IpPtK$$T|7vRR&ZrmbQcNQCX?JV#Od3sQp-aUA~1OM`NBs}MrJ2#yhrM$Y3E~3J$tc96Xn8smzC|^L1ruuE*zkl8JYQjid?vnK(m#LaW$)t0JJc2jH!^WbEiHdcgisamq)P-&Dp)67nPODTXU$&%vo@j=B9^X?g*OR1~DZ_5bMAtK=b<5$*%`p`JQ#&P*a{E1P|yReFagmylbh~RBL^&s2E`kg|L`PR~B%JmEaY_x2Kw~IA{+2_0~?%eaLmh*9LT&Q#jsX2W6=BLu`MQC%n+~^5*EnYwx9|nN`avkF<s15NFG<UfmTmCoIvX2fyi^6rd)8oO)LJs@J@iW9nxd^t!~TY2bCgHvoo0Jg+$y?i$G%W2n<5W+6)fG5njb^(SCrO6fy^bf$%hb<l%$I2a+!i}rN%6j$!N;S;y-M5JBk-tveX<mYa;HMzWZI<L6^u?3=hog<>{)i7VF@hUh{Ik@9n>w9n3TA`Q{uBe&yD6^Tj>FUTHP<illC|62N=|HA<2U{_k?JI0M-2BO@{tlx;0uC;QHGBBS|8VL=qjEpij1>nmp2F$mH$u_5tHo@RaFNx${oJ#ESgB<;D#dk~*V!b2L5V6i$0Zse$r4$g5Toe1`z=>at=Giqs9<LV>xzgUn~myR>VKifotPsf__RF4fA%0?*d01tX{=YAu*!MQ-Y^sDH#6JL?g9f5;YKtuaZ~(%8BhfyEXyK7;6Y-GE_SyX+ilfjfX>fDiY-$xjRUdM$P+H1(t;3$H5)D^Xl156encmh7|o_<ALV}UmB3V@k*u($GG!Xy0hiG`$e88mAlUYPzfs+H`2uP0b8&YvKn2Ea=-9!^wv3q-T$>b>PkDk(`gyXo&IY=mj3N-qO-@XTZyQh?TPqCE$*SR)ZDDLU9C*&ZVj{SWf=hZUKhmiPz5(;gH;pjkZ5Q@QzWWP&>+O$0Je(m}eL#c4m7TlOx@03>i-`jLpN9G*_IaumiFp!QC8zFOtpEEsmsdnitFOc18VW!U)lfjT3VTqy#p21)prKOkt;g?oIeBWydIpsBkj5Y@Cch0Scs$eOuvJr>pieB1A{i4M9Tl<}%>JEyv*&l!^Doo<&xd)<RrIjSjB`*(^PA-=kthOH8S-<3XZ7V)W>vXszGhLFKX&JuHQK0@(Lkng%}g*f4=g8KBeJ6>#08|X3c0p!IU>K4W3W<_;^@@5cjJ1I$VG7O$HNaYmfE;~(L(sqY!`1n(k?5xQNff>r?Y<~)|OofISc4iwJ^sEYqz+GOL@=nN)8oPqekB2SXl-wR?8CP(6~Z12zNY}gN&SejZ9$>J^cTp1Kon&_j7Siz7UDJI{@FTn=wl{9x?hb{o)&b4LaH~jP-b{cxoi59vZdS69)C92C4=eBFu{?o=kM?k0z`KkiR>Sm5rTnNZ(HKk;Z?Rrw7pSu>bIgx|H;q9Wg*=8`1H?^V(lN`_|kTvJj(q*u7k}5jn2^0$IyOQ_*Tg<xwv{JN+}qb4R@1PsL1kEk4>#^s0ri3>cDV<gydx_(cQZ+6eh0E@Y3;RWaVimU=Og&1%bbrZ9}=!f;Tun`S4JI~=lwn_pKVM(kS%p7)Szl(85jL`(i^U@d9maBsH<1)*0agq=GNaK76VF3(QRdS)sefk&!$(=bif#}|QiKet29g1&W8ejRJOPh4nTOtT`2^@<~c3k(b{4JZP$WA(wDc#fPVHnJdYMc{|HwGY?WnhdDrg@2FH3s!`E+@$Ul`uymkxf^@I<wkAqLJ%8v1o>Jta`03ww(k$BLDi0<v{3|KKfXo{@}0@@gciO_R%cJ>U9dncYVtNT({8pVB&z_Pkdqq})g%wCOIcz#I$z8kO_D08#>+-YlX76oISTGborjZt%Be&raJLyE&EN#|vm|=F<F&mTWAx_4j)Xi{T>@V7IVvJ9b_WXq6YGaz<Ck>?3W>>%cxwY#BH{JvggnBF=tLFji#5tDlMD?igFAVg3(tx4wJ<3=Z@vVFg#f;`VDRl6zyy{UZ^dgEmU#Vg;!3(NI~h@GjOxM$R=pH0MwGYd_|Jl&6U(uFa>u40$klB#jUBrk*hBcpt)d{jMi3mnbUf()ugC%XrBswZ+Gf2zWIJ>8D<txWnN7*m6&4IteSV7(-#&r#v5OJ$0<r`#L2`UE&?;LVs4sL_E%+AGv4MMBPVqno#eA+n(v-=H#TwTluFD5R_8~u-P?|9@D%)pV^bWXxAY#QT7J$Zy8d65_y7x|YN&J2uxpng>!vhMhY7-s#VdL=YzQC_kOH(HFu9KZ6jJa3^cj%GIq#mWRJyEa8EHZA3klQQ!B^gtW_|nd(Pi1d>+CJ^~RnuH7JZ1iyTrI=%*<hBrl@dn2{nkhE(8k<gpCL<p-v@GFjbR%fAcrB~XkC~<2s8^nj(DVUo6VUjcQ)vU0^!DG9s=^?S>#n$3xvaKTYQllu2obU*sITq0Qe*^hSi{U(|tW3nYuD}*ZTo-HsoO9`XV0%7|>fg6KPs$<qS9=7jTQ<n}j{<THD+$fIs5imqR6DI*51hyeJ2a?F(Ko>~&II0o(!Di{48#BSV+uV7DnL^DGc;GZrs<y$*3I#n`P~dal`Eya@H1t(Es8X_s>)yt)DfyH^b(xTjpuTQ!YdnRjltMgA6f8`G&iHRTApD;lD`+?3=CL5kMd6kIL4dx=$e{5p;;zfp;)^EV<5t8=@uyhA(_tL~88K=fkJdk~Bc_3u+gU_ap_D?S20^svB8%CV?9z(}GeGChnwo{?P!&wPhAR5_*~MY}vjh2k67P<L<fhl$|zf3S#*s*G_32ehWU69DfPG;C;mxzk?Fn88~lb6JR~k99gEWQFxUB?WUOR@h(=dX^-q0_Wc^5Woj_<EUBPzZ%ThI53*p?l%e(x#ks{$H68ojq!hT0KgI`i#QeS(m{s|N!@G!I>p$(6#Q1$BevBYEUni&4y>0U*&}0r9hX4s_gP%X4{DrJ@vjIbmSMLz>Hj%kY7Iy;ZxJ|SQSdE%*yx1@)VmvD?fDn_#}h_5(UQgf+c5Avg$&YME%)IBpC04>V4@>)?kHNCE3FRw2g@cm6z?Hn7rL$LVrIUbU540Vkbjag?Fz|2Q8}v=nm1@B5>G?cPgm#=t~)4Uno2&%h!t<s#eYHa-4>lczOn+PG5LaUHf(obU_iPJfq!2_>s2z2s(QvUbzvTox(!7Y4Rn&@Y2%1#^JHA0?&!_ezI_%wn<;vyw`BtX_Az)m%KCYYJ%}F1g9nS%`5B8AOirb<IkotDyUnLo^q993a~o5M0Pd8~1@dI_g7FpOW>ivDCMzamuhJ1!?s{)TlVnfd!qmE08H}+!5IM^ci0EO99)I$PXn+nLf-Xue`dG0XmV7ahe!NKUn!J{DESi)0{#&39ley{=IKeVfP;1W!w0xM9vrDoJ9qcm0moOqkn9jyV6FPNM&Pca&dACur2g+Q4$&qsSm8WC}BS|*MtY>r3uKyd!Hr!%O?FcK*(QM3yMP?V&1${3iS~8{_N>^RZC&Djsf|?hsqRzEvB%xDFIBo>VW<w_)!8E`Tgn@Hz-^KGue^4Pix=aD??yTs61U$UZ)cW1Xvn`>m>CKtSk8h0%G=eX9Ger`b6tdR*qfOCn!S>cClHW#o{N)yuP5G?oDPj>8`EVzWZZ)D00HjK8^3bwchPFtvrx|e&>Q$iUqEs`5fiI5K%;cu#GOz9Wy|iNJ6oi)n2m74q3(Cfbm2g6$ah5+?45W&$Pb0dN%E-x^49jjAnb4`2AI;vgLpQtTppy4c1r(~jctUBbZU;EwD2fRoerbDVWGh6`hmNqvo<zG?#|WxBi^x?DA&X+Jlb`#6K}!5IqniwA!rM0sDrbRRrFBp@`3kDBnFh|eU<_fN!@H*T{D5T>FdbGv#EAR+`K@{`H6{}GG}ZC2&ER2tNC)PIS2sgXNr7e**$@#5WsTW9sa0{s(@<aMO7*8fvqYOW<%4oabo7w3L~ly1zm2V2$;wmNROk}<saX1BR+QBn>_bq9l~kZaU_=a{xRkS$I|v|mmI(JLc9+@|*C&bFX^PUFw}3^An6ZP=vbQ>h(I+!VYZst7%`k3slFxqF6gR4PVQW)*hiyY~Qd4}`rf>)8x*+K}<qq|&P7hAhZ5DHCw1L$kG*iw7iY>m+DU~oCRda*tw}KCc22~HG5#jx<1&kGyW|IKEAc@(zx2=uDLd}UqyVn|E<Z@RjgBQhoHOy+<Y!|3Kt9(|xA~40GA(UK!VmK=Xy|8ntV`XsW3t&wq=&pn=diew8?PB|acCSW#Ut+5EvdKno6CQG1F;k0|p@e7dXGld-Lle?Uv64`K5U$E=h0DzDbzwPi)SIdpS7W1>+xcecD6UDENRIORglgyy`X~*WUn=f|MtuXOU?Z4<r@<5)2~!A)uiq*h#0-jpm;PUm00jN7V5%1^dxnk=(7nfMyLc!ZWgl=W(C<hJ^m%2@w-t4j++&QRY|4J|AgPACOJIS-yC3088{bHISUn+YBB1{Sn}z{-T|e#qA$p-R%kn@69G}taBTw%S&jf+3rZLK&$|)Z57*q4ipK)(elS6BFD7bL&pJLPq{yO|qm7O%KteRfC0of^7ovF;<o3+CzgiodJ&dTlnDGR5lPNJ3}5UE2rJx*0lMw%&9-TORJI#}-|P>I~#>0Dp-#HpmLp&bL`3|8bSX409v_<|O`>57KMWQ{pz8oVJ}%@HBfD8yY1YH+1AcYu$epU@!oCh*)Qgslu(rNag8QDv4$5nJP!V6(s;fYE|Fw|cnYS7Q-;WcXlG_OOg<KVz!Neai#x;t57tU{0ALNZ4Y^=>#%NHRDkuwVn9EIQF1hoQM{5a$yRd(8VW9AZR!>x+o<RefRHmfE;zW*eXNW-w3SfPCE(>-g>Ws@E#u<=j=>*x`gEFN38s!i4q~sx!|{X1&V}KjQelAvfk0`*0wDBzX^FcWmIgYD(oW7#sb_PAwy44FQ9=NB=W)0|5@Y}&P}YqE9;%_uffn~oqQmO&4f#A1Ctirm)^-W=DXz$CsKg0zgIojTm2~tuNI!~&00g8wWoqNl+7KKtxjQmAKC3YX?n-O4g!V+fZ<rfSOK!2Ungu>X8mL(Is?FqpP8(iHo`Gw7-=3n-R4~gL#g@#re!>qJ?m<b`bz6ArM<AWTp$0=*me6<JADx6BuSdJA$j5KX@ouR$*x6ZY%6z4Cs1u^mkT*g1@6F)PPjOvvKbTz8hvv~YKk+3J>8Af@bq9oI-}Xjv~Dcxf=sEuZw%b=Kp0sV(?3BIqQ6mqf1+&C9}j928MRk{!P>LMsCBMjrM5=vGl=9Hn_#u#XjYRP6w+d~)H2epo$7^x0)`W<paC0y&UMUiyz@dF^YKqZH<6}TI{qQUU%TmGR^-?IpQcC&U=$!<0y4d^u^-4bjMHv)L_GT`d)~^UfqAw){2A(e<1F8+&>_Eiw(09_yJy+K(_lSRdz{-KoDI!{J#4Vx6iCj{?^IBT&0%w9)o=U|3I~Sfp5o*J43(=L)&7DiLug4(@Afk(Y%eqe$a>T17JLonk00TEBX624n`g|s0eAauVp|PLF3!B04dc`Hb#xQPBJ-(rVgRNl>(ymK8(|6QQKLa`SHl2U+f!_{F+9R1n4$^RqkSkt(*qf?1MIIv(dE+C(IRz~<lj49#@-U4iN;=Oyb--xM=>u`T!n4{;tnqdWcHXRliEd%`dIJ(oY?_<$n12K8om<!QS9T#E{|7R+c6Jpa;OsW$HZw-s@4k@Fw2UaeQ2wVs@I1l8qNjdo$xYF12nCX?zztpBE_UKA#<ekEm%V%9&Ndnk9x#GRz){#i$*P7hnSV9SD+AK-A2)sbYwt1>!xDVj81D;Cnb!DitNtPb+fp9;#=gC?^ax8s>HYsL?d}-iOJ{>p}CcLAb5r*VzPk9Va1Hkmm_4UYp+k+VTQ3@XDzVDPz?K7$lL&%%tywt`J5xrwLLS%^9xL2g(VX!WkQRcD0)~7LjXJ#EFAh3w_+NI%07;0xAqjF8<y|^Ru1&JISO@&{;!CA=wB+aU)~GZC^(vVIQe-lvOvmgmo_^Gxh8uZj6-3;W}mE&K@dZvvOuR#y8>U>O08A)YMpLfu-&q}IB@0%95L|cf+u#}orou4*!{)T)~wfbli+<z0=8bv1$|tqRXac=_IIgi{;(=VqXeg&TbueaSmLwwfbkJ53?WB<7_E&YMIAJHe>qz*#*?DEwXi@lkJop~W1|Mt_u^idUeQo!$fbVgB~U~u=+}~ma#l>ARP&bBBeQ~F6&mevI;zjTf$@>qRwA$Ft3*d3!T=fE=f^*ooE^H75ndj<tUn60cG!j`qbf!{C6{Sf>&NxLMPLkY7_6pS+)gS|%{jDhiN-|mMWA$OVr036pNKcMY$hRSSVvvG4*j#-F8OLjNi|hrDi>kr?`fc@k;ckrhWkmeQ=XhxT3qX4LrXUG$lQmY(HL#uCJNI)c<$zcT_luM_k5oYZ+^LiO)e;vSXgXqmS(%uc=VwKDpPp=M1~&=0C01Bt`Vsi94^I&BHx1z(xE6%s_s@f<$Vub?4A&2B6q>bI4Y0y`n|&C;)u?lqbdMPBL72+4yv_#4%P`KKV6#;ao%!n&YJ4dAhg%yuH9V4Xw)xyu{Z8KfQK%Mq7#$^pK1elyOXtB)hz<?%$6}bx+<cvVtLevo_G3D3Bh%l;Q!UXdi=nMa%KFURz{o}nSzZEy`&0G0*wZyRRyTze6*dvgE*BHyBNVR!776{Xxo=b+hng?CL#?&{(?k>8mKKG_L*rq-3H&=7jl6>0_2z{tS>q}0&ChK`$@Yy_J1j@gbQSs*jB<t_#ly&bdUy(burbVym)NTufp+sO%Vm|=8`qB9zhEIfyrN>H)6vEat$wCvMF%I7c^PJv>6tnCkj|ijA>*rBM`H@6b6{zUmm_3rCA#qK^n8jlGG(UKtiDSNXh9Tg$47Q^DI+`Pv8NZ8=x70N)BC&%CwQ)T)~MrpSuxyn=XO?zt078@B=PI-x6D8l|E>$AmWY!er^f7hs;1?4Ux}78DvXr&8OE%jAD5b?gquymCqKqZJ;gF`+3SsFtZ+}NA;e%X^ZxRk*wD#ivYH!e=jt?ghKj>&st3nfU=P>@CL#QC@~()zE#c`K3qCwRokudR-a-cc+IN<s20}1r%}&IR`>jYX2WXUZOTUeVJbZSs{O?!D?Ii(4a$^*d9RsM2B~ucGI`MT9vBKQr@8A*LgcOMq#_-$;J?P+=#!ZY0e2{!btKps@?w0<;u(}4xyg+!p5DdfxF>fljPlKvxn<Q>4-*xyK7rWrA%d}nSW5t4%|<o5^ixk4?v|_3(CPUYEWF$xrBW;{P<r{k;iOIJAxm^GCWpNvjS&<|MH(;>gn{#{CFjR$Vuo&~f9ST=ae@pZ+7PT@=w5JcQ~Ibb*~l^ZxlEn<xYFqjztO&xp%vCD$NirUw_il4v#^mt`-XEM3Q<|qv%;KBWII?ij}sPXg1FGNq%9Z$cFcSl8QNDN{*B~ps<N<k-%r&#caV+xrrChXksBJ0A*NqA^694_lkiLFhz++7{wv@|JA<}Tj$czrpnO@JFzM0c<FZz<o=4g}t!nb7)jr7W5207_+V&Ll-ENa9)J2d@)(AN9Xd&+ikUp#hB1ML2)qLGRId=g|$e%TW=*78b<R-8raAagq{SY>T!N9C{Q0Vv-yx=+D7xD`Gy5&264T@nfYRH$RlrgdSh$s9U%TsX%gg&PM)zM~9(}i%n9P(IFCKDO|;(%HL^=;gw%v8lte<dQax)fGqH($4y6{I%N(+ja|mXPLm`e-@ntdv+&rILW=tg<?b{39>F1G-+?R20QlUB(CLH2AB;-d^WPh<WHZnZ21o*0D*%??NRwj?w>3b&%h?KamFE%t^LH0AN5J=GibbFl;27gCeHu#Fi0L{4653c~i4fWINJ6b4fkN=B{kxy)=I7@9Ph)dANNbC<=Oag#b;)j5Vz4?8On--!6<@+}xhvn+M5^KfN9EM<&Lc!<%#GjtoJBWB4w?ci79$)xNU8e#zxXT{1@Rl5vVRUPs7ESb>xB#$RO{i1tn=a<Ut#R_*mlpCSd$St;cX9cQ^i?`kZ9cy9+Zk<arm@x>v$W%gAYEruUAv#N0O1kD#K%4U#>70pY!XbgQSMb=uP4{+Q%11Fq+OADdD>S%rTxIgh@!d^7Ei4)8*8Jd0`);f$|PGG4y;Q(ydN4PY(?Cdb+kvj0+O`z2jrY(`#q5Zg}0^QM#ZeJ@Qx33od*Of@v?UevN*~_2&bgzaBs?fmF+~u(7?fS`?6)IWg2(o~L^P3~lrY6W@l2?b|xi#ao8B~iXw{v^fVr*r>;<4{#)-9wMuIx*dKg-JAAKgr<f}13%6=)l(Z#FfrBE3-0{dSZWz>p3+)6jJBHbWx_DvUJ(#B^kVgnLVhexH=Bp)FOlor|j;e7uEy;9>H5YDxw7f^yh3Q>I+(0{WZLKkba|p6>F+08Xc^@zD1!Yo}j(dUVFCZ+a>eJV}A1*$k?tuCRZGTz;JDieWb?{whe`BLs{3JA9`8X%bw2pHd4b!4*PAgEPx$*e-}4ww1Qb0E{q#S$D}U*4-&!YNviZDZFD4H}bTNgb51y{x>Bgo{`+BM76j4c}=un6l1lM)wG*$2(+GiM-F?0-KeSA9N>*IhiRO_1EMCyK7+h@DXtrQCCUjmA?a+Iu{k745J?oR9zx$)B|JsbodMK4c|mXz#xL@xz7a^J0DBqo)N1KN69+suCX|><{pH7;Zj&0k(BaDi_v7)-J0IYJ=iKZv+!C1{0M&0cWs<M7K%tQQAh~(eEvD@|cR#wrm!B)R3{|SbiDUTklGrw|iVQYARqi4H2`mu5m65cmYKB$x;=ospdGi44o4w1!pz=HO6-DCz{eKVWR=++Ug}0Fb6|e{-xNdyUV_NfYPm=F1s<EVMYMeaPNMm*}2Rn4~lwfsc;9LG=j2<tg+O~ZzQ6qEG8>Q9yR11+?&V^e?@NY*Q+*4UF4r3W;h{_@UKt2_;K-u}47RU?YP{s1B?)7y_8R>jW=Is&Dx07_28>5xyGFuG47gHhPM>4tsT<Iw~Vw{tL6aZ)S<YU)^p5Nwvr<z!q&Y=t=gOO=@&O}h<Gh~UUg4Y2$-pc--ZqLWqR`3l3AQO1?ioV<u?nv1zo3C{k_LGJF!y=aKTE}pKiPne~V?PCW05?c9_8m9@pfMm##*v;_=5}pL03r>QAw8rG?r?O8w?kzdf8ZjW$9@wG$@B?P=qZQ7A{zPHCocK$Qui%l>9_3Qq4JWIHf<rMyO#!O;VqW7NGIZ;IC_JJN@$<1HDb6gl1Z;Z+^_}v6TPKUbsJ`YCy+iRYPm_}z1}N5JP0VpwfvKpGiM8X2O19LfP^hfnU0fyDdZTo*{Az_5)^B&HRt`%tVyYB%WwU*dW+`nh6~~=(zw0ffr7on#k=3(-G`D45E7o|yQZ;fX46Vz!l4Q`>ilnkJ#ptsiUoAB-0FyiGvx@Kf;C<6$0Nj2Y;pwyNMWQNVLlSnIgo2<?38u5{ag8^K_t?BnN4Bp!-~4D(1%k!wLA}K<5ZJ3^G2@@vPP$%#WAFK+C1ljaU&de#8KBabRo4n1Q}~|@9ED|2#_@N?(@fnBhRv~3<9|jl4<qC!@WT&>@QP4sX$K+(NYQYX}=XpSz|gIp1%JV*71sjv$R7u>u~k^elBxeGu5OwR@Mk58nzq4^F_;$gWqEEENV7epR=0xOB}ohE#E-RbBLRQb}(nUJR9v#6w~TMWARyh)sd7<o6r?<*ly5I<H21Hvu&UbFGt3tB^Bl%C_b**m@Vs2QkNCwzlT-mD0Z5e&3jsB;TWH%Q<U8uLq%=9h>QyiqfM|7mOlEivBSZvy5EP1Lg|$+D{(wa+y5+C+2y?MgBKKuS2NLVZGeTv$`R0PSjXn#_uRM#p!RHAd4u@M+jeCaMc%E=p{zvI>%hYH0#_9qEKmk|#AQLN_>)S0DQHd}#lpMzvnxvYGq09+W&j%7ufUT<S_peY89E~~^o9LU6J<0;%usL0%p-D5GgJ57Er0dWihID2Ko=-Hp0*V^o*Sxdz;h(bLL8fU5b8j35#=Z;cnlhjg9R-77NFij{70BYAbwVa7y1|d{__n^Quq8XJB#oFY`thAi;F)LQtw6+gzz?CyA5-4{1RTZ0G(a%`UHkYjo9boVkdjJ6sMH-wE48Xa{dQ)7dp+hB(9X1y()C318ePWiH-uT7xmp{3=Q4#X1=m&kgsbd!bud*+m1aOt&-*o!N#NH%#-_A>fs!Q-;ADeQzU|+L-0n!bH=QkOZ2CbMV$hnhX`&*BA{{XzR<pIZOc(qm*T}I7U=sOdWt;DHr`Qegn?@p`}mm1{|uy+`a0ZPhhWLEBkiK4G2!SfrELdOIpI?%NR|v!qh^sccZVe-U5Fa|;DYFPO2XnOZaMe}P6<=2F9~;qE#(yb5Fcr68;f%=-74%%8ElGf_5}500SpYrg8fHXS~TIUG44-PVH+i3-L3IOk>=Wkj$~spY?xVb!Pkez7oYHFEPMf$P%O&yM&RMTLPL=>&it_u;czgSFH0L|Egak(>+%e;3Q@Sk6X=d3mJEDWTs>J}T{r`Sm26sROp|?LG4S0sM4!|#!Be3nBVG+-w{Oj(MB}G|Tn}xFV4+$_m!X_y6idT>MD%clsgE3wB{J<!Evy1a+T~aV@$4J53FigQ5wgKDRGJ8$wgVYKXZ0^a-VzEhBRmY?$BtPh0OqjUNVZY2Wz>0s##OQoD=VyZkHr?^Mn(HIG8~!bQz}Op8RLRx98PlX72~uyd{>S#=L~x!N>SnAzgQ#+wff?h_k0r@4mMMwYf*5-Wmpymma}3URb(R!qOn{@q1-Gk&A`h%lwPLWx}s#5Cj&Rs`ck~LP-wb=$HIw3lsx4*zQkTMXT$lTBt~iY8adGb6x~#U&3&SaDyRv~AAB)&vns4jz@bonQeJ!&kIsCu+3}<<X=iOQFtMauvL8)@H~dH}VZnCC@9ZCb`$ZdDU@8?<ts2F%Do{^R4v63}_Uy^9U@MnLAL`+<Tn5k!aC(^;Ec7&wwP3`b#&<cDv@a~p8t2pI4%o2*bKK}d38VAU#xYT5unD+OWorsw!*m(vx#&=k)fS+^@PLy7>ONFs+JwU9q=A6a!^ZevfxoDiK+Ta4<v&T;Mxc%xOAoa;Ue2Fdzb}f>Xul+D{ql~}1bmsX3JR$mlvR@lLy|YYX0fOY=r;HZ4ba$+%sOUUUKPjd-^27vO+{W!!4})Fmn51Or2hBIj2m(Ex)ZJh@y|ekOIpTLLi%kFk>Qoaw^?oA;zyu<iuEw94P#3=p%=l~XiSG{dKb__*{<Y$sHUTRRN~E>MvSD4OZZ@Ax{PJwruEwO1n#FF8@}Mk&o7Y1nsP(B!0y_JMF(Ef82*#@7d6K67n%T38%KPsf%Wux4w45G94^j@{vOITKUQBJ*^=u>ocIs3K3H^3=0m;Lj<u-)6`gX<ADTd-ZeU8ajz!9TcoDD|5)kNtiaeg?s#M4Z1pD8fpw~_oBI=Pi!dYkrCfg>ucz5r5`0jSV7nne7OgjP&;lkJ>w<^LmMpKg37P(7fM8o}GVhMAfjBR<D+rKB|b=O@un*RsoOXN)Zh8VjatM@noNYkogQt%i5cOvG~9i5m12;p{_?n$nhRW}7aOLlG59VyAVRVR-#i2A}nnVL<<6@+(hG=Z2C8o|kYD#;vwMG2gsRXc!Ff)cpn@>f6PciKV~kPzK{nF-Q{-2(r)t}~>3WDxb}!j*pXwsPr_E3H%Un>!K5eRx6hwL_RlT3oN$Dfe5l%dYeiQ)*c33u{zKw8Pj^*oDF%fVuE)+Ql4xAH{!>WE3r+%?F3Ts!yc{dST><?uE3#9fQNd;7~#_@`We68!vvlaCv@0=THi?@mc=UMO(*lJSmcwf^(;9ubBhs{3x$h&rBn!1DI3Efk3*VmPfko>M*jaK-LnlPI_=#g)cK8AsYjpOSRvH)hND}=HHy6G-%sv|FJclmy^Kxbn6$W#y{>8thw*_9u3mzib@06oKq;?SfF<pUM`FD#CTO=H7P9~V-BLt`e!}6ZCRh5F=s<8Wj5D2YhAq7iKTqSS*n~h8#;i<w)%toB6l!sB4MVKYLV7u&9UQb6V9RDqW~$Bq~Px?8Rw-AV^5F#s{%VIT+Q8~W^&68t-iCrykFv+yEk$)s3S@DqKgHlGXzO<OYK+-tIT|QyPmO7WfnK!DskP<HqEh1Xvp}&AQ*8_rLDDjiBpp4=uSdicX1LF_e{THV*-lRYJr~jf_@D%2o^-=PTrvy0)rw=xH2qP-7fA2o5w^|1NV$2p406$=ZI>DI!UjK4#4eNc7#JgzRkM1gT8z>gV;#$OSF3?gTp~*<V-lsLz(@#uK6NBB>z8QY|aQSI;9lXvFri;fzKEcuu7S+1WJVjz4W2>U}%<c0tw@Ge}p;Q$&aX~u#&lE0k-0nD2TAh4GQ|cWK1${Gg1@PROKSjO(XABb7JO|V1&^!B&@uQ-V~<%`MYJuYS0e6$)hMUP*hLZ&o*ozxA;R#T-$B#Z|p<Va%VrHvoKyo-o4`(lP;aMW+ZA6c_)W}M)hS}*+zy7G?9Za+I5iI8jyiMDL1kJI-_{ZoNX5bHM=wYr2I$(9}3m*#I3*c%Av8g>duMH+TOv5|BXF4I3AQ@xvBs4im*sGX2|8_*g{0etPz{18`wXD?Cs2;b~3Ha({<^>P}qX(%JgG)_yI+u=tGp#-KqAYh@N<}1a8xq<z>4-YPU(8xz0b6d`89xyM;RRKu2W<%ZN<-zD)EhQbc0q-E3%Xbm8K<$+`vi1n4+bT2^FZEX$}0-&VetD~2GPNJRIF2Cgo$`~hx*RZ{kE@-6NxbzQb5m#mrwrvZ1muFfRjY0QkbLg*H>rCqw2xdc+4ksVU7T#%w}fF*X3`-lv?#4XGF&;6a=43}@Ycq6L*+wKx#Om96)B_PND5pak?>5But#CG+1-aGy>3z9_FW!W`QYW0xauVc^V9B&zVBv>$;UIZ3EaVKrSeP-r4>7?Dw0>Z0oL7$JbitWG>QxdD|M^~i!Q7MtVC;8pLkO_b0Ai3g!_b3l^P_`-+OUEKAxMZXteHvuv)iQ-KM*dufj-3EcvP#NkR!Map8pV9O&i3662Klx<=jEGvcMps^B)mhH8lY7tu*Y|DH%D>M@r#M69n>cOyBsfaWoUxY&LR(pf+`Uzrg3XJBt`1f#GWlLiK?c;w2I->|L?eL)Axfgt+Wl{Teweq5QqmK!RCLr)D9G^I>E349nk5GfHJS$Mdy>O8i9enA&kT=U_JPSx_O0^4|yDULCKMZj8I5OKDbF@+CYW@+U8lZCfCfsirv^+{?xjhD+4{!Ol9ohxzeF0xdWWzdhP4RPS?^^1&=j{#`Ta!#6s4!R`T6@?;zeWhBAuABB4q0S;B9C=1e1em^(26v9YZrThw;SiqH+(oCL%E)m!~k0>qp`8E`nRvS0JPs+7;ebL!f(I&ElHyyrilYhZk<;5{oVU<v1G(C$pL9|34Gf{kn$-gz8<vXmD39Y%Sl$LaK(@b4Ffj!N{p^EV1hZDDHd=?1u`f$de|QzE3+ggo-hl-EmB^WrQEV(z%z>dvF3?bN5ZKvV6{Plu$rD?M;2N2ne<B{>%B#xbYX{HP1oY2kBn;xP2nW`7vngIiJl!g$tAtceC#=$e9WA3u5+3_QPS>7+y!?WP_i`hd4Z@c=@X7yvBKQ}$=Af9N(1-xnlIjKaUni!0XvEnonreT%>`t-*RI*)z7VbaiN-!6;EUHC|o0*qqklZk;S~ikk^mjQ|#7#8gsOU9IP%=~I#YbqoLs%I(&`QS}43#WT@j&I0?$Pl^w*!ruJ{yTU#{<P1Q|Z18U#M0G!@**7%eDL>8vH}a(`fnCU;ec&gvStsAvSpkS&qT(#uM=OYNvf-0?X$ryZeW~ckz<YBa&-`CU%Vb@69KYbcJs?kqtIUgZoQ?heH{}&3aY<K_96Ii=iWXK=c{AYj5Fy2SDIIK0JA_UeR264bAXpwHjb$cdTfgT?M3_1FfTD0`*cpQ@l^i(SY2qyJB!qmB9hC|M$&t9^gQuGUYI>RtV+y0>{G34tti!Q>lz^u`<SNaz`nKS124I(hcgS44iGN9_aOVB?T2Tqq89(INb%t!UK^Lr@I(Z<&5N3VpTu~1?MOCsNu}<`eB$Os!{Z>?F`ll1FP-zuR%Zs903<r>a#{cr=1&zg+X@plrAxunbc@j6&Um^mRh7Mv*N1gPZzR72jDyPeM(~J5hyOAZ~Hi^f?qv6Ix{-ZlkC0<^LpCST(nS3oPMVJ(qY6lm>Ps!bm9HNRIaN8jCtJYTDq@R886#qQp)Hof^)jmUwgPp-u1B-yUhd6wDr@yit*^WC_AeQYt6|=6NB_>Wgs|ycD2jlQm$bD?GDB6m#f>2MZtJg9h?#Ky92cDJ2lrQ~)Zrbt*#^tQrmx)tZ+~Ri9+M-4xk`_H^3gRc-ofkwy<}v+pCT;6b(*D6_H%LpG%*!i0Mml|BHZf@-z1jvR#X_)pcB0o<K9DyBjB)RNV|iU3+sWN2lz+=!*i6Eq#;*n{t0>M+Y%{s8$%Mo8^fju|2vYHu0okZ>9(pS^K&u9}FwF#_)u`!<NY6u8J`S$*(Il{(YdP3r4=vb`Iu4_y{Y)C9ZV{G&XJKCwhiF+G$Ygc1wUnV-`&K62R$y;?#NbBiPR*$nuPTaD8V%3N+@LhR!FHKXxo4(&n75o|B8t<y+7}RDqS4u!Yn(f>N8!(p8hxK~cI(9Y?)AOLL!&zOZ=?<f{ErY5!Fd&;9Kaa|aQ8X&7?L8E7PxAUC$q}Iif|Mx99^ZRX1!Chv_q*bl6#^{IX`gi@Vq-=0>QR<{!piqyN8z#41NMzD);*F3oaFVGvEsQebZATm;@rALJ{dtOs}$tZ6ZOs0%_82YC=5@5cL5xVf8I&9CkJ^)S$4G`t8Xx=UB<AM1GA;pu21Op4a4xDRENpK5dJ&k`)NHSpCXL0&)9=M_$|LXbD$O6Y^D4bdqoRgzP_}YJHU1A;CJ5(QqP$Lk3{#1k!I<542kNM?JM%7J$nBD96uE;fW7c6EXFMK19K#OYv#-V)$mNRQ=BjOo*r!U|Jwqkb{|Io$e|Cy_3lKd=h8WdNE@Qa0N5adfS~>^|euL599qp7ivu!c`#2Y@#%vX5b&3RYaY?V4S{`V>Mn#!&bEF>M`5NU7GJ=pwx_47fFA^_1_>pI)XH=)FR*4!CI25E$6sSj1e4Fp)iZIOTwg%brJ;%|u{K8Z^bp|gUuvgfti`dEWVaVwTUB~C;3H`)GedL5=P>1W9}U_=3?_SA<`X`t5ZxUmK~N|>r7q<|z-~NA!a1#~i(CcQ)2z-<&oA(-(8wYS!^^;16~7p~b03c8lhLeIzVN_fX#cLTSAtT+NzH%}->KA)!a4hv^U~O>S>1=}?URRO*U_EM)Bu~!p7b=3u?m+*TrhPd8Ul}BA*IvwGm=HJEVo){HG~710tB-s75JzoaWM^FH}SZnB}wZRHQ09*ADYP>7if?!UQG;i-B_j+1KV;nq{!$itoy@w$1K5}U92uL_)C@EM5WKKHB@NC)t0t(=OB-p450;aoIGs}VhdKbT%fh<5QU$ujz1p5FM)+HHWkT2T`3l+PM)4R!L>`xmhF)dMzNfsRwh+6_bfqw?#7EJWV8W`GG9UsETK0~e7s@;7OWdXZWIhwtUg_V)jE8A??go`9}Fx*$I-9P%cD^Kr5!MqbWRX8tI<X(uY+LzQHXGz5h)*O#?1jkzB{m?A_Cgc<j5P!lIiN{hnNy1c-OS;fbN1o33U6U_xaK%r77qFWc5R{*Z5VJ)QK2Idd!JTji>>xiU|$vV{=eS+m$`On?*kzi3sR@tCS~zX^8yFx)Wr+g^IP1nhSDa9o#rGh03Trw^-D_^C|-on5l@_`1JcaFbUr2nxqS?W|U>+o*C+|pNH7u0N+3=B=p%)#1knACj#QdLEsl&gk)tV98%3`iQreC<X_N0vpKArHY?*4)T4Rwf^!o=a;~>&1Vv;ob2Q})nGbLA5T9b{I$Gg&@qm)#%?8a46)F9nRm$z@yWrAjm1FQs9pL5`@E4#phXDg|O@KbbE8-mp6zyx+F1wR67>DI5ZzqD=z=zrnCB>p7Ubsm=wut_MMSpTl?9j25&W4|yEFgKtr?1oO1&8?;D5C)~0>ZYytox<y-G{29+ae1?DFEk!`!}q%FLGVaV|Ku+uQfXj^QK3p&gsE5fH(9&4g=E~LldU#I!?94Eu4g>h-@^9^~%gXpvhls2mvlLmLc{q#-25@_eU!T?*hQFS}!B=Rnz6w<eiJW>GIGDqc*K^w*Mfa#F_aS$e7l@qI<i$oFF#sUNl-oBeGD~H%?cpsQ;3o&EXHMw{xHGbo=044g0L0|4_iQ{}OnEx?yG-`c?NxXBTTVZ@RyKkUOZ!MrI~c!o9wd2BLLCQL)PwIN^Mz%>9a4lr~(pDx9V&n`9=8ae^KLNfJeg7t4X`Ye>rVugUS287O*V)<MwBd5y0j*-%#G6GBF@rM0&3<RM^Lb5kp2y9FE{XT9(A@@%-5aKWsZrYU_M@liirWXsDtRNA0i**%SYb0sqG`6LYaOGQu+nA8wFrdQF|d+e3kiZ~6<>yJ7iqy@7T-#7I0dbF~nB_whe9gc&JmKykyClmuYZ`*(bXxV0!TSPW-z>W{T9N%Uboen}u0UZ0qwMnl4L9oP~R?IoO(aLxHwQYU*f86Rm-A=s2UOLtCfdgXg|7yca;pm!ePUtilFijospB*qcp)Hwz4mJ{YzOo|!h8I`J8Dbn`5ZF@vQl78#4F8tY%&}6@z;^0}8QZZnpq;g}@EYQ_wQDEA0D7A-E=fFd6b@8qYKHzfkC$YKra&*hPZ&r*qzXVqF4`d#f<U|}07TUqYuzom0;28Yr#0Y9ohN|r%{GWbcrwSymyr@EX;=SfDj}Q_Hqkg2A=I`lcCJ&LPaacUfQohpX-dV-p-DKzy-(^)(4FFBzQnMgQkTEKdrEynXAB7MS#?L@0j^tD@#U>}0nY3HgQ;B3C!kdNsBBQ0U6ir_?XK<wtSA0pF#$0*zwk5gS{enwXO+V6r7RTK3g=noc-vY6%}r#`muIV@6u6q>xYi2@$lm9Ru;L_e2ih^sGX?T@MXkG{g?G4@{%)^2bV0YviK9v6NA@(IXat@~a|;TuTiUEZ%dTaxWuBJfmIb^M9aFkgdaGK{#MYEx2VJ92oTs3P%>-^ztl~WwBrkJ|m#h~Fp(u_4a~34TRr-1K8sx#W;OP234c+trVAI9>tj|wfiY;n-8enJIs<Q&DX2~u`RcPJMrLzXtx<j*mxiS3WWB486$vHKK$OZU-i*(ZLTJqJwP{v6}t)3%n0VIpfq1P<(HT*qaL}VTr9I1p}>eqzu`w{MjIo?0L<L7l@>?@T0<1ag9Ptmr`9ga+B8WLih8n=Nm4%P$LWBzx5ko8@%dfHivrC8NnpU=Qy4+1YUZt>-`#*(YE^|7$X4O|kxglnd5g*%seIP{hdh8?rKPS_&uStRI~BFjo{A-7$qrcnyM&w;?8U*vB@vo~Qp9d-*a{t^TdV`JSQVl=50eA$d&Z6+M&Jsna4P<uU>ouvmI|3BY#_u-<}p*WMjm#&`xScq(kDcFh%bh}#Fw=_qc6o~~fev1SjJRwFvz4`zzWnEc{Q1m<Un}kMtHOVO7Nh%1Z>c%MSjioC<@t1v!F*5OJ2Q<l%PH|wYfl+bXEW^gl<2WJ)TgdcyW)mt~=UYlZRgQAMQsqsC>_s9&*#}tJP*TlN_U>1<)s~bru)S%as_LaG9uW5ENCwTJRA~kZmwMq@=op@?Bn2aBNY;uxQ*N#{NPi-Zx32Lbhz+EfiL1jVDhZ6-$oP#l=(rb#P2e_w2VIipc^A2{B1Y{baa_xm=OeAK9*{9*1z-|XAbv5fkd|4D8HQX)BYM8#6OkG)gif%*cei|xl}`B*hGe}Bfpt|gs2V0<;~-iXqG785P+<d_WWtr02ZXc^kImXW?LzcMBS1riLlSs?smvWr^da<B^@1f`h$jokpW<I`Fw3RHO&w>p&82SA{l;<|h+--tWi?_0jJ(m}0f_TuGrIz8$3B_xSC6mdpCLZ>G$NthRL7Aq<nTP+E{rNd0Go_*(3%DPnQjx~taCkEWBP^#^ScjLur!Mm=sWHnm!MDs+&5{_Nu9h-B%Z^?EznRLlMFc$WW1SxyY=VlRZomf{?15ULCXa@6VVu7IeY;?*JJ9>4E-A04r*Qo2BJt@U;^M3|JyfFS@IdSA?l9$0h9-Y3+nSB-{92VO`UXcAD?#Xf`QnZBJj%9DD9Mm0|l^vLH;Ncgyi^o7h?>acH(shqz~F0lh1mio*k*lFanW|ouYNVM!wQn8n}woNpBU~_e@>S*%?zZ?oOZ2i&d#ZKgvbTr({4Gkh6@YK`!FfK$BIu&;3N@fTIFQiOJxtGJw!B<wp>Ac8zYXImNqHe=Yj~eN_yO_(Q7J_P-L?GAp5Cr{lIDU%U=-y;488K{Qt7l+WK!x!{9^*~Z_I3MiA~jH?F2*c1^q&>kEi%xCeW>yIZ83PoNd22s1cRmyDYt-j_X2SMd~0CH*;j-d=UcPRg-IWM~s3eH$KtWWD+Q*yL&kMyei)v6~&03A{R@nKVxSt<PD5h`ea6$f8fLGt=Fy$qHA-3G}khctX3N@MN;Ybk4J)3s0`h^)5DCS)!7dsuHU(XtWO?_<>ps$b_QQ)<^SM!N6-J2K~2D8PMB!mJtX;c$^a5p#C4nKxOA*X&Z)gM<Y1BiiU$fgAWt?VM$<5{QR$IP<iDa6(R#egkZNZ&y7HFG*^pspv!s<`qGYuEH1Oc4va!ns1U4oh^K#Jkn_^zLUp~7FpS@Iw>wmr5(|S`LIvpm2QvE+K56BXX+!=+SjgaP~}Oi7SsLvPebxnetM$)jcxcs0rxpUT2_(qO(GP!yPJ#9O>lT9FM(*Y)QKyXhlDZN!#-ZsO$;?@CiLZLLDC_y&iE~|eMT?H$3Y4g%;1iB#_;nq%f_J+b-REemQ(c(#fp<^f=t5rw3v2P?F$Z#L8E7?S<Eg?h82t2D`tVbYw30J#RATwb+GsZEGXP5JHyZ3qwRDHENJ(jz?+y)CVnjYs7abwrrDg02^pWsG{9u&zOy*sGN9XdpIY3DMTvEbl%pBO+MTLhTW(@^wRQSZ?pGW}sE%%OB;)GtSM#AWfz`<5F&+gZ=U6Sr+QSI%TuSz>7t{ZSUrIn_YN*NAe9%zY5NU%GmXc%TBxV5MIT#4q3s%8PL3t))GvRPT7oxt+1a#&U0ApXpT*(H~uleCQ_oa6CW5DkHaSRGGLANY4KR+(ic~YvOSzDFaOwyf(b6{#fjn;-Br7oOw@|F^M-AuXdjL2!ru0|Z#9yUTCl2cwQ0@kBYc)U&R28W3tv{OkmBTHKNHP@$%5yW&_i+0%GxBy?>k*H2<{v;BnNWuz??1~znoHwAW&}65i`@LwGxVlqa!kPzb63&orznnTcl&yj;q+PAFosT@BuKwt`C%PwWpyTBe^+nIHW25^G?n-&0KU@;dc*aX+Ao4~M@6P70r%{N*kL++F|Nars|NDW5iJaeTZOr@=M?(bT>N%=*g97Y19-?qGYV=pj*vKA1;CIV`{(>=T^JEBnC^s<bxD42K-c^e+)G=3hh+L4_g_C%2O&uJy>3?e#8H2V$u8%NVO;t-Xji$G<wN~&ToG_BKi9#8>e7)Z3ffb_XrioPwMwsyYz1+Y0IR12$O9s;|`;zj}d*WT0*2q9hmfJ;XH%QJ+S7@mn&pOr#|0HG~K4jIYgUIm}vhL*iD&l1nfpJ=~mjAsQVj^Tq<1`&BerXXaG0)51nzjG#0NGu6RJAXt+w3nB%72?exk4M1QsOl)F5VCTsQHVh9%7J~L8?=iBzrm;2nPzfngGxTt<(@+E%<;5er<2jWDPef&^LQ60AoIPRQ1CIFI;rVXiDUUu7l39UJ1h_*pK3Pchgm0dzkP;1R4FU2JrLVbMVxWmmGD^F^V>mx&ora{2Cg++l`3A0u#GKdj{;h1TtEwUH|i9OG~Px<d~wtXA3A_$5EXwn((_fLc+0_h^*L@KZP6Q!RHWuh$s}QFvonK_R=)`AiwGpWQWZZy-!!%3)1<%Cw7umz|6n!2f#@VY)oR^b5tFiQW`Lob?%o!jx^CJ#nKB`;GtL{W=_dEqtJ0QHV9VJ5qG_u(u>hrOgW^zMG#sX2zf`&Y=#=OxQ|YZlEFZM01WH~i(J^=GzM$~C-`Jl2-hmiaA@+&lE{Cedx$3=$#<{&A$%vBw1sfh7-6M%IBS!&!Z&EI807KlJC`%kW!ESi{!cai$p-G=G=1Q$p<vK`eSJWFH8Ea4l&r=TTBq4?<pq&aWGjZK`1ODQdXD^V--VqeEO47cE!(N-<g9of7Q2VU!r*+S$BKWX8AbrKNXC&E#svp9Yn_Rvxm7WY5mH#Nkzj$%URAqAJ^{Jp3AHkUlHOip4|yAD6!gv~g|wLSj`5)iwClSN4!y^X(78zX!KBkkTh!s;E@8w`c;ZlsXJ3d&n~gP9;_!)-(&}_xaBO}lDPDrn+HIH(-zq3%OUk%_DGI-ho9?mK#=bMObckdwAbpFQVILK_WD8KipNi^ZPp?k-%UNzf&8mZkLZFttk;z}eCX#t6S!s*~rCIW7@(gx`E=aKdMA()n@cx@VshDlJpGA+yb7akBEdaSsGA7Atv508H`0@~r)%OH^a4tjVw<r_Lbjan3Coq?wiL%<cbC4Q5q8=85?9>4W2@L=Y{X1~ih+M9ZfKL!r7a(MbK?*>V6qWhpv}6VQ`ju&{-#GsQEOG?eUUfc3&`gS`4FK@b)o?U1gklJ8aLPtPV_@H~FaFz4egOR&#4Ac>BoNQ`jqz_|{M)t&?z)5T?%uRhQcIGE2%lQ28RY6$>dmzSxdS8w)BhuU@9$`Fhwt*?Hg$*br~iD8Jtt+BE}bRySTs_)cZATve~~GaFm_~?(Ep##_;Dwl6uuW*KEHqa`Xft!_LURLcmEk>J3np7)Su_;3Y~D9Hf=W_eG|5e?vML>`=yj~Tgt~F`%q5#UcU&XPYoxe`uunIFGhcTNyqITG_1on6g^B3^5=2(zkcpP>eF@Y`VmP?(C5(Uo9~Z48p$YO{P&#SY*{@PtJbZRv=J2q#E~}AHqtiYKpKd~#wSxR&TH!<G@=&~B?;pRr)}1{sIP{YoNM(1qyzdq$5BqE>*WPmd^${AVQ<T1u4a8UC^mMNfq;BIAQ06mPlJo9Ae2?3g!8#2Y3^M1=*wGc2>)QONv%Q2M8cRqINd}7le`^+E(!z!T~zb<r2Z|{Xudji)z$7=vZ?BsZi23-ci!BmPgPH{Y7JJF&}!Stjt)xPGMlM3+ULD4)i!yYlWG&Q_A$judi|JG6Oc#cnM|oyB>vcwYp-}^RK}HoK)ej2?nXa}1)an)>Sr_ttVUe1A?6VT2oP4M`ET?r6jDK~RY5RQey`e2bdt50Jy_N^%k5-jz>cuKB^}n<b(518-9%!{CESo0)ug(VrnjBd+N~AMXD!9&yQX}HK>Jmr>`GL$H#QjLUZ>{d*Af3N@m00n7Uqo5`{Yq2Kp&EOfFcgcvm8?e;%fVsCUz>e<hnE&ZK9@$XS&8ZRLd%hYFUf8<+mXV7W$9aW{btgk|hY;Hj8ReKeqdWB{5eJSC2=t8r3TGsXj4gGMPDLGEQAn#j=trwG|s%+g^4lmkV#`60H@nt9Y}|dAr`!Nn<9Jh=#FnOfVgitCwqUmN$-CkdO^^fK(wAN+_f1U|FDQJyn!WN))NOo0RC2R>hxKP&8M&IwY#Oq<uaemypY)hPZ?-(dBYsE=fK@*DmO~TC1EyNNet@!D(NwoI-8x0}-{0BP4mCR#qE1qtaB@<$5z$r!w|f)I1_WnqF3oY8_m?ngs}h&ZQ3tB5t8y5Kl;J+rdR{qk<{}*$T3(fj}El^?ZDAmO0~=Li1}~))=i>%CNa92A9y~!Z;Gyt`ljJYD>Cpss^8{wsqLRvFpXbns2mmA!_aQv)Rur@d@L}WMl3pp>YC|B;C$QI9N}6`o#TRHDT3!?B7XA^T-nKYS(=_r@BE%C$TaK6UqsV_%#cU+kPKidnI9ySZyr%v1DqMG|8T^BR_@{hq2wnGd81h**`U(d^td#?EZ$po3v^3H=NL^C~Cm-W-SuCp?p;ZW_JR(+jk>;D!t`*e7N!X`;X1U?&SAhNk5STuyhHmWklZo+uBbf_<y3S3GIgVvmXQqU+;fc9|mU&N$A_~^}oxdRIXPG-`{eq8!93RA`H=ms6!M*93tCqKl(!N&}^irNHrPZ(w#5gHM7@}VODl)25CMvtr=#si@{__7|g{QW5z5jhK=ARRM3E9gXY-BvlUbg7A`=Tcqkt}sGz8rn1CR$A1I!juVYQ9zyo2`B*xTVOPHtkMB^Up*-mn|v9)P2WKVIDC<*312cN41LN}4LZESv&?jUvdk8Yw~!}`u6q;naL0lRupq9QijQ8CU)K_oUIMYL)|iYSX@qbC~<gTY0eY(S}QR2FG9L=6$5RuWYiZStq*<a9Met-zQ<B0^V6>QqeVV91MFd*X>Qxs#YQS=9t3`<{F$?Oko55XZGrtPc#xG+k_0Nr}RUU17lH6IG{{!L7QaFrHIw>Qs&0R5)yEhPSJIc^X`X0<v=%Oa`SABQ3wRpVMt;deb|~it5J$w;`&T4;Q((kRc-@gIT7Ipv$nt$hL<^hdn#KYfs-!x8LCp{_KqpQfJULpij?H|3R`S&d1Nu)}v)$h15;&QAhnlM>cB2rc(SbO`KzJ0iq+Ro$6sji{Vn6?9eGI6pH@j+n3VOHy_KUk?C_!-TTFc)J+Mai_dvKj?mG`@7p7k?;g;fI>%AN`0Q?oBi2OE*_$Qve1`CyM)`94Ursu^r!R$6^7~H<{!e$x_+*UTl)^#<Aqo8{gx+%_l^r8P$Wi+5lQ8o0KPiEM!a+ucyYPT7_6Wgv3@a#IjXsVNu{alDTx`1f@By<wtBCs-Y3gyd`%4;`X83BI1rRo(Ar!KdD(P&ibQoN8TyT()v5TR?a0vwpnh6sd4hz*<K~!qhuvCZu0^&iY0(t;aBU(g;t))^HN!Pj=sX=yXzQimU&MUJT2oyY^PC`=*8Zf|UQ##E>R};={r;>V%AkR%yWAuK0sXTw)55mbIf7ShT5bk?D=iACVf_wQHb}E$Ll%0nB96wq*!uJim$EZgbdibiJ5W@GUbJwq8D4~wiZ6p$T3!8A^!8l`lcIFqkBiGwAB%eNywIOuxr?<cJ*rA4SpPVzwhV*00_UCZQ?dP-^J`bm3Qn}FSe2xoW<k<evqrX$`hcian@5SagrFW;P^ZuJWw;w-0jx1x8kOu3ZBhDjiLm{k%UbD;gr~lk_u!Y<7Ifp!#AIlF3HG5ys?p=l45p48o;Vkb$Nhg9R!iFfS$RNRCBC;UTFfnV>nK#@u3TQ+R5172S1_Es&wz<$mu&Iw#!gOkIQfSyjGE6jg1SX9#LGcxIN>nsY_)GY!@cGhBJX3`UShLWQ505)m11+|?E{q19tkHEAZEA}=D$?a5I1fwr`oF8T`mq=e1{WY0MV;fTqEoHIGW`Fj@stuzhtV9+K_Yq(J%Bx601<Ek3fRa7ye}vTL_Ssn=7zJuM~|*qYPDe4)U!LCIYk!2h}FObA`JlV8MMZ8YE_Gs6j3#3z}y-XLqPp#*lvZWZP@fhM|8&LHYR7*61TxxhF0;|wVK8RuDCz}!^DRGGz~f$ehiL5p@Iq(REUV!NQMa@)TXM2<iSX2E|_&HQJ+il`B0wAbJa<Qk3?;7Y(#ukl8_#HgRtLYNt^xWiyFRnW^ZjDeJj0!^r%tV9^8grNfl6j`XtbH=N6yR*qWRjt7mEAz|y71Nt<cKO+qQb`LShfS&L7`ZjKovKqPhDIcntqsg<#g6p8XGr`iM}&BowjcVEwL9Bm`wKgy^vAB#epXpsUKplxXPgJog?0cae-vX>8(XfqnB3LX`Xs{^wg6%EmLXjCGIDjo}pKnOlE83@4!PR7E~EIl$G56Fsq!GKsAm&`R`!UPK{oDY?c%4K2r&>R<FGL;SqF4hH3rUC^Nbdb<2yMm4N=~&eJH5*SsgbxP^5kTnh@ZfNGFqWnHd|)(uG!Vd2(MVungXO}!b;)2T8Vw5>8VwGO*TIS4I&*eZIFRF`(V=vM0guI#q43%5Kf%LX7z*$`Y{2j!BVmCumPb24Je<s?a#a>)f<gy#u{aebT%3=_`|y#exL7<enT>@B71FKDRRO~V2oXhvhYANMK5ojE4km;0>EM8@%LSJXkWGftVP!5A3)aQCEDL7pfw^QhG&mm)3x&$YazT`t4Tg}z@~B)e9~{fZqN4(Y$?(8XAb>WmT~?H1ali{G?>)CvK%6TomrW#c5ePi64m!XT6jAFi5m8V`5xe(@SV)IiaqQg3K=*5Q2K?J)De_k_x&v4D!vP4-T@Lw<fcxBjak(*u@fg2v<UekFEqlHQ?+0XegK%>6PI0Q4g(xA{hvJTs!Jx+MOvT?mxbpyV%IDtS^7S&mm2kaj?6>jT{Y5$}%CYx9&iyB`P;?{J9X0LFQ})v68}XHs0`nstW8CSiNxYt4X*0q?*QHa+$3r2k6U#QGo~2InovI%y8Z9!}vEPf+xeN_P^!d`u`q`QbL>6GcdoJH+dq4Q#{I^iT$zY68?pCyHr|#b&0ogDzfjMJM%qX9~%tk}K<qK8@rh_#Ljj36{esU8fwMUXBbghO(7+FI4`0<p_{U&_y&F3yD!|u7guv^uYx~QBCjsq<Y8-YYfM^S4aP@T}&?V{UE*raNxRjV|+;b<}(DU*4OMa#P$9ann`_qivlI5pmX7Ffu=HWF;F5OtGn(8+DmMp~q`6ag`~)v$zQSTrAw38o1SSmTF~LSYn2w>N|IxsMON{`Mqw|Bq$dl_T<??_bZI-!Lo^iMX9zQ?ELaTGtRY#9~%X?_Bc4c2812@1nO<L2TlaMQ_%csC^Oo6q{OqP67h8re<`LPwNWgk(|U;u^WKUxO<Zpy6VBaVYGaf!8GZj))u#SKQR6(YQJJF&X!=aHc72TsF)gESJG~++IzPhq-30`@~W-laH2;^t3C`aDhtqOJ&q^m(%FjLsck#wm;FBJUmu%%Z6~t}y66r@_mj6>yV>?5?H1v_xlwwwW<zj3ep1e6hEgt!?;VG=Z5Jn+?r=6mGRW*x<H7b{#z^-8Q}6`Ks<Iv=w>xyQUw1!t?*|Y%Y;ZZ8<y4@p9xk{b!fYbjKzwLYZ1-rZ(KLq}FN=awA7vZ6h&r{S)>+w|PJ`ZITX$=fDE85na$&qetu2Hae^NdU+a#rY$V9ebkSJJG8HQSSG3<q=aX6u6k=m@v>OyZ#nrtes#>R39551j}N^N^Mwf3z^t+HSZQfh9XsHN>8<*rfd)&a)0nD}vgQ<FAJXT~B?D~V&_b4;QZWWtfQR+5RT7EqqRC^s6Jsa8wMOb{e((7;#}*j?4Cdg{cpEaSrX8k{r>4?he?stjefNkt-gHghdiC(GF?iBg&<Ypv=z4kr?Ej-!b_adqM-4u|8~<)lffCSN5I?}L-&8_8@pHLI#&Ng7GAiIx7SAepBU#iWUCh^Q6|r47wuCmlj0UWqA#;n+)>sw-r#_Mt?qDzpqz?&@M3Gpb#w4KcU*RgyN+)Q~3P601lIQocwY8W}Q^L@_8)8R;mllhhHgV{1%RrY>t5yR}(Z<G9Oqu(p^C2J`%;^R;|_3M0=+z2!$rA*Ao~XVdjCqm16|@WnYFY)WIZ$L@*95&la!Z!8=Q<oAeTB0~9~Dc<*!`1kWQoOpf;7-4)6UgGH|0=KeK!pH40TWMsLk}lk)y3J;4DATNZxp3|yb0M*pF-qyO>GTe%EMx!<IDpmZKMH@kmUC*5;E*Bujq^<zA4bW6eNUrHf0Jc&F1z2O9-}kv*e+po{Jd(|obNXZvMHz(*!VRQ0RR91lTZK{ASM$D#NlW-oMus&=?COtNRtZ?Mf6ZDBu^n7#6plTP()+^2mlO_0AQB<;{e}Isgy3Y$6m%ut#i^}*Ds%sO>**{hJs3OFKTOJMxOHiO@DsCc}e)sub3I+JzF5i(RLj2)(H+^L&YRf7cbl6vEMHN!w(K&qf#Ar&K2kLra#m#!mDwkM6*<#e49JF1GQJ_8a{1{?X*yKOpMP@{LkRY6&(h5fFmRP5!6J<r#sjM@VpCNm&;2aMs48Rsplqz9tARQ18c0Ds4JYOBKvC#qkR9@f`Nn9zFLH`U)Ch9BL{1fZhH&O2Vz*p8URxWAx#t`1K0_}+Ug4J?)z!eU<hHTfkBj9Lbbv41E8|^cf=tVb2u9Bj?pevxh1VkwKTZiI~XnXJ&O2utC&qdv|N!jPO?Ok^ZJ%zhcfQHI!Hwj5vqvosHxZ~5E-<QD<8=SEOm=%Q+5X!>|DphSknZAU*e&{$yxdg+<69K`hwW^D8c5F+xei!`Tn@;r%qxisa4x{<&!8RhRdL?+mQ3iIxtGY1uNt(q*fP05bG6Vr^(<<t!@Ruu`{YmCj58(lX>;aLc#g-{s09h2^b_GY5jk0su>mHtNV89_ZAFt7Mfck*)yYValUHl{g6k9Ts*<>Q|&Z+j241V=gZe9!zXBg4z%lGExZHz7HH6%gb}5N5au0HusjJTMn90+;mwq2q+Zio1wr{4L6NF)^4fl3v34kbdi>sIP-Ql=pRK=2^cfy~3*tOSf=cyJfZd<49(3O%!gW=x2hz???H2+-xJr;tZgkGA0z&7;MtUx6Ydrk8svB2{*LZBh+mW~@s+jaTo!7Mh`!gEs0uC1w1H!<~ujRlbG*9k4rP-VS$`$Zp;hJ8k9yaX?Ko#!cqO;BM5Zdl5BvI+|MT{Dyh_GAFSfs1%@B)x$M8MaHSemr*w-Uw#MT01Cu`s#z1Q>a`t+_Vsx?^p~<c=R=?7p9aK~vl(@5?M1?)(m`h7cpNVUAYr`Y#{OB5v0om*d9%U^#A|oNl9mB)icKZdmVkzRg7KuK!v~U3lEf8;^VILb%!>gdjk2FYIgwYUVOVx9Za+M*xa-6#g&je<t_dU~y2ZtoW{dBX88^f*6riF%dCuBoho~QcwM%@Xk)PFdCzTx$I!pn~uBV+3{P!ypZ4gVs%PW9p?`a)IzOC@&PA>?;O8;=Z<Zb?qcZ!awhuttsSNKhKt3XTns`hCD_yUZRs{yi@yJm7AFH4%#)U~j(jq=b5K{S<9^C}Ez)M64d$Tlp<Q(3JA2YklvC9u*ga{kXEQtxw)+)7^HCQx4dEOt#n(p;x>U{6r*v!c6BK)1RgStNZU8N{Q86f@HOwOq7p!w!EM2)45F?#_tYO`Jv;Y6sU}{XChkk)krD!HR`Y#BAB-}u-KqV&<f@mpnyH6ULF53wKI+++r2;6MAbx+38jH3(jo?WD+cY$czeD2z8Mt8j<CsiEKxC;RO?5GNc21B7K_Mzn<1(47}QPdq5w9VFDB}FHP{Y$ww1oBqio_diJ@>$*=<>z}+IbGk1hw6~ccRSdfmwK^1P}~*=i@U`ng^l-bzIObbkcYM#h3jLmbpf8imP7v-4z?{<Het5-H=WLK?`I%Wo8-%)`P7V11zv*eQrpm>OPaxqf7_h&JMoG}Gia&%drDgf&oQ2z8Z{3WQ#P&}P_mNH36SK)VoZ+E6WVP}z$pgLhyqf6ZZ{cyM$iQX#nSv<!k~<RP15+gS2XUeNo^|ykT;~66CD<?|8tR!0`qM>meZ8Qk~&r;L%av2iAOf1btj@!4hasJd51s~#?5jgpbqBr^vSR4KnM9~WH1JzwSBBVlb#+#T;4<~*o@J<fZkc}if5TR?B8(OIf(%yY%1!CHL9w~4WvYnllp`2Yd&@+!z0NETH9wM5)cZ#YJsZ1$7g~6tW2{K9k!gkb=ZE0QlGUC)b&~GxT&l?Z8MvvvEY>Xjj0tKem?=UZ{RE|Kp_K8VYXS!!hkj@<w&sLcGC`bmnzT$MJ(QC_V!+x-B3!%=oRN_R`kzWVS)P7*^3><8UJgc`0dwzMqhJdBiMF!r_A#B$EB?2UxA1HnZd#Ka6pM<KTfjKV~`Xw){xwso^eU(Z}aMs%CNB{c}e9T`jT1@*fdtoY#K~vh)K1iEM)cI$H<DOAucYYbl;d+QVv*9<3mlEwVEc?wrWx@fQ}u|wKcGw?SWffQ~~Y7{OB~^2#Ov0i-vYA@-s(hZHT0^ta~@AK|sLhwYaMy8Yof`sb?kwNbHuZmw@v&TcyIMKIu8#4s>xS#to~adJad7X)Qh+3f?_1m!`fWZnH%<9UncyYH}Jq0~}AN=N=D~(s57AYk9O!DSYyA^yXO4DY&z}Lp%m?Iv<Jr(g#+9uw)n88#E{L?Nosee}HNhasE&TQsxZdCyk?T#Zd<BqeumcGAnk~diubVz|c_1_kJafC@tXiM0l(n6P~{7B-cclN}2wWHslY6)vBkBf6W5MKd0BVS-Q|>+s6V6qD$@HmM*Ev<9Zadc12UO_%zy<YzPdCK1k9ORGNB4e1LI(d-1DEa~t(vIJq)j#31#qT>~X;cWT>1d2ee=Xp39%f8i@iBh9->6$C;ca>~PV!u(F+@e#z+@v{hE<WH$@V%~@krXsw7`%B`U+iH8_ai^o17~wq;u17Si$U^Xa8`0<&{yV{jj-7KhTIi@9N6}vzSH|l6PVb%EAQx<^yc{(0H%#khPhC#^oi<}N)Q=FhuHD5hCX_o?cnPjU62sD$yBFo=3N~`&1%<yietU8)9G^)Q{uuE54;SVj64`s%1DSEb^eB>?O?c!WWGfS4KjnqGW$VEoV@%u?P6@xwJjvY7?R0mV7m&XYD{Lj<Cg=dcXdCmiMV@+eOoO=Wq{O?V&yZUnRxiY1&+zK^IPFu<mJ(n>bL<S<Qtvz>aQm*!u;dkVSeCc}?Gako8pBog-ooky16$BYXpQ%eRgrI*C0Ce?sgz9Z=jn8K(B!k2(+@A)0bCTGXfvu7k|CQR4vgPSW`hliK`(E*{$l<eI6eC*T-A{3J>8@eW*H&_##DVRn)-rrmFoS0zb==~@aFwek3s#H7TY-uITs-nsZI`k->aB0I<xXIjfF2ry3ho{-@<<sPZGsB4-iM)18lmx!4^n8HhT%&>i>v5+J@Ptqbo!9SDh2<mdW+A`PmyJkHiUPFmLiVe3L0mk+mQx?)GP$x(vE(8j3Y{G`Q4}lJych843WpoK*@SzY88I6wd-%2SA|u;C2-_l>l5Z=RkuL-J&y*B#}&Z_oVt>Woc>+E5k_onsN-B+<=}r@0Z@K!SqjMsSr_<Go(VM`OHJqqC#ZkIAxb??;u4Kt-_A{utM-bCHM9&MDaamM=esoRW&R4J&oQ-cw4aSa6f#s-uZJ!_F5W!!!Iek%ty(P!b1iJgd0q3BI8166z&&FWDT+xiC{e<HRgE~g$vHQ&A#5ChjE|q=9n6uSfh<;W2SZ$-B=35CUrA7v#h_l6zpn3MYvpo7u!zsd^izop%b%R(#*6oQEywK$ULaLWaKGzSoUcyenq$aVF?90S^TN%Jh($j&AxFe0zhcJSQ6mq$9`detUq5lGJIBv@S*bqT3-cltZ*si)ai-1C$y&?qW1)df8i2nvHM!ScY5UpKG2Ya7XjtB)yIDkl5qbx-;k9mE9k6OTuvf4$!k@0?vQf$<=eFI%d!pIh2jxOMd1}PXmf1CyUS$3rx#c*&)a=wFiK}IFYw8PvOG7?u&hP$#8hAV);4R?GPXB1Bt&Zk?6l(Tj&cRnmcu8WJ#vH;_D@v(Rv_<3?U)gQ;Ri(^y6Wi?N@exBDw>cz%?0SzP((($DLK;#24{}Dt-nZm&FfT5G)PmPDHfqc5nGZ{m|4V9_6mkAjB7;ojN^66-(XanTNJ21j^7;klR42(?7R^_daifp+eH7Y8iNEf*|yaoAHdGhhPTu^H4Rd_g<E|+iR~f8xpTGlu#EgXuxe{-H{n6=3rEqR-nXE*mSOnrz@j45KX#bngVEs*7_nyL(76xQ4;Z(8VO-qdEfFCyEAD%1NE*3SqP4V5#OoI%A=`B?4Eyv+9}U<<jeBBk(V|1L9e`v+(QWo+Uuz(2fsKsOLC7H7bhb*q=N20xR%N2WxK(N$=Z2Fjl`j^q1D?Dk9u?ZY-Q>S>jdm6t-<!k#-!JGm9w$!;o^9T;5$ZGKTPOzSgG~bPOYUJD_(my?eUpQ5rVzCWBAp${4S`P&k`oeA*n;BWiQd;XXH4F~QNC`4>C!-%&7N!0<cZ6}?8t8{ZwwV+Lkp;C%p{)_Nph5C5jt8_M)qkG?u(0q&8~uxI(ng5EQGHBa#pjL9<PlFM)d?^kGrZlsiTt56xY2RjBdhgUmd&s1u5H?KU_be)x}JLj1wB}3_@Z~zeJ+;C$RQl(I%;}{<GCN|JIztn`+{tYx<`}jwwE3iPZ@}fZ+Gd6Je4wEO{I^G20y4(G-o^b}J4-ZGRW|8MX?YY2iekpxvqxkJUD*x{(gXp2{=G>U<G{-1Mt?l-qUjbctNe?W(&jyms1`FmIp%WiWSlnYM&-H3XNd;Yydi0s^pR*%USY+JlIC`G=$}Y8K{gT`%*Y*~|I2fdBw(0*>Zm#G|=*kx^mSc?viIAQAc{UMXRXeW#CQa%(~X)rywm%M>caoeL0WX%9%vFL9%5dir+x1qx>#N6{b8>IlK^@<kc?uh#CFjL8@)SUsm@-BLzKUtqZ0(w&KI%lx3~K3%{nrWr)#MMUo}9Lvb+cW%&v>U>$YwfY0I7fTbN|ADC!sffo31e@cmh?`p?<^CRIAHM3Xt4CmE7E0ksU$n{f4Ac6{^U4l_#uQYvLGT>J4x<6ttQe9jQOyYTnNZ@<LJ0pLN#FipIKo!@)MjS{8g0lkxJKQliwE}#0jod_UxCkg1=*3eNj6R>;a0r_#=W?z1Lw@m?(4LV-aY*>7Xp-l@xEL7nBSbYVCCK~X6$Y%*Ji8_9J}w)4G`!TUDUY--Yoo|_TfEAcTrq$QoCAt(-$X(c;OxB-el8cQ;g&^k76fKJ_~qr1IR#D9F~zd$}|?xgAs(PEdzYBXZ^abe(csk8%OVfWjvDDSGChGJ8Q<6sx|1tR&5SP`#LrPxa=479>__TjZ-->0BFI~m%sXPy6+5v8CT@<;{vtm2DatG{Y14?YSs2x=!@E;qBm=`q&5m<Ec~XHIc9jWa`7)rdNNHZ$)k>+?`L8_Tb{jml(NfmSd~Z9T*O`gp-T5?4|bU^%c?va*c1vNZu(M87f_lq!R56EJ`Qs%pGSm(jfwPHm%40p-V>YU!Ptx@%PV>a7tkGTY(+r!gf1`Z+aEGnmcqeggVsB49eU3l@8enKz>G2lKf@=K0LF;7{hJqM=<<g_0uA^5fNs440d{8n>Rdee9G^be#9Q6TkB@dVVlrIkIRGZdGTX%WUewC;V_5q3vPIZb?p4YhPQpA1g0-5;`~E2HGJ}U8G%cW(shn@vRG$0i9z&%5{ZQ073oLOjaUUJiBHra^;X9F3lmfP37AFWZ&_Y?#^LMi7A&T3oZX%2sSh5g+e=M!NEcowrg9flIw@>Rzp6s?jMT7hARj(LbtKtrERDidXo7#FT@!d4=2*YH*&d?FZ`#54N3Lo^&pwo{2i1~%yNq6Xd^0Sp9gBjFxQF3-dS2lJ-JADz&TsHfJe15(?E!<em<<HqVaU7sO96~_`xiGhNYyNU&U)f5LkC`9nLu(d6kXD0Xb0h!StB3G*q1~S*Utb$IzBR8`^iHEEZgLRw>1P66PU|H~XBVmpBxa4(idVsjXxpn#2PicY174{BuPBn&T<O~@?n;J0_`zyWjk?)&>V8P25KcPm({2cUWLod&waf!z(kK$P@v_(i1<Cj=@tX>?)DSt6C+#R!(o!ipoD>AB8PHtU(aziPb0JbQBpm?tiI!_l7qH>1HgaaUf0V%@3Qx^R*wqaw!t&JvM9x%QJ+%4^0G}0Y+*0|f{1x@fLB`)so?57O&TTgjt$UDzabX-=(w|*W^baSTL0y-t-7M&t3*%!D^$odTnwfQy{_>~Xl|uAL!J3m=P9UDBV+h-n<6A~=mse>MZjg;fi;Jyq9BQ2ZLj$mKr^0J1O(-CG5m9r`!e9d)V7L?o?mik0z$;H{!~_qSK34NfszQ`)#S0YEGswHy8`ANJm59M;TRf#sm5Ba$mahh{0Sbn&{4bLCEVZeNz;s(>&bavPo4<UZIFtl;eoDEL>Jo1reC;J#IvDY?55h~tqE{gvbBx*TldX4Y&5;gQ|DT(CEg%~Rj84)dN+W6BXVC99(6P@c<;gh*ql)jTE2YiZ2`CsIt&l)~a3+jCwZK5^Fv{9mnh(MlewNl!kI^~!TL}IK1vB)~258xM#?!Wqir-dkCze-x8}V8zQ<6askA+vG=QE>J)7B#nO@ZKfOXkV8hztE%!uOd=v+u=~;RKU?;?mC)7|kK?fO_Y59W+uOr4$<&VF;=$CS=@{Ko=L6S-#>O4<3)O<HeeYYuOygpTBpe)0<2}6M6P$a31ap&t<{6`%Flv0Ly&&g2pBm9hI!gc{<h0O!avhM1p7(eWrB9(&Kh^`@)c{e=t@(TH}Tmp0LRKW5_|!%P*3pxUAIvy&w2TvsB&@HWix15Sbr*g%quH#Ni20l)?Z%mF%sOWkg*oRv9Z*G8DHJaSD9q*RL^JEjKg}Fms)l5H9IvuGK-+H-rCN{9V}9<zX^gI@nu?B-|Vxy7LcWIdgAh&tR+H)=-lD3Vp6xKNx4OTRTrZ@ENsksny0qbg>BL5eU8z`@Hx}Q(EGLj&+*~x>scxpYYESh$WhVg*b=rI?(8(YCzV|)yR4kNFadJ_8B@3-AG?h#1NNF&cFOn5q)5(%2(itbaNHTQyTjcU-~fd0SkOA+0g8AR8VlxvL95t-8XFDQfHrNwmK|=X0wZ+axdD`0D$Xjv;b(SLja|8<vG!soht@3!gx%5ZSb7t_E9FQ!X#@&#U1#11uxkPFN{RI^m&$y9?4yQ>7&2piEMpQHP=*sTx7JMa{RV|qpCXaEju@7!!E7Ibej-#;*L;u-2o&0U4gebSnuZ0p#)lNd?CSixC>+mUO+8jThPvsS%>&8SAUFdEO)Xo>vy3g_1E9OwQ_O#I`ESbNXA$1Ebc*|NDp4I5!6jW8AIQPvTd=Prh|SIaFlxx0+2GWb*y5Sr^5OTE{8wr0LO4p9V3HKx<!*_MD$5D+1>goMM!ArK4m@DS%}_yMEpz8f-t_i1TeA&VG&M<Z6E<`60F75%pl?0twpb0h-QYQ{f{t(4%WB>2@Ls}_?C57Zvc_tXBR1fwI~Io;HzHWv>YK5rZZ1JsfQ;65E`UAaMn1r20yH5j5|uDqem}MQU&72lXou<caF&<V)bQTj`31YAqc~M<H;$}V6(hzLg2g5vmG}89ryqV6Z|*GIP*wL=f@m=Q|k!K8VlQT&Cfp4*U^DSN8xM5A>yr#a?M@zJ3}vgM!XpYmUJ&s?ejs>Q@Iv^ez`N>+K7Z|O2>(*&#SohsPE#u0vm&Bw}MF)0Kg?Qbq5H%YgaPGIWkz24$TWYW9ewB;v-Kz@ulVN%`crYivjuSDCPQJKm*Kj>zn8kniFr2nH8RdCnH2;_47KoiMS+!jczqvor=aJ022tA(h-@AC=Y`a%8m7KXg>h^Y>Z1bTLF3vgF2>bCeFC8NRikmGN!{zBWk=D=>@<drpz~1SrFtLD2eoC?}Ly?#W1xXx7D!_s5&V(%?MJ0J+aOb*s!+U$B~nqZ)j=CwPT)wH?HhTP0}{d7zA65$qhwTdsMke;tae3C=bz12)KrYLtlwa!1MeN^zRzLSm8#&Y*~O9%caOT#chfT51a96CR?25*xw~C6V_I@-b^U}-sTPb3=g+4WL#zR1}R-LKbi6eqWWjd1^UC7R{K}+tpE@6s`s)jO?;V;he-hPCH52_wi=1#jynBn%DKWTwi?(Sy-Mne<|H5Nt^x_w*~pizbB`@-JDjXZz}Kq0DOj_%xwuf_hfQC1TDFqK-h+AltrDKovY+C#P0%E!5wvPj%XH1uF*_mV6C_heOEi|>FQl1;_(dsY({MjJ9+d$$3mP<o6H2nM@cS|BzsI^mzhAYFAx?t&4MA5wV45%VIAh3Ghj(Q7k>fDIogX=20Sf7KB;pTG@nzS9&AiKLFY&Pz+<KrKt5g-r8HGUz<*XqYTM+Kx{u^40z{~jn9nRfd6e&^bL9^Vbp_6^u0Qh`4%fd9CLgS4YK#<Gvk6Z2<yNCqt(o{s8I}GS6<d21kmQo<9log#bl+dqb<H0e5sUePd`SVL0v5fQaZB!mlA)AhfLZ#2kH}BXl5BU<Qg4+G6P6^iK#eU}XkayYsiwF8{4py+T(O9e!vYgTZ;R6-=h6wP*ha3B~BF#2zA`VnAhBJb8MIfeguMTf}UjZ4r0qU{@|6LIks#D;pF~)P|8N~OqkCG~%nwvG#;EL}=kqLZrm@cK9&9H)a6$xr+4IZL(0F1a2S$AP_dZHMuY1A+kG{d4T@Oe*!S?r52!EF$3MG{D@`Qc>pK^N5-R?^49yrPRM{3%6FyMCo)y6ZnUEWjOG1kg>|5|5Bg>SQ4&20cRY-kSELu5`jTPJvYd>f9I%2OVYF?zR{T+6#Y3E&|KLwQDjqia6pIRmzE5KDms1;b;^OfRdWlNU_kGYjLKF5k!`nPKXiyZ9?!Uw)&`M6chF};Xc1R`z5A~M~~*!Z$8IT{WVcK(D`E$dR5UUvci(+!BDPh39~$x+>4S+;OVK*$pyA4BWhd?2ep=*0*Md_3}7ZASgz#2=nyJ}m+mxzzR&J%X!?~Wo*n5@%3+p&Mah06Bn`IkFQ_{b3T*OYvuxn#sob)H8j)p+5ckcy5V_1YE=~*#c-Hc#Op^|Em>qkf))DP;855%*;GTVHp54a8+5iCwYP-^GET(!xSP@*CVgzYy@$eytqz7+NI(vNlxT6+@<ZRz$Oad6w26`8`gM%X#e=G^hRo;;`P+{@T|AOS$PpJDMOsA@tM@9A`ng|+7G|-!<`Jt3G&KF5t9-o4qJwnz!WU7GPh_w@n4Ut@=LIYdOuRK{o{s(HAN8Az<ghI!X9-%`nJKh1Xy|D^k*`b=a_Dfc@b}nLD8FD8zA9;pTxCy#BNy8~?0(jD8-oWN*t@+jVdoc(6F;ao$Wi#X+R8*p?Ux{p1YHdcauqStii>Q}HXaJNIJUpRq2qdb7zr@AF<|k1aS{N-^b0b0`KXwhI>U3Q2!KdM&)T1PoD>@{PJh*9g&?A~R(mPgsF4&k$R;)`k-g>Re^`$~dWZ5Vm^Hlb4wERs@FucG-BV+eoq8bkzj~_=I>a=$$<O}WEFbOFW=J^*6dD;GjRP|5{Ylb1))r3o#H3G~{ICq{6-&4aT2c2jD1*8BiN*B~~tn6;5p;l}cl{n{C+SON?<@Rcwijx}@dWi+!@0lS_Q6dC2^IX1y=e>>7G`6(S2h<ht_;6gkn}ldSv31^~p!ODUVj#E;EKL=lm5+%SN|Snqv$HQTt5N*T8CEmMCRVP$?yRu3uJm=Vq!3MIqvmXDKcF5g(3gb;%X1EESIUlIxQQ5z<8p~Ni&tr@Y~KSMa>2*&tHEF;%!ic#JcpIt^w1<MQslbK_Lok)9n*&eh(sc3j=QfenD1o2Rg6WCZuO@{63*vIAw_>)7um|r!4#-hp9GkdB7o7_^~p$^4_O_jtV~WP$oR$G>ckTl1x$IQ<S>aaAw7KwU}}f=q|!G-g@C@K1%cN!0nM*$Aa&r!WGi@L$0zBs(9M+7^ix~rcOat>WK^Oz0QnPsQ9O<iS=-n7Q_<d7lbX#-+$H2C)Vr2AD1Mnp2So^aiKYUP^UCC;b`T$ijH1We*9`1KzIUqUi{r8zK$0B8wyetu=`h2Vw~5uG;t3BWZ)5T~yKdJoI^m6)=}&bhrwSd<2@ION(_cQ2)lvNAb|xQHBPl9}V3Z+w%b{WKoEw?7#kK01f#P?8jJ<Sl2&=Qd3y6?@F(W}7)7nZ#8QenV+3x7H*!O&Hm27jhS&>JH1?#xH$rf5jSVN1bG-QWA?J@v2B1G>F+pV_YfZ8;TC=q%wZ{Gpud8h3GYQL%J^&ytQvJsNFc1FEkEJ8YLVro_itb0VYEnyxc;~;!R_hvJ~w4-UDr!Gw3xPVcI0U;3Tcz+I-W6K&@QGY&3GJ(ChrKAt5>C)I?DS$B2ku^p=N=bSk4pcp3Iv&f3k2%L5R4#0|M0&tQ5T&l{^bJ(sfQy#-!u5nQ)AHJ1?~WbN%A^2pgQZb#_g)lhz)X}3XoYgidI25W4KnWT<x>7lf)1tP9O{q2<xjW}ptAFQ$%p!>ciP&W0NHyGa+5PiD41#FS?SrZhV!^VrXruBlKgh331=~7H%b2tLRI`9N8!Pc;8|9#Q@MjQnbxG1n(&b&LhVGUh8Chu2aTQ4@drVMkd3IZq&R%o((Y`2l&gs=*JRKyLQ=A62|KMoUds!jlv%9+-`!jF8xhjyLEsEz=au2aRW}57TEb+wr`i|tz2F+Go<~h*nn4jo5diV_-du&dWx*G57$wQ(U!tc;8=F6iYBK*9OfW@0B^Yc4CB#T|3$qdw2NEtC?15z=8HUDA%m;C}T%$WH7&243ib8q*6vZ>^owJ0HaA@n<-(){S)~hUDr<a^%%$v#(Z$pwR^+?wqGLt^bTNuoxe6!7^!g%sOn{^K-5Ux%1Y9mU_<+9Dj5LG#MH)cw)B?TM)cU>S|p{OM#C_h;14TEb7g}dlmSSbP6fB6*z1+3!ig=AB@paP3eRZ{}K%9_B3!S)%8%B4!TD--aPB;dPPz!j5XXa+Fbwm9|#I>%=3%&wMIn!7O!SvGhgWJpxCmU-Kuz^sLh=bhH#PfC9azAfhgf7?l$R+xaFGfUFt(8(wOU_U@Q3vKmz@%&q7QFJT}7d}u^i8md~A(lJQIpoaimo0CU{wCKApI{$wqNfUqEA8{;Sm_A>giO4MjkGz^5-ZNCDGDDoXw4Pp1wl%#tc^tI1&mWtVNfNz3KeZxBZG!75|I~co@X-@X|)0?*esS%ZH^q(V8Rct5(}bRBriUR%S>jEkSr=Ba~d+wWpbQXz~Ub@mm?Al4=46H@{bUXAAd8Mi1peEEsGJ{GMTt4z)r8#hA)%t)@4FZf7+L<GI>Gh?dNkgT07@(KL)gQF{jLu>f+^;TaHm;bXD>pX8*qA8vMH4Wt@q%S~BH86!Qs4*O*t;%u(w4VfIz@^DWXUjY!X?SN+vCIOHdNyiD&<_DJ>GxJ&XbpAIR686}s~5cvv(ptc{iID-OI+?!C$92YcD;lnEv4qStDiP@#XvqI$l<F@IT*wVpM-mJcMy~Zr*KDN-13$S13ySr5RAV{@oTK^~7lii7v{rUVT(Owh}AV`TfHvx{6l>N9>y~KvdjL8H;sJqTV@>RJ!`Xj2}CChv(->j6tC0;ab<j9C&*5s>LWzH;;RE4@DKo4sE2RUuOAkyn5fTqW!BPLnNT9`Wiap&w&q?!YM1ZJE;hzT@30kSCxLijnNiZp~E{13>wM->dLO|V&LXAz>?f)T@DK65#fhU3ydFsmX`e{=aLg`;j1m850+1J<jy48@dQ)A!mwIL3b^yJD`CzR<<l3r=Qy#*9pbcBmzJYCmU~a(tE9|60Liq_5~rFcgRu*dKqBTwxI{tJf*zY&l#gV7C}A?O*SZ+5#r^MR6x^I*_|HK`y<((#&+8N3k@BvCYzHoV6pnTQV#?Lk4Wbs6IWwKYp@dr=!r%M55k`)8fyxU1;#v$ON<sa<D8iC0!8?KSNzRa{4Rmo$Om@<fu)S(=O57NNp+rl;V(MpE|^4hV)zsfT`S}|JL|rs7XSNtC23LuGY&Ht;=Z{-SPz*fPF_C$fi}MMoO6h3Qcf>*d<L8U$IS3hZeBg?7mv)3LLolnFnTn*nPxPZA%ld%lAZ2-u5(N0j!a(0j78$&LP9~%vIt;a0<~7`msvoV<@ga32uI|sW)?m4-oet@X6jE=*&P~qaz?7Ud_DKJW&N?B%BjXCYpp8uX#W&zDB-Ck1S=JTE=*^#&v21Adw4wyof_Go0eN@Q_JL84iUk=y<idoSP?duZjDWjUhnmEuP418^_kRC7!TTIjgCjVwweuvOHdCG=K>c4#oPwPsqq;7M;`g<C6M0MajJ*plDbF6nXtMl;i9VY(laH_DXJqZWU_>-CJ=ZsyA&1_G0K>dEH<R~;#GL-5-l3}i`6QGH5#r8=!*4&awpL)(BWB$fj-7%XSzjgko!82B3?ut`Y}@iFBLnpEoxWsAb2?lekdH{_NgnKX#Gt!adAuPuxL&%$DG0J+y`OQ$%2<&X=Tz{yUT7NONIl|?DoVHjh(Rt4F2rP76)iV2|#U)YYtj(o}pYArQ<l)CmFqXc+QRG%<oaZ-wEB0jc%{4dODT8_hY~(T$|2So;7dmWPt^{9v}RFDjypT{MMV!icp6Dd&4a^P|W<4CjD{RMhQ_`TQM;abgB42XPF=HIA5&BSRq=8g9#Gx>;Ly-&g-b+7fd|&7(R-#b``%Goe%bCnurz3)I~iv5Q;+bu^CCS7n+Aej{{1pm7bRXwMO~^fKL$1(>t<})8-K$Ko+zbR`y8VPo`7%5VFG}^TDlO0!%$XOp+8zvcy(nK=J-fzD!Hc+lfO$04<?_p2lLyDo9w(Z?>ef=_ZSfel%33l!<#exvQ@0QaL;_`PHmsi{{JobBXl6u8w5Ol(I78WEQTE1U=>}>63r=Q}0<|4bwU=I~S;e!ttxB=aCRix6)>6EA-mtF)^vQHcovVEdR3O(b{Bk?%p<KN<1=#y@9z}nr#how>XK@V{B3(TOIj(+2UJp1`@J5SB_x9IXyT+OM#yn>SE|5H4!7snEuv*CF5FbIFc(!a2V*TgUjcw_3vRSY_w0S6Lod~(C(q_&Wb@x;!66NiOCNj>kLuT<II`+goPO!5tZ_dXw*9C)}BW1e8%fHrk4iuF905TiGsfBR5v+PUwEEx40d6_Z!{qBgemCrM^?z5?x;Z>+c^oCs6`2zwSO?dOMa0l2^bXQ(HxrO@vIRd>!_+;L}!C}2IS&qpKlzukW?6j(w}x{S&Q6!EWm|Q0csWOj3np&o`dXj*^6fDq9ttph1oYuvl*frITiqU2|A5}ZkvgpgNg&`6?=GWF-5;<pPExPjBCFH<fA{xIyjYNd0YG<g)b;mR`Dz_EfvYMussvC9fWm)Ah>A7;cU<`MuQ}~Oy5-Nv1hWI9ZOB6_$(=hd^2a_wiu(kt*|Kuob87gqyBK?_fBF)t-Nnl%%=@vGo(^$<Lw^GA#<k2iYUUk62yG{1a@u%OIN}kyNg|3v*^(#jy+OAR402i+>%kj(eTWOZyQtuaI2}7jQ|SC^`bK#0RuBKkM(S)R52R4el#m?Gpu`fSu{aK>J$mzL!xxJcX2K8=|~|F&C7TaH<fi-Wk!PjG${~%1KP8T#CZ<j7T_?6+EXoo3C9Dy!AP&CZ|u@G)%+S4=B7WEO=txuuw|_m6oGp(#YI)X3huT642|*bWVvtvq5n+a1_y>%09Y6=rJrLB0#;nHLHCSrQ)%}$-NYEm%NpnwplKc!z2KhrBL50d`q-*^6?cPX8AJoprE)HnQH@;lgVNMY5VVM4RIC0>w9xJhFlHVZih&R7h47C8yk&I{l{%%`zeZ)8X6R>Rt2CmQIs2$SE5I~hsJnc^)0;Lb0&*Nof_6mAX&ilIzNaW2YnpvtHh>EtoX2c1Lx5^u6QIjVc~(NTOE}u`%T=@cV@JV3*qG8(dma_1??~E3VMDapJVqLRug8oWZ7>k~1@w#@D*JbdP4OisfLmTp{LRO;*`E{hym)fUnZB1C9_x0(tqLeq$bi$)M7Xf9Y@XH^16{)?S;wCJO)9#6I(KQ%ky*n3l7>jfOa$Cw!<3445gP)c$};AnR~ss#xe))C5BJ#g&)hg$8xkOJ^x-WWHqQs(no5U)Y!!_FY8=eGu1a8`J|cC=U4G>ekNCMmp%n<A!jN|4xv=gb>EiidW#o(zI(TE78YTZxriV&-vye4|lu-4={^h`_1qz0BLt+AGd2%h$xRg-6X)=J*)-0|yFn(^U3595k!`CJfw=JK#Sp;vkOpdP8#QFQTx}gIuZ0A?2dvpA}Q_;E91ZEOy37lCGYN_L>hfT*U>r5&rfCGifaXoZ)HKBLv<<zT@(TDz%ap*tpBSSLTIg35DuAIz<Y`_^FZlU>v*G<1)9G2hK&j}w@f0Kd{IzrX^P^+NEAyRM+C;nx^@UKH#ktkzrRqf`2C0@{Xt@2O{2-9%T7nD<p`M#BkY2mZfw7NZS87RVY%<X1JJvKSRG=lx0;$Zg_2brt6#S@dr>Sh_5{xe^&t!yF&nYBsnUGK^at!v%hLTULHDw#a`?V@j?o9w7Hp`jvC*w8=|mTv|N^)lwb6+Acc!lJtSb@)f-a~*!5g>xGdbuh=9I%wa-9)TG<n_WI&Ejv*eIw39Vs>SG2R}&%ZSpL%=S8jekzSie9-7)?2gw4xBRuLQgm>A8eNZC0PkWJoVETx3Zc)zBh0e5G^#T=U`|0vD#Dd0wv++F2bbZY*eVbWAHLJ`KC>gzw(C*AevcBdeuF<-M`_b{QJ$jJMHK5{9|+K!=~rTcqg85+iWR&zsFxQZv2|5QJw4i5Mhej`;jn6U2Mam3d2`GMWvUYXcZrn~mX0BkD99FC!L@-T~#qO*se_Z<B>AbD*BR2byOV45HUcDuHj%qw78{x%{hdLa<J=?b#QP#?(EcH(O03``)E!~nmYhPG=n2I|+-p1B_JB$_W&9~^lc2hOEguq00LNg@MunoX0Kff7PEwtEaH*@nB*(H-@S(V0|+>lom_io-P7oc;2~;j5L`Bk_$GOP?s5^0UGL$z*ud*9$dpvGmzO+W(PZL91VQrn4yaIqSoh_oD9MR+1*34?1`Pm1C!-`b%dXCYZ!TSi{^#>QRgVyW05BtWF!5eImiG5rDAJUAG$|x{t>9EwJ3+g2``vQP`jt+{hRWXaY`*35f@>MvPyOgx>OQ7+|WVH}G*6ArWrWuSVz?`PM#!uV_GVdXpFUF8~Fg(`Is{j5`bNv=4?!v7*kLz1v?8_6TzOh2E}mfIki+e-e`mMJR|7AGQ)7Z{I_AXXHh;uRABWMI!idCLgq(Vg6OOxv>y~rF}<kd1^th#2`Y1J*?qE<vEngO>*3!n;>8KBVyc`Vl=BUzr4B~U!p^p9!30Gd(}XI)MV^45YzJc)xO74i`f2$#wOznC!h~|G1eRMZyJ^BDRjCt`X4<P5Z8<rqv{68w40qQNo7v(6sZHpL<ZbM1@}3;@eT4ChRdTzUzi-tNV%v!L4v&KDP{Ld=s#ExZfhvRBsSicrx>h_VtNj4;d|`phXU>Bj53zLYXk8pny8UpSL4|iGj|O-Qf3;|S0X-wfq8)q&$X6xv;knhY3_RF$RVP1F&XUh66v-=Rsm^s>LwluKSuglzJb;|5KRCM^z7bA?2HxJ!a%d<6Njeo^|g^XoBLeY@?|%}@W=2MYY9$8Alu(K4tUQN)QzIgl>`OGjhAu$qWdpS;sd~R)5|%zE076EG3Fr6Fj?ws+1g;@*`blAmS2Whe^6nl5gt(ZDymN|MG6`79ttQdtlA&eP(qEuSY3tm3FzJ3WbUWNwnY~iy!kIPgdnUIFG$3gl9#ilW5l$a-HLqL5gJkd9%*i?FN)PcaU{Rxhrnk|0u{yT-a*!1XMb!)$!atIMV2VA1iI3WQ9T40DoZ`{P2@uO!A9G{@ruaF?<R$0<JB|^^(7+e-ee^S6g`9FP)8The&lMu)|=5ieQM?&1;`fd`55$q>-CK4ExcK&pG*mBQXMiE7bQK5D)%|{^2bio6C*=_LoG(m&hvx!Oyf%j1zh50Spq>pJp-NoyGt^)O#8*%+obCjt^+7A*Ww-1f_e+Dzl=?I&%oAc>mJ{kqt7pv4#_kqxHtwY^e#(%1^PdJ@QtD30ttEK6I8xOqy#~-)^VVyL)o-|o`~gPKY7Tq$$R+cnsPl*-tPSUU>e~t0@(EvCe7F~f{Rfs&MExHvnS;r*_?C0Qy~zUo(1qw*v+wqFN~6@BdfuUB?OO#Bq5wEfiSm`S``LlIRol46RJ^`adS?xA4D&8MuZT%@_6v~?`N|u7#8vzTl|T_T<5j$blXJi(jAR|7+N(W(RDet?p%I><b~gC*V(sC2*&*Maf*Qz<E6HTPn;i?jyW>%V>EgkOrp{gm)byS!;{bqo~YJR1X*!07;uk1v^W;0<Epb04daB@9EK#=o*DqpAqjNJggN|Tl%roUrF@S94QGT+nD4^OF2|QS%SaH!Jfsq{d0MKBAlMOB3<6aAv-a-e839=RQyDz3>XBj%1_0>YFjJqTl1#C$)6DFjOOPDC4W-s{y}ufmVpCR|d`|H|>D9hQ>R}@>1MY2QB(0@qTXHBFcw1aiVyRl$ptM2+P*e}?U7T%2L3od?|Jz7)81ncOUNEmvi0R2VejXg$qcQfkpNUR-@q_Ev+931f-5TM`tc&TN27oZXyNTkr8R|JWZo&htunkYJ!z!+tA@@1AJ4$m$=rR{ZbSl`#L^Ar4EK`uK$9#u`jtk-rPT+NxPXEE5mqrxK#rC-n3+RE@m>)2Zgyvgo>i79sTH%}PsQ5z^;5w82rK$u^;-Qvf-BQWkh3Y_PxB^r<c7T5rBpb{PSgX>?X38Zzrhb!ED-QyUv|BO#=R%bgm06LYJrlLWvpTE^cAOW|YA{!PCcm)}dRlP`HaiIPs1C8Kfh-R5#Vh7iL=_RWp_xLwK$OoU@@wW+uWVZ@*Dl}66)#*WF)rzEcU{^)jF;Yh<FMq=7&?ucc@A*I^yAHHf4l>6MQR=p00(B0J?csxUZ|lDtCle#-e)3;6JkqzNg*o&rhBms$WWBWn4mnST3KvL9yfU422jGjTn=;y_t+FYM9Y=`4X(o2EJ#w<H&6`scm<3dlrsD6fmMM8-(zdFeOl?iREt1lPYne$Wnk2-CnHU^#DQzO+Fi6mJ65<py*>~q{EzEbf!aSCTU8_KRU+KqnRr$u?0|OUNRAEk9OZA5qAWMA@G>MtrMpQaZc2dNk1r1tj5WmYDmh+rX>Y%9M3w;E8%R@-f?b6OgvyGzuYfBXO0W#!j$SA#+pbs=e=c1l(w}8#5ukcTj7hWEB*-mQFKzZL!^$q%wniFh%>S-#Dz>f0aY-Imsw9wXWV8yIf}h|FpG&C1{Yt8`GQ}L=>kE*S27!OV%nuw6<2EHZWJ%v)U6xqo38LjTN=|?Ale~XlB)PC`vGIR?+l5WCPEjkm1Uq6J+N#)%1^s%GL^AxGiHDv9vz8!x{}FU+RxjprJG~$J0{|SzLK1L5Y7t^DI3EBY60th;P7WG^#;=ia3jgS}SQsRmeM6EXqv+4WD`55>FaCTce=nx15(ML-04&G#lDsF;LK4H6qz^#JmgGWp>O@3`D8W*PG51BP9h#mJg#ho|7IGa_!_OPYMm`PSe6B$N7G9)DgA*cjGafd-g?H^WZQ)1R4H;8Z80)w@^q2V8u+`CkKU}UQ2G*$D2)~9QbnBqst4r@;^cU*yxNf6gnQ&STU&IBWA|a;oJITe25evC0wWb|>y3ELEaW~U~EbdwEeb*sEN1g_sPfPY;Qv#AF*y(_6%pXdJI#Y|srQcU<wUtGvN0C-!R=fwNDer7%5@YLW+AJeh>}<swa3VQ=v7Mf`GTH;+bs)r}v~5vT*G1;I{9*{xyIb4P<*F-GcHzx=-{h>C8&=D&Le_JAhmTj}!j393)TP~w<>$^_Lc%Us8jJ+x`BFruRB_qhTz+|aGDj$_Babk6grZCkEj6D%`5~w<>6e8Mgoi3pM@*UrO0i@%1#*awOvrn-6VSMjvl2F~3O4f8g-ZBgra`&2e_Zm6^cbOdaC9kCNK+6+vYGu`8bleKA%`Nrep#t3vQR_(oJ}puM7U3Lv_&-7jznV8-!uY}k(|^jyrkMOcbi$_0{PM(p5Cemrv9s?(xf7D>48lc&jiR%r>74bA4dr!ec&Bb1Wg0RV8ze^0<4&J0Fk@|ASJM(%>+ig$>m-)lmDuf();M#30(nRbKzCAI*cRTHtCE}>xpTs$(BA%K<;OZi9&jU*z+k-q}qwVvM<k$u~?yWmAaape9--W=N$Wh>LdEO5ZC5NS8~aKog>7{b9qqnA27v%fH?{k?2t{Fl}EubhnpDng)Ex9kilUw<E{X#`)k-L$Htx3?Lo~91i(6IVnxZ|VOX4{uVU3qIVCh5m84(DDW@vyu8%uIy|uvhu-f_yE(7c(@9&DxhlgIaZ%&rG|JM5j#INEPrfyb&WZQ|Id>y9P2d#R|o&$@rnz{iiZ-=r-c9&O|fzsI^-QpNk7XvCD5xyZw+3}^dMX*6~x9Zp3>HnPt?<a`qUd4nNfJxDI`AUSO6C*kJUXp@ByK%g;8db2_^sx}|<Q+chV%$qCh|}>f!;1Cf6W4oe0@xF{jH()_9kSO(h2|Z^$&Lx`$^XKkM8Nv0LG?Gi^iU_%go{z(`S|dDX9sh=B(ct{8n=b59e(nSkU0hhUPaz86qk1?J#}h@qC(ai{*Ohy$u)X;4+Rr3??ryRzr)#7IF`aUvmT9;rpz^`mLM+m^uLMb;CVHm^PLSEn!p=$1gDSm@>4wSUz5=sGRsdHl}_3oRt5`;E8RnjsTOft`%D$pddm&8*7>`%-70?aH80n-=HXnb&CS3N;#EYNe2OA!1;*F1VbXwS&kZ7naWzyJi(%0~kG!B4*4O<>{T}i7sU>@qLp$^+w;<F>vl?7F0Bu`)9C?Y=+Oyv9-yhDh3si940XFdceR-OJ*o%s&5WFCEn5n7BtbclbW;LmSW@m0-g{d_K`5ioZ*S@lx1%&w@4eMUPhoKKe@MvZUk8;y(1q{b84qWTt;%L`Pt#Ud@l&;vhNI^D627I+t5a3KjeZ5`eP%&}aX>%2BQ%y_}2-8{MJOKbtK*ugUV$myUQCxp`@8}94i$An10g~@J1ii%apTp(?0Is%AvE#Ru)=%JJFP0DK*}6U2ksoMgJDj-0D%<$wVjp#1VP^K)XFYfn@Zh}-YOW|6z5yPbjJ*wBn;jy1ibZgzcb9r$4p=(Eg0K!Okh*Ywa~V^v$c2uW+upiIU%X;j+FG{V^*8Qj2{R=r0bvfM;xu-BHa%vv=$B}uCCWfM7;I36NC_>%!Ij9>EDfLt%}`6}of<xzD6I+NR%ka~tZ2h>Xe1XOyfq#<Vj#NW!;Oo5Uu_uNfMVrfKR_~PDv(3>AD92-YyU6$U_iOV{ts^6W*yRaQ<YU(ydILB(3_>$rN@alJwt(Bl!Q)ukT~HU56rM`uAiIPjxG$*5?d~yoI8jfH8rShfE8jkp0s_bV6{@6bXoOaNTOL)fS3qUaP}`G1p?sHl_OIahlDq)t)1|<fjm$$;MP2=E^);XABV)zq-%oaKdp9BYlDT(H$t`*J!u4lW)@yd%5?gOAKiTFPn~b)5NvPonfb|A$aa&o*q!j*rdo6zh&Cn&4>rL=Gsm06^mv`iF)}byNuMeZS5VLf#x*5qzE@|@ug(_`gZ-Bz2-jlQe-q1Jbxtq-v`JyHQohjAPgW(~0-P9TY|n<hEY2bmfReI<o~F$sPLxc^`<IufUWu&CRtl*~U!8ow+J{w`#C}ThT6|3hLH66WmMltW@<K+kKac8{p1?4Kyo<hWm^hbUF^MV>v7W$qO6sL*9<}=XwvIDfCXist7cu+GlK^8ET}|AILgFODX}xp@vNMi;k3fsZCObNMmE&^UMMrXb3Mo2xl;T<yxC7b*fi9Tjx|D(zSu;me3lFL;(|;K#8KEAMtE6u)%FN7e+0=tUlo{Mp(#TqhYVH{;s}qVNmf@QRw6bz-J$ZkcxZta~a0paOm$DB3^-^;jJLmJ`P4iobyKGkSp)H#|Im#;d74qIH=#A1QUefY0^@74S+#Sw$cm%XH3Np3FtQ8fjM6QTLUmSZhuYq2ZA37;o25}x1oB5tGa`ULPb?}Qqo5E>Nz8Poa<)K3HA~uB0PwzR${@4OF!$M}dNY>;a-i*$4O)X6?fUsaO!q0Y2_RA%3*w;woo%cH5d8HF+AwM;b^a_sK!#b{^Zs+IldT#w*<GBKyNK~K1ma(n5;g0g~(A?bA0;{*;s^D#0-p&nqxDy!Y6f+mXR^WI!D0Ta}RT3pgB`S=!QgKUT2_)K<VZ0mdVW~#)9o(|^^XJDl!BsQCL^yZTm>VdCOg!tD6*ZSa{7`$N0i-Oyj>yKXF3l{usX_bR_6r%cW~077`w$Zczp~dRN-!2_VxEt6IAEK~CCD*nEZ|l@c^@F2G^I7Lsizt#?x^n)Ev&WbjY(M7Hh08HtQpUit3OnxC)5W`t7vjAjBNu8e5rOmZXFP`kOPXn&NIQSZg$frwfXQ;{d4+zu6s$LinYE_o<`~nogN7__9qqwtiwR|uAurb6y$hB+CD0ocM25oV<@UM-lh7dfv?#A?R0ehD=>g}-UI|gfz=;#UVo)x*;wrnT@^l!NMdaQ%h_`<R6~K~;EL-gd`kEIHf1kX@kfN|4csBbV-~L8H5aII!)8DE+H_vLU&t0@n03P<E<<*0zoB4-b=0DHldV<?o}iZz&rgHcoe*=&S!f|_XURaDx&oT^CG~kl2q~^33&(?Yzw0<umOAiqS4}67!<uz${a`(W2}q~e2J~j(lTisUGo6=jO$%z&$D{Dt!tGdVTR|m%e{1-VFkXW@e(y~|;e&<*wW5qDGf0hnY(tyR-*b~1g=JzWLX_QYBmmqA9WSJ-Dy)U_w4{^fT2Zje8@lzp^K;0!1mFyh<z;j$Ay~s@N=|nWOSy*_FiaMMT{GalVmWK^-W3cfj6yI^@ip58sGB|TM48~e)i6ksO7_G_F!D9MFkKCmkZyXA-?__^EA$NC?XeW(`;DF0VZ0&RM4QeA?9>1;$WqwEsd-2C;>pe}ae2rhH+m3yF$bH+<Bln7xt9%@Q@KPuQ)`GqR}WmSM*1wy=^L9%h67rOu@Ueu350FA>YjL(rpulS2t@In5RB~`WO6wTjiov>xW7A3u|(&gFJ^=YvAJUGEia_Bxq5CY+Uia=5v<_F#eGvSpv6!pVq;oy=+#(2ZNc8_%Z4-rC@C#)bL7mo<c@EXra}Hb6y%)TBa^0pWKK`0{1VEJs_ksLhYH0+B~7TIH5KYq+A9fyVBy5C?$0!ruHPWPDI*z69ex)5)$`oM|FP`kLI-DhgQDotN0^2L<3m<5@x^tw%GEKQP!@Wvd9wYdl<~bFY-8GBCf{CTI#AB+fSmnhX}V0Q*<9>GvtGELN0?OemH!I43}+;{m%8^ahu|jeez`7NciLB}&64U~lX1!sM+FUCLC_Zx-CJkKoKwjnBYPWyaL@#BIG;mY3`f;j%>3LSL3UPhVW2`u!-atmbOL}6MBP1$GIu2mL`~I!igw}QHA6L9APr;mgq}*&;AIjB0mzh7;39m}Of^}&*)^0Q$Qv_=^UP|iB|e+TU<6A15^7?$Ne<ef!E_=@;n}bUFSegI7f%xAj`jrEex998-xg)gguzqk<siR-lyi1x70`B_S5Y)N22n`fVj;~BA=1ZyWtY(IR0Xe9g)#O@sR@BgTw+*N3wdVl#f6i++t@^!juuzSmyQahVlCRQh3$41#tfVjt%PpkGs7hWECo4#J^&vMBnWS~^d73`?CAe@;Mj^w3&L9V;q=HAgd~Twv>S&dN?mAk0C+?Z+@90_h^elrA>bY&J#V3`j5DRGw{gJmF%(Y?lSn2-xFt=9T@nGMDg;Y|38~KT;L>eYPLQ;tLY(s_7;DL4)5CFSXQlXmC%3ix$^e4Soqs&ZbUV%ZmTc*(Z(2nbIqgxI9LI$74NN=xO3C?XTR5C<euC1Kf$s(v+>TVHx|nSJ*Z!u(^62P~RaPJo5gN9Ls9J5dbbOxiJB}w-Y$2NIgKH$XSf@2**&+rYgJ;O4vgdj_D~i-<wbgJ*$SdrN=p-9M#wRfaNsii-FnVu7>Lk%+sJCn=kV-(2-Xbxg8ef0A^jzObu)$9^6Y?oU6tcB`;>fVk@|-@ALpGsxx>Z^kezC+_u{rX9<g?@n;AUC`)$Uk!)+S*kiMP59YtQ^ow>8!0;H|mt<XNOp@}5Khmd_`86%3nwO7t%MIjS<@&}jr*Lxlfwc;}L%a~NuCQXCk04$U-MV$BJu8&ac9+_(VdH=%BMK^=C_+y>pwQ|E+i5bY=>gx?1GEA>GMEEzBYXi;}r`hSCsHUl^v4^c@6&~Uuxx?y9bQ;~}`B7>3)>&LX@iPHAQ4FRJpW!gs4*wN*Vly5YY=V|>lwSz4sW1X<4OJ3)MiK-jkaE@|4#}dC>7urv-qICn7+Zf(_Cr5R}(qCUZM?r`D^T8VboODu^7pj5$OrstIs+%`Ee&vKuYgAqV`^fI_)*}g%w+$b42$lE!lXI&X94{y8Y1d`oKgSrvy?el@`~{rC-L^xs2?9+~&i=bb)#TSr?!V~A>3;yI-u?ZF`CUPnCk>=&9%^=@V(R6bETM+sH$KULXApZhK$M;9NNf;VdI-`Qp?M!MKssqV+}crI%jR3q_Y4d;B#aj?ocN>$=iqu+RlTqI^!t1f;5Y$uH<ioI1JFMTk*i~wCqL}bl6heU{#v{l6(uPfM%X>Mbrz0HX;<T_@jDukLQ95o*pCo*r%JHm|9%oE899q6H5po7O-(N*_MFtlfE+Kp%n_1&>s`|FU8&E^208?JBc~IK{D7m(uD*RsCeCaYJb^XuOOR_brfC*u!|IUq%*ESzOFfH4^CHB}#f@RQI1#5V3aEkpmevXy?kFlZY_>4_i>s;8%tLP0_RA6V%Q|Fi=@&uaQ=@okN#+A6RY1cqL(J5wvFwYVHE286Z;0yUq=XvD1XVIx$}@;<`RTuacBRF=1bMQSD?WciOV0das}GS2{c=NoL%=R<OHtj$?UHoho78*rF<yK+ZsHq_bO`)TsZ*_d&QW~w?E3M5oQ?;hvb#B1s(A&_8k(LQE26e%4YmcRk>_4LoLHXK%;+*oO?}jiRatN0TsGtobRfwT<7d7~$Oa?E)LXaHe9BvPnm^9LdmaP+<v<OWT@I?(m&4vsACnwe^8sv%w%zuguyE(SZG;~!hFA<T-$v<J)Q`?p9cd+f7S;<RO?ZVNHUNlBSOp*k{pDF;KpPOn>k{8#z>eu@>Kht2ahpil(sNa=v?e6y4<n|?S<dw`L_z^LVMMM|o4y9-O}AKgC`II|iH(K|w<B>XPcQd;)QxCUPSgOb{<mnx7*N93ZJ_oLKy}TTBlb+}NW<_G=2SgU!7*aayKbbRUCDxxhP_o(c@-4N0jwIf0*7O!l!U999|rU*k#-pwQYlyh6IXr!MjmHy?J_ZhV-Hz5MIrPwv2ynUYD^>ap!Ty$<-s+^G|QK4P0xvs`30YH(jy4FuRCc<pW38p*~C*q81arAf?wuGeYw2_I)Kg}z-U1dt+eHSFW_>^yq4RIgBvZf$ZqDIl1b0QS40GpA>Pc|7cpW(AwgUb%s`J*R^F`Rg;If>6z%F*jWpbZUUt4Kr^l~tt{x|g*rQmTF??5RX(&KfxF?!a`E47PTc-%~)p$v?(OQ1*qEb`@`4Sk-8^SkccxhWMXpT8D7no`B`@RXPT__e4;*P)Jzsa41v8(mEHTM;Jy?mO%Dds0tz<-|;N1=aM175)hv|-Z`NE--(<SvezRQV5turhbO`*?KN80}nbVI?>a6}WQtD*lP`Nk2}}l&7j%ESx_p^v{L6ui2ttD<4)Kj{I&>S+nGtQ2B|BrS@Kma2&gW-t>uM_>Zfr6k#owN=xy9t!BZ_GdW%}hL`WD*p)Oe5>%w;Fo;&~m^5>R^;)?Lq|{!=;i3+^Gk;2_Ovi_7h@Y@iwz%o&mm01sQF==6GNDju7$Fg2)KF!M+H4!AXCcYJb2}bxIOH)v>;ongCqM&1n#Q|Mk(^%kkV31sOAg@{-A|%IQ;F`?t3%=jyGB^lK+;E^i!q&pzswu|@G~D>boEqoF=H5qveLchSgFQ^(TSWPXYvscV3BnrkCe&j%@Rsrk5{|d@3&*vL>#6eoHfN12tJBqd5{%aUA%wTQk*GFFl2XLXOb}Nmk%*V&o1U>UpJ&5%*$~1&=KB^_P)f5%P8r~z0_By+Jh_R(2!zv!t-p4`3CJX0NHRfN#4%=gm`=r?#K8x`RM}VhQv{o1bp?4L`mO!%E$->jIcI<2z%7{DbTwu)*=nY0&!<}l;7-|y{2p2VW>?mky)bu7=;*?lw%q}XTvTOVj5#`TpA;&DFqTJ+=v3@<Yj?29B`I`8w3%m$3~>jDf?z&(*<m`^s(H~NC*(@NmdlP8`M0~b1->Xm16__Cw4%os1C)DqiC%B$GeANl?2cptun|}gI{6DbDU}mPPU+NRs<3XOu#<PQ!q*CVHcmKhT|Q3sO55R>=2FvjU9wf(qW3^Akg0VhDtbFW;vj9+JNybCd^>W|6S?&&Mf2BN-gezM9fe52KoNVu5k&#F0^r=OS?OJq-FzTT=^0B>xo`NUCUS;`0&Ic6Nq4qJTpzgf?JQy<d)oeegOqL6?cR|l#+mqCZM`{w9I9VvJZ@jfL&G*qn?5FPQo0ejd}%F+Zfm|8gsra8IbCo=1ViaQ%qNU7X~*}PaVONiEEP^Xqvfij9#No&Llz6-ZuCXe15}eimyHevU0eMvwbPc6ug%<yUIvN;t7-%!7W4mg@+awYM*k{-oVp{<(wegjU(f|j#oI%;If}?$(=A<TBM>Qm}i(*ib<A0Vq2HU4rIb8^3dZ29pz}ctHMi?_CHM13DXxUi$}d6l)5@|Q!!a-;w*IqR}6^Soac7B$Y|w?jv#cXYxh^W8-_en`{ctSPitVh$h&yWd;jv7AFTN#>YW{WY<GuQcZZmeo5NoqR+-Zn4uCm4Th2R2D<=`0+mhYi!S=<k5E`R>SH8~G3Vlt^mxm9v%w-?Ve_-rTg;0V5Ech7}I1%sF2#c2`t9inKBiRq*%-CI=f%XY@G`0TZ6DNQ*wBS}gHtNX!3!CNgJ<2_z!=tVVdNa=rBL+$ty58>YoU4e9?TIXrTy(em6t516ZWO22uPhffshOi;WCYcP#@-{Ld0vKG(l37=c`jWSiB+i$2~o(3l%u(yRWptdxR>Jy41d~fzbt;&$+g~NzcL1=vqT|aEi`ALOJCY=Z=et55&jGTlm;!cep6l-*DD1zxk4S9Mw1ZUiFSt@FLfR8G9yIwGd?%q;k47+)L96DlU%+cn7<Unx47ZK5f7c&uhWBbkRb1<7ExeYXeq5P9*ug(>)LJ9?8$b~f=#~k0@RcanZ_lzNLD4$kfHh9ywaK8{pWh2mAaRJct4H-8Umpwm%`7Qd=h9@Jn*^E71;kn+8zl_nj$-M5Sr+(@n8zcc1H5fk0rgMMSy>#Y*yo1zN2$%F-?AdGxKPZ#!Io`il)kD5{YS?LIX4n@d<22G#kV}5=U+(3_8<}NDhy0s3w7Ysv)1mV5$O@OwAoP77x`1AyO&Pu}pU?&WS3w?zRVyvoB?L6OIs^D)@xAB19s}v^Ln3URbnapyR@2v#px9zs;`OH6eY|4K?neL%<^<_-Y`BR*|dCnzYUyoG#20!?Yy+x`hSffl)U>rLNEj7dNkz8Z0Me?+OW!riLcJW3^>av%(y^Wiq#)V<DJ%ntg!hQgXBbO;lKIrVIDgT9rGSCd>wBUgOIaJ1AM4#6#Gb_;69#dGD5}lkF-0(y+0Fit^Hhbv_VNAU@>DCz#!5wOcvtLk;khIFCD+k)k8F)(ulkkl4BRpZDBpu+%;WIMcw_(uu8i&RrnM8JW|3#-6>s{3Fz=RjHR@kg<jnSCBRx=YClgeeoOQhS{`!0}9uj?NqXIKsSt?L2*7OKW2(7WT}g=YLa`#EbhqMdiv@9Mb+3)IYC>eaG;knPT_SW$HU{LkmHlXM4LId)f8KQ!C|ReGI&;~3=6SimV>Uvi}9;N=+$F%H<HR-AnMx+wR%h-L?nAdm(*C<PRSV>>sZ%R5hPhL)I_HB@^5xM_^IFI_bU_Q64=7^DOcG92XivagU3xMkiN6vM3I63@Uik?$VwqHAY~J|bznwgTQ{_x!<fj{oyJZ})bRIA@rW0;-tShexZ>{`;PycU$RO+0kY8^4l|1kY&sDY4)iO?Zn50F<NM@x8AS<_spCpFu4MATe?6%%!hCs>ha$f0GxS<v1Vc&hnut3E+JP9CflcRwo`rxPqT4Zroqby_E3}W=b>#ib1&H#0r2D{~(v&7qZ_087+1B8$0eTsClz*T`muYhM<U)4DnlTik)Ce|F8(ji9oQ|Y=a(bY}i27GNcUz>CeWzU~;MhCT31Xw=5ryNzPB~%C{i?!2*LZS)2&R^Huj%r5{ZI`96Ij43VA5<Vn07q{zY>fRnnBiZe!(^tQJAu4j_Ouh7QMn{E&-d8e;DQ<{-e^ttfL(?PcF#hMCd$L2A`~)89*R#vQ+cU2zQir6-OmRluQ*7afB>2sDQYR<r<-CNKq`BdulxcIR%jgp;Z}mK;wul@Bq7a4kfgA;1l2?7HqQYXW5jlL)CThC<({tE1>bn!{j}s|q=jS=$fuIO_a^ETFN!X3AEzQkr6@*pqmUAcNL;9MjdOGtnU)jW?%!VuU=m>?88=J2dy<C>fyHZ@ctxM5;uTBAL+ItSJG;};3_pm)Nt?HjhQF#I6&x(52k-RvfCc=MG7#Ds<?H@{D?Qbkc{YHgf-4?Mi0&p6TGf9ey|4aF*l^;#dP5z~LLifFEO2sX7~6pR`N3tOO>me<yE!5=MDzrGDh8PRLG<q;=j+$)Ddd3#6=D}KB{3aC1ofGGl$i?9*A}s!dwdj8qI$GC#^j@np8$X*u!tqO+b;NGj1F<QzF2na{}o0YQ=q{fIe$~aEP^`>@n@_PW(ij3`H}AfQ~>@OR3aS>F2@BDe_S}70n4;GBOD_<L!K-rfSq2@D|zd9#JU%|pOo(o{$PaP8!Rxmc~tN|Rq^PW-;QSgtxr;okCUmPk#fb9`cmk^v29u<hl}Wn$uM%31R}aih%^ug^uH$jXp+Fbu*jPsDw;vf1dE5TkiybKcrs2SfGcup{ZY{kN)7Xrs7weBI|{38*kgbfT>LBg`pMJ|b~RaO=-L?i6ODpyw`{he7z==EA#$oCb_~t+)UI#POw$51J;=1N0`x>mq-|8D+GTuK-&q+sKuL*QKI$=oO%+^vTnC$cl?p|m9Md0K4hat^S-77esmp|@WgMYGh-lB>mI9m7)=H^w5|zf$sQ9L#kRzf|)K3UEV9pBI=V?5r+C5U`vwFp?jhCho8SjM<i%6c8X>5b^ty($8H4V(eGsb~_ZGReH!y<Q93$$uo94r@^1iX$YUUsAZt=XZ3bsp9yAC}2Qi>UeT?kek9qySeOko&dSf}Usosx6Pim<2mwaqj}&9sqXxn@4|w`TkvA5aU6WW)k{em>x{TARwb&UfNsf^NzY`zZJp@*_J$icpY_4)B05u+g&Dr-v={wo7PSWPdYpIEyV7jfm#6`wf(58C4#>1)<nFTjAvKr?P+F%F4Gu(<FXic8vccoV2hg2T#rDNU*_2n8}1io$0S$NmVmmzvr*D`qw<tG6N+qGIG#qnDfN9$ZW*VDi7^4n2USK0gaEESrSryN5m7FIOL&&yLZ!HPFyoH*dL+jTIL%8z)d57}GkFW=73mByi4P_#9=ECZk`*CSqc=EG+F--rPRzaB!~A;LG4Dt(pIghCmru|N<mH1K3KN>$X=0`KAi0Xs8+Ma5<HM-_qMey594>F>XoGw^7{5LYo4YF9_jW&9Z&RhY!Twpdu4d8O$1Y&Fapr2N7u&*WMBnwXf8?=nqP@oM06)|K#GuYspnli8y$TQx3Lz_#!m;0Qs{CtAY5o*tM{@<ur@{u+7yCJhrEeM?KUJ08HWzv8`zo$fA_gRMnFk2hXaIJ+5(f_0d!@N`{G)j|>LeETUb6=zFjrq<TatgF5aJ0PIBLS#;tWw~PGQ;>Q2}i;|B7n%*{8wBaSXkFn;x_T`|OKfU%+sU=3yAEYIS#Pi8(P{L_PK_Yt#}kstMeL_DL3A@0YH1VrCH&Q)VDj5+0G6^eW~b9KxLk?rvsH0p?mme2i^WOG}V}t!v~WqvuFaM{7_{qJeUPdVIvdj#vp&lt=o_+7-H&bfFy}N}!&M3jtNZYIKfBb!#N4lJm?4T!n{B7c0R04U0Q$Y+$~GQ{(AC>Id&jG3FftnZ2m;@o=7lNVl1o^{;GkEW~WLc`<IC<fIFg8DAbG=bQWBC$%X$5?ptunT3^~7W+WQ@T0BB*4x+XBv|R-%w*zahLx$OLnD4!8vXK7Nw|zT;JaO=HcDOMRLx2usFP0Q%ntapH`OK2tHF<{dbY88DU<PZs`}+bba$aacKdel$49+q=mr2}gv?kSW@_4mheN(^K~|<un>;eK*+B=rN>WlaF5eWPP=BNvTs6n3yKOE8@W4VoVRVunShkB2ajX+~a#|iZus?pgAz~DB^N%9E=r#`_Piy~3{tEGKlu9=B(^HH?m{tj64!wFZS}X#E5Zz<1CpDYB#`n5>K*s+?{^+$gi)!}|Gs;{4dmD?`bYbuGhJo=)piHwy5>tO*uT^+=ka%M#4jp`yTIMh#&nHEXG946Mh{Y=iHDT#@F4z~P>)JmWR99b;>76Yn+Wbddw0q26WElM`4cB_Owq_!2Ru`#y9G46<p!!8o340SXZx&6$$>qR`1}}}ySpWg$R#}-pSJgjFMjStWKi{Jqu=(4^(gooO)W6r~htrwm0oR?LU?|6l5hI;?RmQjnof->EPCqHBa_-O_a^ynNO>4=6%fW_T^~rKLl$l3E)?iI2Qf$Z+YBX{j1jKI!;?t60`?=5dJglFWqT5C@u3TWqBrR+r@Cii_UpeA!YY;GFTUf&22{k}fpC$Q6YTQR_HMbp3EnkVc_lq8a;9dx<R_y1d0<;tCMr@03vY;(+zz`&;jQEncp9|`l&WJ=!D>cuTJDF6GKgbH5S@&^5ZKbn^>B50~=|;(0nG`^U&1UN*ju_nIbxgLF)HnLgG3!XYIw2WIV~F7OT1KUT9Sns(U-cq$*h-dQPob5^Uq=fxEMZ!m<Whjn!3vWdmvU6I*$g6S9&ftul?3LdIZHmuoUiuvefydsgLZ;P_ei_9rg%oP@Dnn9gmig-btifMrcPK1f=_YIwSXn8E<5P4KaRRmBehvIgGrt>)exU!1@!=~QM@bV^^eO@(#(b}m0JgOl<2P@=hjwFw~E`;06UB!c@~u`s^or0hj0`GcA(9SYusCve;vvzy<+f_sPZnxZ?^nzUG8FBHY(T+7S&1%RkNvPWu~siJ0l#(Xa}M|ExM1pF)j>=hr+`hHxQ)Yu_I?PP>^tyTBGF1Ig|?beV~CbwvR#79yXj1%HpDXmZ3e-ceMftlO5VWV;@nlid?hQp2qNYH<HU@wYM}1<_hb&EO!J4hNbQ@n_eyo_Nd8?(QTZP8+D>c(01^4TM)z9d_1eU00`AiZX|+z<L1ac+Dne@oR~#gojKgt1hGpdyqQ!Uu5@Wg^ev<!sl_Mbp%A4m%@Oh9usJc{`J2lr${p3Cm6FdYQ*3H2eTK=6zUdz+x6qcXRhA|_a7lnp^`Pq$zmhl?2(WJ1P2n&Uoc(1w(?Zc>XUWRrWBDbqY|2O0^_n&s@n{X~>exdVoE2&-CCc?RdUs=%-IR!5-{X)>+O*g0Hva!*+*iPc?ifpTHmD}W@){9ou(04gA_k}wEl~7l&mp_L@__N5PpYHI&UHyP6KHjXgffrIa-AeHIa;Ic6jOFlSj~OPM(ou#cwYM{I8o|)+cGh;e2i8F`0RQ{pbqot9Ii~L2yPN42sco<BlNg;PDN5K9PBGT$Az+v%m^Tz7D#OTYh91eSDGJrKc4(9o?<@xhQPw*%IK>Oa_HgsKe=#eqDV~kc1bA{G*JJ+3L$e~t|1&X8F@iA*BUIs2H3Vlgw5{6{3Z-n!9pQ0T|XHn9~Rv_I0Qs;Bvk|anDHLx1WZ_sgrULZa2m-kizrfw*`Hjy3L+Ax0y79Y8IT9I!y?4l`TY0A4ElFjgUfkZT;6NkGiPN4`RYudvA80BLeY46@&flI_(=;q3mta%ibURwt&o#wb`~kuGXx25RTwI<SUPiFZBTfr^{xPJ|K&^>?+D19Ll4McRG(>zGplYIZl6ULdzQgRnQun9P_)$R<5{hdlW;mla8rA=7T|w@;=?PsT~`bVM26bPve5>yu9~Zo6U9HwS;>FGEMYf#Sz?;Xw&n0*dD4F`YU_GWi4RjOf8phJYNE*6;#&_ujUJwCqKwT2u2#b@^A9&|;GJ3kcQt`SJk*sqPh4kYTes}c4Oa+~+l!h-Q&fEv4YksQPPtGV?QB%jg*`$+$nbKPrZPn_kn5&ea+efAYA&@*Y!)JhMf7TDN!khKF>~Q}Ma<5Q+n6ooQ1)D7Sd#6FArr^MyMIiv*qYV=_++#sz{E*@0z>?r-{Gd9F?M4KYMQuWPnBqXq@}t5hAC9ZybJ*<e(Xm&7UdEVO$A0b+a{5?<a0zvwW3D+XnQavw3OiiEm-3W!x4@*EB-LoGp1&NVAOV)7JDEhJ|N$bDlnMW+oZav`Yk=^KMXNghBP?L1_l8LK<bCmshskh;4rR^cx<}JOjDP$N~8?1GkN_Qo07t8`9pvP75r_^SnBZH6!3q+SSf75Zr(plB%`a`0~{pmKCTBN^&Kt1tXtkRo&b^4_WB!CJntnlxI$`;;fcBXjnQ!Czd?!vvME|E=)fyq^YSxEdyMR$-`$aiq-i-k*kiphTS~=5iPA%Z@uBNw?LgqPLRswa%ud(@C0Gj_M<N69cSROT6_%%F_NHTQ0Z@R9lqJ%9)7$Z%*$V+98@LM{=~5|6yF#kcGge~qw>Mq=18SqC&AaQgU^W?SXO1PSdJ`Ffp)qz1zXLTGcGj_}ROAx{kW}seJ$-W&Cleiy55M-ydvVYQ?x7In5aKc*K9M2#5y^}qg8sZ`ePTgx{!!rwJQY+qZK6r6QR|ZfFklC|i7J^N!Jj8Hh5M1xc>t6Y6xu>`;{lRzp<-v9x!_Bb#UxVz91(ac#SWkoqP9>7Hs#k*LxIE|+wbx+_%v(u*r|s)erLE3t?obJ>w9WHsoky<SHep|W`Hy%fWFb|gb?Fkrvt$Y>7Ph+yyOlJLsEE<PZ7I!cje%}aaOqADNvt+F)!6rs>}pb$EvRccG(0Af$)6D&8&iW6YR))sQ(LN910o9aSGmVz|<4?hV=geCR5W$@RzfodV+j9+dQz|v}kz`fX2P_Uc?zjkJ2xHZ#*dtXGJx*J-4mbP@TP`6i(R}rETPSmov)mwW@`$_KI6=om{%=H!mwjC0k;-IjhsA+2seqf%J-HzQYw-6~hD}TiB_pAefB?=}$4_BG>};YX%ilwVQp0Yz8g%sDi(DWQemkHrtXyGmV-q92XBu>S@=7MpXtouPI~;;%MoWN5x`9>l>0CU%7QxpR+u_WIIFob)W`P>)k?mMK%WfW=*qjS>p)24k~G`x)7d;)8sKFxFh(W*TK;+kTkQ2q}^tt{TUVcwmP7(eD;@&UZmt``2m(ssD=u;k0T1U)W19)j}7m@OYw3HGnp7A%eh`mZbEk@xf&ji<0PT?|3vY#_fHDUA<D7IGYV*LAd>gJW|<%UO_-CfJ%s#kKn7+~n^c8Hb0+B9i58fnho4*<&DRriHA336rV<rL+1QJDsONXAd0^83Wem7lHWcpbN(Av$JyD=XI5S7&Y}A1ov2CZlSXBfM4~0A_76A&6_f<C-vzRvMYeVwqJ)pOY3L&gsaR#v0qDnhlO7r79N5aqak$r=`InKgGftyQR%Pf2W(lu|=$GvJ9OhqiwIl4kXMZ4IGV!kpO6RI{Z0-%{}0Obn*3-l&d1J0H?+Z+R(i0LDto2+8mgixUe$PP(Kc3Kpp2$)E%Jb*V#;8k||wPU?{60RGxr??Mlz0wg|zmYFRT@iOaehVO&ipH6C1J7GRQym+Rh`Ar;@y?^~E96Y|%e1}Fyr)aC_oihKiauWTZm^os*T-2Ll$gEXkzd2l;_?ZIBbnwbUnJPCOmnD?#PH9d2Oi!^L*sCH+JV^7vV|ql!AXLZ#<6D0V^l6KTaT(Y$m0Ud5S1u;q+9pB92@Rp)1rH!qlY2zAiW7dr94XUv(EG?#IOZLO!p66f1<yoQcju-)Dwi2Ixe=S8xAS6uG(@vT`MJ^g%*oa60<ZN9Qg*##+ky!ZXg%OeZhaCRw7vo7miBLEA*HeiV^2_c_|=qg!}SirDy|PbO!!Ip~~q_ljqblI|2ICxL%#;dOS%ES||48Y3rNvRs;GVT~nIE6cu;Xjf~6Y!foqJy#^7`qoZJe&x;Z(I@K9jK>Cm;Z&Tmk3!rp|Jfi09q2O5bp*^W7i%vZ0YAsq<)U27A8?N3$^7IHtF1Lg;Ywd9))(zmd#gRJQ9mNOQALf}wSP)=N9^xLGuCH$B$mLx#{U*ZDV&NGhOO*cI>s}Pqn%;Ot-%Vs|$<RRAbkIlk2+0vOw!AVp4Xsvbqe*)^{+gbYOuI^m^Vmji5cU+*`|naL=M9P-^O!p;N2M<sI4LO%*jN-tMk0b45K-@Ib!c3a<QtB|UFs=oV%-=q(R49X6Ujliq7K&=nhTuR2%oxU5V`g^lG8Di7y?<5EBa#WizkgFb+s0c2+s|7(=4*2dRfqvB0G(L;?YazeA2ubb9i_gF%YNj6$(C&dNRMOOcoN|0y*y|3nO$=!~Q;p=|jQ{DemL2u5xKUT$rx}k93a-&4teuhKX-=T6=6mm-QBmG8^>nq@N?)oZGhh>^ovR4{FIHbr8b?@v`A{7x^&gXS5RSHlHGOFiWJAq$CmfNvv9QJoNeBK)Hj)jnWlN$UTzjDsUnATk72VAlQG)noX}l$B0*glcJn6wt>4gr``g_eN_s?Ko0_@O8_eusNmn*kpJEwt63>Ue#Q%~uxQInmcI?HNH3}cB*<|>B>mU?>?{Z{`+Ym!o<{nRE`FY>m@h>$$1V=wMJPM$5<xq+6YedgcyZWWmoMi!dk<}VUeTf?YF81JY#e?R8Wa_u1TK2_#$*&$xZE-CNheI`SO>)9&<y84jFkY_SyZE@J~*_xhPtJvmRcMsNe|Yd%Dq~z+e4Cu&-n1o@CAi6?RI0g&=RWZr&+$y#1eCAVCWZd$J;LkLpJyZyU#X0c!`M-3w?`KkyU;L=jC2JH%0R*R{;#+2?56G7`*}_gp6B8+EF#<CFW!kAIYFanEl6OsK_4`oK&!Bd4dbCqA0>8)&6<;y^3+;{)<ov7}{UkQn8ap=a<5DG_;YlBkyDS+}VgjC{;fU2?C*+$!ZMul|IhTBG(KyZoM?D76Si*zdjVZ2p={EE|kWg--c<V3W7v~>JSFey8ff&fQSy1(BCQN^E$+=Sg<rb-k?VfR*Z#A<{?zohP*EgT#+=lus=fIBi2&qOjQowNjuS6v*aI3Xt!GZ?{c%KEC|8_J~_j!h%$|c)Ak@KrP;yP!0J>Ebr+oI9|lobJB`{SSq5lhMugnQMc&DelusHn^O4+|@`uWOuU9FcT%Le`xq{QWZC?p!nwVYHhGnSlRtk7EedB|i4NT2#t-0n~)Q+s(JTzG9W9d<NzxUDG1M!lwRvf6_@AsI3ej%$s`;Nn?s0^1DTSy;M4OwE6&C9}i;YOb)d$0@f?MX184+QiFxF{JEhc(ET{IE#(eP#`sFqsmvD1m%>6|p=*)FR0Tm!Wpuhm@6zxszzodjp_rqfnwwQV5h?)rXMFF$V8|=yoQFfC2zWJ*ITZ0OJ0f1tAA>SAE=vsRJF!;;$B4kb3?`_`){2n~$pvkr)A~mxJF95W5Ds1U=552!9eOyiva0j=bA+{QIx<9fhqR=u&A1QbWfq-8}H1uyRcnFLu>P2!=>Dk5iGW@f6tLMUGv6n2s0GEn(y%wNS=dUmLbrHmtM72#~E$W?snO`gGGH=DcC63X>nJaOf``0rJRk{3hAe2av{bV5Hizj7E<4GnlRW8wXZc`ez^<?_>32d1NDqgRY=6@Od=9D*-}8RZ$PRH#MRpa=EaiU7A`8x#TmCO<emg8{bjEJHa{^VdcV5Y%B22LZ4j^nja4_9VM^S<E<gxOPU|nwf2Q#Y)NS;&oaYl;9pn}>5^xGtFVPKUfEe)Cvs^MUd1n!Qv@cKAV(ooe^*LSMms<V?k_7DhJ|gF-x_wc<0Tiu$JzD!vP<}6Zz#t<aO>Jafzt=#4xCM+V4-_ne`ObYow%RNLgv(89$P@T4UTB$FYUkn8e)ff?8Tl)AWh6Bqm15Wy?u7<8(OCX;b8Yx^5uslG4@remRDat4CK4QZC*0n!ve~aeD~vB`$rLZh5yP`L%+R#bc!TTKIa5bOv5Y%Ne~4%eY(=YGsNW&s3-`y1`cO>T5E=C(1r#XI<G{AI)E2d2Za{un?4{d)EtKO!!W*%^9KciNdQv9W<?{-Ddj=X-y5zP8-`xR$)W@)ZE3cz5Jbv09V8msonQMR7cOcm>^DYvv7tKSig^D#WizCPANesL9=Zu|;?^_@L<8A{87jw|n~W!hHX}-pLEiT>b|!xPmh_+DABm{++mj}~lH30}e46`|?Z*Gbg>in3Y5U7Qoi#XGEokgnLiUX3!aO?D&L?yPLV2>a{=HOaN2k$QY^^rUDwEz(8simfItOco)b&BCmHw9iUQtq6x)o_gq1BD+Axc4-SNQT#r?fiumI!s&XkRbVkCM5ZNACw8L+|rdlz6>FDq6OuEcCQ|Wnp|bWXtQLag&psjwqs6j@kFEMtS)ZgKbwkDqdTU;>R7Vx~Jz)@tLNRu>wWiIA;FP-s;F9SH8Jl2`*fLN+^_m9^Ey_Zj8^US6NI{t2S1m;NR!crp$mbfBdX4%j+25pijRI>h?=U89Ei20r7+v6om0S7@!}>^<}aEaG=ZmF9&H_iLTVqhSOUs9=#)MuMO@u?wLt=@~lPhv6jS8o}Q|Zm_w7&cE6FY3NuW@5;x9JnC5iArSy*U#ZdHiN5;(n^GG3Jtik8|4S7h|x?SwXLZ*{)Ts95`x&tq*Yb_~pP?4<Y&zQFIAA`dH@jv|PMQx4X1(obLh)7I$C)bT*c{M!}^j;8qi#T5x(u4(j0JFF8)$QH4H>tfSJMT+uUnWjEb}^h7G*c=)Y#c0k^o(lhbj8bTaHRN*G4j-Cd64FEd*BHM5x!t&iMj$QgS?P0loPiUF>wn&VbHIZ=1-i$^u+zco<K9;woq@&%LDMGkB(+CpEgkjVPMPpA2rTP<FmJNf?|7M)Gpg5jlHP|!U+)pJj;8;l6N&v@jJLY?J5Q+13~})O4j^-o`qlBOsr%#9|LQW)TiH?P4lb#Mwi-Ja)_1_^A!)ER^c|6I(brI3#XdDP@h-0M(^KpGlLj|RcXk!2x%phjeYX+E?#__*I#^9PRmyyv&1Lm!4Iq(!i6!x7xbXm|9tPs5T@t*ERXarTQ3y+y%WySELXFRT6QrjIe+8yGcCWxV$IDa<yOJ`b3^RHXq}gRO?yvln0}fHxhI`mB}s7GiW3j@`=IagNy9J?zpR;{vv(yCqhN~PZwfyU1@<6kMd0?}ozAkoGXp1c;CL26IQ#tCJ`eg#!FwRVrd+9sbX#ZNt2(uH)DU*oFfy9N*XZoBjo~D3T|<~Qb4d|t8<?$)RuaM%%LHNSJa}o5%2jzSd0YuJubKq*wo8>pYM=BKBsjsQp>A%rCJ+(}xJ4W6qTXlN|0@>z7}Qvt$x9Ok*rZLtU;^AG!W_?itQ;y*>3dBHC372$#($%A8a0yY#O=HN7@|F@*Oe4{h?Ur2i!6T5X9xFqZca`e>bXh4Km$if4g5)@y~=T2z+C#Lh)G4wk|+~p1zE%A2nTX3uEdapF?}S0%7l~<;knuNL1N_u|Ah2FQR!0xBAn}+71Xk^V2MN>=(z$@^f3N-%w+jhs5wbRs6e&VT6gYmH>3s3bM9BT+r!4luoIiU5^Qy)5z{%}4=x?F7TBJJGV1~RtA>%$Mr3DI59mLU;=RDt8<R(zc9EGo#LUlVw4}>i)R(4p9(`?6e){UZ5}D(;aAF%$=c<`1zN`Jc<uNWx^+50wWk9NWzZd>98rO;-bp-~M-{uc+yVAJO1Y5*^?XVi$M%nl3-MNyYXtEBCXzS>rq#SLa#&e$9Yrf!z65Nin76%M@GZLxmoJ2sRT28YnIw(i{RYn}B3MB$SKAfDJag*&ni$igu6@Is9MZKG)8D51I2p|bEsKOHB(~A$F8R6qVsY@JGK`yh++#OhX<_;}jUZoYowgI99C}6Isk-L(e*pt198vodf-1up5BD;R95699x!)3G)4+d8rN3oue;)SpADB|lj<B61k0oa(rYu)l(uBf)9IOzV4BCmubQ{XToVTxzcB8LWMYsY^=S4b>vqIQf+KB&hY_JR;aJuNsB8;B+>GgN<Vke+(;N;$dUs!u;5qp=C~q@BmYE5>kB5Yl6M=f|SQSJZjp=Iz6K>E^T*Sgcd2OrUfun!NmvjWWnh^|X*yjSE7)PxqT68CR&7YN`P(&Ola$gJeKm=YfAw_2@SfG_mOHo9wz&mrd#DjDWH}Pj^L6$4?QIK!+^n45H0KwHTJ9cR%1><>nWSCh?(9i5vy<ZDn9LZPC^--9XECtS*5?{{@Qfk8eDb2WcByB#+-B`N#NiqkX4#2GN|T|1MZ#0+A78{f+@q$<Y<M<%D|F%MlrRoV0h(1#NvQQN33t^AnkS2;~Jn+*OLa1_%%q9<KK0gFHe*ofv1$-9ca<vgViZ!zj;w(GMJ(A%#OO1(F6+Ju$aVgegXk>kp_UdK6h}_(O;Xf`*-kF*tV}c_7#B2QCmVMd>YsV=B#To(j9R;*h>1XNsH4VX#4ffm<h~0yxm!oKQeh?&CDf9cNKvX4y#XxsLZ0r2P^!k8&=%X?k>nldPd5E<6J?XdiMK1A0^3z%gk?{W6mnLQ9wxdB_ZxnH)S5N48oeaoR;-0Gf^OJGRwS;DA6$dQ~ut(;_lao%1ze{w965d3lqz#QbxUHX4nBxQeeklA^!1sNw|M!W^7O7;cSB-@z967nAHk?iWuY-sOp28115@;j^#rl$P*I(ca<k<YH(Kom18D6!|i$!J#u@SQYIgU$*IC3)wG(zE#n&nmZ_KN#PAd^Pp-)=p>Yl8p_gZ2IiZj9f*T47zBC*#u(Vv;(>`H&5J&Wk~HeJq?JeJGIm<xn(Kq=#3?zieei$ZywZn`@&A>EN$5?~&XKdKJR8Yn7U@d2(R*@*RKdlW6~M48SLtzLm*uw29W(P(hiDZ}<a6DpOIN+6!(`hET+l78yi?}bUJ#2Gaj03w&A_Ts!riOW^s}C%?xtzgGc#R~v=~|Q>CBP0U>tRSHuI;P%`0&KIAAh3G6`U;aFr?MgW-S-jj>@%OAFtL?hmsyo!S7=%eOpBs@QrA_yaJ$X9f>qeAdBgRJQ*IalY;{hsdt=r3eSec)mhHKJT)UR;~fU8sz>^i3N}9{UDm>az|21h}kGzZ9u=~=josFo@e>GpZPA-mn9>=wYTRF1=RWBrWTEDoc|I*8GI`fc*rUv4P6(-FI3E>i#7H$j0c?&XedtPsTXnhOEc_38Cp6xv7_jwI#{&}pqtF$*I7h2Mlo9DXIWU~3=XM1Ji6UMrJpQSOgD1`%vr#;Y;h(rcB`u((94l|h+_~Q3GtbjE7jOw8al250-&VhC$lZ@474pwU4A%Aa&iBo<cd5}R%;CcgCPsm?0)(3Ak#KH^=KS`BU_6~$`w-U`J?AoYXsKWxeC$9v^I|2S*r05N!dZt_J|oCy=kC7(<Z^&i-5L9mLUw{h>N)ym1N4i85-&o4kPx71*VYc^dDysq_D&|H94v*o#n|it99rbMX`eOb+06XL1?gj$AY6hRM^ZiF>_}SAbRF(Sly~9P4J1ls@Y?SB<3Ql+=xG5wDAxYGl=E;iSoqlf*E|@^eI7(Mb6h+tc-XGix)5~=T=hH#2h5y`;g)A@-Fl=?(Lk&l5IJphoX>d$Z%4&FT)KM@z#bk%Dk{K?Ag1)sVzvW#X7layb7m<@X_!XdNJ9>vU>C&KJmPE{Zv{l;OQ(k(94dmn!OIi&FK7P)fh)yo-tG~!PV2yaOB1I4#Ovyo<Cez?wcGCKxS;Vzxs?4$hr&@Oc6o@hW3|~LU~^|3UbflDsgmoAE*?fe`PXA@sg^8<5&A_VtSeQ{>(C2oOI_!_-#-VvOF@mmJWXg5S<`fR{k7Bla+8n7&K#tEA~ywN^7=KjT|SE1UG|nKg-ieBcY!MN~0ixVyE-dtPpSp^60);hM@>9ML;b`$w0FnA=}x+4(aHC7N?A#4VPA)WTHy=`J;i3(>@=>kuUlsi3G?xj*7LN2XPzr(i^?Mon$M1F^IGCNMsM0Crh6HYcx8;(&A38cX!U;pGWeU_&SEV&{Za3i<z6&aB#hXQ|aEap=VPW`Rn*8L@sm>P`H>A#03|-=^<cPQ;L9Y9|c}d@qC|(qY7r!O~7{)_NDXqu>)_dGos|<zO4jSMCM<8jtHY^=SoGRyG>xupWTkiA%<M^ov6bs-+txBqGAHycK<g5c@56R@Gk?_RwpK%Y<`VNcA(L@_1Gsj659k5x;V4g=s)F;MOF)uwY&RGed#0`8}D)*Y3s{&S&$%RSxzrr!Rx=9XB8-cpcOfPm}q(P;0lYiK6BY(<yBf<k1QK>M7|eE;gRfi-<@Mn0^SB=N|k>AgJ!!%cgkH}=hog%g_fIv<PFu<EOI`h!_LwYb(YtB8OQ7?G2p9r<<Gm%ocacLABRvpO1!fLDfmi&`Yf<>=t<qH9sTEM#3u`qML{8^4YbW=$8s@pRTI9Ap^kd$37xG_iJaGe6qZ$lhK5F<4z_!39V`c_eO=KQWq}l=iI%SMnCy-1*F!!P135%u>c(MG?AS6Q9Fc<X=ad#=OtWYzWNVQ5r|Ic(rS6F4i5l9kqIEe^4*`t0J*Q*@{w4pFQti?vpZg^Oi4j3iZ0<)liwI7(gMc0kwTWio5Z=!Nr(F5tcD2L>B_^AQ*)kAX`!2LZ-w6t-+ehh1DE7JmtasKs?K=j*MpIw#n|l=c*3Nm5IerefRKR?ssDRodL&d8F)%{(oH-!TPD`fHP8rR&Eblp*jWk#`FX9D3Qz;!;ECk2~vEw@0j&YG&+9yxiSW+NUR6A@`c>o4K=UTw)yB(aJ(coiUA2?nSL%0*sQKtpF+|03P$wegT3b#E4W8WKW`=l<5fmJ0;tE1VlI0_q<3v$gaK@>not8D-wrk4q0@3855wCnDJ5LKv)>x!4Zh3-X4c3!I^)k5ff{>~)KXJbEyCzq9S~)P(z;i>yRqtp(6{T;njjg%_aEI;5`rR?bqPWo5^Un?UYv;!HRwwc79VY<`e#cEEn1(4y;RMW{su5(*yzb$9_r(w&~U#;{bE{wFsq_%i`muzBF;d-8}mu+<sH$SJ>A_z_grJVL`oh`HyM(JuMnLd{`em}$YGPR<D>%aM49RR4;3m((^|&sjM3t56}9?+bBm$sX(Q2h2zcZp_VSBpH<ZEBUrw+=M&siXsbSrLu8g+@l#xaW{gh#}O_zHK7mM5(sSL|Lw{=`%*GVUO5MV5gFtFPk-O<-=ra%K<lyr70gw1L>+MW<^L^^Q;C-@8vC0(my|I`(!N}63<EDl<7UPwLZWNzTX*W{=kJ;`S0>5G&1_@TOH>HMRna(c<#1+sMz<LIvGB}SdB#yGSnu?5&?;bnjX2R?WWOvz<gSWq2-feH&*K*|$PNG&xT|x6>U0mq`Z;!i5@iMBNvzXth+$NptEJd)_#As;!h|QjGq#|t+E?C)mwmiM;)4KL`tbGCyz`g1X*4QOLI~-g-KNX2z<h@s7_A9apg1bLDh$IC1f9LiCj}Xb!8Kke3B5#c$gk+;MPR1}$U1p}J$ms*=IcAdnf?t0Yq$Fa_fqL&(krc3Qo|f(mr`Fed4-9x@ZGlD3zSs?SZ+sP_!4cL;2nudM4TQ_sNPT%XlT;?^n{UrBxX*7!AGhd_X2vkAH(Q31k-~;T88(S@V>~0vN$)7N>Mj3iCo`+pHc4MwkbErV{-;kZH|0CdFyjVUgK)=>F3Cqg5Ga$=h@DayWl)`1LGr=RC3<8ukTGj4*%7OotRKs!;s`MsY>fbDf(*vpG7Cxe4FCKI%A#;vcgV2MN-7T7WwMbWe6{JL6U_oN&^*j_1Ha9W^U;89d&JJJebRfX1Z0rcNd%*mpF!<!YKy_T7fw&I!%pWcjz<@mKa%6fozW{#@Vv>U6^Dld`13<atj17Yt|tgf4t`oryFBVF;ux<fU_rAZFlyoQsz{EY9mdylw+D*+0t*-(E4rNKPs18u)tK)Vhlu)ox8#V!2~Td`Z&GrBeVWF&3qwSMZVwH(u)MCUc3R&_317C$gkidR8HV%t|fFSDe7Tv>Pe932bC*<B<5;$K_gJ<t4QxHp_EfnY9TZFCv_>4QgfWf4=G=IF-r7a9j9zxZD0D0+kMxaF!_B5PcBr7V#Q2~d3^ii`_>#%t!d<RS8WpC)mJBoRHaz!=uGMiH_+k&iYc1f9nIQfOkGaF8u32`Gu<=Cdshii9Na!7$}E42e4Qbap<2}+e1yxqcXqnGwhyRCSID#j#^FWX(PZqZUufCPbd0YCU?d*h%aq}j0A>PKu7A^-6F4VJQ_NE-j+5a5%z5(nyKPdH^QEoR@9&-+M)-IqH0|=PFY?x!6@$y17Z8l$0u`K4)KN)P{VD!wcr&42`*MeuYo0@ZMi3XYrk7>qYJFmtY-Thbw~USHO7&q#2HoNXD2MlPhGDA(n06XD7kv6Snh+MBr}xaz)C*>mUldjTeaF^xJWQBV(2jxC`05cl?FpqM0poC@B%bLUZthac3s;s!dn0;a61>TmHhqkUJQ}+Q1A{w`x@Zak^JO_)3RVtu{i&1hW&%)mQjOq=t(-Rdfl^iKmbj9J8QUfc-|c;eTSui597>G85fS;{-%E}Ocd}aeVzr160oDwJu)EA7uTOO)B{{+ehQk&KJ9*`cHnF8lWrwUA2$v~++}g{LAy)V?G%w4`-h8V#@&UHqpw!7{PkiSaiCx5bFg+A*)-IO{i_D`t^;rwL-Se+k1O_i?<dWt*z(A!5*K?K$i*OBq%$lN&vVi;r2v;FXp%%eE&10FZ%-Uzl<RTMs8T!?NNI|=2q8kAHAt%qZK_>lTksinps0Ikft4UcxJfbgOKt9PB9N90L^$*V<-6g7hV~q^#Mc((rKvs{Qck=i|UYrA+c!zYd5Z#3#mY1`dUOLAn(Q$zCI#P5HL{ivuvSYZg5Q@lyM6#jzkPFBV4L+Gc1BcZ1!r*KO?{oS&gX=h?hMvZjq|CW|?*ee<(rp-Ab1pe2buU^YK&P8t5OCnbt99u_189-+tdX$DfOB^5{ck)jn`h%v1G?!%%bSLF`Tnit1a7gVfV{M;?B4H_sP1n9T9Y!h<T2b9fbyeqnw=o+<;jJ98_|-yoKAZ|8;(acTCcU9eYGN$1#k@xp_QDH8z*qJCsvwOk-zz=eAStPEe5fRVA<7CWpKv%h|y#}fQ0<(q~m$Lt<)Ffr@)AuDm&KEXRFe;z*S)qPI}%NU+>%hjJ}S6bE!Q$+^hpC+RP|T;E*_NFw7x_8D^LP{UGfGf1suIIVic-Xk8I^ySUp>K)(^T`kQEL^f&Gj{mvTK0*%K#0%%daipuWp-kH){CL)p#1|@<q#zdHT0a^l{0&D_(PvrcrTg1&p+|4ny_>an=QM`6a759^3`Stx1=f|a;s;L36RKi^0t+HAuLzK#Do8!ajOXyE2wH9_(T$Qdbc1%4#VfMH>eOCGIuy(Zpx%b=Bo^w_Qv=D96@=|a78*8oG|5<7&D~1wX<6E6Jrgc*>hpY|lywl&}>y5p>Q_9Nfu!SqW@#FoD^P=-{W4|+c$3^S(B~@Zsl7r$6rV^)cRFss2Hks9?lBe4N&t9=oq;k4Oy<Liuv1fxI0cHDGsA~AjDe<X339qRDB$4FkaZlgV#~LFSVrbo+?$!IL>}pFXATZ>lYRY8|g^$4)x{oR1fh$4E#lJ4qFO$DT?;dr#oGq%gXJI0qcb~f1?z$S~?tI{g)hA4>leg4!_Dk61Qy)A!=7z9GZj@22w8<QBlf6wXHQm|tp57FrG-W4G)?g@x)3IJ-VV`XMw6pEkXUZD|PTtoarfsjS*WI%f9AkB-D)iy!kOV@A_+S8u4akNEq#}t?Cet9vG&JaI8as2|nR}{<{VI{1LN%*-E;|f{S`y_*Igha3v3_|D>uje$#^OWja70n9#RqL3&YG<ImAZR`;-^C?FMMHsxhvnNyj03P@!)>9O*Pn3O6O-De(ifTRDYhs4zWw2bzO_1l!INPp>W3khn!4hil#MkPN9~ssmypX;&a5)H5#lD$vLB%0V*q5+1ki4JH^a#%F&u4cM2?ph!cs{)snfiT-$eAhmtcIwdmoHd{4)Zy}d_T2r@*#!Nf75Nm-Ie)+1%=ZSFr~77CI00?twSm?*Jqq&=v^K?rIyTu?Dr5~T7N^B^<}lyKmO^*bLr{eDVM9&CqLo3mb2_yKL*APKXDeBfQUpf%`~eA%DRr(W5Pw&rHEu#5U7J6Mvbjs_b65Lc0?L@oO0wsPljo}@Aok*IasK!&q6*mBglnYUp9S$oMS7fK0vI;3zAaHkKdyK{G@I(LJ}3v_?v0!&n+G_B>-G@8gsx15Ds%9CA90K<mLDzR`%IFYB4;io*8Qt5PJ>E=wR336X0y_9M(Pj6Rgjjn<Ng6qQ%0>0m$nr>%D_jmocR{!*IRc%oJRqcN{XU9&P6!p)C`s6q(juIcvTYv_cI<%5k4A6oJBNt4hp9{u`ID@VHU!VR7O_7UXnLha3$_fkeF~;xzsI(;$A)hf>*oV;&i5xY_(-D!2DIcKIv13o$ZR{(n7U#EGZ`14kDHhS6;r_G1a5G+&R8skvgvy25y+Z(6_jQW}7B6pOxuVKeIki!?a4%*eRua6>l{<ZWNI(RKy<UZc5E0S>p#L7i!2>pw2od6;yr&i2APp~gsKK&K4TB8V+5?MDDFGYh5&W1Mq|JCChKeGQPvue0+B3qU93C9;Zg68<AR$PB`hY3N0~O2;7&2J#p>o&^I*1$|RYnUBPS}8j3L3l^0RxkVN9^#xD>|r^f)8w<X0Skn8%+6O52YOnri06xI+^m<>q#V->mKEWagIdlaB^`X5ypKySf&wjX(yKym~$srbc~4<7#0$Xi4{!Cid$J3p|D{67_3hwG)7dqNBq3rTUW}%unwV-*c!85>GY?+-|N@CPbcfKet)K)NqCqt%^f8+BS1nrMs$qxW6F-{LA@sAu>4|S*D1|ZXjG}pbszm?YVRDP7KOZ0h)0PM6o@R;mFuR}nlTG??#>}oq!d%F2CmEbRWWXM@L09PqcIX{tGQDtHjpU0SIn;Vg3z+*rFK^Rjhjb&OC`QfJ5JLG5C=?@vXzhSkKFN8914R&EytO7VBk~`l9<3L;mr1Mg;Sz9j#F|S&cFNCx?4-hDIa)%(IzllGs!Afk%%$>EmD)RsGUb?lwFXZ0){~`I8an>nfh;xf<pCkuVu(^_DnMoxvrvgt}$IThH=I@h+(qS;1Bn1St?p{R`sHV#s!ryb0Sah(>bI4mme#YF;)(TKBch4pw2r`jr4(-bIv$HRnFSg)%#C{n@;bG);rd7ewBac*AFJ=oL{ns0T8{w-PF55FPv^6-LUqxyRZxKM%CFoyrd`FrEHov(r#2(|KscsrWiJ=v+u@-ckk;><9i&U_tBQpWn1d%eUIO`PJPZvpT3h6#)^H3<1+etmyo;G2JMh?gYAahnC~{){LTM|=kMl|HwFnU=9QflOh4SWHlN5@J2oEl%E#BSyzQLBw!7Y#bHesm_@WrPf7g|MZr9Y6VU-eUvYc_PrDTs+{Q50IWgSNtC3GFq7wSNayDG%!`xaGWtaGMR%pP;}&XgOvxgOtLYeXWA$V`~H{DN<2^8!H;wp>54h~ngWuj1-g#waIWmVyD1Ct{^=9+ni>W@4pO^HW1TOrl?j?$~kPar8UN4&^k$hh@78b$>e^Z#WCoDkYAjv_eK@vM6slU(POr8I`=T`s(b`f?5Ap#R040KyS`3Ql&W^J7|5M9qu$aq1+IbOe)<fl<N}e{lyp+%dVyqHe#{f=sWpEjMOEQWI2+FCSjw@=tUJRSSdda)viSoH??}5RX)t08Ba(jZemWbd14}?DHxUqu?o9GK9EbZu&{tiYy>?o0WkpT2(m)jl^zI%_vm%>0xcq>LoO9B<Wd1a3LXFtsF7}1`W`>b4UUc%2_fQujfm#xju0Xy$94$Gd=)M(6J{0mHS%RZ9g^EVl%7Ens4yglK&s6g($Q#lkBvqop0PYSah*7ELPS-asshtQLF+Y9W<I~j`^rNL^GlA70&CN1UDks^QEHUt?%GZqv+M4ZbY4OwohP*}$r<I<cwN^;LK|=nyVoU0G$x*$j<IrkazE#><#{~q=ws2m=aZ*NrkMdnCy_w4UL_#MvoeZbUDKKOd;3d;!X$*wVa<ctbxPUDtWm6!qGwXa)mOzyz4w>WC#n2PZQJ)fWv#QqvU<gH#;5e{rb!e)pQpi$a-)^1;@s$=EgL^d*7{ZS{0Eyn$KvVUf8}>RpYIlrm9|s=;pZbwKDMenUj3!JSF>bxK6t`PA6A|JFL8JyiIUKfs3)0FAl(*ZVQJAZw9*bVB(>#{%$7${EgW2M_~ZvapG=+pw)|v1uFefw<m**ya=A{N@rYEB=rp}wYFd7wrncVblp4=-DOr<}H7=8m!u{{PoO#)G{B%mTG;d}`9EoEx`6a7-Vr>sra2_)t|5$U37c3%;pD9t@Jd?S0(RGtF*AB~?jQd^D!pfqK**bmtm^<O+iIis2{V1Qwsn9f#VP!O&XRMU}WklIw&6y}2ld;^UCW}yb(Za*@=t_7lI%WUcDzCiv>?%iQjmEK#lPIY+s6_dSB?S}-lP~}r8juLY;dn3@jHYQCsUM_a2vf>W#0cZ1s5}N#5DY=$2r~wh0fHHfG)VxBqtQo4h^>^9V{EwaS*h{t0u(HQ+fc$>Turr0-4Mm5ccUr|0ph&8o*p=c5YS8#Xb1H$+0MOyD$vU_GpW03g_sV8AxPQVMq-jfHPY$24l#iRt8CCZZoS<laWFk&ZMd9%(&oW+`sUMMo^~h588AK38XVOa@m`vORrhIss>aYTsJ;RiWeJ*Y(ry_-ku%OV+0Qh{b&0LYmffD@!vv*XZhD(h1*5k1*Z&G6qTwYYFfPe&hYAQAA6>8P;N>SxR>hgA6IJ+B*hA2zg(8iG4!ev*Akh3(BYb)rknQID(i7j*x~66F^~*0;VeSceXIvMul!L`|K+zK!U{>LG5dvnzc{_w<=mvflnF7H*zft5h<?6cV0$7CxAtP|AsFkE&kPno;eVJKSDKIjhecx~(_8b5_F_RNm;s`?rV0Vy@VzOWAM@+d{__m@&q#zf9!j^g}D6C{%F>CZe=Q-!3T<Y<sc-m3fJ23&v>Vu40;CX05Z&7Lk_u^goiBU{eCwqF%K&s}<1K8oQLXECH=l~=Gkx+&UF72zkf6O(Hf9)SyQi&-SMoW$VRo5~t)c4v><JHkJWX1V8Np?m>S|<U+S8<A`fQ`n_P)ukZm%vv2y<|iTQtua`(xnLm9F3RDg4>=<!PS8bo3-h-LpLpt2fT&{nWOLp(Q3S>o8S~7b<PnZ=lDMUYdAgwvHg@06IiMfYun@AT=EHH>*vfXe{7r;uMW$whWbfl$HMc>ie<kA=BWq4F;R>{L`7tuCEDOnrANz7aGws9&9^D4RB{_2M<r1g^9QvDei;GXDK=yv+Y~sMkbwS3woODx%nyQKux5ypeCKpW70n!?wUNSSCC!P>oXrlDs%KRo3W~8Db1x8*4YlJxLu2H}$(c)<9**T(AMtXVC4ssDvh3`Q&e>rG$s`dErd75*vnt89+?FV;<{LkAPpo1X2ZD%9ZUg9sS<*U0HR8v3Bdinq)q_8Xq%eKT{d3eWqBem%HC@ly!mU5$SwED<jl~ccx7sx38C^1GO7ACxcpXpeifkQIjez%~_#$4mBul0yGd?P0A<Qil5be>fz@lCJv`)}n1}~wz#CpS*1I8Q>46@}IEGPbE^Sl+8#dJROmF>UqLADLdDhxR+L3T`1n1^z98&n_fBDThujJCbK{z8pVP863KDaMV%7~959rj&!FJu=tJnl5=?6DjJju#LEmG3j^`*P7Hwj(w^BaxS&-k6}DREQObYZrc_B>$ri^9uw3D)X1f&)ZV13;wObH8%rrlAF>_R5tASF!rMoJ>Fswf9$-chBVQd*RWIvQp~!4FLOR-VfB;dv+bkN#pMc>}Mqmb0CA}BV@mfK$uq_54aczD_&rO4-bnhXYFqQO(igk1yV6>>_Y!qvdxEXh{bu58<$Ouxn`Yq;m)=8cxrL2^cc0^P<iY+!NLRgAR*`}}|Txchl;*70f_n`Et4csb<gAX3ik1L?&M*`{C`!cI?89@~rmP$C+d4emuDIn^E@?uwn(3BX&Hl{}EZ`naScN<i=sS6>(52hyA&~q?%w+Kr6+LFBvXczcHK9_@&?B^CJHA*t$oDdocVJZH5P{<`#da<n+=^r~-_q2VIVx$J_<v`7Gag9R*M+<k|j|j5+FBp%^UBvUXoh{m|3*Pi^4^u+v^3<D=!z^QsL%RJRSne{W7Ez`yF?y$H<!SFZszEf{atUi5Z(_9)AI%eMf+c-BDh^<3EcakOYb=9xd@b&#zp@S(W?ItSu<k=ElVtT&eICBaOy+2H)BP_f_^=4Q3ja>Vx))k2YbJpZQJkXE_!?p;Bf$U=QO5@>q&0_x;hW^(!3LVi9rMDjG$5p1FwOy`MjG3~0_j;K*=t@YdcRRYF%CD?$6h!!bjkc>#sDWQ^;HKL2N-;a_Zl3If-XdpApMcS(%>2qor~+!^77rJc0QBATgmj<YNriE2x_v52DUdVtSrg7((vQ<cKQ#jlZPWDWsasztx;uprsz29R>~`3qvFq?{jbw|qb+Nb2>GQKtuvJqtY)cpt%tbsH$uE@E)AcAnuthn@9xh(j4Spp(X<BDC>(nYiO>7^G*b&E#z1JlsSxm-?9oEFui%?6G_6lrZ;@vB1TXN2TdI)UnR$-sSRPdTN8Ljqa;Aq1;;oQ;^WwR?#YUra1%rG+B1vDgNu;R%4z=`XEvk_&GPOZHbcVVg&Z`1_P$L%dsQu|yh#b7(C_&U~8o(nTlRr~1ON+zDJZRSojh6`p%`t5r1RA#S>KTMEY84wqhBQ@<+mbK~2D1AZf>gI1>i8i6__)bgqo24iO!1M8yNNsU6ppFeQ0Txqq|_obYd@!2+t;D&A_M5A4d>J{aO)Dr|3@QSz@x1^Lgu0t<8i-U<BE>1V!RdmVGCjzZk9-iXVGnrVz&^gW)W^p0!!IY;FO7Mekc$Yno+f5eOU@B?Y$$v3p%9nTBDNfmop9Sm#4G^g@OQ_4yB$IZ0vvv1!|{<Sx_AQADwr5_*oVJ(#2Bua3ijcFN0RCd+Pb9F>}%^RziDMYE_x85f)Z3Xz1ZrN2NM^ZR-`ZYnpp`OQyhIZ>liA@Zpo;k2rbjf|CUMxA9PK?AqNmrEjP#J}J@6LFNTICzL{4H@m~D*-dI?<0!)fU2E!FbzEOzLmT@j1VxKu5UOD7PacW1m0v!QMhm4R9D&9Ru#{ez0*)Uq2u|~tPRK`9QQ=Hh`u=6$3CqP0m%iZ~ewE!QtpX_Z|D37Bg&kG&2>S<IN`kzk<RF$Fc4v%t4Fk5Nn6xDs54zARmA(ka&5bKNFCNw^B)*+2d&^xw%uRmZo#ih6?Vt8A^H|vn0gnj||BK2ID|}oU_hLf?aav?*Q7=p~Y<&1lA{pCS=1+_NLAzUrsi+uQK{-krzr|#&97|XiG`L+jp+-c9?$ZiJdn^QJ6gdZir70l=W3v>q8krYV@#%xx=&j*`r#UG)JR&nl!=lDNNDRoMUPSKCP1EN}YIr66Fv7~83AN+||1>LvKECxd3n&{1{ewP?w6G<`zHPv#n)D2Axhjgd%31q15z{G8TO`)IPI9gy3{#YO;RSB$zEnZ6YMlX*2jh_Wm!%zyOT&no<>FfV%CEL(-zkG{H}b_E<d{B~S$IJ3d2m}0HGXzE0YqK<zCt)Cl*5MIvU}KymhylIw%$sTkVl7rREQjc4dJGBP+*~U)!p3PYDg=KJmS2R56=1#G$y)acaWfl{t;Aam|b=A{%mD}0flN^Evo;Ss+)*SeTehhQYAtNqV-C-NClos7QoK{ObveCVJrNUD4?#7=w1*L$JqQ#Q&M?DNgvV3_h~ssXmFa<+2V#4Eqn|D^=8--&4{Cgi4S`c)U)tnO%+}(%-DO);e|CDL9ZXSN?147O(;gSgNOeUvAcy{1k4@ge)+@&->DVzaescqYf-`hmtyf$I!OcOrCM!2mFElnrnMMB;c$b2gm8PRGDr*gK0K_WjkUtnT^h{Sw=?h)7<7^Z?yB}#U~e5iBjbY+zwQBfVhF*Dk8S7V^dl`F!rJQpTB8fC-P2)(S*06_p0!tXXl`Sc5a}c$s9yIkRPN#Q4^*TSC3jQ}%)UA;<+3kx2%5E^h!+-Xcj@jQ@3)$GFN638<?(stT?zf4o6xHW&z-f9QrBxjCn6))OY!vJm_(wj6_trUY8nF3XiA$kUaYUr79>|L5WyMD4{za-m;8h}W4Kp5^FkO-oqto^>nE<MVjrokn<KwRm`ZIkowyk>nJlSeNQNR{#e|@2ip9YkXfZ}b!B6!X#K|XyM(SIK-#wwX5h2-GP%jee_XF=UG(ITexOhy}^?hTcNr!OS$)9zgp#5lksTmlsV1K%&k|TVR6W<gT%8@1?Qe@=`x@%~DP4JcHRyTe__N1axP8>LKGjtGU?TF(vSuGHm6cGp%-c!$KHbYn$5UZM2J<GOxN4M=#ugIWYvmavUq#PtX-?&Fkh7WCMCbOvzVuT`9-w4v(533U1B_+*gY5=?5l!+F1g#Oqkj~>}62ukpK*VNW-lQKu-a*D%-)H%v0DU!tw8xA1OJ{U|w_MQb>%U2a~2u-Z~9|j|~;Bn3(|3yhmvk@0<JELIMA*Dr!Ec7bmB^(${@<2DvX?N+JntNFtc=xixrg3x3B0zl^FE|0t?W`^a*ahT&!Bunh#0w8yexYInFeLb6ZGjvio%%Z>(hf-E=4TM^6st%P(RRaj$UG03krNR*j*FNgEh|KHdu7XkhCYfUbr5-KDJg7y$P2jk+cMf{aUefG3)u13C98_JvQ_rf{6_yENli-j_an->WcJ!ZN2#3vhu8hzskt6uh6gr9@1?op<#Fw+PluQ`3{ADq!Hrx}ph8pRvH7DSwqI<iDp19&Xfyz<dGdQ8LZ4w{3rslHT}00|f@2`G*;o|z^psA(msO?aWUgqi#yFwlVGk12myokhMsd^-I-~|iVCR(g`OxB&3paF<QayS2#xtE`XzcsHF)P1RkNt(iXBDc1;f}X_HN9M+_oX(0h(k8H<%i5k-Ba*kmMbrkuxSq-_DRC<;nww!;)`j2u1gO3RS@GAG#&G96uF$GfYxnGkCWRX0WfI`M~%b_kLv43%SWmpmI7Cj)F47G%c>3BxdH1PWW&C}ipKiXqEjn_n~FIuPX)Y27Z6{)pf~He7x3$c4c_HCT<-%?w+W98o)EwcC}7ZieeM@Qf7Ov7!QU|I00~Bj?X{f_&kI3R4c_*-Qv46&`opqx57!*db>ilaj8>-Uj{tY~>L-)rHj~=C-kx8)DwF}OQrC^%6mYnh|I-v=S016<J%}-%kFo$f?M>)n)~$(AEJHT|%Jy@uDw4nu)j{>uy|#&a(0{%}>`hH9o30kZh2EZ$NZADy_g}hP(ED31_-yG%c*q#$kgz(j=9zRR$rtgU?f~TC_>3r~Ua{``tg11;5K;w~A9dv5h-kb0Dt3ow-qwIu?d#KTLxB(5GzU(bRc@;Kit~@lVq6}i;8G(%1?Yi-{oz!<C9?%<bXX&)ZG;9N7x?y)&t15fY=CfU@(ws#4$q|uqOR2w^f&)50InnYgooBEej=n?p37r`9H|)G3G}FI$X7k^cG5;hr`wHdT8fE<SLd9WN2=A^AYtb33+v*Bi+r8b!hpEG-i`ql|HnLKC4vc*(dXR*(<Uc#cubZ`BtZGUNdKKK-K}{%>*umErSt~nd*^HUNe>$S+F~PTr}-JA+LP}X8OvV_w0@RV!1L+NgwwH85iX9{px$Rs|3q=}5b;l|7J9}<Qn;xzSqEGLHUzJ`$-4h6uj>%y!y8vOrOYxEZWYkmc#P45HR4lyD&c_9UJZw|YOkP-6k|V(Ejim`Ec*^uh^_8MvGbY;Jvx!yF?orHRP{^DX3!^QlK%*wjvZVhqq#$Vji7tAkTKzHCeKIlD5YW)e?!Z0WZYC~iP&c3)*Mc2wm=OmQ5d#7y@Wkl^GD>S4K&r5CzWokIN2R*T%j5^Y&(tK9c!_6HXT0>TIcd#Q;}jK8qdJ;O!%N>fqg^*ev-5{yHWWh2UOsRzl=(q1lCOKG&Fc6zt_~r+xVRI7%9E&8YsCMpKvz!7}Hsg$YD1~s^rcCrX@Y$?O%7h?n|O}M2G|+pW*->gi={vnv(pX;_#}nvO~&}4}D|zzv<*d!R$L_*C;<gHgMO{ErAV^SqSc6);zQ$;r1IcMC+xnqWjbQ(1KEp;~uO970DAq6U0a-MsYcIKcV7se3e3!Fav^&7F4r9a1xb}-De2m-yH8K&h?=HXf2bps;&TMq+~d-Qp!nb8wS$S>+ib$=GPpIWzVhqp&2C1jZ{CPy)xO`;>{zx-k=yP)JbU)D&N-g;ba7lw!-G-U$89;P}u=-19p&vOPE0+B4mls!u&*a<8b+HE{%dfNJWtNe^m}Iw{QX6#S)10OJV1*fOZ087naWhx<?dul7ltF+}W1es7fqjE9fhs9qBeJDo2UXPQ<Q1!3xi9u7Ia`g^VSp<Ov(LLYHp)lBsimN@}@b%SgsI+Z%0I+s?2KGc;Jl40KvKLj1e(T~jn-u1+H+)twsWy;OW_$i|Kod*Fs&hVwG<FA(uEi*Q>NRlg1gr&jEm70W^Q?{o&dD8CXb7RG&|G~rQ+p)=p4gTo(_?T(l|ehN>1yFQ1KcD@2LkdIplpL6(Qgbc3uR&*S<a88Xacg9f2H!B>vnq#P<c>WH}0o_1|Z`qMa0PqhY`~GG1JO5ylL5W8HF%zqqL!e0n6#!pI=hux+h(eEdGP!1iljd>W+zY!4)P!Rixbrz!GdNUUPKZPptP=&ahn$#8{k?>_`7COb3B@WzBi`|vPJc=oFQE>C-3Mb^sZ<?9S|q>~G&y$sLw9hZ!QAy6T^0lCAsrQ94fSFx+sGFMfY(s&l-3ZX)G6Mi`xqy`+8$%QK&qUzK?F-$Tm956xz<NEJ~#mG?AueKcAPnlvldfeV4GBo?8xy;X+dBghCbEkJicLmTdOL3Yb&5TsEL}eC(&gwT>_*C_@>)HXgzXfmx!X>K!sL>>9LE4sLHkXm$;>j6X4Aj1<f<uZT$#7xIlDGvHo@|u_K~D+D}4L8R0j!=Cip&ZmWa)PtX<BJbVb*8&pRqXgcr}x&V3GXu@qD<N;iL7`2OH@fCGU>3e9a6yGZfYm*L!sf*$)-*9fIxa8O0W%H?X-d3?Q8ZP}R5`;xn8oIN;2p1!IpO!qgk6nB5qetOhNaz6=oD{(W{AwI<wJ5VLjti$WE3bBon5A%R7!A|`DU38s;_64aN=XWkMXxmCkV!l4wfWy^XfI9p^$vZ#Q^yTf6%i&PcRnxkzb!K#+&gr4ts~;Q8CO8vY&OsNk%(Ct{opRQTmBZ3xFMJbGuX}Gkg&o?Di^8MVZ#s_C>z#B^j;gsx^VH(9l7%)I}O=Ue)^7Nq`-d!!f-WSmi&=)q7+diU_UYsVUHd~I90(*QcIaR=nL5xA0{Uf^^~gVC5~DrX(x8bHZX~YNB21`j;C=^0Y4(e%L;@s!%2a}FZ1xl(JUK5f^(<9i5nJwCX#eyV6}l+h49yKpA_K;kdEhWS`^VyAf}H=ala%-A>u#m?oJymA-uBXmP4YIP6Lg?5)@lB=D=uBgxxE&hx8sh-ucTsGImyE+2K5FljlM<f}Kgvn7xYOTZ0I{zX?F^PiIx#FlxgbIIP%vdNf*7Oiv5M*_#+gXT$|7GTc@+J8auwOm@M(@4`V0B;_#qmq_)T)Tz4xV(N7#Y~48An;ZzlAz8BQbRAES=uw|ut4Wmruwe@?f_lasOYcu_y=DunJq(ypN*L4~>z6VlU$y|@5S>EZf?{19;V`2}Rgtn-O;k1dHBI}zh-#AZf@RDC<L*&CnZ(d(+qw0MUUzAE-Z$tT)Ekc^a=*rBWq500Y07cmsKe4P)NBtubmFgLWT!v_B`8V>xYhO-&0o#=gf+moP|@$M@o80HMKucL&?X$#!q7Q*C!?C~n3l^94)3qfUQ|y23@)1>*DxbD0dGT4kqHxNi{ZI~pS3t};mLXC=Q8jWfI&h?T7_HSgGS{djVNRn7P5NIo}t3a<jD2xo0;^c>GCmabF@=@=b42xzzUDm*~@nK&pTMSAUu6`Z_@&^K;TU-gzTi4c2Kyyx?(m7FFTL`ZZ(2<Hcmak?6-P=A!z5iKBQp@C(-c?cFza9K#$uQtv>X5_T9|~wy?dvQ(UN1yxN_Oso=J`rG9L*e+<tiY$ht#(-;$OYeB__F&%Y_UXGSc<+WNMKi)xHpGV>_i<mV8>i||RJ9J-^*{qw}rm(FpI<XeS_i|@i#@<Jl>cGA;p4rQDL-fyocb}}8o*$T=oBA#j#0Z;K_&@wj2eZ-(2KM*z(SnZuYg$+IHJDbwhxsY<V+$L4Pod+O3Y}y^AiFN%BN%g~j^HZNicId_6+OSy7;#09Fs{FvYlWC=&v=VJ7*s@hv;<60V+PN8g-c`pgmsf7%!)g*W*Tfw-4IwOn9X(v)@CIRDL6m~I4pO7{Fsu0cQTGLf@~;6JsQxBRbpi;0WG^2tXMXbq8&kYkEiU+%7Rc1LyH+nOVKP$&M<|>xi!HR6K|~i#I-@=8zry4rx+^gRo25A5*p>E3Oq!aa{j4oIA?omMN~fp0sejpT`ji;CZl%4gF0sg@*sQA-{MS0Z$(=4^t)DxGfZFv>A3P_#2?{){{fN=4mUrP!CFO5@J_689+gsLY3o#-A2;J4hNxo)XyV7m#4?RtNi=vHbV^eJeO7YGFK!kI{zu$kV2RC62bL7XT3&-r!%oY4XfgWjAuoTQa8Atgu{dlPk1`A3@<!bCoF(ZhyS#HzvK4axmrRcp&oc_#pY&{)jNun(X-`ry%#evJHbJ~KGDQ$UyeK3ud9uNMb`y&Kxvr2{%!*%S20`kWF{%*!sV7i>5jswyws@JOj;W?zvtZv9f$9SY8Z({biW7R7DQKX%nX?8o;D;L{hO0cyi|`t}t_ryjVC~Pv^YClt3kvp<NrM~S*w3TMr^jn<KA0cIKT=C8xf~BLkP^Uh=2BQsyd5RcAL;Wam<c)M^>b(R9x}Ci6;*Ugp~n~l+276kt4K%g!=$-)1Fc|wme_Q`Z`uj#1{D=onL_ia6onzySy)X29uuJ*SU9+xzh%Af;lJ{(!@_P9j>WPCk4ka2!3~*kny$qHm=&6x44?toNiMY6v98;VjZ<2z=OuHSXHX-g)I-tWEo8nRZDsZl8bi9x(9S9&_PSv2Aka*6PN^6Cv1+-}AHu>au@0#QhgP?Zz@KTJbEGI1=FliLA0=?oq$TJkO(}=zw8%Zj3#8(9<z{864GNC&bC=y63Gy1geH;nI4y*kVe~!QAMgHDzWsztVn>rBW$_p)b`XW#iiq+~*xwuq(H6D*igy5ljgAqJ5Ynifv@8J?stdMt0Q$SGaA^F$Me#aVqe>c6#{p|8AkTKc!Vc*ryJk%-SA<4oQ<#c5qIGs@E4{p$vLji%#iVSNfgTKv7*KPgkM~O#1=2zJhi1r(Q!{HhoZ`r4zmIpNkTJ1Qs;k#IzOGhzX^up-R0g{4I7<Zc{uB(2DDFzh@8aRxDc>C4iiZ^iy)7pL8d1tGBIB|;KhQpb7!4c08OyCf9(hRRK&!+&p5<Wo$>t)}8f;)7Y@>;2wy>g`041xTe+7en=yVp<%WB-=8YsRcyB11C*U)hA@H0cryrl}6cISux%QD-+fu6qut*&9T?2MKNH-P3@)Gu>lYdx-(rTlMfmRU#*9pqxHVl3N`s<aP=l?Cn)-AHvri;&T8CUGF);Q+M2gPCErqY6aa=EIt_=!b3qw_RenWH$OuAcKVX0CPwpJJUdDVsg7MIHF3*<x`e*41Fy|%Rr;dGE{GF6Et_rs<bBBzz<Wd#SVx?ken_kYwA1C9&3hV1k9BK}hTno2ryeB$2=O5NhYeuhX3E-Z?VSQm<IWty3fC$i)ry{srm7tL(uk(HsR<S6D;zF67$k8>BSvtZL_RoD_F&~fPY7c{OCm~8_I^EZSB$>ScBH#JAe-gS1v4>OI7}IDKdw^)8fPuk8{Y8~_Mw!u6xfG2<i&No?9=V-fF6RzBEt;NvW>b8!0qr0T6uw{qK}^|vIKNq(MsDf#yW7rKQLQB<$b#gd(M*rG>EQX4>#>_$85Lr7dN21v04UCsSH;0j0=03x4te44*b?@lMQ)57hK#%aKA>sW1M7>NqINv)JpOvLt!u5wGt-o`tnyIs*F-t5|&&REJ>1fqWT~Q{b83fhXpRVx?&kBo%)x|mT2BJv{P5wG*%NaY59qM5nS6~sylGG6JXWwC6;l#tgDW?muNoO;;h&==M2yus(%7Cm8u^%%qq+8cL#`gGjNHflGN8^G>^6eKk4NSpTsyjed+yey=LQNYN2c}`P0=Pz<=G%cl~zdGnt#EjHbZT<4*C;aN3oZf_85$AXxf->3`^Oa%b{D&p4_O(2|m+Y{5JAvOjrh)%KvACue`PcTgkA=T;ZmUB<4aF2d=1QqBVPCo3X<o?VD16wP8TQ}UVYB(<9b4DcL1N3sE#<YkiM=0f08!}RnTes2=Nv7Ef5<&N?;`I3XpejYoAhz}@*5r=aeHPz>yt-OWBHp+Krw&H3C7qbe7x*US=9VKq_XJ%>%y(-dSJ#XGyk;wgqX18jT#dOnl6xEpp-0zzMq>5Usv*bp;(85mc3%+@qY&xKiX)BvntQn7Nl&bG}wmsuvLS~h&)rJ*a4?hAwCu&j)J7q}t0m#@E*Kb274#sd>ZJzqX2y@6f%+d*mFY90q+~A>c0!ho-z}iZw6gnDiB1PfKnMGDboCNro&@?6$!7<Ofk(qsukt1d!OXO7vq|kPMry^@+e~1S8IF^nts5r;KaU03BPfoRMLEx0T2W?kq))EhE!A*1u<P{TYa!Co=B4s4SPn4^8^h9KJZTzwU5VLcdXUtu5lAT2ds#B7~@0Oh^Z+W_)_SN7$B;@b&e4O+%u??F0^tZGHiAPy|Aus`Lmo_Gmw-^*|pOnv!ToXq-N7z%9p}B#c39N6cN%b0Tc$GeVTKA0PY1jB3ipt-RfNeHyJP*ha5v}T)J86<}?q;RPZ!JbdtN_9wKPb>2f<{JSMA|@$d1octD{z;Hl?A;*`~TEL=6sh`iAc#KFF&sAcM5HQFf#xk_^nlBUgEU4jqI?j&YO6J^k<R4FrDoZ2He2PBGNK3o9I?@xYa@_&EUj}Bl-%lg<+g|NtqxSE*FdkYy14;KvC#EjBas|YA$tt%Ed}XRaaS)4={qq(gQUGfFdfCivpN}>R8JYXXjttW+LxK(4xs3e(69o?HKQ>?_XM4cJMb_FS<KYINgii17OfG7%2(Y>^_2!rJK<+QT#Ud|2!rUVZ|;7fOYl!I(CI_EZS=!4T{C`Jc+S*%8>G6wf28E<e4x=9i_w#Lx2!2_!B+t1Xx~cpFC%c77LjKjq@9&4+%U-WUBIASlp#~jr`zTsaFz`BVo&w!)8Us#qdaTWyCRCdP*(2jl01~&c+)-2=eaWBcVrh%SiSy8A=6DZ7FfWB)|6tBlq2y@m(8PWN3e2hUA6=9}=ixD&(u1sRJl3YT2j2Ml_svw%dUc(2~-+IY_d4pXlg(!e3<P^mR?UVK{YL)CfNbIQ68G1Ou=mJAEK@?*~%{EHE6;_zJV=8XAVl5rr>KvOWr9gAU<g;*+{<($7)dwWvss7|eJi`MCzAU9bT<B2P1k8ZMJgp%7seG=+S2iB&#9UXTeLX#2ICs1A!2&R5w7>)I)=D)Fm7NFY>Bio{>-`|=Z0r>t&aL+l`5ZOzx#jzD)69ZQ;FsQY@rchs7oCUK;Wt_l!?%nLsf6jv9_voPU>6y8}Y)D7Joj{jY9^h(%&n?_O#ofR_iErV1zxZmY&!(eFB4Uxj@=(qF1gO{*xapGMZ0-y$h<?YE1Ak3b?0d5PsW@ZQa0Ct_}N;?^kS{}Z-lQQPk%1C0ITl&;gI?=Ke9ON1@9=WU4=DzmpujRs2@l*vGC|KgpS{zH_<M$ED@uSr2tMwcKw~##dl+n`P-L<<%#D}G>zUenf5A>vEXw>;@Z+Ooj(BoK2Hg5u;X1{d-ChQ+47MhCOv62v-u)@Qhd<bS6EUSCmi)H~Y6J}v>3N)C;{A?2+0c|N&I~_<740Z)i^X(#D+Nky!e#y6ZG))_{3btqA?ilPcqqk<y0Bq@Z;p4xN8cohMi}yOGS#A`;3(8AX_y_3M4JDwBHDErm3OX`(0qsIa98nv~c3?C$w?ryO=G>Q+C!qzQMIq&{DB!Gqpd$4iaNgX~<4`gWWbOD&+JOBZ;x@xd%=sBU&_C37n+H2dm9NVK&G@jv_u?iIXWHKUGbp^4Ti}U>&UrkHz1budtXxNHQA0mYkmX|#4BW}h_bt(Jy_3WMG?pL)az(mHAVswYQ$YMd1@$lP39={Qg94u$u=+8_Jo26o(42SlCla5-R@a?)6T5j(w9D0i5VBPbNOaAf0gZ4v%=%Yw5#6B+K;eiGR_9I3gkqp?zjGT6cA}PjQ<#T!$`7a$#Nd6FUL~ig-?<H@-l>hvd*RrEX1dx4aqcB=n?TTQAx8t$%iUudL{wma@H#12N@N$8asSMI(jlX6*-K)pt@I%Y2eGofI<i`li`kq-Vcttzw0@2wBzqcE>>#KK%JMOZBTOmeeD9z0Q`P<e!6Fb)NwpBh&($Q-_RY@iv2NbBkdr=`_|LlSqk}^n2Nzml4s?1Na9ia(lqV!#v5Tw0|KTzi(1a~ZV_^mZ{ozN7zE_2M(UJ%C7j3|<;tRqEQ}Q{9Gk~*ry@KvruUTbl9nR*Y6n1pQElR;TWG~JJ(ZC5M9OsWHYcRn1L)APLX@4;-<R+X-LP9C-Hp)Dcq3qraJ<qV12FC-1>PgEoXn_Z}kWT<jCNxI+KffRN!ck+d&YH)nAm!$?(`reFt`G`u{SefG-(YYnm@9E03Oq~Ar5F*DEFVCgOv8urk0Mh<Zty?TsCnDxHKk^dY8Jy0^!hPL2e4CuRTUzaCqmZB!X#uj0|7vflx~X8W76SDs7rJsD+t=JAAj<$td-O;Raq{iZNDpN0t!k<-;BA<4f{XFkoM&sv$UT3y%q;s&1^$BLQA<!6u@j#L0WMMgF@QgsQ-3{yf%69A%Ds2_@@@S$1BH4?yP=}A$N2;5KcP%)}Z+nrdsX4J@*q^+kd(x3jK<i2tt_G`%(qPqD+FkHRmqyb9)ZoNFM};pEG8YKJ3fk3oD(Yf+a>*q5@fSBnClVHr?Ks!x?K>eNb00%0WZpOKQPoPNw-!h%;Ui9#(LR;!QGe!$rQzK>a?k4=Fz5@Yj{=c2stfRj-NzDMfDjb7s0E%{0H3nmO4$L^VH`>nIDskpp}nL;dB@;2tY!Ecp3G{QogXHBX7Uvk^sYOfqY>S>>aw^X=Rv9O9s{L2{4V^Zu?ckH(Mke|bTM+f)*LW)cMyUa-7_q)UzdFA&T?fu6O~k#}>sDfI<r2;76X0F7*oQEMR#LuD$H(1LShl&P09<Pa#W9?-32T;yT}4#OupV1TX#t}Ko$|9ss$@+~iCrDB`L41{2GbEfH<(_K5f(La)8XoT6OSUQ5=^bTH9LMSqbjH>d@@ULYSseBMHfi-#>lltyy1%q#^!dR2>Y3g3_QBHcWph~K*v~2Glu%hUhTls4tVeJN%-B;HglcbW+mTGPhbr-9tBPoRT{|~=xIeR}sOqQ`(HkuChbAr*vUp-OsweR8Mu!>+P%ChpZVF--Psk1SpWpjDfDxPzgZhx!0s6y!1#HylY;-Ag3HORwi&)iy`$f`{|;70;T7Jb8*&SoZB%R)qPnB>_0EU_wqpiLnoJ=ho}b36sUnrhY-uo3gxAT%htz;`+e-Zrdr=fnA%oRy}rV@W*{Iyy8wI9^p{t$h77p3e0mtJ&oGfP_7lB^rf%o2>+zRV~4vea_rIDwB~595C8%=VXFAsjF<NyK@LRz#!K{tX1jBYd7LG4NT>}P?FGSojCxZzc+A-m#BtH!N-yVlkmh7B~3rGH9ma|&{UGlDiQZ`T!9do)`;{9CFRsnm>0nMQF&G|*A?>~7xF<UXUjWc_#{PHCk=Rex1xwqYAH<Y)FH$8Ew&9rEl5iFt8>L2+#+?Hg1FMY1)b*0bsHEW43b*_;$3_``S;m8cxKQPy=I}<Q7=pxE9En541ieMc7RaLG^jwP2ij}z4T_A+t@;2Cs*I`|Kx`kZEhvv(h)xn#>o3~X4tVb`@E?S3@jRNAMFk$+hE9bCG7a=ZsU2BXq`_3Ism4_kPX<69>ke4z)(YzxdKiq6*&||YR=Fb_MY+J?O4K_dV#>c>f7xPgTp|<$K7vCdA%QfygEMT}7SBPhJRnO2a2$q2R&@JM?~fG_j3lUZkPukbn<I}(PW9Xx5-}YaAccuTX`UG^(V{5dNz%#rJ~7U_MZMo>2Ef=g7<48E2s>;GI&hp_Z>2CEGA(<bMHpD`(%j%As-;J84@Nqb3@n`Dqg<oN=n(cLlVm6>rdNux{?RZawJ|q`2Qq^g4Z40>1^AJD-NJJv*!yRp4yV?*i=zz>=%Y9;6zoVu>yP0juq2F8&{^_rRs(`W11q38A;mXXPffU*R$|Zr74?-I5^#M6=2p+rB^@I*$mH%}JChdj-ox63G7I=in?2@BQy>$7kNC<WzXNo#6$OnJoxc3eGoyHW*|`{jCB=zg8QT3XduK_8HUsd!;Wa1X`apq2s*=3K<#%>V!4)2Rbdc0?XnG101m^A?ryvwgz#bkUP-^bi;+?wxb*g%@1h~I2j|1Cp5mZ>7>ws&C+jHL9er|bnpf2OO*PcLEkc8rC@8r$_uJ74TmZ&^Xf)o4kCAs~l%O)&iw&3U#3f2AO)#FrU6|tDHyo8+TuXOSk?E~5J);aR7f*K_Zahmkit3=@7BJYk<27H58i|lk8Ou+zMOVEZX<n0R`@m1MJ{NWLv5@V5l=^C2Md5WyTC}S*6c0>4o{6qkzhRNnABM^c`$j#-&+f0zT5*nSak{wk4;YK%HCn?t}QeWi@dWpB!A7~|zc%}NH1Q#ik3!$AY6{XpraYXMJ6zJDpnFA?&1~wwcXcFAQ1c-SY)W;(-UL|g^q=~K$yMa8=We54h?GLr7l^gKb=?P$wk~!L<403j$P4bWq*g+97qafkPPOzbg51+h-U$7q55l}2KwyjSD+dL9pB~-e|J3g_PCt^mOe*#4Kg!~uwEHuWG=1h4l4lIS4xIR8HLKRsdMlDkSd;Ec!(?d|Ph=PQ5^rB`k1|socTbfv_K#BuU9ABpfbC^^H0y1=<YspV%E~=*Fp$kk9oLb1??>p)(w?72x1v8P>_yHf<T|}%&1LY?&r8VH(Yh2!%<>~#!0-CTwAR-G<N`+G(6}m=hn;mhCGpN@3st7>NWtO!$7SAyo&@Zjy6W^#c;rni5T&nav#h{|d*9CbIPrT2{k=b_uJz=<{gP8k*jc;us1h?y$>eFx-5$KH?wQ}M)tzPV!wGfqMuTl7H555uzL@fZMI!!W(S%i>z8@q%NYs8QO(Crg8J9mfrmSlgk3y3c<JV$`1+P9@sf)fp1wb=AdcIphy3T}1A?ONp?5Z3p%^^94BTaG2);}BbC^ApdRA!Z$Ay?u|n1TY!Ngqp$8`B7Hdk{$qeA;T&Fht2+8U%{&alDRs?u+=e<Irp!Uo^V=s{#?Etkby<7MPA5lq+bC5z*^FLRZ~cc#OWfcNZKsvKdmW_e`&yb*%ixwM{9rNlhr}ze1Yst0>WPRYFB&kyFx=`4#jogDO}yZnCqH}9Wzef!KJ(ajjuZ>JcoI?*ne`EZ>Mp6(*@zg>ExjSR;VpaYETCSVNTJGiwjETSKkA3k85;m2AMbn0_Tzn><%ts4`b}+YOrIy^%6L)XrU1v0SPLaR0b$_0``I39PL)qvs)P)uvD=`LWsets;6xDv43&kfk5iie@o>i%KpU-0EVE1u(fU#`9+;q;KBj6*<sHVOL`Ju>SDF<u7WW9@%FIXC?xhiSvSk2htj6_yuiDzeZ|RvH?Js7pP<Qky{N@U$!&O?NSv&)cv&$(m`S2?o+9-Qz#JoG{H;a@KK}$aD3MSSM*oUJoV5RTJ4xAbcUhW?;w~=RyvrW|CUSbg;d7;RQ~ruxpA|0~M{<10FqmI@9KOjWM(J@8bmLnzQ%^5D1XcKfPPm&bi~r2e3$kbg?QJD9<I2~;ZniXi<+X??oi@u9Gq)Z2`Lw$>)7DVDwoy1SjMb(k_NZFRS`K7Pld%l<O$Pdq4)4lmm7`|S!K$!iL7xZ`UgccQaBT<N$AAU7>-yKhtWx38_wM5L6NUSdi3!3)G6l?+oA6u*@%EKihsXaWJBfxi%Z{lb<c_Ko-W{0~0$d4WP6S=<y8`@Yrx=&YSO8kBWb2`bV9LNsNDoWk6GNM5vJ=nk(o<Wee0+-oMFSljeOL=X9*;tkO;PW0XDOTrD|vgfnTNHRWy1mY2I1rJrd}HL<V-a-y+>dhVDyblMF&IW(_7%%`xmd4#(|?q#xgDpYc0{49?Fv89xl$X-1T}v>>yxIQQ|{w7rQ4Da?nQSQ(~AxjIIYf67t1gI-l`Nkh2MPnTDaZg`J#X>xD-onXSwC@sa34zq<^M<VkAdV=XmWwa~|dP@K}e5X=dj40}#JQ*R{Ck#_|vK_k~p&+5<A1@t%R{p~U_nAYI(VclrUQeO4ZEdjisAkf#l`bfV{cJdQk_0e+sO?+7wdRsSWHq+3g(CLDg0TeS`cGH;Qv<p09m5{diBFg)>n6@Ifd;VttCCgrI3&lBmblPoyBI8u>B<YeU&fa5f=jm}L?|8AOt($j6LFWbZ+>#V>&n5B^Gsi*ktiFm0S^{qg<`?Tym`ZJSfD2>g{FDnku!fCyu7cxcgcDNW+^<aB^{-q=1X?Q#_QZdlAe=z&I$agZsLNAq_#oP(i|9m~To@?c3c2txQC(Sojm$w@WYByt&*dxr8*>PG$GhRHk3!@Ypv+c6@|dBIdf`QEdIe9AF*!a~#yT;zK>pa(MNl@^=o(91U=&pfQsIUH$U=(D(In+7nM&rBX2`47QN4J=oKq9=cLgakOHG!*>-`qMmi~lkRbp}xHctUrqEZ#g9*Bg!2h2{aS!^YLkeOE5m}r`8ukHW6)y_Tr34*1qb==eH@bnq`+!;BVDkbr~$`bO^{j}vO%qU(|RuR&PzhTSdy`i&lqqK8_Rs1*_vnDDSt-a70f-z<Y_Y^E)r5t8IH|m|^?F_!S{!N^-C4dt!dvPcpeNbeirvN(?gyImYIJy05+;)5vj~_lF5ylp8R5qwu7|GU-yjpi<1ZgA)Ve`N&;?}c@U4u59`d&SYH6JTSMX1BBsLKYEw|mx9PwNRixQIUgEDH3DI2g}@FdwA&5XD$tdQHH-qWXROW|L0<Jq#hFs)cEZl30$rRmjsS<-w_i`Z;e1NK*=PLA1jn8hvrz#JvMsG&f@o9GTBs1qwsp8(81vEH8#F)_ofg<Fo1Vmg$Q46Bb_B?P_C?js$^rDrc$zOVtK7ieiG1JEpip=C>w%XDlsTRSnr@)%bDJXVAasLLwNU%wWe2ro%utVMxRp*J772bc*m06BFGFf?CAh{;aCsY!_eg<CcdL7zVLPnM}JBk6yEUEGF{9ODr;^)g9DFAUPdIKi!>f)wa$>S6%{KpD;iX+-K%Z+CEY>mq!*~kmH*%pE!_X-^(~`)NZhG)qe~YK(+Xw797K1F(|KX4%nVNOtE7M%aP&WpglpB#@61>#S;`r_1p#AXD{6u>W>Q(4G*b+&zs&mSM>(RRr3TQqNm@CXmG-O|6lOf=wVXF4CTi4gam57mUxeRPD(hvh)uWXb;F0BUP6*GeSC$|RyyXg2jLg5PyC&+0#qLHHu<~s+ZMHcBLa{!@C5CJ0ld{8nNZr-$mGkD1rD;8_r)CfFOj9(A<cEq2@o8uQv_#5<4yg;Q|eKK;<p;{LsDC$46l7Cll-I<;{X;>%uMiwHCpK;)ljf*qEVi*cE%yDxdt)l1{ih~1?Ls9r{at+h6#cmu8smv?+arbjGGq?YhRBk)9Eu!m1;PiK-{N7YkgV|$u_O_WI#b>h*u#)0Gu<+*(x(h!U2iHe6+otsqOr#&T>@ZeKt}fii~wo2@!q(uZO^359yCkwOC1&P>W8_vFpi6G>1kBo<Dr08F^gMWQ6`k&zN%9oVC0(fv+YRHBtChf2`vQ)Xo`yv;dXpQYW+W&wy*mYpZ&!rS#2=SbcDNs`dn$G9VekvwSS2^-4XX0$!oowncjQUR6Ps(DEtl=W0Nqi9XO4BUAw;wrfi6barAL6YzUBo_U|dK@yZG>oBFrM*@(sc@#EXrFZlQ=%_dHhxa~3{=nsaQ94=hF~&puPyC#O?4(3y`lIgN@J^hrV@FEb>g&)DJ|rNoJFU{Py33G-OGc}c@&I<QI*@>}PrB)z2L}(?J!MQTx#B~W29}jlcP`ZeS?44(4NQ|Ss62CoSafF$>zMcD{lRx;Md}sF%5Uk{(xwi&JXPP3SO<sjqJX=Nrs<(M8$O9_o*H0>;m?wgSj2f4aK~6|!Ddf<rxV1RU;={{=)L(W^bGxxr@9_>r&$vw?t^7Zdf?C)OVpFbeg@B~MDPC1G7BI^7y%5x*GB_1mDMW6@7x0~h$O@JFjQTWH<Ccp3(qp+0n@~#%v&xc=nhroB4>?^3v2e8q#h4i;vmn@zJ^yPXJOKmI`aDl_r4viO!CQY>XUb{V{$vPM0ax)-K>%9sT#W*#{=$MQbydC$qFw>d1=2F=M9<5FIb5dnUCIMWi1zHkSDQ1J<du2slN6R3QunuKyf)~C#6;`ns&TQljVO(;!}MK*coSg4Po*k6mCfeZc4R2Gw)+|&9NdaM?OLa|JI|tGIu(G(QV$e6Gy)R;M6Sn3RO#ib%ukhKxSH((ZnqnOVXISMYz{2XHyF?E%`u#(4qAQHL?G45F#y73#^3;atx2C)S&o^5|@{K(GtXZ9JoGq-ey8L-Nr}i`JW2^)D!f380Wc$L|xwNP$MhFV^-)8wO@re+2)CCC%*jhTCl^nH4&_IJZmCZ${WyX{J+3%csqw+4je6th|P}hoWzP2J&ckF$pArFjjUSo<C2prgDPezFuUSw2NiN3QrYQFg-A$L)r~-aA0CTp8TZ-7VG+a=iVtXS%>T;OZ4&g|6jLXxI9ySDQ0xmzMFtC=Sj~hPG={?A-tB?v%d{byYC1b38Vh6du4Q=FVMBLf8>LZ+(PW%JwJ+tdL;63l*B~2@D(~cAQfjJ&J@w8<ItD}HK~)`EUAU1woKN<KbPuyOm~d70<>&iWZjBsx^D4%i$QY|Y-)=2Qje9SGza&+LfUq-lnCU_+5v-#70Je+V%#A0AF+OprIxW%h??Xd!p@ozumb-6H9h}4r2G}dQOY3Qk7h1dC!y84XY*5$VrDjtDf1uRTTPmLKPV{uvG7mh%OFdSsPx7LBDi{Bjb441dIo05~@{`u2B`54pB8@v8*Nb>?sRjejWP-RXwIB{JN!`gw@)l2?Wdf$Z@ET`TG>+j1iPC}{1%YvdA$w2cM!Jixd*FPZgW=M`TDi0}K9@$MRRb3o9F5nPf4!x9mH|`4fnHs97`pJvCsIb6!9&1X6Dy1c?wH?MO_#a|&o;x?_=%jyfyS^d%(_E5@=3GPnM}iA0*OWF(T?2PQg}{CgH4K-ao8mf9c-X|2Cl`PqEV)u+{AN_xXQ}xf0;mrIyqI3<1Cb*qlv>P!v+p&GX+xzz2dr@(OgvcUb%fHfapUXNxuB2!L`)(^koYgL%zt;KL=^1o2)G|Lm-Ie0tTEApTr7-hhHeDK=<@Rlq5V)&QCK4bgSDW4lk}mUW5xwyji(0MzWhHWEx#eX#nh6ao{BG4!rBNZ;F8_ow51Hy@J-RQ}-ElSD1U9ruc|wb0qd8=1T0n$n+-yHbL0G6VdOz8MrD|S`JhbcQVRD9(y<nd=&UDlvN15Sjey7CKYmnW>v@`bf`&F1l)e?m`fwNTeiL=Ac*v*5?%RpFZy78(U)IlrD&i?du4N<hCutF&_M{Jm)r-PEEH_}kCXCMVVwSJh(|)$QD}~AmJARRjXCpBEexO&O3i&(#$d;(_U?jZJve+>HxMpA))=W3O^@1Ps4oH+SzHVV!Ew-FAmO|Be34z$gX6bR^Q-yYypGH%uBtB(>4O5CFdYh-HJ$JmQu{+sq($sw?Y!%Vo<}k#zO;t~g`C>CzJnAuyxO^s7uRwu>32URE&2VO8jFIAY_=V(EgWa@rROt0qI>xdpr8P=WwV-9(|-OwuSb)yv#Dae{8gtgq*DFPEv5H3gL>r52lE4)V0-i!b1=tt7YObDC5^@iD@rk^Q-C6;vuxUetYAM<O&&=2zt9v>hF+;+XBvt^jW)L}1yHn}W-)Zb6J>)9z~CCVPanLG%S^RY{`Wp}cn&^lTZp6@`cY&*8oG;_iZh2-k)7^0L%6a3L3B9YL+aG*+ZJ0-;`BiA%xIQu9Sql#E!jAm)0Y*cnmTl|-T;a6N$F4ySxRC1;}>6+ri)M~2j>uZX^$rR{ME?J)w-~be3qxWoDN12#xo>7xUPcvG+$=*rBpgHf*Z23ZYT!}yJ@>GGre4b2zVKTh%`O2=vTZPn{KdDyU0m~sEeUaD5&b)NSRznDsp5#Ep})nGB?$90C2B#_D!Ha?eD&xeKm`r0!OG1p5LAV3>@VlME-aj@$H?_RP0Ttw#P_T1KX`yN~V(!=JUJ{(S8En0EEpPY~0usVggx=BwORU$kVt$j$@Y<$YUp^n*|A!v3lo0qm`?|HVBT+W>iG8Mz0`<0i$Y`SIr-$#}7>aBDMDqI=A*P1F~S*V4qbs;nWCHiV3GBvFq;SL{pA)jY6x4>eS^V$jn{BjMlezN!}P*o(HC9m1$XhsE*yfzCswB<NTjoAN#TGk~Ek08;0n*6ETwskuaA)zwze#8j89uF>Y-=knP4ujI;y;Cyi@Q=De$*Msn!F5bB!Eoe`r@y2s%xY$8#`MFwr}j*P)xj<Msi68QP@<`!NiB>#(r#tOlN+oH6$a!ZLH?3UquVVrqRbx*-9<X|Oq_xlOMC272;p*r;+39VHzw>Qrg-n+(lkLw?LfE3tn@?JYCG@s9$MZ}d|9tyr_HvXgx7^)d!f)a9J3P@?5jQ8wcuC35*o(D=P4y}WA(^O9)kU5B>4+LtEngf>~yU_pE^S8X(w)6pne<$)T)f?uG-JzUXIehs1-`dfD35&=Q6T)eWQpDeMoDmChCVt9HxT4OkJ=bi68XL0^n<e0W;<vl`F#51xJEN3)W+Soih2yTXXC5VRhwaj8Idnl+!sBKAiij{8;?=TVGLPESo24`P&kVfS-5N!{nFl6<A3HYVh_3|RXR(tZN*-2)Xmzfd=AT;@lQ7waim1$aUfBjT*5Kl)$QZZjCL1g1dW4ts^}J}NHSta_HU(i*JnC1LH)p0YMJq$9TMSMKya&Bjs-zcmoiPu7EO<OFU^JiiMllZJz`HN&8D5ax%cyIHQDPx)g_^E<U5e_ZP#2b}M@@7$QTvUXEf*@TcC)vk9@7(0*zmmRx|@GoeT`M6Qz`DIxPR!*$%14DOGp8)fMzx={;KEo&Ex{Q_-?1%a&W3Np1i$yzxU3RQY6rnkYb&9msOqr6TMQX9K-fPw~59p*{p}hL)HPy94_y87_U-#$c@z|a{L=^Q~A(B|3**L$r-&Y@i;5oD*NG=e|_!Km*wB<D|I1=9Oucu0|m~1W{TOm5QrT46}#1!<X;YjT`}GuT`$T1Q~W!<^l&t8TpV5e9Zc<fn&RK`b1HAcSc;Pw4U@OgR6`%nA322k=gm@Eeo+i=s$<?c10pH-<0TEK4+Mz0AXfPiD!Juna6m1*-57~n%8A=Q#wXOOl=ryM@<oG~(atpgMcSlof!RHNEnYs0-%s*zHB_3-7nl(x?1r=(_>Zua#=302$43I<y1^sCuZ2DLv^*!>Hpl<XMtw+XwJG=lpoMJPk1c_0l5PJUYS3$2xx}9KL?Go&XXE5-ZCe8L=csY#7(_2FVEhqBA$k)?1~wnKx^eOwlf~{~IT2a0yx}yPJxK6MJ6hgu8aV<=2_+*dmm_8kHiEcsu!O}p({YzR^3;Mw;CH1%&uW0cl)M0eKkVp6pjqf2Icp|yq-nYr-)}yKn&*Q$4eP39^$Ep3XRU%1KhVA6@uW&mBE$)YK<3AWOFWb)g~%RT6^Tn|3DIRbj4MH<f3`7>RfQq|bTwHu(Wk)jWLb2=ob?P=sx+ycloc?&j0e_l8F42d3;ALpeF;11LtOvrVPkb%(2Njp1JdCIE$IPT@+g)4H$ZY?e0d9z!mF`LDilX($co@Sj$XKO;Jr|E!1`MY_ekcdY@{0&di<9`s_eN!@avxGhJ~9Z58i@m6#8fuP@r!&j>tQI3${xoB@65XeIuBJ=+@NDf=y^gn3qIDqzvDkZ4cKg@wseAoR>I}6Dgpy5hXG=`dcy&5-be_F5Lp!#tco4<mx_>PqO0m>dA7}I?)k+XI*I1y$4)Bf(W_1V($bA*~J3w==0Pgxj<o|uC+M-y(pdgvbx8b&zFe!n1`+%hrwR+`H^Kwnk6j}Gu-S?9M_W4LvCaQm<7QtC!x|C80m>)hkteDkApZ>Lvd;m)d^ob7|Yjc>Z1<HP9Wh?^+XGpY6~ZYw~4R^r#+<ZD^@A~Vn|=Pn)WZ^F38BA?H+oGK~|GmMp8Az6j2QM<94LWt_T1N=>jlZM}@owtq26#`3>dDR9NAxN86}SWr7yv6x+50=AaKMAfSwW%8};4raC0UqC-#6XmHK2HS7Kyv~OP9Ue*2r6pQ`*60Mejqh#eujvN72J<lKky(oZ!ik!a7Qx$gSnPDV2-q-`ItXp8qymk*5N+ZM`FRSN*?5@a=POiy2K1Mh{iLQ8JrwXJdd{^J<@qvL(mMi3htr5rI+lc~?nS$|Z3eZNH5_l$Xd~hKWa|}e)0Yq6!By>xd8mqcEZDQA#Je=i|`|pj^(G%{NmiFSsi;VPKto*e-EgJc<32o3$+8m%I6B?hnf!RJr$_T0(q)fwgQkne?1RfYg+4B@`nfniTABcC+A0*FrOaVqkK>Q0005>tMXEg)%r^M2N$N`#$hJ0K%1>0N>#8QMn@Vt-4!982T!r=wcxc3Dw$^{2@Cp#$jquM4DpdV{(G9M_z0O+CL0T+qxXpWJaL7}7Tf0YU?givAN%ADLxT7uPw3#UiGtK~VHA~t2AZs5vkVywz?8$b)J_ywZFrvG}qDi#Z2XLg4Hi&iW@A;CD!LeX)!*Z(JL<Ay&mml?dNeq{(=5lR+kG)bBsMC7|Q-KM3xD4unDt`tsiL{D*(Jc@`$0HV{MGU{1%-Z(?aY72q>+}I1w-Y#?w*M+G&>N*V)2KIzB*j_R8qQ{kXhvZwMIVJ=lB7!HD<pWUYNU9blCUX&VZwS?<_9J)tTSo=1Oo%e>*SDfa`*M48{Md8B`AbVj@%>Yl(za4`o=1o}GriF)ONB8)M>Znz|4U28sa`g})keng*B`=2A`;_HlaoaR4TXFB^)KxQ2seRo={#h?sFBp;v@;pB5brl@1B&uA<@=W@tl1uq?#;)TS5ehjBVjRm?epU$K@l-68tjv8EPdNHkKnIIVNl^Dioa775}h>7jH%c6+Ll82xcFZsv%%5f8j101B6@4aJ1*Nw840rxpk_4Q6ZCL(CJ)v#RT1Ol@3Ca*u)v^?2a;K4GR2RlQ>CAL&Q<vVI_Mb=0C<;*zP>xBfRINat(_z|mUNd);6Bz6*ogtVCp!p(0fR~&fFK6{xF8?$`8_Vwxn56>AAnDhQiW2fre0~blv8_(et^_^J|=O35SR|<AZ<GJK5!sjVV^f~c;IDmBpE2ynD3L)jJ4<_S)(&LoSvZK5xLXMtuAp(K=@WGBUrN`q_P(T$CF!wOd)hi+$}y2dphlh<}8(4u`i*iT0O}(PXp~~LyzE0b|RM!RL`r?G}Ie!C1=QqrIyWgrDgdA7-E6~w6qn_(oDJH<{6rknWe)$oEZedk3?Bn*mOIxf81O-g7;i$|3FXx>y*BsK91aLhEW7gwE%9Zg1ZF#eEkz|7u(>&!?9RWU7h&2?J3(F!Iq&xk;mFb^_)cXl{1cCViIW@zB{xQ&eC~YYtsp10VJT<yGdHo9I;xYqE2)XozMoHSWE@4M~p1yPm95IpAP7{Xw6YOBJw=Kn5{~u6BNz5y6QEEv;X|l&CowStAEz0824ZZ)LF0#@KBLRES&|5a+o#J;m40@A({OzYPna$p8Z?mR2+ZsD>Sbl<VjP+d)1jh8G8w<x-T^AU5HT$i?WFK<no`?T`y~wF8(;BOy%mRa*$UK)MF)uJh9SX6NcPpozaTGIYht;Z_XQx_MCjfF^nwP)fYFv>7=rL*tY~z8Km)wAq52KHPlF>ZThpO!9P;(_eJ+07aCux?&ROa5kDQa;3>-Y7B^gYrV%rsW$$R%YjUoPDXycO67LN{C~PcYP_df2$Rva#6EQeGZcZMK?=KzaC%5LaEjOMPc({IkA)-~+<aC-pP|fvHcKytjxLEF^A@9m6%3&xqNnEv4ezU&9cujPkfL*q|S;v0Ctkx$L@#AXh^aW6_J2l)9Uyhzb^AnxCXf*woYhaZ8Crg<eah++c!xbO_71X<S-X=$b7m+@8Oyf|CI5A;m+j!_A*dntsi4O@V*zSeMtW^98WUX{0-5;Kzm1c{MBp_1R(C9uJw&{dK!+`fZkK#xWshP}S8ac#W<Y#3JycPWc2#wZt6pIJ*f(!yK$a!yQN;OD)Qiy#*h;hSafg^1aM8N<Uk}5m6k6$#0xZ~^sM()Ep5?Dp1wVqy|s@phQ#YlDH4Vw9Qd8`~-Yb7Wqj$A8>^Ngf1&+O@c9Iim(PAUdLCdn|=f%T@rhLxB^5x-;ozjb+R1{||}OKva?XxNRQ8-Qh-V{;5hed5YVj!ZU2WkwvVAeeILlZPzFjw^4qOI?*{HoZSWO;x%lXy-5k_&D2ppDZ#CUc5A<VZ9u^8Qv>xer=LYoy_^hiOdT?Rm`wZ2BfnVI4PwU7VBIKe<i7ITs?;N<vh9{;eV1;Qf_G*`L!E>NO9b)$yS-+xa8Bm8v2-Za$!Yw&O2<m#wDn-b*A7JA8b6*KNS9o$TJTDfm!UR-PQiK#bqt<%Es{32d*>#fwf;&SmHH{+A=UyaMx=1Wc}S<j-jrik)+737nok2>X0i}n-WR)*z>FM{8D%c{UV;F_qn)1Q+JgB_6MsJ4!<9&pT_u|>xCJ)L2<_KO;|F!1gkS66#MexhKkr$eBd-5s$0v*eR-#*_yX)Bb_za74K9=dTCToQ0c}P;NGVCVpWZ*BP&z9(qdlWlO+8ya6oTme_s3QCZI4SrhhPj>n9V&lcJwmWr@tNn3Oio8I(M;+r$|+#=LN+=v)CG0sqK)hA-<%9|27kN8ySX~%B>-JFoWIhM?H^eEv?ASHqM&zj;k{0iO7^}H?e(f6D}kM%zvHE$7(vnfhHDM2|xzfM97K-oC&{_PTkik#K;y};%W=UDB-`XVPY6m6zlb?XSZ>-W$;R5m9}mHYo=@!c4sIK-fXCKY@RtRoMT6@KlCZ}u}(Tg$5Ve&QFgE-i%UZ<!$Q20W@kN%Tb&J&ER;%nVF5@DE4~h;eXX;KSJOVM-&W4{Gvb<pBJb}d2W@9Su3Pjgubnx9C~?{jXK^Pgg&s$|<>+J2Fc(k;A{wy$>>_3L!3tq7Iw`n+tpEc>Xt~j*Sm>U^cBB?+3zsP-=4!NI+IS~HfdCK?Ftk}aSJnNINJGjK6Mgw=(zUjVGHTU`&}syRf)buA0t-O)hXP!XPESgS9ppo@77=A@VtyF~7iQtB(hXNdC2C6Io6=N(A%BQT39Ny6hsZa7#+P(uB~x{Qq^iOYbw?H|)TiC(*%VMKYmK1Li{r$M$o$TdH=|~Rtv}ZLysSpD>X{B*vGemj41M4GOZ{BzQzXLR{0=MN-@qRcEF+-+)#C9n39VzdY|3baxxV%Ko%x3S&5#mvW!(%7TU42exaB_;0^yCIFS`4C)y@(LNk<eArwUQVOF<{2th0#8JeI--CQv|4uJy3p1dS#6m^~^+p0_%`l(ypr^v)!Hv9wPs@?e{ZV|b&{%&z2-XshCHOWcd)?GY!qa$Q?j@N)gdUyA?^=W2pqk06+d!ajZjp?bM)XIk7VTgfu0a|(m3uMezey@A&}i{qiqdBg`wU1Y&6b@m|V!2xa*>8>b27CFs?Ixyuz3r4R@=VdLFtr5rYoNimSRA*d{axmAZ=oikiI2i+moq~Y!Kza@wZ>;U;Cn_WyMxceS{t&i1lgua(q?2^;!yYTNcJ<0A#m{g$qHXa(`5Q2YGP@effqw*~y5tjh-*(mFWu<m$Zp4NTdt_9)$4m;Uwz>Brl_Tl}RLKDe!PoQ0=%H2B+gRcW2b|`=^lznEg;!aU5*>dr*a&%Kv#lwK(dP4nzl<o~4DC|z8@g>>o%RV_qb2`1x+<^G<y48)YJ27f?!yV;N;6I*<Oy8qwsYbbQG@_Z+mct8j)N>jOk};!Q4sy>vuwG@s+h}kxxtA(LxeOo*7(FHjNUN5e-ltoh&67fb3>jYB?dnj@ZR!Z1zmx|rkJWpNy@HPa7wX7!u;kw(pWoax`;0Be17-*l1rA-|7-9KO>dYxJ83kr`Pff68ym-&9vAmITC--etg#fRm=-1WND=<SRkpRxN8{Vz6Q##}E7DFwU`Kw;>Wev6^C;=AuY#^t<QMtqR!k?&1U94?IojA=6y>gn9CrNkgrF)gw*M@kEkC$*uH8QJ{384QQu&Ik2I#Dl2_D{4W?8)CXcRYOgJF{V7zWG|pguOlPoXuFUPP(GAhx~MeU!qQ7T2u*H#(rz8?4(^e){heb77@)r@+z|18dy#=xVh_4jo+VMV^$Q1n7w#LmfOt&Sw~=e4c>1q-#xf`?YjTj9ADon=1mXT=~Zy?n(-31mvsn-d}d>?+9D$P1Ux-OB|axA2c@8EgRI;PK=NJG7W||g;3?zjWMJ_5m;@tnelRe$jSZIsUbKLRyL(lV*-31@l)#6F96p2wmpS4*7kD10LPR<3oQ2l>K+KO(+};)id%hQ*Uth%Uewj#G$D;)Z?10v-XvBYpbL%}P_nx9#8S6nEEt<`Wr&>HvLi2qjvqNWOM5kT$MhR_lUhL9`GYb%nhPaB6>~!)^rXcyt}?A@aur3za8q&x!@H4*tEjP>P>T)Xvw>6;o0fb!{TeX)F}JSg(_#%MbiU(=Q`{2-S!*yIcmEn{Btb!JlQQ0S=AYaXy?|~Crqi}|QGQ*ycfV0}1rZc1q0*o^z>^0t$>NBJ*=Q;D_L^*SXy2jAt%R+BT3S*P?xoay8G<ch0ajseXTa;|BKf3prtO-FVZ{k|1?pW5O5E<P4TdZm*^MzY)KlkAHbyX|Qu5cKah7j<eKPz7c21FoNqHk-dlhmYB?fOa6^-~#x}s?#n<)7`q!p#?tU+1Xgf>dnc9D2t^G%gOdv#8}1$7U3Q5a?mU#M$Z%k7nxKy)0Tqfq59LcS=Z(xW%vkpM!ld1dnvc&MTEPN_EOAo1&zbMHaO?F#6B2f`yol0hMoyo_(ddR(k@N7e~2B&y^p>8%dS;*f~dyDtJ3Q~!gBS)9Ja%~(|-HTg$q48LU5$%&$d0?hD>L=U#VaE#_ZZop1I``+z!xbX4ZGGI)PaMIvU76e0>RyZ|c7)#x>1uzaXOt(q%VLidey?9Rqa~X9YFvXk^CfR}c(OWMv#1lx<ggsYR;hv;$KujQ4hyU2_L6C>O!x2iE+Z$Z6Qf*vDhWeK)!f!$sv7``l1Ht=g00Zkn&5W%+?*#av?1bcrkxn_$R|hk$gfQEeyPLUJIi0S&YjCQwrG@R*5X3G8EvYV{HB*aubE}Y45JYOJ%1#$%o^wf#_}(|0J6{qEDPcG<Bg63a*Q7r|B3(;FnBcJ(ZH=}LkV|(iJapXkfrp{58K_-4wL1(WEkctPSr-u`Os<)DjTN9!H=4LKxQy(|G^tROSP<<aBI)_<Ip$yVI3J_rF;Hcg3R>z$c6bnK%*xxot()r@SQpQILxjg*2z+C#-g3hiua@w1lZQo3)feOEyaTLm_V1IN@`a~%G}jS2GriGxuB}d_6Rr7l{5WxtU0<sz=3dccxG__Lco|Q>+cI<9NvBGu-m~31hxDsp>#Mkck6jB1={xZ>fit9fQKNsYPR}~9I%@q(FA+2>WV2BMrt?iwMr>;rBA5VzSo~Y06#_=BpVIl_^1zns-fut4-pal5N!-Ncd)BLUhg_dT(se}uXX+ukE<x;!Z+$!=BUhhv?Tp1u$P~vNE=dzIfr>sH2r6e%mNDmdFI+7{GZRi<boRiFLgXhw9Ey<ug#Ohwr1WFdEUz*yXx9Fl6+jga2{jK0AV}CNeF&kZ<o&Z1t<=Ln9t`RXZ|s@NNn8viLW6#)s<vRA>DuYg@<hh1D{m(G3DB^R=;CzANe>LAnMI++08zk<LI_UAQ3{k@b708%jdEsTUIgw*yO&Z}H=#Bz*yd@R&tenJ#^ZKoq^kb!x<L`}we|qVq7PRm#^BQ*!&kZ5ncnQeOueWiou~F&2qm>Kpn(6xF2Q_`d3w$PPYgWWrk%<?$oJsj1uO=pzZcJE3`=>L6>(FN`J{+j-XyL#zsD4JzlUE7zsG<huJtoaj@Q3;c_1VHMGC7&)!w_?$H}gw-($F=-}6?ggt2k3q_|*2aHtVm2Bd<pJv)VgyZN|;_J8tVlVzYkO3?>b3>0cgJS1-`l==&EU%ZfH5#gV}FuG*-%oRc&A`O!+VcK^4!jX7tF0S4}E03+W@BSW)27(?mQ+=lqAGjzp-mZtzVR+1XBbzTR&qlhJ`hJlj)BAZ&6Z&6Qqt{ZvPuhoGSVrQj{S$=j796Zf9c|9K@r(8IMqXIXI)a>}u3YsYtCgQA5ZzB}sW8rVYNy&PN&$#M8PnY%Ou1337|8#g>;`KQa@~C*dzH^fErc^s=vm%wwF$mn4g}#O(xjM+wvctxsFV>W7an#b5^sf4ImUS$Vu54S5$rFyS`e;30X(T6(qhjTgmJKX)+CyS2{xqp?`+@<=QNPxDDbv+=j$^7lsRzemDc6|DRF5~1)lp$(a&BLZHs3=wkLv@w8mWncfN;8HQ(|e@^f|egvxMV6CJ*{5+$;fQ6}u!PzVx217SD5x3VOd7CUL?*WL7hEX5jAMinup*oqRjeAPdIhQvP~mqm`AR0ZQRuhQ&-XLBG{HV7IVtCMGbK<~({?iIJt0-(BVs|qCH+ze$hQU3(5<FZssK$y?WskHE4RchxhBxpTi`m_x@n>|kiu8e-AZ$CNacEvM~C7YS`%E>{2^8U6dFr|M9!0@2nffcT$09Rp;{qNk=f%v55F2zB9I^~VN)oQIWL@ypiu%aL#YGGA?XS@^SVoh71kdUnTu<LOgA?DqG+}U1BDPCYh8WxKrT+fZibE9CZi$no!sNvaR(?1xyg0$9~3aYYX5_Ohpkxde(I@1gYVV!EX<MwXQ#q^}Qq0ccY<T#VL_A{5FeRzPeORLCl037MSezT#I;}fQvuK*Mc53o)VSX-@KBcFWK*u%D6H8+u)0yR16p}1&djKRDz7s>9+;n0abHi$l8mDqwG%{y#}el80o)UkVjmOi07g?MOW%3}}3dz*V8_nHr>8kwW1?Xz*|F*S0D9!^!l1|PF9#{Q5`ubm9)_$BvfSuU1FW~kQA-1yfu#{@6r02Ni}hz>;k&}?|XHCm?CuHq5nQXyUWlLdI_7Rv;RCv@gtx_jKLGojKA%`}KRL8Mw~jM$vu8D33-YgU7WY?RCfT^bcXbqm^SVrE_a`GToLdxO~JzZtG9r9c@qXTmUjDFnt{80{@|d3-RZsc-o)bPLB4yzRg^gt$#S^3S(KB7Z?L$&2MSz<mbcd?wWl*vdpR;BGW1z)1^r8}l39_s`+r8uHQF*ycYb#7sOS6WcoSx;(j20gxijgWd8@R^+lsW_|Wvl1XbaFUH<tnSSW@ntg?F8VE!f_1U^V9hf8OVaVV|pa?unSC6-DJfC+8clF5Prb1Z@J3GVh2Rj4pn;+wunVF!hf*sG4KC)d{3hYwq$}5NncwccW5}Adzx`;Y)SJ<-(Jry7c<%Lp{xraWowGUHb*t2)r!QLL)K6dwcZLZWey4oR=0Vv9pH46<`n#W^AWl1a+a%W~+Q!K1t`V{5H&TY~a7!bWh48Ye0@y4`~KsGuQVwPa?#V3mXV<?}{<cWh#4|n;@6?V@>3N7QUNElzi21h?=YNksh2KycWfvw1mkUG*pXyK6mbjY`nK1b@|_3EHTcS|yO3Yjh8X#zT`vB6_e=n;Ql1<kNngZq#JdisApJeM0Rpu4YG88#%SoxLK@o)BcAAw%~KVzD<jbDhjuE440y7%$uE9#f2!RQDMB0Z;W`JeOn*ZQFXzoa7kBJ#(!yE|3cRng0!H8vv8Q^3>EHpf{ULUZPxindgxM;SEnSSJd#?TKUNF(a1<Gp+&N{8QPgS)vgJapzb29cBh@>CJ~Tpa78+Kambn$fED|D40^DWUuLFax*QW6X+@EoR)ktjq<Zb&p3ZgsQNj*`d-H}Icqp0G`C;*`YG9mkHng_T7as!}(A%j9$o?<!5-NX^H{)s3V?a4+%wm>^s?Cg`68Uv?1(&JaJGoT=H&zV#Zn?Qk4BzpfR3vlK7iT;g5>epGmi|)ST)&VcMFq@*3*iWBqZ}j{*Z~~WwfpeFV5A3=tT%*2oGvM=0NoqlKi~4I>0V1YY>LA+u0za*%YHzsC*5VT=vc#o<$8N=(oL8gPjpB}w9Xuz7^*tG%Me*6l;{<p>RA*em#}1WbxM#^d=pAepAh3Kag-^leg{rWgODhWq6wVMDEaH;z){`eQqx%-Sck%h3}BM9^OdXt$S&1FC~Yh44-PZ(MrzE&A8c4$SBK8SC{3p3{<~9)AOZv}s!H!X#HPZjYZhMcHQOw;AW%+{4Y^#kTM7Insm4qgozVnFaReP4WukKmEC|RE7#j~k(zmgtwN?#C5|*dlPv8P@$h+^g`@y{J2n9av!oBmlLu=E;1Vhnm_D9%}!S_x4RXHAz6A`Gg<wYvDV~%2S)*LS%6#&rWhpmh~0k*Qm)t?0Lh5ig??dnS%UXykX`9?J^YSPUpq7CP0eu(G`TaY~<3RI+Vb9+vq5Q<oyi0^Qn@;T95qn>-3(OjQF4MkzdUCdK1mF%cAXRiC#I4FNJ*TbtRhm16H-7iG<h3ViXx;OL3Bqj6!-_R*+<0yiMtg}tTdzL8*F`hRCG8yz<FDxv@!o;WzJd8$KJGAd@*JCh}pig$>bRaEKv$}sV{rIG`?B#*cys9%JNHy^yd^WmRP1&XLt4IYkqi@4#Ec%NDeHLKtO*(oJ;>LtDTF35O38*nfX&b|7y`4*CA=_D8)OlmYA($NwO#Q}{02~D@%PAW-$bUrwDaQd-*#&?(ripwLh&YgJ6R9A|Y>_&aN`itVlE$<c*Pmm3qq5l=&LHLP7m-VE22U-@In6TbQFA2T!e0-b7;T&7=xxZ!7Rwe>hXmBL3^vt6M)LPmDO-pA^SKJV%4M*EWjktn9Hlwfow~!|8O9V^{$`>Xi~0l{M=qOq4XBop8)wT)mF-A3Vt<#_z0(?+@oS-zH`K8!y=+hydsx^d6%wOR`(hoS!J!TBsNrTU?w-;gZyPsd5MV)sI63n|*xC!}_N$^J?%%ZOKm@4|g!&(b?cS`-5oAplL()OnvQ_l6Bb1@X>fqs$b_{!x(a=J8kWyRQS4&1N5-OI^NaN2iL{|y&?jfvM6p1n6Uq4VnJ@<cmte$-a*D*%C2u>?<mIlXAlW5o>@kOyWXQP)!=B5DhQI>BDf?~>Ljouka;~2-1!(}8v7gyilS&tXa5miL|aN7D1pJYS*lAxmz@mbX&ODh|z24p>JY~;Z4UC<`xl3QqXj+%>jarm{qza;!~vl2e^W@8nEBINj)U%aE3ftE5(^P&XJF346K=Pw-my@)O;Xf%)@{TiUcehCc<QFgZA=LZGsbndI7mg5#s`SO%8`8KVRT)@W7e1D|hR00=Fb{HVlWGf{0d};Uqr)J37eX%-FiOkGbPQ@eVK1GFfBiI`mWdJo+7psOH20B~vT6p+-kBQN@*fb?)_P~iT6KHBxw-W3I&ozk+rP+SUyfh>TP`D;%uqSTB65)b-et-DS+|}Sgq-Fn2Q~?0t3Zq(*EFTS3Y9YXk22S_8u4oe9%-D}ZV*A)qFh$`69em^P$XUc`Zqld}d&Pkc#5_l!AVnqsF^3V^l)^{1s9nk<ZTZi9v-2}b%Lc^CIS*t?Cp?q_K2|dxDR(8!e)H?mB8~cu1iEB8wzB0yP402|W#7mf`bEn({J4pPH}tIf`P7!KsK6V6Tm^-P?FY{?Egu|bWPVzaAG#aXtm0jYc7uYta*|C<TE#-efy0|jhL@XOfY-%UR2q(W=JBtIzoGfCSrbd0-SC-)1hq(kWCM}(^pHQ6JAZI?sQTkGeRzRJA_MA>Ej?Spywl#Xa*MY#v%%f_I9(Df=N5^nkt=xd$dM^01zu<Ic2ZH`gDBIAgo6TCNL&8Ri*PK~s#XJmm+fbl){w^DDZ%*?v?_L2Dfs(1TZCIlQ{{H1Mj100)Mb3+L;wq^&}lv$!_ONr&;tu}VP{v>VCG<IP2a5s)BpvcCGmO+i=tl6Co(4mNAU95nu=oDvJhR%y#3D>_S?9GqZ<t(0HAT#t0-Ehf|BWSNmbFn%rs(LiW1qF>JBbXnW(=+oejVs1S4M<v1C$gtG6M0SOnB57c7*98hDy=cC9-!>52J6SC0_>s-OQRK{gPzO=nP<05Ux*)n(6n@9h-r%tPrx=H4s6;fw|i`P4j9hWfImFPrQS{HP_GL%isJup6|Vc`KZC#DGhp+_`*M;A?NN4SqQ~*xE;Gyjf>MJ8%7mRgU<spUi76vtb%}cHiBZu^&RVqS=r~@0*tJjO|K#G55S-!m~OPB`9XUurZJx=o`GVE3yeHP+!}ws2T8+gC9#dIG#4f?1p|KbIs5oB0Mre!fyi9d(N~7d*z{+%v!=gOI+b6$)u;}1F8YQ1Y6>f1^FY~5+9ui4{s9e<6lC0y`qF_UC6Feq5EuQG-X6Osik;-Aq(b~SRez_@8DAN1Jw6yGp9V&q=M_fsvLfVMncOhI8#TC$vaJT>^Vpdm-EWt2~p%zl?X5LysiU}J8~=(8%t_46>ex$i@g_n^c^CklP%Uw?>p0uGPjT)J%aK)&wi}z1bS9Ffcl8fd78H+l6p%K3u~59E#!Q^Xo-O(nTJ;`bOdvXGA(t`gs&vU1Ojb{?y@vS0EFUCM8F%S7E!Pi4CD74X9|$7YweO=$u*&<QMZ_}q7uGg|1GFSM1@oe+6?IW3UsgypWu>M*;f592t~luLt7(54U7ebRg=>+qsBr9#@8>2aC`K?LgYASi<la!FV>b9OJ+fphaE`M_mM20YK?djp^qz4_#wPmBlzGl#4Xbh)bXYcWzjm)?>hDOF=_`K*GS>skySnJL^IR8<I5y&By5q5)H2{fjBzz8-ZY?O@&rB*rcw(LY&8eN3!e$sr=Fg@xg2PZ5i*4E_-5c#hQ3ct2&1r|rPz|o`M%}w{=!iT5Zw&<ACOTMS0d|r!JJMTQa@_1jy+fZ<;J=>GgqKgo!L~dvN`b>OfEF2($L}0dFLEYzxvPKBZp%)n4b}DgCKQF`3aG5^0&@!)A~2{*#L(Qa=Y(o78`v8RNB^Y9?>08pp+V)NLmM{L+-e(``rl?&OtAytBcbfE2jvZ2(Y#S^Vzrs4Y!!6`t?!OR{A)qRhi0x<`2h;61a!?c0{Qq3%xw`mI15KxusSIg{jgAfR4f!Jk!kH4Jw-|))GVYV6^F|-}JXQf>S#-0dZ#Z<>;$$<Z0OhF(s{h;+d5Dh+?}ybMB_zFo5v?0J)1K6)9O``!z%Wtm3VqP1y+S+$H`PVf#(qA8d0xv-M6PG1=@lf){^`oC#+8e;vP{W7{CQeg~EDI}3UTm}hhdkOT0yZF(D%?C^Ulng|~e0IJEoHYA(|yWO$`50-uVylhLoboU89eN)8;g}I9p14)36m5aqgpo@5&{@mNycj1+N<UTwQmUfH=?Btq4Nq%_p>L*<*8AMuy8NtR@e(YfiNWUEj$@=<hLFhB~gVfaM>r10_LXtBBwvM=+?rx%};Z!i_PUy*j_JOR!t2#~!+EvoZ%c~if0e${Kt{YQCcshUY+OB3`soP}am%fD3NU~WT)jKx&<UjBfb3brkC%TjWRq*yy#L@HY!s5N*_Z4NUt;tol-9^P<5+JcP_^DbUvH@yHGQQM#C5H2ow@cO819+>Ylmeoh8<kqV98kz%rl$+l#*OuDg$<gsM~#>dOxpvq0!ZkUnT(90#Xu2b7`J_JTt<*m;{_N&UnTVw>im=zRi5Y=Qy7ijE1?H3_+tvx0W^*VwRxH)R}BZ`bd@TavwPCNwDwvyYllM3CrcKCKRrUmXyJdn8h%pOk~#OTFYF>ZV+`_H%;hX#+7BaHg?57wB$@ND{-~vvm|^gnR#}R|(2suTDg<O_f>zi2!6eqlJ$VfrVYzG}S^&07CamN~LhmZ|`dI<uH&5OQxWT|Sa}Xa3R3AzN#v$$>I(r5?pV1j@{ekC5;L(kA%$$^EO+OY1Fxz<~a4{A*^C=`E0Jo}uMKHVl&LCw9-sHx>Xb!})8-|*njY$BYk%fwt5^4!Nd;*Xp<f7pN05H6KMNf=%n-d*UY~)2~d8ugY9Fu+QKe=$qxH6Xf-B_;5JP>W#EbCslNi5a_#nMPRSZ0l9KLPgu_~Pz&=E)chw=>$m0`67G0s66>ckjL9*l(tArpYY;kiNICH>cV8wGt6vJ{#D372}eqo4yxqq>R=4LmRf(h*kmIiVFpAim~#LzFePJ*6JbW|G)E4dJOrJj(!tr*fD2b#=ha5(8oD`O(5WQEG>j;b2*Gt#89{6DZFx$a_mg`7=QLwVxL=ZHbA5Q>ya}^CLt}F(mL@X!;R%)I7gZhU(DZ<s4Yggb7>Ys6K2=4$Mpv!>5H+Bx5`Ui1B?rf6zIbO)Hqa;=JJp)4(1sYv)CNx;rPI|@Xu48KtLnXC9n8fE-0?o_Cu|KhpO7rBr&&4T{HVj#*jM%SYz+pa^Du6P!Jeli9-|Bbd}0OGarDw$RHQiAvMdHXHB*4@PXv2OM4q9Wp21SvO1ks=|$ee^lCb#>X`RS^L`vTNA5}<TUaOXY=-rMLnLU;DO80W%C!Tn+=T3*6c`PIGzr%79kIgNNfF7c1Vvd-b#CAQ@Z-xKMVjIFQm>jzV3p8nM)(sFwy){L<w3CsMADozc85lPMSTXA-M+_B9^JM!SzV@Tv}aS+q?a%C*;KTAV~Ib4aCw~<Qid)E{CkwG^wKCVc2H`u;7^-P9DUur3)(2_LD%gZyzmMOmWguFHFB9GIqU=)z}L_-h6)rn%hIp5t%1RZR(jK$*#zRD(AkG)HQS86$!Dz}2l`ttfXM(|!!<;$Cy!wm{y&?3Sx<ZoI-5LJ0S7In?zTSL(R?V*Q74-X%|Z8(HV|qnnk*N~y&*Z5KivHwNo#W;By9@!Rjqo`?3f5TumrzVmpsrhKhXeO&s!HE18k<zNbZEYk1)eW22ARM1iCc=5iKq?B*PA_<n#r1#uEIMsJHQ(@dcRDfTMIFVik%t^<j?;>Fh@6-_o?Hr>p&bg#Jh0LvTVZ{Pu1j$%tf)<WU{$I$#AzT3zGRPy{KhB8T`bn(+RV%+v&xpHE}t=sayKk)K((^KEgv6clJZU!eIVXH+R0DqIW{U8=39K8>U&_Pf<g0SfGt07m+wD`0OrFbu;m0KMZP8jw+O;&~vgZ~UuagH<LLWRfYRlu{D8bAur2XeC$zjsTkgpa5(ah5$y%8+jPiP|>J@G0C*7s->A)cym4bvuMIh&`^1gMf&fd14!gWa+xi+u4R^<u04M**}d(yR+sPTCQ}j4g*X{X=8pAG%G&MHIb+ftl^c3Gixz_eXGc%T_7b}{UuV<IZha5^<DR~5>CLV?*VTR2MgmFE$(-AKe%^}$KQ8eg6)^AK>(e9{825i^^@$y>ii4cV10}n&v1|q{M6d8eV)E|Qccfg4J0eVKo=$s8k*EqMs?~@D$pWH5V0)l6jiiy9X8BLr`cfWKp9<c@in~l=0z-jgE#NwPiGx|YZ(C&tn!(<y7%y9Y6jfPz7|7bi=%nx6IG=|hK>!3OS<!k-!(`YczqCtZa3{_^xl^4Fwz*z3k87k^GE@Bcu74W=83NFTMulzSC+TUqm0T|x@VG_**eJPKj|)Kx(SED}-e<Z;L68pBKp-J>176PRaxIAB=w?mUhN5u8SrVLzql%I?6sm>dL=^`mI2n0hLLG~$C9_MtwlboAC#IH{`GjIA5skEI!)XN$t(BPy;=xLiDykQ6M&Dm(CW-hhnUff>{iArKZ}Cv{1a#j*Q3Sb8mj7ekk+{hXv$P4DkMe6XR^wO9b7mL*d!cP7euBoB+S)HD%as?)$Svjlf8xeWZJg}7G3FFGmGNyCJc1@zmvL=$7qT!Kc2(bg+)Nk9M8zdjka6BFmkZ~59T0NVY2R5{V0t?E0=AOTfto^1U$e``j(xwW_V+X7JgI8`H2FtMAJd!qS*yF`;fvYn3)m~`Gl0>TciAAzxyAv8i>$M1qc}-x!(b336cP}n5|Km=QzWOrKFnXT!)uta2^bjqf;^0+hkgc0$~UOss8^QP_@G55?6VCAE99nWhq)rgv~jkjBsMR87}jYx79ys-*Asp56{}!agg)yd15si_<Z{ldErsb2qc9=(xc<@fvV9tH^hTL;-;+Sb3+et;sxDt23Ktlm4N;$!mWVPXsD8@4Q-f#zye_vCS0Z`jQ6aCy!pY?`+2^maJ!^*3K+y;hcG!bQvDL+N`Y+FjL{i5wXvR(Bv)$+SmzsgTp}=@|%01vOD617D60^=i7noMjDbTeh7k%8P(5=-?G@i_uLaoOSB2I)>&r`t<!!=;CeO@#_6DaS-lR&UFU+zFO^QHeI*yD!b4}|CmVdY$tU{gnfpI^lx@5)BQ(_iF?()n)>R1Ky>8=)FzD(j1%<9--9hqJT|XQ>#hr<B7nFMlXio!!USX?PnNMBfUNptf+|*<ITf#GZ+kcCkvvFalMfc6FXI%vJ-#VoI>k<ZT0j&T5~v@4tW>+iw&{U2)IZDFU)I=Q|rL%&So!+|4zE?ip*EG&q-_MkSpZ@C=_GM{1CnPMiI(9UXZ~Fz;i;JfA61)V|ymw8x!T2JyKttX^=ByN0m)f#+XUD3SvPdIY`DKlGsgzU20MpvX~<tG37amJbc!nac+~TdqMprAd!u%rT+S@qUZY%S5;ef_X?$VdupI;%LS7tiM0F2#CHFQ_dXfoEL5>y*^v*eQ&4OVid^~uNz_k>>s}eB{5!M<zJYr3=Uk^^paIU`^~3}!E<e9Qj+(0nMS@jrCgt2C?spl;}^;hd@prP={b4Pu~;p1$izgdo0m^@PViXxu+`aU8KW?@CyX1`&cv$HbcS8sOH!EXZzE!&3H9RNT-aP3f93Q0b~TylYRs+qwLAtlns%2rP(Z;vkpB_SV%;R)4*WwPOObi~ocJL>wSv<|)R1fzN%FIzPqy?aelnAXJN>9nAZc;HcY>zHU%-)p(=DF)PY|ye)7o9O98;EA8e&K~p`JmsJ@eb2Y2cCHtcvZ0&#7z;J1G0@`n)PE2d_SNL}8Y1=~Y-+i-OR1D_y*kYBj-mh%40Ae<2JyOko!6?3f1Ur|$}?H(kt4*YjNA;0{MeU<hj>GU|UuK>ai$YF2*04qvc&`--jbW4T-2<EMyzPsq+uCgt@49yTh;1d?sI^EXbunT+vJ2Ak%2jWZe#`;e;4PPx$=zHgQ4?Jgy&u&^K4;p$tMlau9CZ}E+!0)Y={+{8A1_d^Ep;i|nb{ci(YqJ5}b+*LCL>uz2(u|AqLF@Q*IYotPY`sy9b%qvMWCe+@cr|B|7YCrY&72;{!=z9Npa^~3jCpKD1U&T28y&r`(*ZHAApzA&XZ5^`_v}EOKlNL)X;0hkTQ)WHcayK&m2n8!cFc1z#P!-<<^?b@!X2CnNHmfBbwyl$6d#N0;I}<>)yYjqC45tYth3d9O6jV|<6sAH;DLPc%8R3^%?1M7xLXc@-oltcpXcvY>n7UZD4XBtYyF=i5co%Rm5EdI1H5%K$BC3ns#rPPdZ`1_w93f&x2BqKqNa_<?Ujit>8hVxwx(J2L?%CEgU1LLdjmmDg90}7ddLEP;3_8iBK62+jU$zpv%!|JA?qFN<m^^*;SnF1Y(j^f3gw7Xri;yys#{$fB79s@(QR7@ve>kFp(Ysk*x~v(b&CZ}TpS-`-;p<G)d-#YOry&)~s87#)kYY*SpUSX4)8Y|WW0NjFjrVf4pSl?yG--%li*}1p4S-$rMQAP7Vkjm<6l0}s^co|X8{=oT&T<*ZqZW93rWUzWFvt_+bf#$20;Die%VvXRE}99|SeOaYm*5`c)dNFXl{>b*S@A|3VvF4ilo2saYRHjsM$I4MlC(5@$bEEjTg3TanlOy2f;IXk>=RfWrUlK<9fb!TxYRRbT1tk}Xuvd{$Z0{#IO7RDOIoePnVXGTM`R6VNw>V<!i++1cLA(Nar|61Yh<tYlZ`ILuJ<r9%o?ah&hNXem(+sP$?P|}$7jlokjTliMVd1f*qGt{>M5n+pmx+nu8!e~Lmz!ePHLpmOXJi*mfb@j@t%a+!zT(>p&Lh5IIiO1{S&!nJ+jXFc|zb8?e>-y&S2OU@`bsMi~xLm<ELuU_}i{#zN0SUR{;{VY*7fB-To{aiu;OXZjd=0U4&aC7q(ilYtRU`jL>NfT?wK=m-8%dJyZ5lhQa;(N+<w+b7d(RG`VA{L<cF}X=4#X<RH=#dcfmD38vgZj%%r9d!!nr6jh0{8Ub@1=(f;XTgypH&t;?9*q~;7rf+ja3_NUn-sxS|=is4@#%6$RVH2q~bVDe;tv@utckyzob?%LbBi=B%!>K`8A25mnJm1K-Bs-nk=xq0_D75^2u&%$pzH>zIfW8>!rHlR2&kyJx!@oCX*QTe7s<|13M@VEAm(<ty{hO-;;dX8_g)dc8ZDTJ=9S{-`n+&BO21Mr&5juvrLoJW(gd<8HKz@wSt@bQnrB%8H4?QE~AxCLy*5wGG3Je3@6H*Y6jz62W*@pYjVHeVgs?e$fj+%`R*dlp!@zl@tr+L3X?r8`v$Y5w~xVmzXZ8@>xh+m<2b@u~iyER=pNjXHy8zP$Y4Hx+@hH1{goducU>>pu`YwG5+dbZg)dIrx$hN#R<%q<1&FTb7MoAxl$HmOM_-6SgA<aIkq%>4l|0T`CFIB0x5(*vX+@gxObVI#H$!qynN5ljLinyZP#(gzF5AB8~WQvR5Ny+B!3c53Z%Wym-i5`l^WN1%C@qHYP0DxzKyG;pmeL%P;|p)54O%c!j|eh9SLtVqFFRKekmr*8a~UKCiv9rb`pqo<Bi7TOvTd!HDd;DvK}Z1jjr_5QbMJdXrbr4a#XY9>-Q$xp_8GHTL7W!jYuDjuzbH(*XJtP*J3?fR01FW(tJ{FG+ZG+=}A)VQ^$^V5FTTi{qo<_T(vhe&_`#npblV~TvOf+{5H{0s&5n*kY@HUl^Bv4lyRSZ^Eqz34O=ps>foXpyw&uXNK$igo1T1tK2iuqX1Nm$i&hbvkx-fAPVvbs)h}(e@^n{n=#^DO^Zxmz{*rzav}}YxllIB6QAE@TS<1s-DJe<p`Km+A0B*XMZm@V8raGsyrrH;Wh>ImOg7DXVMe(c96)Znm3z+E)YdD>NYUA1=d$Oz>U<hhoo|tT9+j4Q+A6f{>i49)t>OMEM^vF0#QtpOEN)~E_{Z#IB7s*m>@|=6Td0>gV#AqBDMlNKHd<?z#Sh$4aAL<j596_bnQw=mLbxDDCn8h8A50rm6f6}FI}zS24RYL!$y+aTJ|8u9-^L&NITwtBcDSni1LpI#ma%=swrv7LuU$#yAH+o_78!5U1Mt$c-A<1()g@Gf;KMV8l+@dK=a&$1QB&VU~6c$UfEkKu=-w85;IT9`p^78XS*)m@4Mut@L<!RwZmwl!`KQ)&~j^%wAhM#gNp84LHJVQ9EZ1cFhr`TP>>>154#QLWR}03z`pk=fzn4A$tE|7JH*dyfCE@;Hm6n&#|<dXEVnS|f->{K?hH-dQNpAh@3DB|3^epMX^ie|47ha2WJSCcm8$SE?ZprpkkNZts$RyFMoEBxzLoHHTOzP$D6VyOx8>`NJXF+kk_Gvp6!#B{jQ~k6h`CL=#HDUZsnmN#6psgwn#BpS05Dn1eG4-|WK{sT_cge_L5Tpc0F*|2i}(yP`&wfv%sYZ62hLmQ`cv&vT{5-v5;Q&9VYe6_9MH~S(MvC99gZFp_i>w%MWCPj5|i4hjebeWIBya8S1l=wc=eQDCmDq;(-!%-zZiDqs3&sqC}A>Iw`xa4PavPhO_AD(O2lp-+YCdNA`i<(bQDmui)m+m9&+A6eg>#Bdw1r-@72-+Z_}d2g#k}E3*Fmq>SWOn$YQa1Dc6;rYdx$Omm!v*Q!x!F(G6!;PsuQF-(<H2tU?2$3j{e9!v3=b0#IFIWsBl~5&TSOYBBIGp6tgxPQH{=#sI?eu@PBALZ~LnF+Q8ad8+GKJrTg@SC;q3uyM<*-_C;ED3tA-e&cNiQ$0w4Eh`2Fb=|f4xU{q4i`R8!c101eRe)-z`Qo;7>Qcm8a~H6?_Ka5T_1T~wCLgXnP(LW#_pLTk^KHQ-#4j6+c<Zt1((j8@;-Im%B4ujd7&H?=W+?jiwk@0PP*gIAv)#$lL3n9H_@NIxS9amep%|GkPa^uoVp368x+EEFpYh<B-LZH8qrPZ=Tog6F)`2CTka@Kq(@txkz{%t{B?h#ik0S--lcp$3`?d0T9SaDWkn&{~5lD)MWCv)nYye0c-&4n271)3;m4CZmMH_g?tc<0A=zcco{To047O^TX9YKsZZ5ZdqM(Cj=P1=A1qX)E-FYJhUK2%n>2TTaQTZDfc(*aYo<B#zL=E`CI3wwA|whe2ncBGC?Og~fX^@%jQO-e?iP>`@<KKcP4_mAev{gJ0NosKMX2x+e+!EnJY7M>2bgC4*xngO!YKo8fvX3(`xyPp+><yatnq)Uo}X>nY%X#=1~_2rGh6h%V7-z)FFn~S*Y-h~^s#vqr}S$I<kL`#qHF)iUrti)Q{+^y%9f1Ql044Mp1Wo~I)vna(~GTh7>Gtb%U#|#%&?E`4*yGTJVbHravV#&|J*Vt5mcWhboq^;}3?m(?VDruH-VMGR#S3rXbt>QuD52E4)I+Qo>cCE}AR<4kSabX!|tIe^y=BxiI=&`%Hx8eH?!$NY3$wz>zZY>D<&NT)>+EVOw@2sX^Zew0P;~<eTE-6Q<ytV+>oN0MW+%%{*H7+C@w4u5T9B-TNJUXo4rgqyR1uLij&m)ryrClk&%OtSw6l@+!+3(@)P`Fv30yudULMc|mQui*9%#&&9@g9&n`(_SuV?(jI-J2|HbM`9oKZZz->0L&hhrL_AG89mJ)Vs+lmI%V?puIY%xl=$8a@8=)Q3Px(A}$))1b4Y2#@|Ih&<BHyk@e2q_=2b}hMqmnchOtd)$cHQSfDfzVQKr#4@22sd~(A4^;4NPmj!NzSusyhd%p+VT*D4A<s(U`YtLXz&2-9mvPF8-19CFn+`f(E(MRKf5}pHJD42MV%9?k4KEtZGO?+<?RF45OPQuuUndN(f)%QE~&lU>&=J3try45RE`<tjXW)@f#6$A0`+vVi9W3s;GqREYmj9jt>nkr*-SjPTsVR_ZxVoF9`u%|5ROM^4)$nIHM5~Oex$J59O{cA{%G5!bXblL`ktAP{ILa!jY^a0+46O^F_-e8ef<bA1Cfq1t<DSV#&o(r^{0$TA@C_501I2{0y2t<`rL`48VQZ#rEtb5xM+-+R8pa8J##M_|_?b&<x%X$tn$&^w`ky`G^XIu#c000OS1bG5(0&)Vbj9EjPWui;Zu#*YscKr`<VBkPWY|gz4=Q|d0Q1;atuH>tnL6}h+!oQ6rM7jQ-L<~_Z*JJ)5_2tbrnY=YQ9tLI)rDJ|o$+ZSe?aa_uH|wRbc|AKJ$x5PlsKy6TjXig0ckCikmh-}@Hla{@&pN(wbo+|4r)pVeMl2gPsJ3J%b1W?xnNyS6r)Gn2q{?Ld!J3*+nUk=c-T@UwgWv&3a<ow=d#XYB=Jp}3=`CMliUM~E03D*8?dTZfH(g`P-t}5uW42g4b3<LbFCJ(Bx0yX?fYW(635)g7G#|^!%M`%B3Hqg=1ihQ2S3|hRI+y9H2V?J~`pe2N+OzVHIb0_N%0-u?Pj@n~vZWraJUVn<phP)vs0(PhSPeLDvvD<M&F>?bFJAx5Ub-_k{NPZVr9QU&%a9SnE`MEkITjQukef!qD5X48)eWMV6pyDA#>d5_!BCfrkA)mA3*+KMaB*=kJ`m%A7m#PGzhs)kQTpy=8+CNA(aCeuZQGU(Xg*#T2e5HKF&eja6ocQKW<G}|@0qsohujW=1_5*RI>D!#dv16cVl#ao9H{-~9H{jzmuf@7IG6>YRHL*h7;U_H;7h5;4Ud5t8Lk-_{EF@{)VG7tVWD;JGFD!86C}Dde7rjOF|WB@CrG%LDwlI9N653im3rcyNwqeW2Mr6X`oQABj>j?!HbmK%EjBxen}Pu)?ILlUbg~0Za8MjCZqU~!C$UvTvRPnQus&#LyVb0T{TXs#NfZmnpQ(?v)%8(r5Y&9H{;45#(z~NPtcHQ8L~u5En-`-LObS|9R9G=!P^lhHM5``178$A=Ro_HBEUG$iEHb9)C)*A<UGMkQ8a;uOvDW;_rIu{fDyvc^spImvzHGL($W11iDMb%@`OV1cA?hr&h|R|EKF7G_Hh#GL9hRpbjUs-Q+q{XEm5-!PT|1L8)DYfPzWV!+W0mpe+B)Pk)qFUknNw5aIk4Pv^zQ7Pe4~#sKkLm<F27}On=ZfRXCvs`%i7$lKFX46v%U>}tbEM-ksM#2cklSGz2<LaPj0y`pXY68A|9YjpRDVn5Vm<E0YX{IUhyeyTQcL;&t|h(b<BPp2K0k9K;G-^ZXPvk+C4dbW!-G2j%~wKiKD?2l^2sWYrvFgxq$|_;f*0~)0v<LZ8x{`xOI~6)1Hkwmio~7&n-1webSBDMc<lkcQZ=HekmbBBq1?EHPfYQMW{@Lt)LP}p${k=3G18)CQ(5FiHvCpcqC|odnRqFQ@VamS<2~Mnz;0^=O#BP{edJ29_>p~vSy|eXHr);(vKkB$LUH6DX;VMnv5~SO?qWWa*=~v=Do+>yo2N9lg))`dL*keOUD#arX3I&Q4e&h^0P`We;&thky*2@EgLRAn>ESO@|Y{caUuy5AQODT#02HgHHSkSa;S!?ZDdF!92_7rG;H7o#+h&|z<}U59Z*DldP15y5vWf&BNAdIHxSDOZZzC*HX=}(ibZK42*J@{mTE2<8cOMd0S^$*jnl}X=n!!y!UzQ`I(Hg*6$54mhe;WXM=t)r;Dw-r=y*U9d)KM$U2QJC)Mn<^pl9#(n<||%m)o5(F6*xTvvo)S<Ak6~f6@PH-0|xK2<a}hDON4fIi<}#^s3HqQT4HR)v4-t)$?CE9i5F%8sl!nx3TPI>!x3}GSi`I{Y7>DELxY%>$1mC@ng2%`PgmZMw|=?Ok`8>XsR7E3CzAWtXz4Pf=<cg!=^(-8Mnl%ygKBV8G|!+TsJ@aGquYiF6`bnpeyqT>QNbF?fQTyU&@>JNSbJbZMcH&GNldDS68>H+74li`DXg~a5Iw0usy_mx@NUAD2`_OKxGnl<wZ3#<fYR&B7{J@>@=VTR!_#tv_napp(C>@@3&6J2S(%hFGB%_N+P*bA{r!0UG(`sBK5I-mJLW|?Y2gNnaw<#*{(*B5z)qJ7=dk_R9*IG_P$*@m3EzR&MXXg9D+P@?Wd`Ay4Slqt)@0NcRvX+bMmk1GnqgR{Z8L{-9#rSYUz>OP1Bq9mltx6t9#qYO5Cmc{DYc9|C5J)-CatpxbK|~(8NKnV{w;)NG@Esa6xg{fGU(p1qBKf6dKJ4388zc;MXw`S!*@WR8W9m1qF@-&>2VuDo|6YII041si@`Q;K5?5SXh8)TyZK&Qn64`9Sj(d0g_NapY2-RWmEP|XF`&Ycr4mNT$mz}NCBUmQ}g5L&r=yczMhW8L#k&!eD14(Cf9?;tp=Qrh$M<oXnj&{YNL~PYv-?XxK(Al$&b_DN26TnG3CGP)hd(d$5sW^R%MIwj6!*q>uM7{xSc=nU6!ItubLWBP&0F$^u*a~m2lP-)G^lJNLV&9j-$*bwN01m61(TKtM9}3ElvD!SKa9&$R`N;p7@{Mr%md%F(W;k`3_HeNO%wtyVc_M?mLWTCrw;p44?%71so2J3@Z3YA_&2tfF+SQP6X;g;e!CJ94wB5>Vbk8R1k3@Tr3C<B8XIQ0R>I~9UB@d<4}|Wk41w;Q5;8E9tN18GEM~K!m(VS28m*njtmA(hX9HR6QI`CnJ54O0tB#_kdO`tK-r@5Gd=X3>o1a|NyN{4ezdVRiK@<z<o@Y{TZZky?6EOhRaH-RzRzEC$sY%)Q_iOCTz`ArS+aeYHJx#jK56gWNFQ~a*$ksIl~p5(?z7Q;#>^~5?KLD<r@BIR%}#DjoubyZ+gZ0|lTqVh@b{(~hHR9u2_A@284cXMY%^d6hjm=20DuA+HdP<eO&OIV9Wosp3yuS2^KO=LcWeGm!vg#(iAWIN1o^$koRpKRr@PvsdUxeyi$$^-dlT`@8NO%zt?R$B@GNoUtYM~j$ff9uo7N0j<-!3&M1&M9BTR~j=02Gu7j;Y0BR#7vRT*ZuQ#ZM!4az+G?L{xaDgo2<x162X?Ap4;Our%5pIqam%SuW4G^)o}m9=A=+PGHdz+gCyMiUgZ3|l_b9BxT!5mtYFq$feqMm|LgK~GFaH?5-4rX|p<UaexOHqFw^1XfGnA>uMIaXDFmtpYOvC)L7WR8wXrmEv~sh@8tn{6rHC#aU|OL{CFjcF)f4%v&EPr|08V-MeRZ-P*HpoK0esg{B`Q#4Oy5OU`55fz4Q#W08qj7YvJr`FJ8ITF2gs8Y;0e=e(&uplbfJ=bURzm+sz9nKo{obLP71@%zo3TdKFKNT-H6_U^3Ndn{KIg2o2N6tYrVgQ#pS82S^ROz*NOCv)S9tBotp)pqXKMx>n<tTa~4bj1<$0uxaH6cCS$<ne$&AQJVY)A#{!!$}|l4^oMztgpgOd(SrcF);DQ<#$0t3)!GjE!3;rz!Tmr{3HWs5|9h;!C|2#6Yzg~dU<D#7r=hQ^cpaD^C_etpx3U0{4B-gn*EMy0E!oqHFD_iHv@hSXz>NA{T2{RMO-9mvN(0TKA~I%H3Ywy<o$w%qTmUisUS&Y5{b|;8cz2I>63>!=hu6RoRh#Bo!PFZa`u6xax-Ur0aY-{jwj%tft7&E2_?$ioz<P0&)DMSrHfzk!DV+XSUQipVQ1D4r1Gf==t+RN5j>tE4?=-8>$}Y%OA{=Yi+pX~W6!cO8BlK(sb{Y`g|kILyWxnZh}Z(r0v^bV#O+nR-oC(<C>hTHX&@H4X`6U~(QAe5JMudWTn|*lsR&Z<;m`;C>kN06a=1hUVbl?CFP!<}obPL-nOQUcTQRI-;4ttO0RqD;Ah-by>M0)-F54BEi8z0PlP48YVUvk-T`%CbfqK;$U~CvWYS77Cd(d!8Rw=}8Z&>HGz5?JWuD!r`7VL44JBZP`A!PH3o>QqjZQImmd)6@$_>3glQ53g@7p=9cwZiHY+9mMSMq~#85<>oo-U4{)jOG`7zt80x;`Is+pgJFLYz6AWJ1#Q_`nZ!8Pykqj_aBqJdWlQ20Nt?qG?;g`kBy@8cu{t#MZ@a^4mw5~<uT4I4wF%?F(~V<DfYZU!+8m>NJo=DB#F_@YB1@qzh0~O5b-dil^ABosk|+W+|Hh9MU5zSzQcKL#7z_owp4|=xPRuBd+ZXlm~b@7EsKEKpWU|u*6hX$G=!YRyp#()-NQ|(b(Cy)>vwK~NiM+EI_XE~xsP$XeSfg0vI0ugsM?aY%t{(asN$EwgS!d+PkrD38S+?C24Q&5W%=@M3x5)6l1X;*aqm`H!C~89GgJKp5;~nyJQUvgaqUHmw05wA>0}orJw8a`m{2`QnU6cpe0;=S-e$m<IFuV18nTM?-Jr8t^XI90W@F2bP#`;JcH_6`fn7dP1|40O4Q>>8(j$jW-?ip_E7(DYWCE?5soN+awu3*fCK*;FP>+jZO3JeQvjN<iz&<m;xD~7X#d65Zr-W@IDG~mW)B?0gNH*Q(Z&plcB4P2OdQr1bUI5@I25QW73TGK_5Zv{Kb9}m|6!AuCcDGi=W!MRUXp8a^?-Xb(t5|#!3eJJ2VhJV#+s43yuf^;S^OhnjY^YB3?88os&u$*zUt<G)Lq9Y2`t7>d=X9rx+I`nE8dk*a3`RSaS5z*?kj=A^Jeb{~TUW2iyL37uii|&Na8a`MEk2WWfU*>O7Gf(GArzWh7r3yaTR4wx)y5C~jduayj3E=u1CJKcxjeO0jsU*uc)tKX6eh|V0V65~n${=Wmlv}izma`kL&ASU>c1Q$RXDx~E?<_u&f8}`wq4c7@?t~F;ryg%k%a>UtY-fsVXu<T{{9TRQb$;0zI75A_Z*b<eb28C>>sMpl#GRkoCCv(&Xd7=p+K+2VnAobDIEJKHmK@Lxnviwm(>5mR_2z=O~v9<(C2pd8fETRQi1cZ-4n}dGZyG`2p_pmMsA6(AkShzs|dmDPsp4?ht0aVw8#PS&bS>f#+g`wG#(Q~dIMwrCTK;qr=sQkV-aQ=4mX$7tD~OAf(`~{m&-wGkG$C9A^hS1h9Ml0OeDHEgjRP+d~=-AJ8uZi2zv+{OmTx^SX<7YRTxKP&Ohdk#H<?QAhJ-`<7I&AUk-y^*LMayVQpmrjn>=UaRRNW%bl68=Q2Oz)a_h|`SqN=zD^mpl`prZa(K!FX1ay9u==}nzsVp!)PXL$zkXMk*3XWz++W&@!#nAR_$UYx3Q8W#0z9tqWuYt`9S<t)rWod|n;**LGN_so9>yz#P(?NxAdboI_aWS~W8-RAY1!+&5y^Fo862Q&U~l%CL%R-i_X?(S6^sZpHq^$!$y?aI-6Rk<ELv2waRT+C5`w<--7e1#yozyM;RyxWi<0!<6>Lm>R?nwt6BFsW+jBSCmP`eqeh|Y{-~>K5Kx1$$zxj#~lqi(AO84r^I1&QU2|9({`JBJIj)P_b1AW4WYN+GxiidgJnsCvZ+3cS2DjxEofrs7Q8g3;jkc2KXm@U}urIvjasO4T!!;l)oH%(I^2u?h3H3zGBpnIun4j+T@U*2L9qmgOlB2)?UW6)k)rb*OEonq7v<bh6FN%`oi5RnJ2t|fm#hL`t09?-~YU}{kmXnj0zR_58+lsur5o&ZCVV%z)%;=zBP_1T<0Jv21FU1`(zt3SA`G<}!QtdyC_wZ9?LdmX8ZQc3`Q=Yjp%sF2w)p)tzYj0KVJ8cpoFMuXm4rn6(A#tQ^w`vYu^l8_Yf0^hDX-7}J9hI~dD{$>OXmC16^6VBNFB??V4ct97qjd1T&=ZPq5lYLFH=5K!v8~6E--6K&|E_Qh=XmMa9)06cMLVSpADy%Z{9xK!e)_a5aC<ljvP*^=iL4t#nm%oen)WB0ngJA2o@e>$-hO~|mSPPLJ(KMn^2y#8C`ND%pV1q4U6EiJ${?`HBokna=i1)tZi!&sy*g^8z+QwV_Dcp$n?QrIkSz_@fI5MIoTr-0hHQ~iw*k(bmwuXoiK(hp?3RZc`xLT>B8eD~Sq)}*UY05dWl4fYqu=V568G}ebxE_LLAg)Z~VZv@=Og5#biLx}%BZUq^bptMFLZPF^Luqh<lIQDl0oC7IlRt#7$nBy*nh%PSkja_5kv*?Ul#-56EigCs&bP{fEvT%W&32R?xB~s0(G9rhTih!LJ*%TKmcfLf$!JYtZb;|6&50yG@jMT=0?VWw1*OQ}vm-@L297lBBpG*3zKs+J6Q%@S)F=x#0WG`n1q_HMS7Ra4K9A!v7zso7yerz(zhx4eOWDN{Bskr8fXMXArrLa12UJzIqaUvCMhOVUaEQ|`CS@pE>+)qS2>iPDLj(VZaRH5m9${47frs&NWj0Xoy{r>W4_0NQt)x5<`BElyFkqy@b8rK$eaUbGy4LTlVWxjg+00R~u1cVhG$Q_2EO;=*^3|*&hIOMkN>qMacD%y6)@QuT8g@nah?-glDuM8y98~-(pophc#V2qIE<mRlxa-ki12BEFP{d?+LIHJ?XM5>6&Gs0?m`G<Fp78tZnWRb}8#7b|QyB2ZOJ4;XTk^ybzBykVf!gg74n435%#43L+;=Yg1`Ji8BT={LH`y;~Q6*PK;OiNklC<Ry8nA`B!F)<mF*hOspD5Gocif6JqD4C}Zi*4s3(V1gv#A)Ct#C^aNcy!I;DhM4_TxXT2<jJN8TQeD66OfU@<ZfWYymtCjuSS&=U(w6+eV*%{s08?1%&^%1ei3L!xb|O(F+ATbOk<KTRp@`(Zv0pYkgBpsM|l&zjvxu&Q9+GF^@&Dg)$evd+Go{94ioW2)lvc&YALEP=y&>Co|D_zaD6{{CagG`a)yd6so9{Gop0fOh%fmatpPD#rYclngR(ChI<!OkD>DvYXc6*oDujT8y5G0&=&<05|C2Rh?lZQfW7ea0dT<!D~Z6tjDSFxsMJah<M$7LiPwUN2{-Xg_0vy<3#gK^1O%WE&{?`kE>eKs$cw#9P<)gf=k7Cg+fKs47RZ#n9Kd0!89G4{BFPjitx$t8e*B@c$0Ca`<dG<?c3=isp#v8jqP0|3TSt>UziGTZ;D)v%h(T*vUO!sV31IH(7a8|m7l*jyJ`bz{isK&ZiU3VF%B7vy$I1YVT!#Jo7H8b$g9>1}#5rzi$cpB?Sx;b5#ACtQF$7#b-@6RlvZTlK;BZ;ypwUJ6&29$Susp>jL~H}3kE6IlFKwr(MSLQKHddfA8^*WBaHZr1_S`FW{Z1_8NLrH@pP}`rs5(3ie&E7FI;EI!WA~XHyM1%IwjA6EM&X7*Wi4V3dDsHbcZ3w-4#?}PVvUX2tX;;E6zY|{9XRcrei?1d49xh?<qCV4r+i*O(bj*L^09v`p{oG`(%b&Kg+#dY3HHcdM~t3w=T!b4%)PT66Rarbueg-E@g8?JP{Ebsn00~P9B+-gx~@b7>fb-t{ev6$)dg-;927r?FjU+6$Idt=RCR$1!=%y{hLl6Tw<~?&VCi21OB!DvH`v5ChJNyv5Dwm1Gc>>m*g^Wq#d2U1Fm9WI1H&l1CG$ekwRWBa8^Wdo2x5Txb|1kC%P2*+Hu^KgWd3^;dT)hRx~c}=r@C8Ajt7f|Nqf(V7Gy<;K@K0?7#Wds_Y0tcS)9C^(AHq#Y5kMgLoQ7H(8DD*FWK8q3bmHmCUNEw{4!ykA43=I5t1O+X-Nwc#2yMH$o;e|JU^5C(j|E{!;GE~yu{PCS8djs8!D=6FL+LhHGRg=o|HcOL609}a8-skE8omu9912D=cfpX6LFb+AlN<d!At!$#*QiCF2#2aWkm|cE#hteW;Pz8oZC@O=RBV2j+BJ*A9g1px;VAG!D`}nM5Xi(_*#BH0bL)^kF(PG@Op;L^x?rG+HbJFpwB0Qs~HJZTEgS>`4WPkive^5RQZg{K~nzG4Wl0!eiUlH!!a@9jFMBfhSFY$xTM!jXhwv9n}sJnJUtyOh$y&O1n3FHyxs1>1<HSbJ9Uj8<Ttz`y;v?Z3+1$QoMi6P{?q?w`@<#RA?cZP`U?&?q#Q5T1>!YGmP7=XSpxB3p96#rGoXg;t;oMZgTaS*?>uKG%As}XHq4)3lF`=+JRFz14su$kv*R(&Z*^y5Ly!X!T+p-gc7$v~h^-*ou1MI;hHYYR)KQEK_K~E$(Cj)=cyI*#4KLj!j$enoKrD28fk)RQ9Tl1mD_u~rDD**=2p^)~St4@WPKJ=6o#}K&R~qe!;6Ah0Gwo|cr2z5<mg@-K$PHg1j*)%hhU}mlC`}si!MXNVfu`+%6-z~1d4SGpX-RMZ{DZ}&vGYd50#n<G06lmDcfy=J>{sxCjjn4jSfhXbAN;HJUfgrn^loX+K7Py%{JQ7I(}18VQN68>UmapTk~LBsT<dcN9D+nrRiJPB+)lx5(_L(4!8D9U;z3)fM}r6mfN4y-Glxb?X21k1tzz(Oa%%cmC7bXuFsbU4t@j{}D*)@#IJTho)62Ks6pn@>8+Qp_=9%%xH06A@iLeABl;xmkJNAZKMPw#!F-<WwsdRk{ocy;cIYT+RNb~psVk?$VF8<=+#ffIO%D`HQhJ+&#joyOvnBq#}h-a&u8WzuN%oH{sBvZQ@R|RO7!Id)*N;|Myzj79{_l|$e75nw1oGz6(XvghDR6Dn3E~pk~=v{ffO(u9gBgimDvw>i~1!<j2Q{B47E6z)N6#r*(jQF8Q4W7-G8t%t$OZ#no4%|Ge40(GObP9`4^HjTQqgVa#P!^1146#~PNk#;r8Lz2gh5gmCDyIYQq{iStf_J=$6R>;0YwUYe?Xc{?A7BDwTBOi7x|_}pks=YrETSJ>F{%Y6oaLs3Cg**l244d885uX}T0<Xl1l+sxk9WW+1XK6BD`n!&M$LlRo!uk(UQXI6v}xJV;MRt@u6~LY>;chfv9tOBX1bGGU?eHWxFO)yXL$F|s-zhSa4?q<cr%=iq@#|(D8e;UHJUWZo1Ryc>C$$WkUg3<1^aKbV0a<zoG@@L-GP(`g^car#Jf^rA3>#G82kt8=WXMcnDEhu9RPsu%LFyl|2t)7K%CL4;2XBYpBL!yydHBOzT58aHSZEgTBAY5glz)8AeC2-Rb^{!Hc`tE*dfH4DBq2^X;cs|)B>U55VvwIS!Z=T0b_)M8;IrD-yQYijx_7;Z&98ZNE*;UMbQ5wp05TPAPWXL@~PQqd|bB5%Szwt9#*5_LVh^L#Df(~m)V}UVHX?r)D|<qtx|B&6f2kBHb|O`Natf4>^L*tj;1gyC;xFR1)#EGpYdCUCVtz(w(fKqG;;&Nrct!hcDS@9G{1K?tj9l{R#VUCJz_8a?;`?PN10bKyCuYR8g}COYM4D^>=Alj3C&P?!Ae^mZLWVW=Ky|vv3FK0_w=!5tNaU9m~x2+vd19t!|^gVT>YbW@91(b8#HjX4Yd-4x)^yc?1Wjz$QA?QKElbHBXy^cFMyX^;RTWvC%%69kYZLMYJii~{LP~lNEK%|y?M#LXc$&ZLBKgs1$Rl@%C+E;{1jGb36i<^WBbMV?|wFEylAgO|4|khGfPojZ0{CW9mZ&j0baPFQ!!Fk#s+T@V9!04CD;BATr<-={Qi*bOk^2htHc5e;ne1A``Es2Mj+N8dbx{xu4zY%e|1iWS&yrQ8y@!EBFnGD{+iuLFiuZQ>V@}khA;=G{0PYx1A^!qb35Ty!CpkJ!jJ?&L?4nMA*yJ}X+i44-~$8l<si*4UBrOIfYe-gGrpZhJzvCcG?2)pik&6Qp8)3f+4BH!=ae?SkH(R(S0|w4fUz(F%g#U~^MKN4kx3Ggiy$eqjR>xuy-q^d!F;T;v}(!*jznYLPCgUW@PJbE3Aus(Zv*8ZzKoMX<4w>$(v1e)v$WO1<MlCjF$EiE>WyT6NfrnEPM4$dX9tJ;O{9gghLtV$wDQ~J=eb@7qE%ceTB6P^&o-9t5mPgDs&kwt@OZ}Yl+Pkj`V1fr3mab$ZzrNoBAVwt3x2<R<h(i)+z4E~m0)+O^?yU@GdnTBOPmqU4oz6^t%y*E1@F&1Ox8^qkU^flb^B5n?oMr!*NOn<+U>}a%wKq=;gmAm!n?uHw1Ag-vAFMb2hOLLLU`$g>hwD0%J=jVaRNC1UTyk_omR^Swfk00bhaF9vJUrcy1cseX6>jdN*T5F0ET@@EBV4U$*b}hpNvnA30dv2!l1mKNBvQ$wX+JHF~OC`X>Ir}o_X^H-&*PxW}(q~aQQd@3UfiFcG=^$mFVvc-dJtXeG;ihi$QxwLRyH2Bn@m%v6w^)Qy~2c6)hsgBeFzfz#;AOOM{bIF1CxUj9#%qD&*Xm%#YvG>8xnm?9xHfS}-J0^Pgx)qWl6I-AMh}o%ecyLF~Bgg<>ho^qr`UN%WXj6htTpG}PF{GiG&20y*QR6r;KW?3(`6QFV7C^2F)Wdt3B(u-}A3L!H=e^gjns;#UDK_Bm#P5V1{5FA{L1aAroz2)HZn)Lm6F{^5zlGA#+4$6R|+bm&;9o*XKYd~j^+sV9+iMM^p&C|IO}{#r~cB)>Ax&A%xF1B-4atr)_qyOcLU%v8Bp`g<`ormH>T<qYv?8A<Y#@1J<o<&}s;qiRl*N3FTsvUROTWbs+!_Cvc?B}Y*Nw`%#n8lPwIJhFhyRZ;oMt6-rjck`Fii8~DOX%2fKzzTKM{PsJM;&H$@s=?w)0}+{9zcg_Nl&*d|pT8HFGRmL+>T@kyxB_?jQHEJ=;ZaFW%bABw0)ro=Fs&{Fg(RSg%RJSromREJtSS+UHmB1L6V(*k(9p0tN;{s)_iu{Bq|!VW$Ks|ngJ*V){4=nxg=zUsgZ~9$01B~Rl82@HVk(6zOLvZQ!*tAer<1@=@}Rvw<_$c5$9>}Lln=qhHqn&j<HMcuvZm6fcehT~hrmB59uh`FfoX=IcB;#Ovl4|~H2X##{vroPAT3{`CuOCgJ(}D0xJWrttSMc+Z!%(XUK00tGhA=NngDk+j|GDEnW8`RNvH9<&IDPBFp7Be0EKBogdCMO2~@rx^|4a+XWsrZ3Dfe&u}Fb(s70+Q!~T=d7ko7XRSJR%om=_eV$2Ved^Us%3KEtN-=p))mD35$84FN)4(wpgLsZFWz(MFZe>y<{Po52@jrEjomPE3_h_lmeD)8<L!nP{HpY+h5*$)j{AdMV|&ZXjiu*<w(n%)93i})DJX7F`)Xfi+u(#7wVr7T>yT<awKU7?!)vRArhJ)$h&O`k<v--A+WK(0#x3NXLP`J3p)j|9hMb^6G0(UcfNnPUzGXdkq`aQZ`kD62R-5&E*y15>**hBVRy5E(`rshmY)JDUJUB5eBrF6AUEbGbKFrbT6I<l0FS@X{(ffJUVm6>ap?`v9p@IOld{gHabeBgshh6E1H<exO9LAt4HJG&}h-fx_?aKK;3kTlK#G#sX&kUl@m;#nG`xZ!bxyWsUa)pwnB{4qC2@2ScAeIjD_bNV_hr4wvT#?xM)V7`ilQLaX4uXZ03{JMqFw(W2=sHw5yk&a1&qJo1kS>aY#S%yU@`!*Via!DKU|i!jju9O^A}7A!OhMu-8EH^>Y%mU!&}!NeZJt@4{(oN7Y8pO_qCliO?I*7a4<K^(E;-|s|{=xUn=tJxzo#<y8qpo6g!{YoU1>+m>MA=()nn<I%u$M;`a*HN13rf3I+2rsERIFon$H8%~#Jb99=`?*v71R<{Bf&P{2Tx=#m#{E5qsz~L<q9o&d1&|mKi2U!AF0PR{P>b?4fpoaW%row_#VJw;jE!vw8dvsh^WA=@b)ySoKc;g@Mt6c!o;sj)wtsdtmyXoLN)_*n%I!cMMCVbS1G`R={=pFkv(Ow9iC}~UkGxu+K;c}U@NzL99o9OgQ>&yY00yho^LM#jeRc+YqBcLAt|vkmo3&6&OCgKA;t*#y@EfU3CB1B*<-xoCb219w2@{vs_VzawdXrs`bJ^g2=^$bq!?XEPh|&+gVGLan6FW8zLWx1gDXL%EJIDV$CiqgjKw>b8Kw!rxGaLeu1iHZtkq-Iyrz>E5;V~2?$wDuw&0!$XE;Gy91s0L!GFxD^TmjUQZP{xW<n4g@g1ZknN*vFdD`5WD%|wH2bS5++C(!*IAnIkRNY0cInbqKfFu=GV(3n4ad!6}Sx~LyA`oF#*w{4NY(AWbQc{`2%)aYhK_8khDzSkpM|GmIH%to@4Wo-#8=&1U7{<10ZsXGh=bMZ&QWN-f>btimk%{1ApfWj1orc>eaqs;_{SkGMT7cBiWmuC?Jp*aA?pn;U|D4?$yj**J|-52n)b}z-%w$(YL*FH5yLY?>$)NUSJdjBK5@U>6bnL$nix=~p^#V)u?+7&i@x*^Qh{Ge_e@UrGN7UZ}>&6jWoY2y?SaD3%H^C0N`xg6H?Ww#_8>HGYE`Iv#Ikn(Ua6kZyYboxU{dNgDPOF#ZmV~|%1*T!sV1WYkM543Kmg36MJ^l)ki?@&&bW#7rn+D?{3Q8#&_sg#PNNCwqNm{nhNOF=IfU<5M??vf7)g$5+r{Unc3_TLGGRoWcA$%yU_Mfd?f$ep;GG&)>V<hdp|`q=Z!^bg!M1f?-&gnBA1MXulXg}x)nD6s6@PRLP7t2LtBry&{n49*g5OLgCZm|nB1QYg1SPgdr-Mxvq=)Y}n~dj=~Z#=I}7q$q|(7y(~Xv{H4P0+o97Oohz=aygB?2&K`UQws*Y>dgMGaA<(BwFlboj)mk$0jhRNVnoZ;B|VGY^?E)vMBYP$FprQc&`N76B-yaRU01jcwH=kse416t*vvKsK{oR_KYaITtTZPUkfQ_o=Rr|L6MGw%&sQMi*ZjouV&Y8U0~;TCZ&hh~mN~l5Vp0qzJQkKX1leDP*Ftp@2}Ut%QGZ%6eBB4(1m~bUvKT08kXGXqM%O9Ton#oh=<woihBiVWa$ap9I7p5^f(^fCq>xCn%kUtYX7k8wE)>=S{m@AQ&>~JJt~bb43%Q;^Qv32lfGP@1d@Wdy{vWK-_9@vl<b|GzfJfVFNUlJ;nGk1H6fIdlC<rAM2vr5SWrp52Ap!`2LXe!qGAZ?90cO=C;wl_jL9W3mT%aMNgc@b%LC*~8u4PJvTyam+^$bK1y0vm>0u&^EQ2~|<VLk5YW{$K?DB$gWWeIR7V`wDW$Il1hv)i4R>ihQA$P%}qd+4TAJ;xT%+_Imwf5kGg@=P)}ys6<5^qSemMl?>Fud|^Hw&(5moZ|L7dZko(7a8WVR!2cl-~Xfrz4=|phcX`ioM$XeQgThJ@)>2Tk(8m~_v`U>LD2FNRhClrW!Awk2vCWB7-y$%e7!OD1knJu%0+C$0e`V_Z0iyl^|$T}S<UGArwN+*RJL}ymZFiy3&-BI>Mb^MW~})-+EUMAd`JmCu2P~DMfE4A4YDdU;8^LoZ2CGZ^v1{TK%}kxjb^btKv0TR1v1<yl<3F^c!A_rD!x?;*TeFf?8s3Z+tCLOJ!o$+v4q(2j=pcjCK?7uIp6SxL$nTap{VxOGNOEwp4A-F6$wok33eO3SvxZ}lKf{gI(}^d!%*BIcVyNHS+NoPGV6cQcGM(94G>nVQR>*}DMU`-3dyf+G=`&2ri=++3np+7A#Oyfr@TxSSKJC;4!P8<^g^vL5zi4YsoeyM#8c=bVaCm#nep@9M=-swjLtxW>R1oF7}dlQv<w4syix3aA$4}q@>oM$#7dMRgFx8)M=}`23nBCm7}0C*=@b}JM)~vm;%<!`XRg%wPaeyD&2Aocb)s>1RPU=KH_{eboQx2!%$tdkSE7>a@p)mBB`OO&x;Z0#QaP`_(IhtiB_De#>GS|@m={>wfbW={I0Q2a*fm%gxD8wdsQNzO;ilxv&+jZ@mW1?DP8D1W_jH&B3=bO{E4R~cKp_EA05~C$M|WOKNPs;hB(fmbCRBaBx}{{&9Y|V_Kp@g1GS<@sR?1a^Jj8!b;Yi>>1=hO*&$UqW-5tPzC#*N>ZpJ>xP#kp!1<_&6GVV<>DEUR>aIw(zPmJ_7%>!{?Vx(8EXl+)Iz*ph?=<Ip_g%wkSTiQX)jgn`uOQwfN)n!3bI96(`#GBiE`VVCf;s{Ja9BWHNL-tafVtuM2pjs9S_)vdH8VF9DPzD{alJ2V6QIz@fcKJ`1Y>H^ZPL~><^1qu^s4+HFe{qVa@_F@N-qfXY?l0Yl5r|-rD;5iqi()l<E!*&=2yhm^k(9fFO@$y~zd^eYwHaroj``$Yk4QY2eA)*&g!{h0<}@Y*Sa+CSo3m>StY$jwC%dG^fshRdgIaYB-OP8?TqD96JtX!GQ}hFe&_~(#+K4($qEUtXat{?<4;zk~#bn8~?r7Z1mrwZ)zqM!-SkwMpe{F|a;^g2(E!Sc+EJya^<|zLF@I^_pUylV*i>{{K0;xa6DmWOGkf|Nex+-=u!Ihkh)~Z#F8!f^`R#B4Y`_2{0t;O4lZY6ct1F}#7EH0y{TCRxM?s$bLZX2?4SksWVkB#5n8N7w4yQX{n8Kv?raiEBS7ee=mru5fNS#--<J2xIM_9=sG9w31(gY!Mk$z)!xCr^)Eq+sR>%MM0Db=@LM?AW1>ZDX$}bmb1P8~Mb!(qy5vBFdKz{dMP<jo5P!YW@yiNYx4T03L!)3O$HPtJ1lvz2##xJ*o*`mL=(f;bE|*&*-fa@=<_k%+~KdmZr_E?SD6{RfdCeX$iQKfuN-b;Bs##XVRAZ0M=54ODpzXjfs}KHNym&*VQyP?B!~0Me<6o%9!IVr~KR2)3I8ta_gADYQH_fMq6K6=Q9Q|o#9sV!5s40Dzd4pWQc|s)7F)((0wPF6nB@7Om=wjNPIC-Vtt5Hu0hXL%|JH-19Q$<$dei*t(Xs^)5A9enmAe`)xBbq7tr<BjIdD(Fav{Ix!t38@S}eY`o|If_{54CZJuu!!p~sT<7`2GIbE_9ei&5QwD4})mqA4s7<P_q1+HrZzX(j|Chp>8Hn~J#%l{AbP-`puZAj13%rImNAIy>d^YXo8NL%(bj;{ElV*+Ec{g10Nsz9F6zXP-#&|NLyT)YN%sB#=2ywzUWK$wM^IS$rSvK?*HXkA+0g?QS;EfQRJI9;aFs>IdhjOnKTs(PCCrAsjO1JOu8$M@^mZyiO*lJs*{DFg6GB!Ox5qk2Xl;5MbiS;iHDoodgin5eX^Pte);p<;sU$^LA!PeyG6PVw}<JF4wu?O7!@(1x0ED>)~_8i0j_g?!E3udy-YCmI11vYoHm!d8l+W2q%Y$Hdry?FMc%<|Kcqw`VkK_l%>cP{PA{U2~?Ay|w-%3YhAmMAFC^Jt8%V<?Xeb@>vx%Vds0x;CHiB>d2`)k+n_@MxJAwX#yaZXsL&}T1|?vBGhPbS8Oq;GYA=?@rnILObR_mt@}B{#>|B(^2an#a{C~0#TD6gG>ufw6p_Eom3Vt$EJOTOi)a1=b1bo|?{H>QFgzow?|qlD(vXFjopt}Ee8MyTXfbm~rSlDAJCdRu6={~YFa)#DiCGgLKMroJ%6&te{o!l8m!vh@`Y;AGq0&4{COla~G?#np2PS5qjw!eAargm6Cg>B>16B8Sa+Qfz42SQVlYby}{hE?V1iDeW#CkD&(q<mynBcxt>202ZRz58$!(ro+xG|U}rn+XzISS`@&4(ZTCj4s#Q+&w{f{m@JY-J7B8Phr<&{Zt?YiS%aOK85i!Lkr!hZnyYnD%zu4xA^h4D)M#@!-5nAp4GIJ@c<;@+^3Mocc}eJKw3C`5nhJXK%0lDy^PzdHa)R=lb$;a#Ve1_;{+P^JbwAN*~W8cvZ3t1KDa=o5}(F)M;YHGNeC(3)piu4ObY$L7l%hX(Zt6wYD#8lk?*=K;ev>mek``_96ULq{Zw=Hur>rq*#;E_a-KenE1OpSs*Utkk&F6vQ{r3(gXjx)OLV_`3ARyKC`=w4Y-rT(}9+NR_Q+fwgp1#xP@*VPyZxbda}N))prR+9QB&e#;bU(D+aYdp=|C)^=3p|K@w$JXS}8o@ft-K`6|&%{3=UT(t}OE`-X2&e*p=D*ff$=#R25i`&LV@D&om$Q^CKgf7`_$(b#ySZdMNPO?prCas{aW<(dty#<2kpTZB?W@!_K{_E}=sXhje`R-nAW&Kg{q<>}Q9AKDG}lub4WKbQ|C?|{q-@4^<9XBI~T<`@{I{HE4B)u(?YpXgl?_xP5TwoD8bhhOF}Qq+7=K#`e?Qo1F$efixWcV^#!XX@N!i}yixAIU#;5QcEyrP6AauoxJ836)J3N_>YRJe>zMw+9WKJ2WDO2DF`ew5}hXrtW$+`zhO`aI4eEc0(eHVJyu>4F-|$T(xK3_U)T-<+eAQhg+qASHycBH8Xwu&gd+foiPQrkXwA=6%S_^t*)v{kY@a6DA1H!-G*TeQ5NY%OobI02HFQc8@EQKs2{kQNAut`3{b`<goZ2Ma>rX@sGuU9iG;gR9Q52=XE-$ztV2|80!Kpa;s_#HXGfYTf@Sy~mnkH|mN>|r4)xQTO<;E&(mClp0{wvo^1}p?1$h>YB0%7~2Op3Pewv_Z`%K)K{cdgG)Qv1RBO3)wxNF~?H$I(hiA;Up(Zq-;#iUotf$oTVGmdWZ7yT2pgZoUR&chHlC>TGlDtCcgWA4}K+j#uCfKG8x{ser{@BOcBBt~T(*4Q|K%(BFvs77}}kh3Zq)Sju+`v*g@4;T9ML!2Ti=zyY=Eec6?kr)&WK!pnp1ujB1rTGJK<1mMclk0?zJBVq%iRU&jSs6#v21}{kL$BPTrWa8rc`{Rd;r7F7{kli?L`zjE5i3=Lr&CYDyRYO-C}d<DYg?5ufh#iwnFWTq0!9O<c`_yJGYf&3D`-gH5+pLc2Hj=faQAC;d646IXRM}c$i~^LRdrRs-wkqM4&x%>)M9ijWO?tjGL-XgF)Y|wjqp6z#RW|Mv^(?_8fOG$g&1CY(%IwT!`jodauUWPGS{DP2-JR15X}?cIL?3fS@RKuSRaV&#Meofz8OAy_12%+c!VED-o`=4C**~SJEm-4i$2B1n<%OU1p^+rkt-=S;)$eKjaowxe8M?3h}M1WU)&N`?NwADjxRU-PUnKdBvdQa$Ux5qgqM<e9$7hT9@T}yjaooJz?OY5{^W}`Q11vB|BC`_qHfT-GiJ&dI4VR34UzC58?kRz<9-}h2a`fE;+~0)Xv@Cf^03*F2XnZh2^*DL<UI7;@e0V?u!R@b0RSVZ9wisohYuX4d~C#@oJULE>BF~nUUtHCn~Y9%hGDYCIXbwxJTTlr6u*(J<l?0_x|711b|uCt#gEDb=M_|1!3^5zP`W-7Au56Z7_vtR{5_|!D!0Jh6K=PU!w#LLj&y#ve9Sd5n=JaQoX3nJ^@lDgajK#yU9EE4Uk-MjJ4)*tsoTib$R_h`G$Q-!n2>`D>HpgR`h_kon}W!#ns<5v6$eUzre!Y#C~?qEf)iZV`Jc(8`7q)~x9RKk1V3It8oQz_@A@lF$3w&%R!em`qs=JRby1v7MScf3>E}CJr=d_*v;pKnlvV;HEd;tLTUdXXVRJExR5Z}#aBpz%0iu1tu#Zf|&fjzrxSD{-eVJvPkVYJ?!85=;y80v4wY$8DK3IuS3$|^NtwzE>G+F0a4ub6H|2s(V5zF(Ga4PGeEeFBC!6gnc1lLJ{Er{E3Q=CB_t_3RBL_R#(5E>73WCmB)22KhoMHO#1-`VOzh`TjBU<Kz<la#0V;*2&TAKXr*!}YhiGYm8py^@iNEu0qr(Ah)caU=p1z@SE(FA}4XkAUN?TM-Tuz`XU7tXBxurkxT+>MgU*6X}J^vxrBR#OL}={8p_&<#w-aVs_|ud_6LG&NdjZ+OF53b+luUlXT-ZTBL_>_na)PtBFsZx}OV%Whh{w3Fy-81n}CL0Ob*KPyn>rC({1-5VQRgTI&-b-V6@id^qMq?k=G_Q5*JY8}VzDeA?2o;>f9DQX6PxhDGmNFb+u(ecqsP;{rWwDWfM*^9|Fd>qYaxC0i70@_V9odQCUQFWQrPf^f%|jTUtbG=G(W(n5G7O5I_f6oOhWhFG<!4Cv99k0^3qLAb~i7xf{-+XFkQkU?Akh02SHqg{caPok0xT`y^I54@Rz^eV(Wkm(x$S4uTY^H<=NAG82T3KCFNMl>!`Y6U|>B1zk3_Fd^~KM$Lr+YH{sd@Hp!DU?Z9s6;<#3dxJayXKd3ME0L_3py{ZKJDAXNoPbeo*Z^UG7vVAKUO57Uo;^jK#Sxep1}B^s~{sux>C52lgY@0iuQam2NIa<Hrj{{0Wa}+p4-Z6K=|fx`w5jn;VYnri{i%vx<x)B1NkjNt63+T^Cs+f0#c;k8B!u#dpF7A;ynxNz=UAGxqY>`vW38FVimX~yd*LZz^>WGYC_spshd-ok{<O>4&xq}(W=MP1cNt{2MabyIbC5DJORK2zZGtzBUJWpKiN;uj33>27s>!z&+{J<KmxbNd8B16I-6I+PFeRZ(hJgZyfcERK9&{|+QBz<j)O|<x^k~{sK@w5XmvD%4acUqJ{aC*lTsRf+BITOG`juS`IA`x5~Pl873ZYvJw?;v+Xf9+=Q<rt7u-S3lA}Va9uwhtG=W&Vhm_t&QpyDdI*!!OvT5O?f(21_7Ah<dvhtu6e{@bib8+bVZpa8Pdv;V%c;FpiEn#h<gy**|c%ER;L#e!j1JaK+s0!EwCpKZ~sT(O}>Ld{0iLE}4V{K=Y;3Lt5L7&y_X6Ee0C5}G(Z8wl&Si^rC`)7#xORRceqAIf~{#4X;B?kXq2^A=R#6tof&vH1#1(Z2+DReTIZK_yZCANx)9*h6ITzFn?fkao@0P7Xp&v>&6OJ{zyqcSHCs->{%6@V>~jfx<$^LGjc$-E<cVYkR>_cdG&yvQLT?s2*`GQuG>StYc8t)C^V3?h<WZC+j!PIt4_ITVWi=Agg|v4M|HgN7?jl`9cZr7%RW6Fl<y3z4C9t89!b^fcd%wA5pMyF!_j=A4;hfCW=vPo-9ZAakk*b5=X;XY>4D<7u^*Z1&4(kYM;0MXSy1y{$ysRaEJ_o?mVtdd06gM2&)BZlSjEtY{+&X|}Am&!FUzMC1VGVl8$Q&ySF-LHy3DFm~ABz8v;?`x~r-Y$p?G9z~8De}@qvl6kStIyJRtXx50VL0s0WS~Og*C+c!tc~;%JufLQZX*{cA{G>r;v)%dZb4sscArM1nEhUeYte-xSL<5)Gq_h)FR065;FKy9`smg41Ks|CM>0_J^(W3=^GC*et*Dy`SR-?FOSW0p7BsWTPi1P{h+~EqI^n{j?Sir^>q$X$B8qPytITu4m1}>`O<E|SO?jRF%0J4@v_5|r6U1Y!^LsQbvxE?8i$73rWld;jpp>ruwqo6k@q{NZ_Q$!Gu5o~;lqfspK!NwsxL)KOg6G)v@^%?3g+f)$l78V~;&(j?&7l@)(*Xs){A;$-4VGTbX1xt^lTAN?$>tbH9*Hot>TE)K~l@2Y(@J&$qaXIbr)y8zr$VVb6yyM28kamJ$rT}x3ca-DWEW@RX<~FM|6)2xa^~_YA{LUi;k6;TTV%FzRi1MsA*OpCd#&b9jP_%!HI?bk9g<~O28I^Z`@py&&F)8l{;1awa0U7Ye&WHuJBO96fp{aSKGf$aX=>e#|mmCV`wzLS?KE4wEXU*)QCyGL)MWi*P8;MK4EzSMySwRdt3y*}yDSSs^^56^Jn$5ZiWl)kUD1Wv&4v-R%v#TM%l_<plgSfY!723eOmK%6{IVM@eh_q73#u}RaBUL&9qe4yDmT(#04tsNoHvd(q9R<I02AT#PE5B6fHzhhyUuN!3+S^B|6Jsg>E+grdsJ1Po)Pn?7ddeGbew~R?nK)$NCGLucWM(1I9|?~XBhh7BYD^?$j#7ag<sPMb90bJ06qZJ-Aq#k9izMPgV1z_z<b_Z$mLh`|VQVbTCRlM6uqQ{)Lf2D~DDyt7Hz9b*2rTe<!MoMjdf3GYK4`BrZ1)ZGhw};csT_7q^`2aSrli9fwIn(8O?R7%eE8CHF3s5cV@u0NdVmbXF^9j&n@D-eT;7snsEh$A8aR?mO{Ie7HatuWeHfkMkIvJna0sBt(ZkTPe55k}fAS-bGdfK?ZdO|O>99Te==UGw6*G3D`%>1jrX#*@?p9q;qKZhFRsGB8l@7fvciJpdL%CPj*k15O>CB6gYpe7zi3~?9<58#xs=nUSzkv$sjRDKA2~fkH1%3+UKvZ%wk`eBn40sU+xs|F178brMbTfaBtL@{=nRE`mpy1VVuu0B?6w^Y<?!F!NQE(Vxq~`94Q^cEf!X#uiXYfyI?ydH$pe`cvG!Q4vhcCemI{Q+4O5=qGk8?Lk_VnhryfHVXp(570aJcALDlSPc*e7aB-hHf~755ZiAnzCv;7Q%wyb5Z<VK~+IH~t;C!F5a}@Lj@Fm3vQ%<IY(Lj<jU9y*IA|Xx3Qvx;*>{PRgije@Vy0F_uC7N5Jy{kW%;Y{99(E`h70F)$xE5VdfdApPjT0D0Fy>{*+A9UsD0~y_28;(lkmb-y39+(Q~?|t4_b04z)mco!A<8tP=LeV&~VC0|&)uuK_TgA385^4k$J(?@nmU0A$Ir!yY%aMhx+;P4U$oRR4^e8RW+2oBj3xk=4v5F1SNX+VJ{!E2d$;hB46pvV!?5uT$SHFtNA;=m(6bIBaZ~S(5k~cuh5xGKNgWW-@z=h5AO>d*or`@IXMz*(hJ{K+$?Bi8IFaka#}{?t#~00lOicm8caU$jnA}qD>TqtRkL-bzgN3WkNA&f-T{mzc)J^Fqg?^4roSM32LtWWXg~Wi|)u<J5r*A$|33s9=V1)Nb5G{+iG@p>bq?$?^!&T>;F}QDr)&e(}Tg(2G`FIF2qJrmJ}4M?Ft1+bU7E+)?}~o(S_Hf;-_`qnMhj!^r>o0kkp(K9eY>${UNzoH0L3GxdrPM-{`TtYmCt694-2C+M-=I54iAU>N6LLK)Sk?-}i>A9j~!3wUsEy$y~f;g?AhN!@^nSm-!w5<cRAv5oU`Up&H0<#Y@s_Cql3DaxQW6e>=+i-9*hyS)A(486r#xFJtQEI_6820(WYhAW6&Bc9)d(j;T?&*|Rn5^U+r4J9ns3oYeh8qCcK`L}2{H@b{1F8e3+>lQ^Oc!z>)kgitHziN*Vq`1v6w;uQJj6}CG|gHeP2N5JU@T+RC_L$6`moeEzi#AyXJaTPG}G|R!nv4>*n1B>WUhVznT26Sjod~7*ic8=J&ku>i<MKvHo38<+xRcd#e`T)fOygH&wdkx$bidff+S|90y1V6TeFnJx=(P?8RWd>WsWcWE@gZEdck;9}Qg8p3WnpWjvZT4kDqwwXX>bL7MO(-DdlN2dAPx#H+ZMpeVqo8!taC=R$4l884nZ4FiF5&_U@>nW$nvBrJKdf{dCiY22fJHdQXW1oO9V94@9{_!P?EK2awLa2HBag_JeO?YC$P_QmTTa3Vx*FA^-7acU3%#8&5f7ooZX%M8j+;&#uypcqi4I`WSSqXXaRFud=(aDC_|Ht-mygRPF&}L_x5_FiQlQq*uiUl2>${b@tFk_l?xyuvf<!1EKW!n-V^)<0F6d#{*^f$k@(O$&^D=@c)F0MC(i!5u>pMqOK3v$v7=NE6w~CobMfiPaxssypNsK@{=gpK;MG<a`Dw^JK9D|diDE~c*Nv*4AIN%ZZCOMJ1k7Y*1vyBSeDan||&C+MDQz$jYXzt^~g}Wm1BI80uNb!oj_}#)i$O%1y1i&t|ds%|Qnjqe*cneWm&vbOuolm+ks}whS@fr?TRfq_2*oJe+`4Hi#P_m$Dhp=*wH1j#7G8<o+8B98N5-dXJ-|JQbFj!&YW5Re4TypI`FxIgIPWid$4f&wC+HAY)c!vBZ<{->71%32MJa0m`Tc1&#W2CZo(<8T1Bfh`t;o1Dt3N2nh4N!(gMTRo^T1;K_yj6lzM4$Ml07V8ReMK7{R!-hQ2xSxXF>9_v#Eo|ttM=Qvg7h|%@QUvd7K09)_@AVGU*eOYXV{*21+dY*>5eKaRCXG@*+k>qNlJ|cJ-UH)KmW-)p#*_6y#h;bbojKK;Htd4<Tj+K)ad-OgaDt&X~B@2xkWz-U{J!@9O9FuodIi;!n6iv06;va$=d<}v_$4qN7|)+0y{FoZIyFx*<KoSaIK+M8V)7uAtW8?92u@~O2VYo>p5+XVoNNLK~rN4{@9;@9_VD_P4%a`;xWPTUzH?zG6$?zLFtxF@)tJO+8b5xJizYSCwEoIsyr-C$8Bfzv+l^k%b_=`naEWg<j3E=p-DM7veNziayWNK&!A~9gJc>ac3(W8Yx{K3_c!qWc9425?oEq^$28tU7!kX!m>~e9iD)*M0kGH{N?e*M2c>t+^_@Ae`TSmSp_QOViV1-C!SWJ~1p|GveRXyUc2sU=YXBxa%7-VkHSiN;KPi*`*4B?+4b#(S6r68~p=#!9`5E<14>O|UJp$1wFHkovV*MVb8&bxlYn<5s>?bX%Kclh1%CrnI6(i%;NuEKC1I9XgnTla3Fv@tn_(GWCS`DVelK99a&X}Ys?@UGE?BjyUrkg5RQ*HjHJf(OeDK-MJ8OBw|=JnWYB<(;<x#K)iA6_jTNeD>3$bI|4gVZR25Y{`2l8A`Vlk|GzrLCS-vUsAr>p_2+GSDviKNN%yH)JbN>ugRO>l4yM`Cw*w6x2oiZqi`DrA7T8$E)rF6o0`y5Jpz`U~6uc38O_R^apaQI{qv@$y*k>b42YaJcQ(sH3GU8Q+cA@smnFZtqrtbPczAZA3=g@p!H7jVm|G^0S}r4l`n@*&N^7P5dPV-X>P%i`aw+7#k$fI0FIfXFurR7Sk~nlS~cl(cSHe@D@rfT@n5c52C{-hl+jkDK22mRPcABCX~VDl9P2nbuQWL4S27UooQ^P&uj7YBtwa7OzYGU)^0Dm>M|&6?<mkdPT0!}|5fW0cuS?dON*wUNYPTgxNBQZAOBPA!JR@=_zFo0aba9V_Rm<<fg$f!S*hK^6dMN0n!@m`^w6}qD1{wA0G+<-7iy3*gOdpbtJM~~nnvz=ijx|>p<k+H-y-*Q~!hH!>3OQaj-|Pu5ctH0CUuOlAk;y-LHs}Av03}ERfO}jYq`Z<)(-2ihM265K(dB|EkuTbx{#5N`RNX@{gy(gUqm{gDoIZI9%%$?JLd%Dksf;6nJ1*LC3Yxn#@V{;DjMTT`oV|2z89QCd8m~s@s$T~BXAv$u+;RO~c#QF}&9(%e*Q0{!`st(+th2f^9@!c#1B83tFQk`)V<0>eB}Q?01*xTnvBF(xbp;85X`Ci>fc1Q*9^`N0B-8xS{#D5gody`|$Z#jw@-jNIF`W%Gt7@-}8KagV-!E8aGQ17~ik$fh7+H%pxNb>mDns1GN)BHLjQuc$m{xJE_n0i0i+yq?E6_9u<uM&uClMdRl1mdMCm_x#E2J!&`m*<kvg=K3kD7_4HOZV5%i-h5kp1@bG~BeIvuakBftb=6{XSPe#V^iJ5=0Te0%BMk)I#_{l1u9_M5oD_d$Vz(<nXyKVtu?J`GswAsrIwR(?g0{$SLBB4FMJ;3{VVilppdKn!+a%Na?Vq2t4_2lyE<BhpHj8+?_l97Kt6Bpb_MoLT&>GvKjdO(08g`OkT$csYC5cEkhPU0Kuun1v^x!XbUE82+C!-e4F>u`9A{Z7n(c)ChMz^)DD-}Yd!t3h*Y3uZa+#(|MNWVQ!mbK=6+bQ88?fi6^YRD_^{dJp-%)^1Cy=8o$`yKa9~?({lX)w(zFHE0fmTt3lIv(cbh^(;jwqH3aXRgbd6y3)=3`N6T6_jT9xn~l=Mj7x(dGjv9Bt{H2b7b=onT0B&qw?&9vnEN+nDYtEz^3!+y;(Q2^pWRT%>8BClcLIIA%N3uGlMxOl7v;`f;nbfi^>WKlIR0qq|;!sCLT$Y5kJ!lDgjG-PhO1K>aE1HT#gj}j=H)U}IcD2pI!kpW7r4n3fLULlg*w>+_VS0abG^!ic#6t2h7{OPFE&riTH<vs|?<1KEXra0ZJesQ$%E#vs}xQ1J0GJt@G(e$kK4T#+vmeClEDv<M*$;7*$V!;tkWJ7wHGs|vatUPs#8N&nW;EX2S+$et~)U5>7O_GxnBG?d{iG3g=U7$$Q4?#IOb^HS)XIwCstA=7wD@GF$&tD^F5duJqcJ*E&vRzB0VJS61lvH^J1J5v{y%RK2<wrqDSLTZ~&n>ZCYV6HL^V<T}u5ZIv5z)S5ltM%M@d>J%-jX1v9wkBT6sU1KO0wLb^*IV4$Ydma#OhUc+l?l#HvO-8SSVV%M4O(IUm`~R6!`zX^UA=N++da|CbNoNIE4ThN%oaw<8NR6uSCKJNU)P~3&$OBF%?ul9pnp$Yug;^MVK|67{3(QHHE?xwy#K9tpu?jH8W>F+T0wzH>F|qI$c3%5l3ApnzsRSLVoIK0uI>2ObB2pH+e*7!?j`DNUSGwQ*(9|UfY4V!?yJ|@9id24J-9M4o&pNj(9;axdjjl{W{CWMfsnPp+%V0Oawq|*MBe&^SEEB0rC*vPu{8eow9jB)kjii77)yLpJNVd23?H~o#0(7VUHbXq1L!s0N8SIS#Au@l!pxZTYv#f#}K|u5t$bALat=Db)6fqkr2pe>FW)Zz3AU%H?vL7HxWhlKp}$zeF9$q&881alSmTl0#f=@Xbg|TV6X?KU(x25yXiJqq<lo_Q-O4b6LDKfUnR9H$e-4ERb$;U$l*EMKV^blZp+4lD3OHFiZYV?`GADd`%!>;G&vi&xmCf+_1yC06Z<a$0zsYN!TZgzpSpzW*u{g#mTg+ZuuzCSE>{Alh+e@AbFYGw+Nz_+tYcPV0;#z)nv!c=OBlvL6wQO2SAjSaT*QbKu64zOc#|6{dPeAT%*{~xVG30bw}UgP^fN5CIkbdeyVcV0G(iHCYo=!7{5(zR7<W|(sR2d|Cqn3=p0;4m<GaVba~ky#fqA{Uo3sfon*{iY9iWq>sm&KaU4%rL8OcLSFGMXtb`TunsnTKy8xSORb(Uky0b``SfvDP+yZMQjaja|ddfGEuu?jRm<UA0gSP^URh#Zw;$v<wF1l9;G;b%p|8LYf3k8HP;iNR|hA0!H&NC8N*I?&wciCwg8S5+R;P|es~6D&UH7Y@z~w=3h!6q0BXHwf-Wuw@*#pH-fa>M8bI`LFGHDmI=<=;NXONb5gb(mDUzMV}GT?O->(L~kRBundUvdVs`Cio|_psbV~>S(69?M9m)G9A4SkLl1FhPenGSI^l$9isnjr)UdsDtN{oTz~bsGojPQSOOBewi&MJwieHH(sHP=TRi*>YzO2vxH?-8AuMj3ub9dgevsFk6wePcH9S#HL-L2HGqRz1MkT_0un4P<NYNsd?IhgC3E^$y6gmy218=TmtjI~KZlAxx<%$)Bb?hffEzXAHd1-|siLJ>j_WCH~Ac*t6=U=_D~4(q5p_k>?NJzG26Qxex&XmS6V*A+A+2d_ppmiXkq-|SOLn5}Sj&Jjr`<Z;Nl#majwIzGV|SVE*DA?~$WOqfk?!TXG{^#?n+@Z?XcZ>RPx0YjB-TY5XRRmRK<r<%p~vvL)WA636RI`eT100SJ0H;;Eddt-1o@hi6}6fABw(|NRnKPr~1aI@Oayd)IrOrcZF6i$GaHn&Dc_Xqn7@d%dGljl=D^+h4E*i~WFEdc~(Z7F+Zu>0LU+&f!I&9-iA$0;lVQ?7h3pXOLS+NP-mdsdrr0>Jp;VU;E(+uWc?hJpar2YjI@&L?O_Ze3Bf0<#Mj>%aSB@Q)o|$bQckSHi&EkAPLAo}EHL{us0Fs!6}`oPek_zY*4yW#vVEv3{Z&e^BOO90miUM0C~CYIqhpJ~4JTLteP1oBlG0^UITcBo>K;x)cA!nxu&qlmR)l3#?(cE%t#pa(hALSa2rFJn>CWWaH5|sl9xRuj_~S;Qy)!vYZYhcdHIKt^?5+2?RTJe-7CU386LV^|>lsIGsNV*xI$y<1l-giy@nmO!to!idTM|m4$Mb;REtc^xMVd7%XTes;RzxdWWi0U+)*4j9*sp_z2Q?N<(5p+R$<!m<efK5P3YVRc|}?>KjGt3l_VxO3T^QKJ2IpSn&+wIMMEFhqELGZ}2~(V|%RX<MdJ!uFvFU{zz2cp_>a-&B^|<V7r$N;0lAXQ8EYabOiR84s%-LGTo-u&^RjY7hb$sZ8GuJwrZ37rBtpQ#lgAmklhD}Dti44r~r<_r(c-TpC6CNuY`jR0ju&$Ubzz?-mjKXwx#t)&w+5>=0>T;7CMx01VpaM8zUyG7W0SJ0S|fG7WAClTpZ44b<&6Y0&8>PXAyU<WkRiBDUa3V$b(~l()Xa0mMkd-6k3k7NEBq>_qN+(&fWGzpUk_Rp$WRAxbbh;vhj7IXum?_Np3EnZJE=U3?k0b8aQE#goh9{=NK|(RK5<;!a8|?mT>isfdBZlYWUtv=K;eJJUczD#GyPkyW_iK<R0O$OiXbdhV7#yM0S9Ft`{8p47IO1tmXjX8HErhsTg(F(a?E8+NcNgL*9ZDNny+W+3^BvvTQ}N!lubJT@8_;zbwCpz3?48-{wTS&h&dM6Ldn#_s43+>(YUYG0ec{X2~mX*UwrCgeNPtEAVFFE+f_tI1YLlb-D+sv~mk-{7R{t;KfHC0nX^9Z*_Yq%h<i^OJQwkoy4M>FEB*SvHS-{NbR$Ewm>L^fWEhI&l{BIu4l1i>p2sbi})r>6y?YCg5-??uUWeTc*JfKlJmpM@ZXh^F?pzHtVPU^S@~1YAwB$iZtqzN`w}q;j4^&8!Jpu~k%VS=lw$xJAm+b*rcjE+R(DJs?i^%aSS3X(95k9?R0cuu?I96njag_#Q~hKxF(jJ>x>N?7{uqPNX2sg$usx8y2T7$Vla6&;4#{slslPywzlGtvTQ=E&$**?bsh%qfQ_SR9ed*=<8m<W{F9Kw6M?Yc0Q8_p`dvkg1XqZmo-@`8cxia8ZX)-h;->ZYGANRPDPOBP$8NWe?ZW^h)77@QQn-)9WAX-_Y%G#X`ooBJw@of?R4^<H~FChJDu@a4IFelOyUxvJCNk-Qp8Dk~ceg2HN8*;2q4))fR(P{zw*A-<AZ#kDGM$B}wd@js8No}>wHp@gN7A%7!2t^-EWHo=F7t%(LnEYIkL*7U!*TbJQD5w&pzwaxkgI}Ns8^G?31OtN30I*R{SpzUbst-;$a)$xF*TutT0p5%YK8hX9cn)lPKkn=Zr>PfN+=3|Gk*_0~FmuHC;<Nqzs#ai>5{2FiugYfB?&5~+fkHQGZU6n57g()N4gj{-277s4#3n9a<7uCF_&-vRRAhJ_6giNiq@7*G+3yk<17*LUIWxtw2_q*o^xhoz8AdNrb!@j9gI|IDPPO&|o)6621NnX)aW`ehH#XZb--En0&q{TTTPu)sA)B1zO0^e4UNc7t!~2z@ShK{B8X*d)EJPy}0YmT|>NMFG=pfyQ8;Ev~_TPa3k!U*t*7imIF|J<+u!4cuCSj|C%-a^_K#XAb2er2g!X?@-S3L5hQ@{9LxkIG~4xcnM;zQRx7`(PH|5$Q@kAT{(?d)%zPXgWNhI%MQo3!B^%otOWQ`18wixuVi%oqeLVYmWVX~|rw5~&4@O93XYl{7GsbHIQtLxg0mM4!q*5%E&ZIJ35HyY#fC4BwN(8ns|@ea)<`>@9AU?Z-?hIVix20t1BrhX9BG_nu4}(Cu7K1}KbhtlKyx`<;u9;TNS0XMaq;5Me(hlboae2T8qAF%*}J`MxLlkE4_pA;?potfjxdzw`qI36IB9`Eu;3>uFy6od0jjx|+w_pS7>Z!8WMQsx#8dTBG3Q>5?src^nPD>F@9UDcPT{9;N>wkVc&#JM-#c=AMlk16AeT;3i7{${1HzW{zqzZFc$-fM4vF^crF+%QD(=T(>g2a#QvQa-Ehmf{EAlY)<yK=c1=xbgx4>glnJwq}Iu8(*Q_NT0}}-#`eGD1*wS*lY_GEK%*mV2QMslG#Re*6UKj9gGjM0d^@eVa`b)PCn?RCtD+Pd@tJ>xZ;AtE%YxrIlJp=bx=VL!F@_F;2N(MwI;x^7YFZRZGK4<Q<GxKJH3xu2DdHhCRW^Gulshz8La<QP=Cs;8Il+S0?@4M^Mpk~d_8l#=T#D}A&`!H4?P~LPMaX2XY;Ew(l=^R)>&jPV)3I%#j-2Jr3^t<{S)=PRxcOoi#`t>X{2w!1LbR0&s;AV&mwXN63zlh)eudC5&R77$Tsq-jZv&6S$nN~;*sJ#L#bFGrEXUx1CVj>-Jo&Z4E?XV55XSt5bz*e*vT(JS7}|__ff{3?%Bm2F7iI%cDA9hJj|=YrEM%M7AZIK32DMVe)t!}7Z9Mh4tr<#DHg-^MIA5MYIO*0{C2U1*i9C9%q&WkQ=B!lv_6z`XFaR7hKpc+=<l%5Um_+fMeVq2t{nQ->C`RYH86|GA=PbL)P|6LCtXkX~f-5|ED<lrOE0ZN}FMH^24?t$V#oks@vbpsEJn?mrm<f(cuBosZg>y~X$KU~lmiHAuyr5UAMjmMnFiB@Zyn^>vf39$4p#q6G=I45eCElLa+NZR2^v;>;8kVL98)!ONyL!Kq6BEnQ`U!d`o;%ReW^0yMp39KvdGGfZOsuuOS<N7`cJ?kQ4P%B93NbmB<;#0<R|meFD(8xt5f4x+s&xu0-WLD)heCH2=xPh!^c?D!SI=VM4~2vKAX9yzDV_~I5|ufI2e#mr*@KWao;+5@WG>lC-L4cxQ$f4RIB1?XDyD#tazE<)xY|c<e?yRvjuOc*rOumSM-)wVR_cOU12q+s+1tnUd!;uxxw09T==@tn#R9ZthibDMgVww-X|Iw2$$71u@1h0`XgW=k(Ik{u=^-HsVyD@xb>PQ>`v(LeXLRQk@ngwKx{#}X^w^&D1F`}*(=TCFBQu4`xYl5rBwlHti1o`cP&6zyk?0|SQ!@8l;mS$<TK7l%LulK05HJ4g7iKJB;G(jfmHz$@mhfdfL}+-%*uZ>|D#fKmX{#sAU%{;#h`T+UO@KZr4wfDM<rwdED9rMYIDFVf2q6@3|Cv|?XiPFBK&m50&V`u7Ard!b14_CDXb8Z%4|EjN0F`iXjs);chGR994~SBO^74Bm1?rB!u|ygzi_pCUa2#*!>Ndfc?e8?z#pgp75$JFlK9sBa<b--nSO!l(3#*D_u!<^l%Q(mgK)We;oe9h&VQ@|@4<PqVJ2D4<m@)Bn6&M+fJFLm9-E`?eSr}j2iy)PrW@_rP$fIC3>`haa89{Tt+cnq<kr_D^2^)G`zySp@V}crD@q;#m&X&>aoc)h%rPzo8NXM0UQxghvb;jx1QTF-hK7&%v4X7KP#=$3uVhKnf5MS6Fuq^DK>jSEOuxC1sSaSv9XK7Z1U%6$JE_Er~ExQ)4m{f-=d^Cqh3two$_RL4qi!O^29U+tQGUMxP26s6Mv*!wwgyXI&6=P3*-psEnWM?;f&Z4G3EXJd=IE|L*ge2Y`4~Brx8U>1;4D%{qCHGU1@MawR3abY;?>K}vk0wQe5AX+wbt?B6MLA8`yW6jzI8vM90~e*z4I!`?Oc(~#`Jn$aN4IncupdMKkM<k7hAU!Mm@C~pc^(N#pd>6!9RF37%9BG-Rjd25O{6d9q4gnc<1$Q%yrTPsI8F5n$VYd0(%aDU6iqedLo{Cc^TM?82v(P*QM}`smHfbtX-nAXApkX>a@CG@@{2g89@Y;{EGsP+%TyEG+(JaZw5`uTpS|0W;*sk6fs?HeW(94-9(di>8MzY$$J8pfo_G%IjGzJ<ki6mpXT;kCF1-EAV`&%^M_xWe)jSlG3b4I7PE-)O+2A@uPz`P}!EwOdkDw4g1FmQ8>%p{DpDKu^QJ7J4G$bPDR$$Vt?;$N+9d|8AcUOfVjd&)-sex5Hdf2Cw)*6R$=zRPt7U2U&mdj0ibx^8^C9D=;<>Vi$LMOnIc|IoZR^<I>oEk9ADY~v2JU64t(U<Bcq1v$Ab!%?6!Q3$8XCJKV;QGa9)4q<w$8*_%z}uLDoYC;s`Hhpo8~!4Zg0Kh0`J|6=4EjGPF2Z_*<lO;EZj5XRm&n4?0swve6tMiy&MWs7A2^bHqFsZtJ>aHXP;K8dW58ywGt>OX(H-*_|5k{Z0oEf6p<+K#Rz=IGbjsXZ9z!QJ8xfO?Rq&d9jEa$G6UeMCAnrZ<G05EJ{9ZUHITOq0htZo#hI7xgu+2nWHN@Q0D3I&zAtxG3$$~t_fBT{R8OnroKlGbkwGK#vjYyHyWZMD!PS1&6w;LWluurF$I)mC>Lo;}8%l0Xs&NN7-X<f;T23mdbd{gd-{W&rrn;jJKiO}-08~FZ=M3Qii96)~JJ#jsIu6K4z-i_NK=wJb9atUcBG)q9hhdv=*1;A{R(aT}00)_hHJqmq<E^1y88*VUC=Vg^jJLxAG&<%bVglxm+S0bH*04Dv5V=g3*)=IaaWdZDM)pLRXQLeoZGEf+gq&W_BTWh`9Mjp5y-5@V6NWQk-r=!8Kr;0Dv)cRA4aif|O-O9OxiyMSu_Q|Pz1smTc_@Fs)E!kRHSG*<!#d+!lvg%`6Z+5JWcT5p_Q-ORJoq1-9hfmHHqzMAtm$I&bYbkRL_J*M47SO?(@I`u`BgIQh3x8-{Qn-&Qp1T?%C?|s#r#tTUcG-7v%6v2;O?@ROq^IBY%r<zzkP`49dI2$PxUSVpW>D=2=9#TvKVzF~FRnlj6$kcKwTP8!V=$dwSPmR&=_!9}n3+u{2hjY-BguD!_9!$l(orK_cA|;)doz@{-M%AZDQ}Hh$-k&e$5;eaP$H$6K0(37N+X*Zt@o6Y?m3zpp(pF6&CFUcgg-@XU<Z=K(f4LG*7L<?zzFo5Yn8AY&sQxEo2L<iNMW39nYXXJpcZFd>{S@e7!wnkZkx3=ZPa4vbOq)A>Go|vWaiY+6!92sDOUYbQ=LU_WzD;|M}m_Nu_A0Y21z!efweNC0lO0PBU!|w#*z>g+M+5M>agATc@rBe&rII{o00ayk4gKj2&hxG_r|@&R&}R4D%ciL2ru;XV|aRF8m_nVa%2E1d!2(8GwPGcLY7`d(>O{b`(#pVupV%$UzS2=Eivv3QBMgG#|>lFKovJ+T?>^0kZDn+xuVD%;m(biS4XZeGfkqMEU>2<EIm9r*|fzWNH@@79Ft>|)*hl7vB<;zo?_%=*><&mf}-}V@t}zSjlGrvkQ)-PrU3;%;SF>lmR@i9l+C1rZ~P?BvRP4>JMkBruoL50WSH3A;b_hVXj&0Sa|aefbkBA})k`4i;~g6l5wrgUz(GxN#<t^@Z5!<yqua01kK!!+c<agf$kj7P5??hmEZ1S{CEYVHTw0z2$-%_|4Kyrr3U>s+jRUhtadjqVU@M<yW*+9&<n#slDSs9DehL$98SNMUM+I_dq#T+2#qVTQxXPUNjp6nj2J!CHW=unzl6}lK$S)1~&JgHUkTt(upXUFMN}^+b=aNc?W*A~V>85bhRwwL_cN*VuMjN1%HZ9`U_1f`nH<5Qy;}SY~7igorGvm|YS)Hp{BGIJ9Cr^kzddRRH&-3WuTII{1g_uSUp%9=Pf8vl4#c^HJ7NvOqDT(oJ1Bx3yN-2SKaA>q4WfBRFXz;5rL4}cnBK3hN&LC9YNp)H%!pjP%fwk`F>8DmW3^9SfQ7ePModuVCX1)pdlg>JTB|>}-5wVR?KM`yUhKS0Vd?Dhd%Sw7sArA}nv%&rFG_TtR?PzAEhSI2BT}Tn#x2Ycy=cW^Z5NjtckbsL^lBlmo+n^Frd9*Jmwht8u38Iz6iW4>ZS;9OL(pX_GqKdfCQ!!#=mT(osTTW0gqEhD9Ytq><A}N}flM=Yu@SEPBSAJXw8o00GQa!YyHL=aT3^PI|zdYJXLv|@-uHjf~HhM)LzPS@YSKLwSEMp`o+R{pGyJ#Xx_C5Ymc}0_Au$Ah#wy}Oh4JP;4Q3kk`>oBLNW*2R4?sQj*JrKNp?LgF(FxelpluiwZu3QYFgF62)FW!8LUpX1FPHTP<#LY_X^R)AmpN1d0eUXU>9V3`TB(P{YVet8g#|I@1$1D~KiTVIkI8P6(aEh7AYE{~$JSwULM4V}xA>wAf@?H%OWYIHBd*l$PIB6CIXCfbss96?2bv~rA#is}*Fug|yh8RtAkQ@@XdQ0>jsukMCgY=K$SPGQ@nip^h!GX7p8r5VP(;!|#)*u^<m0o7#;B2tKs-aSBC)yqCjc%A@Sd_tZiGrpx`1U{mEwhLRT~A=73dcpmf_iV~blq_pJChK(4%-Bz$w<ga0yj{Quu5UXkFyk2Gv+6CQEnCVVT(ptMU`bUVnhlVJv%~H*UzjQNG^CP;I23B@e(0BDTsa|e<JDH!YrxjhW%~NV8lRxu0YzfArTg+x(P~^5q-91%d35ln1XL{0O3zUw)p56OxDpp-j{J$%E!{DMWJCFgw(^W!LwoX4W2hl^_q(*J7&D(*_=&H6vwkhbmC8i1-uDv$49^1BQ620rIe7$0SB74_@yQn_1LB1fyanphQb#lMSIFxME*4lPp(=>2R^hhRG+q@s4%|-<2}wAC)Sb(bTo3Qt5f@q_f@LalRM+nQ#r52c)-0eP{C2YWkhrkHi8|CZFXtt1RZwSThq(7T`i|BL1-2%qt<8(0F))ekD4h$fP5%DDql@xfTnI-`#cG$3}}H92q$P3GLcyouj73__FGO0pDVAU&1y7UKn4a9W$y0EkX?n-7{IWuYXbfG%ROMi3c>y``Bj_fhw&mJMC5s70pKL21O;XiBiOJpkl!X9Jy2z40ty(w*P#%a|9I)89iqseMcAgq<p}+enC(rjJyqL35Sca0jFZa7B%LP8N70zGrKDjBMrL$)>QVvir7Y_QLPSyU{%#rE#vOn*1!lVN@pjG>W9vj&unHxm0=6Hy9AaI@DTEP4pu>BdOi#i{!!D4?W_l*%&Yr0bG}ebQkSe5#f%;hp5zXY-OK}2Z4I!mdrK;XQ7a9-|T98b9B>j6bKJw&r=?3J{eUc|nC!Ewi9~||A4nEq~s@|L`KFz|cLL@k-3Z6A5o21ns1R|%Wiw+OXhSWbtwr6M*p}9%)O%;xV--Lv>ZJQ7G15OOb)>At6BNoKx0QeP{oJJCKWzv_@&s#^HgwPpDXJLbWQ&K4{hlW9-8TsTdt*Kg5*p!EZ^lB3uF8l?TC1gXW3(F`R9?J-d96?9YvD(yQG8m{zK8l5w*N>J?8VPz0j#y4C8NqtPY&%JSig8*#I%ieDP4>AK;ki@rN95ls^0zG-bKS6dyexK`^@$_`-7FMHLF#<UopG->c=b3c$BL`o_;gkPaQwsGpM35)KMVCDt^&k~sgBAe%N5sK>pRda;zO5!Aj{_%OTI6^vsDVtcuiguzq842{X|t0R_#Xiq=Q{T#)HyfVQNMJH3tc~z&|_D$Uxu(B>r?l?W!NVOgsp85Yt<)>3!=p0taU3?NWrnLEGWpM7GG&XQ~)PiAx9IVn`X`k0s}pvZ7)J=Ibzj{&7AsUESlP#s*Hg4ER|*ly$U-9L&h_Q+Ud6b^fdLE0Vf~pX5F!nO!;LJ?Z4uprbj2cdZ`49}AiRcpAziwiDYWvY$2KVUU#MxnEOl^r_(y@u(ZWzTk!m8;Y_BaPoMDz9rcqwC}Fc|0{kqhEoMt3o_^l&;pXqXKK6#e5Lfh77(M3K0YEg%903~NG^WmfWp+(RSvp&r#+?@)@=e=VyTUjSljV^A*;2rdK5~T77qtYRGp_DmXp|NGKbc|C~iOGffJt%VDET*Y&eG?K$J#^c?i?4*c&pk0DDi$@SHo=4k?q-0GY16A<7FYBsdY6#-gc0$&ZVEzsg+h3-3_x%*0*-`d%TOs5Bw1Ulg!Qm~o<a_1uX1i1!d`6qfH7BDI>I(H3k%9ve$nHJR6cCh*3C0~FRCiY5x8ALxuMr=O8i9J<dW+3K>iVk0ibq1xD3J<pF$j_E6F$SO5o2H(xBrGAITpI>nxy*No^h(&F~0VVz{K31!>etsrSgg$lg!#qG%g^FXnI7sSSesm=1$<x4+J}D~ezMxV3XYR$CCm$<FV$DWXTUm?HRt+~LtX?eGSnW^*02dB2PmRuNA|pY&b<{7{mG*4lq^{DQl`q{_t=DYUbOcYa_zc2ht@w&W=aiRKIv_}ka-O+#*0p-iTuPhmivlGT&j!pd4@6Tev({%!&gt@s&;0&yjuL(CBxFglp%+r@9de}9Mrj(3d`^yComgw{@BL*l)1JJg<L0XdFe@XH6i7jn+b-jP=&Eis?hh%ln&jFaA^hjmUZf5AxHS(XM|=%(P|UCJmYp&8X_6mlD3sQt2Jdk<Qy8Tsn@u@<@vBBpE2bzQ=RGIX(3=Pt_cfT`!CfplSQQx0b1|(8m4onO0=SKmWrT7BxdGSaW5I>Pt4`W^7<lHN^O-x2zE!;Yq@7z>WMCnt!4OPwGO5L@IiLm4O@0*!`(~339*SnAiDke-=JJu8J8Df5kP%8ah;Ds*sAcU-MkHL!z#&8?s~f=FM-ui&sIR*8_ZT9yi((eU7(i{tolqc4;h?=J+@{RI7YfN|Bea{L!At#i@R?kc#IJ+ko>4;4BLUE1<XmR^Vf8eol{(YZR39=^$BEQ&UN?lVRCz|xAP_!p52#XQ$34;8Cl!yZT!2s&-0C*mIjE*JBAElkyflGfG7Uf$M%jdx2x(^)4Nngn2RR=6I|*vn;aLoiWa73#<=Az!#hJ!8ICAoIGD(%mQhP6lTH5l+PegI%PA;YzaI(BPLJrM0lVT3oiZS29hz<?at?CAvyk)ci%v%sT$#6X%SF(^MayeD_xVgawj%AxI=we0JqA&}JYx6ku@}VqIUgqJ#y*f8pblCfN(HB{QF?HhSgm5c}O~#%eFMRRXA_cp=-1x@4QakDERK)}R#_MkEDr#QG32#J&3;zo@$lvE8u>BW=fRx(jLqU9^{b9e^aKMoXV2Oh#1Q8DvLIf@y+(${&tIXguY1}%b?)BdV;{|jQtSOiMy9oDsYC!MG#v>;yO<@fVImYw?^>iAr{l7Dty0R^GviebDIpYVv1#0G1)YE`-FaXqQm%PPAMbvMdjElG=k2m@xZ(kID9A0CFe0mJD(hnI1jZnG=rFrtexYCdWG87x&kNa;DC^VDtV_Ai3@!NT7jE`u5L(2hOuhB8Mt|57=Nl)Aiu|W;k;fw`Re@$*s^e<R}YEsackxSpPjG8A6p5c&;#l57zn#zkuVFdS(qP|X#Fi{%tAvP%M8Th|okXX56M@lhWbx_F0$$=<h5K7-_MwlC?n&+?y96YAmlF;jlDBduqe?h|*OTq}fgp!k<>yObtM-%F3W`{H#o-mAvF`r+tB3IN3{eJ(~D=FTG58GB;#A|<o0FdY$^YhGeG3<iHY19Ul0sfMa%0pC>K9?VnkTrS_^Ku}7{?lgn79s^8US}~h)Lb2I+7yJLUL#nF46bDzEd7tOI2TuY1|PjA&2K9|F_g^Qx4Gg8Dt-X+JCd?Wx~GWXN^^Ex&T@pOy@sa9-Ay(K|8?d>kL5%o7-vidtUL_BidwkUg~^MiDTEZnhMs4sSqzp%;5~6p$?PZdp<bwWb;*1rawl_XdlAaaCn{<G4&6rqlTb`Ln<$~Sp2IUQV+nKk^iK0ZcA2NzicK)a`Y2UJMzb8ru+b42)%9@c(QiJU;|E!xGRkav0EH{{N5U0@iP`$)k5ubqdP(VVmmMVF!KsFlM^y>u{^1(1N?kvD$V508vtSbpb3NWPe3QvkgA$x%+n>Zzqt+IdMsbq`Q@)CR1g=eb@WMs2asvdT1}rUZ9(y1G@;SmBx+qLDHhMnmK`y#^SCd|TJJT3mYefSJ{f-mAv|$E-^f@gav1G@njv2gsYhZA&%xB$DfifZtI49j@gcrqzx7fW(VInG0#yT}<pV!nWkAlhs#gZPw+>VtXM_s|O`W(=;O@PYg4V9Z_G>Dzl-8*9>w{FnqR#8+j)SB8>%u3BIY-?Vh$kz6xUiCdCc*_S8*RcyW!J1@^c+vg_6I9RkFe#T{S?UnD$PlK`LcS`N2FFATDqop+!%l@0JQunmJ+4CG%j^IoB|l4%C+R;y1V7wvHU1*frgLHj*;DBzLvPe82x2S@p&5TWLQ+-_xAe&p^>nkF?nsK#=9Z+jVOsXv+<O*T$K?wW6;Q`8@X@5MbA0Xd0Xc{H|E!W?V~t+PVf)yM-Nyb<rfc3r)Q`jl^ZOoQyRKSa4_Io#-W9atEnEsW@~Nq5YcaLn^-8|-up~nHqF0|qx^D<NVzWe(&s-dR5zu6dv`hF`Xj!ObCDuR{Y_Xh;X)yJM3j#q0&5VfBN87lTHlLb7QjnGyz}R@DIE5t#djcB8$l;q3A@{x>)9B93GYGrmHM`G5`Bh3T;n!roR~Xo2K`f^2J@d+ldsvPmPa`!?UV~tA<{FBHbq=Ut^%_zSpEdKaL-)+y0`;{OXd*}2Yi=&6w<U_hLQ?WuiZ2R>MyrK=<WwSN|LZo35?FVF)^jDB;o0i*o2Bf@AzcHN$CKLFaRXm83V0#h2TW_6F3>+*PN`(!|HiQiqAwjkBh#AD`F3F46=DFEW#%6gc^#o35(83P+op@6l!Azmp(H8*XQ(JBZ$RpqL^z<&FrjL4NyS^sKQo;gFKg=Vvz^sf3OFmOsW}ygm9_u-Lh)5<r43_ZAoJ;<bWB1uV-1~(&$rU~dnjya(6^OxlMHC6&-fCIC&<7;^jci}P{+L^$N*nx;bf1fmlZre^YdTMV_hNbAP2^9DDx02vA40ID<->t?hSxTL$A%DH8mcF(P@l@VH+wR(G@<AsVgc_*y`-E#(`g*2F1X+<BI*_=z03P7w&sJtEwX~1P(5Yfvxu_(2f+#2NRd&bza+Pocryi3+n|fPtS6HF?bpI_-Ls1Z03fGh>2I&*Qn<)nbagUzW;OaT@M<X)a@PQ!P|>u<$|S6N0suK-8aGq>H<(hB9L<=f`joJmjDF-m=k2rGxNv06nf5_?xDs`I?kJ@n--whp$=n0!w=<DxvLpRgKxEH*Cr2WZwxN6Txj3Ui&v5z>5P2MNh$DrmAFx_y?cSQ9M`bmS%zFy*o{F+@KIJtxk3#V2|WHZjVPGl>p<QOKJ-Oz7qPll6Q7hCC?^>_gwCLbOzZqNp%`R-@=iIePwJ*WY&&>Dx5kBx_shRgj`BG$|ApjIezYpOMpX*x)sYd6uO%e+s+YvVy&N}_FSd$w=Txu(<ca1Ie)>pc?fis<paj~%OqXbS6}3d#Y6+V_Z|8*=L6B-hO%xYCwJtnVGk>6_x2R4Yv^PNIekKRW3#+(u1D&uZv|#%CuU0+l5CdSr3s0>$Pa#nWSIx&Q@BPDO-nWNq$$~R58qSwa0TaAgTmr<i{U3c)j6o|UFkHwcW>l4V2Rh@<*{q*W(jj36%S7^SwnH(&<&sfFPS2oTUGTlq(Es>g?xZy}j7<Y1_W6U%UAvKJ>sh32W4@m80-(;`z}_V=eHGw-Kgm@W5YyjSxCNQQbIePJe<2Nohj^?(kGLzSp7Fr#q7k${MkZ|9LtHO{z!uW3Axc&`cv-bz!=)6PQXv4R?ndx!TAqnkXh%;krvO~Gn{wBXXA+m8kRtzIQh5uS%dUDXx3-K9AK8FJw~)<Entp-oF{BSLrgwSf@nEN_Q*vV@fNmEv)72fph!Qh7P1uqAw3D8jlk0sfYYGsUPG6vy&|r1n0F2-p5}-Ec9&O0_Cl-M5*<guV;DK&AGN0K!ZGRav9YfD12nBOlmZNtObg*pId{uT&SVlmNSbGCa))0{BDGtYOYnISb;l|UfqMIE=NdV0dW)IGceD*-ZIP1~t<P5xfZi<2U5kbdioxO`ulTnW*5^2}A$TLN;hUPZS!@84RtQ!UvHZewyPUOFQR$~P#^IHwT$hw8r=(>e5$&QjnPXPDX<gmo))g%IhL4D4u#)OGxlpT5>Net2;b}ayp6-q*4PmGex(1;*QAWLsbLGKI%fGMMxln?+4D;1T&zg{o9<HuBRor@{YZGN5wK6lotJfAx~lcIu;g9qT0p)y>t9XxCi!y}{$1n}=KaPGAlU+9w2+n4`>XL?B$3r2@HPr1BY+g*C4BB&=T;3j;lO8ICVR`Vu%MpMpudOIF0m_GCroa5Eg>K4kyM-J_FK&hywF9^IPO~pVUuQur0#a!?I)3VO;0szF>>0EWxmA)DhU#!4kwjEXkv_6!ZEU;7)seib8s4Z!Z^V8?FQ~rfuoaKs$LKl2yV{yJS(ke__pUP%*SuyX<pC>xXluyjhNHWs=Z8n7{9UC08ORz;kA-xPF(~zJC3Y-OUAfKIp<pWSvb`RW)c8*Ts%-@h9OY$d>WM7z8z`0y7Lu9&a%zPLZ^pkzykN4*%vtxlGH<gl@?bNuLs#<ORMPgg-=@%wtAa$#QMrHV=#pZJnA;XX`M*_>fQbutxt0j?aux+OjJWoqCP#{ZEa@JXnC@pvL3mPLG74BSI)9e-%;75rZh%hal({sxd7H~C6&KfE9n0N^kUHU%v2Fd-YDw<292$rYmf-*HXV?Hvxbes_poZ(2e1Sd?6E`q@ddkh_B|4VD@%Q!ARY^{GDyLvitr++?^W;m-0tz#2Vqcv`VY65{uS=|K!$uL6>I~oBA{{9(bN$t!)7tlq&4$xQx{j?7dcdNkY`%17nJH-f=<U;?YB=f~k2#TrAkFVr`ozmrW3FLv@%FU@12uBhP?Ed|UpACD;izNtxr9>S5jz>-ps#%o;sA8_@YSngcuR#h#ZK-_f2=ha8q35>4N{Nl-kdRJr(}TN`fB30H4#7C|7d;MbgZ(~w@AH3i2?OZ|4jmvY`$iY|j>}6udd$Z{q_R(HWzXmm;)PHn)Gfj@#X<hzg9OtG9UdKE6|{TK`Ly~BqzsKdRGIVl(zZP7qs-WM41WINM0LnC^mU8!+!f&tyhLJ@=aku(Ts{=+Xu>{2T=`3IhRB5eD2nHS_I(K2E_+!wOz(_!;;{aoa>H(mZ+upEOb1>M$sFT>*SFlh%B)S@n$bH(7a2)re6YE{3HI-YdwXOE2_oOzwWkU`rsym5+)6N6S9xQGco-J$pJQZ-MKpEo?A~XrY8r0KrFM)-wP@_wLbRB6V1<B6YOKZzusTz?C^5pxZezU!rJjtA%4k{;HG4;0x@be?#_~bhRLSUDSPV434b`T(sNI|CQbv5LBw;}hEgsB!zi(|ovK`uy+RK*l*q$SlRY<nKQef%ezfL#@C*G@?KTRO)u(fc#+xmQPQB}1P|GwR`B&xCS1u*^9AilL>?((qw+MRB<`UMPFrS|l$G>C7KQD@&h%o`Dltna2!i}oTH-V69kg2>Z-Ntqa(GA6P{mkT#T0W7ms<y>6+I7KiVk(uXalD5E;lZzjpwqzpS9n0nyJM@@)=uTfyw%Jh|fX5dlsj`wi`-~Q$`*B658--t{zL~#ymwxn}g&8&QN#N|Lq}+S7&uR>4s`l7;9%#$IjMej8YgHt^q<bdBAHvz3Q2)yzd07(KJ~!}NUOz+<d-Cjy*u)b6zX%}O!`8dZuzYw2b5XHH7zxI#9pOdO?@g!>->n$EoM?jaN4F~uGkv6CaD@|q`$Jiw8~R5I9E=%Dc!@Kj@unj6<(+Y2v^1=dc~uRwi%jjfPM9{^n*|l)4-b5RBLT(uTjF$Fz%QrP)n`W?AcuzO?jbbMyQkkHsWCIDB~}`kgfwgF3#-rDf=qAldq(=%Vr+zw{bvoXnUK{LV;PDd@a!(y5)DzWdRhOQBAR?*a=v&Bndj|BMOwsRo&|d}`r)T1@hso*ghKTMqmH3f?PM)cx#nPzTTIv8A2^_i1<dfYrSYq;alzR6-Hb|owK~5WIl)sxd+UZc4>~Ni<W0#e6LC?jRz^A!zm0dI+gZ+N$07PTC=nWoxx&y;HJ>xC9vukITeNW8C-olFE!7H7-^9UteNFfpo>7UqQQ#?di9&2w_+qn(KIq8g>$NHHtpsNVRI*=rEICD{A=~Y+xgK*_mmUlr3+tgZ!lR^z482`$M4aSURD+LKBP@7KRTbLK90H7@srGyzX`p7|V|?I)Ci?QirCJI1&~ow<VB8`}%>1oEi99dhOIt0*av|jBC$N^0Iuq~dG02y_b~FS_p;U`e=M&$wC|d@0og%0F)kDpQ0q_11{1=wjqezQ6iH(-&8^B1q*`?3k{)18ej*iCGqoRtD^9IGn(glu1TvwO=CGbN=+~v*`=(({asN{p`g>P^Iz5{bVYWjb-7BFHaV*&}@913<C?!@C1!`&{1@Rs`a?=kTv7T@VbZw;^bD~xycjsS=>Cj@xi7_R{gsnWqBpih<dCn%SK^%Y5d5NLjf!36Lt$YFlq@|>W1R6|SxiqXI&MM9$Mu5#L_SaLw1>EM#1O|$P9+NCvIkw0&Lz@-4aiJ&|R+|C|oV#RfQCOAxBtp5}0bi<O96;?qscHNz;KJTpU2UaRZR@1r@39aNf{FpI6>Lu0HJs02NDe8}Z7g$k{Z~20tGo1{1mRR}tX-#WI0`EHwf9lQ3aaIDq8S(m(c6$ICN6!DM&pD3hGiYz#W9+~s==PJ?A!5c_(BDH?H;wasVwNbT`+<TZbpAbZR%`2&9C7yPfE?)w)7&s0hNy1aN_$|r+ThYxG`Gb~dzfju`o&6Z*&t5Q>mNYm{aO>OdjfQxwL=DI+!BJg5&@%8{=044X*f*L>B>f)_XBkCzbHv$>7ik03AL*(H{%E``O?6B%tHA9>>MI)1Asq=D#sbz_pybrNkH}BQNneH4&tqUw<f_O$tk}m>~&|Cw^kGw>gYYvnmqcfIJn=3Gl_kxRzuXXHOi7G8IVscJ~Jm%7Rok-PhyKF@D@Va%`;j@&>H-~<AcmiU0wGX5~2QNlnCTUac>E}pN8uuj<Huo-;`bzwgg@ivw+A=biy0&wT)R3D!BId9pOTVo)bt3+Q&+$`ma8V!DPs$tYR>u)S*0~0OFdjWI3~K-nDyND`h+(X%?V$Ccg{7FopuPPDi)yVlBThuK@Z0fk|WDR#@ieI}>jv6`@y0k<V8r`TXOsC<3d-I~yCc+m-u1-NikJ2q2)N#>%PI;Xl&0A<CG$gPl7k>a@1L)a#8Ye%xDk!+X?d$5jqjY-U}J(BVBqk2Y6$4|+qzF4pfYZ<*K#-|q$6-|O-n4DUNjIc=pooZl;Il&@Grl^&Y|2xhP3TLwO$fW*4kkH5&{PCHG&tAF1N#@FqPugdcULmsEJj`t9_0f?Ja!LzsD@Tx1?0{2Pz>F{)%Jf9AfL?m3ikN~FosxA<DI?dXD6sY~ETD?jQ$CQf-5ta&1z%eeH3eQj`DP>A&@_TJpsP_T@zzP5ykN}JTumCa-C<X0dL4joT!S2&{$|xbLt}lDk2)m_J^|=tLeBb`R`ue=g>@&)ivG>h~4pk?|clA|M$^GEP$238rKtV*9Al{)f@2>0n&lz`r{`c~_w|no4kawz#v!A1U?Xx@1*)j6$eGDVN%ek;6{6}(aeLXQ)i?yvxoXAHUpJe_hd&FZ^En&9o`<Pd*-}WD8Y#7z2^TvZW#f6iGY6#hd->Q;jl=FSQU1y)G&;E-r1Xs5|GJKbDK9}0gkf%p~s6D0BC_k=qtAtL9egNA+0s=ub!qM&Q8vFOHTq$GxDP4bV>^cA8jNNnRgHtMmK07{yyswuVzVl>$Qi*qh;%lAi9pRJy5wi9_3Hf=Ir>=zFz4DcqG_`V>w@p6zdK>Qpmuot=WOKlNXl!m$rxPQbT$RcyBuMYV8ViE)w{bbk-j|sDajL89I#_aU9aFiuv(>eFy==uU94nJd#9?eXSk{RMYvEi}S7VcxlHihYs8R+Zs~5Lp4N|F;lt(IHWFnB_QWmFyk?lzd>76(LbcaoaVs)fU-ICi#E9kHc)7TIY;Y2o7m6S9$K{{PrkQhMb^23iRrIh^>N{-HP8#>F`ssRA+aokp*8cHaL%Ld2iY6h-Z@1wVYOhMzv1Q~^<B4XxImVH=k2~V;|`?ob3xn~SJCu&EBkXub>M*HzH^C)8$E<3sUMvcXK>2UqI>sgsYW$cMgHX)#=8%%*h1PT>ll4vN6WQ=5NJT*_@bM~!!?nY1?mLV*NuFkjXo?<H~sb6hot@}YJViCvrb=@dH#&IRxE7=^feJ(8l16{|7JddxDfWZ3&g}J=5D>g$jB9fFODYOQg-u12e0`{Q(vY|*VUyVn^05n`5Q8%5te4N#Q9S-NiHD(-6<;^z;f>_Ncc>><dt!=rRX>kgr<%df|C?j5}n7EP58UKO210sRsnog>zEX3K0C>YA}r?^+~<jB5~k=?IR*h?31_R=P^bW@zTp$rFogyeJ_&dRc|QO@HDJ<`1E7#4_+9iYRMEJZxZsIvd>PTU|>+Ks;m*6`S3V*16hIH4|VlO0()xkyYq&>4-+OiKCNQvubUcH~ZbET0M+E@K?8A&uQFVeFhPikYvSADVO`vLg;v7o8RlhtMz#N;{aAepj|PYxo@Rq4-FlS{10Y=ieerkRmu(KTs9)3+=rpfi`Q!$v>|{F$pa(hQl9dQgICcP8yT-s71G)$<<DI#!2`Zr|S}}<_-s%saye^t(<ik=smDqRw=F}v=10@yA9?+n-27VQ+D?p97r4QF12#u!CVrdC8#n1kJNl`#J0!5c@uXjBl4bTIFMpmE7Tq&AUe{qRj|j3{FgSLhr*m*H+|`78qzrCxSYJ}HbkT)E|Q{H3hSU}lFiv+J7MFKFnYfC@idp!dhK%n48cvsH10I%({0xmscotA+$h5Vl4Mgh7trYVG$a=9MK0qK%IIQ?5R3_=iWK)u9sE8|pr1A^w=|~$h_0B>?_nr8KY2i2pfIL^3J$j6Js<+$o4P&DHTtRFL8h1CDT|?vqcc_9QXw)h{=pbFo)EYlg?{uMF{Qhl;H5&|zhEwhk{VtqHcBIf%yB$wcxwU*<?D^6&aW!Tknf4i7scmyqOYUx3{{YU5<<vOYD2F-x?AXpGaqC4Z{i3*lDRuY11P=#;PB_B1}^HI+;3{j)(ds1B*Vg#JuN79KWzia3meuLvm^l(I?(wVZZ48RM6bW6aZ{P(3j|1FM4RHGbNckae;r}&(a<Vx=+A>Njg(E-+Cc9y^!U|+k;e<F{b`eXOc^D{7o)Nlug!@tw+Z+0=WPM6O=RMa=itkyGO7f76X#w_mKk^~W^TZSQao-{3=MC69~#=prmvm3k`_5DskFOCn<SYe11kdL7eL1dWu&?P!O!7Ar#PC$7_kWztHT|hn~O*)o}+GTTuQ{v!ji>ILBIp%jDli-0*;@l1l7>eN#FY6tJQ_OK+GLL4TM%=YXCvGt@PDY7a*Mb2yS}GUmmUU_IPJ4JS<l$H`-Jk$fro!kpm-{=SFe|mu&toDgvZCKS@;4J?6B+fd#9VXylhNT9!vW7KHY{>BYU0NeYE{-<kb?kTJRE5;NdT`hc4*-1xy8WD!*rAYPsoUf?DZGc0c^-KZ%(Xp6+)bRo;+N+7<I+vx)oO2iOVVjo)y{GhlL<O7)f_}?>x+BJHnjC5Dod<{32T_1FvKn!fqpN}kRh${9j;f$%b_&Y@9YYo*+)lBV1Se+NLwYzJLwEQ1l*+Yf~BfB+b@%ko5puS({l!etT#w-DqP-Yriujby7FuY${?9es*mk9BJOA@M*5VI@cCMNv@#qrbO9XkUyX}HHaQz!;7z+VxlQcdYq1v{%|EyPW51b6tECI?Wx&x@I++sL`xPtb@vY<Rv1VJrcqId%jYv&hpFj#(D(;4u^hqb03y1M0iAfJ-O!SN&D`M$IPQpPg~iP`n!?7oER;qrXdNj<36D4q(^~PJYwqdCsQG%g~_Qib9P15B*F*Y9U!S&gDln5fuKPzNX_wvWMzF)dU%At$q@TF86X9>cZfdkfhN&OjqSnhR#H?a6v<$RXkyp#SL`E##RW=h|wR7<P42nfK3ER&O2{OLPODwZ-#OQ)WIW0|I0P)PLyX#x;@J{;6iApcv)iBH>_yTSQMQM3=OA`dNCV>ykmRw&xQC9C>8u)>FUdHUv6*Jmiu5@`#wwq;-HC%DGou0lgLnG@XHg0^lLDbT{U^Nq4Ufhzt?*?e6VB^uRpiweI`z~qe(sW>B|>j$PxipQV?WighC|fNiDJO%Ny6yP#}zN%ST%Mk4NEx;KZSlvvJ9JMskS8kx7nKyOrql>SxRKe1Tu4u|SR)XU2=am^4Y8SSji$KOmXnr%+I50OsR|xuwY_|A}DbP<^(zegO*j1AZcXNTYqu{cie_kVCl$^qQ)FI3^sTer=NR_q<XjoucI0YeyXt?M)(pav{QjXhIv#ZvW$%zPoVI@S+?_RHbMHOQJ+<TS>J*38waSx*ck%isLA^@6zxj1PKi<fdXQTaoR$pq8Qm679#hPwy^SqTge;Y;@rofTN1h+X`?Odb%V%ng{caR^p_vQB-l`CN@M-^Oa;3dYWndxxP&Qo@1VE2YmD^YOV-eK<|6<Kx@5sdm|y|<GL)JCMj=bOF}+;D5boD~%dCB<*qf0|P=;m1lX=iX;aMagD1f)j^_|ac9mw6(UrBlQeN>nhkJcp-T!G5tmYfGOJu08I#NAS7;~I9S)s&B2Q48OF#L&A(&FPuwR;mb3g|pku4jcF|^arf$HM7SM3)9B9#(O?v^McW0Smu|qU-Lhwb7qG2@2X8?)2Hm40;1<5O;g7!5gq(b2-yt~7pX4;bj-*0?`XI^K)6AkQ-yv?znjjH%qbX>UD)qgpgmoJ&J(Bg$VDktfHkFW;&kLKQ6%QHy?97=d#qGbIW){)+nR`2UMlM}e`>`+9g}`#<&S_x5uT6*vo4Ajhr7kAE5s7dvL^U5<8i^4OX;Dl(||vDE37Gwa-#;ZB1)T7-CY3{rDZHzlBm!k(3>zEh0A4v-Wvr$3k3bb6jV8gKg0oPxUl<DqHJd!v3AKUYmRDJ2x8i_pf9pHi__`@n2?En)Ms(@PNr4nV5YsG8gar{Xum?EV@-cErY*6R(EjdsYTCPLO^bz)P22dH3e&9p0g*s6nQYUAsaBe{HDl=Tx=K(h&nHh|{0Y|3UZ*v!=-Cj9xO|b2xE1M-;vVE_Wa6M-KWVbxPzN;->_rZLzQ&?IHMr4ZHyemzeZv4=X@5!WM^6At^|q3_Px<S^r`srtB(ec<18o5*e6~I*A<ebNGC;{68iP$k+XTBNuhc&>wA-&q*PS9p?X1D)s(KCkl51~hhL3CcTy_b*1zK(dvkl3sp8=PWcLFLO8+!d!dN-UhNhY*D0;lF$uxV(fEpGwLi&c$sddFBX>rU5*3%K%Ffv=ggR4BjEx|e&XoZ7}8-~2OD+>#J+qN=2c=2RZ^E%<D7)wZH1v`^rz(V{G?I+C(fepiSQ>z8Hq&$aaQq~M@=q%*CECBrC{xQUjMtEf8z!?+x1)KE(@SG`1*(#EDAHC^_5v+1d~sii1RQ9e+aPrpY~(8aGvAvq5@uw-zMFLTc;;7uE3?&sqDu$1Fjl|`)t@jgoX#^uS)urht-e?&*-xNQ+h6FtpcN3|glBNz%f7rBwyI>u@D#_2`bu(uu%c3?NFGo6sm+%ek6(1KWF+_LcC9GHFSF2o%i>iQha<!NzZ(8%Wm;qG&q6Ag=8L7diefCb&|R^+7D52^Hxvny9Hhf?Vcnk=9rOc2`Ml}Y=4;!BGJQ9fUW&)l<&xi2leZL6XQv#NLog+17i<oNx#JALE?(qsCSe8;n72D_V|jjh*!x{jr)?|!>tBDStXt%#s`H!p6GSoTCH14~IRTtX+0CWILL`mR8p<eqnC=gFPrYOk?WmJ~P?X7V{IiX0aunk__Cm57?wQXc1-Un%v%b*TM@0pW-`x4B09EtI7yHhI_cO!<LJ$!%!r!@{hkX2Hr-WWlpQY1D;_U(|OHaybbWC1YMg_FR^VJ7a;l%1Jx?C)_5;XmsHUW{?S`85bLy28QNMX;84Z7oMZgqD}o>$E`Hq<Rv!F-OcxHDj#H~LEqt7K|6|DLzLl!8|5x1PqUIWX^Ftl8{h{Bl-SS_99Y04J3M1nYf4%&>@S^6(W}JMfJGdF!Li<|#Do8<12A2MXLN2L{>gf>B-w=oO0^LB@$N;y{%{EYfuqAH^>3;0YLMq`CS3Lv&Lr{V1XMViPUkw~WxSI(T64ZZzkiHziG_EqLkRVc@YMX@r@X#1C~~b(B}n>hxAddukNYC!=R>4#+0<9^4~s`ohW_G;i}0P2#ul<Dw&i7>z-;^=zkq<|gWEtyvO}@g6K7|Apce|f+;12(L}rxy00|AwR__omVtATk;|Rabo<J+mRsJPAvBDw*pWMElpr--uuZ}sCp*HC&rvjnHUBJ)?eej`9EH7$I=`Po)J5Tar-g@kY0DE!1_R`zSx7yFt#j!7_A2P@D*OM{|hVwSxS<jX$KoFA~zQ@<n7Y-#YMMFjhXf3WV<v9gye}O9>s}B%iu`28^46eheh~W$^o(2Fy?0rLxe%{77kY84YG8hV2o-gWumcZoc_-R1g&;Zo_%l7F!c`&J4v#+dC&@rT3vWy9y@|&P?1Je95gW9j!lLbf7+A@X4eA)RZcb{cc^OwM>*XzvFgbj_l8)N4~lLVR|7Xxgr0i~PB2|8Pv5L*Pf#&XZKZ1dbW!}%L*psh>gCiZrHK;Ye@p8sIa6WJOYpX&FpbD`6O9V@~j^y2Uqwo;V}_V;h^D)vQm&_>w-9NN_=F$dZR^&xs?OtV}0FtaQxv~g&)#n0=`G)hlO*a|CjGs7uX=WmWW-S6F!w(|h33_WxPMhWb8#iR=fpqg$BpG#~0yVKd{^Z~!F=;8_aV0Tfeo#fBg(ycoKvrxQ)Is1A(?0!BSjrZ;P=g!jIw`^9nGdpl>_8t>{zC|Oygy0fD5kSu=nM^U+Mh$wkFOxHIR6Y|chN`kqku(!%gYYezH1+L%GW^Xi08~$0!4)9Iki0OL-42gjQz@VK8-E<!o)neMG!5z6mqI4n^v?<DIuHR@qR@X>F^~xm=^kXi0MV}U$(ijT8xcUVk|U#-Fu_3&*r?Ab&op;b`Rt6+lXCTQc}d0=t-3`mgocfePp3{-AM`Nl<`3$a#IMlbGOC1kF?pu>m`VXdr}PZ4w6zO}{TWTORH>uL<)Lt$-1{)2Fex#EV6ZVTN>MRRgfMdYXjBT|>rBCS_u|vmuzx8eQ~9ley(SPtSL+eETx&t?6@E-0-HA*|X(9SGRRn=&<QqvDa}gvPu7QD}5+T<=V@B361hn)63MbJuN5F1~s10a)=1b$;t!@ro^2<*iOp*t^FW48QZO_^RTJ8U8Cw-m*dy!R*teW#40j%sLQg-*Iosr)=5mDxl?5`+_0$jzpK?5`cR0ACQoA$Sa%LplnWtmij@xUG)_!A*z#H^rSVI@~`B^-?h6!5_&37{y-0~9p^XMtlw#>5pfrPIMdp@=Yx2a@pM0cGKdKtap{N075gUd&Y$Zj(^J&0<+tSEbLwl8l$ZkTG86qzc%(Q@58<mq!|mIou{&x8}0)Syz0PCPF&>TI02FNq>T*6f@!i1_|q44hQ>i-}|QOdUei^OL0Mw;T+Bj7V4AG$MMzaZkmPE_hK0tex2J9MN!B@napHlBb7}*!jY`<QBaT*_Hz+Bgs-1J2_qz$%W*aC*9Wn#<)Ja<^N`p>q5!b5RIpr2YYxZ4?eEv!-1OB)VL`@mA@WGhTP=Sy9&rW>YEluLVJs1n5k*lHMPYzYK~Wz!g9UdiOr1`K#Cv>q6mWl+s2qt2iKKKgliCqZF*)EfN~$KJPDzasa<*4wcz+xbAK>x11!@Kyupd)Qf9l;Jm_(lv)qX&v>ByguQ+kN=tAw3UO8HC`U;+{ql!YGwrve-!kktnO0V*3#W&$AzByh1<3L$&gz*~I(bOms9bnHV7`o95n0u+zsb{o%&Eqx=y;c=Q1y3Y^61t_>|rU5V%4j3v>6aWJ;5Q6$2xq`(6S)t$oEGAe?9gdEy(>KVV0UDpmq)=LnrPjzH$lwBnQ+B9=h1l`G)>nXM!kN@<Q$W%z?W^^{5HJ<7F`_684ai`Ez-9#9<E*e}q)ly{4!^zrjPR?4RYKSu?X<I_^f{&M_?1d3rInR_!`aqr(<%FHyZq=Lr;RRs#tNzQpHt4)z^HYX-PTqs;XjRTYeWBPEsYbx2;ua${qEH5giv~PYFat#gx|3#ZRisA?2pxL`}?F_nS$2);YT~AzpYZfwDTV}23B6Ck1K&<qQZnLdo+9gM>@2WiZ=e;4_(4;`xa(I9S-eu>GWmvDrfzcZsqrXbom}Dt(Nk%w!b50A*^*eZ5wBdvAzA0VGE~hr_^ViKV1Xk>T|ku+tjwDu_dG}{jJBA)Un$3y`{VDr}X_Ll`uYM+PCwiblC1K|9xIK-f6dd>kezB)_S+?{`dNh%7!fEN7TVlp@IU0H{m`C+GiA%dRTVLCeagZX_RBLL{5Vhe)G1kVusPX--b3p#%mqB!5ACP7hmmualVJ~s!sW%l~8)LFuqJ$srmDM9%~zVtgH<mux)00ro;KF>#}=P7%TobyP|LzXa5zy#X4i06i;j3$XMQ+j3$!|=ngE+rO`~YQkfpd;~2T=QfBmt;J=#BMw87WCL}6j)9k1;iG)Pb86Cc<S&X1;vm<1U(<^&@&C_Db$#S+xDYY(X7vyWElWY-kbK97zpm@~W;Df%>(W>dCe3tLJ{!~G=l9^Pz%Co`1`Jmu`>Bt<r1~s&$gt4`D(6NFNyfi+eQF+9Q55n8E1KXBb|Lq?aKbJ!?E6XhR@z2#C$mild7N_~2<)0g8d{%$1PZtQM!}8nKf_+V|RHIRh*3zCnWl#9cmBML%_N3okS<Z$pE3DB*YPr5kcb5*^(&_D$O6m1wm6JwjVT`iI9#OI7jBdSlos=m*&W6$Y(+OM3O4<Lewc}3-sRl_RX_LJsj;lz~(=wxb+lNXb@d)MuIu7*CWRPy9g3QfRMIt>6?uUqD=dMbErTh!K6V7{~LB{72<ThcfzJifG6Q@-U<F2cUO}=Yg*ks<_VDQ049Uar{kemZ@RA*=}WRQ?_GXf~h#Puaat(;c)GqT5ZAgn=o!FfTg0V?)&IjHW32{5=I!|g)wN5nlh{^q~z_tpNYm4h^gees+yb(M3e);o`h=Pzc!RJDxk!QmUHbRdq$^bP`nrU!xKj0`~(X7|dI-Fm9`Ngc?^$^U|~_jZQ0U7YljG)0Fo9e$^HEW{=+OsAUC&HD2%=5{uyD)(|S@meYjEE`&7!SjL7NRn}kIYQ}Rw}W9B9oXP{J|7+J4uF94@9DO3ty)6!>gvzh9Es92YGZ?7q=yLR;({fI({9IwCXqmZx)n8D2}SYTC#hgyfu&J|EI>Z=ijuU_0K$e2aSef!#)d$;;WvEL1r5@MP#y88<iq-Ua6G;k$&*}|(1p9$2sLgEgGHDSZ-gkxhelz*1E@Y1<}gi`X}-$hPR~LFZM4?c4NmJkZM0S?d~ea8oh)g|?j8dSs$3ChBIIsJM7a|O<VG63?jK8f{Is@Qs6jX_l<;M9ArC8FR;5yzEa7GhvRxEK?=W$62e&SmgeI+ubh)z10tl#@*1bX(%eq1s>tbO}RFNc9{#wGdIIB641WWV2xJ65IV+ZyQ+#Ti(c{qFzxd-EW5VG7eLYEr~bpZWye_uf^)g;2eZ8DjFE*1y_Q-HL}Spcal*pLnfszehUnqbg`Bnn+7m_Wi6q7YwEWfHNUO?=Mn!x8iW0tC9%y%B@g#ine{&9bxF<uK_}<0r-`Eymtw8vSdEDIUe^vB2_(E=bfChL5=rOvOa&_Zf=?1Ohb>q>^--1_yWUzN@e65Sa&dpSNt|*?2q?C*xLaq-@6PaUnwla5r#9*yL^|_F*pK@l=mJ#4=0bHu+gLwT-uHxM2>{gsSYyq;%`bs>`(whY33720Kv3=Ye3ju7at9MS;TAL4m?0n%qUD!BO!3=nq0hjJq1l)L=XAQ~&_Rf>hE2Pff3<c_7p~!r8_5-4>}nOd=7*F-1htOce`j7-NpH4u@IS(^>@;+{;6yg2`E}x;n0o$u%#9FC+@qnuQD;R)rlMACJp}3%Lvb#d%p1VPITbRF;PO`Fxsnod@O`<PwG61kxB+1IFTO;&f2nq&|&Sep4$YtR2`~N5Z#O1}~_InBpuC7KPY@wV_<Cy4Gd{WyFYZMHdk)4H4jL7Wdbta?R2=D^)u~zZentA_8lOFuC1W6K>VSSk0}nE>QZ#n9FP}q#CZDtPJ~YE*GXCV{$Qn^0D+9*<a<K9N+YGN^i^uv)m8gtcj(<;@6yL<kLjn#(N%?G$D4@Y_zVxO4U)RObsg=q?7M6_SJ+Ok2F3a%WlrHR)J^^Gr0|J4dSM2dGB%sw<f}7>MlpxP-(`uRKc>3PYK`c>}JUn^2hs}Bjx@6^j}&DA%)~dsm1ty^;d`V`|4>~Zr}Bg*8SRE8yq-TjV%@lYZ7I{VAddA3L$-vj~h|{XZLujq_(8a=i216P&m9-Qom*S+)jRph<@pC)~;_#=Pc;&*N3mv4w|fzK8%JriDbm_4<>OQ#<%j>r9@IlNGH3roNP*G?~lq((k-XesPbGaN<@hrS7M&f7~ANOI2}x=!YEiZfk&5Cw^nb9R@-C_Za>|DrE)(Vd~7;*(>9w?d%hLyBVC6?+~vsxOoE%_P@By(vL6sQ+I^dh#!;i2HWVc>1qxTDEXyueGR=bl=_|{si(A$_nl$c*^fNvW5RR&=^5C>!7kKB6A`PE|c|u0>X&ERmOAXWUs5LTaa8_QY;!v4L>Da`<unc6J!5H}<X=IrENfXK3%`_Ys7#A1Qy&gE&LuEmQC#$kY`2z+ew>3?Mvq;Ox-m^F1QnD<|veAVr!h1!g&2<~sCWn|>b+u0gazC1$Xf}Ay(Zx_*O{HJ~f`khU7A8<wSil%0Rzx99;`ZL2TcgswwW*0hk{gV7GCflC4HUw#7xX8~*%|)meQl;2*?JSvkZcXq;pnzK#-A4M*&<7GNjwoj@c@Ej4GjxoL1>h6-q{d%b_RG!*i-wH)f1;_`cOKiX_9p^pTjgw6cnbz7%wK+`(iwJl<HOx()-l+W?F^FG)OI2UGef)9h7e2yR)h9%H5jzgWFc0ix+q|ZtN~tT@jUZY1JnH5{l`5plF^;v$Pg+H)K^1AuDuo(Ol%=H!(##5tLwq4XFJ2FjjBcT>AX#YTwaa({LI4r8Mi5mv^D9!F=}EpT8QssnTMF@{IlZnr~I!@qP0yv*V8?Py%|Vzh_H)voRvtS=-x6tw*@KMB56XhtIwoHrZ<Je>y$lCnU8J_9?MdQfp+|Fj7P~`J>MYVTDafYbBMU!rtJZnD7ZI5#P0#>3HDR_FNMF6*5xFUnlh{*(u8?LBaDku-H=NZ8q&9y$fG>lZ*hks|VPF2O<$mElQrOO|mI#-EoKrle8`&8l3JZ=Ycn3Z^SkE5En~UgI2=JAk8(`padAFtkhj>f*$OF8!}*o?la0aU-$L=U--C~+reNiN19sGbX;viMm1%0jLgE~Qj^G~$#0X94We$N|A;p-f>6QjLf{I%8<Nk?s4xW+Xn7oa-1S)PYV8tz=wd95IT=TGv(bjrq>07)z#CYKOp*tGxZRs+HX{zjROEuV9o~2s8X5=AMsJg4WF8b5C_wlaQ7Fwr4dT{fNHj4bQKk_JWt<Ki>fju=A<H-!6PG76E>TDmtQx4)*V!$a0RRB>0n<PL92^qJB=T@H7z&akkK{dcf{Bw#&?MA2ArOUth(aM|m~qB{0vHg$00IC2(aeitp={G?8^;vbpa&`To-37f?NXqw%_j4i1a~@`BD)^<fByq`Iv9S-|Ksu$@JG9Vz;C&yg_nP158J#?`PyPrG2Y9hSNQe=JF<p+b{3$o#ZR0GQdR%T-Tg6fz4?=REL!jT@iv&wj~!|CN(bFlj5RLdp{f8EDsDH5n1#wl8sTHjBi@iRP>Iw7=r*<4CKYN;=mVPl(a0j{<cMZ}q5=x>_HC9rB&*^>{+u^h9c+I?!ZL&`51UD;KvNYf^IBgF^YB%x1(-SxDa0O_7|Sq?o|$|CX%_I6>bn=A99o%h_fE;jcto|AyL!I$F^opOxr3Zp>4f;iYBqT@$X1yh%0Y^1rzs7&OhFw47^%bAIB&;qRXsK!bMX42ZiLap_?R#@>0$vjF>=(1b1=7B#^F!a267Yc$0Mg*^jiDZ9mU9b#F7s!#i6fiQB;+5jiin#p)BVLyjGc$iohmDxqFG!nzVta`E`0sA3C?h7C5~jx@5aXsgrcE{w9pdU9M>Q@utL-?g4VOT0n8BiPlv07m<_Q5)yjHGw%o1WML{ZCKu@=(IeKb6$hmS>f*n=Q<sf@9(y-i(D^I|(}(8Zo_)DbeyBjGl+wdeHX+=vA%x>>8I@+-%h$G))6QW6<edbYe<g*t!X?D?J)9Oej;ee`^(t!jOS+=$vJy%~%K5CwK|o06Tm#js50se(Slo5G&-Er7fe6#8!#rE-tiy1DnOPxEA=_@}Q3Z1Eta9t^eC5EBH_9yzaodd|B*8{$Ah&_0XttTADB3Pikv2B^gkwjHv}&2t^s_Z9c{0QOw1>B$mBX6AIDnQ&(!)6NhXn%sS|6tLS_&!W(0@_g*jgb7qDD7Vj8-hZg5o8`#h(G<%zP}AJBiDw@VK1Wa!!Tbig0R+%L`HdW=w6OW(kXBz^ofL#JCTFRf}Z3mXDOTq=&+t4YEu~4wA(-VN(1i@Od_QKpNtNJ+B_8T|(Wm0P}hb_}&OU_02F3m@W#G+odMSAt~op=4(S!B>x8cOdinFzNP)}nw)AAYQ%XF;%gg^tf@m>Ex^aC<jH=w)+GQ}_0=Ink?-%b(GxNe^@MekoB{4S8Z9uET7MS;%p(=B>8x1n&avR6O&E>Y6uX#Xz+M$PGLL9UP3n1&djin8gfCnJ%%VZ(TSz1<uKim!^Yv<}EieolgT$ldrHXz=;*t~W2hqk4LS7Q#(yLIyXT-c;CPoP#kX9>Gbl?WlBqZ_6(Qi)>EhjgF=g(=M(Z~9~@f7W&F&8iNR-L+S<_=1!TtajyXEsht^W*f|y^*j^S+!;uKii#jo6nAqpv0rUT*61^50YvPiK87}@!wML_3!5gra*ZOb6~~E!;TCG2)zIPbSm?F$8B$8{DcruDBN|C)DIr$=lcVdvM{4+Tl-8U|ANMG_c^L_jxmdEXosPkRzr}1JYYc!m-`P)XyN7mM~t`YTjXW(Yj)7|>Z*+jx##hvLkL%(qE)-<mK>e;#GJPn)sK#(4<u0S!pll2_JZ)QxuaBfE3G;ZC-`5nh+RA><f|oLfLOz&BQfcwAQV=5qrwS{A1S+1Z5<YYdRP*#r+|o=qbB60+Xia)ss^E-`}*Y?yCDZ$c;za*uPApH{%)UM{Navn=UVOm8ZXN(O$9Qlyv7g0coLtj*pWh_*IdOBH2J&hR@Km@JS4ppNeM|6h_i$}=a+M@3*vVcM~M!k?eITzLs?7$7sVv38tnf96Jh{bJR;(VigO+|$(`icD7UKzDuVN9Y<~c_MO9>#*m@y{V_C{=pQMUq#3n3nb~irqysz{Qu$(@2FxH)?OSzD-3a`}6#wXhWQWTI!VTIX-SpdDzRrWJp1{3~vUk*A?ofMbC$ni5S``>T47V7$d4qZV%G(o_>-X*;`(D-4=;3-*aag?E0U8IB*L{3CP@Hsp{<FBD+7*Xkk%INOZ=*f>Li-r5jQ)2#B0(xnK8fCy+!~sXw$Dv5o(20u6Gl6biuJny+ILz&&vu|U|`9J<o1X29Am}p=|1YtPTvO6J#0Q@7MNIsx|NWm^nYM|()N8!;`YrU|8$eTEH`(-NMpuJxr6wA<L`v$h3fkU(%bmjG(nOFw{GTtSY4`~II-M)QJyN7gN;|deP^;O0uGoajlAb9-^0Bgt3nS3nIAGp07_J|}4eU&IAq1M6C&;S!GA14{Wj;yvmRVruCfawI9<|+)(ruug%(aMl-4Sit4(#9Gn(A;oHEpb2phm;yWo{64DOZXq;>FFmmIpvH><`P}LMO51OkVOmg$ge$14i;>onMs&=<BwfiJ`{agaC)5-_t|K#Lc%H;CNDbA17safyi!8@!|JJZMn;|(>Dd@r()ul%r&)QbbsrI`Ry``>4#VIyu%;e{N301s6sz`4oMRP77~77@luYaQ6hss8H<Hyq3WXAw>^HSH;gR1x51~^G4E=E5_Ue>-UgjhzVtfx<v1i9FrW1sy=&w!FSWguF3_G`(8TYfaM#}%g$GuL_sJ6a9<Oc?Ox&l_$OwaXw^dt!P3Ye$kPcs{iYY`-Ns9zs2$ZiW_zDdA(K!pKnUG!`hIfL(O>`AkMYZj4M%bZc0hMhFt??ijl9Z@zmF872e)&?k$Tk|FXwXR_@fHN=185AVQY6WGjA)Wg!15;`C86}PIs07a2;7#vbzeZ<{z=HWJXTafq6<}El_uM!N=TspHk6AK7_|fl%jO21s4z4j>{{xmHG>|}=?V0TT#j@@6V}Xr7ny3b1snMu~MOEhwL{4;k8r;k$kt<yw^9Z`tY!#6|!}6H$>8fvCis!16U8IWFAfymC0~E%tA{^CI5p_}P#N6ItD#W*rN>j=k>&WU?2CH>2R5!(kl1uog8N9TckVDGbQW84(_`3gX<{1(bRINRsk82rk@>R!#EBh<R_NI~}DTjw*t%uVpBn;f&B{ybtEu=n+{Fd?gEz!0$<cAJqFG{MPj{M93!zO$#-H%?#{^KIGHpV1P`LQ+hPiO2^-9y(FY;|a}NHSr`aEs}DdpFff#WV^sJ4(fiJZVuZ5z>jLf74o(%4<~Nra|XB56oifTp+2oe8@ok84k{!4R#NEvk<z`r<WzR#xccPj6TzW&XSjbLI`iiI3>X;qk5MXlCQbq@$QcY#ryB${yRL^pj|w?Yu+cP4V3b6@>*)i@BuLt?M|12a6S-_!L$mm&!fpOr@i@u7Mcy7c2tvYc3u(0?-(|YXGyR`bP72b-#TrzQUy77o9td;HD{|P8+zcBFZd9TS)x;aCi)LU&4Tb`eSmZ<WieVEU3DF(tv=MfY&^XdUd<LeF(Ldk1<2lB)|5`}edq`WsoatQ7>=5Q*wHaOm4R`5=7l-<c8nVYP}o#uh~<eecqAK)>1uVa?4dF<!A4TXSkoE3nc|gAdGm=|!KEFnL2R3XhKH<m3Q6zm1OXS^Z@*FKMagAk$QT4W->T@XP307#s7Es8pOxW;jyP9tBrKGaF0x{_cOjV4>2&~fSyfPMPeJL{-_Kh`<|x(V>#d#NGQ^dvQY?N=EZb9Fw7p5yrYjsaw~>t>)51z}10*0jJ)k*WF=*1n9yuYDb?*CMgq=q8IOSXfX3UU#ypo5rrEU!U$TCitX`r7<ouZ_PVFacpRwKYl%iQmrG+A6%R@I7XkhLIY_EKt(AOSi~bBQFW`U3eAgedsM9wxOKTAnZr10mPYLe(QMt}yCwgfLk9w>9hectngh%oBdbgNTnrzF`2i3%m{MAT}l^gfMdh1QK%r+d8DPRT@dMJKzZUv63m&CEVYP{G0A+$4B%=)pOJ)6BlkzPKk*}FO|y5Hg$$cj4USYj@y4L`4wZwY|saI58s$-vzxAO_Qct&P_jx{?1WM8AcK#rVFQ_&7hf<UHkYN50?`zc^c#!_#cIR<nn(+Q>ij^^KxoLBGg=Y_G3oKn2gq%(8lXryfzW-Mo!$XwXRJsd=D~}h?HC<|Wj2sp08tN$=oYiO4=)CJ7oiP^O5p(6#!8ouXZWU1kB!HWWs>ni?J2U)Hhp42(+lSjS^M6qin|f%(tjIwib$Y{=7#`3vWET(bwi$a#0jL>n7EB)AFr$bic&q}WJ@i27(WqaQt{L?QRc#vqAHu*DOaw`ao&e-fCMHWg>j)+i0|WUw+;9U429cxX-8&&F~TcZk<Rn^?%+2O6pt*OXJhm859Ao7YfgT_4=s}@_aPL)EPFT+`=Kk~1Ejw-{b>nF?U&*DjQEs0ETc&6R#K`Vwdf~Cv5v}P!Q9pU2Em*h0uvdOewsS`2d26xJuB-ur<Wh?Rgf36eaHS<0h@<LtfZ#}_-pHJZUlYU+2jnkd#k6cN=T`6>W2Oy9Cv+rv#U(3`h_`O&kZslK5;<Ae}n(ESHRkUxfd>?_47TtNn>N!nEe0NsFme$-9t)@+-clmcc}qqBxali@{eam%0@b@XUj*w6=$HX{>1JqPc4r_j!wBJB5V8suG9Xwg6Ni!?OpU;Hg}4{W9O(U0Neg8NXjne9;lR|@^WOfQXWWIc>xJ}1`pa>Cj41(g)p>jKvI^a&>#e9{DNb@PpCa34G3-%<PJ{T6)v!mB@&E{JJrDf{gboS?nBJXGOw56_>*c($fv$Bp=-UB!FfygTKz)Iw@#>bt>hz&F5oZ#4nji{XU&y;Q>cIOGKIYePASz&W~85mz!YYX;K>YxB`$lN)r9o*FTA7W>b+ifIZc>88g*d$CC4f}47)k-1xDaIT^04*5Q-eA5Kt@_mQg5X6XB~2OBS+9_d*M`>V_cdcBu<s7e>lv1%Fe^Q{o!B#OkqyrtA40r1cOW@0i(D3^;rf=&A+hkbfJ&UOM_^U_(u7rn|CK&F*-tUWD6GIlf5g_+IKj(6b4aJal&b?qfG;RI`dFjZ8|-vHz3UKf&;RD7={ESUImqCVKUpu=mzVA#r3&^@euh7o?=IQHaK&lP4e5Zp%jxA9MZaeuj}+b2PNSsM*9tEgt5ZlZjcTHGtXt1hMaqnFAp5zJ8bv&^LQ31|2!zAgrEJ7%Q7Sk%J+NU)BdRe0!rp4_KgY5q3WUB_&ywfkH~i4s7yH%p?4(aP;m8m#T*Yc9Ph%0+3;We_%wF@&>8@Ul5`(@_=!pWwN8M<#v3irJo6-Lg9It0O23Tf=sqO`U!mWYnrR^G|*ZHX%jT<ZlY~c@6eqQQUb}#U!*2b=GM35^gW5NU`X=rVBQpWCQ+G5C*d80XKkSR&pm<?On^XtLBjA!jR$BR-)C%m<r3?5?ga<LA<48JXDHJga;&SdWTQZAfYwJzwsIF2{>X0;K-G}<COIS^7buJKCL4<`;C(vH4qBeNWYfawU@y)O6xBfP_ywG(6<mVUtjPDd7%O`(DfTp0{553GvNbnLwf)s0AbQ>;Rqi`-SbfNILZkvaQ0M#>v97jHGpAy}e;6`ovS*|xAGJu#vhvYbMoCOZc&j?X6=Vl31V@x#B#w~T==^+_`gDxSiB_8MTw1v+rQY=Sv*|}uFEe9U-2<S@)F(IOqP>^tK_ik-aSIJ(+G(IWd(Kx72e33jN}K;w`gw}4>XMF~_=k9k5W7d`axfgYposuJbuJn@K16xj@#-N%^p+6uzU-x^<cEY0r)mjG7o%iKU^h_*(*rpR$v4``fV;s?%+<^B?#P1%P3*)OXtos{O7VW;>qEyB?0pueVGGfn{-HB1-bs3sq;?oR`ZO89CjZq5JV!FpTcC!$*Gb?cIlVANuRpz>iG|%F_|=mF<4Tg-4)L#hqG*3(3qT@>hzInwWEWq*>+HBZ=w4hS#{>H%5?Q`BVAc==>J~b82k&edUBTgV1D@2cEJY1Nh6cdVhJd-kEWT$diZEB$B*D%3gX2O=XiL+S^Z1Y!W5AYC;tQNo;9w~39OO8QR^+GxRso{HY!T?;g)HlOIQ15kx@hP7G%Qgx0LjvOi8(52ZEfSw%@(&L=ded(ZLK1yC(pL%z}vX5vl2wDjXXuALI<0WYy>#Go(P(HLub2n%}(q?@YZt<wyzQv5Y~uPehn{yRh@^@N%5IPaLXTV+Z~$qxSahLa+oy2%wdF>ha9|?_)b{8o5QL88aSr#R-&RzdAD8CD+0wo-9v=E-wMAwp{y?eacYM0tcWfvlOEP+M&^JMss}!H);Hg)+BxDhL<T|JBEKHOPa+KK;djZF@y9#nbh&3@kb(9IXt+Jgt`iIf>{E{?<-W*?d?2bqwHS#qD$#vl6N6VZ@hROi*xr=ff8nBtuZ@<!FVO)TL$Ho5r06Ug>@i;B%3x3uj|Tcw8mv>HQ_CZE64m=&)&v@J;${Y7KXg|0*t78<9sJAmU6efU%yGgcJv{wa+NOdx`^7h5w#hV%8`-AqVLX3mZj|g;kPrS$iA7XE#3IDtm0_sB4ddTzP|2$dhZ!SAZvl(ZDtbQ0HK$LeTFtmuI}oet>qU|&B{~xe^_j@Qw)oa?y3l}7yq|oiL)0fZpq}^@%5XZ2-?X>ShZOb*iHoK!+3xQd3XL|$0J^J}!F#Of1?sg_yvGZ-k(3TJpz?*o!N>cSO%dtl?<&?1Et^<x9M-A#toXZEeW!lis1=@s3)l<DD#ggG>rDu+!wtY6$a(9jpin2`W$?X#?=hSvQy(32ZWai-raOmd1W(kI{&_^r+T+BgNCO*%RGv?N7A@iPnVMppG;_>Guro&QdV1dOkJ2E3K$QX|6TftIqM8JC@{WpYd&^h>b%Jt@o(D#a*y9chqecrk<Ky;s+kD91uZI2zRybw)$~|RKTSeowLe&2UilnS=Q>ceZ8X#D=5x7rm9Ar?s#=(D$nrR4XI$*7s_Tr^3d{5gY%4fBS#st)tC*fIG9{!)8;0Bw*ZgW$$ju#`m_%O8c1z>1zvT8@RLtSVR-i#1)s5f19&yJPGf1qH{J<B>Ca_glJZh!Np(9rb!JeOn#lLIFsM9Z6@E`S$4g?+yxOv60Z2QemoHGkPn6IT?C-PS<zbNQK1wy*A`9^(R12NE{oz)t~Wq<rp}H!sFrK4IN33{vBoM+m_X3`pvq910u!vtqs?h-=OK^gqjKPE%b*76~XuiRsAX!a@Z+!!fKDQdXLXi1^NwBp)?cqY{{!d!FDI8xEKzuqJ77KU|&#M5b)i3g6y8rAu8KD7Edv)H)iT-*#zksU+dkcF`QQT`bhBZ<sxs&82OZ$R@R4v`a<eDiRHW&l+R9oTOC}NeQ0-?872A|EyPvX0OR^COYESl=o!01MpV5ub0?|?GOesWV4iFdiRJqLe3nRJoSpOqML3;IUUg90U7!}%%cU!XV2`)i=Db*i}?is(a{<pSSp^f<aqf-F49YpoxlKq9)M{ONUP=aeIAC`MHb*l3|`WC5VUH%boLxsIS4o0tfYU*F_<aj9}RsE%jdY%jf#F7XItzE$*1NXp6Od(5jO`yB=})tmS-U^HE#jM77Ym=qLlSPCX$w5e)%AJ!J)KuKg$|>kCiT*GZA)bm~qKS&h29@nQ5`u!8qP7L{Sto(l`TJ?NbB`#>fdS@AUomE0TeEDGHgc+Pp8vgfG5~UC-*Rw-jK!j6urY!n?W`&UA>AjU1!<r1y@SAc<j4DPwb}E#L1nfwn<2jPP(+X^BZaP$)m}LZ5I+Vs1VPHE2g$Z`hI(oK(!`_`90MGQTkZy-qr@ikGsKffpXAk3CCwh(T=Ky(P*NDpXIwF)t3v{Z~G;d8e5<tXFyJXch;^4LHPc$R!qCrw(;*V%v&64~izmfN=&rABRh$iO9#$-NsSw<Fx9Crv4Leeqf_u9e8)3OAmd*w6r21uJrn!kFp*8*mSN|Nt*Q3I3$gV0L&ra#s*~TT+!e>3t8T8s=Hu8ka~O9Y@?arb3w#7#$ls@R0?@5vqyR1YlGZmTm7^Euv`-=%r=sY7;p~Qv&u^=g+%p}Wzj8_00`vbQ-snhf9~u`zT)?vrB!t}I`+1bW2WaLI9;@x9Ajta>KuM*Ry|p{sh2m4a*v%yT*T%r6+%0dz(#>4M4pgyFk2&q-Tv&Wa5hwOE*(iy8aI9R*L1UVlaxW3>Xw>odc)R=w)PFSl9IY=H_PaeJcU{6!w02g89ulES5S#P(TvFF`K8g1okZBWHd?bL&I2`L1^OO^vmjB)e_qFtgwo#9O~#dtC+?Te-k>aBYvD$6M8RP4BT}Kd7q~GOVCh2%8^9oQUD!SC@V>wBAtn!QupMFGpnQd<l;mqAZYX+vCmA&5K?tAK@<6=ZHDkIpP9B{D9#AlimE4!|sBDDLlxlipLQ7;ibw(z8+?{RKocN|z6Yb1cl`0T;i(n;e+$^zu13pe+Z(GWWlBLhlk$)*JsnxVGVlW6O?XfQ(D7(@6lC?uUNQHuwz&tyzz(55zoz21oRb&EmJ|?DZrH8L0ng6GJh>hDcfc%yN?T21=x@1aW)Uxd&_aH7#G3-Y|2WQ>}JG=Ip5;lmX{t4Ww=Ii(EGT%Lr5OeJ7G}v^lKj4|kBMI7ny{>;LhxtOH58z@X>P%2=A3uAM05-PQjp4ZrgQjf*2i6fAX<n^Znj@^)q4(NGNOfl{Jx-jh1t!?^%x-hZ<$DPXnxfGXLe^<(gxcyXZKD}em8yT^VG}$*!{<<y9q%3Q<V+p!m<$T^6bR+PZRxCFgY5xwr$k}VKZhj}pB|fIWyY6ayOXc-Fj}V{k0$=_k5JK*t!H9FwswL3nwh0PupL6zX?^nb)k)<^=QX9;`G2Y9)H`>0pwtUNfoBfb0NJ?b8Mi<s{$sP0TL0L@`IwO&-2Fsk!`EM~s{eOwX?fvMZZGqhC}T&;@u!sH@V?hA-mmPti{E35GryId05tfW$SRe)c%BLru#*~Ck*DII?j%W|;*Kr^Z=rx?!2$KDg!QI>q~OAUy2=tby+GJ%h8{}IF0#eyhC!LQ;9SMB(4XK{JGR95XNWd;{}F9ib={hi+w|e|4L=2S&t{oKQ>L0_DjRk(A-hGipV;0(t@7&!)rXt|?IGbcu*+;>x^W7tF9%PUhWK5Px?4^RPA_l^b;qq+>ZexZzn&hL2UJKApHPmg49%4qf<gq+$|6t;jB~-<NA$gB<0yb<u-|Mmz?5~ARc~NQ&KO0Nef)$&TZnbz!zE}55k|hiceS|zBbx9y4LUdrY`0C(UKr^^VhsS4>+2$lm;#PlqeO#O4I`t?s<K8Oo4^V9tp`1~CcqN!T_3B_{4P{mWzP3LMJkmK`C${Ya6@Y=hEOG9j+N6+j{F45gu<*EWD#G@y=un)JyLkH!;;1}wI_20#3wHRdlB8Zt+}A$%x#MdWz4K4IwA$fy4hHUqeL|UW6Su|rm$z<8xz+Eb}tjKEED6e1?)|_W9-8*DP3e>{zlTjNs>5)<^cDGwZXfXD7c3gB5-3t<{a?Pv*9=k-+v5&P|ejB#@XW4z;5=gY|5eMH;#*ypbUk$a03ClRIIl4;KhiFe}{9;tvt`<z+Sj0R%L+<X=K_sFm<jj*V%Z=x5~D-uZ9*EB6P?~KaQ3^t9b4KY8ci}ZqSmIiWzQnT@TQ-;RW1zGCYgPRcpoC)QvPDv6;AIXp}0&YiVBPAsy>bX9wzvx`4wvsb-F+ShA2slc%*{#AWaBSg7eCzzOf6uLGe{n)=>82F$DVk-+&@>Qhh8nk;WO4iiU_E6P7~v~`r!vOXJe+X^h+JrXKu!lQaVB+s5C69e>HtafnsPzScY8Nq`_4mI_Ul*xg+b^-DIio!&Dt)+y-a~?23GU!gf2!#EfxDgfxD9R{r#H;|VMjj{rJ-sKK(K<8nUHpci?w87KtpAYz1~oWf7|k6Bh~p&h=in&fRX~CI#J1$Q;3_X}nPoZ~U`}gG-cD>$R(E#&mbL=xt%J~|>da|N2@^nf@F<MBsN?FS)xm3HT`zHA!8SU_iY883`EE<VxowETghuQU7kMu^hQqx?v#`#rl#-zZDh(}GWEE@kn-l){_Ky;qtFr=P9wFf03BdK{EI=}fs$u{hzuJUYvm^51?Q%9_s`vB_tiz)vNaC2Q_ebB$(ef>jda_<D>Io7ns(nt`U7K6g;wY0BH#FzeV@I}L?!z9w!Z(LTv$w2+Zowp9aV2W;Ud;^rtGj_e{9V-;NK>W(XwdHC4DT$+G4owyfM5d*tW5X-5HR@%^|v(yvx=}bHui=WSU8|@$a^1bsXKhu9gO2q1D%l2ME79lFpzP`2OMzGN;wd0OEsSC8ws=EC&KyFeKi6VR=+0W`q#ZJR2)h$n8vmAQx-xVp5Iz4LSfO1tpdSKH?iSt2R{4?jJdYNC+Zb&y>c2fjOe_=iM>pF8sgo`*q;*#*Bz>ZG#)Pshx8p_dk_d%EscU8fL+=u(HTGPz!0#b7ZR}2YXTOG#X6*&fL&ACe~CQk;X^|I|0zy`-2!ZxAR9bqpx5OfML|o3$VQhC4Rk`|B^B1s2}n^E729#*`m#1V9j;)D-=Axuz0^KDIxk&5L}X&BP9_3o%8;+)OD4)k;ll!@534_fDs(VU2e#o&LX%|H@^n9*zWibMhtq_z2~LvW+l?Zr<bnuUI!3}r6BCwORwRzCUS34WfF!eC9--yCe)X#=qCsJlXo_c-$`|q8yPXnYB1j1fW2FbZmM{|vXBYx-V$HTt`a<--Xa5~oAy?Hd4{ZMy%n(J<R#B@DoF$yxFqk@YC&fA(o#bSTZHO#<VU4UlZx(EU6X#5mEBiINI|&1TSSvd<EwvKxNOuhEwfJ6*=lJ?62FCq_?TWfoR{{d7l4S9L2}IEg-y=br>zs`iLO2l)Nwy=#O<c#Jy;%I-mJM~sKE?NX3F7K6M!#O?PX8-f(%sjqQjxy~w^iS6%7$X4+dXkh%od&FAD{(Cu;1scM(?0=&RZ|kvN_RGs%m-SbN2#!o*fF!kdF~k4prumoIgftV^rLP$X3ng)MmLLecmTXa-RxQvf&3jtxaEL`^0GF&vn1!kP=B;X_Fsj&R0Udcd*IXpcIbbQ7Q`|!AbQ-^LD^++eLZ4;#xsq1rNWCNv1(rxx6BRT8*pB|A8@Ka1DR$vnW&{jcDXg0W3Eh)Fkm!BPp7=(!qK(GP*OiyqM(!35qQ3)`}TYErv0KIwOUx;8~jW@sEN#d@k}Cfy!%2$`ymjIKFVPQ3^5~$T}5#YVzg&_j_s?_*xTKCL4P<@Zesv!E<c9c5%>Gz>m9}P=Xx`8O>NaiO?T6nf{`E$F1iPWi7S2gwc}ov4P=Kpv3OVwiteL-GHpTFaePdk#t>ek|U0auUuc3r9pBeNw0!?SZ0^n3r8SI?p;{Eu4*`==cG6mm?|jq+Q)o_cLy2$+_z~6y763IYJSFE^}~>+;VZZ;g)^oG#5<v2on|jo@6XII-@-j<B}t$jDxj*v@ii!FRAPTvpUp+uLk9oep;WbGsj3XBAkM<ACd^Ttt1(W+`B28yVfLr^7b~KZ#0LL4B*AU+Tu(=S#6P>rVf;~iE45H`$FyL_D*Rq$&}yh1nLiCc?LhSO?Xny)mzMS)UJ|WzqBHp;Qw9c>MxMdTo9iT*0K+{>7IMzgcpS^<;t$u|Yd^id4~LXv56y3&EwS9|8>cXBFHyW=?S0uGtpH`+_g^?!=yt@dK}GC_`c6%Ne8M9g!g3Nh1lrtK^I?#o)}f<askcEV-J$e&k3^^4&Fqes4)U&!&3uZm?0om%&Xup^tHF!;^lUH@yRLQLB7B;)KaQ{=1>%x7bh#I#2~a$@a{RN2L>{=AokQ_3g^wjU_edlbN=xT}!?=GGA5EtruYiO|02MLoDLmS1W&VJP=>Bj-27nGJ?+loPAB#(W6ZkgA<yqwJ`MEvR7TZ6Z(R=`(<pP$V-%+*qO$Eyzr=}1Ml7_*k+>b<6NF_1vq&6F`3#@ul-C5nYti%Lv<$c?$gQdTEA=EZ~p8lG?NIUKMmqzeeC@1@EsmNM9&$I6{l@LR+XDEIrsACvN8aJDRsPNLmL$5>SWY&JQpQn%Xb+yz4o|shouf)77fJC$DPsE5LpC6iexTOaf`2+b+=QQWUfkawtoxfgEKSicgfgTHgI8C^askTzR1UA$U)?CwS&iBs^A}S;F1)CDCXYnvHH4_pOKBKm{=dVFSW;c8{EU{Caj@|V7v&i|T3f~(UVMf{8Bzbh?r(96#F!NccLZtP8+IqT#-7Owuv7L{iCW;j3Uohr02ASDSOOZjXaQSw&^9j~)I!@fc+baZCmh}xY1{(pLmVgFJU8wxaoN?NwW-8!-usGEBUE>xvn7&;_3a$w<sr<oq?;5-$^$%)$=t>-d5e1ZOIC`UG2FOi@b$ch<(F@6|K5#sVz?6i9V;L7>0u9E|Pr<US=nXmyUzOwp0fnGQ{Rg&TjF1>PV4S>80QS_jI@>4->3=4~{DjJ)aOqDgu_z$`m^mh3zJ}~+K)XCixLvK(8G7oMC>&yKaA-|0a}D+rz^k}ql45FRS510V+-E0KL7ujBy(CnX42m4<CfP6J4a}<^lH!o<o+I|P?qw`Q&%-GeCQ?}wScHJ_g_FW5ZRv|w)O9OKj5aAZ>;3uWU$=a<k{X)FE8LBkRO(68mRwPS=awNYbDeK!ei5@)fdp6ZoyiECh3W^1A1<YE7lF1eRLTK#$8W}fh1{8Am$Bcdfq6Q|Zf2qY?Jkucw8R`EV7mxxTfik2%pX2bJSIS6aCgexxdD8yJu2DVHPTed)z;*@W-AV}4$ozIgIKMesk}1+OplWI$o9y+6Cv;Nb#4AJF=qO*TGjr)KxT)NFKRmK(0)#TOV$unVs-W<NxSK7$hB&I7bTLgrP2FLihHo?*aXRE6+9GH#WkFsRKNd5plUE#O40sxT4KL5OTf4rL%2TmFCyDEKBP8=qLhz4XB{T+NB_MllJ9Bj47m65H4B2V1V|o#r>JWyFz*H-V&6U%m9VVly&8`c3FAnd9`@>1P~+<)7xmMTfHEh?J5&#i7I-3~;3Uyf<@}_jmWv>=ljPUYpeQ<KT6W*CspqBc%IS?HXG!iX9M}6_+#u(uCm%t+Sin=^SX2mwoW=c;#!gN&oc2(Gyb8+-ybcQ1=BjsyG-&T=_*Fw<F*D(BWf)n{Pm=uGTA76MIDPCNN*0cob848;Vdo}A#G}z&1Msi`8)4ekH;&m6j6huL&yE9uwVNp*y`d$vf`<|sP$*l*byGEHjVN$D+EJ)=jDF)O&1AyVe0tMfV7i>ee7aVYbeu0A5bV7xWbIkxfw3O#MuT2u1^cBBzim=FmGMx1E+h=4iNz<I0ZiJ?Srhsz>HCm!PQ^7H#0c*TML;XFkP8Uouij2<R@U&2`kLT5op1Vokh426Ka_K}_nL_6Y4pqQQ-(F|xR5`53DoOF-%ZN2bpU_kbh&<7SvOI`su3gAB+uoel?fz6NJO`{6Upu=exq5GbT-bSAfS+OR)W;0kMe=lEY^y~aG)sbxO;{7B-qReOpbe<nZl_+4SeR&@QO9`jV*!@a@FvqX8KcZf^Nsim0F6|G*pq6zMzC;24)q};bA$LK8}{^lTC4g9`2ac|2i;I10RL|AgW&N51dpTKyunpvsmE*^u>PqO9-}KhUr@7dy`1rq__g>VEs8H2lm)A+PrskC+AHO_Md0|Aq#v<kF{AX2j|Oe{y|bTn5R~wcLZ95f8P-#(*5wDz{cmUX&1d1UK=RM)gV^RJje~f$Yb&0B(9AOAHs562M0qDZ9B(>J|dJJVd-iK(cDSb=_L$A<FPr@rc>Q#0d^EqqXz0xES;q>*WVMO8Hj;9tu7mXp-wIN2ECtUBE!IpyYT|?GS6&;N<}Le)Aw05tf7G)aIJxt+%6!MK+CuCic=71Lisp#832=jv;|a^UL;(E5TVc*GdAHYiQ+{D?@w%FScF(VbU^_hil(I&ED-8tsU4-GWf^hj1S4FArp2V4b_)D(5qS5S)c_xBBQ-sOn~k>sGzl!Mf-#&8biP3swT_}?&^?Oa23h@7J$5?EoK^<=?nzCD6U~wzj`^aB>7eJftAoykGFmY;J3Bky@`eE&vTKEQB#>OrzS&FQ-qDpSd)D`eB`L#5JX)L>2CykLcfc2{rKt3<PlCF#F=7n_1Oh7y5^L2V?D@a{tR-wB8N^Qy_SA*XT3*E-gGqqkEbJc>PaXECN!L7K1+nrMeX{gX*x!#RI#@-li`vCD6A+ZK)Bu-%qIzN#Rx#${_c=MF&H8=E4|D#6TO{%t01)IIM==An*Jpu)cKI}qO=Sd|IZaBq*KDk>1PXr?EQnH$gR$O$GaE#NU5Sg7-MVZ&tJrKV9vqUU+<Iu8PzU?d_6A6cEb(89!JiHjwfN<y9mwqUxD5>Y6o0Ub;3r6rr%#``<nhCxc_U(BcHivU?CLin8l9l{u$TEMfK2^<9C;ggl|6F6$QHjGL_weN3(^*N@$YEv8}{rPsZY!81el??B$SnPQUE=li-w&<vC($`&7u_!K@@Tx+)(N+_wS;3OhcU+W@!IJ?fUzdWzN$f3V)op5rdMMOcV8}gC=YNp${JHNBed`i4n>hP^Yj?8M(pLkpY)I`4r_+33uGpEn^-w+1mVfPs@?3LXcjl{$nfiR^+q!)lfG2qx+I(odB_Xe6@hdQDfY4Dyjlj)Wzgj^~h~-2`4&Q+Mu2eL`p4uCqpkdRkJD+wiBuh<20xLjT<7DasWW$+0#yhJ+LGXG<?f~c7*IyBob<wfD7!5G|M^Dk?TUN0|p;OU_O)t8s0S*A<}d}<wTJqa#%*YDq6uNa4G2s4DU4yq4R)*!oI2xDp>CSyA8?$JqZv~Jkzt@jRhyd2)!c{HW`4mEfOvoN+8k^4uyBPBp4Bz^vdEdjg%TkY>G+t{ZKcprx$;{Yiv))j%{2BI72Tm$V4%CKOP>_OFeirurRHI3}Xr_WK2M>D4S|`cQ@GHrG$!+Iud%+tl0M?o-07pLu&Cb_ZCWmK3SZwve<gfU`y3?@yU_4{z2wkXSM=D<(;X=va9q`G!>mB22#gtba~rXyl74tY}e{}+mrrW!v%^(ZbQ`l!#I3(Kl@mt__-&fu;qm(tWT?pK5qjg=;(bVIuyb82rM+xaQ1wGOIejlLL+MiARtDAlMsdE6oF2`@F}Sui13p76Q_pHYFIOZo;cGKz*#^+E9o^OmUcy2lA5T&_jy8H6MR&drutu#Nc(|F49sl=4TpJ?{oN$p<5|?Hu(;P_X@+Zb%8l(@eWl==;0$oZ0$poGX14xAY}#d<(POArl}38S$4i7~WLTS6JNzv_Pl!iJq!63ZVAtM)`0r_M4TP+`;32!~sSy?LhC=A4wvZ0xlIgyVonbZm!ulHZ>RJR+UY@f{(jJ;+7vKJ1dIKjlVu2ys8*OYh)Xz$V7S#lhg?)_M!S;fm%^c1$1X?VVj1aTE3`p*(NJb57?bp0EN3uIa#~o1ePRFnM!LT$%W%e}^qwK$IRrN!cM_Mms)QpLcBg%B>G)K0^Z@$JX4G-AF>8cO>uWZ%ik-Z)+JuRJ7u{l(p<n_R7!u2(dXR`Iw@AS|cyB<L60mK~?xO0<f(Hqcwkt(}N?7rn-p_AlbgS4z09}O&#OI9JxHtx4OZ3GP6lRK~K8@SXEzIj-@5gGWH_jacc*(fW@Ov5s};cIAy9+<vD?0^D;7+bK(>dbwDE$pPPaH<>b%P3nu;N&NzO1jUCFI?-x2f$20neg1@tKADv`ny1-eUJM_FA!NpaZ5l%RCc}J01gtMR!p9hheTkzwhdq#e^<Kig8=HjRDzRTTHs4kiOEIB9Izz*6)VnET<k=sEwB<7R2JZW0<TMeX5ZeKHO?{N25mWf1k|v;b?`(ZtL*Kc5=@DL8|E3&dsyKniLkFTV-fJlG66!*eYXjGQub>82dG?tlq_6IUj?>A5FXPK27}tv{ITofbrC1&L(uSrB$Egh5jI54Svtr~o0)P=Q^d@$=V0Wag{uuFN3t2|bv`OwQCtBkUJ^9#P@7m{Yt|eR%LhHv95$GoF9}~gTxKW0qvbd_Ut)!c$tqDc$oY9V22_Bnfcop*aNB=q6U~!21k@~e>@<yXC9xsKRmmig?ZHO)@rgWpI5HEVwrgO<(46%({f+FEsar5F0WN=0AW9ds%*2eb0)T5=4PhVE{m}4}bUwL1Xtaj2BX39XcbmjFderwf9;3)FIa@Q5Co^fEzh#G7?pebeXyw@C7nUT#io^8R=m`ZN8pKbt<lDRbAQ_E+MjSYpkRZh@h6X`CZ7v|9l%0Y9&Ef#wW=Vb%uKB0Pit46CPKPwfm@p>a#XyrO8Yv*GjD%mG)Sid~dG(PKFP;l5>z`r&Rb$UQ)TgQ8{<L%Y8@+(Z1z_x@Zb-m}5gBE2Ez^OGoV2seH72~#C~ThoP+f>YzyapKHp|c76go~ChFHGnJ0rtZNiX_BcW%`LYF@>W#y;@42f2ps5?}0N9&+hBGuQ<nxEOM^$U)!HsrTE%WxVV@?-PQhY~JyWPyimOl&eY5SQP^Z!UFd0f8Wh-dGz#HPxVHZzE=_!Y){rle6fUNB{!=;$H$qgc!a;}wCz2_zCwv%XQLoNLD;{-$<;c)5m?SNdJuh)wvpdER0CYm4L8Oof7y}HvWA5{8wR;R(Ewfd76Y;5t;+@GL(WNrc#oj~W5&#Zl5^>A%Ue+eQi!^_A*)4}C>JVjYva*G^n|g}SPxQlt@@vV=XV<%yw*bF$4vD;oJnM9t;}5KJ3$IkrX_dS=ZDNFDbB=hy7P=R<ZqDV(XIoYdQgP{&*tU@dRu4mkVyR^Z$>NWCzRGofsr8P!|cKZA-@OlKtKylL$<=^2lrdn7hB{KCPxS!?Fv;s222z^lXBht6*%WSF_T}0Sogj+B^U(UlSeCOSdTV4G2}}T36d$rIcDMAa){(x?hEmjVhG_WW;%5}0n?8-W&ZgaBD-}u?4Z=E)Smcd$14<qB!dQF0lDs@joxs(lG#P@%B^inceNk44uU2SL|29p$ru_bFGw6STyYWrND-i6LSe7?AXC#xJ|GipKo&YcGDn{-#HJjKX;YQ`apR&bdtX!l@qLcVdERq4$U}&XxWjYZ>4Vks;1ovXuB_Gei$H?vO=&SNMV{ISHbo!_tvlzCOgGiFSc0F=#ZZWk{e1{~ZEs}2L&X$4S1>e16<xYT0{~K%G16z0w>qC|iiI0nDimxJBJ_vkFaVxx7Nvp9OBZXI4-}hEc#iT1np0kteU1xr#nV8XR?bm%fr%86B1nWuAHq4}OL7cjL|P>drR$u;B^jQD%g%)bN@P7E%Pmw9ZppWJy%-vh81AqM2`F5WURXXAZ{cQmWPsY^8shDvUx<>e#pV~n^R41b(aGZ<n=#fe+g5or@V|ZyjE{*qv9Ew32VDD41xX|z2wKDr?5hfV*|6>)-r`jg9fr|H;GIh;mqMMgp3t8X03FY?_>OPHq?2)lEMF^@7H*D!n@OS$PfO0M@*VfBTj&c?!akF!MC0ZEN2xXr{sZtN6R&ajdOKbTkLn76*@(nWAKTFX%R{aKpQ&2zl~L4lC<}?}_Ui$i*Y6Q=YuwQ<Z)H%%2v4lJX&_UDKA7`JkV)q+tE~O-XL>o%+|eCc(K;L~g((1ZL|yeh2nYn!Mg#=0tEGLn1s%d;tQ$H?63>836F;}IBSPc#>*tC%FpEypO)7AoguB#Je4VYOqZs%LU2Js#04-z2cf4xUSMw?XktL<sN$C8>9@3hTZIrZ}^U8DT7kvf`u2$ZD2gTy-+rMXTQbO5-AebZ92+}+;{XrHHxA2<MOGZF(_^KgKC}zm^Ar$*zHP+!$9b156Jl&ARi~~gIyJV4Qx1fH!L!dI$x#;G7-r+Ya=xS|}p}Y~0%2^C4jtr?YL)5+kE_(h!iZqkNkKhU@uxYcRzjVEIIEAl^MZ8FEB58vf5k9nfRL`8pe3U@WcEjmXnz&h~K7!epAPip_>i;ItaQAkjK2cO@^knpijLgt=W?IC*sKmy^3M6se3Caa9Ka1>9F1vjHvcGrBe)wl}hZ0aYgu#g$6ZDah+r#&+>hN9)x{%|p|F<m=xlnL0L~`MB&-`3JBN81Qzs^#2EX(xzL$Zh(|HX?Y0pV%~7OWp^tYdxdO9$%?DP}BD`uucrwQsify>@xU25b4-$6*<7tggGzNF&hIlE;{?HYwqY@v=82E$xU21KU5|<uLdo)-^!tDFz|+TV2F}kP#<n!sFvG;W05yzO3r`^u)uUelZdQ@jLBY6U$gjf-&mlg8x3Jx|VTT^Ix-olIAVS7T20X_!<3ECgxB4VbY`IitKCNCPy>Dy!9RuCE><KSf2D#Cp(HDfe+YMUw5$DftJdIw)B@(p{a1HeaspS@jnlm&GneA%LE)ee4qN$HV}7U0@})0>9p+Z5TzZF>yU#Qy2V2SyQUuU0D#W8qP0Z1>K=%gK9LqG$!Q9y^!nH}kf+DpW179u$idA*zBMM;83*(Z%h87xlRUq97_n#U0{6smOPm7zb>B`D%u@J2n~AM9&(tcErdmQOPMMzBGckKB56ovablL#9N%m0RC*NeRR7MGLI4BJ(8NRxZup5RzF9bfA?h|yj!Co~q`T+Qv=2xHM;IJt2sL|#$*6Fpe!+9v8%vGcgMlB8InagnIjS!C5>G#Aqz^<M!jYsT+Pl3kyAKlVM2qYgR#A_+Oh0tLPLt(T}RqEfOB7{{Ey6L87P}J0<=PWW|4gUdI(Bxd!aY?9E<>JxT3aiCcch)S#CJ57DMvt?Zl*N%PU<WhzflT|9WgL#<Hj|{85tLZH!C}`b!O;*}TAHWG`?~>!a<M!-lEEJRU3>H-8RKXXX@vBWU4B`^-m1JaB)}I}n+s6?g(I)d8f5IaT=w*&Dp*=D31GFaI&opa;CCdes7k)f0#poW+Dw!_#OO_jz`dY*!L@eEv;kIuCU^X5x*&$zuHq@w3g|#m9)U?wW2U<6EQ@!#))p|-1uiKUP3IquGs?gQ<9>Zr<q02UjF@`rOND={tY|*s_>(AKt)T|&37VF8DOXH!MJ;eW&Q}DW=Cd4{y9h{qg1g)w2oB_3Id57D`BvnLj}UZ)z>L4<FmTuwX5g=&Isxy$->X+hqGARX^dBxV0HACfga`0K%E3mpz99RafaGzZ)jd^4zbX9{o)>t%LjAVxb-6`$-#g*GO@D2^;+MbgIC>5Hl0gq3U?>mUUcDv^=#6ky1QSSHt<^8~++N~E+N;q&+lwko&@X#+&q=ixTM&#y9o%WJ$he<$X&%$!+1qY>wO2TZUSwt5vDZ_Wj7fNLR}QSz?A>~ovqc)}GrkRs#e><>|GIm_EUOLXYlMUrSC1jjCsttyxn_we14QEDjGo*}ku>TWf`>ZBhA6U$E>|Fx%bEAC{~rysKC1jxi}@(nGQMo_>eka^p~*eeu@n-dP}DNEdXCCs%(;hM&j*Iea+HQEJb##A!v?St&sVqJ6sMgp8d8sO+U@a?5prffHW$f&Ts-Q6L!ifHLR<%_?Xsgb%KFH8&><#JSZC2LF>@&-jGuqbcg(3Y27SUSDU-3`joVTlun|?T1|F>Xt&SJX{w8dt_Ms`4J`gb^lOlfZ8ZwqyR`T8iL6PJXP7+VT3!HUSvZ@6?e%yhwB#MEd;p$>N(n?QfakCAIyFS658sm_m>p!0x?K{uetUdj}55k3vvt8zO2{_$#g55l7vPjIQ9+Fvqe%aE&pF)-T2IB(*1D<_izpoi)jGMy+s4Os-_*BiMrWv@IW3NjPCmG8JnY4_UN<eBVPz&9CAbOqw!pi~^TIH@=$4XO-W>Y{M&C>r%p8Ha2u(>y{117S<iQXBs27{mxegb-H3y1?FQ!q%FXD$WAnl-NbM>x={=)SG0H9U(&f`s;Kx~$;4|86^t*;1^2gtRZ(TWDH`g@n)!9RrfCg`nMdUZqQECWKz9aG&<cZWs?a__b0PY;Y#|Y?)7!Ani=*qNg}Qde;gg?IPu7Y>Lh<{2Ya<MWwwbvA19eLQ*5?!RrzDbKX+XjV4<c_4J0|SgM&i8v6(0gK+<qA6nt2A0aTEzV#!P#8Oz;kWiGGC2M_U_yfL><(5gf9Y8(%vfH@B5Hn~~pWP>b^2ChN@LJr4Edq8O9+DU1K+Lt5KD5Y=2FJLR&~dwe2ME|bACV)gj8MWp8Z-lfF|mD_p{t2EnyJ;X<5hoHX<pMH`4_upFv$Rx{(8u$qceEH0=`_WdIW}>vJvs5(!9(x%57hC$xnoY79<SWsaQ#00E!T*RcMAxz%SxrgpHkI3jqlo^1Dbz*q6yKKKjIlA?O7xsq6mFf>Z!~0albd8-Wx#)j#s3Fe#@VFYMQyp5n3u^HJh5IkV|ehjpodKh@j6OkhmEw>N3IUyG{m+quNK!StGm6(jBZYsWy}e@UkpBIZ+F{@X(;4bH@_=PMOPP(I;sbQf4K2`&{nLifmC!Dk%`1W(vJ*y3HyL!N_cUmY%9@V+ckEg{>L-0eS$3=_=<0s1u8;2`REo<|i`$zs$ofpH7aKHi{s0a)p_K;p!{pUbh9pJXYwpX+*sfU<ZIm4xqOw4kbClmZg?pW^~hNahWl(rt8kSi}Wvr3YH#HjUSu=3U5y)&Ji^U8h7AjK*zLH&bUFIY+sUOi(gZN>Q&ky<AWn$7pn5&KM0Iv;?Q#CxC+3DyW36dCWaIq$pjZvDGk1@{stWWOm4l6I~GpIciTXhtl=l;?rNoZoJF?ok=M5;pfyNH^{&OZs=1ZuoZdO%O`BAD}3e|m^R1j;HIMFWUpkF2oX6WT=2+NLCJBbP3X%>ffIafg{49f87rs)9XKwRxbRTe6I1(RQ-@jFWzK})a7+?MISR!6W{V%pmB!V+(JjocB*0pI0TPSrLeh#R1?pF?3(4}HaO3edAYQdaH3XGLEOeB&PKa{w2rk?MCeFd*>JU13+8bhp3U~0hEq72MHR;16pB1ymO8YyWH{}Qf{n;a&dgJ1mdL|Eb5~Cj##j-Z)W=V6Pk~%5n80WCbSc>koW)2eqeyJk?(85s3Nwbnji0lKw3Q#@{cb{xu?f69hXZ>w_C4*Xi?p1F0Vs+x%-(t&UVfNofAG5@^1Uw|*o*nbTC_?6}ikYpwc#4+~Cfl6phN$d3(CgmXI<eoj4XpN8b$cIR?9$@&pbGZwMAIg_*g`P}O7|(7304Z7z;mX*r}x|nh4<}~b<|_#c9LRc2r0>Cc_bHM`3IHG&6Ep>0Bh$rLbeE{O7?OlDN$l#sx+$+o-%*=Rd?^m*`wj@IBsDYPG=kG-BVnWWz7<&qV!-SXU|WS;}0em3-rTiA51ol8W!k+M6jHkKsP4pvnqAJCqV^>$``R8V^jI!ey;H5(JZw~I1Eg?`n(<52}}B12t#XO1jFZdAAo|v{#+8(G=djQpgxk@5?q^9|L}`79^Jg&`FDFW)j66NI=_qAP<qW4;1IEj<|bqo4}-R!UCW~tc*+#VV5kY(2yBw;Zu8jxd<bW#bRQv;RJcmD>eR0fw75qpk}pPf8<-;*W3L@!USORQR~|PK)lma9iro_J|K@Q&x{#|XMQ6<hBjfno09?<DLLI<Kj`HaD_EilQ%9yDnQQP0D87IPMac4V9(OpQ9gL{57tDi*5BGCSML`=U1ti3BxSOyuVpn&y%Odf++^*H4m^myO@m~w;gAMaIO+CwY}^BGotY~l(n0dkTi%b>E4k#0D|Am~gw9>Ve3;WqW7RbU92QsZ#Pv0CZSG07HS#*#<Xy|j|$PYauHRFh@}nQL>8K30+S(zRIT*ZelmoRj_qZsY%b99<x?bUJY54BN6K-^S+1V+`iYB_V?rX%!wvl3c)3(M&+lpBGT>%u3HXNyigcy4?L-wu^;dPF5-4i#76ohcYvV2@-@$i@z8Q&L+5(!y7R|T}Q0hq2EFNmBwFpXY!Jn11Rt&qtZ*xJ6t0O8dS%HlhZ#e#0kBVVbc-t(Mf3mMN(9;a;^3%ux|n_kC!W5D^TzKm)@8`G~RA6`M}>PGN`&CjL~eTy%c|>_R7_oXg~UpIvsF?vXuDX2vG-AjUgcY)uF~5v{2nurIz?WfWj5G6ouQZi9n1{q<cm^bhJ$blp^1<*a7HXQdm(77(~`Cf8?3+=ZWuEJ<;&EU6ElOX@(<SGBD2-STBb?mqL79{x16D%+3P7)Dp0wG!DJtIsRYG#%9?keQlMWgX7N78u{Rv<xwv0^f2s*>C?4igh1<;1segSQ2r0`m#qDmit`kn`~}n&%((jq4~D~bTa0spO0Ro&`P9V$Ie4;gj-pt%1G5kO<q?I-VFxjLDGKDTBv9rH^4?M^04g`0ESA?z`oh$+O!8ep_0EvFQ7%!hD%i8ho1R?Jd_RI8`Hs$o+etE#G77+8c;?r?Tw<sJ)Agd7V<CX-ukFYBUZ1WRUjDx;x$&x6)p{kvAp-=*hv3E3NlmJz*1m&thVSCv<=x85utkq@kE!I-41Q+5d^}OX+Ll}c_Q01~8{6GJ4d$499Vm8VrX#cfc0?;s;-_wxE-ad>i3l_SI_TGitP&9f$QrP+%^2o}{YyF?)v?kWT$qedy!!d8x})ERPI+pD&%eg*3o4DC;bDlWuYzIX=(|pRaZaSS%GlQkQ?klbo1S=m58O$m(#&Gfc_A82O4uL{#{q^ifTEr?>(-voc$2^3PGRa8C8JFK>C*Z3C-B!~58lyN8uqx!@{2gI6ACQBz|JHPuIB*46O=+%Io?Ow5fsepRzqi3jI@5gmHlIug5@sP9>LXltvb_06CPucH?r=A=3b}+-<mu}h~EPS?k+ow@XOC8AZsfUQ}t6IgOM8Md#aA(gL#nXJSX!oTJHC5y|&xwpF7E~86m7eF<vCL%IxL>i9p$@D?rOqi2y`KO)x7%p$0y7@+#Z)RDH^+HV#(w`rj=#9}u~B_HYS3Fm8Gn)|D+h*A&N+enkLhc2WxeN)vjLflh_F7Bds@nP=c?O{Y=3?)M$t15uub75T%T4%5OpV~glpNE(sGDH0Hgu|cBgPAEdwzPOPZ2&F_oqzV3#09<~uObq2ZzSmNy(~}BfR3gDicD6x7Q~&>l!q^RwpcO-F6A*|euLz<3Fv0RX*cL2#|C3-wkD4x}JH`?Ox!`W@a<JdJg*X%v@OvY2Hj~emH%NMi9)WqM3rD^iAeNS!OD5pJnerCbGfhI!p4O?&szdipsnUD)@|0k1kuY*{Cd3s6--4Zl%pxEbj)Q^+`5}liKZmV>v9Wvax8q#OBcO+2W~UG?{sCvqVsdAR1T50-3@GB79eM+)2$X!uWa(7QjjqYPb4DlZC#hKEUfJ?4E&g|{teR`Z_+EkkzONLxRlfY%Dg`J!=wbB-^a9^4wFNE!$}LwS>m;DaKbw?zhd)ZV+Dt@2<tR+Y<m?N{Eaew*?Z$FA*DB$Bwom5KMG-TNqC-JN+#)>9H}Rt9Z05%~6n)tvm?*Mx{zs3jC$1>FCW0)WaKMD+EqbdN8hz9LS_CTDQ{NMMHHUe*KRCTCtIru@1*X3Hwu@E8_b(nzgrI3}QAsa=fjD!DgnnsO%thl@4^&jC>p+o{-tN`DlT_g1*-xdtb-4~Sc#;TXl|$+TVxsrkvx>$OpN&#k?i#nKJ9GyPfot;&Fj8Cvcxam7pwr^gJYyd#sF5Ap7`KX$?&OwYG+7>sz&RhL2=hzb6cD8<nkfj&T4GEttrc-Q-OQrN6>i9nr~<?%kO#aSRfm0-7R?7P`|bR-cd0zD##Cg>zw>X4lfHYv9ZoX31V7-y{`Wi^ki~djNSY~i3Qt)fbT%aM`SdT_lC>W5OP%tgmf{nAl0n3pp$9ae=t|A)$s@TQL8}!G`p%NDti@h~2LVQxgXpqEB>YVN?soA~Uad<^A?a$U7S*t(n&LAV1@zUj!GDDRLDsEwo7{mdHSfaVv<m_Mh?Q6>z2U>DZRRi%ps!>XEDHO(RNM(DE>y~>UK5~^C1q+MRxLRkqnEspT;}ZKBk_SlV(||o)p_Pf=^QRgyZfF!_I6KWwwic_BRWE=)tKn%W&oMBWM~$`1HM%Tag&-1_E1^+Ve9Ac(u8BPhh#P^#pFv|JA+Ss6y7XDbBRnCw@8zrdxrYF6cz3_c3QLdPkx|$=R7J3i?=y7p!e~e>Y2+b2KyxE*JC-?m)a>fAg9}W4Lv5s!-oUPgVjm@rQ)lQl|9%-dUFbsuhWhUo#t}t@tRUMEoGF2DU7?j1^ikqPhi`Kuz^M7U#u-qYy`SCU36J8VelR7?%RFe1jwJhG*P!GOWZtEltDT*U!f{8<uLzGp|Q5DR;P{4i4#L~S6kI_qPTUBExklajB|KDnI=dUbFP;J%k7Xka}G#ZiYwoD4v`H;w?;&Qn64)z1<fUs_$&k{u0#W#;$#Wfzu@$8QlD9IZLDG>nN?c94b@nC63^Ijk_SXgzx@<>VYY#p3yCB8P=2$YV>NISp&3=8%47m?Ff>!UKv!)Eb;KarEf$s11!n3Bs%drcAFn5-XY;8*RI6(sz84ct7M!*TPlaC569fsq67S^*Pb`J*2}+Ye5w(|%x_t!sb_{f$XYlD%B}G@jeXUl`(C~3qrWr<#vE_EyA*GL@SkgI}lTAq3nULECsN3-v<uIsY*E(tAhVH(t`GGXmPcw**$GbaM=B|ucvn$~&@qNN??%)J2`{^;gRgth$kvDL*MaPLKDn_l4oqj<B)Rab6(9&2XC@ubxN@*NY2#?6$Cr<-C5Unwp-R(d{HV^!ej9_<RbYwt~8qA*Q3Z)fr|KM7q=%j&`fgSr~svI9{3WR;96yrHG@aRuf{)L=DSH=qruxON{^<s)bGVu%)8(H~pWm<qB(Mw1V8_jE^a9z$)3rWh2KScs)zUU-NQls_MU7QEmwMs`e>jYTPe{4<`1FtIk7A%h440<#WYKQ9V%uV#K$0EEA<ZKAIfw{#FMAyO&#6Zvbflx*7n-|AS(Q0<MD<tN+Al*v`*Wc#sK*}HI8A{?v9rs?_ot&q@RM2-I41b0<WY;9LU^&05#7T7kvE@P_J+&+={>B|;<nhj4`u#MgMG_-t35AgA=Kywn{wg}>Hr-PR>Z?dm#_k<;GW13vWS2Gy&age0fWS|zV5Nc?O=Nj9j0ZBcZy*9Xv=O_lG3!Fn^-1l>^YvE(ZIs!K%mv~irbdnFFvreCaMGFNH>VL5iOrwl%PtE-GXPu1(zMpT*pEl6h&WO>SH8j&#;P~5d4=n@1*AXfet>KdHd&M!s3=E?3UA|NxK;$Uw4UO6<}WPwT{2PKSds6@89q_X31$Ya#L1_%hY#F$<7maM%KLi>+s!2-Xg#lO@S`?qD_GJdSs842#1C*RG`_%NzD{s2L)s;pL5N@z=6NnyC=mttBm1snA79CNDTy!-89Xzd78qUq15)%MR2?clHI-=D(M0|<453&J!*I_4jK&h=$Psc)y`s3CFlpBvWM>D3X<T~kFtqv1rBJk6rGhhL3&%Bv7HAoCjr{e@FiY6|z~|7z7ISp50Tp%g0l?S$fX6ObXB|{5cG)|dw%K--(`ZbjA<m4irufjmj=_bBgTRgn{)|eF>)BR5l)*_hG^{^kuu#^dKL!1W_L-Zy6w^<Brb;C9*Lf%<&)K!mUGb(d5gQ7iyF$Plt^XVZFT%?mzqRjXqC)%YlrOuZZ>pR-8q*yw{FdhF_$C7|hg`5hQoR(HwIwXS$qJu43~)VaIWj=8V1rb4+>?}5_bk&(EAOIo9v0ft7R{7Z&44ht%BloaIz3*y5y2ABWFNy*d<vA(4gJ$08x_HDF(j?*bysNl(pG|~TNvB>Sv$_bf|2_0LI!9JUn2{O>?}<Hd0+Nl64!P04tD@#&AQz36~`GJcsJ7&Yr9C>AUr0J@b+&7B5Z2i5Xk?Byfd#cwmVQ6bBY7^tiP0PC0&!;5n%smk!yz!!J}<MhlWzKc(XHR5z}A6xQik^4;1SaNt%QrW{cM~5o=jt&zn_^4mFuA>?rX9{tu82Gr;CYtd=-Jy}s}-a_;s1?4SGQ>)zH0mF3wEQ}-i;u>zqwq`y=!Bk_+|{jk%%;X5Y*GIBK!i2)1G&_km>jW#ZMjU2P5X9MP*yWn}5C?lsLF)}R-31Ay~LMbY*0kGTF=X{BI3SuZ-R42tvB|ucYy<}sO>&|;samWpn7NSc%CH82<q7cGpG9$=cEU(JCp2h3rwRE!pF(BU5#Q`J=`RuD8hyyIZ>z57+9_vbsf^@I|kvo57Y}TM=mKZ4<(Igf(u3Bo{3Cby;pcy2vb*XXRg^lvdyLM)enN(otS;ElOi(V;!Q1B_J)<;#wAd|oE=G2o??WyIIC5{uq^zB1@b2P@HpT-)&?^18Nq`6j{DXH@)kc^=pmX-=MChICd;;34}cO?|SjHc`3L1x1}_LwxYI>01w(z3Hn8S66z5(45TRjskPtV+CEFqJZJws4N_vlTAOH6a}Yo^9hP#oA+=+T$FhQ$8{a2gkZ76?|5-0gX(hMurx^YAnlmdg32rDag(6e~f4g;**d7V)k!)<Cy*!8AMTGM4kA_4IY==Z+PJoevI0F2-OHlAdJ<=JT0?ICO4TUP_<x_qxH}~$V9h+R**+*jU!?Mvv?pO`296F&Co<>B}><vBc@=O!qN-5Q;3bA$!jUN%mms`!^Ic6_MDH6j=eT6GWL(;DCRP)dJ8C!KT)B=r`@7(fZC&J(t81drJN}Iw4Qmfl2(kpY)+9`mWqOCcd8@7va#*bcITvkmBPh%hm7^%f76Z3oO|-tJV*udny8~B*zB0gZ&LhuUKAVVa6J(HBAS_Rk+*Q(1^j5mp*E`|I)5PNK}_gIvT+Wb`wYrrLljgn5&wJZUCr=?i<W4upKwf*M@(`e!?5E^w>CQ55YlgCh@$*h<|tqbG6{eWYMu(lFhHP#wA`65N<gbQAqpf0bH<jDy>_L1=w=I8=)hTRx@6o@f)o}#TN$}>T0vGnMXLKOQe^~x(J=AadTq|UM9Qj3%eIoE#pT;459^le)vY>W)E_ScF5Sa)yg)T@I4bx5D!>6+;@fLG6PuQgKB(mN=yWBdo;UEv_L~u64nx~xb!=#bmkaJd3xB53Gn%5*P{sgiYouVhY&$FtKhMCv2^uMB@ZpgH&y`?H=Wx%-t<~GIGr*EFPs&4M*f+7HPttqewDJgq>a1$9qy1^JhgDF)g6i-Pq-kFF!3o(_mcsqOLR~Vkil?MiQED*l*01g>US0-|zo4*vWpe;2odfs_Ob<*xou?0Ox?vW_f|#}>T|VBBE+mm<Lo*l&ECXdkAT~_-N0WW5`wS*&71R+8;1rG9QRrqYFR}yY?hfw4Wy)mzB23e!wm-8<aGf-6?k(wC;8M)bWJ{<qXe1<1kB&x*(1Y&+W2l__sV^b8<j*LCfK~?{!GMmwhJHdGkXy>Jf+@X34MlFxu=Titf9$b^TsDrKzEM(H*8os&iif6qj>9ymWAQuvRH#ZZh@W<qtUSm0w}q!@Uo;&CMNRO^;ZIX3Na0|b^m8y03^1j<+-<#hAY`1^uCQ+EGt!EBrS?%zDmep=Fe4zQn<%N>_B0$=x}*&b$3!7dJm}J}EPO;XHXkW<&_ogh>&@I2X9-oFM32kfRHr|^at@Pf#UtsM>oWnBY8XY!lOncFC(OA8@|ecuWC+qv7(Kg(0|J_U2;9@t6g!UM92<Q-Wy}bsnEQnM7}f0*VdjKhFJPYsJ+BiMiA-R76dttylKZ((w<;alXkqCu!POZgOg5%$<Bm5vN<8P5N@59YJ9}_bYr?mZQm_cd?m3SE0VFrz#5KOocsx(24#qH~fAb)&KK>=xW$4023^wt=cH8&{MzXT?<;oM$J|3hipO)SZp!O!`-932sX42qtx0g!fl=pHC@0y(<W<Xe3v=*jBfJ#MAMtwD~oLz$FqSkF=`o5C2=H&1{62XRlN=%z`Y{I`yi3|h*X=-6|efPg&BicQVxSUF$GwL(gpMg&T4M<bd3jAE`f758iFF59(9yeemtT-KZ|H8`f3GJ8wz?pH~LOi)Ab`~=O(i|3%r&XAv-2OG3_1p}yhskLh76FlaTzwwAU4jtER5gGqCb9zx0?v;>add7JC~k@f><tX(HovxR)&c%gamaIaAF$*pgbc*b5;sgwk?ACnQ}n#03wP+PE|C+IX#n(Ad@PB6VQoA+g0%}R0meRczar{3^#aNh99d)_BH#Q4QD?(E9~t=744{HiXE=<A5B9O!KjVx4g~3wlMR<bA$D%rMkFTNDHTDp5c`9p2-1lkKN}^@sCmuSh*awyxY&?~R-F(y-XyRR_S0lI9znq-dd2&RW*8-*16#4+@Khws|@36yVDz|V<{G>X#%6It+Mo?Y3cJvXQD%2yO8>W|UjF1X8DRl*o_$yx96#6EbC$`;>U4569OAkcl$LG31^>`%IH>CK>Zs{Cf5NC&(;%|xZf-1Cg+o&@JuiRZ_g)bY}-y;|-yt4%z#~N1Kjnbx{=s9y|SdusWkl~ZvhWplwJ%q%S+_Wte7UfO!n0TVby}%pdF~LVlo4D7Wl?OGTNa%3^2J<x3)mc{R^$0|zoCnVF45Gj619r1Esl@4OoBSz>f?O5WCXCKi+_(~O!%U!}$|)F&4B>2B;%cOsBT5>N-fMT2GqtFr1j1nL=lXmQnNf1{PNgA9BOPIKghhOdGveHVCZ=BhWDDf6*XPP0QzO(Y-BmJoyp;fD1>{&kjIIA5WBHYQ9OA0{x?=(y3`&#_V!CY#ffqaZ_DpjvM8z;?MH*Qu$LY^}7%@CxF<%0Ih0GX**OWUYI$yiO6I=Asn~htv%HI?MgamAa0NRW>g1nH4$M@8y=6?Y&1W0Q1d*nhOa@HmXTLb1yMP`yV1d40tuU^D^cGBX@{CPx|(mkW!tj1pCz$Ym+P7CletJKi|-%YP`EeyPzfE}TTlsg0@@6L)LL6J@9en-yhB8762AEB=6z-~L{Wr^r<J)Ii^BUb|&Tx-6-K6ATU_aWT+_W~_a8XbFc+2KyZYAuZk(4el=1IvwpmSBp~xq;c=hD*ls?;CM$?&Uw)0)+DzR`B7iRgRc!^O0D(5fua22*ackrum_84xL=e<x+RKd?hs$0^(V5(bWXNqmyGq6S6}M(F!N6fDtPUAdX-;RkzE~(L&QD^(H6#1K5xe%Q(wu!vVJbVyE{-SZPfgE)|J&bn<Z#%^CDV-)HL?gf{+jER60pM}$6c4TfY$+YbJ2LI{HCCw`i>Py{pt&<{2d*0-BGybyWQDC!I6M@lky?;kF=!Qf?2yuw^wg|IuDp^&hrCe)}ig#r9)_bc$|1lllODPm1_>=$=D(xpz)egTv?#U^mF!IuiUthUk65~&l0>@~Vgxb8gkh+#S4(K%yDW|Y%4T&)w1)UbxbyUW9>Ls~~Ka(L|MKw(CR(vz~{w0ii>fOQ!zF#7kMx+aM4o~|vmafu^ilNr)@Q1)TANx&*m6roLqg<Jy9C_eVMgjZ3V{!2TCe{iT=@W;O+nzS19jpzh3f4*2l)x4^|-7WmwAlG8pRAXfWs&9M)U}3WS?F<f>yoCSONwV}gWDG%{iOFIxx}II~zLN^knASk%_rDSgkJ;cDN@>=SN8g}3x|)DdH?F%ezE{oMV3vr~6o4`Ptle)TaILWzUdEzs*b3hrGZ6%{h@h#q+hm+&jg3CIyYGl6x;p65w@Fsc7QAE}ga2yJcFF}oUblhO50uUbf)tuTxK&-WSs1x9B!~3@tPD0Cxd(<jm<8VhlNvR$K5b*0Due;*-e%6PcDBN;pDSvLWkkq03^BmN)dR&IoW90)-~SyJg4Amk#&$B^eA)15e`Iz!0~SUe@~dO_tIx6FtKLU7=qV@iO*1eOV>U$uxcc27ph@;r1zF5So{iRl_593c>vEQWaVYil2Zu9DOzyyK^mWIDhFyqoZC!JJGZS@pEg#vOTlRL9kZW0sIGJP&Kri^Xb#GbHyBs&*BcOB13ei55USop@tcZJfUWS0o8RMxqVC{Y@<@Fvx6AN+Lm0072(AnFg%aUv~(QD4XG3wRY`SPxjJQlojAktc(_Xuy<7&Il4j-1_*KPdcVn_HQ2z}&5*MBSm7hNXpYC4Nn2E@Wr<k|lrvG~3NVcMLqnpg$S`h&#U=h9qGmkQGdnlz_##l0_gEurK8GSB%%$$Hw>`GjQlf;iXaTpOFWncd<<04fUkQrETId<k&ViS&r#k>%AGSqUl<LiBmFDKCQP`(W$a1sY?`oZckBsTQ3$M&l$@!X*W;IjMhASvk|m{9&R&3mF%P6h#!5JGd=XP+R-#YG9L}*N+D=r)iMD-fsY3hE>R<l>wmd;Bj5FkR-)dd33g|d?_b2v^tIu6*%5QZrBuLR0e%JmW*^N&BLkA@oDjKk8_@hmiCCer;a&+dRwuq!PcC_{!((krPQ(rv9Jn}54)wpm+{p>9v$b1`o53s+OpjNU?raF`NIAiL2QR|xoIXrBztHB&-<r<fv~^!4ZlDOFdxQ7d4X6yu5&!KAcCV~JqC6hwgO&5dldQoEEfdHOPIQ2%`TrYDLmsLv!cL4kC~83sw#G4YbEYJgUIyQ?s;5X6qwYfFK`M3%8iZagG)7%a<TDfGKF0|rko17qsjJT%(~CmY{z{~kp_L%&IJ5(f<j%Ws#Gr%5>K+j$k-PA`(4;La*+_OOeo(T6|0J?w7i@`Er?D0)=f7`S$#syK*)k!DG8>U5>bO%=;H{gfHYNKo-3UoP^d7Qw!eTvo$XFLkO}E68bR&@i8GDr=a8J7BW(}@v38!$DTMYa@Gx}RG>-;2lZ&J{&uhS8;16J#CLWmBb2k0~!qS8b<p3Nlvhv$%U(ZR?*?}PYCWFv_;KszG%s{sX?Xdw^nev5Fx4Y|ve&{79#DNof2@PWvZt<lxCdG@AFy_bV`P96`ggryq__*K~m0TSwCY~q+^J4H?qZnwGrU1bA7f6VdSgC{|*@rc(B&0O-uSmS!_xy)yR0)D5u+7c<q?(InJ<Am+S@q;f|IN^i2mL_)2wc3+-bkWgHvB%;G&hLoE;>(VQY>PuJk=@=qt^!Q)HB%i|bvqr-yhrv<D-`7bD+uHUu{Or}rMFfA(vC)!<5L<iIc$C+&`ysVIPf)wXk$kWd7C#Ahi3{4gD1!`c}7}$Go4w!toCLGsGn}~LitA}9xmJ<!mBa~N+eaGLU^LgtcpSPjXIJh5I>8_q0EH;uS0YibwSl8{$_$iIlFe5lb!*gu6j?cXbGLhSK1;42X2IL^CEBT2iaOmXYhe%cSIETh;6db!;h?lNedq}At3qznl|dJHVUkFXm}I2BdgJ(Xqug=vOrqHO`ih5+VnHm&qr|r1^lb+cD!%zMdBfn!%#IH+l!{Eqh1+bE^AWby8u!y8lgT68limQK~+;MqKTJ{E7*0(`KPD1#)ZpWpfnHPGV;h}#5J#3VR#;*Zrt19UumCx2CgoY9MVck2c(=RRU#k&4BakKbm3XdcHB)a&YT#v1$-4;=yoAAr($PQMHs}gBRicxHKi1@(CNtwWN9e=2|)KG^-=Wc3YX4R`w<`e4<TV00e$v9I2%SeF))A|4t>oRvB-jYu<cOzir1L^I-vK6%r;^^d*QX1j0qEV#L)i`cCw+Ol61SA1L!!|3Fuo;$jsbC4WaLoAna}RMeJzfP~aD568_isf$TaV{25lk9F@WVokxZ@qz*!Y2tfLGf7)&~ArsoRX_Dc*ZOD~Hg&)O)PrI)sD#H`{h!kg}oO+!asuz?7=BX+6VB{UhNtha{E-I|{viithc@I7zv_~sCydt*WKtK}I;<ou!z<$KcfrcV<wMmSGsp@yo;bELeG@G99W(xPam7JubJ^c=Or-oJkb?0&NY#tl95gSdud+FYXNvfX6TY6J|Z0Oy&{+#p7B1$+F0>VjBy{#J<WCWbAz@qTfEL9ZE6t}N7v`)>Unb;cGgOG_C6Zse8G_)CGtb^O!QQ=ITQ!A|)DTk8yb#l20@5np7e*DiYx1b*HL*UC0pJj_L5UbAXF)m?Ji?O@=3%_Lo$|o~HTf^^F`lhA(8m@i#d#CUQVa-7r-H^jtrYM3?mnpwsMn=@)x<(0QKo<d507QOi9@1+9qzzdra+5oZ;e6E*@<Cg1$TladA&g2LYCY#mBk>6^9pnr*9#9GeO-d#y5$#@CBj*mMhJNhI<Iu|`ElrCwz+dXv`0WUz%+NPSb<(PCimg$4MzOt&loid0cKx8~26@=86tMpUk}IJlMyyndeQ8i8zMNG+UO4NO=?QwQz1bHslIBP2LJ${0rH0{F>lkk@YKMWd0w@OV15)woLM5j8=4`2wBsyE7!BB_qQ*n*2T@V9aB9m_rRy?umIvDJ(N`qdu*zNU~QF;<t)(A&IUMYlf2}U9bes`W`?n}98kqi++7v!KS3A$4kb^y&-0wJy_2L*j(^wdH}4@E!^5Kg312yec_V3+~$YoPDy0Yl4LOD5ct3q}yQ8?BH}r+Su=a7E0q;|GgtnOVDZoZ*vAdv$*i=4Q;TvWsDVgg{iRZD#ZnMgi(YPf18Fj9@B@7guAc;ZaG<&YWqqh1QA;?mb?9ukDF!k+p{niy5JChOuSFC@TqJ3L^h_NPBF6WPc%I%7Nx=60Cv<#}P9@l%i)mPzw(kdva8&m64Q7U26JOc|0a1(-@g&l!y{2=oCZtM}jQ`n<cL0W1Qo3wiRS%RK-b}a6ZCr7}7kX4e&$=8+?7k?sEf8l+5lv^@P_5&inzRd{mJFe5Aff9k>0Mtc{rD4lUe!Km_w=eV5qIsxN;uCq>0ImV5kuxf)64%B=9YX8(XD=st9a=5At&Dbds4#>b+E;(*R0lIG6mITF3xneV%VciljB`EDzjy($@`>OHN+Is)bv(^2UB{p#0S!0XieY&&jP43ri#G+gv#N{MipNv%S9W`=g+96@NT=c;{0jSYI)Qe94c<MwKYA+OEGEEi%6fm^mBPSKd6y}guPfdmu#M+&Ik{S8bB&A!OFgvF+daf@YmW4(j$&L%zgl~UOr$i)3*%*OjM#iPwbf!TjXEB<}cC}M^~5+73J3Ak>UK|FIjAoz?XqBcmV#(1=n`?nSO%c!`e$b0;pI|4bO3>JdSGem1(Ocis}z_mfGqz%&mS%?w^QDFEaj*T-YP}9yFiUgdGy|*@*Q6868)#riDyQ2z$(~*VJObdkQT<*%Lgij-#0MUQsUBw^?33<&RLSs}{Sz1#(O15?77qCqSL^rZP_IU6|fLs_=`DunJ{z{~<bXgj0Rx+`#yRS^Eb^X1kfGh;Gr%-K+wV&veFWY1=D9|G{pu;RStD!IaZZxY>v<@>^1qHd=$ZZ_oFZkZ-&a|2Yvj)NoDy@`(dbz?64Ur^`1U0Zjo}t8{Msyu5%l+eflirGEx=0%-If|-OC!1^1k?!_dHg(b{gao&3g998_;w;)Hg2*H%Klc}$&&vY2oG85j$yq(exksKJs1;QguA@-~*lJ*Hff|^W5Ns59LU)Z<BvZhbeDWmo3d#ERJoI=8ka{SS`RUg$H$9@oRpwEehUsNoC)~s?U=5gcus4M-FueSrh-f{TrR<g28%(Oq)un~ewan?ff5#9L<`7OWih|JX>~dt1W&*AnKoBcTYjMuOet`b5{}Vl8GJ*VCKToT$=scI#zRj4Hwj;Bp6}p-Eh}xs-$nc0v$-oHD$IwFw;nD=|+lfIgXlIyplCdf1-FeIqL<#`M7)?`F)COb(N)14QllQ9uk5-HF2QIbQauUi;>WxJoQ`&R;IpAXIgdnd#Z&5mvvx)%<LlXdp3n~X`Gsl7^Y&QhNBymXExLSw4z_3zVMJmzdwc?$Lsz+#Kpo^f#Qn7h5KBqogkHLb9OL}UfFQ|rG^eG<z{&KHAbD)gpZs*y0C3wX?NtL5^k#u2*;@GxwechKE{(0QRy=SN$OS$>{9gqf<{pYi9c-EYw$<Ic}SQ?WK=FtV1=G85-c;Bmk!B@Er(l4e#E+zfcz@}RP*ddq)R^J_rq~ZOsH=yly9;9$V*^7v7h&;H~NTqxJDQ)(`mF}0!zPFgv5Mp=pIr#D^P->9AGn9FrKaanZi19oZuLOh%+a>ZZm*?|XFz=5&Pk);f1=JV=|8V-G;K+~s7|2uCe|DX3_B{fw5dsxy?kj-qu(^YW%QNp;DiT^%woxWqj}u|Z6l+zsSH)B5q^FyhkD6p2f43k2;KHk)&VML#`%?vp^((zS{0vzRS_;6q#TF`(cF(miuPG?H?yoF9w2P(W>2KiH`J)G)bqq9X7qpi%Z4Ls#j^!$$I&vI<Q~zlCVF`N+4sb=*f7DuPWKnKNfbLF<-U2k_E$)laq+IoaxD7XNAnU5K#jzC1Z<;<cCOe8bkgrB!@f$5OpSvfsRk-kj;vbU)7nL`&1cEU0dLl4`z@jT9^PyQUK)fn5L@w&aiMLniur^4um}0x3Ls{X}xMPJ;&s=SY2YaTu>1%}W@}^owwg<}q(y@e-ErC@@RnxbsA^6n1#Jc?|KwHLK!+xT;uZcvFkCM7io>kFgq8*Jw42g-7CA`Q_*wGkzmanW&OrsWQd;Vvek>2_-xCCpU*EP6L1QJlQ=mGV6a#Yyo{Rtw#WOr9F6PwM)YOBZRx<kNA6@P-cXY#c=INk>zemY=?T}x6+e&s8*0}Kv1D8ik9fvlHQqipIlu-eYc)*<tHjn?v1=r{L{UlK(KwPeO;|CRf2p%-_FGJcCG)?zQ3E~yOhB$Jm`KZ*|pUvk`H0s8wT2Ofr)QHNVK5DFmBMHw=1&l4;yn2k-6`HML6!vp!cbV92>d=_NAvME^mu^iAH9;B(#ipjW;n*NV23zPslp1rqnh+r6*-kmEkDCaG{ti(p4MjSHUqh<~y088)b=LCdyOd(A~(J_N?woW(;pqRoD|4j;>&O+p)5&<X=TNRK^cYFI`Oqu<me&nyEXoC}my;WG8%jqK{J(OLi(8d&~4j5%L-0&4-hp#LxUK=f2y5QT$S&$Apduk>7O;};oN|Po?nLqO{?{5ZBV4gafI*TkKPF1*JmTJyf1o_^AGrV~tx7X#T=IFsl;~bH45tunDJK>sS7(z>2cB1&qEz1ylr&B<~c>>ugoi`;E5YGF*u1{Xast5T;I=_@Su7hXSs}D%OG6G6zA{WF0lGXGhLcxib5bkk5RTM;ItA~I>j8wLU`9bHT9Ja_ys0?YA*9TpcB}7CraT1~A&y^5~He__RF%Q3|fs(pM9S{ZD{mbkUx0VGd?rQuX6#yhIG~b_l3r9;t(8{|!mr=w!U`7vAWu6s~jeutm8TWBPt0u6B)hEFnxZ&T(Z6`?&#lH6aZGI>|l6-)qgp!vj(cg9S0bu=$OCjb5JA@0+3iQoRcsU!^wj)akk`-JXkZ`onx|<TEHPR(czel0L>LJiw2_fAm5g{W0(S>XY;HRt9OL4>2Km@0fsY$^ZMI#>6YV?{h6P@@1C;)|p3Y!fsDC57rIkiEd+@_B_HC}Y5U+T2#f3>)G1g6E~bZmy&{lFDBV<#ZL{0W@NbUVnkJ!!$XKu{JWKVdUz`S2`-O!fT?6^e^sKP2DXHiPwa$?roxY99bEIm~41;jfx49aqPOHpBo#V4RH-;aTxbQzXLDSAR$8GF)AbIT2nu_dj)44vYOMWxUL4Jw&bu<F2pOQEr|xzbBwz35xs=$1ppwL<j?1GfGhY1?^L0XU*@^9aTnt!imqQ@!DT>#+N*?k88&A@&YO?L{hlLy4yu3gv6>j@b=MHrM#%^m_(3MbNM1xKTLKrxq;3&%OnlJ3h<x*NG#KFhgwv8QINM7)Bk|7;ED2+w1-LT#=hIW(J3Z*oAS%n!8>TabI%?naAZF5H1(!JcQsdP`Rxq0f0X+Oh>}_yjyC0TPT1t=y5{#A<KGB>H5Vnc6Lxea!U$7_I&9PnxZ~Q3XFHk2-e#oQ48@%<Mev;zk&O6wlr<Dw{_y;2$)<j2k{v)HO)MO6Uc^9ww@eXne0(P*v<oz|ML2}!dxijUyKOT_z`{&9$*X->tdx8t5g_vOEuB@G27}qu&Q9OBf#Il4mUcTcXhAU`;`0T}{18R(8r7bmqH4WF8z-E&b2eFw*dPh&TcuY;cjTnCjZN4*4u-@H10?r4KVjKUqTo@7-48njK_)ze0f|Q9c`S<s1+@vWUAvYto&`i6a3GkCIk_M(@6uqg$Zbs?p1UV@+2c60#&Mu0?MOmpYK;Rq^7czNt)*e!%A5qMA@oLK7dlsJYWF}+OmdWBoON2*gwTas>ayhcH2{RtcXek2LQt8C*cD2SwLIHQ$33@BE<<a}x>@iAGiPCASe|lLiZ^>AhX-3L*&4GwnN!qlT%T4Z0dS8<%Ru7>k>#GcMzOv()7*Rn*0ArEA4MVKdD{DciL1A2Fj1Yf$IC~{yjK4XzQ7P(B?vrci<Or~eqHSHIRzTRZX39PfODpNNTHD;J+1gGe<J=wZe~9hmzS#o7>zWXPiyRbVt(J8AyOVBf&)V>c7KW^0HPs*Lfe*^NtV1+ahI$}a7n}dH|zL|Dk-at8yt<j7Atb-X;(<zlxO@w)IXC#kY9KV`%;!!i#h>u@XBsin8*3z71VF3somOLTK^r|?4)!^BsSA6CumNcQA|N1a0EXszy?<RbTRL!ZUab$gYP&dp`u4hgmF&0K4T5&_I5zsTRRY0$Tsn>GZcSTb-o*zhzxKxf5GM7w!#dn5Wp?b^!~fNnja_ZIToT8h@WpBrK=y6)fv>q+>Q<9??PX=$g4DDud(arY!y)8%3(Vx-%^GZ0!yH!Cpwo78<zrg-qtHCH)m8DFf+t7i~yb|_-X-Y`xGPCLZLka@v-i2_Jwl(Wn4yv!}_^@MTl5kL`quFcF@K4yOlws@kF-#zk97?RwV2PdUX&*j28CaqzbH{Wiq~eVd1in@@iupQjQ@{qFYK{Th><;b>2915cv7NR<z3LKer)L%AdpXRRdF)olU!QgRRQ+@h5$nk%Gc_2!DkDAUXs2Rt%PLgbX6;f`z*ggXg059^0l26IvW*?0uR^9r_k@dW<>&GK5q%)E$zTFf(Qn$tD;hVyR5k7;|G@$46!?y969Lz7dqxQS&+>nkF!klsf8k%-jV^T+SZ+QGiEVFBmMcpE$3rfJzp(u`06do6G9T7q#$u+1ifX7e$gt#-~`mk-e`B&WDq&ikDy6@KGZ8gRJDc%e?k#6WVSAfN8_oDq7t(EX604*2v8Khf)X%x^*G6et`L`W-9YwP<L^nj@P>S#+TVfG|%zIg!8Ro1g57H4&wMO?V@y9emBeOa-Oq|bAy2+^nOX!SY@PFcEja)K8y|DezqKFEXt(kDgUs%pS<51?xzlixY=(e4JyaUOA4Q#nV_6%0)$>2<9}xq!c1uC@y|MS0V$&*?iyVioR7d}y$-A$1S<F_Ek^K8hSUM@im&m+YQB~bvQt#K-ov*oFbk!YUs^yL@lP#SbR`%K8)FTfM)4WWg5>7F@sU!>BxOpnduQ9r<$mI@_|7oU$^yUwtOC-GKp*ZsXqXquqI2^3;Z2&YVw$fXGIr!K7yFo&li^d@&UUl|v>&BdGz)k>ghC$=w*m_)==|spPc<!6P_%(w)tu(U=A^3F<T0!2!RI1@#d3U9%-OkAm&@fcC&osCazO(DE-oaWiUvwq;-{zOvG;~&OGf>5Lq{aDpE;TySZC6Ad_gKntBS>AP772;1_$<0sW1VA>H=tjOd5#CLk*xko(dRdp<+$|;lWNS6(kgVHpW_Y;n>}eIrpNG6aqCVOy+dpn3KkV9VjD@Ns+t;Un1QG{M+InoKIRd18mDE5Mn|B-;wwCld$cZt3bzg0S|!z9-x5l&YYYq0Am6&@P|uDnA*PuECV#q-ZJpO3*Z1BP365qFoFy+t`)!m*G5be5e<IA6c2C#W}m37Fonq{vU7>D0}+6r$Q6P6rS?*RoW6-B=!ipdpaBx@Rs;~@E(ioLVSr&WabPJ*qUNr<&^k`_y9GeShK_}JUGdCSDw9X~-3nl(RU~ghkvK_(5+y`*F+v3s4SxawF>#bO$^J<kV$?Dz*Cos#VF}EhgYijz$J~<NU3(IP{yiN`kN|oo{XNT${b}tOy6(r^T5Hf*KpGc2g5RWs-0SV5$8Z1UeBmM^O6c6}`bF9Jy|a8xy38C<p56O@-u+zb$nP<nEw*#eH90-PkIw%lZ0Y1Xj{Ks0t@V89t{p$waXR-}bFMWQyBmZoxpj2O&o90+x7clIi#Pf0+TVNWk-I%_7u`8*Zugk^J;dPtG0Jb=Fv9q4UzG9vbA}Oe+*ssWVC0Cf8?wv)*gi`4vfag(^4a;LbT4vCxs;{7e(}Mmkz}iwh?b!WfWcq`nz7Jq2L4i`vVD^MsvxmR2Y%RIOiSCPPOnNw>zL0EEF(>-O_T9_>RZzk!QpVUs-}a4Nf$p%6I<LHjn!fV6e>b40CN-yairsQ*YC0aq(nB^i3brR3&Ftz1rZu#5u?`_^2jxYuJJqP@wJ2vV+0@M$lsvsZ|_A1n~V>?TSn;58$#Is93vw9N0;zL$Q@nwzxZ56_ShPP?*7~J_w4P(_Odx-_y1Zp_a3FYi|{2s=Nu(;P(p9+IhO6-gYB&!M(H{>Y@o|@*=&BO1<g*FgnO0E2?XjWmT{(rg$k@QGq4UO@yys*ii3!qs6afBBq(V}DKQD5`5`euC}WYthChe~;oiZGQv%P9raLqmpp5dtEFc@vVS^V0359sMY80-_H-Aqn*R%@PXm$i!JLHcq*V}8Cu02PrE$r7Yk4j~I1ucbD)%0hi(g~Rx4b1MwNrZ!JLc&6zV8TxDAgkcbeRF@^+^p|6cLx$YCP*+b+FgpGsHHq6Ci!G3Y?ExN&hFG1QVY(<?8cb1BLWK-m>-lhk~^h2=k5h<=Z;}ofihi6Lf@^Kp}6S&fx9ip!LiKk5ov-t-}peI^S>q^-Gye;Y9e8TBJR`Je$)6~syEjnHneh$0Yy2N*Q$k8Q%3*f&U1SBAsfruJhQpph*odI*DaTzds{Px*&<AQXNjheB?>_dkw~N~vHPh|cZqCn4uOr7K6h??TD~V<a}(8s1k_5?t3U$=brai4VKxv83kwND19a;Y(XWkbjUzW0S!R9+rW9sZDe40VkdS2VDN;7cS12!EgIPr~p)dqRI>lRa?ao2T%OE?6%e<RxXNl>e8^(nVP4Xr!qsZ(l?YB){yH?w|Oi&6DQEUe&veMPjYQm9>@toBLQOAa=n(8q<W<-REiIIg0k2%_liweE)&#E-dIr{Lps8EXviwud2i>kq#fPF|FnU7w)bRcmc;eY}rQB|qR*pY|y(xC$J+m18=M@=9_>a0>2wu`YFJ9=+xzc~kIhgtC-^N8qQnfRF`b<Z+f_Y6DFMzm7i*dUpmAdHb{<K61TXr-Oas%1Hw`S#LHP&Gf=CVgiu#4JnH$zW~k)!5w0;Of?bdL`ZFc|%F)WLRlcL;Ko&kg#B^?z(%d0x1QWw1FrvYh$bQt(n>Pkz-42rH@_-&W4qJCMMw+waYPIldz1#0`UMMVy<W6h&E>CGRZ8xK=Z+6TqY7xOa}}!`WS7-g&$f=wc0IX++%+s-_Xb8ZhGqGaWxw1Cth~DkjT715re#Tc!2mvRM*$i@GQ-bgcO?CVhg=0OFu@WL%1o}!jdeYSPM2#h%h_~U1o!#JfPKW7aA1mt7<W%p$bqXx;%1qU>95(4Q5VE1`h8e`P!&!(dWXrFfvouU6ZpUNuRU$wTL0PpBkXQRMD#UCHs2bJX+qe`E~61vG|N!hTHnq9AwIf-xN95;o6^4e(9#z&u%s!pE);dCWorX`ar4+V?U5fLk8pHu*LTtFjhOLY|18;^~IEcc=Y$;0>X$PBZ7kBu?o@zL@P(|=Xjr@@1rxTU;3IAE9V!M&0P;HlNe5DYx19STq@tMJ!9uwRMfZi;|gcceHkuv-}){}@0x$RAfClwZk==-4hHkw-mv4p=~)a1#<}GQ6ZO}A;{0(=jAt?qUF`PK+s4<H8$G_0u$SHJ?Q0_$+ODi}TjlpNCc)KcWNVyT=xez`v3+U{Ngw9V<~baP=>Mfz`fWnAR+lmZqrQG&!L^3yIAQ1yV(s|Cg<@b}U`$!n`V-eR`T2a9A=Z58=1g>GbU*r2bE&l23i2L?DTjA*OwROtA7U1yN;x<a2FA-Y=aTu%<d;j-=w@gqj=eFAxbqMXLZVsZzc7-I@>O#_rAkM|TPJ@489GW)T2WX89#l7|-Q{kz%u938Dz$4v4<Uz8XjPZDW65Or?{u(M2idSVqSwYlhBwRsVgZ;cVVaYqeHGxr%}Fh&+G<6yPQPql+?%Gw;PJA2?51aWmWok^E){?TFc85oj>$l`=3%Gn%Y*4(#Vkc(W(Nb?$$(J{gk}8p0)$V-<I)(bOIwKU<#L52iKn)5BaBh*x9B#$i8--JC1~tYPIWR+yVOU2m_r~_nl6|wz%I;dUUpvK;lY`s)u=8QdBnPb%80#`)NKXBlbAGtKvs2ALHK2JP~uI+uAANfVQe9<-tE#Dt8B6tt1da{6>%+9b5|`;4Oo%@F((+c$$0Go2Fqd?i03Bbb+k?Ea&c4`mcUez>S~DSBC+m3tfOI$rUvy~ur;!2=}@r2diJEDmMBzclVox|XvtJz!ULxuBf%!n%12M)Lm6&zD$O-aOi*FzM0w5q;kidC6h<J?IavA;^Kdv7#_>#$&Shhym1RyzqpCI=3S&BmC^$BpYjQpnAMx$T=&FOYnb)<VX(~ps6%>SJ6Ig~}7tY4qfB>6T8X@L3QfJJ*b`$gQz#`2GQkg(e6bCC=E|<VmDldmhLh5gA?%qwnM3|AXTbzrlY8~;Qf8=8Ko@;<8bQ&31>Vfq2KmtjhzN?lWLbj*)mdp249?#4FR&Mbz)YlRs%t8k&63WmR^sHl#eL3VmHdehz%#a7a%J#B!H^hzgNB6#AEqnh0anXt(Agh`ktML(vt|JbSu<#6RJEp>DU^He3vwCf15_**&?otn8`?Fe;WAUTpnB<j4yP@A{sdPv=vItFsQhu)e;IXYiGP`d_=q>)k*G;lclS3`-BM?6*N#3?NFCF8sYgg4d%$~a4umJ!S8%7=*T9%Q2e$v{XGeg}?8jh@iG&6qCh?Y}*UR7>Q8)FQvWvB#sYNZhX0001kKmZsVBpV6D(P%IhW^p7a9~2_Uk;x4O3gd;SFoabQ%y5hY(jejh5D;LXNdRWF&^2LRNpVtLk5EVtASxO{JjAy(ayo3N*p9C-ygNS8?(pN$7uVDZX;SiQoDD#WSbM4=-xRRxPD`w4zE^arUq2t8#hSngR%f$3%da;8kiK>qz;&X&ODdvD9;Z+{<bjBnL&Qs^tPYP6N~FTK+w8J+I&163vjV>tES5nafs>|GL<PM;9@N25v49A&);35LU!@~1z*0xm6{zu6bz$a$Wtsa22Qfi*!ciR%xJ9FV3e4D;4y**$Cy+bBZ7_0=-%H+eEW;sK=$@I3baZj)MKHU?g}--qM$@w>0)Z~?3ov3tG%~Jl610(%0k`%Z2y1J`ojjmfyh3~`;&nbR=(ip%AhP3!pGrX{s$y=pXniRVYkartaCwAghIyfc`7c*hHl^e}mw?6_`pS(B%6ElfN|V2V^b)(qR+)--4+4xgGh)<uB&%}#^y{(DZrcKLjt@qh`%phmlrz<TE{GFG546Re&gK+g>nKS<1z=lmMMv1csIZlGX%tMa{%Z!&LOSt!U<gX}13Uyu0gl_{Mk{d0g;t}BrwIg{E{Jq*IwIbwV02NsC%dzU2!xZ(x4LVDAKn0<0>o|$2ypoq%SrBj1krmR&)y2JnEg2#AP@;S{2f$R9NoT1ycyZ9OG>KYi$Dw!l%Q5~4mEULWoqV;wfkOC;-!waBGsi6<XH&7mqXqXR=vwcHY*TXZ#w;PJ%P<0ywzsx0zQOwiii8=A2(HR>!jND3B3e7e+raDVc-{vBj!B=aZ));Ybb9W=t0S1tH{eBl!Kmx59mF86W09JUsn5vO#E<+6`hkkAgP@`uwNjmbc?wW!FF2nDUaz9-O<I(RF0M@;&w@6W|oEC8NBqfmevUX42L;dDVc6p0kZpxc~3IyvlBSD3YdXF;GVSl?omYWx`uY6BLj=YTV8@0^-fu2SFU3=y6RimQnqG7+_9B5q4nM?OmqIzgge%E6TZ2>2%F|zj=*mDTm{|<PZWB-QY^)h1kq8zUw?NP_~-MR28EFGI_Lf8Ns3qq;#n%!c*{Wwi?Bi|f;N>0*g#DRj#SIPR4F?rAf?}h9${jmt&<lp%0hu|6Z?-2>AQo~&MEjJbUqj4uSO`p3^ELHbn;RgqEz`A9w^IrfDtdcEZ<yM8~0-DTE4(|?P7xF3`y`M?qk+npWdqJ-nj=l;VXg@(*<sy>Y5azTCUX$(u443eUrPBNPo~)j64G%IRYcljD-^n-0J9d3>y8(Xsfh}<7tMVFB<vbOH8z|XK+ObIch$HE)1S60IH`nk(qXB%u3ze&pwKvF3Iazn3YwHG6NIIEnyy`W+i5Z#{ZBIcEQTX{8b`9FnGbmdJ2B-%><L;QC2#!iY<^L@h?<mTBG;w<ZcdedYV#T5noM+MW$AM>f;EV>sOmIZSHV9Tg8fvYm)N<{@gtze%6~duPdr^B@ocD!5`h3GR>wp^)LAh1r3nP<TI*rlBlt0>V&kiuc&8NXk$fy6qzx$Idzdk`4{k}3R3U>YbbAmP4<wYDYWY<+7-+bojLL)vIwY1t41HK-h#5;<!!mTX~Yug2xt%eU-<#)Q7LWg3c&`ua<n*TSaY#y$<h4@@vm#q>%r~M4`t~IJ3pf`P@V^}!kDh>QGk-ins(u_dKc6@1`niwnQ&n#Q0gBG0l$#3yYxO%RtZ)_of9aJU?<g>bE%h4<p|Yv{W{CjTPp9%fk3p5D21a0RsB`;Rv~&SC7hVGfIB}7RP0=z*E38BK*4X2qSja{Sko;v`gg&|8eY8T+D*0RH<1F)R`~pSj@4(~1`KZCIghxhcGimB24*A=0XuqK7tW*RmD}Ck0vE!5jRU|+uug?&><ze&X{mu!QdrN)IkCaaZuIT^F&pbxYFggn;<vW--hz4toWI;!oNb%>vbZdfZlSa;5vR4VhZdS|BP^03z&LW}VH*$CDv0+3VV&8dYIm&}!l1?&I`@^2+HT6X$94v+boKRTq?2k5h=sE>D#ElCZNrJq(1yqrM<(2<pqcI4^KhczC!MBFy>$mkX_2Z{3O$Als$zzR9lRivZD2cY#6lY8#2GIm$PG+z<MMLEBvB0j=d!R|&0ZRe_3r}0Qz~D>De%OnJARs4S?8U@NYAY_^+N!!7#6g!N;I<bTlea6wC#$nL_*bo1yz(9<XqMczB5Y{YyMM=BK^(q>wK9E%9|h*019ov^A~dsxjYA?&Bb>{bQ^=sC7`m_1WG33=6l&)@A{B(HVJy0wT&ieXDUF{*&WOF@TJ7W1?M`dfHjOL(sHN)bYSf=+f~bl=OSJV1AhkO6|aNLt`2+z&#wgP<K>}-k<N{qAj)efR-lj=YXhC6*gzNMhzlvJi<i3p;$@(t{Xa~>E(J#9=R`4ZqusaeXUDfGLkSowG=Ci?P*(-7C|;3WdF}{NXljg7x!Bj!d3=<ZaaUINsiPU02Ha5f#E#V~6<sJIo!3X@R6xb}M}f2U+@V}`G{MSc)^Lp1CYI5};DcyLKsE4_^3Yjy2QaBQX7&{-(FsiTBWV@k=cyDieX24h7cT|RV}<{Rmth!cb+BUDb)i;ySGk3c@ibm2pRv#*m#tiJ>gLmzVgzM;S>KkY6iuy^{bkUdID{!L1C;K0D_LaB#LTCeaGAWyk+CJ=d~{f6z=h=gg(d5H5+-Z(x;n>$1|!w;e~G5SR9o$fN*)+P!Uz=2yupfBucZhr`1#oO1wVfbI%k?Pl4~0=&m7mMB9;X~VI4)J<V@4>&?zyod6(>;|Au?tl~ol;Y{o7rW--kn5|~rTpq#3Q%u(7Y0!ce%yExzvQPWurWiy=AwY!+rA^>P1?TzxdSWG6TcB5x)>=xcrM+l>z=LiG!=0VEp9OdEbAp-nTa*S!RdN(3oc|r0ejh?~^fSsWc2Ih*?r}+xWZW2C*Y@}>$$$nOdpLc;QQr#tsuz+nGR^A^QOhD-$-R}N_H!>~bIIzyiC(VV-IGN-U4x>0^0oR7Y3;vWhgf!quKspY3wjpunlL&g~mFDxe62^0_#-~A^W1L$sNs;_>?DJwA!NOH4gsV5Vx~rg#O_hPnT1dV4M%3~j6PJ(KB)Jb<%9C;e?gMY=rqn6V7w*!UP)ppc74&g?74)4GSc+vf1Tx#_h!U_0o%RuVYCS?}`P;q`+N`u1dhWQ;MjK)+u!eHzsPK8I8@-uCXDGsF_>Fz&WNkX0nd}>Xo4L9>$m;LjX4}2Yb8kPuhW&Dx_MzA)JrJ(e3^zgt%(RbA5)Gwet}^YjIG(DxX`kamIzoxTH3t3%yxS@O`gCJfqh)jbdI?e^RErChsq{!OXC(>xSpj0w1je}rC`noxMUJ8zA34~p(4;DdJ;Y+tx|sOpR#)XPqo}jHCi*umgnDK>zx#`L4l||&8UP@N5haYGpNh$Bp~XtOYef`UQNQKQxZta5XU{mCl-9wEFro!_n5Eud1zRQ<*Pxr1-~rthu`-t!sQ+G}5bz^NAP`VQzVQK)C|#b`+1WJoR7s=}t&u36vhhtDE5Y)jRCfJ=OZNAYq3W{1WxND)H_2g8`vJ{ycvyfg5HS3RxQ@PE8$eL7M?ny+sQz0Qh3c#|H5;MDk+L<Jn!*En&Ibm0uPY~qM9Nm460TviH;W$iT`q-I<BYN0Tn|4m@pdMcMyhJ^cIK^RfDaN*hstNR?R3My0+HR31%MIR%xo*kxgFi8Wd#9nM$tdR#R`JGjEaFnQp%oY2{53i@l+wXex`<DWyasnVlTEtg%Wh6k^fTChP(WJEOT!LAMC=zcblT`Zj`kLj<4YiPr$s8Z)t61?m9#Zmb3*j3M6J_A0b_Pjb*U8J4W_zUmmcb7$=9;CHeqqQaTBvt$B6Qcln+6)zLx}oSlY8JHh(CAb1JwG}@{L;%CC~n>4P&y=$24J6r23`?Y1EP9#xSf+^f4G-0+%+4igAIk&@l#%V`-ELcc#DjD{8_7-)PCO(kmM&V#`6B8b*0+BoyhMrK)@9|M@{Xpb<OIv1nm!rB*W~rNdWqAI+$hgb$V}34N3w(1a*<Tw-G<t$fHiYZ>91Wp8WvGZ&_HdRLFBo*-@^+`3UW7R7EZo*!NI!~r@)}We%QKT3J$`o|buyD#6Tkm&d8Giyb<;C1+mle#vOx!xuv+@BRQ*fkQCklRc8G?-8ZoPAH}2N<Dc4_Y)e4?KdF4VgR7%u{+egGHNU!_gXza`|)hB}z=FMlqOQfRFu+DHCO%UGY_R+c>6tiNlu2He`VN3zmIj?lt3kn;(0v)*26;QCi1fcbaudE7bgEO^u)mM}qrIpnIRjA@kSK`BvM@OmH>-d&my&bio=iJ%|mu5B+DnnCP^f7(U4CXuui0hdwz?LoPm(vG<)}VOMjN=jMyf3#8C0w|Bx76WBQvv{l{Wh_{M_!ZKF)h)8pXIDd;d0i8c7@dy;xZW@!le@l`@e1~Tw)iN;bE%T>85R0{b@zP6i}s6his%c7DE_tERy5UPGD2=!_jJ~j5cb9Pek(iX|RA$Hw7%KLp)r!<wFYf4r)hqr~90otr$!Q9ILyOMNz2y-%T6vJg(z`Gt@Z8R{BC`F3wjMVP-zzB%hhIZW#2`2sYY0jTkVC-v5?(<Cg{~+>Bvf8y*CbMg0P%U|6aOwv7JmG+fix>;$`xpi^usbNztNeSO*Y^lWV_SF{GFpVBb$o36kvD7t5d;4_Zz+E^Bz8$sQ~0mh7o@Uko>^F;8lC+Vcg&qDCQKFJOp6Pco7w*je^5ft$JBt(3bFheco>8T-JrQbZSqvcl@ZU^uB>6&rqdChysy<is@a+2d#SeAzDQkJFPqBNqx{#k`Yqt39ht_xbAOVK)gkJhIo!}ZZbjKc{)Vl+&EpDZolw`uzy5-YXE#8Yww8U(%KuAW-=7|+$+2T~XzLgmx8EAO6VniRmin1+v`!Pc7F1=Kq~1xly~OO}I{K>BJ-R|YvKR|5lVOrI7q-@xxMtyofP10b2>Y<Ur=HlJI^aguoqn!8q@V30G}(aj!ndI!Rt&2XP<5Un4&^`lF()tl=^Vwzxws6-EL^~-xOV0*7LXWxxGacy}`;4S6ikyePV*?fF{B$nB3K_TURoAH@($m2OZPO|y{M~+14-@<x=Jq3JdK<F{$^>c(l_IFA6B$6o*)w96HV&eY;FQ&|`mJJBF4@l`3e*huKG1V*dKEZ`q!lAtLuS);kq;SC-)s+$0)g1#ADj^VmS94(OGX2=<=EBj2z2itjhptU7vV@xH$nx5cnu2n+N(gxB&hyLb0GP){>iTIE>QZro=sM==GOyvUll%VNViBrbuC~E4^!ZRNoTfh>6fTbyBGC7L^kiZ*JEDMNoQOF>-7ykfdC1=M+`#SKq86$gokr<0A|uDSa%K~gJTz%4CKeH#V`xHbw+JG%3HhG@4ix4mTw@a@;(J5QcNNVYV8k4ql2xV0I7M3J#j(QeF}rHMBrXfWDDxbe(aBxS){_%i!$o*wr!wdW{7tPWI&@d7QF9wdyc#~Kv{M(^ym%wD9j+e)=1R*wnHaxby5zOHy=<}@`-Lu6du!c_I1{&rgqY4TIx+jztm%`gZ0tSgwNAVn<v9u0h*VlV?J|@J18glJUkd5rudFD`c9cjXrgLbGG?&^bYO;%KbsOkaR+xu=4ht^Qf6>}SQt?32-&19*jE^wKK0+RNkLG^~Kr+w)1SsOoL0hvTH~n^5IV>%~5cJw~?Anz{#(&F}{i6qi^Ipsb<io{uCYFDR3;HoI2)ypP16cw+hHv!Dul_{54wn4lAN-Y|SW8Uk@U7G*Cu{15oLKgK_}{n7qEu}PlI(Ym{MayOUcPYD*q!^X8&k-wB3Ts#*t`tO*lF63AFPe@kdbD?t9@L1%-RWZG*$(&-Et$+?~G64ep?a4efWWB>g!pTcL#m%AOztNG<zXPUwQn3?@$Z$P9wEzF%XGscdvj`9S_q#1~l?jNTsv9*%ybrRM06Z_D+#+xWLP!f3v-hF`<WvLD?|3>RSx}zr~-)*9Uw7XG?NF?fJcxC7zP7kuTKa3ZU0lh5)gh!l4~iiPSLG?lyb~-!svSDhAca)x+WgX238$Z|u*@dXT!ZnW<1c^B9DnL?LbACY)81o(Y&)13EuSU63$rMo5<!Dm*B~uMMS-Tlr)_Q(_ohfx{=^m(Q{7R2T7-=*%IwtuQ#+L$n4TBaItgy_>t)r%0<kVBB%&roYq|UINomXiUrO$E_;7SbG>qoeJ<$4{06m5V%Bf-<sSC-));tIs9>(CmQy)a%0e(69dE)&#{GWb0OMw={VUkW*Ja4u<z_Y?2S@x6Sp2EcdeRw3$Z#Wad{-m`I4C_(ct6E62`rEAPeG}aivt)+br{^9$}@Rzn`pAyvd2@#Pup+PL%+$fK{<oj#n+VsB9ZN$@k>u9la!Cc>D<dd16Bu%AmV3dlowCtr^Sh|5bsa@&Hg&MDI@@mUrH<GjL!W<3DSa=AFoq`f$RlZ$ZR274KJ?G~R%3gR9^WWgCbDXU_QQPB)hRgxv6454J>_y==xJ?~?(|_ty&Vt1PkQ7Z9lXpf~vi0QRj7vT2f&$pQCh#B21VQg(H~OKHl5KWS?h2l<C8OOH(B=l7av8~5)o@^*W97KP=nB9(HZxiY{|C|0tla!)i3i*l<B<xH#xEUwEuA+RX*e*IQ&j-aM!N-7eKqWP<?>jOL}BKJY6|NDY$7@=4R%1wcDPA)IyERT8Xo->JT>%Z6Zn5;L<s{><B6^>3mF90s!fDytmc*jSh@s&!D=n`T~hQm$|#r<=A&$F^G#^pkt^YU&h@80GB%|eQIZ^Vxxk0RAKuyFi9*%WP$EY<pCMA5qGJoY|{IN2EGnD+67*x98q)eFiHXtguO=e-b#m1RzJNWC^VhtvR=geV$j)BVq&EyVKcqtFFF%wY|s*2z$W-ox`E$V3cQaN!_Pz2)JluxTR+m84Mlx^W;vb&p6ag?s_2Sh$vlQ@o%Q6#fZ?bnY?uUA~`Zwd(`R-a0ezyF3x^Ec(E{BeTuwIY+vm1O%tVv>u>9MxyE02<I#W2*@LC3<1@q57W)cYUoKvkF8QLbY&}})T94-k+7FC<105}5Z11P*m*Q9Cc6gYfv*roUMa`$>PbJQ*#+ck<?blKCz&JBUCBFLK{@utQ{$EC4;7obN~x)9bt@b3gnAf|{*dy;#OFd)Xgb_+YKaY~k2ibs;5@xVR{qWk@InI4wNAi+hX&;<eoR<&@+8LUAELY}#}IUaEY_7=woH$e+epmArJ_RG`25vrDIh%vy_B6KkLG~Wre(ZnnSc*^O%~o6ld}(;n!*gr6f=MstVdlnl9sc|4Qlf(mRRHf!*G{9$%}b2=!A@t&;yCai5m?(nd~V?YBdl{#bqLXy}4wx4Ek7rLm?{j`;Y@05ae-3mS}`GhKQ6x^zWmpiJ4UaRfO$Ww>V<Ok*2qs^H9QY=EgrtqfM*C9@UnhYhsB;iVKbk-Ws6yPb~ijE%cO$v_=<kMH!!q6qDC&%^O#}o5*ygt6?uDN2EMdYB#8=+D|eaV%f4z4S#}yycc!~F=&ngR3OKnZqt)!7@0(ga~lL$A&gg#4JkW~B6vy{z1_ZUVPBErNFYI@o0S10Bl-pl98oT!wFA<Mx`MwZIK4?pueB13NYwKdTvv;-MaGwSmvF{iDffYU`=|}mxIaMg<7-tkwb`_*3@oq-te8!(t9ZS|(aIvpG%v`r3KzZk!u!;WKbrf<fcKixXoA*H(c!$RPn#!K3xKVp<jU}OVe&{unjW7k{~Om?WO!`;=ml*f2Bkfr{PsQ;+kL@}CJ|Ws<Nnc${*gH^^0@GN?z<yz@A~St6;DMoLXCMIuO!d-Cvo4&fQ86KXY$G;*-!%<iw^$M)&8wHUy`eIab~j%oIx6wlsRvHl5^ahK;XNtP6N}+%{i|E*{pd0NN4ukn@dd8-;zV;S__I16sBMQ|DkbmW+YS3y`F65;Ip+DaY1s2TUBpveBhR1-ot1|eN>Ep=kog=v%;Y-X(#V&Vw?mJ4H$qsKKETYY|WV}vnz>9Ll;9T!iLkULvtN%Px9Sb@og=evFwP5$&tA%wn~L=5%%vJv39Q<O&+^l@K`MvdolkL^JqQd?BP5pM#_$=m(v@DZ7TS~l1?2jVr7X5mYWC(p#=Ccl3h=-8ISbqU#1O8^+n(ooU+j1QUQVhS4h!M&Jjiqgx-f6-&&_T2EL4Xmy-ww%q0S4X|Yw!F$BJo<r8*`kbl53cKEB^3I9l9iogI3V@el3Srgv3!_<OX(Uqa3OADzRHi&!mtMR_fZzRnYdQ@sZDgq>bs>zs{owYwM2~i-sDXVCqWN$jV88IG>F$;E$*k`)SPt;&IJPV%(Dul#y4$!TrABSm_AuIudlz})S$(tV>CXTkT+ky*|hsfbeZNCaQQsQ_gH({muuf=gS<#GuR?;mugT!MI{;!s0vjgSG_bUreZP{9@Fo9SvpPA)b2&?L_O6IeM$cugTXa_XwO7TNS8hMA#;odmMMryX?D1(c97`>+ShVXdx3d0IWTH^L5p%JN3d&dN^H$<)ZFK80KY!fA@|t(1ptzQbWG04@$gkLT~L=A*^P0b)VB83z$PxiNU97a&v8mDnCS;eYPEP_Rgtw9BoaS!gW1XJZnd+d%9}`z`9Fj;*O4O%cq1g=}3dGzd(2xebv6TC^wWrIfu&rU&PkxAz#I?-dkUlB_$R*MP!<%&=F#eV_idL5;X{#tU3-(NNHz*SoQDpX!R>V8<}HNPR8MG(I8H4VyObCCEu|x`IA^mfL6`aU28`8rtS_Rek}Q=Egk1;bM0rMb#@c0uenwiQa<1rkVJQMUE^#jc!ka<PWuq{D_#!rK6!g@!YBe1?gpT(D6G?mpG!jfcu<Ct1ap&sBk}(4|Hb{@saVWK`5m#B4%KPjLlbxNSm>jCJSWL8rCEtz8nlk_mbx(_c8GB{LPJg+muRm%pVyUMdig&xA(@3bE<`s<9p2PO-V$NE$;B1T@$?70D*0TP44`TPLNT5Cwaa+4tgho64_lmH(+0NcFX$+<T6RUhm~bpYZy31sR-sz-w3aJOjv2yQ>41QX9my0Zn|vp+Uu}D^$co?fs@g9`8F_6uj++fdO#(Oo*rMTaZSG%IIcZg!8_bObXE5{3z^UGQLtzCW%5>pbxj_HP#kPbvR<eQR)CorI>1)kiciwSnGN7L`*oZ^Esed>uhxheT3f^*;RY&9U}TGIU1E0yH)6_(D$oOFVDdJqJp~iJVjLVr3^)lcvaXUb5L)+bX?%F&;Pt^5A&1Qg2khR4tn#a*Ix!Ukd?lrBQD5UG5_rQ9VJQ3g*e5-9UOU1FAypWSs=y~le^`OYCnM7WzI*M^Qtm-9-saJYJC73wm}hLf|1tQD$IO=PCdR19;=>tZK%c40FsfHkA*HN+%V>bM&Pyvoh*b~-mui}lzq}WBXR4+yo8q`f07gU(LAy2N5w-G+sR-0F#U7@*9yW`mrPX1#hSeijCcS#t&6RHY;fl^~6@t!W)f=1_#Yga~DSk2>ZZ*1WMkx%5D&^P=3Fc3aJ+mCr+p1P|%L-g_6x|JhXAe#>ek?br=|`2^{A;%zgOXGIm!wioLoY74AhCvwZVMGp`CpP*b*j`|;wN=#jUyLq+nI{h9L?t~qF>Dp9b1tDl_z@FexapEODBH{6yIFKVZ5l+h#w&#u0HM-Ow1%mC7z~1d2_@1onR{B2;NIj{RJVofobCdY9|MlQ!@{l<VY0dl)XnBc}RmZhv$YAj5Lzl*ENb^hasP^g!xMRNZr_JwVsL|L4(L5Z_#D`0ME|xrz8$|klBhf5gU-eCnL<linBp5@DTo!y$eja5)v)+_#}oOwO_#r0SeJhQi2UWKo8*q?PzEP6x?=DT{=?$L+-X$Hb@L2paBvw%KW?0Q>)&9z+9G-KP@88^?MTkA(DVH7M8gLW4(2Es}9evHM8$`lCDN?I|0iZ=|uN<a>LoBmx83*O0Zh!OSTG?7Ti>83xze_QCxyHu%dcuD9qC#98{4E&uRj|#x%qr+}GCC2v_k?2w%SgtuX@vlo5wgaJGCM0+~l^VNx>Jr1Pk0s~WY|5j~pU<W4k4106qUH?JwYNs~0`^r%=hnO~T-MhF2y>3csYz{h*I{dl({<fcPEB1vDA%vzL&`q|JHRmxOJB0V2kRl?e+bF9kB0S@xa{dB9ewi^-9tT{l~j~(DJ+LN%AnH=5x;2P?>kjr+-=n218f~)AxsM*vBn2`Y!)F#ZE^pkK){zfXm7}8r^GkPp+fguE7h^Ykck=kb9;Kbl-TCF$-Eod$m9&J4096gK0kh~;sFhM*)_hRd@Ig@z923p@3&cN80akXNj9xm4ScJSeIQD$LTxUx$u*7GWhGTrnr1OWtabbXG$Eq%>I<0nLOR3#KNZwkI=ynG=!qy=A9#g67UU@*u@;l_^jmUcGG)=?GZ3t<fY^|~^@G(pWJuW!WCcy+t71A!oK@Mhd;H3IB9ax8AjxCW}%0@1e5p)>Bx&o>SQb3b$y$eqzoe}0QZCS6S>&#U_$T2dqaC+3lGgn~lX?#84f`)A_16!fwPiBL&*k%^fu8?>TK8?pvm*u)gu(A0`vM~$>Y**1mtw15hy2MBs*u=8buN#zs_TrCqGxRV4j&eI4NoQY#NF<MXG#iLB4b&Pw8@8N-(veoN@6J_ikzCk7}mN620GQ(SNH7z_F>XBDZ@$k(27tp}ApH*4tSeeL*0Db+EiGt!OS)Nap)t~F87rJaSr>?0G+ojC&S=D#H8}@Qac$aTBNa&eEn^e_0U&HmS>=`h&4t^-(uoC=Ie3Js7X=w~exY2&#H;0SGprFED#i5m|;6fP$xP_1mx-PpHWZYUO2fG*91VXgys6qt}gCNU={j^&CVpc}Y8b0#5AtNvh4s$;(%7MTK2q_UfR~08;?h+Y-zj~})M9J9!*T}fbZiySTK<?%@FN+SAG_cCIe!^<zp)Y+M8o7KEO@yX*P^vo6<)E3<b^I^TMAbH!r5AkTkqhm9DJYG<Ov7|*Pi=N&`z1z*UZgneAhO)|W|D9XeA&fqsSt6)a4+ImZ<g_~iO7G31qW(|sNe)N?CI=^FfEb2@kt&NwV5X;GGi`eCAXC@mzlceHFh$KJI=WK0?b@b7%O_R9A!6EG>5DX(wD!>l)13KKG}1~pBk%83frVrxfipGuAf(q$m<{*px-R(5xzvFMcI@qM-;HXF%%o9x{7J)$=<sO#}WZd?97bFp=RJ@om}9Yoiy$@&W^<7K*UG#Ed18P8Xf-@X&8lkk?b1Px4&9+X5?Z{nXzU|)rkm$%oRLOH}fsT0QwM&)OL@xYDtPSbx&e)nCltEKTHV~qo1Ay<=8#6lXK7UmSa8bz!lktJeML)g<L78DfFB#_!?&*Dko62%`-2vNPK7FWlXbQFwqmPyak(ol?v7vTqi;F<j?(^=sy?&YmsnNDQzM`5%X&{6p~WU4Eo}Brq$IB&dlCOZv_K_hn$+i5jc#QFhGMH?fNw3$WSJko8K2*b5PD1KLs~6VuIxd7#LH3PSCoQ(?lWiI~ja3T)+@}!%R<@OVR;AmD85~75oq%s1+J0H7dB}1XfCJe2a(x;m{_rxatUaUk)=6Ep7b%fmO!RY#-P%-_5|>IKnf-g3%+!qxnAe{kMghZ}j~2w+ZUSL9=WkkjCwvT1%v+`4Z)5r7^*cg)H1)V>DJ|#6|oXxc}?KI+Di<3S<c){<oG^BKqJ`!7aG{01-+)Y1t}1l5k?YyZ^%YdxUJ7{ynl*d=u}lWK$nYVEDzkugu9Fs5&u=1FM|p#H#TKsqb<PNn+x4c}ksjvGb4wth^PQ*YpnTpw@1o?lc#rgrQD>KWT~xu}<T`)!dX-S^{xwtivBw8EZ5^4TF_}dJ*ivo~@$x&l7NLz}`@I*dFdVXQ=ud(zy7H^$8H-&q`d^w58(3lIhFe$n!Av%2o+28?=wLj4<jMkFZEmT~e;&udAZ+o{KC%{uIuH+C1LL`Lw^(!o2SCX9k0kKzC#qjdVqE`1y6wMOffp#tk!4*<|h`G1rC>JF)Ls@%i|%<A)pEsoDsaRM=!8G?XAD>%;_h=0$3x2K(armAgt30K!?~lcqUd6$k9K5XQ(q--pBRDA$(kp1juu2MEWQImP&8bP-=gH&HyCcst2USpcmIJ(LL*ab2t}7Fjlq^wEx`kbOs8?3J~(UBiS@yU9q}=7di!VE{i>Dg@;*tSh4bKvxU#^57PB%MR+;2vw0lc#3C~dDm}m2&!z6Wp~rXpg_pR#HH`!I0))3<zZSPN_+@6AjoIA=${tDsNpm~x?2TGw&<Zs^}g>wpN|Pq2W`?Ntx0}NKgFZuzv?<9y*LPEtqEO)4Wtw2Xn|%kx$yGYwhSiPTTFqd4)OJ_ri@u7i2e?^k{t`EH0%QOs(_Y36XMjEaN|=!Fo&Zn$I!@vbRC-c9-3lSI3h@=*8$a-!GCTMCOxRK(cDc<0l1d$$+9o2{ToPSv-F%@yE_d<8{59|8JEz=);)Eom}ZCP^4%HB@<f%|o2D$BO-E~LnN9zQwESS|GY6HtL|?l&Jd;ZE@)T-$JI{)84%fd<rV-c_1zQs}QQ(7lZSDlxK^+A@s)41?HpuEFiA&7S6BHfF0>WcdGr>gZlpbjCFJ6Wd$G512*a1`k#4Y1_DwpwBeyLaK%?Z(R$ePn7i_7E<!)XtIOfFV!s@szvd5~cp0UlhoGGL~}oNffKA}A(_j`JZ&H|m}}r$lCst#9lUqZr1GF&2I^McTg~*_!3p4^{(wjj1);5)N$YZISUP2eX%E@;g^0j;=qf^Hr!)LtY@w+0w^=<BDK%?k3v)Z(A}ET6ljZ6bU<0Ep;ezii(=<HqNZi7s5v)4;WPl;YIYD6VWpt9jWVE8MhO*#1cnl%PB>&NG$|4H8;nF%Dse20aN0>8&zY!y>gCt#YoQfUMVZvuY={O(7&n!2$<Hiqd!F3$dM|o;M*<^f2cr4MXE8^0V7PPb^_yF)^^V`DjSOxruZARhS_Z(e-j>MZJ%VY_@HJsC4Q6aRBIe6{W(ev3G$r91h6J7=kT5qZ<dovHxj-ui(CVgKA+t_@zNP6p+03Wbd+#q<@Z_up#+>sequ!10J_QRr)?cH=q^=r5ur!ja~gEmuea94-Vb_svu`e9@ydFWuM9;1Ny$pOalwh(C$OMtF<KhrLk0m<48a(vuLo#dz&MF1L7jf#!T%Hh_ZlYW-nd@5=t6XI?1Bs%^Jklnw!kYk3Bb@4mK1<aqsdv!jmx=_+OF#0g(8P&88*5M6xp8{^GXm-Pk%@fpA<6b@NKyLg9d+|@B+-lx(@>4Zw!d9F9aC6MEKQf{wJP3p+IZy9Shs)Q2bfxYW8=@WG;XjDjfuz_}?UTWdOEAGIsl|A7Uc-Hn>y*QV{c#kGrX~=ltEa5Qen~`h$Pe9ZWRZbE3gZr*&9M#?xkb0Vqm%a5{>4@-ueaxTz0v;{fI_FWQXnF&_2veeXh@PVg2<8|4-HYPoiBMHF~Axn#5yeCmC(GSdq2gF6}DOF#?TwvC^gm<V*3n;c*`PR9G6skN0`Rn;S3=dks(rGPEE_RfF!1?vCkDnm<FrBbbF^r*N0YGTI`kpgY$VOV&Q$?}7l>M$QVNMW~X=D^(m+6-6?;;3vaiZ3x);!KddP!v+b8Xw2>N_$3i92YDnQ@^{4C9cDk!qTr8)a;9+sh5*4oMmS~wZ72HqCVl)bWQkOy~&HxwqrXA6Eppbxy@~l=7Cx#L5zwL;i)B3BQWR)+sPzBylv1vT#ySAQPa>UPf;qCEY6cw@$NjZoCe~{2YRSSmN1pCVQA!(eZlO<Wp2h58gW{DA2~~vKO3tgt_iw`K_a3<!A{qDjfwd4%R=s{8ua)!;YhUtn9S}^mPm@Z1+_8$STCeBa<$e$NU?9f7qN8p-X)W-keh?BMs5_GUt&m;10xY=q-W8I_M(9@#b|t;)_XHy;z;DW;gS}8e?{<a;{3EuYyokr6P-khzEm<}m-_ZQ=r2DcIax@H=)!0$hTTDTu2{bEpd2IK(Xjc9=V5x*>w#JcH!1*)s2T1;7$P#)6SM$X+*y|y7Kq8^ToT!A#TP!6T3HpGX#nu@bCQ^o5Tb^}*b-6J5F4qpHkMCqfOkxycu;=FG<ea!ZJSTb0#7J?%1bbAeV)-ToDsN`1nc^dT}P7~PsuyIJuQF|UO(OZV0vUi)6KL_lq1Q&HOR99^KH?~2$a>X0nI(!n0yPVM{ftC0KJp*>ovI2r@;;i`aQN!S${5W0Pe@>0Hu8Hg|G-ei*kT9=`Om@?*jLnQ-*zyq4SWDmwEEohBqeHu+f(>j4Wc1A0+dAXu1qjs3*$($n5QSoZmDFrpNu#nM=M-;YZ4*oI#=xy^2@#Z$gzXoh`uhRLjP-!9B{8D-oE70PO6UDRBBuDNy|e8OxB5$v_G1IbM~!Og#bslwalhec$*+-%2ywknl*}1^eWT`fHNFcJ?i)97L!wn-gZpqdG{z4oG`!aT^}8H<}jo<~nstCJ^jrl1P@Z#PL8ve1k}4`+k|w?|{9V599Ja&7ea-5E~v>^GxU!t0LOV(_e{>TZZ5-h>ZZq42B)-|Cs#uoNc_ofj7h^4KuBkIC&RLTWmvIEj*U@d?bA!MdQfoU?&WI4=Q4R@C)3dc8l)xBgOI_dp@~X_E!&(X4-`^p|Rg{hZpVMW0o+2@3qJ<(=|$>VK;fDxSoM`MAFm_2{xvSD2`4*XPe2MP9M5a+9`VfDo&hExt2&XVYWw`+(13LQ!_B_a^%O6G#P1!Qi7UGx5S#6gVTIK$c%L{6<e^96;egq{OH$lRENMtcc2sT!cgXIh&w`IMHU~Zk<PHVJBxL%jOF-741E-OXAr{m_YBYpQur}>03DXJMxpkGpPeVBRpT8e%UFfI|JkiK19iWReKgGpuHda<W^ausZSm#R_L~~Ac<!ZtLC53RYbHDV?{1<4W)v!Nw~=5l3c}yoV<f&S4DrVm(c0nx7jT6_14k%#*fAC1fJ@XtW^)Yz<QI?HgXD8qz6B+@)I5|Z0UzXX`fc(i6{blo!WC1L%mVvkb@K@<w|V}*sz|P{3Ls)|YE4TjT6Sm01Us2-XbwM#%x5ByFxRC72BFkbrg_HrEDTQb>lgq1;p@~?5$Z%6*ptLd=3MrqqC^o$09KgGEc1A_YTClS#Nx71sJQmoGo`vdmfjp|bj<XeZ1r$~E9?mT&OYX=xFj>bLIc&njDb`iJJ1GfJLa|R?x@~isoXC7j0zBdZ{%~&{yn3T4Zs#Ogw7PTwS~#5=je;0=YKEZQEWIFl#iPIKlvyc4F-JGXhslb&NdN5(A}}5xKrPcOgtVC-*3?Xg#EdDzHS%SWyky`+XXULdRmrJ0ki<5&d@nlQcH|KjJEi1hN1qhQO%`KM4`jn9#za5b*8`?p$IIPmb^TaXQ84>j+qIY!vcHcl#5C+I+(90w(F7e(h-5+m}T1Rx5)c?wVq;MaX943b%S!h&e54gLKZwRnOaOmJ5+zvmqfgR!b7?w<vf2!tv&~n_0;ARbaxsXW<UYpLTmV7(y=S7)Tl3Goj(F+1(@8tF;cy8VuMh-2+tq+mrwvT#DzRumlJ_~HgTX!_{9zc1AhO!ooZ*5Zb7L_>w;ofi7_}ze4N!a9@zuuL)LZRO=&+$F*3)X;{tq?*V67I0Uu3DcbxBJ1<ShLFA##bb$QCN+iW{kNr4S`SjSR=t6C&8k|HF9TuTzQ`m2cn`^8()V5|mn=ox3%v*kC{aj%##fNb=3=*lSsr+R`YiTk@*+Zo;85t376P>=vH9Uwi9p~4cinZ_w*W8)E+0A6%9{p{;O17{+I+<(0%`0`~CE9uADhAMn2h>mtb8bnXQm_b!`(U&%c5PA3OE6%uSeGc05MLWkv%x^-A{F04mmx1(>_tpPS4^sW)E@~F_o(Jy}N9vguGXUZSi1-n4kcYmzmSe}@vty2hi<N|fb<mn6HWE`Cg<?K86)0X}KnmWlVRNq`-;t$XGfA{1>%#>3N{!na!=TVd>43__oyg?H?1Z$cCe8ukUHK5Txl%C70q{XR&m#dPl>{}3!L3U3m%Uu!cFS5=LL>l@WGbhIj=?;D35JD}VMSn@iW4O*J!A!AI<NFhbzh4mX{ax`A91~pJ&Z<CD0D$#J<vjcj-e?TOtWqIN~6db=m_OsCuT2{>kWpe)<K8_NC!Qf`M$*f1IjpgGY=Q1*hmiIV}{Jq0ssFhg1p59&~|4Y&SnV35YCyUGsy7c_NcQeq$hxI`*wHe2`7A@=$do?4DfTt#sIY?tr=f6tU>Dx1frRYV?2VRFOJ5^6_p=#r*oeM5J4%R6?1k{$&OIHhHchhT!FCOG02|6Eo=x8na?>0mY>}!OicoU##p|Uli7f{+AVj6&klP_SZyN!vFUpB{*Ov5_2ljVli<VWcWgpS`aP**W#kmq!_bxl7;Fe&VYqM1oFITPqH~PJYs0-D9t5@+U>t$saIyOI1L~!OUG9;>8H5%FWHVS;%179G7F1&5zYLTsH@qmp5#LhQoIla{Yy+L8OoECNQnLt3P>B@vMTkjx0)Q$*BH0VxmLd09S%Cg_WWSJhqtBl%?wm+veJc#HzdW3w`-0Xf_RA^+Qtmg{FUt6wrCF*%Aq-6@UyiqW5H`;=G%^;^F`Ek->XOv79N&k~j4X!G3vn8aYdnR<w+ulX$S@?X7qy$B1?)7;^7@PNr+ik=L>so?7xyxMyOU_==Hj3x;;(;|Zg5z}ZW_Cy7DLJIdL*()LqgOE;?Jb#KywkeCOsO9C{AfB1BN4FDHW~|wx035lpDx6k|^2zv&dx<2+PNhXu#8vH?^U+W5I|_uzd8imZ-Q#{GKHGn(63N;h}NH18O$TZ*OKcqQ0TWiySfl1)C-VaaY@!xHPfTXSB6rUR?q5tn(M<6Vu=R&1aPVuzq+fQ8T7<<zd!556KQMLuCM@oHx4fxDut$px%F}>h5QbNqn_+7`bD=|F{6J4MOdtB_oWP=7|<Mp0W=@&S(|1w*_f`lB@Xl2luHrQZird&;Py$C77kAhx9t67PMC<qYWK>n>-#Qn@Goo0V*-JS*I<qj{T$)P)Udi5(f6hzVNI(kHQD^BKe4B<<bWOczPI4@GjvSvVwvwAI0{7`Muhy#a8FV1V`cMrozP|`F1Jpfvk?iZg=T#Jnd`z>%aDeP?_%-J^eIwm5N^qSOm&l1A_yV!Ur+QEMq*8EpH#&q6dD22{2|iKE_bRoe$`>l6%%A${D}bL<!9~I_A3I3}vcsbA)x;axGErJ-GBOVktzqQiA*)w$sYZU>a*QdohWbL!-C9sPeHrb)DrwYW#!Lb(9P+2;*`DgeXyYDBgn!!Ai6V^4jCFg~yx4weS_6h?!d1EhVT(yG+d{)Fb^5n5XnTFs1Nh@~d;4KE1?;D>V>p{=hydX^;N9Wrtt`PmmDWTPDOGk>Rmjc)?!j>5xQ<YF`Z*#A^!HfD0YHl*siuptGAk3^fok9LehJ(LVU-;5ex_WQC3J{=u;98sX`UXJd6=V_9J&{FzB>!87r+s^$5HgrU)k%m_70>q;gs=8H{M7+4GwvCQyA3(({6e=}RhYokUC_(v<+n79q}C7n&UZ*mhlHnua+XfN0Vji#0@`S@VYw0-keDhX@B*k$>ampzwU*(5nwnzmBSy3Hv&33C$fGKlVm^d3WeM>OA;7QU0>13c!1P;VHn<K4&&hJRplq3FX$u|wpyo5CUx(v(0JybjXkm3gkYw5T!?IZKQg&pFf7zhfR}iaYwvjguA>#sgpnzMPjI;Eqrh2Px10h3@V6Ux+)f@y_M5gZoBUhGn+@2RQ1$0jD?&xe$DR$AaaeS65Ih?UW{#a4gqz`pIlZ5(e26YtT?K%!*LqG22&9IYFo_)}>?<f=Ks~afu^Gdv8fOv?)6u4@Ie`<Ouy9P+3%A4b_kVQVy_f35?uqF;3nXD4WAHZjHSYq_q4H8p6qTEM~3PzW-wDnA>3@>2ugCUZZw~P1mIt!z|sD**2bol_y6hFURuDKvD-Tj}{?XoLcUPerWk_I!L%MBxi&}j)#~&-bjL1fPdR_2o>1WHlMSGyP&vS%s&3d2uQ<)REyy{D2m`^!j4h2G*i!6k$6sLAc!2TAj^*-iPzGzLj<ypq7&&$FAt142^h*@+~3<M1Oobm5`v^DD`@yY`78uW0(URa-3Lfe+N7W;s8HjVR%1Jf5<O;ISctaU!hF5}T!Uem0w4lDLd-Hi59grl;>syML>A(IMZg!0wJ-#4_bX-6NDMQ6kjBaIA!BHgSr;i?eMh5OGgu;UJ{XTlWnx(Ks_0$voAPkUnc*Pq)X(7#??wE=DN@EqYwKuyrjN{pHm1BsF)VqFyvw&8T~8FwDzaV&9lHD+8pH10w5bDY6mKXYTefGNQ(mFaaU}}+PZ+VXtVt|MljwL~4=iV9rSIM?2BSkRnXr_s&q4($VnAw)>4JPkna$WaN5~Yt_(pYlQGbh882;3^7i`yUlp{<-lfLPc5-w(&TT%=S%LfA|moM<CN9Xyq7D!aD43Yc+)}X&1SPQ)F1>M1zKG<%-W_NH@JiS4%EQ$d8-uIt&J3%?=)Tk%?ebWdKq9mmS>_-RUT^4vi1n|#<Gbr;6TkeBBeYhGAAgmV!Ec1{DMq)C^;6BPQUaE3Gi~Oc`03Ilr{j8EwYt6{FKs90VEr(49PUK}$vcf4@qEwBaLL%aNWhNv5mdsA7lG*y@<S$Z1OS2m%_9+P7EaQZkrL=;n<a%K8T7tx8je@OSiW^*l?m#;7+A~lh;>wPyS&OaZ>&7PZ?GvnvRrhKHL}Bp=Ms!5yGLS3^HNM|T^0AArWFv@0)~|{W@MKl#E#zEx=X#lA$71481PX+E8m27MU=Cq(adi*KL*S@;N|Z12&OZ$ipA)Y$e$61{l%yH>k(`<I4u=QC<-4}g3Yj`k!06yV9C|0nA7Oyj`*bd$fd+JWSpg>h$vi}tSz+hWinY$}C~9S-7l{;X(zG(6+B(=rkYq>wRAbJcJ#hCN%172tFsGogvY7+|V6#dQYYA4M(uO6LL3asdLAXU?41T+e8~_fa(Obw>byi<n!Yd5H-e%(}*s{V{=!>J=t}W-9LI~3qxe1CfjA+@fAWo`7kKIOHYG9!MQ8*kJW(LqElZy|8PsOd{k++dpTuXKi=ODI9t1&{O#dQGKxMPs!G7<~;Irf$BoIQyD32RPFZ<T%#uf*$1pj!)4*2%i=&V$<P%H^vqU4b0M6tdH=MFsgfMT&P<WiZ>%SQ50}Y_-P8$6$QOrT6wZC!b-6jnPDc{Dm$zMA=@^4_yW7br>QR)d5JRKyf-BNBYiOx9@&TsHS>N4hij-6b~*o+QkSPfXHDaV~Z_7c!j}=m|VK`zp}H=Djyjj8hOh2zMRk!%|Et~7}A|4GU@9#A7IUhou@g`t8Y168g>eZ3ReX(l@Hkfs-r3l_tDL537N95D^)2GM9b4Q7&rj>LYp}1p;8P+WCw|^@d&Bobs?z3AeF6JK~ohs`%T1v2T^)q$J|UO!$qjoV8oGd`fJk@p36(~v`1$)|1`^s&+g08xv0^c3kVr{ts&)S(WifKAG5^B)2OrTZz@HRj1j(B1@!GLdG;1OObK*8a6izY{4z{8qpqT3QJ)10Xo*Z`Qj*#LOHNu560E<0aD)iMDs&-$%2v}vEo(mdHQl>E=LT+tKsa`+eMz7+GvXCgO%DZiIE{qo_YFbsQeCzNnOk_OABg?8FX_0i0;e+&5|X4+koDS7x2@+1i7J$u6JmerKaWh0<tcp6toTqM=}E;I;fLC_8kTE|P*9J~f^5j`VXa-Xw=fPv0kB}WktlEOZY>8w^c?16D^N6R!$g+D^-`8BdBzSxW)TnxWC$dOA9ZQ-AEh=?J!ZQ_Sr7qiix3hfLF<uL$US#D`URCbq-ltDhOi^sr!iURk5nX$Xtlv@P6knD4*hi}N|z>zPmf-9m^~@0|BkleyjI{0L-J(!B@f3R5V8W)3oGY(TR8dyKQ(ahD7NIXMlOjUkLf>pn0bCf!rb+;PhrQk<7GNNndDWvglUsPakSqxj{f!v%8bonLFnA?0azn9NQjCLIvF&#UPld;^~V2BapsPqxcFOKsA#VH=e(3w=jYpqDTo0OQM6g=e)jP=R;bC73d%}(Ba*3vJVeGcy^U!KE3DoOcrjn|)hknBy_s{%UP9a!I&<<h_*q*CVeSOMp8TgkgU7xMIyzFqb=N{{7^^#?GFtAv!=ThBeF+^*GK7M1Jdjnw3}OX`wTav?va+aXL=aZyul&ux6=C@wGI&8AC7CNNEx6*da!Bj7P`t)$c#Lf;H^V^@5&C!ZAUrNxm!WmqO;dLDGe3kf)c;^XBMWDZ<kG+hR^H$c7C|K>enbcXW_%zby9R8ZC8awUa{cDn^2)lka>U%C=_kJE)#zwEPDp<|<|qw`_B<?tlm(BBU5l9Qcpi6=X6;E~EqYxq!%F_i1U=jfs#2P)#5er=$L0E8rcXGl?}5{OQ2rWyK&WR0MmZP7(hOCwTqwR36hxeWBWZP!Yx*pP3pT;FJagr#&v_o5K0<f8L}&-QpTCx+bb;@>ZR5sX3+Cd=*Vs`Z^8<2V{!@Zk#eI6C)30Q`{B*{y0VhD;*N-;50y?{-!p$hvg<yoN0hqFfQ5;)waH{vAEoNgKaMtMLHBgJH4t#?}t0G42-wksT{xiqcQ=Fsa?`YIAlcg$>c98j~I3P|;L}MC7QcOdaNwmb$Q=kU|!ICF@5L2>`HZZ>5ONhQVn!#t>MXe)$<DzCj*3Y_@ix&PW<gk)Cw(DttXS{W!-rPF*D~eu!X8{}wcTu~ZSFkq%j7Q9@EL)wXikKsyKvL&pLZ2?23Yw$a6|exl4U^1}JDbXp7qT8~<gs^Ly$u)MWqs$Tg#{dt+(#ql2!FldlyJ$ZKsbRsOU*v<nDKSbV8)B1r08^8N+;eiv^%HIz8#hIz-hBvw1k5U$0e|;d<!+d8k}8<;R;J1rJm<oq0)K&N8soc=KD(C$KBs(wsmeN8j+5&1WqsyT_h%$P~1#ZQs9}kNDmp}f;q7E!jCE`p!rKHptE^!$T~<AFW~}U*hwpy6xm~Hxg*cstut_>`;-eF_d*|IxmupbP`M$1Le;qIUOIlYlNY`n1n?kMf%%lZArrji8xcg0#(hfqbh9g^vy(+Pt}yutavo;HT+^X2nHBwhmyBOq{{HpJCO&zcYigY=(D5*yG({(hmXf@8zTG&$6~hD-#u|{_-~x>}8s$V_;Xqe&=kRv*4@f>hb>Otv0RMua=q+>|2lKck*7p|}*5E1tRUEC!{p@O^`YZsFIun~5C(FHg;e3ZGu(<qKK>m=dC*oG~#16AU>-c*=^Uu@D2!#X<^IaHK^lxe+*I}0r=^n#M#P`EM<K%Sdo-?^0A7~D*kj5g45F(koUVg%f%XFEESrbH5+Pm&=p_lPb;40xhc?V=%dt4GLCkXk}HD0ewfL~oSRd@eM0Np3YM+%)_-jlxZeqG?rJo>;V4@}Ej?T&Nh{Q%e`lGIz&Rq{KREO*047BfYuH?g5e0^91<_QVB36M5kU_vu6h`~6+7q968OyyWW#Ea$xF4=tEoTXfb-0#;lRkun>5f2D!S>(+^UO_)-FhKuzrW7?#JN+h7$Y>si5J>VUINmFoqox}2%#}St1!H#w<lq2|Fr-^<6vVyuqQm{X->0VIX0I}J}C-}U8*h~{wlJEi<fV8uy46uzkWf1&NWuQ@(98ehHrmLt$$Pmtoo^EQ7XC>HQPT3q))Kp|(tq6XyWC+okKyaE8AhvKij?DaqNeU3(U*(TRI*~-Mi)t9Mkd8ce6u?{5$0KHk@D6#b?EFSBYl$XJD-AeU?gO7jM?`f~<6yW;lpox<dXd$hqZY-}FYR(}XfvXrELb+pZwUXt?EN(z$mlrdY4wGz%b89LL4jnX%r#JTtN-cEKyK73HCsF}Aju?UcRmMD0@=A&A7>41BbTJ44ujK7%lmg)fi4KEQRB?xI#WcyE?!gB8MpaN;hVqzh^a{~GgQ|Iw4+s$lNcPG96$#B`?1$`qV?K=K8RMTWpxjr`bk5!r}9KmjbNZddZ9I<Zh*JdAB<RAOq=Ec;U>vs_Dd|?K3TB&A7*NB2dc3k%J-xl-4yo3rfnA>j&EVch8#2H&)U6u#z1eEBR3tOJjQri!+aCt&6Alynn`zgSV^1rE*h(L{Yvbsiqsdcq7JKtTbdF+I!{^gwUsGTh|eT=)U=V}UinrP!&p#>sY$V-)&&C-d{A|mbgw$*;-`*bDZsK|#WNGS3KN3S)-390hwkTGMPC<m=b^6Z7Zl{)9#Ju0w&kRDk9J3Himh&>&@SF0Z22$8xRU@tLe#rj6mYVz+R#)jo{n?&oAo=D8l_i}aYD#HkSBrG3fc&`6<@;9svwU-OscgDLP%mUNCRl8F4W(=Xe?UimCT)4hM?-Twm`>z6QC@_4>EjTEi{<17lSb3<coMuWPWmo=@XCQG841^dI|(fwfrK`zY2!!9O7xbK`Qr{%Buq%^89|xF?=0#A)|%c#iiB2?6OVcU%TVzJf>lJEdE&=>-QO(2nB<wnk^~nw#N$>Iy2+S*sDW910}<+h;R+QLJ*}5aiJ5{hJ<?OIeT&%nch{jBEu6dPsz;eq}NKF_u9R2!+uKNiYQ6uiUpzzyu)#;UKlxgZs^0Ai_|~W80z~~cr^6n6;SVyvz24zF#&){@rO;sU*UZ^?zjHP!uX3z)LOlG>JP>M;B_g4Bbbm-4z~2v1#K%BP)q|HN1e<IF2_OHZ)FQ4nBxWG4xH-p0=9rO*!!NcgKcoMC>$kWjq5lAx*1xTNQcLx@;4?~srt`zGXDON<76X~K9RRUc6Swj-?Prd>qAk@f8ENs$g`?D@mnlKUIglRB_SC&iHR3UJiym{en@50%P=`a?UF;rLQ(V%Tuo)=hD*%i2Thb-S-aGk$M2GwgJN2}J0F;dpuo+Me;$yuQWm0JPJnF|6;K5HL@}hVLpli|TA%xUG4R3WIS6KDuF==3L!>rIJ#`bgghb2}6zVYK_~PsdElf9h7H0Sa^M!)a3V^K^8^IIKgmpTSUl{9yIe=UIZk*?OH{w2M4Tq{e7>naPL>*KFOWNC02FBE*4SNm<--+8Fahct;2j!y+L(e;P(z4zvNx|tP@ia{SPfC(d1pkPv?imFCx_t$>3VwPVD#B757gxO?3I1V`3T<o;O|>}h>XAtok*h=p54YAnzN7@CtKM|m8l-m|$I3#{8%nT%Y|TF!)$>YmTxshJTDQy8J9nh&{|hc8mDK0k{%bU=U}HkpB{$QlYda@-+D42vm+Y$9blAT7igBPXKIUByNIT&ms*nc=c^Zx>_l<=P&)sq}U;cCpFt$R(P+;Ym7#lq^C@M)ri8Lgg?)`2=v}k>C)y1iUa%fv!+!NWC=Kf*h(14snkTBP}V~`QxXwgpi3d}?d#JpUG=HJ(ZkZ;gKpt|78(dW0g0*YFou>m~d4ZEpe&5xD41vF&M^9)&EV}Na!5HQx&DjFHs|J5XNnVnztD#cUR`O_uLhIdzj+Obzk;I;!dqk3C(N2DB_400XibD$Qgmn&Gou?r^YjBzD#;4S*B7?B1lBbp2{2L**XQ7tTNm0V=WJYAC?-PEk5d`VhOrxeINM`NYIA+mqXmp1*p5-GG1+4Ezxgge7+02ZXzGrOc8*>hb;W9H!iUyBKf^<N)Gl>ts!Ywzg_B(4%Xkd(YNjv~O<O?J$XPeT9>>s>C-)yDGksirvBVipB20IRqx2`NaEMHc1!>_=m@`7JSdm0MXSFrHK$xDjoe-Pt4*%cqVn&wx(NH>dpp+~30I8@XEaQdtt)L{Q+5hLtSUez}ltP$Jy2rlUE;*`Ag>YL2Ekf#;(pNX?MZu<41g_VE%`X!b7h4Wvm;{_-(BNyX07a(|AE!p{yBGE~X(11w+}667kc^ajF=fFE8No$sKqVlg>~W@`sPEE^(cO}zAUKfPy{`s(xzO(@vniV_ao`$P0|=Rz`>RYf;?c+&af-s9S%P+Zn{`U~`u5_y;Fsu2sy|7v8GL?uu1-ol$M+}zGipl~5zqYJCem1~s23<a_uW&pzpKl|L$C({xle=`IW`ADdjp&7EwYrJxhb1xI0sE!I`bJ1E{+6i2UXmWU$^wlw*eULpk!=jFhD3}H>eF!@$dhuh;@M1zd@73F|Q!{sfy`uUcLg8da=T+z-hIPbD;sfPLHnQo3g#`@gd_xr{9c(ORIb(JMBH~odn~|P~`u{y?tw#F={qj<lF+^PFLA@WyBNu$x?~r~%o$AB=_vfxd;hy-QD|^vEJc+2h3*mIydGGS7!S0K+V?)0ni0&Xh!k__Nr^cwuL0rHWOL2)S)`Wk&(7iW{^6Q_8Puo&l1yMxO&+zgenV;Lj%l?n<1wey^ex!~@0AtSQ#QawT2u}-8P*yW9D<U0x(R2Jb@j8PKp|ZHb6Kj%q%5Mn4d9?{omz>z$f`|qSjqgfXy-LEbY$4G`4WLbv@Bh#l9)}^84Jt5ir;&EJ9guj%xa9*67^5nm2+kLdo0OF)))(S(<DFu#g&_w7<f?3)T>-N7G6J5~?|e<om7-6qH~?s-CUTV=tW^?1zyy^g;01f(*wZuPEsUYMp55AT<qRSJ>ExZXyi(NMsy@i9LX27E9~~QDHCY>or3EH;UNvMS%FZ8SX94Y*tdck6t1v;gf5k6v#hByW*QLziV}WYL6pc0Lxev$jgSya^Tn3=c3ppMQ$AD~X#H!-8#pE=Fl8TPjqp*Ayoaaz<ANKJlD(l`HMRlLn2UdF#3Zkw{s%Mii9r6m<TYfsNSDK~I5q%WqkiICR%_UG>?$o%m5wCIGQ#EiV9+!~-E(nW<SiilWt*~vD^+pmxr{&aQa5T7N!xpk&8ZP7ulU*Fqb(!~$<iTSg2}(5bUz2yE>{+&xxRA?@Eo<-?&dPdR=hQnJoA~4Y>{`ZFf7Sr*X8l*QyGg$xGDAagl~t<`_mCVbS|h{P3VE(p;t(e^dOvzmzl0~Z2gP+5(zp!>CmD)V%67|I5;QeKRAOR*Nf>T!5<>KlW$B-A1CApOux>FptZV?8?6>Eat(u_#r5~M!m`o&_#5`t*_`Qs|AC0`<H%HA4dNfb;ubmgCAH_jML4DWOxOK84exR$^x%E0XLKiENAgZ0m=pgS<h&e0jxJ~l*z&L1M?Jxv%hKhK!@d*P3wwORW5skw|oTAX6Va)Vji16ocF}5xRy!0&IGWmZw7Cmc=-ydBrV%<_BDr}HlQKYz>IA@#@AsL|Sy*;z_?@?KXEP0h;Kz%grRpD5M6Z=!1YoVhj5>PF!_-EZ~w;QmoRoSvY2Cm*3Mv}<OQ9y5bl@f&sZ_^=?Lg?y)yED$3%95qYr>Aa$#pzCW^knTCv!1u;s{y%Q!@nvz$OVndeyj_7f)@*(e?}zq$0Z|(jx)B$SQj7HBbl^GZhHh9pa5_SNO0EM1A1JbG*cGzQA5p+JrzXlZb-G^jK#DjHHixnK^Qu5v?BW;BPpOGNkU|9at;{#3^(ddqR3A9;&5(s*rc$>a(oJhET>xXOiDH7fW0)h7OvrNF&vQa)RHtXys9m;&*vj}{Lc42pkQS;UJa+Si~&vs9T!`SH7sS?%laAOhuuDvU3M<k`-kR?_XOGlc6sBMBnu{{HF3~#{`wk7bM9?CZnX*$Wy!W}KEbi<!Cs%~ojoqZOA`mD@HWwDlhz}vCDZY76pHY5xEfsgWqYMBtQ`buw0x!@821drtEqv*-prDYvr(QwaRL`<%yV9}!n4?p2a|I&xa$g1f<Wu&!;o}U**(E-Ld@eU2&}wO?h;gB8<Anb6R0W?mK(Sx)cpVhLKNY`Se1m^MutMd$q?G|`zmdpCQ5r=!;i|ZkWr%Y)7;VCx)Bxcrl8$MF4<HAZuF$VNLjTsp<Uaus4ckIK61(=O=9Y;I{yqAo@QtE6;!GPP67*tk5yMO#Ve|{k4BzQe2KA;fs~J^S=Uvj^kGLy{d+U=I^f>>0K3hp`yYsTtvib@YS1_hkX_UW?(PdyG128fKeLx~@1^R7a1tC*I}ui$#Oi89Vbn>tE*ccygpPOrwVIYe9EYGep=H_me26ywIWw`(1%<zLSww-1;c7qoesrH*#~^rVUsb8=m0T!7EnE&}%snZ4v%ds0O_@}KvoMZXTAM{#7vCETpr!C$j&J0%ZQ@cv`HF%yPx#M=wQ#@93p4d_natJJ)qAPIFV#b6R7Yfjj^3p%erwlI*@ZM5sq~TU#n>iFMZfL8jUH~Wy$hfC)>K(@BZ#esQ`=Up4B=tmQspHTmJb;LzR$j8DVwM8A1%<H_Wr4LJ)IZ@%xmD#X}KD<x&wI(RJq!2;B9~@jjT(qv(4RJw$RUVDR{equCjfcB=h6ZjTLUC@NrUJmRWNWS<tCer!mFD0z$@-snaywH(-Pc<CO!^X=*rLGBYPv80jCVumFl(wJ*^LfD}`Jv9%~=7MU}m%_`0A5B<1xt(6%8X5d;Exv4hK*c|(ukqb-sVX!`LT|TB3#+%f+4g!%PxYbWeWdwB$E-p|_$0wT>_i-jI>{J_DS{-K^rHBo7o{=BPLup#UXfeu_$q>xqVl!D5lt1#yO=_qIY)(39>~w!$z`_{5jzzr2IqqLImM1G9{M<&lw|g<-l@~x6SPDfNz1uKA3d-FQ6lCm$U=nZy3#~lG)qgP2l%B|;h@C5(c?sy4n8-SFo(HbqeWzP&3(fn%<<%UcPc&tGV8`mKGurVo&0n0N51H?kohWk;MtGg^od_PTjHTjoG4JuetFANYpwS={&~qa<&W6er2GRX`nRLJPRFb7odFby?m{j;xO~Gr}!xrRx-3OY40!mJ3&vJBs0*-b!vLX!v<|bxXpLdjNWT5WpT63V=EzIbhW|QbWq<RpM+l`;)4i{%MvW^t?J)=w}=XkGs_yswA2<b@=q-4~gVIrB4Smbxc;TrdX8|D8KBP?iG%HQz1&^%s<eiQ8PrAq0|bMW@WMq*g~@LXbUBkw5;ceMuOfHEMJp5ExDQ`62<x=OcFtseI%$fiZ_e9)YeHczfB&h)iJXQmaJD2tHQIrkKK-<oobdYIJY>nKK`fgmZL^6av@(8TDG@^K<{bjM~-0IZ^mZl)6y<;hBo@O8T0j}^R3A00ak^A_n)5N^S+6Cm*UwW?e@vNk^{#3Q&=81J%F{yPFf)zeIb*28u%MrR=S3A$q82?ze+_uH8U@KmH@WN8dzWr-<Y`kJ}yeIkUXXs44{?^};DIr@b)m*G6HR->n6F|rX%?PaX`l;=hLmQjMc=#Od063Zn3Fn(h$!6{GCK3G;-r3YwAltZ+P|C``h@qK@iK{-hrvDAz7y^Mk$DWjd?CrJ3y7w!a^zp3m;ByOOAt}Ogt32-6H9QotbzR?nWGkG5ty)F4d+6%c@)u%YZ$k2apU&JHq`btp2mv{IQk~2S&?`6IUF{ewMCCC&j3&s8U6%m8z$R23n_WJozyfXj=F2<Uao48(^*tl#pEm;hjM3I4+6=KdPqlqFj>2ZfctydIj-y@xSm)f5Xou*bOBN1Xt6p|Iv>~4hyoBPQ6?N-`RQi8F9k<2}C$(7|l!<Il^i2^}_fnJ;s29u4Zj`~h3^ZU6Tw%2INX7fk1g0V(}Xa^zof$3BB87CX9Z`u{PIl9U1vD%`WEPp^vhh<}FH1{fZviw4Im4&{Tpma1_pO^sp8Sf-SNJZU*!$?f%8mJxqU(|(sZIBa}R4Ql%wSC-6@Te6Pf^P}NKo1U8x=Ai8oZ1+I4}!Z}DUI`koctq-W_2+UyjkYtrNeR&r&_GnfF0*=3bQoe*0R(!UkRSTUx}L!PlNGkEm+LG#1T}AmfIT^!!z-2g7g!=U5&5A!i;oGmlWJ=!Hsq$ozNXeHUV@mznV?G`q~yEf~)dbUliBF5Ug*-9O21u=8GN*y>f^)ndMhwG$>d)h6{PZ+)c8TJKo=onbsj4BAUhKE%f1Cmy8x?uKQNB+G*-duY$RME_)3LCHbnF`MFdmz@KTMB^>(f)cyxb`7~Ym!(llRwz(n*DD-3dDS|+qq9hhBL~%5$VTqMKQ8x;HIT)f?)p%G4lFX+X`RTkb7(|uyL^%Vli6VMz`0`-Z1E5~7uRaNMc9b!hoJ-fCDHIUO**B5;I{!t@T)<Y>SB&J0J>!)yZNnw`A(gj?aUT`ncCSHT0UZOf_i^C%z$hIWibV^l=?(i@KB2)edwCVHy}HK%imh+4jhPBZ<vWAZblT7&bEu`<Q<MwY5IM(+==)Ly!8JWw;RtebK;?O^2Cx=2Qw2(#)<c1Bx2>fWvw}7BI6zqpi~gi6>la0g1=m32d@vZ%5L2R7#30TzfT&smmTVXN`|Hc=R&)Yj`o^Tp!}l6S_yJ}PDa>_nM(*H5doNDmRi!iU2ZqD67Dql@v0NVqWm!l;tyBDEqQj=DFZgfSVv~fNZ6NOEGE_w|Fp4z@syn9Cy{1p)2Ool(Z`n|ea)?q{<}*pjPf?tcwx8}_?JZm`0484IO-5ucZ2<)M{DyLBr-Q<ql)H`WJnKQgQ>VQ$B5i2gxI9;><M^kG=b5drJ@qyYU!^E0rV_D}Hf7gd81)zyfAEEw%3dnty;}B|k)=CWz0rvRM!h2{VmqSY0nda8J?G&RkzCQb(rz!?sUvikLV9We*DC$7f=4HEsFRTjVV-uxjfoZd=NR<ei?jox8~}FXJR-|_EU{6auVqk3>+hRgIg7=+jFWX12Ub864rC}WJV#HjoC>wUD5_hvNNH`DN?R;+&ru()y|DE_Xv|>jh<9r<6jMs1GE>_<G`|--Vu^z+EQ0i#{E)mB(BP(5UPypn2f#gOf%WRME3Vr<aFP$Pj%+2Ym%cCE@+`&btponTz}uvz6t}g9y8LUk)<nR*Yetq4k0azV+E(-=h2_8T|ByNax%%U32W8{Lx70kPSm*jv(Me$z5dFa5u=7=D+9?p(^*S&RC&O1#sTvz@{kR&D1$ik9hHOY6d)SfSa3DD&&^d%cxfJe#@q;FFYt?^X)=%g|8HKG9M3>zIx8Df2_D>tNH3_w}<50#FsbZ@)ak4@x1^}k<^`+V@9EPh&cO?aN^Km6kwY_7(*QmoI06z(t7!Gp6KfgRQX^(LYF{Gd13KUI>Dt**r0V1gOIjH7eG^#TH3^iNT7)Hrd$+O@Et%%74&giDao&Y{-C_{)QMSi%1977Ff3vC3(|Br}3=1UYm5k745iFzh<bw6%wdJxG(2hGm><^E@%t)i5+ZP_ylmE|BZtnOxD@rkk_KewNd7zwXFvO&Onbny)|`7Sq|u5c3<Lj1+P4f!Vg9aU7PNdLQ0mTJADA*M!ZdAFM1VU$ka=FJ=BbqZrPxC=bLiVFwM-s9icmOgbUjB+RZKYAuS1HP^s!mHzP;6-v=Nu}Z<^G$AI9j_k8$hiL*55P3#T2<_`Ec{Y~*H8r=L72G@RB_pmoZTo`JzkI-N=;x5DMmpS{#QY+^<XieyH{T1BLpuie4|JU`sXwpRkFl(q<>_g@uQO;jex^XI&#Hmb-a;a)O!Vmco~t+asy!|V4VJX)WKDiVa6F&=vhGxD&NH|#OuGJk`%#>3d)Qyn0?z3(F$VGF<VlGR{(a)D-d!w!l;LON$AM?b-Q`C^t!U1&~%S=&!xsl@WS@oh#wMi6oqFRrI)E>EuG``Mf{15J=>p!?GI8}zVJy+8cw{!2=OvPi{fRxEGKb}&odk$CC0nmVQ0!)_;rBu{BhaQ;F_UfHa)jMLLcBIHlwNtfewsTTDgUzUsM$X{r1t{Kx|v&@$3lFoMb%@+KQlap@VBZN9xwP^G0u^J?fsn!G}u&6+aho>?;@yc%r(>N$Fbjuyomm1Cg$9V`~fJOoO^jU4-WR%W35%vYD|0$OD^nAV|`D&XA6&-jTBu!lMrr-#NR^N{#l+1Hd54(;P09P%H6ZR1B=z3B$59piC^dS8V*#G;vKeUv(<}!XeModCgA8_p`mbK9o26Kyzrj!LyEh>KS-1Q2Ja`S*K0=>L1g}{1IkMs=PHP|G}UN+X;{oOVEmk{j2tn1y@zg2#WqIj#`9EdD74sMUJBQ;8Bl97u|hOn}l%J#aJXUBX~TojHKwhoW;<ioENbR7C&y0i_BVK+ic=ftb9t+vDP_v&`aYL)>kS&Mz%4VfieFSB0RkoAqPerDhFCaWMG-GT@J=<MiFxN!(?HRaY7Md1`$3C6qun@If_6rTP0SZwp)-WX2J&5Smyxm%CDO1$;gOL-kEUKcM4B|d~R%Z=1IW0D91UiY@#s$5mX4tB{{50I^VNYHm)KNl8)nP10BijX|W-ev&jt6%V1rNAkDgC>(_bXtU*cWal<)F`v&!&FO0!0ZpM&YfjL90IYao-8PfTCogqT6gN%VM@dRMSk@4pYaiI%1<pG|-HkBYJ+;~1ibU$b+^Yj6UNNC7iE{KRf5z@#$!R$@Kk;(?8c0^9{c9I<bp=L!?%|D;SG}vI8Yy|&Ah;<?H=L@#mAgnnyNyaYFt<g@M8iH?+8FHY|9LTJ-Wyr5ShY$$LwG%4|D7}gaEm<8n?z6n;ZWLu~2rV5A?e*az*pN8+heAgBHKZ*sMDZXM)4qnVs#&TPA|pjhn}q5|5?e$Q$cFbi#9r9E{CFC#Lo_kBAEaklI^g>MEgA>#Xl7nCk-uqj-3YikW_Xz-E~IhPBE*Fd)@RQUy|@<zksprLPx^?@Dla%3VgxLo<XZVXZmx@)rqBi9e?(VWMyX+RG<VWk<0MsNv}$oWQd2$LPA1Y8p)ukb=xaL)FH+LuZv{38mK{MUpsep1x8(U`-m=i*P1q~J)bKzpABzwD4Eav01Zv2yXkVdqS4&os>xbiOB1OyR;S328Y%55cRCiFQZt`wY%GReXGZ+|6&+VqE)-s+&x=Ru`*r;z5m%?H&?>mk_lqw*%dR~__LuJEN*dOJXp^Wo~FN8>$D-ETxEn?d-Q1b49q>^-It6Bz%4O_4q4YsuQJH6uQ9TV*GjY*yLph^34&>DEn*M1TaKqrvOj4#ZGfR#>rB3d#Gt@Yep{?riNZ#y5m7Lh|Vf9~SBH6V2iXt;x<Z>R0cDJ*!XyXQa`L^F*Tc)#euK&z}e4^~ez)e?S0Tt8!;XO@NsfobN*NiagNnc3Q3B-Mo;31fu{6$e=}s4~>8;PIgI|BBepIs4ioWbI40wq(K-UJ33DoMw^ydH3w9olKBHw7wEQ24|dZfUPE~H$)wLEtp)L`@`;HodR#;PUQ%-hvcsc#tSVjJ3{JN=`GqJdL=RWfI|s*n1@hVzY===Nnsc0{=Q4Ib>WGID7x28aXADPj;{`mnXRWeRXfh0Q9vIp&0(JUIhsM7^S(R#^#6&rW!I?%&&DUkk&Q!8GgHFJhsh*z6B+FeV9eovk@{PjhMjC|09f8J1O0Kg(=n${f-A_N?FcHg+4BuO%zE8l53%-q1e#S(@Yn{C?;V2bvpE+;C5*AUF@*1_3-_5Wyt3I+<&&-0iEI~d=;1U>ha_qF-)fo6qq`=-b19b|ouZ@H+kzCUCnts<_++%^yy{9O8jQYdF?1?u03oG;Loh9QWJ`*weja<<{x6YoMbY|{#zItlIbr#jf(n!v^DIJKvXYBeTJoTgyPXuo=Qu06Gvl~oS_S#DF6fBGv);-C72(4rz+V}5h90nPG;Si88)F)X7m#QNd?LAXMlRm`z_PKDltwAx936NceQG&Yqk&@%^q2|UDi6N=iiM=NZ*1`y5=7u~J@=VmVbfQhq~F#T?k*xI7p!p%!A&dJWg+a8;o}Y}@|P{(Lm_PV%=l8c2&HgRQ+Q%H6@a}@LBQjv#$nfBB_Yx7fW~Jp8PKSh-?H3Ym#9B+A~C-j>VA_FFU+sO&3^}<VyyRGOF~b3pLO+3uChUMd}#4D5nK5(tbk)jSR{SIh&gR(u$8g?r6~{VG0{Pb{=t7R?M3)mL<zP*P0NpwhsZ5$51rGBQ&YR=36XTSaidLaOla)F5sOka1i|bH0({}*SuIkJ_H;IkuN)N0B71#mh`E`%bVudK1po7lj!tMVppzOf1z@Kerm^%bIV01eali4x8_TFWaQD>-i0oTUPj6^zaUHQ^<ksTUa)g;{ppNDRRC`PjJ=UB8vC2#-2;R}wuq}Tby+V~hT&Hk+<^#0FO;tmYoKEq@bX#|R=yzZ(sPI}uqryFWxfIX#Pv?#QR^(HroD0@nny8uhu4?*VpI|(ts-U$ShwlNt(>{iZX|_zY3a~7^!I#ji04<+|5sS#Y#nC(r(~^`|3{^?CifK(ax^3#>j2j8Z_c45JpU-H*f-J+jdItc==goev1a5h?*xs4a2)z-@f%MAJs=|UiN|Ot)-NuTI)!TM@LrnaZW{G<)F}KQpro%|yN$*)>{`_=cWHnSRXDthTnDpn8XY9yFT#>S7OaBnU3Jh|@8P{muonAQ?N?`{dkvy^nH+p7E1Jz<n5FACM(j5IF*4<Lx7NuXexF04#w)a>zfj><6Ujb;o;C}mnp<W0{UORXax?ZB!WuG8`kAXrwvXLIepNkVQDVLOt*c1j~_f2t%0S*r#kY}*yg%VWGFUr`RX?}B2Q!{GPD9)Igc5zRtq)3JoL7@r)z*qLxSvA4pm`()jDB#tADK??+-^_5R2djtCP)l?U-O7xP*^3vV<Q9M6t3Bn6>y>{8%iyD<<~Rura9Ai>MY%O^;V!rQ3MirYYf$wo+|nOw540x22_3h*GNc2k@qxHCj`@~Nc9c8XvwIq+Y`)rwLpu}#-#?X5aa}Z_)M*<!OhtrV?-M@5Jx(goKE{dnf~(rXhm2>ifI1UC8cE11<{#f}B2{E}KAi0CobU_DXl)#Je^W)LY>p1NkcW=oe}w_=q3k`-+A<G$0^MSbR?8Yn=QT*OR3~ha&1N3my-LQ#yb@H#{9|<yTH?7rv_ZELI26i~M~1E-+OO`jXYFM$DUi2JDFL(5H(sH&*&x*BNgna|D7M5c`C2%QMjS*J8KIAeTyYRKM!UI{1piz8Ds}($Z9!c;HC^_CR!3}Wjn7K)*XASUaXQSj(Ybb!7@?E|wZe5-T*A#luq5<7C5HE`lW<X@BMRv$s}7PZAibPp*v-QQ!9NeUP)uCGl9^IM22ouL$aUD@P?LrBQeM#Cc62D4imARNezy5A*N{3Ts5TY|W^y?C`CPF_1BgbNT)=n<f7*))dmce|6J&UH^b(RVS7f~?!)D`U{|b{r$y{3UHU$CY0f(r1`R46IQ1`&tp6gW#?HsKELMZcqt%Kkpjdx0el^c&-1X3YIL3LBTT(zI*6N<*iahRMx&bQ%q@Epc3+p($NsFqkC6_Md@A88AGtBfoWR!u2eAQX4I$svm!04MB6fIc6Ny+)R~@HjSwbZJQD!5OW(AwBwSy539KYTEC6l?i%b6<kNV^0OB>c3{Els-VSV$8R}Rb3?JFb>#IJDm23j*zkT(Rga^Yt9Fd8j>Hq-P1pXNr47V9iIKJ;gFf_e2+J=55jes0E&ri*)R!Qlz<BU(O0L4>jX@pI8G99C7vS*!avr)C$Gy&?l!sMPr|WKiM+NqPaX2u#RM&-?U^8|W?-U-}87^(oh~iT?t|R*Eaf`bSP#AxQfsVmw2xIG&9w8U4_bm#S9z@`~ek(!IOpJQs<OrB?L}!LoaGt^vKb`phn*h(Z+T#fiWdkR#p5e00-U9be^c^O95_DuUD#}MAxm}NJD5fu;1h7n0yuHlWBl6i_K7leB0TXrNB50~orX?vIaD5KXf(&SmlsRP30j>6PtWA7O7(#M(wX2~=>>3~n9!}=M)5r6#;EPDAIwxLo)a#_#(Y13k5eKV1L@~~7C;mYaNW0VI*xv81aOgy(X^dSw=<SX;#uG_ih-%U2I}r>iKDT@{kHUy<O+YeJ99*;g_UkR!G1sV0x4NkNC)gn3b0{wy;Tx#LKoQNW*LlH}l{I?6plBG9tlDpdN<i@yo)IsKEO*18H#y0uYun-s38S7Ry+}ZAc$}1-)6yATqbT~07p3KIOM8NJ=;+&dDKaVTJ3Fs1+yZ>Bb|o#dcS8|3&QUSN;&>6<NJAA2!gc_AgJB0XDKf-?XK#g(XqkDiVjAKzH5mIDGXhM9he~;$DPVZ%Rfh4ZSf{Tg;i<7U$hK23aI{jxD-DB&$xs{DpaxY%k)UV*7S3UPOCte&o)R-B7^IQcQ!D)o105S01mFs*nw|sTY91FBURloKek>&*^ZaDUb0c7i%OFMxlea|)ILBmG@Jw2-WxX0EOP(^*W;<iZ<m_{*VWFpj1Q(X8vs0&qiDDp9bA6EVjRrPZM?>Aw_Z0|PoTS-w&L<Qrkrf&nm+AW_(!rkcytzr)TOeZV%+k|4MjoojjV}=7P*4;IZ+J$S!@*C)!rKnlGpV=V?oj<~Xt33E{-7D<w-$38$+))5r9F>t&%&WN6p;=R<^0QxtRKqiY`EpO`!e{m%r=nCCe!#0)+37VY2NVX)<qvyGi~A%aazq1E5s_w2g0X{+Kka9@`r&xI)r9ZSJ)I$j@=~895=OHj?G#PPMditX)7ym!7PR8l46dwl?3r`a6lbRT5>-zVK9G*%U<eG(bm#PnIK6T$n)Kz@zNbJByjJUn_<s)VP2&uTS4n$FMv!`g9#oI&ngpJW}-P~8W<UEZj0cu>20H=9(M`*QZq00pZ5oEqLD$6{^}OV|JD2llZGrcZy8Q>R?!Ou5G7M?C07fHor0NqQ=y5<(QdB|!h)5A3QKe}Z{pcy2AoLN**TrJWy+NxXPj?zMB!N-W`j)yE;LZ>(crik7~U8k6}q$>4pY~80?9Q0+O}n-f@ST+LV-hSlLV>bvu@&n(<lmPO@05Dm=}QF2Q+K*XV`%!lKAu+UTX59?i%OWf}R#7kkJQHL5b0_t#zR6x!NEOl=mbKHMXJHznEUgMxfaNmJ0-+d=>@_nvJr{MuJO2cmQCtBEMaB(%~90U>!O73b11}@Vs&V^_hFI4=Ppar9<86n5EU>jz}9xW3*lG*DWjGAIS^ki2)=kCwuaFuNK%ou5AHJXj#R8$$J68p%cj<_(+tmJ`(k|q)0K`xIrH5nm}(N%3B5QB*_K$j~-KOP!zGVCmRieosAwo-{3Nd7@v{p_Y$Mw?>iC0WAn{+5lw!1hY~wSG-2+UD4l@{d7BcE9FN`%Gw7QMJ`xYu__hzZpgB+X`_kKOO^$W#2D1A?h%Nu!B^J7AQK`sU4P!-Yr;xu;^9<P{dxxL}pEzvgI@>gD(_jqWvs$AbTUutaYHw0--OqyFZ8s|)1OWNST7gN)q5vSX3DL7gPeyB);I<Y-<FpK=3U^ueMu5h`_VXj3TD<FDGGGrckhg(3rvj_lF(H@<L>j6Vx+K5EV(6!&F<WfvnYFqS*g9wq1klFO4;4*c^U%Y>*pHeI&HmpjzGAf^pS^Eg!PjPSDArAa>_Nj^M%Vs0*lqGHwqqQ)iSj^JPCtxzY8;~n(zRFBN-_|fxLCD21MVT_jGSTU0R%EpdAb-Lw~y_}mm8>Gku5ZOgl^VG^9~y{Lb_+l()rFvx|KhtwS}O>Si?|0C|m56CO>3nYAT~&?^=^a>PppB2lX7pyPu`}*FpIr_qesGhpQx)D%n_9a797a`Y0yGx=WQj6&dJEpYH3PW5e+wKpX0JP+kb*c8>81ia;iKFBS-1vG<i|M!M;8B?k~DS*UPGmM$Z=d;&M(;e<+wykYjHO>1GVEnOMU=4rzX2mqV)Hb+I}7$miozWV1byfwX?FEx)l!qCQHv4vvkW_35?9qmBha`nnbVe74LSRFlmD@?-km`7iihDU~kn#Dj7T1%$%$GA5vGD%W$avy5m*UPi?$m@SBPTt0kve?QrRFXq-0@yDNXmWF$xa};eb4-kH31@wTgB>B11ku((hMXcNDxmo#NsbaEKJfHFN42!D(vU=4GVE7d7oBz;3G;z*j3S!=*X}hGSS6u|I)q%4mIFcby<VOBQg6;-bX1?3UX+nov3*(ITx0H}{q7v9qb14px@^~8^aBAtFg@zsG;GbYk6%Wk3_vgSqyjx?6+->CI`q<$?VTcSMnp%Nv1nqz(~Tfqb4^HSV%dL(Hrx<KsGT_Qr_ytadb0ZA?j6Nbt9I@PhX>T~^^i3nui`<4hpoHxy%TbN_2TG+(L*dXiE+2zPv9mtgbEjZ5iN3$#8!dXuIhHOo`;gs<H#VsB({5nG==oNC)By~T9b&}I>Z9{K-|M)<oN1h5;iwMLXvpzK2tFg+SWh3XiJs%p9de_`f7sL{KkVlYSTSjPu7kVPeKf8CP6*QP!=dLpMr<Wo3ZRa-`$Xt(OCHPF*7Fpw)dmHu6eo`4Y9Fg4Fi1f(he-#tkX5P6N(^YM!Q9?Y8$Qz$$CMD3u(=p4BMrr8`L^(%Onu%wh8G!58#e55@`WZjC(L(by*Gq{RuGH@9>n}65(SXoL=+NPf>4!X7`CGJSwto8K&bbD;V$_He*1clpu>OJG(2n<uveMHy0O1;~=?*h_%IfS0s6v$&0q~zhc)%`8{Zgk0OjH*M8cj6U|eAyyBd)iXMmsY0U43`n4>Z>#h#698@Uf#bl(Uh$3uv@<=^GHG7aF71xj!dixjY830(mz-2r{%0AgEIC#S58S9gjZ0^HtmN}7wtI{ILhgE))Z@~od6?Los#J7(96VzT^*a10>>qt@{a72a~IQdP)J_i%}pgfvE$92~T)BY5*^NDFM#>fHC+;JXd%CK=(Re<+nT4jlBPAU`}v+>MmK(P|x*?+|<+hd&A{mH?_kJ5!s;~#riDF~@!h>YTLrH92g1X+#|9!{XO2C*|d@i;a%z5Bx;1+219csxv36jcX!q=EurJnhMd730gA=QzJuGxr%qq#H!4brRzjp;d0rlD`YOPq=8@=+WD2Aff3lEwDVar08lo!W1-*hcmU*w76mh;X3n0HfFvxeHEM5W?l*=^%!J%xVyA)C1_8$6`*3^f)p(rb6I*E)zy4LOiDO)VmGxYdt*MPmLftV=n7)bcTRX}P!R)&Yo#mD7IFn<)!mM<&6L|cvtk)-%(tLSD)({R!U_I*RuM{Hgiqn*Dx^mXO{QIBbX$lBZ{@9}fSl8>oM}<}Udg(a5NwBg+o@#lONTIZNJ7%9z}FZOT7f6mw5^k<63vZ;YT!k8C-l@(1KE3nS4}^?`L^nXAPP2aK6Ag(%*AHqLTV;Bvb(^Lxm&i2#*hOlBC4G{qFi5N(r@Y;ye1w{AC_;IkU5u#)p@fl3sfpJnIY#X0R7@^4r_Ozr$VFh`k2nM25xDZ>0d>UUW)W#Wd2GBDc%8vC~2(@C2Nb`*_%9Lo`dUx7DQMlK$TRr-;I`(HiNU6J^CMflIxBhl}I?NuJ7959L_?Kh6wN%paw1TR3QK*5%eX9VU}O<t6a;|3#*RZ1st6yV=b1`vrtSH-i+ljz=`qHIS_Y^E0&qT&_bj@hc-vK_?*+;Yehw1a2p?BK@9K!|5*hN+F#(>8w=!knpJOcpo1F;ed<^z*Gv19<RbIL-K9?nr~c?aFD~5-;~mNTi5#+5>>}Pnr;Qt}CEA=_f4;UJhKvN{`XFuRHBT&pW3}HLWZ?;X&R7puHis&TEbe=&;vRY;0-OxeC4Nev$EF00Vi)|#30B43k8k)RaMlL5V3q-|KWn`f<y_EC#ak4G$4mpUHZdA+Hp9q-jEPY>5ga+zdFu7ou!$`CUF(0q_hM58xP1;9PRMx=vrn_&^R(V4bB|0o*i`}qBy_s6!-z{wa$nFbeu_dHT9bVj81PfSx>Xw2#m=S~|Ixc8yuGunRnPb=(gEz}9?}QTS|=@ML_Yz>qKo?&fWLJT-D<ZpB1~*Ykm=k5&M=H##GY;)a$5kSOGF#jTAgB~c#3fNl0NI&-8wgXfMnX`z$&6|TK>4v$;+vI%v>OTW5D0n+O)9jw%-{Qx>XODSZgzDWA?vdRhK$72k1A$fn0YQ7J@71-lsMLKOU}JauZ{6Ot^9LG%_j0VJ}3cXYE|u<r!$gM~;mm2~Mm9aNG=Q9%dg!IlJlN6j+-tx<ktm03>OJ;#6i?;Hn1#H59~qqO+M}ZODJ5*P7_m?o!Z1w!JH=Bzy~#HEPR~F!n^*+jiLeR%wH{37$HQlX%T97EX-J%WTos&#<xRfweMUIEJ;)O8w3JxJa`5oQHjmv<Vz(Bm>!g<oF+6=VfS0E>%FqNy{>La5wr65-*GlEz6$MQ8d8-rnW$?tE{g9B7F$i9I`8b2?&MGF*X{}als$d-07gk{KO^|YV%^!Af(6#W#wK>Bemp8&W>$R2Ii%yOdkD4)Cwf?beo8m*o!o7n7%Zvjx{F<ebTx)9~@0F^xz90NmD`5t-f$Q#c0?TPA>mHK;mXGgyk>@m$x`Y#@Asx;aPRCd`&aS8|bFILAVI;;6sFJ2{(<Wfq<g;Vzy=aI<m_kwx$3`$i)3Vxi+OHP?{qIj+bn6%|baGhxy&2gr+9N`Q|4Tb!9?6EoK8@M!UOop+nwtweTcOR^V^VE^$YAo`Tnu$P$ze0-a~Tp}I3hFMK1>RYs8ra~ep>AVWIeA#H%ITIjOirEv0O0m}!mDTLdhsKr&fFxn^6|MiJNbK}gPE@UApL_l7l@z&D_$GlS;CW|gJ3_K&GAUW$1ZdOz1tEi44)p7!JqJke+SZHEKA#lu22?li1AY~$qRF1-wVEyNefPhXqbb`ds3nyPQR{(KR5)iVGkF4Y22u9{%rCm0a_^YYS215*v<LS0m58hY>6}4Oyy{<E?mB!F#WuIoH4<NvX_ueW(bMBuurd5W2Gf}ya`c5ri9SyUK0J2hPZW#6Z?z&m-9?Nc}T*d<>jtUG1$ZKwFM5aFWxN?yl2QhF_zzJQQkx+NZ)98%V3dXB2@=PzLj2sxcm$CtN&zP3l2+ElW-;sk5B!_}{*0+rXcJhEOLWQw6AdLzRefod04R&X$pwR8sU<>*K5DAn`nY)rn;{P}b!f;0;+fo0Aj|3><n1f*H`g?5LZ^Ee{U*s@NZ)SyFjz&415uBeI-~i)fQu(&Gl3$B+&5t^N>G4C|EWe_SK|eH3lV0i$Vjcar4jim_%y1PcUJE;vQQxvjp0Q|j8x%9UnOv^QLrn3P8LHGWC5C<=yw3gG^9wE}5R6l1MP7eF>5Z~ChsGa^QcL#dHxpEJEjdU>C`_xzis7By9y&n)tj0IF;+95EE}A)rUEehgm^4l==lVB)(EO$oQ07~{L+f@hKKDy)=(etv@jB-WGoi!;m9Ve{I0c>n(uK^`ZRPdJmHu<;tGByn#)D_+U7WmTCzrdPND;iHWc@~Bk%fJZvhPc|1c-C^R6%&4GmbTSPW4-V&%QuaLPv0#F?H@^y<(OZ6P5BvlU_^$D$TMlQ|gu(C;1k-&KSia;xsNsRWUyxBg3Vz7N|0$+kuMjv+K~ycA^R!?Jka{717}#k!{6hB2}x8Oo;|Z`MkpvldqI5z-bv-d?~|G7gjlWD!MVu1p|dSPDP9l{MRqvHbr4g>cDIYam&1uCwZe`*>>ew;aV+xhA6rfB}HA6oFeKtiL@SVevE0Oc)j7P;#wx-gs*~mucTu3ZIM(7tn~?^hXDj!1G@SIEJE;1hNulJl0^eajyt}ly72pSN8FD1N9+yI2lRmI6FN2xCT0ZYCVY?J>}x+!LfE}iCYh2ddlLbx`@yg{JXll+r~<VD)&iF39I<Cn9NnbYa&XnxbG(vr*m$)VIU?whSCzk&;jHy0r66*b#nvP-winBknj@G~g=D&@s<uD3BD)Jamh{2p3IZT$q<eAEzYOQHaT`2^)5EDCO`8Ur%`_wZmt2LY0@4U~Q4UmPb505z7!?KXaX1Vx95M>v9Ap-3CKk)IY+eAcwE_VoZ}wPR6lEGXz_4(cR48n5F6IWssunX;M@`rlI!b}tuneOznaE)l+e#DBESL+Tb-oeJ6u~MCX4{Oeda~Mn%ux1R&4&7{kAww_iWz#c{r^E2dG(cFAME#H%&@>%pGx`uz5DK3nqN6uqOSY4Q(k=9al#aKk|JAbCARXaM`p=ykwi*c)G~=JpTFCq%5RR!(kU`ViKX)DDxpM$6-igx-GdHJD34XbZb^*V(z5HY5h^9Bl)#4m3^}^j%5#1`kw}Y#@{m%IkXgppeRb{@O22m*`B(CHCBE*nOj=4D<m)Ts{r1SOS(hg)iLyeGIB=!aB2jOakRwZrJ9tGt7ytdPK2>$>?xKY9l1NdD%da>?g|B4=MksN1ci(6C6-kst2W4$m_~bvuClo0qyHLG#B8io#EIT@P<*D0#9=lz$kYsYixV=xGgh}){$^^p#qxh4!PR#|0gwl3-U_O9_qzPGzA=*~r2-tGQShOB8l1gk!A1k^-N!MD_#F(pJ)JP*!*`{hWI8DDwtx4Hyuuw#Xx^Fu%XNK;zc5q^oWDM1E)=V}tmkbDrK^F}2+l7l<Ob6DUKN0RAFe(^K&}Patr&(>A+N@|RB7<r-F;USa2#FKvswRfE91{hO=?EZzXff@L4XRqabAm35sg3ZmrA>jNVR}-aSYKTtW?-#zb72wZ#x*Vka$%W?F$=aVGMG)XmNI6$<a2X^gi4<$-ndmqhug=0&|h-@zZQM-D(uB8<IuM?YE-`N$TW0JjeB5Ggf~t7R3HOkA^5}yXt;+25-@FjKGR2oEyk=~E*~$(NvvssbYZdaE|ma+x?2~}-se_Fro5O|Xa7`s=5K%O9p5fx$ovImDAsP8j;l2lstJm&VPasXl2MqZ&T4fJ8(0__4u`YZP+&Nm?#Se`=u4r>6x+PM7kIJ4+bu))tZ+k%-(Qdb3r#>@J96fe>GvAKVQj&A6D3^&3G7u^k02KaTnxsH#JcIKX?8PDi7QyMis~g678X={&O^FZ0=BJTMz(@QRA>+Os2U>Dgx^O=e9q%>2_&p1de)M#u1?rue$V6aNEnL7der<_)Q3@yS=Cj$N=*;j(8{7w(m9I^7joBOY$uE8J;}7_W)>fVQPH8B+OuP)sL+ru6{YIFV{qFf7>1MZ=J>FATG|boipiDRp;oIv{Y0%bIpcVu#a0zj8`YXR8ns#l`i=-sR9ou9uB)}Fs@2iC<Av?kG{K6}bfQI3+}OSMD<!)N)TTlJHC2(fUbofrXHdu}4$5s-TeE5#FWNNO{Pq4#YM?T*Eru1x=HgWh<cs>>*K}K}su*cK*Ltc?T}Y9(x~=bvi^y6Y)mrXiYM;6Ba2{~1h%L4_CTujR_3I)VGg_dDeb|Sz_#>mLCJ=|?7(7HosIcHrVZp)i@_IXdzJLzh?z>$H%<C3Z48U3X)JCv69dNonH3|Xo5ZwCq5N~8DMvo$1y**L7;^TI#>G+C}{r5jdNKCxZ$rx&GUKS-^sOL2`>Eo`1Xk?-mg$W755^D74tj{$nfbc&vR|e4OD407x_}%YY(WS4GR!<Z(<0(mtt+XO3k|d8O(tOO12@*Qfl;%VMvseNUnP+Ge{UnMNT?9hP2p2jJ@7j9WMld3bjm3kvTUQ0{!J$G&wZ@5XQpRSpkvbzWUF{BYr_<S>Ha4W?md4Z}-B%5lCD=%a<}^RnduYIf=G17@!v@R92thR900!y60vLn=4RGK92uwDSK&B)DWJX{Q8&v}UG$^6nXJ3qWVvHZxikQ{EoL9Dx2UCLj4h&LQ?*$5EU}?8UAR;D;uSG%^7&C5>5x}q-S8Q1{i)F}cLN`V}H+&1OW|!SOVg=zr^;w5ef5m2<6)W}<5^ph?cob)WJ1Lo6{|dbrsS0VWM`H$=!DWrc)9NN9nrO^oQ#HnvMMsB|G$O0Evl{zhl>|tlO-L{hYqnNZZDai=jsYY*SW^+zH%<iPArT<~lCV{TgaqSeSlv1uCcA1?Gt8#8H3LT<fWe}kJGfHnh}`CSCBG&C(N>0q4YVPtb8K*Ie2c6Mks7OXSL3@@fCcpTrE3k)!FQb%H*UKp7lY*t(^D1s#s0~OV#+3+Tro>>8$R+;sI6fb3&fZwLA#A8OcY;luo(*V#6<R;PUqdz7wJ6zTyeXjV{%@R{7Xx-$^%J*Iisj*SlfWD3bvv{q<(U<*?5+=1g&Sf5HiDVj?TWjuI+j?i;~}WWpsb=`E&UF-t!3AIqu5UxTuYZL1Kc@ZZme3rb*YK5UGw?eHOE3-adXlaYe=*A;NpBY}X^S7WcmH!+y!$`^5#(hYv^~2*CqZPec+YF$pHEXer=4=tLY*vlRgdKp+61aET~DAd>{NAj^X0GCw-ZTS^p1)T%x%)XYq3wF<%@>xC}WZ16;I*Ba)>Wla?6C4d2mao_@sJv>M_kfsL<TlLl0rNPHKYPA?e?lO5e9Ujh%E_}JP%jySW%FR84&5Tw}*MU_;#Kd5vsq--{MaIR`sW8u?n3x+gbYV^m_s}%V&|1ToYKyT}0si_WFI3p?UB0*6?eam65_){>+_Bds?Ec8CZ~yVi=#kYQZ_C}+_Zsf&_qx7s;m7CCJt~aKVWG3_?d-1o`W~(?|L(i|x6UoupZxvbmmj<1bJ*^$&o5i9t}})-<i{Kp;(B~A#*fbXmcRQYTaWw^D!=?ye&74uk-a5L{TQ3$gYX@?T=vzslKDxwtiB3?z<&22^2L46nVbDtGW$R162gBCCDdPy>@Z4g=uxh}jl1tH!*vV2pM3tHjIZiaSvJFsQpRo85DF|GeE7>C6a7)Pzl`j<6YBUrG6<hs{r)IrLwE3?{BH^M^`*mYE!E*$pwBlx*fFw&yt~Wf_in2?otlpLppX22&Ke!Ob&0Xi%}$%zP`=Y-5{W=*4<0mZIM{FyVOS6-ZNbFm!f>33>}>$S$fqLejt-^~^4Ms|U<5E^{{b0<CxHa#$xI9qWcq@^M7N|DMz!XXCMMR4EJptrk(j9UY4d@D0V@v%*L9w?q8YW%!Za$Pt)?!LoZFHt*1<X|%!FwZOG8={1P1|u0qe)Ui#>)Ehb)8d7xHrUt-JAEIrQ3jUy!h6W!`OjB4t)#8R_xP346dc9K^_;oDnDt0wuELAW<o)2C#T`20-z8{{8ITZ!NDAzGD3xnVDB@5&$thm?oftVE9au^!1JI%p`H6!WZMewu5|4fjp6vj+TBHuBwdn{v}R%`u=@L>v>fzt~fk?u{(mSRga|*Z6Vr1m_9BHX`HXk-S`Pl7|xht#+I^7Ys>366*qIP{#6nbr?peRAZt1g>8c5z*7-2B_R*Lks6cIkBo9^q#t)Ht{m<McJhQVpF^@EgI2?B2a5SZisPs2kwvqq@paA1w030Ba38dj@FcQhKFizAxB!Wm(iq6Gou{uZ=Ln?@c7;%6Z0~ini0vMT11Au<e_HZ+5KU-x<{BDeN1BEix8)mPW072AnZ|{vwtkF_H=<cr;R<t6Kdv~M<Sme+QY3oo7WBYM!HqiW~ZV0p1v@OC5w6V(Mm6doQ5Clk0V|^(x{GD7T6(J~FTK)>a$+0q=6C2EFmAa2ueDKuoC%r+(V?QfO`?^Pr9O?yO=EQU>yZkTgl4(a~u#ko~O}2H-E-SUN=l+vex|!W5#a|pPBsGD(prVpO4cyd4ne+yejr38Mr3uZH5bCTSq%;UCs|kBk_;IuMYB_?_I_Cz41?Kg;t&lo*0b{D(0)VZ3Hqii{`VT^>HPvE5N2Admkk{?tawpJ!*q*4G0bVM)UBFZ?>Y|so3Sj^wKc2cIPV28SbME$kq`%mw0}8r*abDY6R|#S(xat?1GqPLK%Kv`1P;|6cdomEHBm+X%G%#obATeit1+6LaL|c0<LlRW;LrGf$Q!%G95qKbHZRO`F!DekI@|1{Y+vcU$Cfp^owG?nAG(@Yc`)bDKA!CYx`hj}~<S~&p8AWo;Hp84D+O287rrG;*rdy5}C%taGNaOmsUo5eX7g$xpwZEw1G08U_2@TEP{rPbX-7RXmlPBoqMl>7hEGXUa%8pX@C#9IBCyd{lvsIqAqD*g{9Xl<A6>mS6Ke7;`@;71UY?kZS-6rr`{|<NJ?$8+V0LqvyIOF|MF&PB|PxwT`<0S>T_Fg^%BJA)$qBJ|ZIqXMVZW{s)Tm>VVi`@v3unQKfwy_FN24V18z0lQWKKY`%#iu{r9*Pz7q})F{a+1mN3c&n9rzqP~r!M!XcSM={cbO=vbTQuy2b)Tz*8b?|f`6krrk}S@;Tn5_BPCdCPo<X7HttmAtZA$AVW<|4x}y6UaD!ydZ%NYo4_i1fDslbfaU6KP``tCPk;)&KdJJ&oU6H!_9n=*^qT4;*x@|(43J(<_u3USuLE-9_Uuw-uEMP8U4S(_b_eI1)7OkqMDq6oI!ILAlQ1ArVV(E>fMg1E7Cr)pP2!n35%Ls<|XAr}DSHDnB;7Eu5+7{PpMSZUHq}i>%dI+vmIf(E~UeYL`NH%U5eSP$NR4B?1z$aA2eIMfFNF6z~8u#Vtaj+D(hxup>@Bo0L!HCIvGr%ec+~z7gqJ5OpqVg)-p4Ag<Lb$BS#;7dBJBcB({(9BxIBqE(R#_48Ns;vCou1@k?C;y!Rd|C=6*^TA0pcJDhoNm2jnJ9{QV@uyR55c|vNIxQ!BE@6D<KvUTb7ud>!RSP-|qaC^`>bAKOnyFwR+T#Z}6!HngRiNXbS=v17frcRW8`>3+Ct<L-prc1R)TI98Tz%h~gwgR2l9KooYB<TX;XEOg|;lbHxuCAd7?0KY-vwXd_Cjcxxa9j0lWC7bGL{>uX;r`jYal3z$*Efs+YLjUvf7?3<X4KBa(}Lyba%vi-z(mS$WjDjZ|V`z@#D7?$TqbPS>E-?D8yE$Y||AlPG%zq9sD@@ypK-4sSAXMY-7-RL6=58J(@3sMJeM6r(K%a#+g!U35JfXmF(I&NiSQ={88PsX7yUbE$c8rN7SlIa2iA3zZI{*@ysbP=sSQ}5Uui<=GpB(@^~YI(Gr+U_#|P0O7=FTmEGBP4p}Ik``kLcqI@E-#*pNi!c`Z=z;XLOyZAQ;T|6@NPkJ1GU*!v5mg60zr>9zl$^={B5UMN)tiOchxkq{yX|SknVg^!RsOp3Op>IHO@M99JL6bV@jLP*$8F2fRuD0S$QZ;VAdFom~rtcwZehz<&0+W%LGLH$5beGoudbi+$zOew%S<iO3N@vN8jU^>=K#v^=g|4m;#RmK1pgvFZX^S?BY3-67<iY?GGLp4I&EDAs%3?b<LOl^!&RuzYb#a%}pe%S!0;m+?wrCBrS{e-L3wK4+%U5z=x?a7gTBldspina|WVRtBZnk{9H?d2K7+uT?jwJ><b3JA0?biyD*1*i-suwr!OD@n&`=oKu#z-gVO8JEy(8a1~6_XDkh}c)iEUW;)V|ut{f8Up&t&Y7qVjP+@tM>x~}vUB}tLr<lgo6CKtyU{SOl<V=y}Y9cMjuol@RMd%$549B?8!^t5ymFOrXKxKx^qNA-~9xLBRRgIBp0YypWA1y^2Jl_)u!;)9R_TQSlQGuYGhS07_xPjg$L;S0wR59jYpXjy;ZNK+ZM7d3_#Bd)p0c_4KD&J$DJp8zm9y-RxnP3<zl(-t)OZYu|SQK7@bgETyKZB}>syCXx(IP(*DwaWR=rp6GmzJsFrVHdzNq;rf9ZuK);AIE(GJ#I3c$I95}yUv~}*~@FExc%i4!v;?Q)^opdRt}ke=sV>8bj3R&=7s95WeS@sv~Ph%pL406pLCmetn=dlHNe&a_0zY%22)YWXY`wq)pnlaqjU;(CT(JO?~z-<;l&KJm<{+_)GMp`6E^$&g8e&qy8_r1y5apvwFjP{Ng~ybEs{~&%eU2$B~`ERl9Hb8x7}YQ7KuS$NUXXs7EpW#?Ty`G=T=xNrAD$kvfKM>b@A>;f<(Hv$<OuLks}4<?5P~l&45i{xURGw_}{3tSDKpkAfnqRQMGCT7Y-y>YRiTdHS*Z`(t^#5wCum_F@GtPtZo@3j>1Nl9kwY~S3McC5Uhlq@&Cr0(K}J;i4-eUz_V|byDUA6oTVQRT~OlQz7u7Bhri;5zll~dqrV&7Zy<AK4X2kWuEO*S+>~A@fQP0Z=L<mjl9%0?ChL3>k`pn_sm*xZ#v38iO}WMe^IRK>0r)mic8aixYyqC05fl6t>qP@Fg>8*)%L^W4qLqL#0*apd?kZ*N_Npo9Mg%S8VP~mDp}vQ&p-QV-aYwm=QWq;!hN8UdJaiX|%!hUmJ-0zA{sfyIG@rM}L4tEG2Bam{Belk7Vv&9AHe0`8vr~u&FsPGQ7TuPM_&2m9kE1i7Y64XtME&|J8JgF(kg%m+_ob12=}TOggb?ZQ@dC0q#qbf%v_2THDAX2$n60?`8D!L#g2fM`EUAb~MBPlAV}<ZYG1?5<oiqx{azs-CosO(NFD_m+Eh7xgZ%un!6yW_5m71Ho8D`u6yv=!y(0KR0szO4*p(9{OY>Kyx$(c>QKxzu66~xTxxPc~^$Oj}(`S?_N3>?#HG^&4cCBnINwy2R&W~=z$C_Ek!Cu%jDK4FB&Dt!-v_AFx7jAOy$=YL^eamo!=@8=}gIA`!yBlG|S?LJHL*MEtEBDPqkTLefN$z#NZXz^ln2<&Q5sHj&+3Zi9iMvwhr__5%$R1%(@gEX8IVli%Vw1;c6bl1)HtBmArmc@R{uZ^xEjumrJJCEiq(sg5Avc^E?0B;@TuW;BbavPYJPzoVgFEMqLYp2?60zH$VV1!jcI-bAZH334U&HAt}6i;u^a?_~JRNJ6l0ei8a>GzuhwXYzK7O(ZnQkka{+}WUud|SPQB>PU<ev>3$3|sazY?Ou==5(9Yg5hv{(~I^H5u2)!88%io!~Wd@4oEySQ~(hPqK18y{`oJooWK%G;iQRu;aUl|OvT#d$tWe|{yU7fXIgA*<OfAB{nx0XT414AKM43k;k!GibH8jri_JH9iZ%muNZo8Cm85G$M{zrob}8d#q%OQQjOwA<%vyV3OTyG+yyLhjO(YxH*hE>9UTXE|)frWRMx8$$7~;A||7+Y)7kSoH<%BYpjK*XFIW?7;bPlIRzUne>*XdFl#{&F<Qv-tV$*A!#!U$oOPgr0ml_3~+=-X{zj^yb@FZZPhMt(7MukT6f>_sajAZLk=N@H8j?fyMd-CN)}(DdNB{8r-1MCz=Y&`juz49R!$*JtL;xWXCY;b<OXhV-Ptp>jB&qh&H2cl%a`puQlBB+KeaiS2A^ASZcgR>lxXFX#dlvc|`*`X7eJI0JtJ(ELW6)t%sO2st&~_+63QowE3RGKp?}9`tDnFeQKb7e>Wtw$*Sfi`*ypP=#I`5oiBFB2EO%bW6(gFfJ{rr14lK?znt~fBR+d3|Q^yDavOet-<?T(w{ldXMU97?dy8S!F$iy*JHeW^d2YT?HhLW_6afe_C*W-NA;Vk9fUWfbz<5Z5l<*m3e-1<G=4mD>OLyv7KbHHc`Jj3f5UG+xZN7p;UTJGm({35Q0Q8R61=34K9S3=IG^h-bt~>Pw>UqdPr=c8`gG311;c|ubs>FfBm!K9C`-XwS;3sm(Y2v#l5M^R=e)fhUZ}dwXi~c2rk;qHz$?^wYJk9`v3?nYRI`IF8?dIL!eMA97e_uf_z8?d*qoxe@#`@r1^XB~8FcfZ5F>YM=J@+kYJEY!|A|jhZCIqjO#t;M$s;~vgvj#x%!yJlu*oW-13e};SXzJ{6Ud}qquQa2=RR&dZ-@C%Hi6nQWcFkWYs1Qh(gI>WW;C%EYNDbM5MZm;K#K%4HQj=Mut{a(b9}V5L6CVnVDe2C3S$KPs??+AjuvUyBq}-HBNb_mlHB{nvzf8EGd#c|Se@hrqeY0E4}4yg{1FAcLe90h0GuJ4^cjBW%MFmo@{@j6>AD=G>&=>$Z}{Q%A+Vf494F7CmWUec<Mpns&b#af)Ob#GBtxbQdH&wfdEloBkh<Y0X#kwlh!y?i!5VZ_8l8!H$Rj?c&q-5Y1DJ~sg$%@a5*p;FrQt|)qg8avN$8@2f0XnMVT>ehgmkmlBI@RUG>v&3YpxSKI(2|14_JVsF8r2I8mTKEkAa|&CJMn(Cf=N>LV&DwMK^|Ee+&r~SQpJ5#tKFK)lsd6B5?qvN<WxaG6+@3Y*`0)@L^(RI_9{8hdIX^xIBI3f?Rq)&MtP2>$I~mw2bhl&sZL7Br|^GdF3BsCkGIcEN>&ET}(J~C=ieY1bR%K4TC-;z3z#;gnk8FAiy_+QV|`j4u*e)nnS{W4n7<66|_=@V^$IV1dK3hVJK@e=r5EtGoVurGN7=HM6X;ms{V;ggw-}VL<6{owM>N}R5CKEi)ly(&nqeKL@gSo{`cl&Oe-XsOuJ;EAeJukUBj(0c5HiJB6y@js_j?0*b5dXLb|q75ZkD3B}>0A{DX<^qp9wP52DTVB$u?sbBa!anyO94?77+02m%h6c){X@;EY(B+=-^km1{??s`?*<TZ@aZAe<E^RelMmD6GK7>}n!DGTVw-2W)p_>Ygu%pt?C4Jpl~`;8o*hdYGVhBA3JtdI;TP+rJ6j94L~{uuLM9+0TB|W`LKH-VanX?BtmsX8ZFz6pm7K&i^si<4xR%j+FvJ#xgP4a+G@!Gf~V6|G34G$%sMD>%Q|dR{)R+!OW|ov_TPx5_wYjc$hNW<}@B+G2a-|{J?`3aKVn3h7gz5EtWM95bw(Lvc<cqD&Z%jbxjx1=zy+)X>*1NreI!4YlvGJb5~ONX7<nU5ZPms1sh(11KQX}+8i#M0?KZLU<R21kt{%l4U{nOo^sdEv}8zd;i1+3Q*+upq6bCcddZ332g1Gv+6<QbR8DOw6|<WjbcaRaJtU3yIR-3Lhq*Qt<a_!x^)IW*oGGp><W>>NP!QP%i--@Qia9gg&1R~O5;_bS)`e*)w1rW$=5WK0K`BEwm@yaN1i?m%YD-?=WVzOB<@mvayF~)?Q+T8@vHF1Xk=YyOjbJBH(;+xUl8phSGt-p60-c{5wrMXm4KJ!KdMk2~#z)rf->Vw_{ccxm+w${9%fL8omyOtVaUbh`to2JRZx`W_#xwUe@R+sm?e}(jGm(4?-T*I85W*!MLev(vJBALkT5GoZLIFUYAf=(n`Q5-$!AdF;uGHu-qwSh565}j8{f*@bp{tiIo%!){A~WOxH@w>rdmZA!=rOVH8<XAghogv+?X4Wdm>*luSE5}Nm(s<IN?D*K`ho+IyPs{K7j-ZJbi-3zRe}mrmYBOVjCZ`9`}912bNz}j)#zrt_>;w-5Jon%j#u)hCrCuGnWAe+I-7ykE31{>O0$VKib{-Molh~SuTFNQ>0GJM19J>SH6uO527s=DW_~zq)sGZZrC+U48Ht~wr!U2xvl#oosV_%m1ojL54hnd`#)8)~wn~WJmU^luuH0LzJQz(6qIxpx2)3>33q$J#p%n!-gW0_8CJgv)PqUB3nvu5j=r>(tnZrcZV7Wz+o_DmIjwpK(D<hS$F`(s*+tmM{;3`qlPM4z!B(GReY@Q6tduGdZ5W#XY^h*J3H{~xV#Ka3^D`-zFht&K}UC2Y6<3Q;f^OAjsfA=h~y3JqXMk;h6Sj2;T_4iS4wY&yffMytCci>>8rsPYh<P&e~%)nR!B6)%xV5G3u?lp_VL&1esp(`^|_wUa2zh&*BV_Fg3(}3tCo$SFlD-wwSTu(pn0vp(&!as2>kb{|1p)lKUM#4AZyP5{ec{^3jkA8M#O~$bG<_ZK^>U*_~FC`#%y`u>hh|=|dHG5Wt9o@RC9n!=zsPXq(vyi5K23j-NZPSfrIb&N`l@1MJYxksmoY~!a?SCNk9HIOKBT$p%tfisk*^F`wKI_x~T#5LkQ>KQ-8hnhJ;~eZPb3enwO}VRe`9gqS?*d-BQXlSrD1nZ^VY6?)L^j4&=B7@ceB15)=sJ~jfwV?4{dZ&(ph*TU0`P3-QlW53zqMW*1f4KBw*oeQ&Pz&g!)<bzq6&}c&hX7{6d~)S!<KcGiNXqSx6lsRaa7V$b6QrjJpD&A61_-O67vC5o+Ba8*+=+uA`sEjf~}hF7Jger;bv}2<xbwu>yGK>>iPGPW#igIa%*9Gt9nkX8bGAo#eyp=2d4#sOL{sBR0RQM|9@9e9ah$t9L;aulwC9c_sn5X4b$+X!e<~|f$oQpbbkb~atR4R=a;pdR17!&?L|l_3;ETj5^GmO`P;2y6Dv5+PYMver)y*n#)21*O8w+5Vn4_n2J&`PL>~a-ktPLy4K5IcW36v@0J<t`-Ax)ZDl-9yvWv_Fh)-wynA{uW%YI|o$kyLF!~4gZOa?-LpavooR`lzd*<Fu(Spdf1W>M-TFo8)XIG3nbZ<Guvni7KRNQ>tYUp@!&QQTDTt&14yiRh3tdi{~aUy(b;%-%jdKFELfrD`RN*mZ@Bg%epBj34P;EP%s70u?Avc9I6yy&oYDYQQSGZlpj#=5$?Hj|+>#&+yPy^BcqREgo+Lq+vM*My+Uss;Iz#l=0iN=Z5u#Rm;`-N7;5V9a(S=W&`b02ki09UTk<g>a<xVnAp1F?D}TTWdlpJxBe~UlIJ$?pl+quPt<)=r6o$rDpZ&^@OLJBnVHOwb)y?}jM_m}Y{tvow)&-If5HmItI-0ygggw6za^|~SbyyGd2j=AKC2g6xlFwzL&9A?Ec_bW?z9S1Zbv`{e)u+$Lj5}w{m*DO2v)7O{%HN$ot(0e-0Os~EZH{?oj8QN+%lAfUrJLaX8St6PQ4MB5||6K*3&qThGyr(A;SGnTh&7Z!fMw7XqvjlkvO7s)lJ6s%wvMd)~|E&+d36nFFfi<j4rYQwByeJ{@^HTimQV5VJO*PZ5A^yK5^A#8_z?*gFsTE{m5d1OgiP;i~<40rQ?%e4}iFLEAPNVqy2~IJsni>?xZ%iToqMqIoR$Bu-ixLcvD>R4;O>^Wy8#*lgz9PsNET7dHPBSYe_auqQe&2+t~fKKdiZVBqWdHNzhN1U{MExES#Ha9$R>+{ddFva7SHAeMkbtvYNNhr7LtS@A8fdVCYwAuo~i(07}4$k<M90^9WutcRdK^$+{{$VeU=}t8bf!O2$TGHi37Pd&o5zsiB)L$-@&Hy@|-`eI)CshKw)uNPh2rrG6%Kc?5!<dk>b~s#szr1|L~Jttn2Vzcno2BB3w6%PY1$qaJSE<vuAFkOU#og8TuQ5trG52o6*%FXLA_*HqR>_vPw#)n3Dr)cfeH;NPE9@vlm$zy*g94f5zCaM6>#hz1(<{yUz0<O(LFbR=ky(HN}fl!Ezr^PuR6nlO_lqy!2*LII}ZDl3LInu^I=NS|0DGN4T(P<d8m;i)-KQQFLhm+NSK;?5-%#^}_;j5qm5C<N?EjkX?%Q9WN%w$UZ|ppkl~ec1*l_8i6~j+m6>ky5+jG}5R=lNQ3m*&fvIY|&orhr!(vmS93yy_rj4iMS5sSORcR*M+sn<qSjVh1#o@Yw5AJhPA46-(Xtc(wi6SMstSM!J*A)5b+VQ`{PsiJZp<?;pWuIy6>4{$F>%&lgHT;hg1zxvI&7IP;3&3RdqO+875pGYn~gv!*Z!CJCz7>UP!Z$7a;+q8b}T(St@R(<az`_D$S~qz|;ILT`q#I8pW1ZF1PqQEfHRrC+{PJ?*w55sbpGyck{gz=ZT@>WV%&~lQ@EYO~`-TaHw#m7!wn~1s7H`m4DVDnqi&3i$ggv<oJ#(rg$7E|3^acQ_M!voj@Tn%Ym7m8IS#7EY}j~s|kuSU0fd}iam%_e(eCTUBZDntA;xWC}H=`1*rj$hME9rK%`O}C~aP&P@BiCK|0gYJuHVM{<G-4eIt#eYe=MJBH}}RVoT647#0L9MMM2mrdesRt|wcOI97W@sOM!!$`FGs(R&9^;(%Y)Pg~y$qmslTG3bBXy{V*-i-6H)P$A#GW_b^|81!Wc#SKa=-;CpCl4Lx5i}R?!3R)0CH{`oXYLVLue0J2eol!OXfhYQeKO!NlZ+R<AfRIOjUT=#6Ffr3)&{o^rmf1xAhW15wnOfE_(7Goaj+4c&>niWW@=wN~w)CJFeI?l~9B$!4gaETcp?ANeli1c0dAJTnjg^t@Q{J97(Z+QI_1<ao&Yxrh*{%4DJVondbMW%OEC{d?I?9r94?N}Nq6fVP#Q*dz)k;h9ycV6FN=r^ajsLE`x9kIsaI<p#VI8<M|5MCy4|uM!(tmhhXCby1J-rDFZD$3zD=c8`Fiv+2btpR<U8n0{5CwB5RPa%KkVABjQ^cw=nH|J7V}V=m*b2r>-ZC|=Uq_vuV_&@|AuU;40?NF3vSD=x$*YVhNztW2CW-+iP%FTl!L4BngEd54XJn)!ipEg|Cf+Vs+=r0S+51rPg<GRDsCw+x&jbY1RLSdupLN!KE~1_lK+Wn8+K9pPo(t|c@g6%$L#7`*`7oEpm;`icD6e_Yj5YSxebUpCwEtTM785KLSl>)LoDTybh|0V87cv)fL?d1^L2TvZVyiBfDtSVI$Yy8DRQ4V}u}eWNKqg(H$jhk(8+&vbaU-DL%c=ES1<dqSd2&OzclatM)&D?QnPU<ka4sW^a~k{4*gMFI?2@%t@=0)OO3ab8T>S9~F+U?3QpS1??J2q#VSF>?Gn=8is&)!6dE=$_q2m-{>R`;<_38~nDzK4IU81!MurL}g7$y`(oMmWjK?NKgQQnHOm=}pnl+|UB59&+5^;^N@k&r$BhL+9-_+%Wt=Lc{xD2Arl7ne}AC=Z{p9y1M|^ve1kHuR>Y$}KYg5{Q@rj&7-DKYftpK)e#JrIFU-V4m)W)p@R-+D%&wyv#5})sC^%7b@JmlaPhElqkhw-nDdOS}+tg4sC7vZYaD~W{7olLUqniZulI3K(@u9B^+ivAgJh%lGYo??pI1b4=O4d-Ph9Zuns}`6vRYsX;k>IWHqTMo~*#+WgKJRXO)Qsv$(`|e1@i!OFrrrD{Nh|OqFqum1RX0$2|%$-3v27o#Ja9fdk>2)TnE7@-XapJhit)wvHH5JNY#3eOg)kg~@;1tpo$6Q(=nacPt9L+MuT^<?GF+URlw8(P`wM3hj88?PZn8Q-T}n4M0<l?TCE2smvu5T1dWIIWsZ+ZGxjxfNc|+StDo!IRBgQgCP_dIMnI1PdS3A2t;1V?IeI(A&;A1gB@$v%YZn?yd)D^a*hzm7dAU6gpMZ^q}{`n3oVyWp)DFDGj*;p<|aeO7PpJ{(wbs>I1Jio!zCk?fJD$7QNhw1e<!A&{hg3kFr)lLWHFX9EN~^X*)g~bsZ~yl`yMc-5If{eOk=rt7_+4JkV401Jz#9H<E_*C8kB<qjg)A!y-f(Iky*96ZlOHt16|}T_suQ>@*MNdc(VbeMR@{Pc%AAI%8gcb3CpCVMbm`cWqR{=<8bR7^qjgg+1%!@eV}=M6orUUQA}c!wCbRotgf_9FB=c=BH_0J^wbmOpraLuC&A!yFY+va@(wyZ@e}Lwe?9C$uAf!HvB)+7UBcW8tX(I^k8ghzKaWy|FkWJh<c3<B%`a`pzUA&mn34w=wL)$~rslB$sB~#*%eRx(1OzUTT9cH*;?O`G{U%|$!U`T)tpw!AhqA$vK>zF|nUI=E&@0E!1iS((dIk6tonjs=Hd5ALpX;%vH^i$G;i8w{63hNukYxe#0q&)3Z<GboUIoEr<UYpC+c{-z$3Ah5{`z3W1_#m^XIjwAx!a~q&y4#6)WH(K`CWZtDNIsM$wS1%(aO19(|C5HzhLiP(J+S)+O7C3xaEnqRg#-a(Jz{O&r9O0jYsynC*TZkSYt~=ek$3H+xmC_Y=6~T3ZhVlEPC=T(qgR{%NCXBH3QAT<dQr?z;}z!g2>sMzvgcMt37DQ_WUwLZPmX(x;1SA`#Bz}7wJqQnqr5j7H#@Sj*O&@o+VMz13{(k_SL)_!N@N`&K;!b+<(}v&8uS2;N_9ar9Ia7b^g`u(TAD3n5B&UQY8f@Z|FNU(v!~08W|SAK#!5l&T^t5Dvh)a7pI=7biF7jil0}GWI5o|SrQ6{e&tgw#389`v0C_GTML!Z+9*iiahy+uP?ln>JK#Be#S-C?gY77&O}8NmDI^9})7UFAqW1P{KsU2AX>NtkiO)QJ4y3xbIf8yCk`T>rA986uuyZIB+#Sa+Gd3;|<}ijwia{(kHT3}GWul?!)+&mIk*wsU1U~w#)PTF$>IcOcLHult=m`xFi5_Fu-=!2bTHxa4@BG3}in=pWq>x*XvC}PxH~{g_HuQ?ho5+1|1x7eji5;jKAx$H`o4DMo7-Zr#y|Rb1E_)ieA-nrhC%T}u0e98Uf|%16Cqv;kXNaentb~D*_K}@=h6Y{uTJj3{glLg?3MzI}{>tkkWp$pD(-R>8wAJxRNgte+g@xyNbk(q)^Fs;^1B6oi(T2<7ADfYevwLV$TTYxEW$&3zN)7W=;@O*W-EnBFy{bB{q$fUmLjaoy*mP*Qziq-?45Zg%$fk>FDWhyEnsB*jb|{Rd(u0~ja$@p^lrHq9+6O<i;h#5*s5a!9pcUD|1p1Y2rbd9pJERJI=N<vh6(fm8bb#5;v6=q=#D2+91+3PPpZl=&YUQp3{k##L1;Z{hJb`GIZC>2T%{cRJ?$RNaupGUXVoY}Rlky<w=b0TsL%f&A<#GP(PsM-#5#<y!;*;7GdG}P|9THMo%AG(DvjR}^Rj4x<ToiQd?Jv144iC|i_{nflNAN!+^6l5yj`KRTgr3PVy}axphQt#47{GRtQLnX@f7c>NAx)DI2yB&Fl~t`LQIcH|aB`&8ea<`xN%lJBJ%;{}fmmd={6M4K&U^E6AQLE?Jm7W3%HJ{o05#b`F~z#@p_5}7oKlIVlfZKpk9tExf|svAoyEht3$KWh0j=rvJ;e+chx_-RfAqBl@PYE{G;rW?@fg1JI%D4cJY_jArnT%ryL^MUNNhK#8i<$mdbz-N2f?_-(Vse!?e72KY|?-3S(<(38;CaUP1fO0iYAx$avyI@h-Va1<oJ+69;B4wlkL2-qC?qMp-m|i{gA{7S#H3bbYLUbe2PmYkh-K08EBpjaDDf3XD@)hZBi^Wha=C5pSwOcKhfjRwWjcTHqU81aJJ5p;Kp3~-1LT!FHa<?)(b<$XJwC*28sSEN(Tu`&|O$r9L|E}OU@2;cuPufsMl3yOv|u%R0`{1R*$JhlnQ8VGMUK9f?sYUweKxjlo=ZmAEE6EAbtUXi0j8?Djxt`IkGun7#N<A@WG9nLn_Kte9u+lczN+k95N2NQwJbc_Dd`v+O-DoWOa=NL67c6wl%9dtl%F8sy!-fkf2<`@JFb?Ps&ElLHo2NK`=qf9+J4zS0PB)`27Xi@9mL{geUCGpf_!rq40D}ke5aGg@TsvS6_Nl9qtVv8+#Rsx!-pAxMr@1tPAya6@XQM60r3QtaF_hy#gCg-zlW*|4AX35L~6@k7#loULWUUrVP-Ra>{gX_Z^J{`v+0;S&Rx$86~c`8}8<>j1KI(Zpw!RAdrP0wj0eALn5czvhZdV4@xwM;}YmFrkrboq0gnV*S<f&jpERt1*wdYn16yfAR6Zf2z0%=x|uj7LViX4E#@4)cr_B}L4_v^srPbJ(K+rK2WCGoM<%xW3G3!r=Hw@(M>TbwklpSqf8s{mjXFzs*R?PkTn2S=WSeYP8FgbbE1wzOarOs~b1QsowW=qdf;O2o-M2H^%8Z*IBR<R(bN_4~Psb2=`HTpdqxhvkrN1@LAWn@j?YD=GU)@ONQp0{?6O?lA9nMmJ8??3W-`WCt1uWj(d=P;Iiy$H(Oqi>+5zWcLp%%PQ>gPW*(*UQaL3P0>rM3uXD6iRi#}IE}?j|?<%Lsf2ZV7WK{lI2fpYvYg+oJzfGJlxnHDOGbpsWEbTCaJ<bcm@MOA^W+-ELE0mo?go*P;|SYU15+?}tWc&a#ql+4N#*!mp;kCKJgLXbv%|hh1!Py*;?opTcDl9u;{Tyl{x7%<`lt4fyMY>X6ikfrGK;-R`$R-$mTbVn9LIl-6K;ujFF2s2u?bD~u?2x>a7XvbbX_^V<uDOp{R*XPmSa1K@A~&Xy@`t@mMqP6;!!)nGSW5tylgTP)o~rwnw}!0jDH_+*H2g?hBIf5d+0?Gz7J;R1m@?3!e_*oU7#oo(`9C7(FBbH*7WMifQ!#nr%&GGRvz989co=q$EQzv)~=X7dS65vUobxCVu%1hj@Hx;jJw*35=+p_9C(vT_a+c1-z4u#EFQBq%5wMmr87IhosL5mFwvh3fJ?_)1kzGK2IK6r~CI1X}@>qb55tt71qBQfc#sEC6GoDp7>2#I(S%XVgjUSS)}E4nYWiBdhF!%cYRd7~KXLd%_Tbu(_iejh1aA@<%X6x6e)kXR|^<wOawVs~u-N5vp(Bi2efYM*dyJIa}d|U-c^@a4q~+BIAkC;`C5mSwV<afb0-L{+M+^NHM0>U>6g+z@{YKn*0P)+g=Mgbyt%Hy97xsI#psJSaAC<(-t+?ySOQENVQpML#;Ck8@m*kB#B}V8{rinzn5gD8EX|x|3ed+eJGN^B=L}Bw{G5Yu|q9Vuidhx<<!YD5@*Wm6k<gBZ;X;4$_kM>HrAAJwdU!@Mf1R+ba{qv@4HW0%jj{c-HbARRebI6rR;Z!a08$pYjLds1EwR;{n5><L~QB@ucFx*0Fe>dQB}<vZlN?4UeuF+#k1&a0p|0HU)B!R;shCkQ~&HOPBQRPv>$rO>9T`qez;V4tVvlIpyKy`tZso&KY`j%+dC?D$aD{KT!>f$Qn7y3fDwvJ;16F6@d*FDSP#$tVO<~Dlf|$D69p`tQQSdWzirM!3c1=vmhC^d7yNT~5Eu7y;>c*Wg^lVy$kSPL@#JYWqb}|D*chTDrGh)dXE{VV1D@L+oQhpgY>O8n3cy0wKAi(z2d>W}gX6`KTsy+dnXk}AKuRxmBrw~E6A?)G#dZ?R4C5SV<^?|R1P>CAWOQhYb0~=oD^(0*;ES($H`yu2hf7N#;d1coK4w*G)UP3iOCfD>&pp>^4j%6UH3G-&_UqoZn&>hM02Y)PwL%yIDgyP)-B2?pj-nz?Io`b@Ift;hQ0E0_EPn!C0<_e~8jZ92P)@<gGwn_CpLq%WvobLH=6_?qu0^8y=S_W04Okz~L>F7H7V#=L%@Dn6vI0Gu4J^V~4S`av3zg=5;%$Xb?0N-BHpQg-+p^n->2|F(MRA$#v{ByWoFH7kQf7P99M&-}*6K50jKjtbwCM?lQ}!EJ?TyV;F2FyrJ=L1-F2s$MxB>{P!wKoF>t2Nx!76oqwnQ&2%T*JRTA!19#Igmb&1LD@wum#EFPoVxO%lJ>{JUGBbHNUw+6n;Cl~hbDQ=5`Gic^>jEoK@LozSz*h}w8<yIvk17VC*9e+;f<_{v#g1V$qMkqyC>)Nw;<P_?r)Mg{!LD$q0-E;42suev#K;owA-z-2p>S{V>G0R5<~)*hrCfy*Zvy8>d}y!8wm{+U4nabNWTmVUtZD_$W-Uzb@nWcgGS73C#3vGCzeK)S{GjU$XWN$+)esd7=X!|}mw%<7xvPw*{p+-uy^?DE7~@U&o7cgNgvt9*$pR5}Ex$2z>u(REiHAK@UVP8Qqk_}P69s;d87()74&gw1VUOcHnjT!tzNVM9Ao!S<+Dvwu+bM(dvv54&4hPYIqL^OZ~PA#v9s-b50-D{<)pn8cg&f<)d%i%lT-NwvO#c?e>+=QShp+(O)<uLX)MT~y3nuEDA|&)8e8B^OhQ2^3fi=&uV8z?m53S@6@XMR;DOr<H(?6}WRhnX{<19*6Q|l$=bfNi>L*vCj+oa7eM6BfGU_Xl67q=B>#m!}h8uOOtv#1xI0KZB5rJQGTaE9rxa~N6bM)ddtzSx_u9~5R0?7w+z)wk@2Ovzqw&PizD0E&DRl@>`q{+RoyqMR?V1CHK&hVk2Vo`dy9eKWXw14XXs1=c-;UKLL|_Rsz#CV3wifeQ1<lru#4YTbsB(YIV?Q3JIgrY_1K+P;(%6`&U>$>NHY$|t=m3@!KYieS<E`dJ`YM8(8TYS*mvO}v?qUMR@3tWSVYKu<}prO(gCYV-AL+*dm_N1th{4(9;dg@X)2|1X5AX9tznUo5|}SMzSbU~?l5&udDn`~t#Irya-raqjeI;W>osw~QIokR+NMLVwkj28-zm`<WvwiXzo6~)q*A6Z?YOuQ32#_y@aO_LMF`@lm=_Y~G2}`D|5YcQ%*)%;mr2wS#i9}`T<X1;3}G@cDmRS`T7Xqh{<L8PJ__Pe1{9H3YP}R-I1MpUM+MBGq)|ooK4>+F2q*dvq&fK5WYR<BoJ15>b&T(Pl#c>t&mH%ta6eK-gwNa-hemB3VIw`}Qy995TxZ~JcD%*JJq!C<>qlX(b+yz--nU~Iag~r&)OD9&6*={rD9s5Ego3VjqDP6~_Zt*COGrCf`Ig@e&C8xshbR|!-#yEjjR_QkUUfpsgfAmlBPl8Izo}?4v`o1%Mp$rnh6ba#Wge$z`sF*q=jj129C2w)**Uv@q+^yZhL&;}LXcF0!mgcs{tdR2KRiQPg1nK*DzwBOEIm2DA8T`<Ts_+|t<Qitvuv#mKyZ@;13DLZY^Z!>&d6MlJDYUQ{*7EbCKG>@VvY3PRK$8#RcT~apyXs(?#n`Fw3xHu-OjVq6&}C6JY>x}rnT8%BaAPowc2xvB!sPPv89M4$%ls{UE`#F_T$=|V#allU<8Z03q99&ddyfS5E<niYp_RYtl3(1=r_SeB%Z`&Z0LO1NFrbrhkl&~R$y_@<?|<LbMN)}t7Of`msMfut05u(0YP86gUyf<Ksi>nz{<Ph>;WE&m>10Y36WR>{}Y7DWRx=7<~UIJ@6z3QE@%@D*5L<c#I`SM<E93B+;QzFY*>8gNn#eO7dyhDE~OTpy%AsTaZMt_<rIaJL}{pV)t1qih{Y|~&@$&~(~afJ{~yNKTlw@+NS(_4ydZMMgvY1$V&7`sXzp}0W}>LimE{o@NtpH72M4xv{L5oJpmoSXhAThwcz8A~w0^u7UtmOmq?(V9QKJ>2b<P8}*40v{d?cV}NSdg{#nSW|VblQCbIMrjEGj2e^WYJ)!s$J&^ru007fnl^=nu}<z!EHqCK6ku2b=ar|M=6RaQ*-5HAM{G<!rKj0r{2mB!caw+S1=5su+fK;(G<^T44u1Na%oIAIC%ivCaqfsqAMGcLC{QaW*s_#Ef5;KxB9UMId{yGvz$imU;S{poy>`BHW(`CXDev@YJE^ADE<!mfizlN~bviZ0J6&%z1F_X5_VGcz~Qz!sQ%{1ffxC@de*Rkct3xRYdem>k5j|+YXVI0<toE8|fpBOhmK4L3v&tVbK@JCdsX!#kzb3S&m;tgwe#CY86u5@{GXEcHT0I)UzjDF{T6pxROd_9_G3(w3Fx({tT2CDMgy$*n!VvUsx&ZJ2D{cj1lF#5rxDrE9IhUpia$V`HFzXy3lE|_Lk`D7l^yKh$)?!VWTRyf_t&3gtn^|Qlg|-z=|zY=j!f202Wo892KI(GGsh_X-`!8wr1UXB5up?_6^vIB%p=mVQw#&uAZHYygGz^hKaovkFw|nyp_sxXt*+E0z)Hmp<dOZh1&)F3>Cf-Clq)1acH`$nJpPV*f~E=um#ni^cB=|mM=3zLAfSv=)^CeQJw+$qEvNob!?-?q%PI2!TKT^$|!NBI%2|Il0vOM4GKm0vg-hHFC-`TDt==uBy$gnV~&<9!Z^+gh3MJ3*SlAoe>l*fo~@!XJA>cJ+If`)MYu^8HQ)g|4845BWMY^t(m*{V{&d0cfa^nEAvMhyGLSB*rX}=a0*fGZdWmU}%tIp?{~GI(c8px;hEVuW8*X=#qr=Q1fsfm9AeJoU+>o?;1aOpgS-E#en&Tc-wM`q)FLvBekg#kk>%xA?Ft8!=GF2n+DI4w@G6TbwN>ZKtg-xqND6v#^)LIxM4*BC2-;-UeRKMf>hPqq@$dS^<2A~t57Tmf*w6(|I(Pb$>B|mV8X14f<ggHoeiWE`a2?sPyHv_2`yb@8a#g|hsbi>$UE74e8S>+5Iv(YvWO!gPw6J_@-hfo*7)+5D+%3b6=6NGO0o~++`1lQO0@q`_s<j`JDiB;i_RKo5<*DtJ2Q!#w;sA|s%t;ZW~5e44h%ko$FS_EFl&%j!rh6xF!eBSG%e1%Ze4$T?@juz&?0LVL@29JZG?6H8n{nIAlxOSkGSDkg1<Tv;@b?mLQ0CO&!{@B3x5D18jM)m=?tHFT1hrc}S>|J%*Rz0>LY?D0!=IS^7!_Bu^{AOUwmng7b6GJh;a+5YqZIv6o3pzS!VTwaXhPm{81!Vr?XOq6-YHmQv;Gyfg_O{a)1fodahTxCg*CmD^uN;dhK0TZ0aH%^h@9(FRXt6`}yM7yR0KNy{pFqktK8>52c<Pk`t3{$la{;gkC8^Bh>w_sIgu@{Vtu%Cb^ROupez7DRwGvW<2+@07DQRBGabR7_>pbp1M^1kHBEZ=Q{#d1nwnF10t+=khu&1to=wP36Em>1au7R)f6t#eW<MeLWsVslWM3mcBYy!TJ65fUukpuX9kKI*YpSFw2^RZF1a7DNo-KkL+OOq<ps}+NXg07;pq7U~xUA9#bTXzEAY(XV^qAO-vZ8;gROptFmh${qw#?<CA67+nw`}}Ccpu#Y4R}E+cH&z8k%>hygbm|@HO;oZ;a*I-^%JC*Pak5W2LI|%HFp$HUh>KXhs0|)~(a6b5n{4uBaUmO<Vr1@6)?zL~##b}aA1-YvCc4Q1EUHL$T-J#x{Xa)x)09_9X@sx}$)h5*gF4k2d`K|cf%dCmnd`hpeKY<>dW%yxqSeAltllXwrY#rA<*R7_e!Y~3xiL+vM5(!!Bi(B`$UPWHjkk_B@RY(FBUgRU?Q2&Qq7@k$cqpuZw03Hv?&e<y>CRiBeJ{i$zRpB+r!e(;7;9nJSuc@PVs_jwq03crHu6B5thtItPX8E$RPHxkTwyWjqkDX#djG8PD1+xKHu(RLr{*?=;&IP=6$!I=uhk~y4RUKMS(X^lgIR5ai4(nYi*Ej1b+eLBkI)!saa|fBS<wV6h4iiQU66_90x^3Z5}3Ja7vT>Aqy?rXs7wQ@FRT9UuLBk0%;0rxXr$+Pn<e0&O0WINZDUaVNt6U8%+i5};YG-bDpkC{2YuQ-aKOPQ<oRdLme2UXIcJ{NW%G$ZU;L+A-Nl>)-y{E>kY>iG;{T`M*a>9cd?00u3q!qGkAG`plC<CIE(~QJU&9ssyTOyW(02Hkv~L&jbiO0OL{of!^H!$O+08L=VF-y>>_NPwMMdd&3yzM2FwS#5GyvO<vDWt&0cIyw=Ug7q4taO`<n(x<O1|h*&i_~s6;E%DPJDD619_f5wb<lz^g&2G_DFoKZ^l9t<`eRMyU2;wOylwgsRSlPcMcW`qA${e_w<e{3+khHDw~h-$sPQT!<6_NMDwDL_G^<UnCA%(Y|uo*KA+SOKBiB|B0do~^mFSo;`~%-b0ybi1IHUwLM+)3EXOW(m=N;mURLuMndhmLD;&?}7@X#5oPO1=x9rn}A=G6QCCOz9qJ{4u7YHN^oAa!z=XsN_>&9SIw&IA{GwW$EOOp8`ck4681GrKie(9Q0AhZEIBz55HMzHt5<oUz0Ga4cf9xpWvY{%8~h(lm-fyFBQg~6jivP|Dn2leCh$Om+jaRqDWkckBMYt-4I+|yPhP8FV>U!6$eppffPAMWcN&gNiY>#UMTjyR*FWnYuE4;aQHIi3;5f3a?w07eI^ckfd6{S;i%AgApKi~RdjBfHtQcpM{Mtrur&lk-_^>HLtKfH|+h)SA#aWXD&*2Ibf3WqZ~Rmkj1gz;`X1hBIJC7E;ZS5Nhi-zbdl1^~v}ukGNo8#lP~3N$bZMQr5ryKgt;>S@Q?N9b`C`KmbP0C*%8g6$;|~nk>B#k-7*oa)t-u6+SDWh=|hXJElf|xr>ti-hxzTba0?s#uz~d{{9a?iU+z^aGE7;aCs8%%S)?^RV^riZ@0cA`9Zb|Aj)fqE|gqqqB+rvIr|#+h8#OcSM@trXN6>p?)%=-)e%H}m1)7dY~+WzM|pBu>M=*$)WoX${Z$ms#j7372A>NV5VZ($0(z!SCg=|UBN$c0>#;sGKXL9ha3HFI@g)7Y0fBpR6-uL1A;x(_E?}E5r**w`0#P@xiWzjO%l_j&xbz?_$1VM|&RU(WulT2{sQ|STYP-O|0Wsffd}*|I2CWN4fJpZrwPGQx&1+G35uk%nGNqIXtyajWBUp|1FPcGf6@kc~Zk+`1)=|K3fVbzOlD=SB5^j5zOy5W7=zH>rBAonRXh0QQm>{X#xUrl;&|qr_t7FR~?hnlzjF#XSXNm3w7<nxGScH8HhaJk$!A@<ej8`{<DQ!?TEHvY!GMZUxu_A$NC~D=TfE|H?JCppH^u)On_*99hxobC_1QV*N3%q9x8fGKJkaeuPt@`aSjt!~MOH-24*M=xvYYq=b)iXuuelWC+aM(_GhK-E|U?cJ=!Ua(KaGu(K|D^MgGq-xvOalcqyqP**v5flf%Fa=!+e<@iAP%JU(%|RSHdqA?Oqlsfb6U9>k+gnxFN%Y<1R6h5k_Rphl!JH{(ES$>w!dQa<DS*ba^2D!!n{=RCNHaB)M?VECNzhU06;G?U6d6+Qqb^k!bF)jC7)`Z3iZ~MqUf9Mij25=enWq!z$-GId0IPBIA2$8fr?(Cj;d|vt!hY(M0$Sn8eJA;N&xj>K7@*EXR69Wne_D$N=o7K55i`gKY2A=6UZHTml9+<<QjVFp?p2)quoeM#Uc!0Q6lAwd{&eP4hRMr9bB)os+<XgIzRimaN!Nf4UU%v7+ilE{xym+VZ=EOLiS|s*PlB;^Wh-QraL7YK22B#JZ?I)&_F?^k{<V&@VkPDbN41^$mJKX<BhkV`k9%eGd=DF5n~lgg{(V{Q5s5wzSsbT(3=j2*lS7*rs6_H^^XsfvVe<T#U3LAss-GIe18ctIpNq6epke24)4;mF5|i^L@HlbxM&SyCZTR{8SV`YF)wS?VkES54ceAmEdU{7mXNmBMXi`eR0kLji4mby2bW&NV*%Cpk^nouo<PIm+eOOFR=-jeUN3Y4HmBP^w{_x4L}(g;u6DJ#BX<SGDRS!=Jqb~Hy_pShXzG~`77ERN6yP--Ub&e{Q&#ASGo${3GTL0^&3D09Xu3!bNukLhEg%XhK8HF21!TP7TB9jSsX+h#Ig4!_oKxHlR8-tW32;oZ((v2b0f;UI1s?vPE~tq*lNjk0d%3R%mrh8Ad=i{Rwpv)X+hIab&umPEAo;Fmt=cbBJ#)zIuWEXTw|}iwHAx#ymzF4RY&USKJrS)mQRi_;ZokBeSrN!pfv=|1i`&34Px#!X?0!NpVuXI@K0lFZk<?Y2cbs$mCb9`!X473}aZ+Nq^7q7)qD3ar&G!xL6}=*#!IT?h+52cmk|jNFXf=~2M0`ww_IkRw;-&dgHD``3W4e}%9^up1Vv<8zVt2T~1Q-5TN4Ro3Ytj$XP8l{M=#t##n^X7S0v8&{F6n)q_m4vz8nP(bPvEU_*}7^FlVasO6cfw*whKclHH}T_M{(Mru`7fRCp>77E*Xnhd;yXTFW8}g+=w481R*8;+d^WtHswzbFz9iZW3m0}3JrT*H~6Fg3mDaRF3tr~EyDSqEMFqCjT)<wsn1E3d9^{`w3A2^eZ`={j=lnmvhf~6>sh^bh}z*nyuQ`S2>WP$MW1;uK8o{WrgEh2!WIDhp^1BY9}$+1NU~UqK4b@W?j3XZZ<Y|-=yXwtvV5YK5dYdB!G|7xuBU8pz4|!D1a0IX0z>3*G?bGQ0Cas3tHx&Gn{QoDLBBw0n0nQZA0N3|DJuT?K7t3n&_-wWAqLqw!zlgSAh#u1M7lxL`DWwMnIqKUkQ_n)t<0l{k1%VnlxAqf0c7@)J$iiPmDgmZunTlHISzxY_%6KPkA6G>0Gy(VRt}UXZu&WSsR^)a_C<FPO4D7G-FExTD-?$j5Em}%fuAx*9HyUg!B@DM&a61fy#jv@rjH!v)ryl|AO37u1XJJiFu@Jl$UFK3%PJ>WmG#cM;ETL0VyTF7v+S!Yhebcfc>u-wM^>O#J!>QgRvZ05tz4q8^}+Jous}Wl4)8|efI+lA8Ec!L+$>KN2vo-BjBO0kh|H1#>}#G1kgPl1dzwr9Y)KXNn5^g673Bk-#?_;+ctxL!Q51FZd6N!t!@PW#Kf2>w>5(v*<m?FgX-3AMEXyci9;FX0Nyy@ED8n!ExR8YG($Qkct?MlR!f~dyaj2DZF6xP*ALI5*1oPv{P;ZD+d;M>7EE<_;dyH(-3-`b0Qo=KU<rr%KTH|Y(!QpgmhqYEem4kYm19hDY3iWR-GR*XwtpRLPxg_E;16$(jY@}o>BKdz%EHmlv!<@r#hbD%yQhFBOYNq>S$j&DZ_9t~*g~I@eNFc=Im12v8%rs4y{nve?zSK12GJBgjiB>cIcQGaz?gE2^8IFY@)J)x?e;T-3ojaIR3zF+Y+&LDMGq7RlqdU>n&Cr8RY5A()lEFZ>dvoDZwlqw2Lryh7Q%^RYxr_+ti1r7)SjmmnG=TgZ9@;+FUhsLCby$7Dwd1wNgsnAC*AoyBk@#0CUQxQUwCKfL-sq<^Od3Pd{WldN3X_;&Y&jFTnFJE}#|O~q1zl=P6t;j%Pn=qf>6}<_z7A(j{Kj5Qw}*M}oibqF)ZV945*O_AgZq;);SXF4m=qzQky+J|YH(Q3dqtlRt<}DW*exk84MJ$UL`-y>jmpqEi3uUaoI1l_7L9@)o&KQst01;cLj2toIn}|e$)4n!IopPggFI9-`jpwAy7Q}#1WT&7$qR;agH|aPF}nb%@rhYtEQ28<e8!?V+?7uj9Rp{$bIJa>W=XHZ`~$SU!=Z7fhz3eiC`$`z^9D>y7NuLj<1s8}m>Z5RoyMTnK-<$_G_4?4$x{O7oc4GNG#4ngy(Qclb7!BjjpOW{09|RBf>cnJ3+_tG);6hY$iK5u3SBJk+MBduS@cCuuJRP3=?%WUxU~`L7#)Y{{vQf0>@G8AUx?Wt=j5lL@2r}z-J(-~SNB6#vb**6X2WWB*r<tnmXjgoKi&S+l>!CVn-?uLhbWlgqg+Y0``&G`Yg4Gm(EpMW)x{?i+_8Be1z*W|U1{2<iZu7Z+U{s>1V%pR#Uy=njZB^BPr}RM!9*K><i|c@pS>n`)7Ay#nR*JZURg(LZ}U4)#hnb8)giUvO_HkhvXRcam37(w@fxmxekPDKP|-cn{?0MnV)YWAVKI%zXvvUTR4n8+jD|7i+AMS%N8LUz*(@g;X{^TKWQPOJ;9!%&)@Qp2Se9E~6tRHMRl*xoGe$Uo0=|IuSSHnoKm|44jgrWNp;yL&?z)FYAyj(+U}mW#h%V;vc%f56bF1#)y#y|&xLk&Y?3njmWx~gUnK$#jrx^EcufU59G=C)CEx3C=9-uq^%mj;xiaxM0s)4Z*+6xF=i0yd2MM&_=x$xj|92gKRVRiOqPZ8V>S0nDN{yinTVVIAbcCL^|O=B$NC>PDl?6D~4G(91>rFP%YXPbu77r|4;JQ`3g%7Fr8#$jqrhi#1wtx=QopS?>(WyQzhP)C$OvMU0GIsRmH(t&P)Kc*)1R5GrxiGKs3K4}glK$bjTOg`JoZ9iw9UwfQMlI*XCSe}AaRb+MHKp=&|sbLlS1~0ytdd6$pW>(EU;D&KKI(;5iB%;zdGi&7&iINyc$W``)Z8<fR#kj0bkJ)~ZmCTJY@|9|jC5CDi?DBN<MRYtK>M2hXXBX=_Zcz?@=eDreZJkqEQ;n2?2EjV)BJ<*_t;Yk6vP?40v`jUZm=R_`GLEdoIVt2Wg#6>IM<*NSbmPg;Q3+wV&?ol@EDnwYr9aDYGueGyeqNR#kI@!m;ECJll4L4~#$oO9*jGPjVzj==b!9M$R=2EPzEgrgJwrzG0=ZmAOb=V317;y%60OhY2*{!|Wb9#}GVsX0gAcn>T?=ZJ%!X?rRi0X8;Nf#1=kmjN?uDucd5kq8?wt;^3QEfC2VZdW87?O?a1?;c9+{?C$0h9hF^x=CHg|n50s|b~NgtybdKtBd3oy;<s|1P^V6BnMbXya5KjpsNEi$S#BLp*R+a3pzc%v1}*A&W_3XGh5F?VmRl2Lwb#r~p);$j!Yu-VPD=ORy-Xp~(MLyhcJ1ga1&4KAaHcQnJNg!dJ*pTWAN@%SOsjiLQSm_p>CgHG&b8QKlP)S_^_<(t=v9arHJEEd6vR0*!Z8r_<<Kd`6sAA7_d>MJyE1*FFirW_1e9J<o+4-3ufVxg@kE)*K5nprV^DV}bZ+HnG8eVmj$$jL&H6SPO-lr!o{XQRz>q;?`a^8hSXSeN(^V0_<XGIzA?Bc)Qv!IG8S=9a9@U@#Tv;<pI=Ttw*}XSp^iYU;tmeO{<J(nxyFm$|v38rX5)eKmj5M30hB^sPkA^9r$sjl)@CLak!(vQg6l4UP1OFYWC#GpuIbN2v$Yt=nMfO3heVYUg>u{_Hj1(3jZrV7#wjS&Q~Xbh;7IdW*$rxs9TN5U-1=x1~hVY@vtd*U*Qzcj$hycqIsf^XyO=?FUQ54dRe|Q4zzyEb~f$4aiiqXH9!E%G{TLCaD%9bNI8n=SqW#psA$Y5%Yi_5sp`FW?n0HI_&sooF_KQr%zF)a!m>P%*Lmx5pB9r=Pu!B+zYt2I;S5*j3gj|%%LXY2vDKzi%fbM@q>N^z<a#(2%nIKV;bG8=opqDl{qwQ3*VhNeH0&*18)3N7fQHRsP+NgLpOxCbmW7jRqo(%>jrXCl)=@S<pK!`tb$V-3Y9k|L6pNO1iT7LxL<G;*|SwDtLqA~<-#@7;Vl0n*`9P_-mp*uvYmOuw6|o$ry}|=IaDoHH9rW3ckeZXM8!zNZJ>HwfD{`Bo6a}d`#5&N0v}3su^-u{Uvy$Mgxk&TA1Q+b_hi~h`DAgVu!4<)v@gso2zNf7$4)(<L{SKWFb-a{B(y3Vr4t31wLxUmxNiS3$hnMa^&jg2s{q}UE--Nr_*iz+*4{dP0a;^a0g~alm3{9>%TiOzrZx`LYrweIVpWf3MuN!uNc`ah=@`nyliZGF#+&t`!9OawhAUI*)~mItFD)|)$7_*iMC`~6@9YXFCTuvA36Ln_7Bh!0Y0MWVy}$>Y^i_%R*7sr2zu{*YP1yTx1u?B?Hh0G1#9Bv+ZT7k|&@r`kygF!~b<mNZ43pm1L8ZrP54&m-@vrUxfZZXp$8i#+r`o9<)@E%I%wDfJ;Ei6n^qq~|Ud`y;p;(NbYE&U+3iUvY%adHHwV`K%w{<GO+#@>ZV53}k3*$QEM}*J5CihzgY+ZykP^kqa<#Do+v_S8~^{|Lx81YP=dx!?LZifDSAgNdnI01bO$KTz^2<#PdFf`9tLyx7liz`u24nVtWfXaC}Iu{Cpiw>Cr2)T?#Cla(LX!=xc@;72TTqMaI!A#_9z}+o9Q@Q{pR-OQZYh2pV5b90MkQOmBFC)()N}!KtMc~P3<<%~PzRA<*WnDGbLx<^ib$52j*4k&$K#y~^d9%NOtBFe|jFazH()*q?R+DV#!OOPc+=*xTKkX8b3=hG@h7tEP>8BqKxL&6OP>N8P@E;90uIzgA7w4pI$M*7ImJ5^;xN))!X!UNNcm&ClV{_qjAv|JSeuP-NlBfo@#y|1NO{wP&AT>z)lYHG%>KaCWXc87$w8)QAb(dq_eAMTIP5F}slBPGrMwTmYg!nV|AHJQ_eL-NKWfsCdv9a<>nz@s==%B$)!{wXZq93CCCwOH$w=VH7qr@3My90Mej$E)<C&q45#DSlq<h!DpGWm90Vv@&26m?N@U><*(#GSj>Bs%jSE(gvN!b+zA&-QFj`F|_PV2-pSNjF_x#*^I`OXsAim!*v62C!y!ke7|jjw;8L6kVwF9mSXyPJR^Mbpib?YO%z`#RMrgx~v^jc%tlV6o^HMb0WS6L#P4qQFx_Ui6Ax+4s{|B)+?+cNVCoow#+hm5dllQEiDn0i`6NNfG3VR9(E(`<dLtNBPC0J-pD&S0#b+cIHbvA6g$#Xb=*9WS1P6*_ONBs{N8AhN72rN(28+{i(X?B_d=5Vf(4U5?B>~_!0M?CebXgJyD61W?Ao~yi4MfN=Xqt_!bCJNR`$+@G)x!TUGGzr=Da+5YJJ4PPDZi*MTVOFZ)5QkC3A=!)&!_g#wDz$6i}{DO&qnIW9isH6n#UzOV1u)ycEBA4Jy=q=9!|no_j^Ny5KN!MM9Zzw}BhV#P(+d$`Hp@Lg-nWhC3^--ot&Er>s0cG+01CM+7~;%P&;LA->DlkOJMXj3cRrNC2KJ@QDR|B}7)C43etRW?15#%b&GukVP1FKq?H26`Ylf2e@pCp&V%d(`Ff6Fqvp|CmtWgyiV}aY~F|$ky@fD0j1X7as)5w<+TIP3fj(SRcmf?2+v%SF_`jfT6<}2=$wA~ZKH7<5=vOxu77-a4l%%g`b)fyjB3D=j$!Q>1&RY;WWycwVq_MwJt-Q0{)uhn$f(n6&?F5ecFW`WVXA*_5_C5c#U4q&j0gTXaPw)PX|gR91$a6i5fQLy?F{Jy7rKs)icj({?#W7T0gy+ZG^(%>4TNJno)!8>?p9~}$iMf4a8j8@Ci2(TXzFTde$?urn{ZvP+;i8Z|12rV0#wn?L`s6+Qnu^?Xh-*J`;0qC&~0kTY1;O$$5LSsP(juTz16qewmeNgBF?1Gn6(43($n#(8Bj*`hkd53KS=MFVOR=Mx&;c?rTtlL0(&aJ>CsYmqxD{>*Y7}tA&z-@mlEFsN6T0>gOz$Mq2R@g<~D#9*{At-{;MA_Y5`1K=F4UvavN@AIb@hG<Z`SHN@{5V{9mWo7g4j9QmfRBHHq=Pg2DBafA;4&njr#*Z<us0M>C;8=HR0%f+mMp)8KQbiF!sIpe4n76(bI%v&H%8%`oapPwi%f!b3Nd=Qn<#j^_#FcAB?()>|5$DDDzsp}Ptx28qT@c$g=IF(7=R>?LQvX9cXeaW|&j^l>sX=P`<?dpr>Fowq+#-{{oIAW^R%tNLHFd)CFEXf)2ZluWGKe;B88E(>ZlQpn&nn^mMseuc#*ci)OguI7%eH5gFf)1<+CiD^EcxrR?{T!Uu`3+|JYh+yNPOlITHq0FcgsV)YDw6w<3>vJ|Ha08dB7--hsDTu^2%7|1~avV|J?2CTHG*x^#1@gfOc+dnsf^7%~mpa1Dp|;cm*8Aki(yJ<V0Iwo!A*y7fZXY0IjIV+orAS2Ki%wtK14xXvc!fw<JDE_&K$-9;HIqi{ylzs!um%W@bIFqpSJcM*7qFahWo(9fwgHjBLW*2hmEPU#=eqM5Lyh6w>3m=!k+c71K=5KC9=*~gT1a@VeWy;j_s?{7mFKzg;-LvUIDQaK38p0&$uQe{XfgL>x%GI=_nxb5$atN$k!phq-f)p-i$Ej(&ASb$;z7ugdRte6#I_1bC}ZMaDAUR-1N<}DUSECMw-TDmf%#Qp-s>kkG?K#Ho@@RoKFAPx|6f<43)Jv!pro^1)_JaZi~><Zq10S_mSvaPO2NGoT+E;F;O{eMdyxmC3i6e7lj&289MLYtWLpK|<_I!4H$QKozkl<BppdaBe;xC;bF-2){IHo@jn2g}qcqpmNfh5s-;y~new6)EOo9jwa?v6_s_SzwmKveWdaQsY5~>y5YXAR9M)&jYOjN_uBKh2%=<3xxj<BeGSb|55^uM4Tk_~Ps0Y(+^=p{4uO;|n(0~P9S7B0{mTS0TNGYln0`bcNPYb!eqs(|88evduR=JsbZ&N+{Dk~oS`?oa4=)ua<>0wu00WC<8J-Lt+4Asg^y3~)?Kr>(StoVkA`qgEALXcIkfZ<rEr+jg)J2#^{rckh(rpr)i8vX4bJ77Zyx7BmFbI#}H(v`h+R|7$x*WwPMR*Tb7W>g8_=R>>xX!b$^PXX*1_f$Ee?<()0MkcR{=AT+1_aL>nbwEesWS|Pgz$E`>6!#l`Ba)@s7IV6tj@Fn~qGKyRU8fh5PGIfog;#|Hu9$3n+>7Jh3lVBzG^9st0&3x-tShI#e)G`m+Tiodkao0fADodF85j)J3$&;**gu(*SS(@rRj-Quq15;t4iAP+8iax?*fEq+TWIx3ceI#awx?(;nuj1N=6jeB;YYZi?g#q$S+@$av=1|JPi%h@PVTLhVfg!++NDqlpm5&vR&f=?jfzgBrU5jcYN-!r9tZ=!i9`O(sGfBpTTR`(zk7`DdKn+|MFAep!jM+*Hjs*D@<GaC4fx!WDtOiGMIOYLLpA-$wzJq(ZjKo{lmArP%X>bN~Qd)Oiz<Pb!xL4u2m?=kiPvp1=Cb-lj2-*#8n+H(Ux6v5l3B=znNZ&d1=CJKs*#x3BPK}eQ&JU!~8Ze|NfO@h-`LT@e7CZh|fFy>!^mg3I$SD6Z{}rLAQwpFRwSp>%TNsd60<fr?Y3TS!F>>TGkw^Orc&gLSD0rYnG9Q92n>3?NtvR``xi<BZv>`??H$ap(5bA=V=4r3rcawtvn19UL>-wA_jA_L7)YqJ97vdh3<pvQJ{FP+Ec$Hu}z6{HJrcr@z+r6MWUSHD9@CT*4isZEQfUyO3$3a7ZS_A~b-jR-@e0Dy&6XSpJ6YnCAxM!6)gCG0PFj1}<NN%BJ5^YrORWV@mBX^cpqeLtKFDZ+-A!if)c6jm#ZnaAmajulE1K39jfoIqGHV1_B3zYCyt3+7A06s}bXm2d}1UnzIXU=MGoDZJfJ)O16I-Jkkp@tT;Pc>_U4hovQm;yte@ALkEa@DjYdl>P_n6LI=@yWcdg95?VTsSn~{Mrl8rf(}&025PyMnpdEbj`>D(cbmc$ssoFFcpjTeFmer)aMsn8}EB%yW<KIVr(-50@x~jTWk{K4g9~^<sFdk74F-XhmIuZGE`6kz|Huyh@39kQ}U~#Il}pquirwDLn#XN$4d@gf^8TM<>P(wuz`mbJOKNiX9H~B*V4PVGb55dSbVnG3s9S!$mCIGy{mUb5~R<?B4KEK#%Uu4n2`VU`g9xsJb*z{^-KuH*Uus?*fK{cNX?My(fqnUX!KBJwmW-|)B9)&<VB1%wLIcB2Aa%t8<#H|9d$m<4t}rY2@Z6C$@LnkMY9X0_1*yQVLYmtJF-@&4QtIJ2ICNX2xgf`hsXSEj!%W-(lFhIKPb{PoJK(&7>z`lDja5oMotSJOCY{GaIp<x^HD;2^J7Jlx`eY^;H^w~5HiTG31Sot7X|2;a>Be^3<M4BYON4Itg+z?4@Mz-D|L(svnm4~USg_lXULO8wV?CgreQwN*&V9mXR7k625|osYYb0mO}m)_Xjm3Qo?tIP4<GP+XS$I5bBoP$S%EdD<%zTl$GYXF16e5sTNL(=g<EP~i7}}HKNF<XE(Ao)tMeQYj_)o&BZB4cP;>qy{xqR+sL7q_AqBK;drpNXKW7RM+*ky*10^pC3AjF0Q3B;xJ;aRU3UQR8#ilr!xh}**Me|JdT1e_$QDgGyiw7V~QBx&!(W569<p&G^a<;U`DtCz#IjdTRN4jUV_sHyQ@6_-o*9EkKaY|Ac|HKb9OA;`TdFSN$&QZgK>QB=nZQwP`LqdsLPr8Zb|M5kI?KH{h`}ts|drid0p)uNspZ=3C%KPC}<)lp&kJ3m3NW<jlESVd8;2oP`Zz%oIQj3YGh4ud#6-!`tE^{AM)oqebW=Q$gqr&_+JnVxP5JVr2mlOyf3UdKy%`@0RN^ilavXt2+dB~m9onSj%o{An+<bKJk8dCp%W|o}s_r@ILa)62Aj#)un7u0IQfuv8a1!3-cz@+d)Q2^VNb$ZN_!8Z<>cVbZ}bjB+S@P~y#;0HrP)sqG6u1GYK+B?{7?CFks^uLT^c~LTIG2;%ytE)X^(;XNd>#zGOaMkHC=vNYfjNi}!&zjIDpnL_4Wt{50I{=0B_1nNf_9H44b=|JJLJD#76%S4di0P~Lx@*HI8kObMcK^{?X#FkQ#BV6`NT+|_3#Qfe5n^-;M_Vxd-l=o5&!KY(e~L1-gO0icZAdSa=&F<Wj_H@(5%`M)KTJQ2_ZB9&X5TY{(jcWhyUCcRQpAq*8ddmYnvPf;J$xDl#k+%pDm_1mXHH=^SAdQ@QCEk?t(iW>UIKCKj57x(*jkOyXoU8Il`iGSJN%y+*7)n~1$yf)5#Hoy;gu1XRD7e%uvwd-R#=<Nhn)A)6m}sDH0j~$3QVb+(DT7wE9|nxe9yv^8-%LP)mP`DfkgN`T~a5CiKW>YYFiFw37Knhs}YeQ2ftEMKoU?F)5<nU@1KxMpq6)>Z#}Ph?xqh8o9^QfRh<%Vi@Jw+ZD~@@D)VDFGn}t^Ks!E`C+!ic4Vb$?f{!A`%H7ONjYZmP8$mA?vV)}w9IOT?UtV>N@jCTE2BOBc>tZaecrnaLIr<;j%ehmB_v|dEc2EVIHF1(^c6j1cijBrE#4E8c;8r-`;Ee;uwyuAN+LV;;PhKY}o#aY?+=6)C7pd}EZme5<%f>v*imO7Gnv<fkjI!wKTIB<^q}veGx1{RzF;{-$g_2f2i>sPKS8@1IWH<8Me^be)28&)wvp#Scde(k|ak<zL=syfs`xgo=W(^ZOzzz`aJ}ZfENsa?+*%ltZBLYPoXwB4-j}rPo$_}mFwi&Q3-EoyQ(xA^@rVVF=sCJ7AO=9T%h_mLH$(4Oz$_=k|=cQ`}RFZpwm>-LhG6d`C-MtM}B=^ra05jOvHZXEYz_CFCa!N6;s35eknqX`LpaRtp4_+;F@06DTd$@#!Sc4_@;ZvzOywnP4`S3wxROOtlmwZ{2QYQD%52T~SDB?GrTWBh3&TjSYk2AHbv`Z9l$tqE8enGijHyFO^{4`&%UM_T;2C5Nu?Uwj8E6U&YNc*$$W(QZo_#EPbw+Jm&h;LR4p@24pnv2VTa1J|42m~v<R3-)?KHK-H!zrdUpLWJv+B;MqwQb{V2QC$DZ+ltnK-Yu@oT^!0BO-#xF8Yi7mnMMJ(4i&3v#iin%(0$x)~*l93i8t&{nP$c#T%DAm9kgPdZM5uGMWu|MeT_R-CM)CI6jE$Rd43VeFvxF7+nR^C0i+?ZFGa4yjc(lwY<ud8tJsVq44-x8z_b+P)dUCz;azYp!zcvy-Y|Y;<LDYFXF}LKkN?^|4kRY4xSDwAVIw!eR@qh6&EAiSilyyMNLVnF2Sxj=V%i})|iTI$tOAFc-VZRxG1zrjf6u<bmUodzE{qBofFCz31zsKy*<JWKG&XpFz#eSQzDnUY4@xq3Me=ObAdn^b)K`O2Ml7~Xp`9PbDyY&U3>L*qZf*4{$gTIJe#|Zk}<<2K<N2Z@<N|=F(u~Dz<;*p^djv8u6Gzj2Bgm^9~}r}Z}(qZ9YBovyiJj(KFd_begiJuUJ+6Q8W%HMwL_;_*ZgR<79aY^T&8+GQnvXhgfNf6f57tS67xB4l^wN53<_(wx8nxE>f;SahMBfShQPfE*s~R3;EmLmgN7MyFwqdocuJ?3H)Tuh6TMND8ZeC|T}SKK>NCi7N|hJ3MMnoL+hjg9=Pi-K8yWN%>d~b7Z)nJ+-jZ&jt0te;gO}bA^TwMN9`YK()uU_E0ASI|efSSTCL<oQs&4-{h|=V~__6^f07lhQC;ruriIsaGOIxC_sU4)^q>1wt*dZDL07CE_q>ZD5mFCJe&cJcET&!<sYA#ig!N$fFi@?#fU*ag1YsGJ)!1_X-xVVEi?^*zM2*UWXPziB3C(E-k)*%*BLUoOLoki&#{#aK5=&+^BW_2{pki;tWSjR!UMB5wmQW+fhkjUF<8}=s<`Hc~2@z1j9WHR!x(M<&z24)i=_0=G}D~~xy*EVHFkVu<VuBveC{WLXKbo)1jK8);Q+So~Mv&JZ%8YDB>v{Zw*t4bHPvgzr2-!UPsLV>{;<#wsOzNCFc3&CG=D$1I5;qtnG1UXe-p!Hk<b!uCUE;~9w%E->-=b~I~1t>=tZu?k(W#LX;*VFz>xUc}HQ@&d-dEfLuU7t;HLF59!&P+4rp-;~TR{3AqTmGx}0ELuJTo|GOsl=bpFs5=05DKuZ;&v$~(`flfL_gT9qEugRxf(?B$iIqcK=H99Z=78Mbc2DyCEU@D*4`V{YRr$1bfmAqV<bH_6pnC5_?NTXII(-`q&qi{@7>WR=((0<)dN`3vs^GF)^(+)U5&?Cd_(^i-nxDr#296pGmcgFb9{2heBo`=5uN5Xf+LFrV9ox9;W6~8mrzn@sUBAhzJwY25}x8FkIPE{F|ESfs;VBLsfnvoBi25#mqfxS!tP(V^h{8=vy4E2ky@PHVI(Q9*Mwj))kciTpnpT)4s4J?va$lJffY}2FluAZnKqi5fOBRkSUHIeK)j=PGU*Z_nz6#Dg!a4IFG5e0HwlrY5NQ(Cq_bd2xzhH{jd3D@9d>7#<KGg%hK@-1MPYZm*lBXPZ3D_9OPihFAAd4}fvjDu=T6EVh@(p(-^%f;F3r~wS{M8%Kh(|v6^9FXYdN-W0U4x<i5P{oMs951<(a(%oWehO$h@NL$1)P8%gx>uH9-8z>&yL~NGc5T?iLBM;JV}!(!X=-3#e5{4x#ok?@||s(_bsqi;r-vaEduaGNo%-c+O$%MtChmd}#$aR5XKIrS(+?s7`<Fs;P*pUr<{Wv_Yj&C8iw6&ruwgwV4>t1FC$=HLumny2NeF9=p1i{Rng;pxKHEB3LA8=S^k~%y878siEv?6lE47n<OrYUT3X+4ipw3$>#V0Rj;8TQYGH!&b88*^b?%r65EF{Ew$JqLK#W?;w>_Do<UAYAlpeBnVrcDnwEr}U2OZxsw!^3_wi?~iO_5XD`8M9xfX4u???dW^;cluXWz9x7D_mJ&6hHQ4{sm=tg*~K38>kv?S#EC7sGTyJk!Luf3nwfcaM;-*-rwu<MsCz(7|{GL|&O8p?%hS?0h^`(=J1un_;k?aKd)P&a*htu?-r#ka!4=Pvd!6a_AN^%2mQlqYG4g@6Mx%kLgmp?!ztjx6Egf+vJ4RI1vw(EEJajx`td28GxyvkOLTdk+ElZFG;BOu84?45rIMmb`|#k>;UfoVa@VQhtlBH<8*Xs!qB|1c#UV!15%G6td=OkBl<uSHjKua=>i#ZI!x6ef^Tsb1R$W<597*be`DQ&6B=XH3ySt(VI-1~G_>ykE8_4O>CCBZ1B+oZ;RBNj5D<!pV5{Ik#2!S(<BP1Q6a!Tc6g{6X6a26nvS@=$ys~i^Lnvs#YPGue4)q${B2#^)5WDcPG~v-mDn7_SAiw|`@cS&dlc^cJzUV)cNi8CEGYR3NdJUEsQAs$|%S{3VAW&Qc4LsP50VX>h#dip=l8R=AzHo6258JxPBb|ssJa7aJ>RM>9_eUrbjxhXhX@tIbGvN}JusP=Rutp5I1Dw`k%;o6J)UY+75R&hp&jj+oyN=MaG|x`;LQ+SJV-ev9-7uLr2112?!rTG?r@$Hc7f*s{di@q(QqF^Pt|k!=IY+Hsj5Tq>>1VMcrtXjpji`J)IG|Fv{h~*F{LxrCN<&@D3mm|YyiWG2vZxpmYcFy`por;NxC_~`QpT#a_x5589263x*u(`)g2-W^#G&&;7fJPHOU1-I<kI@J(=;h9JvBTB65N6s_62qzcvwM4#Hx94CPsf-u-#pE;=lD7iNo}XCj^5S9K2wE#|KB)lU0^WFJTxR$_$Q<hZtVlArZYG7?YqxUx&F=$~=LpLs*?rE?qoAbIK}WVc;U%u`o05=b|u;Mj)xxi9JMjM_i7?U$K2lNW@s&f+50Lp1XwkdqqhQ%u^Z1f?pAtcJvTg<A)B4Y=(VULq*nkV&vDFf#C_}&{Z;ZTU=-bi|2k=7#yICVoRhk+;Z?ku)E5HA!w~WGjDdOB|IWXI&a)z<OVXWCvX~vADFla>V(QCwqPZ~7+;8BU@&V!`JHDG7Md@&_%rpOJWT$}_5n2&M<z&%s3Lm<=ZKH*1Uf_t70eSxjYV1*MrXl?)bad$$CFkZv>6TMxD#_&eQ$rqzL3~1H$|EM-5lv>p1!{|xDXU6a2XK}BbSE1vv@UQ-LZq}wO||Q%Qo@!pYc7PLp~-V0J!={>;k|iJef$`pu&4AHK@HAclZS9LT=P^$_JEk7&3!heT-fhsx}V2&q~t87>pC;g-=8zDMSfGiO{XZleRPc!>S`sOqoydB3mUY&TJ&Oqa+~Zv)ggPs_DNJ<YO79h}c_Eu;)obdJH9?E=tker!mu=F|p(Sf-F(ULMjs#Rn~}D5g2yQa%N8g$|5*>L{KI!INF7;QpK$8=OW|hsW)ziHmuV|qs6QPgVYHiP!uQzW7AYqJP{dsy__8&y*`jgGrs?06oeY2L#*>5jS9+S`wbl$Cee{F2V+d2g+y;d^yu|46AdFEXi|wAp*)q2*J@9Px{{zlud)_`c6<DWWE1@}a)U>Wh_v}53f^89`EjX+eezP%FB(77J0!<nC0D;oP{#CvwzCVaQkH4>5OenbtAo^o08e(*7CzQ588x5*WCziTk3TD=RquSpLE1>ef%G{oXFick<jiPFNPvDtz9!S6K7k7gHkw9*#VD-1UV;lLh7&cW{0e669?5ewXQTPd&edrg<R`SiKG3qh@0S#0z|r4K@RiYxzO<<oy$U;gRr|M<Q;DIuu-1g%m2UiBA0UZDCWXbrVIsI+h2l5$iNJ&onLq8>RBrowHDDEq`rhP*CXS}^&*C_6ccNZ}^n2mA9g57BAQ~GjL8G?Hnju60kgLabR#0047ihH%X%sjZR!P+2B^s!sr(~w&$BhET9SQfh3w4<w$n}T$Wm#*ldB4w$m|dG;QXdL3NP4>A^m~o}g{%1tJujQ_>THZB*Gh#PO<SH+2Pqa}aMFG|>P(V%O}geU;*K~Sa3b2s{fuS?MNQkpyC%7NX$03+pDs~lT`i`k>}vsH?T*o?83_s_V)#AAP^2pK%0fv36{mTA>Vc>RROskIp?`&tejS<p^X$a#QGT!bA*xIp%H7<q`bp-UlN+JFDR5Fo^`CKK;2vtqa2r!(6RCtUNF;Ije2Jp;M5zU0f-9;V)?bHd(C1VMSIx_#p)E=-1uQW-D4abzr3uh~rv{LhzPbCfe2%C01~JnNMcqY5yT?1ir^~B;vwx(&xUjtt{Ga>LSuY{IzL2ih0g%zT)K=;oM#^Rs7+NA#c(a6dLuTz#W%IOk4r!j;qRgeS5)_9Y1mIvs8-guiPejQL_0>fk@)#mR4Kh83TSepkU)$}JaIZ(8kr&&6^n+kbfiPHe_d=1BRiKf~V}u<FdNP7;)@%VMP^A=#kIKWFmY#0vNkE_o{h^2wCWaiK==#o;U=>DD8h21s*b!P{u@hv5+5u^vtjY7G0ud=Z6^%Mwr=Fm|^I-I_f8LWdWi%cmzc2CC8__eunlituGeB&B&FWu;;mcI}Q(|ubQ*_BCv2FNLQQc&V*qcPLyQiF|cM}s>w~48~^%9o&o=ql>#nx!~*b*P5B<Q0J_c1O1Dj{qUr>r4^=*^|NOhMO)(RQNq>^1$Rm}d4?3;FNfn|{K3qa5H@KdV6iOCDlrxe|^)-Pm_XEB{)Vp*tw8WR{WBP=Sg5{`1;DUVqj_vZFy#=FIR-b2M4PJ<SQzL+@v8EZ`EwyD%xRQ$UFfj<U6KU}G$X2C%VT6gB*C5p4sMKnGC0--Uvv*)c^AtMu9bonq+LH~`@iLo&gP9Yq8AoKlfFU(}VWQe|49c?>>M=@H#fid6>f87OpSqd!vFBhs;-hJYw%A+{LfN%v+6lT>$@Ei$Jr63Hc~DMc)nT4d(-@&}dF%J*&N+|6GGBbGn)u)vRYuzoa;AAlqjL?c{)WB|4Pce!@(8I1$(_KJlc2k}Ra0enV^Gf(zuQz9<Yu2Ey4HO!7!nknp3ce<M8FOtcpnv8@d$)os$<70wM2~AKPvZ^IMMWv*6dZ4NsuuE`^BKS9Z<@H02wr&4nfB`v;7HWl+cfR2&&Go|r-Le8Txr$G?-W}~|)BQ(+J{GXDHaY8WX5a4;Jg2uYLB{;$gE@CIsdgX~XL3r~!JkU&$7dowL+LYga{5>Nti$)$b8jbVBxf3}FbZIJmHpY+A}$(~Us)d@=8$d)dz|0sxpLz_BB?@?jo?9!U}cX5g;%SU*$sbYqRVTBC>n6=3pobl3GDJ7AW&}&;?4RjgPkoP#r)~vrNOnjA|3XbUN`|bo4x_Tmy&aKiSrjIj%30ISC9Z83fzw3{G_@!IN<g_$-W11Hawb209K-(S?I{{<@yB2ly)NIwNS}?{}jE2$gt(X^Kh9~vTq-0F<!}mkXbi1-4~RfCTF;{l3O&z0N2B3OHf)YjFD-DM_mIX1^tUib6+nhm@(O5Q#6EgAI}M4M-m2LQ=n_y&eJS(ybpjiFwrBk@aG-C`LQV|BuEzH7&%XX>fOr(JLZ#x<X{u_ekD;rEZ`qW6O4OUx+M^i1?&VThccyk8WYk2BAYga5sCPxsYE!z6<tFR^C|N9BTZEN)s=h!tawo}8T1Ef^iNbhJ7S<8&59vI-wkh#n8*^dn0c$pb9--bwMOtmbZ3t?zq!QvV%cDR3~8^LFYKW#7JBwR;IWYE$$@_<G+Pq;^pdp1{=#>JtN;Jm25*P37otV5sgx$8j5_cr%@WoH<0pIoEKzr@uwAoN!eRe(LxNKnuF^Xzh7$K)&DLAgRh+=-P|>7f^FdkA5OX}i+}AGUF<*Syz}tSsjg6&-j^RdqL2uD`@689qJA|(n(xo#36=ain((E&%{tzj@h?gmw{@zj4Q#=4Zg4Y163RVJY6$f@}w}t5^D-&|nn7hVQHrY$I{REQk_k{^94m3othg1BB<8|H~=%Ftb|9YcQ;!2*%H@XKs8Ew<`2%64}`UmHw&a42*OuV1hMw!`0@CZB?x&`Zo9+70%J|Eh$(~X&7GRqdTRNfybtKK9A;Qha>TZy*ip9Uc=4zzdBd!k6n28EkiFGM4Ve46&ZacCS;S%oM3Bf8A{;`845=|QI}^X<E-De1{bRWcx|br&)qdy3TcjNR}4Ly;NByuE|t;S4>1cThyOJ?{e?{CCX9V{@(Kg;yB+SKe)mbH4zg(gdK<4`5U0%uDXW1sQp0osO3rhn*~`qj)z$ou90vuWSzHekcoZ#+#Vd2~qS$83pt))A+KCEc!tgU)Y%1%^OUs0zqo=*WYjy)Hs;WsCZlDtSIh}cEs)Ein4dG2qGLAboz!m`bMSz{7<DhBV5m{@8GRvl{CAa9)F`AQ@h1UI-)vhT?h~C(hC}=fF&RFy93$+{h>zSz)PNd<m|97t4EJc&FK@B)u8r$wyX)no89h?f%1nGl$B7t+V`Ho?T$Gc*4ToEvu?3>Py87urS`vG@en+1dC!r;b)I8v|7}EpMXY9QXIYoO)o?zRBk<>0@LEhbe`6#1@<9NH+hWTtb&a^huXVrYD5QHv_Exa%9P2loMLK2u{YRiZ9BQ;=PY<4n8;Ea=%IS7XAu#}8M+DD_JOXPdyj<lSUSfLtp5Y^X_DkrrG~rZz!iOM5@o}mnPS)bOHpjkQ9Dye)L8=hpQFKEVcof=d&Y21oC__)mdbW*uMG7qk8uM*pVVoUY@BcR7N>@0SF0hKi+y!6bFaen4VdfJ$x|^HlCjS3BA%!WsNKdePk4ODe<l2{;qKxliP<arjG}5c6YM8VpiC{{^zpO<>EM)I~)rB9wkU1k3_ahTmI)WJoriqtdsr{OZ2GeUPJw_~REvl@hI+(t6aaRls^ttm;X0hS%N7D|RWttp$EwCE=Ox-8KhrHLpMEKz7)xqgMONG-<w-xa;n5e$rzPR_&tC27(U>YcBKj-=nu8a&;xU0Q|YW3^39F2b)Ns%vHD*~GV(p79<kWlUJvD^2sWkc>wez*I5TrBYTQZTZY7$+et6jm!IJ6AydTr3z5a)f3JV)45MAxz~NQ-Ay-ErW}>;W5X6#+W#L4)L}s|2x3>Fb?ZU*OZC3!FilU95}**D}<<LMsyY*^`~e(KT{*KU~o6)vF?o=edKY_2_Rgceqo;#joVt@t?^@W>e!j%jSj`JWiFXGutPk8B=VVqo7Y|fn|N8i0oFfejv+#?8ZU1j41pzjIm4gyoKRyN!W&y!1h*aV#9O@daAuG3E%b|_I;vbN;UKC?t6e0)JcqN~g*dYDVIxq>rXuN+6KCIj>Qqmun$Nd!1+X-u%n(z|Z4ST_fKW$Cm;3)I7JWKx3@m2|B|twsDz{kLf#k0=jP*yJ&Vtknd-!;06ep_JRJ`1cgm3WPtfMZXY6><knAE1|kTprBD~BTb7Y890)5n{+kCgDu@KsayPg8VMg_0HFBy8|``oY;B6KJ}<d58^4!czg)JRyB+DsB;7WG}rFppql?Kd4w~c0<^r3?3W+G*HHEYsqDo$#0^&e-N<om3A06?5M`!7U5^IPZTT*KkL9np^ri^`-NpOqn3hg8=dLt9hf9i7v8a~P*9w_Eh^xAw@h+I@8TyH)e3OSJ!Onu+Dx7%wuu^gUlqqVEO1#>=n4mL+0T`*vG~HHs#fJAh1|ZJaZE05``JCn)pR6dR)BsBP1qTjBFPiKZdh84wSLD{n;35(<nGw=)d4d)+RL0Cw_%c}@G<d!jmfI>(S!(alDoH`s~Sf_4@l)8i;>X%e^m+Sl=bE=Z`P?oF2)jNFsW6fJW(QKf>AtyfLxn|9$1$QWXkk>E$xC7pftRK6e?raS=>2t6BN!Qx)M_W(O>L6mmICg<$lT4hGwi@38UV=W;Rn7|1u!)zU0t;oBxRT+OFtt5X#ZyPO2!8sUjh8z`K|ojgJfdXJ71$GEMP+dz+$;Cv$+<E)7vmBuS||U-rjK#7%V2T>^&MZ&vKs50)fi)3DSskl1)nDkuXrH?m~6W2w|msVGizO(3_%_M)OM5kvoVb`uY!=`d_%4``%-6yX%|e2>CD>7DN0t?hhn`{LIy^AdBh3Puk>E4FJd2u~gWLt@`H>zbBX<@n0~V@E036pNmBL60z4ue-2rwE?h60yH2X4Rq=R9mt{KvveKZ_*3mBpM5~9|8PhF&ra8=pP1|sv}u79ttS0bAADBd9gHGVM(bt9>}*T;8fXh8Ur;Wl)n5hEHpbp6t~MlZPi<Xe@gyX{q86E<ts*w9^~_u2op5u;+X^D~UzU?J)6T@8<3{z{>z;HliTcW3W*hZi)+Kfl_vh2E43|>wAfjcMri8>e<C3wV<9+P*183i-jWl!w*R{oPr;M_s&*LiUr`@@ITwI7PuL-nY0D4&<3KFoTkOP3jFx5@6QdSb**o8SToB*5vo&X<+BKsAU^LL#pc(7lRJyZ2|kEzq*5h85DGnh7lg_6TxSj%<P6N=O*YivBdiRPLUtnrq<)Q2cfGAts#yb_eo{)&^!q?nmRJq(40b_rs_07~evJY^TV9~1T=JVshF&lHOq5sC1)j7&RkSV1lkhO0ptK>%8Tg&y(Q+b*a5+L6zuzlQZC3lIGmi9F-kup}J79ia!D{Q<m$9Gxv<W+8S{7UiKcz0|KVtS3YvPRRFExV&h;hL4HzH#lMpbLl*y<rI;XnUwO1Jmpjm&nJi{LNCoRSr19LNRV|jAtubQ1U3Iva4bn0F_CbXX(UNz6sjSF!#oRv3L2V@D7Z4xu(Z<M+BsqNub0g~1vO{Pe2<t@(+O=*OoVjAo{w1iOIh2|HGy$kG1KBQ(*|Ddk_jIwYR62gQ+<#prdEZ>$j4K8TgOZrz;w^#mJypx*+^<f??EQfP`oO0cn~zm92~J<#zJ|l1R2NI(M&8vc^DJS&@<<havqU(J%AjcsR6`ZLNH9jL{zfSh$dJVimH5*aE`k0?QangGFKU5#VD5kFcHin@pm#pp@qozhMuWbH`b{g{3$5Bgt|dOLIM$jJxONakD!F7u}dZaYB@q*z0BMW_kj@#PeVKW2q&+@ya+O?!?9#YPz2>yVBa@T<|fQbU5*{E#5@E?DeQyEp~c<?VTKfbet!F_>fM6VQVXA{!cv7}4R7O6?6mk?l%Ft%r2J^;!3;BHEwIN4$wyBD9fntZi%CzIqcuau5)w4AqxINe3D>odN)T;oipAT7^%~)2qLBz}*%5V)P8bdC4}@Q+Q+AuhK4XOmAV3Tv1!Iyt5k@UZ4|C8l(!nGYhemNAL_-wI7~>2igg_!OB7u-e9tgJpKltocpH0NGrzFxiQzvGKEJA<*z|wOdDj@4lz13B=j0muh;joOt4B{`W?{f^0+DK^Z=x4R;?HLYbZN8*vyuL;ju;7&kByF1v^q8cv|1pn6htJwg==$-zrKSvk`t_H>D_TqmP{V@DT*F@r%JIjWnC#*CEryL_C+3n-(jmWeJ-sCTz!-7wv4j%HuK?AU9IPN+O}9hxq2MKdph3($#4G+Zqk#{?+`b%xjKvJ{i-8$rCbeh#aM&U=o9Nm4pyCBWubGko^==E9vcptZ3{QhkR@$(t<cYV%D?S>WW0}xZQw1zmnlOY>?L}n-&8^zU^lDI85xu6FcOVj2lg+vnPZM0}z!Qrl24)^nE5x1=A-0&X>|i6J7>0@Z>*tUY{>Oy|^3mvkejZ_pVG?bN1~JrzhshW8{S`zk+-!3Y?L}z-hGgI;5%jAL+h433!I$9wpB^?c?uixC{9P}N+sfjfpU!W)9J_*@omLn-(Ao2J3FRqWTQO1E32~Upoz|d+9J>(8KZ6HRdSn$R!3(Wf#>OFvIE2f`b>k0n3EK6-Q9iN@w&gy*Rqzqy2=-2pTO>g8Zd7?62<Q_4s3-DSC8c9Wr&U%ThAqQb0`(Mc{fb0JEl7PTP2h)NoRku6v$kcNRWt#<p}`P!^&^bJ<BmK7u_A(?$x5Li^h|^{nA{KRyC5iu2EPOgF^qjB_pdaf;Sq{*M#I`<qxpQ)kLSU)rIr|2t2P~{1~LC-(L=L$`kD<Klpcbv{R@BAT?+NULAy=7qwA_@Ot=We`2a=(RQ*Jql5UV#SQi;>7d3FJ0g_K{0zX}^rB(AGjMg5?89f4JtGrOl&Sd(uK?|ONNi!U+d~G;^Le}90MTB<Q?_~|wuQC_Ae5X}JgMad8AV7nem;0#q-2(ChI-m=wiUU!<trS{dhadn$(Xl{1HO^^zjqER4y$ZHCIGejEb|SI>0xLFafy|AWZevt8{iY|Yba9foY(`(uT#De>zD7mf$<&fFj!13(LFwmVxL7dmnyloLWMsj1{%Q5GxJzcOImSEHi5ulpJlg&?n3zi?@YyiII#zI@OrP}cp^g9Qg$ltNR&31(2*0FMd-<bQCy`u$6aZ1x_tSgUOF+$xE&*s0$STPyqfKlE0Y>NLQ>}vhwoDbAb}{0R%|fi<KB8ua-0PKIo!E{8l^}s;oMUz>cH3e5ravME8rrvQ9R8Y|6}cLwCUeGek;Ge652a#-Z;-D5SGFkBOmaQtiBB-2-$fv8m)231%#5w6WaG*~WB@N`>Pll&nEyPXvX9fvAO~riH<V*fA39kC;EsN1>CW%-*f`mH>7LGCKGE`Qby?xCt<JYxkM8+^SJqj8s!>NVEAgakOi)XQ_oHbUktk3Z1<b>S=!~-u*69<6woSq1=MA1B@67L>vSP#jF2)UDG?fZ0XoXJxdIDAwpNz^`@!Q=2CU?I&J;&KIvYH~ol(6hv6>yOon8emtDulu<=W{$8@{xkdL&z;uhEB-Y=dlJqZb)h~gn~3&?ids$jD}ho8OBS<Rp{!>RFJCnQv1@;f~f2s`tgMru-aW(;k$13t)_qV`|*oA&=F1HRvcziGhhNcKdKV~g_Jva6}nw^6{C|>s|wi0+%`%G5#R@?%4VN16CDn6n41L;B-EVSf9U|N(Z7J<gV?8U5VlftG_^ln+iGSHKWY~pKF&&GJN2WSq{Gzm{la!&XJ@2~NPh)BK-8HC*ps;_A$^VWpk^+X3xMg_<S&EulWP=Mny6+H{p+04$ikjOo_`8xk*7_4iyYyaIVWToA%9G$oCl@f@huDGyb|~3X}ELpU%v*PV4|t-If5AhfMJ+q>LR@Qzx83xH4>iwK-j4kyoT(F8UvkTi$($TZ84{y_DJYUxWB*NgcRh}iX>dr=N=-gfSXXLig`4;Mo7AaEI$Uh3!`TsOlbutExl-vfJds$1S2m}E~K^LEJK<V*2hJ;#tC*LWsrX5RWt5=4Oi7}<H#vCL8>NnWZDanS1VGi_98E1q7r~jF*LJyOIid-3f(a%g;&)64gB5(Qu#T^F>$&kj1!qxnry60NZ<K`q1muKWNIh8`G77N5KhvBKad$JNbIE8%*+-+B#CP6{RCdaIeF+XYuM0x1rA4x-VXo*KzYt8i)l=N_sR)SzJLT-wAuIpeCoeg8MG%py~Kij<OP!8l*2%&$evx6Do`ozQz|4T%hF6P)b$x^ab)fjy!gH)bO&SAzcY8-NCA2gLQi|)r(wzY149}LZpnQena`2hz3KdBo?lt~%Gg$b_aLDp=4OZ;t+9ABjNR$vSI56Xv$P8rz~HbLhw%W5Mt#r+v8M=#(XAYP(^uC1_sS@s!(h=p(+9)ot&+V5$$Re6bBt1UpT%CNJ^cTrMiWVc8CCX-Ub<>*drWLy)w35yf0#TU42Xvn@+2}fz}hw*S5>{^D}<hSDQ2(xqx~f@R$IurBG|6<@{Dx*PgPc%C?L(|oqNFdK^XcW2>lK33*r~Pe$3P~Bjo-**jo&m2El&;_9{bajV;N0y2%pQo8z`xAbX9op_^wdfC5`wn&<5V;s_c$@uAu&!9h?ymUvZwHk&C3D>vt-Ql-=d4+rRjp`BUlo#JD?9ut&U^2Wp0_JTT4vjSJ?$=#)b?y(Unqbhfw6f?HQUwndsD&ucoQL1;1U7ys>q<bo5Ymr(*%gq}T^TaA*$(GZjf{A+LXp0;6!;Uo_2g_dWC^0J>Hh>k_)X{chYFx2tHbJD-!^yjp0?6%|YBKDSSUl3mtG~P$_iVcqtMZ>^isg7wa0*t+i{;`3t{_{0f}4Tx*vIBMf;BcFmiQKzb@>u*VX?0@&Rn$x)g?HA&D%GOIeI9Cf(LkYYb%zu%DMLEBE<O|D+vAl?yB3oFE#^gj>s&qWZAv$^53WcTg-+4vY1Z+8=+999z?LTjb2h6j~IanzOW#KOZ#B2O15GERnQ2q<#+U1bIR@tQmTYn(k?4Y5Hrw<V_3W4Pc={<!O)3bp5PWPZ<YuPWg?WhRvjnbSA_=mGMs}S53Bo1wXKX4F#v{dSP#Gza{qr<Rz%9(MAP}t8&d#N08{{u&SG5^NQp3d7{PDn+XOelOU=ByIdg`Nkx@(s_>YK)1>shE)}SVW{=UA_w<8}F-gHLVbu?p=V^LuvQhJ;SQz!sNj)Lb%dT~5v%$Su2D+G0H9Jpy3A1I;O;s8_air<TTIMT{L=}7h9(1OTEJHzE$9+S{tAOOiwV!I=BCgzglT>u3C4m%rt1+yD@#Noc4XY`Q}n$<bAFxhu~86T%51QGNQ*am?X09;m)npK>3gz4y$sMo-Un(O3IF=3mD&_NVJ4d%Dqj}4mnNbUJ=CPL{9Bd9^CB7!->P*7Nlu(<5DgiUgWeF=@~jdt{ep%tm-WxJz`uNQ4$grNz;Sg>f${tA&2_mR_mSd3#$%uaw+ny)oEB|{&h-xa+`z9UZ22W|QrwiJWosWTM???;G3V~zlnbCHNbWnGxg-n}rZGy#GyxB~k!`$A|yq@^$jLlh&97)OYZlt?gvBne8|6drt~spM>%xKtBKmyQ4#4LhpluI-=Q4qsaP>E3oMj~6{XG?Za6!xb3|b3;>^3z7(lI!xuw1Ur<xYSL3ahg-FEGrK1fcRWBgkIP7C<QPFf#?kX(m6<fKnS33ld+Vc-1DedNrW;hs=c^SEO>eZPaDlHs>+e$HvMjT+a6hvs9eFRl8NQRFZ%+lbO&UQN2m|e~NWaV-@fDMlC1xxGJ2+Z|h0onZcHCf&5EWSKU0dO`+ObD&D1d2KcAf|{AFzuW@U6!XT9Dc-p>Xw=wqzNV?rBpNN6Wd3HlA2G8MAWA>Wy4dadG2>tY*rik1G<D?X43Bxe2)mD2UIWoI(!aQaZud3Mh6Q?>Fl;KphG2hMaz%S9YyXdco+$J#6QiB(I<e@5!jW((XjiLSEXq&Cv;fr>bu#Ad4K?%+@sqm4#oCHF0|v56>!tQs8mWfiU_SMHoO{m8z<hZL0&z1XVPd&@fiPD5HL_L(smCtudgsAf<MAM1RbPVGBp!nTR83nyZo~T?*%>8d)f{73Vp#3n(V9jalXc04xV*BDpV47{OukL^6!H9I}m-fA+z<7!J{Y<@HPd0p8la8w<yAuK+8>3={5TjLBLErBKWa(&4-^>&PS|UzCco+UZnDDMl=<G72(JjP_f7i#Kv4v}}oh(zxrzzTPC}G(e~}Tf;hIc-ObjN_-Kr5U@6$`ycrDi!O<_AE}IF*hT&brQ5JqNC#BmAxMDAq@k1WuyMlVUOv}^UeJDA#2DS2lLyF}#N)1_>If~&@J*;i6Yh9h#|mVs(@`U<oi}B|nBYoJQVT;4^6X?Tr;UxEx@fHUzG<tjX~3CVM)foDXT`xS4k8D~40vHW)al(-z@5!4o7tmR)66#F_rg$(?4$UTBlFcJs}U7nT8Q-3Xx*%nR;eVa9!1jjOizHf)GqmGeW4Jjs*&|jr{l&Rh895PXNf>m9bw6U5r~DWym!m$OE?MqN<L<~<i5F>(fdHpqu@B&Rj!*q3-O<YH@!IBhFbRdWN046dnl=(?LtoSm|~TD@>9aD!8_Q5@TQk7*QVpG8-Cih8gOcF@2b<aoQvuZ$jEyAjBW*RO5peP13QB)EBI^b#2NV*Uym`EhuAz3D?~5sFf9y>oS6)L*D=(H^$z~B=eZA9h>YEzE%)_4xRP`WKmQ1al{JdBickW9{4^poY!)Xc#28-PBea#z5<oiEziI?Fg-k@%0LhL{JYXdxeuxzkJ3Q3Zl}J3>><3Xm<#m(>DKhX(+~mMoEMzEDN;ApMRa<h24TKU2iC{JGk0*(xVBwe&!fUAO6iP|ayo~JV$}N|xfp-VeP%Wz&qPhvFQsVlVQ(tN9;bgohu0y=*c0MGa2faPIVH{%F1tr>+MM2kokqcO1P*+Z2B|-RK4=)a&`<y!v`*0iLNe+JY|7|0~xBzIeC`w%tTZgz6PJmi09zI_bG*(X0unperY`KB02S~#QXN%TE>Dh-;(%hW?RYwvKFQxP^eIy3Q0{P?RE7qS76?-`KdYWGGD%c4DbT$BXS4JN&a~s$WuaLWTcdenE>}pz{h$tzugd(kPltf0L1~5JVJ^(!c9$o%qDH+O$LKkHsi7XCpUQtr!BuZf9A)&os(<y&ilGHQMlO&Amvh0!`md5w<eZt?4aHr4x?$-}tj2*9laWE6L(?u^MuB_h>$N87*JzwGLgAMs9LN%5~qq$gFu|{nnx}uH(7CwSQ@gCum&1e85xpB^@k~@R}RLeZsCeKa?>sn9v9Q7Wjbvw(p_s?^^&kB1s{&mL{rj%!POg&Jg>c5w%`RZ#FCg@<1<6sm|5CJa)1_y&RP}OSiw%zk?QS!6ojU3<E-<#{p{Ja~wB?Tnt-%SeUuD5PCN$&Tp3`n$!W|d1qvzD1MT(wPtFsS0>oYAmn0uh8FS(YO~j3I;=Y^8m&h&WDTAZ8Il1Q8*LL`Ecx6eKBBhB4LM5_}&iS(S!7V;E~F{$8p1gc>9oKeqCPVHBzSjaL-7^#?S(Xmmz%^%muHAv2kuS0GWJn>5;ptM`hVS?(-UB}DnujfKC13auQV%)A?=a(#Of5P-~tclsdC|4l&Tt&bK$Z<D9i8|mhw>aMuwlq|J6{FlL~4p`6M0IQ1!p+H+*vBRq+S<r>GqbD|E2(0V;`+e1E|KUBWhW7)Gm31*@nX3HX0c(x6c^<1Tf*c<^vXy@S2=XBL65KqHzeq^UUaImv4A@f$kAe=A3<+1rz#Czcf(<;S@6+$$Onn7lFG1@h4pL6$^s!1NEvuytCnpFYGl#qj)F@JQhJm2L7r{_oT@FXV4(11b&;)vmPo16IfsRABrFT=I{>zn8Q7MA)N4A`nLx(v6%fiKzx=TO=MNwaLj(kT7+#oZNC`FYqE$Xf<%DTHiq^|RZM0?(WP%4M<MHC5kk@KxiKuX|{k7IJg4h<v^kI(~SdxEj1)S}e-l^QNLOxTxSBZ~fbCcu~SN_^T(hi|51<`}=Ve@zsijPkg4HCW}=HoQHvBra)-Ua6@K^)1;?>F)sI@R~P4&%ePBqZSTZ&rIxg66p<9ew9~?*k}*NnSPogNGj`=>68ti>IsPE_(5V|hH5XC2Lwcm<m_*Hd&htl<HALMD&oqC=UAy?=#k}T(*Q3w4$T0yM|=_ZdSjVWr@K%{ABDUX2Qo6=Uz|lK8b*yd=zhNE$BX#av49txyjOvOxqv$tOuJSer*ns@pFQjmY8@|hmc9z*sHiaoqC~?8VQv=0a|MgU=lcINSlNms75`Sq_+%RpK0!qSnCAx|g)X*{9mP*zKxwk84LKQMhS(D{3rNs{GXRSc^y7~0RLW<+sYa}|sv~JO9?+$s*7|7ETyVu83vwZ}<*wvpkZm+iLIbw20+`O3(>KFR)$7at1IlYWJ9_J$2NBnBt0JsBv%EICx#D38CB{arb9GR)QAJ`m0S@WhX3!P~6{%_2iVm|@c*LB>zI%2~6STw{UtNRMS9|D(A3>^WrVfsD>^XQDbOV4C6Xe<TWjJPG{r6R@!XVc~P?LJ7Rx6vWZi-EfdAG!(f&bz4CoB3LfZPnc#%gm`26R?bb&+VSQQBu>Yjy)B0cf8WTL*SAsdMuy1HTO(0i1uO>9Nc{;?=HBQ?L=e!rc@3Qc1{4q!dtd{tvjM$cuOU{94l;L0n~n6juf)*+WJw35Fw38h8$N?<P@R*=AiACkRUpl_V+vWpyDl%ST7g&l29>)YE6<)UY2`R?^$I95_Wg3a*qZ8%+!c%in5jyvn$Ta(~?o=rRk;p#WPfQlJ$Zr!o~(B|gZ@w!j7&@gMqV9mQH+HV)=HDOE_~+vA-^F@T+|%vx=9c#rd))YgJ{_`_FiMq8}NJnRV;NKz`&EZyE(owGvml=d|Q_b(4GWtF;Fs2T<uokFGdWckTctcr^slW5U=T3oOC)Dy{1nwhgZAaS8BzK}FqbsUN6TzZPjqyefDX#+iemu0czU;3-HX8NMg2o{HZWMcs8cY)@!vnY4<Q*THsiqH!IyJaI-@Y(bFDgo32VdXu$6Y@MQp?eh!?eDj!$iy#B!u<_QTAu174FJbD2Vvk=9cU0&uo6jU_@t^Rjn`!w(0Ayb*2a2~Z~>J?O>@xDH{YQfrtZ(IJk#5BY2eT|0#xL-nD02FbZeNfr12$!N!MsX;x>B9hNA<b5j=ulKmVb3Kj&z?MQ;-+K!say)ei9wM6N6S4#fNo1RR?pjfq^jU|S&`e;RJtkeLi@?}{T+p1G0~muLz0OHo`QoD7XajMWEDrM@j#V3s@c8l+eQn*NL}Mi5P^=>R~0rE3<DfG#)rZkxf1M<FKieSa=C2~yqS@w2vjl&IGoOiRO8`1%b<*c*-Mx0F&QnUbQEY46RUCIbLK0e}OS0^$O}0-W!DuBi$bC<M^G3>`jqCmrSe5_kQ$J?Gm`MvYda92C6h&ybxX_r7mOwR4Q#4Iog@r8~Ei>{RRrsb=RWW*H;w2PFlm_wv6Tu=mHi-8~o^1z~g)+)t-JI_D_o4=|8O-t#D#S@NTxgm6&V34a;8eJt(5+xy4Z`k<xPrIwY^*azj3uEud`x2_ro!)sCExPb59(!Iuo&(JaN-H>G9KpZJGgFepj^IaGhQp@fz!gr_2xUcH!M6OO#j;?i}TNsG6S*TF`joa|wC<U^?bRz<JcaIb%^_C#oj_%NT+l`IoND~-m*-4k!s*$Q{w>!JPhW?~;mV%En@x^$uocvUR-tQUeMUwoy{XPD72VXN|Ir)Z5_s}_XE&&lCBQ%!loE?wdQ6IaXf-G>UxBvc_Il4GCERx~~vJv)I;P)<}`}qH0bZvc^g6_M|V=4JuyXep(L%~g5U_C@s@DR};0}DmO1If>bGN+s1Hwl<xkg-kWe-J`)!J8bGx=K`6S_|denOEKQ`-a^Ye577veiVez9ZUF6Ldf@zq0zxm<(DQIp==?qvH0LiewPlNT^~Xin}e6fD!pvxy&RDLJ2HQCm;O$2<k%nC@kNi^O*L%z7BYO!zO2x>(|7yXUypObVYAt6qDNhDg5%#Y=IB@mFY=P9;K8L1m9)g-@>~VSD>w|o1=8%;NUJhUQLssVQpS%DHbZtPpC`rNbOCwHc}%xRl2Z0ds<9y0?x}{)&|jjl<a31a-Ptu;=p-s`=iJpoD4ombDgk3V*lxCo4Q&$(6%&v?d$+R(8OGQ0AzPexk^x9Q>|-BK9Utk-b58iquo1m{ytmo?nJdEZI%;jI88SCY&AEXH5Fj|1sAb{ZX7jNg{|<UssCc-V_JoIBt|kW+M1a7%4z_~Nekx4fQM@_KgTY}JMzq<m<dsttQ7p@2QH(}oc|S3#7Eh((7xP#yi^M$3F4t@=Hl!yLM+0NCS&WTF16eATiG@zfLb<?*crX}qpV(Sw7KSdTil)8<(fp7;NmJ#4;o-3tkBP^wB~ob`b54m7BX%IG@mb|e)Ps4fW@<c`Gfj_2H?l3uqB+dUOrT)RohT?+$An^`!Zt$+1qB5rVzITBot535yeAFA*=%OAJf5{Qn~Af!nQRz^qnT)!gk?Cb%~~4GGN{L18n!TJPZbFk%~mFAby(X`@#!h@Zqo7L-49ooK8sNSeX5-c70d0X1T`lbCgf{CErnTL6{X^^;DAl?unYPmgLyVyH=ZHwxd!<;NC$`9z!1-lQ4C{XO4Sn-kz_PFIyxc%s78<HN+cEq6C%`%D80Y>T4OFgmtHjCW6!*Or_u>2C%4Wq#25w=OV$wvlbO+|OwpVc6(5x!`Xmij0wKYmx?ERvSq_gG8;jn$Zsda}<wTNCOkbOPTTY~HGiQe<G>diC9XmS|)LRBptqSYO3Ja6~QKSG71F#zQf(i>6&#g+H4%<+vXoL*fbzN8Fx}YiXpbe(N?Mh>6)vAgJ(uizqtg7l;3)3*IvRbL8#m4}<u@D`vMGp`a4FVwXkg?TLFgcGu9z-<!g9KGEzqbg43;?Av)rAvXsCyj5FO`$X^dW%(9x5VDgj>%LZMPEL?JR#X=2lEi`?~A)zDXQ3g73M=O*wCUz3+8=cO7X&85J7skv&S$7121z+$^Zd;JM(J2jrR_2ho<n+iKxjH75mg2EcV%RpCJAzxXYsQvEJ!#@k!|KYVW~x$+;y``lMTjt)B4?;ecM-OFw%pHu!Q*-o*eVndfsz33ivkR$ucCn0>u%_di<_uLo0b9Vjs9$!AYdoY=Z`|x-=3{tk%yeLf5eS)DNc_>KNj2;r%W$6@1QO{(Pi(~3SlH@)4M{|=AB}q+aV*}clDjD<{G;^UI3&qTDiIjnKpj#{vwahu8Iuk{cR_XA&&|T%o)NRxEZW2Y5rzje+W)bR57#M8!>5#E+%F4EqThWEX(OpL^)f0RPY}w?|+bW7MQ>*Np!es-}jjFXwW<rWq5B6kHtcf)*nXO`16_u~Cy{KgEtGZuV$ki$3NSru_kiyR*X@Y*D|B;_ciJIc~tkSSIQ6`&wt@|zXiIY}(b04{yNu`Ojf1{XVPqj4Z^Jt>hFT3UVdZn9iPt7U`A!Gk$)&-o{QU6Lc!wFLs`<EPIrkGQ=TtSy@rQwT6*_$bl#U^N&rJ0bSpl@L>>uuSSv=T0Jmdf4A+uV3GZThW8nI)VS`goQ(N)s5S4-c27hqaUtjN}@d7Gyssi}@{vv)sgBy=i%P%nE~<Ard68TWD&DS_KnnCfLM;a%}IMtb2Lg)E$ss9*#YM6b}aT-O&*-Pv?TM^WdMlfj-O}DU+$5%do=ibS`EGBx>(3wll-`nHNMcD|2ap6$@WT97GS!&gEiGW$Ug=Crq_YLMR*!&T>?leLWt=VV}5tRfBofny%@=?B&0(bx0lBF)ySD4k?qv<Fb0;$rLp+EZ}fpU_?Ba&s^om&L;7(Ng+3J-hFeEXYdA@Rugv2Q6?M4X_<*3>a+~YNciTCO(uQEHWI^S+DsHiYbxDu^>PLTV=IW~XS3PNs;V~1{-TIfRp!)IgDUSkKObv0oIFu>&NPB-R*^<VW9KwYk%(C=Lz_3l+9~p^#bsh%Hkww~*{VJRMlBV~N}qh9J)Y)Fd^O8unSka-88n!Q_Ds*5eC@38Kp#BV)k*pTc44uJZ7Lo#V$5T)OgbMf5h4U5czz#P25<lbEwU4cM79I-l6Z9KKmqvy=y8<q@TdqW@gA_i2L%054-gs^>AC^J0lN2xmv{~l10a?SD<i_=KL?h85Dput>Js5xgiuB_xCB&S0&E%K4mZHzVTt&Da0y362q+&Y38w&DilQE5ba)wP!{M;Yg!kkI#}Sa<fn5SvLb~J!<_AF8@G4}00}7ZxCIljoFa#oR`=g6!K(dre+BFclz{c+g$mf8T`1!>AR&%jTH7S~F(#<#`>BWg(^MfRmsolzE_S=-Kk51b}HXBQqA*w*yO>#bw-3-d?yfYbj;WTz6Qtg5w&8a=v9=n*nu?xna(Y}~ruv$gGZDqYNOJc1iVZCqjS*JDuZR1#|F06#h^mC0p)w)?KkyM!4!~|QJis=XFOw2_XA@v;aF5BOIp=-d$0S}NsgXYI#u{4Xdoea$Gf_!+U1C7(_zO>b+!bCG9T8(C6pbFHaONDB1?P7ER5{h+B!k)1hJbcu1e&5ha-kl2<Vkw~O<3Hs0Oy%9!#MZ1@Wj*9TI6ML=e=0z3QCjGHMhze&^Ccw%2oQyDj?_i{l*`xZ{v>#iEF!RmiU};3fB+LjbS08#x=!bt^Vn=ojl*|tReo1V{!9&|d6!(Ge$Op@cg+5#>L-pMiwcV~$W4BvL7#WoD5}BO{`~L$y*K4izS^xLH=$^5)9d$1Wq+hp%>sXNeddfv*2Wws`xb6|*UvSb4tm^OK}^K)1&2L%w<AE%Ff^lOjg+H`7nz)j!ix~7=bO(ZXcrt20^TvpXZghnhLRv5GH6#O{!}bGO@7Vw2it$RVQNEBHn45rYYmknyGT;JdJzVL*-ZB=vX_ucMaM<I)@(voCKD>X>?X&S@g#Z|sRsmFi^cLjDNLE;>|8XTji&xWAI}6?5X_vLZ3+g1sc1x4L?JPXRt(I8fjBy^p+UJ`+zxhbc0?_ub*QxWnKBbl1mi#eARds30|I$C8cjkR&GUW4p+}U>jm1eMm5@9IL=?;@!iXaV7yy8QK)?V15a07$@{BFT()-+#)kHcr>RsK_iO#CeAZboAKmVkh#YTc@i!h$rHpZ!C!Xx05;L~)ZNsD1@h%{wuLV8`d3o}+u{JvU8V`~fI$cW~L*eRG79j%d(!ZZ;*;a#e@LOB-cB!Dy1c7s`74bDlZysGpB;51uoy(8>DO^V0y=+Z<6l@j&jF;S|RZAtf-aKb?r-FL}K6hyGdkS2S{X&0MyG499K7ABmNCMyY?DBzOQXJ}h3Sn1-6?4HzI!vt|Io;+nP5wIs%xHihp_kFJ4@2JM!%(_f}i^@v~Og04uIZypGRm2_Pnamj?(!tToDqO;j_K))`Qh*qS*<{MwI#?UaDzd5FPLvsKfw%ZI{zvtsxdqIV`Vm?X^EH<eS}%i<rdjto)eto)vpWoqUeGo3j?G0PAc<)=K4|>Ez{#W=GDp_HWqR7WelF(lvUjH0?|>Z7rrl#`x0z8waajm-eUGLI4Y}PL16d)(&!{FE{rXMZ<W&>L@94?M1!=b$`3#(+=1}9<dIVkLP2=PSr~4^%?8uY9KB<i?E2JuIE>nEKD)z27a|Q0IhcC#Su<ug0-o>nH;M{+okL76vjf@Um9D+FQ_x`Gd(rfK2x6}VNnJ%V)$EC&yTpND$OscvC_;o)Fm^p5xMVQ|(ov3%_E+n8fUX_7dLlJsBtN<91mUr=Uh618cv8^8F(csp?*62JxFAtebu&Jy#tjh)^;53-s(M4>xMb48p9l=DSr+x#)vCDr;b(^>3LHD?9Ia5%tHq@W6963zY&Seyymu*kyJe)%#edM+Rz)20HW{AdHyYX>v4g8@W9oo)GJhOv`upoJ$@?j%PLe8l)FrWaiG7%m|va6Dt$F<kW>E>7DS+YF!=6^*T=xVT2iOq7Gzv)fot9OLIS=x1IR$?8*r-3W%GeSBk)HABFGlr4_t$p^b&8sF}gTtJ+9KXMAt1938tl5t~3oad(Exv@k_wY)hqpsFc@!E7LTcd6??X4xpyk|v;E?T`X9*`SM`zxHH9<Jxy+$H!MUVIKoIv->IdDbOIV>F81I`KbfLEip}P*ti5M@}nRjkopm<mrj9Fld*LV?UUJ{YBq{-5DE=cqS@bC2Yg66A$Zls3--`VNnNgFANj-IKEs!mu0A<7rq}}J5vYb8ibcHd3vF^Rh*VU%5ubIapGH12S5RZQ?z8M)FjKr`pB{H%JU_#7d|+=BP!db(`O&$bMAiYd_7G7NBHzYKsZbBO?sZ;sm%N>Rto>^Dpu%HbO0vTc()@eHKSJ4I1eJ9jKFAceu63IfG=)n)nO&fq=u{nYeo@;zAxCU^W|VXI@bzkgwMFX8Cw}&SLK^#7+q08;W`kn<gtxi)$luGp*<qe^?fRdO&a{^Kjs{<$gmp%uG#?XMg4>dMN<13Dw(;fA`CXZ2x|u;UD26dJtzvC7Yciw`$;Dzgy8nnL-ipp`w&k`XpE0D6SI;<QVYZV+F_plN#A?uV|N#-9_&Tx+f&LY-4x!Hh*`cXU9K14`y-^Zy1Gk^{-sIIWuMz3^e(nZEt#c}98goTdKTPRLt@h8K$ya;R?1&lkuWXZJp&n={NAMjx`P)gWm|Z<&(osLeWcQfB-ygt*L0VrrWire@Y-ey`;bE{NI-!mA>>sN?P0JfAq+FXiVpEX;Sd_5bpF~EDw3bDoWJ|h(37abn9s(6?gAbAD353n_Gfmp89*ZKzt1+H+AtCcpT-f61IWA}HmepNH~MQ?vWAfb2AO8}v+Km?&4B^0a6DzsJmJutU>u1Kf&dm8Do|FHyKpf~d{>mQNs1v@YWq<9d(nDBN;F7yhZALdQT&=G%ivlB`!$$#_<neaxGqT{xg{5RLVvLPLjaK~Ov%W~yNEvzFM!UsR#AOaz>+~K`8w>xueLxzA+i1|qpPpS-W28;fttFsV&p5LD(30)jCcU}FP0E75U?q(1fXUQeWNaCwwQ;vBqz3Q@uud1)qwWOyW3yZ@w|K4#vA%w01_5fwj;Uo;100S&2(>%%9jDFk<NWinx`QA$Mk&1#e^(C&T0`AG3O7|2VbV>9xA#45}I(ayP(cfSxgQQ2%VkGOQ;%N8KJrik`=a*UjX@{<5I2Ixtk>*!YIH-;H^`qJq@AW<ytKgv=i(UF$yYZ^Mvn@7JYUi32lGVsh2#jZY6S2W{g8VD4Og@FCZ6e*d~UT;cz5ikBn9%H_dpC0-_2M@0Vsew8YwhwIbpOH3&I=4&}}$;jmU6o!k&jV;i7^ZD!dDd8Oy=A6p(;2>NiOU9t|2V>Yhy#pqc8)G`DHXQ#-fa!!7VZ1Cza^as)E5OSr!3b_MMm(#+&3B?wT4XcNH0IOydhq`1J$~9C2(|@b@BLXZt4`p3z5V+?HzvV{BPw5UcychV|ox|Op;>|tWPF%?56&X8~DbRp|UB!6wFM_ronCBasjbGXtF!3b5y|I%*dgVgo7{VR(mH0jNA_ed|{(k?jdH1(cdu+Blw88Xdp+sj%L}8?{C(c0zy?3lDUY<hn;mMgu)Anvk=Kk+IsHDp9dHraVl`EU@%=JCfQFDvq16>5h)aD~(oN@PFq~QHNgxwsHRNEQ)3wW%`52Rje9UpNnNXMAF3(3A!-b7l+pG-5vXv7RSYDH0oV|Me)W25bURDu4f(JKx?6H&pFonP#o(J2<g3`oTtg4G%~x7Vwn@k>6QwPk(mQ1ynsv?XGyk&8;jf$1|Frj!&5W)&^rF6dylv)A{nnTrf4lZ-$z<VG9hjh5p=Pz#SmE3mQEnqfuoQhbDKsNqH}Ya3wnczGy>!HJnQ;Qy>2Tc{2vRM<u{uUF<gHk^u{6O;y|G0H1Yox7qrz&ylh|KnZ4^s9tD(V=N!3z4)<(!;kA^AJBIP&4f_vpck#RbI$c^|8=QHyzvQYQb3@Iz+_$%zDVkUnNdQy!O^orDwr*iJRO<B7P&Am>tQUX_1^V#6qAa6b=2Kr$l>Lj$7jy#U4qO3qjNFC3)@q@2@O;4Z#4aAxu{jQkNUK5{a3*Jca%hH~YO5$-b5mhbv|0loU)sO-4*`K(mVs!iEmh!3Th@R<~XuvCq*h6iAUI*=KbV8r|Z#hf||gq{45YGdqL%2sySSKO0ng-}RI@wtjlzx@&*n9-d46{`~CMOgHnEK8DCP!j}vapAh=s_Xr3bKkV&N)yKyU+`|W7jm*?07J!iBJZ056t?`_|k8Jz9YG^^9&?>u$OQh;pMUk2L32d(!%lhI%af7deSP)tQD;m8fLMv*JLA${_+d*U%iVR6k3+gn-^g`tniO@h|TSzOC*na_0xx`7A=*mQb>rz&v#j%xdZZA*ovqwBH?8!NQR@mefZ2#$OzZc561}~_?%=eNdkds2zXLQrY_pw<s1c`Ait)n0wckeal$oDMRd0|y%?mi?lQ?`zYX*eo7*Nou$!`bic(=ucQw(9hnskn8Z*4PUNZnqvIL5(i*jA%7^-iK~qPX=vOkM1DPOL=I8D(}#5cd0=M@lNMsmerv0XSZbEix_n_A{+(CWjcrbt~`kBBVy*fC6S~~{L4zGc1~5_D@{fkLT)X&kob+-&kb#;&Dm#Fj#N(4g!^dM9$@|EweQHqHYuEEg*!eXEMst8d_)6Ogv+IqgI@-KSQ)=H!|sR@nzDGT8<2hSS56~qo8=uE1yPvFHL4!)pj?F8lMS!DX7($RiQpqoYU-yw=|if@U(o~w+$T!`o(7Ubu~2989zZZ3=b+ykr{gi!-<yszjxN8<;)HihRwrZfDsM^f@yBFs;0H}7&^19$853b!Hh8g=r0pZ@xjvsvW>HS9vzN?@>EJ-(XhO@8kuUT#Q9ShC)=}L%lZ2=AL|O^)QLvi6Qv2{oghkBa22p{|T^&JE@SeZ0R>HMIboN0&8B3Xji^3i{uE+%HBKO<#P0go#wX!ME4Z6~~7emqtk)XzX9bl00U$|;1;Mdf5OZ$saP?&avr!Sm7_j?cxM1#91hwMSLHbXs2!}xwnCDWZU|7Z<Kt0?_uqqh2u9FU6dv&M~q4^`_zAX3}{d94}L=E7}un?izuZJ+oqKt}d$d6?G8{lf+yFYl=gf@Fh8p$}RtW}eo1VJ^*C13SjLb&3?C|K2WR6V^a%QUgpD_=7G6<J1I5<N|Rj)Ar>_79pW!%(XQqfS}sq;qrs4ZAuHL3d7R`DAeIVc7+p*K^3=XqMNDipd%j$-e<VXmxrR)<+9rYm!kl}Qtvtc{ag2Je-sY_z+1irjq=-!iqKwsTRQ^WpKhtO3+oJO2<zi4cZ|Zspi4WjL0P~#?=eAYrqf0cTnJKV;ABI?nyH}=065zn8~V!3I~##a(w!ifmD_j)QlaPofutu(2#i==t1QqeJMSa1cao=eUWz>~Jfm?(45iVkvZCj+!<V5xfm7<zoB;&Ks|MXo<V3txmVW+{|1Ob`EQyP73z8rv-c&Jq4?=ew4ttqMLlpI!86@b?KeP~RII)_+FNp%XoGhQ#>!$q99wEtm==_e;AF52crE@>u#PFf1+H*SmEbNzbdjoO1AlrG$KrSmex(*R`HJ;6H*Rs9tse5WM*GaQKRCBu$vA*MfcJ!#3HTNZ01;>LC=C=qiAQy5g|F{WVHZ0sW6vL;-z{Q?OmArN@HH)jT3#AsTjc2^JGOch6X)_6bvni6;p=Ku1S3fjnDu+NO`pxvTtPC8nsWB_<XK62}{?mdt4LK|$2l7n8P=Z_rbhuwjgHh&7w$qs=2vk0HcyNdXQWY>?Rr%B08Egxt{69s1enW#R#v!u&Xr4`Yo@S?2?t&GJ4BV;nl}0NeamZ;WQP+{yx}{|@L)4e<0t%E+aiT|kmw?8ws2E@T+>mX}o?WrZZ)58I8tJjEp>c-dYZ=qiB9#FZS5GzD8m_+xaYrM|zVq<oSCuk9IkbWWR}Sp*i=>m?9O4e1SE-A%JL}ka)me*U?K^<vv|v>j0mt0_&b;1$MqCy%B_zN>fybsOtCm7HTHMB~x|oO<A_}Bv8DLPI??Z_jA~07MrbrA6obh=H@4N-e5B@ybw2!K~=oH==zsudcoG7Y-EnWFMMvwhCJv_PfHhwDp)M<9$fhztO0Dhv=Wnvi|8FU5HrnI4w$%h$C=LF^Dq|eu%jlydB^u`?b84puUxfS8R<j5v#dV68;R&om!0X4XPlF{4WU`?XM3#?cx7IhdHrOuH!L;(NpIGz!<m-Ey^tp`V!DQ~O}W;Xl%I?6N{xE6j~TE44#2;7Bqx#9Loh<c)=Pjp-y;Ot~aFBZ@YtNN0My}Jtz0#Z_4rA%qKgeKb-?U6G==bH<2PcoHi$vkFcL0JP(cvrp=r5J6dsOt@CM4^B{o18JGt*eAXcvyz$R6T<tbTeR!xNtf`r*;h4>8uT^eYiplCHlV8ASZ5Xj736?tGcba1Hgy1F6cw<$N@FUM0#w3D|NcMyU}Kfl%ed|g=P#=_IPN8Pq|L}6Ed-TceYR76OD>6kg|Z0czrA1ugqsvGX!|dkxkPjs<SHxL`DDYYC!ou$<*O;z$R|_knD38>RN;5qD&^ku5yqymkj1qU_XG;@bV}FF#L?lRvovV5+N1)2~;=PQgV#X>IzOCg>(8MNIy6gk!v!4glSx$kE}j>TRg9%$7>T3Sz{!F*&PXX7i&9^nVpuap08Ly0Gff6m@8Whci~zxsC+Y?h&N+L8B@*sN8vB#y%_$L#=1D;;VNVrNr-~b)T)>F1=MF2FEt8w@<9p2R&#aFJEzT<5Dkw;HAjX%MBnX#gLgOfckbu`*U+TG4T(zd60VRAv$uNikqlF`2a$i_$*J!I5@=vscCIRd%_xmy5kY}U{(@VOy?e<|M3CginTloQ;gP`px6%A4i{LP`zTWYg9Lz9-1>#&GfE)+;&(7;k_YVOTy%yj?b+UjvKY(Isuc7!GCZgKbRwna0!3p81F}z(lCPn2^AZtqBJ{+vd>IuASBU8=vwng2pb%L;KOS(NogjKLL*+PK0De&mlZ4Xl!>b)=E*$Bj_H@w}A9Lnz=5DR-LRrFb;G+b~+`Pi8Ym)%jU{_cmVRSOz!?5&d*oraCkh(jZ{DYjc$wSdI3*#4Y5^Buz>=W1fKIAyMGrBqE~F?qOX=+nv#Dpd|=_;sxgpbYb&R+pA-`G=fe@=3>f<9D080s<fX2m;zQ=YcEOEiY`VTQ)H^+Y=%oU?IC#BgR7SFTol=;wM`sQCt)xX&kboY1XV8P$iA}2-b0!BC1`XH4Y=#{95MNM!?d)lFkm}yRHE{X%uTG6t&Uo<WgIdkyZJ1r(_F5j$|3XZ^AR>Y;UBK$53nMFQqm<8uksHmuybLA;Yd*BZ<-Wbr**pyaQq{FoYk@o&2*ExN#3ONPr6xF>=cz-zW?@H_y++UL#=EW>5RpPzY+8348Sd<j5>dWQUzm6$NzUTIgq#K!9^tSH1WJhScDYGd4q{S}ypbNOCmtJ>R2A{S$n{2<XrpNiVS9YR*Su2x+2}_&3E$hb9BlhR|Tt(Mi5#(1S?L>{!pTXS~mrzva9c8($$u3xV;F0UArE!6Nv}74Ql+$Y8?|xqODM!vR260Xi`HqSNp-$*IyRC5EjgNOY#(|73}k_+30W4rWJoaW12DP!gOB(u>YLOtfWTvgpoIfG+D)qWC}7kPa&)%2Ma~$<A{$U%Pqvef6N9X&qg*-g0EiZdR9?ai;}wjiY;Sz=tH6k#;?Kl-%){Ty;zw^fqkKJFamP3G+^xy0e;ZGe4;NAAIN%+dr~#AceS+nUcVMN4&s_DHL5UYl3DsWfRSW;X(&CZ=3t)(+Vuzg2|%>q$S(EzDrsLiXj^gWO>8EMLq#PiZO<u@H|={dNtAY745i#rcwW!Fr!an`LCOipfB046N#7b;OP*6W~#6}1qi3BSw_?k%74R1yO>YN{?~kODmu>@5ci0+(aAkUL#9~Yw!o&-US19<{yhg@9L2wz;r}8Miy)}7dt|@=P5h+UNa3!Hnj(8HqY2}Uh*`S`W19Ioqt9Tjkd`>iYwh3THAd9*M~7)TVrcy^2>T0iA~MH#9gKWbK2o&mvA>)5Lyw=s?$nh{F!QMvS+jWaN*hT;T2Hp%P);@);N&KTnB>%^1`0?8TAvSiuDiT71FZPyOy#n{hjI~IBxiJqEbK^~yD&7erNR7LyMYD2t}eNgQ-p&OknJm{!U}d?=+}GR8nq((l7k>ZiN0}7pG1_9tD|r~3vmhBuT)KCL{m*%<dxh}<xzy}X$=|ejTPE>88o#+`A*6ub$`PFJL1`Xxmn_`4Hp(}mOUajPuixn58k6AlvpBcM@;Yt<vw=dqxD=_<n{*<Gxs>pFDk{WSYL|>>8B%GX?nhc{;8y?<2_ViBKL~JWBLvp7~Am$R((ja39@BWJ_?Qt>nX^s4^X-jT)+KOHCt;)b@9{A&*mVcb+zI)2++uf&RT+HZ&-a}H7^MHkK0G&1IY05sDXy<YOLX&RP8tijqKtYS+3Nko0cMlWZBW&*>40tG#wbi<kIwVp=vnRNQUGGL2}r9E9`6N0Suuj`$UV@!tUEMQY_)A?0mE+jg)bpE57a&Di3zAHsZ=y`BSlKG_zwxC9iiSPsl+5sAD1zSJRP_){a<pGzw|PF&D7NK6`YQor(X%C1(wV_o3ygk!arDV6|O1Xq)PxCBa+cH1xWil?J<^ouGPAk*N_~nTy{j!NF43ZA$REZK8nn1qhV{F>qLu-iNu?{gdhvPzR<{mE@?srTN>25p)sHKx$p3f(5Jh>f2Y2ce$mYMwhBpaUjE&iIy+t@zV1jhw$1w;n(IU-uZ31ka|3CI5QvY*o*ahW@E*+AWvyD{OAHzX3`ziYuVq)<bV0=9={^E*5d(l3r?KkGxz{X02am)QQLQLdY}00BZ>S48ON-|HDs~aj!lD$r<ND&u0@Tl87AgqvQ#f=#%G?NlzhhEM6(0vN8L-wocXurb3X!OMX-$k_3peD^7*wi%y<%%&4#LvV=A9z+^>4|1#Gmw<s162ec_mxnb_WhW6Eyke_WtAIHvQ9jCQ$Wa_**DIqsM^5F)m`BIs365Y*a*XWP4S!?{Ns$9>1d<O#hQPs?H`{h^IV0Z~2XP-q4GnG`PbaaA2VT5h&ADkuzu{V%9gy<)*=GLln)%TpB@MY*=0Z_`<$uPM{4JmdJy;I4Q1n$V$_0f2F)No=Q54VOEd@cu<M*YXou3@G0b0Gbq5kV>vhbY(as!i4Gc3P^nB^1K2I>h(la^}YZ!0RrjNp7(82WCL@ch#74sdNhi@P5Pa<Nb^@hFL2b=5o3CQ!!cgt<ST*t36mTPI{a5@5oCjvN>}#^1F{}W?taUhiIX|1iRqYm5Io_jHYQ<70>-yQ=6%LY6$$ci8SeWlwZhg>vRE^#SWS>u84H|MN@|TmbzRIfeKe5j`|6%@%`+VSvj?<g1mi>#D=4WkiH$zh=qv+-MVNmEYL%BwSkAc%yNYZZ%#GfHNO#)G<l|Nu(yh|>-Jx6U^HNypsLob5R99!y*SMlU^7nb;?ezg&lkrfwk<=UUFnC>uWu3?++#`+5)QGfFwzxeNtj(_R^+DV{e`BarsS)0`YGk^m&9)+b9@$uO-N?@|oC3rV1+^52N^eJ#$K%nHO_fomMI!R((2odPl>G5inpCYCRp?#0plhP`viQCF1xPc4jN`shVbp*QQ;zWQNclL}wlX?HyJFLtV;0Y{<K(=@d)Dy}wrA&?GPtXeh2@$x5>j@Gv#}!O&$6EFm2g>4xtQb0C!4lSWQk8IVU^(55CPYX9s6*{;sXiJ3KzISu0)y*8B_0dLT&(mGsXk&8%}H8XPeAC^Y_{M7%yF^I0aCK58Tm!4kfB(k4OMo_^lWrk3`Q}pUl}dqF5DEeVCJU`RHnt;|^}d*jM1)AQ@z~%EC3_tbj5u=1JqoPZ@E?PQH#HYwi-|dLa)Sxlk&NX%zZ`W;e7i^wB=oAz`jwP*BA@_alK!%!;egJ{=pBq;zmwNMPQ?-AzR26l6I5zN%|pKb+iQx!@t9|KO6(SFftY2E)bJ;{rPBV;~X(>2ItdQ~VVM+dK%c%Gz188y)!z@M_Rb`;JPlK)|86vKt9}XKTJV#?X%%A=@7O22i2hc%}p_<vEmv@KDRC4>bwgnv#iO8C5XJCXS!LCZkUITb4C=VCh{vhzn&1IoDRPIge3*xVax`Ry#vdguoAWBLV)DHb~_BzBIK3U&m$UW|$c+0HUJmZxE;%xHL{0%zQxreK9tSj(EY;F@vU&%k*u#%k!mq(7~pe9rk%#s%Ofj63!7Q7ZmNoZNU**TUWfS>ZggCCr8!@FrgUUVs#LojHu=m4MtQ8-AulSYGoaft^7u#v9uY3L`@)k-V7NIqAFGnAW?k;rAJgdi>nIO9;&#5E~UA+Sw>XndqkCu08Gs<jRf?TU}L2T;xEjMYP2Of$9_Fj^}?v8{VA%q{6!T-gih5_q2;ToCKn?Z)yI*a#?^JUT21Me7#Qi>s!7$^FlOZbUbo2b1K$AIm9fO@pL-;8GTNI8C0mJpNUA}KD1r8c=zJu8t^V8|?g!FVwefl?D@p;`+qM<G?fIl4aVWc+!j!5W3P7ZR*{PyO6(wI;F0+Ih4Cn?p@SDkTNvR3yI2Jr%IL$<MN`p*rA+kIml+YUOv`bEP?|T~e>+SZjU_+boR%FHWX{4yDEXG8g@)imqKqSFy{>z%wep{c@xm7u=U+kF$aY_=5xwXsA$Qe*vU%mo3MP^1NTL#c(Fjxr_XLIBAIVT3f4?e$mq}7YGg{=yE0^Z=~PGB73*BJug4ZqzbQ?29#!{wO|Uv_SWJpJ^LA+a-HW2(9`5|dEJS@=lO^C`ba>J8FQ5b65`MUxu%d5wkJr1oEbD^eWwcB?Cbw^WT%e{YL|DloH=R-aw#f?PcKp$>S~+?5uVl-T#&{~+fUjDcyj`-%wqIB|k2Y%PYh9y9~|aZTb!*HKkE+SY_py8f|ck#b^8RmtmA70q?WPuzcft}UzlT%+y(0t3Arkl*><z-&SP6m;S&juSwRER*aGGo(5nUwe2;o{oHaLUW@_w)VdCpcV2_ktK;Ib`bbsA!z^WmWRKm-Dco9<h0z8q=jjlsu@}1$_JlY(0=M9wY(Eg(nX;sY0^IRn3JbLxbT()Z$py5V<eZP>Xvt956Obqg3aPR+i&;I_><asOBXs`M@rBq4H#C1Dd(=HTST~W&kW&sbNJFwEw(WilLNAE6^Ak!y%n#L`H@m@$f87$grh^i*cwt=1332^1_cI9LZaI>%X=_6bDr18a!BCQt42P&&7KCQbxU>(HUXc1t7<R84;Pk{M2tbehN;n_oxHA%lnFKZi}MDlkB0Z{58r1hpQ`yUGy_uBi;uJvJW?iV_NO9>DWII(hgw_EuJ&Zg8ou|<K#r8$xRMsfX+Cz3NRMa95=+Gg@9Q6Ri3`nQKyv@cWqAM&Swq?vYK-j+D8f+|zX?*5VjaapN5;Jtu(e5*j~A^B1mTR8R-#lOAWM73r-*Q<nVu#?F2=Gc2`^O58HN<m6YCv>A)Q(#88|QDJYxMIblhdBr*#hvOClcmBEe1=5@RuU9(g3823M$#ymF=0IPu>aPXr&#q}I1my=4x49N_dIM1K)#n-=&vZ&3bd>O6!NKrM<g>;!-l&Pb<lg%85kvF^k!E&42ly?q8t(Pw%>w-7|n!f;jt+peKwi%fMAHYl?r)fp04w419-JpYGn)+W?bzXBsylTPRf-B`M;MNnO8IVA^SGw!q3MTD+(y>Xf*Fw*0gl+hq<$R1yEj44sDU4f)N&=F%++g)a#oZF}5^^j;}3>lI8(kGOtwmONUrj1Fz40-FLU;<h&ApiB*ZU6)-fjH|skzRg`Zd*v}=`Xqd2i+El^H#}l4DA#R9W)w7z0~lKUrH-qk<#AB`qRczIxWFyT7Gn^0UaWy-z&kl;SI~;k029X61M`z9D@jz#=^|Cm3Z1Zis-;jN_Rj}bb7sn9ub0Ut5fVc<ewaaAa!uJ&rW8##1erYrJPw!axdm;^QE6j4wz_~g}UdlcI(Wq44A5Ty)H#1)k;-!7t>L(K*qe1-`OsNWxXG13%$KVGm-{)M-|&Z-Aw6Y)~ru;6is2nJV@+{en2#)0#}3iuBZwDI|I=>mTlBwQ1G^^FKK_=XYaYddhP4?JPWPhqG<=3h2$tw>TK~RLFGNDK)--4c0!VWiBI9w9_~%D0cHmY2Ra=dLDV*T8J#Hz_r!xy!H%Gh#u+B6^rxyo!6etV;hVu=0vBM99xn}kSknhL=m_t3druYf>`XfR<Xe~}kkN<<pnR0Z67s&ggWg5yYK3RqYH1SbnLw}qt{tu8yJbm!;XF)`*i5ct+Bo&BV5krFLC{4?Afc;^yGgA)No8^<U1-MKJU4VEJcM{*D+2z@smPeiTgE4FL{aNh_5g}aNWoKuQBqM`Pw;O2_xghwL?<@c`%KU(O9~pcm*_?e^i96I6o^;5U?7<h!6=~B1{Rhq*pKMS<HhSesy2?JQ-MXP2#M-aMF%3<tHsj~9!Gf@PY%mki3Osl5&G{srf`zpJcHmR3~=!wHKFd-v(Qy$7cE)6WPRnz=9=W8Br8^9pkvns;A6sN44+ojRS{UH#lWHp6;5GMXZ6RH$DeiJ6}MSyZ2rJTj;vYXY#{R}^<AM%;ukW&Cw64k)Qt3~45;9h;+xn&y*hHOhf&doX_8S#R*(m^XXETy2jJ<g&iCCx3w5LwH8luy0r+N6IpmmPwdgZnepq4&OghcQxyReKbx+FP<JH+Sm~EvXomwKgv$t7Lh~iB}fG}bwPQM4fa{!`c7K|fe9X8q!Et9s---_S~NhWmt!6HYAh0k4<o_9tUa9(?stpyfjBUg4ilwAMnQLfeVeSH$m4eboBiFP{bUf*l<`rWh}U^8PMS$UF&=p+PE=VTy%IOu^|E*hbBrcK79LCJUQ`2<r8+hY!qQ=U2P69(B*EkDLUQsHX|PUK!AmOTQVV$m~?0j5Gp(%K|lLwLoM9cz_n@8}58V*@IG;hxUxnu@UDZP;o<kssK=Vs8|F#b?>edT=$-SGONN!B8xF#C)lmcs!<X4?Z@e*~p?gKCB)vt$@$>pnBWHn|1D~!$FZ3Gj(``CaabQ&~y2V;nP6g-*PSHo;wEyV*o?Myc-+p(t^qW_hUGboPz^z;`oU{Crg>T2svSLn2J1!6e~Cii4M|U9E!nMm#@d80F~&1s;L;&&29l@i+>|EEC74*2-KFHUxCi7DeRJdbi1MfQskchQ@#<zON!dwB?AmVMwle#>4VZ5sWkiNlUGQ;qYkt@Fu2~MfNb4hjfYtCQC7rj80tOvtb8fL+<2pnwXh-hNajxfG?1>ySizG}WG%-wtkz<79j#AKi423xoAi&+>dT)VL3t*C|3<;lY1TQgYiRgJesv9>lJ#UT<hq+&WbhJ;G?#%_D5wpEHF9oP7BM^lb)&K<gH;BR$$F*(GBl8TfN@nq#73y@Jx;}Z-W6~g&QxNcv1ayKqxm{f&a`Smjq&c8+Zr>5X-aQhNBBy1n`X|gZ7+|%Fi79dn2nJ-#{_)h_3_lNEQuC1eyGEd>P$g%Uh<_`;rc`E%Fn1*%cs;(zAs5szswEsue3$k>whGk%426vITywF#{KBpgfN4Jhx3N;jxFzAc3dQD018zJOPb=q^LPz<t!xrStf58iOnev1=rDKqR12j~m${ae#!8pz(C8!<+;^2dJbG$pd&*71Pj>n-dQmU-8!(gItg_bnWg%`K)q>evVv}r#cPQC$1@=P8o6E^eJ=5D;=(WQYUh=(Kv)2;fj@=D^uR_2F6IW*17g@*18k=KSN(-Z2m0;LEbC*!>>*BYlu`aTxU8Rr=&aJ6kh`w3DgMR(W_`YTU1i5aZ2I}nm@%S_@OBa@Zcr3&BqcaY7qSH!9SqMVsbhvYhct=3Y(<5*4_sJw5CZ!_v;5FEh_q4Ek289?tjkJ`nhP$@SiMZsJSSP{JFNb5}HLan5OEOPIWr2@R0NGup77D~MpF;rjO(SqpGryJwrN^JTT+XPLP0z`g)$)R;eNH^<;oSvfa2?KuM0d(rpw(D|)pTz$z{(03PO~XJ&1lbK1(rN#3p3hVg_sDZ0S+ZDQO!>O$w%^@Nj_iVl=HAC-#w9T`1PM2FdQTc1>lj>Z%`-zN076I2^)wD))@cbp>I5;JcCrI{1X^k;J@5;w$PQ*tP)bj${m{;3wUGHztrNdB4k1mdU)EIJ)uF7lj$8SHaH#GE-OX0$Tu||zw$}KR-}Z;ii$MDPIN4K)Y<H+WNm~iYC42n6giaPRT37aAna(i3uFah3CI}ljrZ_xM3>j0wzM1p%iR1C=v(k~?%-H{kn7;NKM+J|TMU(hWUPmP8HaK}Q6wzALY0wm7y%O-mqK@iBIi*p&qa6^`-m(JQV0{%`G8NljB~>M_m}^0c^2__ETv%<!LBOeXXi6*{-Q)Q-#C6GV7&;f>;AEpJaT;CJ6QlwAZ!7Dmm6a06-gdb4x2lYwK4Kg>v-4qIFK2C2n*`?R;eF}tb(iq?%rmONyO5`ni1g>tW_)Q*`}n{*|PNLT;k&pQeF^@&zxzl1JA8n??D|BLSz=={6DB#tBHrOdh{F`T$+S2OY_c_<p?J-PCBOe$czbi@tO4#_a+*)HQ$}=eqx%u6CqcmE$7|i)$prnTPnQaD8c4X8uIzjJc|rB-72Cq^hT3{J2C#X=~s5TW^-N8#H_)I6)-eUtsmb;_i_KlWPpb=(R5!u<XuFFASf&Zd}ck+C}KIH@w{^7k6U-}+d-i!cHlw6$AM6}dunfewhx=QS9E-{A8C>O^g|F-m`31;Gl2E@O`%gO1Y!hMisvx(4mNln9K;zuLnG~P!h~i3F~EMrI-M4_f^CeB!65>Lu0jmSABuU+IA)8m;P{Q1Y4QUE_&HJ78g1M`VYn+Y-h4)>qmeHR1Lq;^%wYlJUg%`VA@ky4AAdjYA#UQQUN}14sMNGIln7&wu74LMI91}F+5?_ec?|;MN<Mni<^ep?{B0*lr#NH@*Q6lNhPG3X^CLrs1+FXDHaxO0|CkQON>)5~p9+udVAmlP>ss!La{?dh3=Nd{28>Z;qJ~?sjGW^YgR5Ff$T5+w_nFurY6Ah$bSX<`gqBOV+jBjp0sn2?3$*Lc)BWOYBx${*3Zu9Ap#IbD0<DG|gCpBCaPvYrPQBcxPw%H4zC?CVSjTERjJ~y*%x6BfzBM0gFG~n)vFA=<Ai*k27HgdS9d|aHfAWqi#uoRyh+cNL2ld2sx#_yB)$Ajm3R)7lA52;}92g)3;?S>1ZI20a7I;WSzYg@Y_FQ5J9}+VG`(uB2zeTtBINbj}NImem2@-M-_Jc=1p=oiOKV;Q5zI|xEF^EoB2h?|tmQmN{tpv&Ey=6!UECJ=kTLN}Ba&};E>Md6+H8vkT+^eXsn%_D}EU|>zr+0Btb`Hr8mlUXsQ<{l_8Udmal+0-04m>Luq(l1pVm{#hfY1MeS(qud3w5zPX;3Au8?1-S!bhnJgfKXGEass}5CQJ+=x|Q?o5kVqS&-3%L~NK&N@f6KA%6=di%2vJ;JH$yE)}h(6Hu+O?FVS=<=J4{E6!=$?zJ|8c6xNicKr67QIYZhyRZ(pF3i^+z=5K={kbx}!ro}g)VvwX^pgT*2K%KFUXOyBc&>38>UVjB$%VH4gz#*fu*Rk99waX#i3u#vl{Orv)Ofr1MJGR^VEIW2<<4%2xVcKU86_W!t$gNmh96gP6y@@Q1n@bt3F^#{qhbv}vFcErbapj3KGXE^Z57r~gjkO{7!U|djEl5^j42lJtrY#mgC#tNm$>zwqY^9I>DDh1l_AELJ9ND0?>PphFL7ba=Xt%<KxI9YXRX~3NDxtN_b#yK_jVzgyA08AZJtu>n|ikM!MbOrt-_>YX<gV=HDXySuW!B>bq>&sU*a^%xl&!=n9I^ua0-w6l+p*6gm91yT@ZH0d{<4wj-$ge{KSH^s&EvqICR`4EuOD4Re>I{tUDgg23SUc6i$rXva8Ue_vGLd>z{)bFPOf5TF66$m%zDhXrC^uk=I8?oClwz7!p&lL$?+bt(>0;!{U3JJmS9^kdzETyQP){2|8ylAdGFgc9mF?$>8kkEe+ZnsATGmns@<KM&he$amDefo{C>Kb#BhWf56B>c^J_}mTUn?*4C&9%8Vn4)`9e#)2=n8L3--$wT4BKN0lho(&c%FiDa%iN2QgJE~XW;snhN;hM&VxNzktDxyn_3$W+(sGzOkj;5{(ZVOrH-sse+8<3Q0$!+BH3;RD#=?SSz_KthUBsu~oz-NKfdTlivgl}7xlS<XveS^|SPBZJX@#Ma#z$~Iy57>kCWN2#AgAuT|&q6F&O&76zov(1O6<&Zr8)OjjBb+iguW|^inWuiT&n+1E1T85lK{j;8D4-leH%1PSYKv~|%4{Fcc!m7s3>Z4YM#y24w2tDDv+PenS6mp>7-{Yo*QadxQ^%rw7Zqt3njbNciEr6Uz<LjxEbVXm)Ea?Md<4~V-k~REIqm#rvhQTiQzETv@futE;s&*b~-;84v6-m1z$^_%81)3#U;m2Q&6WX#rjlD?f?jVN+D|1dZ#q&^GGq0RN-?HgTQ^`KZX;C@KqBhXKd3zL^J(n1Dknty$0iXHN)#XDkJnX1LJO`eDxd5QyAwkfKj43nF5&AI|S<}T0N!mfL!VOTj)_<Wr9(#sZ^-^R-(P-8kY|gA&w;XJrL*m}p(BAAvzp{C~bgJEdG-EdkA%Miw@1{a1VgImA^~jnt+cSPw-EQs*HBS9pb3HJ-9>bHqAZ1xYHl=;jAuAJ?$?;2tA<O_3X(K{OhlV0g;^iaueZQ_sFq^=d=Dcx!{P@qQVn0-$MmASVjBy1ZXr<phyEN;>|5Ob*aiubeEK7-f{hn+6ao_2p$50X71fOn1A>G)+&8mNDRe}4b&9j)PKxrQf`AYQTRpNl?$REfM)timkyEymKemiu@`(WqjV6i)P-_Wyaq+1}EtIfDZA7w{8L7NfgHAy{pjV@p7PEIx8vW*OzfI8Ouu!-wo0}hdT-0mP*IqS?FHT9+HF-~Z0A~=8<s*#nw_m~5lX+cE1DiLa}B3(JznURB_kQ4tdi__lYocSU(<2g?xnz@D3p{U+@gC-Y6gX8ZaJS}t~aZl40>|feigMt=}GVE?slhE^*btdBO*$X|1u3Ko@`JJw>K(=t%#N<3D7Y$qLgf;dX2>Uigf2u*s&xM)QmJgtapU7%t$j7PR3)^l4Qw&lRP7nzFuzW@U2e{+wdKLuy#5PFgN5usa8CZpFu565jgSDd7C`T!()O0BGOtms0<XM`yhXs8u(5-0|1xnnJ3CU8y23A+pUru#q33)6=i64Rr2%=)w4;t<Tj@5Hz=|}b3&jX@WK|cxxk(>IXG5dC>g)^df1_8TGkp<k#<6Q#R`d1t=iFA|m1)iPgd*>6LmWye~YtoHyzXNWXzJ&h;CentsAng8T;9Eo!*%8BRPR5X^+>gKUTyb@F#eL(+54qmO%_qECHikb!W%{<N^8dfUv>O)I7sUv|(?%J>^HFRT{n+5lKQBBC37;u~me|mTLcoYeHSKdf=+!7=^V*nEdN3w6EcPZWXIHfxU^&zlBC}x9pDm91gF_C?T+C1zD}}M7PEfye<*$~J&rm9KCOAzB6C~;=p|K?6z(emud2Vk}rzR!NOVYxjMjaAVi3__k`1Mx9$!(Q}(LYJdSRO{H={ud+K}qXq_rv<evnx89-@xH*g}Gp^LPhE4+wc%;%o-xc^i<{5pfHkY(BYxfFschi74&W=)#IZlO|98qmg!i)uS5Z<o(PlIF@7ehDwWs~JN^?=h3j=CSm1|=@6z2bs0^}K{z#Gt(V*lBkD{M0h#fa|4y1FKH7r@Ssu=WXET^{u+0Gee$|va@kx&RLD-)S}PsR<6=ZH0u$p$Y1RH>>m%p;|6v66SRIp5-q=#s2wcJn~E{S!z)TnYDA6*Z5Om&YS29ugX`#2Q4iUp)_fid`t!M@(+OcY4q>+{O^ZQGFh1j8)!CmY+BX*#S!Vac?nPRhl^WD@Ttj83(|{qGnG5FJWx5A>Hb@<v_$<xwSkIdqX{}Hx=i$KrzW(4WDDgPF%tm(SrHpHn-k?WN-D@V?N&Q2ktHqvTupodkaYtQgU4<yvN~l7J>AZvEva-&nqjnD2lxjs7T?>69-vjjil+by?TXporagx59bXHY9Lo@=(qi7$Xj1=rfJgMaHF+qf#AId&cP#_*nlH{%!gbC<k4KTGBG2tH)dbG7t=xPdlIB%mo11LKd3!raSTcByJ_lb(-w+PLJ$cdjew#+z0y%{5>mfyU;)Ap<H#-*nVUPf%1zfd5T9aG95xUjE)fJB{V`vfE@hcx425%D+N{9Hqv(Np7H?ZDf*m+GtNDl)eljVd=PH>>Q~pJ<1YTWR3=0i=mez%x2pt>>3u(Wuy?QhUZ@MN7aODf>5Rgdg3z;Hfp&u7Feqs&2^KtInPb6+AC4Y3c`B=A7a#f%zShD#AT0&F0?6f50i!d%PMTOu2nj!UHpx|?~$<mXpWshAeh8j#O9`0qR0RALo6En8!nTR{Ty?tX<IVfHzdGJ70DT%yiHyzObHm|@^SMFY3YN`;($`cp61P}y}ki)8)%I@*No4?y%IV0JmSnEQ=TxkQlBc~t03+@iHtCo4K*mzQhu-grl<{bJOqCXVu18|}CE8UE+^7jt;=M!Bz^1}-I4U%v#`$8BG80&KuP-g6vHs(>yq#>9g{%dG|9vpw<;||ZF20}Mj-6eP!&Kq)yys1lLQ0!9uxmgCYdbGQ~$Z_Oe6q$VPi8?SzYcC0jvMeBB2Kc@FR~Q(iJA?V)*G+HPa4NI4Rh8abUq7+(iF`W<6QD=zNcJIAt>Jb3rlN1gI8gK`q19Vvw#NZn?5Qfm)%fzAU-cZ#VyIh^HVVkw{qo)bYXU&$lHV@3<|z}v;GVC_spk8|;b`K<TbnPB@|-@R2TATvy`tf-+6$TY`}Gis1!4VPnSSUzBx(s~%dz&$xSRMyF8X{EfiPVo#U)ub8TO7r4JEc3byOLcWT7=94p3}ANCyb?s=#yk5a%9Ud$zbH9?+3Y-}*incY_9`G84&*(N6O6JSiZGCLsb;5zSfYld=M2o5_M+)^`j{0+p(t&OXG&#-hVKGe+^!cY&w^%FZ@P4B*%{%zuj+Bx?{C{q80srmyTFMF7<8o6>1d*B2|-=IH`}=3u2FO5M`UZ3j<}W9dR69EjB0#p}bwL{=doOc2l^6Z4&9>*?w41+>W{5U;$)qw2H|Weu2}2Y>8ru!N>r8%{oc4km4X^QZkthx!1w<3dfIf7**OA~HMZ6K&l`L~lY+J=(MSk1T=R-_<%w1e&iI5|`UAL`WuL%%wHRF&GeR0nLZ;+}P&7Bo<Pgr6CQ-u}+k(`$pM<ZeR!pL`|R}XhhoVf+NIeYV?~Ydya)Kis&i9mS#02gr3!ZJwwdk0|M;T8jS`trw7M-r8-4GZBtO$VRmtH8dm>LWrAnnG3pusRknzSsPAI{sy-3NqJriyTwc3v3UC03f^zuuc<4}cbyATc(+ka9)u<I)pwhO-X6hWGUUHYenKG#o$)r&ud<0WdRW$R?{v*N6q$fl>t!6%hv-_09D3+%*Cs$tRmBtAiia5}MACSK@1E6;Z9^njC5ynZ9qXR6xO{yh%mJh)<`K2$-2yu$hVu<e|&o_U{UIi1N)~&gzYMdJcx0kd2qnNlpGwS5}j)RFsb56X|`C^`_(dcNaM%%~_Ke<(G>b6Vc8P_#cV!!e|%&C9z75u_Ci>jits2bGpaNE>}0Lc#=+t|5y%;7<vo1tKFLEDugOC^>-n8Ih3&Rw4Ct{+n`CYpr6%}N-Fy{r{0L2i0a^IQt}t@I-y>LAOKQJOFK7{P^UBUO5^7u`F~OJ-<2@uWCb%HXMH7fMc*F3Ojz+KbVgo7Oa$W}iP?Ls#^w!uXjVUI@q+nJI+7^9IGhR?hK0ZSj>FM1?7`V6`sF-VfoA$Y5{Qg9I~iKF$u0*3R@qSVPXE<4As+<H?YWo$CQ{UIJ`&4s5DY_vFHdp#F;lvvqBr2GlQ?5j=``1Z)O;Fxn?U3s9>H1c!w0RlNRD#MxyrN?Cd>w+v;q(|*<|@&UgySD=js+%tI(BM~lIb!?+D;}K~9T})yl8>(#&h?W{_hz0jIz5|J&1{$=bdrX>YbkK#Z+M3C-N0f8vItL@3ZaZHIH}^N^Ixy+kas=aMj<i>JolP1ZxRjCHD)kL7k$Ab3YUP0=`{MN1SPV>vuR~blvmdt2B(Af<c$W)0HK+XpDu}rcR)UVUmlgtol$2_*tx~+5iXZ@S;V!sjQ?^uswWU<cQmf}mOF@|=Kre98(C9QA=4{pJS+3pTnR=`dD;vIApZ*rcAipP4Z!sbT>*Z<#W}sMUX4XKC>k@lK&XqJkS`x<Aun_=_{%w&ie%7Vi4CTH>R=!GQ0DOSa5yr@*50tteS7{mj%u`d7>5uw06^HKK$dyKF0m3hQ9k!Y;0f<76pH2SW7fM%`+z7VfMf%fOdyIoTAR;>#EQrpicuk3f$)F0Z9Kn*jchXwqD7$=O6P2b+n6yz!?v=+~zN)su+hI98jr%5m4;Feq5FSw3{B``Q;|4-^<CrPAgU4b!rG8FBzzk6n82yXExcmgnQf!?vY(ZX@oc>~yWWMKhH;>UwQ2QW_eW1i-0%Jw2qetYdGL(;Y9)C4@;ncxy6F)jNPJ7HtSinDQ`sv#Kf}>z+ShJ1FT7g41Uv{8H+8`2$3tac<#mxEdX*(GfYtT9etbz_@Puc-pK!b><EQc#g)ax1rkonpJWygowiBctR(r}Pl$k*N@>s3y6U_wHVG!~LMlEwERF*Y^xUDI0|qH!TGND1@;iKup%20dZ6nzhxHvF;IBvR3*k0sFUje#ALX0CeI#0u))SZkXnB3oS)#gULFFT!|+XPa&#wKUP6McHWCUb1eb6>CX~o9-+_7FyTdE2TiPitK-+e(*I{28G_k7%kcU0pDy`?a0pIKCR0S024Pu3{2f|}1smTkN_QT*MBc<*{+9$Na<H^+3dpho6tv&~zvj9FB3dT)j+H<Ry|ejQy}Ucm%J`r|)pkqN4;tosmTg$jrF13x=j@uQmWX*gD}zLJ30-n7QpQRZ9k-<~8yQ{tD%R!Yk0aZ&G2*%m%Fjxv){PsqKxC=}>wrGP!44xC0CW3X(m<RwB^M=peDj}{t8`*(0(@erJqm96j&ouDC)PnO^9mN*)|4TZisS!|V6qO;d?$a3(~K47G;`p0w1i+#%u;ABSuPG2x_a}+4=k^G)CQtPF%=?G+Ib;K;gJ{YO5#{5_{jy>Gczi|(OJ$BqL6Cnq!s}1qSrfn$!@1UVGOaiBslWFA(>gMZ{ou0OH2HsDr<3r+#*oYEkYr&wMuLt5Zg<LRVhe^E3jHvqGKtv{eHobyQ=k1M5h{0@+peW?4Kh4VklS(8~5J2ad_2TA~>$0MKixUO~hLWN}Ye>egqHXfW>Jbj(kB=S5ugglmE2twvncbK>KX{^3@Zxa?1qiWq`D0op{*FVtVsYu|_6N;U=tgc>ywmfV?B^$bhTBh>*^lRPrlGm7A@*G^u!3ia=>;-{qj)v(o=hj?s+nj!_6U%7#T1jNIJoarK`TwGCLV_}lY<Pri^&6@#v_LV|hnj9d^yLm$f7kPE0F8*$(S2zNNhuz_U232+pR0HA*Zg0VjSxdf2uc7U28v<rZD=M<Uh@SNooORek-f0{~K#;90y?<*V?lw;`OlZeNO^&#a9&;voL`gUFoto$0{2@IAd41`s@z?NERci3D+9(hl6?HO*xAzQ;iRGVr&Pw8hmUc|$_0-(4Bc|OxfWk!$Rr5(DCJR<2s3j9eu>4tNVQNsul<ssRDcT&Ie6KZD^0kctKCT3p<V-W$&$6*FZd^dwHsV?c#5(Qi=Sk37<8Z;;Bbo*N#=;?#A5|e=wJIAHvWCZq4Af3Ch39CEsHqK@f1y2s@Y-STnb2!#8n}{%;&PDFrg&{%rI8|!fwu@^6*AbJPDNmkjyG*@g-06{AXsfQ1TN4m&)9I3XmiSg*PV!yQ<Bh^Y1Ava6=BjlHHMI?0-w~&&jo7V5GdlCn`Y9z8J^lq{hmcm<@pC#ts!UL_SQOcWY1e_A-8ld#kh&u(qGYWnc(w@0TOWI~s?{$grvAeX!j;<5zzWGF>=I;<-cfk;2Pan?ahK8TPJ0wT{sr#~OP=8r)-Qfp0_ZfB#V6tTG?E1v)@*6T5+Q?X6{g$~k6Ej&hwp9=%Ve47Rfe5yTE_vfxuJOrkC=0viR;i-n^tb!ZWHi=$&>tJp=_5lv#f#0vya6dIw|8-s2@?PWEnK9uBb*K86tPq*U%^}{zM22Bg;H#5v4=&5A*bOga~;y-VV&PG!Lws%h~#!h?=KHB8QOBJk>}_{*^;!qr~K*94{HCM{eb6PJ5YDpvFx$Wh@)yjMMEgyJ-6}jMjmXO{r5CifhmGnra_w60G}<A^r4zT6BmDHS|}_U2}S$Meu-YH3h_K%{OSeL$j(5s(GHpjU&(-JrtiB@fcnKDGrPLeS|h?2wc9mvX^8ACKbzXWQ3AxkxfG}NUvq>v>U6o5*Ynb%JR$-E#W8m%H(tgEe(GQS=ck+Rz6-=WSmxq#E+U;>xz(_CChFG7Agj4>T0M{+43E*v{x;2xvo7Hm9e9+4vPFd#Gzrm_H3gPLmdvsq_ltC4Q^PyQZSgb4yU4Wet)&zhZtzONQ1Xyib+)u?vMpn7-bp0>}`M<a+`M~dIHEUNa{a%sgFi|6KT&Q37?>dKUW{+fIL}>EV==OoFG@nK^<h+17(FeV}bG}V<Juw#_+I3ONo5XFkjs@j(NxgbOAXm94zqR+y>LX>_#4K-OWi=juCA%Srz!N(@mKYb69bmSA|nx{X^cl;%}_kI37SoFbjLgKM^_P262PcRzzRr&GvC|T$;Bn(eA8k<MwH<c^-SB2MawjX|@u1RSe35aF~Blw_sM)i6c}%H6%ENyqGAYgiEQpdF73kJnFB!W#zIcIqWO*1^9<=+N>QxC!U)lE($+YRGJe{vJcMWfMy^#;)aqSxh;Ql1_B*K_$jjaWvQ9K&q6SDf)RK3z=n8-aG@>*R-|~%hM3jk8ltRXsY=g8#t|`ZyX!;Dz<#Q`EH(8*lB#Y=B5nSh(%Fp)+r8Lf0i#TEF$$UmKhN9RWeb9nbzrrz<9Xrp=XQ*Ll)+^<;WzB~Y3mqw6g7DJxrVC=GMTUO+wxxyttw#XH&27+ux^i0u~g9Yj7s?X3AFtO(Q`H3&R#4Ze|wEpN0WBw9xhE7m(M%D&qOhFxi3*OwrN!^H^d52;{&-#z|#K^DC29PKSk`Jq$BJtZ3RKrF`%T;V?mzfg%)9%4&p|&&4|;e-N`U~7@@18I+SQK8C)yc<rwR+LPckyv00!1_ZnK*I(=`(>kC6cKq(y><netEGhdTEJjO&HM#g+PfAdF20x;uZsMbh^f8B#rMjU2<_-76(DjuG)DIR8JOl9(%w{Hz^*~P@|oUk;AP)-8l?z$w>Kf{r13^3CDoU?(MEC!D$tIbA>2n8rTCKC)jF1K_z{90|WW2QOt&d+hcIzaG=KMBXL4bwgOB6MCgNJcmL`bC7n(EF7;HA9fk>j@yCH~V5JD11yvl((Rx-7(c2;ix}*T&WvqB?e6n?#R9k%tyYjX;@Ev0!7SFr=b@jL_|&W!hkK!su`k1+H3zz5gTw;Te`peQtuQGc46;>dgL7II+*bcVk!))_=9ZxuZOiaQ&knoHtjIzSPNz4ze@x0Wf*m**^o!D5@mx#lw4dX<A^MITvh99{{w6Zchoa#f#|QR0VXkTS|*$@2;?3|g5*GWGd1ID%NDTCo$vARUoE|rtK4$LvW*eKqQic>g3fmFJ&=6Il67s$*~mCw^E+%)Jj>W5nVPQY1qfas<R`7F=ARAso?>8RkQn(JOPib)`kPm(KG4~|HveU*jl|X0R2sA{d@Ttyti>tf61jcCnokCRio1p(OhSh(FBK8(Q(q?pZIOIia)XBgC;~dlNT}07!pMomZ>>PW>Y3o~q8Lcxf*|wqR0=||UZhuOJ0?lJ<E8IpZ!SO%mj04PZYCSB3>I2^48dwE%ml*M+Di5Hsx_<UAWWTLVT)Q8Im@ACI7w>Cdx^I$tXINBh%z0d^j_;v_jp}Oa0a-x1311dc1JFuX1;j`VTft5e)Tamxaw!pP&aNAO^gupc(>ocV6F=8UA?S|_m{FTI4DkQTzBr$Mso$LKkq<h<U7Q!-Yip#c{?F%SAlsz7dziDY&+s!$H>TSx2e_emblXhd(DU}=UW*4XhUJ)=vYP0lx<+&@UjweBN|u)7&)!Gp$1pPQ>bB&*ndZNSGD<w{JInh^K#X!BL^ploLPq%ew;?G#HAW2!!}RRn|@h{{8srd3it>hzLIlpzIe*%IEtgUzxO&ruMS%2fsF~kNIW#jD$t4Q6l2S^g<9juQYc3Xh?rX1Mz2HJ5xenjLKo<VM&eCG_orZ#Rf8Xir5RNN?>hvG*3)~k@2bthZ5!q4e1~>lO{k-AC)EmHh2kX)(e@Qw{M3NisnWQ-5yioB-iaMXUE}}*3&zQ$LV;b(bYA-IyaHk**J!8e_rf>^s)1`32Fn5$kSOoaF?+}a!}me(XC!2-jTfNFMuhmew6V+??Gza1V$yVuU*~>Zm4IGD^rj_!&nKKE%qLG0t_4<L#*(wYMtV%q(ZOzlrP-ENzo@v`1M!YS2;&{+(@L>9Yf>g<kBvflz-Q{hJKKS3xWWEYg035WS(+tT*dYuxm*E`Cq74&XLN&w6RKJesN>k{8)HtGWx8G|dMZz3<6y=A;4E%DmkS_7)*}@-^%noHjv(|1KOY_m>L95@N5Li-iKr?umUc*jN2`X23c9$5|lHLUwd4>baU(CesR9yozW;m*twF{89e8}i13wWes0>v53vDV`i1~kYGZA60R0C$XtR?U=3e?=T3y=oYj)iP!*<OJ|a6rm}6B*w}Wwq-#0;Pb*b35Kv7rv@`XltZpesYEL14QM-xaOHewdUfqBnp-Kx0w`h1y<S(Dsiw`cyunwFyn}yu4heX^Z^(d^&VH|^pYFFR2ddK<>t-{+{(9`8=&X*|Lmg1a(080a=&e8X*d)6cr~!2dU(8{H^Qiq$NJk{gu&=t~P_6cX8JtMddV^+1%^NZAcButpVL$GV?I$7*^Xlj`gUx5!<0cN$MwjKo@5Wt0rM-(W^8f*!fC-8DzHah0+2X;1{9$}&Q-Vj_r9Fr2#_RTw*g(cEbdvc)??*Ud`<es`H&242+3jfGzmh*Z?>7B$G=3MzH6DOHmhO#wKs&*Ca}G2=ERKs|_QNF4-M_t7iM8vWgC(%%KDIvdLgz23-&ESIo6ra&j<ulJx>3m`(pAUj$I_cVAnp$JA=5ec3);s9iJ6jJ$&Q#-DIx*B!$K&xy!=0lDzn0OF6YgLTG6l!O&c9G(k54Y=O**ZB5M6PxbQWlf%EQ~PhkE23FNX4*>cXcfC#e2ki38+zQ&_AOI>DEz*}UXl>hf5GoI2@Qn8v8un9B(AUD0qqkGvO9DDSZSo}>l1$yj=Obf5}E`IfnX+-oGvAPCQ9x>1G*GG8EKb~>n8qnPuzHj3$*@TheDS2sdgE8rPGcCMITwX-#Cu7@4xv<js6SoeWCC6j~zHsfn?lAn53Os@Q;Q*?`JV)t_AXiIWk=N!B<}D&7AsDzf=<<8EGY}UqhcDzYlPretyD4lxGoE@bD%4E~2k|G9a?62w4mXaX<J#<O*}HP#$2ORRuv9WjhiFw*Qu&IsjVX0PK$1q=(<M30vH%ioWDH?BG^x$JkwgF5fYHHj5&+F)-E3Pd6n5_pFX_&k$Le{l*FtM}<>a&2F)XT2)-4|n{i|huVlX8DO1ld|lO-UQ@pIK{o7@{B9bwCwfPg%lL8VA%|8z3KoR!A22}}38e=7ntMNlaG4@8IX2tCgXoH15hT>44HNSImtZ313FJ`1pQ-f~g6goRi2rFDlZ8-RNMQ*81VW93kHVI_H+l9BNXqbjf5nv~jufRy9Yk5!#B8E_Fqj6O7eMnP+F`fvbT`3+_43tTWlFr_BI8hgg95bDMsO-55usRDb~l}NP^o{+@qC3oL-gE1y}Xr-t{XjpqW&rnPQ_;tNwM_JhM0vkgo8Y9;FvoOEKqV|j9>Bd;N%^AU|X2}wFdDdi~!0-eCi!s*KpyNFcY|YW=8eIbbbHv&rs_U{zoPOC+9#3KO_+Ye8C<|HK(H(n2$DTFOThX_;nf=+>E(VN`sUt_wPRrCCt4|D_UwO2`YzLoNv6h;eq=Lh21lmZb5JMDEE5o}Ww&RR)M}=b<wcre>+c+5Xf_lrLgS!4`Mf>eEu!3Rb3{34j>X@*A9Hz-(g9yDMNlb{P8G#10FCk9tENL=Pq?f1`kx+ixH?mQqndLi4AK~x;R&hK6{;X5I@Nj~!N>D_K*-y91ju6<~;s-a}wxQ*;!QQ2=L5Kx*ajdQa6+j+ELCv{b0mhisvQ^)x9B*7Tb^=a=NaK!xK8CbY#!xgbG#!a#q-nuf0_;*9V5uwVUKm^SeW>|lE>W~`KdZea98(2eitnn*r<SeymHmKF?NYKFrT3o6&Xl`VJ<OSTvcaM`&$Tn?!ZZ+X04px~&)h-ya!VsHW1BTakc-T7&`&l9M})dM`XFV2lnPtI(6P9dUsAoK!UlEYek7BM0WK+<;ylk)M+K<gS}&}2-SY+ivJit4SP-ltOmDg~mae8gLyF^r(FTM?VXU<ko|HtH+;KQc?+*bLyEf;j*RIJ(NhmKr4hf$RBM+^>1ELkL8F@8SRcW0)Lr73=h|{7%Dtb`yJ$f*y0B=;&%`6=61}CsWm?&rCFCQbD6>d&2V-SO?BO*qmh-f4zF=jGChZPr|U0V1_gBzPANKfd!iY>U^WbhkPMzER#nA63AApYAgRv4R%%BgD)1rE(PZnx$igMLOru#P{-rfkj4^n5Xg5j><YE4ywVgb$LlG(vcjP$^Q@Kx#o~d0Y&D5<iioH&TCvhT`D&%8;>ZSyFZnfJ&=n@1w?F(MoKzne<kj0G75OEPHY}fa~z5q}m$~AR~X-wIN|$r{$&Y|L$lxUEr?p=Ew9ZlKrxiLt^6fn%KKov`grNSL{E+0gbs)zOT7z=`v4ZLgYtU=e}dQPLtfYXn+jL-?cX0!SWZ)y%Z_J_{t`jm~j01u%AF=0cI40Q)5UgeS+GLDaC*Z%^@R_%Ai(rgq%kMZcF$VR7(-5635LG5|k(B&r^_j^az0ot)~!*mvEJpJ2<-8>~~aY>CD7&WnAghO&BXF=i0suy7ju>n3Y2p$l;@z-CrMxWZmivLK!m+C{L52pl{y1iMC6+*Fb`Z*Xn(Lg^MsttJ4QL_B;Q_sfr++pz)_dY0%o&>pyDZ*2}GQM$W;7<?!iRWM{ozD+QYJKZ{k94cnqTrU)U}palrXNT}@mA!XchC|-2`b;j7U0M=0VQdZ0kt$nO(o8Yut@<9{Aws~BG;wTd@-PM}b&-&Rrc7pbMg%Dk)qGw21FMcjg2Qf;{Vm48ZfQV49JI9es^Cy4Cm`C8)jR0uLl@RxH0UQGgd2A*xN>j}|Qx0gVP_KJJHW)pkOIebK>%-c~95yPP2Ba((uqZbkif!jBf?O>RT9XF#st`tc>11RPss?hnTZk{%3CpXs^Z_nXOeEQj&QJ(JcYk@b?mZ`5<s=KYu;VZ$_#o%e^yOl#;MtDT+AILj*|1IZf(5B|Txu92Z#!_Ir6fz$RN=C4kr|m`Z)cUHWf(DM*D!^67NJ5mc^%0rWEjk5w2Qe=&vGy$h+|jMxgt2E3=AcZCd+KNC7m&{8k=wrr{8c*n1CZQS*ZdA!BjK(*u+2r=DEQt!;gQ$r0=+@A@JEMG5Dhb@4%t+Qf{tOy|U=Wrk6#z>;OfV#nP{(B<F*{$3oaiGbqS4_z1Cqh7^i!DDvFOH$UkFJ6XD?RAh88bFM)k5vie-w+0!$-?}5ZhS)bimdk9R6t8V9QEStt_T4uPWSnD%hgGos9czn+(0HgjD}FyI_`1r8BZc6G&_KY<M&Px#MbW=ufK&ZFIYgZnB}$a*Eta%LL-T(of)-gi6+$g3R2KqbAYsi)#%iR5QKf1qVq$C<rn+^|7>tON-Lz0;_pyR1n^1jNAk0x`+uein60(h}{~fLyNbA5iIZ*-l;UoU3plZNHyi|F2<UXL~WIU*HoCwbADfU2#*~Y}6IIz1EbKAhm^dqb|?Mq&OdZ<n?d;icG9#)4dDY+ub5GnI><*E%%Rm2i2)2{FRNp*`>CscY3j!M7^pu|#Cn21E1L4kMH&$iF6P)gD8XJ#U>4FgYz-A0-{7YJ*8X_SBEi}L%_zHOXs_6^m`F`q_nMitFGT6GS{ZE=mu6*bHisq(^{FVY!b34OloBte6nCLj185B}QN*v4wdoSV{yj<?jL_QE+4gvAdBXr-7-=9Z<OU+Qz@MoGO_v^TfLxVp3k!`#d<NISBzSOn(g$xw4ZSmvY?Gpm(=h?bYRKoCL<96Z`m73uf-7ivnESDWPGJ_!B{c(BlWboZfv4iH21Q5(~TP4U2mT@k`g@hTIR!C|Q_bBIrL@)q$qF0op*Tf(q?TSEv$kHP-s;7dx^_z4VPY}n<Yi}IA5BX4sRfKnpWC6S=zwUn_4m9?@MB3f)@>#}SoMa@n!v*p7b`4;d@tytaEB{B3sfw~*h;#Ok_Gyt3s=p{m_LU#bunQ#5{@hDN~3VgpuRmbQVXrf60?H+%gLBbP|-fz(cdHC~<0e`<O_6>UW#1sRbZ3gCKfk^7!Js<1W;3<HC-KQo+QWIm^(3Ei2wZ34GE(z%_Ii4bJ-+>RrI8EXLkT<4|=5)N@(2qH#6MQ@e`+n~kLQ19Bbrz2Dx@|h>S&+-x6QR`vm?SK>O3E%&@NkqUO(3_34O0h}@Bi*zxeB8ntQZmSXSC>DB!YA8R{P&u0fDJAfi0ZDYqu(Z_mSe@t;hrLb+kWBK{Wq`klytiEgLQ{gC?5S85Y|uuxvIwl3qu3sdR+9kF!0M<n?gfI3{39^vF=Q@FAlCKSJpTb$~p)$kO1yq7)`tv!l^Kh&F+TmG4WX#nc!2>)4QVBXn~j8mVmKu3qZI1i{ntq`6e7hImlkiG?ZrICY=Ik17;^vRGUFLi=_wzyK|;Xc?yn$||NX-`-NvBJpVV62k&89m#&26;10dkz$&#{DfARM5#EnbF*d%(x&;>W?t<WHg6VK7pO>4`J9|BuJ*b_V=O>FC{U+_8(W9#*O_bWR-MN^-{Pf_B@1VZ<gQ+du=8pfd#s@v|9hzvi@WA0M3px91AQ2?0uq=q49X_YT6mLyCA#@sCV2{R9;056r_BpN%zQK*klsBQ)KEJ_anqDT!TT}$7z4*EB4S*-#~I3;JV8K-abvz1kpn$fys5YFtlm|aCfGZN&rrkO#KbmU31LHnZw|vUe<-$~?a9sk4m7yV_nGm%1RJTDEQ@TId^J_*eYS?RcJn3?9wbYe!*($!)Bd|cI1PdGb_)uqYO+eUbRea0GlL$@dLlD%ej*SY0=BAa=dY(kc4wUdZEX{63j7P*H3e~(wgxMMSX{Y2ZbaqBVG#6GCuT-=%M~Dsw&RjWw7XM@n>K$W1q>9kNEoz38_*X*Fj)tV!&z=VZC~<UaB3Vub|*-JfVg$rMoMNhVSjV`iMkfzT;Oo0#=wd0qXlv<5jDR5q_Zk~97h)s>dE<~Db{mXR9mJDX547M%%`%?5&&ptE6CQ}@vU|~t#>OD;l{-cW)8&sr_CMlX9@_124H&K>w>_j3NNmwV{dJbAKvOhO!6|2Dq`g<g-4axg-4HR*Ouo;N=S*hxx>AASg%`xRW-S(?O@$aEv9!#PC^GLmS00geW{Mhmg@9qcyjPEe5ziKqEuBa^g+}MB_&yCIn#ZIt8Dxsjb5E4dQLDTiNkBsMXIF}AhZb6%;l#*m7oN`ni{PJ-q&DJ?c)O;z0~Qx{>)@D(x`!e`9YJKYe6fR;94Qq>*I<K`d&@vRMO0JYRtb^{k6jgp2+^#h?u_EcG>;8SW^Zhz_tZ9g&2u_|1(~}Rq+$bL+{x&01Zbu$<_DqQPPz}_IU(G>RI=89(Q>;iOOr<UR;gRyU(^~x+7r!T}FrjxDC-MTM~VwX1LUutJ|`Am}45wNY^{Mo6V{JNzZ^mN5l3GGb!YVcBJ)OTRmZ6MtaGNYRDP?f=hVXww4>iU%s|YVdS8jS4<~t`w$Q;z0HLT2Wc~QL8RI>boBH%R8m=8RBbz+PRzvj452<wxgCZt!IAlB$;k?1Gy8R=B9FwWB=EWcm57>Kf&@aR?)LLR`D*ZKvwcC?RMVVi^*TZEYoA;jg!OX8@?{drTCHY0fZ`Yo5DcY)SOejvCY&QH30ZAmt|23+cD~uoz<jkw3hzTwtDAfQMw6b)IYtJe8Gg&o3~Sz39^mf9f|nObLc-t0%T!DztJ0`B%_Je&!%QVUR_Uo9Hk7{0*uWS+j1NK|sPJ~Cn)03b9L-60(m)pPr!&8x)aOcqyjb1{2qPX4@-PIFu59dn&O?0Z=cw@U4Br@UqFKB)*t1TkEmrZrRpUe9{D+#rN5?QSjhRK@cu|~q(~~i`11xm30Zh$-+QZKy6nQ|6_n1)(X*PYO((Whu=56Ssp3>LIiT^YQqDgNwvl_WXx{N{WC_VOfwWs?ZXxgaO2^Sb6;Uex!2rnTcLHs=+K=Baw!)9A76?;V>vJ2LT#m0e-rLe$~CujV`66_>dK6mwIgMfkz()nbvve-PGXh^l;yQ0hm5sKj*8MFgiZi~{}!`>O%y}x8yop_54Ow&+coWIuv0E6`sffIROvX;49dY($c{Y1<6$yEP#hKa^OB%@(0(^?^^Pzk$u;IB;0?-9_#|D&6k8q{7VL`p~~t%(@PvX$4QFlgnATe~w^kRt6u2BMRVm>&4HQ^kVaQGGL1&CZrYH}h`w)M~2YA4?fgxbtJIb$Vm3Zm|Xr*2N(}d@vy>2~12uO_)q_Kx9d=<t1l7+Od&aQ=8`qK|;m2t}Oi^;;>VyOT_7wCDR<lS3svRqbywi6=J`fIs0A*{HsB($lxR-R0LVV97mIxpcm?V5wQ>&>H~U}8X@jI6!VYSq8Ff^(w5kx#SHNO{XA*n)1i$o`pH0r+5zr;{9rbjo9T31wRt>t8F$Q6eOd*fs-*$*S!kwzredM(qdUR>vH;xt7_w`-i7aC-kn=Leph#$uaOw9m;_g3gF+*B=1`=lvFfM){cFc4U&d5}k!A8?`T|n&Z=XC#23h@iy0|IkHyx-n7W93AA^Rt8?Z-2B~CwPDEh_iFw4*?L49A$iuI5b6CSzk_BdG&tKeA7iji`z(+ciUrAeR}<Pa63bV%%$?`no?9@&s>%ncZ-{7Q9(5(AqICgxlYJ46LJ_Mqk$=WD13n%fY49#(CN=8eNJ%r1HV$58&niRE~8WZ9k<@mL%(idWR#~UxgfH08S8sIcc)k#!>*PRqlY7*Y|&MNb`mnrBGzAAMD<3c4RrJg^GIeCL7iGk%u&JKw*a$Chdr#+m(R4KFuA-m<Y9ga2w7r4gz{2Fwp|Zh=%dr|P5l=3%YUIF`kDw>7wFB+FZMgsv$h^TaEVQz7*=av91b>aJTS!-rj%L{{R<*AY{=nZ7ptPl%(~NaReT~KPhwTo5QKmNZi>R0Z<MvKxHivifK9w_8`-h$DwQ5xeWoz_vUwXO+X!chO2h<hja+az6W99_Ut-54rDD<VmT5?B3-wkVCacHa=GRf6OmE9{Xu<IOqMT`wX8G=hRZF@$&CtbLjmsil<IC3-IW$=YNO94VbdBL>QkBGncEN6Q)15C}i#+F(nb#zv>b4MsGP2og3J%9^tHj<18U*-`45s5F0wz?$8Y;H3E%-nt^r@Btk?MoI77aLMKNIqnVT123ErFXJh)~Y(S`ogX^bKG6n70LT6K|j8dO0wK<5iEO-_)OQyDFYF2o7!f42?J$T&>fJO>ij}29MznvNSc8TWQ-q!&xDFaG%@sL46>IoTev><7AX;#ImX8Yz20>oBjsM5oQk<IC|P<EAO%;nNH7QX}~NNN-G8Pbk`(r11&y8K6n6{43>4Csp-hB*4|lL9`}zm@@#KR;3MFGQN2q51LxMEK?b}uZz*B#0YO$zl>F_t#Yc0HLUe#DWj7JY$W8!OU{=(-_({Rd2X6hSbN`Elv&ju0Gt)?<?y||r%wHS^b}h(abXerrQ66$|F;TZ#`t0wWJeI2gat;hLeu!m_^(k&ZB+Mq>58s%388cp6a-m9!5?-^}N7!#zT^5pY(CiEl#`%ysF=6Q*_ZxiT&q(Ft+v7BLD_Fz_ZkKMn+yguEV8Py=izzRrX9+2rzrcbOF?b{71Io_u&W?oi<8|%^wE)=L=-_7rL_YzBE|@a_nL7OcABu~RUDtqLLnan36ho402@D+`3^H-N*&%ZGa<{jXQc9UhmnKd{=+gh+6&{QLjsS)LHc2ckeGpt^-xjL~g}y);4Wd`AyPw;Q?OSNp9YufaG251ZzCY;$b=Vz}&YUz}TaA8XICswfI$F18kWy?%Te&fX5rOB<;;n11+6NMQrdO=!k?IChAW}<HXuVsRdslUoC+RxrmW+Dl{Tl`PH0mU4n2azt-9IT!;7XULPux*<?OGgj^@>&rC{)ejdQ&M|ZI58YjuT&QmTPnLJBoF3-j?fc5g0&3hzNKCtmr+&%KIi(-cNX{4%N~p2FfC7>!eLq6Z#&~XkMCT=@wP~TTKhIZ!=wXu$n#X#BQ>q#hL{v%4{c9qav$2TYHMy)h&w^42o51>4(RVq@8%WduE$oZy3fZGF(Rpx0n+G>}`MNj0yfJ7)w!HAMfn1HF~Ezt=;;<T6V6J&e()(<v>Di7vt&F0|d!0?egE7QM^@rQyCr{B(uItsb*rEnxM{JihmZ9sxH$jXYI_@F)n`cQ26<6a%}WoT32Nc4`5@sbbMTE-N~%q^~`N+1w}ZR9$Q?>x#t{Z{M`Gr=d9XVchAn%{+v?+tBQ(^5Kl$vRZ&!mg91+#AOPWgERRHCx~=r<R(ua_&MVd_#u4>i((|s7!Qh~g;i>!oReo-HXZp3n`@a5=uq4>IIPbuN1i-Kfvq!!LfH*CUXjq_=ezrOB&Gc)Ke1Cu8Jnj4?EB~rSI^yD-@oeIoJBw)zCw+z0!Ry)IvAwDKUjvU4sHA&tHG%?T000aO2gQVvxm-fo0>*gY2h?Cm7MUf9?T{;^WjJCe5Evi;7yv*55CBV}OwNKMcSS@vK|jiq9-kQ<cZ9ecmlw09L3P>OpXR>Mh!=ayQ2=VbJR7mi@uR{;?!L>a@RZ*>S|dp8Rr>)&Mj1#LlS5EHGYlY{NdC}b9%7au)*Ln*zh}nM<{{ddO>@*U9qCqn3{MVhKhWkn*kUm1UBT|E;`Nl|UKSD5m@+N>wC6(~e5sDViX9nR=Q*IwCWp5S>HtBi`ELF*3dBfBw>B_}!n+|+sGKEjwEyhgeK;>$BX->T3Bg1vJwJ`<^^4g9@Pma8l=3WLfPk-^M^nJ-TgvW4MK}l*B=jNhvS>XZ1bZR%Phoez{SZJ`Q9ZZ>w+AE4J1Ibq%sIIm$k3UpdDw~ejd-va+wg`r^>G0mgaR(e#b@duQ)7|cahw!P@<>noN@^OpGyrdE*wN}9aLvi&ePc|wL?IYox)v*)(UGe$YR+?X=_#|zhlBB$Bl~Ih3jry@F2c}ZON$pCgUbOPMyZknhEI%|;UWc}$yX)RDhlKHo%bgT-(v<gnj#Tm;CJ*l&;wJZT=g8*<<0GV#-dl+y;|0tO+cegT^Rq2hqQ`Ct=jY_p2|ViD>B|=dyBi*(BT;^7BQ&QUjXcImK5nwmndOhfUZ@*vAVid*c6Lpe3PZOFI-YtGqVJRqGhhD%fXjf@tn-%__E3%mAC8Xt<q_7CM%ZZuT}L_7?_3*%f=sCTz7@TZu@H~sn0#k$xN$uzbnw=0=5(Kk?lnd%IZ_Dsena7G))@Wf5P*S4IQW&(uA0s%LVf6Br>xZaBn9zC&|()0WVqpw8gN35}lh%m30iXbkuN8L*0usBr;1LX`sD*b(<)uIaHE4ISkh<hj{mw!vtHY3v=ajevbBb)Crw3CwRE=0op9d6^1qmV<8KSq`W@sTTZP+Y|j<PDnG8nrpS5<g%qD?>co*z=qYOP*yPY!+3KtcWm>On<O^NJOl;ER;tO}0yMhS`2_AW62~ssCS>?qf574Ys*Mg&d0LO*#^FQaF2%?)&BBrz2!AKg6^Z?4z^tnYBJl%yrowNUtuXilbvbV2M@T_05({Wh@>hv@K{iC(POIs3ejoQT@a%XhFX_ouhFl8-Llas$0RnlonQ%~s^WA9U=6)9G?L!;Ok6oFtSc++m2bL8(Vl_=t5BhLHJI2T!9-jJLp{Tx&L`K({WFluK?DH!JviOVAPX+}th*1je?TO4&DKd5qyU}kHZ(uA?@it`Ljt}Xd{IxqjuvL4srY~<Fjg^?QDV!2puQYPbadJ@ELZjyL}NW8<E9tP^2oTG?ez%l_hPU@T%HY@ysw{!&Yw>wT4I`&R0Q$j9O?Ax+P-mL7}d$^00`NXb`8fS*kxjI;1>x~Q|>_<;t1MNXKyf}6sHY0;Xea>x96atMQHZu3j6yjDN34&WTP@4)ifvY23CSTM+_UNMW#Q3CYSLAg3E;@KG)^XRLt*uiN;>fcY5<|6-FXBKoL%xEng?KBzIX%iHdynTbqTMCqO+Ahe?+bZ_41++PoeDwRS`-*6UkC1#2pst$el}W}L5J)L4Jv@7n7mC*YT%4Zx|2Q&yidx7Sg*$f=<)T*CIr5TR>!ruefWxKf1WmG>tQ`I{*foJ_9+_53T82bNgwF7UeHRpyJazIUqEa84_##p=Z+<q<<R%~5|e$NK@MPefhAP!?`Jul7pF6O94G{_5IqcwA&^~d;NIZe0d6h19}R_z_^zA+XtP`iuR|T<(h@dhqW)Da`_ZN*nYi>?t&Y#HHyNMD(5N?$F)0saFwcEQSSGNE#BUa)YObl$H=bozaLNGtK+CUcmx%{swwRbPK*uc2ML6TTjC{=u8R=_>VT2x3PQDL&(M08|e$4bih&Z9qr}n|+dB+ZDF2@;CP?oKxR$9KYlDxdf0<3T+sEQus0@!(MAVL_n6mZql3ry*OOI_UK$Hju>tX1r$OSvjKhK8n)8{23x&(^fDbBS~`JVFW|Gk*<;7c_)6KAD}CkAh&34@p}MVFkUR_@g1!+NmVYa|}1@v4sxo*s3}8ARA&HldPQDB{Fl-)-dIU^J-Lbjg?Vhs6J4)XS-GlGmKe#4UU%s`j3|9Wp#pF<7mHY0>YP&X#@I?e%dQ&^|llKR^rAQVL;<h9%Pg@JUvo|*ao@mc@RJwo8GCGXSv}kC0;&o5Wc)!*Djq9cglJ^*#V}mc7$0z>>N@%HH|9fQkG)IVp>;LNIZ{86)9MLOzIIZ7#zuOm~Z~0xx=;BuJau&b$0+||0}9REma3zay^pt<|e!l@K~d$UtHu8)3(i;6e~aJ7>GxBZ{1g*qGfyDtUloM3G~R^;3iu9!pxm9p!V|nbO`X>+7AJ7g*AmQ2qhPwk6I=K^p_6b)aYS^7QgK-K9$@B`xN6+eT<@L!0U_|Z&1joNQ1(&$L-m#Qd8;vR+zTy1iFP;h!B8xXo8S?#C6L>kKc;V3}o`vLqTXgU?w?}JhaOUZz#1c4ftg+jLOYT=OW5z*1wnxn=hM?_m!lJbAk@Ixq@A7zhHMtoqG(jNm2x>u>XNz<v{0zTqw-JI^OtSah;GMd=f9H`?ok}w)C#EQY+KHF}N@h4g^{C45FyZlsloIJ@e&0g#gts-aSzFE~>@kH%OTvSyer^eWjjp;>LV@VgM8k-JGS>(~i}pSL@VzRl=B(+&z(rf)<iCWj_u3|FkV*kVpf6QLoqd0IMdnXqZvmNm6?y=+Wh+GNK<F8OKifWDxo5JZPl-XZwt%=r_~~;lf(Qbyp?SzeLEYdJvHyo!7uK>GYIF1b|GzfJ}*tv&7snyT@(-ct}w@ztDVF!#^EHd(mh7Zv0^1;_z<Des1=~u;FYr&&-$r<;CbDF#p(??YaP6_|;a(SS(w6d_NcH2$jm#ja=5th!-cH3@fnq@S0L`hFPzzBTVl)3W%I|c_lFN3=HGC3NNbIxyqTZ;~$txynQDE8B2hPbT-$`8%7nmA_5?I1y#DXTroY+NCaeqtQw{{0oT(gtq3%0@u_A>1}@G(O!(k0%}VJ6&&<Hool(4tp~idZFKp?D6tGSwNA{T6g%Ff^xoWl|GFC7y6lgKk70?3ia|9G_;cL)<H?W^Tmyaa&&TrsAbzI%4hX}BL$FX%_o?&jy53#(%)E-0b+qtoT)Zez7DB?>%t2+Gx*c5kjR_9LoDIUgzCUjbeWK?EmBi`CNh&n93R7LH_GQ9t$<<(AGI&DAPCkYid#;1|$Sd!3}ki|%9vjQa2`xqeb3?6T&!ubw#-~Yww@#uIzVC|Gr)B|c%iuwED07^6wKSW%`AGRz$M?hzm(aE<b!@Q~$?e~|!!lR00dW7m#5E(WzxwCmnG*0fWQQiZLSQM+j*V;Emk<#<S+F2_q85~7?Tk0a#M(S=g=Js7c_Lw_e+6_*Qr`a9HXuL|=gggVTgaQm7b`mNGR_^$iBOsS?<-h>tm#vKPkR^mXuhkloT!aP6jyav0^e=fA*S_G}KZf}dcMfrGB)Fz>a6ddf(vavr@kVZ3E700=;u%IaA)zeiLb;GQ?_tLwMuL)A1Ox&#8vx=_3EBNCNkSIk><hN-a89%CYL!q4sqqUOhxSiWKUgN=Ug*+nfIw_ov|t|GP)e9)L7x>TToCN?4t5cvuMV(AFtz8qa>=@D$6WPkE5OZgn1D2@VwrHItSkSbgAbzTo$VsV@8G6Uu_%aO?4gwpM%Mmq-Aa>TAEH<?58LnL88u*4q0)m__5^L--MJw?GI{^P?~YjM>+*mVX=Afdu-YM>l)w*Zv2K`DlzQv3dWh;a&kju@d$!SqRew8$UUnMUwRNW&3%h%!fux_eRArh_*NNK6g^Ds^n8KR_V5`6hyVVBr^Sj9nJMeG#hrN&*0)vftt9CcqZCr3>&T_1#Lrvh=*CLg|f;&5#1SJI=CdNbO3-WNAN-^G1%EKzRA0QX`xdqlntmPYa%qm;JCc(wV%Ww#CITR_ecb~Y16~o&LAj%k~LPWh3V4}hA04*5{#D1QioQMEGcq4nioSvzRqe!J>1Af^7a8D%e11+BsyT(B00UWIu>YV0KR3Abe4kP4^#uSOu?!f0xf!w6~g*Fdh7Bu$Dx%#a$cp-sW{&U`5*NH;$>Bln;p%F=kY*^e9_(zdXu4!Vo%itCtLSP>rm$9dc_?@H9-jt&+^ixs-ADvmkG4y^p)v-50^Y`T&(b3cKew4;LJIgR(!*wc-I!H0~&D#caA-A8H7(!G%sml_m2{D#zDqAQpVBpl*9CXAul5B^B;KO5zC}Th1O`nh3#>yhE0m`cCVpkXtSd50<H$}0>IeZ!~g>P`bG2pF4o!HH63BTUqQeHc-U;qn_0spt7*gQQX@BX2hH3!7-hVa5-#)^&ktM-}SWVXP$ezjX{8kCG<!z9RIcfyH{g2@#llE0^pijuyh`NFs?TfkThKv?(0E?OWmFog&L0PD=Hl;LWn_sk`VhI+&Cd2@)FjN*)(a?Cgh065_#zv!r?EP$zIrBY{-oyQ0f&E0<YtN0c1Me}8a&5Iu0DMR4v*~MsGF>q1k*bFtlt|a)2(Yak-e^6Jh^-hhrjj5QK1w5Svu(o!^Cuo~pd*Tlqd>CDLK<I;XrlX>$!K!JO$(bXkMOkxY4_8n}hz&S_luF44*FPOq?LTI!Hzr2x8YV99?Y0iZx@Nd)a1Q_bohs)K57odS^wfNg<Qd6XL~_tYCsaSm?&3l#pr<tBJY*o=n}BS%I9yvCZ_Cx_HNfr#!YrXd%i!D|MME;Mjdk6&Kbydpj%&9aGk5nCGi6~X3mDg`YK#J@DKKFQ^7&jqgtd9C`jtXMF<dU+5=LTKn^K+q${<UB)i%=g_i?CCJ5NAw7p-La<gj&nk8Fgt03GE}P4~qP?uBoCz~qr{vfgew%gW+DNrx|UjAkZf+&`+0DCze_+e%7OzBzsz!$hDoDz7TcL)UyTY{)KXFLJ0>^XLTwBxjL%8_b0dq<jHhl`i!`&om5T5^>S*!Qy2N@NUONw`um>P%RClTviOaPysqq;T;?^kRVV&=Mrm=*V%+FCvfV~k5PGHQDFrW3Sl3SDJ%CFHYaO~<<s~hS<o3}b398kOb_ZD{-Xjdn-Y7G(v3g|b_@_~QA{u?BjzhW;FI#v2+8VO>sv|#f7`C~q|bFSJfD?UJMyQt?Pyt=uRL!#(vUqL9c*z^tAv5vCALSuGcL%cr(CTx-6~QHFn0>BOxCDev71_u4sa<~?Gje(gqdBXs(z&lFaWc@VZ+g8<TNjm&J}b*q3ST9+dLYRyU*s;R1<2FUhM6XWY_76JLhzJ*llMD+fHKMl|t@Ym4UU<=zfo@Dh!uh>q0}G5leeh3`?vAq=;9=_l7p=E)tg9^h2>KC^@;S^tf~!8`x}Z(dbk2aGVOr{aQCqkU|`5oMX}<3Va(TPwp40*&A&Sm%Cm2%>@LTrSjLLAG64!YSZ0q0DZuN#9j^CN*BvQy$;X_Mb}USy>kBzyE4GjAqXp@xRx8EUH4}ct_=lM?K|IR4DHN0b4C<oN_#z)guQ6y0)%E=J{ecO=dZI9y@_Za2FF5#=M-G_7!`d7D`z1+bo&6UsH)FBDbU{2%3ZLhnb9Q<-_j+4EI(&RqLN<9W+&K41uxH=q(cGye|{lUg}nNytSUExxB~LbbozP<Mwzdo>yt{DyIpbE`K|<ng}xd4Sx3{IM{6l@hd0ca3&XNaPBkVvDW_BonZV8hjD&qX_+*kJ1e2Ei63a-hxc?sgm{flT9zHXJmGX`uY3R$6Im+$$*=*|dOV|a6CLgb{4|FrG35VAPBbj7L3+1X#Rf!cQSsy>~K;1y65rXx`)fT$cOcFFSPKw-cdB%7rLYxJ^g89lzGoLd8Y!`};rMtrZ1z08EDUFXx=3bc6T>#U|c#h<}7Uda^p*`BpH~^7Rp(ORelpy??4!;3y{b14IpqBrZ!0mGF!al0o?t*DpgUYUHiw%EVY@OBO?gpz<lD`?Z+ZCP<MgtuIuC|+}1khL!CM1I5L{`_Jr{wxgVI)b=jH=fo8)l#Ru<m2C!@uWnuE{rGoyUKF`4B@i??+LkJHZ(B!Od186c&mYYP&-;)RSPup}GCYApY2`+-mvCO^I!JT)1C8`iRm0jK)XNz13Vq-)q6IAS02dg7IX`;l^iKE!QWo3*RFWTQW1Ew66gy2aW8e^Fby}BufUlya1@LxU!piTL5LRfKR`Sa^a`;mZ*f2nqkzhlHR`<{a#I+Dipb#ITyDDk?{wBgFEta5s)mwJHUp&-Rj=oAev191CMH{GRqxnJi^o|=y+Q*$||SUI(D_Qx0M#TO(lU!5NfMTP+^mmPP@vKy_vO5hoGN@i8*bwO0No~A*pjuRa;HIx{oo2$e-8@O$0TGq5ZqiS035?aMBK`rNbC&;vxt|CWBhii=a4GKfh*#JQQ%%gmfZe-49Fnr6-a?x-)|@>CaakvPLKU8F2@f;zjcw+!~-nKoX*(_k5nMle6&4OEYMkhR|*jRItA7G=WfVg(|`gWDBA1LroLtGuNePaI`7}tA-ESFWcp;X)Hh;{FC@V2Z<Ax<R@;U{ZMz@_tg@nB?#KcwZB0NToO8^8=%r|-QDQ4Fm5WiNu4+!ROpe17k+qYL&qdX26DD>oM9sW`@j+ud1~ebyn~XQy7P3-dl4QeWOPZyNTXRKQCE;@r{ywRb3f|L{kGTcx*04Q^@p2Yh4O*^)|5DGqA&z-YA&UavIv?BtXlk$&^P5V-k~Ke)33DpaLGh~TtO-%Lsf+;Lg^{kC_q+7HfdkLbz6;k5<$=V)8h`!NRo4;u6sB$cEHrTfy{+Tqlt0R5coU3$V<x*fLsL8%OyI6z%I<+AkzMbvpc)V$5Uw52b$B|o~SN-&ijB`!iUpRc|oyWUKPa*gB!fhI2x3Z829?l0pJd5_J2Mq;Ik*`VqHj30{Ats>HgE*V@=%ol<M&DOEp8IT}ep#v;GNW(W_s9qux2x9lY$~C(yQ;9eM}oS-xIvDCJukA0;B?2ah+dN@6gK0H`dw1+qwYW)IqNaA3oC*m4j2S7WO{|N1(MqR$TUgQ}Z+qyD@vHHx&U+I>j3jmL~zgLGl%BPIunl9^n|mjSy>ypW&1LX3kfVk`1Ep^~9#%6{AoYpO}$rM@x&k3&IevseQ)#6@yWr%$tUACrH9R(d_|J5Z=AD2%q_Nl$Ejj{J+3q$htpcbv2b>nvg=g;>!gn5fU$EQ@Oa+C@)C^ns8s2ylPP_(9)I#i`jaQW>iwv_w?bQ3q`D!IW_zI!^lnTR%qm<H_zS&QhB8U|mQEiB_7Ia?v?}8ARjvhb+gG{N~N1vQ03Is{j~Y%t66_Xg0lOTOW|*=0gi+)1k=aYR+>{OgXmd01?X0=KVfVKH*S|pnlYD@CuCsYn!WWl4R;jVP5FtvIx~Q%g8EU9gvmNqm~J;L%BqDUB8gC+z}NBs5Shf(A;_N^gMb{M<-?h9b7DjvO}51u?FOtI8r(}rbygrM2WZUw@>&6&gtVp#HqzBBEkNLJI9MWpMUcIWfCCrAPK!(Rzs`=0qKh@TQi83IHS41Mvc9mIzcFMU}C6X01cP07O>MiF<YXcFxwPkobaRP`xYYQYpBBL=k9E>nlt<}oFr9wXd8iQPhvHg-P@AR`4EqKpFpj0hWA7kVLl4E9v$3l^S7Pf*cz^QSs@<7=DoE`3SJ5e;IvUTml2AN#D6ltOyY*64xo$G;%weQE=1y)j~Av+d5B#9QJY}bERQT#^3}Wu(m!Cpkc*-^qzmibj6irS25h#gVne8b*;|T^L09pcCVO7>;0<bRLj8%LIe9;+jy%uCyI^is%bA#+PDH=~bFMSEpF(^KK3rB1F}HxmRNs7$Akb5}pfzm)GRwHTw40zu%gKohhP979m05g$5WM70zrUozsnSrGx#CcsF6O7UR6p*q`lh?%@<M+U;0x~*vQWV!mZ1A?bm2uL{v!Ke#b9epRSXd+p`Zj4aVJTqI79h;emG89x=mnk8^x)^V;ug6B_$#3q5Z9hqY45LO0x~pa<5;Fwn_kXGLIjoOHD2+{kNbtxh`)gdg>V)`?$3^2O$cv0NC%=Z*M=20oT$wT(bZ~yUF;IQGEocEasg~ly|)qniUF38Km9$C({v!Zy3b(X_TxK!b9+pnN6ht7r9*D1fTKD@h}Bx6hm_L>RN8C)7K1uY!6@hLYa$j7~)7isTRVw6EKMzlvU(kMpcoao|MvfxvDsovSh6>Ch?armEZn>Qok7&N?0cD=4lcvuY@=T@Kxr${!(X+QCM*S<3{YmZ{A^x2D`j1fJC;GGI4R7Ha8w9OCeq*?PeEN(^CuJ#H>hX&eYXxqS}-yRtXaDtaEH@edhoMs1W@H<dL{>!@aF+oOvgb$}H+>zcFLIC!L};*_HAxaev0brHL|UmSozX&+Z&)dOI0Zi0?I!6nN{kJM^$HvNPJFIz_ZYXR7qp%L#L;LgK#_SN~rzPSI33!SGjG+=q0<_>Jf)8>sryU{!|zn06jk<g|PQIPxL<D15jYjr7!0+@f$?oLUWws^X)#O4G-jW)jTY?MuB=5iZiDX}9l&Zi()gS4!k+uN6quZXI7rm6D{{OaosDg;-S{ZNmJ;nzTJxtv~2b_f7oMKmYS2jy$d!iPXT$zE-RQ)FW};Thxj<2fE>A;>^0-6`^yxYFyDDN?8p^G=^OW4opy9QuDGS7Ek-r^0;eOIH3NX5_I=+10MJ^u=Dvnm88=D#u|fYPR-idl6tzH+cYkW)#3$q3`I8<6!G#dC5|4z$~dap$VNoCEm^(b9&W08<dZ;f$A}0xra#EHG5)=sD`sVJ8`D@?kV`xIlI9V)O2e=A5dG+8BLR%~bk{fo0&n`DH<(UOsf<oAm-}*sxay3A>?3jC5wH_@Q(2;6@CqZMvMbgA>oTVm#D5n;PdDk7Se$VZF>&4;B`D#B>k^`T_DLJC4|CRZ0P2IeYUih|Z`(SgKo6~0TU|HA_gopH%_~>illa_OIY;b{QxfdWV`k|%YWrH1@&$;d{od%c8BVYdy0<Td_GQ<XZpf|j^)Y<Pt72sR!WrG#da4~V(I$nXH>s4|XPQNbEJDWi?3|pOFu_wffA~7_Ml)O3t(&=JO1>SX_GN1z-P#JvNOwLr%5q{708fx{+7uK$$8P<z3)zN6Xw;jqQlH@?(GL<7T)DqTa*)=5OA?J0K;#6<)!acXG3nmR42CJcry^Qm$`A^85Z9SPcz_VMzNH56eeR+(U5zO2oB9!>0OJ*i{wUQI6#8gz?1aTw$^i26UURW;`ZzZh!@IiTJVevDZ7Pl+(|x=1!UVNf@gR+g=k3hbgaxhn90xHpGjid|%9)0Tr>PlEr9Z^68EBHZa5oVjf3Kh97e1vuMM@*=kLqajE<tTWscdMqHW0zPkUl9Ihi>pZ>p77)+2IRzAYPr3;fCv^BvG(Slo95YMSkw`Rw^{*+}ubB(QXn}tiBjsbfRH60NJ+3&~hD(@18U?;A>q+^&OD*d=;3KH8Ms=^YSB81z8*-ePK0!C%-@%Hq7<s!8d1FR=c?0A7n-xWEa|E`(Q^GaSu9V1JahP&<zL@cC!<pwaZYoM*S@PZNU8BKamjsB3)n4MajN#+OyBC7v`DB^b5QbzeUT-{WF3Oqhf$T&qIQLSsG(i+=Dlk!$Wg!_|cQUuu5vetTf!m|5#IZOqdG9Yy_V5-pA#|+obhLsPvI;uj@DnGAm~U>}YMKnY;_+E!xXa3BiYj_0}bL$Hr0wWTf|Jr<MyP_*$)u%}T6zbRnoxJfk(W9s#BE32yx@jYe$mZ!qRYCqPtUw~=Xd=N&KaTNom5+yYn1>B>C?;cKWR+GDXwT|dDN9+*Lfr5{opXul8)FhRArwBROhLPgCh@WE4p*1YZFfi${N1`d>OiQ^~<=lzWlpyq(x3*I6as2K*9s1XPc6e0+#suPwYnLuKY!Tnq7an^GiH7}06`=9h=L|Z&IA@yoY?hQy}p%yic+<+eH#Pe<eoXac#-Vn%ngVZ;%_2PrI6!ebTk-~e2sqFNYU}y5#Bp5o!S~7}0<)&PnA=9=FG{=ER_q3_Q7J0oK4<r~sNiG_TGly+MaOwkgOYMO;LQxOyyAEe;;fN|@Y*j-1I`Qf#&2OOzHVB`3Y#{p)<FW{03pWf2LIbFZSd>~1_ab(A(~+|22J{Z&L|h;%dRMX~Z404fO84;3SanN97}q2_???xPA?+0ivDmjGD=PjNNurG7Ss_vI*wuUJOV28M4a&rzk);&l5e;<vhDU2Y^aOCLW4+hEE`$wtto19A3q|+gUry3Gf;>!WhVX(2=lfbUFaPbm%V?TtqneL!$tWD;fD2IVvX7?sRV5(<3?POkT-lzGrLc=v2BypJX`Im1Nd~J&99Y=&jZ?MujF!v@M0!UCoP&&j6#Nu1a=F9iFA}8g7~ZFhGJ?G!f#DGef4Z(pkoi&Pv<-#7ju+M)AX9H{Mt2Y?%FK*52MIsK?0lsnb;=`%z3nys^#mThn#e_BMzNRYRb2xfa=_D|>{6w7FpDeMq3^SMJvw>zT(%LR;q_1Y{C!1O2nmxvE|^#$OyMyOFZLD2^2jb_l;V(Z4<%y(r#2`xmZ1~EwGr^O^;GTJ2ijx>a^Wt;z0^^)3is$kU6*o$y%#PsU2rtFdW~JtuyVe;9bn#ulp}W$$urqURb3Uu?WfqKlQf|g1s}YDBUDozbKG}-8&I2aRNt^)J~WsPOU0@<$JIuZKvFBrsF@>s<+i1iGqZIqF(c$X*Hf}`Ertuy$BpHzLYTKh6XuuLrn+O=d04$l<%xrjBM`x#79hJ&(pIU#6t8=dBJ{N>FKtcT^KY3gofGb}{FA5X1w&=Jdyp-CA|4axdI884Dk-596z;8@lFbJg<S)TQU^6_tm<G(7#H;Q1v?Rw~^Q=up@;vh7$HoJ*lcsD|031wOv+mq|T-QcsDd}z~S_fwmm0Du?uS9s5+_alK7Lp*T{)!IVm8Fs+?q$X(0_l*^9aG`jZssRRb6{au6x1WV%e6~!TsLAzcyg)vKp#a#0W1XxR(v(R^u#6sSWIjKMXE(t#gC$!`ck?9a`QqjC$m?s<nP(Fi*nkpx)@su{8bY%c;_fv)qzeep}P_TA<S<gSC^3HEx1d{wh+x|Pao770@)E{DT@B^#NPCB05B6V6#8AEoz@V{VldBpPvq9P=JXTI6(LEgP3|PdU^zXm$XYh2`eqTlj(T4XlB5*9RMzc2lw)!bzrxb%O|}7W(_8G-ZLVKlcHIf_fOo73FfN26pSL<ZqO<ZMV_EF4<gkEl1{q*{?&erlgSad=pOSm{!$r6;t)Ad_tw={6phuL7;W&v>;&srAVV@VdEN|He2emRy3rpFuv@PY$$O)ODeDr!~zS5!+XNPoSOkq8Iew=_ltE5Uc0eH6XH`43_q7~=UUV7-tGCQ7Ba|i=0O03Aav+<sy`?ik!G75i5d42U`g%QGL!|^dnRmhdhXe5ssDZ0IH`D-}e+Ni+*9pLMw4hQ7H_<TsFPA>RIVm-Na@@$c`+*%b~_>?xpg)VovMa;~}KlF-?w_fJX?#rmMRjt`jx#C77$YvwbR?1_Z<@BZ{-=;_QBQ$+WXPJkwdOOR+FU7x35Qh~?-{@-xXf<<XOMzQKvr17@utCsWCi=kukpaxah-WKisIn4mr29(ME?$e~w)wpknmj(&8iFXBw2UZgOG+6jV{6+Zo}jQwL{UXLm~HDW7#7M&oM<+M4q~P>5W#qSxHUWyKNecrz!i{6in7aPapL=oxrQz(epRnBV81`3hXD^IkK~i_7hl}yT5V&J;$yU|6B32=#YRjQ|IjNEdaujBD)KuCO8tBXeaJa+$=l;w9qOUKPbS+*R)df8v`t`d#VdAD@NA_N`_Y7MW0hK!rvRiDtDY~EqWilFrv&$3%{CP9AsQZ)u6Nn`el0}0r}G3rNJJ-9a`Y`h+4>tFCCP3z8`eW3LUjWJ?f4*4@qG@1ZWu?^G@O(DxeGJd(t$WQ&7J3(W*K&Yw*bf>sE4V0T<NkD(gaOZSmf<H#i_ZG`<+@B)6#2ahRpW$*$(enq`K;<x-y)MZBbgRvh7Ef$*0Ef;Zt@WeP5>rL?lYr>w82kM$^A|5wTE1#Cvgr{ll6WCBW2sq5Q9$D%>-yd1MF}#Vps;Z&Ub8pTyK0cZB8U0FDc7t%Pj0Y^XEZSq&-16%2_vhb>nQGmP6DX%_H&u0YczyU`(IUg9y6kL_4?mDcyId_KQLmgtAUxLz{z<*}<~_cm%00f`Tw@sKDs(-3k}ws><p0ZAj62D(|8(?x72^R-fQ5I-0Ji;2=%FLAZGL&O!F{Q^pnd>Ta%Z`&LI00022j5gL(U_S6b=+uiJovs!E^~LU+nZ4{56}8`L{`JNyYIhH7W&$lbmTQ>YQYM*FdQ*~45H3#u02Kf@qXC)$fdR9k{G_IBheH2S_Lqzj`NmVB_Aw>;MS;I~)gNMUAj5%;jcOl+qFTc7l+|aSeIzRkT85I*B%tpxbjd6z7Q<fphnBOw$D^FB&?rdbcXv5lpLb!{*QzeY3<fiqV8x19&9A#*CNvti9gJPw$JBdI`VP!bnu`YdQ_5eFI8Q>7%U7JoVM#{vekfasdEND|(RZ<kVs29m`<S$<aAS1=!urZaQwHoQgE!6Ax#h1+&=y%Bt-K2Mc?zXm_{yTER5(`l>xXz;x}}WDX*i6HI2@0vCq#L|{CY6!e$uq6G7RT2t3}c8Q!+Hgu&bg`g86u1i!E<F*mP|?8;=U$;rKTvLhFd!YBZY4gX$wpM&h$ql`^~kBs`+_fxQxBdmbrQtJtNXJzLsq8ip2qv<-^q`S*A(o{fgT$Nd}o0>pbh<LrJf?sI-JHVA$ylCGW5W1xy+OWQ{ijo19|ZoVHS`j8M9Tr%Bo5Q$KN1`!AjQqO`^77MnPRf<N4=`l7Qp;TeYheRJ6iOAzaG7VE8#ATy_0)dYLGRwi=78Ghhs-4^NfH-u1YzOd3VIwGv;HpRn6YPidun6hkzLn6Hlg#k3TPl4gbAS=CPvSNtIDE@ieo-=4PUv(_ozCRkYSwymy~VOmqPo)Y#wL@9QBWSIj|z4L7hI@V5a2bQoTSq|b!7V3R##;(t!<vb2<2>QvYx?XS~8!qokQ*oH0@wh2g^uwQWniy`cq3s$|{_O5!rQl?CRj$XCJhVNYZ|tdyvIQ>}psbN^QHe^I@Y10_jylFe~kPqHWu@ZQBprwzuW&J(DGb-rG|$mDrgFU9LWE>&^LqoUB49X_05ac8TtXhziE2e0(R9T%TI5&I#4=5RsPb&9g<V&2wXenp1O3+G$JcYiXL$gJzr|cl@bcQt3l7Pbrzi|L_obQIi0aZx>i^ZY#>Uya^E_#lEdRn>Q|dkkNfM!??XgvV#OR;#zC-o-gy)vgg!h%z9YUJ8C3O<OsqLMvV`0$CbP4SQ1BP<J!(-qE#5$S@qzK<aN}6Adhei!!{(T!+M#FYE(4~vO&|~AzcZ5JgWne;$Xm?ob~u5h>SQ?=hk6T<uBYvuXXb5c8{tphyn{vXzxeDsvzUab=})MDG-rM2&2hQMh-c%yF1SK<cyKo(4&b_A`WMvv?72yI6%6VRQtL!BAN|f`*QFYwlmaEO6j(v+$m**ySwtxH@UCSJ6EGnZJ#_w<Z~J4gFU_8N!*TLTFX2FgdXg1<ju{j;q(8y3-T04l%J3E7uhFt&pfhSMa7H5XafmeXsFQpwNOEZjPbR$bbqs<*Vf|L{a|D)D}d);G;I!5`55x0l6(+VaZ=M-kJCFBQHI+MFDjSg5~H*4=fiP(akgbQhcnf8-9{m3^hpIPxYdq9a!k@rckc*UVh+8h*^}0h76tv*vIM-qz2|Xm3K8($d_E@>LQhuZ)DRI)oun=MVwQT!=a%$|63&}9y45;aHfM|5tF=GZcHeWaDp6I1`osZ9DABn*2@qA%Hua!{9RT%HOEym49^{>`I~A|2t;#$UPI@Kv@xkg1ZA;f76|e2?M%q_s#Yc%0K@Y{wA`|C%`76_8>~Z%hc2N>UnR=Q$6Kp^+lvH`llM_g#jI!anUQ;?1PBTu6sf}uX$f@&@%pck32M^GO{F87dT+$V3P(=*r%D6rk?D`1|eY+4+4Esphcrp_hnJDC{28dor28LmuhaxD#qH4E_bsOY$4vO5fSYAY*ira#k=JjWQg<<;4z)ewrj>x(*Fcj|7?I}hwmHx9@qFkVN@h4?v!QMa}0J!hy@PMLs<R(rkIOAqhWx(Cfc2yFJ<yR=rr6~D5kF1ko9Kk^!Z68cfmnD%%OK4>yo8Xu>TKqd8VEOPv`pNL7YDcdOjMp#foUBefI74?CA9I?cQA)3*^&C#C!`aU#WZ#axkF}>n^<onHo;F;3xM(=pAU%J6u^%oR$b*u(`AIo3$P>1nbd}x>G0NvF-mvF{pLG@u#Nwp;|L3Dky}9bml#?Eeuir$XG;56sGyF=;D2s`=Xc@7XVAiO5Es@eysjqlj#0kSf1c&OfRy*0sv05j*FQLDvM0$sB1O#(102CG?5QyX9csL%;vKUeO0rcR;5tE*Xm&MHi^C&RI@r+{_u)qKVFfcF}Xb1rB1JG|YSw)<l@m8YMGv?0f+@5XpDI*J{niXaOm&Ae!db+2{TwJ0aB&6$YR7!)YiwzzMJn=2n#YhB5Us;?j1^HGTbW)bJVL*G>4Q~4<J&A_;s3czNKs>Xf?>IW3q_NQ@O?ak?&R+wJqE~{VIgZH(NR`N`M#}r`5q0|*aowzQ*gN}X^4>sZ`uX0FuMMebN2!Wb+D55lk*jKN#E-k`rlQ>A;x=F#z0i%$KDaqj!if$apq8MMgs0jh%(=v@y7ET4{j?YN1qS!|E5i0e2PDy+B!S<#wJRAC!O6KNPT-Yx=c${mXZ0GUTEnA!(!@Gj^g?Zgl#Arz#U*z<TcW{woDArCy02060zNDP_)-Z2NSdh97}ppM^uu*bZBp`CCJ|;GcW>iX{|8sIQ4O=Rh-OHVP#M?ND(q}6*+jBv1_#@V3#iNH)Cj5u6++(HCL%iLzBQsyiirx?=xiuE(F3num|l22uCCB*uP~vBrITd1Zy03S{{Al+HYQ7jN-j)*`W2F6^`0A+^d4=2ny`ORhaH|Vbt?&_SHruGSA6Md9~=8Hi%;@O)P{PH5c+__{YUpo%g{3X7_2#!v?3B6cOUAIQ>dQ$NumhlH2MRHq|glTl0Juz3`zWK&Xks}CUe1r5}Y|5eW9D{G<JeM&y#PN9ynJAz?<az&j!F-MM+qOvN>zti$XWHJ(vI)aTOn-K*LvDjPnGFZQW9w#>@YDf{9FikpH|1)u`U#04*RSDLeyoyL$B9ub`*pmU#?7W`#DW@Rf@?uF1P~jj~@$$vVmifFFKXI+Fh5m77y%+;>+|ZXGY<mX3M|x&o)2AKzca*YtSVYH(OAZn-a%=Dpqxj&uS9nbP>etOD+ZPpWC{`EWzvT^4e!I#q7n1xT1Fb!{||$P>~;W7XFM;e4uSu!rm0HTww@E>g1@U*X&mN0T<?GKkJi;K!&f_(N<Weq`V(QQ8@AVY=$n-z$uVGK<~NNs4F$E@e!NN`C7)R8D<coG0%MG34f{KGI*VfjW#+y)XdME`YF&rqF+C&>vKzQVsC9M<XREvh9?t7-8`6hyAECdDa5ov~N$?*7Zzi(5FvHmEnV`XBptd5o-flfxyO6`eq`Z7X#|(G|Q!#TqjXPwu-MTgwmI)SK7Y<X`Wq-#{(y=IgqHKh{u{jg#!n4K4|sOBU)NdL!KZD5p@w;YxET<lfy+*G;JLrlk`R!y=8^rTq>9og%ylf<C!Ia!CS<y>x24MrfxUIMH$JONRmdNb~A;sxCMUA#+M+px+7A09xU&!w9dq{k6$;KpXJiaCLWFenfyZR5)Hj<v94L5Fv+%v2&hIDt2BwuL-=fh_Cj8ee+tt&Lt^u@B#nGLAaf%XKZHaNX(;M?7MJS6S~hjSR3y<@Xv%=0srlCv8y|ktWOmza8iLy5cb`O(_uVRuDTDkltnXq6WeJ;M2HB!QG?#qG;X)-NLnmuQL=;JOB5zHos0OJBO`?>kCR^i7xZhChS!Ux02u&5m!oiMm4;L&9UaL`OV^0&D<On(rSS8hZ$i*>&RRYHC>ePMCTA~W!?OIk)2?)yhlvAE4oDcQw+Gw;VO7D?1>~I^z_uCo#Z58n%>fCeP43rRT3JUp$M2j&I8m`b^#M(Q1w#H-`jIJUfnC`1_^e7)%NEc!&sn5$D8qK2(_prh`32;ARpZwTiF;2s-k8tsnC5D|_!xLgdjsiiS?sW9k(<K0x5)-r5<{NfajfCT(U|J=27IF<EQc9xn^C^ZQe4jWr=6(WldO(V`vMJ%KMLw2Om{va5P!J*&KlWXRd}HUJXx4@Fi_-qNU)ph;zrwWTqn)NWFhvX*to0-l1-LUA@a-3D{LszO_{}LBcRM?jlrqP<>nZBS_vg?PC+ER?90}ef53RJ+LjL><H$M{tEB`AdmmIgktAGph9cZjyV=I}0`LK%E@0sv$hyP=}^vdhPksi8&v(IEaAXuZ+l3_LIy>`skB=nC4*{h8GJQ$SQ4kDh9DA%#mkR1(rFoh5crBu;0pPHMO?+9TfkRhF0U;?U3(?EQlF=dGhraRPgB3K>e@bjLLkM5P23HxFiPiHlmDAfTgw&B&+f2^$Nj>_RHY;DJ%i?p(1C^o_YcAI>%`0=)QUf#LRpr(V~0kVOv7Bqa9Whdya0$Akni3W&dD-ND|gg-D)f73&I&y_hJ*H60|7OnQbgyDe27ne@TPUeW%!HX8<4c^9urGS{R(Eg0r*X`5U8FEg>Qt{K8kj(;0#XDo`jFX+0^nmX62+6VH=Q0w6+V%p@3#SvtdY(InpYB0`$RBtJ_xNZ6n?{RJ4&WVgdFDc#^(mYf+^`XnQMG<UkqjchWN&YVRu%>P)}B29+H70;+1kao{WP<y*fQGV`dF#|X_s<EtkzNGnv`CS_pMiJRV5<e9MN2;9yZh>d%KPu@sTd+{u@)l>2A)$il|E2Ex|S~g%k4v+`KcE?#0#NO5fJAsO8?MDn5#56G3L@@QjcsQz-&`@W#$c#Dew2B6H^bi(2&@Jk1Jx?Z<69;W*_|p8c&i9z<CNmJ3Ph>9)W=kf0G$H(B<48CeYHE|L?(6h>*COr~R^gZt7!K2*aQ?Z#zW9qE$|fTh%pw@6c6ud(PdE_NgMhLgqoQBbkqkTcjg-6RaJjx%LD!je5yaaCIY0U(dBak}|S(qb+l*3XQ_-p@6|-p#cC-9c&{hIhE(bxR$GhM`*yh_}iBd~2|gD$uGahj8io@djb3UptR43l*I2FoDHg1t~<PWMT(<Kq0$Tkb->R`<%iir!%OZEqti{gnmV8Rd;SX+ifaGR$1Aye{E*BRQsG)M9nmfYcf}_o9Tr)brTiS9X|f?`jbuoe#yTJbS4KU7ERZ>X@x_e*Z!+XeM>wVhF_yz8aXE`q6h>8HgetmAVW!b#G7XR^7x+lJu7D}<awzIbsR0Y9c0P)sL4OH-ZYkMOQjJTm^mw>p$q>>?hq$kOnTAYj#)Nlyz9_j>ES-S%RpO(P}RIf(N+c)iJFa2LKa@BvU=b=esp%N*Uwl8TgR6m+&OUYXJ(@!cxPgTtd}bJiCYPGAX@DqsLT*_#-x->VP*F*HU%M=ussxBAeLa|v~NBR77sPnKgu%bC_&cqb4K&h^R7UL&fx$lW~ej+(tJ4}RA16voga8reW**qH!Ygwdr7P&5us>b`~nA2u=S)Rc{JSf1b?QkAg&b~EBI$kp{2@FO!r~D1b-!|2wir9mn}BPqW!?6W!*)zgM=iOT;VU+)0xqA{w1&K?t=SPnqcyzSoO2;N8eaT`IG{A3tSV3Vnq&R8Y?g}G`Tv{gt>8bUAkHVAkkNI@dkp~l!zL6)Yb2d*xs|Q*gPPQR_=j2Z6Yw|RB3hFoxnQz@fk(%9n2jA0X|x0slNHq4$Ad#_!C@j3)8dSLaL*C1Lqq^)ckWlGIlprrJ;1H23^9Wy$A^-=@39Q_l))d?N>OxZ5-m@ovFIZxw53>5Ot%9uhrppYOdORFpmzwzR&{7J?=#PL9f24xw+*Ud@32k5;8U5CP~tQP_rX%ZyMoJ22oUrSW`?exS^HFR3h(?$Q`uzzjjEw?r8R=L?eHp{tx5csAdCWCxKUC-pvydd<u!;TJ-Rf)Wv3XT!q2k!zDY=1=5T-*U@P2aI|dxSf3-#bX50!weHd6IUBG$)P1tw36GW`K)N*69mE!W7S^D%J0Fj{TlBH0#g2^vEi=IFmm`ani&mth;oJoyAgoIn0)ynjtuY~fPE_S~g}mZPNfxtG3)*CqqA{=KN5dB>4+25`R>M~(CN2)K3fvvStFZvka!xE6Ga%>>co8nz`b&LWaB^>-(E-AIT8}G-b8_tuwT^(=Q$h>~^{bj+_uVh^I)!X5vTjZgBN|8ZugCCRPCs;!Y4uvR+wdp3`7TS2givJcEPb?4g9i5sFPa3GlHi*;@R|%S>Mb<i<z!`P^^~T~lJNp#XO<Vv|D{yqa|8fw3pZ!}nv;u`bH_slW$@8L&jwcB;7J%74UKD%I+f!@!n!|=zcvFIYM=+sN?#6}OX^V#^XMpKhfkN4>F`btY#8wAGF+U!jLuLAQp)DKNc$eH?Y5FQ@=g|AB6Gg(FCo9?p<SgpE>O)Hfv@d};9sVkKtR%M9_uCn(P|VlL<x(!5rzk)rFaGU_YY|gTk?a*Ich*N$ROaAx)_Z{^hy;E6KPTyHnfv|RzpomqKO`dILS%h<WiBEKwt$)IV)GHO9P_4;9tm}u;|j^V*!Q=rj<+4>J{|wT2{dhwM04|ot>B8G{c8Ft7tt~7X1}D)5&1-ggGd5A!-Fcx4$p{<ffB-W>g?$eQIY%TY&Tgzef9b>@x`l2m-PDfg1XwAqlv{U~oI^1&N3QLC|L=Xu8sqswFwwkLqBP9B}hLD>Wmw>WOqhh%GO3zb-#7W}DB`?2P&UZ%wlm^}a}Mp85^kVg|e-Xl&osu6v`r+0_f5Ouo=8#*Fx=00x24@QxM2Adb4Lj-w<!9)V;r8AK$rk0j$)#sUqT7c#1-{*DG^2FMDruy>LnQMMQHA`TWWKLY<P1%W~UG<>7$vY)ML8Z7{KdJgRIu**k;tzD35OEP^G+ZS{1EKVTS$fW%bSi4QDOw9-;o~`RnVD#|_6Y4ja(H%bU6ql7m01p0nEjm)m?V*I2xN@T`^mX`hyA*|1FR99lH=IYZe|KM-t9+gLRW_9B9B4Bn$5E@u(E=2^BF};04ejN<70rJLVO%Q+5E#?4T+!3!yg5QnL{h!sGT_M#xZzBUFVw)DcM|z0{3r`XbF&OCfPMsy-0bV=tQ_0pcgrR?`=oV9lY<sPpdGp}^MGbo?U7&D79csC)PZ;{o+>}si>bq0bO_7oQ{o~Rw~F2BC4{|6(61FC9?aHdW3!w26S3!{&v1}&DNt%p7bSrl2=H)fG$W{7^#J$0RhQEA$f>RXEZvLG24o-i_^52QfmZI<3=ROl@a-8i4W3ApPS321iO7Yrv;Ht?)O{76vtoq{CoW-31=I?*fe8QZg`hn`L^8-r@zp3*DNfHT<@hu(I~%*_)(3x|)6jrEe+AKAfNL3W54IHeD+VaPwj}TUkh&QOx!l?_SVU1m?3yJxE2G&gA9nP`*=?)<y|U!za#r~?i+nBvitjqc|GW0DL<m87%;$Wmprb~U?{AK0b$jaN2ogUGr~*0$u#f;OW#yT~K@4V`gwwKb5SMeSlpAr&w#6tYaXCmBu@DTUvEbL{2J9Pv(V9{?!y3i~+@}Bd9XFXbmttZP0NzTLw+lHtAufdJ8YPh6u<d}47Z#A-l^Rp{S5gH|Zz8v`KN%l30XFaMZUe210}-?}nPfd2Bb?XE*GhtUmIwkS&GS??H5ALPESo+0b67gzqvY5CdwNQ^5Tc|2!Q|M4LPPn6<~z_T<?*?~EAh+q`2NOo7s&J&5B(~In)h$1Y1EYFZyCusBc|iB?6>SUYifboCsg7%mJvDuH5Es|3B)@g!uMYYVmgqO?Oq=!6s8mv{<hfm4Jy#Z&1Z0-Nwhq>1;+n{YpX;MwARD;Nl%VNr~L&TwuMd?K0PBynO%k;RVu;A>C_(8NB`!11yu1wz#?+8;X|2AP6f%)-Fu`E;@91pohhEY!0Fs3V=@pCe8nT1;&{F_^p|2yAE1L{@gkAe1lYhMc=(4%+3Yut2-RElgO@R(lWOJ1&e9vq@@H{uK6IHbMDohO(oqjY)KuODvzEK$V?%KXuRxlk?(*K+aY{zqwY8E@ST2HgUOX+DG;)6y#Z)BmUT8~`T!Wo^@G2!s%5Cg~!Bze?@a5((!)HvTf{$BRhWk?-qYydo{t<ciZc$h}0;ASPCQ1HxfMW)p2s>c-AU~5-^<@SxQYYZjI0`s5ur02!fkT44<{Z8zSC7Ukg}{qZK@L7$3!+!;QE(uj9YO&_g<2#488a6JO;%nY1h<4h%R%53&KC#xLdA%dOh(`n#D0+)$}+l<S827LK|2K^C6WtkczZOWCJT2nu>lBRQZj+TiOa3YwaZ<U!Uo-N2G2r^jA*=`VQOAc`{GDiZqEdwJ;sH}YyG_%<1~sOu8ww!+l#aCZ(P_`R5u7ZjM&r**?$g*CQ51#vB~9p1I{TsdS96_POJz$1L}H%;<al2<-34be`JO)-}TLr7mKQAj<7{wdY{%63OPrOA~_WU2lMqNKovTy2@d2>{&vH3-m0)bUZ|m0sWVD6e(&{$rnAO{k80!U5({{40J3=x?^GQtRIsM}VXr~6*(UdFS^;=u>4K1T&jubf(B|=beF~u)LjA*x0Ar3DMwVj%1_g?jq)mFiAkn(6Tm>z`-g5gNnV<X*XYXLdnZ2vc%}$?jiIXgqv^68Z>gMK#AL``y*1?w$i<~4JE<*~;xBO3&zj;b;Q!sUe<Ih2*dT0h0>3bA8LHM+(G!KhKZ<IC)=K#GF{ZSKfW&)ZHUdH(M$fx2mRp|J){<Df8O8|C7vxRZrr1TC;p2G(bBCwa1j*R{kGsb<S0{RZiTX~{&P$bdsNdTcKIeFrkSVA_QwnLL6GW-V_fj*~qjN*p{G!Xwtu0|SpbT|)K7VKu&XJWUGj6;{!vP&x>2glb}?gylUhj%bYw;Sc5=#&0EGZa67*UPd!Kqbh;!i5ASuD_&2lDWzfkqEz4uXdfe00N>4j=nd#HZvLCoGN=>Se$dh`qn_&GdmId1chVH!#nC%H`%_vu6ZbjAtRNm9<Gg2jbh^U2mmLFU>mC!qQ$2a%WV<u9k=zr!KAU-fx=<-D?Gs%u3kDru$${jcF{<BOz$1aF(33TLE;Hm>(b<^QwrDVC=E@nd=WGOm9MVB%z_d1P*w?pN!YQ(SY1%|KMD%~+IX)z3r4ta$_gFADMZL7#$qscqr4#&Ig`BGOym#jI8RYY^Q~Mj4RLsG2765Dp~6}Q+72zoEzpyM_l)ff6`7TA?9^nDJ!#4!g~_F`S_G4I^00fXeZ-askANUGmq<qLv2l0I;xO1UHE6Mlg-w^D%|wzfh%7fM3`M52M(6YK55GITue@<F!{ZTh1}rsYzi#;<D9W%Hh3FX%ZXQ{MKPb6~V#K(Q%^&g+jp1uBZ-#EIXl9=nnJGAs_LCf%>lK<&JDxHw$_L7$B$jVI2j-WiJZ1ajRORsVTFZ4Y-(8*)ypq3tV*yqxn%4-tW5NmI><x0Osgp8gwaA4(VCD$Ye;^hwjJC&b4YLAJ=|cgJ+8I^zBG!}3r2putJew}Sg~s)!4?rY~O?C$&&~Gs!nGTUu?&L;TLe(l;xuAhVGQB&K=~V!aI^GZ+nD>o;CJUz=RD)5T$$`5FysxUkbw_glyb#E%UOP99gerMa!eCbTBwiZXeezPW{wTXhz}wErMv%jepNFYW$)O^wHZWmw!7ujZZISMTD6ddg4%(YZk#hp8CoZ5i{cKBFH5rIPgrfay%GUF(F5HOj@}*##g-%9ALPYs3R7&f$89{Y~CQlPfTWeYG(HHqXnxAF;<cyB4d$=|RkKN!RVaBkFd9M@AJfRo2++Lv7I@eKd0!Ll2)K8$Lp=PG7r0%>2XtwXx1OO&gEYoAnGalb9lhkOn{jvu}eV}FWScQK#PW(WKjM`;qen+n2>BL7&@-_zHyPPHp&Zb*XinUpV+YeEtZ61?2mMJT<f5EX4J1}2Spr68ns1Mr-m*~G74)YstC$%>Rj_TyYSr7(#PD`-;+p59cW(q%QsJv920o*yT^nSo{!&DB)74d6GMB`OC@OHwQ=SJN8hjX$i@$#Pvv5_B4fRw({!<2X`rc|SgQm07#`a-M^oDk{M$Ce*@0f=%=9P+z*z`?=V2y=7$sL(s|x@I=MYH0w#qq;veQj?|l4N__rmJ|tP?*S(1QdSMdLu5986o)2A?kgAB-cRl{Ip-6i)u%-*s;ATu=wyr4Bvn+EJV4x&VbfOsCaj-x+I6QL9#6P|dd?ma$<XAWBEKAn5F+l6B=3wH(V39j3!?50K-+xntu<k~n5LlJ-c?f20o8TFf!eX<jZhrLESbj^LdwJRvsp)A?UZ=wVFUD012nDSZXNY{-81uoj+W_i8I3}RK1gy<UtBgCV(S=?w2LY~rd<+O35I(ZIxf$@5Na}X>H>}|HlnsgUmiK(ya(oY08{&4)TY&EKDB6}vIeumnCJK&P2FQCb5O!BoDNaXeL}ei<|UFzGa?n~)dEZCAS`}B(Z+*XI1cg@a5$;6d{H5aJeT6(bR5m8C~#uv0Rx>#IZk(5Lil8LR}{zz8jz4iB4MBP^clqO3=5MTD+{)B91cLKtG+Aoh!*ekO->CJu!qu|AL|BQMM3D&=33c@;pEdbjv~qNSTP)QSxrK+D6%IZ0i+dR!6+TOO<RWe3hPh@rpUl@m`s7KEZlTM9I=XlZmHpb6)2cy+#lDi3>Um-Gt72umy)g{wVdl8n=1ZeKZS)6+=?|`g#qm3%JECiDbdwBLMn5A8m`-34ZKaK+`}LhzF~StZCifX)CTBi@dxI$z~G>|OKd2(U$&BK9~FvSx<(Eg)5%}Fz|JA+DHf_d-{h#)=ZK>g->BWp_O}DI)P-I1bW0>RporOIDH~jGQvD|a^BkedVw$ZYGTocr8TJIy5zl$epwoDu!-!$`lxI@tJncs9p<=jR2W^wm4&m>gqh=G&8_LjDYsm;k!T{Z3U$#t&9fCr_kH^@na@_CsTR5?t9x&EBc8et@&f9&%(_RXeBE=BLQpuL-1L-&{DUttyAY6CnU9u7b(wb<P&fXXOkApU|A$BIVe;)LzBm61bvs`{n2B~SgFv&g?h9Ytipnh$`@nf`4TLXTCXO1i2%5d$OqJdhVPYVniVcojC#^4z3+)~jeNE%#r7^g>)nPpzN_sZJShb`Lppy&4Tpk3o|bOvL-w4Wo|+q|=3$Bz_X&;?3Y6W1lxpMt=y9!h%;<#@+((DwgZ5oU=L(KrO0_P+x^NLFjX)uC{!u=`Bi-3XoKbBD05Fsrx=f%BAU$!>*GkUAZVtc;cy^#hDRi`^DG+pmE#<GiCEw*YfVWHq<5?@?zwo|L?0HtwaCvEf%_ax67|h9!AxmAoY4Xq2q8Qcfva<?7*(>yRi0FnWS}lsXdbvcJi5Mv_%hu$`eV+t|u1L|xG=*gjXQWWs-HW0G{AoSR|!Dn~<HzWZ=O*zlPjd%Pq9bw0@Dv%o@LAa#>glz&XNMqsQtplw*|>!XvdM90^>GJq!?8QeIn28Da-WeX(lF)K^oQ9;s4<EBeYJc8!b7e}bn#YX#7*UrZV)sTUB+pIN#$7x&wR7>w^3IuU*I7N%hej>D+LU(A#S@bN8W3xl&$~JRpQ(#plb}_NF_UW^zsWlT_RBWYF(9OvBk!YJK%MA<#Sj_k~SYDV7v?MZyU+Et+`ngzi4gLM(Y=WGQwx*oueuhko{L*B%*3d8doCh<fNy!@qCo1U>KDmimo8%<iSoR=Jd<cSe-cm2Kmplv}Sk<HnA=)6`JU54DMvfux*f6ye)SGpj5<NkROE;97VZcUd`w)2*P8N<6Ni*Ptw{YqJS$IM1-`EkSh}PHa?<l;B+aO5q<f`33IFT4|;vdAwrY}gr*@}!8!TZvP5(|Qdd(?#-(<L5o&ZMB*desxI9*S0GQ3XS>L&mEmob(8Uc-#bklPa}wIF#)4LjtNJ=}KJ&TyW&#h(0)|VI*n&R^^*>&?EY-HE(uk7uWM-@25|RZAutojRxtw;}t3-ZpGTOJ{DfHl<Bx4{@*s@4Yc|?KoV|vgEsj1euDRP-(>VoZ`2?Yq<lX`<WF8qj5h=$E95@B<D)Og{*?~g`WGru7BQ*ic82QkgU^;DL8K+v%mOV`wmj`xKqg#FO{PSeoMg!ssIxGVh8c*ldB6<<&1M*G+28$brnsgPr`a}t6y6eYsl}^mqI!i98(Nv!m1ky|?bj6e@5W~%UJV=JT1ZPa6<%EeIy}5ABV`-2Q=>)msPqsa9)d8SGRv^mVyS_L53_BjiG!{k^>2kR#Hpt)bZ?EnYMgslI!_;|n$m?=oswBI8a643)JTdcWm?Lw9!QoMannK@Q0R_#rkZWYnC^e+XOa-mhg7{_%vWcXL#~s^z$wIaNrA}^w{B0+yAyC0>|gD2prkzvOqqv(msr*)u%W=I9$2o)L}FZgvW@}694NQJ3y=@w1;uuv`P)L<KUm)QW*3Tzw;In)AF!5anz~sV=5zkKo)^z2i+xD_<BlchLW9f7@H~fV(n70Zv03ZlwsRa|g7$T(q%L9<;wL&wWsxg*R!8}Ji<s45DHprO%C5ESDEDEY=53^{A6VlDli&+-2n<Y#2nV2{uh;rRwQ35`4Y7Xh@*$Y#)>}^P=;|8VKri#G_X|=hwM>1-N)uvm{ZMxA(Q<dz_oJAW93Kgscg}pjBP$iqNYs>*SVz<?H8yb<u0Q$X%toN_moHm#g1<PP0MKZXih%dE#M{(P;ne7*GvX-!du_^CTPdCMCtII-2ZH*cj3q4og<2#qdljY`{F5JnQ}F5!3>O)bKYKeRITq)Ej^zBC>}|ODvr_x`d)YXleaK1nAmrWz;nS{$kf#`o&#D&iS<%Wi{%c($Mh88ZS_~cCN!WoaZ~U)pty-W$7HZNvHA++TyxR;z?{Psa9XW_5CCwR!i1%vq0!el*t_1{j)%bxqemX*_osGBhIZ>~co@AFQD-g%m+M!ZJad}f+QixaC5##$^Hep(^l?C=Lmg&M89H$Q2RHR~%X$GWd=jJx9o)gwbv|6g}In~SMlx^QW=7s~1oHFC*mYyb~QrD+(_CP~g6xb-#W!cNwR>a7QdT~=m)E)lL(k0=q(plVV%0sTsyUp)m+Fk>Pc6gRctG4bwVUaj@EA;F#9m{asu7JWS_Ux;T6C-4ylR00Y3S-ttXrxUmR4zi_h!i#kQEugHHJFbw_Nlyre~n)pLUFT-B_b5ZB_LQm>Jr7!7&geVypHw&Nu!%&Tnk%jfFw35L5ShxpOal@KK;DP^I~Lg4t9$L&x#8ACl>g8YW1bG>mm}xC>E96RqEP|hKCM;T`I3@AKUrE4G8VelhQKJ{X7fg3GbB9t7wv5{fkP69S|N0M-mJ*z&eg&WcHlUtaFS<%zg1$BLBYK`S@tXsHEW1)%g&6vfCbHAkh*cu85z4u#(5j=I5npZX!Vw!762pIU-RXzR^EBp_YW*g5m*e|8zVx3>{sqO{$?*lbq-ZwBn(yuJzW=A-Y46{S`wr5b~MQgph!bYCTcTt1T*4m&7zvUNG}dD}sOih#{mKL$~G6sKvgD+>?cNsW%v)#LRAhpJj4^vT+w?>>N$ey#pqJ`jaNyTZ7Lv)gXe&b5Nr8YkNLmM-J=lDAf)gr=mz`o=*~xm+-zKCvXL|Fb<k0n`-Os`C^S$g2XhX9HrsVb%DciTSn6-GDgQItXLw4rfubsbrvE)H40D^bGa+&J+};lj`G5<s`e!l6&-L3dYvF;=iq=<P1$Qx@?H#6dUXvo{2ANA9#~k#nhP3m?v4})fmXrH4uKF{PB+`5mt1`cUX1~ri6c&eiWs552m)4|z}5&@vMW|BKpw`$SeZZoU2t<Zn(_krkJVI3B99Gh0PX){LbEx3`PECqy=-Z(K1Oll6j%+)mjoTY{ZjxMC5ujDv_?*`s}}ZW9?|~K-8j)bjuWJ7ay%h5po~m5S{P(=wxzj~ko98$yhj@J)ZJ?U^W0WMF0LHT@T$E`Kp86!Iv3Ly^-(Jtxo|%kq}=BK88bQU*Zs;rOh#jq0_^8f<TGvDXoK2tvqJ(&-!`)b^xe37VWJ*HyBiwB6G4;zMb_wLv?Lvj?|Aqa#fK2Pr$)D}+a_^>aER?-V8yD9h%|J`J}<7yKjbH*H;(<H1v4@Fp?=@QcELh?6_<Lj@K<-Jy8VwnAjRUg49E2Rw>P2giOHjdecWP%4N0J1!f<@mU;~p&Z=-6t^|r|k-;1whEB@224jkppqyqkB{5iINOhCxYWpuhSuC=TOcIb_MAb=Pt+zsDv18Wq?J0}1%#B>+C_mgaxJ#%e6V*>W>gYh)_>f3%2neyKNsD+8e60m+8gMb4P#Qvn$PPhIXxaqBU8d}+{N}44D?lcb>u-_f7MFTL6xGBT4Wj(9rVN|LcM=O~KZ>va<flI1*=xD-t)BFU0fX~je1skjIpzBl+4^_#r@rq^|@to=HWGZg;?gca=eNGyFLFYTlGXrlP(i$%Kwlv%xo%^~An1SaEU+@iaDh=SN&W>3YP%k*W6;HRnR9poyk!d67v|946N1BkIX%2>U?`M;-3VAubF#=YvngXYm=1UDr7Q_d@!j<j=25J<swjN2&9?lY=I96YDWOSP)J*b&`x*8Dbf4A!0jL#K*Xj(MeZHrK%1a3ldY}XQ-{-5!BWG{Usk*guA{`)UnEGnUXh|PeioOG7pssG_Zl_#N}V{5P+%KrPAjrIAzT@|Q@itLD;HG|0G&PHFwwplr%df_>>wB+$HpE4zF4U36JzMK0ECBf=Omzkw|ac|uRj{zI+Ug}wj-l@<6v06qWqzq>3a0PIw?EfW3>ujM)@=kI|S+t%44K*NSHKx#;s=J1#^mZ_ZT@Kf5CtI$e3*<<q$HWK7Tpv-G=7|{QAS6R^q}xEYgjj|$a;b|QM8KkM0aR5=Y;b)uAa)*tbA2XM;!QA|L-X(#4(1As_zqiZh4J_+CwSI0g~;n`9^7_ek}{(aS$gr}pw!6_c)aLt*QD_W;DD`&d#y`FN<<lhX0^xGNd(Uq=C+z-7E-n$RWU)_*j%>JjFN6}1rPmo-5`7e4esvDGEm|@g>z%tHGG!Zy^AJRVN94<(11!_lU7b#J6_Mpn%H?HuK)-i<72#F)S59thkS7v(L;ZN5~^;*!qKKDy*74FoEb`&6jW&E4dZ^d<Gfq%eMLCWvM~r)MvWwu1=v>VAtTzL=(P;lfi@U<EZe#D_|17S3RYyreq!_b?^$$-f*x>0+_34V4R#-_{4O*bO=XrZe2{5R^ojt#^8^AFR7o@7l%?iWy~9=RnPhcYAiia$PDqDSXbzYO<y{#nnQ+Ad#jRnk_ncZrOcIz`W{id&#uVljq#a6Cn?+Lq#cr(Pmt~l4!fUw(x=M|rPWhbIv3$hlZoB{z2vVME3fn`}66~;2ALR9ynIufcbj`p0zH*79FS*9Xcy^N4GtJL4G7f>1nronx!Q8rH>x@Z<iFmr0-#^tVVM4Ij&g|a?Wne{(ONhGB66oL03i)GHWkxUyiG<cs?EQOal+OB&=pWFbI7zA=LX}_<@2x#{TJqFQgTd(j4@J<^t%|6%2KLVnI(BRb14&|S_#W)e{LU*MaK9J)!eOPFHU9>LJ=C!``lqRxM<fpz^>-Cnvdkhn0THdVH<5e{P6(MZst)uhS4PDj2n=qncAOwHgG({UM;|fPMfJyca+o~!0pIRMz(e-Koi2pn)oyAH3)r6c$_Ozdnb;caLtm4xgzpfbVG3%qITMdMKoyFyM7|K6$pdf!%4&ny6z2_>c3%R@w!-Z*J}pZAHy)EhfLMtlFE=6uz4k3y+aycS7D5P3Xay+aVw{r%;vP}o=x-}H0P^hZr<-a3!5Rxog36Dk)VcQlCPDBYW5BB@f2cw-APL~tIqaPC8X7b;@YM9iRUm|sHzZ5{t?|^jxmvn3+Y98=H$9ZyzR&KOT58WIQxq5Lp${#}Tbyp;W%Ajc2XGD?o4NV6SLwSMXLT1^>H4dEL-`Q5yJ4664X2`ncOFtgj@Kd4g=e)~G}MA<NtyQh=?x{eZUu+vww1IVR?AxPD|noXhZYGQfAA3RwE@e#&O*FzV&cexMmZWJHfXBvYQ?$$5M4T>Dw~IZ@<vU>&Vrv;gHtB=4Gf#O@~h<J#+0(4D2q4RM*XW0ZjVQe!L9MA6iHriQ|!VYGH(twbLZ+V6_#Rp_z`8vy7G67j~UO*K?`<zwN}UJRh^5a`=w<s{LFwo_>2Ybe!z%D!TjmHucD|vnrcb$D-%&sJt8W8<b2B>zmUREr8^gfwv1M=8iQ3zxm)GSN$G+kH`;jkD1RHd2MnJYny&cT2pv)Ba3V-_rRYW+LSVnn=ogS6{P7f?X$OfqHRC2yC~J}I9)FP#YB)Xn_IglT+qTi_6tJf8EE*OKVhTcS`@AOBx>O1)J*<?ZNFhx@bpjE?a%c@U<DKEV<6q{w$P{r{z=GfZ@K#e;D0G(NYc;@S;MXZ=1<-&oD{2|>D!CQRGNx1bAdPT7{py3HBE*RfaGZn49-kYzc}gSe*M{kYLN#n}#t8}QCrt~SZl}gM)Qb)`rJU<U)O^_Ms>{|(OF9B$nrVrsMo34G=#-H#GR(<WGhec@i?6Pmp40^@!Uuzo3L&GQXX}vTH7G|c`<!6j$(ed{1gmSLg{)l-d^GyPQ!n+3G>vh!mTr0#?Jy!wNCG*xgVbZI8P(E;?wW2?WBR3l|A_8Z;m9*24;?Q9L0uNhZW3EgxSkIdFqGjvFl~ciLsAYE%P`7&fXJtr79pNAWF*9Dq^`+qvXTFHDhr!O!!CVGS5Njaag0O7XVQaAqQDz@l^|+qBWuYJiG5w0BqSVn`Exp+#B?KaInbVtFe6ewI(58mUUDICY~-3vJP?j_7jmOM$8^=Yj}3Q|JlHhFL?Fp+9qIC(De=;!eH&D{f{+OKxJ28|gdQj&!)SLm+_H?r+$1B#p0fc#S()A}WF>hnhp9$^7`G2zz{mD%_1xZ!^Y&G-4}~S<AI^hvLohhdv#P=UN*1V9RCpmm5~d*t-A~DGIn<(}T*V%vg-R3Jw8_uQ3qiKtBV~})duEY{X40oX%Q%|AWO2ML9V|xLrE8KcA<$b=trNyYl0Y&glUIo?X$~j&<q@skj!C!w>}Ib{Ar{Z29{$?yPdgf%$t9IJDJdaFUq+pA$;{oy-F_gkcQK%U$h9{}?8{qCs*)5mGqqe)THhLrWB&pP9)uDPyB8!c1Ob#b7R6dEGpH%^Hr?DCV4_iV?O)z~Eyi1q@~mv6N~pE_#FE@4%NwPV4<JYwX1U23vOJK#anjd7O-D(YPFB!4#ccb<H^yV>c^+pTLL^}rX(6if#xm9xPENNA;bb6@t#c|AaDvWmVF~s$UWqH;-n5vlMwy_9%NvJ#CwIA#u6E6)3?(1{f;}I<Ua8>|fhiE>wq8IT3G1R~!Ap*8BU{HT(gk%d(jhq6;qU+s;Y=FHK<yab)0|ae9GdL3<*i9MkMBw%rofW0G?z(VCC})>09$%v*BU%=O=|uNB%~IFfk}nuYuGBH#*pl&8WXie?iYA6dAZcoS6#;B+`yBIl%_qFXlK2{hk}780L(=&W#X=Cb*2fH1<5IaM6~V7KNbVcqmgjB5(=}UeAOWy5SYu1TXQau3s7Yx+K0T-bK2y=^d=UBrup}dDnW0HTi4iRy|m3}-$M*w^fu@dE0-4*eW3+~4Ryt~sSPkpq#m@TfQ|XjZwkxuorYiz|3#83?)9qPnEa^#bqd=_iBatbcVSp$g$$;4*!<o9*6w<ZRJn&lS)&<(hbZQqimKLlO%JNdp%R&e%JwMR=sc~-WH*p(k3BNCHzoA{?bh;qiE5ovXo6~9cAe%WVH+A;;UwCZ>?8~IaUCHQu97zdAHM3F#NiVJ@exjver6RYL{#-D&>N#*rDHG-Q}lY=o`Ew%5JdTQAl}tsVSu@Dh)g*epBD;CHj5pt^C1BrwISv5nx9+G_RN>|jZL84Mun0UH;e@sUMuFt9e~In7fCq&=K~V7TXu5Y`$(LT6|Q3zqv>l3fKMpW0%i*`7SSq9daiLy!gN-hPxs8g{CDY)ildC6GEw+m>JrA-DmT5?_hFD^SDj(O;ti(9_KFWPa-h%C#Ld{g)ITv}hHgAD#v!+Rmv>7V!~-fA2Uq*KYXbJgSjhIj7ZxBOnT1!}3!a_Ma{$!BVKy`nP{f<k849V)Zz6s7_SLQ-051Q-9?Rv>#zqy~5HAkf24T7d+CxDrxA0GUj_3QO&?Ffozx8x~eNoQiv)kF4G<@X3nY{Xm_<ET9Tm#A6_ep7RLMcDy69D+>J6xO5!b})hz;|{)kW)Ln-DbDeBBeHD=5)Br9q?W0qOS=;^BUu&r<`5#p9G9ak)plcbk{yi0hy@4h!<5Y+jJ<7q)A>7yjLM#N(k3L==jHey=9hZP1!5jn}DXI_KZZtqlkXAS~zx#{VWMpA)}hMV*5Oa7^!5C+Jl|mz+Mz^!5LCgCIa@8w=7Vs<wX1GI&l@AaYDeKhANF=7jplzJ?-ShWTJ*vl3`qD{X(e<h<%&xx!{hs3Vz}YS|)*5%nkLfq`~87s|=Neuja(?n6C^<7J`v8vIk{QTE?!<JJCw!)p?|kXAI~r068xa6q1tH85+dp4M|%Fpy1zbhscbo492iRsKKwsga|<o6R5MC24X#YP{?&)^d}SO4XWQMl#X@DWlX64tH3^x|M5P~JA1OOEeYu_PzYLGXK$tVEZCR{71wMY;FL=5ArQZth3cWodJDNH&&V#jAaN^khDHtqHYRb|RKd3gQPMM5Mv5Z2MhLQT0;Zs(ZiV;|vXpef<n{5bJoYHhinB!7Wp-y2#JJ#7O_$uCeXqDKyiYhZz$Hms)W%#~eOQDDi0W|o%|)0@CV?x&Cok<~U=k!yZo3M`U1U;#FB47!lf{9;?=geHBmyahoZ<Eor7|T)G11QRWSgNuy2R;nh)lL`g)>0yAbKp-jGrZl;^X%?D;%}nMoUBZHvGWUcBQOPW>3**iXXA1CrYz;QmQcQ+7Xu-iLgnQSbjYmeAS-AAPc+H1AFCT!$Yv}=ci!Y9A(#(gk(LcQ+SGQ<`D13&J4uqc0+?R<YU=Ow*O4fOvl+}qdE7%BH9_U?-;Z<of1<3EWF!i!f7C$*sI~SBHDuG_ZI_TQex!yqdDy!r2vwty@Q<;Fk+~}n<AN~e2W*sHjl5h!oys!pk_|uh68J<KWXj<elE{l){RH@8Kiilqo(1OvvHXYaeP`mWKvq_5JGQDMPiV)C2lUZJ82~Lwj}V$d|Sc~-)#>pU1$T@>28bDaRp{+BJQP^WN&@ZVb!@|RC1SFg9d#{c<F<D%iv0{To-XI<cD12T+CA!7CR3yn*PsKI#S!u$obECT^@rVSK^_w;s~G^?bak7+8?p_rtbp35z&$meV0Jw*xwvNT@JM?jOuh8C2e)X_<kmg0Bj|1vu26VQ+k2-DQ`0iQ7aQ_GG^-b<Cv;8C)SX6Y)kt;B|7DECUXuQj#|bxOaI$j$p1C~Mk6{kcUO#Ki|p$~l)Z|(x=mGI4aWOKe@+@n09_%g;E0Pr=K4*%Qr#7=xghOfF}AGDG{n4Q50B}|EbCm^O?Ryg1J<S|eW*9JJrH6%|H7nOJ=J9Pq;#T}5tz;B$?>{G25D6{4>iR@pR89c`Qn7yvy%Gd#GA^PiU<4O6L&{GXr^Y=Rj=e99ZS-?P|mxw7_)bC>F8;u3i&1*ban-(4YN#2lcCqcqGZ<)`fSi(r^pzZJVb1efD1q5ryol!YR*`k(P`-bf#9klb#3=OE^Cv`A`T|_a1=PJ%TkeIDo-sN7Hp4S^u{RsdBUXVFjTBI`BEOfhY|Oa45rzF_EeTRDV6}8W$f4xSnD!NpblTsQkaU?3zjX=>N!KpPo?E9r8)$Qa#;0j597)n@IR@+-Jr(j=bmYx7GnVFzpB+Y>{cm+VXm~vU3IEPWQkL*Qr=m}%<;~_JVlgssTy8l#SbsjmGHt=@ERjCB5DSKXu1@&Z5AeacEN)|)b3MR8<vh*J?G6$p(NKbP9AVVx`jPgui{X5@{xi$2V$G2G9-fps|`f?ds%pX5f$CTjX06Ee01IH72|@s;J%=&^Ey~APPcJgI>r@wkHxhx&TLNN8sFcDYb3+@1Xt=ExW<HltM3s(DzYprF<Y-p<T9m7Tr<I)2ITL!=U4y9^C<@EZcqJw9+#<r!oBRS9gp-&eyyG@WhOX<RdcFaQ{4aHgi@slC>ayLQ_;Ygc-SpjKl?3(X{dj|qh>)42um_Z!E*A9xNmf+HxnDMR|r9WOi9^n3TYy}v<K<^(-Z!<=>!rX#aM>h^$%2ei=IDLE^gtygB5nlssWz*l%TlM7nq`eU*0HwxWc}xDsDK<gsp!SL}T7{Tri3kG4)9{CPD2E0Z{gLb_+50+1?|E%J+?h#d{whWj`<G0$F5gjsz*i)Nc*Hz0?ZnIrMW5!<Jy@E14QU?H@oPFu>P8)q_rZ93$`s1dEINEbO?C!$xd=HIQ&pCQ^_O?WX-~5ngqzt+s}3^53vWkp6^5b%BiBTE1oyI(nQ)_K>k>;%!Y_K;#KTqgfd5{;TVE7D^XKdmQFa{0=dF<Op2NJhbgZW`wlOogrRpDs?se_#*<31bw%o7BPTrLEBRomQImDuPzEC(S}|8Xr`H(Qk?H}p4*hkBS(@P8v521b#pr4d^K%0D|G{qr#pP84L6{pc5*fn;abf$<7j$tDZFSxV}jWy=&l7$Va7CBBDVu;Y}|Y%E}g2Dp9IoBamaim!zjsN+IKtviE$2!K6jAcb0YKP6*b|;_fK2}<tqj|9)4@`3xMG{4{sPAn9<3h?5>NvCzjifJ4=s8ikTRJS#${O%r{Q}#-Xpmmc6`^HIvbnBjRohGD;#D5@W1<f*cASCKHYKkj3~4n(JUDEOTu$E^bjZM~LHfx`2d2B|C77iaE^1##NDT6yCiVg$KI3Jj4_PNxMe50K8lO!E0cG&*qDePO3u*S4YLCvh?luhQ~EP<}l;26Kg2jnajP3a<8vSZ6E5bQ$w;?RL~!ZvcP_NJc^&GR=0<NHjNQx6<I_)^FYEGqQ#+l(JhxG5V6b9kO+vFT!X-GMtT$`NIFJ+p_T8;NChH)km?T~9qVZ1f`U{DmEX5FScoBhwk#N{2mWH*tZ7wcr#s}>ii_d9#B#I>ghY8NbR<t&JNCc=Az<_y@rw<=R0oBg7xhkb$)3rXt$+RwR9#~{LF36g6Kv$qMSE8W27ljU2UpU=Hwh5^G%aJ!#CE~U>BQE^xO)3Y9A;2(+UCSz3`+?C_pm^OR>wnV^FNk&)pUu<il@L|7njP?QtH;_&lyURwClpqfMLo7!rcLi!672nf{pk4*Oc9UWGG=ij8~59HDqrHSu^<alhef{yrX}}IlJ*woJjb6n`lpWS@}j}r9y7h$Un6hTIgesc=c|+{7$<q7c{5gEAPsx7?@HJQ71d<TDV9+me=}#yt!WLQ0#Mxvny68E^0=+P@DpyK8EryJe1!Vb2@fN*}Q|UYemxFWzn;TA9q_MwmWPd7(mWk&G(UDaPNV|QNLrAqp~QYi=|5juq|~Jm0d_NHWqnkQ|7J93xvF?umD?Fmi#~i)MP4Y{)37}@IFCRZ@Yci#8(e|*o}vWSrD-sE&u42$8rrPUVw!zMGW+z0_z<*M-(qh=T0@GjWXRKVQo^;%lr^;NB7A!+?$Ig!Q_KeaZiS}xh)Iw%=$6+;98c&K;%vfwWqs^%lplVv;8o0{l|WH(@?NAor`ADcWk~0F|q?T-hxCebSoTWyVHv^<9BZthOHFEwHH_=a<;0i%XI~NjiLaY`C-!#9QkB^qKABscC`U)0RrzC7a%vcj87|D+BJds0ATpHBpeFkqpyc!?1k*aYI|1qLN4Z;l(OO34Dp(!?@`c3rdYGIOS#^Ppm)lk(WM~|-Wst+i{g9gouLWld8$S1<q(Yfpq_&L+QK)1K|?|}hlk($yNatRpq3fIaKBXRk669RnR{7iE+txbkaMmoq-bbq!M-u_0Xtkzu5&7MaTIZT5MUnm81Myxv|P|xnjlJ+2i5^2{%w<1*zsva;5?ukcuYZmPhj1ncJ^=gz4#=^-kZ*+8we1PzocWMv)y#Fk~7Q!7@`^lU}zhVD~&nSr!{yK`Xgrx{>!L_nvxKnkA&L*G4N_^qweJYVZ1>8hUPWEc+W9zJz9yv(847hL#F%O540Z~-NcQOrfSTwIBkLt1bY|70Ll#B*4}MInpQIVvJu2Bx5avy+_^k5wtnf!s~FcM+OiC+6UuLno_7z?sZAO+^(%=wkBn4e5AnHpi8@DVTrM}lPaH6@5V$oX+T-}KxAJeN)ytfO6g<O;*f){1K_57%B45781i`TzQbid28p}rbW9|g7X99^##7A)ZiNu~f<^b~5-j+oEjgo&|KL{pK`6`)2>6b|qv0?y+)>?yc)nr8Ln97LNTjQ8S%%}8kNHO8}#Js=;+;sS0Fin5UeQrobaLy$9HF7JM=IPr=>fhLDz=xSStF!^rjEQV{FxM-<B|84Th{(2jV6tE=G+&x*cMP-a^wp!o@8lV+jocJqA=KoSQS9t;@jY%Co14Q3$`KggFJV>cS_d|4rTj}oTaFDk(LJ?#X}l(86v3B7OGm6za%bbg=Q)3C(r&2+8;ig4&GA4R9pTN)h*>J#q-m5hA}-VhLq|iiR!fi%=s5uzC?ncNj+e<uJRQY@o>lPuzH1(CpGm~&r_Czms;!H~_p?vkgj0Dko4q4ilV=}t2eplgomd%==1M?URuUS7rX51bGIZ;k5YndUD(XYiylK}tU?Kje{<i%+@l30%0!mP+*$Du1RqdWOcV8TdGpE8FBm{0;%p;>F4rrXq7X+YCEzSP7Ekfboa(&Z_*2KVb_o9s~nd7T2k9X1?{0N=)X;&27LzeCMtWnn#)9>4YhYR!b6{FCbVAHawwDcf&T#R^}MNJsQ{1mHq8r9}V9HB~&qoN4{3nVITH>F}FQ|$Th#p<ad44Ry}g8U(PQ$aT=O|XPwAiHqeyGV_6<NpxSS&AIQW8oV9F}hLAdGso!*YyLd1O5$aBQ9k<j@oF@4YH~D<J<L|NkDGeE{RR?=q5*DBN3p@df!5~tQ(X=-w<zOQu%eQF+H$qBx{a#H;a9Mn5=@7FeOljR)3@nkwaV%SGv;IR+<H`wjb}AT(ar<u358%SOxJ_4H8<FNgbE*1l0;wgdWL-m{6Q?qcXe+55f`0Rq)D*HoodCl&>hryovUNle-(g%66Pb12+e;SmUWdXk7sCT(kBRYT5UiB~(Qr<>De_c)8DnQlD-}W25hLG*E?sKXU{XJ5n{IK8TT)My8bVJ+=y~IfvxBq{6B!k->ZnQ2+Xd6N9mxuz%F6Tx-e;ks`5Aq7xT9<rYN2)roB=2CE1+|AO@fhUhBINxb^o(4g(X*GXw7gfDUKfSW`-xm}sz7|v|D42?$Y5(!+c9X{@S)G=C*2%d#3OSmzl+$k>i?|I`!R}L5t9=Gd@-TPrYOypNNcM;2u5^yjm67;w0K)IE*N`q0MJS-pPv=1|?vkO$691}_Ufrn`YE(XnbgRLAXZx;g^gdOF8(!hgP`$ACCPtF5AQz#!Q8M4zvuKc+<jZ!sC3f&MlAG{$3k+bLszXd3+_wKIGWz$?AB02V77vo(-MGyiWGTtXhkTE^7ubqLixORjaW3<GnKf6>wy1oh&N~&xFB^jRNmGH}ohho#w<jw-me9}s>ct34k15w(lG`AQj@S^nZqY;UT12W<f9_99J<qFw+LFIgDChK%FWuSm>#ri<&V(?m24D5O+ZzFR5GkzK(mHEQn>z!e`R9X9CBN~(lMXuD020Z+-l%g};lC(*(d<w+|TcuYbAaY0=WO%myzljW;xoj>nu#UCTa<<Gg`7FCLqC!Q2-3H6DF)g!fn(2s|`%bD1FosBnD60c>CT{p8wH}lHorb@1X&lvQixYg|AfRCxmb@x~14qrv2#FnR20ByfdT{QVdh7HOg_sXQ1N+2ThWq%HwTeQKBmrQs_VDM0VhmKnl><I6)|naCNFoj9JQRqfU!Y;qb^@Kt$Bny#cITFuOy-&9d1E%=+M1|zid*>RZX-}18r>VGMppiN#H#RHVjwdSMSzWDGsz(4>Fd;ClFu(f4OaPjchR-ig%-;n4YH~s3}at3%m@BKnG(&qV!rLB#y?+hq0lC;7moKyV^=fd%_haSy+5GPJ)#iP&__xuVgCcB#r1o`RO_tobaJ)s1zjlEw=1Gi4(A*&%0b=9vIe$e(3AoY<Y*H5Q`B@m1Evs6<|=jGO)l(?WnKs^?0mmzvler5=k3M#j|}4U5&~gcOqQ0`64sDrrZt4n13rtEgcIQ7utW&Oy*J#Y^%!w<=?&e-k_smhs1390eq&dEpXq8~ig?W$YTt-ypa`th-ZkgAVy$XLZHWB&>)TCSppWg6DERg(zr{V97ufcz^1W-MN)y<dedY`coX-QtNQIY>i*lqc1p>qaz|$TSM7ZURD+g-)+;qS2a>a1u$aZPQ`Sw+JB==V~k#b{^<kG5{C?*xJxxfvguEtaW;Z~osSGn7IqmXo64~_7A(laWIwCM9=yERY(6#PDtk1c(GkwQ_&r+?6#-G2bG3ySPH>EenkOVLoh+(5IvLx}w|r7Rgc2v{Yoy@@KJNT<2Dy=V*h-+O0O+h`SBFGJl*mM$`uK|{eWN?g6|$KmA$v#KQA>vsGzj+s=M92X4|UYEy|&I@*j8l~B2f{hAyFcBCf{Q_a09h)CGT$KwJ74m<!uo5V;>R{hE!(oEl0jNnJ3$`#v<iXgBR@T69a!@s*!)IE4o;fS<`7ZAi(jH(Ir^G?1Aeo5pYdMh<IX1CTP3~fEnI<D^Sis>zOs>2pY*z&bgC1y|X3t2z)ZtXkP}o`u$>g%bM$kS%iA5oxRz6aXkm(yor(-uLX6VQw-No&a0t_IFh<S4ktVb0xI5$d%j$7wwP6H#NwjX&Kxp~zyM(QEtAET+fU;%y7j9d&}Yn$|)vH#}Yq?xz}B-~tNFgZl;XKqoH3Mq=4<CCFxP`U>{9#!W>X)N)e(tW7`YCQAH2!l)cpUs!KHEk&j{hFsxT=CG?qT&*h9$A&m^ou(j-OW=(8@lz^^GHo@1(<r-Z=H|siD<ke+DRAKe$b;C=K}Bk8@MH9X3{(Bj%m&_AOkt$_09BGTESHSv2-Otx_ztediypsz=D-o{B}2cO0&AzDrVx1z^Mvp@k~b?LLvoG`kk+{04(H=&kLCV34cYuCrWJN3`F{^=A8sb>-RRV9kJ)mjn|Tp<T!5@g?r|%;a1{9k5{=OQ9&_{90DLy&f2F7At+Z~pYLVd250?u;6U~N+`g1f7C(70HcS76-(P%cd+I$)0PRj|b9L5U>s{7v+PW&%#cv@OVqkx}<0PmTOp%JyRofa=^B*G$LE5647=-);2wgzQV5h89E7sG7aJnX^TsFZm4f&-VjC46ddy>2d*bE!oxjvA#6+Hd;(bUU*TN|0zjmt=e?2~l696qkc+P@iCqUY8r>8M0#(i3Y7qkZYr*eI{xu90yl1vAv-v*=V%o)RFBTgu3Sm_}2QzOyYU2F51DAe15b#}nwV9vcGQc}HW#LSrvl0p=Bf3NE*5C>QpR0t$VI16Ngy4LiD2>Ft)Faqhi@bnDgMFl-eh9ZnsRQw--DQlz4DKFD8wO}*1URfu7f`O(YC$$KSeqzOo+M0Y}4yr!CD_~+Vc`^=JqAClim+Jdd^TUuWlt1e0Os4X;^2xG`gXoCQzz|^2ngFy-Ry5jjuS*zL<n5jMi%-z&5%AMkRXwh?%=p~&)VfnZSbMO4RKr&5_>DvjuzJZG!1ftNDmyx7?9lH5Ruy-E{IH}bYKU(<tP5MT|aZh!5vevbk=C~p}k2i_c1-olcHNDDlY!busJQ6cnAAN!=C5FpZzHe$nDVi*E2}H>b9Ds;G&W1WRpRvC3Yf>)@y;QQ7U|R-rdI_F3G2r7!EP1JZsAG>Gsh(T{tcn>Y|FuA0oDR_!N1*Pnc08L_=uu`tUSE0^cm@ii5&yNNQi8@VXiG$ENXaj6{hXYIjT>a%f*!G11EMGSb9484V&A|LkQH}qw|e^ESizh+tzuuYUN{G9NG6-8>XAz^;>-y$5g4GKz!)I6vW7kOUePjZ%|#*;(zZ0l(3{}mtn6rW;HEB>fV8X`t}0T4&8LW>AOb@jk*kLdxPGQyRGZPd8uni4)_86j@C#zm0D1V?gN229qRLZHd(tLdM$5~sROrxpeM=y(T&?{?hyr+deCuO8{poUOPBM)!i0=K&0z`dmFY3hjL5UdzB2FHukKI#EBs=w1QuZ+#5ux=PWHZT-i8vZcMH|}^A~+^>Hr^i}s>#W0GRG{Gn80rN;y7ih&~wdi>V~5yEiG(n2@>c2n1Mz5CiPeQ+g`5eZT=#JQ#ljfNE_DvY~EE<0{*Jwpe8IQ-(YoFs9%q_ku6r!tcBQA)-fj{VX(YXW!D9vKn0JTvU83?nLRyUK*@U>fvThD32m6OZ_=;?;$eB4U^mgcS};JDO!`oM{T2qdlCDgJww$}msZf~|D5w7X_kty@DN?%xZ^sK7PCO6Z$<}XdA=7p`#phnxbCPwODc4j}D;U%yuskEY&q4t2kxgmb1%Ov_NUo<N$F-nWOk<@7?Eb6L-4hP3C<UH38&L1Cd2LIZqQ=z4zU`=Qgb|FZ@Nu%SngneSyV4bM7pVk(*FmVI+5TVfKBBGaB*~HH(FXug;@Cx2DB}_F6hyxT=p4}{5D{KV#bN`&je@|imfswwT0H{YYS2ijBr&e&?+={7;zndUm{*6K4elr;8(;%Ld;m0zcWRp-RXy!%&4wHn5K+J+8qDCfQ_`a-6+$&@M}X(%ihDVFC1lvhH^{-vhW?5JQc=y}8*Tv|&<0dyPc^G$p>?0<Xsy~VBR>q|9ps*GPHrJ;kV7#+S@@YHX%bS|R1ZO|o*$<UN-U>vWPIt>V=R}%)3VkJv(=^?<BFvv>un}rYV#q6qah4#qZ?qae*@G+7Zm~-+U&E9wT{a|%;$pW*Z(RC>59X>3QjsCr8y=vtbn9(xAkm!f6QJ9&6+MQVCr<S=KiYFCcgx6yPh#ao(>jx5Kku#O`*GxZUiv4IUForPdYTl$Ul~g5E-fU?CWs~r;|rs83R=64q&yNZ=)B29X15!={<r3TFuI|SKi?T3e8S1^pdn!?GaVR+e(BIRZop=kd_F)phMl_U$^fQS=`<<34m69%6718^08kTFibUoxu3Um+0z0WPy^mg1!nxQDYw-}qTdP!>ODU{k-{q4Vxy}I!7{@#oEa0hKS{j+S|TiWpK<MiT5ZLdQe!2QTHUG+{;3?{e&J8i=zuz`yL6_KfDvrje|-Z1fj~gcsbm<wZDkmKtxD^J4#m4Gv=><6$(!}`Ed!UaV{JAwzWMzhCZir@dq23YMc{3D>LiEyc+ZEemw<DimRK(2gG>dK!QGH4-V2oFB$>xhIWifUdW4RUN%>5T;<vIz@I9Fb1J7yf(h99LaapY~Di1laQp4l|4{0(rK>7&ZY!bF!oLkHm3iR7;uq&YTgGK_nqs|AU<1VwvA83OQ5hQPd>&{Ho8A8G_Zn9d`!Z5E$Wb3^>`{gq|#P6E+q1-YJG#MO<0Vd5PA{SXPt>tO>wooL1VJw8wwtA49lZKyBD>-#PN9<fg>Gpr>g@+02mv%5kajB|h<U3>l1rJVAV`>5~$x0QPLK!3s_;x_br6qDiHiaL$<w3}ex$^~pEIvYTA5((ALqV7>!qrFW=W0Z)Ye@J<&nkLD0x0S>0WdN)F65jqtWfYLKRum+n%wN=^FOToR{UsuJ(QOBtUO6D+&?J4Hx2C`x7$?V*y0w7H6=e0C#d|<8L3hKbxahH2RZdU9GJxj8SB&<r?HZ+2u;5dhXT9C1jTvmEJ?_y&_5gqG#i_~T(*UGzcvx;R$;$idx&=sFUwhA`dxI;`gmMz+8cpd^1EL$7o6be%7CgmKO045IK5{tcCGP&OhA6R7q4ur^K|guOQwwqaKQv2%NU}S6{r^I=`B9$joXF9(-xxxuTp8f*W@OL^UYQC1qNQiO9QZEiw_IuDLo@o7$C?xC~E6lwYuS;kuD8JYucdoNHRe>pU6eC7>o+10jB7yoj#w@dwn9~ER*x7TdckdZ-L>s3{i62XC0UE3K6v{u9|v$Ti1XblW`jv-USfc)!^7~42CC(|D7k^IXBu~bu~z^py7BAsD$%EzD<MK21FqTCE5gAN&Q6{hKwvdD_~#G)|UiOJoq5=q9DnqfC<;6;Dy!uz%C~ufy^2$JFF>QE6uI;;bvHUWt6lKDb$PTG!M^Vu3vjYn`4U*kv}vUzR@vvnaNAeg=BWG1&!c_bA{H_L=lU;5fR0adD711coB9PtlN+s?@$Umz3S`)XJ!(PXDpww@gV+lUn$m~LB)0`i34fi4r*5sSErTk1dIbCGG<6G29CZP)!jO(%eKRG8EZ0AKSg>5c`{57vdzpV^CH3kWL=^?-wfReZr$|hM_+%%4xDg|89|+n@#@@>s?T|Ro-qtKsEiniPd?zE`~MC+1?x19-wHYFTDM(A<9AB<km@TpJzejVmO9SZpTniJgss_FCA&eH<pNyuXo#Le*D%&8JK<L~8di2YGEqekv;y73A8NS_nK>WpOhY{YrQ=0r3ymbY*?7i`&w#64MF0cASBIfw=)E*GsU)3~@@H>=AaU734xC>X^V;*LBVcNTFu=xx$jJbhSP;dS6v>lVN+Y1MB+2Y%F22<iWG`MD^kaM8>B-c%iYWoNV2$7tAW+7b8aaNGEGYIS^bSIoxfcEi{a{`9{>>iJOd$DCW3D<%BheatU2`!eF4pX%gjY5xQSyP#&CnzP?d9KlJSe~sa)7V40LOh7#`lqCGv39DwDVz{b97=*H>O?SOiDa_1_aW!GduB7$N{inZ={6%LlPkc;0V}GQjmSSx8*Q3tNJxCyWXqrzC-c(VwT}VGVp3&R-Vuc^<kpUy4@6lA+L-@|M%V!AyCi)M;qy@>sy&$!&@JneR>vhCOdh<snz>9^`TM~UOiK>FP<YRtXY^c%vKnOkG+u1yRsthQ@z~`Ms*bCwvby=SgUDw14SuqwEF&;xl@Rs<oU*N-YnIY?~zRPn-KNnYM~upO$AvG6dbMS!Tol#3GyV4(^^&MyF=ThJFsD|6A)Phiw_uS-g;QT%9m&$@GJ=wRg6W;xvGGH@^m2`TfhaoS5SoX{3NbYG=>C+>AF0oMYnb_p~}@ZmP+P+(ZaJS)5g?-17Xzp4aTU@ly8zo-P$q%xw5}<RSe~;0CS3as)SE{0NpBlQ0^gC)3k38j~4So@tCU8-Xr!^inX#tLEkj93p_Cmx|%HzY}aHYG*SqH$Jj)BcyPDViq1Ne;%P3YC^fzI8`?|Pn4uQdxk}}OA>xo`IF!ilxs`Q(c=mQ~Wm2g}#u=?pptBlF3m|tZA*EBxMRzM<pC$w@+J-dQ$yQ6z4QNiwA{r56uaOv&;F>myOGcWHz(5rg4zfRh?n{WJWCBOJ{CO9Ls}al3oC^r1$V8e(dCDtA%pl(P>V@mO(HAFNSVV_cSZSe4&F@Yb3pBY~6$lIGo&ZyWeaqUSK6F?hRB5~}IVbmJ<epu1y}O+u_(|VzY4EQ;G6gNQ+LNMX`l?IC$vmeQ{1h>b=4wnNR7Gtt*ylTp*=bML2dng{+O@>Sr#jo5rb;u%2~;5ZRg9&}wc+lC3rp(~!$Y@Xa7vT4o?%W()ZEj`RVb5I4pBz>$*AdOwD2zrXTk5l+GmJ|Co~l5-XWvz=8MS5NqR-nE4n!P(RK6K=<*Bn{OkKzV&Qd7RLXrbGWn2kM%2<3D#?CBgyE4$%j_vv!K*Y-_F?YB+=LBNU~bIcBd%a#MSV#MN$SkWAr_!(On)=J+s<cojO@ot8c-D1?rbjnp&D#k>e@QMX#V&iHU~}r#63V2q`{o(m$L$X|2OTKW4FZ(8}vzlo#((8pjDkA8Kr23nb;f}-!(&4ea5$ju`$keY^9m4DpyOCbkrVgg2Ve@MS`WzgDWBHLN>T;QO?jLWe}13DEn}>yXK0onj$=37jNP(9bqJDor6RR0Hz&y3<kvd4vCl5cO1nO&?k+AAVRBphZQl%pD{BJy{sLd{nOv~m5(5o!3G3jV@^cDOQj9iB-(TQmiQcC7-kf`?MzoqmqM_sYJ?m~k`G!3IWLC@LN#OWztm%=Z=6syESq(-{pv^7uGg#TE%oc!V$Rzy)dw2PA3M$DuHwMLuq>dZ0_PbzS&L=>nW_Wn(TIrO0u80xImtwWurzYs6fM->Bu#dAK;K75y>T+QBHcdN3}Zr)<;Z$l#1{G-gMJx*Fm6=DeL<P>A6q>zpmzbhM&Kt_(wRo6iA+SmOLVnqDo`3rIWVGJw(uUAa=cJqcFy(XRk4DYeSbSRBW^~~;NHL4ZOUnh+rTDSjOTwIsG2AU4NvK$M>}nqV_EJb%NRU(kDv@s%+$9u*J);^qAqg<{>#(N(0XuW(~8-RJt{;C9jT<KQ=m!6<;b7g$bBo)HL^dsGK)}+oWf_2*!~61S*|FRrWI1iAx3>8`JZ7+5gpI6M6tBLvRZ)zfFURd(Ud-x?FL#GAYhDa(?O>nBLy}~&ar}T9wxIgRmBaA`!wNVf5^QcJM2q`a)?^8r=n?2++_E;0;`~iWDG{K6FJ-ZihQkQhnHLGpY@8ShZ`q~{Ef)l6EUQw$ND@f!&VtJ6d<`YUA8`uS51#IF`;kDQBSe9I@S3Kz!vlf3B!)H9MwqX)f1<$pWcy;=+%I1T%ku4P#EQxixuD%#COf@AU7i?UCXfRdW{HuE;my4Rg%3|dP6N<O{&~aTM0nIn+08;4t9ifwvv%^3zH|diSQona6RcNPRU&w0|`k)q4e-e#6iSW@g~+FSAQ*ccT;HP*3R7(QsB7y=5kjuN?mN(>R@k>jrOJ*?WD-*ljN%RRoUpmj^(G4??ScXA&so*<8o6@ViNG?>Go?{hf(_&eT!tkXM!Y*osSIBORxatz&0C9l*S`L2hpuSI)nJa^!3F(r5Y?tDla7<p*sG^hr}fn_(co~3D-c#P2qQdgrv3734*h_ti#McvWbC>xoi0&VI30QRe%L(iQKS3OQP3U>ls#o{6~J0k{kv*UM4T_o&@lO*>$AT3V0ypLS5mZWCDP)Yh(lilsa%Xl`zpwwSp+$#T~ebV&#$5t~};dOJ5HtjWADgakR_<e)6gt0q|O?!S5d^q+(l)1y`AUyA6#&7H7KY#Kotp(VvT80w#<2n3BL0p4L3~|3#k=>@_ksRB?5+gB(2r&|PyPR&W;=pJN5FP~S279bSU}i{*Pf?+c{^@mw9uXE?q<_WnM8070B7kckXm))kQgx`#W-oM+h}xWZ3qdeJsUU5F^c_69bIPWQ>&wcrUkTmvGd-f1|CPAv+Q7)Tm{3{hZnpi&<DMI`G$`9-s!Vj+IaAlw)~eNQ*g`#=H(^<|hUN)?Qn$y56$q<Qy8Y|%fkyVT5k!RW%X^0g(dfnZlb8qcIjw@1l1UloF3bDtjD+t5m70W^aF+DS+bIRKHW101wfEM<RHY<#dMFy~%?*lw%>3LUDb-p8&#gGN!nda&;zg_Tmulv1SR^DFwTLRA$MDniu&)&SZ7)Mam_A*6i$%b=*d)KEz!YbMpqmhMlZLkcBbAgVxTO(#Qx<5OT;0<keD0u>Meu)nGVU;?!40fy$WI6Rfp0ARLm)1!3OYN_FC48!^{48xvMjt!agOh`ybE&{34mMW<y5Dv(y@^p;<EM;8k?C_tn<!UG`oC*r#vNfA(e3*=sk298wENiXus>y>B?|D+5>+*;XdP-V+cN*ow`6_9vB`5RB%rn`gFDfzj7zpdw#IOriv5OF?xpoA4vvb+y9n+tY7)_R;t}RnnBTkt>0;OkIYCn0LOd1n(k1joxPxtxRVeHtaHvRmFq9{Mf({togDV9tcd6JduL&TF>t!e_!X~S}FcTXGYY-~sb`nZhIqp!9tI*Efp=zqO>clR<g3O)+Xm6kIsFx#p<vY$4xok+?^8-cjP!3cz1Q24i9$OSZ#X{Hnh%bT(l6d!U^xSG|^=AYins|wnD4XBVEWD5--D3ll~6XJJ<8C4}DJYL`x8+w9(JHkYWC?lOvYGT|8A40H{uUW#i6=Vw7EH6<14Kx#DJh2x%e9y-vEcC+;%GXW{VvQ`<S9EuAros_xb0%F03AwO~WE8;~QC*pJ*U39Mu~;IY)Qz(d`fyOSTI;q_W^Jvt_FgplXGhr2!LT^`E-35hf=C!;zoW4IfXGS6F^ZsBB2`0hV55lhMldimG%g&^!)aBsypInN$-l<9`fy}y9`bK%BAg9hZfc~ZR+BHvKoDEHe7e8X(=V4!$&;N)oUXd4E)&ApFV0Hx?$Yo{e-{}O%Z15B{(RcT#~a#e$aM|5@C6i!Fk00LiIic9LY|KSkOEQz&W25<(u7Y-AD9f=tz;g?q@bj9po~yDs846(ZB9-c*$1p|6ToE#yiM0oh_tkJ5@d)NY&aBjAmj?#aAId;RYf>wq0e%r(rMdjZE7!6Dzh94Rjb>&jbO5DEuZa_WpS1F2KYj5hheT-;M_?`$;n<JoTbBCI?<Mj#jU1Q%c>q3MrW2CSvs#~t|qg`b-M1qv0*>Ii#S_HeDCOuSKIq{+<!TJwQV8ZlQ)0tRZV8uPZws*-rXh*H=LAPOm`CJxUynu`N3N?2POw)e=S+{eQS{?tW>%;O#%oA0JA^<6c~~SCBk?#6p4~BO!Iy0qZJ+)eLnpB)@s$nIs0~>u{z@p-RNd}C1qW!J93U9uE1aoa9W_p&6)j)MdRf<fOYWv6{<!M!Te=BnH-OJi6(uhC_LxgFa*Xq27<z5WP^`O(*rSPl%Ra*$bGhICE)_fnuC!nS?t#CrTSfbe3I*&76bX1D7!|qrIHDMC@B#g-0e~^;a{l(6cp#{s+*7j20jh5@^wCjpe#|m3~KE7hj-DOmT+iS1$R|oLA78A3_%Y1cS}u$Bl4-+`<u-V?njP?KBiz)OJ2yUc{b@h+Mhah*6Bz>9y=?*6}zn!5b1W;<RV}ln@L5SUtLOK|E8bxyt9~f9!O(8;Tm%}JV0iu(!)EvA;i_zLCBz>AnrLi_Wnj{5nL3;5dHM<3;RTw(7q`zZ_TJxq|6m~A|CJhI*CgI#%WyGiHIOxkMZr~A1$AtsCH%HY3`@ntAsZ=I#a2^2wW|url42980<)^n8U2%yMJWa;1>T(b>*h)YE1&@%_olL341k>6ed+ya^ikLebhl4d-(-i5UxnVgYLd#%zbhW5xXqNh0&8tJXpp_IunvopclaZc`I8;dafk7o87TFCC~xck9Dv54W(eoN6dR?<RcgzaP(0Y<Aou?+5pHC3J-thlCZ+qQA=OK2TcZs{xQrJ76Dg_2S2j^tP?$vcw2luxbfA;bqn2q)lwyFGyk2F<$K2m3z~0pwlV6#@(bvl(Kb&SaQ(Etm9l3x&V_<n6=y=x*}j_0Uz2&H5S+2dGkkP0&HdPgMtl}(oPIa?;iYV9&1}ni=~oNQ-^nS@0PmKglyY$6|MOCajE6??l4iqRnNbVA>!}L$4z&`>Q*3>YEmR=oBzDFGIix*sly=6vjekWsfJ=OtruPvDwfV_?{Vk4e`@oM@Ee=cS767@~HKnx3V+wxhgLm?00GP~S1HDXE?eb?nn2vf*vQxVCB<ob*#D;P_Ho82`HGcQg;tS%0@dO6|6LNhUV{aM4B#>Oc_+VapLt6n#u0+f=yVfR?B_}On{fJ16F;uLQJRVrcS=(cLV8KNmMGH{O6%1s*dT*e-bo7z6Ht+(xvrlf*(`b)POz2c3B{=e^lt`EcuKZ^HP6JRl)XCHH`R4rOy;6=E3l+I3gzenr<Rs!y)1xcCa)QGTd(>Qe6mxcdl&5L1)df*ELp)>is}yh|$lA4Ep@It=0K8hmBn~oZf`yYh>=~n%5EEyTZJ<;MVy^5dKRVtE$c{O{m`uc^yF?tK$~9kERIs8k^h%3HA73>{;Iad|RxlVIrot(Nj9T<J@vWY%gfw)Bb^9ppTOsHJ-^j3x$7LH(&95V|*UaS}+&Gi~XnU2daHSQciKf$P%8*ssKWSaWhap^BDOAwc5fGq+{<np$wBlq?(y+ja6wy990^p+7!m?VvE$N#?d!Ch0Gs=K&e$_e%xEs5WO99B_E&pc5b)npYd%|5Xl|P(5rD01sT?z!6T`4E@^LyDK875IaggBb82oJcNBo$(2_SzYIgwa*ix-HA-opo!MZkStZJ4iMpH?FjP!t7g>1kWIQtE6%}0xefG(841%1m{f12WK%upGb670Q2AXY*l2foP{9j0{1%+Bru=76gx8^x_I}*!E@FH0%W~dqxyVIPe=cK@$o#V=*M$wv?GSPOUR`tHUhMI)*N1C_|F~X`hw;O7KZ+TVv434J_PBR*(<BOo&kK^cM>~{d6*qwsHnh}=sj+a;6RqbsPrUGX9Pqi5MN9OUlD6UPfz^ls8fs#t!cqrVREThNLXfJPvjJZ7%-Rm^Wo3o8M170iVXK9V>lp!w=#V8a%K#MF>%rJ684mOyj*J^%uue%sZ-j&QjDL{ZYGIBG%^W3C?vEAJy7`3nH8E^mn?yqd|o9-x*tQ1u0s+s-2bz?7*ZWVOVRc0EDp}ppzA^&7eAnraQa86J{NbE1mngngD=QE{WJiw#F>v91**+5w~K#%SVfBMcudIem{ejM0F^MTACmKcVwd_5D;9lHu7>rpqGOiJf09RunJpcfo(G=G3R@X?jJ^OCN!Xq4KtdTnhAEz=du6K0&^X;EPu1#KBxM9Hq-KE3&59>^MHFRjEYH%Ps7&!7@DJ0T2lu>CvB_*6r#^u(hKoJJLoo7lVdLP<fDXe)W>pI2AQd!YUT~=Mn2kA=#U29Y5W4gM%UpSO4b-oi#a;?kn0<q2)Nk;J<mf;fBFW=~WB~G8#_wCky?vFkv}n9;PNAls;II3fIhg0II+!`GNUZ8M(tO|ekE+oV!u32Utj&ctq8I$Zd?}g<bo5Upyb30I<46$x#sm^G((AOpH1)~k8Im+%v6RY}m7%~KLh1fQhQ3x1_J%U>k|;zH?f`!!AD0kTbQqi~wn?UE9hX1nF>=I<eN_F%4ph3H%GwLg3mi@NyiF_mPx6w{TnL~@tkVinfCcc>^@{4|{a9Gpr?4v+rLGRYw-Y?U!F`;T9)C*a3LD#{1oaU+=|>BtA_K}fEA@-3-6D+RDUIPu_M-e$?hsAjnLt4lqzu2%)I&g81Gpc6vzbf1fSa@e6jGX3DCH}WOzI(MXsP9_y=FX{i7fqDkU=(^1fGr`o5Z@iG?V{KAGLpSZ*HieOjN-8+|gZ7?7o*B9uu7JbvK^lkYWTBLR3-b-C9DWWcY0<FZ!+7_O+vmEu0g!&SidptshQ4g3_uoD#nUBA5@^i%vMyu*7+xqiEeiix*9L9pp}W!^ammlW@s(Xr!c_qMAQIj0OP}vDo)|?L{)b7D&xkeKw`V4&&Oqe1f5hPl86;b!eI^%)JL=vD}A}=IV+=3$wyA8jZXvx`P)@rD>Un=Fe$NV1ks54uH=3QqrZOktMOpmw-e<r0&=J&&RsP~QPQ*PZm&v52fkPo!502voQ3UJtgh=ANVNd+)zxSY8l#%ic>o8?Qbjr~S_o3@@*ee$HwsC$HWXAot3LKGaPw#rFGwh;r%^RJ%03K5nZ%eAsa6H;T<sHv7rV~dDO%FfL^Oi*=T1ZNCt|nd9(ICIG7`RGW?%;rkcgSEm6@6Y(skKm&h)Up9k6;L5GasPut*ApSME;-?a?giTS@tl1m}c33?<UNO3N0{WOn`rWRE3fPC|i^C8abmH?1#O>~CHYgutyYZbo5zs|p-tap@Lo9=q}$#2MWm`IJRPBYJK1y|5o7h(NQ2XDt)R<b&df8WWNF=V->%%ikGT=D9Ukph6cLimW2dCvxv^5O$F+Fru3qllaG<#)o>|yb|tN$T1S=IWQO0m9%<>k65*PTC6KfPvEUmR9C&Swaq4;-RVD;!`b3tX@~y<f!#uDoet3#23J^dUQXD<;&IaIrG|r@*vlKT&uJk+T*lq!bYOgNK@#I`!iEMP+J7p$=~rY1D}t)=T{|&8iz<Am!fmxKSAO1@<cW!5vS`*>V$>_9l>26XW?f^8OM&&~wt}t$jyCd-ERw14!sk1jumH>*jXJ#C0Hk{G$PWrOWAH3;=>_WRDkyYa0=B!;O<inPyYG2*&~l*y#H01-d@pS>Ek9ev^7IMbGA=o8<Znz9?L!7w)p#^7H#~NGlEt@{;~${uDJ8gyls}Q2c(2~6OJ9of&|RoAM2zk-gI5%6Z?$K;+lr&0QZ%6!b5kHR26P6|lLKd82LJu9Qp^=-G%Tb96%{d`kEqE(B=vQ|1Yw2!IoMj5Y%M%@claWJxPUnpGP(opIxpob=5VBN9GJN5@aZbklP{-|yZt6zf~7B}oy(!dS4(h?&F&cdHBb5-Pv2M>Toj`tmu;B4zss|k4HIay8QsDK<Rg)8kn6uW(=p6?;hqc&gD|O=KEk)EcR0K69uIiYHdY^Wkxil-#CwP=PdE7;-fN<9Ft{zHFvT%p1LzgUC?`t*pLOY-4*@hpw$3R=ifsZeu#D0V?N^!;%ZHnwC>=nj_76q9bL(T(95JQBP!A+L0tij2e+<M#x>a^@x~{8ZOO%JDsHBn9{dvpj#xjD@4<Mxo39R3X|G=7DRO1NT8kpOXnn&PQPc!ut^SN3lf;yldDVA%p9}dXLg+dn*U&zanboSZl=c5lmtQaWzX(&%5Oo01htt;imZCO(`Ohd!oMB4r6ZpI<N2aMAU=b1wmL~ZFu8r)05B8}&B6N44cx2=FQ%ao<=yaqhd;bRL?kaGf#ft01NF#s8wYbH+&2s#ENX*S3JS9-_&GEN2Jo}O@1Uls1-ax!}Nh&rQyrN_Yf?+koYPS!L0M#X}f{5_p>ptX-@QyCShkSGan`8enqD-4(lg7f}jQDTsHBak$r+Pv2$5ZgS262{x+^-3zQj|fLowruM*)k<O#1opp{nBoJJxAob&OL@n;A@FoT&M!YM82Z^tDWQ(fNc--3FMRgtTVA;;E>c4La!8jKE-7*371eW{%#R;@yQ-T*^RUg6vKqV-X<isKcxA~Vi*jp@N7kJkF0dNix8db@LKEfu7gL@@GVN5bO7lE9uvkow1v<wK8Yrdiqzl2L&(aOX7iQjYv<XC&-V3v^7A|OPw+JB_I$e$#Ks!NAEU;x%wU0Cg=*{v<aFp6VyTQSuh{}Uq1NEflwLs#0*Y$EBy@=%wB!xr-Bqm4}2g*)~Dw2mJ*-7?#-v_#xU1rFB>9K<oB~ObKS<ELRY(6Pv^(w?Q%wc?)ZRY$z^O*d1vfq}9O%{ON{~sYE1ae^1U}p70A7k&~R6~>C3AK#PV4rq;gq^WSG|k7|eL5qlOuTaJ3CPn7K#$0PjZBd1di$oVYb~ffA?3l`G=xPjF#RB*m-+r@!t{!^HK0&Lx57U+wheA3Cv8M@dgp|DxJM&l{L-Y&?|XY_Hx6fGV~$`^zijG+S68^Kw&`&7BFB=HoVR$08B0AzpKzE!#AxE8(?NaH)KM(11@43Is{x7FzHrZOD-kEg;6~q`y+1mlIk2i*q;_AFoqH+U*D`hv<3YAQd9Ck|lDj_P57(h=&qRoY62MmU_7=<<9^`U#B86Myx~iGebi`~&O&twXg_mNsx8L=(y}rX3$n$y>YoMprM-S*3z+=o{4UQqg(9ug)iV?LzGAJ@GV+?kE)2LpF9$nY>jzb9jQ(|-z#o_Ww*;Lh!8%yEkN%}7a-Z2sH-@o?msE12UjU|FP`;%u8vePuaz<BbIDwy7v7h9m2aES~ierzT10_o2nnF-FAv~Kxr&?Lu4I01{D0iv1Du$P9Zt%J14S>9IY2y0`UqJTHfB<kE}od>d}`kZpv8HYtf%m;6$Pm<8K&pL%%t$vw-yS@mtkL8eOq=?dpFaBm&d-x{F5;T)|TvX!ka{93=@pcwD+1S&SunJ>9m2Q@(wRs!1=J+7u^7ks>%>jif-@3D^J)aaiJgOMB4B6=PJNeCeb#F^yk89a<l?){u!<}Q|^{DF-35^jflJzy<XW-*NwJh-_dF0hd14&bU$Hlwp&^uv>l@!9(1T@(@!N+@?3j*p0@%<In9YSGK(rkQbXjZ-WqZ4kjz{ZBCRqB!d+;tA#gF(6<GOd(8NrUg|Qb09dC{%+H0|@U(h?>tCqJrTr2NwGwJ9$Lh`8-wY8F53Vxetd4_*o<OR8ik?YZVF+Bh)c*ynmFH4M1UQl8ub1&Xn&j)!Dz+?&u-h5}`em++TJ|3K=6@_JQ&V8#SaT$2d_~u_2U0qN3iwdjopZ;mep1lsKa@mNKAb7fUq+v?f7Kk!+*%LhJ{iB_)3%81e=v(*O#dQr%M2XkqEszo5)0)COZraRNku7k~~O-g@W*3E4H2cD^O4Je~S_kd9O`bjL#g9iW+D&Dr|zav6Sst@UAou5w*YyqE0hykI1}?R$^QK{>&L?j~KYKcfUebD1^g-<$%LdMuOD5?j-kvu2xPJ(e)oyE`9Niin4{Gn*z)-}{7S^ejfim)HQ$rDFZs7(TE|2%@Vl!N9nc%6WVw5l{KVyh-v*ekCNyjSIKLf}thU%4THWfvNb*DO4vKvX`PeQLhH>MQI?15V~JSF(SQ*@5d_Ew8Yk0;dtqirF4kxQ0XSjCQ6L}-e3)~7o1cylKzV6EA$LckWXae!RtCHy`*b|u-qwY&J7nS&QC(i{6)ud+C>J*kA>sjbHP)}MkY{=EHot}vn5SGCP%#qIzWaIonNlpQ_U$yIP)HmvaG_SKFJ6(3WRZ10f4p1=t9DqICxSJZCJrU(25xPd!<`U%*WoVQ`9Uo7zmKSIKW2%bToHfNUXX^l9;Um+BkP&^|C;`)TJ<mZcp8=NPjV;TVtIW1|wLn+xLnWLN}YAL9>G?yXyizLttruVGRa?W_Eil9A3t-Cr6;7@M+Ws|LSqy-N4G(Jj2pAbrHL=FiWDXou};;+5&Z>Y&r$WASir9qDm2*_0ZEl_X+HUDaUB+(Vh&}`ACa8A07sPr6(_QEMY2AM`!YN^Ss7T(n7*<ZVOiSOt<QAqCdvFeYp!0>{jjvj`5n(UsHYZoR~f*v;6Gb=7c&ZsQyf4LAg{Wv2_9E$#vasgCX@}cEdcNUc+U2H#AWsh9$LL$(S~QeO6mXx_v9%+|}xf4gJB&oD^(#(>*QcjP_oYY5d|}?%#YXBSS3#SlyO}D0=;=UVqs^Z*o}Q5mD%P+*D8KHx|%V_AEddil*|dnPNkY3w29vma>FlR+01gsk1S`GdW#oViXM}L&X`0s2K6F1eq^XqMS?cNzV{Ok11!3y8nY1*}O`;+s1^&pEJMD32qNsN=-VPGw+fxJ!_cG7xUtCw%wQRfc*>7nXg!!#~tq-Xv-QOB287%7|iHx<UvFN@j>Bax(AtQP<V2yt&{BtY^K-$jU4SB=eT7#*$QZ(^5AL`lr#8PcUa$8%-<`?;NfYvZMDB4<6W}h3dk_*FTmy<D?`x;d?qaQ6WkLum+IYHy}vgB6=e@yK~}>vrC|kw3MR8YoK1~hjfIp&zkNdF|79}mMjyZ81ejG4ku)7y@c<Y=GkC4TEdosInucs&WY4VVFr2Ekn4D8rjG(KiB-xz>ST}-e!S1nH3IMZ}{8JK}bs4^f#|I{Pb#Q!X;r?_;Gy8mGyT2k(R5xpm-BuEW2}qCK_7D89y5Lm)k;i|$UhqAfa_!{3ur%i7mCm<T@jKEQ+sJnMYowx(1e(+KNDj<W29Y}FX{cu;T(aM*(Rjx83mt8+mm~5s>?1J;b=Z9<wB6=cD-GQttvTLb-%e;$C5lX2+g}{a?ak_5-TiIbU&PqD);HG>wa<QlxpdfV#5VruQeQ-t0gmwm4jR4*sF~*x;*T38IID@AyW2j$-nQEeEC^PbKa&;wt0}d175p&d`54*{p_=j{*}I!LKTaDJ4E|d_9tJ7d-sNNY^~{6%Q9Kz+wxqodGjY?0w$s>T*`^FHnwlh-#k$@X1RUL5s9Y9`=Wcub3!fZc`ckVNt9UFhm}^15x-LReOl@rno<psl;aSC~9N1m$TUDYdE?8Qh|8zoGn5l_)ej>CIK}dN$DLC;%Ng)j-tf1#*HivT17)y|n3e%Q<c4BusG?BWTFR2E)0m&2;B5w>I0IC!ka=ru@st7XXI4l59(sg<Q{2V#cQPCH0rqi4OX_u?P{sa$A1h5SszD!>(tn=7-Bsm~y0D=)-ymZ}-1%r2rnyV0qXH3Cm$hOGYux=jn3<GnX@Hc}HGU;xK0t;;0ZHxE*7`Rxc2u6g<dqlGEFXnuNWEM>}B9dO_dPrFu^*7?j6l#)ZM<6cF*t>5O(y{ok-dX3|LRL_X_rM-G_Jws^E5eAH7#gfV^Ys|)AbCM9nDzs1jlz`(yIrbueD@E{%CPu2z<{{TKJ?YHHLS1(*M_hepBe4(c>MQMq<G%&S&zV-Ig3<N!LB~xO>MGC#{8afh=63F-J%?COX*HT|6B{3@D8#KGmIO%4CQ9PW)ez5xxmy6-CNT~^RB2ajUa`0Z7(C}!<Im|SvLo7Gx@Gae6(!azFgi+?h5)2!yI144=1=7Q5s&{FdVOnjWtQ&$HDuhng=5=WUPTNnx##bYBt7*Ej=&I?3fGR2Q1l_Ca1ob)Sgx8?x@tM{Ed)us0&J@lrFZ0;jnB(&!W^07)6|<)Zv7A@wDdc;KOU`p0*PcLg4=D-GPqa){c10CEhaTP~SI+$a%v`jehHdNtelOug#Iiy|xgoEaQbehzJ`l!YA;oT-9FKfpN1^U<~4S4eDT6@;4zKVvN7T=Qd5FUg0{M#IVEWDP=RP7FW1tW6dqbwrHmnc<I%^4iVJsz}GR#IkJ%}o0?l#606Sb;)n%J-V*3Fs_}Lcm!kq=Ip@;<9c~U)Bq-f#x}xZDX#R|zpxL)a{u4M~R)lQqYr2}4;7f2)0i;oOH%lXXiB>V2qa|jw0_L>%yel<hDWoc$EvBD%@?=%tfLx-Ph2JRL8df|aL)3M`yjCRbUQ`qPw@6jcK&}*1S(I7vbdq-t<c+pG>&096mFEOzu)%!+6b=jVS2;#eqGJ5%vae2r(4bVH#7s{jmu^r*G^ROFl#V<t507fQxcP#CEr2AM-Jh_r&4&t;ZhiQPJ`YLWofU8mEp>>};Es*0g^@-nIm;@*d3W#WN=4!n`ZDzhFv_!QeCqP{fnEY7PSSoq4ar9F)BZFCyh@x?1kD%QIoY7df3gkx!jzS7t<extCVwBk)<*Jbfffcu`i5Wn@A;O~+Eh=1tKs+j{#9*et|vtUz2J1)hHo1U7bPIT9+a_zzCSnhUr5l$3!>$snn)L=CN=eGr^lAoHeX%*Vcymw*z~wN2B`99LaJ}3ZN!?-t_xtWXM<pc(f8A|bB~AOiO``|2ED-0@GE{rINganO~l3Zl+GjK{`v_NH@hl4`*`|gP4$XA+RNx147)Hb!6qeXV*9;3)7&4?6{^{eO9(<x3j{eW9`B86dTQ0ySHw~@Hq29N>IDh4@5Eh*M<<IHraDSa{+ny0EXmGX%a7N)NO@NBk~Ee?=KpJyg0>~CoF-Uaf2~+dIm?$1K$=L87l~s_c0IK9))7Jz_j^IVU-2K5J`657D$#d_r0AB0KKH9wt*sD4Cf$h4>`^(tu;~wVe70ReK6=i!3&I+kr!fuotPv2+(jDEeT*GoomXA1A#8z1_9ggMwLCS3F!eKV_U}LsadBw|!FfbY?26V6MVqlRV;pHW1KmzLyfDNr$isdrJ-r7^5bnwlVn(7TCOS2rfYa~qsgY7a5jpLup6qs*%`Qj2swpzxx+Am5l20apW&ajb&g}gPMQ;T>|(Y*)(nC*j5TX5|xc#sWQe`+9GrG|_bz$oDJuSS-jn%ac7JjI4sfZK17V$%RWYywuHnAJEQw(cYzg9kotWL4yV|CVLoNvQ%5LjSfgw|JS)&|VZ#6ywBvUMizH1EoHWh@v-YalJr$0|-oU|G2~(Yzu{N$(%wT_cvLEaG9CrrJjA{PK<UlXvn>z(|!bV5n!$VHr<u_<}a`U;KHc=A%d#et9&93(P7AV{78#Fg02-5>Yzq@jYVBn!J5W;KWg}xjDz==W(cLp2Tnwpw4F*jBr5nfN_uj;<76$drfg{~0z5aIKx1g#ye&{Cg~sWlVfm}yeDElcOXbB6T;Z6*<;Qa{dDh4B&3japj`r6UF5OcgwT_%s785ST9M|H4f|WxYy$K${*kGl+H+cPEZkc;lEewHE%Hu?zQbjKtTFmA)fhcK>6sWg{k~;h}C`ODEI<!Qj%L(pW3BqFf4=9Gc6IXcFA_emO-}2#ZPC<&0+^P;m#fDDU_7*;XQDk6ozKn)FfNFUXI|2NqOXP_$L_sk&z7ZaHkk|M$^KHjrpVV)ykA|~?7(>tkZPrU>L4xkpaCph3|MrpRC>&C%o(}HI6QrIj5Zv15+RL>~aE6w&yZiO>P9|jG1*%+U3B=KD)CyOS6H9<N4M3eGL`SF4SutYMqj^2|t}UK+?(V&{XBZB(es7rq@U0pYFk+u9hC@dfaQ+*!&ABq8u0SixKBxmfw8GC?2vg`dRM2x?kG3=fn?Ehzz<-wj0i_yjZO@vQ8A<{Ek~?sw&eQsT1Zf0f`SpmCHfxLPbaz3zfh8C97WUl$mstCG8OdiX>jo?FxWS1I5I0ICZqPX~2jbG1x)n7+q#;W)Eplsy^O)eqtaA)Ekab>|F*|~(xNNg*L<=j7ltpURHTv36ZZ%8KB)!@(Dbr$=EZ*=P+>FNBaQZz{NLri;%1x=U8U79)d9e`NE9M?np8H@;@8Qu~XPD1|V2#z+u<dpZ0><mYlZdp<mb+t+tr6`5*(6Ukp$nPVS6ZI_%}0E#qnyF_jk^fWtL#`>bwtedlsvPiW48<Bv7P}ba2a2(Cd)r^Ox0vYf2&~g1Jkmg;HD*=kepkTY?$}VIZ~+*=n`^)Dg>()C+49bR-V4^R_ISbXwJU9mze=7AYL#(+wF}(a|!$q!s=1^RAe%8&rrFobhMHLyRAc3L@|f@nRqjVK;X>PLxeZe4LN4uYi3A!RxGw_GmA0v8#!i)sBNzw8%6j`;9Ix}1shw$V_K;t$eCH8u|*loZfy-ykqs<2(2Sfb)l^P$xekG<NPY!YYU6Csf3L+O{d)646t=P7aoDHyN|ncsZ1X40$}cuUYHH;R3x{=*=QaD1rY1iK9?@2NdAQH?Bn39h0`B8Ngh)&?y&K%Qs#2B^{9LtH=O+$s<}?LjvgC@F#dtjw-=u2qX2MMkh|4it?iiBnYd4~G#(fCHvz$Z6&&DcMtCo=BslW+n*!|=x+*9MackeY_P?T7VKk--vz2+es2GMwvTzDONxA1m5!iMi_7>vxX+^?GOq#kD)1^y|l5DMDssg2FmYaQIWCCrSH@>IGUK*E+BIG3Tt^xLH0y8D9KbeINi&ubRN&tn`Ce+58<e`ZT_w8_^i6ZII<+MyQG1BcJ9ibS_!wOHrWODCaV46R7-8&8R>#*ftJfvygyV<;@YLs|!K@}Ks;=I$P)JZ;389$NiFLThuN?0Xs|Ml0=Hcm>Pb1KEMo@kzyCJc)hMvt!(0oE$7GL&*9T*P+~aN+m#d61-=goxqm}fz?Z4?GdN1na#|CEc4t1L8?vvy^zoxHKTm|h)XZaoJ;7vn|ey|*i&x@fcj8t@TvR&byGRzjp9Cm(vU&B-`DT;p!N$SS0;oT2%!HUEKxU%KA5n(uTVrTq5ku$Tv#l9DR`6SPsD+cI{hO+<5`1D(05uH4Zja5-s#{G7T-_ada+hP;6kZa_<>X#VF;%PK@p5`R4P#C=ftM;v%{v1MG62nob&4H9(PlCT^tWUo=iY!H47fR^q=7dF8$v=D{PbGcJ;0$VY=Ma5sABF0v#G^q#$>)`umjDTMaBGz*rrzn0a1C6YP;+DLml&s(?41UIxmU?B*V8N$}+pweyabnA@Ou`d#95g(|_w{0OQ`z^W@JMgOl>-r!;YepPX&Q+{K>sp^dSj!NtYUZ4|mYbu?V*sSO`r5(ZquTd59vaQqj?mReMv;eU4!GxqAL|^@2;T*7g;FR*-Q|$Hj183C!D~vt;ug|SQH3T%fd+yL-3LZ6YiHb5yEWs@hN$q<BvZL(S-I>A-;d_8wtlijn-Z6o+6G)|>1Lj;dpn%El2>*^Y`v`=GlQx!-@f(&Q?Jf=_{iVQ|@6Qe?Xp4p>aJzv5zAp}?hO^_GI*|mhaDiuSDQeV-$WRa}8%g3Em2ChTJZJSY!P9d|PTj>c=O#N#!2njadn!E-KX~#=Z8rc%$vc)J$^#|*90G=ylor5RH8bZw7A2wH2mXvrM><ds9YsS7@}!1ZR~Se=3=p2Ejlw_vJDW`FPuA!tq@?maOMLSlX+wA1?u~fB3lc9KSo-?R$duHZAQwAGLi-Dq&t|ji;nBpP=s>Z6?*9G{MRmzBg<#ubRVY=k-r<OwkQ_Om8%7MzZqf`R(bwap9O|4LFKb1tR&;zLZTUQA0`)=Mg0Q8*%!V15O-_E95XgEit==-&u3Zu3ufHyx>t1az)zv~;${hL$9=~11oL!zDbm<~|eA+tZS}2erY}(JPVujW|v&%$?%}S~3=RaCx`7;IjE$iP>o}X3|a#ZckGRnI>meG8<ZhOzst9OP<!3ilW9QaZM&MO+}Vm256(`fH8UF34ASGQSQpjtZ&fd8Q6nv&E&H>|s2GguP+dE!I!C#4{;9&TGO;D9Cd6FMo{c8#W-LGPRvk14!IOc;{LTGVX^>eQ!|H4QZiBtYL=P`O#HwGE0YKzri?ja4-H@Fn|FfABVveDTjz5X2dYgX5LwY8nSx8oyYhxjKWQH%ss(>uCBFy6?i-rsmmTiuxgq{Nmf<z$SthBZA@I!I8#o{a!50aQmCd4-xtMmha$!DkW3wlpr-OGUeAwiKDCbu(6IR<AnLWisyNd^G5^t^);urN|Cp<p^i3c0Dq2|6P4q3Il)gmJJ<G4CNiviVnGYo(hZcPBw<p$t+u{Ti39q+dUJjVqNc_l^FCNt>;BB{r+8HC8^$E6!<EjPn&t=CLODyt=l>h6!(!(Qpj9D^3SuBjT8f#d7xE)u#7_kzw&GdI9V@2TC+;f%BUS}V4F>enRl$hb^yXi5n*=I#NBr`jKGGSXVNs%HnL`GU6+{SX3o+N8J!sN|QOweKYG7aKuic)O{tasXnFmHiD|F1M)aVI2+WPGQPu#ZjZLD{GeCIYO^<KQI$@Sg%g9~IWK_F-V^6-zy;y90N3;hAY!8?FRVvVpLM!?a%#8SchZB<8x0GxU>z~b|0>F^PILac{ju>Z4J$-sLQNy2_8relJ8Ir{(hpF<pzNz`iA=ZYtX7P&hg*GEr?w&C(${GnCvQ|}G6f}kfHb%YhIXh^f@qg`QlyFBr%LOK1?WAOhAVVCb+0K-gb>y|jn_qsyuk*Nx3hek|oH~_0W)FcE-4&7uH$n?<i1gxZYVH!}Zulh?}#SrZi+tp5jMLL=|OZo%qozptf4S2oN5>$M|fO5EM!gB_gbv0!<d6+b>g$j*+1+R42OT{PcJmA8C;RYl%9Eht`GQtN?o*6gqLv(#M%OBt6X5JIvx65aH>TJkW(^8!&n;ZAtIa$8m?9Ya)vbj_OTDVx~9a>{>*7|J=F!aPQ7+{GE=eA?jVwD#~KDq#+LW;!3p92z5ACpp&?%n3snL2%HA_C-NxY<&J{3kwULCF17Qn(W|_otkyypnRIQCV!advC#=>JHBRPG;o)M81crsU{X)z@oIi6EhW@gTmbH{22k~5w8g!{m03we}tOcfAEoFu=}A?KF)EJQ~D<va+8;XnH@m|NwW`E#Fw%dplNRG1c0%d!>SBeKkFY5;?_=B#x{qm?M%r*vsuY$=aLQB#l>pwK=cyR#c#MS8?BV8WB_gval`Wdsd}mOwt8dRPns-K(|iOVztZOs*kf+W=+|dfCcoSF+Tzu{L*`(j67T}iR()=PfMAfWI5e=R(cdlU&@0y=ANwUr_60mll{&Xs*AR^(j<X__A>RbNaFsvLny-T`ZZYU^Lhzu0oG!P=k7Wf}>7E5=;_FC1Jvghghp>ft=V=Tyc(Nk7U}qNcU-_Ou_`4#USZ#F%IxapVIj8@(L6m?{U`5HRc7jJcm_TF)!Gl2w7(el~{p>i@pDg1$9qT%v6$`Qm;7N3FJo8$`lQK7Sz4E|K7Q5tU&)HT0Bv?-vVm9&Os&c8KyCWh62_=Z0fBP4q`5R#Y4UMBm_6h@yyRhoq>?U-ekT4Kz>o-8lup~7}LcDar#2D`IPW2(f&qRjy%7U!&N{DFun$#^yk;ZILgH>Leut^=mLv$<2@Wm7+_8nL{)nnD_BZb$t-L5x@H;x)0_}0E{VAF_cznU!+I;@A6jgE>#N6ZdVkHlJTV5;ZT?ygYmVVGG9&PZaQy1j7m(uw;XLzmnmLW0s{U-uj8%QI3+JJAHXp4Qa++Z?S=X@{mJ52mn*H@{XYiY$*!EC!h9&<2DB8ft=FYd$aZ+@RB2BlQ#49o7p47KCrp2Y;e+i}NSeNrk|UmUWKtC-wkR07bZQHb9Z|Sr>|6ha}6s$=CP$i6Y4J+UF~vzBd#HLi}}iY-KivsdgP(lfugh^aMZ;Bk4c<=wakLVDTwCj62nCf9o*Djo)D;*X=<BaE=uY!FrUqg&)9R^W3f0hY|JLj}Jvu);1K@qbydWlOI5fF_tBZF>VZyfXF{WM-i*e)y86sp8270JU%hT_9n)-UM$1d!1ObWvp0Vzg>AE4PYQ{?Vv;*yH!)JF{nYFYW1l+31UWB)a+EH$Uj~SJideHq**E&#bXTg^739O{`&x%_`L<Z_iAd1<7Hi1p5~G;7aM9D3S(sCLI1NL`533PlwSukcIAYu~xD4@$ehD}kaXJD${|nn?=2hlVVnyM99mAVCmsZ<MtLHg=Y9Ra#)<Bid0w97{2Fc^XY}UFc2wi<zD@sQ_szgC2<wbk*%l3&!$FwKF&^+A9ULQ}!Tj(iskf-)$Z?JV4I-D2V7Ee)}(Je*3ipJX$$XQURGF@erW~wQy$@~F>Rm(1hqXz65N5j^u?w6l|bU&4@EC5fJP#=@{$;(Gq&4{<t+gqHk0#@ApNURyT8<0v2`56k0JC(-$NOJOwvBu+usuCs?cST!H*@B2pH#p#X7yGic#_`LARbq@4GA)+Ahzf(@XKh^0;S4=@5XE1R8=F4L1jx%2VAH^@Cyc4Aj_etY?y_BDPmUyM!AE%W=G5#F5g27K&J>tUQA~qe_@6w;l2NPWlVY-rt{{R;RQ!g;S0;~pCXZ3!Zc45%l*9&is>&Oq7XLUr*Wru7;aEDGL1sRT-KOIclAYSpi5Kc*GZMVmq&EQQ9O@)Xm~30qR;`sUki(x7DVL8-oFaOR)Um1;K#Qzg0Mbe&9AMi4F#58^D4zuG*!5;8!gx>GHf`}|+B#Z-B^Xy}ThY5p@f~oG;a?bvky24XHH?Bx|4V0-h$jT`&i*gi?|eW1lYNQ=F`x&%bEyb+3Q>fX7yu_IK1RX*I_O*e{d@PBUV$O#XNw)Zdq4;Hm3{7S(L&810RH}!wQy&D3ib$vXt$LH3XErqWEY5N=-=Zw{)9@rGk$F~UwB#TCQ%fVFbZF1ZkLR)GWuGH({lsAQ5>Yn(tRYf=9rZ%{AWw<w~*tP3D5Ulwq<h_;C-OShCNp0?SI-mWWWTM>IyYJ(g8kq1hDy&@1Rg(XQYBrnVO9<77QI%5)mrUm3?Ec*v53)=Q9{sZYG!JF0{#4YdN(jXF$Swj|X8F)U>+WTrzu@QrP1T2BG*rQ~K%6;t@tI#oJ(IRb=zl8lL~V-(pn#iKSD(dfM8liP^Ug{<=yUgyv&nXOS5d4r>&{iU}qa3zi{isp(1PiAPc%c^e)3t6P`C6PI08Nk^PzpCJv=J>g;C*#RsB0@$+lM&H&tNAbuMHUgcg1JbQ0(wBvVFp6;|2Ju0ze1wG2cz-9gPS((k7R6e%dCg=#?JKTT@tUxLdi-{~R)yzIN`eAsl;f%XIN6D!^?eL)p=;o2xH&mcN!=Gz#RbX8RuO3$wD~}3&}jchObVl$Ndel}JUse;96}4!_9MIbAjDMKnvp@Sew9L4(5;GtenJm=4?ffep|{#5>|L5t2+G#hupQAi@VMA|Uyjg9JsjtLt@yg*P(Qb6Aj2t?G(urd$%K{mjXGC+wG2fLD#a{t&pdZVXk-hyRlNth4{qi?rGb5ao456@hbU7zQ7Ti<%R=*VHKo~0?Q<y?CNT&jT|AV+6be44ge=x+qdjoIQSf|sy6e*pEiNoHYI_pmPr59vw5>wMM{dN7)abwDL!Iw&fXtTI04`2ITfsfuP|cDll3XNQY|D23xCaHL{Fz?zmm%tHj;EEEURDM=hYPagicv6ZUCph!CRtw~u?CVf=c7%A;j$4N{KujO-?*Ty3|PPM$eGR;x?oQqNKbe~l+T!*?1-@3pXPnS2MQ1*P;^T<AZ_<=yD;nD1+b?<O58=#Fk)`vZf=F%fOS(W=q{%yX;VXaN=#z!j<FJCA3;&pMhrJi<nt~$pw8U|4?p>({x{}f0*)b_n{Jbt$>t$HU(1NF5;I3T!!p@$u*1RN$#vUfRfb4c)rKG`U%{GQCWHK`tse_%vI_gLyvsqCmL`hG3k}@X?UX41r*{A*o?$M7g~Q7DmNeam40WruYI01a&!Xl~&?Y#qK^;kMu#t#{k5EGQAhM(caN#Qf=zs3}c+Lat4&cOlsV3Ad@T+ZyGMJz^)SRSD?1DcNI}jX3lgeQWUhz7&HmV2&P^*gZ2gI>!+AKnF*SyAsAGR`F{n|(yTLmMkr(3PvM2UEBPfVP2eMyfblw;H63kJ|^G>_mR+GS-7SlGJubXXXi4Drk_v_SN54j`ybg>(kmLBN5G2@R-X0wTE3^4Xsmx#1YjUHk%KXq#C7O-K?VG&Sfd$ATJ&-q1WSs%8!hetWvZAx-ky5f~_<aafMftoyQKlgs|6%fZ49dh$Yfg9%CCul%&)3wMa$w~k$tR7^@uisdHy=taH#Ci(15`V3vPC`0KvgA_C>THA6Y2wL|e9k%gz>MGuxc$^60s(Q=rkaCrr%_I9<J6@4+Y>6=`cO;4YPZq2TZAIP;hN6I0N*-#>f}(Lu&rQ3Y88EFOrCCp5lD|iUE622P{LMj#<xC@q5)LR(k40lO#mzV&uGR&q*W&OL^UdCCwN+{zPf2T>(?O4N6bu}1jyjVQ9=4(k{TP`g_}=DWF~)O|lz3=J%<7N&Yt$nC_?8TdJhnDpYCjidpaT*+Y9(34rknX(v5Mjja>l}EcW^I(kGq>Pu>|nYZ<tU7Fj9qE-%(5$(o66#oq!*A3kMg(RL)jtE*HnxS3_DvZ-}L~y~CF%@<5_FV5H#DH_07Vzjs?<i+OcsODqI7t)%l*4|$AY+d0FHWZ@ma-;4l_PKE<r2XB7pmnITnj_qk6H#~e1ZP!d$DPLWV6&<Q4#LIG`LoQR>3dnU^sGQrdLmH+-FE#4ELLpi@pX^(=rdZ(QKOF~aJ9B*fmip|6B;A6_RHM6ve>$uGyoqc|F$)FizBvGiTU;(s@`h2tkvnm`NbwEvWtvHQzxEE^4V6t<oKIk#9Xg0T5)2@gIGi)+Yrsg0_U54(Fq`~sZ%fA%DB8MhMr5Lcj0--SfZfAf7&W9m5URekn+FBbp4~;3^}~W^wL9;QFaocu7h&gf^@H;Mu?74Xjrtx#c>gak-;Y|cyGx%nwSu`-sS6PLb@-k}56Wo|8pmCT=SY?vXrmrv8<_`?=hl7A2kmvm<+ECAROctH6!RB43QC~uQMCdDf$uhQPO;Yuj$nI$zLp^`t&vnwXU(a~>z+bxD>2n|M@2*(EJ$)>>)*D!EKqowh)SQ%t?fx2xroZB3+m2F4L{X-kxkWzu&yy8iU0U3yxx_?f6Vy2rj{YYRoDYSp(cK3lqzS<dADFaz8;5x`yw9R{k!@2;r~1gtuHlL$;}dcziR%njr)mKU|?-rI}*tv{fI@W8fLEA$U~6GO~@;zXFhIZ<bo?*)#eeWCc20SYyu2RJG{I?c$DEWCM;<YTWS&Yx1II7>IaaCRBvY#ulaWFhjK>4gJ=!vNWuvqm~tD0aO=lPLRpJ)|1d^K3?V#W$uM7%nC`5WDgGj%$Dn8`(f(}2gkC_jXwZ5yQ=KYJ&uUo9OYh?SI8W>~7OT~TVNk@zTYmsV@%*<`TXpvR^ZAJS4yW%{uew2<$y*GC(>}aCLxq(%tuB}akkC?#n5Q{{{!lKbh}KzTXx|!FeM|^Z!n6w05v#ERz%}@GkH;(kSWtHTG#rU5X7)-bq_#Ds(D7?~&(cG6HcdgjW<Oc~xm8#%zJ2(n4oort3BehKCB5mvB)w^;&()eAt>JiW4*VCXWx!LBHU?~j>Q|})Q1+72r%s)Yb}mr}MhbkG4s+68PS8QumW-uq_k^!Yf(;%W^qgjJ2w^Fu?gWdQ-DC_Qm9zIVDhGPc_FUuO%AgX%u{)w)PPMd7DZ<!`r_V~K?GqckC2S=<X1q|n3w4>or~`np=OG1s&Wd+5@X5iLa^dEIA6U1*Wl_atlSRwra9he2(qY*J|Ci6yeqdj2n+@>Pkwf><U}0bk$vYjnnK}&Sp<`D-Yi3q^k7b=zz6!`<2)#UsYC{Jvd?#bOFtBE@aJd%pGv!>10*tMZV4W0cbHh6sSbKR97mN5rNt^c~GN{x@Vo-L(cv*^S4qUt*K=6i|+g#Cn44#J#<^mvHfQ?`nW#ItOB2QF}A1O}(p{`IqqMnImnr~gq6Evy?P9NZ!Dh4&=si={!U??JT<E|=*s1~yVE92TCV!75|lz+e+;*GhVSBm9%w1`DZA*Z5vx}2zP4ufCm6&WRP<xDnV@c@48(1d1QNnCEQu_7DH1tgZbF3mQW2hp1Rop>hJ`8PjVfZSrdq3jH$0#GDYth&l_7#50hy?VAA<&Lh6WtF9+2?h|k-d)NThdDF?bZG3E1{O`^27f13!Z7q%$StQtZoGD{dJ+ZTk2y9u!TzMN?PgH(w5R_o30BaW)tmk>0u9&r;4#PU3txy1zH9Us3>eCcMv$?27^;^|;M!yHN`XZNa~*Xo{`t-5k;*J>NsSl{wUkoX<}cn{ld7*0UZvVPm#%iyt)anNLbd`XX@RSLL5hfBSQ<ijDpy9XhyUJa_cwva#0pds95_%-Fav83eu^Qq%O6j+T<GW25YBgk;3m{A08&UA8=$KLzkd54`*1S6yp~d?BwNZP4ZkbsQm^3wi+l?$nE#A@-LkFIY|6>2{eGJ1GGY{L6{RdKKqLT!9H7ZE6pZPy1ngRRH_z{Now@H<&8DuI8Trx39=93w%>nu+z?<Ky?hR3dQi3JC(q=X7X9R#!NsMC#tW#jg9)DL6jY|1`-tQ8hZ2#P|k07y*`G!Rt*^88I<<%4X){HaN&>_0gs%0h-`F91BpLhF2Bm1A)wipzI$fr&t3%H;26)g2kTT#`P_ak!Ve9wfJR7Ds34HBKGwd|iTY)t{iI#tC$Ns~uAN>mbbz?Rd5Jrusj<F)QFkfPTkEOb{OUBz2lbC=jGWQY6dIE5{Y0kmJLucH>O9%KbRw?gBAt`4ygckMHdxDzCh+J~wwUZo9FU5bO4vtf_Ow}mmug$Nmx(4Q6H%$JIr1Sg$t^dZ!YC^j_fTl8X;kHd<((@MEPLe1Zl3h;|A^AqrbVpYeV;XUC|*6Rh=*Z{yGq5MH!DyZXaBBdc!u5xS|shtHog{G~_Y}M`~(LmG|i!o+iMeCjp<}tETIbl26H?y+0xl3~lggnD8SNgX6!z><IG@&i9_R0fd(+PFtx&kh8dbeUHbUXgPXSOn}J9f?1sRlLtH%}_Kd3yvN3`)mWx>MnY!&|@uL`sGjF~D~Rs>y{`rQ<?pejN;97_tyz_a>`1gCJ?XefNhfl;P#;)PWaLnIjz#!`dIA{^6X47WQ6P9fG+u4^=+K8@Gs>SHJ%h9KslcqmWwKm@RkIrqQD|Tg54al+bdm&Z>M8?T+z4t~REi#tM;IIn<oT1ab9RdVj_cu;<?ML}><?rXaMR1?lm!m<=|xe{jW}zpD{MpR#hDx=Cu3BaR)yc}muY5^r2IKs?di^j*<;P6%GCABSI=Anxt{z%A|!*3c~@Mzz7zUc}SY=%|u=dtj?cv{U9?mxZd9<tc$<+4HH=e}f-O6y9_3|5gMglBDrc%wk$v*A~rWe!Ap<>aW=A$!?*+1acDyd88>!kgYBa?UfjXwZeW=pY%$M!zJ$Zabnw0QeV8KVZ!>AcYkfroNTQOO{lGY$vyzU#tbUzL$mYnN}xYSN#0h9P|=GVbgIE^Dp}68PBU<WJpB=AW5e5Sc#p=AtXRY7y`&FAje%zp)R38+(F33?Sh5Z49y!-KE5^25sp)?MnR`-rN<U{Ct@Cz&P^_^bl$iN1b@h!!J|6J~^H}kJF2s(rY!npG_U3AETd;JBYogW&Y8GgERo+E^_ZdgErO!z~|CU+L8JsSY;N~u{HNz9ZT9d9d{(1g<84vuZc^f7#Zz(ODVdfi65Sv-^7Ep06Fcn?@SOS<hih35Fo3?VGCCn2~zolaBFy%wPpOvaj7#FSd-qC&5f;@Tjg!)Snf{z8_4$nC%Ba=CPS)8&w5w%xZcVs>V-1oBlW9_8UE6n6)?%|}|8tU{96DcwTaSU4$KE)cgddYGu{z?;JnpRb1*4`IH`nwz9?-79RBeu3qcly!QVLEeGwiRqczY;*5>c%%^Zz99keC09DThw6Io_@avdz`M9UO@<>ZyV^XG9Op&Dq30*C?$q(4ZgCmPz{Kz9jD}0dhUOGGMmfB%bq8(n4;g#Ms$X>?mZ?dTM?exy9bgALORquvbSdl5fljbbpSVrL%2TJs-a7Mm1C?QL<#@`3#}LEN;s7mP7kKB*yL!$9dX@;ea7(*BV=-9FY4R=s(h7?R7m32GgMWcoC;m@Toxi8PrMn-@MU*sICRq#Ufr<wNlDCmc^NPp)|x8^Kn>C_qdS$U*cS$R-CR$Os4Vx|?yniPZsM&i^Pp?b30AjwIwDd?hz*oNLm|LMp4`hP@=P_O!Dmvb0`rMQJ*};Ubf=xu#%+yS@@iocPwAoZ3@w@1^TbSEZS`YWgBmlzMp}?tM^#)L;9U4%tA+^lF97z|G!mex4eieg5OUDU-YJuy@vACgFaR$AE&!J<QxF0T2hcPS!(%n84e{{U_PwknpbZEWPh~-1*2FWP=wPwcI)km%(q#%O?EymGl_hDCc`xfRUSE0Y9Mw3d<NjwK{83q=vu1`|uAt8}<Vxc>pGhW%oXJIb7q#lG0bNg8(5l}Q9Xs=<r|u!36`h`63O78mI{sPGYDNJC+x>idWh^1|Bd26|HJ7HR8uWPgZl8&FJLg^PjT;9kPf^XfB>gT;z63kv667%6O=xF#v4$)wf+eUT?a(Hr<>EjDVQ>~@iB>WqB650Sph!+r90CP|5Jd<Q5+X1HAw@(25fKq%%>jcmkow@ESalpWaOq+UD$Z>oUYbC#@h5DNXw1j3(M0JxQHa%M_=>V&p*lq*gtHLCqyY<ehVRwp7G2JJ9WS;SL9sEfx<TDiP`+w5*a8Yx$ybyN)BIyKxIw6tLEdhn?b}uCSAXvt2<7ox*$z9B4yDSjNS|}XOsJIT^TXCG7YA~7Os<_-LLrZ7&`?{qyo_Eah>oIUgansz;qF;gQ><?yM?Gb=G}F}o(SIc(UR$bhb-i#3WrF|E9RuJ!Ga|wCX)M>npGkIiV`ghP@}5Vs%_tPz4<t#{6htivo5P7-wb%WxQ%nO;Y$tlihn%(YEO|3V_d2Sh-u$WKmcmETY<>Q*#$htilz(cZ4&Y|rOGuwfXGL=m(fNBXY7Fj)D71oon50sOt5z&6G?SsP(pFK#WjLY-RW)~9sz_51Kh`)kso@)lo#`nXv<|{tC5<*k8~`Us^8qXO-nHbm6Y!tX`U^(*NAUD`U2V8W-YzB~Nji4{RL9r_CLCaRtw^9Cwc*i~nIKxJk>B6vR)~B#>{@B|ruflI?0xz|>-(D*NeZH`De-?_wd&Oxhygq#sW~m)G56|$;OOLzLa;c}3>R~7Ph?^c%BZDEilPul8taehj`d3E4+aKg7;+SY=1Wt}(bqOfc!FG-6GF*M3+aoxvg!1dqtS*T+g9?opAQ7pMI%IDF$Psg*gIab>Bv_t12P&u<tTRlUxQvvfxV+VSo==8vxTh&M<^h`9$FxtH)N+v2NBnef?uR95v*p-f*9@seiQNSMAeiKxE(S>>sfwMet5!0^8AGinJ!xgCa2o#Dx_poTOPhk1mz;16C^r^N1y{IkI?y`)j6@*39EyOzvcIAPn=c2$3EnwAj-*TMUjs3*b;_hkcR-iM?Zp5QdTq!M8iS|+ZXXLA^h1YF;%x#1n4AHTBc7ouGx%(sRo~-`}b3mJ*~JGjt^=@$1HE`Pu<<%$k)O6(Z1JN1XYH#Ejw_xVhRjjkH|<eF#<F%-lWA7ddq4Kx84w)SV!`#bMi?7l5!CvjQ5;kc-1edUfFoydz_S;Yy@WFDTk9)a+PH;9O`DW9zCS`5*!>&Egc8>a4UloDOEnl&OQ-x0NNt`0%Y5Y2DeHG3BSg4hwH#v?MS>Sq)8NnRh-*t?y}H`wYVvR{eLr8b9CZ47DMK6=u7rsg~6z3u)4k9p9g1Sc37cp00s1e=;jkefS0akXnhw^bi+<!Zx_f_7f2ZGUEDY4c#J=rp_~#8eeIG@onMS%4OL)x!RjN0uFywE;p`^^Z@v(rx>a7!QHGfeKf6>!aUg>t;xoUvWCqyCJ49s3%8{JW7;;84i&FY073n;Sh*vWTn2A$&TGm)+38$m^O7eWBYzKj{dnFm46Jv*9t+ui9m}Na@-q~t2?L?id(YX{t89KmC_X9^Y!<0<RMfIx)%m@4YGoTh-QRcwh0-Wi?x|ETcNlaWs%i1E;Q8QW}DW{#O+W2th|G#WDM8{pR$tC-zCQ%i3>S#=zw_SvJl(IjJ3ptKKK49QU#%93G6NZ`;)s%1T$=Y(#*1rxHQdPKuRf_Eyu!`rJ0lY(iL_CAyx!~c7K@pX;n0Bx&#6Q@}6P_qWUts*ffVCMV>BE3fWRn2UI?yJtzAiLYDB9};b+Q1K{)Qb;O_DZH37|9of0sZ;ry*LGT)Amy30hZT#VlKEe*kp=asam?PiKJunx(L+`UUe13>X?HBc@SZ<*LkmcSSSqDyk%GV&)W7DQ<;ZurT|);$rI*{|hU+>G~7P#Bfo?v<j1H?DzV}m10G2K*X4#4p%rV_{Qqs@r=z;?R4+V8I4?<9W1(ae!n7;sc8|!5tX+k#g+PcZXGn&8xt{X0<>a}e76qKGZkZx7$3(DiH2S-dxLXluc6uB_(i$y)=?a^jD<c&re`K7lx>PV-|(RfRy!Pi_@yVGx-1Kt8yV^iYZytswt9nR(T<Km7haL2V|ON6k!Ly_8U7XClyJz?mX+RZDs7sQ!n>6fCQt9T{4ry83hQ*C)<qOEr*<Fn6sOxaW8&$Kc0Id{r;d7lrahO>;&?6V`t4pBC6O7jSF!dMNk+*=-s^A1ifoo->v^55$kP$w)V;!!vHrAj${A86jK{iR`j4m#aT?YeCE|-@{)}9$Gb`prh~ha~byBt+5gaHC2@)6_3IPKYczCo}i11)xA%Fmo0bwK{AP*iaxLc7&2{0_+00j#L3?MLYppa?NIh-JfnX04H{KqQd7%&(^gGZ0$viK#TzG@Wh;=ZpcVR6$7QG^2ZGW4mQqiXO<4BB)eQ<(HFcA2yYr$&=0`mi7kV)PRiC4E(~Y6$5~ewNj=W2IDSk)gYh1BjHUM0PG)0|E&EL&5+I3ZDw2v7lgCv<8{e1H>SRl#Z7Kjsq3~1W~vQ2nhi}KmbGlV0ehc7!rUGlmi_e0zQ}b|5@Ex`{%8AjGmB|!%UcV+lpn73w&)rs!f!|km<-tfSmj9CPc^W__v3;`y>V0Pdd6>qM%*<!b)e4!Yw5lYMA4Oq)kTw$BRrOLF>y#FVy&$jh$1>9Fi+Eh(Y91v)SSHL*fZM3PBjVeMz0ae%-!8xpITIug$QcLzt~%rm5(79OuKaO-~AVo(_TGsh<JD@CCG&ptUL|YbDT%MEogWmCr>eLx^+GKG9cTfU`G^MW=z9R=?iz<Bm9x)8#COTjW)_Te_^hb9Y7ybtwE}ZF{6%^$?^+_L|i2ymRh_p!}$wY+r;{XyJA*L0Aam_g#}1-{_}HRXTAm(9R@Ec?|SYM7uss?Pry5Tw%-9oWE&fWU%K=P!aoqlQB<8@8Vyro1I?%Q!IG@N8RkxA_WT{X7!*);rqAyvRnn3KR0#)7PJE|SvGwRU4A+mW^ys7ct^aLLU}xo6g7;<#=ZDvkTMH8Cvp#P|Bg1P6OF?;#8A@mM~H7Bz%iq8rE+3__v0)YRH`0SQ1tOwGo(P2vn^fW6ITnXXxPj2AJCH?Sz_u%hP44mnozH#zGZ65;a7?t0i}YV$aQ%pG?;!o%=Wg+_d3nlf84<c*z(ofz2ajSWHu<c3VqNvenTpQZcbs=@;n)~8hmij2GW)xyfBH#cs^8gviYMe{cA|$!teV-Lxn#%s6wxOx<!k;l*Ekuj5rcNW!ymxu9kQeL1OL<?q#qJhQ0%Zcgn1trcfro0m}n%Vp$YDOqGJ%@3$tWCuo~5Nfld`=@um`9M#vJ7H+o>%c~njwKDIlI2%DFWrGWTsN6(((8bsze+KI!IWT<+Z~y#ipCEZQR>=>bf)pYAmq^^lw;}?WBmjayZ}sMZyR7FXZ2IK{e~RD?5TC5X$R2r98L5Y3=DRE|7+m~dXrIl9x`$GRf;rqGt?A8D_&e3~f{iJjMm`uHi7p7>2-E^m!u#bgD3!3TlBveKW3goS>2AIlx$Tt(#okY6VS{YiDtxE{W_Oz#t7gqJcv+6_Vde?2a<lSK+45YNu4~IFjoxcvm&14;ulaooy<I{D^g<7ffzjt`RSt}hG<>86x1^H<APOQ($5wFL7{b92{B4|5-98@Nav$u~=b|#)%1ZR-hP=c%61K^=n00MAk2?*{;4#a@lQJ~OhkGco44a|4@={Yj>COab#uQB68CWX)AE={Kde=(RNM3wZxM{Ac_f;(fqLOirLe_qPu%u6s({Kb%{)D9&IRPW{h+t2V%e(9{zyj=goCY#XIj0ifZVzLi$w*1v$sm1q_Pf$DVwAljh75rqWrQzBD`dJMB}}C{v7wDl5nA;X4Hr4TQi`+trj%bsW3PAizXy$XWy*QO>-OU+QqXrKyOCWE71nc(Y@4yJ8k}ahB4er}N!*mZfP3tLrdu+zK6lHq?lXl2Id0H?n$f!#k4PTM#n|h=kqQw7rN$t}a$ng|UnAn?$-YesdDwWz+Z8g9NA{vgt8Bx10*+r~=X=~5xrZI#DAjTSf{6iz7kWXb?4-<FAxS+-reQ9Equ;ztCJ;spNyO1o5;bK0pTG&rc;~1GhqjNOrKd)<0@9uaoU?F<;df{v&?dxi)eTedhno*3TwR#6W3DyupZqkL8G|(3;0!v9*pRCHFBx`>68qrk>X;mS`R;!NThzb+{8j!M|I6$j$crdWnE{cS8|)f2mEPV)=J&}dPk|<1s5tjl<{78@My|5`KN0CUSEI4Ez^H*}F(yvKauAPE7dF<P5JkC^ht$JR9TC!(luWgCmqc;JixPNkvX7gQQEp@~@7TX6QQly-$o`Zd1dF>Me~8BMJCCoocbtWv{AvGv6#^jmhVY@}976xk(xL&QM--5u_BE;K#?A@b!omQh^;H#82^6*IKaeVY1uf@;p<BGBK`BA7v>mefw;DiuLkmn(<IF5a%}c{McgL9KQvBtE+x1OQV;T|P5ls#j`-U9k#qcsWbO8ZT$wVbmLKm(CPOoPoHubA)8X5qIN^Mr+q+xXie!Q2b^|g11iG4N9Ds(8+{434on%HKmupUauLUCY^XtltDe*v6SN?~uv^o*DVJ|l<cf8V)X^oVoVOloer_H8`W7f;74mTHaat63n&Awfn3$z_ZnEz#Ts!|mzU!^}GnCyVz_(uLIO>~1nla)t>+5)HS+I~3=`%+<fAYuD+1vjmvyEndJ<ErDQs$&s9Kw8M_)tL#<z0m=dj=EhcizLK1H)&0c2P0ehHNtfhf+?%Jov`0*}c9bMctCLjITgT1V$~99(B}Wwz=l?o)n%13Q_-(#CN6J(XT@7P__?%6t5ML#_=Z`c3mLxvU|0aLYmlWG<Kqh+qB%0*KW%5a%fXr?SopmSQ=nT{9ThQvWOr)Wm!?(etd|Dv#5Vm;L45Dp~8N{7(f0!)}H}_nNNGYMM!?2}V1>L0>*BF$3hZ!E7QcD!--sWw~5kdifE&O8~rDZUNj|4_gI&HSSZRZJcB3IO3UbMJ^at1rIv?wU(EZN8=Sy?R_39i=6l*+#C1hK65LuXrz%8n(zsrdktP%^+v<^+i0DxZ;8aAgmry!Pzg2<w=vk<QQS6+b$bz$$4H62`qwrJ=v(I&7404XXgLy|QnC{OkkMM=-N}$?c98veyq6TBZ8>Wdzu#KoC*Vv0il4scm9sdD{sLH`nBTk;EKRJcpdNi+YgHxLG#U*|oP5YQY7cd^ufvZS3Z`@-)NBQd0k~E2#rl5GD&E{RnR2nZbE`eVhh?!2ebU%74P$1a=h!2?T9IqW=N21OQEd3sS*oVX{79itVFy!IDF}R0b%-y=b|J0pcW6$Lqku0Q^u~qj75cTvXTHh0#PI@1a7j(bdVDRZW=J^@$!*3kp2w0T)qY-HlI$`T?@0q7t&=T-7D?DzP;UG6Gx4juU^8ayVVHmjg+wR{8K%P2(8ww=+jt04Lm`#Bd%#E+d8YPEP4yTD#d_O!;&PHa|Wd-*?UgWJE5Yt!Yn5o2jI|ADeuHUAV?MUV3qZLW>Ka@Kp%a2wd~E`6=+MapHUAq*(^_*|Mp9DkbIQOv*T;jua1|dC*$S_ZoAC>t^P+*bt(?M_tGspe@`ZbRuiO9~7)=Zl#ftuP=YCgFCJ0KPBZzXTWs48(SIZ=I(np<JzDFp|j<v8wY;{;H!Ty%ZUSO?eZ6N6c-p%gue-xO0#0TtUnef5~XV<Gy%EZT|BgqmLs*Obs-WMVmR6gjG)STP)>#Sn|(~o`NbcM#9e%p!Q=1#T-KNa<A$n)uC~%rAG*L_vzrq8peE>e&R^(}fh5G1-%OnV@eYj4!oMBD(R>w}@oxPzDOMO!U3K(cywT+4bK@UxS|1|RR15*El_?wwB+Z68744a-LR(yC+_FSal%q?4^}Yh;W~nc>$PI9p)pl-%?JR_{)W|)rd3O2Nu(xP|#@x)>(Nn~H><9>2O{&SGzduxWwNrR>iX>^bdUw_YzZUGe@Bw|`GjmAv6u}D{)Anl)M(mcHSRGH6H&1|brHkf0xfn^{u%|}Dhbf{H_mt1b9>Sq_!}+VhT`$3gwrH`tx8M)L$c%ET#9u17IjS=Y%}`ON{LTUa{|&i|3}K{agIu2F7hCJ3_Wx|{5BT8rnS@=b4d^ynIs1a%@(zzpqM_pq%%-j;>wq7D2s?26xv07X=ReruUEmbn4Zyu}N0?3K^Tej1ZcWdTd~*WH$hYsh%osd8lkSU??x@tx2EXTEG3%9!<&Clq5?nXq8yhNzI7jSo@EZgkM7HyNDcbbgl1Hn#6o3o0;m^V!?41FFgGz{C`abwZ`9Sj&J43FsQ@(&Z0<EJKN?S-CK6csguO;=dR--%riX~zzk*#1Tt@cR{OIUmfJf)_D?wh0M7@B6#4faE#Kp@u0X=yGu=ahPqsv2I38>{cNAuX*ay(sVUHMVl7F|$F;sByDX(~2mrXscFj>eRtz#DuTmHc{=}C9iV(l`>(447(U3Hy+(mNQ79<V28k^)EZT#|2J*usoE1{SwPcNE^uZt9-~!(AvevFLx^RMZ)rtJsqkESU~elK<;>cHvKw#8NBi1PKf0=om5pJLw-xQ)sf4i+uTvUIk^+<ORvsNK$rLY$RHTo}BasV-Pd`k=1v8L{tI7cR_z%L06VxEt1L?-1xwnamqE<cixFI7rV%WsYDI~Sn3quOxoMVL@44FI`PhP<i6o*Hu#+8y<?z;{=5+?>I7*+0Ww|8o41yipWyLbG&64+9ufv`tae;tqt$~KFveE<sGJZuu?o0sq2=L9>SFtsz(jL)hIr#xP#KYkH;MSRC9N?6ce+nN}6Ee~s8G8U)|I8`lXt+qy|9MwB#xDjS@yb{pg9`XO~=tLMVTQba=dXOAd1tmfM_RG2S?5>~wKF|;wNr-XDbcYd=^44FzVUm3k#zq%DvW{CQ7?~}yWJZV8_6<<)R6oyMh0!NwI@Oku&i1cBff{aoa^Z&O4Vk&3+(LVL`x*&Nmz9FK(!x7nfzlW~=QT{O;W~aq?E~A(8>7CePUFIqx_ISPwu`=6*@^bL8wT)nE!fz2kY`7dk$dCDIbB0kTX=#zCB{-<Ap0p?r~o;m(XA+Pu)nH<@N0BBQZAC-u!s!sI0h27puiT7(5?XYt6>gdqc)g`3g@V)2k)$Gq`3^#L+WtxNfeLeFzL*^D=|CX<ck9w|K#USo)32M3*p*|sILxTKfTae!9ru1tH|M)@q8BfTB})$B&>50nAFXfUtyNKuVulDvM{x85mpNQ4WW{@++|GtVvV~`>=@7Dz2gwWx9Eno^XNQIz#W@737ttkSOGe~qAhS-s4qAO(WO{2U@z3_#R~_ox@VB@Z^EF@!;Vv`W3AWBf_1=T3RSK50K$rw0@)Jf5{9;)=<17+3q*pS8)Ug(@;}X$W4p1BXDMQ?@dbjjYcyIKy+-0Za8j~5207s4${(2WSh}LGwE(@Tp7i0?x{=U2=VJH`xq>{^%MJ1!v(7^x5KVMD!7dz?{2cN2+7IKOz{EA8JSdzL)pskM8L1gi1S+L$MjHfn)^DWL6<8h8RXO*_yiJy<tH}(@48xKvzN`WpV2FUQn4`m#=d$?Jo?x+y6<NDB;@T1ROfN|bBu1hb)w(rX70wzZ9oQwGCV{0PV#%IDdqpUdWW@rchLKSuDqzBj_1qdpOp{)C`p(X0mUp_74h7cfz8I?m{K=wcTu3Nn!U-`OZuF$g1CIHgh`M6H>RIWBvfno#v`((+D}#g`K_lJ|6Pq?l1H4M3SE;>n9LUC<rIy7!w*&{;yvvL4I8Q0TjsJ-;ht95KIc{G~v26j&&6r7VN@fgNQ`w5dA6do{<RyMBa`Oz8Uo(?HG!(;`p4tr<!qsL;R0jwU5Y*;t7rLOjZF-=_w}E5!AmCD0`Uv3lJ;B>K-VG7ENx}E;B6uG6a+86cC%vuup7rf113qUwFfhZ7Di*QGGtd`k@Z(GFcYn^?^Al*cZ{e9#Y(TGoQ2YyP4v^F*B8syO5#cqU#UnZ6knX}zntIvE4$XB?Q%eSYHpB@0xuMzZ`EnWW9JB#wcgVOrm|J?-A}*&vl&f#&Fx#ysa4(@xDuV-9L04Dk<j<*;bF#^BWn(&!E&p>pg}D66m2Cl(4*HWGzuGZ<6g3ns8u1aiD@h!wO9fkTw|_tD9yh+l`91ne-y9)(nyKroQ`U%E%`<wt;OyIgM%NVB8$?Po06-a1gKmu-h{kGr&6L8qh89t+pbo%32Vdvi^esne%=>LeX^Tz+<8lZW?%Ne|4ywU~yEe&B@qTwS*1KiCObB!l5?6e9`|ucVMGb{OHd+Fn<HAZ8X}PJ^f-Zm1#j&S)b|=^lf`Ow%sr)vT=eMh}of;0hdpxjgv_!HkR%~2P<7olZ`iqC;Z$NkarAfo^*Y0d}WH1u!z0@<=2Wd|iGFTG_q&?7M<I!8sfR!vhJQ2-_yKmKrVcwEL4cpswL3FKWg-BRmSd6t)QBJqp0?GmD+hNr7M$W(@({-)&C-V9s5gBH!EnEIf1K9Mnpi<^TD{yK&58F=M3q*y^tWEcs-dWG!O(=wFU{{=!wx$Fyu*WWgOWyEX*;IHf7taRDddnunEn%62Wr{EAAxBc}mQ(JR7xNk-{+{OvM`Oq<Han{M!bUIHCxjVgvLQ(~ic}PTN9Dl9Y?Pt~etoE->}~cO=)NEtctJ8NhUHVmWR-^f1J_*a6wB{EDP)~Y<9`B9v&%=IS6O|Au8Gy4zMQQJDBmv|8mk{dVf&G)@p#gKUn=p~XXH@4I3;E_&QscBWE(QO{d)F)^NNV~u>{Wwh_dj;FmlJBH;-l%1*KMJg~t2jMR-E=tH*VdT+zCIm=KS>YwVtzO0t@|2jJo~plp^eIL^H@QxJ8x<I3oiG#s6|HR53_ykZ=J>zy^N%}}b(>8oVxZ6kdW#GZ}yT_Vn!rd6-;RuOQWRSI4QJ#qBBs%nl<<FU?x0}T-RJT5c{V!RhMfjWEplf}~kqfEq1oKF<x(KusMN>J4tOKYPcOU`;Y@VhT=Wyii@m=17NQRHMP4YyPU!vg(9f2&?a*{(@+LeHt4Y9K)ieRSPS&ev;|qSy+u8WhD^^}Mrcq4-EIHUIzs",563513),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
for _,q in ipairs({{"Airport",20230},{"Copter",47618},{"Guards",16821},{"Convoy",11461},{"Atlas",25206},{"Heist",44655},{"Showroom",20155},{"Yard",14136},{"Market",33938},{"Gang",35085},{"Perks",14514},{"Aurora",9288},{"Winter",15045},{"Armour",7314},{"Liberty",24394},{"Story",19570},{"Motors",24388},{"Region",57655},{"Dynamics",27658},{"Geometry",151880},{"Coachwork",28461},{"CoachMesh",16032},{"Peds",52607},{"Venues",15809},{"Midtown",100080},{"Shell",10074},{"Wreck",5982},{"Scenery",12130},{"Traffic",90051},{"Mix",24138},{"Display",29414},{"Force",31563},{"Cops",25333},{"Teller",19676},{"Life",49895},{"Hustle",20460},{"Shine",7097},{"Villa",38090},{"Estate",114361},{"Radio",14955},{"Guns",39183},{"Boom",14919},{"Lamps",6068},{"Roll",6068},{"Posts",3230},{"Dents",13927},{"Lock",13270},{"Ride",23753},{"Boutique",45994},{"Arms",92446},{"Skies",16472},{"Motion",13684},{"Photo",22362},{"Opening",3838},{"Moments",5081},{"Water",5644},{"Prompts",10854},{"Radar",10349},{"CabinData",56666},{"Cabin",46393},{"Chase",50296},{"Rivals",3109},{"Career",67473},{"Phone",67502},{"Rise",10341},{"Works",39053},{"Auction",20758},{"RoomsData",44402},{"Rooms",3190}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=all:sub(at,at+q[2]-1) at+=q[2] m.Parent=box MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
