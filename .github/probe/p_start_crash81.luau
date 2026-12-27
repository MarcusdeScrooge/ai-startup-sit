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
local all=buffer.tostring(E:DecompressBuffer(b85("D77#BpkoIh0MxYts?$|kRIrYQxDEWEe-*n^`bPcCCL}gHtW*SD+Rlr~;Rp2O!p$c)#RIC?B%>wJv#+>BNwj(qRrMvLxVV%;0spz&!iI=Mc6WC+h2C0h!t|%~r`nwk2WbVJ1)~KZY{DRm!7$pSIg^wU;<D9VOlulywhYF#Z|i5+TbW@MMcg7gq9lO}<Z7{OF@AmLycSoC-{#M<>u(694tU@K6A2}d_&`YmB$Or)N+Tu<lsYJ(L@kxUgqbu<854%7W4bVHP_^34t60S|gC!c@3D0AUmf5s*R?T9oYt^^bjLp=HzFM^z4I}T&w#(z|wQ$Du(wCaCmh_NWJMp!cM73*^vdXPgv`Z&_tj%h#*BE0-mWTC0f*${&>a@q1r940Z%OGIjgAogOLCyAxFaimUwbyxCdoScA$~0qb=U@H$vNWSuRHJkjwYct)9@2Yp{;Xj%YmBvAHA{9gO*Ndg)~Lo=+j~FDwqm=HHV>p)g!RoRre$oki)CLiI<bncee20zY1JBA{gd3h?yJ+<S*zGLcfQ=JuM;h{Z1wCd+xd8dbKN2eg%L_5NEpBa4lGb2QNlnegpvoPsf3aRN)<4nM17``vb0th_@GomX+$Xl115tBqag!B$At|l%PMwXq_z1n+bcw6(F++uPmS+=Z01@ml14Ey_76Y4uUQrEE!rcG_?U*#S+C8u+I+L76lN)nQWoNaog(Hev*6D%CB(H_oAT$Y)~xf@Hq#bUt8u2&R*N;JGv~ipV;a`5tm5o*RxQpK)1>86YAwy2$2$(zne^6DEL%&_f!9+VEZ_yxG+i)YGBQ&KhXw{C0|WKgW0>C2Bl&8nU}pXdYgX#{_czrh<Rz-;-k82M*S#evXFBt}EJX;{h5SBtFYUgqQrBx#Rhwy;PTD13G8k80FXAkb^i-mTg0E~lOfrq)*`h7t{=L4=HQcLn{(I|RTp!c2cI_r*itW{(Wmu+_@XgmPqqlWHu`-1gxTguX$@5GGYph+YEf~(1i{+wSM6~34&-Ogt5lN;_$j3RZ%fPd_kK*E{q4o}q-4`M?*H&qy#@ecCtav&j*Nwd9w~BwASF$(BZ@N+3JPw_)_s_=6VDH@gDB|N6(n)U{d4`#xn#k=#w(&Qjt_gjeG_r*p-+014GLcW;^3pTmyq*css6s9ha&fZ3sqWE6{I-yTi{8fBolU57d|N0SH^;-?*?bkwX77y&&PjpDV4${!364~?5x<Nr!RI8d^Ewr7A>ZrFQu`u`X~v?Ek8}=7`|RSY@toMi>HS*l;#svyuV%5mRl}<1Z5d?q^W*usVofc6s$FU`rqzyg57gJU^=Zxab*(vPTBfzGH`5y5i=`%g))Z0aOw%-1lFWD3$8RUS6nx)$-6l&aNhOBe26ofeO`Pk*2l4UFI8n`F3(+=Ftl51bnmApZmK<@EYSkEmL|R!WoXt~=xa!-+jXte7C^ApVh_gnYtF<|s(Ix4%IFa>rAzj#~Mm26i+}4RqjXk3GX?F3`oY^gs6t{H^>M8d2Ev?#qy)rv}_8+2B`}q2fLg}p*%^D6db#AIpcUN_IX?cqKLOrxVO<|v^iR8Y{^W1lS<VinzQKi{DQI6e*zeeTRaBfy6+{b0-b+!{y-<&l?rwV)bI2DEkjZY6bUbo0jr3neA4xF8F`|J+9m|~d<u4L_2Fih8+xnM3DzF=fB+Rf~(BKj4K1*0({y1Cv*UKBSk<UP*EP4}PeJ$&psBi`19eB3h3Pw2z!3?lbJzRC^zxZxdsgnu*4ST@IZc#D)2RdHU|v4lM{cAJNa@#EpfVOD!IhFsHOC?VOE$=f#Fn@nUiNs)WH$k#o_!X-lk<1ZRAFy2Cj2FGK-P{C+qWWIyO##;dKoX)|~_&n@FARhh*cHu^R{@FsRuXp3-3vs3|42?VtEoeXq2$XoQcTl|aQ(JSTI@gN9V0b#sQ@w9Q5LM%vk!NErWMGu6ph5~FD5)^L2vRVqkirV{03|pWfz4BA8Bc4qOlJ(k7Sqsx!?Hm`NT=bO{;gmIBv@etDOiC4O0=NF0uD+{kAji|O0b}Wf)togwd-}oHq$1}uFbU8JZY$8U@~ys=i55|`4TFH1E`?X0tJ+CfB{OVP;x<Oia-e!Oe|1ANdzSoN+p=)0ZJI4L<c2OC`~JrCKQxbD5ao8f>H-1DlmC0_007e@y=Ms*INvA+!l6W$bO5r=JR&r;&&nVl$|_m(9o!G;NIAc9tewl*pW;=^Z)bzyYiOr0CtP4<fQVcAoc?UxgQpg`T=&}#imT8)GT@{%0*XYe03GowBm}x$B?EA$FcGxPkFp;g!*dkty;UQ78sB+J+IUnc4_S*o0QOn>55^OMQD>`hCjpC%g~i!Yq2{m#@1Sz(&bELXrc24Rut3P|G%X4hTT?6Y0Y2R4J@opFU=S9;_HcBwsT)(%wC8_Zcj*4<Ud@ZDI!PiMK+pg(!;T$6FZTwrjS)F#g?JU^1+!%EN5LY3#B^IHdactjBl1*n`x#!R&D--IvLjbKa4(>YcVK>>W#%N%@>SJgUK+MmM;&ntu;TP{(akPN^{n#R<*_U2F}mdr#9rCje`@;={#@ycxN+;9h|`ZA$~@lvq3phaojei#ul+T-X7U-zR>0#*g5ER<I`{RA{)v6Y?0#}I&V`cb_1F5tn~4vH%r+<*WNUmX{}hj_P)ldy+W1FSZ4ZKotHK#R)`X!;E64X>lJ!hiM9_HskI2vYA41W;)t>uRfv;+LSFBH*-81j35T;m1H<g*q$nsVxNZ|^!i*U{*t_>!_Z=77B-gR<`JID{^b8&^gi*0Ux(^=84Hv&|ZsRs~jY*Lnio80pSCwUZ8;}oiGkGW*&r$*IEduO_JOfo##Ec41%4*w)`~rRn=Q*7I;>M(~Q$Cf!XlxD-L1;SMn~)MmE{c^)hlVkesgT<S2XY?rjgecZ*c=|B<YKj@)`Gal4)kog<?W?nv1~EqI|jJ##CaX#vsswq*E6zyt@wuhbQcYt!oa~b6zknxL|X=mit<+6L_C`fgJW_T-u4N*2C(nU44HHx3w*P2!q7&Dh>Kazx<!$HA;#V`rZ;&Kd<sLC|5XQ4$i0zea&Qo<+}q5n=iE9Qqlj5}bWlFb4O%9nkcSAs!D<Y*i6iT__TpT1j<Jh$94bIC@Kih8HX8(k36E7jwntuVk*i6&SWCrd3<D!yo2iz|1>=&9Ul-ZJ?jy2!I%BtmBbyM8X<i3I9`f;x#+-WUjvzLjNVlO#ws<|x^$eSi!`U9ov*s*w@6A@~YGSp`S?kPVjb&P`OUV<RrLCS?Xx*B3sA+d%)mE(KOLf**(^hMmVV!+n>x9H8Uu9uSIhC9iutx7i%CLn630n&(ni!6Xg->?IFQeMkSku?qS~Ur0YOlSzezqE4iK~gXmy9+^SgzZeVD~E+S(D<E=oZ1x=4JI>TCw%M)pXWhwbeAMT5DFbREjM|ueIpC7sXf0cKrB<i)<XUO2xn!*kX5I$kEt&TL?5QRJ$WNukjYDkMl5O=B#4(>WlAdJ29=8rd2M~6hbKjBa|qcbG;Lr*24DEI$N79t{29a)*G^cRO?QJ_>d(SHghpZs=uG-4Y5a$Ye*~^%NC4X*;jil_`!%02P&nodVL3K8n%|^6Dm+AP!geoTr0E@CS2gs5f~UjaYaVI0-#W$2mys#|7vebs=oTZhA&M?I={}D%#!7-V!>ESb=5LEk>x8-TI+?Z8o*U!STGigMMSGsGdsC(>zZs`Fw4alI%6lYf2r-PlyvhJV_<Z2bXZ+SN)Hc@PT0LX-_!Y!`mXaOeDfz6IhXvI;~cD?ZsZ)vWr?iwD>g|q@cOxC5Z~aU$SINI<_81^q!33QhB$_Mn+{`=g3?kW9{|Ne=xV9Pd3UhR>q@atHe$!U#tUiawBPDUnI8(}d7%!-*n8M14&i3mHq#7Enoiix$<~cIT;qb+4en_|{nB^eVDEi~!l(P|K=D7JkA+Z)*KL_rYF4qXq3yMw?_j_cY~1+9q*m&eTz-C5am7%QePP1}3>zLD|A8YiWuDd8Z6kGaTxEmPfuV}UI^Rk0T(x>EJS)axHRhhiUIcT4NkCUc00AZPV=d(C$jAsqfecV1(}?6DkMm_vyhF}G)P+nEtGCkn_4P|k+xB9yXgjmN^I}Y9Q+rzTi+YE0bzWPFrgLqYty<UXYgK>A?2?c1m01s}I@q^1o4UTOS!UU8P@|Z|Gf!DY%X_y;Up{`e?sCyrYdO=)T2+<Sx>Ri`E))=jD;Hm~`E?^o(+Qi0gmhA4K81i1C1`*Os1zQsLJKg3fmUe7>ib!q7quBimg~eAn^`=$5JWd*Xt2TAAZpYqV&@J+mkhdP#4l{9%y1Gzmg$Ygjmcpo>LG~M5%+uuP5<pdj9@m$eGx}oM`Y(e8wY_vAke3eW5?JX5C{YU^$ur4Wx(Z#+8gBmece(ay-^HlC?0~4pE;AKJ{>fPTS$TlApl`2@%S+7<X#<f$`hk-*6zZumBM{R*YQ*oY{@O$&^apJRvrgMu2Hh-Ox{L>nIjIb%S<qo;%6JhZ8O?5HW*4z38k^YJ^!hE8I)&|qd0w@_nOzdvI8l$nwT7VJ4lbq&|rcOdeY@_eV8FAl=P}#YcsyA7ilD#oTnzb_eI^-$i3z{9DQLyqM7yK0$(32MA=#wqwKO6m5{cGWNR>;7L#*Hi+LrDDo*$v_#Zj3lu*sfO6+_5(cT{tDRO|H1{E7ngbh@{10qZhcrXGA7@+fWAvbL=NZ1<9{vx(TXY@9nLGPii`RW_-h@%JbgAxcKknmtby*NJ>BM+IQPshxSq$WUt4yG9b5+x9nLZE@kgc1czC`}@ayl(?Ip(c9*@*y?tM<LDFLr&ry!i|3&hLNZFd}iFljazislFED=I2(EoEu#dHbz+==Kp+l+=yx1Ro$!I5PM9P>acaWg1H>qH9=MH&TjI%87Rcr{zRpxp6qNz^!9Tq-H#|CigJAG6c{J36^kH7TgLVhE2#~Bm-w1NpbHn=Z{}jICID$O&+vX{8qXL|CaZ(l3oLq;&M+wJ~>}p{#w)Mi<y_c>JVy~pzHh*)!bw>JEa?bf+e?IMwt5&r|z_BxDXMZETvpai+-~<AGaC!)aU`4VwsF9ZmKMgk2$Tdhx1oPn<BmX#vAqQV$ZuW=Q*jP!el`Z6GgsU}j6kBJde6|INB$}G7+T-SNG{5~PgnN=idN~@s6p6l%`$GW$WKM7s9|E|zi7Ein+9s+Es28iwW>aFtZ9II6b1kRNi2!gD0T3ssYL09puG<#VxAzy?5*&@)kKNaCI_{f38|3rx;W9=Vt?CWb`6bn|x{Wf^4qGFm!U3b9^}b-iT&DY36ymO}_I0*nA9-r_R%aQ>_I#WRw~*H;uDM>4jcc?@Z5?r@zhYqre)yM^Xie{Zdp&U!b~ay<F(ujdVvoi!O>uVZ*F`SW`4XJj49hewhI$9g*p8g;alU4?{-yRYi!YKrij?NMEo5LUm1-*$4O=oyGng!cFB!!YS1$MU4Hq$0)7nJ>SXQwX4w!H&_`<;iECvCCWvoTWGNnjlp!5M&YY80C%!Q&r355_!GOOL3X&AG&YK*JZ8fIy&H(#w{*kannYSr~#tg);!5~>8HQv@Xjs8BLN2>~TOF!}#{R;ePoxwKhd*XL=sdv~_i=HKT1t#x1CTDv{G=ARlXTSEb$0;KtkvOs==4>5$};+zx!sNaD4Iw84<imEgrF{DCPJggYI+#se3oM2xqu8ABsh^ot}&TVmVdz$9nB1TY|ofMg;B~FlF0tZSIBupHI;z>+&aKZ^AI2RPn5<{Dwk@PL-9XD%-9hY+lJnvOi9d>S^Wlla9wzJyO;%P5JC}H{wDW8g#95r22Cx>E>5W)z0^AL_-$k*m`QwLtM123#r*JXFUz--3u6erTdcfPYPNijwJ-MQc+oQ0jh7uVQ(bs5EQ+mMjDr0+oq`GSNCgunyS2_EcmazY>fOi3}`WkM(sPACBd4wR<XfCmx)p-)0Wz8ymK4u_}2Px#49%P1GdHp?)kfuaAnd)3ERTPp8FZMGQ04o+ERs7wnW_Q=PHUByY8$z&A&Nh1*v5C{bNzB|d5q|t+n6}(;+AMxD5LXk4$9L~urI~#BNN=Sacl%H<z5UfD#f(T$hi4%k!1cDT}K`N{FwjMIOv;g|uOFp0PT~5#z!F3?e$ZmkIXiAU>aPx0okYKg>Mq+683hW`rFVojM-Z-VKLU4Pd7g+?rT-&>BfEsuhbyO}1a+#j0vMO;CYD^y6vlu#Fa(mR_z;%8lbcfzkDss`ZH}_#m_KzFMmR43=WaD0Db3c*Qnlz<zUlVRypWe-$VcdHH+8}+pHps_)d<}hoUemi>GtAz7TL{O<=y;kbq3`N=TPMfudLb>YDC8wODoeq~kk>^`MQZcu9xEce>+qiMQxTf%yp<)zYP5;-g4azZ@)PPfp5bK$gKg#n7&JI63P|AqB`#Ct1S}}Q#^ix|X{{AU(sC^cTy3snXa)3s^gfk>1YSUWmOZAnUUlF3S`*4RyVqkGc1wpTv&4@z?OJ_``uucr8jaRy`WUL%snKXO7+)X9aT>>Q{5l7Jo*Fash24@tcjr{{w+`rywij&=zSMGN!Cqdf9zP7#;f9g(uzw*L8{dYJQ=2a2VPDuDINuTf-$Drdy1yVPZJpD8mM<@kh0#g5?7TMK*?3wqR|?%0`>E9U(k`lPVTBv~gft#gzLaf=tiJfFYs-;EHHD;H=qrD|EUw)#>aaCRhRupHY0Wmp4YD{7qHy+4KvL$J$?BhDDIyZ*dJ=~s;!rl|rMO9)7j68KBD?cLnIcIfGT9%Esy%v<I4Kn<;<cj4tFrp0+iKGSoE~2MPX+SPgLd&A9v+xwAwgSe3)c{q#|Mz}zQGW-BF3%r^^oU0-gz)Ifj}M|uxSxeG_W4rpm0w)50b|m`Hn5E(5fiahKJ5k@lEv-d8B^fLHh6#FDddislVtsn-?vtiw=_aq8~@j*~I@UrSl43qc0E-;^~hSk!z*}YFk`*;=C+8OyNsQ^kC_mYL69Xdhh^t9`W;`KHP?eNm)1>UW4oUw|zeQH|0KLb<r6@-f=ol6vOdC#s(KR4DQ2qHeqFMaev;^w@&xEiEG$AXnIwP&3iE!k93WPsae$~$=;xL^6$d+C7EP{T?QH?n<HZ*B&Gbiyfdp8lb+gwV@eJ9R&#2qJ$Bwi*J)ujIxXz16SW#guG$_7%@)NK17`@Fvz?c|AxqS3l&o4(f2D9+MWJMRTJ}y^DWt9Q@>F$BCKV_`BC<o>6JhDR@K8&smg3nHDY1G<J1Iuay4X_{(y_9Hl-+fey*V3jleq#zj-g^3VQea(t$rKyZINoL@zt_=v8UMQt5IDsYHdcfTQ~nk5z0djF7jne5fKrQjq@OW({&L|-^bTdUQ_ClJ2djc+#2Ug(y!aMa$dA*OKMNm$$dF)0i439lv3=KJ?qQ>000001mi#$Bp{Uv#ZviT*xU!yWsK4Y&ZLuA5`-a^G6p$g$iTn=00e*l06;f{oDP-I3Q*lTbVVw|wtB3g)L2m|{yUBL5C3F|ovt5YJnj>^&wX7)(O)uJ1merWunGmVv~&{v0JqDQJ4jpBvB%x@6{k*>W8JT+YwnO~4P*3HBHg~<<4d%5KF?V!8!nnH+YT`HZGlVSxaUv}A0tlq5gu2*i%RfAGxaU%3e4dv0^{Ke@qC0^{EWr%d@)x>s~(E}G#F|5uzVtbL@|@pegt#)%hzPRk~z%$s%**fy?|A{mX}f;__xN$+*M)Rn95Q@X?Z}B7N@-qF2si3lLMjwM66=f9cWS$0iYNT{5DQPlb-)rE?V0Ur+z;_nHjIs5M{3i;`4h;8y(a~p`VWKt+xRwo7?dmy!GFN@H-J7<PJ!;DhTuXGVYe6hb%^@13lhxub+&>e0i3vT`TP%eOhglS-?xejm$4Z47?36<;ogz2}zE_4Yvu)J)v}G6_Qlh(d|w`3+%}<2s+wu1K|ye)w})2w%j`y`6fu&hfYtsEcstsQt4s#acl>3vaYUr+zc7=3lOOv7MaJkoHjqB<HDQaP<P$Aeb=MZRILL;5Kz$85d#u7a_+N7eHuf50CWY^@=?s)ZMZ0+i&uZ|Gd<Z2y!>FSz<RKNp_eD9&+ylU6+a%n;h@y37fGh~`<PjLZw|ySL-k*W*!RsaPu0#NjrTz%>dkdE`#g^JYUVv{a%I%+CpcHz%G4VAxL`Mz8gO$9(U(hqn9c#31+<MP8+fw_YA3wZj#d=pS_UQ4Ip+bDwLSIpucajW%-(MH8}UAq%e<M;I1eyx?}dS*E{vh`xb=Z-aOcZ&sq5UPuy3E62(m4<D6f#e`4EX*HS}|Q<gY}X7=bbK-xBOMSo3gRYw~(iNqQkauIarGr1-g8M2>UKI!G&Ip(dQ3ZUsPEl`c%+R3OgxFLb3m8|TtUCgar(DAt%up%j6NVZSi%7%w9*+7#Te>gCGOJV$C81ZUHKgZ9HBIf3nfh?t`1wB7|nP1Q+wc$A>z^wy3KYD~D|+;l$;Ro%Oi{e|Asamy*>$C^VArzrh7+MhTf5s_gsJcgP?_#S_SNDN(T$RK02ica}XS3IR5ELCZNI&7YInRqM<1EI}#!6PD};84g;i?)^)H9A|d5j{8Z!buZ~QbyLWP<grV(ikP>rn7V5u7T62S74Qq6@)l{#q~<ANKU8hp-C>4K8?^=%F_{rGF8GAY{SbX{GJpua?IAKqJx(g0O+|;K0smZ@^ov%YnjUz=izy=ncjVWF}aCD9>{aEwlM-Ri$0Q$_EW29{hr&Bc3s6Rxrl+*sBdYtg!-EJA^4{c!C>I7`1A7Xm7GK6PN`|p+sPXVOqP*k%aZrQMI;+Wlmpckj%`}>+)GGiCJN9ejJh*iiAg>bIgSwf!BqmDI+$~9>7%G6x=OQ?eZw+yA2MmeUMtWX_~#?q+vs6;TFDi6OZyy(4ZU+f*s(|S&}4ZoCYNhpvpmLT9|O@x)x>y;SZO5>NdZ`qmnqbp-VDC!V~NX_Q{#T#odcOZx?XdWU^nkQFUUi1k7`q;l=qyKFk6&PU}lbQ+NW}B(M%o50&#kT{Z$tHqW}*z8P1{|(517el>VE;>a8i9+FWU<B~>qxfXEC;0}fh!wEST6paZ`QJ7G0!lmbf{%!kQ@gOG28lByx_rw~@fGs*FRFUqYdWpe8N9f-i=XcMKKF5W`kJfdJi>EC~#sX<Lss1KkeoYS5Q*FS@T-7p0`7r^~T;^1`t_hg}!ZN^VsO$5!ge{FLp$C6XyJPZ>9XS}KeKTzvqad*7m=+Pg1ViPc(&(3;nxk&AK<Q$L&{hY^Pl3a_JM@*qD5x~MCB@3>EDovF<J-8zPMAC^VL&;wf0WNZEkb#s}*G60_^{N`{A4)ByuK|U#xwjoKPpS$q_f4{=Zp^WpK@T_VmkqyW&etW8#TO9M!}HzE^{Y6nE!YBa$T!}EY@v(vv5gj%4D--X23elswhL@QP^8XY2Y^k+Xz(WgC~v}XK7JTGEHFy+TDQZP38;%&4Gy!~bwP>1)#m_G5g`GDHU}A;fIsaRNNt&>vaw^7Dym(Y6}xCK{mC_i=n39}3y#6y^q>4XDyW*R(t8zsNPQCkT?pEZ{f)cN-7Wz(FX~QN2%m>YoMzN;4H5=a1kmwvaSoz7P3mS~r(%GKlv0BixjEBv9~mmDUC}_{elxz@U1gNBe&KWkyNbat-TV6p8iaDXl`^I{9I9E3J-|3O+O}sF)+i<{fX^20qH>c(W{+bOSPvNC`u$6nDL|_E7F*md?AsF(Ng65Wz|#TN)dEoaOziq>;=0~^3*yN_HTLeFv|m#buXG-{J-Y{hlw#Y+Eo|yFfL3Byp;Yl5fXaJpw;|!!e5ktiU{#f1@_?(X9|ax7OnXmusYyb1>r6}A*EVakNnF=<Vc!l+`fL?>1F>Qt{EaG*A~uZZB&k^-RuxLosijiBMlC8WC3fsla&a~$fcZl*KsA`a`LG%a1Edd&D)FYMdG`SA0he5S28qc9mR@&auWgr924B*>jWX7W9~2HisMN^zPlR;qPdNNft+4Q$o4(B~GMUTA%O5=aBx;6z+$QCrEaSx!6FRQmAz&tzeEscDvp=h1<O{1dRt1O^osUDy74;pEIt0*~Kl3yoC%9s<z0Bl{CyB!XN0-NE#>#e9@mTXwd`Lv|@!AcW`KF7hVdqoyISzw*6naN3Xz1TlQ79V;L_Zug%~Pa;gf2;mlFTt~|GhB2{JjX@YkV$(@ZRa0mguqxJg)vs<S|2Y;Mn?6EINzFt#<U(#nQ4lMB|+)NYt16>qH=Gsn&Vah}hy$7mXNPOGPnz%;OB$OKidf%YMngx!sDNk;M4xow3X5Wct(D;~V+lfSj$R@ppL%(t(heW!LGbqAM!1p|`$cot;eII-p(GSLnXu`T=4c)EWwC*r~VR{d$mtIC>ChZM`SW;kw>1#7Bt&Hq(N6N|z^RH768~DUXz6Plw6fuBumW<tZWWvoW@}KdsKaDsLBA^^mgKhsBe2ub@Qnq%jSV!3QP3?6in-yF`VC=Ho{LUwUwu3BT3S=!Ghp*5Es_cJE9v6duJb`DhNNyM$4b`74;P@Wr&SIbCQY^Wz^2XQ3pAl5F>>ttqd)7RCQ%#T1zXBUsM21i1(duRX$PGk3eI;--Ifyz5j`Ln5Oz0X6!CT2w#LUl9A1m|4S7NHiH9siXqmW_aTL->&Ib+PGV-U*)~9E{C;qSyr|A_+B$-KjS+92|#|qpD1Sy^Pa|<*PYR#b1b1<ebR|FZX{kuyM#{XHHxHrMT;bCOD|F(I^m42z@{n`xNd8@E;<f)4R3v0q|U-@sfp|GjiVlvTKvjc>XGQH;d#W~U5>Y<c5myY#}ix!i9)zlB9<pD4_y)q#gCL6#2$|T39QWcDgpk1W$%i}+){<CQ>1kIY`rX^3Rq$SR9}<0ce4E_(6|#=MZ!vHl5Nl&0LDmq_W7_jv&uYDW)VfS=E*H^0IpoF_6XX`WIT$IZDuUbp}z%amipZ>f&~JhRiIi{7NP75@NcJ0z%9Jls4ELk=H9!Kt`f$9_33mvo7pQIu<UvhD&g(BnT#ebkd&fs>t+rMr&al(Hl*yT-4R}`@VLS>uPZT-1wGYGZxZG(Ty_(o*hWg;_|2v^#PeF+s=z8?ZXjsAb0&Ekj8KSYbo?_?5%tq0;#&f~KV1=kW8XN(TdsLfy(yc)bdHj*!4`3pAhj9)la9lX1HEbl<$l<o7sWXmzMi$EO$e$|d-djbWPq^l(3rGT{{}haSf^X9)VS}pslGwnoR3q~9c4ycPebi((4#`}t3d_a=gN33^)Gs7vW;dh9Y&P)t*Gv`-@ciw#Y-sOlFS9+bgcLk(@A`K6lBY&dw2k_!*G%J%*#OqYV2PB{;vWh_#Kw}Tv%Y2RN*oij%gjtKU7S6x!~?6$w!E@I%Z2}6u9FXjDckT@#`bg0#Z{<#Zqm~wE`&gve9+%N+ncW`K;*FH1vUYu)x`F`4u!+mfvO;rOXAq3B3@F<*bhNU8Cs+1Mi%Bc*qH^F6R<Vs4+gMpgo`uhLfdk`mUU6_5n?R9y$hdV;czH5c4VuT_-6mBMX<*Cx(}GN*Z}KHP2&D+l#2lt0T*DC-KsNPzpmmVO1%!=_;sPeB)KhnBQK<3?KnQ{lmJQUCY&Z2u<w44Q$hosFl<B1(UUZnp7d0!@#bKgUEf|Vy@w<ufn3A8dwG+mR5PGPKr&W2KxS}$R<iO`XfTATw9HdRYoI;S)}1zhml|G_z&nF+i$OublE4oFZ4lO9*&m;5aQwEr7EpBM;wjMf`-(w-W2fB24+!$GtLKwmP9@&XC1}$bpnw%sJxs6Ihh}OLDQ<V?MCRo2T2n}uvl!NS8K_O%Uj`CmNOl-N6P^9^EUP&bbJnceeq*yq46AJIsGw((Bz-{nin?z|NKYS%NGlP1gVg(+8TeCtDJ}yBpaZ?TIBpRi+;*Y8|*)+EpH?^?EsrXbpdfhZzSgIEQ6-rt^a#`*TH+;i<K^A@Y}DDQI6+LO?%;kIRI^qU*5V)MBuF+rRrTG5ZgC-CsrWs0Wx*@LED1eFLyxOUXnk`?ubE*U^f+woD4OIG-@Umb~L?Wf(RD8r5&RpB(zb`w8^GB@yKRVAIG02Hl1V#fn9Ku{A+9k0Tf#5QpE^Jj>eY=o%8pC1PFL=b2P17Xe0=swapb2y>J4W)J9V<;W_k1Dvy@n?L+>23OgMgLk5w1NDUVxqCF)PCS}#X|7M38CqHz+6cj)FHy>qD_ww0v_bo)lON5o!tt8qZ8wBp70J1XYiG&#_|LF~z$_Y=m+Od>6kXLxhWgr9eiqF|%AIoE!s<w_dAW+q@k^ZA$kSeb)8-45M;Ik5b?m6%}W~EaSc0!}VCkbHUG<<LY3#%!?y<`*58`ga5-U_PaPnz_GQ!UW$!AizIs2oyr)9J#q>q*JC!677$BwV`fWS4sjPgbD-==fa5Q@32H1(MX<Cg(L;n-F58ACZiT_<1i$TgZHUv78)CvZ%~vBLLJ`u1G*~CrKe#<Qxdn1)bm<M9J|ArNS?vG;vyKD<z$gwlzvS0DQ%y+j$J;IHOZ|Xqhr*Koqr#zMQE@D!$jLjr@YCLKH_<o58hb+}U19gIINc?i8U^2^+a1&_PFV;&fq&Q48{eU`hUs$~jITqlMfCGB9NAOj|%m#%E1P(y2>&2Z|V{C7MGMOTfY$wo~Sy&AxZvIdTZ=jwD_MN26PjU9<7HG~N4lEu=fW16+umBuzxMjt*xpqFgBWhO)#Re+bR4?t$Kj-P(-s0fDAQer1yfyxjQ|L;`DDNi9V8oARY;rmlE0_lGK0j^>U-C|Q;M3$Z*@b}xI9pB|N`75uo=t~DSyJIEn$UkJ)WBs3vCW%E|d$blUJJ=jPGdy&>IC;e-_QgW^cygB>DP(%#TQ<fu7`7Yt#-bH|pP(r89iu5I$lmNa$;R|S{`r5xK&gh<!3{g)8oWJBfgEUWYxn?|gIli^nstjvhvxJ6AOXGw1QMFN;Q~)oDJC|?A<9y&+{5kcg)J67=aLvX8`M^0JAT#htCK3Rw;&T-iJ?fLnJ$YOtN=G5+b>^);$KZEc3WPZYW_a=eVt{>q11Ym{`x#UVnu(!^>h-qL(OM<UJTgvlk@v+h$X`hEf?;G3Z*6X<&J|zl)e!9el-d64%#>*1^)d))wE%6~W+D>Am7?qzc3VSjw2V*lt5^*jR(^#~`I(Vx%kfy60yE`U_0epFSp+znLtrcwFe*~u1dHm@Tz4YtyoiQcV2e0xH|D-PwD?N9s%FN8BmUj%23&zafI7+V$~=O-{)@DoxnT~c10*(3d|PNrV`Ik_vD>?C99c0c>gKdGi3n3H^;=SLdxmzhcpidKwR$vp0U<rRiQ=<cF=u1H$N*xUJMRg*(i+yn-*8|ZS}o!^bY#Ecnotkot}yd#Dq%&NT|K;kF*Xu8`U61Zjs4x5Py7{7sAbTNSon~JG^ejwrC#GWixOY8B;4p-yqR?&y+$){T8AZh?Cjb=6d#zat#FuJN_TLtKqv5#QFjiEpo5G`I;^V6(|?ICrDzjUR{a&Fj^l#d#eF)d^_1!<r8jUVQpQ;}IXGnr?vvCcr^ERE*5dbM>{GGP)n!Nt)zHHWLKC0y!5gEr1l5gG1`k?NGTzU(U=gqxMpG}cl=@|_72?RWBc@8J%?t()PLD0z@r2=*ZT4AV`IH7uhu)uF7(`p)l6bsLgOHXEk(THUF?_8fi5D}(aDZoOE`150F99LBfNFgKbV^c{z?CFOV8wZ}tA$3JzFh9ni0orDE|e32L@NY^q?>bof9!lB2jv5BeHrIlL$IjV-sfFCnx@3IZ6R3!f-%MyG%U>NVB||<`R!I~ALSMcoWF^GLu1G~xjY{t)urzrw090gJz4MtCkvBGPZQssn-(_~!Q>~ZxL*)%AUJ<kB#|-C{J8yO<?ZGSTipu*^RC3sB)7b0=lCl6vWg5;lXN09b)s2SG$t1iw9Ic1)I|tvvj(aVuDbY3iOmZ+%xj_^&kX6LK%{9juPE;%jU$JqIFC-d>6v_ZDQ1}?i$|COvdI*`ll652bjw6KouZ8OP#Ffl%3)TtK3I$vVOS#ENyBfVjq}Psjz}PO??k6lK{Q1(lL|AkAk-aYd}m3iT@Fc5{V^Vag~e#gbVM|1?5wl{4Kn<3(WCG*#R9gn^T?L;<lbc(0jNF?Tis0=XJO^xUyhrY!mKP*$*(G*(PJ9H#0V1TorDKym~8ss;$VPs=+*khlYNsk$IDFyxKMb2G>CuKB{;&c5xm68317Cgd<;?VO5dSF3w+{3{^v-Z1A_;4l!1jh0^230iCm+`f8Aj_t*jRBJ;Mh!-cuqPy$_lxnHxQ|ckg#jo_{k8?FH_!KE}1Z?-GcQcM?0rBB)e_7kHfTU&84T{;UcU98kCj61I8N3K67)gUSj{Iall70-=e`2q34;WU|)`!)UOtnCo;dL;q%wHojP2f18-iX^jSnWs4b3#@+e!$j59?@nC)Nl)KUdB8yNe8iwjH!`r=#3@CyT<q&BmwK9|n;M#<py;?MjL83zp69^I)Ji+(@#duIeZzGmBA#<h^n8gjOR8o7fw1A=#I>kKaa*ayl(IGGhEHaAzGbgsRxG=bdQ_b|c&xUb5mk8V>KLf770KMDV`D%n`=-yzOEfoF=S}PE+nga-#I4<&|2rMSTZAZN&ih1cSn6B90u5GWZoC%D%uA>KyW<|c1<|f3NpZtyC#^4C1Ss$zQcLAjoFu%sDffuLUf>J6zx2*LZyFDwWi;*xyJ7v=WL?<nHou*OdbXEu}b&a^%t{w=V&!2FPS$D(a0J+Dsn!@?Zq3cexXnN0ryz{zjHoMJ`yV(3V+@FVd7GI3kRSK1&Q{4p(H(QbI?#gLX{o^)hc;JHEg;4iOx6wmhP6Fkq4njThC>A}0jHjSRIHit@XZqHBgN=u0QN$lxVLV5mMJoDADMlyxeB1y)vUw>OfrwV^20rk>g!FexG7}X)l76%@XHe`ik7I6&rbbyIxdn5bXnDCn7!6?IVUKiwJEA_8yH~>Dd68eISk4<E@J9n>g}MTIzi$vM$UqQy?1@-r4^h-F<3b`s#HAZ_6T5fsZn2fG0mXY+T?(T?6(6{x`$$=DjvEm{ne56c5!1lXQ~zF~Qumr2h`E)Ver`8EpP<eHmFoR6g<w>!uk%JoGY7r!MC5OMpxI0ZGLo<Uf|b#dA$l*@X;*6vw$=3hI5*-Shx-*)zl%B0j$Z>Q5rqBSkMTtjr1ukNN79yJ3NZLoR#1?WoH@gohkwI3UOq6233D$>=Ap~w74#&QR*8>tnDY-9(_MO{Y^)foo<YRQE--{<XfZvHCv%n^RgZ`&;1y$@B(oyU2O7mrxrO=H5%Nr<q~{te{~$G<^MvaZP7U83=2-$vz-J}+&KxDM+fR~XX?C?`IWq)vpH$}y&8wC`_%IoVE(7v#01f-(7=7=~AQj;_LO0@W+;N4@*bS+U#pV@t)V?c2ifIiT)Q3%5_iptdTUT1Wm%*=E*x1;MMZf=Q;%uDR8l%}W#Ww5J9@)9a$D9CgB>VV;d@p4VfzL@^8w4Z{u(2Q6o^dWG85vXxk___gN>Gynz1{4RfU5uu&gvTX`milIpmdp=<532{C^MzjM?>gwezlPb@`4WVLS|o+dP?pkh|ZhO)5cIXQv1NYMcmya=9#9WQw5?#9aT&H&F5VPPZSHDeT>-n1k}x3IK|QwD6o0gu*_~X2s@2lQ!mR!VU8J<x#L^wcY%_wg`B1ny>p<aqI_cwe5+K`G6)oQ=j(vDCI9Cvs*aCZAExEqHj32^;OZRqx4z3!hKKIl^%ojyIEEvN`3N{LYYT^2$TtklsPIgO%b$QLtMn&!%*INhB(<{1=nIY19Q#SF3k1JfEI#h3W_a=DQPu9NuHnVr(A7TM(j(p{Bt6$O8>F*}DDhXlwO}zrmm3R#fG20>9cFmkumufG&kyc2Fk%Yz#z>e8LidCKoEvLWs-(-bn+wn~&<mhH&5=uL=)$T3Q3Vm=R4O71&6_ZiFtNAN?w_Lx!k_Wl`lSi#wk(km$yVeW)Eh!X2n=A@QU4zkzGgp*nb9D=wxm#}Rc;`x1uQV-H2<0gZ-y9r$POwXMr690PFn6PEXizW;NAhMU}=K7JaL?qTiG8|%rJfWe-B8I?=Z;Aq>PDm8p%Q8FX2m0V}{RKw=*onXQCaLD?0%R2V+Acgye-(!;+rBrb)%N!2+cu<xsER4kFc=k~oNF+X(P!)R8%ZDIAuPD6-)v!cV-KmU?OfP)!dB*i=ESGY4pn!a1bMXQjD)VJBewOIEDLMjeF4DC7d~TuUm;^r~FI&Cf@lU}Kb_Cchu>p{PDzVT(!Wq?7iASoR+&o6vgIz6l45NIBOx`&ht(gmk(11RNvt`Quy6g;qfww`lFESkC|fNR8ndP2yOR-%680ta=q<>0v;g+df8W&CVuq0BG;ODe7f_5VKUB(vo$GQx9rG7ZJK#vYBaJ9v&bU&Bdg;ZxW84NTrg!-q%->s-VY1=0=ynCgtv7sf}fuFb%Mab5Vj+O*$rsXA~5E-2Y}kth=1*ak&BpQ2+w0tfN5}7x<<4RK>AY>k`B%T6~v>C8G1bUMgi=CsPCO%rtbImpKsZ)gBGcZhlxhvSh(k5NR-gXEP@_9*Ph3?Jd={1^ZTLh#O5lQTs%Zbp4|{4W&O=dqk|(%IE2Pms|+)nV@v6|DNQ)Nr{(Hn0W7RB8l26)e;{R6lWoSBopr&R;`>$!X7MnQgGI3sMhG3aA$4M!QYw*vZKeMwH9Su0O=}oC1oG|X&_%+ByIT#jJo>;Dr;@<@TZhE__Ks;rW;~vTmkt6*Ueb8+WKm|a4iC`Rv<FIL1YrNJwE?h09lYY<6_Kl-Wm0)p&yhdv~+?*!q@p>Df@-7M+em6Er_#^7zU04iB`M?(y-X|1#!c0e5svFnDFfD=hW}`mcX#3)T-_Z&iXCkc}Br#T#ury@E|1-VU!pyCeYR(dP$^b1=upCb|sEc$D5xvGIy=eksq7o=3&7qE$+mXcph2ovl6LUc<x5B7HzHW7rWLnsz8uV072<QtaF^uy$|~MwL4q7GdRqP6J*@&pcCkn<OI4mCs2tJCL2f7>471#I-fN|?|9$=fl<5^i4Dc|PCH<bTmybYhh*J1AalGHI?W8C(|WNJs|cTwlH+OK=D;(1N|)GSz>8Q@F)+KwH`aQw{#d=_p({mRDL8SNdb4iUY4*O55>l8ZTpH0ls%(Dd0eSVpj1jKt$hrWa->%ZQ@AQE;m?o|QwUdN4(;`4jBSIladT3hk-%GdX8k8FY<;vOV*zTb;jd)N7K4sdS5*Fp5v$@yyb}cRn{(6M7HN5d+pLE&*RC7DE<dG)_DLD)BiDH0Q$d6!Q(&SHn0r;Tx^S7MHBJ=a>a*KNhZK!n4e7jz6jnRh#jZ-eX%yOyLxsX)ydkH_Av@A&|E><<;Vj1{_f=HovmIDz(X1rq-*dKu9)_G7Uy~<oDC2zsb4t7WE;7B4nv+PI{-)2pv`hA6nE=?dQ7#QV-jmRRldnjfS)b-^vcf5ckj;3-kYXfp_RJaBghgLMOXlyq^lLNQY;7hfI`e(rVv=Nbug?8n;DFb9#y)5By4L<z6Kruh&d`)uw(Qty{1`X)GCGO^Og^bucH-nrIL+DFWy{EBQKTAz)KS`;h0&qh~$@Y)J1N(}lW+Z=N-w6fF;YrP4O55u*LUM4eS86V2nw?wP>9YkAXnb0*<rIpvXL3q%z<~M|DdIG!PS4P;RlebCV_(cXUd&is)6xz8l}2MSY~YedW@Hu-+!Lc8cpMNqezI-~;a?>bMes#n5D>nSYmxXVQGq4M4iOPKh%H`nD%}$M<e!Xg<itqv2ouDr$8JXrnj<;vvO;)c0Sijgok=ldxk5CfbR%XI+JcsxvPRk!-I|M+DRlRjj{)(LG?7?ECp)~I&ISO&*sb*l7=toIGcZ`?JWo0tLA|}Wj}o~xFJKuDk;-a?u=*3+AMV>Uf<)X;#Nc6f)v@7xHuqA;<k5ySu~?tH*kDQV$meKt0|C^S0ik}f*4UBtA1=<UD4JZ3?j`%)yGoZBzC^K+xTYZxNckF-y?n9K<*bWYRRh*SP0F-l%07m&rpcsXv^g0^#{B(H9%3MD6vDI?g`JLj0WkD%SQm5T{WXgBPl3)80%W4r7<HgPk(zE{UZARJSZfU0HOGsWA#7|t$Uo#26_X4ZA7tjSViDG&b4R?r&n;>>dT&umAeqJjerKtUA36Z>SQmZ%@6G>bX&zP1n?4T9{AxxtEC7)Wh&xysfM`xo$OIDPl;vm+PwJKdI%FWDGoxYu!vCXD_9s3p78u)aFWYAO)F)rkB(5FRz);#|=BBH_?Cj(z{?`7{IqB9tY6e4qv(bu#P%wqQ%$>nq90yvryy_~Sbp{jCPx{ui)PX%@zbD7hKzGZ+@4j4cD`unJpy}h>ZFBjfwKli19!H8&POwETFSmTsbwAy>HWE7j$01Nhd@m_XR`9Eh*4Yh|9-JGREJSFkmzhj_5f6Yptgh3`&n!$I{CI`0?I4k$xDr~XW{IZ;>oSOfEFjBZ&~*2a_p}-V>zsDVP_!}pz?%W1=KZUA0p40}k92zbu}LN5I8*r)V#g4YV+M9KTjHO@e{SJ%1j(x-@;zmNij^nvRyF6KqDT4!f(W1yjhT6dpl=eJ<<S_d1}He-I&k;m$GrqR8BnsmS3pp(j^|W;1N#!e>CUq&V4NAoM$7<&7$rNZugjY~#u05^s+rc9YxbNDnc`bGS0-cQc-}K{W^)$BGa9bY)Z>J2pqoSl9^e5{F&m;mM(p{+V#N*?5vDztcbHF}P{Rh%JhZ-)HZQQLz<JP13Ev}NT`Eu2@^tlN4+FQ`kTB~cSwGOwzQBRx%;6f8vo>2z1cur$A{!~IZokh+1xNs2O;<*BZpAk_2xhV^pU{kO;xa%R&?>9_cY|7>#cfME=P%l%>e&2wpeJ106W_PfjO4C8T9>U6xO{y5Obg+!8{7L2@nC-#`ql}fV&KreOI~GJ_5ja-$Rr*kZRPHMapj(b&tQ=DN1I6#U`>tlGei*r)7g%&v1MG*@o2u+<1?95Dqc^-;P1`Z?{tYzInA#0-vktfwoq7r)Q_k;RmiGw^bB+ahBC9u1)Zni^g%-zjAmlz*>L-Vsnq?xuDOH;of<S!NW&;W1ma|t7MR$|<`R_S9$;-srPDuD-Ig%<VR8gPef{oJ)im=~5&Wsbewdb^LWS7-*=Uw>zKEtr%%r{L?Tv~o)3=->DQG{Yov0CA^4#P^DiYtsENZaCP;Gx}5n8C;2|d3GmF~lK4A)OTzq=j-WC!3WvQR<!{RdF50f=ROrb5DBUNNOj_uW{<=o*}PSfi#6#AlA<7Tcm`Co}cB$D0(G%0roSs;ar~Pi}%GkO~e`4N0Ut-)4|e-1Us62kX_Pjps1s2F|{|8(H7537&8b1jcHU%$DcTCnai|EKrDpdw-(wMgot)u^Qa<nqeu6=a|EUZaq@e3M*15;DX*PGK8F??P`T4f~w{?DB^I0a0fUQKJMacmR9<14vji~YBXSqLW*lKQfAV`@;48Adjv2U?UE&9asgd+6BWc$c$xxOemYKTr4H=%XYA5=+Nm8=w+rtNtOEtL&XzspX;0+c2D>yy7KPqrSim;hvA4=)5|#(Vy-WERgv^{S5lmspg~ad8rTl^c<yf0sMvy0G&h7`H>Sz<Vk`H)MRbwVp>330XJAYkPXy(+r7%?l%d!YcO=`=PD2Tz~LcBQE!Cc^NWz*|)_Dii>~WuS8rs46jQ0&gc3qu0_IRDT5*8m@mHDbl#n59uB%vFH0wSs@<S4VJhRg5k;!wQ7L3+w-M1xp+jM<%^4c)j{fx?vTvB2<L*DDR`pdf%wHtzXXh$gRVmABeUkhL(t?1Be|=ajJG6!SVSJj6q28D&U2SGuCs6!Q$7rEW<`vGq?kNi7&J8>>cL=rGh2H`+jy24!H?;Ug-fJh?U2kvlPDCKNJnk&4u#R<gh<iA%y6raWP<VlZF2cj23`g2W=_{sF;);I7H?NWsqyC+wrtDBY459?w*+}@m!DAuCX$+6+FVqv67!(pJXTa|_Ci`X5KJNlG0q3X0{zldk-^2@P-mW-eA}CUk5xbv=?h=PepB(EXT)hnzyhfG5**q0Y`!_d=4$&wvllg*!c8@NHgnv3wD(x^?J!j0e>^N3l_(cfn*7eC)~RiW1?+%(j<Sx0>}oV<sM+;hW7PK+ZzZyqZjl94f5&gb9-7I&p!Mtd>Wwlp<7Sq^KZsB?NM=yvMRwBYzB0{g>Q~ja>gvBK9Uo9Egt1U-8=wV?o{n-_F7{jaLFAro+bqV5doqZrwvSkEV2|Lnzje#r8i|B|_1E%3gO-v^7^9hvWN#euCmNkC7_XE&0+Mp+RD2rT)kpi20EM0?6o8zrWw`&gs;S{Sgrg(OVDv{FVvJRI|8t7WCt<0KYS6HO$Rw~)DlCnv)$)BcoAagUf*k5AvRIhQ2}z|XwA<vMqF(riWHo@7RiT$afh?p+oqlY)fM*<j>~wxAxkP9Kpai+2e6{hmd(IjfAD6s!IWU5{-(|r2elujd9JA#ZkvK}tJUjDr53@zZrBDOFXx?r(;fbsT&mxk_Rk%XLv~G3_nnvqA1h0|;^i%BLwJC$J#|GD=@xv__b_gu7a1!JG@wcJ_*u;d`iZ6n-2`Rm(If}EX8nV)l)VSujfpt@|0Pv-_rnCyTN@MJygD&wiTdA9o*PR!{P0jlQ8@Ava&7OgH3_>uV`Y?EuShEIW3_?d&Y;LJJk?k#-bHN3zc4NtcNf5Pk&BrZJq<27UFNricb~+cdAT*j1f%AN5I-}!;m%iays<)kw7#({0IW!Qp2I2QdB=aj1RxZkLynquF;bhc3`ITIXgslk7$HNb44I<@`*mBAKoo+aSMj437Ng8xn2LqlD4A+RLjcc8*oSK}ma`AGWFS1R$B}Xq_QWQ2AsiqLl1XxLlBUU}rScaYDIs_v&^#Ulas3sPHxX@4v6N<{Rk500X@xsc^;_<g!bYL&GhX#x9Rgw>XccYiYub~gxce=6eh^T3cqV%CeVk4DXy7xLBx3cM!rcgTxSfKZ&r}l<@x&89B{z4VD;QD=E%ps!<F~t~05k+I{1w)SzoH6SZCQETxUOS=Q@u%b_G%G3bfK75wf2MltXyySmFdH-~`pKBO<Y_<4LTGHPyRg|o?5|G3@z*yetI-`}O<4L%_A#l((aR-(-?R=eG)D25VMX(SulV(^Uq#P(JK%|)Ad5cSH>r*>5w2s?+X^Eb^fudp{c}Z`x2KS3tqvn}Oh@DYzcG__&RL6A(SRF3L#K^)nxJ;rv1^^f0y~E#w;)_}AMk2cLebS<ZIXX@-h6<2M$lAI?4NThX3nT5fCN_wQ41vza~h(lA%YlsXT>ljedj_@y3UpAoiWN5I{NNNtas3l-V3h}M4?-qEzLAuh7iFJz;Y#~uHGDc{a{Cwqa_C=lt^3T>Cc7@1sejxu-rmkgaHx6xOy1#OPkAXeG3WM=!1dvLk%v<@&Qc^IYR`_aKe}OK*6<LFu$`-d&H#&jcFRfJi!CPAT;h7HjMd>H1xy1?xR9n@Jk6{CWI2c%;S)06m7FsF+p}cs)4QKO;NU?@>v0`kUpc>r)__DZ`h}CfjnBuvWPrz0SEe&f%$JXQNYPLfV6_DG5GkN(uJYE$QwJPbc6j$Z6sWB^*HsLOl?~?zCa52462YCIvn@H5sB^hgrcCoGqftc^~D34UF?bYh6U_*065Wx4rh0XXv}jmp)|!n6YWt;u9vXRlnZeSSb_`gT-BM_ug>6()){+ZKoWofk%IbRX`P$T3k7)^7E8AtN82LK3WWGKs+w(z7<XbT$wxbf4jDTkcX;49McWW2JcUJPcPIn|$U3Ra+A?6_h(T${P_RaXF^hl|A33MHNbWhdh&p;}DzvMrQ@3r8oM<LFBS=BJF!{Fy_5X$`m2VK$q3*V4%(Y5>0YcIlXai*0_l`oG2l&njDgfer_WPu&H_-$}3J%4%8l8H@&LUIPN|4-!ouriDBc?hGbpMhu1-1q`mc{~XVfmdf7j4|d9F`M=pvHNnyR7KR5-)}4MU@ETMy4hCV#$_9lG8m0FFT8f`*##Kyub=|2c+V(-fH08ODAI*bVT)Ds(50=gZ;LrhPm3~Wb@4oi?@_gn>w#%7iOO$E=WaDxo8T2J$+R%P#2w3GY)Y)-%MaQ62{xau|~4H_aUbw2P}rpBTJrz{x#Ba^c}$K^ha|P(@Da$ON5!U4~u}-{CXEk>QEyEgo{B;*q{}lNt95JOdKBXit`2_$UI8a#&3*Eq4macAMy6;PhL{I*oHBfOJw_($4(pE`G7&hg)(F9NTrC<DB!h&jOaK&;nQ1zi~#s{sGMG)%+E#EFcUJ|bKvwxvUqba6RS8a&2qFyW3VpLaLQqnl&Hj(JKt0#T)#2LtzU-or|rfK7M2oc#{g(CPk^F~!*3p?&b5ip_)>cLOi&jW3Lc2>vJZ!nu@RXdk3IZE`0}P5BhEQBaln&;-|a?s!Nz#3evZ#31yF;3t_A+?#N+1xZ1C1tppB&~&D@k+zE-MyeP`{xVfsUaOF>u*Ih{1e1zMdi5NdBmRQYOx8lKC^Lj=vdgz;Q%H$zKwv6(hF5xK$BykTK3epu;Q?`W6fQ+MNF+8rmennYCI#jr&vrjV#=k-+R8Lte=-A%4Z7CJLk4BBtwc{*(z#jDkP3k)9g*#wa#lBj=JvcFR$K-E<b64NN(mw3Bu3cYzRrhQgWJPB?_Ys*qME7pUKh5l*cu(;4r~CE79Yin$|8DK4}z^^$3?xDF!ZJo+vfZcM_*p)lke^m#oMZvHFNc26CbXS;L9#E1c;gOJ>uSb~KE1@=%StlD@Y4F1%B1{=@@dKe4MJ(C`tWhQxm4>Sk}!i@%IM;&n{QuBG5u%=TsCF=N1l*?dJI+%y&I6yw~{I3?x_-lIt_KqKInEtWYz(C&4!x|V%kcpKkfhFbkSz)UmNajXvl=Yds_&*z8lcpRTJ;Tj?yVHEKH|4-#T*gOdX;lC5H7GimhprzLuIkd-+L}j`{d#IfdtD?!xo4Fc^4}GJRH6@;X%^j_F%j>n*``{AyV-@y)R@-Gz#Kj}c6KTXtA&1fOq%g-j>dGJ|G<j989j@;l?u3np?h8wA9p9hgu_aBVCuq<Lk7pDBV)(grJoXy0ouEAE*=Y+LRda2k~#!w9F#XG9)&X*uWp3aDQc3v&Xy=rAD@|B|JDX~Wv~J~D}#(=e4-6h1jJ^yS3Hd|e?_~x%-Nm7b|=m3L6(rsCG%f9U5mJ9&IdmW8J*_RSkof-MGZdnue4!OIVz-JL_ZtX%a6Re#^xpba?b**qZ%~oKUV8=14a|Xiq#E^w9A#;Wrf+Q^s3CD7kR5YiDA)2*Xp^=e`#l9Xl`<4XjDY>08QNy&ip~<21VcQ-!9U|zhmKCccmbyFTFX(-~nB`dl9%aWMLcVFOSla^+8bIs4?24*oOwv_LmC{7#w2S@|hqUakk?f;G5cUC_biQ<7u@45V4;x;eiv1^F#**m|!RzRlxjJTL^mv)LIN@Pp7hjYB-H$dAuNGh*50PIftWHO~$IP=Kq>?FBxB^kQP?XHJHLtUo~oGi{U9Bo{1D6P%=|EK0}%Lj$S%{xN<!?_zGH}*HW5X6U}Dy4<?s+xYDY{oA3r|;_R8EvH+;2c)UZ7H}jVyfNHj(u^*dXJEX>NQOw2^_~itkBhk#~*o#}}2Wg={hII8fUdPbAZ)=22mo@(Rn{DlKZAJP}z+bUJ5Ixy(Q4;2Ch7hh2+<tLJSD<H7w$|%o63$O;MH!xp_rIxbU>=Z`)9hd)y(XN9`4?8^dW!w_8_^6`Gn^fKK*(=;GKyyKv^Bx>aonJqr>qGB(`j8RdUuSN;<L>7)nF`x-IX$p7Qcq>WfOW})0=+;TxAU=iTm{fUaHTv8s@|lCph)z(w>*zR21kC`jKb_)?)FHE0JsKfB|KafO@gi*gS{N(aIZbjEH}IiZ^3m(kcnX0j|d6%o@Y`=3c62_G`%sby#2G$#&1<N|gG#oY@>6(ya$rzIU$oqQ5s;v3n;)fdD1{$j5AU^Y|uVk6Psl1>7w)c#Z@HrH<dZR*TF3<cWdthPZUglxf@D$(GQK2liXvEneHfUKWY>))EYxm62YLn`dBd$96m4S`BXvQv4P+Zq-wDN)qif!pAerd@0rNoyg;DBxNvB#b5Q)rVRk)_sJb2>udOhwlJBeOBDiJ;!wQcT?Rr4mt*?h_kFm`oC8Vem`Ap0YVwDaG~$v(=T%UCTw<uIl|v<<hB6!JDMelZ_-0aEOKNrl_}Gx#x{iJs-9!clW#xwelaSp-BZ586s#tGaGK8fudTBD=-(-^7MKB4(ihrwPAA-L$8lY6d%ff?&<Ii-$>~|m+;~Q1KW|F?v^YeMVp`BEY=n{~sI7p}tev*Zxme!~zHKv_y+V*<=<sNU7nP-XpgYU%sZyGlBqN>^^dX}Ul8s^+c&yaH-ibAv_Q3E$r^60l$rQ!nF@SCa!!E1giZrgHCIVpFE08gKB7lb`Za+pnykBE3h&r#uYos&=M3mc1Y&~$`6y#f+aJ4tkfRu<Na28CPDI&nJGBd^yPs>^eja$hJ?!=ddK1~pEDz=w~+K)m+dsMA5!6a<>sE(6*GEWEWXi}hRfvc2bL+?1=4uG+icjfa2NyIY#|x$&*GPQx1-zbk=JgK3Zf9;*~6`J3B{&GYpeh8h*}_81zi5#NgjZfC$CCpbQ~AmZbPOx)c>^Y#vJwQxn+(c9IdjAW8(-ni}!oxeJtEmwdo?Dj)bf$<p`VwTQiJVz2b)C$9Lx}@S!H3~LINxHz2)F-<`Q5Do6e{6G$EBo?J0C$Ri)+!m|A@sp}rzC7CpBgj7zjcW=gGb2PIdD#*`O(yKxD|QiX=0@<H3!klSXK~*3mjFY;dMCU0R8$DHocK!+Q5%5r+DAHL{XxdOtgK*?dPP9K`$oyQ7^%Bm-kF_cVj<3sq7B70Z5hv3GHc>OKkbomD(BmgGk_4564ddC<*_Q?-*}JWHNU#6_Tbt3GI^@q}2{9TAg#@JFEmY!)ZU*_+z#RE#v!|=PjMidw3<ALlKb%$|;2ksK`l>!bLN#+gq2Rmn+1a-9IBMAE9~%@$x;sP7s<2D2jNy6%uNw7%2XVsS{*R8t=p1l2sPIVrJ$Q(X$TU%yUw3CypnEwE`2MJ3REk@zhKUL{g;{um*X2I1Wa+$6;!$piXV<^u}v(7@12SZS7hKne2yzM46=rLr&<KME!t_{4f#CCjEWIJlL?B!AC$8cxj|n`rDa|(#ifx7Z(A{22!R!ij5nOwj>L9@0l?D)d*J|J~3%E1wh`KFi_di^T|4MPr3i;(ZfY{G_6g9vB&z6fB{rIWWaNUfAoJ-n}B7l@m75Rb(*>4w~z%ihS^vHQY(DYn^tDJC5YKuFC-A*#wvo06NymEEz<$ss0C<(u?LI&iUgWH+4CT!P0<c)0?2qLRlwqy0ca5&Fj_fEl*xLxu)~O15`oW3#~}s7dDj#b40V6RMoQ7kf-6Lj!S58F8)UX9nA)EyAJKv<S-X4?-lxP6Y%RHqF3ppa0nT$ptkFQbcoW7gN$RdKM?xn-7N1$2K=HR~VsuC&%$BBv3g1(Im53G022_TBBaT@U39lKEE>InEJCm=6zSnsk_xM%JbrBE}*|fzK7Ve4s2%{JZ{%-xAXMuRi5MWD&VcPyG!!AyG@y*o#x2PpL@0A|T|8BZT%MyTI;oSV~30u;aZ0ZR8>%L^j3$wZT0Ac>t1SW_FOt3E=ow4KEMCRMCFH9Suv!{2ks1Z%8)O32&ContLUQx}$go1y*HbcTGemOC_(S1QFt)a}H6H^`mXjD%G7gS?Z6h^_$<3B7Rz@5tI=}+K8v*Xjz#t8Skuk@vN5~fp#E~s{06ynZiNU-Wi;9pBTb<YFwNxZ1U=Q!M&)_lA|kRjS)DHciK<#qg&b4xKc$nvtUnOHje#EdHCg}Lfw2xW}VTV(rlJQs19V~^j{A3IUyfl+R7ud&0cU?IxBU&M2a$e$ZkbGXz&{{~%7O%nro?8a5qiMRy%=nbe%p`zs%B{kG=rAP&kk#S%BbXceBIRbFe0e}IUv7QPx2kFVzZh%+hjxe%i?PK=u>NW$Vd1O_&3C@i990W42)((U+_jzm5Rgm!WS&wBI3oQc?nJl~Kw}y`h9FF9PKPSdK5G0`7$-+9v?KR!asER;TIz0oSYT6Xz6sN7TiI79fp*G1sk69CQUI~3%sd(Po#fIh~&DVgfcXM2!tefi|1ITXKTy$UswmA(Vf2|ZN{5a6L=g4`!on{-Shv5QXovP1p+GpCuvEtck9`k|09vvH*G*Y9@@3A_-D%ZcyqqQc|7gePVonk9|KacbsjN_{6l2Dt(PloDQil{p}8lcxX2c|+^(Th0mUwKcl1*{i}KLdyZtVxl|++pbZ9AQP2W=d53G{VRFif#fTU#4m_?cWmh*vZRaiN-OCU+EYGq!@?Tye0dxi=-7QBm}m4<_h!!HoEn+jpc!0fs>{(f$sMKvQFM#=vR@2un;rugs8hO9upVZZ_%GAg~Q^SkqE4}?(V!KQ9j}sJ^Nrp#0LH1gLQg7Bh0hRnA=M7{fHvH(=~?cd2t$7`oGxjbgrCtJrL~@Bef3If%7HV9_bjf?oe5l@;+TE;LuPdiG?tmT+&)0yON#olJB<^onh^<1Pxf)+A&$C+fnLQ)rC(^L3@I@)&ERtjm+vE!2z@0eU0wfal0lyVPOpBU8kLwIl^@w57@@Wdb6H+EW2ohp+{c6M<<hjG!CV{0w1rB?f7fjjf(4N$`OhvFy?S8V-jwPZUO}k&w!A5A$N{bOe><r)Cw7alTnTdO1CUw(JK@42VyTan`vj=uMu&-mi+KF?Y3?KPx`8g$o|KZsEwT$a83nU!31v-2%xqNM)SQ@Z!8KnjkQY6dXs#eFeIh`o!mNi+T>F21kb%h4hfERA-#qaMC&+17UZA0$&zE<h1LvwMVfjSNz@u2KA<dNg(GrS)RdV3tzo?rECgkOm*{)Ta5cHI_5aT0rv<+g*y_uRGH9dAmrC@W*BB6W&T;P5ND`ez-Em!{UPWklC4O^(1BiqwOa_wUC#1&iq)>@^EpNLG!$-p*|2CC1UWVCDpe)L<hvC|Evy!G|3GcB?*5T;+eKwD^nWzxRrYyU)w!^g<xB$c^PH^g4>Hs&izY_NVJju9bmaM2lLtPxXpe!+PqNa=#1p-*J)v8q*!6-4uDsAn2*?Yw_LMERrJSjFb;4dV}4D|~)xa!#f25wrkOoWGt98mhhgH;?pQm0jh5Bd)PN5ntT=y=BHv^AX;(d0C8SSjk)eaA<fGknS?KYMr}!3;Vwg?7PzhRYu|{X`@!wd*u+weKgei*Dtke!4Dlh;o8koad0Sw9#j{SzTx^8H0@Oq;z7=G3}o^2GE($Dz`@?9)roa2rzCR$#x9HSNj`Dzm#fnjwb<R=t6t4Y!oa#`N@<t-N_S*D+UaGRm-Ts&~VvX=nec@YKR9kU24`g=0pO9xjf+JJA`yH8P-NhiHm=L9@DXBh9`I9h<4^+YgJNo%D*HXPC?H1Tm~^ffa=y1T(E0f%6hYD5_=WMV4Krkij;1Uvh;=<LRN%xelgrvuUQ1c6H`Zd>X5TT>SWB|24Tt1g7S4LqWIR(Jy_SAXWoo))5!Ky@?I9}Ul?t<x)V*^tm9t>EF{`7&}RABTp+?jRi4QuRpDp-8J?`k?<5X6{|{^LSjP+^LE(cFkMO%wbKoRlYEgKBQR|JX_M*ve-<Hz7`h#UCfs=xsEChootQ)mrh!G|kdk7q}+>c%Gb_=?es)XZ}O-=O2tK(3HJh!Ggj(@8DA|}&AR0MeG%&Ww;&p*0~Kq>(lOuBz^TWn@Y8raTVHEErbnPJGrmU?T@<lvTdnIVo@CqPZ?_52+D?4l|<O&6NUC1IyE2kI@{i#yclk?w!f+`FO`$9s4XLM)j;ou-+E=2F9LrrP~@`8K>mmv`6G5|_tagt{BU_BqU`mfk!sbm_Jw1zuK>#NHyZZ&6siQ|zD7jZfO~=t2^;4q-9~(EqG;#r*KDC->|-A;;Adw@7w`q`kVdZEbsq?c6EULw4vc-HZ`Zm?sJ-F!@T^(CiNTr+TXG2QLV`!J~J2gqkKD1xsq1LPi%VJR79}R4I{-pBy*D=iXC?i#?d5i31Z0jiTVnc~U;#rB~YOBhzgZ$GYGn^vRwU3i-va3g3SqR&sm)Lo5>jeRI-=jld)Cy8XuW_s>ax0VF@q(xe-t3+X9MO0R?me4#3JtlnNiFQIpK$9DJ=;rxxgeHR1^ANtXn_<r))<%+^MzK4tXTE<a0gbOZk0P)DUg~y&i<$aAn)||em>-+3FXd<FgO;O}^vwKVH<g&=-^kd>Ut^PK#1df08*m35tCJDY>+WT(zA^Ul{t$;}W^S50-5Z>fPmv1rK;9llgH{~SPGv8oUAbzBV0$LC~HA~=f#yK#|P&2HDkXvddD`vu~Dz2)kD*ERF=|OzQG?9#J?YZCO+YR&s;{-6|!NErc2Z6t0_@ld5_Lfp)OUAzIM(G)5n1vXA0WSkM14jeZgrQU_%~FTcQ9-5nVQ5%)u1iyg?cBngh>mE+^}enfc5S^wGKr`i4~3vdje7)+CqTGjTtStto~vunMhPyv<))5QskhZF`?{BZalD}A$2AoSci;8pXO)+YX6(BaDk6dzz}*aEx(_g}rJHdv*e3uQkig>BQt4CnNp4d5a$h7w;pie+RUcVpp6>+>(HUkd61YFRZXPxAFucNWJYjX-xeFG8Mteay_mRmju73Z)OGEhz6)90IzyPPXmfas%ELatQAYPk`&X;nVVH2^U^F!A<@4jo@y1kzA)SOOD#DA;vhhRQ7qx<NnPerQZl<LtGBii-tnp~re@eu+<=|%1mCO&<7EY25Nsv9hO#<WE*tn}<C6Nkf9%9Sg&8J_d6C%1d)e*HM|R;K-?`ZCO>>Si@xnoLC`yIOW}T@;$-i(>tTqvl>+FW~j4eY?6J^A}cjwaj{Pe<UZ|@4qg);~}~YV~Plb@feDTY@Z_#b2SX*sc5notJ`-$Ne~5j=~NuC>Jfg3E|MR|l$a5yD}`R8aI9>RB%OrKPG?W|5tXEFE~E`oKa^Trx~<B~Th#(Z`vZP1iKOAr-m)90ekx0TA70)yf&@qJ!>GKn#K;-k8P#pOCpnzim$$cnoD||qx0ieDjQ#<~N{S(;5_1Jb;za~iAS=V43Xmj)`nx}dAE#ZF`)&OyouXata<i?bj&+a5?e<9rAM|&xDtvqpiKJt!n~^nE7^DtzfJ_Bd58{9zkn;CO`I&Wem7u4JAD`lA{)p4$2)ci+(8Rnd5J>zuAkLFWB+_-#wm*@PK_WHn#+9QdnLee@i^)9T=ySW4C@e`(Eb%eo<7;JYL{8Fq`a}#lUgSu2#%&ToqI|bFvs_qdDJlb+wsln2f#%c7Km!d@Yye!iV3N9K-*mf2Wb$Z89kr71uPB!3D+-QGe}e57M-WK_c#%FaeD_Iy2qXbM1wC|)VOWN)R4QlnTI{tfo~uCuSX*cUmd93~EOgl7fDe`&e0!D8IxC&p<*IcYIkn(h@wiAx70Ye%wVJ{5tk6NorvMB15JNF&G|bjQ1gvE=+Y1^R7&C9MQV@9)1I(6zLk}%Hg*y#K1|}5=kTkLhK>|}I88h^tM5Bri#1WCU3M)i<qtGLntk5Wir6@9mNYaG*tPezC5FA611D-ZGG9fVT&K^IHC89o%_<cU3=?i(*{yNsouKi|HqC=C~I*YYTXE@7Q>vYDQ*4w7DhB<4wjKdgPooQU|ww!fYrn#)^HZEIjIon};HLPuRvzfj*XE$pZr*T))R$uMfF1wf8?#+19?A6<~H{&dKGtQaQId4{LT-IUdxQn~3+jNJs4c|{O@0}whaHloA+1zP*v-d5=8h4q^_-0!78xtLx5m>|I_sICbWSzCW8T$<o5w|F+&kpD!@Z-2+1H6DODlu017udb%%99GHcILAMD?|k@<cs~u-j!CN#=5ONqF0D-L_J0*(&V{Q4_K@iAp{mGaFD?T?lVLSA2<sq-Q&RW1^AY7HA)p-RV2c`^8Lw0$@eG6?-Y(k+}kv+>onO1rrd<fHmz-3z1pqWJB)$XdvD?tXAmQmq#4^;&Th8znGwN6N<0L0QsLi75{4X->}t-xN0UE!occ9A7&^MFu!;z&gQm)nnk?k66G8v>=pKv1DW=+Xae>jTmOn%Dy6WG@uuQwOt7HXwl&4*glZ4~=BrQSGNlH$io#_|((MpD5DTbiUM;e*Pi*nye<+v^-^z<kCyO+{`NxV47@&L~C>sNNEBn|Tz{)tHa|Ep=W>lSA?>$XbBxurUDeQB;!n90ywL5(GcVP1Mb5E+&`tWu?qKWPj-r!>3xCS8@y0Ko;*1_~0;p~Fs$lI3}GG=(Xx9pgOn&h@s*lX^Hl%W8DgC(aFNJxR%u^r@*Fm7}Y8_4~_3`8s?2)USf7yM7*_$VHzDx1XtF@*JEh<zXAU6e}#TQb~lfN6N8h%s1>~(~(M1ZL!C**42d-o}!%2IIio1=Eg*a#|VwA|HDMeV(d0w%|B3NnE2RS{|yl%HXNj*L`6|6gq31sUY?KRN40Bl_i|YsrqRW^e?CcAc0i8J0smI`q4)_u_<~3!dR^a(lygG1C_<~7Ed?NahibLbv2?7xf6;MI$NXA1IboonffhG}DhCAxLMm`bPDPSG!w*S@AM)P|2Qcy9sa}Wx=^B^2**)Eg+Z!^1Pz>X6#bT|3F;>ZUPS+LJ7dw?$=cn=mBr7cyj7bjVILYBM2F>I4@YI~3+A-YO4QefxF_D6?&U-?f#kd$8qJDk8PL;XUo-3%!@9C;MvkWmjR_5{0t|MtBrD9JWk%ba^%l&*Gzo??Hi@K*L-O5Gz6)g&cU$PWIPLo9X6B3D3(JF;~f9WU`#^k2jGu52a9CeZGMP=EuxJd#-kFeuaU{_{%x>q^><dg2+dnO!`qdn5A+(jz+WaVJGN^4uE-N8S3>*R#2rI%vlr?^M8#HSbmKcr%lzLt2<r$Qg{P#&Ue4Bt@5qM^_ACmyY<mr`g7QM#h29#80k{<7TX08c2$g{qL2Q;2zq@|B}N7#;Ztvrv-1ko+mEY(^0g`Bo{;VM>BxwW}{n#u{f6wL$1bg+ifH%UItsm()27C1KB`%W4_xoM(r#&kaUcQGyBCau|2O<qR+`%P{6FOz6Pc4Vx<}K!G&=<>`G+7?y14B}GuAnFd%G2C~6vm9nuxL9oU)TObdjO>uLGlwjEDI@Oz9+diO|Wf?75?7c9qPh#T&@?}MVH8!Ks;IvF<u*KZHSMwuK6n&&EZh(}0!$C@vARTnit1w74SK~JCLDE8rL=mG^(1&(4Y{rrwO0(<QKc7*==bO_bKj4W!0V|j1S|LI4%XckH_64ZKyOit;l3G?y-sM!w(xTed>j}wv;<|W|^!(&`33&qal(F(96i(%Tn_$O&F&e@-8<q!^PBKfpp0KPDB72u$my<YQSIXp1l(;?lN5K)`1%eo)6v|P!07&(n!}r1-^eYICsOreqkdM?*$RbOy^Zk?8obPkK&-wHJPjqZ-Iyz@$x{S7-@|1>#&Uh+oU}S6=8cxg5p2B2U^C**zkB*EH1rQLDNr9oK&?C}QXr4j;kx)pc$}})&n}LDB$R?n{1dM^!WDE@)CML5tn1FQ#$7Qr`!2yS{7@KB;3?Pi*)@5WI@Zkj-x-G*<fP{_&K4f5EXkfC<1Q@8`Z5NrgiUX#1cI8+^n3Pl*nMjcZ7MGLO7OfULh~R>iS0qsS3a;3_^j1!EwN5jwZk3}$J9KKelGUv;C-t(+Dmlg6Ex9hX<hl^q?ge8PAz3c>m#%nC&qxH4D7`2kzN{oIaW3{LJq9Z*2uVt<wp=p-4Oo<}53G{iuo5-l@1+7-8+acQjbM6|de^Qz(!P`4{>!6ah{6|R*IBEWU&?92wK~<<I=0nb8mA&Sq?UNT^_E-)R3#+$ZAk(`QsUrvIFyp-1ATIc7bSN`G<i%&9*;ULkqA^yNj;S3g(4N31W|?^(BoFqC}hdWAHQ1iQYHTHl*yAk*4*^JrcBCRZtFn~;)sM)6{70#ozD|`iIJ$~Ee^l+l+Ro7uUsnm7g|16{aRbGzqq(1|HWl#xN5HPb6^I*_~;nnfsqU7@Sq1Q%N+RDWz1s1=}zm6U7%go7n^Ks-A4uq4-ChHBQQ)r0Sldj1vJc{VXFqaEr7vjBhVrOA7Zeq)o=zaP8b2-989o*0Ui8?9BKe<I5Iv)d~7m2vg;4=@W5z%BLb7LQu=zwiCX;zwW!v8ltY3ip$a#Jp9+y;=cLt<oG6MT9Q5K)k?$K#np%QXdrC;zp`dWr6^ufiP85oTD&3#>#^r+I0!0<StQRB{BcbHK9fc?xL}j$=#t-n2m-~d{Pvj-y_5-x6Uj8H`q*FmrtJ1}HYU%z#oDlr4s>(q>{G-IUfA(0VF41#%q0;a`104J?IpD#vG_X{#tVo4~MZDZ{fTd+JZiaTj2rM?p7>Qcy8yKz&(E-&Oc=|?*vlMj7U6s+2)jLfd#i5)yA&UFSw}&oNhT0R1>PnW07#Jhd;LPXzKI=ned~UNIWoz}v>av0w8RreZE=xL{t6++~A*=wbwpOf=S*&?T+8LX1iz}IeLkgmDw6CC2lpq{e_)+C}@h+az{iBPX?~;}x5heun(a1a3T6{4lA-Q88HAaH54)!E5Tv{XPSUMGaN0MaJa0bh+qnz}}9%Mvg%V>-hQmt&<8Ir>=d|hi?8N-i;qC68ERJ(2kXEtQ{aTja6#GKCM3JIL+>l9a<eJACv(+fk1u#Mkvi=y-joWrOT7AwMJ1OOBi0D~|9BtS?el1PMd@lX|hRAft%$xr2@*eFR;G^Y?^MwtPD0T37n0t5i2qfKaqC}N?4Tu{Z`7&?$X?F_J2TP~}tUvlT=Vc<@#G>Z%EmOz@=pw@U^%{8lhDozc=hlQ0I|I^2J^6za1wRrJ{(ob1bzG&(wF#5>!%w8hacxPH;cjRUtg*@Ev(1bQ9irX?WY(ktaN4}7TXvC1%-dh$o*SnK!zD9DJ!Jf0=X$y>EM9A7a&?l$oIw2~=3Wx*Q2_r}{Ot1BAh_&j#e)KTVU5bz58Hm^-aLGF?YX^p%Jj4?gllAcG#@fEhLHIl76yZn$!UdWbcS}MJR2Cp<lO!w;Y$Lpl@_q9zCdLLepvzb24S)@oa&@IIGhvJZQLFh|93?^^lr)q@VS@RN0@<h2=AW%}K8Px{?j1R5uB~$!(<TdM=BY_}g;mfMm9R!gviw_f(CgCW#D`)$UGa}1!TXm>fOag`N(wF9DilowGfEs5xo(GZ0dXj+ARiM*;kfyPbw}o>L6x2HlD)Ob=|seQNtNrF0x?!IO<TzB0M-})u@dw;YbJ==FBVs^JPycf%J5XEGv?(HQ`r0J*~Ui2m-b}!jT8?DZna{m`y*wsInAWXlC8sE&f!^|<~er@V>?^3ZQrZ}Ill%_FK19CK0OtJpOdl;VYwbgt_h-akoK{Ha8}AvlNma6jg17BI?7DycojWL-eTFl0H*J_`C}&^pzxN6{Y`U#st#IhGm4kNukVyR(gheOIvFLm7`SK)J*flV*$Bkz7)W>WQYsrWJEq$c?qVOZ4MU;G9Zg90vb?bB3~JqHcVuUy!~LCD!#WbNxQpbbv08|~!uzQtbK%P8ivX!U@vfc@x_pN~h2#tK<dImyWQ=yoY=qAvIjxcom@Hv>@pkCsKhy-P!ytzA125G|ccLN~(LO<0aOa5JTZfkbR76v57Rcc0n(J?IJFBqdB#iHClBgWJkeSg0h3i5{KxRbe6-*hix#dspo<1XRXcv8GZIqfokZ4Q>YBH1wpNP9m@^Yj<B#9NV7{VFiRlFE-HUfA2QNZ{hp;Sw{xIn^O!t@jHV{N+Bc>&xyC1_<T&x;DBrg#)rC4rhcTaCWZ^=bv8mtU~F8EFQ@b6t1C>x}ZaEr!$8+PZOsh9ryUtOaS2JkLDeoZ_#DZxUMh{~TuD#s7zuUq55zNAu>)yWu`y`C_zgIdH52mIBNFfN<t%Y(w0(Uf}_ga<m$3tLHl^_({0I&KVAo3EdU|F@RX?MilIVvrL|6OIUOP`GXzphf;<|a}?6&6G%lE3$ujV5Y{qSnxoarMx@>gS}!-d;IS)cljkJrL-vVJ$EYN#;LO@IOs;&DPVy;uW|{L3G1EYjYEbxdt4c}_$B}fR&6|VlKQ9QWdPBTwqRGMlWN6U$-t}!>v}iW%d|XSXg+U%2TDw>m3h4R81vCw3&hM^8kAi-faBIG%B49>omOixDVK2kyI7P^W*=1kpiw%H$!zE4WsxFBe19aUaz<8;`+7&Iv_K$RlwMWFw6F-eatTJJ6W~C@i9S@uV>1Nb!e2_p9SO((^$uJJGT@E8sAsXw<U^d~Z9(Guyk<}p#eaCh@=9fCj)I-1yo>U+cvw*TyV1ft+qpF0$x(<{&;WMRY1OmdBK*&6p)=_a*o~y)Yn#Fj@8l6z&>H}qyQ3g`}M#8<R>NPi+tj+l|CouuY`@ID3^^U}&A9Q4>@gcw%dNW=6F#L-dRXJf+p%R2Eb|{MK=B7q-i5k-1qny+~PeW?haIa2LMR7lU`z)HcirT=9Ff==u5Q+eSq4Fk;GtFZ6#0=K$AQ}iFeu$b~(A1``<RaPCYN2&`i}p#9)_}2){#|o%p=bakdD>}46zzAyr;_^l_Ft<NUV-}KlpFZ68f=oyM^{F#y~8+J$*F16**{1NMBQfp3Z8v@i0+I7KA1+TeQK;AMA$K+ieC=!5}?t!+yQAPQjw165uu9xL!W>KcdN8GN~+Nejacx8{h4D+YKVx!r41=yx&W@V{R55*oHj-h+=W!7P8WoT8v1mU`A|~ZZ12E%5ir_IFT>TY6)cCWbG@L(1Xz<Pdu9%g6|ztb*`88K;g{yFEb=pkY0V3&kBeVaq2>DY?BKzNegE_1f)<+@0YccEXb{*9DBPJam_fK<?~}6Cp?o+{$exb@JtQRSfiJKTP6a_|*i?gB)pX!}gf?wQq?;tx`WTKWSJu!eaj}|lG7+F`&K;u{C*d$;gUXAb8V=ePcLM~Y1sg-``!ZqTZG#x}Uy-E4V6$?!L0uc=m$Yz2ynG4F+b;`5MGps!dTfLMb?8pMmEc;W&;_mxap*H?5+OA(c1E39O7Ej=5=0sV=>|qDUkW}$JXG>f)exP}x5K8~%*MF0fq}A=phL-rP4rh7{ILB1jfbSD`<(3lu)YAbf>`m##e8TjmdRc|dVurP*eyn02~+*+!!|xp$x4^kQUXwHqqM@V^P3wSOUV+Ei_7cOeW}#6wSMAi*&h8X&6?Lpzq}L%7;46>v}1j8cTcHz8Xw9G@y;nzcD{HBx|4dQ$KPWrl0wL7<|HZF!%{3<F@~-e+q8#lt=$PX(O4xw$9pNOO%R`!ac4EUlP+F4(llw{6AgX*rjxjdD6#r#B`mQ5KZUFp=X=LTHeVi5F-9pB%9GorDWM-w(-NU-Gx#|fdR_N7jCg@H4%f=%8kdwOD1<cFEV-Cb8>4CLas`nTfLMv2u^WabQj1r#kAF2_<S`p91~@Upt74!gfNV*KF90msX#+ci-(B$~2c!{#1T=-I1jOKx2OqV(b7`e&wkXbWf=0yhjYv{ZtvvTfQG_mldjOy&i;bu5fyK&<55gW6O-yFoE3?V4F-v=ESoGWU`qcy7CtTQw00dBRNfIR&;u9`yjc7t0ESiYk%0Vl@MKx-tP0wUAHe04Mz8AElB_WUox94^x{MvO1m{Oea0usE1=4Psdj+DjNtP9E*KGKBI(d`awiHegQ)ZL|MR>H6aDP%ZAcVlmP69L_?DfY{z7uJXxQok*JIBN?~w|HlL2YnIp&9;s4<91vpyL1vaBUg4!M2*~Wp*@}cExzn#lRw2K0^>4@@LsTL+NP&;MaiGTGLS8Tgy9e3kTM8Vs+I*hPtWfq95>qg`K*G<88}9ka({l34=D3Hr*q}#l*5-PKQIbJTtvat%8B5bNl$`}a=)6?@FZ_Q4?t|TLlD_qJYw%^s_ECUbY#huSSKha{~}FPE{Uxt5&~cjmP9K3-vYj#SJRsAvQTwPp(yD<Xsn6C>+L@>Iydi@noU#>BC&*=pxD@<PCIP-`4Jux-E=nW*oG>QCNeVE=iM?-t70=QEhpxQKfu{{d_7MqSW2QP)v#heR_2LXBdj8kgW~#b#li}C=(#Z+M&o&+%)_r!Pn;;VZ#q(cJj5&=4b*2x&zXOi$du)8@lSXeq~fdTI+oTRfIk-lTf8Gg+mB?}I*Bn^4;t;QdcWqd-*~l$=?npGq`HPM0CYR8Z@1sgl*$zlsaQ6S@fpe0*3>z$V=nykNvdkA#a0C_-r51eOwlij3@;fQ#S}cr&|!@f`==M%cc}y30K{ubOqpkc6Q~9HL+YuRK%wnvZg@0Ya*2o0kPPf0X!24&=&~Y@gJ4dek7yi<wDWdK_WS4>#P&p$<wKu*`U**OW<QM&+%tt}Z2*<lLcuE|T^G2+IWQiu_5$~H*xj;1NlBNUd0fSyl?cz+;V3=bBq^`6EJ+r_HA4#mO16c}GXIXj$Z|5MgbIY5jNk<dSzejV<+^f(&u(6rVC9ANE2Q$0QoA{By#3#}`xl3(9_J?{$>i$tHF7bWEb_Bfw*Jp@N5pc>oEQsp{IaEZse{g?eLYe68s&E2`??iVw1={Xt6|Q1-pnNAp>Ta5UvG|gD&A8{xm97kvV;JvA<7F=LdjOV<c^<e2{+x3phieX&=k4K5vx0<N^%mExpJA4DnUZS@D#PU8`i6waBVzY9x~z}Op;!k$_{bO#}J87#BOX?244(+5GKT$r3i?ehihU8MNq=)6>uRg?_@q!7VTE}5K3g(&xs43x2FTo-h~dK(;XB6%sCPBY>fLM&Ebxw`ct^xJVT5T(3Uf4YF4sC1_HXNOcA-jnpAObo05f`p1b|`S9z`ABZLk9tB^FDwq_trhs1P)I}Vw5la!8un6BtyO%)Bim|^Dtm&81lb~2^j4|tjAADdS4fLTveD^k!6QYj}XE``RSjENDY4=b3RS29V_zAQYDVa+Z%3A@Rfk@|!)$Y0F9+H8TPD}-kk_M$@Em8d~OU^L0rRIbIweT|wdW_}0$il%pbnj7ROLO@3{1FqP9=+$iln#MdiVEvYn2vVZK)nB^F89t%^oLsi<2r<~)&na!)<XVt(0ADMg3X5MKpt2ESe!g`e-SR*T30wl{C5JX0ZYyTKXdHBjrheI75YK#UMeQM#sccuDwEv-rr+Abf9YHP?FTohjB5*WF3Xlw?uK28ikf0nKNeX@-rhF~s!osGE_LYnQ9HdjLxaEm;5=r*>IA4!H%6ydLmlprz-FWCOLbx_`9Yr+~(tlmUPs2m!O7m%{hv8bc@ZPLO3<&1P=bz8$BiG1g133Pa808=!g;3{2AMEZNCs%MTKzABynti#ES{kra)BkzrWa6N8zssSzGx8K+4BYuLTb!a*GFtZtRocUKoW@t;wC5&82}prbV?E;Gdb<!T8sEep=o!U7tiH<XmHuW#T0J31mavDYwXb>9(S-Hhc7b6k_ftKt_ArGk^%3T-EBdk6B<e~I<!XIb0(J)<uIfpuoKH?m2dh;VH7oifrBl<8iYKX-tsNvSl<BAUw?tO@E|>`Zmgw%oIGh%-&EWVTeNkheNB_O!nWw8GQ@{)yD@9F8ybztVC>isW?Xy790yI1Y0GWpKH8CK(Zh9!aKc6nCG+WK$_XRWB<XNA3GK|jq?^nblU2+)votYF&>m6<Aw9l5a)4EZ)-pB9*wm!hURDevE1rB6IL*RQ{QSb4Mjr|3O=qDm?e2PFnDDvKVV19Qww>qI(ZSM5Y29=UWcv`{$AOFRo(^(^YnISI#S5n?=5D!x*M@vRH)MBIZF>hn%Dw9P4MFo`jjm#zkM}|mypzbfj_+p&26x~a0sG9$B%>_N6vQY!oPMj#Vg9v;J8o_PAe|)})*8*bF$wbm><Yo1iIILlGrnE$t0zH)Y>V?08Abj>qeh{9h$9R?8dOe%MwT`^&BNKNt!1dk4pL-f{?>WW|49-DM(~II{4Sh+xr@RGm`U0WAGC=7|<ay2V7lBqoAOMB}z<s&@^%OSL6ErshvtTQPR`<c-$MRn!Dwupweu*Y1xf;64KSovTWH6&&?VBK)1W=Ine00k(G$^z{VcbrS>ix%l=8br=<)Y}Dlnb3$lVtrH!w*O2GCC>}4H;OGO|$+O$L_Gl;IkmZAF31LZ6O{S;L-6Zx}-{(NWS5sSQ{}L{Es^wj7OOsRdoU@8Jv8p_gAMFo_X0>(X+^|#jGyhV`bwZ=d!Vy-fnnT5aI9rj~EO#-CjE5KkrTL9XI1f&yaiHH_^Sl^u`sXg^vO*GDuBWw@pKq-GPf-&{(HcovAGiMRmH&k)pBBqi46?o?eSjZ7qw-AYLO=8UGqnA|*^vUj|zX6%TqpD)&zxkmM<WQ}lQ(Bf59hI{Xq2VUORV9MMCz4_4s&sKJAm59-0IEFt)?Q}1n-{vPEYpM^!}S49X0#5SwCBD!K=f!M1=Cx=G+8#K57#B=}`!OCUK0Xv66nJdh1IjLycc`q)@l&)I+9a-6eg_u>s6f|Fjys11dViZwnPo<{wF(tt%h44RN<vCzog-ly+2`dv*#p$e-0>eW-p#bli>+4W8Z9Ra2+EE?X2h_9x2p#uQgSl~gWF_!?bUkjF-n>GVf`Q`O@yCH0j$WDX2PRrgq`xbrFiVjZLi^Mc@tSiSnLW<^$E(43d38y*Q>KY^*@Gl&XV2fZ^z?bzu6@78PgZq}X3bne04(T|d1yIpk0>-;sW`#$c95_ARzl73%6`oP?d+IUPI(;6H+YF#{Owg?xEN6S)Uf&W&G?DlJ;Wdlhm#^q8d?dwm`=P*@~z`0p^E3)QH1D`l7p_PugD}yC;AbH5;n!(nOX*k!qx+EBgsa#gpr^wl6PE{`!vH*#*sD_=E`iRMlYC#&OxvXBGA)OW43EiK%DUvusE&WYAn~mV_U8jAbiYS86<BoEb_7P>bvMbH-+#lp)(h|m<4<4h24iKD?_t-vT5L&%}uyPKdH&o?g&T61@Ud0!17srkrCYS3@KD7O$qC)yxg1Pzs6=RGnH^V?L8m8m_@z;9)YaEydbI4ouYmNv%nc<*S6x^8gkeH|6vmYG`W)LR7b<DqC|GUy&Nv&>nZp6r%Qy8{9UytC0Ht~O?hJ1ip4LL99XGkkt!vgYy0+|i7!eqZ4eQ1HQ0>c7kACB@XW%~Ic)f-)w_#snKW^!NZi((5KRt~>tqlebz>ak+f2VsH}}-+Zk!$U<(dA3r8*RyjR@E4!c63ivW{y^V<9>f>w*f!z>p5dam@K@2U$i{Jvx_Wn(_hl5uaG}<8&dFM!Wdi`}=Rlu)VG43|eJOcjX}^TB5k@Ivon)9hSogW*JyE2?#5s7!(7458EUYp_x<|xX8f{v4EiJfC_hoEA5xH)at=p1Bs@hY=PJ6J@X6K&M!>NqPSg<v>k|9bxOuUp|rT$Y<Q-<)cN~MlPb=3a0F=*XfmtxPz&x0U|!xfA6auqOB};wx9Aq3e8A(Kw&n}JGDdrmEVo(Xqd=2_<1&1ykl}R3^G<cihg*RO_cE!xBy@efY8*f}0W*rw%XN__``dfiK+|DJzd#uOP^kr8Y-rR^I_SC1lCm;C^p*R1#N<K^V+UULCU`X})Adisu+fj5+Qknz*GMp-7!{x@%z9_pM6q&VY|j4cA1{+8o_~%_^mgU0a~AggFli-N*7tr8BA^ctn}IL(0RuHGbRliHz1;IHSkFpW@bQaooXrvJs3I7c(>@weYSVS|<!zz5bVgS<QWvDSC6Pkb09T&C+ZdMxh%+N38_+--S^tzbBlS~f4a>qaH;M0A?-3x*z#8i?*Y;{#wg`ZlTw<0&sbygv_dAKJ0HJEIIq83msv{XS60c)nGLE%3f%mZD+f7nU4LyJ1A%&_%Wcpfm#V#a;Fvq6H7Xwf;YNh!)&x8<z?P-%U+9>j&{nB<J*EUxwGeWMiAXWuwO%XI$D%6X~F!<YyIyCbv9Rkhoj{F%PfEN#8s)W#)7>o53_Qj)=VM#l`z`eko>`7?yGzRmGk#Xu%BiR;!HOPh@YX(odBG#O3h)E&E)0=nOtS}Qk;*HkaFG%Wxwg72pYaOk5>CFP0sknN35V;Q{FzkDOOIR)G5Xy;{r-A=q9G)~4C(N1<Cc+F2&XE4gNbIlP#n<J>%N3I))?#9=<ge4=){s+1wQ_Y<XVH8qsYI1KnQvpujkOE1z%*S~rK3sO{ZqS*)2k@ac#85Wg0`tH?x-Go0a<F*!xueYcK*L=|30X)<5C>qql_M);-&4>JO*}4k{Vm`>a}}2`rbi1#DRbx40VF^$AzyADb{#-0tQ!|iRh;opdBp8$ZdL1N_@XfQyj$j&m!+g1fNk?gsqg5-Z>s^js3EHZMGM3%0y<#J((YS6&3K1Ta(&rL^xi(y4S@Z@Ei1zaXssDs?$9o9pLr0>Z)a|Qn13t+Xa*uM$?PNszl^G7mXSWa?1p^3o!!p+7eCV;i?JcFLL37V7i{YIJ#Fag}#T<H!&emk}&;fYL9$hsWjQwQSdwqy!IVZeIA`YqD6(+E+3k5D@~Jo0ZH=tND#7E^0Ih(a1})!_}u7@Zo@kKCM>L#$1L~^*SKL=!1h_d<iYG}t=GXQB9(3iX!*7CS9Fx_+0t1#ScjRMd4(`78-PbgJ>`g9RRVlO*o2c=3y#I={LYcJTsF0kPC$%NIPWb=Q?QswhNDs(3K%(RC~in7F<gJ5lxPnu-~u1^{S(s(|D)BrsmPiwLx(TszB$%48<y`jyepz00Ea~Q!WPj5eFX{9YMl6kRt~2Th+~DoEFf-?A+zFNau%_^P8+}07Ay<a($}Zux1LHv;R5-1r4g6PIsXSgv^%PW2lTn+`SX)(NClU8{M<$}fhtP45Ibg>4~|Xwxn)X*2VfbRgz;Y}FQG2@zXGelvsFpYap<9$2_8!zA+Tm1eI}(>qVo~xEd*Q}>Il=A;Q089f#RaexGNQrKC?8%;CzQ~ZqIXg;T3%Pv97FPaQkQ2>zSay*%Q}0Lv=AK>C$GW<%l7*BG!mX0LfgL9m{4FNU;N6K@|@`U#X;#O2!pFM6;OXYQt;x1|AX!D&bX--@hNw=4!PfFW<J3|LMy&xkN5uL+>o|nF!F{qnT|_A-~$c{49tG_77)y91<!G1zuxS({=Jb=@^1|vjL3*_H{I^TsaE;J$WZhtP)$<Pz#OXb<aoehpu?^v*;zPl^lWp@M)&%3eNFJ&)>`QaKJj#rcHG1-Y(fT8Y8aI^5BeM<LG$w;j3VnRID)cfZ_i)TZe0OfU!8(t9ECzli3xQcX#b;0z`tYA1~7pV%OvP1B@_rL>rcU9gyHUfiEAFXo&-DU5;a!YvZEYH24R6$!~=4zAsVP>kd!~11~Zi7+n5Z-9VU3xJexi$V3NX^Y~3*i|H5yW4#M}7@3nf56I3J(Rav@0`QNgeC8ZRGLIAji5D^;iilsCzV=)t-Qyo<PEL9bo2VmaNKI2!oXS*?M+~X3J*#))E8C`E%&b;yi>Nf|js_u9cDnqRtWO7j!#JNXz{p2Gy6gmOP*CWMlgElObMogWBQ^F2qST2r&vnrpM~}T%9yn7V@hd4glQlu<BlmxObyFN9WcPlS!0@GpFB3;v6ZU*(^57wM?0du?YW}#C_YM?e;w|Fo$9K4+R{ofdlP$iOA1e?iGgLByhAf_hQD#U}MwQFaQ)WM4<i6r&wf)?BxW6=sn_33@X)UoNNX?48Zj7r}*3Lf&A6%Psi#sQH1+;lj36mX-B~Fi0iqLJ%)khUsD8Ly2<v99)JBZWMHj@LfNit}(+BR1mRGF$t9e`axNyqc@&c`YDlw(Si9NP)fk%$mxu3e0YF7*L1vd|$(_jcL&<p^V^`fLz$Pa8#V(m!4=(+(Lyr0T(W45oB$`AqCDmmz2rI$8GFHZr2$7@`3QUfajQ<wT0kq}JZOWKy(O33-PFanHW@-*8e0BYm?|K=oBpK6C|01Sm*UF%tf8jQYe6b~8MkY#?gQ*baSHX<gI<cbVeA*Mrz;MVVo@HD-hoA+&8$;sRx|aZLQTlQ7^5iaH?j(LwzL^QCCnXV2lQ2Bsf~e_snUd?^UEbzBhSZJC)iG$61nP6DNgt}7YaZhl}BzU&)C=*yPKYTJ}0G~^*E<A48x2e#zBhR-&nyz?i3j&K`nsb(l4*`mIYA4R<yGs+B!3I$wBucrsF57$bhPa-mgae^=?+FI5Jl2pM=R_sO|MzRYch31pdiKb9#%}IIQ_M^m?vtv1<P2qM13%;3S!xW$E<v$2gApyfqX;0-rOH!h;?7O4Xhe~ANzy8UfJhT?dqLhTtcMx;vvB?#CW+I7w$_T*AE)I^+;PiTj0-C;|0W2>A^DT$MTab$Sk~|hw@%t^AX8&*1?5{beyofOB1sio^(7CEFlzetZ|C7Zo<J5HtnK5i~{leHT;NI~ZSWlV~jj1T1sF<&yLn)E`UFC+<d<KNIBR1rA3}f=3oxSp>CV?4yeidigP=Wn>W1LY`A1(5xaf^)@>Q?|>4}wKDN#V`xZ%)<0Ms;4K8l4KC(UAzCgJs^?%AiH5st&FeLv|FefQ<$t!sFnQRnU6DZx7v{49N9!g3<qL>}$vvDEbjxt9ZUjn<dFgGz}(FcW?_4Ypycmfw3n<<X^DJF6_^f^RRrf!BlEt#UJi7(<vl&1S5V-c_%VUVHb#n7u3<1b!qCL!pF#tG1m1v)H_%Lw>kL?6JGcu6kRr?4!B&V#Wu))O#A}w<T`D+ok-?w3=mh91T$gj1vOQ@DiJy(fnksFhv)--W$&0Z9sS4+M-to>_wsV#1Mg!g>i^3rL@gq&6Up2~5l*8xUm!<3;y)IVtZhD<|Gyo%nUlyzFA-&^{Kz0Sj5$iAq35-lHw=LbI0>Mw^9T3&2$4N>8?LBAQS@t@2`scVvAEBDywu)B9*_>*&u^g2FGRRwIAQHQ^k;gBtGG{FFFV>6co3eL=zMefIT}oEigDqPw2Dxc_~4`BUn6+&eue?aKB%^#nWg>~bz|t^2tx~xu@VHZdj?l$XKkSO)hJIyP`POV#F)((W4WGbU8o;!w31$NxoVx0ZUBTD+~JNy*LF2s!qQ&SmvE56<cXDBiK=5)0IYS&k-XJL06<D;13>q3;Q2(g>~0GD0T37u6Zn%^+vueOj42ZKtIRKO3(jB>BzP8>T1#y~xnAwamkO1(U0`Z_qk2I_2r9TPns}NzqJ~SOH*q6nR=djse>yWP{n^LmQ^WVq0SoV7woPS{-wKD(&<d;cCt#q3C%(LaI2mF+ID0T;R97amz;Pb$Ao7BKP?lCqX2O8KJhci+<6Mz6ksy%R1~WVFg+5Fsf(;exf})-oTe3^_y!;1n4_Ww$yQE}W_7oh-KT1kB7EAm6!F$BF(IKU^Z$tJ$wfjE)N4j6|w6l$p<U!S({Bm)rV;u&Bm=x5^;VPL{OVko!{PI;pt_>V-?k2^e73JE+3GFq2aLp9Vkm!%{TfN+D0c^ttPNPLOUU)}GF|`ZdaoZBt1>Hb^?IHdNkj?o&{Ade2Y;*Q}`6)vAq)i|V2`ud_0wI+k`?xIHIU9M{gpVUUSV?0UMq4-*1@N=XGx;9@4<dHtN5VG2PsqKcYT$&#00k5dKgZ{#KbH3zZM$<EY7f-daO2r9D8X0<U1ewERa0DHu__m37|BzuAlw>}AQ6nb-VC7zVV|Nz;>qrjan)3AV#}Iace|Iszbr<9V&9aNK0aX9^O?AYaP}c^(%S=wYMm3FyyK!16A3v*gR5l14U?C(^e2t4p|nP!uzk$(AFyMq4y#K#_w1o%Fck9rGbtu>!>D$uXo#PPe_BA9YE%-Dq=2ni8GwMou6O+SVCGK%Y_eF0UbS3t9@f}~tCJ85iERNAMi<%w)!8IbQrgM^<q@VpUK(&<427deg$kigLOkpvkId_Z3<#<b94Pg1t~}%X{PEs9WM$COGgmyeGnxtdgT2}h5Ck0Fxya39k`_ku=4Xc4fGUXX#(CYLR}#<nKhUx`i>1|QR>vR+5!k<aX|A48tdRDYUvM1Hvofz#00bdpe2PFf9j%#OXs@$BrdPvmxCdS-%esf=|EOMVIg?3VDDn>M7yh`r`h>^rG2;g8Z4F<210h&5O>vXXX2+bJ0vJcP=m_esJRtdpf!K)%nD@{0PV<PhAyr(?Hx8h-p`L4~t+qmCeQ=Exm(;U1ogyK@ldal<44(3NfCqLiedAwWCL6IgX${3l2{QjpKNki;<q!d<1~vj<ky1~O740rq!njRTH_jDaf{Zv8x>#yBO`8x<lz~{=d9$0hBu}pN_!>O}dVQkXcPw#U(-NF~4RLHNL|Z6lT=n(hel7_{T>r)ipqq|M)^3y<aIF!9!~1C1X9li??~0ZuwRzc>^G-3w8Nd}5n1hfxRXz0NEw>j0eQ#fC3xk5CNCFPP48!8wXc|V=jwhuFIbKQaNPl@!Jajf(%r;L>65>A&k8Yoa5<)Bkro$lQ_u`Znk6!q;4#)uejh$0e!BbLC4^yA((hf7FAkH~=Rd4SB$Da<B*3-{QvCDz}yOIis?<Z9fjmHv0O4v&hv!j^3gP4_0+*ECI3=t_3oG+BtHh7h{jZu&PWuJORS)R@FDT_gvotun!ROL_s?|mXm{8XSI_WfH`MVj^j<^f2IChO*>Ub&I98+VRV+ER!O>z7q%+!kzbRO?%h@(>C=ckA8|1K4=I{>Sp7U-wY(!;#5hEcl+w5+$Fj`h%^`+5RqI&B5b0j>7SR3aPJ`(|ql@`x>~5iq6)7-MQGfY}oE;Ut~qC1Iy`JB(2-?aLD;vLJY-Y5$7CkRV5;fwjmCM>i-<y9Oy^xfQ%LS+?mCZ*^bD0f+l62bEeTQFTqq)UwNpUCVie8{{Py{_l(%taj&N{+}=V@q<n_b6M#3*w!Vvvm5K4P`LAsR4n!r}cuU5H9@VuyQeqa2Ae^j={W#Zd<WzyPFnd~2noof_XmN5i2Xt=5tMc>I2&piTc<fR=w2!j-y89!6$$?1m_-&Wm%Ii+OJ)-=eRHOqmY-;L_q>$mBpa|#ou?<74{L0v-ZE`lKs^H(3!Y;~m_f$B4F&mEOJ8GEDwI8d*K52L;Y@-HF5FjT~q90l$3UUsCXnF2gqpVo`n7iiB0=NbGtHM3=Q$xv$AX6a>$AY$XO9U+0>-cSM)>lvj@w>>F<*TX|B46-fd^L5<^3oKQzLQud(cDx<@5JnkUqm1p8=T~Mt*UmH?6s!;9peo#J0uM+ImK5{>%6G)GWF&Z2++WumDIX);akJo3s96`ZGVP0!~`$E@EAzBnSf|Yfi1g-8VOofLL+y1SJWoD^)NpbzpIoE7jq{>AYd&CH}2JB?d?-{4(J(yBC_7AbRa_+g;mfayyctoziP6-NUPZ(HNo-!9+Qb6_@`4EPCWmxDa$B&R3u`tnn1Dl#-BQ!Ks;P|5fYNn%Z^0HY|;z>Gak*b2LwZlO=x~D3Y6O=gW$Jg`J}<dSjnQIt8L^<0YJISEML7z>9iYckm>WlWiEY$d%G6Dr4$e~@NnNt*W|-_wNiE$?r_nT9tz;K-^a)636t!!Da4})2La%EXkx5nh4!wHl9zI9r{^nTHCqnGQMw!<EP*!}AHu8lLJY+g-t6+gPY~dfBT1`(f(eh48!MVGV2^|q$Oxs`jrcW2`NnpJ{>2!&4i$wO6l+l?I(d7b1#05O9D*g4^6tnVH|JJsj*>L!QSy#~F0xEla}_mO{PvxHfqty3a5gmiH`@t5YTie)WshO+=)#8VMlA+n9-uIL>dc!=+QMh1(I(G~<gN{EE^f&aH4(OTb1h*fG&X_Lgd`NQ0$*@U%L<XUw*1!=OQ{c*mjIjS4@ecP##zy`F7DJje0YZBO0o;JSW0s)_H-}mN@1jMp<&#eZuKp~UVU(Z_IpR>j#<xWsOY*YB*%Yna`iQCaG1<cX%DtGkuhVFGa^20g7c_1(p!6u8-~7phFwm;G70vwLbYlqdK!U`^^U}?T7(TEVjn>|c=1ZocrH34yvzl4^M)cmm8LAt`@T*Y+{?(#L2X-0C?^6mX-7c{L%}^kc-?iIcKTopKEycZuORnRG_m<`ThBh|rCf;|3$25i?7H+T*@m?=!T1U(?$8xCXqbMFon*+A?$w?ue4guQpUxEmz>v!RX7XHNXx~XzN%_=8I4<4jHfa>ozePJw?AN4%QUsZnh+YfelW%wXa!up>4)NaL&u){X$6XRb^$Og~nw#b^jXclQf(f<xQoEw4UV6lAIn`a#u#04R1BV}i2*^sVweU9tSyygTA?6ON!)FlVSpSsFOjNBtIF`GAvxlKAJm21FFjhpOajfBGFxcSnzcJwlSi{#!%1>>e^SKX!is8(C%8h5`76R7Qt_{gD{)mg$I_(NoTA%;T>_W=~=&CuY^Wsen;ggD@q(igpMbWQ$CA&0Zj}aVW+amC+r%(2PC}Lf{7NwK4U|5u$WN2J79c7AjLS@lnRD#KnuG$h2sc?S7Xz1G+y0x;pH(x(VkjtnMcGLCyd<(VCAh}_R-)DNu>N`0Wt7vq8_;ZsOT_DB{k?F6wF+lk`OIIE~R9ZsKmFwC;f#9<UW3o_&yfkZ_3%KhO=&Z{eCiosaJ_Fi`9x|M4;mXVL+>@q27!z2F@`8w6@x>A8pqTCV`>pa4JXr?lz)uzCQV=@_NIcT{6Vy@bZ+%!ZKjSHTqm7Obyc+P_eum=5X}qhyRD7UxTGnJadtN1wXH9cpn7BE4)?TLe?0c&NXKoXaD{p970LxUrfDtMMJ>-%|1*Bb;g{lP9^<{4>KLxW%p9uwwE^+(?o>2yKc2o<wlpCqtfrzZcH8^82PP$ck3+8%(nr}*P5MmKCLsXI?BEi~2Yj)iTIuNuq-_{hyIL%BM>P#VN^t$Qc#%C-VP~=APH%Yu2pV5{!V2RUn5mK&{1rb;BkKOI=3Edv0C{ZFTpS3LIpQDSwugmYp@p5==S(?Q8K27m^&uZ8xNh#O|_#=*Op67M^XJJ{l#zq^R6)U57{NCQ^K1dBHy20uYPm~9BEF8(!>;CFP&svrEcISl0QBzB$(RS^QPM%NYZp%%7u7|u9(2=HV4@rwuP<IylPedW1{~+d#aehhw1Pluh%y+UdRZy%>Sni)VG{GG~A>i1x0I0?J+=0&^cejGoGTX$|u{BmX4tFKBi0P7)y6*xIe-_nOpnNF)LJVliRHJUvHUwC}dI3io#)3466GZ6Qq+5<<p#azSQ1zi<gp`oAwn(mpEttZ~@BqTGEF9>bV#B3Iv3kE*VV|`lRJ*18Ms&ztZ7OmAD7Jv;Y?94IsN{&SkrgEbGx6z(K^XW)0#i8B$~!O#bkWBogw)E55|(4hN!M!~XVSTA0#G9rW@#1Df9c<D>cXq4yd<GKddzTCW7xLnI^v1Hp+3esPl_I(i&H*B6mFCF8x%(qj9egsUWw9A4nL%M{{`5dWrItEj@o1ozJqS|KQ@W5Ao%ua!*eFL3TfynEybcDaT)VB7!A@Sd-KtDM`5q#8Y~fbJB6y+6sb9HN?$B0B+s169Z+a)z+6|*QYIplvjM6Wxte;{XMG0p^7&GS1lTc$wKdq3=k5I!rs&Hyh8gE{Fr`ytFsK*yOvxw_ATqBL*Xc-;-nxB;Vnat&8C=L<ArUmTI!#|{*feb(8gVoqPbNz>mnYLdUWvxy<+upYzI?^T<v@SycF!K&A&b=knJMQuReWAS{Xe%%v0=!|=WQ#+n9CT=Z!<qy&Fa>AaJ-cr&v6)go+TqOZhFKpJ`zRj-KPgT0l;90i-iGc*xFR9P@)<dB=nYo0cmC4SKgh!S}AqfO=Pur5#ZeO9E8l5LH)x>O3sp%BL4#k!<g7huE)Bh8k75fCkqd+rYO$L5yBi%xLyjkmf)$o#!!#4LXoZ7-~x=-T}MHw9)#(d^-alKugmC~+FUtwwcJOUy}4GcD<b4Fz&<VxvMk{3O}&&JLlQl}O3=iQc>7S`BYT9GM-a1Ift*Q<|G(IS*<{O*`ea)qttQ(%KH=y<J>Gc$yLG{3KOMe!v|~jV048!TB{19xt$eTWZ4WDl-dqVEVi;u7e_*nyPf>(yCK49`$Q;eR;R@tL633;2V4IQiX(m<$*K4<q@x`X9T&}Qwko;@EM>p$cuC8&LNB$RxlNy<|Dx@GCG_1##i{*}4Pk0dGqR;5ueM#o2(hS74#D>{o>G-(CuzMU{4g#2vg65OmvZH6MKQx_Ap--k3SCB}E1r9?f7`5dvu*M4ZW)F3RGIS{8>Wk)Q<01-wguxE>hVcTIK?la;3gpZf!s!_NCYNsJYo@JUztVtis{Q_xu-dV&YVgS68*tzA#`;DELT;*5ldRTlQnG9Yk_E2JBT<EG;5rOg?5l6Ua}D9X{2YRk&4+{?Dw|pnblQ=q{L!)qxNvUttwPj&5@#CYAbn*+#u^t`Uc??5AT-h$<RibOWEJlqSnr(JMskO`lemuLl>eg&gD_WGlj1FBZy;CiybTbQ^v1Yvj600q*{78^cnGwl>L8KV-J@qqbBpOJo4edtnjN}8NOgDaloYa;k`bMcK9c5t>oBQ|IgQ>`@xi!WW>HVy&5m1bN%XDUwD+K!Dqx>t-DhojE6wk}&)%Z`_N8eGl~|!-jbmge(tYw<q9|M#$+OqK0w~-74)osA6yg7)({!wL|B4Hk4dqpPuzV0VO-RqoR79m~sm!sko_+r&xAl$Pz}P}1+i*p!EP;)pygZm`#IuWJ)TO5u{V*bM7vW!+J)qshuH!&N%6;#3yrtpBefX1DI&Bk?_6njEe*V=Ma7fuQoF1o78Hr1+Gxl(3bIMrUd{ZiBG)QY|zzay`g29qh3<NTeSWhnC>BP?h0`DcGl!7NHI&WB@4gw&MqC7xiPXGbpRx8I6w-Mx=N{fBw`?j6uGou{+G_5b74r)v;Sr`!j_i$bFi~!qDpjiuAylhI#;zG$t-r%aa3Ify|XRN4=J~jE);%)V=l|zgPtNVaiaihW^!@i4g?$Kde{GmF4{4}2G!;U(7TwkhrR(&wAMHcCgv|vUI>Q9iba&;CHa4`NtwEPX%9%{#603qAFO@8c7+NOjdG9KoW1)PR>N6KtFMvejGFY)2CZcMEB2yp(nk9>5=diB<rF5v(i1=n12PV`*Xj+hdh6-QM|n=%Vb$k#g2taS}c<G9PbbYMzKeF?I=T&Qe-uop^DM`M@r?}|hSy<-$@K1C{F8tt`8cK#YR#OJXAtN&U_eadZPgjYp#lE&BjTCW!58!MvG=){Pg*W08CJIG2Gb#hC3kF8MbkQkY?Q%7yzM%B{^*SRW7DAS5)t*;!K#@#UD0#XR<%{Z86o$0`XG6tjfu!1=cb71jc9k^~c#;hZK`Jl(li#mA{xvLO+zq=DS2kODug41X4^psLmC8AMfm^^P^7kw%UfU2)NVsnH~Q<}>AX1Z@um8c@(f^HVkmKDPUom?M&KPv_m^>w1u1jWaC+%C(>AvC^>PBJ4`_H%e-$m@W`jJloO(kLlu_lMd{cjdZ6c^3lo=`HJR2d&x>x=GxeYFT``Ev<NT$MXGIP)>Hq0CD<3_sMS5OFsX^#^*2siUOw>{UIe+n6WP#^t2X^HR#f8j5B3Tz+iBrGzOE=Xty#)|D#X~2Eja>sr?&ZWb*1Ipc|sG9CUU?C8c{DLxhQ<%rOZ%O)s6?f0b$M)(?qN&HcoDcBWdKb{fQr-3~Zp@cvaZRPOfmh2lk7GhKTpp=?WR{CBK0nR5wLbwn+iY(rz^mYNNEY3I&MZQ?e8@~?X`EO+LkH9%djoXnOw*lDZcs&s;l@r42YlF|lmoQN`C!NdzN-dp*R%M}faoA$<Fs$-aNcER2zO4Dq?RRrR?o3*r)H_DZ79B^<joXfz8CD!a3ycCfA1)EE@dt(z!B~4cH)W#t#l4Gw$+}g+U3g8~#&7fP*`m?+%BU5(G2i2+y+Tr3OS(mM*M;8s@enfr>a1m}C$J_w{y^yAe+Vuvxb3KX<K#E3*2wVUL|KA5g$5_9!VIPz;X;PMt_5*o!qsa7E!vxyw=crNbt=8^@pZ;+xyOxvT4N?BKIHQG$lM9Nezsv|`_CXM4C<P2mMfo|3szTHH!eB>aalvq;spX3TsGY%!?IRBRT9;o0fnQK}R_jjROGZZqII<YGULRU9BLWpq`(Z$uVOsePFZ%(BA^wJ=TVvLD0UWjAkh0W2=}vJiYPHBIO%sngG$l#6EpdVEf{{Rc_@8GU4o^nR3P+|UB|>2@X?4(3g|#5e8%!|HmZTdL$(j&0CSE|%|Du2^J$4o@%bn~gL?z}$^bZUfs{m-CI9d$7%n_FDCODJQE<wkVrzh}WR0@})``OfwMg6c9U69J5SG2bt_e3XU!;EbwXMSXeC_S6jFfanO#%=7b9M!FUyQ>8y#43o4>L*-~ZpPRq5k2=~&4ww1_2<{HA^`%%L5^Li!;Bv)<e#EE-S8>ks#VfjK=>7(kA%%DK`lt(#)?=3Kyd?(pmeYl`s8Me41fIAJ0XY}m$fp{fN;2hs*43zL!9~F4K#<3a{~JbsM_gh1yZjYP}Me(ekh_1Qp<hH32FjNY9Z|0M5YSD4Id>s$oyh&ikO6Q8)0kur$Sae$e{;dD~m98oKmj!Z#<FJBFnS&DQSUAxFVe)I@%->W<SJ`9OQa+l=-_#Q)=uYAq;@QvTGRLY#lO{z(Ac~jg@-va<2b~@<*}}55AS$!I=S^=loy{(fLQD*lw}uinZ*6AXf~N=V3lc?3O@#W+H!rD`(HwB01)tVvXwTJ-}4Z3z?>s;uz#6YOw+eFwM(h%~8_>#+f!w9HZ%Ko;)nd1!cz57-i)K8y_7srrcN`lPH#=z5NNY;SYL81}UJ%zv$aQY;jeP;a_?Nomp(uJRObqi4$!v$zcp{<v0(Ds|%mr&+@A70}1K<!c#FbkX$;@TX7SMaz0wj&cIkaOS)_&Cwf@ne|;u9<YhX(&*SOCW@@&=lIwLLn`HkDH4C%jYP=vNs>%;fRFN1>@r@Q%jO0Wl1UsOY^;O8CDMATcH`GS#P|i*4Ka+EryO%$SM8pt;{T{%#yh}E~FqTEXLxI5Jz0L~X!y8!QCumOgW9%7ZLdGi*u_-K0-=GNeF?qZ=OZO0770G@6mOtqL0bBtDg=MxcPqNqs9Q%&wG1?6c6+@GNUU&6mZbmEzxL|pap?0o%J84DRE9%X$dmk%x48m#c^0xdu#JM>X!`Ezgl9Xu)9)4R?`!v9oyo{6IWp?1P&b!2P7B`S@)ELNfT^3DcfyAOHu5`#wKtx1o?nfjEsZ?|q@D)|V98YnA%@05fhEX~buItB>{Guc&LBy1w;&CWlPmPv@;9{FqhYsH#w->Ouz!bpC)nTtgu2p8k<shTsvmKxec^w0sN_!uU9vbfwt4xvLY%0cFV6;ZyQvFlW=`2h&J?11X(%h*dZKN)~8OyrQ%O0zO!uQ-N<5fR~GAj;yOFiT(eiS|9JdSVEGSn4x_m#2EF^JOhoXAcA80$*_la-$ym(bIxS&kP=;&xiN+-sb&j?IR*#w(4rcJigKj+c=rY6P>%gv&v>6fQJQ1};H!y_?hYZ@Y3hP!Dv939uqbOA_$D^2+VnH?EP+W?>OX6sD8IY+gl@<oTC=>_%K3-mJCfHzCOQm?jBq!`y2SJ|x?~(70uy#q*`?tnxg)qQwT|3Ia?`0#64=Ahph=^XHp&Rh0^rFm-hMYwdx;6+8BQ-#UX72g8^$Jk#tk64%a%@3U7(@1?*dg>)PS3wwUWiEtv*zz2W7+Nft13QCjJjNA>J`<OKtHMVy`n7QIB@^b9Cmg&ZXvs{1drvyzK8#8@qoZ#Tq2jn)Q=y}L=&}m9VmSr!?nyi;r3_hJF=fP1^*a`Lp%>)#RQ*DHA)Kh_)?ARO3kq&ooiXUrijR1+;jQU?Qgp=M+o0_oOg9}$48Iwo6qzi~$z?iQyK&ts;$pC=wvLBPMwOFE(^#21K?0RBBfmUD{oh}sD!}natB;j*pT?|aY95juUqa@PaLYNh2=1~Q2oc1KN!Cp)_#04);R7gf|a7vxHCU7F<W@_bH1}<lsff)&2!)HOZqfih|JRehXCr|Dqd_aW>#4l=vMhNwuRvIN8eJ8CUSxG2bl=|J*iYXA<$PW%1a&X_D4@wlO6Xi6cSZl-TTQ&L0*m9m-tnjg#aogp~CnNk-D>s!UcFj%*aH?Obe$F`)1LL(9AW+d<2xM=&ozoeO;~A@A>CB~9W~hzMBa3*+Nf{aT14@Qqapijxev<t4(*aiGx1#79=;!QA@Uw3&L&|4rJKdlK!a?OZG#JOkhEz+)Z}Dkm2L+1V1fM(2^G|f^aBNLpE!ssU-qv=e68n_)gH5iYuHCLZ?lol-Tg<0Tq`%kTmul^SNFfKklahdg37dput}7^~D*kGzORs0rJ|@%TFy7}0R*Pqc$80ek#i6N+Bb}HgU^+BLrZea|Nv;IBjiW(Vo=y<dRe#Cc=B-epXBe*kwu*Tu?~G!&E9R_N#b%=R;P4Eg9w>{IU)MiU9JlsPKv9UN9VPpynVXCeTxc*Q`j@LiEW-WKMRoHrkkd3f7grvixaI<X5nN_V|Bf)aIucJ&NqeYMelXh2AZ+(#5iAxo{pwH&*Yw34OI&CNFyGEYf6>rm;Ffc<@Yev=Luj44?JkZe!=Tyu>nCRj-X^MEAjrCS1WhsHNY*mO97q{BXvlnWcx-9J7b7qNV^z3m(S8dx0(`SXsE*ZkdrM$Ssiyr&3}zt*<iLtv`6<>W;4Z!Ofs|<Osz8|U@{uW_<X(k`B;@1X75PX{{YUwHV7rY+?G2GKbvHWJBD<|iV{Q066i}8btwkbbOb}X3VB(kvawivMMO)?g)>iKaUb)uziX!Re><r+_<VwyRTq=`#HR0&7v(?zOL<i6#bvCdALQ!Bk3@1O!8S8`8SM7)y@Gx-{>lHklDfL27i16@zkbxde$r4t0T^OywP1A~lUF?Rc>p>P(lx2@Tt@1j}{3IrAK69;QPbV>Ns{Blwgt@1LbZ@~gnhJGrQqe*b`>&ycl|B1sIG3Sya*53~pLJr#&wzBJ-#OKW1qhyQS@jFwE5%pmw_UiOp(B<U+E{h3@KDCJqU1Ip+=l?wcy<U(5)qORvc3HjFsPE_v2IN&Q19fAvoo5HGny<*Q4am^DHN(?i*LD2p_riOQ9n9di!ii~=gZHC{k<&;gVvz)hgyZHVpaqp!Q(-=VOS)mM^VnqT6kDzxlMmYt(Pn#arZ;gls!Rb62iwes#-^(ve-{~R(<pI8Eq(J&@xSZDkQ}~_;X*jsFg2MNA^mh98t2K%njC;e>yWQib23({Zv*xpVt)ovR+%nP}a373EXxg7=eKt^+i3TE;GOqC5Tr2ZD#HJmhC3B@=C)WAXeHgA&R=7Nt7I5UVx>biV8VnTp^pNLT11j)bOXnAsYk1ps#RNtH2uwa5|vmd(L$$gxBtKI&0eFMPM(Yd|7NFC&(Gczou~&?O(7bu(_^-Co^{Q6y7BHV*Mt3`%Td9b0X4PwHYUth<`;;R>~16tSNKwJI<Tw3NQMjiYB0iL^Mc?c&p!T*x$N+j8)%nr{NF<lc9YyEXW5cN(W9`wjZ+qo563dyPv0G#xHKDsj=JnTI4o7u@djA={hSvPW_~0`7gudTqV+%FG<#)osCWVP6ntQVZEibISp-*<^UO!k;d253^VDJxoA9l6=W)?)dlICP%CV7rp!edKz1(BG}}-AYXGig|9_nZQ`VS#5|my?TmJYb^L@Ah9)FD>`rDzKW*pZ_7`YRty5V;WPDU#$un!e3wBxmAg=8ksTXc6+6&UQrlJSi2<8Vmn$c=|m2RFz_`@BH6xe`nV<m^a-ypFnkZY^if7~Hi<M~3&Z1%U1JP?y>rlOXWW<cIV&T8OFW&^J3etOO*I)-*in1_pN^KMcS%v9oX<Cq7|uOHxzV-B$~>dm)7kFs{S1u{}&|3Jy1A(L&XEVmuy$h`P$-WCJY?#V=I+N@d1GXiO+m;0i-`1?RtP|JvDBo51UzW$s+mz|wcd5T%r#CM9fZD0U-#CavWu&PGZG5-9w2>yMAl-YuVSU&_A;-8gC7>)UriQb)nk?@geVpdcFMxV(pOt}qMWU&l7=xBbqFVFW9UB!;qFHZh9LyW$wM5iboJ(4`rc1yfG>Iwni8i^pJ_?tGR!QBZ?_6V+a4f{%h3{ApB50bqTwg7pPiML5}8Q8;R3Ck(R-<zr;6rPmIBkIQ5SszXzOqyi^t1ZvaO`>$W{319$422RIF?_2-#<+lCNah>hK5u@BR?>JUqUS+!PCqNztJ1hX<m!pe^fCb7!5}TH||E%pqh=tujxj1c8w-gv4s9bM8xDML_7>xAEPr>^-z1q620hZ^c%pioC!EcTqcD~s{Q-BxYH?F$nK~L;y<;$_AO9~#_a9AKq&6<`86w)5!F)-sLUew<bHD+lGfcJOpIiWjsFL%N7o?4ku#DHSZLaML@my`W#Weo({7kd$7geuKRjj7!M6acTJQ`W@X5GIcPu)@sCLk6DEE=uKp&=(xQB^kQU<U2e_<Ih1Gq!;uTg;I+~=j*<RAxQYqy=W&FhF~}G(FZKzcy-z;fa3)oa8-cU>q9t*7smx(sYd{Gm^0P=&|&^=Xm3D(U~s!W%^dLaCs$?msubDi!=o0>{>@=pU08RX#mB1(&`_l+>h$k=FYqo+>JyOBNsCZ2t|7KSANn>Qb{mvkS63-e6}eso)g`${E<Re!Yf9EGLi40DluH>q*qkZ4x+Gs~sj2y)!}2&qcy-w2D#4@{VAEPQD6sEikQbw7Bvz{}ND)u>@<pTwykw5*v9K3aU}V7V?H4i6_&@Ryk?3*Pr2Uy1gChYp9s==T$^dc9+7;4l&2WeOjFOI=@>RccUyPHHq+esrC=9z*?NfmitJa>do{EAfLl)2+Z4qdA2WuPLyOY6w$^`Y3F^nx=qv7>9429rpZg4<~y_{_Xig0B|OQ065bHMBH3cMEZR(yk@Aq6uzM}>73;fQ0tM*aV)yW8*o?|9$$H3hwRi&QI~x?%nA1Lf-=Nu-oAiB!4St;f*5@p8NzodvH{Wdu(IUj!nfQU-%(q)o~nz;KC4%us@cona`@kTIZ;7YNkqV4V!(zz7V6=Y^i0JF=t6ER)`}IM8{?5BsEBIbMG1%b1P6$4&J@O==|3l0-=oe}5lVVt-1VPKpQ!VyEv*LHcMdRXDZR>xLI9EYB-M4NJb6^SG+#rsuWWON!_J%EnV?06gw=&Trj%#q>9i^XB`@H!#7z<i6W;ZaMsOUPLM@F$eB0O_#@*>+0rSf`SgioMP<X-HW~JT!sWjNbp(X`_}Wk{(Aku!wxcL1T{3kb7jT4{LH!M_wLMpW=z(TODRq6F-etA<bU#d(&jcHV!+4Fcw;lhncHQ&ARg$Dft8SPJ1~clZA-;aw-US58qJI3zsuUm%t=wx_GWo3Lo$A)jQ#dbefe|M`Z{TjY(-@-UgV$AZdZ|4>hb@rdaLC#FxO!S9<mp>d(n(TB*pRre{>uV&+dI9?mg0CtK8-~_GlS(YL-WGjyTyNHJz8uq)AK@H%;1?jZ&Z(cY7>-vUI`pqMuIgr>Se9tv(ui1s&WcElj``vNPaBiG2!vRyyl(KYqIwz2QqM)Es5CQkT_dQ<*=bO)tG19{tg_ynH*od9#|QyNs`W7Aq7`kpKcIPM8o0IRK=956(v80g_^cNCCN(;;}m<)lgqOm9>Y>d|32G3P)c@bE^f}3u@rdfeJxje!;z<u2$|l&U@~==g>A2RrtS?LSK!%HFDM{l$k^73+8lQwYKdyYt*u2$@)&7Z)AoW<R^ND<P$$^g})aA8Z;*M!1e33Fq4?cOpu@lhJWRp?pDiY@<m=;yJ?cF)sW#kI939~<^~yau5aa99H~XggOHhLS>|0v+nj5MdcO5FIs>}3`suScuW320+QxPu0Y>qCtOV6H*Y8|o&cECE<-5#TXQUSH@A+=!uqCy~9_K1apCz-4S$@50t7ktDF=K-nh^X40fZgmWNpHw&1!sNlR#`eV*Br!2D@%r2usv0nYOA!B){<oww9UlO3fa}W()@N82nt*XryS78?^koH@3eJo|4S+<1LVqb?`mIe^f7z*=Iqkr=}25ZTaVZ8@7?MdS|6)ECC^kurw@mi!b3C$h-j{hHOo#o5_vEe`N-p$y+<Mn1VIo4O{Q()p!sr`M2rRVgkLG-q45j>QH^5&t<23}cM~HhJ=Jkg=Mxz{{8F;qbrerjDRn|gDZg@dqEbLq$3xB!hK>}p!v@3y5F*?_(lS&4A$=oxvyc-Rj}jc-Gv^zHQb-TGL5CXhPR}#CP1161r{`%4?SNw#ev$<Vx=M<nmV;sn1UpcvoZbxzNpNqhC5nKFDXO~dQRyRNxKKI);qSgf+qnY-L=h%TF+}CJP^Ya>ntav=3SwYmDrIL*<r-FJ)!Q<%FdO@7*LZ{Z-mJ!qnaOcaF$1E9Ec29<ozkIkqlRyX*0GP_I$?^luCiEm1I4vtw5Y`D0>y&SuN_$VU1F;rQ+xGX>5c6=Z|1I!GSl8J|HpgS&RJfyv#UQjj6bf&#r3<~eH4F~rWO#jm9E~je?Mow;`g{Z@iunkTcp=&@1)(-)^fhquN!;xayXn??fvW%n)&IOC7sRO)tegwd(nXhE<2Yc7H>YD_%|C3$9qgcVfb<BS37O3-PHHx%P0M6t>vfpm(p|EEjH&YHLaKP)3>_XvhLcbOIH_5lk&R^mA9LFg?eZ*IdiJNuSefbuk)rjO4K7eoJYfc-aEg$;N>SLZeE@)v$p6?v&r~+oO>3Nc@MAZ>K@J)u-=W$So_tbw%SYdt&Fo|mblb*iQHfy7u|it!!uUvF4JlLHy+1+RQ<1E(H(Na01?g#FL4tZ-*B|nG<$@jIgzpC>oxBUwe-$g_itFJP=IzD34^I}2UfWc^N)L$X(3T3G%`_K(x=2pwlWzp3_}V((6&tyq)82va=RFfJmn?2X`8T3BDtw<6Z~mGw_x8EKk*}tFf96b6NK}w&dYX@G|#%n&?xLY#(0x5&%dm2dAV?4dD=~Z?V?@&I|;%;-zA4saiQLH6&gtNdw0iGe#NJS!VT@icUg+c-S@1A29Cg<@y4mN(_CK`xEC5Y!i4#yuwUg{uH^xDhehL*l24Mxa~$W&wd}Ul$Z_eo?4$$>FL*whw2r$v{@+?_2J_Wf{<m7^+hy6DpSJTut3UR*tLi>l=0ND*|6pyqo+V-5S=0P575hVxlwwaZX4vIPwwy?kxVNZT+|yP}dO49Uumwe$%%AVz7FC=E5`E6DW1Bo6NehuA38V7Fp<RBfzA+~d?bz5LO@k|qbB@KveLCB6;zfFNl&?^Qyx?m|WpKwmw%}?tY3-eIbwN4mVna{nJ?o)I>u4F73O(*9f6mjf9=b^G8)=&*nqXVhFk%K@552LP-&9RV%-UW4GJjw?U3(KdeU25+!M!$2Fw$6}Lg0gaSB{v-CkO&{Qixt8x>cmW{M3AJzD~Ozi7q;(vd~JJAS+R+RMW%Grju0KoAk;?GS;KDn_pKyZT&iNhb^6z^S>(=EDK3Mm?V*O@L`2X%3L@pO{u58tdQ%c6N0uG$3-MDQ5s4Np}MKv&iC%Jji5jw@}ZUXG*P_s-5al+iWT#t!X?N@CP@3n1i3gr8fO&eh(~^p&WZrg03w1NwqvtKD^yL)Qey@Q8W^zwjZAb7f*wrRK!XRc5;#y`ApiqnLNFtn7yvU?_6Q0U9*f7bVs<<MJUgnVgIQr53vX6!>`>}byJ((r6PGOs#{>!xJb!aeWJIto&s;Z1Nea%!Q*cPO3zbD~@J=bW=wj@sNU~HX0Tjxy&n#S;l_}140dDOR+MGZ^azKf_U939(KR<<upJzA441dO!dfrp4t*usTr(LBP<ENqU13Sjr|GSrIC#$KO82f97A%bWDd%+MXU<a9f3R7zJ(kAn(HTpTP@!)ueKUPTctw-h{+-AC{;INgoZm5%F7V5dAkKMH8#g;>In%}D}he~B!p;9Rc5lf(#IDMxs$8pT8%FFTYtoF)Rwq?$(UuGPhTBFgLtMQ;RpCws}EcBBQ`;>g6I;QEtm^>4-K|5rAVOS!>lk#{l>{c-(63r4;Dm9io;pZbt1IhapQ#+MKomLX5ly>TbsZvWNb1X;GVGqrDO?SJG?D^|&swQtXo7A^4hi;W`zFWyaBEA?mW_*M0l-?&MA1+0eYLZA8Fl5j$mc`QYY*KopS1x3rYFzcOTH4;*<*F0RP*6G>fJp-SHwwehBDoVVVR%6WC?Gk(4J!HQ0~V{*@@L5`%lzdlm<)wmg(|(WY{l!`rqTVSrM&jXGRl1-hao~6St5NW9CEOrqXtR?0tsNuPqtlzHYR#f=BG|ieJk1LN_9-x2?VjN+B<~uar}II96=D=Fu_z*_MD?snLd{#KY6%MzOqAbgP{C~o{2jJ<b^`{C*_{PDrS;nxJg{2G~2KH!<|SvFWcv-T}qzqZ^OTKd>fyCugug*>5y2VQg~M<8zvcp*<5G}cQ{ElG!!sYqXZH%XrV?A9mLS#haxgCB6EUOQVNOt)$)W=%lg?Lr{m}%+)wS4r=+;bNgdw_Be$b=XuC*Jg&3%`PfSisq-cIB2~TaA;`zdq4hj`I?UU%(sWVBulDN!jD>QLBb?D9dvQsF)c})zX8}w17TzWcYC&XpSQB<~yYbnu2@s!9B2+dFy@Y*W7qXL>FD_Mpr%`hBKOkBiX-rg(EPVM#RF3DsNOn^D1;Lgw#<Dt&ou`|BdqjzphsF6NW%8Mpiu*y-c8daaGa8V<Tm%J^Q&duR`P`gQ1*sXwNUu$1Jog~pV{`Pj-($;09cH;R7ts>9voV3`is9`B?Ew;OH-jppaKesxoCek)cx4<iV0k;!f_ZDAt)yA}Hll0QnE${7aKRb)Zp-SKa8ZWZ57wJtE#(QeD4o<@)ixZtF8wIo)Lmv5ZDZ7;|=az@*yN9JZCPJQ+5{r~K`>iLH2;8mL7VDKDU>?+2uh#c=*LEk?a(A|>$78EAZ~yPTr4DENZoS)KZYyoLk|=2$N=x36q#HUP<2&^~M_+pubE-=M#bn}f6-G+cW|1QYO6P8rKe_j2w~xK9(2era8Jlxn*`DQcwR6jwi=X2$K7BXjyyl!ga0Z7oYrSEz^Z&#y?`-*{9oONfG=Q91K&0ozwYSJ^rEja#6qP=<VFb~Np82X=F?{6tceqyX0&W?*!5{B(Icsh*DO|M3F15gl5(6|7g$Yi~JZhKg{jcM#+}O!pKUaK*5*TC3@y+(JG)ekSy=<|Vhlg97tt8lnLsI8^#+H-st&{>r5zZ!~FoAJIG$#<qvvxUWC;8l2jwE}2dFj9PK7V&+T(hos+IlH*8Q-5Z3tC8K65`n@5sR`|EY{!0ELK<lW(z81ZmWZyeIyl<zUv8|To}r!`%^ugQd$^V<bOtcPN_BFYegcO`MgxV!QLq;jC#I9cg6rARl=CN=+gGi{5qD+y<M7~@4*Vg!DBLcN7F!b+$ERsNu|DfNuSclOP%dFf>%@uu^q3@hKU>p=-|Md2+)BsNp)lc%sD`Y89);i$dtqeD@5{mq$%sTm>$zNdP(av*WGc)7>P<P1j^LvjYe6AXS7{tT#{zUm}y?TV4Ym(pasjcA@dlSr?$(b;mLs1HYju!E|vozOQAMr44U}a`<s|$x}+-vOYy2ZCArbFkEvqr?Ru%)<zB(m8#Vn*N<G@$m%dU*+qkm1t{wCrBTr0H+QrUoo2JfJ7j}c*>OM7>$z;J|uCx{AzF~4vC=cdyF&opePn)#zal^rljaCc{Eo={kDbKR`!7jQ-qZHCe_0#OM-i!0Rn#=y;_67-)O}l6#uC6?{6o;(t<G07pwJE+xiaEB4#Tv~}o=P5%tEOvzE2UM(<XH+T^BPJ4sf0Y6)SP6a^f3_B_Qs~^l0upvaNIl8A~^^ubwm#p3}68un2iAXXK%5JV5Ej&Uc#xxN?45aJT3%+CJl@jVuKx|Z17Vu(HDYxo3<-(Q6mL{3S!8S2jI@&L`L}0z??=1SqRiYjrPk#BL|ad#^_NBrIb|T=%{fdV+xBabd6jt60GB8+5j;oaGSu=2-2|w1b52xO-GT78{_CCN3QbtXi_JnXP78{9?xhrNjw;Av^VIgk^3YGg+@fBlxd`?S6`gLdkkSV^F%UNL}r>yV>3E;yq{GF5<)1ISeG?(9n!YC;8kaXAoo|(`V-fm8?4;b{6=p^@W>iwBX73+sr-nZx;9T0_UY{M2#5XUqF?{3<D!sQ>V&f+K^B)Nl$nUaT-LhobBsos%S0S;*$wi6@!TaN2!On<0hDgvoRCb(NVXlMe4<xtCILn#M7^8x7k7V$uwsE}Hi<|^gF@tb{C70-LA_1wsK#FFp~;%hXl%VZg5q_<3O2wP;RYIFU?GGPv}=WtoRrQ=;Kaj7IWM7y7pZM`F(i&v=ptY9bhP_zqBaDgg&|RtrcX6W`tegHKMoQ@2_nbO(veyWxjQyp^R{g!IQpTBJhuupj1_+N%5GMuQbBF2sJuEmKX2xX<usLsSuD4-tQ@nrxL+N`UvMvKKtW*`O;@*FeW@CiJnnzpzB)<e+O^c2<~mir*v0aOMAAvV-#jA-4KU|ioLX?bpUD*mS7!#Jf+I2w9LQ{?xpFI)|1u;)2kAH46WC2j(VFa@4|&F^%s=7|E%+mTL~6O!iPmj(+E}MtJA2Zc)Ho2*X9KaWx4NBl^3}<AxTUtem09-HKQ>v{kIM06-d3zpX3lbG*weYLMsJP&LZL*+JT!>FQX5V;D&?N~mismn$^3S>+UogcADGZ_stL-&6^;+Zg-&62KmKXvR5;E+0kWy6bT|4fqX8g*0Fyuf7#fgBMDmbKB9i6d2Q&i<(T5PEqzEOFiD-_(Fw!8Si~<8AFat2a004R%Z%=9bxIUU>pmgbV9Mj@pc-S&gi;TA-IS;wAKJ;9evsXytL*wK>e*rOdU!GKa)4Qdt2SxOyV5Ox+dz>W=L51Wa#^E2sgY#K<FAx)NP<?kHAZx^<MFKmoecvFG(x<gR4KM99m}fw@G(vmgn48`5-{>U8?nnxfS1V3Z3ngc;BijiDjti~1s3DmyoLhX$RzRmLKO7;_A#veIHnamAsM{SAy@rzsWpn@9`!TN$ULc9-WZq)P{3cWAJEh53zd4Da)ShPcF#MMmH`cX)@;KXFg`Y^mpNu>(@c!<p27^o`k68k<n&e?s7*SS~<L%X3f*V4l@K3(v{e*ViAP9NOM;vbrTK26%V>87qT3ae(7~5xoXvwk=?vq9YPm9aq^HQ?=QLyD3DT4DuEz}eunm`_+4GJKD43{+gITH9_A1hw8=GC3!V8J8c%GZf^^F9S@(?%k||JU&`hJUuB(k}5$@0pA}AV%(hU@SI)WkYowTNU`Ka|b8($PH#<0JFXsW0%FZtbk(l-5igQHAt){(&Z|ix1grYSEG<^0pJg^!4qT!6dR9ue9P_jBlohJUp8v@U;c4Uq8%G(E2bo-6&`$?63V=p=k+o3_k;3G9SKdv^Eg(MB;1M=rjYneMq@OEsAfMVBIa?4hq=W*X)lkDxV$Xg4_G!#b_Qn8B`p9h2$O?c{%6ejE!c9PvN<G$A)3i)@>$hqn#<r~TOv{DBe9B@NmA(=*C)Fadot2P^FbVHwZH+up@m(1m0Y;%VIav?lo!c27egC7dwVSokYRrO#*e$ajuqur+`8|Td-$LY>y7rgKWymCrm0riUSF)M%E$eg5S{snl93l5uq*(yN#O4>5pQ{C3u!9M9!bA;Bisw2T7FP?H-`3P(fIgw=2H}Zs+;W6mt=2k$SDH6I#$1FNw+lWHB^uZV7_YI(>hNWW%!aeq=_;b)?C$g=hFT-v??vw`F}i5JOgcA`eK(UQ4qVECdH|ZC|yJC8#i*CzwtgCm34PD_$lhwf&?aag)o@lBK|9KPl0+rrr+A#?+4B}qD=dj5dvkQ-V((94VW?;L?``3BXr$(#l}NRLx;hmm691Oom}JQ?X<iO?1l~?F2@NegN7{WgbfB}8#&{%p&u?FyXd@7uSAO+fiV~>I8riWNmsXpP#o*+ct24bmcxMaN$R(IR>YbYK(YWPgU)HS97M)Sv$FmQry=~GM&S()24VW&uqzTwS+&A+Z$=Llu|Y^2fjx2|DJBjq-~dzN-&3Frd0B(XkZ<L&3^`1s3-#|Y3roit^69qN!y=>vghLyETx2fh*JYX-iis~%olpP9XdT%UMyCEuuc{9ieV0|XNY_Q0OC{Y0_kv;Zk%*JcE0lB4g4&7^N3r8Z0pJjXWH3hcyZylAf5^MLFmO&hPgO@h)QUxV<&P}9@gYQh*Furs7T%v`ee)od#QEYWdbgbt1sUKbeyfUtHY^MQIY11^{Xy<O11hzu7xnzze_f4?hO;?9xa(Mh6~6Ofu=c$X_SC%aJ26!>Zva(voUXb)?CQhTPlwA9yVDBPSMAxNMtdn|g9;FJLQFbndM#J3_d?_9HOak=W~Nb8v4l>%{7D`VHACKK)Ebd<G{Svtb1bs4HEoaDEiw(unXy*#neRqroZeVcO}Lvl2!mY5S3jlzx;Ew>$roAiFtJ>(<&zwhu#><9DU(3}%Tb*SYosf*>~Oi{*r_Agp&z_FF#~1(((a^5k1tmIKuov+!ec-k^?hdkwhES^^?bWuv5+Y^tXO1%Z)$~psVZt80mu5pnlKmjt~y?aVE1y-VzKdr1#<mz@7i=LT&s)RJ~0k_Mjd}4J{W|3NXrO}F$P%P8+h_6QNu?-I~rYuj_GwiSu-|(n^x_@gX0IahnKzFc694(yrr|tHs`dg0aXVQ1|W_;6Y3oEE(L3ZLc^9(^b=fqrHd~}-f*8CN0yeh{9n6H)k}C6edZrlAlI!IEq8_-xTJ|PFu~t#kA1G&&x@x9>YBaTq91(DSio*f-sYm8ks%m`gwJRb{JYzp7)ECs%``gaE!NlOCi=&)<|O_8`UDo*j2b{Sh$+VBdb}3XaOzr*R3+6KY<IL089k4jLu|(&atF)()|VMgW|9?iCm~0-jf-?BdfR-v00q4!q8q?cg%*#5S&SR5horC08?3kR7`vd~`+MvM`g<5R1wSO9@x_X`%ksw!ma45w6~=08uGQu8fB%EEts%@<>sT1(x_y>B0KdP(I4})O(D0Q<AV6FjSLIexeLn0h?dv9|&tV>pxtNzNS;C84N4*DXaZepp`5k~!v@+-bW<@_GAp#ZQ%m-l?_FC5c!!?Q80y~M!L2N9(m)#H5aZki*<vw2BMU5{SmxO=0cvGVwjMy*k{oQud{tkTU@$!l5TW$5+CUZKg+l9>F#k0dIffrnXK?yHN>Tlo@P@JhX0VLCd5^6ehJ5_XxzZ0c>pnrwjQQ?~1S2c3R6+(U|Fht|yO+jG2>5(`B`+wqC;zDMW=1H6~gKs>I$dzT>`Y)qagYBLyNxwYCNofdsD7T+;v#D4qu~;@)EGEfgNK|D;jmMpr2bB{iMgM&*K(&7=BQQU6ry7zHq4same#NfTY+nF@HIOgxz*Z^gEgBBylo{?=>E^{dJkjxq6i(8h<NsAOPJz!a1Q!$0RBAcF3xrXdb374rA5htxIC7>qX`OonhiFT5o5>jcZ<BypbCQ2)^?ng6Kldr(hgOb!s&fZ2I7GQ!jcI-`8L$(-N%pGQ!&%Dn<yQBH!!nXv+hsn%yG5+enHWW&!=eI-)@>fIuib`h&=MI*+zw)iGra4;f-wguCYQ(Fr$GLs%w7UrU|#O}zbJgHj2-KAR_clphFJ9rFzDLh4o6CCe8y^-^o++35Ar50$f>GU_Kd`!sYk?NY;RnFSp{en^YMUui6GZ*l-vR)K064vy^4aW)6=!7R)1bI!6a%_zSSqdK}^`&JOUD`ART>a^}n)eo=2C-;m%*c&*S<=n-&uos-E85=`w=<etL0GsY?lTAU7C3S&?y_4--FfPmDas#HO=QO#JWX>&w?slm|}VwCZvCZ4P{R*s<;+F4r?*gvLep!_|3rPqtVIhB}5YM8b5>?<wNNzLc}LH=*OZ&`N#f`@75!;cybkZZDc+jCP{pWM<_F2v_y}Bn-2U@zl)cYHMk~pX%BwS31$-h3XV5p#|=rW8w5V4MASl@x%?$6=n_w#!B2nq_+e!TIwx8VC_SV?(7q_EZcyT+llfxl#b58m@}SE4>b0IADN^>mE+|zO4hrkWP<s2lWqrbm~a=*hM;vA9qbV9sYZ;D*yl{KDz(3S2pkU0HuWctH+@yK;-Zne<sV=cI+Cc&@FFtKtS(#ywHs(0RyU|t8~Ynq?LS>&(5g=XaMl3aLa>||4Hc&;obYVi6xU%+2<7NaxYNsaa^vBU-blu2HJua3Ey0yX!|^_7JBPGH*=oHY*K6Lmf0|)k&WIwhTpf*39?+;O)y2TZ#YY(Q9}2ueHlqXTL`Lw+DN}t(fs<?shi6v>iZS{I`?IZBkC%=jdc2MK3!(!wG>ba&ig~yk1)nrrdwS7B>;!ilAY<olT3<O>j)VIZ)T)mQcmUcUr_XJb2oo-FDRSyf-n7?y^H;2^-#d_X)F9ivWp6WlL~1%D&+XONm<)B)DLehlfULm{{8C!YXGz!{voqEx*4eNpFUd)1vi92{FG+#1;{qO6LAE1mb_OPL3$`qj2=8GfU6E`7t)Ber*0qV9*v)VyaIFfs8l(<OS2U3AOBuy=HhKbQvglrrrAJ5ACd}MuB61KO;6^sh-H$O!qCW&dL~S!yj*Xj>9Gh9dn8p#HAFvw;xEw^Wf%ou}aNGa6le2~TNH=JWTiHOllg-y<H?3`>km~v@f|v?b0-=Ie_`}pujrgRUo=@bU0Tn;KQJ2;!4W+|xB__@gS&^*&gUAP*gV`3U%yacXP{E`b=AXn>53TV4#IHmS6*0H)XzOe7W8Xx^6q-Ak&iSS!yQi|bO{)7*y~IX5tCP;M%Fp15onBIjT)>X!VnAsi5h&fd94+leZ)1*547~xROLM%zTP=I#tL8+2x?}TraKq@mbnWe(n66_|N4c8jN4=$^UQ(1%`zK1B-d;OX4hipl1yATzxKY|wb9?_2|4@d5t?NNqobSx?_cmo6^&C0ohou#!O&X28cBmh0shxhQ<Y+<aRbys*kYBz_m1p)P`OBDZciu6VDF|XM1Aoh4GUx4QrmjP@`6ndRn=EZ@e!!)}0v)1$eBR7);-!b|rP{)>lX@lEfVZ|C#6XCScS+UfP)hQnN!#c@C@09Jd)dT8#m(H7MC7<i3sRoNM+wM}(1}Wc{J69~PJM6>@5LWOZ8}-u?j$0y)I1&A-1`U*JB31qHNrZkG2Nz=Gu$gVHOnh`q>4kwsLLihM5p=fgaa0If_Tuugkr`Q%UPn!wW<%+GwWCy6;KlLhK^?SZCW4aj<Vu9e%*cCB{#o(MD`SWF1g}qi&#1y$;Adsz%Cc0D*=2t7wH-|_n}96?}}-$?@=4o9wSBNhj|phM$N;7@Bga@KCCnJ7JHW;z#5$QOEAg++PwqXCpwuOI)PUdL~<tOJT<Le*GbbaL6zMK*J<~kiZ+0G+Epl%u*fa^c0zNgy3TZY3NBVjHa@RAj!g}V6x(N}>(<=k1!k0(R?MHeSDTnYb2N{UqV7sr02h)d`p1Cl1h{qeBQpCO%o@pU=xFwSH{-VH;h=zZa-!pKGP_bB-*&tl^3DAmpJe*uojo+M6DsM&!g&hrM_26tJf@Q7TxftQ3UC!oDdboMi+Aj=2OmCzZ6W<+PvMM5;Ck#-E3zh<D>4{nU<O-TAJ?(nq#w2Kq?}$F9DG*U#m4j<?CXg|Ojm$$BAC0^LbVJgQ^JKTgFn{8%S`I+q6*IbOgz-lKdiqGf3@34-&+e^>&0tFqc4Zr{!}y0B>MHME~Wf}{OQnjwj*6BXHt+fm^JF4vAy<3y1J|YTB~oJSP5uzJFt==8yfD)=};H`L=BmcP)Oe406@v26uA}>y3JQWr~r<siUU1`UmCS0)e~7qK`4+nzRKxEJJI8}1_zjbsSqGfrrI?1WVuqp#2b6VF@4*F0Zk-Xb}kSH2gn<^!|Z7wJe-&*MJPcSNmznmq9uBFu}DNoCLJG1s{<D!+Dz$7K;A=X1zH^BuC;bB{Z=>C?Je>;+=(j2=}Ucl;+F~kWe@?<gube(43FRH=4`o94HlJ25UEgg9QCk5i3ZSyHk%$~`O0lvtyHw<^Q<i<E9WcV%0<N922klvb}w?UM&_ec^`F4qVQlt{INpRq^UF-kcxAEEh!A`0LC?dQR>x%kW4Hbc5kPTZc<HY9PFD0&Gapu7n^Gs4WRgi!-<uxMn<Pl_-0w_D^5^D>v|{0C5gwwAp2Qw<t^6UU$~a=zKJuUPPR2_=*-mJ9Fu}UdekfnhAWz0tOM?3)J@(7jDzA|pNSCmUOge2>@4k%iz}UqYviNUMXc@w`_;w{v7tX>a_(X(ZeDoF`n9tQku|G+eShV|@oW@niZ&9juO{4x>V6(`!?Kqt6E&i1lCZgLcF>lCRIK$i1XrrZ7{c>0#0M86ExKPNFR?G$5=!@*nx)7y*{r07)LM#R8N+CNnl0fq+(s+PafNb74DF@&-!Fk+oQL_9p%oWOTsqTN6%q{Il+T34XsxV%6R-%-{((O;6r2?|d?z0(8)j*dCKWK~=IetgrYgoy0z>0mZFM|Dix1CWIj6VFPpc5WFD?%(nk}SD|&9W@~8m71BvN=3ywL?EMUBY+w9XDVHO8$~~H#0t5uAEfM)y(OOyWCLsUUHBp>_+O2dgVtNs_xMM(;Ns1w?w7(nHu%gc16v?&cLFNS#768rxO$}X_{8beMik-2U75}EX1~Fo&~)l9?n7hQS$ocK_4_b=n}-&VmWD_h&<wYkx4&c7I3YkgHm^7!n9Qmf~{TdGf{g_uuDh*o=}VVq|95}ndZ~Siq@~5-SnP7h-^T$k5>MPf&4*-43*#fbdO=doPn?C&3f8AiMtCE5T4uqoCE#Ec^!!c_g#><eXW9ehbjP?(cCFZPN#8X(=!<Zw(TMzM_P%0_X*+7-0%B&Z<O?dSw3f<vD)A0XutLoRc9-KG9X3p4I>q^lpEuQH#mMMy{^-Rn?i7wlO^^8&6g4RL{w;fF)?oynRevn=jl^9(-P$~<B17e=`pThH{*3LOMw@5fv)Cm!yJ)L?VGbE?9K3cRU33O<2fEn@*0g-<SCZS<Iwt9LojZzvV;_bZ^N#=5htL(W+2UE9f`-HhDUMkw#oG68gFn=hE!d=N)fI)Enl22E}Vc8l>-lo^y`iwP_s7RA$O3`1cf@3&zlRN*m%7lPj4w$t%EppNl#rs8Z!63O_qOPx;2b=ca)ltZy;mPQy*f2vp^F@QgP9wU9fs?h?k7w2bqgF>VCI-3<|Sr9s~TlCP3*Sy|klTR(j(NCzz$k@}yG$#AaDM_RMp;dW*MpGqcyeRNy(|&xm%|LX9qCu2z%xJ77;*7?iW4N^5eBkTgTs{Xe;sCk#|g<qcfTYZ51k@&Yv3X%g<bmBmcOUlktRb&9w-%AuV;PB3|>D8e;c;J571EaA`7)QVi~%;jvejaUX0fCrj-#&;`KFvogaN$d5_Hri>9(7q9}%wbkj5ZJ0U*IV9d@iI-<e**lYC1!OktDqd~o!|D=FzM85-d6<liFMEq>N7SB^$+u;d4t79k|mV706q^#&|<`1t5}4`m-krnS!X<~unBNUSBucBwzfeMsj3Js`{q21#F;G;>-mfFth)k2^8ljvT78^O>`{`~JtK0{szsCKNVo#EBjVbA6Wfj-Bcj9KY>8RBvWDQPA`pVcJyuM^-AkCn&M5z>E>6cOUh-T`Q}{*wcPX?+u>oFBkW5{xy}q}!<tug|x(S|4x~2Ib!}SxuhTC^-TFlU#mtOr5cBF+6|1cVWl-S4&J^XUg{rJ-vTxZj65)tE-uCkZBE9jT}Yp>E$nc8>6_lu&H|A?6NC!+EE#AG=rv3{yOLDoi$&X!#Fu$O0nHYplhL#ep$inFTMf@>Ios}BrzdWl`axk`Bn{IKVg@_EC9IpgOwDX76+>3w$gl-HAD6&sOS4*wdzH$Ww>3<ng+yqM}|5{zus1<RO!391ehDkF;akTUl_lXz3^VyUqtz&k^^pUe=#XpR9*pW<Uct4CeKFi0Wo)kQVsi0`sS0bUPyCaL5M86B<=m0pfvuo4W`?J%e!K*_2u%Ly^p6-#Ny)Ht<pLSpsJPLP>tJHeE7g5;>YGwcHtS6%6$jh~+2k8y{{k4b$ECyc)ntTF}JkWm2jLTBDI;ZL3PKE&TkX`kq%yIvien?V!@Z4>&?5J(vDU$5QFaX~@|TB)Ig*x+guJRhkykIwlysaTC3_OdwU=z4)OxCJH2^kHSZv@If&DxJh<aEWz!PXncQ;t~|SfC!%QH`$;8TbNV~aE~SD3_R0xj0E--OdEoe!`Z)%bMgC9(&OrA5RZMofM#ot07F8SXQ^6G&u&)5ra?O>$Dj9scL;|30W^*l8+Q<(H%ryz&=MWj2_PwHzP4#B{vR1h<Ur$L_ai;n^2xE>HHkC@F8Qok{5|}?St{X0T3KwbLBLcW%!n>Lq-VT`jin_hOTU5+`?;?=Sz#IHl_O1zp?SoakbDx4s+S!zvc!76MX7)t?hD-l+%uYL=_k+k&5Cj|X3G$#d)_PKg<UjdkeOd+_2bhO_tfEg*fUJN@#J~`iSso#G>;||(0QeSJY~T<vyOYv=m2oFm;O3IgSKq=U(jhg_1mkli^`skR%PIxkOKRalp`3$ZiD;`6-^lyTgp7g%zVUQPhJOnL~}`V9N<X8jbS<Gn316w=L3+wV3u>_OpMJd8fYMZ!x}E<@m63Cu#ilkV|6!}NYy(5SahjD)2P>L^yGsFzzq8V3N>e^JEw+!-vze)$GfJ>E~!v40LWI7yZDlKa4;52q+QADC%Lc@ALxn~et<d8w;kCP;WaOipP3bxt${kDA2Gm-a5mPa0>n0TR@7C2Lw=@1&Lj9#zYmT2^poJljvsqCNf}HEg+NDMw(&_LP%3=!F;n|HX7(P10q2VfMpDoVxR};zg;f*$KS!k|o?Z6sU|}~*2bRYmZkx-G%+e{DX(CJP;m-;^9(geXE7YWs_UOB3og#0~sG9*z%S*#7bR$2Ef_7>j*<U|Up*{#qNh9A;F$`1G%APpbSle*t<)CA#&v3a8PNuUaH3?i$E2dh&Yv;sD%i!!Bwp$4P1EaFhm8Z8ObSWfc5w6oIPtu8crD>(;FJfr{aiw_S5*_SVt5(*6D<~a3V9iVa%Weow1Q<)Ibj^*AveCtMZiDm64j5w+AuYp6PCW9w$qT&gMyO?wNSc;c$0z!1xp?~lB|MrXMU;S376+5yGJW!JPZAzwwEyVmiM&qKu)K?}q(~jJ;yAzLY)?BfyGA}{DmY}_A%{?}OHXdOL(EB&-=y8lU;~6%e2j<6OYyhh(MeaObY!x1SE`|s{nVpS@$$KRoN;w$i#~&_`e~tSeOqY=XL3443Uoqg*CEE$yGymrd<O05X}S<jwqdTrnJ0uFfUjaY`)JT|z3q;FE6A$;v3Jyu<qnH#Ds!Rtb_O_S4CAQtbQ&8J53tx`1-a%f0z56U`sb3}EZm~yC(e-+c-PcqTQrD~l57Kr$JUunM!Ibx=2KeM6CD}KW|Z}F-JP0RKD)*)d{R8&Y2Z3)7(E5{7y`2@+l#yiffcU+w>tKJKpH=_4kKtnG^Hhag_NO_MCA~B>WGlM{qZg`1DY`HH{XQa8wcEh69~%%YDCUv^LSNMb3PddZ`6CjEQ9Z!`?fLnuz31zPwK)2KeN^Ba!M0oPcz+RfmstIR&`NiBG=u_#F`~^G(SpyWJAyxMOEXUlLm&`;fhWP!x;G+8)RzPON-Vo?I&+^m?{!ISJ`wgftcgADVR~pv1SKQe#2bKtj|=?#@Cbgw#}iy61lF>et2kJ=uF6r{rLynK`d_+BVy}H;JX432#Ld1T95)vo-$u>h&lD23JvDU9Ygw{<3VFBd#r0icj#y-$K9EbgG?vi6dUeVqv&|f&2w(2fGP;PY<+=WGvqYNVnu7mInI#ZtiN;GT>hNF$IK(f#*bq4u-QYXyz~c(n%p0<Ny~1XWTY^#D&-N6HCOJ1C;G!$$(o<5>1z94;H_#3P7tT5)?MX$Cg*RaxBe0v<lWY6zf}*8-fLHsJjflc=D#1LyfE{QSXvNa*m`jnYeCmwC=@x$<l0Dgz*nP2yc^d8FOEK*M%F`lP)hQ>DXhJ?fKhb%hqXSg93%icg501faFOi<JzZ`=IOZClAU8Lk>lcLXznCX6et4C0@CIJSdsn{FvF?|a$vxmCq3To?fVz@^@JF{KvpEWfoqS6;mW_$<%{S(0P)aAHWR42Zot;+(%)blKbc<o3DUW@oXAXQ5)aLCoGZgj(2Y!!c=nm|nsg$Zb?IfQ1{2~MbJL9t>FEC|^|NPyuA+8gzjne~A2KG9bT0}#|9#N{>1bQvNmle)V>)UQZT%mTmF_EW&v3J(%Wsh!c{M<6m>Rv~S9H)90AA@0OAn?i8&_GNWJC6V|6qQ#?7UletD7m9$CH=v)jyEWO`iFx$r^+v#nY!9=i|Jw!|DFWeOA>)VFi0Vg6ib!?@?JS0%OXS-g||~%)bcy0+EjhW@*wz#(H8yOi*hC1^*vgJOj`HT;XMcXjBAH!dRV(4CtQ0uAsdu#I|BrWjxNl4-U>X5yF(f(SuF7G=k8@)Mc|M}@Q&4xkK!ZKT9xbB75*{Ny44_(8h1NKA2fOLL&Sni9@q#>2hvgE)ZhwFm`+4cpCfmmjo>^xMr#DAYq2Il=z540mk?s;Y6f!%5Zhl6U|NNj3pM1mSSN69T0%j(1o=`pqP}T)0K-;5CWAFc%V7EG-GbF2D-qRtvrJy92VJ{OdHOVV*jK5jht<X?LSW{6x}WcEoQrt{&GRLXl;M^!c;9I)Mu6kFuq!A&6vcTg?$LxutWFcNe7u@&h8w1-ft6=ISTbxK3N%1jV4~WF`vo5FBhLZRK+rj|tDXqEW8*nw|3*lsDl5rtxg=zP$e<A%*s?(ow-*TiW{^<vnq(90@#E%DKJ6E4?dB<$ke~*vI6QMT0G*ICLAb{}x8a;p7W?ulr!<|G>?&Pv^6);|{q*H0ErV2H@=O-;hI(kP3Ee?5BtPRZ49wVt2e4GwznPgoV8C#&G33brFgOtK-LBy^NUG<iB`dsCg~qt(_UWb+4VYKbFMS$Mnt0tlGuRjRivu9Rhe-}NwM(WUo<znAxS8BPW^BS;|Cur}nKoGd!3#d1`0PlUVGB6}cL({M%$oE-!eb}Q9~71`it?fb4)*r}Z^5MwaS^GG4f8x2W{k*_(Jk5Vt1-1@lY*WH-#f78%CA4<W7}=Q0;MsfttoE{xK1s(H#SCp8$CYS;tl1fp?H-_NC)*`DiO4=um$Qgr0qGY+SrMW_dUEW7{aF&H_u`(>FEO~V%8HnVUx5Ql(A{fC?$v^<!NO)lIig6nEm)V>L(=pzi1N9(0vTfhKm6%&XiMQK^l$&nEas?i&vr3HV-Uu@|)RNm$?W>uz3q<XDi}{{rHgjeKY;c*#KCiV*{H28WMw+H}Be9&Nr=3JI!%?i^sI|)d@2ET(8tF%eiWWrC~^^)XKq$uuphA3!VWQR5T6<y!Y2D#l?`z37ajny<WPPHKtn0dQr}Ff6S2%$)Iz4>?L<aWTZf`i0KZ^mbOI0J*IRDY(TSQzNS@LDV>062$kE3cCMIaWNe9^+IqB~8g8l27#m4JRYwNu_}<0dVHfc>r&A6Wg(rr{fKyzZQTX7z#hWvx8q^G%X5^dO-nyq!1<`XdidI=NuB4<=J#`Wuv=?fY4e9&z+h+TBIHfqydTs<L@GT}7iCY(MB~;FIzivcG*4cs&Fy4Vrx+_-s*b1%VNSL&**3_2CVVhlUphxu+7P>1ItXz|O@`Z?!xweGE5J?5nz2UTj4<AQg<G>G~tMIqZwVQ5ut5#JLr{y@rrFy5R2?u*uSvaM8v_9FE59>9aK<(;{=R*iPH-|*;8uMNPyBZ*iO-Qs$d~UA~+^6~rpW|%K;+$qfCU#|h?AttDGq&V+V*3z+pf10MhFfdVVqc4O>&l)~>O_TDfG940HUuG`-hg_jTM<<lqd{$kDS2`bc;oVi*VJgG7bn!)%JWXQWVoCq1)6-*%wHbMtj;rMMr9^BB2CTM;_DKghJ}Y(X1y-hc$5Sk)FbawemAsoUOY{T#YKfk4YS>~^*jV{09K;qE8Xb6+-UsT18}5?I4TybJ+<LxrZ;~_a63~iX*70h&abw+nlW!^XCTd({5AonHl@3^Fv}mXONn~_=^Cukvog<1x#kg#41o}dwZ#F4+7yY`>yiv`m1?HvjB8*N=ht-tvYtUCwkmXQn7|lU%PTR|4pGpkGynbdyM=rB7Fby=DCkQxI0WD_-r<wL#gtAL7BN`41$`3|+$+wDor=A$cOG2|kIk@2u+(zdKc~i7!X~<`-9SoF))h3zXf3-hg-i{0mu2Nrzl(2+4_mbx=dhHow9kkj0q9T-%X!R6RzyaC18sy}Qn^K?l%<JxRNpS3zz=%`E%Gav__U8v2EVwzqEt>AAJWDUsBlgK#7r=G>mJHpHt8wU45WoO5MSW}`s5X=QwPNSi0dL(oln9%t(3mE4DoU@u!TrKmySGA8tH)TV#_~k-yPJ)2%-m4wLa1kZ0B>7FpRt17wdtL_qh)ERmll_@n(5yIl0r&PE*FJX;iv|7`vOUu_d^<sIO?EprDUYb^seWv0}+SfuGiNE0F8ruk?Dui$6-P^(0p{xF1n`+o9vDtguA0M4kwUkw2=q+nWen8#M06I_uT9lkb&lBW27u=%C&%1?|<4Dg~YH$6Pc4XY*l}HFr#WZWXDjgJP@N#bkRPvi2gUeHdv5DWE8V5`o4>IWKo?YDbPw0M_&?@74j_)!llACp+~dq6CqJJ>^7>z0Nt=w72r|qTy`4GIbG`&V%0XIQDm$SF**F;Gy0yhbX5dJbK($!$?P8H1TSXC4L~>%i5ersOGz(Y_iibR(f(BtGgj;%#QK%=xrxFgdq8Fa~j?*t^>GSAM?gf+G;nKvJ7ClF9@cyv4~Q)fp$bddUE<5F#+GnqqQ{ESl`~g$=$p>(vEzS2$qG%<1vki|G#Sg&i(|j61%e3q1C1PMR6@bFe_~hiXqb5YDfsdfQcbYsr|1{xEtIaUb|R_rt@@WPXBtWAm4VJ3qL3LS$k9}r!vvDay%dVHQE3T^laJ&D0dL(t)5NVO6mG=5%ux_FwOaF)%iZiO%I}uI_If#bY{Cg*va6wR~}oiv4i{^+Blr+0jZ9RlwyYd>o->4XuqHB%ExduG1H==^h$(siW+*lH3~IwAh|e<fm74rHTq@_nKNDOaHP;-cLD`ka`Gb#OwT0aN^#$9Bod*`CV&U=p+%?0g9CcbR^I7hkg3KPqW{KG@G#7f&E^1|OTH5twGI9zZ-QLc(zx6MR=6Os*Q{*yeRcE-yAN8YfJjcnKJGlWnZ|m1K}?eTs*|Q*;`Mr&`4skLsnv`Bkwl{m&KHenEYLFn=oVo`vAoMnl1BUP+Cb(ljF}de4oI+iN=Wg14S*$n#((?ZSDA&)%TnmW%NCRQ4;3slyTr$bwsdDGb5`JVhwm{Yxfrq<lb0pk^A=|qH1RnD=RdziK98BS%*44=Rf_K2StvD9K+~Fuv+H{rW(<nC^wyk<#o*B3FXe2M#^s-UA`x}_V9yqz_<GMq23v?GbGR1Wg*;=tEd}T9w~CfsXIW#XqJFdrNtDgIBUShsc4Zt9lwq~(A>R)UZsl0OPl_H4GUV~`AmlM-N9shNB5HRGMb1)#b>gQZnUy%-#sHY#(dPFaAx9jvM$xRu_i2$G6AG#e)j?=f^?mvBNGnI<;0v8E|3$kMEt`O~Qv~M?AR@EUl|bMNDz6<-fmEuZXbndMB)H~z>MRp6rZCi^n?V$qYn1mExzB0AbWhU5A;(4G2kG%=u2~UGrvI8QYAJtxyJ_Hy+ICTsaEL0)kCWlC7>7FkBt+H8p&9LC_d30jB}unuD0p%Yi_=$dIxVoP2yswFmnBkManWTx&2bl9;7}0-?bAt@HAEin)ot8Ehr4yA^+fvc*2tVZQGSJ@k6=s(P*CITWY@ksCKIJu?WdBkIY^{L{R4@QP|T9{%-hQU$GVJg26iZtfV%q(HbAms@9EAWSEH{UXuRw(X$@m{c`kys!6I3nQ~)T6{F1QYfsSrx4FZ4ie%4M>$*1TQihnadMPBbi5wZeFHI?UP{<I1$Su@r%)ewIDwG*HUpa_azNqET3p1(SFUig=Rs~OGbc8N~`0$0@2GmOFil|)47KkWJU8GXUQiW!wj?X>Q+Xj!+x^+ZgHoYKJPSWD?k^7Ww;r2#T<EKA(`*fm1Y{$@{N2g-TK(FlY*EFWjshb?ltZ_0<pLB1roj^D!zY&ec8^S;G9c*oFD&>Zm`XF0$c{ySELI#0b2p#k=v6doyiYSdc2DiY^o9@QyaoGaA)G>UkYN_Qu<j-~kE@F^H)%{eHt4nm`Xm%<LuWaidd61T^S3sl(?O&*6tL7Mx>uCp<Tf+3ZwPwDuotje(J@~Vevn?}VRD5j_#!#}@;soA@~ss#pD{Xl1ri_8zzuT)NO3vyMej0x4rF<1?;TaAkdqB1JWZ*tcFqGNxoz}x0zn|~Nom_?H2x?f7&I8)TR`0tYFVW@w8bh~h{G7o6f1DjCiEAN+3f0BWCbz<%Yf<}03kQ;{P7y`4rO1XN3whXa*qwQXsR1Mt`0XxC-_K+fi$HrHxAHr*{F`aaR)3)QWx~;Cs$Hz`prfn4I@a+CaFP|co6h~pAsx7lLp{;hZHA4NU#*c}0?ywfaEqbX9mx!&}&Dd!>dl}2D*UfDvKhbmYq7Fde_*QiigmR#^+KXvv?=N;PETihh^(<!$>|x7$?qqm6^+GkW2j)s<Z!%EKGGG+U=3rf5t-{u{^U>8&WXe2QQG5vAO28cQPl=i1762G5>J0Dv@zX0_O3L@RSAllZgMu>dZ~N|`2?v2<{{`3-a2eV{aCkyx1Hl$O#k_sLbzMM5H0D_U1K6DHBTCeTJ#z}NinL?marlZ?*t7~3a=I%vSQ$t`udqP&bhW}ED-q@)sKM`#Lm>tAa4^CC$eLn8d}KSioa?2~TU4@N<6F;+vu9>QnUrmrp?OVJD?7-JT*Ea#6&%L$KTSSo?i-IgDwPb0Fg9trr<9C0;dw^N#!zSJ&!Z5;;lMx_`{X|78V9kHPn;(X9yXI@)<DE06X0JDqa(91CFLJ|k;lMKs&)kG9{CGHm>tefg0Bp15E@+JH)B$5U`%dN!`}n$i+s~%#TVF)z0Fl9$FX~Gk(G-(4$B1=Mnny=jcn0trmI<8_!4-`Fgh0*RE7%bW?ON%1kwssJ#XMDk&?Yh{HZEexQZ6vZ45?2iT=zMY9Vux_n<Z)P~qV&&@dCsw{%vo*TZ0dt{|1Cx-}Q`&cyt-W4M|)*BsywM@;3)<m|Yc#yVkKE>dxgex1EMfTqB2A2D>Pv&uMFpmLqJLsGAq#B7bj{Qzvxw2B^I&uvB^7qRhF9E;F~;Q5+YFpY<tA*CfTu@86mllBgNk+ubwSfFilAgBEYL2L{wkF0(Jy3>N?Rsz66D0AGqAvJ_gVJ+&!W17Ehnx<sN<r>~DgNh`Jxg5J~&Q9Qsk(xSPhq{GOs*kPv<`=4=v%%uQ(c(sUgr4RLS{+CZYbxcQTa!~(NFIq{P1ul1=<1A8ANyuZA<Wp*&J52M!<sA9GEzIqUb$5Q_J2du2&*M|Cz~tziQRmE@^^v3H;g1CZJ{*sco=k_Qp837_7-B^JIG*!$v3p_->IiOyC53@s^4&Z(>t#J0AN~7=}LH+po0pj%uzYCWbRT^L82aX%<dPO;~_egfUM$7ENO*UoZ~X9d}#yZDE5vi`D<1qLttFzfwY^_*}${gkbaT+Wl`K<xWS!l8mEz}Jaa13bhm?QE2s7mwFS*a#>rGbW?xiZ5O^4C1%?*AV~nKyMSmGIthGK509KA-O!y$}gD{Lb1SM0SC1}fpC^U34$5Ub+0T#07ypQZQ+SdB$(0A)*K!pza`FbkhSy>|7;e0fv{$d=iHp2k^M~gX@hDTPbAKyDww(#3ZH49%QA~>+-Gfu}V4r>GmfOYHvReLs^c{b#yC*Vbv)%kzXw(<9gk%9y-v(5VtRMnQ@KE)+tZPP{PbN}&Zd_u$l=kLt^XfiJD^mUGLN$Tpp{5;(T7L%<(Gq0ZCB1yIS);O|<;d6w9*^%kywzh?5Huu^MkJ)Vr(_o3Cpqw5R?s-*zB-c}U=+(K*uKPteW)IIxb1;j)o3>?guZ6mn`4cc8x4kJ`V0AQ_wtK8*+ElD=Vh~8k%aO#1z={9PnIcnC48?-zKdnu;j>hvg8M_87?;D}jg@UWr779MO^$KvYEp94~7XxWby-vP|l6X1COaT;dfxq*GFHnp${>O&tAc&MLyTzctYfQ9_Xr0-9eH%8R3owfAAueXj`0#j46qxH0oNcP4&$`G-hEnN-6@)*#$>kJGPML&HNq?;lrye|L23nhB08kG2zy@?mAC*gmCrADCSly$_#T^PxU<;_cgO!$(RH{371pRS_pcM15d_KekH7IA-540Mtcz6uoWeaxyjJMelweY5Iw^^e0CyES^OB1{j_47PuWJWIE)1NC9j|48KiM^zH3s-5#?)=r`K4+w|e|=V>+0wdwk&L=X^wYp4-I{(wo5Hvd$=8zhJcRnqu|w;9)!}YqQ_Cqr=>Yrbfr{G}YodD>H7~#_LMBz}k;*<{a2+Ttw~9oNMg>QUo^Kx~3mpqMw59A8Q8UGB)?o~=)-sH8jjD=ndVDL2A*ARAFmK7Cu}G4G>emg)^tTTAWy8SKw5Kg>VEsJ+0)OP}vyrX#Tc_4mfrjSJp<B{&yv!wIOu3P;5C0her5R12P;WSAQ={8e5_8lI5_m<wfl`vAQ~(>ap8~4y_b-Dr^n9{0>U{$KqjVYCS4EalX2W|f!lZ!qY#H^L4e#HW1=_jTGB1G%0leTN9L!(ULjS3T1Kh7)rrzp&^XdBxmsTgUAmUcqg(q);ytlt<I;*HpZdnhqB(%5{dCfX(AP0J!cC`l661>Fe>c%~in~*DgV8DikhfAsVx0)cJYOLnOE4Ewmyg^=rSN(9nQxY%SHt^sVw}DsG=Wbb3OX>wBtu9QCl%gOc&Ix0q_`B_OoVo446gMPXFk0(!5ZXPkIC8LJGh^M}61n9CUqBxs{-Dyf3Kjyv102leYQ#MqqF5Hh1EAk1SP^U;ffSvLPp|+Ved2I{Mu7%0ia*dC3@1u_es53LCkSRFDV3xL?;yVW9trRtE2=Q0!22H{-IsHhaEega*(@&Q-q<r#k~$V*cNHi8rw{^44e?i2T)W?lL?k>*_Hs=76YdO-;)?Yv)VA~@sp8DdNk>GjafQdS6HP1^QtYFyJF$DVx4VS~Og-H>AYqRm7-f_qKs7czMN}iziEeNPZgk0>i)%<$UAA+&RemLeGIOQ2xBpM)Fm#k+7)+nd+#LfKM&gCg)1o`7h@mD>Nv_(=8kgU2dD>dzd=V$_0wiA8f}78(SqNOVDGL+8N~9??`^vmS-UcW+YmsxQgXlpZ0Evj}=K>(wM#6d0x;=n&HWN_8Ie_4uOt7=Xj9<)HW}ubWil3sqZT*8Llh>N~0KjNf)3*hFKHv?5B_Ieat#`0_ZZZ-wN*Bj*z#kde+6*mdvYPdEpg)LOAj<L?^Fnq5*<YR^8j0gGKjW6KqSku+in$nOO%Ho6P+DxbIUa$?=Ou?zXmAvPo2R3?_B_3iZuw^DhLb|!VHOZDK|<kmL2gt|8qcO&6&1@}0Eg8bcxzwQ(jj{B$?{M<(Mf_>hK^sQU*8ezfk{y{kT=Jc5_Y8f8yr!a3ZR0Cchj6E$Wud(rqk3Dh&lECw?Bk>)3I^+Y?ce#y~b<@$;Scz*?gdA#rg3BCqH5NB(g|pLl}_&#BbSAi<JB<$fBmxsu4L-ph2bS&Mksu2`x=HVaqwd@oPfBuqHj*5hQv!I=jvuU8S5b`?Lt{+Ov_fV9^`@LTs}ZKFIqIB7o*mInZb6M0B9Mq<qVydbG>J07`X81w#!+coVjm3UGVUQ1tOLKxbIK`P-?~0R@OjlGjXA!F-^<by+<8qhb$JW!`~NGpu_!&<Y`ELNN`GHg>5~%SGP;4E(+u7*NAP!;d2{(nw5WIHYrWEK$ZUL+k-&PCF7slsHj4Kom${6#f4~DH18VoKW@ag|v2xZxm1yBb1=A3ii1mF=;qeu@~Vm1!JtKC_#@E<UR=uRCo4)9&v_{u}Gk~V0!6f?jn5tLM+}Gr;Wb1!kfd`1RP}pG)keP5TU{+PKkdU0VCxP1@Jw1o4MtA;~oXiLPBN<2o*F0%<29`FXSQ7?vhjW;Z|8lb=O2x(pay~`ao!c2^)Unj?K$fFNO!sqN*#5hf%8>OJcDP!PQb>MoM5^w1$@WE1$=JA2>X^eG(mE6RkB`$wIOQ5Bx$NB=2C!5sj@3s4dpJP_>XN5{mAgfLrALpj2?B5ucMR4wyTEc4y3YYp06LTGPJP8EC2ucGM6oO)RD)Y(zAz5ZMj^A;$^N<2(gNJAVw<o?$%O2r?zWT&!X~x+tv>;VgJ$BL$}4Ei^4WKNZ2#s>&1NRkclMylxJAU!@YQ8pkt%f?m$V><<L1dVaCL0)JE`7Zp%n1=mI?GjNuxtOlq~VR6T@Yq>{onN&rCK!rTvkY;(n<pqd~@J~8WBV#op0#7joXEU?q>jCcF#~sieElfkiKUoUvqn2npJ`m(LqJS^6X~<wqf|I$1tjkK=&y=vmd|NuaM)Fg<rb-j7cqe5I%TOY+;B<2?#ki#0NeSPNKr@erQ5<K)+Q9hyV*Gbnix&__9oPq|J*gxUmXWP=wuh|C=W`chcBte?93H9WrHlNI01$dODg%K6pQxaqxD3U$ycQi_<UB7-Wu)pn#I6pEEqw4{H9DumvyuaQAlLaQ?k8c#(xK!uyQUP&a54v7cEg37g<ZU|3l8PI|1bfKD*a*|4xiNzM2oo%<9|Lff?gX39qnwicN;kpdt{}ontW9?SC#WH<00i<ny2(RAnFxESfjQUIEj{WaGxR2BE35^UAvS+RuI1HL?cC_e6GNFTz_^vAU$;Fz`W>Zd+`N42sE;v5>kcRIq%#$-3@B9c7F6ys_yjU2cIMr`A$ix)K?Ii%J~BFGotNvKIK?wLnINc16{@55xBtnB*4g4%q(3T#QM+3_B+_P`g<!X0#_4lpbwI4mT+X;xtxQlTqjXU(r-|N+B#f@{n_Pok4YIh4Py9IA-R~15(jtZ<m=tb(gF#e$llupEeoa*6O#6E+h{9V0XRQ{XoAbB3_(CkzK8LRhpVDl0Co3BPhnK$MruoWz`?WKAjc2Z4+#NfbDGyHjNoEQV3k`nBlh$Y)McrN*ikACZB0*QhnF7?i;{n0?(>fuA2f2!`6}RG*Y@A*Ck0%_#T+Uvw>!btySL<=@6xe#<4WTdl|+W<0C?V{DKRdgg{@hZ^VuIxfD%7=PXymA45a@7mkwJvUQOu*W;VH;Aspwy83p$EB@+yx{!rZQAZv^+<1T5Fs(NA0EA^(?n$-CL&W&#i{PZtmP`!zocUW@%0Hwols1`!1;`bvI2VHJrPS+whb7nbmj{d!i3TVY>1NPsb@9l?HL^-cILZLZI47lJCaFv`DwqSE@7QWq#1hnoK9`;7-##Y?uKl$;I_k967#yuWtD=(l27{Li-&C))3+dK-3R{$AX<Z`=sIL2SeJCz^Ep{PFN0alaV0uqw>i{`~-H!9<-=f*U?>;`~J2!&Ijds^N?iK=_nBiAKntDVHhp(KiqYs-Xf!2n2PQX~G8lLkO%HHnw#W5Y^6ABp6ELIbw)ThvI<u0_c0`yc0o@Ivb#PYFCZ5gLlve!)MfWv9%xS7(j)pP%?Z^_6Q7gZ4#drnunF{ma%;UqU0<C%A0@XkAuakbheyVeY_t!H_g!9(wMAlQVals~7oquGbS#CXO6Z)PP0y;k;p|xPE=C8a+492wVI%#pVtZ8&eL|63-`>u0G)_5OCYM(PCqA+7;cJ(gL`AGJLdW^ldpPcK^o-1PgqOxO-a6XRBPrz~e5fzakRyfBqr}AyUKSz|9*CPp#q@-USMsOc)ML)J57>h_L1*fi@05D*VZNTHI?|z&LV+Mm7el2^%BNkpSgHm1VYvY)Mo#a%lIe_KKh&vVoRVN6TI3d5tR+Xg!z0JgL0*V)%>78O?6+_6zaM>xQ0%xl+}iWTDe-9SEM>>@{C6SO=88DM}!VHc1P@ERUG0dtFF%bKt;<)FpO1`sr+L>O60gJzl_?;aD-ScQ6uDkd4KwU`W2<#~^G>?+<i$x4i#{2?gKGY;`!A#?Qt=EOC3$4-}zvkGwKAS~qnn=YxkwV^tA;A7Ezf9>D%r3l`>M`o#ND`?cpI4ohk*#j=P_-SWa(F@#Tv$nkuHW_+PE2d8pPYA|s9jTY&B1mKJf1joLyB`{*K?^XP7pczs+zVr^X$DroBv&?%i0>CKo4%o90x|Akz7b*}mzw(-i#0RG3?W^yv(zcI649&0LB7|8fWOd!hhRN()cqfqxM`NXOuF1jgMV0qpJv3oi?ZPV^MIAvGnt{!_%5q3Bv>k$Fc^Abzo}nCos}EJ6tHA~wCWGd8seU$HBXzz)u<ItE&57tnnMHg~G_MS45c8AyqGt^NS^MhL`hoi6@2kkgju>j(39sraYED7blq8Sat~IxuZ!)>A0<Vt}1t%Y9WGILAYtsotr0f3~V+DK*eL5_-Th`{&`A_LmtK2uRNzM{TX8mdh35|^MVf!+Qy2_NbxGCL5S~}p-lToFQEpc?dx=vSc-#EU-)HW|tB{$=TI=&a5;qOKiR<o*_961`YMm-yt`qWYBhovA76bZkJ!5UzzklVvVR<8bheql8=Hyfoatf#+0BPlL%pqW)e)x}WhI?iSgGEcBEe;qCnw1Pzr7g#kBoD(aWjC)-O`&I~Pv8|?Fvl-Ei<4F#+qhP{kl#9H5-{sZ^uJ7HT;Crwfr6=C48G`~-%1^_#&ToqPp4d`7B=d1hNVi03%qW2S*HU&Qhi5a@2uAN#A%53cod$*pf8wIXmXp3P)X|4japaQ0(lGQ^2*|mh62-RIhmX7E)Q@AH;6-FGXd`!s0czVg9v%QEuje-%##!;X5@96XyUf?I#OG=`II5gz^8if@{-i%yI#CIdu<C8#Cn;x)E7;9S;kpu#@1T?YNWH?Mbf*>mBonmeKlMV}T%*hklVS?fn68}_nl|#PlWt;tijK8fV&Nn<qJ0u-*CWouu#)Mg@cp}aqaIu<^D@UHJ#uY;4Q@9_c;l`uSBOqER;ve{k-tIsb;*=MP(pQ4R44@{OgCx5Q58U~pUi)BE53{iDiP3%C^O~|GQ+HcXx}#SF9pL^t1lJ&?=)#(#_Khnl~8$eVBlV}s`VWM)Y_{6dBU9mBWJKdQes`om39$zX*bRK;fb*xDjZ17WR26dX4&~4a{HEvYLF@$Ow-zYg^G(Jl&|D%QOd*7Qczk0ZhkRiqj7@Jf!Tn%M6D^cvq5hI8jIW8+5(X3I+Qpzi9qx^Iwx&Yoy7cc(uK`i+m3Lx#iL6h1H%=+m#M%#e1CPk;lMPE3XPNaR(R(LvOc8H>Yf8YlWCjCLsc8K(;mk{NExQ5JBme^;6B&GAYZ*!Fn$ew;zaz}6Vl`=LTgfq0<Ug>Y0MsYuCDPxLTQDa8*gd-M;Zd?H^s$&X}g!~)bbPo_C?TG2EPh7$#%n3z5GF_jG&WPxp)ygm~-Oji2>osfU>ywuHlKnD9Zm&urr(tT}79I1sw)_4XXs_3u{B{m>3iLZ4-QH>qg=8)?9Op?U<~&k|r-nL1ek%==}o)z`-!mf!JcpXk4r;ay(L=seBT!nrf2;bec~PJYr<*C-gwnl9)_S<KSC^(`M&rtmCxO#z%<G;H*;US8#=K>CUvNkNp%WIu;wxg!YiR;@xRX#V?-ZLM0MQNM*{pJe(~|5zLV-2Am|i|NJ8ayk`-#2N6b{sKCJ*@*bpDObk4&c)4Cer8lRxG88YTkQ^1^mk_ysh4I$z=|=@ewPYhz5~k+Hg^a-FFxMz&c%XR+hlNKv(H#%dAG~{5SCSoU+J*#=JC1iH6W{3N|I`u`Ay+=x4pL-efy|^nXNKcGw>#jIj!a)-P#NqN%ZzY>b6oDEI(N~lLpTnai8?L>aPyvb8fQ4>J-sQNR0Ol#uCq?*cAN4IefHqr9Cw@QWkufv6XYMaNospurpm-5WO<n8n6b03Fiy#9okzpgfAuZt^DmsZuAqm?a^r6p1<3bSrYegCI%?#PM66YUF8M4pbD6RtGXAI6j60nMj+_Y0(<ggoq3B#3qn2^(jhQiuoH>~Imo-i!SE(#PH0Oo8zLyrdCCdL+m-dL8*I%9HxPL)WyOl4XRhDf4pExhg0hdoU;?y&O&w5O%ojZNHU2vfKjMYmOroCsiYC(GiGN_e%0pbn>jRPHN9R`TAVphT_7)BwK;_6JMM))R0Mmh|}@?YDvG|?t&ToJ8N#gX~eW;_&-5aG*mB+gb?ocJk3^f$I!PRPC_GG-`m3ERF#lXFyMDe^PEhPda`{~}>zTfe#F^R(c8$ZFH_=&pcF<FP*thELle<~nY>sc{Eajun2!?R<8(C6-t56yUz)a*Cr;4;qy#trbo)rr+%ZaKQypJBd1O@O-aFw&PB-fN{b8UlZvQswIxess_O0P7tdFOZT!w5;-IYlZ9Kemf^JulGo&OQ*$Ey{p*)wI7NA+R<XqITM8j+rSI2PMTjYvHBoQ0xg=J0PBBKy7Qv@Zb7$NkTTUw`_a6n-)~_>z_tQ_?uRV~H_@n5mfB|1C3h4AWwCNDyJ{j>fnfW#qw9&0JohB_Uj&MK|qE1!sXqgFrp~sUff&Dp5Kb1Xb^l_e8HI%w|a&BD+3i%tzqVYA-H2;ZEB6DMTffL%wVordfM(?`SaTVS?-(6bd2n24d*2`W8qoVXFJ8yYD|LnIv%7IJo)!u>AJ!Tw!hhhrJ6|8Tr=;gDUatd-&h(ROI(tCl|D!&58#w2kg;14knlik6<BdYQhvhyS3`YL0ssJz|yJw;KGcY^eMU5T%ay15kB@l{s;*+$2<Y+`I5^Nz5HB?w0qJJicrXf!nz{uMv;4rUmK38S;WOBprEl{D1^6cO}Dc%Krv1+MdBk{U1MGRN!kj=Wk_%6ubHh$;Rr?~DJyJs}qv4|mn}A14@t4ktpfR%9CI<Vd9V?rEn0Cy<i-_DjEz3G>x!GfAg6954!}k{L+2WmMSRF9BH$3VsD9-0tT1nke)_!N=Wv*R7&U6d-WHJI}xIWT4l2o9MVOR(F{mQ@;~|Or5QjcTpuD^gQi`;K1%osGC8V-UQv+GE5bZmA+~c#ONeFk11M^LUhaI`*M!49`|b&$c^&JS`JzhC`Z>>wN~-0>Q+xOJ~S97qVoAvO~|0WAXuc6F^WGBPX%<x;>B6Ic=2)31i#=M8NZ;eYy5F`wTAjP!$<X^V~F`DafDOqkN%LmO2Y(`08i_!V$gF_6aH45@$~Z1mrqj$+eLPwJsdn_?iOOXv9LniF6Ml(tI366{vhW;YS(du<5G0cKyry3^mc|pxc!vZasjn5gOksJu3Nw~s<eVA!-&jV%(D1`SgdR};*-CVZ!Rbh6LS7Hn&*c}-dOq&=HK~b+F}$qSPUYQpHEf9+A{@Z9R5zC3RCO|P(;OtDAphG(0Ux|<rkL5v=ehp&s``6s`MN2jp<V{O1Ey#y@rlcM!53}kKuZ~>(u!=O9(Rim4$e1Jmw8}_@iq8y@TF$t~SUQ=ReLDDSILsmy?p0Gn{cwIj@m-6jS=;Jmr{f2jD)I0W!-l+x7JOji9HmTF+zSKat4E=Rr^ly^YBTaBIJt5+O_(ElaMnG=#KhuJ@L{`6z3FFf&xdH=fUVX)wq>?zjsbs=s=A59n>jVQs$GzZUi$`){`8mUN)#Wabt}yLrt(gWuHfLC@pHV9eH(#8Qu>T$ViuUuJU3zE;1nekm;;xOY(O7?^9Km10O_$;ku*X_lxd+DVpUflD-n(W+BQr7M80@dj?f5P)3U&FbxnV;`1-=}2{Y$$gFL8f=R^L1nt#A*8I;3%$Z2BN^UG!JMpuYrLMH>US6X4HRJ3jywJNS}l}l9=KYa_wGWz0fv5Z3rn(5S{bnc!l!ntdKFw;wPY6RMssW>X<S+iDyyTsu8jCinWYw}qw?2((I%GY8sQfrZYj_O6!4cSzo|B#7VP-6|MGJ+pCq&^L@9V{%ZW@4K!^sYmwKqD(u~%IzaQ&}wtx9y=~M!V02)*)OElm1QTdZTH#f%%dU-m^7uXr?_>Lyk8x=&K=c0y1OStA?^D&sZ8ZaFb@%^h}`gqEABZ}IErs)sd0K<@*_$G?@Q=B|lOQSi28R&##dT#wPNytiQQ<wxOCK^vaNPdnl`ge?L|3~Or$K*QsDT!Zku_{)N;fByX?>PrK>syzlW+5JXW?tG6^s;{#wAl?BuEie84m8M(DGN0^mT+wqErWbTB+!jhs>7I#9o(p$>@>R|-Dj5)HGum%UrQ$V>nJ=`3m~d{lLFzu6Y8tw%Do9N0$cZ6nnw@5CbEo}sjimQ@Uz=yHM%G6dmF9yp$9p|F&F{5A(q&~g;FxJ{h>ojLGDPPKbxMuSrLEgTV`Ly2|@fQpd-2e_sYa8FEMkv1uPjixV0kTPV$H%3Y(@-?Bnk@YJ?!PhuwjRrl!&{B$6hq)}!oM%mFwCcaGh}gT%5@L4dkC65cC%*6hb#MSeHITjl1#;N1NjJpQz<OqC3k^WQjz!~_9FyPQ-_fFNQH21nL5e!<IE(vv`;#qoo+eV6D?nYdqJeXwQ>I@17zged?Ig|mf4j&-OQu)XgEW@H?SAK<Olxs$B%2&{uF(`$v*FT!(`6c2d6S~9L6^&01k!++~0Sw@lsAm^!pW>rvgv8ZOBT*8PDN6WTdViUC7-lWk?6T+ug?JPA<ds)zm>469R&MLIrCy%7E2+}3;&6Wt1@j^%mlJ4lKf}O6igdp(nEF+s0OK}-VYwkssC;c~CkA|}k^0~IVsp`kTxkAuek|e@7^r`eMIbrr#>ji6cn-n>;^{?zVQ%M@5jY=Dy<KVwaDB4uQU>rn-U^2}n9NoX8=!WmO$2<H?uppa)9mIjfLX>wx#JP3q3__d<fXnh<fq>-2g8A;#@S5)p=8Ila$Y5jw_+H87=O?g|8z1-JVkak>AGwyCN4;$|A`F7LX$nQd2k>+$u-2q4ZuNHuxWP1ch8Z!-)O@p?bO0zf*ZxsEuWU_y@^UV4ug5SMC-Fc|Ze)9H<;Xh6awot4uK5}cJcr<<V$nq=2fiLzRSzqdAy!{Yt2!YokD}~Njll;xv$uNPBy(`uz4EWA7W3++Nslc(xxq?M##puPsle0LETUqLlr1x8cIi^&$On1<>Ja()_CDVu(fvz*)Z<8OdgcU9qlfbgFH?^~eNd=+a>rVwr^3Fip9v+je=*|`pXY{gz$LAz^WU4HpDd7-np%D0L94pfuiWH%R(CAcTv$Fju)qNg*TFDfmIs@&!LlB^j|`=p0&kAk|7~`5E@U51TM8KhZP`BWs7NnC4kU)+oXGD}y<HpMzRCZQn`$YU64jG1*Se^&EiVi;H_GhDQ2{NdUm~j791@zny+vapOz5Kgk=f{YUsxiE3&)H-f29yI{5CwZXuunAhrL>CYbgURl`#V&I1<u9H%cZ>;Sg-yj3X%kUbn=zyK_nf3p8_ro5@rJ0gPVE@d?6@s4Wt0@Qm_?S}yCU?VPSZwt&!fZc5k~*3*ue1z|zH{h<M!RDV)^;Z1355uI9c?Bwbg4CM^zsONb;iV{ah)4ZrN34lW1Rs_lk?>Qy!)xKn%#d>m&h@`UOpQDHphunD1^<rEkO#*L54NmcT64!G@J;MhfMKwCfxNs_ryQmn+f+Z`-JwY_UO@CcQ;*T1qk*R8vtGcey@vrOrrqV~jp@>~5d&*j{bJhf;!33w=5O(qYf?``ARG@8YM=Lk+NZ>0)z1%rvlG#D@H-H?=gWD<pYey$FvwssC^0gm_LMZ5|f%scZbelr@-bP8Y!=scKK<#t&rP*Tv_)U+LfD%~66FMGVzfH$K5<X0Ts_cazlBR873c;@0!DLMCq$qknfKH!6-oFt=Mk^-MWy?^1<lQimG<yS;vW&O3;NGe)JqSCT298Mko(cRh$U|$vMcN><aHr4fNW%;Qg9BW4>+oj!uP-j9l$SgdC9n_53yB|jq^nzGE3H5~LE__BhasWU3T@9?k_>%&T`B$7RS2IN3^ZX2iF>f8#d^(Jpi4$)sM5L5Tkd-X5w^jGCi~dCx%b03z3$iIkaW_e732MdWTp?ZV%oj|xoT$LBuscAB$|0VaZir5R$6HMe9I!Sg}ep?I#D+f5^V-&)6f&iGhJX{JQSO2W%0t8VC#Q^Ape3<N?boIc7cr)vA$-XoL6G|ka1C4B6k?~Jd}G9ngNR}@*2$OURX(w0n<SE?bQLc;0%GpYbZ%L`TxwXbrTmP8pHdY;6%seUA|;<Y6#m{m~jpc-usZW5n|`=HJsOon_eKKU@8l!rG}FP3@GXos$KnXSK&|9$kiU(K_d61+;!5nSBYG6J=sW;d3qgro9Ce;#vq>1ftJDubY$8~i48s-3UJ|h5;l-~gI(_eK^vvEsbyxnAQk)`K@4RsrtwFhi!b#NypG~EhGTjDJ|#(Qyr`aOS~CUr(FtB`;Hyhq5D=&<U_*SvB-Avt5mdD$p;!=pPA)=ANDAcW2c<X(Ai!6nX%SNKW9R3i2$FUf3JByPK%N>5Y5YzHS^llf4$_+tZex+8y%pgxcWErt2<?n&Th7*iMJNerfmFg=QoUjWXyD8Z4m2q%0W3sH+eF==UaNHeFY~sXYklZ`+Xr&5#B0BUU>{h2Q#wss1Qt7}ma!oHhqM-x|04o=d!R4Qd_Mgk@CJph;hyQm)rEb2!CH)tcs`~ZfZbWG8B5?diLbZ@+B9m$hJ%`475p?4o$h?1Vzj*~(dWBa2XV^^%-Y*JY*=bL=MYuWLAlGCYR^n~a|nN~_^y;iBqo0z7cXo$`DKCMOGkBN4$%^fJ7R`F{h$j=fyfMd6YzdQV6^@QMeulmGGSqX<!LLFfH69#o6KW&>wPP}#4U0loFuCMY)697Y*}o4#96^Qh(Yb<z?VXz*q2{3VYS1PAJBs?be#!xA3ad6u@Uk;DKO->Bg*bH2rjU=^WVdBl8Z=xH2O|#FC!`I3>;OT+Y&DfD0RNgx|roEK<U@%S(tJ<uM6a;IEM*r-%*oNVtXS*bd2Ch5rY`F{EDUZBZ7xUpXK0z1>_Wss=TsKAxA|#Qcm8>WKr!KM&P*+6u|eDL{36SA3E6Ok47FOTT@#;=r+}9C(;4JuX_Z>ww2HXJ;&okuirYo*5R+EF#{Mt+fYdjbF7Amhp(8+c3Aj)nRE+R^RLMSOJJ1(8Vb3b92!TgNb-F9zv!4NIX1X+G~k*75nLRw!`^`>OxBUR6A7#tJeC~^_0uo77`qnw&)`j=rFXP4!sURX$7u*Q-1DMU!a$iCbfCSmB?VJjS!VHS!Y!7{1sjuyk&VH~aOb)DSm$64ZrLMuI74I}oz|a-E)A(eBw*Utv`_P67d<>Hra2UhF6cTzTN6QW4S2IIJ9{tubc_?z&$J{j-CX`0r^&w(aEh+&t^`Y~J_F9H6!nPfGH98lTwdAU*F4H}s{MekHo?XK1R!fK=i;u$kyoA~wBQH02_dYU3Dua}mz&b#LDT%08!Xk8_pjg}yY#OVIaHiDfHcsL$Y_~~x)rF|+TN*ddSbV@0Auqu{M;yOx*}_}q6}_OM=u|5=B7to#pq+ZynWZlMq<OQPI*AIjMTqMa$rrdxzbrba`sKOW@Hm9ah(nZTk}vJs?aLw*|NK*txEsPaMd%JPUBjDitOO>^XX@D32X}s&lS+}fIF#``?7bdTkXTOk>bv6=^8vr#*if@T%B$D<mu6-!VJFRotc(&Lmwxn^bh8rQlB4$P_<-7CF!Hh{;U!n_4A_HkKcn6AfWaNfHXR2?0IB=Yy(>Dd?WX6!~^0Vf0^{H=2f)oYDt7=%m|cAtd3ka012mw{!o$^G@hT3-2sf}%}=6hYXD@n7{R!Z2CLnc5iAyFiZRn!{R;z*)duY;J(V^OyZ(JTyUoL`l(h#+k(j*O9JFsp8&1#ZWddt^Q?b}`)?|-@#C7R4P}NzQ`;x-6q~&1#yxZbcdMZ)0q%ff{dHF;zAj{VSMFhXYI)ex%z$y{9U0AANpxM<*3B3Fv>ywEq{IywRKc+qew7Yji3MNJ=M->G%{Hq^7Vpj@nDYTuE3*vyQF%vNg(kgD$?+N%0PdQZ6g_;5LK09Grko+;<3r{S@TJ@CQ#Vc(K9tbjB`i&HWFPn#-zm9=#{sL4U&6t5Wz5j8+66kV8*hz9>A2sUJ@CY9ml6r`h0@}NaGI+-baqpHW?;hlVFE`Q_v+-I>%T3YAgPP?cJ%XA^i<P)A6u@;G;iE+8o$0Je#-~>y4?y2Fr?7`JC^kM3Lf%vji8Pq{galv(G~&b@eE1)=CT7NUB9_wOl}=k3e*sq=9ssnDV9~**8D69#-6RJEmRa7`I~oJ)=)i6&V21X60|=pn3X+T32bQ(~8<?73V*_UbeJ6=qHTxw*&x83X5uRdM@pK|WovzjdtJ#_SGdXKf8|MV<o1y7v22t$*7%Uh*w*`ah?{Vr-=rXc!M|>#wC{LPoF;wpge6>apcsVMtA&Kcvh9}6D#p)}0ecO6Ge;b+=@HR#`^;9{~j*AnS$3*-4^wMqF{m0D_nT-Af4%HYB@swjMGzG#b<to_B!-v<zXbOy&_kHr!^uPB;MBxl=U4H!>!R$o{rAYdQxNup}HP>(Qpe24S^B`_8dxG{&CU0=4z(K7&+%Jin`gK8fez8~H$@PT-MifG5F4}1s`rViMAkDVjeJkD0qtZZIk#LwmntBK0tU(UYudMyQX_#QlFNM9H@yCR6J-r<atOCtRqr3_qd_^qwQ}05T>*)El1vak3(FmKEeU4@fh)Bq+3q7N%6^zssEM}iVTQTwxNjL781>3LI+D+)@YbcjjRx7^1g&~36bzGEGaBG|&z)N;tfK2BDx4{I4KH=#0p{`b5?#*=a&(^#7OB_a&-&Gl{!>YOOd6Ow=u7wpTam8_*1o098e4b+^kR!lMdu@X~+myHsXcO$UZ<&rj0AOa9M+XM_j)Ovj48lnBFwHm=;>!VwnGH@JD)WwPEqg#^B?D^fx%bfJFhost!`K83NT8|8imQGzoGtfah}j02hptj5;+*I*nqWFl<g&g=A}Bp;`=mq2${`v%gu@|ZG&(5l{hqp?MejL|DDg5ORt=KFOwFyS0%o=*R?oF}(-opQF+r_ldwWHvqCW$rwB*Ftf}zzm8#cC`eR7^M(;;KOb}dEIYY+e?{L#Ylzss;>rjyJ>8qH9me%Cx<4-i(EeMeZtH-egOlci^Sv{Gj#dXkEtb0N`!-0kwnvcP7nTz$A+p|S9C2+}Lv=~w1#t==~KpFKcnDhT;=SnwYV#33JG*=>Me8?3()CWd9V7o5d<)HF(v`mqnN#<fJTfXXwJ_lyqiL_h$L?N=VsQK!r1#ucCOM~lT0*#W!Dx?_6Fum@Uem{B0W4+^=Vz2(#4a2veU{|#>)Z<jKqY$*%(Qtd4vZdoA`dU5ra*rJg!FngdwP#ye_Jq9h$5qc812}k`4Nv{c_?Re~prWga_u=)F@(PEO6*$BF7_p@JB`V7|I4{HPy>kK*r(JU%5*3<UXIyk;)D1n9miDhr8Ro=NdneVgql5rp#{rop#ZJwwvQP9_C(pZ>)>}>#bAB?T(M5fJiX1GXkzKLHvUG#l1Z!R@}hd<0;VedqzDLAigXRFQ_jP`x5@MZ9c0U(K}Y8`5VWs<xveS+ZR<<e53fGxB^WOQK8kcYd_<|?Lk2hjON^e-oeeMd-jsnnT=89l#dI2~)itmDNRNW?S8^0SmpzVjQ{U^K1Jr;<qxS+`%9u+C$0V196a)AmwrP~cr-_(IWeVlAF6!2MI^xsb%1uDT&fz&6+6uOxvr>+%ygA^ntV?~0N9ltrMD`0*lJmsK@+H}Z-m7pokghNzW9(kRWNqSoRvn4hK;+Ns5v4tZv*aBB8@hSZQIKjOBq;TQXJ6Tzn|N3BQ|ZxZU^k5kw6eS>ur)|(;f^`q^j13B=y#%JM)W7xVwec>;({S%?l|H~R)h4I*wimpTr+Hzpl8hGZp#!G8Ah}f%q$Q<FYB<k0t3|o|oZ5k~#tvS3+;QaW|v~2QmsR>3$T&CixH|mivg|OgH^6EStAjX^f_*}jYt5xYcaUAH|!c6a7<lL(vY|7}I(Ad$Zk+7FuTFjxnOQl!04(8$Do@U>f`v}9?AywBCR$3kyVdPKa%I~t7p`oKd9@Fi0BG<vL_0{iXw2|P~x-geqElNRq9U`nef9~rt4rV}TOKPDDnchjF>7{}{5EHWwJ#jc%@G(6Rm_(Eop*JMPyR->4+{yE^4cE5{fUg~l`8J8=Xqu>tKU~hWrE@U$r)O83_fzQ)ZhDsv!aC;U6FBD{UBUn*gK!A6R$^}Wb9M}4JbZE{cA<vftM!~VK#2cQ<w%1H!G|@yEPt^p9+BwA4(Y}NOG6j<v2<JhFRMVydVP@q*UwQpHY@AgCFWbUS!WE_rJ$i&RO;N+EKgGwoav}2$aF+d45>S4Nd*~E_8zHus6M_qw4uY|(hfMI;{tqo^rl|zSEll1Y;gfVqnZI6d4k?d#N&Tp@$zf@bPCzQQA#F$3ZTlk<qUa;9#Cq_MAe^8iP<R=arWHjdSCwvb*hZNM1o)pn6n(=ej=&MZQ~e^_QCW-ia^@`WwJ{Bv^8Rq=CGo`UiV>-W>-##CpB5dhHSsR;BGKwriz%lTIy8Xf^(Ee)or=|^Bj8Gq>jZnJ)@+5Ihj}Jh78$%m_E>8yDr1fG+>_vsQ|OjV(g;q%Q7GF$aTt8M8AJS8aK8^bvZRm*`QnL?`D+AY$rvd79)?bVI{8$x517mQUoY1__F!HMo?zYrjg+~*1yVf9Sea;^wg_m{24A!BDqN%hOV8g7I7et-)<)uQ(G215~H$at!`D@QJ)InirO@NP`TcxC2+geQ}{@Sl4yyVb7Uqir>A*67~}RS9_yzf>TvccB=!XsZ4M(!^<%zJ@F9mcM-UhlJE%Ur23N|Y*4M%`7e^e$$k@|t?*<WYrcJlJ$zpftZ(bn-#;voScC4nY2J!e9Tp&7NZ;I|@xr-Zn`m+NaFmcn8`dSc5!}tfqe^zexi0h6qmo*X4I4@!(d$7HfeF>@%R@pyA1q~NBx_m}4wolc!iQLAl(N=kqC7(I2PM%{bTVQokN{1S%x-sJ<8=*wt@OU`A@_12Q9uF;q&EpE=Xy`;8EG=15WstE|mqy8x74M{a^-prSF-se{Gah3UUt$(7Cim{352-u+3{AzXd2M3ZN!lX$QfnH?$xZ8NC$rNjUf95Hj>n@MzBu`3bHw8{r-e;E@Z>kL)}%oLmD-aG^jPJVA43!cdGT}Cg0K^GbUMUg^vAnPKMP*Wy_5mkBzw&8p2T1)X1LLFTt}NW>(lo)Cw~nzUq6~7$1sufVwn~jmg=YIWP-eSO7quK`yoK$0MeG5y;|8S%-M@HYgEl%HXj$`n{LeB_E^(fuyqQSTeU<i?}-!Fj^QISM(U&K3Vcfc%@+`88MDj>xi3x_9GCxBkdQvEosb;fu9@#IB<Kg5@wy<EQ}YPHOD%Rmc&q()``;(pk*=!7@?qPB6K2&;T07TWuo>9Z1Cw+sR&an;w@t&ljRO)^U7W8-U+6l68#682qQMm(D}q5_hEZ)Y<X`OvT7DUtHWhQ5mKVS8xg&sHbqOr&|C^y<P^$oVEEuUGV=mm#g4ck-TWPjz1t8j}vr(O9Jjp~TE&#^&#;(0JwYxUw?7sb0E|`?`Bz@6RA_M4jw}RF<gI&lg8o{&e<Tq!)g28+HCbo7fTru=5wKBMEIWblWPCdX(MjZI}#x;!st^cWu`L1U%sTdhY2dy|`>`dno=>R}O&3Ql~{%?x<Hz6@qJ?<Ie-GC+c0+mTR&jO|}y6uUXrC2Q`Svc<FgkZr0`lYCn{?ZO(J+B48o;`yXZ02il&O4Vb!QCsbsbG@D2;A4zg^DdC${>mq$mA8{RR{vTEri(CCYJ&k=u*lqE6kOUB|lR%FSm0UMTc3C58kKOL7LBT3)Y4{?o{qBKY71!eYPs4;g%d?XetD=QnuP8SuOO*nP)7(0SjQXHL|<vQ&b31{(<dQDZ+lh626j|X8PHT0bTv<Y`nL$nMmj5PyKs93s&}iWQ<Pls*RXl?^*G-cZn4?GJb#`qK6X~@L=Vt<sZi6^36MY6$VRrZ~3ERpa)Q%Kw8Ay1`SK1NmO95_ws|uMz3p)F)vYuDSk7fTSbh^KOp3KBGQl>QEcSpZNQoqvDYiFgEK#Y2o_>ufOSjrnxdUp)C$~{WpJXoN8ybybRt@>H|d#3lLMFAR6?6|YZU>vti%DGk-9QPl1~Uq2<3Si;T-5dEca5ye2cjk7y<m!&&ttca#t1)=UW-lCF7P;byI#qd02pS@PibFawhu4;0b#)So-{?$I!4fCA^eI$6{b0IJunSq&6U%q#I0HP=k|E7VDctYg@*(_m`_eYS?PsTf$cdwWW>+-yE-mQl*gj6I*}dYr(K7{vB&#Me{dD-@x;DNlL^Ji$C6Ojmxf{WOorYXjRbl!^5*udINp!y$}L#BakDlo&6FZo3*KfXMIA6Rm0O3hHk3bqp1)Q{E~CI+PWE<P0)bc`<RZ{0||d7;bn^zGY)$EZHa;a#ezU~?^fz^KYW)?y!6v@o7hP39jUlV4z!d29Qa9RhQ%H~@8SJ>O|wSH{1~L9U3#e`nu!gm66)(Jv3MzaDyqWqRrb9o@p~8gy=ikfGX7dckqMN{ViveZ#t9nSIZ~^xJAFQgW^mODkN2m0N0wO%Poa9HIQ~Ht`)UY9HmPz7D}tV$n5fCLmWy1-H>2g_K&Rc*syQ9^x_%M-1}a<0cI>7a-_HPNF*U`iNQ-Q>V{kA;3Jld;4NzW@^h$F%&gSG}Fp`JwQ_qF)TVTbqihE7#6(!^2Bp|_2MUwzLScY!It3l_UpU`u5bY7jV!kzn3p>Mg2Lb*4r)xGugY)@-<@FI@DGZ|h(bXMJtN=<@rW1|gyg{q9<)+@F<+)CN8B1*NpE9hp#CK8S3**73T%J#+l%B@`BxsJ4flTf{$>7G=XX6Cor8qJ;n0B<3n^al3u!8mBkjBPk5{S;+1M%>X;-hp{K_d#fpKV?*>2d;b=s*yp*4typW^z(*9$CO?}`Vi;a2!bpnAt?mV*O3PqcuW;R21*XXFUsV37=c5kNUG|_tYsfs7NHs0UEx*yJhWj1){AQ>&se$0iKD2T4NtmRfjA!f^@aDG8;SIy*9y7!s@d>QM9CeA2}MWl=bONFgsU6CfLtw=9w<A~A~L$czyT~GdfF$V2r?@UK8#%Rn_=$nCtwcuw<7MLt*JyokosPYgasw{3Km!_7)<eZTSU24?U15%#}2Vy#MYov4et<*1Bv7x3ctey$`^6mnkOfZ5MA12sO5qMCCDc5;=PNsrT3M3(e-W6=E%3!1DU@NQk1iFm!EazM!*ALsE9vKmMSU_Lws5FXTYQ|hFCI+?!epe3NgG8TNUjpU{|oSf?FUWxYG}718iKwk01`*y3jakoEcQiO#|TA?)<AR#D8Op<pbg538+Q9Z!neu_&giDhSa6vFgLdGzhl<ZP$o%;4BlAOv?_DqbcT?t=^p^>r>0JOeQ*CgKN>^17pbgZ3x}9Ixs~n**hI1EQ6<+(W~$|~DqD+bsuc7p%|-FWgQ~zI0$|P$W{NoYL}D?6>3bPQ?feQyJ%d{><~SCQPB~J6XgiQcz2Fgxc_F3r@+JHG->xRmVzsT-QWV=0&87=|S-HlBy?940qU{QJL7v-J5X*-Ei>Bp73^DK2pfz|;(O6`3>68{{bYnO*C`ZNS(E^T%3cVp;zfvG$4ca7FExb)3X~Y0b{U6i#7!u1v?HQxYMjEmaaZew!q7v}-D;Ssx!%r$_W`2x3&;`Kwi*J=3$%qpf^W(Ag%!Xh=K&%5&R6bcBC-JUBZhah?&ElIBH<wjLZ!fj{vI9LQ4K;s`erw0phB<JFVlyjPqw9;tKS~GCw=ELC<u~ysZD~mA5pD5@rrpZFH_v)(?&(J%ff$yTa<nK0YcN&z7O-&8jEm%=VdREn63x&PQo3F;`#21|$PS~`>#7P{0%}syOrafs`W`hLvq7g9qbaiOPE-rDWm+VrfRq~u&VcN^A|b96V6M^_S^3{MC$=V7C2TR=azH3ZnVo)-P02!usVxUtnQIIRYWBN#NXIxNP!KI|1lVj7R-VJB7SVZDCia@44}yM_bMjTTv>kCR)}A{7hy&eeSb9KdEE7N7MbVeVz1|UZm>ecxau6!&IT(`>evEQ)xYK6>cyKbMTdUo!zpD{AgKIqbcBpv3>%0@PC0M-8e++#96KBLDR9DNwwtw@g?p{*-w<NEA8+Rszf7kznZWr_OvTN3Jsyz9?@K;*CP)B|0xnMZQ+1&hSHMzQuz88v~5qlwASdHat|A*s8{%}IaVL*(dJR-Oj0<X{)L@@p-%(JrF$1+Kl?KgDJyo&F(Gb`}nA^wR6I4eZ0Wc?7|*a)fU5D4u9s{=!btY_{B;)FId61BUb^87Mn979AAbWTV<D-^L9U91+tf(s^`vBvz3aF0(fhkhfagNzyIf@dHtDwNkto;as4`YDOni__92N40@jw%n#Nl5R-z94130>5-KyA#EfegWD!4Q)}0zV=o&T@q2BGDTQaH5|nV9A`bGQN%I}hzT}le-$T@X<s7ABKpihlD;2spKUXrB=fA4Y+|Gq6Je~pbE2TX9tED`SL({w#kUUOIo_Lroc5ISqE_2-3ZpC@QYc2lyq@8u$zg8a!*HnT#JFo?*?bs;l6jy!^fv)QirCeg{%i$yAl)6_%kU~Y~PEpR585gKSm$kSwz_0MSWJPdgOnR1wkepFsqps&6F20eL;Y%;c6h#bTTEqN`kCIN~_xWuVzJ7U<irJV>cD$)wKD_KBq*@HX>$IuyyJUufp9&>Lr!sATXDl_8JliF|@lZsPwH|gU(<=iHY&>NHf<8>!18FQ`U@5*8cM09r#TZ^rv3To?MSX+^{=kG+7+sg(2v}&qZC^`APiAg+i`8Vx^C5Uh_AZOJqTP18qs+R}^5OFc%7U#rp7^`l1xwzsgrqyj{%&6HDXh~wxzcrl0j`oUMMPc$_A+x~F(WeTOTn1dq&<5m1}bNJ@E;>+wviITp1`azL{gWY_&B<V-6G}cS%k=5xyR|I-Qo_U40}wBI)dFz^={qVkSa4^i$ofdfV=k55sPOSK&WOA)6a+^zP;0$-09B6T^_1J`K_&8-4quwRHN6NACpUzU%<d@X=j)5h)g(<Gg_!SE(@9m{x;cL6j_F6Y{iSPxgnYF{L6<NbX<K1M575rkmrVmPqfKRA?j}sJk@H|%_=DUVS`(kRXNhaO72A4A%wO{+SrIK@^aPvpXQj=4idF<^!qiIO-FtC{0i-jKJu&5XA6%>KxP|{m#Os3e*^amWauD%Fsd6vXr;DCGT2^;iN<gf>gTBBB!GFhN4}*P#uZ#3CL-vPryv%!p1*Sp0!5PnQf-Z7phK*Q+0#Vsq5zPJVJ?e%BXCwDN~-*a=j31+grMuoP*sW~I~<y6xFaU<>U$LG8%iCij?gR+KF32bwf32<4DOM5t{$A*IAzj~CZJL%S!ZCZS%QtBmHUg2t2PFxcxAU*a~PU}l2Z=_8PlBDLg)IXdkjaG%nyuE$_O*SGZ*}eb^*P_@887_aN?(aghp1~IWReXsFF=9*mT9DVL}SP2#0hr1d#bZ9#?b8!mH|iN8`JnN)HT7cd7VGoR^^-N#({fGRh~odc%s&u7#Kji1B66@TK87#RJKXiKqf0fh)q^T%}4ovjZdt+JO;y>Vc4D%q=pBYwS=nuLH!1K~Lic8F_r&OiO+Keuz33oL@VZjDJp75QL>>H<4`%U<2Vye_%PrCZYWaU53wh)&K$hih^CWlzcw12eK7U<7s6`$9xVF^>dwEr7Bot!Mk};)N9@=uirv($2icN?Z|-<c?(m8`LP?0|E-AQeX&7&LA(A!II#W{q1jS}>u=$nfZ`t9OW$9DIfYSae!$U%Vm3(1bBXfl7J--*UCX=O=^oZ5IzC@*=twMv${!$H7{dOGf)%e1NP!PUpZ?JHVkxQyl1%vIQ+2!Iq$||n&G}ZCIs)65k@h{*;V9NBZeF|-#v7<BNmvphW>>+X{Sd$)SUKtHimNd*c+jAssf$<~=Z{rqdvfbe(ea?vpy!DBp>bwBUyI-i^uG>v$^iv^y?>-gjSFcBX@j5H<DRl#yz$sfOwY#5l|3!IYScoBl30(tk5qopP;_c}4QP&!vWYc)hJu<7g-BE+^NF(x-?YInAyPFC(6zteS(6rfizVwEMDTEl`U^^&+M(898yx5eu$^%HdqxpyRrV&|uKLGW)1oW<6r+XBw#__an;tQ$ID9GwwF5*kd^kxqU@h%?bx^T0zC(_tLCA}oOVcLjB4E;<ERT=2%%JMg4|G^)OhSOV&`k(g_nl(o$`H8QL3c;Nac8>t;HgkwH6vy2En_qmi{fX!XGmwlRF#EHC>>HO(0fCx#}|Vm<SOYsL;00>s2$iiA@N6%qKNYrzxF;AK_7!g?~kw)o5gxuHI?f-4OR%gG*1JWI^VeZRq^Cv^JbnQibIHID{W8C-9Fi1Lh;Srx*e}PJSnZno?fOTrgh2J9=<G@3#k^{&%PMvGJGuf8cG0?>+~X(NO@odQ+ya=8p+PQz_BP8&GgZOpZg1a9k%m6i8*K;d(kUg%o8)_o{9BH>q3?EpO<1vS6|nqn8}0iJ6VG<<OGb>2+;p!tq_~HLXK!id)*K-Uo}y*FrW&OSrAs6|GF7S&YQiLs!io4NrFXE^*Yu;))l+vQ!on#DT92hhuW{MfiCU)=sI^2rWlurpC*bbG3WFy&fpBZooLo5#rv@)f<r2#oR&#00b98piZ}10H?o839xyd@81c}XqSkK)R{_UiU4UwZ-UAkTNWCi4h|n351%`>dlszoXzU_Pm^PJh@3B}(%uE);}3AITU+#UBlcoTe>g(BnGC^8~LjJ8CYu*aN_R4_rA8Letgmozt!k$p9|X5Kmd?N}hy>u}vMFpTNlPN{5w#)i&6=}SwJg>-Jiw4^eQM1#<2NN%Gb4S@L>E@e@xw_Du`yjlFWm;sp0eLt{fG=ePNwLV0IREr08L}h<0_CgAUsUh6j0q6D=Gt2piI?l123A4&i**@=!u*B_VdM&+Hc+7$zbx;hm0;?H-Zka<Mjco&+yB$5I^-#t5e=l%`vy^M;{i9Vdu%VDA00a*J^ZpGsOEx*8MhRT!w{UiUnCW5+&+p>t_<W^DdR$ZOjFak`1%dcjuei)%7@jT*Md1l%(tWAKRMll3dTg}T&lk#l0(@^|%m;&X;4LI%V>)@RTuDw5?tvGNx7x?(2QTI~#!4!t3;_w(?h?UsC8vl=%{0CBUp$K*$I!w7s&Gzplf?=4SgBR<s?<WeyL{%LY2{iBlgRwC6%-fa&%Y8+LW?}pvkw_nPxe7m+eaMr9tcVLfQ4o-GZUs(g^R0_vqr*m83Dw+Uh%;=cm9pR^h)Pp=VXoX{2zcAfvfvy!poWYz(iD`=DI=wyfS@B3S9snhf2I#N5i+qM_hGtcjg3B`5VITrHvzF-=@I8mzTB%u}IMX7gJG>04*M2JT6O_ZmM`DSLVDZ5h+BMBZ47|b&v95wT$#A?WQ{f>Bz|TXVel(`q?ZKWoK6KWnxoD#ckr@XruV$Hw`5^apKp(wcVDL>k&E0qntzU&T?Z+I@`!(&ANT@q|jkZsz&hQO2xYAL55&ZvI~vIgwPNUgke0a@!Mf6*WrvsJ$&V$F)H3&s;_<8z45?&$oL1P#B>u)X6R%)YZncRgWL1>xXe7eMTJsn5amh*x_diFtHo}Ou>++`oR&kEfqAb&&B1w3WajP>;zB|+RKtwF`gw3Gh>in2SUQgbp&xsk4Wz)3ESWweje*2IJg1Z30xx-z_}Ixm_@=_2!E;Im$};ewDrsYjnMOE-lhF=wE>;a!rUb+};=gCIBpPQhu;GS2-tnXur}!R@CVuQ`OwShZvNyI+Jp>MG-u2K1&P@_)RtWg=@n;ZsUdrH;du9^NElxKomKCbyxok%cYvAEuSz3_kWODXc<73vQz@tpZ2kAg`1eJg_o^P1%1;JuQ*O#3`jdmQ!N{p|U<-Y5#VH}0wROJdR+cRNu>?%@^o2e}mc*|<*DiqO%l^t`rSOK|V`|-2iGO6_mc$6gzo;8vUfPqFTh!4hjVD{3uMpXN1v1^kLzT|(j@bG-bb`tp>R<=VElRMx9hOhos&ucT6xgJv0TvieSJ@uC}Fl2$x4w!YH)nJ9>0*GG|zdI)&^Z-rZ!j}-75+(rPeaFcQH<fAFV$BPod2OgZ>Teo1)?lk)PREsg7}&V}oQ!I;Vb2At>`)GwL#A1VE<Q#>m`VqQ>NeG_X=`S|KsI$S2dQJZJTaP0_?F@LslrxM;3?gq&s?9I$O1tIxf2=bTZGsqFGRmFjBq5_BP`MqiLe2x53sUlph6A)@!%nVn0*sIXsos`49b<kAPj@jTZ26UQ4@KyY>AGo<ZCRW{ymfH_S&?-q+D24chKpcQQ_JMCz_P}EUQmH&DcI1I!mt{W)Z8;b6V=MiqRbyEVxc>Csk~-D+b*_>xzkdj?Z$%06KAC0mZCuOGktQ=&b8BivUe4fCnIP&u66r0S{N%VAbH<gG>}<m5+C4!v&pWVFy$jVWZDrF<Vun!Lu3me~-@310q1W)PH-~K+Jh&=)fe1xuNTfKFRw(`RE;*<Rx<ZA<*JRe)+g1=pgQrqoxy6o%V?x?u5gdxANJy-t9YzrL7HES0ac!KQjbmY1n~S%^-SF8$@ou(2mbBhhHR6)}s&S8T4fH_`(;<Dz)wr5tn~9l0;8~cSOR7I9E!TYerm6i9(Gic7f9q^+(e(|82bY%<fZBV(S1q8qkA&&tn{dO3<Rc5iNNf=6sVkwr(ZdI9cY<*_a(MW+Fbfxjp<NIC7;A>i!5YfepCtMBO);Fy5bwih#?ccelqepE89?MFpHTJ~$15M}M&E(xhqnCe1ibplW+Kq8__6+@Kf2eO)OWH9g{c4f!j6?6KS&zKNeX<VD2KLppfRfkCKNaitUiFZibC;3G>4WCg)izS+587nQW^=EDrc-Si)<AdC>#2QbHpwUj8rWrhQK`Vd^wKM@J0j8w6kF6_5hnj8itw41k!xq5}adlmouG0GmeLqEHrIj9vuO7(LCu46U99A#d1%-->v4#cL2uL91?8~`Z8tOo!ggr*Ka4i9YA=H3SV7KkT|THvEYA=V`TF)eL~#f?9@$y8;(shLg{tDxydA*7P_r%kYwPax-p-A1}ygAzj;Z3@tQ^#qM(sVuwpBT=VMwJaw0T#$7)l>}vjs3T@-RUOcv3(XK(fx8SY9Yn0vA!cXV#WO~5FhW5-52r8p9fwIyLtRZWn-0U0ch@S^Gw6xekRVF5I0jj*g<S>mgxzLXB8e#S@vnlN{F^Vktxu|L@XBMJAA`ULN9em?y*i=8&c5b_GAi2wtCb-^%oNFrAm)R`cI>VFy3M`T4lgGRRK%$rx?*aYbR^^}ox58%ck1GzJ$3FJZx~juhN|2vpr~~d@w58()I>2h5&!XlmIqCWak)@@nyhwBvkYy!e-<KQz=r=^hyHVc7!wi3WX8A1`h5wUj3c!P5{M-5MzOpm<b0@zi!dkU6t;zy3o>C~Rv?N7h#645hznvG{J!s2(c0NUP!(2aW`Y|fM4i<Xsb-7)BwKQOaSP3$QNjxeu&N+%Nf~_pn%r*?heXnrQ&?dGLavZBRM%NO?z8HH#g75#A}TeR)D$%SG<Q6v<VF|Dp^V$N5yK;>wkEQiOEMbVBUI>FG$AH*YBNhgM9u<MzVi_6TGtqGgP=#@TIkE<m1yJ}uqdO4rc}tmz{m_xu+?ch62~|dmE!=ZZ=fS-?uOA1#tS#f3jH)1P}YF$Liv`7fge~#L?v^Xj*+N5tdiok{F(32F*unvoOpFW46K1*xTQjj(sMrWExPauupZ=x$qFEh1{hz_WHL)z$^jq>r!V^n?XH@nQ?3MKyb?hz5aqkgSMQd}os;n-i-WsNS))p~a@e*$AdV&_DX43IP%VMys#y4_E8WBAD4=i#zu~~pFM_QFtbKs{rZGW$;`-~*-_Vq<Svm=fqb%s=eDVtxzB;%f$4e4j(c5HzP?gnF2NY#e+7T7g#2m2S(+j8+hmNXq*Egk7HN-VCRRCPe%4WK#?8;eZfLc7@E83XX&^PD!ciTxv_UY>0Ls-2)b_nAN{#O0E*u5w>F^ZEkL>vNmBG~1e;dK~^oUi^nb4IStL`3R=GM)bprQ#N4d$2KMkPVY6TrJ$xroiW3*w0a5gz5w!A3HAvu`9bnVC@=|K6%y(-GW)5T5!YcK%r%mQ)=4(@N0U|KO6STw~V3dxU;Ew$;^Q~);b}C#SHlJ6aO-N<8<%w{d&Dz&hIDPq5`M0S8b&zQw9iRjaqZdPSp$`ZTXGho_o-;_Izoeu{oq;o;NKRfGJ$GEF}-PV(Wq#`M?N+V;V>kumaQe#cnsTFYUE8n3W7G|8#Q$2nfQ`Wy`6ej6BhT1moAhATWS>z2)+^+;CFVN$oB6#j4ylt|a}Ngf<=F<HY=7mkBJmLe@0fLQ)OJw5;T6$-GdeAE`g8#-BO%&uDcd!Ne<R^S`3V+Md)sd|1Kn#M#C&og7bjPcxo&KXC?Gu!GGm@@&0uHJnxAfB?O~DPRwOub8|SLBPgOW63kosXLd`jvQF<pHs#uJJ?OtKa~(qWXxu)knaG)>K>p*GBLYNAI}gkBP*1(3G1gGJ)&4oF_S)Nrr9_V^u#8`op)l70B=F2<MQ-$baFqI)iDS0f3fMdi41};_n$Rt6n+)|HGTg?PaHAdY>_P8xgF-O((YW<sPePCHdW)`lmnxDGz`v$&uoM9um*Z3hnfx{Gpf4AKf`j*zq`M<oJcqtdmI|!u3(Y)b-L42j;=?RRJC>Hky9$p<o3wAHoAp^gO--<HVGtg#5XsQV25kA>Kx9Kv*VLqYMw>@3=A&8!+5(yIgsmg4c@}jlXztxMog{k6s7HWAMTcXM~T9KsL4107nZ-Vjmw-y59l`o^8Bs$NHHttfz%Rfe<vsdG3Za7a9u@UK~@cI`tWcz2NEQzAkT0>(h&~2v5K~LEwd=$!U;W4oDH>@>pt=WmRTmmjhKy5V*JniZ^SG%(bbP9n(^{yR4tqvuLMR2PnQ&4|I18!pP$*WfU%%6px%xsz4#pfGXhJcczS@%G-+;FPztozK0k^FQ?M1_Z*?cjBgXg?A)+vWGw2ZP*8vNka2?zM;{nS7qStp`&dnN*hxYhuGymX7a?pz1zVy2J65Gu6z}Gp=>%Wif&!<<E97}O`tLWM0%VC8VR_GGFm1!_JQ8Sb%&opsXU;Tfd^iQT}*QGw8BK8sbgefU7xo0H-1@Y6_dy<@pVkd<dYHdtzKLJPC`Mg#i`0^V>c%eP4r|BsDin#>b2q#2iK!~;;NACav43d%&6d$-=Y%$GUcIrW0#t-8Q4?s!`I6<lQz#kRVa2g(rP~(Lhe$e@PRu#ZTR)D17u)tpSJr8@HDaMz2_AIS7^y}64^60k9UB3CRcb&HPKM#o|g(}6J9a^&6-Q?X$D;GQ{vGQ;$&t7@3>v5!zIaA(d`&2viK7Y6RUR=t@Ug?MLyPYX6&;IU7p(sfaS-Dm&52bt<-mA~Mg?aQP*wB^Qy@4>DI~P-w%$Fm5#nz;GzAsar?0kOs!&~cTKF8SUH?an4cnO;QA}MxCZ~avsHIC9!<J$4alBt8eOWfz|auYeEcuD0eFQ;ww;l6d7g4IoeTjeAON|EnzU%fLj@wR^C1_^Dedw&jYaKi+&w-(Muqp!p>*A<2iK4klrl$nA98%O}*zrIq*R;!gUCD2Uaw{j_Fis&<CTV%>;0|!nBoUP({)@^GXp0xvG+l3`8fkG0U8HY((S{4tm)VsxE2V@i=!7bf-PObtdJZ_aPx6AHwZZXAjM5`CtN)cV`4$ua9HeLY8G||K{YM>STC{mDk{@vz~7*Im(Zx9WZO?b(N0R>D;NwrHV6>_`49;I`sr<Hh1p4_HZNjs;Vu9QkmMOtYaHCGI9tpwXhly*sGE?4IO%g?&Gl&6o!Gd&S_eiXBk>N7Wq%-!di3<*l)t5y(z6wrcU1Z3ledz}+V#*GU$Vzj=HGJB2#$t;ws@5G)Yny4`hg}WL~Bb}5(?Pc9t@$6R2Gb1QQ5ZGkd4zK8=a_}dnKM)jsc7|n3ul))-$=C!0JKbHc-espLAP*-<zB<?hWt|BEg|er!t@yKdZM_y>UA<CzEB5IB)tGuUV_IF~+ueIBwsmD|3?M<k1m|OfbK-;nn;E8L0DvGk>2^P<?d4)6OlqFY^{~I4_GtA^7Ql!NvV*Vw;c-2@%&j<ot(t-zitFy=EH(GrO1o@m3P?__8NYkRa^^tryUyQfYpcIUrq$}e!QYU%)2}yUcFPhg(ES4u9ykU&U~_jSYNO_dqFCG)l=Rpj5C}yry^mp^i26)kB#zZKZESjSyYpp@sDujiJHKA`yw0nh_v$*Uugw+L>S@odrkL8?eXXwX=hqs$uHEBnKhytOvBn+#YHRm@sdv5mk8Rfes$SRO>D95m9i=nGW-Wz<nBc(&TnDmN3xXqQr!e+Aw8^oRv`gz-OeV20EhMx;dkA|D^Al6TbXJZDf}ltw5@8?J8j6!#u4pe{Bw!c-*xoRCxmvO%?k$QXR%T3nbx&|4W1)I(^pY!{e=)}HyC-%eaeii1sHs8`QDk>f{cBq-cve(MBnpXAR3)t85c&B1UdI{*CG^Ov^|jWM-S41SDAo&0G^00HgEg0qI}fB^r-NR=o%kY0ud~_C-mX@CL%iu-sXb;3Piix^{@>3Q--~F`e@SjJ#n{g6J$ceekZZlVn^Mq%9_i9^{Mc`nBeaBMrb?Aj?T&b|Sl>t&(#4XQKv!*;I4leZ@hs;>Ga6?O=i0X#&u&Kk(my}yttb{T<fSjpbe#8S#<QEs>FRxt>Y2;Q=uPL^<NxjEI>s7~W?KAl9a{~j<5*6n*K*lk8GJQ1(|PueT6Fid?lDX$Kr4Y<?skBAhMegF(qsln&<30y?i)P?ijmFcE-KUG0ZB2_EH6n#Hk^50jjs16<!rp#d+}@??`Jo)_j-2Sq_@JT^EruO9A*QyF<=Gek>&iJH|_0Qb}XJXdSh{|7@j}1`160`*30!R?jj{Fe@aqomXy@ra{i0q&-AxiH*48$XEWaN*K6yg_Rdb$=d{K1TW5K8Hx{)Xt=0Nx?ILPT>%}&6c(dE4aqgNU4r#gPSj`c~nxpM$rZ#)sb#0}-Crhh#*AxG|nr2)reg-hd<?D85wyZClBK1zHvF0)g6dtd?d-e1&*4-;&(Y&@;WM|WNvuC|RWbu`h_)PF3wMw1S_7<Y;?Jiu!JN_btRJ_%(^BvnaQ;uqvi`=BkS<{0#T{<RDu2aLvO|9)XnXpS|>{dt?n5)nZZ8Q>nESCT4l|;iZIihF}DTOIJbZiktP92T1Q|a?Kx_OvN`HU8+Z4>jC4xAb@zFl-)(xtp?7q1|v^wQ~|RP=gahh1A_y)^Tne?#jfZ?@SinVG3#?y<8HSN3KkgTjNm)7u;o7A)=w6b76)fj|k01Pn+)AHT-haauoym3;z%0;c6PO+=LJm0=>aRO{|itUF!1UFof!FV&vs;qG;{wt60YjW6!J>MrL@b?!P3{|%HVtfaTeH6s!LAOMp<02mgKN5tV^JRXq<)Aj>lkz4^m=fR00sCVP*AG7%Wna@ihI}$)SoPkDCtGIEKR2ZhxQ158YGi~t8QloVa@B^gP*SB=ce7&6!wdn4we%<`Crc3_C!nzy&d+-aheTQp6HIL!aCwueq34~cQ;N&h1V4ZM=ZJ22<6jkbmmgA#N`HBc>uH(zhBgL#xB*{4PQI9_o)CE<ut=N=g?b2)l8M=nG{?hsLV}PlpQhrUWy(_Lgw)HE56LJT^a&JE?v7BmW#30-Y?az^*l%dVoQttMmkJ-`D_NhvoP5c0?2}o3OEAN7t@b37Mf+hyfW+1Jx!EiQAnR{Tz>aCg1?o2BO%={D4x%^>WX@pX<WQ0&u>E;kATb-Sl0s7UvkNdobzpKRJE>t?!m_8eB#m(UklHS$E4Glp`;!@BJQ`57v*jou9m4GCZ*?}|19(nsSRBUC~<4U=$aL4jH7EJX*1D;jQHY*DK$7S^56HhrgSyfCB7I;awW)C|8WiT#|-QXN<>KaRb$+^^>g8wL*x1vEPwK=ld(ixCuHSUnu{0k(2l|im8ohso)8<<H?3c3dkojRu=G_*(6ks?%~TbQ6%G5*8o%oS4Y2l)82A-%C&xy)q?%_j<=i=(WB4)#yJzYsC*Q}N6W(g6J0-9!rQR;F*YoDtiq!$m1n@CYVW{Q79Mqp`VCUw#R+shx%NtzD!Fkal^=qvh<d{9J@IjPuUR<I5aE9m5AgvCJw;j)k>-;j`pTnIFgXGU&8J8XheN#{pw+MJ<v+5#R`I@WJwBewva2H&=3tgO+aBkyw5Q^JektPdV;Sw!-lz`B9#o_VH0Z)r%sw3)*3s2}=?3{TR{VmHUW1A}$Lcz3UaI)KlS>8B_dB%u<{n07|SB_`nnDEmh5gyr*L3I@3T5LFp)F8j5FSjBNFy6E*N#X!3@+LCT^;G}==TWDtXc{nrOjb1n^m;o-*WDUJX{iPAjg=Y;$8X@XyfK7#dM)Zu!j7p+`M(Gi1fV~lkU_V7DL8Fe7h@b12wNtT2gHv`c-G)7EPstv@VugzEh2)nf8dP&Ckg^gf2(AV=3WMCuKo7dx(-c)h^PHw|9J_TAPI(d53h3M}k5E3*y33L@u-jepE{o3ZoD22#UY3>$5R&U*KM>H9d1rg_JK%ZsAG%r=x5zf$i2i&5e)4ls%H1y>-)3jjCxae>r3{LlR*pvJ}L&MxTvg_wX1hNXqX}7hYhC-d=MWat9;j#0pbxcIP<2nL^0L*Zylf<7<zpZJ-hGG*p4A1-2@OCKk`beQRg^)XKJPl(7<E$7~82Qc;`3CD4r4K3^jnbyike1n;1oBO}6DF|UF*KwODqx-O-8l?R>3tj|w7;I^zkR)ud#ODLy1yTij&V|+U$5M;6D)_)OTr_$ppIFs<Y{dLNx#vFVKT7YX4dH0AgXv2<Xz`<z&sR&#cUail^B^mDmd}!%`I6FzUZxQnxSsu)&x#zO94GNv?rke<amAgrBR0(5&$Cj#N))*?m=3@i;r&c>tj8-w3{CWDZ_Ds5A2E2kJ$E%H(cEwC{ywl^0P@`l_iSZn7Bdk#-Mz;Xpq^qerA)ICqs|gwqdSS55J_@M89`aNCJw`YlL|yQT80^g*zIc&@Y5!H6F%YUmtjTm=WkEHJ2gPbz+95*!DG5<%*zX%WeoWhWSbkjKZT0T0+g%;rA)RjDDfMChgR0q48;}myW+U<FkMrMpL79I|khk0C{zqqu`01j)a{g_YyG5jj<y45qac^+)WXd>w0^Jdi$)LeDaEijJ(wUfT9BczX;|-hhX_IRa&<@x`$Kh_7uYQP9((SW~P1xIqh+uIH&ho!Dx5<_w`KKA}yO36^LA9XpA1bK*CwV3I@(0ezbgVPX8pNFKK~ZaAeGEF2b-?L(~%CN`^HAYr!O7iy1x$Ofb@HWjqR%aIg?3N<NW<dtVZ2VV#BxPo(_(<aem^31{aj6#yC<*f>7nZN!&BYIaS1^Bx&fAIS+WDd+@8c(dB(+n*FZ2geNCmuFe$q7un=ndHWEU1+vfQ?lBLwUts8Bbi18Zqx)n|GXmi3>f^EsvG@Dqp}#(q`G4370V?%N@<qI?|`Mrm)C+N7`cYcXE-w3w?*i@D0ZGZCq}tqDd|!fzlbYDka0>uHr}DeH~HwlU~GJMmXMa`PlgFY=x^A6b^D?y-mO`EycBVw9;vA1scg`wvU~4|b{&@POl3$rX6(S0acQ5?>ht61Q~>ER;t_^kw3+TSxON3Ll>`sFViXdHN6vJbSz(;6O0?J00I-J>tw7(WxX-limM(aK!W{Ca&h#tl*I^jZP=E|fzZH2h3VENYkAa+n9Ev2br_?dXTh=ldxBiAd*E2oCWsk}5AY_%Fet0R(VR$WL_mq+Li6jNvJ1?8z^42)RB|ndvGp)j~$b`+vWx5gAk|99|Zw%|O8R*x1fY|^PmbF!xJ-IXVVyULFMvP<J9wNkLjY##kE$|^=2qCGXuv~I$kv5ab^n0Anq|}7Z+gPFmRi4+{jz5;zKfuYU>9@Wp2#JB)FXS_2r%#`)%NmH)FjOuT{mOWVklA<a=)CBu_|$$_=(=Ucje65LRL*D!Oa2rhWl6x-nDcI!$34~)fO$Nq);LCKWLXoOr3Bl5cM*XYsCf9N1fD=7(k^N-Q*pW~z4iupJZq3rMW}m+@}R=5CJzy;CUXC9YpaM5dRA{?i9j>qSrLicB%axaDJisQ4P+pN{knz-(cY5QNDhXAsIGnZr+_9w(dI+&JS3V%3)+)w1y;LhV_7byBt})O$|b4-os{LENo=mOk(%*TTy#fy1o0Ie%5phMw}UM2c>)POFyB>N9-yM7-gR;wbU>6y`PW!R^0vA+*t0Hw@VZX$gqCoy{&HekLtLxtBjkYYB{&n`NHpt*l-S#=LJP=+#oZ`?26iyTjd?E)xB&bED(ooqyo3`IAAydO$~usod^)f2Nfiuy=v6q`yzWSS!R@K6=F&WpJ#N=&$?X^sy?1!tY6hH?A86Ykp%P$sA`x3{X%O~$!*ag=#`bj;YeSDlgAPuWs1Vwg3aBCJHfmHx?ATHU54??eB`(m}iJx-h5)<aqm7V+tIm1D>0p{8x`_j-Ex{(mbwVIu;;J#sTp}>Cz+8^k@z#EWyYtJs@t@cj@4WX0T|ISknEdMYIWyJ%=5j2zrh-R07tpOlqi7K52)*4c@Y_64~7KJ&GruPFx9o$iDK#@Ic=Ch89SMq@HhX1m%*I-mCnT1A1*B}^^pw7W^C$czzpvCd^dyZ|&nNI}DsMSCq{BAu$90`E#KMd5^$}skgnNm|Hy>Ye_N6wf9GcW&H2@F4d_V}Z*U%3!5T45nQpE2>7R(by?Swc7ZohbS~_Ri{!X<Ri68;{rwq}OUqAl=I+L0DSJQr7#L%?Lw7M;I%cV;bN>kn&b58`v#pSQ5~mfeaEp7@WT;wIfZ+HLUGO#xFb%Wg%GpldW<kh7n#JbX~V%YhrHxjVt2aDpvqcn-cl{@J$VOHNqDy4$Hro>&Yw|{FZYqV0Q5=q$=`tL&>o`^A5qApoK(XDgWi@wYq9f9)^X~LV?H3twKOpbA=(GSjH`mzIrSHAhffT2+`0w71-{xzerYE!3|};B7VUBV=LI#cEWU!qsQnG3NZYsG~y?kIhR(=E*1YoWpH1ZCm<7~WY8j~8U&%B9nCi!CG1vcQR@afH-Yqb1nFvE!HNjLYSf)a5^~$eASs(nKw745!m>8PCjSuTtWe$%QErX~9_ao#5E21YPpnTg;0I}7lj3;<M500n0O$(mj<b14{R5@w)0R+hH`KS@$9tcB!E{TkMl4nWa~mZ_(L*R!hk9vOA2h;An*=OpI^S>{5f*>+D4W-$KK2fkJ)_x2ZUSo4Sd=AF;Ms2)NB6(#6cy3zD0~R1UFFoH67=Cbj7h}zYcPQ#S4)%82L}p}V(4qWYhBA|#p@@!sqhP)L<LDD9*=q++@;OoOE?h}5>8Z(>Rw+gFXxppQL9zZl}4Q9UFnwRNxpsch5x<^1ksq4J-@?YCPK|Nu=-(!j&?~pw!|CZnQxPKvmMJXDIFUYZgXH87tPOk<Rc*cWsC+@)*1sU8C1AZK)<Wl0`r9=_sWh@H&GuI*{qA)DXUVRZHGM<dmT!!S9p9>h=3(QrZ#~cF>nV8nOGcB^MF<@-f|Pg;GU<sJ*#5?)@4tzNwx6cp%e4?p&lfC&rm>vR5T{&?b-wnhxXCdg+dnSD&|Kx8^uLTVsh`2Xc8Aobg>&PrBC(n&FX4nRmG>T>CV@jaG~IpNccu%pCI=BQ`AGo+m)ZbP8oQ!Fkc{8^ZKp}A@@@GQz%)NQ8yel&ISTJ3P-6wdFaaTv-{?+w*=EB`X5zhQbHU@-C9Eve29d!;~)xV%I*NWAWawd9-<()fU364%v$=%DEb#{Z>ppH|JgI#1oW?FFgkzJB2=>CEt*cI{|}ryBud9><Jfuy>2q{4Oas0e4g1F5&>f+h7I!n^p-CQ(hb2AX<%+b<=1FWfAO}tU%#8y-&6Sl++mmb8Ic71TtGWn<(-dL9S(C{iLR!1I`o`pZ;GvT~CD8M0a<)b1M7~>xprWLMzLE0niwR;g8g095aF*D^QwyzSAzLtDz~nKXn^hBNA0xTxw>KS+c?{Sdi6NJBFauV{+h1eAO9H1$;ow3d4&kORnzv!3Hes8tr2Vn{Ei%!Ktn_5nP@*~5iFEpuJ{S@!5uY5bEa6OdANwuy3M78sJ8T02?7N(W|3uYUY?0@aE5)q9%7rL~i_BAR7~(zlEQk&$+}WTHm2t3&B)P6_BC8`uRR*jL2rt7^3w|;w1+Hu6#CQvony`p?=WfFcu%_;>10bX#U4&-Eg1OxQNRE|3LeHc`Il#<is+BF!JI%oDgGW`Ca|Np36RHdBvy1nGXSw);Mim1r7jHurpW-r5X2YM1C=rQS1_^hJCb)^-im6u#JQy<)_*eK$wQO#lfr=iDaB~($Cq|+<Bjyd+G!gTdy(hT#t;Afo@c1GiDjfaFF=fI3LnY*^_s6X5$4a{P6;Lny5wWtuB@P%<B5CSd9#wtPMEzXP*kL46M^2NiP~$if1tbv^mB~Tub;$|Woz}R%vO!0Ex=g^fpcVd}Thz32+`zxP?{OtnflFQsC(^Dhl8;4Z1HN%;lAlebzv7Gvz8*y`4SzjHwr9kVnKR?}D@PB|4FiDAm*CS4Jqe1>aqr8N0?RyF6{}&1Oa`MAAO~ji*|{(aB58TRt#z;ew|o;ov+8jZy^6RV9MXc4AI@bRuA#*^25?w-uynnzw^YHxg~e!)xAp6;&aKp4K_ZiO$VyE^J}B}!&0%oFwB$g|?mLJ<WFYmK)0+%jrMPhNQ^z?zalgK-)QNO6MC9(MdiGH08kz`CohvUQM3Of~0Il^8X3N8HO)B-dr5qBf`rILMw5oYz?2WerZT-b*b7h|9vEgM5=kWi(AKJzv*IBg9h^1YD-uTUYlnE|k3dO-=!jrzGHJo~nNII31i-a5l!I;f)3z&F6W8<I>sFc?@m{B5Lh{*omuV#>2;Vg7mWZYDX71aEr*Aq$p*wpU&ATwrdvRSBdEij%I?I8g`<lQ)x3;MR8O)uaFBDAS(LE|wgdvx$+<#}UrBy88cku{UMX(JdpZK`dKQ@~m&Y_L64ID}9-Cm|9c_=S$hj*jr(Yr=QenW=5!pb9ypmS_<mXWf&>0ZMr~UIx_e)FlC#f`40_)+|b4LDT(KiWsKZBh86X&?^fOA!U4Vz_jzEEi1a7lB8t!09FZBZ?&c;0z<O`5{beF{AmlEf!uPCfep4hfNf!9`12^($jKgkzjLM|N#~F_05Qt29ao#{shQX`CVx;X;_N8{fzUw{No(NR+8Xd_|Bd2mX{-tB^fncBh-w^eHT|}%O|4qiNvhI&jv~wcO=jvmjRytKT0&j+v3%6G$k_u-X-u00{5@xu4As!rhtKgZ6EE!CBWpf8I`NIxzrJh?;x(oOmS&SUUHWq$MMZ(ojHO`0+@B)fz$upq#7C$GupdGH?)%o*HKj<Stev%AW5cvJiByUC69btt!0DWwZsN&d*i#P0h$m$L_q7?{8o=qW`pp}RJzb6gf7%*@tq##vOhe&*8~M5@2i!>ckhI4k8bbk*u>)*BMLMf|rGQ?8`}-FWTgBtb4Pakjb%c{Q9RLTb#VbDjV#A3Z%N+P`Q4h*8ah`+&J-X?U;V1dTdR><yGJblQkweiGwNG0pNe6cPPAy|c<5#9D%Oh1$$Lum*Avh}a?d{Ty^eDf+9hsj+@VKZhI?F5sj5gIKKyJ`y%fq9Ru_l)>|LhPuQ=#z+6>H_{k_7>+{YN%~I(74;j2ohOOO$If&q76-N=hhU+xVKKw0At#XH_L7TtYfb+?`BxHrEz#O@I%2#S8cU&Ykd}^BVIvMKblZ*kaQ!tC=JGM$X58<1yN;s}YM{`64!om1h(Mb~Ef0*_@npVUvA}(XS_+Umn-Y^Bfn<079n9H?+SCN;}G!SR6=sfi)%*_L@|{WK>8Z2T<IMJy1+3t@$sQ!Ikq2DXYHN5`6VS&15z~y<s_Nf?QgOI0`A>c%xqCh>zb={L!_=zK?mF>>U(ohFy?J*X05XEM1Y%9m}{X6Zt8pRO)UjdxAp;f2*AIu%h1=qjvS_{EbJ~;il{=1cQomDGQ>ze5ryut^_PCKjhzsq1;o$5N5^$ZwolFC{>^#bF*Xn*<f%pQW@3_nFnMWTB}+p-(~xuagqkjA9p-6NPSUV{W7P7B;p!Nr;mR8O_t{->|8y#4i@gmOOC{xqCMt%^=2iSLQ&yuRK8<KOK?Gne`)E_uwV!~V6h&<aRp2PVV$H~5LKOsIEGkNu?vNbqPfnGv2Fp}Qz2X}g};sZ=>JIN9?N(Ob8=D(y206dijr=_o1Xa+V@~vkQMpdXv|DiVzeOP<mA{q7s6B8MYc^OM8v)AKmQVXG;!-Z!?)gHxb1PNRlK>AVmsp1?{fHhKY+2olfR<+X<1F1sOpcutYXn5+438QCy`88&DSw{SNB)b!BD0l%e6QJGj<CpYZANRc3Vu3}X7Q<LXR5@0Q}XLm-4!_05dFsXm&xkn5!Ix>BJ|GRzk4>k8UC9g9F!C{K7Qte9;`zO(;YzHIg14?0^GSL5!Vh&5hni8jto_ipuv%OR9rA4Q<ynqEhRUUFSbmkZ+u@TM<>x|%q<ZMn*WMRKp3Fw)0u~q!L+3_MHD2Cb)PN*ASp1KTD12OBG!N;A2`meUle!@@$}A&HG2>-2?|Ld;0Rpzw6;MmxBn4TLg<Y7k@r@X$!ENMrH$jH-|)aldM#<+OoKSti5+I*b8Yfq4`(ysYEZO6Yi0}gX%HW8b|-o)Deu+(f^H9c;$u}TY_wsSy-=dQin>dhN1oWB^*pfF1A6f_y(0w8H8zIcVc?zanob7|9Op0X#85rc;9909r9s-R!e~X>PD_1e<M2kQ-Y9<;x#Qr_O)aM{0x79NZ2HD9EJfK7!F?#2I&c<GUI^1(ceH~I(iIyqOk>O=h#Sz<-PE{13;LIdn!`;A&y2B&&G@64C~W?_KkBFLxP8jyyoAaa=?%cK#kB62fFffoVZUXr<TpQll?=7(sYw9dHw-N$-~gOaM)lG?1>8r!AHJ|hOLTuqSPpOpZka)X=TmD>-3yLOts}=T_kgI%KWb^0t>Md>d{Bsi6^b(go|!;XuN-G#5O>E}Fpz)2Q*z5x?~;Va$q|e>*TEfhbKT;i9Bgt5#77~Zn<avw#*XUZb=9;vNvAy-0-b$t5Yg6uaLfHl;T%VEUzJ`!>w|WTKo>()=6)~(kpXJDAMqE6seWkQJZO|8%cya*OX-Jf02*yJ=pj>wB;BorS=e>J10(qYp<0|{MUDyv#j7ra%}%B67TsWCLydVxg5AI}Oc6nn(kHrF3gKFhI<xnN9QBqd?Rtrb!H60zA&fvDin+2$5MQ}?7g#-wD&T{kejjQH!h9B@imf1gBPJS~S>)rbBOwZ!;oWi%bW;O>+p)<?Q<{$<N$f;njievsoAuOX-aRyOf9Qq2tWd?S=c)J-vGoCHN~F+JfC=|=ydw2Hh_qoHu>IK322`+jBwU4!Z=^MI1cg}a$0#CT)E#zAB{(2znNCGQlahj?Y=3{$^@s7WEZ1R8d`-90zjSd{+}gs9SI-doGTBuG=0~j(aPc6ehLdz6>ZeaI#a4=SfJYVUiXS{9so~OBKLZCe_D=|~X_u%>{r!%Z{aRlu(oOsvR`hCXHhG3|cPwV`36F1khTj_3JV2Io-x6$YQ%d!sq@ZVl6pNUVP-Xl+epva0hPCxdY2;4)&w9ICe}@&*)7)PVZ9l$$>Z$J7bKSj!jZ`LPRNW)|mAD7u@U;^fbN`SKIC*L#FZXT5G~KI+hBfhcH2U*jN8gx<t#$iSq|}S`o2+ke>Xl^e;hWE9jv%-*tK33*RA6EQ*E&$hr;sQSQGm>Z!TZR;vS<*%bWM0|66pvIEkU4AxR&)B1FnGcYkkf$_Ac*LikTAV%v8RVxKA#bf#nb|S_ZFyR&TdHC=?C&Mtrg#MVjoxb?xSnx#`#&C1;!CyBA_H@dL1dOW>;&`0?wf@x(Ax5`*lDWD^``!G(q;EZg|3MGI>RhnpvoSh>e}Fq0w}t1b1mT0GC)ADqiS^ET{I%Z0IR#1<l~7@0bARZ!&(F<{l`$Zv+oJWI3+CH+<-lN!g1224Y)bV*}0A=toP<<Kr+4&<@AljT8%iBafSN6_Y8Ks@X+i?TXi7OgsUADT2xYS&g+Pc+xxX~U6c;_SMn<q=ws&u5PAj^>rf{@E)D{=ruwR$IKw5fGL%ssQ>CY-Nd6fN*UI?p8+c;LGq!U{~bPZ6puJwSzTBwL}fVlk>bjuY4`CG;)?50hU~WoGlxGAH;OLS&k)!&kSnGrf_jKTvNOE&L|N4UBMsCcCUI8U+|kEXEQ^<9hifKj<G&}5<^yB#5t0$lxc6W*xW`H$dQe&)UH@9_l*`ZWEKCOu{yln3ffa2H)2W)MCr$|1s-t;^pSnQ%3hUP8+O-v6meaaPqOK#hV|#k00#Rbd-5V;pu}drZHRV~C3$p@VWrUALiWAOYe{l|Ud5#3fp(gL;5aR3>ONL?y{NA2tOm(Ny#%>XiE#VqRr!hXdFug2ae7YIpz)(yRQfIVDYCk4PJq8YG3Twy<bIv~A5JUsfFS5>_ee+5V_EM+_}EXT&iir6F9>SvS}BUiRg;>el^G&hrKEuXJP2_wzJ!#+s84%x8q)agNCyep#f6H1CX#N}3p5vVM})O_qSXL9*c0NIV#Xd+Ogl;-IZda4Ds?k@eEllnYpi+-M>JF~goWZ>Gqdx$y@=oY2=g6K>ueo_D~qBAL-y*W6VU+(dsqY&gQ>TGm(8GZc(KH}mj7Xpn8KrM^`-~VwVZ${6i3f2NWh{(4>+a5_Zic+1tZWl{TM^{j*{vO#EilZ+pa<e>Rx-KoqR`M_aiM-N)`0>%{A4l_+S9;5VwX?v1;A^QfzZ<VXl#DawhIiylg={goE)l44Mbi<HVFmc*-PwWotY>mJG(xfY_dp!KEDKF}&iE#s2^kH0hc244H4G;VP?fGeICBeoiugqks@7w|mKv{#n820{{EI$p6gXgDZoODzotBJ$i6ZpVZQLg{w!TH;=amCypU9tS;$^%ZDFpL1e$RZgy(uFLoz*cDTHH?Iy(8eVAcAa#Uvb1(<zm-kt7Fcl)`Pstc-{h}6WpHSj@WR-#F$sfy6wNBFN)r|<SdSMZL^#Y#hfq_g-U=Q(s*Wftg}Gd|8$5oQgF>q08#MSQpF1nr%(PnbD<g(Mhl!a+S3DLSS(4%)Zn8}8BjbNPmk6-CuPhb`sv@~vJc^&U&98__Uju7APC2z?43Y)3PtwloHAd&=va(X-^8o$JP92&c{hWuriHh>UAhjYMS@E}%(%zx8c&z*!v8oG*ZMAjI`(7TG{y{D)j=G;Do1*UK~~Cc5(183aX5gE>Rulab^B@_oQh9@7N(mVLuU$P1xg`#u_5>3hBjETW^HOattrn?={D(UCBC4s{8=q#T7D%JN*nQ^`{T)~26e+Vw=cFRjC1Oy130Dw~%Dt7j3_09Ko7`In>!U^AgXxEmomsDE$B_FL)P!N|TBy#RV?sarKf_*O%l*?toCp!@nKu{ywD_&<nUfIpBwVG2kOopHz+bPY`lBP|K8O`L~Rc5IRKK;iRf+&hb@p?QV>Qsn;s)bAh^l1rD)tUM)&ev|4{=jni(SLe{eaJrl<(d)iMVo=Wl++Pnvvzl+f7~L>)0_G6g%!zo$1&%ySX%^m4eNWo&7;=N}Hj)n}=K<NMkx@^{(f}+4TxH#{oB}itZpQzbn3{!Oj<X_{ZK=+%dZ(4%V@^|N@BnN)LxR{P<QS?b&V6`fCkeW^1NMDhRZ}rM9-in+@nmAwMd`;}L;`1hkWQw=Y>J{-rp%K=#%Z5!ntJsIN~Wn^2=raf8O8Q6eJ8SHMO3fZO*%H#Q><6(AP0mXZ?VWpk;G(mFT*hOO6!MM8Xvnzn#2zWPgF=?E>10n3GOL}?6L1dH*7mwH|(N==SvN}cP$98!QP`UJr_$B4ZVn^AA{Sy(fafQ{+@V@ng|vwK+Z{O$pKUM$j!g84d6fGv8`=o{nY#Nl^V@dG%P--_0#G$?kR41_OzhMWM)$^>Raj~JzSXG^dD5YD0B%ezgkTO@QPO+vAsy10?27{Vjl^5>eI<MMrRqfEuWTesUr1q+gt9w5MBQHK8Tb3V7G?BwfZ1@<@v!$hjgcM8nQ^+25#?z=~$&${|DnIf^hXb52Bp8A$QUuY|*TE;#2J);by3e7F`xhdF>57QHgUV^qVb8P&m)yDVk+$&SBkT7_$=fZhz9s?BuX3bXeX7-&%{XZAs7h(ju@lK^?n+Lc_F0Xucz$e999OyD!l>CzH0PHI?(x=(HjQGuw~Paf)u&W|gu$-Jp+PHrK0P#^$$~d^fZQ&=cnX&X~4B4!P>XR%Ni*W=QYETn6*Xh`DJn1j8<#6dGxVAI`-C%G+jCKjNPz%XK+^p3PSgSj{d>m1e?(QjTy~*J9}HKR7)%&nS!!B2OROZqt2iyI854aOHRvTpjaCM*|;~{kXlxo?o=_?m3$_%1E1D*NO|+#==GCNV=(lflbKP23=~xQpcz_)KZ(5MF+7UFzh$`#KXfKe6mK(rBVH+^cf^YdOh}Be*daP?84Zn4h$PjU33(#r`XzgU8IhJk%|eP-@vq#i`1ENe$cjie*!bnJ8q(?sz&{!8MME0@N?K~vFcpG86DY!g#%2usMXrrPyg#w&Q@gAgi{oNbaEi}pr`{lj8rKZ4da3cWX?ev0S7aMX4*g3WUNZNN<+73)keQtjupDTK+$EsGDkX?dP-<%(ed6G`W_k+-*NpB8{Cd6#Gi$TxiRwfz_>O_33PEDfWkFQv?RAO&r%vgqk3nx<@J|_HhdlTCXCA<;~tb&E6ye;SZ{L|$qtuoEBa*L)7CC6xC!{sdwQD`j`cKapD2CI>Hu`H&Lcb7jzkH{49R2El&O7bU@TI6=$%Vh*c5e*Ft*U=F@#mdaK?^}Q(Yy^o6%^GY2Xjc;t4hapLuy{$MK6kWXNFh0f~2}3WxDf?a0(>dq{IHU^8sA^;XFVLO}|JGV}{xkcx5`N?(xOUL<*Mnc=IBA-;__QTDrtFLdSNx$?XazVLl~>%fn&_h+t_qRdy(Zn0eky+8AHoLl4!%@_4iIfPxGnYo&sUWlJkHBDQXhnKak_ma<y0$Mh!(%5leWRgz%XXAbgDD!D-0yEf`vp~AeP_mM2%t{Ndyc~~C%+v7oev%+rHXZP)G!+7z)cRYoBD;zLTsM<Vk)r%;<z#|B>RdTk8&FQ9-3qt4<PY+mKnlC0b~e(7s-B3d*^ugJGDHAsjzPV$6YrP-dPBdZ?w^8Cqtu1KCB)6mwgB2dcgy>TG_W-C*Bd^^mVrDpmt-Laqgnrd%T8(tTSN9~4H?&wB)0piRfDc05gH$NdZWjX>Zf!NaBp$)+|(7LY>J(?1evv|VphU$ZG_WE<Ss-ZU6ZRj&<_$s^1OBU?}wsl@?9bCvgyBai&zko?Q_ci_Ey1nGe#|qQ>OU!{=;foZUy7D{I}v1OP0tS3eyI8NkT^XYQLb1JWsV3XM??B><XHT`xXfq9iS$&h9Q1jiV=-vem5eCi9u~i_`9BR;S^&3(Yc=9;ldN|_$@Vyb$zgZs4oUdR%;J-PST#??%;h-En$&QS}l{PEn8j;iq#lb#{#8y1P}g&zx#S1O8m?3b&sLwsATFou&8|kVtc>}kF(|0Z(w-3tWa(Z9h17CMohy4^lj;*MP4c>M@DcHYI1vK?JXr5rqL}-xjA<7#Sc$I4tKN8W}XyjE_efx8Ng(X&{?FRCOV319fdaA2WZ^F>VQFNbPh@i-Uof?eOEh?bZ*{gzeT$sRb$CZwRDVF!W8GBx}rtdgRGLlH?l(XWjv{34XrFMtqhtuPS?Tn&lN1R@Jv0xAlR`Uh;(p+dn^Nz-JV#&dQP%7_Td0I&UqAQhfPdXdf+ob`W;4Max(p%?u&qeU1bhhQdyIh<&^D}*1>cj=ILJQs!+<_$>>)IRf8=14gwe|DZ6a6FcPvFO%Uu!yiJJ76MR)J$r2jry|wx>p)N4*a!@eSVWYn%{=A=2>kjm7)a1Ayg5W+z6$Z5MjkJ88|JTfYDeE{NBqV9AvLL4kNeR2x@1Co#YY(L=NcHWk&_75uQ5aOb0*iKy78^2PhQpX5SC&kG+0P*{X7WmNRwmo5!nJS*bOl}eE9^`1op1)Hz3FdaZkB!oGDa&e>57N7k{2T{donAO-at0)Dh#hDSQz*K{=THx*|Ah_tjN%k%;aHY=1p@C-=W~oiWbt8B8gICf^NtZTFFy|CP7<p)U4R<yM{S9n`CC@Q1BC4nDXW-?7u@*8=@fE@1IqhbSHTT{|O%jvxu5^TBSY^YF>NfSf?{sA1b<E;^_}|1A~P9?u6w*b%p)?q1(5Fg-v~V-mpa<vkn_HDe=V)8h;2%#YyR!>{)Jp)HRzaGvAF21I9i8oxW+<7+B=q?Afx<j@o$tfO~MQmC3cbG|#zFY@3X6x?=mhmBwM3PFy@^#0L>F5}#v20;19?cjfE3`)jl##?9I-$;b%8OUq6MOYn2(2D_E+fZ11oN~Y^k9;(1>|DZS<y7|B2g04SbUr>nb&wFd%E~R*bXbxuA#fNOWYwLO!I3RvIUR6SmlJ0Vc$`xePtkctJ>AROA(Z%5eaynATgJ^AMx>5iu&QPpp-dWqmN+)!YWBB;dBBQ~bDF(`}^}&fqd6FAUP8}XK%IaQ(>SvdFd$-!S%uS!g-=nya3*uNV^43_ywb$kuN7ilZafxc9h_xqd>(AP{3Z)=fXFadyhxjLY5cV%6Q>g1AL@m>SVE$at>|8I7NrLPn$QnIsE#k*T2hg%(fUpV3D<w4MO)v`q;TY^k8};AjL<poD0tYh=e+>qD*Jr4l;<5<r*F6rF;Ca+}a7?HDGw@6#uYj-|<!Ok#A6HA-SQHA+P>d4zG*LS?zF+vxYWq}9&W8BCb?I^6G{}v58of><e<VXI8R;T?!VaUZpleOSfyym8xteK4*CA$OMeMw_mJj^hf#&A#qV_=oDErbP<pL9jmKqQfr{n~nL2}_dubFSopvN{<Ht&3l@)j5GTRh3Qca@TArs*<>o&d;v1$=bE*U;E7`zTfXZifO7VUl#dPUWiRCm0Zd@=pO&6AXOFf(KR8b?ut{5SCYg7Qk_wj1x)b^J#rbf&hNV3O{ZAsWN{=m3Xv98|xw}^JlclKeNUZA{{VZldP$LaZ4u&uzedBX#h~<LSPL&FN?;eVRL)R4u4qETOPZVd+e1>A{O^M2`pbQi@xtvCywt>`Vmi%ws~MR;%w##6V$-%>V}aj3&82FwkOy?17UIYLCB4_(qX3%=@dhx){VgT?^2boZXQ=x#>L4w<gQDtu_c0@>L#eo2=N)Vl=5q~HMQ(O9wY+-IsA__O8QJ$WNSdBdSyF+!$5D1LK=6zF|DKqYr9F8uqzvgAA<O;33WkGXP2_wg2O?aEtA}Q(C`9?^j+CytqR45^1~()hM4df0nykw%y+72kUU9?4%Qoyk}Zr-{D(LA8ROLP!rrfZt{m%=nGj-k`$YsU)CuJPqZU6-hJo~cvQ-i;1wW@8HOX$r+7wx8S7LdG>c$Wx_9rh_E;H}>xiyi)@*2XDfmuD6$;%vE<N8uW0%3mze@e2>6f^%(rfbltYbb?X`_xVYxP{f-@3%>LXYz*}a+&P@jbEWV%OL_4YNrrL6_~{T@C^Ia1eo`RvZkbnPIAXkz=-pnH+n_T@mkXdiXl{Lbs)mcNrWyXKykS%*j|kNXtcncs*o+IFx>{>Zz0P3$gZ9E4WNw@q0;VNV<eLRHdng$w(-Pm#_)hm(>Jw=^2Sc7Tvr}22OEEgZt}jED{^?%UuhI9jWl17i#ZZ|VsAkWu6(B0$jFNt-x$~T4jWxRth}&_G_Vyr4`F9W<+vNKT;&|cH%K7{cy?$iGF#{l!O52bQXp&}2-S;!Nr;Uyh|4>r1$#KGhrK5tI}g~0U~coXDJ0lZ?$N%+X&1$>41=XY?yvH^)LlU|ApHYOLI3YIb~a@HhBo~7xZH0!M522e-z+D!6#Ce5^{dXZBD89;WHew1DB@klo5r4&Xjs8|8zE5(nFEzS58>(2m#qe_$a%A7&S!b8;V`^1&@~so=$FkB*onfM9d!N0I$7Ttu)_i`T@m$lym*<=FwkeU39bPQNdWAdRay)vr0Iu{eUw{JeSoAL)pmEBxuFuxFB5vFqu(Mg4CVrTPpc$XFsr-NvPTxDyt+XS(?6w9ATc4pHcNdf@SFz_Au4_kxFwSnl!oM$d=^B{rtnk~Xi~`OXIV!l7KK(Z9hFDyuUG+1<QfNSEsr+H#K;bg7M=(j!yM@3?V<72>NBfMOPsO!;>>Bib$RAifc|_XN1c2)dhz5%C9F_u%kcF0bQ*glvi5+|=Gne(W60e%{9U;5uX@x&UlE-k07U(|SQ%|oN@XOl-NYR!G<yQykl>FDTrW4m`i&0BGR8L6p?JsqbaV*RZ(Rb1#>a81ZRyIt;55nI9bLj0to3JeC|DTdv0$ky6D&RogBq>%5#i%bs?vxn(M+4=AnWdrkix4W3TM~gU^sux7Yu7o=VMlWRAwdd`<tDwr?1S(DL@_D1qH#-&@L5nu!se#SzrMS!j$dfJSskwxw~{u?g;hDO>ErLL*E{n{gIzyemx|hE{bneDu2xTse?$EjPOw&=FGS4Q^Y0<I18vJLW3qzHU&bV)G8mly!IyA*yg1_>8~mSqULC-y+_srhO_dKN!jp8U=7RzdVHbVn|y_I1}Y2?5}JL!i!}0B``dr)XeqD3r~kT#y$tffYIdGRA@G`_62Pt3*Nf4FQPTDxD=rQJuR6@Xvp8|-JTxqOjbsxk>fszSg&g#cgk0PY?^$8&7#1H{N44Xz{wnEZ*3Po%lFdE{?Vk-sZ}xI_B#~9tByzEQ;u!#mTK#!8MF3vOtcu(7uOmtI_!ysC6e2K5M1Fv;v-%lA_U22Cz^ja`)sG<rHg}wGpkK?J9t%PM!RYny6%S`IUEZfkOf441-G$D%?JEde7O6wytWh?I7Tvj_(<~*R4j=s=OX={<L3*M3C@KK{hc;h}sG&kL%I^kCT>{XID%Ipk8sLSr0FP$`A?=r6F|5QMBS=V#dLZ^VO7#wKuRg}F7|4|jeVW{WZaXcs<+4=8B=&aI-2Pvz3IS8A>KhgXL*lF|D1|cT`aKfp2XUIV0FlZy&nBbLA?P4Im$$k48F(gcDGTB3-Gy{_-nct%D4ena?1%{`Z?9PGd}A_ZO#%bt!vJ9OK-335RM;7Ym<;kG@;<@eDc+f<y#604foB&zF_%6#D<)xJdZU(R!qlDL7jKXi@i}FR3=d%|s5tuADNY6pW9EabJR9cDY#jwMXwc|Nj`KIbFjoQZG@abiqS8#LAu3yi2+N1#NW1zjp~?nTXLg{R3dxi;a>+1)nh(5a-V^OjidhHTPEzFfmGUi5-|ijJQG&=6n_<37uJ@Tc(r`4kXBu9~fI_qI(`8reiPysy@(6d|xA1T?%JO%G9zLK^{FO!(Gs3H3yo}23#fV)2Eny`bS4PD_<?PNB;ydgiKr}7p6C5KlAXj_bExiagInZB6Ot3AR>pII1Vm*T#*2OXpwe>GX$j@>6u{8wE{zl7YZCt)WU|BYj{V8Z$-%ex<ioxT(aiB_WwL`I++|MLaudstmp;4@2ezNYYjwo~$x3K(*xJ5Hl_ZdY2ni-T1)TG0tjcW);cnill7Z9zT_EzMF1*SwwkkMzJcEn2GD)N-+`CgRfOO5u4qy{@y_nJ-}hFf(JWZ7Mp080i_haDn3HagPtKe+<zmPL7u9Q_EI3FFw$$g@aNv_}bF=`PbEy+YZ|!GZ>9C?pdl>^6jHC79w#sVlnKpmlj(CHlTyQAqr8xV4>&a865Ha~jFd^dvoPgmZ=P6c{LfE&P#y{r7UPFB=p?(ziqv5zx1X!{g<cfnNf}Dfuu3@>1$mz#>A*trjCeubK((!#J^oH;cxY8c)2mzDkBKLWH^j4!~`ZTOG#w)<5qbDtzud5tr;JpwcX6Bawe2x~)pVkoq7Cw^I*W?2g*vg4!>LSJKPZieTN-;SWD<Lt4|fWd{=H0=SEH_XsNst9}yxh)AHIA4=mRjlJfxl!@)Re%N*?NTy_8TJFG$Mdi+o^&;Y8>9%OzX~@I9!E!+qgs+lPJ{1^(NQjNm3lJZ%yR@H%ll1ADm)>;l01F7_^iWCE54B1-k@R_iPCXDpP{f*rfP7|D2<T=@v_t@wC&PJ2mvy;`l$b^kRPOjGW#K}LB=f5NM*z;i;M|P0WgmKRQ%#*;qa+uoBt0vjB$+A8m>ZcaDD){w+jij`Z)r%<N4eO-7p3ux`YJ~`xi^CDk?5ymk?aD5S^+wI&=o!~ZJQ3jAg$9hqz%}SjN4h%U~EiiT8PlB!=m5*uZrudCm0S+mSbw8obNWHOfsdEQYI@m8*$?z)xuaE<2wN_0c-)e6gts7!6urt$26o=7>P#nS~{8aq7<e|-G#P`oG#R=S1yW&5r;@cM1#^STW)cD)oDW32_DSXKfhHkms?F$R*UMJex70xjO5q!S-%_8C>X^m=&`ltS_)rsm9;VZYGBQS7)6)<1_`4!PBf7O6YXW!C;IXiop{QnDU$V>o1Q*;Z%@+%<k;f&wM$Wpsw?K6RuoTg{)h!4m<1&Em&>11D8&RWaA)zS+OPVBho5O9%hiy4MyUC!+}WC^q}ZuU3X3wM($DaPp%EAoT}YxW$|6k{v%YM_y}#v$+ZBO2L6GM6|2BkuW_o<{X!!JMrsJpj=F96!Wn1qHmS<mKyHu-eKP%-KQIV~=CHqo#OtCGN%4*qLac)o12}(m()XP~z(zsM8D*sJ`vZczJb=P;(pk0#)hsd$y0CkA?U%!i0D&<Sr>Ock2D0Qo1RaES8xT3DxXyAaL4-5ePI<84{K+V(Q<|O0k4-%_%En(_SJF73(S$ZSu@78_PZe`if`C7}?yq@)`hQFx~Yun8!(;=IVYL@%E%Jnq&vfDkuSXoQnGKN?M5LWMAo4BdTahM2q^9HGIul!akDgC`TdB9B;WjD4G1J%@%dg9_0?dE-~)0Z#X!WLgBD!;7Irj)^!6$s?#eAYPLUCGZWEE5*ruehFKuIriD*rKf$`=&q&pL8dHXnP<I@;v?foIteO3gvaqIAsmuR!?WD_7^ksy_Qqi2L$sswX*FK4M_^*+%=zRu2yn&D94s@x~J5=xPSh+bSX=+BY&%Ht2rUo*uJ|`Zt0t^UAR*o1FYDqjd(^j5{zslWosc)2jZDvgo9>jA_|CzXvc&pAOe%wSdak01`&j~V13!Uk);nhU=Mn|I+G67SBMZ70iP}=OUU2UnVp04Kzd*V5Ga5|_-N;L&TG`p*My+(KnCt1<H1A524`yxdm(e8x6{^}QixwHkuCDF4jCOx00F>32oi+IkCo8%+OtfrRqkX8mag{JO$agt$JXfgf!81(3b~bOGObVoAOKQdK3Omz;zU&12onW>s1V4&5&3|C%AlqU66J|M9I!!UAG2lG{(qtx^D81@Wb#0)*=p-l)ai6M69OBOCgGt<LUlMWWQXHCcqf?0F(p)_A$3C4FHM@n<H3<0Xj4K(k&X@vpp}wDhr`Ytj^x2n5#ki#Oq~sga~{)!EGHdoJMn<94h-OQ&#z;**^V>v6>&J(EUADtDwOidh*YtZN)gPesL()~RY4<lgsG3Du(k%Lj=Q+HXh1@RCmc38NpNKprcRUsH%&4i=%AY*3Zi*F8knHzfiUwiWoAJS<hekLh&#ed;=WEvX@CW200AHh6)X&p0Xo1UzyrZRLIRTmECGba^C*i4!$RN0s3_ap?c?%<RKQ>ymA<+yMnv4@I_a<1Q_d1%9Ik3DVoP!y3=YOiV6UD?Hhk@IaBMbr57dbsT~NB78z~sKq4c+6Obo|QbQVf&r07u%Mi6EtBo7i33>qvpG|X~|N78ZB=`^+^Cbu@|>d%P70la8>G%8w<(x}T&nMhF-21cShlGfF%k~K{h(Sw({u;6$y7ZvHiS=`3rR_0a)+PF~a;c##!PR0fHrk;(L5QZ?-ZD&grQek!uX?Doi*yopOeu}Lh-=|B%yUy5>rM6O+S8j_?+K?{Z?)AOcFZnq_+C=+H+c!xjVsol>vR>`ok_=}QJ7SB7Sc0nYpO4PZ?g5W(th81eJ}U+U3DZCTAQ};gBO-}Ro`!KC`vED=5bo$TGV6x+PIE_nOnp3{>6IZj7=1TPkN<98SxD_Ga+s6a9aoArP#H{-$9CLrSe0($gw;ys4F0JE>A5wcL6QB1q7{>lfgFo$$34`rujdu9YS$#Rs8LzKOX-)9L5Sit9S<-JL9AlSs^8LnI~El0QA0tJ&_yj!uBPILXry1;>@xr6Sy`EpzC<W3(zE9lQ3zJh&-9CwVX{|<6_6+#Sa~ZnHkv++?NOhAd=+R7>DX7A#Uu(?y(y4K>WU9$?R<*4Oc<|(n#Z0b<8U`GNE$++$TEzkQ+TbYW!Vvq#;i1HI`|_H7sd-f4cV-au@?(eH21S>``fk5!7Fn83!DH}B5bcOc7^v<!R5&Paa)XrZxC%ggjf$%;c#N8N60?WdLYt-L@PP6;=o9(g!if!FF_z%wN2hCd4v|^*;b)J8N?*l{mEHbT55$x25_w2iy-##hZA`k9cdc)nr&z_q=Rq^{4FaVu?UQo09Yyu^p9DWH!(46`6h*Rrc;KiPSUt-oj(4XNDq|9qDK&Lk3*r0QZ{pk1?EKPEBb3{2B0JlOBKBL*86ktw{lS2gy)bXEV+$ZeK!cxVXThX$pc9zkGSZ78y%)-%Sptt&V0A~<Pn%!dZ{nj(2wG-)l6Wwo~}ERA6&W{R(=G-@Lc_Yup{<cl=FXopckuWItni;53+yHErhw2RQ?9RkN-3I6RhMOt6nm=T=LSWJ5004>svzWnvvg42hWNd6vYU0AxHV^YOCQ_<(6Fzz)u-k)%2&`{3FCEl$E!`+<n)1KZS5a#`hhn<Dnv4_yje!`Awfr%Wn;u$=ly*6e;{u+DjiO!`bx^t{GM1tOxq4)sEx=M?)fdFoMW=u^^X6?`?(gwXT!byTYbb?z8hvfr7H9tSq@FwsNH%n&k+HB(aHi5eS>Dha)~GhC{jCTJ*`^JXwS}3^zm_efxk?;v@nDg&Y~J;vSflUiz_8|4El0F!$@c)2t<HKjkY2%ZGZ1J$L|x8!&n9my_-zU-!&~?&$u-ARprmgoHl|<QHlSC9{;etmodHP(m2Q0YzUS<^#56aP-;>7jo`X;XH#}P4X-VyWzK7g{XK61z;hM978!AX0}Jp|0V862~4ZUQVu^zUXBP^ukr@#6?duGV^T;OK2v0aCBQVa<UtV-%a^b|Zg^Ed7Is%qNZ-W)fgA9~r*fJeAa0VAs;~jyPa~zGHhEs{yzMds(}q^S{Cf?}{h9-)vS)s(bkxx%<>>uZVbA4wS>}-Q$ySHPQ86x(7A#eXXx=3)*Yh7ZDoTFiUmh-Y$2(>dtm?J<wZn$*=Kn>vCf2fNJ<+ej(FX5(-Y#dhZPtndz29}7WT&$~IEP?GUs8B+Tz(*|3th!u^?|;+Mr=kMQO_!tgil67+Ywqn0PYl93>u)a>1EJO0Xdm3Mhf&hbjBz4Pv&uLE%XcAxxU7UE*;&jDO{nO!F&6b2pqH1=|LqVSRSLr)wq!ntaR4(mqnmkDo*;?ou;Q$)sYwsvW?d1_511VB?Ed|>nqzwk?XEE&GNOCTWh*EkWpeFfh$6&z^Io*GR#YBge%2n%611PJwujV?-(g3NGBSA;e#d*A!Rof>RYN6wja7&#$Y}+$UPaSc&wd1e^n}$hXMm7@bXF=ij!V#*D(4IGX%ceLs0s>r$&yHI}3Iw)1PNWIkdacg#k~AOT=QE#8r6I{OwMM^9%dbQA{j-Eo-(GUSeNr{!phXbo>_fQIJC>a?$r3Kp)J@z|U#ajQgv!Qiljk+|+6ez^zW1UWxUy|EcxVeG0rVVeA<y7KrM*>xsJU8T^NJoa!`TF=}F%fo9Y*^$w~qA>1x3((whmAN1vmY2fSZgFTdsAW#&AE*>dYro1!waf8La>*kMZ*pdJaTxF!OMWfcsGVb*d%Q>ZTX`uP8FxALIkNeTVnjk7KPK{=`c4u<qfgpl4|KZu*oo_+P|L7986d&^(+;(Cmq(<f?+($o^9xBPOX_(@pMr<*9mWM2_EpGo;A;ul|OpUC0O1Nn=EMze(@j|hJZ<^X{cca*^V=;=qVxm1bi>XGd4?oi>B<@B={PvSPi2@ZY1Jbd8ojJwkonhNd=JRlzO=LC%T(VX2*h@Y@fAKdIJ&acG=bMZa{4DBkD9UGtzX!Mu5-w6xylME+67__WXeK_+Vyp_}I7k)Gj;eTZ;ME*bd^u(4{6qcidfP45y#AG)-E!Ls3CKPes28OY=o_j3NMZOh+;=4I<k>K4t072ME#=4!A@P*%Cv1ddt9PtL4hI0jhzY=7>O`UVOtj}fhH&A?Rmv5#Km;s{mOP%mp-76+C9&hU-`LZXScKXq0X-x|biCEYx&2KIR!?PI=j<fmK~;CBDD0OJx!g=0IMs_u8}lpJ#nI>)hdU4mi|?4g5*z<8d}ZVcl|(2Cr^S;@FMGj59IFC}{XuHddX6>i{RF{B1;7dv<8=??=pZtyFczy84shn-Z5B#+Km!~-ns5j<qAwq9cF|;r$8kv`uj~~6e#>a3L?@Dsg9KWv0{{_M0*>^x?0vwW#)f``#vYtE6>7;2e_8ZjB~J<>jalrTnFO+Bc@wm}F3-M`j8IZhRtu8K=T05X8w;UB+ijP)n}@m4vAWQ0ufIJ2xX$BEMs$401@cjFRT8~BI$$RWffixa{t)RxgQjKsqH-tfRweRRIpQ6DMI;~tS3ZK!4-x1uvNE|9FW_6RO3YQOJQsBCL8G??ph$H?361frtT;9_P<Y>!TB!y+RRaYr5HT2pxC-e#CEBvYN&UF^c>$CCw>$&4YKj#Nf=nX}t<;$cm2~UdkSzMrSp`Wnofsw8+K$5G2oylYIfNZF9i@^itKiGQR#rU*_A0B=D&B&!3WYDj$tnn-Rk&5HLYrnhwQ402=1!}KB(-Ww|EN|-f8qem1=XH;m6+O>Gvf!?pttvfv69+vr+H#kBz<2Zy$Da$*xMMPtg`*bKqY&b8yEbMha1tpU~RwWjsL&Mis7@A!{IVYpap&t0W>N~L=HnbFU93LShAxN<n`F|X<Ab<{#La+@(nc}QKUz4i%^Uk*ez}#ZP>7A$V0kGOf$(HK}lyWtLTWiZiadfi<c|)LewyLL!;%KP@xLQ&xEF=C5L$MxCwAd?R6eo==DtI#N0mxXN~V}oUUGDH=l{MQ0@-=xLiGa97BXMhK6|myz2Huewf9mI%xO@XRv_@Ez{)5b{`!TQFt+w<Y#|khuKM;<p{X<a%(&7g{0682;A1f2|CLY`d>;D2I)heG@@CO0q??1&Act&ALzox_a<@+fJ#&G$liuZk}qk^83WR_wgmA9+6?{|_t$9c(_I>`yy;O>_htXEP!M{q&D2K$>XRJX)Vg5DqgeWc#>oAFfbw#sY1Q^TJRv+0=ceSsw#<2M6sL9YLedCo2<3CIH}l?0yYOP++SR|Tz*s`_OFa~KqmY1m4$vwoIH{Cm^sXBew#7X|=BM&V7sy<98^mf}Fefc5^$U}u<;Y6;bc_hk_I!lQ8j&Enw}SwlQvMr}x?NieNZZA2FK*xp5=|z_5->o$i1_Sq57sisX@l`+L6(uyJuxn!w<ew4(fUPbsMIe+?so-Go{lyhS-WGh2qruIvWurYmg?~St>k2;>5DCyd&wxy1g*CP11PkIB?)=-f%#c^RUs0>NbB-XWp}u<c|56gd-a(`PgOJGAH;E&ILDST9LI#X2O6IK#PMKdP9C7x*=fiyBxI+5QSU*x1zVPATO<)eX_8Oc@0wA9<kdEWqo@1tNLPa7$s@JRq3>ttMaaD6Hv<PUGM?xtSnvE+i*_x;K6NsKTc-i2iOR;8Y6?Ybc5sAK)Shz{jUs0ev@|$t%ZgOqKJkbg^a$WLk3S$Sam$^Mhqopgeh_=OOW+4FcmYw1y~?sL^7bt@OU-uQ#X|R|kRC4W{_A71aHX&n-t0Py(v6=oMdCDgY*}BoF!!V<wU-3`#LOZqlDYlp!HHC=P`m|_C&$YLvjA|h5Qwa-4#<SUF#mv@Je(Q^Fl!g5vG_;eJ?gF5VL?48j32n0J~K%)xN3|X8)Ttz2RD{+qOz?fz2}u2{V*ieHUUMRiBUeZan=_Wkc{Guq^0xCk+WJ*QdI+BycvywUI54EwvBz`|6GFq7GB!1+7B6oBR8VXR_l)9A20ttir>8VLjY#A0tbFF(0k;cdOQ`K#4-#qy_h^CAqm9SRx>k!_F8Smd?Ey^dPi2R$F@TgCvq?0as$z_CNyM(|0I->+R+0u0_!Jmm&=jBo)Ufbr_FCoa<I8~*{b#d@Eql?dy3G(%5u)#3yQ2yy$MSeuMfyS6Tg%REI(Z^Y7W%UX#~3lX^=aQp?-QNdt32VFBuCmTTaAYvzge3N*)OlZe*TEZjU%j%?h)p|IhrXfsZ^YqL}9zp6Q(LwIFx66j2PFxj^I`W8I)75n^bAaOjDWwFC=sRwlKbyJJYSC2(oh0k@o$76L%K(G`wXb9$PO5a_lLx+|1lOHwqI4SG$f86x8z=EXl-PxT8KtA#Fl8Y%Mx(~NBMYAN73{|s0UD$(}m%|>eiZYHY-7^m*me9^IU3Z<_=unSProxnd*L3=qt$S_i5wI8dS097zoVO{4-#V`y;w<BoMvZ7paoGeBNyT}iMO|tkt)<ym6E(d2X5}{6NrPV!)n%v5T(s+i$jMyZa4FHi1h3OI)xc##I+R#D_jWl+2X2B0_%Eps3G23;LOzU||C)jRN*{cV_=^J1!t5F!7+lz#v{I%*{+L-`Z!~rlVTQ&Ez&4UMQAV@~C+m*+D@LohLA01Jzz6K5zYygqWjJ_~cM~<~Gt4>@YWzLI&2&72ewpNId{wNoUEwb85)Cl4bv(kxAL&%Khh%|7Xe%2X8K-ZOE)csk7oPOg0R9prK&fv}d0R^X`Qd>22FnBX=bLPf~ByM3KRWQTF2~K$FVXz)qLce24r`QJRVsRO}XZYd)r_AOAL0SA@Kep7{(zNPotdH;uQO;y55f{CxoT^#|v8{PA#FL;ErGn-kCH+isO7oCmKawb=UGLvQgyx_~-6Z1&Ru`;H>cO^zVDK?h{f7~04HhfhH%CGiCrZj`3#2@A{If1nN+%_%C+cro&wCst)x3;9>-ld;sIa>z9)mF6DhB`Gx?TokMC}AcpclebXP}5w!Vo0<q3Z;@HUSsKpCs0d<ItZ1SWp$%`B0VEVg++;bIAAJc*fs4oJJnJ^9YWAi63BlRoy(Yxs_1Qv@Zprpy$<n(Y6Dt^`t<aKe04*BD-Q+7UOX|yEWwyFjw2{4H+ZhLS<J=yp)kOUx6g;@+nURZK|v2l?qmDbj6jxqIO_3S27A~dnI(DtOH4fyj27Lz)pj~2B-zq1Q5T8gFAfi<ym#rqkybqFVa>214qcnEFMU2yNY7m@#!YhA&Sc)X6!zczp?6|Q+=+Q5i>F|E9xqwwo;ZzAyeKz@oso7DNGPW<2vz8hhP}nN$%9T`Aq`Zy2AoCW;&5M-{@+m>`$^^LjVXqB0^qwI=O5xB0o$FC|fy`ZWk$+#m6~5s`Z~N`WH~Ggk!&{E(iJy8W5AMUo#HQGRh><+J(~5>34OVYh7AMq`iz}IN>cbq|>>vgeg~}jFvIUx)PwmQ$GGjP7X-lBWqrBM(>6Vlu;0h1fK}UnHR|9`%N4E?1%SM$Wg4HW@O<QvRH*=d@~>D9>{V&0NZ^UaEgt+scybL`FIoCoSx3%c@gAk83K(c?I7b<(gFtmG4t8!T^sT7ssW5@OGA5CCFcF2xcl2Fss}!yVliQkQSwMQu+EW8o-w)Spx=QI`*APlEPhH&BDjm$>?I)UmHY^NtaMwUc32R%SYi7DT7M^38k++rZ_!IG%f(GuOmIK+6<Zx>BBRQx2*DXtWW`TtEGTG6M92k#z|^uZXl{drG9F&vExv^<`LhABcBKO~$asn{Cus1lUV^VZzAmwc;z%m@yk2Q$eoU<ts7g{r>a9D)8vI)gv*-E(6(qzo9If5Sd(p)Ze&?y8S?I0V0Rww|1)i(p6eOXV9*E$hfZz&<7c0ny0oxwf<`-@V5*!o^qb5Ns-c5ms;;MB`POWbX>;Uqs1l#;h2IwX-!|H+=D%?<dV}|cHqg!Nl;vbX&MfdtQ_^{ty_FJZE(xSE?)VRVs!-#<Dm_}I=x7Z$u4jIpZuN{l<(z?zG40uq}8F$qBLJZPDbAn>1`3GkvUq=JhGy&Pb+6C1qg#iXcdy%}j0f|DERh&`gG&^zU>cYevDa{qI<9vWL0B8YKG?b2nEz7+f4Z4{JVt%2rQr2)=-QW<Atl2}0;B%30iVJMe69-HlrD43EdgQJ%WeuD~ysctACI8X}@}!N7hVV2INN44HvA_@&(Y~k7?5(NoE8+F`*yA{?@<4o=CG^8GfKqOc=2}poX3sZ{y}KXy@LUO>l%ByK;Y=XFCfP^sq6XMRll3;>{mKVJh1$jD#V44ip5q$)IL{x}7^yt6%SD3B4Q}hTCUuEUt_O2<)WCn1oWoTofOn^{h`=B#5VI-$KO6!n99o(*=sUpu&JsyK2&+zZnhXEB?zBcPpax1M8KL5x0u!v*m#M!OC~s4UJmeMqVEIQ6#xQbFetj>V-U;hvyYtqJ9aF8aLjuu0W_NeceD7>|2KjE+iZAu{zchFyKE@9gyb0S3<EangKp0XKT$(y!m5E>1)M`qpzMhkTmCrhBFlg8;#z9$8-%dNV3hG3GlAX}}s9ROwqjhP07`?R8!V1PcG{(n8CvdLu<ERqQshu+l-b!x#t<WIsJKK28tgaG9R8an1)MV1(<U45ntg{i$c?OOZKuLXGNz}#cr0wIwgAS#>=;(qfAn>BSDI`PCm1%QQV4d3$KOrd8zVu5}L1nz=$fLhuR|@w}*L@&D1B-w92GU775Cg*4q3-M>*L_`qCm7|50`D&m&0_rje?W1-;=-I!jF-}&jl@UC194qB^C~x>Tdt0ODCpJftg_G9r;B4;F8V`}^bU#6IN1(~SE26WLk%Kqy8fFxP3h6SspR|Y{b?f0oS3a&@>%Ty;2;i!1&JmFOXg&Z8I%p$VpZ#xbMNs=#>&kmk74LS)a}gj@8f5OKE!HGLo{gZyFk2s=ZLS*K4bkrk3)3oGZ8qdBesOn{bZAIk#YSN>^QluF0lW1`f~kC&4Y*lR6RIUnX6#3Xpx57(L%MxE{e!}M{2!ADP)BiX}dKPJW^hS=E|f>C@{jNzS#*b+YGEyJQ?HCFs!UP38SP~ZGC$LHz->a#@X5>f;E8g+<bRMM%N7o3@YoJ3=gOnIJv^eBy+MahJ)IOr#VHX-{e=D9fJX`j_v^SjR`6WJv(>x#5=nW`9Iiu;QQ8*ZfLaR@AL<ea37@dVcJ~B?6T~4Kui6to^7UAw5M0PughN{UzxpgB8q#@v6E|!TltTQ5+ryq=mFGySO!9x61{DN`dKr0ZBQDcS$_uNSa(?9WpfqIZQH>Y&{ZLV0m$_ccYQ2XW#-|2{z<3w07S;*<s}#SmtG|CuO`N?WhVE2H%SENmbWNg7#X?MbWFXOrThTuY2?MKRU(7@knf@*M^hh^hi&ren}?<;v{G{s+da}mA)Oq!navkT2qe!Z{EuPV$~K;zAAoftd()f%EUBty<QrTyKOoXRNRlLiZ$6wnj6^~0F4!0>kl&Iag~baW!U=tIbj`hHwU*t*nG(s#ysxG$>xT(L>~DY#mL^sD9*_M>{%dxo8N4Z!!+Qjto@{xM3830c!Q2iT)bTm4GrR2$J&5(S?p1!eLI3IEAgF8DyPL?J-_Gx<tOJoHp-$BYb;|LNpwTnv!~<P4cillBqL+lo=GDB+K9rLMS~@%8v31Tird))#IZch!g-gs2@CKrz3dtkt*^M3u99n4hYfuzNVdF+m*!2;7-h)mw|D0%#bWJ>UNow+TcPcv-R6gEz=%$1+iQD1~k#7|&LK>at;MzEqVUVX?pFHzdu#kFykYRQdZ8(Jo@<<RMMmSsFpP+x&ugn-QF4yfC>s`a83GZ?<{;WxE8HXt`x6oOXa%Z|HGi$DFpI>$=G-eMCd_dHpO{41c>k3h5G68XUo-+4z`Vn2YaB4k)2$OYy@(h&o5vNxDzOi6iZ<%=^l9djtSdrn(_|k4%Ux!|)3h4~j?U&=$oHFv)egw-zI7=^Bi3;QoLA0{eL6@DZZ4MO&fgvCDhH>m227B@G;;oKym&t((!GVl5FqSyglta>q-sRPYeAcYIf*R$ub<756=^Lsx{hME^bsgetgQHGqG*pIPO{&^IzPH-Tn>R`pcxgUPmm}|jBYEcp&IRd4tZwTkG3(o8=w{yU(T82D<S(VSNGrwPUN?23*bGnk?H^m1s;b(n`}Vbjrr8X#)HvXKFwTFVR;jLdnTs~hpKs=K1Dz=KTCk~1T12K9i4gDrHK0+pht7pw|2CrSesF4)sLe@T)5AzUVj6+7wl~zyjPlAzEGQ(DQM6pRA#HQQV%|%VIv~Y@7C;%pWCt(51bBqn&1i{dX=!_k+gu;kN^wdCYb^?O$#C|&i~+j8#u@GYth`q!fVM4SR9I;MburZRVEFJCsu?t0s)kHwj^hdGi;hZ$4Z8`5;&zAW<S6J#)e#<kuD)MF7tF7#hgjSjqR#n9Xz#AW=w`aQZjhmeqR^R_gA4mwF6H>UkJIKvA7*pGB_amc4k=cE#W@tD&Cg)e2W(6zEhePegdYgMW1bF)zl9Fbz&#(*7dk7C!daf3t_&TmBom&|Y6iAEq9Zh(`c(U=A;(JqNFy3X8Yr?CrM3HzmXQN&4J5@W8}=ELVg9MFrI+j2#UxNPv>Q38G@3Ng0tQDjw1v1Na|M%XNoyi#@$tfwCSJ-MO=b<8db4u?R_e!uJW69C0g=T;w27<et}==}U2=hk1^%i~J~nb;R&kq|^k*RHnfq+IDsm!!7m${eI5A^Y-PW|;sHP<c*I|3ao=FCDSd^UluPNNyf-Nv>_U05q>NeQ~01;R?6Sg5<qkOh%juINB_D%QYXKYH3gwRwntk5SzK*JQDpdhh1QTkH@bD>6YypnNkKIZ=9a&~<a^=et$31&rkEYrnj2CNkWn52|#(o(^9Q#wc1Q6PiJRs$Q$jy<|Teatmc@`Bvhd?h$L5eKo*E%eNrjXmJ|XBg<8x&<B@%b#N44{jtd0wOSIcob!8*8S7zF0-%gq1$cEh=^-gF$;U``Ehf|Qo3_?-3eN_JWlOxun%XsAcq(g1x_uv#r{+SvdYFJj)S=;OU}RAT;4Obx^_*tXga0e&Z43pBLhXbmz|6+BFZ%WAw)_aQQ+vo`5@g4f$rBY2P^7_+%4=8`N68pY=YE;LjDd(`|js<P#j)wRo&w4u#p`F3-i+<+^)t+cvb2z#abYof4d1^!LbCLIEz)+e|d{QM~2v%$67`!oN8zW$)E~i&ng`<h!_p-l96+HIN3*MJJ}FlJ55%C&T6~>zd#k)UJ3C*Oxbs?jX*9B+0ZuX*`Z3Nk!n#L%gVjD1$4jaI4L=#02<h1a8KZ85au>aa6~9z(N(U*VP9D2s$#v{=_8q&U@65!HDQes-?nHU_*vVdni6MmYv_(8{Q=WZG0S4tCEufPbBw1;B2Ts+!U9I*cS+dGI-*akP1*UPfVuur768k;WwQ}Sr+O!%H(DO9b*pkh$xcl6uhKe*-{?HW^SUbl>cXuII5y7?Y|{=bYJkxHSb(*`dA^%wI8?4?V8<UKGeMR|lu!oasmw@jL{Rwtrw%<Aod`nSrx$7k&#a&L_vov39ogwS`2n4a7#Aq&eM+qNs$MXRENzJ?IPn^->5RQcd8UqV16&w8Zh{Sco48bF`Qi)Z4Hd)Nwy9pmP>WQc(Pp40p`Rmvp4A?-q?`;1hg?h=iCe0ESt{x?h|qHwaOoA4Uu#R=!&~B@WC!hgbHLtSpU|c(cbuqQ{Ki0w-1;j9<=hZ3lIw8@@#5XMV#=m;A}^y1tH-J5&Q}@uu&1^KiH{T#n!$<;Er~(GDhK!#&SQL!Ey#NNC^eV$FXFx%gB6ydmIc5m<1b2k&BAD0<d3aBnDJ>PnDT|MN_XQWFx^|A8zYh4_na+o-jM1+g2iP{#Qtdu-j(z1PHO7UF**xrFc*l`&2D9pv%0hcjFaX*4XO(l1xR_-1F;c^R21DljR$B6jAf<zrQTSpl7Ru|>l#?r?K#_v>1P=AI(!rljS~=%j0uz89vzm60FP)f84G`g533mFm;=2$Op+@Qe8Lj26tZG#VmRF+{mL+B)&_p3nO>%JaY_Fr^MPat>yE72LiwWHt`mWPyt9+Pjghc|;0&xPlHM~^zsR#ugFP?*Q+ZjorOv337VLCZmA_$!CQ`sQ<JTUW`}qN>9K^o{$t>eeWmZ6$AX`<Z#B)_bsxD4m;78uZoXXtYNo(MvrrJ?95Y`m^4nUtuv;}H1`?LoLF{a*e7bHw<;yST7{%f3ZWgKXz*H-JAc2aRzY_uM9R^}*YRU=S~CSE8V$`#<<^>^^h9PqK&Tx9X0{=fg=!MZY+5-NKMgBU@Z4FC+6Fafyg(u$RNM=QA7*c4X)=Ax=9TyW)hSE2YzWMf{*f45Mp<c)@wU#rw;Fr=WtL;ZM^0xXG^nj*K{QA!`$em{sVhYH$LAUf}b+pWQ0KJ0OKo5e>c!O!)KXD)t3J*1?uJa5nEfFdTKMUGW=W2S!W*&<lr5gh!>5D{VD&+N20%1|35q5CvvUj@>7(Ro3KFIe&MTtP`0fxkR5Uk2Uld<R@4|1g!Ivm6P~HD#n=a>5alS%+45Ui)(cwl8OU?TzJ@ihBR+3UJoT?qSFZfyl4t?4;{bT?&PwE$q18i};M$Vg=6?btrDwhP7jr@Ika14{}@Bpk14f(+PFqtfScz=7>NEp6Y6Ru*Nxf235Wyc^k^M%<mvz4>?>4w5144P6V8ch<#QEe8+@)yTFFESELHVyM-|{R!_itQ)<Q*<`MV65Tjpf=PbB^0@K`16WkY^v*WxGK^u_&F6J(Ps7k#Azp9{02^4Is%xi%mRWLQE9Q>Y7yW^^>q21wv73*l;1bGIBw|UEXWXHNrfDF|oU8fcr3l@%w-(<kLXJN0Q*cHYilEKa)xucV0=OO<S)dEgALVr%kxIv1Y)1I=(?i{~1swWka$$p)fumSQ9%vhFzYN52-$b76APo)HH_)iKdm<PCRUgUB7`9ezY+J5?x=}#ZGmmq#KFsT?Q+WBYG4`Gu+`&IJx+mI9utqGM!U}Joy!cO9Y%mG{oPq;DwYMTu|AMD7w6PxYZV1kh(_|yEDn81ql_653hip6V{0rzk7P?~-0+Gg#uJ%F{=4Ha*2Ndgc^`)Dy+BW!n7ey85Pi_+Sx_yT!6yoLWws4AL~ek**#%48RzuZOD=4S<~G-yFhqfz$t#f;6XAZp?Ddh(~cVfH_ep=b{6Yo7yu!B<EDWbkSEL87`2v+2aY2^(-yQ^n&KHMZYNe9luuAncG0|c&+4Hch^T3-;fObfVWVOj&)H{jQCne{VpWY%HAJwzb>fjrHWZo4B$zHXVDqJ80Y|q5lk&zFyF-v{&mrZ<^Lw;N><YF=Ygo0i0UWhs7087l7W++0NS1BBeAquRFI6cD=^T-!C2+#-vD76_uw^~X34)M$_E_5Ahli4^XeqcOIRQls^TQuFZ3s$wy1e4ydf^yRG9iwNQ*hwAZrp!`EKpcq8{ebo351FE*6d5{j1+7q?g?<5|u^!Wcj<_vk&)G3Q?bxaq}bz*GHC!yH=Eo{H2o=5<D%ID9Cz~b6&XfkWA;>pytO7erIIV!Fd(3JPCSTnjD){)pb@5e|*IFmXAnIMr4_Kd7$0yV*%mZ=Hp~OeNi%nC=Qf?k3G7#DHmVUK4z)pAQPbZu?IcK0&t<)LIE&1O$Y$_M#awnP8@(>00RdwPh)v1fU3_`_y#=vdyG$zrJacKOElF#+vbPUGS%a?1MlOf{?!4Bb<d;$fAc>si}h(7{i&~2nR-yYauWm6Z7hH;?q_q^PCn$mO!o)Anz09E_R_QSo`y^T6ex4GN;D{BwaA`Qim-rUnb20ReH!!$C|T;BZ{mXKC}#&0O7sxy*>X$p2L14E9N-biwNzJ11~H_^=vi2_!+F|N8jB2(vq){n2E-Q1qCOkQ6*A@)7Yb;Kh|$;0T`97(!-m?*BbMrC=oK@6KfDah)s^QPQF7Et`+UP@UVG;sZ1G;YOfzll5K2&@1HXKaqF6+86P)p>^N+w4W8zFetbOG!Nb$Vh<nzTr5860IJ;W7cJ1UwmAnHYAmA+&EN;!ZM8k3u@g0$a=LT6cd^3HXO*CF$3D?55^wJX*z?cGXs+Ejr0F8pf_lGr?@$*!a(35Y5ANCl;B^e3)BW($yDNQRXQLO@j}kNQ8V_Lu{Q10Z64fPG-iY)%XHRnKO-LVzETB_30>JEw0b8<}3*{Ic5T!rAvid2W?n2ok`J?)m;%+RBHb!zRJ(5=RIY=e+1J4AP?Vl7l>50czQNB|i{rY&rly5dh!{z0AhPx?tf%mGPH>0ssIM@{G>TNVB#^>y3#ogZRDFlsxAkQ%WhNlmxrNsCTph0DvmE0UrWA0!jjVo%`SH>JzJk;kh>Rtl9sp4Us<^eKS8yK0r39@l0G7$H8gRYTdr7%>1{{?mkn0b9ZDk8ae51Qe}ZUl_x?352!Ou^W47gy4}0C=1sYgkTf3-=u_oxa5deYi3}B4dzS3ao1N*L!X62Uc|8&p6(%P6l%;1k<|($%XYAbI*br@3$L)a%Q>|9s{Lb!;zuum!Q|s%8uD5Pzb*hU@F2BW_d;Q(A`<plBK5hIL(!WX|&qZ}{Dl9yiw5;Zb$E~$jw%yIg*-}SDo_JA7e54NNlgaRCE*C`v$GWTw&&Og}NsT7+nP!dUHBIMU&1c5Hw+!r|Pz7(5wxoasR>z89$|fdi;)H#yFsvN5BI@@hW1=cHQ}4(2PjyH9%x(SbKlwYiw#@W@cD&BKMHwMBQD-!gdoY)U)Entk0##@(4@KL{ef877_wM`S=C9b<t$Ez;TkFi@|F)IY8g|ZZx~kcIKD8?I=~mKbJ~?%^#YW@NK%mIzbW82Vo!Q@vyY7pv?PqIy<Y(<h{C>?mUjI#PoUHqbvC#S58Eg7Jg%JxI$_Lg*>gzA0n-&x?;kl}d3IpO`E)PW_qPP(!Ue)AmoS!%8;%8&`cRcU5pLngQzpH**^`4eHcj`V=pH!z;%<)8VFl@>O+n$mgt~6$2&!H5#eFpY7p@_Ls>=}bJ7#q;Vg|wVTsRD5_4O9dQk3@BWtcw=kOO+*YajFfdvy0~yR_3xm6r7Id0#y~S?HBVKg?$6aB4a_YI1^Qbhk0+)7V4@wW~Y=gG$2jKBLTsK$#tHXVKX-H6mjvd_^rKxY4`~x3Twim)1Xn-9D5}U&y~T1OrrZuie0kXh7`M&NFjv)NCU+zlu{!mx)f3>)5MBWOes;O`phPK;wNjmhYUd@ft`r|xQ+EqHkdgT9|@Cpxjwwk{MMLR+c~drSQrVNoQMoSVJj3I_+MQ28=gKus6ASHLb8VJ$d2upfY;ez9yC<&`nIN=|HsU!GPk2cG(r22u_aF?gPA$p)@H@;UdH9$eiD?MRH`zn3G1q`NX=+44TH^(JH0pi5g&vp99Vmu{jK4)7544*vRjoCb;AOul6e2BX?D8wdfsjO9jB;*pry<DN;S>m>Ehe=*Y`MYU44)FU1cLg>O@GIPKA+CO|;8qHf+4^-o7L`Y=CoB8Lrv}Gg~uN+21O*|3rUnA|DhsGEKqRRG0PM+OMCz-&`SN(i%izMOYZbpkgp}v+*^tbJ;7+b@iUxoR#f%>u+zEAL(Opc_yk3dtGd|jT7~nH){Uji2)l@P7z!%T{cU4P{+Estcv^FX4CH8PSwpGIY9({F06>l1EQ!dUW56~cJi@z^YQ(3{`~p7fCUmob#baHQy=4}&0Eu(HO*Y@tMFlA<en5na3mt&YBukPoxH!O&h&ekwO<#%HI-$TCOn{zMFvHcNvzu8wC$hzZF>Wk1dVGW!2yE+s-uB}6a)hWhAc!wf+a-6uo7~ah%igXhl$1X>2UZk5m`1!HY_M<R6FIi=DYpgnBCv1t7<H@b8mGk>Cge`*$QgjEj!%YSI^aK+lV3E^cIzcu~<qjK7H@CsdK{C9G_RNI}u=LZ92{LM2^Q#Y~{>Dc#g?QQW^|{ilp}jmy~RYH(S~I-g#};FIl><PDd_;7Sp}he%rr$;%3Q#1rqZ9L)87=2{&<9Hxw3|=l^}(^k&Oi^LwSu#$uW2%wNT<Q`z>iZoO2g<ME4WnOpAvUuK!xdYaP2L={poPb;0@7+0s<PsJ3(!p64B(~5uFG*md~c#y<WQc@C9QZkiHC9lbt%@A$yE3C3UcVo@Um+jB=!biu0LJH{9fe^AlplQN}bX-7WK(z@qT%$FfPvbf?_HdW=R9jz>p&`3pq}a71#n|y9g%qP00uCD5(Lv#XWWT$Bjt*{(pWZkfPeo&7#(vWA83!3j>S*R^CcnC@&Odu^IW>fwM8^U%k*JMWWlL4d?PTl>A#ur?sHh}XnSX~wDz>n5HB=msC&HrOPUqD<`N%YkRq0(W{#t9(WqxGxlri6(io@BE?|H);T=s4EY$_H=G@B$*aal~HUN&XX$H>Q5ZZ(7s$J60_GHZLY|A0QAYsLH>*~rbycd6s4xSd~X=aR*&RAEukVDW&$)BZum{aCi<=g8=3@=FV0Gc+Cyh#%A1F>Zh6rUY#sz+3HRU!w3tR2Ufjdw73hKm*IHFp8{u^F7sn*W2%#@AP|{v*l*0V&~?s>SH>lvnJ>3em^TtiMy?}6H^mUf3LT-U;j@>PT%F$+o;#_IorKv>;3m`qoXE%zdqufZ{jAdH&6MT-86sly!XUxci(rLe0rMQ%bVU3Kli=yJ|A;PN`X)f7?e2NI|B~~#(pVD*GmZmpRy8*$AulcOkoHy0Rwuy7EcRmg`ufD7sf(I=#xGF8dOzGSgTiM@!-SZD#FII6s5U15}?22XsU^a(7+BU&piOeasWeVz;LyYBu+n4#g+NYz>xSzppS*2$<P4$NVy;lXQDOIrP&}#oQlGONtHBRQ7s7q(n0YuXU2_@j02QWBnm;Pi0JA&C-ORC+dkf==h^UX7r7I^HRXoN?F@<d4YgDA!m6m5{@;|L-4B^DGaH+ERqnQ3s1=G?SPH~w^uQiQ9+wA*(ddN3aw34`LQxDv(}x9!4+{(|Fp3f}5yS_H<$`!=b)cvbOQGO!VU%c68BtWq)ZkP`AC#&vOO6~UP$`y+!-IM}>;qpOa^uqB@Nn|L6NCT-TqecfBa`DoB|<O@UMLUN!K4*Ulna-9K)C?$p%jS7!@`(H$Y|tYGy;(_@{lsRz)mhGme7SM^nfy&LYI^fV+cngEJcJBFoH<gV3rhz5C9UU3xqnrqM|aQMjlLn6e`6d^e}=*c}N+JCJs@B5yV}i04W#7VKO4(s3;SJ=nw{gVz~y_<zQmKhDZX;fyCkxi4YrZfQVLBBzPc#3N9xIP?v>j(7CRTbZw?ys(~oQM1*3fsL;4N5<DmmOhzC)0ze7iBVhtc02Yl-k8h}?k<O>BGXVes<FWuGB#lU8LWv|uA+_=WBm|7o2#`ev*^ojR$BZ%xhztx207eJ^00Kh=kE~gY;Od5^1dv&3W_k*P7?v2S$YZa%O;o|RVAxKIqA=sdFQ1i9MYyfNh%*}%4~%qk)ns3X;N5H%F3R*?p+p1UjKxk5-Pi!j%K?3^hr-RdGbL-fj&_!@WhJYslo={_U2?(f(A#CIbKih|%TrVanVFl=WwBPasRM*x5;Ux#(1|e>8uwhsYFbr6LDXOIuw!mPAK?^P?UJsJqiyDJ2Yhh8Le7D}xSQ}`0l0ETrV17RF<~Y5E8dbb@+3E#AUvw@@!5i9nX%H_Pe~x#6gHb6jN#hU8Ru<KH6?&d-YFw=7vpdx!9$Wwul#QKwC$iOX+s83O#_Qua<>5N5~#bxjY0EJ$*+S#pQdH_Zo0ChPWmqt;owkj%y@+x&8TH*SL-b*6E7K8%j%9$Ks*ix#(=wFg97fhlfl<A1)6JSdDDVvJXsgE^8&1d$`c81`!NbPkMqZvV~dS1E5?NzaVUS4c!3Mh-hGIvw4Czn?}@c7h$;D?MK)xB%B2}27O1drID8;9n?>SNlx{g125iCgw*r%I5Sdl!kVo@UZMEY7GXnOms!?@0*xqx4|KS=4oB+7MHwh<r81r94g@=X39&wE0+I3sDxO}ZcWPJ2U+lKLY{Kge#Bar;E-4Aoy@T4EKM}aD7wx!-57|s_HqI3&6NGlf4R9@L|EQ56Vy`U|5+Pwpb(o`{<3C4U0gw}b4-15!Keda${kMG@u_ryrW`8bwHgF}^EG(A2Y^AxAM-SQGStc3J(FbvXJQ$8M(hg>T1EyT{fGC-i+=`j*d8RvQ$ebqd!Q>ZyRknR=v8NehO!&o}3+oUJKzE--e@s~|1noL>L{&SWRa)pMt%qH0<8nq3ru~fzy%jQx@n@b$hnw!?DsGZ7dhs_)458kUN`zVT;V&x?hh(2s<f4>2jV`zWC0Kf3>B4tDz<LUoIL6~d09wjd(NSiPHhttFbg_;PLK{^)rF=4TUizRK(Stp3?#EVAfq__Aqilvuz{3O%k)AZlDU^@Q#y-*UOEwlI=>p*MY57DUX#I`Sh6unFJU;(qXDh%<?Eu3e)d&cIglZ<q^rBpj;eTSKkxj2SK<Mh7Xr&H;i7(cL+KnadN1vLke6#x%r$=h>zQi~*=MQV@*yy63RHFoIbA3EA4+XBfA`@uSm8}4L>vL$|tNPejUte{%(w7Pv(Tdu3p#uiC2@)!FIhyjrAuaCI<FN#vTN}#!!K5T+pXADY<8kjK^L+)?nRR*WCH;E?YV*$U3_k@Gk9Co{Q_K5x*M*pjL+c(jl=?;&Yi_DjGup_rPOE(}>Si(>P4|0%-AfsH=&u#ZKw*LvpsLCm}k{&MNdv`z7M1RB0-QV$Cy2n7qP{f(7{|&0v#_i>Y?SmVGg+9~9?y9KHrZ~`8XP;;Z^LB4lWze@E`szCBpr2uigs3I<b&1D^UEM?z*KOTWdUS=UY!oY$5uprJVNsUY_HoPBfLR0lweWjA3{6RRo*5a4#2pb4?6PWR7GrLqJ9T~U4x{+$LJJCzPVCLqd>J@PjYyBH<Z;n?4d%$uI-t#=r)ZsDK{;|qe87|tC5Tm?)og@`<tz^@(f}SZaTn5`Td_psp=W#Z>mcs6>$GzWNP}u00TDMkoCy-ys?`JN{IanKO^x+*+pb(NYH-H|g~=rdxZyK5{!P73JZP-mfUbLSI$hl1sd<OB1-Z0a76J^u;bN0(`(fQZB_xtvES-s#m~IYm1npOAbX4jqBRAd>g@69b6;PdaJ}7)0NgCeoeDEY$=J4`rk#R@X{5Of5ZF&t0JNQ5~Pr2ewYV-^HKQ%C?d|ivV$Xrk@QbFap+rH;az%GVI!G`(PE_=z|#CMMpy@_kevNB8{{5|-uI+6*#2pfbD$Z9M#lBGI<yzlNVylZq;T~io>rfPB#!ssqzL(1BBOiPpXE^GIaENn!q17yMaZ=2i*Rs~7oVImWdTxRD~9ix(G&P2ld1S3u5U-}q!6BSI0@JM{uZr_0WO<rBN18T4JpiSp@z}j#Cke@jPmx|XXQWNHnGiwYgnYEi$DsEu&jZ2@VA9x*qlysCcP(0NQelXP(oK@eM-dialtLA6(-(p7^g-{LBBe}XO!VElaCjC1UM6a7oX(kdedZMm7xgmL_b9;%?dzL0Dp}0Lp0DuH2u9}o*mdEyA_<UeHOA#rkK!G4QxF6!5CM>R^y-ujlR8OR{r~!slBV%X~h&acz1ry<Q?nHS>S>l$twi7O_Ei*<|K}Sp`=Y^VruI&p_stlPdw|KA{+8QtFMRv6q<=g}2F!{fJx-wN5Gx@y9qLX@lcS4I5DZ`4o+e@f;43!y-X$uspE~41VXCd$%5n0cm<m{HWCIdQrp?;be)w6@uqaj@^lQ0ZfcyB#x`Mqj6F!%&TuC_TFK=l6JFZWSt7{{+K@ZzJ|SYf!@M}}Y&32jN$B$~QX!VcMNr8H}r{$>UXq*Ke8fxtujibTKRgVl0Zc6&625<sTJT=^O*lZ&8bQ6*~uMw75Qk;tiGn+>>-!nTGlIwH^D0z1t!vh4L}XX!|X5!(I@v|QdUT0txYXx*a`zw``^{Av)%kvVj|z!-=yb%45x$kWj-qF>l895^AV&8pNq?aWq5S7Yb4jc3)%I-_FTc#HK`sRPvB4WXkZcR)CD>_H%Bq!YwaV*z(e<ER_s{@qi;z$-scZ*mwBo#08DdL=4&6Cz-f-1v>`qIMTn6dm>Ne?y5{xwyPs=MYm^D{JF2^)3L0Mo|UN8Q`gBRan5L2wkjG@B7aZ4USsP)O|%PYSWB)F)Ijeqge$8MNw}s<5!3q-b9rZnwcUa$>pkWNk+|T#WXy8B(IP27(&v+wN?svVzrA`do%n1S6SC}a}uz>SYMc&tNknN=}`~Pl#M~vm|@2B0B?~3V*()X=Y?;-ud-cnrp;<&TYMbVd4P0BpD)eY$Zy<(j7sf-E>lyIRXd^}w8$HLED`Z(UDMR08vr^dg?Aqx{tj1bD(0uYmr+8A)aU7`*fR>nl5-Hnl#l{(;MT>{x~RiY&M+IOJD`W9(pFMe&#|Qg?VR9Eg$4lxWNL9Ft3WtiFNFwMkH-A~dM;EwMNP$Fgb69;7KVD3=$WbdYkQnhIN&Z^rLvhzl4oy2(AF9=Ds!StQYB0^k4^EmUQ{a4E=m(&K4)Ef^Et|fE|}lz=yPHt00^pE-rz*O5pqy4^xD+WOK0Lh4U$Ak<C9`~W!P0F>lJRY!P2P!rQl!d8Cn+8EA;!SY)N~hsD>=Zkte|(I7%~|JeSb;Mj)&<iJLKh7gTgbSD(o#^0G<j!?c4C)Boh)@7g>8C{a7w&H_A*1=##RpI-#q@T0H9mm)#flY1>Af(iy@lveQ1aK*F?0#b3V!hUke?}l6Edy7fMvpe%^HxdpnlW(fHzgb2`G490~o0ZCupjqWCc`UZTFQ%9IY{b=|r7B;M?XZG;__q?IRhteavYoi1uB$k|C{QybfcP!c+^>5-MpI*yOO{-X2m9=pjG2FQU4X;@f05lEbC=5JQ^^(y|K@ZcF5w^Qfqs6_e_*tRxx#N8ss&iiTXI2qvJo<&m3L1DAZdaE_j-i^XI-~6TRlOB;)+{zUKQNCaW4tk4SzVJK%EJG96)LW>d2$;4;s!Z+a+^<M|+xdwI^yc6$v2TLFl9>YKkf!*&+pUToM8Hn^BZ!4ut`fNq=m;-|->s@$$%)(7?sWQOI%ad3YIm;noVAHWNT;VoUt!!)~3HVd4C;7b3|dS!}$?{!#Q{=Om-R3#-#PCRPfU&cz^zY2zhP`t73owy6fSYu!i+WPfKHmrYCd0!CchShpI5;h?RcL<IW`Ox(%J{B%C*{Pu0ph-+HNLN{yCG-81^xUbO*f5!<N7XfEe&_Nw?NVEH8bZ-Ovwp0`XP-IFVm#V2n50o_O$TxuU2pE!PThMg%>jE(1dAK@tfC#7l?ac^Q`c|NpdB1uR<wcNd=J4n-8K&#ZAUA#j&a4r<OhE4650p93!n0)p7i(o=ZVx|v9uV@bsYl(5-M`svV>2j6>^jk1$2M7p{grzE;(n$asB^zD6`3p&HXFZ8(}E?wP2rs+NGfPpGNfE9YsaQv#ZoLyKjVIreI@<kmOXub73FRR`j-RpmnZs!zRchnhy<pN#o>-*7u@~l1m;8rG*QBp+bjSZVlt&F&1$4OgfF-d`PESW2dGh>)`CQ-RX=~cDQ;e3i8?vkyq21yCmE}$M9fMnSyNCv8+C;6=yK#6hnANqPKlL9&{BhLGM01?PTML$CuaNeXSM-ICNEaGF?}UXhmqG7TUVWjRs8!exLAf*-MX8!C@N)v9acKylIY?9=HIeF^fuMnkhKXn1%gstBRAIFs<zXV05+N!C;0Qza#{rfWuo3>@CNrIf#&7k*t)-%%V^Q^LxNANi90F#-!+)55xG3gn;=baN2wSQ^0TcQ3}Y?K(wiWv#Qz#LZ79Ar4R8Fd@|I_>bVo1!cfm?()`^Y-wT5#l8PV|F)Z$uad$!gAAUf(|=MU@Bm<@^CKDPB_U=F7=6C%O&l8lflR|by!pD}31BuGU%ej=}vQIc%H%~aALDLeTtO5cdwiu@H&<U1uqj~En~BhcmTaobqGUw0;t#6$dUHbFl|AYj~w_w}%cz(~13SF>&l;&mzTSHLlsf}B`@n<gS&Mu9L13w^mvJkhw|B%o0mQ2vaEMltReh<L`Aey(<p#wg30KIGHANkdLI4Rs)vCwt>WVaf4sxGcE$<_5*l>>O<X2LL9mnm5)6e{k5<fNq_cK8DsZG#5_!ygJ$dl+ATt8cy1xFO?!{vxY6BccdP-takWV0>xoe&!9y3cy2S18z_=d3~1a)l(Z0^_4C#o`k5845a1A)%Fx1DoDntTOOVvwH@Ed?NHX&chmgX%AV0K(s3`G#JlGEhWXC0EbvRhcf7eUKaw*a0Vy}OOx3|m!zSZM$F+rpw^l9K6Id<B65GRI8imM!veW$&S)T91h{5D>_pOdblIx=&^m%dn1KhzpKpgKuj@9x+ks!9THZj=0m1JY-w5r5&hDhtNW%M%59ID1$Ai~a3R?yNDWAz;x*J)q|+H>BG9b=&2)^M+e5kAC3~Qlh_#-SapTW8lI245T)woFv(3|GLwi(Z96(ydOmx=ijA$30-jtl8?mjzWQoIGNN)Fi(@B8A#*V7gmRbbJ2DVS8J<iHDw4oPFFoR=G(0K6OTCC_Q%><@1sKsL(zSp-+4zC9eL#VQvg5@<_RGNYu{C=fMIQAxoBa#JUzS(JAV4pDTg?9E>XbN7Tz+i`w$u(c3UbJB@Y`#RS1z&cMz|3p3PXAzY-ywuFOvz234!qTTg=|U+E=smurDTX6|6;8dZI;s{G<)?%!h{JGRRhMA=<Cld@S&mJ4cRSsQ=@KaBMZ;SYj=<MN4oTYrHd}G;7e9Fc5EBnA^0UJ;c<09o!2y)s^0m=9d}*lLJ_A&^w-O1d_pVWrA`nStatjyXEGwFn$;ogFA*2w~JsW84_C%g2>wt$&b>2PE`&8kn&H$|L|tzMTgy(b@ua;K8f%3E^P#l?XEu{jAHhZ9Hzx}0pFbOqr)m!eRoD-URNZX(co@eI_nQ4+Hxo_91C?J7XBO?77S^;9$2W%$gkyR_)Q7<@a;9kFT&)zwkK!jDiC~4CWy~4Lm1JA!O#EG6A;qbl7)j&oe3T##@p%DRykALf<&gu*5WN?{MJXKUAztbmRjJR8*u-g8iyvI`5}dNVT~9hCPgsC02r^+9Kz-`+hUCtsJ*`L1$Glx0z?-DL`46+k)**KgaKkKIPA!^N@=cEmHX`{1FjZ$NoDivY+2|7HHwAnu=`}l{F$>X#=>Azs<RwHp-wR<q@lY=NaaM<zQef|@(IlihSCa4clr4dBUVpKRqbOkm7@P@Dm=9T?#ZL$zL^DQNBb|YCkJluw8C4PyDk&zJVhHAw@vtf$$(y(c9{u7nHP9Cy^+J~&br#)bQc*@qp6m;J6QL6OyC%%IL$C+ZL3i^Yh9{NZ~B85E9zx}H+O`fFG1*;D4nI^B$1%}6m`Q>Y~FXl|680KZPCL3_t+rTH^q{z?Cw04I#>mFM0D7b1I**cUU7JE&6@b8SmZ(s?Bw}VBk28b|2Sx^e;`qbZv}{L#E_nagDo}eq7s>uF_-BFFr+y}bdQ7K$`J~!Y%zm}b6|`~-nf9aU=)BOtf~Xm{FG8wANhiEcT%b-Qoj9f6YiSSUIm=#epBLX9$^2{huCO6K(%10Z}n4DZlYv6rJ($Q<jD*1Fq*NA<e^-`8s|xA6VnR;AvY>7g)A5)@DO=1$TLVh#ecyT2u=8TFl%&wuB)b)kj|INXW6un!E;8~?*|l`KegXS@GniOOdjdQ(8f(Gs=tF^O(|OLz^Jyb&1-^!manfB#Hcj~-Eile)QuJTliEG3EwT$#oCYy*Je{B=$n7#fqqsSz87|AYIMg=(&EbDq0p<q%HR&dc`|4FcUS0Z(D@+An8~=dcED!4vgNt~4{OG3L#@HGv>^<aSJaGi)6YkH75^Y%2#OX;>N<%r4fAmypRiU%Lkug$FmsK{vU^HJey~_uLY}?yjbR{~HxYcGiY`vIs5+c%xl~$`x&qkOP%@43hE=VEMsOP|;xT@CEA1QfkdX*8h>s4<sj3yb%dK@zDYK`V`$n3}v&BZbXCbV8Gadl-Y%Ic1I)X5blA%Vm;FVYMeaxq$t&#H8L%&EqaH71gHrY+5mXO&z`OfI&Ttbv~oX7i;_IlGey=g|EoTaV)Y<VJNU!+ck%#e%1eTOc}8PX9uL`>vdFZSBWt3|M9`-cG~bBxS4^8_<C3sK=BoWeZ%xX8oHv`@7>t$*$m5Zd~toKYPz7(-x!e=IokSR1@65>xU%@f8V2jia}2z!qCa_Y?7}pU;lWE3vz)7ZDb&`fo<o^x1s*Do8e;fqWKpTH-Rc96J!l1z(^z}-p`$O%<}q4hm5}XVTmO-XQ2)5umom_%WQGyslitDGUqGIzo7JrjSYy_m;vP7RI7zMN<aFHG|BpBSVskZWm<t?tvk*{1}-&8{=_Ih3BqYY)$nb0pA2p;D_iYRMj~@Mw9W&@&{ic~tFlQzc-E95bygnTifzj@n@=fW0*gt5Pm&7yZ^{fLp0wC{^g?DpL4uymc|T^O7kdXZ5@NvI5KuL@Bc8cH0~R7jt>b$;LOKm+QyM)EoaDsT8<4?aU6f4zoi|;2d1=*}<vqOZL<pGs{(y;e-fh=o+9TcxM=wa}v%xwT$ytN-UL&8RqhSvYjv{qnUqtpHzQH8hfa1|Qt4-9vU0ghZRYyklQVO9m^R3c6M7OBKIHOz|B9$eg1R{qUH`gFo4^A)(G4?u(1cw4@e^@c^HTdTdja?T<qD%SWL$Z7JGo?+tf2y_N)e0B!G2d44g=jbfK~7sbt$5Pn6Ndjmhj(Pty=FfN6H<qezAZ$t<RbIPt<pybd<b|HnS1BVF2-yxL{&8yb7Kr<b$**#)Z`FVRxXG%xpY_+2?o@oSE|%Z#ZERN)Jj~G>Q-EBtuwX--uDM^C4#;Hcoj{0Gzv>j&wWvcfsvdmEUBBvxqlEPa0vbb0losq`Z^|B?f;_?wvS2U{qbCtA|?P_VdBpFAXku0Yq;?5U-$zqm6TG}VT^zR^!zN5bW%D^TyG3Rwt%4}nLZuRf|`D2c0rdcK|zrJW<qtQg3|>U9dC7Qj5GZKWeH4iD3j)A)p^GukLWlQ$kNjCbOZ=4hhV@?&3wU_flzP6zBof5>r5dfsIP5#wiJUR-k`mGRmF;xq&UV;Savho$8<;%W+2$Hb+49eQY0`Nlt_T~vY-6?(}wiVxlz(UVq6YBkhS@FngZP$DXNm?T?tE<#A|Yv^`JP7P-nIU!jNjY?s3v{Hc41t!z5GAu#1BUl%Y4<-uIblu>Fztn}?@IG#dd^nVN2lLW=X(y~|4w5SCZ_Ll5Rsnraet3S|jiTzc=La}L-@2#mtN<311Br!9+S4eaKNdxiyQ!LrL`v79uy-KBreEGR)q$I^y7B#ZlY^*cf>1KwIA8$+zJ;xJafk;)*&QV06cIKd<36|IIqyx#<h>A`W(xC6IEwhGJRdOxl1DD0Mu+vxj4*}SkuPln4dt2`>xxF2G_wn6$PQZ%%r4bc}27@2C=?){VPrs{6N*Dv50&+bJK<ax#zIzUZ(tf-EIHmWF>UN;N=*(+TQ_uX;Kw7>!f6rYCl3bYK_YPCZPqIv-X;*vmXqzqwVuhx2oac7T~UNH}>u~rCwV*$VfVFH3Bg1SG<2{te+GG11qFfU_hwBMdc>uM4A3yn=N@T$6pEJcjcM)Cw=tXGi3mn4R5)qzJv@x?q^%=v@=ggJV(HP!YVMtd^GJw@^6o}|mJWHBe-+hG)82Nb*7FP<Kd6<ot|qqE>NPFvb4X0Cmf?ZuKlPYz^=*8tA+ScZ{^EUr30a{Uo+w~?634eNIV?6JNKps0<lXqyd0GW>z{f`|V7c(D|a*4Y(_MVP0cmcu0!w!rV9Ypas}GS13*QVV`lSBFm?4c595elyDkarBkA#r{YRaG*xFu4x;=@to^U)m;$P05qH%F-%GHPYdhc|8JAP)nR5%Zu9FM`?V|sO^2_x7BLKi%gb=0wx-b^+rX2cZ*Mk%xsSegW>o2&#PO41=2TVM-@rOsqMN#P#7#H}@leJO;qd&Kr<}|J4u@rVBJ=Jk*}UQ0szM<ACE6`P!ywc0)HMfxHK@`u+2yMRIX1Wbq~z9H+hRp^a~bGH&3ez&rj0YCXUiTo8FHOYFZEpEqcc;0D{z>F#ar<zKn+OL1g1+b-=(QX#H;by-<6N!Ek;Tq4OEej(t=bOq9U_qsEfDN2L)vIS6BhU%D8e_$@EkZYL5{TjMj`jYjb<$d8>~rEu6~0GOv9_zT&om*;UwdeoRGNZe68oQ51h@EeF%~)K_8>6r=Vov1s>7B~BTXWLYRj_6W=VmjjN`{<KugRD4x{t9gz0SEo4g#a$U^T~WJo5wP}EQ$dQ^Y+dvfaCmFZhX=w~L<Qq!^wcU4>E(dYrYL_9U_7pnaw#j~;PN6?^kjop`q?@y0bEtGT(KHXpi~Tzl!tDy2KK=Q0((Xq1uo~aFy+dgm(siYF4nI7YB`6qc1eD(oXiSy8NihQuoogd_*W@FA|WQDEAu>}hJb`I1Sf{baFF}1V=J!RL}3SXz+sy2SZj$(nVtAm0ajLIU{*a)UstR?fcScq=nF7`LTz<5uBoo304pT+V*zTkhPTwst?J#28E-+C1FT%p#Y2BV+e*ZW7^N!2w>--#AwQ&{7qXP^L2)(mj9!!%ur)wkx%AxvuPa|8HnaFHqK{p`vO{E(xnvf=&Wq}Dz`UIfC9nNKbu(zQ2<R81%d|VuDzfKd&uB>iVhoHdxC2fl6^K??6JIJ|B_X8iM3b4vSo`rI(3j1V8Ltns!s*ozf$O#64V~Eeh5a^GQ|VQ19PH#pQX<-wF)Gx-KkW9**L}le(TK{tYl0f`H$&S>jw3pb8ht%KS?d3)9ylbwN3@1k@)@CCq(!5E=a)XR*J>0^2!IHKM`PuBILdi)ssOivuc}aN<n<6^5pvM9Aeg%tcktlP!IxkLjaU8N*VSzo9vE#6xCBwgOZAJTh-Qc7mvIs+CEaBxJ84Ja<p8EMuseqwBp3Lk6W<jt<j2DI0#=TdRu}*ZS&8FPGN3*Jr9-@+&j!;sLsqSWCS7a}mw9oNrIw~n@)J?DYS<SA0#!BTK3r~GL?=OWEZU7yH)eOk6VHNin|A~}KCj9wu~@@Qd6f=)2lIVu@aXyWP`M#i1|<HVwR<ji-s>9wXvmSSX>RtA9P=1HhB4i;Hf1r-VR_$r$)0NA3^0px%2FQQm0<R&z2|+Qz~>HAgoXdQVII0aDEu9cRV&Q+Nj^-9gCeW&f*?l0;ZnJ@Q<cz7*J)bo*)V(rp_l@tz(YbPUAgBzt3AI>&Oa`k7sBCEvQM_pi!<pQ7k<3!@eq)?;-kovXD*0$-L_-VWmUWXuXUa>1%W==G+35WVuL-s8iik`WE4)&2mzeQHT5FGn-s%JR<tkd;t~{{BFG%UkX3r^4R+JJL4J(G4$pYvq*hWCR00@)-PqIG`#$2vVWO7SJz?&Go_VLWaFUk*QeTMGz~vOt?sPAq04t}!+bniNHv}#A1JZgk{RJF(XRPnK5<EXIdt1w*f?Pf`0szfIABMSWN&|)Y#xcPB8+Fh9G`6wz@^H$zT-Dycg(5b-qW0cB6A*%2CGtd{X;KIkoD*~q>A=?X@qiR?&KU*C@mCVOh|p(QM3AAhxW5V>SKVG$;cZBoI;C2)ky5caImM=-WotidzjvZt_!wHPyZ1_b(YZq9jf&wd^9UoR-gaS{Kgy`#r$icl7mc!WjIX#sPRy0ZEleBa^73<4p~cqn(>prv&TMzv1)1#4;d_0ntSWjEBs8YJ*ER(ut5&G*=x#{PTol{<J2h-rSB@=z`Vgb{&@JcUn>n6ypKB0BWkWaNs5B>Uq1~;7bO@P0wT5-usJ(HcR1Z$rFBS?6rz!kR>bE`k;OBmD6KK8z;!_YxFaPYU7~bJ{EN#Hs1J4=>2jmI>q_qp64XLW1lbca$55RCcwOX%KAkJ$`qZc4Bz7)J-sEI2E8Xdx`dsHG5)@tI2NZuoTBY4co+M3(Gwg6mImnoufZ!na3y(oNdJ?^5Z*gKyfC?!>^W&%U595j1W3m198l3W})ejnH1NAo|=B`0zACs_loziZ<ano_NE*xj0Ls$7y@5>DXe3{QH=?U0aJlSTxIezsHB*jp<-W(T9)B_m{o6y!GaM7K#>Bf}nH#&w{k4z2u-ttnPC_Kq0uXn@MYk21Qseo{3l09!;2rgt(1)6zTX+1k)h(JE0*!DjGLT_EU2^w}oD;;sgJW$^ttp%EC@WH3?>+b9GI)}D+Bf>PqTRKz0UX46TA#R)b#pgg3xU^qbeGvSpa+#qbk7eAcm&ShyX*0k~-HSUxBBmkPas}WKlu%>aG<{4-?y$c~xhMN@CzS~&%9kU*RyLzFoYyx!x$V5?_J}M`r1+rc51EGtE*pPtqKUeRTyDZ5)F_Q}>P{(p5Kh?_rZ`NRvv`3e<(h8H(iKC<xHB3tPhMU-P;(ZY$b%#g;pSW=xDSMvnYC5kfijvp{HdWR+CtR=?z*JFDerS0xNK^J$+*{qf4P<Gtb{yjb+jl||rSVV1AvUM6LHoLPTx>6s>!q7vG$Y)9%{4NSCT}{Ii7KQLEP()uQXB~kpe5;POTv|a9RN5di2#TIk^miUpR{h!zDz@3mA*t7CEwu5oPJa9R^%Na@(al&23La8%hVN%+x80Kpl})Q!_ez6d{;6ZBp-*WXj$EmDX$#n7f$9Ey@)zf4Pp1siFKbf^TMrDIWtp|f8ib<*f2vIN7EBVJvG!#!1!aL6DVyXZp(m5TRlSKq9Z7mXgJ7gV<TiF?aRq=lZ=}$E!zvc)H;0DLyI`H6r6ieMJdQVEv`sZ?%fN6yzi(WEwad8sZ^DQd8Mu`61$WT!^D(C--eX5$p?cd^5cl^sA<@e1%noLkDGkwt=%xXzNYPi=igWHk_@kts(AhW3;sC3fH>7O>0$i%_wg#e{)C3_(KuzahV5q>iy`!Za#vU5WHkipSU41$;MDvx4yEGGHWL!%4igf%{TFpW2}M7di7bMThd}uFL!gJ%L5H)M*lZ|X3u2F24fQ61hzP=rA-Fi09oV0D<b#<yM8p8`5q{!c9H_0X+)J^Qqrjc6D~zbiD}*$@;*NLP#ll-KOe5U#UYRF4G!73h|0IPEdT<^5ORz|JyAp<%RVb*91`&ePtWr_UCZ1(RHkoiQL4=G%*0M`9h^yHTw5$t0Q<@BNDN4Pygb?2Gg}?@&Kj#VmCP73QFAVOGR+gt19un^>5rIRc!LC;VWbsfqpk*Z=g)*5SH)1WGzdQu7MHnHmIzYrANH$Q=r;b28!v`|EY~@JIRFgr{hDBKZ7=e^-ue=&ho70T}LxY6fP^*WwsAFnkp9h1|2w;$5I#UEiirS<D!yr>);1IJ!W=dp4<icba12`~}@C>OLMyQwl7*9<$u%1qGEPRmo%XkDCw60Fld8n3q06G*wfMm}>heSLO=h^m!=vNw7Y7xIcWpKCT$KAPrAa*)nSi*%eg=0kcgT!-Siv`ciD<FCmbRlqA(3&&uhB@*N81K4i#7brJSpfZ;b;~gZ!hk=}@d#SMADP+@2r^hkxiE^>AO0|1zPh#MkTbt<KR=Nkc^h7^DsoDj!eV4z_CZ-UQ~uaR7P;?{=Ar2LS~Tnz*56|xdySu=^%N4HrKdJ4*+iz=q)7y=6fKKBxb08m?EG{6^ciMpWz^v2Q)uDTT5jVH{3t;=B`cv$fW|*4+Hv8Uy9Mc!*5{gVJ}XVSuk?;&=eBK^>X*bSaeD+gwPAc@_{~jy@cS;zbBYX!DaSGDhh<7sW_3n2GH)nd(JOe12NX4H+(>E!@=1qlC||O9LUWga2m#O-L3&MJD<w*X1StGKJN=`+)8hAbrE2^7j8(bHILe?}Xsghrnqi__<{9Pw9?5JO{)s&SLe^Ac1cQ+&II6tb<vFV8RPKLz#0Hzkz%xXtPU$}zjD#N}pqt9vgBD-1RjHRxuMc#Khjfg_eVNck9Kwq10sMCA{|mbgSHv7^aRUWYa`KtftLmwbq8!pgE5Ub2@wQE{df-fU@Op{oN%?;S25cNQ>BEtS;%CJC!e^s6%7UZ{<uj4uS)WxqAVC-s%s~7O;{gRE)OM_{kB81V4VB@{1Po*aw5UiUM1Vps0G{nHVy_J;oXB25wdKE1RV5Rzo>pq|3-B#(-)<jKFTVT>>n|v$j6mYd^=>qXIYm_uq@}*9GZZv8pC~Ij(4&hn`lLvpG}v?xxDo%pCR?ulKwgR{-(P+okFjrO4jd!y>OehTM})#1rP6OdA(ACCm<FN)CbZcPMnU}E!7V(>a6gD132(F_)c3|zuP}!t3mV*GJtx>P&j9x+Q)?#r!zEq@V2&B*f2&5~!Ghh$#vEk^VdB+g2MV#5K*IKdwW1RRYR%5RWW%~C-req&m5<~CS+{=xue1lDZ^_3T=P?2F{oaQD2h@VFenST-MUNURTIY=#$lQi%VL#%F!F}1=dzBMr{aYcoL!lC|I^N_Eie-tKcp5H}fq$mC%=$?DZq`a-NY+&f;;|xkX4rP84u^zutokaB4P8&F(<yFRT!HE1PfgOWF?lu7$ryrP&J#zllO*XDtApFe%5baLVCB>v`HGawX-trC`TTp)@Zov3LJtSG58m}Kq_=uCN`gm7ke)?CTTIwti}KzF`+_D<m!puy859@kA=M+z5bDbnbV=G2QJT$*t-nHf2)_TbD)h->|C54_Awi)nQJ86eK!ZVPq>?lqDr#jP9TfBc+lcgYLYWZ;mJ^7QBA+!07`1XW(~_I3%5w_~gJ?L$3_gU;ve>2u`0n<Mp{-Q_?Ah3^s4zmTaN~!;sIv~+?79uJxW@Vbu?uOtXpS|&q3X4+(=gZvByshr1TSdn_;dIri1YX1UPR#6Oc58B6S1ljM9foXc!+b~?z)csb3XDPU|9btZ>9g)E<pb`hgB1(O~7l_-q%rzVM0NpWn{c*@C17GHP&n#<%_Z1fQrYZt0A5tpI1Y8(8K%~dis;1ha_P&JmXSM0?{+k2GW&wt4~qC8QkDEIO=TQmJUtd&Rs&j4Xuzm?9RaYAG~q!Of<N`-*21^ZV8f>c7)0*_P0l{UV=^Qv6sX3PF&O13pIa*7w!uT+&%;aSo>B|jg!4v^iaA*D8U~=+n4d*rP*9acz++H#`}_j-JfcinbsO&eQ7Nb>vPstPF2>5%gvF&gIkhscQX0BrASA1K%gy*a1YJa*PJU>441AtQ%IjnZ_7_K*44WqTRo!*yV%!WZ+JY8CmH+TRg^fM9SJ?gtQJA@I_464l#2xkVQ>*R2~AW3pK1649Yq!8LK#X9ozBUQP`zSX;do5P;wU`j*x_Dv+ka2%Hm0x#LL)1<M4KuFmV_DvzLWsYx@o$Uy3PHaDQHd~)xFlkF5Y;~rC6-8iTvWhg`WFq2u|b5pX`i3I`fg8P+jWW4HlCD{WIdv&xDT&2G*I>BM~f>_rGTj+})wBtVArnPMzPeSSi$;>Rej~1?o||n=(W7FHR~6Ecfz5ccmaPlEDH8NH@?F_3yiFmH@okRf-hGzBsZIEZ1`HxAYPY>=?m&5JYN(P+Hl+(00RnNpKLFMJbjq<}V!gY3a8B&?o&!^5uo}&Z`}|V2{b7-qrnd3)<KY@<6bKCGp9JIzbfpcR4-4e|P^qsx6E;pChO?73sAEm^%WcFL+e}gd<GYo2gwHab!vCcBv%CSX^T6&%*5Z0^$Q8`YbV_jf5C=$8jKjysVEJnFV@C5NEqQ2Yny1Vmm+`-j{>G*v#%9UoA$7m!M24lA~Oh*U>Nq)g-y$=TY?0oi^l*apt_WgVbt>Aftio<j0#}soy=E68d7I?{nWR2J^eL7CQHWN$@_6d&>a=1WO3t%K%rhGldOWwaR4)sQ)~XxYL|h?l=xHd9c>@AnkW-E{V}IWnM#$*0QN!_@~4}24m02a^_(;C)@aS=vH)NrXniM${a6DMJ6D&=<7=J%@5-8q)lsAyAspf*C5E$Ho>I(Q@bS(6*YcEs)P9mGVttOkSH(%_*0o5shxQ0j345(era_FJing>709AlWnMa=tF?2BVQ=gdgkdJz*K~2gQ$AkS)yJ~3uVITQN|NU)yNuREm)H{Mp+x#Ljj8`|iMjNCQwwSxHNB~Je|xSr;>giczF3}xf>E-+nl3Li^cm%}n)2GRN@AO_waVRQi*T1IaJ{j%#*qWOl4H-i?JFNChSq^emX@jeHgPM*z0k&(WmdfRQ**Ie!`NW=)P8R~hIW_!_^pq^+r`5opTDYhD`N*`8$@0o+p1<h{m@f$5L{;jn@XCsaf4gr<zc~^vhHXtc_Ba58n<P~kM=ozZ|C-Wvu5+lF!wkmG)yT?9N0C=%>;W*ilpP9Su7_|h#5QU+*>+!zTM9TOY{pkWU<OLr6?whpR*UDV?nRZ+9>}#$NnZA=vR|UXkneWiDp+%5;tt9B$>v^{@$iY=G0$Q(eE)LX1J02n)RNcu@Z^Pfcam2#lahoZ|v7ZXIM3Snbv4gpjGKI2EtZf>PdR&**JJUBL=uq+#Tm>&UMP8PySu(U`b0@TnA|#^!GgOV7#p<*}_eYi%tA2uHplU#CrI`54Ez75zNlV9QQ^keF^hfGJ<^2Db8$cPH*!?5clu>@+kjG*|{oPFH2L$vdG*O!E_eLzcvo<mvrXpMTdxP!=pRP*~cR#Q=2<C;JzL|0@T`tZNnuqbFSq{UGsBHjJ_;TbwMKibP1isXjKjOWK=s87_Urmf1*H67JsnyX%a&b%#-!RDhYg*jb{yp%65}jBz|5AN+=hlNiQ@Iv*oeBPB=P{&cG)ELI~7`7Y~}_f*{@Hm(poK$iNZY_NOw6j6a=F#6tRveTWw?J;Arq?W(-va>uN;(KHk8eFPdN3l>mz5_q6PhFbo;K6Bix;daF`$CMv=0s%{zyHx=fpCL=ccqR&w^VI&-kOa`rkkImRbJ2}31DDBvA<PP?+J`dDp@~GbuK0gWQP9Le6lI&?2?EL}!RRR5U0t+P#|diO0VT^lD{4~66j}sMK`ZqJ)(}?Rb!hdWEawu^EyFa}P#$4ybMzhfB)_D;Y)Qg3frI%UKeAIqKx&@=<u<+<SMXjt$bAC+7$h1s$&X+@nBR~!Xb60|1)s!Me2>Gj>+S$J(oK=<v3=?khE&Lx2Zv9mSBNU`($oNcEtE7P_7Coml(QG&&%j~2VLViO(YAt?2r?9QPy_M!`U}B^8hm$v*)!rVELB$Td2;cYf^Z|<O24errSB6CFFOC2P+y4cp3OuV3&g+qjYGv>ujjcJ9#PddtVJ}At0u|oSkuC*!o375I_LT-nqZfAoDQo?DlLR13aU?duY_?seo#X64)b)hHWQ~!hKAU^?jT?*asVQ+H7PrNrx{DTmkM5LOy9Mb^{RQ*Qjp77Fz7b5l+UbwlBwo?<za8F!56q3ql9cApPqj6_ka`q*9*P4VSiQ?nbmvpEZX>iqst?h3FpvP;tA$8Z641sV@OiK-P`V&o+>rMDvLcQK1c95LOqlUgKVD;k;-OOGA*;C-T7m3w_At2Y({B&mNl!0cwMaF=@71NIjRPim2ge02M0lT(Pb^8uKj<putSuKTapq;;pn~=>MHr<pYMN~oEXV!1Yogi0}En}zgamb^E-rq(+Pgg^bzi)tM1gjo{t8)>+Z!2qjcZI1E(cR3?GEz(sK99MQ2fZkZ#2JmYcAF0VGm>;>b8!sw@DO0uNoP^+=Wx94>1GZhEK92pEfJO{p7$M+7Vu`{(WjJ!^YQ!T3DD?I*t1n(g$`aPGvfP<cPg0C=&34mMO|CU*EBeob8p$|?b@C!J*;&oJqQ+<);0YiZ7p5kh#g0`Y>f4th#w?m9nY`)Fj<h0MK4V(oFTWJetJR$i+wn+&+@A7m7<V<ZRCfO_+Yx57Gm*=H1yKEdJvq)Py2G+$o;UI1JG6BqT3wSB`I!4LqJ{=kL1p|epD=5LVDMk!pVAA@WFrN4*~QON}jGYljjT6^tcA3!OxF2)XBgTumTwoE<?lZartfjn@j2%aCCH3UJnj8f+wrhySid{*%T?KJ}3P=phot|A^`lpzp@#>Q0=Dv%XIkP<yuBS9%X(GbeuKpYV$x)*OM3vQ4>0^P4gCM+Q?VryFip(+X=A;nn^2H8dtY(|F(C#BbZHWA{9315B62)>pv0ej(95f@_}&KWkL%0n;+KYXv??yh{xLa5`AG{b!OL*=-A=AMCSL}2^CsAO0symt|(h)H~56`c&R-+>(asYYQOv3vfKlG|iR%K{gIkTAI~)6l@6!-Op+;#mkb5sS-XpFeJeU~piZn{%RY=9nPeXev-LZZ{35511>P?L~tpHZbDPd|a3v7#>Cln);pa36#0wgUEv|F%k^|5GPKI=krl!J4CQw-a_z-H$sq?WEeZv%T<=J1ObEFs1h70Zvr6#gycw)29sP;Yf`vql8dx)W=yIi>6ef!4Y`x+Ut~ki0Nig}>_Y()>Pf4%lQ&R2XXKt?G-ADWX$zlT^|N%G*+B3>?E$Q+-3-n#k|o_zvDyhG010Ql1hNxuFq4V7ZSETN_mRf#bo-~*TuA-UM8Q~3^K}%>FbCLY|G}}^wfddmX7;f6zpfdo^`FYh#;z!tv~X}N;f(>dTsVm{2xguO?9>9CP{!`O?kN}g${wcv)>6&i4h0;6zBo{=|FNglWI6<LDR59A+QV8)ZvyyiD6Se0RWWnP8GZHD&4USDQxsATu&04GBF>=pS8U*A#~0egQ26e-t(%$*2ZZDs!)^CsNnppyEekMcE5p5|zDa_ku^NV9b;_fTAP(R`23Z0=?-p$Tv2Y937GVBf#u6o+dc}L5qq!ud(SkGlM^@$K`XWzG7{sQf`QU(0W!+VYmgBxBhG;9?P@`kbT*6+7GxXNk$m2H2`hHsn+Zqz1{U0w1B6ISW0zR|udpkcDx~K5FMLa)8E7F1iPyerF2~4DU%wb#KTUM`)v6HqUzbRE6rPJWxPR^ay5-f<Aoo7#JIX3)sR^=T%bKQ-6A?_Rzrm%kUE>+$d0gy#{^ag5H(t}aR7p8QmZYfxyoga*C<J7k<p(tIQflP`G$*@6QH3Fig92=YKWJHO{$?Cz53?<cFdC&Dp2`E!DVR129Ota8X%T9TfSV%rMG9h@CUZGB0m;j3?P}d;u(Jkq1wY(y;*K5GrB0k@*2;%?cVJHxLWX1_jJ=yJ09&+GN@JXIm!*L{CLjlf}C(^T=V~}95AjQxUCb-#^#<9s$<uRbAL4?SbAZu(&HEX%OIdBQu#f@;T@@5fXC6~=-;eeQkTNQx<6F0eafr2o(bkq4(?Z{h16T}s%Hiu@h9Vh}%-qfpxBeyeONCDVbp_8#dT}j!E{%24ehfFXAPcT3rX*2dvr&Y1{DnD0Ip=U0{*yoG51%lNpnde9W#`T7!$y#E4W)YwLCl=0$c7P=TR8}@Vc3-z*R?b+~eJ-JO43yU;52z=}B96{bR9U@y4rLixtcH7emi+Ne+TMmKJRGY3*aY96Se_b6;eg!&@CGpK5zXMY2{>X-sqtM@{kaX3Tiv-+!vCIFNU1>L>kcA12%YZ+K6GLe!*=3WI4ps0P@dY#UG^B)p`t$(X)@l^Yr@e5<t+`XFw)-2z&ri(V>6t`0)euZ(CX8ln;;Lch?#rl4~q(Oc+|QBHXysr^~sUr1y2>nE65~8Y!`=wu^QxN|N1A0t#~V>1NAj5YbP_=3#1AG1@35(=9e}@OhT@I&Y`-{6*K3GD~o}YjWiemtnqxLX`Wy7S)o3sAISt9^yb*(@^yW{g`6-$OauG93$!n@&rJ7YI%KL7!BsBsEsKjLNSc^`)JE!D=O}_o`;qn27z_T|>F^Ss+{`hUASg3S8#xJp>k*E@(>}MLsivy*rzMV(OL0)9QW~cCy47WYYbBR+qp(P-fmKnr>|ixA5=(j1znP_4J&?2lK}RfQRL=UR3V(V<-O-;n1i{{v{lPLK%}Dv-RYjF%fv`!05Z-WLCIP~fZ<UzEP8u_iS;IkX>Px~zOhw|UG#Ok8K;+x9X@doIG7|@j1G!}zf?!0nxS$5Mbvz81m~08QGekS)i@*w}s*TCgGfgu&W|jl1FoNn#8b-DQ1@Vp|wETt6f#Y2xGen7e;~-$*dNyHW1GDp+3$yPhyH!uP4Tt-pDan%cZAl7&i5Aco0|V2ouJE8H7Ixl5{*PPW6sl1JQ}4)y^=v8C-#bF>rzl$r9r|7XzBu83cVSo)T%f~rk^%yG#EfB7HEK+jdsP5XWz^X+4W&t4M#3ROTc12p;AR$Q1>3hUipKA%y#~jVhIk_rBN{F%?U>npspT4A<|hp$O}$o)g7KOIh=K*yD-T3AOu|)g&2jYAy>?~+`}YMjN)>4qC)as7EbK=ALwX!xG%e%<LbzgeWO#-X|CBpyv=8(JaU^+|L+<g>g!34?EhU^~NSkZmM~{Q8$A28`gvV%HE?0S9=n><UiA<>3`PE7>UPv&DN!*|9p*6a6e_;!b)6<6^?8^lz!Fr3)azTG8m(it0KE!z{O{Iu(Y@<H0mp1#Co@b-q?1BOy>)p~#{8*0{^Kwz54U~U|4yC{}c=33O1h5gdPDl=0yo7}X5Cn1IC=46N2{``K5}C-f#TOB?y~geY-4hqWvu=!g%XOgBK=u?G&98okBZM7`M~xmq^-!+BlB4x5h}#Z5xZ2+01qcDgT;?_lu1M$;%V%*~E+L7WM;YsIke*`RD(Lh?OTw{x7Y4IN#m0B$q-ruAqO5TrI0vRuFO~?K@w(6HDvE;poziKn^*~yB>IdTr5jeK#q4v13UUTRejdi<XvM7{QtRiB8L6c<Af~pT=+iHnxp~l8fSq8##HTX35>jW?1&!m`8cf;&F271gt#7pv#q#j<?xD>j=RWR-CW-3+RW4;e$)QP_-FLEY4ft4W&xhOHT_ucJuHu15dceYWUw!XPlad;fdzMydno<3{~R*!1U;LAW~oIYrk+R^!f25}B@MZpYVi5%**_+Egxf66*a1dr+uw3(_>HUB{(_X;FVcD5WAjDZK7Cjd7lMMMBb07C%7FdYDf%A`45u(X3E$kz!HZxCB`Ob*xpBE$<}5(dkP<m0(7>-z{+;~{C3H8><eMQ{>%2tP5yp_d0g8ay{^Fi8hOg)G$$h{qP@E%8v_YhfYpFsBV)04$w6VG@HA!e1CAMCfAba9~(z21P;vodW^QksvI>Jk}n_c@Gy0Asb5&RtCTkd>lVvu7jMB9CdRNd?y5s*wV-39(Eieh)`k+ADveG?SkjzR8x!#S4_{a(=p}{>XM?U<3zYvBAlUa0bKY7zzRT)46+Eyh*kI{uezPk#d8SdALs~^!{xIWrwJpxe%OXZ`d3cyA|JXjf5~%d;tQlF(0P;31j=a1H<dCpCQ~sOWP$Chu{Fjs2BD0AK*Jb>tZLE$iCS?A3kpO*9wZ|z_VGtXOdXc3{q~SN=-TwUX79uxrVtS$BXlgxJI8bkv;``nieWdWtfK(`E+C3I`oi?bd_!7*IJCqX;(;W5uk_NDmHQ+yq2YP^NiB>qjT$Z?zvt#i!KWw;hBU8TYcIg0PY1S><gO^V%`RQ`*;}%$g2958AiB@ZxSt>}Ms5}El#;xlsov(iJzxu`O&<cU-!3_hIF$)yHEH;lwVU=%>Lms6Hp|3neqYf=Zd2dScpMqeq-VXv7OaZ)anOSh{&ZHZ#!6Ac9#DkRu`I;pB&{FcoF$q(;Q9t!_fVb0hJC`9`Nul%hqE#g*)Ws-hL%SW;RRUaUpvyA)ZRq$b-&KuDSgMsLmzu=Xb%5?I5Jn=;$ch<F9WQg1BLLf)_=v-#4{T_nQbaWj`$td%wNV&3X+@zJ=K5%*-v=Y30A0p4wf@{C*wkJDUkhOY8I|#fqs6*G%z$&b+H*u<cAUjv;FG|!g18y9J{qjJ?b&5@kY7HGEK`0ZeD;5h_N8n`HIvq97vcsA=gnm7x=*t6+jf2q2o%F6~aK>NfdgdImF%tHf~EpO!)=FbZV21I3>o%zvpAUX3y`9iU#~LN*$NtKzsvsF8f-f$+wfqO-Loqf%@h7Q4b%oE;|`45;AG)rZI7km3`2JUJz)>BN>zPFh|jqlj8tP<NyR-k#*$vQPQxmq^RYf5;P8yy{B%aYhMB0RnkYR|G&n$aZ$M{JNg3I_eG7+vV#vKMjAoW#&dL%I?%zX2(Gxo5hOUM+tM^oCp=#8Rz}SrXWh}g_q!n)hMo*62XAc%F8MNmE)Bs5_J4v+sB%>h7F_d2bA-aMyi2=T3W2V)m@r$v31EWbjYbq*>R-hWGl7WL=ulP}V2H|qv3cnOV~A6gbjv0f5gG-Wq2VbzWsYA%^3f-FsnE(R4e5kbJ$sTk_fQK>q+~XvLR-IDDNqQSF2j1!mY*E)J%(&d!oSNuF3uT)#`&l08*bnDG2D+p1nPU^nVuO@AkYrS!Nf3w4ZN^x1=)%Q&-)ZnKQlhXo~fO#R^u47px@WK#9T2*>mceuSeK2{$I!EB$<hMU+gM6tGg-iy=OLi8^=b{Lfn%0Lsh?{#Hix8)K8>*XX+dA+NUHWXBQ)HTR9KhxOtG1!8L|W-WKU2PBZL~??HPm2#822wdI7<&;K4Ul@aEq8dB6e27+LfImy|WyZyLYZl`;sV=;m@XAK=G}4Om{7NQ|+q{DK%J5si1Y1C%fT#?nG4Ae9>dVsntAz&a8I@CQRxP4*~M{A4IHl`kU_*_+6yVmzl5fJg#qH~=*OHvpoPa}L5`FW9%d_Ijp&mJUekanK5R&NWA(q74V*G|L74{~DXYCgy{DP_$t@SixKovWgchJ{YJ%^7yyzUN3cB38<hxQk{IC4k$0lZt-yzVUE=q95?@s^KUNRw>aMnXSt5u;|ne-b4^>9-tULO1Sk!z%OBX49SUGeUd5U}-*3^D;2HIjhYH;7@|{$h>zv1zm<Byk$Wz2%{(T>8IM5ddIGZ{5HmN>tE;^+K{3rM_YeM83i$rcZ2mV@C&2W6rl_LH%kQxGY4YoNitwL&QH!s{MnFxXIsG&BSENejs0bwZ2A%hSh#7TP6&}hm;(lA3LGE$ftg<%d)>GIRv6I8EPtcV60s<+6znoe%T7IYoDKo7bLn`j5`Mgu!y_#e+K7E^2GU1l1xTt*@GN&Q8S7#_6nyDM(Z#p!o!vQ&ifvDj3D*mQzVW$4-`P0kL`RS9dsd5}6CsE|gJm!eI3*)|Ao@y?Fq6BD&!3y1Bg{xosliuxU>-Lb+|J-kO1GL2nQK@3nZBs*i66oOP7wh}J_0?(q%>sVnY2@!S4atc<|teRLtE{PC+qX7XFB3{UfJ#e%J^aHci;HQMN$7hm}q#OpA=@uU|f4(JT0NYALQW8^%AKecI>Ty)E3turLg5)TDG3BV=oOACcbd#-XAXqq)YH}^s_+d27B0Lwvq$a~5dYCP)W|z{sBq#Es|F&fUGXX-w;L_tFNSxG4B4YFKvzZQ(h`!s{ih95o%OHsyI{jh;1!-By!xN?~ewL}C8pK65-2^U(W27YQPlMM{?~lXfQ@jO|!6LMO|IxI*&@jo3reArH2_6t4=F`QEN!+ktrbnVt5@yszN(LWo8<1N;-ID=kxG;J4BAZ-p>RJ`~nsch$>yH75BEzybJ%0LpAYttdOoyq!r@;zqQ{aqO2Se^Cr;U9oW=agr18l%-huqHk&GAMprPz`21&PdOKnA5j5V8~gf)KF~uNg*yS|GSVn0zlQM|yBfl8uUen_0}a#D<c&Qdq&Sgl4*Ugb$x}XxgKtXG~$JYAViTdm1Ar^B{r>e^2FEawB{+MXgMV3cOxiB^|`a8^k_NmEKhyEhtftuJe`e_w#B1JUvVM_vd1{9z@DUc_p_Y^d-c)0P4`t2k&SsbAlXLL@Mn0L=RcNE$X<yG$*&Nr^Lo7Ua?|<7fjGtovhk>I6S6d`1d9jPH&<1vYhW1!=d>Nb~%W{C}`Q(;Ud7TxP`^l?>aMt*}w>hX$d4}4sXZ9$eSu%O0H<BOs5dG_m6!hEo@f|lyktMGiI5X9~%ebIB3skL##rnv$w*fen8`R`1&y9U|!k+%hle-lj-y1sgbF10y)hB){D^i5qI;z1<X=E{P6E4v4%i3MaT>d;0HblWR4gi8w`8tG_@S}fmGt{7Nf5Lmdqysz$PJ0BwhY02Cg5t<SXoq)N%WP4qn9w$p0#jycRQ^AyQ6K7_SRtD||WQtU8<|8m~;_u0i-LFy6sOf1apf)1yHl9$-)oLGup?p)^H@mnIJ{h|g}^yg?_*5c@JOR!P{PF0ix+)DYcIgDJph8i6C%c%4Swgc-=Wp;_n8Bx>)EjI)b4wZ%o0il~29lRs`WeNIb|dw!m!V`2WwdVL_G@rChLL199#L3GC-yP1{%V7!x)n++gXU0Vmt<s#~SB|Oy}=-NCy<sE2t<<9XV<B@XXd2=`BUc=4QB?YWDC%8pYxc`FF?<^b=@d{ziPnbmk0}utgDRJ<N`4%oe#o0xz5Q4fCT>E+gptYxGSN4LdJWqBua;8%Cx=6tax)@dXKzsswz)n-u>)V)^J!sI*!qV;ob+8eYI#KdH<~RV5H$g3Fhu?d6VU}pQfoJ-WPvn9*5C6-3ncer{+2&S+sN4(}BhTmCIrxTOHG)=U<W!&gvx{e;HZ!j3`qQ7fKb;xAPqL;A7&aAK92ZT65eIb40s7D6B|89Xh}#$dSg>I255Qs%D*`>yxSOqP3mfb)nRGV6BJ&&zX)!zJc>ywIFRkp}T-uUbPKF;y|3CT<C2|5n0yzQ+NQe_EoFgWs84FC6*+}EmZka5%F<irzEl*W7I2&k)%G$#!x>ePqqoq8=;Kr})ZDJNN5OYk6pfJ&~Fs*{YU@#cJ;FyUg=gq~-o^MEG6`t9^j8!~-<&8`D|EpYIk8+(QC`5YWM&g@?oU(^u83tk)3C9E7cm89dGLz02VV>+qj+CTCq2nb~^tY-`4DzR*F;6*ja*mMj36(L7Cp;7iM6wMWL?lQgA_X8_38dGj=<5y+BFJrE!EFWy*Gdi?Ad#02EFA)eXW#^2ut8DjyfC4ZrZl5VAHzFnBy+|sna-smGkNd%1Ukpz^G)8XyvKQ%WCA;o12KtDo(XX(i7ZwCnCJ@6+6ODdSaOUid@b#jSi17Dwf~L>6EGRF>$DJ%2<7Pp#jF4y3N+m5f2Gn^h@WBFoA>Fx4_!V)SRmqfD*eTCLQnug!~xh=V5sp@{0KlC8XN;e(_c!d;wV{{th^2oO{14rnl_4aRtSg(4Q~9el2VwaR+?1GdL^C?h{ysDCUj0Zr?ej-x{{m@AUsqF!-Z(NWPo5mWPx{V<e$~!?wy=-&RO2e>0rF$ld5$ZqUjf|NBByx^(m->v=WZdSNRVR4ibj?II1%Ge;av1vbyW+6$_taYvX{0hGAmI1(D+48_Wg@u@WN5I@AWX!BoJ2hyz3ehsYrjq(USVkbnUUK%{CdmeAlpKvp;(Q*3brB!XWn-NBS<<bVeM-f*QTdI=~%Bs`{9a%n~?ZFq24z=0#ee`3k+#q}wilu9c}5kSB<l9)zNoeU2XASB>-T4V}4-vtwnobx{boTfc=0@1m=-Webm7&?;BUig0NRDrL0<;fYJz4A>=A*HxR*SNSDWf!?;p)s?D+gdvnlxE|*rhTaC-#AsCN~RI>xYb4*7YmNmSQ{5K6PMX9%ExRWQ(+#Lo_WUtQ$79EdHr^mN>ax6QM6BG%&#wA#Ys21VtQWyi?XO(dbG%r93!31d{hjR_3>`>nP(%`vi1^@!oKS4!zB?H(Wfm?XBzZwf(|!n&;@F4^YHTen|raE8oIQ+ahQn{cf3p{LX^7M5zV<l8cu^lRoqH5w#KgFFv-S8S0sMu^FygPmL0KbJ)w`HliJHTf9N(1_uNN!t&>F4n9zh>F<^#gT>NW0S-7M!x^Yr_y)ze{e;3p0{nCuHIct&Ubn$rNdLeG>jjEjAnb4at{NfZz1t~5(N-o^uV!1@ZK#mb-=?KJxT<Q0uuC|91m4Zs#PUw?5Xe)Ky+H*AR3&keA&L~zKVSQL!?#zF8bt>4I(nkpM^q$Uyod+yfbGBs1(xAJXT|+m1CZ7y5HqGGPuG0AKjqe<;5hN8RUd>8Ud^~T54y)&`&3sf;rWoVEjAKc1#(56o<foy&HiEJ!QV7GmXMK{->lQ3#v@m;?#9<4Nq|tT8;ba)bbKMyke!X9=Jfq|XMu8c{F^lnwe8FhJhH#+SNMMAHD`)xguPesOvN+|sU@~mVE|*=dJC$o7pDxhG=`yLRs&a=;y-kA}OOjzV_b&EUDZY+Nj$<6RBrYKX6DM?r%6L$h<_M6q=Z&pBD@E$M&Pzv8emiuRYJ_iLV5MSluRZ*HI=7OwnsZVC`=7gh6umhtKf0&=KF_^$8w<JVb^2bn7qe&27h2vx#}#Ms`?S(WHZ~U<PpCcVGnsc!QyCvFn`GG2wcp5DtnBE|ntC^h2nrhqi~<C7%L+0_@uwQ6c05=d9~=&ilZNJt<J2FyY|m_T>|FxV7%Poa--pdD!$!se9c);CdJncU5Xns=g%}5biKxLuF>-mKZ&@QTBXk{6;mP33@&lOco)H!7&a&5C`4uA=nS=S`65iTM5wbjsiv!15QDMuyC9m_NU(d5G(7GHJ8yOf9RmO6L`IBYUnCiN+Cr>cfbjq7?YCOx>b)muO5y`Mw9wlTfG@ZexlBtz7&Iliz{45SfDZ{qhSTU$fVN9Hgg^gxPR{k|<za|&VMf4NNgauljrB!v(ul|#Jros``9Klhe{8++fkPgy^<U4GxHsUvBRH`sbL?osGMa`Iu$lt{iekrg~pGrRgga2cO3VdVIIp-zoiRD|@nYdw-SDlRwGd5i(bNHLol8tZTcJ9vjD1J8k*I1aNcwRC#!i%%!DClK!rD&a%kBn2XOBMZnbAA*jbkT!jb#J<^v{gClv-6)yGf!4>jH8VtE}3fE8^7h;c+St$dm10Ez>4&dGU1Y^jhUjoiAlue#jS>oemr|6=Pa>5qh$X@Yd>1tQbeOv<8*;a(nT{q;1@-QrRXYkiffx<;)2fBnJg2zI-z#cbw7?RBbhQX8q~R}x<MB*<Y|+m<+fLPd9twq*Z%JGEax0K8K#>nQZz~#)j4%*h;4F%^&~FATv_^!QxXwdx@_T`Sa~R_ZKcu81DbOSjk55n;WacgJdIU2Sp{MhnBB9=yJ){~ma8laZZ?~Z<&>qNQE6PIc@~t$QJMzmpM?m4zPWzi@<m1EYEEdzck?6TVHps^UY1diS2@lV8*<hFBLp@$q*X5AnuZ=8KpBvnuIqYcmU;6%O!8<6wBAEQV`fmpCES6`qmbe5nDS%enuktKCh2|x<pgRufv){TO8Ap3^Iz9>T^Hq@^}EyLk$@E7#4^fRl;pB-IcsJ<F?WixaJf@{d7dVd&MptTJY7{)C4tt3dTmiI+dK*7Fb;%Gd;(<?Sk;P3DCpL-sGMya+e|JnYZ(P8h*cF;xmCG@a*I+`6zWkZ=j5lNP*u~wRGj2xUTK&s61V0<{qSJA2@hJ!^MDH4S7{zm6Q?FHYq;C?D5s+Q@W3ZLpwZIIz~k{YS+?Og3pyyvJfO_=!&)DXv^mPU6y(5-Z#W#v?R06p3DA^U9`*9`vtrmX72i!My1utfslI2w$r+`TX#7Y2r;N?tdlKHrwPPvLkls6pv1{1X-rI5nU6a8^nKF-*6~eG!K>qPojOQFSY5MOXY9WvOaj;!;mi%7YS?SaI9F5Y8{`I9TqxrA(OU*^C);viwOEeOOpWV~RNfKI7v-K?+J$(H1?^0AuSQY?}iVUBpUKf<3s6>@(rO76M0>eN6EFzLlWg@XaPm?6q9<;-YRZEZrrDzs~DW{Ag3=9BBAOHXW5C{N`@DOdCq{RG|j7gKjmozzP(o|TdG=UxK{V`4mM+IuLR3~e5-EEIQ8k$5tKXvk_Jz-}nyb;a@fpK#dM>D~he8S2?*`#BA?Wq0OTkqgm&OJ~>?<8=)2a<>-!KR5NFTg{piE~>QnNi%k>|6uk`BBRHG2}uljBWy%?Pr9UeFqPOInXLMHQmSB&qmMC)l-uovs{FN2gW#F*Q{5zKkI+oRa~2p$l3F`y0j&UM-;N&i6N|D>L#4(u`4ErqWw-48}`?B2e1)v;FlrVNr4zExTp=@?Gj!>Zj;dCG$*`#`q>R@fdZKn-D<oNv;~K$7~p~OxQsmFoQ-JeCi$(VpLBp&yQxV1F&>v0Qsu#TzN{G-el?k7Xq+geiJ{(hO2s)pi}#&|B%@qA=qRC4!=kvljukgD3$&u-V6OYV1Q^j9K+YcM-ohIh@7PPmtq_px@AOSB1j#4EuLg99aFz+d^M#i!HQFYtxZwMqa8)?RGH~aA)2WVim%S*Tw~VE*f>y?)_OiXdbf}qL_3ch{Z%ok;v%EXPbYaGPM6-AVv2Mw-w7~{?#yzMXJo%-_CW>8nv=b1FC7cl`7{Ivk=X$3g)V?-DrXuPHRO=(ma+4V!0!kt3kA_2;qwm#pq60jEMeJLc>PY*~V?dxp%1>tp*rk@m_ggewP`PH<$MX?mu3=Of1`#Cx5A_hk6LeEIO1+*rx(iDCdM|ljXcbgcVsnI?2lbDnzjNQ~9C%1+!RH5GNMXI<-~G#1=s7bhs%IiJ)~hXy799z|ntG78vq2R+CfAKPoj9-<f%x`YDhzKJ$LY)o1Js!#ctbet^=y@7&71VkfL&>lHHDFN?%p`M30fN~K`M0c0KA0vmoHkLeVA@;c>)Rth_}r8@Mx>l$NxKXfCz>1)0BL!*1(2}`4?RLH8GfE(Z(_?OE_nDFjmWsHHqgX_L!9QG7*F_o`ZDV82;-(9Kr&TVYoD_%`XT!KpmQ}VnSrQj;Y|(4r246mjlGH1l|<#7_1pNsYHmddjIA)6UC<Lh)$wsQieYiLZ+f?%g_e>eA-U|wDGYLzsarEGg9{nsih}~4>17S&36Nw(nNBy9JM>mG7n_xv^O2rfy_!VFagznecy}$muhHPO_5%6*~I47H}%U?rh;9W3<l}(*NI*=lzjJsMCkd>h<f!RL-+_;=6I%<t|kKj#bZsBpe16uW}(NB;{WC`-pxh@O|Kl<|K*3!cFW*m<99*_TpU-Z8b$8z-mSb@UV@Rv*4W$~<=3rl^m%^0;3&nq1(G=FEKZG_q4pPzUF|#uSN9UZO*$^dGuAMnpI3aMoy3ZlLFN|X6`6avzqD9%1m1l>{tL`L*G0_l^R7RXP^fU^h?C4A>&Rppg}}2E+VB3~K|LFAPj{s1psKMqeVxIzW27+S*vfHYIh)SoY?xOIbzQs0Qx5{$b7$qi&<2Yt!DmrQuMGOkjN=;->^hlQln9Ic8XcCcWHZxh)xrI=ekui52mh-{q0&f#eVvP?O{zrnZi?-9j8}bs>$q+M%UDmP8sEg{v&O80syrC`@Pm$Li!X<Z-D$jk1$lY>>etvltkwf>7Wc|(W45M?dLJq6HvRAd1p7D%PgT=4fc#d-7xtG(lSS0S4AIT}j-fAIkd<Fn`f<FV0;uyRf<C?%@=6p~l$jx5*=8aKlf76gOe<nz#NnW*J|6rTO{rafZ=?OtFJnR{B{!wwk6Uh-%gYc!4u=Ja*-LIN;`Tt2Ku+?|C+Tf90Qtmvt{N;o6pO#g92BBJv7D9iHlbB`otO3w7luXG;#3iPeR@3GHRLzWfts_z{KK+%E~ShZMgD|C_6bflIxezQf7(GM2{~0Pg|;_B?=jWCV8Kdod^}0K&@(dPRm9&rrfuI*3hxG}F%Ckbi%n^VyNz`A$*C>`fnYV(^9@SEH9t7HXp0>Q(exz-SyCt%JTDH-tWsY*#9CB3^%e494Y3~FR7Uu3UgGSw+z>VKh;`daTsXlvC@{y?48iFj+zs4FUJ@?fT_i{Gs^h(G%po(j=46v+pDQqT=k2t?D&%Q^PV_&v;3m_wT*(S4#cCMTxiryc$qh10{4GUMxYHrFng8A<WzP6uPFk8yei{W?{2|KrFLk&4rmAmN?tZA}5^*Gh6)URKVA$s$f`q|KTm4~3aDga`X_#bv`g=iu`$-VNm(0{LCftg>Wnq#6VYS>uwqBI&2|X!_mxW#p+4G5{oqp0z<g`3;?Vn6XS05|!N%Q0lje}K`+^@Mla2PX0-+AG{L>xs?utwd2WV#`VwVgxr*2ZW`F6tLv^Gk@v8X26u0T1LhgUvf5pVt<-k8eA>&NM}P`BJb=s|PJn@fHSlR!Dq~#dh|dWP?thqkwfh=k@`?jY$AQMEesD6INZSiz<PxwZjGJeXr*U4vAoawo{K}u+1zx?^}Q9;cE`os@(<)arbQ-y74^aIFqYF4A@^42rW|C{mt8@Xv(0!EoUXHUOC6eQdXO&c+HbXVr`#mDC!t;5&_d@96eMT6nn080zG(QP9UB@84r?-rnb)}8O9_>U@X+?xS=<>&QFOIxK!Cb49DO_rU!%Hi#Z~3+6KDyO!4?^>_}0I1#k4dq+<Zq#teQ{fE>E()<j#t!-GWngLb-QA2c3q2E>g9NWeTVdJrMq-UHr?6gOLiGdSj^pSt-aetl6Vq<W%JkgcQMR-KSZ2QS6VO?$P5nJY<;%})(D5F^?-0u28c+!@mQW=9sC!_<y0iM9pn2trv0ttcs*T^%&_BgB`6>RIG_X!H8m2Y*ZbtFi_n*@!Y6i)~5Q9Jwkc8-8N)^ed0Tg{Xe;6$sBB)Ttu?(89whhb*KNZKM=PLoo$_9(`ha!rT;dI%io)r}EyG`bz{vb_OKEpdPITVm@6hUF?}8=fcOR>@*-*!T`6|s3?w^K2q2INW%#K4TE4VmS^R-WL5_W+mh++(PrTka?adPsFX=}<NdXvkR_Mht7_$bn;aKH+-`o&Eii6$)rNo{<uyk{zFvU<cr6Shwa5c1arF12G2Kxs%mIE?zY_$kfR1ZP*nB?pO}4ewXmk@*GuY6hknS)p;HRMeP_b+mX-i51YYaU)kS%uH)#;CHEUBa<>f+O5u*w^XxRRIviQKK)*U!!ZvczB^;!ZsHF{aTf_Z^yb38Jo)&S-#Vs=wtczyw<Z0mDYCAJuZy(J{Ci{t|w<kx{5YI91jJ=^1<7JQfUetYRL6&q_TtB%$(3m|>bFIvlZ1nxb`67c-`-r1yU@?HynNJZM08bc0;b=#7Xk5+#?bqF0HXxs1iph)lTUfu~3bXwntd8|(?BgQl%(NnoDNBu9k05mE_nHp`q<b}=;zKvQ#M;m(@xGn*%k5)pr|2clQc*%|53a}<$mu`>0?*)y8%=H`q1MJ<eqG<C1g=hdS{#i~85f_!Wtm(r}Yi84Ik;smUp0|4~FB90}dxC|q(YR5?YogSi9%|!fX#R6hGE#V1hU$0xIvn{KX$`A;rv~C)A#yW6`wR7eOYUgdc6b})YfTGAg!?o~ldaSg`5`>rtp{W6CJj!|+F@CS71%IarTD0AzBJ(!89HGO8=rmigpF1xHlV_ZF2>@wk?eLu&xQ8IntXbsa2tag?x=E)E77jt%7bw<ErvxE-F!HU8j{So1Np}KR7==+oCl1vks;~~FW54g~o(Z#f4$(C5NM7-~L4<$aZ&hUT;<^PvY`1Z1VFm<hp12hGNE7}dvE#?g>U|6+gYC-&_NJEEK>qcS15ctG6Mz6T|8ZkH*Mifa8lq~cv<daUMTf#^2F!CzzWV0|o&ZQ0@*}{$3%d6+I20Gu93H79%2OCG;fs-Q{xy-`^<f`GBM5XAOKK}*oZvw&<lqn?<s?+jyxMSd2VfV85n)-5uvyI*<20BDDm&|2(|gIGz&1C<nBPlzqyd<4_%%`LZDvrfiQ*N_9DDTFFj~itxWF1%@cL3w=CVBC(t)vF+;?l$amas!YBAA9aF0(?92xOP!xsig1W{7cl4Nhg2$O(-HelQ1E&K3R^hz`|JaaW$Z&|7kZ3wL?2wrPAttw?MK^*xz6h;FM_IL;5ty)SlhQsizy+eT{+BW*zvIrl7={QaNUW?<G@fCg03@FOX{A(QM*#)ntNvuznE`v*sasO0j46S~Nkf9<(baNLA^;u%<k2n%T=|R6ykK}-YFIiv1c-_|tEW&}EBWde&n%G?K6X*%kd<9{3Pj%*s<I$^%X9_UIGWEb<^#A})IEt)!*DEf3%PCCiR#?2bJ62Zb1SY8Sj}u(<pX&kP$cU^pA<}!ys$O_YUX`1EJ+lqdRynwX6KS`Hp2hhwFiu>Nct9@zgqFmkaDTBtmqpS*Rw*4L1EtIzLmjJkWv9x6@2#s-Uosaekd#cv%gxuPz2r-AY|Z7w`EYAy$^_W7D*{f7RZk^anjF3nI9PAosYXok5Yo6E=W%Olr$)S9AQExTxiCxJ;LWIIGI(mu3<^vL<Nf&YEYQX2cUFlMlz@}vGS7#~$_w85veW7~l-<I$yp^fQ3)f!0H5AE2Kvf)wo)MLlFuS$nLt^Uas$Lo9<o<<(ElB6;Wty%fMx}uBXt<ykd@DkeXMW1|U?s@5WJ>SaEeB0^V-v=j&}c^l))nhsFrd2X^^drfrFi!zr~*DZ?X0>YS`50N9q$w9v3caaU)O8-!e0aLimh@9XeQu;QmhX{RirwYzo|@Sg2jAem!qZKnW;#cKU~CipD4h&LB;G<*;i1!MYNBUg2&ZI!ke<HTk?XfqZ$H>XY<0|c1x4@LSLh)&*0SZaknd9b91(06E!r@hSudr+KRyxjT!vZ&b46T_*Yd@FBRKh;;SLCT2J<wZ%HiQU#u^HWl98l!Y$tT*f7wANrgoJIS3{OgX!>6#EcPVmq`VdjO%dkbK9prI?MAVF1sz}dF_FXV%QbS+fxLUh?Z<Lp8@vCDG>Fkw&Vj{qKP`IG%CRqz;@z`+s844#<5Z*;b}1=4{@<^ejo~;h%md~Bjfv~)UG!M!Mjwwkgn*Tuz(N4F$o?X%@RlOm4GU->LGsP3GKtMxxn0AlV^0){|3*(7na+#({dgjKP_Y6;G=Q_4m#{QYi{TwF=%6tMsBPb<p?YmH6qy@VDxIyr0IS@W6QzIpG^iqYY`CjvZGG;dEpNDulscKc7N?CErrKTAvCT*7wwa_cUl%(MdUlj(JjclXnYMq;Fvbb=y@Y6GQ`kw8#+V5e5%k(;4#~Z%FAc5fsI=-Df6b)8r_`^K>itP)rTH%R11g|<`|KB^_)-ZvSbNHd7J1pm+Y+`*2XxKBg!N<r8~5;O-^T-nu4bXN_-Z}5GJr)KvE22b4kWkZUwRbXh7(P)Y0&Ol&Bdin-_`Oe)`zMI;2owNdY|*D=o45&`Lb(y4Q+;Ce~<fB%J=@EFfsqv9@E3v(c(w!#zU{CkI10qFexvWV@icYoG+ohK9eZqS`*j<?1OI*0~SHOemXOyybc~P@*$VgFv!<J@RV#2^U(0x|2O?)GMV6KhI`IVwF1J#sTz^tWV7}H+vi}DhYR}bs#(Fh^8}Kr#2z`F#)7QH&Ozax{%%+4+98wDhgczjQ%%E`eZs9pN<-SW`zm)UzbtS(7GJQpprJrO6hRo$czNS#)HBaJgqARVRE^dg%T!b?+gI)!p@U#J_uk&cwg+Hm~_w$X0{?}BMINlGWT?>B%@V&_3jIzBFCY4hX;%9`bayBrajr?il4sXy3L633ZIUsg;yWmUoOX3FvCtH)|bF}_Th%?fLMbi+bQq2ge<daNwtT=2`Cl^@mYOU`{TPo`KpqeB$JhO9yR|BN4bwS2rCHAr7Ql?iroVeYwwrKa?NuOsYs@@T*hEnpQJE@)|<jYA+Lv+UC{Q-?whUP?}na42{>||W1G&e!ke|4c1R!(y160KqFR50Zm4hEd#K56PCEe#B}Gg{FUj6!$Med>>6jV3QZQK~ykUEHBd*WoFam}tbca}TcXdN5%H7~VUsjAAx&r<lsu;T3m2VDjZpyY<<!Sp;5JRG2jOr%v+I62BpZeo)I#4z|1Kv?4HLnsZYmkSvZ70U`6v#e-B^W&Awkk~u=RwWI?o1AeEKII1tuHsAFr}aA-R=a1tp_6@cJD-2kb^ooYr|=bfveKE2pv2kPUUPi=c(E$gw=P&GBy9gvLCxM+;{a$u5HFoAe?Ba^<B6Y6@9K;fk;-d=pT`Fj&5~SRBHHL21d8*r~_#{{%I@B3W}9Bwr-)U>?EOYE)0Q5dFcjrd0U70g0Qv39g_}jN8WyA0f{v-#}m=qJOv7kXt4()%^P;s`ZQD}A1o>Aw9{*WdQhe{fEuE;#pXEHl1fp!>8xaz;RbGcel1PX_f@e2$snkUzFf$}qZo)3alSd5jPltBRxf}EdLpUh2hsvJ;Q~tY8N>#T*Cttbp#4U~f4j3rUXcS(3qO~A^_T<}S>)yuZH6QVEvNRW@mk@x#C|%`;_8?CB9sEQAX<+vh=MG4a(7$)lLm@tK#8JU0K)Bq>w$>rEf5_4Ei6Bn@NT$@ok5ubx2H}47rF-icxb`w_0(y=gH4q>H@dpPe;;G`PlGNMVgfZ9aR`Ai@EpWVl<#2BN0jG2tRVfYv4q*%!N?7ejx_9!^iH0lvnWtdC-%~@f5}?~UIV6zPrR-~ho}m-bPCC~Nqa7?v@+$$xwq`5eL4mJ>}&eQm*YY^DLK7jh88`7ewiu+>|*yLYI3mbAlO{7>QC%q4>Yn8xk<+XZ55h=%jXO7hQL8fbY{9YxB;zSAptMlbQ3o{vP?PsE|qh`tVlf9#w`=r7QJ&9)fbj=CI@tT%h_5CF@wc4^2feSfHzQgXr-fJyd!%%HTR4CsNb!73)#W(1OApEZS%_%xlGCvIw<16!)qd2fUQ9lm(asGNhGb*J*gQB)EHxm=lc@$KRWad)cp3k;6$UD9I)q<<Iqf!`!n*6c^NAY|6vY2s>aolTTz3eYEBM2PA;P{bA(9<*Xk)W45rc6T%q=BTcSb3hxGA7(WRt=EKYFlOZ%lo7=MSRj;;@G!oZ&mVCt0Gs`_l=NGCb8w}nT3zZ5ywpXT%`foB}kHs}Zu_vKjDbje+&YXhLZF(_-uo`?=gj#Suz&D+#o7y^oU!OI0?lFGO44zFXeGKY0ToPGU`dobpgWGTcW(jlQXHCwK2m>q8zq@1j%h=~bAeNi4@dUy)xn@VPaY>0XeF_^YjHxU?q-SNgNdI*~}oDIFS3b?I_IJ=>~?h07)E`{@~E|_G1R0G=F4&v@`L$fL+ftT=p_k-EP&3mcOlb<e<SCSdBghwOYBA}wiSgGzMy5><@Xk<U)d1Aa@MU<kSgTov$wW^+ufiohkf@W3cH&3$9_uDr!O+-AZmgw^kQ4&Zwt_vvUGL!Q5_fTN$g!=uk&U2CO#Q`BUtFwn!Y%74AHO<*EXcN8WHTwTd#`7Y_Vz6J<9dbKRp8?HKCa`N1Zxg$0OlPO2so0#FCnt#dvA@KT7DtvmWTC{0Ml=tZz$wmkZe+<oo=_Bc3(ivcQrlNkFT&#38XHaJ8zUvFIb%C5N49G0W-XibssIgs?C$)9ZXqyCmM5Zzc;R<A(G(y-j1YJVWZDsP)EM8Uj@a99#Z$LJSCs&f$C6zoQdsDMnple2L|3zSa?d4(sazxo_hZ*8Xv_BnV*%A$+H46KSuoicDDsMx#cP}Q))Ns}LY_W6ISc<Yn_LUxZ>He)%PyMHr00wZ974fiJM!UcZq1y7v+a+EH8A~4B9De4iU6VGaW+e%y<zc{7tnh~6jGSd2bMy02UHUUKH_3##1#JVdu4Ff4V(t%hs8G1c!+@Byk1Le29$d(;VYx53yk|*jYRN@ao8RugQ@^)SHFz<J<D-DLb6u2gwn{&A;Kj?Ag*aUDL&Mj{&=wn7R)#B$SiyfV2p}k#T!w4V%|3pvUA#e;x72mAtkU-Pkt2Ebtf)@0jOFi5W&^5OoAqc7!7Q4=8id|5ZVTbnMZRh;?=Xnf?O#jmd#3e>f_L~XxT3IJTB?Y2u_2Ue?g@MJ{uuspJD!MkUv+OaGLlrPYdU!K$k+Bw3=U4ILeslj@NqsOl#CCg0rZ&F@_2%8ET4IcW8?kKg-#wLO({o6tF7G=ga4hZ5O4V;E+B@Z!M-aTv$*Q$Fdmj;Qx3tEw!X1LgZ-$(4p(@p}50^S_&m<L&@#%<&(Q)OQVLUamgq@fmN?2cnWhqRX#F8^X6<R&He${F}1JghY}>RR98vN%26)2H5qipvyd*&AY@TCd@h%#cyX<RXC`h3v09^|wdCTDWXY_pl?q+6A9CUif#TGD*XQ=_y*A+tS&&=XJ^C`cSsT3H2O;5=K|QDxWUpG3O_ZFu+(7s*6<0t=*OZeUVph0_SvL9dZ=u%RGk|iY+x6DKhe$61z4$aRPl}I!I+yoAP0&w`8r&DAS11&5<^RBm?IN$rHg&_|Jb58-HtOCS;UhjQa2SR^^1vh!C32Sh4-JM%$~Mz&YPO*>U=fSVfrqO<yt76-t$;0Ejs0}d+Zdf6%VL*4;XBGy;LU7Br4m>1vJS^Chtp+YL@3lovxFZ0R01_$%&g0O2u?KLsi<~PqlXY81m$>a^b(O;Rq_c0(lJ^Et~E`VM}6=Puyy7Q8T9ibE^5buQ3vRrq@FPAJ%-lN*>C3g%ig2gCV0|Tg(32-JexkSOS#p9{)1|)GHQnDZbA1RX}mm@8FIG6|7(GE-#s-&i}aIyVgDfd$-BXcFzEe9{~3_+_99P9_4?@F4m3YR>IGe=U<UVe@o-`T)1-n;B&O)aY``JO{Y*7qR^-o@P3@MY1q*=&kBrc%{X5t-Bml7r?JGHy0S*?Zhi3~GAfW1IAt{o@Z|BKD22ltOkX?d&<M89DI82ZFH&-l(@`;<`@`klTlylipSxCz*LeF;&i3A5fT_)-<%!eJY|Crm0U~Pvp&VaKV7jakv#84k2=>YATZ1@@yWBK7GEHWq{_|VEB3vAxSn1rz(&bbK8;PpNqN?G8&qIze02ec5>K(x1g=Bo8GPiY4Yh9H$u3SbB=;kcdEn_65wz)6Z&e%%j80Yt(dp#5lKG#V5OU7ON#&H7F%Gz&2a=Bd3dGNepOHHDuMp^zQ_K3y3*Hi=9W!JRoRrDhqQNKywOMk1QLt4;&f!Xk>KH0bkgWC=d_L%`lZj_}v|6YFeYRu-Dci~eWf2=C0bODEP$7_RSM)ohZxGle|mf5a<q_ZgG6N}UZb88Q~A!J3m4$zcisg|CB6#3EtH3*x1RsoHuo08L6T>@oh6g!;6fJCma-tu!5emkF7mC4yyYsP}svj%zw@U3?C>UR#;pm$hZaD{+V0GG0s(#3Vwc@*NipxC<o=p<6O+HP+W}pT^8kzqeO=)<cZ$(f5yGzGwj`tbSXT#T0^CavHi=Ba`DF92!PAcVT4oz!-wh5pC#d2!wR&k9OTq5aY-m8v!o#yR*5|7^r-aZBSA69@qw$gFWrt;4T}7n%D;>tOgZ(1~+TaFQ~l!SN|ed=qudl<iO3Z&6&-|82~B&mcyxm)pF*|dp_R<^e*<3L=4P|f3O<e<__|;pnfMyuSuo0X*3*wzmeCcq6;}G<|Jg(=CVO`4jxeXYQS&=wt2p-!%QnuJOjEF(^v-TrR?2N21=1wD;0KyTqv<Z!Xds<Lu;Dt2MbEKBtSQPzqZY0azF3!uHcngmmd%37&Wl%qv!~3c~*BUfPBq@bN1#z=^~iSn6r&Pw}mmTKNvh4E)bC9Vn=IcX5(SqMjX*F7<4-FO(q(n8cVMm5LQ<(@zzA1Uljw$56o<@r|t#YJt#@b;B{afoynem5t5wm+lgB+(!hXJRb<g7#_$8tQvl=X+BPCZ-eZh*7N?ZQsP;M9FCE@U0geTtQ|Ob&qUM+6kVNUr{YxlEyhFT(__%yPv5KQ413y{q>ZEu(Ww_E!lEf3LuWd9c9w0s*9c^MsWX((+g^-YZ3b<e%n`re?H5PbV$B<jjZBa%Wj+=ziC)nwgjtz@qN>|=VV01RZBEsI(^U33T3?^6T>6<xCf0%0Gv4+E{;+9bV2SFGfHq~y!OV{NaAhWFCBlKd2-`tFtPNQ$ij#Qc61ZWbSY^UDAiJ7G7qHpCPY;dk6OmBkq$*{Y9%#sZ;+t1?BJ))t>^_q(4TuJD2>1h>QAZ?N}r(1kZd~guen<u5kjnqVipN1OalZ!okh!nsyL!u^rTnK058n);f$1(_qp3+1B_rKLi36Q=uV_0|z)}M@vz!JB{oo@>QOh|nSofB$yQ-gWS+|S_#HaqEy`#D4fN}k5j&DJ!hc$pmPPP!w+YVI~B=uBU+?@cQv+#a?$=Rxhkp0!0;5o}#1m|1X?TA1<ZBE5m&2<&1WtAS~Xxv)V%tw3uA9+jzq<);ZDWt)#{=Oe7cN+7Q@UInO?bZ^TUWS1Q4dehDGfJNagj22kRLJylnfEYv_J+YL^3PWlz;fm_aT8a}C2_e{9nz=n76S$;9Z~H&@``y{7hD_em*olzg8>`LFAYze|&p~>aU#{*4zTO30b6)7LYdnYi?jg}yCP?+#&B+Ms5b8bxTA+_LlPpt`!@|uhb)#T%J`!4OP%M$G*8`Y>^NQn`NX2wDQ_|9MaxD-$jOFg#`K_ZESZsc96G4N;bY1NTLkIeC?<<29es6G$)e18a@iKQgMo7S$4>pxb=En-|2y-(;L(-xb;7`4!$WStR9#piDpwX(jmc^jRV^K9G9%WIo#0qFA&Y1qh<I;<_M;DT<J7Qfb-4Wd#ojm{pgwr@E+wQB#Mv;@4&3XFx@}Ddmdc>_)fDfR>1@MxB?^fBP#270;DG$ZO?v-LEa<!IRKs>ov1LJ|>2Xv=E=8p!A=*2B{mcS1facrXUOPWLxJZ@X=^w@x@$OaQzYdaZxZYmLMn!G)518S{Mp3-#$L^0^@v-w|4QL{rhRrxDm?{-<I9*Vg^V~##I^)WI8TjL5D(h)Ai$Hqx(){$_IBS)%5(qa=J!qq^=HgCZNpRy2^r_5Fc&^zQ7dGR930#HOW4aX2OPHO;#5(1Zd`E3xF_7GY`0f<MD3xBn6SsHBYs8eusbQ84%FBgfDKS2Gleu0;Mh>LwMn<B9qN4x0I`L+yTpSM?GxGx!_hmXCo1_~=Cmd0zETVBkWp@9ggi)rg6nYs^L)MVMCS_DJkA`=Bj5ntfM8e|AX#BmQGY$_z^g)x7CAWA!=;5`!NfG(u6Lh4CDbaAWAk;q1s8cHn~L(4@jJ8E(YR)h1wtT*;^9ueLo!wZr}YkENhHD0F>I5AI4r--*mgSngJ9LTNkY3id!omOhYdnm88vB=Ga-&{sQ<Hw^WYAQ}#G^pLKPs67aMl2rL=~Oy^2vIYYF>sZ`KxeTkWttKn>h%(&xMXLsyH$kWrk@G0(~gKukDznV=4?5b&+#~o|D<x>V?ab&GHva5e-+<OF&9V|$<D#zj+4^Ba5QLrX$*Mjj#QE$a!}LB!k%7L#noG`9t=Kexb@wUo0_o*SP1R{o&>f;z_0<R4-E{EEI+pM)+Ni=!AF3>7Nu*@MdO<8cHw3CEIl!hQmBmTb0$ePl^B}e8f?ggAMKz;VDWA}>jBrCq1RjUW)J_&W#9HA7=xxZub2tN4S(-gB+<wUaSNQBf1W9po?9xb*3s+$in2xMOCd;41|gb?%Vd`7fV168=esYMgJAr@v6woA4Qc6;UljPe|B$yd_(mBhz{5v=AT|?nb7c3jMzKQIgvpRlEn$tr!p=N)%Q@o4aAxS&kVyQmh0Pz>aS$fF`|zmGDu3Kl#E#_wRF!nA%$=luSDZ_O9|;p0nzkI4Vu|uK@9tZrh`sYRFh1quc!A1OSC{_oDIfO7pm7oFuOOkd3@Xp;?WeBSF*%z02mAMg;jAbrPeVG+f=*p*Rx`OE5C386%7;f_!Iie-N0LM=Pqx@(`TL{=j(5Lm8TQ4oieD@APQr>-A)QjZ(ZN-{Cc3XQgB26q-%5!m&F)j*&6VCRc_S>9oa^qL_{5{?H5Aq*Hp>l|*ajU+syM<_eid606lQRGhc);jKO+dHKD1l|uCL`-k6sE!)M}k~;8*UhgZRB8BB?~9mA7ddTCWDo?xvSvhjgv`rh$rbzX{+cPWua#Qb^<ln=sHS8~}P6vwrUmwJi&U$3)}>ZDPJ^x{1=~YwSrLGiNWA|4Dn}Y*sx*4;ISO9KjFFY)x34E=H%VCmSqUOQSv7?9rMQp!)V4{l@zsSHaz=I<cL|kP2|+Y0a+V^{!ta4W5VLhxtmyBL_uzWJAhW-*v>-ZU;*LY}>*_)zl8Tav?3<5qRyX$4X)vd0ARQe~A$xB?ZcWqPJe%Q<ZD?uZEe5_Sj2bh`eutn^nit;R_TeY;8F{MR}G5ZG#&qTMSWD=-jLM+>DJ17(<~@5AfbH$4DPjc(hi=+tiL^122(9EBmhg7<QN-51?SgigdU88G$bwFn&4ypUj2G$pyEPzJ*HU1XbuMa_cTv*8^)r&P{Re@>EXd>lPf`OW7ou@}Lut<@zad_3eELC^jn$o^wWYIFwt(-#Me5%C`0$JOMtq3HlY(CGoTvk?i{t8CAko!fULzM@7SWd!mF#Z%b()Bi9b;($kW3!;2z&a`IyYqVvkP#=ebMp?~&<B_N=LhaznIMDms*pm?Wl2!%8djZSd;Lv41wQNPEGRCRP12r*qC^HZ5@d2dX_y;2}#Bb*=o6Txsa6crLL3rK+9r>cKoL~m9INUTb9ZZI2~q(wNgP)d31-`N#LZk)DAOZbxfR@={obbS=_@S4_@Y>MmWy&fx>rVG3f!)H<lD7|n4uL20UC_y~kuxR{Q=Y4zxQooV_XaF$x3BWFdE64Bw)xxRnc<F*1=&!SX{Hx27A6q;g++xN_K2%uAAXS9~4zShm!Kg{|h=%d<-|4K0O;XDM*yn5oEmJN|O4jtQEKj}TF3-z(Gp)C>EeLW_ogJ-CqGcAxZJBU1oP>rSHq3LBYs)c|T$0ww8DT66&&>lFS`rpFvSWFjeSmm$eM{Q#6>Y?i4)QGRLj<uqnm{ES6+q?&dLZ!*(+_}>je0Pdck+)F&Kq4d=X-YO)COHEz}KOPGE28neI)o%m6*#&G@L`uh#|}dAhOcK%5f2`cLQcLJK|7?X$DQ0_=7az_!iPZwgV1K7{T)_@C5}y%%NtizVAcY$MHB(pNJhpdB;xKAm$-hw=xv50ZVNZnL*Zp-Jum{!iX}2W;>01`{6@>%3+&EryTZxd`RCsV$*pp1{k}!8L&`xp_Q+-G9{z)7nA71kF}C=L14o(Iy2dzj}0E175fW~rGlc6a$mqPF=Bp@iM1R-1Q^NvSw6f@c0@pn(EPc^|6PKa?qAEA%SK(V5pb2@=;>d#Zppw#61%0W4>jp%oA#8-Apa&Yy4%y)=%j;#u+!Kv+nNBf!+PZoNK#F9)`|tDctav9<7TeJX8uAbv1BNU2EEcCXZr`tLQ3PxJ-}k?9l2b)R;|V9$x}73F@=^+QE&!DL$1X{AY|#gG|xT(#e-pro;MDOv?IA3t|9=mGU?#<JLccIs9=k=Oez|5wsCs_;f47-%q~Cv!`IjPbgUKyL?vzXNXLpFa^1t5LSj@w;z=oEh7HwwUJ(;R0VJ{tFwP?wozm27xxLhe|I?wK+OQA>)c=ypT;qI%%~v0ZzVI13#NCA=NQXTRMZmY1dP_Hu-PUxwR%9hS?spi*7n^I5T&?l^z4RB^nt~ea!Sn~yD2eV`TeEaf0Rkn+Oi1K{h#`|H6WT)I2wm@6xDd@aLJ24Z;uMfo20DHxm?r8TsUQUp=5TWV_H3}1gH$x&KxHzi0=ShSna!LO9Oqa(8b$Xsh*-|WIOj}^;tLN)9K^Q+Z5laGYN#t$dOxP9$P`7hL1gMFezEvsgQ8*Y3feT)u0it!MkF<bBjSh}Nw1qa9E$os8N>bDu~pdAfh;Qjal49p?GQ}X8X-TJY640aKSHLaq>+MLHI9F=uKmdKhjmjyd9aG{8uHvkk|q_40|0EB4?7>#N6IU|3w-QRQ}Cy%i8ThYK6pAOo~t8=N+NrI@JFLl8I1Is2UXm3w$;rhto1gzrgsFgs0c|A!U1W!Izm1g&18=+0{PrNcO3`}WBj0apBB3sdXkl$y!p#@gOUNdrRZwhK?T&)!=3*FEvqB|2SoMSn}F+jd3KL4RQ(#;mt<Y~NG5RlVu7O~_<Yk|d@;^n{r5f{Um1{mUPSrv2?Ppp4q{C=w*5vs<Pji{V~mCam|2@NzyD}L_RY4j=_;J6-?FZG+RFq@*51Z`ce#KA%#?~wYq!Vv^Ml!{uZ>hJ={1GqH5D@f?i|1KdoZ{4%}Tpw6ZxHl`uR7@Z6R*m#1@D?6I?~K&~=ZB79-n>HUAO5S(1%TxlWiHeHWo;ZrQ6HvgWYb)QS~`t^CauXu@+=5OS7Rb=rhjvr!yhqcE8n?~hpzR@+HKEzTZVGYYK<0Q_vu2)TvfShmL0O1?G$5LFAyhQCAI@6NA&eeD}7)ZkZeuANhdEHpPeIsafr^F<&VifVK?bxbq7l)>I*&44jNd@#-^8Pak{2{j1mdsy7D>%Y&ZQKNgT61w&0XKE5&-h<ao=J=1|QzS?+jn#;o2dZpaF|Cvl0wa&plXvmq@|;&qqN*8zpTi;;^xC7{woRnUjfjX4uzH0o%LeY@M~znJPW^YL0K*tjT(y2I+4-Lh%0XglG$hO~0KUM60wU24YVAnmbbnYo5K`S|q!BwG6hxQ!FH%NLFB4x1Nn(vxoV%HxyB`U^QrD~KMZna3NO158N~ZJbhleW!O>(%r#9NFt+#nP?j1(=6L9(chnNU-m(5lmH!7X10(me#{6QEp|CYmgbMi^H6=&6oYJj|Xkw}1l?G4TEvu6Mg@n#YGcrr~;$QgOJ^5Wop+p0j`7<v5d8ri=aAq%}GqWh;SUjHpw6nEe;+BOO9N%i(`fk$~^BM@bgrmq3rLAJ|(ByB?EexBFv0i!kBpr=RpyZqkF?QZAZxCQo|v6k_ZI?$vzrjPjbm=?MRUQ39Ms3LCFE8RtQ;fjMr;q76t=D9l5px-hrzAk7D2t1z)qgq)tsB#|5&68cj*u#^P#j04x@6dr1wc0YeHq@sjBT;c?`e}poY?6jK1eqHRxOOA{iIfyz=s!>H1G^~$!G}x_hNYKk5dzk%HXv7X&2n~Q%RZ?|!qX1cmDs?2{?EHwb4uZIGPEwM!z(j;;Wz6gZsFaYXg5_WIlF!NLG=hqsI`QUd45nmRk(N-WDBNr(U`rW)090y_t&R=qMNyK48O_0!WhUXBc*zeYSpXzo=RW52#jcHxiY2F27=t)1p||UC-i_goLo8UMSF5LqRh2)gbdcUeq%R}6N$E4V>#Ygk+kegtBa`k3AOs2U4(j0xkXrb}&K@C5Ok1yF#!|UZAo{1f5wo8x0!#s`MDKID7qi(j=2Wkqcz?D|xclL~WnPvAuon<JJBZj(mCb4HhN;If_D6LxDvY&eXo6KI+mV>VnFetoX<=+%OSba=Fvo$mj$j8Ei_JG2!G;JKqjxi&f>>}+b43drkrSZnGpKF`6Lpnj0>pAQ|JzEg&wz;aidR=AoDgBXlvihrOa0XWO7&StsEU^*L?mK5zu3qWK$WzZMt4r0%=*|B3<Ld!WwShS;|Fhdi*vY_1f}kz6AYSAk)VD_R4@CG3>%}hPfn#cfcCY<p@RNc=olUew~j*hI|I#5)0vu6>#Q``k5099NT?;t>B+-EU|AG=o9cLiaV9V+$}H0Zv6v}<o7JCVIC;xQz<@j$MujNwyO}2NN<?m?$^m+?#2+lc3QZfp;hUqKch~-DghA%D4^?ROJ_kT;BU)OLl*ksTqlN}euB#|uC<;LM0n!2X0gP1wKJ&AXEuV_QWCL0663(2U*v*<2RTG9OM@|p`8>(U4W_7b{ETM=f4giZcjOTPP0DHEGm}{wIDseDAN^&CyL?8$fj(h)T4Idwq)0>OB6dXFO0fA1ZS;2r=csO-@kzd1Q`Q(edZWq44cm3dlF7|V|zq_!T;lBr8KWyu9_ua_Jy>Gbf4tHZqxhy60=bn_2p`}~-O{0?$VxGapUj={IPe#X%_dzND<74;nxt0%OOz?i0hEBo<Kf$@^?xl2JaPDDy1sI=nchcj#=%9T6GCZ!%$IRgH+%S#|Rcf?RT@{8~$`*)#h*X3q2&dVaAlem>fzJZ#a9W#~Y$O~PA&QEzk#t@F*tl&C*75r=P$kessPnlhm8%(3rXUy{%#@<2Ys+42WAZgOJU-aPJe?2qTzYv-da)*Xu#^>Tb}Al`lBfxSRi@lDCTVK0DnwBlswRNVoE(|bw+mZyy5-rn&)J!mPIXZ{^SX2{6&{Mc?<yqpK}De4q7*eD&ABnrp=y;X4H}SU#^g*7#qj{}j5ZPn)|2}bj481?9!U9Yu~a}y1FJPq4m|ADs%C`v8kDz9%Y`ksOIxas00C1=r1g-F5@d?S=j9`*N^?f=kLm-71fx!=MDj+7s*I7@prE`WjCp@TV~c&$7Yqfc*ckQ(YUC506N(LO6NpJuC|NL%0F|Ctse^Kgh<IR#V3-=!Mi3P-kN}m%#uQa286Eb!x3b?wC!gJm4?=$Y{QNbHQAQ};?en{X{ZPJN$u431hs!TYekh;2*WCM^Lht67_qo~see{3)czxS*T(HOH{QfTPzvt&qGC$tek6mGe4xNPW9e%gve&=9|viYBr3?qCkdV}s<gzT}utwX5|_q#W)`!2`G&ov@<gUTBjuCjaEic0u#`FVToK@mOm`!+-3x{^aggM$WRWKk?{Ugo7E*=?)3aKvs{%?FHPrrRWCOE(xM6X*lL#v+^b+h#vgB4zXQ;#L$bA8la{66s`2P#0?9Y}nceFe&z2H!f9WgJWk~4-!eK1KlpSzaMn}+#|CA35x>=77jF6^o#NNd3^8R5_Ug_QoWyxEBm3k_*y!CFT%)RKOPw$9(Ay(1FI{g>Iq;l0CSWlrSz_Bw8eCneMXiyhK(uvW+m<G7dYt41Ag$-+qnw!i{d*sqKoG1|D_)(A__NErtdw+l)-(EHcie(M7a=g-uuCu&rZ_4_s$>me;*xuBSw*2l_-!i6*DzX05%iF=m92~M6A4FlVS}S4XPu7p>beLC%e?UY!@D#4pWQX&@rKzSPhH_1I{}{nd@SG@mLp@YrUXo^I{3bDgz`0p!f>hW0-;hE@+)&{s;FypM4+)a_-OjV{BfBklpNlA^c{|zx&q=n==qT_k22%9fP7<kMHi1*K_X;eIet`%<tM|C@9`PtcEwXI}GM?UGm}&@x>ng?Awoy-7oXYc(3Vdh{&#A!ILaM(Ko*Q2lz6BdB`yIJd^2%&o%Q~@VIk^%}#-tybXm~x?cCr8ux$wbL=wGIg@d{CX0?B$(@Fwe{U!MGw(sJ<->n~{T48BGntROyqTkKbP5WJ1&W2;Zhw%FIQNg8?SSOl*9#FHHU>jQL_}yJCOW+TJ~0FxMt1xdGV{l`m)F98=7E8M<T-_egk6D)Xb6_8k&wJ~kdVAv*o=fmGoe5r0s`VelY!7UWFizmXfh87B<nD-pg_Y2gmXmDIJ|9-hY0dqk4MCWy2UOH9qphDWU9$zZnr4`fi|C=3iPLg?wp`djlO}ISy&(-L9xJ?IVe~>G%R>i!K6r^(o_<HijWME&b)wB=oIN>gsusW9AUqID4i3?Oi1i|%h2sx85>Tx*KPlE4#JNZi-^pGWv_J6Nte$z0l`Cpqi~39fY&k0F(HD1!BLuZ{)M=p1E8yeBlMkZ?Bk*Ir=nvA9B^P|C6QQRr;=(!15rQ_7$Og8b|wTonmdGs!6q3VlF~^7G@=1gFd4Y<RQ1de4_8D&Kt8<z3W$iPNJxl=fHV-#WaNG^tZ!4Yy^j4pd(k_NW2=sgwQf{h`S?LaskFCCh*b(fE6IDKPHs_?1uCSIFt6RYstRHxiG&Y_Nn@g{t?F-j992U`oR)b&NhgJsmS3@@8>PZtHA$lBx@}l@tmehZHZK)5+bqS_jU~v!A$!whGQF7dUa1Z|KQQmv!RF4(ZGS8wcl%3^l4A$!@JQIu4N8UEGMZM0vuTl(q>LM^s1mi&oF603CWN3p)Qh}S>q&V;FOJE<5jnIR8DkKl&Ux1P=){Zq+>M>TDeI0rb*Ef}x=T$clf<zy7MUw-Sxld0>U8Va%$zne#$;|?*7C|1Ro4{js}NC%xxcP!wFOj~HINr2p=@<sm&7TYR%Og}MG>IiCJ@f?xu+4P6E>Of5M@p}l9)PEB4Hhosl!UtNttQ^Q!*)zHalqxptPC7^uwAEM&`!KU)L3y=m@ppK)J?~L}84v=%~?Xbu_tBDU~J!jE~!C`bbPwk%o#&8!07eC1qNYU=1o<t6<2q5v7evC5Y2QsN#E2h)B?rW<r6$$Ye;E2vyxU0s`tmvcVCQqo{=TI!Yn}0tF=FVHhMH5r{-0fiw)GEUbRi0t-?|k0X@;DHfEXNr+=O!wdoh2nJ+CMiK-B957R6y>riOkU`pLRwt3oe<W7hOrqdW9P-F7$|}R+;1T}`p10_UQ=}wL6w5SJJ}a`b%?2@@T%5z=;3*$Dmr>zY##1YP6|;}WcB;10g1<tmC}`QIvnm1E_tF~4SuXIEP5JY1VCUB1b~A0vMUzn)t<+VYSUPM~)U5dFNYsmp^aM**^7nNsSkn;uAZd#OQN*hxQW8~Q;WCD_NJaoyF;qHiGpBUmLzCC?ePNs=-&@v$C!q{I@~VO8IYbN7_JCW?-Qjb8pADkSD(VYTfb!XBDq+vhrUnCtikv*ejSk?e1U1sGo|4)N15ly!?l++(4eml=P(o?a4-~thysoY2CFQhLAp9Hat!ELfv<eI38#*KjqV5jD@5$cf_c_R?POydGdT1o1peUGyH$=%f&pCMrZUI5C1#K^>jwYxcA?zYS05_`#J<BTj^>eK|S<rO_Jw0{bF8jMTd(cW$EsfYbre=p`R;DhI!cuCZ9w8=14lJNQvLGQPeu<X>eX`g?Y{X!5UYZH;wlsYGyTPU#R^zmRTu$^q4wPL;|C+9*mB^%?Y1`Zl;71-u!(d6|A+g}sckO6Y<r+APgH}vVD{o@g!I*z1oZzZQ{aYFMfp)kFyk>!Ap?a@}x2NHJH<5{cI}9)g`O2gvdnIO>n@ox@ZrljLn6#GyFP33sqWvaIbALeZ8?IOmu^nDYMSeUKug_RqASQ)E5`R;zY0LvrZ7#<E^dk`7^xV8%SuAWjW&+KwDO0}~ISVC51O>@iqa%@$Z+JwsoAx!;``pwT_$P-j{s9U-@tes<kYv81E~K2iuvBbitBx1zF14<bWp)oiJBJsQI8<LksLU_CSV%OQ2xMh0$SGdUoIASs&rt>-|BQa3T*a9_tAyNo8DTc)(`eZ2ZAT=S>YS8;TC>AE5#U5JV5$j|haSRdIgF@}%PcY^e+I^hh;$3tokXo@W&3Iy&g9?#)APO-ulBsCv@>^$5OJ=;T9dOzw+KMw9`Grrat4^>ZFeW)P~8I(P3+-DlFwlQ9Hr}6mLSpXk&Js=YKUi&OhX-7p*U2{%Y1q$irNlNtG@z>-h8bANH%9NfnGxeX<Lyt5v5(WGKQi>x;aTFVR``ZP6GxcHGN8KUq*?QTpO&a&tp@#@{9u=Yb7*uRt#UA)^Mi{gN!52kWd<A9`b8d$aV5<ZSn7AK^#0d7<<aRibohn%3>x6=aW5Nrhb|GXnV5mkuG1QAeiqEmws&jnO{=4VFtmtl3b|s0@25JreEM9aIiJ!fbA||#*0a+Eh$-5w@t|JboB~7cpJ^9r4VnTmJl3w;dByhxOUb#J$oG?h<Tr;3-cWty!J@(6^k(bnklnv1@)jaSk19%(s}z3j+M))UUUOG2&q_cCKosnn;g84g?zt%46Tq{g>uJ|tBv{xG{aEj8fu1@>syKgY>6dAod>awWLwi=Bu$2%geH~x5j90%rpoi(0&KSG0a$B0I@3sJ&9^0iZBD%G-brVRZ<>9sF7#EYyipyqTDuvh3JRZkQyF08#R8@Is$9o;?q(tI6ksMBFe&Ot-SRWtS_s1oNJs3EGYTSFE&nP@)w1rdlE~@EBw=oMODf!^<9gH<MH?GTo?y<5Pum$Pgi^faQ9W&f966hAA2|#%ogn*S?aqwB@#!k%q_P$tnl+>ZF<?L;H0LbvQbiXxh3vD1ki?Lrg4~)2rSh#0r&vCH|18<pz5T=PcBEFI*-32^m1$%MFyJBV#cSz|n1^Q$DYhV5awnyiMBV$Pki|YdSy-q=4mzL)*S&zV99>fF)%c<v;gb1g8oxKgtY>M|$xB?*@LF+V$L@?8zd4uC;ENAq)3ZgKYKeiLk^IEOspa~t_1x?nk=gLQ>N--gD7|~O|JpF5w0lj7<II8={Sf%}C4^cb2gKy3L(owkw0Jkb0QC0a(5O`y6q^c?6#Zb=Rv((^`2Y_0!Phb2bL14FL>t!+mtnNPiK2#z-!f<TBo+laF9VJemHQ67Up+*^eefcsndGXW(BO%v4!{9X706iI3x+M$_AH$o^K#_LTV*eVxe&D_I|>)#bw2EBqYYk0C`E^03wo_FzPna_`7ztkIee#BTTj<;@c1bgKDYNm2>h=9t?P)~{R!7lzX_=y6`(%PnW@nv7a5(gjtHwiK>26zaq!?IyoMi92tptf+nxky4qL%GmRfI~wrBIVSZK%Z;Xu$^iiIuGR6a(Heb%}w$PRR6bdwZTL$pHu7(vzdBNl|;NJ>7)OA8edenC}0tI7%kPnOWpw0ZhPZCW6MD4i9kz>7ruxKr|80%tC8em#9wfqfHxZR$zV^gw02LtcH8D(&zQ=S?lCbGhzP%@+AyIecassFCpN&kvIP!#bL8D>xD0z}YSjRx*tl4WkP2x53orKVGLzQ1vg!eL}=$k2$j6-!m4(Qhh0r4Vo|}pY}~w^VF3+7TE`~WO|lf<zN`HC2u4C7LuZ?-4q7qXS#@k0YH{7h3l$cto<+;c;@B@5CUV&xj|5WFAUyPl?t?&GZu=gT?^x#V<sWm+I}V`SK9{yF42Y5yqc0(|LoOD6EMB&=&>wK2jghsWLrZYBwm*w?xxFfL4vIr{^NZ!`I|WG@EpUvl-c2$bxkgYw6eOYpsA5zM*;UiCaq<LREu&G$KqI*Eq>g==c4Jd54@v|rPo4t4d?$s8%sc+2@F!B#XNN+4h!e?TIQC~U}l5f`+W6&nn6c*4waw30%L^)CejE|sQ2&IDmNt*SeS6YhGujMe;(OX1d6NG9JL1Ix3M8El<7eCmJt-Ka;G%7Y5(2ilNX-mB&we6J_7jgA~fVvi(N=@NyXrO?rYfh8iANpSIvyJVYt0iVxCXF1j^@Q*O{l5gJ%NfwTXbl=}5cj_<>P<ZKwWuf;bp!SLM{Z39Nj|1hICL#=m8qI$d-KSj)=E;E=O5X-#kBTd<qAqEn#|B^|W@2e1fsg)pIC74m6edel%|o{(%C${*{sfR61Bq-cV>eI$bLxn*?SPV-GytM1!e+Tz;7H53u>DBTV9{MR<vJ2U-}KT#CgR{*zhR?$!T{;}^EK$6>pS1lr3IL60-NKT{_Z^2il&sCIhMZ-Y@5HO{C0RU90L12m1``85FX3%3bllOx*DGSgCm}x){4H;}k{<fT3qQaSD3cLZubfldt1P>U)eI7xRL*}C#OuJJW*DD1FT0hQR#(4nZR9$BuBa7W{&<QAz{T2Ja&SOtp`!u1Cm&~@PjRvDJ=O0UH<B`MyeyiAL*iORU6V~lE&X*2`W3UOKb+pvX2G~cX-xI5kx)Oiy<oJFAHa|dAQswmZM-=Ib?~$E9+LeZc_xIBJ;G4H*bE{}rFM7Zo<j8UFJGUunia(wy@B)ZtUpl|M?s=Dy^Aj5B{Z^OeyYs)<`3slhUgdR)Ea~1i|CK|<_1C?mH3O;u5wNzpHc?i}-CUPAy($aw+7S7Hr5-bnvcF8)z8?borJlrB3sQ>QpCv5i=v~gm4-?G@*U=FPeQ8;$>tFc7_Tqb?82rC8Z&rd35POLPD*X(euKkk#+|~;f9rds{Ci7C$uCCR7nn(AXaCc^L3)Sg>K%_FV-E*lC*Q}L{nK#6lx?{b5N3!Ww=`Xw_c!eHO4SBHnz~`|lGdue6R!RMM<_1?;dx$&MWyxgH&!8B&${V$K4el^JQO+dRZ$6C+#^CxbT4&D0oBk+2lX6ft1Eh3Zxulv6L8A!VuI1(uw55)h1b_5)`XNn2YkDwqg|N1Bn#V~h^nN&RTw_G(jhFcN5cdC@gL2Leb6(f*vHMU45&INZ8ONflUXh%qnM4iq56jF|fkWNoB=f>kQ;9l%JoQcRRZ`OTALSU|wez*0+OeE5NB-|jT{K#V-!OT(ruKlSnoS!hudxGSw4KYbFcU`3X^oo%Y{n(7&R^4i7AovcH^S&NNJ(*C#VT$x$7-zxaV4_vNx%8~H(Eq8Ah}`?VMP%Ujj!|8dAT?xI>CRo|G)8DNJN2P-ylx)BuFVDwy)scjfY1exIAV6&T{UC=PA{B9QY*PDnq=-Utj{1RiGnSji=k3$5FYOlo(LlM$misej+JE%&4@3d+uik>i37>*$E?osib=I&oiM@Mx9G`Cw5*^aB_b5WWlc2eZj6A>Q&ncik(ktlDy*F0x<RjPezyTW&75I7g~*hIWv}N(ZZJ0tpTGI*`nac=fa1$uX*RSfamE^iU$%({&Nx}E-z_(3%4<LVU1ykc}4<qGS`tf^5&uvSuNe0ks6LS;*9-Qnkj`taV4lR5J!&rx=Qsl8Y#AePpa3wOZ=B=>^Ggj)fqZz>0aDXtCGa^V%Jt6EuTxj+ar!!0%k?piA(ePJXyHRSCI|?K-qDyc&uX(%>oFsfQ^&k7ac~T;*79#i4U?`fDDRw;ezSvN4|Q7QARArpc5>!-s`;bo+mVo_%EMq4edO<H!$Lw5Dg?O#maHBc9^pbi@Qd%9CA(R9^QMX;$Ezahdo{m<Xx`*q;>DO0#gs;4Bj_%t_#4B#{ENmVG*>(eG}Uz(id$AczQ!8)>>up^%)hR`;$xpaHSh$#!-xTbnPiJm$|<cGk70w3xv882<$Tm{iNprICS-Ke}ioBDsi!?^=t8Gz^9e3c(N8l0z5v|jFpmN9a0V(zXO~h1#NtkI5Qq@t!UDIh18)&(mOiyA>fwEe_p<hAjGPB3$Xup+X`7i`ea&T0x*_OS!h?7$<g5Oal)_K3XYzcD(r;|zW@+9nJShYgI*BY-Y%63%%*TPip-Iyq3D<<etCk_qKs5{i(jP7A9^|tuMDZhXK(bHkWR%Rk>f=mk-IH8TGuS@|8mZl3kG_w<MgHVdS9P?k~r1hWghxl-4YP_JgtJgu_@Z$XwEVp3dLNm`>qfV=7V!Y*#mJB%J}@z#&QC|#7=_V)NM;u^Rc{Q0Wm5pbp-Un=)yp4iNNTd*)&03q>dbQnlkj%yHM$rqWig*R&NVhEiOH1cm`*<5ZQ5v1e+dg<N;?sQc4zNNSbJPc~|DkX+3FoEztH&<aD0^0%7KyV{mtSO^faiZn|CUIRlb9PWPDPHCL_GS<KxP8;HhAaLJmUUhbB~AhlH%B9LE_9*aKwX}r`_cjNQhlLwL&#zplEGxx4JffJPjX6%q^om!d5H2IU3==ql(3TzG^IKc0sC{nUpHA^c$=vD9_W(C!+&-KyXD8e2g<G?=)%p)R*vim@Rh?z`uR!wKz-yENP`vd2B&Vejs(wW9+0cyDDWC}f7pLf@ISn9`shV6pR`Aflp89UX79W#XZ-0+cFI{GZZ8tC1(wHhDewxb^{HYuJ)-aENU=k<$TQ`S=Aw_5+BZ_VN(!s0Fl?xb-xl0v193Twmo;4TA_qH?;mh{s``DHhHPl&b`Fu-3Do%dDIEo}ewuYR6upApKjOg3=-C>m*S0{({9REw~)NH%4_Rg)%G-amwKeJm?PUoQ{#D%kLLYkO#VT7hyx|mOZHZqkhS5dRvrI(Vl~(JwCnLPc`8~1oWs`CQ!&b`{%9(R$45@j#j)cVIy@a6G*I*QS^s$@@}tElxb^c*3qtGw-GGfut4^(-PgdG4{!eWBX*Ou{*ELTcpUxlapN#n+&e=?+K#a*02b~LEj4~C_>UxP%chXtl$!5=oa5n{s#7xPu*R}4&<GMqDn)iJuXLpY-II5GDM0q}W_+1iaNKXWw<gYqTX8<ngqp|@&{(WF!5mUPAW|QM4u~kD!#iHkQRYR|w=qjI6>Adz27nr2x7A`GEcFD}Q<^+VIzw^plW$NJns<ST19*hgJjOmon{d{JW+d=IF)F(nb>z2kkJyEBSStb@TZeRaNWNKG>1R<0z(;Fs)rS9L5s?M0-S|dx%7`YVwjdN9@rCw2s3cs@6mw;55V%2df<-*At(;JhAab4onptGXr?mswxlr>AXoBL{QMcY*jKqPiU<&<*9kUI2r%U2zt|XmA{jgX2I@{!#c$0P#K=@rtO->?bPz?V^ePi2nWJ_vv2S0##>yS?PbS@sbMmmX*&NH=weX+G5?iN+3Qj`K3l6;5>A|ytgr%dgCr$>!EYRC<V&LA<P4Ej;o;oA@^5DtsE%7kgN=_ePcq^SCtZ?8xp`Bv+CLQytmn)!u4vP+445y}F%0Oig+3d_Dd<jM9{o`tK>nL41)BkCrf!RLE>2U|??Bbp;5&(Z*4WXWC#ar{+$j$=p`oKSGj<IpOppwbi3bb3p)K2xprqc_4?k3`~hb#_owmA8kxl{oLR5PUx4=AjaqZ<@Qk=3`|jcmj3Db#MKcsBx~DxblEIE|vL*OGmV|N5ir`EPw3CnBS810IO`?F+y~Lhk|-53uD+tC0{Jxt7y#?&ywWpfDQ<T>)pXYB0~mitXE!$#pj<3Lm_v(f1O$vc{9l^m7v!X*^v}#+C0onW{JLDq^Ahbr@0Q}UR>bRUtlA8M^nPKGqBN3ZCrjokh;Yn@m2O9u|;3%@tt_vU^GH{rcxt;uatr~mysq08(u-fLl^$y>%(r9%_}#fpd^UgGGkErcH9_o9YrvAc-*rD`Mat9b2OOvH}z;K8Bu#aOtLW}QupCrT1I#wZdCl<Z<t{z2Pk199np|ANw&_z!6>+vuN8WQZ=?vT0=zpsx&?0^9?9z{;~g+IIAYBPu@<I`3tB0oLaJcVxQ?etZ!!0F%K;QJ%0o-)I3juc%JGjk9r}V3YH{&C?=FK^+ANQ<RvVZoa(C_Y_sZFjiM@VOadyg@#ih{5SJ4KI5e<bqY(`ilCeVlFHA^J`IfT$jUncM8g(mR96amshrs_0i=)R5_w4+=n7JFl+Fs3vrjVHD`ZWNJVfLV!r-4NrqtQFK`F)!tad&ue#PJpE_FjA<n(9Xx=^8?iaKDeM4P)OK*dsx|A`~gX{*$Wy(Eoq7$$2)5bXl>nIB=dH=26FhF)`ki!Oc6;fi7~MUW_vL=+%$Us7L$;M!pO&%C<SmBvk!ODexX?>T&1+RYr`&EL3l(DH5^5EY>_-i+t{)==(6Uh_2Zc)guKgI<VgZ=HDJ{+${$D}DFJGuH7<bDSy5fCRKX?)+Pe&Vxzp9{vzx*%A>(uK*ks{qenP;6`IaP|hkYYf`NFNlAu&G+)l$K*fQ<^2ilICA`Cbg_rS6~V_pfvlj$V%E&_K}BG+R{y41gYX+odDI;RE7o^|b8WwR^7X4T;JOE`Abxn0Igje8}01etV!qHgZpI3YDrMfvQ|l2swGEoNYQ6bmGETE0^^w$U9(kvZxagR6vp3Cx{rIDBeTKlkg0hJ?0o@$&T43QGFb!ZT8KuA<JyH-TB`icStH-=!f#EC8ML6W~KbAfFO7cFuDb<FX36m>oo2$9c0|Gp-=ZJiyw?nPQA<Y&{%yoE6iQuo;at(LX{fSt^W;ERzzUTf`?9?%`3xM=3tOJkj<qgCnue29tEg-LlUYYj5xv(Qc@IB-dka91REy73F3i1#&BX#bM}38i5dw90s>L`H(2hWACypD(JAdCTxq2<$pi{ZWrW+}q~Dp4V~Xc76e=F^I`(f7ajN`QWs%oeTb?5>xzr-lceIQ$jrhN??hQyNo*WMeK=D~)sq%YbkDwFukP}kp{5!i%TcqN<ZWUMp(K|<M&3gTISuV&JJG6gsF(R($U<y6z>KJCr|I4ZZZp~iT>K?D(f%nP&VShYo=uFR{3{hy8Z@VQa;jp=5ChX^d*e6T(v=IxO45&&26@uCehA1Fl`Axs~JXAha$eY2s?7BruJq8`2TI*$8V+fcEGtv{T(PFGAdg!5r)nGUAa$sj|>8PN<vPTl6@1F8l#R3>lL?hsDCPC9BrlSx;WpX4Jev3fnd!BEMA_TDY%SkLXM}j6#LA1N5XQuzyGcYcZFob|IszOQ7mzSC+*wxDsgs?>vh%Km~k-W)km~bEQdgCFW+xyb>?4BT*b%=ZH73_3tE_psmTayP`DYQoCL2`6iOu-xeS>m;DOkx1v#fF>rTsAp#bmjr9^YaXDW(cqhSiV2C1b&%$OlM{Lgs-qR-Ram<1e_E#U^8DnIp>$j-3nd+It*)-3r9f_M=%Y+vU}16s*B;E_gSsoFb9|Tr-9#0_$;Oe;Awz!9X~wKFkqBW3!WZ;jDS~$|Aw0*c0dy2V@c^fp*YwQ)vcaYDu`tLl`(259+t{m-x!Pc`?)CWqV?n?bOu-zXmC7@?&`x8Yt*bWNupLLzR!CEk{GD_fMSCAj8Qgy#{s|)+Relb_&(-t)RH_TUK|>~i7aW8er_vQ<SQj1mkSfXXDG*R-wqir3w1L$YFvA#xiBlSczloD6=M-NN@>8%UIxKHw@0m^{75p`)wbFdDX`;&ospqxG5S}}akHU!T>l4i_lL#pqP}tje;j8(AopC=6s1zd-cXMAg`Wh_XFbKsPyTks5@^V=2H}7QaC-)%^?!}#s}^vS8~W24o}3;)&^q|Y$DNdn+!{b^cxT{9O2w^u(N4w7QzP5&ib&}4;<9|1)zRf+M@}!a%_3?z3Ep)l`^dZ>X&i|j7~c&u1wjc5Y-lJgx=W~;`(u$e!2kJ=fNh)wqn`!sT@>}5U$`)rQE!{AFj=i0E7eA>W>{Gfg46&x&Eb&%HS}h{Vp#=Ob|mg3g^Joj1!_gHpt=N20rXKEu(^bJnR3NGf+O}1|D2d#qH)lOr@nhDO{LJDt?LHBvz0<WSK9I@dg=j!Ogw5iH1{|R(TUVA_{E8}nduZseold69O-Wr?xdr`rt1>(gxzkgje#e#CD4hlLV0SwmWFZm>_intyb3ZQ%qd)DJHaBRU1q&{jfiP`0#X`!ZLUv69!HU|(+O3wbi{|ZV!~^ZOIpw=Q7BIE7|Sq8IK_7Y{pdQ-dE7%faDx)5zIbc&LF-gem2Gq5BL*i?@yAN<crpQ0S<lU8;0#^j1yVO6vW&jKQgZkDrM}g`StD*xU_$U;L!NkC6{SfK<O4k(btC`UpgHrx+GT^l$~d#+@GHt}mWPDnl{x8wtrGKOVl+e<AOMu=gh(+RmI#HI$qj_{s}F`CzQYM(u~>4z4K*N78mDzlfRo9@#O>e1y(hyV4H-{mBUNXEoKeym2x%Abn8ZWIBUqQl-7X^saaKXv#@OA*_zUq*Izm&h%MoW7qJTfb4lmQWgs^L#e1r-pZZHFmv+3;|nrSB^i!i*nCopT-VFvR8a&lsQblAKLp}+#EBlJZ5QOtW+SQjk!SM1Z)lC|x8x4MSd{U^}h&`0pKHXz9V%DG>L+~*1JzT~aYH;1fK{x%{7&`{CIKK={UywA8#O^^^kX1ZA^0T!Zg>2m78vlx|KM;118e@iOXLJHlk7Jrd(VOTH&?=dQNZq?A#l@rjGjZsoC?W2o>i~*_ZC|!HZCn`MP;{hA6NBq<xW6hH!nCRl%Y6Me`=$H?$X*5NgC6e$m(Z#JU6rp{0>Hf2rz$F1-NlgaQxJx`k_Ypy#mIMLP%m&tQ>Npf>VpYj*J^2qCPBpgxYR*JNwd$jqF2NPb6;h-VCj3ilo|94fl+or-h=Z=~g~M6S*$sR=q+)y=*r!4k3l2?(@ZD6%zH_OtS-xKR68tuOLBp4jQHlY`r;e9)aHD0C$I?PBxd5$Q1yP&h+6RUy!)Ar&;^C?5;Kp=wa#9>ybQAqETCHR=t}MLY?1XKFn1<PJp#=<0j%Jd}2)NZk@}B~#PI&|S)pkuSi~B@|dUNzpF4){+ekjc5@qu{cP1#R{pktSBVBGaGTUxw}W}<bC9zcQl-5`HWz@rm!8|Wulwnp{9utv>=L@OZTO>L;b|AZ{f+&gHRTtAy8v|r8HNK33eni&9?xXd6LuE+&jRz>VGOVQXye=%u#VW?S3lZ_S4r{Z7Jfg-uj#6d^<^bV$Pl+q0V5%nlvX}K&KV|0%tgPAr-ZXy3QR157>!8mrl>HZ%qItHS%_DKhvB^*A$v&dCP;3t_4Tj{Y|Em!73^Y-}OY9^$b>Bkef3=4ExtJf-Ws!k*o!w<8b>r*Qw#DogxOg0<+(dj{S>w0b&ef6$!ESkkwE(_OXU2ahIzMD@*_Pph8(o1=8d&a1Ip15p&6lr+5f$9I{%tyHP^DL)}7sW}pB+8WZrM2tB!PJl6#FQayYSiq^k>iZe4&Bl?M=+T==W+CX3fy>lBL)%`FsuI<3|;%H)?*{;65Ui37BLHu<Ggw>YrQpUuwfKghsH@VT#oj5nZW;V?i2*U((-`ueY5QZ<#NUR#t<Wnxx>R$p;svfC<A$IE}MfB?I3B#ReEm7F|W_fdBp~kPWYc{xbs;2mIJhLO87ps#If@1%kmYTPujV;W8%;`szGP~hovKN95I_+IvcsM5<!f9r!Or|vkCbokT+~uPV{+Gu40GZEND{jW=fo!?>p)oI~%lOPmng4f{8;L7Z5!F974jvw%NDMzPb51xS2nAM3@k@Sv?i4op8f-K{}<Wfn18xGS9{NJ4Xl`e`+>@1nPo~cBIKeLBvOa8Z$yVhWN0x!OVz0fO_{+G8h{E=PuK+11H#OHW&^YT0qBpA-FtC9(~ggA<{x{T=8$6^k(|=@?2}cjIyrh$z+8UM)o!QjQKyJyuC!fxX*e-44iN>8bbX<dr`&dhah}#pIJjH+TS8R9`M^$A#JTHp^R-C%t0VqV;05f7tK?-^ZbCTE=I8@*DCG?sE;$&5^rWXQQm`XrajB#`p3J#4z|aactfBf7kOhl!sLb3vF<HW?Bg4$JKh%BSO6~=P<Dkh#v8UVnnEdE*2e)aT#Kh@gAXi4CLAlrNYY8Re~r3oM|fHox@i#v^6{P3u*kO9sEdA%0L~XgQU?}}g9GI#5Xx|SEP~!m=r2I+>Yw7%^M@&ZSLvQ*DVYqQjQ&h@c|xnv%WB4g&iLjlhERx0gQFNESm0S4<mp)R>kfh=cO0ckc9+?>O))WoW!t1z@VLS8#>vrs`m5ygs8q>OUxB*OyJ5l5m5Ky7e>N1P`{v&q=vz?D#Hjc^J+Bo-LMNY3fZ~hCG5$<mjT%5aNT%Y+kLX~3VS?5$VcbY>jXn10@wf)DEsR<c+-9^Q(gnD$nnX*rBY%LnM7iO08XHr={@T>Ol~0&lB6D9Fg9SF0<W1@qAXv-e9omV|@Coin*Ox7ZNBQjd(6qN~${Eeu)n+5~>}=se2NhQ`#<@Zq$1-d0rC)(Ma@G)Imj>aJV!1ChPvKk=i57!u(1rwmL!X5+Is=V$D%{!WUc=~l5K35q&CxuuAU{)uS3;o(u)VO@eEr#8)$oed_z0wB^(aeB`5ufoUC1}eaUJicwK&rKNY>3TzAcyYu48Y>!MgmtFON`9ayoC+8wdVFRtI%olUe`lDp*TKhn-T5;ebS_KrD>1GH@P4TjdlBuRWqQsj5Y?j2zIu@ShZ_WG}7YcUAH)&`bkAN?^>k+&XsdR=a!7=g`7DSNvIBFz}DxN4|~ll^OoWmK3qrfzZctKGfhpDe~Ls(T#-u6>p|@Gm`Vne#Ol`cRo`T5h7c@JAoGGwX<#HvtKOXKXws*c`ysz10B0p=37vEDwG(gsm9FURyOPPBw`O_V5<h}z5BY=1vUVH!$#Z%C7AOfVX~25<yqIcWoK>xEFo|^s#|oAp!v*wL5DT9E9MXyv>=tBka&z0lot&<vC<^m_H)8i?8{`L(FFz6z&1hfIPIH3H1J-*6MboZ1r@(ffZGK~&m(wo*8ifDJ<fcEa-QBT5IrdQNu#QB8MKVu>^B69<}?IFWA!^^TUQ-*tEWsz<Fy@F<4r;`7CF9ymvbzJDyd7^bHXR|H}Y)JDeN(z?nU=~rGwqz^m(?Mk6U`s5{9^jvKUNZOG3Vja`2U^3XHQ;@$)RCE?}aiq?af;N8oZZ@vmpINveyJr6OfAE6Wfns~^4H<_L{I@M9o#C>mf^tA*tl83Cm*V%i-pBYahGkJiN7jJP`69;oL&0vT!r*r1r}(B-9{C5Pr~IZaX&)U5Rwq}@)HTS3h{@tJLY%gRzij1eH_Bo<3sh(>rp_+9L?i$B+AIz0nkl}BKJHjW+?-`Ka8;l4_UL|jn?7LKeEt9LaS9tJtuYU{7XZ@wuOOxM!hp1~og6B=+!bx0;WM(1r&$IQLNGI=giHB)zCoCAI+fjZyfY#_Mng@ut2VXF8dalKzX5Xvt*WeJ{tjpwlia9YFNpZyFOUetnGR0%J}xj3@K!a;^ci`S5M`@nJESIXG+I;$aNrtA@vZr|r7U}0<jepO01#Ng9R;)RzmGL6WaBB)|rP5y@4@uqb<j@KwIpv>QsyJn5==!tAX-~#0j7!V6{!_so+^;V(}AruXMI(gK?UU{jpGO*zG?2fMF^nNO(-cl1L+7F?k6pl<uU?y-ThEdcOh()dZ5oA&CRRit$JstxqqT3o~erKzAQF=8uYSo07eBMuWkMu(*=Nz+ZE9$*}eQXV4gCI7r2XXX&X#_i_Lu4vJ6VoPWH0qs$(y#OYSK&-j*f-Y*KGr_Cb82E=Ls>IF86uBecRcW!iePkayq_TO^U}+C1KU{^69LE?cdMkE8-Gw@FJSl3ux^T1h4x1i(%0s`p(QeT)NiM_trJqyKLXh#d9$Lr<)nQ|j&MYcxkDmoeg&#n_n%g|$j@{K9FR%6edW5<{PDW2?Est5x{7=6Irj~6{EM+ryZ~t`f@o?kr^`CXgH{&$`+#UQxUay$cO4s8M95OiN2Fy)(WBq&bSB$H<P^bmFs8rD%WocV$gyWHI8U-Sh4>?mhlkdhaJYf!j2wPl6mWz&_YG9q)RJ0*1tyniO?)CMUtH)_ECoWq^;j5%<o(1G&GRA|3EbtLnPGA8!az8&Lrh3Fu9DzkyN7S(uhfjISpyeAQ%nITpb?^?qS#@6h5Df{;bs}kzN!aas+K|<XlP~{zEYTm<~XyUhL{Wga_#jmcyAt&n!c|SBS6P?!;@$hLmN8>DcZqqK`Kw&A1;KsQBb&Gzf3hi2_MccYD#HXj*3yjq{=mvrtJN+HaBz~uD|Axjcgq)&&97uj&6Dp_YTeKDJkZInTwJUlSj4)kvV@gyLAxcReA%Jn{!H#>7s<r@KGmGGXg(dUKbW(jW#Ul3shJvKWxJUjxL^tNhM8MAR=DE)jt!&x$JRjCLkpeBo-A(_g$UN#>{G31Z*yLs3rnHWoXOe8~mHPb@-{LN)a!tL%Mv=1a>J{uk9#o6{H46mLm)}3AAoxP>JFSh*jPjOcHlV9?(|_BPbR^pXR}ivd*F@u56Pv0-pt9xg(xzx(9j*mAp&=&wJ^S!@qlUcc!Ylhosu^wQ=Xg$2gHju8*-mvE9QZUNZZq%xXHHk<}r+fZAD8IE;X|p9zRL@RL(UDw%xgtlLtolTDi1n}*KnWA&v>=Xfy?(J3)fF;}|s9ynngyK3eztkDto6YHhPmYL8DYHaAMqcLh~h|co^iOr`;{bh2GHN99sjRWuLf4YuM1JUVeNVwK2P#MtQ6v>f_e1`W!k->Bso97e2#IUU?dfLHk-!|3dMIi|46HO4%(98w#kUtfKjV1z)H!0h+HKFv$rtm@{U^q7dXT?*kBvNj@7FLD^U<&F(J1Km*ccTbtj~@!!V<O2#ocUvvOi%A;smH<1E<OAb$#MLV{=jsw$^44{dep&A{U{C`zz(gBb`T!t!x0a8D-#HtTkX%V%3{{d%l%><I#&<?1G7^<t@K$HjfEEO^M#-vquVG;1l+ACM(2qnZkF*f0nw#7%5JvosvgL7b+c1P#sxQMd3<R!+8jl@ggIznQ3e}Pr~2mq*c&wyR<*#1iunVIOT;PGui%+RdqUi|IU!6;FoR*~Prm{|<Or2?WWpXc)>!;U41{4rRSg40p_o7rfLBwGD&jVtXV@P0>T#0iz}5anLFK%0xx7%O)Kq}LaQd(EU{u3Yrbb@vsRq&q7&KG;Ck!_^xXx@@E=SHi=>_x{7OQ+wN-fR_bEGa(%c1j57<y|IJr~fo;>0E<9Sxr?lFnHQP1q(LP1w*=cgP5n!B7jHch^beT(U+7jBZ->l_yWow-rH~M*Jv!dH*&E3zLQsO_Vb9_nKQ{-+<!jN%-5oplB?fgh>>GQko*YN}JkdtVHC9!d4~v*6LCMG8U~f)n~mNAM9*CcaQtoV=Oo=%QgA<W0TRXvwxqM)YxX6{5ZE?$O&f_yJa71tVfmfP!90it_v=^CF64VoH4Y57;3Zd%J9Gqp)k(O?5H?UxziG%oV&$8IBGFX+z!|R>%f+Q5`hadE(U|yi5+B{;6+6mA)=7^xPZ|@rizKU5Hk#WE1UOcQrcg;r+21)<~poVzTW_(8oy!uu5E7F-0a4s^)M~BOH*APi=X{_JV@4%6q(wp>(EJ<49U-OR98z22iYNT!LOd*16n9O3GZ=A@ZXmkfc#-s0~*suV$LNlY7MSq95$EzL4|B=m2+DkjXO=$yM<F-+T`B$#PJWG@KQEU@@q<?WfW@(>h$}%H8ma^mGoRO5*sAy-uKZeO06?rr*)4i6ns(>JOjoTa9&AZFr=2@p2dx&ZK1!ckBCAHtuWoi)I@6>=#vLIwqTbN2Qgr$`#Ctm8_v>_EWmA>8Ek$HBbl&=I#Md4<%E2)x!0D%rgP@W$9`Uz`(1D*N&u6_JWPrA^CbhKWdF>7xAOvZcr9pdcbCOxDo5!X8Zqd=;_3h_J}=0o7!#o4NPLA23*&7ZXpD_R6K@O-ze&DvG2$KPx&J4_(tGHP;9t#;k&TjOVzc@PQKcY3Dr>naJZT}IdAWby42D$Ae;h6sJSELwBT%*qvEjDFB%PxE=VyB!AEWV0ph)-Qbpz3fuoOd1>gJ~T6d2D@m*7)Y9)-~$%R_M@247JS)7qvn9A-Fnl+ncK7)E6(HKlO+<uOyA*69O)v(|Eqi}=|Lf}@m5L`SZnDZ-=1$!AFqZDf;r`s{Oaz=!}p-?5yA(;D(l*pu44&u44<>KTs!6Nat*jE<d!r>H*k*df)yx$}JB9a{M@w6yrS^s;CmEf!R=NHRi!A#y6R@G&JxYIZOVv-6;ZX$>t!8wdG^a1n_L=uqX%l<E)!#fH(Mt?+q?eRXrk)Z7%-XO6{46JboA;oysAsdNW#-&mV*=|Z~k9wvkUHnOD5yO4e!O#X_jQU8ih3NMRT2you$RV%=hkM3syssQIM9&8;_u(Fl4Et4=z8iZ;rtfh)#_>90LLk{cH9|-d~zZZ>9u<V{B;v=7wuH5yFQr{vpU8p+FIS{Y(*7#)MDd|l{Q{pj`WssS}eC}O6gqXszpA-M&mFS`<haC#G`>J3khXtFHb|sLfP)-8sDq(pFsIL%0G~uzAbiGK0$MwXFz->m|T6sr9Y8`szc+v|EsX?n#ebIhcE7T*Pnl!bDkm*mml9(9!bb`2r@Z3r4dp1;=dSt;VFM}2bJ8fUeV0M${r@~{K^{7@!!HqZH2yzw*67(zW&m$QW5=az>juX(~;SJD0AJ=_*nm_i%?0(__Vpma4{<V2cMN`$e&Su;h=t=38x40<AXlPM|^L6x%$uJ*kN7K^2N=p#>5PC<VLXy-I6+xgLf&3C^2U(7$U4oNg2nC?t>Hv&6BP9A!R49|WC8_xt!+bA~;94<}jucqUca`#LXb=USLFQ)9iksp>UgGqVhNB*(ee#R^t|th`?M)<}+Fh${;vQ0APlGZ}z;`S<hXVe?oxIr$#(Bx_GOb(4cmNyY$^Gk%!J1p5A>)&%YYzf5<(3p*t&vZ~h5{t>oDFDJK+o)O8np%fTf*CnTag-OD;``c^~)jO`P(eE)@cT9O7_0%eeM#<5>l>=B&7eSCZ(#HdlqG^YPriLkw4-jLg&q%?%TOOeX-+j-PJtTG0kI9_2g+ljTIkIbhuZfDm`Y)fEN*QWbuhc_S`>o_jWo~rxK$_Oe2CTkzcVy4RAN0BjOyGX}?r>I+aA+)iFxTN!1|=Izo?&W04k1R6FLUO+ogVjV1sxeF!15y`j()g7h$-ZGu%TBdr)DC{|ckt)i0{&!Yt+b?G&^+VtZ)2RNB9nUq_{MM>G<Q?2p;0>rOPPy25XfBCnHI<hEhcmBTbd>cpK8B~Wv8(58>o^Dd>`Nb-1p=X4`uH>aeopXpARY4Cuh^Z6a8{n#Jv9{tLONN%S;L2<aNJUIf(iZInE9-juU58lH#yV8L+t}79mVVmWKoGTbUd)D%KJ~wG7>!PZz-}PsynR!6e2_&YYSNK^m|A*^D-xCU$5lpgs-Pp@jxB#lEXpG@OI+2f2WuPrg-v}CNJCJ@FbuMBgY=llkQs1Xs}gLA00uLfC-Bm?0bt*4(JOqzFaea?TLZkRRf@vuExB@MBoYz{^x;ip^JqdtlmL+cmH-|JvSIrhgggu;QZ2c-lig6}ak~>uM6HyiK^1j1&X_VZ);4vk8Jl}gLRp7N(=^LXDr;hkj?-u&A{K%_>y$cW0-g+~AfP$S)2Um>9iwtGOO|C-lzn(q+TAGsA8fMG;U)=L^5k7CWp{>F)X4pXyci~N{-*h+%BvuW4duo#413;)$yrq-HqfyORwfwp=M!437t_V&(GZEOa~d8F(ZT~tVRB0}tZ{Ihu^tYZL7k2u7ISvQ9F7CnL@pML1+&xzV_6Dwv5+dxU?@t{G;QLIML;pJQQ}N!Ybdj|0>Dvu`2WQxmtGtxQ|KM}O-i!Y(K^Q(vd^-Dkm{t|zH*jI-5a4Zydu-}zW5^5rM|$QQUrtP`!xdH5{#F@^Ung1_MH9jugCJA`kazp)FZc?{XqdAwpFkwhl-inwz{o2HU2dDdpfso+X9AdN3H;KaZ6DUmJ>}8vPg!i%vBY1S*}VZ$|!<;L>c*Hii}3td*7bt)ksw(vdJ}{04MnXCz%$+$9XakB0YM=V&c76u?XpaAap>YSem9P(GmdAcHul*E2yG!h$==7F7y^QGAo)`0Udv@>;I|C2pz_EDP!~qJ9d<>;hgb$hY~t{*wCfN2<6A8PtNz$p<hm$KIk*X8R5s5lfwD0+pmj?eoZ+T5QVWjuR|%CW2JP;bnk%ME9blVU-ssM5F^R?bpF*bp`_H^FG~O6j4xgk)BaxVkiGmnWP8pFDN6X}?5p_&h5fuk+rCv&Xg9ZF;Xwx((R;s`lKG-oaOh6Bp*3246u0X>nail){K&9^8O8jLQ7p7?foZBlB^Y5}aqQzxA5p|D#PM5ojwy2A>tlQxd&z%CK!4#t(dBopN3MUXeb%v;on9QFXdk-yr;OxmXBT-&A(kRF@qcm1AozcSj4?NIPQoP82s^P3UFLpB6xs{&eW!-h{B@)`k+EaayhbUJcz>bDUugrCm1S-Wd{6%a<yYFTaAX-s0~5lfI3ouObeQCyD@wrHhELCIsNfM_TjQ?KrP8Sn(6o;1x2>;?kh%`v7eTB&^Jd*GPBz0(U>>N-mDS*1-{vT{c_7&!75j|5&y?tSJQZUKodw{<2K&BtO2VdURN@&euBLFrnW;TpYT_GdYQVy>Fs7&0`3j}W`d&GT<l@3Bi=AFF2=DS<>gSmo$iunx&Rup*)TJp!MDU`OB-X4c&s01F4&zO)x4f{~)RYGfnrh-jISPA&m6*4K!jeXu9j6qBdp549<(2stq<qp+fxe@=f@-DEPE)^-c`oHW(`S2T&{@W$49F2R${ptZIE{ETXFXPk14=x1tJl8f*;E&K`9(P5sW>47I?=3k>mUJ7V3=Zf%w(lu#fXUx3=FTdMRj>2ClHQBYpT+xsE~HE914%125wxA$?%cTNk}SdC-!br=F+(++1|w(qhOu+h%`!6(t|U+tiBKp^V!=*VW#a`_L1iD@Ai#SI>)6$Upf15JhWf-Y~$bn!w;-iS3?3e10E=8ze?P4$~IE!-xQ}r97b)7m_)TN+))VgCeZ*zm%m#n&&$I&F9ku}@hQk``DTkS6}1|Q4^o)S(ga-$ETanyr3qekHMof!Jhx%Zn$OHtQ&s*?0B&D{MNv#-Ee|}OfLCB{5Mf0e^M}E9+pP`*s+#R&+LS!61^>^9z?RYs;+zI@S_7CGq9N2Yro<>B4F@%Nl!!MUwbCt;bkWWnO1P^&00`aNf0YQ6h-#S7$f;VL7pTPeISzYbvnIa+^9F-7Psv<%HzWXvp=8(qFbBP58v^!PP9wf{*7_cJRBKSw9#erJf7l9|Q>(`n97$a;XydEq36ABt=YHO)CXX{qxDB6Tbe&jL71ycG5`#@v>1+C4HG8xX-+pOZlg#fwMUYh!A`th{@#vek4_HPqSx^HUKuFf_yrQe6?he-?wHo}u5hotg)ALOOQ$h--A=(|O>now#pY^94*cODO+}?Ra9o;zCkZ?JQn^5XF=V>S6`0ECDJ4&)~!}Z2JUj_mSnIm0PPJtEI29O@WGSC7_tx5E^TG)CidiM)VF}6X55oFfWbE2Ya!n$;lFbe2aOplX(9G?c3H}eMaDmR@V+hHo~F%*ayNt|@UWqs!+ISv*sO~!*ph{=Ih<Rb*=Vi%bK27?NS7lin&A>=*blzjFE?$g67wuF*_RoNwD!eOcJe%d7xNHMceE3^Nm6=vWxk)F{c>k6J|SA2lq)nm@vp3=VsqOfa^ovsyi%Q}ZqM8Bq=egLLyDn7}Gq3323s_HC>_m4r&Ku2m{fi+Ijo<U{AoXT2-?AFn(!v#)Jg5&amh^Il@tY(I}ps6swHNoP~crtyS1iqjQmcqo?;9BI41rYp$W14`y%oOf%i*dP?ltyhWG-`-gh^^@;gH%C~{jl~d49OaSWId3T*y<VnxY#Ce8rT8y*c$U0TH&*vzE-^aMny^v@w|5|iiSFKi!4iho!u;4+fV6V1tZz)=hj9YtV5Nk^HqCZ6SP}J!S_aKt5E@P3EM{!gs{UeT+WN*gkBIPKURNNAum}eI(MGN4(ELphW7^?k8Y7b>$Z->G=vXpMPbg72xnUH{mv7l$GZ~_OA%n0HcxnVHT=js;oUATHiZaXXe@ar#EIB$aAp(cT>BIg(M(P~Ah&X5COBSHxbj#&Ax!o!vb|mKoMe4swarcInd)~gH>sjuvky770Cz91q<JE8h8&rOY*l1}sC|<ev|bjyWvUH*^9&MQMZ#7@dGX&>t?JfDMpab-p{jx{!=QY`_Fd;eg^zKhwl`;090nKbedLM=T5qocLecoP{7fbyxAMldj_-VuoRufUfsG_qUwmswD3s#AeCP1D9+ZI05!)odkKmHiUbP`iD@bYGC0l`l>Alx0_oep3;&!e^aj@>DOSW>{QqO>qfTXrqGju)4sEpuLRj}rB&zFT)R&}!8x2Gy|$3VKi6|ac@-6PLMr;o_{?WwT1r~=7nT6rVtF7K0Hf>#xYh1y!Lk9M4-HFMK1*hOazY*Hs<)E4#BQ$fgKu)E~l2sx>#qhcyZDj=p2rNvtSos(?Yu0u-A>O1Hal?ZLp){U1}qpQs^uN~Q*6`B9-@$BK7CHbw`H6vb6_aV#(msOjRSO%xfAA3J!4TUbhX^Np2xkPW;2nbJLVHn^3E0|vARcK;1l->-SgLinbB_QUHg2)?0=r;%lYwPou@xg8&RmfgFPqtoDXB927HyL<jqGZ&0@Qn%Prq+qD44g%faBC}u?KXoOL@oep2U@~P=IaNq0ZDsHL0bx*mi6d;SP(b#Sxj+TVW%Kee`lNeSaGXHMAX{N4_il`R%LJSSv?5{`}|o8=~ra#7=1%GO5`Mzxw4;T8CVY`*dVB<3XmE&Rh4=Uca<~wD>fo5pz=rb>^b`m#A0&{pjTuNPEAXJAr0N&;)zRRO{n-um36l!wice&fq4Q~tcMt3W2piv()6?K8zq-`fdT+`+jY9M_O6&>m&@vcYZ>2n!;sy%+;<jSnc~-(;xc(eC3Z4C@^|rfu1a*??I#kRBcc-5o4rhsg^^w0&O?@~2Z~m*jp<F`!9Eb+@PI3ST>u_x(d*YH6=9H@dnTiUOrqU*posH+%pWCWSNWYrdosuu8f7Adgvs4w3oLUY9!IGf4)HiW4SqS`0$9yzV9KhCejpFPZ9Ckq93;K~vCd!>;gb=A#JUR$!#P4=<uhYV9T_UYadXkHCI+-rTzqlcCvkGnf>#|C#ndfLU<K+7WEX5s4FO(LKLBuAje`j-Oh{(fTC=_;3j9|CEDkY;YyT$}(*QY2yZN%nc-tz)k9Y!0CXW6iPT15gQ6kr?%3QyWZw4HV$(i?62V!z5(`)fjeLH8bF0~hD1gLiL*}Omzw*z3D4J>?Q8Q@RlUcg`?y-I$WlFB4pCsiL;diFze#t%z*ccNl);OY1|^Lv2J@DK$J=Kq^~A<9(4fX?5O(n!`E3c@v704xB%Vq6f+fKn8TA`{%&T#+kQv<#*mZB?L98A!9kRvpO1HroaxyS3%-y1ArZ8=!Bj7KaNbtAvZOIA~6FG$skPm>!QZ&I|sKl%b+q@y)LlNBV(6;-V2`h7*(2n@$mH^_}4@(eT>EP41F<1I~5;>5yTQ<E(!cT)<p=8X7_i)l_(=N350MRN{bo>}+0%y54>79$&@=aa0n==fVxMHyyZyc~`g|7G2k%1gY?%6C&JlFyZmojWh9i9^}qLWSTZ!o@~*vlvP1v6hpKC)>J0IYvi>FjG`g<)Y_^Au;|IFxs$)zDKk%e@E>x`TNNLic11Mt)<bw71p}#*hD&30Lt-A6Tv_sD!H^AVM=I#uLF*%N$;mDuTwNVmlY~qs_m_{QpC$$E@T`O@PFu)ND<K9Kj}#=9DsDOM^2U=tT-y>MhpljOCnh804NQk>WV2*ZfrowR6qYF7-@n9f#Su+M*l;G?1`R1}IH4(3#5_PZK?jPwXgn$mVre;HoQt_!F@2dp=D&Ao_1XWFI`J%U4UAVPKGRG$tH}aKZ;Z|BYRz}8uc&byXAHKVX|GP;C`3Wtj0~IP*VYi6Gr9+Okplr2fGG`c{e-@lFYwpe8Zf;z3^n@^OidvTyhf<2)|4oj@kGcrpkcmCi6a}^>rM>20+z9vrDI;pY}B+y;%rD@vm)h*)D0UP6uHUcR3@wb+#Z{qSz_JOr)?$)G#I$eN@ZL+o9L$cB39AsZJzEd7>OuS2Ik9d6fwPfaC+wNEFGVGy*r|)&%@2Rekc8tfW%x@g&piL^mLgr8z&V4GbQItC~VF#SC9Q~+D6A|kNWUNeG4H;3XGnN9}^G`>NzSfxjrKW*rA{S$)JF}1d34BR%v@3qej^7aulNj1Kru1z*+4@0FCWzAZN>)1zSzLj5ZlKb2k@u;fg#HERk8CV%{>p)3_J2JiHBK;%kSTPDE&w#zb~$!%X)#06z1dgbhjNirj5}p(WODmOP36_Zh?Wz5F)>Q<|}}c!f}JAw|LZ_xD)jNgQAUGW6CU;Dj54;wUW)OcstmDF{fi^<0+OsMFDYoDBdO$)17~>0fDJ_eS$r;Rq;_WGO@-j)wMf<2vQ=mWtOSBwFOTND4N&=p~+;Kj`c6BAG9|Abisq@r*cev3Q&*Cx1G!c+5_cqUYZvg;e3~`^*m%fmyQ~ea|r^Dh)Azz17=JB-*uro~mH&_0%=N(go0HL<nC5v;Znd_ObNujdo=~Zeq1l4ix>mm;=9NCS9vh;|oF*gHBs6Dxf|Z`sBbx=LiMztWBKD;t|@*Nl-Hn@bKX(C`jkCLm52B%p4Kg$ZlAP1LnwxI!Sv-B`QyuD~V#g6g{g|2yB^ETV)pNkKB2<yJivtA<Eqe5aiZr&_u?S`i{~zp);W5$3E!d;p6;0=ES-961Qw1k9+-!bCA%^DoBGL(<WCzRMM_AWH6Mx4H5kLaQC7YGp_u~Q|`Q4SH90~WhzGa+Yl^5YQe#kBwEO!4jG*@yYa6E%S=EWMIn14!PQ>@R7Iuxd;5M$Z+uAR$m}L5;L=7*UwO4A{79Y@^df>TxyvZ2^`ebRGZNyaNd$?FGaRw6p2oGcmCvkvMo1KWD5DCn9T|z%Na)&e0L=wlJt--&nxrtb2Q9DSx`rs7()EZRdj+G1FbiTV5enJQ%;Fa3y-J{vsH*JQ3R-`BxSm}n9|0820J_vr7#)C13c~>aFx=Zk1P#`DIPmBrrA#TML~1vf0R{qz0et~=0S}T85+<UA7W!tNTDe5`p49znh3)FHlk6a$g!Jmu7)BaChMP}W*s)Tq{)~w>oB3Yljk=RS6KzMrRh%V$VNmfClNq(A>Wmpv(s@Xo>5^i&)u&v$corWT;f}cFxV#El(y9BSlx=V$F;WtQv59%YGB#QoEXcIBD1O#UMbGNVIEBzMLE?)^iqd_$S<BH^O^Zr#7Zf(b7bwVD>S{y6dQMKrck)P5H%uQ7QOQ({#IE3+kKkvouri|+jc6#PIKGuIoH4m`tr#;qhzttp@L<dQNmN0OMX@?Wi<>mEW|F1fAK6!qCzZ+58S+j1QN;nEZpu7j43UAxjzl_r3?I)=C44jmJzOJmOb{caJQY4MU;v>Z(Rd&d1fU=~`&b%Q@GLpbGHS|7^^H$zERnp<q2)EcPeZcu_`IT~o1QUIiz1V#swz2EO-PG>&_u;dHzG2Fki<&jH3%d;{#lhI1A{U+IPk#^dIJTDViL?`2MQ>-0yhvOh}Q9vY%Xjn+7RTJHD{#SNeqR>Sd2Bh{N%6wtfVd_LKIFYhNdA>FTzkLD2)0aGA34?gzS)T+s{n~S(8pk8l2KL(R$wj23&6uX%1eZVm8j<wDz~D;||4?7i*->VN}A{u$%Ji5XIyhh$h<BU;a_%DQ#*hNTZh}mPC|=ySsVE!5EJO`{5Q$Io7Bt!|<3Z`_jpzu!c4?d9;3dY@CMxojXYvveQ@265F~+LJeu0A&i<RMbSqoH`hg4ST<#fQreE>Swvr?_*_aTG&|S66kX;Izx>D}dMR02H|{j9%%4sa=`ER)#<HpYF+?rZT-AKiEn&0Lt>(j*{g`JV5jdX8P?W3<8Cr=dU%5AaTXeIb6GiAzQXv<Cn@?=ZY33^0jNPJ4HOLA9Y#=b8fJ?~%BLZ}RCP0}GV}dNE=#+T*$oY^@WUlJ#vOWEn4G6ct!k)d8>3H=IMMWPId8^Qcg{ek$u`rzuQHV)RuM-uODABjVMV0S4*&{#4!QlZDikOY1hDKJz%F{_3={)_4@iJ}+-zD;KGs2%jYD;Is6<>F~9MV<M;zk*ClJKh$u0EN`9HYjYN9938lOxp2$b`#!WM&%o`tg*NQ<Rp9DoaLavmq59bIO>+b{vK@EdFL*x<nn*)ge7(!|^wRMAgO(ac4*(H3HR%<-07IA=P=|-`SWgy<!-Oy3liS#hW?NOn;Wln3=|89y`iQdsXoyBy112DG{GSesj@bl|uR17w@h%sd%b0HEdmzshF-!vW}}dSJ7ut^N_3&GPTmQ6cVR&Bg5(|$_=${in{ho$<#VTL!z>!qK8K6bzy?gN%p8P5@v*vk`pDeig%xBA(nhfYIVv_?69Q~B@z+cZc!1%xR;{86CAau#KIOg*-1XLzMAI_M{OHUM)ZizTNGnQsxFb${YA}$?@Yz4k?W-sD^^##&H7`u9ac`WjC6Dajm1)ywN-?mPRVCcr(o126iZ!(DkvV3vGdIY!>AcqaP&-Ug7<{DlQ(y`5F`2xkxC3xGb@j;a1VN&Xr3e#zs0w~R9vEXo<m-4Y5_goRn+)rby~C9YNRHzk|}Y$S#G+b*ag26O{ZSM@r6i68XqM1p-h9Uz09*RSKOGA*`lgOhhi8q`l{|3D>X6gkhRzMpKnWuCZa~}=Hdin#<HNj{;FTGlO73^Lgu8AYR5o&yKS~(F{CZ<X?)If%wp=9<4z=#{^ids%-T}x$qp*9H7q_}67ylB_f6V}(NoD8tE$qtWRba}nf>iW9@dFNmPM!Sf62_+F!b5j<BQ*7J~I|M)Y?Pj2a)=+Eu63#oCrx7rN3nIqKk^NnMca;P!vB8mR}mr-lyn6l+P%Z*Tmykxgrsbcm!ug7H5n0KPHM>grk(l(DI_kik5}+**L^j#W5H0J;R#WeJ-^|67v6YK}y8T{fsC~rLrnUq7A7*h&&|&1y#{ZWK{8NBvZD>nTm;$&1;@S0*X(lv<uEozOw)Wh5-x`3Bq_p6BXCo9F#*1l1d82(|8mPkfMT;gdhR}U;sb>1w=#$0D=G*j%{rnPIVihW34G<|1iU0EK<Hp<~xeK0ytpnoL|2385A5VNUU*k5<B$zc9^PV8rJ}?+?SJ3p~}lX0@}Z0q-Ty2&%qj8j4LFWG6qa=vnHu|n1o^dQ<`I)drFPLA<n&zsU++p<GQwDuK?DM2FC1T`+iWHfOhyywL9B>-M`+mt+Z2Pjsag_%VDO(0c)(PtPC5`Tw<!{UYNRuzbq#x{w?UEMXL%9qnHti+i_~_BgbQbys~Yr?Xoy+YDbmE!t~&+*YA}m4Z%P0DCY5Q2XG)*Ag|!SGSTJX_orD(`7Vnj+&X7AgL%xpY%oYTK{*E;c3KV~xv9g1)=i*EWF9#fbdP+??d_IsdXtxa8%Fvg<Bg~u9buA*CM81U18(|#edCs59nT&ZYukn^M=hk}wl_d$!?L!=>U1C{OUh@+GdC0Jb)-208M7#F<~oR9YE%2zm(=YWU(Z<jvuIoMXy!cP39B;ek%t#f{*IiD+a?lPiDIP%5G&TsAKo|YmyYbPI$1kNrkE<7b6!O~yeTSR%ST?hS!q$RcX#x|eA5$5+mvY*BntISi}t01?iQt4u6;foDydHjFtGz9!UX7H-90gZ22k>3HAnfNvHZJ1n!6{bW5yyQXEx&YdDj!xV&U{K2T{oq2&i!f2n|DXMdqa5o5=*taxqJL9m>Rrj`NGqOVD4jJf=t)ta<ii(aas%%XW`g`Hhn0x}5FMrAMpb2^l;ze_WGX|D}y7iA@b^+fAK^#NE!Mu~}F16TGw?lSg&wL#>$yMHii!V6*6Qmv2Zsxg+y%dmnc0Kx&yS87lK)MYPsTea51}vROB^U$s9JTq1C3WirM$7{q($v^1Udua}@zJpu4!okgy7_Jtilh6JI!r3=3cb~PMc)PE<elHf`(Goue^@2$oWWlU5vgC6bWhn}Xk*Y3R&=NE@6nANDzY|T$Ix8=PjeLtZ`+$D(2q)wggiJXu?Eb$iqafMHjNFeSS+Iy#_6b~@Jpb#K-5<6X)PHO8gH_kmg!Y4=B4b95|316lXr$O!|lfXe*K^fk$JJR`+?GXZm^zs4b0BgBUx0R-(B~mb5y1zUDt%U%DXU~BKkEHqW&82-kBOrKtp462DOybeHdD2qw7?i(W_r)Kn(tow}e7Jt!Ca#8ZRO`=LH50{{hHrOU#xR~vmu;q++7mK@v^FCEuaB;SE<Y5N9=N^9t8;P0lCu6jY>XiH!_7knbnKJT^TJkP+|ULy9R*(H*aV^1oo>rQ6$&*V&GX_qc>+2+qmlahYRCK^_Xc}?R9f=*bWbgsE7-wn>P9dBw>YGFZ!?&VY-eqcbPT~(AE_?V>H$(xr2%^F$d+aC4rOrh9&#Apnpo;t0)}exI|d}qm9z^F^xHAV<pHE0b7A}M`>sQmWZ5%MY2K~2WjIP>M)|`4-i=gYajoU?`J|q^pH&1vdD|D%+22wO6X=;fdhG!W4{7I_0}qzV#cwIviqypOPsCn|_Rme7{{O~$mh~XAA9AIHGWhv)?>OP1HTMbQ2lf8O_i9)*)*jxsFCEG3jCc6&sl_#7A5c5^Hl9;9$~VPsD&GI>AkJKeAEt2k4ek5z>CWfe=8qbGCM?DT59wTqZJ)aLTSMS=^t&K!CcF5(TPfx-s{LWXQB-a}q(J%{0!fV$8O(XVDLQv)hx1G!(tdotCj6&fp>>t5wQsztfjOqFb!1Zp>l3Pv_7lf+m9~L`UHy4{|GKw>?hJnXEYkGXxo+Z)!fxxQ`atpN|NjkGc}&|KJ}5grY1Q<DO5|X{TYP~e2zksu<)0uDaQ&}zpXNrkQ`CvF65BCA<Ntdj()u6B@+&uZ^6d1*Lz56!wdgnB+0=bfi&jI%HVZk4?|;>socDI(l5#)kkYTG9t3}X%CH*xKN`9_W2WWl#_57$~hH&=#K)}{C>2cVE6vb{r0+nR~NhYP3IUyx0Rx?$))#Cp)K3pv(oC4DETQTYs66g^$-Z-ekdh+{}x85q3yCwrQ9AgEVkdLqR`!`q=_C~6~qYj^s=3Bw5R_qAi=O42+|4O<}-Sd#_???XK)-n(V?zFIpF(iNvh!FwikcKyuQHIESW!>RAOr3B21prrMS!&Lazosez=Sr98$gr+kb$mDmhz`tBeS9oLB|#RN?O!tWZn%FWltj~~)l`&*7|aN+I%ldu7cc|ppjNgGG9R=-Uqcu<22e{g;6<Pb=YRujw6`=h2WdoY7B7F(Lh7g&s;vH`rOPRl@p`I0dx*NfYUj~BLqzC5pQ4!03SjH!Djq-wmUB1-cJy>p)Fr^XM{Aj!r|W&~d<}=3*G|}SZvCYQ^cfrxZ1@Inpgx-hT%)>ID`7?0D9+q|Vj!6}1E!tCMSx7KKo|&q<Y6_QH8ec9FhyfeHZHKnoV_c^OW%h}(gpH)npSj@n5VBnS$%>1k}aQT%Cfxg8fB|Vg})+g4%FptTRY5cS{bb=gUS5#Wsd!1vw#GdlkoTp6myv-&Xm?x4xtS4pSrt4p8IR(1^5#hQAOk&hLM7ZI&xHt<|-Tssep%d(b`BSDHr&y9VmZ5=w3(Nyt-gSP6>W*u*64RCJ+JQw?aUj-J8Ha<l)vnVGD7932#9v74|IS+(2YJ-2dhuzKuu?Van1yu}?Fjm|z>~cWvBD+HyL(L!bi)R<-paOdnfFfTQbT2>?j%oKnr5rJggkwlT0(9Md1f-+#-Ak@t*9d4DLVfLqZ=T{(MX@;R4vCvfkM>oEIrIG+RoC<ug7jb%zp>#Tr1(Uh|F+XK}jm$1`OEkh=&SS1?+4qK?QOeKX6-6+d_iY&x+0G<`<XLFzSjg>Wd>d+0&G=f4dk9@*Aagivzc&2As4Vo?$5Ah%sleAtk&W>q`j3OjtB2IUDKPMk6iRb8fgT|s>b}!Oe@MoUc!<8c1<1$ywh%E1KN(@ViBrP8sotGG(x!ReJN;@~VW@#b;b5nsi5zJ4{!2BB_NFh6cAO*sNjWx`;_$>ZR^>qZ?_FO?GHQFLSu-NcfJov^yl)Tx0l>oi8lZttdj^l;5-OVB$qE6<qPS*$Db@5s>vh%8D=oRnTAybqs34PNd{8j9k;Zyf+9{2DLF03cO7Ea44&@M8btTAvpAe-s$+BE<Zj%kw}X+Unh9w4sux#Bh=zOyhZ|Djv}i7!fn#Ym8mi={l&VVe6~urkLb^YyqM!RCQRdNG3#mX>>ZVBNu=?r^wbGzx#1KHG#{H9k+W?*+BaYaO55b#c5Lgfm&3@4sg`u|W-sr*2<*8!W5uD+9mX&di(z8EPW(0n5(@nU1jTG$#g|2_X9|`L~&;*C|!Lc*v{orQBC_I%udPTrN5C<Ige#GphFGnII2U>(OGFc2ohIQ~YBFcS^`OUr*!;J4d{(Q#!$eOQ7PWVhfJwfK>EPu#$RO;NU3p3vN*HemlR}K7ZygmwGaRX7G`crJ!J&_e%}UhTVMU`o6vtG;`x>4L+9fpM;p2DIW=!zbF^$LMz1T>%xWfAle0&3xaz-t2W2qA-Wwo&Oj7JDJun>mVp2++M5Yshplw1vu4{dvN(Jr9hIi@&R~_#fL|3ONN=q;f7cW#^+h5<BUPQ`op4qu2!`q02qW<3!r=%P+{6lF2z`8EHWmu@CT2dLbO2^ZmBmL1(%7`I2$#s%#lef%t&$c;>@F>&e{j1Lk6cYO(H!z3hEUM=SltW6b@jX(qnUUs`8Ga$5lB;<!#eBzwc&#xL<1^+77zW}y{v>qQ<Qg82y5k27>%D%>()$Q8H6O852cZPp0N_=x|WvMne(DWYqoEc|6f};LO$qesL+y~_MOktDM!s1D2H+DPD9k2xE3NX2R1^q$npZQ8$tem!E|;+mWq^rGCF%plBD%AWno+bPgDxMnlGYfA(jCBH__eXGG)48HrhO@L|?WFg~?HL*S13Ijm(t|8dFjg_U6niO1Y}|lvuah?>N<i7fi~cl#^0NSSD7fJjIC_JaS8!h7jIAY-TxJt*v&d3<z;uo;<h#-m{qbZe~7=Zl%KIqWl|bsaR@v6@%QXP~;=VUHWzB9zQzJXvl;85tElb0)gkaSz{9KM2e%e(~nQ^PxWq;PZ{w^2y1RA|7I;Uplj-n=`?+b7?YrlmiEdhVbuRahnHjYWe9Qt_7e9CZI7uCrT!+>BRf#432eH%><9tplv|{E^H_`N_VSMAUa|n&h1AddRrZ$>_`$YRt|2m{7V}BgqyFZv>LXeK4q`p;)u!(ctl0OCg}in4?Ki(z3iip#)iP`j>9aE<1IW!97%m;vu(n_tniiol`S2WAi}jI_mblJpL@HImKN>^i#37V`+~{~xxw(|-3|*RIe<E`T)wOP^Q0AwWb6=von*O1(t6?3Ewp21YMvlQ1itzWhwEH@;xmMWSBDfR*VtwTZG8F@S+ZdZ^j?iPY0e+q^)wVyx&r~r@piodS@C25hX<4ezvPnA9^m2={0ki`!i#%m0)E7u8R49&Uu6mSp6~PDy29A1XSIyK8Z!mVvR{x2M*UdV!43fY>9Lid@wDm*44<rrM{|cl?DI_3?jvIq|8jx`0fYcx2)=radx;C6xUq>4lwUK$|1X8E*@dt&1c`yBlwSjlNevPPE!Bo|+f(8r`okUgm&pXU8?~fr@Nk?NniTI-9)bv9Ex=tKKJ8nIYH>FI_yH_me0H}!R#CB~e-;rA7i}`K5KV}I8n9yP(2cKr|zqriw0ZYJm<4-sg?Ney2(k=hp1%eld@cWCHksUxNpgs`OV1FPBko)od|G?iY@pCu!adGI|G9xMP8VgPQCZML^?jED1)al8Ng%I#JjR~grb9uFBFiU<YYNHhu?Iy>rK{b#k_SMWzy_89hgKR7K=`5~4<-y8<tqVVy-Ik*bs3;_Ynep)hzij#g)K>hyT_ZcJ6hcx)L{+vUYr|Juyut4oX#_C!74Q=X#m)A9sg>T7yNKn}8RgZf?%&=Of#SQnB1!G)4_So|T&1dDa(~uiM){IP9(R4M1EEhJDa3xZN%3(io<EZ-q03(jX|q|1PS$1r8Nmj|(G<C&L4(U`90cu%LQWZbiKiesJiIL8Jen1kQN=~ye?CXeCDF;TPT!QjwUGtP5c@%NSA`wO^7C>NL39lyblnCEmyxjp*a-n3rK(K;&?_#1^MhYDJ80-uuX(h30vl;_l8rBrk{30Yq{(kN1EU+QC$IrS$yPiJb{vO%`pNBgm@@41rx7F*kUb})C+onhYZBKm0A2{~4Fsb$I>B!MzxW<?ar=&P%k2A}l+wT_Gf>BAAfS&HX&SH0Z<|Ir;x)$%{m+%*ALAo00Rd71gsi|9g5kj!mb;}S5Ss2Q-+yZ{n1_W+T70ZS*Hcl(@(A=AO(p@p04fUxJ0gy_bpl{0DfnQeQCChG#cYvIb{$zH{_F1gjI`H)%^ZOkQ{?pa6L0Hg0)3JXAYi}~&;{_0CVImQurI)?%<?860R5@4;&EuEJvOJchYbEtJOQaL86QRD68ZnL{}Su&<BJAxb60VI7jX_f%K6lNO<TQpnQl2ev{?0bDT8#cZ^V{ipgyJO3{`x!|J<=NRUY0kLlX>u_y54#%R7G!B0x}3%wZp*5WuHLGg_hk3wj`CC0J*TnyBDbh+?1^`FFBUP>v-(P>l?+xBm0Qe^dRiYOaEZGl~DYoM}ZSG17sC_e;tI!C&S&taJ$wE{3vU`{D3UDXst1iJjb3;8Vm5&RG2H)xWb|3f4|%v0OvB0sa|b(^=pl?b*&Qa3!RaK8F}1z%FLi$Z%O3c08{;I>7O8F*)sX7fQdg3KgrwHQj#*|3ojKc}mw4?A^yIL!S$l6_F>EUN8CCCPe9E)avuaE+P97ceF2kLK?8~iHk+3Gn8x;9lLK$C0cyKjs~Mm$Id`4|F%eVb+9}qtlBn6oG%u7C1y8DM1W6c-%6xBn=bmYT~lY04X>#|Pc7M}$tDw2^kCeC&`|JOBgyOrJ1jM)@x@hB8BrfNn;+q33g3liR+Xqrsdkw@Mvw_5KmA)#6qP#&^3Du1LCyb+AomD$BDW?Bs=Wp7XcCEBMt1D~44{K>BR~8GFz1RfibU=F#s4P}W|c8=r)MG;@Lc<w=Z3kgEa@Y1VN@5i18ksy<vR5B;$Z3<o?eXzhXMpS6Y~$$V&p1)m8!QW>66^={+b3`eAwV%JBgEu-*L}+d(UQo_XV6<^_}=O+Lt<m1Y2cn3(HrgT%)~?`5cYxe3;&8+-6aoOs5qdBtN=SBrcxO@Q#-B6Etx|Wt`#6gKKJj;`~7Epw}Se`CERXllEaB3dmFF<Am>cjzCpevEBb?vovr2dHw!SOP;_iaWY+!>g^Pv=ySHCg*TYh%jPm^H0@>?`z<^%6!(e`axuc^;4KbkAw{h3C<l20G|&)K-S`=K20994Z~!`CAPp!0&m_eLHt;l-i49lbIX=ix6A=O&4JQP;&6PWo+#*v`v<dXD^&teZ0IvYF07ubX-+xt^{MOJsS)r1eJM$3z<n`R#tLmPb#7d5a)X!D9Xx1#Iuh_0EnU#1v$m*;TTc;#soj=H({$(NhW+c-@lNvhvEE3rgvR-!F-StYVYDoQyX8s$u;gNZ2Xq&MQyD^znW+J)YaeqHE)}qa5QZgkUlC8vU=r)J&?DK!zl4dNlqv3dtS`){{RQ#K=%$e;Vl@wnUb4&CyIXiY@oZ=8Ic62vK8D32-G9m*#qx*92m4^@|4HDHo+hm$l5x+>f`;KPgDeL;XMkDm|y+YQr$R9hh@|Q8KMUm;<+E~|u?1ZNBc4ATr+2wp4c1I;)O++%?QleP>G%=c?D`zU^v#Q#nTU|4kIbC#lnzx8(ETuZX9`|l@KIML+rsbAJ!aCYM#=4l!CAHe?*uJRL`fN<R7%Se?f2k}dG)8Bd>Rt2H@s;{`EjoGRj9UIxkDZY{r(J!uqY1C880k{ESD!vMzqLKPk9t$pPLa1Ms<WD{WG6Io66i=rcEyGL%(9#1$iKN!4-d}}-}xu28k;0#q+7CH*o4C|u@BYtExF9LA?41;i!NhSb|pKqnX744Bx4$6B-8xH<xP)9HNC3ptPn@$hi7sBr*sF8MmU@^!)~gmZabdJ+8^&~O62JxRG&^ttd&J^#Y||1UMgGaF?CU!lc!^4-jvwKRedX>^40KMuhfS+76yh<3yz2;P$Aw~WsDqZ%sRT&jX7*M5z<kL{t~Jx5xSSkHgNdGMC2pw2sdz`(!+Di#={L147gxK(4fKqfuVtMM<+zM1_>G_M5u!SED&LWhz1o%;6Q-|BmfYRfrZ0E1P@3LAV?S)Dn2}LE26*+F&!w8!GeRj8`+#EVnT`mEJ#pHWH`w<AQ(hYNK9m?Xy6Ro+JPN+FgkqrVFCjNdkyvi87Y8V4|IT{!UP`>pfDi-g+v7d0s<f~Y!t$UHeeWYz!(oefPhdBAv9DR$yIz*mF=S9#z;3aW#n8PRsN|_E3B)CcHiUH%Bqz*8Cj9<WwR5h#s9mOYu1R5(<+50sAC3%)g&nuh6D385eyWI!y!SCgn`y#d{Z$Knp75ykrah8Fo_&dgb*SkA|fI(BT~?`4c<6bVP)JfxBB@Lv&{1zv6}UVr5owD9(e2L-xYV5_S}#K$PQhUqYN=ul@auV?f-iyj0NC<;7EZEFw*2>o(f>;<XGj~Y$BKsU;#z5Ka+jxL@_Q70e-O9SxZPBgbb~lLqx<#w=@XL)DPQ3478Zh^XOm}U2JA_vjk~ZmeOP?;ulRP%=b*nA)>TO7|n?9|4ZqYiYLD|)z`mk&w`pzV8T$mq7&L%B)|&77YIs{pO(NMR4;&dxDWJ!UaW;>`8l<ol|q{3X+UEH;3|Kg+Yx)0V&dNfB?T>NepTAZceUcH*?@nbS}7fw;Y?Z`5**0Sq3ln1IMeB35?&2LqAVPNw6VhTD^?0|^Yr95B3)n>Pzj_FMM<g*-eaP5b`1y*D#Rj1s!*r%+l1#bO0E{Xo)aso^-QdMn2t)Wk@T&8*7MMgRdInV+IMGt?(V%?;GjZfztXv>Gmz1feRUa;!}HUIyGZelgaCtb!VYU-1_cl`0YVIWJP0FZK?<=W1!u=ox?4!(U0~Z*NVIbU9_|6br(Mic&Gatgl5@Clt5>isQHRlbw7s}H1`#3Wi3=nf%1;6a@}GnMUv``Zo!bd`dYrC&G<0f4DPmSHl31MD4H5dM_G=hNhn>2h+<x?wyS2>j{mRodF96zp!+<#%(x^|ZC#qy~{MI^B#&e`ybLL!y3}EMo$jjYssP#_2DRFp+ti_{s+kUb^l1c8j0s|EuitBy;UOln`<r4l-8x0NsORE;M1Xax<3fY`RkA(6WVa1^jc7dJnB*-XThDbWwW`beJkS_lbktEwqW_%4g{zfo0Vv-jM29Magv*xb2<Qx#bB)3v#BEd)CgNb4kU7$2KVy+qxdKbkb9&6Bk23=c3%!HB9Gb22Vl*(1+$+D)HAB#}pyhB5-l|#Ko7d%5EkB4%MdtzYR0Y2SGH^G3)jfykmUz_$VHHErIIY~^prM->Pg(DvzXaSkCz+xf;>ZJKZ6#7Aw+(NM+P|8FJ*Q#Rr5TIU5KCtF=A`%^fW7Ix4>;)YG7N2Tbo8cb#R~99k->@XiWOJMBVko>X(nJ*TuI2_&u1X#<YnFeC3$BJ4`BXpy?akn!uo5oSy6=?-b1mX$?`^D2BN(KGSuz;kdu#iqwSM{fxd3(3vJ~FCixpc&iGl(!e?$`C0Kk^L+@uGd^jAfr_2*xUKmUVrx6R#xhq_fLSJS7kG=&W-i&>VOM~>xGTxDKQ%@%IuzQT$NfS9D-bb=D-+^{B~2p8xkYwrM7$A&A19c+ShtvG*O&^5Bkug_;aT0QvD?f+mxTMVDjHwDD#>kpBoZO9?brN?PZ(13S130J?e%`@K`o=N+2ML(V#LwmzYIpON;3y3DV+HoNdXqW|{T@eE7hd(n;(@%*v)6s-8PXkry%B+}DY$(&P8g=UMD(#V<HJWVb!dka}3c<K@oQ9}=VG*Xmo|O!j>6)5P%gzvgDSQ8)<i^>g!rHoL@seth{wC<=O5_dKGMO{cTLkmF(x?4wg3xy36>%H>07GFgwo6R~SaHs`><(*lqhsdTvtA8&>+^`cL{7(d|Lk*mtMskCvv$lgbq@k??LCu4|2Zp>-*$Q-PbaP`zeeAUhw3l)+j0wdao<Ax6F)ziBgyTh;n_Nk!6A@l1PII!!lRehb^DbsosnYrbp4wry(my+3AECd(-rK}g}agp>1;hDGE+Snpd^OL9gQtu24@Ob{&_DtKwTcNu(@H?iB}RN2hJYQf{HNr0d;{e#J_Ygl$O_OwXr@Cd&<Ul&VM6j=HkBIC2Qd~@k6r&i0xE6&`UOSz-Aq9QCMq^5dzm_{o8XV#}MEzC31$GB9a8lb7l1cKRA9Y?p+)9e~Y!4JP7>Xj{l8(#CcLxFVM~KMo2DN{t7?LbMWgWW<`BD<_z815p5-E$DT$P&t?S_7BkJ}YAJZk!~R^g-pTvF9^8YMy894RQ+2br5+(C~4@lHtv|@ZOYb{YK#eQmW`UIVX(ImqKotODy%sx6MlV5Y~RQ=l-O0e&51CUh>Ag_q2<v@}t&jXg?M`Qa2J`ncD{t7Xw*;+L&u)jY?{J%&&nbqWx#)8(vOyBxfl0w7nY%)fUtOpIq^8KM#h5X3*`dxrR@Sj@>HJe-N-D<DP+x3T#$WI#LGjPsYc4zB5u`+iyV+&xqcUGB%p!(MPe9nxa0%T@Ht>bE@qeS~-++9PuM|P|j0!%fiEl3L%*r$og&_V$ueteu@H$=i*guJzTzCI8-g*qAAQw7)8y;+?b;Y8?Gaiy4UXxbMl7|roj{bAw2v1ae;TnJI`Vn%jk>fL+{UgR8TUvd`XP~&m7l_9_euah5B6w_V-rUGCSFmCrsYCf|z9su?D$7iq7Y`!C}mV1O+p3_^LgqqM=_4EX5{qqgwE>3(#IOc@=WM@K+hcc-E@@Q#i{G`|MLwIv{Ql&e>!tpMz-l2lbAC*R20RWVT6EJq%=8?K->&Y_xb1BGUD)EVa1%H8PuP8J03d5`BGbxbK&H7YNtuU|N{(u)l0jsq17Y7?N3>u%si%-6hij1-t!`ID?c8|y=gXX1WCc2<eafU&<mZ|uJC{Qfs%J$j%;7rN`?AezT2QV9EW)XzyEx4J_A{~)FQh4UKMz72;_g0T=-<FvWW0zI+(Jj`;x}5r^(Ms~f8dNKPYr;J9?K#&>-!sfB=+yhET<CqAwt5DfSKLl4@cPJDClX>x#@>tGnR2~a`!D2)fNhM>Cgo3IL7A3ezu8#vIC$}rZq`Wr@r4rW`po5ozUT?;nS)gFOe+ZIwF7GVBp*Q;n%7mv|8`;Whc+qvmuL-2Y{1rE-*pe#fnjRr$!f?We+wOV33+76d9z@U2A-`XviPaxU?-e2fG)n90Q}eLt;-9y6_7xBJ}J40dCEr4fC-_LdW7xByIaItN6Kd+D1?v1mR}~lCIHKqPQXu`$ub!^-sn<)<xy}JriHHeU`Aa+_v48jMN^o!@=35Khq_~UOngMMK8xXVcLGM}s2qA~tRtYC20L@&4-u5)Q`_Plv-wv6)UusGrZ=;)Hi#OoN_$Ok<)Vc6ODLg<Q`xJ<$bH#(N(utv@5QZ>Z?Ndf^oimdJ?92m2HUdI%}#@4cS7d!<j=eh_4Xl)4d@9lC@jFuL}i2AKJ`XNH>`Hc1ZbzFto|wEU-+bza(M+15Ctvwi2OWB;8ccs&wPs8@w;qSp>$ezd%EXBaey@&KX-61rHKXzvuL8(oSr!OSTKkQg6z4UxDcKo=-)5@4thU5|I*pQ$U7n98j^R(MQ)W2O*DOosOLRS-kE9a@ECqyD&Li;Q$-E8G7kg(w21Zb1$ZB8gp)qLYeW55{-&$%*>I1gI1N3*E2x?mk;8Ky@g7pK7e%SkJISjeY4Y9;8nWe}=;AZQohb?CWjVcYIH2rZQEdw7V&c2l>hHb}rc|lfY)oc?_H@?JGAa@Crf4wyF(r#jvt0m_#sJmY*ClLRv;}CVIdH`r4i<EE0LJEfDB#e#0m4Plz|T<J1#Eb(gi3#@3B<8tR&2Ya%mnM$tY#@O#@GlWymSC`0B!&=G(S&>BWKMdy}tI|h;VJ@xNWnO4W%*tw7EBu-Rb6Z*dFBr9)OH}Ap#e|(F7jUsm}GHiB^d%AtA}I%W62bGgycQ-wZXHRkcsSr)f%^kuneu-Gj9f?ixo@MlymQ8wF?;`EWppQb&f~x-Vj5=bZr`#o`SJr1^Zj7$djJY^F|^(M%Lw#+$zBMjMTnad);5)D-qZwNnnlXiD4ape2is#6<ALL`;M+#un28I3g>>@rWfVoWn}fQ78;DJ|utP7y2|(X7bnNu)CbYF!V{*!*O}r!j{&P+Y`1Y^Z|4dw4nkqYW2!!mAy3WcdeNB)z(W=t+4u+PlV6Bdan{HtQmSUyReLQrIP&r_83*bf`b9A0u#XIFd8JtZC^yBB4@(()>~hIk>p?Lcb3W097oyBaunl3zrDLqmrI;3mW#K{6Ba5?GlxF`2t9Wb0n?>wJF4qJ5WJqYU%&TCQ`W4X-ss+^9+6dHAcutG8`i5XJCIqEjs|ro=y`<xPmaZ>>mhA3GVZOue+pTR8)uVJ46AU(CVk0YRZ=nP{&2r6dPy?OEte3qR*|zhf%X2M`Lx_Ywv~B>D5zsAJDXH$v<4F~5F93x2!tYeD2*XJaq|H)LE@2M77~Lx4n}y+AmYe~NQnd@B0-ZR84klgAy1EW?~MlukNo9uw7;M~PyE?6sr~v<jMCILc#2TQ{owt-0*>P(ZlE0@n&l0|F@XaqN)D9HPko?!ZyfjIR16fkqG6z88g14lhN5BiFlV$7d8MpeWiT^`H52e`;ceo{HYg)>C4O1QpM;zp{Czg9qFAa5cg?rp%s9S8fu6Q-W+=d-RV{iGTa1jKdcf832hUgK(`Gyn^u=Lv`AIs#zhIGjpMi?`S=M!(k5_@?Q3J^PYsabTc@}qjt>8|K&C%$g!!&|dz(7puRw`g79-ZmtqnOBV2HhPKy!);+cLVVpBc48RQC3FTS{UZiklkE94|W4=l`KuHCi&-P$k*g#XK8Rn4-Q$ZHhS;|WsXj8O4|BbAW7Dgb_?#8EoQD2D)|e>X8AJFhnPMo88B7;e;_?4%u;#dcAaCp%Y$0Or1w)s3Ns`!L?{Y%rj1`hUrRLGZ9`pslXOH6RO?in_&6WQzo~Q87BZ9&`P`|Rdf1&L`bA7ySD;b}@~Q`QSOS<cD^aGFG$W%F0;O=5@#h4mldh;1@#khw9fDVHO{$Q`WkT+%3{Nqmvc!sHN6!J(NBY}|f~Xb?aH*_C?Pj5K{MzJNi-wCj`TBO!AQ#GjSfJzc#{fLGKBRF=OPWO)<<#86c~Gd&)l}-RKL4<%^RSjOIx}LJ;~w+&t9#+DjK_kX`-T0}&eSXv5J~uCA?Ya|W@hnv89Jt`kiu6^@l{CPzvYOobG}VE%C}9b%Is3tC(CiSNx1XbKg}ntEuWGTad!h-xVYRJonE@cyI4{dlr0r2oMIWJB#8g$SE3pw;a*r}2Qic`qS6rD+YoMO$PW>PgMx-@Q>oWBzj&}18sjDg)eeqU-!^S=hjq6pku%6k@}(Bf6r)Akj9PRt;gB-YFTtwBkUOGLz)CMx=2*z(e~MbdnA@>leL_osB&#viPZ!7`xOqd>tZS1g&qWD9{w(3=aPD#!KLh=3;8a&BMux+Jfr!U~bP~QMsP*$=r;~Ss>%+}IQ=XbeA#F}j<~mSu0p+e^l|k-&|G5Yu=|V4>5I}+3!gYogU#j}t0OiTzNHJk&A1kHKOk3HSwIA^|!v{6jMEj-e;&B}?;}_`Z!DM!xrCbK{a95+5%%n2O3W8p<w_$y?^i=`yRH|F*UMO2iKS8a1xbd-BI*JY~dCIStn;X8&!wN$AAV1l5awqK4W$2H=tmK$sxM=4njp2ty+$FIU9&T<_yF2<_Rc1G(+nZI@TaqP}1bNX0Iho|zc6zMfIpzUV+3p44FWU+!82Bfoh}NZ*IJ1#a6dj~6JqSJZFh$=$d1f=z4J`tJF%h<N65q`)Hi0N9R^cJsF^gE}6u82XqzZ8q5_P@xfYGT=es?&jGqn-yR^GEyc%|Ci*PMq%dk|eDLf(s!z3Cu(W$ooXCeXBOTxtt`SM=^8SPzJwWU&90>`+!Ya5d8kLUpg<;AsD2=^=;T89&!MHgi`u@V{f7T!w%eh%{okG`d`d35<y#LRl!vRO%x4>6Rre7t9$C>b}V0r>6-Q0+jB`K!!Ueeh04H=q$2yxEb1xhr)H<=S2t1N5RZ8^2r^ti(7u}7T)i%OSwH5RJK6DT_h#?cjpr?ddMbtHkH3cEB(%u!aAhmj@43$#~#hdm^=q!3^sxhh8E@N3Ccr6xUZ>XTW6{pcqn25Lvdkmk0~rl$B_mBtA}INF)dN6vZ$(Gb09_8bqq?tAh71JJ*Tha8%xw=kIABX8v^%q%J!f;#q)<ECF~%rMLx=DA!%}!^MdS-DI?fM8kIXNQ*eeOmjGuf*+T*aYfM({R&M-jm>g2hnwM++<W2}6>qkMHCul#8qa+XyUmv$+xj23)S(54}rty5En#$?at#c6=!HDCfZWc*+>Kne|msINt9WtxQ$#jRY6hP_`IV63Vs|vk+%>ICq$>=bL1ps7@u+k(*E00K5CySsvg$*T{hV+p#MwyqI4WS}waKVb1lnPDvPVae=uMvorFJZ06p=;$d&?w$NP)T@5P%1IO`E=zCW8+t0MoU~mxD;0+1zV<$)Suaqgm31#M0cJZ_NxE1sS6ruhM+?0kA2d3@na?NHu2b{q^3q)UAY)7%o7tkUhsmlXR!NWZ_z7O<V6FkNhqo*C@ZM!;o@8&yZ<06L|T7OlT;Uom}FSwdGRg^xv{TWDk*M0R=ljx1;I^vrJXJ5Mh{eGos}|imGNOgPIqdQGYwakNE-r)UA}cj=p*4w`(=Lpys31h--%{AcNbYBmvg|TQQkZRJ`!nZc~>)L6|?RbY`g}QXJvprL94m9?KLlhEJM2WH!Xt-stE=fy3OE#Qi(8xhedYi#OB~wHX2>1O#w#0#)HlGfwD=C7cN`kmydc()Sl9d)yVRWpww&QCaJ>CTn-|e#z08y+x`Js76{|@?%i~4Fout{1IsMsu#FRZ`*UYg8K^ZEKo0w?3)BPp8=GS^4~L=LTqJ&rl!ob=Mml%LxL=L{--&ZvwxJ;$(aSLF^;tTWRlcbhQ1mwjh5;9ZSVCl7!T`Q4B;MZ=H4*3on6lr~i?Fz#@s$q%bl9~25GM3tMR2Xm!&wHjDSM&0&b_I#M{RmzWGNe)MJY~6r1<rlQ@XqB=Z@I<tmrJ?(J8=PV^P_%_5lbFa)O+13Ib1+f-u=Kqk12I_?MtQL6|n<qDu15N5~xCMV)O6Bb=h7`p%m>LjD5^<k!V(wM^uiFzu$WQwGeN1=dF=7NLuCp^1ukK{rvxE2Z;t=*cP9Q7<|DS2-L;g>^AHcsK!L9>Fl%vpA<}fLB7eDeUEf?p<ZTU(+iVO}a`b4oJhX1^|MX?fr=srE?59*KtDt*^OzG64N`%7xd;8+Kc3T#V|*}50Z#LSp4~!_gaZFK>EuOVgjTImdHY$3}E&7J|I&9Ch|oJaXh1NMcbuI(|MGk>h+WlE=DDD692VuljT%?JB~F8?!OBx*il8Preq{C$tY7E%@L-NU?rR$0NZ#5S>AP08H%a8Z)GN0(*`^>(IHUK=N%~(X+;wE>|!_qB6p02d=@8Wp1df=#Z6AOyM5ai+l`a!sb3x_r`iwZ=}g*J`fdKjGizjn@bfKNWX~mEJ3Y@ox^|9OUfVQ2jgZw)C+%VJ5cl&c83<7nG;dl;?Wm0e9uA_+8;!EvwvD3BJ>7}4%ju61gDZ~MC>QM+0opCPZS3dFM<~P*KA<&bGhAR!9!WPv!_KlZ^SI8DGxSoVby&H^O$IV?(y>AKbjWA+eU_cT4$@wn>@Y=I|IG<j1JzKLh66>^qRNOqXsVbm5#ph}fQcr&vNXpA@J0V~XFcZ-Am|#fV-Nd<rf3mh_`kcNr-4gjwzZW)ow>jI`-3nOJ?P9qa+Mvs#N??Ig+n5<W|HoUR0^m&xg)n_hatM&qBwkY$Dx)d|Ho%>(mZ+5N*3^G$O`>dB!rP15sb8<>Ja4Yx+g2JYx;p#_j?P*r&HP9-Y>ad<x*kcC4d?-w%?G<=u4C<dmgR0ch55f#>}1?SSMfYO_wv?fJ?gZT#EVzja_~}azolH!-eD#@n**%BFoREF8=v8O6%}A-n`9XEpeqo;B&%8j^g5}y0Uj9?W|mtYd(P-7jMcwv#n4VKcd<Mg$876o61K7T;%Oxr8HwEfdG<xYI*5PWUg!&&*7uoaPSjFHmXEw!(}I_!UNHP^tN%3yH*TZ&VYS`aIX8kSV$DzqzdHU=)<FvvD#^@3bxE8iK_Y`A)U&qXuGQZ7?84*#wsm%LIjKT?Ad=V(iQfr#_A6xZ>N6eQ~3@`r6=8hBj5c9CoC#x2R4Bs?Juz`mO+U;%8r4J1@0jb5aE#yBQ`9oVY7cz)WQ`~PknU{MuDO8@~drxyU^fZNBu)mvpG~ltE1qh%LIc6`<4McaNeP_($qR@KO{hP^K8UYw84WmfWBySzg=hA51c6`5NR4`?O-T#cC^OKAu3;q_FiXPPAtC6AhNxpAi~!fpGux_?0&e9HB~&4C89W85;~cVN(YdW1E`=L!1!5^n?QH}Q;*8EBpT+^r5FH_=;EeE&ign@HYI!Oxl|_=7Po^;v8)VRYErp@G^u@^zL{JraaS@=@X8%e(n2eo&y;l6%qFB^6OfR;vO!UWAbQRw0@fS^^k5`kFS7>jA?=L0m%;^P&;bgvxE(3bP$dWR%weXxyS-n~AN>c|N1nq1f7wk*NlEUyL=v(dU*H8-m@XcG0Rq1PodL=IJ>)t$*&&H+K1GfUc3!BDn3&i~72Qft-Uf}v@wr-|v{grm0t6~5uu+jY`=wCTP6EglD;CQTS<zUzOG*z0+AftE6+)?)iEXl*_2fjPorrjNoX8n)u4xShLnQg3ZmZj{k-jUga7E}qEG&<irov@pqy<1bl-sDOHs>h#Bek5XZ&Em1%3ugIaB$(!Sf-AV^+BTH(1<7`Nu+TN$t6<|i?UG8ajF6os<sET4*H~LA*9WlSD2SggZHWQS2;H>qbp+wMNY)SMbn&(4FyyUNSDD$=@(;*P*G`3Qc-zSno0^p!qA}srD?k&_2Hm+RPlg;iLPP;rD-iAq$EWt8K_|v0tc$YiJa!Ltst;NwT>%+C`_2(0cm(d8tpue!Q#-Gj0**o(M5_Zl!wB=pt+blm;k`I%TNZ|L8yQMWsqDBOzcu^mzHZ;tGT#!t0{p7*C3P7;(~()D;?(Ypb4ncD9~1rb1VHfH~m`FGnr!?IJ8W2keYOn7ZwgKEL1WTlqpGNUVo~nf~K-~Oq!O%G!OWTr6#ghO~lIulY40%EIt|(1FPy1loj}sE~dEdado?|SEpKLqcK!>Bbg2=q*<hJg28DCjb4&Egs@wt5aRU{S)4j)0AO4iW9nn$xzv9Xd=;dt_|szNWU{?jgcHGh(lP-GQJsoF9_&vnh`Y%(!qxR`HR-O_X%udw%Q+b;4mMJ^88x*;$3dbq(z=uo0&(tJxAf599l5hnwVUZgg@k4<wtlYeWOcThoEYy>l`_S?6B|{3ANASp>Ry=MmGNqmz)b(7yU~>us=9vsWKD&C?koIz4+_?LxV5^h*xD6-CVl?@W46|<#woOw&VG`mO39}yznj;p%uRo02+B)oFvN#`Mwu1Y{ncH_IVGCOLKa)bT>yFhTS4qkHqvedv&3Dtv^U|i;<9H)SZ-tmp9Bm{bVok5jr23cl)CF!p+`&QvIooI(p9<H)`|zqDos^xxQShH)ccT=l5yXy%SOD&a%?fgM<&MV5HZtgzote7X{KitIZca6yOs+HG0A{ovIel6$+eaqQVNQrj^ii*7%k;c8h}*7)~VLCw3brTuC}yh1am7QmpKZL28|0T*82MbQC$y6(uImMKOBk6X8Pt&XPyd|H6~I>OeD-?`^$9|^;vRUV(!n%<YDEIsL%=t3Z2;e35f!{o^>-urf`Zyu_3__AWxz;h4NScFKwnK?_307=*wQcqQCe1SP0uiSJy^Or3gyl>vo^DefRy}Gh30d>&j1k#cxi$@==bH)3-0~Y?nJGbyOJPALd&lgO?xMmwEQe?fc>i2(o9b&$xYJm$O}o%e^x7dd6MW{4=#7Q>PSFOlQgv%79p_N1<aXQ_LyDff!;}jFOVu%S%r$P@tmOcQs3GR9;=$yc*WjthRyquf?3{!lj^$Mg}JJWj-%A)A#OHrub}=?P{mHJ8CyusNAninX}YP2J$E)K3ja`mA2XXqA%}rW@>ikt*bPFIM}9qPENG9-<dMi?JGBNS0yJe#D@dvuBUY+;vz&}-(EWMC#r1`8kyz<WUSng6&~1dzmoQm!FugNrHm^TW4f}6v{N~2LFGwYDvv{a`1zx#q-2s&?b4O2AgG^-_@9Z`N7J}VadA=c5(NQG3h|k0QKc%#b0111PL$PWBl3=Zkub5{nd<U32uL^EWUGkD7B2VkVt(u`@6Jn3Wvj`!R_gYm_IX0a9^aW^^Q$kir)DqZ)vC@B>tqUl6PdFO%mlXAAD=nXM8#}Z?5P~P@$#@@*;*Ni7coYjl8oy87YqRHCguZmK9D0SdsbW#eFJQO4H+P<Kxr``5OO%xvDunKk=eL#9xj{)q7V=UCqfvi13*V>T2R`Bfs2U<3|24|DGfAHL#bdWbq<Qg^XZD7%#(VVCW;c25iFUEwnB!R$t1+<=FnbMt7?#j%W2S{A*F5#(Y=NyN=k#$&>)n)BbbVaz(=Pg8D1=2^vY&&E3@5d9%ycm_EBu0V0dqhq%{)MO&5~5s6_UeklLTs1Et4to~B~bAl(D4N{)_LGV3uSVH_yJWR`F^P|2m0WVpMu=F%=9O@jVXRHBj?HIe{5X;)hr8EKhyr=T3@vTftZNC+r(G^)et_<-QS;2~j<^ogExFdS@G6F(P1>2g)jOO*6v<UGucqO+P65W1Xzl2n3?WI-c&$b*0oMKUPvj>9QU8aW#qA`|J^xtg1;A`)l=f;3DT#^XpxN>oNfG(Mth1zlPyxpW3j6_Z*ARg#;!Y!zBv5hivfuB6C1pBJ=?sW;~Hzv`>q)#XbwfAQU)?VrCZT};>Xl%0HxDMOEDOz~jOlr6QoA)ys?rLyM)CL)1u_WamMReh`IP_-HUGq-OhV~E@<nf9mhdVhBIax-V9SZQFnlfT3rl%J?HmYQDMAm{+&KmZ&Zl1T&-fkYyRIY!q9WWtJ4ij4%d04*AoB1*^^YK$?UzyJ^oFo1vn+4e(n;5_S8tXT`LKlZQHaBL*^WlhGFn{tHRtA3C5G_-iarAY2?a4GGkR#;V(%m6Ow=7tI7W8R{eqg2H=OM^_ME2y{_!73sziz2tK34%>4W=k%ZBzZMd4OX8E$$C0HI4>&?Eu3%)t2Ti%p_W@fkT{rq7&G`FU%g~S=}`F5Zgk)hNfdV^`>cqBpI087dV4?@izxZ@TGiiZCd{Y^C}Y{Po`Ki-jYCXdycYN&AY_9QZo*1{BP-77b;7zJ^duHY%?l<rBjw+q*5{!CC92axXH8i_MBx16LA*Tt(At?03`O8TI^v}cV*+b|21*;i!Uk$v|AVu(jj+?VXb~uCBs6e9OFoJFKFMJ6QBcH5nPKh)HSl&0(({>RtXXZWQ|vyvK&YnLyW5pdiq)jD$TA%0rp9k>wzFCGeB#mobp=ygtWb*vuATx8?o~6oB0h0}^>!u)PVBcaoSJ@=%7Ewm^G9z9s6gn6Y*9g&iiC1(<OKQNltN$UpqITtOzAdp-ztbKKtC+hvqqp^$(lMkoGy2xF)!`f%;XV|m{<T8ldz*%k!$PsE3{#>u7L~TW$|K3fr|G`5VEX8y-miKv+3Ges|4lOv*VK03JAmcT3hE+#w3#ZGx&JkK@wHbv+UlW?9D0$-m=yt`m9gE8q<P=iL{?i|30mnjE)$fO;*1Y&cgd}`Kki|!iXM3kJ@cDlL2YCXxZ_tJIiAzOCYH9OH$CQ=*oI*@D1a#8%kkAsIVO3YVbVl6;-=~Yaz{A-!Ch?aO=qea@@kCZ3I<04bk18s>mKzA%Q&GME2QUAz9KpbN3;m^qi->;L(oL5`*FCUY10ARhT!{wB(iLj#h7Jn}Po5GY;S*$+R-ItOvDJKbDAj{6hdk`(`PD`n}SJ2qL~)DL%fBTd45VvkO@+W)Y_UA4?%U3th-EP8{A2k1~$OUR+czQ#F@991;gGZ+w?|#bq}_E?Rt974gx!`5hr~!MG3R@mYMmw&j$aqdT8J)-|w1kGE}L&4*b)fLy!vu93JP*$1uS1EXyyD<&T^fgn5`)qs^6NBWQHuz-|Vtf%$t7mrNJcZHuKXzUyqF(Ps=I`Lxk@7xeXqSLdAI3i+s&<XX0l7hMqM5&!XtoK~8-(wz~UvC^PUzG~<@vSEu(gZEjAo(p_9_ox-@=51^awJI4FqaiKDer?=&>A_Y^m68NE>6&lL58m<UhE8UI9Jt_dLEG6JYr!@`8QWdl5a00d=<h7sz2$(XxHgYjh8!k`v==H>iGNKcCPZgeWF%^(p!Vt0by&<{Ed5shyfLkyEDF|M%tDk<)a{>LnTGDVw)ol9_(hJquZ_s^yc_cBKH1Vm9{Go$Sf5Hkf^7IjAL^IJ6lw}%dCXA+ivl;cDB?_0zJVbl#Pi3N(5N4$^FfmE&9udf5<5nKX?ulV+=k}UMOlVz>O-KPmlkUw=`XTu$c;oU1qWVD*-f!UI6fYw^iE9#$nF2m!4_WWwp-)KQ$Axx%z@mCKF*We0j*J@Ic2ihIE1G=)cOFVy4(y7B;H7x3DP^^5uJY;!xuq9+kYGIs%<*UEUff@;m1olnvUsMo)R_)9;YT@|8^#y$iuNk1#I`m<sdmc#apiDGiVwN;gQh713500lxqqYfbAsN8&YH0m)fRMnZ+)M)9ITxDGM_(Kl&tYF3cQ+k-%DKQ0I;AV^Pa2&R)`vf7>jIGlab%%QEJda7m)D{~?-cmW;*gN1wOagN+g;)WC1nQ&ZHe5iy`HoSa(ySxbH>C%Ybw1~qf-Owkq=~#D6Z^o97rwmTCT4s3cnHg^;BVi4QvPZ3XsJY}YqFr$Tmg5TQbWl%E@_<vmC?zSjsIsery%ymqLegOf__1p`*u|>Ru7<7(LJ_Hj|KLfYMBIZcvHsE>APXxf-DK=>NOpbGU+Kqbw6Mr5YhVI?j{(V(rv`i_aln&V{Mn6ZPz)jc&|;w~!pigbq#Y;THC*vbyoT=<-2%TOOg`M~2oaO@>prqXfC{@JmoQHG=}=N3aY>{2h@aV7KN2Z3!BmOBUnX6F&G(RzgMT}`TCqvmaXk++bA^c6;4!;03I^hR2gx7p#2?;a*QvW))N3)LG3DqNe<Gw?Ti(KaF~2QP2_!kY{kcfS60%}jv%ugV!2La}_L!+Zz#{rF>>Y}4&X<YHOCN1dz}%$o4ZRBP?QFaO{2U;I2wU*)16PCeAbhWUNR@N2C2@$@Er=yn1h3Uetm0DhjH3q`Cz@;IB+K(M9`;7&Mo_ggC~kjWr_H+)g2b)i2?z*&O9pHPUt*JA6+pT6z(R0n?;7|RYf06{T3;=h60DRq8=4xCg9^d3=<TEiSWDV8=z0t!uC@?heR}lKGP?BnQ?^YAoLMS|Q9H|t;~0&0QDyeR$~Eyd(%%+!6aRAasJ&0EA(j;;Is^2ifapXa))cyhAVWd=Ghj}Sas>8i#5A2c52e6Hq*?uwGGChGrvj|7;hE$&*^7g|okypo>+kX9pdv6ZWsMZQg4D`k%SCgf2$szkt<(>C?O(B4n#ZIQ)W0+ah<$W`faWnQ(LvE-pc2QBCVCkl1aDb<G!jC8&R<+O+%Jitn*+H9;sO{)$$uAH$MV&>eJKhF2ZgpCU$&|(KN!aOC#^xU{pn{9sBe2xHi#<~KXnn14h$xG?mrh>0B+r8Kzw@aSb?oiVlc@GO9lin;Wp^nZQN9KGQ%K_8gU&x7O)YCqJ6T><?L0faVfKw-va#ARn8c-iAfEc&R|l9wKK;M*WJ2^&y!wpRo<9A&2E;Y`nN@qO9Fg?q4$RCVuW`j1BI=j8h9YVo?=V=Gk5;pLSiwzp+x&Q9n0z*A<ke!*HGYg0-+8nORe!EtoOOXBRvC{Q_vO8!et)_&Nt{{--Qyfl8DtlW^H<5kg(A~b|;$r>FggY$_mk>O68!Hj8($>Fw_X>fu-#XTlsx#LAT+k*{??YzeW}<%E--!ZNd?UTXI82iDS}i__q4y4Xm7wF0lU&dBs>~AAjqlO#jWQn(0_)_8Q}V9$%3{2>^w0g|hACo2L81)PCe@p?5F@a{<Q_f4u;xY$+gWv;?E|>3xTz?679fG^waDR+s~5wLT=|k9<bb8s%=z^ck2AQTP^TW_{Q_pbG5ZTz{^?cl-3qh7D5-%Y_eUPe{Q!y960^%SBu;<%sR24*XR4`?R<}$U^yi06#f!*7a3?V&AkMDq>jDwnH_gvho?oHiT@Tx3ri03Jn904$T(#yr_XRXkABDhyetr{Jf<M&LqY`Ogy3#WUmH<_z1kBl=Wt=>KN!v;;^vMW5WhQVt{aFPW{Ih-Y!Y?ZBDf{QX1(q*oHzT3s8<k)oL!>p}yJI3Ul_6lZ7)m<sq>^)Ro!U5NeVJ^Fz&OX4k}VMz*|SYx9t!=0^y6BChss!awBaQHi2^#)VzehK&`fU*Ji2s2*|V*r=L_OYMnzlS!xJ;K|DTHiFyAR*wQ!_96>k@Luh{DjQ8mr5s_Fle^|9)JP$f6+8JV9f7kxQW)D8P|Mr0B&05$H?<|Ph?@%{p6M=4XUr!KQej)yt;%SPM#d^rqzA8_YlTdaS!fR_vDd>uAhr%Qx?*Zm>;ka-vy%*mwK#P?OzXPFX6QQBW&UFWj%Oo)u@oh;r)_PE0nS4XGcyZ-7Cigl>sG&zk(P+_MBGVN_^m|4sCu2N>pWz%^hs0rj>c1jr9x_fT9&R@h9}Kvzsg#{Y25a*`Y-l(U5O6WzXf1qj%uBO4lqh&0V9`LEXh>Glo@GM9QOHPpUDtlfE1^Qs0?*z`-O3{&m3h!IzlgoF1GA=d2@o1!!L5rdqe*teEa=+=wccI1cGSh*5y_@tL|r-H~~1S4%_Uyv7jDleRu&BE)oLZ3BK?9g*yf$O@1++9Vf$KAut}Be*Fzd6`8!4)$(^v-L2>ih52T4mZA(#w2_8IA;aJ5Z@0K;<id@yOeUO^=#g1z2s{-<p`Z2`zqCh8Sc(&L_U{kLTM>Ri3=IaWv{tGp+$Fg4TXY`W-(vAyLC3hVdxI5Ic^!G(+=YVFOz?mt_>GE*s>p0pahFUD#?_|2O0F)CNq{Z>w|MqIyJRqN{9NX<E5rpoL%_+U0B+Sb>Q4|j^$CB1bOMniA$HOd6XlRm<YfJS3kLNa%nIbyP*_ztD^7-_PtG7q);)ttzzc<ApAU4MFi&x<OaTNB)M3JE5bPo_!`ARoOZ$x|B#wu5>QY$%dFF`4OH703WFdYq?nD0i?P5ccPe&}R*$^#5AfVN7&1_M&QOsa#SKRj;Z3r;JW}7&`qvO+y3{ncrRObhkjzInq9ye6HkrJUrE6X1Qf8Z|`5d7f2Q+mwQ(~P>jr0T796x=ezL((xcmt!eSS~IND#r2I!^UB+%?C0yd{k;%Z08faBOLwH6R`s^@-Iis+oqJ>DM9N~J#P*r7>>@(SY61FZ>O2TR=f0o?@^iozU?AC9Icy9Lc0*2p$m^o5C@keL+XoCPKFTz5g1U<`DH*f0q8w`BZK1O;I0I!5ys)E!-3k%f=u+%guMBAC{RXlX(cZi`@OpJB5pTjv8G*f>BJrjPI*@*6p|9BqWvDUaLRiopXaoa8*vr}?Ga2LoO8acc4afF!^U65`&u#qV5c`pF9)*1)QE59T-RhaoJA8X1hAM=WJpqPq)&mxqS_kYWufT5)>jQy?B5=+FllElS{2yT0g70aEZ>1MF`OjivK$;d7Ti}}W#-LL-*}g%f<J3jm&&7O-QdX1=CPrA!!+*XBg#x^Z4qhfrPD4lYrpS08UQ6k0tb(mpAS+eFhO>ao1f){ZA+-6wD4O3C2@9JMkW-KHirmPOaN97lx@+XqW`_z!SQJ6qQ<^E)B0pWT$N~FcaBMzbZHkTr78|Mb<=NC8<>1QWY8G7JB<hVHPcjc)nnal8J^%|HsrmgExHxXY3QfE2ovqT`L{GUTw;yY|fx!BORQpAo`3OtE<-sD4%3w2Q9G0i)1zpG>zb)Qf0hf=DnBKx_;K}@oNLZ9vM-jzQ-P>)^5oU3-u)1%nO>Ag<FF%Y=G~VX~8=<gY>E25WokhbaR3<KY=e@2uK^9#_-%h{JL1Rb_J7-P9#m+r)79$l@RGX0eB@oZ@VM9}pkX0Kh-szmb;Uat&HbIw`e;32!rNpylV%W$T2Us6DrVfnBS5jCFxe>7H6He7BT^2=E7V7u<fZ1NrUj9lUnB&QBn^SDy%8otZWnUsE8Vt53)?tj^>Fnz+<bsR|;4j^M?tiv=rrPUAww#=W*GQ_!g=i$-OOQzjyD+{+=&Ngb*-K8-ghM0I*vK7us&Ob~jAu9P1k2t`;!7>+u0dXbkfk|9XsbzSM?&K$0QsP9B1ll~0aOaCd_Myi4R7LuXyeOQkJu=wqJSW3#U<uga=Hw*E)b*D{Gda1p4K>1^le(4N9OwiVXg*Kn))w9)%A^<$s|`z-fzUDKRO>wH6RKnuhc79A#0fLDI)S!u-Zz{b`hS^5k-lTl|udHu?BLi`NrBw*J>&yMl2OoJ|Fkf8>@#2T1i+|n)y+ypmMMF-)WUd0??}3LoZSlXLLFTFna0?AzYiy&WF=OvA!3m($rydOb0&TTQQ6TFr2yaJ+cN^AKMg1Z!-B+pIb2tEe$zqDZo*6?`#wC>a!pjd`PP`<O{itoIxk4{&fuV3uh~BEAnRom!zzg)5l@PDSSj80i^U5gEPK*ZaWuc<tes@23i)s#^lw9T`TI{Jnb(;`!=~!m5VR{4~l`(`Di(}fP&NsR|tsQ2{L~GXrBPc8EDKy-a%x9;Vd(KCddQ_pxR+xtEo>g03H03#YrI!^j$^>xM8G(#s2cyg@1N7&i*OsxK==NQ3zfZ!xRA+{zV|l))1EPJ5<;`t?ug7TjNjXvW%8+)}b~+sxAFV366+*M5-X-puc4Oaj8uqxIFGmfA=y@6|RD3v8L9=Hw~g9UUJ*$qJJEWH67S-{Mz}#fYj4-lzK0zl3fSG?Ml;Nrr?SR`_l32PC718y<D>6Nz+7;LkC;dpCg{xwyYHlUPlb3t^c_LKL^A}19tO)(PYM%AYQJboBSL6zgSb4$`kp4);^tt=_Ah^g0T0&;J<l*lWCwQUYgF%zx(+1mr{(%k9QrOn#&?lAn~2(y#;i+JyqsdGlF9{7l?=eCiYW;=(>MAFD>$orB?7qKH8IPn+T5wQ#X8(-F~!1BQg1+5X?xJawSh&s#jJezPw>&RN-YwFL?$Rh}RefO7Y<j6?T37E&AFHU7O})o%0u7C)~BQLY^JelX#JUCjb!}i*-59;56jJm+7X1AZ|QDXs?_Hyi=l)ymp#^CDp2SrhuL=D2|{Otiz!l`9(8tU4zk14v8QbS;Bu-{I>}H;;s$IfWlp0MB=HfKZmKkK;+&%#bWY4kx$a{PG-*<CB@Q27S&eAYEuX{(DXD*$cq>l1d8U_xGwVmBl;|*<5^n~L7So4(<lKAH^fo1qmH-O7%FfLB(TOO%NZ5*+we0SVJ0G!z+l4z1PH_huykwM4SEVE&rZl}V2#If#PN9T40T<B^mfR^;g16on#PV_kU}XbVj)?3@}O%qg4AwqnQuK5pMV>V^4yu9?0i3)ND?J35<;sNww+8_biHy0sY##J;^{L7!Vf*SoT!o{+T6jRT{#w$*vnM-aHpA?CNta-c?hxZ1Bd38Bq`7mLDyC7CS8rSYbz!{uS|u8sjj2hjIkohTufgMxFVYm;h5wB9*GEA#~rl51&L8=IxkO5K_nVa;Yi&Srt4@mC7MTC2P7l_^~`ZIcb9t$K&toMs#wwbd(y5lVyUYL&X(8LAlc1VbV(jT9wa3;V%bsu3+i-{iXk0VB9HJAZXkV+75jrxJ8GU|E`ql7YQ1e;aA>(Ogf!<mv7m8bhG!I9BMDGN8p|fiJrMdpN(i!sa4;y95I}r$CuISjdzc6fr(^N(u}fHy41^$4Xb8~$aQGU(uUhywC>%D@`cJknWEk4d_fSPBN3yr7KUkT`k5+tJCR2+%L;OMXK(bt)d6W3vHM{$%`oMaKYn(+AjOZuve-ZFRHL5tok&jA5ve=ax$Cr}Ng>ur?exOKZ{%~D&ceMDPZ~Pf6MQ=#w)`s8Y!+xR=%{4bIzVa@>ol5BsY-8X%pIQAPkwH9ulApS+3K?rgFnV=+|0Z5i*gz=qB|^(tGx7soIWd6TP1{XQJuX@w1HdV^5eH^|Hu4~pYq^A5HN~m0cG2+3Qt_@hWgh|;2^Q32;$yW@11v0B*q6o*ja;;Zc7v#jtJ}8va!CQ}<z-a0xM&|TPJfe7&ag!k#O#V?Ss%U(y*SxVRl<9!5rgMld>|Kh={VU!e-<%C1jgX%r66aNlJLSJX99V=J$k-Ua2h5B!JNy}JjH=4FWQ_%i%Zc4`fX0B`D+dMv8KQBVm2{7J<+AUQ={GGBJN8cGK7#sSmmr<sTyO94DX~|zJGAbV{jISDS$Tm$UkTU+ZotC7-vO6^S1#e##%yvuAECE@>;g3GnXXWX*~UB`Yl{c?d5n3S5a10(*lDG>`WcTXtj|CyUO;!C7nyPS7<|fd?!T#N&o$N_vL;Dav^m2pfvV{Ha#0*j8Lg_%EygbTerA*R+;KgHhRlgCbK%Ios(poXoU=@YEI7>I5{?>GWx5E92VNSUx!rDE#-Bmn;um&$`I4V?M4p0iiPlsj>86y9u+z^06I~w&Cc}w#*rK1MEtC`8fps-hF2YAYN7;L@vxBEI*DIZ(X<B5R3Z*5B0<CQnt<Sl2=>`?K06LEt}0wvnPayqRM0M#_cUVWwny2q&Xyr}AaZu`^Wz67=Ri0GHi%~`pP{mcZ5)>WPkIo8=$)XY^T%wUb*5M#2y(pV<y!6DShL*7_2MI;<Vclwz6E(4r61W++PWAbMU?<3Nihx}<juPhrV$}eDOE;THQ1`=K!*#bFcE>_H$JFDs;h69EJx8VcZ!u%Zl@fb^$UZqXdelQnSl;PP)4cJQB#IkFF@u1h-2i)<7F((iSS1@A2V6q{+eKo%xcGfov!#fNu^3C0zYK7k*1eX4Iijk)Qe_GmkCoyX~!>NAD865I<q-pF72NXb1S`{*z;K(RBomTLq%1Xl)}PSd1(Y@6jxM96!2bAAV7e3eM)SoAwSiygrGl*k)={{$6;kh`bFkndiU`UVW?z>M<9m`>szNL+dIfr8N34&N09h0cba!>1khn@Tu%Hz6FE%xg9)7fkS_M%l)ve6mVm|5p0s0>AV=*b#oo?>y*?A`%rt&dsV^}GNnAy1%|^6_07eG!NKFDT*4f{kEMkM<j8b2=$K<d&@M}G7!h?(R^!XaF0&o@cFM!_SYy}OdiI0agBnYsOo{tJebcygc15sU%!c1gk(BzAQ&@jB#hRVl!C)>Paz_W<C5eRDc@W>DI9x4$PhyMOSF2eH#3+0i?;!L(6_P1H883O@>Q1+L9tVsrrJq4gHv2c0RaiqE!%Q&is3{n<AU#el2$>PGlpmDZP@8tS?3VXQd_L`sMXeoq*1bqzg#mB|8Lqzi4zI5ZSyCp4Faz9D54OPL1Jz|bo&9Puwwl$0j8Du=u1XN1(jXRM|{Y!6ksezb@(-oJkomj>}0c+VTd_XFGs&Et~6ym5IgLBRt2@B|d1Zm;6^UuSu0x<e5{&oBi5KW6G`2rT4Zf*2z(%Cb%px;N;suj9yOBJqwE!@x$S^yP-Q#sS9SqXHy<_;BcHmk?GYl%v<8?mzK9&HmsBo`~Ks~LRoqQ5(c#FbMn((3BO?9270$RW!d{1dS{_ZrYnWqK@*xIH96r+Ujf1*qnjLx^~eTa};Gl6DO95!WOW<T2i=FrOmYSy)eg)#3_6p)m0`8b^qR{UQ|oisI3pDwX9n`taR}r6<n00T7w&+vyI&8p-sP(fI1GFSKSb@a(8;&d3SE5bEU5Me4$W;!v*ortp1+vexRoaA2!%bXYo%u6iPlmH-84sxmd|uWmP?icM{jlWW@{bA(oWP<U<`snp`OI=;T5+Sv)+Z0<W*UVGRKPI0N;0sr&?1@ZdXsf$ey3W(T-erK-rB<*-Rlum`pA^e~#kY#_xydu+aMWbhKnZEc=+w{&?oJd<LiHdpHec0n@_8guiC5Fws`TdnfC>aBr0lDYO{GKgE5wE)XsrHf4WrtcMYHjw%;T2Py?BXAuw)lY(BgaqMV1E}(3;-_-BA>0h5IFE%dxem}LeJacXH!&x4JVmWdK~x^nC?*kn2PYY6Je;e*U^k%A^~PhmClh>M#k9xtol~}T@SI}v|?>!l|7ea2h_!yD$P}31?+{fv;=<_nCJX*wxBx|<9oU9u$EH71e!7r;$}HiqDx%-E|!o8Pij>i9{~8!RG1L>7{i}yS?dDi3+hZB5gb?XQK&PD{1Nq)IE+LJ839#~p7goA30X-NN1C!zJ4I8GW6Qr`aOIT4jkF#spL9grIZ$l==3F8n^dAnI>EbJzYBCB*;ma0FN=2vorR_{vrnphbww%hSP5@%&^#m7ycc>#!JB6mbC3(ib2SVdkSALFy_nnR!{(^L4?2h2fafcab?gKC-w6&|Uz&lTfR2#0<R5WwN*c;Sf@)u#g9*t!kt#>vAHK~O&q=+<8@GQR6@pNu%7t+rc>d5ZA76ddk(i^k}1c6$d5$s(R6PMot`GE6wZ55gcCM1MaGdHtwa(stbwvoaLI6fYLIw1em!y4#Kh8{3WO7TNlvYMEMIw>8PQ#2L5@8qKiRLhZ8ku3z_XFybgw`uPJ7LYSC@fD)YAA)n{9vd61fIrzmIp?cFG_;f@?|_D}e&Gix?L^o+`9R)7k>ivBn_+Imf!UQM3N;o%ye%Ko6&q1#(3dAS9D4Ms);?O`!hHZ=;ZEh96)O_BvKk+ms<2k*_Pg=w*%p<)n*o18l6RwHB9ToC`*xw2>+*)7T>24ly7Ipbxyte@(yfYPfSSYcG9y(PT>rQ9(*Y(nPnxvsYI?5ps=6-tMabSrSLWCwHc|T6%ywpzY)X1Ug{4!JV3Apa#5J>bKNJD`C}QviZ-m~X97B$Tw64F{{WqHk)ax9@MCtC@zF}P>-BWKo<BqGp@8o7pC{*is$sneK78y~9&c--W0%$=@xen<$0km?aHW~?V(`6uYZ}E}&2IiRH{oH>JoK@i#h<7#WLwZHaQ)nIr;~BsvkWgT80brGyuGM(#6+2i%q@pKAle%YoyAjj6#2D+v-pRG$!&xCfvgN-(lM9hI(XIv>%PO~+KJ1_*$(Vmixi861Kh#=_0e3CkNEmrSr({qF0aCezz1XVOc@)YL2oa5@xYi#XtAB@ZC|(Ae^aolPwPiOU5@{*VR5f=XS|bNGdVEB41X`dl;qI&wfU%4_aj9um&2~`Z%QWE+Dkp->fNK!w%VJiiiRtm$Bmxx~v(g3NB4cdrY6kh^iSrDgs=Ndj?g53}l{uhJ;n1R>$kVcpJ_(Yc+cO^mbTmC;38ijNFZAYf?%0clC&ndn%qpKiKnz)SkS2c#*2KOL<E^fszXM9KHOxI|^e*hv4YJmrfqRw+h6qbo9KhcQb|Tgl5I6sULnBy@b?<f<0hz3Z<Y43q!CF@61#dmyO6F%c-n}Dm`p=g-JvhF^Z36)0t}(vN<5Ob(7|O9kape<L?GShz3Lv4HCCEh~F8p(+uDh<MZ@tO#=MdP3CcdSE-Wqb+6;+;&+UMpty#*cuL_?6HQQ)u5(H@A<gF=67juVXQa?Sympz~n+hck-|G#MMhcO1sp9n7n-2MelA*HyYMGq)eFk)6Gyl)A~s2^y6_IN2*YjX5wfYUI$k(E%(;^1D~8qxr!MPyjSD7zz|T@(dQJ@|xxy*N#8ih(8F<delh{o2o~l0~sr12uzI?m_P;6s0Wq>>n4H(1eAh`L#!0^gL)uCNo51$Y;n;8<r>rj#m@YoN^!}KbLxrG)11<nDk38eLf@}elLA@XeN{0C2|&^+GNL$Z8Pr~m6_U!Ix}(XUA|?_p8yufpew`vgqi=7uy97i+2rvOY825%`mE^+%teWWl5a13!CWt_*DA0iyDgug#H{9Yu?B;Nd*H>N#epMmdW)fPegcTt81EEEVB%c&7s46!N0q3s?%~K+AsqzNJV8J#}7sRe5TnkQ@qYPw?@*IJ6eu)hzRVQr!b{0~!SeCw!S~zPc$pW<gt`P23k%#LYPx1fwO<6&fBBa~hw7j>-RyvHO^{b$$yteV10w_!TM5(FDby1|+H&o=EJOsn34==fT(Lqt%1C9c>rt8)IkjiwhO6F7a&hP{KNjOM{s+)W0_j~xR@d=c_P!$Z~f)H{JbX*g^;)YJEIItge;d5au*;0FJyl_SQAEfn^HE-z*Oo*mmIj8c^{{mLiKA0)=J*-73fg@eFQm-E-MqT;v-Z8ZqyiG~9N})foe^&!Dd*~85y#p6vEjxHuMnFV$QE@(8XM!b%w==yS`SW^h^!1bo83}qBhRkf18v1f^exfBo5H}Z#$w2|GBH7`zS#h$hEMDc+$6tjBb#{2A6CNB((<!r-h?OPs^A!)_L}CknItUz!v8p?$<gz{9(~mocJ>Bw|8ST@a;>^RGTiPL7vu+{WrHEOXJrNFDuF{UnpwGWF=r#3_1R~V~x;k!)_3&Ofl&N`jgBUEp!zngm=-?Nh^u+k71g64<;e2quE==3fiyK2Qm2i@Rl}VpNE9);VY`OLTQ}|Ume6ybc(>7x_L5naRhOR0gmynPRh$sS{c&j)>E_@p0yuW*s%cwYUDPK48l}AY4gq@Tgz%l@+<~Uh+@sA1$M|U6bvC6-CFTj4!i`dJgB)`h@WCVDR`*%+ZGBli+=Yd%fGKS2udM(c{&)~KNzM<@a&}0t|w%%M9k#l95=yNdn;C?V^U|ca*i17G+nFadJ`TiMtOcbs85q{4j*5M-192<6J>cf=?2<z0beJ0a2hhS`4)(FV7C9(z<1cMQSvh^w}W_uk>A;Lj{vfs?h8aqjX1#MEzjWk(BNMV#6YF-A?vXyR5S%V+PvP^OCGs(h;2O{_(cV)(wbR7uf0l*os<jlsv#Q{_1GyU%h<qV*Z<`v>mfJT^3K@^#=Bj%^+e-{Bh99I;(T^$|Jnm(k`fvYj3lMc|M%pLN(GsF}d?x98g1n2bs&^RK3%823`ftYY9)lujbE&maU#*-<-OpOK0H!?F#41;7GOo30oyBwJ8x*QOn`N}~&Pme)B@&`;0h961FBLgW-5aUn&?VBa+09j{J)Df43RnQ6pbU?Poggrb{823fAC^UFFo36yK7HuIYShq2(5(e^&>8iZn($QpU3dtmVK!4n82;Oy>oDWVw-8yb#2z7<-@c^k_uj<wq7X2PN|5354Hn_fHa=(Y|>i+3OjtQR;Vb~Nve93?W%4Hb$p*L&+y@_z7(+^KjtU<og(-y32uv65AG(XC|12BafaV0#d(PD)RfpLrqiv{<In=9m(tATqQn%Yo}3O=S|s+jp0Tpnk2@EA@j9+!6|Xi9YH<J^bC9mS~WVg%xI*`*>kQ~1i=Yqw=2mDyUwUe^+9i5e-%2HYj$&aRZc64mxc41rrF=FKY}HHp-k#b&YSq07klZk#)z0f9HEpmE@~M~NPWqC?&qWl>kv8usMST#za1vvezrvrtsZ^{E}(*h7F07>Vlg3G2$|-AJJgEo-J2x?p_*(Fyt9Q1*KjOqI9Ju!tj`%FX@3Z3{jy!Z)QL@uYY<O6--{GppnJv9B&B$6J`jU)^jE!I<i3+#dX0W>Zz^JgA5%1}Zi|-kNg*Ttt4}!E+<2(tS>&nK6x{qiT&0F8*m;GTvGXn`kl7F_nDMDP~jteW^CGNm~Co4v<f{d^JAf?gx=DAio1QGZK1$9fD*hxhTTo(vr}O+NR{VQK<4M@}Ump26DO#Wdz+|h_SG#YD$wZaRIB+h$q|e+%9J)D)8A-RO8<399^nTFh8mLEz8&gE{6!_<?U8dp7Rp>xKy^*d`?Vt9{*s~*!N0}E$$g}ZVY53y#g%^k($QnJnmY2Eo*7RC3c?}tNbisyK{}CAz(D7ZN$K2AvEYH8LLk+%WB=|3eTQw2M@pBZm6$6gY?b`s$}{h^SuDKP%{CDaXE2X;@RXWSeAdY+=$fmLXeXQDmg&(QWZc9L&%VN^*TtMC_xt62psH#v|ZC=n_NN9_!r`8q5C>wT*i2!la;ED6f1Xe2??Mj&Xhvg3{r)QBCe*2(%RfF5Hq@(CdBO$ioxy?P0mQ@I@?33v5f`{Ut!UzPvVt>*EycTCk=qPswExC;bz4+x{;k*b7FYsPy+CEdA!>k3!#UI!nlK5irVT|9KArvkP*>i+A0b%pyb7yOf6`5t1ubNCjwR`5TToohW9<_A<Oq?l8jca;X9p3Ze~&hh7tK^+S%kv;QTae=&|?ks+7;4a}i5}eNP!Kip+Dvg;UF6p|g(R8F+A!1I+yTu7#lakx_m+V4}?*_)haEm2sLmU155aw!XQ}HuS`ct>r8SU9U<0qGt4W7mm2aTH7@@>X^_`2fFrGrOR7ixY3_nB;9F11A)D6-8<}5Q9WoJQRb2EPFko}ggK{$kffl;x630F|Ll#+1+soq=}OKEHgI`aUT6_O-?6TGVJwJ}7oEW7_QIXqLOTXF5z8K@yg<A)RwGFEH>6T}YzGPKZoFpeY=AD|xO9ZstG=?AV|VQ%^QI8qo8&c(f*RwIbAZ|r{uWmGI%v>gQJFxfEGAKI(J2Ly|9hgY3v=7|&s-5lrcaSPDZ(d-Ikn6bFxaH9M9T=POcEM)m}cO6grAV$OOC{t*R&v{n<1yar{G~CPfYw5R)v{ah&B}GN)lAQ^~z8<6h~CVp=&+tFJXyxFH{RH2TS66?z>Flocq2o@+;eZC73PAi2ImUOrI-aYS^TV5(j?aQ$%D^v|u&kJh?bG24$Sdp`PGExf58cv_jlB?SefdXo#}c0p(Ib4M{(NQSw-DiEVmKTiJKeFEz?Bqtcv3Dir>)hsxiNs526i8_j>LdzB;dxh&tC*W<PCs8h8k^vh$*aNaXQ9lMo#^p%;Zx1#^VDzjLgyJ#1usGe9NVcaar;VMUzm34w}A{EE$q9l@8E|vd3YcR^u0YiJI*YG>!Qm`6^*d5=DQwxw9NsB^rUu7BmbphWU_q+0p1VrD$;#|lw^un_6<QsR0SSvwAjYUYRbU8D7?xO1TX`YOH>Uqg?rXhB)$|YJ<za>V2)L!t?9<skLTA2Ee(?<i=O=TMZ=Iot1PhPpi3YCeI0Xxu*gMp$fHC(u2Ynl{9UBf(0)Iu11?aPWJxbt9Np<wsR(PUk&PI)Gmu^r`^hed6+#;4>8#bhE<{GGV~kI5Khtj(Y*i`3V`W@W@l`xFq)E+jcu&}U`9%keda2RfwE3LVJG!^{y?N+r`{0vfx3(j?&kekRqBj8BlJF4&w|Ir3_R>IyUT4eEkfk$`j9*JFlK1^nz>G$A)^_TC~!JD4!`wt$3uFedB<cx#|23UFOm4gW#z1Y=jC09rIn&zS#_A$w&!;ET{&ertmvvem4(i(`5=NXw<sll9T?VvXAd;8Zrl1aHRCWvF(~P=%oj^A@Fp9!J)??f|rfLLizzb1g%mr%wYNvknq%A&Ka$P>JkG5jo@+8|xS%a67iXa*)}d&Ak;%108Id5dWlEbCe}e4ihOsAxdzTDExp4;cx;W6Ah7M7!aBi$gVT-7{J`pTY{CLuFFzTBO;oQ%jV}Y+u3h@Hjx3nLw&DjTuAwRp2!pQmOR0#aTYgIg@_Xi2-<4?WhsUMF}aEX>8B!WiP%Y-`C1EyK{bhTunfA)fK%gY2<0|Lxj^TO3Q<3&pKT4Mg0rY0$pc5$4)Zhv*eizQD-{ca1rD3|zw9oe@3VILgE@6>Bg@@9Sq+**O}kCpo&qmlFq!7l4J67n328i76YkdwALYRmrc+F4MbU>!U1ItoiDp{<*`zKW>WS((OutQ7aKyTSJHJ)LT*m-m8HAhO{is$)#1dL{jtF7*3Wi9O=Fs6NEv?Rjn&C@B`oj+T+n<NL4MK=ROEVkVzienRM&-D`hNgsm3dch^dhvK$*Dn^==x1l0%H$`#m?LD^N$7<;2+P<or5icPpw|jT@)DbqcdCT2fC~^~|5Ka3*gYf=BXSRskM9egL+?MP;IWD?$i0oivX<_LBv^Tro@nz7ehS^BVg3nj2Zjqf2&S|yFdbu%{6!u?W<L<oStx1rt|Q`?89Pa3$(!7)!mHGQ&6(wMFg9P?S>?X6qpIXXg-8p&1i0fKGeyBkhkrNmBA~}a!YIKVSqaq1sw>GaHyqI9oK<E(LVs#P)ali5O|XAqt?cB-Ddx79rh(6R5>Hr=0|9GsERN(c5w+-MmQ1Ds^+q6>3hG9*$Bs$cA%*Wvis08X*s=Np20&p2@pk{NJwh)y`>cS*!uBoAQwqg$n{8AfxHIU16j!Org-c^n*~3TYA3>ZO((<}dZ^Lf1{f2sE2L=2+#kwJZiilJNV>g<lOfLc)ZH~p+>Yxx5s<m+#im`F}3CN(ueh{8AU6Ci<)OXA*LVu{B=Io-NQ3+cZJOu~Dr<9|Ub7^x!K-uLgs=riS+4}qyKzBDm&DqD5(38iQnlm}T|B{clj|?yKa_5J6;sb8qxrpC8NQ6iLfc%nqWL6NvBhMX1FmaFl8H^df)`O3F@XM3eZn)XHz2xqFNk1|Qvk$7DTw<*YnnVXGSup5yMXVE@sfI|_ufXsYZIIeRr4j;*PtuRdCfHxCA5pm)CP7SS7nEbj_=)I$&?UNJNS6Q%nd<qKh{2Xf!-<{{B@|8qOhtm>_d_PSKtxC-Y1RtDd)@ouEKk#pK#fY#b}L~tIR?52I4MF8^Up7uE+HF*hSf8Ul2k|6kfW!1wQzdRPfl}+g4b;z0c`-5$AJa7rR8ztGloofdKpU^R^0{Af{A)5kQj?c#b(g8lBo%zO>6~lB{8bFA6o*64`?^A6$*5t;gl6&rNP`U<U1^nWBy0-T6wvYP7Z)K?kQR92WJL%@~Q}Xj=svPhW6#X4nf4trK?1WPAZwbxQ%77FETB=*E)=3e6tmn+ju3H1PJkowh2xgmkc0vR3X7kFX>X5J%x&?1{+4xo_8vnC8Mtq5}TYoy2(R)+@pyn=oPdCIZi<%Y|sjZqYYqJ5KwY_qn5!GIJB83Q|d`5iBMQG3DKr38|7|vTIg_jvncQ-5&CSFS#qcr+E>hpAY~G`w-@Lmmz0nsZx&=iQJK;pPTj1^HeMtsvh~?l_!vlHos}n4*m1SAjs64WgQ%j5AoC(XT4plp&3gQ9ya-IYql_+t{g~rQB2GwBG7UxDYXMFuLH?B;_Ve5peR_OJg}{JCG=1m42_rTKaa}p<7pF)g7<UL>tI^mgIifvsdC7ACiZcL@;1|&l10IX|HdkY(UpXxZWUvC1p@$m&8=GR$&I#4aSUW-%tk@P&#1x!@lBGzD#DZwYpX<}J7kf4#YlbXGF7d*LLHa}Vtu=oPO^n&nES(AqzGYZv5F*hL)c?mJ%&f=sglW&;{3gJ{3z|}H*Qrco`^Kc<;^@?9{dt*c)wBfuwd2MQpmXnWg!EZ*9>DZ1df9F(Nd)wSVSR>GXOfGexARbud;IUW-}nh(#Gk0-G&S-!PSx;wZgsx3+G`UMLXVZeTt-#^Ic*T&x6nA)X+Qx>lLB<c0t(>lCqXc2Ms2{rz(BPRBglf-)WH^RMc_YLb7dM4v1w@N&ns<+n;Mt4lAU{83+p$V-Vxc|y)*JRB}w76VId5ZfKmd40(Jsz0u2lzb~rAH!{JQH0^@tnPB<Oy09NVX5K4aXZ=ECBk2Kck=%>?K%IrrSSU99haMW5SbS%J6N+9JWA|O;`h;>SAr76`WqA^@SRG8b~A}}Yz1w}Oh<St+)+zFoy#lYgSE-qk5E<{)snFtNWLBMr|>YUhFDMh-ZOe6(HkCP{>q%c+_b@@@&2_+H<r5#|Dw$@pxm1-vu^cHc%6}3b+c#EoAafP{1P(b3)MWfk;xwNISEQ^8y7oLkw#VF20bH9G<kR06-t!dx_fn1ua8+ij6FjyIOL?E%Z=8l}EA;PZ2gDr}rpU_V0Os#Q*7CLHKTt+y?my=qD&^5L*f;9CVgyB~n##*gKZ|tk@O-4{P`6DAz^I6;0!rSF%5eviwQWR;T5HpSIJfmUu-Yl103JsNEIgQg)jd`hErWmu=Qc;$R%#fbSxRDc4(Sr~RRfmFkqk=U0hfzL3V_6jN{@A{2psDEzA9X)b>tu{FQlHGjDZ}I2hog0rQG6`%8)%}iD~t6FgKFrKKXwK~>LvvJgW7-&nqY(zMvT@~Q=C&p0TCUA4$fy`jTt+|b>ctMhs_DPR0awb0g;gpvR;lvYq+^z1*$?{crGp(b}up%rg1#*XUw$s;79A#P0@n)i!fIEiMmxrYwdwN;~^t*3=0@h)iC;DxDJFyqhTLub<*8KH>bP$Ev1!_(i$DmcrK<*Ep_raIAcfm&^<@@^&L*Hh?*T0tSuZ!Cm;+K52gbfQK6@URcVRGo^IcS4ZpfO=xN-H1A-%Zq1K3)O%`bI4Ws<Gi0zH5wx-yudMaQBOf?^tbun7n3a2wnM2B6~{ASKt4HzuD^4=LMg9&D#4JUax6c|gAQrb8M3;Oh_1Z;$Gab5C66a2z2HlC<Ao6Y9A2Aab`MnbYTa#47?BBGg97PE&mLZAl=4g``cKpGNPmZZV(Yj(bFJ8)gDg!WX7)J+nyMm47I-A)C8|1Rr&);A!<nq={faMhRp8;dybRaesHK7J>oo8XCN3&MvB*70<+Ym)BWN9r&xhCdM1+Ou#)+^5bVp6g0i6q2#Jci9nq=gsfVufqcf>@?C>qhbvZ()IeiZO@MGEo+Aq*ti=TeJ5rP$7@ICf#2qr;@Ifarr!u(_KHOqIM)G%O2WBp#i|B;fiyr|DFIHmMn5^D2^0hPtuWk8xmUlYs1`Ms{UGhypRbv@sre@TO0`-oRa+M>RCp>ZiA&Mc0<1Z>4PR4V(_0G<uF%%`Ax<ZO{ePl$YSi=Y)?QE4^<b>_6V=+O&QPBKyMLY8#4K%bI0v!0pLQFGC&tgKgS<#}F<iR3l(yKyvApR;_rsRQahtobIAh%1-Rn{z?{-8{s5$RRpDS6s`4jR;r<$1HV4g!Rn6B=t+Ao)=qJZnc#V@bAe(BfOtA16;9fN6iPTvRdAg)XAfROa=hP%Kv)5Ew;v|*vh(V=!wA}#~4>UttV9l9D<b6JBb+PJQgFQr?r(jz9Z!27D}m}irbG>}j6-Eh^t76=UTWu%UJK0i7KzUb#im;Vvmd8N)l7oya{lcC|GUVlFMcYdYx(-U4)QiBO@97|4TMH`&kakvmgPkIsCDQU+lLsh~_UyR=G6~b9<h4L%BF2fx1H$DE(?$+qITBmgrI{1fB!uVkR(>+`3#67R>sgK78*VsN638{>P?ZOwPDXL7rD$Td>m_B-EGN&X~9M*QAJc)^mLWDOayZ!u7A6sUuJ;w}lg?{fMOp>m0ecBeXq!eyM@w<@+Mxj2ZIL{*t5+fC(vs8wCZ1y~RSLq%ZIh{r7%grcUmJBFsQo2LzV-A7zoh+A~Vprdd7m@V)7Ck)pMzrhc>E7e4`9&CD7U>5nk}iMk=}`1-=|-3z9w_R;6zfM{4}|(eA}k$<zBE8c`Vq=W-PB<m?h804ztB;BO%GdYymxo%zTY<8gEKNBzJT?+PRy#N<7w3baT!cpi=(<@6gHx$u<bX6<k5~9Xk=AHNP++qR4_qT-~gZjkOZ)nVu@8SGu2vS7W-X3?xnhv%6~)>!J#{vkpC;Omf?&C_af50Lk}R0PDQylx=?Ow+=tasny60aT?rANyAc86Bh?i!Fq!BX&=L3L(;H89J(tbBn+D1Nag9h|bLmahnWzEcZXmAJmTQ2x%-<NB>|JZdzZrh;iw}`5!k|y8Lsj=3#<?*%ZxF6<DG-BP*A+j0yHKCE{Iy<ZwDKW*{}_Ef7%z10Mr8c6p14gg%52Oa@c#4`gxh;IlHms6X(@|03P08g-+q%G-Rrv<sY>N!zaaO!0g^95*z(EuHr7ewJB;t|<HLJ1*xkr@)*X^Dsk>7MWpx?bTi<&hQ-|_ssMdL8WJIu$tIx-Uc;=j>V~^uMoQlt&*@#EFtwKDMr*U+alZSe70=4F!x}WbN6T5ZOg_jPQB;`}b>46WX9_$AhaGb1WajyR9*wkEdoeP*w7%D1>VSR5#EV$dijqpR*rmGXbS1a6z-2g5}0L_knUf+cM>hlC7kkNuzDJk+U<l$vEbu}8k8h$4dfnx76wmSUobD+nU$T<mDy00Z7D$*lZ`Qi@Y&xq$=k*9BU_snr>U$GWdhwz&W8eEAhI;pS98LGNJ-XR(4RHr+)VxhjxQ)TyE54w|i5!NYXs2i+HC%H;0nL?oizFWtM6NidycK;MQIHRT9F5BY+T?a|{+|ftjeCq$=*IPk4bU(#vCz=I(_+W$6!rgpuR{HXtwGz_*m(V)<*Z8sJjFbw6@;^DU|AUhK?4-(Cp;1=JOD43+X{nR{{F7ScbQmWRhv?j4to(d;$3FxQTri)cf&c``1Ih7lf(<FRwmrf+-Da|F!ssM*rc^?q6L(T?rW&J1Z;J<nn+<DH+6nZhFIs2e_ji>}9dvhzq&}&8cmC16)g-L%4$|s%^6CFru^-V*_V~Xa`14(SXWvdL-}0q{!)&JvU1a!8ew7kSEe6r^LPu+I$bc=zVs#fOm3P-q>zn?ZyIt*l^E;;xIUy*SwaQ76IE{1?qjd1%o6}AxvDQdV99W-7Ca`LRY-LhxtxPm7=2`2vd>5yqk#=-ftwdrc6<cRzLJFgtHgi=(R9tOUid%P7X&oJ5Q#k!Qwx_$Te0I6gO&BAj{!cB%LZ?!?bTU%+s+0{O^yn;YSf7%WPUkNFzwN{4WOVeYoUj{yOE<CO0EY+&JS5mQMu|sfW7Br;(Bb@kQSziw&e&f+pNXi{_Xs|l0Z0%4gD?Ob94L~ABocu%O~WV>{`5gf)5?xy<VZOlRS_Ws4JF7JKp+4EFc?UH0BzfwU$`-yh3En&Jk$W34<wNFfu(M(;qHG3wXRQtiP`9|_bbgiJ3rZGtoI@5+oS+_90@WhkNo!VHQN9iRKftPy5T_Okv4vY5|Dn6S=0)QrESh4e(2%bwc$UeYBP*(4q!ltq>7pgWYDU=w58XhtqKu!9$}|-{*J|LN|8J`MAg*hfZOIPHbPBxGZ;yp)aVDVBO1o#PJsvGqXXEO;@i|f*bS29_(0N}>qk^+_2UY)3LMF|40C*GI9-gvs}DRQ!^!y8uRJh;tPQBVI4|&-$3^uD3B}HPK0)~)5Qr^@{}Dj^8p#%Z=1?x_<C#&<-U|6R_BG|BS%i|h9d`BLiIoYuIhcC3>42Yi-aI{M=i30r`+!RUMhe9X*RY`Q&PG_vjwHo88w5$pD-6s4Y6J{>5dbuegIP~)xpfnnT32428M|hbxamDaBO{7oxO@QxB!-W9i+||ad3a6e!O5KrOYU7a_p5Da!T{bm1T;V}*R?-maz!s61wk-Zu~u=V_PwX(JGg5V+x>;n^bhete{yh1&M$V<$Kdd>Gu+X;F%Iqo6AQ36krWt6?b*Y>2C{l{**E#oM1=nloYHj3KD9jKvMy$<aNHb%zteGE?Ry-rxOz4Cf_1n|mEX}ArL?&c55<93PBo#xQI|zr07b}1^Z?y>Hzd{7fLT?bpI09EMqkIg=~#)cpiu8j<{Uii1?@803Zj{%mRJ#pFaSNA*Q!2k&(!p&sTIKHQH%S<Re{pHYTMuoUQEh%^aK#fu0)+urxVlL58nm}tHvAXB=g~gEbfRhxo9GRrXoZ)Ntr5kx}NPWgcMg91c&@hVs!wue(+D|-47fjW#N7>k?Q~Vg_(M9i_QYXE>tARDn?tlCj2Pos_+Bp!7q*lLR_kZ)o)%rJj~L18Dc>SBVVz+j<Ew277mG8C#}cjE&4MMC}TAm1VeZ7W(9HL#G?vRIyHwD9fannZ9+$0B&@<s4?adVJ?kFZK)Kz~GhQ}**G?|n*Kl$S%=CX7UpCoFV>1ZG%GuQVdwKIuiv2n3tiPv@12_?5wkqwtDm*FdR+X?b=wN>OJB~yg4ZD=nq3&86$s1RU?GKLS!qtZgafR#z?(S&NxIOb~6TX{sb-#M3%yOWQ6QWY#;)Kwt1334;$zcd+BF;CSTmFb`scvpwY0TF`!wsx5#B1$}gQA#7z<#UNC6b!S7ceOgz>eIdwDkq4uTCsblQeakddTyVW9r9D5c~!ioY+O0R#ew9hC--7Sz`b3Nllzw3ao#$Q*lKTMG_sw`V8m<NL<0(!8s6D@0}S-I$o%W5S>+}6Mhl2$xXZv2CbyrH&L4(czic#hcQiaT6u#E%7320qzcCdAEk}*q-!MA(h(D5V%WGoQcyZwP&{$BxcJ^_zOqPO-?QO!(dd6GTFc%6L(EIA$#G7Vg-*6q67wMiC@+k5Jt#tObMQdt<Gn1kxzUS6sS|4aHmu5lAaM)n_72{u(gdS2^-^|~iQ`y;rX3sk!cveP2U4Ld*GG3=|D^lsBWpX4D{VnDul;UZbzekbY`;3IjDh(Mxj$Ht9yI0lN2czAFz4gw(J4|m<Nz4ehBOJalp9GHfqLF58w!lzZN(QKw%6;?<1$MZm82$t^1{-N5j58GstpZTk~xS`pxrpTf%2=6NB+*5s@VekL7;-5W-tyO(4WCTRo9Iwqm+Cl8Z8i^b(2JtE1@&9g)o*g_+AHuhQN@tD#i((rse>SZKirMz~0}pHg5<N^P&>RouNR-hrLG_Oswna2WClpcFlEmfkNH0`vL2L<TN!_Q-Qqd13T?o`?p%e2|Ap^)9n8PHCT@}xeBVD39=OgeXOnfyW>r2kcZ6=E*Mt30CW)`py+8H1a90i`(CcoHOBID^(sG3zgJyR!NzM9Otr)+3*0k%V!U&Ho!mx#OQY9hGgZFaW^=Mui?Ds(Qzz))27*0H>;Y0Ew_bDg&jN$-;Jy7o4uHPd!0Al`f}2T%YncKDw^mI{lP1F+cTGXaLTgFtt{e@(>cvk|nw@a4Zl<oVQfz43kewCC#XpF2uCnz^4!L6JokVLzqgnBhoqW7Zg&R!-{w6|QKCePu=ni^%a$;h@7vhP1?=_=mJDm&v>1pwsOEs9;R)*-H5$8&Fx*g3;jTuR>iz(^@5BlX`zP3~9ev~+cwrj@o;`h=@(<P7PZ3Q9qE_{ORkcgx4WsW*pklE2yw9Y@pTptIgo-<f2fl^6<nOUWB(u^1arE#Jay|3b1rSnGwP0htS8%*_ejU#($yI^18L`v5uCNjxo1@FsPNoPhr<W4Iwwvo%56OXOZolmUK`;@5EwAG~Nj+hFe7$C|3=iEQmwpBJVXn@*YhjRjjDb-ve5Oj!Q99c^E;id0c*jdU^#)jFo+sI3h=kDh=S{ldcH}+z?@&m6=-9mcl0V=~CyH)}F>X@w{IovjSIG)~x%z0{SQdiKDJ=qAVqa9n;n>?niJFQbZ%~rNRO@BM(HK&^YSjyG*w0S@<)`apWoYeka4kaHzF^Yhh>cb7|tbB4|F(XEd?7qS)azrtG@X2t0$Zpl@ZWp}`{O0bc(VjS>xv?-w7ONI@f7EOL>LIz;scVwIe+&qoo9Fr1+^R|Q2X9`{4K@vI_dy*g-S#Mr1g&trht#!I!P@sH(#dKhfHhFsDDq~*tl+8b_$DuTWr9ejyuI4Qf{a_UH$ba6#Vy0vn1;;i!1GLnyhcLHsda=!2d&EZ_iPWMvx#?v(V8|_EurMv8d|_rZMBKWg@cz6gt&$2<s7D%0&KCDun$i%Ie1(MLBdvO?%=)sz!?}Nn?nY?4KkjO5vbn@xMc_wLi5bz_b|fz$GJsve&qnGyp1`JPT2Pp<QHz3y+a@DaAPiqC_toI#Fo#N4`aH~I*Aq+toA^dQy`SGPR!Lsk7NkeY?}rnd6g@B6!m)2b<ubT@?ndr;>x(w^J~$Y5myRL7#(sIX?84eLD*W^VLy}F+dD&t2x83zxLn}kygVra$(EG$*X2T!ZyE$*riL`ZfRRaFm6-+-69||R$+Y;b7L(K!;B99i^sMHW(74xYe_DY^DLm5<fkmd=jT$Q6>w;*IJsjLCL5_c@%X2pn20O${LkFeyNPwACWQf+*C#)zBP!samV{vTz8Z{ZW0P)G_(ripfy!zI>g1cr^3L;M{Nnn&H>(-D2%h~k|T99SgFknosv||KTY~|Q*VC$cR^jU@y7-EcKom>`if1AyVbPW=|JtyC=Lc-%VKMz26F3uiFRo{F;&0QrQ2~=!gBt7tymk07ZiSQRazc|9sXIRrj7%_f$xKl_e^Q^>*q(L2(Tf$GR1q*R=@_Vf#SEtQcnnfVOvpOGI2{=t7l>QwzJWSyb)7A7*cM(&+!na{>oaXiK4>Ea1LhV3842YTP%CBX20W70!Ld+DvAFHc|R{yC9g($7CkIC)(G|;CDzElo;U>F7>thK0N4PUqUzbHy!Dwmw-V7t)5Uy+Xqq*5Ox5|ucgO8R}jic3>hW9SO=rjvsh1R;u>{~`3{fUg*EBTI}_OJ(Mau&~)vi!v!KcAw2gtE3kEwZT`*as6`PJz>%hW&7{vvel?;;;mtgYXeh@i}XA=byCu`GNjlh8&r(v2{798vYr~oiL<7;0x}+)Q`5|vwNksT_2Bhirn>ACz$sT#69v@J83U;}hyi5(vaD2Q+@PX{tYMGBu%{6t1TKJB35H`kE5Hw%o#%slbvKluB0VQ;P*Sj!PkwQB=oj%hS=9kHW^Xc8hPZgJHBCf;eN0}6q&YctX1Yx=A7=CJ<<iC4m=Uw~j%@8dsZFhqYfD5>zk|Y243r7>>)dxZpjGFP<e(xIY1tobI{_#bE~mU~2nb_56^v~G1MWl|?&VX>7(meY;j?ig0((W#_)Ac6UFg!=7Wp|KJdt2DZ{)Ka1tf0pixsa7mk#D$KKvLo4}(UVp>>H$YlsA=2TMAblHW(EH>Z`%;{_az*So34dbu2lJQSGR31Yhjf9ej|Yp#BJuCHQnXxk@79mCkoBOie<*vd4YOh>|Y*Ju+6l_^#U&h_o7*A<%p_i~b>`TQsNE4b20jU+G$QZK#DLe76d$EgLAmU-DZ&sOSrd_RifQ&-hF=>uI+TPnW5S3D~dA0x7!086BKD_W(-3W5>}$t&nP|9B~oU%UWP@}kXC=dWs*O3Cq?%fbV8%k9?`S7@K=bsANP0vHa-;MstrlEc6*a8eEm`h1jxHDVkxeQy<ouEZGNS)G;2YSUc+8&hcGX~9R<uj}JuK?b_zT)P1U+zU-ndJa$OG3M6ac&}C@6gVU0Ss+~2K@3`CA17*pU;(L7L_pK8FH$wts){tPc%j4NK`K9LkRc<5%m0p&Ee|p=KH{HCcCddA3RANWWVe8jfvG%YIT(Zr@rB&w5IO_h)|*Sxca)@{gM&4|ZcmWy5-4!{sNUIpp}y7NEUA*jNNLkel*Je<@_r0$o)Sv7t`%*mVk-Dk5KiTy>Op;YYG5}16$4WZ2Yrd)DlxPN)(}d)O{sd)xn&$|Qy+;=&Ce=gE#>DhO$)+W^IiOgn=d|rCfU8;MwYI|$YQb2In$>Bd+iXAy}@}vsXY=0+%mC~4ZvS6F<{kNl04ykJgufcx_V;8!Q3o`DQk@WJ4_RgJR%4IoZmSZ-AN%syXwvf1uV=?Q>R5Zr_Ex`Ey+T{K~Yt8vEtkupq4%U+5+<V00u_m+X;fZ<_p$>+|)nTQuFG`Ic1;2O>9TFXqM4aTR-6uWYl#p#6AEv;}prBOhJhu+Aw1eD{&MVLaB`p^J^?<?M;dhyyZ3kB^#y_mQ>1*mC-;2mj~CA%F>jE>mI~iOx0Sd!^A35>^k{_*(15tI6J5D2BZQ~wKB<949)lFlR*(i8^;w7w<93a*csyB-I8cR8JL7A8FU~pOsas$XOw9E=-Z2~o&}HMd9v&{=+>I|W0n%j8EHmk%H+Yj`=s+QYGizj35;~BLDbX`o)+TYfGInxHz5ZtVoH*MxK@5fI@feS6{si@Y;vmfn5f(u8osgkFYk+e#Gb4Y2e;CqAVM@?Msgx(EzuHA>DAEbB8Z_>Y8%%-T1@<53tB4Sj-k(ROQx;UA%@ok#$gZgc;}435@6w)fxPYiYIv7sAgyvuLkFrAZXIhVwG^A5Wp6vY31y4?QiW1G{tm^K^o~NF)LE=mp(05CnmIe$b_~-{r=0oXOBn+AaIYXGe*Hq8i6vju|6;#eh_S})2u<RUpZ3P6h-CsEM%Ajbl0R^@8e}OR6Ea^Y*K?1mxi)a^0=X<Ev{og2=0hEME@*DZyW+8gK|kDd_5m+j0Ud^<aZJ(6h|XF05>JXcZHFoTLbMP|(}&Kv9*5bNRPu!^-@dKqR}vAok8!&3p=@tw>_(enJ3EtETN!jQZ!_Elhhk|^d_F5qU+IDW{!cA>RX3)KSIN!B2GFUMaT&`JBTq^m3|Ol9)oES;?ZlhvH44h;_H9Pb<}vN}0>81<EjFPpk3Vk$Y;uxyiC{T07RwudPv?U1TNKB7-3e$uAOj{vb$?pDzAg#v04H{6oAQr|nui)t9;T&25&y>R`eQ{^A?^uCuS7SYcq^X?D@gBC<na@7YX~_SS!vkANvUYF+WCA_QYR?NR<Alvoqe&sS_N~(oj9XMoQ0chJ~XAs?`*;`EPTR$@yz}$2$?J8<fervNnxl$3&C@P=d&`(R(y$y;|lpkm5barh^?~nv9A*n?+Q14{k?{k$o-d-@n9ZZ%(zvZzKhWO-i#FxFs@I!vKa-Zp-BuRTz5cW?td#B5{X0UvNDWGDm`PJdd4NK|EU%Hg2P2O)$7e$%A@Pj7iV1B35+pPQTaO*!2nnDVw~7-<1U4=TznRpIXJQb;h_>i^dW_vapgKK=HLT@pCctwj=&>jL%Y9zQY{FIzk2uW>%If`=QVK7-2~oo(h3lFz@)3%&XAI+M&Qz4TzVkTv2(lF|D$wWu9(@qYM?J--JO)nR}=Ii=NuTk>_B8`6?>Eo1zo@(+dQe2=pczvcupNdjB0cEDQ)+mspiXe1Ck*Yd29m;-SZ=H>v{MMTH?p;L)6vb0YZFBs_|H}RJkRtx=sPFd>5-J#TNxcGJFwq!GEP-Gw`QEg~8%g1$%+ozTH-d#j)kKOY(4va~@mcm;lY$&zHAt)I)3GXxj|!gxn7R0xpZ@$vt2b5HE!U>DQ%+>N046s1+V#$Jk=m;xSUAKu4RbFbg6uqRA}_0+gI6EJ@ZzMlV_J#+=X%#4eZFVe0y1WI{+WJ0NHFE2yn<m%#8?U4D0zB3njGqKZce6vEK&kWA%kxLl@#W6%M-f9wstUIi2y_PLAsuEP%wLj2GZt_55vk#z^LzleuYqN=uAOsY^}QJ_K)@At$YEj*Zuls8r|pX|-OE=HVgG@C;$?ff0J&PX92lV43No5Nv<E-rDN3YV9O`PSj3Sx~t}h)|5RMwK)QGbF)1iHIV_R6W3`sjM%?yPkE37;`77QqKRBPlCap5NQFf4(tXs!w!8pd4>9GK|q|w(^*C6x9W>p2M7CyjtJ|*IbJdjvBWX_UJ!!=+*f&qw)<?Ba&l#e%*_ArrpA2<&%P4<B_!C<+xP|Hh?*bU3svL6A|eGkeprfv?JyC2b7<nSzPrwMD=8)R|0wZ{Ad4Ky1_v3o;@}=x!)$=13*AWxC(Nq5J<?e<Rr~X)(3yWeI!<xvl?f^${WB};JBw+BCC3p>+by9=OA*%>EscI+xgV_S1BFMOlG9n3!_(`~umGZJ1V2NESn%k6&2+>*f@u!}W9R9b!O}n^ZSgF>JS|CDQ5%6i`IX;u3{7Sp4nf>+oJng6!QJn#U?4>M{-J*pc(qTp{TLh+uO)ynw3_vDh89$JD-tw{tV>dzt55M%cZLz~+dn{m86<3!Jr3^n4r-3KZh^9*s`=54c+E>Ab(&j#H42_59CM{8y$5IV`<>z4Jtn<DgTJ?-1-~)XhKv4`NrZ4CcbMOCK<E!M^arwKGKZG^x*ljpDALmVuV_GMQ7w>J&em|;q+8EjU*AiTD6mKxMaRy$f20pf7@N7^M4c9tB^J*TmV^aF@WwxL-X)9}vSA5it^#B3VyM)t`n4%);<Js<8BjP58R>0$h+t$Nc~<nmWW*c0bGzFsFP%tN;z)Nukde|NV{v#DFIJ6HYtxyKU+@ijIdLF-Id1e)qT(&Z0o|J6hAL#-KQFhR$lFZ|m4JH<rcf$i+a=X=17gMb(K8^17w=*uD`lb!mfnA(t>$lPVHYjw<PeU&hm)+^)#%x@96hf**1o7B_J`cB@2FdM1f`65VE~QYM<${J2Co`G-re%SLNm1wtG=Vik0wGsL`=JgdZ=r!FfEKmfx00#v$x^8hIlOlk$FRBV=;z^j#g+~Zqo7rR1H5@8FR$bKHWnlFbx?_^YlxtZAOcz^_PWdhCB?*{#sTFK|4OqMRip~V!|H;lXWI#wdEY81HQF(jUA$47EE{`{zmUc#N<mvAhZ~?Yop>(!l{~Woj>x3Gej#I5)YodlmN|MyWneWJm0}m=N3-cIpL544WZ3(0f@!Nw1A7y88tKRW9~6G1f1t@DKbrU#{`Enl$fjiB1#PsC!v3cl2|t^q^7J1&**g?K$eY32<3o{GUjj#$z(?91HLU#&2b|eciBR8FcWwX>88k1m1{_`FNJKyYA>@y9X0sDet186lqet{Cd4_*gUR=waIu(6SH-{$Le_!+ctOMf!l&c4_c6EY)C_U(*MWD_c~>6tBk#N_2I}gUfNu5zoeU0xx>6S2YITrv^Lh>D^G9)$&@N){7wKn%^AeQDu;&aRU*0ueueO9iTofCyzIzdd+d+Zq51mlYSxK}#bGoqNG0Rb!03R#FMW|;>MW|<Z)pm_a|K1IQuV%yQUo!cIlb|!f6TD*Su9g)gC~$1C5LBSI95dAHGO!E)Qy=O!ui&H=%N)WTbeLq#=%1^Mu1}WrE;RyKY0UjGyh+G*zE<gSOBUuwpJDXND6iup6G0zGg&)_)AHqUYhJ!Og0I{v2wXM;NByVA@bBXFI!9BV#RT6MlMElCTr8*q7#a~Y{#Hn&CWKh=;A<fp6kXbZ$_Q@0_h^}@~Vz3IN|9YRuy|@oF(6qPyl<<zEbM6fy4uM-0`()<NE9^puSrv|ALj9?c^~Sy-JE6c)C7)#n90GBuI;7CJAF73{D#47SsUBY2=Kjfy<<Kpnb*e+J>kWto=ri<<Uh)-ck-AZ!7u#ebsNp}6F!+!DpF{N$asL#Sm-U{>TECs_=v*17*D8$x%>w>x_$S3Ss3t0u!0oDSvYE|s4it{QTjZ$D?FR0y<&hNu5O(+y4xRAZN|t;+nHM~U8E+mBEafb6=eIF(Ia8NmLVk-pKEGHATN#ZUhcH=z&F&{A?uv=+B*U*G4?(g9<DgFz<n*IB?|4&$)1i8w6t{#{&$!_n%y=>en&Z@JvZ{7~%uj=-RCb%*w#<5abaCZI+C`gB>?*Vk0>!~Kwp2WlD9nWTA`+&m=vL9DEpY-VhzM8wkD=L}2O3scq3Wy&dM+@$XAu!?g*_5}WkLd+&;_SOy@UQ)+<zErt+*%Fam;=8;7Nia{@J*A!cl9<)vn<xuiMhP_}7OG4*w0$I#AMTpEGW8uPei06Gog~tKAlF-Q4P_m68#-l3OoZ`y4G7rpR1RVQ3}1mERnAqzz)AX_Mj_=POMtWZ6OYX2dfrCLAiIRQ28u^_ie01?8+lkLAD$kAamKCFfdlz@Y@h#CTKpOtr{6F>!kJxMIXo5z^?-*bb(d%k*qqg3Ur*ntSPeI?I~$|Iw~M$qhJYg`5D&0zFi=u+S=xw>_B@c&J)3S7D9_3qlATmT7d$X9@~t{s)J}*i5~ovjeY}_G99BLLU`>ri+z>vdK9oD6-s&-(bdf20$viPYpBDN%`a05dBmCJ5MQS11QEy_bebqw^8lTIi_xIt*l`(RLFx0USAXNJ%%leinC-Os2GL<D(&{6)8)Zz!He~$0-_+$%EAZ~;xp6{48VwlPX@+l<3;d;m1v$X9VmxaXy_)J&~!J4=VA#~U&^~ZZge6Xk0TbuCN0R>>=;Y%&9EJB@GiT{m_NJf4^foI49pu_Ib2YQ>TtBhK?sWVsMevdQEWA=MDZw9mV%bfW9E_>^y-^sm+f#BoHn;K)!9bJfaGE>FGWagIlKGSev<L|%aiY*V5q=QEiTb>I6=?TT+$rz8n)GvE$2g9nq_~~jZ@=B4dCBRa;#YIO`w6eVQ!%jd0aayCi}vON~8BT-LJ8|2VRy1uHXjQU$|I#WU-|7I36#Ue&bBJ?vcNZ>I*ON9B!ujg-eDb{N-WUC=Gv1CtJI<6xQaRwy^EUsyf-H<=AE$-&Q)?9Ig*L-)I02T+F`8g9T3*!PIGFM8*^vBvHLYT8Xe0zFn3v!-PovU<ByAl4|ErDOOMAB0LH+S;2B1?zC1%zQKYRr3Po)d|fZHL+24+(0BH3v3zmAkjMWlI|n4f$tTeAWrUFQ4iUJWmz1-US{a7F>0ScvmG(1iIOKefMK1JaAd@Cuv}p-21)Iwm%g$z~+%W{KdfpW5;`Bp|l$V=<4w|qE#rWj<kn#~Q>K#$rmfezoZ(9g$h+!u)gHZFK{qX4M{a6rkY(lf-q-HH8K=x1@?A00hsy<7N43d<krh*MAtcSazo{&MTRhx*PPLa!>ky2A|UAA%Di*wYiU;*M!<cyHB1!p;T``E5(#`|g1M(wcb%0I!?I50Su6OdPjLY$Oz+j0J`S3dnfvl{C^38d^I9hPKhfqbZpx<2~^FMBFXRYf@dEejoQ-c-Frjg&Gp_x#`M#9BTgAlOjUG*%AHB{ciPl>|36_$L|Ris=NuVcs&p#teE@v~+!2v&H-KDAF7<5#^wh1?%|d6}eqL5|T9_aKG~0-d!oOs!Z<RwYbmjyO4|aEy<&k(7qJLopM2XDl6}LNq9XSVCgSTbV!G&M@?xn%B6vpT7MDuDozDEG%EE7$J#@VP(%D+qIV~P7)$ioc*dI{I&r!Zfw>?Gml}mV!VCz_FChO?iso0ob1bXbbhjXkxSb=E$scNQg;}Vp!D=r+^Z+wy(X{boMPQ`$SP2$r<<f=T5+ZYeA;cfDqWdwz%sYBNT;|BO9(t4CYE=G!Dt?JINdc(@$A2PctE<9u>7s-vca!eVZ_Uorn8ZRbIU8NS1d5HdZw2|GoGnV+lqb@lQ*%}y2nrII_u-+E1TI#E>XjUPApqa6b1Mo{n$Y68>c&;4wm@*x0_7{UT1wtPZI<C+S9mD$J@auO9mu7OP~#apU1Q5B{204(y_v|_rh#QNHiGXBZ2Umb_mHVzx4ts5M@<=TlM#cq*XlR^MqYK)9nILE@jTu=sGDC<m^((WHT>BLXW&;}EPx2EP^2YgS~z60XY#64I}%luN9M)KMPg@~y$=<n@W3Iooi+f?<A2Z#KL)lYGUdx%EQ5ZkS03A3R}YQTG?TUX8!Opk`VehIs`V=K(&A2=WKrFZYiDh79O7Veyldtd=2qB9StKy@iUg~Pso^-8M09cc)z0Wl)nKARCjt|YZ-V8tJ3{ubLFY|#+sY31hAOD(Fsc{KQ**mJBebhJD7)6K&#kmFDMcR8oRz)3YQuRfPX94q25)KK2C940ijHx?)Zk(p{&iY##E+s|h;zq(RrOL_5jIH)!>#}D<~N3xpLL4aEb)VG_NMh$%M8+7oDDYIogi5qB<9HX+qjatQ_G5ghJe<c%=Y$_%10TCr(hAng_JA<c}%#RvXOf7M{NZIxlzg-f;JyFeY4dY-nzJ1mex>nKw6j8SS#+i88q)9;u-_D$mZadYD7f6zuHO14XHiEVTyyL{BZCk;+j!kNa5~=u}g-+g+*+<Nn>oW*Ltr*@xW7zT9M3%B)MKgfZ<FYm>2-1E86=&l2p3C8*5BXb?{E40Am~yn$aPF`T={!kszjiKBOnYH0V@G6itrJ=J(=sd6=v^bjt-+g}11wf)zCm3=7JxB`m5gFA6K~4+3>SW>cGr!m2ilC;*62Y6LwB!Z~)_)#xSL676DHXXR04k80+_BLyOY4E?GX-i#Zpl-}^uM2fz$=tAd1c}lWeQ{xwx_Gm!2pU?~qQYADs9sp&WI-HznKZSbjLiMcfT-Owux%j=MCSxf;sNmRaRY-ZyM;)SSXd6zyuP8%ysL!Okh!&6osG^;RPIs2?l~jF@LuPXyLXMQkz{#}X|Lph&H=I6?ln>0A?mx@@1SJCz<>l15Ha;zHzC-hr(<ay|2O=2yo(L<o6IIW*MO2SMNKp#B8iik~ISk8%mxw!u6ZMP?>UG3tZR*ZN%%&^WB6HyllI!b7H0Ts7%df-S(}Z&R<HJLd+kH}hpgUHR7Tt93o^CVt1ob|q1W{B@RZM-D8DJk&VWfh{H#VsSn>*66JUF!ZG644w?a*6YlBf61v-<EW(_s+Jl2n$p=6DH|vtL_=E1oJ2&$TNr!=^d9aQ;FZ0;gfk1(*{_E)j555wN@vVjrQB|0JdM-PkP@T_i3TA6TP>E8I&-UHWM1GLOmTuh3O3|N31=l<K8l#&Cw_K)tZ~%nz~857LgMp$_>z$Zuc<5M#1OrZ5@0<X|B;dt<9RihnR$pmy*(Y&QPVlyVs?QC86#M3?74*Vn}vIr>27=E92piFi0D6JF2Z>4~jNMeoZ~XYm`%t|)?8BzQ22^hH4t5jR@O0H#ol$5G%mT0mABau)F}4~0R{R>UrI&QvH-2uk_l@A9-sM(UXdD_~pAR3K_@IxP`OMWtT^oJti^Qar_%pjz}LU?+b(NloC7GKg5az?mfWknB!}NR8P+fz|jtfI3pNs**KpQi*zKEJ+17ci|O0uB?sy8a{Z^e?wp3v<rBHirjz$#|~D|Uyx*{zmPRBFiRIR`qAm4uTTd?a~B!K$Rg;4#`(a(@)@k)-kAm+5Ip_c#Dr^dnL^m2U|bitys)+k+M!QN3f!ox96>&VB0DadY$1_KAW$!c!=4{N?6JML#^SNfU~JkApo5$l{xDJW_PReGeGuI4M~2P&F{K*$yY<5L0N~MnRlcIN{SOoR<uaceo(UnFKbUhVrUvLQ^inluXf8VN`|WVb#U=rp2MI|KfdQ@-<A9^wX#hu`_I1u1HdhhFCZXB}JuC|;ejLcr{u6GCv;f(`Z<~gA&7h1svL%4`2DE5#mQ#jwbRTIVV4;1aQrb%skj`^l>{<XdmkHxn;$MFjp>=am@+uP2S{C<-#)p)7e&?t;H|R{2cT1Kq<bA;eDhSiEy+0||GY)BK97sE_aljFkB%7wo*lX;hepFZ5``exx{kJBCUvuKMf{8=H1J}AY30rrv0|5Ll@1BE~Ge4oC(@dE74uZ*GS8ypMh1_Z<fsnM9CzJ9vgGoX9unam(pvLAp^C=FrP|p7op4^IS{-`!@sof8#^@)D!a^hin3RP5w43H-q%ZGwr!-r97k)O0LWE!xa4SmOFx0XULkfe%p0vIIi5~14)vc$LkI&#RXFNlIIrnJ$EdfPGN1Mc?}apv~|wff}xo@b#z&SUYph9%?rFCFPJG#}P`pv^*q{vqAzBS!>JFXY=M;<n5aM_2TZ1y;Z8&3<M^n2T^r4&Y~rasl6FK%ni$pgj%i(X^^gf^mMI^E}L?qnpLHXM9UT3K1j1Y<vs8Z!)DrA`P6iAQh^gVS=<q<o0IdT=Vo2eK7#LKt;&g$A*LLet3iu8V1Y2Mo8vq=XBz!#5miLEJ~zCsZz3(84wy1%{XbE0x<(o+*YH_9w?L;S8TU|aA3Q7L)ZcOZz=_D^tOKPSzy68HO6LADZ)sbxv^TNSgK+mCKf51zQExk<8qk}oOUKp^jy6mzjE5J!BFg>yeL=c%@Q|PArK)sItOw=uFHR#2>+n9_Iv$ILbl|fZZr5)mITRAl*;S)y+W51HNRo?HlbLR_<K5Y?g<ajdp2blj&P~xetPbb13VBX!M|#0C|7U_xA&O5;MLJ7l#n|i!9qU~Wi-I#7_-R)xPKe11(!u|x?SN(!j1fcxk3{G7D;G`Lnr-fQvYHY@}ocwNrNYfiQ2M2ZHRHXr8Jy7BxU$rPT5OyO}=5jlate1QtUyGZHeWEMa)FyY5j&r<qD>H3<VCJ*y!$`=a$0^Hg=Uo)Z6FLQ5^%Xc9^lXqZW3Oap$zLHuGpMEqEU9if@o63SRSItAy%OhUM8MX^b4UN*IPRl&qxxgm$UoE)$~CpfPjpiX#5EUCQpqXG@}dS%;k}CL)&+_$AZ+z0U2Cz|qiTN)*fvs0O}ZPx0A-UJ&giTj?d>Srxj{)!BcV3^R4d%)q?nQXWhgk^Bce+oK5bL_dHOO*}(>Ry909Kip4((HzPKe<RB}=ENfGE}aJfXj2EWN7lMPUm2o9=rhjrhKwJ(2;s>hDJTEF6RdB@>-cNNiFA=@nPr8zhafnkj#Xd6xt|nwyUx(-VIcEEhj3JS+g=_EUd%LEtF#Hp+7G(|_mB{4%gTdVSs-1Ztauk$7MFcze9GJ2KX5!&0ygTJ5c9w2{Y!0RaqA*5bz$-Hm#((m-yQpoU9Oq-U4+rUME=*m_hN14xikS8K`fF|(~nIdVEY&9YtD6=PYS_28-m!#;{VnYPy;vp{WSyw&<BHe3aS@%jtn<2L;Oa8FB-(9oQhVy`LQk{1VHL~3Y$fL#$XkzGI^C6wl!_&4Yx0O%Ksxup@J_>{YC!6Lq-O-9^8lsVE<-nsgvc69-(A+1tIDjSx8_rEcB@<bb~3ZHJ3G@)e*M?rI<Ft%jOAk<&L(5)NSU5_o&wbfY9NOnH#2nUT8NQE=(YqS?vY@JT|X}`Ogc6H!spPY5*45CNPJkEk+f;_ATjdU_yiixP@F;)qM0Ev$uMO3S~=An$57|xW))<j?+{xOtv7zX``#^TwH8tL4lAk+0mqCJp3Ito@E<op^v=<mUy433L8XE>Ut~<G8uw2p_pzicF6ETZKz>d({&UkZqSy^Au0VCm_rs20AGSw@*f`|bCpY&C^pf@@sNn%V`8C-N>4O26xJm(!}r6cmKetapfOX74cP^7ZuVVd<0LMQ3i~RszeC@1GMFe$5%5nKu_hR}@`+p2BCZ()1`!rOEfcuvX0=d5x@ST+C^>p`8!%T{taQ7EYB^+{vSo1x_I+Cx-VNaxk9iA-k>j)V4?gX};c7(ht+}?dF&=HGaze34Gm!6EjX$XQ`wC-jqWBH&K)9b69V7gPeGLBCmL!{f$0J?gs~Qb5^V0C1nLo}ZkOu;Uv2@vEwsXK3HR~3MhyHR%*OZj0*{k4Nm{erPzl-uL77ZJMR|VWgw#uOiF~f-`=WO;<<@8nENT%AYVyDSSQ^X~oLD6c|u{B1R6%5p>HgX8A7-yHdGR3p0{ItXP9YG6P9RTPpC=9JlQ)KP@Q2nvxClM5HsLyuOuI3pKd5l3cb?)5t^`pC_Y`A|+4r4G6SY{VNQo6`yjVJcF)Xv_HsZQ{ai+50L_;KZyb_w1sgUCksx9WEE)9VO{FVn(psJ+&TGlX$Ci8r8Geo01x#?kGTzT^k4KJ+JvVI*DMN}fHy=iAd|jA__;o?tb3>+?~#0zv*VhFDr-b4kUHw5Yf~GnW<(@BJy`5i4#oE5IqXUV*F~PJg})3@Q;fh7mr)kz?3U$m0$$vnX31FpHVKPR98h<uJoKq(RTF1P}>S<;j`LClB$SzCH6~<~iW~?9o$d-QHL41xG#M&1U-%{hlhJ#p2aSyr#h?YdH1i5iSanxnGemKr@(Gc1Dn*SMf)pwcDcTIiwtO0><<#7vUY@%f+~ET;c<fO%ayVj}Ap?q_U4SS1i`c%0xC-q_0eVNd(e5jer*nJw?H_4w+eu)O=FUV*Ef3&@eO=LXv*75QA~-8KZE61f6!fSQtEhn!YGG0<IbGW9M6ZY;ehO9sj4n<Z?VNZF<j7Bz^A<$wlNG|JOsDwl}_X5A2`Mv%I3b)G1fBND24}fRa5WGXgVD{)EzDU?RW6tu19{il$^j3e(SaQ2CJZWBZRmnkE=5V*83k-#-8ds}g|=JWiUxv&ghgj}>@)K8xv1Eo*oaNP%LB6&a#20Q}ks=@)()>gR?SZT0#w?Cb{N(o-FWBoM(SMh6ekMpi+EvRE5Z)BbbR$C@qxLz&=6B&<38dlSC~PZQ0n{QWQ-3e|W@$k%Hl1wv0&E|6$qdz(uj%HL>l>T`0QH!87k|L*&?j_2XoP@hw)$9v^kEU!}{mrc!#{we6e<yHA$a;;YFYXBHADmoo)lCA#;)-ouB*)Z}PKbPQl{PFz}867Nt^Oxw*6mV8F`YDMNCt_I9LyzMnOBv7U%Cx*Zb*U5y^$$0~v7H(^j^{@GjINfY_2&wcRbH>%BBK>zp4KDATbJZcw;HKC4tbP{QV7OZ#-OevdW8tof>H*)(u-z-T0uN9-r!fM<aMZE{S<N@_eg40<-Znx)fba-XiBt#+u76;^?o~t@&3yV@-Tpe*CvnE^U+mM0y`&W8wQnfMIyz1R4yT5b)Bi<p$7n&jP-)wOriVm_qnt+nCG3DAs{ac%6|sa<{r>y7Vr99S%0Eg3LOv#Z#68Y-?CE_qW@785F*n>vbsNSt5mTI*_DnwEeHh%L#=<L46bR&L#shMYeItE7{<F{Qh#-|ctQ=;lg&R11?{G)OTBzZ_|J@`Dz(b4(|*T^Q>C)S%)N6kE`SbzQ}S#wHm^;)ISW^FEY(uy|5WQLItgh7jE{(j>9L5+?YNC^i%6n`m44@wyKO|NI#aA<5j?8!V>%#Mm|CRWoY@=1Kkd(%yiVl~SUT{W+h)@b*lIqhX)K-EU5(E1!=hUW&byO^ezzyyBPle02wKyTox3&P^uZ3hNJ6#x66Zq6B6{HU_{_ei5&>T}3spW?Jt7R1GXEKMUlo9L@i@kBe?w6lhnY|6X<sBqC$K*zIT>K}879#?_1Wq;#Obr&P{9?#vZD7Eb^zziQ8Ak34~y6Ho=jFA<Fq81gM<hl<$T&Tryx}Ta*Us_nf32a`ZsVv_wd*<D^gp}?N4>r+(Ke~oUS=QQtvcman&nEvIaM=3iLjVe)r7Fz+Hi~W)Idv3!Uc#s9EjFWNk0F2Bk7Sw}3YoASmuc@W%V=D{3<>n?De+i_;&d^Fw)B-1##=EEkw1;rT=rMFq%G2s9#ozI^Oisg4`QApNh9A#%g>i=7-7pAT8+!Kcd~G%9wvs#7;e<lKWhw7<l{3jd%hq!I^R4kI@}{L$_6Cp`z7V^eRB3gyfO@KqCWU5K0knRw(+`_5WwYCur!<@21LkL&#J`1qPoxm0m%|6{zc3Ib^cc}Dl}W&q7n?@|$&ClF=51B&z<LNsp0Y9GN1#{`wG)d%PoDRdZBViP*w`g?u3F7-?_-Qo8b?^)p30ZU%Nt;c3C9gB1H9I__XCux;{m~>_hr-*~z1RNB#QK=lsaX73w2^mox({d(t0FtVUH9$)oZRZOIcO0>I!KF1X_DFJ3<(dsza_N%#N!@9+82@|2A1BOpeWB0F2s=W6u(pIhA)mq$K39ouF;@Y7ukZlZAy!f3gnF1U>wj0+JOHEZvd#+F6EV*}u<S(z``XsxWCF-+kht=Tb+Z?6g3ma60n_6nMfSKn{D-8P++?EfNrD0CNVurniruxJ4bxskXolAFzNp3!H)f6m72@icTU&V?u_6%2;~9$WIoxDcGk<c_tqy`(J4nFni}z5yt>f(4Una;dt6~yNU52pxMmYQ=!>|y<by&AvN%^6z+AaQxI<U{=RqRd&f-D@nN?AFxkL<mCIbyW}TV4#(L+avj9hCE&eBRe}9s1+VCzGXw(B)RqoD5vsi8}_#&;k@>Ey@<OS`kk3D%)wa{Zc)=HCl9myV3AkXee`Xc?XJgkb?~v;}V~?4ZVGkvU`}V>o$tzyS4&&Z}C5ZHef0CNmX*Qh5wWTQ&o0w9DSS*1>$tXAN&?r<HB{d8nGaiOj@y8SdV)SIo>4KRr~nFUkWyZt7`dx6mJb9!BRbra9qb7F&pmAWMvM8jYmR0JQ|5uY}e($%Ga_7a+8}EWsl(|MzVq+!30oqcypNz!o%!A0feOy`~ktp5UYu!gaPDOCVJ%Ps&bs?C$k5z49)I1qhUJbn|FlSX8^%HdUBCHB05(JJVms4P*#_elxfPVg6Sr>OE9T;rybmBQO=$J<XB26Zl*RLe1Yv;D4ew_cfr*FDqalG(d6Rx2QGto<jpaE*`I=n_@<sXWq&ZEK#+(EekBG`p`%->6}cot&cGFNZAmPG!P72?ZV{&%+yLIUVYNv(0vLr&YJ!SYbzThPf{4D>Jh_Mjf4Ett56d+TQso_CqIIEpOb=#S-wjY$@kr~Rzi<ujr{wEBz#HR}=7;_`niWv0hxb|Bqb3ud;JwsbtOgylL%GmKLO&lXt-(?B<yg_z4~iLcD+b?VN(`};Ao?j9)Z$AJQg1?&WxEvfrz-jBPUKt>A7UI#Y0<ClX`@6VUUliD&3G<pi7L>33l02sY>zLjAdUT;j`CP9aD#ef3qWVhfQB&Mlc6$1w?uQwk0y<$INEz2TY$OqDg^mX6adVEK@4}5omY6}9y1-0+;_{R%OshyaY>@1YKP^Q3&)ZR9PFV55rgXd1R>|cV24+o(UWs#R5Vb1&Bw?_mfv4lugkk1hRy3-qD_aR!X1krj?%P#7_o%W_UYcfiX!E`5o~G1NwC-3RjF1W!!}p;7un2zf+JfElF1JzSn20s-(??g2uln}c<Yd4_rw}?eMxLwDc3UJ<k(FeALyX^PDxW851TB&s-)#^Q8P=}6OvgChRSCsQd62cfCLewlkMfKOI&h{I<1;sKkS(D9xQ%8gnB>G{u%jkaXXNu7SltD<7-*`+0<5jx=U<KgP_OCnh=X_u&XSBI$1Av*AF_(k+d;Y4vnE0XSk*fyR$+Ri6%Ncfb+B=q3SGsKk+%U6c>+AS$&i!1R;@AKN%&D!!X24ig9>ltoo2E_C!f1vPwmy55lN2`Iqxi*RjGuGi0TP;Q~8uziA1XiRpkEx1W46Tp5+b)>}I0L1>K7^LygGiTrTAz*=9e5|QbYXR8dZBf8q(_1x<Mqxa#wW_Y#yxm2+9qO%)qWYA-W0Lx^i8FjH>ARXynNyTP(tU>9SoE>m{rZ62P9hcu`aL84jf12lfj^FwnKx)+4vY;7ElMa;G<OOH!op31^d_BjsZN_f}X1WZA)+luf5h~$;!<t)0V4)ILRph^Di}pxFrEd%60Yqd1&b6yu$b)ps9Zb?+2b$Vt^ZPf>jN=UYF<j7)Ck_?YE=ab{qsW~N4M89Tbp-WDkn<glf5i$NR5GX=Sd$5L%Yq-Hy!s@pt9tnL=@RD*ga?)<E63Jf^XXP08&5G{kh__19a^0xynWg9iGZ$5ih!BbY8$`4=g{OnVP%rZC|*e5Av0CQRE+ux|K6(+<M5kOmsuiK^(lwV=y4F>EJ7#&Dy$brx(_@SxguL)%3Eq*h>Mh`-U@{Ti(76eKFF^=AIc@*3kC)Sr@WWo-%JG3NiqIoYy+Ri46pg*G*Z@gBP0Vqu)qdV^wt+%MqntjiaT<Wm4O-SoNQHR{>ipPO2AOvXT9g5ok&H{=o?j`!v{zKwuZm~czlhyOX+`*`QGda&DZ?dyM+ecc?YxIbIWwABMdJ;pU9R2C$YL%AkFutv+$|+l~eInLUY@vC=dJ=5NR{Q;?Ij-SLjAPGr)VC0DEqCwg!lUd-tXxMLGo7yKPKT^sW?FC37&pJdPyUqM74?Hr;geQxp7EcWJy9{AP@N5CQbWEMd~54z4i&TunI|Dp(k;B!C>W@(t_a9ZYn<w+zyp4?>sx#U9oZ`?o*1`X*qjiwsG4Hxt&fVM1QPevP}(cOee7llYQyNtf0}wIWCw+j-2pv)7`kl^;&=&6tL0{PT0tU-#30`J~<Fgk*Q<laUQpvKMqej6j#wT+d}q?fJ}dUkNM7lcUai#&T0yxI^v1^~{+lTmE**8dZgAEy?Fc=}a=67C@^si%gqKuPp5?OR4PyYSjVdXs|W5M}?tM7TSSWACV9qB3uHkOgT|LnP=shw+L3@a*JJo>$J;abcu_U17&O^r5jg+?+2kPXfM|Oam(<S3GjFmhV;nnQ09_e4;UZPv?0qU9X&DE+MCT6k<`#UPdVJc9WI;mkX}#Fbcgi(L$2#V-TRX0ytA|-tQq2MV{#rU;z=-7Qi`^EN)s%`IoRIG^3a6B>#LvIxUm~pfj_4;P&ob$-8Lw(h$+#0?n30t+qwteyf1QUSHn5dK4%yQV~oK2rucEpg<x!2(aC1mtKm!BiuXJn^nL)eqYuL_vBo23TeMxjw1XLD2vol8x`Wg={{}rgH5mp8@jX|_RB6;PTUz>jrn4d2nczS*FsgRFFsiUMzIlH;GMT2sP7*^stAL=T$V3-{*})B$4(<yqr9N_6&A67m)=Foplz;Of?3nRe-pZGIyalgk{@jImSXnrU?$G`$rsf;v>pgR&rJT8GnX5+LH&med1FmEUZr4*d?TC-D-Bva|fgyF@bZch@)tv#<Y>a;n1mN^OuM%-L-997a_4^O?C+1a7y&PCiRDNe=;9XVU3}?_JwZNs1AGpj?V<UN%q8@%w6=}<T)=$NM=2DZs=*Z2iSj=LU<6Yv&?7|`-H_OQH<?X<OySVY+&~QX8@7rEDJS^x%%R4|Lq~RXmXP{wM7N)j(TgNK>A&lY{I4A&h5XJr>h6n3INU=YW{Hc7;nHspfY)T*zo>E>Y=~_U*Fg6HAE)s*XvlWf4&#Kui-oWG_0kan*1QUF^4=mA;1%p(z%+uBSmYd_@%k`4%Y^zql05NnR{xj*BQXW8D```tv`2I*Le>Z}GQsP)6j1BN?O6?}8Zne&N1F%KMMGh~cUN;b|I&xC)BV=bHF4h^x%tMt*3Y$|UM)c{x`1xpy6csCM4YsA0J(}a#-O+d{H;cE6ucLeJPVL&I|3pG{gHLJQF|?^N)#*l#0Pn<7WYs1F?;tvw{URrImXZQTGZ|9wSoa9F$52%$N9WVzq1<{fzLS=MsdurD?3xVbynAKw>ZMy~2*O_Z2s6~bUAJ*Oo!gwNGN?)D)KpaotC=eAcDh6ICMnGxzXPpf{7<oZIivYi;sxe#*{L+J*bsdRjGxZ;ty|gNUgLx7n;>mnW92U`M;LXd06N7Ste_>Xwiy*Le5I~H`DGWI*bVJ<1$8mbr~_~7$y9zWB#N^Cn|!|KbCJr{2Xs9BX_BGjW06)WL`T<_RL8Fya*k(o@6@V?BOax?N)U`A%bt3E=kWb&2hTd(aeY89@*mShpl#U(xrB{KkmMpcyX%`;?j;fPAY<{*87(r21t?R;B@w6Vr6FUb=|{OV2gdtUJ0bAtf$A6m#%-`(Ef=9Z5U)3~%n)n=k9Hn5E5V;IwxB`=rU=j^&OC}ID+<ln_XNJB*~dLuo0n*6!Y^!Jt=m01@=!e+mSR1#Y-`;>Ai*@mey!E6yA&OkQJ+Wq;$%~Fkx;~qaw|Ad`{H`gEl4#X)>R&b;7ZJBsCW$@h}0_3=|hV3hIJZ4lJ&S(Qn4lp^=rQgR1?)&&&;wp+?zDzSzR5^hL^~6;=9)ELKF<i)ez|BRMpE%+6va%KS1T`oaz4J@sM<B*G9STsX2OT^QaYMJuWbDyerzw7gN>^2T&@5Z39^&lh<*GVbk+qk7!=ohIR@2huH*gXLR6Vv;W>*GOij#1q3NNsO_yXm`(*nemXM{&u6r~@};QB3!2s@6QR~($0cNGE>9$yky)Q!x&d#KM9VNFcOTsv`h866NW%?L@nC`(ktGELad_dON~BSkYvxzhVZN^krCj`+CvFxmY((Fg&gx#uju2EJkjyk`2pP5MkjG>`de0gv$32e+9p`&8KrKesms-=yzjD-FXiVyP-{QY85x;Fag~Mx34p<5A8v?|DZj}u?z&WIz1q3DPEW_Z$x46FK#_ipzFnQ5~bDng-2a-#6k_nq<)a+0!*)kGF>_WZakdgkuk;$k8;sFQ+^eR)UnY+%qpduYSRn{&|>DU-Q4sZ*^XXe2Bf7mcN8I~w_<OB?f+ikbE+4|UB9h8FN8r8ME=F!NMmKdvZJME4GjE>LeO)+@jrpFl+6N?@r(0{#cJ4$w(Wg=S)dZ9)-8;akQ*aXc4B8XeyYurd`Q>9T+9&S=Oi@s*oiECc10-KZk%VND<)GofEGZNPx)N@l0_Y1{UxT-F~h1PPvK?Sj(MF3O51PrI1ek7#-w93hB-yHWXQ!l53D`RDYH-;{z9lY!j1AB5HYQh7>ZMzzPh)6;vt@!;5eyx{j6RT>fumY!~Pop=+jlv&o1&LssNWp)8K*nGKdaE`_7lMl=n==Gf)g;fcsFlQ{-W5HzG<)kv^;FzwXT#l0dJ)VKeU7#us;L-H<VA^D@(9pxlT~P7Z}gW|_$i$f7{v+l$Pk=#yf2#S9`7PGA}Y%KKkJr?T>l&qdZ=OcX6DiM8&a*9dK86BD@hsrtGGi4>q5R)X$X11c)bTrm%l?*@JedGm&P#C*@@xHNH8EYPY`dkhNL;@%j8xEqLj-Ut+p$SP~x9h+Dx@RxI}muxeZR<O^qdRBQ)P}EbuO#=ze6yq~a-~=mi8j!sSbH_)ZqLN-4k&y-m@<83dECG*w|xota?UgmIn*Xj#lL`w;`%y8M^ON+ER+%R_$U&r2=76hD?QLcKlF3s@`ziNj1l?GdG6qGbypzzb=}uLv946EqG%WS1TV0D|AJbP^m&_x>>XP#~c=q!0s;K}fr89{^jM^8nyguETsNgz;O3CzO2D1ezQ7lSm{i0Hc-FoGA9KJ(aI^BfJA7gCZy;X2W?>99*3o!&ywJuxa<OuZ}=An<;9%jO43L1EY`y9R~C(?+@v^t{Y^@!t*2y$Om0g*T71rOBD;#_I7HaN0c8^hTdzUD>rN={p0Ah^^yvJ3N!Q=&qINL7}W3*>1;O7k>QV+*O<D%FYE6x6$#fR?O`Y0XKvduE-M%cdHK1Ld|BiT1Rji0WHFJS<^0@EM*#G2hT2G)4Z8x`T8AZo`Ls8*K2Oez0L&;lm5$dyb-G$JDlgl_9O*A_9Ca*TW)+nf^{6+ZZpro_O<xrX{?k9U2AVu(%)9^waC2|ne@6fomcPU;XriPf>_}@qIm{1ln8+-_5({Nw=vC1iF9rP77e?J?kqZq&tg~yf_(s@Jw*DJ6S5Eeaf|@Hyi!%~#0H)Mj2y>EUaV#s&!NSNA;B=gm(Nxv9fypYwQ1qjc@i~M-`T!%b2L++DNn3+ufvQ<4ds#L&17ZE(zKm<=a?sUst*YoQyS<rfrFnxUzLBi0!LCQ2_A_jcWrnGB9nA-XAm+(~MeGbMz_D07SRRT-uv~ImzW3l@89{$@^UfdND+ugFgoAk0ZNz0FTwxKlN(m**aMr9AyNvM*5frFQUZD@TGZvnS<VIh?Xz70tH@4#G75!};w~NueLq-GQLIMq#K(R2TL$P!W^JRjMnoah8eU6@F1iSDeHqVWgb3{ey=38?7y%VjC#H)t@q`g`kf5JPZdJz-dAqzokzZQ+#{qv+LoMJ%eTe3dl1PlTe(W82MxRigloI8NJt@v_);Nee}V|WzewzA1QK*;KD^};H7o*JBQjtkyEGa@!2Qi%x&;xJf_<iNHKgbcfnSnf2(TXq50N|e-Z?PRi#{B%kA&HDQ)QVAxV164fe+BW7BcQMsYzepJfZkK1fDu0armM=n|PkUiDnPZSgLMM~^KZm`FCB}#EI{PThVEPUBCRBVRpi%~Y%(kS41FCNE_er!AOTLNm6(zp5lq6D15Rnx|m7CYt$e24M)fm^@uk%XJp<IS0X0-+V2NovB)-yh|K>2qlxGOh(I*)(>T#}FR-&NFm7}p@PDqg}?>5lD3-6?L3r32+0J+%ctRNu-_OGQLXYKJ<G`IW*<-QM4)DNN`&IaguL3-B|vNlU{}7s`HR8}2u0w~jqSJ_RaxF5jkGX99D#Gh{;MGh;65xL18bLVm72h}tc=w=9eqlB@%Mywu@9cXMR{2a=P%$FL>6?-8nk#1WbS7wJ88LJzB*n(&NH0cNMkC|^c$1eZG>1B35A_CFe?{esBC%g51Sz935AG<l*ChcSe*Pe*6}-uAK}ibfhLV~eAQnCICJwn$wucDB34ROv1BY_}!>`6<YA?D5PwsUvpjw;2@~zVCk2=B|5&VJP6JX4S9M%j5-6FqrIkPnG>65o2&iAo@F3;HhlTZb3K@21bHBrmcC;SeCM}*Sp18xL(wJ0043lNKUz?)>+}*YiFy)A4?=;E`so(fCZ(()f)cf^GXG4Krwu>H-=t+EZY%Lf!tH5Ogs6X3$U94Z{QLl5hdr}3#b;x2(v&Ea7PT+GOQ)IWsduabg8Vy;Zj~wX0heDwOyIndk-p@$K^4xju7frGO<Mi9HiDd3TTX@?^`Ijy}YMnYsY`58n6Ni#SJh^p{3m8+uA05sUJmV8i_xGgH%bk$12U?1JVrg$(dGoQ#e4CF6B%j7-YORQL%QzPZzH+0HD0>&foPj3yHZxQjS=J6DQUU;9)(wj_4@>+6UxWv3M)TikR^Zj|?=lyI|PhSD9<1#?=&qP0PI&GN?(+++JhQ+im|HXSs)~?ET~?kpUg%7CH8a%s5(^D*}fO8{=+2K<k;`JQ|q===7R5-x{L7i!Hfmgv-X1;<HicS>8$~)x8LVuM2M=Fzp9$sw%u?1=MPO;mj7C^}d?X?ya)8C)D6$#VG$+%w)G2KD5CnIz{#F`dXxb?!4CWGH5K6_{%J+Ld{0VJNn6VZrULjTqmQ#u3vaZ`4q;iqHb;@A~&%pnvj(RgeK{<tTytVDe$nARr{TjUPC_Sa#Tjg%b+YGd;Hd+5`+jYZ<FdL@md3=C1KWzJ3UHYj*>WbsVt4OR1*z7r;7DBc|eAk&|O&@->t1_fxB33M%`Wi5-UcbbpIg;L2>&`sW)+wSH$cvw7}JjO@{u)rPNeZp)IV`QdxM0nVSK{bLe<4DKAU+o<&TJ)-(0$vljJU<G}i@|5sQ(3n6guEPIP8o$jW;_!x0gP2>9uTy`zX%pT3XNNJ<Z=y*~NxnQvbQgC5WxThTr9Eb-wLg^}iwkXOZtpiNc2O{_wUZ}%@YQ>$%Q^v;=IRJE~yBt`Hp$Y3#Y}7)t!o`;IN#l6L*uH1wh_r^w(FV@(MG<p`BM4~1hSD3cq*eNYk!wn>kz6_&2+TC^ATuT(+ZCEq8Uv2jXz2WM{tnB!MT_`QuTu6zqa)C$#{rY86Y{dHhpYfQNnw`@+);RF9Eb0zP&pT>fkd$i&cH~OF>%cz%DhA@n&P1zqCLdaYMp;-dWKN=6F63unY8PTr0Z-Wb7YOcR01F=7DPZQc;NvigN%hcxT{b*H19fa(;mRqz!-xzUEPZTVR4$`g)oYqWx-I8&mnK6r|dUVXm^Jv#5wnxtAv`v!r|_pXrzCqQU#e|_E;H3hy(;s$e^P!@5*03;gm}mZ(AD}OWHaWo9@6nVPr|T&uT)2;V&F+IHKl;9;6%c{e<#TAi<;9k=QJg;UEC9>erdUUG^ywg$Tv(Y=JQ8b~^LCu%kx33{WLAQ6A5(l2_fI1j;uBn8r)<Oug(4=18EEE6ZSgXj6ybj*1vYVEUy=04&;CT%>~8o!EcXr(nP~9jgWqYH1K*;!A!%uK&Lbt?3{)U44hLm1?n#>@y+Xx6}VEmm3kP6sAB)hbH-A33M=W#TrURX$r;nBgTT7rxErr<3gf2LzR0rRX(39?=+3ufI+YiyH){==yhEd>2Uh%D;{W5Ndj}73v2iQ1^9lKaYsv$256gKgqjPx$TB+L{auG#4$}U4WVDTAwK(>k{NpGxV9Qv$_CE?8E=yKM!v@wWas#0axd(CpG5S8j;X5m0ts!`_-86~tBDnA-5=>_J0DZ5zP-VEbj5u!Ddia`a3r)0rvTcn4?$Q0deS_h_TqODwshJ_1Rk&RM_S~M6SA-c<k&RKy#?9i~Al5y|C^&ZxfS7xl`J%ly5oo*dxn``g|Jx91W}jBtR3arRH)f<u!Z9EWV7Y_;-vPQgkOM;N>q}U+eXwjUSd);NH0G$wA0ADm6NBA^*XOb%7x2L;nV55~A-)M-KFhI!0IQ>+q_fV^pl~TcG=mb=sj_(v8$!=yxN38{w;a=^y^~y<X)CeS`mLzu3=U-8%OjSv-fB36wk6jtDDK0)*8GEYGbzv5d^dq)guGSRT1UHN@<q-u_&eNTh<=Hd+q&5qRni8<wGWg!v0cL}MX|s;Dv%L(uF{-pN`+>AeEx>JBRm+qt6Jw{Y>wj;N>?S9RSR%e`bN^sT`erHY=Qxf+mBzRRhMHk{AdGu1sXvy^uQ07KX-<g1b1+@9rB<G9PHW|Vo(RRSQ~8KVr*=5TZ?H~>kGtNS%4k_c}r>5b;ORY{!$B01<`^$kx`<T0Q8^68yavo6;T#V<WGXf+U3CW&af$q>*HlO=n2U3yAy)mBfyn^Z@EB2%Rx7?k_Ylcr@92xLhFKTwvLys-2)hdi|~N%6zSP^N#_YTBV48E>4d+?Dg_h`_EagrgV&u(fo4!a)q1M$JK#>U`hKBd!}!-mkFJ&J5uY~f5I_=W%8X+;Ga;OHzq*e>Od29vn-lC4!jiQtTQYlF0aXhS(B8vY`nmVbQB?ni1)FnafGPk4{oFe%3<a+L#?rkQ?~Z8eF@5Zc2BeJy?SDXKMi>gPswLaGJ^P;o4cl@OHSpuSD4ozEo)uJu<BDB^pi;#-Z9TH4S7}=m=7y5B5gf6~`^(%O18%@?bP6k*`a6d}l+bNF+mh{6E@R<xnMo{r$n0?QLfQt_Q$$>$4BB@V#>A$O!vt!}!rml#9-M{o984l*8!ca9_{hF^ZXC=|UO9%f1Tz%{F(K|;cI$>CXM65yNSMrO;oS&L)N4-KWGgz2CfLuFe=-byuecOMoT{sKjqyVXhCnRT-vN5$j3qfBi8wjIB7h)(Ab=#$fGxP^HGGd6M$PeMd7(Fze#6uF0>aI#B_W8)%*@P`{WsZ!_B^8j09SzWQUXl^PXfnI*&_pS7V+Wne3o&;iwMl_@yJCdQI*#&jv{)!JN?diJV+1pn4m^HKve0m&|{s)(#Xij$j}zi(+((Cm-%+8qyCz8Ivh_XGH(aN<9`nvtO=<=hei}VaEM?i01g%%3uKrmm3gq>v`q<<kx{rnA!O2P=h1uEgxrIH88EqV7+7mPPy<1QFdES0Kp>TQ4rJ0ml*Z(NG7X_jggy`;kqwCIh$0V<1yKVFBP6pF0S*_DkPPZ0gS>1Z5kcsvz<igBf(aUCfP`eTQP>-)1S&3;BL)EoO-2-wi7Z%Hswp>OJ`L|$K6GKSFksL`nhS`{n*gK%O{Q^lfvL$RK?vvd9{Qr6w!8Z2<uBqjRQI-?uO&8L|2%iZ)(-ox7n?f&@oD<)`nT3y&WD@+?A}r_6ED@>yJ<829e$^K!+c!!ytd81u|J<XW7}Pri=C>=@9Nn3P5WCXYGSuT<>%IGburT&uRq=W*D;%$uRXP~epA=x(?mzk!`9z;ml1t25&!ZoFJ0T2Q(LO1A2Q;hD>5s#ZO&uew!hhu-?L>qE^O$DzI&<P|E!ML$(Y=ym#qKFp4iBqcz1_>>WGZV=xw<-+b4H~js_%Dh)5Ad*W}iBk);}PwN<ZmBVQEBa1i7WMGhHEO~_cAg-${&ySGKxy{5expkcv<0>@?njfO=t2@r{XdWu#~KRt>fOIdiZz=CNrp=e{y!_>zFf(EjyutfC08DHc81EE7hfP}>a#Y9D-NEhaSA|mxsEEmge`^{J#4k%OxtGbEEt~?)Teg67`!?8*sgptO@gtS~L6@_<78$52XZE`Z@wco5+ChPT>tgUayy<|5hN|p)rIvECsE{x4Z2)70G0ix?JFT?s4Ap?S9cAK9auX3p%WnC+Io<OpI0_PFc^fu2Eb6&HbMm8SgTXz6#Jcmo+HFUqB^i`8_JmW&uMWNkuP~t{3e#>jGr!G+@rQmaGnY5yn<K;uOnl7I7Jy=)`(i#Dxn6=9cim)$!fzsJ*bh3>)M}4{3#FOpHi>Uj3XUVt6y?<?)^fIPKVG43^pe}VB9Qu~WK$hIZ*7l9PT2mQTdiU{1ecJi7SMEINEk7Yz%Zt!B*zjqrkH>r7+X^jJulQx6biACyX^sYpG&ovyHy1}0-}i6r9et(!rJQR@Oujtq=BbgGS-J6_qlqj-Tx7@nL>PEkSP6kF2@;jDFc?8ZAsKj=+j&Dav<+hnRER_u7ZGZ0L{J3AK^q%Sv;hIZ7>E(A%?1KS2$3ivHdn_kYPuT>NsB0C59HwPpauk5lPtvI<wa(#hVRo|%)aeNK>|r)F}P&AJZCdYLH<a=HP1hY7=4kG1*e)7GR0sjObCe(aJYyzyN}n`bjm5)=c#RLH+uO}3cW5y$RlodDQ0#JBZ_$&50i_6Vtsr>4O9h3qXIrYq6U%*4cE=J6SrNRMU=ya(LX-cxqMCZkH((NL=z+RSepc1x#0s|xK^!3wPl>W@Sb0Iw}@GOk1|xctEpn3)yqOEWXdL*$qRY;x?1eoj3K*r8OzLz9sluLH!7u@uc=C~S86(9GF4w~uiDyhG#56O_cyilOuh;y;{^WP#>muZ7gce})<{u{QZ(xEyjbZts?<cCbnwZ^M4>XqF;pc<Dgnx~WQ`I?l~O`WO8d%IQSV^@RBpouh)1J*$Bwe?bS$;an59HvkXD-|*2$l;6}POE6@F<aiZodovp@djo6=4CDJ2S9BxdPTFWoNtuG7D_BuyOYEFsM&^Gw#aTy{)vy@xl~Cu-*VTUVE>YV=)vGOT?L<um?4j_Iz9-0PWzSxs*b`cK7Yi0tg142!}aTk5^?Q>Vv-;Q~gZ64yc+=|!7{z(jmI$~mJL3(<XD<!|p^M0E)Y#l*#8L77M}VIf&86&4j077NM*gNh1?1rihoA`n0#kt_`+Bq$Zq016aL6b%y+76n*H2B4UbND~bt4jN1_sE`~`B#8wT23RN)QiZ{K00N2ziV6h^CITpu1Qw=%A_<^Dl1x}gB#DKA{xa=m{_T#;x-hy_88US?8YeUUwaXW7ea?MHbLZ=_UC;T}b-OXEUP$jAge2R@(FKjrq1Jc160f^m{Wa$1OJ6}`=rCDH-gb}YX)k6nUkVpLKBCo}@_XxJ^-b8ID_7>-lVj`ewixfwc}Ot=VY=G=FawT6DV4z3v5^zIB~0n;{LnqkByH@C6!k^E=4?dE?M_eQnm1nST^gtt_N7u!mg)5-K3DaQ-_g^$F<vC1prw}fUO>mjAUK<m3DFGDIQK}_VrX$=bcUCkhP?JpwU<&E?M>MW2()_-$fO}<?U?adzfz_O=Ie2+d&Xng9FukH+4b3f6QbgV%xWvsSJc8Bm!)0Z)9*H6UN9Tkqq5g+OwH7NWleMkv$2&-T}+9mZb08|?YSz?V9bRP>P5TH+Z4WREcDge&Y9kITS#p<eSFE`=siBieqGqOu+7b^nft3sZFLUkwojcqwQZBM(%b2}kgJBQyS(i_O<Li8jh{yCwf^FMAMVmjf8N??Z0zQf^ZRn`3CA@mA}XCk&}N4i!EdR$eT*9Tl-`eF-rd75^g{-%6=CVM=CYpl;_hmvKG?Al%<}gJ6rbNhyL2IQYSTq_pB$KqSrG?cuI)=E;W<Tzm;@#P9f#*42vR@+hwE2wr+T@ibiJ+U@$#-nwVvuhM3^YU!H_Xoy_F2YJaE1p1U{&??w&ndd+gjWcbu8QzOI{jE0y}CdYVS_Jq+dQ>*zRK7$8v~VL*UIQen`rnm58wy^9PJrArxKh@&DZUQSa=3tli8`!F}1Q9@M)EPipdB<E^;98a$S0SuD5-My92ay2mu&@FFRH-VnaBtnG`nAM_%8?8*_?&2^m09X(?M3IFlPjO~nN!2ghyt}ba7YaqCHo5d|ag^?FYMhs}FtXG*wY1MoQpqi9*?otL)(No@7#c!IBJJP)9I44hJx&!V{r)VHQ`R<Iy8NG9MdkVQ+BnQk&z%i~8wjy-*&eb?L|m(DTW>_hQ=#O5hR+9ue-8<=0hBJNL^Vp4u`3`@5Oe_JKmZsTlgY#ZaWEXv0y$281Of`x3r_^ZP$iEwNT-}}fXu+a00<xm00>ZK#^jbL2QrX?3N)yb?GB->A2ci9RnSm?b9+STU>9-;_NO^siy9YUQTfqqecXTktqWJfwaZPD^WI7zl&Nvg794|Bi9iW>(p?SNu+ee+I=!v%-_yb-rob}|?FE|=*aCz7Cn~!}olTR^;LU|6a}va=0@oYppyJr(9$H~`{c*(0n6CisY?0Qh>8KJCz2L?>vaGbNM5VVH|Gl5mIieGHA`Tkw9OpS%@+Q)t-gupJ+G0OT1cQ2D|L(7FU#bFVR@nW^hrM0=m9G1}{Eg?gf1tFYwh*WInJ++;yF&e?;bJ5O#7u8sp)DGqf4@CSQTYt{ULn=FVI0Er>8CDKhCIhy*+V;=UCLq7hF*d1kaYtURX|(=Hwo?{a!@tZqGEsHKW!nBbAb3S+A*A!sLq|J?P|J2w039A=F=|votJ}y;4MwXw3hWi!AyblkJy0p-sg|vHPVh<E+OD46t{WjIk#U33@k^EgaL6>VeVXcYPi6LU&0=7zN<nSTUvuyPh(a=H_Q^An_n=E3W-OKRLISgQoT(WH&PQo!ZQibV|kfJZml7vBYx6XQaV)OhQ<Zj6b0=u;W8`$V;dmqCp}AY$o76<cIoD*hz=Ni+qpcd6-s!Rx#_+;A>(;A8|70%!$td-k)9<)v6Q_Qm?G<tvj34L0{z9i>NI|h%oQx#C~M+y1}bn%;B{VMw1#Ki`z6NqFL5Ks|0sp!wlFcjkj)JKqP?6#zxv;ipM<{h+P>v4aDl11BD~2;&U&JgltL0W#dJv?*piF(li4zcXO5q)S`JI?F)dC$SI4`~#xE2G8#B~WEc2EO8?hf-Y^IP=vWpvYhYQC5%|>~x^Oxm$GeT?nZ|^dmB!8T73pDl%;3>%A)w>6h<;DIvh@_zMH6!P>di}3X0i?fqEU;zhjvG`aex>SgLBm{w3>k72oc`2izEw=O`w9dG22v;&S`!i$8uTB4&`B%_V}s5F!Up$m?f4>@*&YSuElFmEuC>Dh2^_TUeQ+ogz>j=i#$&kP-ujlDyOHemE#1pHeRuXAZaQ*wg6F0fJ-tLgnXB6)m-fwOGD&PgIy=1i$a*C6OjYTOESc|CNWccsb~uaPEG<nR;u&G|4%?Ij+&mRf4oH`MApYa__ct;=<7ncJG2&Sk+6SS`8}%S&?J&$cQp0Uo0x7DrW8_nUJ1;t;1O<x=5BAckvp4}>mD@``s=s08fs%Q$=@-H4sDNZas01euqoS}vWX$bL6_;QK&f<@KlVx+L6f56dL5zKx*Kix<vVUnB#q5Jav^`K8oHlCgZKA1@P3zH@r=VzKH$;`Bsu}q;5k^$deJBydZ=O*hZ@rpG9r%=(mhL4ka0Js2>&IduduoPsn_$r{O&Ev|I8~1fDVj9N(0m$`%q2Vrd<=!ZySsAj`jo(yTzx(^XXz_eYf6u>Pu<b`*YNc+oN7PFz(@nwsj0p6*3B@SwVWT4m)ReXER=Y>#cW*Cm&KSe$AU0*fo(%y>s`y9*=~W&GlNn@CKrUBS%@zjpogkL9Wfz0eAlzJ`2dySJ$al9x5pcVuOS3W&QKyI6?4*FB*gPcI78_5-Bxp-PbD<nYKj*l0`}xKAny&RjTFiv&_=J!(96H0pxBtovugWDQ@MH4j<ERz-lJ((a{OJ$KKW5e{LJ<Q4Tp|s^&Z*Z$@9j&Wb22Lk+B1`jVB$++Re%mL{WQ^lMBsO)Y)*OI~*VSlRiLv_}8mV1bF>yp#Y>2?E?(c`bU1&5hhw($i@YCP2)Goe2N$(5QBkK;eSiZcYHlIhA5$U$s#V!J<9#$;-`2kmA1ZbX`ua*7_fVI(ah?q67vjKVGF`aV_PB-gU2ljQ1Wr%rA3<RRW_CWo20yOw?v!YD{Q9cYO&g=1Kjv`zK$ewp~fSF^T*B+K><|LY!8U=^$yE;OIek)$@%mMP;I_H{eq$MO$o4$#bDM@m{nKBn!}FLC<d5|vf9oDI{Thw6n8E%o!=XvqsvJw{E}pGaxfmd&5#%AJ5B8n$cY2uT%eE4q58x9F{4)evgT2dehBT1$LlvS5EV=Z?-yCbueq9P6fR6G)*M!i!ob8h#)KwSUtl2OLLz!{pA0)4rjpPZ)*e`_*EAOOE%^wMxH~`L`1b!{{uZa~QeB6d&r*}6tL<N(a8^$6kfw5JWXm%(53YIYepJ|76A+D;fRFZ#ts$}K!)c;!;0lPkmLn8Mn^gF1T9l2{oT|VVO+RgU^mjypyq~!_N*b{HSttZWCV%~hZ*-5-rzOl<s*@`~Q6D?EHS-BW<|hDVX!I+gLpp2|ccNIp=I!pU0~@d8_KpDt)%OzyR354EJ?jN9f5p<<T)m_&mkM_9bqG#BJVvm>mjVDwR%FSi<X@Ct-s*qE&FOwaMaWx-wClmnFf0^tt8jC_AV~4c6G$|B$uKB45|(eJi~HK$>xR|bofD8sUF?QoPB4s6l~}-gpPu25U^E!ZX759qvLpeM`HcF~4MQJ!Q~1exngR1?P|8WB_G!1`A1J_A<w-aZ3gi4bRe`{T&w%|nt2*T`#!^*8s$N6)VvC2`Hi8_ZGlX_$Ps*2K)TE~LO<))OIZ+twjwi-^Y!DCBzK<1G!prACdm!Uwh3cTL{htcIqTZO;I&?r-9?DI=2LM|O3O&UR>LmV>nnO}1vdZu|q{^>jVQfz4Qon@*p|JOQu@%kvgu*ISdq~l24|;l6oynlqZ_m013Xb>_IZiBf(H>7?aRYDCx+nT(_B<@RCwJ_KN>0q4R*B`p7N8EP>63evBr59;ijiJnB+e5;<M6o!q6*hS0?_(@Iq}h`2m;BZh4aq?H1)ZeV%!!yphz=(83jgwXM>!DeM{4o%1~70Sk|KURMm<JDk~RNYl|u-(TyrxTC}Zf;ZJ4R952OS^hlV2Fg2Oe%UtwsOlB0!_k%${=P3^<q&ST9H&oQB?%uRnN6YZR890OWkEWT+aEQVck4%+eS8K6-TqsX@vciv?dwP0?lQ|rvOI~h#e|Z@dBWb0yD9oTPiE4n9A_6xi6XzOWTs!yJ#5TQ;ehbIYqhzV0_JG6Y%Z7FZRY+ETLWo)=CB@Jl2>ZSfBO=6llfV$RSQ_ti;r{{rgM(wKX&cs`j)3hD2C=xM|791>e$N`BZxoa)J@suh5|-H^rl7~5I!{Gh4aw)Yd~N4jw##xiVAYCb2pTG2(>`9%NiKlKVGiTcNC`eMkauI&Dc{gC{!fJwAAWE-=7^hn`hN`e>5J%Ow(_E0Bj<4_KAfi$i2CVh1nSZd!Z;BSnJw?81i-H*>2reu-eWhryO61N0H~VF^6AGM@zDs(Dk7|Yy_6&b$)Hfhrq>l(FRz|$qj?cw(L1GF-HlpG`>%5**|n)#dmA1tkn@$)uME17s0A32yX-lbfN+eo<X!fzuImUs(14XCR?kOl!aMTT<UjLeB20b~VdNMA)Mh&*eF9%WGFR_;OS&*aDlD{Am^X>89pk~eO$@r!)R~XYI#q}vrFhS4wk`;M`39dp<C+>l8dV66-9zIMx^;aiYEy<`U|pfV(ukkVn8kT}O;-9f=Q7X*XVUA&Z{djE1d`*afzsgZKNe-X2l74cQJ?uEW5KyKP3<gov7@ZLfY1?JD)?UcvTfF!9DLF}e{&k-BG*mT9T|jJpjZKigpVc$cz9-363L+w_f(M_+GSZd#`8Eeri!Q%S7^|ctu--H5Q5k<J#}^r0=2$y#*&?DM3;L>hu;p(Lh&{p9m@bSQ0hE5Xhb2qW3a#ZB4qO>0IryF`+WeNlw{j;>9l73ZP(5f5NU%#)R1s_(I*59QeGq#L=SU%vWHF8u9yAH;0A0plA*w_##$>nXLOJH@JCDIa2}|WeFIPn#=rO3$66Oz57$nz<eJA0i|?RDS~Erz+*Rduuj;m}vg9pUM0i15c(GLxXGLIYq+q)L-je#pBKJbDUojN!KLdrvEjK+|uEh~gHVaAWHCH2MKIQgN;qE$nIsj|Dk=4(R7au7k{v%HP(mj0WrY@YDm2fBGq5Hc+LmYz8PeY@VaaJd)faPLi7vybuFl>ZPBkkvuuK-?Lk{&BO4mUUn8gash4XjX|SBs|R;IyFIS&|e^9d&>VFi5PCYxgx7*S$TW8s|rg#Buqq$p*9=HCnKY#Yn?WEZ&SzkOq&^#*JlX2IB=D2bNxdP{$Ea5b4IHE5<P~3^lZ{(TbC%S1-0>Hg{q};j@i8Nyf^zJVxs<FUKB?hs2zk#MG)9X!Tzhd0{x>!63KBuBM%1P@{u#c#`rn-pwqC0d*SZ;9O4%Vs|g#ifh*4u?~+vA{mE}TxQq&1vYSaFnlImZp_Rq#r-IE@t6$)s~U>m76@-PF&yKP3d<079sxUmHdhAwdEmix7{IgP9P@g*t5WX^y`YZ`)Eh}4j2a(RMj+M%q5Yz6Fq$tu<(pz&3A+A&2xWKb?A9SI;#&=_;^L2};`ewQ?x1uI=~C@XGK4xT+mZu!YXCb0@}jx6^iJFO<VIPnI}3e;`a%&5(uatXYz~)#cjWC?^Q$kL`h(8apU*l(mRIP>Eb}nK>k$~ym$~zO#J&M&=NBiP=vE>+E5=cAe8U1_E6WLC#jVI8G*ZlaG*#R~kIle`Nml{bE?aWnaSl6P4c2_*oes>Ir{6VaN63(YaLtWydfmAgLIggxXG9+FZNONp_G}6{d68<HUXWUz*r4`~OuXRuFR{M>+kvp(qsMci)PfV*b;vL>M76aPXhrmpx9^%Qc|>0kmMWf83_~D+T!%x7ITvJ6*KH7H-rblQXmfx;Xy){M%K)($Uji?8i#H+y0=R9MZluuC$x+09iP{`r@gu_2NR!jseD9`7uLF;!N*GB6pqmHeh`S-6E?e%THj3ly=ziRv)mk9k{9!e%i06kL(&H;U2k2uo4#yvpez6GgA(F7?QD4a2D2gMHNLcfNO#&+ISHnwQNCu=xB)f9smrAj}0^435xl8(j%DANh%yQwXE<g=0Z)#)Lw6Vk$iu<SsTFp|&{zgBrnGMMb`<)|}v;cQeU+ZdF%6hD!q*xR(yy02Bea7%7WBUO;;}wNExxCVZoWFrwv}vfIVvg2PhVdoY>~IlVh`NVZvgkb|4wy86cw(%W2<|&9srl@wDec~({(!0>+{!M8@lp~8f4m^!MU=I%Ri>%B9^}<l1&tV$_e=<}UqD5l!+!aJWK*9IE^Z|oC$+P_(Bme@bY1byo(-4J7j({Ru3!ImERBd!rqDKUH5T}=0;t6{BQ#9GG;P@eC}3$59T1o*${zMjQsBGpn)_&EGt3b0lnuOA=aC&uIR$I-(}_;@sBM8KQc2!(dT!FlDz2n@;e9I<;hSt!%19xzx%|H0+^Gywh;^WGRj$aMqffY+G`1itQ0R{P_aFbZopx;2E}A9`*J2MU8y@U-Uv#^4jzEVmCiyy|nWE@5DMBR4@S$o7&&KG+FVaH+{6L!NX2??TmrLVtA}n+egj0mF8RSh29BD#4jkGcPP-5K~We$`Z5yKAQfPLD)_yn1>N|tDTde-mj*Ij~;(MdiC2L}-hu2z)7ytOrrrzXj<^&-#hfx4S}%!Ot#?JcJiQr?tU-bf}L+R02&^F=_rN)9kyMf4jVv-g%6)v<Z=fc42+)jR{#3q}Uw*o{$obS$}Y<qN9I%vS2$zU-MeNb_4%LmtifDZsmvn!*$Jh7DxHAi-1EjBMa<R;-UE=-Co+b|oM9@u|^>Ir5UUhq1v)BJN&ClgMd*%J)<t<zmP0{2Tj(_{{HD{B4&Ae$j%gQ}^^fan5Ph8AJUJV@~QAOcqm6u-X+ib9EqVjZWM{*@=g{mfl?LD5l@o&<=&nG>%dB@3JhNn#~!~gp$z!$9Bkh+LS_IT@=1#DZKa|J6|UbXqk5JX--GfQ>lTW+Vc+Las`ZZ_q9d4+yM6&7RPY%ciW?K3zE8N$}JS@7y6X@1?uI!s6gpbt`uW`G%tuuDowgiOxz4SB7xVG%<RS8H5nt#RS0wsMoVT%ycx}W7@*Mso@?jzNR#G*ZKXnu2*9gE$}Y}}Syl2&7GxU0*L}%s%WXn_xv99*<{n)S6qSmnO~V)%Ky}khX;*<PXOWUec{<GDA>m)!M$*n&2}((g$pz=5wCgEWEHMyB7rnc@MYdc1;01Cw0PJ}JHg8s?{2y*%a`Yp7CJk~s(O#E2Wf3>uOgoB#m|7i&a5^6@8|bzA@S`zC1)_nDqsAm<Zezu3oA(dIS>9sACzt0Z6j+gl>0-kqkTSHZYn19r8Gs92vg;T^sxsq+*T;~tm;)`7^&%Ihit~XZu@?Rx&e4`f6;9{+g#kK@Rbofn#Yv<q^q<tp`G)=mYs>P9H$j&`3hJnNm8gv#%2sP9V<b^*S`%TsMu|A6o{6}A)f~}TvpBS^e7JJ6N}ALdE{&1wm4VWuJgrIu+q@42Oj&{54O5bB!-FnleXoeM&KD-cm8t-C&<e=1DmJ0nkepr7;#!eDg|V*DhYk(UaU%$AWwT@;x=fcofFJ$?Y~CLL6e6?cW_mxs-dE6YmmzB}hGIa~0$}RpAX|p>=GQzi8HoF-1SqKD+&V<2c1Kn6=Km{uA^rC*^b`NNKyE!(S7K?Gb7>7Dt^}?cZtHhlLeJBZ+ma)&*0?0F$QN}E0AyGEs;;8zK7JIgg#hhquyD1VW^c^xkA`@^j)Pc9!Tg&C(vnK-Th2h@s-QDrCpB7dqURILBwY9mt@acjeG3#qPqKyO)jc)`i>WV@0fvFZ4?YHTQosR08Eo)Xv%=E1kx6Ya#kILe@;t>t^*Y7coQ(B`nFk>??$80md-}id1D-s$718Iu4t=T6CPu<ky1iwZ9cHjCLYs05p<@px6i&_B)iWKP1$lM?dO|_1>GAYuxnOvz{^AL|IBUXdsbhSo`F5kqtmip(ft8#=gRGl(i>8bLotY(2IkxFuA^z-RZ~Ee{vd5PlR>De{CAwPv<rflb`|hZ2pm8%3q!}i3dVfor!OHS$V}mHyBcw0{xJd9~OKk&m+-rkj=I6P&hs=(7${#MNvbnH?o0U4ER|x^_cOAhQaj444w<>x`a~3+uSwv%5yAns8#zC=RE3sMV(HoXj+TzY_f(@f>H182GubfR75m@AS(g5k*R3#-C%w0z~lcpaw4^LZCZBkO!Xe<ykqxS6qrO{w%&T%+btgJoEVl_eFi-=Yy;Ky?-b3KTf`G}#Ge%kl>pE0>JAd?c0QDqlJvy3RR+PI`dBZ7Db7BnTFV>i}U)!%Xb4sB)s{#T4IYNu?3i~a#VQdxR2I?(tqg@jN?YO|Uyv=oY=Go=2Ue-9Ar9;3uoK}Zw2_3HvHvAa=F_a~_=iO2q9Ft<bm40d%m0RC*5Q3a|P9gH?;3`}U`z+RrYn-eh}hIruu^M|8fX2&*k^;#`ewdp-1_&`)&>IE_5B7hT?cIeJ+z2b4rM75DRMXDhiQuR@!>h5_HEE33}dzgk(mppDF_3A+Ue9&)V_=e6}vauL+F@dR|HS<$KCBcI9?B>89*ks@}`hEPN`eBTMNRxoTet)DlM13oJVuzduVu5aWL_ICnL3y6&goBbov>M6;LmR{Vj9fxRv&`gy$-8LM?T;$-g{Qt&7m4w)GlLE+nuT%Kl4t@DVl{bD8h@5YLm=bN_0h|%_WfhL*0V_~F`?h*6RTwr(bJAbiJV(4YaJ!q6U6M1i67=UxCC}HUe3w4DN_f3Z*eSTva>gM_lPw@fj*ddpbt|}Byb#XdN87XZ^9<0+<yQOJwSw=E+RM9G9<Abbpk=7q!>hBgEa^9Am@4sQ%ZY988OCs>L9dC!d<8VQy}L}$KR<_PCz}O__?sNt8*K?=@5b@E`Klt#8vww9~o77M5J>Vj`&@db!Q*p<h7BJ`|!kn8qrACatie#az^Y;<-nV@#gOG#$MEpQ+NSX#a*3kJuX5_ak6^%3?%PNEOR!yx#1PC7`TZge)kk(+<0bEa*H?zd9$Xwtj&8wTC=X_Qi;t>gL*|B>8R~TY`-B#15Wb+GN}xEO_?w{QKB<Tdb>#pT{ENq-9I)z1&fHDt<*4$q^T44Q<Vy#?vxlTi0>vy6b?V(tH<Gq;38f_M{SIZYLn=lkrzRfuVtHhf{cR!{!ynw$(`JF@2fi7YFX8&#khtB!{Nw73c1ZMk@eU_NYGT&l+My4PRY5a*I>*_7orM#kn>LRR>-sI{A@KKM2Gk!M0evN?p7t{1P5cY$2v%(}v$H1a%`_xUfpS;fTC4QOC(8vrL9_FXV0p5SwCf~>N<Sp?1)9X@l{|PocjC~*>gOnz+PThe%&&-o{FxI{=MOW<I!>7jDZH!lJprR;tThFQzT79ZNeh`gpcF-N21T;9XCq|34UpUgX!lqypW|tBcz#D2D>>0pXU%LgPP_%ZGZ=kwCAL_Q8=)f~8kf!VRlKDcp%hV2H5ma2VpH|GCxzRoFBhEqU6_U+^^Wv?;JChjhtR~fmi<m1Cs?wk0tP68m%^dm5RiZKGx68z2`5^=S6Ey<)O6u~>w7!XG){gSQerPr_P!b-v3QRYgkqtbPy6%yDJ2)NlzNKdjPV)IC6>5YQPX85GSJFODN?Ge#VosB9C9VYM9Wd#9FC=m9Dtekd4-Vzahij9if{KjiiRSk6g*$^M_p21Ar!V)=cXftgQp6w=1aeQTw=eTZNeFiru75@=NB$rlW+d3tY5jq_IBZgyq4?8E@t#~GoYg<!zi`AZj!dyO*tJ=G!n!ik6dio#yH&MvNL7?;92wN#6=n$FPTepzTYra%@d4P!O(=+HKzn?3LDwWIv1y*k~zp3Kg1JWRj<6g={|>}0Ya8mMo#L9dlnQOc4;o{{3he2&M+Z%Wj<l=kfq#40vuJBNqq73g_(eG*v!FxglJ*Nl20EN1XPenG|UhkF#BAkr#5ah&MMkvG#6WFZ1Z8+x<-(}N3dl4mqg!;8zYJ``G4*8{sPdOK!7NJ_U1I=f_4vgh&rworbLYrBzx<}IPaVO#xo8JiIK%sgKcQ<G3g7AEb2P~$?GStGkpWceEkSeXYvm~@psi8Ze;@c81+h<OdL~Y5YzE`pTw4_idcz^V=eoORIfD6A6ONxWks#U<K8{Fx?N>igjuUV!UigOu6WPwN50mEmLM3tq*M|0D7ioo0>?|;;@AJ=_`|_e{Jh$cmMUGz+HxION>v;oITO*3XA<e7G|z4^c%GfrQQo>JqmS*p5#Yh5Rb$qMb+&Xp4%=sP8)*asV?H$b#A~Lz%=5tART0o((Mn9Mt>|v^Q-|yajWvx)XL0dwjck0O$VKTLOpcb8`HlY|1v_S*XI&$WsBfKbq$psDBAcC_D3MA32myIdXv&cNMoDoLn%T(*;F{3Ge%6T;YvrX$*M6J4U{TiX+L^Xwq3P})R)b@NLiKRI7k{O-$aNuY_f)GwGOqLih30Y)5{6LelYb3Ar6Zgjk_^t6jzuRoBhk~74ZlX~00I1KzSU_I5BdgtmK+baRZ##;#8ue!9MGsQ4FFxD4!PjnmyQlQNkI>JgY{-lXncqujpbB$%_@QY3I09m#$LEh3p06Q;zUH0-(hr)c7%RQO9xG?g&t&)ud~EJ&mQI&FxdJhg3K@~If#LWX2c4XJ_w#h-Vx6H`vO&V!o?dQby$Rxvy?rRk_%h!%qB)^r7iKOJFsf9y7fI8L$5yEWEYFAgUfNuW=Ot-sS=noIE+7ld1b}G>{QZ7(Vb-3?FTK)(^NtBMe}VA48XLT;8wY0uLwA>K_N^~FMky89(^H=0MMg=zEa$+QX_bS2I1hZAbUHg(Qp2-BmY*M#*q*-k!#FNhqzu1;>gM;^mH?^k9ATPEJEJ;%WIsYY-Y8zpg6|+Ishh2QLGb$d&eNQ`BuuO$IXYYZnWx!q-#|B!&k&r&#0QYbcplKyO0u<|BOG-5u7VllsI5E)}f!pRyz>r5F5pG&?;dZB-&f%njcb|e{H5^w|i&_Q4L9lKpAffXyd|(HgbK8QTq(ettV@6C8P#DPz$CUhS>nbXXgQ(0`0IGeti{wlU750r$I9q*X@lXg4Q_gmkM(Hox&5OK!ao{L;4yF!vb`Urq>bV(k>p4x`>1hAik=O^fs)u6MvH-$ArIv@7{C*XVOIq7YwZ^Y-Q+l@xirAz99n-9>F2P2+<dd`;*i#k`G3crQuwKQz<ckvz-HQOx=k?3!I7DkqFu+dh*$VU!L`z;j=72C)%d3%tL5fnh{|BOl^EoO1Em6Jz8wN4!5laNoasVk-%;ZK^Cl(o*!-r!+~;54uwI1ao0{Z$yXfux*`lMUPh?WJ4Vjb6Qs?8tH3yOmqg0;_ar*&7%Hiqms<H4Od81@A0`MBJG2O?PeQSmi|ikw+S_Dsva<7mWHEyCM)pZw;N)|4-75G*=mBdauz48;^+A}9^(=bk{DHjYF)7a5fy;aq7Li~+!gi$JUxd4%ZwejI+o<e^U*`2WCAJOyfZ(AnKUMzrQv)^krn2wHu^W!)b^=myem=4;U?39g_S^^YS*xRv-3${WUy<Wj57}&|+p#VEn#lVL%jH@`j-Qzx6rW-nt4#KgP#}eEFtqIJZCf;0&`PuwP~;EcDlvoxOsO#0u++|d=?SbEUV`RmwslmTITLIE@sPc@X<%z;kdbPO$W7Xzsnc)Oy!WHr<Utg@=ZrVmh`OM!P=xa8*un7zP6kcS;CcinKP{S>>eA{h;tfkJj&I_smrnkKA8~U;$&m?TL}FVsGU;3CWm^QciAT?P{^(o~^5zs=cm7Z*0|I7jN`VzWcc*0`2ZFafPS9itegK~X0pv(`sQD|QiLe5-jUl>EB2s&x{OuIc9kCT~d{K9k)T@rTEy{3g#Ve-=N~=y<8Rw}*%Zq*~{^{ZG)0W^(?kmW4y%K1J7%EMY=ciNWvmC{}{SKggYMuE~5Uz#fO~TM*UoNC$SO!+2)3kQ=T^i4o^uNK1DxMr^Uv}3Tp+tOgX?DLx3?dblCn$M7E%0b2AJ1y)3Z`7NcPzcWFy!e{k@EV~sO^oB7=Qn4Pe}JOzJzRH#=^8WyutmEj$8Y8=Al-Dju(x(gUjwTK6HpjYR2dVkC!#=0@!vk%tfDEw`y!$O+jJW>|MQ`vq;(ndgC10?18Y$vd_}H<eaWe8HrOZiED_f=pOuivjIRH&ODqNU2No(kH-`L()T)Io6FKw?nNE=^L4{<A4FG?$Q}S?ugSndl+i9t%8uAqO8oO+J5mnfuC{f>@PjCK>nu#^JT_hFv<8Qx4k2)ol7oUIoYXcN@P&ENx>A=`!cG!`|A`mDbb@GxQ875$*Rfmt8;}LNo#u`;l>_ppDu<ftSb9*BG;Lke{D0g|)EoFIiHNxt4i&iYTW-)yFkfAS4J->`nY@kh(l$4@uTBC9klg^HX9iGU|MG_ea?*u69B{QADrgYfd}J1h0!GePyN$?T`+8b)EU@2~Y9Kker)~@_njn9R3dkAi*>Xt6_r+K9B;I$woDRzGxcK>NjD8uz@AlO97t&_Cf-Rv^HemW6|Ct`)g~A)Y<e%eaIZ1YfzVi`ndzh=n%-8_9!NnD_9=@F5;$QU}Np8zqObMAg3ko^zq`vD%clWhTQ6151p0!nao#bt4yq3D$tY8AoV9p>@xu2S9m!1CTk+HQsaR7o#zH^&41qEQI`5UE8#wX)81q*Kl7J&jzlIemF4}s>RH_jw~@4dhw^a?C!8P6a^an18r{B5RRyF>|bAJ4)a%&liHYoye9A64*DF7Gv6A(xA00t6dI*Sf(*m4N{={WA8<Eru<n-PGkK2Wb!hO_Jhea&{BITZ@K!j6{U3s=Z-R03U$@89R?+z>At<NC(uy@KyXDckT4zBwKW|10bA;0|DsBx}jyXh%A)=s5}7H@CD6YJH&*eD0hzu-)uwm+oT>u->**vgYtLsg=j^In?qfrjG7%RbpaZRD`&P%^aGNtL<0e+5EOwbv{H+sW{6e6{YU(8<MOUh-p&Odo>m^^9I(JsNZBZ`3LXpkj}V`N4`0s2^2**e0d<m>*W;DLbFcgk{ffS~{H1MRnWezwD?M%+;6c*Ry2#<dXQbY%a$@`sTG&!I4PGx|FZI7U2VwvK+fraRx2=5dT+cN}Sx0*B&Y`<3Men&@)!%OiI=nYHo1pBj`gYvR=;&`}Ips(}F^jCHc{J60*!H3QBSiuU&-E`BtM3cG>WeF!eJyM@JFt?zjiOB7!9kEc){&2#egm!|VNB+fGfjG75iqGq8{M_V=qsD)$7#g%2QGK5?Uf?07A)`SHZ3Ch#ddWNG2EncGl5>+#0-Y6vaJqhUE)ZYoD(dSYAW{t$fFnl^o26Am*V}1r@uaqX7u%FKQ)dIaIrn3Ve-k+>+=XHBo=O*)X$XGyM>=c8Q@7*+;{m6^m`ydl5I_R>2RS=MUQA3+=FwhgiLeLfs|-U%86zyyIG+xa;YqKc}nbR7dqNDbRNnE;EYE6_I?gQN`3TKVC`QzNHN_m7IPp+9c(&5%{cV;=t*VW5(GlpfN3O$hwRHA$J3H)COv<)lQLbCaxO^YDm>kUja!UV^N9|z5{PE1hQ3vKw77sMbG8NA`^b7Zk(FMbMwoNA4ecwJJLO@iM5%c|gSXb3xocifS^7ID8*q4q$9fHSQ5p*)PM|ee5PElfN|}~m67Dkqn_Sf8XVejH=YZNa#tglg!E9b15$!lsu-WF%sEsG8xVz<RqugmqKysWoJUei)@i8mL;gyBJ(w3Y<cDyFnvT}Fk<E#zz{D|=>A6Z<SYYf#AS{GkWLmH#Vuln4k8-W+(J{!-K2xJlWa=V(~Z+sog;2=YWJp?yFjKqaDoU_Yk!F_8Ky`Gn~XymfFAqA{sq`>Tw0=YC!fzJxbmH-(Hba_ofSyf9<vFdon&_-#jACz|#`8qXI?-3L!P{SpN3eqopNJp#tk3+>BO)9q1_a8i#{Qxp<hOvzLx_mKL9cq$kJ%B{giVjF0wQs~V>PEt(;`E?ot52B2>-_QA*D{gBu|D~y&!)nuix;drzs;{(XhAqYO_EW!V-RD+lvNByFd3<jz~Kx1vZ01~oO_Wy9;ZvD<%M$t#M$W2m(v;|<7IjU$YJke()=hGiY0yMFNCUalVHg_j@-CfSl$IguYUsZ+|89EV6nQD0D$+|TxudMi94S06qKUOa@IGc>_ZH*T3g|qjDTG=&%A@hq(DY3C}^9QY)tL>9E0{KQ%IvPbxM{^1~7oCNc;#=(GX}<kgH@;^^_7UR)l$z$_00MDfs)hJ>T-v28$#dm-??~FPkmRwBqH5<$-TuRKk4@V2&<gVes1uwGzeQiKQsNC^+S?>ZfKTk8U#ub2U3%dg*hT3E_&>8rlpr-wbRlnXco{H(-xYM(LbVU2FhHt%mk25x9%k0N~pql+0GHXyS&lISVJdy#F1{{AQrW83nwhc$%X%EG4F}=~VRHBpTq6(^f*-C2u`^iF0Jo7Wmse{|@1+LyD(Ka%UsfbuPWeEveYB)kJMwTh}`K#<ANp^v13#QqUd4+T^=^S8{>wR>sY_$=i8m=fFM}(zP2>0ZbofQ{3#=qD!Wl|C2}Rj}ut}=nY$;T$8aNA;2>;KZH+YkNzq4pob=N<G~C85gYDBhI)zj8lB*F#f0kS+{0J@hf|R{0EF2#$M7x-Sou+qDTcw-2~?h?19;O+0a;`@2jdF3Ok|boY%0~dUYy=TYE;yX&)5*W8s37gx8tR3RP%z>@ng(-X=jIm20>qnwtt5)b0!bSOI=jf>h^c(qyV7XuLa>)COL!(vP5Ule^l13Ad~A?UiGK}?Gi)~d~A@gxI(&IfSunPXa>YiKL|1$lVRu*#KN!Snp!dQhO1@;XrN8lQ3-iqGlC)9YKKEfa03I;9tD5N+Ra{0^l!M=<b{G$M(I%RaoI3PFB2bLnhaY5y4x{+oBS7GFkDP<e*c?=V$0d*ZsUeagA;Q~hUX_6%awwO*~I8vZ~3C}eCtr7<m;@0nzKW=-qF)sd-E<VIlTn80tMr-9-HT=)2qR9CpLx>y01q<VIdhghzhh+-hO0i%y?EP_S|Z>RR61nFgr}JfbB#C<tWi9xj?@)ZJ`_p<(EL8L}-cvOjY`~@}OJRTeli=RmW?liNh4%?onP?g$7RRGlw96@<mq7DKsguV~oL6>Q{LZ6$gcO3XBQXk9He2A%Bk;yhL-nlj%Hfvhvdb8)BwRd~H{&eG1Jo<kxMF8mq{e%5QK3Pm3@0UKJI`Xav5ZZdS`+%M6>*6HYpdw~wmrjEn$Nc^GB1=>oxx$f7CpF>R%4YI3H?0mBXaly;CI*Hgfo54-9Z24M7lB<bz6F#-6!yhy}GN{GWFYEIz!g{aig$g}FqMvQp|H=*BZ1u866J>%W#ifYinzk!%pR&V14U9`z*QnbL;tn|`vGFdvpJ_qe>9sVnUWG!ope1w9S(La_~M#&`|BSvsHMb*XzOwy+EHJcmPL(F7gEC0s_-L?7ua~F02;Lh*`n-c0;*Utx1*y&4rkm&dZ0=~_IPY=%*{bicJE#;TBr;SOdr={RTUJHbbM&&VP=k6ppNUL|zM0=s{ogjv{dgApoZZeisHo?;TkOMioL9q5*@D@}t{P@^FgC>HR{R<96jI<l;Zo=pxe|i8do)}AJ_Yxoe5P%;&XXF<-hbdVLg})^aJpE7>0+3ma2_Z<S3T>J{-e0umew_kwd0>+b)v1^gV)OTzskpuz9gxDcqC|Vx_-F57qW9)n7GO%yXbCz<eg^NBrysl$#Q6VcVOPyFr<&a){7;FXpbZnDU>4)SVl}4^&lDqqxv_h>AQk`ld?FFq7<l9A)`|=AgWd^WLOcTkaGo(eaOmoNeg4ZmGX^k5MY!H1DMG^pGkt-G1b@z=!tXbZ7}um6UY<q}5Xsg9dZ*z5*u#;}mSTZHh;jo$8A2nFg&yKK3dO`FB33(0_P?j`cWCW0`A0Jf%#-__JPnl<cO>2WcKY+kX|$?v85cG$2&m#?eD?d7cObS(;X_4o7JB^m*~%&g{1e*s50<tA2`L}%@A2R)OoPeJvv$c{D4P%$u*yU{p(a7M;>nb6V`jsn7?EIz(Zj2rvcD)C)1=yc;59tMI+juYaC89r#faZA^S~KgTDa6VZFLb4Y3QoA0R|gG9ID2gTl)kkW==0`;N%Ko)Qpvr^4QPn4v8JrPzMH|`f-&X01k;O0774<Bpp88R>;R8^kk1Ev`ku4ohk8C`Rw?yK!}jk%B5^ayUq^Nf4@*J1VJE_wP6knGyf$LV}7zuKPRwcUv%*@g#|hHWe!9=1YyVyS8tp+>uzh9bM4D!S{)!{(I?zHlfMwD<6xk$?(Ms^JTV>5`APXmlkt>O*=J|$m^g2iwfNZ=s2kybv5ts$V3iz+O`Hz84^kDPRR+;!>x$qmOPEdZQp1p`Z`}r1+Kz0PP_}bEaCd`C$qlPPY-6&maN~@tgH7I1p$Z#2(cBC2mym?Bx>0S;I*gnk2Y$dPY=6@;w&o;!6_r0YFNJT}SZE@4Z6P!sTvYJ%g3V7LNAIc{B!tvk!gXyBT+){f%Ynk8P<XL4_$O|7EuO!>2;f?Tn!TC*5n|uI`qhXs0dfq(Fs0IoeOZvU5%tFAZNGrBoZD60UmJE!XLkAGSsqOKxKrj**c-I28|qY@G_ExBVVJs2XzOi(4d}=J@*VWNbzVPC90fl?@`CF~24_zDx|3c342YXmU>Ku*KwJKV;C*gk>#me2<Rf%vC)QL~hCz~?pra?SVr&9q9);n~dUSw~LBsNpWb~k@dVus8FCQ1N(Q##lpYx-^rP8LXhV%gG#p|hIlug7Ou7aLb*04NQ23=4vY@V9#_VWF7UL_5J?Uc%(SO|q2)N1RTXEmU;ofkYH7nJ}1ef=<*_4|^Pfy96Hb%raSml#mf=lH-qX^Y&ZGsCW~xd0JFl?d}L`m1?!s?mV{<D3Horr&!Vg|_k*u^pk7ke4G637*I~g^qnXR^;h@96)G6!J0R2bI*ohzte2IEiVMo)B)bFSTb%Q#3?kX;);HGY=<e}X#%jr`C_i-)Wv#1t>_}&g01XWg~77`97sMTYS%_IFjW{Wj4*qJRri^v?RBn{xeD8(X<@M<^OUQ3FwnluiO-6SV-TnjDA%0fHR!3lPx<N`o&;9qgO(2mD^Ee@9;J74gL<=f`=XAB^R-s-A|ePeZdIY3w;h2dxm>~pB0hi<ejj=N11$7bkumwn9UmpG`5aOuJOsi!jI?(rWWz)QsVD<a5s71(Upx<OG={&$8VIMeVmj3oFAai)9{>iE`Ehl-$f3YcOXJ1AG}F?)pO85rR|{wmmF+KObSGM6Qd^IoW7v0+3Rz%Ya`f1>_IGy970H$~FT|t@E9#Sf`GL9c!tQlxUzIvmn9O}j%y7Yv9Zi%wXCP){rouP<1OJ`E&9B{JnRo?hYFuf%Y<NBx2KFOT(#`>$vO*(}Ru;Yqp2`d~uKOpSQw%e`nuv8l??Vj?a5~iPFtN2NnZ?$mtw88gS9K!+Dzzy2%`7__bSmHxQrOU&hB@Lc1S-q8nS|O!x>OGdMII+Ux#F*5E0qJ~!5=9(b;J~35gc)U7&-otS()<~DhZ!g^8}<u6z1w8m$Q;1a){`>kPE(wmjmXhVSYEg6yLOZ-==TT@;il64N}$YEACmQIf=Ufoxyn;<emgN#xYDg@MwlA2h70B;u$zH`Fw5J8g{GBFv&G-q<}fN1mG@yfm*m{hMoU`?A(-;Bzr88n+){4QXCcuWK{xn1gQj*1iHUkVk#=8RDqeNZxhHMP9(<}_O5BFj=HdW<XUR${!E<hnR6aJzLA@0vw_-{yxW+bk}D%UXQF$?Z@%8vZ7M_Cx^?WExSb@IC1^knkPVY#h{U-@=cp-+a_WM+qCf(XJhxPC?d<X{BF^n~BsPsMxoZAu<Hj_VwI*Y0{DgJ^^sJh5L9`$e*~ugm*R__7ogKfobrvYy(QR6`m3v#eRQ%h9zoE7UaS@eRHlnPa&KfqB&iD)i4v=9$Lxuqf$S^<v83s^13vSq!ysez*{*0>`B`AVN_E5@&n&G+dpkNcl11eGT<elgyYGV^mi8oB%Ighw*U~b>s#*LftMBN{NfmYRvetD!))Kax*GZ`cTX$zlsx&N!?r{_b$wv5@F_5nq5dP6tobjudVr6qYPOx)_ca9>kf7uDOFpw%g$O_i+9A;#ND%HF@;1ZPP6tjmJMdh&$_Z)HHuR?1qTxw@uJf4v#wZ0;Y)0vrg?Km(0N0UBsvfdeQ+5Ws+>(HH;(2$&oI0>}fBWD(djsV2Z-(iHu(dBOz{00A14rV`iSI!aaE*s?AO<QwiPx^wibwPSaKE*JL-(Qm4+&MnfHWY(5Wb!)Hx&LgeULZ7RdbCXzG)p{@Xcr+7`%b3xoN7$Stx^8|1=SwwyXJT_?WPaTSOL5&1htzCr^Z!B|B9QiomjYE9@9a1^R17NT(3)!yOxUW@Q7E{9Sk(qf&fs!I|3IvA;|vtu62Q%l+dVSHvh%U7V-1IFGkx6wvXYlLyLQN<W-hvadRvwJJ|jokBI9C9ce|bKzd<+?b56pNbbX+KfCfl|01D_Zowta2l)ZY1T;gwbfwI->^Y5#^gXHROx}Nr&3U^G;8ai`&_v*!~5p~WG?RSSHQ??VWi+M20S>m8<by=_WI!nd@zN>e7|HimrC<qV2M{?qQaSjj*LKBP^BAHBF7pH_FELmUY>mcdx4M9EH)^S5{?*AtX)w|(0@=uMpMEBP!L)1%Ulv!@uR5kgTGi@syWD-%kpp=f2i7*w40$IY7b&4CcruGp<6Pr?3JQWp)Nv<L3GV!z8Z|&1Lo32}?tI@WHv;%L0j2d8EC6b7*Q<dNDAd2X}@vZEMt2WLeP2NcDb4jXMDrHE>`0<-)Gx2yf+!Kl6o#JA`Da5@(pE>-+4Pm;|BN5}&k^!G>D)Z%zQV^jnUEL!e+2*>LgA`6%lWXS{ijj&fD`R!Hxx4RNlu<LM)I92Rrh~KD`7NC@ex@1eCR6=&SG(DX-RN%VvcxIGc^92xs;8q^RVsC6YWviV#9bZrH?)Ymx0^&T*&rm4a(Ua^LEuyvWUr}+X$oDgcPr<k5+^d$RH|2oDzM+-Z&I)Zd2Hz3YSAfMr~E7%J2kcHS}MILJ&}YuqDRMq5Ew50IXFP#UfaD62^v$@oIdxj&(>~AK|<Db^&@QTZSniF({D}Q68;6$xvs6N5l)Nedc;{{#Mad7=>igk1q}+931l!B>8Vs!84(I3NLZ2t1rhKmc+WCrG7$yD;8B`KVgQL4AS0q64<i<IPID1J!e?!86)zAFs~ZNR;xSecr6#ICO`0GjVFaYWs0R^Ip@^8{Nx)+;79>z$P{8XF07jDVo&paqL}GrRKno^RN}J7Qla&S!GGLGkqUSAONS$XwD-g&4DdfO`f|r^BZc9<BXjGs}l}NnK1{4R2Re^wbi7`Sv7Zwf)OpHn7qZB>{<H2}1R^M|x9G;el(dykz8)M;t5j_VafD-$3y!Ut&?Aaek?mgg1>$8ZS<XnTYB(nN23p5=|J&rlod_?cD!01rkQ%sc#rbfc_7|(mk@%eZTG-^Qw0AE4|RwUrU!%J9cJO&Jm(yGhFp(q{71f^0+k0euhXe>NH3@8srCm)VRG6`4&$iaLnkJG`#&_Tw9LB%5Bt#87cuq+l}#RD1$3}BJiwf2OWwyrW&z)#0M5>eOeiTbuKOZK^CatNcV$uah70h#2tFK5~6oNjN+*89I8y3Cqu%VquBSQlS56XLMzjp~dg6i^g~H)@lnua0GM&EY>v4w1;`yKSy*-#_s#jnZiI<x({R5J%OWFXo)9r6z+{S_)LjGT%rPX^Xfk#X$1L#1217__!>kUhHAXCYB0#pmqk70elt(;Co#7LtgUUtBRJ26rn(Zr?#p?G#cy>NJA!?%n&!}=Z?59=f{kq{$&dF6slP*xvH(NJA^k|OE~b&nI-XZSk|7WsyqC|pQ*bt64@q6*SnM<J*iRZ<J&inET|eq6AlJ*J|>)3#JDI34+MyQNK0RrP15$a)4!R1du9F4&ZeBH+*(_Drm|E9TDQ9+zvn75XK#15KYm(9P8Y_SA1PNsw>BQF%<9Ni+>`{a(F81z;xyQZhHSz+8tW3|QL(|aKhh)-348J`%!A3NFwgNMuqi_Zlh)xIu%7|azgn?nFXq3Rn{{`;vSRDj?}O30ekGfT+%mB2e%&-lJc$Jc478lP5pC<KxlLPBGeSwb?p|j6P9eO!;n?LWjw~;O0%+nD=wp*Ik3`a8c}2;!pJhh6?_D^}L|GM;OQB}35$MCAE;bRT193W(#rih;c@q^%%0L{|fuJBj5Y$s)7ue1wFKO#-qm=DSHOzn3RBqtZSEtU&lYMV?pf#5>QIl!!q+J3S^%zJ;8Xn>pgaX^M<BTj4^<~e$^d;HUE$)P;LYj8B0s>Ien>*X-r=sJ<sw}bBVYT`4=cd>U!pwEkeU#e13F?A%UmylItLc-;q<kPv_3K(LFK-!18q(XJZrd@lGF0UrU2%dkn2Dam+LvKTfrt%Ea*#NNF3vG10(l3fz?5q>mDBykiVni*3_+uHLjelSR$0+CrLG43ci5$F)5Bipfx)_vzI}73ifJFeUB4|hOArsT@`6IFg#TrFVr2Tyubz#QF}IR69FNR)7h!I-@i}t#a^mlB-F4C$oO9<(^Kt6*`=fN*t@3wyC2uC8cCxhZl5%ricjaeInC6QU-DkVvXH&K`()Hc85oH<7Z4qKamtlOjEjIyA#rZMV$NihYcu#=^ND2UP@TKf46(~RhKZ)?P<>qHE<Dw($0wj7})qQiv;Qq?$g+=Crg2IDf4-FhihjmaVX^?ep%e+i7=}7~GX|LnYwv79kvt*>@>8C=GSX?T)l=;&gTkDp!{;%|IY%y@+@~l8AOcc~J-8Waa{wx*V0t;4URVvvOjjl`={S`Z(cN3LynagP1p*Mb=b!USBEK28Arhot%CJhD}kU+rYHqUHM+jnFCS3f;!Zr7T#B@GeQt1EpWH|+;X{r9#~_IfsP;7@GH5jJ=Gu1C3cEv4iz&DXtqT^rKNtsfIcd7Et_CidN|9T8!q8Z=<ep*KiuIT<Y8OAz!nI`!ll9rB}YJ1}eg?wWM9SrtAjvgXCB+g&%LLZg9<j}?zf?bv!adsLuPZ;zw`U9Y87d@(Bx5L4R+59EwtnPFXXNN4IMk|ufE`Y`U<kjNvuQtFBA=6g~TsRp`Guj^@2jY>_0@>GMVVVUaa#mtSQ(Mko|yQ|}6i-|L8-Eph=<3Ck~-EQRCw@XZ&ETgokIhW|!5XGG`?}`dYS-qxjiJi#}4$dvNuCIe=!#ZoMNWBgr3`X&O#5p)5I(3ciH)5Cj5XHlcl$lC}0zFIRSUR?>60736VlR`;lj}%xyK6C=tff1Lf0oTy6^1=S7iF0%T_R^r=rUj;4U+q*ok;>jos+c4MiP>qDM)!V!R^~Gck421`^9ZcH+eO;l=Ef<Cy;7Yf`5O+TQfH}cKi}1lXU3yk3d)hMAGoBop-Xj^M!Cje%2%?XhNXyKm(CxjqGRcIJZ$<H+<JJc{RDA`tEP^+yCC1`WtrJPV9kkomet&2(yv~rw|l4Y3rTM*<E|OhP8;%D3}J2D(8|(n#dbrE|70z!2-9sxTS8cw_Pz|mUDllDpV0Ursy`&0?I`Te83J#$E$LYY5a&J;IllOSU6aq&%%PTd1$v53`T2hCUFf8%)x;joH~EUE0I|YO3Vx+36#?UQfglj^GIzr?8!Bc<Dz+}rFjo*3DO6Q^psES*?-H#)<Jz0D@8xfsb0jh9tcNbfyqubHOqxbae)Jrbf4r_gZ4E8_ah*b)beDcw7XQ=DAzRuhu(w122xo8In|G{M7E^<XU*Rvq^4_8{B9PD#lpUMYE$2A5?c-BsO18I!a$`dW9M|H-Mq=gjQmc|>$j!LXU_hqsel@3s7i~jhebXT1=Q3&P_Ae3EIj?Dh2bo1u~;S+YT>BPi;Qn!VWAL7R_7v38<IVVzG`cO=qi3%M~Oryy)tT_q|cP_5`YktMBtDpC@7wXMi|WHMTmHsiJh6eHG>|(Dwqt2iirGv3?V2OEGi}h_me=0KtX41rtB9Kk-=nkQvO)S#iwU0axm$68MIiyjNk%kfz$;eR2X4E608Q0?sLIFSpXxC@-$a=t_suSZEUkbf$)b1qM<-Y>D}@RfA^2N$WO+e0~jP$=psfw3w@4GONacg+PUk-;Du7X{qlMkD(_bp91?L2FUifwDnugcGUch!X;3iI!;l(85{wn04{zt9ynLLGhD1Xm9Ux?oJ?}L?piq?NgYvM9Vw%SUiN=FP1|3WXgGaKUqCT-<P$Cb2G<8M~9zaj=AL+q5RjQ|HsDiOihehJ`Nazn<m6a+L^+0c<I+c$ws&pbM7L}CLqkNSGLJ<)WTD%CfXpDF;2@h6;hJvWkya<LyqtQgzv2ZNDpd_Kf=~yTfMmbgCwQu2pmv$#z4kFfJob;Y3W!8J035e4`DY#%HOi4j>c_5#dm|#yicrZDL@-Z|TjfQc7sHysZVBj&}%U7iz4GCq(=An}`p;#yk3ICLZvTQcHusOMu*g}ic-W--F@nY~)&kXpRaA~6(k40gh3M-{&h^@j$)9gsTp2wT8Dh<W!z8U>uPRkCb!|SkMinJ|`B8y;*G1hOrqvOEA#sOvcak(CjIErbDpbG~Gv8Yld%2YI!=pzTKQjyRw8k)|RdtO_QwA6aKnxlhxSXQIKn3&LLJRoDn4unX#RB|j;r#_E?6omj}q!>bUJPZbd7q{gemA;zmrLD`6As!eGFdpMgFrh^Y{WL^4;t=N=(jmXCgVTkLd{L?=0Y)Hco(%B;6R?#pI-Cb9--A^>4<rRfV{?IU5xt%r6_<}cj|UPiLe>~_4uwby4~(6F=6VTJLYB^g5l=*z`1i<E4@Iq<7$VRHuu^^{6oG-!=><u6j%VmZPXU9&iGUK0;wYVg0>VUrmu2W6(}X&W^GK`n!2@W*BOwALkrW;T4BX%*LItsB#p!_nA=AxP8#r!WXY*PIIqm_^H<@1_oC>T!*6Bc;M{$rLH5@or#6lw-IKYU@dkHw$P!fPxc(^FH2%!)gYc1F1W7+M1lJBc%NMO`9x^xH`2pN`?aarJC^E6UQww{PRRuu6f6@d~F(dIoIq$jf`fLPd0r_;gZKwDADfwZEM17!tb6^3>q?R1i=l$=OaaV*fH12)j2gRP)eqWol_cn<hv5Y+AjXLp}Bv760iA>ej!pJEY%;CNKR6lEAFAO-lGL1CmI)&vU@9$F{`mra7u1U*n%$lW%?+Yh6q$8hi@UcLyzfdm7F3>p(e2`CGT2SPDJK?=k1I2RHw5E(#jB?EJXARct(%CsvriX6Wljl@w;^eh-e?@jQ40m@30D57){u)s!2jXA4ISh&QGV3+_OoM-|lVuD5|EwmV@sFDm99^Ru!WL9Re_a1AU>QXa^s|^z);5JevcG$2`cyHn1k`x?R7#<f5YEXiVizdR9D3uCDQ#Ay^iX0B3+pBd6tP!T<AUQTYyHdk=Sa=gqgTJ7M0>|?_(vhO48mu4elODVthihnRI-O?=LM5NVFc>E>9;U1=4JexD;s92j%mkH6rB?(}J}w*v;?s@<s>ylpbvl>~%E9DZ63Yj3ya}C`$j9YL2^2E|_AUfifO$&Lfk=Z4V+@J)T<UHh>#4MAODX<dcemw;AQm2wK?1-+JlH%qKmnikz(9c~fmlc&wgmnwxS~R%p=cbSW<uxBm{)Px+scOOG9zp*v1+VNlKC^4LMEJ$)Q&E<LK>D=dz)Kx(Cb(rL{lLyvvo@c)pblAvTF2MYUZ`BC8Gk`T#<SlBaTpewfnmJrRf|qO{Q;V)PPup(3G3IA__$=<;=dE>8hrSFp7{kca{5@xgVgP@PXUz)!wT$w%#ol#x#-whyc>C=_G8j-l&AuIZjjr0Du6qKmZ&ZnhE6Lcr+Xj^gQuCv;m3K%MazVNGTc?VmgL0)F6WZ0Rap^AOHXWxD@^wpC7@PKuGEIWvv+`cM#4_mxq^9m0mmf?Wkej?B7}-vFZn31(vwMtsJ`ZWSp@i7-B5(umjnS8++(-$(N($2Xv`p6}`tYV6KGL5*JP&cHIGdwD0V{P0I3g<P~XTaZYr8TS-u(4*Q>({co8T9?V3*#ZNE<n9;eB3hZ{>9QB#FES#BRY`0Ji2ThK1acvC7YJN|-NCL1#cxo?vBu@;Ie|ik$oqS~%&lWh*G+)vu1Df+WWB7S$+us5^dV~iDpS7wQc~X?QX{1?iYAz3XbW+83hN(jtt*t`14=0D>*&6Pu`r0Hf=PrLGux^uN$F|W#do@f{aLzO~;gRZUMMPcA8y_9CMni{Y<sWV$2~X`v-T9qOQ1?v#&Pm_Mp;SY;kt3rKBe~K@BwM_Dk=K>vZV9_yPdc`m^4JDNz*W%FffK>s#TyctBvPJu=#VRRDQv_%elD}q8ZQ(4Dko&KfrQf=1DR#w=-6$>sK(;3><0|d_ptmEq}YP<AQxP?pM8sn4ZF)Dr#znjny`e)JW)!1rl-RJAp=uiL83jssM&mvGf0AXGkP`+4caJOR|QC!H8i8L1c6nLM1(y_JYOyYf>fV242UPRnzCx7!bNqW@WzWlxY84)!Hb0olOnqtKaZ$~)beIyus=3&HSUbbaP7#B$;f(6`k|`^#Gg5CsUbKT$F=Ze=mTX$8EQ;BzUp2>-Blo<asT#DH9)bUMF^yUOhZK71vfz4feP5>z{Hba8l{dw!iKK#JSKwt<fz*~ud^w0Q6N=&ivIh_pj-|h5R%2pDSx`a5_gVajC^M$&A`VJ!D)rT+O2&H9t1kPQ&C^xbBTewivgs8IjA+TrqqQ}yUi=lT*oCL><&0WDy_p@GmD=x7&L(pQ7Hq|a|RmZ0E)(xQ~yqNvwDn{BN~DgS^}qzfGKzqQ}cd434}mi1G@UeS9fdwQP{m-k^$-%bM+-Cvkp>7%Y{*~twfBSVhm@u?OW%Tg6}|baPWN)fAccK)n|N(4jSi6bZP!kaK;ZoQgPv{<h%GfNSK#irzv(4^sHO5!fS4NUVdC-#+~EZ_0BmZ_X|A&&p6W3mj@5$+|5y0KSdAj$>ee}+*~&1W(*Mba@svPN>SiyVzXr3VWWg;@-Os~9FxTLs+1=&^0bin;>hWc-$EhDJXEK@$oRd^pyV^Fm&IeqqC~B|CQkx1H#-8&)?hanRD87VmU;`rn(9t%P#IZ;pxn`wOd4`$qZ=CDflU9&^d*?4m=z)h_hNj-bS9UQE3jKbTmr)1IKnam$hD?@P4;pi!!X=n%d3E?&OuXCuaNU{^>Lu2Z*obyVOyl$KFx$H*>}>D%mB0dbnFZE3N3%fO-s-&0MQHbX%5*vs;&d1msqaR*-FzQEcIm=QF$i!fph%O-ozz%xH}zuOJ*c!jM7r)pNzkge3VHc(Mj<amA2c#k`xCmiDf{`j{Y=oN0PbC<y^7aJf9TA46BREI+qe+Q4Cl*zZLoH2L7V(x_jgVqa0*Q$6|!;)$%xKCoG`$<7Wf@-Ks^N;dvn{?lKk+xNEiU59NudwhfOL)WHDZm4UpdK3?%$Oye6tWoucwQ&!15jeHmFy%fy}AK%FlC7+wwKfU@*C6<Y8I<#c_i$h|13}MCp0uaProqJlNCr1|~U(0UuQ!9^WE5tR*tog}yGb~b20}LU^#Xg95&@{JdBU@3MHxhMfR}Oit(8OwvA=KT=SP5IkfAATWOllNZC;<fgbELsYnx~HN2a@4YM3W;|>=!~lt-X_5LHI=`Qr3{5gaTp(={B2BYSVq-MOV!W_@Q8f-Bdb68|KSnGmKxv;6uK13$vRL2{yLjJ$abMP`l~|_}7&k<c4)%tE}nw{!H2ZD{=(dXGq&dUsW+1gQo8I!_6$;f>ikt1wcME^l302PGP+&C$!wj9VcB%fa3!9U~HZp0P889la`YKv1K?R{rXiBj8Z%W-#|iLHZtU}A5hYcMQ7ybaF^Bq*~Ah~ENQ+Ioh%A<&5@H`P3Y%*b!&or5x*ZmX6j7$YZQfux<mA=m9OSC3&aACpFcT+MLM`Wn_oOWTP?fUjLLBS02NdxWnvK>&5HI+NwmCm*lCG|{8}C;4i1plV6z_dG;qJU?b9c=h;VErc9VtfFWsjv$m`uXPE4wIZ#^sa;qpOrM-Hp3`!%63rN$rA{_G=iNp}}i-Iy1YzB|a-Cx15kB>Y$^`DykM13y^}ubFoEq<w}yar|ATnLN>F+z`2rmOVr8xK#i(s|;JcE}P*DK%U(N8`cfw%mN6Y*WLqAS~RY<*Js^jWe(<Ry{P`VT!i+lOnV;W0&1JevJW=o&@nc!gITjB`RoO>m<~c9A1dzSQ@F|vBA?$dYWRl{Nz3zpb_DQ{9YODPn`uJ;PbO515z=#-J3Suf^K+#MZ4txSa+aHuYt@F{uge57=(1jqM1!u8AQGtpDR|M}66L{3g<}|U>#e#e-n{a3Ve|6?)Phh2jTvU}dI_5YQG_dRSdaV5O*DPKV79yfXz0yHY$C*71hodn!HMq!{X_l875V|NtOy!z9Mv}{Itj#K4hkb2ZsVb-%zp(_^#i{tFk~pV*$rP<3=w5;YCJs@&!B_wKL;xG!sPKLPN9Drd(3aR2f=u7(KbTPev@<&LN%97JV*Z6doU3jK;E0eVknBHt6&@9`fPE=A|&fgQQ|*W55NbGkL--`I7NsQrEoU-k<G;A`a@e5s9X{%17(+>RP>c!LlDBS53j+eSz9qPF&i@hL(qqdPtEV?#DR~a^InSM^KdTEr$Ms$mRwR1IQ+Si9<NBTQLY(r`VVDCBizO&UA9kFUp0x%x-4y2vRD$ZWuzKCq*u`#e%;jH$R5i=z{D(qKytWrIaf{)K(k`eq={Y%N_h<NsRoHZ`Qlk}=gli`ZZ<~D7WxC55JenUuogWZQ0Udga_yvCS!8t6nD}YSsf1|J()+_)B!X4+CZR0|JqcxLui(P6Wc#m&0kNB)5D3j7@Pg=XBlBOdupC%Ty7!13pk%O}hP8D=fBdBQ6T4t$BCKw<mN8pzZGPbBESyc3_#HPUNL;wYN+eWI+~x;wM7UN;l$h;n9o9L)5ox{&98R`c^dp<6VHfrpcEn=G)jC1QE4|NI6|Rif+!WQ?(Y(KJSRv|4{qhGdyx{!Of@5aZ;Oikp4d|DWxv8Aa6%Gq&Kj~DL@I3@w9Z=e46hm;^p24CmvMKCTPHK#OyRIat2njGMhO>UoQ&^2tJ<RTs_>SwKeTDtgcvs|Zc;%aq<M67?r?5hUPWwVfQGcYDhb3}XyE#X+ch2>8iSt>BD9+YP6IiCP=OQig(}^0C1i~7~(-L2MJ_{`P{(1#hJW_<nRUwPg9bI?Dg7Tk{!>CKUAe;~^!vAKhOLoGB69iO_#wOEmRTIku+C7Q+W$mJ`%%dF)Bs`$S+Q6j0czl!Y3`SkO4M;c|v<IS&>d6VP|N50zO7w|ePhfMKkytxW#pc9u!Ua)T01)D<z-Wv@aKBP_zjo6Nz4FnE?&v!uT_EeBE2R>gFFVqGA%9m}#cV%B&R}3H0V;5<8hd(^$PWuKS<C>0c*s-dOjZ+%{UTLbG3)KBy`a<wd34|{CsOrPF>!&`wsM9yGI|AhvN!clJa=Tjo;uN<M1X>r?v#M8x&q?Egosee1vmGlS%`Cb(cqx<a3@wrJDimQgtsZ+yzjn43ok0Phd($DN@|;lRyJQB{>7iW<~3`@=OZ}7fGQN_^YcPvu|)WHM=6z~!}SoA)|$M2X?QP8PX#vzPF^<={ICjv3-xF8V2Q`FcLsT(C8M~RA?*P%{e8I$CI0$E5I(`|dv)p@*TLryY~<2gQxry8j!e1f{%MfVpFZGEB6y*5`Kn}H6r<NcjuQocE!sY~zhEk%#!3o!WaQiK&b`@>Hmeb<eHqn-!S@k9kv^$-R<T8<cU81YC3M4%Mvdk|*TzaL2R|TDlJzUB^=qRx9T0*hj%v2Nm#>>fKB3i(tLFG8viNl!g6hY<WkHZB)6Y7TJeJe#ggXrq+D*c>D_2G_h(E+-D8{KPrAa}-j=ii=BG(x-_I8YhgNwDIt4H(8pd1Qy-@)E_jwg7~PN`m^hHdK&k4YH3qrt<?l4n^X<aL_ZgAusgy?<?88@1~Yu<9GHEUt)8#XMVEu`{3ON@q8{L|g0U&w!u@FzM5fsBRRg&Y{U@MiC>4Ak!-fSVSSgn*cn$%iiQm>&&6ANRSFo0RrVuhr((juXXD1GAf-l^Y}4m#$Vml&!%h!(KQ83<!TbqXy#>-h@{8Zf1m~SB3Z_<mqX}W;nh4r5-j8?KxF0$7o5lfm~Z_@Hr13HEIJ2H*VJs)&l4Jm{JtbpAJW=HgBGcg6qgOKT&w;G?_P|G6?y?DnG{Fwy?13Q14Gl4=RG4+8K*<8b|L$MFv0d8*@mkPCdFH-R&4z2jlc~EmN^)-0R~Ehaqpa^DdvCjS2BTRo6wow#2kjK@{JYfiTB}dO1@wp)^8SjsSImlQ=95CAlB)d^zGh*)b;5zbeRf-Vu4yI2rXOpQ?KYgW3{CIf*3JQukZqJzcKH1OK$NmY3s=r%#g;Xk9ib{wG}tEglCa0_6D-^9=w)$y<h<kbPID_|6`{Tn7waQRpEm}V{=z;%<)Z9@@&>oxE5-9sU1_@L*GY+5=Zf9!Na?6->>%qNPyxTT18wbfs8H`?vi_dA{{eo(O#3vpo3$L5w~?S+Y5?1eEzw{gGl*#Z{Y!Hf&u#IcssK}3q1h0MhHwLxFdR*E+zr|7)J|`uSNM+rLFIErlCnAc8hc>9P%)!1dI;pF9$SrFbKMdOvp}*KAqK1>8by5$dh(w4e&%0jcG)q<|dBpIAqQ=GG)PJTZ%|F4jN&dq@K1M4sjAREy@oNnOv(ZQHeFI$4`{Lq|*as&@Vxfy{UXiNqy}A=7OvP8p?3V=->d;IV>EtRwtzSdoad6Zg}J~9AsJ`j&}vOtnJ`<+9Or+ZcwRB;L#PlojA?){a9>1<v;u@w2Hz=5;x!9A_}5kUQA9DcN_(dG+Iu>Xw{g%_z(GM@R6i<`AA5gNM|Exhm*;Uj)`)9ipEVI@f5*XSitEp3o;O9>3vBSXZXPH<v<;H`w2?^eZx`}n$(S#EdLI~V{FfiCV>;4{0(~$uwKXBn2xz?y)y_03Y|*L!h&^YesGMjwfhBOMMLh9H^_sxpB8V9SHE_ZB1?>OCaYlIc7@KONP*W_=NLMR@+TJ>w~o$xnOK@0ObPKU_=VP-AmhZ8-mFes%$T8#3Kd&;o&sbmv0RL_BcHZX%TR_jUgo`r$1t!w-L4V&rBJqDLgpPR-X4#ifhfs2dT9OjStN@Sdo!cROTcSboO`Ehi(`XwLcLQu8*o;Kx#`#4r%gGWn=R09XL)8i17F4S%&PffJVmQe4$NY;E8>c&b)_Z2CahF4<1Z7+xFip;sKU|B{U<49NgW*Yfeyi?2#Er?oEszEgR%H#{ssQ{M$fF(9F$)qx)my}$FCThK8;=$Bt&#fIKB+`vI4~ybdZ1GxUt!!VLKbw2W6WrNs3$a!#*>Ph4T54>qe$)W;ji?B#DY~wq@m3Do3=BxlM>lK^_xr1G%Y#eI#1uRxj2RagKHMtjN9-NP-F9hxFOWyAn@tBQF#Cp>?!2n4(wUa?5YctajNS%0Dp418=ZzDhSDWe;c`#`TTs{2#~Y~StzyNgkBEw*qJ;v8gTCd0ABO_y9hSpRD;+xYzvNrdZym{A6wqRq4Eid9i=fz!$D#F5!ld4dfJB8z;=*u&__#|{Hq+sRze0XK^nU_2W_IXXeOQo6cL?Opbg*)!b+7qW)@kzLp%b9Z$e-&cyuxm$O64bFi7ykF0Di*fW!H1zqizeZ?S|c87^`)SC1@&vr)bgoOVM`b{lXxFt)5_7lR-yYiO_Ioe9dZ0lRQv@1JXs4@-p)xX|4E+UyLgHlCiB>kBN)m0fWEY7JXnvv3ZB!f<Wj9oVv7CRVWlyoV&wMM<ZB+a+Fln;kuWP9jDlROrT0!I?kHu2W1*z1||P3t{|Rxs^mX6@Rx<N(*4$+Rr(;nU?Q(qtf~-V@$UUe(NuX4{@+(kIbLzY1mVwTxhymZqGf^#m>^zq<de`^)1`6+31sf8J{<AOBBHS?EypK3W$BrhPBvz=PVdW9scg^fp^Z(lEc6pBdg}@J5MaM%Zn`u0K1Ik+nd&R<lX2s{s%Rf*N$uuvj~XEV${GE)r5n<xF4+2NtPLCoE9q0UbUVgOHHTgF!nAxe=4L#pfTPZ4hu9fJl%Qe_RtPIhDmJaPX}q-5vb#T^7Ww2U9ah<n3@all%32UV3u*{JFg+AkBPvEx!LKMX*b8*SrSs@>b8T>o_*Tl6q%lr2}ohU$jR}20t0>C!8Z-kt|zKNpzMI^lQ|jC{={O<>`|hQy~Q!C5Wa)m+7yK&5jIsQcNB;hn;9Gf<&zE<rTW~&6$<g_H6Zf?DvOC{y9?y@@h09eEF#%)Ch>^Z2$TH%Cw>mnmksF6Gj>I$Ak5&_GC+>$LPdycGP<Ixx9dnt*OlP$o~;YH77A~Trd}T*-lq!>^FHh?A1bjv3QDjddt@p}?s%K*mCDMp$MR5wd*3MEXP=PKpY5s=%L8ZsuyZ+e#C1K)ooM;gMZCNxi6cKpj|Z*FU{=|CYx)9WboN=1YDBuAsZ}n!=5)Mnqz#lKZE+JwU8U9&sF5bz2GrO<w*Uzp$>3J2k;+*$Zx9|#R5cRKHGM5&isqwvx0DOYwHg}RDvcr)*DyL>T{NPJuS>v?&uUnv_F*P}8fXa=hT`zE)Rc^JUz%q#;MJtw<p7}pEPhX82dhnn-A0YnZqkwieaP%XVJ#=61iPzYHr7e)vW<2-;@w5`Z*8nRoSs%4l|Wk|mzO~CBBY`UIM?`E5VT>}<4IEjBkvC=Dl-P!h3y&HHY1mGxe~?zns9h;{IhAc438`N6id0=a%w1$k}m<hmQ{<5YuvM}0aCL}EJUe{VMnFB$od7`t(N$qLesE9I{B<nhwSyKwqlGReJ5>|>;-I-AB9ekHnL!+$QvW(_qRrYi?sZv?1RD@MLci@{x_OtGFHuBTU~-$k!?9(9whcSGSPJ3>&l!(cS{xF^91qL1N`S{LxRvWxdgf!dqg?&WBZ!*|M72)AQJL3+DQgx*$1U#J{bV<92^yPS8i)OJ%t^ZRmZBfuO}yp4p63s0aw8#@mOCX4S1AIt2l{n(c7J+WfN)T&sI8;37*AG&3eOVLu*OiN*R)A`t8;hLY3enSM}Rf((?Yx87`5@JCQa0iA%ro#jf+}p7Z)K7VeD6`ryFet)!!o-=#wHKQ?vWE}5Y8O^@m8r`1~sSu8YKy>RO&a$qnlblXgWqc+*6z{3tOm{`tcIS{Njj0Yd0s6xG*++^RXg^{B(sX={@o^W^tO-uIDVlB_trt@!LNPU~PW^T(VVJsUqPJ(2Q)+QH9{J054G?aAevwAIbGBibtIivII=)AR&wQM!<K>pDL;#kqQ5D2W@C*Z?&6W<8PA-!!p-#4+Et#Aq&1fYzjc}?b^L{YR<pzms@x^z_<CW!%L45qH}rsj6?<Q^{)T%+K#K7nLs(BvY`d@0ZiEQ1VKZU+ox+(JJXk0M|4pUAcw7<KfDWlGJ8v2Ee7y!Dg71xe_i{v6`$B0o8F(I+&ChpXpNIgY@t-m>NfT<C)en7alfPQ8xH-_BQ(Jyp6iNEJ$*xo{%_+=P0RppJrEavqX)Pxas-Z0f1@>5fp#ZBvdDth$ON&LGKKdob&7DJI1$)u63elRlT}tms@9jS^ypQIVrMkp6rep#*J@P!i0%596m`t`aB;rYRvIE=UoYEv{5-#>LiCJd%woZNUzW$RpjtlW6yIgM~&4frw@l2R>IejAiRgr?jyH>jPMyt>jo5lb@jTX%Mf<Qsay`BBdHrL9LMMsgj?G_}?mmdrSCM%<%_pcyG!X=!o5`HZTjnC^0N?($Rk}of-+i5l|fLCks87v(U~^);$qZ4&k4gT+4dBizF#EV>l!oY1W}~h<nON`{pvTac);~3a&DRwEmx^57zZE^E_>`wUTPA{QO8GCweF`D=@B9Q5Uk0VF&0M7|vBHbE-+4a4d5NWQn7xG1s7(p}U>;E}5FG*f7KleVGp#==my`+{DieFUp--?J%+HmJ}Jc@PU8c;9VDRNq?0GHl?IPVbhropcRoc+JrI!+?5gQ%hZuCq4l(x=+Ug-RqYJ!>;5=jMGZz;^O&^BGvPfGtSVUJ;;?us9k~e_X^BIv*UhE`S!aIZS6QGmz=Q#}w6}8_JL)M?3U1LAe2Bf5^7e+n1$+zwgqLA(25WV+3=g(JjU*M%DV4P8ZRVieq5M(F42@fMS@!UrJO+#y=@&_E5~X`a75$SI^+qtI+7ZVlk}{lA(_p#_{{&%Ef}}-3dEh^sS9?xdPiU<NowH*d0zC>SbZ7<^C)@C#{MDOT+;@@(S9=MgAZIOGi?8bXXWdr1UQ+=B`A7ymri9-b`hql+&iO>tT`QX&f=*lE@;nUzzh3^-)8?@^*yJC9xvG>4br)>f6B!5&<sz9GnL{JV*X3oKSDs!y_fv$~M&kdC*`3{tGq60nT|K(?`!3<zgTYGf$5;pa1Ceo;lN$un@RgYFEH6y-hA(Ofj{OE8k##^}o@)51K;AfHWpZRn9M=2ulVd=~;y3#5QN)v=u+?XJN&?ly=3%=|dPMB)A2+ckO5Ks~m{OTYOJ0&+R$m-fF)T@MUvW$oNI}8MvR|bxpUO5`GwA?A@kaz^XNRG;P>>*rYpP_IUTv)9GPtM;A11t(2r1{lzJZ2_n3Y0AR>d6dFR9q8*41HV^N;1fVzQL<pDe@WkYpp=-W3SG#_bf6GR5HtyghKuR59K&^e_PQ;g8wlgX*}MXGIA$FoM`{tggwf<^AUMZoQXL=Efz(=sE4G>IfwU<GF{~D<N<#JoA%^>%rJ(S1}3}iTRsi-lD*~s~Gg_*DHaD>8m+83T~ASVK4j}cT3ut0<1?A)T2K28hA9Th|qeJGK_@uJy8HwKXYaeVUcPTBN=(ZWE-nYU-R;HAvo_EO9LBfP0=0wz4BAV!c6_IqN65BJSl(iu~-xj2v2Z%_+Ahy#G1#&{2mBgO!SXrN4+)k4_na)VLdz9b-DOM8p$axFhWvwVs^c^*3wgS((UUSm*2)3A~4s8Hf!JTPhxdm>qFmd@o(h0i;Bl|;Vv3ah$r~9PDfL~VQ?-MOmO={!x3<=ppFBQfS-mL-b5#9{c!YQn}9kcvRvV6#?cwDE>gi0)Iy0sdGuX%PjDZW!bfF$-z&)xlD`(k4|S8JM~T}6)K2AF6#g1DwH;|gGL8sdAABvR=e9!TuBj|n6Exa~38R9yV>*0prvZCOh@Jx)d*P1&%}9A6vr(Zf0fu*17_|*A=0R1W%=1}A;f;`3zx%VpQ@@Xc`6x$|583&eQm~{S&*+2ixM%vK<_Z=tShqQLhVB%buLNk<`ori-J<eLJVe6}L`Q!H>)|Je{hvimvefvWUc=>xaMB{)k2%kmvjj5GzKv$^1q#d@4FIM5HzzWTE3gFna7;#_Hs<=+k&vyzdo?+8MiCE8tL;*Fob~$5)$gCwSn9Tljx|v)27q+>O_^)R$Boi~KIWH;ziI^eoK21!+R0R)FqA?+D!m2!VE&FPOIJqM16#&@`CZAitYqXj}DeHB`PXk2>f9p3JR^hO)K{BIcYw4k%Hz-%cWFWiu3`nx{q)AsqnW7{tf@xuM33I1~Y2iT*;D%968K!qj7+y~x-yV6}wBxA(KjVwe#+;lHM7#{%eV;MFR_cu4Z%#}~Vy(R4=x!c??$0wPdx62t7;IGObTEQR68nUbjfa5zeyb(Ah<)7BT_~J@WptNs25vMDoR{X{Ld`|JBpJ79xXQ8P!Tcxkg006z2`qThJ}R3n%a6=S#=B9%v7ukib+UfcqDr(zhw2T1kd0Za1_xaMH4S46akjyRH#(_8YgC^vWmQ+e-HNB^l;_(~po`aidxV0RY9m^f|G_&a|7;ut`FU|0MJPq{fYgyKO3zQL2-1`DFyrQ8jv9lF9e3M~vl?X<1sIGYtH6Bo_^%+=RJHW43Y)3)N52QD7^@*oOz6m<uo|9Dw0gv=w)h88Bs90oywK#(%FQU#2y5DMpJ9<Ry1zJWEwtVl>UMk_f50<nvlA|DI@)fIlMcx|C33-UN->}xNg6j)18Nf>AnBT~q`Qk!mE|X}ZE2qCKmtmNJ@2m1Ll!42kzZi_oAa4%R&fh-n`T<qLTYy=U~=R5Am$0T8-bR~qx@4vK0{5H7HnRx_=r@+tYUc_nNg(a@RvzDsOBK>Ts$>P=fg?yEqf4(So!p?;QAcU5B^RifA?KIStR7ltDfy^;DfOm6Z>BVGfJyhwbu50C!|hG_0j3+C6mQ>A9YN!^Ml1G45*cG_-~o~4iNrN&?3xk58oWZ2?AiQ``QEJ=|5`3c1Xf_aZG<5E#yCO(I$;HvuIMWp4oiKKs5xG1T2^k|2r;`#K8Rwc%4^IaHS1nJAaeD&6n#8qPgo;yf<fJk(I~YbTh6I8EZukdJ}CbT`65Rm@6Wm7Ha1=b{67K5{9n=2yf_q*#dfUd;hU<#HHb1A9Y>l&Cn(d7_1+Y53lf;Amw~fbR$$mi1;EvW;j&s`p>AJ>cHy?oEO{j?;$VoSNY37>DM!9IlM*h%Xi3S=oWhX-&ALwA!W%oFXd3|1@|1LH%BI}RqIT76>CzaNXd(+U$BgJ5IQLsf6?-%3duIuUo92ORywo=frl7Dkv2dr{>XRLc1+YfYN$LQ#mnGNmbmG{1$OhB)JwxcNBV{7X(B=$eSXZV@E-mV9LID^2ats&!*t<r2qj29=posFHeS$eguB6DC|{vYpfiWty&_pW*&>r9^0}!h+3Lr+D;tqnZ04>apK38%t7Zgw?<@@Gn2b?m00M+8FO+Jv`+pC(pYkboiSYa3Y>hBlRfxWf7dd4b=h*g4*(X<CL!tA`?J$__`>Zw8t_6=ES*x$_HjfDtxNAyD%dng_))D$+noREnHA^`{@BgXNOQ!X$bt=;cd-q627#D)`lY-h997vaLH@<-Kg+f$RFEjs+kBK*k|9fm@NZ3&rLwIMvZgb-FxsIZT{Z*k$Mkje~YeX>=IXClwJhAQ<GspJm6-8N0yfOC<joBHb!jJ0k7J7Ib87n6Pgt<JBARg3Ge}bI-Nd)?r#Op0cJKRdmg;RZGg$j=EON+jr%HDYqnqu{-;(Adm2+$b(N#CoQjJ1dh6Q2@D1EM7it=g+CX80CrddL=&S-*{@e+JG;9N`sHdw)7>Cg^e0n}KRf%%e_nX`nFNWDh`-wd;T>Q;Au`9H+uDDsw&)VvX~-#WH_<N)pMM{$WKxWpmu3oDDMzVKVyuvaZXu0lbad42=|JApUHy7}4?}Wxq~DQ9cX>Pu-(myChD2f73<IW(pK^AxfAYAYj0rbyaOssT4?sizg<oUt>Y+JzOiDMVeP3p(zusFA#3!1@AFWX|GoMTDqr%*%r4T#_YnkON_aCBd+v{7+0P^0;W*|OyiH2{pIe+u{kiR2Wra^#C7hJV!!E8@`fWf1Y@7_iL@Vf74H*r;G*;SS*`rU_1KreC&mYga;N~Er`+8EUrJMg{L)~!huGSrdDJ;zMVt{q59aCl0d7wiX5Ni1fq98j1I|lp1zaeN^hmtIvMh2!g|}R9bXUE2S_u!hW1`Y3a3i4)UyUFe#))*m_NoA<z%>35|8q))et4E?4=C)l>-0E{{VlvUXpsVvI9USGflU`0gyEpv-lhMMz7s7MHBe<6gl9YII}Tum%UzPBYExmvB`n9C04OfdcR^?chDhJAdpt$w_=WPO=yqQXW$`J^bY>n*;qsmH;KXhRLc!J0>V1m=Q$C)?-ZJi1N<EwTmR|eV%Ue|&KZ^+gpPm3z+39EH+nBZ!xCp#tD++EIZchrzL<^LB*WJm4lM3Aa&R13|1?LA)PsAhQ(y3h&@KsDDLs)+#=%^q$j&r#e*v=s63>fvifnc>GU_AJ=u}{Ce+8w_nJjz2<d;!5M;?z3Gcc}08^?p4?dNVCx_)a^Z`Onxf%$ggj1hQ3MT`*+&cXU0n1sJNf;hObQkyN5ANL*H{!F}gPpMUtH@8xBEY~5Vp+U5W+2&|s2|D&rR*!KR~JiXRB+kz<69C9c)UqBsi&7v`*ZD<;~YZfuu`0Rrr;dvqF8k~tv;DJ+!S;M04K^j_==MhH0^(2Z6=Pa_@(lS2$uE=(+JL73_!k2?S1jAID+K+$&Y@V%&>Ip1oS7?X7Cmc;;ctR)a<c(h;sC{^a3%l634*UNb*43{^fYVQ#$)E$Qoae*5tNSB{QRzu2RXZ$3n8o%Ue8gBKW_z!&c0`m*y)lgfp^2!{-1%ynacDcqT#e;K_e;nx_H|@r;?l}&y&tX;G1wb1QUO~UsUZtI1_4I7Y4%b6Q3mCx_KJX_Uzw#bvnQ4a&TD~2xDrT^U2i-==%_Rs<Hcz9n(w!7i}L1jmNGXovwZpOS1fOeSv{@AEbQYL=#g~BpWa{^_?YP_!xn97(qbn<G1J``D|_sR68GecwaRt@8NO_u&MQul;SM-(5`t}}%=GuFpAf)77=_Kl3<9)+#Vz&Msp;Dagcw=1E~Jt}FT=m`Lw;SSPgKWw0R}lvT3uJ!=NX~{4WrAhQ+^N*eLAq?ebOE#D0;m|v|>=Y!4J;~tuv|d|1OG>09@_>NT4GQ5Oy}ef5UUCrd0SJsxkK5;=}aEuPryIGXvtwzZ+8fY#b*^x07E^O11NoCB6sV#@kr5FPVYG%vV2SC;1jHeIBg?A-2N!Hf9u1vCd&0k*aQ#^Z^o?;1~KtB^AGUZ7m7*41~O12tbX_lf7cHz@t{L1&T-C#=!csnbmU+A{>$6z7!>RAh78bCRlGC>*@fY5z-%ox`SH@dk6H6vh<t#m}Xp)5+OVmUAQgU;GG41M@#j@^f1!ZmJdK5DiXZ{E!%<WEIt7~)D~<+>0w(?zh(`vl&Eacw#(71Sw<;n?EZ9;Qsear_>%md)@bz&&@~3&jJh-kZI+BHB7X}?Jogv&;<qRTjwrT4K&7x^0Y0u_YFm_=Z$}rFGI5q}IN`!5(ZPp19bT19=V!D?mso23&MxunZCH9{Ct~f<Rm^W{EB?%ok};y|hvS=@WL+G4+KEcm?+B0g<h-{ZWK%5|Q15pG-nrx2n24i-*_4H(mHB=)WXYhD7}BNO#clL>=wg?M(~}Jm#`{{8bUDD3t`3ai^YhR!UOV~9)mY=e{D7_mZtMfKR}!HP|3!AcVRa5SbaypsI^y#>6rME&6rU_Ax4C_{kIbBLr91>e-1SzO4Gu^}b|JG8pQ_xBsT_R=-GP4g&{!LF!Z;Bn;omKv23HoqvtHP_4BAMsASpaGb?VGhG56Z<rt{3s9blj0lK82gK;4CVM$ABc-_MS4NcyC9fu0d6+rsu73Wa@NovN~*>PfAtF00q6{aa;EQKXA3pJE?Jf{3Ypl!5l-d?e)01Oq)q*XL<B(=A@ceF(-44)1z*Hhwh7w&^^pp#QHEiF!n;Br*Donps|6<t;t+FN=^dI{k4ed|L8Q%k@5KRW`7J3$Lf$4G&uhhh$M@a#1)kSgjfC0DC+88xKxfO+<0IiYC!bC?x3N{!;O)!v%bFnUVBbm72wOqHB(A606&52~?vhf@umnMRK8i8x3+Ct3dv?`fgYNAnBJ_R-o~qpm-YzsDmG~B?wL8CV%%l4_kZJJIEza(_g!t@Cz{=wpss4uo-=Ye2Bvbm>Tgx25~V%b{-oq3qqceE`1-Oi@{JQ*&4ZXlK^`NlYL@h`JL_6q;HiCftS#%VVJeGDL=6jrb+uZpk=z;8I4;1TBeg>m+fJkyW=Sez7}b|j{ihiV;$o`#_7?&6DDSQX|IW@0a^TBz+ise%O>p^$ZSS5HR1CztjCE+a+>o)5HPD=+nkA=fFVo0!Ec8!0eluz7isD%p7_djeeNR_&_QZ`y{fIJs%6tNAu7?{*q)PSoew%fr+CtbB~YxYRoXX#Xnao*HSO(nIKn{I8LH?1_1dwsQkxGdKh+x*vWQ*&qr|kOi@v;MLOe%l3I6XWMaCbYLwK#PAX3fp975qqpkTy`qWZyhMAlaMTT#FVRzg$kNOD+3qualiSV32fVN3|0&upt-PSetkp^MkWLblc`Zx^d+hU#;c3>=;4wzMzE=9ENyPcVwK^LQPm4p^_>yq*0lmj#QFALfs<?q`bFtL{cH{X0u_k)>{JzDnOtq4X#*68&DG#}YQMG2R6g=5b=&$S_l|DG9;odHfNS#F1;(jBI#TCSwku{4!i<L1MijCzIleQz7wS-C8=V7SQ-OXsr6kwV0Hn+9{{{-?j}IQX9rD`)DUr0U*ND{O?FGJzbzxF#TGRhJyX3cN}+rJ?9LG16&Rw;r=uXT)2uQk%Y-ANVkR3)hoKN=d#X^B6B5>nDa83Sc*9CNXA|b0Y=VC*$yeIS%%rb4qXW}#vUWU+TzASIkHZGiu<NWaT;V*RLSKG4dr)W6KP|URA$7)qvr{$A&WnDSlu#FeKRb1)?ilDR9q!BewAWDNL^vjwI%P{Py_p^&tfP%yRSwsu%WzF34dJCk3P})ZPWwo&fKl-=}!`YW4j(t=ir@bX5ee*bIb|4I%n2iw>1k0G5!~S9mX32@ER|73y?8mRMfe>C32Y371^D*61>T<ds%PH*nO41lK?gV#^~H1wZOlNdHMU3n6YS{wEFK@gx;(t%D5V3Z>%>}HU-*|CJb^U+CUz%4%blQqK*|I;XKn1hndVjeF3kG_Llf`7&^I+rIVuq$UGX^`>yR;_Va~HHOw_<X(HWhxk3@DMoKn<7V<5SCWmV<fL>Z-q?U|rZOdgkN&v2LB?B<dPMF0ccB1;ET^=1|lpuw(#da5B1_bIRXIpYOLMpOt@0=pMLc+B!zS=heif10I7-@ALZJ9iLdE9>1PBXqr(MbK5RRvZ?39WY6vK))(pNNiM5N1AEbLH+KlD>c#1&yiGrZ><<HS`RN#T$oZ*~8hE7U5etYFl6JXK&SZd`bc_9WVZK-naAV?9t_nEjrswH_D${+w4FU3x{W$G7X$x<6VDe<!Yj3abX3CX(5Q5z&Nt5EB);kIc1~Cc+Jh)1|{ENEtVqA_uDB*ve;4$I7%V^Od#bYc{x>h&^)(KtrLjpI&vD51(|Jv+QBUdrbDDAJ#!Bnia8r1TCtD9xE-$*yHdOA>%F`iUcd*?b-aW!ElNF%5VNNbg^5f+Js{T6kKm|;beqg`wuQ*{R7v~<Bl?z9fp~u8amtzm<0O6*p+KNYY^%En_ghk?VR+~`T(i|HHvvzWtK#AJexj^WDGgmHKU4;aFQfQVPy)$GvCs4n=BFv$mS>R`DxQmx=$tKQI?ilf1@l%pcy|UDoi|DJshKyfFVJFWn8?s5q<>0#wKROF(R0g~W2y(oT>z}zuVTOhqVcUsAmFpdZOupIT>5Iu&Nd$k<m^H{&LnA-MNA@E@jAp!&<CQ|;c^{|#R_FQcfRv--VQy`#h^)&c2)fT1kpj&HG-X>H$uC=9;jUhOZ7pRX`GP!n|eXTVN%&V1tSdJK(Q;j^Ge!2QG-4Upbku=YYnD{4S>=LtR~I9lC{GrDk>*|B7YfMT4634D53+Y1S*?DfMqBO!!kWAKunyL>iM{@wU$u6e<O<Rn5$_VT~yX928wJ^p97x6U~}=b1=Cc#fL88SJ`c(#oO~))Uj7NFPcX@TvrW-!d@a)O9VL97j`-`B9Vu}N5Rz3fZ)IBrpT?q?2wVHPsw87%<!3fH<O|$`6@5I9)H)&AuuJ`nV5o*=bXIm+jC4Npe1EPlv%kj{$0YfQG~!aDvVd+i$)EqQS{A{h9}yqTGKhC@3R*U+)Mw1a1=d(n!krxI>C&8(a1acfr>9_*g=r>>j`s-!j$;~zPGDI$P7CMpQ~<QBllgL4w(WXa?=iFPscaa9_>=z+w7!k5@m8f7WDpm2Rl8<kcox>az+25hJ^`G^N)Nk|2otKGb5Dog8bIecw+%m6l9>p>X>dDbq^MVmxuoub)-z8dUn5{&!rOU$b=3z|)Z5(4FEBFhEU`(3r9{1k7born_A=s?CV~71q-P`tUKqmZ3-psc98v!#@04Kl$wcF`#!wgcJ1g@?mqoh}(90EPN?8|!NUn#`Rwl3z0Qk7C;gF~sRoZdYH<5ID$x#-2UFzGh-Ri{&5sBfU6IXq;D&2@&pCe{d7Re@EgHIV&v$U3g!b}ienj33w4I+bw(7+d7y+OiUruI0IryNWNQ~*Z^n}X-Y_md-KqyWBHl$vSKXrufo;-FgXSn@%e#0%piT&&JrJeNLAGWT^v5$Lw<@?jMI$UCp(qz}}BZ59rSzQb(k>*L&e;JB(}f+dI#f)Q?&`&jD-Dx?zJ-@7_~KBJ4BBsa`Bm>$9{cvSpO_tjVMpOdgM%9%U}U-lrOVBqpy1jq=bYM$CkR4alrdQ%+J1$HKy_tIBaGtx`~Ut`~rZqC-r<FTdWa3i>mP1ATv(ys5Oa3bVuo5!$(RAiA~Tf7+&`UApZd#X8$fiY6kR=$f9jRWKe>3JbyAw<>7jQ9O^ppyLuDk4G_`zu#IWDBSg8*g?zZYJmneZ@@y_9(7lz}zy7kw03FJ^CCHg$n4LEg1J<v?^j7reK$4@=a=c&lvBKQD7l8^3vDvYM44BldBX~yY`KU4U3b*C1C&N${iS{2zms^8!n7NSEmaShA0_k0%(yUi#0vOxvpJS1F+$nHS4TcTa+bsyc_w^GPVU1z++!%>U+I;>W_|ID$Q1fIn{79lFX;5or5YbIgYPO$0mB!*`SNRvLYg<crJ26)1+9v=$})9sePlavY~Du;I#;so&iabvnojA1imQIgMj$RUr{JQYCP5z&FGm^(f%b2Di!;5!!nBb7E8uFHZ?i}D_l`(=BOm3=JSF+2t%k%kF$vAqd05)1?&<8_~y&}FL_WWQda90AW44?73Ff7RwN`iWBtbqIr?K0ouECECzd-&002qtg4T;Lor{-HP7JIfqkrypof-zsqDwM|*TmAIv%$gwQ2JvJpcKJRgt_;z^h+ZKjd|KjdnqcPpedMaMVZEM?_tSTLk<8Q02eBj@+L1`fFH5RUOcfK;^Ld`an*1XF%3b|i-i7=@%#UURn_|Z`@WSJB^qgMYSI%Ul9maXVzdivoxq)7^4)hMZFyI#RO)1IjyXC-WR{a3Bps}rC3DH-&7qryhg67kmX?Qr7>yhd0iRY%;$exQu}?TUCoDpEV*3#lV_@3%oPnu88Bv67=hVqvbaf+Kl_n!5alNE1Lif%Mw1nAeXB2GOJy=w3e(SmP^a5j~$y#z4x9nnwZtE9Dzrjf1EsV{+ep$gI=PO8$YFo-04=-m+Taxc8S@Y8kz95gZ<;Q4s7O#GCKdpf7CpGSio4Bi!%$k;p?+%*U4&|5(-40ro-_+<yG{akwpK(7R9mWRb>2}d4;qZ7oyPUW7fWA`BSmsB&u+UudXCRX?ibzWJ1=;X8QN|Sm(?*0m^?S;~(mNKWawP_6BKhEyp!?W^*Sc~sUy#XsU&i))BYSxc_~0(=?nP57P($EH2As#}*@~dXOo7}SZI*ckpH{eLDB~`fJJ*jU_Wbjv5RnB8XSjBu0QKvR(^K2tN|l?{pB9re*oiHT()}>MfdqZ3;D<1hK0%!$vV5L$o!HjMjXLRryEW-@nU#u*OyCydU(dZ@OKjo2lFHqTNTBinRYV-9u@d5K`eT><^Ts-VP@DbRpSv;{k;fvcY~fa8`NswIK@B{Gg}*9bt~j<J5y;Y~CVZ=}D>68??BQ~N3Q)T;=uUk}R>G_hDWZwFI1LtK_}}noyAX*jxC|#BJ-MAAA}M&0sayzCVC42<XwYFoU(D4~Iu4;@{WNzFrK@=w^%H?J)|i+^aJr<VBp{=_xk4ZDQM0``MPZ-ymIH3Xam??;@Hh8{E}jnKw1L=gH@3kywy7*cL^cP&uDjS9e(jDAbDdnIprl@E`v~3?7c796ix1!0Q#LL^N7kPb2S(yKtKui2w4f>?3zvx+yy=|<-G|PRJX6ehqA*P->M?E`fzRaG6@R>?@Q=M#Os6bn7~m$p9f^WW!_>}^V3_f}PFQK2L(e<4>zV*$+r%V#&yBvb_!uJ&lyjMdW2Ya})sEpJ0d=&@MP8>6VEs>EjTONf-o*l)a4{z78ZAOc$v&r`(;ntp_X&4+ToYsD*455u5*T^R_HIvDI&hVl-|2lMt<hO!>})=|$iHDpXxG@rb|DuOdn#pAZ7K=bmE^N&-!OJ^R1Ca$OIU4rkp6C(1H>iu&vfmD>|VDoe`qK*Krjg`FWpUQ+^g39`<xwn_N;%Zh)K9L;$?1YrKZ#9l(CUP!-@6wE;BdoIJ1^@J_CoR4kWBa!G$#z>Q~VwZPv~q4FZk^F9$Wk<T9L>?XZl#L(i+_`I&^H@;mnw3<c}yRBt5=>pSL_uj0rih1&DSC=I?au;gy6P#~^Mtil&+>DonfT5xah;U>dHy7@(L_=X>9t0##4_WVYeld{i};^-C)bR)R}GbUut2_;lVj$PiX_^)HlLJYOIp}#L|(8elv52ww;hS{G0okH1-&%na8nmru|%QJa*nz)ax+LOD?m?Mv7S%XCennSBdhSMCpjVX{T>i4m)LJbq~=jclYaMUptB7?OsB8*B>!N2oG0+_UYk1{t|NP4-Yf?E;3D`?8VK<&p45^*+Q8^d;+{WH7*ZZJ*2J#`Rc-SVLc<Ee!8p+z1d%3Xmwy3p6SQsmH*&p9<LOGZto@2_PbaJ$NDJ+9RhEt_IHTr?Ey+fv;?9y4Z5fqCC8X2^*<YfJzBt#Qh8x;)H!TNE}gRNv8{D!8fA8Iio<LTuGPbcHER`w8kQHa+9x6xfqf9xiJ|-eE2e@_PV4>mrAQ_KZy=a2&{nU}T&iY%92VPj3;IR0JtrtDX?oJZ&x)O<1-(IEQbb)R;a4m`}Wuczi?8$F`zbwg2fqOa}kVN;ZBVO$_`ZQ3QnSoD2#FyH-b$#>KwObSNdNki*wg3|zmk`PVb#!$;68T*-y6y&Hypc7n@`)T+*H`(}^l+M2&2(*HPR0W<yvWqyon2}|Ok_Br+&S@0SAN37Ll2j)JY{7YG-W`s-5w<b~mwgnbP_7do2+%0p0wxAqkjXo+N;u$_pSHt$6Z3cyiH`s}~<y<7x+h_wMM*xU*;3!?&`Fl@a-+@kd?=&O;2Ln3UUJj0TH=yir4TMuSaAwvLondFr8H0dEhfK;gyLo<)QpvxT;s*{WC33j;ip%VFiGLcnUqn|KX)J~SW12;90Y}$q<9~Jf4H)hCU84|};-)W4Xs8VA3Izh_5U{MGPrJ|u4(0c1wONl#^s<R5<uLCpY^*BQ2gQ<K>rM|Oymo=SX#Jak+_e>Vw}_637qjf})n=gstaQ=e_j&LP{3AZ&_a!4?+xY28AzC7DrzM3b*GUvBlG@PFg{G0J7_m%=BWEJd{?{5n1sbBnfJ6pw1y^2mjG~#JH_{zqs2{F9+Gsft3teiTOm?qS1hBVy(Jee1Tp|ykORgL#^tX37uSel`)uli4K|!RBdmlpf^OXj034VBa#PEcAJquS70QfYA+KM6a6~XDyT7VCoN;wv9U7j`L5cpXP=FWpcTRn}OSn~<>&fr2)jOUZl3^h&B@`s_;16!f`O61`}T@gTb{5M9JBHy@8E9<fj3hY{KM2rhysd%=^4xByjO6}xyRj}%o6^)JH8L)BU|BJ%J#=-{$gS8v)j&hB#2GvS&2v3*KlIjQ6+T|}aYS${{7RYwokn(Y3{CTEzq}#O7r*f{%3uL2I_JgX$7D;SV{@2(U3~|iqF(25d5j1kzaWJj*)yC%Vp(%&GRIH^p9rAh2>C&MCMr%eVLk(8jG}v5YDjpfM4&TI)rsJVFE5)Z@3SW*uh|e3HmI_n&ZM`800>W0@K_%f_9c6`~wI+V29_}pK9~33*V{9&?9u91!eK|JViKZevE8TNWj@>(@`qxu|AeeK0&e=KVjzo>0seC45=VA={)F~P5H=yzL?ST$<9tOSQG<7!r3v`z-riocgGrn#g;-*yHXcEtxL~@8D;#z}yT~*Kw;hzL8rK$ox`q<M~&a^Z!mfAx6kQsm?vYuy<%XW|C(zw{s5);?`fQF53Y?T9S8cIsQuU%`A9%a;R6+i$GP$lpkaY>uYUdqhb&lV{g9dM%}hZM}IZ=mkA+`C7T-W(lA+MXs5=VGcut9PcnnOMuCau)0ZuFnfnQ+%OO7l@zTu=c^DJ++Dm^+f;Vk=w@s`wy^xhKVmUId(6<oi_B!l~eG4F5C0WT|FIYEgH-%!op_P92xm+IEdVj5H+aiV*rr4lI<Su6GWUHwxenU8x17U1~3yXm2=c+5EPs!?T64v^d89lWu;=&AcXKlAka|;@UmK-(?b83(JrxTbObLbpZI}p1?AW=lb7V|lXK0S<~bWYrxp*_ZU0^9;oGuij~O^o_0XbLu%Y+MgSlcp+9Jqs;I6?DEpcB<#76o~-JAO4cxq0h1Ub@JBnYvgXmrMN?1)R@AgwGT1U?D_4ekmn4n5z<omHp<6JD3%OU3_K$Tbi@R-PQ-_t%2qH}y(1y<C97v%wlr+#0hT0y$YWXh4oQ=4DUoFYeu;!-7I_0(ZQpP>#VmS5^L*$yuVa$h~C)0M(KFo=KG)I{x+xejQzRh*FasQf@w5=llZ1bg}ZveGnm1H1xQv3}cVu=(CA3XuLkuq#m~8{(nb5@B@i!r{cv}HYOXqvyNrGNW1wNe_%9qEDS(960d_4Vm8?#7i_-v@=pocbh(r<0}L{D^6S>ZZ|h6@qAjrS?`a1C<*mnWrxgTcO+SVIQRqA|Pn3&xVlvEjf2V$b=D1m{856wVGI&&zyT%Jg8l@R-(ne|jhHQaE28lD?5odR@ksBbS%@V{&KLBe1rT5LAOi_63(62*0%?<kiK-Ow#Cl+y?-!AD*_%6;$0Dq$=>K=#JJ6r!+umLrE3ZwhE2F7(XZ#au^T+mbrxs(M&#q;_gJ^(`DQA)A>;?}HMv6-lgFZcCv`E-5qg1Iz-R_Js-My=??Ig-UFmhE!>hkqBmprK;t+Z6&xpg1B3zc4HH*Pqx9Ik}-InT)J>S;n^o@e&5KV9wI|)5KTiIOcE(&Bd~livt_7RA-pksMt**Ba%^rW>BAC3nVV_4lKl)ir)SVGlOVk=HQ?B)e9Ttvuln-A2~&yivM$Ao<ywrp#KBJami&CWy~i<wcAyV)1PVtg-MsTfz(|L%>js?n*(n03{9XIC%SkZ7?Ad>C9NNdzSgg<1K1$uByM4;hOWnyHhXg6l|gf)3Oj7G=l!XJ2NeH-><hcs)(p3xveyH`6!V9n{E{Ql&6j5ACVwyqg1lewALXTIzX0>ix6QTJ(ETN|pF~uEzZdznkIP}vICIuZ+~e}+1_4ixo}sHi`(#(Sa;tK?tha}k_?U}HRT53=eExZE>=sItqB@NwehTolDU*0&<NsvT9!k1cOM#Wk!@-~<bP0U@kgi9s4G&IW<$~et6p>;!W>X*D9_>p3^^(BI-zy=xPJ~*93X{5%Q!&|73DxP^%!I9DZd$|tl)#N*K5YYe!cr!`FS?!NVuB8Q!qK3ksEY4HbuSZ@1}8x1P$|lSw7;lB#AUi|l#k<;_=MymfgkHIV$_M^mTHnum)NwoCU8EDmGv3w_ZJz)Q9+Jv9=ExIPgr6VQMVIQ7956@YDcndN=I+HXY^37Gg2exY>Y@3j>qKj5m@Gu6++A|3vb0r9TB?smk6q?IQ}eC3oiR4wd1_ZX>8bd0xHsu7xS&{I5TzV69^>LZk9zSXT0H7X%!bAa`f6mwPJI<smDh2WjRy2Mz%4$2<<9LnB{jYHtp~iFxeEnC|D~!3><*82+1C~N6%?cYR=j_kx3vFriqzz+0xCOO!abm<)v-g5(CL3{FRaIq<jdsX9Duc<fe4DgoVmr?PNlqR2hSirwe?1+$P8_kjSbD1vgNcKTS}3S|s1k-1xvrbEhWbaS4)Pi<g7yM~|2k{B^9;^8X&YpQdi`KbddXz{Q$)`A~BAX*AGMvzFKo+fqLda@ZjST*E(9Tl`aQ^0XLyWNHT<VY)DBk=Nud%j_N%Pd!ypsQT0TLfB-+$4gU7I8Xkt$2Tcg@Gx{WC9%pGD~~8}hw0m$v};SnIpKxkA*dNvkU5Jq>(=n>J!9^0&gz(pxpJmp)>4p{xR-9kgw6DaqT4mC4tiDj)rcv522pCe!VMvKKOzE6LiX?|^$;@C3=5RLRXfdCBMKW?uH<aivndgNi(vQ+`r?FhC{$9SH#?rJQexa_i)$_h?YS)4+I$ON>U60}jFfGqLot;HT`UfJ%LN-=itC<~Y0A`nzn<YMXPg4@HG&oR3R8goZ$=Ez_onjuD%^TpBGbkwz4MR>GhsKYt0z2LHLQJ1EPONev4s)U2INgJ!Fqf%lp|L?Nq=|P>Etcv*fOV6?%zQh#mH82vd3go#CpI*K{Ywx>O(u5+n_N7l>;l|`X6w{p|=%Jw@?@x)}<_tue?(jzghBYOS8sG*;NplDV+c4f_R4CKM_2|+MqI;?>b|e90NrZoI77tCiJe#<`VbvWg+A?T(0KdFVHw@ltc@ja+USz(?wW|&rWkwkW}{CEW|Q;XM>?m$CU8$?RVd7{h1b5{SEu#|4$)@!kjlw2RUs7-Rz4Eg#ac6avq44bEON@yEDBX{tM?T^FCmT2cE06mUtYZ-s*)py0+HaFs*V@v>%aVRac-xO;`K8GNH)ai*WnNZI#1n6BpkMJ)ov`7Bhm=s(s&Zt<jCZHyV4adaBtLULHY@t0T6;rp4QT-ZaO=U;y*T54NOEL)L)=K}99|QJf>}G&&_DH*1_WN`==guL*9-%h;J;j^6B#hC=Q5v^S<msgdCakFNl1M@@%$_){(!T79Qi%#Oa>uKt5cSaW7h1-t__MWV4Tv$E{{P=N(%8deK}F5`+mP8}$eWl_ge)f?!C*73gT<U=$2>r|2C5&D<`o)t#BJL~f%{5|m?6n~;8eSHAFvNlYVE`rb#RS&}m&xkF*S0$k(R_sVjY91dC@%`uTi2Fs1m?rop6jBuRa-o$g)1b@lngN8^*xt~<c6MH|F{4|cS6Sw-55aVRHig>al%jDJt|-7D2b)T=g-XAVvw^ei=3Ohe2OD6fW`|3RxsVYyP5hSykL#MWy2R(^KtTu9U3^mX4(EmhNL}I$bYJ;j&qA#rdblmBS-PrsFD&<l)<j1AI-P(|e~iVG=X`Ry(#IaGT&~_y)Z6rcOGS_}x8~rGz3^OF@%OI`!o4<P$`exP7!s<OmStD_^I=S4%3)e#t;kFScRlk2x1wfk?j%|otZIkA2Md#%vEY!Hh0auUFf;RVE*fZ=Wh{xMeQz@O6lOh#{k6jcx~I+h#r`=q{~dHpj1C{@u|gSQajlfML`bLZ-grTov0d25mhGwyx}<3%Al_jyy26J-y=1Mad*dOJ<EW&t(Vq$)ydWmk6HtM74uZ0l)^pLfn6h=6SmFb~X1%F%t^btZL0|P&xTUL@&g@TLvQ$0WyN!F>KUlSd)XAO0EKIB8xKr5?$dd^Q#$SxPQ^{1BkeHm)UPq`>c)Vd<k`abL)BR%aHrDux`#`5F|2SntAL8+G0vhz#wJU0IBF1uBz(ty&cyZf3e9^n{l4tmPth+bd<{ER|qzdsu3cVt5^D)k57;Bj`DC89P5{!DAYM92#wCxh;NO47ZE1_gC$5a8dAkC?e@=&Tof}IRL+a9fhZ`-t?<a}wTz6umgZpti$U0@f}uPI3c+;!+bxr~}BU;G3+FW40>2OWwDZLaZgV`R;$nuCZN0yYSj&Y5<HVPV?kYRS-bO|lz|8IUDmc%4@G2P02)37bbRFZKU}HK>WvAL5O8j7aJgwf$pHiu_V%VxJ*DlVThg6eP_P|I%{=h2z2pNx<?q#1QgZN|H%|%ii8Ge#ag;m>}d-=*zBrXPV6}uJoAMrc3KzsEm5a8=zAOZ|n_BSk0G;8df{!+{fh{$Fm5GDn>XXPGrmY6+W3K#Eg$~6F@nd24RP7xy-3;^5Lm2)U(3`e$!<3(6A|bAe6>vFF%orN>TMY0tUE5FSf2%smluZ>fTk0LXP+U?1BB!`zh?x4=GSL`yABC4ZfO>P?-o2DsRUPpA%t1z$}I_+wu!9$TnmdSoKAZ&&B5g1iJPzCb+Xa;K0^GEbXJ#@B6hP9G$Y#&DgsG04Q`PX3=b`p7@^j6QAoX1qc07wBDZ&$|>Q|L(dYtDYo^YY=M^)-eHsCE~O{W()DN1q~4GM6(OOTg5};ioFw0+w4?-X{r+URMnuteDOx;MMqs2Vm+rhsc46E+14hLwQyPp@+fF(l0bR?%n4lAovfZY#Q5B2Bn{u1Ho5+*61psS@?qI2#Emx=h`MLY`Fh%gCOQ$-Ev0#NP#eE>j#pAq0rG=v_qfp6aa4S2Z`dxZZ;q2zZm{K`H^Ta4z%+P+}=zL0QZd<%{?Lj8j=bMakbYiQbS@7n$EbZB8&f>zu6rYB0ay`Xx6B+cz&ajTIz!@umHM`SV%6lp4a?9Hu{W>jT=$y<a>LNDznYNlk<hllRu}+SJ%?cJsN=kr3+9_5RCbES~7~ycug@CWtdqbtEYIRpO(!Bn!$X;W2#f)Vrt4|1pexZ-ZS|?1=CQ`KNFm;@Wslz9xE@LrutgQ97!&#Z3Z3NhV_ZYy}mn5e899wC~dVp+tjN8SE!bu8hx1#++Qhb~jM7}-LsLVaig=J&uTUU_+CLUsJC(vCOKJfJhoQHiX#zuexC>UNCuveSRu|V=~sAeHZc3}Q90E6QR|1fV5Dr=ILL|QY|bMazu&rEArgI;nblp1LqD0Wgn4un%jDw|}7B4XCx$=&ukSy!oa@-nC<h!U6Sr0Q9UAb`?T6w62?HcVJjQP{!h?uh9#=`niGVMij}fT1e!xEn@9EI8%JDvPuO$e?gIa`H{-X0gCD?{8vLUOrhh=$WiB)mBEw%HX+SDT8$~DZ@GQP3btA&bP^Qu?b3)k&5Yjio1Qxd{QCrOs2ZW>;W9L*alRDxBWEj!X?`~7LA?Dz`yC9&9}e2t1iqo76?oQGBG7inHXB+X}+o#^&SR~h1h`bI<Z@zGkWPyo~8Lp+H&Dx>2E@$qvk*37CF4o=aRi52*a4%UDXTCt|g#y&>mkN=Ny@nc4-aQoNys+UqMOiaU!q|qsBAuID`ZFOx*_!t}RCP4-+!l(5P5VH%#9EHC42Hyg)tmi-Fd2C$WbQ2DG3n+|F1*aO&MazLx)}b%TU0)<!NZ62~+8Uuvhon8z|<?4+E+;xQ%LLG>NilBIWGxpB{Q<02?*s6la%lC}T$Cf5J%1PL3*8v5!Lq=$#FVvQ&Sp%O39jsM`JLY7TEJX6XS>(pk*;o1RwJ55R8jp8wVQvw^yC0krSPL*EEVl>9BJud}2@{fVkdU=XxWGOi9Oi#Mb9d4s03ryJ!n<EMy352}Vg_dM^0%PIL<t<#@Y&tLjZQiqlJOwe_o)Cixy+!`VX!aWf>oqo=tx!u)l{)UEk#@#P`%gs#lOTQVp92^r*g%_gR&^9$>GrNZ^5m)|y%v#rhC}v72WW`6o0JSIB}jONdaMVnFHNmS$=LB$fSo}vKFcTD?@U3O`TcnxB+}@-us=az>XlAK+J0YXAqfGdP4331=68&3pY!Q=sWmXi?W#Xfb*`Ty_jWrJzWxb)pKV7zI~>r{%WIFb5rm_zS&)Z~XLwxbHmIF$6v1=Ykh15Ff<=X{VYJI|k^|b}YC(blLnTKvVWu+snR6QpGy}T6>Es1|q438C^b)f-P1WWZ{@q~JzMDjwf^e>|yqnuf)@B{uw8tVFMxAtlshzHNpU_4gfTO6<*n4Xj7T4w}HYtXuLlao&aP?^3WN3<-Kk+5@Nl<i2RV#I@x=O?Mf-Qr!CTOZL%`_fIx9eoG^KE2Nti~ec4}i?0+}F??-qF+c{->E8%!kY^52a>Mqd&qhe(b^VqD_eAxwQByhTP=B=$T6R!LqaN+u60Z*t5cjS1Z(@9WPPlI4z^*0nI%3!VxK&Bj1^T5(EXS5c07tm+vv`aa5&nQ#)#u>yp~9L{lL~gatW@rfOpXWwLJiF*e%ha6OV5tZXEnRcj(~ImEY!JKrr`5$eRa>`B?BaXrcCkFL3ec_4s>DY9gMEJDS67?vYssjJaX+tY!ukb@MxV<_%&SY#r?Zcip#s)05~pi31qBlrdDVTJLEj%9)sJL7m*Oojl~+AQ?+D=w17i8^wRD7*GBp&O{mWELv=9Djv6RTZ<U@0_2i?R;-tZxopOJTTupN6SIVTT53v$LuD14H!qF;6^-I^U*LDQD9&pPuc-1AM*No_7=Iry2*B1In1HV?<tQreOy1WW9W$SbjR+cOs#7Z?B=shR1(O<;)DCRs<xT{!J+c5=G2EKDe56OWoQl8mwt%9w4cWZ^+K8)HN@LCLR`$E(QnP!3K~z6-))Blo_U<5Q$8RykGWU<g_w#qhwqK*d+vaIO7%la-q2dfenOEqjE_5t$!0g&%XBoIdkZb^g3a9LHJ`jpv5NunaL<orVRC|Z<r8>{>aq@@zS%(+yctCn^}Jsu7_?5K2MYp=#6oyA%{D}+d}`}M`$jY;1z!WDMiVQ`QvA4hbIT41;R$!t{dL|y%VdEUD@qC*h3PAam%nj?zD5cq(C~Z${$?+=7wLE5p?%uf)PuP1KO>kQV5vH!;W_T!m|(;qtK+FZZ8g6ThRtF$6-lxBZWaV~sb|MS%TR`b{0SHHFF^6lQTtLPcJMdFu3}RU8B#{kCRNwJb?R^nJakV8$}G9_P&O*z^rF4O?&1iypTjEvT-6!mYz~UjRR`;2XFo~3BBG3Pp3l;BX)M~?c-LNg3N?B&!<d}nA3&Nhiq#29wokRA!QJoLJ$dK>ZDvayBDyL=6JfY1<2-{;up+{BIs8}X1NbR}{q+EBPKQ98nwo;m553~bKmtu^rYN?;6nwmg@Pl>+TvjlGvBXc3I!Mb`P0Mq8yUa#Qgov+7-O|7<X3oweop^)q?Tc9;$qc#9B`z&G6M;2pQ2zKX5R<=Dm(-g%n0tlcqCKxiv_?pz#=2%|QS*6ha$E3tR-lL)>*mBJ)?Ol=&%lITTry&#7i5H&PP8d-RoR|d2elb`no?BQ5X?%;U``OTV=4?7Ft9=(9m!Uke?swe$-*o;2ZB@}iN%wpgAeQbD}BVJ4q4R!IK|Nn`ji|Ym{V!X(_E1y3_iDo>ut;m0*sL><=|^vitb94uUmZ*UDd7Eu>z5)_X;xuV;b_!L+#3j{-6)X{o}SpD2^@^2kM;N<`zs_mhAKBmS9FQ1hMMnAJY~=6HDS)|C$2WaDB4S7y}AHBR<QH9ssWg;|3Xs7ql!$Oed=Zl6<6b3a=LJ%3DLhMld@2314JnU}vG8&sp{sK{&%|jW%62{6lYfRH~VgmpORk)|&Q_L-=0(CkrIirlZM&>AuGlSWa_yD+y7JuL~n}#p-|E@Wxg@8M@q|Rq-fgXU&W4F_{-q>PtRuPVu~nW5tc`fG}up3AkHgw(FQEo0tntejlnF*Ai=q*kANWvFmeayD*=8fCfPag~2UXCsM-Vmw+nDmmE%-ksh8LU}GBYUEqhK0Lj!qL~sclW-T8-UK!hU<IM_uD(@~xJ#rB01mnR=wXmhARjo#jt&7VfaFml0ghMRtn?!1xORKXcz0R~;1S<IADr?`s3CNi!EA=dAXA?C#rAD)a1=k=hPL@&y)4_|>Pk`3YE1kbJyTG<A(eBITckK>?(Kv!OVmnVq`xwGuKVg<~%3c!jDz(yZo!NH+o|E%vvgP<Ul^}S;B`ZE41pJyTE?PK-OY9ofd|k7FT42b$%CFwR$5)(9x&ks0YqB-~#2*Ved4RMJEzlH>$f&;8W2BfaV3=xhqocao0G<2-O9Hcu%+n7;)ffzhu^|O?_Twp@16(4nsLJTX>(@{S<5WYoEQQXZa1czAm011;XVK_)8X)5~5B6VJ;|t4UA-tM+|BJ(_fm1)ms(-V#8})Y?k+r6<w;lSsm0Ur}R0&^40&_7kkm)0ufO8?nnj)3tYjYLVS>PUd10m4qrOh!SUS~2sX{EvOOzeF;PlBe0;K3~%7G%MVLW-AiqC*&c5DE-K;(~@W$j-cDO9b8qRBWETMFR^YARZL)OD8iLf$3)fv5lLWeE@7H@D-nwsJbI$$Nfy>vMt|H;5E<dptn%a_!R=VN;8tUDz2|aGJf$e3^uUMk@Pfx=4~abPj3uoJfkw{;8B0WBa#p#n0a56@30cc{ZN_BG32!_^n>H}R63OmFJ8#BuVzVY<gYJ`DSIbvpAJs_`EFe$buk6!jH?}q9eGD$cQ+QfySJe>k<WVg;!Z=H%lrysF$Pgp0&jrz<2B!|D65-HTr^+NMRW9tS@Lp;E<kYW%sk;N2-5^b=#JLs<W>g#A)DV=93n3@+iCiSTkBA1Ie~j!hBttBH$v$U+Zp$n=kn@%chff;0$*~dM*C4+0^JE4-EJ%41k6G7rPE2+`&0tp=9oA5{iBBaS}eg5uI16_?I2B+YumC+Te858GZRPpLQPO?lK1UX1@Uwc>Dq<Q+PS$MOoo0zQQm#%OZ4SN#q7%*>$uMHN2ej>DtDI;J-PMin;n=}(Nd@zza7{Guu(6}G=vY2XVJugG;tgq3?f(xN#PRc_o(AF)TOEp0q_bI7hN_79^G6|d#RYGWH4+lWh0lhfIdVoqa|RwxVwBj&=Fxg-sJnj+Nt{_kj{BEeNus9pCodVG=t8lx8}bg*NQJMUF<o;KG`p;6taHs02C}lG{dMrPpJ_q)Pz7xgTKyb7!Trq+D^+e>`NG7vhF9#i{2?{x4$4gDb_LQIP(0DGz39?f1DB^PuLtPVe2i=T@yvlC`M5fm$JE?w)Gr0d^M~LUYY!70#GRBn8p&;AP!S(^x~)=;ksoP^dEVNk{y$3o}W`5Ic?F(2z@^)y-zev450KD49SW3dXb;tjbtk2W+IiR&hrnA7~sj65HOdzPF`{JCUpfv%E=D~pYfW#eV`>gcj#{Nnq_)mQNQsqlYC<V3K{3eNt(ykVw$5g*wIZ*`8mKfRFxb~;=-2;iVclb(T@$qa~Cls;D8(}L$gh7t5?yESGsCh0UoT(O&9s5cM;hC?-YDMtEzQ9e^((lsIVSL{EPAZ`?SWwJz?KpF~E|%2e9~5avI<xP3$1a(|xJ0fzSQ#WAun9?F8$YbgjopPfP30sfJ8$(G_k}BfznDY@Nzdf{kUTDk}Bt2l+a9k+KukEs*MngRkY8!|D?&Wv_EgG8iK=nH@~B+}Nx<m!lo)G+<^({G6e|23MX8vdpKYkdu$Iko?emljk=`wW?+*({(8O++bu<)tO|f{0>>-X<0qM;_K}nj-C|hw}R3@pf%E~ck=-%S4T?NWj3ut`aW6kA2wn+^>vI6_-T363-)Tk0}n&5u@eg?bTWfdWWxTYaF=byfe^A+hMFP7afi_(-Xv&7pAVeUD&KFc@1Tws6`nFKjM11``wD^2iOJuHoPLfR_*Y&XY4a3f&9KwJPSFAlkbE5n?nZCsoCN66wJgK^T}a9+B<n5M`{=!ps;dUrxQ6txqT`!X%j<2KhgSu~_0l{!Q1kYs^?@cSa{ys$Y`4b=V483Y9q-dUp9G#Y7|MCS18cIV@$yH$EwGM;b_0zN8EJgO?*J}%iCEq5%jg3ngL+9;XI|V}0omlO$>NYYLjL?);7Z1JibcM3v0g+(p_bgk<sj8AI2#dSX}7L|by64+e3**_bq-`k8nY23F7sBtybyWBU`A7z#2ceFtEBH&AKmH!L;Th7W!@<LAdBxQ{BbNAj}2S^W!nf3L|&#C$+Y<gs~7QyeP+>SaH@SSldFxPbVHe?r#qBx^~81qs^#k|KwqiA$Wzqi2`IhaatE_-DjImQ|DVJ0V7NfLi8qw~{SSUF6J9gv(p!(Pg`y?48^qJ&%a8-#VonP+TP<h5CU~*rdyu;~5d0iwrho%;d2ZlFdxpcb>Y}k)6kl&7Wo09DAUSN8xvh}#E=S}x@X5<jZCXGIbJ)Wl*Ko|Xb!=0`io&>%RcI$@nwh|BSa*#XpQlq?v5z4{Z3T!73+$pzo*|}uTyMjbV_A2p0~2kjS58>s1ZnMgvxtn%QJn%_I1?+K&~56#01NSat%)1MExYfzsvhv`S?2QQ<JSY*m0}dRg=G$15K+Gad!QF^RBRpw8`1-v1?|R_sjw^so$x5;P~y+Ta)duCmx>Gn&>lC0pDdDv3DD3S8Qn(>aln~|hGZIodgIQ8<Y$_t(|0kKtC#+v91{n+5PQ7RR;2$n)JX;;{z$9r+00<b36cv3juVB;py4Adu<Bm}s^-LhQ7-EJtR;Cqzxer&Hh>~^&-b!(2`{MDi!QRb+(V&xH@Ze_=_xk+FvR1R_*Dz^*@Z(-U{=%!L6#Of_QIueF}A1Qr>(Zs0s$L=@!Xc9rp%VUxgNq`t?HI2uH^1wT(^m~!G+w+P;whw+nVYB6D9e!n_(lkRurRAldbshWJZ~KRtdu=3!bhNiA3n|s?lJaX)EU{kEx_oCn0i)P3_17QODv773$XfIH2lM7Zl5=Lf#>@$lKV)!wHH&ZS5ii9uv2Xft;wXGd<TquQ|4aU9=q&ADvSmYcQ2l-G+ipm0@JfqHVN0u*m2_$Ut*wkWI%bELd^NBO^G4&tl0)82SjxDQ!jkDrej1o`W@w+&)QSQ;1>}bc02rUXO|P0%eV%7#{m5`RL&uax>PRPkEddNijzbj;H?tMFsCX7RO)Mln8R>FI!e)Q|5P%6<ZY!Uk$SO*CS7gi^=q1hZM7QrI8etCm7B}I7^ATNW!<wi-jZbky?&KQ5bB`rkTdbc^V4@j-g%jL>)~l5p6T#dyjp6b2u_OeSD@@#J)&HctijhP@mVBJuHLhifI_>j7bKPV+$TJ7!V55$UrKd+IU9Tj<%6C2kY$XjB~T-;Rv!l^ay)Pjs}pRVHi0`W;R_r#kR&B>c&?lmX;s|l4E!kQHX6YLl>1QSVCi>)EqN5BO_$-*a9*&DKMUoDNRZ5jEp*iRK^%)<s;GKlPqE}k8j-JTTt}dJmje3<55(~Il|ub-$goPXWa_YD907{IU<=W{#M*y%I6rzO6+KxD000JiXPF~bSqm4jZcK6|3*H~PBMj}-xAYnCq5<4yHTSzB4-mmx}zq-r}+e5EZ(fP0$Sw=D?gVnE>lv~oGjuN&?O<THvdMnq~`6Hbt=3*5?@%ly0h}^?}GhW!qy&31)^3BnNk(tBckIncpRHOaW8CT^yrKCcsf@&^pc)lI0i_18gb%aWFAbsdP*8@EM1Z3ljaVXl{0g^;?NIc^U_8IQD(FWIAdkoFsz1c^4PoRD3jIVL6hUbQ32}KRTpS|3Q(lf!Ssi1-D5reHZT5=BfrZHhq5h1)iq+ifW>7*esQb(3QcYH<=^#xcATU5Wf|4N6K~7f8Q3r+0f~<s%MgKXyLfJZy8Ou8n6;@@an=4k(p+k7el>MkY_rHJk*gr}BeBdF-=mjigiLWVC)^dJW$Yx??>*4yTQlCuTn8=!1*)LR4#TYBLl!!E$(#jb@CMWa0WBu(N&<q{bmm4S+PrCCB>Y^$B`ZUzEE9HGuWYvBe%Z0%0*=D@fi#LKXOS+j7L8c3z-tb}Cwae6<6TVD2@uPP#K)$x#bY?aJUGO^xRpBl)vi6nD(1?%k&Z+R|6v9O52rIBu6N>C8$sRIJI;wT-=y9~SBmNbQX_`ifJHDWfqbg?13cHYLd=6;$1o?T7P};<JhDePJINpmd!k);w^_k=pQ?Si2*kF~32+Qtpd7iGX2NC`iH2>_GaAEhxWY(GnA_agpsPteKT?A5x)=OenqN?$FVp$*8~F8Vtn@fRPtyjEf%4ZXevA}gQ0g}SiLvgIv?saLs+(^zOYH9{2T~&cs&j#hMtu<sDeL-i1?$`tt6ma{MyyVSN=oKbQ38#$YPoQfpaeXg`6HyW=eY0z2?3F|wD#D%*JPOMM%I(x4N(s!FzVOGR(7s&w@!@&xRcrZBk43nJH(l!O@Nx6Yu_cyluA)ArB|_!VWazDWQ^?!yZ%EI%%ySDnC9@-(ECM&{WZ~KKDvZ<ed-VNLT!#vETk&lF**yw2Stmwz7Rt{_~t**i`f}rgpOJYqVa*krwgu*Q!G*hiz`iohtj2Q2Ktk0s4&w=IyC^5{~>??QA;9SaCKPhDz<3}n3G<zt<sViA|amv&%N6J@n|%>eCGQ(1u$sJ0MT;wop&N(Ka8zsER4UbCs>W{LLCjj)AdCOV{@K3-uU09Fff*td!lDmVsKGfN-+nXG%IOgV%wWO#bDM!Y<KM5d82hq>*SXCl9IHRHDh_4m}2>I`9*Uu+C{<&oN7_|0s|^fd=u88=0^cyCb;0=qD|=E4r9z)`>RrQ+Tm(ihiZx<+ZBSO=eC~W;12O3qojd4KymL!v4F5b5X@fclC<o~#6WM>Gj><z;0ADwu+uuHEu(~nhZhEIifduo+WnU}=w<sjD5oWvlQ^tr+7n9_&~^_O(0>=cG&Av5(49M3CB%dcx-?;g3~L3~X&ww3t8Zu6E0%gPuJBTY$}$urolJB9r)yCc4z>8UZsvYXIpK0;BcU%*_pl5O2fvZC<}eIpc0ju3ivW@O--ETe7P!b#N?d0t5a<p*#*h#M%FHKlDkShGeYFSpESv%fTU`DK4djC#@um2Hd}q0{GA>atYJmp@$@!8A1K0D)))iV7BW|2V@~Zh%z7#<mr?YcbKA|^tt}FaqjIwLcj=RY-_8Catu~@VL$groc&}**kWbSX9AxcPRUvdJCi*l;;ICIj%$3AkFqOKCUtEH(nJg)33vx6n(AT+xU2DPTOu1|_5KY&T1WSX0|fUIVB8)KDOEaJP4uu$Ck_gp!&hOy3@u^CrnpZLD9_ln~kQ7q2-7v>U{`(&0}ZXI_-gqk&icDjN6?~%Pd4QfZzx{)rowj>fE$Sx^AW(7a^x_-UVLb~?VVT#7dep$Qxh*{cAY$QB12{YGQjp-3#e0W-@I~+|^mI)it-uJFTzaEAdSKfXb2Hoh0I-Ir8(?Vetl9te7Y{w|`-d18RSIa>-VTg)~Hm)ve`U9+kRbKXK7Afwx>$(?BPK(^eP6h6>u8x_Q(%6N!<`PC|{kW4ebDmM2={lsa^HGYL%%3no?!C!`Ec#g9FZL>XLtoy>#rsh|@w-cdF}?RJbr|*mc*0u+w=X`q#7Qbicu(PFyh;+omnCX<wH1f##?R*bod)Qfg-J((vC#B#X`!<_sTAB7$ZSYfw7OZKN@bVtb4;t~Em+r8Vzt=miW+q%vbdWQql?I6!u?C7)Cv6_1sEN)TBTaqiB2k9*iw+pmb1e~n8Gd~e|A8}Q9wDfs;ECJX7#g1v2A-i^qXf4vcR4v$T!9A9(|kcCPV~u3X0bb$H!-iBem#Qx5NZG=qUe8IlgjbGzsO-!WR&w<%GFSW4jrFh}3%$dw#AYs;7r(C-2lTxnHtPI|t#t(h~S%@j9&|>mR(U&3_K5{d2B58QDJ%=+uY+!@TxKKcB2xRY24bY|E`AR}Yr+3Nau4IP!MLkrqcNqL6%FlPEnyh8Nl9Z?Gn3oq=85*q?q1vD|cm9urLEx>|r5p{LIYoOF2YcB50UbXD19&9UJTNCSB!%c>83#`inqe~e%Y1-D29lRiriH#pRx(MQaEl|abaR_+uvu(TrRfVNy30RMTc9*qDu(X5QQI<iER``-FxmBXB#)3gGhzFEBU@6oj>zJ=gDm9K?`+cePo+H7ZFN(Morj^DeE<7a)PZNLuWnb2c4J*PvD!myr_x2}(k`l+@EvGx=N+*2=h5%H-ysjV)Lv~bF&YN~N`)}#VBOx;?H(9(43)1;uO{_|5}Nr0vY5$g!mR(~b8v~EHG;&P9=_B1UpO-@q`{fzC0rz34EipUwSR?1pvfE`h!2<_wF!)ai|ka<l?md6$0gTaW9S_C~Ha{mEnY4}sW)%tbaI@tR>h6!)@_q#Yj4A68BVBPN%xbZaDrZINLM#nB*LAJmpCr%BmE9WYJVbIITN=|Xpjy*7dMVj(T>S!w9d_;JaVG$h<WJ5XK8u+h%Ku+-_*kc?44e}%LAp+gITf?r7&kvgcSe488TOH{AGX!sjx}5S!7sx`s)Zw)Y9oon6GTX+kM4SsyiRcw1Ont=OjI#&d{k4p%Z^flO$0RTK2l+VvQYw=R^W!9D_Z0?tnq6i3WLMN^@&E3ln7S3YlDOiyZ+==>N$iDz&O=lY>l_n;b|nYog*M;{r=`?%Y~}s(p4QtmC2R;LYLguKfZkw883&Gcnqcl_Nq`z;uS*4rq)42k+S8l@Dm~2&Vc1fRf3D8~>#$gV|Jc(%>{FUc@wV`>f~K0jRdHT0`Psx%IHOGDE$0&IU_0c|KO+{}AdA$_6nS8r5C$*jT>XVk(FmG3pj$kmDWz|lzLmgCw}8$SzJ3c6&!Xt^!viFzal0V7AhSZpw1QV<9c-Oz0TNf-UqXbM4V|@5yqt7N-xOq4N=v2irpbB{>_)rf#Aq=S4-GfQo9W6UXg)|FG6e|uMdWXr-GVc@R8(AuDMe8`YJDww?zTZUKMk|;_N?r)pv>zLUyH|Ju9l)|1ni7<PuT^)?QgRj9s24e&UTPmkywjdX3M$*A#rh<TV42jBpKJ<jZtit5u)o4D+q+Nx;!WY;ue7d>B5WBAook5qqbWuf{|o&`{DQG8n+-ECu|`vu}O>iG{vpu!_MHMf$2<ZIg{HOkhJdr3OVSKCWrqb9+4D*7@C-|is!S2mW3MVcvjOZ>JV1%9T+1Rp~&;n8{5%gr)cYzOV|v9g}PsDwyYRAs@Z0|yKD(Z!uB-^N2jFXkHfMN^9A%am4et9*y=PAh>k6+FUlexI(RrZ)Q_efbFS`C9c#zIM&u|F4GcVKaMvSplcb-0xpDh)aeR~21=f;=Zv9(Xkaofz_7S6p)G=14vc0O($=FnTrYwR?zPfA+KjrFy;lpe?%Um_5M{Qs5jLlwWBWL5x$a)k}V{h~)A!p~5ST9uEduSQeo&4l>IM@H6n8=pTh0OtIaRBz8Q_lD)qOe6mnv!G|8n9Lz#TrNdtf~3u)ckfRAv}-;cB!cct}32)Mx78YH&31GR18PM%lm{shwtS6@-XtttGyYR!uG!L>Zwe^1!y87GOX#<(qfytz^y<@x|^C#j{`G#NKROP3rLPD8!*>UShoK5aN7AKmeL`i#wN1dH4)5fIvypCA-r!}mz&L(3XiS6agyxTeyzxBusK?4-_zs>n-xOkTXK<ocuL@BY<4TShPX7qh{~4%n3?P}(bfZnGQOr!t(l$M+UM)|?Nj^2@7F|xTVu6zVY{OEbi7!!CNa4m>IG(KR6h+Zplxfz&|0T!6*$~UmAwj~nv7ly2&P?etA*cw=hgn&p!>t<1=RIllX@QPft7d)?FBseOZ=Kg^l(GZK6Hk5;g++lZ_!a!D~UxP@T%?UsjBw}(W>#8YD8){acnNIu1@vl$1Nr(&J6{V8RY7OxK!7d;`XKai>uCdFZ4ty;MRffshGOOQH^BJDXfiCdST!*Xe{S}nv2h``rn5i+98%V98ReSzx$NX9cd>h+$N=_`9nanJZVwYEO;GPW4dnU_-RZTT$>B#*}_mzundSN2d~Y-Me|wTtUbS+flY|vuC7;l4RL-P>=TVBN=SiocK`KK+^H45KQT4PEZI}&ie##%vdWP(HITJ(nX50HT2&1pCnDGkGHuYw!dPbW{<IC@Kum#v+0#&bRM)sl!&jJiylFR!bP5{msfy26=GJ>O$drvHrd&4`P}0J7QUz-=aKd_E7{^~rglD&^OX0s{lQ&^`!CGB~HozJPZQVib=B6enBdCPawjtKT%Ki+5aeZ#l+v?=U)BF-NBIt|)Y)vas9`WGPvjn(GQuD~1aD+#UXQ<YsO5vU*kDiO^;`zWfz(Qs+R0Chb&C?C35`cSdWB3z-L4(!*xoETwsnnXTh&LRpOMyN5(RlfPntyTCkR_iJT+J%6kxK3$m^2D8#co8ZMw-ENzz}soPAejG7)``@gG(u`o+iNGf#gQEyBO%M7yjSbCquz3eUf>C;Xw8`SWb<#x@ekWVdTttkExL~z*8Z?^9tA;mRfjq$M5FAPe&93il$X68EpWj*nM#oCi9)osD*&J&@te+z?siLMxnVyQ~aGt4Deyl9n1!%ALv&k_(m6wE?|RwAWQYcSO4O?35zdWgNkC+chrb~w;)*rDAx>u7rY3ul^GS0G9~kjUu(#!L<bTlhv8_mIF?tB`IEQPP1G&Az%mfU5Xmx2Q_qkc{T5I5Da5ZMaBkHO$RVHf_S{RENTp}hr#%HPI0o8%u4#h@xc_R#3pmJOx*;wre>r(cyz|4Nc^`JZb#i9PS*|P3FNhuZfnlS>Ss2d?8T8|TNK_EppIH-$acpI|FDEAxAULz7m1}kpV*WXlQM58rmbNLa`#%Qj8~W%@$-*tinnS~l%vt*{gYGwH_D1-xH9rmY?nkD%(*tk-DCnUL1}-<FN0JC>{f>oLIN8b<*(8ni4Q4g2iOJZIS<4K`=<aZV%dWfk9V+hI1#GZNId^1Q(}QdII}dx)VMJdMdtDzg0CI9II?OZBD1G9JLA!4xBi4JpXk=M~%&X9c;o?;k!zDww;ZL_)d7t0=dgGlW`-H!LD9*G0YQFujabp^a0A77pA8S2tx}krN1k}WPfF|#kz7`q?qJBfOVwWvA;cccI{fZ4xi!)x8n3_>Gy$NFwf*yHF66fO;=g{mLGTs$R<Or$6Da)AsBj|vCK}v9IC=28hkWn1cnnjlRpk}Q}9G%T2kdF`a-v4^}Hr&JF1K2FHOp`}^7)lrM6?l8bHb5)8ihAGl5m|aZp+f$r2ucnlRUAL@B=+?Zy^@n64&1z!zzIRWV2VoqvMjH6C`(|1#MYuC-7%r1lDgzwVIY0mHpKvqu^DxX@J$@3!Gr$-8Jtj^4rD3XK^U`d(o_4ZT4HGfbECC6|HqrZEnOHsZk3;IP9$b8U(*_a15n!kt(KZXam`IZfrcP3^*-=l94tBUEYM2@OBZXt!Y2QAiYuB7VLiqwbm{FanXhvZ{w>waVV%){_8E*B)v$k%l{Hfs1W7g0PioYF3>z^G#m^fQ4#76gfCf9;vC2T9K%LyAFc5S}6|X5@6hbNsLu|+?#O#`#b@#J!QJdqZ)xnn*uH){cEFeZWMb6Hb{YiZY>H}O+IkfFrj|N;3!iW#=Im{yW<oUW3QiC1jTG-llCT%0`1A-N(-iGtv62til@BaR7DOCkJW2o?+${n3)?QUB2@cwdaIj<mSvqERDh!FP?F@UH&yb2QAU0@SVEB|pt_rs;Lz`5{R)CW-K?$5aS`UJK#Pm3nyZ7t2sO=$Sovt_0fNzGwg>n{Xk=kqmZT`X`{%{I6imgVoLR3&pd+`zosNDhtYcC85`D0+*18dvnQD6)A2&tx<)z?RNbCdzVZF2~KONvL2-R|&>#W}<JCnAoa$_P}DrdmB1Fu_4G!hJeRnS<Q>s;w4~Y&Q$6bkhu)fODO#c?HUxov?g}@J8#`|1;BEbm09OKby--{Og+G6W~&}N<<k^*n=-F;5J-m#u029c+H&Kw#mD$N!jN;;jSL;&<G1J(vTKQV0VBmJagCEBETun-Ekfr*WC!tk(j%KaG9<bQjn}U>q4*<I48z&~+;`6_%h*>gyNR!zlpN`B6EOgJRTExG?P}5u#QS17=!yBu154U)N$9k*G)ZSw<IAN1!X9KcX50!p)%Iqz&hGodB2T#FdJ)x3vlZ?n;o$&WYGMP^B!N13_QRT>ZHlZ!xrI!yP?e*U={}kQgA<Y82hC<V&^qjj%KYsN<Wi0GsWQ_v$;mTR{H~w0IPWb<34nEeE`OF@c?9NsXAa<)B8cLZ?Y)?931P8S22;%S66o-i`nM#dI#DE+@$tJ9Yk5LkL5J}HL^$9nDiQ-+<mI{=HlICH_mjjGpGur@n@weJ-^Li9Ont2K00s2X-TcKFtyBc##D<NH&g1Az99#?h>9*C(xaC_a43(n^U2O%D6-MMes9XXrJd{)+D0}BCyIJ>T71-WfpsV^*jR%B#bnk-=LSps<J*3`97CN{mtL?LqSS9Nc2q|~h6H>@n(Jnw)mc#=A&*TCczPi#>HZrL(8i#I)VUx!Jh9LB97N7teGchLgSjrV!9)p^N{eW(i<qMM#TmB0kSGA~O%nY@w8h!GcPXz6NA%6v%dUwnHS?$yzVF=pWa9LM5gL=Y_G|o_kAr4ywV&j>hbtYU%0YGS-+wA)u+^0v65&=3Iu1(-6NoC?-igVsqr2t%Jfp~kl`J4UaU$f+4{#EwbhFOZ<0oc<myC}PeD=SkC%=V0ytRS?J%`X+;5iDhRclFCw(Nn(TxhA2|-t0JTJ#x7F+Ytpth{ndK92iIeZBK*58e6!TE~d|BK_>2l29{Y&MSRDFaR~-$u;3;wVN&O>Q^a#&x%G&Oqbwn7f$$|0bR9EozDgt5^xp-xD+s)@-(Eq^SJGd=(e>a8Nkdp`$%7=9!Q>RlN=q9^&7b`yiV*o+JLEX1A0+a4;eu~IOb@2qi&G~t>Ep9*-7^p?Qv?cG1|>{)aR@^%806uVh>-O!j-s2PgY4Fsg8o6LF(tV-opX`~3r2#Zk5lyHYY-`&c<JAmxx>FvS<lp|bGC7c_3kYBynvRI0Yq?7la~xAM>&Hv4wPn9U|CwZXZnc{gxigz#6<8GXMhkHqmCfacMY8I@>IB1D05K-U2hDI^Fw0Rwna{3G(19ubH!T_-FRI>CbRdrs}NKrLacjCDOGs3QpbN1nf;TFi~|;iWlfQ^xIHC8aMItiDkOXmE~}Gd2~i}Tic>b#Kwq<^gOJX5cyg-G#~i~gHAwy?&-3Ko1=1F-uTR0Ri7?W>2hOAXHKq4gKntmWQ(-O|&cA=be=2D9imSe`fpiLMdMXWxyPD@sgzbDVT;ooG)j@V!rmLw#a$jx#4~$z9{o$~I&f`Xs+K)9tQ-Eujsr;@(i?oRWHp<)-p#bka>9f%Qgwsw1Ld@Zr+_lMq<(HSn2Z=Y{&w;RKEZo3rYNG|xI;Kb*Bbk>of{{5P`@Pr&K2h~DSyHS@QyUF5%nE}>9Y0^2+nJW(wG<`>XKHb6{vGq<t@BZx6jj1ir-w_DzoR3u=~&Kq6`t|gu&I!!>wSbPU?I70YP7>+C*2eKX*_PFY!fYE+m#%O)8~BBGBp|BFRjqw-BXfog1SXH4MZDB3%l}RB@B=~JmZzNVW?s=AuLV{1RbK_jIqdu&GZ6U4nlYl4es1Fh8v4n0@N!}unQPtIaT0LtUxp<NJ$tsi)n7vzTg2F)O@BI#BBZ-bFmp-F^w?r7Ojg17Vtb;sew<x5=u|8Gs^5e(pI#nf_57U%!&D7;zy&8(%imr%~A@P5crww0OO1$aIO!xKDq&osl{SrB_no`I6B<e%u^L@%jMJ_S6EMfH~=`CR7a0<BtyIVRr8^lz-nUhr~?J8O^sb(+QV-DEv1xO8Pj8izea=zHALmF95ndIi9dt$o|3!eMKb{SImB!}WY_ZQPw-?h*f1Q@+=T#}-U3K*ilU#-##{*@?7aC!vHG6sniNW#-k)QrkqNrULLvQlqz)mXhCtXV^JbUsG@Rqna&0s|+oAG*Y|0$PKh7C%#~G!jErIZD5WU$DhcY02tthMqM~Zu!`X1a7NoJ>-($JM;ZflZlnG2Zit`^DA`ePA%ZwDyez#SXA7vMvYbXAP(I~)5ZZ-9{<<(qQ!duhxUy9zELm&f#2(I&cI13G%oR<SmuOR6+&Uht$kU+Os=yC;P9hUe4jYtInIn_C5_mvS8VLJT-#e^e5G>W$!^Th8a6Mw!M6<rzu~gE)%Cwc^Zt%y05;%(M?jb5Lnl1EO_u0fsjozBn2q^+ywIAUk6AJCT8H5@QflG6MCCG_dt*d=dV4kBX7MXKu(5CP>qT<IIR7<w1?ge<dGLpdRv_K(39j5>IK8CP=4uZM0TMSvWi{X&bK$jD5Y_fyaUd9Y+gRsopIbsl@oD`tXwhn{9)sE}KaC7$4*vlWru{Fy-}H8e1eMlPj!dJ8n@rH~bN^HyAQ-bujqp3TbrYZp#T%?!dUcQ_Ep60Uf8aZ0W!0?2vqmzLIsO>|?WElLriH=Bc1~VNpQFz)}8uF4rY&pt=%FA49S|0qPTDRxP1%P>m`y-}>w+VIZDV&?O0TKA29;5Nf&1ou-ei=AEwOX2tVnjWi(U%8q$`q=K<|yX5_e^g}nQv#;xC$OYJ=I11gQ)YE$&ew%_)eou?>Bho(DbmwL6x<MU9z4ZJaEFZs34L$KkA7O!^>d-j@4lmWlAGfP=;<~gnXfwy8i4eBv^L>x{b<rqz_fJVkiOJIn7x`6k10Q^c;Rl)$wiRZ}_i;&D%LVz0enRcoOz8P^*;|m<>(gx~&Sh)xiMWeT61=Gm>&}hpph9RoD$lv;6q4CQfE3^p(ZUG@w3vArS{og2{@5BY%*Jn6<&@Kk)&l2{X{|x=auCy}Q@<H74f;K^MoP~O3V;DOog-jji_#eX4HWgD*dKe5ptTR8@0Z2=Kil^ZCm)e--w#9>r=DmF`KoHeO6_oVCo2lyJfmWe$E)^SjzX7Zqp+$!)$=ENxr5X6ftQAY0n7C@3fiiP7UZLuPsa5?&7~_hi`+@J@<qiPTnPklWQi{_rX(Q*0r(!WoscGH8T^>BF_B0O7|gWe@sGM-1QT7%MFcGNaIcW}2yL2k6=00w#)2&c3!LrM;V<&hlS_h6D|Nw2`rMQtZ%3nq?tB7j7T$M^6+Ps!znF8V2NZMB>!&`Lgie~29Zqvck2pf~@>C|A8Y9wbVv#sH{6s1&_S-{X<}b#>U|_VG80N3G3Yypw*DP@VC%YP{RL3iBW`-7tWHSI$&0~gGv`&%(?;<SK)JHhIg8A=Wx#2aFD;0$pE%m05iHVyZ4JG|kisrgm;^k+=&tj`K-1z+4#;Fnh(>@8ol^Fs2ZahYjwf}2DzWX#VNe-AuL<&z!W0lZwEFP`-EMA6&iAAWF*Wt!1p1w`EO$2uaybub6h|XBkvr|+cB$gOpqVJKrQ*s%I2i()BT8Ki*4Bh~Ja{<nW?<K2RuTOMi-E3?^?$)23V?d0B3|DYPIkSa7|8RfOCPC;ohIB2ovD6{+IIyGs7n&3qautNn@jX^x$uPg<LCoaP7dMitaU!TFcovZ&?@c;0n?eD?JxtI5O+sSNu=^8s#QuzCcpK0|?1vcbGr}=T4PJ6BR3}x4+XOgBxPWP3X3>UoH6mju_Q}7iFm$G(R#p+KE8Vck+jBFtsz*TRcHre<G#ror2Ka9K21dSXT4fZe1{20#1Htj}M7w1{Jewm0?N|aI_|Z%OIU;DHaDodIF0Y|jRt_;SQzX%FZz9O3Ib&e{Sx6#jP1Obx28M)};yBi>XpiAU3es?T9EFkhMdM$oJ>h`_-XD6-Qx-yI)3?9*7g6=3@V}NY43B(7IKF>{p$gf3t8lJ*n1sz+b@I%ce0SBZ{`|~R44Lwkw>gw35&evBE)BL5Xn^*{7LhPpCU>o6Izqmad)3!<oB4<!rgHUp&5hvge{yM~NPz#-p^M;a4lFEd1W9!zs@fn`t=)zA(SfVZ>UEQ7v_oZzPm^f*id^Betub?Jd?xnB(>c!tfX;Hf1fUmsl65L{#L5do{&mKz2xt#UkjqEvwx4ffH#7(JVX?qjK2m)3M{}ooB7lvO0L=;C_?Trsi*{r`{odV#JrX-5Ufw3{?SB3e6P%z|%=gF3nF0R-Px5r1?`cYQr3)o#!3pTouTuYelnlKbtD+AhZ)5<|Yj(hLHR}Kz08>dTGV~U@14Y^21<Va0FSeB$3r6}pg&D3%6RPnvk*IGSwrS|o$H%lz0sjrSc6GnRle3`5It_q>S7Yl+vQ<E$X_*zEzFC_(*2<b;nS1|7A<ZCGh<<MB%?qguDH-}eo%IUyKU}b-Dlu)X6C6isw0+gM*HSm4W4a`*0o5~d6k46&%+^@+MFU}Kz=;^2DGTXqR9A%K$=#9?phkWGoAuzJtf?3@o;4qjD)F&zdPP$THhcD6`2|Br&TwR=>I#0lU$d&?`I&<P*DVMfx`BEndu4H%wkIqv2cRS{nqh^c2YAzkTn-AZg(+)6PHaFe$TD_QsH-jPm$U1UwU0k23{FhX+c>^p=eWzhs3Qlep^6|GA}}5nE|l9G0<_z-)+d#DkI+mV$)mkHKCl-me6-N1%-}v+v$}ZS<riSPxVzXUAF-??IRP3~2oELja`oUaNs#(%lA=y;hTWO^JLK7@%SyRrCN?8`kp<$gNWiHV-vI3Z=K$BDXe^td5*X(BwArWrk(8R-_OScU2&xk1qW>5p$S_gpt(2ss5lRi(*(i-q#IkxMA9hP=qkPYf14;F^1M55z#Q5ZhCH7BR<HN`$(=Pkt)1!u=Yo53Dt50_%>C}&sob;rl>PJG?)cC56oPQuQJMJI(IY=#}fsI8}11I@tjUnl}q4wo`$b%ll)JCI2sRYS?-O*WM<9s#FYH7>)MC{mz;WMFo(S!uDjn4Z!7;zhjiLCcy`jEAmOm3_3<x4!>wa&#Wfgt@?pJ+PKIyzrOVXn@jT&kyx0{686)t9@%GBPY8z9P0RotD)tsVeWR>WT3PeWPcTAAjRYkAWcpVT=k23Bw|?zWx42`$l|yd30uRK@W)}n@oLy4bz0dw!r$t$FUQq#9bM!q)LflrBXzqVX<Z59?OU?7mLcHs_sXXRZLY?O}dDZS>2e$4C8<YzdvNB>G}OM8QY#23|kbLgLwVGu0DYp(6Zup#p<}N&Bm~VKwLu~$d4Q1wK#G$CrU>_aL#C777ylbh)kp|cH7nW>c$vGxoe?NIJ(K^?=nm8?e-6^(UAWOsIsbR4gk=uardL=4am-nu(@Hu>jw}-Ij8j{tF3BHZu5(|!ozLqXEZr8x;D9V!U63vZqQkiH6tTq>R?Hmp)K>c89m($cgW|2-BDxIlRLyT(f6l2CKKl&6aA>8@yF*!;u<B_ntU9}wa4!E)A;^4@yDJRJExXNOXExEXIN9nlI{TrJw-LgzvZ*m=R+u!0~ErRU*SH<sBA7M3ZpoALD5_oL-8z4(ZDNSrqneqU;W6kG$!1<MzYw*tpRp}5!j6ZV*BhY(lSaR{g-N=TAlv5bDY>5xsglh|B1=DU(B!Nf+v1_-vwT3tyC(usZ`{%8t4yn0W(eqk~aSROJN2GpeY>*O-tp3Cd54TaVnit`n3OCOT~0=U+5ZgFU&OnHvl(4y!eWsE|qI>%%3PEf|-!&qUI6@Z}jAF=ly76<V(3au*-~IAIZjVZ!B_YX#6_gT&Y+*U8n-8yW4eLE*SP0S_G_juXpR?SnBVbZQCxZZ0~zNq@%PMIc6u4qSoYeY?Ka~lOHkbVHjpTwnz&}`tCAz-sa)M?w+21*J5Mi#BXSnETxqV{N{no&h@B)U~@lTqvM<_U4hN?l;6@_Ze+FgapR3CO@)uV6bVY0gBI%njvc79__?tHfQA60FaRVTkBGzpi9944X-euoMB#?di4a7I1cp(;6xT60#R7^jfQSKbU;qds0AQKpaVf^IR<?x4C;B<$V>jaD(v!-&@yf+>_mV8q2wkp<l>B~6*RK@z<ne8g2yBU>a{N;yaYl#&BrPHGRgf-+W2@vzV&J`9(2xR_6$x)`Mk9fl1DR|jUubz3mVs9y&FUA4B3;U0oqy9{7@!u3$1uLBxYU~)7L(?Q|EAp0JWgstpD8BvZyofzAS*;G))<vw?2T9QhSzKeBB1JKmOC9z-hc+3f@U)#L1p!Dokxp4TE%l@{2)pHFK<Ml^emN#E|kqLmWjTichv)n36!zNHN~7S#Y$x6UEnAHBEYFM=}(-4ykZ;NUb!pM2~SBL5*A@*zNqY_^{>5Kxc(*%zLFjdVWlfT;nHOQ`zjC$&9BT)`rWKgQ)Tw;Z!^ixN~HIXpQ;gp!_Z1WG244ZwdW|YFn6qpq>nZ@%{Irbax++An<<cvY>LW7t0u&`$$%?uk~T-d6CL=dTT?a6#f9p9fMg`S+li`-!ZL;xNkAqG%gHwCBggj_tF<I;uww;9kZdF|^BXED5-AAhOR(?-Js#&I4ZPq|?CQ*yO^kCeesyA$bLmmsOEmFCb6%05b#4g5Q1v`*de~NveWSSHKw|0^JY<^LC1&|IOb(#pDxg^2mfVJ_q-uayx=gBGxYNik*SLE2v{YP69WqI;()!dKdA#1$kn!Ze*&m_MBu~mk^j}#pD@Ox0T`kaW&@A2oUXpMDk=ten?>f^`CblZ55uN}y>#zFhRF99J182%u=;N67Je0@C2v=JN4ybZAIB~n)!IN!yDe&ZMqns@<i=FAtoJE28>alhHr7<ivJt=@;E<d;&ovf#{(2o!*ze$!rjHIl=ks$%O?le8zPTHp?qL|mKCn`~vXM^~OZc&l14Uyp;Y^Wq))rG=Ij$JsRh!)rrZb8CuoVh;hdj<0^!mrq=C8G>dA?tX@De3<lk{x+U3AVGq@zSRqt!D+DwgmCK1X5{Q18uF%wciMzOgmC#OX<$L8{utr09fBDd4Z`xnWufa&dh)XL3YG%c4lDg!Ua0gzPTsK2MaAR!M9eT6i4vuDSvCKd4>D0TxQ9R(%h`9kL>xeyy%u5*4m}j>aLA?+Uw=3bQGC}Rf(nSvu?`>EZ9&mCP2<Z6}y?;`P`tbf;9#SL8xVHatp^FAxcsdCocFXnkQLz0%Jn;C67E(oc;{&0oCkXG}qMe@XX$*%Yg7xX$I7NrB8|qNGk{=QnqlUc{`|_T<U{gycCulZq#guq)b@=SS2I4zwVLGc>O!x3_l*WjikgW@Wz8fRK4U~HN>o*7RbGy#us6hhRkck=J&3-q0mrpCRVt&!b84_JVITVw1Ov%4|6}OkFk<(`L%t=^IK?j(jUc%S#*nZb_vwUKhGJ&>_Kq{?6SV~KG`>7oU2Ow-&_L1#zTa0$s5foe!vUqc=QCre{;o*yNyc{Auvd$yG%v!t@7{vU@Gobn{A;&1R=Bnq$sJ5ZDiN>uc`p0uPQ_g{y`(UG%$|=A#3H8ri~tNZ69l>bL|j=#ZC+@1#O7XN9aR`Px3ZUzx3VduE_huV(NGab~pcBMFuB(suLLo?BdE^K-r%@EIM+#mUv#0ibH*M0(fA3_YhIVk1a}p^$t-vaCjhYRov|oI7aY4uZpdDxl)f5*G;5@z;iQ{AfahpH)XOC1w=LbaB7vlM=iXOcoBXwANob&eYKLZI31te(m##?aJ)o_TBzzuIac}7Ak#35Olq#xjHof!X|}v*jPp?003xI-a`j3X&Ki}e_+F6sa`U3lzN5WAlnFRs+?=sl5@yd(Hwdy=@h|OD4q{t|bdezFkv$Ym(8ePbM(i2EW1Na2TQcpxtY%oymvlk;o`;~l$OmIi{yQVDc!vOZ6Cx6*!Y`1GP)?~BFcfURr}V2)$(x;MrP|3c*tjnZI~F<t?bc@EEd?eAgbQvSl(%72Qo%KmsP5}7t&`v7ag9761-*+$Z{0(%m0@CfpwQ!j<&UL^y%bS3L_YO3qB6~E5uonxg|%qPgm$6+04UzEy5`Ja?G_zaFCB}LW)wB}<o2zAs7A!yJtURPnRE@Jt1N15#1!mdU<W$cRX_7Gkl2heP-d2Un?NtBt4+xO*L?Osyt3Tj7Gb<RVL>|=gw8y;P5M#tu}c(k(p4L!c*LgHe3`RBO7m~tcaUc7aP5Ys6IY+Yqwe6<M~cJ$5<aXu6Y&2x%7U4YX?8tp$(1r{RMx=!vjhXCL<+DhBo{dOcQX0B5I0X?0<R#TJa9oZS8;Tbne=6m;X6iyP?&hYh~>A8V^nMkP8Hk^LIJhnKG0eJ1S^{jAA5o9Mxm(><(#Tx;UT#kYG6VjgfNtjD+rGGV~R5dAo8d5fE>>5`SJ8jPIT|ZAF?g%o!^+gaR|xq6V_^!5#et*Cp+*-ClznU=BW|X5Ru}>#3>|g${=e}HeyKRUWZlMF6yg|X|A7#B$Q{@tnnhM<~-MubDrTMD|rfp;FXQt9!%-5fPA=hW?G+Wrmq@pMuY*=0|b~V!sa_XZ7tr69dpK@W3jA{ELQwQPC%Pd1Uu)sssXeDAZ%5KQH6wJe=uCr{eM7>rR`?ZMR<&V=m<!rKcF3~1JX8eZVY)M+7~@&z4FC0<j$~UTLw^z4#~%IOkDYwoh-KyoM0(hky%<yaOUqUSE2C5Gu9!TQSC7aKN*(usbA!E<oi^PPd6-&HEZ<j7rsPv19>3pYZZ+b(W(hi?ux<--=+6OB(%fi1wyfKwGEVc$40?zfG-#y!LW^5Gq1Mz?&Bso6Rk{pB|h0Y<&>vllM?J-qV64ZHVK28C;CqbqerR}Z`Mo_nV>owfN%>=ah6yr3$E5tquh*m?h$ECEFBmjc@2x5W-OfIIEIWw<(+<^V2c=!s+bl`UOh~3yy<U}FrBA@-Kj&?Lx}>5*pqRta@f#F+LUymwk61KPGZzkE|egm=74u)fV!yW4>Sr0<$_NF4ApDqXrzQe%y(W_fPJ8q<qta%yq7;zwJeTFz7rCC6)}$m+3--r4c1jkX^vKJ$xUb_@`NzI3e%v3jk~m9pI^7j`1z=I+8loZ!xtSD8~GU{G&b!08nY_QC+j`2_^|>5f<pJineWY$!7K3>F-QiV<(k`zzvipyPmtHb(xTOGWcmCFM0|<vzkPiZ@VjmQoKFQ*#?cL9Wq9PTQomrY^0zVd%xShRT<5!<A2s)co$uU13Q@N;$~&<<$t&vXY{NF)rF!RCXr~xqOX_*!hWDH*qTdqW2np+(P6@u8Yu<dQZUvF%`R@-$wac{QY~>_gqF*^Lo0;oe0Ev{CAIxY#iL0vgV)Kk;^l8DJ9fK~AW$R<E<ohS~qM5!2rXL7(C(UEv5e9INm3P}0q~ihbMHdtTL7EN`8I*L{?mv0Qj*wUXm4{9`Sd$JnRL#`4>@E(8+qA0eah5bUKOCzfXb&<QmKsS5BkBs^n*!QqPXMlP-8LD;IN0PSp-LMR2S%T5bfJL$GB#pPaH)McE>o+~<q~ZO2WxrKjjDTPYqiILN$``CC4$4+23FparIA~ifY;bRHE_EZW@MQk&X`XdO%V^hPpchH-j8+i=;NOHMA8*}jNeem7^FJiNe<aQ8-Bd52S^q{!|PL6`BM?1w_iL67EshN49SPdLpwo$>jAG#lFUH^F`NFE*hzcMBlrnB#678NN95wPwR8Zb?gP@$o4&uL*lyXkFL&^5{OWT=Q0;0QWj$jiUANTp9WFJD*Y@E6gZ*PWsr%K{suR%j_Jd)y2GX!n$l`36*0;ln+Ab(#+qni!+tNh%^bkmNUV98-z*yS;9oiG&SwY5@BeW$Y^tw&-zt^E&M1B6LkcQic(Jj(8fAvT+t0iQFbzk|wqdHLLHApe9d3;A@@cDvXC^68YXKye~j&<0hTXaW^;#cXKe&9L)UD-a(p@qf)BW4A>!bxAM|J#DCt%_zLeO?OOo@iX@UaHG%F+_>9+6NSF*bn;5Z`lO&IetAyoRc|*f^2|@$BRcueH5%dA0$8vd6lgAtB_BdtLq-UcU~X2;WK&mv+wzz#F9@ohd-TLh6?(>tn86-p~I8*TyYe|zWTy&qv~x_AjCPquhRv6EAy`kQo@0nB6g<NGbf7zzqQq*7$szX;_Zwk7}@pAe64QCIjvZ5B7dBo<MtU8af24t@C<OwMOCE7SY4*J$|7BR&-caFordmN)5Uh&V7zD++`w6aT>@9eGp>GFeu@efP&E<ZD_GDY?2porGDL~qIzAdgu}6@0pj+2?Y77XHyytbEz7rgHXC*Mjl+y)5L{s&iVMPs3c^HX$${e9J*=<q+5e7@~dFt4LEA}e-ty&Nw1xoLmC(>)-OvAn=#GEm^dr*d`R3@7$>Dc8FPjx?K&YK`fD52+JYI+JiZ&E<E#{6JbQ~4^s3xO7zw3S+z6<E^(oO6@bNTPI7Zbz+{mC&n$MQD6T*~Xs>l|Ia@r(#t|ub)+Ei4t3<V|$0a3y)>bMxJ{mr<lwL2b9~;*D}yG7?1*2s!hC?4LCkaw@FQ*18%+VVPj&Qtc0kplcom3`#HL_QEYoGl$8gIulnrs%ypZ?S%7%rnqDxpXlO@_IprLckfR?b9gV|QfIwl7q$2>8tZ<;|cF{Pm57uN2<0`XCkS?Sg7<b!Jf6q_HxMe~4-Js4$WGh<DGKk9hU0lEptMM+9uZ7R-kgum_-L)FZ<6&1%bffK%rv|6xKmwU7i9?`&g2#<~j_##6*XTkeDz0;_qs|TF?+l%ZBO)u~90*Ji2cU|taAwJjFjVN4Okr*4x|e;PZ#A!8RRlpwauHfVK=l5o%A66tL~LY^LoxZWb%Yuqs1Eb3%HA-O45=qr%B3?EukeUu{C>t&6+|T6p(zwZqVi*{npUURrNd#wTm}#KvxI9f^0cmt;%eQP*9{K_<5VlW>ypyt47K&8ox2!8-<UjvII{mBlr@=<TY$&DkLRoqbsSGyru6=_><|3}$SxXof=jTc^JST!4kbVe7f7UNC?33HKOCcy12ro|nj0$2yFnvLv(HXgC(X^Nm*Q5(@KCww(+V#?!Bq}+L5e2_{BxAs=D;^?gdOO`&8{p9O3ljyYELymLg!SLi*eC;l$&b!akjU_kmQaL=R)ns(J?MS5T+f)e4Rc?FQuPCoj{FO9l>Ko7^q=Uem8Nqec!y~89*)t0V60_zD)!St9{xsC^RttQr#yo^<QBAf6NMkgzd##Dw$lH&S(P1V1duKGwhen&UgWyBk(i!G0@Cp?s255(;T@fuqB)!fX90wLL$<osy|2DN{7U`@R35Ine-{ntb<!&<AJXG=wK0Xvv=dw+~o-Em|uJu*G!@IgZtxPr3xHglzl2MQ{^IyQPwXH;}TH`A#UhuV0$aAH$kf47&?=otF}CVf#fK&oRnKbB=W{rPGdi+ew$<&+%=`=5doNt*Nu@M++EGZtnU9Q!VK_q*+TX=Na9HX?+6~)Ejfsh%Xtwvy<vs~+lb{pBPy^RN>6fG??681_(P4NN#fAzcK{wr>&Ko50G39<vP-c2`*je#QF!Zz)b9vM$_l)2Nfu_l&-d(pggE-^hM{-<nl<jU{B=yKmCX9g93}AZjZuq8p2p_f9FfHuT-?EZz}R684fUc=4%{V$UXtzR`<`*diC~8s5Q5&91hqF&7f2OV?y(9!5Q?KdRr%Hzw}Y+0HJ4?7SsTVW^bf}nc>s*!Fx&%v()(@{FQovRNcx(&nwSDrtiUR?p`D$P487L_R4sMB4*q?eb{LZQa4FJ&Ber4Nc^b|^_v;J7_Ba9=5%xJ1ZEl?(-|Y_d1<OS5gN=T@XH$$^v}{v^4y2aB<|6DXF6sYwmNzD?c_B7mprbpqXAC<7+aiKB4a06%(0XO>0Yqm~XfV>JBAU2ll*=?Wk$Ndy(%8J7DYa28=P~b}$He01j5#1|9c0_618ZvXWS)e;7LnR{pjCUNLmr|}_j;+v-c)wVr+yKOH<9GcyF_js3uT%<qbm6;r_*hiDPOM78ZgXp;KOL{qElOv8scV;*DbKjbAP<hYOy)%QD<Z;CLsJCepy+k8f1S!(p7c1n&}aMmte+O!FK>_sj>(_QL9kR-*V@Q4^|2#U-3&h=@eU5R`t%p#}f*(b`w+1y7;po{nCl6O%>;$Zi_;QhE0+W&5Dd!n0Bp6NhB6$4+U;|A%-g+_O#j>VD#o;ZR{voKJ~$x1Bi^c#*F@b0EtCTRxai#kFy;6W!eaIlniB`$PlSMQ&tglNep3^lB8za*HQu~6YJXa#>~}(0AnWV-)GZ_7W8~hS_v3?QIqNsqkamSeW}4jW~B5B)`rFO0{Wi_e{l%kkYFPz^rS#bAumNBMZq>tA%1)6%I1F59Xc)@>FRic7tRpHB<M_fcPp@A)yvUOh~tsWMPi$nd&AfWhYloxAbipRv@bASJYitkbcyknX+!Kf(`t?sVOw)&ke&tX-EV;X4mO+_4J$P)j%?hrXQ@xEolhSw&j?WSbrq_SuvN#7Uv95!x7eAlO+VH3RGbE;{c}p(UQuZVlqX{H7Xoo%0nQdd;fMMOn>em8GLAm8$O8^T4ey+AlqD{AI$dZTr=w__P+Rx;ZFE4T=aI9=qnRnJrcALZ-x`5%=5&n5gV8dA7kNedg1&gzqMyQ=y*)Q!4TxC6PgFOutN7@n%>oo8vgirhl<5KlVey|~`*a5rn%G!LnmKE<Mgnb_)74Bc%OVCB@+4*r_1QkLXt0E@R%B~bMu7rAmrCrZ%hs-6CpnH+cYIw?hhReplYEh`<sQVC=P^Chr?dt9nPscItQ2eBk`CnL0W0@(oM(9|K&}n0Rz??t!fd}|_zl+j0|ZOB2|1T=Ga@CxM%@kuT?4M6zt9q)(d9V#{S+T^arbh4LsFbKp&7ar%~MZWa{<bhWG`sBC!P4J+1_NGCViN+ZO}A?9hrEQF8=%%or-xPNu2;rB%jf2xs>ioFQpUtWQ%jkzyv~%6IKqkJcBe6i99e91sN24=NF+umKg}iBS$EGFz_aC8Z)H;O=cN-=ZKY2&w&~MkM5iBK}tb{O2TKv2*^t&W>1yLls<=u-;<E%*qk;pZQQ%+dLN&pN&M0tx!j+i8@ivY2>+K2c-Uesb8n=?w1PZJW#QJb?}gK6IOY{2Y9Q0u!<b{OFY~^0W|qJHPUrA)IMM}`p+U?*<<{G9tk2`IPy6_*MxQDiJ*fiFx<QpmtlrMIodT~~=Q)Ijdcs>fJeeaz6wP|Tg;@Gy?wP=#k-7=Wk)`PQl9sPY+<qNnF?mue&;G{-?!cGG@gJcWjx8omY`~9+E1)URU*so;#Aa<mN2$5)F`uHf$f81IM_s%4@*6!<7$Jc~jHXa5^ygX3{H|4s=`Saic`}$<(f`+AJTu?xv2j;1FDh0R+lpH>*?<T6h9;LsZrdF+p`h3vERf5+e{h0m;okIBGEH$aw`-KN4CVuow$w!frpEzhg_HrUxVaiP?5PRqKZP;V9jKINiS0lvLK#8ac|m#yT#9z>vXd7RB})iBD80zf0v@s*t0w@Uk5zl3SVJccX?BI`3#T-~T~27CXzM{Su!RtZux3#mG>eBAa)&R&;&NQb3X!@&;!lNFS=ibz?#5<j{<OvTjZ0OmwPgexSK@HXzb%9jGNz@GZ3E_@hRzc%?jkBnWaMAP$Z~FI2%_V*3CRHZWz{QZ>{7~%Iou@F6BxwZRz4~n5y94W(9uIun_zlUBJQ#05RpIqtvJMY$+qy3N!buKJy0{_m~IUWw=d~Q8iL*?-f%X2&K(KF9uw;KksI3jmKZ<CFhWy&BOpJbTR`!>0pq-ntPQ+r&kFZ!78RS@ExW8p+Ucl|%#NEk9VaCi-n6?pz?m4=a$1y|P6^AclF6epn-uM9SmIBu*nwYewm55)M0;FsdbW2z)>b7wi!s?sLvL<sOuBIYOOy2qn1!woSwcLpzg=RVfPj;R6VVH#^gx!axkeeUi(=l1&YMiADb}isK*El9xNYjf99CHmZd1Rln1iFc-?xgcSqxt8br=ymqG1eCXFMuL60Tu15=CuQKvfO}?7JP_g_lu~9FiwLbTL@)s*R_t5a4zf;0!njwz%o9)^tl!nuHf1%oi`E%W;MkgcP_0#<K&|A3t?n)sj`+{wKUxaX-@<L(+RcYbRKkgIJvaBj+eq41b_R3|~tlNg!Ii=8+w2z<qDnx&K%4Bio<EJwoDghHb7&dE5%_SK6NXtyVG2Ol&($nlh}zE!Q5hxkPiLf+XEM;<#<mx(O1LhQ$lGAeqO3mTQMLHQR8u#%@zYh(N*kP9WgMRldXL`6>3Ka^*r0R@@todn)vPNezy~Tv*pXRA^VxB?@pr&P!aQyc{q6H<lY%F#E|M0a^FA{p~NNZLq#Gl{f)+JSjp`{zVM^I_6lp=VrB$q!q2Os6g!`>kl={+B&kE{=le?`i$cgI5f#}GP)}^l9OC7Branuxf#W+#`+uh;8%Z5dfmryNGI^;#1)EYx_@gE#r*!^j$cB<#8Q$@$FT|y?kpSx$ih*E$9<;5N+cZH#TXOL1PJW|0#(*8Cc1d8901yekSxRtw!D_1^9`+WXJHz&zni747%mVB+#eL51PZ6*6lv3W$rUXz4hzA*`O{zo1GJpH)ihdOU~4^LxRbu6R5-0i;9liKkl>{?hwp0v<0;L&OPNYJmoc_M*XIBcz={h=;ybi)qA>YM<ad(~uR)}p;sk<If(ZM3WHLN1@^xRaRzMQ>W00JpX>dF6T+(cS!Bt_)##xj0B6Tyq$W59N8PNi_XSkEamLQ^j)Lwds64OjWlnaBx!)}$^zdZm1;d>*_UJ;i&?~T~@5-GCj+n2nyNzVW3VO^3?iecJ+!3j;nQOX&yZ~24E6hx|msLps?9=t}KPn|}@_~~1=8MBRze;FlZJQdFBu>w#K6-I`S>jL2DAl!-Zqh{$Yf8pNrbmay!H?+FB+C>Vj4&=Ho63WLltSk|_Via^zQv|l`M6r%Z<y3tnV{haDklU=|9!Y=hV2=U~`53C)XD?ost$j}Hl_??ufZUM|L|xTG*I#d4Iy}Bzkv19RqA!de%x7-%kTI^<0Zfp!{gL{qkQCv+leBGYbqsMx!#S2xy`cc8`}F>QO;zw-<pdq(8mCLIWv_FyReCmmja*4dY_M%rBfRRXbImhOj0sW-C^Nu)8JJ1E9yj`svg_sTNZ$Ezs(&j{uHT_uaA?Bx^d#K9PzjNW8G`wO+j5v&<4hf<k@))riJ$1JtX67PSnD~HKEo}y$O*BVX?@WQ9|!70lO8L;M&a2#6W{+NfcoL~jwty_4u>!!@KA~N=Xh}$b2FKaFMPnBbRp7?S>|Nxo@rtS{m@>S+8F%?z&MwT%T2=r0y6_E`2Q1%2F~fyK0cKsIO%dQXXEdVYLoppA7`n*59;R_p+lU2@OGG$uh!%ZF6_LxGluF^5H+b|Po%Hj_?N$&VPd{qZMnec!H`c7uHr%1%SzP}m)&S)G`5+HGrA(|2RnDGE%P-<3!+;^5?y=ye=eB%v7$nN%)44<&<m#0R2V7L+OlI49PN@YQ>LAcMPBBpxO87Er5}t#kCJ3f2Tk3@SzaoTMNUW$<_~qDX;WE54AR)$4h)d*a+yZ_@l6F>6e~}gKA{azGdb5C(Gq0U%Hw7p`K@4Y*(njs^wL~gr|D)|i(Ya7_tJKsBC@$l%bf{ms#-X;TAaWKYsf<w6w~C}Qa#;rJ_H8i(jtwK7q@6TUt=m<vQjV7G}C8s|MG^gOCC5<)_A?qLYyInO*F_j`N}Wr(nyRUo`O|EY5r|RS0K#8erjYboOe&4j|dD*&~Gxne6~S*!W9`oUm#pTY^vn^u&57z;Rgccg8C2MK9fpA<<mU@n|4aXfzWHDNb!$nP#dHDV^3zZ-AzV{Q9VFK5&(qGYBCbWBWgwq=v2l)lKnY07yf<hB&rpLLq^>q#^J-@t$ydN@Hos18_<c&r4!!%E`VcFoNe{eE<cf07F^%S#EcL@#1`lnXn_hUA}AhV;P4@%AXFNlnPEDIKYLM&H-sKNZ8Dq6c&1RLD3%19$3N@>=ymBvL=AdVpZwg5;?Z4-0ryg`1J};hHGl@_E`Qo6vC)C^_jL9T+DSIE{8CdpbfUqgmwvt*c{#xvn-%n>S!R*GrgXM1maMg9QwPOx`+y-DoXs$?bFgJ~U)}z*qycf-V9*BfC{*i5m+*0|MrFEO)gi@uD<kS8M=c+#4OJ}TKc$K~OWSf5D*#SgU5mki%tvdJSpt%@c<3mSy=CPK%u~obvP!5GVY&eQOIc_r(@CeA=fXC*NA2sR`2U)@MkxNU!On<Dq0^^hrtAbrg=srrQVO@IluDE`m^_ih2S3q}6t6@u{}=^=+uplr67jQqiiA;_QEfj8P*;(mk^d2++dZHGWe9gi?givXkB|_YB78h#zJm8VU}T8xZ=1mRp7YtXxXJ%P0Q6A(R&l<LUwqg+kNRE#r+Um`3S}VMkEi#2?t!*E!L!9Kp;*++P}dU><F2>i!bDYU4B0TFFxw$&DuUVgYyXi72+zC^r6uT%(NTN_?aQx#yw6k0a}4)Qa`$xENWb@|n7*?$k#Lh<9|>u6P{pUk;ZwIiWw2KUYSOEn9&FrSTI@vxj=mBj6rIM}VLn(P37nnCB@1#wFpCn-JJz9yN%c<PTx=4bY>DCG6BRS*5WmNQx^Pt!;FUx-sCdc`Wr6eFFM?p%W4~hLXO~FD4s-gCeO4^ayf}$_S|eJlO~~D5?RwI8s!0kr>9_;1^~mGdb4-*9msAhsgvzDbei+Uje=n(xFM&7E1N<GFHBhZSCDZEF;Tsyrda}RLk(YZ;n-@hPb4^Ui2TlyuzT9$w)UO>f-F?GzsI+*oMpBo$x*cc5JeinE34iTddVIhswSuO_)mo@M6XIVg&3soeIy&I|`aSow3vm3>0OdYkXpSj^<8v}5Bz@X?!MSLGu7tz4$p3D#i4^CC0P+bAC(}<slVEV|=>r97m7j{9NlBH9)nfw|9t@amX4i@K3kw^5FI|RZ!o{s(Vtw?$IBb9Z&T_zejBmjLvdA{+I4Dq5b+WIv9?@e8Yg2I(shK`}8>Rsw?y(AANYxFp!u^9ob3yQ9mWN|)1DvphEDZINxVfgEtLiIkXMV9xyHMob2X-?D2MaD9{gF%lgZr$0*Vf$AuM*dk;{Zefx-@$$8<D<x(!rs<?XRM*6Z=?7@#RSxlqNr}-`0R)=5|Lzt>($?2XE&Y1QbjZZVFfm0CfqtH$w(MyTG@jGu1B+yYceoGVNW%n6#&)(&E-6w|e`t0-;U>$q>#*Ytv+fRNN^po~*T+9-{_9kh}-nrgiklK7Y8e!?Sjf4qu!6m|!oGoU*x$<f@?QG&9cYa1|qFEdOiB3N<Sk519K)x?XJFN$jv`*ez0(82A{l_MYyjMax5AIH8ug<HS~LZ|hAYP>RQd(3xF>P2Hs<^TuVGYAPP}IOJ~^HQ}UV8MRvEREzy<r)eV4t{s~nA2*1Pndk>V?h}7DTR=QWGj_+im)eJR(tJBcY;|62+(Tgme-p|{%dfgXdDmqG#h9P4`rLuMd!;R$C?zbHwem8vAw1`F{b?P9WYgv-WiLUDgK$F^wq3C^Xx+4IcRdAj(+flf9#=0`I{~CH19}gYFh}5QsHOwpm{CAe;7^e67M~Vq3DB5*1cHH0gtpqmY(+#nl<>XIIpsw8#@sUBh?GGUXGke!N-0G~xzpb62HMLo!_1k%A+-Yf0zm_<sz@^gLen74E2MEuFf3fq(9no7)JoqpGH;>_!jFIBK5xurYi#Q6_=EdBuD*WB(eve5Qr#-&fRXfKJMUl$!mgh$8`UkFWR9I|Oo+~`ocly+tpUabpNRRH9yFvGJhABbS*j|b(Bp=!4q=lW+rgF3$!;#0x8J^O5&mmW_P1`l?cO&TUHkHT=o{m+%hsGEv5W?~AXN=H$#JAmv*UF#dOzq~bocKpA9See4x@~_kyXBg&e>xHc9$CAYxv%-q^OV~1fO00^G1CV?tAXvJ;<&N|2cQwP~w8(dZ3}vEI@D@2U3#J?yZMyN}zTz$+RYAV06~v;LxZ?OJjqR<~>=-FD|n~`JBAqmNp9_=mbNkL@hJoqYU$Dfbn7Bfrf_ag_Xe(6DDvhCOV!dH0QhkGv_5kL4wEy5H1V}1d$2BAg)L=v&uy5oO(^{9aqsO=OE=iDklPSTLA>wBG{^dg9aHaGT1m6YsHW1kR_D-q<66+%?BUzHhW;2o45a?3vtipvHffJ#@K4{Lbz4u?mrmmI>OJsbNBpZ_Pw))x+BT&L;h`f{QnNUmW|u?)L26MV$;cF;+e?8LjQ~Jxnt-0xs}@L#t?Mb{O10*_Q=cL_-$zawPB18?n{3QmzzIA-DbJ&d&Kh*CDdmb-97z&?k)S{$IjB<$M@uRzjZG{-p@*Ir{2*;-FEKUJqO=|FC)7{cki9opM(1{%<l~SbtUsZkL=Oi+Zd&;I|muEgZ-c!$#5WK-WVHv|KGB`_jB^$zkSZZXLpzJ`O_$){O-5VU3+V<KL^<zD~u1F+2e!D&gDWU*<I|#$oRT)<+j+e<8OP+?bcV<A%syE!geL<4<qc}eh)cvJSCH(J2&t5xOW4aTlT<-K3GG~0|g;&e$jhp6_6=hSco7|RCvI2ki2#)UFM_Fuz)^1Bo&Vj9v>o|%kojVJTMh18_%ZF!8r+{@whfF9#BVS0;ZGs@Zh!K{yQol7!OT|C)4ThQ9+{70MS??kaXHIw4|rf@gFSR%^8dcy9$g)XCgJ}10B!@9B>pA65}u-QBX{hYYrksB^;vFp;7$;yS<JZ;H~PW=iGX4!VlWikOv~FuEaM2%u%<WIu=D49XV&6xIcZpaAQxLdI0XS|L7!V3s>u+kfme;;uifS?uFsjevJ_}^ZLTxm2X?0FLOT`E$QB>`}2;-R8n8H`#8(&;$wwz0_zig?`h<SN%Tg?un3Wn%8(^!ME*}oMpssynN)PHCI{xiUIh1T_lvDvU@ysLl^c)Cv4B*826QuYj?3HMAHDVA$LQaCP_<&=vSjuT3Bdh{g>&)2=Ds={$qU;l#uRIZNW)!U2y~Pyo$trzN|GGVyb+tc-G^;aAnqc-?Xv27myj3wK7W19?IE2B)##jEp#)6~;2=j3F^x&9x6XA5;oK>yoRDf@+Y$bI)qO2c^pS<&v+no0GgK*|vZe3b>fY2)Ax$7%NERdxk|b@I=(hS}eg5F+tEyKq_+F((-==U~)C(hx!e#47I3XRjk*1@n(P&H>jYh;G7ey8HLM1ed3=Z6Lz*+<v(F_wq1q%@-{GmUD3W|z}i3k$PLD4Ywr(%&|<lkab<Rte-I2U;-oYuc_+r&*DW0YpVr5-g^6GZLy?q<YCFlABn2f4juW`B*UdVhLj2-uniXZ%|IrV3(%TlHRiGMbnmn6)uURVHF%H(Evmj7iz}X>QDD!X^e20}Q4$RWp(dI@JxvHk$?plS1SuBqZ#trcZ^%Cj(;4xs;<U6t^jwsES2BjC?6p3-dNvsHC|$EtL?BH>O0W*!FF+;8bP2wKASDRZWU%IHviS45|37%4n__^_ds#U^aB725+0|(HPoA@vgN?qhZ0k$wFt$V{H1Nn({y4&ME%=>j*C45;S?mD1_f`+ojg!x-MEx7_Bo~N3R*WSY>)(v=(w<Op(La_&o?2u8h1TGYS=80}p<(^p@|jEsPO^#D)u!>x&)Xi~bL8K-=YG$Q>Pgjp1&$<o7so`<CIq=9(ubim_cKeXtXCvGF9*P)Vl4LcNaRvP*AnACbPU?8fh+x^~b@LhE=xZ1XnXtpxgbT4cz0)Tw^NN0LC2ph1!<E=X*ckSvfeP%dJTo!j8XCUAL@hYTprjFFIZq^N_zk$x+GGr~!VeWbw9nOvAyw-KN)%LIj2$S6^<Zh~EcyMm*`Mj4?fP!O>S8*yp(p`7oa)@Gx*$QUuH97&zYBoNHBX%ZSp=6997H<Mk=5Y==vz_=i)B)iwv<BD-m_wFt+7ojw{*fQ7yI7mnkqzs}A6aeuOqy^|i1H2fO1SX)01LyXm1AqJ)%gmY4MAXLpd?Gc`e+bQh1||#u?F|@nkzy8m)&ybcq&aZl++M2a01*d>6RA>=n1;?`tR&;>wn4FrHll4r>;l7ps8-m;!c|z9a4|tahyXYaJ{;#4oG~E-g$xuRAartpf(UcBnwM!rBf;^|D9fn=Z6ZLRYGgCAnUoO@psCvE*nj}(Br*9j``>N{<vRA*(tbNT$Bb#qR>%|}OH4}EulsCG8KiUBa+y7s@-YVEKFi%iZE%nwzbMy9%Q5&c0(Ko~#57{B;oI$q4?-kjDs#u29U^l^(LT#$Y2}JhB2#1yFjTcSF6&?$5bh63%O==_00m$gQsu}@FdzUQ00DCnGU~x$k@Uh~Q2@boY(6ylfx#f@#|0ySgaJ{K2!tTy!axW#D8O@NI@Upu3p7GfdCo&4Qn`3s8w(2y3osrI&BX;1g4t9qIJV=1=E8hT;8C&QxhPan0fz|I!OhUAfF!STHoO7}pbZg75a9y^#M3dNsZ=<i5Df+ph5;lXgW*h2K|^Mv@yZ8>#=^N&(BND;F8$$=&^|GKU_9Rex_qSUTwo+Ka#3*HWv8Gu8_k4w4;n5YToM(ME7S5rGvc{An2lA@OiTc&d^8>v4+V>j2XtwUkgLKY1ERS)6)Xak3&TazOQu94!vS?rKv_J9nDc*2WU=h>MlZYh>+f~eP%?XnMs8<^1R~peqef?%Xfl!9vSZHNOv=P|VlXjKjY=LHq`dJo^0sxv1bKVB(<F%~Om*0fR;Wt*JyUNh<!<bsgl!dHqk!02BqLLcXx3W?7jT%FP5NzuM9eZ4dUR>ngfZFERSnT_Ta~&Mu@`sxjTkjCCShvkYimua(_-ySIY1bBEQ>9s&Et9eBA5kgfMInY0qIC{(c|&a3RQ~fHg*ozIZBWGG1yF_i{j?n<Myw4bh>R@Wa>{Yd#@e!L6GHW=wrKvFs^eCq5f-c9%UPk6q!G+1xD{2M-E7&?(jXS5FCY@aL~f22k4gh8{FPqj$>X3|NQLL<57=AqSM2N50a)cQB8+kz`>@s48oMdd3~D-g=MxyS%e{d=1T0Na6cdR{E2j`&N)$NONCJXZ9?o_o9RD?8^Ye83`z^fHBojkQAE;=F6LCdPz(<9ctRRYCacV7>N8^#r8AvgIu(}SP-~>jN|`^!m@_spt3$+IR#8J$spMKRf9ZBgY#E1t+ktZJUQ=x9sEk)eVp>y&ez$0<RD|N0bXpNqH7$^i@(*?{7d2;Px~M0aG+Z<l%kO%uY0Z&I8BqtH{%iJ>&WNP(Ow&DFM!`f(BYJJLniTcujCgROs)|;u*t&T<lSykH&SOfOlva5>p2jw9q9%*tGh%YuPq9ue-KA_5t$C?ToGGI7FdH&OE|*gkO;n@-Vs_A<G*CFWlF8|%>CnwYS(_5wFpy<Zu|gWXbZc#*j!u;3&PqehvFLM}I4W^wh%@0S!c5Ui=g|SVT)3#Iihimt*eW-v$ztCY;`i-^vaYESyQof&OvF6RLq8&>nk&P(=qqC{bm#J)i&64Ie^UNS=jd^zdWa7`{*}A@{bKB2Dc?GNyA#j7cb8z-$#^*LoF$5h_Y)fzLRgCSZ3%CWy#b@VsMOa8I-3Ci005Iv02m-B6-ngrU^I+!D9!W(B*KUk%uhw+NF`20JO)_?8U=`m3;+QD00{t))7gW6HJ>2;`WR!3`IlM~66z(sYM%-KlN$dy#DulV3BVc25!n|Bvef*5-%|5s+?XH7HnP^(O4eC^i_{9YucV|v_%Lk^$~A%gENrHk#DSiAWl}7-i!sk>Lm7@lk&?H${My&>{8LHpcB50OUbfmXl<3`e^`eIJ>VGBo;t`8(T<u~!kt^>>5)hpVuBy!N#LK51+VSR9jHiS>ALK0bb}rQdGZ2@Nda0@WH!-cI`o`f;m<l<i^j=f#IC72|M>$6cthA|YVz6O6z=I{jbMU=Ks;-APnksp-&k?UFpsR;dVZAsNXtV)HHq8*$2mOA_u|1ueS|8oif58)nHVf!}Im^=XuMLr_b$IZ`{RB2xUwhgre1T#C@ncbE+le3+9docfx$CA%@S*;f;P^<}qUp6t5znF77_dapwlMBm?b1YedEi5$o4=2q#wrqx4g(xZ)R%{rzhn<r(6taLP%t@F<LH;M01>-&qH~75xHm@^MePMvc&KL=-y(>S;eARActmJv6oIFhtQmO1;V1OavEpt6)KRPfZ=xD4e|}1FJ5WH7^G?5+Mr=;keJmamE+!1#RdwnLEex%8lQshnLPXx!g8vpPw$dE6jU@VWdmUqZF9>TXu3LOBQF+`}qG@I=<-oAkg0cZ(ocgDvx~bR1>pvTQYuGD2d(A<pfdQ8*PeZ|UkelpK64C?Z#FTfgs;u?hirejd@>*!#4aOkA%aOev9tfkW63=rYo{4`BQ7V51J!?ju_|Ue5CpecR(7COyPCUMEODmKGR3L=}o%*Z<*@qE@b>a32bka3ixl^X2h#}{GqjIwfi|hNn;pQiBr}B7^*%xFsH4J-=@Q$*NrK0{(+q&akd@yw1v0^1c9I_BBJ;F}cI#;M6+@7ghC411rY~jHtRqX)GH-1=wgV>?<g%j+QTE?wNb~lSPf~4N6*8F!bLW^hTc&cOKq%cD0)aXRAd~V0vq`Vl0h4{=?5jPbHSEiAhn{2^opkscBOG--YfrSp01)_Hg@p&`6%RQ0$R7Xq6w!$VmL$=g~vx@1y-ey=xh552o+(oB}sLhUCRSl@;Zp9-Z_wl1f<=B!=u5dD&Q&+p$KX$Z-$-9~_t|$ZtT(6${ctS1oppK(51Ig^fd)0t{Kj=h)ie?t^F?Pc}-$?2?nzR$fB_iXZuln#{>Ql~Dq~0HvG{2C;n`%5l{P(}^2i4K)L-dg5JA=Ys9|5QGz}?4eFMP_<r9{%MJpAjJ(^1??g>%84zJ^6N=$-UNb4I{!{!7oJU71ZCT{`50E23B*{GuZN&mfWzuf)WUcuzBiZ&GTjq#rVkj6XlA%V3v9MX5Z;+AJp}Qn#}+KxIIMuTqGozz9+5;t3OW3o_=fEYIVoD?lPveXL4U{6C@d6#?<WpfJ5xS@dS(X=iC`+DHGA8)jxK;(f0&@cTKqf~3nh7Ai>c!x{l^6ePPVpE4Yda*$FNC1<Hvy*~S(!L^bXM6kWPM{Tj6SR+>OQ_a}XEc8d*Y(IRwj%>SEzDSXT{r|=JmJc{=alW6fIJM6#Il~Qo6py}84!Bjo$^zenb<FjnHs@7#c{{ZsJ$-xv(#PC0dkt(%F*8MBbOBMU456EOm^FRVOc>TQ(XP4+{@9kIInV-POKQx^Qapp5iIBOaGxXpuaUoBQ5wlOTvOn_KYm4gG>Gw@N=V2ONZe*I1Jy56h&SW-6HTL5L6#w)8B12i|vT=PMIDSW9HU-tnP*P9FJvlx05Y{H3?psPovRoGBC7|W^)u9)O28bwRxc&GS;S?8A@)ckCvw}PIiZn@x%6zS)%wlv4Z}_3s<t&@cHc^TPX8G`Y204Tc$Eb5y@bw5B=J~`ofcEFNj?ITpKML$ciIb%uk|(Akv@f}~>r4FJ2_fN^6|A8|_|%jO5?c;$(_HRIm69-CUsYh$j~bZ~tl_(tJ{{}1Ae6Rf>B=@Cdq6Z;*HDDsh%eJ<z$&H*GSs<|(hAb4NY)0RQ_GpgjX()iZjxD?k+ORkw)h7pl5M5$mOp`E=+vU<z$^VbfxmJhDnaIr?0^}acJ$`)!#M`<i0Io^hi?F@@gI4`@01awq6@UBJ-OkMD3Egn$Hisjw}RDoTRRiW_I~<{5Io<4C~BEW*lMiIV-l+VP#^;whgj`zI+w=VUvFdFtCR2I4sI!g29&$dt$d)7v=T3ta<XExC=7XH4pG>XP8zs}17+NaVix5N@Dn|yj$-@)n4f0Eu|=63ua3lv2nWN#ywuCK8#$k)fDxl~56?$F$Ei;)G3ff-8p9V#&56&wxsz&&j>2Wb=dTfTz+R-#3Z8SlrIfoT@tYC(=Yv)6ON=sMm330Vc8$-yauydgT?wFVWwQXH=jk>@s%t=+A4`L^SzFK5?sxAyAiz3Pkg{cN?m2pynVmvh>yeIL3>swC&w%H>Gv`jw?7_28&BwoNK#92-v}tV4QqUKTV&QkSUEep?<B=d@T%YqWQVmn(oVqprOtl=}@woG063fM1unJ6K>w^UmZ7wEhm^&e`YY8OA@-tJge+RbFGCFyf_2aE>@u}u)V|<emU5_7nIRVFxX<aW+00i)F0z%q)E`?Y)tpNnx;z1fY>`d?={r;}BGsqQsXd#$<w4K}%53w=8(rnvUC{+PNR%AN{iErIWDvPc55yzI~?WDV3crDwHV3yzl%3$X2BwggI->72!W@?ummt6pB08_+*!Hi;#;D1$Sz_C!N>Fd0z13TAicgO@7J~*;>Zm(u3#^4G&{fj*jh&ezpgGvc++{Syjwr>+Oa9i(kyg@}PEgttToTQoOiA8Kzva4@9vF&o^;nj%qbc2ar9W`?5zaC4qIcD&=ylq`ULuX~sGYuo<mSQ8eTPTuR1t`F<OkZE+iA(Pj$6_~Y8Q;JPK7G-~KI=6WmT$vqeT^Nwtnfbs8|(gz$p2(<1$~m)xAbV()?;Ak<pAR8ftczh4T(ADZGJJKM4EIRCU}R^k;8y2Wo_pW_h{4q6Us4kGQp)t{o5NgL73EhYNwYAOcC%5B%%nJ;=#SPaIBE^OvN7ovf5Ccs7XI*UiIP@_kvd)=quu+ucm!&?`cK3kPxO`KKPb7gF~wxtOWbSti9$-uTdV}@qPAd6YxrJEp7fDL+3fa1=rbnwltQB2EXSY6a~=)FLV^_IC#d7^p`A^O4(rQ$sI#)15;!LaS%h9GOeQIWx_)FW`OVPS*uEHj$Ikw=E2Q;8CPglitO}9OqMa`hzImfRc)F=5-S)1Yj(4+_U5IJ`P@p(6IyK5%a8bRS1%4>EuVAEDS_gA$?bfh&rQ1Errs&N^M_?r(E}xR?+XfM5Prk6IVL2wS(snw@Z>2OO$R-i*U&`RDr?(Y>scXitg)l;{AVkIP%%9`pwL`Z#D9*+TSOB`3`r*D2=q;vAh0$H#on2vE%~E&V<J80Wi4BixQd;6;%tWFOGS6xqcokAEe*)cK+p^O1}Bqc!zyeywWQ|SSd&omKT~bXIArmTLKWhLI)JhFZD*OWY_R+}6wpZLJP@e2E&!jUfpjjXJtHc0?4)bF+2$kjM46E5YzH%w<Lo=}@Z7hOK2zAgP(}gMpxd2+$Ea{#f<QzX^eR4@NY3DA<(n4RK7&s2ra`y;+$9&|me+$i9|JcyY}uz{TEx4N&G``}6{qzrmBneE6}iYP>1ms6^e~ET^>Sil(HK~z%lj>@CD^yT=o!0MLNkN%=w5c4M$WLfJkx`GeO8)G49CkyIX7kery{;IxDXDu{klO%eAN!n-dH9@UfyC`{fF*Rk?*{UJZV%}3wz#DbBdBBSE04KdmZVeY;*1R`A#~&z0GhRH<!|6t2^T`bJB@Pd+@cp`QSnH#eL0FH~e~kaEC)Q1c6%(QRWhXlZPJR>_WTSOn!-$&-gaHuju|pv&z%SwyCGFcR5lmL3h-|Dv?s#KwC8_+|z)g#HrIt?}Vm@nt3sih3N=y-C&-XLih)k0WIo`l<mBuNJ%&8K&JT+>{@d_%WIjzgj1t&KJ4Y*HVTsLtr3a_?%fsplOYa&c*zY4jd^*Fby+l@GxfjWYBv?tp*r-Wd6j0{H;hqN$?bY8{hX(XQuT420=nZ!TQ+JB%yp&`_|UG;K*b9l39tO;*!__!94r=-la+so>b}N#Zg6QH4ejQb1wPb;nSZPgo#?uxFKP?Rxe0cj^e!aTx+pC|dgo7<;oDB;$Fzfm@X05J3s&ZC!4l$NGEM$L1|%&s2opfAb^IR!$<{hml{#!ANy@hbHv`vXc2m#Dn<`-6E)fey&#{qJd<QqJ_m^-Ah28pQQHl=)dD1ro-6J9qSw<uL6r@t(^~ZbtbnZp47|K34%kpc<&T4}zYL!VcCAnaJHv>fhB=_!D<t(c3zd^2aok%u>*jo=>x?#)O342IuEZTSICe9U@M7Z*@NcqqcgnWSjuBq<gNu5T5LO#QBqCs@$y*00}wjHyIkF>e`uZSt375mx{?!wW*FARDQLp2jj`5^G1QdeEO8OH<tWWZM~P@(y5t!2|PufuJ`LY8GPF;%t44{vJa1&Nna+7rcidni%Zmasd}(6@ZCl4d@k>=jBs@O>k4^2WV>HnAYoUb%gJNP&<Qpe}iL4jo62(8Y#e00(Wif-|x)qqJVlurFO*4Yda=5{7cb!Wml5zig>B^`<-jezm;?_(yncbJ1biKNBRofOS~D|JOnLO07~^YhC){Ter0~k}VoD5?EbOirr3(zEH8XjL9o3c6w3D#u634EMgdB{yW_|cT)wc-p?Hh7r{iw46S4=9d4FQ5sZc#4Eq-teZv7_<yfnf6Cb*z;uZ@nnG&}ZyzH9k#RVUUEoU3?#C$J25y01&zIN5>sKK9(33JfU?PP*mH0<pj32dSa&H0DT{CrGgs^FPWb(qMLZicg>zm%W%uGyj<-qu07)oQawy7&Np=?!zjly+KlRk@o(iEdBA$yIry&-i=xw<S_WZk(e#9w;8ELTB$Z&B$Jb{s2Ypx1FZB8}H1WIMCpqLutPbM7P@<dV@Zud78GT%5#m%x06&(te-0PKRez+3k%fj(}&LS5<dfX|J*Td*LJVvca9OZ-2dJ4zP&OwFZfrn38*)To^)X|F2;bvjJ>(lYIAqf59AHhCzewkWEj;mbzz4xf9W%n;cz{dK>d>@I~DP^MovfH{&2&8>4j`>|A2z%U#}>*Iab8Eg3<9@R{xy_8r&0N)Uz;d$#Z&LR~smh<2212J`;EGB=~8^jtvoYTJ9P``2YLz7jW*JEui0Yi_x-U|9i~WLJ2{ij4;=OdqVX#QXKTaTS!iO66!D*eYL2?8ao}Bi;5$OCu*oy1}N4;t9vWjHt{)JRR=r*2Q?#T1h!i&J0o&V&6eHJE4G}6mL@CfpH5xmy*1!JLZu4v{Y&r(XZVb`7ZZmXXNAE!uiH!k-yRpen_@6#Y$D%>S7=y(uI0dJ&%}^exS9bm;(=X4|Ll4aAjMSG?8nP-@^BhC^bz#%d^bWvB?lJ7QCr~$dW`wARL<b&Z4>Yyw0IKW@<7hTmBej*Sq5iYY8dKrsOeZaH8kiUFGmQ7YO8D~8)gp7hJ^F|w=!Zk>3Z@py|vd>0<(%j`(E+iN0#b{&FB*Njb(`N+D50j6CF&_ug~Dfh5-_pOVs;5*lsF!dEi4X-MdUeP))fK)@$5Ou#5^B8M*9<L65Bq688Zj6MEtRj<@MbsDf`MpO>UNBWmn9ttmbNs7K?Q-=*_2Q)nk3PoK3iCtj%T3~_zazC&}f-eYaWSK$srj*R_06L2C9oU^B`TvfLQF<Zg}{1Y|8p%J~qAUX2Ug$$n$z;rhCmu%4jJ#9RX>0)j&?rX{>KMpXXd5Nbt-duX!iHNfK5mhsS*au$7O_ul|_^B|bzU1s3%Yfgc_|udpC4q{yC{fk5EqR;_$!SOhN#(us;dg7oE_9M@2O27%q%oOBlGRU*FiAAw9hmYT-3w78nNlzpKm)w{9~;Fl4hC@CKg`^QRk6rNz$sf%6PPUG!A$<u*p<J1xSZTpNPl}%9^Yn@@KZx>^O|vW=zW6tnk_ONA9nS(nJwt=YFZtP2f0Y3E-Thc<!G|A79NTnf{fdzjN58u`FQm8tM|^0n@G#RKIsJz=zkvjkO%}0v2z>$DNvnndG|oFLx5jb*`lDNwqYhgL+6{n>vX<Oh&6<1{j(*ctM!<Yq%PX1S8`|yMch0y9WlF^9fLtyRI)DbP1%~lAgW4U1@`C>JY6tZ7^O*{u*$j<*UH{6NaE}Iy_U40OM+AxZ@YdxG~?(KbO0}g2F$rJRl@`UKYzjjD17T^BrBe>TTPQ1^RCn0jmuWh0Q0hH68D>ED2DM(bZz2yRk)k|2e-zlD0&86>h9(iIrY}R8g6?iyM6rNt*)?XI8{lZQe)^r5a)QbO%#b@wJ?2M77=wiOx+ctxQecpMq>(oa{V-v+t%`f2ZyanV$kstE{Ztxa~yFzR70M8<`)q?%0Dl+-f^P5_HvmDYV;pEcP#9Ji|p|bery+s=bzmY%WLsl&ae_5J|*Y-fd>7CzWHL1YxDJ!W>@zD2U-~e1L4q$A#15ub+mo0Bn+wtYM2D?s-jBMDIC-|#-sA_;*Wc~%GXcCjWE;jDp~T430%03ol?$5T)|_q6lR}eFWX8DV_S((#(Mfay^NeDHGpXH!L&7~;S*^%L*{<=Ao{in3ZydhLxb?qh~REa((J;hNWc_llnS#Q6eVXWI3Jw(+3OC1i$$B1N2n$-u+V{l3sI<MasR0ofB4W-ik0fhA@9Ngc^UP=EjxnLpCS^cK$GA~kOW3CjdrS)^7I~2u5n#Fjj{#O4r!xAO)k_eCb>XHWT<pLjnIWEg+95Nk2s<@vG;_#&bqTcG3PvrG_MZWoR;+0Wa`omcDSKZg;z&8mb80A;i^q%HOGQK3oL<6Pn}4_vCa2n+CB8Z{lkr~rtxXOn*4(0O$1)g))a)Kyhf1e>`4)>u4(a9VmOl^rcYM|{*Cq0Y~ml^EC{7QGXKt4a;WT-)0K;n$)rQT7YU=t1NMG>ZES&U>{o7|rcwuz*>f!cb?BGz0th?zG_X-4H0vaCCa8S9GE~g%NV`ILPso(kh{_*<9yE8iFuHtvf81M`tW31lWQbiP2LY{B`9V2Qc<`?Lms1Rwmr%)g6pB{qm{91VT$>mHc~SdtZFKf^s=LtBsd;0eH4c_lT^We9t{p<C1<7=Rwj8=gHVt`MBqRS{|8>qK6~iHW`>2<o0y_Mv5FHrpkypclj8$g|J2dEVHmCO=T}SLI<L;`pa?c<Jccg2_?FMVDz@xD(hx(pgfd4oA2^0{Yu?M*HWrjR~idvSkmTvP`-=+ftabj>+L_Lc`QK2-H!V~!>s-l|b!Du~pOeeGEY}6DJ9x0Nwv5}xQVmo#RUqT*xoG{UD(gi)K;J#r8D_P^!@8)t>D8yWkJ2XFsCoC@amlErhOx8#Eb2buMe&9xAP$RY}va2q+80*REXHv<#H@h0y#db6MB54YSaSTa3T8^Qqe&S(~{Sa{^+m*B86z1l!JIiLgV<M4NPgI!B>r?;JHGOV3m)pgt72TH-`5b|E6*l{|K}zR7%Lffzg2;eFXXsLF32pPAnXga+#$(<WGkLmAyW$v)itBU}-pwa$&vX><o*B*n4z{GG*#hpF{0Pr9p=Gdmj7gz7WBZ*!8sXVII8XK>3L`NpV)Z3KZ@WHo(`2x=-K!}J1lHpmpY0zz2IMj^_@uX!4XSA!s!X^CsK|py!*3m&ztDyLf=3Rbc-Fy5d87o`v?eJXvHqsd3t&e|QrZ152VgGBzDl~~zulluFGDzcNp;Hod~%tX-4atULVa}oVfGZG;q@8mJujy^A+Ai-%bPVS9@pRwSv)cy9D^bURl(_5BmK0M-*YGzMw*81dW#6JC|Qx87J55s#^fz93Ye^1(zea)z9vfY&F^f-B*@rAj~s%~_(fR|!ES9g5mY&3{Y(l0k7SpylTge;c2Ka<d%A@XV<x;x=#DBYo7x$5NHq%O!v*<p{P~W{+OS08aY9KVPTLaaKfGs#cyEWg9<?SsLcZ}JwXz?u^3+K-@{rEvPO1vMpQzS;@@G$a@R-rQ$nBLqx;Ydoc7a`nPRm(hziV!)wa04}3<Hi{-R$zxttYH1e}@zyl}JV?LFei-XvNPXO_D%TsG`_VXl42Jl^})DFH3DNhlVUPmDo&+;L(u&9^Fv^&?02Yr8Qgc05YnV8xaWf;<doz_A}${ylK~zw_rrksI{g^93SSsJ|RLeHc3ob58tEN+v4RTnT3(BR-8OhLOWs&wC%zsCl_?;;7|zsjXB9dQf$zX72!V+7zl5!GXi@H?o$fDnV^@YQS<GbKY0sOy)m7U<uy<2%wH&aEKMTe<RU^wH>31TN#Fd_ka@WDM1iMe{9o^q9qyD;Uu3Z*t=Gi8Xw^6bl*}#!%?WvtP412nm+^<1bDM9Mz~US<FXIiz{A$r_dG7Mv{j@q{`A$A-AKkT_%?=8dH`1H*QwZX`+#9QVr-(>?rD@KCQZthzFa?1rg2hpOa13QFy_Ui{P9pcia=4p($!Jsgp6nvbuHm(j=WHC(AQRzP;w~TKe~@bzVkXVx#j#k7ppjU+XURlK8>ZK2=Ci6mD}(P{6%LFhNo#4qU)g>MCPq1aL{{Gd9nboGk6k}fuIXHEiGyj=7*r055R3=ZWUb*=D4Z5AF3GU&Dm0q(X7f9iCis7`1g3y*Fxf&#H6hg#>?&v{Bs?2;#a%%e6^otN*W$!Lfj8nu%jW5jM1AUHX=*VYUIQU^DC*e;Wv|w=_bCbt9ytl-ebta&1BNT(Nar4#lg4RV7^YGTW?NrnUdxO$>yBZNQcO5hD-zD-_m-s)RX%lb&7nIh{ce~txd2Lqh2>XJdP3|J2KfoWFV-z|UkvPggatQ%VU6}eo|hi;<3^{Nm+_f=UBm~l<$CdSz$1>`V^>WZSQfNq^VCBjp{pufZeK9<dbUQ@$2lvlPR_|Sm@*1Ta3ADs-aOQ-wcbiF0?YgATyeU$NqvjsJl|9@)6esBA{82*8VrE6Bcv0}3_p)s4vT)`(q7?{M`<dry0ph74k|NSe$EOj=uq60*>RRdlLRW~SQuP8i_Fqm@83dx2y@$xhucR=B06b`0%#3VTOyi3=#s0*7{9=WIed3iCF|eLt(GObj297L(QCn}v>Ah74IH~>Bt&M8QZ-g8+Z*BzQI70{cUwSaJMhb?M>1jaA@gHSPrt0JqxLi+(QxbHguegr=R?F9WZw0<`D=4@f*TY<P6bTo%B;X2^O-I&X+=&ucKMid9D0KQpN&TI98SiZ*0r>n*;2BMR<nZBQEto$A*MNH%$5Dpw96p<<4OV9VJqgfFgntEGL^O7ePQ;5>E{|QD+J+d8d>A*BfJY>dY?KUj&zm-oXtojjBpOAo>nde@hHLq2%$@`gm+zPUNLpwJS()I0SIqME8HYi;4;s5?^V{=W+4F-8MLeSVvRo!o7ft5VE3U&Rb2o~9lyJymTBRiMl<@%Q1Ma<EAuH=N+sH%{h-0S`FAUXF;xlZ{76mmqRgO@<%UDo1LSRxCb_?{+%ZqhHvrp0o|gepStCdNM#>frXY5j@Nu;WL9Z~f#gnuy7ND(5wjuAB%B?HoX#nZ*unFQ3%ha!cS;D<XSpMsd+(i7wwtJHjLCubs!BAn!28PgqNf3z_sV)P+_KoxNaj7_;1Mk5^S{_C@<D&4oxM@%>hNl}Xx8}7l{a?3EO4sG_T@B@L7jLG)VZ6+ZCb%r4Ca7~$!WznYZWbZ!qS)U;>uHYNqVz5d0@Q9YyG`J9G-G@%r(MlzFIqqy?djW6l*H4gI8iN5Mj1}~AAm(paE>d7s%`}=vv1kaR8v=YhFGN-}|H6P#0VG7BKFxv$|Gu?HF78Z!5juL54#nDv9Q5m`xpIvq%F9q-TDO_0MX$}B*b4i)fNOqwlsH+o+Ke=%xIUoaHWv7aPVTlS?Uf4pLLlAm*wGe=4l%i%5N-XXUC>gi4VDqGzCaHm>*&gCnkU6BC_|G&6A&GHUJ0`0w$qEz9(CLJD`VDV6ITO50JjeVM!e*0w@vo&E;)+t;{`m^c0(1lu}3S~G4zx#!TCpHj3S%V$7EHxDZH~Ba+|HrBSUwCuFqT|=-5d9*s<p=Bb5%MW+^5z65sU6bxs4T+NdK0TT<QtIO+M_DzTy{=?E?DI6CZyb%$LtEN5>gqj0DTN+*L8|He`hK374KW*F6LYOkqYW3?l-79&r)-OLC%%!HHUa0!`o^6sD=gR<LEhvGgb8?wiF)Z9~lc9`ZOR8n)kW>flQ#V1ELw>wkfE~Gj`5iA+(YVraPxl7Q31x6Xx%Gy=d@NuC`g&MV?MZ;v}Sc^bmZCry|Qg|urlmd6R$^f*pZem+9Uk9gP4$y-foYK-4_YNp3+SQGnzR|~uB>~U{bfu|Le`Abj-+qheG&jh3)Sx@3K^=8Uz@_)Ctkl<<ELte4dW6h2p2Vtwwzr@xNI`wYK_L_i=x}$<=~iB5D4d~2Qwn!_T{6KOmB#egK*#pR!lEPnh210$t%Pc=JUEn5qPfc8<|&-`!eSGS2mUz9*Eb!0R~&6S5J12~8LqMUI89M<f**32)b?X!=IUx8g2FS8fpJWStYSr#z?%pf>}!COZ_d}@Jx#b)m>GB!4I~nQ>duZyI?KVz6IvuLHV|G9kG<Iu+zY)Sp$7p+E9wC&iti$!0l+?7?Fp6N=;~i|PYEOxhowDs@~Y9-r{%X9lE`AKUx4ZMY;&yO$y&347!Vcz%O~3s+z)e%CM%xVn7P?l*Ea~(G^{P@Y?8<Xqu4W5zGW0#PIT8rxz05nhwY00fJ+r(hBA++G7m`Od|6-l)xCxEIpl#cFg*B19Nc`?S{t?4$`)1YhjWmsh4aYXF<7k0Xhr4I`BqHwEPf{k51N0u<Otwoa&>RfWy&5BeCy$O1%b+~(yAcllOQ(1Xs(aqdI^fp@i!AHoX~UQaQrzqg(cL)4b?t3iHkHkQ=mVVOD4H2z8MJ}67r3$a?N?Og0&&ou>%U2bQ!-BKAJDI;aF{=V5BpglQ#J=!cogY_ou-vei#)m9f{_hj&@ondsyEPnC38F-*{<^fL40R{m1WgTbq5rpr4(!_tMAfWlTW}JyekQEa0XaDujS&`L^P0g0MAFl{?+1D8;dWZh25?&;8S_R75lC)T_O2)K8smq1N=*v(0l9_YTs6!xvu))SU%b1hrqQl;kflSkDvWeo1Puu2V5W{nLwmOF)&lZK|_42o~3v8o|8AbaVd)0N3~7;Vl*A@&c-u2_*Ncw(Wxe5ES>!I<B{8FH%5rMwvDr3S&9#tWPF8Cu(wq(QPvhQGyE*jW5|9>6>gE8-U${Zm9+m{VwX<HFM$IuFPnhayFWP%VZ-4q8~oL+gnsQz3{67*&U10A)6WlPkCewnIAURI1y$8K+H*{^zF7mKo~|=X~@fK>>ea>93mC?d7bRG5LfUUOf%-TO`JTq^}QDAY>I5esC}0J*bLN{H21Jo5ejnoH7kKMnM-_GFoa0zOeS9vh$5JGfuJ8Mf<ju0^YSFU^wkh6kVNBY64-46!pt5ab_T#zu2r4N#ukPxjw7EH1CCESgxj>a`MJ6<g}&@L!P=nUEX(Ghh<lMK@u&i^Al5Qq2#z;sfniJt<wV+!N*GJ#7vZG~4RGKzxl2xHzm9o2?FQ2gNSC}%Q+dIirpXHo{V`u;Tll7rFHN&pnKw%achJlTb(@mv)|!t<rRMWLBu^u7{RbAemPh=VD)kmQJ!TYdA%%;U>pro6<w~F7_BgNL&rHS=<zBWlEC#K-((ItV?h^(synzE`4P#PkhdC#OZc{Rz0y&OLZ_~12P5^KoQiIC@Y(HU$UOMGjL5W~=w4>>Kpr;-i77ljCH&f-oqq>R?&{i32IGD{YV2r1TJvY;a6ftQW(STTF_0Fj&X%K^<vd+}s*j}5}<^-8rCb!hk2coJ6cb&LdP?adf;v5CB{&F_llTUv1uVKQiV|6sFD$<ynFVQ$cW(oX~%t)4H1YE@yD>eHhCjvGVVWvS}&HkJ-OnjI9`=7}Wv3quGP?n%kTbgK;dG5jW2!}SQgY?jixy0eZdIbkAMN>&@{VFGqopVQuT!GCJ!v`ZzSapxWFCK9#>758dCnUB}tZ<K(=|Qr+FL2G!EYy%<KY_q$R|PX8xR3x8p4Lj?T#5uApVY@aG-cI}DM!wY0bnfcyxpt_RnC)c_DY<bkBCTBG=IO3Zq=~`+pVfqrH}j=qW0p|1QaB6HJD^Z=z83-d^R1nOx!U<lT{Zgm0}=hSG&53p({o@<H!lYT#+QgePk3Qdq+s>99iaU%LYqe&rzID$bHi*Scj#o+)tcE)7qr0wYos(KJ1wyqetg%%{{Kg(E8i7l|~y$BKCJrg2W?o*Ucbs0EDYK2o=f;#0=O<9nJ9V-1L4vKV49CI+AE}JM~T}|K0=wAm*O;7zZTf(53(Gh`SzIJ#sY**f47%O&M@f!LApA+-9sEE~m0`IVA%hozF#AMfV<H2?IG3R_Jjt7(y`(o?och2o`yWmk|q$boWd+Lpkob5yhtmh;<T9iYB6jG$2SydG&S;z%z-sX7xlWE5JyQt+W%LOiwJtrLSh<Q@pFwHz8mGG5Py@D}y2r_*uo{d{9=w{Nm=Jm?{+`=fB@4JbE6!=VFLXl$a#e6N#a-h}<paq^@erzhP3P)|n#ca;la;H>jlSv`tEZQ8|0Ilfq#FXR?z&8v64^o=QHocowAZ*?;iu`K`tcUEoUQT>4YqLq2$INYN!LInZU@E6X+luKx<tetSVh$<OF9H#WJhNFay=pfSj2qz-lVy!`f|q(75y6-L`ZWDL7x%we~xt)>bDY~|j@M<EM&;!RR)L>9%nbEQ%&mS@!jB0n)KS#_YhHg4_8>htJ3j*Zp%g6PW!@1a;<6IL;QAXg;6ZrKQKP)C#+M8;+?#K_ORr!d@o^jY)dlZLMjqN{L*s%85%xQAaY0ed8nK`)&J3a3L!3&D)K*w=TC=7><Ug#zF$A%Ye_5d~!j*vCN*U%@LyhkIHgdOo?}@rCCG4dE~UH%tT|CKMdzra><-254;d12%Q~%TN-Dop%A`n}psFn^PsnoKU`ds(FYj&mhot;m%GP1*4Vdzd*as&UL(y9FLz~BdD~2H&kX;LJ-_Yb8Uvh=38|dX+;}~|C78c1`JFCHM-1}ryMQ#>FQ#b)_Oj3r2!oK2S#3DMtZn10pGZ3__H@IfixjUd{_uIyv;`HB-}>|eo4-J9~G)3Rr&BK!wlSf2a}N_5Kt;1hNpJGl4#6A*o2y|BBWhh?!{q-D41RA^~JW5xX;tm+!FNkC6cyRsVu+lSB<fdx<mV%Hf^6X3HWgflApiOnBRQia_V-@je^ngH?hn04JnmI&_^K)*vJuOR3!rX>ZS)v7Uq07SpmVPl7V5pU=I$&eA^x0p{Qv2j3zzMU9MN378xSNl;XEb=xi)}bkS00Kt;Zk77Pl2NW}|omy$emY=PkDjK;D&b`aumnTR&hSfN}E;!6P?N5(V|uS7@!9h-oSan_n}00Y>0gXWM5g+m0}#Z?pVC>mgeL<UF?!J9B94kJm~2{i|sqN_pX^vsEM@wD2=!qBt$h=ZvJ<~C_6n><{Md}bHr;LJ`6h6Gs=F7{j*gIu%4!K1*1FYOQO4a7D}@EwPZ4-W%I`WfV1u_bK9&4=@Yu(Yo-+Th8vBWK=VyEqpA2Su@wJ)n?K%&I!we2^Rz>Yyk9k%#jEh8mYn#v)4xy_ep!xqprcha@uE<{yWPkXUW3AmKheD@RPnkZFT$iTnx!H(HJUqlJT$#Z@bFlC9(iRo%^^WTEZupqp=~f2Bvs1>@!D3@X48bUljEfV>!5Lp@#k?&|&k2iDo4c#(^&0RWz#ZPO6^SM#*uJPIw80|qf5lrCbIC|AjDOZR&kr2U=^khdu3yocu5V?Nbe9JA8CGj+RRI^?U~Sn1)lzK>3jKcsq9jO4hEP8j)=zZ9DBGzjRR`b%T^@H&*~*|^i2`kl?F+Apel<5;%{Y5;lUT3l`dR&ODNU&bc9S6Jy=<YRQ^g69X&0YXYLH5|hoda;`9LhipaXpo@-TM;4#wbT@5EOwCIB{^!;ahYX7nLKran?bTY<9qt%`l=x)obDW9P@2**0wloArieXf^odcO&T;w`1H(&P42U5C{aX+uD~pGrv|-1>za)}rB345VmatB=MOx_W1YB<aw#YFc)eOL?nLra+R?L-?3YbHrb42Q~vy2C){{CCHPG`Q_(K*iO%XQ%#9+K+M(l+4u$V2uTnXEG<q&N9($=rasyRKng(Y=OJpFwowS}=eQHlvQexAAPmCQ})nKmwJnTt*Xd&$U`fSXHf8Aq&m*j6ko=r~r*3CM`IP6V;QRr9Un@V4uSq^s&j<w#zP~>tc#B4+?~@Q9NND8#6nRjaDHefnzA6zL3ZVPnF4317?B%LLzR1`Uo`wD$S`3B(G{x#rhTi5T?CGa9mTuf3+pdG~g26D>g$3oa=~I1J-SxjFun<4<M)8hmIeHaDxDF%15fVc)qO;B@0#OOT?BsV2;AZmb!^#;Sd*Re<&z;BL#RHsU4;`K7B110}6$BGTn~@=L@4@`ANuFGrc2N&@_}EF^gfreAPBZ;gl4J%r9l4sAGmM44h!q0f1rKd$(j^YHWNpw1bh;c?+T$cU6REHYS>p{*q^Axl-B3A%*OMn5xsc?9ypHKqk^iVsoi|7ZO%FW+v+z3PK>o)&lmsaAt?74tdlA3k#l!$skQ^LhJG1vJP+HWY2*{ozMuDsFY!VF9zg0n4!2PNz=`+C5o12@KsSBbQ-{JG5yDdb|(&JXFv<@YmtW*nJ2t}SF~s)J^Qg9YFqOu;(%ThG4#kB;wHV>!&MD0b1JEd{JHQ6LOiI#aq>yfFg~*Tl$f5&>Ox;@^E~+ePYp|J#dz8BLMm4nMi0SE;&Y871`Tfk?N42Z**^1Vn&F@uI&!aExH(neYT6c(ob4xFgok1=OaO-=N_)&XA&`VT&kXn+@xA3zHt5u&S|G<0i#X~c?0m!V99ym-$Ky>(wzd~zp^+G-qo0mEZz%)nsNej9oHMmOeTwL}i%%^5#{CH<I4a8P$@pBhP#qo~0b92ej{Q{s#u9Xq3M_nm01VuYjNys*ArWS8R6Gk|HiLH1(1a!R9Jd$M<gLSL;dpFqRZOxdr7?qSmYr#Ph&t>zEL+=t^+&(pz+?s)Cy>6-3c!T`2^H%RPyvcCN9+t))lMtwepe2NJ=avC(kwGjq(eQEg$bFA3vyIgP?>=dCQVd3bud->A$<*`Ks0DA0+hLmI5bASS!pS#6p!TdgjcxN6ScgXTEl1^wn>;0aKqAhx$JiYBa>A!<svNCCP_Udyuc0j=~GOr{P?FGjXN!D{9mHWzX^4!5V$V2al~GyY(#AazO58&g8pqqNKOK=v6FFm#HE;N7vJ2Zo|^pu6aly*GC08e2*3-*{)`~f*q6bS2Zo^kYa|6kK05pp2K3twp=Zv7sFkxGNZ;e5olD6d#BWvnATQo|vuoZ3?;%)7^hhTuo?>#5f`5lH5s@I$QF=3$@FJMBhpM8G-IIfY)PwWz<5_QqPwl5IYY<f{BdStmxU-d`kektv`ZltA9M_g$!1m7mQPBqlcWi%{fB04n0|0ZmM90{SLKU_&RMdT!fnk<4DD%#ch2!6jW5xSyhxiDymqvVJ^>+=086g%Dr_^>EA#^1W?*0VR(=14PCU3Bk#OK%s8B0rxVAEYBuStl4ftWu}C+|#cj=R6l(;Uh|p-23NXjT9pB>40=ra5C9sZEs8>vwX<7MLpaeL6u`uOZq#<^mA%*fQL>zS2=VTsmP0DfX>hWq$DzvDW@RwQojI84O!xW>@0b?C9$ateAzWMO<vB4I5;0H=>OT+QuJ(TD6pmtyG9?EL}{xNRbf=E_5DQ3JGUzGFqak{)~ojFuN}69f&O|p6jHn4%Bl_HmUXyESX8M_u$aX$O$Cuq{=?>&;{H4FhZQVXg{MQi}X;T0K?IlrwAq!HMn{Gdm2PJl|@2XT<ZBhY+ER^e~zy_t%*R-Yuqk09Ene2Vq4P)o{^AP)4T+1i_~o<jmyuM4LW+O0yQBc#X2Ds7Q71V{Eyy`#5Fj5EQxVKAi#RjA3UId5cIN4E3&#Qs~zYi!~$-CvTkflhzdLRM~u7|Xw~oXfC0Ed*S8;ESQV{=;>fijJSo@{+tL=k-)3uf0UFlC5bv<)xKu(g5|pm8bDceap+^!eR#~HRsuF;DboMXQM@n`fB+ik$&L!O8O3=VUXK0;wHChbnag<%GFE-_yJUT`tH!*NEWDfX3EU(p!g#vKjmc8qn!1KKSOGOz$#yXDYxQrF=`GG|E<zZ2*^K(1|HY(eHfK!f`oTq+ZY}Tt6+l$Zjq;i>1rSkJugx-tZFnqH}?*TLqTngKDux50#6G$eOro`^qi1nZ`Ve&U>QKyl35dSt&76P8yNAnZ<&Bu+1Wq{VfFe0)X(m}nKIbMqCDVHn1A0Ox6k^IdfGBwjzm;h4g1P8IoOHC{rS$+^FD7Xyloq3@G*<Kq9)Ti*PMVC=58VN-8Llag|bXg=Ads~K<!iBMFWWs*CV^pg5SMfCYeK@438?k284%7P!b&efeloK2A2ab+;v+KPhtW)~rHmA6QRqPk=snFW1Pz?v>_BN!q_Aygh!Fr4Mu>jnjBrtqa*_6mXmg5aRViSd9C=7;CX^<sW1ec)2>bG4d;?w8V-%gwja4Ey_>Ik+T>AY4v@q&%*+zZ;D@~5b%KJ0;(45VR3!`7y4@pfvyP6w~B($Xtb$=3_6^Oc9?seYe<+<(NVG)XCn>=gjj0xYBffj!ep4*g`9U<@bGSOna612bQLw)PlroIpvvfk*q^A^f=4k|>+hV3Pqj%-ZvsOX0MqzoCjh%*qZ8z}5lo=exZ#v$@cVpQsQNS3i9I)cm{ULQw@x4;0(t9>fA*dts^H$Gei4XU#$MY)*ZrzD55FPd98u9@V2W#vAv>RyZ}_4*1q_TP2;4^<OcdQYb*#b#vih8<0~`wSMp6iuJ@B+AT)GEl{R#4YwEQ%>a<o)$!IN)^H{D7I*u8+_kVrA$FXlK62lO0O+wIFPRO&(P}yp8`n0o9S?k$#oMCs+3T>o8TMxSa1|zRXxk<C6a(}XiOj0{9Q?dedL8Z^aSh1u1Gunl?1rIMg2XKzjo^cR9rt<;0Q3+N!xQ?S+CG4F$te%y0+5(9$KIhApSCQZmn+8lmv-HEb0aZE5dAcou~R)Tiuxrmr6rqi`}{h4FCs4^VI4utXtoCEvNQZsdTp==P8{3>2Ls%tR!F))Ypq{JaBB>myBU;1SfESvn3yf7rmyCP8E$?3fVw%YKu*SgEdDRm{x3m=0bZh5ADoiSW~8yADtWSdJh$zHSqtOf7)r!b4r=>@nRI-T4amJJn4$PAV;;682>ePbwgI6`&qQP<f3}T#Be@Q-*3T5ppVG5e0WcVnH7j}{Ccof>{lP++7=M}sR7}R9D}*)vO_Vo~_(9AUH@_<GJ$ur}fow||kO1SWi=fm}&mpcGq0xnPl)%23kr6hTZUN$_jz6{R>o;gLRLqd#eA;pne3Y)!-FT-@ie5Krcx6J1o%NOnpPDi(OFIt}2P>3Isn$rn#c{AoufmiQi!%Q6q|xdavqWgkP5*LFQ9gaGzDkU#s$;L?p6hHtm}97WijfEXfV8-R^7-6SnnV8jd{HzaQOC+p7^|EW?TicKSLr<wp<}RYFq226lB~R9Q$djXwk<6ZDzHZ<yRYNdZq!E}x($QDh>|(XZw&GZ=Equ#A!e!s7vb-0<0I(G$qhM0clwFZUEVaUfhlT&Nu<Q70sr+VJs}G_VR|FVIpV-B()5%W?Bya!^i$>B5l4NOSXeQ-N!S&e8j94Q>$mQXz+yazzziiaFd;*L$XX>Wz9DlPTVPWG4F$~LeWa0QKw@=IRVrFE1BXUw_Or6D+IkK0$XM!EO2Pyb{wiGT?&=2P9jZ<^ub%o_N-R8MbKn%7RXz$U7!f{+)c};I9?vrg&^1i~R_+e3>)~fnK~^%QgqRI?xQMO@Kv*S!60K#u4oG>@T84KX0=Du!S;X_0XY1HkOcldv>U>krXzTET@5DER5J2?!9@|DVR8)p_Iv~r7_IU~<v%nNn0Pupfo;|J_PiwA)!w5uqR{T_chb!y^b|$HkX0E7Q2Uq8wa(ml+1@si)I&kFWdZGG9mO<Xy9Z=T`&zr5reQ@NORwC%VQ7rEgjykV|bfZ`eEN}6oFb86{s#_)TOe!_}kDC%VoOMIvQy5E!X!EDA6Fj&ZJI5C|wy{oUf}z5>{l<LpDLy$|2eC%F18RpFx&~MWDN99Au6LM$?o17uo!kGlyPaWp1|<@nI9SSl$wawRyFo%{M&Jl+`rHS~PI?zwaWcE73epIzK^;m_qk<h#8<0U<D{jnyz^d~)ZgB%(x%va*ww~aJnwg@JMjLGfSXNfGyzzC!yn@&in{P)4=}{ZEVF&*azxpo!MqPGkwj^(1piKIxEI(lh_t~HL#n`9@-TN<5!YGLD$lbnKV!zJl_v^5gLEn`6n}dfa=Sp?z^jFk_cf<f#O+x9faz<lCNH!V45kXH?)kty<c1&mgG4&EVCjCmCovO-v%sg4ACXD?PVR-{&WcHYU(Xa6Owj1^sf!XwHjR20WLT<?L@C~E86X89lik>T$F{1WNL9|^sJkxY+{u_iz`V5zA=R%ZSm4OW{2435zOBps}q#rjP90%H^*YNFRs^bYvHM@b3>j-1Rcq73Su%12|u;IebjS_XEIM3DUE_+bg-{UQ)N?Cn72`8WC*6>qA{snh@-y2FsU#40$AWcTaA4RQF1B_Hfe$Sc`Xju68B2n4?A`Ya^+;Q9=X{i!Ij-F03u3e#e8q!DRJsu6??wQ1dY6Px}!SI)N+eA*YpDFv^jrO!a1boA#7%?lO_G-)3i+Wc`?!l<s`G2pgEWm->gPoj-+H0plty{W(nzZmQvllXyH}2okgRcv}yx*6eQ>^uJAYZJ#6Q&$nfkBRU0Kx7NuEQh3yBt#QNG0B@+>%9$P-NQpj7tG@^mr1S|L|^`$(1@4u850jrqj~Z;gTz9iN+`zZ(F32GB+_<N+yPX%}octCw8PMoI?W<5lbors68edG<61Dm;mZM^!=v*LmxqXKV>6khRb91DDRo9ub5v&F?G@Eu$vTCdM4#QUX8@CoJeO{&D<*(r0#+Q^z|p@w!w^Sy3IDHCvxN)lo_dCgd$62aRUlxh%k2+s;~3YK&s+DeNziP>N6cJZC2{BRGF*bf>5f(KW*@7GBmKK{PH3nsAGM<E}PEYC-xIq@pK^yf#GapjY1iYPB1!XiQ$8JCN`IX&hyT)tPxHf!KgC3<INk8`UI6lbf-=sB_H=ANrGCiDOK_fR}`R+9^5U@EAsNeIbKFA=S~6u{>KnmOV1<9>rTTd+tnO&{b@0TaD1XXVn0Cs(sDIyF-d(Ya~o#QDIf*yoO$`?#U;iC-k{Ov#!j+=q%q^r0%;gs=&xb`dnoHtT86o6>{eV=9W1~K3NHZKSKicEiIf|W<lyZ(5C+JlEbvfwmK(^LT+C*zC~h|;rW<E#O;ucc#mJl$sLCZw$BYD5^n<~iLzD=!0Yua6Q#S*Wkm90y+U@LYqpx1Lm^tA0FZvM3-9Qou2F1-xUht>_jeChGF8o;9=6i^UGWKLw*+!}eS{wz0y<3VwsQh`%q-rl`I=cAbf_xxvxY?1tq<^WYVmga%30sU&FEUc$SkdYzDLzpypJ2~`_(s*KVhP@Z6U*yRU0Fx+4+b%)v?U0bv5)Qo-rAF#64z2XEG~6HUIuXxtu++gRdrHzQe(?KBz@|FLLFzP3RWls-DB!CjVHlw6rP1XF--vlU#oOD4Jc4)&V!IqREdHF^9rpHq0<&I!k>b7NT)=cPvLhAH*<horY!%5@x%eoQ7fA0vo~5r5Si??c@G9ga}7JOk8}UQ50Qs9gsc9|y(qg%<_lrW(j;@P|9iW9jbti;qvr$DWJxcPUEYFI&9?8-QGgX7q9e3Rix-{<eve>mNsTXa1~LDKL+PcW<2p2}iu7Z>#>8xrL-wzkIg7x-$@37B+}ltwBJ6AJ6iRIC6K`0UED(UWT(YTYZ)UqR8s6!ph-S?sI4I;SWEqd^hOlq3qFy4IHk|8vSDHH<vCezmKo(5qU6MHP=~y$=ELb*wn&Pp<?R<;rb8@9&_*x}1T+9#WzeTuzQzdRNcR^7~A)?u91Wt*V2^K2}*&@#OS1>CjSM3>%!MN7v<xHJ(gwUuy*3V>gVqLa$qY;=DLyQ|Xbxgpy2G@f7AMC|7(E=y|W*a=Ra>y}u$$%h0kGl2JMF!sf2c$jnMYZ$y16Mz1vZ+`0+j`ZkjfWnN1DLtD81Id;bw`58IESob$6-41F;gDCcdr<p;LX#SHbGK{r;#16zb3ZG91BX*ic^=;-7Fi?iUM{w20W;gg!;bFvXfk?rr-$@cd$fuT~vi;Y6vE$!5BibK*~L^X4~p|%0XR9s-1FmJ1O?Ia0ZmE60-jY7ea%pfAOw*9S8iS*NE_2NRi6EpDdbPA~-G?giicC>ouIi$|9^5{?42&GB_Gs{-+s%g$yBF(17yT)1*3{#gqOaCc=Mcrc7su*M9)+M6{c!EnviCgE){gGg5~1XcwZkv~n%`w_FvH8or>m+sBywbqpfFm{=jcSFQDUVhGSSA$h@OHD_7kKYaTF?VB*&OvnP?+5z@%PD%S0(3Uugf5<vYMCN<xcfa->HGR)b5h3p5i5F=l8pZ!N371fw29byqEf1|`jq%okQnS(DN4Lqmzz>JcsZ<|IeV%OGAmoiZ-8|m=Nfm!Y4iqw3nYIus5`H*!uESr04xUz_al)n-qi9vF8JYCUg#{gbuSQ1?BGM7EHL#>L%VWVOSYwHO6-KePvfXW#;qc>MNT5$eUeIMfVqOQ%XiDtmq+1pMJ+Q=^i7-vtXMXeGYi@!e4$+AqwN(yld2eVG2)sG<N1Yq0MYg0lIky#;k6UKJ(6U8%&5e`9Mg5lGzwhw0Vuf|w2l;{r8$SHBsuEd}&aw)Dp%wl#E#G`&zn)P(^pN2BEcch}-<bo@4Jsc-mZ^cU#%Mxpoa1}%R4ngP^LeGEls>510@^C{wntDr4a6G8`MqOB50H+jz5Oh+hr>`F@PDvl8sGZXY-#P9`LMq79JUp89f`+pkBO6HQ0~iwU`ya{Bc8}RL?|Ou-a5>mw>;Hq@G9AhunyO56w66+6-P{jEd>C!t3v_vY#b=Xl{g6Fp`pI1(l+Ay{#bhDLf1~Q!a$t+Q--L!IO%0HgMx0hqK3EWyGjET@xSiwSb)}^=@Q2VyJHfFUzmBbTkJ&r(ZI6A`CK~~@)`AQS9^m%b@VeI_VR(eME$eln=-hz(s9dO9xstn32MAVA{?Y{4~6W3;vIIeAkjpXDAp>71%Z%AuuKU;2tAj4)~lclQAhZhB1H(<TrL1=pf$LZdU`!Dy|Efhv$q{}<H*vRhE%(9UOuGj(nY;>q>e?9Qob9^opLGg@zN89xaAH^ya7^GHf+H$)Z-iA$+Jh#PQyp$QNwYVhOd$+63f@MJ5C3R9)o^2^3qIVb7KA}xr7mx?^%`2fzdf#kB1V%hhix8d`@;biXT_=9(g6kmBCfI<0d6Pz78u}msVF6P<zD)^J(5_J2N@-W7#ahOJEDWjr%^xxXPn1K}^5(eO<!q9kQC~=fnJ6Snq$4ZCtOuV|7Oa`3e86_;gp;+Pz_akKG?KinAcV{IJS6?=!zCbUgf+SD<M(Y&t@50%4dO#PJ_6f6ZVHnWpzfkNp{AnHz1a-UjO9@`;W>xTt&rJ`P37bE=jB&fDtc=TlvPwk)@_&Wid+=(j-8e7?yb-|QHx9i1YhV%wn1J{1!GywFMtEfzv)DSV2gGYkrA$!i#SRx1^8OLs<sZ+g(i?P1D#WOgx%6^bxPd4L>@)uCGQ$Lrn=4M8+5mBjRm$43{s!|kNiTWOC>5GsvlCE<)}s+?7uQGe;h95XOuXT~QX2n>I5m{N)hXpni+h|?**?Byq<c;*(#f!~7m1g>b6?7i_j6dTMn+C}Xoi^xnI=r5LGor}ZvPjyD38?U~eI~oi}=%K3oNtGU4Kuoj;AyYmqB`P625}2pCG6Oaepym08_Nd<BY$EkjAJm#I3V89Nx8uRhsk&GZ?nj)BiM%Yqa}bdPTOVRLo}T=<ZkB#SL~dRhgOA7n73g80Sg{$k4Pj0Wac*t77ROyFiYE|{myPBCUjxvFK*_mw_9tX2hKRYz|3BZ_d>~BTTM5$x_K2m#@}{I%HvR;MBubc#&mh6!4MAtghFH+!x3~C>1I6L!jXUz1#3iSNs83IbGRZ4h4pcjzLeZ0iG8b-j4kaiMk3y9wv_^gt-12E`C({D~$ofMhEjfeV3^8>Z96^=UT^n>QzP?ZoMdd-C$7V^CgH&rb@C(5Xng!sYsDMz8b-xz(P`o7}>cdn+x*B3943x%~w}7>U!)F!sP=E+FE-wY3bB!@UU1c$f*~8P9i|Gy_4|MII7LqPi`~)Fo=loO(R{>T8I`JDIxkZTd<^0)|nt#k9ZKbTmBuL_506UZ~4}KRPlsKXN1YNRp_R9EJmvUxY{Tcado{ltKZ&(l1^OUefMIDW-n|5b)t#@Z?3LpOb0o9a>^HLDsN&)Q=K|S^uj?0s>`;B)4JCPzt-4yOUf;luhKMPM5aIl(b-@YMWi1ml3uO)q}m?!$~8xA+Mhqvl{@*ujxO_KI%!?CN;rKBP79o`xxM@2ZL;p?Md>4!r?#cyF3h1AgIbB)BGcm{uqhAF8(_mGYT{0im4ckJtkyPUwr3q@Y8-zr!$80Ob>SsujLM%2L<3<5&ASU#0lZ8I;69Uvhdb~74-7-?wWOZ2-655Pc63scXaMVT%uWO3qDUF%r6`*3Y8*FA_piXO%!9?{2=C|#s!*QosTsy;#0?IV=qz8$D{^snQZ3H!w{v3&=MjCTh;9E2X;={P)@>OWK<=`N7}T7V}!%?$C<DeF@>B|W>lkNAVHim7zV(OP_<6S}XlU?v~6wUiAxf5biKl2bqxetr=Ssd`oOEn#76zV`8e0OV<A{4S1P%@vzBrTye$r`P(g;5DCI>gfNa&vLOn9v<N}qAm;iK98fQfU+>Uf$pT7lfg#KMDmgD=v4ZY5p3Ze34hjKB^N^4%&!4#WHh7Z@%%8AZ;O{27kjQOFJ%c0TZt^lHpt>6M*^MoG2RhGFV+MRKCNd!Bfme&VQa+~%LS7B(p11zJkV%{eS7!b^xc5(_2UkpucBGnA^1giy;5+L1tjRaD~9l9w;KdttO9{|15weB%DEW_0y}M>&a`l;f&Q_|{H<W>j9Ux-FLXd99C<k{QiD#a5jCczY?D!@0<V`#-M6sKm~5P9@4TLeM>pya5L`}*@TlB}Op(t`Ks&#?b=*5yNm&V8#c@obA!@a|o?~|NbCh1;kwqMR1z&+ut(cI$>4gh>&#4dI2UAG)Gh3yEHqzf)eEuh6Yc|E!u_A+eYclCupU13e4U4)V>iccCC6dNT7~o^zBrrIc+1dZN*)re5bvYlADjw0enw!#B!%Y&ASFGrsh;`0Io?-bwgi?k{TJ6cLr?ct$9X`n0jauy~tTnhzX$vP*w5G-0lDw&2VP&yFCx`puwyn2Jb}n#NAqCz}NJAhH5juh(@&ukPu&#AI!*z9zSWioet{zyZ$79^$Dn({cv@ED4PPE)31FqO!;u2Xx%BxYB+5jf)%k$j|ehX6+YD5FzjKI?x5SYbkC}0?=HfP;2HyemK!`4?;vba(k6(cM;6K9JK)ET%#-AW{z8I@5&RQJ)@-|zyzDpW|+iXV;L^ISH%2AJd>J(9j*y@q{FJ09Eq*4tlq4EUgHL_(-p#$tDn=csvdm(wgi+9o_-UKN;>tyF1@YCOgX;~;S$7n?Gi`%?4BT|Bj__!^FUfwBhI0oX8>!o@|E`R&rkh$VXwKv1F!J&U~z-I7duKmjzARW^qZ#JTo$LBtRnlLO*0UC6>KVq#{pG;11L<1=h3p?ZA>l-5Gqb?RT*!jrNVzxB!?DspDUFQDY@mb9iLOejfWGlHs|`nm3eH6loaONoDsB5J}g`w}+;$N^L?^F1n)@d*X-_~eG!M1eOMW(BxXsM_WecOtlj&;d}hLZD`rGl(^@%pMrkm<t?+ZYGHpGCrkL%hV9-DSEE#9Nw;6QHqV+6(nmS)yTkU{pPn5`&}QH&~s1QY+E+*UGKr7ABVJri9aK<K&}$Q@<xa+`lYUyjZcQ{H-r310+dmoEiqNm#~7jdpnXZnx3{ndjH40N;yTLC|5#bnHbX4>RO&(yUeEY?g%P_4`(M1|$R*r2*~_Sj=vI??;w!Iy(Xqsy$+Ibb33FP;Zb~fC59)|TSI*UKDS@h`Py$|URwxDU^k>4~aBi^LWkf?JG(;Tuz@>47>NyD-N<C57Uq84@hJ*HIL2WGZKBP{^p&>-moB(B|aNn4s2!f-q1|d#Q?#|~tppb&6Nl_I^NG4LV;LQcFB=tx@ixGBQS1>RO2~ZS@MH5j-gLwE31((6gqxn+)W{;0(1gXW(>e&N^>#yjzPJiljFc6_+vLJHk;lU~nMBhVUb&^;pq14pC2QeVFhTv?J`q{IQ$v6nlZk<&A%;hKP?t*q0LdVwH8QFDUd?Tv7;%n<bB}1zPYxOD1+-XFKPPs@)jftb_+@ksGMHI=23kP^s954>Tn|QOOWIM4$2P9tE!hB_w)k3v9D=F*c!#f*M-gsYPQYMcOOjFL>1}}3M1W#7%(K8F&PnLnUGiK?2S3Z5?H?yzbOFC3gS|JFUXj|U<M*e|)pRmmYg4cXhJLbT9v07H-BayW5TmA<*3OO_33vJvY^M-{L##?OVHUd$Pi|dbvFKgaApcOI|#v>9MOT^*K4ipO(NWHD8?mj+2d{aqSePmL(HA(=&8eC-b4{ZVXexdUfZVv_?cH;8a$EkHNpFd}pFc5hkmhu^7PkI>X%5>MD0{XM8M5_omWgUnf<A$toEZuf-kP!hHf?YEK@4P`2C0GY$)ZyA8rQqoxZbFFQkN_#1s!Hv-DKD<Q>_~6Q;BftwkV0I@cDGn>6!mE=G>~%1=4U~A22CYBk$N5EEd=@ecfeQLO|V|P;TzpB=^<2tu(;UI`RZ|af|db%7a_4sR8Rz+!d%UJ)~25wdK)0T63PVxVzx?!&#W5uO)RRFxwrWk4H+T+T1Bb7F`$v=bVzZ1JaGLBw!d!rNPj*ba+)*&b)WYCa;t$oVBmMdWR3B%QsR&eWVpgs3x_`cMPa4@-XNF^tHv<bmIr~13{hgvyK@wVkBCD+pTEMP49|>?pTcVvg(KOh6O3Yw2uDY8O*lx;{C5a|**!0+^^%Iuxc`Y8TIzs%M1D_}7~BTbSU#g_Rp<yZ;F!H<mj|k}uW!5$t6lyaaI6)5puX3706YAR%xv$yX4YxeqOqDh6g(FL@kG4YQ(1eV8Ju%Q`*&y*l0Nytt0f`e=n6~>2@yOXAbRZ}zV;#56B`K;o|%1U%I!axj!01$ftGzy>)y);QQ(DhuW;aMd+}h0CKP1)_C83*)*}Lr8-||yAozI@rAyOq;oA>chAYbefW82G>!5A)8WK0jTuWDeW*RT#i9v~lEx!n)p|-H!Huu1f8|AaM%aR;yAA8QISpsFPRJB`pnFmLqTAtcyyUR8PWo!JhvA)%<QelL<>r|1+SviJcM0Sf_ie<!(PQKX7z^G8gRm-(O=s_ME(v%`~yo!pJ4sI3aIox<rDsm_;jX0bEaR%{z3PodM<&l$CVka`LeDdcd*}k6(vaI&A+g@7z{D9~~KjV8m`2n3B&8x}w5}St;-fgpx72~m#dv=tNyJaLIhLd69*%*>~gO6fK7eJsUtl$=p1=1&8eUuj<I~}o{h8A>S3P78Q*?Lq!3wI_IxK{ke{}B$5TsuPP@*|gSC4tD47rs|oaQ4PB(rq^62VP1Fe05CVOAG@S&o~RwH>N+}ilw!pkZd(*Ct^yM1OiZzKa1NSfMU$_5eNTnYs7;8LG#@j5t-rb<R~Z-QaHCA1|cY}^JNX4LXMhTerDd5aTRFs9BzbUwUs}TOp>r8-0d$+NUXW9n&M+I(c*~F9cA}nbcmgCXzKHjHc2sx@e$#!q<u0k+a>5O##{7FU=ILz&k|4=Q|g;MsW=fFmphN>ZsMekQXBdh`GJ#`8_%$h#onKIkJ_M|cnyIf!v0Et-7*sOG?}>Dw1su&cY&Wkw4kt?JmH)Zd*u9+<hW&NnbXOpRe^j?mmlDe4O4db{XRZyQ^VWYg%9R1#X*Y*WcJE?l684TY*1*jUBxmOXCd}bXydGm^4@8xQFwfFigdFFK51!*$?x)-=7F#AFVphd&Gz-0>9;%CwrqcyyE3Iqx1<_Rt1GxQ3CYo!eY2|tAE^Y)+&LJs(WwIiQ)-eO<!{EE3q6{OvIQg*b>#Nn6@nf<4SzBhFM~fi3J*gFpmX49j#MqCREEK;nR98glKp(-(g{-mI?L_f<<DR)QOZye^lE@?o_al3SxiUiv#h|VLTZ>h_e}(?&V<-E*YU^O{u=}daGt3FVCJ{~?fEeB!i;1dmGr5+;JJHGIipFs+K(X;peF+|Z735|KxjBg)Jzq=Gxizu2=Mi<j#}6=GJ*j@ArGu~aVd^NrlL0vaZNBR@l2+O`{V!Glc;y_Wi}Y-fKz6>$~;{8FV-r<pyq{0f`Xs<N&li?TDV?sJ)SUTn6qB*Y=qNgH+4o-zw)^ZBV|b|t;f^W%)zGMBJ7T%nrJk{1!QYGum0d`%p;s4i1Qd-{DI*j7H!m@8@mB;GB)w!ANyX-ip@tXo0dyi!1lf1eh6lk&$#Yvg7IN)h~@4osddI3GW9cToMx@0-rPYrekcaRLUoXb==~TezF8Y_D8oA1NP8QfGur7XU|!+jqYA$c5Etx$=Iqq3{4)A^?6kF-*>m9{Flli_N>4~fd{+dft-<H4^+G=zO6UtJY1Y{n*1eDH)$DX&efeT-@OO)Bh!e<ZtrTXcYP4f<8jmV7lA<jjjT5X{na2m<P92W7Gq|KBw$f>QxXYjv!GONdnO7eOiby=}OqY$iPA#$w+cX_2uykCkafEYz|3i|s1b!iCKDJ=uw+l7^3g!>qx0EX<*}=#N6h<v+@zi7}9kRCp-g11jh8>0Lsn`do9gN9j=JJg;NOBlOYddNFq=!Ij&6%`p%sEvX-qlwr87)mfcaJQG14uS`i)}(CMl39uw=+l!80$I{rYo!T@|Ju;;AJg6p2bZoajHF~CMwDOv>N|8B=8&rH`+pmI^=OdpH$fMB*{%$mkI^|vA4D@ma%4WX&^o$K-OBjq7GT|rjV+MnOEoyb&Wx5<M_@+l^yd1pUuLlVKlaM;t7Gjsk>_I>Uqp!NTzJRxx}H{0A)m%AK$<ipv4<-+s~aLQKRtq0znB>@XN^G7*$B$NW~~<Y5?;E>;E=v$F?Pivd4x4LRs80sT%dG`W~EoY<0v0q{Sl;tiDrHT`r8G??yM4S>dv%%I#!PHF*~x{utPmlk$?G{DlGwDcu(N6_O}arRs`nIp2T$c4bt5f&y&qpq5~{IO+_zNMYS<OT;W*2knrdFodB#hlFB9EQ$E$f52#}D18ZUj4uS!^z$<wijGt*c>Z_s7RhV9>G9;(ON|lT63mGL1JCcLW^KHnC7q@9^CJm*Rt-G7qgQh40>{@aV-yyK*}Y(Yq0OmDZ!Zh-1Q;JmJjoie2AWiFrXcZUUO)CYf?J^$P@-faWACNO`-+|<D%~TJ_gl~0F2n)E#!g_g1H)236jZZf0YvJC^<_5xBZCe1%-sYEYk40!oZZsG*V3b@wX$`lCD0;=bnQ0JZ7owN94U^e*j0|=#It~<rV=k4PWU&Tplu3wJ480R&WzTP6m2ylwHl}59Gj;w5MLUWw*Pd8=A-ElQ>GB?b-4d*E;I+nVN5!FKyG-ib%>{hIz-;Towztwvak(q3A1M;Q;i)!>HR2pB7;S1;Y7B!2`eK!a3I6d$z%}Gag*c4v9<!S-6BlDIZH&{?3d+d+b|OCkOW5iIXStmsG_b#Y?9Z99T`S~_wXl^Ja!Nox+{k-OM)z-No7d>6rpMyr00Ke0C@5}k4%TxO-(&gsK%i&mw|AdtE{}voM?{BIQ}&&;cam$dP0<bHG{DCMfsbSp{*7+Lq+#b!&Yi1RYHr5>rtVEOjR0{485R506-(X11~I(lRANx+p7d}`w(hvS=ko=|Ll=%7&l@OaZfDxkanNF*S<D~E-|zn`V!K%2&xUP#ParUUiLvC0ZGOpn8@7hy0^SR%q?!PB%-c6mdkas#;nIpMi#VcdlNgVgMf<WMS(^ch!sUI7Hp1lh?>D0fpzOkrYd>Zn_I$Wmn#HiR<EM7G%!)<`K;wLi~M@5^V{f@nq#FX;&2gSb(^i(1@*p<l%m3z0Ib`~@ntu1iFj`my5W7Nepa}R)uCQ`C03Far1TCajja+@FLJ2iUb2Jehnr=q+~Q$&3R<uXW#FqHc}WSbI4d8=-ihdK88cS{@RpHGz_pS)0LJ||L*S~QtFVtbE$vVditS8)2c;`wMBi4dtA~0kRCZeuv1}L}Cjw(zZHg#I($z(mT2mo@v^<z3STJmZVycvbFNQzv3Xib%Ow;tTu$3L8i#8|{m1gJYBn?CH`ng)GRnlPjV<-x(KfXuq!cgY}Q2jejxy*>X2leWi#&jb$P|o12jQwEC<f9A8h0Es24g!>{(6iiP>4352+tD6|w%yHj9>7_#+9vLihT}s%?5W#PGK{w+)1Cw<N+f1`DDb2nX<3VaHCLw))*g=I9CsUtv$1brGN5WdfPKWbv8f#8yx+ZxI3;Z<I?zq)!Ec(0<q4xAn*sCudMV^`>Oy^Xz)l71h$!6>Zb?b7@pJ*mM82ih?%pJu8vzX<gtEuH?|Pg50D(&g0m6Kt=`MYvm6u8t$g@w<ZI~dHOrSIjMLl{84LYrKg%qh7S~8s(UZ@@~T5f11B~r(9g&}_nPIA8g*P5Iw6HiDyQO!3{TVaEn$wLQa_s1<mtP3re@zg*ubbk<*=|h1d{&9IFn59?Ub;45Y<MX^US=J@(mP}4dpr@I$+GSFXKE;eEbS#6w1INV0^n!JmNi$27#s^F){;S*$IJmC@e@(c=4-`Z2ix@D&0_g<>JLVc-j8?N5)U_sd_d2e62njA-fC1Y^U#^DA6Ny1L75s&kkBR=j>I_}wk*UO_=RBgLer-yDmp!u_Fc0VFj}=0~8M!zMh$8z#Kd!LoHLn^UwtvxKqaT&>HU+br06l@-NdK?Y^3!Vv6j2M+6RuA5_&Dj)-{&=mj=#&Efgi+<l2?9A!UquOMFowY6WMN5sa^z+CHvUlid2gsM{VY{_n4=Cvrm0e+=hsYvSz5X*llhqfj6?Em(XH^aL(W&9S|!yZfN6U!(k6WVN2K({tzmKdgH*$%<~gC)M?B+7`s1<>*LOj567Nlnv~j{=B0r;V1$XtQ4LB%plRDKHXJ|!+C{(&E--W2z`(#T91Qx}h{23(L{yRO%fj7l-{1b$U4Rvly}4y3Y?GwMa3e`UaVQwY0Kfpf0G72j_hyYXS{9n_gm7Utf|t|H{am@cLal7v22L85%!Q>=u9EhP91N3ShtuIK+q!LT=8$A&U;so36#TjI^O>rT!K{*Vztohnfz_s?aT-l(o`#y*r70U>oVEEA(zg*tSgC{^>&K5Zx>F0kyK?iltNKzLSEb^OzJ-&)4wuL!$vGF7YuVZT<_lS_S=ZuLuF5#XnL<=DkjexC#nvQ-%qJ$8i~JlLt)|97mQiCv84F#Fv5{r>kFuLMzy-LT3O=H2)VWr{7jQl%w<b#DPA;ir>a!Bv3uDw=yRy%;(pkGZQ?U@v?gza;zZDk|5(f<y*95}CYtRBS$OJkv0fDdhA!n{R^S7#i%|&Svt=x451y4WCeeR`j-W0!7{ibAxaVhBU`(dp~5_FQQvKey~VrDGGWxp6TRztPM)#xo_Z76l5W7(VXTbBO6bOV1rxmK&ONabuls{Wfab!z_{+m`iDLU(_htT}f-uJBLD8F@HX5=g=k3ct|GwgOIVZMHqVztK3Io$Ry~I;{4kTee*#?2if3evfU632!g^(V}o#KtMcKHnAwwVfN_TlM2C)(n;S^Z7o8U%+Nt{sZ*XQ&>m&9qghFe_vyH><NPasw*nmX*+*TK-Lu(0@}wb@iB~Zaz|CFjt$hwcZem>MH3wZ&8&?Kbg3avioth+76Se77)!#{Ohusg6$1(9q$TZ@#RgQYdc61b#cCf(k@_URqENfEe$~;;`D?fcvmHc(&A_!w3W(t>@$|ns<MNtGE4#)y>*4Wo&d)L~vn@1zsa60>azZMIk`*&mGqL`>qpkN3kL{yN?Ee~~HCaU)TZ60hkgX$diNW{&T>&bP;610+omYE}xpjYjBFj%RKAm{RJ^yw`ErHG3(nj#*cAK#s?&N%6do=G_YqCdX&|EKhQsJIy&SKIbGF5m6ADO=9y-EVThH6dldgA^fM9P9f<DQ)U5LmcCzN}yv~XFuDY*R%<fAC*;hjsK{W8H?or6bXYc02mmN2*lxVG#(CzNgB!rbU}v?3sFSLBF3Od496&%A{j=YL4+AVFa#q)+5n>rNCBZ>?KfqeTZ_|_64nDIv3*35lAs8owWc_Yydc-s*ekE&@ETq1unt#EE?2FbTDa<0#-1@)sM?5V_NICcDVJA*pS`$LaF4M9cycY%L7P*mvLkDqmcSMWlko;t*I<HkcZV7RkyOxQ!yz85a*~e%z#Hie1Ez`CF*UgHYH_!#0Spbv|Apuh(9|Cf2SM6zN>d`s?Qk5)v$e;<WHc_6w5?KUwTej8ihSb*u3S+5uJlbf^(g#D%lSDe>52!3)#&4~S~cnhmX+SVFLVA6XKUJNp-3;?*<?h<`eefUkw10=P#^dbtwC!<z@aNJP<jtpSB$)?Fy)Cto;&!vNGY%@9_W1BHGUaj`g{zsXygUrS{lS$Z&>}#zM+0IF=DPuH)G2dg3A0Q88*!PMGt4nO{1cVQD>XhNI35RL&IL>Z@gr28mJSOCUa9ML^DAzYO;8*<|dMsWTRXK1#*MGrWxE04S<nJtk0#Bd(O2KJ4b2Xo4`lXl*p44s!^O|dAW$APSDtlD==U0W!FU(esNvF1BT$jpvFGjKq#7X-q@BVLs|0)B5@=q>)QkSXT3jb`s8@|&56b5tuBP^P5C{@=fN6i6x*&qBn#dpn<X6S{K8-+)A_a*5|C{&=1$jR%T=PQQW^6KNvs!6T_naZWy5d4{b)M}kk!^kv^gszNz2D&s{X*K)ey0uK)_DOz`A&1(c0%$M(r}gy;y92AC#_u$*h<W^oO__-|Ef|LND8ui2^GjOY`^d^r54xQi>@SgVg4JTPmrj15l-;B?KYTA18+vvb-%R5}S-^mPo%L4HVS|l(KZ_5`*aEv6QnJr7*#2|N15FoZNCQg-f`%EvZu;JY2bCJWN;7D?2QE@#-#WSm1u8%WBH&E^sgFN;2m}9Z^^SuW(N+E-FKVkOE~8fro-v&D@K$$E~9Iu}2CgJTe5Ov7yZ_e;f1$zWbZlpAbQaGpFNt^2$X1gZw<^?RdJvIvh8TWlv=qR`|;bh;;puK9E@2Y3`IR&VJr_PSiox*gq8Ddm|^APP$$=uv20`eKYoebHpyqIvNq!HrFs4P=AXD_hCWp1Xb&t(f{z1;S+Ah{ZP_QzEHcYjMUNRSgqO69T$R{SwXdI>iIX3wUIWYC~}l8?Fhg_5xKUJ<H?z-z@+{?0#>v2woQ9B@{C2s{k8v!c?OXo!g(ILQ{G#=V`yv|qRY0D7#M~!3F|em*QW$K;Qgl5o-eY$R@|$wP8v0<tQNua6b<%7O`wJmk#4Z6A&pu#LuvtnJbJxaaYF}My~xi=mtZ|H8w#JN$o~w%^v{!UE-fb|Nq#+M14vit`R130n23Dr!K$RX?Yj9&yl0mk(b2?tys4G;XbIYr-iXF#$Fdbz?Q!_nrg1P#m}#|@(aiM*1?N(2K*h`Z7V!~Zr)uJ;*KF!PV*+YC@l)#6FG<RPYtmwkReCwlhGU-40(Ex){0C5WnzR<Sa#lyz^<ONZ5p@MQbC&+I$G1UX8i^_%(nWX%?3=uO=X5nOa;$?~G4Tvz;K;I|696J<t9v!<*7RGu4}KA)j)-}<oYZ0DQXApO56?#oGBPWcZO^Q!Drj40ma5*BTKa{yYN{&^WqjtPg4xt{cG=scjbK@s8)WXYe5!%ZhKN8a3&LJ&3}or+>KaIqB^X*6U!X`R<;7P(_bwAZmw<((esC}0l!Fx!a5&MDAbqsKS2`HO8E+5iC|>qQ*>2E2iY3nSRH-8yDO63+tGO{;fQUF&(I96)8(}5iq(ay$Hh4v{GjXlxrH#M2;oV6G)*4;4VLQ}z-oJE=FiN4wu0z%Sn7RLC$l;^istud55svq&0v=Tc@6~Him?i*6QOOFO9yPiy-ni1#SE<WufGaEL=GQG?@F8q)QDtag*%VuGz{7podo-bk=yKLV@=AY*A9Oe@MgAiye^GDgdB6k1Tfl3n39Tv0;W;O%znba+9ey{qvM@a!Phk+~FMK@8WV{rzBXA1lT9Rg2w;)eYMRhx~F5dLT@;M~$_CpP*CEBltIP1zcVAG${`<e`N8by4`{HU>oumUXY$oQZ7H*<aD{_oj7c`m&N>yW~mns1nme&@Wv+cZ~3-g~g0YCraJco#GvC~;0i3PN(i!b;)}Xu54jkMd08+h`H}0L8ei7rpimLT#dZoUkIC#64h2AP<KF@g8CC!-<D|74<2PkLA7PUO_e$0DkS&pHO#T@Q76P;Tzf5K>$I_0M}s_efnz=naqhRW}-?ECT}kr5#>>(5zVk@o<(^kATQhXn2VQoh>L}&S*$`tj||S5UzDsb0-vO3SMO1tCIwMAvhUkQAP#aD5vGvBM^wNySt3YboaNd~$QbYjcbhH3*u`(NFJoP~!2oqL?%AT2>OA{MT9R<ZTp~T9Lx`^#@!Cp2!HltdMQll)D1Y|LvMh+xQh4_+_BmFf=uxTddL)6pPZ*SvO!7n&YAif&17p=!LaYn<_b&;L#>nZ7;k)hI7(I=`lLRib75wb$7vm}K=$&6Hl1b=j#4jFA=Z6lH-iT@?tONMT#jPDb5|c9Bx2g&`YSHNrf-0Twz8%F^<MBvL6)hWMwx!kF?qfv3>oCjFUY|eHJY(AgkD+>bMVOXE2|MuP^7=1I;;}!=oK~_FkYEycY*TYiFzL!cS$sXq0mfK((rNk-Ai3*2)PDZMN~?q>ixQV&cGGo-Z=bTC0;2`zq|zy{dN1P}O*YFF>y!Ka`=Dl7+_=k@(Ja%^+=ElP=44<QOuy5QYZ+#l`1P1(k5Uv`6$xTOjItoCHH9ao6wzi8e$IhkB<7p|>iJ0G4t^(|um<%ZR1T%TpDoH%odbDvs9SsY1UehLm|=tl{@t;714yPnCb;qxl&{xlCX)j|Zz0jMbO}q(9HpkB;EjXDzm0+tPJ<`~KaM;za(*Xovv5OTe&wBt6qd1~%<HmwvHL8iaFh9{otc|oE{_|CFW=QR@@X{0ZEGFR_G2`bi^?p_u1tEA4D3SHezOm&*;xDXQfCPO6Pafs1oJfDNt;#}i%l+LGstDpq}hHaK4U8i6Oh}TNqIAFm$YTVS=#Rhs<j_2|Lj*(-L7_6oj{b^&zqPf&0iMcOV9Pg;1<e=JnhFJJMGu|REZRWufcOhR;Z+Omlo`mVx&tz%*FNq+qVHc@ObYY6lSCV!DWUL?-I|>cL=3k!HhdYw62J71RZ!Z_=b-oQCy@kFP=__x2ia@rRMnS?Fr>U{37q8!DzfwBF)4vaN<LYGX2}dIo-v__%!l+Y4~rXEvZjT%9tM8bK1DSu3qnTIN-JqT__h`tDO$QFPYq174(a^z`EIrzR_1hTv3p7qbpH;NVb*l0irk2TGAQ9PNh^wVI_l6s9+voLtGZjQYdioy9MS{B9<3W;6D6?jy0T56qA-CH>I>zDuJM)A`Rx4Ybz$5YD^hVq>#hT(>GY2xp!0`Ar{1hn1CoYEPZipqp^(hzJ@r+BAf?mOpGT@gr9wF!J*P1Imba6a>fh3J7b(nI_G%t9=835t@Ie?hY-)W2(h0Yej>D75-d3f$-IPMz@^4z5{;_KTf`$jxRD@K81sPBq0mb1$+Acp+_T{pq&x<a9Ur%|By|?MKF+hdDG*s|+=<vKYg06$5>G%9076*zKPOl=Jb5ZH#$<n~i4{BvF|k;PbFf%|r#J@&qM;&Zx6l$XG~dV)gmA7G%A_>!4l;2uRLkyxWTs-W3H}v0^*$1mJ`OdT@^*$HCIaM%4y6x~9P@j{HTb}IF+0itfl7TCdKyjGzgd7Cko+Vo(j5bK(TO`^l<k3X%km47A)Tg_w|A>WTU8;>y$P`5OhSg)SIN)G2|k8kZnd17=<1gHu1API?yu-<=`F=0*^pes(vj;Sr#EzR#8?R)pf7a7UBZb80@=4#K3>>chbPBp=>hRNNv<;m2Y#$m=5{Ql8%>-{#BPW_u7OO(GBE$_Q?!*1uz6*R$<4O(j%}?xtP4I%brXG{5%K^Q6hYW(tnac4qt<Dh+NQbuPa%zxSVOXID1Jeuu?P|kL^6HJMLL7WM&$#_3-}1SxkAwk=fy^eh}~`(`xmma<KQk2XN+gO=vjO7>THm_%kntDrWz~^c$c4gNVsAk@V99kBbCiQHP5q~eeQAJYC?AzRlR)X6zPIC4qnJKRNQzKrDFQg+wjb2^v^xMH~HmPg&@R77tDVPT!gT2dp1gHa@_heUDJ)I(Ev3;=y~TDiJX8n?t=vPiGzjqk<1k?<%l0`3qtIPCanIqV5VmO5d`Np!^u(vh`r_zGaz1Ki*d<AM>Lrq;pP<ZTOI@5aJhtHyW@udXw#5+|7i*CUtk9FO}Wkdea50Cmb1&<tfHAi8_l_KjwE#|b0g$C*)ZU!@`2Qz^K%e#LiWp9+T!ZESZ>(lR1tt+*MyVpvwV=*j(Q!7q)evj*c<GkKUrS0;pfASm5ATlW|OCTccjA&nfMZ@Ge+-De9MjpSEu00y-a2*pe({2@ayr%IDz`j7h~njWKfog9S<SbnRr<0p6~UBDTtWHc;lYno(*jM7L{uM>a!bkii?E!g1%-hL60o;!44Ug$lX%ytpRP{^FANvN`ZiGd}uWQ`}&b-*`8MWeM}&-u;n8MGHhrH*b1h2Q6To}Ce;BoqFclUJoq52O+yZ{L7yQh4dz08@R|pQ<)kDRJJ|7X*T!7Y1DPewGPXs6_lhtmJ8P+!eOSWndkOFyQ~X~cwMgP%xxXmkbV&J;3XNpvYdA8J^rgywiXN6g*<^53EWsO5h$BX3gJ$4aLw@=Jkn|U>z4x0`*Cl_r!Z5_DfjwiM;Uma~z$0B6*5e*-%6BU7fJ8>vV|>2VSWM}FIpE6S169|j@tjg|XkzOl=#pKSJIiZ@HF7F49-6YE`WeoNGHi4Hpy2Ca&w=3B?;*AHP`ojLxeA$2iDy&7;l4;O5D$V4XGtiT6Zx720rdt}8&-?ifT9V2=o_?=PLdz;(UHTN{2pCC*ThC+Rpu{e2#)+{1Wp`6mqM@y*SoakT?q&k85!G~+cINA8Lv)}0>CPCJ{%%+x0PO882Ac(5b-79zVQ!Jzcb&4rcK-rMLfpLoW&`TGvdqnuG`Pcr(A!<69T?l$$@%)Gpj`PPGLWk%z3|<bo2>Ck04u?<?Qq^zEpAwm;s8xfxSC&q&7POunD$1I?fBngH-wIC&f8TDGRwNIiLRIfVJveOJxa`J2#wy$DKo;d@Lm0z31*&tsn8`B3B8sMwv}?#v>_TO}Y=&oZgioY*ou77_iA%EX*}Hb=_7}BzLc-Fn1-y<c*Z89@*8eBWw^f6$g33VA{g0U3xDmrMRT@QFryI3xe!Xsw>~63qj6+M#UBB!Bg4|x|nQr4>mf6(xHd!#bsmq+V1><AgZ86A?aHlB6;I=&AgXivwo$Pfhi}%3}OT+M1hhswKvO7N<bgd6M;A!iB3i35M0d>-v(_^?R!w=3@!CPKt@I#c(Hn3@(O(*KeTBZLl#f(ss?TDu*Oi4V5qh-`y+4Uw)h6Y@<dMIM8A{CSzT3i3>HV_a^1`40{|LUTtW*J+7cRz@INpB$+u~?d+Vi+tdn?rssnah!VM;;qqkd^K9GjY)XKdY;~wD*=A9<ikU>eKWLNwX{4_VTX|a9UZfI{dJ0)bu%hafFa9Bzi*3d>6QB%ZfXgeaIGkTXA+9TiMEmD!z&*8X#CMkIYbcCk-P3EO3UdV7G`5lhCu=?^;^CZ>Sg#ELW(?Ls3jXcI=?W7s=b{xS-<t97Ybs)v320?!;`e9^@bMc3Xrmv&(NpWD=_-tRXU5}N*pc*f7P3)VYA^wZC0C4uRFz*cw@is`Np*ptb3a7?U--PU}^<YUV1X<7G!?lx%>4>`_;KyrGK4BDdFG@Bmv;3c)f;rR;=A!_}a}B9874ej^O`9q)QO27QR0Jqk@HKQS#zC^p=T_KnBOLSGL+$5+&Dm0(`Jh>X!jZm;x8SeaBu3NaLN-p~%B4jM!Lb6-Z=@UJEs&->3DOqZ{`n^dF6V4c(X<{lLk`VW1HaFHK<3C3EdgYr3k#-QTvaYBACpojU?Jgxu_B@6Ldsp2^`|g9oUn_ss2&|;-)9S<zyz@nO)9SpNZPkv0=}5@PyII*PsH8(@dfe<2jM_h(<4`H8J0`TFns=NCFl{v20g@~_FC)z7ntBdxH*E@bd{|Riga7mmmQ(dja9>kOX=}WQiLHn;lXoocQ`E>-X;_aq6I(E0UTX{%eyESxoG{Eyj(v$Lp=k3v#I_*16Uv>IS6n|i=_c6z)Li=BTS=$tY>~p90%h8Dcj86Zz4OH$VKn0m>JNUdvO`3)ugg_pxNUlLQ31)tm2HkhbU#k(~@wdM#Q=fS+Ihv=x+$9`HW2Di1A(g_06RMp|v`?mGQ#;*ZjFjP^+8mJXH3L)eVi6<0vzJM*s$u6FMRHFwK9xtrVQU9On0uT~dH%-e39!9+8CAz$nDydBMLt5RlVoPWYCa7wppTLT_M^6IoAQ!2TxPAK_@Cz(rzqSVany)+G<HG+4lC9J1oQK=G+cGecz!ass~@3u5;XypD{yLCwj<O27^iXG=vC9xTl<q51+%F|v!jF~qGvov*sZ$y)zhD{LsS^QSbPghA(pYkxPVk{Xuy3veC0hkt{u#tZR8_GLubIv+nUs_kUCb*L?h080>X-+o<1<M@4X_P04dYi~Cea_$anaWLX6`Y<<HDutgWprkRM5hxUqWq|gBJ8KO2|E1ccHtqq~8U|(NY6))}5Zlfdkl~$BiEwcEW^hh9c4-j7*K<Yp_1ky4Cpxxvy8xOz^^#o=@(YTm<>!A+L}H)1y#9LXF_$|Tq|L5wjtAXa&KfNr9I<hJhLHa@3JbK-UkZ{ziNCayO+c*z91mV+OeRnlHr;`D#0AOKTsl)~!4x%6qi(ahQyr8$Y6!_-k@r&e7+O)p#Tdm7%!z9b;Fjr=2NaydQg^WQ><wmI+HT7&flM>Yu4|+=PI7;4`AQAEg7b?U5pK@7!4q$<#2MEb<*sPz&3Lwi)Z|_?ky~F{H!ohm&o1dNjXhJM@TIOQok_-VwK@9=w{l&zaHjTMW?t(uD-vb^7cT53pDx_z0qJFpmBp|#uexGjE43!&tshhZjL-;KN2N#6mGgC(Gb6#Wd<6_cEihTwujAA8v+eLUvUBt#oe&spycGzp>E}{HE|+Q*?Z}z*42{G#WnlQ^JDfoo`d@C+-~e|7vs+bxGs%~$xBtAb5Y(MxJ``{@cs2FJHFs#FiG%K=9ufXJCtI!&?19xbpP+UC=E71HoLIO$d?_ofP0@zcK(ADWLp^jb!15Y4)X$qRZIKUr%c~+Dq6+^z^gQ*BEt0NNhP{*aaJfW5xkCa1_{G7HZ6C#Yv#$*Cya7BN=0T_&2|Hcp#x&yTzHVp6JA`0Gv$#k2jl5uq&1l*fy?Lamw!jH6=)1q<%NrmL51yYZ3WEv+{O0bdM?cKtt;ReKp^Yih(C1_zF!U6JryvY7Hy%o!bF$c6nM+LjS{@22Fa9$%6X}@+71cVCP`T=YSI0u-@`+6I4b(ntQI{WJl$g{h<Qm<&?@LM}l@LV;W&D3Qm}kKPD=-beOQjykeNP{pGJcc0T*p;8kP~JUTI_HpN-{wn39D1i0Zq7E3WM4bMH;9?1kGG_(KYUdyq_$QY|~V~LK92z^w_!Y@RUyau(o>DrGebu_B{J&NZ5W%7qXMSS(%oaJ)iMuXA4o1lp;cFu~7w%?7&#z2*ox}w<dN()RZPKMTbew7m)P>T~AY0`dI)>;a?Vj3Z?+9N87{Le#fT*1hOs$1^#EBkZDr4_zh9fZVNve%uD3otuk&#czt#qu#Zo;OAHaKK|Tnj#?*YaMn@IfMSh>dX;h;|6df{mB9cn`E5VP5IzdHD=~bUJ%S$ZDK@|NZ6zTi8md`|uctq$k6&w5zs1qWX1sOtuXb50jqC*F0Rq7YQD_+_uGH(B7aqrKn5^$ouX#Q-TEEum@WO<=6Zg$(=yW*__8mrv?20ALa0M(LH!VD2E;S^L4vNv0R7HfozPv<raSf(NltO@m&tt=(Ca;f@Tvet~;y#TSwQ2l`PRdFn`W{b;dZ9__~_M7avqKtG1pELUce$^T83NOv+*<eo5pu5#Sf7Tuzq~X}&z2{SoSw(&ZqeleZEj0#+v=O|e53{L{8qPMp+vxzjzqj+~C#Wtj$&Ck#a7QVf`vljzduZmz3{mmWI-DE5obCe~d%TDGoKV8v3cWL`tpMCve$a3AJ;EAfMePLFBHVtsB0h$su$ZIok6QA}a5plL&r<)jyL6c1r2y^B`Jz3|Y!+s<(9fwNQj>^we)~54%`Z5m&L%#baVkhZXh*)0?C}!=H_Oe98e@S(?xx@HeS87Ka2Jw7`Oo(B*M1CGJGREV%Et0@SNmfz%LF<AU6Rw=8qkHr&uWVId7%c#nJe41Ung$;+Xq_s-SKnct;SSfH=~atUltJV;cb>sH}QEiwtYnPC;)p}Eu6-CVA^y!mJL+BoU3j`_X+F1&FF)C-^CRw2|&AivFt(UVpaJ+dg~-kWhf}x2jRjJpV7dcT*u49ztRx^v+|;YiAE1|I34LrJDh;@$^)>?jh_`Gso^-tJ9Qg>9AylW1n6lt{dStnMEUh>1E4#elanez1OTs!oCR)I@sO7%&j`oX{~2oAaKZ;I^Oww|g$Su`IwL>%B`E}HeR*&14Cs@W<LMja!`JS5C+<g7@1_&S<?L3_dx70oW~&W`R(H;#7N}Anfo~L9wd$m62uA`~5_`W4XFsneN!mj^@g+Fr>+(%hu5(fVfWzDum!?fLKii52qF|3A7<|~5+L;?L=#|NfM@0*P0(ThYKF;1+M6$*U&wF+q>q~|CAm^c_C=0J*AALbW&rSGk45$Vgo_^ar1tnK?0CGENEMCYNQ=(L(TlRN{BF=6_7IT>nCu2lpZXN~XQkRi&gA*A75e+d0VHR`n1x)?NQHt0K^LBXX64oChRKYSpKZt5hIVSMY<1PXLnJjSKMTCDz_&8x60!Iu7Q%D7zcgd|Qsfti=r7p;7H(u|_=}=bKv;hy|5dv*MjKF>uF`;v-pq(Lggd#u?2WA`@kdBStd;r>{odV1(1ZKP(0m6KWbUJ{jD)I=%4ng{@*nuAe5jV|&mhFPH`Fmp$LpPZNw9<0fYc?eS()=^W0stuE@-Y^1ENCWj$aoJUt#D=0qe2F^80znfd2war@^^lqDw8G@X-mYt5TcZA6e=fzc`W9;&VEFSb@2$@@64O+E8Nb^uk79ta}E3oUg2wdTe06r;oP`epyH5ITtMr-t7u(CI3XJdaTW8DxSqZnVx$Sy{P8Kq*cWXbIH(i~ISM86KEAk~=--Thja)+L+Z2XqiK%`koVJ5$US9siPAKp>;F3T`I~*25en5X9c0%G(Qx-GjlydM+c@qBRR;K?k%t8>qA*M%YAPbV}Gew7hhDxmA`8iJxK+m0j)xJn6e8;4J7@8ce<)kHGFmf}FdEcs-UZc`K8)b7r1JNkZkmgP&U%!VOM^>@fNX7B9Y|&PpS%IKMq)QK!uvIw6uq|JMfwBd|thTQ?v#e$wQ;tKi2yl6=ziYrCHHe!Tz#fMVWqsu8(F{KTIU|E@>)>gKGgF&~UGqTZRhQTs$02Uy{l$`ES}!f()Ja=Ab$O-m#`9|v#1rVI3tNyZoNdMu1BqULm0Qq+9YFu;uR%%n@D`PVL5NgQRj<?`)k%?M){3Ppp7qQyt7GND9(Ol05hH3%SFjTPm9n6318<n7gUbVF*>?^et7eP<9~C~syW3Z)4M@=m&iLTO0&@X1G3l*oUO=U*FhI!{tu3$7LWQHt-G4t}k-0Pi#m-+X0{n>}yQ8bocX1hzJ?JZ*H|ArJA8~RlG)!VnQW@La!TpkY#GnE#Bd&0IbDQq{x`sj3XEynr1B(8`<C+pk2Ib8esAyZaoFEaH?hcMb>uH(j4DCnuU0kF+Q58@`Rsn++lg5>{okML>)2P$zirA50%(hkHEhdc@%V|S$A)?)FkhE*u5E7S#SIOJj)m)hf5NiT7tAIQppTF2sk4N6~l!1Hp$YOWG+r~rLEpd=)CjtCTpp!IVJ!Gi;_n+!P!?pzE1|ydeGyWZpD0rx=MeJ0h-hnR1yj$Z6_UF=s>k4`UIRb3a-pD|xU2VG#BuA05Bl#r<+X9vp5y!QcIwnZQGU3=vOB1G_BsoC|WQVlKeIn11G5iS@Zv8FpThRko&S(@l$u(8khGG%{kgIY%C{k4E&1Rl>^wE-E0(z|_nuxiSxqG~OL<l?lm+_afjK<(i=;`Y1MBCa<$vfu13DuYKxKStCqGSds&lWi5;_W2w3|s^3!<aPcBCRni_N)4g+`#}?u!{a{x-g&j_@lq!!AuLBH1{hIXfD^StGy<dAE2#4s0KYwWAK{zSB)p!=`aeQIx<$_pr&SXyFoiB=XTJi6@+AhpFMz`cy0*PVIcc^U~!a_9@=?Yhk5rA<uPB2Z5Rx&)uPaTr4zc2#M&?7(xyN@7{Fs}g_>lKkm4Bm>EJa4sOGQ)U?3n369_XFFc64<6BN@=rpgdJMp;~C+$#ebGqz5eed*1-rNK^n2b?nMM=|g^i%0?x>WjpTG)r7_zR?ol(Eq(xlo<pf0vWMUJSln{(x_JbA0+p{!nD9=O4xt_J7<_q))azFN@T1Ca`(Q5ggn9wb%LaNlo#_!+3eBdbok&D^=Gh#QZiS@FfwkNA0||jlk^2KpwUfa+9S=1GU`$&&|A-pP*ZT`s9P0A+F8SgC)K;kWxjC9eFWBnos_}^HwO%nv~a;OzBv<3q=WJ6mmR=cbNV5XkuU?8aSB=_ZxGV&*e)mxk^Is9*n-I8_T~2IIaW1j3=;GN7e*8GE>6L9irX;P5WvW(9iPNxqrZ~oh9QPA;-%^I41&6Cs_d>YwoOb&W#SMaJbvMkW<_BJZtIUd`ou+Fbx+bwgRI(E)b_`eWZhK7@ujNr0q7>|&Vg7&LTSFq?b2y1Xxy1*BH`6e^#3CxmpKWqvDilJE^#xUveIkYB5jlSVKm?X9FbKFbOIlKMk6AjiGP~3p3NE7)v*64xD`V9rn<FtgQzeiYA3QJ0{0bSTT$~Gj2eY2+kS)nrk3uo#UKE6E0&TH%b9OXtSE?*DwZOyJ*{Dd`8N1z7oF4w_uQeiz5V1IRjBi=d0)ZFaFXkA8-!RoTOeBbXKrwAmhbc?THl2(K<iuAXz#$^;kFyxJNfrJj~K4|_+6KK$ggjDfPJ^WfLXN&p`*KRop#Vk(nx1q*a*4=(g|${`M+S5!0!w|bd1(&PHMkI-tp%2F(UM0qHNyiSuj9;i#`!qzwft>##*S&j3ppuZRsfR^P-paPm}wh>XgPh9r!0SL9MC;2bwmfe(PiEi|r^*Sr@dO2@~^cu;s+yVoDrE<7P_x!L&_px~<fLTN9>znCOE(kyx&?@Ft9gY~4BT_PGWDxM<nv0e$ax&XVsc$4Z5Vlmpf7VO`IR4av3v#~>c_E@&sh`6mCgA8GIEnrD|1Md~Y>1!Vbof#<vdtJFqHD6}a;kDM1I$#LCrb+bn<I~ijQ2YzY%5xSX(v1Sio0?P)Vna~ge5n4#NuwaEsL`VohDMofpH#8vL(SZPRq8`B9knnYM7za1<7dp%FB0dcasM>t1yN7m5Tb!Jn8_4YLCllR(28$K8&*}cqvXu(G&{9GS6g=+arfR}aTZcW$?4=30-toQ`K_y<6-+%H%pHzl2mx~J;X8_6)gwF9<Y_IdSM6at|%q>P0Hp)}0P0Dr>9)33pQ?b0uO}o6S<90NSshrpPgO}x-PClF)uB39MxaBIJ$`Pt;*Dt#SYrv&TF+q}l{5i=b@wFq`Q6+$W`4-k4(a7)UYHpsG(i@Ht)H2(}fXFY$V{$T2*xMT2QVdd>3|jfz1{i&2rVBoh^y%@&Le0Vdp#BkDpy?32*54|a<Ys20Cq9_+5t!Zw^BMotOKj`A7P^ojj-WI^z=m+^P+D?GD8bD20@?(Vi-rb3tk094d|wCB_N`?o1MhB|qo?L;{fFe)#2!2=t=R`~4+n?KN2&y`SJV#nMwkN2Kr5_KN0~a3uiFPK{Q|nYs3T0^kVqXc%pryuW|#r}Ao;`8Z;Pq=?XbB<n~K=)a%%yYk`3uGgppC$!}VBjchq3r0scftR<%5&+)_%JBCV9!wt+j`KEn(%X9kB&0ucfw0--C$3JYE=hC-OHC0ag&^=ddcGz*AyUdQHD{`2|$bFMyY9w5CqV?mz>^XlulkS+0nZ^44=dXB}94FZAaye^h7vp#B;%TMH5*Xsj37#o3&deqUKU61RyXqiGrqpL3sU~smvn+BB|S^E`Wx>!sWi$os}C!GU$)nRq_?Y>suZjQS^cgHP2WnC7$QdU=oi$O^Gx+W2yxY(EkEo{KDQ>s&fK^)3`f8th7r`0Oe7mrvn#82a_)4Jf5-b^QjuF~<a^j`-7-|uh97T;t;_vd~~vH$rN!!oRYjP`$IDI0n&X@Ni%=t7BUl;~h@0Xn2=5$dKGV1*G#D;h|<6|DnpMnnBqmktt1kg92Sy5|^$N+G_r_Wj+A+sQ=aF{FykX;TyuNgeXj#At<#4@~LSwV&-9>>9BP%D*VBJuClDJDMNE{pHnyV>lXTobjy-j781w4}hz?dX|EUkF{+~LF45D^SQyeLakbxKrDh68hhabuR1^^AVOoSj(vm>@o@z(|NUcw2W%)2BE-K~S1I~>G`#SkhAdMx3^1Bq_@JU=oQR;2F6n_(?Qz9;AqLC}iEmxfHT4I9Y-((1z^XxgVL^nz1Pg?n8V^t)IWS<50tD6AFyH`cY`|#gfCLRxoR9&F5H3({Y(UP2O~C=B6L?^QHA4j;+@QKnb0y6s7!Pb}Yo)qRFJB75RCgFJ80J#R!)k>`BMgH+nyG_m<yx(v(3nXs&@m<`FsV|?1cgaKF$zU0NooBUtyd-;Oa#}XIwz~cofCUH|NPh0eO)K_<hn5U(4t3L@HJw>7#s0I{%55w-BI(#iF8-EI6<>0p%)xDs9;(5y4HW&k`k*OyOzOZuV=225jO@Sb7LB7&Dsp}(=az`YzMz*naXu>hOubTteEj-NFs^-DJ9(g<3l<lgtXI{KP?+=$ipEDr{j=PN+>@>qohrl)^{o_eO3pvcdey-8o$b?Ak4k@vfK{|j$WW{Xw8`QN#EYg*f!UE(dx4qm}m2^mRxL)vFF{yErUM#4>j2$J2j0&W!DT4@7~pWLibiQtD7C8$KEE>`Wv57eY%u#{(O$}L8|?!;}N?16%oTMV{&5L*ezqrkk1*H{LMcI=g-o``ocwvtkHwA6GZ)OyChLcNjaMhjalQ{>NeKq=Nel(cZQVm^(V8JX&?V{)A_f#t;>Bh#%H=2zOIw&@B*KHgIK19BwHe?{-*Oh3}5Keru!Cb#cZ{Erv<OW3*95*W^Ss(=bDj9B?L?+BYatG6>V5v2)>ldOAR_ea&eAY>KBgAgn|T!1IbYECxxPJ8A#{Uywq4uff4OWw1?lr^BYEw<r6+<V>`;^ubj77MyOFl*kaisrxqBPDzm(&boa99Wl-)W>r3C26fOI&C=Fy7hgt7si74G^$eHwAa(E>>qT8?ENrlplVsVRD?+!xd86N|qW-@U-hu;e;s(|WcuYoc15Au%sx4p}9p_e?`lV+FggK^;0C6_z*CM~?&?Gf>?h(tVJx?1Gk5=Y_Xa=C;|2AH*axkM8h6BngpvfH2Aj@{?eJY7ojepjC^sbnSuy;KTOdMWWb9~22bbxoW6`U{Gs#rK%4#y!(zb+U=3F4?>U{gymT9R{W4+}Al>od0!hy*WxHW+QcKrG!7H0h=CCz;vJMnJgxuFsxJIXLh94S&`Dm;O9Yh<U5;{U*mf~pzoB=7B>(5e;`mC0c{xeaoX;f6p<c~m5<JUp8pr|S7FJDk4x5<Ml6q2clJ`L3p!@f$$=(>rnnH9;w&qL!wL?d>mCSnt<~3#pbUtq)S%^F9NkoWsr-!1d_d@Ew36N*HP>aCs@`1laeQ($Cs)I!$d>JQ&fSc=+z@o#Oygw61cx{#b6GA52-5BV1$LMT`9peNuu$Ow&P?cJ_2n58H$(0Yxwu)onv8o*(URR!!@K$X`Isu-<pbxurTQ>B6`ycr03*wEV87bwzRQfRKYBATI_7G(<&v5^DuG4I2ZvnZbD1*s|At+ZduQ5-S2I6c<E%!b9(}me$3_W@!z5~qyC=;gG>Q6lUy%yViJ=(-mkaxaVpw|kWK`tS!Gx%@YjuKsdBE76LN?v%2exC+8p7Np*5CHpfWOUX>(7Q#g@8u`CMOfBqr2mJK3HeA=*+FdBOe$#*n1%(bVNEbHEv`o%J`_2I?-_|9uk;AHD-5zQ%bMgyONqL<Hp<CU7^42dNi!|qV6lGYR+aKZPc98=vz#yebfPOk9(xN9?n*)Mx`6MHLs8~iACb_Iek8jyXi`!bgWA0N+n%qmL$}>@Vcp$7FmgJqT_-<AV@<J7aVa%TsVShwP2+2vhV38!*1kvjISdiI^cvubd+ye`j6vFB%Sd^*5O=z|36Ow@#ZU?kYr^!s>T{)fgM+lq?c+yjmc?iqtxZ}r;;N=`Who@v&wuf-_yv|#(7~;*3M;gDNp;jyt{}jcTD`p%=Z`>ovWnvIZH}wpZjX7#-X7q%H@2H@;UVlT57FJN@0v}{^r(x^!F&~QIjq;e{_4ZZeISJn{QNdoYH;?n>u}tJra;UUA-Jy?>VE}>F#sBwM|!>eLJDkDYrR2(%)7bUFM(ZZ`-0*Y3bxouQqQEKY&vyoxGZ=rqsr!s+C4cWsdZo>!4O@5n0N(WKz;d8Ipr4Dcb3}j@6u^fg4JlN*e!Nkc1>95|$VeO_G?H<_RX{o<?7Dq6@8bDwPU}Y%t_pBt#<AFqC~XpIpcRZ<6Em0xjaBKQ1cn<AM@;)-&K4K;g{T<~sx-Gc-645<-Ll8xgJ1oDd>pXX}p;`6??b@?DkfHPK~4{c(Hy7yWu9K;Osxc-AHFhlgJykwPx%#O1_^6CyAyp^m837>gw(XaJ)?02~?*N#x;pFcu4jahRwd)WL|<iH}6Icp)TF;S>Zzk}$#u0!3h81|tj-02asi%+YBV?|C_s{&@s;XmCxI3i%FFJ0l{;vU%O1dlq16c93!`O?n;j7BLHQlatgUh_+#!o<_9DcM$<jao4P9hwF9W3pq5d3JtCX+@c+f`HSRJ8T}mMBR|&-P|a;+_r79*zKR)Rl+%BxUHP+q(5XpF%O-nPblJdQCTq2@!_{otNJ57_x^h@kPdLwlZSPX?1%}T6S0c&fbA>>8&;+q`r5m(Cza>cwFZ;VoG6GKr>drw3?<-_{swP$617zR|R7tTtt!6Wvy9H%!1)5Ylmz`^a5bE-0dYN0-fhPf<x4FxX9Xy876b^7iV-veJKtd=D)U6K??~&XJIJYoj;MkCZhuXvvY#=Q4`EVfP6Z7fLMs2(HiWKDc0BZEF&(IkaJXv2k=0%vTlAp&#iFN*oX7(5KBqgCMP!R*4%;FaNmA*f6wOhDSH=TubSaXiZUa&i0B_cxlt1=W2^_z$SF{EZ{d682jYJ5O)QJe1Qz^zuUQYd)nk05$Enn{htLZEjb1n{c;odnv(@x(1{&;}hB{Hi7fj0b+$(ab1ME*29VHs#`oYmOt3#2$_dKDgrMX1Ti^*P~cr+bRd%xO+5Pr8PkZl4-;`S0#4$2^RUEHk-|)zyNVr`15b0HD%?j?BF9EmS^N;fr@5+fg*}5HR|WSeP1{CfPJ+|T;lVJy@FT{Zg*j1L4rHN-<Dd5xZf~^0doKCQy3_?*%p*=5zDBBX$<iRK%=#o!HN-la2Az^*TzHaHQVO@r$y?@C^xfE?R5es0`+`Xklj{_y7Wv^G)dkEIdx?^F`+M7$i{dmYC9`zM0dToaN&U}(@_4YldT4fAPR4}58hDd?Me;R+8W~9WR}nID$|acavZCO$lJ8gVo+TgQO&wDy6@Z`X5Udltyu`rcCA7B(QSC6(5dx7-QRi#Tn-8&-UZ^Ai>CS^Y&xA9>wh||?I#Nhp$Zv#EgNPb5<@_J+<w(DeQ;|a5MF_+2`9AAbS`&iJx`+8@_9r3o;Pr@cf#&kSjl1Bh_vXVtZXDrh+GH)bP5i8L_Pw}+TH2FldA{-e9)~M)I@acz~+*4mwPb-ZqoLk36Pc~eAedrwc)(8)YA9qtWD#JVnj;5O194k7(pX^>t^cj2MuTiNl*Eh#95|bwRS(QlukKtlM1FH0KJ)C^JRnT1)|?Y{Y%ETas9vq-}daKNG|7AT>?YQT7F*p7+R5rtHOI%Oru<q8R8nrR;EemA~kqsDHHUENt-*J;Nj=PuiGdz*~=7J`JPAuL{_$M{<q~_pL-bS$gaQ#JY-bx9Yt7;P6&h-VkI`_WdduUK@G`!Q!7a~JoaF{JcKKbC*{3uF!~=l5dG%|1?PiFcdjYm<Z+S<iWP@a_x5<lzSL_3ziG|{4}6`B8}F}>oHri+8fcVdq~<IWq*&C=AG1gwm0S*cESJ9xTl{>dwO2!<OUDx5Ld5)L{|wfdWj7-9fA|8qEVoW#w4e<SEwrtI=vMHuBOEyZrYkK}q!?>NaIABc)ySvq!)y2Gdr@8_)iV4|8j1~wU(|qw0I=0WSc;C@-Y+P(Ptyh6=1Ln$)WKNNJf84(f8tac+M6_L-bSpjgXDT7yj%dpusW7K_BTfkAFV1-WAvbWK)Y63%66hhp3HhW;ptopULEpNHro{tR4PS+VX#;a9PK4FmwT6F)eWTx>s=B3;Ng!|8w>CtaIye42*n_3RdGzFY))^`UjXcYA`rjQ_r$QiR%$Cq$fJo4J+Ft5+8qR!2_{^D&X~_(_ZuD<Aj%-eOUD-|=E6Ptc!X#jXp>)JNNo(#FO44ON%#0?NeURRR^?Yf2FPaJnG%U-+aYe8k=A8x<!Gi&eT$>OL?D+9t4PKaevtv#o9;PKxG2CWAWMpR+J|djKmX(ifc%C~r?HN<OIXxQoDE2Bo}kFbEbR7j%3v`eFoW3Ysbg2tIPj@uG>lk1I|^%P6McDh?LjsS9EaQB;7tg@=v)MqETr>f3S6ZMgrf^s@fHY*urDhEf0EQj_XV-g{1^=22p{2rhqM$m;n(p^4y9_uXXDcyOvbdrmk%55vVQW~;Y`rraJMwJcH*p=1Vzm%C4ZaX)^dC?&tn;QT@%H-DLli8_RRfkloJ}gO~0x~l4xKDf}6`IZ>Y%5Tq9H;rf!>OG~D-)HUx9Zf;q(XHK>qQlTk_EmoO4M#(FNwQd48COc(H&qWx`K4HI1pwH&bEPeO{{L<i2>H6(O=L-S=9WNPTg2Iff?)!~LoXeu3YG5CD*U<tcZ@k%llX<!gf#C+2jSNc5%sBMP!q!t09tPN8lm$ng1>0OK}6v|Q?R35)B!-poJ{5Y!#R3r~6L{N~mS%3gI6tzjLt*x0QL~pwTZe<TS%HC3qt~F1R{|q9PB|RxmB~UqZS}`IW`#kp*rVB#6O=y4>{z9`d2Y|V8hk=FgSS$a}lui!lJeqAfIA4x67~6+{zTH?Ox8uod($$ZSJ${jJx2f_?#jg<d%{L=p$bVnCaypJ%v#28^4$16gA2YOIBd3<aaK|lxRrUfh(x@Mx_c&m%uIP?dfHcRIX!yId7)+oH7YWT3Or*|2V}<Kqgi3mU-C08yRpSKA_nsOPD+G$}+e(O%$AGiY@#iSU0&Px`XCXfnRIajVA~~G_NRyhST;NH7nF)wF%2}p=gsa%v0@DiHMWkL*cK&kf@cdk|?iU4Ihb@O5p*^R8&hb?=CY1^zUDU5<l2NLNl(AHfeicE`J-^WcQKePD3P2~BF^^>2-nhG4kO{Dc9#7`&E$+`?pZE#Td^qV0>rw5XBVLcxQ?PnXt=4sJJiQzc0AuuVnLbjy_J%Ml=mIvkYwCllGmyLCwl;_@3&lgnH$Q${kyY(y3%9LopLc$r+}zul3r?S8>c)fFhm!QK!gi?KXi(X6681zjW{y|Cvm~XjX(`fp!2Efdtpb-ZnoH&pX<%(uzPkUZLn_LFxqIy!_qNQ)t5bXwY?EHBln}0iNR2_lop1yJWDU?98F10oB%O*-REuo!<5=L8`7x!KcHa&6r69D!s;AR)m6*Vz?N5w~5muT*$oHvJ7$|@jkD8eN;;Cd37fWu#Q`tgM`^3X~u2)YPY@j4rmzl{iYfe*!lwHtDV*r)nxQh2mIr~UCc*H}%T?K4-IMO~pX3a%@5r;}|N32`{jGoA|L(Qz%Tf5#x69AbI+WYF3vxo&`CxQ(}yXzo9yT~*RLq16Qe>qRt`xYg+F)aMDa-d1ukD|MGITp5S9RQOz7t{pHx=T|L=9E2AT9%Qb4nJHKY1*jiA2X|lmg?Y!f~$)q0Yj7QUCag|kU3aG**yCqk>yiZ-vi=w7o4BZ!1+#bVUpuS=I016UxKW(N2LJwivZTTFqQk14OQbt+VY93IYU4RZq}s-j{)f_dBSqOz8u>`$@{9dJOf4Qs3=c%_Rr8Oo5CndN~nZzCe|S{ut=378qDp!I~GHYr@$7>c_nQjoK>H1S~=gFDOZoF)xm>^#)xF4QC2;rP?JV08d?3-ASH&<diQm!37<1YZ7Lr#kadYeDqB#kv40bYy-ewh8d2omqH!<$n#kd*#@_gXj~NvuY>8=n#BI*EY0^?HZ6VI1)44ClPxD4V7qWD&^sa#DS0z02Hr^FE>$EqPn_d^en1=mAc9q(D3ftMTpA33Nv8ng^90r?6`my=iY!`_q^PsM)Bcq_&^J6#hU`VGXimp1;8QEom0Rxqm`s*S?un#q#i}nSU4Q%oc2kbZp{7;-X6qnG#&<%Ev(-BSf!`(!=o`qX0n*Uq~Bxv5Y&&uqTDzDLw8(cn@I@e_xsTF%J#a%WGvvb~LxBzcK^J$9`7~q<BCGduVK~}vB<_yF(mUzmY{&Zmw?V&RX9Hf9!-*FV6&%P)ZM*izSx67l78R1)MNLC=1X(Eo_O-X4FpphLlrX~Ii`d|;Ee`+zaP^lmNgZZ7v7hc|?0(g~+*gV%if)b0-2tkN1*bjQ|xGt`#fVNPRm}k{tts`8Y^j}W>%X<kq#~VQgLzp)+KGaAa?_cY_G!Xym<`4dE6*lkTFq&_Tkt3Ni-v72%#d9J^)RHGBxWjlE8L~jI^E~%J_&yq4h%*W9SP2!nSCue-jN;dU%4V&Qsw(jZ%TE^Kh5P5!VS}bX&kEKu#Jdb$94es25^sGG5~2cY45rL0N+GJ^2lYMAUV7BzSq(y>Q+{EDc!u0sc}#i~Rp1GP5^#$850XRKnWyGeRS&1+mT1NF)>I(!N<=HMu?nM@L7);(RnUqCPGr^gm)=hw;?3wUoeHa+#({mlD80dk^DJH}0t@leMk6dfP4?D5h$>BUajks{B=nf;9&wkR#{c~Oa!NaO173azOorP6#WZu9(?!oM;+T$Gg*ubQq_<%Z`J`~K0x`I4vll^#58vjl1w>JXG33z#(MmKZVw(1NSCJ?Cm1@hOgO|4=BSN7Bkj+nBm28;vp^w-;*baB<^+UJG)CaPkNnvW%q_shE@GiqP$?$;O-c+<}40ED5tNIYead^J{a7RNt+}qUJJr1f#gpHOO0TDmjJqQ!ut9k)7bdg*MX|aKZ3s(%oYJMfZlzsCio9pBT>SmZARoaRdCFa&yAdx#Y&!SvPo^Q^?$(}|%L@ykkLyV^U?o0sVejugDfi?@7PRBLQ#zxwsJt&aQM3~x@%>u^%Pz(=61V(}#>+s_u5fubQ+cHgwgZlmBRx}9V{Z33n{W(CiKU8F;>u{|_&81f$fJ8jx4%`_vaL)#Uh*X6k^j$ik;t4t_WkgfrZ;v8ZlH#UI(U)x%Y6yWb4Rf1?1LYxXe3}4Q)wl5Qqwr<~)H`Wp>v<fAD?uDoor!-5kJu`RN|OkTKcQd^j=P#RM!(?HaQuHdsKKrX-#6DGj5wGYu3Dqe7k7z-$!fWcWmVPMb2*eN?fWI$c`*f_dRdYaCWnh~^FJAcBE%|Q3_C<;(qgdbH7v>z*amm#291g7+GVkiqA0!vqvY?xGQ<JiA*tn(u)wDazzV02n<Uuf@rIsbj6|5@pA?Xtmo&l#qSP)_`%dL~a`YT|kc92ihL!#il9h&!NQ%|Vs=Gek=VsNocRwU+r2cz+7kA8OW)C(*htgeWU3lb_-1J0zroIs;b7jj^=@pc+u$;asPA4~d4S8QpYd4S>D^z3-4F;6KU|@)-Q3%N?l#@7}PL<QcU^03S;Lpx4AU0o6_<*(|)mve~_Ut~gM`eIIl~H?QJ2bTxT|V`jCI0GDX%^7n>luL0+;9Z%+51MNm)<77_-lu0?^-81klm+V?5>k)`BVdMCDTLYpwbaSSCb7Is9n&pwRY&MsbzQgku<;|6IiIUJ+hO41i<y2qGOMjaau%gMAFa(ve_}3Xci*8a)4a4#wsUM&FAMjhiKP60=}#b4Off}j1YEZ>|m~vtF|qoNs(0!IBFjr3wy-rk}&MNO-SOVD)5~7m5U^Sm`5&OvZM^hmJB|aw>=-1o8dXKO}dW{d}{dbmu`guqBdSQyO4w?ocBG2BM}Pn0x%;>vX-`UN6l?WX1jK6X*4|p1xiC_SHkQF7QzReNuUp7qKi?C9%M%Z!cNmM5Bc~J8baWduu&F5(}detT1xG8YwRNeVH>(3k2oeQqepa0@$2w**rUX}KTShLbr(V%eKP>XwoBGTd=VuV*ReTm$47W7GR+NTt;U0pdhut~XCSq8D9~VlgRXhxS?xE^Fb{oKGER%swl9$n-|Ql5P6jWsyV*v1P7yJUJT2cXGj@V1F<r)H)!mE2zeWPmNMKSJ3eA(I)fWn=A4H;d)c0ah)QUbNK-WPe&}(>8`{lO5gC>=6gW}-BXj0M+3<f+P-~mRGW5yLr2w<<Z&;Ni0{S>-L|5zZp@dd6{l?R7z(^y<z3)3inqgz#AI`Je6&f4~P|0r#jJ_>q8w8PjNa;@ojO*x;;FR05es4gD0bzw+qS{m7=i!^;#N8%p1ceF$|nUa5t&VQw;4Y3t(an=Zx^K056gWj5ttvb}_-_XXp7dq1N7-&{&{RvoRTk9by(rBTaFXZ*~0>`8R=L}-$heFT)>PY*BD+)A|Wn*SWnQYQVq!Xy2Nj{$F($x)+;vYw~YT|ZC>&5Q}q>#WdDH)q3+nR62XDg4}5>;JoCPa68rMq9}F>{lZ&!TUD)n-H}sl4SqxaTJBcN1}M1pSGA<aa1LI)T8XNBE9r5-Y4`$0=bfjw*bVa#3HQOA3Aj#gcTEwalv3{ejmlRd(tI{Y^RY9holIpCT!DL5hK0pXdN<iV1b9v0zleOnBH4bzxZA6=s#1NqnnOrXXxQJ~Wc*s;HkhV|phiT0wLyx~GAU6`$p0;OIE)z+2LE7Ixp@R;HmvK<5d(S%L7J?gkCV;6dwmeP9GiEvfh0W+2t9Gg!=L_u@P*Ht_@o9&n19$-M&s>nfv4g^P$Uz9Ir6%M>f~%pG3S>BDe(g6Kjg_7Yky$b_(tYh&p5;jo)iHs9ln(NpLGk<~?e+m1rJXG7352H9s6^g^+mN7yOu-KjWQej(WAR@dk90Q}KM2oxUogrWci@K$jh8>SazYilVZ_ENH(=)XYwT~0dih&AY+uP$(QwE^#sExUfH<5F;e#lIfwB*0bSZ9f1Nv}jg*7R7bn%vIU~{8Wfz@Uzca;Rgf-V5A{vTTv#9&Cga`70*@bCiMEg-UHAKPG*8Rg18f6Jrh>5<C5s5`h@8D!$O2AA?DYT<10j=N6EP###s&M`u?n#yG7lE7O71_=$~lnwxS9!6HH`CDT3%uCO@De=12bljh&6`&O_+rPB51OCH*k*GHjGAWG_TIO$UibL#oG|c~skZB41N#tyZ@)z^;<x|3_?b4usRHbds{zo;ps`3{GfeBA?i)SYPwaKb5_Qjty`#5W(4~MdPq`OrW{SMA&|rN!4q?=$oF(7^$k@r3Bn+(agiV;0(|tN!C<eUt$m}hA*)Q1kEGZ0S_zI@odB<u0Qo<Iu6MnLT^OQqqn>9ITo)}JO*na8Ke()oSa<JmU6e!7(rr=C+Z!q!qh2am|8UJzF6O$7aUf;Kx7%rt=7VWp#RAe#y4E?<Oda~a{f(q!N0MoV0}bDZcZCLg68wkWC77UK3O8AA{+#zmdTpo)EWmV&~A-QnE%n66{i#@POEP^qgO@4M#f~P_Y6#|3os1Z(BG)}a*?W3y$r`1Sv3jSiHIy#$o(|F(hO*tqD2$>VI*^t6W+9xF_IcDp(3VT+%z;VdH5oBvDpDab_rc6uLSmt7X`ZE7Ib=$=LZUsY92+?(^RFTfNUlNlwQ`ZqKaS@dpF~`)CKff->L0vva~}26Zr1JY5u4gI>63)(bi#0n74Af{@AF5ok_{I&6-iJw_i+35398+$RdA!-VL%q34?tJ+m5piG?Fu&Q2p?FW%+3AaI{TBm^F@ZpsCVwSsB~4?9mc2Dvec@-m&Bso`o&~T$IbwZ12&w%W@$PhnGy0LC3(qz&I=>AKw2`$49Tt8JJkb$8#oTosi?&6{^m7;p^bPESWgKF7SS()6VNHUfA5_7wjeggQk$&os2Ryvh@!Y;1N=y<2>=s;zXr{{%~&to08%rgi@kGTm(Pj)}n;2m%1p>+#E&RZjq9DN(!cje<1~)i%A=su0+vdfpgW=gx2G*lLW0Kqo0Fh5t04=o8k_AJFXur^G<9-VEnl%FV`^Nj7{x{Q(g@8yY5R<19#gntTm5;7G-MCt8pyc1c5N?gzsAwj>iOa3eT*ZVvSHjmto`LWthIZNbPMz%0PIsF$USwZ8||xscz26UeTNy<F*j9txULRLe6Fe!q;ea=yotr4OM*p8=!$j8+xe#{ycoMh0fU-JN~~Gi?B%N>1Q$+2JVFs$5+1AzT8mkDxeQVZyM&a%ySq{c7C4Y9*;auxgCiql~X<p{rb;6hBXl{D@XJqsB#Xvmys`uOv+|~*roB~Ji;R3U)locqjLVDn(xsPBh}rd0EtPef*@q}8l4#0pmjsN;j^KN#;UN`u$2L#-Wqpk<srR`=R?Y%V9wnO#MX|Dk!~I8Bmi#{!7_x7Bk)WG2z1}R?k^w}OZT8;L>bL~2^M49*-j7V1wTnKJ{Rpa{Lf$XhY`BxrgMnu1mbBM?X78Arg!)6M~8LOlR8mv)4jL{WCk9x>yFYC^mDoY;~8S9K7z}IuaRG*RsopD8-+T>rD9AiOB?~J<B}T-iN_RGMq=wGv<dvELVStq?M$p2u5LxKUQH#Xtmej@Ygk@f(zopJYzakp>>23?u{zlEQ|&Af6{rT(bw@v3Ag<sU-d5WFe;-m2;zwh;a!Tm9eWBeC^RhC)x%;;J<#gbqtmeO<&0(ABQN@*qBN&eaDXypyZV%*xVE4R2ze8+$8l6HWwUbYSRinROBX>tGE*tuz-|GV{!M5k6LfD&h;rc5d<d5gMKCc8Do{tYHmF3ccAk%#Rd1tloa`*@jR3`(w(`nsJLvDB0jKQa~=ztYRiih7*@~qp9)5SB3{F2lffp}enE2Bk>oZZU044o;U=dBOsSWe+#EG-offGuYup?6QZg8}~x!s}$x!ZcL_prYmX58nPxWB;X|>5*US&+oiqEdLV_`9Ws^UyZjGE>wO2x*%eCDE|!o6O3baqW=NW?xj6*!k^Eie*hHVzVMm?t?R_{=H4hXJxG;NS~a6wJ~B$;1-U0E5BVy3-SMm9CTxtAdj(O?hL-(?CJ)=8MMA)8*}680GCvnFuM-&+vyB*F<p+iB1sY_Y|2$Ia;2~Ilh~~O}1wyTA2xoDg&F4qZYf57j2UC;du-)WEiJ)X`)T}{kfC?o%W5zZKAqg|IW+ig*9&D+hhfLZUbuy|99)Wem@bENdI^K#0cXks7v@tin_#*O&=yJ{CBRqYX;`UJwxWL#N@~cdgFrnTYe@PdQ^15c;)5patwLGX1>*6Bl%A|E$*U+lb#Q3=}FcN32PL6Jnw}sC>7{By#wk}undXw+1K0*{rK6M%R3+1@XY^u>i#qU)m^L`LZMp&)Te?cZ6^=F5YUA_E34&hElx9B%$btSRGYxB^I?rr`^5~`QNxq^xI|16NM0{3u7P;r~^>}(pD*cvw^i9<>|D&~DeWoMwzKS5=&9;d?;xI2a*vJZ|ot>=300c{o~E!!11hm^JG@l-Q!qC-E`bA9#Kf1}KS&9vuH-w7FH;3(_Y*2_)#d|1H|n!-~&3FTNuhm}9i`IvEFVY{^2b8&e*3p5l3SsZq>B2BD785vScs3J=u-EepjH<yBfKs8)TuwdLyk6W&=_*Po7dSFls5kW5j=nG5w5RC6-L?!z*<3MFFY<KmTt*!Zsc00D_UsxPvoSitkeoP%ghjT?^`V=yBm=f;c$UR&-SpJy+!w9K`ES}_Mf~5rq$9L_FGhv3>A{&sPl|wf!t#g`o70oR)q>RJ1afFvjwMOFK%H1PfTa)$qc0t5F@Q6vx09H)v!d$nZRy@1m%Wn-tv@DBMvC!L<9u$TNl74-YMIf*2op{I7_|ZD~I`kQ9XvY}USbn)>_-Ml)upldSiHaKa7SdAV<FhdoZnMt5e{=L9imAx)b5iFD@~v@Xq7M8s>Aru5{rY|I@Z#Ro(`6FHK>%o~s|u_rMD^=<AVl}^ZcQ#2an|rSGxz@7Gizp%35<IVegc`5KMBbf9#Tie=^;Pg)h-UhTw@l^tpf67MDs25no>WdOD{1AZ>EE>?K@d1r#>(UFHD3}dEo8<QfIg;fUZFZ+7U1Wz-qT*i?)$NVg<9IvXqtr<(X5Ir#oj(e%L<AH9+$BUxOeD%y?boZe@ZFZmOFP<Br+zrQUINH_lYWhncTQ9c72kFKr4k(|c$qu4ghg5UaH+$G4IInS*vvFMN_rma*l0A@M19AvC^sUhmR1bRM|;bl4NS;E7Idt1pY^%D4)CRH@){9^95_`Xd9x{1xsfwjxr9fTW_9_#q=KX8GLqX2=Z|9RU<|jhY2W)Eb9E9FjKXuh<9xW*dWe@gS!GcSEo}6fmDDVu5_aw(9WJL^&YoFH9FGbj8hyK}A6P65wH<R6n<>jYre%7r3C!I;rD!nu%~#qK`AnbCcoCCwDs)7ZVA61O`n!9-}XcTl7Ww?V?z4N||{zFpas`0S$AFI`S~3Q6waV3?iGD44_-fL=VNX>Yz4DoQ9J%(9sT}AMdmSf-79Z#P{7TY(C~?E(G_g-)-cM_-@AasQ;Z2I7cty8=+4)H0>U|or}9``@$}DJ2>d5loS0bX>|cGgg45zmJuCI8$>RQKCT!!dlKkI#87_Pj^t5LULNxNw!Ccpkv>r3T%=OJ*9pN_Jz6=1%1hdQGDG$YbLSs<PUJeJg%gmCdL+qO>{y74q6-fXIbU3V;{pP&iA7*Zi2jC?K?*eUnZ=bTheD$D-@wrq7L-hEI`RR*V@!oG%8<)M0vw?6<ZjY26YnAT_DMN8m{OUQpFZ<icT++rrR#2o;YdK^jfxPow&>^5(xAld*Q{skJ!aFn*ZhxMtjLTaA=@U;t5ky>oIZ#4Dgn6$A1Z>igza~o#XxVXqTRma;{EipuMw<WLAZSQM&3RnWUUzEzHf#KTZu92gD-to7-Ha=!`w|GRp+Fnx-${OCqgkhg(Ab`e4ZQ<O`1<>9MnX&@HAjedJq7rZ*GyPAZ|_d{_NHRwt(J4cqXL+KwW~kmml+Gt0CNBrqw;5$c82YH5JqLFq-+I%BJ6~(cA4&nG(L>3*3wRX*^A)C3M=>oOs2iwQqU6q4W@)jh`4~AiVB11V(vG9oo0WVg3u{NTavG{FgFfqySC{9i?2zgSYnLyWW&t4QTBs>eZ~rXw`B>$n5fhCL9MP^&FP-G<=Syk+mU)_d+xmD$6q?4V&|8Sc;Rzdl(~S*E;R*c+Aq<R*hV|@I33h4UY4e@PxooK|%QcC<BHjp4mlGRx31V2}G>itbN08&-y$c<Bg5V9mSB&Yz=UWb+`8BFFy#WC0!(*zRPk81G$Ir!WOnWaZQ8Ab{;bo&tx+X$^b7KK`XF%u2Ai+^1#p>=k14DEOC0#QF-d4c52}6?Xc)h3Q7%Y0AiDHyE6(Gj4}}hUbd-2ck+f67taftrdzv-qFkA1>bc4AHhzVZPc&jJXO>~{%2(R_zJdJz<-%Db6r!f~(uE14_rgKV{<%=amv`3*X+Z$x@JUJb673(i0ABT6J1?Y7LHTX|=nWyCRXsiSU5Eh$hT7bjc%~gJ!IcqcywWqxKyL$Q$>U%c$Qs-c$$;MJM@QplB$QdPATl2eR35R3k_l8tAuAFGyY595oxhM7VO>43Yk#{w=5{}j#fz0H889h>EvW6lb0}Zgn19OdEP=P8I4sf+NK*-@bPG5ZA=%ofg#sPGhLFbq9w16xDY{N(TJaDjP3=L0x@lHdxjdsKj=@_r4>h%;ueS+BvaFC3mO<A{h7ppk+@u{8=ry+%H))!F$sdp!4EUrv*CrpPtALx#;VcflwNU~8!_$~4be~!d2gy@KL=~DXz~)aO*K+rGFk*HKA)u@U9%6z|@T-hcDr_*F{*z&bj2f3mx?BqiElWmU8Db>Kz)e@#s$(H5oJ%%Yfx@SVT4t(VXwUIwfz;RmSjFQvGc}XZBAVnjqL&kbCM)^UFKCNni^$!T#|ef`k9RHveOn05sQvan#4)b%p`tDzq)$+s56xhzc=VS9EYGauk4%!4F_3pX%N;Q%a9tK53H5=3o0FU^2V<C<JYB#rKIO}z1X3L59GS*Q90O|J>*XwQqJ3_q)pqw@7q(8X%V+R<VcZeYHkId5u#?A`*diyH)#-(EZJz3zLZB*uARNfkUvUybW{M9aOLW<u+x%QZYy0Z9c>urmVOQnbT~P32+C1kz3zpD(rQqwqv70_xkE-0Y0SGE9xff~)oy!qvv8oW2(KLlbSh#u<9krf+eKQ`r-v4(qZ_{g_u&AQ27<z!A#NJe`|Bq~OpOKnL7^1~h&mBA@+=il|RZ{_DqDfa+^=$#cn!(uQx^VKdP#ccHq?~JWpL`+juCr{ig=7DYa3+D%?t}BQbGoa1Ayfr}oiaOM5Ogj?)X^v6jdW@nTvyx%3(#OHlHkljr<cpXf;74Lp-?7S6{wwU#x!+-=wQh#bQx3$cs1$#I}U};uh3G+6K<_1I}R%{F=$j#)UBb}cu^HLmrr5QNMAaKMKh^W<_S)JfBk;jua)V+5qZvgcN_#|_>ee)BWsNOqWl8>GOzrBuk%IU&N=1^sPh$dxigzUA}HpYSyjj-T57y?$XP;&u0Br)(WGUngNNTxNKIXyv)zEVP=!eWv}Ru#K_5q-L-rl+e`d)@-uHZ0YtWqsl!l(l>Klw5ORU6z&S_ETp{tvP1^s0;P^V=No406~EeOS<(~$>)*7vW~ii@M}07d7vo$uWW(ZQfUO;@LYBkyoe(`~oZjC)ByUoc(^gp=si)zO$mxq_~hoAQs}d!pQ%T5js#ok-*D0`++(PRR-GJ_9x;1Ke;z@&Ewv$zc-N8N0Z<g&1|s_`-xi=rn=tL^n4!Ik>_40x)K=YG<jhp-%~BE++`c7%CQV5E#5+OGLn=JNV0HI`j!`+}qXqyU)@t^{<U1l}f1z&f!97Bj?-niow0iL2RGb0Pd=-ovUc)`pGcfpIB98)A_)TtZa7pt~=G|4lMMfrvl3FyD1$8YNEQOzv(Ts{7)=G8Nlmp-qstwHSPGj0V+^6vRuF%HJtbiwI)!y(tp$h00zNq*}I1R5D~092USzdHp3*H)nCw1#kH;jsM`P+Jw_L%?>#jHJh5&csC$9N@rjcBI$psaLtIb|AI&M>)o4MWp}U80PScfLwTi?3DSHkw(ESN~z{8qt9C`$qEJcdI;<hG7w9zWOE95M<3W8&DB}>>dY*=geW$5&TPwX5(c1sgpSa;WA##9ErIkp<;ytS}|@D5{65q1<N^4`rMN?6yUqPRCG=s_O~<u&=rRDo&$2U>x@$_p|o8yrv~?=0uFSKV7NCIUbF!Ak>Fn(HgP=PMMPzw4gpAr6K+w2mx)LCMIQOlLfrbZumRblK}*`1??R<43tRGM5DCg3I5>m2GGqBYqZ{xz^J?$5b^LGuTVVRTy`zFRBySh*8of8j=gG2Pt*OEhzlZ9d^0wu!1FvFQ&6{uMrzSgXS}bxw^FLWVMJ%F+Y(8!BGSzI|!rWnqdtaa2das<<DN9i{2JloaOn(Re|mW`r|F5qxxxrnS5FFePCB>gYYypMt!6({Oxw`pe{1pl}xk%gnRGk+FB`D$AAr8|5btnmwr3|u;Mv<k$IwsB7acA>8X_%F46mHpvQ{{5Hf$e_@8RH6QWemZyZ4TT*$=4P5zzO_V-SW<2{57%iPo&wOlIKoXCa2mNDu@OuJA4t+P<!NtBgKlP`43M_r!Ff_YHc>Fl-x#@ijeR<fy*CF7RbJ(yvvst%0+ehLXgdbGr&m5=u%PZU%QeKtFpi7%U!l%sN7C!p^h)_<FRW9RXqxkSY%7Z-&?x?HUAonmp5WM(0ac6E1FP+v}t4~6eRp^Igd)iH1*`v_Y21C${ISd-%f{STyIWH4yq5|`!8Iw{b~wDp-*{;Z0umX&zjx=GKlc?KajJITeLtRGQl@|$;sX)+`TK%Urwwd=u>Q)8^HmbUxH1h942W-0dWuiO>c4`HZru9@cc!2ZgtKs-KVf^?UbHAKTlstZp!_BAY(xX;l07#WfssY5-Z1F=vU*!9+b#zk)3gyIZR4=o*tcX^e;rQKt#7-MF|6^0ab4_bH8&?v!H1-KSr!#*~3t&Zg8jAZkPd3Cs+EIHOT@120=Zcg*byuzMDUbvvlOS+GqX<sE9o^Oo76K{{<C5VjACHk32gH{s-L)-$2%Tz~Co50C?i-rhK84B$a<vSr4SWeJBY{yEAZg6M9-nXt+$>y)Zg4iF}a7H<<Zbyu+j;ks#B-=HfM~X?}t-8W&wV#~(oW}DziRuvC{%ybuN@9$l(We-c&70qx(8N1{u2=+Yp%$Efz9yde?6MFcQYf=#OkDOug+xI1VO$`W7LR7q*Dl^g_MjA~F<wEA<CrT9qpHabFE(Xi+j7uN^xxd>?$AmzIsBrDHiaP1FjuB36SRi(26L$NUimmt6q-+gxBT2>XU4x~kpiJW_XZpoj8Iv+F<PlW5nHmNPh^0N#sBn>c{jIp%d6JXIz_-@1u2>!&ASu;Qh{nd90}T&<Bs?{@Cz6M8}u8TDG4>ZEpKE+X5{ARei35;BPIvJI%W<WYkm3kxivVK^wjMde$ex5_!Ip6I3;b4yN(V6MmKgi^$9}5)evht4ti=JE0oj*cut2lovX!!&Mzcxg#KWg0nGPtU54i8U_uh5elMX9rIhIi8_hP2{i2L9>A-A*Nos-G2!AcFZ2WNqZ-_VVE%dp7rbII)gA(|JSrcEIh<jTYiPjsl?rTSjREr!eN{)gQf`JNVX1?LM8EAa{(STeNDFO~!Y6lvm_Vl1zUgFh0M@?7uB7?ig<lW*DU@Hkx$@fXc?lYJqOJFtZw3yIe4c10YV6E`u6b3kS6n%m)#<e(Q>d~`TcfP}bnA92d%pLOMN|ZBxDETK+Q(Tn87ZaZ?k}_^DojQy63MkD#yVTT@GG37S5W4SMN)XRjR5)d|J)tTyQ-5I~Q7|bMa<%j2L8w&u%H2fb0>*XrS<rofUdcOdYmCqC>yX@0W(zenIk1dH7an4tz!M~pjkK{5i7zl0FT1ov@$W*K@u~M(dP8_B*=5^}T^4sUCc?t~m)d;~dP%x=5bwLc77^@0IlaYg-Ngfduo19Ko(v|!F9eixTltHV{M`o{bSAyh3B;(@Fx;JV-E^e^G{fEDQBxy4C>okU{_hd%y4smyaxXf$YnWQ63Y=;MAb{E5SX@Vz-$Xgxq<&vo%LxPv{RMxy8Vc5!zEjz&*mteI-IM7}PY$So!XNiJIn4syg{34xD{vkguNPn;Dw(ODRis)jL7+Vw8qAU!1>Cya8b66sJN$yz*|$%zI6GFwHlYwuB*Q||F&vK>R`C6gIqJ8)`kdj(e2c5bsKHavsQa9kl$Qa25B1ETPs^tw9*V-Kx7E2YU22?5F-G%b7b}hbY}St>J#fbdpC$f5!G$pOF65FUkf1C|S5vXCk&3G5#mb^Gv~ae(rF_T*;O_q^F#G4`Y+CwGlXHWtow2c9td~lkW|;Sk-YjeVc{Xx`wbNy|<Q1PyWCeL&(9pYPF2?JHmc=wb{By$F$`_f?n<UH1*}6Jvy~YWmhJzVUd~bZ;1|1KS!ZPNuL`1&WuA3B5R1Hj)#UE3s-%eNluA(}88n^-1&o1VR1PzSt+XBFX1x-##^U&+<8-uA`qzVY>x@u&;u3;XK62)MyZFrd6@oDgPM`ZU>T-!}34J6yyY@>EgGzZs;yjVX3JrERwiPtWy_;lgj`eE%}8`$<(JA2;QB>+?>RphmaykAdwR6xzcJ;wn%IR?kYC)nag5y>7c53^4?a0J*(Q*4pZLBd50E6bq5WXdGaou^copD@-SHF6TV49>OPa3UP6y^Yc7o0{{TO$Hkbg`QX3H-tb9Ka~*b=A}=}^h}b3@!`Jb=>Fp^&22Y(jl>?(C<pW6XW@W$lrtnAJo&~=+?fBrxFLb=KeHE-Hzeqf?&&RCtl0@O?;^$&2ll=%L?W2wuFpF^53q}VXtbm*Ta#mVwgi--O&mA(Z0Gs>ouPaaUXBi)^FdiWXy@#R^9x1-uT3aF)|Tj9rNFjAD^CWy@M+XM?Ztc@vlmpa@cjV+uH8bGTxfPHee7Mr{3R*u=JNR*6G&BFt}pjnNpva{3TNwO@`FVisT~KWlrT~vl>)194x;jSQ&)s0%upJK;{3BGUO5_NTinM2d<vquos&Dg5n}h5t<#*q2a#mDV;R^*3AKxX*rTVeZjBF?G`eQa-P~pXf*O#+zqLD9KlPm3AQNh>-(9Q+^%X*(J+qm>{!1O+^5uILZ!~MO1?RQX&<IxMFOioEGv_MEV(bK$hTiMW-&y9nDb)`HnoN@g5n2!K433X(=}QdCrQz#w&1r7$v;PnhZWGCXFF2w9gZvSMtY=Okh8I6ityRR8#k=l|xjFu|h4N{12ma)PLo~PqDna=tf%zSBVoqh11b32UP^VGgbsASV1r4kZBIQJ>Yc{{Y7nI~OS}Fz2ruSlJ?Nwg1OF;Kb@v~^>;<Nub?PWUA-dym<<^-|&?p^P)k%2!!r^~W{gCx@on5+bf=Ji}7)()mJz|&@^5!D-H$UEf<Q`D%uN+YL|ECV?+SkzsV*-Eu#c1j_AJ8)nlG{>^Zxww7kZ}a%S93oX2IAmI%ilc$1K!ESn;X91<*YW-WxeN@}X7>z{cB-2$zhH;JFO`1}%xpuNP1zo_z-vmarbqg#`#hTyB_NCV#(C8!-6r}_BHl6mr`_PnMVsYQKRzXlgXgkTfN4z15Dfj!+Ea601*177ko2frv2%)`5Z0$F;z=cx7z3$yD?SF*?P-w_4*}q?hKxq>TR(g;`w&$?TX{c!!6+9JVh=g~lN&r;+u5T#Q8WRzK3CMXB?@!=6X%nOU&+Z*)wqbG3!0WG6+*qpgAZMf^G7_Cz1A$<pN4;&EbrLRM;zVZ2l_)KKQZjGY*Cyj`)@<}IeF5WSx(DS4?m`J!B)~*Ipu4R!fvhd3&fmV{;jQmbr(8bZREEGkpnSLA6DGA`Vz5-L&tB-2Y<G+qyk||;YWHvA0=-*#a=bB*Y?<m*GRNuNYTOfbzW~QgRveOBN$_f%?W{+pbD)xG`<}_q*Sd;vC$7XE2AzPeR+mtdoHV2hz40*4=7a~<$rrVYabynlSmv3ooy$8v!jd^GlQ#ucpTsb@z38XilgQ|)U-DnW`8-XKr5YzQaggT0gIPOnI>io&H>!`<Cc)zKW7S<TLtuFr5Q@0NDMDP*w)g-B>gIrek=wI;P0-=1=l5U<s^~&Ao$tbb0o@AQT0SXwwLdKXZEl(wB2g5F#Y1U2Z#<a_5Yw>V-Buvrb8hfw8g^B1Qwfqj1b(B7MXV6hL_p9=X`OCZ9YSZcu_17#|G8%zwQT&PHuZ6^jtLb<I&w#8FhvMr=Huq0H-`7Yz!RMW2&vWZyXel)X|zG^EMea{H&&b+bztW*zhQZN8Ko|Y93C3ZK>XZ;PPl*D)Ky8z#5fHNXmcBt?G1`JrfZO(=hWTrp-bgD2GUh9HkO;+r$yCZEtMj%_B=(B2a%s6enX!*MXK4=J75Kl?4avFyL@8n7D#~KM8L;N04@qe!jyEv2@OPRD5zXi&7-kuEB*GkMaVAZ9|)hd~d14`BVGlE0KD~-3*}eSK`AZ<#8z<FW||EM%;?zwac9H)HZ{{z3aWf^i*X%_&q2Ne33ACH4s2KCBQ`6i_eXr7WK7cVV#V?9G%Rh*d|<vxAYvY)<-x^j?f}@T+$?&h-)9)al4>qY|)3S@mFYLh?*bgS+LYR3$JrVESDDqP6NWFomLYAa&I_{?Lgw(@ekE<HbU=%KK544?VidtcX;zTR6$D?1#sgfg)%<P)8#JnGu`_HYQ6FyPrwGc{HqJiEkX101;)(onP~F~a^l4>a6W^)1C<w1hF$~k-l(T<ayLM2M@pmlDYN{|5!lOOv3A4Yaz=WJb9@hFB>DmnH6wep-q#XXYfOJGxC1SPz@J>_2p1?5>^ZpWh09d}6>M)m$b&^Nk#Yy{$xwiahxw;@y0Z=D?ZT6N(3>!6(j{UoOf48x`moYmbUoKu)x~Ek#P6zb$PkWdcTzv$yoM7nT2Ha3ZL8H`)KsD~`nIn*6l5>ab#-_!77T8^50{vkhUvOoawbGbS(AxDN5Ie)fSZ+QBKO_v5t;2pTZzqPBl4X8=AqCu`Y?-4kt0)qKnudXJ&*TNLNgvgO6@~=|MBNgFwQ1Kj?)FyYSkXY#2%>7%DrvOg`GlN=}vb-w~Q9rCWPk5sGGj@SB(b*<vcNFF>`D7_J~DV06FsWkBRY{+$ksF_C1zR|9Bmj))|*yWGC2dP||JJik*_CX;%*30W>fF5sO>|JX!;ZelMSns*`ASotyn2au|<w*>pTLQ43nSQzVtpYqTC&=$H>QH0{$8;MV``KXP#UxRHbyy=^v7;M+u({Tm6@XYD_#NDZ55;D7F_pr{)c7Ob2^719jpgn-R3(N@tQ0^2yzE^F7u{)QuD*Fa^-V{*D8wPaq`(nKS*Zw|zFe1CcVtq3g~ynNoD<e;(?qDK$3pI(Z2j0Dywb7b^w!E@GeQ`{<og?&Puh+Jtr96L?ubVR*Hr@gwY2G2Q+S+{0Rj?}DKIttH6%uuVxm#M~Nc}biYF3UiWNYFt%sd6jfD8UKnBIADDA~Fk>ywXeQ^`18)AeGg)peJ{nh-uLM^@7O!&1kI`8pUDz>=&ULE2<%#((si`T>F~P;_R>tGW<}UUMMlKwvU)^`Pe>pmst!%8s9$oeVI1P<I=cQ32;FAgU@tWdWz2-GOQ2?&OS+JzKfgg(ORB?jxG7zZSNH$pmkFiPXkR#aI|737*-z{y=J$%=Mx+<G)NL4AY1VME%<45*qL_iw(NJq?)1yrG!^;&!7G?3GMjV?>W6C_0Q>;}Oh_%bTEj4flWFcKlHd{5ZN!W5u+p6E%fb-=G)N}MiJ~1C&I=HR2|a9^ag22U7ZpOg>~K#9u&3bxn4Vq1@<8he){&Iw$lor!=RdL6p~$Oq^DS&s90U`h(%C;H&~2mYTnELui1eM>!Mq$J%wnWrZg&j?&2YxSK5%lV-a5Ej(;dB4yJms=T+D(mS3B)g4OCF`WHunOw^2CB%xc2!wNvry>>xTJeB0`jex`x+pXP-Kpz_?W-b%i?<@lQ#TnPacd1;*rIn{Qa@S-Oyc*EX4=HT{gt_8HyT?Nwn!;53NQFiPBs(p%=o|d`sdGeP$6$_S;YF^h?x1iq%$heCurQ`6<prQP&crrWent5?^JO}&+!J`SrI&SsB-yD>$3r|EOeZNyFt2=z_D2^{gumP$_xeqxX)A^?-bNNYOa%NoWG|@^(>N=uPvU{KQl+E2nCSP`lB<aN&toQK>6j!1Rd>A^qg*etV$N2Q~^p-MMd&QF3=IeMDq(vRP<}M1Q(<+%KhN}0724l6IL7P{vZSw;eYZdB*iB+(r-4PC=$wMi{=w=XjH@1oyWDBRg!SW+BLWNND;_{f$Fx$cYJ3?WrHuo(<pHpFzd#-qOqwJd+j0tTb!4G(vuYbD_@$a6r4v*v3MF|aUm-%c1V%~q5yE}d$E}j|2od{ik+U5sfb1#!f9u3Wi<iNY=Je#qCaGA^D9fozZYll@Dn&H|)e7=k$Bp!e{PKd1{a_#O|;()+CJJ)``S9x|?Ge*@!sOFE3gEoYS!_^>x1)Y0Xg72FBxAhyqOBZL$$CBDtt<P~W&2D-9!0=2<f16h+(BmAgh17ijZY4QXqJx;DL)RV<6b~+zkoTH&ow&5<pGpG{9fV=3$RN5p>rAg1DUzA`TlHH30SW8N*;5(L%=<z#WyCsbkRn-;>49ZHYaC8Z$%_1*)crS@6m;$n#XXaV#ojIAQv{RBnz^2N#_R*%K65rz)6bY<h2^`if{Rgl_28ig)UpLei@Rg(cd4a#Zq5yMSwrM!Vdy1qIGa582cj9DKI@q`>&E&C8gZAI5DRJn^yRVP<ru3KNXCRr0U(#+HEZMN3S$`Sy=C7f+Y{>24bW{Tp=X(;r-+VZ&#s;aL;-s-sK(Q2*RwG`hXTmrq;JKfie~{EC<_-&si|6}p&i{tYH5#r!8De}P@|XCfaut;Q#$XTkkSG0;;IEcAq&~KpA<`^VB_Xrdr1CkuLI1GTl#Cn7!hNL7V-MUa4!8{Ilsof<Cwz0Vo*yT^%eAeaQU0yQ)!P#)xVE3@(D?^V|0gMA}E{Ug3w@xl5S)2iZIv@$U+Wv=SsM7)5^$C%?m<IZdS9qf$0dF3ZBd7z13iTfNe)V5pU{1O%x7!p>YJ>aX|Gt8YBy<Vqd4SOeFrnAY<9uE4^3jy>HCUCDZv~9_WXw&Z_MvsQ;AQEOJ#`OH@!sl%tM^kt~O2W+Qn1cy}Tu-;Gz))|vW7m{&S<j-uqbpTuA^w6;H6`=mM8-_q9|);KkgX$gnXIb+_*X;Qp|G5;_VaoG1C_-^4({J4zEtu6<`2d`7{%LjG5fVyqcC;+7$=^V<u_AzosYTWX^VxLq!SlM)H2uP;8A8U~<A&g5?h=m8K<0fhS{XmpEjls1oZmLxtIs+54q40BC(&t&DvTssU>H_dsXAxmlP~kHRzI0I2FTZ4sO>(mOvQ75O5md7O=P<}$>%|SG$+SF9^ddj1&?yw`Wl;Othc!F0TTylkp!UlXB*IP4Kh#a(U>#w_HK*9;cY_fq=-eV&%01YIFB>>VzA*I?JCWO%nN2v&rd;@bRi#4};j%JYQ!~OF7u^ufm3+a&W)pNVCvT&xz3mE*$X&SDc?vJ%dhu9dgBM($fna%Zt5^&klHyBE#SB9iOz_J}^MZDWIqi1Icvj29fRf7E6g$8zs0ZHp$XFckLvM>R8|t9yN6nv7MNfX57t~IPn07!91-=zDU!17A>l^=YH77>~-!RdrQFq4x&u=vgQ{moZW7{fCBfwShvzBBARzab)4G!ULJ@>am!O5H4u2Aa)_(S1+!nF_0V8qi9R?*tK&)1jMAnjeh++7@CSH*S0$hKtyxV{@$DP@pmXya>`#P!M8f<}FnCO8kpT};fk+s^FIem4ej^r`OK4lR+UX+7}!Y6m*vGBd{;4Nbz%KSK#pnR5N_N4I)MpCS-))t;sp*t3Vqk(4|ES4@&=gq=iw!9x@(#jzTlJL+W*MSO@$4@T(E=+D{z*&jYoiI%M@w@3w7oJI5E%7uXpVwxu-elz#`GlDAKg#4&iQB=%yNYyCsML6FB+PJj_s48EH#2ieBanz&uFfr*c^X7Mpcrsp!trk5G&5kXU6jfSB!+IMm*M_ngxe687?1wG@4k`*iEc|S9=9Hph%w|wI#0*<Hf8Kyt><owYB6Oe1ctu&H840pANN_W)&Kw&bTvcO9JzOnzK!vM^C!*%SQhs7za`9wyL9<~moWaV%)P&YvLW@<-z|^Z@sr+%p2pTI#6gSvAuNB;^G#8aHo#ZRAZOY2|Tq3vHcvXKGbY50a;`|6U;NXwVKq_h>f(LY(Hm0kht1Ob5#OcOpD0Ljjt<speV=~)imf@d`!@eo}0gW>#7Y?8*FvMM%vcs#uAfUefv=WD(h|?r8xN~$qQPIsor|c#7+E-d1C6=*3MFRqcBFBBx!S4yE&&Yt39lDinbeJ;>lWDz|jJVwlMZ~<V<30T}TG$=PnC6GX>Y?8VW|^3*3@`7Lh%;;4dr5EK?!fc>1~G_ViG*2(5sd%Dm8CoNTG(b=mtUaFTn+tC-VD5xm2tdP1fD|_ddkXI=;v;Ywnq&}a=R$UWRzo{PDQb*`I=&3VV;Yno7cEnQvXd2KsXU04r729Xuk42(!((}1c;2b)WC!!q0}KX`1jl?(n{+5NecstPPAf!Ne(U0JkGAkH}qMaEn?TTCVml$Xwekxx1sSqqQ0KB70JP@KFU3_7v0z`0+`G<-W+Kv{|boTj}5#$lBw@uck)<LM8d#-cH(s20~EwEudbBvaG0Jm!W!AeA6xR2`NvShLFP`dc3&q?%T_3{$WN)<`-oJqY^vSMC&b~G<OY99Kc(ib&q#(>HL4p&a%*Vj6>%GBVGc`o(|!TY8;;BGh0HAl%HD2e=^HQ<lhn}Z@lgOgUt5D><~L2mivF$x>KOJ<<IhIsN1hUD;#6K+-`Q@4{ICd@=P4el>9UlW@0(qxkh^WpN20<1RFv=FegZ#IxA=CjqPV2NPWV`%$`nYXe__1Sr}r{iw_o5?x>eW0z2<YMxUJrn1thF?Xnmk2BtRJ6G3d03wa!6~Z{t@kOu3>W^RnI=g;I|{;E`91OxW!<wpu--mrM{YAyN9DUQ1uDnHQ1k#8SL;I=+kMBeY-t9t?RRTZs$(@;0~>f;|?zES_Z`2dy3}1pZ$DZ`h1_FbA|Eirvi)LqI1MxHujw2+9V6NxD}<lF09~H-qSA>0-I!>kz8Nj<T}rfC||KQFUrC1IbKfTxE_}8wboFo_0P%f<ynNQO9$r+%E>uCPwPY%jRMemXbKEYhn}$@6s4thdZY8RNK>L(nQyh{?U+(F0T~fmSx5ur9g_Jk^_?xRBXGK$Iih2fl-4@IJ(M7(!^@1$u|By4=F@^`3J3a&Q|mnsYpH9Dd{%bcp=24>{kKrwRj6a;0?JkhA|^?>;3sHU2=eV5zI<bxI~Oa+lU#kR5mLtKN=pWcclAdoOew2(-GDQC>_N<KuM@toCPSl2zq_M*~pZ@%F$hHFEG5I+tDB1R4-~aUHvu8mJ&`uXD!Z-c=mWAS7$1C1{j*`pSS!;Ozx>i8e4AUAZ4c0tmlexTAssDwLb}`>2$0v`_Z{tll&4Q@gQ=M*t4WNEhkB(%;H(*c*H|`oHNxvdN~`apF5O5azsPlp2+>QlM8Or4T~dWSH%p0;r0w?kD{#x7RHD=mF-czrC^p32*a{le?jxM$kQkC`w!wKz(;O3)I2vFpwi0E!dH(J!<XlYTtSbHXK758;~B_@IMg{sKHi}n(;0KuIb5;u+>nM2dX^MXIj!BEq<uWD(4L~3oZsBES?pM9E8F@qScWCJs>kJ73f@wS!nkn*2Yb;4$-`b1(VPh!Du<ZRH6ei5LfHjr3Z3s2*cmHL4w^yUktHMtY1Tn46Xhk4oaTBE27*t|r;e{%$W5Rs?uTPZPEQ_1R|p!tJ0lLI2>HF^118ff&jSGSMxNlLBuq&Flv=UlCiaNNyR&cO0|TA0;a818&#r?h?1&83J#Jum^H&lY_6+6<HsRbPBS<zG!W@+4_ns(77c2SeVJEv8&Eh@wL<vmJ_$BmQ<RvH01yI0<b2$Ga&ROWznK)tGw*b=9J8%48btD#Wfh^1ou{N?6{kga3uP)QHE@#|>+|Nhp0)H&%4D_;>l!8ve3M2VyhwA?Uhf3B=>9yHX&>V)6%%bEUceS9kEJ#i$tKPo3HGwKlITr?-RPy^&ef<4ljkHrV=G97PKfJrhjVH7OKZfE!0-Lqwzt9>N90G;FuZo5BRU@Z>s(OZFJ}5g)*P+`fp~BRX8jRCNBea2})Dsx!TP<@U8%RP>;Ehse7A@`uky00OF%bh)t!{Rzm*4kXlZBJ{cc@L=h!5HL(kteZ=??J&ND^Qc-?SQswBMso#G-l7**K_PJ}N*MJ5e3hCAED(ptK(3-}ntD*c5x=IhewBEP`qanxZlIH5u!t2#S)>S$X?3E303rN{@OZ|D0D8pg*m!SSTokWB}vA3!wNmw%DwO8_EV%4l$R@n;q*u4wh=B`R|JT^TIzWbO_?8bwrUBsPzK8N{J<7KQ^5iBYazQh1{Xrhs1->FKeBlkJAGu27q?i3J5q=wwUmabv4~6l|Z5=Kx7lZiD6HzlDUBGkGlBED~m**lqTcIReN-d>aXreNV<h}^Rql?-07g)Qco?!hkc&LU--+sun?FR>A?*u&uf1TesF^4V@j615znNA^qF|*(Z6#!8o9x;cCk4QX&OV_P*T;G5uSUb{L1O@h}_poFx*tF0C0qK_9^Pz_)mR3`fL87GQUvYF^^yt1RvEwNJ@YV^DTNtyWvCD26RRW+a<WM6wXe*lSaaQ*!~1;v|591+0?PU01RWaOIy>5A#bc8j7TvnO|A|C{0<VdV)bbU4Kc35_Eb4$uTdd4jV>gJGb3$hmYs^GM{Jq^V`^V8Y&)f5Kga@SgMA4*$XO%ECk8oM#I8aM2M|0&SRU;=f`?WZmMM<OR;lHEnR+VF@<4#qDg)r^V{@!^eI=imo#X%H`EQJECpQX}WFe<Xl;fGoMPhi~_>F{L%_(ZWBo%ARfw+w^2GUXLOe?NEs1s8`sqY|Yo5=29yh7m=_JILsJ4EtGE;0bVLu3rUkFhIU>sy>zPiXK%kiB0_cg_k<3zrU9D>okVjyLe%5Mj)70rnItDOT&Vpw)lR15^4vW!3rmkyxyJb9+sT@Sehq_YVG*hX+ANllR)#)A@XoDx!Sd_mc3!@A8Z-0}*(pCs;(TngW7DmGPdCm!sDLnCID0sEiiTx{L-dfs3HxU@-zKB+$@HH7MEwv^CGls|}JKUT`!bd?CXhXV~kHGn&J*gbVi{4TM;{4LkXpvZ55u{o%SX)|}Z>=A`S#NiepcMbL;?o!BP?efEQ02!n=ZoZo12xR;R<i*M-YI+EuW0`X#(yfaUuJ?cKdh9bh|Gp%lW$sl4;F>q({)iyYvrI9KxEH5yDf9&s%J6a&L#gLbbC|UCH(=L%Jwx43j#xU8A3;kJmu2?;1gsJnEWN6rQDve0GD&l@RW4rVkHGhM&rf#q)iu+hAyp!oonq>>>&cS(sH^6HOb?JhRX9#MOwT}m>|7R2ikfB1{cz2PW*$VP`S#_0z607TW)*$D-DIi8gQ`p2_3ux5rlPC99Zm?L{%@O*jJoL_Al8c1C;L%kE%eG2X#|kcIe;<__8_J%*kb+-x&D1C-ESTY&ITfU%)GoW_2)92NVoG>rd1oqeVVW6IJpZiFyoouXjvM-balJ-7s735-R`__(aWZawCPVh+xcl^EwA%Gtg=^BZ(EnRu^<4D1Krc(|VZU;H{>%!`ZqSJ%PF6S?M=@lPRghR=lRyilK`~n)?ZA=#OPBbA6?UZpIm>Bs^@{#KR$=NTR;jZet<>)0V9M9iu?lw|D={3<TkEW@Lk!0!4Qy2Y$dJ6HGyk3c6fw9l%e<3!1F=Yq)ElF@=h<e2Smk4=WXnQA9i<n%myH>-P0nvO;2YNoZ*ic4mkM20jcI&QZlvw_*)4q&y*vfK=jGwPt~5Iqm|1-dJiiI>pYMFh?qcl6g#<LS!4g_5R(tNb?0kCB92-RBn#t@?uaE<9dy#OlpI~w&*$JROh13y_U1E<#114LVvoVEdgzEzOKG(RP2m}^as{VtcEP50E1Dnno<EZ$3$g+DHo`^~p<ft}@5At}Cl!8>J@<c!sgpvWW=*fD4M(*)y>}|0RT;Bp8$zcJJ#$%1pgEBy~bzOkwAJ%IlN-nHN{^3a$L3LJ-@57<1lHj(TesmpC4Z>pAvr|Fp(m60x1XL6*+u}r1IA;D?6{KU78LF4<0JSO<Cz7IgA+@exlMNcQRmM6}1-f&_j1w@uWj2(+W&I3)D@mefCF3Jtx@pEcP235%LcT5pJ(f_KCa&vpl<+Ipw2{_E-OontKo#7eSK-9}VI*gYm$MKlyY>dLg69YUToEwnAfYM;qZbOmhThw_$6H`(_q8>kN1Y7h$({@3QATNKHkgxp{9CFu3c}4et@l?MN93z82Y++6l?95vzwB8;@L(7hPzPxi(ykOjloEZOQ~T`1GIXXzT;U5!v8*EGh!WF{v@LfBsU{75c5&IXjnF2)a8(pZ$ExhXJBe}DHs~n&2Do%Hx#xpN>4&7VV)s%Ixne!-)5Ael5|m&=q~mjez$lCM$r_l`A3P2AQ68Fh9Qys~Pb5n`s7$NmaR_>UFWjZ@hX}~vaG}7Ml@Q?@=j#cA|AFc0f>I&9hPI?A{R+qW9W~c#vr+K3za?QXdg91T^<toq%f!jUlMMS!iFF?kS;kN7<=l>hh&`51y$38}SlHy}NU9^GN*BZUxR&&`6eVQ&FMx^bsK~yfgr=cgzM*WH$_i(ew9!{3u4&P*wRt6AAU2}EkQ({PVm1eyB1R)EnsNn-2CoLyYtjKUFf*^vN~)&AAObo&B)X6vN3mIXUKpWL_3SNyywJi0L6T%wfhsm0L}7k-#oLj7rEI||lK?8bs7A2Qo-7~Qx6>oTmaHOBK1OAZAo~7<%_=w#A8uZxM;HwFSgwW>CX6^Xk<)p-vP@>LY3VEgMRarkxqyrI`nE_~F>hH)6XXVzdY<SQx-G9)JuEbk`#+^r-V?%WM5W>7jLg2d1bV?`EgA`H6WWvsM?nM1sBn_bg>m*_Sav(ffHuvy!((2bO5hnS>cga{!#ric*Nb>}bwokpF@udLg2^Fh0H}#sd{+C|pPG;@Y!B!Y8Zv&JKMYPvdPA*&o#*W}zIzs#S}Yc<gnL5pB0@N@ZBazYAKf-t0R7ls6Y`N8hL;{)n|nQVN3)FF9t>S0zOj~Q`2;fpR~Q6G(oQZnc{Ys;yem$Y6tT9JcLR4kq+1TE!mUw`wOyc=XUwiwav`_K9l;&0+ZeadfCN)2IW--JhfxHzX@vty{;lfSX^tFOPmugoqhnC_03uth0W>Y0#jLE`{OXyMMzpP}(nv(KcW^lUF{PfK@Wu^@17~(F|7KY5W4p$4s6FbPa@T2OFpwprU&WAjMW<`8clf*YPGeq%h*==Ta%TYYj^yQGqJ-r}DTg3zN+(iUzqJH#rGqG=ex2|=vv0>Y$0LIUwpwvo1>b+MwEOu=`H+X`vvM3B+0ut7vTkdW!CzWsZs_%)9XLOZl{hF)`R!OIHn|KUeA5k^OJ0z1GQzlIAhKYi_O5xxnZyhcZ?!jprg@s<i|CXYOp;4@^U=BoY2vK$Lg^lyZF97f?)jSPH3z4m3vKf#_>p7<$|bQ_8%V96Px)!2M%NaciWagt)QF%39ULU3tc^rpk?~x3cR5{n&g}%63U5!fUJ#gx=T4sEPv#}bUi!wPX}Y_6hPsv5<{Z?ACr2Hw-ou7`)?wdzlZ$SO^(Q9)Nk}4|ry}!|hCN+M`lF1*;=4CJh;Q)1qRYJE8T@0ox(r91a}s;zsF5s?dm@#}(aXt}#XGXd2#|5l>kF`$h|M#xSUJzA4?<+J&oR{N&B4;ECj%Na%08KgW+@NjtvuWcVhprqppID-EVfh?$j;&h3aiv73QB{_)#mmfbG;>gb)Rg{uG)Sm*{{Ki3Su>43*co>VZb8o`Vg^y`H15{MTJS~Ebe63<V(3@Qog~FaTW&PMMY4uOIrm*^%JyQA!SK7noQm1TugbMAo?I?Q!yH@P~|Ik=uS3QNZY}nB%vJK<J7-KTHLT(sOyd>+a=jAw?d+J)eb&QxKbpBGZX9EavDfVwhV&~keqDj;yX%25OeM&Vr0|#&b+lyVumEEO=k*=2u9Iin6pztgRLNDajS?YR62^S%1Y?@p1>0-rQn958Y*%$YG)&FZ%8f~xD{En5MlSGb!%8yuR_rWR!BIl5KjE%!Iced3qAqfDvC6gxLEEPvy6163Nf|vxWVE$!;0AZ@_B4#n-Gs?p4SvS<Ewa*O1Ycl<jdArdo|)mB_rJx(9@NEGUv2cQ|NNv$xqR&8>&Phe4zHr$?`<?fnyk=KRVf(mt-7q72c2=yK2i^y`Pz2njc;sy-|wFWU_BA<_B03Crv^CQNmE;M%!v@BSMA9+qaBFhg_=o;@Dk^LuA+)Z=V_q|0B8yD@~h4L%m5&VaVxv6KZ6La$40%6m)8Gop~h5n*T~stW4yM8l5!zAv3v)#B-Dz37+4{87J-tMMi{HBluZ+oB^pT$mbD~SmJ&lH;Obib5VdHrAcD49r(@ZDvTe+{-O6C+9o2?4gFCQHSfoDwWm*@UN^$HMSOWYhtE&6qT_O&j}bw<;-vZ<YvNgk!zQ;*aV3}5-L)k*hHAu1Y}&?22H?zK>$ItoS@_4BpDFh^VAEdq`7An93ShcyyiiWAmt+S;5E-msay584g)4_oWEfz^=TUVgPtKD$7J8tZV)$6}5?>LD5_YZ*qKNYVX2_uLQ$2^Yp#eBbxtAOb;y^eJJ0Gr;$rGgkFw7>SfP>s9+4wQg8F)B|aKcSH#?6VGL4>=JtwK+(@?C-a=yjq%TWjr3DmP}Z#WV`A)wP(?6At*3a$#Vbv{b2S70xnnn?q8eAIi~X|6ebG+n_pb4kR}wMrbZbPt|3I=Ga^#y<THENkFEJ(ftue-@T(c`p`Wv$B$IK2+3$cXg0kc6OC^SHQFc45`5R}Sq7g>g=t=_w2l|e-eC92aq;?m6+N=pMhMwA2-nZy6^$fkO-Pw%?=hx676Qm!SvWH6^zBUbAG0{ACn@)97yJ?)fI#%P*F;wttvKLQy^{HO&2pVbX7-&e^2SA~V(g^hl<##+`p*nAM5xRj1j6tznCDIY#&Sw6Fs;C_L_K1~0fBAktPscLMQyrmS}@0I{5rKBGACAR(T0Dyy8@mieMLviO-xgA9AJB9JRK=Ke)|a~({X-;plP;BSo(v>6u~DSeE(t!|B&f~$WRpdWa~lJ?h$r?4WqudSzI}}Jqkr{Ts@k2VZR^ut}o~Xal#yh7QrQThv<|w2dGAnLRqmF>hvCbC#CCh+xj-#)%0}vgCrdt{ia`KTYA(abP8ayB{u0`gW=0CO|-0BLG0LUq`zlvlt96f!Bz+cO`A&hDq|Jd7~-SFv$uD`%QI^fN^TGPg4;yx{&EPUprxgT%ps*|?s_UV5D}EbjWgpB4()Pa<j`??QV*zS1*bs47Q{J)>7<MoJ!b+4yw?ulLMj-{hJ_myW(5o-pn^ms3oVas(%g*9%R?)PS2}unY?}nDFu(X8w0~oTnlqz#DMy7!c<6)a_BvUmj`tTvV@#SQN0C}xhPs>RZ8ttEd08IvF@Q_}z;p+^<N})gz$!Z+ZJZ7OPy(F_4-Fs;4M0yj7#W6$D<h6fWaz9bvDst%+n?>dd%e-UGRc%uN-3k<+3$-b1Q-Cqf&rrflmeLoD+0F)03D*8?dTZfU1Q7M^<rLQ#$Y^CLtVQm9;krZ%pO$WbQ$+B;dDGthXbXi3gBNQy#*!c-6ZXFgL|xVnXYCSdn?snR#s`x%Rk<5ofat<ouWP+y1>dD?UnK9q(F&g*jN@2L*Z0_-e#lIm~}FD*!gGn(w+I?i9>Cc`q=U>L&goed`H6$G(kZExmh+#Ezfjy(@aa|tySru&^(o;q3CchgT|?7pa>{5P^AMa8l>>-^_q`H@sz%lebmvtXMJepxw&myI-vR3**Nexpq0k0A>H6Nr<u<s%8ROf{2{l4ph3WVy;8cl=ZBXYHq&?FVC^^OU^(B?QGF~MXyY`j^(^gW+34fX19#SX#PAiYsBo>Q;8%24S>I5F<Dz?)vGTH;@X)OxJDvQS*W9j&Yr=zjxpFz3<tTZ!w^UPHRIS$MGO@T|)d!diLz!h5Y>2WiTWod|w*><wO(TJzOb>+EusC-3L0_*NN^BC5Y!j6U)`^9-a~`K+f0i6@EEmY1sgJeQHBxPo^n5%0RZHrqcW0S6ZPRdx0BP_x??x?{7Mz&4uwr1WTn{0pT@?JDFY;?Gtj4d@b7mF%w}Q5f_$iGswY67>ELUFaaT|I6kGL^Y8z;MNj49*WmL8=k>nhhqcMmKIf?d_OA2-v*VQFBhq{=zAX_`3K({PZVjrN_JiVb`Yw!y-N)6{ADnq4+_?E6i%zn>lFNLBlz$T1CJq8IhER(A-4FSXH2><#N9!bMN-vN;+q8eC%s7ceXjNlnXb$n~BG8rMgHEs~Y>xCVe8(3ZT<bnik*hZ?{n9rO=?m$SND%gI=1WkFUYlfjC`qOjQTv&le}4C;f7#j~-%d@x`-8xK?;RJ)niRz8`z&4_U_qV%b2XEK%=!pm2GUvj)Y{JFL+K}|Iyu4v}ew0I6U&T;ha?4|spk1<E<%~CGEWpA4<zvgHo=-kWN+-syvsXpubV2AUVcSJe9M)<G2=5J+BZn-X_=wWzrB4s*dT_c6C%^wL6i=*rn-_o`<U`S@%`uS`=tB%=24OFy)Ga&Evb~m3IHtnt)zp`$&Q^&SpsszgL#AMGJP<^!AKm*iZh}(oJ=}Fto4MlDp<r}r<qmHFcI{(?#DczWzW=_f2FC|2nBqTbhqmJXSJ{VXA^Z_IEK?EdW9pu0s7*OD$qFMqXN}AxJN}FnxuAft;vU;Z|PDSjw$&E^nBuau$`xKR|nSG?L?xa6SPM1<id7YzY{NP5tvP8MbN$%sl$KKon$|xUAXC_%)C1uLdkP+-w<!2YiqiB)Yv#v21C_bA#$rAIJD+Gcj2@@a_d;-LT-f-Ml4Oi2skVrN%G*o10pvDG*fGns$fFKSjvOYZ_O(6%=r<@Mi;3Pi~3<YX5)POW1SRM(-@<6a*<Jmat(O6ilr4s`t4bP9$35xKDU?hSSoj3AodO(c&*ksb-2SErC%0Lo(*RAbcZBD(^X6DwUXYb!!>72RT?v!y^chw;Qj1z(`{Y~#Y?)Y^Agml*tjw@r<kY<_a)H5ca|A7sR43@;^+|#5_8I;{=4VUs=&LGUF4dLI$60%(XQznM2$NWj^%bVVs8xMooOX-+jm2yq0T2haR)6J^k_3VTsFUpcxjSsRKd*)D%T|~=rTG-Vf7E<pS$G44ce{uG7WkxU<Fs#N@I7~%m)u{HV*&rLaGFf+MJ_+0D9=IYJ1P?%X+NqPh)gXLx4{=Rz`5Ft`Sa!2@)h}~0)8T6UMRopcT9?l&FMA9ZKW6)#kKHD21iF9#L_U{HTkV)VZ1(kG<x6Biw|wNo$0MSQ`{7+)U2@Ef;fx{I&CmX9?J@@qyLSxe$~?k)R0eU@>3}SEmOt+kMbQZRFax^FmNrRWUER8BJB0D(o9W}j%}6H0_7L~!p4GmvHk#>!^^v$vYEskbkOOW^2$6Q#Wnc!YCu3#Gu_VZ>%lj?F(NTFk|5Yf!B$`VkL$a1epZ^{9VKg8g&TeZFnAyy;nXS_zDkAzo4IQv8l&Z`A%-*+4=+dq~oU;i7B9|neT>GkOo$mGSR;#Ja&D~K-%$)qI8c`^cOTUz=^*V}H($rK$xvQ#I?Juw7B3Jjel%=>^H~J?vm;Na){kprPT5;b)9umb#k7Jz$kyx-`!NSU*AzdsK2?`V>C_I`G5<+(+!H)wX;y6x)M}h(bB`9npfZjkhaFL$N1zMK|&1E?m2a}2FGI7z+_yS#)<Z^L=7DodHT#zIY(r3F?ciEJE6M~=~9-@i14Hl|MBvQa9XVn~eD&xr46SA13dgjCD?o@cvdGI)=0@M+aOc4sLkIH>A`e^0a+WG4n4%$#<yUCH$-$<ui>apd&?AI!LXa-bUl{uDY7R&nD#0<A{2R@CX=+vvGMwZmfoGDFl_F5mDH3RAxXFv}a4aZYvquQoRb&B2d+0{2<{H7=#xvOsVljM~oeOLTZZ`3Mv+xS66ACFOIBt(da-D`1s_g$sgQ52UrQL*~b^^e13QPlx7QBhS-alq+%zq=`tGS-@3In|QwQdYH86o)2qt=VjClcP{HlbW9N@|%&@L)2X~ht1ybKF7G_Hh#GL9GIx1Y2s%A8X1U?2V_O8NrglLT~rq^mIGu_I6)2y1E^RcKnws1KpPtwTriSE5Q0Ggjzj`M5v+w10a`O)APCpQf*Dj0fg(^i5FA7hso(+%APx<S^#NIy0ud$yvn&v_Fp~i$tPjWmLIGhYFhjDKh2sN56CxmD!UU<cg&+z*fB*p|ARed#0#LTfQT5VyuD^+*C=*BTInu`ZB&s?`l>4U>w+uVO?6L8qs_Mzk_xWp1dE_K@%GtEnx&HRLC)<cw(-}YMl=fc7nO*5jWz~p&KHATinW?G0?oOvueX(nHay7NK-Ojo#pPU*O!{6I#7}+Rc6GV`;J~FzO?FGC5F%An10HDByP1T2VQ%2>8$A<@W0YOqW?+2H0cWeGGV*&n^L?nohg8bfNj>^i{({<Y7dUxey4vTm*_Q&CwGknkbTb=*s;+f*f*~1($Nk`Egep)lsWWaEkFoHo2m=k7%LvyE8l$*LKDx#v*mZ}UZ+^MUa(k6Xy)gBhB1nF-%JG0rfbq+KAmR!GbjU8QHi^`~RMZT(zZR+D%ePdIB9-Sa8YZ<nDsX<IpEyC)r5%nl(+R3YFA?Uf`=%-0M`m_Wdr=2F@s6LOQnF%;8fl0(=Vxj}31U3oG1fX2bX0w_yL%9|=O=fcLL*i(Hcr4CRA83jiva)-2c4yxDI5|Bdx9Z+KyK7yod>rSK>*DDNg&PO=!zt)7=D=pG4m6RuaWs{Qw&|FnNt)KNcUvgM%AE72K0(#|XU{p;nl9bjY2)WPXRf=M-*4vJQoVgeIxW<(cW2GsV-PGbIHnLMwE|iBXe#;?r&RB<DJS#eimQ(=&eeAA*hZ+9=-krgUV2qrRDJAyb?W+E^=AJvAAO9w5f7k0sALvwvZ4V&4+BvE6cCS1#PNVUAd>W`)Aj+>;Rw{pkR-Hl9U=_@6~r=<VSoWc9Do6uA!q^t<NmXR@;ROAFnCD-{CRX94gh06Nb!?|&mTOIt`7>0aOQWe?j+e~<;&K4uT@yD$wVo2y2~|JMxU)K?)P&h83y~x2u)iovrv#P`5Xn>ac0Vx*arDY+{F>R2a>k1&F&~!)E~UfEdb}%*Kd}V5QL0UAAS_WO#m64h+SfgodNWXU`S_U^L*p41YRawoVlZIn9hod)Y>nTe9=VK6P6R!BVzV{Stk}O7ZW-EL1Gu7W(^n?xZUhI!E<Y<Yj;MUrI^oofB~6RS-yI^F}JmRN*@JEHlI&(=UE>hnzE(17_Q>;eUHCGmB=IG%I)=Tx&6k0QV05ucPe4fJ}CF)tII7)bl|FvI(VA^rUQ*HrKrf_DGMImtkXLCQl%@Vc)NEZ8{Vg|)!b#>6(-kJb{^h?_V(`z@AF1gy*vGTJ6N(?!SDBt?C+m^I)?k5r9WG#nCJJfU(8)JW2HyuJ6e-17r+1<`hToTO8AS`?bPiv?$s%2h6Q!I(Xr5J4+#;e&L7!8xPo-<;ewrRPx8J?-ZrY9l%v8ieRn5c(ZYuaEhH~Y8Bl9bC7o^ZGvMWE%ddroa<a;%T1ZwYlqMW1u%!Z93CPfIWH`|rVeo$&+m5fo3q*NCz#A|u?fVxKrVmjE*(#+BHMowH38Kd&O$K(*tuY@A2z7zlN+k$hk<St}F9AG;K3T3JF9Ll`ED@u@TY!fThma&x5(x}3`c1c2>C3^Kch;^W>N&DTpY62loM|nMcZOi!)(J*|^8~C@SRrudOa*xt)$6jA8RJqjz{QD-0@;TPS|sBg-LvWkVfU#eaFRHt9^54r1Okm^-@7J2wipbY3-}1$`kvKgaxsEcO#J(U5!>)WSjv$-F=7@$-+v%6g5DTzopk}PDD}_cZXo`b=?MJ=b<>IvM&&UWxC2yFpol~9^FdSm>(lHkLAb<@gwayGJ%s0rv);Q%yP3oOE@A-8KwGd{0vZP;BDh2i;zqtgF7Yd}pgTX>8EKVRVHw(aOfKx(fIZ+dL~Lv|*XrcG{cboWRw+p0VP0E><O2Op)sA31f8KGAwGnNyp|*)cr7M*|{zq6DPQhkghjDZ`p3s0o{uainz+TR(;+bQY9LJT(j@3wq{foZ^+Ule{zta8YDX)&vwuR6NT437M7g^z1WDxMjolWcm?8_OzRbT<*sFVxPq13J7HMbnbPUVr6>`NAnuL&&b7!B;lZZIk2xN_5|Y^0l#dFRO_iZE>zP4{3WmTh*6*?v>^9>s@z4ntOAs3}fgXfaZ1ZmShFA2mG)y<p0fy+^!VQ@FUFaV$_;OE6*nJIS0EyKT>1yyGJ8%!zLZS#4el>VC$rNx6DfZP3>rYl134j9WR5k6^ivvwi9>yO*-Pr2^Ei0bZ0`4kt*2;_-@Z$Np0{8vznI73{+uHhCXAx4@lOMbu}K{lJ_&bFAQ=_E%W*uyCRiIF`G2E+Ll!DU!=!CS*Uh$nWu~6#{$MV<buQB+=7veMntXzsG)h$_Ni!<lGJVpEW<6s%IvB-b4@4ow>&^l;3o{h+dn|7BCn@V6vW@Kb7w>fAk=TE2MO^?!9iQtXm#x;{9@mF;s#2&=iHfY-nr`IHG|?W)N>H2m3GQ5Z+FSY{N&QXQRAD`Nfe8tmoZXk>Dsn_rhNlSZq=N^4kG5CU*w69-ju%>mKLJaJLnuMmpPFsbV$uut2oMyoC47^*(DNzE1^bn#qU+$#`#Lm>1hZ4exo8K@nS3PkBs1gJrRsH~wpT0BZjagvI?_ujy%b%H6irb$DQmP;c<+(#5($o=^JRz-jR8jwN-^w0was`K90xV)?ZuN0l`&hYb)QF{_1}iXu2b4b#=ZAVtMpWm9Pk=%WG+Kr^H8z)FbeB0A4ci-!jGOUL$y%e2I6))-(!7mm6=`W*#XzWFz&S58RyhJS#FM^cr>uR$QsihvDw!JoFD_#rM1@~Jp}(O@K1U4u*5e+%o|q`$vk=~e34Z`emtAx8uU6A8EFHyy5>BKJDedLie)#G>=~@@GJBwTNH{t60f755=yiUJ94w=XE!Pn*fGGkjrhn@=u~qTHSlgJW@#o@ohFws9ykpr#^>3%Y9=!`lW(ghynklu?bz`oys)&)yL8f1BmSJOxYD@!V2Uowmj0D#r&;3i|UJtX1n>$&N`076R_7O$|i*J_I_8SKo3Xr*dv)fZ~(%GiJVO&AR5A4cj(z1cTt=-tj>rL2%A}P*I`%|^R|eLBc|xT<yLuCv2l<Y)WxqeK##k_z`^xBra@lCu-Kr1m=c-6q1ENHnGbG(m~nXQ9LIdNomIXL6t5It(oBVUN}5d1?!-Mxe|P##^9MhoUnPat=Lpj-+R@@li_JK!Abkw30R#z*k_Q%4O)L`05~j=OK?PYW;#`08v%8?oM^lo?j0z#}<OBn>oUr^p(mhxA*X7lXd;c3*geKXFTbX6@X5l#)*MSFN$6T(aalz5Qw!Tu7Y~R`w#1Zx)Dr7l9&0;yB_4&?wX9u=5x`!+RTl@SHm+gX#tIsqOF>TUvy3YNSiB6JfM2Kc%nCxV}0OJ6RVSf3iAwobxp-j8e7r}9a33x!zk$UGj1MWKDFcZQJbly!kqx)1m1IuMWV{fXny9izJkPiX;y7ol4#l%4sXlDRNlCDg)v5|k}D!A$%uwkeRMKU9JDw^hs3NF8;7Zn_S1DnGGz`$PKFn)>1NN_n?2_p~C)+|#Tny*eWY${U0nN}8tx=ut=L5H<eYLLOR8IcO8Sq+jb3QKKB1+B{XkGhizy3#G}lANN=k|jep`ZLr#cJo6UV$m8sm0V4f%fQl?RkJ#Tr3+=2tZ*+E8G$H8Y$4crg?u)eFdH*8=5x(-F1KAHZm(-(tG}gE>{!{wfdG4d;4hSf@6;E&*_H2}Q3pxNXJiKzofODg^|cFkhec8fbR$9q-4-r|&I71FG|e*EE0S&3_MxkB@BZaC5`n-pmj`r82f|EGJ$EF;$=G1WYAo;JHm$JUpW<UBJ`{Se;xXJHfiTLh-)#cf%p0XaIQ1~(2`q?)SMv~9AF&seG~!t30d1-Iz=MpB34I$$Y@nm%v;8`bJ6VXWi1q4ge$j@c7W<l<t(|d;Pv|H4U^^U_jrG`}UC897iia{Zp(fnlg=HE7mK+d40cfZoH5cjcPR=pqRfEE_j_gI8ETx=FJ_&|R+CTlE0A>(j@XJGx62z5pJgm5z+{u>rbPSdTt4JXU&Cb9PO(@>fcvBi&!1H{ZD<GbGU!BC^E9|~#aFhp4Bt);wy<&%7iH-&qT0@wlwAi@<-~BH`@Me6<aZiJE&iE(p@NLhp1Ff{c^xHNe+ZJYT8Ap=JqH}rV<6!+kT)3Rn%|OBOe<)IFa$J+v5F}%_$lsAd)pB~Epil;NAE2_~zW}Oyvg?yX!sl_g2617C!kVO8_o++<mxy~Yg2YK14iNkP0;x7#RwVT}nN-AO-I7zpnkZ`Be#j=oSQ87&S~$&@;S?MG4~YVVEW{dyzz(D?Gl}i_;{+a04|*JmI4zT0LF5^jpdj=JCWLVYbeZXK2578AIK+e~PwCH5WwtsXCK`F%$(a1o%(`g?M1AGTsg0`!D?5gtxK?Dm95XDG@G)V+2Yx~uVEOg`U#XZ$%d1cF6bjF)CD7}(xCo>xVDX5_a2N%AO-}jNv$)!Gh%x2P*l5E4*+EW~DjU01^;YrV#TBm#I0u=nlI1yHoh$I(-2>8PQ<xb;dG_vH)GljPW-PAG*KbxBx2}rUrWoC)9Ef}w5PWcXy1^=2Qt=GJ*hrV>>NjXL9wi+lxH3gK!|R1)pl>R+Kr2i#)F?5$8Qnn?`|HOTDB$UkWh9O!<1JH6$AiWd-GUe}xOCWdZ~Tc*n>PCYc~B7k4G@RBC%|MB8B>&KL_;iCdlB$qPuHU<iiYibmdu;7i*EC27``ZkbDVfTlF=2B&&k{w_Xq(1XRH7MvE|mbJ0rUvLKQ^eIvGW}{aV{<8KA2yh(C?Zrk~xw+%Z*in2g+3IS#elI)Z`!ng$XgjDXje9%A!y*yaWZKJ^14{>$x#(0s};2f)qHi24EROm)&Gkm%m90=RMX3<!GZU!}*`fB%0k@m3IR(J0SVKj&3wGgba?K%g69d6tIe(h35XNA@z2{N>y6yFO!p>?CY$fjQYh0o|tVrW3^>yG(&+g@}x?dzG?1medO)h{RO2!?4K-2)Lk7vKG^73*WTjgX!D`TC@#~6ttkrYfMR<NX=b*k>M2Ag>#oo@X#uNtBtdY5P)H$RBQ~rl^EcF%g{WN)2XMFp@OlzpL-~ET+#4$7Q|Q-X|Po7DgrL>!dHSGE$N~D94?ay8Xb6#{sw9f5mQ{yZ5tGQ=*1ndYa6E)FOQJCv0l{K8Q*4!6LIx0hrQzW_jVzUc=eZVg~X$xnxK@Rrv-+s!(#Xw6VHI^_Qf!2>4C5R6-Jn#a(m3dSq=tpHKKuVRVMdUkz`{wr!V6Wi>*rD1QftUzZqL;k~01moWxK1c60=UZv8px6Z<dXks6@PUrd0b0Ew4AmW6b6Fw#?=k;?z>xgVP&f^~ELxN*7hR*|`zEZE?}xZpK{>tYxQqyy?Y!{oYu(3^3MfJ();_&IVzn%0l&j7$Hl5nLQ5hqf@L95R|+=_?06a1$nJ{LcWHbMa=Vk+<krFuXNGe>8z@8$7wt0vi&>U@17>l7`<TG@QRyqT;ZjYLy<Q4^YKOBiK>`g6MIBf_A{nFl+#L`5B0rtAY1ycZk{a$)ZuzYc-c8SP^o8!$-1=3}%B9jse5!P97miL?TGl3&r=4<n%)=&~MO*&9dxGB&DRLXOn>N2%v<QFEqL?+C&^aCPXI*O_1hQAOXUsWf}gN<fKd5Pzy8q5d61Jn@g`I_8E6X0FK)zn^e6i0GtlpH0=jHJjSG{GJK{SxrlMh&+w<6BGOOjGHC`q-oOXH`db(~I>p^I-wA^i2QY3CxBXt#cxO4!j)+ckycc^QdbCF0ofL2}C~}s8$NdnM$sf?X{C*<MZr~E<pYtL3YhKfbibd*mgH4J)#}XlCBw9KXvg`Bt5B?AGtV5LNeB1<8`AbWf|HwNgSQ8dp#ArUsezCPMaYDrRf8B%`k$JpXw)k-D>EMw)#HK{RCcyr!?~G(v{sl00Y9-;{@QQk|zR)VlNzdivzfZlKaG%>BF2M&||Kz$~pnz7&SesQK&bpjSdr+_f@qb!wcdPf|5-@yw$L5!fsP`k-I?vXKa_nk<^X5-PiMwD0M&)wOLGIJ*?5-gr%)ohJ2%?!pZlT+;A0a*=yef#kD<*coVVn3H?H40seH6Ucf4h!U4<56ALxwbO<<|iytO}hL!0T&D7!{Vo!W~qc-+hodf{Gw?Qj2V`lXdc{W1h|gl*XnaxbNEaaQhlpDKx!-5jp~g+|GU~dQizRZk&PLK<(3r<<7P96lih?tQadwa{_&+rRn}Z@DBqUzs_3;3vAIDk$NZ)xMFkU0p!L9rqh1CdQCCsFQ9a-7k&?Br#G(VT;|u{K&QLBcv=Li68f~&zpKMHN3syb4Ssz-p`wtOR23FYTip>7+MMmr&?16CP9HQk^@!0h0;b0#J4@)GWC+GECsb5qw4|o*F1mBj3nBqm(|R-0I5A-Ej$_lj6Tj^Ara^@i**cWq#oCO=)7kNZGm&K>LWuxHZe#Dn<V8lfwQX8s5)Fj3H2)hasLX`XMaY;B@3Y~dT=o}7&ZC-|bOXl{4Nga{CfYa=GsWn`v7Mql!6vCjGgI94U|)EdToph~46dAkP|yOq{Z|e)`=b26q1gMKlu@P<Bki~_3ZrxP)`4pMhMq3Ztz;(dXGCbmtkfomx1iYS$yBSfc+~KcS;4_fjx2s?1c7HCriLBh_hP>nevS%|)mYwk8d(+-qy5XrjH7PR!|StPd>10KtX;WSj52Pk8ZxM%v#Ko0uq{nyzl5yg1f1U8qpnHczqKOE_<xb9Oslz}H>o>3J4zHu?j?y{wu%K7ZsBa25|lZw##$W_{L*YQH)(RGet2*5fGXhw&dV@G$X&n1JsCAcX8RY9?0W%d0MRbUj;LEJ=DO24O|XZ#ju=9e5J5DA6VBO4Qd2xgfLoPt<IieCGxGmn&SQ+wq&r@R6hmATpzS{E8dotXD@tOTyGvLg)~#O)xwROc>2^*x5RmSa<(Z9)onqpJDX}8}`mf^@q59OK!%GZK?8C+hK>F(XO*h__HV#k(v?g%FmIUbtPM+7m+=trQGa(&AskAy8Bnw57fX}kZYj;&SUYkvrW5T<lu_j>O=!HgZ;F+I|rOvHjk<8jSp4S+?<91o)*kG)~<vX&ra(@e}Otd6`(M207fWY&$tp?~`gWO_8a=1RvTjdox`0>YXH(aD0j<$FZ9ZZ+rPu#&PHZ*9XkTOxV<Z@9fSKMZ8_YC{@!AI<f7(Z!Kn7@_(EW!$s+xtE%3REMxZ6U44It|JafneH3v?4Uz$P)f7-)wlwACIc3o1Zs_Z%3-0A4=9~^D6iboYNAw#M<{Lw`WQ{8v0j4T2Oj)wb>)Re-F$)fCsnnd)3T6Ju2Et&q5VZPPf_dfwB0Mw9Ex?|7h>sQ0{ew25vv0b`z<Kp;W?-&^pE*;f_oZ&feU3cdCB@B$_L<C+V*7_1=f{@+G1LoG$0@-$-z3JI)bTNdQs`7-P#J#ep)aOCp1p>GtGdSfRoYb&5YenC=4vLh#>-y?xgYh>>xm6cucHpaQcP<M$X~-3?<EBT!|$b&Fs2oZYjeWh9}Bm>n?3cg#*amhp1M7g!{ndiiz$+aXDWv-r?UQ@mA8yG?wDa4MPg7%Ydebng}!txgd@w{8?GPR^J2McqF`fCRmKgoG0VT5}tVa<Y97n4ku)f|C@5=%q@PAQpABk9AYpU@Qj%j>JKRpj*U+l#(cKd-JWGd_B+M*AYlGSenZc7H&|*-x5CtoXtsF;V1A&*)0+Pax7$wfa%u7VBsl{QiVv8uw#3tj1rOcdU`(z3kQqw_0ooxs~w5D-_Bo%2(}?g5h3LKw-X1XRPjwr3Wzru{-~?;=sj}*EZn(|3CR>t&Ro?<@{$yfkMINqDwwB_$asjfP;2qBX`Ke0O>UptlOS4@m!kXC-14Zgd>5IKn^{@^Jb`C0PP2UaSLKrcVwSK62;!kl{9B`WFwO!Xm(S0uGk^)|>aESRGwi<@NYBiQNgxUQdLb#p^*>k%br^X3%yYN?tbh*kLs7Rch`;U@^xpJZg>aC&-C2<Nt!PT_3`@E|GZ?yA^HMJl_Ydj-{q(}GS$cIly#}~;KE2{Yz|`Ms*shV&S^l7T->MMB?J=uc!u={PuljmJbfb#ml-jZa!*I~Lyi7y#8hz?T_LG7_Ha)D&w3k)H0*a}2mZifY$n`kK&3L!?o*~&ho>rLkpk?{;hX5#|1rHJv$bBeb+#7FWUPYNCa^x2C{*DB|5bvQhxK}KO(YN3qvHA2XuP}-f=--p%5s$RXJ@Q#H9oyA{yME9v+hW$POXjop=?I``wQR5hVx40rsrfu>$p8KVg`Ld)%$EPXK$h%S>O%dbOvGk{CuZU?y%a<j^c~b}Qf$mBGJ)K5Q)-W0g{{zkDweuBU}=K$>69({A?%-+^jT3xG<wzpC9$XgQR$=SgdYh?%aIb0O=0%xls0i!1W={o&iMZ;iREi7o6}q?M5%UTAyCp@egfm3*fmQcNfqf9jKE`&I{a&m29^ABbU^u=E-;{Od!b@G4!c2lTf{W0$_)5cr^Zy>7EV3lNDZMR4^0hNE?OQhl4vBrLl~;N9Cvl)9iZZA4HrUNTSXm30o<zNuR(mC;nUXwUan@!SG7X<cIvH)I$;+Q;y)X-LiQ2risWhBi9nCu$59a$w;gD;48PsP1EX}6)%lFQ1esBy^;d{%y~D@2&tx#n^0SXhayHKVPl5v9kcVkC478|Km8fr41$J5)%4Oy1S+xB;?I=*))rPTm7oiyO+<%JloKC7w<l@zDS|oaA!^k%~qPRiZjT#(Wpa!n?cBBAUIybK>46}5NNgAdj{GBe}calc$`;loR_&e<qPeu7;O9%%wEuVq!lu0&~)^K-&XMOAc%WO(QFBI6&5Uj;vXBTkRR!n~L<Xj^MlqF4bMv>IbZQ69M&6@DCf(Tw7b7!fl<jj>!nn<`(!r%bzsBHy;MvGDy+Eu3sRA)M`L{@@$Yk*>D@gYa1TmlvLqCWPA{pH(#g6y>XcQ2x%bhRioMcjWj@CEC{gbGXm=T|F#Y&=Iolg1cA%|XI?<V!okI{n0^d6<Qno^uK2IEVtFNn8-B<<B2efSPAR@7T)aTm6s}q49TiHwEsT1|ge@u(S2h`iyN2TTLV1zRo4<-+V{*FD-xtWcc`4`R3`mLuWEz4nJgxElVCQR=(DB{w}97`J$+F@*ZU&5LMryxc(2N<VUWL1O+h6<XmmhOY#K$ns)u8anUlyGMi&U4Kav+>$rXdKXjW=l(Ri2>2GS6n};+u0pgu|u!kI(2B9}0U?Q~TfM0UbBctSvW&TPlHUHYF75pkFJ8)RjvnzMB$KXejQyArzWFs(zq><QBi3nG`hkii4_%T3*Of<}YMO5Kz?mh}V++|PSH^xpgJ74(U9}BEv$I)Q4sjj>C^qr^oYNBoa;u22JxO>!<AWicXf`d`^>-lUqXv{B-lQ03K-v#_;Gc)m4I%Clo7B&L8pjN=(Ml$k`OzPAO8qK?03<I_@W>eYh!dL*i03x(ST+S>sx{^l?%NsRAv6kGD{b4&F<*Y)UT#V_L{)d>P!zQ=kZm^S8u{H0p<F9wQJ9@X91}E&%J;rx0F5Zw)0DAlhDtIUwt0=Y=VTg%jNDgnR<JD2>&QLT7L-H?)033@rZp=NIVp5+z>oPs6ewq@U$6EgebpGB<{^A1uLu=;dxkrP6Q%Zd}3v%xKbW7JLw%wu%HrY8`JI*sk+Se8d1&r;;5QK62X8F^;Q=iF&`4rP#UPh&Xvxu&;rr7>Y1(c2)#Cjg@#LMlg`c&otC}+X^k}3R%Q|B#CRU~YLp&pUzQgBDOK2q$YJ*up=OodjdQ$Pns#6xzGSw(CUeY!P2V6O>;Fr~Fl3->~n<Rl@UYdA0-K@Z?OQ2XHN>vJM^GP|e#wf!n?PW5J9I`qrn7U|lt4wkYx<)ZXc-!N7xVzL_>2T)=r;uLX7?Hu~Q5pQ;ZT`MsFPCy`psJDkeWMXSD=%#IdmURW#T)3bzLb51MK5rN}g^TJcb%E++t8xp>nN3=vC9|__;#MmUI!;tfdcNYwG%QG50a-q-o1<N5Gn_t$bAX?psmeT4RVl*$rwoIRgFv198KmpV@55X(j?iEKB_gE+9)<=BK+PCz`boZSR*mmO6t%u9!kO;{7%`Mm$XuP4@I^;>5|bsHj!E5Z4UG_gZl6i;XH-zaXTS{EX2m~DF*cp{E<ch|pvU^au2sR3_jQ)^GtXEFfcC@q7zh)OVSUYg7^$!CEQ()cl+WGWwmM&WGsI|M(TQ(B?L>%iaxZBG3cRfO8pSlAIhEyK*tOA~o6=%V7nQG7)#^UI%NpM($d(B;8sYAojSV5-YL%PJgW}xWMOxE;xh1sZ-sk;a_e@6_jpzV0-f8&i^c^7Sud`5C`i5g!;G;07*>i0K1jO__Xt7~-!zDe@!)XcLr2=u@z3Z_)f;dlR-sknKls-q1u+>OGtJQZ)JzlW-2s3h-N<MUl26V7XCZ!SfUsx)Iw9$5b)2<J?^@BU)ZqzerbkZZ`<63ZZ@a)d*;m(RhJ%oup$AEg`R7H-wNf^jRe5Sx+`A!0-x=Rp@TAhYWaBn=5zM@*cMO1oiO!c804lvvd`pAhmQjnf3JZD5!!mfFRT1g=ZD<1(GQ}k%l0}9mWuM<dv1F+{{Z=hoUfc%*YeZ=F>dseh3FzU!Qqe0(+bcYnG_7ND-xY9Aqt#v&O2n?>(Lrl1j&?wL>YN`-1w#D&=*oDAZC;iOB?)A~n3wk-y&u$(1;=Qr*nITvvUE-eynuF1H!umh2qCje=0?*6ZnWCA-zH?Qp%6HahIx&mso1+*mEMF&Ee>q)_f`rJnl9g3i&??!xh7cim4$7~gK%+tUjh}UM@Jiw&E0~*XATMb6o3tovwZWAj+4ZP2yjPw=@;!J4>L!?3zyy4uoG37dpeM6d#AOsPOkHE-O022rm)!zXB=9Qgg1vPD63V&vlZ8W`ENLpZu_^ZPJz6S#%CCxA?(O>sL5l}cRj3Wbqx}stPD3CGlCuO6_;lWT_978j#gUhy4o-!`2d<-Pv}c2i@u-yo2^9{-bxc=#Aad^YoqGeY@D0AYupIIu;|C?M(zfS97ZL6?X0#k*06+KZe3<#&r})%pBD6+raAbWCwMx}dY++4X*17g$vy6g1lb}uZZ1D=`58Om+<K*^rb;{t!ydBLc8h!^Ilq$|6gD`6?k`Pn@r>R??cNhB1jK@1aA1#yAnx<8bjPk@tYVh&?iukr5=FdkfODTKeD?&*KkUb7_*XOIyvEFgf74m{x^<6p3A^#9OBGd&M54MI`uv(8Rmxh$%wk-1WYf49&t{m@U)!5kB%edg{xtA^#_#p<}#4?NW%dSgl6R;MOprDdqIrbX?&>OQ@1qE9>Tbd1epiJqjMN-3UQqX{rD<G*wD)Xys#jAN6^yQ$L?AXAD9)h=Mc|yd!;~Z~#!HonWyZYpn%OD`S1Nb^CGJ1+89eR-7sqd$;?aubcpBWe%O8zq$t^dLSc_=tibZ3@aTrmXvQnf!&5ZokdjdYCQKug=GK!K2eD?E8~WV((zwwbwnEjHj(LDafbPcxaU|LFla>0EHFlu|V&@_i&2<8CB`dY%wyY+<v8X0}`TU#oXvpc=%W3J8M2xcZ4D!wCb%cvi85;p;@GDNcyQ7b}rZ#s?jgSCSN^MK1vWi4nc}p3b--HJd-*THM7Vfth{X?nwx;zp<?)Utzc2U2X1~%(&oE2qzPWSInk)6spwGSspEaq)N@I@^@e4l`0488?}??sTt{~=Q`!V4I9Ns>hOc-svS)R3w9NvOoGSOx;w;*0WRW5``YR|x-crCa!gSLVF84W2QHKKh14|Np%a0dI36(jHj!KRl)Oy{uWl2=*@IK6K2f(EuklqeD@qv{jGITSE0Lw3%F08`FAyCI9Vn<aBSg0rs$<OvE8q#iBgoC;bw~=AzYq}y1ACLjVH?6O<djQm)c^gSZvdnaZY5%7fkAEq401FWvS#gP-e35b;@r~So^YD<0=ukqh}`B80*!-Gi$T0aKGuc2f@eqId3J<VA~L{4bU1ECMS!s^=I@*GAvu^BI&m9x;A4$oQ>Msr`sVQu;5&=tgjvOCJQTQ)w#K;Lc%-JvkCVgjqsUQRJzfHLBY^SChzcwKQmWo3fk{#K<p4}t;JwOF1=9&k0iZL%#70SHrjGf_k3yuyfPOf5K7@fjjONJb0uZ{Xli8uKPZV?$PP{-6rBj6ls+Sz=JNgsfRa|5I3`!*U=B@!miO_vn#M+TMeKLThapau9fl8N@FPbIINK<^9m&C6;pup$~tbco7vv!FradOaKS%I+{s7$MTli-YieErlN#ACs_?W^h3K&o`Hx*d#?$kYiJr{X+8a7`wo5^B}eMoZsCo=}p<`Ob67?flz1(@Kup19nh>oG+u%Emyc~w`5B!7Y$i?c4%~J_eQ68l5b)8U7Jq*`Tp}Ro516N7cVzOPw%M?;&)4uc1u+--YY{Mb|v2~1MMESVKPOnC(|E~PQlOQmLoh*wM5JP*m6W2q<MsI>B^mIH`|G)l7J;LMU+-M^b^d^Y{s53bobqfNmW($1|Eh?3cDS7yV}XMz2!6LJqQcwmf0@Nm?W?k(9Gp=_(D<R8o2@4dcKdvtK3@nciW=Mkd-ej>-PZ>)G7i<-!aST8CHsbH6P5S-FUCo*`#ib8eypGYS;}`<!YlMd3L+bW_t1Ie(xcDtX4|7?K5DtQG4#1b}hN*Cc~Rr=2nAXQt7h=XzIrwsy4xP>#{tgA3`Rj-KFm)2fWA?Uu-Y2mfBI*aCa3x(C2_<ILcYvrPfBP3&I$pAO}${-ftucRxJMjT_rSw;gkY!^q*V&o!Sw8gw0{bcEm@MSUHR5GfG349;`^t<`y@BWwxA70|S~CziD@ErUM4bjRRS^?Hc5l02Dd}bYU=?q#|(h&j4iqhjmhO*QYi!k>A1xH8SD6EHVrUZu%PGbOrB!leT~C=24aK4EubwO-=lYe9pyK(8iei0O?e#*#Lq+>^Vw^kC^QsWLd3?^t*UMn+P~TG~d{bR9d+oh@Ne3AGpF-v~MUjVB;<tk=Ihjdf-_{HKQb<OkkD*kL0dvV~+z%!wxJd!Ilw$0JADJRS?wL;3q9hdzg%nJ&%7(_T^pM@F||P-g$33GQA6l8w6U-SQ)_2pbi}&QD$G`@7I?M7L(!tv1~^R3*-Kw0#IsC(UBo`K6L{HjX6P6>e~^`!Fq;ERJ?F&z2<h)_}+FsiBwEAej-`)jE*>s;$ozY13P&{&HsFFaDFOFud$p;G7|r($@Mt~O}K{Ks7ol%)j-}+vGJZMjn;L=UP9dv$Z{KpsVH)%CUw2rHycqipIGre%#ivvftVG3WPhVw25{!?{4#vw;{_guSgjTV=?AJ<VpJdCoJ=8d)=59%?qKy3+gVKYMN(KG^XGuRy!5G!()qZ3B^l$+DV)oD8TuFw%5@XpiGx0_vd`egWb`$HOw#_hK9n)|C{t$1WRee#w(g66e2Lk@Gv(*KOn&ert*&Nz^w9o6-lu3c600NrEHeV)=Tg#0OgF?XvD5}wv>63*GaD~euFVq@(WkY}a2Ql5Zu2)0Q$uIUSRxNj#{Ad33EG<RSFq&#^^$v%tyY6|#)s~p>8kDgu{6%iPBu->#Vi+OSHy3}9K?-8fauLv#xn%K+Z;QG!M;mS&k*YwEeoEcQ{ThBqq<u?zspbapX!y0r`usJFHPmi^W|ZVeob~_J>zLgsW%&O6iA65#G=xo5-@oKzN%R8S0@rHe(e7OQrP`$o?HS52loo>NJwvI${=sDna+=e0pT_KX^9f=77t-xMMA@KpRZO(on@Cnd~bF-#0)W&VC>++tW7yDl;zI&&U=5ym#YbMFyFnEGp5~_>w*??cqq^++TOSky~VJl$urzP_>AlfcPYmDH0ryqSKP(=k6YgruU5t23KSB~-8hh@gsz&UG<C+%RO0xR4tFIP?Tq8{>m|KWiEZE5BtBa}{E}oNIqpE99;0uqlTbwz!|oRto3pUfFW=%DZ!p%%L9<EB)1__!<+oh3)vJxAH~);^-*ns9--~^gG;G2UV8@ELH<(if*AY0E+5xwAdz^Bi?GOp}2ShU<mzdtnqFiQ)Y$yl=+y%cW%`Q0VhmaF|SII~$W~?psMB8DKxyTi@SQMmmMzBh>#NlrRG?JZ}Dj*~~G1Mh|wcJP8Uu8%}JJ@@EvPB&RHnD`7>Ozglt$A&D>I5}^fM=aM90!tevYlFJU6y^9x*OT-4Yr9jtxiMQn~f;;!O|QN^WM}54;Xa0=WL@1MJqSW**qI3O<a-fx$@2T^Lwtdn05vW-bw24r6fvuNounykHMMvmsYDya;x(&>;RBOHYW~hMZ#R|(;U#P@wAEq98NVn_=>!hu?Zo9iu$-aPYfNRNN<slmQg&2p6kx5IN@}xb8*fS#z2dxQfP$3he9sXF}X}Z5%vzC=ycSdoj=33=qb+$$Rn7%X@IXxFj)|7(JTW3C?omm+-R!_J{RQ_k%@b2-cE**yk_805XGIb?wkp1uqDp<TSQ}4EEbc>QjSwW+)Ea^pE2}L9unMVqjg@0SVh79d1JYEaE+0z&SB$Gj{#s6-}1`fi%xof{lmAkE9lB_5~xE<a1xco6^PubvW@mkJ#}J#^#xhd_c3p3r-EisboK#L=8HtCXeeE{@D;mY+ti;wFdC0Pl$M+%bQ~cM;M<CAi-47ZPqSHHohjzStsQ##KFRhHq!>hISoLWq-V+~xre6~)RamuCFN<1PXC@Rpe`#ZG^~l;}tX9^gVXpei_%=^F3GtbQ=+=d^OQppVBpzCWtY(kIwd~0Apze9Etfmv>lB;Oi8uGxi45A$d<AQNeF}eoGyh&_jqRw_P+?Hpx={b8v9hmsE^Qeh6-U-$Ue~b1~u|I?l_@oqOu8nsm>Q#SidGY()Gdf%O#?AkBPYXv7p86ov#lBAbFwLmdtCQo{`hStwkQv8HgUIqg?vQE&^N&R9aN1A{I_s_~k;PVwD1)bXG)0DpYY>OZASU*gezE7clB>vIaj0$}Y=H}o?Ic*FAOjTII?h<;d5@s&e8dvkOBez%z?L~u{K>l7Kye8e^mYmOBF!<-yTF7UcvOfU*hEr~Y-m!A4a9No7EBDqTzXHMnk~!hKC=Z3EKE~RrgqCMMt*2x;vK>))sn$AMgrs4K+Iw2sf`@&K1$*jYP404Y{U10mp^*4rAG#xH<)Z$s5<0aZWxY94ftydznCJJ?wpIDOOkK}^rJP9#~LkdHG}RLO2=nHq7tS76D-k?zYQ*3)h=+w2|Dd7R*`M4j_l&Q9`hO<i!4H^9ErUn_-U3TE1k^RT}_MsFE5#$TTbhHt0TzP$RZPMbQp`|n1O>U>;D7*GKMZRFS4kua&UTqio;F$-l`)+lsIxPVFnrrE~uC^CmDVu+e5IPvBnGba#jj1`hYF%xTrc}Uk#UFv>C;^9!(NVl{-+<XYNt!q)_wK6F@wiZlOaCui{ue3t_z>!=`7vL*77|!<&IZ9f)qh)a9m%$X&`(6g5HVzEylUp%fmj!80H`a{iO37I<xlLM>H=7OQBIe|*D2j;*e&8{y4X=p8J4M6qX@X?d$2`ryAAM9a~LC0JuQf&`IXIm=O$>`p`F-Ut*lcAMfse1_)M)WCHqy-Y}3rFg%C&&Cgda#M1^s*Xp^Sy1+SGTK5km{Vy#{8NB~2GkL~sV&hGC>smud7^TEBo7MUXQIul#Qw)ekiPW=)M-c4xcx2b9l<EF5n~a3%an|4dVzHI=FydZuCEDiML4KV?)5EZ8@ip>qfVCHs&Rn5u3Kp9SZ5Fi*9}vBxc_gr=;WEWX_!3CO$?ICkhX9N+^$;|;Kht2wMQUVSJ6*T%mMfzJoe8yttEr_F*xXatgi}Wyn*gSs@A8OsJlUG>aNhHzCsm0h%o&h7V5QxA7e$m%o`NyRi!W<vQ8jO?;{-96N_x2*GPNfb9xgV`5)g`@B{&dFJCMi7$_Z7Ru_lxkX!16ea?y6>hyc{y&}@1s~<7XzJg$pnOe(-%$f&AMIkd}fnee>kRC0ftDcEo`PTZ-;?~ku9MV4tg+Qhk04|*tnK@UG^bbw}N%CY}^V7W`4ih*EX30!|<us_LY(NjQr9-;B8K;UBIw>kiSJp*u(LM$ya_Wcx=Lpz4>210euI#;}hfU51ux%Zj!YB~ll2-_agkqXRMYs+SqaeT(va8UCk>sUt7pLS%i=yt^vn>85jTj-14GCo8SDqu4*HU&o0(-v7N%IQPV?=x&0{}-}ScAppL93l5+vjH5b%hjdb=F?4&@QTSap}XdI(S3i-z;!pyU$Lns=y;~l5lyXM_|>aZP$chTeZ3jW^ek(KLIUbjj81qQyxYYnFtpZ1aoS_8hA3fAo%p$NV-rt(oV2Xxfu`VCP#gSQ$0`r5jB=vAk8h;x?po&!wwbSF27e{ad~IQlqzPGkY3zux`zaf?W%rnYz~s%SF}0`(Z5_)nxyUbsgP2>Rf<6B4Vtcu*~tg+e~u7jp~Wc}_MFgc;prh&t7Du5N*C^+wv(f}>T$>IBP;uNfmo`PbkT=a3MdMKl*FWSIya+%ozct<H>@^x72*`tb&))CYv{3W&ZaO2>TKZj;Yzy{f{~Pp-R(vk$vFU``>u&qCrg7<1r&p|HuForqef+X1_%%)D!?XAxW|yl>~Y#~$m%x2OmXp|j?n$afy6SF{Wn{ujnfd%ORUJjL^E@J{V8_Wm3hXKm1$t|5lIp7Jj>M~E<3=PORki;AXsqg6LGMJNFtX0%jM_G7Dz=K6d<hNjTtXWm~vLv9hJbHLy_Taba8Kc-6#i%b_0mqaLVgKOm>U?cB@AbA>=tB#K0=JvLiZDQ&&Q()M8p@&453p*lhBC@4Ac3g@2&vE)MFl_w}CSH1H*{Wil#7niPf#2F#<6zpx8foVmuxqKE%($1vqGcI?>%I)}s@GY6RB^iaDJbQ4n@uCp#~OV7^#`wrG^cJo|L6G04YS_<6BatqtqTB4HQ^`tE^^SyFaHfj`z&JDGV7X=kjIAhCN1rAMmhDXX`qjk$sjD1R)V)^^3fFcTG)eRny1F5$-foCHf#qf$p@x6^2TGAZ9igC=FS?3S?@6($#3ebL3N>&JPz0TP_S{N>uiKnN8e9cPv(8aTs%&ZzzEi{pz$4q@*D+DHVKFOZh)jH18lxlGQ5VLL5L@^jFfze00m84v&5L7lXvRDSw+(80}27by54GFG+pT;+$STcUBBx52p;xm-`*S>RbZ%-#j%lm$^u{u+edu<Ia5ZEdAp#z*6YkJYHJK8$PwiAGDW|09x%tRO2Gmx>&$}{#zVd8PZ%GWaX?N$O^V`>zRW(aASa{wjk73i`*K6M<0JAKeQ_|9nCYTGQN<K}}KI;w3dir&)64>>$_CzBhl$hDi5zsxE28N4u#%aIzcBdK4{FO@M^ROEZpR0WH|57b<T&ysu-w|_)jA<6yY*XZY?rxezl#wtW4;Dad`+H~-MUG$dmlHc+0RV*e{UkiJq(oeb16aqAYMXm(N=O;z&toN(CR3P^Z90<(qAJAGalXvzpZ&;0P2#I#5^0<Tdn=RmHa7jy;0~wGPU<M3W@S6trgNY@l1Rj@KX=Sgz3@Zo#Ryed?B655JPyf&Qok%Fa(M+Mzw*jkA8;%FNEu06M#XK2%3XgE>)F75NF~VJRi!k+!bF7BPxu4sZ7?2Q<8$c0qN^~3zqrcmai^(k-uVwJUuihm3jf_@2)mR>8FHK7)5hJOrwIxC(&6~Ap(=N}Is-qEd$iWo>!OACBqH2l}nwYWONx%Izyz+t{061sTEg%7lTBHYgth8Nk{Izi=n>C5ICZA(0mlysnj3N@gq5y(@TT1C9X-=u2%XRlG;$L+#@_*LqB8a6?cy<E`k|H;`pdLX|KG`<Z=qUO#{z8$hnr0IOake9S>CS?QQE~C`3I<Ij7!Lxa6nXnjcQzD@<^=E2f3m^1#;2lOf;lRp55LwHAJCq(vY>F1e7WgO=SB{{pDJOycYn1a`^*3kmb^W@1v&F#i&N%oOU|G>15{veLuzUedVk~l)*i+u*%=k_hvVrkI0QxHkZ}!J`%)P&Kl!E)i%uVI^(zv7=tO=$n)e?N7Bk}ay8vhf@Q6=raIPZhLq)W+^ZtdmdVt<Ko?gm4DECSo;Su?wCh9kp)hcC7V!g}I{3z6{*WIIhKUQVn#=yMiyVc0<d_M&Oyq8jqL`daN#LSFEzx_2Aj-}@cSkC)#^_<D;%AI3rP%uU&cPZyV*l7V)cV~xU6jtSvf}T@xvUppaf`rWG5d7(ydmDsn)fq&dJwns=`}?~@WkfYa8IKFdk-J~zqBm=O3Ecun#gdlAjiuUCNJu)#et=u{?&Ag{zZU_4ysDcpuXI!I8=>hKw%oVEHm@XZ*Fh?T4;Jv6u71ITcP>eAbp2L8);tX%t1DU>SNxcD?7&HhcvoS+F*O!}5XcC;4FFQAFUZ1?8L2XbSWk2wP)f{xFL&Dp+yOPGb(GVnf%{Vd)xg>lG5Q3Q(w{0&leVSCJ={+*ofbaLd4X#ySsYaMu=g`!|G_pQZAuLx8PIb+`ibBe=tEfknoyhp&>rW7Ib~dvoWr|dim#lhe;GM^D5IZG_cH}V{yU?(V7!=wDr|7Bc4H2!#lV%z?DbQ;Zk)To^x+PK9rzu2=*%{|RKq3k9v@=r9r7W~(0oe(>NK+|kw;MYK$OavZ@$)}NP{JbGwE8Nppu^1>8d3Gc9Z6kQHVg$P_j-1alAQMA)Yjn8rMzAsA4XBI-zWTZ#JHVw^*bML=esr!`vLIijh9^bj@e)65fcVk!A%Wuijq0Q8AOYnxy%jZDW=^i~DdIkJ`IYeoypyhL}R}9KzWxQ6a^Vf+CU7ps@N@#O6A?^<0op!-8rtz3R?{yrR)fRbw`qiz?#1$Lil7G8>CVLZtJntrv0|jTXtqXn)kvM_*obnl^R=SWrYjyPycdRTm1bKZn|+)%^XNF5ZuiYh6|_xKVgO?cTwfcmPm9uiC!OTnMLvAd~W`rP|x%=n2nRW6gimDiMBor}_9g+xcXuFn7F6qt}g?LGugXqOoOI?QInoMb>-DUA73Jv&Fttd*S27?>2MN{SV3cxK1Nd;8)DSh1^hlnJ92VNhf1kUT7v<o4gzr91jf$Ffq|F{u|CacuJR&D)>LXNbhm&YF12iL0TzQla*pdtAj~HV7w<}o)E`!Bbh+v%YK>5$HHbHY1<}eE8@g|<PC?XwY%+8H4#JrO)c<U9bc0OQ(D+rP29AIg}c&=rR$>Blt*B2N4sc{N5PhAWF|^9VcRFGKxY?oe|@b~4DeOx0djO3C?juk%cQmJyh^L8bY0K{8Dc)8lH&D*lcx0>$1f<d=7JH!s}b9y49=U|W3%HT6)<0pr6#A@2VEe-Os23~qGJS{gj0N$oy+4ug8uv;D#V)<mb6+)Jw8Ya(nxIiG8JZouoMZi$1P_t(!EBo%=7k5-rDna5Y!_@F5D&s>ECps>-!XhPAnCq`^*llf?Q%+L9VL!gcH<q2o|KH8w=9SGYir!@`{e`Y=}-AyZ`IsN}Wc1f5~Cf8d!Trn#~FA(F<q(Zxk=?$=!8NDmi(jmVEnagrI0=#*Bh15})#{HCivNcU|T6qx+4qFsWp}zXVrOg3gT{XhOW1(x)ggTrtB`agKj+{wVtX9`RoF>kOa$ih;7pf3;N@c-lV6XDJNaX`V60%>u+6k29Hy(V#+M0=<0sG~==|l7k#y`WobY_q2}wg0TyoUS^<@CWz50PC{^oXDD=3gHO7cRhApIc#Tt7H5Q@Ow?Q|=Es3xcY8z1Sq4(Tz%~&9%(!di;8zz983l=@w^uVqD7;JO8nXm;34otf*5bG3z)9sav4Y3;=E}n^aHATvkcM#@_fIf8Q$XB7;PH=2TXsHaQsRp!?ipf|N|7`GSX^9tU0<_k{f?bLF8t&DS?-?Od*iSrB05wCAzW9ZQ3WsozXqkt8%t-1`u&Es0)c(n?h-fop-fMr4w-{4!;wK>J3kCZbdM@J$JAluwPj@`RGJa?I&0JN_T@I8g$fg_S{ArQ22$fCf<`wYvl*5GOK&j%oA$K5hQio>D5_Wj&BMSp<=0^TWLV#k<=83y3&7Zbx@FfMAR+;&F@WN?-wjdC#tT`2uw)ZE%po~nl%JD6UN%swYYN!=}L-htAgxG(Fgsbc%@zZK7r*2BMg=n7fr7mI&jD3auSm!0)G(Xj89#ez=2?~)XHDE&6vqQ-w^N+bMNz!)80q$G-pzEcqD!6`ngPE_{b!TOB-SphzM7DB}b?MzBni#+d1c6M8uFd8S*cncHJ<610-0rlKeYFY>fcmNYzcMI*E9h+n#$&9vG>q`qA=VIpb0WeS=>VWLmx@av%TehaEk6_v5IkRULF$S`=^iPJz)wzyDp3>+5SQhioiFipP{0Zk(0~r;QR|;NXz?ea|0E*)L|c!2shl2(eR1AK9843cg=a*X9L!jc_g(^LN4?&INckPFo4gEltr2PeFrsbQc*eDvWXvBS_Bb*UoFoc3b|8}Dj@%B6RRmSI*Y_?&Uh-91D3|OQxy+48&dNJllofqEuI$)TrTJ7#(}blIYf6gcK;)Eh?F;+11uYW5C8q2hmh`h%GnCQ<WGr&re((rol=h!`he}e1C_G8A?MB7dmMC8l<?J4`##DwRh<-gq5Jw176ljF)9!KfyK2buVSe_U)pntb(Fz{`W9F^h~YFIR1v<#$@^?tA;n;V32Q%d?k4#TyX;(=Ovv?dFIXhbs?p5x^ZDgk|q=`+#Vsp(*vi#CwKJ~FWZ??VG?!23?bELO$dNDBgh$`MDWopsP|Wo9&M`(`DS7WN4>?2lcn6OjVFF|i7hyY@I`T@BE)O{ef9O2D~p>~(;u^PMt~>sdq}Y*ls8L|S^NC<>Ndzep2U#}ad>WIVsRg6On%5R`m!ejv3Dibu(c$Q3Cqzxw;(z^OV@hJ?NQq#u^>#!E<_%$DptDlq~1t-CE555-JRf)Xat>{-U48ex|4757Nf&QET6inuU@MhAds5MK`-ykz6I;J)NGtRLM`FW3zjGdE1eW|X;sq;paKPwOf1f$x}HMFx*e*59igAubYma|O%ewg1NSy%1+~llkszK~|HV!Lzpic>z+RG!@(f;DN*|QRs%q6A|5q9=(^lSt6T*>ZgC|O)_e=qeisrb%7)6d}z3xNz>!4|JtMFOU#t@h_JBg)-TPZuQUI*A?{ph%sHY@1kY4XS6er$5wz;J5dCvthue8vixysHgzX4!u(tLbrGowRQVHt(=!`dIjkW+$z>FEnC1f%oc8QWWOR|Vl>5*3Gtjt|03LzgSAsrAN%;8>go18Rl{?@PknL{-I89UN`l0~_iBOAPCLuSol>|`S9#mK9INt`U<R)H$8F91gPk#W~um6{rfTk+V@AA!of_z|X+TF6gDoN0?(TTae`2U<vBJy}Qg^y1@>U^}7T5k$~rMZ*HAFE1F;%9{{(_nfnKO)c+#KZ-e^9AvPu6M336xvg(C%btN42^na8?mNX~%I_l-62R(dSmCOR>>x@`ODI`WpPPfka^lYN+)1~Pc4L}UTRz?PV@+VOAt-7AKwtzCN)nSljVz#)Oq3tz{iUKVq9f@DQUr+kRFrs#ixL=jRShi~=Q-cfzhi`HCGwM#gMtH%1pm+UoqZNpS4Sb$P)bzGu7#vV5Y>`~zz-TlNtn(dpgLpc+h;CfS2vhHr}7SH59bRB;9!m&|0!@C;R=q-?Ywl&e|?7|wf@|u+1(eLWpaZ$6<+O(4-ZQoZfiR0Kyq9%Q~r4rGHexFF9aqRb!S0xK=EPU!Gy~4-DyHY?-W7sRUkSUejWs?Yn_zA<*^d&%~$D`fkKiC4i&<olKoZ3C(M)Zy2GoslknZ2nhE8IRhN*ROk_38N>+jX9R!od6=k4R6l0~GXSH$?{2{5~0tIqKk;mUsurx^=SVz^41eJf-4j)CKqn45O0E$VJ!Xdwg1G3YuqrT+Z+#lC~lr*{4UWNz?HWodAbL{d5hg%>-`hCj-Ha{tH*h{aQgQueDIQnxsLic}f@TTm8`#iqRs+kH^_ogHcaeNt0`5qS{t1K?C_hIy(8!!k_Oosy+qZ|rYq2-y(lY%#d07*82ml>&SMaa<YWN{LBxel3V($0;<poCZ|LE$CQdAtO>^JV}aC{h<oY06BnFr_B=0Lc~?@Wma2V!%46i7WY6%DH#|M!>Gd+o+XoiMZB@Cdfvm!(ilznY?#eUs!?~pu7HGPvhPa+eKq#PHX-xV5#~Rdvyry`$Z$P^N+v0Zg5M&D)pHJ<x}S-=@8E-m)3^{Kt0J|_=t{G>}ui~Ro(huB78;UmesQ7x_^vOKW*DDev1O<vdh-0-5^(X3r7ur%SFY4XL|NE|4Jki0Ew@cINaQs95Y8QY6C8y*V`tI7a>;@kX3b9I%et^Pc)IpxJ(He8a2(_&1h2^UcF7j*6LhcLIo8Mspt&`3}O9d(Ioh>M~hHkiCFSb%!beC7t*aKo26!U6*Akg-Qm^qM!0RJv}>V;4u_&<qlTEIn6Mm(9eAm*IgXW|-%g8DMpC$dSh)Wtfc$aPQUh4K;Jdq1={li$302cmLY4;RyZSL#T;guQ4;}Ze72kp#g+AB_P5|U`$+CnsEfvxlz`OtxRHul4nQAi2<%L?yZV5W8VIvhfBVHleD&pV&&{ci2-!Ebmr2~ad1uh801I?QrwmFgftcz3PsnF2G6fl|xK3~!DW3lN9EP`j$=u@F|H7_wy$r?(D&pHtz>r%96kd*oApCp6h%hruYmq?_crR5~>@>zv4^AQ*I4)(0^a;uf!tGa5*d-R6~1V$%=-|U*merzgeQx=aGx7BD75#c5F7-?~wqDcjk&%Mo3qN)BIvpO?y6Hv|U(Nw;1B>*r6UGxNyvjD`=N~F<rRB_hTA}lhw*`Uk_T~cl~bBt76Jx}%9R27mgY1k1=g|vN3!+jnSP@$RHi1Rmy(kX^X6s`#vF+n7ti#=^I2G8;yW3zBng$MxY>fX>MP&5goG$aAplJ*#U0U02<l!Z!Iv@~04S;$i15b`Q5VPOqH@~95!#+>LQ?Gr>fw9d_IM2cg_kylfm(T!Dbu`FkS7{#|(b0zKROYJZPkWl@U6Kez@jcP=LA6DMgj-<9&jlt<X=u4CpkOG$*ykL6urMeV#>TDhgbP{p68ld=iA2}E!+&nh`rjRr?ya8=LLL%cVf7XX7QvV`I%YT$!si^Q&5RZ22gj@g5((U|*HTp7%K3H!WO{5CR9^(-E%LM~5W)de<>#tF%yv`F?D$4%8z<8B2TR8-Io{G70)xzbl#`sEfrWJnit<nh+n88(IoksFm3wgl>(Y18z7XieUQO=YpG|@@M1kC5<+q8TLUtu2B8uQ3cwnCNFRB8BNVbs_58*XKL6(xx;w`6}1!sgr+Sv!S>&jV{ecavG3fIdVBd2oK)R9l-?lC*c3IziZPo4hr2Ir#<9hoSeEZWJO{Q-N%BXA)FU%l}rzG2vk%a?U-WzIKp}!MIe8Xf2#+f4z0SoRYlP^Lmun(EkMUa!MFFK~r}@37)zltjluRSn*stKA|>HCz26D_gXy6W^-!+Z)5fAAgkQ@Bqw*%Rl-Z~9`U#Bk{t&5pQE(=K(_6tQWdo!nWorO4&&$q28$@4j*RY1!DyyVT-R*`x*%uYq`s2yLd7E$V)p$UQ9=P+kvlRs#hN-(cFFD(#AuzN^9n6b{<qba$YTHffN5WX7tGsI^37oSo)Kk>##Y8p437xrO)F}$!{kKi%ukO_X*8OBip@|3@c;0@QWN7qZeR~XAweLtYgi~wS%YB4oj%%Mpx=TEzkNT=F)|T_jH38LI}8@}5$Z*%s#7_^AHS1bnGVE04~6RI_mQTceZ7<$>kq8q56U~tNH9Pgk&IcO0G_wgn8x1C01kH3V)G32{4#iVj>$!$Y~s>t%|oJPg=J4oOdI1-#7-h=w~u5wLQmEu$vAJ{>?#@w6)X_*Q~hupsA7pB^WkFWQ|f?Xb&&eVV6jU3<AcpGAGMHP&lL?d-kB5Frd}&&hmp6rFWHm?gqQTv5i|Q)rCjE|Nwwio5x4W}7^d4PQm)>0nue+iUQri4CBIC-W0M*99E3zQYh$3H+>g_Vc=x)vUXgat$!wU{4=fH~l>uk`KKwrwBwP{ixIwFGhbp&t+(&*UfW3p)&F7`|xS`Jn`SYmuhh{GLpUM7^$99`JfCw0Vg7Oc})e#=9BNnqPoo*vdys_X_7_NF&#WxjN+l+Bi*j4v9`fvbjlM)!Cz=;(D8nTnq>5o?W>c%5-_!J>WU^LN_qbo=#^VbC~F;xB0Yf^#3QK8hPg-+dV1k~50eFt|&8ut&aPR}{AEupRq4I#wM0y&U+2TSLKNfEbDBR#sHEPbd;vt~yr-}lH3rNfdJq|If3(G_Hz^tLJHtld^XpB%VlarllU)BA5-nLJO_BI^<HNjw)gP39CchC63D0{Pg>@c4%&ar=z5c36tEStrmYNVqs7<bAwOn0^ng^T6N;YE7@2^nh+^cU;0m?!JI;XnM^TOxT{qAyRhqv$qi4C$81i;r?5V;dMm${A5(|Y(u9=Vy4_3(778Yi^51ej^ia>^Vxb7knx^tY#c&>R9T)6d+R%hrp-}y?dSVK6KIB<9=PC)*QAd!;*-}<EhKk!Ez$0zBhM~@NpOz?Wyo~u=QoZVH9p<rRJ0*4%G^xtSnzPLN8lE{!0n@63NYsR`kb*>vMjaed=H5zWXu1}_@Qz&&qO-`z!`5dG4W>Z>Gh1ixIV7=I81;=`TxHE^Tyh1N?vk|UAIZ)QgU<nLZzf`2VhOset42H`cs+CJOn-7W?mLI9X<q%ap*!qfZ!OC^kjHRW0*BSHk^N0p!|ic09a#eG{}9xs#I1uTkwLZ_5=lMQg6^2wW}3F?<b8B14&sR0cF1FPg4wWH11xP?FQ`q7br9srmQ0ski_jt%<n)91zJp=rR#w6S6j}ho6EvmlM-l;{qHk|^MmS_3)A47qK$CK1qU5(-mV2anUi>-uuD{~2Dnv|42|neA#>o@h<uxWt!aXyXVRCOruCGE-J#8Fg0R*AQf5Od-Ud5#D8#l=ql@)_&<ap_F-%vBY&1H?%#s#rGG0szE2s_?YggshKECfI4EIl7^wxabcK~PWS_H;hh<Lpg-rXyoi;PaP2a0i%4bf-~ORD{&Hb52$`VXIkw0K8M&4HBzosgQO2V71)P%=ty&qu3+`wt3vz;0IxhP$1?Qlp+(A0X-C$0|&}Lo<H93rHv|Zw9YIzLAwV2l~c0clVRi#ETRr@hF_g^(vaKIlhPxt?&ZN<4dJcp)}!bB#IK)2wnHUNntd#%Kzr%#oCMFH-HU%gBiH&*kced!JYml!rv7nD`$8!>Y)%PrOfU-mQ#VpeA+Ky&WLSQ!>B~PB%6~zBhpI*A{{4b@R2K-;&8t)72^4n7}?7sTT@1IV>vsXdjPklz*RS;S_zR8GIXw9$cDx8+HGVTB&T=dx)Q5u1VuG75*k&689{NV{(`_T8tI~{KvYo-zyYBm5vpiyD;asljeik*MHjKW!!{iR)V6$0V+8jff1lP0mlnSKH{>aK{W86Bqe}J^eR`(32pxvt71~0_)6WUb2yPK-$>%{MTBrL>DbSnRWfdgD0eIzkmmaLL%2IY_=J{X=p4*DisqRZ)8+&~iaESTBnb2qO5wsp!EZ9;$*ah5OgNw(v7IAS;WI9;aZ<-S3!hTqdqrG%u7yQFq|K@;7gcs}enlFuFRT+!O+Ztz4O6(xH5^%sPZ(7e$@IOCvjx`*zLo@OmMx5NcB~bK*RB<Yem~S15q8JfP`pHUL<4my^6y-Lo$4`J@ou$T=;2N3u<aNIAQTdF=a|PQI>TtRZjkvMHSU!q_bW!xRrS_3=`o#`th7IiooM@I`T!vRe!Ebk|dZ>2hE6XEJc$V9*JX>s2dw@<cy50Y@vrJU{x=j9+zBcC*%|Pm%KmR4>eR}^tGPGoZO}i-x1T<#l4pE;k85ijunJ|kbl(rF2&gCr#?Px~%&6xQ$rf7IDKcRj(*Y!B5fy%YXkoqva!{T@Aht_pCBR8Cz%V2<F>H0iT!@qaFzNt4Uj?S94uF3vZm;gB71+<H6Gsd|vx-BlSWNa!|6@pj*nlRlu_$mg7Anj=z08SA4tfBrxx?zgPavqO+T8s$4(VWO^Ft)`J3TT3Ob|qx28Jzg!2Q}{LfXyely%nq;m{D(bhAkW<)4{y2i5bxzuhBy8a)OQ%83bgZ;I=9qUZ?+N9fMmWq%|VeCFl-~f{NI`pZZGg&16xcjyrYjRCc>&gceP~c{N;Pbk-$hoT+a@&+x`JeTNvY^%bU4sKWkr4yq{d^{f^@rHJT$lQXtD*Mu)zLtlyR#wYHP=7ZaYNX$2n1n>j=ZXz+Eg{79<TMFoUz0vj-H`=8=6BCQu=#@N)4$T@)<<!@D9&aXVP~9&yAB3MMrqou}{1&ThnYbX7<fdKRyxvu3Y2Ly_RG`w9z`<g4LSzlnZLyk6Fp(GTZxqxshCecq(zWy-QY|~Lf5lyf!63{eu`10vWqf*WSnyuqdjo2CAYX6KBF`jC-Xd7gQUoEU<9~SKT*u83i%3?;1L>@fsHpVCp3GYd<(}5hBuxSEf?>SCBjA7%1sG56zl_(|Y3+8QAg0Xh6V^PPB%blVee63p{>S_O3(Fk^qGA^wUOFqj#<jrU?00?I$zs;{mt8&CBNC^Y7nFE8bnT4I^YGA?{R09z)I%oNT5lRCnZCnFW5#1hah~VM!BHHY%CS5m`quxv<MgW#>~sZgCw<nAs;uy~<wb|=r)=p7MRPQ-Ouit%Mz|33c0o--?wyy!^+hDNM{#Ugh#TiNwokB@P+n$V+vx4-Zb+rPi>L~V#6!(4`odf|@22V`J`G$T=8(n)Y-6+!>BEPh_MPdi4Y1q#W3+JBmI~JQRX6cNS{5-trfpGH$W^Y>!64*H99y&s9r{Gf6JzbZ|1Oq+GWT4sOi$rCcKN<rz0%hh=WzF9+@_O1H0G{D>VfM^JqVEXZY!y<XD?Uy;yXK&zzY&!@}Dd53_<z#;AE|V;eX~Y=fjKNazZT?f$(<Q4sTTWh{nkzs-a`(T$*M+G%7UH8j~vf;!o+&3x_V%>VSJ^1V5t0&Nl=^qT2<wS!yp;?0#6jP<Ov=7K(M-4F?2;w<2l>%wgl}8r^$|h$?3{Z+uMjjrf4G8=`O{;c2%0lH^ou-w8ltT6_ox-2;Wou3cLK-Is?5j3P>6^tFZ}QFO@Oz>*}N?~^Tm|1MMVvB@Y<?`By;xH!+%6@#_a3td8xPx^e(vj~F*9XSyTXcH+2QYc4CeX5aB?DN&uB?lUNv|-xbrn2>@cjGv7<0|)2PU9$+a`kCpNf0Fxe_DR+Qr+hk6rN>%+OtojpE5T*$Tmbxx!v#7@n{$2+t4y-F%^?(0bI=qy?Y?=$C%27Waa{SGXb~XK#KzSA9?yR9rx7Qp%nIN33xEK#Z33=QZ10sh~m@xPV2B#{U0D-Yw`v&<O;aUD1*d&cX|#f6x0!j3;jJALVnleSa6hSHw*<Q?CjCPvZW?xCr}Hs1y@f*B0uVk({RshspF!g{HO7T;ySvyjOVmYT3>NC&c=23Zc#UVxA-8e{*bPB52pHR{cW34vnTW?9XZWbF<}6CKma$KeqU@gBnu==F)*r*pzIR?b|-%`Ky!1$$j)x;-Xclr7EVdNeFkFcTDxszw3{AJ1?%xg;4Eu=TU*&%Y-M#Qh%!|Xz#0>90C50t0GO)ZH@4OrWjuCcH5nd|<5s2-)!#h3bw9@l%I=JQfm1u8QIr_{|Al&k4onExfv)?If2kB>1-1ctoYc8G`uqDwdY}-Ikl-Y2y`~<O_P*x-o1!e{2kcAQ7UWRdL*>+$$X%^b@X-^nCfG@T58itKZm-+WYh==OU31g4ZACWKWb6`%^;yygCfwGtwb<XBXD5AjZVMg4vCel9+hUes03;|aA|fvSi@bm&u`zPbwH;uyG~2(*!W+!x^R&&qi|?=oiMgq3H;u8eyN>JPocL-KlrlMg`A^r9G+z(kXsXxe5AKg-39&vDld@vcbAkn~pNq4qjI6wD>^Im&dCczK&_288Y+CU*MYvolOl7Xc(?7#h6|OFsjx76h;0yO<kilpWg;7-o7F(;j_u2$0|4SJjA)3Mk)6eO7n%o<FH0Mt@VvZ>z>lN7N0q1rr>e6auux8N8)7Jt`6a^?(Rt*TlTszE%g>L{Au}5uyam~IlYs`1Dl4_=m%S?LQlmugref^8s#g$(WPP#Fa2;>yVqchqeDP!orFS|$gT2TW1`wj%^L-vq{G?X<ABg3cTIIYW?L&OP;VXSn!_6z`HFaS7UfHWYK$m7v?FiG+``+{69#1B9Koc0gV(V4z-1b7|CfG2Jm-0KG%*#xbHn}!b<gs)-B&pf)W{B>~4U?x&eWj(3LEy}7LSvlRJAeR?`r6#o_NhBXHqYs%FMs}SH4+6T~3x+`%ZSwIur#WW;sRwC2VPuBIZiYa#)cQlbI1Lu8;4E>XL6j^*N4(#C?H*BPuzQe$yuyV}l3zp$J|@>3K#6=*#JJti_JQ$q%3?JLEV?j*?^-r3@~JPkWH8p1*3m#u=FjbY9L*mdC1hWKBGR}wpT%w8BA4@$>XBPy+9N2IfsNj~bS76RH;Lm|Kte`B=m~KN;@~5g5dRF^J8cX@-m2h2o%Q}k7e0+LDB>AaMr!I@r8PsEB%}2G662O_sN~Tk0T#dnxUlO2AZTrHtD7u<vW;VI6VS@FS6c=Out^%}pr^G~bBAP`_hTO~qt;|M>is$%Y3<ec@?2Rjb!oA?7Uf(y>vEw3AwK)~j=#a>x8EQ1%drbhOaCZdYjSa3d&#WIxz^j?)y8}1#=YS=!Hcm;^X57&o4#tI0{6mM-;8T%qZ8XVXrYbJ0sBadpT10r_rej6gNvo0$}J{0U}R5D20Dv+JnQY+b8(v4G$OW~!B)8BJ8fQ;jZu{pFi!L$5Nx=->!mxv`lunDO+0>P6og*hfqt)9`K*4C3{`9}7G97Vj*jU$c>A-^&6op={$n=LchY<CpNMjs?H=dTG;iVzAWm*yyfIC=MyNDiRF%hgk6MxRD?FVO4GmMB8yT(fnFqLm^f#fW<)-EX+Z~jq=^DD$lFYjIX7LI1WN#D*be_YS*dG^6hIcE79NJG|w6e_aS4p52vfi2`8I>4=2#v5)GB$qHA|`1d<v%*wH;WXSQ(ejIW2jcF;!zcK7P*nx(#0DUjDduUXgpm=^bid^l@UF#D``gRN;GykpRnS#0<-~7+Lh4tz}%!J@%?x;(v0SS*>9XlQpJ5QBt!_SI^79`ZP5n7pGJu7h}@U}7lnKCXMihv9i<jC{3lGEtksI9VkX7+wW8QEIpBxljKyLt@o0?=QKKQws2l9&hLF}$5FjKiQ(6S-%yHCt5c9&w6>}5Ix07|E5yBF~qidVCN(1TkJB;IZjEmXBTqBkT*pFTvMX5Yp{Z7!~<;n!Q7NBOY%{{#FORQ-_!B38K7ys*(`+&U>bq5;?$@uma>bMir)h4ne84GL>+jSV2vkjvx;wNjtVu<dj-LUoRe|<c25hKdQpny84>AU5&h1ua|HJ9|PpY+TypKe|^>AMp3%+W(rnYP8%W^I`s7}2Q4=WwPAL;O$L7BYpq18{S|EK)D_m7Gnzt!s~F%hnU|jeg2p!FE68_qMS5#q4N^9D1)uCeg>9+}bYrhY6b)7&{O8*cqBJJvgP&m~TM249#VRNLK~f58Czp{J(yTIvjV7<mu2^Yo-+E6pjG3oQ@%H{_VNjVG71fi)7rkkQchN+YnPCPlkcWf8!zYoKXKzXXtH^_&yoxi4&ra-VNAJ{eq0(#PH>PA*Rvu;S#2teBuZY#StJ98LK$*DTzBT1Zt>4R;l2La6+`fGKqkKXwc$;Tx}x<+b&1~#Ti7tiBGzev)Jgd*qo0ZHWJQZXznpgTp64?>-d^8BSz^TarWv44w-jLj6saNMDSa;C9YJ7ZHeSPAZb8_C9Kd-hwouNy`UP@9y3K6E+hALlA?y+#&JYoT6rX(j#VTe0Vz2rQ7){75Q1o6+#PHU9To58(CS{Cisk!hW7FggR<bWenK;gmGckn4R0WilN`{&EyZP1LI`WMGfF@K@n&0O9t#<*+X$nDO_a&TEPfWB4wz-;MMx^9fkI48)Fr~}~jup+|Y!f74J6FD(cch?SO%l|9T?wdcO3^d#F)dZJ=pP2}R3EdALE>tDa*w?n0I8+hJVkJJ(YU#%yL;?WaKmetj#_en{-vdi(11QgR}c@>xruqMM~3)ekeBN&%`cqyB{|9MJj?k>ao3IHqM&d;|Is7S!~r1y5T`z7D7iUiqe3CD$G6K!=9v}h9j97d)w>c$-<`A&PqEFoa|5-9Q9}dS=L~^8`)`um5{t(&5v@izjD@>)1Jb7AlT!%*@6nM?jHpMSPL>;w<r^Jp3;5zeW*vAe#R-yQUw%!4H`{hUIGuA7jC?F>5Il^@UuJ>f%uqP1Mtm`zXh~pW1YGChRR+;*n90tg4+QeG*CKv6GVPNv_!rF-6!%H4R>xuGoQ#MlwOObo<EhgU%<>V5ZVbZ|=Uh~csy(TD=2pFEI0|zyiZ}5RBBHwPiHbzYJ%%|#@W6|zcoVpHExa;88_A0Bh@{Ib%-j<AP}lZM?b))tw`q_JxiAd;^HvIpv9mB+-pyuPLchfwMZLkaqJa&V4D9rIqF|!R$D9ieG$Vs^NI&aKuE7KG(hVMkrefO+AUig~=HGOPP;@&n(xZ;#qCgn#8HQMFl!~Fzc!fHb()W}D^60K2+Rt1i$G*aRk6ng)3}y7P?zz8=ZF#7=sbC>p_OUV4Iwkd6VZH>D4CtD(R>*<vunA<ZQl<~lfK^dq?#xk#<eWL<;o1g}G7``-iGIM1Jod#M+O(w;5$sY`TF;tBTuf$~pcF;Cx|v-D_?qlJ#>i;F@uB2c`4q@l>fY#zCnZ8<97RqbF+ob3iM*=7AJ+WIm-v1ATz8Hw>ovorJy<L<i0#G@5=-Ie1F*Hyj?oj~a*v|0ZrC3^y=D{rVSFYEQ9Vh*49*EF0l>(`dRqpD=(kA?n%Ue#0E97k9ir&`=g^mP$Q6GU#cIj~M_xx_iX({kS{4GbpFvV)oKzl5QvPv$h{pUUrH3grZl=?nnGk3%rCCoQ#9aUWdndROcaYi?xZcl)5;+^=yhO*#D&$nfydSlEw8spkgi%GH+It$UWWrR#u7}B1d#2Z&Z4Mov)^`R^s_=^eZnF>%&7`b*;zVm<A@yw^R@Fm9Gy@TW-AjCw{X{W7T9Eg02jnmnCQ|AXPC%TG5A}ms;IuE1u6U|!G#XjuLqK{J{MXDEQp14+uu>nE3+^HtBH*Fh9*JoMbE`^kic6gGCdAwJR@`t8dSN&)oaWU3U*;wU_OESnN~xfE+%wunU>yY|gnlH2g$<IVMAYdzZOi~OlHo6?Qx}<vDc=*Rq)o7LAq}`D!G>^Rm{*)V76vH71D!I*)~Sb=z&S4kxp-P$16DdQP5^Xp<aM+}qwIm%`U(XW;*?~8ZlwXk?Ag$Y$GpM6sR6{uqv~kJZ$owQqU^%d7l8=dEPO~t>INw*xK}c#>J_=eMYP^H*e?uF@o8H@8NjsvGNC2Npv3_ZkH^@hi+*YBKAe6e$fXHEKIIrYsINC6>jh;NPl_pioL}&M>sJ#_Op(N+PnRy^L5;A0C`JK+QiaH{de&)Vvt|iMV|PLcs2{aVoG9*~N@D*BCiW%>6Tk5V6D?!?yhGeXUYftBLNR{at|rUHC^TXPU^$&-MI-|Y<Z!rUayMp5Sjp*(4c=!N1haVF)e=Ryp^;gqASCaDDO&Go7wZy42^plWhZecvPf12ZI+9UXY4w4LI;0s-P*Ps7=}uqH@##qu{VBQ5{e0@1myfHsmkjv9f($5*73J^165$PcGqOWc+|9dQK--twoU&vs2+=3N@Q5y-^$;;wOU(1N$k+IK5l^%cC6PKKIo4GU3caiAvmtt$?Jd2qDFTedLK!E;YscY2!nI-!C{%k|hzD!kmuu(9>vH@xAL0Oh=#TM$Sicaa>Jq*T5@$RZ3LmjP_-O|@H)KlydtzGf95Jn(D3j3}$*jFJ$W2yA+M*W5`cxs$uPA_vD3{}<ch+rlVu=+_TOn+$pBP!ch-LT9xPP!mv7$b&J{6^ndGZU%;XztKqhQnav9WZOCIkOxLT@}6P*J?1h{7N`fX+yEilUs1Lx=1kE-*`@m*Th`mmBAo&ve7cNo>6evQcw;g$=D*icz5t`8ZDZ3h4wSWzk|73<SyLT&r5k-p{0z&|e-t%ya*6sMHKC2cW*4i3by+bk!UK6n?S%1pvT*#=`|I=h%9=1x>nY%WUD@0%cPO?Zs*vaYyYj5O(0Y;mr9gh!fhInkorzng2u}f|mJM$kPP}I_Md#g^UC+-z22Ym+wZLrgqrjgW@#72>MHHrA!I^#m#K*6);t_8^kT>hg4*lmm{NLP8SA#MskPjD1nKSxFoZN-g&X<X)jd!q}g2CQ+d2vsck;~Z03YgPoAX1p@^1|;fe$WZqme+Lm3b>db`FQZ*5uv5<`X%#D$t~bwfUk^#SB51_tYH_4kG%&$#<H$*(jN`g6d8dftr#=HBLPNDh`bd4m%9G5Wt7o;kJrCW1zP0SNQ3P?#bd2n^<PG2}wMLDQK4CP(2N;iJK0poh7}hjG-_4M`pfp84kt;10O&>pO<DJq?YF4TL3lfq9h_R-Bl_LECc#V3~jvGdbt2XvCU0xGZE$9#FZvmMnn<A=N>b^^IDMu{VE=^kN3~ATq5P0i*uUW51EQR#$(8Avo1&V?iJS@X5Fz0CEmKp(F*B2`BJ{&XL<V>}CrBgP&}ev@)ei<`}SBmfU#i1_&83X>M1sF8*wd$hx0uip;b-y>pz+mR5(#&LSGb;V#$%>Za@nIC|U4;Ua4>V5tqR^=R(Aop#Na%wZCq23t&N;~-asw%jE`S(-)fPY(})oC>~b35d{9S>%+@q_9Ed$g#IAfsuRY=m6>DV?-0RDv)v_Q9&{nRhpTqHke1oSoi`6HT3;urOHX>m#||JS5Xk+szcioy4S_-0P<da3Cf1L*ora=h7`6|`EhfNhKdW+!q9H&Rvz-qEpp~@`tt#4YWmL`g;+W_eJBTGd4k@s1oIu2aHIt)A~vb?(E-hi=fFI6=Rxn)=VjUh=f^7{ihBQw?e!q^!a|J@S0DT@844DkfR^@O0%Wk;K4J>aGumI|!OQ`DP5|2!s5~&pP!OVn8R0!jl3ry7Z9t714FX?3?q6O&C&4^rz(2TfFNCu8mu<XWzFHL4J0T~(UVGUm1HOIvViPLcHxBJTYF2cB_Qg;$smP!VPz?jXQ!MikT8T7jL1yhhjd{^qk9kmM@%QpIcI1C(Ks7(}@O?r_K9GXR<B2Q7h6^!lfXw%oNX*fA$Dd_6h{bPn)EE!ZV5OG^dgjwN7@weId~QF!%;drFO@@xLZGl`D&ixCFK&2uSW#-c5SjNzk#!EPuiN&DO|4`*Sqaf%#n60lz7+Ev|K9mM!r3_B2_>TQV?7|IGm<|e@ISH0mC!wErrx8nyXYw3Q=L?&8r_j2XBZ`8h17I7l#fbS?AEUY_&O6DHo*eLtM7RS|I-DwuK$%%y4|ut^0(ABNCn;nvln?t?wt&}$A7RjXj)CGi=-q6WMRxQ<C1qX-nCgLO{j1B*y)ZV?hp}>VfPQ}s@iW|p#;2CZt*E*7q1wwMqZ&rAY!0rwIoQ=7Co~tZdj@}cPnK)TandN6sV`H-DJmiXIjY^+CgoFPX{9_n(C3%o>CjN$xjT>zV!zIu(6U@Mg00E$L!*ZQ<41LFrNiV^d<uCwu?goX(Tu<{lK3j#X0o`G*;fzuF1$7?u>mRl@qWiE{kU?{5w||vf=_r!hiN4g%5wtDe7=ybLeptJvR3JlSkV!TzaOPk5#%gKGVD48Mz#MgJ*ol7mws3qDqI<Mk5+J{cw~gdU<7_1T?Exircah0lc0ly_d)H@cvNoWd||jFtkS>Fh?NNZW0r=5!G=dd1Gb&)_EThj+x!hds^3~=Y3|?DF}qguAmu7a4_>`A>jgoGY3Nw%{&D*fc<cxt=(b@B1l7~0738|!yJ*!jZfAnRYgrV~>37V4%pA?-n^v^334C^p*fEx`w+4V`$^@(%RAP4IgmaQu@_i9Zk_%)?i6Wx(YOH53)9Rc$WuXsEu32(4ht9`A&{;PHR+j?gw8^8gO;NchM^mViV!boQXLNHux3~opL*3LwV%81aLJv;%sAX+W+^z2yq!yh&ae=xKnN}uEi;Grz{)4)0-$S@W4yi+s+XgbHPDF(`!GW|ouIyiZH*6w+=XuW+Dd8$~dZINzS2m{<iR~~bl0X{wDdRfv1N1J;AW$lGS$(6kVuuhz%FX!FQInGMaLb)6(G8av=#GadPjyL(8K%9z!@R2_>*%x~RSD`y0;ncEHrTFx0O)v#_CKO8CZEwO5Y#?4oVSrTN|4Q){Q7~|UOy*+Un`33@rk71Cwv2i#N5lQdOjG5wwB@R-96;14ND?c{q>rPkr<69L_7&X!DP;ZzBn}lQrl(AT^g6LS%)=Hg`rr^pNx>a_`)affo49Uq-h(c)U2jvKpbfS0~nhj8)vcTW>2(6A$Na!K&V7NWVhnX#6sBj?lXOMQmYo_Qg$6J!D3^R1xhooZ_X=~+>@n%Li5x-8}Hg=(;Mj*7;_8-tHHi{RGpc}qY5TB4~VO+Foqn7vX!}L{w?b{EKJB}XAU!VxZSx}AHfpN_7~-51%Y*g-#YQx43qY0=04V{O6wpreDzb6H!6eqfP}6HHvt7<XN)M%fIF2etg4xv36C$GscCBMaK37=5ftJI%S!VPBL7`c9MuDfp4%pVQM#&#U{QK46krGhp%*CyuO=waW|&CqzchcV;m_WC+Etm}+deZkITIO|KnY~TEMjW^FaKD)LIpU))D_75IdCqQ@Yay6Yw@`_onOfcTj%txs5YsJIN*=p9JhsZ`G}PkM?2~Sb%k`~OI<kp5hXXk^P89_E4rXpq+NG(4AliZWFSkM4Tzq}i@e{cSsE_CIUHv2uyw}8h(0ie`g5&tUQVK~0w12v3NM=RtCK<Thj3jVRUBC~72i(z9v!P#BbNfl9DgtDX#rSr?eSmQWwDQ!yJX5K_EJ0R1!UIZ93KX6mwZ+lp7w11!G)3I7|v=m^)CB0mF>a*YD8~{jw*DU2YCSRMOL}U!qf4jGiLXv;A0K}2$X5aRuY{MhtEB5rhxVdzjEsQJzNS2CrN#%fl0>!5lyHCxOGrrOr`L}oZdz@i_ny<u5QKR0qi|E4#g+-?Xdj{#hz}DuW?hE53rBpD&f2uP=E0qi|fOX|LetJhSMKYpOoLJ5#vJO(P@~3Y%LFye89-tg->1U&mgEWJWp~#ht2?oOzTEBfjh`T<S96<gCSUd&h`Ka-6Aez`7i<s<@hElMgSqXtT0*_t`SN>k91^I>wB5Vz22oj@i55ABz{|$|MCks0hvG^ikv<|Qg5Hw7nGm{n29zTuDdStY(C*C(0kHDEF6RZUi0F@#acW^30jn{Nh+#s3KR`au{o17^}^5qG=#3u6A}ge{janb)*&^p)C*4)IZu+KlG5MihV32a#y&?Dt_22XAS{lOPSH^$S$PI%LHs{DWHJ6MCEyuk^W&)0@=i~|odapBPo6_MgN33^w{x<{An4DiGpFZFuPu1BiWet+FxIiPt?-%#NItKFOnp-%&z&Q@-3ENW@d6yI;{xL`$n7eC&aMWqI&f0RSjh1*C9Tgx1b>iNGyJ6wwr&3Mr+gF&926tedkkXO6bras5C^uUdCm1%sqtk&fQ<^J3QAQ6P9qzFTd&1Tv}Hk@Jqd-*{LV^A4Y|2k=8H1;?~$q{=+3@sGC4Xk8uzsU_iZ7YpD^|%rDKr5Fvh$5W$~cm)oC&t2?)K5VcQjIO0WAU=liK7!s)zo)JaVrgG_;7)$h40CT{ua8vqe(!UQO>J*RG={^=iJ7#p0WE$~LS3_@ovowgf}nL0$nJ`o+$Jj(#@)#$)#inHp}6EZ}=j96m=)z%Ow^_0<LXEbZ6rNT|*+@f)I5T_KH{mlM1Gm-gVQP#SzcjgS!C%z#B;^-)Se|q-*3_=?CcuAy1yCR1!rWu;-WDn_18e+URurOm9IS#A8rL!6hSef5y;GKvS@;O~Mh)HIeG?WX_H&zY`ob@OdI34xPakC5=52Kva`ImU-gn+aFu##P}9hJt|V}?`mZYi~vpcIJCK*;|x5KPHvpmU(8OyTuzvJrlIgHv4$9O3fsv*3l!{>pQe)6F_`93prir)HIziaUlsiHHY~DnG5CzKC+KPJHD@M*kN4-#z!c))?S8#9PbFrHb7ZQ3{cIkilZYOI1b~9k)tJ+BWFL^-m}2F}>`&S;4s}j#J>(U3_k#Ng6PjjVdFC@6ry>A>{i8trnO|;=Z-4o4*W<OYU?l9Cg1htV9b|fU(2F_YJ9z>Lv>srPP#w?R$`P(_Hn_@3d3?k8aQMwRql_eO|FR@-fmZY_E?`JZ0?y@6K<xY08ifj@>pg(xXk0LX5*3L%o-6znEd(aN@rxf(|G!7;^#<^H-J_fQ1TyFv@6uUYo^hhJZi$Z$^^YZi+y{)dh3P>N0PuWM)ujg6u=z=bt7^17&G=iOY6aZe&YPP5*w_cE$7yTPaB0wysg?mnqcKu_O@GQ_u<bn_HBBx|sBGnPOnOr1CLOQ4O@6EffW71(HjwO(}+oMT`nR7iUX2mJ$G>jTPcLEzZ;Yauip%8fnfNX{MtP35tCBo=OeUKoyp-OQQtKis*uY%&8eQXT;>|5%r%jAln`%LXJkU;A)~EYV-9k?ACGFT#)RWWg)em+Hk6uq#-TO?WFFq3>+#ym%%wfK{YLVfk2coV8$-J02S8z$+0Z$%peMM-(U*fSOlq72Z&!e-25L&xP4ABD<wazHsTU{)-QyQ)TTi^sUSk6OD8E(L2Q+qJ}j#u2@Jgc{;$sl0OXYmGGM6{9{}Pb(u3ku)B>uuR%AA{)HWJH3bbyC;OmUts5$Eao;*=0h9#>ZA>>hr;8L^rRmr|lp9uZ*I7D^!B!<67zsn_j#Sc7mFx1#vvx4pzvmDHD{xV`DM^hE{jrI_aEFDArB(^CIRJ=c+G_8>E^1$e!Gj}mUv5&EoXx^pDPJZv&mV<n^i)F>&TPUfx0cnH?swjKR8{c#{l^Esvvizd5gWsZ>sn3wiWfKq}$`niL>UrQ?=8Uq7l2$bnhQ4kWR_v!7?-qm`=gR`pkzgo^UX&p6mPMd4tm&&ddW#@=vLur}Sm|Ygjorh&VQ+{0pYNmbR9<3=(P^rWZsYo`AJ^!{0L5uM<RV(}sq#+WV$!mv;mq#e!!}iL(oUDQ5q^&;x~hdEQrbZ-&lF|@L}M*1Ehh-oq0tfOOa!H-ceGV5dZjFF@)6`|k%>9jm{r>l#UC}Won7vUPiMy@Wpk?@Gv=<X?J}3<Hf><#ws+g}m!uFG@9PJaO0nvMtAAp#>i#q5fFsGsJw5Cf^*1ZPvTbo5rAzq=wl6r)ACS$rSj=5VmWMpFe4RoEb6ILN?~3sFUdTGj!^4Xban9PR2(=`Bashn6PckR4I`x%_fz}&Ex6${(|ER$-4^@lP1&OnxhJ&m*{Y>X?YB_KG^=WG+!nkAPaIr6+x#f1+hVssj(g++;l%ztJ>_#$LmhLwz`f?P0nR(_3*Ddd(?;EV6z^jilRLQ4((q0i5sMPAQ?a8|R`ZBi4bCUI$_^fW65a$V-bHclKgXEJ<Yx~@XFLgcp#%SRgW>If+Z>|xL3WrO+G%TdwZ4N!Qm@dI2J1EGwyZ1&qLEH$VYXsDsUZj)T6_<HAelw_Yf=~RRxln2RBMUfae-z#;4hwjbB=wcfKxOn9_SL*T0bUH6w&3<m%WbL!pYdV@d;mHzI{3S8I!xlxlXA7+9u26WVOA?8WQ_N!Cq2@LrnC;1EXag@1lJda;%#lF0Pw$g`e9;hh=dBr3|zy1NiCwXR3L!QMf@Rb6D;#t|0^Tc_=4*Es6%A5A|N5b4~KT<6lGV8F-fu<+LH_GX+s_FMfpjoMV^|TRySoY5x}hv6zNbTsYTwQdyVUfM%eIF*9xBzKFk--@cgZN&UpZ}_?>%5W;^7fV*MHESlUqD^TuqwqFsO}x(*|KBnTHuLsfZBy?R&?p4lpe1D;kt=C`$0_|%LpIOqG!=YknYG^B!*yAylYE)K*t&_7=!wqGlwflMXF8BBJCrKiOoNdTtqB3FPQ-pzmP|5(8H)kv}KA1t)BrXyWavai}>vP!kYQz&`S0yB1Znf7mo(n%Gwl8^c?8#GbN3zupU+z)NaGhe#Z95GYEnxXSm&|T_Ut>u!DpJ)M2#>bCv(8IM}YV2r2)<3ouvkEJ|XhF{mf>NDRrzQ|%UkOa`BZfy=me<BxsPh+S7~cQ`)|_B;?d{JTB@H?nXLc;{*16K49AMpnV9V<2=YI*GKpcOrnSwr7Xt|zzU@RO4r`kxcMX0im?7jeA%sik;nrGd2PLCK=#xdN<DTF5(oQp4uH)ih(KfN`e;)H|oo{a@yXkHO_sn>Y=Eexgu|A1~(iYLKCWv{PH^<h%;0Ro~KL&6Wc1McO7Wl$Z5aS%KCGfOfW9YB?wMuit=6-~b-i_EVj#^4pLh$52QwvQ{t^H1mi-O<ioW47n(jF?)Nz}Wuhq|*mlCqP!Enj<?guKHH7Rv*kNN;Hdsr;|6y@gj|3ebkT73Ve;i(RcHwmkn$uux||ko0&U?1ea3z$YS`bprr?&gbMD>Rv;_E`i!_-^}V0Z8e7g+)rT90V>$?6-eX3|64sOCnG+HshN6}GJxKkgkvUJDjym8F7a}K?pomikHa*G_H<3;imp-;KHw?ESsv%U=CN0MC<?7n|pYU(XYLBWEwJvn2Yz@jo%oGSJc_JgjE2xjOuy%F;TA~6GHxbYp<!!A-RW%`|q+FRKm(-{rt1FTwS?;kjXmzD%TY6XABN2(K4dl%L3P}hJHSm;^185qKRXMOp)`C?zn<R;!hhQg~<wKdP6@Bple(}3wmCVe{%;ayh4fSj*1J5wF(HFS@s{rQ!ulLQpXm)z2Y`mG>X8N~ly*$<Z%+2u-QJ*`T^Va+7nmw|s>6xda`cZ<0hXJR-$3%h0#B~+%?$liUpYQzL^YB#ft@+cDd!>FR|0gqk-oj;c?Z3@lUmUfxHRA+k#ASoxsWO`li&cZX8qv8^<>W%yI~^(r$xpNDu^R4a0;bBCfDjiun9>wjscualA{Xj16{tuoTsEDYPCy=w7KI*DO2uJWbaJUO#+p!ugvSE%x|NKSA)~Aqa6%qD;26O0hrZ6%-JSm1$clWqiv4Nk{G7|CuXz079wrH)J_j`1t*2RIbHD4aJ4O97NA&~Av1gagxUS8=v@I1EUs-)EzuUN-Pcf}mIjkR>B@0YILMjw871cQX*7bEW`?s3^asIpSbLQW#{kC2GWZ%VGd6?^pkLa8Z#<;;N?M;(+wK^|a`szi;Gkm*V&AeV6<UEBU!Doa@Kr+Gs<pQb(wlOhaM8W5yz_Z{$M<s$vgpG_9%XTU1M&u|``Baz*gd`)0^hBa%7!VymewKWQROZ^vV5X{6l3Eymsj5bzHQJO+w^~L7=n#pjl%?#(9v+&j5Ao8YkJ6gp+94@rf1^zariKa@EkGe52oj<p(BxnNXGxgE+%Tc*_;8w*cMx?|AxR_>ZAYt9%m)c`LXpm-HKAY&1(cO3Q(^E@a=EZ%Fe9oKv!ifjc@SxtD1<-+QcxCOg(Cn0c>tY&0%%qQfGP<Prehg#7K;K{E!l)RTtu8nsR1I)gpn{oKuVRevCt@|m!LOuXYBjr%sf1_fU@3r54(|_l`#WoIWptoU;lmQt@SPH-!{na6>ky$v|CZP*HSs~>$C2n9pbGjvV|1IzFU1nbMJq=`#V*1rFxG=M2D152m+E#NwpD~SXuzARaNKUbD;AvkyyCUKZ<}-mvtdG9n%Pf3q7U=)Q1crYNqKzW+Sp1Pf|TE8jb3Nn=jasb+<YSMheS?hlrX9LsV0UnjTXjF5bGQUP<dR=^A2IhGm1p#tMjytQ7dzrJ?}<AOR2%0JBg46dDdm1;SV`AdGVuA5<Uc2w-XF#ZpQyWFP{mm+Np6);#>#)oEo>wH%{7G-NglMjc?os_|N=czs|9n4myH`tdR2Vf=MV{4=@444>*xy2}&M@)0=HDz|ZF751(41E@i!CEGi&B(#bdfAFg&Q;2Ef)zPSU92$Bl;zbrk3XQ+CQ$)%WvJ(6+)njBGj1q%H&Xj<EPu6;_QWyVQJA(I&Sh9-1D2%a+0`6FYGGBDHa`D4=B+qCY89zk;DxHCP=Lx&mhzF6n)k4^b?dNE99s9hD{Bs=qteBepdg==6blSQnXLM<l?VC_ybB51!dArPkSXvXSUhG`4yTmeT*d<iS@eeWN4mWR;qBR3gNEK>k*Xg_<NS70z|KIX|RtN@?_UWo@n`5jN8mt>O5HDu^B|k?zdVO?bAe>?>GFK|6zPtUmEaSr%Edu1YU6;NDf6$l8X`k!Zjv29ALojX}={WS8ImgoyY(I#CM=u44|2K_`Dh14(Op89lrFQEf+`QJ9uPl`L$N3zuD0AvE0CQZGRu1KzX(G~TQCyb)#`RE_IodqXFX2>ss%bJ>W5|rNk*DyMG)CUw$w4ey5R#sC_(x1p3Y=f$jnS(ppEzprN8^8a*_aOfgep*NN%;Jc>Ss*P2oLdNd~&AJaLVZ2Wk#1I6a{R0uWtz{z(6D(w;fa+SBFH*wuUP-bz|!ehqGkZ;Zy8(H?daVNaMbHG=o@T+)TQjm~37$!!(^iY4nFL5t;z6w3$3e<{AGvh|@QLFq2NiG+c;lFQRZI%dclq%c~>%BG{#04`5*0<Lr}7W~ZAXVMBKubk>tokFUk0`bPQ0i|(HE(UD6aKKK9?Q?mPc%vz=RBbam`?X??-5v(P##nR{(Q*c7*!R|D&w9z~<N<p;N#C(^sf>VJFwOxVk|FS(5NjEc&$RXX>sf?J@MTtd+aR?|Y8rdmlHAchY!B7wjy{8?xOaIsQa2q~fdnhg>rdDOuCG)qjDbf#4A668GdqO)cgrj|5aRSQg#A2j{F~k0&OZtNb2ocXDX4HGzKPj-A9D&lWjdWcSY4<bGi;*il**~@8z%6L&h@HjO?@B<~A|9H+ZHB5xva&Fy3xU0XQ_{78@MC2nrgE#E=Rni<Mq8y0?ClZzBZ=pUS9Bp$fpGT>0J@QmjDn*97P?bD&j|B&ZYtB!P|`ShaM?gr+7LyIAh3#ZE36{`?Cn{?>IcX9<MVuh$1^yq^%S0i8_#fy1=`ip2c})$d2OLxl~IlZBweO#YDlBwX+)?+jEcsEDx>87T^Sa{6|vnjk_v37K<7?NMw^quqU(^*7-1+6zDq#fQy2mgCkI0nK7aoysc4h*SOYr`l5|O!0vS5Uodx386~gNgnJa8EA)*-tD)i-_Gy^6;RfP44%r#KF@V>DT!dA?l6{7|P6R-+-FIVe?V<Z_Yp2!e{-#49b;plth3^?>z0tbQB^)6<2Bc8myNtPTHa|c$@-KiOX{{^7KN*v90oqYNxsRUXtsG13f7*j@AklLuUEhR79xG~sCdR6Gq&)0b9mke5TB@B+U%j8%PNW|w`C5Hd>!O?%6@VTwfQrx>wAG}r}H=+MBP4uBhuv)SY8QON_Cgpe~m6jm8B2bJsw>9%4?$;<Tg5u3Y!oqXV<zi;kCVLwQU{25tJZhM!kBvW8Zci9$Xnm*-?b@eL^SlYgTuXFzclKr~574nX1bN`;aWY^UNk3{iL(rN}T>3pW$i%vX;kmp#(c?V4V^@%ujLSM3m`q>{T^I$2c?DXr*+gi_4@2TjNvx{lG_-NUVl%-=Y?t~V>sA{z4~iyiu@E=Cn#)J!%z0euix6Es%k2WIPRJEqI&vPB`9m#_pv5Mvc|}olr<X)&j5GTvT&8UmrV0M4r{MCk$06Y4H>$axk0s?L-kxP07i2u{o!=QkrEZ|-g`54LhOUHi1sE?G2(N<{i+L_@N@!FqK6s8$$iMWg<RX86&+2@DLTNZG?0f8};KTr_P(H-$sPvvSYS;RLKT@)I@HN;i&v?+A@ENeCIkH=nL{+3+I_OiG#ea#)-x^;7tM-H(*>px{tIV$TXIg+L{YMQ(2d`-e;x&gb5U*e3mmAf+LzXC&#G<)eKh6!3Ft@(+bZ9K}!-Y=JfY?>TAaV*wBpL!B^6Y&KkAY4arpeC~dj=TjD}sKh&U%GK+N#moaewQ<|MIK}!#Mj>Z`K4n@*#W+EVu*bQ${pXf|NFexnQfMx~6c>vYegA5K|g0V1?ULea8o!D5U=FU#IWJp!phXnkd)A%pm!o{O>cpUBX3RyQ!66L)YMPEOw9A+2nb72x(UoV+J4rfcuczlCH~g`H3ZQp?{~`p>D3?s8wbf1jbhNCwIhT(0OnLmtyjFhT&Tl%NP#tPc}e@l5kNx$)m;)Y-8iF4BJ4dKQzcCHFjZ}xRIRq-jYIHGU%6sXAA<-(+B_}t7-S7p6L#kn4W+IXbE^}f87`A*C2){G#Qu-r|%209630cU;hIz`AC(D@L!<n%Tiwsztom>!L<5zn8xE&D<(A^>kenIO@P6#AqvB>7!kQ@rcR-AG@E|!a6**Onn?is+&oHJ^ks)<zU&_<zYjyF2soI6^fU!Kf`PY%v@IZS*_H!>OyKR0KttdUZIuwk7L~Fo<ZVWBPlJ_7?%UE5@Vq|SQary5%86O1V`fbLg`zBtE+=3@*VRF$M)4B@C^G=#?nk7hFr5FVt>9K0Ean#&<v$2tX&?S+zw9QQ$Rwt5*8w7n_D|@9NhD^wedDS_%B0&4W1IhwAi4gM0y~7n6#<1FPPZ+LY8gI;8|G1IONU%EnrNcTITfWOp!m@CS`P@gV@3PO?JTu8lWv;G<DrmeK&8%5D@^g<k)f<|I>WXt?i6Tbt<oP#-BQuDR4kprZJ0#y74lbLyyyN6-C#rbvQ-1fHI<Xq;Pzp4a2>taeW160))=XdnAFnL!V)|MT^45}bX!1$>8CKk_{q}en4_&=2-EAnLn%H~><J}vMPxGi%K^}j_&gHfhF!?S-FN;mU6{LhCX$lw2da=3Q>jUuU75opQ*yT%Fe+hbiFN`(@(%VVy}@LuTnnE%F?7|p<MgF=E9gYj=Iq4TZUY~F{b6sfvGCY($!)B7Q(l)0DzvXma+^rmFZt53Q?oG$_yUkx%2|lc0=~#eg>v%-i^YE>+U6LcVf_2R&U{3iki!2lVg+&qRj8&^sMEP>oPw@w*?x;q_mmSfcD%1g9);`ztRu0H;qq_CkcddzOcdV@uu_Z7IaCYVN)suJO1f!QYvsf`&6>=<9|49km{o1FBOCVv2=J<BN0le8#k>uDXb7Wm$&$x-?Kf^KlqhJsJ1;3F)S^G@dleLFW3tMl3os1*1QRGMEyHq0M+#sh^b5CF<r04gS!BZs_vJuhTNH?v##`JFtz~4ugKFy*xzChpcV<k;d{6gZ)D1DUnE096^8c4zGHL?2Og!9h`Ig%Hpri>Py~b0kv3zP3xq)hx{=RTr=|3axKR=ai>K(?H{ro14=H3@<wK)FG#Ntor47V6QwVO{v>|FWQK;kk)e{{nxsksT?c^jsPeq+GXFz}pC|9Q`%)1_;;!ESa#d7SevuXL}a2B23qMEC>Ju+Q|pttVsNK(cK>W<W28w4W;<eNJ6F6*}v(=m8>zquzGqp9G(Ufo{*GBE1$-jh)qX?uOUoyv+85ntA0~A?7Y}v6$pWu>Ft<<jM0=QYT<^45rtUD#1}vmRaGGBaoYug2h8Dt(|p7Wo&PhiY>E>n@GJB7vPC+`lFiCsL(G*>-F!UjcOYXAHjj7(n~`1Yqg0M&1n%rT6|xD6@a{_uTS77mVmNO{X)~J_AX7hRxxM&t8@GPK6q*^(gACNBpaoqmwTySMcpy5%JB&HT`j)3j1t9kKl<L719QBZ?Nd(<m*ASBB!bF5wKJMJDtsYPmGj8eCxeB(8a?k@Zra*&hl?i!0hQHin*|oDE>cl9o+rHoz51neM5oN-_WU4?&OE!0iU9>+FmAjva)U?fSTFablbcerZ2-vtC~qv7>G-?I2hi?A$HWl9eNl{aD*Mvr5T`w~b>dN7wc2yS2kVq}o7(Br!t?<$)mjN{f#B}3mG{vidcQv7+Lch5=)Jl5sd&T+S$kK4+6N+jDkOttJ#)+~(Y|T=Y85QBDxlA-`Y;d!M1v%2*pDxWk8DeiSFhygn<cy6-SSLL-vlZuD%vjl?IIJgh!V~s4xIOVaf7oFQeNo5cRI#}<m4bih%qAes{H)yc})w>j6l0~=u(f8(nfieBvi#dOQVFog$Pe2qAs)i#d(HUdb#lYauqK}xKQUtzP5_X0@iB$-u2MOK!{axo2&qb&zH+A81`hr^k)?!c4;&OCw5WNAoO!$AWGh|hOBB!#SUZ1yQ&~N`~ci0w4f2g73^>}rWv<nf(?GVY$GUGkr(n&2=O;Pei3YS>Ewkx&eZ0cVCn;M6G7j%SwV}6Yf_Z?<)-HAVyMylwUdh1&;$GG3uMOV;2>nMr^}vaBYDfMfc89|%m$nGn2kLoVsNgHHtkvPs*w4^0#L$xh;_0~cn7z#fy!FQ+xSc+L4P=CA9mUf6^5=BNDZ=5BZnwop`y|rKY<Df2kLAB&spXqe)XImmB@Lt$B~5xhz_BWgK{lEIhR<L8pA$s5_T=hx?=iaEXB}Xfcr(3U!A57=nL4lLfRgU47Kfw#o;@hi%s2EY|6_l6S487!@&Uy8RvmpvJ;AuPZLK0VN4Ww1=JpB#C;qgD+CSZ5kFKA@t)>&a)e*IXVMV3j2|jBc20zV5Vx;K(8Dh-*wQ$Z1zXN!RJ|taMvx7REEKego4+uobS2k}hbJ*MZ<Y5A!LJ~1^9^nzPEr6h;+M9H`XOHZpM1-1mlc}*fHCt>G(=3R@WC8*f9;ZN_m7W$W#SU{rj?-d>|a&&q59}|SWAU1bI!G(8)*r~@pLN%dE3`8r$1$5>~Jo7?<}4or+JBb`bkK6wtgB6t2)5w__dPEqfAaL!}|%1_Jl*aiOP(bjXYhd97BppoPp4*o?&tPYMDu4&R}lpHCJV+)co}~ekE%YHEBbSa=Wp1ACtZ`J}E|SuSQRwh|zQsv>98cTtjouwQr;6XyNW&Amq~#xJg92Baol;=<okt{<K0L^OI^rqj`G^i9C)5kpUZS%eQ1!<?Gq+X&U>|9PAl8ttiLt4RerGq^_-?|2Ho!-}k^0q7Rwdnbhr#e@f%<qU{($mT~~#D#l|crq9Vvc_BT&4XEdWfiXS4%|g0tOQY6~fd-j9+Iwd1(fxU-lV3>7=coR@7wc@n<`?yd8UF_dGwduvJ7ueixrqvk#hXu$EW%ADJo>H(HzSme2F;^qn^CPNz39RZ7d#J4!0S0BWh*ADQuCK^<x(c*l~3iRnN&3Nsm_DQ2_K4Tlke)G>j1Wbdj<Cz(va%^m$42tu4%TT1Bm-^m~2u7YSSd7Z!Dsj@3bY+sP`bkEm!CX)0WH-Sjj)xi6p@HYg10JX?_Ao<7#9CI43(iiH#9qsm3x<=5uGnUdr`5_d2P(Xio=WNTP{9;5`&fbP5mSzN_xwK^=?4LqDTN6$}Zb8nc3_vRC!Ajt!2{y}){*H=UzWN0cu^S?lCHs84y4mPJoTF#k#;w<v;}Mf%8?XYzFtp&s|*8^FE4-VDNCq2a!GO=w25>k+9Ke*`t}{4jx}6`9g;&-kTjGeTn&4OZEIX$u=@i%7r_p-$qewR<Ky*d4|%I@{~U`MAk8XW6$Jf^Kr2YH{-&Tw(65P#PdwE|1AQ>Y=;A0L11m_I7E!=;9AN!O2C^RdC$pI9|?2I&C^$2NIAHLSOj^*+Zzh$s;2MGU-YPy<iM=pA>po(2&Tiirp~h=IzNt`&4WlzO1IY{a2HYhZ;fF7Q3M#2-9<EB@KGN9(VB5!Zl0Q=UZI#Jo@)Uo?2^tL*F1D?(CIb8tQ}+Zf$Z*O3;VliwVStDCd4QxepMds&!N=&KM5nAAH>zmGbNS+;ga3f;{UDf8g1Vwng}TO%0g)qfz;0cnB8IW%ksir5R>x^dgqU)a?e%X)S!Kmk7<Hk|O;HGsxSy)?DqwB6H{zQWI*DjK!_1^5{oNXheOaW|14j$SsbzyH_HD3TB=G3#y;3V3J_B^r6xz%8+he(Aw**CdoJ}XK!476*Zl4x{KXOAzYD?AH-}z_j&j++x>6Axfz|$#q?uY3F)e?{tehJ>jzjdQl@`<1Eh7uA#qKzX%df8<v08*F~G<$oFWlb0M4AbgA}exslNrBWhY;@t;{~9R~P<R(tyi}+gURl`oTiDj8jr0Ib+2kaFHyPO~$v?n`^%U7Y!`n_V8Tr`goyQcKEL`KJuZU%Pbm)RXRezs(`C{(W^eKfeZ;ubtKfe99v^%iEOe|C*9nb-;>?JR#!XnN;uhP4d5GMqmkkRvi^UL;e$zmKH_h92?Yr-p_dTmc(XybiPD+BtW&)~K4dGZ4>zd~@s&&YQboRc%{OUb@_7vAuL`j}4n_fJraKEY_%i|KsWX(akbzbxsklF6_W67X3^8e}$c}Y3MVjFk_Ur9MNRyRvJJnm{QFj)Tb0w=z7;<YoC<H|3nP)0L8)3PCi$w17WDQj?s@qTs+f?5<n{cU7v3bJs9hW(!Mp6hdGS2lK1;a<N8<Y>;Qn>-u;yzDwAAxA_hQX-=sD&5HZb0i7cr0_jMu)(OMc*U;yAPu@h%UbBy_|U?ngE9@a7<hxEij-7D;AdK7P>6=bp#pyOVTf7AKa34_np+CB$2zWQ}KBPD-eJU0Yuyd0GBpPV==BV3xjAmp76%o9K`^1kzj$(mCx7X9*P%;g5%7CVd8s$d51CZ#&kkRK7irDL;dDHASkD+dPDm?R2(U|@xd*nsfJK6;i8y>73PE5rlpK@M3B6lV$6Pn>dZ#u6<e#Cr?RJ4f+-1$ACCW5HPO*FptVo;Wn++j6_0M1w2coRk9wZ=3l8)PpqRKj4$<4(`)dvI^3gcrmG<JL@c_0i$+>vP4l6;39X=~zKU)B5KII}s?d0s0s~z=EB(bb^xlWcdxEB_M$Lj9yfMM-kLj{ivzY99XFEV4l**5UkZHutL8oWz;vLCU`0InGX0DvU24=AT)f2;ENz4VlZF+TFO1pZpc)2ISKZ;s4RXI(gpIRkTrZ<ydXdfj4zK6{Sb32SZYZS}s?uG6@i{PP4-eQ}FkJLY>{8&%}IATohfajC`DPw~dkt{qV>lWK5{6aL|S!xW3$z+K@TlwBQEX*@40R#`cZwyL<yU{RlsOud!W{<ALyHq9y3z6}aCgH`A|^t+(i!0*~OmuZ7pWj544sg&Z%3?I?maU25+WM{?^M<EDR!;j=Uoopmfk@Sqi9!Rz{UE^H)k6v8NbcD2L2Xp~mzF<Bqtg!=n5alsPz;1}B4QPAjOXK|1w}&qI<tGm&$%Ee4%!<<XzkLNt+pqR_g%P^LMl_~Ae9;xq33V)GcW>Gm`Mnb%;T|Ng2!bG>EGiHc1M>nO0}vq<Y?S_JTs4z6xiljThT$<<Ue=7*V?<3lEQNspRVc$5rU^5}R$bJoSwzT{bGBX=sq^HqJEeQy=Z!|5G-P*w{Q6t=w}ivzC<_xMNwa}NHb58=E96(uNuAWr#sdooQ7Q_cD9QsAH3DYw@v)&Xam8%;fP7diB+5k-MR4GNx&T3-90lY`jwe_tteQ}FQUNc<y0ES(8-^zuO@ke0w2DP0P+FaOn}@1g+E6${UAWzwi^67IuUVT2=<?@$^}?b23!tQk5fmy&ShaRKlv>+VU2Vq5p;BN_XfSt?g2ikT+4!|NRnA^Sx>kw?2e(iCkREB|BMy#Ai9QKi{&OWbVWW@$qwB_=bLW~j=prVYkB{0>e>RC#t&olgTS$aMA`}2Pm<gDQ+3s{KYJa!x=9X<X3Jg3S6dspgtdlZ_<q})CpduB)9t|d9Qlcn|qNoZFDkzFWwQ#{7i|O;xka&OZtOD-u60;*QF@cs3M`d<|Q$!AUe3Q9}m~k>+1dQz!7Tz02JP7z}eu0_6hwH`^(O-Hu2rAE`#H1e}Z9ecPV1yf9{3$`BgAhJb2B3gM1!eIg=vaWC1U&NrP=E`k!%=aL1QW<$sC14uY~U}xKl%bbKtA*}=zj-H3Rpmtn{hzxHFOV-4}VjP&OLqzFi=5;6Az%VWT-HK!T=hVfe_69#}h6tfEUUk;NpUd>GSb{Gx`P@IG`hRiPAx;!OZzM1Q}3}F2Wv7uz3Cc=llhLDxD~ub_FKQkhVFS3jtFR9wmyZ;D8LK2yjZy{l)1zKG~AK=<eI+$LD@hH=%Rgk475%L5~r_em^CY5K=hhw~I}Ewv4c!w!?q!FVg4G<C{)G{}^HX4vM7iu$$6Jq5GH5>1^jeDU~le_neE~wBKENbPoD+DpD9{bl<O~Z0E86O{eYeQTAlYQSW#EXoUWBLimuzf7ci&%uF0=1d53X7gX4#*zrTq9hH*A@$Y`;&~?+Nj)Mf^jz)(rA3mQj&Tr@xem|WK-`|vzN{*B^YyoUCDRn$VdH0^eXNMC=0iBHOkaj!~I(u`d=mgzzS(PeKr96ozF(rs$_e%6cV^;E8%<JrQzuvS}%<g%2+t>*-+V<;p@3o8Vwb|WXZ13JRUGhH)-9dlUz2<>5vfjKKh|+fcDr<v-TTX0HbQfE7RrZkSUd8`nPZSPc?7!acoAJG90d2Df2d1@3sZ!B!PJy+#Hk&D4E>rtxA0-w&5{lrjn~=xC^@s_H$&@LATy`QcfigaKZQ6^HgBv>n&KG^M&jsyk7#YTWQcCKRr2t#AoZvpk>vWl_pt#ihqQ8J_1>rM%R_ggvG%FCNLWhF{{|tzSF<ZBh4WWCxO+mlPMcmc#937QISg$>Jv!;MHm6nIt3tcYpSRRkXLLRz0Bnf3$$m%qIvpiH^e9h`m^(iCifLLCeTCT6?m#S2Hk5bvuBkbtDc}f@Q$By#5C&Sq8;dJxSC#ic=8NGc<2z@@BFv{nsdk@anCF(Vd&#BLz(Guam*zQq(8C^p-Df-`Y_WKB(ybzg8cB0qRVVB4QEk~)=?NCi74xzzd9p}wqAyO}uV{V=<lc`~-9UvGpc2yD#;a`**U91=vJmNOGSAF$BQ)ertVb@i?g{@i?I2^5VFoY;25Rj>YMEt{jOlL<aSdf?`fZ9wvA3n^=<#Zn(hg2q_tb><}Rn!`wUSAglRqZeVh5>N!)(7SQ!Je1D`7io??O(HEl6BV?#|ld}JDF)c3#owqYQR)Ad>qo@`XXeaPRR5w5{af4iC}ah3$y#=$WB4kdz4JX;N)LLp7(Zkv)QXmn&QKn55HSL7H{FD`BV|II6r>X)XxT&T00!CVk!)njjb#|9|)Bu98O_|uzV=>L!oGNV1o(@aR6z5Km?$FN2il#g!Reh$Jw2g^sPh#H$Z4GFc@|^TR|x7WD)_YR@77{lm%4V<buJ1Bc&%{0DR{a1!bjybM0KhTH>O7Es=D)Z`Y^+tdlLFIw97(E|*K>2{%{Rihrc*!*UJNM{95^Ly3@C>k`Rao{D8GYcY_BDht+Yl(DR9q_Hv<g^@0i2$i>vP%+F}M*2j+toOzHtWA9y*fnr#h;<a=?tR3X+t(b7EO(7jrjAA$M3p2{WgxAjuuaTWHdSB=yp>8tl(9rCL9!LYKvG$*B_K>xktTRF!J>%>X_T2@f(ciUMqEjktw7Ka=QZaI@e_4;5Q%C<aaX0#))8*=QfAg(j1mdW7kV#3i``pjDt&8;DK5PV!oUKNs)+QOD$!I-Y`5pYU_>I(ikyr@YDWfVthTGK>JOd}N^Q<Kpk~FcEaMU}3j<v)q>DpW2I*pzCpXdN;ebF>$HQB3BA)naNR3z!ph_gls2ocKP&YayN~Lltv{4uYsCvpfif1>2B~cf?$1^R*+c&%vM%gTBRCz8Bgl=7)>SFuJFgeD&?&IKVAW4PFESNM{5+qz85+q!tiD6V1m;~>C-X7r7u)5Jqj6V|qps^$s+`yBppan^!Hw1ewuB|Ra)nOu$EQ~EA%VxS*l%+6*F$IKCtX&H%sMm&z1rxKjx<D?F$`z}HF&ak1LfN&j@L^2{0ul<jHn0)P@L!$gSyDy@21aFFsG(43t;#|uY$X?I)GCtBs24OAUsDIf(kk=iqwrf&2;Ka+WgqCCS{_$LOJWPNLYOq-4Hn08ZB;E!$-$Qap^`8lSQj9;wixyor(#QGi<hdMo!1Nqi~)f!K$x6ztO{=xHCFRhR>ncUSW}rPb+UtXgOgo1P9{@<Mx|1`!N$<%<d4(K2)#oTOzrS%RWKD8zhY$r+XkX}v<BkHX2i}LkL`=QR3Mkj)b6qY8GMhg>t@8b)WP8~>}HQ=FAvK!6I%(JDyCJgV1KSzvf7DkOsVl5xllYIkI=o-*v;^p^P{}qU;aZ1ouio47uomTuYUP`b+jy}?fQ7hcDJUNM}`a(YZ-%)uqqF32J?kTmCjAFNkXh7|JgyHIhj3~+c1_4?^UFqGHgyGzeGeobQfpO79n%z?^lRxBx5N7lRr#bT^qVcYG~7y&4za@)e2SJObHebB4AXoxPamU1FkTkBq`Yl@B2RQO6a~jEolUK-K&)df}~&3h&zK~$d3$TbMQa!i!;^7)R!bja98x<=d}I3j~MRQBx`d;cp`$r!2`w}9hStB$OmDpu^(`33+{rhr}hTto2Dsb0hy)=&Px0Y(=<^?i0<CQm|*Xk;h<TnT0KPGr>>P_=L3h6maDFJd7I2Rb*;vxz9;uKa|fq88+!xrUS4LGlh##T5mh9!RVV-xim7(Epjc35F}owHdKg(F42*RWh}*;z(L_*!4K|SQ<GVM#CG_~!wcpR#b~t?fFcN2knU;~Qfxiy%R}I>9*>{l~UpEeozT#Vz_j~8GO#FD`iIZ^t>F?MQzqDV(qjB!jDXB-eyF}CJT!_cM+%4QW`(H+n_z5WKM8YZJgwFX`wtE!MMgHe;Iyc=yNa<u!OxGSC6chezAIAseem3Zm@UMVRO8yz8PslDAJ_!nr??HJTxik)EGm)05a0r0AazJt5fJEZRz6i*(70=Wk%Rl}AVS?1*!@B5<Vjx!`XoX-4|KZ|@wT?z;9?6EVbrIZ)a7tDwE`&iY!iI)>&OJWZV(YG;e+nF`rhYV^PGs8MfLyzwQAPMX!%Y_#n7S2%)JP<QL`}~llh=h18>HUSb9nrqg10_krd3~cf{FEr{Ikkc51qNt{kurhKVBpcO$euTJs7(=fBQ^*#>uDX(ZamG<W{r!>*n9_ZgDIJhS9YiM)ZrBRFJ-BU*594Bc&2f3V&BJ?=0=Z=y=z<Fqkg_$%hcb2o&raB6g*ySjtf&JTja#E?hyySs=zBRzcQYyBFz4RfAdXcs@MUQ{r?sQo&dqc!MJlQzV2#ytR5ZoKmM!OhH@^ANIhwz@Ad$OdbtS2!#a+4>*)8mi1AKc=wG+Q9~kmIz}T;M+1*Ec!zCxJROaR$`c(IX|!R{rIJ`3kt}ukkW`43HDp15p>2z~cd@C1?%}dgsWqt7_sK1q0RRB>0K-5492^peB=T@H7)z2QPeea-qKT9W5ar`I9gjjh1+k1H%0OZW0SpXa00961(}Y9wg9I`brEZSw4mVJfK>3*Kf-LqEB$5-on#%%(uHn*xDK$4<1XD(Vcd!s6gJ5U*-_+7QG2v1@2iDrI4mXH602!n^wzOmFWZjPX4aiPwNCTymPS+}Xk=cugu78+3lxPKbKUp--Z;MbRY)Oa=x&0?}hN$ExWl3Ge^TV+ZLY=NbbB0ndhmw5+Ene|^yWHBKG?e+78t|YjPxOi;&cub&UF59R4?eo2rlPl!yAnPnD@@8o_O|WDp@;wXRg%>G2a-+vNxM+kkWO+%qQr@fc-+zXM{)w0AKP`R#}g=d5w6)L&7e71(jNTODjncTXzt!}+%PjVdRMju?e0%icK2UM;4>Iw57&h3%2$Yhtsf-TSdxOEC&saG9TM%yn;nD0%Yv*y!)kO5&N-sQK@1igw2ZHQLyT=8$aByzG8t;$9tpkHM}s|$2m{s8(m^Y0A-q8+a+_ArK%gI(%etX!2;Nx{$^LY_sn|7&!~L-0R(UoTnUCxj<`3}V2XYz<yAE_huJlFkP&F%jgt{Ok2XZ86`k4k%BpHwCPtrJfSb*1o-)`_Efm`~7K3K#k0O_U-RK_L?_#kYPvN}?NMWqPTqirwugs-K&73T>k=bE_yTV1QTI8;R2+acT00>DNxd>fyXM(KgT8Va|5c4C0EM(d(G5LZ!pyjB{8%c$5;c0or-f`=prhNH5EP{mQ3v_okmBZ++4O_E=LBs7WmmZ*7Fs3^X$os~e5D#-b$$dy9V{#pt%nGMEe>=de|$!Ec{@9q3IYL7i1?QO#uFxu1F14X(iNXRTG$es0*Y8vRfNe#qzYjgty_a6FOs$_WLBxW7Cg&?fXk=f>qdsn{+D@PUyvG|Ba0&KT*&M168Atg=jDF88)aL;l4KwSUW)nMfA(a!A8HHULK0fl6tz&a>4Hu=e_zjqL#82N6mme}0zNPvvnVor}7MqTI&!Oh6Yf<>MbeT`!UErB&t17+a94h{|pUgXr%q#_J<N9La(fdBHw?&e~2A;(!3GHHa6$K2LXZ*4peD5vo;&Y$h~td^RQ@kRhu-;9J&n*!dG2^gay^_8@e16t_$6J#=UiR6q%Z8jMVhsww>?H{dmcuv?oMoiz|5<d$=@2!<3U`2>n-%t}UaEuGKNeBHsk(S#h$o~-C;KX2vRV9ca-ZBz`WVA7mA;L1313UIE!2Kn#%;i<1U#fx|C3+&{*QFx2M{c6(!2#qjPy)5hPw(oQ!?GuU8N@*8I}(kG*P^qu_s1mph%DpdVJpO$tq8cA1md0*xNV{pUmJ-(<iqmiL7G)oDyB1B?kI$Xx3Lr68|%8B+ZZX;BJay)P=3VG`%@2EBcWgXvE49O499jHpH6gkyk$}$rPtzuIAx|IuYzJf#QTLZ8*)sX;b;ztjB!bhiOun`P-X{cy);vQ2^H>NFR98(Ck)G8lyGxlTaE`U6GCHp+gSot81UH|-ET5Nbrs$SB8Sivt8c?~3#mhWwOhWx=*XWPW^n**NvJ179k)#o@pZJ-ilIlJCch=@U+QF;B(sAEb`D9(SUa4>J^)F{G3?ah+Po&3_e6jqfWlnZMr*%Af2Zr|onwN!2fc<$j^b-qX9J5u>wgw>8F+por1N<DbsQc(M+5C3GHD}HC^&q0;pqs2DM>Fn5COh6BAKgeIbe@b=yC;l>2I2!V)q+NI|WQ>TyWnuInxA9tiX8)`tuwTMnKiC>Dr_iDFvEJSbE*Pm_5?vQ=&z;9^V(|3`-7+jNar+QBZ*uc!U+-?4nDuvs<>*)<Q%*Eo(~!-?%3qE>*<FsEqyA350}<Xn?l$MAk$(#Jk$SQJT$bU@G)2O$lR&Q{hX?4Gt{0+Mqg<P~5gZ-%c*>Sr`c;Cl~&O)=5NwfYkU}g8i{h$R|uNp<@M;2vhC`k?mDhgl)fJ#afGh%Me8Gt1`*bC{iz=Aa$oaF<1{~SZKHLk_q1lt%2X^kzct*1yQ;Q(c@jdf&Y~BokYu8CNw9g^szW|Xl}C$J=wvrZjeq-$Yjt3-cpZrzcX10L~n|sLqQ=o<34yRM``%Bi>I_YwYVvXjK2Jc{__stELAX#B{8s&ejg`6gPWXQ2J<?pX@$Dq=NwF)6uxJZh&sO-#~oD6dOySF_h4JwHcL>zbVOd3%FfkSa1Zaq5+Ul~VqAebZxB@)JBUG)pJ6b3_>~>FNGsm9nZlE4RiY#D$8u0qGz9>qQ+Q`2hIzvUqpQGHwJKttBb3{RuX1#BzRnUW!H}`DDLsG_J2a+@KuSpD^jy*a?cPtFu=DlDmL8!(`L$VQ@NbgzsFE@Q`C}Qh6$F+Wp7>z@*c-dTGC;32)j(8l|1*4nZ6xs{1gM`PZk5tp9SVIo7jT74K6R+N8HG9py~cZzdF?ED6Ka7cf(7;1&6hEo=1<h&Ydiz?fy#%A1rCKG0tUx=d>?}`nVQf+<-(aIX`DuH_6(=@ugh@I{dPmO4a{OlYPNoOjQL&W1&ZO;sAsmdobh)<{B&DCas#?gJSbGaGVs7Dykp(NIx3qAQ7*obl$6WvI<VpNIr0#(;lwIuvq?ED8$Oizug0IKGz7H1+%H1ni%)0Fh*N){K=o?^S^^1612nuP=NS2pT%Zk8C1=#b!F$8FzhVoxvxzdL@=|AwRG-i(DQZj~IVg2UC%@d^sV4Z7)72Uh<*joesZa9`ywbf`TWnUwk?j>{r)Wu=WDP!16}vJ6z)>5loFddVb(F#D>j*gOEk6eCTqM4pkAo@jdL|4C(Sd#`)slBL+eC6Mfa=CAZj3q@9@c=Q(wjxFkj_<TT;BX!(*nn_`^cA-f9>{C1$YBztz*8r7Iis<RRl^YEf^mrgf%ccTswuwMA$Edd<}{in_>R{mM9Jr^(<}aX#&ZCrGgG#VTEzykr;?mCU!^@!IAte-yOuhB_Q=}hVEAuoP|<;Reu!=m0TWJj5Oes1L00v{;Hy?^diH@Er!?rBBOQk=@OZXO!>LUM2b?`;b+o&n->{<lM=ELnbzG;Neuy;W?5uP#XiN1653$aA!5;-j0>A)h99#vkC3|L1ohMbthy>6gQ&!QpdfLXqbOPQCcHZ8dN}<2yNi`E^7n?qJwTW1DL7O!i88Gq*RxM1FF|1kWd=Jl5KZ^cz<mLheY#pe$^TxOw&{8SX@3HTK)nSV%tk;kWT=B8^!sIbM1lv+hRS-Fl_TSZ%1QqZQlMFQ8|($(E%Lp6;#mZ<_*)CZdn9o#4krJy6*0>(6Uhi|tmj#%d*hWt>!K;a*u!%N%tYH>oqcAAlrf(4rVrj?`4+7vkWKA}2y$HJo>-$g%?3MtiWfPMRXws)M;IWU^5MfFKVr*&U*MjO8Q?udL%<*M`jS5ZJ;;1}aN18yTMeICq|7?_>URE2=UlNpayZPfj??*xxa{`x4*;~~{^q5#4JZmXxQ+>y<Hv!R@}svwk<x(6wNdy9#b`hpmNp^y$}Ep>SA#+0PPWmeqAONZLytYP2tnuUxpS8ZUBTTDqPBrU<rjkIb%NUbenZgb#W|4S#U+yI;#@l=f%?v{#G&h6Enc78TSHTPQJ~z7@vKD=*bZd@E~cX!N1+^)PzRc7U_9^xSp|<kyjwT#m|})!21%dwm;T_ExzWLL)RJ-1D}DMKYr=$Sj^s8Q(4tc(#*$g^XC0^3;ujIngZ+2gz=U?kDL_RIx5inq4nCM}l@CuSDkc)>+XArY7Es@||FT;zl=s~6(hQYI|AtiR<P(;H5In%^uqB7wR7rmP<7W)`)j!9jS$CRxJcLNsHIu*C#N4;jpk{QB53a@X(ko-~CCJP)c_D3R5l?I$>qO;kdRAkyCAdOfBpLKc@lmM}OeGb%U=W+K&k#Ks#^pEJpvzT^ax0qt^WYu+rx(-6&7*kM0>wZON|Vish4!zYxO#>elF#^${y#d&J)mCdqcQ&4E5```jT&d13PJyTWtib`4VF6-<Vr5w51Va{vS%t08^!dz{jis`9KGB=)d4und&j7GoYdw}|J(|xPZ>N4i2NZ-_Ep${;ODf=Tnk_lp0oHBl)Op=t}duyD6~BG6b#d{Dk6#tj^w*z)>PnI3W_l_Cmi4qRJJNewwB__RuuHbvXaDewn(#Sn>|HO+#8k|!iIU}Z8lgE`rUF9S|(<Y{brI#>J>ILZzj=ks2rOx#h!B-Gt@$H^n+vvH&){*{V-0&RHS5<q`iN3M&=)5VsbTfotmn@gxBTt%>WSMf!h5wt=iU53Lr5n@aL9Dk1N0)f7<<V{8`R!UV>&hnpIB-1#OLA|0y(nKu?d<1k)0hgH9h`1gcvSr!|;ke-Rd6z@a|8nn}Bpo6ho}^a4`lxL#3U4;R~wK3gM(MS$dAv&NF~acXJW3%4VK+~!1Lj_O8|U^X+G=E>!P2W&T*#??hq&Ycp=mcKL@T<2r#d@-bs?a@t)Umrriv5lX$ri~x$@WemaLV0i<?HKY?k2uscFSzW_VF{_G^X3eKBoD)?z~sSeFKk)wY-P>7u>X<msKSFtY#j}*Z6B>F2cv;6KygYfM7m06gRGkWvQ8>}akZC(8rFwSUp=sdGKYTZ<FVrF$(*~6crs_v4~$;H?*}tS!~`Zy!0!SvK1@9d>g7BmIofN(BBS4FMefyJk?$TAUt#;PbyF+u0ED0=5-gv0&lxdX%Zk#o9wUaNUQw0XXHFDJ-%bIpggz*8C0SXsZ~P(D=ww0D29^juUCOY{%3*|^m;R{+r-03t9YY|+;xH#4#htV6J9mz22>Z>YhKg|gu%kq%R|in7SuPzwm3v93_+eRbKN&u$!KK#}AaCLV&6(q>f`H%v?8XElv*FvJ&$p{wb$gWiv;_u25xL(5Qao#zsZQG;af|qbE8=n3mB>o=05W1)4<kAPw=C%NxS3o9aKVN>|2M8VXu>rXB{$|J=h&%w)XxTy1r?X$zY<V<f6f+gd0oi?vIYw56Lrpft=y$p77X;J{`~-o#-WeGL;z;c%U7eTd^6+Cl#a6-hqS^RGO$e4>>&lJi<C9HA3~jE-h0z?2~a@!fNv-k>Yj>L8LE-4b7eZ=>QqDjRGY#8GG~?QK((uy?aj#lqq>HHN6v?W_>i==TAu=`E`aB46CN2z=X7r94^U0c7ZsN)yxjC~u|tzC>)no@oLXazWI!deAizmItiA#0Xp*oNNWb+uj50d|nKF0HA!Lu5S30X;Y>Awb@9bY}jE6+go<hH8j@3a7Q=bC?^td;?Fvu&im#rN1M`owa-IlQYx)=oq6j2{=ZvY^MS{YdGg?tmfCB(D)0-|w;7D$QFbNy8v#u(Gf8H%gZI)f83BD*|3Wc2+PBpqvpz^x>=r+G5~SSx~qgB!vjKyI#yaeC_j(#m{Sf#z9KTv)!^s4>Pgi1LT!z(iCm%Bt8L+=WlQNiQ+!$5`wSH)#=q+%c}n{;W~qR`&&f?jys;bSLIalfUzkjQdV`CWi(_^i)_UrgI3D7bmET^zx?~F)RRCZ^_(cRZ|RxHt5Bd_vPyqP!<GgZocE%uuq4O9S{DofCU?j*|4MXs5JqMO0H$uTraJvb;6)4?<vXVE!_T_awd(+oe*z{26pHt0IvSe!v+sb^-e%{(H@7vUoo6S;oAT&UUvz^A1pszjWE=tfrDLqk(IkugR^&vwWv4DmOYCQ<HfE8a%?16ABP;5ELskLvr-`BRsa)q2%ReR^j-7nNu8WYT%p!Nzn+s#rnWVR%{5rNhDVjj%Bh6!cv5||O)wPLjLELVYbd^ff>rDgMyD*+{pB`0FxM<{z()eB2dM1(q>9;9r|~X2V;WhlH<k%mlSF><BN(!2t_iHB@it+LmP{;^n0jIwYgXFG!BJOn052c?y_gC6u!lnopI#{|suPJSSi>tI_}6CL5l6(KpP}ZWG}6&?aU*iZK?r1B2blU;*!orVz{|sikAfwyGC&;$HZ1gCLzbHEzo<@T`oMpNkU_?!3CocS@&_2Jd5hLH(r2E^BHaRju=$K@P)L8cRkN4YHP;5?X*GbCwZ&cI?T~JYNXF+GsXHkBuFtPvx~uMsILX%&D(q!ZhN}$T%{E~N3eFWff^1vvY(13M&TBM+g>|?bwJ=d6!|^bGN~}YWikR~smGxv@qZ~@Q<eW0B=B|r)J~13cTzNBw<<=9>10wfv2D?jRK!>!(qc&uRpO}({+X8(p?!<sbTqdA|j!c<hhv0RuXNNMrpxw0L%!rq+SCrqW*aU*17!5?WSSv21{_Gds17O69uhVa`H;pUe#;VbwPUv@f>&iFr@Mr@f_$K?kMj>-;_BAaNzlT<#Zo0P$w2#RO=k8gawzx-Jz_96<R41!GzA7ri8DxW69Ri`2M5C<l(~6`@Bb*Pz6`@x2KA{$SS*ZP8RDZ>V+DJvxc^46zu9WD{zumA}4}cewY(vZyV#Zav$R*cl1oZ+r?R(PjPb2Yv2?W~3f~KTndP!8D`ezF_q}Ph|5{}1GsZ)!ta5+wDFGorqi@XWL%aI^Xaaa&UShO4EWdbX~=s9XhS#dT<ETAQgID&|iKD6o;M~w5xmtAj@An^&djc7!AzaS;mx5fsuYYyZ3UcsN6O0aGlj?A#-_4Q)U3N5(|2c$499q-?s9JAYD&(sC+1N#E)<chcBxLIq*R2rXhj(Db)(m3gr2{nD>e2P$=xvhSQ72WtiR&&}Ca;{+WB7jh`(W1iGnZPO|lo9D+dq#<4gFitH5T9xDO{Y*IG_;fA{Q8gXhbGap7uMX!7ks&|+$ur#TF7opwoV%6LS~j4oweGdLzAFOA+x>c93qlSFeuH;Ww@g&ca=!t5TCNXfQ}7uJ8EI!PrJ>B!nKLL!Ph|O(om+w-W@ledw*2i1v`z+%#;iID=fU3pHL-PD^NkN&-pl#jOx1aV>d+tgN7J42T<z)%GG0T3<s8BXwPY^5r%{HNt}S)fdefMst@IVA?{^ual<u=%-NU%x0;kH`4q&;tL=$T5CqeRT?dW7=v|sZ)}ZU;iOEgG&Z6rJWJ|k<mt#~(3U{4G!ntOe+!r_mSFM$_Uyg~x3k4)o_v<2{hoGSVBeK$C>^1UX{ri6Z<=%=(tcy4oOZMVz;ODcSU@vn>cRimqzR<wIefeC;+Bx1JlnTX#>4<WJnC%T3w)U-<tv&{<O}S8Ybja+(%}a4F&29rp2^!Q=TNWpO_%y|9{F!2j4mt1DVhcMBq4R%h_}zq<#pKo^B2T&4AhH>jt_3j$V5c-qpqSD^=wT6{Vg@oReq-uDlJb?9K1*D0r680|{4WnCp`w3erk>xh9?CRZrdU{`wFGkd#^wS$Q>nKz2m@K-)hGDz6;-TjVV14G&k8MJ%C)U@78k3?R4xd~*q+lH?G`;!0I8HmP5J<BM3(v6og&vDg>8ABh8^peAtuNj-Ys*8Tiz~m5iD`CzQ{n~==|gUW4g*aWgGhpNI~2#6r`#J+>9;P)tz$i`Ui;B_Z|i!`GZ!GK4TjNWwv$SPSL5`@!?)9yqUN3LL4}6(<`=NytN?!lsjIBZos4bYxB$#P!b&8XMKKw>SP#Uq~s!7reaYYwO|_`rl>AkdbIK|gM?V&!;06^l8h~{9%`nT(UnC58ApC<(jq?wddVcno!JZ!0B@S#W|rZiTB=JkNum-UT8K@lrpbSK-7X9vwu>KAh?k1~H?8e2DB*m~*r7{l+nI1jMKrDyrLW=Jn39yE&^+7jlo1YkHJJT|`2eV72;Wkc*`E$~4+0}#sP5!lJ;A=%`9ZEx{~~D%&1DXqMo3I;Ig*)15KG1@Gv3eFCGeDI2u@eqH~hUqw1r$WYY+_1#aD<#DTW?N$D!jVyb}xUw0}5Ro4x6`TV^MFEazl}J;|t66%(DI<12$dZWW-<XO}KeZ_?EBvTJjQ_wD!PU%5=o*|O-!&Z!h*Q@*nZA<PvB#wj+UBH}7i?=xN*z2m=U-9tGqLSql<s9k~zB)v$iuYmlwivH7)7ZAn)CCyMNJcK0*21)3pQ~+2&j`Eu>c5DamuP~`r$G%EtJ%DW6PYv>E!fsd(HH)zofGLg`R#7E~&el!t0lo%R;n9XQ^Ht$0{}zE-dZT(#(@b_)2<7qM$pSBq-6U+cx2G~lS%2(;l{;iv|1-eBV}QgeRHUUZ=JHvXjv}pLAC;~@$JTz-D$<w@9ddcv3-SjL50;r&j5!B^vgwmJyrLo^2tbGPIX?{}!AK7$_HQ^hrT*wgDFFjqHy%I`g<NNFMzNUO)AHC7m+Gqkbu=n!)jNFB73eZKDo+gEy7{c=9Bsmt-6Ji~l$%wdI#+W*0Zr318=e|?7|q7;PKYo&X?kXlv`hIyZ#?*{zj1WuxEoG(ST~{YnRQ~_d37++*Gw=8Ir?*R&^z3Nw=%-%#^Z!R-Wo#w?NB=6s-Cjj7U7`5&5Q=N<tQTSS>2#1^+3;H*;2;0SOrWErsFG^ssd%cM|7M7paMn1q#nhD@>ER^K_oS9s$?(maeje{i;Jw&=QD%D!*}M`r>Tv+xfCb*T~~Re-WBqK>Ip<jSz&tQx&RhyFV@YE8x8p5O7CzK$*m*(^#hLS&CGWufV^L@LmCLBvOf~xSI@?F7<?<bkjxjMmCBIa#Ah+7TW%|ht*kNmxTFQaCOq53cUgCh6iT4YjgTmSx5HtWIUzn$j@$L*fu;L(ccazIa6WXPxKhuh81&h&>=>!gBar)~Qwf!SCiq#sWlN@2&{vhtKrGC$9>kA5z-dCgBl2q~o(DlB<i3N|HK}&_(K5vs9yeQX<HtF?h56L!U5o?~04{FYEQL*kILAZJ2U{iiX`X6FS3xEulwThpAdkMh?Q~(9>6r{J`#TT=ATlA;Ed$OUq*w8kLbvOX>6vJaGEf1E_`7>qIvn5)wum8D%(LDN8FwsZ?PX|o&M*4+A*xgYV_zUMt>bbXAY|}*K<X#`1viFS<U}QSau{ES{R_djyczJf)W(lVkt~P-GVx~74Vom!SzgojRXP;G<8Mz2t+-Zbbu3GKeB78|PgYz8iUYZpWlTKu@p8XqMK~V%K%OfD6iDu(?;9vWF$G-wzd6cPJt-Ihn+InRHf<wpLRcvU{=Uz{7+=^0<q9~WGzzjWHIA$36G%%Lc(7gh5Y`_@R7(TYqAHJxg|+J4v80}&SQ%XV>%LH2PtL^)!n$#DSY>dBBHkWX`&zZRWanx{(!#+kCS=XADX>Nh#|Qk8WdkT(*m8zcHa!}({rmz&?V%jplVF2y)32>320T%zRJ)(KqdOhw5(S%hZ)8=lf1u5kKc%+;ik(?~Fctd}lusgjDj-UTU|<}!B{OJ>_feywp>D}BX-kQ$be}r5!hQt2t&RmxOvD$ign@ap1Cc}B?s`!I!MBd80eRgaj8i%rWK$Uk5=fv?z`D4EHiVVG$Q(ED5T%rJXP@YMB8<2WbUZ9ZpjH+zCUh2kdk$?G&Z0k$Kq<$#iGH==s#6KRHA4|F<7wot{03CZX>}=#W}sfH3sEPXMbNW~T}D;(1n{)ckGQ<?VZD8%2`5Qy7my??o1)dLmMu>+H9iS^IQNuXkLBJW+RZG_p-W)?a{@@#NCg{F6^XWZV&Hxt@WX^&9xE^IoB}r)@-Fp$(LU->ee^&{H<ZT1$LJH0Nw&`wb!4%E^;GD_HF(^UdP`6F?(Q(nM9QTZ<>Q4*P=T^87@k0bP3Jf+9#Ko$gqrPMTl+`wcH^}0WTJ&3;S<)6=-hEDSy29HT9-645a8YmY*Xb&#-w`{i*0#o%rpY(2xwNz(s^Musqv9{&WA5BR^o<w-G>Z4U3xCG7!}sg!^%KdfzciW7)y2bimKDu@%+dW3q+`E=!P<}Rl8rsRt!bXK!pQ|BCtyZ*kWpdTy~4E@F^uW!gAgc-joEemh#F@48YoqCx%$(N9NHRfVH@ID&#unSmuOcLGPFRfhg{exJax~|BT(To-o%!%zqcbt|HoHybvzQ>`S7uKuMfz$HGibP5|^U970x{JRoQh{)dvx%rjmx3Il`1^qw_@mk)`~@0HsulJvJ1PqU`F%kFK{gGE^u+XHVUwTj$#`1lI5Tr+Qz)`2QS4(!c1&KYS~|F8lAFF*sAc5FC8?^VykGbfIx-ZvscSJoB-Gobe(;XT2lJfj1<Pg=tUu4%YSYosc}RRu=0)d~8ZnGpyg2h)9cw3h2GIS*!5d{x6=iN`%+pfw2f;RmWSdS%031AgligS{-r(L|+SSIou8jWmJ>lZjs`rGiYl@8>JiZp)ej)xE1K!HIWRJe!)kdPkQ9aOMjGFEe>}tLOJJaSm(&1YVGvSom8B9#~=MTDBc;bLlT;NxIgl;_h6)*2YTI*_Gg(25SF@sbGg6VPAq#)H>y!6cKR`WyDP2UEv11Es|10^{y_O30MvM=Wq*-o+P$M1Vi#3aK?O%)qFaH8fD?n)v*f&CaMJ!bL;|IFcsmKRe;sy7(MR={zt)>(x+(|Hw&l(J&|6@Wea3rXP+*_sI0mmb|PIP8u^rQB%JhLC97^a$Mc%1X&8DWbS2p0R}R1<U&t04FbxS+Dg%x%ZW0XRTq7AVVRSwJ=1_KvQtAoXWQ2ni9u)B8Yr@j}J~}W8PA}TD_bEB_pVe|MYzZD)>R|;YPR$(;)LsEII6$6GC3I#f0euu4EYy6EZ?};e<u?U^c)7y$&r6?@y7}4Nz@%suv{3*lOZ4MnW8cH~uls^JM=(!EA$Z9_#wn~M1ZKd1VI7g=b+4(w+@e7c-ks5Al$%Z^yhD$dc8m)DK9Ze};ctjOJw-~@B>Qi5Wr>QZqcqQ`PWJ|llEM#w!hl$xq>mSK4=kQcWT4KGfS$OgEUg-@Hw`#DS?|AwNep(lK%y9B1z2Or+_PPKf^=tO_42(%NGxW;I)G7rA10NUP@9gafR=xlJTwcZ21aaVqm$tJ;Kp|vGN<(vWMP88$UHdD{FaAcz1GWa20;lo3k-?7N|-lFC0<a3hD7axYCyMc;C?isNJvC{<2}LzX$}Fk4mZM-HY+Z4AuE#HEgz^;g^Ww5!q@{YhvA(DXOtPkVh!$_IdNifd-`i3NNG<R#<@WQpY1F*p^*#RZZdvkM2BG+@2kLA<<g~D00#al$HuY=he*}mL%^>0HV5s&PQKjH9UKZE#QM2r>wAmin~uKVPidl$nAO_ti8dz{RvjFe-zpfC4zO~O9kwB>!=&Z}PeKxVI_%6efW~=)rX7bU6E8w&O`HRP<!Oa_V3sEE4aofqbKq=dgU{A09Lx!x+yshRUf+Ag{g`WX+!BF)`$|Ny6o%Kr3|_=7(6&_>V3K)KNLe0aJ>cF$Gm0+v$^rd|&#;DUTIjU)j#K~eKy4a`4EP~Jm|uUgNyQR>)<(*v>k_CFw)}690DoCb+f(ryM|vp58dw$U>zF-2s*74^kyUCqA&Plcy&dVAXcu-+n7rh;r|$8zUb(4f@H*pm(?;!T&yoS;pMywic_-bNq{1-sh>3It5d|kif{3t`i`b5EU5MSP$i@daBow!_%Wqp5`^6IG3QtJPUApE7V?de~=xt4vH%t?vzXaw(Y)1A;f!xDLNHH$v!6hS`jZ{$O8w*c2W&wlvu<5#Rm%PoxGTOOE3y>=Qz#90j?iahJ;DIfeem9}zr{UHAxoHyfV7*+GcUtW^T~6bLGO@agXbtA6g8WNA7N)BbsmLn<RQ~}Nfr0**<Vg#(VBzX@Nj3bhM!Hl-<RcT8d+u-ffkl;fhL+AuNGCo$=n;;wl-3ZehoS*F>&a8pvGDXj6Dky^aYJc^-X$Qn<Xj($O`N@OTS27lqE}0gqg)gM^0eHr$kV((&MQq*c+Qee`(Pe)ZCn9v;*x6~l-v`--B(NS{@|Yix`Mz^S&9L$670x4At-2hL2lq>i(h?kD4lh_cL%)W6PMlp{NTghvsqR<%x8`K`MLCZwzWI|1v9UAJY>!&uW<T$tD7bPf|jhW3~2Wi$xe{iu~;j%MQkfRDNu@X!7r7+>RJ*MddLG<4$kJ!3jHlSZb-~$ZGu-QU_f)rLW9h_C=`a5e;sy~K$^N8QBua}x*)RD{lbB5gc=-DlvruRJoSNH-1d?xC^}**6&`L}198whp=&*~aE|{Dc=bb0P%9{p+99_++Bp%1EQYz4_3O$Vn7N=AB(mGI3HrGMC<|KL-XXzNZL!t(tSz;Q^pw;~U&aD-WNgeVVi}W3%q<ifd4J1c2=_a{M}njRL_nB~GpS4}d9QF~fo{HBp^5F45-w-DJV5~!=KRN6?WJ<S$0oT`ykEpUNU<AV`X2@YPP#*ABhx!giSl+!8T7s|SY-d-&3d4>GI!cQsU`tevKYo{RI_#%0dPA2<U-e!)Ymw<;{-^+?xb^w{)e~l8YZkyB&^QhA*nFr<xhjHT#tK=-~L&XMAtGYTZ}XQd`NCM8=4TURt8fh6&9JrjDap|cWG9`9*^|x@N7un^WtD(O7Aev&5803!?foP5l3zSSajgzudPM->;FgRep~)YLE|e#CHa$rwpC`5e<OKu$7nf>H(-Kp!1UWD@edGXYQ!%Y7D6{OAMhDLAchC6G`}AGG;dR;5+nDrar(UbK)}g!%}IvkS2PXt;z@%W;wIQC!S};soOpEL>42Qd{f<KcH{e#Z@Q7KJM`SA*%woAPrmJujQ`cMBh3_jSfS<0{#pgF0x5ag)3w&-XIKnsrZ3{|vZ`-+?Dl;yw*hrjBa^iMy_OxxW&By!it~6nyqJ$9fyJvHe8dP1fk&T!CgwGu&^#GJ7pf#Vct~M!x4!iSR%vnxq0*0Odx=J1V8s_%&@RfVQ(L`FpWVNeSCx;u(fL71I2fYkv34A5-sT{7ef_-oLb0mg|z~I<3{hPo=OFuj|=vryxVaUhUZ6!zZ>QpFgNkcLL&*&6|RB}ojQ_aF)w^}WvJ~md|m;Pr0bI)=Mffnq^1&76$9*%Y_dhok2fs8z(Ro=!Yv^CSp&G1;X!MmzJ3(;z+G8Tdew6S!?c&71puGLzz((i3N*P5UE5aEiJUL24g(Qtox47Qi<z%*!>Tsz;}FzI-(F(H3Z)4JU!&TAW!R%k}@Box!LvaJ;XONWNmRrmqnFQy56BdB8iBI`MWF~y{f55hG04{l-)@>N_q*OPn9>5<HFY5XWLK1zn#hu%gqBh$NUD~^la{8%rB1@)7;U&;Ou2Rg}2NAZZXSw|WKq+?S)r^`upOn9F<V02Lm_G)61G+Bg05&S>PS}ct-+7XmCy{XVO9L@k|SvWWeSg6hkcOnd*HTu~V@7DD>K0YhJ@DeA96F3fB3KX;%4lkjeD>8QO#6!MaCsb))vW1oM08~WU#!O;9?$Xn+r5xqELnuFoMV$(Zd;R;(h)1t8nbGR|lmTeQT_;EF=qi|IxO;HX7Twg_hay*L#H)V7w8RX?d#GYWX6FP+ol%I|MP&Dqg7{*y499g8y{J3nm8xeJ5Am?+^S8+3o|xzU7JcJG?E~xeWqNE)$hMfWOPGB~#V&sT1n34JH6jd3sd6;aY_2CzEhU;IAj^APLkPEmmu;RqO8~SGQZhnMd;gHUvPd2xEgQ(ZyN+b+5S?j2$uId|v)g8oh{`=5N=)(JDNoh|mxqx%&5#(=egMtuoN-RHhMj*6r8zv%h*Ke-k3i&VP(;2H!fbss)s;mgLYVB0&xC<Bjw58~WUglkIF5MM&jxlK3|;}JO`~I=;{-N$l~~#3U@-*Dvj;iT`uwUPk-7Fl?%Wt|cZVLvI)hbS6*q#ZAz*n}awFpKF%Rt?C9>fwUYUlebi=73#Xg7_;rKR_8xeLInQt?<Ky7iMzA>j|SRHb0$uplHPN8?7H@=3}=L|qU1u<50S5~__K1uKHKKLE=jRr<!RrD>v8lmrcEd!kUOnSx~nui1g)?HzM9Y0);Usj7geqnerhhN7RC1%X%#vEfwXe;;#s(i7RNL*mW7E}tr`2(*@aLoSMGdiwfvJbkVePX;};aOshoL6+IStVSFf*{S_q5$aRW)EQiXATH>vt=WMZhtoc($U~@$uFo};tgdem%hqkhalh6iU)JBnW|&;jh7q_1O$m;XIuWuNP<Ne8dg9bBk-pAA~_DsF)Tc5FsNv`=?1xJnGG`CKEQi0hSDlt6q|Rrj#%PJ$RZZ|2SJKO)ZnS_Nj?piJ}1!Hau_}z$HdAIR0kVG>hm@*|1u4#&&6ssQ^@2^3v~?v1;xUhCRhX}mUP21lqB*VY^0s^NT_8cGf`->2WAYhW*@V>%O{zl1@98TZXV@?bOGl~gc&Q+*ud2w>9Ex=fx}rZl=<@;YdC9805E@7#(nrlZGU6_w;amZ$Ra^+miF>nCe(75H5GxD9k_mjksPcHPDh50T0mq#{F*U6+OxBx%osG{_d$e&tR`Zpi?O?AK_T+YcKC1hCD4nE#AvEDzZF^YZo=ubOP!3)qnnE!9$kZcmH|TCDiS%?xGgu<$%~>!BB1G5v>k@~`KF2;pik4l1!x2D8+-wji_$Jl?2~Xs+OodnTGIi?s%(eEHHNCusLnj;P+e$6z(It+-|Uw^BeWLjkQ;rKut}y=$z?=Ax4xhW)n|*j|9}v`2b>eoB}Zew2~r!pK=-hi!g3U&s?($Is8PwPbbM|fDy5u$ff_SFrE*D8BR4WE?#YRJ@@{C~g5O%j>SIpTjV?XM85Ubjwnq?W6*(k#wtyDKS$>p+4%cbGSedoF_hJu@@IgVey25vZ?1Oi+oUy$)x|in7?@j+5T*HSOi`p0R_-UDX(9H|eS8&|`MfXMs3Gx=;(#7Ku1vZ(=ZUM$b<{%t+b*T8Qc9W?^+T4(dBBdmk6t}hAJgIq+SwR;-I$*78V*8JLavc5ELQrVt;;5ceWN8UD%jnhs;cKQJf5aD{XIe;S88?|)(F*vDN&nc&4i7nu{v4jb%?oI|KF>*l(xU85HT#p5vr^z;lk$ONa6u5K2Ti0vN({tppXW6iyBROO$nh#i$RG2D6FveIBHe{D9oiN==sXb~y$oyF;OhDtg4a{j$`i64ouQv)3lRg7=}jE7lihN6`Ia*{%T6@}v=m0tx{S=}M_fpM`3-_@<vVtP^?qvavXC+;TqMb$Ovn*0<Fr@#eOEHR2rv1ZZAl(w<&Z%Z4FmzKVn>#Sdg6%^PX}b&!ay{k!6*~ndH$bbI+<~f30uMiHwenr#l^ZQhO8r4<qf!A>q`BP5P-Ot<6=UB?hHf_x)0%CUqBMk$?CZLh3&;}ZTnu37=o(Wh)dj0OF~Z(Ng8#wtCZMDyWPXt>hj#-#p7QEu{94I^>~OH1+OToPRUf4?sTp|SlNO!r}9>M=bDCaW7~wPZQ=-NNN)U@Cl)L#U4<pd8t5m=<~=+l{R;~}S#6l3`n7{((Amld&tYsrp;5UOZK4I?RmQ+v=`rHD5`4LgX0gEB*}`Q%5sccTM`S+><%C=MeHkCKS|qw0HvGDZ)o~v_q~eE$CUx0HXj~U!!`dD0hn6;WhqTC74fr}uyWM7l-@4wKH3W9jZ}pC{GF|o+X5@fZ{-;913U#3lcZ<G<xfU{35907xUVp}gd?|PoM147h@Yf^ur-YozISG9?BNg_Z&n#PRC7$%=Y`7_1p>bVGM?~<GzIEegL3-@=1Y#QR=s(K&_yBnTZ!)pt!`7?gl^ChI0z{Cq>$G(Y<wG8@2Ky=1@~n)at3kKT^(;V|-l_Q>M7O<Ev~w<lGNb)(8^{NuQ0ZpZkVK1Z0fAZy@b{*dK+PT9#cr*`dQzweK&QiDrYnpwz&+9>i2Wn-S0-o{J+hslo2szGbCvv;HMoQ&=b;7f?*+LyOm~xD?}F%y%;W3zuRY4<FGNGOJ3EK-tt{jOjr!uu4@gTwJe`Dg`D`OcGqM3B%jpo&Q<c_dFd&c1@jF-ntHBvPg0@st1_<^X2#=t?N#_Tb{N7;cl-@C<Y=^IKIoYv9^hYNykS1(yvQ=jbc-mxF&|(IWQS@{YBUVcXpze^j_WN$Sd7oSP4NJLNha@9!q&P_vzlkGZ%FPg?uYjYjcMvX(GVxm~^9nL;R`jEpakr!<bg?{u&WV0DC?jFDRdw~a8OAFW)M-aM4yyg`+O82Q;V%INu2*k*pkWOzJhqI2%l4D5{1S<cGIDZN;F!v6ObnBP+|i`GfO(_@M+MW%XPo_p*$QFc40(U2Zq&UJP+|xp7dLk6)p@h$zk1bS*cTt7%DSz%E<SQ$Trfm(;qIRCdZ|Wn_&V}^@wzE7&$RPHGO@9L!$re@Of4PuV30Sw$J%33gtEaGGnTi6EW1dxZx-&fsj^~})&5q6VI>&b`?+b)3Uu4#t4)sw(eeWH^P9#?b78^~&>Ram4Egw^;t{Ti!IK(s7ZM=l_!-dhFffR~HGzy@4|;I|>48E2`wW2ieKyy;WpyphnC!Whzs8)fLmjdHuU)!NQ#49D%A5u83;0uJE-ZX(k`1%C47S9Rdon3*J#7<(y|G0!PX?@$<AM?J0aJ$UR;)hJ;tO_Ltq4_#{&r+NeF;L0#UoCGDVaty0jrY4Z<%HgJUYn2f;DYhaVB#(x5MmpMKFqPDc3->AVVJ9pet4h4x*MP#1V?Gqje-Xb$69s?KeH(33Jbrp2;C-kW(T5=|G%DK<@?Q=*Rmc%-uZL)HC*})91{o=FcDQS`&R;%Jk3Xsnw<l1zQg)wn)X#+?&apRqyA4>P&sloS>XE8J9=oo7Spcxt$N|AH?1@TR%x`JR{IM2$G5i70u>uTOEKtuzweM+mCVh^>3Njbhw7<V9@Z<7K&6Qh^T;3qr)iV-JFNU<U_Yuo~Rt4sl$HYqy6qvkQm{XzN--e(nm?-${O$@0WjG(z}knL>Nu?wi72<*bTcR@Ed?W-rIKip{}{RDR3MPt0iNI~a>TX5fVk?`8d}&HglYDpTWBVo=GY8&Fj>ZO?(~zLvV3Ta-0-=dQ9(J^y8?FPl5tI;rKR!kb?XbTC>Og2p*`56K-2NS6o-yYtSDHO>_Ut%W~eeKke#nx!!J}`HMlLF?S%1@eG#H3RnXFcEr8W_O5+{}(*F+GXjK4A(pD8tjIoG!%rW|I2wZRUGO)XyvJPMsQl9T0NSE+%TO*zW!9Zu!@9~}#ax&E|&a%=*>cJUaY~Kob>U1n{oMDE7`2~mx6(*#rxCH-G-vju!h7|OjE22ud)ZR73ND!2xRMAopmvI5g<9yMfHxmy^^UKMYUKYUFEoyk27~ue?mEYZp`0?oJuAs{JOB)6b5|Re~>bj1C{P&w~7LsuDAA^Qfx$JtHjZ@GBEc`jxMAa8C-xH{KTp+lo$mlnTzry<huY*v(%{@9k4qhh{-Ye**%@=tbT#rat!xS=JO~{zTLu}P+cjvzph(z!`h^xi;3uJEZeUSDV`p@>Rm8Gedy;e1;_AXm6OCn5m+ItG_XIz?>D)a0OH@?~n2coxB8RztR`rskLFx{2gacb7F-IaHth60RlPc;s}Z1I2Hc9?Y|K7Pg_Wsa*2%Jb<J*ao+864e7Ju{gO;@KU6Zx`ycSkYxjlY+_CroeF8pdr|+7o~(D4zevSGY!{&fqgv;;OZD`y>wee+-d)ImOl@U@`y2!B^mLiKo(hJ_<egCW6I|k<F$WHFJYOWesb@Q1r!5KNblvfhzdN&2ZLZhX98cJpwm^`}1SBA&HfgC^R4I~^ONTtFfXrfBOW-z0`~5XIX%`MIm2xU~Z*?X}=3?Xx>_HYp3GX%*h5xBb#bMthJgH5_a>*tl!qrj4KY>C9J&XJ0J?+&weQ?K`>rLhzl@mw8;aBd2F3CK=P_HiTxyb3;S=_J(NP{X=vvNC7=$g<+v3<vAo2Dn*`Fyy9akkIAQVM6W2A~^rfGmm`=m2MuinE7H`$=6>`7SH#2Hm$DAC7N_TXkAv$ovY;y$L3AE63h&5MTb*LonHzn64L|DzB}{`%Ltjo6*}C6Iu<|sko)7p=DG2{hsCcr7CAvBzM2f++!(q{fu6k&=Uqmj{iFJ5XFthj7+a6%##J;#yM)-6i;%5tMwhLs`=l9MZ%HvD?I@au%nZlE*?{C0%dBNEtGIi<xZSHG*kn~?>fQJc>Xvn;+*haYOPNdmECI2eBd{*YRGXd`3zz{bCmmsz<etS&0(#Kv=^3}DW2%;0ZT5JT2yj##kv4X5J^qSiWW$!l=D_+IGuX9s0P}sqoQVdm9fEdBn<B_Ylwnb{0PAi+O+>q5=-~OMMBkamY~(k;Gg<JipVtlpsBR~;Y<uXFzmOe6rcO_bSiKtCrwK$*&<Lk_mOyz7>H4O5JQW|M5N;H3>PA*Q~uvj0m0X*Ig)A|ZH<v=FoX!k#ujC!q7rE|6Msc`sD2YVy;??<Um`ezX#rR_L5ZXGp20!~Jo%#U5f>85LWCzd!fw7n?jo*3ej+rqAWz6e#X5Re&}ylcDH-sAUrH4t?C%u%5O7P7Pg63WxGb~iBIb4pK}%vyrTae+^emW<wW2uFi23!Wq2)^rQcgunvEOz2j>%H_Aawu9uct>e`MiZ#S8sfoKvy9jdRln@fU1AxbIE;!326l?CK0GtaDcuZpH5NZUQ@ODx95NwOzxcLE7gdgQ|gG+C9q5qgB7|U+#`7Tn{_?}hotgg%6Ao8o<k>mrJBF6b6I+{tlC?-+Z#)ACR#0m%Y!bY#qv*R9+^_UD;ogLI308TD!zLWQ4LI!NhVYr?sH?MCX`9#_8kqnP|dy<SCeR(g&8Vq31xv7F6cxw6oYxgQf818ANshUU)zqB5}@=3O?wr6Vc-A9=O9(n1?S#I(q=T*5vgeENPgbTl|!%i5Tw&Yb;P$BgLau)69Dv*TSHq*5OE|=+hVIgLMZ15_sr&NDoc&61tiH<nXd8}s9>TT#Bw>RPDpS~>l1cgTkCggrTnPHtm)3tQGvmC^#Y~n7tXe|hHT4EHV&vQ%Nd-2rU}Q*Jvmj_r;-Es^(%r#VC9;vppfHGn}C^^PA770wZ(>FItHN%q&F_RazQ&WDcX7Z7#&^>Z*wNZ$}vekX_SH3nXRNUSI4{djUdsWpum%(4aidn8m?9}hcU{^6+fsaMbsX@lks|5s7+7_#NtA|^^i?x4`;%CQ+%C0x&>xuPklptMJdl7zT=K*^D}*8<fCBLQfYsmXQCW|aCa6g2H#M;+nosmS9)Z9{Bc8)#u42pFRQMnoGaXHLRO@E?U7+(!!Lm(0DvS^qSI_~5|y08q6n0O!__BiJv(0A{~~`IU&$aizoIH9RV;2#rSpUq9v=LEGrPm(%@Obf1@~a~3sVpEWYv#e^8r#)eBjz(;~P?HO9dx$)&`XFHnxG)2K^S)0JAzRv=7#RP@;5N!#S>>=0J(f(V47LC^y=HI(xk*C(U`<epaQw+P%}m3tgu~2jwHe2vd5i^h&0sfTXNlj3U^-6f6tZVGfK=j&Z7qRwGDf5_z`nUYfIK#@j*M!jw#BTjcA9vJ|gpE%u{anvqG*pDQ&UOu`TJUeFew1U$hQFK18?4RUrJcfVkLey%Sbs*aMOF(J{$1eZL3@SdUBkxPCIOb3#CBUUHzOuvi<QMv{4=S&}Lf~oU!38(27FHfLVlDjLoHlzOGv6Ozty!MZGr<j%jP2zP1Az!3AVK}hK3ybEOWtQg#=s)v2sWJ1E>0vOF3CRT(fns#`K0ZH^2vy#R&`ByyrHbnmuMc!y|Lu{lr5zjgM1rwbf-$SK>M3VO<HXrAfjLF(#KgbyagSWQRh8eF-$tHsu+-?UL0k6^q|;$N`<bk$z$s<ORK=Cjg_`9d%p<u+M2+sk37lv5BbEFdQudJc2Q0!CVL<ebg#utEI0Z+n|Ks!+#G;!e)Vasl{^vM12z+{zMbRFjq&6SY@&glBtWi)DeX<N{++ga#sX@QdB=Zp1&<>MRe^do_2W^#)0gly@iw;h<075MPtM0)s<u7Frg`vtP3xL(loqY%(>lMaAk6#aMo*AF?=O8cvT&%|!0!t1Dznp={1ZE{+MEcu;`RHga6hf;o>_FrKcv6!L97;F>2@B%%ZYOP?d`f4{&-ZI%82)6{eWk0x_d6!dO-xW1E?WJq8k|$+unrf^2q_-8kLEs0{HZj)>`szb^2}NRX243#5@xtDrvJeO@2WI^SRfGKOa$9ZB%;%2COxFl$(8H1h{KtkG(NSYY?n%?(0@6`REWmd^?L5+r;vuS4YBVAIPE18Beemq)|C3uU#gK2G+gS0h%m@WKm~>9+nNqF&~Sk2&Z@N-#R7bA&IK*p9-3&!j0$c%0<x*Cy@FDVmdPGa@sa`*)h=JMWci2uQNN2YwQ6Y(@6>WKta&pW&y!(!JODMi>uf1-kmpN7pA6t8`lV76jPkUh7o8FO3SnT&GRdzOdfRT?xw9n>{uqAL;9HO4g^IrBbtpV*eZ{a_6@~GAh&Q|T8&h!{DhXCV$l(lZ(?)nCuzSJdr!~FKx^^fgjwj&BI^}R;Whvrf?C*_u-W_=&>@`#%zn$wDP5tk0DYeYM@sF{MY}8L&4?9ua6^Pd+nZzkd1$H1Gki0naUxoc~*hpe`E=lK3EJ4Et&doD={o@nObePZ#iZ_-4Ec|wVi1&Hvns>(O$dX;we;ma}bp<j&);~PI7-nh;W@_XP&PUu&UEb+d(HXYlWcJ8YKFvB1^xx+bRV%E*`7b>zL3ktL_NieULwKMr+lTux9gs&hg;jj{cIi%{gnd$?ECcj|l|ZaV+C#Zv$u`#}>W^HR9=Lh%w)7rmVREG6_3@wgj$j`u<*5mue-*ng{&a;r@1+gDd<O2(Id%9|S@0fc%ddXjXu;_8y@Kg`fS-0%YllT6xSN_DVuR3)cSGO-jjpa)hXRDggZj;L3I~b-A=dTRFP(ol!Lug&Adl)qw~?VxzuAF&P~c4ls7Qj8-3>52fgSq8@m|-CqG4WV06L6^r1hu1u0SdRu>i6b7^KYm(V6m3c<fDHx*HbSBH?EE+W#OVexe!L^YVS9UVfSs(z!y!VxpuojNCBlcXDhO^g#;eS%nYxa?$SA{lZ#r-|0y04GfOY#*(#}tXp@;#b<}Bz*tM{3~&Kbg?R@bC3D<2SIDlA;*%(~XV765Gr*!16Rd8A51s5H{g~oY<R4zbRrLj~3U-YpkiePea6$Z2O)sVUmfr(Wu{R)TL81<afr9aV1X=h-gs&Auh#sj4qv_6rphRBIp-i(I7Zhove+htHLY(`fM2}BGihp|23LG(zU@=SGpbH3Az)+zI#3ee8kl6&3@<~8K&_4xvQ65E$bu<9YnGBkyOQ9V@1_3m<n_C?0Z)e>;g_OwN2=!*9*@8GW?c>6JJp;l4s0L_kBIc5TBk+Tc%gJJ)1p%ij-;C;{Z%{7><e72&e}5ZEt+4MT7!tlk8DJa{Qxp9Z%&tYJ`2&agdoNYTxu_%HO=0G9!o@*d1HcA}#%Spq@NS4G7m*m>mR_l{f14PtGhG1sJ?{zf{+ER#hm|dl(&C@i$f~(iq|bBliNI*Zk5j!Me^Te@*84{vLQ~`qe{7+*pSX+rl=eFSuxU$X{l17lOVE;=RXGRN`@w}GpbY@>CxxdKPP|Z<em;?hA}D(eiK2AQ1L!fSj4SH>O^nvujx|EwB16s4^f&EqBTz{r^@UPsIp#no=y=}D@LYf^&eywd&RE4~|Kd3^1}5{ZmHfdrM2A5n)F<_3E(*DNPfMJ-J|4NNULNl|K!S@<GH-gQbU#G3UO+LU@ur9w6Lr7UDjJ{o>_KI@>o~gZh&yNqT+5TcNO28sN|T4Xf|o8^jq$9Y#y{K4G%G@~LUfAJgz`|tk;eg<(yzj1JjYgXQ1M>utHhjYgO1x7(JT^%ibKa_A3$XTN&r;DiDci)Xg>O3zm(6tg5`PZ!<K3P7{7|a1qYg9a<5n-c!>+U!9(mWE$O38id5=Q|9YjE^GM?Jr@JIq)_VM03FSxKH0VH?DApm%J*mO9zG{N?Vk!)EPj;h4{c+b%Xx1Hm1OqR`<-j`w5G349ySp8HF$NbzrceMVR_PVSDYi~d2MQ;*B<jD@|CH%g`XuhavuSu)Ic-Av7fE*Pl->AN37s(m-q1`L4%W1GpsZ_Od2qc;J)MAhqf*A>ng9xyDVYl~ZOI`Yz2JrLGG~H51{^p}7XKy^nP-k*;CNb)yDz~rZTHlBxzL*x$q^L8CKH1<2n4W|QM1rIAY)~)Hm%8&hb+<)m3+pWCmbU@B;#Qz+AZ<zOgH$z^5z<fOJt7Ra_%H@PoDTFD~ikAX^r})pFpbRJkEqHo@{DB?*};5OD>LJtdy%?j}N-OJnQg5=nVgw<DOJ7Fg{2WR)-syOOqmq;=xv=$0stEY<22&`Y5MEXv)vi$_u6@G6El4fNC}Cf`pF<(&LD^GHijFBPe)w;mlqOgCEcC9{T$kDEyR76WF3GWk<Ji2vSCK%cIM3fck%OjfJ~f`8GB#nb`Xsr%{JnmW4l<>_rGhHM}CH2`&&THWUU2b_iT7-4H*;ecg8pA6V;^hDM0ou73js1ru%<DIw5M|8GE_JXr%%9ZX)b-ZQK0j1|2=X06S9Ll)Lv`3>74i*Q8s%NeP6hiym&A#vdj<?&&#tcITs9jFr3f!&*fm7Uu8{Dw)W@&*8xTGT}^1z(r1rbVuQylza-7E_^I?cG2xoNSgXL~5r!73xw?a7yqy))y!|QQ_MYpH2qbDj^%??g&Zi7#RM1Fw0bJJ69lb?PAXG<|9~4GZ@C$KRxUO;W083($B&ZE+h$>u-&B9?bsOQDAdtch8MhncJ*}rD3~T`GYEF$-6d9uRd%;|7U5jFeZn@^8gX1O<}o!^7uXmfZ{uK#4mhGHBuzXteLVtH8Ag_}G!sgYSR9o~Wf;-}9&ytDS1k2I%3?M4!~^+n=K78?Dm<I<tO7)+*MY_=4K$oPnvcdMk_HR|I~pfbWk1%GiBQk^7}BWk*vX^+Zk+pFQx=#jX&^!Cg%w3Ikq9&uv+_Y@L<bP@meBV$MOUV5yIiIdy7Rj*@PfCu>qi(_OZU;d5CofRm7@)u34o)YASX8lP+KmhdR)9Qis>Qs4&~dal9|1_Fvg6}KBR7lzwySceTdi9K165;`VXm|=wJffZBewYPLB%7(`*M!z;k^>!F|XfnLa~FAanbMh47Od{Y}{nKZGT@wgdQ%Pncg?1~0;J5*0ysxoVS3{R}BTuOpZ8n6ZBqo+>b{#0XY<2<y1I>XX~wRot0S*Of5&I)%#E)lrZv!YGK4(?+E^oChO|>Dd(w6)f(=M1zD0xMHglM8KtujJGvO7mBM-Y9u^gnb0ytnYvXw&;!KmXdnx7j8_EzOnv^KHcm;;Tv&){G=FQBAgd<d7@HX1;|diKCkkKm6_0M!_FkG-h}*WHI8OTrGF!MUi!uQUc92BbwS#c375@wGsYz%466c=VC#uI45D+<P6a6{CS~yUMN6Yr@sl7Q~*38}c!ne>lUN*w^+}#Lz+NlQwOW=}~w}wY>Y-8adQGEN^90GEWT%xB4TsGlP4|Aae=)xa$2044+O7=cUgsCsX<Nq|IW-{QA2p+=bP;u`{Bt+Kj(b$6O88mA><Nlrjjm9d-;}deCURfBTJZTp<YexbK!&!QiFwkv0uX5UM-~~@@TTs^+WzZhT;TrHW%ORouz-J*}Xw1=02vnU-8~}&+0Xud{+;!j%*k!YpZ7gj)q%my(!-RLfny^X!b%x{>L;PeD{6rN#*DJJ~D1({o&~S6c;6}Ma{wz*LpfiW(QjUJ6o2o~czu`kECKhi7&nu!DQ@5d+ZjTAf_gc_R@S?oj@!Ly$W)8G%owqX<eRFK?s4nk#A&tmhfyFbuHQv=aIQ&vUULL}RPuB6=Hvz4$mg5(SKN~jxZav?nx_vY~JLQeFj=XR!nb5G@)^G^MW3MDg!s%h?jSrV@le-uW;?tmXPV`SF+n50vm!xuZuPH*y%?=n$X<=;N&)RhkIFA(b3;L&Pm>F3wwq^+s$o#T{nz%MxbKHR+H96!IL4$ktaK3qS$M(G1M)=qafA1q2h?uBFpQQJnT5Y{r*3L0ykSQ+4!5(mSlvGRkM|XYiB8F8obcmY=9U4kC<1L5GMd~jY#$6XNIw9e%NSXjHF>Ac8iCoKyc;2k=P^tHBVMoae_<yh`FmvN_VhqYjKuZw+ImgfUANnabUp}Eu=r6c-xVh*djFkyxCrzb-nXq$WHV->>a;`dwlM#e?kQ(qjLu(r0Wwa^DdE`_lJrbsWU<HTEUK>V=r|oLIc7efs7NkfR8``=hKjup$Qdor2yvkDoD*?*&flD^VJ7YepN>y&4Vu&X1DMyb+goFsC(;9Km#gcAWyImYh6qQ@Oj1397p0Ose(q~f+fjeLUQhI5j@U1T1$g3X(h*UW%_Ld3iv(#D<DK@cK;i{#;orp;R+ZlKTEPN&lURaYKW@u;dnsEh&VJ10%m(gPd8el&{Ykj;a8BFlwXig1Os*NgVFOE4ORyRb%D+gdK#%Wn2*j)-n*E_Bin<gpVml89@!qOHDV<&SZO=7Qw=~{=no1t>CJqSP;!(Jn4CZ5Ox8nNt^DdRR%z(znhQq43rq*cjN$WwWRk_+1jq80;9xn{4!$@4y%rC8Y6&UpNrbV^@p@q8S9UxC-wEdZ%gsv~FtCdRUg;SaxKZ<~7@>S7di6GQ+(4~V+Ijpdk*d-4bu!U#|C)5vcwinSr)RsWdT&GDp}5-2xTo$R$SA*pIIQlQj>R<cb<3n|eDC#+x@!Kjp|7R;Nigb={QuzC=)JUH24^OS_=ki}gr+s(pJaGJEGxcRUM{RA9cC_~PfY;>*Kh|#l!h=pQPQ?Iv>H`lBv7A;)a?S<2?b($um7a)|ob454nnWidfd$AYU6eyaiD~@_6KvDJ@-7alAXAEj7WDU&-Lr?gd24Ut5-HA<{R3Mw6iY6sz_fCB%<xlvo2xCryZD^A`GgFGZdE{N)hcXWJh=NS;3po!~LSd4P=a5aOc)}erqlSn$x3}`ua9_w>t=Gz~W7;ob@_!72IX*VE5#$ECql1I^IwYEkvGs}*eH=ib-h;sn19V4X%f0u)0(3GtbYa2JEo>QSYuD(9GPWRw4sI1aWHx?Wz@n5=D<f6<Eq39jNTtsrC4)@H8YWGx|KLo0sjM32Y%4iha~*ulylzFW&ZQ%6{h2c0dOQ^35m^H#B!K_xfNO{$xL%8~*qjR)q*PuHOP@ljbpyX`KPDkA7~0ZRPeCg#PGJxN@MmT_t0@Wq#ROnU#|vv|xG&&HU;`YIK!y^XZ!9U2PzgR(4k4$zFO3}b;WSv<d(wb4hH;A}H%EH>r!|=9tDaRYHibXUW7>1oKvf5pAx&1j|FsYlHAT4ZOlYV+Ye>_rcB#Saw0>D#ydDi#{eor#D;peGpB%Kjz&v6^)Ont9)3&qt7j#%lHq831bu)>KIE28c4VeK(9JkXxfdu`*%g^YCt{@uqjZ>W7phGu6yhyM)cM)($B2${wFTB%k3X^e_^l{H|^Cls2%1UV$6OB+~kdY8TJq#=@f(<?e4!Cl*Q(v&)a=&f}FIgQp1smA=if2#0RBqv)23B;68U$89Gcmkk``FWvTsBU2`lh79rvdQodk;+v=E%%f$5Q$MVGt>09Y4e>uAbv$!4~GUBZD&!?(OP&&m#g-;6gq%>HjfC4zS-@AGl#Q%4Iy&t{CPpX?jHXRRO|I5jX=*juG&-NvR>-<}}PMT~Y(=VA>=<j_k7L>~%&oGLKL(VG1uu$&FJM2T4?(A&!gG)LN&#pbnF&$uAL_>+1miY8a%cSH%ZXUVpN^RN4Qkk_zRY*>a8p2Q*Xm6DkPIQ=CmSb!_}h74#8o!c`P9WB9mJt(_BsUHm^UgI_A#B%q1~BJiMX^!J@CWb0r!NZap!g}Ae1VG4UC91pw^k<y%7%55<y<dlOIt(*g_Dn~_twC8*Q2=tX>jv{=WdgFOw>u|LpeH4RT^f{b}xZw*nV#*0lwmavi_#!KNvRkS^&+tLI%k=y90JRrU-rbkyoGA(~cYCQuPWdO-aIe|1FashpM<ZuSpr|nErQWZ`5$+Xa=F#2iO>>a7=2H$omauHW^WU^1T2{=qDf$l)yizMma77}S6sDYZk9C(50rgDC47R1|tAK{mq^A$RizT-4T3HNO_NS$@SqV3GAf|m$h*$+p3k-PQYT)*hu8Oq{?*VCq#i+_EtX3{&mghdshxiel)7y^_Nk4i=G)O%d-YYBty*Ury!?H4<Am*$PDDIQ20>z<-V7hHkV|UTkKUw2X7LYur+8q|v)b~JamKKHS37O6!rlaSiG-r2j)e|{toB&idpl3#s4Xg6(P-iS@ZRD_|?w>=wpV6sQ!B>P25agSmaYAzVE8>H8jVV=ALJXBO5~TR}r~`RdXTzRJy~xyPqBoQ)`XO)Pb&Z9Ig|@LL66pJ2wYEkwdJ*j3RdB(#ItEz%5m!E%2AYIgriyiEo3)(W$X2<R%4^Z*>kF;~1d-{R=J#&qGR3hRW1qkUSK-S}0~2k3x_MBGPH|lX)?J#`?~9Pa&)j%}&L|LG@7k^=+E!-Y4;;Q@&1G5&@FkQ-15G>zxNmgc#3fSay3O%XBU5$7zo1CjISE1lgIeyc4#Sru_Ky(^UcA$SOlA$M|Bce_g2qL#KFE}2{g9DJ8_qJS1E)gbeYr^$3VZY>YW#Sj>%G8%g#X~%7@N4S!1afYM4c$S!G;i+qw!i<N{JJ|r}&<tE;Is#(hA~^qOyj4AwoLhjt1xz)^d=eYrion;D)S6MMYGo7iFZ|#>AC`Hn&G18NK)Ka&Uq{Us}e4i$B)~f(+~=pP(oZ5=lDtQIZ$@EzTO-2eLrDwvz4Wz+PW%2AP6Tqbz<UFXF8nH!I+cf_OjsZ%qYY3c}1)wsl9)b1-BnAE4>7Ddb=5<eM|^wP?o;%M>YERt={=;WM{k>_u;h6Vqx+l$lfRwCQ{a3I}Lqmfjq`MJv+n3l=Uwj{-z85(x5CCc^G1;JW$?DH0%@(6x~wLCsn19j<JxvqG8qpC`1}ZeIO`^W|Y_6#JkNM)>n#esj@&od%!0OQl*WYE&hExcY8Anz3y9H3aO~g#1z{z|#L0J_+U4oc~>!UPRJe`}{O@T_J1FWMSA5J=#)88<+~U^#MbW4OGB7z7alQeI+(f*VOKaeOI1Z8rD*20|Uj}R~<<vF%*Rw2!b1M7i^f%&^y8b(J5MfPZCVvjA1nbymj}8IXoY!>{3;SfYmTe0~R=$^Yf7IQa<@a=Gv9y{3Fz0$cu|CfKMk!NG)fFns*kelmw&cm_Y)?a;SjE0YwYK7bcs0;1U&HMhV7Qkb({-`-``2I^w1EV-OgTxU_uy)`_#v8LmO!e_#s~8_{#{MoZ11uTMl^hLEM9ipOD32!NUqKVi1e1Z#NC1GG$5o%SO55HZ!*fk*!%r3}1x#xDzC@F*w41uq8+0PuSgHgXV_Z<NaR7%%`Y<mWE%yJuu33$l4`GPQJM<EJZCi5Fr~w<(^($>3k)@3I<xL#sxeeX>`=Z8m=ABuCu9@kVDxDw)BkYg}I^V8LMxk$0EpPKUI%UgY4F(Q(&|fG|G;$JzGbMN#Y$R95L<EOl8CFRIJjbzd1LvuE?L@t}ndvqWTSLdqgK%`k!%qIrG8J!s=qG(7*)j^PA{60`C6S8G769bFS0bmq^!*20)qy@|W-pBn|VJSO#e*}&_&ZU9_IqT`*xnJZ6#e(OXjeMqSu^x?szc8ab*ZoOGcg}jPEAn<!Eo3+O~2+z7Cd*sn<uzX!@-KZ<!84Xsere$zQWK;%YmOg9Tw-LT;>;?zhTQ+Qkw*ydgz%1G~)i^YJS>|yy3-10a?}=y#Ko)Gos<L4(A;<N7(A%aeK@gi4BzyXG!vZ3xFbL015B`iy;|+Op55USJjb-H<!wK?B=o@oKjSN;Y88wBhAH2(UVb;j2a00nXV8!wk5-i0K{1Em)QHN7LgUb!@V~L>0W?5568DtwMp7I@;<@fgFk;i<}${zMHp!l>mtfoKZboz6gqcS?Ci1e%9vlp$&o+?;&z{nG7RNFqE*$k>R6ULfiHT@xdwaSRdh()7}x{#PlH+8rV_djN$u9NX^&bc+;t}>Ck6^Xk^#<0SI4`25}R?!#m0UzUaPI!RY933_g5TTd2M~aWq)x4yhiZ#~SR*_fonAm4MCQf>5ppbdJJ-RIktBIah`75L57&~8SGSYG30l7?_nBJorEE|hZec{Ln9~qjoPrtbp#0h-hm6RL~#ab#YBrTy2$;_1siD2dgm`<}DBIpj#iy8FiAkaqdmral)GS6@UNJ)vHIMeV`f&=n}yu>wr<^2#czsCd|4=3g}zWy`j*s)!vV!EOJZk_3C{DmAl1{>t-+v@+D;YBoEAr^Tgr+5MGxGFlWFG|{pF5vc5j97dXKyCZ4*K;94s3Xm$;o+NY$qhtsn>9(Y4{=lc6nCx};x@BZs}4G#Wsq()K@0Gd6Yvv!+`nxlF2}frFz44AV6`kKOg|~gI;$}KMR57A4Xl^R#(UaxR2{<%EP%=YAay6r31lG59To1b-0sc)+KE<DGs6cugcT+J{mG4w^7$IHiHhBT!3*=#m{9+ll0;F#GwOCzi?dTjf|v2C0m5uSKPoEF0wPSCd1nS+&O5YB`I`cb)F4Chj^2%ULA*40IvWENWV-g_+`;~}|1b)S<D7wV&N#{1T|*-pp}M0Eh428zr*&Abw@dhoai6D_@!{M!ws+fX!H3JRFJ&_75=zu9B9Cv2wV;vJb&DRai!yRHft)xp#B-?&9lLVX=VMw^sPLSOw8mViONc{b&y?Ib1dem)U<=m>VJgc)i3{x-(vo$t(^!BKdi-b2&bnYlt^VO!*uXq}b34E8%<O3bHOf>%nw4?)Y4lqS)^<wv+H}W&e$ZvrQmP&H<<OWeW)*eGOVVYLgWJU`?Ql;q$<1;gbID8LWGMz$f2R6dF&+Ly6C5?@SntOX!@|I&3?b$MgbpAzP&iXY6s~5Xorf!td-419_XMv>WK+Z&em^4iwJR)?(J2ot%$6&0Ml{4F=2C}ZP_pZ6<&()$@S(S~N&ZbB*O#2{t{x382!SaYNa^$F=H{u#UHq82Hb{<B7`4Iu1;`d<e+*N*k0(I_CvqJ8iuutJ!=r|Ib;(?T1}I^5by@_+`dS}gAA8%2-3-4Mam*P;@HMfEjPIV|<NF!vMDnAlaz0^T1x~`f?07Jn$gDA9+w(<7fKX>`zH(KArz3%n%)k?eatf#kJ=|PwWB5vXGbJFjqis39Ov9Z6sZSEG>Inh<eEn!@c5o<ft7hY<O{e*6231evV(B-{Gt1$m-w*|qLh<*n&Z&s7V>3i}?T~~RIaOeYU;1ncV7OW)NJ%n6eQ|w0n^Avp|5G6stJ*Z1C{9SD+8!PQ8Um|JEsc$qpwrl**;I7FWD#!KyxtxS8&l|*`$(HEpDB_$OjkXela)B>%15ncbPa%}nGV_Z0?>Oaygl4_HS{Z*hJ~vymRh*8Q_<I^vl>hCC|*y2SMlJUL#+NS>>!BZoTlUM0)zx9U1gcm8_xU}fX<4})DS>R%aA+->EFd%dTZtY**CfE^jvBec)2UiZO>bVlw4++**Dz?FvY&dmPwW6_#AMhbsNYb^Aa?0{_-hKwvn|imS`3=@hp5hwvY?(EJki2qKXQ^x)>V!wdxcqjAJ2WXUJbB?b|Gi;qn7n8j3jq=s-$<u<*rlF6XL$jI{lDZL`#aJ_8)shfz)m{A}Z#zIcmZT-ZGhJ4MdzRi1L462;R0VDTUM^JFYzf~ye&116x(zhQfjbc>t=I6E#2d{q$b%-kG@&`0i!_qpmvY{ll$=@)0I`3HRPX<Z>U6|P~EN-+e9_r~+8g9Y&pfc*Pr^lm;OzpAz)lCDVHVBFFIHN}L%p*Cj&qbc@P-ft>Kj$er^1f>ylIqd^{Yz_gESEAR2601GhpB-P(&Z+r2-(qAT$7l?KnFAtj-min+54Aa7C{f2SNkv$&)Cf%<B20|d^bp-l{mxm*Nkp`!a#4@hIj?0`utr}{VguLFS)z9uUHl_U<*AduxABTC<uuyceV!>qnW_-f`-~o%yCOqzfzuc4<5RPBiV99Kgw;mn)XZFo?NELYyO^=$zxYb?KMKj%yviMuX6>AsYefM$)aI|_n%mGL_xD=yfAG15>v3dqz8Z3ti)dH>D1;ufgNZn%v%4>z`6p0)0Tk%EQRhhCRCWu)>bHeY3cNvpJ4n7^<gl^S(*$*~<QELch}2xyenE#>5m*JFJ(1}Tz2ipOgeYM3xf3x|=shACz7vOfbMic7K&eBhr$K2X5E#Ef&U}M_N~hpUk<UP+uNub4*=)t5JG%00dbzGk)9)GHqE0sE4ukjaWIkQx-y32Ds~L1TaO9hhI%Nf8f*D?ADk~hgLFMePKyqVXG?FV7%3nyzM8IbinGR>gU2z62YaQVt7)b%!uiA+xI#n_#)jAn<077EIuK@2&wE`Avd$H>@-`zwjU>drm)svd_eOli5$~ZA#$1VyU!@<)oU2MTvl|rK*0CtuAg9=8Xs&%C(=r@FrA;Fd-q43z!guiarPE;U*50G42C9!g<YzK_VRoH_oJSZ54%wjE!*ii%m0ggns0ypMS7K|uh<XZM!pwTf=YmvjpazTFrcU=it(HO`w;KvAcaQt|2Ei+9X4h4L&2rTfarP7QMR(1^gBW^{7;AX~47?&75djD{8A%Rs{u(?i4_2*DxQ-)BZ!G0?;Yr^A7dPOF(UDh5AEY3)?1(I!7T5UfB9EjiLCG{2qnf)8b(*>HFBPanZUP{a=sYcIIz$84>^?Y!t&ac~CZF#i*X`zfsX&T$7OnqrIaZWhM@@2ykwk73S1Su1--?sA%jmqX}75+i!1%v&UG{&B%kjj@C*j;g;l@kB%7pU|NF}plMkB|EE*B_-itF1D&M+Rn)6W4_Y2SnDITSq0fgXwF6<|J`k1KwWXVK9%kBai*GW<mfVbf4QqlVf7)!_mLoa>m#}aiGlOc&cZGIbMV6+4o&IC=o$H|IWOUJ>5N6;yukdasrHPdqmk)`q<AgrBSW}qIPv<RVXcJXdTfblOpXh!?g<c%n<Fw!Qi1YKcjY`b{O>8LG`@%{kxi5)rK6m$zoYBuw>OT5OJrCiG14udj&n6*jp9&^NwkdH8dwg&e@8|E5^CPP=cuw>xo&l!&h_zeFz&XSjbHp04)YLLj{)o87cZFl?G-CN0IoUXhT4`4TBgACxPTMloGXn5ruIB3;H)#ix^ho5UJ1en;;-3$0NdHa)uNP8n7HYKPGKZJc-A63#nD2x)ALL*k<EB#VXp_p_~WjrFUokW;&PAmdn1y_;+MZ<T|HV3`<3kmCHmqmAOQICpHzqsi+tNSDTY(iq>>>WtT#W=TvAHD+N5z0kKmSNE~<W7YGaEF28NqP~3_=Ojl|nt0XHHKi)y68P`8(6of<KCKFP7rR*n?$;UKhJSYH3P3S-txN0#j#T)IBEy9NDSiwy6Ez1oY{}v!@Wt%jb1aq&5Fn&suf%?9}g@(wp9u*Q`NrIk2qlN)dEq(WlD<`EQn&={Jjgq67-Wvct8Xd{E*Au^kN+FDO8w)r9B#&tJJ`uMiIfT+*kjk$NwdF+10*IW|IgTFkbV7|$)%KAl7%)?A*33(5ig&O`_?5P5ozm+B#H^7g;VRabz}Va?O9|=0Cj&*l&S4<wbleJv)hJjmBlsy!&;nfM3`8_^SOeeeZwkWJlUz!yGJAN*^SSy}khu;I-g^PYA7P1b0t_g4?!<1ENoFVbO9?`G&5;&Nj@3EWk3F7b0s)f9zxsK)N=2t|!TX%Yus^$1Sz73FrBAx8fP97(WV#=BKOg@Oa0r)l;GUo05JSVntos<7{O!&=N)QYHZZtH_Sz(CK5#ebN5|!Ssgm|=Sl+SRf<&$ez&5|@0O+hi~>Ce%vWGD2zLcqe6UFWI_&>hS@kX)ELe47ai&wD!wKAOZ;3g99hnuV#AVHK%kr(X!K4Juc`ETgyxOV@_YkO7v;*m?>UL|oFR4M-JeXt7TNK=qe!^<hWOcyK$LC{=<%`?OQJq!sC?1}e2|B3H|10rx+aE?y<W*AXQ*iJxE_)USVTx#57F8_kTEf5zrC=~N#Dz%;BjyvKj9Uawy*cF=Kg7UUM|eFt_X31BZ|G$p;@@M=0t6MK8ZF4<sCE@XS4-95<PHEpQmPu@vGFZ^iM<hA>hN%9~Hn$PMlKLaJ5^e#pz=Q+}ANSPSezPOaUnD1R0-?8#sD+pHoxb5j^lB$7PG2l;5pA^jfQ9+U%ce>NAt76wcV2V)RQp@`Wa1M_-B3ud2`>x6#`^orZ(sRx%I9Tyk>3L;6<tE)B+>ugO(c|L_Eeu3>^~Bx}cWxh?V6djrT8Ez@%RtNFy0_S)B5Ccp=I1qGMb~sPOGG=g6h8gCs+~Xb;IhuUW=(^35wpfYVA%0oC9LCYfjRYCsXv_CJH-Kywg*tEpq4iZ4~5n}xV$%xnCwOT#p{$Sm>?1IP8novR3$i;lk(9S)=d4!GGdsku~l408~7Xb+~yk&6J`O@N@%GB&GLsJB#FNZrXH|BQD;^M*xM)%70r=D-8g{}3?NhuiYzd&O$OChxFYwHu-!BN48dkEV{Rsm+)m!qhLQDP8F)GtBv?z}$^03KqZ)bi#(TQjOYyhG%5}qBRMi@>d-(xhN5~N>n%cFa+0K!eQ-OtZ`2maunCC!c(PU)QBBJO2y=~JrKgdgj4|!b=ae^WNRe&Dae%w@oecqpS4D7^r75i|`{Ghf4eqIzpUTR#9KlfC@1%j-7tiaFM2q0VKr{pOjR|7!o04;d96D*K)Nkht}$N;OOX|cLNeOGC1PetwKviK#2NuZVtyu9PlpA`BioIvHh6sofEk?Bs#&_ps-dnH7yw}7}uFVc_-z-8ql5%(Q&vxepc5UMXjR$z1n-hvM<oAjV5&PP0u@t0=Rsz1&m#KkEH?w%zIc7_M-mb7CtC!}iqSCFOKfF32iS~;*W_%ZuJN*0yxkLy;rVteDoOz-%au@b!c+B!3#0A>b9lL1QFAaJd8&g6>`cQJem)zirDd_E%7<X<a6a+0F&d5qC%fA-1$ZHw-4qN2BYg7Y+eSfmrNOBRJ0V{-!|8SM~|gPiA8p~YxhLCYTeCOLA_0b@^WWET@AtXe(N+9~gCcJlqifGyBb2bs<Sfe5t<v(?hi_*~++e?K4&zZKZ~^r@QkB&FF$DqRG!k7rJ}>Kc~Yl0Qf*UT`2`i0-Lx&~O;RNY7Q|#1(`S|DWj-am&@F{xOVSD~Eo^f9SyhiCK(*IuL|{fL3Ck;AN--y)w)pi68S)5FtCg7xV_H2tGy#LQW)Mb1$`J=zfP@dy(xtVwsVWP?taF9+7Y$``gAa0+<O-uG^`Fn9^$d&!(ZZkSCwj82lpwz_{3L@9ljYEtDW5FJO*Dk>)@xdN9d(DsVOe5|#qOM+j5Z&qHw1iQ<4w{&rqFNhl%vOe1jffiH{a5{D+9TGlE3B$gF0{;ydIy*{&RN-%Bp!FQT+u>Wo&qY4pu!TrI?u}(hT!%<3kNU{IX6*HVAdhw13B1Aa|?*SEE*iAgXG_t+@H&Dk!f)%Wrlp~`^#G^>C_X@Kk;&YpwQyfwFH$ac_{1wOf1|^TN-(13KB9-}ar&W0m%U=KxD+H6{X-H`Y0;eY1NbvDL!A@A)X{4JJCK%2U;!^T+HftImHdY}Myf>o)apCNji#T0jkVltTQ4~ZN0}v|TyKO+Os@c-t=9rFVYM>TqiKR;Dqr}OoglL8ZfJI5)*j|-+0xuoGS+xdSo#mAhe#rzqEY3x6pRR3K_k%LMCx~MSNdC7+HAiV`LINZ+G-ED?)W^&ooz<cq!6IK?%V$Fa%U?7DpnqZ?kEI#k2>e^zhvZJ|y?agQhBZ4-;3H8LaZx)k={^UgssRsGpUg7N1Kn{#Oyq)<eGx6FaQUoJYR4>4aKvSNA7srkAX<pkCJW!K>3bVj=S=cG{x4(zZlUo`VwQV}L%T`Ql+EP2+uVL{-Q;pB$p6pn_o*{+KsM=S!Vi9FIP(pk|3>l^T@(RZZ0Y=txuyd3R2oN6Hl;6R?KD<<oA;gMy*r&u6g<2tHnQhY22*f>faeFA^mWfM`-n20J8+-`js)`7nTjG%mM5Q?M&Ljj?T|m07y>N3w_PRy<wO-l%=KZaQrc*KLD<i^bS7w?jK?NDJHw-gy@MoXy2s4mDI|eLv?FLeQ6$o9IC%yM!BQrwuArjqDPys5*(EPgF&!1%B>UDvZ<7Awm`N!Tq-bdV`em?0k#cVA`2UH>n(!6{BovAJvMdY~x~58V?FyCa%OR38f^@cEazQ}|7znLJZng~Y+}+-#l=YxBH_|<6MiQE-UB=zjyBvmTq~3Zfqi0Z!j5lsBbUt{hod?!1kx+^Q)M+Xc!Ur6ycap;=z$VJ~)qh)tAS<X~T_`q&@N6_4N838LjInLBxPccT&IFBN>6ELJ-fE5fJSeSzXq@-dpF(isnzqsn%zFe=2Ff?cEw|UTi0<-Ci&rF=SMGa05`v6p(EbS`t}dp*gj%QlQyyIA@%zX5%0qY;z+b+^W5m`-<B>0N|Lg?~!M=?S8Vqt_J}|l&z5paz%lhg+`F-M_*@wiX->Pr}R}HnVG)Da~-M74mX(5UEfuZ324N3`;V#uIaw-s!X(l1qMl9lNg)3E(Uru~8|WkcN!OvRiRf3S3WE216c=x`9R-x40=hlInLo<)p;3qTlmwFoDDaSn9F%@@&>lG)vi+6RGk1a&(JLQ5355KA4yPhldKJpQ|YHteFPF_=-^8E}1r?<z*&K150&<oR+P&4N7own~jys{*oR?2{LL#Bb%m<8VwU1Yk}k(Pdv-+#Qy8$}E}hS|h!XGG^d4mQYKEU1yJ?s{=*gnb1{g=V#;k%3fOZ>Kihnk?Tfq%WPTH<Pikg?0_pp&`gLr2N0%~IVeW!K7fM=;06^V5ky%28(Qo7Izoyyx?nNB#_FFs(sh#Oo7yp)0ZU3Llawjan?kz#Zhtj{+;hPN1gZkR0+9ld_~b_@)PO&P^c{eoHjxjK3OJX%zas>G|DXkWJ_;NJ2Y|o=zFUKox`3PtsK6mm?;``a0T^h16?EVOfPm13^4=9_;4{DjFpi)kB0d5&5kLV|F~v!sTtYvXNjV^ahY95nz~_oF6DakM6k$ssx&a4N9I}JS{DA;a7bMgMxT>bAGQ*1Z@v0v(04y0c_#rl=P$Y5k6J#X92xT(q!-Vs}1c{a}d3cb($&+XwOHZSeok|Q57m?Zq^cbO>k-CS@wbM-ccV!R(g6JXj_>T7M&}--<?2gX8_nw3o5r)O1RJvw=KYf0?tFXA3RQhxAojTPROy0rxAH6%m*VD!5WPP(Cl<?8&Q~q@KvC5{9K6KN?N#lE6U&cp!RtV#J@X6Wzr0nU`y^HhR^`$S5e#7<{pZawDqBoolUAAi&opbT!1^1tm{_~bo&VL*yo$;ePIi;JO3;m0npeehhbNWBuPYR#5!}*lHbN7?NI9*f9)#b&GGs?M%XuO$-r>P8(nScgXL$Tos{HIrGkvhk$$IKpWaFH$QwGUgk*p}EcuN|3YqITcrB6|Icq9QyV&stV(n6e3T4ix3C&Q6Ot80y3v!4{S=7cfj85Qk)8C@@w8m#VbtoZb<3Ze$Ez7(IfGg~1pBhX+(W>+zHpa@Al&)gca8<xB)d!uuGX%HyF*l!L<9nt3dXF&{>Gs%l~f6s)1PZL6%g*iZ#XU)yF~yjydL>Qs&i#+QwpD_NH&b8&+qfP-qup&i8Fh>Hx-PT+ufT9C$^4jC6U8OW;8Wd0pPeR#uQGO+RHo<qmf*({icREEQb)hz>~LWPM5s@4$(kE{ul&}MC!<PMCB)ZL5=-W=AlLEo~7O0jL*wv{T^bM<ndJQed`8>C8x$A|X-A4;Cp)z79kHW(sp63QqZ8M7h7vFI@xId;~QfNB1DjBEMkS$wnMl6>vb{d~&)VmpQJ-OT*4?D#ScigkU+lGjShdixb(ZGF@ZMuwTEB!Yn^0f8M%5P=&&XcJ=PSos;&4m<yIX8?gC!UBmBGgnnram7)y$t5g-U#Vk#nCsTjQg}LQH;39!2rN)gJF2NfxlWb2Vw<C9*;*oPxvK2@RW%bh;XAnQOM*b`Tsvfnu+Vuz?1cW9<fp??eQQZ3&IkfSo&DPxpRPanA~M#3J%Or%PBGpqv#5)H%H7qvxqoD^+qcyRn;~n(3}?T5K{vm47iyC-^WjCJMi*%$IV93@g*jwd_XutGJOVsvwb3DDua|F$_@IO(v7q9KiW4+0ER^8hD${vTP*6-9jfv@42fpW~dlJIVxqoELTU8!NKqaEVpHTWDPnkT8PimBiWa1ts)F=KPY==-rq9z@TK+XHnc2}V+`f(~UyhxNhZ9=uDyyqv0?Q8J|BT?;xG{GAp2v68&9kQ0hLtW--wK9-4GFVn!j>=IZ9!N-(ELb>di7hNFYvCc@iK?~K!C_%p3Jb+W#lpgpphn0#CJs$#EuJ!nFsLw)u)C9W!6lCAX@ezlkv|g!U?q{0>BC!P88e4@;*zMtL8D@-%T}s(_?w=EitTX0C63A+6nij)DE#5iZiqOv6N*=1G<wMsDp1(k(H)yrEm$TJEM`@z)~r&yn^7FqvLHg31r!zv26b3!{a`E%26Is>r&F0!Xbix@A`-GluodSrLtQV?d1rWc(PY?wXgE|$l_UF5`_N&JdRc2xE*!O5s4N$ttb;<Kfdi{TL_Mg@W7{eL^tMs3)CLY9SVEx?k>Jl|&%%J1xuaIbY^HTkRSA+>8$gxXG`NOIiK9*em1#t|%TX+5UHcP4{o#6I!ckmPg$b^ZVS+Tl*)lX4RkbZIzls)(8nfOU?Z_gsNSH&gjjRCJW|OHkgTdpNq7LgU><uY|aWD;zrY=K_g4cAp_$Ft9Up1sZT@tT1MjMO%d|uwPUF_L4L=h@MjqB^*gVIe(E>;qR8?ZfY<(TdX4t2K9PH?Bw5vnyqr-F7#SLk7391cA&4Gkyca>nSu;oYb-N~@LD7Pa!&_SwQh%6Z`;Vq)Sm3X{YG>4C?eZ2alYtz#SCH7)2^rd4K+Oq-mP*!Sp12Vp4Rv0ZcSv7mHx6sJjdc9JFh-iLE~`1~LC*f^6xh7@`{nasQPmOVe#jWeK(iy&E#?<MYj)|zpR#wDEnp8DhY`;@28hg3E@SeqN;ZC|&Pd+FwTlDyf_-ayFG`GSpRJJmayLe7Oc@A3F!|1s~{fA!(<I;9txb#@C2@byDaiIW~>*3ea0EQiD4P@44`PKJ+Sqfp2_uIkY3k=R(PW^5>#Wt*vPFxFaZJ+k#Ut{^HpzsxL5)`C0~e{(od(;kfGHB8Y|O+{lcbHWizp!2>^a-op#K16<cp?{V?4uwLYNJT|OuQuIRlxUp1^`O^@vO)3Q>Lv-65saXgMk5b}?m74)t!NUKfOrsL2Mi=8cp!lmQHsw=SAx$;_}oM2Gd7ivQ<9PPzZfT!kIt9hO{eteEv4*#HzOYWPp2|Y>3TZtk25-*&gXmoFM53EFV6S$xpeRwK9$fXb%#?vbrHIoR6<FmKNz8-4P%t;uU}3Id$xQc425B>cB}=_hN-OLZfTVgi9VZYo{C|?QZFV~FEV(-Ac7?*4-nHNCk#qy24Pe?Dh)=O3!G&lS34K+v#(wli~?C1SIJlq3u~J7M`j<5S~YgVBt}T9m(K*9thY9`qn;#CcvM7!L3D(o5COs`&_uEZYk4VFeslq=hw@xQqJiaFY7(EjL-cJYRze;VHeCBN+dLjC^K8`PgUKkZb*Xj2u&hp};?xGx1gPV|swZT5i1UVKc^j@y#V{sOb+ZYku%b+p$h0iOcrt3na!9_lFh<V3(z?qqteFmo%T%ogCBlROPZ!K98EYxlU{$6reeZMlFhWMkl-4hg1!ldDh|(W|IT)jBJXXSml&;+#jX^A!Hts`<-OC3zHUDz@o3(9E|9jn=(aDWnA!S%LWRMYt&gAxh&Szu(_@B@1VkYMvQNE=yb}jSBb=DvMWlftO^KcTA9-_;t8;sF0ny?}Ms9anfaeKzfU}P}rD8q{}MKbzbFqtce+5T=X%Cq@%@{Bs3O3Wj!7fO#7q&;AaYF+eghYRN5esmrh)H!$VDgDiV>6WUXy|jy5l#}DWJWo9XGmLo`y42!A&X55BmJB5h9<ig4e;4V+U+cv>q&6U}YR&;;UT`<MW%)(%oRdrMeeplo;0|Wj{LeTb`<P~isA+v;C)r)&;Kq=(*71A~4LhhJPKlK9el=&-+E0fst6kW`ntxAWwQ6V|wGS_r*>#aV7%qO3ceeXr@P%w)-J-A^w)3u2LHJ<ci5FuVV|J)qIK0dbKeI$ziKyj??Be;X{i|v?{&cfx##2Xg#gl<uTBv3f&njk6jc>{{(B%Q*A)@j|c}N*mgOO<0VxsB*HBcjwCTfGI)KTIKjB|KR_iD&41Ecde@{C=|ou>Nv<jtmf%CUpYj|!=nsOvSeN9+cNhd*SOoiB}dQw;^J!Kf6uYNY`H00IDmKmZ&Z5lIB%XfzlKlQiFp4<zD8lgW*Q38RIWI0&jJ8UYzbC_%&l7$|_jPyzr*zNi2Sq^%sA1=2!?(YBGHhEP0UV9oMU|7f(YzGAHjp@H+D@n(uZ9_Fm|eooRog1q7iya$`f@ZD^Br%54PvfDj+4eR&tw{CiAwpw@HD5mM<kgBeNpkEdYO_{G~tM=6{g_xYC35G~{O#%5qD;yt34;m(vS;$FYydh+EG34>I9_PCHzVVGB^a<gh^2DFob_#!<T(E*1ef)zAB|R-r!n1&WWa1|p)|X68y*>z>dVs($paaylKpiWDEmFou!kvH&@GpH`!6{SGXjA%*v&RrryF#Gy<O<p9GH+q4V+#icHHae>dF}VCatXDER`cACmRij1SSx+|+H`Z$ygV+LWeDF0V8CTvnuvNCxHe{-;ez_XwE#RDW0C8Qm$sn~6lrm;D(pvLp;*CYfd7C>2#s=76mZXaRFUIWN7<EM^-aGQczy@fYgRyiX&nt<WOR)`LBb{vB{>z9MPxmtn=9LKB%L+U{wMMTB>~XaXrfgRw9RboV#)0VB7BdKRY8wk&;6FzP_K=0j1m!=z{_IJ7_f(WsT8HzqHtO)KMfde-P+R7Z%Ta+$kMeM+uhjN*!>Buw81zE!xlS~l#XHqHXu<+SAdk5p_JDHeMY<A1#b;Xd#klDXut(j1Yf7iti|k`6|*g`vak8D*BXJ}fafF#AW}E?w6{<*C&EF^5g#xb0x}<B!J}xCr922U(w#|at^>I^9<b4$OTItC(&qJJfPO#S35y55xmc<!%=qk<vQT2fdj$WN;09^{859AUOMkOs3xN3svs|?yLl9ll2hr4&j5R6S<{!st^Xv#5kggXoW)S`>5cFS#0rac9zaAQT0^c7Ezq*@v9S`HvKUh%G+#;Iw;asRs^hEQA8IJ65cuD`4vsP7W0G8i&^6Si;9`enfn){G6K4*TMcCwN<FpLb}VbIx-KbSYpftAL}OJ7}k?zNVGJ%|NK%yQSQf0IX1Hg3U%I53%L>dAebH4f_30|cQv>S-b0zV-Nn_b?^!S%#Io7&OJsO|JxtS_e7d7)<jOI&<4RMigIqDFG`gP&<W$e!=I%9kLl3V~_(jX?@EKt8V}RXN$-=Ur#n3|4?}0=5iY8OZz2JAYWdh3o5X$qyPa;u|qpB67?|FN*glX1X$dgg+0_Um!^G#GT?N4ve@0mNld>6&&^1INdlUn5JKG?x2v6;)F%awJ#BMq8W0+p5(ijXY6nRXMw?k5mpZ_C!rWe4u)K+M{&pB_+Z35TIzx!0!<^E;5k31+^F`?}t8>SHn!$pC$qwut_Wj#AtcwmSjVaCy^olvmbq~ALp^;wtkk$bN!9o<U8Og2wonq6`!ygq>NF!}4|3}MCV89yEiQnsOwxnHLfAT|XmNn5p>JOwCdMYq(YR#OjuR8S(vNBjV$}0<}C4i>n`%%<_hRc3cDhM@Hik$iR2aIJs;xiTeeo{^mC9HRq(^rWvRSMuSR{yM$Pg+o@*tU3N?+Kch1xaZ7cozH}#LhR=5p$#bvB&C?PPa(^n^4L&HE^|vFb`BBdCc!93<~3TKc^~HLWqzVapG=$?}&H&+&`Xp4a@+e*5Le06hI@v$>e;Y(>)?Pb9AoPG4Oybt2Seo@5q4W#pt2NJS{Edmm5Nbbe)7ZxbfD;)HI=JApvV?HfsqivKorv0c9ZLh_?13*2$nM>2bHQmHYDAZZ8DJd3!0(t;JfSNJefHOc|&OEhWL=0FaobIC5(t<xC6*Y!vce6fl{Z<os?l$GZU`?h(n?68@|D>R~)y!U4)f;XN{J&{wC#^uCUBCOm-4`VRfp^_19|-hZ0enfz~9b!Whw&X4kNa|1EJAt8iQ_STpdk0S%8n--EQ|A>Co#rwHpw%8#OV{u`gy*OekYqxhHR*tg}P-TK5c#&#sU}00Bj4XeTOv|CEcF{^1J{V6-ER-05n6~|8?Aaw1jVZF>)Ol{k&2idM9HTHYQgs@{hE#%_#6Nu|KiNDZ<F`>0>{tO1!>~q!{|lD2=iyZmXKR5B<5ddkX$gEP?AS=+0V$;V#P*-F4H@oP6)n^)maOGqjuS)#1(T_eqNO^Wl*{&2G*@Y?x6T2+Do<`Za;x+?WE6{gPI2uy0put#98@k0k+@Q?hFUKKzImhwhQLVIhZ#3YGW2kwtj#ip!Q9FiF|K8PSlAOG%a@!m2tQt5Xz&~cm8=Q|`dvN$?W?!P0#Sty#DO%3CKn|bp-!gEjfE1vbM``B*}XCyYau}xQbZ7TY{g$Rq4tOafKk4mj4s3>G#or|EwPRF!SA42zF@d?3jl)v_wpuXg_0C>Xdq$ngEotfPGZHHuaZ|?IH*d<8kp*&%Vn5(qglg^;vppcPfy*IE7KO}<?0xe2pH>laq<*w1+tN7h4`*9x$3}mDU3d8p23vCwrh1eT`kkELv1^YD?0`l{1GSwiadrI9LOjc6-a{3^Fb?<iAy;Oa(OYaB(nZW-Rr+x;^-hsw5ZHS;vBejAV>A-f@S_aYSU`ezZX~&i)3h&K-;m~;)p4SK=-lCLrK5QjmU0I>N6LN+>9DiE?xAW54$e&^lx>Y>ezf9$|-YWT^+KP%{ZsTN?!N-P)GjWC5f+NIqhP|ZNgBg(xBq<HO(!=>ROIk<0tUsF6>x_x#)VJrkoetCScnzvcoM1JV>!3IKwP~S^OHUdkRh(lEE9$P4kQU4Apoc0)Ip{v$%Npeq7eRTR9q(D8aW9oYWERFP@UCHp=*0(5d}pwT!>FM?VZh*5Zx(38Ouxnc)C2JiZgfz7C?W#*ttiOdgTfyiL#<uSX8`razmfFe16a9oGE+7Pi+Par=m<w`$Pn48^b|a0aU9rBM$8U~p=4WeOsb?}P<S&-E4VG<_T}Jkfvj9h!eO+@2EuCBfjQ=zy1?3B`T9j{92x_qSGvVH{WQMsiJJ0AF!S?%45VMo8B4=wK81|9WVXs94DII+KGuA|Ji#W6||5{jJTL*-QMD?q6<aOc{i!Wcq!RD}DU#RtF|~y;C%OggM8sK$|rU01?SfPm@iSdgxI%j<=v3!C-y#|KkmBHM*5>cKOmEPi_v5`4l9oIdJ|Q>sM}Z=b;R!5uJ+B&pF%j2O;4wwJZTqnHY)$$UHEJ9#7k*cTwQ4|3#f$GOWZ99{G?vS3#04f_zkfKtzj{t(RslLYk@^t;?cFDhwom0BIAN-ODK%(~1tXt5J=S%)iCF6c6z|Xpm!*!_m8|U~YJm3r14)ZrPWoEKp8Nl{_ol9lhK6+uO7B8^8YU+L*N=X>(+UP7mBIfHdI1#NT9oLKGnAV_dfYouIq#hTerrWaJ7{#VVOE@AL5mKA&}wXoKJSw_)snSi6UL?!<ipSTsK<#qw_KiEj}bgarbeS)@ml$8K3b^x9wT;wrz!7%+ax4L1Hl0myf%d7Fuu^%VCG(IUGkt79R6H<{dw3m(8S`@Hq`8Oqfq9W=$1gHwZoQKEqdbc_g(y=&<ZpIVQm<4q&m96uyY{@8_LGZ4nl(1Dy5L&gy;UA-e3zS|MtGbfvJG%$mjCTL?=f-q4rt(m7I+=!lPFtV<#;7}5WwYA~Ta3i;AGJ*aNtQI3SrnN@8QjhYpi4F$C4BfDo15N%ek+LJgC5FY;{L?y3E9~+!f{)!a4g%a|#Yc6|WhW<PRpGO1O1lo~5JM2CAl)$g-i18@7u|+CPr;&^^Hz@oPKDsjV14v*)xbs<jf9xO#dsX_;Jl4OOfGn0er}m^T9@&CtVRmOj+0kfg~jqtbs+1#6q=kYNUEzD9|yX{ZFC&SZY&iev#C6VR=31$5B^a30!F1L%<a%xNih!)!VKZ~-v0*@H4?EinbO7E!^u9gm$F;@vaUz~dz!;V+G}|g-zsQ|o|ORSf_Z}Qt<=*ax&00j3~?uq!mYf$dJ`tsq>ki>c19*Cx<{DuPUQB5h!zAXh$-`DQ}RGWw@kxwSZWphp<^o94nl9ts1052_^ZXh_V*+W^jGyS??NLZw&)BSjz3lTYIn7D7q?fv+OPB4?1yiNc%K_OJz&K(`|%{MurZ>AQO&@RUE-UB`;({AZ)UT#uluEEhOT1-&=+Qh@~|^&KnQw#YcZKEM{<cG;+FFabYVUPvDjKQoi7A21rO><l9|h+v-d>Ms@w@k6HGb~eA4@ey0z*(YwaQINY5$iqmha>C}Fv0fb~!ZjNfJc=7}huW>baCw+=M59@0%GP$*2)OoqV^t=^EL3%EdE)bq8O5cZ=7<n9Royq$%l;aXKEL8_{aG*wIUWNf0!Z!^79hUYu3M3xhkh#fyUKu40@^nMzdcwqymWaq$l+d{SvAv35Eg*E}J42>6+1}dJCuPN#Ky8az7#|48M%0Q1q(E*dzrPJ0?ti(x#Te+8Kg8sE{lUN0oSvwJrmJ`^VWx&H*$ttExnk3d}=)QF-f<1O=q6u$6kW7c4Q~HE8Rp=Tp5h9w=*sb4wn#1DvUz(B@@XPCS%V`fKedIEi{vu}v6wKIf_pXQVG?{JawG}Iqn1@eKvfflsL@>ZnkCk%smPNqD8>US_t%nH#snL0veBxe*9fKT=*~AB~0U416f;t@NeQPm4BH~D&{c~>Ub1o^{lf*fKhO8Rw)5~)XLP~XhIB7ayC7|P3b%r~vs&WYERF>KVr)czVT93;_CY5rQ)QV5%DQ2^!w<Z)=2v<7zAGI|Z&lApNhOpdzr<baD@TcA8L`M@tpemJC8oKTTBZ)QYbXz9gx!IeT+gV(dO)uJ6Ab2#S?=c0hIh3DE5-xE!K<&j}3@u5KHs|10^^80x`1#H?zQoH`jff_7O7<~f!Awm;NJw#LDNpGfq2JR797tc!DsE9WL{2?kP{tBDw>EIB@{Kx+KRfE(=#DZeC-DLIUJWG;erOcY9g3Vh3EnlJBPHURYmK|4rHqgTanb(`F$kTzCuSV^$d{*Spg;w}p&1p5rjZ}n3k}+DBDm?*tRNAGToZfHQT2e*5~miemRnkc28cvDiJgWU4P^m}>U-;sM7`UsvN`ZGR6L~VYrYABWuo3-pwfjJo7Mu?`qhBH^j6UR-P6F?Td!#!=g0FZfBAqrGK>W@h<Pl?(CbfCFvKn?^N^vvB<n~*xVH+`2yQ~hEff{+sCxn^aJ=0@O`00YI`t%(fFT9t#zbPSGz{`)ud6&%tWcnu_MCW~@+?j%C{ey1fw0$FfJBu|<vMCw<v?s=h+fS{iS1fz#m?!3{V^-!_(_VwZkEE8{!3=9?Lx6u0sqy?{_%e6$Jq<kl3~_F8s{Pze5+$75>U-UW81RO^B2BKY8!<j4y%act5P{Y%_<o9Mm{uR4@j3|Hy#Ljgnu+9hn2s8v5PG5mhBu{s8LJxA-XeY26cdEB!>Zb6GScPlfY2}l-Zmxq1v#H8OPT_HgaLaG?SNIr}J`fWw2>lxtxg>CzoS`4mBe#&oD{qWke+735+f#hpoLTBStd^)2tyUx+v8u1obwm@gD)-Kyjc!4ReP5U)X`;KEZU!|4RKQX6Vk`ai;XKPRoJ7B+?NI9&8Gp$CY17uA~KRjb#63)G!#-rI?5v42vHxn9c-4lT7W+6b`=oUiyiON#3<;<`l_xQDu!RZ`10yT~HKYvgD-8^i!s@_yc)UU2@Wm%701e&7zeoektLre(lH_>Qv&{Msb(oSF8zGkV0)6@{`|pCMAtO6V0Un6N{{CQaLs#W-_pyRZ)(^Kj85lQ&@$j3<EqBHaQg1iOPHn(Bm|QC^-ZEpgj^Ngyn#Adcx}>jQ!L}_KWl0f_HgBI=m~II8Om&LSyF`YlUOnIk-ABcm)j|Y`FMtCI!w+CH7?ku*B6`xF4znuezYmn*Ep8z*X4!GU!w{l~o1%^P7nP$5Vn}Xzt;kOQ(gw;tM!WpHP}h16sQC|9^M4T9=~BH_rWhW1t1dLTX=hef#Vg!dgeYC?j!X^#RQmiYxC(OFA;;P7eGuKKS_3EBt|9FBad_k~Q{j`>I58m3@zl0ag}=2j<yylNR_mp#n9GAsFTM1xyDzt<(@R!N$FFCE;?*rJo|@l)#6AlqxT)QYDWm(|)~wa}s6#kt3vygg&%}37_=B4b3Ek{Uqb0<_xNza53{nrN^LO!7jz-qUnQ`eSL2^n&x~7|1mT+vl_FOmv8R-Ld*P1Vfp7Y`h`6WvIE~zBu+FO6~>O-qXg>oPeUe`U7jq}K#NjcC3Ix>i|Y7^bUs5C$3%u0H~~Z_d!t3VEzxTP4E&?Ft;vZveUSuCDoL0>oI3HozP0t@$KMteFkxLx9L3@|#md6imbFs106?Hq@xuOc6HG$>7^~*5@Oxe5Ud|6$f8kMOs)Ix<EMEWh`7%nsv$3u`Dz8UtXuK@!KGM`+?Ql(kQc9S+GgF#hnp|R7S<MOJ6;7Z8vBMxyg#+;IfWM60F8-%@E!~j8e@Lchc~4YABm4M4Gao@}Dk5~sF_r>Jmlz#Yl)F%>*2&WNoQRv(kwlo6`s*_Om(@aYA|R~FwZaZ!2>Y(Wu?NLwM<&Z<WMJ(NZPjWq(Q}5t8lU}8`9M`)&%E$K5_dz$*i0;?<g*=l-y;u&U1FLbz_8%V#Z8^)WEldjVtUkJ+RQ+q`)kG@tjQq<f2EJU)kOz48e6)pg6Z()v->!buP`&PG%#z&65~d?WO66&=UF;E1XYAaK)ZG!SVSMAs{-*?y+c%@D3tslh|q+F5l5Db>-VXv?CWIXfzrQ1;Rsl2RodE;1a8lUH%k1tD|A3u)yWlHwLR}v$PB2JHtzojma+c+XaCNZqMSRmt_b7HPM{l2!(+cdW_(~q_yY#Gx|I^bd>P4Q%i`jiNi=u4#^eQD#uAM<Flc;FG#0N=2h;Ux{48eClSeKJmJ$>XB5d1JHKDcTd-QFarCj)vXR`spM{S(b?-^bgXgvx(O@JI(y>AA}D+|ug4j8WDbdr`@e2dA+xsHwYE@ZKMWOpy!>v{4^XUM2)IP7BOkETFp-)`6>b*kDe--KYyPr_7GnkbwFN1!G`?14^)w-5eKnWo6kw$dg@{Pw~MvR*#-ho>f~J^cx&EwHxKeOMU7oa0~pj>~At9{G3+@q;8z6(@Qru{khSV`TpfNd;F4t=adH>PlyXgr_s;1#jst3rYHtv^~`<IO!BU2>pUgiSy;2?}c1+^VsALf<9$U7)|p+(gS@dt4^oj&y9=iq@rftIWf<NQF>zszv3T!-|x}eXsNorT)N3GN`#y0|G5i&?6*e>Nlsnwh?c8@E&!=7xzvCBeuhQ%np#Ns3A5Y*eD-&l-EzF^!rXO3=zt+uMVCv0;a0PGld%kcR{>P@=$|AilM~)uf=JDt7Lz%&30dFB!OXE1m}^g%aJQ`7X3l)gCBah4g*GU(NRC;8K~!QP6Vit5y|N=0n->)!@N6JOlpTfvCPWtci*+a6LKNxRn0R_WvVzbVbFYF;VyHxI10xi<*rruO5ozD{3AL5%KOPx{^j(WAp!B&A<)F>oc&>yGnYDun{f~7hL{FS>x;2$`Y;d_Quc0T_m<!C8xn<HK)`k{{;l6R(5lVCklw|G-l8lRumM2_5O9gxY2}dcd!Ofupg&pEu9YbrD1AM9R|8Ck~#f;EdgKvH*C;O8eVf#T&jT_lm6%dzvUzv@$`gz9%or-h%+kjbDbRWeF)8q1hET*TdiY-=Za69+f|6`e_b|X_>Dtrx$<pNLd)q!P$37&%#YGwdL@o}c=&FfMK7=;10cP^t$V)27BU3_m>GP`o1{p0vpfJ*@u!AKcPo~UQnwB`F2Ts3WU_zTd~QxQmGTk;#ADYV$z(<e!&$z_wMG-S^V+PNsBm-taVM2cVpUD4JIZo0TS+VG0zV2rtaHLrSp!l0Kuw&1{n)nUcObm>n{qANki<eqRcbOZJH6Qyg-x(aYw962)>V}zhKt5BdDz}5}t#e@p(>vJvKmMUQ1ppmD*c#VA^(-@>%{%rnOoyWZ@i17~Kovln2U;!A3H*um}Xiv^zq4ldzfFmJ9no|-(PV%Cr-SE{CKBxecRv=8PG`z8UVxnvPN8GFER}2P7BI%MwVE3;S{AvrSn_62_$HuV^y@T-+g@@{v<(_x-n?r>v3Lr_KP{;(QV(CEKd+2|@zmoF~@=c^|6r0p8c)cgl<zr^(@ng7?RoUb)D{I;3K6Q{{EhrpJWMxM-W`A>4xyeU7INh*`1k^(ADx5KeGP)&chHY(~!i{!X9{r#NeHJXtZloqgWfsniPX%6h{e!#R&@!2i$$WZ4L$oO^5l!}#B{X-7Ib(;LI~>dPF`H?EL<INj41Eh(i(U3r`p?h^nkKh0-ZeVjVB@sTcr}{I>xSpfCTP(n7H38O2Wc)6N2zdLkJwzsbUPGjzz9j=e`W#(YrGvxL-e*qEtjf)^V<`We72B66uMznP=owoi3C`drfl5-Mc!RC@1`}sUN~u~K^jbx3Xn}XuNIMd$~%%GNyQyHB25Dtvs34>euD;C2V4^GE5!N^h44;sgb%(ZCJDO=a#CZXv9XQzy9HcbaI!$i`xj>WSaVcRUnoko3`n0kwSN}44oFfAhc_!pjw=+g1I%x=)%=cIkc#Qm;D~oEC1Vs+3Mefs9jU`&H`Fx?8p@+og0shSs;RM*pHm0bMi0!Hyr4ely9xA_@CVnqN)ed15KBZMFD!8m&Wi{|OGijc0@OO_oio*rb^4SkR%l^HxlPD?kHJ7k%j8hgad1Kemb~Y<ZNn{=Ut&@SJ_H|5upaN>p;`Y&%M4A>Dpg?v(Bu3Wz6*qE!UdYHV{mC<5Q~S(;CPxo2<kLe`2!OG8bS`G;5|Uf#D6~{v6B?PkP4(GSTR?)(jsT4f6C`V)ijqdyu*r9B;1t&JHCW82pY%Z)<ZfU*jqF;+=#BN7<q8zquO`Ot%&8ue*p;r^jmI>hI$r2MKKEeboCJ|ND*CHH3;$zxK&cxC?m}pLj8@jOUa@0q^-Cs41$vd7h{hn<TtKh^Ve`r)}_2~KjuW6$_foRE#13>F&cx|u%c_+dPxW(I#fRmr4R^fU&b&?Y|5%02jJ9rChpJ_;pj#})W56|$Ev+6Wq8pVXoVNPHD5&NtEt?aJSx;2W;K$s;P)p6DPdq_n#Lg(?blw45F#8*1ZWP9P4_!e(m#Etyo47-cxsGaz}j6FMK{s4hrxZRWZdx$T2rpbzfsApt6u8J8!+p4x86wN0>d8w{j;P0CSbsa;bnomC0ysC0stZkG1CzJ)1HKjpJ29x-$#&1wO&q`AQP-8+TEy1YK)lH2M@}OggJ8u(S;Zb)}gCn7dp$_@>c*H@2T#4PDxB<FU;Gv8a$uZw588pbRHM$89{{;hl`WmX`-&Oc7n~*Pch8af@h}?<~el<NUysNS#e@=j0lktLM!;!78ylgtE(D7?QxVVyd6{FUIqpDMNZ4dM4CRGtX}G)X`AXlS4|jifx|JNY6KWEEYe2~9e@qbbN}3GVF9HM<Pm%BorfEFT_E5&K$9s68;OiQQV;xsM1h1b%w4KUU{$kzWb2JOgKxxVNko^g?IPcE`O$1+1Uz!p%EkM=oN#s*+m?HpphaiH$^_xTV?gIb0|v|xDk1%;lo-tg89d>-$yh;DU07I2QIP-up&?hwuH{W$0$M;pA>m&Gz~1L(WV|j0whr(0cB*q_SUC4WLe;L;><6%iO#XZFdq?zgql&xDWJ=fJYGYlhsK2RcDIOBnozKXzY-X9~dwF7iHy8<oNVw5&l0+)Z;nD%QjXfmg{X_-@_GrV*&}8!>g5=wtvuH1L|5l(V4LTyY|L*2xLUApw#j52KM;-uNP)55Lm|}v@foc`jE&%ucZo%<>#92=41Xrxd?(K!&U&rht0J0E;^!0xbx%?%{u?(q9xV{oXBYifiLg*+z*=*N(QBLlH+%Gl#vz1q{vo&sX?TVm(B<B-><uH;uS(Rwx*|;GG*G`UE4(>5S8YAug?YGU1U3NF~`<gp%yqn5ot%4={sv-G#vA+=8a|r0#)zg&TIz+TgXf9xz<&Zz^pfhVttIn}jhMNu~@nMH*4f>5><^gCRbvvdOK)DiMqr7^6SEv=V+xHUZ+;ZFHEQ2?XK`p(3h5F6b8VT6MI_6d>6;I@@^9R*uiCj!an1K%SIq|F<P$?x%n!m5A9GWJ<C;)%(UZTXkh_9i#?oO>pqfFO+8qiphlJCu%io{Y{jOx;<1H@I(2+1iwt_i(UtWA$}K2ZN+A2cIj@a)lE;&L)t+-1ktO*fKzCv=E@s}HWmJ6mFKpmFDj68YDrp&eN_N$$1jobwS_G<h3MgFfo0X}n-OHpWT{1VGJ2$r1Ppi#k~iqfLiGH1BBBoJ8RZ_}Rc{zC4<;{T7&zopEkND6ZTQOo{B+t-i)|WfGaK%E*jME=?gLVvZ9ks2WhxKnwp=g48W1H~9IeeckCDx*O!mcxE)C^5XcO)q6ppGt5#0ataiRTSEBiLfPxUQq$UWzxy7_bkV`U1+_c=ZlRXA2Ezim%dvmI=mQai>2hMmnPcxmg_wt+@3&U~Vt@`7UN^Zd_pyQY=^)7~EwgBCDqG;H6LpR#h$Kx%zn8^2wcNiv2A>ni0tB-Ex*l6Yw-nAsh(i`!lK!gDpio?pvyS0&<p9VnXmMJ^8m1Y`b}e?^5X1x=m6x{WO=@y*!+laSPKG?lqj0aNn?6oR$Ocaww8i{pm+dcyB~jy`+>mZZxybtq-iiY<k}&iOaX+pxtR+ioaxL{A*T(=mE&(pcRd_6#6$7Jxcx&~m4F=)0|942_OBA2Nltmu)%P3?AdID5;(lS#qd|dl^d8!)~B2&~6DN|%1N#%01J<jZDJc<t#^`1<(O&6cQq>pHjecGo!l(UPz_DM*|7Uwgyf`M)W+c5(XU;kWxN5c_rv}E8a9N&`s=9c(~6nUTTapF=-otk1}Ki(A``wNAZz!bFtbSgr1Fc*){4P2WKT~b0IQ(ZZXB$1cblusg=Be^&R6@&uQ3a86ag|d|AdvY2u9sq@LrmN$xy{>gwrK`yMr@?VUVI6~x#8C#4LPiIbkU6rgWX>(MCg>YB@^gjkSz-`i(<&9(_^e)Ci@;x}MKuk?>cHR)mqJ6wS{YsIx+iVu^&T?sQ}H`}i}~si7DU7g%}A{;^~$zmTU^xB$70pMcs>XIn0AS5dV@!A*kTmPx{(2rPLIQ)=;M6MZzf^E$K5r7LdmnZ)IhN%iXU)c{D(@sw^Jm3)o3-D!g7@cM(;((VgyL2vR^fzGNe-~%cgG?{(6)vxIey@f)J2F9Gc3uzs8sqV2vTvlD2U0W8loTCiG`kcrUNt)2845)<UO-2}!jc*{U$=3K+l`xx{<+d#Z^}8<C!2GDK7xPA5rpre{69LG!$}-wRH)v=0v1^;`5OS*5B%cK>mPsYIYZWyDG%puUjOz4sXfPV3ac=~Oaq?Ub^>fs|F!;CPPZJd%d-j`D2RdZ5f!tzR0na^_Rpay(Bj1<Y5HQ3f=h!qQSD;V<Dbn@o}$sa24V;DB=tE$4P4;*aV%8N`xNxeZ&Sm(dIk5xQ#&3tk|EhW%|O1b3f(n<h<;9gA^{Y(#xC+!!(?5A)nhX6$VgU7&pZR|h}To7SX+58$Ny*}OR@B-<WJp<KwGa&jjwg2FH+gk&%g8e3u-(2BMgV;q|l7-k@Z7HY4Hd)-}=`U(OkC8()4h{pg`<S}o?7};+yY}d1Ob77pKX3FljiAwP?a4;HO#E-uxs6vE_-eUIsu<O?4Qhy1j^9fK58Rul|uxC}yO!N`@u|xKg+l?lF`kv`TA}zJ&Ep^L-4|U(TIz^0d<cUTg4)7;)-`b|Ug&@(YHVP?+i<?8<Glh(do&Zjhhd^C&T=PHK!w<+O8lsbCrmi~p&B~sImQF|(N13+?ShVuOc0S)>_agxS6<Qaf3jP@l=Kr1)aqcJ$GOh=C*+fLp+ajsuD+<n)EL-nSW@q+6gdu)7d$>23g6oj0VNq$ud@=`-{IPOT2xd;OuQUymDJF63P8q)`Nx=A#VB`qeGWBio9zm@%d?sYST!%vYF-Vsd(<g!9*MnV=MmD~2d$Bk2`$A72Ik^Dp@RkkiuZG^##Adxb<`o#eb}%Y;1{sYPnB~DD?}GWD<{v;m<_uY1n0~sfp~6q5D8j1>11a~7&I4DH_L)2JA&-XsOnj1)b_=8Icr8B;o^671F6lYZv(3fX3%#BdAg-OEvq6Y&Qne)4nC~&-<K8sOI&>BH#vY`cL1!YV*Aul{d$mfv;52&TdO;$H+^I0YEyg(O_@>dZOQ9s)j>@3!z-s&!rk2Xn#Zy3X6HH{`q<<V>=O7~KnnM|~e>;DY@%#kmy_r)pQ0HR+jx60|6~*KBCM%A6TOGKuJL_*R*;oDbU-pF{GEW|Q$xnv^CG9$_2<YCa#=*J5S41MYBs*8Np!95h51bJmFa&Ny8}rY{VBYIR=&VK55&w{hk_qXM$T`FPnVUx>;8(e`7LVi!$JmXNFSO19r9>8{q6JCg73^p()DpW~qw2qc?jx*%rrISn`xm9F$EFApq~%-)G`O5<{K@8nm6XZzk=9MZv<!#f17Del@+#1=B;ZfG&1T)JN5c(Zag0#0wtbWFj!z;W_rdyP^wH0A9x$|Q4U7dEX%YD~j<x3APi!GZf{Z<fq-wSYjW0xgFsOx4=(tN3xef<H@r>_C4XFUNxz-+c1)rofwW@Sns&qF1!N9<&NP5|k9>1e*a6KxtmjG`_89ZBqa`Dm()8W+2Y&8$$9!oW&O<2p^7o(lKwuPe3VmXPwqjCK8vt|fMd!~KwVfoNz3QOgtZ=qvas0XnH35GBr+nPxMSL=B{`VNq$b!>1EsPt67Ql$+0=ipN=7P=O1;nDQmR;H%_hgXtO3b(RJpYH)uHuX;)9~eSN25X)6WPk*E^=VQK9}E&UnL-bp90}0CkRzW@nNH>KQ|)W^B8h;yNj9$#vB3~*^;CPByze#tK(H_p`zH0tZiO>V@mU-_N(jVzX*$Q9CIi0}TIM8lVs<kfyXZ%sVB>+)(Qd_Tq8~TDb>1t_D+u-PEtF7s!z&ot$p2EXY=;JT&1epPI51x~NVJsS#Mds%4ok|=_k|lRl3+=jNlru#18@lu>UEgw{tPH4_QyJTD|xfrS5ArPtFsA%K2`*qGg@^|r=ayN?}W~I@*N7X&WwPdl3klL0ZH_va~e`_wq@3JPr1D|JY}~S&%?@a%gJk$|7-Yk2T?)UK{S56HB7C$s-O)pa9l~!2y^xq=zN?mQd7axcDy`9U<2B^V2i8-eaoV&;$Vch6l$^Eq6Q9#7pzWG!xw$Sq|~@7o{!j5BS&dLRe*5{ywxhl0kQ@ljr5h4`pR+E2B16+^VkInV_+zb>n<0TZ&m^&dSNdkjo*R!0<!bdFeRa2T+PZ9HJnr_jEC`HQDV0-b$9_hhX<Ar_m~Q`m=1$3en{D>0@yHQJ398V1N$25RzfD?K`mLKNJT-c2c%*%KPe;-*qn+KT`SS3In3n|M33sgBy_^+dF2Oj1x)1t)g&BNViO+Wc-`XYz}cLqV?#4?j;@cDvR32Ok5(5cO{*$@_&R|I9Ef0QFnho6aBxsZ&clWu2rs-NNH;%UPH^V{1=5YZfuKT1O2!vp{#D5F>7TqZ$gv%DpAN~ocXNjCDO_?351xr{UefLEDVe^d%LPO`j#HX~ffD~MtvnqXXtQQLrr9`055>t#_n>fPQbz{I0wE-v1Yk!P4H}g^uev=X#MdAHgVwqcz5u<&P3MoLWF<e8TW}OR2rGZx;U6tBfX{C5pLXg&JZY&>O!!+9TEIiuM(*}i57Mz8X9k4huciYnkC`~OiJ*SKP&4p*FD@<nk&6Z&WI};Q6o-3h;#wuKON|MZXqm?8`J$GhqQIBx(kL*D^#M-%9VpoVUw!^nZIeP_M4~d}Cr2+iQih@3=tb&3GL6Qvd&SQ(Fg%nQr<|3v0;!<$#$|h0V^;do_&eaE08J!8THG2ixG%&FoRG$k-ttYxj_sQ>_wP|UCEZ&ch=KhhEYopQdq6<Y@c`l@yEHR;a;tYoM7Nj+D0{de1mxi=`Lr5ok9Oip0~u8L*Pnc*@f$|dMU6Z<4{=l&lvLIFGjSR!-&z>XABo%KbY?Ss1_>nV4YvtMqVn3zl82n3fY|}-YxG2<Kg|HW`0rf%z#nv>-AAiGS00K>v}EV}ie+cYj&`m*HAyq3>*=4IY-8APk#9l_*2etxjEVQ`Hj~+tVE3_}wKi!tfG0LZ*ClnFTqBqC1uIITBc(ryPxv+28pAD+#9<;=A>ytJiJmY-KD33a0E-KX+q2L1NVLv+y(C_;XqIquS@O_Qgq)L^^bj@r=dt_#gK==O8cNLED9_d5Cqjw?bXv`1%1Bc{CMYbIx!GjKnDlqB>^NhaQcE)^{~es{oHKVK6i?x4PAc__aT(t&fzB-$!4$V2VI$SAbMrssNhAU&Gi&|$jo9`kdN03;E?d+`=b_`gYoP1USGZaTO{wc{Oz^@ZO^Ua~BO$%HPLJSu@cB)Q;!U_*GKwNWoXXNIcrqm8%xyct$I~^1-UQxKDYGZzZ$?w{<^#*YG>|OrK~8}`GSeWjZSB^tr*GCWOlah?6zFq8ugj{pf<%}05TJ?f8;Z?|o_hF;6I0pNn|rXQ#c9H?)C`&YRlsOeU5ulv?FTfJwS#h8JS4q7b&)0r57NyRX@<)B_)LAjutQT{0a|mkA*;%Z7LR6(`w{%|Ac>B9w7;KH@{NSh)dY*Y@Pcc@WWJG9`6A1h)~>!Hxsm~x8P<HGEenY3mfvT<`n>tMxu_qb74{tm`*Z@rCAfrR=;2R?2>?o9<C4XhkJCR@<<4*8%M4buD;KpWgqn!ly-L|M0F_EwY|1cK%$a(*TmSN+0isiBW7<_~Y1JQZOH6le;O0q0kOquz7-bLo&d5~Lrc4h%kVe7RMf5n^5fOeXY#Wtvm;nM+NMwoi)A4joumwAE1fL8M`^OC_4{82S?~fx~C57sJva}vrH7NU=GZu_Y$vmEm^*UJUt%v6vIG1~E4+`%s7iE;dG5iqGqX$VF10nPddu1nftLR1@{j3~hk4l2M5cYxr(o7}1CrPg8D21Q@RciyuFk(ECHn;yRZV)c`45qvg-MQEUDvZw%EK^DtLIP<)J5kSVs@7*hGfH_@hPNr}`d6ft1<4I;_(e-9N#9T(hBkObU_F4e5$aE^T}|Bc;a+5%2isz+@9C-a!KIT?3p&oHi0`21!|C=aIu4IxTK4IBxTWcuFb^-lnQIuE)Tv{t<Y$=kd%yz4y%c22ofsH5gaKt9`q4Q9e4D^Hf(}6icru*HMxp4r7c)V~qxz{{pw)0s$|N_6O((RN4pzsGaZD<B<<SPytaK1JsbYt7h7{^4{|DJ%(nj&Kz`d&=V?mQP>z3TLep;y35uHKz5+QVPsTXu^aV#J7LS+f<LK(Wc)?wzYhjT1LES#iQl;f>JnhXuxgi52c2^d4(ug@@(xaiMn#HWEsuH{wk-XmsR)|i`FEz~8cP=?l8J+gO*{4HdWxvpK^OR#8*N>v?$ZS*;x>?qz%atQb;8-H~nrA&^Oez7OtA8RvO&Jk8YF!c+i1|hGelqARBz~k>Pm{f{78|<Ko*kti$U5nlf72o6~ltbbZeUK1g-<<?*kLdXKmw7n5Vz=-@aQnC!Uyvw^*Xb#Pt2Fs;f>Sn`>4^wCQX1A9A4Mjjg<;!KVkkV>grq}2{Vm)j#E)-hTG<+RE2K9r;`sFfAzI@~6{3!7p`w6m-azH#EwvGhnvV>gmSyk+fxLdGGG7?ju(yG_XWC=us<cxbSoLF-Drh)J^h;zz{DV*H*Bqoj5I*oaB$!>qXC42KQDyofhrfr;chQAF8jI+1L`<Eib9Gx$aMc>6vL|VT_)zZOy3{Bsdk}G9(JRXZ=Dhj7@m;vivi0972)s&dSN_gWXwS8M7OGS`o;Tc4dg1piwBs4-4yKk&iJwQ*?kwan59^qGM9}DC2h#7G(E$K2F#edeok3!k?T7H{T>BM@_>aU=1ndU;8%{Dj2-nB2pNR}c`cORr@g@y0eBN_DqAftghJ~ba^tMB5awd$`j^$>-y-&<SCm+iPjvVDErN;)0JqcD#QthNnZIin|nIXvlhCr%36c$d2U1TN);c)_XQkCfBsbUvd!GmOH@~u~kf?=sbSSVkXOk5QD-kFy>8Msy1=R%2MyDDW5_YNODpDy&laTD4SO#Cpth%dQa2?}!C)u$D@D}a2fuFjwp>3*>D#J3-h(RcduuY#P}clX#hY?1GTtm#PtNdFENV`c!6kRCP1YWaS~r6f4r8>#cW4{vys&!sUKMy*qH*eM3kZXr%Er=uc{RM))DVMr8~==!ol9KJU=6kdxKLJinB%>R1dy=qK#+F6wgmJ;-d<xh_IX(*}nEEOqMRXTU5lUu$~HXJoa9;^6t_zpZCz1GfC)XXVf_rizBl4u2<eT}3!EoQ#lzBT=UWj(|pYKKJULEh*P7*&{y<Zg}5Y;pjLl*(p1Q3aaniWQ8X{^<Uy|4w-D5V06Oj|al*3nrxKlArQ26O;fj=u7;&yH8EmlWXu~64@VElr(0*Ie;m*{oC>q$8So#$tQ1ZNTLDNO^*s3K;-*y{G^LoHSBA}=566nqvR+yzeF$;G&s$(oZ&C(d->HUFOxoVN)?Jhyu4sMdo4v60oO?hH{xuuA1oc<Bw9u}wu$MBH@x5fyeQoVeu`FkkPQD@a!gMMB?9#pq|#ydeBvrj7mCp?qIi=JOnH9qnZD#Wi^EnbTQye$?+BR)%X19Pez|;u;eW`HBLwPc)lODwW$8V|9}e@zJi3@1D|Mecz}G8}#`1v@y@>P@;1{}NtsYSn)EaLDs19PZ>TT!fH2CyUI4EI#LV#@CR^^ilsz3z0l4tf0q-Oup_na|O<bh2>0C3UDlzWGx6lgIz_uE}4x8Jz+Sj0L_2zi^8(Pf+xXh$;04m2u~W+>}zgVnXRt^|j{!y<eJd5f%rz%v#B9%C$ODg%HUh|)_b%KTGJnnOJuU`;YQ--!TSPH$FhF&|RS$vmSKdfJI-Q3~gnT0JX22&&(h2v=>0l``YNu@~19soqABW;0chl42Ao$Bqi3*LjDA>cDVPh`XZzq;2?>*O0DWRWV9C%*1@iWg0|HAfTHf$26i(zBL3KLR%n<c?L{AgoQz{-$H7utS^toR8qVKkfiMNFwb%)q&W82s0#oVq}ZD=cG&Py=-9lwd#5;5)1AWof2Z&pmYh;X!@DC%AoM~{lDH2l=vF0QU+vh)x^7A`?p5R_S*n9nO~8l_4gOm=7($79`^pj8#3Tcv5q3>Lm_RM$EDmJpyb)9d6jB4TGrF{c=%mQ|@@R$PVG)OOfagM+(UEE0)U6c5le-a&-po>!l07rF8TbKDEB8g9FD11E4HK5X3y#1^2M{rEeHz`7!{?q7rKbAKv*;-_-RdnX9r5}4SwVT!2C12P*X&>6bRTQcSw(A=Q%bvQTq2c&gMFrxeS}t|t`~K~xx06rA(US+uBmDhx5=WIaNk$NNJ%coRoAB5M^(57vr#b)$b`iGWNg~edZK|Iuw@+ud<#45G-SCa`(TNCN$e*|7##CWKD0sFH@BRYw44bM#6^?{sgg`_TgvL~ETc>P<5TeGu(}a;Jd!Qn=<kyQ&5q)8d<z*HoG>$~tcj*)0eZWf->RLCFsi;9W|ig5g0PF-=X=tWx@E#@ubF`&-?g`{#$OdSJzXluf4GahCGOkel$EAPTL-*MhM>;bNb1@rFdomKI`Ds*kU9<%tK6ha{vG?ZS21ky(TZVZM-H&sEXv?`5Q34%EJoWi*h#Ju?~K9UI$ae>sn1G}SS=~#{CzD>yWejLn-56gFn%eT_^-zJ=m2mo>b(X9BrQw}G&O^#Bf$>K`W-_J%&CBh(Ca%uVyJ4RY<RInTyA74kwAr5r%eb_&~`CA4xq_i`~(BmIOxLHr|<m7j>t9*ltxiN*)-oxi2tOpD~u&n#lV%j#6|ow>b<-uPm04eW<MB~4`k~ZsY3rWnCBesLH#59PL7gS`5lVx#F!(h4f#SF!dJt?YG6TSn}Tp*-RKmQ34pA8LKK3j8KV*kxKuGak8;{CnhR|`=6S;GzDmFbq7^e;q^;zHdqZ3^d0`6z@1*#iTs+e|W-GGvh078$^N!>f$VjyI9d39cB~~X(k_%#?$|~P+OJ8eL3q4nbqR?ISjno)MT|{;i@g#SkUc3qH$=Ow$j(FbW8!34TPC4$+{BgpdLe|}-<>I$oFxKwt`V4Nwz{L08P{9sg6_-biUpRnihB93Gy`JC7)JrgaSxvnD#q}1p&{fJHE^iM$iwV1tkD!LbJOi2q%9sX^fJY6D9eD2gLngXtr8kJauOF4SYAmRU`XIXpO6x19GqEy5(be}h;};{YjhN#tfYKO~cD&L~hS*>jW0c=)OJL?~OuY-qV0cFc)0)*$@4Tv2!#0sZoQp{0?cudc$8G#B?L8o+Rg&i`BXSMghx%W;uqy>9ti1`qVo?D_01B^B%08sy5YdWz|A}T1JevK$tlip$7cfK|lay3fol5}{bwMElhaA%%{oy4u?_H*6?YU|b?KQzjJZLPQa2x=uqZ<oD7|gN7B6p(**YJ`3gCupv>VOgCQ(TTwft0k5DnSVJpEgKv8-YcF>dQl7ZY_2X(CJb%>ZC1((M+wwnIRe`NBc7)q~rkhtln<qfZF!eu9gFQZgB)kZAe{prIQ1Mdq>V^C*@fl7mHq=l@RdgqPuSMWQ~R=MO#fNy@n?Ne@5uCs0B9uz)snkH!6N3OFI!II;&K!E;D!T$f}1HT+~CpNb>%>ZdQj4OcQ=|V(@GL&wpZ4jGmV)#7MgzeHEN>z+NyI;*Q8BqDTyu7f64?-MV}}q>0$$!Oc1B=SiIKx{3B0AnH~JQAs7;da-Z<NiVr8pcg$yUtF%Z*w$NHM-v4I6GLueFF8)2A>@?Pu3n)h1|2QHK%v1avLjsKI{T$UFCbk5YJ`QR%s5)m*e=jgP!x~gNAKM&2J#(|-APM-20Hl=5TQVvOI1LaIcB6HViv;y)P0~%>#sc7cdXY^(imdsX$l?N?GV*%5*fAiFS05UG5CXh5c$B{UmcHW27W981r0#_A`D@!qmeH-0xW~764_BuchGdJ!!n7PEct!S*avI9NP<4$HujXF*)vj1H;#W^!09D(KhN!z;nG6{L@cq+NEp+g_x5Di(x^Sa4L<<)=JxdM?ZSHSH_#1?0CDLX3J~#p=F=%9Aq}GlXNe20LS@?@fXjZDxwNmD_W4vv%*`<~;NJn#RiIWohH${t$?zFNN*N|7H5YSRd$`N7b^t%3xs61T0;?{Y;sbnX*PKH-O~8q)Y2QF_@ScmQjs94O#t@ksu>G9Ii-w~4W%@8Ah@fGDTE$@qGpsH~`;(d(GmuIqCD84`gGZ^~x;ch`zVCWo&keToBsgTpMi;YY;Vc!Y+(|jL%-Y0#v?pN?GlC*$`*WU-I7s&7InBv)OKU_bT<{Az=nh^NYp1vCOgwCLML*76NlTJ$U4kKLO0paKLma{F_S`3oDC|Cd01cOw;(MIL4do2FUoG%VCh>Jn-{1<rPXm8qL%)jA;U%=2t0pRYSr}M*;<3O9HThl3qHdf|{zgDhghomTM}K2MALSn%;a;pjV0j({-(nkJF?5!IR^vQ%*i~iJCE(wfW(M_(u|?AYj0@KT)$31?;Z<olv-K+RQ)L?^fI;s}CJ@U!<d3f(W)<Se%;4lvWr6pp!J>9ZzNQL__NhyRH$a_|>M#QfeAq6clxU+}p`kxR<9=BT(25*FQcF3O)WJ@qlIE}H^d;)QMTtofH+>Ac%$EiTCK}4SBR)~0DqC6|;+fRl%b>|A`j8}HL<+|w0wShVxWTSD@kn%Tx}3aJK5u7M&M7mrxY$N7c#t=J13LK*GG5CpouY#}rFJ&~7`ZlpW~qPZ+3S>q?36{)p$vyj<-YdZ!_7g9^*9Pmdr4(zIZ(`vBcDv#C3Wfj*%pLe=>R@F)lfR!ue>CEB|oj&nw<1Qhd4MaUp9DXWv6b4f9yx%rE$xhR84+Wvc9*l9XD;eLy)h;WgmCfs8uiz9-vj($|pS_1{wJ{E!J7svzVtltXMbDv`u8&?7bDwqXveYo8Z0qXl$5go?kTA*9#}`HRcTSe$QWt>bFuvwtat)VF<Zw)nl}t#fZXg2m};}E<M$7H7iQNlsyF+u){@!$WO=QEdL5Oz7?VX#b!PZ2c!aj*0nO$Aaeiu9UOIanlK~wn-@FIyR)v<P)e!>n}LZP>Qsq9oTo|gM0JKkbbYw5Kdqv>o>p>;wZ6qVO*{~F$5SDL<Alj8^umIq_xX37e~wh6=pB7Qfi|gtYLZjNBFX_>ksKqF<{;8Y7-udWh}&<d6B=wwY`r}Xp@91>?lT(PDp^cjJivuCg2@`(Z2ixMn9AcZ#)xu{{A)?*Et!^}6Bx)vZN=m8!y$Mu*E#zIM7xCsKbv6;=%01Lx><PD?3{#IiN?^ZdzEe0hv!L-5nUrYhbYGL<!<5amm1LYQNPoZ+k@(RSn?Fdm6NK7;IRmsN|~FQNwAnEf-w|srV~OH@i^<Ii^KScGrA5qQfs>jw8nKJiJ?TJqC$J3Mx89#P5ODUM(n+ej2}hSnH@rC96(wkI*pyhq91iaJ(~LNuV8%Kehxe?r1d$Vi=c$+JSgYRLwO)3C`7?lVFuOR9z+lGHHp5F23QfI;8}7J4HaO^psh$J4)gmdDuT{oqNj{WAwM$aGSFir&ss9E2g{NFqqoTYIS&(;M5<Ng3t3c0iZKS>h8iN|5<14)gQ$Ms^Em3Y6QyQg2v<~9xQe;Bdh^^v^oGROrNuKRom{l-hS#;WW;B369A=F!<@Lq-&@JXtA`yvnw2os4WPP}MmsvBdWG#q}X3QONddO8ZS$P^$!1e;sfOND*x~hX>?PhaRTNgqqEEds!K9OX{r7wsR=buoO7eSI$x3r-~Sv?ds2mA*K|C^$|p6#W8Lk&~YP!eWP1yS6MaMrd#oYv&Y)$GtY0};0oN$xb4f&`Kp(4_yjUO+eVtJ9Lr?DZU_7os~&TRn#VQx?l|M0MQIs(9u`B*bUo4i9I_fb@hcNgBgz*$UGU!NDVUzDF~vDvSDRfV;H~-W&w7X>UAZHR)dJoVhwk@Z#IK2va^4+-*o0hM#Wjk%6@W^lYt((+k7v3uDX~*sR>|Dy1l^r)>TJ$I=J+=SKPLrhx)btk=8LA*W4FhNnK4LZ!pn1lxmca6w+`l{~OkJWw{vgTk@#tA2PljeU`IxZ&2x^9+Gpv`Bkrf5#>uX*)_VAn{0yD(E=^%}IxcWWut3W;<LM(67*RU9RVls`hPI=1C+~YRuoD;4V-%Oc_v9@eA)uB>!y09Af;paLMn}**YycZ3m4KEWg~0lJ8I8EDhCIadkI=+%0@%yc*s`F*c}>)rdvTtN0d)#-cD0Rc8z*28<&wGloX_oaFZvlxlf*!D6k<$j6zQ5|wIaCr<=?i9koI>WI;F={BZRbw^{qd^18#SpWV&I>sqX5Qq|5m*1@6^f)C@t>KvJmW|38@JN4jlQ(JR(t|_r794?{X{<Uu+huNl)N!>gWE!W2Qg?rynh`)8x<IHxW!dre5KZ(sD``Ik1@m<sBorA#kL~jPoIeXR1{h0wU-4eAZ8*W?BQ}_oa#9v2k&9=WGHM2#K_7v!-i$p|uGklJrC-3ar2%N0g{0TzYc7jJ@SiW9$NdCY2-QO+HyE|9yi)LQUR?@Gek3zH8dY@hv%4nBPN@1wC4tmll<Zw9L~K7m^s?cpT4DutO<k88F-ge33TD+R2_B>OU0x~!K!L3vLiP<x+35>EPk{oi_p4afNyI2Vyau5iO!85u+x3fvyr}Il-bVI0O2Wmb70pSxuZT<IFL<+oE>*p$ka@y!(ST#wcT>s4^srFnC_oqV!STh)og<B7`QR|Us79>9ftAwn;J7;emq8Ul7%6-yxC)xCG)fr-U>;NQv1ciT0PQy1Oy!&uociMSwAdNV^D(t9Bv7@+f}Z_CUw4u4$*}%a8!BeY1*r&r9dsb=6RICK>j<|oa66cj4j(oZblheSSWO#qWQyCImP$A<eP#d`Bh_hlAu!1)6F`tn+uBIkI>SZ<l5`=X*gPAb32gn60YWZ;N5PeC%)Eb9ONN&LvB)isd~*>;{sBp4iKOAA0siM|{0TSm)A6JdR*K1SA@pU+IQ%Qc?x@RYcUG_iC;>=nTphp-Hz&0|XNe2cz?<@e%=62JBIC+<(Qdc@ZG?>%AwPvB;YSWAJJG`}7+>IKxGP8w1FR(4#jwUdI|Xh!p(};Tjn-3cwE#+#Fo^k@VAcFp%2XE5j`63DrNr^W6B~Tl>kFd3?rNIOcYzhD0MbF7M-T1>+40El+^vkb&ijy$WUfn!*En?RFB7~YV(Kvvs{ba!cAvN)zHb`=*9j5H^t-v11`zBXt{i+2WkLtumsE8~xJX{5SxnqGu*NTN<9qbP2>o1GnQK5mtd9>j-vmi`Jt@7d55_vNCo9bBJyIs^x%WT=_OXFKAnK6{j5oR%ZKi9AOck@xJhz}Yc$E%D2W1o1R$t5bwn0z;Z!RimevZNT;<41#J)otWH)&{1RwvhnB$A|O;@N*7l%1J~l#GO_(h4?vCXjv7m0I<aHg&Qz!sf=sQXW&?yntNR8UUW`h*x(=*oiLi8Cf~sT-q^)P;+B=i458$w){5&n5$<OHCYd>;~M=>&QFkfg~u9jmB^ppa)ReW153khX!4X>`9813A&kRzc=~kuGDF5s$}>@SQ5~D|K}p-d7(+8h##FM2P`tc3%^92XyNj`=en{0X0hw*SZ|?WNk{-x8$>JYpDWdq3*f`Hc2SJm-4=R?#!zx(F?$;Ey<Tu)heu9KX0=g3qEGA|DU2*~%FdGG(tMVldn`Zdbbw(aGBlGudP)8!)p}qSM^_S9CvnTq^FA*8>mj}2f@V}${U~XeT_72cI7xO%X)m0M}h7z%kTP_(EaRQYK&%TbbzMeW2KmJ=}yRNzxas}~pCbCFOAfgU2E1ZuI_57trscMJFSg+6^Dwv+DH)Vgo{SPO#Lw+ps*I9}?YS~3J2>ZCpm0jeihmNrVSg;%-Wg5$$Zp@QIJx{I(MKJngYy`eBdoxS`4ee^2`S(T`ZNx@{f!`bM>@X`0>_KuoO(kxD>w}q<#!;#EC|7Y*+Mj1lhuNz42IJzw=-!~ZzTgL&cpaJQeod(V22MiE;LuS)8cEK`Jz3MIsq!Jqqqgs}#qd<8I&G{8{8q%7OHCXCJ*b#+R4lA;dvIAuund~*%8F#%EGYA4(RY^8gtd-XN|qKP7f-cU{X9erVVMJv&fM(llMtps`8%UHuG$4G5N{OJ_Nz`-0g>D=|Ic_TZ?LtI*guOIWtxg~uollLUgOCbqgb`Go^2x90>RHFPw2@Rk_dQ}R5Vq%N0g<eO%BT4Ah58fM1^A1%u1C0EWj<5!TP;td9W6=+RTUE_7#^zgf@|bqggK*1i`X(IcqV|b+w9C(vmvts{qtLI<JWc_`ubGM)h_-L|cuAMyAhJ?0>K+pD-bRQn4H!Z6_N*T>aQBiX~8^RuYL8qIb_~mcUA#s2v5n7z}@|YAAxdJmOQ0Lpm?ma#7w3V-JQhR_7V`^jT!OXZbG`!~XSFjq3P0cQz49>4XfMJrilC<0RBfb=a_IoxSezOEC&F3SPNU=@^Who9qvqcNPXN&-<$FGSc1LGJuQX+{c0$ZrJPWt|;_&FEbMRhV?iAZ0%ZFAXqvu{>!IjgjEJ=>=y~B5*KngA&yGHuI&>Ls;?$o5aivB?Axfu;XR7`#KcWGk-)dO*3xMK$lN{-tS#V#v?40bM{LGQwLs(sU`dXM+kqNUlo=Z`dyr5|b_MnP<I8I<odA&)w#eAaAT8V=CBr}p)jt3uTeU=b!_{%JAU+Mi9now=9G6xUOY=DV9A7L3om@scO~hA>UE=C6#vO(dSuMn&#l^$GG}lVp?O>~W%re&<e0I=$$3Qt?LzHr*sQp#?6lE&2{h<D<NyU{8u-$8fCJ32J-vt4Ftj7*L7m@LAZlQ?z0}CeLZdWg4hHGd%xXi6mfA!ysW8XJLQfi%@#X#R+;0=ZpN=Dhm_0oaN7YH<a@h1*B^HW6<*@MhiCu&YXZ>p2zO(jrRXvWWdHd1*)hj(5Ud!1A#xfivv*MgZU=r0^@A?ydwOzMW&v4*ob&RET<o*vWTjz-M`0Hbr$W)8QKkdk7;wi|76zk^x1Heof9wO<b5V6pmt&@>;CoL+gEnZnXauEwH_U1-+YVg>e`#?T%M8`&<#OcodW@}hk$qNKFibzw<n(!lo~V3JG%jf1K_DxU#GUAUE3V`b}fxUv*j%h=g98urk>R1w*h;12?!`*KvCQL}oSEw^KMm)8VwTiQ^U<0LHqzfi$-lyI^-28}FN7X=++qQ554*x8R<+qe%>*xd2DYZfV1p!!6FkQq2MR$~Zo`4JS{7mf0o`5KKT16fj=jExWLxT1*#Su3nxS*w_$$nxIdNSz_R^9qHM8V(ftFKyt~_lLlMKztv-75YhByN(^O`$kB9KXRi6CT*wv2T;-oz{;A8lklUWTxB?`Uoy_<HJk&wi@ffo_e<jB+pPs}2|YY=a+aToX*!k4^V^{bcnr^5<5AeiSr{N`n$gQ^)(q6~UJZ16*)XLY#_U&PocE-Op9SA~$*CyLI?auZ1ZY%~9G8>Hk~t{zlr>fhxgePIt6Y-IuPgLenR>`4YD|CC4Q%`L;EIZKwVgq9zSF|Cf>xR(TzRVa^6<%T4AbzyiLy5Sft~PURJlH;fq`*z(P=b!-esCfhf5iRI4$ll=hM@$8m?mJ{_~-%yY;h1>}b?_1)XWzRMzeHi}>5uHO%a#!#ooccLE^f{oL0)1JG5C3Qd490Ix6?c#LiwuTIagd~$@PTjN^go8<&NejAPfuHPSTj~7TFtKzfd_o5T4Ar87hkn29r7|@4Qv$$Bx&Msenj3GkPlYLx304t9`fyEu%N4%WT?GLnYkVsd=7^^?3pte1^<w&B$2buhs173TeBe#kQ#j_17-ajD3%LHkbj|elv=5wYcA(e|Z()D50niYtt^3}S9`TJKKk|JwVL9Y}ZGp{+)P60Tt=gn4lZ@|x$1(P8St?z}2#5%lR(|-6;bBE3eOsqKW`D2Xm7X#r1SzaMwqMWB|ca5g-eh%d)yx%3-3*0z|PA=8vt4L~)!GSy6)gC8we_jUXa=kh%!or!PM0htg>;idhzYfbhow!5Ppqz!x=8!E@p<iF(hv+MW`N5-=C$+=qr&lhcl7Bc*qQaJvc(zS2r<CTlRz9I~VL42{a1eUXd5LZi9Zb(37Xvp(&JR-v^;H}O@HN9KUkVzj@mcM~A&?#>U~v88dV{4p#S|X=`+`Fe*@AgNpo8~X9Y}I`Zd<rvk0595-`8*MQ-WKke~5mJG@sF<r<smQa9m4y>k#stRqdH!bWTheLfrpveCC{7!^HughBtsLdODY8AMxFI@4}by<^s@WdQ$L&IOX&V;Y*eVt0~#jhI{3}X(e)G4O2vRoRjR}7#=Vagab?Pij&WvuABwmUQqS${}tR>1U{m|k!X=aNBK~V(IrWaAH;Sf>{}3vJIrV{x|MNL7^c@4LR8)&5|YL5L31%$-`F;Oe2Va&QXSU1XdN_{c%|-2CECc=W;4L&Lz@UQ)r@30#5dzW;V2tWBNxq4tyW|t0)LpSEJDYa$mYp{?kK<_j&d~j8f+D;629CqWj_AMM%Ou@Pz}B^dNOSEqOe<{G}B@bA%#O@{!ElM7j+<(7awRaLgcha+$85QNm+zdp`jy5OHw>IZMnz!wk=*_T_EWs)dttwxJ?W@yMJ{bS_n#_clYQ1$*;*j4*>=low-Sz$+DBMcjn}wokaB4+DW2X2PF=^q{*BAqikm<L8ps!$pdWiS40X(OSQa{P&X1R@#sSiL_CQG)r;KP9|7dKs88+Ondc6tD^%=6wj?$C9^(}?arCYXTCssF*{Ga}7_6{9@5&C0=jH?773*DUb<8!f)SQeuI!O-$9lrN!%UW3|NPh(7Ehl6VPzn*#?mp@u+%YF<V%uOqiCjJ1lX=+<KnVh^aWg&tlMqJ%%b<?4q5mXg)wF9x&eBwm?xzBX59_OWS{ywoF%>#IF|KtdCB-m%kir3-MoTr_kB)<x=ODyQ1iyNo8v(FO3-3S?Owt+U{eej)<gYu4Al%y;^0RLGi9OI+<h_X!$sn}9<+Zg(5c;-h^$h|3*FDk-f^JDvIWmP8v+|_lWef0z=IUYNWR7FI8*{E<zg&myB93%isR)eA?o*tCouQ&@Es=)YBnxm?7{*qu1^@)<X3puh88bvr9MsFqVTD$C$Y*vR=qtp_A`z|6V?GkF*8UN?-wRz`Skov|%T`MB0a)HN<?jh4RczWTw=adj{>G=#>J)ap8HR%{L@mJ>uZR^uGfXwu1|egCd1j6M0G|-gx#&=`x9j0@oDtdb45TDyqg8FK>wPKvOoNhfjdF_${g;$bU1mESJJ8JWvsg7q%Gbz*E`X#^zTh$e!^g@jB&W3`E3{*?#R$}J#QpI;cC&gbExu00-^@5k2ng4Axa`Xl%fMm_YSWHDT!kLfFN2yFSpfvlQQ{BOBT(*Ll!>^Xar9iI;dNk|r{q%%5!}c`{)SgF=WY$K4{`lZ(E<yeQc&lF2Z31WvY%t9#KUZ|3`gR*LTY>r+<EA8Cf7|S$dJl4l@Y)pK;)QhWPH&!;wY*i0u0wEd}Rketm{bJwAFkHYpAV$N%pJnH&8(h^k=zUyo2-#5;_CN5^Pm+MV|di42{I2-ukg%Aq3OJc0?tw>$#!0@&YRD4-9&ft$jIFscGMSRF_@+!)W|myFmx%edkc+z$SO;C%!%mj!!9(-9r#xCM>6F=zS!_{JNtTbC`570nC~fsM7E^mtRnp=kcrQ=t3Do-cvMdNPw<)gy;sdF8r^!M1G)%YP_%^*qFrLOh>bs;NmsS#s$3~sCU(0*a!HY4NrsPx|k9MVI|OmYnH9(>?+&upmTzzCQ<Nqo&q`r<k#7ilo1p;jAravwC4A!E0AayeCc^8Vh9?9kvUo3fn|}ACsGs;(rklpc1VDQ>M0GwsJP%X@)6Y<G6T(9+;GVzxm~H`Lqo3iq=C;Btenn_{uMJ2<O|6PNL&2M2#z#_52OSi0Ow&9&!OU`gUms0R*~Pr-AqWwnv^qgQ7eg^h?iN;XR_$AMW3mvH@+Ix3~^wynebN04aeQ6D5}wBg3oYYz2x%CPl<|qyBTx2wienwnV=j8y0Zv2zCoIb&r>Gf8*0{Hwp1O31uvq!AB2e-o<j7>#7KqH+y;R4gZdzNslr=675>Ep#x*BgGHj^=fIqT>vh?PP94P>5g6D@EUIKu6T=93%sb|e@vLtK`!18hI-zw80j4xtDvWX<m*R%pY8a7hINywO|;UaEGJq_J*$)P=b1Ab^nejY<mCam6`!W(3a)vZYtxs#of?sHemq;5H;ThC}6Tkx8Z!{PRf`#~n^iN3db>RA<2&vSYlW>^Ll%T~SqGf1$Rg1To+Ko5bleVd=O;TI5viRB^AO+jPnEuE3gO|t1=AcqN1N2B|Wv5-J{_BSw82XUp`>2cF|YN3bOvJ44vMP@Zj(KOZsff&6^X?1UwZRhZQ?YcssK;%=ze5MMt1%K^ZA3jfG#_0|cjZyEw5~wuA<PN>qib;tHyPf7h{@e9W>2EG**EI1r5l6k?gAsk1o9I4tcUn<z-^u@gifKPN6&4D*)mAa34aX+OgpsG{t;NZFn5Fv4tAZh!<^#7>n{>Sm5U}J%IpW1ft{34mB;ku?s;^+jEcJg=6;FqIUK7j}K|{jT$be6gaAI4=AOczCs@blz$}dHSH^nd^{;f33fbcbkqvrNJlywqf43lG@J1~+8t1OY$sXj&uP{})Xzz+lhxlBm^ZD-5SV63;~(Y#i@LU>A{@79@!6b(LPdP&<u3s4YX6tR>!Dnn#_%Y-fPzZ}JVSH^7L!jgc0yyp)L!0%D7JS#J8`l47r=Naq56CIY__yvCiTl*YG<WhWnPVS`es$|k57-WedhA9RvAVMI4gF&xD*f_uTWA|)>5g~EqqHd3pqNz1+tm$h~sgO_?2omiA%x-Uis%9h{p%4KK3KkR)xh3rXHxq{$uv!Ef(n2>l?a#&);FBv#Ko0=jZBKK9R-)OV18THr4ppH6Rtv?X7d12s_1*<Y)}f%!S*urZL;u*aS?P7$p(}&IWx+3V3;1Nw*-Z)Xb5BKTsRVdXm_wZu8hsh6V~eySA)M<nbdceQeDiEBhHE=1tOggisTb^|&c!uXgVj>|@eu>F%cwKHu~h_|aLgE6jyb8fNLKE!9Q{EW-LN@IV<1oUS#;V8+*7spq=_70;AwBKyJ}`Bf)s|xZs~v6;&}sF5WW4x*{}*KKmHLw_T}YPj9ww3-pupm3`Zk9l4wc1xt^uSw6XKhO95@|gKmUIi#aoLpzxvYuqsf=TQU=H5=Za^XHwWfR24iS<5ZP=C<&XlPNdXPO0TrMY}Ryq4rztlG<CS|(c{HMHY7BS%ZpC5LQ51%wbcqF%R+FT30Ea4?L%USXL$rpxnQ-+`>ce?Qh)@&OM%_HEym<|AUdPt5|#>-4H94V+(Is628Yu80fds~K6Ud@l^s(Z1o0>57(G~fEo4zG5OR<@fw>4BOB|rKNwWt`<Z-Y67|gRih-Mf=K8+-VWe!w5iZbH_fYw)lQ7GGgnz!zur=YrgD#LHa{=;e!8$;l2D@r{_f`}kb-rog5diLWTRztpqq%PWu>X7_3pL(gthKf(j5xc}e=We@E2LJCNiN5xhdGR|?Vnw1NgxxgKTHu?+os+NXU)cg1arvPfGFaGDoqq(#DdyNq%e)JtUMI=o#;oeR_SHq{Q0}JNd(|$kgx@P_pqFo_{_oQNUh~*j$w-WL8YBT37h;<e;+oDz9^_)7nYe&HE7r;bjuxx&(YZAQ?95Gs>v%C~MiAB4qz&Ew?}8B)Q_*X{i>7a%4|C6wRo4H5YtXz7hAWTpX&vTBoTUN(Y6hN_Nc`!|Mk)BLaz0&u_?V2a2jF4Bamx=Enr;cjYVj`fv46O*5AzSf;#?k~R*$>e{gIa$^bI-yM}vl~17xLK?C(pJmUs|>!~3mz(}4Ky2~m7%3l|-7)LVYA@W^C+YNxaexJ^Hm;$(yhG6$ZI*)Zb%p&t?Ki-A%$;OTrcncJ+IVBY>AjDZxD_DPW$=GS!~!h7mI1JukQ%4^)<$qMUB;&a41IHQoBuJkH%gw>|bnvjEb^D*%d67gzxagQWvK(n)}m<taFp@a)UL@I&kvW-B;I+&d|caHROyzF7dEVEJcpS4<5NZ(?MaQlbnM5wf6+rgCQ%#j*=qkohc#`lO=K`sT!mRy}w;iR(@n9M#e@%c}F4=1adi&~ukv{;hf3j_YISiJD>Co$4t<Yh2sO@&kX*Ej(WB_Qv0Yu6Gg!J4m%h)q%_Diz3Hz)22VS5&MWmVnl?C<`C)fUfLZY(trdf?J8Dvla(Si&3Oa?`+Z1klJbXnc;`<1cP@~jOUxQx8UxMT94Tp$H#NRhUECjAOhj-G&V(3YZOUjiDjl{Z;FmFJ|mrfleq|6;j%o*`vv}&j7Bmta*ZqJS`EWJCJG8eTJ|7i0T#dKH;{C~Yvmg@plYu(bQ!=hbx^rU<_$ZJ4$TRyB-2G|1+s*tkMlsGu5x%O?@~BIa!bsVEES$di*4U{=jp`zDww`42nn_L$yWlCGLe<frQF7)a!Dw~FOzAz4~_(r{+vA6fKwHN8CLe}JoKE4?A-~^A2Rk6afRe^PIpu%1=1D%tKo`u)H<4StFflpcmK8>SVd5yrBW6GL?xXN^fZ7(M94Ddt7{B)g~`r)_V`mZnCaZ5&hGkRd;N-rie}?Kw(7gCT2;a5n`i6{3GS{c)ldBruC=6%m?e?qALP^CW-PmIzNv>^jb&D92dZ~&&1tZ1du<!e^Hs2%!NMxLl%@bhtB9mHtUO)qlqlA2FuFo1-Ob}rXeK>{O`wYUO|8Ij6W_i0Sl|)$ffFSiMgIs8=5Ko`u3p<(CY}^_T7z?zTsf>V%W7x`40ngrSlG(^kpv)zdC+`eJeh`lb{W;<G^%s(5aFRx94uS<yzg8|S@%>AKJaF}VzCd57oZD)qXV{fxzxUGVCF^`Zf`dOc})o8<)3JLPz-<7mU_Yp{cO^RPNhynk^Gex!45<dFSqCFJ7ViGlRA1~qPjX>+k(Kc(yW`Ey3G3d>G%h=nDq=l87LE{NQk9ny%7u4Z56fNgB4uJwA(F1X}`NuC!VIdbZI!;+IjjkbrKe542f!S0cwT316dR4r1+<mUX<Hz6fm3m+^>{009sW$y!k)VL7*sUb_=g>f48O;=h1-P<yLF<fmp$a4;`}nxjiQSnFU;p#G#MTB0KF&+w6626@X8}+&7|0T<8|KINuC$H4m=@Y`T2qd>0))CV>TUQ}x<Fu<Y|Dz$-nLnXkLo>$wBss_8b_@qmyplGVtQCw%<Mwv<V5EM+C}dDk_cxAzffAJ-s3D72Pk>*OavlSgDV+>;^atE44(7U4z=@7P8Uyu`yOoo<6Q29OYp`wwHPimodB*;As1;emz$pJ9?is$M_Y8vpC==~*Iwd_7-<F4W`qoWrqmsU{4@gy9)+kpC!D$#Wj-5C%n0@V??9j9Go?Dm2S+Kk&WXipgVTH`H{W?yK}f0;9V(e4a=MRTC?Mol;kjId152JR!WCe9kbr>+EXi=FuX2FFx<$xiH5Psjo}r!}Gd$XTMpqyAG&F(+bqd>I4YPCVvi*+h}be^&woW6)7i<*-MMCc#75xZv?t5=(jh69Q<8icqvnB5}<YGw$6aco(}=;$1GK8mEw_XbQS?B8ry?M%8aV3i|w=~vNrc^&8?o@0T0En!2F@}p?3WngnwKglB55<uFSQqLr^Oq!I9`JUXa%FN3(1Bz;=nIh&mLIA;)k0L_Ua7xRlMS+$0$!oEWa$lGbk))s97eyQ&AWS@OgfwoWf@fIffNPns>M_7{~lV|WW~7(pOsnrg*qS31i7)8vGJxTw%DdS|bqN}D#+HkB<SQ}3F(Mru%X^}D<wv0I!{l^3`|B7yOiNs@_i9u@_$G~mX(qX$zAiJdJM@<n8Dx8sPl%1+_7#h$wF6@vmp0Ndfmo8QQYV5<Tw!7}zlQpb2<)?Hk~Z^Gr>IAJN9MU8l1`NWaol(PGN8c?Ux?`bux&8;$`<q6ykYi!jUNxucgaYAYg-9yN5I?#Jy1J!doy2Hj{%33+=%1^8VIrg9x%eTsH0#IAa;Wf&Al`z@zn%*S@K3KFMaTbFQXa!8k#yObKf=LFI6L|Q1y)^B*Bc@*zaWWcy-U^}Ippt+sCwhC(;4Qa`6aCKTIwSoGh4AoyI=~}@i6M1Ufz&9{RRzQ^iN{d}#|O+*1!+o)Dm0{lOP7AN<>JX+)=Hlg20Y5<k;GoBLa9U<K@}n8A9`DnhgW{*hSR&PFk?ktZcMh~;`J7hGlr&*!#;FQh@;KQHE`9QD?SB6Xb${VD?C`}E)lP(O}3)~w;fo!M-`0iU+S5N&DzPoE;@oXAd7sh8a*-K@0>UtZf#Had9lP{quS6X6eT%8K<T0Ks}y|Lb}s#iU0`>HmqgQK0{kk}PW@Tnsh0%)026*^y-1}sk>?&#p-C%u75|tICiW_D@fFm|ClgzpWNT4V-uN7nmmVPxnk9C<VX~HoZxG=Uei_BYc{lrthzW!j9^*KfZ;-&bNxD+VSgvr2=|>y%)7q96ia$yO<RyqT7~QW)I1h1G;Us38wf)psT@wC?IEtT~B2YFT3x+Gw_4d^NLI`YmU+jI%+FTmN{oQB8kYM~n7%d6Fmto7^2Mcrb-7!<5i$mA6ZmFR_8|Q@XaiN`y8Id;!=aQAzpgF=JbL5^+2<d4(jC&!hjs;y9%fTQZ7CI>NZ9q)^__J___~e=4oShFpwR#QKx@Cg<NW(hGFtoFV!+=KJsu72JEJ+RTY^##NXi9>A3C56S65!a<?g6PcQj)0oV}V+JVD^hqhefxXm1rgYT4>uW(OfV!aGYPRlLvh2joAIU9)wwa{VKC8ph}Cp9GMistwf_f9aV?{n?vbl0fc(L<n2uJWNpwVbLA4k1(#U{;C_7gs;Nq<2<#z}eopIvdTF=f^Fcpo<XMe0`@Gf5F!DA&2)AGLR~+$lUzH?~E+T!NHQWjFLx-`x8IP3i@ZL#cErh7u`O>~q<G*!K5kpACB2A0MGoU0maoK@JH5C%a%m;HP@U6sp)>wv1!!Dopf!YX`7c%r1Z<?)bX*n~H18;ds?gk;;OTpr5TJZQC;h@5^&J%qd?1_yD&qEY0cU^M2ys=zs(oY2_1O^q0pzCLvh4!NQj|*r)vKTp5ks8zC-nVhIoO^q<JkDVDdjofOz=%Ww9z38H&?8#<bj2N%6`qf~vrO{i9JS`VcD|#H&iCG7)D~-<-yD-(S?sb(?4A8eXvZ+3U}o{b(Xh`cp*;`j8Kp99Cu;QCRFY|XH@`<^Mg%g55j39fj1TubpA+mWB}Sl!FoJ+exTjh%g%iKJR9P_Qi>7P_pw`T>iG~$rVvSMM-qk_21{=MXhF>And{_P*Osn!nxO~(p<{C#+X&Y+7%*};EGbon-KOlyhCZGp)<17fJ!0ehv=%@gU%Iv~VFwt4Xj!gX;0}slY8mD^f^S9fZUvk2REzJk%ch3R17u5%(Aw~WQ-IE)wu{T{gcu|bn153Ke*P-rQU&C+B-BI_%x95}L;Y!<>XGsSxjnt*uaaY35O5<)jm+;V#GJh@(iiM<Z(iuFUkey{#^egM52W-6#jq_n9SRU9qXyK?|TbYohx4GCi*=+>RF&W5~nR9cjUA3o#T9nb=*PT>Fj`k(IM;r8ro$7F1MU++`Y=K1Ej-7J>+!1uY6)`~O_4@zUkOKcW?`~ZUVO?sOH6{GDXi5K5F?JI|!s7swjIZi|vB6p`FoXT^g303v$&Mko=)KopF{CC1V0OU;zJOp^4;&ug{A~ZWAiAeP_P&T76QH0MgrUAdo%1D^ot;0fpwuV7xvt9Fr(4eej^=*`wT|<SG{Uy{yiXSyzg|ObX%08%{k|s-n(^4-x+ipvXx}DeyQnJ91S42u>52+GL6U==%iHbPHP2d;W0;q;PID3EQyAN$N~|dvj8gI()GqZC{f;s*Zr`nq6jIx1)gZ@Ie@gx@db%z<)3@j~4;cvj3dAUPb9xqxij-385QM11Wohrf|4b~hffT;lByz3#Gv1139V5*%FgKpPPPcV(#@S@~@AbZj4CwXj`w^)TO^yVTKdrm!K=Vr!Z)Dglen&DDT9d;rXW$X<>OVZ{T}4@({I}OmBsLHcb~xk7;}tAF-z0+U2>oX{BbUmv;9YXDNBkCvm#|iQauJPqk*BlQIYa$k0(!5?kTYEfo*M*z-Lxsvbv-pI7F{VIaK*Uc**1_c2k<s>2RMM7OT0Y8{`6@0Q6K`pk@k{R-|Y{D>5N)%h^KJQH%`H2t-5kUbKvP_T9B)UW{zK4mV}raxc+s@CGE2v$3#1B+mVUL8ek)=l0Hd%z|qqQW^$B5!s&!qfHUQwl*7!SsON5)H3jDEMfcG{hNUD=KylVt?b{C#Ucv30?)5NpaEsALR894IuKGz-3zq5??E^RN8=Sn#Bu4Bnr?gWyzwRd}k%Vxao=e)|?8^`t(Uw`I)6YX=)-%sT)*s;8=luS5emwn>{f~!{<I#kr?aHleW#n2959fwA$}b5)#SLq-i9f9zB4KbDs4NBQF@-kJGA0Ed<jA;_RV8*%`8f<#01F0M56`(ff0ui!;vq8?PgccNOeSvw)QASoG&+|XXOHiMle3LBNO9XwtM+}|qL7}bb>oZi68aFVTk9K!>bP-xXpgH7*S)3{aYVBl=(NHs%-N08DL&-&rDA<eh|C87(V4^G4#L!TGX4&+26?P4-*r?Jj!+`Q5qes@cQ{z_6mip(4N&5u8<3a{yew25W7f1u3VDKl>=7%)2TH*YK}P~bz82CZ^fZ%oUlZ3gMSmgiprZQDnA2Vxh%#s`OBlLGJyjMXvL>v-S~Dv~H@_6T69v)`<;mYg3@}4^3#g66RqBS|M+4?es^#B0`0i<-N4tk0jv9sM`7Bxapyn&I9~8B;swrzf8K$d;%QUD+WgSc$MhI{zV?PvwjX;#}%GvNfp+w6qA!mwoQUuLd%?I}U7q>`LfH^$iXS~EdoK|2`(E0l44lzi|(U?mqj29u$9p6Rw2Xq=KG%P*gYsn=bX^N`^CK1g#8N9&A%wF2Y=G$o~JJ>*+LDx0sSk6^OLZnp0E2`@_(}qbE`ULKGS0wZR*s$R3X=u;+r_01#!__G&|5L{z085<)SY4Q{ng&70y1l#3j=Lb6)C6BaPE{j%!2#wqA&&x;X63YKWVBjVxDau|XW_s|yL8#KfYnaHtHLC!7du9A3qdUb?eHCaY8~yVw>7dev4~qzX%O#xd;EYO;h^kPpxD;alE$H6|0m0X{WS$OZqtS&AP|{IFa+>_*DV_Wmq+mwF3-Y`rHui!YD2U+8^ms^Fqpe17y@HsanckPEJ(<azJ7C03iKg3dz|`(Z&Pv;Xc><JJ;>jOA**iD*KKu`LbgtOUZDWQj#OZt`cr?3)qYhY3o<MU?}(K=C8ACnbj9rQatZY_&F#NTq~>FwERurooZjQ!GPrOV!8@8&JQpujXei#OHNM`NI=P>BNKh<lxkWnBHOqQaQ0{~shkmRW|If{XBIg;JCC|*Onx+VOrvl;WC;xc!>yC2{CwwQN+x`646R<^4_{x{p*=871Bf)sWVknS!;G}!H-mLCiUT|`aZE>!8YxEp_-C5qn2}<n%Z>$t|Om6~NU!tKK&c2=;_|kym#HqMgqaAUKGzmQ;|CY0Oe_fsL2o}Pbg#B2PHOtG3n4YMlmwbYprTLhZIz7g3zvW2>Wggg?#uG^FjO&wTwGXX#%^_WP)q_$)v?+!YJjUE0gX4kw@LG}0X7k0_w%Ml`1Xpl2l~-n82N+C|1(lRxMuznxiX0gEdHARxWXQqm1Ml{m$~LL6=B#G8zPJ<U1%$n0@S=99%}{YwOkEVsR9fXy)20ZIaT0__t3=J}s*AkZtzgBba(ue6C9~Qwbkr524>q>W$^<M5liPHPF_9yGu2Syt%vT_pA3?GsDxWxLr{mC*vF!iylsxaef9ah6&D6_#Y8PPq8-7n?M3s6Y_;O(qZVDA#6T+m1>24z{4viNer{c$;3DhEo7r);u`p%z<CgsZ$;qo=6X0;>MyfUEcf^khE0ILcv!v6062wF7ysisdm&qrZ&42fuD&~5YACP&p8oIjgw4<p0UeQ0k$TE;IFx39SLCmAAs`kct%n1KIX48<a>G(1L@==57InX@N2Kf^cn_Mu~&QAXmxq>TU=*4c_;NTWvo7QXqC_Hv=p|8R>m4koH0RJ!f0pu%Y3o;pb0N+qdsvoe$S{q3B4zO>M&_D7`&|0%u;0Zvbx71MUoR8{$a5SIx_HBFcYjGvFOaw+SOb&(@<+;(m~jbl!?NmO5TM7vz+N;Q<D>6k}O@0@+~QWU+~giNfs(4eY0YVrO4VNw&lL6n23#)lFqZF-1C^Go)a5Okyy06-LmF3B>CGD$dM%^5~*ZahVcM+*`=-_PA8-n@&;Qmm<Jg@}C)O^kYp?dStuf`^caNCT6Hi~1Si@hb32gjc*9|LRuzEn;Cbgr1ognER!nXLs+3h~uTE%AXKR&EZu)O1IGqc+48%uDeo&rrePWCvO}qaxnRXk2D;oS)zu(EmV0c%lxSckNk=b6X3`cNsVMmwZ%^|H5=$LeUN4H%pxXd?zwhl;{!oSZ5*+7oOOWH@V1V~^K{z*fBXV8Kvp?w+gMR@gs5uiD5V~%W)DG?IC8<EX&IpwGll3oB&G-VKOvqq<`$Vqqh(9<mM22E4ecQdwKa4!NCKcTq*bpYV#D$>$il+MC~#q@nR4lWsqUfL44_U;oe_*SpDzlYUpS&44)HY~`J0b%mm?E8q<V2q%nkNptW)-HqkP^oY2f2EFw0mtcYAEPe3cTI<Ob+6xt6_*gT)vVlgm?hvSm%m)_VC&^s#wf9L`tO3$;sKq;{-{8m-~pbbR#2k)1(z6AF0gC5gq)$Rl~sur_4+n9q<0#H!w`x@-e9j~m#8@xV6!n3p;*v8%9Z)kD&sBfV5y)!piCiN8w;9r&!Kibl7Ve;fBM9UuJ$9@Z~HfNOtuW=V5iPa+n>=L$!WO&oB?G$~SrqI@U*Fu(Q>1Xf$voo*Md3fnqj_uB^V1%1JRGqN6BPz!{A;Y3-|vPdgu>p-dVor+2}i-AQhi6b&*u{;&G4Hp;*nOsva)>+IUo&-VX|E|vTkuaj?@f<Oy;EZZ38vJnBOp;_a@y9uJ#0)E>rDw%Q*4vt*XwjSQuh?tP(k^3a=Ikf+NrP7Fs01Yt^(SdAThAcjtS~>i;tKaIA72jle3rW_jbRF?v{>Uwo&b*bepjow{ndk8c(wc?IITWTw1{dCBI$R2pbS~qMxzMfiRLEIsOx>^H0&5o#enVbV-t9Un8Q0d2r_Q`e+fbM^r0$aftRrdq){(p8s%zjqdnR2&|CqDj1{yxDcMQ3BloO(;m&92^dqGFA%Xmt0knOHm6<+?w-xESa~xLpy$r2d9As50ou;|OpaZp?HEF4jSu8BAp(~}Gpvb6>Yrvzj<!81N#;Z?_^5nL#+a=fl(k~@iYd1HL@sCflSV_pNFI`K$^~H5K3_C40?jMrr-!oO<a4YXl>#?QrS=oqV6!8$ZOjf9#kGH7_UA7Gg3Ippi0RwK9KsCS4#_IX%p&4P>Lhx-pf?|U?n6G(*3A57DG!cT>X3JDKdHg$Ep-sXsxjmwHMUR4O9xJxxHq?;q&23vh1#AI~C<S0ij$@h&o7V1(k4*b&ajFlhnA@}Nv%1vS6S88ZN&#A^4iESPH6SEfb~!_Cx|XN|SmhhPcziK%Y@HX+jaC8#T$aDX9A(CD1HP(AeF>$YGbxH|TjWrmgFu!%umT5x5zw0jK41~Gs|pQ%Rl{VYX1H1^$&ty~3mcPE!OB|dJt(35rUkA>+ZGvMi=sd$out&|74L{lGSAQMe%_vWmO@#Ajmy447Fs*)At$EBkpp@Sb5;n$Ue`FIi2_uXO(mwNh|%SIC9oQv;N)pIm<tN)JVIV}i_FfW$Bu1F`Wp&^E9Kw({tO@y0}0rt>`r9(?w2v<!am&!uy$<rh_rjyt6OsHD7t)2;Mx%6_9a0V833)l1iWYj+VXQMk3`PjL_<Yg7q!i{aAN39d>5B-JWYN^ykM2;+%td<!_Xc;Amr+Fs_@Fj>L3>RTw`?#I(AVambkZncm7AzX0oOw_<It#=}DH#j!C<#=d8)?ZmP+?2qMS_`xD<7uMDma0!5e(7m|%ySew1`o6?vA9Z}krUR)6(?|ORqbRGIUukZ~xl7?En;FVYBv>qcG0lkZP8o0OjI!8XX>M;`c3JIr8l|ne9;-Ja!8?~?LoRytu1q;i@WIDZtKx>3)6A}I~zh+>4=L3-YoZpEXLWkslwSB)M^R^02q))P9hls%9Z%q0bE4Zk*vTmri`rOItm)%C<v87(ikWfPt_7qK+YAS)HE&l9D8*HC7OtBim)VY;(;;Ck!Vbyl3<m7$R0gmP-knC$A5b&Wor*>{yX<Cz2*e@OX<bcC&us`KCJEQayFC2*PWPf)1@I1;cpN0wR9$Dm8F0I~}&|0xLJ5tVs0wDG=IMix!-d8EGt7h3J84(YB;DTE_`5}I?&Upkz{)Z8w<-Z`nItw3el@wN%MZz@fEkbyWtzcff+=T|WpHl)6r54Ih&}{n*xc&;VdHvXV!jDv{VFi?`3jU7<)ia9Zv>~S<r}2_R4nzfjI8I|LNBn2!9PK)_xTniOuFBs<{_~n(K#nRwVcY29ryjlM%-|<({0<w$7Ln;bTIHE_;>}lPQtNQV&HsZ9Y1lOt5g3&?NQ{8PCdvoQ`&YBw5VNRbm5aH(@p&7e8Z6*EkRlH^Pmg38E{XNzm|LEt$$mL4W6IS+6Q&^FGA};`%ibuI8Z#N|hCY0lpYXS16GfxYl3lYm!*QHc88tsnh2A?utED}dwqV~jLrkm^EW=qYTq#2ZUpC7@5v|WSv$u<jSgE4uPv4tnRj9!y<Io`28$(TM;9Rm~28#HIl|nSm91X&TcU_YGL9>^<ZsO?6E9Md9;!KrEgZ=@lU=S>Ud<G`gOX4zF{ox87{9pLKH~#n&zl{AcTGMkpJ)|TV75VlojH1#BbaR*8;5-yAHf}ixO750&uGYj83AEme`b6~dH4{Zp-htTK9x}2zBr?IL>rmCYT98g^vZo3&J3lo!lmh>nh)RU8ftFHGT0b%ml<vp&52=?DMVYuHYZ(+<K~j6!aPdZdGJ2dajkMbch`qH~`&WDxLDvOk(~=2^4<WU6bYbg`!h%mC4~ADT8nZy{;EY9EQK&?Fu#QS?=IXG83YGa}a^xqzrE`We0{2mw3g&pvXO8f2XPZ|NE#1}KsyRCl326N7xqS#0Kd*H>z|)lF!y<8a5F&e)v|)~A*$&A$@Z2!-HsaZvBli+8)!Xot0a9k=pp>3kRS`H~`zh<fbVd738DFsPg-xElx8{tSOI<h?mTNNr2R&r6(_=bfNm$Spq^ScT<_fl?p0<8Mn(C44;8^Z<p>@|>Bq$89`*tPOv+>-R+fi(wgs_3PlzM4P4U!-PVs=)yiXlrsMl^<+)3Mq?3JEn3Vl;1^jM(4dxncy7R0UR?d>|4F)&gmK6acz@;PjV5=T(nHNk59!fsNt1nj2t66E|Xjnz13v_yUha{0w`OSXBw3VTnwRg!FI&=IH0~o8bq7(U7$0Sp0aKOgWGC?8+ZRX$1bPnV{TM-dbObX-qHFGp;>KJMm=g>5NJ2U$n{XnWtUQlFjFryCu=XAW+1OVDHxsH*nTLRzucG<dRXLEsikvr1F6P$KJyGCZ1!g96CK6Kmpm+k^8H~DJ)RKJ3~$xCbubTiSG%W3`*uk&NRQ_L|o&i@9hSc<}kpgG$Cn+i5pOYAE)-<<;cR@ZuYg)TbYG{qif}Y+!E_$+6iADu|a3{dr;BA67Kka<&`X7Vp8ux^~in6{sKr|(%SVLilQIg;Jb-+PED+VW~uJcJ##}Y?+_5kVncGP2~Pc{MpOc=@(6tT4x!l`8$ZIcvE%ZhP+Yy(tU(=tYpBx;TnHqT0cIHcH3Uj>+#!M_u)w5u&w*IV2Y4M`!}hL2&UYn#!$<TL&h7;~odas=^eIH}OoliIERsb72|1YYb>N?tIF&_arhZXZQ{WZ&gK43^)4b6cfw2Zm>Uxh>{{u>6UAd)9G9_s#xhba}1;gU-VJjMk0*C^Q0^ZIMqd*C-$a@OE#Nj0JSY&c#(IqyC#CIt<$|%A3DHH$9F9|c~-sP@{<T-onk1%#g{Njd|?lDFgFPARz<Uwzikqo0`l6Xlbn8%n+Fz(0>LW<;HgqZZmeZ`;1_$ZP1lFuR>`SOm>5K4b{k9a1ri6m?A$w#JS@cn%RW)h478{h<cPR19z`N8Lh&}AlxnUpXELKr7dN=#;qN$9YnyEw^YCL7rKoiBb5i%|k266|Ay&yh?{B!nNKNGLPt|Kz{>4P}!<N{#dLDS?vBo^vb79P-pu$TEp?U@~As(wtO%;?|NwunKoK(ua)1(oRVw<V#{zr6$JIf084X%UGi<Z5Ktw=1M8vsIehS2D{jrTIhbc*WO*!QrIqN=FUtd1444p#R3-Fg@atohK>HQKnH<QF~J0FCZ>~`RyV56il&x~>YW5tNhm=`oQRcLXw5-Ia7-61|HejTsrQ_qih2d{UgeLVXqTT66dJ9{KF`gCg`6A6vZtxCnO%!ji_0`AHMs{sR57Mq?$(IeG8C=RYs&%QVBp|b)#c5Ike~ozMuw{}tOactkP3f};c^g6eUPRUX}1GFeo6|VtJK6g-Lh@@C`l`U$Q${m#?;tJN{pjv1QDoU!CgE9-I)i-&hMsiX}EgXX}Zje3O0knMJ<oZIPQc1IuaF{N=aGXR=O5T<A@@b-eM~+DY1nw&gmq5xY(V1%AhdqPEdMuKH(;$3DN{NG2684oKT?xXNLBInh<j7+CeetAQtJvr&vVHMUtvo)eTiK#NJ=g?ATE3x@iwf*=+^AUsEZmOtKWK9x-TJ_>L%P?y7{zfuo0sMA}ruH(?PG*|hlgl@Vhr2`@*r=*}TU1&6pRi7|I{3$7bxF&qZI%XqzaDCK9+Sc^5*ok}5e-X^L@RjL$RjwjMpE2=iUt))~)tF&35*a2~>YF&NYy`>w=(w7c8@9UjX)MZtgPNY@k&E0#kG0a_sYGYND6~Sgb7#H~3ilcHHZ91*i@}g05XVj=oVyH4$Q@<>Z&Be181htB>U*m4gvLvMaRDF$Obs<5Te$)6D7Z6nsOVwRa?K3wXjsp&jR#!PBbTlh<kc}BBh}zG7Na`OMmPLU$95=y(1wsXdh6)M|&f6Ql^XL~Byj*v5-4Wc|F_;j5qa3S-Ksy_7$L`?NFa$(=;50sLmo7;NqsaC9sftxTf9IMGRC#TTAER3^l(%%44E5{xUhH~WsiG^@q$s;FhESD8NJx`o7fbk{^MfoMCXdnGClYiz4wL7H$9@_q2-`t4l77U&e|<`l6q|Kh(nyLV$>WJMAM-;(gbp>O8F5$&g(9Ix?$OGno7JjgcQr$O&Ks-X)m)pD9MJ_MXj$-ShNJps<q)}wu2Rx&S140@hhS0_8C79se)yb9cNKRo@w*f{06^l1yW*nwGMq}wZt&#A*Yt2EBx=)Ov!Q0hF-mSCnt<5iD$Kc<cg`8XfiZD#kHeV&qakAej)Dw>O@u<3luZo4^*kW}3BG$MF3L2Z0E0p$GLfuuF6IV>TIwEg*q5su+-5UdWipYw=(eSSXc$Zel*baagALJ8mbEUIZc{qzVOIZhzp$UJ*;F6>U?^BrOw$ZK>>)??$nX01q|BhO&W|zd#TOy$ZpwRPmzb0k`Op2bILR`W#LF9A!ijv(9VWpZ<B5C@?uxFXvMpr4dzen3a4%0;kf<Bs!>EeGU6z;PX}L>SGepRTFMiEpC}`KS;9W=6C6ezqc7{SfFLGn2(~0i!gLI<Dsj|PLgK}_^#ovj8tiha7WHD&F2CEgT5>C=TY_r*Tlph0WT<+^~zy4i9husbN-RrN!Ji=~F!t22YulVmhC@+V8HP$S(+MpIN)D?CAy0bJ5bDaoTbxiA{zQ3?V`T0nd>yI@A2=6s-w?|0Tzaw|NK4Kf;KdBRUK=Qx`7@#i^WlmbmN*bvH$3Z9Ji01yP0~#<*5kyoXriscxIw=KBWqx!PJ|<NjRcd`ys+pOUHf!2RU#MbD1`h<+80JSsDTx#zAgu;0u>0_Up+KS@DBBFRZKc6SyGomkB3Ge2oDL6XMisAAT1EeX7Q&338O@rmb6FP4yhv2%gKCP5il;MKk5Wj?jp;%a=EP_kUudscubQs2)ik=kJtai2I6CDm+v@0ei!#0oM$A9P*P{5|e7(A6;060xY8ZRpkzweV8uzdfghx&OP#`ny2R_mP8t!31giF)Uhx%x&`bA$M_Pj3+qZ9+Fva)%1wcr6mr~Lh#zFhXcJj0ETrRW|XE`0e~*{2yBl&PG*X<q7UCaejPj)7Wm$Jj<tR7aoP0|pc$BXKyK&4%K_;rz?Rnu6IW`n_RWpvemOuKjY+`Rb7RgTRI)z>!~i=9BsNe&Xyh&_`96TM%L2M8jyhbT65~IE$M9?o;xL{jIQKW?^AbwdY`_LKkc|h6(A4wM@K+dsqw*DU!+OJRY|oLVG-_nR9bw)%`t>N4iKf^i}git54<JnVr?mmE_qCwk%qOIcJgKLeO<~o3e=B3m6ePPm++(Cs#@sB?LoN`f2llgK=3N3%Q*~bzw&BqnB1$nzra733}5^w_`i33w3D{sv#-$z(G8iVE;L6-RGACPQBNQeYwJo&)qUY_RxC=ze45|%|zGliP(3t8R>b?$U4{!3Z&eJO$d^GAd#yL8Dp6xf%@!7P`N%BKRWz>O^GZaTKmx<GxMy?1c>ReJi&rk_)roC8@7bdH<K;-dQ!&t4cL3h<u57!E^b*F`eMwW<nfE|L(&H=OMRlf4bPwak0x#QP=;s?(fR=uWnUqd^R?L<G2#>kT(5jrc{8oGx8qp;3*Cy(!c?60u!=hAbRL+qBz#)uv(VZ{gMz>UwF#0ub^z-SvU(q*dz0|YPV-U=BaR{tXDb{Ihaoa?p;7#kC{#KK1cpJV(0PciwWl=%Bf{8NJivDi*}*-)i!WET#<4glW3%~;wA}n1_fDs?QEhBU>Qsa3z+ANc>Rqsj5KU@+=zCzegyz&})WgPRWQ3*)7O>L>5U^7M6hOfO8s<i_X=V_n31J^LEQSa)BpXvB)Eyo61$LyAQL4&|er!(U?a9HEE{+X*N%p(K1TLWb4<Qip63N#fp$hBkO}YUVw7Iov(Jb08UkU#g|Lehc={v-}dB|3a^}vDkX?RJFD&K);J1VV>7)-Q?tV+C!GdT>PW6a%s)X<Z%s*tojn(yU%wQDq<XE&!vqOHZoYU`CnM~9O%q|;cdJFU^5wJ;z|lfW!!e^o83+y0|C1i*OgR~9Qa4g}<Zv0y+E+Ol9U>%XAiI-SMdYSu5zueALF#~0v2s|VfHnDh{=oBPK6HO$1%3w<@vhQyF#gJUB$jM*ott;O9eqx%C?fMZ9@HHIswiKvvg*)0M9f}jAiPyier6G_D3XfP7V(lAfdJ@g?6RmqOU$-;GzFoskR3o*h7GzJ&|0Rk9pk^l^QV1V84Hk@8b#<RWEa>n@y=i^klTat+$L;)jnu2N49_!50kZ4Qt;$n*RF*ES#1U{4`3?D5{H#^Fy*roU0|!T?bjl^iuK&@?<_Et(Z#7Y~SC?2mLzlH4V51I_Js@2#;kd2W>WGs&UToz^TuMTu6lh27bpWu){8q^L6W1FZJlfQ$nfb>C<u&JdnsTUI9MUxFOh0(u(2sEU=14|ScNPQfqSpj<Mz5Yw>XUR>pV_n;SH{5<@o3>JN&5E0n1NSVU&3ZFe(r2Kgd=jD-MAM4yWgb$G5jK})K(57L9Ld;p2k<fJx@v%7t>5}%|ox)gIz44B8-YQ%FmP&(scm=@zkD%HQ-dqH7MYdFkq4vB^I%&Avu~pF_f8<*o5v2e7;q`*NjZliM8sJcz43@uLodX*7phW;Yw0H{1R18^dN64vvMV<cr2&YJQ_z_);U0n)?#5UO_`3%?uh9639Z5S?63#Hqa0FmB(k|(WND_rzs)oqD8zQ-#&dn#?G_iOxH0J@!}mJ(yG&QX9BXt~w0oI{x77cx$C*)89`x88x0$=^6TMympazsvBLwi-HSN9JU!3#=*AJ^T;Jz&C89z>8mZRzRAw)o?~jGmLB)@@(m)0(+T$2EG8!*5r}ssJ6~O8Jmr1NNq0bwj2l<X>c~!G6`)M8S!IDt&@nGFw_^ne!L0oEMn?f$K~(4E!+8riFUzeSeI<MXCOnl{0XI?*tAH>cJ}8Mf7Os^HD@|8F}S1xt<sr7uoTrDiiz%~(H)VLy$DM<%KwZy2m%#-BuUbaG2*z43Bt|y7{frZ<Zb8!YzeBn1p0OyHp1Ilk$po;PCAhTSRhbc1oT^f<0*yf#S^ol+hmj!h`am^lLG=Ww_QMqIt<_8OyZj0mI5gu@N4~i!GQ-kS(V^UHi?fLp}@_*ISGinsABQMEVoLc{6%^uVJf|=4{tF(6ZY5^TiVxiI2WgeT4VuT<wk|SrAD035q5OFW=$t#unb8G(NFRJlbj*uiIG}#5`Ypqy$5Lg@3oTTDT-gELINj7jRyTcP$@09NQ>GQ%8VC79$i5;;v`xtOSwmQcl-Aspn69{bqCpc)MMEb*af-4{svPb8|PqqYs3tIXkBGV%KPhb*fERMX5oNjJb5Axc57aYe!=c13Ke?_nRuEO;r*Zobl?f@tnydyoYLW(pT>6+Xb;0?=|VT`zdQ79l*N7nR5rTQ6kksiTEFlgsy4^v36j>wDBKsKy2Z`XB!@&VnJSdUI%I0qxSbC^-oB29f^MsVdY-?Bv#ErNzCH{PO4zAWjh4dR$LqH~s}Hh3!O@*l?Gbn~N0|R3cw+kiR;7D0_PSPv6i!IGqDhe8#9M%i_Z>s%a5~Kj-mpqz#}j+pse8>&#rq*x@g`n?<uZ1fAzgroP~jf91+gYAxy2F)Iq5KPO;%#!Q}KH9geQ`MmT*W<>^_=hO$gN%y{UpEaU`dvz=p8XQ$3@tbG%tCOiz1938DAwP^fIUR6{qMNAYSVt;F_b927{vskL_-W>YnRe%7lo9f6GttDQt@yS)a$t6tdR(OE#@1lg()1`QQAF>&b8kyY==<3=R(a!?)HM1wrx-u8M&KEcJLud1~tID9El@d0nm1PFq-NUy30K!iHWKQ27f?w~`H2A2rbG*I`I(l!$V=FnX^wa{u9eU7{hVOGOeGGd*~?Qv)PCw1~DKyP~V@z=#+P}WH#ousx74A>?|xjugp>02i~e@d5PXGj7KUL@s}b)fi``few{6Qrl#qS<hyNT;HM?G9fKq0#uyzZ+PB<gTlp=fIfp0BAs(AGCvlC%+q(?j$#kR|a(_#XcWJ%9}$QwA?&Q+3o)#Z#hjgHMC^`209n2<;xL4QaB`X83Fjtv@+fIQmoZ39_}gG>sUdw-?wEz5S`*gVUrCGGccO{`IA2X*`((JtzHLl|D+1^0bL-UN1D$CHvZ`X=^%B1qP72ndQ5%}a-C@<toBy>Ba`GY_3;UNpudnYkYnfUVTq)?Z4Y4G@tF^}Z`j+0Av=RQ8?HGMx~8DGI8sRefXl9uZ;4u=n0XppPOx;N;QTd-acS{-=E1zGO5(*RYe0qo<tn&xch}Q9^}sqwyxOd8WP1&~sJYDy?NH2-<1Lx-GqDgjb`_Gu>SZKSO$GYe&H5r0-q7yEMS#+>1F~pmmWbXxFxW6saFVg>S)iUvrm0Dp^4~+LtQ8)>rFfDibdgBa|4<@Q5osQqL5-(JuY6^2G)hrd=ihg%U^;LS;X2dTI6SX=D7IT$)gB=II#2;a=J}w>USGv2jX=PIkga85WuYdq!dvA460<;4O)jtrZ;1qOYDdo}K+m@T6SRk1*f-z{YOFPN_(P>9T}ZMX`ICyNbnnAkGC1MUai}sGbJ$fF?L_1(;nP?1NBzPXMTNo2Z5;?npW{QpgMci+hOG4!zSH3}Zw>~}7B?jn4$FzBIoThze$?PCUQY~meo)7rR&z6i2I)EEuKM(x+H*Vs<kcCm4e^UswT$j5th2naC0Eqr+?sVFu1UoYlIBk!G!XlcIFv6e3IaR!4vDTOA;pulwQ_F=J(9T*s@^jrvDmLQHD>D=u}JXPr~{5`z=|Mz1Mx*^)S>e6jGaSrqHaf#^5%>Y0$Qm3bYo8TC>E%6x&iL!R;(isyoQfB45f-Dn0us$DiLid3W&YxW*r?9k;6l*<Lzj9lDP2ZJs=v4v4_&6aH7oAlw}#6bH)VO2lQ*|DZBd>AtZWIL(+@EGKY|WB!R#>-Sc?EVbzOJRi~1B)diF^MZisV;XFk0ycu1r;JPrtHeaGjp%Swy_!DB-sU4MBgG+x2ZPWe3yPm;hHj)N$6{dnLB@wnNnJ*e(qOIk2g01?I3tjl*8l1VLY$kJZF?HHkBrAF|QJHpH3q7^cm`{G%hR4b+$QQw@PK8Rh)?hEbCj#z5qad1Qzs;z=DtYA@7*1*351d3$)9B40k4tZo2Pst{4ip`mW<cT~$HWzj<%cXn0Os!Nm0r5fkyEo<o!b4bb7jStQVo-$O)CVQva9AXz3E>XPGILXlm>o@U8=L86aq3oH*v!UuWt~1Cw3)H@FH{%!~@R$wm^|Y!ZHC(&E8lexj{dbBvBOC5XWGGbgh{ms&K8uvyJn#jGn`W>0~A(8|}r9wzcpSxff%`WMub)Y*<`+Ue}oYS->%d2fWCdhy=PzYe<WAW(IPz-OS`6B^ICw=7%Y~U;w1HG#r0I&xx!-CSS7yPv_TcsL}<J&||umLz18@6oyO$M&bK-S|i`adjbpOaASnM31c3cI**F!WI#Qk?B-D26nIw2g+0j(8L}WPZ1C3iz3^~9nG$MIk_V3c-{%zfxSw3r#Kj@Pp^iE$WILMutkxAp6pvuU=uS}h{<t+>9*1<KN)U_6#e3R3)rPgjIul&kqpS$cP=xHGoyjnyl>t->j=m!-3HKx!)_7=vvP)ah;Ns@PpecrcMPqW~1O?m_)qWjPrp(T@GWmla1yd&>7-N(Q-|B;D2=wo}HnVPQrbGA;aT|kc)v7gs!*sUY-zJ=G8cL|PKYpY~Kc0@@-B(rM2A*Idw&f8&0v`I7V6uY=#vRA|W6gHMp5V8Ggtf0oy7c&=BLEc4Yl!6AN-i%UK{0v1&_SED_bPUf!`-#_Vg<FVEI5IyYfJ+xM9Z%ouISLgN8H{FE7O}J(Lj?YTmP^uDzkDq(Q)JfnVj3uilTc#{g`z7oXPH~!Q#kl12E`f>3`}hcCSB=gVI(;8@+^NwV|QPtA#7`d>?WO-FX_o(V&8y-`9(VvE-9{xAox9t=|M5Buk7Jb`!u9Mw1QKfi8cNghc2Iz#dVTaHj3-L%;l>M$!qj@J8E&@vDq73-#lYVF1^3>UuE8OTbJ{0AvIiRPxONd}tF%L4c`_N$#T(tgLrTH~eGBj%V<gGZ}#@jlZ`R{!mg8WRa5y260Qz>q(5h7Z3`g=nscklfG-IyY)gyQ6`q6&SNm0w=D?+SNAlySZod8OQ(L*Aj>qE!~n|M$jX+b0Qgwg6|^!<nZpdfyrI<ADB4h&l6Gx!bAa3g72#5^BBW=&xo-3><wL{l@#gpbqKEAsn_H=RV(Dhbe>w{J;7Jjsf6RSsV)Jj#PoZ0oHR>w+m(1c3Fh&Ca?=9aoDByJGD9H||M+}yNR^fblv9rCFHOQc^*(1j$wDy);qzJa?u;r{kL%4s}dh-lrFqqRi2tGaN7wKpnz^05QW#M)Ja<if#Eaw?CXn8bd$`n1>hB^wri5lESmgg5$bzoT?rp!EL50NX{<OLOOPzRO(zS>n2un_gg18R2DS~|MA>q<z<X3(|=a49RzNGi9cXt#|Y&2q-Jyt+EdC)ZO~g!0%OhvWwY>2n(SVPL_wkhdpHJ3eI!A1m9Q0kwXD9HL-bhSA`Q-fXyhS;)=E9d3GaWaifZzc+lF>6NNk{*wfr7l)0f>J#l4%gy~dt>!C~4W!kj>4^6=!aLjMfN*0nAPiKq-R6pKCQUrLl_)FX_N*}2%sOKh+D&fSGereFBy$st+9)FMxr-(yG2`kA0B=Fb*?}sLa8n)3hjs<IG%I><S;~NbGPr(`$oWzDkD^#1@6i;ZMBkdP_;9o3aZIVzk951!eJ%cbPUY(xe;LkLX|VdESd}N;#)X?lM$2gtHTtE9T<2a1uwNBcQ3^~Fs~iRI!j#I<0PCQ`pq>vgO7%*k`3T0*UND*M2)zr1oEXvX=P3Oivw9}JLl7^d&?kf0u^Mjn($77eDZf-HK$TAvplrA&&kb7pIWHQ2>>5?%eyMAX1e*vs#~WKJpu@4Bwf_Jd)+F}IjFNWX5Q8+#fdiE`H8YIxZJN^lxoorvxX9=I%qDZ23Gk2tF$(KBP5+#t$0u3PXRyUB_0N!MN;idb-7QE_;}Yac1wD@_^>fG>9nKHC!zV6*w6LVfYS^UtQtuP#V%7K+K>mAqRU=KA*|GdYp6G#7?5NRU0cI9J)_Hky|1_9S8^nhBaI#1vs~`&!jECVfTv$JPge9)??<91#U<iGe+~imo*`kreqVDgK;lXLltdkcMHc~55CFT)CKtl&?hS5@4z_53}@z6YCig!$~f9;sEYgzKcj$8rVoO_VVhHO-TT%=e9)V*j`IZDcLsGIva@r+NHInNPwb3ciUK7!iQrJB28_e)s*1S2ID(E?a<w+xPllAG<9KUfoec>yv%@0nifrxTKsAx}*{{{?OrEn%z7iGWOhfg48C{d<dkup|_O*=~gmo&MTAUXY5_gZY|8*f)xtq@-vPe^hUtJI(zXhYG$<`|dC$m<h9JP$Xld<;8=;v~}AiD|!orIl~1wPF?G*{HH;4PWHz=VMv{=l|^cAoKRs0JgRLXAlwEByn6s=zFMl~RY66>P~0%l8JlL3FG~k?)god+Ah``6G2f5I^jURC2P4LlnBK4){rNlPci><j0EC_*PR@wI#16c53uVa?gZ7Kirw3xR?ifc8mx=sy($qw0c3*C47v_w`?npR)vmCyxwp4I(R@ToSCT}VK5?wJQpr*^Rtph<8=cJs+Hec$3-4N-?sw+~zhIg@)=1D7<Wr*e7zT*ZggGLSt0NRq_z*~{2W)0F7!CNL>57RvTstT_J$2VeqxcvT*vB#5VMlKwob}>M%Dg)d&%wwaDBeG>1E%+K_4XQ_F0`033ysTk@y6Gu6TmY`N27S=<0m!YKG9o_P3xhT(Fw(ocaAP=H@(o}T>u`j`KpibeF!oe)As|HXLB;08A~U0=LKl)^;qh{AC_34i1F1~@l$^@I?xBiGbxfdPh%N<3dD1=5IH^wP#}kY^OfO3txm#Qftv%-eNDl}V3If>{_NiW$J&85k!+1SZ#VlG-Ir2l?Cn7~Y=0y$o&#IGnFb+qQ?)a|FA=*=Hrew|WPMev^jds-G!xZUgU!fJ%pEs!;=q-?SakIMPZ6L``#Sq^Gk&@KWXfN6$?L<HlA9IItf(FH7npUNEk^n3g?h%G5)sX2yqD_qnOb9O1zc615#-cL6aGa{0oz^U`AqREy)9{fUj-V1_5&PhD_V_LpA@4f<FrR|9MJsf^E%Uc`l|i!YOk8H-_AEjQjBD$rxRMx@M1mwAUJHwvR!*zi>F=CzD(RQX1XUPTa88Ygkh7|6I;)N3mY?2pk;~ag%yt{B78ebL6>e3POVIpHlp|hDkoRr0cY=SDYm&DO-i8a#N$bNo6B-B3c^uiVsqbBH7(+N~>|(xh|30h2d+S@DCau>x|48emisMBaoOy#UlL1#>&BPChC+sqVGiNjH;0<OQsDg+wK?+m9=A)t5%}8n>L8!~6d)RXGf~$1{l7<b$tv$7F?H!28*ngHEAky-Cr13$1QJ!P#;v5sJczZ2(llU7M2~HAo=qB_NEE-Hk9yh+xbd+Amb-|CN8Lg?7*MRoKok~;7pq9NcO|O~n7a(hE|1)auoi%g!4{p3vaFr26OE5x+8~<761LoR;x<UV#rdtOfw<~ET)?UGR<7ik%gwR0wwn-t&?dq$SUnf^Shp)PcX5o)T2w+=^>wqK+0m4|t9s@e82sO^?oX%|4Y_Da%sQA55+bp2)6G+Cjp!dW2oxcKKC2CtJS_9dH<`r&Vn6n^{8OQViFL8G^Cd5Xw%Hw0z=sgFvT=lc8i~_-e^@y-dx<De7kzu89j{;s29#IF4S1YGQ(&e=%off@NH5vW~ysMU4*5|jP%qeX-aX0?1`tx}o_{`l~_y+_c(xA|<i#=4WL2KM^j-b_z7P<#s?kcMjY%6g0NajY}FSqF2+7>_X%fMd9l^FTF|MbJ+&QbSSH+eYvZGHupYJEzSnb-0hoM3$&w}V&fa$=z*V&u$FA<zhPArfx;)z0SO2egU}C9SrAnUiv(5e92eybj-!P8N^Fh-Bj~QT#<tMN#Nw3MnN^%pkD=!-JO+%*z1WumjQe+@r*wWD8IFER&7i^Upml-h#F5r`zvMQP24}{X_PL^37G1vBrl>EQPXl`xrzSQa=rW*{0dyrDHS_Vt`ITpgKx4qTTxnM3(+WX`c(~geRXXa_`)rGv2;udjaQSVX92%S8Fv+A?9_9Z!GqEyjg#Sko`tB!Eir00bhmSah516b(_Qo&SeGToP0JMxAO?ecpd+>nC|2%i!pCG%Ev!p<yoR(MYv~KuK+h#)_e?~>ZXluqfQBvK>$l<hj9{-ss8#(D|@$*3cQn1H$9R<sg4FMw8TpEXmCw82#urL<gF?TvZj4W2wh#Nl}GPJ-%8<lwS)=Slwc~u?Bl`q{P1p$D99eGYl{08ZJL?fhnw&0ALJ&@`ki!BsYgbnkR!8DeT`c7x$doASIy2LOY2oXB=;u=dS|LZmd2aeo{FGSc}0NrxzaCRY{+YJr<g6+(<~M=L}JTZLZ2PZ!wy><(duFT!6#>EA*AE+$QyA$A#QN%5Wwk=EZpR8+}uhEV3Vmtmwx*vbVY(wN)*=+ED93Kl-aK8Xedu8#<{f220J1!kus5>YowX8<a0R?6uX)J>Op$Z(HB3XJL4WQboWjfplkBi4-Fjw15oILHuF<9zgf8SM5YuCVN5<-_kH#jFGXh`_l|^<8DW&7{2vQOpx*FSOL9CSl_5h-F_e9Ms^BjkEqfs{Y5dcJ<wn(%6CaU}CXBfpK@0h~Rw~7s&VU1J3dr_^1J?+AfeJBiL+Btt3s7ZBnwJ{|^AF^V(e{&p8w8Kc)%qPDSI#zijvqObhn#8XOBXT?LZHK(1nKs0orU97U`UCV$>=(`WpY2YV|ni4UF=G+Td!{HP9qS7exO6}E-lIubHl0Dhlf*}S3svg#QZZB1(-FnWZPJGJJY5W%{TnfrPNKxyUS^d_qszNy?cia#}`GnkfvZx?+sFx6nvzdZF@^0)M5UbG>e7c0`pL>nO_pR2$Eyw*&CaU8+gc*{A%>%n9wg;vnPPJEG>5v_N*WfPi)d1kLcm+&KUkNJOl{aaB{8yRf%JYZEn?zs`3>{Eq)Wv$csO3Z|`lDk^}Bm&_xUk@LrTv4V3#`@e@j%k^k!pAmrk#vVlc*1>8x(v$qsuDs}+0Bl>>%GlUDoLpmG#sbIj6TYZ3T$JCXd!l(tgtP1TJETFoLr>o3PrV|5niTs%T*`d{QJjjHfjuZxD$Ppo=dWR${$%lx8WSVNGXkSS)C1EbCmbt*D{FQlOvG!cm3Gv4o$syh|!6@bZEmUvB06Sd}I>0a6ZzDjMq$)@tMsQ|y-s>rk^9O)6B0Gd7u^!0zoKf)?is91CjN^b{l{?NtPYQvQc6qFr5W?VcRidXjT2w&%9~&qT)5|PlcUiBahLhZ+GU8FwcZey@nK*PI7U<!4J9buG)j}d!<=X-0VScukB*i(~Wmk?|ziws2r41D=dJVYfvTXX;OmS?BZy*w2BN=)I!m<!rZ=*l`TF4-;BYiNfAOL+aLO>dS63u)hYVK1|c#XgS(wknCWOPvB+$=lqUJCh@l3@;#;Q$c!N5qac8ko#S!_@ZrzRmx)yfLk*6&mEr@G5LY&o^_Y!1xt)FAAUv25>f^yOWR%7bDE|XP!6|@?E_P`0<aCgINxYqD&h}sGr2B7LMG8W55=~uz^Bln#&xDoL3?wX>hJJ;|?&}i(yKmRNA_sX%qhGb%mB;=lJ@3Ms$L$d9-bM$h=%Z^!ur<dkpICCYYcg`bUgzzmE*92iWfh1y_&bNQ_Md!U%$eR5cRC{wA~F%4|mbz5qpM64`a2_o;}gr6atyZ<_%*BbHx{jXp908gbUx)bG-d8?Ek|3u;}2(EN*y5-}?mNhfoW(6m!NcXCS-Cd_t=Y}*Zo3nb*5BlF|`_uWOXA@uIBu`8rF>*~|!7HNHrIwdt&!EoJwEQB$AC?g6+Vy_;|sHY=Xx&`daihl8&-SB^sWQsFmdr-;Ud5}?AQ_$-sxPRZ`7S9uFD^h@CJ`RKT(^Waob|I}GDy#+ZM-yHSmF|qR+__9g#b#M81=g!I2&zGgsMfF;gsP7(RWEH@3^$nc+^~05uxVX)7o7Jud0dh1;FFA=0x~mY^rMP~yNf1xVKiktNae9ICU4BmLT|RO8+Z@>^X5n`gOG&RN+*z_$ptLxgxLgy>I;7K;okvqw%DIeP?GQ6wBeupOF}5}x(OW8Pp|itK4wjzpUx~8{r+AFqFR!B0tjvj951=thfNT1)GcN)*~3oZf)J;kcxIXvWa6Bc^VCTdj~GZzsIJscCvp7V49GiGXne{6)KlbFrE>HBnD8$}(6Rum){Om!Zi!mJNybyUeHHoSv!6>5vu%0NtW3W?uMv-8Nqh{1JIQuRye+<KHA~3d<U9giM<q{VH-RWqu1uKB)GC!TDu*QXDuRl>KZI}=u`2)a(N=hmLOzf-sZHR@>;mn#E5JaF^E_o4l$GweFS}^sg6~`#*8mhFBdep$Rw1wfX!I365orZ(SqEL684iIx5mgEVZOH_6H1^Qo0|f%8@P{74qx<KTWeYJ)bPrm$V}pjTb5kF{ovcex9Ylsl&a9jQs85^K$;IYhHK9PHI-e;A?#3BuBfM`&#)TiQQA~rJx<ZKytfLfzLZE1PJ0`3|nAPg;R+32uNpoe#qdS)zR`bzOeXAl+P#0zn9Tme^suv8-B1-Q|P+HY#lqlux3t@bJ7=soMS_{rR7|@&)0uRqg%WX`Zd!$VusA_Eb)X`wzbwrI*nY9L9EL@coLD1+}xtpw!IYCW7WB9h6eguW2R$%hVsDAHl<jjxtj@qqgErglqXIBBZr7|ICmE`#)64Plz8eqOKOl*3b(>n)(Ub$%_-S#H7lprN)q+etOHSKRUpTBG#W<8NO9Q<XV)GU=dhm42@qI;nk9e|SG=eTRW6j)|qVhUG#@(A8I%cR+>Tc4=>1B(J$%ktwy5j}jdsE;AwISm~qB4qGmJ$ZqNt^0496u}6tp1_?YPYVU@?^ieXruwB;pAPXp_e;x#w%JcYc)a$`A}%jkm~Wne_#9$K4^q(6{0rlQ|8q8G6X<CVNlzx_1=yl+TZ1=9bZf4o=nq9IwTIH38XJtbjL&vT5{ylEjZJ9qUEjm90AwM!gerN6{H}Rov*l)0yCmHYoU`q$sTQL_)6b<Md46y~jtT1!1gS_CF~S9X%G}QX8y3I15ioK5LJvk+&xBI`xV$YX*us;0H&{Y)cOJ0DfgAA>QrhgG!^FOFLa2nQQBB>*v#Y<e?C~MKQRgb&buDCrB@k~^Qwk8=bweGaqsGz*lf6<r*=>Y_uU2{aQ`qszt+(YFC+#<Zbb%NB;QdLM<=bOOF24-}*C;r5DCzO$BI49IP4vEHfUN|{T-(qfSXU`M;PBk+?`-Dq{xjM^S3nU=Qq@Edsj-M?rFZw5HNs9}2rKa3sn(yKIR$7K4bcS~74Ai-Sb1qpvSvw(S2y|N|0eK5rzMb1Eeet&!X0!3&5gR|5~YU-SrbyaY-dek-FiMkOgp-gEa^}(<=z3Flo)g?W)}s*Ym>ckd_PLj=K@N?N~0};m6%RHnXa8(jQoVDl!Aer>zO;wZi+M$3sf|1NWVjfH%mexWFU)(&C65W6Arq7cNS~|yp}^Z;(%!IvaNA3-PI_$&j?6gE%(n=+oWZE$EW01WgH4=|9FORc%1~;;JloDQ`ph`!`R0X9tv!5CLJztfJGB2y_H`cr29+Zk0ShAi*Z=Bx{P>a>GROpheJ85g*~8;j;uz6pQ-Nb@}O3pfVs1>8Ma0s&*n3f4Ivc@)(*p%tZ?WSvOZg)ZbEwV$)wP7L|0CCsOtsvLGo)w3I`*a!`QA94r0DE2O>sO3NKjEN*e=2-p0t~Ape~}{?~`BxE{SA6xtFcsUZS*elBjR&#xdRD|B+FwtI~WhGa{cHw*XXL1Sbth9WEe<$(lP0InUS6|#b(cZpywbQW>>l=acjWFXTnrz0meSCf&jr){EsG-HJHnIGVkmP{zcE8w_;I3p1`K#8}J&uf=n8&=DO6gHTs4JQJA7`l3)r5KDIh~mmW!mL7Jhfecb-35fxZ?{#uu-d7wl0nu_M69&-7<3ICD*?E^lj7cV)dKIqP2D!P>5PVH>DmxPqdXt4Stx9gRPo`a+77JYFIEA%q?@^KFi+1z6Fz@DGEquC=ytR&{Wu|_PNcp(?WJ9-bF0Ky$GrNtNCWq$R*)TnK#q-)8m>!x)NwfvIQ)d3`2fcB3K2OLJ293<{jADpMSM5^-U!@49hWBVSx}_us3HDohZPul&@8N&a~4Qs2JEW>x#4PzP*p@F@roYO-mFmwurQJ4@$VoKG%)rbJmwStSxU+|mYgkg=*bU5b;LHwlR@P8I%p?(Bk&0o3iZ@+y$cxvkV`^@H{CL`PYvjx4v(Jk<%#=LoyV$j{|pOcWb+ooXC@r5R2Tk_eEoKHmQDO=mzYd}{6C&9y>hHPRFxr<&@f|EH@FozrA0nYi%?yb3S_lo;-u2-^g>Ay+Vy%ak>JF$pjgGc<mwG|S_?2EEN|vMgA9t?BRK;TW;$QN5dmGj*hpYvBfLZq?HA%CP&bS^(9EKI7!v%4<;ke?QR7(XORU6>(ttjo>BY2D1}QGByhFhO)BQ)$)`(ss3m2~1w4RIZv^gr;OQ;dXTeJA<jas!!r2tSWjoS(%2nf4_<QX+)!AWbVh!=Ka$VkB<tS!_T*%|AffcKL2GFjtp7BU4V==?y-Uam4#p&Kn>mNQR6?CUJ<s-HvEv*>`9F{$Wr{ZWaR`doVSnvo;)dTp4L`88mcV#i#d_XKB^tYXovI7tx`<<FM-4?95{cT9@MUOWo$QF9h&_LOIORA$zZ1FVfq1suGHYL;7&wf`y_STo3mFf+ibxSpyDmlFgJqOl#jSMJ95xK{QWOzt(tb=~Mo_mbzdre|m?*TRx;(uEW}hq8kbPaN=$!!d*uZ|nRO_n<EkSV#>w3emfDdK7n?dUaG@n8p^<4iatC{mt0Yc(Cng%q$c5L_$KEE;)Q{&cA~^JsjasaCLW#P2I0X(8lNopBW1D2c&L5Yncf<T)PyupcPcM!(f|ZsfXha780RFk#lgdh{hZb!;YzChg*LrO(5kJ9k5REK5s;M<iqvS+(AnLPcS340<1AVyy3#~xDg&ilRa5uk`G-Ott}*1pcAta4*CPXz0X>(if&8w!erobyr*n4gWcGllLa04Bi*}#*15{=D)uuaXugv<x;<uv)rzXsolD)1%cBrPo3~bybHSxc0(NZp4i$Wv%;`q4pQ^;+XJx~VB8xl0V`#pj##d3k+6Z2h?R=%*Z!%Dp%L*jI^-_ovw4GG#4c0>te0vJMB+ocd8&iF|$m*lQxX=!n`}GVYd@UTA<T?0+bwG!^@CMEYke>x~mc0l&$@Ciw=)Q})a1=aChvy;wpp1=^$uY^<ri?zjzy;#e<>v64u-rRP6LBdJEqU0$8eqBfZ^t^4zQgZC-GFJe9u#mht}eu$BO+U#|KVM<aUHSzdHiLZyd)W4Y_zTYGLATt26{$3V~OJHPT|JK__u0CG+S|=Cm(2+5TG#=0-dzJp<pj`0O05b!*4d>DywwFR4L@62ZM5^$B|unwC?%<fNWv$vwJuE2-RbQ>@x{dSw``@vc$C}p}Fo$3JZX461%wd7*iQOl5ip7?Y7OsA@?VLaaMD8yI8)Eo2b7|Yh4wVipNUo?F%`;YA(N{LLSG+=k$H1lB{kmajP6}q}BOi!GkqKtUC~Rh_A?*^&yx&$1d30W&1<+k}>cJx^>OHjN5c-;H`3d_Ua^Buf+1gfUnCxl++6g1I`JEd2sX3hS4rCzeMnbijfy_?pLld0ho<-GBj^0$V_B;j1nPHcljJN=}nV~2zAqy5h<tw)2s~v2fn!ffrRCF<-ym$K;$R)MliyQCvB=Z`<+x@gj^vegwFwqrA*hT!l+s?L<0Z#XAAXU_Cn!?8T_N2wBYt_Wov7z!TkGH9;x~MOP@4fvHxQxW>{3WtFMYl1^82$G4W7V;-Ir{JG)(-OF;G#?BeFkoQ4X&@!dz+(fSXWJ8cQQqyo|Jbmxhlb%<)bd+40$mNzI8gWq)o%9gJn@F5Z_F=s$hL3+5LH%6&(2&d%oxz!s}So#}bgg@z9jGEB4rl@Q=LGJa?&%^_|Cm}H)Uqp)Qq(28+b&$c66+!EFv(?1=p~g{e{r;S(QqBu4qk_u-KGU!o2~t@BhGT`xJvwT=;@iY;gy57R-2cY3kIVQ2QqTx4@|*s-WSN)O%xaG$F_EZ69PE91E`n(~jwr`@l-<CnSv}~}a+vaU)zrj)ML|Nadl!>U0i?{bC~2g}df8I>a}GGJg8?I0)U|74PZ`tAXuQr?|Bu9Os<BFIw&PDeHX}0+mv?dU_5;j;WyY-ir?k}KGFL$%hfR01pb$Jb-_M|dt7{D@b_QJfe24kbONz^(w%sa^#aRP*oM3J<tVa}aqZ=y}$_UhVc2k3?O6+=`>QNve2-h93$)q<;Zp^v{jNXw7EOc0Q2u&&g>=m}~bC(nq#+Jl|^v_Jn_>M&}mQhSg3~Lu{6M?y}HUNE|)9Fz8ato0$M58{vZc|y=&nrZUS>fH+FXUOpkIo&p%_k<~*s)v^^@Kw0LE5wp@3QPz1g&gd>wJHtvM=1Z5I|Jn?9SxJONVM4%?>274fAGzd&SSw1(JoEp>~ogrmi}3Vp4;jFqJXX8TU@AQr4YVx!9W7zt53+X4yzW5FYy)lm$p_YV1o4Fat7zV1l(8bpKxyZV7Uxi4JEWkQoVN0<s-;Thd%yiDAhO(KD&xDv^&Cbsvz-LMHHUnZJ88Zlzy8EP5F7(>hy$oP#-h#gCXFFy%mg383lEn3QcVlv*Y#K%BW(cu7EK00A{$ZWxS9|F)P1g2nT9bZz79yNDR!!q2>=)Apljs=-cjXr)j<ZH}*SBd}Bi&{Zg)r>qOtMsL$ZN?eeY^8rbpCvxMh5KXFC%TQWhFrG%s;F{RLGl6I;&V-PSuH6(lq&7i7y6=S3p3zS$on$gc(TxKlyANc=?eSch6So&i;>3Vlk;0*w!5lCVg!WAhAGUd}02wvb{g(iJIZ>QdLw#yOmRkbS<kFwcT3idyiXcMfb5v{Q-u$uR2~*6fBs@#iO>wKlf>-2FJFe{kf_G7~VNoG`B*Vi4y6K6#t5pC^n6|d$pUg0~SjFP2b>N*BP;0SK%Ez>XMU9E?i+CdpONvT=@<mWG8o^W%t)srzu83=n{;LXdi~~gwye11UkY|0y#O_==mE72A(Qy}gnq`S8RvI%l3^?ghX;ie3uP9Y%kkxIWvG6708VufyL(ykK6+lAshSK)-j73HSz2`tQ+n!8&xyk=~p49eWj?SEvevHp4D3YGU%P(6?1!N4Ys^2OeFi8I0x_?^LqtTnEQv(!nB3Xo45Y0u|L{7Z%*KU~&R)@w=Aa*q+8^XJ&v!?(4$Lyt9<NjlFkmqBO9hHmd<aQj`+6}33&NOUx^Lmk)7r~cWx&YQ0=SHivWE6Rv__Fk1w1neQSNpaWK&@=tP)$AJDy+M6$s4hu%kOf#enoud8j1%)w!o*S3j?72v)9M5NGi7uGMWGA>&wz1SKZ$p22nFONNQ53VqxRt-gCRn>~$=$O;}mruht=!;p2|t9)ZijC=(*e&*eZQXs-~JI$JTy^_h+*i6a?XWF?KO>$%edT{n-2gK-SrkD|CWvk|^SJ$<`|CRMdD;Y3;TzOS$@5jMr(w}M#el%&rOreY<zW5)x2kU!U}6U_Zscd1}Qp%yVsKdaJ?AN%6^u`csEdk^5&?7+HEwtsrab3PJ=fN1}fR;d>U%ERxN2l3c3IHQN=Ed+AX7`Owod#J3jk`##l<HCPHlX0%+dZ}%4v!w@RvB(w$#TwkXANYmPwlbiHw1ORPf@ej{aoQigKTM^o#i%A*PKk2;nlPpT-k7o!)|S(Ugdm-s7MS=#r#;CReLxy#e&+1aku4W2D1V^h4X{PQLJ?_by8*seTuhl$c?B=}_~d5dKw;fN;e5MSgh*1=?N+#!VF^|OIRS`|tT<f1gm<nKonx|_<OT1Sw*WSJ%@QRb0U3uBv{Ds%i`U)44nI;nseFhRYzzT8mQqH;Qpl!1cSBDBR2!i9CCcs>Y+%E+_YLihCM3b3!=gul`2g7EYH9H)N++mwvV{T_Ui^L8$uAEl+f@!xISwL_nr%ZZS_gA_>0zcnXr{anX^1}t>V*>A)v@}F%A%W8b9pruB%5@VD{CH+?&<w4Q&GQ@q?`JdFbr$3uWF1~f|P#yjRS~MDM*++mlP2T__5DH{~Z(~aW2DMCS#aY0cj*Gl|%nAgz2)W9ELGuMLlOS5fdkasUzTZm;`9zEtooX`6@epKq4%S9_Z2+AB$%LZF;chW;@43!Va)&r0EeMPv>;|4k0Qun+f3HYC-kw)PFRg28|$75@F(~qGmUzYJ<22cN7AL-{W=#@~GbojQH4EZ7MX3or%h;@o~;<k>7X|;8xJp^KdSv3Q5!w=X(hAe9zEFo~ZGwBZr<+cWvaK$C>@3l{4D^LxY}j8jzveA38US0041y7W@ZHdIWPPl5`5*ulE=W2G7XUbP24ZwFD4+A@zkr-Gs*~j>p6cBrI89eF2}m6_T!vPt8Q25)UmrUt&oKh%D`mDHQ+z;A=)05`3k#u#A(<?O?V9Ykg{IFulKwKso}|f3%zRoQ#CVKp-pkkT5!$w-m?kcy|%3tBol64gQG+S0oXVAfQrkb9mIWth$$%@1zdMIcE}GEP&?vcdAnZ)}<Q3joq`b?2nA<U`;F!xCboaV$`&X{PhcH?r|ax`oS0+{2_dX4GtXh%pwwS4gJkOA?m-zDb=Sm>@;FHK2HC~RGcUxZHbVew@GdBJeWF%gZU1hS1(M<d%Da_^xsk|@4;dH1oyr@RE!I<w<r4Y9atZEi_V6Xi5=rQncVh_N$VBeQ8FMFWx{yodUd#OizUqgJk_~KEM4^mK#j^Hv9Af^A>9op6!sh(eBg8tg3R(!4bj;j{#2kQA%l1M<0t^=Y03JQCSfKptkqk^Y3;Tm_K+FF6hZU=%8q`GZct!}<XCXUm1v+pHY7aTWH)qBbUPhqUtHfbUxbVwY1jm?bR9M!T|PIUud@K1bNXWw9r_ZepIuj)kaw{kdq?a=hA#D4my8mUi735&x8%t7m(e+HmPhA2q3Cy=f6E)87~-CfL77Ftl&$!}a{-_8b{iI3cqTmimG2-$<s?VR9(*kbBywHNqPkx0%?ZKI&)6`s1vDGd!-F7J-y8cwYVa8=8tGaklEuwseWX@h^zfuLbUDXXI3gMQXW85eu>|$aTtP3vFSG>oqqGo$sdh`0hj?Z5xP>7jXgV4_<Lz2)5m<zWtv}cZ>@C|Wiyk^q$5=7=3MD+UU+ReE*33T=pkl6hVrXWtM=5X<!3_o3vCt5mfBOzl&X=Y1_}`Vh-dUyG(`u-eG|5rGDI9R1$^IXIP!ir<8WX*2nl)J^gGm?oO3o&Yq3UsPZBLkf=oa8ttq<vL4PR9t3ij3KH_b7~J#YrSV|3w<7X$xo&PQ;18!jduD9aPF?C*+1|G*6Kw+a;sh%mY*Pku8jz-Oh77<<0J>Vc8*Y0~c<C4-{~!*`4M14v(AmFVXkq2r6f`kNVsLO*?CDG<z-VJ9pr`-a!5g2IZeDfzsBC?De^6Q>m|JP~_+whX4X8(j%p2z&8PPu7CaLdT)2eUjX9XG!Z%$#(LM^Ca+OZHJy$BdB{WP|*mBiQe`dw^tZ`+SlYvdJ3P+z;6OZAgVxDyB@!P^7C!7oW&;3)%uYR0ef<VJ4xr^$C;F*Bq<@Kb+rEkOE$O_Gi0i3`(su)J)u3viKrOQMsfJ0doSj%KohZQ)4;%yV`3m*BB%a_#05FP%*avYXdzTcL}S7-@W(1Ctk?{NoipkPx8uPIufSb=a0b!tP6Fap0vJEwZMdl0|J5%EE^bw3@ZmZ>p>t&Xo%>%vlpb7c>3lh5Th2i{j5n6wF<?1x<U$Vaz82Lv(K)Mu4{2J~ZXW`%!&J}esZU+~i~=#W9n#@AG23ef-Y4wcI_NPS)heIrRRHWXVZ?Zkmph@4N(@{{Kl>zTp{l3=WggpMU!-c_4!R>#Loeu*nNGh9CF$n?FwJY7is2Z|rhxA|4#HW7$%IE^a#sL0B7cM`4^<=Q>HR;E_e$P(Qw{oon5pS^+EmWmS`R8WuJR#m2g3U7#I|-IP}grKdF}@@Q+}V*_r^kB7CT~T4tgxnxRjz8bGTWZ`#VD<KS(fzz>+8Etg?97%TWmVP=!q%r|6H5%@n7=5cU9oD9cPtmvvM}u<q!+LU>G(s>R~vGnDEU4e4R>ohNIkB-^1=0V4)Iv$bZ;-U9#JMi)*)22^v;W84sj3G4hm8fmRzPXK(=g{B2$_*C#i@0}VjNZnJk1zl$5&v`X;2~>f6ehI<}Uk)jRDEu6Zud)04CZC>IUq~gVl@;QFha5vygAsLM;TFY57-YWz8io!r0F=<&d6zxcO@)&CH{!AHN_%F%gUA>-{4)<W#YG#lJ}^g=lMQfm0EEg(NhSXN2zcGGiVJDO_z{LQ^BugPMysO8Tt?pm5wz1EVXk;ApfrRCeYZgxsyyAKM)0zdhh;{^#dy+Ep)5-5;TZ3jroeadkhMKb7>l-iB8$^pp7SEcJEpFh9p<=E%6JTzIjJsQMr}juU2=`Mm?SNYj+P|XiAET6O3=I4RaMNGN(GZcghdr<#CsH_P#E`@%A1{K8PGtqdvoSyGp|v~YcFDe{dm>hMb2arfvQu0HhFFW$lX<_j9l49ANUg<aX>^>iJVb~xB9@`>hGiu7gNK9=Mje7wVuA_&~R00hWOi#s%H`mN1yX(`Bt^6>-ZoZRJW!0*MC2<{1(0#i}-73u}vPdX2dvXGvch{)X7vDe2c{62<Vr9&N%8PoA{~jF<Yse!hp>&U}CU|FeuwCzCSRi^K7CjA!)#q=>tb6iJJ9pDY=_U^!<fSl^)zK4~7_DG)rlyS1U+JvW~gfb5tl4_RczE(pqrC8A@rrivF!8(MgY-<~)#_OoJf>|FQHS(SP6FCbGc<9j>Lw8WrfULXC=D+ZLJUobO`;X7ofpQ)E4?j<cz*B#Zg%&;}ARPJBA&Gwy#z)2gZ2jm(^WXgVUH9uMd%1A0W#V8@YwEbjbcQHoAIuBo5w4*E0$;d0w_m{Zp6o)#FiN9lc*#t#4w)tZr|lhBoGFH1vBXA-U5E9JUbUfT^!<-Dds^`qk5Z>$PGp^OL3q$^e%3$Vd2O98cfYR4;}j(Txm?=~ce)<6kJ>qcihI+mGaeQ}Gq@}0bj!6C2p$H`KCwj-Xu+jKr<Z4(h{`21B>Sh-q^#%@mDB-qeYRim1MMM%K<#NT%v9#p+3LN>nDI*|q`?27)w;xrZKXQraRQ-;YpGens$RfWXSAkh<IE!y7{%-&ZUQHNU2i{!-uHl9JqorK5}=foNGz;lW$;o{oIW;C)G3KdxMx>*=5eE>lEwyiS052tpA4MKDbWrN(9V0V0NwK6&fWFQKU4?ZMIZi?8I%fP|?hh1}v<VH${AhRc^>aRs8ul{Nj1#3TLGCw%6)FqA5XY2v%@7>JjmBCPIJ}l*X97lqRxEI{)I|PUc08a+XkpqSjH>aIwoPHDL)R=zex$ch4vVD%`)y!cD0h#)N&IgibkmxI206Ok~r|M3s?18Ue?rM%MX+=flkNPALK|m0Ebf%47QXX}JddjhvVbwspKwFi#qu}g(6a4C%!_GS7ogsHtlRwaqqqQI8MjQ41^QBpF{T{cxm#noXY~CmjFys`_8G&<KOxrVEf@<;(Ppe5K^A{Ze-Vj(JWc?R@Uy}BpPQ(JGjets0Str<&4SN(~`Uo8XWTe6jv7w?A8}qe%%R55sk!0*6Y{%;%f<+I4+!5FTA*)KxboVZe^9Vp2^|wa}bv$~mcnR4slt8I%kiF64F^XWk&q^Kb3T>xpXGC{HfF80q$)w;h%%p>M2;evpuK*u0ZV9B1x=~?H6w=SPcY9J3b`}#fA{oHd{8q<d%HR4<yc_G*in|$HDWc;g30pn*|FT$-<UkYV^r4f$F)pnM_NS~F=p`egpNs53cI*O#67SM51NUa*d$2l$`oHyweyPPTZPqqo5`moj=g62MdIU;~f*gBIh@iUl22A7DT8WIM7P3v0Sab+9d6S2;j;^HRfnf<+biu8H+dpW+y;yi4JJ8@|6JU+V_i49hLDIE7T-T3=Ont=o{S1SbHjmP)Ky_98`y%1wWsyMr*1Ky1m?vu{B^3w<?9sDNB+BE%BG*Z<leG7BK;$eXLmBwLiv;C|gxK-C)N+BQTAe}-Xx1lCtty>+3llKF!YbE(@2o3g#(AgqnAgJl)|7-?e*T36rETDgyA6UOFd8waITxE=<7Zce5TUh(6p;m#g8YDiUQ`j^0pkQlS|{yx%^5|ThRz9=uM+Y9+6;EINt2cM#DKp}pH;ghz<Fon=va;CK4X8mxl|vzdX;Fl@!Q~7C}i|E#YOiBIUC!}aut1ShVUuE=u)j<uz-iK;j2#Y=4Kt(J?;#qW8ojSJI}zp4O`$a2(<~1!#GxqMI*~!ChKy42<XMeBnE=){uXFhBGI{1IQKBGe&B*LW~R%#{hTAy#zl>bf2?#(l&PY+vpf@Oy6@HYt`RpotYr!PU^9*LxLt#<wR?qe8JgA`L)+z6riAP?9;Vx(DXd|$AXdJ?9fz!XNb$#o#m<oUqnt?!IA(!JHaf0wZ*cq0&a;{l&)R>8OBZ^!tl)sVd&OWpWS1z%w`UC<3AesQDSL|=3-~7#w7NC|ljA7Z?I2KTUYi_R(_b%7kKK4VM%v1Qy#;!u9G2|d_#|p9@=Sw6KPkH^@iP)8JIHhm{LG8OmRAUo@0I0zESxh2W4rioNXtxbrF@I}{BBcTHF{krxvji3a}QJMB;uX^qh62(4GjTdC|_F(k)^6ZevYZBIc?d(^Ap1Drjsq-d6N4#wmWj33<Mx*P+s6!Vj~}25XD1!|FSu}Mjz4(tU`bW<f3J18cD3^<{f8=fZTEE5_IR!VJ61TKEfQDk_PFLgESi*dKAa=LD6i$cd*%G7@Os~;KfI{Fo^X+b$wXCTiOm3*wp7I;ci39o=yRf+J8c@NZ~6>H)bnPMS?4XV4RpX+te@yra6BbJOF_UK@2O~?gxWKTg(;6PRu6>u&yz4uW8(cp@LJZ)dIC9%><7a-np`CvIX_<(Rx>;(eN3_<Ab6x)h#a2waqv&Np=h}Yv);VltSR^vLHF>BN;9WIe_1ZBC!8rhi*(P%<wmh1{+YySzscSk=D1v!M`F4M~5d3_7b1RW7*flWivnuYVIE&LKQ{c*KiWqVFT7I|AK>GU`)}kZ>z25W(@daJfWX{lM_h}l^NN-vJy$w##dENZ{{`_IL)y*-}a(e^5sqTW3c&^w>K2S0StCL!RLrb8!wY@qh+)Ed)=G~DqG}sW#KK)z6EFPmJ;U=c-SekEmp<Hf;OR-IUcdinsUqtzr`Gvk?2gF7aJ;oD%Yn7Vk0nOh-g-17*erVN(=l0j-e9|?J~pc%vhjbuOVi=FJq(^+`^n>N9;{QIKUL|#e)*@H66L@N`kmnJT<?}QlVL_7Wa9h0lBzL&(YKMvyAr^kKywHq@)_Yg3Q1hEX?2p^{A=l1X#Mo9hjABS*>dQkj0VyDaM@DQ5CX5qnE_NrhA(#B`f<apxgOSx|YU3g(yQom{CBwtorV{k+`W%LEL2#h2uZ|<ZvxWI~2IAu`I<;AbxRQojICzaANV(`dcP*xsmm5FbIwbRH^cNToHFIu3Y_rkqwOP^o*s2(9<gA7HpJSm{P3G{Y*Qs>%vlF0~W=#U}2?FQGBt@j3X}Uc^@_2SEkJ>)GbfrKVv}-?DH|^FkK?FzvQAhv>^)5mVcWkJlSGL`xmL96LYRgmJKFTU*lDzdkT6=%JWmc(*qHp6^3%H2q7dca6(6%r<0`f^f9cbYR2NzC`J;+)9p`7S3>J_<y%KxAy9Q?D7d3WR+{u|_+F;f-vqwu1X&n%5KBEf>Z&Sx%lP&QBWzgPG?2XYy!lG6U=I0Gu{im0L8+cH;6W<7iA&!OOQ?0|6RtY&29YOxI5)pLcGYYpJ(mrG#z_|tgl0rGDse@FhT`Z^V(vDyeBxri<e4`4ikplDU)7qk@nHz_m3z?Fi{w8x#A0q&kA%>Le;*0*PQV0`3kSv#Vk#%$^2`;qyuYSn%ZvfVw}9|5oZ5$Ne?|t-FmO*Al_3XY9dLsf8Z?^Z>0ijpn->r^>d&GzOxpA1=&nJogr$T;#(&lAznU)t&1miQco6Yf^_(fO_Ij}cL)TC7e5Ecgo)SKp;a1!YmN2mzz}1b?uKb8nw}52Js=g4@RM3`haUW`=@c7>sf4U0s!|4nl`Rp8$k^t5B+N`)A+lN?*!B1Thaye6f6lMg?z5n?lOOT?lLfh{>5d!BF`2p^_>0mMD27<)N!12<*AU!^-pdj^M#BWMq<Glp}sY^lFJXpFbwmFscwBhq|<P~G3dVcbi;&NiLfk_R>Iy;GJbNQ;!x%4B+;WLeQSTGNdo;U=E-j|4}qhL~tD@Ga_trjsb7pH2C@d&HiH$=^$FNM|clchgsq*+^7(Eoge*2F<z)-#T4*S&|zhkXvq>r3~OS1*V-j*rv;y;Xs$b_)R41A)5tZi^-DM5sIb&x-=%9Tc}au+18Heqe5)ZYs{vtP!C`V7)u%;&f1KQ}bw-9o_A<!n%6t1s>>kT(lu3xZmk}x;%04+mSba^F4j=i%M?cN|dtrj5~F1kCOEH`v4Uhg9*}u-T(^x^tg*@c}#5V^?Z_6VsZ3Lisgx?P8sC)MqS63x&?~lb@~sn=U+5Fy%x`zq&U69Wa`GKlxh!ebe$sYZR5S$QKtvLusfqPU&`dEV2pzExOB47LvKVJX9vSLA79CMJ2^nuUZBm|aNPg};usqs@sBlTCbdw;26SWtvjS8CuX5_y+=EC6vN>`s?GOZ?UEeIGN+^b~g@%C!Hn{Rg5B`YYok{#2qaUb%2r_Ct0sYD=SESR$f#ePc>VC+D_6dC&Q-87w@KZmTawB7h6@XVGC6c_Uc?t9vsY}5~NnabH>Dh9~`@)NLlCj9!^`zG_aJa0$2iIeFMhVQuDMv5>#2NRQRj;k#9_cEBnRhK*;x@D)-XAL-;BG>O$p;+d{;Tv(eFUKL)3BEa<kC=xO>hK-ZweRK?eg)Ck*QzP5c5&4`4ej@^X}OVUso&_OiV?L#hZt0<P8lgYOU4h@HL=uZ4rf0Z@iU*#&hr?u}jK(+&PIJQ*-Txy_n@5e3E}Y3kj8{1BXhiSLz9~%OE0TS9lN~9LELpMN+v`MmOAg<)h*1y3r!us*OMjorflTa}N;}W#m73NMZ)V6-Zq4zF=>0LfjFKZO!7Ep*RlgT6|E9jV<NM@XI%(IC<I*o|Hrc_vFRf2kw%ZDz<#^i~Nh_=<upH_MIL4wdNq;P;>A8pl#1IZAEhN<KBPYk=)-{{mwl(i_;9-*a=Vy<&}xcb0-tK-V`h~vbO^(1)_$RluM>*2;P!EHe`D`TUnGRWF0DB3M;}Z-%64u$%m|BO(tL5En&tVj+E8qPn;#e%=&>iG)|O9^vW^bLh+Go$Pt)cZ4oKJ0Lz0&89oMB;<Gn#R6F4_>-?=~Wa_i{Tqd_=M8hUdzL{u<iv%b}bJ0eNS?rv4Pz<nhaT1+(aGYR{PhEzPB9cZjrjN^3t!)W}PZh6wy3^ajzbm#}QLjU|L<4CO*4NB2eL=-8+~~<OL~^|qFih#I4|lO|YY`^zJoT6@EdwW$XT<UiqC^fdt72s%ud@Z>j?#ara4-IuGojeXS5mZX6}kcr?q8mH${W&hy=6Dbdg*K`1()h`f5@^5t$plAPQ)Q!C3hbHewyFvp4Vg$f>FeLPf=8y{BWsrMHY46?Z#Eo1Q|49GB)iD*6azRq1B3T=Wy?8LMuUWG{-PN0Yjt@=I2$7FtyNd?FaC}xJV*^)<7y-KpeY?1<O`h4YH@TGkxhU#xuBlhee6qMkUWQ3?o_5m(XM-x;mq6nnc>EP=dPm!8dFQHPo4ojq*K7B{tQ&e7UO_hD=EI8odTzTenz%+IsTJunx&0vw{Yn6ZsBFsGPr%Xxss~iR6X>sA7I@4Gy6i0(wV`MOyA<*c#@6t^zC^bJ=t&1OjE9_3d=BhmAI=771=_K;n=o%!>~a;YP{eKxA{HXijTvc))W54m`~iO1zYf(H`WZJ64z$mkE9B0Kjmnp2GbZxjyw|1N%WnOch9vhFw}Zu07=<e>7i15)ql0>!e&<A>Xhy5Dn6%hrIpnGPoxKm-kXAhf8PD3FXh3P8n7XQ0{<T-RO<|zDd3>99W5YHxM5cEcogHnMjGSQ{OA72deR`@XY27XKujZds*&YCI(-KsLU|?gH(UP46fkqj7juf{{N^==yw~Q9$0QSFk1@s_bJ+mdu1;vT<dTCXw20%Y^?4Y#WBn{XhT4iy_kp0_`y6SWC4ve^PYu|g0KFgBE-LgxXiAR<@mjd|1Z?#E1k*6pcU@M3c2^XkV}8sKihjAo-_w)ZPP@?u9*(10uE9-JnT@q{06->3(F{g$G&7d#bu%Rw~GCgayII)hjxc0;j!40m-NrEkB12~G-=-THsukX(Q+4fqr0>e&%{n6ymuC421n|bQj#Ox7303SDKn;OiV%p|bqp)RdmxE+UD;o(Z=33zuP7s+SRIGehcn|BG#dxMe`pY{pRt;DcEy}6<e3ayEo(?7y*}NN``$sM^qokqFCESLa(u-6&}ns%-bVZOvmi%x_TF-kXv}vwB(~DdVKSAEN)~T3i6?C77eD(Y@K;ODZJKEZO9|Ef=kclQJV&Bk_WqCT!Y|I0uJ+)2d=DwWPyvEN#EQ%FpJs?YESiMhZBe-V85{$m@fRgTN#P{;6vj~t8XYo@{4_PdvUTMFM9ba@G?q>9ged8g++-&^X$RrjAaE#89yK*j>*R1D(Mlup)7Sg*hAh~hP`K{jPMfW#6ro9iGf#h--z<_LF?kQvZ=xL24;bmSI`h+Vu!VYmque8Nma0cyt}p|g2SqthSp*>+bAL}3+dlWM9?irh1yzR7&MA}Z4>{D08)AwvqqKD!ZJ<R!hTPCwd}6=?JVBaN5f=dMxBULVEAVz?)em)x-5`%vg&U`&eR3U<?B|MEy+}p+3%T*hQe`KrJ72<70kUi5iJC{)h(D^9<bseY>td@x=xm6kt?vuYpMcWKK6G3(?y!G^Z;iA>9cj^DFJ)IvfZ@2jrsckjmMwuo>_owC1z*LsA?1WnhPV}U2su8A`?_~ftnHA~r<IyPvfmS<5UG7yWKbRcyPVVz`@(h03N&hh5~Z1fkN}|g0fTpfk??lzTD(9zlQpL@5BZXn_@O`NUc&CfCK?ome=WKo^LRrJk3ZeP`}`XhbtrJLi32twd>IB)eklpCxjH9Q5F8haKir!bjSZ$7`JBNx*&A7D9ZG06YC<fCG|;~=NCMDEKQh;S$TqQ+i#*6nf+2<?&D=nvke3No=GdBBXTS(JgW<F|z-HG5IeLe&N7H}%k@%u2i%1Ge#~FCGxo6)6ujx}W;93w>j7k8d3v|;FvG`psoEF5OIBC!-{+y0T#dkCm9%wcjZ0LLgly6LuGkj5Wpv;ZFAY(fXg`u5?(`YgALFBVtW^Onuw{yB^im5lMs#d`{>q7pWt&x9m3Gl5iAr(Rp%e{>xgu^O&m3K}k3Cbn@1&X+`Fn~2J4^oDjX=Eh{s8B`9pClsML>fuV9RU?MTLgJU3;g#J2q)p<DoFn$;|WKLA>R`KvBj9zuA8*;*7ez^l`@x(bsoW}HKs!z#<B99)f;k;o8g|*YWFkTnIC`fNE@auO6(KG)6@PCZ97MpLDwU~{1M)&w--#O3I`s*4LDmo@g5Wnp;d0E;?F=VTvy|b=s-$YsEZ%_558>66d(&Q#col!13V8}I<0GmZg&y(-WZ~la^&Xw%XX+>{#GdC3XOufZ|u#^sYto=(M21k4*nQ|;BqFk$lj{i<@Uyar5Uc42YCSD1PA7WYB{u6=fKBx$^B-UBSHFP?p4{Wdmfg%y8dSR%ZY4tltykCXDBhlsIoMBKdb&;5<(GlqB{~1r_G+!_Xcd^HI8zf95eM&-D%MZZ|kcD`I&qL()rppc%Vp)*wBkJ_f1w!+)cJfk$U*xXW}9eWw`<C^vvIs$H3JU8)$ewAzcC8kNUO%p*XuRuRk(|cxcqV;;}|yQ>p;*@Z7+79H$>RaE4WVJtFCk9M8cZ4so2%SvMm^EPNtFt64lM;ra?u@&5g~_ee1!_un7b@`)J$W`WDGdgx7o0O0*Aq^H%zC*+AzyLSo<xRo@&h9pp;mM1`At>esW@&0cn*KR<HPs|U$wr2c*`jBe)7<2@6QU5O0lyUxL`MFkIp0Kx|gZKx{#(6R<;U8fGwt@2qruP{*{eIe9OWY2BhMo=j*pyBrLH?3RdT_zlKuTx)?<UFDB<${u0fOdlW5Rs(zUnWY#+6BWDt#ugG?U1se$A4>W&oi56U()vl@RO|fo}wrpy`gAL=(@*@2xlNu`WISV~{R`2G1PS$Z|OU>5crx4nX7x88JCD8h$`ihWwj+-{wiqF+U(IUhA$UUiV&p3K9k%kDh-TJN)zk@*za}h>bc99Z2iPX|dOh&^1-9g^8}@!<W1xDr3qw(g@b0ZArWOCbok&+iU>?e_FfWN{#t*huPRwZxVcjIO*HfdQ$@X(LRjY@eD8`c5eZ$pKd3VdqUnT^cW{c$f=AMeoyW016U_<=y4*M7)C8rtDqvq=*pCYEW@!FPsfLz0F0Xrs7^P54(u{AOvFAFV9*XqW8HniMl%m~;dwU!m7qt`tJMuRMJ&>X*q54!4=&LgS1*g1ZK$zrglJi{0urko(zxLhoAC51jD%{0(4$hB7Zcx~f2~mX(}xHsE!Z6}hDn6^Aq*rj?3=R~zKNb=8Fr^=jE=<{#Q0Q(FFZ;cSVfaprdn_eHdIFpD|&jRqnN4>RnxdXyF1LQwB~N6Ff%NplPAC{(4!J~cAHKo$DpF|E)RN5_B^xf0<-SwbXF=QU<iu6H)e~c*I!I0O>Eo(z9}@ib9o*@@VwdIjgCeGIv|W=Y+Jy5!i&_*2r_~M1ZsOenIxdr7x3OJL|=nGFFpd#E>$T-;WvH6FExwJ%4Q`*{IQ{eDl&;V0rZ%|&bPfW*3MR>1a<G361sv|1%_@o#kL&o+kxc;kfLJMQho}9R&CGL&bG5{qwnyBi-Gg(3-(<tjB}NMZJBptpYKLD9L+xs5^2M)unUGu+*PFW$y*2(39&+xNYKxROqGc`4%i*gbA;eFidvp+Stuv*(#)!rG(ahA%*=+o&4V|rjL4#{E?ryriyBq_XKXEj%sd?5VBx$;+R;AcgSwEb#}QB$oInt$3k$^}fY^{8U_Z}14=KNuQ<jK<xcU$(Ya?@TS^-B70?K{$ry)!?{)`iH=a=pr%+&y6M;%*?x@Om6hQp<Q<qyK`J+P!mrYInml=WjxN&FgzEIY9%DfFk61*6o$U~z+?k@RF~eAmQ{Rbd>QntQr~5^+;Tb#_KZGo5i8;m;2fRCOot@xJTo2#hm5?)23m$P5@dn5hYu1wLOvX~1dG1BuQ^UvD2ca5%!Ks5{qnU&IzS@<PIW`-+;_b$6^gQI=h%T(lab0h|_M(=u-KTedt}(SJhSv_Sg^##~I$meal$?Az=_>0DHBOE%v@ot2<k=~yPZ$s~;bhaOYXL}S7A&JUaYh4Gf#_e9|&NF5!}51U98JL%Mj>60KG&39z>R~Qt14reR9dnAIL!pN@>bMi_K2aPK;eY?8^jM!ag&L`Nk8sXr1zX_(3?kD%vAF53HYo@)IldJIps%GIMCNQb4x6B}Uo56foW3NKalPjQabO#{!;g~^ZdKW`auFaO=vc*Y*%@ig=*^1Q%ZJ~h}>3O%S6V60Y=NWcb4%ZUxYY<@(@nY~}$5KcpAiZfNaOqE<h)OHVOPObVDtm6w2a8SQvBIXEuH9nzho^2~53VHZVDt&|DLXI~$I<iP_~^y8J4S+^DJsie#!Lo8YPyZ^^5kK+)Ae<ED-jE^^k6SK^*yuZu|0Jeo>o~5J9%OeT=~7}Aamvv)SK|Rk(@-F9+(|0I2E$N`la#M_64vM4z=+{7i??(UqPD+YkvaHBqf+!>Bd!v_kA%Q9O`4xEoPmewUd!44^wk*wPlo#z97JcK#Oz<K$#`6;~#StY}`(6RAz+I^j?QfRu#?2GwlapbXfrY2=#g3N`q%q5RCe<BPZUtqncqT><eue=o1kIyvsNw!u1>n%C{{Ten+;|)vz`5V?TFWr6?UE!NX)dyO`sud92~Hyy7NTg!t`J?uLZ&evDo7JI2jbl3RyI>&_=<&&5*r7?HkzCB*^jQM|_uRprpwo4`=mXdBj%w1ETa3*^L_S34oJXgFXj96$vJ!<bKL_}pp5zzSVc_avrxkWp>Fs!FZx)?8ed55c5<tixP$`kmz9j{TlnjUi1Ak~Zy3M$?=|_Lg^F<f*}q0HT0j*S<#d3mEpgFTb3l(0mbSP@$t{BbN?tw^R{%c>eZ9+L4t%9aThQ2#u@qX;>=~-|RSq(#?!?C|U@@>Eg<gX$|^VHeGXq`QN7kr&z~)ded-eg=OG$-cj**@I<tYFUum(;};=dcFnq)2t&}=m=Bq}G$Bq6Z8Y7i^`UFM$smlwa5PMEkg`+^9PqDF+>udCKmBpOllm>J?0)ogD~NySiW_F-uAwswcr(ZI9Xv(Av5Kfmc94m-Ksi`?r(htoxL|JU&}kQg!q{tFuGpQnr4r161sJ6o-PpqWxR90<0Tb)JbQzT&xj*FmcTDsq)@$S$3W|P|=QSQQ(;K;Cfs*uA5hUB@a=7j|EgBY$?S<SU*5>hAsxx}VMS?mcl4g?V9Lgd;z2fC{yeVIPtDe7Jdju@_Q2o%&U;>7wDs9@PvsumNymSw2Xac2fo^Plg(8jzmov__!pXdd<_U`RQFBH@LV#=Ag`uCY7VbbRTCI0Qmz&Ddo$>Pso=!6?+jKl}d4rU1jQ0$<lF%T$W3%+;-fRa$B{bFhfouBm{6-cjSM!yY`;dlPE9jB@4!U<&UD8PwXu)&)E#Ap~6GLN|L=D6u2#^$hCHt|jjh@%Wxc>|i&qs>u<xwxegaPRYR<pekIyy_!B!`uwQG-L};`6?z#v!!ApHS%!-rlh2`tHX{)h@9LhJi<18bWySm$X5m4-(}zd>z7531{>KHd{ydgjW)XS;OPc<nH6F#d|E`->sG7h(WY%$k=Dj=0=k%t<|KLD?pY84!+r66d{Rk9)$Zra5<&l#%e!|uqD?o3RH50#wG@USC*s|w{CU&HNWuywWm9V4C=;HoXG~3XRk9^xqo9|jcI}_1Htd$%NNrkQ2#HMGW9BUcfE`jWJ~i9`4j0?<tf@K-(Wj-aQIWH##_&gpEC4Bax)fH&WrhSxsYinc@oL(qqnBd5?t5l0s%`i^f!H1+lE<rL)1s6ggi<#p*iPDg2nT2Zduly1vMg@a;2Cv4l}i=JexIfTj&A&>5YM0BielF=k;WNVsllMhMuckcxhk+=tCpS`{EipnbqY+nsGmz^&)Ot*T?lqpsZf2^`K#A?5M(gu$<F5H)oD#Ny5#6|79+ctoy$7f3d$8y+_p|JiVGKZUH|ZE;s2%2ow94qKsL1Y<Wbc1;ZYfY)l8HBs(t_*^my^Q=>9A6?sD;TilLx!wz;p*Xr?k6Ads)E&~_;)!*7Ynh@P<-r-;69>6TNGyDX2*LIGeVx4@<Xx>Hon2|UWFcU6WUgJYlq9hT}SRe`6SESxtYNKeTtXEr^t1=UIY3?{0(<xQaA<Yj1_b?J1u<Otn$<+@#6;H<2n-#fmmU!!7-VCNb2)oqfW+)ugiw&_?#gAxJ37Wx?8sTVV-7hsS|`M*7`YrX_R>q|JtO@^440NSg<XjfI5tib8MIj5{0CeDV95qn=D5W}JbuN7m00^4Am-Q~BG7ifiGwQ3_Un)GkZW*%&qLBg!SLSGoLZ!mdw)Xg4R{&>1k5QI3HALOtXG#X8neN?dIRl<u>?es%WZF>7?4I$F!YB04xRBq;db0r}WWskZCG!<YEgl-g^!i5U#$LqT$B^r6G8It+1M@=cLz}mIj(DmH7=|LiN;pbcNvg!eaY+`-mwV0XhBzKO`aFL(Z_N8cp&@>U(48ixAY-3x^<r!>tO0Avz0=%M<W9W--BWC@H`X+wOb?$!Gxe8-)cfSdx;kpb68L)E~2Gn*fXCC&l2Z@RLkaO5|;3Km`pXsPbboE*$o5Rc5LskpxH>@y&3S_9OwCpkvN2uwm4GwYjliDhw-DnzRnaiPSj<RuqnTf3uFzz$Kd5zDmV{Suz>{>eUBdi_)o2;0(U;{}z(VP7><3odPi0;c#6nU;~5`!eV#99Ii3eq&ug6jhGNJHgOt#ea!@(U#<R5DBOM-1OtYMqaW6Um|JAqBK&m%Z+@$kIvEuQN&pO#opBDK@{VRHZiF8~M54WHh_mN<=p9Xp7eA3u4qcv8vcB?8mMz0)<2J=F28Fie_oNA$=?`P6D&Lwc~WD!<(fa-UV4%`iFuwh<l#z3;rB^J6?V-M~~qvFk21}2KL!y1D}JTnl=flx`tiwgx6b&KF|E3<F#%aE*Xe=pT=D>|EMrzh%d{oMpq}cyz|_PkJP1L-k-22klV^KZxY<fyA!<49FML{E@qpA>T(roa-dz&iGauYHYNMRo{LGRHwVMx)6$K3Ji_8SRw27>eoe9gNHW$QC=8n3cMUrb8bL2t;rk5bQM<$weZXuskFlWphRo?}k&L5V4)7iokrY7J3J!TrL_>&8gD+phPlUom;kYn4*3_Q2S|wS@jglG^L51LiS0+(8*Fhc@M!1TFBFO#rCiUmb5b^-aE~>tuJh$ox^C%iAI44f5aow52#|;EJ&B3R@TE6eO1JXW$awD*@xO?1NGLfE52Z4xtW=uSzi-}4C!JR4m9k>p?n6-~006%!}E=D{obLYE>?lJ&P+t>kYZ4K9N0i+2r46&m88hS#%dFfZkj_3T8)-X{m5j{*93`h*P&1FA`P&D(>3zdMEzRG%2mXU>7k^hOf9yTC&&0jL59R)~QVk~NIWFUHQoxE9hzUKg0zVQ=Ik0DEGi+zVxFc0pL^wY0$X89j4qHy&2+f%2r#)1MLiG7y>%7e=&MmAXwyS!Ni)t-e25J5>H-PUDb2qdZrd<e7!8@HG%T7*Lbh&o<>$PjSh-Z9kLK7+f^ri0Rb$Rc~{2jPUAD&&!=kYX5AfDE*Nd;+$!W*QS1z1}<F+1qyywV~DkX^5x8pOLy=qRWZI8OXh=6F<%nl${b`2^lvZ`dJApx^2*h-S=@4FGhkc>55LIXIua@4yI<Z>fsxRw*qgS@fbOd2R1q3JKflYmm#c`q3r|xc&r{^fpFS4v<P^1Do`3?^)Hn8nfHK*lg*dbp-O|Wf)b&vA`1qIj=&_meDC3(u*$^k?C>8_fV&#<zcTNkf**vV*R}!Kk`pVd3L?lx6x_g?(uF(1aOBG2Dn;y8(h^)?fj@(*e=|z!Zt8HjS}T?6c0s~;e`^Yx*b?mo3MYw|kP!s0t_+$=Y)9SbH;M)w9h;VKXK*C~9GUMc85Av^tpug}-jnyZ<1?^Yg)`oq7&PIx^#S->9~;lw@-0UUqULp>J);Sv+acgFI!9oVMfOk!9R^~R0oMmb8mCON|DhlyVyN~k<w1j)<Afez#WRH7RE9V`Pl_?bsJ+or7EVB=&nPsii4k@jrBEn~1<p--uXQBZd)fkLtfu1IxO{dsg#7*^D`TV6A+;>j#7pr&VebJ}S+vBpj-pFRkmhS~cKj`Y2{dQcgLx@E+l;kjtUB)9Jtr7vEV%rh@V3hhCw8hee#oGDIdvzs#AM_Jn^H#7b&Uahl?{AwFB54F-l!}F(f#S$;dbQkl&J<cwrnhxRdmwZcm267Z5kop(YC<?T(GpCOq-dYN}ZISwG@FaVQZ%bw^g-dE8!0wEgrjOd5I0pVat&ySdWO3FDuZuNddg)4(O}Pgw*hCojUQQjYz0@@+z*aG1s~@>kOfJKvKUE@0!1hXfAZ((11Euqy}QDF8VWv#ftHCLKDgUjOa|gSes#97i+v0FQ9aT4|HdkFmc|5;{eyV4GNclYx<Pur~!l88I~zKmwIe9JnJf?5{S`c(?l*V|N6as8+$&$nsYF9m)%Jb3+-YbOe6Z}bB+vT@((#_86>~<U)b$^njx>L`7aCVN4*y|?kSKrbTg*0HQN_kk}Mh<jbITM@hoAHnAElW^;qrp!$CS}yBB_SNKyc-0N<6yC=85z&8c{&z3<e{!GjmD)x!BXUj|wo3w*v4ayre%lcWTCvUBn?M`&%eMT)J{T#g{PM4O8Nv89-OSuha2)hl&QP*tspC6Q;ts(+`j&2zImseqjcTRan;fFkfUP{d|7Lymw3rvEjJ$cLmR)#tJ>{7a-j=?eQ_PpBH!ZJ31{Gqn;oL4s`hckGOWLBN7)N|XFUh;p9@KwuTJIK5}j(6v*sjBQTt<I;j7JrY=t$vNbJpY{0StXFKTZ6PV2Ev`L9<dhcF&Su+LXmMp@FFV<GT}~6FWwU9sbIog&T>081(KxUVI1k4f7w$!TSRT`xWhHSpjv-Hq332Bd=M&dW@rbeeWnw@)#^x^#h?{>ImmDA`8%#lX>h#P>rt&v??MJ}bcHw#U!7HSPCbr&q21$|lz+s0G;{oHt{AZPqu#zNX?#os~pw0{Px}B(mY&mN8FHBpw2k^V>!eMy54JI|xW#aXG)UYpj;&p-=m}Iujj8kLv)N1P~0dr=HXo*U8p7Gh{!|ojRw3kbw!=b2wD~bTwQE$e~8Z||6C`!keS*kjcFBIw(F$v`p<p>fU#Hb;c82}yqx-*Gm1Eb9qRMGctli9d=(6a7t2`^CcECe0JaNF4r5an|@vTl6aVk@V0^Xp8GCZXc=7!Lj|oxZ=pppNRih+!B<>?d=SJ(1_YD)_$79i=+=4f8VYalz3%RceVJdofD<@rx4wC+3E4oKBq#v{UDN@GJr*P5T{~($8n4H?G9K2?eufOc^@+Sn2<DI)l1tM~v}L^wy7#&}$ilIu)EHo~Z?)o)|aNtKl0>jA?*RRa43_>(!_47oivtQxZoGJNp6X)<*9LIGit_Hkn-=8`{ia1dOusM*L8>zQ)l@!Fi7iV2-mxMj5At8?|Q2@j|s=kE&i(kmT2O!RE)}U+b3^Vrhvsihg%kTIJ_?zhXSE7m7mc<fWjN=B*_{C@4ntjp_K?fR@qhV_9<^V2Fdg;5<lr&zqziW8-RhW}=bp+P{QQ>ylu@2udGi_b(b*hbLj8WblD@JSdG+L7UmM5r<LhCg0{zd5t*`q*ejqVdG^z0J+c(b>!6r^XQxblrc{`mRj&Jdn%%=&<Tqsu9CMHn1j2dA@X##;0jz_8c!Q;=>K8TNf<`>C}lXd^}#hU9w`{>RaarXBA7Q}Dx&mR0M6!Ms4L?`&8r0<!b146r`0Ge^1&kqt*qNVPmO6w1GXF$Y&UMCSvjkr*s8JQQ^qRg04!KVgqmjRe?Vxs!h4bFpkyFMbp(8c5U}K+G`rRx?<*fg2*SHU7Rw!#MR<b^04r}THr`G0&rJscz({Rli?=AS%+9od%*X)U<=Iyp+5uWaAsf5o4L_~mm4TDTfo-_7{Uib(3rh9<Egj>z=kXyY&utzYOxj}*5d6GiU8iX*6&B<lFs=I_wsXs^N#Ma6%3<ryZQ@ctn*`)tT3t^$X=2J(yD1LJhrwO(CbS)(YYlyjsDfG^Ab0IK8!sV+#8DziQAHv5r1}VTm}jjUq2pkxp%1Ach{h#rRn}0ZM}<+!gJIQ_J;U8TL!rBh>tYL<$@MXh+sxVSU{wG8Hf!iI&mQHY`TBFBD5P=NehXZ!?YvDD97Q1t5^)@zc<2a=qR<I*^x5MSg^C`Ivvj?=;B1Eu?yekEQlqmHDL<DhN~RiPD=y~4Dp2UzO7qRUBgyp)WCT7cNe=SWe&}1kBCb}{$F>M2Vj03WWUsmDZj0!@sByd|L~K0bdU7iN{36OHO_G?#-A?AOlD49=6*dF%WaNOY%tTh|woKZc0IX|gG7e9rb+AU@ZqYTI&DU57ND0Ov=;lQ|4&yjqnbQX9JtY)qf`lmE55>(_CsD-W#M8KA4pdKdL>jTj#n!$a&js<V3{i^{>0aJ*-OH;7X~37yE#55$-j)u}kEIjP0*$+XI$599_%?k2z{j$z(fhLU(q3bjWVMqPLC48}(A8S5kG`%LEI(-HFhh-#ElqfgYiQ)n@_3k7>O$La#@Kb&0~eThbtVL>2uD@g>+CAZQFhR&@^rQ;x*@r4lU?w?A;`TqiKmF&MK>l{;R6uK)zWIQqR(E|U`!w>4Kl^J+Aj8URjBiysdVNtgw^7dOO>HQ*VSLibUnmGxBH9|l{ru8{`21`(%kiheQ-dwe_#eWQ@zLSWd-<^NYIW3{JGMCv^WHIw=}g#&_oL)3;_~1Odc+(*+BN>8wgWfu6_ao_M+bSk6jP<UaLsdxOh|-P(KYFJ@F>CS#Jat^*U)7Q#}$Qs^{Kpc1fbOE0%Fy$jq{bj;&w{n{_wRT1M4+C;NQ&qB2cWO7dYD<%qpCqf3KvMLZSF&kB~oW4-|V!!2t4j$H>gl4<0PCEv{wms9a4<wrO8%6k3|!?+=`rcH|!*Y4)B6?QK1G?E9~Be16$Bn_f_YC)}2rV7Fq?;>_U1S+|7FKn8{N+er5>1P*D&LdiG1D52*$M4Ta!_C&#%<O+J&s2bW+)kNq^kf2RRnkEVFfVH>HU42I?&%f<+m-?DM}(uuH*Oic71uj!Q4qLkmU~<V@`+$~WJDZJ(hCPT3Y8g#`8TLgc)v8^b`wst4$rVYY68~`6PJJc?yRd@sw{li&_z;58Q!fxVR{Wt2X5>NQd?k7IXbylGT&!WpIQs*TfvUn+zN>Tf=$QsuyKF~pw#(#CFK`-M}@QJz&1)wyKQ(Yb6yztW6Bphj+@}pMUVyC_7xPHeh{=;#eg|HA7Q5*)Q_}u413oSV>ZGN;DPKHdJ7C*Y)j*`1Spg!w|2vqra-i-cIlH9=R<}{CN%m#%T<2$H1xs4*1qbov|Svh6`3i3a%m6Rz&LIVVPGUA%g|11hg(QPYib#-S_avV0QaXi>+s$rFAs<2S+}W!56T>LNfOh|U)kAkKl!{`ccXiC5dZIRBk`PO$5Yu!Y0c-f&H0zmUoF|pAS9T40Zh`Godn}aBc~BZ%p&){3flM!0?JOtP-fZ8fY7M;0y@gjWZR5I|F$&jP20i=fO4deqHfG_dz3l!Wsd1*%-aOO8ghNg_{b!41=>+`5_`x;Dy+bG#kRfw*G+unuOt}EazSPzLDlZGQz*X}+7bD2P3TADhZQdkLJUz*_w*AA;7bdGY0b`74N)&$Spbn(UjYIoPAj}?=Bo0e?xE0O1v5uN8H578G^T4)_RTHQ=z03FokW8wa;2r~002;dXbtP`pKc-iJ}7_cR0aebeG0rJyB3;hdS$DCt|Xu)K3(jMFy=rE7VjWAi_QFzi8Ml}fg+_P9k3-RzzI0xV3xQE7r9+Pc*inSj`Vy0x?3O&AP`xq4OJ^#i1Pr-PTB4>^I~Q1OfpN~GAyM806+om0^$Iz0IUGFl9iN>C>=7%w%*qhGIMRJ==Eby8D2YgteoO-lu2V8H^!N_?y1+FrhZj4t}7vm^<^in+wnsqXV{_!>z<oWosq~-dT!C~jDFa0p*KZEd^j|i?0h<_hEKS#4cVh=jzT88bN#{85tWe8y_n&XSs-)Tl+7Njl4Q~%8gih+3ZoV*j%Z%72g4tR6!w4*15N=65^PLRkP#t*0TT~QJlH6JAwfaL0s)T$7$P)AY@BJJMQyO~0Kh9&JW9AQVSq#}v>x=L9u!ansGxy@g8&8rI5-3Y4K@N}h#-KWA+)(6BYEgbN(T)bEHZ}+s&S9QU7hj0W2Z~KrrCP3pCVO=(-Erwq=)fmt{J6B<{YjevEmxj>1^!kB{xKL@*a1alf8FB_Ay;qQl7cr^qXPr-&F00tZviSX8y`1Yh_4Np4}>+(npfaxHujXp2H%W&u>yDFO7;6C+N@I?=L19DxM{hel)z5>+9!;M5H6LZC?IKsB}IG|ER;&sfrE8+mspE%VEi;doaeTpV57=HkRX^cdpFT(Y!vieJMHJ?p6j5>`!vHQGe>4beR*^oqpwa#<EE&N249h#ZoiIW*53M-_fw`;~eRo(Bm^8GPGQ*sv4W}M^#D8?sqbtWwIVLNrv;IlRG)p@3NLHc4Z@0?p-=k6h6kRPnS$Dns}s}ok>>~#}&GhS3e%j91?pt96-1amCQ8eDtGPtsUcF!L^oFR%}DoZB6Rd?IXQJiV+I{_(XGBkhoR%^TFJDv%qgqdWV}Vj?DK2gE&f)Ibxiv&*~FSmJuWP(W3~1TH8H+!L%X=AB5`JD^4P<=Iw~WwrrKp$^Za--4R2^3R?`YCrONo>pgL<_RW*-l?y7TYTVt2*`-+H8x}#l6s{N!!IPw~Dl*k>DSN*m6X5Pq5CO739e&khWZ`AXdj9Fg4bM769tWB|R9ql3B@8JydJ0kTNg|)0B7*jVk9J6x~5F7|gBC&y@<_JQHQ6Hg9;+$V%s$5a~V3d8*v6^eqa-Zl4i!Yo(&E`F(^;Ed1`s=Z9^ujpk$|%E`i>{H%iFV*EER$ug$Wt%yH4^r-brwW4g#iyJ%`uTD+xTbRCMPG&NT=5{U9hMf?IhhYNTMOSh&rUFPftNezSZxZ808Uwn&W+!<j@f)1fQyOSj5!4nCM#tYA1EJEDNGLw|7E;LbFw{R_%nDz;MS28}4Nb<gvz#at~lLIH(qwS&)cKTRIP36o5HazW<h?kRtZZnW#Y(TGcMI=Lj+6S*oQ?7?-he|78J+l{R@S8Fiil<cD%U|BR>mFxgvC*vag7L^E-a^sl8K?ZLI2lI*$ne6QTS6qm|9?Uq+429+HvRrFCF!Ae8<iPtXPwGjANb@nS&y6<r+9RtHdLOn@TZx?PkP}618>}lXpz#xChwhQtsYrEK)IdG`}E1tooY25}2Rit#exMRLe^2@VZMe<7mC=V>-vIbVzFz3(}8zqtM<Y^6(Cb}oE{!Os_ZPv%7#XvJDr1N+ZDNU~2a+7egS@D(oKxIX}LV>NW6{=v=L~QP_`P?H&=j%QEc!v3mXyxY}qtd-tqJk_cU*k<H8bPdGsj7_V+tE&wQ3b|d8oO&aH9{r)npu>8@Tgh^I$)Z_dQD(7*bfE_V4xEw{!JUW4hDflFnax}t*ofQ0Z906E$#rZE)Y-^FqZ;vKflmp<qU@1)xHJWi!T~-B<%7eXM90J5z@-Y!M=EL+g-TZL$-_~X)(VVV+svatl}vcd+1Xt3yZ^gtz;(vwVn$J<II^rn;GPns7EoCqVBQcb|QQ+v15KQ-b>$9ysN6fVVehZu)b=VTDuM3W8<`pQalP(tCE=^sU)BW<yzmhpUANp*9|J`1(D+p@+PfNDnimlT`}EO$-_I2Pgci$3fhvOIA|Fz*$&wM$N5BFbJ+VqBX$!nmksbM1)0NNz-TE6wyv$XaHgYATFm|(0p1=cg0Tl&b2F6|n)wvUKD7K%J47mqy1t@xkC6mA#TO1cA&=r2LkeqC7wH2bmXP)-zrK2r$KS?e$I=>Rh5|EwNCI5v2qmTH+{1n|rwH;R3G-k#MsZ{b?BF})pBvWCFufnCubiTg2rXW|pt-HQAISqT)`cE*zN)ddF%zUdg`LAnzFY-UM6Y)m&thZKxZFnoe33L%^PQ3}NU%_4MZgqnke$xf2hmifVK&>=K_vpUq4Bx%ovHXQU3)Hf69BM9>K0_RsBRn>{HR(Tz*TN*BzICSzq2a-*Z^vUR4fj7j)MPRIQ|#(LAGV_tPl!``!Iqju~-%z%MZIP7ALxUT`!4L#CDuq!o?%oa+WOa7B6Q`%$q`8ZKK-)3LSd+D#?3nA!4Zas#@l-_!axb7%2Q@A9S{o(axjXQ<*U5#daCn3bY73XZ2UPFOz=7On5wqie#$S7k9|nT1|295e;uK<pNgc#{u%<I=G}RZdXaJ=VIjlWgO9;PfLk%kz95Dk}5<0002f#1`lq!9w(I@8V|U+%Qt_jg~lf&4JKZ4DGzI;-(wURh>$D5$X@EwK~zo;1$KjXv9SQ)U8o$p#^Mf~a-nI{Eti-Cba>`5mkaGy<^I~LF9lV9z!(*z;t^smnYaSlOQfgx&^D_+S4<LG(L7arfftyg5<qXv#5Nz(FczrT##+wEkRd`6bDy9aY1?>#^retwx$-5VW;!^YNM3tol~wj9sib9!rUD80`MLu=*vMkl7$_AH^C*i}YMi8_K1+0oF<!GkU)njaw|ZEb;$7+;S^WWVAT8BhqD%7E-Cw?T_DeKlSp|A)ftEnYXND;a^K9G2rZueMIqWOnQA7-eCCi@HBY5ef7)@6U2fUC@ARJ?Y8<A3hMxZh3h~TH_f`2v!Ez!emcX;;HVxx;e1XZstqP3~NupFP&`VQ!jcA)Lr*H^Ykc06dKkyA?|?^=r?t-CY55;DZ2*LW>wMBY>=s&!?FVO+4aKD+~-5I1~STB;ejY>t1Y9TTgH8|2<*e3Sqs`a*XCY~=HSR}e<r`qK+$xZM=K6K!b6m2!kC?k_fCzHPS<)%VMzrNIr`8ZOT?KY2B07;?Y(T&}=~3yMKeVl--rl3DUW?861c_hc)2fZGXzx2+mI00f8hYMVYmDzbA&>$FY;5~Lkx2{SmFYt=1l#o2u`8*mbkFkm)B4=Y>rsUrx)Is<v;zRNf#;<7pC4+9h&XSkO_)VxZZ<Q@B?4>4KC!U9Uix?4{%1d8G#p0XzYwf5UCH0;^3M^-6imz|=lyVO<O2D4sI-w6kKRt3rx#f{p(qUD)nxT$!36wzLeXA<z)0p$T9U$&K?zId2f8daU~X`gaWc31P-w3v{<>YwMWHPdaF2>K5pb5a$ijBe&-Kb(q>76Lt<DBd??KzO~DO>bk%0>JB6o_0|+1l|1yUuNbGIxOcU*2*`*dF}M#B>ha9N!lET?Fx0S_hB#s73Cl}HYFMD5EHE>m4K%F0Bw6*fJwCZpwTt}v(L3`-g!8$wp%<|k#nsda<bx@+j>gxgnLzOJE_(RBDBbLpPR8=M>xGv@Z>*YU>gKsBir`FPk&?sqaB}~bqm=Xqzc6oC=baZE-zc7t)}}=ua6WQ#Z@4Zpy9hEO-1lDvnvHMrIul0j;VG9mHm+`Cbx7_=M4Tl`!h||nSs-DRrEe>z|)C*`JT1&;edQy!5jEWA7M#?OeO$N@s#vy9l)$9|8IiU7R#FP!Z@GU{UIMx^HW@5XE$6g!fe|pz%q;&Y0iRXQDFg=OD(LZ@DRgdZSS~d();U*HZ7w56kmwdq1fTy1?1PXbO$h}#O3K4<sKtUS#JSGO=+Zl0KXqnJ0JGYji_4wh<&~lp0tW5g-EJ(1WqN_duvBkP7O*2OkIua%>=A2!IaL+moRu#pz+Baz4ANE&(g9Q<=`uwkX9jyTwMg2`<4pbEvcW7oMtkjcqk{6L0oKSIZldRfswgsgNdx--z+#Kp#vQ@u(R#Q!FbZ#8A^d5n`-DMxr-s&{3n)j+Xceln%YNUNataqa$boq-=w^6o75j#Q8;b-{C4XWC&Wss7a}yiU<sEsYZIgPXIyleT>$o~BKhPp@g}W0wo{P1BJk0Em2GQ2YMkP2Rs_T)WQh_+lH$d@MZ;LH7TVTI5>a-RXr%+H!fn~1n{7!Vsw2YLJiQ|8xVL;4+ip1@6tTh9OkeIU0d86jp5UNC^$<pf{Im*>raXvnnu8t*Cq(oFndVYr<~X?%ltho2%_jXT;81>nD^Ma*T7p$v*B%cshqT#B*z*+Ym^2CB;EHwrtm25Qw2EBdm~bM6ULkid=D8l+fpWLKFt&jDjtFaJYbsk6cPP(&BnYuhBbq6$x&L072wj52ryUYuK|+98=~5}WzI=3x@ITVCWDZ8~tV0U))vuBD<}p79b^#oHcrc@SZxz^0q_5vZZo^?wF!R1q8sLZh^mdjFuIyHbuPJe9i9P<ksSKj|5qfUhDHlQ)gBBQw7ZM+5XZcCY!$#g6BRlrzlW8k-dWPW(?W^P_>cGq%>(Qjfosy4)gv@mShrvuCg|^GaC`ad{d1Qoc?=_(_A96D500eu@^<f}YJM~+ZkrdESTk=d@7Y#vi<AZ;aq@;pvP7>%P0|f&)F!O+>0Q(1v2P0zlKeK4ok=IV+@=}p~r5XO$a;RBfLjFXmt`>LYx!WFcg9wA`aZkSM27p(avx|R#@MD^0L;WAv;axQbS?42qD3<Pjr9uouO85xSeR*#Bj`6J>GCgo%Xkcv@6f&a}q)TDvhhqh5gM6kmX~y)uj;><cbE|ssyB<VeaPZIqyUwJk$Sp~{t#D#QK6()w>VF#Q%w`79TI>L-Ozi^C44<U9gD3MIBL4*;lk`V`Mt6VE!YB>8ZO)1PSZH<4Se*O$)z;X^L5w`ySP}cYI$+vgnn}4QX{@Z}xT^nENI}j@fH4%$XCzCEHsB}Q<Kob&frC#$S`)8J6KC~vvb{M6e)KW`yLBrewP}|m2iw|k*#EJ$ln_=zJs`ml1jJ|1h!T2B*1@}+VY76iR*j*zz08;t4v7yibO#btdg#jl7>-uwc=XWKesEz305qmcyL=!Pfh!!RB!T`r!P~qQqrtASx^^8ayd8D~uC2ji32*+jc|nZb02<p!7!{xw6mnpGF#!Pnc5cetgg~>nDlr0s0eAs^0U<3Nj9EJg;uDFPMMUCLEL6w^kEdit(&K;Ob=XZ=u_%JsRxUydBxIMkm<<ue665QH5F4c8Eben+5sl;H-$w{~5-JPl%$OcuVH%A<XT=c-n&omiFJmq?-`2fcWUAOCf&>S{F+Z%HsnCO99eyecHUAGevRu`|6P5Tk6Lc5@|8X5zghw_)NGISLIO-F(i62$yJFde5fB^BuTU}ZNR}Hm7XgPk55HwPrSvT|92a5!KQjRHZSi}H)$WDl98XRDXO%NyW9^p0#Ucy4WAaVe}D((-}+-#z5=((@gkR|T0+x}(%p`l_v6477$XNFisyf7z3<x=1}VKD<~dTC)oIFqnQoQ@slbSGblHhO7e8k55)G7$?9LslVURX8(IT8$`(<OZ2C6Wk$ORstQ2hJzD3(OHqj^nc8w4EtUI@KB&9jQc@MA!bzj-NQAs?7r3+<8ZFjE@HW3p^=lRrr2ZX^{vRToCpSr@SXw)AjX56eObg)kEZ8<o@oYN?(%#fS|YEARnFfnXga+@j0Pct?eR+znW=ia$JA-@2+>W*Otld#$R>y8ezPK}L}jK(jb3BpDVsH^aDp}7QZDr&%99MSNAA}_clKAD?@2K;M`aia4eb)dOwVOXh-Atxc6rR~LwJl7c`~6z)Yy*jxX07Z8!`x@;LB!6H7Fw(Kr0Ya#&Y%|QcnA|<IkqQhLy_;8Omd1$;=#{4UxkENXL``XFmgD%Dpi`c_!`3Jh^PX8;Y;?+?dmAIO=+%#Dat(1Z9Xw!`zq8U~?v>X2Eh=3DKGa8KVBScWBSlT^$qQ%l;2ac`oxv_gya~_z|(BGbu5MbbE1wC!7<N3m(Vm#Tf&u5n9R%p&ue@(?HijNwPu!ET&Kwy#JCU3JDbYqh#Nm<V^Mi#ZmXhSBJu%HeRTh**ugBNf2?bB^MJ$O}3?QPrsN%WG1iBuG71aT>``jLs8B{nc*DL?ycBfP<6>C=SO%^)%=x&!XYVnH1r@0Gi5~}GR|c}rZ_N$SH%}!q6{CCR)kh~#NnV>Bw868#NoOYu7fB-O|f{puwG-{v&IqFvSW1;of!@7|4>npm}zyY50Y7^Rbh`mGWFX^%(RU~w?&h*jF^b%jih#zJ$SN);#E(=gP_5aAQ21uJz`46I(Q_$j%H#ZN`|otW+;<6gHM-}vD@_kMB#*{0zm8?f?*maqVhsxO|UQ&Rey6hM_tH8zC}cMt}-l&(IWj}7EDH#?_`8R3rj8=%1pINW1Wfw(Wjt!hf0IPp#l+t$Ry9gA3=vqW0z;%A&JfwF|!c6P$K%FGrd&JR}U)_R){nCo(d^%?bq-z(SMjUNW>WC?qo#qX_58JrC&>?8lj9#1d#<JBu!!x-Qi&eucHYuAq;U)lfMd%NOB`)hlH6%l02iSh7b}avoNTjq3Kvb>TyHdy1QuSgxSB|n|}&w&Y1ZgF{h>z+Mt*ScPug=i}aUX+tD?FaS_E#iwAet3;jDZePp(f;88Y#`w2xTIB15OA{=2jEqy@~LhUdR0SG1-yMs(>Z7Q;GU&EM%4xL~rO$n<#kY_|CgccQn&xnYJb<jVT?CA{8h=%_z$ZJ?zkUlyEO~eImf+G@vlor#8Oa#vw&t`?uU`JTw>f>6*ODHLdozR#lqEbM~!(_-<CL(CpewdCKh9A}hnHWMEF&C#{H0fkS+K3q=cxDg+#TyPIN5cO;l48stSZDnDWMvej<|PlAm}8;L;@3RFM3Fxg10^zInP6vAi6HYinpS9Ift7bb#{Q5G;#vR494STmSN6C@jX-9$Z46P;BB$5tTV*)(I6U@aSWS5UVbj+yZ7-?<AK?o71!@Wcw%0nn!lPa;-7j@a5CydyQ?A}K7YXSDBNQ?X?eJsHuY}1WcvOdD$#75v{VTBV8z|u>gm<MJk$4^R5DF5d*#{wqVv%izr^Djs=eNJA-YqySweXoL#8pVFA=^kOc8cX(l%EKSU8rOXjm+x<bEOFYNDL$eVNo9FdWHZ!<bVeh9~TG=2gT5U6f_2e#SjR^a0UPk000aCKmZst#0N*L01OF9wz!eR0{7OJd48LVP4OnTfN(5>7<pNQv^PEtLF_O`mkXQ$T$}9<6r=|?ZosiC!JP=nKV3x~`&=WW7C<&r5Y9(IKrRDCAHJikB9zlTZH&C0#vek;;u)Z%oZPTRyl0A751l3I>Fte!VES=!BPyQBzvB*Z?IOY0m;8bF?zc2(AUWdn#$yHOhkA|8wFO3I>tPTdepnS|pCB3w_A9#UKHTsahTF471#mI^EB;qxb2B5`15YhH7L9}3FY&Mj859;?@fHQ6>Pp6RDWedc`c$@#WSP*4=m@=#PhiBEhy#I&t#@kysLdvIh)2}WMhq+*bC4sBz`~YFI_^?SfE5=)Nx&=BnNF)>XK2h;J`6bEHWPo&Ol<fZCX!Lx$mOUHIsR1&o+NOH>RYlm@dpG^+bqYzp#UQpQ0(ZLS#Ys{F=JZoVL&>lcUvIb1xKS4`Q-1zAxiOOT0;*c>x@OF)<%AS7L<7>EqT4j<8$K?T}L&*nk`ZmqP_uMe^wA)Rcj+dZ_Yk*(MQZ-<^niMKO4?N%)Y`^lK{UHhR(VHIO*G59?K-jXpdICj&4)P!&gnf0unC?q!-K%PG~_B&chgpD&(oFoko@pZ;}yXGJNg<YbZN8AhMIC3Pn(le2`fcdcxA<JWXJ~A1V%v{)`-q=UA>%AJgHgp!iU3*=7&f|7G~AeWFGMUg3|W&2^uqM#k~w{7*&7If+(h%LhSqpY|H5H8eFSsS(HY1%#p=WeT9kXY#_5Kw@RAt;1r)e!C?KL^u`r6~QoF0&h`R_I*pvQOK-2@8%std?vdqy$o(cM9_$=1^^;3PzecI7dgqE$%euwV*YiNeZigsS9;l^S3q3f{Zp;~3_}3KhjCX9x2Voq8L9NMZ7V3s*I$r-ZJrm&3WGCsuyKEQ>fUVdP-i=g72+21?cOjwYO#f(2D^8_7bwAf@*=F~{!nq^`@ou{Nh$IV?Ec#^8VLm@d-4+=p<xa<`>6Zk)rC-9yj|G!Sc_doz7@K;R1MDH=!fW>FJU9^AF=qMnpmme1pdDn3W(8BU!5XzKP4AO!x`4j@s1Z{BQ}An1hyq!aTv;Yj3!tsKe@`mEq=QWRf^^*AcWnm+!k^*b^taVl+NlT`N<G3Wy?Qbd8Q5<&U7tMbZ9LW;Q$BmgI-2AT#)wvQ$XUXf<E|1C4j`B2yMb5%8~%R#7pq`EFr``@EVjC13$U`Eic2!0r1O)#H|ydYPge0cm_8>69Ef4Uiat_Xr>sI+^|bk(?O53qHChm?4yWiZj^i5VJyU}5nb4hgqBoX;qi`kJGf_tqNl#qFzIoT=d=LT{FmFOV)z(7s-{jGIuE>g1{mOB9&O|}q|O2{btP$4yB7vFI8^GzTm$cgV}O%c2OURzHdMVmQzENgkVl6iYjji#UT}q^!3BUT4r$O3skx$aNL;1KkB8v}lutoN{&UBQUW3`&aBy7==~13&sX1lgySFF@jwQeM0Z2IW(js|D8kAI|q{kwXn4}cCQb|!jLNwh1n-6{L%}z!kUZpdXj?R*E`&*u5Y*CP_23F`4^Z14o<D>9~q1REkiq{Xll93F&dpyFG-I0SOZk~L?%%Z9y?0YO8?N|ZF%0UB@1k6p+_JWZEmC*yfTg@~3>UQD^dI>VGP%g02XuB%je)KzlrvoB}j2zf1Zj|9BLQE9LAec%F=cxX=2_YvD8-|VzX+)#_nzD&OG_^=a9Ml(|SYJr~nMDxRqNl7(a;I4iTlq8UXIqLKmidcqAc(@?U;q;1XUl&oC)G=ppnN0P@~)sWR0(638uR?@g4m9(!xX8K<dz}J-9j@Bxn6~Do}*0V1;`o!&|!)Tj(tAJH$))BHH@C$5(N1|44%m9RMJ-d!>dQoPgIqlPZa|aEPhUNAg!e8pdNK+^&5}9nX0_7Fa(|92-HJ}-4hb!oj}TiG+BWqhKeX>ZMBVqGo#7a{RYoIRfS;`^qbinkq+{QCZP7QrBD&H@8tb_E2qnm$e$Fj(81Um@ctYl7G#^KogNAU*>Hkq*uW&{FsvoRwfa)x6vbfwQ0XBjD_ntlFa82b$(%$vDALJ0D6?yy8WlW~&JG5nX11=vS2FXO3^@!*p^KKi<wnRyR3WyZPTs0#!DyJwFUMn`+P@25>`Wa#Mc>sN8flJg<x4&Y=tC+@Py}ixR1e@+VMAs8v4uecmJ*#GP?MQ=hr9P^gwX>+;N@ygfT-K%3hgmM5S3-)*e9Mki#dAb%*=#(q4AG5m^<Q5B0@D}H*MBa=4LK#vt7O@OfSN?#UTYyIWBps4(C;UZTfkK5BhS@AwAm2(2o{qrC`i7$>EBgwssB(yk8iEaTM>+8{7nO#xI}SAS;(L&&O|Ky^QTGH8f-HJ#^4ty>lvfgAKHffa(iRwGSfdElIr}pzTGf63X?0xNZ8#p?(16C2}uV4T;N?<Ev4vda6{Ar>jv#RRxE*2}k`%!#-k8J(}rbZAocpGjfpNZ=BXGFS^-*9_K&Gh34<uk_=xIo$b3ywl-bH=a<A|u7}*O0oozAgNWJE>($!tln~?{M>%dlax$$oOpY9sQya_`5qtr#CR6{mqEh}Xg}_z?nt>Z6fxNNa!k#+)jH5Jqq0+Td!9zU8OP227a`cZLj?`_%pfc@bsSDi;0jKkOlIo~bE+M63QhruNhm*iw99R6O2n9@rZRiQu$Hu8!ua%lY{$UG(+QFDHJw?O>_6Z9=o1xi-$3Hu){jm<Xe*o1f3o%{5R9;T~%GMm$&nT}E5ekNSyi346e<~70W15i(Q^mqD%Ep)V9uEoAMI0JJ-oj%GdCb-fZS=x74An7<Nf?=Msb!0|kE?L$`SC!4Sxx;G%-HV5tFH_GUDhRx+%=ya)YMx)KCid)K{V_t<e+Sti5gk%QPWEOnCRppYIS*#n0cr+58!>hZM2T`Vjdus_aa$YbU=_(XO{jhkIJRPyz5;9-ta%9kF0D3@@Q-P6tUIv9`>l*JwH-s##|fW9auAUM*e9bux<4e;iHEGJ3vJg1FmGQHbY;iHv^?1JYT8yO98P1026i%daRh5`47-}s8J?+yo7%Wi^zedKAJdU4(ymJ0NGKyCP9_YEL@CR+FxE!d$UDY=SxZXjs!i@sa11C5aXDUzh+t%;nh3qgMz<Ek^hg_qsBKV^+v5gokDBqvh#t4Qy>bT=bP8*<2^zu7PW5w7G4+e4r>R(@+`&Pc3dN9+%n?dH@ei(3t^IJwYCbsca#W)?95#BE^a7{wSg@I)D>2LM!Tc&cJwnydGuAHJbZ^@)uG|2Ha&u1lh96^y>C2M!MJLF42nrq2-%AE%!v9zhI2vC)eEVpOZ;ba_HG{ECxEkwMXJwDr~{~ES7)NY&UfRP7XY8B{kG-`I%7bTNT>ZEsc_hAqOi~vj`*Vy6&U>lE&=BR*$VD3xqAm4ZsgeyNCA77p^PBYzoG82lLY=&XgCDX_!sFsV)0c8v~hEZ=liwtFTI)50_j4Qi3JitdtEdnttw!_{|UHwkyLo@T0_XaxS%CMgKcuZgSq&~CI|q#HG8E`49mu6k1z+OP`IN}Nzx1GoXN`F!U|(kZw@N29XIqwY`ib{&KyFx2C#<B4}A0$lIWw4C4Tz>r{v4%5ZaX_cwPAobackobC8u7IcPFUknDSprbJxb)g2OX_Tr7kj-^}xCQ#BdiFUN(@3CvSSAU>q)fuM&VJQh2Szt{UU;C<F|10Df{PL`qdCmVS7;C7=dZ)E}K(KZ6Kr6x2RtS(sc6vP!JP{a1BM5qI*9rnpd40-AQAd9HXB+9<Z482;r?0PGlRNCv0qOROU;h9tn(@%9M!{|Vy#O@uiHmt=jX*6&hlqHrR^uCR<cE-^Q82S0=wK&&e^50Mbu^%TUSU$&Nqpr9!PkEQh2OoLa5XYr2eK?5XQ%X7P|kxWhkB0H+LuCa?r5r>aHfi0*r$JwyyL>Bjx4FPN@p%od1z^Q<Iy9$l_^TvAgYNL*=T`=;x~76+6ornd*{QP7pnkt-V}M<Fm*p3NFKT(=OI-Wn~wBBQ$>qW(h(GCK;a{=ZB=VOR@LL#=@Owr3dbw{;ssie?TFOM5zpyk$1}Da3W}Y1%h7ddRa;&?bBBJfj;-X9l!7(nbBg@XI|T~ScVV{iy;_@==9h&O_)EFk{DJFQ1bLqn0<IiVr?3=qy#D`>AHv^Zp*@?J6Cbu?O=dequw)%{Z5AL3zHnV|?Hs6HrA326#XyLo@w=x(qD8ZRbk<NU^4B0ssK82$_OPyu&JOQH@H|8xT7M#=k(DA$fhAgpRtq8DQydyq#Bc_O9?<EPx$AO;q3Gr^Lb~7o&lNFmrXimAAU!k*YW|RyVapK80NY%GlR_sQ4ZWYC<ic11x{(fql5QOL1<0jVPH()1wKcEX7dL!x_0OCogdM%9`P)j2P`6BQ%?_=}gL8@|-`gR+`z}NB3y8J>f&aosmXrEWd&N+sK_!Ini3zv7z4{fq|GngDkdX@`IVHL09gc1gBxD2GSs4r#LO#}_*(k}+2l5DFQK%2sV2q|kUvaVO-l4WI1Mb)1<ZG%x1yV*s<b&yn4^_^z<IkR7AG&e}63;*Qbd7*w=Jh6S*Jroyb#UoZ7Kf*}xavYB@YP?fyuCAI<9~m^9keD3IGl#5)PyvZP|)(Z2>ey_Sk9o@O1^HQaam)?@-qtpm(|fw2-0MK#1%>5^I@TXL)&7tnw(7-Vq?RYK3Bx3Tj3MT5v-D(HLvKWx`Tb=iT{|{DegGk-~Q`%!XU0x=GR}rzNRWua%|MqhQHRl2qfv<j6QXa`iDe5vomFL_|+pNx#o@95Zc099b`2`TWY@@%T4n5kZv-GJCZN>O70`ejV8{DrdZ;FNlutX2;HjgBudfM%ve)@N$ude<1C6&;g^W9_c1m_LKDhX`>9yP>H1I964e}q{yyldFB<(^0Q*)wUWx~vy4XNeNdo262Hp8c9*&dSmZJ%dJ&h{lid}qYVVHU7Rhp!%;sixpwnU<%AC+>5#BfDbWu5sUA8veB*rC&-^Iddbw6;Qnpp$s4l^!a7^v_wA4oUZkdrlgA{ykG`yKY4XiO0jr)#bIZ^(0cO<ybjNhuSvaz6$Bhg0!*@7#JPdt<?Di%O8fJTPhVcEVOZCj-+ZO*df<9QSifLFc!^Is>lsLUctdqcY!ThPhIJT5_?gV|I888Hn3}=S@h?hlDV-QKqDf4Fzut}Pl%soO<Tua&Pkwg)?-*dREuOpySdst9|BOWVjKl;ESL6v5@}GdeuLtbi8<y)A0e+5UKmZ#xVS~<-^CSlb~YZ0aHZMNMW^Q%5DyhKFMdwfO(*C9V@<}5zEt&nqo%L?bj#Nw=o#f?(#*^ZK)Jw@`L8I=RBM0f+yFL-^{9%q$4fP<u?)IBv9S`52eI8`1lDdfRnF4eiqZtg#B^*eUvjQcsdRojTCYFmy@wS<Y6ff0z9hrngcnw`o_KgObszKp0urlxD|mZ(^7^Ig-fjT0(_a%TIh3PWDA|tlcPNy9=$Ii{N~>4E2)Gr5|1amYcMW=0gaku_BXsES&1BxUVo7tN;Nj}oP`~Pm-(4LOm`4CU863s62f@btF(7~`R}`K6^W!b)L<x)tQ_bsicHpg#pE>Ejx-I&|0RolilIi?0c3hB8vvWC~sB2f1vV_c}bk9X9bNM=j)xPaH_uS(t^6vp;!5?XG6=h~oQ^n`Za0TI1YnrXaOm$72U13z3Q<sW-;^OCvD*j5)!Rkx-gtv($E`|j`v_q8bdP4%pPN6<<p#T@SGu)zffPlu4E3m~<A3^*xC;=ZS2*b(nHcO;4eW^9d$l2@yU=L>Z6{k}~N)TD~)XPYGl3XDhRa<8{R(wO%xhhvE8+8KOp#kcIS9k@b(L(s<lZ)3!R;gd?s1q$JBclH+Z($7AIaihjx+{zbxhgLIbju;vl<oo^;O~LO734_%`}=OMgfhJiCpf~*d@v|)=B^F|bFw)g1;wXQ_VG91+>}TF3#U&PKkIq_O8f29S+Zobo(h1G6ZWUF#Wm0<Z?Qi>iaF_uCeJ$vms<Q={kz#{BH){H@AO!eo%_9-sblP$M0f_EfHYv66<z?yi{ayKfM~+0f*+kFgHH>HFn<z4(?mL~y!1vH084rUK2%Ebq)W<NAia{Yeb6BVKuln8QOJ}E?j0Y{4v^r*$wU1a4Mzah_@7yu)X3$c0H!oBAuXYjEmoT|>j=p!L<U&NOxpP-!Z;0N77UmIA`06#p6*sMu7!J$JcM5cpmg|RNIQ+=s1qA0_!{x;|HX#Oz<eo9Fu#C9_O7|kTM<}n7z!&OJ_pu<tw+*=4Z%a=*a{X!X&H<Kkuz-@-rZC{pD*KqzcpceTgm^YGVp(W!I(Sw9jPk80&<*_znW3=JS{B%{j{l$usZ*+N!;yK(v2W0QKb7LT|e<xJIMrCZ7iAejDzT5C@R5Xe4l<1&l5I$F5NIxV&!IurGMq!_^&bKJP<vYcaM6}Tt9w1X9J}$Dl-W3v>wXe)?@ei#{yEt0b)~F@<h8+5Y7^(6|E6I$$t-^Aq|0s5Vbg_l))WkY8tT8pL$*}u=l~Wp>7}N!JH*59LLjb7929TXm~2vseAvqwXD@2ubPA^F}iVMF^Y=ChlaT}BxHqMoqyRyej3|hZ1;v%sn4@TO-OIPcHVV(d*S|)Mh3+807<h+!t?L{_6?v@w(8#LjFudL0Fu|Ju5vU4l$#+@w+P#`35Cogr)S)edMX{eUYlpa;qGgR|6Lr&eP4M3i#N!4RLqeb=;q?n*=X}t$>;P&BR?69qxFyiom46fR)fuGN0QSy@|uh@+la%!*F(2XEA%LCz4rdl7DqSM9JBA)Lh-5hy`ZcP)&N|AmUSb6Ieq9uuek%IfWaD3<QHJLDcBQ@@w@-5y?2DhUaFinoqrBe=C$$pHaA{Lr)}iBmt6@-SZGtpBv7rAK;gl;4S?RO`Yq+5`wXIb?|?e!5ABk74v?)wfB-J?cTC{1R95<vS1tS3WgGiL_X6*10?<qhur{Y_?z?a)-jb}-2qtT$la2dWutn15lYL}xHPz)W!zPpi0~+?QDlwp}$hHAPsvv!n1KiILJ{L4vw{4UBw$ZaC3)T@l5fLS2a)`3Kia=M6m*XYQf>$bm0*eCD0^OiLii-nosX)cRpa2F24<3*>U=X446N1dyr1vZUmW~M7RDSmsG!$@iqEgp}>P9P(&7FDGTf6Vqt-wR+AhVP2J#QS}ySN~_{|TjHqRJmh5x&SSIJTgBANf7{b9Vjr9%SuR9BcHkm-kLQ{%^?q&^`LM$dF-oVnYWVa<}Z)&+X&qoPAke^QPanv%d~!!vGXTQIM0HhKc`mF_GE#DzS1YfWf1THo7sP;+liT9W+aV0@2JYgH4x~^0CM+M)=UZ=EpI<_n#1VQsu(2<}J;jD8|?yDW-Z}x0n4MKK}-$iqG)Dcjwk?Uu!UNH|L)Az1TcL*9H%Ed)+2$h)~v$z@g#MXYcmq9zW<h{^LsXt+OoFv6SgVU!HTmcgHfcV)4#q_g^*)hpW(vn&yQ`shpEq;MiTs@$BrID~#<rHp7Olb^Djxxci&?YYiFzG+uMAaY^Q;?hK0U?|hrlpp>mBm4>a<0$EzpiAXIU6{6s2GE<lDS@eHVcNW3wn#D6`*ZW**J8rC{%uZZ4>*z0}-R8IgY2$r;nWf1*?2?HZimc|ydr0O&0g70%$3;ooUgr^ZaV~Om>Grw(=dXVWSP6*+5)u*+y}cQY81g_onq~0&DM10(;QQzh7+^FaL;0GM5^kfl_Zn=`$&PU$JROM1^dNb_@Dc*XiJaiWlekDFBiXivHyYcji*LjSnN<};<ADYX-$~cxbL{Z3Y?7V(yZZ;Bzl8qY<v-c_pJQ|0k)!ix=@Pb%(mg5L+qrJ{GB)Ypll=ZJ!u|%``)>T}j`H7w&c*1Qw|wU(U$#Hl&N=yFyYG+wq&o;5?2pdhdjTxLCakainb}!UL7hDiwQ{IjbVxuKfEWxgK%i2v3Rp-0;o55CIlwB2L==Jt*k-fYFgBZKHeh%#^=(g-sS}$Vpoc<<h*(usw-v=AtC7iCOmjlVfsNP&8OI=o1r84kXutrm(-JT>jx8cEQ1A>5<iz~W81J#l%T&=o59%Dh@Qua?L$V0K0R{&M!(i6)f_B@6?s5lWuEW&!_14TiYYd>!bFM*d*}T>DI@j>MHAI0R94M4_$POcD!@#u1%&KRC;F-WToQuum_=PeE-qs0iP6FmMpjEKR0fNqV@H<A8{SE3x<Lw>)|2elZZhR+so%_beu)Ws$n|tti``8_$bLmdTcF9e`ejZ&q*xYN6A^S%c-}}eCCP$=m?)$zuyFPq}AD_Lsr}=KzS{C4Na6tF+^XJ@KY|{H1FtYX5j+t|B7okF}Ae|t<L4SVi47t~RH`&e*I<tNtK{}7_+%2+8*zU>Z)+BR;@U?qUKIuOGHw5<XczbgXGWi~C@@=Q0AGX$H^9T(z8qPV4%pBRt7Z*T?Y=eJ<%{mhH;OzY&Y;~{F%|@#Vf-MWkCfcxxjW+9vO*kBb(Zs`h|Bmey?t6Z2dGCIrL-S~2)a&WA#?E&i+$WdaAAIjkb#ZT|O$B39!IWWR70)H>BBByFs6N#q{3(?e5lbVWi+6WeK~nDkpl#^>nzN0FSWP6cG|Mfjz*dE<BS=-X+nwEAKX=hJE1%OyyjeUsPIekSZ}<GP5=D02?i~Mnd#-tLlsv*?``7$6Z?J$tWPqt$=gc_vCLeacd?atB+kbb=3>%yjNt6sP7CvvR-vYb$_}asN_h4h|%ksJJI*OIiwGS5%dk5Q@pX<!cBUg2)D0mSGKQtgf?#+tI!<-FW+c*q;uxx!?fM_V1)u=N2ayU!FE^+&2dQui=D`_)1mfiU8V~}R%Lj-|8$ef_4tX6okloKKW&BSEF;8;3yl_C3jK({1)nxy&mtUcc0>@A%h+*X4;sHI^SNlFJ)!7l4U;hDGfko4Q4B1c7{BspnJr2DJx<;%rnr-x^UqNq7d6Q%49VnkD9N?oxhva{2vX1~eJmqKsN38JtIWv3)b3}{sgLYo(&S_$Ipgi6D#EF`V2uT@=jSX2^`Y;?&Rn!{<0#2Y5rNE)6=sRLtaXwK}-oV?j-A%aGTu&Yw^2<xF*(xMy~6k3ZTkw`ijDiA;*K>~z_N)mjdD2t`|Zx2HP2ZjyPmSEWBNrF%S1QQMtco)JJ(AkcK$2W+#W^pE(wV6N^#gR8k5L8thiCQF##Qn6WN;r{-Zx%<gkwj~4n#9@(d!ZkahBBe3olqFeBZ){J6LeM*$isxenXKh5akajxiLRVXnhBcv0YDbfrAV46CKMD~p?FX%WhIOVqs%$u1VY>{meN_(Jd|QlEM{UTSR+jiN2%CVHK8@Dx=2*0=1MI&aIi8D2MH`}^Mg2W;K0JDxLV21$ZkvC4`$I&dyy&*XDbXPQPhK45Dn&mSrnGvtf;Lpm~|+{2D1{(*;0gp1hbKcR+(xu4xN@BnGWxE*n-sAiNn*Gb|!FGW<MLq*`S~yx(9M0%yBb;OcN6(9*a0@^ZWs^I1#QHSMvgMjXib)!~y)V0$%X!7PTw~L#CD<M&m-sWHOKds*vNkjYdU)1Vc^;(k%B^A!MsT=aGZvbL*G0ub3irKoKx9hBm|~wQY@`wHk;xu7(<T%nKzVL32)U=xDTXy^ROkSkP!-s%$npK`|j)kYmxhF2jN))j*L;OC5VWTMeX)nzJI0Rv2qkpmwh9YaG`}(>LR1f`i1@V-}ymp3Zw@QnClzpa0vt_l7v>tIZl}4+pN_C5`<MGBL^f$EGtUBeF7P_*l1Z;kR~;>1>bV?&(<|jVJKeb9Y+;hMx&7E2IoLIL6dO^gUeY>8A4l*uw-A!M7#pEISyH6evK4c0}S%M6%Lk$6Bxbe-ukfLa4{6r;hbghTNbC@yS6Ji-nr)7h@|IDh`>4cC42~M;;Q9UT#ubyZ8ZpgOqdetVAMtpOB@@a8^_>orR|UJ{``y*bB>?)HcLou|z101v!WoL?_4MSe}WBr%)gp2RFm5%?!jYjAp^%RIKN+wwjv?(sX}VDny(L(Pl!wz}V&JkOxstv>uy@sry9!(4-(>6lJq$J`oX5#MJ1}cj)CoITFdtFM)JjR6LhR7%G|bA^QSB4;HCl_n^DVaA{kn?%M-`ATJ>btzHc29**^zefnFgAsg97UO^R&Mt7TB+0uIoYnSAZ+X-SY%T;b(p%U?E#KhR;G9N@I_gbnT)uWn~%TBPTh(^cORy3~mRo##5<LXkG0UyoZgYYjXlAeF)KjWuDpqA`@O_=2#x+05?b-R83XwgPztrHjXm>BKP<ZA0>N0K^+9$Ni!TZXPTwg<P=Yl`nJ_U~0aJc*n9SK0g?EUWb&`NJ$%)3$6uckP7X2T0kQAy2g=Fss5yTq>yB*SmT<wiIoAyIQ4jcXBo<ha{@qa+EnfX`c>fnPDX1kSr)XniSPSqQ=&&-ufw3%x)*GYLa6sH!BK?Iaw?eC~!-_R06Sx1;R9}h6bJ3-Z@wI@;0ft+RURH4#R#t2*+ai&Sap)sd!l2DEOyRPluTyWU}nJ{4C6hilNA;G*@c66Hp}cPyiqxkck5lc|4p38IZ>5KICCXl+BFANhGC+L<K|?4I#peGXxBP06`Em0I9fQhWtaiyonl-L`Z!#=kV$G+Vmj@1xZF#<Ee;+1;0U6#nsPT#i^4jZ&S%yZfHpxx_W_+mDZA)u%=s?K5qc<Vrduju=yTmusRU4mS%`3W#Ko2l7v?glk`mfRPCSYw88J;;*)GT?=A@wE+=925$?csYvK)d0yot*OoLdj0iiHegB+!>B(Wx(O&uIj<~pG(`=jsc`ZfJfO0k)J^-n?Fy)gSg#j}yIhp#qX#37>Cd|XHd0=6KXLg_$siNhYcD<QB0nY`q+-d2sXmk*%0X)r)0$<Q=8-n}HNOef&Zfk_SRE*Hv6S|F&29?WZwo>|@kn&m>2mZos=v|2Jc;%5X}jK)XVfh_pP_b&!!G1V)R-Dn=Ia+D&HPz%2ht9SM*0}ijLE)y=wr!p<t%}@B<9fvUq8;%*v99c(;o?#d4$Zllrnx}{Vp$TCdlF_sie#IWL^6KIvS*9o*#QefSP8p+IpqsMnwyq{ND>Xohs17Wn3ksX;vCdB**d*u4bS(SrjAZt2wfWr%f)gU|{#s+@NQW6f#S2>v2r($_>|FNqe|VwT3yKR#lbIF_UOEbmstPf~^vG@JV{)Vk1{0n?!<)}zZYt&km)3dd@Qk6?Ub4CXmfFam=4{*Kw}C&6MvSM;9x`izrM=G+fb<jyyLCcVNr`*k0%!{YHPRc-cb-N{VG>2b{+rrG7H4PC90Rop&9r4h6a#l>a_WoB4flKNME*TyA=KN6-`n)o?LaM1Ygx=#sFt>4*AiwkLc5se>P(e16AQ=>m#S<-xjnef^TD>vEfvZTQ#D3y*{=U03{IY$P0oS|s4RrwBO8H;Tyr@IRZB02?ePjHh@|$U`j$+w4r;_u;QI-~EI9L`mkB6g6a=#nGgFj&g3Yp$$Uc(ZQA#S+{)Uf;>G@w7aLgC1)0g_U5p9##fFON_bq$IR|2iXUOY5Md{9=BxMa?0(+ONLaqRO^c)46I`$oUaVcU_O=LbOVXDIsvf4*1+gQu;dS!%x@&F<0usPpeLjv<hC~13#tY1c{h{6cTR~rW--?*Sx`@AI2xSedFWM7c|ph^a4-e@Hk3`w+NX67vx&T&LE4xDzJ_k^@}#pXimB|kDXvH(xcdNCiA^Rr%C-1WWxwS(Hx~-;C-tn-i&61rwrmDMP99PhP#b0yRjqkiNn%E9GdA*&y?AHc$Yu$1;K7ukOl)7@qo!MrRv8b0w`DY2sbFeMksPsa_+<SV74Gi;l-NaYo4RRU-7MdKS+$Gx1N*by>TVP=G&N^=Hi?r(?O--WB{3iM-0*C!emkDj|*sC>W$>@aEkpF-iSDLzQ>i}4gK0pgZC9-{z}pOl1yH5p{Sd|71q_QkXkao$V!BX&I9S*jd<$eALy{2K}P3EHZ}Ohj*x2J;3+o!e5>X0zyAkDXWstZ7zZw5!_52z)*I67j7i<|ayd$Qj2y5;qhr6&b<5jk{srE_3zQG>6e`jf?ar@7Ey$12j-#f$HRp^-!uMhiBdEnS+ILThAXQ`Q?f}BT|K^eD4><l)&Oq%;4XcLPLo9rGZs`d~SegbfskJOPGY`eZW>VDQBI@^Vo&YKr%IS~m<Hyj^PE?Z-?W-gR?z9&KhLm&9!3&P!&CT$25m|~bt72g?Z2C>W<_wumtPD-_dUD`<<2@|43x}!8yx-xK&v!d5H!Z4e$m0%%z`~CXVsu1q{a{eGmvTaI?&^B0e0(_ivw~p1z=e$JpJV4pPn!_tnHKYzJM%J*APGxPGW;MrixcS>?$@7$&!(Fa<hZS--#k|pZjIblY-h%ISzn;sz6i-ZFOlaQDPk9#iflY^{?>k?{)g3@b0UgUpu})r$FIN)ogqLf-{c!yE7}E-1gH8HC0BHELkTfFX!Nt#t@g>1buq*{BW!D*haI)9T}b0r9yRtDwjF3eQ#4fBr8p?iJzDMN&-NAw6PL?y>GOsi47qW|NDXV>t_-5q9MU$c6py*W+fsb|ccg_zaw74!9l-OiQ)~#+H(3-9`L;E`2WwP6aA>-$$0@ALT@lAPzN5>>wq$`M9}4&GpEjCBoRZCz<(KRYNOwZ3Uwf+dfo4=aez%+1U=ZB8I=Iai8i5zGe|!`U8eH371xw5j_2cwmZrFYDpuKrD655kAx>bTkxN?nml}@DtVnmZdc-d9l*_pXx>;(+LbLqicNDT)>B}3;2K`vOQ?9(;W7sj=B2X&6tTBK=nbT>MbYd&fjofO*(mdwIcvCjV>r_>;;`%p2*+1a{?N}zNlr@)2MoMvhU_gqlIO?zd(@dW;aBUOw<rrGK&&n2#c``jCfFdDNtRV79$L|RP*Z6%XNNr2EDR#TNLvs(Dc32M+7S$ISjviQd#IJm8N`-4}!Trpx_z?#(&1Gbs;eY{&aZK|dLb(h<$x{q3`Z&FUeX4o~n-<By=U9h=beV}uk@-3s<H9pA&vOY$+Iyui)&ops}HWU-JQ?k0wuU-o&eDlVsAcUsLWc@#F?9>|Mo<_JG@1Y8#xKXxRDl?rt!2SC3FHYBzJYXRgfdjZU7T5!);Yq=}HOr@0)IA`mo$~PB(oVsKv<2JY8sS1i%Olw3SrXaWiP<s9>Gh9H$g{tf&zhMJu5y&EkC$ZjuR#~0Mo1HWw+8UOx$Z+gbc2lcK|;)IfXg0GBnBPx{$G88joP;%#vd4C2h`YRMqwRL5Hy0G7euH7s=y)>_D7)7xrgTZ2vpo}i2>~oEe_()@aZrw_}Qan0K3Knv5KLT0?iQCbVWraG&l<U3fd3d3gX8|5i)<bDji_N=Jf!TE?pr0@vluRtE2UfcbCfSTj46g54c^4Hbn$>VxfsB2QAI-P#7@?1$r4B8t31{`Y<Um@ZpTtBa*oe$P*4zX-42^zGVehQ0t*9!#EMK#j8(%e`}W=SRi!q?*mo+0<{y24T2S`zFQYFGZe!1E4NHN;6*}1<xY=+eufxe949))o1TmeS&X>(+CUx6<n4MEKTcYGVXzkatD8yy9|I%1AAvKKbs%M7i<zB*TX|&OWF1k!U7buK4<#GTW?yCwm47@|m^xZ&a)xsYIHV|Ji?fBATGN<z#+iN+AA~(Ex=vp+701X70sTBvs6fYxA~bx`sBERw*5FPN#={^(#pgFXXzs#ZMaTwog_a}I{0C>#Vtee(y!zdv%)G|)daM9y=>{^|w{(+h07HRY@86B_6%SoW;yl7^x(xBSZC!J*e(YxVJVIu|Mrj3N`8^e94f!$HL)<+q5Aak;BSdf29bMm?rzKb}iCg75oS!!$3RsPTyAu%||3~?FhNrq9cXU<ngz_<=A6adQ{6UM0Ea5aND|@+~YT_+qk-In+jmG4ems6&~k|<bg1|8%m<&lAh%GiarAP1O-90(Kd%4PHp+VFD1ad2^Bz$JnhTQFgjW!b4hjFk?5L-n{;Nco%vI*xNPnQZtX<FlzQRbjRLM6a%av5(xLKC;`NNSzV*qOj0BGZKv|CN4l-*gSf);T}+1ILjIK-WKkH@dn{kN-}K!!5!bw6H&c*M4Vv@@6`w`OZ5E?pkdn*eP>TqW;sbH?Z7TI?r>KbJuo{SJZI-aEL;m`Eon<ICwd%#I~DiVG?)!CfVxD8>hpNrCCdE7qapqv@3{M3;N3T*NOt6l3)K_hhoCM4?#bTWcep`Q;1v$}z+zG;yA`)vF(1bdv+5X%(n;@(B;2+bCN9Z~WeiY4u{JQq4It}3i|=@VZpPAEKwLe`{pSFyidAW*Ql-DuSlsuJV1Rc+>_gE{Hz@P9*Jy|w6BKH}*--mhRS9vutAxtM1`>04rt~KaYC?%M)m5@H<Se?~7efItM_;`op=&at5MH7h-^!3bt_Q^q_p*SR=HA@cL%~!dg4HpVrf!{jGtoJHjn_zRol^!{VG6wfvC8CcTuF=}J)B)N^NRpt;%FZoL`8wak6$Az^hLwLPuM&#flbRhfK&;tB2RFA$+2hI)Pesu(UIR4s5<}D^@Y_z;7iHkLI5ur-bcICb?pqu$}^<LeCfJk(-F1GMH&s)H^Y(@0!eX$wjo?s#8R+b*GeR0*ELEUSJtt0T?h0ELX2am>k1{iuBSyVy?jz=ySL05VOAY~CzV~RATfND)sq6*bwo<MXuE=4jnJ{{e(Md}TZK>!xhm>OkQHX7SQ@wY@oJpX>to=iZ^1^hl+kCJ^{Z|=h97`HU{~1_pRw6ehY826tdRMlR+wlE;-&-)FnFjbQ{i?MGB35)eeJ1J)4#~$X;dWG9#$%nkFo^9!O6X$s3Nl-vMr%aR|xfiGW(x^gqFa;*_o`B#F*$$Uh#-!RkHXAJ4~W3$doJy2(1C0b{yB7%F#Byo)5{cn$VHnimM@*lw9a4PMF9aCKC)1jwEJ{idjt%ROWNmv?`tJg*vrx&#{FQa7`IevOrpBP-Flg$Al7d(E*GR7_5@Snr?o*%n5$+$8=TSitIq;*;eD9fL-vN6WC|*`$`}j*5=MM2s%-LG&1+00d`g)PyV+)k}fRX{}qCa{757b`L<;GG5^}qL4zC+1V+Cg7?X;AF7(2Ms4XzR>=gZaC8{8_mLfD=#N?vT0?ZP0>Sr}ykg3RRDdEl~cO|JxxA8q)Bj(=1sF+q!SHZlG8=1I8rbS7s?lR;bO5<?}3|CGNX8~>k3chX0q#PvqD%CNsm$}sV$$np-K4n$Fs41ae(B|)O@139qt_t<fPN$UOD0>nMzh$N{Ajk{p!w2i*XZDwVRY0YR+p9{~Uh0;7BS}%}AV>=fcBf(S`}wVwk^vpa31IgPQ%`TJ=ITl>+kFfIMt06L-#tKUH1zWH{*A7JoBTWBE?Uxxx=c`x8K<|k;O<wRoEVq&HcQ&GSCM~yS8!{XHAWrjzzRLa=hlWXP@TMqM<jpl7Z4mb=YcfvW826=F(B)#vM4{nq@}Iol_>QTGEMYT4m%$hn?Xudfa6*Q?VDfIAi7i8@-9u%&a(%y$O}|!bqj$9w5RK|UiHqXBB1#XpxSbH=`u4)d_RtD7zJ9~fqf5|?$BXBtC26sBG11E4E%cnLMi==N}$Xt_0iRWw_*~^{!>Nx1;W$vLv>+j?LQ03`tiH$Kz$^Ktb~d~o)5PX(u*vTB$(nki%*wq5|B0!u;Cx=wd9Gp-4xuZI?FwS3n7su?*y~G6OU2mQEo~BoB5%dY`GgmSk7~4Z8Qc3S?^Z38p#Jg<7hJJ9bAe@b3&J84oon6Voh}elW)E@0rT?jlCBa6@Vi`6p7B88BSNSwk{}a?8ZO0=BX2gu|BA;Ejg;8#o&UkCH=!Q0rXgFKpUP7-4s_Y@qpb*aHZ1^~H)e5^Zys?8pdtkrb|7oQtJf*+?*rNOSv&FPi=IMMc|%!8dg@-W+lS7?;i{{RwrkJWr)k(o8*EC?Is^&a*d5`Yp8vU1>QW8WUlF>iYe27s&aD8qF(|@lxyZ@3I?l2374g^hyKzGkhUfuuNY*+wWFu$haAZ-hUG-%v&`~8)>a`TEoVjC^Pnd*6XELfs>Dx#Y!dD5{ri~F=Dmn%<&ICp?px5ieKmY_Xf!OXlJ5hfA&9)Ht>Mwzw47zd>5ZcIa*0oa!9ZYZ-1+fz%_^Aok0(HHRz#kh+-V(x2WBSUiMh5tp-udeCjxR@79fFiP2X5jRZy401Hf}aUIKWf7DXvI6>0UUb*d&;VOd{ghHl1AW06rCNW@~=ZuuJp_<)_WtP_|oUu7X5<UP;lsCXwnUA4{q=cfi1niXU~U#y?x?ngcN2ssUN#oBSdiVp&f8*j>D0XDX~>L2r=k8mNONW8lvF0iAK+H`;@2toS%ZBNS9>Ab0gtMA}_HdSlT>g}s7)Tzz2F=VA692`oJMerb545Sog9TV3UjqWotiKOwA`1cKNLSVKP`&zSo3z0K9-<`!Tcj&eZX<;SJb=7JKGf>cdhmI}^@(^K6r;az)IT@_4HP8=T#1~t5pJqq)L@a5-;x>*P8eye+uou?CN?7*<!mp~{JQ;I$)3d`F4pe}l#hpjE1af0HZ2m}JX^80o){b!z?<ApP8q{Jq2ooVx_XBqE+;4eZKk3^#JS;YRB`{w^(ri{=mMDsv1S$NFy8Y(URtD)$Uy;8;tINMQcscs3hGay5R=;@oJ`W}uxfA3WUMu=26`j3F1Dob9vn3vs*SpQABI~<Tso6Inp@$6`zMHSXqDp)GFxrd9_c@!)+C$_jGT_TLfrB)6cvR4D=A2!^a%WS#KwZ;X;mqc*Eb<lbe<9XU39t;0sBs5Vmt{b~+iCj9Y{<4mRqOCR4p;Ah0y3lFc1ss{~G=ozioz0(R>aV7@k~o(U)nTG<1@e*g(G?SKjr+s^t3TST_9%SbL48noNerC~gv_LwT{p!&Gs`N#NOSM9)RV(VMdV!AVaoI<ua&4h{2lPqu7f>Wr1kxb70?b}S~J^QE^7Mb4Zd{NSS^D0%kl77GF^RlQ1`f0Y~-ce8|}$>Mvbf_BC&;WcLp*n3PHUo1Q2H8#M!IG^$j4kOm=Z#uH*I_d_rm)O4<^HA<2X;zvE@ROuD<vy712M0z#)}p|vrkdT?VOhac;|o~*XI(pN>I-_TDWEws6&?gg|a-d0Vyy*fL>xy?k<h>i6wjZ8B72jzac<qGeQ=$^?G@|4`0F_1UamSL*mI^~$epJ0(KUHOqjluM+ln3OrV?e>8C&_<6SDZmg}iZ<JH`T*KZF|`0kke>lZV;I;9koI2Bj3*Fpw*{?;fB5Q3toB~;O@3C+^*ES4!*o~!uCHR{uo&)qzU(?mJ@A_Ic}n)i!+Lp;9Grm2@vFDd$Ul@uU0_9?${fGBo5Z!ech2dYK9Aiq+G($$4*O|}(u35Z;*Nr;%L^_k_pjh=ay0q8xly=$SAI6j9JTM{R@QvZQVi!PpmjueQ4#}hopt9h1c^}!+NSWW?jgkO7JrEp%K+@@D1uET^M)D&JwR;#(fW$EnIflBN_j};ud3t`xIZu`rCOVmq+Fn>rhN1-Aa9ZOmwUwWz3h4tg~F~w4jz%FC{{#Y7`R~+lJSxc^R7mF?vjQ0k*+`ZWg;CZV~i#_#<es;Wq%8y>*zc!B{D>DR*wHeA74;<MBkAF9^kP`$Fm;o3!=!2&h~<+Z_?;5Lw<TBSaO_LdtAonjzo(Uj3eiVWig;6)WIs!615=`M7A>>pRR%Y^w&f4C#J5t=K~evf7OATl$wdzj8&-DM&T>ma%S+7YJiMqJ~XB$vME{bI_{LL5RE#!wp$)IUXfloV-z2EPE`NIL?SG0TKO&NJ;;Y4>)-e0x#bIo_tlwF$Dc{8mTT&xykC+mKaC9$zTiu+w~<I1l;h4mdM=9bjr>u*2~)Eh4;>ESOe{k#8(X;WBt2OrSi*5S4_G#0jRP|Zz>o~FChb<O+*9|T41}6TSMwI`4oN$LVCeuB>~K9igf?1ed&+HQotQK-Bd1=xw^Wl|b6ID9`7EZ(DvmQ>pXqUjpG(=NJ_~io%jN}4BhxD<G^pW1qwG7c*|)2)Ph-oUlOn?hZ<Qy_7uzughRu?Ow<%Jym7tuSFY2iG2t+XBSQm-`xJ2kon5`*Vh^Aq|p?+D*_`YTX0a;gHL%(c>ad8^imyR-I-_JCZ;qaql5mV6_A!Jlkp<@f&IUKwrHS<_BZ|(L;#vPk*ad?D?+sk`=-aR8IFxNy%JGMev+oFg#nV8xg;n0ABwR&rsRRT*&QW4T4iVq1fT>cmz#O3F9YeQEOH~}MmZ5nD>eQKLyV3s|dlM}10gQr%U_}=hF*!Gar9G+;_q%)0bly;POxXBN@2i`wBbK*3?o+lJoLe92r0d<MV0*~OU!6n6HNP%`pzHgGF7H(zAj`9>qq^W*gp_$V`>R149IQ?G_1(^tvX=GvExW;o8NR7+JAC>1##pFNcu}Nh2S+ocYcaT~Eu_gF#Hn?kS_ukj<Z6RMptwL{rUjB){w7iILDIWGWX<D%e%NW^mKXm}Vphv@okp#k%!ZD+{=y>ZW*I-fk*Z>zb`hbOB^4sA>V#~Jq_>yc<PX@UKx)^(mi<0gL#OnxcNjv&gHxDL_ry+Z>K4(0T;UH(%EJ(HEo~u7;B>=_=J9bvAEl};g9$glPk*KKRn7Xk$m(s^iXv+TmEd8iB{=(x!cZ?H@XZlO?vaTGX$0e?y7MX4!#NW8aO-HGq;J$HMR6J=-O4<ECC$dF$$se}xR3IlX2ie@|6)#Da!8ta!(X}!1pvHL6_bPC<y#H3r_;ymK$ZCRg0e{}cX_C&VMa^R36Q0T(_AhBnYgdz65)I5J2`T%Kg2#$!hQjj#O=IO;5*m(Kb^f(fMQh?nu<9Z;HG0~1OaN@E!jKd`A178RUMmHHiugEwXKytRTNY_2x1X3$-HF0y-mYAeUTw&~#4U8*Xd`HI3Js}?(VPf#q;B;aDZLRz!NpAe)nhk3)u^U^PKJ^MrSv!D_!jMcGFeir@rYQB04Nshz4OuZ;ay;t0}Yc=%h9*sYuxXH)tapN8~v~YB@(v55cGBrq18v?pZU$A1I_ibi~Oe<1SQgs7>YO*R?crjoo10Djexj#f%)@Hi|_%OFAM4$X-pG<GeadtK}RI-v@8;A0ep-y{<?H_VqgD|>@}-1^o6M>=gj`b5r8m5X++kvVX6h?u86$yRYM)5<uDVShoduuMZ&$@m=u}tY~DUvf4o5Fc-xxx%2me+f+Eu*js1lGmVn@uIDJ${v1o8ZiK2mQ$;WN9JZ_6Nhk^}43-jQUmlU+K!FCG&BH73iLCAt|7U(8w@YDga@*Izcr^90#*f}K(d`o>*Nl>`*xq>dH2Sb`n%%O%@=Ct+6fRL&pW1Sf3eFL=`)-+~}PAUVcA<af<8Cg;Ho0<0U`AFqZ(wxy&9J60)A~W~-u5Q#{1FeP}dqUVWa&R2BQYBpC^Hx_IyFz!1<qne57(*2$x8DkFd%tVpZeQNpf|3`*CqugyL@YP_|Jpcyd+}1PIJAKHjXlr4hZ>7%n28s-W>ByEZ?vb;hg{(jaNvOuxPx*rnR!kGx$U_YBRXi)%`=j8d`mzAsvg&2p8&giV|ahlp8O`sDVXIQ+C=2ut<%!iywJ6VrV<n)XF#7Yy>`GOzYMu~U8Pbv#jXh)3~9%8d6I+ElB|9cYdM@!!<P+&DOEk={O(F91X?({@I9uv$C1;xgeH5HVsK6=U4ZTtTn$^?L}%qEDh;SM!3WU@@e}O-mdJDPovw+e6RNO$gWd)%f0b-NIc5va#Vm@J-6wa9ZonyzN)$hTJkdua(!rPvP6_6G&!RCo6JMirJo6!y{ziMu!KhkkPex}cPc++8;!MqU57S1xReEKtPWI_D`OeM)A91jCyGVRc4iuqj`4#JRc_R!(45q70r;d}$S`OMsYe}Rfr(ts9UTA{0qT*?#HlDA>FX<7Hmk^N!md~Y5Zo+LS?WyVTM5Wq(Qe<!!uTUjkXhMqe9nKN|5gfAZb;}ghaitEf<{!xRNC~P8Oos}bo#f}*jqPHiF1?lA)tG}?A9MN<CM)*E>~P4b1K8N)79=Did}Xhc+uR8`XK<C)YZCMje-|$rSGwRu)tFFe(YNT?`pHnC_%A)9+7UoSuHE~ZP4qeLFAl~3;%u3xX@x60(X?a-QK$WwgqV#qbW+_cSyRV9-zj1AI+Ic23o?$Kbbz0Lroj=Ss0%Hoh+qQ&0GfU0d+Z8VPzE>0042B&8ah>UQJqM1DRD0&scz~5H}o=xd>qSW;RXUP>~%z|5Wl99gUro&4t^*=z5D68M<++T$PU(*T3LriAB}Y$a`wZ&ED0WS?hx>bM$(JL&o!+;9#<ewB8!D<Ce^a}YPsrp<^oH)gi9POXa8<#7R#fo-zp86G3iP<7JD&wbJhIl{W6XNu1tKey7kLK#(_jJQ}FWAHISf8awM@XPojN<xn`>;QCgX6dL8sQHf11*KLnWgPX!)&8&By*8g#a;+Fi!5(2yva+|@o8xZsz}y1hj4<dX-UJ?1u<UnM5~U;`X_r&=SJJZ%ZSs@mZNRw8yGGL?QZK}_c#ZpCy)@Z$EinhyqAy}HVkn67iz!hf2i9$|pjh<%fx8kjxYb8ec;v7l8^Q=woId==w!!UFoilqLVe#ypo>wKKbJ(kb)Vk=+cH_tZvfSt&{OJZoQxl2gv})G9`KLsL*kr7_kx=D1xq_8Hrll`v@&=Oespb5REL1i!<<5K5fSl-5tojWy)gIyZZS{?q`ojCI#f(>s2~b&kmxICHcEkv!;}yVb$mMR1O-c}x3O0R=oZ>Jps<qLC#$^iej$j|-}&j=J1*rXT)?<r<;w`|H?~zV23#lL2^jYYOMlnwghQVQd-w(sajj2U=9#%Odaix5XYCX6*8Q9k~5rW<Ztv8}<H>g1r);h-aTBD5A7A07=lg$N<|<x<bEvMc9;E!;?7le9VCMX^E-z<C{N-pPv-5lp=|-S0r2|{({Z+eh%Do4e6OZ`BmQ66AkPxvI>;rbk`-0{k9%M?D#vKs|UnPwtbBBd4c8xRPq$#=M~0<*L!&IN5z@7W>ZWUxlCpIGNmr%VC{feHtz6W)Db_fxA=R8e4oKqjd`emq&dNYLznxXo$l|x)d>Fd(>9I(T(JH%{@2Ai**`@#{Vo7zD6>IoABep-fk0|&JaK6A*bKMNe;!fKZ%pZC?eAArR{EFpti3*=jD-FEF#U`+aZ)<ML2=NI_JcZIyu38gYr!NmXig`i*XUnU>RH^;Z4!!&aXpg=k+KBc9fxn$Pw#CnUy7Wx39Jbh85?nRq3Ub7?f}LbMAq2ewQO>RG8<~n%UF*<je^g0P;V$iPI%9It_0I!iIA@ZQr6W#<!~b-e}j4^e!k2WSO;|Wi;Tt_jF^b*mWz&mdw=vuJ&q63u}2885S~m`PP+kK+C3EtIxs?5lF+Kj%3tNE)4gy#`n4lPBkALNI<NwD_#qIJ99_S1t*;XiL_4DOZ3X>N)tk=@)3_aZhC(;dA@rcxbImud1p!s;*EUXMAjET*7J^e6A}v^!mi+86@PPqC3<*!PV%|pC!ooqZkSzlT;!xBJu=TmQYy!-aD7nnoaORLvsZcT~Q+P;)9dN3uel)6>N!ar-Jj^F7pr48lrZ>o_6{=6QrG@Nk|K&t4ge6cg8bR<X5hLDD5>74Sy$Ps9yGpp4o@xm&*J5SF7U@956@B*IS0+#Sw6LTh`bn*p|DxI)weS8Rn#6X|_KNqTz!#a$6e!NL`^ux09IDSZiS<4e>ovqn3|0Hqiy4JmB&hy!RFJdC^03z+>n}%HV-z$9Qw3%;^ij86=wMTi_4q_I4jxn5Ew=#%k@O>K)H%`pysIknZgJVL^x906dHu$BXU8_{0PUFlz-p06OAael4k|bhsS=j9XW3jPb%`!=Ryi7W|D%zjRUCsklPpLRqCYre*4c9sG^cG5$<S2i?fK9}wT?rQ)C<@VbLFxGh=_%T&3?|p&<`@HIG?mYBa`sa*5B@qgYCiYZebvf0)cQRB1gIB%kW@Zr${>G)UMKX5R-dsA|g@2HSWSli9Qi()8oYrV6K+0vV`o5R<d(mxqvy~kOf)4RWA;KB^n>(;kNQAyKqYB{Icx_<g4V1>K+p%qAju$pwU*`!BK}7U?4g~oF!?2fP!YLaoMfy5RpLz;!Kk^I@NkKkx#6NB!t#9xq#O$@(GRQSS`bVM~VU~rwcn=R-FkFCELqyrox+Fqy@Aj<A$&Q^T4wqo=ys*A?rPRouf$WasE?$Q4$|9KY=ggVa%{ae-H?SY3U-e^FAscu^^zrvg6~8>+TYs`1-Gu8EQ2o0_ROFZsK1a+OmauBze0K5i8x^(q1->(lVi!o=XFjF?lr`VNN@rgn79+gUe-|VJ^#8=X@JU8anMFG=m+R@Qkl7D$|7REwqd5l-SebX2-QQ-vO)!qFD9SR-qN=sY6&08X4}x10fi51Unag54`=ZW+QZKc(x_fwznwG8EaALaf7ttL&CjZ=Z_;l(!lpWoB+L?@!2`AQl34!w~Ri?i%XVl1QN`#%)%BsN~4}~IfhQq_Z4<yX$!$8BM=F_b&#TBujwef5}MytU{BAFIMPhkPTo71x=t6eT<XcGrH$e;pl}bOXGpXn%`0U}V@yH8Qe#?x^pOXdnvd5hnuHyLWp-04-vgL5ieD?cj;rc`W*I`YUhsU5omqt`(;Yhe3L}jDab*Vxn$K)a&BN^bdMNdVtv50VVqp;5ar`J5euQ{zY8U^uTKQaptc)xiz4CUkjBIo~OnMg-KKT}@N5wL$Rc2TC_FsrF+m}_EI!DV}%G;U>19&l?y?1eb?BNFE*|*P&?(%sdPJ0uOL@U%sUi~z9=2a<$u?L9W$)B5`R5*_wFK=lv2vrpuYrf<O5+JYGD$|kvMOdJ}?Z3@fVv;utwYjmB06Uk{v*XQmhuurbyx3=aT0iHxwuU)gU!CX)gSDzODAYWl#900fAb)B^?IW62vBV&e?&mIydy#{4&Vpdb=F%1(X_zzz8bf}K1Fze0C46#WE24^&-RGfmXZ9ArX_18Ai36(P)o-B0X=;A=D+O0HX}Qpn)-YR>CGl<bI`O;ZTo_y;pzOuay<|&ho)dA?A*Y<`ZH-;UnB`YGt&WAzcncM!MOxEO5Mtbv8bRI+Oc9t0y`H%Gtljduk5$R9&X;`soaU&IVNV>3oJ8ilYW+oc91pq@lUJD`UhxiQ``qnXz2ny!2OACIEv^`qX8L@;333kW4~<HvFYx1U)WeimV9ra|_($=ONC+-*&YF><tF?QiZTshEf~HRI+LFcxQtZp1U5TA@9Z#uC8o>q;ofET~F$xns&{ev4h=&fby?R_Ys5=;wh)8FYc!MTI?}!z|_>%D8iWl=W6aoXXMRX`CN?t+qRu*jYi(5jQeARE4Fhy5~y@Q@BQ-3vdK~0&>o=Q?WTWwd$fJ5`pny>l8{gtWHm9<FE^}5Tavfw$1o6rDwrnXwzoBuSjpmhsNe~-@1x=R#!#MDP+N;7#yWr3B;6YP=+xKl0l)KXu^tnwettM`-`nf8!xFSB%|lg%0|AG2%SrpL#@V`WRSxeq`|56SIl)PZ6)cUr=E#z(W!!us67ZX~wHW8nV?E-(Cpt%LUzyW%j9auYi+(~Ng6V6%<EGr@L$anYj2bhrt)Th-+>+?gD7)aeY$*jDTX1~I)>c^HH0NVhNCSUAdw2J^J`K+94PSS3NsvDkp)EdJB5fEcJlP+09qYY^t=@+d33Mivw_MSDX06#b_YYTYXeIQ33bm+fA~LOuj=U*5eU#2hTT55!{fdjwdy5Wp(fmyeuTp5ytDioT32nswE#Q2cx=_h90!GJtxT;QZ&Nr+Um2jll4W@*|culYsm_A*M~*B=YNQV+}^xMkQjhJ_l7I@bckg0k$FBH9FwRPy@YrFc|4fv=yGKQeFo;`I|^d0JAxSRT`?U?+KCI2pW<^aDG-Vru_<Wp;ibOA&aG71v{BT0O+R{0Ltr?yU?9RAI*Ymxkrc_@m)u4?7M!=4~w}KLF~RxjoA<5%Ec=DeciS^4A%ARmI4d3DX;*kaXG#T&Ij0!VxZxC)85HoAu3HX8A;1mR!lIle_{VV?$CSqT=e>xM!Tu$H*Rpm$l2f?nnYt$B5i(2D`_zw^`uKGWL;Xn;1u#Y@<+P#SU<aWnCW&VGH(h!5i?A_tFudYjwd~^ajG0rH_n`eP<2WEm#NZ;UIjxw;%8%#c$iX!c;Fl$WSQ=`1MVl9>S`~cSJxUPYmmL2ij9!5v#1#_%pe=WRl%?o<3!q{oH%nSH69tN2!y+fv{t?g0Qk7D0VRs_!dRMGZWN)`0v{%{t}pX-pE?zc0u&>bsECWV?L{XKK|ZUjJWesBf}5#How|e&47UDajgC0aHqT6fnp@@$<?n-HNCbj`BgYIa$jN;%LSwgp0aaMtpNu@<ybJFl@=TN)MRjY{RKTy!0nGF(DDq^N6)joQe}&QR++B*#iL_(rHc0xvY>63D$DRlwI3_<2V9e02s$hm`9o;z{w?2WMz1!pN^asj8WKqDt{b#Wm4`8k9_w}X>#x-8}s@lc#IdKZ@Igsc9dg)a!qASF)C7?%OS21RygI&Uq?N0izt4|_JF#%daiWu-Qx@)Qv1idb#nqK?21AOdkxb|OV2}rk$al9I;tDRJGYNqE0P_w8Ebrw5}F#leS{<L*F0}9=v__2owL}!{O2kT^@&1%v#N&cKds(<jy(bb+Mb2Qh!?QLcInYK17^E5IFC|$Ufql72R1&DrOa1{IX)QU=UC3y5tfK{Zl=I+>P!Fa%*#pdbBgPe?U!5liOl&=%up0x1iDq_o2R+>^sndy;yDy*HLL(XATE-FOA^R>HEUd}B1nJ>E!@vzAFz0i>r{!67>DYp^2PRBf{8PG4ZDZKC=0iuYTz|kiR2ID9o1&u2U<C5|TNb?C|p42>GT=wG{_WAU<@B190flL_>r<?#%<=2GMg7TG+t5k+nojvZT7)X`GF%GlYR9%PrPe^iV!-n=Py8wtz2s4SI^j;)7H2$hPBcA(bt0nQMSQDdxuog=Gd~!3BLJU%kY>8AA5+N1@cM{3}Dm!b`PNuYc@!i3tTVG6%$Kq27Lfy#;g6W-fNc_v~MA8KRXKokh4H`25j8(uFDnTEFvjQR$O-*~got6w~L%WJ}%{pT%=SxpIYak-Ba*(yk)xpj*EpNU@m1+H8++~LPQ@p(1FA)WBTJd<E(NAnaOsyZ}%q(hQ>+|Fq=4K_Z-7(07#&^^!C#?_jvf(IKAUd3?6M3hVCs{+7g5c1B`~xmZ9rLXoSJ5~mg<oo2E^7l%IVdm#O}t_vRB`WswK3sE5$cW1^VPTvyA!@$V5~f-9suE2^9E`6c{L@;E_A99sPyGm>e-&EoDg@sK|5U(1a*Hd7{<!bm0LUyR7P`siFIL^B+#$V%GiA-p6^ltl@wSvum=Ca8i=Fd*dIaZ^85etN0^Rsq{*>FV2)3&+M|p+$=@5)B@(Qdk6yt4V67wpyr9ZVT1#iEx%E#yr;LRt;X{YIQnMyssolOIKWc<fB2Z~^Fsv1|UN!SxpDypg@YQtZ<b4Qs_A79kx<tgRcF51n{PgPbuPQ3d7__AkYW8Qbq;|liX)hpPlUr6FLj|IBejwsU2CB0%xRU!T=Lp!xsGLR!Cd)vBwxWLG=t$uKNcip~%t%I_g#3zY(*mvdNC7~!yw|#JUdr^49It3>%IFpOnMy%gQ0DJ1h2b-0{ioz28L6>wP{~SVA|uTx^#kBiKp=)9XqB%M6xIPz>I;gj0JiYUq%P{xU3D-^<5(H5$bNIv*3yHr0w>#_J7{HkqRXOFmzJ|v(VLazgAh3QMkwmKg=F*wy~S8BoE8^V*;LoaHY_Psugp?f!28b6r8X?*B;Krppt%)r)wr&4_HkJ;oP99o$|SBW!C<Zd24g*^4H}R1yf_m@)&PB$H-y$7-JKJcqp-nXBy3~G4rr5oMtPL~WkHsdJ8-i!LI<#_jH3YG=mCIcDqK)8Ce37THx#UhH!$f>)MZe53CWu|_HkMU*}h<`;<_CJPbv>?!jNTg!^9$0*m(a(DqGv-BN$T~Shvd@`p=jaseIVyfjz2-^~f@U23lT1_nc<`X*Ae}=_O4tAB9U)CkE;``#|_1rbxxt<)NL<-5Yj4KR01vHI8jWVfTHwrK=NN&+3WI0uDgt?WHjr?d=yJN=93tW=%0BdqVp9v{@Or*?s$A=71OU*z8<z<%;i>#AB5G`B*IoJ5_J1{I}qy1=5(5WI<a7?+TL1LT}A6LJyNgZ;qqFmn;^ISBoLyiT1bDR<7D!d>-S}!2NKNf8`ND=P`r>ki$g^8i=Z2wjhi1+H|GfJ$t@&GBI!uec=R>qQN1jWOJkFJ)5*dm;O{35Ep^225_CPB@aCi>U<5Nn4|ie^h|Wx-XTp8X7M5s(`r{Ebl~{|sDR4<SH#K+C#cvGP!@T-@*#J**b;K6#D!~O$CD>CN7$i~!7HR-*gtn&56c}w+?~;wS^Ngx4VP@&Sx{hn`n-5*tUHuM_U~*4!`I|t4CB`H#|@bP+!AJmT0h^@A&nr9|Dwzm5w-f;XCsBC2srA=6`$GxTFG5=n*<}kHS?=D%N5x<RH)qsf`I)edr!Z4*kqGLb&+ABVWuLQg+!{j@m+)ev?xXa->F*Vq%j#SmOo0*k`sbS-*^;FQ;)x9osul=8?w~=D@iOsf=$Nqc-}utGNZbzk_s3ecxL3ybejm7i7uMDNmFJ{%x1v~-NmjaK2T0a!wteNGt|1K9#sPcCV}T$pY$mF@DxK7tDhIgz7y(Qa>0jaHTK-=v2&d(Y*kT@yr4ptx*VTc3=-w<(j&puqX(gsadQFveO%NO@=d>^ob;>TC=h<tzgdkU|HqbK1~%uwm13G%ikK+YQoVoSE5XwlzK;F^!Nrf(SIS|E<T+^mr;xUdbHD^k?vzQB6uvKT)mp=%W(ylqv<d3*^=-_$x|vbB0x5spQF#(;O0xPRcvLvtCs_%0uJ!)fYs=S?Jvt+>(>cKP{HVr7VQ1f`bD?_!SSvO!*uzTs+_M_a;H>74Okc7dvJHSbOA&U<oCKbKN@Tq>A7c9$)J)N?LR=YK<boLR2h$+4*_aiej<aaF9J^TC8x!Y7@l}jG^X@=iZu%;f;mC7fQeoc5j5dO3{X1v7C1MWAxRT7En~Y$dww{tEG1v;P$0}e3>mS5pHfLkd<d_$k-9!bl4aWJ9oe4x%eTEJ#JL|&*cIn&F#MiSa593dp^E^eYA5wa#2S=8TT%jEu;(`9}x<yD;rySt`)q#UYoD!*k2gyoR`idvJWbI!;Nh{*1WY)cmKcFX`lWFZDGB_RlbLIZH5OfSq?HzBF2TWgk#Q9^Jq@>L5bp}z1SsX|9q^UCzCXis>09F&-`5j_R!<E$(7`x*2)sTH8xPD}9TT|+w(r5`U+GCtV$ZP-HYFgbUQhMvM)TWFsyzDUpx0p4Jy1X>2XRLEgw*)hv0x@If3G#(8&+dWxDuN4IZE$#5GX}!w@O3cd-5tE_y!qa-@kqZil5!+y13UH@3MKvSo#-XukB9UR5KH$KEoEX^SKRC464hOfE;@^dt;XNkm{asams5&(Vv4qMc?ef(TAIS$J>vx|Q;EFfE2@Y+H0UTt9IgXMKlVXDM&;K3m`1u;)8z}PVt9;o^g9ACB5cj8EZjUN2Zw9L=p5p^dQw?4F<f>mLVL%C*UFO*a>MEoAtS8wG3ndCE$AUblVck{g`%1SecQPLqz}?~%u;ONSm691fzOyxf`5z-1tdgL`w=2&#+s`N3W0IMQ3iYhI~iW0ApW$$hIh|W8b7QB97RZq)ah)i0?K`7{*yC`f8vy!4n=^}KF6hc@!w5#y{GkNX7*_xo5njKad^V{Wu%ahjs*kZhTAB?2K>zqc4Zy(05ueTp^gHkdaLtUL7&WsWW9^l<&NN?gafMCKTmvvp{j-C@%3m+MHwpo>0X85C6qo4Z6n|YMchY?>zRiwtzJ2zW3;0EtR7Q4c2PQ9S*{wuhg3WSn&7oyq<`!tgK#$%QtnbWLKi5>o9n8albfO%r7Tm$<oV?d*D;s)CTP$?Yy?A!<enm4rs9!{g44CfY$+Tz7C#yqp0h|NuTkM>@k*v~@n!@UM<f7&%S=wRPVmiH?dzBKzF9?Y^J+(csCOd*T6Ea&W9WoRF2W^;Sdy>gxfxj>>?Mw6#L#&)Y1gOQ&j~T<!V=`?X#6Kq!QoPpRFFoWLDo*hgSPX06ERSMzxMB0(OcpI;qMZzHWhuJ8;n0gF=5@3dELT-hNQXV;eCg&Lql8LCmCV}0X@j1G*|46;x-&V9~ww6jEbASC3smZ_-Ly=RwHKmF)g?x%m8<RPt_fgs(w|Kkq#ZzA;tQRA0=Ma^@eoUF^|0F(D^PuyN95*-pG!4P8LlcM7`I!*>r`WY2k&oH>h->qNY$2=!LVG;S?9CG`H!3XbpuUGZ^50|I+ye7EY10pOXNvTiEQbGM>m-Fka~DRA}eaD|SS#(2L<}T+W87HEmfcMPS3LytzcflgRJmNvOv_^}XAw+#ZkE{7kETt^~5ciY&&Zh?AfYZf37+&B6S?75&dP_`eE;0bQn>uA27TGB^NUAw(wl4HH0*hgCR@t%5OC8d&Ghz%J9V8$!AneRMa75fw)h66Z%|t`z;GMt#(GyafS^HQoYQ#0it!0zrZ=X_0y=tOi_R=S~@>g%cw7Dj$NvSh|F#R5w?Rd3%A5e#G{74E<2^L8J0G#iW55A%=_&IvsU^d%~okt;|wt@gqM2lUFtM22ypzQd>|V!q3H94Jy#}Q}BC?1rmuI^os@UgTV{CM-UMD9c|(^55(2+M-pF+*9gjw)Cxg$!#Eoj^!JqqBE$Hp({Z&!&$HyjkDX*z<QP=N#{Q%=mZ46qgfG2U@D_<K+R6L=AdcNR$eVS{Sy)^pD)t;Z^SYs$E)8$0gv^$BNGaKf*c_%3)>GrUf=n-FNL2NaE@h{<q<56GX?5N|=$#ADban8-<b3B@?2vJ>9z}Ep=%HLR*I@@>BiyvgHHZ}zY>@kCg>24pO^fC&vOM1P8J0CyTog7BUj{0<)wLZKHIFP=7lt<6*kZ1LVe*hrTC5Caqm1D+2se;&8wXx8fLubWmqTqLsCU)M_l*`&5s!Y(6NPK$E1)iGxxrWx<Cr`Y^}8c*Zr*^}2l6q4B6|rMh|0a5nI*<hin$=@pP`(w12*wfNXulE3|BP@?Lzu(1u|^^Fdo;KKu5@tzWHv2IrDMDevzo-lAlJRbGT$FR}r?QecsEmHVt)%IdNen5o^j4Nrm#%ZIQyPOtYjWwLw@Mqrtu-ibO9{EHTJE2~3VcwQ}ARy-M(2(5?7mL69&Z9rLz^S!pvVrsEj5Mfb`Rr3awoXONG+EbeRXr{PptzjQh<N^OPhk9k9Q|9<9%FoPtNfdHwME%-AJ#)OL@4oHXaf{Ixv8&#3`#m^iFd*UdCmCO2|MW{w~x7M4AG5lHVg$if7R0REV!U~O3zU^nx=+2`40bY-6(+&}#^>L?LX@fCl<1WDJd!iH(QXSz?ws|)7igd}K6(|um!AnQgq03k#vv9h^K5ejw-CH7IS_G6UGy}@Qf(1DW|M`ks{SjH@G=5jeH6sAyz`xGsfC|BHEe^H@SUgA8_H9W9roZ<J!ij6c0ZQPjeO!3+V!SWOW~zx+i3td`tXkk^o~XqUvDi5@*3g9P5KOc))DykV317gN5mB`2kjbAbY0qB0ST-yV-f}@ge(a7FT2q5J%hD=WK9p$mvq<~9nma?7-<B-uDZq!nRT|5u$1pBT-ErZ|I{nUh`RZ&QHwZ(El7AI9wORF_-vWq~fy@@QB6@jBT}h>CGQtux?CW)$t+oQVgbQd}WzmYy43ih*&&|5>o1e*xq$YPjkG-y|AuSNo95NaiIPC*NY2C5zRv{fp@~?S?q@LU-4H6rZkGCSyw35$@slPI)j6?~O7%Xn<YqMl08(0&@_caKfep0a$IQ}MJ8)GrkI-_(+=vU-69CF7)kBO!3<bx(+pRENCu~P7LxQ(~v<g6Tm?N^I2-Z2&n6M}C2$%40xHrZhHD2`lPv`eX9u6aK9TZlOqv(zYvR3$6TkoIAUR|E#65I##}pJ*+(qK#DWE{ETYGH-ZMpZzs%vzsB!OoBIy6d$o00w7I|ar3@<nByyG{a;QxDhZXj#54qWnem^V8xpk}uvcH`;t-G`iXZo~N2=I2YcY?k*#&U4_hPCojOawj=!wBU$-Kb!`v*Z#ps0tQMuBl?iVq8-#iSI~n=@OiDi1?p=(Yis|Jhqx9(quPVqUnaFU?ZHqXDQlPtH`m2v$$me@4nTYVx5}8_jw4Dw5O=;<H>i`>+hX4up%K08yf%5gFD3Mu|dT#xH=?$H)aB4C*(*vJbWm7@;Qox$&3+PBGp0z=<>r|HUj(FRN9d6X-F)M=RBY#6ft=dBI^CLa#^dI?92a37?s*)~_HtEs^&i7LzYd8D<Ja`G^FHEpRRmA8h2<2W!Cl!hMTt>pP_5u7^X+ak?6}yj#20xMeByWt4bc2FnCEKIB7!k$$bglHoxw<X4>rYhv34)mjAjX9Bt^#Q2yLImbpYJ1FfaH$<Q*MDlziBxTxy)U=h=*Mo~|HbR97ZL+>wjUcHAj}(rIjuK7b7Z~eXHrA1mKce{D!|jc*TsyF`hlLs_x^)o7gq;{=1B?wn=<Ou-O;`^C{Zr<fa3*W0eRokkQ4}wg{HST9zD5)4J5?Xy)&P=myg~l%;bho;x~Xa?BA3~(TNPIbZ0PZW18v*wal^*`%*sR-5C@WXS9l5?k94W7rdP6HHDYb0%qhnprv*DF(SYf=qw9=u<cu@Cngyo4k&MzT-%)@W*awjBMH81g!GDw=WDX$OIE?{8JjY4{@6KJNW@^hje`V%xo*ONe`^9_92ry+0rH94RJOQF;9kzC*bm2S1W55b3V@)XyPwr@R1k$Z(bh#M)gOFq=cT4D7HHiNRBvWkNfKD^DIIikTDnzIg?#G(cMJ8D`o*(*H{MC}q^EKYW=J}O>Svv=Zu@Ee^#iW24o!)EBkOc!Fmj7VE3D(*^wZ(-@-bs#1@<$HFuFu*UX1YNTRplesq3D-pgaQ>lA?o5aV;6%^NcY@eoCJlQIBhDVvj-L5qX(1Dh-JVVv)FcELm+E0q=1bb4s<YU(w%_F&;g}X1U+XX@dr?%d>COuE-pZ=v~W*@y3;H_KxiU~E%-`+@x-Hy&m(@&2F1ePgTwV&7;{LZE4>92Xi?)N<eCQt35=ZPI+{T$nl(4>@x2g6a3F;^?7DmqE*nS0N&{^|#nvnUEc&<DZA?26zaPSezrU!44)|ftB<xx*mxu#3rDe2-hGwkj$u^26Jza2|rO_A24qoQTh5WN+?ae9(&w?1^i{|SjX(^(=b%!mdHq$sYjby*Nt#p{Ul1h0OoOZE$dd15lysYs*%2S)G(k^q6SVBh{pC%E@;I%ig4+8k}i{-T`cGnMU?v>{d21_<PVuEYNY1z_qrEWVl<r+Z=YDo;k_MANRXr$%`M71MC9hq@kabFM-MMRZ2%AT@W${GB#Kv{Z6$U%Sug#e%gg#HWCugy54D4?a&lg55lrdygYX;C)54XiK+-s#U%4q1}}u118{KJqQwNarKvXJSAZZGJ)9dE=XKpypTb>-iyjm#4yI_0q~3g4jhnAH!+YTE;?Rq5>=KwX4^E)FiN%TgfV%gI&lm*DjpS1ADC$tjqr_Oik9GiqaNwvcQ`b%;27|4CF~faU}$M$@R;FDRY6Uft}YgK5Jepr&imR)2@Yw8qDArzcy;=8qs6-=CvSw{1fdb=-|W=it+Ds3aRYHkJZUcj8J5gP0CI0{%Z4%{4kBYb(iS(-7-!h(4GrIGWhNE#vm6j(vxx1=+=wkAM}6JBUET|qes)71nF=2un(kqh+?LnR6b7W3QP`e3kj5R^pywpw6Lj5JtN(7GRBlLhGyI?gkbB$?`)cGfy+`R61pW6ce0TAsX{XF9$%{@6Rk74sF;ChISZNTEzLkWD#!#i3wmFuh<NqtPeeQY`0YrjgugtuByE}s34~GZK4;iHyqnZ!BBpR5rcTcS(OXUWoxB3B1nNwnLby#;hGsKxs7f}dIDr%@P=Y0~Ou+2r7~`Q^h0Ejga@RooHwu`QhN2)hEKmEQ7syYv4i+{1)B%P!vl9sdm#D^Hw6%ykkZu-~a-G*Ji*B;@awuhoo0T;pew#0yJQ&pUC96AQQ%<$m=sOIdz#BsZW6yTlxdQ?L$<K!Pui`R;2n0cCl301{5JEW8gQaVNB}2Xvvt8itS`-{`TU`~hChO?v+!`JL16%H?EjqN6Qf>9)#3j;`tHc=9x;BLW05cvJT`T>w2Ky15ntJ6Zm76F59M~I8ct1|J|M?ZP_$f&Zg(0Zo77#Ck@hh2vIP)IY)xe^OA!pd_<UzX{acAzP=$`KLpQ=)iana9k5ua^85ANH#JqCopNM>k5dT;nm1t@xT{<omhfc%u?vftvqtmSmF#uXM3&o=^ARovOL>8`l=QZl&nUl$lgQKk?eW^Q?`PJ-ENOUVpY$D^dK+1rApOvG%q4V$V;94nK$J}0B|23F;-^hPNaE)~GUrSM@Q!A@*}-PF%g9^ODv(cUp;B0Vz$ABp{hc;zlIpMYrw{|Yx#8%ihuoV{_$^4msrj|U9@n)$f(98m4Tfy>=u*c9n~g}Em(f4vg->EI--uAOo_@S_GFh-<6}(vJ8|IED_VX-f7&X$hRe2MV;pws~I0?zS&<-OyvLz*pg$CUIQRJVHNxLXig^e(aC&>9b^_`5E>n88T+o{P#!4I2RocVM8#=XQ}qzcjt%7$cpXq*_sb3Y5`w@^i13RdY=Oms#qH*^<nEia9F=hq-vGQEb|erdRsAX^OC$pID?lM-*(F|Y)_(!NYTIDzbyFp(zQNs1FV6aQ|RiDl9$P|8y<0gq#}|?81o9wSg6L@WehW|^Rva~XlldVVwsoT6jC~jj-TJdNroOWqHYsf&d@A?DjFw7?3a{^cSkYJPQXz7JkJZ=kMD7)>JLA|5PB*Y)8oXm^RqnJ@=|P~hZjRw_}^vmZP11prXcVfIxx6vL~8NworbcFj0X(FJmm?^kWe3nw1cv)%>~1<l9YEf;5l(;1^D1l(mYgu{GxPRC*!e%-k31e@X-<PyCa+rDCWklXE@H(ZH2GXo}6|}goqco17X?FEW3e=a}-kAlek#FE)Y;S(fhE73dSa^kRC*3vr*|MxpPgM{+IV}ldgM$Z`_mjyHvoZk+S()IkxW=&3QOXG5@J3ReMfL1Q%3LTV3k#iC+p#K^Wq$*VMX19Aw{ze<R?1eJgHD0+NazWXp7F$co@+CGOOno`15es{gG(m1q)OvIpuP1wwp!v=m9E_SIiV^+?B{V<uv{vg3Dc@e}R7Dovfu<z)B(=~OV{LE&c#g(^SJP5>cmZS}*j;i~%uguJ3%obo6=L*ci*osn(TM+>qMtHT`W0WEYi?|<WJX$r%IRse~%WonnP$&%n*<&Vxiykn4V24E4Od;;=0xGk)#wFEC%pe(4PPD*=L9k`bgYVCYbW!JtHN)tntY>U%=Xos*VpZbhXLn;4orP2}*+%&|S^!u@3eN7kiaU5nFo1*IGCKsdI%~EMC_~KwqVNSc}<?n}@gc{JEdj{E1IgE&DYH{YxfrJ@@%PVbha}RcgoK12Upg7tvUhIYA;T7*6TKMu07RC-fzT>l`XGx*BjrB*_Q0JS|i0dE73ED;3T!WzrWt%2*WF^bU?z9RJ@ouWH`YdmH_5@Ahlh;mg#Av1gT@MiZaGFwz+7)0xmF1&I>_Do3#RtuFLG-Zxsvz(U<X=c=Pu8U@S{pc{4x4myG5J4hAGT1ZdV}>XEugzj*G&O&7-Bu6fsxSN@PTL1Rz^69$Y?5+vHuU&oP^MgdjwX{4#Pqy@CnoHI*ZRIj=JiP-*6|$9z=cWC49uT;=tL~vA>zMq^^^3HaA=zpOa>7gaRHpyNwQh(lzNf2ie7fH<HUi9IK~FykS@(HVEl(rVWz3lNXr63M&824$pQ>o4Yk@iDSbJq8-gBPxeNK;0vGajlR6ib^l{jlxz`{DJFkq9@lDwxchsWmSCkN6G=gW`lkd_+5G0;Ce%2&ImaFAu<|XwRm<1AVPXwg@>FfpH=zqC5Wg-{qa~kqSn}z&%^cz}!26FLoy}D((*uMNN*h@ldNwTQk#9VP*Dpih0&y|G>4wJ;GTuy1kSpsaLqE?H@t<<Q3Zq($?LDi++x`a~z0(w}{@`S&;dP?`Q&ws>aY1gA;4%Y^=`-c@8z4&OjC~h;5JYoZK@>A9GHGeB5wv=-xmfojSS$vl!p;_8ix>-je>^s(rDGHdgx*KjKmtd7_10JOk;3Ulc0IzoD6LE79yj?EY~>|>C9YlRGTru`Fa$JzzKr+)Oc*p%8W7K<hIP~#a7R1<u$6R|QQwC~dE9lk*I$@nBw+Op6DTD9Ix?rOryd|<Mp@SItFw$9m&;|YwGR0F5aMm4&vL--6><S~rB+E|ai);-f{buoz$Ep94wjt^eOC^PDy1DQkxKEqpU?&=b0&bPI5JNy2`OPv=)Z0kRh|eB1YSj;2T^Y%xcJa1=FWY5ul_o1+KLKMHLZDe)s2b~EvRaPRIjes9+c2Tjz-8>0FD6{Gf`@WRhB81N^^w1tDy}f@|8rYo!hS&Y-8tP<(tUUy4eI^FzMnvSJo!l=fA@P^C-RZBc&I;+8hH$3-~1-hs31p06mmbHG#or!G*17>7mGNWP{6C3{z2<R)n2U(KLjq3Ug*JsgW*0fqeQ?aL%cE=SmfLF^Y>}BjYOMt6-F_W_CxuA-<SxRBD>xZMHxF?XF#*u2a_*|MXv4_E1*;p$3EKSg7RaA{;pD-Z<YCIZrSNhsv8~=oP3v{5&y61C#HP&|`>C=}SzD4CG6)p>=*rLq_OMS+kiagC3X=#-;paWY`f$>BZA}x?o{5z^P4G&=~QjaZf_H2+I;=>LDG)!;%#&mt?4TLI`BM3~aF+6bh_TOI-@`r$AHmr!mX5MJ!JSC<IIT6--?vvL_ei$tAhG2tp#l>UPIP?dIu!WqM~DaRw9hcucE}H`9T^G!dBV@4o;!;VB{jbl+q&5*12rXFB0-hGk{4+J8D>(sA-+6kpoCW+YXaVYdZ*FKhq%ep&|pXbn>j<@ZAw3Hh(=BCjk<=T-Rxtu-M8*ZT<)S6zr@6t)4k2MRS+3NUw^dd7rx_tMb~eUI5P^6!C$UK$CbJ+%ARuf|T?LIDq(h_glfd4*sZCP+<930!ViouqWTDF39N+NfJyLvw0Da_4WrBt2#%x6_=E2yUs7OtF}#s1hDV7PQ|LfHv5PWFaH|)wn-r_!q))f_yXQn8_^J3xd9Yhe50G!Ky4xh?z!V0yg&SO1uZzHmt2Qv;P10C;0+&IR4P9H20rr(5LUB9@6@Mr2~;zkW0+CDSfJ78yy&a+B27hX8C6-&u7203HUD@;RcBzTiK1aGp1F$skvZ8h0cWQ>ON!Gec=}1r5VrIaHcuqGB>tk0*XvWy0uI{9I(6M`XC0EhlfswhxbU}G8<C=-gAydC*>6Ag$1MfW0n>}<rfJ}MD{&40375HxqBo`6R(w#<rLD3{4qW^IkjODjDR&LJahH_pg$grpx9SIJS_c`_+X|j<+jCnS~RANDTbecO<E=ZMj|=RWW>yr9tAydV@0dwXq~xcRLu!O{sDp%xK#lK`}u}4bVr<77SduXjAZk)X)ctc>ISs>&=~|?1l4<nrfb?rP+4Y2ynZ9|`8$dS<5VB9w5dXGoQJ_qk=?MRTn-(icjqya`n<uK9(kQsAsMe{01qRsKpYSwmXsG+WIuH1@<<*V$@L%Y+=+sw^c@uluhp05g5Cn6{vRu+_!><lCNi%b`WzCmbB<mrERX_^J}KnWkCfNJSykVY!>TELt>_})2hmZ*8=SZY$HtLsm6WyWLfgAHAd8sQwzIJUNW(U<l2hohWiuHDzUpbsBO-*h^(?eHBF6^Soz&MMO-1H+x8bL@<9ACS%n702L<6qZv4iX#Ix_UNC?{GxSiZaI`GKTc0fYHk&&bd>!!n)Hs??$5;R}gQOk-c6B$WnGSFpcq%J-#Yk?4E!?V7Qu?g$D{9yYvp-YMAq2i5x<vpi3cMw(@S-GmxlKVYlBC3oKjeY<NF!%UgPHUXy~-;L%JHZnW8f#6+%Xh|hpD=Aj4fIzj+C$_+ocsW@e%JGgSS2>b?2PTe<>B3+2IVIEax&8bg)`6?+G`0zj%>{xm;H#7-#N`uhOJ%qTf*wv|RUW~=iznaj_0P5jB`UhsYc925`uEY_wX%V-0rMMATNcSXQ3B#cE-a0n6}{5hX5N0y)}`0rw8)PS049@J7Z&~wIn^5Q?9Ai;SYdiJJ|Z5X3~Vfe1YntJE9GQ>r@2YVeNVnzJ>!#a9|?WjT!*ALYHfCNAV$ecumVV;{(VFRvN_PEkBW+6EQ=-!`k3>S1lcaitJQ{U7}c<Fz!R4Ben;W3gUUp_)q>D}@5EcO8kjjqm~lcZZtTdpgHOTCL52LO-`k(@XbJa(Qlws(t@TfTmo7Dj515Szfb7Xf+R2Tj9LVVK%UZ~AF6g`nr>*c3joY1d1F|btqz4#YIM=RSOl{%8WK!M}ZpWDAWFdxi%DWPR({FvbBVGa26@pT}8lYd^*2hX%ei%4=i2XN5gz9q1kb#&Tt26ww(S;P8e&QVqiVdXUA&84+vG3fYkXP`fZW8Uf=-=QvU}ineQ0)%N7gMniS4dJTG+L+222^FgyAvqikfDd$A&v%{fHS*3Y(T@&>iWZy|A(+EIHk;|*0m2gYl#djp<jLNfI4EV1xE0DJtr=@G<5jERY_<7*EJmXJvoy{+^0pu|It=?hb3Z}a~|#icom;H1QtLG$U(DtYwH~jkRfTGpzst%BqSwB8NSyIL=|0Kp$6r!gxU;389W0_GtOi*&qkAF_X_AQQ4eSY<Tw!scBPl2i$B3h9Eo@1UEWPXL=#?N_%_;#<&szS3ukwt;0G`bDcYGkb$q2BXdo0&bgkh1_f1OutjJ=I%$qZU4nGGg!tF@i)gyv_VqaqgxHno{5N5J<$4=Ws_8uav(5{SF;pV;8O!zucu!j9nDDuh0p?~Puln$V3j>(BR4A>4Kqqmu51jc-7iP{*fI_|}j@W?f^$eGLpBJ=M`ct~)AUZ<m8`{s~cQ|~CFGp>}YuRNfBFbkH*gx2cyA%7I*EMG0Q36^WuEQ2!N13#O1;eb6q?{@hEkmC3A>~U-|BpAo^H-)KLvQ8FGDu6!c0|LaXOg{#?+dLETVj5Di{%^arW!j2SaKhh<@hP!KEX5s40P%@Eyaz`_)VSIMqX>Ta*_UtAtH%Xe%XS~#e=y^vc9wu>z&3Vj|4FUJ8Pe-~0Rc`Nt*YQ<fCdS^qApHSb4yi}iF&3?SPY-Q3tNd6#Y!NS(a<3(n1z<mAy4sG`F9L2+j(~O|NR;tj{%(sa>|=NL4hRDY^zjT{`3pTO9r*amEkfF+g{89zd?^jgEb3X+>Sp~O1s?wxK{9j$wozX->{VH^pW^E>r&`gKn}TStt-{W3WpGqkj|Hl0z?uYU?m)avA^`%$3n&fln3V7rjI)>6ARX{T_qfdx(a6m)w~h)1b02@$c1Unvo{ohA54vmlug}C+R0S%y)0LZ@1C!xDKj#S@0NjwGeW3=Z}?fwEICxM4_+vt2cVCbC}%GhW4yph`XsDc3D*>pl6qQuy4dWaQO~F`_va5NKqa*y%H_U;t#Criqp>5426Vzh?2&Vj-o)G7pR(H)7M4B8i&3ZQ;tF1$*ctV0=oWw%CYqk4j+i2_OJ94pm<j96IKHgpm1Pi)3;LBzxD+C1KkS@+?OJp<Q?;}ty*ljf6fnFGr8Pa}?i0{L32B5?@vdCY+)i}%4@ml9YlC<K_M5DP`8V0qvk^f>^SjwoucxZ!wCuF30|CxJgU@kPQ#jisdR(?#>+J>#zbq6h{;!FhCs6cC2zMDeM*+*TZOa%B@aFosm12(>XwKx7*Eyafz;wKein*X&-wf`9(ZSA@rGU7cmcyUC{%!JvciY2eX_>Zlg8j6dKXLV{LbXmv```+BRoE=JmkjU=Qa)UwEXg~jBY;&hiO+$S8X!jTC&nf7)^;BFK?2SJEmLM&OtLQev!c&OMhzXB{><EUW{As_DvxI)^5ioxq0uH91?j-z?4`gJT_EBSGyB3^ecn(oOCvD>Qsfy);A3f_Sczg5s4@k}kht)a9LK9r{C&QBVZoYOF{6Vma<KE07Nm<6D#fkt2cRKi;;3zNhBs#}N@VvBx(h|T*o;(AB^u0H)zKX6_2Ctz4ijA=p*wY&{lumh)&YU%c5ScnFs0*ZuGO21@C#}*aU(fFeF{envPN(?J}(WuJYSmqzBalxb^_ciA$Y<({MJ!U4)KU48Vc%@<7`_r^W%cT^5^knc)CHJz=$RwQtIx&m6Y6rmcw5e%tIuNQtay*!5%p6;ctRMfkC|RDh+taw9+O%&0t2POP{XrjoKZfR!z%hp8s__8cl0x<u0guyf{9<MpCk{SWB*`v6wG&&0NaK?2bCH9Hur6jWK-?vQ?9M>v*y5Y6;HFr00SFgv<$-xruGnvtlC0|3#Q8Gphmg<vLjWA)Y-MPZmQj&2k`e<Bp#XoIniv`(RJmd)GWQK=A)~@wmT~EQrHRUzYSj-fO}~kRy|G5deqmod725j5QE-+W-K8^*jw>`H~S0G@Y!27++|n;lQEUH4u~!?6}|lRaqvH-QB(UvXh7rhztM#2ml0n0Db^|0AGU3eI-pa1GiTDD&Y$^;}6%zmtwx(9rWxZk{e(y*Z1bXRa8|vz3xX)HC5xqYzIcoF!?u=uaEpwbDnJlw*-;~-pznrT>6`|8@*rMn95plz=(Tj@Inp+2L%WPnRHFtK-+44)zqu`)~8bbwW|FukoC0s#`gmR9N0~~C-zd^onFcV$<47ALE}70I{oBzdSmG03`cw?c%Qng-85l7H6Ek{@X(4B+v(kJ(m6^^`{<_0^rPqiR)|*TS)FzMaLTQl)?2G*i}Hd=QE8bN_(Gvj6E%8EV&(1~93G&8?p*riT=i0|HV|ZU77JWqCv0*Rry`c2q2X1SDg{4ezm)%q-iCa*>;BQdO5P#-0fXaG;v)9=XupzSr<X?C%trICYP8y9Gd0?83}x9kg>sK;_m7?B@<bI#z;X>x>S1gg*4<<J7z^cp?k5-hPLLZpS~DZd$QY%Awi71l<ZK<-l!D~HtyC0u%1TW${moP=?lK}HKPx2y`{`@Xrt4&^vwdlVlibHUeuBd@Gk3`{&jDRp)pd(r_6~+$?<>MzX@^%wh6BqL*DTuKC^T`}mWr~yb#y~4(li|?icz9e^~ItOGpXj#C!(q-S*vs2rH~DQvB-3nYRxwo8>rHy_S2-iM_*W9vVY$<+FFDIhM>3uoI0BnmNCNs!ouM&Do9lzh9p6Xh=|NcAQD89B*}F5XTVj^^C{ul0S^PTB$@8n97e%VzgasCASQs_-O}2W`2`mk8<}-xDdBFR<Bjv$#U4BWzFor_Z@1NoKv;xx^aLrkrw0LX8i*b^NlCiUO8}z%QEF3Y)a<TdfhU<z3C5f8ltHboA;RLv0H?POJA^an^NP!Lr<(JJJMUM3KIVy4BKwiiNmIrUV5CH{*+5ex%z>%f4|%v3eP^lk$5=!=B7(&|?~kwfO6i!|T1e3;v^1Q=7;M9BuSBya{kY8c;sd-1bn~Tm4@d5`H6Yo9nQS*?XLm@+6z-C9Bt&aCRd|@_u%Ny839POeH|WS9yCfR91IMIrw~P8F^nk+Xr13-s7`W2Z7OXE%>Ba)1f$PuT82KG;ZIMu1Mf@ZvK+tGGa@~g2@+#P6u3g6K@4ym)=R`?oAzeSt_%JZIJg{OArzzAx?ztyal0z6%Oq8GwsNdjxjvI;%mKz`=yT=1@kdiGcYw4WH6V-?;?wJV^fH*Z-2FF1NJjJ^(uHkK<grC4^xDRQE6~q_>kB`uwkXGxfBvR7fE0;q-#BC|MySD|fdVfH#rO><z4=w;S8gPO)8aOv8z4qf{5)LsEgt}m{ek|@MF<2<WS3w45Iz^PO?a{_07|CZUtvx;)=*RdKXlJIF6uAtsW}(gSS51IYi$>hv9=Co4Z7xbkbm|fACpe@wfXW8)8n7T!y!pwc`ERlAR|Td{3Yw!(xkiYhhwyObU?9_>>7}(qq5u5@C=@BuBjIeBB5ob=zR)5x<z*jq3Y(~`fQSDndD0+x_6T-_?qdI1(AazCHR3S`?%Jv)PZQb0smDX;i@Ng`L{dH;-|y5k01R_-Ya90?D{%3_@tFVEez5IX-P}76@1)!)5yHb_%uw7d<e9c*I}z(SB*Xxq5U5Pr8plBWC@y*GSFb=RPsE6NvVS>S^bK{A;~>4$T|=$!=z@N_{)bw6c#tncWI2;WDEZRBi_FfA^0M{vZe<qX;8ds6NLIDsHP+#g;-BOMt=|RD`R`80-X9&4{Qi1$iu$VJ*Af&eE`@-gKeQj<g!|#Zk|acsx9KkH=R{Vs=^#S%H~}l~^%{r?O47gKa)%LYc}G6iVOYfxTUp1v2+sC%&5rxX?w?gW{I`+jVK*%q=%gh4cwsE?C`|^K2mgsRgOa#XfKF+uZ*MaIk@s9iptdyB^lV7BGo~BUN}2n)p+1)Mhih-Ay0tFxPV%r)OJEM57~mEK$WB>${98<C$K_fOIxLU~lG?j@izXir#y}`E6+z)|9N7xF(YW^h9DRNoHA|r%;;^C&a*~+y62)70>>1|Jo%p`xvW4pr-m!>$p+Hd(_ynwS*K-!o*Q!Vl?8+;UJr7RPhI9HHX8k^Jzp26VL^Q;HLpXliAn{xozOh$QY&t<+*UwbljG8#vqT3eI)FJsp=cb*8fdP%T-w(ryIAD2)j_Cv*>950Nvhgu;U!%8jpp5qF4Qc(eyV7}-$R;e;jc0BLoMf~T%3WRxE1vw03mVo_)I4EkYJkc{qb#3=ln5ise1$3fA2Oxy+!J%)A>d)E$HR1HQg(*+=t=1ZM7^bft~~ymTz+1tEqc&0;K&kp$Xxu^;{ZgADP_9ASZz|?A%VtNH{ydi?b#2wR<w#6rQX38+=B;b9e9tY6$fP6Y+q2NTe(K(uZlQ>8yh+RZOV;OBAjSUdo##(cX+ZJQ7ZfR`9h29DyZlr;LIUbvrFf!2eQ`E)Tk%Wn53WS)jDM94&3E6J;@~Vv8@`cK8D<4V+*wguH*7bpSLl&Dg?x&v^D3we2-C9Dwi)>(mUeeJum~X7B>J`zaO7=vK0f?O!D`$P)7SBf=VKmqoqA?0fhOfiA`Rud}@m!I(&*QB7m=(g#@%5n&2a6VmIk0rIba~5qC-Q(m~D{G%=Rg9*~|hg+gINP@Z6bO(IfsQE@--o41v4{BA3%Uv48Hy>yOx!<#=1Y=#P@x<LEaFl_?!bDI=kv@pMjD>K^CQ66HT;R8){zyOUPLT=*@Pi3Ivj$Rv|#9Dr9$`6#f1kP_;Ih8$P?8HWngfCDDK5cPcNgML;#PA1rJl1H5h!{pY=%-gYg5|-W;f09;4RkgK>}>0k638AD&5aI35seXCC-4D4x<VPZHlQ3_rpa3G54x1$#@)J81zB6TzjI*9P(!CaIH`=@>?j}_FJYC;M>iA;#ypG=3$~ED@{NYHE0^ZGeFcFH=qr@Dnh0eo7u_4^SCyoHuqhXfT-Q{r6xJlxvI>I&4+t}mS2t<pTQZ}=^}Ag%0iRS|%4k-TMaGDMga15^Y1UTgM>3EFR)=SNYa=LlFrfphz!EJ_bsiHUxC2!*5PYquK)ik6Kh&uDQ@AH~cN^ojwQ7csC~KrxhJ1qM<Xpm4&e}X!T2N@27jD!-eqQU}x}i^tIl8$fJLsQJFCmtzmaeKx_CK(2@5>BRugaJI#TN54jJpWHS$9i~=e$J#SweFZj*gx*hA5b*A1P}S9Vwg<fNNRNil`eZ8Lf6O<i)uOSOgKK<&IS`a*G9#(^Jk!%(<pCpB}mHMO|4EzCli^7zH_P*M!X~U{qeXxYkCZQ$!fyl1Sx*+0@5(Q0Q=PO@Ij4QlXd=hP}yJn@qc+-#j~xs*Wm;^)KzN#$0=cI@NZBY-*Am4jMx*50D&zxVQ<L9yb0{OxC-OC2UadKa&36TGfd^Y!j>MCA`&}A5ymlh?)Ty@pfQ2J(H)y=nPj#J%XT09V)v_F1g|1={qg8Laqyp%NXc(pNM+qamqe9r4`aU8GK#J4~#)uMJP)bqrey+`psaY3z8nD<+sdFkBfNTkvH_6c%Et}t0UT~P@y(5mQ`=p$jCw}zIkmpZNN|qqT5dm*DuSjV(c3xUn&s-+K}_p$2izn>()}vW5qT#qbz>MiJn1|z61sINV5r|`_};Nm|KYXoigcDx<&4~x|8yq)uKXMDm}&fTV8oe@Z=HBzw>uB!Ao0sL+JkFf8x*~H<gQY;KGBxn@2r2b;P#<--f^ZHo^AZGu}eFf6@C?bhRSGuZ4L0dLd*XCVEjVDAF)dLqAP?<nKoUoJo(A!V@5kq51CLb?r<{T{hbaR2&No)=6^%{PZ=nG~h{Aw9O89qiBPOS6&?{)~Yx=06K=bBgLy*g@J$<ofz+CYP_-|EREGnK9qyP+AVpb=ut*c#~9L>^TgbmSomZ{wsGrAK3UfaDA~gnJpjYwq-1&2KmSHj#5rp6lE=AHU6$a>QEhY&YWBTx==o6g-k$j-7x8$14!ed~r9!c@c&wI|iE^Y8Pp3!9pv_2-{T)wm_}QDZ#aPms<M^6%;0h)SEep=6W2LP}jTw$SDsgCHync?CyaXtjc*wMwOM0}Q3sc;hyam?DNPAmE3)7?iPHYDHy0VltBw1{Nh~GGiq3*>W>f<dUYhEkPH5Cq-7|xU`JY?=c8yUgrFn~y3)1~1ncmL=Z8B+;JWw5&Ps{}YHO3a++PBUAf{T|t1=w1_*Nb(_B-j0TM>T!cwsCv}ZhVCqk!{~)NyC>|QSbe`MAar*1Jy$xNG~smXlU0?C4b?V12VXq~-Btn+S!N(1)qyk#h!K_S5JEBJLkV@l)~eCOwZVT0F+2|ydZ!NYo%F|D;0v~(=Sq!T+{O|)A?EkQ{4#^xtcQxdUCfxa8ljSkND?g?sQffmD@dUpA^tlb{6i@@f2V+TgE}No(ME-;UhFSA>K7YVKuSvdbn~us5CJKQZCft4QoL=>NvgX<%Y8rjxHA^~+#*~vMYRRzpPL&jD`&<B0GFQWT%ru2vO)BV&!|%X#3?fMB7!aNe1pSNpWy#j!T`>ClmDhruQrk5azeW*dB>JOS5<m84;B>aS9vl3b`MNq7K4oqw{u_65En#7a?jN3vfGPC17h`$JHS5J11KQ&npJSa8c9&%^!TJ=)s%qLclsNPxqiKcXh8c~)Iqi@HZ=X+P2EnVkyGW2ETLDYkBC1CohW&*93Y~6&X=0oY4E5~^7XwuP;Ti66RaTCVDIm1LdeGV(|B}^BPqm~d2lW<Mf<6bD-<W87vAnH#)8_*IgXm3ZhF-Rra$E>Pb1mXR}LMMCCcn3QWH?GOyTAzir$PS<m;U2>oaF->LL6DG*@HrUy5(tBTR7K1(=X(G0k>3NN0W=vmX=%W*F>|Phj=}()?}9K&<3k_>i18_>02(d{C@|zivvQd-!x3nFhW|Jf7(i*9LJjby^~sGHLjx#tJPCCpW$b1~%F<=!BmSfklD+9TnWUG<!gs>>WTr27NVjg^mYE7>Zg*5WEi_KVUEAC@4tFSAD!t4>O2C_BfV$#jso2Ct)>$Jjs@csri(%D4SZJQD>TdVWZZm{*I(nUJjT0(fNSIfvuF)>{<v6fpYHf+J%QFe+=RP6ojeCB4Hw1U={98r^t4TqVj_!R?LQGOEv|MBVb=0p_L7Q>MDO<QDzM*646Kw=3|sla{#-|NtdV*)}2!F6H-;8npbL{2?#_AfW&hN0_P}3kG7Q1tWrGd6_hkki`-@~<e)fIAKm?q4QPY##2BzTK+UO{l_v{8aSOs!BH5Wtu|Gv;coJ)d4vIchW@HE!w5lX?zKlwFkT3{;&nvPGIoZ-MN2Z%XkHiuDo8gyF_(dDnbmK)bk-A|GSv>CS)yn*fq%aWJcqt6FoMnUh63a$kSO+k%-x;?xvt=>oUvK{>kuuny`kP!6B33xY)2lQGXEYK6F=gsk=@zUkmNf_{0PU*UEf)3$KQ|*J=~B?U1u%o#R60utdm1RVBpGY3c>?^E%QPD)<IY2m7t$Sc%TdU|k`>c7B_^EEY%N6_@u^f{OZpA&Q4avOQGNWxabs`ICLb^9vriyJ7FD5EpTU_<ut!G^G<Gh-1z2pFsoCgKer&PQd`5}Gj~op~M??jZTsU3y4D%f63*ookLZIqb_H=svRstJztG-gV$!=NGy(_ZL9fRW!aBIPSs~O}S4;c65!4Ln0qZJ&>`y{#(%iMR=rNlY+jgUttKMd;pdFZ6BV<oZ}PgX@h(AQ_kTz-kB_nFwIbr@LZ-XoTsC<Vr5`rLU8u;VKS(@eg@+WI+$dqvwu95cHGi8k_?pu5u7piEH<JnA>|bJw(cw115^YePf&BHX|0TsvS89hTPo&JZC*-w+D@`#Ue?J=qprD~?R~6SbivQwfe)XI@Tg9c@<5ML$WA0VJ9cfwWNkwO7x?=9a_PJsMib*Y7~myJkSn^hjz}$kKPdGOv4L%Vv8m2&ji+MlK%W=}py<Ry8mt<H%9y|9#2E3t{Z&8`XJ*E8S#h)eM-1U0;R_eC1J-H5Ps0|D8tGJ9k(0tU}WSJqMKwx<YM?zjdDQjdF$Ps7aC(_Hf*3-0hG5>Ua7k>;xYTLW}|U5bIw7cX*Mrty1`Mq6k+2quvVg%dpjnJB-M5WDKNzQDVPclkS{Oi!Yt{rjhS>xVG&FdSVJUX?W3~<Ze;5L9Ox>c;53(b4J*L^7^!kSdmra4=f4!`&ez=x0|-Cg{#2E0!i(V84~G-V0bsDmRv)v@4`N(4g+&_aUj<ZJ$(c=-F-kJCE=-Dja<aliLR%uhrdM@;OVxzGb(y;_`YMt^g4yjqhy>{$EI$njkMZBZAf8hoyg(u@s+2FWa-G(Rlk+l>zjAZ!en0wyq#GL4vck)Yvz!zevKHIq;w!~=3_1Zw7uv{$U!-_sKk@#HuZS9$P=a!PPaJ%Zs}P`3P>APBN#TJM9og7zlLQgEN~s&i9udC9ZwpSMXB7lNT38P#RJ-^j37YJ+Nc8nUp#~taIXJ5hJe;V1Rw<g005vNq3w5#9>+-kLoMbfpcGMx29f}F%PnP+DbntpZC%gZ0ls)dmYNqH0tf=*0i4_3T+Md+r$*n$s}i;8+JmxY7dQ`!5|G^bBzT~tlO!R*l=IV(va5Fb4_U%_d+X%rtfbPZP|oXZF{yUec1vVeZHRXBapcT_^ZlxA+q<K6EAj5%zP+H61PX^$vVYF3vU}$2aP7ey+m};@4iWlZjfb7ubu4?TYNB+VA?uaJ4imWZUEN?*GdA)a#S|K{t3hK(h}PNp5*XXJ*x^ws?KkQrh%JKS)@$I<nYBI%eUb|oUW{tN(7VqGjhG?dLo6-R{}*efigzw`dfhmh*v>tF0U5!K<D|oscDHTs*{wB!VL3Xq`?_uPDYsCNq3o)+#6ElTYXV<-&D3LeMXiOz5-`ec;K*A}qtA32xoLDm81DcA2OxQIN;sVmr^CI7>74@S$qW}fgUXa0c*0-bNzxwFYslt8J#wZ{06UO8+2KM@kg$p<K421^B>*mC@P<Q4=>I_SQo<<U0Olk)@ZoC+lAm<0R7JQa0C?!gaKg+>bfka9!9k({21SzrJ1_tY=;1nErG!yKiVB9p0U6MO<LbImLSp84#fUkQBZoslc5LW46Il{!0^7TWmb%()bva!K<8Ua74k;(B^hYoWlH^8}(!UUlC+w0DWrhhFdXi$N3Jx5=qb`9voRcHxt1$sth73O4K$XqL{MueoR#?HI%_m&e^S%r@91g{Z5EUjY!`m5~@dCmafF#_5gD(OskaWoM%<k|elgTB^Vmc`!6K7(a;hP0B6s{+7_1MVHtthsv-^Vf0b8m*aClm{OnwDr|*(~%=5bo(YzaU5)S~$44aC~oAVtiq3D|b;Bbz$WQd@?LDGY_Ja?Kz<w9AJ~_X7_p`r&hPsiYab@eVgYpGfODBWQhPvj}fC(1_s8{rl|XL-Z%0JCcw-L#;g%@WZ9dPGP^M_SDQJ_%)eXgE6P%`dO)YkrDUo>GTHm}pg8Mh%u~8I(q}e(q6u3?0(?ywQ!c`V?ur;%t!28_(yNGK4CB5c&9j0ePZUX!iThml04uVbx`cw4MfAeeZ@eH>C-<y{!!lqahN)C5#ukX!8qDPu3}aXOBFCX(QWu6l2rpljmM@x2B~hdxQ-rxRmP~BorfHe95>1Py6+<el?+V-S#XyW_W@fk_+=Vcxnv1$IW-`q8)~M*`n$Gn`MI#@^<~W*48NS=ycfW7+LD%PUK(<aTnwPR&GW7@-q<l-QJIilbsbA>3!K}pABQbE0dbYaIyEFGP(_EJ<@Pg0~<AjPmX22mxY(OBGC${*8Bauu@;>eOggLX$WPiH1dHA@C)v#Nor3j+0-AZR$zAUMFlrobn|5?-!Gcg}h<Jm@pJ0R*&+zMGLv0onBD$1doNL#<6gdv+bfyhHr(j)7TVAqK|d>h2#-XIInDcg?!?v1+$@?#k;61}5cGyNaFxQd;@e262yLwIDWN5zC@iFLh^btNgBhfEV`OOuzGJyLyVU^XD)BW0n%TF=iXrAimZD>I6m0t%V?$v2SwL=>oQ^If$w4m7L91I!p9ix8hWBdd_vTvFZ5kVXqj41F@T%e|x9$*su$5<?!bT5sdo;LBTdv<p2bQ{}mGNu-ZLke;4bs?E$j^gwfPUxL!TBq#(=HPApoD#nLd0zm6Z4E{Vi4+g!wYH+ddCuszjmSny7jDx8$i{aV97EO*U6nhkrD@p{>gy}e0iwZ3`$22_@WdRra)*?!}TER)7E$$+BWNS}NeNvsUj07G!PrV<4VyC@4^49vdE7<O;iRKtv50<GVw6j>G+LJ`@G5d=)e+=8psYPDLiYp&Q=+^gHNUFUqiEHWbMGID<9DBC+}?T6~k?EA=W`h#MF9*JDfo>r^%HdcjC?W(s{(7)(yU0gP+`HRMKl1J&8W@m-_J=^Kk{Ix7*HnrPUkVmggg^#2&4`!7-f#2IZS}iw?hDhnwPPr>o`ft50WnaM>Q)B8-;%@bhdg;}zjovV<>g+q6$x^iGP0vXqm9tqN+c{R3y|7$L%<{aC8$}jJRR=UQT+3v3tx6nd>v}~j@-tdn%KtEyQAz~!T)4u~W^B+0##a=%paQ&TOi6z!Fd(`5dZNpKv@x<`%SgJU(Rv)c3g45a{wtN8@>Ha?K3BV&N_qTgUA~?D?9^FybenC?rfRybEr?(tf=_QjCSQI8wh-Y)&f4uQYqh4?UU#y7tnWTuS2X2)y0z2A80otqVfFuBmn-@vEywrXuuM)WU3%FTQJ%q01DC5;2LW#VI0(=kAtxPF>&LiV(YphxjT}hePTV=hp5>V8JbKNtZmH2^o8qUk-qg>}h+&MGGEoHVLg~@Ab$=D-oo7Un6fK(gyEMW&m2zcoyIp`^=Y+Opg+Ei)-JM!0tEC_7^Px4dz!cBgk&xl>p`c<8;#fMX1GGM+KlhM5{oCWR){3#y%C^=|yE~_fQv2U=w)`E4(O-M|sq!nea=Ip+J<2|XgzdPS$eb;cZ1~>Zjlgy9W#*f^z0m4%$*3=Bzn%Z6R&|Wq=;<fCQR0fvINv1|7A=)h>Cs<W_uP-V%SqdWD$w?xzUVJ8R@t*p90&(;)NZ!ZE{1(#Pj;WDSo!5d>G!kCmBP4`lBtx9&x~=T@3GkV&YwViQDtoZKdYFilv-D91O#(102C4qM+7pFOeRueAjRW-)Bp$+6(0#2Mb0pB3TiN%K}G>c1PEYY00<BOoaqVHos!KZ?X?yI?#~ZkPH9aiy}(rd%UaUf#*)DM1V@F_D442>(8lty!UwALGmRurmQh?fY(*s^LPCn?Ohf5PmR2oUXuq@%HfaDi1zGiG1V3#^CtT{CKJNDr&x`%xN6K}EBJW~r!qloQIWeN$Eo|}Dof0(jH@52l@rSGH9m{4OY4XG*_(%Z&f@{1x3}H}&`rEH$f)ch7WqvZ~N!&*YI#+RlrOwY8)fIg&gSrnALM)<Ah$rg!VloNT51gZbki4c4Ns#fr(Ihz2+iYqTjXMKx-qo<2!mtp><h1{k`UG2u$sa8z+17B<Zf_XNxo2*+$b>lE4qjs<LR6?*c{?3C2<uVz=5h(xP-iffxw$c#E-+DW3x(_Kz%joWF2HamK0ok7d0}5F&F`H&5%Vh&lwvv1E=`V$sUl7ZP(+TrU94MNm6wKS-C>tZmv?~GSYzqsCj<930Xb<&N5cic&^O@N2^L<cDK*H`c0cMz5m-rAR<SMgBP4RIUQ6xeK_9<kY`nWF1*HSRD>5}3(asD6D%;2Vezsfh!{~AsQA+Vto4{U*4efH?94Pq`7p$;zl>9{@!cEG{_2@ql?+&{<lFT33o)Z^-q2#BqB-34j;As6CSF@}hBdBizAU1BbRyID;_%3tHe(|&uWS{HSR7SOdc-><27Qk3I{S11`B281Aj24t>R>f7QvthLxK_!OH;(QNmd|*5&$eDAOVrSnyKKMox6aks))X3=5Ri790I5qmWId;#he)>MQerx%B2wC4_mu8qX+QjA`q{z#)x%Br#ZnM}(rnPOsH<FTWK`zNi5~#)b!%p%2<hl^#C+&wf(+^_bVtCWH_)HxC&$d6L0SW5wk2HErN;PSGKTSN)wx^7Tpj;0FZlOa$SjdM(1^rA=0*7%(#tHmb&zjd8t~;XVc#A>7hH|ipQYgTcW`E!Aj?^~*0~%N73~_{u@}2tQPu*0TlVTA`0Q{CLgO|m1Ke)(UYm__$2WCfVUiek%-M6_92Bk;fWI(Dmkjbr3*@x0M-4TM2o7WR`bTWx4yuHZyjND6t;gEL%gM~3lP-@tMve0z*Xyl*`;e**Ff0)~M+l8T$S_YFd6KY1+4V~<yMleg}3zr?gv|?*D(0%Kyhe2GjDSTzVnoOf!SG}4Z=hPq_cOkE)b*sPia9<xK&bEy3AAnPFRybKF5+a-r3#m*QWMz*1D}sf-5EVcz)+q)Rs$X6Rc~MEUFuSd}AdNj(C5+ITg8D_JdMrxYU*HOZDMI;E)`IZ17I8U+H76KxTnnsyn0|ZC0nH2u7Uq-fEp)l$Ad=LfvJYyW4eB?d&SYerKM%L<I9U@3E}qg9%8$L)TPju+11mVlds=xS_#8~Zb27Bb#?hmY5N6eWt}z6iG%Y{zEIm<{8ivGfraY0n&td6}1R~6;$OT7pvE<d54f&V!y^WWaZueeEW6!m@3ZLLtx$QjgM4Bk(2o}{S5`T}h3_GsD-^E6i4uf5{>BC^!_9WEnT1~vpn0nube=I}!PqHz<oCgp`#v9a>w2f$9>+`ERo!^1iGw@Qd1CKArTa!}1%rGCRlOgUP$SXBqDU7(V(;s>F2w&}sgGOM5Kn|k<A2fq6!mHZ#hXcPIWCVzMwJ7bLIxh>_wKNc?r-KOXfoMXUCujU+n2}TrVxTz?`%y1Zu+z+COHhrfvvL5njX<;Ts%V6@EKF?zBFTm+X%yxk*ZPy&nvp1l>)on7%%&F`y24$@)DA}ZMN28SEgIl?tm5R2SoD>3+H*13&O3zLPqgsu0BkE}H;BrD-gKlIKy8R~v~-{Lj2py30#tT1bw#vyVrA_4y#yS4_dBN?zZp48i-_`8uP-VZT_l6dk%t7H-sfY53eQo)TVOfMClu5P*$Cat$$Ij0>AX>1-m2t5UXG#HGAU4Wf<7(~O2isBGk6QWKkhW=25=+I;(67xp)zg?Dtk?y&3zd}D{Oi*fbap(=AOwtYM{+Sd%f>Nx7%`ykpN@W8)h@d`h&vlC5GpzOpxHO!LEXl9B#AsUxZ({4-I#C3z$uYo^9uYA>$;&7J0W?z;wTJ%Yi-lDr?oHX7Q4ASc;MQ_MQHx$!4}qb1|5pwqt>V%2$X8j_Vy#xIuJoi;~_J8$G)=REwTIJG!AJ5ody}4zNbC$IGW;XGg2!|N6%&MN$G}70nytK1x?WtUNfLPzWQ0ev&hBR4^IWlEU+y4r%2}t^2^G4I=~8-Q;9}V>1car8y$3V4^^Bkd;rSn+QIB7*jLtN4^@q$bb<PJOy**ge5z>x+XGo$syZW!Hqk<;_y-wuu|V+7QF;1x8#R{AYJs#zt#f8j?2OTWg`zUJ9-T`i>jv332u@{CA#h+u6C8bX!|+LvVBgiNhV{yY_`LU#n4Vc--2L=9TicQesRQkw_<{q#RY;sc#%nC$k+*H#M~&KC_v%$7*P>8#p<Dpor}KQR@GK@S$-YLA>$q>B$fRNu7GetC@<)2|EikZdhwQ1Jeq{y4f?<!ar16nH(Yge;TlVl{y|oYARtiD)iu7lVB8C3y=K@X{2lS8E{OUcMOsf>YOlIkX44^;HQB>h!~~nz+EIKBR2yQmEA?&@pJ3wU^OWUMzLnccd(G;tq#jdjoz(`-{_~k}i+d7$J!4n=H7C71cH&qF5Ef@TVFD$rYT;xl8gP%GkMIzI5D=T@^1-MJTTb^{4}*U%Np&|VakP5BnXm@v{|b#pL(!*>)6;z1pY1jud~dwU;jzCv1E!wY$CLb!N@ZA|g}{76rx#h(ASl^{Vkq~`CG@AshT$(XZ+6+P7{%TjnGzgW^B)2<?<+LDcFB}n-VfB<B<gRyk>Hm~HDxn&s>b<Qt*1I!bTi)$-rjGyu@KZE$!ktMJmHi&`%dV2TBb}Phg?VtcpMo<Sk&kRO%4~PV0Ir=t`x9bJ7YPokDilEzCeHE)#?IdXkc#o2#RDGvg@^itK|{tEfPskC+E-bOv$_l3&zWm$+s|>cLh|}@d|QGdf(V&(uUzEHn{N_2HudsJE{V&J1Y8mA-wx~8@Op`63CnSkZSxTq0)5j$pf4k56Z%Pq*?h$7LN(uaAV@SAV-Fd+fNCj03T$nU44}bdsL|}lab@9nvL_2n$^<;)V{Q-r7TTMd7bgJez0Xg)@F<~2I%t5;W6M&R6>Hv^1B{LYph#I^+BIY6T@3;%SlIH5&LLRo%Q2jJG$UQOEDdGXBK+~mM-SW7BT0gcX8_?Q`W|FovR7@XtbwP09^<AN{dzQ&iewUuv?o0FuAcze`}uk`mUy=hR^n+9oX_fLdEM-{#~8;DZd#}S1tKn<%mb+q&U6Xp$OkLO_Z6P&jQ|9yB2P0M3s_x=QvhWOVPA~qY-;IU%x;a1qZDUy9giaKQj(1Q??W0nFD!z80mfBrste|4nViDMn_Dd`l<ODtKvtvbdjZZ5th58auiowy&(zTS0(kYCicmVDCZxhNbycKlaeI0O$c3YSIwQ4?%YXA-PD<s*uNvN4;-v?Drof^GzOxLSchEh9(Z#+%fTGj=&JicUL(=nmxeUJ>!?bnM#5()3<sH`2g`zl`1f6LdpN6};K4aB%Oc_u$(`if-STy(zvg_GX>~o+f>30ggdNye4PF&B`jZr*XV@(4-(1+w8R5DUJ&&j3Ks^Z*`oJ;dd?jx?JS9Xxp0B*K0*D$RZm&(X{Qz{<*Bjm{6r*WM>~<(Cgc3VAp)EoNY&qP>AH~cYVXeB9ytJ8dY&#%@n!<Gy0i97ps&<`QpC)->cb$G~S#d71(T>oEN#fAA%qAzccLzxiAv9Ck_3SFu%TA{c>iqXR`c9wka4HWmqFhp64AVTxGB4aVQ%hPTZ}o?qVzkcO+U)36^9Qp{YZ=0vFUA+%I-;KNWK|yXk^(2qBNam53mF`WsM3IH{(}JVLG#o&>ZE#n5hltam*YV=?(S5lJ~5n!PykZ&u(F+DF<Fr-y~znMNUlHtV$}t}83er<mJvIW7SMBa11Q(k*-9Uz#SDHExkA<2LviHCq5!WVKh&_bRd&a4;dISgh4^n4scVHMAyPRB9}qo&Jg9VxeA>|9n*|I%O`?95!lVzj`EXkdaU~T7-C+5i)gYKA?+<*e42ZnPsm%5{?woEOPle8XY$E<+&k!Y^xD|_M6{a-|7<exENTPE3h?3?uYK+^}-E*6h+|MAD?;hyKY+Jr;Mh(y_;stY7z@Sui7c|t#ua63E?L@|1niCCMjLhG2!_II0JHk=z`6~mr{~}Hxe9?9T@eljb6eM;H>egI!KygvUVOm-TD%PLi<T+`|f=gSa26}`j8uA4EBc5{2BGY)v!-%Qf6Ah%H^F$f7l49y#XWu4)*29m^(e)P3(`CLjj}!V*VM=bX+-#ZN%mviL?-65N<-oc#ZuPbtZ7};?D#7v<=V#vl$?AY5;9{L)DH&Gxfpi&`DC2)<3D=SH+F1#f)FYbDW-oppQiF!rTswQ<pZ9xJZWKSuttVuN>xE#5Gnj+~5`#Vz6mS~a2Amh0o+dzdKrSV|Ynvh19Yu@B!$1@cHe$bZ{SBmMG*}tOz?L-b+2K(SHG^dmDDO?}b$<u0YS3~&=dgQpdVO?ZzFZ~>xc<E7ZpXV6v_cM)PG7Fe6>|zY<$EZ^POsygwR62sun;&`pv1;qj)324;5Uv*4!2ITTZ_5x5vw;TF`s9I-!QXzR}<$A(UL8eQdSZjj2xNDi-Z9}AdG5@$95ETnGx^pM-5<_6WPM;>W;dX;c2IR$j0&2(lCCFk&GQi{>PGxkV@7SizQ0V<=(Q;ttREHNJ=4*T&TbJU2i<j@2F>*Pf|BxnEA$$)YL0n=F2Nxz$jSH)qj~xpWT?`g4-cC^OCy<zF5Bd%Y<M?XI_hFDzy3?(U8xo8&(FXi&#<JU^;6AmWuK%%bGyqpzgRGkG`_jIO%X^J0>P+=ZjTtk<7vDefrMgCY?lX%)<0FG^bf{1l3(^h`;Ju?ARcTdp<@qYsl$(%#{Fc(qo#Hpd3s|iV72<`4nNsaXp{UMmQ2XbcCH3O>22<OwKm~w&dP@wvN@B%M{gG=^W^0D1MCFX7stSVjMd@zAc;=rZY|o+A!J|9W&Ql95D<<kJvz`gXQWnqq=`|ro|RCF+^)^j$Tl5GgniR0>>m$v}I942?nnA%+y%qMsiFF(yOhe!)#F>6d$;11B7~A7gvJGqRF#o<L{W5>N*S09H;v6B*n$LQr%Evqr87utIea?OO6pEc^*|eCEi)0L7i_LT~>tUD}Hwr-NS59ruU5cVKGk@kvvBkYy4BJTX|MQ-3$D_nWFRyf`1-_EC+pw9nRefq`2b%d0Y?ImAPJ7ee7`XiiMLXq7d`R{F?&ks|SP{ei9L=bR=?K%xsp>Jw0ouZLFFHt;c)f@g92C?v&=`LMuf-Z~OlK5_f8A4~x&(r@~h_2f7ubo*fTq+l7R{6~y`tQ~bB3tLl=7Kaf$$2lA6@mF^q3cR;onT_J5koYXY>smnA17-h82hdLfXK_*Y>CI2`&AZ6j78mKeH;axsk;sjBjg2+K?bZi9yw85Y7HV~@$BXv0y9;8IVNQGe|#uf}WOBZsFR5N4sZ_|SDoVc~-a}Ij-4nQKl(iXi1CPr#$(QclxGMla`(6Sq)81X(Y(^m>q!c^?;68Ld!Xqb>}_fBONO(NMtM0yC@!DV%@7GSBNebTn`r(ExwAoOnqF2pIPTzGB`dDeWrt2)mzc`!rdy5AJfWY{lR8d+kDnKCWPuU;Q28qRd{8BnO2&-0jVWK0*}(r+XosDV@gFte`C!iQW-WXx0IX^2e7+pdWdC|U;ZMY*r`2Z(|X!$juuqtP?nPSjE1=8k^SkwoHUHeJ`(3O<ssgV!csf0pI(M96I+D34mg_=$VUiaU)TF}I&pGm+fP<A!>tuEE76$r8rOKc-kh?3b)LHR98VDO1(KExDy#JmDN-Od>v$S$anN5kJh?mKV8F^$ro;h#dL_*81YbSXqQEI~aNxAmaJeHHO#mgY_^KawrDAq%;ly>T78IKdm~Pc&FPht9*#{a~p?Ki&$M!HZYNSQj9`sCBoDvKP_a*4|DE4f~&el_Vv_D@sXh6o#XI3F{ypD6NSYx_C>2EM@yu-b)=tYNTMjy3zBS4yI!1g1W=A7sX%OU05)j9;nc<wVXmEJUG4DUWzK_>COk%o&I8z1$|U^#g`yG|vkK5N7}{QZ&eW@WK2l;Of8{%cId$iuy2&Lp8O?~zw&LQmZEDL@+J|P@LnL=K2+5CR1*c+g9uZprsAZYQ>zckRLx(t4*#H6BNfi2U!0lfd0Xju2c&Jf3^>tJH&|QYXY6$}U(4I_8@@J|?jC(Hgg7<VT`xg)&Rbd2s92v;4F)E?Xdr@9XuM&=z86e+A+yN4hzr5QTSa<<YlWzPj^j96VH3%$0EC*u^+f5yp+Gz$$<{1E3BX@|IMrGFjXk}H^oeFq_nf14W-RP7V%<ODcO_F?@8Sc|Fdtf0g{JWI|v$y4}1F`!>T{Zc{dRNYA`jXI^Sz#|bR&&o!*0C_$FC~YTy6L4=&hEZZEPDJ`=*48ZkKrh+z|IBN>^H}W%4J~%o-ZtI+a3^_(<Z-7j9_jw#v600TfQq&%$tXnR_4a-(T=-P9IGOQNbb0S1FQdBQikr>j{(Z-Ti-y^`I9)du$T&voQx`mSf)en;X0l4xr(%}&3JQcK|m}mO{Q*9%*Uo4_!P0n$oSG&L+swGu01h4BvxQo{Jrku-e<UhYr6ukG%4<fvtT*l9Xhy1OYrJiTb|qiM#q%2!w?6?)+H<(qlBnB#|X(>H0F{~<!dE_NG>E!d5Nyhj<9F<^x&|cmV;Cvi3+ciJWRo$my7#u<(S}CnZxiAiGTR4|IA)333Llu1lXn6@#JRch#*X0-S04UrKZ3$4!p9qrLQ5x^e6&WF&qytJ1DIlS#wmX6ZH#~R_xUg!?W@l&0DMpqsc}L=xvNhIgYmP`vrOLFU(Vq8kovq<2o33@Z^H4O;(th=ZF>EC37SobJ9G$!hFu8hGhuPff}_zgYjW}a;$Aq>3r~DR577BGD(71LXMrTzzwLyThMISEOWaThBc}Q+TSn=B}WC+FO0^RjD9*j$LLm4m)der%hn$Cvv80$3Yc9{4a~nQ^o&O2VRYR416`Fb2~?KA+4O=!DtCdqNuNRQ#B8-#rxfa%HGKK)U=J8@MbQNdle^BwF`-5<GcF*M^I>X_v?H%b!S@(6+`3K@w8w}j%%4khg`q}#C5}b404p(G^p**5UHmSWAx-&%{#)d#QRFoM>7aq~m>@jIFVlGFsh1Fq*T+r-ErY*7DJd}|8p4eHq9m_CReRLezIb7u@<<OC`{jo2t(<_fCQouwX=PX;sii_TKOr4Fi5D5TS>nh~v;Bs5m|xwB*y1e88J^_0iiff0j?T6JqVZaxp9@7pgS2f9#0M++_TVFxR3#Q~QjkMv%39O*BW*xbxLH8p)w#u00DX+h=AI}((SAb<J(aXirRgnm(H9Ae9*gfN_{XRPv8=jE)HaKodI`cu6k<S-1vik|K#u!-92$f)J|RbO1PyX9>Cryw_if91plGc&utZR#{Igf1{zm|$R3s_`918XJVo^CULo{KZO1!Wk6ZD&ds985`V3qP54F-4EO5X6R_)4+jfz;~3C><iHcu&o1Vf%gpUNYC7mYFnbxt44+uuB7}Hl**z@clp5_>y<ygLNjR3w58rX^{~L*t*z&*SiN}s*$pH+eu{dQ%OSPO)OKu(nth>03eM$NWZ{tU3l=X<(F!xvzt>AC7Au>4;f~?I}D4q+cc70hDDV1n3_jb+-)4NlA<oOiWmoOyW)kT0po=e1~?7~cX|poCI>ND`SLSXi8MCe)J*HnSs5o2^Hw>WNr7XA2E;D_?cWR^_`x9+O2Ol#VRv>ixVyk#SdHQPG{g_)0PLnFTWSIH!Er6*?u{>O6<D~4tEipo5=A{e8TmnDnDJ*q1nMpd7xJlI$QW8(LKJvWX-;fdDn)#-Dcr0+V2g$oe*I0tS^C@nwPhuhBU8UwH^HMTq^o36Z=+Rj!SK<BAMcITyS89VJwc6-?3_`#*reyK$3<^5)pO<W%H@}4i!}^oK&-5&4y5BA-uh7&WP%9Y_FD7pzjong;OO+P?W&SJn#54`{tcoR_g2=Z4M_uK+Ct5#hmway_mpYvt>LF4V$Iz=>V}(R8kKD~Y0od7d!_NMV^cuKdXu7;2DGqR;cQ3TkU8gYTU;dnf3eXzA5bOPy-CF<(K?HU2q1(w#-g68^TLyS^b#(#Tw%603{O$s_9zeL=Y!Q;zyIG8Lkv+AlBwqT?x__s?Wl~V)Rh9=c6C~qKZu={r=o`3?IGfyGMPBubQTGlp1)8?QQ%YSFgCH19hGt_YfV!kcVF`eZx_BYJow1k@rsF3g+<^oQZrJx9-V;$HX_1NkBh<tWmJ3N5U-Pn0H>JSI_WIb=+3JnNidSHX+JZnyTK=M+|-po*mpEqB0bdP#vU%njo~!>FL~}M8u-<!AiCg{N@PeYEnPd0x4Y_M$6Ijuh0oS8j_Qy!;{k)DcaUn4{=_C!g<Mn8ASb=e{lkJs$#q1i2sCfF_PgEpZr}TQPoA!^Ei7A&RFv(v6`YY-wn58?4B0|c-}0bxWUK%#C4QhzdRA;Cw$XoP(SsKBEP#L;7M`@h%Yn>y!P_W;S^DIIwmQ+{1^!+Z2thD2-4jk3y@&K&S2><Z$ngdAC?MD8X+H`rVWnU8=f^4WT35E?*8WUgP@_po5y~uQXGESAhGCug$FOQ3(Udrq8`Cv<0@_}oXk`Xhs?$FcA70Q~MxQvda+iRtf|Qe*3i2UZhgVwXgHzs892HX{LDGGHpP$9(1ExU^El|ERJNbb;BXe%XQZtcL%CMWQ7%F3$!bEHYgx@Da<{}iq!dzH^8&m)*EM0xnou2@9KgH*dN#S7uBP1eS=i+;gVF_jIJMbUJ!FUqL9!lY;0Rmfl473r1T-buq)jvYeW3|1MrUKSSFn}Eqg@G8pHaZVSI_~3&_Z%RtjALJ^3YmW&!yay-HwI}6;SpLHKK;w2Y=S1z+<=H5UQUsh7@XhPGoTKXC080Xe_%##j?v!GkqoXh$ZL;~(nuxCcsx8ME0$q*!;nLCxN|%q<XVih#w$DuUpYt291>H50?_aCj__Rv@O({0Z!RmM4l0FWm7pFX7<Edz__ATDO%XZk+s^d(aw^<2!e`UUe!qB72oRQ{s0K&0m{C{OD}K|(-w?7EsI~Yqg7R7lpL+ynEc&H(pANUqZaUri|I)86v?MS|xJ>ZZ-j*bY@?Z?uBFdYp6j$~luu+sk2fPO0y&6)QY!eHNGICFpRN!+Q{dv9eZ_oC+VL0Fu$lor_?q1PL(Q{%^T-?cRDIah1v4v;I@P|`?vw3v@*5VR>01rV>cdnGLqwJgbL)_c9cab-ot%S{=Y-#u6i)HJl)v~Uk%7ZgS^83Xbs#|Z2L+{>7;14U#I#1wun1t8n*?5Sim-N@7xAKT6K7A9hiA0Ux9ce+U(WfqQ)>X3T4vi>Ki1^MMUlUtXp06IDOddBd;^WE#$w7=MUz)&lJSz;!EJ?6E>NW1&>RTxiS58#56nrSCHpI&Phj6JF6-V9*m^9Uu-)eU`EzKMNp_Z>mWuqo#rbvdr^u73W2Gh!9yb=xs(ku!t1GWQI6w{*#EGc#vLn^8TBI?r+!(fjaqP$hfr3=$rwicx5U_}z@Ry}c&y6ec4cE5fGl}+En?_;2elD@WIN3>};VTvX#`n+U`*y}tMk_oUsFz1<L?jW>~HbsoeBFV;31q_r%&a)<2YicLkLOMbl)(p=gcyUGyjBq@kgNap@qB-q^bmS=tA65`5ffo*yI#wXOcle|EHSu0d?q~}z*f-mfxm6%6;l;#YHv8jh_`DTl0c0Js>|RE2Bg?37A~DjzD2*7e{=0(SK#27jIFdWjJtlI5HZ_gfgLod)9o^6^k50$oUiKAu*-CRZtd^Y&lk!Mw6Z@#h7@H$rX-NSl?tJO!6p)TT2#!Y7F~G@6$ZL7F%ZRq4FQzi-3>yaEiY~p^^Hf8QiZM{o#W}|}7^p)K6h&(wiwi^zV`x0ZQwG&vnHtxQ=bN?U4Gb0ri=1&-=2-0^CVQEIN}JX-U1*KL#)0od52$kG_>zZcEdxR1vRKBXJ~`n}ez5Rg{jY<x4VR50X;jYuWWoS3NCPc`0wu~m5+|f!$gEbItiKa;Sagl2^bW4>{Xyfx86;1A;*p7BvIMI@tJX%;-f3dq>zbL6sJYAU)1ggFM=F<leOh)iqTJ|a<Gp$GLe{rVJqcrK9FR1GM1644RZTv;XT#-c(>clgSK4)?$~`O0OXp}$Qf9g$vm7WT+HP_@fvBkl-Q6%375Sp!(jK{>`v^#oDbB)Yk{>#7ZMpDuJHCp5ILXf6bryuWUX|gYFpv4iJJ9C);01xJ_D#^T{%uz!7Zs8>AX7A}l$?KCt%2t%=ot-F3ZY$0epHhP?0SF9HmDbfwMDeZpn;Yw$O1hLY+Fuip0rArF<Vlk@6ugM#-)=$Vv2<tC$`!-oN&v-w&}Ze-7f6ru}zoEdoFDL+9jV>J2<0D0<)BYA;w=udva+)eR;)Yv|zeWHE7Zx8wa-S8J8O*on|(ci{_tiP13RF&AX3iiFdM}QXFFWW053ct^5K}s@<mG^#&wNs$I{T*F(kbnWy@T0x2nK34C-kv6j|;Q|YNU<!WVpHu(%aP!4t3H_Yv$WTeyHk^BMf9v9!%$I|Qog*&mprJ{D_sO}ugTomcjon2T2a(C%gk*k0FdCt*=4D02DOQd;wb1_>=w?#fKZ(y!q?&569jgvPCKY^fN*hR6^p&HW?nTAkq?ZvAjVJ&4T_$Y(Y$UdG$S5Q|*`Wh$8jt4?#-%^@GbDzh1ilSi*@Qj@HYish?$9Jv~Qz9hEX)a$mT|&|I0B7k9Yinq8P1a@^7?*J?4ETjV#JrVR(c&avhAgi?a=*vtP060A`FV|v?-$P(DUUyvln#C;i-Iu|Gt32;GiQeJs;+^Db0se`BPC$?-_b8G$yuD;gu=}(=X6j32WG4K^el_3D0m5E_(LUcK_?-dO6?(&UUXYY=+Jv0qL3_LakxC`cMKh%PB+MiHO>psKXpOomR>Pw$?y)62nY$KJB9x*qQZfE@7cg-e;MTJz24Oen!BpKuC*3W0$BLLH4I~0A;bDI({K0a+I@#3g>6U_W~7+lk$aJ+^h@ilBoFh2y6{*-WP2DEvhOsR(kvu<%p&PnObJn!*=>Ay34GDYnxIxF%Z;t2W9F8Nt4gB0Opc|vJ`Pt%#XQNI$tumZQsN*Ugs2kEmVN>iScuvq1;2?nZ1E6;BUt(;+cJQKa38#@AfsGuGaXPlvsM}tAHPN`4F7CB$!Fl0GioE!%WEQdJ^NXMiug}XjfE0Qkvd3S!^3N@95F<S&1Ej>(){PY6SR3cx!mm|Ek;)AK|dbS7ZVvim68_F7YvFTmMhZplN|%6ll`K=Aor$bdP8=>%y;UJzu$GPoH#aW&2{wzhX<qV5wHpIOS9JI@`H*TqIsIj%&o+Qa9NMk4Np`(<JRYLHe8kPX9spFYnOzkrthag4*I<&lalnI$Hzu6^t50HK#?5gNdo~fcvDt@Dt)y*C562U$bHBPm;b>Y=jWkKs0w8hJtDSC7BL5CScd`Tpz!EOR@OyFl0;kIw4P`lEe+A~_#Ah(7Bqa?TVG!NOlODO;l~=Gs_Z4tEyfIuJ_JBHorTLVTC}((+!LOCPI6=m0k?sz1*FFs0&_aZ7Dy8O*fWH>Tk7NJ*S{+LRxpMwn|4)MWqF8H=5PpixYE_Vr#l%TYcNhRa>LKKmf#M9aX<j<pS4V(pv>}2H@nl5!z5Z4ML72%2ebQ?B`w?QX$0<K)(p{+4>8HCgZ=;<HFqzU){$1lA@F|JRR%I!F0r4=d|2_bx5TS;x6+GtA@t5EIwN`UpQyosWEk|aes-w}iu*PVub+}_EBJY1&~hZiVpb&kSrVQjTQR9D7-%jBj}>=NeJH9_a#bis&Owqk`dLBsvV$X=o{=SY!B%{Ypl>L7Ej^^y&(K+jI5hoFY(kZbB7>i7EL!`N167vH#vAJF)<75!9|>~Z*ch4`y><GPh2O02_Ex3GKM)wI{6hB$eTpZ4?L#O&KnYWFO?N95T4v)0w8z%g`182D5qVhN486X}uQQ~7!YZZzDfzENVj7k9vf+-agcE$dD?L5N7=chZl>)3?x;14VjjI$7!KKG0Oh(7Y7t;uj0Ax+QPJS=2VvO|{rBoKazh8Eb?XAx>4Bo@CE$S^6mnkel2=f6celM=Xmyf{gUbwIIDPZDHSzHcUNHOw4XqO4oK*r**2OI(3h>2h{L*8&tlC+H0(dkGvk8OM?JD2wVA|r&1SZNJ>mr2jhD*O3|upag=O7V@WG}OC=&*BHTw#{XQ1B+~<R{p?diFTXwlVgT0)&ID}B$FpW`t^w5C{zGi*4)DC$^~Qrn-YbDjWFT$b6LHqP2FW_4L#1LSOaxNG2h+KOq>z;!ojKXSQOj{bdw4hkAt!)$$e81&8+OJ5bY5vF{uiYZTL|}cM=`1HRqkgR%ZFc0uv_s1`nrVPE&RYh#Zhd3`xPVJ2tpj&WRRma}o6MEw}YR>5CR%Ei%2q%9_8?boise<%uGz*CYHK$yn?A3?!MI0iJBw{^$IN>2Gx8bdU_nR4GRW=PY5@Wl<868RLf;l8MRBE@7;~;SGK`AQ_wk{CO~i4xwi<DnkR5K9rBq4lWG_dKyj{F>RNd16LlSy^5=Cp2+p(VkTW$!#Ipe$%1Z>tvc(B<sWEt;Rk~J>65m{#Kbk<tTB32kHdb22n?aiNQ^`dfy-x?e+-fY`%k3|DRe!@I@ni3o{nNj%Uc<NaWkd=j|vmfuXa@lQLYI(*&e!gv!uDsnzM1;<kmSqqC^$MCKc`~Ch1bPSj}v2o&QY;>H*5uMz0uU%h}a|D8CgK4VxOL7{-E$znDX=CV@dz_lP~Qko2RxSiUtro*+ut;!yTVOyac6Aja&;id0^~iN2-{3nIv2nuKojH8LIJk(VCY<LT40C&1I#95_tKJDCerZHCr=^Y<4Xp^327(hC1G7k1G5CLR&?RO2v~=gQrsie^eCYu!l}$%h&6BI<D05+kyPOLbt1Ys8yGp1Dg*WrNM9Xbi>rO_t|F+I6>vpGEA@1R`>Sc<&d0rk=CJzH`R%1*n|^6cU$CstD%*EgSQ$m<N!?*VKx<<_9e)YvS8-v0%jb0oA$VV8rT<_@QDD$(MyJ#0at#B@#4S-#wT0at#Ahff)ie<ieVEP;?Oo%Ic@0c!1qjYWGAt1r30lc7-bztUF?_w3`iAc9Jg8I@S}aK3Y|DrQ}0~T>TIA^bKoM3iK6AU#YU1m0Rg$3P<={OcUn#;@~Gp?piS<XS9-(Guh!dgQ6`Yc{9$b8Gkgr2@-cOsQq=prGjvEK&IPTIwX3|H(HGpUTY^m<b+HKdwp2N3F_p10`txca;(a*i~#Jb=;!a{|NK@I$!47Z>Sy_&+(0?T3G0O0v~LgLrGX49jVpjNu8r6%u7PxB2@}`jhK0DU45=Wv0;s^X;R3FKA0p^A%QD_(E5-c+eIfMNi61B(=|b9XwUazy!l2Oh;M@l;YXjAP*$KcR_D_)2*)Ekta1y8Kw6A(`ZG)4;MiBrp?g6Z%u?L0G5@}xcTM91~{;bDm(GqPbOUQqZK)_|hRYjf0d+`qT-k|7@rz|my`z*>23WN0G#tI-fod83mWw+vQkq7F>MLmv8@lX?hp^7$#HHjzc6I5aSB8*mmHKFg~+U|bCQr!IfguH*jp@Y7wl5LX%G4<1Im_<)RxL;*>$%TmN<=&`)&6gXCk{1pDJU+h(ByNTK`wVSBz*Ppn?GpCRCB2Y-PQC>bWM5hNK-RJWngYXm{L|C^^o1{h!*Lodh(<eKR%E<&!v=9Kw+e&ePjQe3+f_RR@wK;0TNQ_`^WVZoaC}1K2#`pOE8pYD9XXu5R>;7AGHxbrE?pB4hAq^0pWOMo5WI`h9t&tqZh`0?aj%wIMB!}63zo8H8p@ra6>7>{Q%;lj+cR1@=j|`@#MtctK2D)5V@20q7Zh(5UAc&%cWh!3agNq`dS6b5-4k$@^n)uRdXK?5HtoW!><mB@xF0U8-gS`>Jh2<L;2Nq;4jL696uLE{0frh<x^l|naGF>lpA8>eZ4gde0;;?|3Fc2xngZVq3;3NHcl?<|c@F2OL}bNiK??~BBjJME)nmI~K5C9<N%Z;sV0fa!+u#Rc^h=2Fk1bOX`_PBgz3~G&I6`Bc&xf$39M1&UX}=f1xnEGS4WD!s;JuLPM585_V+`k@UyI_z;G@@wv#9f{xdY7nkWW`xATD-%g!tX4dmUI*K7XLlv|1%p8#*s>O7;Bac^JiRKiJ%XmULbu2$KEb|0ugA5Kj7$WUdNMP<Pb4D(y;rh8RE=RgGY5(#OTSfsIn-&+8de-KUN1Q=-qZNUt#FXYuy*y=<Ic88?xNq#nO3qq1Ck=aot4J-b5;N4G9VK_GV)M)LZ4`7@%R1t07{foWF`9L6$n6jb(h3?ZfGqmH^8Ii+@Bg6#Y562LL|Z_8>Prh?U@xkazK+_1Ne6}z>*7A6N*%*`>E!ZIX5Yu7xMkoLQNyT4ZQ!*$SNQ=?prE&_zSwsoezL)A6o6SPOhPCz2jncKJEI<NR8a^NKi<^%fHPwg<^6H_&RDyOaP!sqRC<9Y*kTB5`;)=CTE9ifA0UmcyozW->$uC|FhS-%6VTkLX6zDa#@n1GTl_D&ccf>&8fP!H6R9Qc~GB;kcW5Z$`H8B@5iOqYZ9ee}5~wr`yHNe%{5qMoQ|<0>8=sejU%;Ixiu2KrL2jT#67^MZM{3{h=SV;N`m2%+%!!cSmzkD$3W#(YN`WOPa{h;re6YoR&~E<f~bWMD|>kTps?2B`Uh=VfMOZ3nE$>XStymcDw{NYi6?0IrGLzS^%F89`{i*5`pO<}Z=v@+AO6ukw9Fp5RaP5t(09<p2YA?jrAx1VBkmj;6(3EDSm=rRXHc#acvm1DLR(W%kbyO^D`~&>wtsESD9uyd~+=zZ6M)WCvsqB@k&hR{qm4kNny|yn}_p#SQqN%xoQ8Mif0uc}MtZvCMCpxfZmyw?ofQ1N;;K7xuQ2#582UI4s*HC5KyTeQh5l2e+CmhQCd<)V+#zJDf$B*xK%&=AXxRokk3bQ$Cu%ToU<ao1+cCF`lAY*j6~=cGrt}@q1SdhVO=A&<i>iS>>1OcHQz`BP_paOQ$0TC3k0F5-!+5UL6Blpom+>5xPLYB-8Zn=b9iU01W@_6qY9Q80mo;dtnWt(Vi+zB=3GQrE=E(bomoZ4b0+7fjGgmo1$)-MQs~^gj)+i>royK8pSuIYlS8t;E)#amqYfGaDA)SwFTD!jusTnOFUBY*AK#@%Cw{ihVoU7pvA<c7>ln0ldxi>27S(*7LsEvEi4*#eo~It6V3?+1nMF>UI|!%Ko;I^Bj*s_r4#Ox!0e1*v!HX@6@d7ZDmf1-nIGx~bu$ch$Ij60UWkB;^Sz;Ynh@!E`(GWi+6^ZGS3AUnBjKc}of+RB+2)vYHne7cN&j$?<$FK*a7aS*tC9d|fcTRFwo!x6f7o~-$_)()Bfx0bhS@ALB0~g&TI;9NeFdr4_|=JyN~}Jb_jkGjewqDFgaH-{9(3q-`r1x%=rY2zX-8|DevX|ddz&8h7FFzPfZEy?TbEg6Aqtm9V{%h9Iya!=cpiI%-i*d&aVA0mB2hbX3!fgS4~dw#km@f%5;z*nAGXDuOxbu26kIA3D(a&Ip_MQ*dxlDo^x}EM;8$Wlz8_;H0GWxaFo7OE-ExP$yEs7@-4Ju5y#D%uxj*jQNd0^0M)izt%*2u*NSL+2@VbSHrDGZ@ZZFNC8yi185JZMiy^qr{TkXA&u_K<n7eShUTf<NwDA-UwM?BF_Ced+eCr=-KbQT!Ni077Ci=RpQ>fq?{??;MRt#&2`#zN`Ru*^q`%O_tQNIXjZW^JNcJl2sGc91AH*F{xe2dND{$Ajp=%JVm_xT;G7i4e&?r6|$l7+RY|tfI$j2cvr9+&Fo}_L4gU4^E%+KEkrAE1)bZNJ>|UTJ#8dkEm!jU<l8$bP?*3s+44M&iLW!l!$u40P72qG>MQ*-!{G;qzzELZ2w+T7`-e{iujyKy`-+T#HP>K|3oK5%B)Oo@1nB2=#b;16e@;ZTY->cLzjRg^bB2&A%rh%38W`@O#@BZhcW7DZE~QrsFT>-$orR>MlYEZ*i}ymC0>7ldIHy|IFhoQCTKtjY%+RD&k7@;)s-)cpb%S{$lpeZ!nXwcP20nV#ER)<krUa4j>z2I@!|1<a{9$EgyKlDdi1mJx*pGdCJSKrw&R`Gh+TrEWoc<wVB^sn@rckV$N*&D*eWxrxQM_YlIC<&95rwU#IE3`G>OL3eim2T74avAWKM}e{&fB;XRj<(uQK$LK)6#m79Z2=U5OGT^(r|<<DL0t#Ju|Q7m|uzrF4LzSV<2Y-Ke@}2#%zkQ8qjQVf6N6f=&yza_0O;>mEpGN+PU4cvzzc3#+u%5CJMc6$95sGo-Qlvc?~Z#c*uIR0~p-DciaP`ePFkhq!_(eN4GnEfQX{fA`(#78C4Q*@}x;<@0M+B*2tOFJ1Tq;0RXI&g5bPs|9&rWn)5yaD?U)M9kwidOE$oV^nm!iQI$}d;_M^Ob*pREP!yeUpeg2!hq+w^79mV*%O<kuTr*L)D{_Tc8z9%rIXs6+xIse=wj~A9Kn|zaTikLZ~{gTkV*5wt>$@76S*zYy&6qeVPuSkUk~PFYHY_$7v;mXcJ|U~G&U~u>N>gHf-1NLa1QBZm3l^C(&MF3U6(&8R3Bh8Xg&ByC`p76N?Z*%iHK*nD>#l}$b`$)m}Zx0;9B#*ebiBRa3MwyEqInNw*lXsvgywkuN)PPWIT-6u3z={+u&i&ucUWj#2qx?cvmFAwL4BFQ@$%*qrz!eUgYLb#G$X3jylOEB=m!z({7%QG4Te1gi6`G7#s-OkptFb6TUW%P}I+s2kl(QKO`R#X<|{`?OKk8YG^Fou%GsL!->cyeuV!!ab1`08s{q4d^1EW_Fu&DMyC#htPOee5hTb7kL=%$>au7(!e~r~Aiy*C2!*aMjza5daDYkr74(vqS@CdeQlCV$z+0YHDgNKQ?Q0}TS(K&=qd3QiqJD+}H0dsLAI+lNnO69ajR*|o@8e0`ZV?SU@~+??l;s%^93kS!E<Gv5+_&LxLqeQ?A+i5!QjbXcR%uBPY9a|;<)@)MU6xRECQ)cVvp9W2iIJevOQKHhOk7wzkN<CwiD!oDxD2;qz{cEK!dd~A`gzc@B4IaB-o$b5H*r#^q-uYcLL+cPWJQz>4|=W0_-$GV(mWx?zfjt6buu>)A94^NiyVt6bq`mz+bcs?4kZKZl&T(_YGBV<dglVchrxll!P$d7{F+lm2@s+XVBqcc=htJ507HvTUSI4{bk`tt8bW&k5VwDqVQhBZ(kD=MdWU4^rWj!JEW~XfQ8Gd-ROuvdVSu%b%s-{<%HEt<uJCWQc#CkO#bk#7Cdu+7W;fNJs9Po9XoPx$dDV0sGi4VRm%Rq7)wrnKelN_o{@7&cD7l9Ic5}hMTX0crW9tQ9UsQeSqPfoTFy|f!&{&TLh-o&_zLoIy0WbUY>oIX=tglQGSN9e!(CFKVXg0&S%rGcH-K}Nq7ssH83&3rLCA_dq)i(pA%si*k4{wf3;5&K0I2ab_!Po9v(D5@M85g2htaCPk3A>*mLQQS1UuYJBhUio{YgI`=8hw0Lgxv<bQ*mj@-+ph)C3~#H<3+}iz^RVjSlQ3dgPLR!zfNei93*Wi*(0^DKj*+IGH-fjw|&^x-+mnGj{zDr4EJMhHP5~aY;>^s_cU6w5`NiuaEQg{qv5z=v<}S5+$~Tz08Im=*~5ZFDLZGxfgm<FSuX~PVt(Q7n%Q!`g`+##x<@Nb!eyP#9GjLX_Sau?Rj;Bh#Z<{YudV0EPZc*yfuxJ*zz@@Un}_F8Evb#~E(ny6Wr$1)%9<{2q*O+O=a9nAz|?auySyPG(xu%qCq)DO(gRJO4m$m3@GKE{fJG$?nJ20kg-!_NcEuK&75eR3Z6hM#-f7YmE-qq_EQVqqDKXZzR1U8j2&$gC^WEcTXgu<2Iw~4SS|Y!fRtR?E870=ygcOx9nCOhMC1PPd44dUST)zmGUjDmxuE<43J6OA9KukPwDRd*5=w~>EpTy?2$p(nir)rAbk}2jJ9xK@Lz0@h>9_SSw&Prk+6hsJWc~*`~qS6;9gN3zB2O!HPY!`_$&%CB()eKodL)vnKajL~A;lwYkaH-<lvXzEHq0wV!m>}RPd}IkZ*&D~vaT*j$GNQchVrNM^0R)|N?p!?<077yrM(NP+@+zOx(?rxNBu*n&UT7@e6GHy?AfcBS&?U|2fsEjWx#9=+A31B9xqDO8F-B&&AmxAN(?yYq8Cm+tN;)XneUT*hJL5E#U!c;VQV35y^H~dn(rlMam^oXtlp4PpQBYp-AhpP3>?K=P%{KOfmNWakDWVfd?uX=gEB^zOL%zR_q5yhb;q-=crcmU8lrzc{_Wdt*>xh}L-nkW{oM#K!8rU;*+h19rw+lc>SFU2E)v+cq9=fyx%x7hw-tNP~O4zO3uE|Ze@Z}*`oM~(hF{&WAaVMNxJnOE(#A&lk!k>ZP;~^K_4^+ghfSus@!h54=$Nsr9q&g`sadbnPriZ!H)P?86aaUPJ)O}1t2m#PZ-kRt55sWLZig=kMgY&5Z)4|36Ui<Pr86p&7?D9YiP-?lWl2Gof7^ttbwySfXT27h1VC$)%ao?gXq`+H|jf+B2%+*btdu`)g!T%l$X|$aezyMJQAoPz)z@4<9NUoO{AaxB$xz5BfoA4#g8F9Em370(F@EHr-CE7rxRPhk=8&jG7_F6=^Zm5wY(~s>oAv`j#HL>?+3C68caH0~kKbZ_~80{-&t2OreE(MVF6kMYO$Rfdl@RSW1B2uOb;^&+4&2~viTViYn@Sz~&uLncL^4P-X;qFMFfHStjo@ic3C`6g3hLo^ZSos=dJ-n)Tvtj$S3e5QijRpcZ{8}%fuA*y@Y&dnkhOEfksECm6#Ro@_u?-xX1z@0Teu_9b6$kQTIfH1;i{iu~UT010{lE5Y$1O3l$adM1P>|1mORY=$>Jko*ZY-0E83cOH4dg+<nGzjJUnh}XSB<}9vhrww+503hr$h~NRf@YpV$1D)ONu5!=Wh`PtK;&%OuKGo-C2AsXty*tE}b7KMgsdjB=l9Fj(sO^n(KhTwz0Wl3SEddo(iwaT930_a7BMEurqjp?E(>LHLme7Q4HWY<iNCT3|j6;j12D&e^roM+_Nl;_Dt@6x*{U^n{2QEZ37k=`iN8QOC`AxY^MzuaaLk@8vt;mI9}2aXp&!#6hROnb47$xr;SZ2hrg4`ahSfZ{j41?^xv}t*6YuH&A`nlp#^pOU4nEMx;V6DA{_WN5U-rVMz{ZN!%2j8-6Jn0jSeuh*U)hi(2P4*H+K4MtoF@v`>`+e4WE-60?7(i*hID3aP$P(^7PQph6kvAF=lM?-dyIcx!k0QY%GnjdDCQZng;%IpvR>WmX@*vt&%b5cyer*O=-3hxqWDWyYc&?-r!$X`|OqG%Fay#453Ukzy{9Tg)OHIDcgdKOS?__A&r_FRnYJ_?Rv&#ORXJ&05P;_^u}P>emd<AZ`lJ89T3R{wEY^t$P@5E4-yxmON&gI4fKSjczKG2c{DUH%+znj3NGs;7-%4iw(vW+QBEbZ1%DE)$tQ62?xxtsM7>p&>{Qc&pFD|4hZ#M?X{D%7kTW|j2P-%v{WW(SM*NfnCbm#K>72lqHoN;WA<)}p1l0BiHQ_%A4#Z@kc@j;op3<A>E#oJ%s4)@vf<<4&Ak>i|)IAn6jWRI0<7w;>l*YSv>b$|H+0vZwEGQlUSe$4R&<l{S)dz@}8H7`>Okqq^4P+`t%O$#;=vtUjF8=wWXb!bA3V&9-i<B-VzN~pC0D7ZUxNXssJ{6^mT<FP9x!zCyL89uwwu~-#R{CK+5HHX!ux%}8c|9o{ORNHVkr+p~()Zn;Om=<0IT?L}=q(?pKaF1-EvJX$eQfAN>KmsKFQo91*qoTkHiTuk>$;151bUZPsAZ1eUnP6$cHI$>>C9Ok2hn&OQWnhPp?eBKei+bIJUuu770(mdv@tSJkrmK$biUmq_*cW9QZdC4fZs1T0<Icnf-tW3$6>%x+{tKJZt=m+VK}6cUS0K;(3Ti>y#S+-)D1?AmP(bUTFRihvy6pnbAi19`<Ws?!W&e<Om{jTk)s~W!VT=#OF$abv1gWzw$j?mTb<6^_<kZl@vGz>SqyZc*C;140T45`vNVZTQL10OR;$}khf=^Al#LH`^?1uEftX$EI@sE;5L^*Jg?vc`Om>kP5rZ$~@fz4;8qgrR7sAYu)N0e%WszAAKG#RT&Z{)RSN!oRW8jcU=9m&-m6o@KO&*^NI*B?*7qu{jxLiYlvlCa~#d^EGK7rg1R(25E6Nj+SD0nw67;C;Dj7XU(9L_iXu{DA%Lj2&+qYvL3r~MHIJm^mNYUgjG&4OJK3V5bQ@P?KVA<L{Q!ve+8p(+vzmRW=oYvrdEN{P^*hK)#z)~D<Iw?L0<LXlp_mx+?dcK(3vdpG_`W+=o~HIm%-T>&$d58^-#u1nOI{fCC0d_!SmD+Qw9bNxv#rl4{gTJ;WMX1JfhvZehviWe{vA*%z;6E08#ybdhwT|zO@4OhASLbCenR9BB7)Ir*vl}++o%Z54VJrE#fMCFWT!{~0SU=C^3DW^CT_P9td^s5imJTZMU0cA{K<3Bu>(iI^5D7BDX!q3e0!k`Y3ii^#7r-m&O!8z>6K9`ge5@skvW2iIci^Sz5)sCS|Fd4}?j7-9cC$_I#0LF>nqLxEV567`^M3xI>Z@%WLGzn}=ZJX~pWXDtk(GcI=Bx^krTL>Hq<hKjD5&@qF@#KmIK5H1<T}WAA)xgmZ;d2w5)>2$$6e2rjCQYp^0_2@!y0}<czr52H|JHf_$}RpO0Dwa=z{Q)y<|2h=K%V4on@4cCzqOW@*FnCYWP3cC=+sA!SUnay*ze*CK^$A3_GU##a-?O)I{<)<=TQcdnjlI+Wfo0_2B|aO{t&;)1#u8f0Eg~*B*J5Eh{8rj`^I#mDs2VEct;n)8G2^TKQd9*u<J**bG(5DK;5837a0L9w2@y*p@t{>3FZi7+S(rcKX85#o*kbRtQP64+)fyNGs4`Pn10V;+mx;a6tjP#$-Fqxh!38=68^^yQ3W)hJdkh4hLA#H9#wPdQ}tygA($}*VfC0$E)R8*bP$!y;e0QSq~YTeXJ+ApqttcyoGBk1f%iP}%v!)RXQ5zo{8o*~lLKJ$E3{w~4AbcD15BOq8yy@@{%!Mjt=EBU08LeLuk3r;w(jg@@Sq&9g9jmzIqelYs#sEe3rF?bcJ+Av;se9W#9FT>+{oH|u|~jxz^h&r1E_4~;UfhAI+^MRI6JrXYqj4HYlINbVJqKoY|b1}+BPa8C`WL+LLftz-3h{sa%;_<YnwR~Rc1Z8@cfaN)X)>;CI*w5|HX*03a0*G-_{tA$Fox><5(F42md$xc=2RP0@IrGJO41AufE2V&~ryx0X6Atl}J5OO)e3KLItt-)<l1il_U}<p8`oh$n48MkPv)__M#`r$6!J`>9er1KCq~2PPD8Y@52*4ZyD=q8D5%IkLgoOeZqeiwyZ@F%z&58|01buM4<1|jR}XV&16Y0@Qg&J*R1l*L%gvoiLMgsdL@d*0s2{}xO5<PYy<9VwklAB8HQE37dA~l94FKtWp|d~FT85hJB^C@OBhGjfErG&Vn%)|%=i!#26EJKY$O|jmm|}Ygecp$rpt`TZ1o(;U79ER=s}hT@X7dIGcbw=wwW)G?oe2HTK(y-zhkFZIA$1Om$CTnkE^M7*-kSI<Y}DNXEdHYkj~vFn2OryG{6Nfap_u8jYY$XT=2HuV1zxQ+CR$-Ib&uH&(p|QMs}xg22N}`5Xqwh<XuL?%56Gf^3`Za*%ENEGOYay#|>YoxOS@3d?YtR^bAmtM%iD0B@wgH5i^Fv*6rHB_u;R2r?tc56s1g+?7)y86K)$h!V0;e&!n-aJzq!2nh}G6&Ym|X7ceniltE8rPqZpTKuHj2(;JsCRgInTPH?b8wdlE<?&dGXCX@))EkF5z(LQ%W+WN{HVns*WA-x%>@X?_F;y1wO*^FnrJ0qB(R^%ZlI_c{W#MpCDJ7E$~*b)=a$RyC=0ZN`zc!u*&No}CQ89*gNT^LP9+M@A9RlJ-C<36Bsgi<i?0!J#TM;Qe2+I-lVOxXdp4}G&DOA$_lq!?8KcM_KDbG+3T6|@v-(Aa6OI`t;B_ElJh56NZJKBU|nF4Ta@oOSz&2a12TGP1w(Psrd%%WnILTvx+-=lEVD^!HJ-P?zjX;5xVVCZ|{BM0jNdf_;g!;i3AX$aJrW5j*xouJShQLw>Ti+c2sl9`}L`C52Y>;8vQV^aXLx!`{AUM8JQF2V%xzqMgqs9U;jO$K;s8{&=MxVJ|WwT5;wCOeQ#VNgT^gJMU^ry8L%z^HL{_EW$mG7$d;`yBIFTqDeq3A1GEBm5y_#urCSqeY#J;@qL(Jzu6hMSU>qJP!2QI(io380hUOks|_jl<U_{C#BmWQu>vfNAqG%nriw7WNv>^4%pY=zm|Ls$YFA+aEEV+%X!h^A^?j_&H@~=<CM;gR4w8cHMJ9wq*_DbU7a0Y)sblXGwuE+{7J+BATz1Gb>xXm}gW&fda1jgK_0*8FjtO{5FtB!G`FX6%8m*D=KotUgG366Ol1bUL+Juq#FUp63vNQabs1iaDBerCLwqlzt&EJ3FynHuVg8wD@X*Rg&W3NqiHm0DJ<EO)0rouPOH>F_`tT1EJA8+wTKq4wA4qS+U#sBdXl({zokmp@FT#c3=&gU(d@?(XK@+=LOv`+BO0}O~~N{z1)v0Y7wZ9=*tZdzS^tiS@T?V>M4^&hRE_7K4c)}mwRqLH?AvMy-jdun-Y7vWy%&XjYahi4iMf<Rhe9Aa6@j0tO1D;mmz(IMX2=g1VQOsi{SB^eCz9gFPLBt=9He=4cpW{kDnBD06nTyQc+5Vb6R?P_}1pb8Kxy7l3ltsprpwx{rzs}MCiway;X(DJ)<?}2Giy16wAs$FG?Ik52=l;}AO0ebI{ad)GZ+uMDe{bX-R1$De?XE8m@FFwr;plgY&9oW30teaWHhwU?7m$0ap<{RS04|_Gl&&Pscvw?AoF?V7;0EuLaa3lX7fCCe)^HjK#L~SzecYx4D4}kfdX`j_*P>%;&OcA!c#a*Dv#35DL%Jvi^RSJ?$a4<@r-tE~SXpANOz7|;7e}SF}WK}OB@X;`D^w6CGbmke%=$K~f#5vIPu5r4$4xc-w8$0colrCF@QoZAProOrfB#)RCpf3bZBIUFOQ^DnnLJXa3251{cW~#GIHCM1|lKSXeJUD-U#Kx(68i_>=d~2vnKuhHBFushwqa{>8;_WDv0(r}2Dh$OC8AJE%$lKxAKbQ8sUre<O!6HcFb3*X(n3cIwRGwq71neI%aMdgKIMpyoQ>0U6Ei^x+j(mjExv`1Vs`<~KtS;u-1E#9&m7QeotLRC>eqYsJ>+hWwqq(J4Gc{&@5?TA+sxp@Pve*_6IQ8kWQj`ZWFb|}YYw~{wYD_8E<p!<N#gR~^oKUynKUu%Q{|-V5i?im+^7-H}EZM;<WX9qqYSD37>7G%B(O<9K-yze;@jCGZ6xX-cQsxfZ&Xg-A@()+Ak|n5iQy~KMmI|8g%XkTp7FZV>!@|<k840_0+!zebn6zOupzYrnH0682RQMxpiDzozt9BHAg;IkMqb04$gxdOCsAV>FBjErtF|$7qW(}G5jmrEL;15z)M}xsph*;+K_Dbb1yr{IJzyTIHmx^Y0(#Y-l@DtX~6=9crbPz$4b=VOQXRY+qn^s8k!x(lXgM=~~i<F;ViLw9?rnLfIFhZa{1O;MX=Phg-P@6&IZpae686otw@U#>h|2$b1bOIMKLS`i=HF0j>!7MsJqE*zB1#&*LfHd@{F0G;<q8xly6g&&=>!>}!yf0nU%8I|H81_tbzmd`HX<>{%kABWDVT&pXF5qIhVY~k795~N}P_1umudSw*NZmpfKso>r!a+>s9A+dh>G>+VU(BgYihPEAYE>u*QSh^KEmk}MLL)Y~>F=Jn=oX0jA-hKLqhsW)3X>x3a!OdQ_e#J8P)(_UL^qQ()_tEF{Uj%&OcuT+{uiG;aL78^Who|EfeibEt_7iGLUAXF`|$+Vm0Xd!OP;`?r3Aox)dX@RZq}Q$@+z&u2Bs2bf^0BvwK<Ut3v#!l@n1a}ULa?1iSqLYZCK7KnfjpYggbE+i-RZvF|xPU7%{77g}m>Qs5F-hVeGgdqz{)}F`4ubL3KoLF4%5N(VG4;aFhuMY9;V*5h_f$eB?v=MlL>5d`A*z51^>|hKLf)V5#^<VdtwI<4{5o33tB~KNMdL8735hY!a30WtONo`aWKzu$EvDWe%S00yi|Z5FyRS2YWD=Mg)i9grr=Ip(j%i3lDlF=1mXH8KP&GDy-40qSC$V8NQV83B@PeA{7;<gX8l?>`Br%T$%*mL@S*ONR@i@mluUFZ1>j$+dFelXsINGHWEd;_@sLFrx5cGXTBe_C7@)rRlrfS4SfH5B6%BRfU!OzXT?D9Ze1V?F7#kJmL5kpgtohNV61_(eUD+8`soQgu=6_~;#V_}OusKG*Ko-s$(yx7v<`C%Q&E_{3@VnxL9}*hj`hD1iGl47n_ANy7g=(kLk%yLNQ3XRjD@=v&6guevA{gBvusFn4mUOwaY)IvYXoB{AoQU`vfY8i8_ap2g8Kc03l;_WgPQ-TO;gkCc>}m+4(!frW~07#f!XcaW;F1~7?h_upiBVDJdWAuIMLmw>%A!<at`BEICAddh#>ndcGAT&A#zC6p?#kt-3af+b(fp(h4vjd-ekQ5{(E-DHh#}N5xMbe6|sL0JcuXA_TGmUk#&H=u<ZhrkSbyaScb?;Y$slp@oS#PwcvE_02M_uO`4<s1h!kCJiyguu|>8!cr_SVlVNwCbf2z<TJn%{GA)+;eE7r5s)MiMe!ETKFJrtNL>RyW1g9Bn{!<d5l9HlaRO0b&N}{}S7P8UCvX}I525gPdO}&30nEKMwPK))r=<MnHK|=?WQcA*90bfanO#xfqs`Msm`9Y{7p{fPmR$B<kW3PrjN9=BiZvtJ_*26Zz6~YwINv(QJ%M(}&jn^0R&`k^EY?;;FFpoFA+yaD96bka@nKER7vHI@xP6~nKDCp#pnj>pYL^L&@ucC)*RwG9aFuF(-dhn%cv1(Fuv>Nx#`O#fEm_7gS2cPq7Q0BV`r-ogvFd-)FVRQu-E|_@OEKL|bGU^YP*q+s~Fi^8!`uvX5r4p^itY&nABMeRNW0Mm9rRkae-bHTUcF2qcsI&@dnKzqwb=i76?i&w1DdK5u`b0dnLbfY{yl3ex-mRgynA^kK=%~L`+2PX^DFqh^V{8GMl7Ms4)JQxc7K_JZS<#O%=d9OwiBVv!gH3JlnQkRJbpGEu3aLP>;;n*T(BFo|z;&+V42EecSVpTZqrnVBGy#NDqzv{jLuO*IbFDzlg=aYy`m>iMDC<dCsUi{ye`rON>2zGv4_v7-d{p#0mnGy`1)=!~;Moo3JDKba#6x{+S4oHEK?<`09%y;j0Nj8Ln8iPaL(~ZR{h;koJiVxN7cXYr^5TK$yy&~EI*F!0;V89lqvau`&DCMIN9>jaFlS?vF$Bkrsb9Et%FrzNjQ<M9g<HqNrq$a^*ZH$m9mN^r_EvjTV+i=PrvQeb_@5?`k-grMRK2-q4(2AT1V=@&x<Ab>Kv#ti{~B3vo0Yx>kgoz5R)av^_Gx+FfKZ~zS!MaO?WU&y`=5U5(&N&OiIiu0pUl01lo}50G=<}aWXHIM1XuLr_Zn0tDTYs%t~<(FkiFXrESzS^h*{T~IK^FO!biS&{hE<G)v6M;OmC}NE}>SC=pbM;kXr{5hY@pF3FFm|nBo{akb^&XhZvnWf9knke&SUQ;46HwbT>Noh74*)U<B+zR-rB;4_poeAT5Yp?z%ML<q)rV$mH5yT^6STx0!G_cy^U&$qZ|4Y#)lxRD(5pZGFO^KC+}@Lde`<cMmmqC(9_JtAMotw?gVHeA{5nL%DPe0k<Vi33L#hG2S8jEQVmn<mgYkmKyGyxJL@RuW@z=mDIs-wVwMBGe0!R%h4WmOXHUqvsq9O-e<(^rwY+wh-;V|JjH2lleg}vAH+=AO|YTkq{_wY@IAXye<Jx_&=vPO)Lo48pz65KpSiV8l+fB{v1^Q{HgU0RO>nW{j01jz=JY8biFm|!L_e2l-*kLjd4Ke}_aNNP&T#On7KI(MSO*T00L8_Ee>N%~Nr~At94dHu;?k!;YJiLji&K6U5TBb1(LERwZ;z)VX@=yER@JpB>nz4@fBo9n<PUYy0rt)OT1=3sJ|~M&rL_U2`GOYA-Q&f$`-0iV&&t_N(H%qnHN$={FfqB$lg|MtizcC-{jMrkytqoUCk+&K7J`gnxd<ddyI#QJWBAn8?Z+`8SbXT5g3zW_$hl5>43`!ulpX31NKx=cYI76VPO?ekv-4euKBPYCC2mYuha#ru?jtM!HYf1#dXTL-miE5Bfn5tzX1@<>_9{B_+L!2d#-;(nqj0D1%w(78*G#yOJ~xcw(nC+-`$|M6B42e-gFY}4iyO_=zUn-DrNDGKC_^foW#iPhmO-f`PwyJREx7YkMGtaqu=TMKY`~<H-PIpSRq3*9K8D{9a|;8lqu5OW<;Lk46=+IYFQ@F>vZe<+7fZ+YBWA*-nJ)o&>4nf6I;a&3$jB4wgRd>CL)Lp~{P8Qng*GM5@))kEr-*&*M@!=L4l*zno^=0IXpz~evXv?Ii`aY@a4{KWO0^Hwcs7=5VGWZ`Xrb$3k8Py<$*?*k*Dh#pYl1VEaAX6~AF<T0km_x93Rhxe4RS$tU^4h9ZS?fnfa+QpIKrR+?F9^N^*yUNd`9DG14r!_YZsG^6SggX&m%i@)CrC_q8@V(SxrrD6&ETiXm-S+udFk%JLa!QR{7gf4~{|nllYY>*MD^3xy<TDezbJpFch?pQ;USEjsnTm7Rh6GG9^bfkaBUE6|E^YJ1Lg)T-mH1p=R4>1-=d2`C<4W^$85fJmF5W_`jJhV<5PftEVx*Piuo9Ad+y3@P&l?0!h@#L<IeUVaoPtnG=i8V%nm*yVQLnF_ni4C~|O}MaCm5kPvA?;R*W)?EkA1(hWhFverqU7Jq2mKt4hf;N1g{(~kLZ<l<vNCWLy(8(K+V+RP-|Ovu51D0P=ekt+z%{LMWU5k;N#W0;JFUvfkKSCSjfUpZ)58`(L43erUC*g^>IWJPz??hp1&ETo<g5QQ07XJq`DxL6_Mc@hJayX1P;gN1j&mL5z;jX|^%;r<|Vp3xq4L2@@Ph-f~ukCDJ^G4E1ScU@HTliwp%lwzPN0mDjU*LAXpi;^E`7`hae)|@s(mtLtLOI0F@(vB`8n}f2D<eB_5(Ep*!ISxf_NK1TTItK`7!u}XSnmRnSR}(EZo>p(sr;RLNr}AVe@|W;HlJ<q%XC6iW@+ycHatQvmIU)HHAS<TF;R%xQ+CG!+JjE&kduG~zj1~9J5=8=gP`k0rLx|eB>lz>YRH|Wf??NL^VGo;I$PJ3=tJ)Vy4VTyEi7zHVyas**1b=^wyDktGKB87yEEc{!lApPE)G5_R8`;>a5HAZpS)jm!F*l`L7#6(Nh%j;2F@WNUAg@p(PXMi?Phe;jvsF2yb)0!71>PVF0fZ$aFgw4zIRT?DxiT&w;2%^)A{b-Jjz)$cUo%gbWdwgcp3?e5jTXylR%76z87v9k3`;Xc>91K=SY@{o|A-;$-Th&<<U>BoY9mJu;2#%iKq6-S*uunHk$0hZ#Z*-|6mXt{M&ayzRU7E-L^|#A3&f=7^WgAx?7vfEBG~(P#g-c8f6Soy*)8uL+Uv@FL~g7fVvs~>jKo{$R;?$VriGiE>Lfv*_~EtC#C6e-mTP875i{8iX@?yb&DT&YWbR*QA=vSkj>P^YlEf5O!3UPArDRoKT3O7l_E-_h-iknA5xl-3RyMwj!e<VqiylqtN3YZ{b&jOEaLn5eYM>-M;&X+o`hCly?+CnR*>>{x32<KKD{1&k!0?fS<TXMSA#8@8nJ)^3k-)racz7Qp4#s-l3y3%76mEWv+AV96$d56;P2eJ!jcD9zMD|^v>`m`<uUa^ziLlpa^I;IS3D*pCavehO?S#)wD|bCSK+L<@l`{dVUu<Ly0WuSs@IS5TlZ(lLUSlpvlYSAek!s)6t$|^3iL(yz)kvr&Ny_~|>~W&s1iOv&NcE)6^`Gbb*h2!76zohP=ieh6hZG4aGYbKMR?Mc|$5!S)1d1flN0_IA&FqlbtSxdwRE5+y1QtVGC#n6G$&rv@&UT|zM?JdFk2Ul~m{GwqE4Z!`*xwv%HjaKyU}1qtKOZcYR9$<8t21o@a2p;bt{N2*6RJWIruL|V$J_$bGXf;p!RM=E;fk=WnDUY8s{FRFrAg<9FkUhxVKG<760lOI%7QnnC$M;5&cWit%bRTc&Jh#6E+w!qU8v@*(w=;z#<4S-zZ+LYzrQZ44pCk4ELqdjo&n&(ARSnZy=<u13P5h%S}@5ofkOJ~7XM6HPLHl!U@+A6Hw3&10=oy!``bhybbhAM)$9M7|Ecg`LmYhk*$x}a-ZFzT`j>HQI;IJ-v`ZyJSfJd_GJ@&@PFlw2<^;&YVydkiLn%3{0R7H$!6&ygb$GS7VYgMKFGD=IB!n5vF=}^|5*zzONLbNT<OTK^%U9Z|_YN=x;TH?7c&rwC^Z7|c+yW$RgqibdySn%o6-w5`F9!g+CyMO@PCiSq>vcM>BU=$yyV2a7>M!aLcZ58rQDvUmHu`wO$R_E!)`kL@wi+wTDflJKKo1Fw{IYpwT@Mv1(?F0v1SKNhA#<=>&hIatA?G#`*mW+7Cn1OK226JkoHRNY$ZnGdENn{2R3DXEl4I!qve!|i37+3v-+)2y9q%mrX6=Rr2NKt<a5P1#);EN0;0E&POpWQIO>}s<2{kd)lAFq;6^Ixx)EOF5MOP#dj*4&rk9eZYeLy{3dmJ2A+ItP)pw9z-!hrDbH5OC$#$zY@`M(tQ#pQ?rY$d9R70j03*S~WSqaA=TNDI~h&)@Ud+<Wo_A}BU1Bp}c>@?SWTQEm$qCICy%pw_>|eMJ<T+)G4_VPei<0%4Ba1#1daR9_&YqCj7gdqG@gv4H$yXx7+94O#%)z&I-6dgu*Q#($wtxAC%=H`GbT_cW(Z?u$g_Y{%@B00bRpaEqR1DNA)K(~<MOY&9Gq>D(>qe%SIW8GOOQ@kQI+fkA-9c8|^yJ;0+XtL2FnwnF<aQk>hG{DG}<NsqP3ZCH!B(+4Ym0IRhe#7MnLQxq29;OW#OgscxxGu?Ww#^k0AO=2CnJCv^^`M+{H25uS&oRm*Cz8}$1+4#q5_4>eCyYj?(zTI%4rml%vwIqiZ_1h)qI6TY;&S9zb9ARkVY9xs<7*(kJQKDUEw4(SFrUyob%6lE|s!I#kI<EFyZC(SCUm)NTs%#l}>k*g{2FkJ?+#zCLuDnKkd!o6UK{4ezcc}*xSdq-wMNR1l>w$a=7a(Dcv{va#A-=%LEnKx0)0)y$$Gj5M(qHz>??OnN(a!ZSt4D%U-sY3uwMPc)qXSUoNlmB4F1r^=s}^Pj`7YD2s`lSV>JWVyC_{i!p8cb^*Tn!L+RmUPp*MEex3K}#gCHxq^T?X-gbi8O+86mvJ8U$9@#u->4VMc;k<JOERq3EFs8hp`nFKm|-C&`zhT>}n2Hn=OkDyuu#=w+gFbx$5qY}2^m^sY!syCO(U=nAW^UxDeJ>Ih*kNBt%WeCLt##J+zJ%Z-2*kZo90vA~TjK0OOVINJ8dk$Ykg=h9e?B7dK($d(wubj&?0js1eV(~zqm~BV@t(I4p>QzlShqQsV303Cl>!v-yPhH!QaF!a2($Ti<`A1@<PS7ebK#mvt&J0&ZEY%E*x_tBc)=4IkLL{@^XJEEXPms1T8JN~3=<S4Hb_uFfNf&_t?)v6}8#AN2rV{B`L3$`<X^7};9yM+T9(gtS4wWJ=Wwg{zih0*vnCEz#`;>3%QwKj#$i!Afz}l>ChR@X^4Ci0_LPK{W)O4Fi(pU!^A?gvEH?*$1^x@*BIR`aEqYJ-cUgbs7e`<^y(vQp&;sgk}TkB>IQs~FpnKyYo1s3E%RO}ZHvNzk_YaVtjHy4=FTwDI#`r(T#=r(MfKiFHqARL=rE7VwvI-;S+GEJu9^a|_W*pxFC5?`@$6sx(hq3fF&wc{c~bsLoL2#oa1k#a_K$Ye=9>Vz$AW*8vkLHMMlQvT0o*Xd32S}}G-UM$x({12&USfx;_xAEu$)UB!x662t`=WN{Yp5VG^ynL@q^1$){yA@CAg|BK19jU<cywCV3Q1hQ(qEaCWkhQz=+b~@h@_5tf_SD-loCNb%TaqXTE75w5DoGuE)AqP@)4LnF4zTG>Vh6<XFx<(Ei8SRz)zAlIOEBmgj<99OJYgmhyZ~`vsq_ysjVxkb8@@23#qdd_4L=<Bq~wcnn?0fU<s0)fx#(;tOz5!$9bVF7)!a-;?1;}4K!~|r{7V-cP=ER)7=!jEZHlu<kI^ispNEKN@_=UZd+peUHsxZiClha%w6)0(4o601M#B@p4$@M!Q;P~=9(FMaN~5tNvkp6^L@5T7!9%H}U)H%$ZCd>suU*+5Z(P*EL?Cx{+68x1OSn_{u*NB4*7hP?#KnxP_TCNl5S#_(vBks{p3||&m3Z^&0!~;l=|G|8q=K%&sYLTlBT7=hNYtd~p{@eA3~M%4cKFE*XJT>ySlaQwxNKvrHGyf%%FsiM7I5<~kroy@2<vv0H2g}UOZ=K!i;Mv(+R6qk_uVnEZGT7CC?9>q$p27{S5c%@SrLh^@xOXZq7Idzr{f%?e5%oqeFC=l{wZ--VqdE88XR)q>CY`-o{0cP%dlL20Qgr7gBu%z24cVRA>B1f1V2r0`AiJd@&Mdd{rv$Z0ny5V3I)!+iH577NT9)La3gYP7|9Z}IoW8m+u3Ry;o1}&<Plt|rE<%};4onj^t`R6GF7Ksby{lQwUsDxCrVG1J8Bzcf*%cXD%Tk%q0OXhx^LY&lrtwss}!nmH6-}lYfr0TR;9;kLx7yv?IvO~$*f&*p>u2Q$>3yWQcQ<0TmX#{iewv5l6V9izxteOX7&K!UMA#xh?tkzO*QOeRGk?ZlLGnLAuGfxM`hh1pa95x9dDgdB8x=mqiKKJ)-kf^mFH>Dwl(y)`Bn4vo$CblbInu)xTh_IW*<?S&^Yr(ikckt&-Zy2*ZaM8Im0xXAS+ab_*4Z6b58kiJxEi9dgI?`H;m{U+PG?el9ay`>4IW_xn0`bMV%JTO+{_e1*jex(Id7OGQ5+94w6`aM4;&~jsCl^NAAeKFfYzKu#{89Jhgc@3GcH&UaK)OYZhhHjg$$a<&3t*{HT0^b;Wlxn)R+x)Nr$^P<fzBYl;xI<{=A4YVJz@vWO!WbhMx~U82ns5gfFTUm2?p*Gz<xOT7x_Aw7kfqlBYijQ~#|8N9Zh+ekIeNvs-Y@D%s)3<5cYHv?c#x&x4`S4eeXTWEeS1_`XOpGpg020&Zn^@=1aM6?&i^%tZ5^w|Z!F$v#LSD$E3-<Voe_)_<Qf6Ippr1_v{*SzZ8Y=wJ!-{5Eip<=Sv75sOuN6ot*h6>5olbT!?O_U(>8rsnvJ*lGS`h2nd0-%{{W>mY<N$J`26X>Fqz51N%&K2mOU;%$ZmCXRtJBFU_^{fp@UIOq{M5F+;f<sdblo9ybQd;0aq^;Ov?I<`P#`nYfiB~3*SFZkgo2Ai528MttvV5!lIJ=Zgq!$lci`yh`?3N*uu*Z+-0E@DjOeHD<?*ik68=-ST9%Kh4x&YHHny4&1cgY%n1hmv8Ot9s^q9dBIL0X7=mLHT(qvHOBK7~;jGO2N3jBAiEd>zkH;4$j+Pp4#){CXhJ`Jb<|ok4QqfG)s^s+_IWaXpOogr_rmP-+Ps+zZ%0IPT&)wPx6bjOC9UiFnqt3#iB~Q{F(ZIK4QqrMBmS{>a41=u@hA;2&gIav7e3&<3RlGxUw0J=7n+-Q`CwrP+kdxa<Jy3zabe$~JSZ*{c7RWFvJMolVAy+*Knw_k4BROC6xlvfIAXPmG^B#b~YHn<l)-#v!=P8L?Z!b+p2K$?>Z6T0AF_b-SscyPT4>Oz=ATIGO7nf{0=Z5QT?YCw&xOQw>%<FANOm#OI)6i{(hzfdh8mKs`;5B%DLSq2){baxc-=!OnAHd1$%kOxsPc$Z!YnLY)t28bNLn4DxWY<Xu(`H~9#@T=WguFJ7E|CxDIj*hA3?D3OB_vk`ls#HDP3Hq8^m7I`S3wnAnn=<m63%SZXQsA8|5BR-pK{Bxg>Pi3%dM6p$|o2_QfIoJ7ML_H#bQstDoCqjhXqqOx`A*n8%TlsyeVL4vViAN)O&)L<2*O!Mp?I;^8Bax0I`D8s<T7;#*x2fH51sg)xFp<f}EKFULhA=jOHGr<^xJ_8{YW5Jc|BOLHE=1K)b72)XQ!ph%4V$T|v5-ViGS^VY5EkK_d6r%k$D7hxqWaN?rv5uab+Gf;yqljJ-g2DG4kIFB956VXCql@!tox*K%KHk9<GcA}1SvliE9)5+Sh38!i>?V8Xs2)@gJIc6J{1V{9{_tXj()fg>yl|`wE^J}AghzLoh)U0H1wto+j>DhKH!VkNos+{jJ5>D?}jN}r0^GU3sy9>W`5_sFE(uzoCG_?2TIlF2VqKZHxbOd^131L*zJ+Fq!S2Z)V3=E^n&<-0^Ek|<yLz&6bcjL%6vR#`paZc<qcK0P1`Ql(8wQ&#$IqIs8xunIS$P4R&Q@VgM#v@UlG0nFQLk#k`bV6F$+0<Y1exJ+fWQ;k;a`D^ln|wFwiR9KulJ)d#p3w1?OCp=28-D5YPCUI{;1WlIq2BH@&#{F71dg2BI&fxvW;L<IZ<{GkhTdnRYR)fA6x+;%hxYN|_7KDs{bOod%U6V+y)`CQ7+xG*-f)OE-_3;B`3GzW^S~Jd3{*iwp#z8ZbIyb@*|a<dKrw<sOjCT8c4o#W)RZeD7Gwl8WSBy&y0>0RTC(u<gfAmllt_>0izz!~u^_kuTkM#sGr~fG^;AglF6XZ<}b0xf3^+SwQ{Q!_0P%EJdxd%lx|}`w<M6<oVdy#)?FE-NvMe#b7Et-`b!Qi~VCeoU}0N&S;71w|h3;YJ#i>$&QMJqfU`kW>yTlXnoE_`YWXOCtcatM9eBvsQ%x<njIo#+A*^_r<EeWyAO%Ug=ec#AUzq1@1n4|SX0X)uNbg6O4DsQX(agRPdfw)MN64*n@(2_vBlC6y)uwjdTl*X%IW!1lrM>wSp_i>3R6{OwDr>^)5s2Gy^Aogz3=Ql_2=D_fRksSMtL<L%D%*-A#`2hly4m?n$ut&jrlf1F1H4Tbop<}1WVE*z7D}XC+IJU|FR=49{nenN3mH=Og%8myt|Z!X5fRG%fG}^CV7*tc?=pqmDiRhX`|~2n0AEaTHJt*qIjAG0=$GS<wxJg%3!8yNj4(mvUAmgy2HJ74;POMRTxnPjwqM;ZSBnfZzUj<Z5f)?Qfk`O8uDw%B@BO_hux1B*+@PUX1aS$aj+kc(l4HNm{JLxAUO9ugi=>M67C;~J|m!Au$*<B9E0~85oA`=5)Y>nW(EJ>xnh?bX=}QU-FqHD`8bL%p#ZKvA^NlB?Y({QV5I@@9{N=~`LvO3>k`tdPdYN*Jh{#{iZa&bZC-uT{`qWjcG!K>ztPP{$<pVjm99}zUIekTUmALKhVx{v*xM<Ef@Q-Oe3IMb>$^nVuM{)U3-NGkrBmd}L7PW7K&0^H{=+Q%!x0MD9?MB3oF#aWoKW<jB#9OsD0c_9`SYbxO1Nx1g51`SGD3rrkxHBh1@9+o9HWBQa66&TQ6V0l2qpFwZt(Z`Q1t5$UalO!PjWEVfR{-pwRlkpC)c_KwYH=?+-ImrIW`UN;!}pE04KyHQHZ{#b*bLM00{B@s;pEKMSi?M-ZEC)z{ZcIx<b9O!y_JIXo&$N=zDF8y=CkHb}^iwhnA-?orVNs*pLjQXI`<Zwmx3bs1h8`3{IS(o#t~w!YofKiwx6P!_#g?A5enWDFgd5<J{GVhiq?35-D7ak7GEEfF6~P(VqwH4lgaVVQeVW`cd*paepWT@39^x5?VRntWQ#-B`7Yqo+rs?_SMNb(NY%R?247rqU<Ell~6r7#mX7tTR^8ghk|A43AAx^6#C9ilR9DHI<VBhY^1N6*fGwS51Nmhs<n}YG}1j-{nAA@J%)-g{rP0mlVa8`a{dS35ofE%Uk81Z(S>}EbHjVmLnD&IkAy+k2|R)Gs#;J#OV-<zJkp<kjt1$wjy%^&CPJYPBRB9cTt)6n;4=;-T78bj2*faA4XE^QCuneu#&?bS9F2A0Vc^_!9Nd3nl_Z2oqG2Ka`kHQ+1=FdRSCF-4`NPqj&scqaM0$tY6?NF?smo!6%F(u*T)^thTcOL)BjBRK&ekRHsK~ApxF=^YK`n?=`AmekJqfYh(H(LD;lbI!36lzOr;GY61C2=BpTxEj-GgYvj)rOOpbqfXtvpWqI6X@FI;zi@@MWm|?p3jhbQOXjiH}05>mK(w)xcLVV24_`tic7mNhazq!G}%AT?dZF1L)9=E^r7xEZ(71OZK-?0&uLW+P|P+cmslzXzP?B1Bha*a-Pt{)D!l>1+IKaKKpHQxB0``JL*Y&jN4wZc<Et`$^8Hl8)`=j1G%CPMfO6syypI|kRK2j-XPxO{d$3Q(F^vDI3{Jh!&F)AEq&1=V3FX+IV_OT$R*@B#~E2#&VeCuh{+^A)!ANN*PbU~21bG{8k1+-)+M;m18!Ri0zwfZKABP@FvhNq7=#8U2r=WtCyt{0EnR}u(-xEJxBnI{OA@xir~Ee>s47UJ6mqB!Uh`a<a!w{dgyB39F65Tpwz4H`3yBg)ccaB>buEp<h;&c37)P%XUilEUzB#QJ_KlIU$}Zjt5--P|y_LRP7S$`G3<}v?hd3M&{3<$Dw1z@YUb{Ng`}R9R2+tjy{i=P@+F^i!l17do4K4gJpNNRz#W&ki`z^9d!8FBC&<{n)MtCpa4N$sEQ!D&Zm1T_Jizjlz)y9#zY|`yuV2B@2qlIea9*jHX5Ix^U9<=C-wG0@6VDH%LiZH$H0y;&vTslxMNED>RV<4Jg#ccLw0>eEZ3yO2SLADz)6bh0B>8qf(2V}XM3fy7FMM+h{r%eJJvAkcir7HXgA+f%{o@22scjO;VU1a9tsnP%}kJgfuUTWMsu;S|Ln0?mPa8Ugw%T`A)@cI|~1!+ah%mSxN;y2MkR>EP6-oaP0mOr~RK&j%!y*e2XNNb~|AQ?a(0gi&5xaO)&@W4K^;*G&o?30S2^HAC!*0r=i;mE=Ub_CbJtyyD|XpK<))h?9Am1v|$L_(f?qS9%hi@0RG2vOK33Kn>{lkiq_{O%CIT0o7P(^pV^_@DvZu(nuz=h!aE4Mi#&PPQ4TPmDWJu{J}{nr8%xb3H8|YIUjDHU=s&4bYw$nn*sRIJY~uUCS!74twJAM+CBXr~=LkW!nV)=IQGKQUrfe#gvATouR(k8Z-ewlmA=_Fu`h=-p1JSaKwSJG_?o2gjyvEbppUVXX3H}6Zi!K5%di^FYyes0O^RMWLoRkq8P~eykEpJd6|T7wxo$*n+IKltqT(UCUsV>hLAoBP0EReJ+(9*|IIWH+mM@^vkZw>s-dC+xKgMj4|iT-R2DK%Ag@3nyj`20igtm8;iB#cEYDrLIIreF4d_uz?F+O|RAvCH1A>+4$(rhdsRZ&n7}75#*n<6B>ZaAqToJbg=uvL}sw)j91xJ9Af(VEi+rV@9h#htQX3Ke?r<Lf=^cZ+Qk=P~0lnMbVf`6eM=T=b<38c6QPEn$?ARE$4U~-krKP1?)mm7!RoPxoN*+NwuIZms0N)htk)42G&!%yzPoxXEe@<#8ScgoPs3MUyyZ-Y}jHDy(D41c5L{X^~&MCk3|G$-J94>R&AS<YM3L<}d~kq<l_K3Ez16p^m{&r{l|%{vBwJ`+-;%Z<1cgqg{cyQit#8WtSC6&1*n&=aIA6I(|)_quz<w4N7MSqj;r0|Bw(eo4QU<KB3{h$<PW{NH*2d0mLg)Pn5hqND$N|22SimdhjC46ktH-x#t#b&A`h-F?WLWybls&4|WUQ(Sq|4|s~#S5$#F75t~<k&Bm$(qFjj#pk3D)Wyw4rCN_?&hJ-$Hk`w_9FcAc|8=Jh59FHo8jv8Jn0fX@``MNmZ&ye=CO6a9qr*WjY{4D-v>L)75MFK5aGO-wy@5{~(Mq^$u31DBFyXAVm7TySSG^VGYmZqU1)5(h$@l*;CLXnkFT=lNi4%<6PtMl{7}XJKo%+;*i3U@`ActUZneYe2M*U!T0Sl*^;r)$<yRvT<yKq=k+{QGSM0%dlwO0j-ldf8-+!A=kBrM2nMHnfp5*JkE4G8DzeiRm+BtL8xcb{hV0}x$!kl1#QUOz@)5`tKuJx#V3y0L#2<DVi`xfiY;7%b0ZhEWn(Z$XvBFaO!-s|yAezMN8bM0afG*eKSeJ>-p#e*yY?Kz<_u>M!O=KiE0Z&F!*VZtC%=nKs`Et7xYYm91dEwy$_a72T0y+9?q&#e!gC&Jr#b2I)zmAjcN0tN=D0T_!+t9>XvoDyq7Nu|Z&;rLyevfk_CRJV=R=Qo=Ipsx~!S#;CvqQUFx|PXL-`;txKkK{`Q>S<P!_RXtc$%xVZUQTy2Kyq&l*FvP}NVSkZ`o9&-6iFejGUuFSEBd^$72F$A%T(zdyeb3_nDqf$%;e1}kBJIfpdUwtOT6S4?@C@>$9LZaWn#($HP1S@Kt<BKLvieut@yeYyW-kv(OOZ)i%d^E>5_$8)d8kTdRt8ad@-j+h!e|)}Ok$n$zNkUVGvWdh4xTbvfc5k!S{dKFvz`^B+%oyon6*=P_v!=>x9$;3(!3q(UC?<SXfy#%PQ9;Z#aBMoS`xZ0!%GvpX%61aIVbG6BRY5<Sn%<ee-p^g?UdVU)&9>IqRCCz&H7pp&%V;{y+7`~cf7aFU#*3DIF37LTZey04$U8*GuArKeeJE7UTeXx+EP@RguwJx<C)4!YirPT52`5lge*!Q+XKQ&ruC750*5}VW9=n129q!l5Evefhr+=~AQ}(Mf=J~Dy<-xASnZN}3}{bRntQf!$v^X)31ZaI^3BtEk7k5bic<McA-wP}h;Atr#3u8G1m!(O6_z@w(K?kn+U<Rj3nKg3fRAKSbjmr!GkQL&*7PLs#LURP$RijsJBeiFjwHN`;`%rSe)jTw5G*y(jgYitEzU`{6?j1G5Cnjgct)5JC&tmvD+_NNmlu<<!zmxeutLxV9eV7Z(9dD$ZJjl(WI!cqGEpoicEUu8e&a*OXAbGW2h%Gf3aW?FP_cGC-Y9A5o|QlwN9FSKCrJP#Ii>ByxJtT$DR${)MC$s%KS1+P9jNMp#)vz2q+$m5HHIcw+gFM)j@UV2rRL?vL2}n>)u>%1=O!V$l<>+q$SF@tJXpCdI~q`#7XA%Yf9vfN`?J)EHylk=S=a;$hVO;Zw0O^IrJ=+m(EtF!1fBTe5C=p~vQGp$PA9`5(}<{x_R`90s??;N%NGtZ!$D5Mak+Mv@#(-3&)3bX7sWZ7MdQ2tl3Nc`xLvfJ3KcTmwBAlTia0{M-&y{=Y0rlHPct^RF)%6AGqjZut<P=C8??zVAf&kAY`&3^hgoatSk~1$(`uWkK8IDHNGAa%(s$2WBHQ)zL_`Qu^m#Y-w4*L&K@)0(Ejs<P^(Q=4-p%Gq8z%C;ZEsPA>JGjYPZjxJ?|WdJp?jSNxE0k~vx))xl<IKne}?`%S~bEK{%^4AB}|$uAAV2^?*7usw=Ir#jYXIVMQ${l!OUJ)K~VN#z4m1YAL3jM!Sz&rbyy*57}DZu#=6RuAv5=IWw%fvd^CVOPDfez;)%m^)<p@8a@`t`jm@7|vX=~nmq!;{IRE!(r`fC38&*G(G8Ro&!l)0H+()0sEpNHy-}}>%(znXvreh|L;OD-06<yE{8iT?wq>BwC?8>CWlM3w1b!cpj6*u9^d)!oNw<zi&MIV&&k;NEzk@u{1P0#7Be?0QAO5lWGvS1oENy9%AJF@Y72J7qe%0E58gR_U13xP#7hG$OUQnGV-%JO1YRgm~>Df{XBA%P^1osn#Q+1JmL7;(aOh^+qIM;rP=<QKt%*<Cy4*!v;=F(P?#ufQQ$M?%m?K?9y8(E}scyfP(|vD3w`hgmXag+Fc1ZzVwL_e!$O#{IZlCUXquR#_nl30lw3=?iYYiLii%)aoPhVX_Kwi^g)@HgL)wRLnJkv0dI?7`B*tK_OVmm;=ch-tpf>(W`N;om-GDB+()+Z9(dmD0;=4Zm=p{cXtxS@ShQr^05w4BZG-j7klj9eWa4LZQE%mRY+GY`PTB<;4Dy8vzjf?U2WHQhJuub_N|68RbpMyz@~HRs8uL7Z3fmFqD$gdxA7Nm2XX$#hRMBJiK+Ym+Ugj>b7jv3bC|vBnWo-V9IY#*f0~FHrf-ctel1xjP8_bWI8hQRW`yB2%mBM8d|q6;owv+CWNu^aLwkLqAbdxD>^6Sv^4&%%WfH=)ERwa|#`}=zZ=-vi1#X;t%eoO}$d-(Y*a+u2zywgQ{W1#(xe$3C#DLh?Ehxuug%rE(#qcK%!BBwzk@|Ok@IS%=U|Ui2AA3|A^PT_5US9tZ>g^r`BdTA<Aza76JC_0&gp8Bz+y7V*xjh0mm30Dz#IBMDojka82&7|h2;^$L79jgaU@YR-UPa>&NE1IamEa436x~7~(JIG3np=AL$D!uWd*Mx#LQk5Cj4|<H>gipRmp_PW|2UyeVUhE~oDPhU`b7q?Yls{mWgprP<MFo+)I<G`yWjbb@Y`ZLpU48eL9B7E3Xu5#mwP>hjNS~=gwyc$5rY;$QnX-g7zU8>4(>D>^W%ao$kMJrO@D@wGUw#uX(na;ua9s%ol94hfYz1g!Fz!a7p!=dK8L6pM6pQj2DX_<4Hby{v%WfxE?-L}1X2iYxJTO!kFG}tFhgT<PJVd0AcI5q8FYH?;@Bgs9lvX0*tUG4Vo4jH=Q5h&xVG*!xfV8+)myJqtPuMv1ctnU+>KCNI+o$UX~~D5Rf(<TN?9bAUf9PZ0C+vq)#tMp>i8{yt6rLWki`7J0Gm@K24WVD<U7^9hr;nRfutGTSyehyJXAbpDmIkRQgSjD)ji^b_G~typGY<|Aoc-qtluD;W1{SF!Or3Q(lDbgg|sW?hUzYF*oc$Mnrxn14|BDwBSY1er8i=4Pb`uYE=S+TFO#T05g1E9KI5vbipskD_fKZXVx#8glSp1hyQg&~T77HjmC4vYlUu4cOi3>nN?rj&cf~bPi(WX9RpN`8;~2v0gQRM$o(v`y{R&>{ZelX^UN8tDH5h<uX)=XwIM%Ep*_sAlAflf$O_w38N*O)In#<n@cHY;rt>m+immiH5(wWssmD|Lptig+UUcNcplx$y6up=w-#3idGg4WwG1avEb4SqULyy`h+76In!j{c?~@Bas#eB@{hSVRN|H{!HSOhi4c<Zc~sV|K7%W}RFTAi5+B^>}gnYhXnYN}|g1gYf}UC0_P)<-Ju=cNin;n)RN&b66$|jT%fp^&4`&A(_~bui=;#pjL8mRn}R?<L+xh6Za^+jc3T0t?{}KNJC0=Pvc9|5|+paD>K0-R-CRh7m`MP9mIV}iQD^KZ97{B^t4S{sIxG3uJZ{}u2m8UJfvNix;YUR?>Mi~9p$GI>t4}Iu@#ayGUlFLqCZ=P57rEEQAUB4L&UNn%u6PtZC*y2sM8r&Ca&@EKBkskKKmDuUB~;|w5xI<YVB2{?S$4cBw?wHYZWX$TQ{G6FKWfXfa6-%*IQI6ss<{AzAbYRU;O*xT+JdNigwXiLUux8xO(Bzjo0``O;4Vqia7Gh3FW?dB-3g8^JB*`Pk=!Y`jWH^ejm2}9Bbu`V1fYy!h?!AJbT{~7wW5FHJD(M(Fw=K17pjRyesLSmq?2G{>%MGb)|+OQTQ=1SR`p9CQ5f7+E>m~;Eg239O~uhe+!c08T?Al7=AG%6yb~z6{i>Knx}-KF?{Aqvv%*z=|v0wFDKn&+KO|X>zicg=U#PO$x9FoMW=djFF{;5_Y4KRhpyNSh&8mAd7Pr4q!q>2S>F7|VOxkHOa0WlP^Oy6hdY)8W6dpa$7z5XM`+0z2?K1e&~zz$<59;vc?VE=_nd;VZ`A_W8OzHkSb*1ZVbt6|fkm~S?;2ba*{?xY2ugKXC98-Vr%iRT<OO<*Paizn^;F@IizSG68lPhzDo^a>DXk?w+zsAsg4}#gZC~aA$QeY}<{z+Q0iI!{AbFjhKUd_%aNWApuJX`hit2Ok7MI3=T~m6}>WTy|o;rbn!4ua5g$)z`igCZItD^?ILQN<Ku$Os~$tK&SY=colwqu7nN$Q<b7z1fE=0*MD{gE4}*&JC213+>Cl*O{zkY)`c&Kj+1KnEilIZlx|jgl2dIA&zaKzbx+E${@`d&b%NoC)pvw98Z>@}uhf9w7d?W{0H$v4<tln}IAZ#%HF}pj7eHF%=E6)tO}>v@g|rXkR*|dEOY$J(1aNBT-w&V;O@DcO~fj1<LA5YPL%XdFm{LcHy?>w6vt0L)5u?+D!K*iHsVwuN6ihswAERR&afwc{YH-8u#no3k)u#%G$~$Uzz1o(jBOcOdyLc@LMy!MD4;%VJXX__nlDlHipYd_XZ_AF1_sY&Ki^3U-*ilm*&Ylpz7%<@jj&H3K-GFR6B_>Vfb{;)kRj_Qbk!_ZvehB65$Xdc34qfQ<NocX9+{S!Q$)%v;V86MN+?}r`DXF`hRU+e3&fLLYrsf7L*jfTcbkXcgy%xuH=VZ-whect{eO;ocJQk@hFe^(2h;T{C6ZHh0#%w7%*K_L&DNiBxO!G$2*GL-vYuH+WeZ*lR&W^?5LJuW1YdMnn&{Y!qfBLpmM+pv$`U;n-LW2;Bj}S?kS5CkpsEwj$&p~D1%c@!=iAujcy^M(YhGKC+F?qcG%u;SNPiq;)T?gXz*D!BbZw@<ll|<Fp-%nG*YlGJJz?R#WDb1{ZcT!t1|0BeQ2Lu2&tsrB=0mDpzHT~!#d8~k0K^N-iCngb~+U<Hd|tZUW=X(&*uITH0w_HxLR>@^JMNd>pZ{3|Eh5^E{f1zy0hT?Go+O6j1Q*Ra^X*krDN_Gn5u1MzQteFu4jsMTuZ4a_MBr7f@doV%SLQuJzWvy42c${`v<!Mk4!&+X@?#qnjo!1aWQDwlV>QvS2^I+zfjpvXpRP>VG1K|XP;41>aqS&3Zkw5xXOv4XW~83<0i^O%Uary{@;avh0xg2|4Q?c!za9owlL?Qv4Mtr$rNX8idd>@!t;jz$3_9K%Y82?=|MYi{O49=OZyPK2JFGv`!Ziy)jvFCuSMb0R#5DAkk`|`T*p#Fa5RW>3K73gso{IkKR2oFxH&cu+77T_;;2g%HKDc;Wswq09+6`;aF22*c+apxM@hU3EG)9$w3;zdR4G;%gje}L0kUF~c=r{C#Lh|3SY}5kHckL`eSCPd;&(JJ&s%4sCZL)FIHao$V)U9tPtY-yXyozx28hm9JOv2}e|o4tX|iBV%bbtvq!qzpmH`a19<cCoVXGTVY(yfU>8U(5z20r~gQ*viQpPdS?PCQQ>^Zfe;-{7h8!i+UwxC5hWcv`(b)>e^$YB*fRUkop+Y16_7r3M6;V#(sz5=!X;UwInK~LB<vQZ9r4(YP~;yEcPE8<VZ`jCjVegct}cLnp_-Z5EO+~l_>Y(p9|8=;@Qob}C5<GBiVqdnA*mHY24<x02OiYg;11#rN(9s;WZM4*$1UPAQ-P#Wyf9IwP9oss=FMN+!k^{tIWb=i$ltC#MHc|pDJjHT&ubtCE9M;*2Bjc|;g@?b}Zv7YcMBvF=9IC=2atwaKGAF)WqQTd`ywFgh*!PgFH+X)WeFMZkHs^~%V9s1mbRHoZ#`o$iN812cY^Tj1G+>l^S_$dsKb)c4xDTv`(JIoK+IV*Hicc_ktR0`m1>ML8kp)A)}UKzifB%aF2R?&|_(YebR*lhkKkEe?>-L=$OJ#2p!wg5sv9?-TEwM@-&se~{R4@)2Ngu{epn&$5420AR&aKrVwbsR)PcV>t~R|YU#GqM!+i?AG2D&=2h%ysFtN%-2R;70Z(*E$uX^JYrsIoKJ6?CnqrvPJUwur@gjpnhKTp`s!5HmP;%+$L+cWEELeqBw`OW;YGM(C&zmoM%l2*#9JIBA#v{E}PL$`O#A81e$<GJh1O&po3EQ?VDOS1Z?uleMxPi=f+m7QOBd4Zxm;;qJ)TCM|K!21Ueo#F#_v@Xa1U6`Nx`uqiQMFKdw5+)W5QXfXn<W5X?)z5KUnwj5QiG3t~>C0W;8KIrMhm%gzi0b(l?IaUYcV@RT8ct+IL79<LkeLQpZMl3%Kf^_<7JpI!R(a|Xg{@Kprv%m}-k;#7opo?Ig9r<0%D%5aBnUwa@XVugVnnaEXX*(IY>XoG*u$KaGA<XbrT=6y~|NYalWGYC3bAnW=(qlonU4bTyMI5@-%9nAo<Uk>v2cgeQS13ls%5UvEes58qeOVzS7N2XT%1s1npl}fAX(QSisK!oNMhPrQKrmwiBW(f{t)p3EBV4<Tb3fC3n%Zd*&AU`k_sd>r{AyMg<nmq1*AJsLvkM(NhP|BJM1;|TkPCjdL^xd+x5E~>%=bB~`n*uo916tQKxzBrLu%zz$5y8#??;4wGVT6_TUYR3t7~Df6uYCR~HmjdEmJ55=oC(uUJDkij)ZCT7g`~@eFdEzeK5}OC(F^8nl<T8)EWPn47T9X{1JZMSUmx6+{AWZU?#uJ37k;zQL38?inZ*-oTut&>agy?O)j5qmdqzS1kiEI^`7!PpwXQuFQF$Vton1u$NQXdOllbz$HN>CTZUy;NvR-3ERfD0xYz^?q7ihuJyetVcZDJ|oEvkhWm)+nz7Oks3^qUzqt-YUFLb5W2+i;1-I!B6tz<7Dk{g|LI|FYs8*hvXr*U{M*q+2Cj8G-1Q2l!!V)6RQ<G!9ONXuNkgp7^(RO~j!KX})Hv`J?mT!t4&8KF)X2q6H6NU4r2bp;aHkn%vld?;yWGx3w)}2fpB>Q?nhI1&Wn!R3vvp^M^`ME@2Jktcfwb!NnOZ$X;En!c*yE4;SWkybaVP0^{;X@WfOjA*rv~5q2jMFYa1P?pwkuRv@%FClcli_MwKn^unzK^9mPyhXZLpyw=wR6uzL9U;8x+36^~&nnb@J;rX@SVVO5s1apzq;sg*xbDMwhhVSI`gW1rrYuWDfqhsj%l_1HgNMYF+`Yl(Q+Lau12!Ph!i&LNx{B_hkD(#5X*_!An6`LhV-zil1!u@<HYj{)v1EJ3=HUD~Z5uTmqVHIU=*}^~#cq{`93$!R4xCXsTWzP^=*N*9IB#`$F^pIInMql$B{!%!j072bx)3O<`Vc`jO0SfPB*~>^8>bomjk40MkaPic)k`wo$`##9GJ|KkKwsGM|+J)`oK3G&#5#GzfIEDUJ%VTOK*a)|`;muj=kE=cqkPBF#s34Nuu*LqwoTJEuAu|!WsdH#Vq;4u+9#Hwhg+d$gwtCx?4mHtzc~+oNk8>&z`J-53u$*0M?UI0KCHzZv&O@R+e0+GQP`7fa6JEieuF__9=hE5{z(Pa6KeC(aR?&)G7R@;o87TsUTmd$J$U5+HodYn_1~p_vu3Wytm&%%{2m3<Xq!v{)QuAfh7&pP+SX6c=h<LY@QYM*FvK?E^u5~7|c{HIRya2NRvjB3o>@L({ND0UTar%P+h-0Fl`q?3cQ#yHE2?K5};mesH-A2|_U%kId=T=?LCz-$s>Vdl0fFXp9bi#bsP-jY{gnThGGz$)1LqsNVLd2xg)=0GqJOPA=rZn@GaIpodB6?FRpM$l`IZ<$i5AQW=6BqoWmDCyY7;RslSyEt6HA^jRty--*mGbSB(MD<$e6T26n~}z9ZOw3WbT$J%7BIas!Wv*i|C_=vVR$D98=i;NAxl9IKqVm0o6Y~>Ffg4;`qn;M4}Z$G(yk3hW|b*Qic({&p3Qn6JfwKcsLV1fBa@5~3jLaSJTuRCJ<zWMN@qlQLslTw#X=zt>*Mj*5a1vPEx=rw<F*>#ZohrU&1DDDaT*sTh;MJ{TmJr*ar*SmxvxJ*b|gF6eb4T;xp5lpD0YcLJV+|lJ<w?^m@#w5o{WY)AI?V7Ipvh9@0+2H0?$9oE8X3>yGJpj0O7`MX;Jx99v}X->U;T5t5kiTr@52fKb=#xoBG?6w{&+-Yme2oiz?*<*%RZOikca45o(e8-_5!&ncfPF^u3N7SRf1fH6^^-a%0K*;D}=m99*XB!OAM7E(^npBqJf2OjfA-VKkl%W^^rv-*&S2-g})X9sYGjf6T@N+Khr?XdBQtsXw&QWq}W*u>)FpR)_(frL45E(a}NaWFXMH-ZsfZqEATvol~{xa9lq2vuiU}k58EtA?sSOz-B`+)@ejaY_VVjF0g^{U5_yrCK3Q5@_|uJz||U9N4k~lV!3=*s})yHCT8s9(UlTZ$p;FA8f`L~>_XCYPNM7*09rJ%i(ii?#P((maC{V8ItVf`_T^kKGow-65fDynW<hRaj`><l;t}a&!O`eKzF(<wI`L$~PO>Ht%Q6kx4oxPRN&q2=hzJQ^BH$#`yrJ+3Hi7JU*Rrmh9jEN3KAXyBt*UCboGdN#^yuF&KbY@hz6_7Lti(DeO#&1Fqc8vz7!pZE(ttD)Ns=(lqJC*qr}r&jifW|fo~eR!_ELfdx?o92m;8Ej^(&afQ>G^lDMuU>Dy8*!ytkXkJViX(pHbXyZ^tV(Xzw0cvp};~<9OI)bqEli(&Yh*9=8=}kTmlPwwDuDD6+9-OSKA0*M5N%_BkWoqkw-7-1tmf!+oesgbxE7A5Rt`*wu}lxPG@qI6PdAK@5R^#oadsl1x6m(ZTzZ8nixrr5SM;tf1qdC}@IK!H*#-V|_F^i|Mv7iFtYl>9i=nfkfrXghj_&DBJ470t*b6VuEG6HPst_4Pc4Gd$ERu!(mfh%OZm~9WVxBUJQ<nXUO8JW(-2fy}8Uv#4)(k<j~`Y>3n6M;gc%|oRS1VZ~W{$P7S^_?8EgSSV8m4!E`EG%{tEzI-rX5UY~Loc}8h}1bQ#M{)}of{jf3~FCs}w++z7JpCe>7JM+ZTyaN+m{ls;u!g)Da^QHP4hdsN__O8x^Fy>|fisn`k!s{=W%WkY!4>L#N(eh-?NapFXX7CVi1Gjay2!;}?(YvXgm|Y$`Vg*T8a~0N<#vOOhHI7-Iucdc->1$>i1hKa`Mb7iCL)ZrbJ(JW08A0&LV(orJ6APhbE+M07N1^Az3tlLcjl<s8O7P<b>X>(u{-8jCpj@3pk08*<8pw({3|@{y0I;uzzee1lO4J~z<&jn&zX&+Mqm!Nr&}U2z+OERUXh-FoA1He{t?QNA+(^&9@sKJ&CCI~&vYYo7yU)?+%~5!vNPWa&u~eeqL0CPScz};bzJPPyB=$FVWWp0wOAa@vJK5wL(ht!zTjH0u#xA-wDMIQ^>`m4V7}$a6@wU{0#IaKDUhpmh4yEx1SgBnD#GQ5rOs*iY0G!g<<K|5K#9pI%+(31Gk@YM#9974gE$?ISUlJvk`i&>LDV4x1M@Sen8LNPHSv^GKhy)cvr;x6zf09`4tedGql<FArD%E#W<y&3vtQg?IL`<TlJwRT#DUcF-Z{Kbg6Mk%r1BE=kp1AmD0O3P63yS5Z8p_TtZAfCrVXRS{%MiuV)srz42CN0JUl3wo<w0=P9T8PB;gK=;n&roI3M80<s($x7?%9h=Cuff=ZW>slD|yUVsVznlkpS3j=LujyI#!dqC%+Pv^zKWaz$~>8!6hJMp6%4TFDxT2st)mviZk(EXji19+&M%o0}a1>X*gUe#>Ia6<u{JL8Wy-|uOB_59?9j0@J+n#>wXe_6vwq-d`T8T924W`WL~|7XkWY9`)JFmv#4c;8Jcq)gAwknyFSpXbG$%gtLQM>A^UIHuyFt=s&Zc5sAOx!1IUUk?$Yx>h9d-;aEP46{lg5UqBVBfD>axxrkjWJC(HpH?(}WDl(Gl*BjqFP>O4KxKH11if(aUg+m%p#u-p=aIo2y2KG{WdRsNZzK-YDQfikKTFWnIbc9-IX9g~V6#R<)7572=vi>ZHZk0t4x#12NOww)aTRjx0G4*#=G`$W_@9RpE}&w6aJP%5k@9mUe~UyiW$E<0E~fX%_YQS~P<L`?tNg7ktjS_dw)JzaHo1oP!}=ZaQms2TmMMzdA_OljoVKaYFUm+wgEPrJtO`{xHDCAWs)w#1h*Y|&s&0C*<{=$T0Aw>Q3c6^oqG)yR!BhyJ;myP$1zme9MO@2r!BwyuTGJ&Alc*<qLIMy?)(&_p5^r6VYD(kcvPfYV+jkN?0prtG~x+Tu7&O^E<_`gt>KX{I03)`b_n6G1!WWI`J#JL~nqAI@N2qdMYl=`O;(&Ie8)76?kC-_(XC9z)BX<df7SPk<F6Z;v{5oFQbBYbPgh90mUzwqBlG1(^c7mhvX6Oj?Tjk@^@@r#6r_c|{?5ZI9doXNw#a4M}k$Dv-gU>jA^rV<=+n+&f^;E?wuR0jZB<Lag>_vUEy4T4K5=_jdw!x`y0-r%lh#&^S~M96_n7P%$-qY#98^Gu*xZ9v)kvtI}heh9s$_9Mb?oN3X*P*)35I!wQZ~UJ7$!xom7ZV-DvxkTknCI}XC61;#{55Sz722mses_+X?`WUg$%iR_<f385Xq*q?}5hr1o3{F-xF6xhrdex(O6AWPUOfYaffl|c;oXkpX_u?qSd__z-3CLIp?-KL%&SPn{@AJIas*2(QhW8^6NYm~a@3|bVxB(U;Bu9%K?DbpF9mXwwFhkPzE8N$6b3!VDws0q;E{<o}LTJ~%xg<imp8f};qAxyYs(OfOP%=UdFeuk0=-aP{EJQU^{P)ZZSkb?Jmr})jOGsUzA{zTQpR{k)&mPRw>a47I=va`xiq2C`v><sYpVIR@a<#;eblFSRU{#U->$3@o}h~8HI-z!kNX2SfU8MAbHazXR`A0F{4Y$*<|q)Os<E%0~6M=U&F!+XxHKR6w8`h-qD0ss{GKPfKj<!u%zF>vh@APhDg2)E<Yr+2%DXU%Rc*g)^%8r5Y$wORB}i|ELchW*&GW>OgZE~S?;9HXc8wWjdg)(?uKkSTzlwDRp=KcvDZ?c*fmx7BS-5IPv&{v?IZGZv-*Ah8NK6J&<-0octlGTk75c1A#y%V3uY;w!2q4f@vi!#V|IqNYVwlo&Q=5}V$(kpZfh7y|=We|S_quTV1}F1w@hHyMiqq8Jvo;TIr-2#m}ldO^aHQkxl&-N}qT13Buv_+td)TEfkwR9M_GkpRy;H+{Ye#u<mItBG|eq{Qcc=fKR$dYOALQHEoEEVf4q&~sU|w0_pac{Jerim8_jNK!ag5w>UG&b<M&WvJty9kYG<6>vhq-|o=4B7EKrJ6}`mVq0`3^aG>53~<0@3|zxl9()d)AsFbfm#ElO%~!OT3H}**V!P=6T@(h<ITD)IOSqyD;2tescDIDp!0I0iQva(S&4WgG{V^+AP+hV@AaITxxNlk4CnM1tnPa72`V-wLUarW`JaeTL2Cr!ACNfzQs0tax=X*l4L&G=DW|FwA{w_9}jt-##jTM7V$d4h+#VjT#M~CO}A|#QMw`fAW6yaDQKxrazgxdN8j*|5IYLg~HIFT6waO?9M(Nf?RbDw7Y*zGJ_QydTMS!WjHYaTr61I0*I9R=y^fbx@IqaWg3p|r@R%ZGRkuR(cvn~B3U0ION09%o}llB7KX70~H;CBbpCDuWd#nPmE8!<U^y!@7?`^F=nfHae;kmxIa2mW1{$KUUL?5<iPEM!msFM8Eb|(UBUtkg=O|owUOpfLjaw7sIoWqf713tcfR*$!abEa4!P3YAgK8eR{u&DxCi(tN1kRa`)Yf>WO!(Z@NuI+1{k0a&yR1btwnmc?JL)A*<g&yEX|v_3B&f<5-wNUA>wsvn~PZ7H}t!?}GH_4K>jd$XNjMBXBme)HC>(dh$b&`I{wSi9G>6MD~|>osCdhKtHWQp*rixgLzBe!Q$Dl5N;FMud7F0CsXDI9AyGYT-c4)6$Jp?;rNl=`Be7N9Pbo^glr;tqR_78R8p1$nC_x{yLO{JD(dW9xpmf6DB-fm$qTENx@fVrR_A2}(9ArDm2jbd{5FkSBN1L>+Z7NYKTQG%2N9)U^BD!-Yxs<k;pWSb>#w3;0=Z<SUA@{YJ)$BH+){On1T$7U(Ch>dg{N*9@xc1^=+;UjU3(toNLPA3_S7zk{W8v0(Sz755dAFNV4g;1+jWfc*7g@P_GS;D29Km_c+RI2=x&!r!h?enWjh1w_Mrp_IL@*MTmFmT7wBgC+OlKV6*BuvtVKKm2A|XOxd#>GETQr&5v^SQy`pivw8*Ff%Aitq(4>y2@S|<mBSZ~7(cP}=(t=j>!V=lIcok0SRzD41obK{Yk&oh1G&rUcd;FL`kr6Ci*olKqkOxqLSM*}`G;kA$gON20FuZ)KOd6k_s!#%68-ZBk3vZ6^o*{Mqw2>r@V#FmqLzB%WY=md=3Hy0}<^h?V16cZRa_^+#F5tv*3zWfF@WcLQkpv+)yXIoqoo^biqk%lV`xVdoGuNE>{(P$0Yeb^1Ht$7tcnT4yv@mFE0ukI$CgOP_P(LTys?YnG-DLr{jw?uX@w^gM()mQ(Y%a?r(uI1Qdo!p%`}aSt2it|hagMy2l0m-1q`U&v+E9>{b$>GFmBc~#cP8dl=QqD-LI)A`ROhBfeZI6SKUn!Mk*bD3<Rh3J`=4lus8B@*3c=UZCSstNx*Ou2cOc2Tyyr_A27s&!NWAE%4vRN#w@7-Jul#0|xGSejBxXr=`66Xhq_jGY-Pcch`(-y$6pED-Bo#cC6tcaa1>R&_v>>vDU9;F(XYTqLo^!%*;qwEZI6~;PAl@(A+!|ebJU|HA=WW>6I_;)%>}s6C4hk5s;-)0F%VZ*c;4r<Y;B5T6X6%;&IG?X|aQ75hcnQrOH=V{zv)b9ju>2Z-pGA>)iFL3Sa^~|a^_oDOg!CY-;RAE;>*cn!J}kmk$e;`<#~~(4Fr1Cv(%MetFju&gh)mZ4Of*1Krq|kRE4!7EKV2J;X%y{JYfPBC*3(H5JylU#?S68C@K>}{jpYH$a=|}{H<XA5P^B9VzN{O1P*}(eN9M!<Ed(H+Wx9NOicC4|zo*H#=Ec(1Xk>W1^`14ddkE0y0W_@Sh7`c63`09Oz~$|0hxH8rmNQVg#S+LmqsAfmVTvY1A^lCKB&{;aq_&(>FO}7HT6&96;oYLHPT-;gNs(&$K)YJQ%1aKLh^D}FOiGm~j#QEWy|s+8+YR_!msKbm2uCD<_{uPyRN%RoK|-Ue*7&eQbqWZj1L);|{8Zg|`xwo2rt}l1f#ngl(1v<v^Cw8_d=|uYx0bdFHH*f|)5P{Ca@N(C382)#jczL-cJD(!Y7&y#*};|kd<;!JDB!DHfa-Bp<eFfiU!N*N_Z8;OF;5|uqB)f84yHpWtsjjJ08Pb#mncs)kdTGv$1z<=Gq2sg*)bUneH&@v(Wp5Mh95kyDdNdW;H%skj9wHNi3NxU<YqD}$j&WJLX){o1z({)@}O=D8J05w2M5YfSe+3Xc6*lxm=huwkoQbZ0ZNO=4Kw;Tic9OwZN=ulwKd)8k=p8JV5nctN$D-xtD=^nu^wI<^4oZ!5`rayEr&f+v_puxdV@y)2PARFYmlE8ibd&ze3#_PvdqsDTD$4z0jStxKW|(vAA#sQDjjMoVqL2ilY=OTwpi3@t}=STExhn|fZOq&wb}Yr%P`cztr4gGIEDIVW)I0^UmquIns_56;J**WAhhN{+`L+|-O3g=gm#If<NGOgVp5=ndXnD@M-b0JvJhm2&Cw)#-)918>)mZX>r~h14j-B>Bx1Pzho1Uo9zaWEW?8_MZg2R)+1s$Py?2nxFoWEA3|me~>flBv$zA?|>2A|OI&?$kAp`o8#Pf(RfUOk-jseYqHiZixJ9;oUjZl<BG&a5`sUdYp@e^Lt&5n#{1wjUbOMz9Hq|>D}6=*0K>SayQu3D7L;N4ua`Ey^R)R?-fj=BNwHp8{92ekUy=T^i$56p&8$5IX^Njv<#nKdgT!ye`tFc9JBj+QV}-=shKdrRxHt@3mb%;w#Ff_g0jQ}j)@b_bs}H|c9$O_-u+kORF(ATvm@kc$iXX6IV*Af^D|V6}CYEeIqYo0rN3`5RHj`epi~>bJP2AwWAOx5U{rqKLL?LX7#57BMDN$p!BDJByxgV=jcAZ4YV&?{$3Y(z)bjjIWWdv~-a33lB#(R6C$;oM6~uiSzYQQT4PSsv_`!$YLN1MQaw)q_=IQ<peZ11SGb|hg&qb<8@tf1F|c#j+}pNC48AF0<UAv?6*n@E$85DEGZ+W?{--QOe<9Us4N{GCq1U*LNI;xFYwgwD!R8OBz)C|rxji0N8eoH=JQPXyqg9&TafE<2jqXq_3WVr454M=0u0NFs@hP23I>{bwjJs8uGi5=Zc#qfp}Q5T2Hm0%F}$8FryAmXQ{_+qe>|&yV?uOe3w|gHVobLt7@3)eWZ@Abv^H;HfsDP)OjHKXU^NpV#wvrXx6<@#b#K^ehi1&iKm-HWle;3w%k-yW^vntx1{-`UmH-86lU#UXB(qY~z`PDgL{|s@Y+qKEii6sf!zv-ph5!T#nBc=<*I2RLS!T)XQbf?lB*;4y=?mgJzS((tj%8)JX4pJdNwi%`sd!UDP6R&7^^^%2)L8HU&d#+j|A{@FaS3Kkc$u<~t)WnDd;)4u1x=twUD2oEAUbs{FIx|2nbYSuU5;0ZP>R6tav<ZmJ1#xOB-*2n|78N12#;jTS~gEe?2Y7+MCLaxn6nMAC92tmC!R4Nc|SCsykuUGD38$g@5X{ickH)r2e;v~t>dAIhxZmV2te^ti~JR=O!DFhQhFY0lj{03c*d9ls3AhLV-mpz$=#M{b49z7{J0WMV+Uk=r2(9=UTcY*9#C(N|LRtL)7b4D*ey6q{z9amKPHbC5!b>3^7?PG{@v<(vNX5)($KdPQ~g`+D2Q(hnIndiJzI2dGoN;?hFIm&C#n@}=qJ}*#0J1arsoy^o=HM^f4XPFjR)Ri69ZmKIA~?Mxqwm;M*w+{3Z4`1J`{*OhUU>qH$FAwShw)^$Ek^tAh;>$fLYLN{QHh&rG5Aa9le+E&nC^hSN#fdiMRlC`9nwzD@<U=O&xH#9({rJg=Q*OU7TpR%g}dT3zBc`UYI!xlsxm__rv(&6irs3T}?Tc!xtrC$fi@AG%d`DVtPY1O4;*>;!LgKsD@AhpdnLH1fYVXc?$!AA${>bwC4YB-yq=fNCMTtw=gbG1s1K--lxDud{5g<AVqds8M(BID@u#CtZhENGo)fGd;y(UXpM^YMg<OZ7s&;35TSd@2O|zODSM19OH0gJ>r^h45DNpX87d$_`&Kx_s}d|JsWD-t2F72)zIxSyC2p#9(D5|%q#xY1u*?TpS3|=|iF26XSAUsXPT3l0^AKX!^IXSl+EEjllk9+!pp+%qKPFS&Bp$5V5mkNne4LxpOp@q>ow83C4?PwmTse>`?<D|uLPoa|W^9Hh0}%@f&X4A3NCd007Zaf054w>d#F=CSDj6LEX%~fEL1BV<UD%Q)S*P*nIbx(_;i$1oXDY&SUFH!5<FB>`KQjwP-cb1QrAPQOaBbIb<zH=J5yuR1X*}>G40Ww8@GapuF^W%k0s)QB%Y9J!*_$ObWLeBR0|%{|e=(V5LW4WHz6BH~f?db&O`4DnYJk{S^%*$PpctrIFD%ci6CswNPb8=FTe%ty9-aV_Hz4hgQdx9eXY_h#e#=l!sIskFgZEI*t|}0n6F68`Hb<kAJzH)<J5OUCt&>mK6En@px}OtnDx~fX6-o<Qd5X&9wj#hQ&^FY~bf_yZTM{NHzR4jWh<q<nOknLaV8$<FKi813O=2CLr*(SKAV1i6A3$C>E7_X@vb28rdJiPI3>QJi3L+br7B{PF9vs#EDdUc;F<WD-8u(V)G~#%W>^BwQH}x*yx-D7d8llCG6FYs&>un_)_QZ<6`tz};f)T#KSP<YfI7ZoH4Y?}b?>(enR7H7C5S3MJqkV*o)WVU2xe<TUE{^25>qKt8`a^K|ES$5d%?mu;?wQluslTu5*7m^tzDEi8FLcudeZ!oB8SS`jRItdC9wXq4L%dO5gfaQEq*HRwoEaUy^LCdJ?f7gORI0gdYC_AQi+GI*qjn5Jmn5L%`QzyTzY(?87nu2kCmNAevx4~d9`tMn+O5&LJcYwDQ;%Sqn9m!<CcOl-R~>GiZ^>ujif@#(&~s1&Z!KX&;zQP(;h~3CpWz13OT9_-f5u3Wi<0ZP8%|HTC>;P?v;@k~{1)uM3z@!Oh|hkjyjVV&4ove^-UQw`r#kF(q6%F*ufISpXSRUn@|FN#gsG>dhO=KoFnAV@=9jv7e=N>fk+c~QmcKP$zodWMzI4cW=)}bA?2w~lH6p<Al;G*qf2-O+`a$U0jDcYwVqYzihH^`z<BXu=Z>u*GHrn(_sp=RtLcbGDxkTqB;4}*3-8d%ykxAB^QAxn2r}V#v_S7ysaWpb*)nrlmS$BAsOAC58M77-#3Ae#KUZugR2nF?i7k0wGsv*Rh<Ng0|hvW?50k6p9{Zppd6>D>4fH!SXpIgJ#Wb`GiE+0kY3}PEk=b%?iKp%TH600ClmJu{5#-xPL>n%w8jC}-wCSu}n{7I$O8o`(3Jde`06RJfoQhzrmbJJ-f7x1UZ=Swhb+Y$KJAWQLZe3Y%Rk_|_Fhjnn%<9Mgfu}ohE2sEXkhB{OGFNhu8y#1@^<EYhXc(_k|>5vchn8B|YhVE9|)e|J3!m!rP>N(i;Q<PPV*i<_$ovZkqs%%3Ee5BP##Kf71M-XvTH5$zkZqa9FRFyeWLd8^Mq5vGb5;FlQ(P3ti_-Av4LjyD7JC@whagLjMU{tSJ2mF;n`=)0=c@^)bA5Rz{S(>mx-+u}+6>;sJCM3;?({p(<=AU5G2!XZe|4RYo)RRgM;SfP%VqCC+YnmqAnlX4q)Lc;mcg7SFhHR7V5_>}X;vFFMJ-+zsAcX$5IiN^RBe#t{zJkLak}miV;ia(mx@CL^k$9rX;+lMnTr(BaO?u-yg1s*Edk`eVSsGxEN+e1I5dL(|S%?D_?jFb^*@@Wvwh>IciQ&Q)3b8x0uowvj6hzAUr9n?XbnB8Oh^dPx$YJO5{1Kuc`_Nf-p&*HrA#xyVL>0N?2szJB(e-)vCOiTy4_m6Jww<<^?6pZPH7@duV}#fvzRl51w>RA#YU$Es!bp-^?E}U|z0ceyHg=#S@r!jTmgH=r&mfp?G?!4-ebvi|qqG%3H{H#RSx&ZhBZ6GGx#fYnoQy7Nwt@b-qRA5+7*Pwa-Pk6j`sMJ6&7V~I((1|vjm)rqGCCw#_Xco8X{vn0(ezl@_hA>horqR%fK-gNc6Y`)yeokO7n*`{Nae1*0Qo7q(aV&v1GW&$Q1(EzGs5X$9;p7B$`NC-DG@h~-g9=N&-DBfrLs?A?WF5x>j*joQu~WanCLsXk(II1Cf62RmS*&3ev*5`?Ur~iU4XXZ;|g@>3OGOe8yybRNkC?wP$_}=)GG?;JKr39O-RTlL$9RG+qHQAn(aPsF=fg>YKWJJh93RkS_dlSBlqV<&MoD(uwGXE?}g|yfAUB0VpMyr;oL+8eEIxqe(Z1qRFSZCtLciO2cU@{8Y!j7!?e77`)ozX>{K@_&jf3-7Zsq1vhB9CnjLTh%?R1ZcAVgdZoE|#l{~7%*@kVyNBFF`4G1vWIoXpkS_|AG@}fX4%qxJT)j%!XK92#_7O070CPfd`JDqdqXS`@9w9e<=x-&8%I#?b44h1Pi;gzwmlh}+uN&S@tku*pI*p=yN>e4=n;xIIXL`rRs;{nu-Jv#hffDj0Cb}B3z&iS}7DYHHZk=LTO`)CDdkd{oKG??(`*VK_#Ya(p}%z5WN?@Ci31AUch3kWeHCRNJr_Q|*hnmJ~FoSkP_-Dlr@iqnFd(=ClyHrn5qY)e^w@gt)(vs)*^Q<?Sse-yQ(7OGn4gLDo2lGO9_&xIqM97HSYxqz6$*<1%54YGp6)HYOXbn_^&pnFhZ9Q4BclV4XtMO_f5E`~(lQ7@^Xk#;d8YA^C#^AGbd8$nMGeq!LUCX>H!GpXQQh!!J&qt9*t=;8R;)6M}-3~jU+Y9aKAhX!78EVAKjT(w&+UI0@>(ZKIdR@~g7aMMS}2Wui$oW(n%As9BnGyql#S%`t}%}5gh#HG;Bc0xXgto9jlN<5}9%Kv0g8+Z{{(Ezecm8$1XoOY)%ojlScAaHfmY$IWJD{4(a-7RqR-c?YI-Aih$J!wF_%@8DnQ0Fu^m!-E-5lm&C1R!=feSFpzf3Q=6u#Z>_d%JfVT3yIrBtyg4QdppVE<!^)*y*EV%G7N;@f1mqc4n1=`a^gA7~(U14K?Y3ZQ~0&68^{3ZFCz#;-x!S#N5rrc|Cp&vhuCA82^x^PVF?{DwuO(DD@U_-9-@B$P80dgFuN7>|j2T{KWNw**r>Q73z&X8RsQSC`@aPB&@=_ZO@?>$eN~nBx;Os722DB(2S#b2^DSR4C9BE_gf|l2wO4YF_=CQod@5hew<`C_=zI1qx7&G*5&oRSIoSB)<6A*raL?Ojk8f}3}Zgy_T*Mb0h)q@;*Y*X2EO-aBl>m#lbwt$FJ}2w#y6tw8{;^Rai^-tEBw~LV0c#{AcB3Bo49z}hlO9rDCMwYlK?OSlk2Abz$yJVUimS|zTCuI!9Pr69$^awK|Uvs-^n*{gHX;4O6Z{6K2M}}FlZ>_#<S0ZPcm4MuHyNMdHY4!B>+xne<&9U``VTVGq8w~cs~q@kE}UoL9yt<<-IOZn6*kwIg`&m`4;(v?-$kxt}MVp0^`<EhLmQk1shjAk!Bj(L&U0D=8I+?Kb%i7c-Be_BuR?!3MKnq*uxjB5y*vl{{e9@^DDad95J5%8h`(fiqS=XCBvINLuLJBS`}gf)X;D$Fu1C6K<iB~+Q$ZCq6tFnk1Rvrn`$+qEEBvee~N6qRMS$N0QrA;(v<Lb+Y5=$z5|8_8tcU>#uhPE&XxNtaDKEV5#HN}bD5_Q?Ee%Om2#M*DhV^aJPIN7!v2Q60~ip)6=xcnyMwuwliP_ZqYaa%Pb7q(m=N>N<Uy8P#SI(%c`f;+eQRbk95*p2gI0>*UP1~2*t`$M>&~R%=Y@{Kj;8bs@E{M67_!q=x?QxFJ6qhyn7P}k>tz~E*kKM}wczMQFapx7SvhPhVI;SWbtTdrtw#aGxKEFZ8v&e28t(FR49xveot2S+dCz2EHm{e2<t$cAM}BZ_6SZR(btRHOpG6#WMuy^-D?`W~cStOlnWslv6hilpmfP^hE&#ez1NZiX`69^_z%P}mXORA0!bg%u=)!=|z7KHe%It6^kUEjLC|KB+YR>_-tIH5J(!n-a5wKT|{{Rt@RAQHNLURmUvI3sdcSIT>t$Vdv!!?glXgfP|>*U(zg-NiZPnOzFk&u{GIY`Q8oje<`TRCBkt!bYA_^&QJ(xt_lg&odM$Qh!Zn%qmveu+6p%|FiH0sf8*;d)bVndfK^nv{*j81QRrU5Kf)Dsfii1VF$bySzv%?9?(KX0tUq8K7TMl-GA1K7PsON5A<9j9`Lk`JncapS@z#r8Rr7oq-x{_APF%!7SEuU8+Zk+g(!ZBirv*Zzk7j27fTk2x78n`SXjtT7id=S>Eihz;ZB#+83zqSgmlBhhZZ-eZQlyEWM#=eiF9K3<LvUgQaX28Z$F{7zsnIUUR;pma#ZY%3e*;#G-XeRZ3`OuKG*bW(ZhEw-X+O$xS#6$ewPAqSG9;@ZfJ;jhlk@Z2WWECV#9AL~}CfB`OG7<t4Yp6(fJ22?!0o)<Y)OI;<;gW3-9G^12CG?c{wOLLhs1*K#FDV1`dw!TzWGw=gQ<boL#TJ*Cg2Jn%}JxurmTz8MfCsGlQnl8}6AvoDyMd=GfUVcN^LtI?AbMOYRDigrXJabtQlxO2bCeGoJ{jqKNBT-cct1Hy^PwGazv?>QX8H6yiz`!wJ=r%n;n2lnM|)NdJgK8uIm2s+1&m6TRZT8fupAz;Y-p(us>r0T81qA3ayV?yMC2FrPl4RUF`ARV~Qz%6{9mBKKQ>+43sv}V|}Y7L>(7);B85|*uOtjsoU_+($}z}YPs$taQM-opU{Tk=A&Dy7oRhR8eaD`?YRno@qeeHJUc&;Y$LVEYQ(T9=rU^{+Jg#gK1@>7=&=KHGjIx`fq2z^MmLLg760I|exg5RXPWN#}tM8&K~ThG5s!=<xhcyO49#XqY-ZdY$P_3*+Vvl#!lW;w~zpJFm{XeIPp&aC1`gDPFZt>~@SX93@|5rKR`dhIl9$PiYDDe&U4;{z?5MBCuYH0(|M(X|u?z{wXLuNT^Qy@5M#G)~x>c;aDmxF!vbQaI<VnjEu%b09vE1W?L&B^|f-!=D~eJyy08BKd4{5K^GQCL1yh6$RN@|h@%ypbui5CPLOZfNvWow46QkRo_L1mFYdr&osdu}@T@~j&|6p;G1~_n-d?aQ?Rc|yjm?%A?2^LPnPAjHCyI*jBVsiPmQBiX?2A$tlLOF(1_glcrvl&KLnm5zU2hctCljDNQ;HQ|_|0&Gm!R%>O=>0Kx7wZ;HG6iYc8B4;10CcCDe-Qc`-D{*@W90jka|ork7bNA7}-aDTWgc&RKW3o-WSR_;$$YNASm=lRg6zdtR~e!7)&`KK_z52KN1)zk{kJHE&4mAyrGl~3tM>KXK`bIm+EBo9o`KhztVYgYa*R~jTeKPk{?<Oo(vVHoh`PQ1v^-}#sjE73YAPx8S`Cg;s3CEwkhSHQ-peZ^Ji3DL#jQVug`6v8ZyZlu5sWb(>&&HiIL$IAW;^`rS^Sm_TY^Q*Ue)SxjJB518+h+E+#&F;#28&ibAK%LxArT4+sRvazJ>jHkQqclK34kgwe$zw|^;a=KBa4BUNkY(74?Y3E#h<Y25FKraB}h3zr>1w1kbxh)gu0Qa)-nM?D#Ue&DQ5mf-2D%c)N@8{K4u(z9OA{ZF^^@chqSDK7!i=;Hhi+Z_^sKL=-d)6oK?s^((_P*4)OeBdi`!0dy4;7~ZZMXxr%0O1(x1A2B$!wCcub(2F_Ka*a^hmw6d65~<tA;Q1obMJ=-yd(K^q|?`1N2Yl1;&1+RG6LW!(wkPYhp&l&!$q->w)@UMwAP+u8sQ9(SP4J@Ri`5GlSJVEZkVb(;(2%@(R)(cJ+zt}*IQfcl<4?5cF{a$0=I;?HDOER%!cXA_=o($JFsUiwYH+UvAv1%<5H)_`(ABeb>-OVDg^pj!p*3j;i+E-UE~R$Xd6Qt?^PBcxsD@)T-UYFe3=OOLn#HTa1lB(fB$pg9YDCrcXupndn}^5XlME!t0y9|T9APQ5W>;WBSH%62flQHa|<I~Tnz?*1UF7h7rBOgy_&_v?E7b#^t(G|TwG)f-g^xXHV%?TcUfs@yr0}qy8Cr<2>3m`*bK_r=lIyVnMBt(iQpjn8bLs?$?Qu*Q@I0ZJCH8;i5xefC=)+#WT$YBH$5OgUn(|uyF>E*Fe+%VmBhieT3sV%#>n+oHM*`hNbBYYhgtVPb|L((k8O&ckxNm3q>&FTTU4-j@M0G*Y%g%q$JWpFhDrB=`@h5xVZU!_IC$t0sz)Ybks1;$%1=#cIU0D^*+nIn=6t?7jCm0MQxf>~Uej+<G1?Z3NBdpjggWNrfR%O5?xz_i+uXK92GgG*=<r>>fdZ8zZv+@S;p?o3U`wa`bR2@ZuJI|K6Z)Q+x0CkakD__Quz~7eV&mu8YXJ%<=YwG8LZ_rp3T-x8)hz2G`?Ru5!71s5(YcqH>ye3|m`rkqbBb9Pyc8^~0G4QLC{S<G0Z61VJUdf2JU*DjH#4rNuq5LTf_iAnEv1x+JVgHY)Xl{1Yj6Nx09yc=KiaQ%S7mCYiL@6z?IO<{h-7av_J0hJ$)JgZ280EMTdQJ%8VRa2vO`9SNx@B2a~_zb)m(t~c}$=&len;j8bg-3ut`KEA+jWEA%l}N6a<rJVKIW93BnXe8UvB6#u{sy<zW$VBrAiF@U;S#O=`dU+>}&OnVGD}dwkL^%RTAgI?nDp@uuFX^mIJ3rGLMjXqd29Ri!$2c9S3FHZ;AXeR1`j%||@UC@f?f8jHXr2n9q?L?z-75`vm11H;jLbP%*E=4R_PqH@dXO1U51#J8wY6-4hh)03WDO>O-dGyN>5YGF)2&5D7z{L-zsSDE;VtuS|6@tvadR9=-cRZ>3OPTAkJOH6dG-FAshQQ6v;zOaS!60e!L6Yas_xm9W2l)wJ@9`$`+v(s%;U8SyLDHGqg?F#Q)ljb#l?M|%A*_!w(MJXy>E4=R>qEDIITJc%N@WoQe#Cd6XHJ@&`jbFU(o#U%s=ZLC?r!u=$T|HlUQit8R^UP{VYBdIfupx5!Bre5eNQhw(0})~nQ3690AtEFrA~l?J)A$T)?;MXNTOYkWdXh%Z#?g~THfj3m((9@y`nu#Ayu{hF;GUbRMh7+T@;UE@V$=RZpbdhV_+Fa=S)=ezPo6LsMG(<|6Bk82);LVbEePDl(lQ#dq!VIOW;aT>AUj5R!j$pOV?H5L+`8otM_)kKV*NwxRX=t)Mi0fDuH-C21B3?jMZ>?U=SoFexdYlL%J99mcJ{s${Db8HUOzaD&1A-gKwYp~5pfIM*F?5lFOIVXr)fBJ7e=W^t3nhuAyAafB2@4N5+XEW;2ixHP}1O8dw9Cg@Ad8G&{4`xFd@ln-=I=di)2e*u<E=bYd}*)+dv0GmGt<qo1;OsOHtfw-7Rm<f@Is-vd4F%9?}lsKxMjD?gAWWwdd#PcFmUy$QI?~K$)Bi<U#~!AbAz46x0cxcd{Hvcy|}Bx`u%USl?zjilMBYuHE{q(+?`Dq}wtW7X?@xtKf&<tXly9DuhiWh+sz-MXuZUy!(@xTSnePA=#=4-`7X1)uL#+QMYew4ih~k@VY}BHLNoUXqURE2R9}=PzWUXgJXORR;_wdS{EpVo)v9f){kjo>{AEvb24=tc7*vwIM0nm){AkVWd61nz01!LP*TBg)MnZ`kM%P`YcV%hVOde^q`x$TxXIiO&8oXk{4gci1oCgNsy3{Vq@zP%P|4^`kp$rA+5Cem379rz?Np`iu*%1X?X7sAu4{C1ZTa!yL`mwDtv)p>j18u=o{eSw$d!F(V2vw-HY#>!eyMqi6}Wn^yN*u--M&wwm<at)wC^iNBpXrrq*UX+0=a<$F};dURmF>Y%`1PvEzmKD(EngwBu{aXi5p#sodQOE*pd=rFVUj@VD)3!C^>Za3_{iS5nyCD_j77$Uqsb<7oISr2*cTA&qBJTxiXH_y&Q8kY}jT-evsfppStu75v+q*RUcMGUGjGHETe#Iah*_6Eb{+QO`q|rJ3|Lk^-^~fVSfdWA|N0=RJH;~hUDr}AqW>aY9E^r5!%gAb$`{Jv=9k19}}u6mvg;kXu$Q4uq^3Kid^h3a}eL9c3?=Zxm{&o5*3>p{!p~xA}l9}sRPIm2Pexy8!y^3CqekCSFqSzE+d~P_5wcbk@FDcBjd=4luwU=Tu7JmK*oE&OEAN+muAFm{}M1v1%K@h#Do;!mx|Geaf*j0U(LpskzjJ0PjwryUw{y&EqjsP!JUYP&SV?%?s&k=UkG#7UXT6(w8tmhvRYg;m{K)g*JmXCF`d3m<mM-&>XBb_{=!9U2q$^CIoYiQ3;<n_(5+`y2)Ei?Y5WZ1Wc34+Rb&M~_H0V;Wim-{i5Y^==rx2)s|V_S;RSqFs}Tp^a8AMr94n<_A=OLfV6|PH4hXlEZZ4h3!bNHP)Kzay(vgr0Knb40Jd{M6mwGfPH$bD|{sGDoFkc}a`68+3BJQ)BGKEpw@|AL+yYqY<PBUBBhEDzuf6x>O14U16=w$!l`Gy=~Z&xW-=tBbGmKe)ck-zOXKg7Ih=x`}P6?_>ptKws})ApG|lUj@&GG`DJ#+zY*kad&==E&=rEUbYmBA`GfBck)+#dFL;MP79F-kAaeoDDE!JiUuP0J;?-^MuCUngj(f;<PTeYYey+^Z={{@Xk1~E`zbY(oEBd%%^E9Z<F`oCH*){w%}gV4B^kboFX>m_oAE5-PPKZt!6wXinz*T?s*UUD-`HfRweh5JHE3=cp$~XX8cVYh&JA~4ydO2!y9u<8M=)x4CjGejyXtiH}`sJ*gQw{o$SYow;j$|_Ysq9$6F-lz(NMo)twCl(@aoM)0&fK;U`hp0(XCfp$}Fl31DX517lZIhQUlak;OCHIahM%#LNt1EfM?UIWk7(CCY`K=w+wkDli1C|B|`U9}wUj0d<L(8J%05Qksz6=2fy%#J~yK)Vu6Ql~jCPq_iO%Ow6azhr9@`C6m#u0Pus2M8>XI`qgirdFL#KLVM<c*d&NwVM+z1M^u>eUFeXlL1}3|raID%cvmk^W#EgV+DZPC5gPNKX9Uw#(!t*rZD~8M5QSkQ6GxWse+VDjP7<P~VypvJ$lCJ=&YgVd+lD68{bFId(C1TOy|qa0lAn$D^o@2-A&N2h^kwsVeC_EehY4?Gjt6qgvEmKrM@MV!2?4fN751xitqfH(Y`_K+L^#@ABVi@T+#hzj6E6P}*unwQ{Iy;@HHIoL8cU0NtYO9vMftQMH%M&c-#|q@N{5#x&Jx91f&bPQd1$cZ2(!``fQbnG1AHoHdVI1^L(b3UD$g2rmQOXK%ns$M=|>`ps1+7t=wC$|DH4-3St(eUeC-YyaBs6rb7Trh!v)vCrunxO4=b8pTNv+^8WB_-_3!cpJ#z4l$WFu?{g29wYr=cl8o#>&HCSAv>~(*;S3EM2Zl&blo@c^ad<jsLjK~<GbtglT3l>F3;(q}<BnTC5MoidEW}PEpzPa=6*H!3-*P(N1yin*I>3|qog5luFhs3miS&8Qm_~UDl2t~5#@`?QF2XqG~VI!d#Qu;S0<z=^cHM@yu=oCh3%Ze-b%5QPIW8+k>(dj(P3CXNn|3=J8ioF>n`mYhM=WabwHT#rJLH(Hpb)hWMgD=59B65$-ZETHCsCbHQ0yQNgZXCjW%14P>^42xL@X#Ii%h`EWs;E2+4)U^gxG(a<jJvb3A-5dX+J-ouAnU5Zs3P&2+163fF3S5}64rS<tJIC*nNJ<J7(didNW<A4TXCF7ex8>}i)rhDo8y^|r!}Kg^AxKet`x7CD9?|8fkc4`@_QMhy_QixOE--E-xrF#&Ex7n?<$U8^_7i^rC7q<uFo6{FYSw7(zt>av$8?l#zDtc(I`E<7@*Lhw0dg>t~ikoDr>AZ6;{sir}<(-K>DNUZbP{pHqZNzXIYz=I7&1_-9Q}*$Tpqa(hFBv@M15B^K$?C31jP)QaAc$7p|p9^lIgnZ3{1)Z!r*qKCz`=W~z_<^CJ;m*IH<NF3=ihZz;r~<IR=O?WA-ouDPiZ4_gqmSA8G)XF8v(w%nXFQ_BU;=d9#%Z0>b|4Ypncw5IgeTIKQQ+sBEF+NE&^3rwww(`Jx_&9o<xZ!q=Cx>p*8fThI6QN3U#I@#tE;>861IdRF<j^V0k4$i~t;7UmFdynGQTQ!g{RYd(NLJ)cSnDeJ{8?DbIdjYIGN<@H{#(QMp0xp-boMJPidKTc6h9ksM=QTBJL_SoM2gMk+oIc_;?9U2M<KQch=*c9_Dq+J<;{d?Tfd4`O=!T-h`gbRY7CW%&XYrDSJ!+Q>t@rStL-VEp7@I=A53oqhOu^Had-2)r4^Ay%m<8PMpSb=};Y>}76WyL^K-PhseF{~8tQz37X(fXF%9A5|Ik>pL04t95E8)n>5E-urS4mcw+I=e!L53A9_=wbyus=w~Q+8x`iQ`Q_-Y3+5ebN{R6a)e|91Ap2k`2`@F(n?(a)HAWjw5!-h8V^r!K|3^3Jsr|`YO?wm&8fp-CI%*m^l}?(k~b~Z}NT)TK-Gn)HHN&x?POJ?aP-kdv|59wYe7K#tGOjjU3$zxn0fRkd;e!ox;N2PqCzhL=Y~ckPzM!C{~nv`c}x1PBv0#KZIIJPcC3GPxs6L2<nt>zy_c=Ky9}Rxul)ZPDe%IY^*Rnyz03VN;roFU)`kquOFShlw)n!n!|GaKotoLkP$u@`2|shxC!WwIiY4>zPC%s)OC-$p40OHzv&#d-(2_q(4u2T39)@lQnDq%0u?0n^tml7TYv)hKg8*AbT2evXCVC(JXBUl{Y(J(%t*+Z5cxJ02RUOB2s0G}k#eotafFXB5iOIey`qYURpR>$2G^~n*ze-a<o#`(OePvYWCpm0(1+eyT^!0bi<WXv?@r-}@h_&l6s`>^hFQ4xuUW8j&rVAl-+Dj7s45d@O#!c$YjsULxSjeBcU&RTgo%-l%v2h_EYDREOzK9EAk>F_P12Ldn}mr;MCxzojTTJd+BHRC;%wy^S|kG)M@O)!_(HTrd2Th$T^|@+Au#!-frr(bQ{K~RmxWs}!8p5a{O1SpL8-R#j?(HttF|_|RkqC^llU}jzGjtZ!Upcay4$ISJQpb)MZoCq{Q*+s+2+>qcX3<FG#=o;C#y`W!&*6WKg|(GcTmj6HBQXN<>8tI&azpc^gF+RevhZwgliW-dLBGqm2GSTCw4yzjG$Y0JbLx&(OchB*HfK!k?`-#vp{m6+VG6h8$biO&3{;F)gF$E0@%5IoG#BqoUx480%>c(N|3yGdp~u8qtZA-m|V~ZiA^E3W>cWFv+PXX``x~+rpLlN=hxm{h^Xm7sZ6984Bk(yqX&DbKG^ia+zQbgYwm@@ylYleemyg{{5^0uDtLV8&93#(Q(9=;b#l>1a9ON$e?1o;r;*#G2K#Lv(EA>Ym=(pWolmT4HG2qAbX9O<m87_sESvY^PR*3bI=$4y#rO+5?2ljivwG0u@4f^^4B+r}HGSJPk8puUH1Jm2ewfLGzr1PG_b;mVjXNnZ<He0<XL4B(fjwy;`a~}xQDSy#XT!3Fr||a#bT4{ir;D2FPg}O30$@!ukUE7~bg!$17qO#z>r4FvWSnBbr}d1|IyHEHiP`=8!B_&@2c6WYk(gHz^1+t~P}_D9kDtt-{=L>=Li@6$kD@7S{Q>dtujMD89kT&;Mwvdvxxavc-<jNmDm0+0TS8dL*Bum@aV4^DYokK;<iq+a51Z{0wF#sRL}$Tu-*O6Mo;#2W&w?fc)?s%Vne1y1VR-a48j^@glZM~TMw=$THoBy|NH8M|KT5U>BE}^)!Nn(d&>zV61DPkcJEP*suL)pk+E*Tj8!&+k^d(4Jy(-pLk2d%GmNOqFxOC3#w0^tBtI(qk)^N;uHZ7iiSE$A{K);y0dLkfWwsHcf{_V}?FcLBLKXGtg`g#<hTOe+ouOpycqpDCAQ7`4jfX=nwMuoMF6NEj156g%QDgtt{sSp;;eMqd$$Z3YAAq8T%0NDrN2y#O&IFD2WX!L$FnVVuxrh1)y?i5p_H;?gq+NI<^;}5)ZuK>zXJK_RGH4X|7DO)d_W%AIssvM$#R42)FpFo^M==GwZe_;aI8|x@ylEI3*rDHLQE*9%xBa`e1CZdO~O-x7W$2t{Im5puENg!DFgxNOd>M&LcI0-mchy!H;jzxZyT*8MkN_%oe!s|q0Hg%-;`HxJYPIzm5GXRQOrZ5>-n~MTQjOJPV&RqusArH+N;$K3YgMcuX8-slvv~R;{z!)L{4b|iRu_kc+2Z;md&(v$wc)Geg_ljqg=0->YEY3O;W+}LZ>q|@jmVOTt+`@h$GJW}I&8@{aRV4B95Lu#(Lb6!9)dxorWLQL$x`|nPDmcQCkZPk=w^h=s<>We3iX{*)=07-u`$MhYX~-;P!-!jk362NG`p~`9p`k;1?LzM)vAv|Yxgd-?HbPTa+^fD?%teF=VyJ!K023`e#F!aE)9v}D^1;#f&Z{gpZ$fy9xL}j_@=wiX<v5EFs&blzD-lvPh!vq#w+k=lb_=I*H&^c64GVlO{z8w~t#NzVyQ?&on2J6ws;<b|l;T5#JqcCgZBUyY_@D$=ogY>@PDFkfF11NsI?~SL4)5~a2|pc|Tx9K*osA=JuJ-Bl13fp`6rEKT=<4(UCeU|eMxQ$*0UU(N^#K;|6yLE7;4|vlG{}|Ol+o~sT{4`G71e^fHEL^h41KaVa-Y6gaOTM-bE8Yt0cQAasBXqF;p@uRpTmF^xE+jlfFIiicWUHumbIn3fwezq39CitU1K23ySo2(9#>G5&`(_uV}P)!_X{P8h)ln$=uF}!iGy62>v?+Mn_Y`{4ernbSF{Jt&pP6TvTo^`r-yL6$J6dhcK6taz;*TJz8Xzb7XesO|63pJs<}JQz#>^?aVGbx8e0o)_=(`!TAnVpl3=53Iq;gS;tI#?kn`6as33H4_L52mBu?L@bH=$nZu&`XM>tpqcU$F^usXU@)*n{Xh;3scIgFKd$4?U$9v#azltuX>Q$ucetb+&OLru!kn93^CNs(iv|GFLql0ZD1S9lw$F*f`n^~|?`Yw(>v!uJC|VV-b5QXIzAjc;6=S+^hY;Z<XcUpq<&w!2Bgh0~ceHd;7GaCN17A!aw;Rs`sZVb*QXFNAkqc<5;>EkO1%RDL<K%BofY(pRd^vq>W1tP@d=rQH!b5xJG(3b0K1JBX=`U2I5+qG)#*gF5OFa8@1|5J&)arG*rK)f{U8Hcik)Y|Vr)U?di60kfA{B~5g7_Pp-77TM(Rz<+eE77N3j5EdT!@jzsB<|Vpnr4KBhk0|INO~)pU4o=>0r&gSS;d6(|s_G0k7Nahqh}t8o$#eK*XL^dVP7j0iX5b2FRSBR>vJz72YWx6z4{ov@V3u>N<6V9`M_Lv8Ul|ZP4ozu&zfQ6z_~DlgQ81|49a-VCb76KX6oR8pNizBh_hAarzbTE$q5IQJs#9&6yaR0${@+bY053|~4*);R6w=T~*^;<cj|5Di09L(#8(>S4Hn1&X`}3X22td2?=E_Ywr6<#4f*=kKdH{0(Z~*sP{&*|$bP@odSqiJFXJEd8f`kT?5!0xya#iNOyP^?yjVcG5m^p(g<2KwOqvSCAym7I0#{XeOH(h^Xc@Q2orZr5aq5WPTxl*j?4rmxBRN)H>3|zdiDtJ6&b5uLsJ99=O*Jfu(1&eO|2>pIl>78V1TElQdL-b6=*c-&fu|q>Imp#F`v)9n<uk}Z{?p9G0bZr;<9GTKH&qP>Iwkh^}!i6SStx$O3H+<>Ir!LDub0b5&VF@G2SE;C0PtY8#s1S7F6<IoVXQCB(ro)jr{uSO-y@W%awygASHkCF_N#WhfhRM@YyN{X1%sAb?852);wCmYrJayFbGwr#2j^nkg>$kg!D2dFFy^6KBNFqu$@?L*4R%DhZThHrcMV^ibr|uP=jP<9LQ;v}8U_90d(|<!{hLf<KC=thBB>s$Cturg;MTX)jT6I#kO)HM+k?+<bAczA3<iUdkcPp}}fP@4LfPldO0tN^a7&0B5!iQm)sX98%f2<l#L4qYTu;{T|7QZCaSBaus-1k)_95=lTH7uZBhCbC(R0&=OL7PrwhV?FXnY0L}Mw2PJz(5*^(N8=|`l@2p4APtYEURh9N~zK!Lw6&O*(t2kg<2O;%mIhqsPnpOCaIGSgTfFD3ZV+4p`c`$#Ac-Sa}a{kxD+0Q%5W4zBM65e2!e13A&_B+Fk*;83Ar!^p>1=t5R+M49*>IM8-uEDo2)zVY|Ed98Y0k{yf$_D(H6(T#ceB&qR83;ea3v0%IC1bA6n5MWzj(7M?@ZC2Ik4-Km%Q<pbrcc+1V>9e?W@8&JtTMCBCs>+y1?JHMgdqm^O=p$)hY!uvlE4M1fa7#JuU>v-Ec|002j%7%#mJy7B_utDu71-s~f4*j_8IhBsW5aeS=}8?ARa$YmCnGjqk0S~(g~be>EqT@BjV_IUsh5}l*jmV+yLU6V5^=N###ZqqEtfiL4B*(oamtRg6`qG7vAp5)(m3|1bYZe8=|{Pi;w0Y)O5Y+hGoVb}g`Tu79K<C|7B{Wy1PBNvWrkDy@Sv7;g8Ms`{`bjHg@?$)qDp?*N@nR%{fY`Nc)r5-t9pu^YR{R%Mwv8>CIA47u@#3J79x$oHK$vG$R1p;(+Y7Q{4YCU1In`8X|2S+58UqhBXC#IRCR;yW?5gg2E`k_2NCm*dNr3|~W^+jSMpf&xf)Gb>&mOV}Cv0DhrU}z~x&2q^?=niLCLU$|S*LeRWmcAVO%?G0Q{n)<XI64ba&!(-xrw%Y@w;fq!*6I=(ay0flcDc%J*@tJ#2sx+rmZvnjVno)5aZo-X`<9bC3H|7`{WFGhKf$UDlu-)$ks2aNr{5rovrHFBDBFVn!2tMe8dPj|4{iwsdq*Ws)Y2+M(Yc8);v8(73@YZ?<mV-Sz`3T{GQTKOmd~!QH!O5B_*Y((?Puyt<(pxLiF{vz68#4?-IZQhX8K8TtP1bURkyw>uR!W*9DK<7gdr>kr^p?SMkl8c(*&7-sCks<%jDMXdKnY}SUnDhOcs2j1Qc%Q7}_W+%l2iacX#SgSu1gyHxUDlK$Lm`%Tc9LJfwINB2H{`qYn(Lrewo)xd>L`jLtFTgV4D8UGne2R^BrE-Y}>=<dYPHNF>{3H`j#~f+HKlSV$UxdAUf!>od%p-phE$4QR?sb}LwaV%DvsBEs~&+K&~zR^a86C%6$O{Nqv~Dqd>D!C2&##rEeU?zMT#v?d7a|M14j>^^%DZ`$zo_$M0!u<bhI7LR*6LgN%ThYAqa11Je$7L3ODyeSBYc|~{)i3=zCO~_<>7>|>P8%SBi5cz+{B`hnQt2j8se*C4)M6219>{LKDi|rCVL?r?TBZjz1nBpZI*F7Wo3o}odBZ@lm!!<MN(*~r{2VumqB<8nn*fBBtU~1JnaoF>5`6H~TLjV{R6X7CU#_1=0b#dATL~)*Yu2D65*fuu5bE7<Wn*33*-=vLaY}+GqlI-8Anw~-%&GG^xHlj5U@sP_edS6{|Rez!=N--8vGeFfYq&n6z<ts#q;xiW|yo&J|H$iE+LBzb%|KeA9>QG1433#Ctw>vHnUE-H{z8>$WHlM_#4cDtMg=977k1gjKB4rD>Ml<@xfXw9UcX?Or3fPtvhJgjis%+>b=9yLi=JFNnH6JlaO(;u>SUMc`kj>kSg1YrkFiq^40b!b#20HhNSiw@f$QQb0Ox$A{o$rb!56!-m4iW&ojF2y&zUg*;t|>7HSH9C1AQ5BrFFyJLi>NdVY80mxtBv42an-D^%poQ?t7)x5Y%8k2QtRApM`RUVp%l3khwAXF)nf1*Ac2CUenab=_+216&-7!q_Z)G^pSoGr4{zh`ya?!cT2hUozKIEB9t3$WNTS9oY0={j4_=v`ILx@mb+S(UMHh0PUg9Q5CFiJt7#JKVlnzq-3v*LjP3@fCW=;(8WyK39szt2F7Zu414%<}XzRJ+b&q$UcFmEjMCppP=)!$C;+q^DI>^i1D#$LfoFMGVDwId*5VxOcyZ_hECR_>!Jx@H_ubOy9@$>f~L%}e9px&Efo=&H^H@;Q1cfOtL8jqQ14ZzS2Xr%L%|UQ*p_K&Ev4BpPpvt1UQ|ASk;J?bhuc<qR3>GSRZKdPoBWKcYeK@);?SAGRP+6H=29ABb~upE#TPHV3^HMG29%O0Z$IV7*7Nt+8i)1T$=RLQ8Dby*AsHM=Klu;PW*c<zz5+DmnD6I&BXfxX#<fi88p2LJLVyHrtuBMG+JIAsdM&OVgrZ#HD8rZG&K$tS6${v%WU68th_%Bbran*d=2?$y~q~4)inXf{J)dX}1*{OV9z+x-*W<hUtZlWwuIJ%)%DbsS31^xrR#SbjCVBEO7Q1k{`psGysWhU$MKyLN5Arp~IuAe*6GC7lN*79b2Pk>S&u0fVVv>cy(j%7g)>@;W>N@FZZh|ctyjavkwa2tYRa0^JPfwld%=ml?B4OHBVz%8ppZ0g1}ie4_0s;%na1qZ*W=>!1K2kKvfCvA<PhS2?#QMLi&R&fx%56G!kqMmh4*yC4=+gLL~>&8pcI5&=R{yp=3#Bix=_(QSrP-qjPM#9aJIiYc=UYUQmTR^NtB>R`JYus|o5J7Bmdd10$k}y31c(>Zeju-wCzqcwB(6N<`hKj9^*Gl2B%mNKWhJn}wuMs|@j~x#K9Ao57Lp%Q>Cs9s=gH-$)bQ*)lC0YXkEa8$8{A%jd%5JH)esgeV5I4(+*UbEDb|u(6NOQ#zMNVh78hu$%w@j7rQHfiW3v4kSEmyw2KAy3C+XmmRPdQj$VWO^rkANMM2A2koc%%3#i;ZYJm!RYJ63R4@@Q{nqUfAY_dh_lH#tzH|jv^z!}JHI#~GQ&PHgVn|1?p^-lccV}W7r;XkX9Y#f6yW#r+ZjXE7fD~N*d-})(L67j<fvM6gm%MC?#i=97Y#kbn7ItUt78X;6M`>+cK*G5gK2d?4Z7#PAwEf<$kG|#`sRjeLtBo?j_}d_t|7P7Bd(FesOgf%Ihx}`CQ)(F$JY5U!%U>#x)@|95rwJtQz^g6T+Z!E;S8*J#kQaht0Wd11jv|V8bY4VmPU5Zmhgh2cK%`h1yRJ%0=TJvEx`4|iP%ev>Te8}=BQt>Y1T>4gv`24!&4BLGHr|RkS;)dtQ+QruS-!8OUb#VI?XoFJqsSii4HBIugUln`KNpn=kBOL<sMZnyPmtY$s4o0T-x4!L99+G7;l|Mx&43Wcl2%p6&hnBI;3RWX^C$P71P=Ek%<*u80mPMZ{_UfF=>O31s@wHVu$eF|GVKQWgCZFTPF?%Ua_6qqWud*Ks3kNL7bVswaH2K~sm~zVXIVzZIw`uJO+p7BKt5iu6LU82$)4-mnXb({RyT2G7NoNgjrx<U6L!K_*co-KqWUQ~QA5k`f(ZNo0XNBIXEuG$*O?ZvH8a+9pwcQMtA5*M#em}(RNoF3M5TMSVEC>i)vR9(mgkp^b8wx8-Z(OHh<UQZnBNRrIkdX>oo3f>Mn1dt5pc`Yhaa;)fI9=ufl9*06mjrh@qtNHuqS&R7x|kzlC8rP$|6zN1nmgoB_x$$uf~lpA4`fWX#jznR#Q4G3vDCDQ<6dGsyUj3p=AccL3}2;1lluxE&1gvoWBoO73rmL>-t_fCdzfvL-|Frt}A~DN8^AE`7k>{S`ly+4OHq{PVv=WOlA)^O||!*yx1|Au+_%hkUZp0c^h`fG^N9$`v2PA@Sl1aEK78orm_Twl(8~8H5lS)emiszduU7h(H9j|q=)h%$*5b`9%{Rx&;RqPjqK6e@6g2P2y*K=j!h-|hp0|jP?8E`zmxgseo2^RL8uMCtUrR-q9=9BL_B4NjJT>2MGn$~z-Pi(kYG`&BKEp4`LWar_eC{bOgLuRqLD&UVxJAE(Cb`>^k4{eGM<bIi0nB$zBGqQ+_~{^;E|#v`ncun_72LjFx9lNYlxqi05|0ZxdZyc;{Z~9Y)7ZG4?v@v7)%0Nb5ziuCZY39Q~On2c58og)ur{9$8UyjjBl!<Xb^PHb~DCv<RuOM$HI>TC(~lA)>hAyP4$%xRWlQNsOEc~5!b*Sm4t_7i?ms{1Sx`DP&WPlTz<!+^7;YzKt|YzJHks&8AhhV`*G>NBpW0QVqN%V9a?}W*l9)=w+n~v@3bE9t^n{;WH#5<L+48`K_X?o|H-qv=FK{@T)ADqc$*0c!YrSt`s9YnfET3#`x<o!yT--+sPm5{o;PfM<+pL+0Tp`Xm1$?dYgwu~{0u|zZwr2CJY3I?6T_-=#RI>MS1owLx)WnTV2}<r7b@eb^{Jec7};N`?DlS#8qB(j(PCK`r~|^3o`TS=9YU5We!~rTXuXnUAkwwtM-4oIS*G>Uyca3GtS6DV*Y+fdc~#Yptf7qmpSAd|VZo04@@cgq%2_wEO>Afdx6qKw&@$H(m&n((I#_CLP2<QDHREE3o}{vl37izs)a}>3V)Zxht;dp&F`3ZD9fu7VZSh?(SSA9fHC*8Mdf-yc@YH59&#YkEAW#`l_0$j!9GiA0L$`#)-cC5|lH1WBj#3)zGv6Uibs)&<5n6|T%zE{G5BIO8l9MeFR@i3y4Q`SfxkNm3fPgH!B;co-)C6Dn@fz6%Fpi@+ZH==-qvS}jBY`P7&RwbhIGhUaEH7REYE4eZ>Os7}HC!afMfjrSE_B{J8I28!s$+tO5OFqilOJr1igHqUaqaP^AHY;`IDRFZrWxl5ooiBaF$F3b(;{mSSPes%(LQi(B3(ubk`bDJN?n1`U>Q3veCbpb*wi5cm&G)T@}K)+yn2F7T&!ltkEExL=(#^hMM+|*6j%UQjq1&dl;zDXA8G{baVOv0AgDyqQ2kb{U~L$~Qld^1)~V-1VF0%5y{FIpTu>8O?bW+daQDSJ9cWh;yvGGj0h9V31>r_2$^|ZyZ!@yn0D3*s|CW7H1K>KLnJ9RmSwS>%7<scLQ<AT*lD{;pS7HO&ud{T@yo_7!fG*gjoJ~xiC#X*G8#cbnykSrHrMbXyASNw+lH$o6K+DNxWefLgC4%A13GZ+pL&2M5gowsKIG2$YfoTavFe7D*Kv@L&@Jw14h-oY3$n;swW-kb6*p-k4yqYJl`Ntbg<8E>_{<|s91LE8TpogKiXulUxd-MVy7QX=;EG$CY1%0ysKd|KA^amH7A363b79N111^9P_+Dc%GL4tlQq9q%d2(KqN9$zqr9y^R~ESI%w=uKi)QDe}6Ax`yAyAIf%3NQA~8yl#=PSH_-QTc=&vvOLVasljI=leVnZxZ#{EpXTrbb5s*{_IBqMrH$)Y@7oq+cqwUA<iMWq*&nHLH?u1a>czbd`;sb3Z5~(+hij3rQna<Z4~OeTgHbaFYNF4udRbX8tRtmBv>lh@EHLII81Dyq-#^{5d)>&0#Gg?RJ_K1&{)u&Z^WTKrZsOXv;g4F!R7PdYAr`7<Nk`Dv{ixudHJymv)k1;Kj~m3TpQu1AOKD-b+$5V6C%3ElD24lSb7XlqNqJq#zFj8Sa2g%pUgEL(y>%*Y*k$#Vl*P*irb<x|F)`&nZhz~X}CN0c4En*WrHQMLc?`vJncd6FJIn}gP^${%>BY&J7>eZnrUcTRCnJ+q}}`IX^|X|(?GY3w`x7|P_n4-L~2fzemgq^di${u7GfB#Nr{DXr7z;cdVokmx7PxSnG{+s;2b08;39Xm)(j^SIy2Fn=+TWj{>TP6`>Hmn%tQMqe7t>&LHu4YB4k!L#%y-E0=(%qP=)BqlCqY7U<7{VWzHp`y{w)J$JUc{C#INX9mLz{O+voL6?^i{T5Tey1U~<GhzI^EIf8%mP~D6A#C(aNmjn<(`ZM{L#1jP?ia!i=;9@pvaD%@7MH72lTqnIV5ItV-x?M#%sgl94O2xCDZu;x#hl^Izgx{3cyNdw;yR5~A1Y@;;7oRP0%D0&fp~r^^v^{#mA#e<P3>;thud51jTgTWqa>PBEC9h|an-@(Gk0t7}04WQX3?l#xGV*IiPbhU}D-nRFK!lS=|3R*E0;aLS2NU3GZ+^M;vP!v3%m%=;G+gYA;gl?-*P<X#gHx1|8fmRKM%U=bE;3c`p=_rUZ!YZ%0O$%ZAY^21Z)7eqEHo@MTO%SaV_|S&Y&kG6DQ_rm;4usVK?rdOLWT$tV^Dipm{)#fK*a+02$gz)Dd7kL-e#VJv<9DDKq8`P%>5n9B;eM6cRcm&;Jn?8-T4U9&VnxIZEM}J=po*dH9yA1bwpN2MB5`j0{pd2DQcu*V@GC;7F(94E*u5*K09V>8Gi<AK?g*-&%^lwNB1e^EMmG3G)yPiZ2Tx*kPB^N&0{$&1LK4f^Xa;9!2Qz)EH}4(uC*qXwMy1j)W@H%tysKR<~%&wchRf|;52zl#>#8WVmUtui5ti17v}JjuqNfimo*G`>q+fHzq+Qb*ZldDoEjQyiz^g7L8=c@D}!=wm$n4+nlOa0g>-mk^IupE^g)O5e%j7NwA2=kso;;NW-PzK7-+1P(RzDYc#%;AmePLvfiX94n;S>uA_luk(N)U0B^AYbM}7>oZTi15R@v<~dn?_3l+B$*lbF(U{L56xwHtFv-2ngq",567242),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
for _,q in ipairs({{"Airport",20230},{"Copter",47618},{"Guards",16821},{"Convoy",11461},{"Atlas",25206},{"Heist",44655},{"Showroom",20155},{"Yard",14136},{"Market",33938},{"Gang",35085},{"Perks",14578},{"Aurora",9288},{"Winter",15044},{"Armour",7314},{"Liberty",24394},{"Story",19570},{"Motors",24388},{"Region",57882},{"Dynamics",27658},{"Geometry",154958},{"Coachwork",28461},{"CoachMesh",16032},{"Peds",52656},{"Venues",15809},{"Midtown",100057},{"Shell",10074},{"Wreck",8300},{"Scenery",12130},{"Traffic",90279},{"Mix",24144},{"Display",29414},{"Force",31563},{"Cops",25333},{"Teller",19676},{"Life",50102},{"Hustle",20460},{"Shine",7097},{"Villa",38090},{"Estate",114361},{"Radio",14955},{"Guns",39183},{"Boom",14919},{"Lamps",6068},{"Roll",6068},{"Posts",4177},{"Dents",20458},{"Lock",13270},{"Ride",23753},{"Boutique",45994},{"Arms",94031},{"Skies",16482},{"Motion",13684},{"Photo",22362},{"Opening",3838},{"Moments",5081},{"Water",5644},{"Prompts",10854},{"Radar",10349},{"CabinData",56663},{"Cabin",46513},{"Chase",50360},{"Rivals",3109},{"Career",67473},{"Phone",67502},{"Rise",10341},{"Works",39145},{"Auction",20758},{"RoomsData",44402},{"Rooms",3190}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=all:sub(at,at+q[2]-1) at+=q[2] m.Parent=box MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
