local PART={start=true,homes92=true}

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
local all=buffer.tostring(E:DecompressBuffer(b85("D77#Bpf_zF0MxYts?$|kRIrYQxDEWEe-*n^`bPcCCL}gHtW*SD+Rlr~;Rp2O!p$c)#RIC?B%>wJv#+>BNwj(qRrMvLxVV%;0spz&!iI=Mc6WC+h2C0h!t|%~r`nwk2WbVJ1)~KZY{DRm!7$pSIg^wU;<D9VOlulywhYF#Z|i5+TbW@MMcg7gq9lO}<Z7{OF@AmLycSoC-{#M<>u(694tU@K6A2}d_&`YmB$Or)N+Tu<lsYJ(L@kxUgqbu<854%7W4bVHP_^34t60S|gC!c@3D0AUmf5s*R?T9oYt^^bjLp=HzFM^z4I}T&w#(z|wQ$Du(wCaCmh_NWJMp!cM73*^vdXPgv`Z&_tj%h#*BE0-mWTC0f*${&>a@q1r940Z%OGIjgAogOLCyAxFaimUwbyxCdoScA$~0qb=U@H$vNWSuRHJkjwYct)9@2Yp{;Xj%YmBvAHA{9gO*Ndg)~Lo=+j~FDwqm=HHV>p)g!RoRre$oki)CLiI<bncee20zY1JBA{gd3h?yJ+<S*zGLcfQ=JuM;h{Z1wCd+xd8dbKN2eg%L_5NEpBa4lGb2QNlnegpvoPsf3aRN)<4nM17``vb0th_@GomX+$Xl115tBqag!B$At|l%PMwXq_z1n+bcw6(F++uPmS+=Z01@ml14Ey_76Y4uUQrEE!rcG_?U*#S+C8u+I+L76lN)nQWoNaog(Hev*6D%CB(H_oAT$Y)~xf@Hq#bUt8u2&R*N;JGv~ipV;a`5tm5o*RxQpK)1>86YAwy2$2$(zne^6DEL%&_f!9+VEZ_yxG+i)YGBQ&KhXw{C0|WKgW0>C2Bl&8nU}pXdYgX#{_czrh<Rz-;-k82M*S#evXFBt}EJX;{h5SBtFYUgqQrBx#Rhwy;PTD13G8k80FXAkb^i-mTg0E~lOfrq)*`h7t{=L4=HQcLn{(I|RTp!c2cI_r*itW{(Wmu+_@XgmPqqlWHu`-1gxTguX$@5GGYph+YEf~(1i{+wSM6~34&-Ogt5lN;_$j3RZ%fPd_kK*E{q4o}q-4`M?*H&qy#@ecCtav&j*Nwd9w~BwASF$(BZ@N+3JPw_)_s_=6VDH@gDB|N6(n)U{d4`#xn#k=#w(&Qjt_gjeG_r*p-+014GLcW;^3pTmyq*css6s9ha&fZ3sqWE6{I-yTi{8fBolU57d|N0SH^;-?*?bkwX77y&&PjpDV4${!364~?5x<Nr!RI8d^Ewr7A>ZrFQu`u`X~v?Ek8}=7`|RSY@toMi>HS*l;#svyuV%5mRl}<1Z5d?q^W*usVofc6s$FU`rqzyg57gJU^=Zxab*(vPTBfzGH`5y5i=`%g))Z0aOw%-1lFWD3$8RUS6nx)$-6l&aNhOBe26ofeO`Pk*2l4UFI8n`F3(+=Ftl51bnmApZmK<@EYSkEmL|R!WoXt~=xa!-+jXte7C^ApVh_gnYtF<|s(Ix4%IFa>rAzj#~Mm26i+}4RqjXk3GX?F3`oY^gs6t{H^>M8d2Ev?#qy)rv}_8+2B`}q2fLg}p*%^D6db#AIpcUN_IX?cqKLOrxVO<|v^iR8Y{^W1lS<VinzQKi{DQI6e*zeeTRaBfy6+{b0-b+!{y-<&l?rwV)bI2DEkjZY6bUbo0jr3neA4xF8F`|J+9m|~d<u4L_2Fih8+xnM3DzF=fB+Rf~(BKj4K1*0({y1Cv*UKBSk<UP*EP4}PeJ$&psBi`19eB3h3Pw2z!3?lbJzRC^zxZxdsgnu*4ST@IZc#D)2RdHU|v4lM{cAJNa@#EpfVOD!IhFsHOC?VOE$=f#Fn@nUiNs)WH$k#o_!X-lk<1ZRAFy2Cj2FGK-P{C+qWWIyO##;dKoX)|~_&n@FARhh*cHu^R{@FsRuXp3-3vs3|42?VtEoeXq2$XoQcTl|aQ(JSTI@gN9V0b#sQ@w9Q5LM%vk!NErWMGu6ph5~FD5)^L2vRVqkirV{03|pWfz4BA8Bc4qOlJ(k7Sqsx!?Hm`NT=bO{;gmIBv@etDOiC4O0=NF0uD+{kAji|O0b}Wf)togwd-}oHq$1}uFbU8JZY$8U@~ys=i55|`4TFH1E`?X0tJ+CfB{OVP;x<Oia-e!Oe|1ANdzSoN+p=)0ZJI4L<c2OC`~JrCKQxbD5ao8f>H-1DlmC0_007e@y=Ms*INvA+!l6W$bO5r=JR&r;&&nVl$|_m(9o!G;NIAc9tewl*pW;=^Z)bzyYiOr0CtP4<fQVcAoc?UxgQpg`T=&}#imT8)GT@{%0*XYe03GowBm}x$B?EA$FcGxPkFp;g!*dkty;UQ78sB+J+IUnc4_S*o0QOn>55^OMQD>`hCjpC%g~i!Yq2{m#@1Sz(&bELXrc24Rut3P|G%X4hTT?6Y0Y2R4J@opFU=S9;_HcBwsT)(%wC8_Zcj*4<Ud@ZDI!PiMK+pg(!;T$6FZTwrjS)F#g?JU^1+!%EN5LY3#B^IHdactjBl1*n`x#!R&D--IvLjbKa4(>YcVK>>W#%N%@>SJgUK+MmM;&ntu;TP{(akPN^{n#R<*_U2F}mdr#9rCje`@;={#@ycxN+;9h|`ZA$~@lvq3phaojei#ul+T-X7U-zR>0#*g5ER<I`{RA{)v6Y?0#}I&V`cb_1F5tn~4vH%r+<*WNUmX{}hj_P)ldy+W1FSZ4ZKotHK#R)`X!;E64X>lJ!hiM9_HskI2vYA41W;)t>uRfv;+LSFBH*-81j35T;m1H<g*q$nsVxNZ|^!i*U{*t_>!_Z=77B-gR<`JID{^b8&^gi*0Ux(^=84Hv&|ZsRs~jY*Lnio80pSCwUZ8;}oiGkGW*&r$*IEduO_JOfo##Ec41%4*w)`~rRn=Q*7I;>M(~Q$Cf!XlxD-L1;SMn~)MmE{c^)hlVkesgT<S2XY?rjgecZ*c=|B<YKj@)`Gal4)kog<?W?nv1~EqI|jJ##CaX#vsswq*E6zyt@wuhbQcYt!oa~b6zknxL|X=mit<+6L_C`fgJW_T-u4N*2C(nU44HHx3w*P2!q7&Dh>Kazx<!$HA;#V`rZ;&Kd<sLC|5XQ4$i0zea&Qo<+}q5n=iE9Qqlj5}bWlFb4O%9nkcSAs!D<Y*i6iT__TpT1j<Jh$94bIC@Kih8HX8(k36E7jwntuVk*i6&SWCrd3<D!yo2iz|1>=&9Ul-ZJ?jy2!I%BtmBbyM8X<i3I9`f;x#+-WUjvzLjNVlO#ws<|x^$eSi!`U9ov*s*w@6A@~YGSp`S?kPVjb&P`OUV<RrLCS?Xx*B3sA+d%)mE(KOLf**(^hMmVV!+n>x9H8Uu9uSIhC9iutx7i%CLn630n&(ni!6Xg->?IFQeMkSku?qS~Ur0YOlSzezqE4iK~gXmy9+^SgzZeVD~E+S(D<E=oZ1x=4JI>TCw%M)pXWhwbeAMT5DFbREjM|ueIpC7sXf0cKrB<i)<XUO2xn!*kX5I$kEt&TL?5QRJ$WNukjYDkMl5O=B#4(>WlAdJ29=8rd2M~6hbKjBa|qcbG;Lr*24DEI$N79t{29a)*G^cRO?QJ_>d(SHghpZs=uG-4Y5a$Ye*~^%NC4X*;jil_`!%02P&nodVL3K8n%|^6Dm+AP!geoTr0E@CS2gs5f~UjaYaVI0-#W$2mys#|7vebs=oTZhA&M?I={}D%#!7-V!>ESb=5LEk>x8-TI+?Z8o*U!STGigMMSGsGdsC(>zZs`Fw4alI%6lYf2r-PlyvhJV_<Z2bXZ+SN)Hc@PT0LX-_!Y!`mXaOeDfz6IhXvI;~cD?ZsZ)vWr?iwD>g|q@cOxC5Z~aU$SINI<_81^q!33QhB$_Mn+{`=g3?kW9{|Ne=xV9Pd3UhR>q@atHe$!U#tUiawBPDUnI8(}d7%!-*n8M14&i3mHq#7Enoiix$<~cIT;qb+4en_|{nB^eVDEi~!l(P|K=D7JkA+Z)*KL_rYF4qXq3yMw?_j_cY~1+9q*m&eTz-C5am7%QePP1}3>zLD|A8YiWuDd8Z6kGaTxEmPfuV}UI^Rk0T(x>EJS)axHRhhiUIcT4NkCUc00AZPV=d(C$jAsqfecV1(}?6DkMm_vyhF}G)P+nEtGCkn_4P|k+xB9yXgjmN^I}Y9Q+rzTi+YE0bzWPFrgLqYty<UXYgK>A?2?c1m01s}I@q^1o4UTOS!UU8P@|Z|Gf!DY%X_y;Up{`e?sCyrYdO=)T2+<Sx>Ri`E))=jD;Hm~`E?^o(+Qi0gmhA4K81i1C1`*Os1zQsLJKg3fmUe7>ib!q7quBimg~eAn^`=$5JWd*Xt2TAAZpYqV&@J+mkhdP#4l{9%y1Gzmg$Ygjmcpo>LG~M5%+uuP5<pdj9@m$eGx}oM`Y(e8wY_vAke3eW5?JX5C{YU^$ur4Wx(Z#+8gBmece(ay-^HlC?0~4pE;AKJ{>fPTS$TlApl`2@%S+7<X#<f$`hk-*6zZumBM{R*YQ*oY{@O$&^apJRvrgMu2Hh-Ox{L>nIjIb%S<qo;%6JhZ8O?5HW*4z38k^YJ^!hE8I)&|qd0w@_nOzdvI8l$nwT7VJ4lbq&|rcOdeY@_eV8FAl=P}#YcsyA7ilD#oTnzb_eI^-$i3z{9DQLyqM7yK0$(32MA=#wqwKO6m5{cGWNR>;7L#*Hi+LrDDo*$v_#Zj3lu*sfO6+_5(cT{tDRO|H1{E7ngbh@{10qZhcrXGA7@+fWAvbL=NZ1<9{vx(TXY@9nLGPii`RW_-h@%JbgAxcKknmtby*NJ>BM+IQPshxSq$WUt4yG9b5+x9nLZE@kgc1czC`}@ayl(?Ip(c9*@*y?tM<LDFLr&ry!i|3&hLNZFd}iFljazislFED=I2(EoEu#dHbz+==Kp+l+=yx1Ro$!I5PM9P>acaWg1H>qH9=MH&TjI%87Rcr{zRpxp6qNz^!9Tq-H#|CigJAG6c{J36^kH7TgLVhE2#~Bm-w1NpbHn=Z{}jICID$O&+vX{8qXL|CaZ(l3oLq;&M+wJ~>}p{#w)Mi<y_c>JVy~pzHh*)!bw>JEa?bf+e?IMwt5&r|z_BxDXMZETvpai+-~<AGaC!)aU`4VwsF9ZmKMgk2$Tdhx1oPn<BmX#vAqQV$ZuW=Q*jP!el`Z6GgsU}j6kBJde6|INB$}G7+T-SNG{5~PgnN=idN~@s6p6l%`$GW$WKM7s9|E|zi7Ein+9s+Es28iwW>aFtZ9II6b1kRNi2!gD0T3ssYL09puG<#VxAzy?5*&@)kKNaCI_{f38|3rx;W9=Vt?CWb`6bn|x{Wf^4qGFm!U3b9^}b-iT&DY36ymO}_I0*nA9-r_R%aQ>_I#WRw~*H;uDM>4jcc?@Z5?r@zhYqre)yM^Xie{Zdp&U!b~ay<F(ujdVvoi!O>uVZ*F`SW`4XJj49hewhI$9g*p8g;alU4?{-yRYi!YKrij?NMEo5LUm1-*$4O=oyGng!cFB!!YS1$MU4Hq$0)7nJ>SXQwX4w!H&_`<;iECvCCWvoTWGNnjlp!5M&YY80C%!Q&r355_!GOOL3X&AG&YK*JZ8fIy&H(#w{*kannYSr~#tg);!5~>8HQv@Xjs8BLN2>~TOF!}#{R;ePoxwKhd*XL=sdv~_i=HKT1t#x1CTDv{G=ARlXTSEb$0;KtkvOs==4>5$};+zx!sNaD4Iw84<imEgrF{DCPJggYI+#se3oM2xqu8ABsh^ot}&TVmVdz$9nB1TY|ofMg;B~FlF0tZSIBupHI;z>+&aKZ^AI2RPn5<{Dwk@PL-9XD%-9hY+lJnvOi9d>S^Wlla9wzJyO;%P5JC}H{wDW8g#95r22Cx>E>5W)z0^AL_-$k*m`QwLtM123#r*JXFUz--3u6erTdcfPYPNijwJ-MQc+oQ0jh7uVQ(bs5EQ+mMjDr0+oq`GSNCgunyS2_EcmazY>fOi3}`WkM(sPACBd4wR<XfCmx)p-)0Wz8ymK4u_}2Px#49%P1GdHp?)kfuaAnd)3ERTPp8FZMGQ04o+ERs7wnW_Q=PHUByY8$z&A&Nh1*v5C{bNzB|d5q|t+n6}(;+AMxD5LXk4$9L~urI~#BNN=Sacl%H<z5UfD#f(T$hi4%k!1cDT}K`N{FwjMIOv;g|uOFp0PT~5#z!F3?e$ZmkIXiAU>aPx0okYKg>Mq+683hW`rFVojM-Z-VKLU4Pd7g+?rT-&>BfEsuhbyO}1a+#j0vMO;CYD^y6vlu#Fa(mR_z;%8lbcfzkDss`ZH}_#m_KzFMmR43=WaD0Db3c*Qnlz<zUlVRypWe-$VcdHH+8}+pHps_)d<}hoUemi>GtAz7TL{O<=y;kbq3`N=TPMfudLb>YDC8wODoeq~kk>^`MQZcu9xEce>+qiMQxTf%yp<)zYP5;-g4azZ@)PPfp5bK$gKg#n7&JI63P|AqB`#Ct1S}}Q#^ix|X{{AU(sC^cTy3snXa)3s^gfk>1YSUWmOZAnUUlF3S`*4RyVqkGc1wpTv&4@z?OJ_``uucr8jaRy`WUL%snKXO7+)X9aT>>Q{5l7Jo*Fash24@tcjr{{w+`rywij&=zSMGN!Cqdf9zP7#;f9g(uzw*L8{dYJQ=2a2VPDuDINuTf-$Drdy1yVPZJpD8mM<@kh0#g5?7TMK*?3wqR|?%0`>E9U(k`lPVTBv~gft#gzLaf=tiJfFYs-;EHHD;H=qrD|EUw)#>aaCRhRupHY0Wmp4YD{7qHy+4KvL$J$?BhDDIyZ*dJ=~s;!rl|rMO9)7j68KBD?cLnIcIfGT9%Esy%v<I4Kn<;<cj4tFrp0+iKGSoE~2MPX+SPgLd&A9v+xwAwgSe3)c{q#|Mz}zQGW-BF3%r^^oU0-gz)Ifj}M|uxSxeG_W4rpm0w)50b|m`Hn5E(5fiahKJ5k@lEv-d8B^fLHh6#FDddislVtsn-?vtiw=_aq8~@j*~I@UrSl43qc0E-;^~hSk!z*}YFk`*;=C+8OyNsQ^kC_mYL69Xdhh^t9`W;`KHP?eNm)1>UW4oUw|zeQH|0KLb<r6@-f=ol6vOdC#s(KR4DQ2qHeqFMaev;^w@&xEiEG$AXnIwP&3iE!k93WPsae$~$=;xL^6$d+C7EP{T?QH?n<HZ*B&Gbiyfdp8lb+gwV@eJ9R&#2qJ$Bwi*J)ujIxXz16SW#guG$_7%@)NK17`@Fvz?c|AxqS3l&o4(f2D9+MWJMRTJ}y^DWt9Q@>F$BCKV_`BC<o>6JhDR@K8&smg3nHDY1G<J1Iuay4X_{(y_9Hl-+fey*V3jleq#zj-g^3VQea(t$rKyZINoL@zt_=v8UMQt5IDsYHdcfTQ~nk5z0djF7jne5fKrQjq@OW({&L|-^bTdUQ_ClJ2djc+#2Ug(y!aMa$dA*OKMNm$$dF)0i439lv3=KJ?qQ>000001mi#$Bp{Uv#ZviT*xU!yWsK4Y&ZLuA5`-a^G6p$g$iTn=00e*l06;f{oDP-I3Q*lTbVVw|wtB3g)L2m|{yUBL5C3F|ovt5YJnj>^&wX7)(O)uJ1merWunGmVv~&{v0JqDQJ4jpBvB%x@6{k*>W8JT+YwnO~4P*3HBHg~<<4d%5KF?V!8!nnH+YT`HZGlVSxaUv}A0tlq5gu2*i%RfAGxaU%3e4dv0^{Ke@qC0^{EWr%d@)x>s~(E}G#F|5uzVtbL@|@pegt#)%hzPRk~z%$s%**fy?|A{mX}f;__xN$+*M)Rn95Q@X?Z}B7N@-qF2si3lLMjwM66=f9cWS$0iYNT{5DQPlb-)rE?V0Ur+z;_nHjIs5M{3i;`4h;8y(a~p`VWKt+xRwo7?dmy!GFN@H-J7<PJ!;DhTuXGVYe6hb%^@13lhxub+&>e0i3vT`TP%eOhglS-?xejm$4Z47?36<;ogz2}zE_4Yvu)J)v}G6_Qlh(d|w`3+%}<2s+wu1K|ye)w})2w%j`y`6fu&hfYtsEcstsQt4s#acl>3vaYUr+zc7=3lOOv7MaJkoHjqB<HDQaP<P$Aeb=MZRILL;5Kz$85d#u7a_+N7eHuf50CWY^@=?s)ZMZ0+i&uZ|Gd<Z2y!>FSz<RKNp_eD9&+ylU6+a%n;h@y37fGh~`<PjLZw|ySL-k*W*!RsaPu0#NjrTz%>dkdE`#g^JYUVv{a%I%+CpcHz%G4VAxL`Mz8gO$9(U(hqn9c#31+<MP8+fw_YA3wZj#d=pS_UQ4Ip+bDwLSIpucajW%-(MH8}UAq%e<M;I1eyx?}dS*E{vh`xb=Z-aOcZ&sq5UPuy3E62(m4<D6f#e`4EX*HS}|Q<gY}X7=bbK-xBOMSo3gRYw~(iNqQkauIarGr1-g8M2>UKI!G&Ip(dQ3ZUsPEl`c%+R3OgxFLb3m8|TtUCgar(DAt%up%j6NVZSi%7%w9*+7#Te>gCGOJV$C81ZUHKgZ9HBIf3nfh?t`1wB7|nP1Q+wc$A>z^wy3KYD~D|+;l$;Ro%Oi{e|Asamy*>$C^VArzrh7+MhTf5s_gsJcgP?_#S_SNDN(T$RK02ica}XS3IR5ELCZNI&7YInRqM<1EI}#!6PD};84g;i?)^)H9A|d5j{8Z!buZ~QbyLWP<grV(ikP>rn7V5u7T62S74Qq6@)l{#q~<ANKU8hp-C>4K8?^=%F_{rGF8GAY{SbX{GJpua?IAKqJx(g0O+|;K0smZ@^ov%YnjUz=izy=ncjVWF}aCD9>{aEwlM-Ri$0Q$_EW29{hr&Bc3s6Rxrl+*sBdYtg!-EJA^4{c!C>I7`1A7Xm7GK6PN`|p+sPXVOqP*k%aZrQMI;+Wlmpckj%`}>+)GGiCJN9ejJh*iiAg>bIgSwf!BqmDI+$~9>7%G6x=OQ?eZw+yA2MmeUMtWX_~#?q+vs6;TFDi6OZyy(4ZU+f*s(|S&}4ZoCYNhpvpmLT9|O@x)x>y;SZO5>NdZ`qmnqbp-VDC!V~NX_Q{#T#odcOZx?XdWU^nkQFUUi1k7`q;l=qyKFk6&PU}lbQ+NW}B(M%o50&#kT{Z$tHqW}*z8P1{|(517el>VE;>a8i9+FWU<B~>qxfXEC;0}fh!wEST6paZ`QJ7G0!lmbf{%!kQ@gOG28lByx_rw~@fGs*FRFUqYdWpe8N9f-i=XcMKKF5W`kJfdJi>EC~#sX<Lss1KkeoYS5Q*FS@T-7p0`7r^~T;^1`t_hg}!ZN^VsO$5!ge{FLp$C6XyJPZ>9XS}KeKTzvqad*7m=+Pg1ViPc(&(3;nxk&AK<Q$L&{hY^Pl3a_JM@*qD5x~MCB@3>EDovF<J-8zPMAC^VL&;wf0WNZEkb#s}*G60_^{N`{A4)ByuK|U#xwjoKPpS$q_f4{=Zp^WpK@T_VmkqyW&etW8#TO9M!}HzE^{Y6nE!YBa$T!}EY@v(vv5gj%4D--X23elswhL@QP^8XY2Y^k+Xz(WgC~v}XK7JTGEHFy+TDQZP38;%&4Gy!~bwP>1)#m_G5g`GDHU}A;fIsaRNNt&>vaw^7Dym(Y6}xCK{mC_i=n39}3y#6y^q>4XDyW*R(t8zsNPQCkT?pEZ{f)cN-7Wz(FX~QN2%m>YoMzN;4H5=a1kmwvaSoz7P3mS~r(%GKlv0BixjEBv9~mmDUC}_{elxz@U1gNBe&KWkyNbat-TV6p8iaDXl`^I{9I9E3J-|3O+O}sF)+i<{fX^20qH>c(W{+bOSPvNC`u$6nDL|_E7F*md?AsF(Ng65Wz|#TN)dEoaOziq>;=0~^3*yN_HTLeFv|m#buXG-{J-Y{hlw#Y+Eo|yFfL3Byp;Yl5fXaJpw;|!!e5ktiU{#f1@_?(X9|ax7OnXmusYyb1>r6}A*EVakNnF=<Vc!l+`fL?>1F>Qt{EaG*A~uZZB&k^-RuxLosijiBMlC8WC3fsla&a~$fcZl*KsA`a`LG%a1Edd&D)FYMdG`SA0he5S28qc9mR@&auWgr924B*>jWX7W9~2HisMN^zPlR;qPdNNft+4Q$o4(B~GMUTA%O5=aBx;6z+$QCrEaSx!6FRQmAz&tzeEscDvp=h1<O{1dRt1O^osUDy74;pEIt0*~Kl3yoC%9s<z0Bl{CyB!XN0-NE#>#e9@mTXwd`Lv|@!AcW`KF7hVdqoyISzw*6naN3Xz1TlQ79V;L_Zug%~Pa;gf2;mlFTt~|GhB2{JjX@YkV$(@ZRa0mguqxJg)vs<S|2Y;Mn?6EINzFt#<U(#nQ4lMB|+)NYt16>qH=Gsn&Vah}hy$7mXNPOGPnz%;OB$OKidf%YMngx!sDNk;M4xow3X5Wct(D;~V+lfSj$R@ppL%(t(heW!LGbqAM!1p|`$cot;eII-p(GSLnXu`T=4c)EWwC*r~VR{d$mtIC>ChZM`SW;kw>1#7Bt&Hq(N6N|z^RH768~DUXz6Plw6fuBumW<tZWWvoW@}KdsKaDsLBA^^mgKhsBe2ub@Qnq%jSV!3QP3?6in-yF`VC=Ho{LUwUwu3BT3S=!Ghp*5Es_cJE9v6duJb`DhNNyM$4b`74;P@Wr&SIbCQY^Wz^2XQ3pAl5F>>ttqd)7RCQ%#T1zXBUsM21i1(duRX$PGk3eI;--Ifyz5j`Ln5Oz0X6!CT2w#LUl9A1m|4S7NHiH9siXqmW_aTL->&Ib+PGV-U*)~9E{C;qSyr|A_+B$-KjS+92|#|qpD1Sy^Pa|<*PYR#b1b1<ebR|FZX{kuyM#{XHHxHrMT;bCOD|F(I^m42z@{n`xNd8@E;<f)4R3v0q|U-@sfp|GjiVlvTKvjc>XGQH;d#W~U5>Y<c5myY#}ix!i9)zlB9<pD4_y)q#gCL6#2$|T39QWcDgpk1W$%i}+){<CQ>1kIY`rX^3Rq$SR9}<0ce4E_(6|#=MZ!vHl5Nl&0LDmq_W7_jv&uYDW)VfS=E*H^0IpoF_6XX`WIT$IZDuUbp}z%amipZ>f&~JhRiIi{7NP75@NcJ0z%9Jls4ELk=H9!Kt`f$9_33mvo7pQIu<UvhD&g(BnT#ebkd&fs>t+rMr&al(Hl*yT-4R}`@VLS>uPZT-1wGYGZxZG(Ty_(o*hWg;_|2v^#PeF+s=z8?ZXjsAb0&Ekj8KSYbo?_?5%tq0;#&f~KV1=kW8XN(TdsLfy(yc)bdHj*!4`3pAhj9)la9lX1HEbl<$l<o7sWXmzMi$EO$e$|d-djbWPq^l(3rGT{{}haSf^X9)VS}pslGwnoR3q~9c4ycPebi((4#`}t3d_a=gN33^)Gs7vW;dh9Y&P)t*Gv`-@ciw#Y-sOlFS9+bgcLk(@A`K6lBY&dw2k_!*G%J%*#OqYV2PB{;vWh_#Kw}Tv%Y2RN*oij%gjtKU7S6x!~?6$w!E@I%Z2}6u9FXjDckT@#`bg0#Z{<#Zqm~wE`&gve9+%N+ncW`K;*FH1vUYu)x`F`4u!+mfvO;rOXAq3B3@F<*bhNU8Cs+1Mi%Bc*qH^F6R<Vs4+gMpgo`uhLfdk`mUU6_5n?R9y$hdV;czH5c4VuT_-6mBMX<*Cx(}GN*Z}KHP2&D+l#2lt0T*DC-KsNPzpmmVO1%!=_;sPeB)KhnBQK<3?KnQ{lmJQUCY&Z2u<w44Q$hosFl<B1(UUZnp7d0!@#bKgUEf|Vy@w<ufn3A8dwG+mR5PGPKr&W2KxS}$R<iO`XfTATw9HdRYoI;S)}1zhml|G_z&nF+i$OublE4oFZ4lO9*&m;5aQwEr7EpBM;wjMf`-(w-W2fB24+!$GtLKwmP9@&XC1}$bpnw%sJxs6Ihh}OLDQ<V?MCRo2T2n}uvl!NS8K_O%Uj`CmNOl-N6P^9^EUP&bbJnceeq*yq46AJIsGw((Bz-{nin?z|NKYS%NGlP1gVg(+8TeCtDJ}yBpaZ?TIBpRi+;*Y8|*)+EpH?^?EsrXbpdfhZzSgIEQ6-rt^a#`*TH+;i<K^A@Y}DDQI6+LO?%;kIRI^qU*5V)MBuF+rRrTG5ZgC-CsrWs0Wx*@LED1eFLyxOUXnk`?ubE*U^f+woD4OIG-@Umb~L?Wf(RD8r5&RpB(zb`w8^GB@yKRVAIG02Hl1V#fn9Ku{A+9k0Tf#5QpE^Jj>eY=o%8pC1PFL=b2P17Xe0=swapb2y>J4W)J9V<;W_k1Dvy@n?L+>23OgMgLk5w1NDUVxqCF)PCS}#X|7M38CqHz+6cj)FHy>qD_ww0v_bo)lON5o!tt8qZ8wBp70J1XYiG&#_|LF~z$_Y=m+Od>6kXLxhWgr9eiqF|%AIoE!s<w_dAW+q@k^ZA$kSeb)8-45M;Ik5b?m6%}W~EaSc0!}VCkbHUG<<LY3#%!?y<`*58`ga5-U_PaPnz_GQ!UW$!AizIs2oyr)9J#q>q*JC!677$BwV`fWS4sjPgbD-==fa5Q@32H1(MX<Cg(L;n-F58ACZiT_<1i$TgZHUv78)CvZ%~vBLLJ`u1G*~CrKe#<Qxdn1)bm<M9J|ArNS?vG;vyKD<z$gwlzvS0DQ%y+j$J;IHOZ|Xqhr*Koqr#zMQE@D!$jLjr@YCLKH_<o58hb+}U19gIINc?i8U^2^+a1&_PFV;&fq&Q48{eU`hUs$~jITqlMfCGB9NAOj|%m#%E1P(y2>&2Z|V{C7MGMOTfY$wo~Sy&AxZvIdTZ=jwD_MN26PjU9<7HG~N4lEu=fW16+umBuzxMjt*xpqFgBWhO)#Re+bR4?t$Kj-P(-s0fDAQer1yfyxjQ|L;`DDNi9V8oARY;rmlE0_lGK0j^>U-C|Q;M3$Z*@b}xI9pB|N`75uo=t~DSyJIEn$UkJ)WBs3vCW%E|d$blUJJ=jPGdy&>IC;e-_QgW^cygB>DP(%#TQ<fu7`7Yt#-bH|pP(r89iu5I$lmNa$;R|S{`r5xK&gh<!3{g)8oWJBfgEUWYxn?|gIli^nstjvhvxJ6AOXGw1QMFN;Q~)oDJC|?A<9y&+{5kcg)J67=aLvX8`M^0JAT#htCK3Rw;&T-iJ?fLnJ$YOtN=G5+b>^);$KZEc3WPZYW_a=eVt{>q11Ym{`x#UVnu(!^>h-qL(OM<UJTgvlk@v+h$X`hEf?;G3Z*6X<&J|zl)e!9el-d64%#>*1^)d))wE%6~W+D>Am7?qzc3VSjw2V*lt5^*jR(^#~`I(Vx%kfy60yE`U_0epFSp+znLtrcwFe*~u1dHm@Tz4YtyoiQcV2e0xH|D-PwD?N9s%FN8BmUj%23&zafI7+V$~=O-{)@DoxnT~c10*(3d|PNrV`Ik_vD>?C99c0c>gKdGi3n3H^;=SLdxmzhcpidKwR$vp0U<rRiQ=<cF=u1H$N*xUJMRg*(i+yn-*8|ZS}o!^bY#Ecnotkot}yd#Dq%&NT|K;kF*Xu8`U61Zjs4x5Py7{7sAbTNSon~JG^ejwrC#GWixOY8B;4p-yqR?&y+$){T8AZh?Cjb=6d#zat#FuJN_TLtKqv5#QFjiEpo5G`I;^V6(|?ICrDzjUR{a&Fj^l#d#eF)d^_1!<r8jUVQpQ;}IXGnr?vvCcr^ERE*5dbM>{GGP)n!Nt)zHHWLKC0y!5gEr1l5gG1`k?NGTzU(U=gqxMpG}cl=@|_72?RWBc@8J%?t()PLD0z@r2=*ZT4AV`IH7uhu)uF7(`p)l6bsLgOHXEk(THUF?_8fi5D}(aDZoOE`150F99LBfNFgKbV^c{z?CFOV8wZ}tA$3JzFh9ni0orDE|e32L@NY^q?>bof9!lB2jv5BeHrIlL$IjV-sfFCnx@3IZ6R3!f-%MyG%U>NVB||<`R!I~ALSMcoWF^GLu1G~xjY{t)urzrw090gJz4MtCkvBGPZQssn-(_~!Q>~ZxL*)%AUJ<kB#|-C{J8yO<?ZGSTipu*^RC3sB)7b0=lCl6vWg5;lXN09b)s2SG$t1iw9Ic1)I|tvvj(aVuDbY3iOmZ+%xj_^&kX6LK%{9juPE;%jU$JqIFC-d>6v_ZDQ1}?i$|COvdI*`ll652bjw6KouZ8OP#Ffl%3)TtK3I$vVOS#ENyBfVjq}Psjz}PO??k6lK{Q1(lL|AkAk-aYd}m3iT@Fc5{V^Vag~e#gbVM|1?5wl{4Kn<3(WCG*#R9gn^T?L;<lbc(0jNF?Tis0=XJO^xUyhrY!mKP*$*(G*(PJ9H#0V1TorDKym~8ss;$VPs=+*khlYNsk$IDFyxKMb2G>CuKB{;&c5xm68317Cgd<;?VO5dSF3w+{3{^v-Z1A_;4l!1jh0^230iCm+`f8Aj_t*jRBJ;Mh!-cuqPy$_lxnHxQ|ckg#jo_{k8?FH_!KE}1Z?-GcQcM?0rBB)e_7kHfTU&84T{;UcU98kCj61I8N3K67)gUSj{Iall70-=e`2q34;WU|)`!)UOtnCo;dL;q%wHojP2f18-iX^jSnWs4b3#@+e!$j59?@nC)Nl)KUdB8yNe8iwjH!`r=#3@CyT<q&BmwK9|n;M#<py;?MjL83zp69^I)Ji+(@#duIeZzGmBA#<h^n8gjOR8o7fw1A=#I>kKaa*ayl(IGGhEHaAzGbgsRxG=bdQ_b|c&xUb5mk8V>KLf770KMDV`D%n`=-yzOEfoF=S}PE+nga-#I4<&|2rMSTZAZN&ih1cSn6B90u5GWZoC%D%uA>KyW<|c1<|f3NpZtyC#^4C1Ss$zQcLAjoFu%sDffuLUf>J6zx2*LZyFDwWi;*xyJ7v=WL?<nHou*OdbXEu}b&a^%t{w=V&!2FPS$D(a0J+Dsn!@?Zq3cexXnN0ryz{zjHoMJ`yV(3V+@FVd7GI3kRSK1&Q{4p(H(QbI?#gLX{o^)hc;JHEg;4iOx6wmhP6Fkq4njThC>A}0jHjSRIHit@XZqHBgN=u0QN$lxVLV5mMJoDADMlyxeB1y)vUw>OfrwV^20rk>g!FexG7}X)l76%@XHe`ik7I6&rbbyIxdn5bXnDCn7!6?IVUKiwJEA_8yH~>Dd68eISk4<E@J9n>g}MTIzi$vM$UqQy?1@-r4^h-F<3b`s#HAZ_6T5fsZn2fG0mXY+T?(T?6(6{x`$$=DjvEm{ne56c5!1lXQ~zF~Qumr2h`E)Ver`8EpP<eHmFoR6g<w>!uk%JoGY7r!MC5OMpxI0ZGLo<Uf|b#dA$l*@X;*6vw$=3hI5*-Shx-*)zl%B0j$Z>Q5rqBSkMTtjr1ukNN79yJ3NZLoR#1?WoH@gohkwI3UOq6233D$>=Ap~w74#&QR*8>tnDY-9(_MO{Y^)foo<YRQE--{<XfZvHCv%n^RgZ`&;1y$@B(oyU2O7mrxrO=H5%Nr<q~{te{~$G<^MvaZP7U83=2-$vz-J}+&KxDM+fR~XX?C?`IWq)vpH$}y&8wC`_%IoVE(7v#01f-(7=7=~AQj;_LO0@W+;N4@*bS+U#pV@t)V?c2ifIiT)Q3%5_iptdTUT1Wm%*=E*x1;MMZf=Q;%uDR8l%}W#Ww5J9@)9a$D9CgB>VV;d@p4VfzL@^8w4Z{u(2Q6o^dWG85vXxk___gN>Gynz1{4RfU5uu&gvTX`milIpmdp=<532{C^MzjM?>gwezlPb@`4WVLS|o+dP?pkh|ZhO)5cIXQv1NYMcmya=9#9WQw5?#9aT&H&F5VPPZSHDeT>-n1k}x3IK|QwD6o0gu*_~X2s@2lQ!mR!VU8J<x#L^wcY%_wg`B1ny>p<aqI_cwe5+K`G6)oQ=j(vDCI9Cvs*aCZAExEqHj32^;OZRqx4z3!hKKIl^%ojyIEEvN`3N{LYYT^2$TtklsPIgO%b$QLtMn&!%*INhB(<{1=nIY19Q#SF3k1JfEI#h3W_a=DQPu9NuHnVr(A7TM(j(p{Bt6$O8>F*}DDhXlwO}zrmm3R#fG20>9cFmkumufG&kyc2Fk%Yz#z>e8LidCKoEvLWs-(-bn+wn~&<mhH&5=uL=)$T3Q3Vm=R4O71&6_ZiFtNAN?w_Lx!k_Wl`lSi#wk(km$yVeW)Eh!X2n=A@QU4zkzGgp*nb9D=wxm#}Rc;`x1uQV-H2<0gZ-y9r$POwXMr690PFn6PEXizW;NAhMU}=K7JaL?qTiG8|%rJfWe-B8I?=Z;Aq>PDm8p%Q8FX2m0V}{RKw=*onXQCaLD?0%R2V+Acgye-(!;+rBrb)%N!2+cu<xsER4kFc=k~oNF+X(P!)R8%ZDIAuPD6-)v!cV-KmU?OfP)!dB*i=ESGY4pn!a1bMXQjD)VJBewOIEDLMjeF4DC7d~TuUm;^r~FI&Cf@lU}Kb_Cchu>p{PDzVT(!Wq?7iASoR+&o6vgIz6l45NIBOx`&ht(gmk(11RNvt`Quy6g;qfww`lFESkC|fNR8ndP2yOR-%680ta=q<>0v;g+df8W&CVuq0BG;ODe7f_5VKUB(vo$GQx9rG7ZJK#vYBaJ9v&bU&Bdg;ZxW84NTrg!-q%->s-VY1=0=ynCgtv7sf}fuFb%Mab5Vj+O*$rsXA~5E-2Y}kth=1*ak&BpQ2+w0tfN5}7x<<4RK>AY>k`B%T6~v>C8G1bUMgi=CsPCO%rtbImpKsZ)gBGcZhlxhvSh(k5NR-gXEP@_9*Ph3?Jd={1^ZTLh#O5lQTs%Zbp4|{4W&O=dqk|(%IE2Pms|+)nV@v6|DNQ)Nr{(Hn0W7RB8l26)e;{R6lWoSBopr&R;`>$!X7MnQgGI3sMhG3aA$4M!QYw*vZKeMwH9Su0O=}oC1oG|X&_%+ByIT#jJo>;Dr;@<@TZhE__Ks;rW;~vTmkt6*Ueb8+WKm|a4iC`Rv<FIL1YrNJwE?h09lYY<6_Kl-Wm0)p&yhdv~+?*!q@p>Df@-7M+em6Er_#^7zU04iB`M?(y-X|1#!c0e5svFnDFfD=hW}`mcX#3)T-_Z&iXCkc}Br#T#ury@E|1-VU!pyCeYR(dP$^b1=upCb|sEc$D5xvGIy=eksq7o=3&7qE$+mXcph2ovl6LUc<x5B7HzHW7rWLnsz8uV072<QtaF^uy$|~MwL4q7GdRqP6J*@&pcCkn<OI4mCs2tJCL2f7>471#I-fN|?|9$=fl<5^i4Dc|PCH<bTmybYhh*J1AalGHI?W8C(|WNJs|cTwlH+OK=D;(1N|)GSz>8Q@F)+KwH`aQw{#d=_p({mRDL8SNdb4iUY4*O55>l8ZTpH0ls%(Dd0eSVpj1jKt$hrWa->%ZQ@AQE;m?o|QwUdN4(;`4jBSIladT3hk-%GdX8k8FY<;vOV*zTb;jd)N7K4sdS5*Fp5v$@yyb}cRn{(6M7HN5d+pLE&*RC7DE<dG)_DLD)BiDH0Q$d6!Q(&SHn0r;Tx^S7MHBJ=a>a*KNhZK!n4e7jz6jnRh#jZ-eX%yOyLxsX)ydkH_Av@A&|E><<;Vj1{_f=HovmIDz(X1rq-*dKu9)_G7Uy~<oDC2zsb4t7WE;7B4nv+PI{-)2pv`hA6nE=?dQ7#QV-jmRRldnjfS)b-^vcf5ckj;3-kYXfp_RJaBghgLMOXlyq^lLNQY;7hfI`e(rVv=Nbug?8n;DFb9#y)5By4L<z6Kruh&d`)uw(Qty{1`X)GCGO^Og^bucH-nrIL+DFWy{EBQKTAz)KS`;h0&qh~$@Y)J1N(}lW+Z=N-w6fF;YrP4O55u*LUM4eS86V2nw?wP>9YkAXnb0*<rIpvXL3q%z<~M|DdIG!PS4P;RlebCV_(cXUd&is)6xz8l}2MSY~YedW@Hu-+!Lc8cpMNqezI-~;a?>bMes#n5D>nSYmxXVQGq4M4iOPKh%H`nD%}$M<e!Xg<itqv2ouDr$8JXrnj<;vvO;)c0Sijgok=ldxk5CfbR%XI+JcsxvPRk!-I|M+DRlRjj{)(LG?7?ECp)~I&ISO&*sb*l7=toIGcZ`?JWo0tLA|}Wj}o~xFJKuDk;-a?u=*3+AMV>Uf<)X;#Nc6f)v@7xHuqA;<k5ySu~?tH*kDQV$meKt0|C^S0ik}f*4UBtA1=<UD4JZ3?j`%)yGoZBzC^K+xTYZxNckF-y?n9K<*bWYRRh*SP0F-l%07m&rpcsXv^g0^#{B(H9%3MD6vDI?g`JLj0WkD%SQm5T{WXgBPl3)80%W4r7<HgPk(zE{UZARJSZfU0HOGsWA#7|t$Uo#26_X4ZA7tjSViDG&b4R?r&n;>>dT&umAeqJjerKtUA36Z>SQmZ%@6G>bX&zP1n?4T9{AxxtEC7)Wh&xysfM`xo$OIDPl;vm+PwJKdI%FWDGoxYu!vCXD_9s3p78u)aFWYAO)F)rkB(5FRz);#|=BBH_?Cj(z{?`7{IqB9tY6e4qv(bu#P%wqQ%$>nq90yvryy_~Sbp{jCPx{ui)PX%@zbD7hKzGZ+@4j4cD`unJpy}h>ZFBjfwKli19!H8&POwETFSmTsbwAy>HWE7j$01Nhd@m_XR`9Eh*4Yh|9-JGREJSFkmzhj_5f6Yptgh3`&n!$I{CI`0?I4k$xDr~XW{IZ;>oSOfEFjBZ&~*2a_p}-V>zsDVP_!}pz?%W1=KZUA0p40}k92zbu}LN5I8*r)V#g4YV+M9KTjHO@e{SJ%1j(x-@;zmNij^nvRyF6KqDT4!f(W1yjhT6dpl=eJ<<S_d1}He-I&k;m$GrqR8BnsmS3pp(j^|W;1N#!e>CUq&V4NAoM$7<&7$rNZugjY~#u05^s+rc9YxbNDnc`bGS0-cQc-}K{W^)$BGa9bY)Z>J2pqoSl9^e5{F&m;mM(p{+V#N*?5vDztcbHF}P{Rh%JhZ-)HZQQLz<JP13Ev}NT`Eu2@^tlN4+FQ`kTB~cSwGOwzQBRx%;6f8vo>2z1cur$A{!~IZokh+1xNs2O;<*BZpAk_2xhV^pU{kO;xa%R&?>9_cY|7>#cfME=P%l%>e&2wpeJ106W_PfjO4C8T9>U6xO{y5Obg+!8{7L2@nC-#`ql}fV&KreOI~GJ_5ja-$Rr*kZRPHMapj(b&tQ=DN1I6#U`>tlGei*r)7g%&v1MG*@o2u+<1?95Dqc^-;P1`Z?{tYzInA#0-vktfwoq7r)Q_k;RmiGw^bB+ahBC9u1)Zni^g%-zjAmlz*>L-Vsnq?xuDOH;of<S!NW&;W1ma|t7MR$|<`R_S9$;-srPDuD-Ig%<VR8gPef{oJ)im=~5&Wsbewdb^LWS7-*=Uw>zKEtr%%r{L?Tv~o)3=->DQG{Yov0CA^4#P^DiYtsENZaCP;Gx}5n8C;2|d3GmF~lK4A)OTzq=j-WC!3WvQR<!{RdF50f=ROrb5DBUNNOj_uW{<=o*}PSfi#6#AlA<7Tcm`Co}cB$D0(G%0roSs;ar~Pi}%GkO~e`4N0Ut-)4|e-1Us62kX_Pjps1s2F|{|8(H7537&8b1jcHU%$DcTCnai|EKrDpdw-(wMgot)u^Qa<nqeu6=a|EUZaq@e3M*15;DX*PGK8F??P`T4f~w{?DB^I0a0fUQKJMacmR9<14vji~YBXSqLW*lKQfAV`@;48Adjv2U?UE&9asgd+6BWc$c$xxOemYKTr4H=%XYA5=+Nm8=w+rtNtOEtL&XzspX;0+c2D>yy7KPqrSim;hvA4=)5|#(Vy-WERgv^{S5lmspg~ad8rTl^c<yf0sMvy0G&h7`H>Sz<Vk`H)MRbwVp>330XJAYkPXy(+r7%?l%d!YcO=`=PD2Tz~LcBQE!Cc^NWz*|)_Dii>~WuS8rs46jQ0&gc3qu0_IRDT5*8m@mHDbl#n59uB%vFH0wSs@<S4VJhRg5k;!wQ7L3+w-M1xp+jM<%^4c)j{fx?vTvB2<L*DDR`pdf%wHtzXXh$gRVmABeUkhL(t?1Be|=ajJG6!SVSJj6q28D&U2SGuCs6!Q$7rEW<`vGq?kNi7&J8>>cL=rGh2H`+jy24!H?;Ug-fJh?U2kvlPDCKNJnk&4u#R<gh<iA%y6raWP<VlZF2cj23`g2W=_{sF;);I7H?NWsqyC+wrtDBY459?w*+}@m!DAuCX$+6+FVqv67!(pJXTa|_Ci`X5KJNlG0q3X0{zldk-^2@P-mW-eA}CUk5xbv=?h=PepB(EXT)hnzyhfG5**q0Y`!_d=4$&wvllg*!c8@NHgnv3wD(x^?J!j0e>^N3l_(cfn*7eC)~RiW1?+%(j<Sx0>}oV<sM+;hW7PK+ZzZyqZjl94f5&gb9-7I&p!Mtd>Wwlp<7Sq^KZsB?NM=yvMRwBYzB0{g>Q~ja>gvBK9Uo9Egt1U-8=wV?o{n-_F7{jaLFAro+bqV5doqZrwvSkEV2|Lnzje#r8i|B|_1E%3gO-v^7^9hvWN#euCmNkC7_XE&0+Mp+RD2rT)kpi20EM0?6o8zrWw`&gs;S{Sgrg(OVDv{FVvJRI|8t7WCt<0KYS6HO$Rw~)DlCnv)$)BcoAagUf*k5AvRIhQ2}z|XwA<vMqF(riWHo@7RiT$afh?p+oqlY)fM*<j>~wxAxkP9Kpai+2e6{hmd(IjfAD6s!IWU5{-(|r2elujd9JA#ZkvK}tJUjDr53@zZrBDOFXx?r(;fbsT&mxk_Rk%XLv~G3_nnvqA1h0|;^i%BLwJC$J#|GD=@xv__b_gu7a1!JG@wcJ_*u;d`iZ6n-2`Rm(If}EX8nV)l)VSujfpt@|0Pv-_rnCyTN@MJygD&wiTdA9o*PR!{P0jlQ8@Ava&7OgH3_>uV`Y?EuShEIW3_?d&Y;LJJk?k#-bHN3zc4NtcNf5Pk&BrZJq<27UFNricb~+cdAT*j1f%AN5I-}!;m%iays<)kw7#({0IW!Qp2I2QdB=aj1RxZkLynquF;bhc3`ITIXgslk7$HNb44I<@`*mBAKoo+aSMj437Ng8xn2LqlD4A+RLjcc8*oSK}ma`AGWFS1R$B}Xq_QWQ2AsiqLl1XxLlBUU}rScaYDIs_v&^#Ulas3sPHxX@4v6N<{Rk500X@xsc^;_<g!bYL&GhX#x9Rgw>XccYiYub~gxce=6eh^T3cqV%CeVk4DXy7xLBx3cM!rcgTxSfKZ&r}l<@x&89B{z4VD;QD=E%ps!<F~t~05k+I{1w)SzoH6SZCQETxUOS=Q@u%b_G%G3bfK75wf2MltXyySmFdH-~`pKBO<Y_<4LTGHPyRg|o?5|G3@z*yetI-`}O<4L%_A#l((aR-(-?R=eG)D25VMX(SulV(^Uq#P(JK%|)Ad5cSH>r*>5w2s?+X^Eb^fudp{c}Z`x2KS3tqvn}Oh@DYzcG__&RL6A(SRF3L#K^)nxJ;rv1^^f0y~E#w;)_}AMk2cLebS<ZIXX@-h6<2M$lAI?4NThX3nT5fCN_wQ41vza~h(lA%YlsXT>ljedj_@y3UpAoiWN5I{NNNtas3l-V3h}M4?-qEzLAuh7iFJz;Y#~uHGDc{a{Cwqa_C=lt^3T>Cc7@1sejxu-rmkgaHx6xOy1#OPkAXeG3WM=!1dvLk%v<@&Qc^IYR`_aKe}OK*6<LFu$`-d&H#&jcFRfJi!CPAT;h7HjMd>H1xy1?xR9n@Jk6{CWI2c%;S)06m7FsF+p}cs)4QKO;NU?@>v0`kUpc>r)__DZ`h}CfjnBuvWPrz0SEe&f%$JXQNYPLfV6_DG5GkN(uJYE$QwJPbc6j$Z6sWB^*HsLOl?~?zCa52462YCIvn@H5sB^hgrcCoGqftc^~D34UF?bYh6U_*065Wx4rh0XXv}jmp)|!n6YWt;u9vXRlnZeSSb_`gT-BM_ug>6()){+ZKoWofk%IbRX`P$T3k7)^7E8AtN82LK3WWGKs+w(z7<XbT$wxbf4jDTkcX;49McWW2JcUJPcPIn|$U3Ra+A?6_h(T${P_RaXF^hl|A33MHNbWhdh&p;}DzvMrQ@3r8oM<LFBS=BJF!{Fy_5X$`m2VK$q3*V4%(Y5>0YcIlXai*0_l`oG2l&njDgfer_WPu&H_-$}3J%4%8l8H@&LUIPN|4-!ouriDBc?hGbpMhu1-1q`mc{~XVfmdf7j4|d9F`M=pvHNnyR7KR5-)}4MU@ETMy4hCV#$_9lG8m0FFT8f`*##Kyub=|2c+V(-fH08ODAI*bVT)Ds(50=gZ;LrhPm3~Wb@4oi?@_gn>w#%7iOO$E=WaDxo8T2J$+R%P#2w3GY)Y)-%MaQ62{xau|~4H_aUbw2P}rpBTJrz{x#Ba^c}$K^ha|P(@Da$ON5!U4~u}-{CXEk>QEyEgo{B;*q{}lNt95JOdKBXit`2_$UI8a#&3*Eq4macAMy6;PhL{I*oHBfOJw_($4(pE`G7&hg)(F9NTrC<DB!h&jOaK&;nQ1zi~#s{sGMG)%+E#EFcUJ|bKvwxvUqba6RS8a&2qFyW3VpLaLQqnl&Hj(JKt0#T)#2LtzU-or|rfK7M2oc#{g(CPk^F~!*3p?&b5ip_)>cLOi&jW3Lc2>vJZ!nu@RXdk3IZE`0}P5BhEQBaln&;-|a?s!Nz#3evZ#31yF;3t_A+?#N+1xZ1C1tppB&~&D@k+zE-MyeP`{xVfsUaOF>u*Ih{1e1zMdi5NdBmRQYOx8lKC^Lj=vdgz;Q%H$zKwv6(hF5xK$BykTK3epu;Q?`W6fQ+MNF+8rmennYCI#jr&vrjV#=k-+R8Lte=-A%4Z7CJLk4BBtwc{*(z#jDkP3k)9g*#wa#lBj=JvcFR$K-E<b64NN(mw3Bu3cYzRrhQgWJPB?_Ys*qME7pUKh5l*cu(;4r~CE79Yin$|8DK4}z^^$3?xDF!ZJo+vfZcM_*p)lke^m#oMZvHFNc26CbXS;L9#E1c;gOJ>uSb~KE1@=%StlD@Y4F1%B1{=@@dKe4MJ(C`tWhQxm4>Sk}!i@%IM;&n{QuBG5u%=TsCF=N1l*?dJI+%y&I6yw~{I3?x_-lIt_KqKInEtWYz(C&4!x|V%kcpKkfhFbkSz)UmNajXvl=Yds_&*z8lcpRTJ;Tj?yVHEKH|4-#T*gOdX;lC5H7GimhprzLuIkd-+L}j`{d#IfdtD?!xo4Fc^4}GJRH6@;X%^j_F%j>n*``{AyV-@y)R@-Gz#Kj}c6KTXtA&1fOq%g-j>dGJ|G<j989j@;l?u3np?h8wA9p9hgu_aBVCuq<Lk7pDBV)(grJoXy0ouEAE*=Y+LRda2k~#!w9F#XG9)&X*uWp3aDQc3v&Xy=rAD@|B|JDX~Wv~J~D}#(=e4-6h1jJ^yS3Hd|e?_~x%-Nm7b|=m3L6(rsCG%f9U5mJ9&IdmW8J*_RSkof-MGZdnue4!OIVz-JL_ZtX%a6Re#^xpba?b**qZ%~oKUV8=14a|Xiq#E^w9A#;Wrf+Q^s3CD7kR5YiDA)2*Xp^=e`#l9Xl`<4XjDY>08QNy&ip~<21VcQ-!9U|zhmKCccmbyFTFX(-~nB`dl9%aWMLcVFOSla^+8bIs4?24*oOwv_LmC{7#w2S@|hqUakk?f;G5cUC_biQ<7u@45V4;x;eiv1^F#**m|!RzRlxjJTL^mv)LIN@Pp7hjYB-H$dAuNGh*50PIftWHO~$IP=Kq>?FBxB^kQP?XHJHLtUo~oGi{U9Bo{1D6P%=|EK0}%Lj$S%{xN<!?_zGH}*HW5X6U}Dy4<?s+xYDY{oA3r|;_R8EvH+;2c)UZ7H}jVyfNHj(u^*dXJEX>NQOw2^_~itkBhk#~*o#}}2Wg={hII8fUdPbAZ)=22mo@(Rn{DlKZAJP}z+bUJ5Ixy(Q4;2Ch7hh2+<tLJSD<H7w$|%o63$O;MH!xp_rIxbU>=Z`)9hd)y(XN9`4?8^dW!w_8_^6`Gn^fKK*(=;GKyyKv^Bx>aonJqr>qGB(`j8RdUuSN;<L>7)nF`x-IX$p7Qcq>WfOW})0=+;TxAU=iTm{fUaHTv8s@|lCph)z(w>*zR21kC`jKb_)?)FHE0JsKfB|KafO@gi*gS{N(aIZbjEH}IiZ^3m(kcnX0j|d6%o@Y`=3c62_G`%sby#2G$#&1<N|gG#oY@>6(ya$rzIU$oqQ5s;v3n;)fdD1{$j5AU^Y|uVk6Psl1>7w)c#Z@HrH<dZR*TF3<cWdthPZUglxf@D$(GQK2liXvEneHfUKWY>))EYxm62YLn`dBd$96m4S`BXvQv4P+Zq-wDN)qif!pAerd@0rNoyg;DBxNvB#b5Q)rVRk)_sJb2>udOhwlJBeOBDiJ;!wQcT?Rr4mt*?h_kFm`oC8Vem`Ap0YVwDaG~$v(=T%UCTw<uIl|v<<hB6!JDMelZ_-0aEOKNrl_}Gx#x{iJs-9!clW#xwelaSp-BZ586s#tGaGK8fudTBD=-(-^7MKB4(ihrwPAA-L$8lY6d%ff?&<Ii-$>~|m+;~Q1KW|F?v^YeMVp`BEY=n{~sI7p}tev*Zxme!~zHKv_y+V*<=<sNU7nP-XpgYU%sZyGlBqN>^^dX}Ul8s^+c&yaH-ibAv_Q3E$r^60l$rQ!nF@SCa!!E1giZrgHCIVpFE08gKB7lb`Za+pnykBE3h&r#uYos&=M3mc1Y&~$`6y#f+aJ4tkfRu<Na28CPDI&nJGBd^yPs>^eja$hJ?!=ddK1~pEDz=w~+K)m+dsMA5!6a<>sE(6*GEWEWXi}hRfvc2bL+?1=4uG+icjfa2NyIY#|x$&*GPQx1-zbk=JgK3Zf9;*~6`J3B{&GYpeh8h*}_81zi5#NgjZfC$CCpbQ~AmZbPOx)c>^Y#vJwQxn+(c9IdjAW8(-ni}!oxeJtEmwdo?Dj)bf$<p`VwTQiJVz2b)C$9Lx}@S!H3~LINxHz2)F-<`Q5Do6e{6G$EBo?J0C$Ri)+!m|A@sp}rzC7CpBgj7zjcW=gGb2PIdD#*`O(yKxD|QiX=0@<H3!klSXK~*3mjFY;dMCU0R8$DHocK!+Q5%5r+DAHL{XxdOtgK*?dPP9K`$oyQ7^%Bm-kF_cVj<3sq7B70Z5hv3GHc>OKkbomD(BmgGk_4564ddC<*_Q?-*}JWHNU#6_Tbt3GI^@q}2{9TAg#@JFEmY!)ZU*_+z#RE#v!|=PjMidw3<ALlKb%$|;2ksK`l>!bLN#+gq2Rmn+1a-9IBMAE9~%@$x;sP7s<2D2jNy6%uNw7%2XVsS{*R8t=p1l2sPIVrJ$Q(X$TU%yUw3CypnEwE`2MJ3REk@zhKUL{g;{um*X2I1Wa+$6;!$piXV<^u}v(7@12SZS7hKne2yzM46=rLr&<KME!t_{4f#CCjEWIJlL?B!AC$8cxj|n`rDa|(#ifx7Z(A{22!R!ij5nOwj>L9@0l?D)d*J|J~3%E1wh`KFi_di^T|4MPr3i;(ZfY{G_6g9vB&z6fB{rIWWaNUfAoJ-n}B7l@m75Rb(*>4w~z%ihS^vHQY(DYn^tDJC5YKuFC-A*#wvo06NymEEz<$ss0C<(u?LI&iUgWH+4CT!P0<c)0?2qLRlwqy0ca5&Fj_fEl*xLxu)~O15`oW3#~}s7dDj#b40V6RMoQ7kf-6Lj!S58F8)UX9nA)EyAJKv<S-X4?-lxP6Y%RHqF3ppa0nT$ptkFQbcoW7gN$RdKM?xn-7N1$2K=HR~VsuC&%$BBv3g1(Im53G022_TBBaT@U39lKEE>InEJCm=6zSnsk_xM%JbrBE}*|fzK7Ve4s2%{JZ{%-xAXMuRi5MWD&VcPyG!!AyG@y*o#x2PpL@0A|T|8BZT%MyTI;oSV~30u;aZ0ZR8>%L^j3$wZT0Ac>t1SW_FOt3E=ow4KEMCRMCFH9Suv!{2ks1Z%8)O32&ContLUQx}$go1y*HbcTGemOC_(S1QFt)a}H6H^`mXjD%G7gS?Z6h^_$<3B7Rz@5tI=}+K8v*Xjz#t8Skuk@vN5~fp#E~s{06ynZiNU-Wi;9pBTb<YFwNxZ1U=Q!M&)_lA|kRjS)DHciK<#qg&b4xKc$nvtUnOHje#EdHCg}Lfw2xW}VTV(rlJQs19V~^j{A3IUyfl+R7ud&0cU?IxBU&M2a$e$ZkbGXz&{{~%7O%nro?8a5qiMRy%=nbe%p`zs%B{kG=rAP&kk#S%BbXceBIRbFe0e}IUv7QPx2kFVzZh%+hjxe%i?PK=u>NW$Vd1O_&3C@i990W42)((U+_jzm5Rgm!WS&wBI3oQc?nJl~Kw}y`h9FF9PKPSdK5G0`7$-+9v?KR!asER;TIz0oSYT6Xz6sN7TiI79fp*G1sk69CQUI~3%sd(Po#fIh~&DVgfcXM2!tefi|1ITXKTy$UswmA(Vf2|ZN{5a6L=g4`!on{-Shv5QXovP1p+GpCuvEtck9`k|09vvH*G*Y9@@3A_-D%ZcyqqQc|7gePVonk9|KacbsjN_{6l2Dt(PloDQil{p}8lcxX2c|+^(Th0mUwKcl1*{i}KLdyZtVxl|++pbZ9AQP2W=d53G{VRFif#fTU#4m_?cWmh*vZRaiN-OCU+EYGq!@?Tye0dxi=-7QBm}m4<_h!!HoEn+jpc!0fs>{(f$sMKvQFM#=vR@2un;rugs8hO9upVZZ_%GAg~Q^SkqE4}?(V!KQ9j}sJ^Nrp#0LH1gLQg7Bh0hRnA=M7{fHvH(=~?cd2t$7`oGxjbgrCtJrL~@Bef3If%7HV9_bjf?oe5l@;+TE;LuPdiG?tmT+&)0yON#olJB<^onh^<1Pxf)+A&$C+fnLQ)rC(^L3@I@)&ERtjm+vE!2z@0eU0wfal0lyVPOpBU8kLwIl^@w57@@Wdb6H+EW2ohp+{c6M<<hjG!CV{0w1rB?f7fjjf(4N$`OhvFy?S8V-jwPZUO}k&w!A5A$N{bOe><r)Cw7alTnTdO1CUw(JK@42VyTan`vj=uMu&-mi+KF?Y3?KPx`8g$o|KZsEwT$a83nU!31v-2%xqNM)SQ@Z!8KnjkQY6dXs#eFeIh`o!mNi+T>F21kb%h4hfERA-#qaMC&+17UZA0$&zE<h1LvwMVfjSNz@u2KA<dNg(GrS)RdV3tzo?rECgkOm*{)Ta5cHI_5aT0rv<+g*y_uRGH9dAmrC@W*BB6W&T;P5ND`ez-Em!{UPWklC4O^(1BiqwOa_wUC#1&iq)>@^EpNLG!$-p*|2CC1UWVCDpe)L<hvC|Evy!G|3GcB?*5T;+eKwD^nWzxRrYyU)w!^g<xB$c^PH^g4>Hs&izY_NVJju9bmaM2lLtPxXpe!+PqNa=#1p-*J)v8q*!6-4uDsAn2*?Yw_LMERrJSjFb;4dV}4D|~)xa!#f25wrkOoWGt98mhhgH;?pQm0jh5Bd)PN5ntT=y=BHv^AX;(d0C8SSjk)eaA<fGknS?KYMr}!3;Vwg?7PzhRYu|{X`@!wd*u+weKgei*Dtke!4Dlh;o8koad0Sw9#j{SzTx^8H0@Oq;z7=G3}o^2GE($Dz`@?9)roa2rzCR$#x9HSNj`Dzm#fnjwb<R=t6t4Y!oa#`N@<t-N_S*D+UaGRm-Ts&~VvX=nec@YKR9kU24`g=0pO9xjf+JJA`yH8P-NhiHm=L9@DXBh9`I9h<4^+YgJNo%D*HXPC?H1Tm~^ffa=y1T(E0f%6hYD5_=WMV4Krkij;1Uvh;=<LRN%xelgrvuUQ1c6H`Zd>X5TT>SWB|24Tt1g7S4LqWIR(Jy_SAXWoo))5!Ky@?I9}Ul?t<x)V*^tm9t>EF{`7&}RABTp+?jRi4QuRpDp-8J?`k?<5X6{|{^LSjP+^LE(cFkMO%wbKoRlYEgKBQR|JX_M*ve-<Hz7`h#UCfs=xsEChootQ)mrh!G|kdk7q}+>c%Gb_=?es)XZ}O-=O2tK(3HJh!Ggj(@8DA|}&AR0MeG%&Ww;&p*0~Kq>(lOuBz^TWn@Y8raTVHEErbnPJGrmU?T@<lvTdnIVo@CqPZ?_52+D?4l|<O&6NUC1IyE2kI@{i#yclk?w!f+`FO`$9s4XLM)j;ou-+E=2F9LrrP~@`8K>mmv`6G5|_tagt{BU_BqU`mfk!sbm_Jw1zuK>#NHyZZ&6siQ|zD7jZfO~=t2^;4q-9~(EqG;#r*KDC->|-A;;Adw@7w`q`kVdZEbsq?c6EULw4vc-HZ`Zm?sJ-F!@T^(CiNTr+TXG2QLV`!J~J2gqkKD1xsq1LPi%VJR79}R4I{-pBy*D=iXC?i#?d5i31Z0jiTVnc~U;#rB~YOBhzgZ$GYGn^vRwU3i-va3g3SqR&sm)Lo5>jeRI-=jld)Cy8XuW_s>ax0VF@q(xe-t3+X9MO0R?me4#3JtlnNiFQIpK$9DJ=;rxxgeHR1^ANtXn_<r))<%+^MzK4tXTE<a0gbOZk0P)DUg~y&i<$aAn)||em>-+3FXd<FgO;O}^vwKVH<g&=-^kd>Ut^PK#1df08*m35tCJDY>+WT(zA^Ul{t$;}W^S50-5Z>fPmv1rK;9llgH{~SPGv8oUAbzBV0$LC~HA~=f#yK#|P&2HDkXvddD`vu~Dz2)kD*ERF=|OzQG?9#J?YZCO+YR&s;{-6|!NErc2Z6t0_@ld5_Lfp)OUAzIM(G)5n1vXA0WSkM14jeZgrQU_%~FTcQ9-5nVQ5%)u1iyg?cBngh>mE+^}enfc5S^wGKr`i4~3vdje7)+CqTGjTtStto~vunMhPyv<))5QskhZF`?{BZalD}A$2AoSci;8pXO)+YX6(BaDk6dzz}*aEx(_g}rJHdv*e3uQkig>BQt4CnNp4d5a$h7w;pie+RUcVpp6>+>(HUkd61YFRZXPxAFucNWJYjX-xeFG8Mteay_mRmju73Z)OGEhz6)90IzyPPXmfas%ELatQAYPk`&X;nVVH2^U^F!A<@4jo@y1kzA)SOOD#DA;vhhRQ7qx<NnPerQZl<LtGBii-tnp~re@eu+<=|%1mCO&<7EY25Nsv9hO#<WE*tn}<C6Nkf9%9Sg&8J_d6C%1d)e*HM|R;K-?`ZCO>>Si@xnoLC`yIOW}T@;$-i(>tTqvl>+FW~j4eY?6J^A}cjwaj{Pe<UZ|@4qg);~}~YV~Plb@feDTY@Z_#b2SX*sc5notJ`-$Ne~5j=~NuC>Jfg3E|MR|l$a5yD}`R8aI9>RB%OrKPG?W|5tXEFE~E`oKa^Trx~<B~Th#(Z`vZP1iKOAr-m)90ekx0TA70)yf&@qJ!>GKn#K;-k8P#pOCpnzim$$cnoD||qx0ieDjQ#<~N{S(;5_1Jb;za~iAS=V43Xmj)`nx}dAE#ZF`)&OyouXata<i?bj&+a5?e<9rAM|&xDtvqpiKJt!n~^nE7^DtzfJ_Bd58{9zkn;CO`I&Wem7u4JAD`lA{)p4$2)ci+(8Rnd5J>zuAkLFWB+_-#wm*@PK_WHn#+9QdnLee@i^)9T=ySW4C@e`(Eb%eo<7;JYL{8Fq`a}#lUgSu2#%&ToqI|bFvs_qdDJlb+wsln2f#%c7Km!d@Yye!iV3N9K-*mf2Wb$Z89kr71uPB!3D+-QGe}e57M-WK_c#%FaeD_Iy2qXbM1wC|)VOWN)R4QlnTI{tfo~uCuSX*cUmd93~EOgl7fDe`&e0!D8IxC&p<*IcYIkn(h@wiAx70Ye%wVJ{5tk6NorvMB15JNF&G|bjQ1gvE=+Y1^R7&C9MQV@9)1I(6zLk}%Hg*y#K1|}5=kTkLhK>|}I88h^tM5Bri#1WCU3M)i<qtGLntk5Wir6@9mNYaG*tPezC5FA611D-ZGG9fVT&K^IHC89o%_<cU3=?i(*{yNsouKi|HqC=C~I*YYTXE@7Q>vYDQ*4w7DhB<4wjKdgPooQU|ww!fYrn#)^HZEIjIon};HLPuRvzfj*XE$pZr*T))R$uMfF1wf8?#+19?A6<~H{&dKGtQaQId4{LT-IUdxQn~3+jNJs4c|{O@0}whaHloA+1zP*v-d5=8h4q^_-0!78xtLx5m>|I_sICbWSzCW8T$<o5w|F+&kpD!@Z-2+1H6DODlu017udb%%99GHcILAMD?|k@<cs~u-j!CN#=5ONqF0D-L_J0*(&V{Q4_K@iAp{mGaFD?T?lVLSA2<sq-Q&RW1^AY7HA)p-RV2c`^8Lw0$@eG6?-Y(k+}kv+>onO1rrd<fHmz-3z1pqWJB)$XdvD?tXAmQmq#4^;&Th8znGwN6N<0L0QsLi75{4X->}t-xN0UE!occ9A7&^MFu!;z&gQm)nnk?k66G8v>=pKv1DW=+Xae>jTmOn%Dy6WG@uuQwOt7HXwl&4*glZ4~=BrQSGNlH$io#_|((MpD5DTbiUM;e*Pi*nye<+v^-^z<kCyO+{`NxV47@&L~C>sNNEBn|Tz{)tHa|Ep=W>lSA?>$XbBxurUDeQB;!n90ywL5(GcVP1Mb5E+&`tWu?qKWPj-r!>3xCS8@y0Ko;*1_~0;p~Fs$lI3}GG=(Xx9pgOn&h@s*lX^Hl%W8DgC(aFNJxR%u^r@*Fm7}Y8_4~_3`8s?2)USf7yM7*_$VHzDx1XtF@*JEh<zXAU6e}#TQb~lfN6N8h%s1>~(~(M1ZL!C**42d-o}!%2IIio1=Eg*a#|VwA|HDMeV(d0w%|B3NnE2RS{|yl%HXNj*L`6|6gq31sUY?KRN40Bl_i|YsrqRW^e?CcAc0i8J0smI`q4)_u_<~3!dR^a(lygG1C_<~7Ed?NahibLbv2?7xf6;MI$NXA1IboonffhG}DhCAxLMm`bPDPSG!w*S@AM)P|2Qcy9sa}Wx=^B^2**)Eg+Z!^1Pz>X6#bT|3F;>ZUPS+LJ7dw?$=cn=mBr7cyj7bjVILYBM2F>I4@YI~3+A-YO4QefxF_D6?&U-?f#kd$8qJDk8PL;XUo-3%!@9C;MvkWmjR_5{0t|MtBrD9JWk%ba^%l&*Gzo??Hi@K*L-O5Gz6)g&cU$PWIPLo9X6B3D3(JF;~f9WU`#^k2jGu52a9CeZGMP=EuxJd#-kFeuaU{_{%x>q^><dg2+dnO!`qdn5A+(jz+WaVJGN^4uE-N8S3>*R#2rI%vlr?^M8#HSbmKcr%lzLt2<r$Qg{P#&Ue4Bt@5qM^_ACmyY<mr`g7QM#h29#80k{<7TX08c2$g{qL2Q;2zq@|B}N7#;Ztvrv-1ko+mEY(^0g`Bo{;VM>BxwW}{n#u{f6wL$1bg+ifH%UItsm()27C1KB`%W4_xoM(r#&kaUcQGyBCau|2O<qR+`%P{6FOz6Pc4Vx<}K!G&=<>`G+7?y14B}GuAnFd%G2C~6vm9nuxL9oU)TObdjO>uLGlwjEDI@Oz9+diO|Wf?75?7c9qPh#T&@?}MVH8!Ks;IvF<u*KZHSMwuK6n&&EZh(}0!$C@vARTnit1w74SK~JCLDE8rL=mG^(1&(4Y{rrwO0(<QKc7*==bO_bKj4W!0V|j1S|LI4%XckH_64ZKyOit;l3G?y-sM!w(xTed>j}wv;<|W|^!(&`33&qal(F(96i(%Tn_$O&F&e@-8<q!^PBKfpp0KPDB72u$my<YQSIXp1l(;?lN5K)`1%eo)6v|P!07&(n!}r1-^eYICsOreqkdM?*$RbOy^Zk?8obPkK&-wHJPjqZ-Iyz@$x{S7-@|1>#&Uh+oU}S6=8cxg5p2B2U^C**zkB*EH1rQLDNr9oK&?C}QXr4j;kx)pc$}})&n}LDB$R?n{1dM^!WDE@)CML5tn1FQ#$7Qr`!2yS{7@KB;3?Pi*)@5WI@Zkj-x-G*<fP{_&K4f5EXkfC<1Q@8`Z5NrgiUX#1cI8+^n3Pl*nMjcZ7MGLO7OfULh~R>iS0qsS3a;3_^j1!EwN5jwZk3}$J9KKelGUv;C-t(+Dmlg6Ex9hX<hl^q?ge8PAz3c>m#%nC&qxH4D7`2kzN{oIaW3{LJq9Z*2uVt<wp=p-4Oo<}53G{iuo5-l@1+7-8+acQjbM6|de^Qz(!P`4{>!6ah{6|R*IBEWU&?92wK~<<I=0nb8mA&Sq?UNT^_E-)R3#+$ZAk(`QsUrvIFyp-1ATIc7bSN`G<i%&9*;ULkqA^yNj;S3g(4N31W|?^(BoFqC}hdWAHQ1iQYHTHl*yAk*4*^JrcBCRZtFn~;)sM)6{70#ozD|`iIJ$~Ee^l+l+Ro7uUsnm7g|16{aRbGzqq(1|HWl#xN5HPb6^I*_~;nnfsqU7@Sq1Q%N+RDWz1s1=}zm6U7%go7n^Ks-A4uq4-ChHBQQ)r0Sldj1vJc{VXFqaEr7vjBhVrOA7Zeq)o=zaP8b2-989o*0Ui8?9BKe<I5Iv)d~7m2vg;4=@W5z%BLb7LQu=zwiCX;zwW!v8ltY3ip$a#Jp9+y;=cLt<oG6MT9Q5K)k?$K#np%QXdrC;zp`dWr6^ufiP85oTD&3#>#^r+I0!0<StQRB{BcbHK9fc?xL}j$=#t-n2m-~d{Pvj-y_5-x6Uj8H`q*FmrtJ1}HYU%z#oDlr4s>(q>{G-IUfA(0VF41#%q0;a`104J?IpD#vG_X{#tVo4~MZDZ{fTd+JZiaTj2rM?p7>Qcy8yKz&(E-&Oc=|?*vlMj7U6s+2)jLfd#i5)yA&UFSw}&oNhT0R1>PnW07#Jhd;LPXzKI=ned~UNIWoz}v>av0w8RreZE=xL{t6++~A*=wbwpOf=S*&?T+8LX1iz}IeLkgmDw6CC2lpq{e_)+C}@h+az{iBPX?~;}x5heun(a1a3T6{4lA-Q88HAaH54)!E5Tv{XPSUMGaN0MaJa0bh+qnz}}9%Mvg%V>-hQmt&<8Ir>=d|hi?8N-i;qC68ERJ(2kXEtQ{aTja6#GKCM3JIL+>l9a<eJACv(+fk1u#Mkvi=y-joWrOT7AwMJ1OOBi0D~|9BtS?el1PMd@lX|hRAft%$xr2@*eFR;G^Y?^MwtPD0T37n0t5i2qfKaqC}N?4Tu{Z`7&?$X?F_J2TP~}tUvlT=Vc<@#G>Z%EmOz@=pw@U^%{8lhDozc=hlQ0I|I^2J^6za1wRrJ{(ob1bzG&(wF#5>!%w8hacxPH;cjRUtg*@Ev(1bQ9irX?WY(ktaN4}7TXvC1%-dh$o*SnK!zD9DJ!Jf0=X$y>EM9A7a&?l$oIw2~=3Wx*Q2_r}{Ot1BAh_&j#e)KTVU5bz58Hm^-aLGF?YX^p%Jj4?gllAcG#@fEhLHIl76yZn$!UdWbcS}MJR2Cp<lO!w;Y$Lpl@_q9zCdLLepvzb24S)@oa&@IIGhvJZQLFh|93?^^lr)q@VS@RN0@<h2=AW%}K8Px{?j1R5uB~$!(<TdM=BY_}g;mfMm9R!gviw_f(CgCW#D`)$UGa}1!TXm>fOag`N(wF9DilowGfEs5xo(GZ0dXj+ARiM*;kfyPbw}o>L6x2HlD)Ob=|seQNtNrF0x?!IO<TzB0M-})u@dw;YbJ==FBVs^JPycf%J5XEGv?(HQ`r0J*~Ui2m-b}!jT8?DZna{m`y*wsInAWXlC8sE&f!^|<~er@V>?^3ZQrZ}Ill%_FK19CK0OtJpOdl;VYwbgt_h-akoK{Ha8}AvlNma6jg17BI?7DycojWL-eTFl0H*J_`C}&^pzxN6{Y`U#st#IhGm4kNukVyR(gheOIvFLm7`SK)J*flV*$Bkz7)W>WQYsrWJEq$c?qVOZ4MU;G9Zg90vb?bB3~JqHcVuUy!~LCD!#WbNxQpbbv08|~!uzQtbK%P8ivX!U@vfc@x_pN~h2#tK<dImyWQ=yoY=qAvIjxcom@Hv>@pkCsKhy-P!ytzA125G|ccLN~(LO<0aOa5JTZfkbR76v57Rcc0n(J?IJFBqdB#iHClBgWJkeSg0h3i5{KxRbe6-*hix#dspo<1XRXcv8GZIqfokZ4Q>YBH1wpNP9m@^Yj<B#9NV7{VFiRlFE-HUfA2QNZ{hp;Sw{xIn^O!t@jHV{N+Bc>&xyC1_<T&x;DBrg#)rC4rhcTaCWZ^=bv8mtU~F8EFQ@b6t1C>x}ZaEr!$8+PZOsh9ryUtOaS2JkLDeoZ_#DZxUMh{~TuD#s7zuUq55zNAu>)yWu`y`C_zgIdH52mIBNFfN<t%Y(w0(Uf}_ga<m$3tLHl^_({0I&KVAo3EdU|F@RX?MilIVvrL|6OIUOP`GXzphf;<|a}?6&6G%lE3$ujV5Y{qSnxoarMx@>gS}!-d;IS)cljkJrL-vVJ$EYN#;LO@IOs;&DPVy;uW|{L3G1EYjYEbxdt4c}_$B}fR&6|VlKQ9QWdPBTwqRGMlWN6U$-t}!>v}iW%d|XSXg+U%2TDw>m3h4R81vCw3&hM^8kAi-faBIG%B49>omOixDVK2kyI7P^W*=1kpiw%H$!zE4WsxFBe19aUaz<8;`+7&Iv_K$RlwMWFw6F-eatTJJ6W~C@i9S@uV>1Nb!e2_p9SO((^$uJJGT@E8sAsXw<U^d~Z9(Guyk<}p#eaCh@=9fCj)I-1yo>U+cvw*TyV1ft+qpF0$x(<{&;WMRY1OmdBK*&6p)=_a*o~y)Yn#Fj@8l6z&>H}qyQ3g`}M#8<R>NPi+tj+l|CouuY`@ID3^^U}&A9Q4>@gcw%dNW=6F#L-dRXJf+p%R2Eb|{MK=B7q-i5k-1qny+~PeW?haIa2LMR7lU`z)HcirT=9Ff==u5Q+eSq4Fk;GtFZ6#0=K$AQ}iFeu$b~(A1``<RaPCYN2&`i}p#9)_}2){#|o%p=bakdD>}46zzAyr;_^l_Ft<NUV-}KlpFZ68f=oyM^{F#y~8+J$*F16**{1NMBQfp3Z8v@i0+I7KA1+TeQK;AMA$K+ieC=!5}?t!+yQAPQjw165uu9xL!W>KcdN8GN~+Nejacx8{h4D+YKVx!r41=yx&W@V{R55*oHj-h+=W!7P8WoT8v1mU`A|~ZZ12E%5ir_IFT>TY6)cCWbG@L(1Xz<Pdu9%g6|ztb*`88K;g{yFEb=pkY0V3&kBeVaq2>DY?BKzNegE_1f)<+@0YccEXb{*9DBPJam_fK<?~}6Cp?o+{$exb@JtQRSfiJKTP6a_|*i?gB)pX!}gf?wQq?;tx`WTKWSJu!eaj}|lG7+F`&K;u{C*d$;gUXAb8V=ePcLM~Y1sg-``!ZqTZG#x}Uy-E4V6$?!L0uc=m$Yz2ynG4F+b;`5MGps!dTfLMb?8pMmEc;W&;_mxap*H?5+OA(c1E39O7Ej=5=0sV=>|qDUkW}$JXG>f)exP}x5K8~%*MF0fq}A=phL-rP4rh7{ILB1jfbSD`<(3lu)YAbf>`m##e8TjmdRc|dVurP*eyn02~+*+!!|xp$x4^kQUXwHqqM@V^P3wSOUV+Ei_7cOeW}#6wSMAi*&h8X&6?Lpzq}L%7;46>v}1j8cTcHz8Xw9G@y;nzcD{HBx|4dQ$KPWrl0wL7<|HZF!%{3<F@~-e+q8#lt=$PX(O4xw$9pNOO%R`!ac4EUlP+F4(llw{6AgX*rjxjdD6#r#B`mQ5KZUFp=X=LTHeVi5F-9pB%9GorDWM-w(-NU-Gx#|fdR_N7jCg@H4%f=%8kdwOD1<cFEV-Cb8>4CLas`nTfLMv2u^WabQj1r#kAF2_<S`p91~@Upt74!gfNV*KF90msX#+ci-(B$~2c!{#1T=-I1jOKx2OqV(b7`e&wkXbWf=0yhjYv{ZtvvTfQG_mldjOy&i;bu5fyK&<55gW6O-yFoE3?V4F-v=ESoGWU`qcy7CtTQw00dBRNfIR&;u9`yjc7t0ESiYk%0Vl@MKx-tP0wUAHe04Mz8AElB_WUox94^x{MvO1m{Oea0usE1=4Psdj+DjNtP9E*KGKBI(d`awiHegQ)ZL|MR>H6aDP%ZAcVlmP69L_?DfY{z7uJXxQok*JIBN?~w|HlL2YnIp&9;s4<91vpyL1vaBUg4!M2*~Wp*@}cExzn#lRw2K0^>4@@LsTL+NP&;MaiGTGLS8Tgy9e3kTM8Vs+I*hPtWfq95>qg`K*G<88}9ka({l34=D3Hr*q}#l*5-PKQIbJTtvat%8B5bNl$`}a=)6?@FZ_Q4?t|TLlD_qJYw%^s_ECUbY#huSSKha{~}FPE{Uxt5&~cjmP9K3-vYj#SJRsAvQTwPp(yD<Xsn6C>+L@>Iydi@noU#>BC&*=pxD@<PCIP-`4Jux-E=nW*oG>QCNeVE=iM?-t70=QEhpxQKfu{{d_7MqSW2QP)v#heR_2LXBdj8kgW~#b#li}C=(#Z+M&o&+%)_r!Pn;;VZ#q(cJj5&=4b*2x&zXOi$du)8@lSXeq~fdTI+oTRfIk-lTf8Gg+mB?}I*Bn^4;t;QdcWqd-*~l$=?npGq`HPM0CYR8Z@1sgl*$zlsaQ6S@fpe0*3>z$V=nykNvdkA#a0C_-r51eOwlij3@;fQ#S}cr&|!@f`==M%cc}y30K{ubOqpkc6Q~9HL+YuRK%wnvZg@0Ya*2o0kPPf0X!24&=&~Y@gJ4dek7yi<wDWdK_WS4>#P&p$<wKu*`U**OW<QM&+%tt}Z2*<lLcuE|T^G2+IWQiu_5$~H*xj;1NlBNUd0fSyl?cz+;V3=bBq^`6EJ+r_HA4#mO16c}GXIXj$Z|5MgbIY5jNk<dSzejV<+^f(&u(6rVC9ANE2Q$0QoA{By#3#}`xl3(9_J?{$>i$tHF7bWEb_Bfw*Jp@N5pc>oEQsp{IaEZse{g?eLYe68s&E2`??iVw1={Xt6|Q1-pnNAp>Ta5UvG|gD&A8{xm97kvV;JvA<7F=LdjOV<c^<e2{+x3phieX&=k4K5vx0<N^%mExpJA4DnUZS@D#PU8`i6waBVzY9x~z}Op;!k$_{bO#}J87#BOX?244(+5GKT$r3i?ehihU8MNq=)6>uRg?_@q!7VTE}5K3g(&xs43x2FTo-h~dK(;XB6%sCPBY>fLM&Ebxw`ct^xJVT5T(3Uf4YF4sC1_HXNOcA-jnpAObo05f`p1b|`S9z`ABZLk9tB^FDwq_trhs1P)I}Vw5la!8un6BtyO%)Bim|^Dtm&81lb~2^j4|tjAADdS4fLTveD^k!6QYj}XE``RSjENDY4=b3RS29V_zAQYDVa+Z%3A@Rfk@|!)$Y0F9+H8TPD}-kk_M$@Em8d~OU^L0rRIbIweT|wdW_}0$il%pbnj7ROLO@3{1FqP9=+$iln#MdiVEvYn2vVZK)nB^F89t%^oLsi<2r<~)&na!)<XVt(0ADMg3X5MKpt2ESe!g`e-SR*T30wl{C5JX0ZYyTKXdHBjrheI75YK#UMeQM#sccuDwEv-rr+Abf9YHP?FTohjB5*WF3Xlw?uK28ikf0nKNeX@-rhF~s!osGE_LYnQ9HdjLxaEm;5=r*>IA4!H%6ydLmlprz-FWCOLbx_`9Yr+~(tlmUPs2m!O7m%{hv8bc@ZPLO3<&1P=bz8$BiG1g133Pa808=!g;3{2AMEZNCs%MTKzABynti#ES{kra)BkzrWa6N8zssSzGx8K+4BYuLTb!a*GFtZtRocUKoW@t;wC5&82}prbV?E;Gdb<!T8sEep=o!U7tiH<XmHuW#T0J31mavDYwXb>9(S-Hhc7b6k_ftKt_ArGk^%3T-EBdk6B<e~I<!XIb0(J)<uIfpuoKH?m2dh;VH7oifrBl<8iYKX-tsNvSl<BAUw?tO@E|>`Zmgw%oIGh%-&EWVTeNkheNB_O!nWw8GQ@{)yD@9F8ybztVC>isW?Xy790yI1Y0GWpKH8CK(Zh9!aKc6nCG+WK$_XRWB<XNA3GK|jq?^nblU2+)votYF&>m6<Aw9l5a)4EZ)-pB9*wm!hURDevE1rB6IL*RQ{QSb4Mjr|3O=qDm?e2PFnDDvKVV19Qww>qI(ZSM5Y29=UWcv`{$AOFRo(^(^YnISI#S5n?=5D!x*M@vRH)MBIZF>hn%Dw9P4MFo`jjm#zkM}|mypzbfj_+p&26x~a0sG9$B%>_N6vQY!oPMj#Vg9v;J8o_PAe|)})*8*bF$wbm><Yo1iIILlGrnE$t0zH)Y>V?08Abj>qeh{9h$9R?8dOe%MwT`^&BNKNt!1dk4pL-f{?>WW|49-DM(~II{4Sh+xr@RGm`U0WAGC=7|<ay2V7lBqoAOMB}z<s&@^%OSL6ErshvtTQPR`<c-$MRn!Dwupweu*Y1xf;64KSovTWH6&&?VBK)1W=Ine00k(G$^z{VcbrS>ix%l=8br=<)Y}Dlnb3$lVtrH!w*O2GCC>}4H;OGO|$+O$L_Gl;IkmZAF31LZ6O{S;L-6Zx}-{(NWS5sSQ{}L{Es^wj7OOsRdoU@8Jv8p_gAMFo_X0>(X+^|#jGyhV`bwZ=d!Vy-fnnT5aI9rj~EO#-CjE5KkrTL9XI1f&yaiHH_^Sl^u`sXg^vO*GDuBWw@pKq-GPf-&{(HcovAGiMRmH&k)pBBqi46?o?eSjZ7qw-AYLO=8UGqnA|*^vUj|zX6%TqpD)&zxkmM<WQ}lQ(Bf59hI{Xq2VUORV9MMCz4_4s&sKJAm59-0IEFt)?Q}1n-{vPEYpM^!}S49X0#5SwCBD!K=f!M1=Cx=G+8#K57#B=}`!OCUK0Xv66nJdh1IjLycc`q)@l&)I+9a-6eg_u>s6f|Fjys11dViZwnPo<{wF(tt%h44RN<vCzog-ly+2`dv*#p$e-0>eW-p#bli>+4W8Z9Ra2+EE?X2h_9x2p#uQgSl~gWF_!?bUkjF-n>GVf`Q`O@yCH0j$WDX2PRrgq`xbrFiVjZLi^Mc@tSiSnLW<^$E(43d38y*Q>KY^*@Gl&XV2fZ^z?bzu6@78PgZq}X3bne04(T|d1yIpk0>-;sW`#$c95_ARzl73%6`oP?d+IUPI(;6H+YF#{Owg?xEN6S)Uf&W&G?DlJ;Wdlhm#^q8d?dwm`=P*@~z`0p^E3)QH1D`l7p_PugD}yC;AbH5;n!(nOX*k!qx+EBgsa#gpr^wl6PE{`!vH*#*sD_=E`iRMlYC#&OxvXBGA)OW43EiK%DUvusE&WYAn~mV_U8jAbiYS86<BoEb_7P>bvMbH-+#lp)(h|m<4<4h24iKD?_t-vT5L&%}uyPKdH&o?g&T61@Ud0!17srkrCYS3@KD7O$qC)yxg1Pzs6=RGnH^V?L8m8m_@z;9)YaEydbI4ouYmNv%nc<*S6x^8gkeH|6vmYG`W)LR7b<DqC|GUy&Nv&>nZp6r%Qy8{9UytC0Ht~O?hJ1ip4LL99XGkkt!vgYy0+|i7!eqZ4eQ1HQ0>c7kACB@XW%~Ic)f-)w_#snKW^!NZi((5KRt~>tqlebz>ak+f2VsH}}-+Zk!$U<(dA3r8*RyjR@E4!c63ivW{y^V<9>f>w*f!z>p5dam@K@2U$i{Jvx_Wn(_hl5uaG}<8&dFM!Wdi`}=Rlu)VG43|eJOcjX}^TB5k@Ivon)9hSogW*JyE2?#5s7!(7458EUYp_x<|xX8f{v4EiJfC_hoEA5xH)at=p1Bs@hY=PJ6J@X6K&M!>NqPSg<v>k|9bxOuUp|rT$Y<Q-<)cN~MlPb=3a0F=*XfmtxPz&x0U|!xfA6auqOB};wx9Aq3e8A(Kw&n}JGDdrmEVo(Xqd=2_<1&1ykl}R3^G<cihg*RO_cE!xBy@efY8*f}0W*rw%XN__``dfiK+|DJzd#uOP^kr8Y-rR^I_SC1lCm;C^p*R1#N<K^V+UULCU`X})Adisu+fj5+Qknz*GMp-7!{x@%z9_pM6q&VY|j4cA1{+8o_~%_^mgU0a~AggFli-N*7tr8BA^ctn}IL(0RuHGbRliHz1;IHSkFpW@bQaooXrvJs3I7c(>@weYSVS|<!zz5bVgS<QWvDSC6Pkb09T&C+ZdMxh%+N38_+--S^tzbBlS~f4a>qaH;M0A?-3x*z#8i?*Y;{#wg`ZlTw<0&sbygv_dAKJ0HJEIIq83msv{XS60c)nGLE%3f%mZD+f7nU4LyJ1A%&_%Wcpfm#V#a;Fvq6H7Xwf;YNh!)&x8<z?P-%U+9>j&{nB<J*EUxwGeWMiAXWuwO%XI$D%6X~F!<YyIyCbv9Rkhoj{F%PfEN#8s)W#)7>o53_Qj)=VM#l`z`eko>`7?yGzRmGk#Xu%BiR;!HOPh@YX(odBG#O3h)E&E)0=nOtS}Qk;*HkaFG%Wxwg72pYaOk5>CFP0sknN35V;Q{FzkDOOIR)G5Xy;{r-A=q9G)~4C(N1<Cc+F2&XE4gNbIlP#n<J>%N3I))?#9=<ge4=){s+1wQ_Y<XVH8qsYI1KnQvpujkOE1z%*S~rK3sO{ZqS*)2k@ac#85Wg0`tH?x-Go0a<F*!xueYcK*L=|30X)<5C>qql_M);-&4>JO*}4k{Vm`>a}}2`rbi1#DRbx40VF^$AzyADb{#-0tQ!|iRh;opdBp8$ZdL1N_@XfQyj$j&m!+g1fNk?gsqg5-Z>s^js3EHZMGM3%0y<#J((YS6&3K1Ta(&rL^xi(y4S@Z@Ei1zaXssDs?$9o9pLr0>Z)a|Qn13t+Xa*uM$?PNszl^G7mXSWa?1p^3o!!p+7eCV;i?JcFLL37V7i{YIJ#Fag}#T<H!&emk}&;fYL9$hsWjQwQSdwqy!IVZeIA`YqD6(+E+3k5D@~Jo0ZH=tND#7E^0Ih(a1})!_}u7@Zo@kKCM>L#$1L~^*SKL=!1h_d<iYG}t=GXQB9(3iX!*7CS9Fx_+0t1#ScjRMd4(`78-PbgJ>`g9RRVlO*o2c=3y#I={LYcJTsF0kPC$%NIPWb=Q?QswhNDs(3K%(RC~in7F<gJ5lxPnu-~u1^{S(s(|D)BrsmPiwLx(TszB$%48<y`jyepz00Ea~Q!WPj5eFX{9YMl6kRt~2Th+~DoEFf-?A+zFNau%_^P8+}07Ay<a($}Zux1LHv;R5-1r4g6PIsXSgv^%PW2lTn+`SX)(NClU8{M<$}fhtP45Ibg>4~|Xwxn)X*2VfbRgz;Y}FQG2@zXGelvsFpYap<9$2_8!zA+Tm1eI}(>qVo~xEd*Q}>Il=A;Q089f#RaexGNQrKC?8%;CzQ~ZqIXg;T3%Pv97FPaQkQ2>zSay*%Q}0Lv=AK>C$GW<%l7*BG!mX0LfgL9m{4FNU;N6K@|@`U#X;#O2!pFM6;OXYQt;x1|AX!D&bX--@hNw=4!PfFW<J3|LMy&xkN5uL+>o|nF!F{qnT|_A-~$c{49tG_77)y91<!G1zuxS({=Jb=@^1|vjL3*_H{I^TsaE;J$WZhtP)$<Pz#OXb<aoehpu?^v*;zPl^lWp@M)&%3eNFJ&)>`QaKJj#rcHG1-Y(fT8Y8aI^5BeM<LG$w;j3VnRID)cfZ_i)TZe0OfU!8(t9ECzli3xQcX#b;0z`tYA1~7pV%OvP1B@_rL>rcU9gyHUfiEAFXo&-DU5;a!YvZEYH24R6$!~=4zAsVP>kd!~11~Zi7+n5Z-9VU3xJexi$V3NX^Y~3*i|H5yW4#M}7@3nf56I3J(Rav@0`QNgeC8ZRGLIAji5D^;iilsCzV=)t-Qyo<PEL9bo2VmaNKI2!oXS*?M+~X3J*#))E8C`E%&b;yi>Nf|js_u9cDnqRtWO7j!#JNXz{p2Gy6gmOP*CWMlgElObMogWBQ^F2qST2r&vnrpM~}T%9yn7V@hd4glQlu<BlmxObyFN9WcPlS!0@GpFB3;v6ZU*(^57wM?0du?YW}#C_YM?e;w|Fo$9K4+R{ofdlP$iOA1e?iGgLByhAf_hQD#U}MwQFaQ)WM4<i6r&wf)?BxW6=sn_33@X)UoNNX?48Zj7r}*3Lf&A6%Psi#sQH1+;lj36mX-B~Fi0iqLJ%)khUsD8Ly2<v99)JBZWMHj@LfNit}(+BR1mRGF$t9e`axNyqc@&c`YDlw(Si9NP)fk%$mxu3e0YF7*L1vd|$(_jcL&<p^V^`fLz$Pa8#V(m!4=(+(Lyr0T(W45oB$`AqCDmmz2rI$8GFHZr2$7@`3QUfajQ<wT0kq}JZOWKy(O33-PFanHW@-*8e0BYm?|K=oBpK6C|01Sm*UF%tf8jQYe6b~8MkY#?gQ*baSHX<gI<cbVeA*Mrz;MVVo@HD-hoA+&8$;sRx|aZLQTlQ7^5iaH?j(LwzL^QCCnXV2lQ2Bsf~e_snUd?^UEbzBhSZJC)iG$61nP6DNgt}7YaZhl}BzU&)C=*yPKYTJ}0G~^*E<A48x2e#zBhR-&nyz?i3j&K`nsb(l4*`mIYA4R<yGs+B!3I$wBucrsF57$bhPa-mgae^=?+FI5Jl2pM=R_sO|MzRYch31pdiKb9#%}IIQ_M^m?vtv1<P2qM13%;3S!xW$E<v$2gApyfqX;0-rOH!h;?7O4Xhe~ANzy8UfJhT?dqLhTtcMx;vvB?#CW+I7w$_T*AE)I^+;PiTj0-C;|0W2>A^DT$MTab$Sk~|hw@%t^AX8&*1?5{beyofOB1sio^(7CEFlzetZ|C7Zo<J5HtnK5i~{leHT;NI~ZSWlV~jj1T1sF<&yLn)E`UFC+<d<KNIBR1rA3}f=3oxSp>CV?4yeidigP=Wn>W1LY`A1(5xaf^)@>Q?|>4}wKDN#V`xZ%)<0Ms;4K8l4KC(UAzCgJs^?%AiH5st&FeLv|FefQ<$t!sFnQRnU6DZx7v{49N9!g3<qL>}$vvDEbjxt9ZUjn<dFgGz}(FcW?_4Ypycmfw3n<<X^DJF6_^f^RRrf!BlEt#UJi7(<vl&1S5V-c_%VUVHb#n7u3<1b!qCL!pF#tG1m1v)H_%Lw>kL?6JGcu6kRr?4!B&V#Wu))O#A}w<T`D+ok-?w3=mh91T$gj1vOQ@DiJy(fnksFhv)--W$&0Z9sS4+M-to>_wsV#1Mg!g>i^3rL@gq&6Up2~5l*8xUm!<3;y)IVtZhD<|Gyo%nUlyzFA-&^{Kz0Sj5$iAq35-lHw=LbI0>Mw^9T3&2$4N>8?LBAQS@t@2`scVvAEBDywu)B9*_>*&u^g2FGRRwIAQHQ^k;gBtGG{FFFV>6co3eL=zMefIT}oEigDqPw2Dxc_~4`BUn6+&eue?aKB%^#nWg>~bz|t^2tx~xu@VHZdj?l$XKkSO)hJIyP`POV#F)((W4WGbU8o;!w31$NxoVx0ZUBTD+~JNy*LF2s!qQ&SmvE56<cXDBiK=5)0IYS&k-XJL06<D;13>q3;Q2(g>~0GD0T37u6Zn%^+vueOj42ZKtIRKO3(jB>BzP8>T1#y~xnAwamkO1(U0`Z_qk2I_2r9TPns}NzqJ~SOH*q6nR=djse>yWP{n^LmQ^WVq0SoV7woPS{-wKD(&<d;cCt#q3C%(LaI2mF+ID0T;R97amz;Pb$Ao7BKP?lCqX2O8KJhci+<6Mz6ksy%R1~WVFg+5Fsf(;exf})-oTe3^_y!;1n4_Ww$yQE}W_7oh-KT1kB7EAm6!F$BF(IKU^Z$tJ$wfjE)N4j6|w6l$p<U!S({Bm)rV;u&Bm=x5^;VPL{OVko!{PI;pt_>V-?k2^e73JE+3GFq2aLp9Vkm!%{TfN+D0c^ttPNPLOUU)}GF|`ZdaoZBt1>Hb^?IHdNkj?o&{Ade2Y;*Q}`6)vAq)i|V2`ud_0wI+k`?xIHIU9M{gpVUUSV?0UMq4-*1@N=XGx;9@4<dHtN5VG2PsqKcYT$&#00k5dKgZ{#KbH3zZM$<EY7f-daO2r9D8X0<U1ewERa0DHu__m37|BzuAlw>}AQ6nb-VC7zVV|Nz;>qrjan)3AV#}Iace|Iszbr<9V&9aNK0aX9^O?AYaP}c^(%S=wYMm3FyyK!16A3v*gR5l14U?C(^e2t4p|nP!uzk$(AFyMq4y#K#_w1o%Fck9rGbtu>!>D$uXo#PPe_BA9YE%-Dq=2ni8GwMou6O+SVCGK%Y_eF0UbS3t9@f}~tCJ85iERNAMi<%w)!8IbQrgM^<q@VpUK(&<427deg$kigLOkpvkId_Z3<#<b94Pg1t~}%X{PEs9WM$COGgmyeGnxtdgT2}h5Ck0Fxya39k`_ku=4Xc4fGUXX#(CYLR}#<nKhUx`i>1|QR>vR+5!k<aX|A48tdRDYUvM1Hvofz#00bdpe2PFf9j%#OXs@$BrdPvmxCdS-%esf=|EOMVIg?3VDDn>M7yh`r`h>^rG2;g8Z4F<210h&5O>vXXX2+bJ0vJcP=m_esJRtdpf!K)%nD@{0PV<PhAyr(?Hx8h-p`L4~t+qmCeQ=Exm(;U1ogyK@ldal<44(3NfCqLiedAwWCL6IgX${3l2{QjpKNki;<q!d<1~vj<ky1~O740rq!njRTH_jDaf{Zv8x>#yBO`8x<lz~{=d9$0hBu}pN_!>O}dVQkXcPw#U(-NF~4RLHNL|Z6lT=n(hel7_{T>r)ipqq|M)^3y<aIF!9!~1C1X9li??~0ZuwRzc>^G-3w8Nd}5n1hfxRXz0NEw>j0eQ#fC3xk5CNCFPP48!8wXc|V=jwhuFIbKQaNPl@!Jajf(%r;L>65>A&k8Yoa5<)Bkro$lQ_u`Znk6!q;4#)uejh$0e!BbLC4^yA((hf7FAkH~=Rd4SB$Da<B*3-{QvCDz}yOIis?<Z9fjmHv0O4v&hv!j^3gP4_0+*ECI3=t_3oG+BtHh7h{jZu&PWuJORS)R@FDT_gvotun!ROL_s?|mXm{8XSI_WfH`MVj^j<^f2IChO*>Ub&I98+VRV+ER!O>z7q%+!kzbRO?%h@(>C=ckA8|1K4=I{>Sp7U-wY(!;#5hEcl+w5+$Fj`h%^`+5RqI&B5b0j>7SR3aPJ`(|ql@`x>~5iq6)7-MQGfY}oE;Ut~qC1Iy`JB(2-?aLD;vLJY-Y5$7CkRV5;fwjmCM>i-<y9Oy^xfQ%LS+?mCZ*^bD0f+l62bEeTQFTqq)UwNpUCVie8{{Py{_l(%taj&N{+}=V@q<n_b6M#3*w!Vvvm5K4P`LAsR4n!r}cuU5H9@VuyQeqa2Ae^j={W#Zd<WzyPFnd~2noof_XmN5i2Xt=5tMc>I2&piTc<fR=w2!j-y89!6$$?1m_-&Wm%Ii+OJ)-=eRHOqmY-;L_q>$mBpa|#ou?<74{L0v-ZE`lKs^H(3!Y;~m_f$B4F&mEOJ8GEDwI8d*K52L;Y@-HF5FjT~q90l$3UUsCXnF2gqpVo`n7iiB0=NbGtHM3=Q$xv$AX6a>$AY$XO9U+0>-cSM)>lvj@w>>F<*TX|B46-fd^L5<^3oKQzLQud(cDx<@5JnkUqm1p8=T~Mt*UmH?6s!;9peo#J0uM+ImK5{>%6G)GWF&Z2++WumDIX);akJo3s96`ZGVP0!~`$E@EAzBnSf|Yfi1g-8VOofLL+y1SJWoD^)NpbzpIoE7jq{>AYd&CH}2JB?d?-{4(J(yBC_7AbRa_+g;mfayyctoziP6-NUPZ(HNo-!9+Qb6_@`4EPCWmxDa$B&R3u`tnn1Dl#-BQ!Ks;P|5fYNn%Z^0HY|;z>Gak*b2LwZlO=x~D3Y6O=gW$Jg`J}<dSjnQIt8L^<0YJISEML7z>9iYckm>WlWiEY$d%G6Dr4$e~@NnNt*W|-_wNiE$?r_nT9tz;K-^a)636t!!Da4})2La%EXkx5nh4!wHl9zI9r{^nTHCqnGQMw!<EP*!}AHu8lLJY+g-t6+gPY~dfBT1`(f(eh48!MVGV2^|q$Oxs`jrcW2`NnpJ{>2!&4i$wO6l+l?I(d7b1#05O9D*g4^6tnVH|JJsj*>L!QSy#~F0xEla}_mO{PvxHfqty3a5gmiH`@t5YTie)WshO+=)#8VMlA+n9-uIL>dc!=+QMh1(I(G~<gN{EE^f&aH4(OTb1h*fG&X_Lgd`NQ0$*@U%L<XUw*1!=OQ{c*mjIjS4@ecP##zy`F7DJje0YZBO0o;JSW0s)_H-}mN@1jMp<&#eZuKp~UVU(Z_IpR>j#<xWsOY*YB*%Yna`iQCaG1<cX%DtGkuhVFGa^20g7c_1(p!6u8-~7phFwm;G70vwLbYlqdK!U`^^U}?T7(TEVjn>|c=1ZocrH34yvzl4^M)cmm8LAt`@T*Y+{?(#L2X-0C?^6mX-7c{L%}^kc-?iIcKTopKEycZuORnRG_m<`ThBh|rCf;|3$25i?7H+T*@m?=!T1U(?$8xCXqbMFon*+A?$w?ue4guQpUxEmz>v!RX7XHNXx~XzN%_=8I4<4jHfa>ozePJw?AN4%QUsZnh+YfelW%wXa!up>4)NaL&u){X$6XRb^$Og~nw#b^jXclQf(f<xQoEw4UV6lAIn`a#u#04R1BV}i2*^sVweU9tSyygTA?6ON!)FlVSpSsFOjNBtIF`GAvxlKAJm21FFjhpOajfBGFxcSnzcJwlSi{#!%1>>e^SKX!is8(C%8h5`76R7Qt_{gD{)mg$I_(NoTA%;T>_W=~=&CuY^Wsen;ggD@q(igpMbWQ$CA&0Zj}aVW+amC+r%(2PC}Lf{7NwK4U|5u$WN2J79c7AjLS@lnRD#KnuG$h2sc?S7Xz1G+y0x;pH(x(VkjtnMcGLCyd<(VCAh}_R-)DNu>N`0Wt7vq8_;ZsOT_DB{k?F6wF+lk`OIIE~R9ZsKmFwC;f#9<UW3o_&yfkZ_3%KhO=&Z{eCiosaJ_Fi`9x|M4;mXVL+>@q27!z2F@`8w6@x>A8pqTCV`>pa4JXr?lz)uzCQV=@_NIcT{6Vy@bZ+%!ZKjSHTqm7Obyc+P_eum=5X}qhyRD7UxTGnJadtN1wXH9cpn7BE4)?TLe?0c&NXKoXaD{p970LxUrfDtMMJ>-%|1*Bb;g{lP9^<{4>KLxW%p9uwwE^+(?o>2yKc2o<wlpCqtfrzZcH8^82PP$ck3+8%(nr}*P5MmKCLsXI?BEi~2Yj)iTIuNuq-_{hyIL%BM>P#VN^t$Qc#%C-VP~=APH%Yu2pV5{!V2RUn5mK&{1rb;BkKOI=3Edv0C{ZFTpS3LIpQDSwugmYp@p5==S(?Q8K27m^&uZ8xNh#O|_#=*Op67M^XJJ{l#zq^R6)U57{NCQ^K1dBHy20uYPm~9BEF8(!>;CFP&svrEcISl0QBzB$(RS^QPM%NYZp%%7u7|u9(2=HV4@rwuP<IylPedW1{~+d#aehhw1Pluh%y+UdRZy%>Sni)VG{GG~A>i1x0I0?J+=0&^cejGoGTX$|u{BmX4tFKBi0P7)y6*xIe-_nOpnNF)LJVliRHJUvHUwC}dI3io#)3466GZ6Qq+5<<p#azSQ1zi<gp`oAwn(mpEttZ~@BqTGEF9>bV#B3Iv3kE*VV|`lRJ*18Ms&ztZ7OmAD7Jv;Y?94IsN{&SkrgEbGx6z(K^XW)0#i8B$~!O#bkWBogw)E55|(4hN!M!~XVSTA0#G9rW@#1Df9c<D>cXq4yd<GKddzTCW7xLnI^v1Hp+3esPl_I(i&H*B6mFCF8x%(qj9egsUWw9A4nL%M{{`5dWrItEj@o1ozJqS|KQ@W5Ao%ua!*eFL3TfynEybcDaT)VB7!A@Sd-KtDM`5q#8Y~fbJB6y+6sb9HN?$B0B+s169Z+a)z+6|*QYIplvjM6Wxte;{XMG0p^7&GS1lTc$wKdq3=k5I!rs&Hyh8gE{Fr`ytFsK*yOvxw_ATqBL*Xc-;-nxB;Vnat&8C=L<ArUmTI!#|{*feb(8gVoqPbNz>mnYLdUWvxy<+upYzI?^T<v@SycF!K&A&b=knJMQuReWAS{Xe%%v0=!|=WQ#+n9CT=Z!<qy&Fa>AaJ-cr&v6)go+TqOZhFKpJ`zRj-KPgT0l;90i-iGc*xFR9P@)<dB=nYo0cmC4SKgh!S}AqfO=Pur5#ZeO9E8l5LH)x>O3sp%BL4#k!<g7huE)Bh8k75fCkqd+rYO$L5yBi%xLyjkmf)$o#!!#4LXoZ7-~x=-T}MHw9)#(d^-alKugmC~+FUtwwcJOUy}4GcD<b4Fz&<VxvMk{3O}&&JLlQl}O3=iQc>7S`BYT9GM-a1Ift*Q<|G(IS*<{O*`ea)qttQ(%KH=y<J>Gc$yLG{3KOMe!v|~jV048!TB{19xt$eTWZ4WDl-dqVEVi;u7e_*nyPf>(yCK49`$Q;eR;R@tL633;2V4IQiX(m<$*K4<q@x`X9T&}Qwko;@EM>p$cuC8&LNB$RxlNy<|Dx@GCG_1##i{*}4Pk0dGqR;5ueM#o2(hS74#D>{o>G-(CuzMU{4g#2vg65OmvZH6MKQx_Ap--k3SCB}E1r9?f7`5dvu*M4ZW)F3RGIS{8>Wk)Q<01-wguxE>hVcTIK?la;3gpZf!s!_NCYNsJYo@JUztVtis{Q_xu-dV&YVgS68*tzA#`;DELT;*5ldRTlQnG9Yk_E2JBT<EG;5rOg?5l6Ua}D9X{2YRk&4+{?Dw|pnblQ=q{L!)qxNvUttwPj&5@#CYAbn*+#u^t`Uc??5AT-h$<RibOWEJlqSnr(JMskO`lemuLl>eg&gD_WGlj1FBZy;CiybTbQ^v1Yvj600q*{78^cnGwl>L8KV-J@qqbBpOJo4edtnjN}8NOgDaloYa;k`bMcK9c5t>oBQ|IgQ>`@xi!WW>HVy&5m1bN%XDUwD+K!Dqx>t-DhojE6wk}&)%Z`_N8eGl~|!-jbmge(tYw<q9|M#$+OqK0w~-74)osA6yg7)({!wL|B4Hk4dqpPuzV0VO-RqoR79m~sm!sko_+r&xAl$Pz}P}1+i*p!EP;)pygZm`#IuWJ)TO5u{V*bM7vW!+J)qshuH!&N%6;#3yrtpBefX1DI&Bk?_6njEe*V=Ma7fuQoF1o78Hr1+Gxl(3bIMrUd{ZiBG)QY|zzay`g29qh3<NTeSWhnC>BP?h0`DcGl!7NHI&WB@4gw&MqC7xiPXGbpRx8I6w-Mx=N{fBw`?j6uGou{+G_5b74r)v;Sr`!j_i$bFi~!qDpjiuAylhI#;zG$t-r%aa3Ify|XRN4=J~jE);%)V=l|zgPtNVaiaihW^!@i4g?$Kde{GmF4{4}2G!;U(7TwkhrR(&wAMHcCgv|vUI>Q9iba&;CHa4`NtwEPX%9%{#603qAFO@8c7+NOjdG9KoW1)PR>N6KtFMvejGFY)2CZcMEB2yp(nk9>5=diB<rF5v(i1=n12PV`*Xj+hdh6-QM|n=%Vb$k#g2taS}c<G9PbbYMzKeF?I=T&Qe-uop^DM`M@r?}|hSy<-$@K1C{F8tt`8cK#YR#OJXAtN&U_eadZPgjYp#lE&BjTCW!58!MvG=){Pg*W08CJIG2Gb#hC3kF8MbkQkY?Q%7yzM%B{^*SRW7DAS5)t*;!K#@#UD0#XR<%{Z86o$0`XG6tjfu!1=cb71jc9k^~c#;hZK`Jl(li#mA{xvLO+zq=DS2kODug41X4^psLmC8AMfm^^P^7kw%UfU2)NVsnH~Q<}>AX1Z@um8c@(f^HVkmKDPUom?M&KPv_m^>w1u1jWaC+%C(>AvC^>PBJ4`_H%e-$m@W`jJloO(kLlu_lMd{cjdZ6c^3lo=`HJR2d&x>x=GxeYFT``Ev<NT$MXGIP)>Hq0CD<3_sMS5OFsX^#^*2siUOw>{UIe+n6WP#^t2X^HR#f8j5B3Tz+iBrGzOE=Xty#)|D#X~2Eja>sr?&ZWb*1Ipc|sG9CUU?C8c{DLxhQ<%rOZ%O)s6?f0b$M)(?qN&HcoDcBWdKb{fQr-3~Zp@cvaZRPOfmh2lk7GhKTpp=?WR{CBK0nR5wLbwn+iY(rz^mYNNEY3I&MZQ?e8@~?X`EO+LkH9%djoXnOw*lDZcs&s;l@r42YlF|lmoQN`C!NdzN-dp*R%M}faoA$<Fs$-aNcER2zO4Dq?RRrR?o3*r)H_DZ79B^<joXfz8CD!a3ycCfA1)EE@dt(z!B~4cH)W#t#l4Gw$+}g+U3g8~#&7fP*`m?+%BU5(G2i2+y+Tr3OS(mM*M;8s@enfr>a1m}C$J_w{y^yAe+Vuvxb3KX<K#E3*2wVUL|KA5g$5_9!VIPz;X;PMt_5*o!qsa7E!vxyw=crNbt=8^@pZ;+xyOxvT4N?BKIHQG$lM9Nezsv|`_CXM4C<P2mMfo|3szTHH!eB>aalvq;spX3TsGY%!?IRBRT9;o0fnQK}R_jjROGZZqII<YGULRU9BLWpq`(Z$uVOsePFZ%(BA^wJ=TVvLD0UWjAkh0W2=}vJiYPHBIO%sngG$l#6EpdVEf{{Rc_@8GU4o^nR3P+|UB|>2@X?4(3g|#5e8%!|HmZTdL$(j&0CSE|%|Du2^J$4o@%bn~gL?z}$^bZUfs{m-CI9d$7%n_FDCODJQE<wkVrzh}WR0@})``OfwMg6c9U69J5SG2bt_e3XU!;EbwXMSXeC_S6jFfanO#%=7b9M!FUyQ>8y#43o4>L*-~ZpPRq5k2=~&4ww1_2<{HA^`%%L5^Li!;Bv)<e#EE-S8>ks#VfjK=>7(kA%%DK`lt(#)?=3Kyd?(pmeYl`s8Me41fIAJ0XY}m$fp{fN;2hs*43zL!9~F4K#<3a{~JbsM_gh1yZjYP}Me(ekh_1Qp<hH32FjNY9Z|0M5YSD4Id>s$oyh&ikO6Q8)0kur$Sae$e{;dD~m98oKmj!Z#<FJBFnS&DQSUAxFVe)I@%->W<SJ`9OQa+l=-_#Q)=uYAq;@QvTGRLY#lO{z(Ac~jg@-va<2b~@<*}}55AS$!I=S^=loy{(fLQD*lw}uinZ*6AXf~N=V3lc?3O@#W+H!rD`(HwB01)tVvXwTJ-}4Z3z?>s;uz#6YOw+eFwM(h%~8_>#+f!w9HZ%Ko;)nd1!cz57-i)K8y_7srrcN`lPH#=z5NNY;SYL81}UJ%zv$aQY;jeP;a_?Nomp(uJRObqi4$!v$zcp{<v0(Ds|%mr&+@A70}1K<!c#FbkX$;@TX7SMaz0wj&cIkaOS)_&Cwf@ne|;u9<YhX(&*SOCW@@&=lIwLLn`HkDH4C%jYP=vNs>%;fRFN1>@r@Q%jO0Wl1UsOY^;O8CDMATcH`GS#P|i*4Ka+EryO%$SM8pt;{T{%#yh}E~FqTEXLxI5Jz0L~X!y8!QCumOgW9%7ZLdGi*u_-K0-=GNeF?qZ=OZO0770G@6mOtqL0bBtDg=MxcPqNqs9Q%&wG1?6c6+@GNUU&6mZbmEzxL|pap?0o%J84DRE9%X$dmk%x48m#c^0xdu#JM>X!`Ezgl9Xu)9)4R?`!v9oyo{6IWp?1P&b!2P7B`S@)ELNfT^3DcfyAOHu5`#wKtx1o?nfjEsZ?|q@D)|V98YnA%@05fhEX~buItB>{Guc&LBy1w;&CWlPmPv@;9{FqhYsH#w->Ouz!bpC)nTtgu2p8k<shTsvmKxec^w0sN_!uU9vbfwt4xvLY%0cFV6;ZyQvFlW=`2h&J?11X(%h*dZKN)~8OyrQ%O0zO!uQ-N<5fR~GAj;yOFiT(eiS|9JdSVEGSn4x_m#2EF^JOhoXAcA80$*_la-$ym(bIxS&kP=;&xiN+-sb&j?IR*#w(4rcJigKj+c=rY6P>%gv&v>6fQJQ1};H!y_?hYZ@Y3hP!Dv939uqbOA_$D^2+VnH?EP+W?>OX6sD8IY+gl@<oTC=>_%K3-mJCfHzCOQm?jBq!`y2SJ|x?~(70uy#q*`?tnxg)qQwT|3Ia?`0#64=Ahph=^XHp&Rh0^rFm-hMYwdx;6+8BQ-#UX72g8^$Jk#tk64%a%@3U7(@1?*dg>)PS3wwUWiEtv*zz2W7+Nft13QCjJjNA>J`<OKtHMVy`n7QIB@^b9Cmg&ZXvs{1drvyzK8#8@qoZ#Tq2jn)Q=y}L=&}m9VmSr!?nyi;r3_hJF=fP1^*a`Lp%>)#RQ*DHA)Kh_)?ARO3kq&ooiXUrijR1+;jQU?Qgp=M+o0_oOg9}$48Iwo6qzi~$z?iQyK&ts;$pC=wvLBPMwOFE(^#21K?0RBBfmUD{oh}sD!}natB;j*pT?|aY95juUqa@PaLYNh2=1~Q2oc1KN!Cp)_#04);R7gf|a7vxHCU7F<W@_bH1}<lsff)&2!)HOZqfih|JRehXCr|Dqd_aW>#4l=vMhNwuRvIN8eJ8CUSxG2bl=|J*iYXA<$PW%1a&X_D4@wlO6Xi6cSZl-TTQ&L0*m9m-tnjg#aogp~CnNk-D>s!UcFj%*aH?Obe$F`)1LL(9AW+d<2xM=&ozoeO;~A@A>CB~9W~hzMBa3*+Nf{aT14@Qqapijxev<t4(*aiGx1#79=;!QA@Uw3&L&|4rJKdlK!a?OZG#JOkhEz+)Z}Dkm2L+1V1fM(2^G|f^aBNLpE!ssU-qv=e68n_)gH5iYuHCLZ?lol-Tg<0Tq`%kTmul^SNFfKklahdg37dput}7^~D*kGzORs0rJ|@%TFy7}0R*Pqc$80ek#i6N+Bb}HgU^+BLrZea|Nv;IBjiW(Vo=y<dRe#Cc=B-epXBe*kwu*Tu?~G!&E9R_N#b%=R;P4Eg9w>{IU)MiU9JlsPKv9UN9VPpynVXCeTxc*Q`j@LiEW-WKMRoHrkkd3f7grvixaI<X5nN_V|Bf)aIucJ&NqeYMelXh2AZ+(#5iAxo{pwH&*Yw34OI&CNFyGEYf6>rm;Ffc<@Yev=Luj44?JkZe!=Tyu>nCRj-X^MEAjrCS1WhsHNY*mO97q{BXvlnWcx-9J7b7qNV^z3m(S8dx0(`SXsE*ZkdrM$Ssiyr&3}zt*<iLtv`6<>W;4Z!Ofs|<Osz8|U@{uW_<X(k`B;@1X75PX{{YUwHV7rY+?G2GKbvHWJBD<|iV{Q066i}8btwkbbOb}X3VB(kvawivMMO)?g)>iKaUb)uziX!Re><r+_<VwyRTq=`#HR0&7v(?zOL<i6#bvCdALQ!Bk3@1O!8S8`8SM7)y@Gx-{>lHklDfL27i16@zkbxde$r4t0T^OywP1A~lUF?Rc>p>P(lx2@Tt@1j}{3IrAK69;QPbV>Ns{Blwgt@1LbZ@~gnhJGrQqe*b`>&ycl|B1sIG3Sya*53~pLJr#&wzBJ-#OKW1qhyQS@jFwE5%pmw_UiOp(B<U+E{h3@KDCJqU1Ip+=l?wcy<U(5)qORvc3HjFsPE_v2IN&Q19fAvoo5HGny<*Q4am^DHN(?i*LD2p_riOQ9n9di!ii~=gZHC{k<&;gVvz)hgyZHVpaqp!Q(-=VOS)mM^VnqT6kDzxlMmYt(Pn#arZ;gls!Rb62iwes#-^(ve-{~R(<pI8Eq(J&@xSZDkQ}~_;X*jsFg2MNA^mh98t2K%njC;e>yWQib23({Zv*xpVt)ovR+%nP}a373EXxg7=eKt^+i3TE;GOqC5Tr2ZD#HJmhC3B@=C)WAXeHgA&R=7Nt7I5UVx>biV8VnTp^pNLT11j)bOXnAsYk1ps#RNtH2uwa5|vmd(L$$gxBtKI&0eFMPM(Yd|7NFC&(Gczou~&?O(7bu(_^-Co^{Q6y7BHV*Mt3`%Td9b0X4PwHYUth<`;;R>~16tSNKwJI<Tw3NQMjiYB0iL^Mc?c&p!T*x$N+j8)%nr{NF<lc9YyEXW5cN(W9`wjZ+qo563dyPv0G#xHKDsj=JnTI4o7u@djA={hSvPW_~0`7gudTqV+%FG<#)osCWVP6ntQVZEibISp-*<^UO!k;d253^VDJxoA9l6=W)?)dlICP%CV7rp!edKz1(BG}}-AYXGig|9_nZQ`VS#5|my?TmJYb^L@Ah9)FD>`rDzKW*pZ_7`YRty5V;WPDU#$un!e3wBxmAg=8ksTXc6+6&UQrlJSi2<8Vmn$c=|m2RFz_`@BH6xe`nV<m^a-ypFnkZY^if7~Hi<M~3&Z1%U1JP?y>rlOXWW<cIV&T8OFW&^J3etOO*I)-*in1_pN^KMcS%v9oX<Cq7|uOHxzV-B$~>dm)7kFs{S1u{}&|3Jy1A(L&XEVmuy$h`P$-WCJY?#V=I+N@d1GXiO+m;0i-`1?RtP|JvDBo51UzW$s+mz|wcd5T%r#CM9fZD0U-#CavWu&PGZG5-9w2>yMAl-YuVSU&_A;-8gC7>)UriQb)nk?@geVpdcFMxV(pOt}qMWU&l7=xBbqFVFW9UB!;qFHZh9LyW$wM5iboJ(4`rc1yfG>Iwni8i^pJ_?tGR!QBZ?_6V+a4f{%h3{ApB50bqTwg7pPiML5}8Q8;R3Ck(R-<zr;6rPmIBkIQ5SszXzOqyi^t1ZvaO`>$W{319$422RIF?_2-#<+lCNah>hK5u@BR?>JUqUS+!PCqNztJ1hX<m!pe^fCb7!5}TH||E%pqh=tujxj1c8w-gv4s9bM8xDML_7>xAEPr>^-z1q620hZ^c%pioC!EcTqcD~s{Q-BxYH?F$nK~L;y<;$_AO9~#_a9AKq&6<`86w)5!F)-sLUew<bHD+lGfcJOpIiWjsFL%N7o?4ku#DHSZLaML@my`W#Weo({7kd$7geuKRjj7!M6acTJQ`W@X5GIcPu)@sCLk6DEE=uKp&=(xQB^kQU<U2e_<Ih1Gq!;uTg;I+~=j*<RAxQYqy=W&FhF~}G(FZKzcy-z;fa3)oa8-cU>q9t*7smx(sYd{Gm^0P=&|&^=Xm3D(U~s!W%^dLaCs$?msubDi!=o0>{>@=pU08RX#mB1(&`_l+>h$k=FYqo+>JyOBNsCZ2t|7KSANn>Qb{mvkS63-e6}eso)g`${E<Re!Yf9EGLi40DluH>q*qkZ4x+Gs~sj2y)!}2&qcy-w2D#4@{VAEPQD6sEikQbw7Bvz{}ND)u>@<pTwykw5*v9K3aU}V7V?H4i6_&@Ryk?3*Pr2Uy1gChYp9s==T$^dc9+7;4l&2WeOjFOI=@>RccUyPHHq+esrC=9z*?NfmitJa>do{EAfLl)2+Z4qdA2WuPLyOY6w$^`Y3F^nx=qv7>9429rpZg4<~y_{_Xig0B|OQ065bHMBH3cMEZR(yk@Aq6uzM}>73;fQ0tM*aV)yW8*o?|9$$H3hwRi&QI~x?%nA1Lf-=Nu-oAiB!4St;f*5@p8NzodvH{Wdu(IUj!nfQU-%(q)o~nz;KC4%us@cona`@kTIZ;7YNkqV4V!(zz7V6=Y^i0JF=t6ER)`}IM8{?5BsEBIbMG1%b1P6$4&J@O==|3l0-=oe}5lVVt-1VPKpQ!VyEv*LHcMdRXDZR>xLI9EYB-M4NJb6^SG+#rsuWWON!_J%EnV?06gw=&Trj%#q>9i^XB`@H!#7z<i6W;ZaMsOUPLM@F$eB0O_#@*>+0rSf`SgioMP<X-HW~JT!sWjNbp(X`_}Wk{(Aku!wxcL1T{3kb7jT4{LH!M_wLMpW=z(TODRq6F-etA<bU#d(&jcHV!+4Fcw;lhncHQ&ARg$Dft8SPJ1~clZA-;aw-US58qJI3zsuUm%t=wx_GWo3Lo$A)jQ#dbefe|M`Z{TjY(-@-UgV$AZdZ|4>hb@rdaLC#FxO!S9<mp>d(n(TB*pRre{>uV&+dI9?mg0CtK8-~_GlS(YL-WGjyTyNHJz8uq)AK@H%;1?jZ&Z(cY7>-vUI`pqMuIgr>Se9tv(ui1s&WcElj``vNPaBiG2!vRyyl(KYqIwz2QqM)Es5CQkT_dQ<*=bO)tG19{tg_ynH*od9#|QyNs`W7Aq7`kpKcIPM8o0IRK=956(v80g_^cNCCN(;;}m<)lgqOm9>Y>d|32G3P)c@bE^f}3u@rdfeJxje!;z<u2$|l&U@~==g>A2RrtS?LSK!%HFDM{l$k^73+8lQwYKdyYt*u2$@)&7Z)AoW<R^ND<P$$^g})aA8Z;*M!1e33Fq4?cOpu@lhJWRp?pDiY@<m=;yJ?cF)sW#kI939~<^~yau5aa99H~XggOHhLS>|0v+nj5MdcO5FIs>}3`suScuW320+QxPu0Y>qCtOV6H*Y8|o&cECE<-5#TXQUSH@A+=!uqCy~9_K1apCz-4S$@50t7ktDF=K-nh^X40fZgmWNpHw&1!sNlR#`eV*Br!2D@%r2usv0nYOA!B){<oww9UlO3fa}W()@N82nt*XryS78?^koH@3eJo|4S+<1LVqb?`mIe^f7z*=Iqkr=}25ZTaVZ8@7?MdS|6)ECC^kurw@mi!b3C$h-j{hHOo#o5_vEe`N-p$y+<Mn1VIo4O{Q()p!sr`M2rRVgkLG-q45j>QH^5&t<23}cM~HhJ=Jkg=Mxz{{8F;qbrerjDRn|gDZg@dqEbLq$3xB!hK>}p!v@3y5F*?_(lS&4A$=oxvyc-Rj}jc-Gv^zHQb-TGL5CXhPR}#CP1161r{`%4?SNw#ev$<Vx=M<nmV;sn1UpcvoZbxzNpNqhC5nKFDXO~dQRyRNxKKI);qSgf+qnY-L=h%TF+}CJP^Ya>ntav=3SwYmDrIL*<r-FJ)!Q<%FdO@7*LZ{Z-mJ!qnaOcaF$1E9Ec29<ozkIkqlRyX*0GP_I$?^luCiEm1I4vtw5Y`D0>y&SuN_$VU1F;rQ+xGX>5c6=Z|1I!GSl8J|HpgS&RJfyv#UQjj6bf&#r3<~eH4F~rWO#jm9E~je?Mow;`g{Z@iunkTcp=&@1)(-)^fhquN!;xayXn??fvW%n)&IOC7sRO)tegwd(nXhE<2Yc7H>YD_%|C3$9qgcVfb<BS37O3-PHHx%P0M6t>vfpm(p|EEjH&YHLaKP)3>_XvhLcbOIH_5lk&R^mA9LFg?eZ*IdiJNuSefbuk)rjO4K7eoJYfc-aEg$;N>SLZeE@)v$p6?v&r~+oO>3Nc@MAZ>K@J)u-=W$So_tbw%SYdt&Fo|mblb*iQHfy7u|it!!uUvF4JlLHy+1+RQ<1E(H(Na01?g#FL4tZ-*B|nG<$@jIgzpC>oxBUwe-$g_itFJP=IzD34^I}2UfWc^N)L$X(3T3G%`_K(x=2pwlWzp3_}V((6&tyq)82va=RFfJmn?2X`8T3BDtw<6Z~mGw_x8EKk*}tFf96b6NK}w&dYX@G|#%n&?xLY#(0x5&%dm2dAV?4dD=~Z?V?@&I|;%;-zA4saiQLH6&gtNdw0iGe#NJS!VT@icUg+c-S@1A29Cg<@y4mN(_CK`xEC5Y!i4#yuwUg{uH^xDhehL*l24Mxa~$W&wd}Ul$Z_eo?4$$>FL*whw2r$v{@+?_2J_Wf{<m7^+hy6DpSJTut3UR*tLi>l=0ND*|6pyqo+V-5S=0P575hVxlwwaZX4vIPwwy?kxVNZT+|yP}dO49Uumwe$%%AVz7FC=E5`E6DW1Bo6NehuA38V7Fp<RBfzA+~d?bz5LO@k|qbB@KveLCB6;zfFNl&?^Qyx?m|WpKwmw%}?tY3-eIbwN4mVna{nJ?o)I>u4F73O(*9f6mjf9=b^G8)=&*nqXVhFk%K@552LP-&9RV%-UW4GJjw?U3(KdeU25+!M!$2Fw$6}Lg0gaSB{v-CkO&{Qixt8x>cmW{M3AJzD~Ozi7q;(vd~JJAS+R+RMW%Grju0KoAk;?GS;KDn_pKyZT&iNhb^6z^S>(=EDK3Mm?V*O@L`2X%3L@pO{u58tdQ%c6N0uG$3-MDQ5s4Np}MKv&iC%Jji5jw@}ZUXG*P_s-5al+iWT#t!X?N@CP@3n1i3gr8fO&eh(~^p&WZrg03w1NwqvtKD^yL)Qey@Q8W^zwjZAb7f*wrRK!XRc5;#y`ApiqnLNFtn7yvU?_6Q0U9*f7bVs<<MJUgnVgIQr53vX6!>`>}byJ((r6PGOs#{>!xJb!aeWJIto&s;Z1Nea%!Q*cPO3zbD~@J=bW=wj@sNU~HX0Tjxy&n#S;l_}140dDOR+MGZ^azKf_U939(KR<<upJzA441dO!dfrp4t*usTr(LBP<ENqU13Sjr|GSrIC#$KO82f97A%bWDd%+MXU<a9f3R7zJ(kAn(HTpTP@!)ueKUPTctw-h{+-AC{;INgoZm5%F7V5dAkKMH8#g;>In%}D}he~B!p;9Rc5lf(#IDMxs$8pT8%FFTYtoF)Rwq?$(UuGPhTBFgLtMQ;RpCws}EcBBQ`;>g6I;QEtm^>4-K|5rAVOS!>lk#{l>{c-(63r4;Dm9io;pZbt1IhapQ#+MKomLX5ly>TbsZvWNb1X;GVGqrDO?SJG?D^|&swQtXo7A^4hi;W`zFWyaBEA?mW_*M0l-?&MA1+0eYLZA8Fl5j$mc`QYY*KopS1x3rYFzcOTH4;*<*F0RP*6G>fJp-SHwwehBDoVVVR%6WC?Gk(4J!HQ0~V{*@@L5`%lzdlm<)wmg(|(WY{l!`rqTVSrM&jXGRl1-hao~6St5NW9CEOrqXtR?0tsNuPqtlzHYR#f=BG|ieJk1LN_9-x2?VjN+B<~uar}II96=D=Fu_z*_MD?snLd{#KY6%MzOqAbgP{C~o{2jJ<b^`{C*_{PDrS;nxJg{2G~2KH!<|SvFWcv-T}qzqZ^OTKd>fyCugug*>5y2VQg~M<8zvcp*<5G}cQ{ElG!!sYqXZH%XrV?A9mLS#haxgCB6EUOQVNOt)$)W=%lg?Lr{m}%+)wS4r=+;bNgdw_Be$b=XuC*Jg&3%`PfSisq-cIB2~TaA;`zdq4hj`I?UU%(sWVBulDN!jD>QLBb?D9dvQsF)c})zX8}w17TzWcYC&XpSQB<~yYbnu2@s!9B2+dFy@Y*W7qXL>FD_Mpr%`hBKOkBiX-rg(EPVM#RF3DsNOn^D1;Lgw#<Dt&ou`|BdqjzphsF6NW%8Mpiu*y-c8daaGa8V<Tm%J^Q&duR`P`gQ1*sXwNUu$1Jog~pV{`Pj-($;09cH;R7ts>9voV3`is9`B?Ew;OH-jppaKesxoCek)cx4<iV0k;!f_ZDAt)yA}Hll0QnE${7aKRb)Zp-SKa8ZWZ57wJtE#(QeD4o<@)ixZtF8wIo)Lmv5ZDZ7;|=az@*yN9JZCPJQ+5{r~K`>iLH2;8mL7VDKDU>?+2uh#c=*LEk?a(A|>$78EAZ~yPTr4DENZoS)KZYyoLk|=2$N=x36q#HUP<2&^~M_+pubE-=M#bn}f6-G+cW|1QYO6P8rKe_j2w~xK9(2era8Jlxn*`DQcwR6jwi=X2$K7BXjyyl!ga0Z7oYrSEz^Z&#y?`-*{9oONfG=Q91K&0ozwYSJ^rEja#6qP=<VFb~Np82X=F?{6tceqyX0&W?*!5{B(Icsh*DO|M3F15gl5(6|7g$Yi~JZhKg{jcM#+}O!pKUaK*5*TC3@y+(JG)ekSy=<|Vhlg97tt8lnLsI8^#+H-st&{>r5zZ!~FoAJIG$#<qvvxUWC;8l2jwE}2dFj9PK7V&+T(hos+IlH*8Q-5Z3tC8K65`n@5sR`|EY{!0ELK<lW(z81ZmWZyeIyl<zUv8|To}r!`%^ugQd$^V<bOtcPN_BFYegcO`MgxV!QLq;jC#I9cg6rARl=CN=+gGi{5qD+y<M7~@4*Vg!DBLcN7F!b+$ERsNu|DfNuSclOP%dFf>%@uu^q3@hKU>p=-|Md2+)BsNp)lc%sD`Y89);i$dtqeD@5{mq$%sTm>$zNdP(av*WGc)7>P<P1j^LvjYe6AXS7{tT#{zUm}y?TV4Ym(pasjcA@dlSr?$(b;mLs1HYju!E|vozOQAMr44U}a`<s|$x}+-vOYy2ZCArbFkEvqr?Ru%)<zB(m8#Vn*N<G@$m%dU*+qkm1t{wCrBTr0H+QrUoo2JfJ7j}c*>OM7>$z;J|uCx{AzF~4vC=cdyF&opePn)#zal^rljaCc{Eo={kDbKR`!7jQ-qZHCe_0#OM-i!0Rn#=y;_67-)O}l6#uC6?{6o;(t<G07pwJE+xiaEB4#Tv~}o=P5%tEOvzE2UM(<XH+T^BPJ4sf0Y6)SP6a^f3_B_Qs~^l0upvaNIl8A~^^ubwm#p3}68un2iAXXK%5JV5Ej&Uc#xxN?45aJT3%+CJl@jVuKx|Z17Vu(HDYxo3<-(Q6mL{3S!8S2jI@&L`L}0z??=1SqRiYjrPk#BL|ad#^_NBrIb|T=%{fdV+xBabd6jt60GB8+5j;oaGSu=2-2|w1b52xO-GT78{_CCN3QbtXi_JnXP78{9?xhrNjw;Av^VIgk^3YGg+@fBlxd`?S6`gLdkkSV^F%UNL}r>yV>3E;yq{GF5<)1ISeG?(9n!YC;8kaXAoo|(`V-fm8?4;b{6=p^@W>iwBX73+sr-nZx;9T0_UY{M2#5XUqF?{3<D!sQ>V&f+K^B)Nl$nUaT-LhobBsos%S0S;*$wi6@!TaN2!On<0hDgvoRCb(NVXlMe4<xtCILn#M7^8x7k7V$uwsE}Hi<|^gF@tb{C70-LA_1wsK#FFp~;%hXl%VZg5q_<3O2wP;RYIFU?GGPv}=WtoRrQ=;Kaj7IWM7y7pZM`F(i&v=ptY9bhP_zqBaDgg&|RtrcX6W`tegHKMoQ@2_nbO(veyWxjQyp^R{g!IQpTBJhuupj1_+N%5GMuQbBF2sJuEmKX2xX<usLsSuD4-tQ@nrxL+N`UvMvKKtW*`O;@*FeW@CiJnnzpzB)<e+O^c2<~mir*v0aOMAAvV-#jA-4KU|ioLX?bpUD*mS7!#Jf+I2w9LQ{?xpFI)|1u;)2kAH46WC2j(VFa@4|&F^%s=7|E%+mTL~6O!iPmj(+E}MtJA2Zc)Ho2*X9KaWx4NBl^3}<AxTUtem09-HKQ>v{kIM06-d3zpX3lbG*weYLMsJP&LZL*+JT!>FQX5V;D&?N~mismn$^3S>+UogcADGZ_stL-&6^;+Zg-&62KmKXvR5;E+0kWy6bT|4fqX8g*0Fyuf7#fgBMDmbKB9i6d2Q&i<(T5PEqzEOFiD-_(Fw!8Si~<8AFat2a004R%Z%=9bxIUU>pmgbV9Mj@pc-S&gi;TA-IS;wAKJ;9evsXytL*wK>e*rOdU!GKa)4Qdt2SxOyV5Ox+dz>W=L51Wa#^E2sgY#K<FAx)NP<?kHAZx^<MFKmoecvFG(x<gR4KM99m}fw@G(vmgn48`5-{>U8?nnxfS1V3Z3ngc;BijiDjti~1s3DmyoLhX$RzRmLKO7;_A#veIHnamAsM{SAy@rzsWpn@9`!TN$ULc9-WZq)P{3cWAJEh53zd4Da)ShPcF#MMmH`cX)@;KXFg`Y^mpNu>(@c!<p27^o`k68k<n&e?s7*SS~<L%X3f*V4l@K3(v{e*ViAP9NOM;vbrTK26%V>87qT3ae(7~5xoXvwk=?vq9YPm9aq^HQ?=QLyD3DT4DuEz}eunm`_+4GJKD43{+gITH9_A1hw8=GC3!V8J8c%GZf^^F9S@(?%k||JU&`hJUuB(k}5$@0pA}AV%(hU@SI)WkYowTNU`Ka|b8($PH#<0JFXsW0%FZtbk(l-5igQHAt){(&Z|ix1grYSEG<^0pJg^!4qT!6dR9ue9P_jBlohJUp8v@U;c4Uq8%G(E2bo-6&`$?63V=p=k+o3_k;3G9SKdv^Eg(MB;1M=rjYneMq@OEsAfMVBIa?4hq=W*X)lkDxV$Xg4_G!#b_Qn8B`p9h2$O?c{%6ejE!c9PvN<G$A)3i)@>$hqn#<r~TOv{DBe9B@NmA(=*C)Fadot2P^FbVHwZH+up@m(1m0Y;%VIav?lo!c27egC7dwVSokYRrO#*e$ajuqur+`8|Td-$LY>y7rgKWymCrm0riUSF)M%E$eg5S{snl93l5uq*(yN#O4>5pQ{C3u!9M9!bA;Bisw2T7FP?H-`3P(fIgw=2H}Zs+;W6mt=2k$SDH6I#$1FNw+lWHB^uZV7_YI(>hNWW%!aeq=_;b)?C$g=hFT-v??vw`F}i5JOgcA`eK(UQ4qVECdH|ZC|yJC8#i*CzwtgCm34PD_$lhwf&?aag)o@lBK|9KPl0+rrr+A#?+4B}qD=dj5dvkQ-V((94VW?;L?``3BXr$(#l}NRLx;hmm691Oom}JQ?X<iO?1l~?F2@NegN7{WgbfB}8#&{%p&u?FyXd@7uSAO+fiV~>I8riWNmsXpP#o*+ct24bmcxMaN$R(IR>YbYK(YWPgU)HS97M)Sv$FmQry=~GM&S()24VW&uqzTwS+&A+Z$=Llu|Y^2fjx2|DJBjq-~dzN-&3Frd0B(XkZ<L&3^`1s3-#|Y3roit^69qN!y=>vghLyETx2fh*JYX-iis~%olpP9XdT%UMyCEuuc{9ieV0|XNY_Q0OC{Y0_kv;Zk%*JcE0lB4g4&7^N3r8Z0pJjXWH3hcyZylAf5^MLFmO&hPgO@h)QUxV<&P}9@gYQh*Furs7T%v`ee)od#QEYWdbgbt1sUKbeyfUtHY^MQIY11^{Xy<O11hzu7xnzze_f4?hO;?9xa(Mh6~6Ofu=c$X_SC%aJ26!>Zva(voUXb)?CQhTPlwA9yVDBPSMAxNMtdn|g9;FJLQFbndM#J3_d?_9HOak=W~Nb8v4l>%{7D`VHACKK)Ebd<G{Svtb1bs4HEoaDEiw(unXy*#neRqroZeVcO}Lvl2!mY5S3jlzx;Ew>$roAiFtJ>(<&zwhu#><9DU(3}%Tb*SYosf*>~Oi{*r_Agp&z_FF#~1(((a^5k1tmIKuov+!ec-k^?hdkwhES^^?bWuv5+Y^tXO1%Z)$~psVZt80mu5pnlKmjt~y?aVE1y-VzKdr1#<mz@7i=LT&s)RJ~0k_Mjd}4J{W|3NXrO}F$P%P8+h_6QNu?-I~rYuj_GwiSu-|(n^x_@gX0IahnKzFc694(yrr|tHs`dg0aXVQ1|W_;6Y3oEE(L3ZLc^9(^b=fqrHd~}-f*8CN0yeh{9n6H)k}C6edZrlAlI!IEq8_-xTJ|PFu~t#kA1G&&x@x9>YBaTq91(DSio*f-sYm8ks%m`gwJRb{JYzp7)ECs%``gaE!NlOCi=&)<|O_8`UDo*j2b{Sh$+VBdb}3XaOzr*R3+6KY<IL089k4jLu|(&atF)()|VMgW|9?iCm~0-jf-?BdfR-v00q4!q8q?cg%*#5S&SR5horC08?3kR7`vd~`+MvM`g<5R1wSO9@x_X`%ksw!ma45w6~=08uGQu8fB%EEts%@<>sT1(x_y>B0KdP(I4})O(D0Q<AV6FjSLIexeLn0h?dv9|&tV>pxtNzNS;C84N4*DXaZepp`5k~!v@+-bW<@_GAp#ZQ%m-l?_FC5c!!?Q80y~M!L2N9(m)#H5aZki*<vw2BMU5{SmxO=0cvGVwjMy*k{oQud{tkTU@$!l5TW$5+CUZKg+l9>F#k0dIffrnXK?yHN>Tlo@P@JhX0VLCd5^6ehJ5_XxzZ0c>pnrwjQQ?~1S2c3R6+(U|Fht|yO+jG2>5(`B`+wqC;zDMW=1H6~gKs>I$dzT>`Y)qagYBLyNxwYCNofdsD7T+;v#D4qu~;@)EGEfgNK|D;jmMpr2bB{iMgM&*K(&7=BQQU6ry7zHq4same#NfTY+nF@HIOgxz*Z^gEgBBylo{?=>E^{dJkjxq6i(8h<NsAOPJz!a1Q!$0RBAcF3xrXdb374rA5htxIC7>qX`OonhiFT5o5>jcZ<BypbCQ2)^?ng6Kldr(hgOb!s&fZ2I7GQ!jcI-`8L$(-N%pGQ!&%Dn<yQBH!!nXv+hsn%yG5+enHWW&!=eI-)@>fIuib`h&=MI*+zw)iGra4;f-wguCYQ(Fr$GLs%w7UrU|#O}zbJgHj2-KAR_clphFJ9rFzDLh4o6CCe8y^-^o++35Ar50$f>GU_Kd`!sYk?NY;RnFSp{en^YMUui6GZ*l-vR)K064vy^4aW)6=!7R)1bI!6a%_zSSqdK}^`&JOUD`ART>a^}n)eo=2C-;m%*c&*S<=n-&uos-E85=`w=<etL0GsY?lTAU7C3S&?y_4--FfPmDas#HO=QO#JWX>&w?slm|}VwCZvCZ4P{R*s<;+F4r?*gvLep!_|3rPqtVIhB}5YM8b5>?<wNNzLc}LH=*OZ&`N#f`@75!;cybkZZDc+jCP{pWM<_F2v_y}Bn-2U@zl)cYHMk~pX%BwS31$-h3XV5p#|=rW8w5V4MASl@x%?$6=n_w#!B2nq_+e!TIwx8VC_SV?(7q_EZcyT+llfxl#b58m@}SE4>b0IADN^>mE+|zO4hrkWP<s2lWqrbm~a=*hM;vA9qbV9sYZ;D*yl{KDz(3S2pkU0HuWctH+@yK;-Zne<sV=cI+Cc&@FFtKtS(#ywHs(0RyU|t8~Ynq?LS>&(5g=XaMl3aLa>||4Hc&;obYVi6xU%+2<7NaxYNsaa^vBU-blu2HJua3Ey0yX!|^_7JBPGH*=oHY*K6Lmf0|)k&WIwhTpf*39?+;O)y2TZ#YY(Q9}2ueHlqXTL`Lw+DN}t(fs<?shi6v>iZS{I`?IZBkC%=jdc2MK3!(!wG>ba&ig~yk1)nrrdwS7B>;!ilAY<olT3<O>j)VIZ)T)mQcmUcUr_XJb2oo-FDRSyf-n7?y^H;2^-#d_X)F9ivWp6WlL~1%D&+XONm<)B)DLehlfULm{{8C!YXGz!{voqEx*4eNpFUd)1vi92{FG+#1;{qO6LAE1mb_OPL3$`qj2=8GfU6E`7t)Ber*0qV9*v)VyaIFfs8l(<OS2U3AOBuy=HhKbQvglrrrAJ5ACd}MuB61KO;6^sh-H$O!qCW&dL~S!yj*Xj>9Gh9dn8p#HAFvw;xEw^Wf%ou}aNGa6le2~TNH=JWTiHOllg-y<H?3`>km~v@f|v?b0-=Ie_`}pujrgRUo=@bU0Tn;KQJ2;!4W+|xB__@gS&^*&gUAP*gV`3U%yacXP{E`b=AXn>53TV4#IHmS6*0H)XzOe7W8Xx^6q-Ak&iSS!yQi|bO{)7*y~IX5tCP;M%Fp15onBIjT)>X!VnAsi5h&fd94+leZ)1*547~xROLM%zTP=I#tL8+2x?}TraKq@mbnWe(n66_|N4c8jN4=$^UQ(1%`zK1B-d;OX4hipl1yATzxKY|wb9?_2|4@d5t?NNqobSx?_cmo6^&C0ohou#!O&X28cBmh0shxhQ<Y+<aRbys*kYBz_m1p)P`OBDZciu6VDF|XM1Aoh4GUx4QrmjP@`6ndRn=EZ@e!!)}0v)1$eBR7);-!b|rP{)>lX@lEfVZ|C#6XCScS+UfP)hQnN!#c@C@09Jd)dT8#m(H7MC7<i3sRoNM+wM}(1}Wc{J69~PJM6>@5LWOZ8}-u?j$0y)I1&A-1`U*JB31qHNrZkG2Nz=Gu$gVHOnh`q>4kwsLLihM5p=fgaa0If_Tuugkr`Q%UPn!wW<%+GwWCy6;KlLhK^?SZCW4aj<Vu9e%*cCB{#o(MD`SWF1g}qi&#1y$;Adsz%Cc0D*=2t7wH-|_n}96?}}-$?@=4o9wSBNhj|phM$N;7@Bga@KCCnJ7JHW;z#5$QOEAg++PwqXCpwuOI)PUdL~<tOJT<Le*GbbaL6zMK*J<~kiZ+0G+Epl%u*fa^c0zNgy3TZY3NBVjHa@RAj!g}V6x(N}>(<=k1!k0(R?MHeSDTnYb2N{UqV7sr02h)d`p1Cl1h{qeBQpCO%o@pU=xFwSH{-VH;h=zZa-!pKGP_bB-*&tl^3DAmpJe*uojo+M6DsM&!g&hrM_26tJf@Q7TxftQ3UC!oDdboMi+Aj=2OmCzZ6W<+PvMM5;Ck#-E3zh<D>4{nU<O-TAJ?(nq#w2Kq?}$F9DG*U#m4j<?CXg|Ojm$$BAC0^LbVJgQ^JKTgFn{8%S`I+q6*IbOgz-lKdiqGf3@34-&+e^>&0tFqc4Zr{!}y0B>MHME~Wf}{OQnjwj*6BXHt+fm^JF4vAy<3y1J|YTB~oJSP5uzJFt==8yfD)=};H`L=BmcP)Oe406@v26uA}>y3JQWr~r<siUU1`UmCS0)e~7qK`4+nzRKxEJJI8}1_zjbsSqGfrrI?1WVuqp#2b6VF@4*F0Zk-Xb}kSH2gn<^!|Z7wJe-&*MJPcSNmznmq9uBFu}DNoCLJG1s{<D!+Dz$7K;A=X1zH^BuC;bB{Z=>C?Je>;+=(j2=}Ucl;+F~kWe@?<gube(43FRH=4`o94HlJ25UEgg9QCk5i3ZSyHk%$~`O0lvtyHw<^Q<i<E9WcV%0<N922klvb}w?UM&_ec^`F4qVQlt{INpRq^UF-kcxAEEh!A`0LC?dQR>x%kW4Hbc5kPTZc<HY9PFD0&Gapu7n^Gs4WRgi!-<uxMn<Pl_-0w_D^5^D>v|{0C5gwwAp2Qw<t^6UU$~a=zKJuUPPR2_=*-mJ9Fu}UdekfnhAWz0tOM?3)J@(7jDzA|pNSCmUOge2>@4k%iz}UqYviNUMXc@w`_;w{v7tX>a_(X(ZeDoF`n9tQku|G+eShV|@oW@niZ&9juO{4x>V6(`!?Kqt6E&i1lCZgLcF>lCRIK$i1XrrZ7{c>0#0M86ExKPNFR?G$5=!@*nx)7y*{r07)LM#R8N+CNnl0fq+(s+PafNb74DF@&-!Fk+oQL_9p%oWOTsqTN6%q{Il+T34XsxV%6R-%-{((O;6r2?|d?z0(8)j*dCKWK~=IetgrYgoy0z>0mZFM|Dix1CWIj6VFPpc5WFD?%(nk}SD|&9W@~8m71BvN=3ywL?EMUBY+w9XDVHO8$~~H#0t5uAEfM)y(OOyWCLsUUHBp>_+O2dgVtNs_xMM(;Ns1w?w7(nHu%gc16v?&cLFNS#768rxO$}X_{8beMik-2U75}EX1~Fo&~)l9?n7hQS$ocK_4_b=n}-&VmWD_h&<wYkx4&c7I3YkgHm^7!n9Qmf~{TdGf{g_uuDh*o=}VVq|95}ndZ~Siq@~5-SnP7h-^T$k5>MPf&4*-43*#fbdO=doPn?C&3f8AiMtCE5T4uqoCE#Ec^!!c_g#><eXW9ehbjP?(cCFZPN#8X(=!<Zw(TMzM_P%0_X*+7-0%B&Z<O?dSw3f<vD)A0XutLoRc9-KG9X3p4I>q^lpEuQH#mMMy{^-Rn?i7wlO^^8&6g4RL{w;fF)?oynRevn=jl^9(-P$~<B17e=`pThH{*3LOMw@5fv)Cm!yJ)L?VGbE?9K3cRU33O<2fEn@*0g-<SCZS<Iwt9LojZzvV;_bZ^N#=5htL(W+2UE9f`-HhDUMkw#oG68gFn=hE!d=N)fI)Enl22E}Vc8l>-lo^y`iwP_s7RA$O3`1cf@3&zlRN*m%7lPj4w$t%EppNl#rs8Z!63O_qOPx;2b=ca)ltZy;mPQy*f2vp^F@QgP9wU9fs?h?k7w2bqgF>VCI-3<|Sr9s~TlCP3*Sy|klTR(j(NCzz$k@}yG$#AaDM_RMp;dW*MpGqcyeRNy(|&xm%|LX9qCu2z%xJ77;*7?iW4N^5eBkTgTs{Xe;sCk#|g<qcfTYZ51k@&Yv3X%g<bmBmcOUlktRb&9w-%AuV;PB3|>D8e;c;J571EaA`7)QVi~%;jvejaUX0fCrj-#&;`KFvogaN$d5_Hri>9(7q9}%wbkj5ZJ0U*IV9d@iI-<e**lYC1!OktDqd~o!|D=FzM85-d6<liFMEq>N7SB^$+u;d4t79k|mV706q^#&|<`1t5}4`m-krnS!X<~unBNUSBucBwzfeMsj3Js`{q21#F;G;>-mfFth)k2^8ljvT78^O>`{`~JtK0{szsCKNVo#EBjVbA6Wfj-Bcj9KY>8RBvWDQPA`pVcJyuM^-AkCn&M5z>E>6cOUh-T`Q}{*wcPX?+u>oFBkW5{xy}q}!<tug|x(S|4x~2Ib!}SxuhTC^-TFlU#mtOr5cBF+6|1cVWl-S4&J^XUg{rJ-vTxZj65)tE-uCkZBE9jT}Yp>E$nc8>6_lu&H|A?6NC!+EE#AG=rv3{yOLDoi$&X!#Fu$O0nHYplhL#ep$inFTMf@>Ios}BrzdWl`axk`Bn{IKVg@_EC9IpgOwDX76+>3w$gl-HAD6&sOS4*wdzH$Ww>3<ng+yqM}|5{zus1<RO!391ehDkF;akTUl_lXz3^VyUqtz&k^^pUe=#XpR9*pW<Uct4CeKFi0Wo)kQVsi0`sS0bUPyCaL5M86B<=m0pfvuo4W`?J%e!K*_2u%Ly^p6-#Ny)Ht<pLSpsJPLP>tJHeE7g5;>YGwcHtS6%6$jh~+2k8y{{k4b$ECyc)ntTF}JkWm2jLTBDI;ZL3PKE&TkX`kq%yIvien?V!@Z4>&?5J(vDU$5QFaX~@|TB)Ig*x+guJRhkykIwlysaTC3_OdwU=z4)OxCJH2^kHSZv@If&DxJh<aEWz!PXncQ;t~|SfC!%QH`$;8TbNV~aE~SD3_R0xj0E--OdEoe!`Z)%bMgC9(&OrA5RZMofM#ot07F8SXQ^6G&u&)5ra?O>$Dj9scL;|30W^*l8+Q<(H%ryz&=MWj2_PwHzP4#B{vR1h<Ur$L_ai;n^2xE>HHkC@F8Qok{5|}?St{X0T3KwbLBLcW%!n>Lq-VT`jin_hOTU5+`?;?=Sz#IHl_O1zp?SoakbDx4s+S!zvc!76MX7)t?hD-l+%uYL=_k+k&5Cj|X3G$#d)_PKg<UjdkeOd+_2bhO_tfEg*fUJN@#J~`iSso#G>;||(0QeSJY~T<vyOYv=m2oFm;O3IgSKq=U(jhg_1mkli^`skR%PIxkOKRalp`3$ZiD;`6-^lyTgp7g%zVUQPhJOnL~}`V9N<X8jbS<Gn316w=L3+wV3u>_OpMJd8fYMZ!x}E<@m63Cu#ilkV|6!}NYy(5SahjD)2P>L^yGsFzzq8V3N>e^JEw+!-vze)$GfJ>E~!v40LWI7yZDlKa4;52q+QADC%Lc@ALxn~et<d8w;kCP;WaOipP3bxt${kDA2Gm-a5mPa0>n0TR@7C2Lw=@1&Lj9#zYmT2^poJljvsqCNf}HEg+NDMw(&_LP%3=!F;n|HX7(P10q2VfMpDoVxR};zg;f*$KS!k|o?Z6sU|}~*2bRYmZkx-G%+e{DX(CJP;m-;^9(geXE7YWs_UOB3og#0~sG9*z%S*#7bR$2Ef_7>j*<U|Up*{#qNh9A;F$`1G%APpbSle*t<)CA#&v3a8PNuUaH3?i$E2dh&Yv;sD%i!!Bwp$4P1EaFhm8Z8ObSWfc5w6oIPtu8crD>(;FJfr{aiw_S5*_SVt5(*6D<~a3V9iVa%Weow1Q<)Ibj^*AveCtMZiDm64j5w+AuYp6PCW9w$qT&gMyO?wNSc;c$0z!1xp?~lB|MrXMU;S376+5yGJW!JPZAzwwEyVmiM&qKu)K?}q(~jJ;yAzLY)?BfyGA}{DmY}_A%{?}OHXdOL(EB&-=y8lU;~6%e2j<6OYyhh(MeaObY!x1SE`|s{nVpS@$$KRoN;w$i#~&_`e~tSeOqY=XL3443Uoqg*CEE$yGymrd<O05X}S<jwqdTrnJ0uFfUjaY`)JT|z3q;FE6A$;v3Jyu<qnH#Ds!Rtb_O_S4CAQtbQ&8J53tx`1-a%f0z56U`sb3}EZm~yC(e-+c-PcqTQrD~l57Kr$JUunM!Ibx=2KeM6CD}KW|Z}F-JP0RKD)*)d{R8&Y2Z3)7(E5{7y`2@+l#yiffcU+w>tKJKpH=_4kKtnG^Hhag_NO_MCA~B>WGlM{qZg`1DY`HH{XQa8wcEh69~%%YDCUv^LSNMb3PddZ`6CjEQ9Z!`?fLnuz31zPwK)2KeN^Ba!M0oPcz+RfmstIR&`NiBG=u_#F`~^G(SpyWJAyxMOEXUlLm&`;fhWP!x;G+8)RzPON-Vo?I&+^m?{!ISJ`wgftcgADVR~pv1SKQe#2bKtj|=?#@Cbgw#}iy61lF>et2kJ=uF6r{rLynK`d_+BVy}H;JX432#Ld1T95)vo-$u>h&lD23JvDU9Ygw{<3VFBd#r0icj#y-$K9EbgG?vi6dUeVqv&|f&2w(2fGP;PY<+=WGvqYNVnu7mInI#ZtiN;GT>hNF$IK(f#*bq4u-QYXyz~c(n%p0<Ny~1XWTY^#D&-N6HCOJ1C;G!$$(o<5>1z94;H_#3P7tT5)?MX$Cg*RaxBe0v<lWY6zf}*8-fLHsJjflc=D#1LyfE{QSXvNa*m`jnYeCmwC=@x$<l0Dgz*nP2yc^d8FOEK*M%F`lP)hQ>DXhJ?fKhb%hqXSg93%icg501faFOi<JzZ`=IOZClAU8Lk>lcLXznCX6et4C0@CIJSdsn{FvF?|a$vxmCq3To?fVz@^@JF{KvpEWfoqS6;mW_$<%{S(0P)aAHWR42Zot;+(%)blKbc<o3DUW@oXAXQ5)aLCoGZgj(2Y!!c=nm|nsg$Zb?IfQ1{2~MbJL9t>FEC|^|NPyuA+8gzjne~A2KG9bT0}#|9#N{>1bQvNmle)V>)UQZT%mTmF_EW&v3J(%Wsh!c{M<6m>Rv~S9H)90AA@0OAn?i8&_GNWJC6V|6qQ#?7UletD7m9$CH=v)jyEWO`iFx$r^+v#nY!9=i|Jw!|DFWeOA>)VFi0Vg6ib!?@?JS0%OXS-g||~%)bcy0+EjhW@*wz#(H8yOi*hC1^*vgJOj`HT;XMcXjBAH!dRV(4CtQ0uAsdu#I|BrWjxNl4-U>X5yF(f(SuF7G=k8@)Mc|M}@Q&4xkK!ZKT9xbB75*{Ny44_(8h1NKA2fOLL&Sni9@q#>2hvgE)ZhwFm`+4cpCfmmjo>^xMr#DAYq2Il=z540mk?s;Y6f!%5Zhl6U|NNj3pM1mSSN69T0%j(1o=`pqP}T)0K-;5CWAFc%V7EG-GbF2D-qRtvrJy92VJ{OdHOVV*jK5jht<X?LSW{6x}WcEoQrt{&GRLXl;M^!c;9I)Mu6kFuq!A&6vcTg?$LxutWFcNe7u@&h8w1-ft6=ISTbxK3N%1jV4~WF`vo5FBhLZRK+rj|tDXqEW8*nw|3*lsDl5rtxg=zP$e<A%*s?(ow-*TiW{^<vnq(90@#E%DKJ6E4?dB<$ke~*vI6QMT0G*ICLAb{}x8a;p7W?ulr!<|G>?&Pv^6);|{q*H0ErV2H@=O-;hI(kP3Ee?5BtPRZ49wVt2e4GwznPgoV8C#&G33brFgOtK-LBy^NUG<iB`dsCg~qt(_UWb+4VYKbFMS$Mnt0tlGuRjRivu9Rhe-}NwM(WUo<znAxS8BPW^BS;|Cur}nKoGd!3#d1`0PlUVGB6}cL({M%$oE-!eb}Q9~71`it?fb4)*r}Z^5MwaS^GG4f8x2W{k*_(Jk5Vt1-1@lY*WH-#f78%CA4<W7}=Q0;MsfttoE{xK1s(H#SCp8$CYS;tl1fp?H-_NC)*`DiO4=um$Qgr0qGY+SrMW_dUEW7{aF&H_u`(>FEO~V%8HnVUx5Ql(A{fC?$v^<!NO)lIig6nEm)V>L(=pzi1N9(0vTfhKm6%&XiMQK^l$&nEas?i&vr3HV-Uu@|)RNm$?W>uz3q<XDi}{{rHgjeKY;c*#KCiV*{H28WMw+H}Be9&Nr=3JI!%?i^sI|)d@2ET(8tF%eiWWrC~^^)XKq$uuphA3!VWQR5T6<y!Y2D#l?`z37ajny<WPPHKtn0dQr}Ff6S2%$)Iz4>?L<aWTZf`i0KZ^mbOI0J*IRDY(TSQzNS@LDV>062$kE3cCMIaWNe9^+IqB~8g8l27#m4JRYwNu_}<0dVHfc>r&A6Wg(rr{fKyzZQTX7z#hWvx8q^G%X5^dO-nyq!1<`XdidI=NuB4<=J#`Wuv=?fY4e9&z+h+TBIHfqydTs<L@GT}7iCY(MB~;FIzivcG*4cs&Fy4Vrx+_-s*b1%VNSL&**3_2CVVhlUphxu+7P>1ItXz|O@`Z?!xweGE5J?5nz2UTj4<AQg<G>G~tMIqZwVQ5ut5#JLr{y@rrFy5R2?u*uSvaM8v_9FE59>9aK<(;{=R*iPH-|*;8uMNPyBZ*iO-Qs$d~UA~+^6~rpW|%K;+$qfCU#|h?AttDGq&V+V*3z+pf10MhFfdVVqc4O>&l)~>O_TDfG940HUuG`-hg_jTM<<lqd{$kDS2`bc;oVi*VJgG7bn!)%JWXQWVoCq1)6-*%wHbMtj;rMMr9^BB2CTM;_DKghJ}Y(X1y-hc$5Sk)FbawemAsoUOY{T#YKfk4YS>~^*jV{09K;qE8Xb6+-UsT18}5?I4TybJ+<LxrZ;~_a63~iX*70h&abw+nlW!^XCTd({5AonHl@3^Fv}mXONn~_=^Cukvog<1x#kg#41o}dwZ#F4+7yY`>yiv`m1?HvjB8*N=ht-tvYtUCwkmXQn7|lU%PTR|4pGpkGynbdyM=rB7Fby=DCkQxI0WD_-r<wL#gtAL7BN`41$`3|+$+wDor=A$cOG2|kIk@2u+(zdKc~i7!X~<`-9SoF))h3zXf3-hg-i{0mu2Nrzl(2+4_mbx=dhHow9kkj0q9T-%X!R6RzyaC18sy}Qn^K?l%<JxRNpS3zz=%`E%Gav__U8v2EVwzqEt>AAJWDUsBlgK#7r=G>mJHpHt8wU45WoO5MSW}`s5X=QwPNSi0dL(oln9%t(3mE4DoU@u!TrKmySGA8tH)TV#_~k-yPJ)2%-m4wLa1kZ0B>7FpRt17wdtL_qh)ERmll_@n(5yIl0r&PE*FJX;iv|7`vOUu_d^<sIO?EprDUYb^seWv0}+SfuGiNE0F8ruk?Dui$6-P^(0p{xF1n`+o9vDtguA0M4kwUkw2=q+nWen8#M06I_uT9lkb&lBW27u=%C&%1?|<4Dg~YH$6Pc4XY*l}HFr#WZWXDjgJP@N#bkRPvi2gUeHdv5DWE8V5`o4>IWKo?YDbPw0M_&?@74j_)!llACp+~dq6CqJJ>^7>z0Nt=w72r|qTy`4GIbG`&V%0XIQDm$SF**F;Gy0yhbX5dJbK($!$?P8H1TSXC4L~>%i5ersOGz(Y_iibR(f(BtGgj;%#QK%=xrxFgdq8Fa~j?*t^>GSAM?gf+G;nKvJ7ClF9@cyv4~Q)fp$bddUE<5F#+GnqqQ{ESl`~g$=$p>(vEzS2$qG%<1vki|G#Sg&i(|j61%e3q1C1PMR6@bFe_~hiXqb5YDfsdfQcbYsr|1{xEtIaUb|R_rt@@WPXBtWAm4VJ3qL3LS$k9}r!vvDay%dVHQE3T^laJ&D0dL(t)5NVO6mG=5%ux_FwOaF)%iZiO%I}uI_If#bY{Cg*va6wR~}oiv4i{^+Blr+0jZ9RlwyYd>o->4XuqHB%ExduG1H==^h$(siW+*lH3~IwAh|e<fm74rHTq@_nKNDOaHP;-cLD`ka`Gb#OwT0aN^#$9Bod*`CV&U=p+%?0g9CcbR^I7hkg3KPqW{KG@G#7f&E^1|OTH5twGI9zZ-QLc(zx6MR=6Os*Q{*yeRcE-yAN8YfJjcnKJGlWnZ|m1K}?eTs*|Q*;`Mr&`4skLsnv`Bkwl{m&KHenEYLFn=oVo`vAoMnl1BUP+Cb(ljF}de4oI+iN=Wg14S*$n#((?ZSDA&)%TnmW%NCRQ4;3slyTr$bwsdDGb5`JVhwm{Yxfrq<lb0pk^A=|qH1RnD=RdziK98BS%*44=Rf_K2StvD9K+~Fuv+H{rW(<nC^wyk<#o*B3FXe2M#^s-UA`x}_V9yqz_<GMq23v?GbGR1Wg*;=tEd}T9w~CfsXIW#XqJFdrNtDgIBUShsc4Zt9lwq~(A>R)UZsl0OPl_H4GUV~`AmlM-N9shNB5HRGMb1)#b>gQZnUy%-#sHY#(dPFaAx9jvM$xRu_i2$G6AG#e)j?=f^?mvBNGnI<;0v8E|3$kMEt`O~Qv~M?AR@EUl|bMNDz6<-fmEuZXbndMB)H~z>MRp6rZCi^n?V$qYn1mExzB0AbWhU5A;(4G2kG%=u2~UGrvI8QYAJtxyJ_Hy+ICTsaEL0)kCWlC7>7FkBt+H8p&9LC_d30jB}unuD0p%Yi_=$dIxVoP2yswFmnBkManWTx&2bl9;7}0-?bAt@HAEin)ot8Ehr4yA^+fvc*2tVZQGSJ@k6=s(P*CITWY@ksCKIJu?WdBkIY^{L{R4@QP|T9{%-hQU$GVJg26iZtfV%q(HbAms@9EAWSEH{UXuRw(X$@m{c`kys!6I3nQ~)T6{F1QYfsSrx4FZ4ie%4M>$*1TQihnadMPBbi5wZeFHI?UP{<I1$Su@r%)ewIDwG*HUpa_azNqET3p1(SFUig=Rs~OGbc8N~`0$0@2GmOFil|)47KkWJU8GXUQiW!wj?X>Q+Xj!+x^+ZgHoYKJPSWD?k^7Ww;r2#T<EKA(`*fm1Y{$@{N2g-TK(FlY*EFWjshb?ltZ_0<pLB1roj^D!zY&ec8^S;G9c*oFD&>Zm`XF0$c{ySELI#0b2p#k=v6doyiYSdc2DiY^o9@QyaoGaA)G>UkYN_Qu<j-~kE@F^H)%{eHt4nm`Xm%<LuWaidd61T^S3sl(?O&*6tL7Mx>uCp<Tf+3ZwPwDuotje(J@~Vevn?}VRD5j_#!#}@;soA@~ss#pD{Xl1ri_8zzuT)NO3vyMej0x4rF<1?;TaAkdqB1JWZ*tcFqGNxoz}x0zn|~Nom_?H2x?f7&I8)TR`0tYFVW@w8bh~h{G7o6f1DjCiEAN+3f0BWCbz<%Yf<}03kQ;{P7y`4rO1XN3whXa*qwQXsR1Mt`0XxC-_K+fi$HrHxAHr*{F`aaR)3)QWx~;Cs$Hz`prfn4I@a+CaFP|co6h~pAsx7lLp{;hZHA4NU#*c}0?ywfaEqbX9mx!&}&Dd!>dl}2D*UfDvKhbmYq7Fde_*QiigmR#^+KXvv?=N;PETihh^(<!$>|x7$?qqm6^+GkW2j)s<Z!%EKGGG+U=3rf5t-{u{^U>8&WXe2QQG5vAO28cQPl=i1762G5>J0Dv@zX0_O3L@RSAllZgMu>dZ~N|`2?v2<{{`3-a2eV{aCkyx1Hl$O#k_sLbzMM5H0D_U1K6DHBTCeTJ#z}NinL?marlZ?*t7~3a=I%vSQ$t`udqP&bhW}ED-q@)sKM`#Lm>tAa4^CC$eLn8d}KSioa?2~TU4@N<6F;+vu9>QnUrmrp?OVJD?7-JT*Ea#6&%L$KTSSo?i-IgDwPb0Fg9trr<9C0;dw^N#!zSJ&!Z5;;lMx_`{X|78V9kHPn;(X9yXI@)<DE06X0JDqa(91CFLJ|k;lMKs&)kG9{CGHm>tefg0Bp15E@+JH)B$5U`%dN!`}n$i+s~%#TVF)z0Fl9$FX~Gk(G-(4$B1=Mnny=jcn0trmI<8_!4-`Fgh0*RE7%bW?ON%1kwssJ#XMDk&?Yh{HZEexQZ6vZ45?2iT=zMY9Vux_n<Z)P~qV&&@dCsw{%vo*TZ0dt{|1Cx-}Q`&cyt-W4M|)*BsywM@;3)<m|Yc#yVkKE>dxgex1EMfTqB2A2D>Pv&uMFpmLqJLsGAq#B7bj{Qzvxw2B^I&uvB^7qRhF9E;F~;Q5+YFpY<tA*CfTu@86mllBgNk+ubwSfFilAgBEYL2L{wkF0(Jy3>N?Rsz66D0AGqAvJ_gVJ+&!W17Ehnx<sN<r>~DgNh`Jxg5J~&Q9Qsk(xSPhq{GOs*kPv<`=4=v%%uQ(c(sUgr4RLS{+CZYbxcQTa!~(NFIq{P1ul1=<1A8ANyuZA<Wp*&J52M!<sA9GEzIqUb$5Q_J2du2&*M|Cz~tziQRmE@^^v3H;g1CZJ{*sco=k_Qp837_7-B^JIG*!$v3p_->IiOyC53@s^4&Z(>t#J0AN~7=}LH+po0pj%uzYCWbRT^L82aX%<dPO;~_egfUM$7ENO*UoZ~X9d}#yZDE5vi`D<1qLttFzfwY^_*}${gkbaT+Wl`K<xWS!l8mEz}Jaa13bhm?QE2s7mwFS*a#>rGbW?xiZ5O^4C1%?*AV~nKyMSmGIthGK509KA-O!y$}gD{Lb1SM0SC1}fpC^U34$5Ub+0T#07ypQZQ+SdB$(0A)*K!pza`FbkhSy>|7;e0fv{$d=iHp2k^M~gX@hDTPbAKyDww(#3ZH49%QA~>+-Gfu}V4r>GmfOYHvReLs^c{b#yC*Vbv)%kzXw(<9gk%9y-v(5VtRMnQ@KE)+tZPP{PbN}&Zd_u$l=kLt^XfiJD^mUGLN$Tpp{5;(T7L%<(Gq0ZCB1yIS);O|<;d6w9*^%kywzh?5Huu^MkJ)Vr(_o3Cpqw5R?s-*zB-c}U=+(K*uKPteW)IIxb1;j)o3>?guZ6mn`4cc8x4kJ`V0AQ_wtK8*+ElD=Vh~8k%aO#1z={9PnIcnC48?-zKdnu;j>hvg8M_87?;D}jg@UWr779MO^$KvYEp94~7XxWby-vP|l6X1COaT;dfxq*GFHnp${>O&tAc&MLyTzctYfQ9_Xr0-9eH%8R3owfAAueXj`0#j46qxH0oNcP4&$`G-hEnN-6@)*#$>kJGPML&HNq?;lrye|L23nhB08kG2zy@?mAC*gmCrADCSly$_#T^PxU<;_cgO!$(RH{371pRS_pcM15d_KekH7IA-540Mtcz6uoWeaxyjJMelweY5Iw^^e0CyES^OB1{j_47PuWJWIE)1NC9j|48KiM^zH3s-5#?)=r`K4+w|e|=V>+0wdwk&L=X^wYp4-I{(wo5Hvd$=8zhJcRnqu|w;9)!}YqQ_Cqr=>Yrbfr{G}YodD>H7~#_LMBz}k;*<{a2+Ttw~9oNMg>QUo^Kx~3mpqMw59A8Q8UGB)?o~=)-sH8jjD=ndVDL2A*ARAFmK7Cu}G4G>emg)^tTTAWy8SKw5Kg>VEsJ+0)OP}vyrX#Tc_4mfrjSJp<B{&yv!wIOu3P;5C0her5R12P;WSAQ={8e5_8lI5_m<wfl`vAQ~(>ap8~4y_b-Dr^n9{0>U{$KqjVYCS4EalX2W|f!lZ!qY#H^L4e#HW1=_jTGB1G%0leTN9L!(ULjS3T1Kh7)rrzp&^XdBxmsTgUAmUcqg(q);ytlt<I;*HpZdnhqB(%5{dCfX(AP0J!cC`l661>Fe>c%~in~*DgV8DikhfAsVx0)cJYOLnOE4Ewmyg^=rSN(9nQxY%SHt^sVw}DsG=Wbb3OX>wBtu9QCl%gOc&Ix0q_`B_OoVo446gMPXFk0(!5ZXPkIC8LJGh^M}61n9CUqBxs{-Dyf3Kjyv102leYQ#MqqF5Hh1EAk1SP^U;ffSvLPp|+Ved2I{Mu7%0ia*dC3@1u_es53LCkSRFDV3xL?;yVW9trRtE2=Q0!22H{-IsHhaEega*(@&Q-q<r#k~$V*cNHi8rw{^44e?i2T)W?lL?k>*_Hs=76YdO-;)?Yv)VA~@sp8DdNk>GjafQdS6HP1^QtYFyJF$DVx4VS~Og-H>AYqRm7-f_qKs7czMN}iziEeNPZgk0>i)%<$UAA+&RemLeGIOQ2xBpM)Fm#k+7)+nd+#LfKM&gCg)1o`7h@mD>Nv_(=8kgU2dD>dzd=V$_0wiA8f}78(SqNOVDGL+8N~9??`^vmS-UcW+YmsxQgXlpZ0Evj}=K>(wM#6d0x;=n&HWN_8Ie_4uOt7=Xj9<)HW}ubWil3sqZT*8Llh>N~0KjNf)3*hFKHv?5B_Ieat#`0_ZZZ-wN*Bj*z#kde+6*mdvYPdEpg)LOAj<L?^Fnq5*<YR^8j0gGKjW6KqSku+in$nOO%Ho6P+DxbIUa$?=Ou?zXmAvPo2R3?_B_3iZuw^DhLb|!VHOZDK|<kmL2gt|8qcO&6&1@}0Eg8bcxzwQ(jj{B$?{M<(Mf_>hK^sQU*8ezfk{y{kT=Jc5_Y8f8yr!a3ZR0Cchj6E$Wud(rqk3Dh&lECw?Bk>)3I^+Y?ce#y~b<@$;Scz*?gdA#rg3BCqH5NB(g|pLl}_&#BbSAi<JB<$fBmxsu4L-ph2bS&Mksu2`x=HVaqwd@oPfBuqHj*5hQv!I=jvuU8S5b`?Lt{+Ov_fV9^`@LTs}ZKFIqIB7o*mInZb6M0B9Mq<qVydbG>J07`X81w#!+coVjm3UGVUQ1tOLKxbIK`P-?~0R@OjlGjXA!F-^<by+<8qhb$JW!`~NGpu_!&<Y`ELNN`GHg>5~%SGP;4E(+u7*NAP!;d2{(nw5WIHYrWEK$ZUL+k-&PCF7slsHj4Kom${6#f4~DH18VoKW@ag|v2xZxm1yBb1=A3ii1mF=;qeu@~Vm1!JtKC_#@E<UR=uRCo4)9&v_{u}Gk~V0!6f?jn5tLM+}Gr;Wb1!kfd`1RP}pG)keP5TU{+PKkdU0VCxP1@Jw1o4MtA;~oXiLPBN<2o*F0%<29`FXSQ7?vhjW;Z|8lb=O2x(pay~`ao!c2^)Unj?K$fFNO!sqN*#5hf%8>OJcDP!PQb>MoM5^w1$@WE1$=JA2>X^eG(mE6RkB`$wIOQ5Bx$NB=2C!5sj@3s4dpJP_>XN5{mAgfLrALpj2?B5ucMR4wyTEc4y3YYp06LTGPJP8EC2ucGM6oO)RD)Y(zAz5ZMj^A;$^N<2(gNJAVw<o?$%O2r?zWT&!X~x+tv>;VgJ$BL$}4Ei^4WKNZ2#s>&1NRkclMylxJAU!@YQ8pkt%f?m$V><<L1dVaCL0)JE`7Zp%n1=mI?GjNuxtOlq~VR6T@Yq>{onN&rCK!rTvkY;(n<pqd~@J~8WBV#op0#7joXEU?q>jCcF#~sieElfkiKUoUvqn2npJ`m(LqJS^6X~<wqf|I$1tjkK=&y=vmd|NuaM)Fg<rb-j7cqe5I%TOY+;B<2?#ki#0NeSPNKr@erQ5<K)+Q9hyV*Gbnix&__9oPq|J*gxUmXWP=wuh|C=W`chcBte?93H9WrHlNI01$dODg%K6pQxaqxD3U$ycQi_<UB7-Wu)pn#I6pEEqw4{H9DumvyuaQAlLaQ?k8c#(xK!uyQUP&a54v7cEg37g<ZU|3l8PI|1bfKD*a*|4xiNzM2oo%<9|Lff?gX39qnwicN;kpdt{}ontW9?SC#WH<00i<ny2(RAnFxESfjQUIEj{WaGxR2BE35^UAvS+RuI1HL?cC_e6GNFTz_^vAU$;Fz`W>Zd+`N42sE;v5>kcRIq%#$-3@B9c7F6ys_yjU2cIMr`A$ix)K?Ii%J~BFGotNvKIK?wLnINc16{@55xBtnB*4g4%q(3T#QM+3_B+_P`g<!X0#_4lpbwI4mT+X;xtxQlTqjXU(r-|N+B#f@{n_Pok4YIh4Py9IA-R~15(jtZ<m=tb(gF#e$llupEeoa*6O#6E+h{9V0XRQ{XoAbB3_(CkzK8LRhpVDl0Co3BPhnK$MruoWz`?WKAjc2Z4+#NfbDGyHjNoEQV3k`nBlh$Y)McrN*ikACZB0*QhnF7?i;{n0?(>fuA2f2!`6}RG*Y@A*Ck0%_#T+Uvw>!btySL<=@6xe#<4WTdl|+W<0C?V{DKRdgg{@hZ^VuIxfD%7=PXymA45a@7mkwJvUQOu*W;VH;Aspwy83p$EB@+yx{!rZQAZv^+<1T5Fs(NA0EA^(?n$-CL&W&#i{PZtmP`!zocUW@%0Hwols1`!1;`bvI2VHJrPS+whb7nbmj{d!i3TVY>1NPsb@9l?HL^-cILZLZI47lJCaFv`DwqSE@7QWq#1hnoK9`;7-##Y?uKl$;I_k967#yuWtD=(l27{Li-&C))3+dK-3R{$AX<Z`=sIL2SeJCz^Ep{PFN0alaV0uqw>i{`~-H!9<-=f*U?>;`~J2!&Ijds^N?iK=_nBiAKntDVHhp(KiqYs-Xf!2n2PQX~G8lLkO%HHnw#W5Y^6ABp6ELIbw)ThvI<u0_c0`yc0o@Ivb#PYFCZ5gLlve!)MfWv9%xS7(j)pP%?Z^_6Q7gZ4#drnunF{ma%;UqU0<C%A0@XkAuakbheyVeY_t!H_g!9(wMAlQVals~7oquGbS#CXO6Z)PP0y;k;p|xPE=C8a+492wVI%#pVtZ8&eL|63-`>u0G)_5OCYM(PCqA+7;cJ(gL`AGJLdW^ldpPcK^o-1PgqOxO-a6XRBPrz~e5fzakRyfBqr}AyUKSz|9*CPp#q@-USMsOc)ML)J57>h_L1*fi@05D*VZNTHI?|z&LV+Mm7el2^%BNkpSgHm1VYvY)Mo#a%lIe_KKh&vVoRVN6TI3d5tR+Xg!z0JgL0*V)%>78O?6+_6zaM>xQ0%xl+}iWTDe-9SEM>>@{C6SO=88DM}!VHc1P@ERUG0dtFF%bKt;<)FpO1`sr+L>O60gJzl_?;aD-ScQ6uDkd4KwU`W2<#~^G>?+<i$x4i#{2?gKGY;`!A#?Qt=EOC3$4-}zvkGwKAS~qnn=YxkwV^tA;A7Ezf9>D%r3l`>M`o#ND`?cpI4ohk*#j=P_-SWa(F@#Tv$nkuHW_+PE2d8pPYA|s9jTY&B1mKJf1joLyB`{*K?^XP7pczs+zVr^X$DroBv&?%i0>CKo4%o90x|Akz7b*}mzw(-i#0RG3?W^yv(zcI649&0LB7|8fWOd!hhRN()cqfqxM`NXOuF1jgMV0qpJv3oi?ZPV^MIAvGnt{!_%5q3Bv>k$Fc^Abzo}nCos}EJ6tHA~wCWGd8seU$HBXzz)u<ItE&57tnnMHg~G_MS45c8AyqGt^NS^MhL`hoi6@2kkgju>j(39sraYED7blq8Sat~IxuZ!)>A0<Vt}1t%Y9WGILAYtsotr0f3~V+DK*eL5_-Th`{&`A_LmtK2uRNzM{TX8mdh35|^MVf!+Qy2_NbxGCL5S~}p-lToFQEpc?dx=vSc-#EU-)HW|tB{$=TI=&a5;qOKiR<o*_961`YMm-yt`qWYBhovA76bZkJ!5UzzklVvVR<8bheql8=Hyfoatf#+0BPlL%pqW)e)x}WhI?iSgGEcBEe;qCnw1Pzr7g#kBoD(aWjC)-O`&I~Pv8|?Fvl-Ei<4F#+qhP{kl#9H5-{sZ^uJ7HT;Crwfr6=C48G`~-%1^_#&ToqPp4d`7B=d1hNVi03%qW2S*HU&Qhi5a@2uAN#A%53cod$*pf8wIXmXp3P)X|4japaQ0(lGQ^2*|mh62-RIhmX7E)Q@AH;6-FGXd`!s0czVg9v%QEuje-%##!;X5@96XyUf?I#OG=`II5gz^8if@{-i%yI#CIdu<C8#Cn;x)E7;9S;kpu#@1T?YNWH?Mbf*>mBonmeKlMV}T%*hklVS?fn68}_nl|#PlWt;tijK8fV&Nn<qJ0u-*CWouu#)Mg@cp}aqaIu<^D@UHJ#uY;4Q@9_c;l`uSBOqER;ve{k-tIsb;*=MP(pQ4R44@{OgCx5Q58U~pUi)BE53{iDiP3%C^O~|GQ+HcXx}#SF9pL^t1lJ&?=)#(#_Khnl~8$eVBlV}s`VWM)Y_{6dBU9mBWJKdQes`om39$zX*bRK;fb*xDjZ17WR26dX4&~4a{HEvYLF@$Ow-zYg^G(Jl&|D%QOd*7Qczk0ZhkRiqj7@Jf!Tn%M6D^cvq5hI8jIW8+5(X3I+Qpzi9qx^Iwx&Yoy7cc(uK`i+m3Lx#iL6h1H%=+m#M%#e1CPk;lMPE3XPNaR(R(LvOc8H>Yf8YlWCjCLsc8K(;mk{NExQ5JBme^;6B&GAYZ*!Fn$ew;zaz}6Vl`=LTgfq0<Ug>Y0MsYuCDPxLTQDa8*gd-M;Zd?H^s$&X}g!~)bbPo_C?TG2EPh7$#%n3z5GF_jG&WPxp)ygm~-Oji2>osfU>ywuHlKnD9Zm&urr(tT}79I1sw)_4XXs_3u{B{m>3iLZ4-QH>qg=8)?9Op?U<~&k|r-nL1ek%==}o)z`-!mf!JcpXk4r;ay(L=seBT!nrf2;bec~PJYr<*C-gwnl9)_S<KSC^(`M&rtmCxO#z%<G;H*;US8#=K>CUvNkNp%WIu;wxg!YiR;@xRX#V?-ZLM0MQNM*{pJe(~|5zLV-2Am|i|NJ8ayk`-#2N6b{sKCJ*@*bpDObk4&c)4Cer8lRxG88YTkQ^1^mk_ysh4I$z=|=@ewPYhz5~k+Hg^a-FFxMz&c%XR+hlNKv(H#%dAG~{5SCSoU+J*#=JC1iH6W{3N|I`u`Ay+=x4pL-efy|^nXNKcGw>#jIj!a)-P#NqN%ZzY>b6oDEI(N~lLpTnai8?L>aPyvb8fQ4>J-sQNR0Ol#uCq?*cAN4IefHqr9Cw@QWkufv6XYMaNospurpm-5WO<n8n6b03Fiy#9okzpgfAuZt^DmsZuAqm?a^r6p1<3bSrYegCI%?#PM66YUF8M4pbD6RtGXAI6j60nMj+_Y0(<ggoq3B#3qn2^(jhQiuoH>~Imo-i!SE(#PH0Oo8zLyrdCCdL+m-dL8*I%9HxPL)WyOl4XRhDf4pExhg0hdoU;?y&O&w5O%ojZNHU2vfKjMYmOroCsiYC(GiGN_e%0pbn>jRPHN9R`TAVphT_7)BwK;_6JMM))R0Mmh|}@?YDvG|?t&ToJ8N#gX~eW;_&-5aG*mB+gb?ocJk3^f$I!PRPC_GG-`m3ERF#lXFyMDe^PEhPda`{~}>zTfe#F^R(c8$ZFH_=&pcF<FP*thELle<~nY>sc{Eajun2!?R<8(C6-t56yUz)a*Cr;4;qy#trbo)rr+%ZaKQypJBd1O@O-aFw&PB-fN{b8UlZvQswIxess_O0P7tdFOZT!w5;-IYlZ9Kemf^JulGo&OQ*$Ey{p*)wI7NA+R<XqITM8j+rSI2PMTjYvHBoQ0xg=J0PBBKy7Qv@Zb7$NkTTUw`_a6n-)~_>z_tQ_?uRV~H_@n5mfB|1C3h4AWwCNDyJ{j>fnfW#qw9&0JohB_Uj&MK|qE1!sXqgFrp~sUff&Dp5Kb1Xb^l_e8HI%w|a&BD+3i%tzqVYA-H2;ZEB6DMTffL%wVordfM(?`SaTVS?-(6bd2n24d*2`W8qoVXFJ8yYD|LnIv%7IJo)!u>AJ!Tw!hhhrJ6|8Tr=;gDUatd-&h(ROI(tCl|D!&58#w2kg;14knlik6<BdYQhvhyS3`YL0ssJz|yJw;KGcY^eMU5T%ay15kB@l{s;*+$2<Y+`I5^Nz5HB?w0qJJicrXf!nz{uMv;4rUmK38S;WOBprEl{D1^6cO}Dc%Krv1+MdBk{U1MGRN!kj=Wk_%6ubHh$;Rr?~DJyJs}qv4|mn}A14@t4ktpfR%9CI<Vd9V?rEn0Cy<i-_DjEz3G>x!GfAg6954!}k{L+2WmMSRF9BH$3VsD9-0tT1nke)_!N=Wv*R7&U6d-WHJI}xIWT4l2o9MVOR(F{mQ@;~|Or5QjcTpuD^gQi`;K1%osGC8V-UQv+GE5bZmA+~c#ONeFk11M^LUhaI`*M!49`|b&$c^&JS`JzhC`Z>>wN~-0>Q+xOJ~S97qVoAvO~|0WAXuc6F^WGBPX%<x;>B6Ic=2)31i#=M8NZ;eYy5F`wTAjP!$<X^V~F`DafDOqkN%LmO2Y(`08i_!V$gF_6aH45@$~Z1mrqj$+eLPwJsdn_?iOOXv9LniF6Ml(tI366{vhW;YS(du<5G0cKyry3^mc|pxc!vZasjn5gOksJu3Nw~s<eVA!-&jV%(D1`SgdR};*-CVZ!Rbh6LS7Hn&*c}-dOq&=HK~b+F}$qSPUYQpHEf9+A{@Z9R5zC3RCO|P(;OtDAphG(0Ux|<rkL5v=ehp&s``6s`MN2jp<V{O1Ey#y@rlcM!53}kKuZ~>(u!=O9(Rim4$e1Jmw8}_@iq8y@TF$t~SUQ=ReLDDSILsmy?p0Gn{cwIj@m-6jS=;Jmr{f2jD)I0W!-l+x7JOji9HmTF+zSKat4E=Rr^ly^YBTaBIJt5+O_(ElaMnG=#KhuJ@L{`6z3FFf&xdH=fUVX)wq>?zjsbs=s=A59n>jVQs$GzZUi$`){`8mUN)#Wabt}yLrt(gWuHfLC@pHV9eH(#8Qu>T$ViuUuJU3zE;1nekm;;xOY(O7?^9Km10O_$;ku*X_lxd+DVpUflD-n(W+BQr7M80@dj?f5P)3U&FbxnV;`1-=}2{Y$$gFL8f=R^L1nt#A*8I;3%$Z2BN^UG!JMpuYrLMH>US6X4HRJ3jywJNS}l}l9=KYa_wGWz0fv5Z3rn(5S{bnc!l!ntdKFw;wPY6RMssW>X<S+iDyyTsu8jCinWYw}qw?2((I%GY8sQfrZYj_O6!4cSzo|B#7VP-6|MGJ+pCq&^L@9V{%ZW@4K!^sYmwKqD(u~%IzaQ&}wtx9y=~M!V02)*)OElm1QTdZTH#f%%dU-m^7uXr?_>Lyk8x=&K=c0y1OStA?^D&sZ8ZaFb@%^h}`gqEABZ}IErs)sd0K<@*_$G?@Q=B|lOQSi28R&##dT#wPNytiQQ<wxOCK^vaNPdnl`ge?L|3~Or$K*QsDT!Zku_{)N;fByX?>PrK>syzlW+5JXW?tG6^s;{#wAl?BuEie84m8M(DGN0^mT+wqErWbTB+!jhs>7I#9o(p$>@>R|-Dj5)HGum%UrQ$V>nJ=`3m~d{lLFzu6Y8tw%Do9N0$cZ6nnw@5CbEo}sjimQ@Uz=yHM%G6dmF9yp$9p|F&F{5A(q&~g;FxJ{h>ojLGDPPKbxMuSrLEgTV`Ly2|@fQpd-2e_sYa8FEMkv1uPjixV0kTPV$H%3Y(@-?Bnk@YJ?!PhuwjRrl!&{B$6hq)}!oM%mFwCcaGh}gT%5@L4dkC65cC%*6hb#MSeHITjl1#;N1NjJpQz<OqC3k^WQjz!~_9FyPQ-_fFNQH21nL5e!<IE(vv`;#qoo+eV6D?nYdqJeXwQ>I@17zged?Ig|mf4j&-OQu)XgEW@H?SAK<Olxs$B%2&{uF(`$v*FT!(`6c2d6S~9L6^&01k!++~0Sw@lsAm^!pW>rvgv8ZOBT*8PDN6WTdViUC7-lWk?6T+ug?JPA<ds)zm>469R&MLIrCy%7E2+}3;&6Wt1@j^%mlJ4lKf}O6igdp(nEF+s0OK}-VYwkssC;c~CkA|}k^0~IVsp`kTxkAuek|e@7^r`eMIbrr#>ji6cn-n>;^{?zVQ%M@5jY=Dy<KVwaDB4uQU>rn-U^2}n9NoX8=!WmO$2<H?uppa)9mIjfLX>wx#JP3q3__d<fXnh<fq>-2g8A;#@S5)p=8Ila$Y5jw_+H87=O?g|8z1-JVkak>AGwyCN4;$|A`F7LX$nQd2k>+$u-2q4ZuNHuxWP1ch8Z!-)O@p?bO0zf*ZxsEuWU_y@^UV4ug5SMC-Fc|Ze)9H<;Xh6awot4uK5}cJcr<<V$nq=2fiLzRSzqdAy!{Yt2!YokD}~Njll;xv$uNPBy(`uz4EWA7W3++Nslc(xxq?M##puPsle0LETUqLlr1x8cIi^&$On1<>Ja()_CDVu(fvz*)Z<8OdgcU9qlfbgFH?^~eNd=+a>rVwr^3Fip9v+je=*|`pXY{gz$LAz^WU4HpDd7-np%D0L94pfuiWH%R(CAcTv$Fju)qNg*TFDfmIs@&!LlB^j|`=p0&kAk|7~`5E@U51TM8KhZP`BWs7NnC4kU)+oXGD}y<HpMzRCZQn`$YU64jG1*Se^&EiVi;H_GhDQ2{NdUm~j791@zny+vapOz5Kgk=f{YUsxiE3&)H-f29yI{5CwZXuunAhrL>CYbgURl`#V&I1<u9H%cZ>;Sg-yj3X%kUbn=zyK_nf3p8_ro5@rJ0gPVE@d?6@s4Wt0@Qm_?S}yCU?VPSZwt&!fZc5k~*3*ue1z|zH{h<M!RDV)^;Z1355uI9c?Bwbg4CM^zsONb;iV{ah)4ZrN34lW1Rs_lk?>Qy!)xKn%#d>m&h@`UOpQDHphunD1^<rEkO#*L54NmcT64!G@J;MhfMKwCfxNs_ryQmn+f+Z`-JwY_UO@CcQ;*T1qk*R8vtGcey@vrOrrqV~jp@>~5d&*j{bJhf;!33w=5O(qYf?``ARG@8YM=Lk+NZ>0)z1%rvlG#D@H-H?=gWD<pYey$FvwssC^0gm_LMZ5|f%scZbelr@-bP8Y!=scKK<#t&rP*Tv_)U+LfD%~66FMGVzfH$K5<X0Ts_cazlBR873c;@0!DLMCq$qknfKH!6-oFt=Mk^-MWy?^1<lQimG<yS;vW&O3;NGe)JqSCT298Mko(cRh$U|$vMcN><aHr4fNW%;Qg9BW4>+oj!uP-j9l$SgdC9n_53yB|jq^nzGE3H5~LE__BhasWU3T@9?k_>%&T`B$7RS2IN3^ZX2iF>f8#d^(Jpi4$)sM5L5Tkd-X5w^jGCi~dCx%b03z3$iIkaW_e732MdWTp?ZV%oj|xoT$LBuscAB$|0VaZir5R$6HMe9I!Sg}ep?I#D+f5^V-&)6f&iGhJX{JQSO2W%0t8VC#Q^Ape3<N?boIc7cr)vA$-XoL6G|ka1C4B6k?~Jd}G9ngNR}@*2$OURX(w0n<SE?bQLc;0%GpYbZ%L`TxwXbrTmP8pHdY;6%seUA|;<Y6#m{m~jpc-usZW5n|`=HJsOon_eKKU@8l!rG}FP3@GXos$KnXSK&|9$kiU(K_d61+;!5nSBYG6J=sW;d3qgro9Ce;#vq>1ftJDubY$8~i48s-3UJ|h5;l-~gI(_eK^vvEsbyxnAQk)`K@4RsrtwFhi!b#NypG~EhGTjDJ|#(Qyr`aOS~CUr(FtB`;Hyhq5D=&<U_*SvB-Avt5mdD$p;!=pPA)=ANDAcW2c<X(Ai!6nX%SNKW9R3i2$FUf3JByPK%N>5Y5YzHS^llf4$_+tZex+8y%pgxcWErt2<?n&Th7*iMJNerfmFg=QoUjWXyD8Z4m2q%0W3sH+eF==UaNHeFY~sXYklZ`+Xr&5#B0BUU>{h2Q#wss1Qt7}ma!oHhqM-x|04o=d!R4Qd_Mgk@CJph;hyQm)rEb2!CH)tcs`~ZfZbWG8B5?diLbZ@+B9m$hJ%`475p?4o$h?1Vzj*~(dWBa2XV^^%-Y*JY*=bL=MYuWLAlGCYR^n~a|nN~_^y;iBqo0z7cXo$`DKCMOGkBN4$%^fJ7R`F{h$j=fyfMd6YzdQV6^@QMeulmGGSqX<!LLFfH69#o6KW&>wPP}#4U0loFuCMY)697Y*}o4#96^Qh(Yb<z?VXz*q2{3VYS1PAJBs?be#!xA3ad6u@Uk;DKO->Bg*bH2rjU=^WVdBl8Z=xH2O|#FC!`I3>;OT+Y&DfD0RNgx|roEK<U@%S(tJ<uM6a;IEM*r-%*oNVtXS*bd2Ch5rY`F{EDUZBZ7xUpXK0z1>_Wss=TsKAxA|#Qcm8>WKr!KM&P*+6u|eDL{36SA3E6Ok47FOTT@#;=r+}9C(;4JuX_Z>ww2HXJ;&okuirYo*5R+EF#{Mt+fYdjbF7Amhp(8+c3Aj)nRE+R^RLMSOJJ1(8Vb3b92!TgNb-F9zv!4NIX1X+G~k*75nLRw!`^`>OxBUR6A7#tJeC~^_0uo77`qnw&)`j=rFXP4!sURX$7u*Q-1DMU!a$iCbfCSmB?VJjS!VHS!Y!7{1sjuyk&VH~aOb)DSm$64ZrLMuI74I}oz|a-E)A(eBw*Utv`_P67d<>Hra2UhF6cTzTN6QW4S2IIJ9{tubc_?z&$J{j-CX`0r^&w(aEh+&t^`Y~J_F9H6!nPfGH98lTwdAU*F4H}s{MekHo?XK1R!fK=i;u$kyoA~wBQH02_dYU3Dua}mz&b#LDT%08!Xk8_pjg}yY#OVIaHiDfHcsL$Y_~~x)rF|+TN*ddSbV@0Auqu{M;yOx*}_}q6}_OM=u|5=B7to#pq+ZynWZlMq<OQPI*AIjMTqMa$rrdxzbrba`sKOW@Hm9ah(nZTk}vJs?aLw*|NK*txEsPaMd%JPUBjDitOO>^XX@D32X}s&lS+}fIF#``?7bdTkXTOk>bv6=^8vr#*if@T%B$D<mu6-!VJFRotc(&Lmwxn^bh8rQlB4$P_<-7CF!Hh{;U!n_4A_HkKcn6AfWaNfHXR2?0IB=Yy(>Dd?WX6!~^0Vf0^{H=2f)oYDt7=%m|cAtd3ka012mw{!o$^G@hT3-2sf}%}=6hYXD@n7{R!Z2CLnc5iAyFiZRn!{R;z*)duY;J(V^OyZ(JTyUoL`l(h#+k(j*O9JFsp8&1#ZWddt^Q?b}`)?|-@#C7R4P}NzQ`;x-6q~&1#yxZbcdMZ)0q%ff{dHF;zAj{VSMFhXYI)ex%z$y{9U0AANpxM<*3B3Fv>ywEq{IywRKc+qew7Yji3MNJ=M->G%{Hq^7Vpj@nDYTuE3*vyQF%vNg(kgD$?+N%0PdQZ6g_;5LK09Grko+;<3r{S@TJ@CQ#Vc(K9tbjB`i&HWFPn#-zm9=#{sL4U&6t5Wz5j8+66kV8*hz9>A2sUJ@CY9ml6r`h0@}NaGI+-baqpHW?;hlVFE`Q_v+-I>%T3YAgPP?cJ%XA^i<P)A6u@;G;iE+8o$0Je#-~>y4?y2Fr?7`JC^kM3Lf%vji8Pq{galv(G~&b@eE1)=CT7NUB9_wOl}=k3e*sq=9ssnDV9~**8D69#-6RJEmRa7`I~oJ)=)i6&V21X60|=pn3X+T32bQ(~8<?73V*_UbeJ6=qHTxw*&x83X5uRdM@pK|WovzjdtJ#_SGdXKf8|MV<o1y7v22t$*7%Uh*w*`ah?{Vr-=rXc!M|>#wC{LPoF;wpge6>apcsVMtA&Kcvh9}6D#p)}0ecO6Ge;b+=@HR#`^;9{~j*AnS$3*-4^wMqF{m0D_nT-Af4%HYB@swjMGzG#b<to_B!-v<zXbOy&_kHr!^uPB;MBxl=U4H!>!R$o{rAYdQxNup}HP>(Qpe24S^B`_8dxG{&CU0=4z(K7&+%Jin`gK8fez8~H$@PT-MifG5F4}1s`rViMAkDVjeJkD0qtZZIk#LwmntBK0tU(UYudMyQX_#QlFNM9H@yCR6J-r<atOCtRqr3_qd_^qwQ}05T>*)El1vak3(FmKEeU4@fh)Bq+3q7N%6^zssEM}iVTQTwxNjL781>3LI+D+)@YbcjjRx7^1g&~36bzGEGaBG|&z)N;tfK2BDx4{I4KH=#0p{`b5?#*=a&(^#7OB_a&-&Gl{!>YOOd6Ow=u7wpTam8_*1o098e4b+^kR!lMdu@X~+myHsXcO$UZ<&rj0AOa9M+XM_j)Ovj48lnBFwHm=;>!VwnGH@JD)WwPEqg#^B?D^fx%bfJFhost!`K83NT8|8imQGzoGtfah}j02hptj5;+*I*nqWFl<g&g=A}Bp;`=mq2${`v%gu@|ZG&(5l{hqp?MejL|DDg5ORt=KFOwFyS0%o=*R?oF}(-opQF+r_ldwWHvqCW$rwB*Ftf}zzm8#cC`eR7^M(;;KOb}dEIYY+e?{L#Ylzss;>rjyJ>8qH9me%Cx<4-i(EeMeZtH-egOlci^Sv{Gj#dXkEtb0N`!-0kwnvcP7nTz$A+p|S9C2+}Lv=~w1#t==~KpFKcnDhT;=SnwYV#33JG*=>Me8?3()CWd9V7o5d<)HF(v`mqnN#<fJTfXXwJ_lyqiL_h$L?N=VsQK!r1#ucCOM~lT0*#W!Dx?_6Fum@Uem{B0W4+^=Vz2(#4a2veU{|#>)Z<jKqY$*%(Qtd4vZdoA`dU5ra*rJg!FngdwP#ye_Jq9h$5qc812}k`4Nv{c_?Re~prWga_u=)F@(PEO6*$BF7_p@JB`V7|I4{HPy>kK*r(JU%5*3<UXIyk;)D1n9miDhr8Ro=NdneVgql5rp#{rop#ZJwwvQP9_C(pZ>)>}>#bAB?T(M5fJiX1GXkzKLHvUG#l1Z!R@}hd<0;VedqzDLAigXRFQ_jP`x5@MZ9c0U(K}Y8`5VWs<xveS+ZR<<e53fGxB^WOQK8kcYd_<|?Lk2hjON^e-oeeMd-jsnnT=89l#dI2~)itmDNRNW?S8^0SmpzVjQ{U^K1Jr;<qxS+`%9u+C$0V196a)AmwrP~cr-_(IWeVlAF6!2MI^xsb%1uDT&fz&6+6uOxvr>+%ygA^ntV?~0N9ltrMD`0*lJmsK@+H}Z-m7pokghNzW9(kRWNqSoRvn4hK;+Ns5v4tZv*aBB8@hSZQIKjOBq;TQXJ6Tzn|N3BQ|ZxZU^k5kw6eS>ur)|(;f^`q^j13B=y#%JM)W7xVwec>;({S%?l|H~R)h4I*wimpTr+Hzpl8hGZp#!G8Ah}f%q$Q<FYB<k0t3|o|oZ5k~#tvS3+;QaW|v~2QmsR>3$T&CixH|mivg|OgH^6EStAjX^f_*}jYt5xYcaUAH|!c6a7<lL(vY|7}I(Ad$Zk+7FuTFjxnOQl!04(8$Do@U>f`v}9?AywBCR$3kyVdPKa%I~t7p`oKd9@Fi0BG<vL_0{iXw2|P~x-geqElNRq9U`nef9~rt4rV}TOKPDDnchjF>7{}{5EHWwJ#jc%@G(6Rm_(Eop*JMPyR->4+{yE^4cE5{fUg~l`8J8=Xqu>tKU~hWrE@U$r)O83_fzQ)ZhDsv!aC;U6FBD{UBUn*gK!A6R$^}Wb9M}4JbZE{cA<vftM!~VK#2cQ<w%1H!G|@yEPt^p9+BwA4(Y}NOG6j<v2<JhFRMVydVP@q*UwQpHY@AgCFWbUS!WE_rJ$i&RO;N+EKgGwoav}2$aF+d45>S4Nd*~E_8zHus6M_qw4uY|(hfMI;{tqo^rl|zSEll1Y;gfVqnZI6d4k?d#N&Tp@$zf@bPCzQQA#F$3ZTlk<qUa;9#Cq_MAe^8iP<R=arWHjdSCwvb*hZNM1o)pn6n(=ej=&MZQ~e^_QCW-ia^@`WwJ{Bv^8Rq=CGo`UiV>-W>-##CpB5dhHSsR;BGKwriz%lTIy8Xf^(Ee)or=|^Bj8Gq>jZnJ)@+5Ihj}Jh78$%m_E>8yDr1fG+>_vsQ|OjV(g;q%Q7GF$aTt8M8AJS8aK8^bvZRm*`QnL?`D+AY$rvd79)?bVI{8$x517mQUoY1__F!HMo?zYrjg+~*1yVf9Sea;^wg_m{24A!BDqN%hOV8g7I7et-)<)uQ(G215~H$at!`D@QJ)InirO@NP`TcxC2+geQ}{@Sl4yyVb7Uqir>A*67~}RS9_yzf>TvccB=!XsZ4M(!^<%zJ@F9mcM-UhlJE%Ur23N|Y*4M%`7e^e$$k@|t?*<WYrcJlJ$zpftZ(bn-#;voScC4nY2J!e9Tp&7NZ;I|@xr-Zn`m+NaFmcn8`dSc5!}tfqe^zexi0h6qmo*X4I4@!(d$7HfeF>@%R@pyA1q~NBx_m}4wolc!iQLAl(N=kqC7(I2PM%{bTVQokN{1S%x-sJ<8=*wt@OU`A@_12Q9uF;q&EpE=Xy`;8EG=15WstE|mqy8x74M{a^-prSF-se{Gah3UUt$(7Cim{352-u+3{AzXd2M3ZN!lX$QfnH?$xZ8NC$rNjUf95Hj>n@MzBu`3bHw8{r-e;E@Z>kL)}%oLmD-aG^jPJVA43!cdGT}Cg0K^GbUMUg^vAnPKMP*Wy_5mkBzw&8p2T1)X1LLFTt}NW>(lo)Cw~nzUq6~7$1sufVwn~jmg=YIWP-eSO7quK`yoK$0MeG5y;|8S%-M@HYgEl%HXj$`n{LeB_E^(fuyqQSTeU<i?}-!Fj^QISM(U&K3Vcfc%@+`88MDj>xi3x_9GCxBkdQvEosb;fu9@#IB<Kg5@wy<EQ}YPHOD%Rmc&q()``;(pk*=!7@?qPB6K2&;T07TWuo>9Z1Cw+sR&an;w@t&ljRO)^U7W8-U+6l68#682qQMm(D}q5_hEZ)Y<X`OvT7DUtHWhQ5mKVS8xg&sHbqOr&|C^y<P^$oVEEuUGV=mm#g4ck-TWPjz1t8j}vr(O9Jjp~TE&#^&#;(0JwYxUw?7sb0E|`?`Bz@6RA_M4jw}RF<gI&lg8o{&e<Tq!)g28+HCbo7fTru=5wKBMEIWblWPCdX(MjZI}#x;!st^cWu`L1U%sTdhY2dy|`>`dno=>R}O&3Ql~{%?x<Hz6@qJ?<Ie-GC+c0+mTR&jO|}y6uUXrC2Q`Svc<FgkZr0`lYCn{?ZO(J+B48o;`yXZ02il&O4Vb!QCsbsbG@D2;A4zg^DdC${>mq$mA8{RR{vTEri(CCYJ&k=u*lqE6kOUB|lR%FSm0UMTc3C58kKOL7LBT3)Y4{?o{qBKY71!eYPs4;g%d?XetD=QnuP8SuOO*nP)7(0SjQXHL|<vQ&b31{(<dQDZ+lh626j|X8PHT0bTv<Y`nL$nMmj5PyKs93s&}iWQ<Pls*RXl?^*G-cZn4?GJb#`qK6X~@L=Vt<sZi6^36MY6$VRrZ~3ERpa)Q%Kw8Ay1`SK1NmO95_ws|uMz3p)F)vYuDSk7fTSbh^KOp3KBGQl>QEcSpZNQoqvDYiFgEK#Y2o_>ufOSjrnxdUp)C$~{WpJXoN8ybybRt@>H|d#3lLMFAR6?6|YZU>vti%DGk-9QPl1~Uq2<3Si;T-5dEca5ye2cjk7y<m!&&ttca#t1)=UW-lCF7P;byI#qd02pS@PibFawhu4;0b#)So-{?$I!4fCA^eI$6{b0IJunSq&6U%q#I0HP=k|E7VDctYg@*(_m`_eYS?PsTf$cdwWW>+-yE-mQl*gj6I*}dYr(K7{vB&#Me{dD-@x;DNlL^Ji$C6Ojmxf{WOorYXjRbl!^5*udINp!y$}L#BakDlo&6FZo3*KfXMIA6Rm0O3hHk3bqp1)Q{E~CI+PWE<P0)bc`<RZ{0||d7;bn^zGY)$EZHa;a#ezU~?^fz^KYW)?y!6v@o7hP39jUlV4z!d29Qa9RhQ%H~@8SJ>O|wSH{1~L9U3#e`nu!gm66)(Jv3MzaDyqWqRrb9o@p~8gy=ikfGX7dckqMN{ViveZ#t9nSIZ~^xJAFQgW^mODkN2m0N0wO%Poa9HIQ~Ht`)UY9HmPz7D}tV$n5fCLmWy1-H>2g_K&Rc*syQ9^x_%M-1}a<0cI>7a-_HPNF*U`iNQ-Q>V{kA;3Jld;4NzW@^h$F%&gSG}Fp`JwQ_qF)TVTbqihE7#6(!^2Bp|_2MUwzLScY!It3l_UpU`u5bY7jV!kzn3p>Mg2Lb*4r)xGugY)@-<@FI@DGZ|h(bXMJtN=<@rW1|gyg{q9<)+@F<+)CN8B1*NpE9hp#CK8S3**73T%J#+l%B@`BxsJ4flTf{$>7G=XX6Cor8qJ;n0B<3n^al3u!8mBkjBPk5{S;+1M%>X;-hp{K_d#fpKV?*>2d;b=s*yp*4typW^z(*9$CO?}`Vi;a2!bpnAt?mV*O3PqcuW;R21*XXFUsV37=c5kNUG|_tYsfs7NHs0UEx*yJhWj1){AQ>&se$0iKD2T4NtmRfjA!f^@aDG8;SIy*9y7!s@d>QM9CeA2}MWl=bONFgsU6CfLtw=9w<A~A~L$czyT~GdfF$V2r?@UK8#%Rn_=$nCtwcuw<7MLt*JyokosPYgasw{3Km!_7)<eZTSU24?U15%#}2Vy#MYov4et<*1Bv7x3ctey$`^6mnkOfZ5MA12sO5qMCCDc5;=PNsrT3M3(e-W6=E%3!1DU@NQk1iFm!EazM!*ALsE9vKmMSU_Lws5FXTYQ|hFCI+?!epe3NgG8TNUjpU{|oSf?FUWxYG}718iKwk01`*y3jakoEcQiO#|TA?)<AR#D8Op<pbg538+Q9Z!neu_&giDhSa6vFgLdGzhl<ZP$o%;4BlAOv?_DqbcT?t=^p^>r>0JOeQ*CgKN>^17pbgZ3x}9Ixs~n**hI1EQ6<+(W~$|~DqD+bsuc7p%|-FWgQ~zI0$|P$W{NoYL}D?6>3bPQ?feQyJ%d{><~SCQPB~J6XgiQcz2Fgxc_F3r@+JHG->xRmVzsT-QWV=0&87=|S-HlBy?940qU{QJL7v-J5X*-Ei>Bp73^DK2pfz|;(O6`3>68{{bYnO*C`ZNS(E^T%3cVp;zfvG$4ca7FExb)3X~Y0b{U6i#7!u1v?HQxYMjEmaaZew!q7v}-D;Ssx!%r$_W`2x3&;`Kwi*J=3$%qpf^W(Ag%!Xh=K&%5&R6bcBC-JUBZhah?&ElIBH<wjLZ!fj{vI9LQ4K;s`erw0phB<JFVlyjPqw9;tKS~GCw=ELC<u~ysZD~mA5pD5@rrpZFH_v)(?&(J%ff$yTa<nK0YcN&z7O-&8jEm%=VdREn63x&PQo3F;`#21|$PS~`>#7P{0%}syOrafs`W`hLvq7g9qbaiOPE-rDWm+VrfRq~u&VcN^A|b96V6M^_S^3{MC$=V7C2TR=azH3ZnVo)-P02!usVxUtnQIIRYWBN#NXIxNP!KI|1lVj7R-VJB7SVZDCia@44}yM_bMjTTv>kCR)}A{7hy&eeSb9KdEE7N7MbVeVz1|UZm>ecxau6!&IT(`>evEQ)xYK6>cyKbMTdUo!zpD{AgKIqbcBpv3>%0@PC0M-8e++#96KBLDR9DNwwtw@g?p{*-w<NEA8+Rszf7kznZWr_OvTN3Jsyz9?@K;*CP)B|0xnMZQ+1&hSHMzQuz88v~5qlwASdHat|A*s8{%}IaVL*(dJR-Oj0<X{)L@@p-%(JrF$1+Kl?KgDJyo&F(Gb`}nA^wR6I4eZ0Wc?7|*a)fU5D4u9s{=!btY_{B;)FId61BUb^87Mn979AAbWTV<D-^L9U91+tf(s^`vBvz3aF0(fhkhfagNzyIf@dHtDwNkto;as4`YDOni__92N40@jw%n#Nl5R-z94130>5-KyA#EfegWD!4Q)}0zV=o&T@q2BGDTQaH5|nV9A`bGQN%I}hzT}le-$T@X<s7ABKpihlD;2spKUXrB=fA4Y+|Gq6Je~pbE2TX9tED`SL({w#kUUOIo_Lroc5ISqE_2-3ZpC@QYc2lyq@8u$zg8a!*HnT#JFo?*?bs;l6jy!^fv)QirCeg{%i$yAl)6_%kU~Y~PEpR585gKSm$kSwz_0MSWJPdgOnR1wkepFsqps&6F20eL;Y%;c6h#bTTEqN`kCIN~_xWuVzJ7U<irJV>cD$)wKD_KBq*@HX>$IuyyJUufp9&>Lr!sATXDl_8JliF|@lZsPwH|gU(<=iHY&>NHf<8>!18FQ`U@5*8cM09r#TZ^rv3To?MSX+^{=kG+7+sg(2v}&qZC^`APiAg+i`8Vx^C5Uh_AZOJqTP18qs+R}^5OFc%7U#rp7^`l1xwzsgrqyj{%&6HDXh~wxzcrl0j`oUMMPc$_A+x~F(WeTOTn1dq&<5m1}bNJ@E;>+wviITp1`azL{gWY_&B<V-6G}cS%k=5xyR|I-Qo_U40}wBI)dFz^={qVkSa4^i$ofdfV=k55sPOSK&WOA)6a+^zP;0$-09B6T^_1J`K_&8-4quwRHN6NACpUzU%<d@X=j)5h)g(<Gg_!SE(@9m{x;cL6j_F6Y{iSPxgnYF{L6<NbX<K1M575rkmrVmPqfKRA?j}sJk@H|%_=DUVS`(kRXNhaO72A4A%wO{+SrIK@^aPvpXQj=4idF<^!qiIO-FtC{0i-jKJu&5XA6%>KxP|{m#Os3e*^amWauD%Fsd6vXr;DCGT2^;iN<gf>gTBBB!GFhN4}*P#uZ#3CL-vPryv%!p1*Sp0!5PnQf-Z7phK*Q+0#Vsq5zPJVJ?e%BXCwDN~-*a=j31+grMuoP*sW~I~<y6xFaU<>U$LG8%iCij?gR+KF32bwf32<4DOM5t{$A*IAzj~CZJL%S!ZCZS%QtBmHUg2t2PFxcxAU*a~PU}l2Z=_8PlBDLg)IXdkjaG%nyuE$_O*SGZ*}eb^*P_@887_aN?(aghp1~IWReXsFF=9*mT9DVL}SP2#0hr1d#bZ9#?b8!mH|iN8`JnN)HT7cd7VGoR^^-N#({fGRh~odc%s&u7#Kji1B66@TK87#RJKXiKqf0fh)q^T%}4ovjZdt+JO;y>Vc4D%q=pBYwS=nuLH!1K~Lic8F_r&OiO+Keuz33oL@VZjDJp75QL>>H<4`%U<2Vye_%PrCZYWaU53wh)&K$hih^CWlzcw12eK7U<7s6`$9xVF^>dwEr7Bot!Mk};)N9@=uirv($2icN?Z|-<c?(m8`LP?0|E-AQeX&7&LA(A!II#W{q1jS}>u=$nfZ`t9OW$9DIfYSae!$U%Vm3(1bBXfl7J--*UCX=O=^oZ5IzC@*=twMv${!$H7{dOGf)%e1NP!PUpZ?JHVkxQyl1%vIQ+2!Iq$||n&G}ZCIs)65k@h{*;V9NBZeF|-#v7<BNmvphW>>+X{Sd$)SUKtHimNd*c+jAssf$<~=Z{rqdvfbe(ea?vpy!DBp>bwBUyI-i^uG>v$^iv^y?>-gjSFcBX@j5H<DRl#yz$sfOwY#5l|3!IYScoBl30(tk5qopP;_c}4QP&!vWYc)hJu<7g-BE+^NF(x-?YInAyPFC(6zteS(6rfizVwEMDTEl`U^^&+M(898yx5eu$^%HdqxpyRrV&|uKLGW)1oW<6r+XBw#__an;tQ$ID9GwwF5*kd^kxqU@h%?bx^T0zC(_tLCA}oOVcLjB4E;<ERT=2%%JMg4|G^)OhSOV&`k(g_nl(o$`H8QL3c;Nac8>t;HgkwH6vy2En_qmi{fX!XGmwlRF#EHC>>HO(0fCx#}|Vm<SOYsL;00>s2$iiA@N6%qKNYrzxF;AK_7!g?~kw)o5gxuHI?f-4OR%gG*1JWI^VeZRq^Cv^JbnQibIHID{W8C-9Fi1Lh;Srx*e}PJSnZno?fOTrgh2J9=<G@3#k^{&%PMvGJGuf8cG0?>+~X(NO@odQ+ya=8p+PQz_BP8&GgZOpZg1a9k%m6i8*K;d(kUg%o8)_o{9BH>q3?EpO<1vS6|nqn8}0iJ6VG<<OGb>2+;p!tq_~HLXK!id)*K-Uo}y*FrW&OSrAs6|GF7S&YQiLs!io4NrFXE^*Yu;))l+vQ!on#DT92hhuW{MfiCU)=sI^2rWlurpC*bbG3WFy&fpBZooLo5#rv@)f<r2#oR&#00b98piZ}10H?o839xyd@81c}XqSkK)R{_UiU4UwZ-UAkTNWCi4h|n351%`>dlszoXzU_Pm^PJh@3B}(%uE);}3AITU+#UBlcoTe>g(BnGC^8~LjJ8CYu*aN_R4_rA8Letgmozt!k$p9|X5Kmd?N}hy>u}vMFpTNlPN{5w#)i&6=}SwJg>-Jiw4^eQM1#<2NN%Gb4S@L>E@e@xw_Du`yjlFWm;sp0eLt{fG=ePNwLV0IREr08L}h<0_CgAUsUh6j0q6D=Gt2piI?l123A4&i**@=!u*B_VdM&+Hc+7$zbx;hm0;?H-Zka<Mjco&+yB$5I^-#t5e=l%`vy^M;{i9Vdu%VDA00a*J^ZpGsOEx*8MhRT!w{UiUnCW5+&+p>t_<W^DdR$ZOjFak`1%dcjuei)%7@jT*Md1l%(tWAKRMll3dTg}T&lk#l0(@^|%m;&X;4LI%V>)@RTuDw5?tvGNx7x?(2QTI~#!4!t3;_w(?h?UsC8vl=%{0CBUp$K*$I!w7s&Gzplf?=4SgBR<s?<WeyL{%LY2{iBlgRwC6%-fa&%Y8+LW?}pvkw_nPxe7m+eaMr9tcVLfQ4o-GZUs(g^R0_vqr*m83Dw+Uh%;=cm9pR^h)Pp=VXoX{2zcAfvfvy!poWYz(iD`=DI=wyfS@B3S9snhf2I#N5i+qM_hGtcjg3B`5VITrHvzF-=@I8mzTB%u}IMX7gJG>04*M2JT6O_ZmM`DSLVDZ5h+BMBZ47|b&v95wT$#A?WQ{f>Bz|TXVel(`q?ZKWoK6KWnxoD#ckr@XruV$Hw`5^apKp(wcVDL>k&E0qntzU&T?Z+I@`!(&ANT@q|jkZsz&hQO2xYAL55&ZvI~vIgwPNUgke0a@!Mf6*WrvsJ$&V$F)H3&s;_<8z45?&$oL1P#B>u)X6R%)YZncRgWL1>xXe7eMTJsn5amh*x_diFtHo}Ou>++`oR&kEfqAb&&B1w3WajP>;zB|+RKtwF`gw3Gh>in2SUQgbp&xsk4Wz)3ESWweje*2IJg1Z30xx-z_}Ixm_@=_2!E;Im$};ewDrsYjnMOE-lhF=wE>;a!rUb+};=gCIBpPQhu;GS2-tnXur}!R@CVuQ`OwShZvNyI+Jp>MG-u2K1&P@_)RtWg=@n;ZsUdrH;du9^NElxKomKCbyxok%cYvAEuSz3_kWODXc<73vQz@tpZ2kAg`1eJg_o^P1%1;JuQ*O#3`jdmQ!N{p|U<-Y5#VH}0wROJdR+cRNu>?%@^o2e}mc*|<*DiqO%l^t`rSOK|V`|-2iGO6_mc$6gzo;8vUfPqFTh!4hjVD{3uMpXN1v1^kLzT|(j@bG-bb`tp>R<=VElRMx9hOhos&ucT6xgJv0TvieSJ@uC}Fl2$x4w!YH)nJ9>0*GG|zdI)&^Z-rZ!j}-75+(rPeaFcQH<fAFV$BPod2OgZ>Teo1)?lk)PREsg7}&V}oQ!I;Vb2At>`)GwL#A1VE<Q#>m`VqQ>NeG_X=`S|KsI$S2dQJZJTaP0_?F@LslrxM;3?gq&s?9I$O1tIxf2=bTZGsqFGRmFjBq5_BP`MqiLe2x53sUlph6A)@!%nVn0*sIXsos`49b<kAPj@jTZ26UQ4@KyY>AGo<ZCRW{ymfH_S&?-q+D24chKpcQQ_JMCz_P}EUQmH&DcI1I!mt{W)Z8;b6V=MiqRbyEVxc>Csk~-D+b*_>xzkdj?Z$%06KAC0mZCuOGktQ=&b8BivUe4fCnIP&u66r0S{N%VAbH<gG>}<m5+C4!v&pWVFy$jVWZDrF<Vun!Lu3me~-@310q1W)PH-~K+Jh&=)fe1xuNTfKFRw(`RE;*<Rx<ZA<*JRe)+g1=pgQrqoxy6o%V?x?u5gdxANJy-t9YzrL7HES0ac!KQjbmY1n~S%^-SF8$@ou(2mbBhhHR6)}s&S8T4fH_`(;<Dz)wr5tn~9l0;8~cSOR7I9E!TYerm6i9(Gic7f9q^+(e(|82bY%<fZBV(S1q8qkA&&tn{dO3<Rc5iNNf=6sVkwr(ZdI9cY<*_a(MW+Fbfxjp<NIC7;A>i!5YfepCtMBO);Fy5bwih#?ccelqepE89?MFpHTJ~$15M}M&E(xhqnCe1ibplW+Kq8__6+@Kf2eO)OWH9g{c4f!j6?6KS&zKNeX<VD2KLppfRfkCKNaitUiFZibC;3G>4WCg)izS+587nQW^=EDrc-Si)<AdC>#2QbHpwUj8rWrhQK`Vd^wKM@J0j8w6kF6_5hnj8itw41k!xq5}adlmouG0GmeLqEHrIj9vuO7(LCu46U99A#d1%-->v4#cL2uL91?8~`Z8tOo!ggr*Ka4i9YA=H3SV7KkT|THvEYA=V`TF)eL~#f?9@$y8;(shLg{tDxydA*7P_r%kYwPax-p-A1}ygAzj;Z3@tQ^#qM(sVuwpBT=VMwJaw0T#$7)l>}vjs3T@-RUOcv3(XK(fx8SY9Yn0vA!cXV#WO~5FhW5-52r8p9fwIyLtRZWn-0U0ch@S^Gw6xekRVF5I0jj*g<S>mgxzLXB8e#S@vnlN{F^Vktxu|L@XBMJAA`ULN9em?y*i=8&c5b_GAi2wtCb-^%oNFrAm)R`cI>VFy3M`T4lgGRRK%$rx?*aYbR^^}ox58%ck1GzJ$3FJZx~juhN|2vpr~~d@w58()I>2h5&!XlmIqCWak)@@nyhwBvkYy!e-<KQz=r=^hyHVc7!wi3WX8A1`h5wUj3c!P5{M-5MzOpm<b0@zi!dkU6t;zy3o>C~Rv?N7h#645hznvG{J!s2(c0NUP!(2aW`Y|fM4i<Xsb-7)BwKQOaSP3$QNjxeu&N+%Nf~_pn%r*?heXnrQ&?dGLavZBRM%NO?z8HH#g75#A}TeR)D$%SG<Q6v<VF|Dp^V$N5yK;>wkEQiOEMbVBUI>FG$AH*YBNhgM9u<MzVi_6TGtqGgP=#@TIkE<m1yJ}uqdO4rc}tmz{m_xu+?ch62~|dmE!=ZZ=fS-?uOA1#tS#f3jH)1P}YF$Liv`7fge~#L?v^Xj*+N5tdiok{F(32F*unvoOpFW46K1*xTQjj(sMrWExPauupZ=x$qFEh1{hz_WHL)z$^jq>r!V^n?XH@nQ?3MKyb?hz5aqkgSMQd}os;n-i-WsNS))p~a@e*$AdV&_DX43IP%VMys#y4_E8WBAD4=i#zu~~pFM_QFtbKs{rZGW$;`-~*-_Vq<Svm=fqb%s=eDVtxzB;%f$4e4j(c5HzP?gnF2NY#e+7T7g#2m2S(+j8+hmNXq*Egk7HN-VCRRCPe%4WK#?8;eZfLc7@E83XX&^PD!ciTxv_UY>0Ls-2)b_nAN{#O0E*u5w>F^ZEkL>vNmBG~1e;dK~^oUi^nb4IStL`3R=GM)bprQ#N4d$2KMkPVY6TrJ$xroiW3*w0a5gz5w!A3HAvu`9bnVC@=|K6%y(-GW)5T5!YcK%r%mQ)=4(@N0U|KO6STw~V3dxU;Ew$;^Q~);b}C#SHlJ6aO-N<8<%w{d&Dz&hIDPq5`M0S8b&zQw9iRjaqZdPSp$`ZTXGho_o-;_Izoeu{oq;o;NKRfGJ$GEF}-PV(Wq#`M?N+V;V>kumaQe#cnsTFYUE8n3W7G|8#Q$2nfQ`Wy`6ej6BhT1moAhATWS>z2)+^+;CFVN$oB6#j4ylt|a}Ngf<=F<HY=7mkBJmLe@0fLQ)OJw5;T6$-GdeAE`g8#-BO%&uDcd!Ne<R^S`3V+Md)sd|1Kn#M#C&og7bjPcxo&KXC?Gu!GGm@@&0uHJnxAfB?O~DPRwOub8|SLBPgOW63kosXLd`jvQF<pHs#uJJ?OtKa~(qWXxu)knaG)>K>p*GBLYNAI}gkBP*1(3G1gGJ)&4oF_S)Nrr9_V^u#8`op)l70B=F2<MQ-$baFqI)iDS0f3fMdi41};_n$Rt6n+)|HGTg?PaHAdY>_P8xgF-O((YW<sPePCHdW)`lmnxDGz`v$&uoM9um*Z3hnfx{Gpf4AKf`j*zq`M<oJcqtdmI|!u3(Y)b-L42j;=?RRJC>Hky9$p<o3wAHoAp^gO--<HVGtg#5XsQV25kA>Kx9Kv*VLqYMw>@3=A&8!+5(yIgsmg4c@}jlXztxMog{k6s7HWAMTcXM~T9KsL4107nZ-Vjmw-y59l`o^8Bs$NHHttfz%Rfe<vsdG3Za7a9u@UK~@cI`tWcz2NEQzAkT0>(h&~2v5K~LEwd=$!U;W4oDH>@>pt=WmRTmmjhKy5V*JniZ^SG%(bbP9n(^{yR4tqvuLMR2PnQ&4|I18!pP$*WfU%%6px%xsz4#pfGXhJcczS@%G-+;FPztozK0k^FQ?M1_Z*?cjBgXg?A)+vWGw2Y6M*+KHkP<8bC;>15*kYPHT)XVlgSw0##upxdlo)V=Qtg31DyZQ!JQ$(I3pxCt^YyGMfQ_sGNx@<9qBI<xejXA_3RQ|bJG5lCyUDwiRxWr@V&&mhp1ty5*W*YbbEdq__NjL2eg1Csy||Q*z0wcgcRN#Dp8egELQ#?;vU06l9!mKzyjP!h3-jnpu%RopdjnxQcP^$VnJ-8BimgfWd|#$K+4=nNhqu<xe2%fxZ(<G9@DeopMN;gP-ukONY8<7d#<k;-B~u4`m$=W_<tB1S@si3{UQXNU!+q;E1*@9`x5`Nnlp^2bzItb5;%)uN4HDW`_x>E*;D!lkZ!MgSMqi0%t}6^3e8~1KDKiBJHjn_qe|@ErtyU{zN}!p-Z{<?V6wznOw#byx1`eDMDH#AD2u`})PilL)SP7GwCv!dQZ>K$4y^{qnVuS49tABW04=-~o&R?shV29$mJ2^|u{kGCB8=3-=lWWHBp0S)c5d5z5ciP(O?~!S>I&kneWbX9q&6wS?#0qr(K!gX5!4BBmor&70`JpHl_XQ<AHV6blQA_V**e9YslNX6&wM`qFp4{$yStBZ;M6d6>oSQWq5AE^SX8ysE<e(M1ed%@cCAOLCfv<C#*MA?|pHHtSIhNw?R?)M~m%|D#tk5NTE7M?dqGl*jo@wH&zWV<@>7Pu|u1kGFMeHN=2~$#Fa?eTv3gV};_ar$H#ZC$_)Y_QbegclN^Led4&~Fgoh4!$Xrla&L<`QrtoDhuxA=-Kzy#oj^NJ>UfeBgQm737rbs64R4t}W7o{tc~{yf@oymdwmlF<0V9289QAr?)vGELhwVC=57p0)df|U4kM315(h(8$|OOoqp|j3@iHt0tHNq+%B+3>0Ih*CEk)Jx2aXq&S|GBrBYLoR@z3*6$4x=!8Q`5U6Ps0)j7cOvu-Zs>ErQCPXwMH#jK?I%uOP5_jx8mf)e?v6$Bs!v|tzk*|_0e=LC{*<ARMCtuLg^p5s6=3+3uNu_uWpY79f+u7=Y{C*@FkS@%{vyA|`y2#OH|Hd(gAEBdG${E6ug1Vx{nVcF7azk*IOHUYs-ch{?T*=Y*M!wHhF4mLqqXM#YX?CESP{_I`r*Q51Xe0B9o>8;qK|5sz`)r@I%jc<4Ft=QI;tucTE0TY~$5zdJd25e>+A|)<=N>Xc<l+@pH{)^$y^tW0!YuRpR^Ve(ZrS{IQKBq07FLoB_H|s3V?#80lqqSQ9tX)K{X}#EH4sUkbG|pXf<k)i0v6>@}HAmaiOl|J!bZw=+_GD?*{`g+k6aT!LW^C~@fH^K-w>z_Cfi#gwy_0IJxr_pZ$LsH2J$;OI_lj6FuPqkY+4SA)S+5XTd?h756TC>Ra<b#Jy=i;93s>>)tNtQ|R9YQ7_fCOk%1(L5_RW-|+T|iQ>2lWeU{05g$&;&wktH^@w&N6z*rhXeE3jmNxeD#jMkCQ@Wcj~dNj?q3P_&1XLdO<S<WxLIqm1rT>GL?ctvvkrWm}}SP0U|9?#8Jxvt4vv(xtp?7Y~j$tVDRZrJ?}<fCPg;02mmM2gLDcKpGB7+xh|22Lhgp7OVRj|2?u%<$~}+b`o_D&A=P#;s7GxUmzi@9Mta7RXdE(1~ci2!roP)r`pr665Xq+Ngry`?O7jf6m!BfHb+Z5*?fGqcps`cbmo+;L?`&OP6twpIu~*IcB?ns$ugWZbp5<ScTyUit)!Y1WX9VjJ0{fV0zWue@#f=e9gEE?_2!vCobNC|=lVse09&gLEpEN;@|`6pqhP(TTwdxC-ZOh3I612MDVyt5V2Kw1o}3K%e_UJ!TU*zleRDt@y7n$=iwcMUhHFFKdz;qT5TL&_WGl@NE;$QJB}tmCo0X>ogR}&Q15vx=vwRv@s(JdH8*<FDz-Kqqv7aP5IQtG@k8AVbl#2vxs8{(8&K2#&h-HBLLOj3^_y27|$%N8h<jV|>+}{%tQAz4-!9?e5l)^J^bU};WElnQ9AcT`pe@9D-;C?Yx*p2cCF|5`+kv#lNKBW<l7!l2b{FHE?e46agZ&R@T#X7Ml>7_3hcXY&H#~6c8K|A{0r=K55>0EuVYpRQks8=3f4(%dFDHQ}_-D6`WL4|!<V#gJs1tdzMB`DL|sN!rr))<51X5N(k_+s?%6m*CdO!Vq}u_5_Cgnv1Yp5BRE%Dd(Fml~>3I^rb~#nbd{2P>iP=}5yepYfNyc43L=T^>|4Ow!>Uu4ai2#!$Soq{}svbS&l>=7~5GF1xj9@d2OUk#GOQGQiVyzySy6G;S?qOOlE7>GMt|)*pL;J7AgKvBcjUPct~FdG{QkaXY>Gp`DIK=+-Span*x)X=q;_POr2Uea{70B%>i08sq~Frk;UDr@HoifnqS9q4Q#dzMvc18T#%Uu0%T{bDamlAOBX;8=t0u?MKIajeTCpT&YdN4HO@B$3Mq0#~1EJ3ycFjMtfv8Wa5u2`EA|Y_M4q}Oatq3XSH6v7z{X%^l@SS4iG1a#uv?785LXB7kZ}M^}XqdmX+Sgn+s~hnC^t{!0FSY#r2+$=kl&EA`uinAuiVe+O*gNyJOJq96r8yb5`@rlyZ0sncw@s1QZaQ(Pmln>@McSq0kZK`ta)Dtg<BQ#-TIK#(R9F7#cZVV_(8#wIkYA%sb`9!OD1&zFaqf>4gY=CrqM5kIx?m0>}Z$e<2R);(ShJu>}K%mcTvLth$rPJZ9sJ-hopdky9l?8!C%wPRUk->2GOED6Fv^LNUT95OPEjz{yq`9htv${CP)>3&=2Pw&<%k&HcbgQm31mM|N@w0Dy>>#8~C~7IGUPjh;A_i8r5af5JYK+#Q_H=5FpuwFCq@7<yMQ;g2EZL(dKXuIZkCdL>j~Jverp3(j1j{o(OG{a^zd)gv(Ke&qOCSXD?%`<O;0J~C;HDzI?0<AuUtY`_)}3CEJ8(SL5LAuG`T6r<|Qw;_Ox3{z(rDMz^3w5C|V!_S-j^svm{M|~#nu*A)f_hE?H!mRG|z?50B9u%C=yHB~<aGG5kXWlK_;19;HE2GbBG3vw|v9HC6y&iAeZIn)7RB*5;)xT*~n@?_2z`a5E&Sp7-K6NjoCz2N^N{nQY3Y?IH{Ql9hy8Bo5lW!C@Sz=i@)Y_`D#fssQ6{WJf_fEXdsSg&T3KpnVF0UA7rOdR5nKxVf5uscc%86P|SHS#{X$CB+5@iMMJ!WwH%(!6e8}NLGOM;tRH+FmQbfRu)%KqKrig}YF!}X}YBu~dhzBxJC=eFx<cE>0~YR}9D4<)P?Y9s5)s2L=ck(2cHqGCqB43}GA+gDWUTrsgzbNA*}wjx@CZDeSvuXsSAP~+Pv&E8k78wzKbQV3uqSm|bk<|l@PYS(Xn%-<*umOXHZw|`#Y_C-B3J^qo&YaUa3M%e|4dB$)1>wZHA95kunrBsH0D54ewTYM>!6l{@);m3O-e$0@P)EI2D$dDB%0Rw_%cxuWMM|`&nKRF%LFxx63F?FRiS&RQ5R&7{A&rS<G{{_yDl5V2)r$T)Mh(zP3zc4vbS2?f9<Z|9!N2<~?&wwCPtZJO;y|}!U!kxlw2(2yF9zrcO|AgGxi9ZNQ4DO3m{#FoiylSxV&4vh4l2HpVhofg`!~$c(;L7Yx)PB*kLRk#?xjl)nEdk%hoSzGT$0*16S$i2$af(We7Zc2~rhNPND(3}Z#KRjA{78yQeyOH3`Bku(-w=OTtY-<bZxJ<_#BjZGcZ`5e2MMS&(Y{|ZN=v{dUVjo42sAtVen?^oaBL@tPN6|ClEEk|$!p@Os%s;suym$s>BjJV=Jay7CShc3a7kOVXXM(SV!^;zX^;|>kn8%+TPTnd3@_^)+l6M5sdDfW?IYPzPC3i_cb>2%qOJj+0jqp)!3s1VpvQ_A_SxOUEN4if4q3HDf&onp2P09}k0?5jUBM(uIU_V^FykS3+7o{rI{`D&!F+y)upUfxv-BP6%6jFyh*cON@pvp-Fp`<g1oKYVzaxb8nB?tj(l>`Xxz;({Zm)SoD$wUVnhxwFblnP?Ti2(S|49i$_zOy*z2g?kY|<cU-9A_nInZCoyE(iS>HQ_iCIw<<*p({BKK*kEyKb`S=rdvJM^u@b0&;M!B}o?WQA2MC4FLWsAu1^0z;TmF)7C!@;}Ywcf$ISLw;X9WL3L|)?fAkEi)M}0**aDGQjgz2bWlnXTxvm!{uQ^hNCOPL47GH@ut5_<$R4MZ25jqxdZtJjw+kJ+#KjkCXt$O6`v#BUsGpAXH}EATzcM;eH-)tNSslc)&wB{4s!<?k7S<Uz8V_J5cw`~}4SEDXNoB@Qzz`xqocZ7rFAC+e4?gE+Rc^0WZsFWQG{9!%Asz?Dr5F%DPJY-F4)AGhCPH!>9DZZUccWAgMTDv2{|e^y+EIc>I)CSk9fcgM|2XKrO_z&T(H3eL9aavHyKSa@Z~pB8nS5qVgo2Hu4RAd2xeNYBMuL3=uTcWqcw~G5s9u7)Y=3%6t-e_M)lFB;zr8)VTrdICmr(1k^%*YmtK&9A<&9BebYl+=Tbu!^+WmyB&>jv{9J~tPP)~{QgmsbdfF&@Cye|>0ACRU*EIvgU;dVz$<jp|@4c`ERp8#$}1$RdRDr{s&SsN!LgyTIzPy?grFd?c#0a40yS7aqA4Lr*C_eZq;FdLQ?I@hGv>Q;J4OSA2*DE7N%3`$3mxkfO2)DnY~2P`$5ivm(VxCCpon79t?RB>JL!9S8ZE`9zpa6n<>gaDd$mCD4w|A^gZ^|i2Wa?fGKu3IyZhlsmr;|HJc=-xB>rfJOsa-`&1!e$kvt`Q@BbtX)yi5SVQ{OjSDl}iX%+pd%*?!|wsueWt~Oz}Uxz4egx<omCl>W?|e-OIR<!sA8lQHDj*_C++V_JfYMACdtrPi*|%eyubO_bIWkt6z;azx>y+HxseFZeJBCaj||g^$bpWWzGFN;Ik<s2;CVgw*Y<=n9#uY4HWSyA{s=Lpff@7F!Qe{8U&EN39XxSIzq!sfFJ@drhZ$9C!qXTpSgsAWxYybA_AS6$s6VElOr>}2m-QYxP4&d>2?Rjvia`xGxMn=Npy5woE$PRJ@yJo+2;7{LM$bH9ERlrc&!3GZv8C27>8O?5MQBeg7GALp<&r&7mu}Mv8HwL@?;Vx^*7HJQUI}HtKX``cf9|BxqT;Iz&>rcBKt?|A%xX{iF2-cw6qZeRsl}@#1Pd}M5hp?pK3Fx5xi)C739(`HKqmGM(nv9S~KQEAZt5GI{26yMULeNn(hU}qb{*1v*TlB)oJ_Cs$ou>w#+`zWdBYYjYJct*NT=QXgqX2a(dS^tEBd4t0epfR|&FhAznVPu%w~l>yAL{N~!{dD@%A+*}RQcg1-W{A^_b+Iuv&r?768WGyw1KbxAJy>c}OLwe|x{<PY$tc>sS9qw&phRv4JFr%QH(i?8ua(QWUTg5dcTd?*{e>XX=l-xN2C85HEmKv<xN_4$)HveHFdk^H4hdyma#pH*VcY+NOA#cIqqSI8h&`)3T*?M+s&p8lv&Qdu8zD~4_L#}d_t><KH|Q)q2C9qU!hak)OppyS#~Und6aRhMi^M2BG#IJven$_ZBLsQreKLSq$KbC=hW_5rpula>dqbqYdrTJqFQjBa>A9n7o}lFPm+0-+M(Cef?&g>rO@0fun;P1T_BQ7ta{t>+9`ylqZ^Uq3O&OO@gNocn*Tw)JQv(5!Q01G3|ocfuqQh)kIK+d?l$YWA!wg-A%F8cC@6AylQ5fgn7%a4Vib$w_=odSVV})Yg#$3GMPx6&WRw0@edG9dmEQb+}>EfE@M-Wmo}<JIF{kejuJ^Q-iB?G&;Wil;kxQJ%a_T)(KHj+Uv&Xgt8yw_BbJa1gL#>4#T?Ah_R60eCKpz0EoRSMa6CCUBJWU(f@qdbFRgH5G1C|l&w7J31B7XAPK~4nza(Hc<RBYRP6rZoVMT#w51<n;NBsGntuSJ`^VWu$U)WXhLp4K>FajXK837+UQW4Ix!NBL;txsHZvxfo;uqpHwJqq5Y>z8hf3nLh#St7I-@+kzpB^(NMv_w`*?U|6`H>~DgC4||gzPQOF^|!eo-F-`mySu#q-Vsuk%n4HjhRUR2&p;9I1UB^0J+CYp7hNUn;ZP!`y~Cdf(H(bL6@uoneX7iq5FzuVivC65KkVRy;~f^NM&_NTLd3Yssn+2XPw<?p?}z;Z1}LY)zD42XZJV4dEi);oewUn)ExIryUy)nEnFAmHw`I?cW>c~#*9Q0sAeicyASX~sZEdVhpyxsxr=2(P)%j|BI6+pjWP=0mD4>&Dg|Q=isM46=4Esj>Hz(ngD1*_Uf~IhB2giq!;Fr}45x-o`3Lvp{Zu}rM-MU8&tGf#to+;8ncjy|%*|+cGTgV|V*;OsFSgNGsSS<8*@}3P=ksK8p>x-G3(?d`Ky74X{t#qdQ=2GRg${9&$KUvt9&i^>G}D(M70Baibc$$v9QGqu8jT+w<a)X7iHokcIvK%G#bo}F^u&Z5pni{eNn?t5XPMuq5qTl@>)wmTHu}z+&O~tN$P9peJd>!K7M%zO>7YwUM*b;8s7j9&Iu-dzR5jfUqCL*{+tNA=X7FytozlH4AbnP-_U~)H$-W|^f5`;>LEjw7LHwN|)8DEy2QTxrC<N%FS+`=y;jtKUZ2QS@2jlgX#OnXb;QlJQ|I&o|9TO0}JJS%f)H5;_MFK-yn|Kci<X8kUfr97JxONs(J41#2a^(H_sn>xhFjtR`S2`V8{U+3*%+eV*r%uqsZi<+!pwqJiVx->UTUZ<hW3}FrGZG_lgt;>;m>ls2Dfs4Ka$ERI^*z~k_mIuK-;tcLv=?-vMp)XBq&09Nc$%@sQdMY9I7zoNF)d4%9b*+L*;<`ll}0PwF*l>eU;>QD1_aek)bX?-w)fw?Pg1mFAK2G?)lK7fKX{>^v1Hs>SHXX|j`aQdG0&ym*%XMgON}R2##!HQH1xs`)TW6ZEA_uzvx7}z>PF<wil!d3nq=JUrx>rI%Nq`otl#HSwd*Pz=~aUK5Ifowy}&@cQ1C|?!O8l~ILyr6)X5gNO6U%Z&eDxqWbo-yLbtAqpf=oH`^r;g$)KSZF>wd5)f-%&c#yv>k8u;fLJi2Dq%t_5>JHgVGqM%_9}d&XR+dk*pR2UklLcY%L0LYfws213hNq_i&80G%fN|f_ThbH7>|DP=my4i7IP<90WDKu%`-E*p;?zLSl3(LM&=a3VMlm|exMhj7Jj;qyk!xp(i-ox2!?!_CyTMR04AN?Y<g4cf4`Jl{l-H0&(k_r$A4u0C1@#-$KM{zl=KLTE%ywK;EpKaPMU$Rt28r89nVaa8;LB@Y=p?1cd!cV$G%=xl{@!4YxjW}Im?1``)_4C)D!nU%k<gI539f4_;M%JE=7mLQ*%VcF0hPiuM9^SIvV9sSCUEc2FHJtTplOuj5!1Eu5;M`q?eR#b>#{;QUcI0mVKRqPS0i)ZOt2e@1K^=K&@-e*A%*~HVT&+OY%831S{{RGC1g&TB$8u?pAZ(g#Vrox{lwX1T%YiBiN$p|euCqt2$oh?M^&@Lf_jectYeYr<$s)-i)S3hr;sNPubXflmOZT2J-9Pk0WS{yr6a?}ihj{rW9JvFSa+OF^U6r0u4?H7%wi$ad`P%~!oUJ%>qCcnvD7%`4)wF?FQjXXXd3pPeBjyXhMrInbIs__9Q_AL6CRH|e|OnvabFip%@Ko(T9+JwwG>%)Z};fq@KK)9^BtH1<sL<<qzAO>ULS&q=$@Ohs<Kl)HhV@#c76?-9ah;3c%vVCp>PHhm$aaJd+BeT%Gg?NU2uv7NT&|go)dMzhL%c)WdsfgfZQ=eC*WaIWlZN&4da?Lw^Vd{X07Od<5tD<3lzP~D{^M%QVc|v3JdRzq3gw*`URdpU;)fgLf$NnSQ~R64}jA`DS<1#gHfDQ2%qFv)2yX!XtY0EHoSk*5Zl#o$%Jr^BwPY%Vue|Ng7X%4jqq^SsG?2!el~Z-ikF~|yr{e6@mNc<mTBojt_>iIH4e$ibVmwMuxt*ar$mjEUS{dWZ|fBDLZ^t!h@gFb6hM7tjArbBai}e_%sCq6u?)xqv3p`2aG5z@+i|?32bl;WUr64)ufA10SUWnk+7!q618NFe+Ig?z5V^2~k_`QVi&6C)jLKK!POp%x_hk0c5wthwjeva@?X_CDK39epWN-a%FCFwD>;FyFQY`N!+%2}NUGL|;1?L30q4%O9Du=%8F*{e2@(an+RIR5K=Hlh7-?i*n(FImbsI)u&%TL0o{~WmA1WJ4yn;;E#FpH+s7aCTO3A0kcaZZlHfmtGKJ)ICE!%hVrm8K$qmfQbU9AH&Z0N2R`SE7@T?Vn88kGm@e!}fD0(W*jiSNy?zCz4<nsV$B8QPZ2Qm}L?iOh5`h%Nf#VbK;#5us3v?)O}ZwF%-H990hTcX^TL%&(k?yQN|Ue{PhCnxPq7`=Xww1U>x56Z`o-Iu{Gt-*CXLRg2ZrLv~ARF<Uupz-uIY{Q}y%?0O}s6&P81?%4L|D%ac(XDzg^uRwIl?PwGGu(lPnEeLW^2rjJ`4Klo5kE&l>37n{~2uLx5@vUR`wZp$i|mo46*Fy)EMw|!Wtb1m>)%XdqzQ1V7ip|TdpCz3JZulv4M;B!=7nH}mMv72ZvDH|k+$$@mtItKc1aTrl-x#X2gJWOdx!pr@Pi>AEykII$VJ0>1@!Ov2EIqQG*M0+{NB(>!5;UwJ|t`6w?X(1EorPQ)SP0{XR(5vp48x|;?BVzb(+}#!f(E?xhT-z8$L7A!Rzk2L3AlCTU`a!nZ$_qSC|4OQDp<_{tY0_wTK;BwCS?~)5Z=@6#p_8{|=Eh>uEDhg<2{*?}U*zCr_+cmO=J{ku{fSQ?*#S+=5W7VJYK}#9sfX(J`vc8;I34kk91cKB0s6roLw>83Bs*{3wolP7iK-&t<z6vIZXvSckR9Bj{6VgeksErT`7S!Ass=s7i&y4Mufz56_(Kf`%{?;@;1cSX0~#IPK|P;=W2a{paGsN#4ZhqTi8G!9wXlVWQVx5hP<|azm`S47Q|&%b(5jG&$|-XtWjm#{f^sAdYMqX>4ho~3HxYe>PIZ)HPY?q3D$1NK2cu_JK*_;+4xb4aJi@0cge18oyQfxL2Gj#*T^b5E88GzWWS;Fib?!&sww@gRAqd>YC?O&gyph)5@qf#%m$DvbgM1{d3JZ1gAXCUa^y=SQcW}|Ej%sggMUH_^F~g|h6F8h(RGT3W^P9mGsq$pPi+;|CEt40Tvoh5NWsZeBAS?LVTcKW(@`4$j<|e;|nVHlhlQCFXq^lpsN?j%%_Q|RsdVy5DsgS%hV4>h=*z1zVW@D+gts<kP8FPn`O}nN&_=kay3o)b#jUcK=mex=aSgBKl9!Xnul&qS4*Nk#(Ht9^J(DN6RGvdun*uO$a8=@F`-@jBFbSylq{Rk(4SWAs(N~InLJ&!%|SfxX_FD!B|>Gc1)fkD7xcffYgy1>SN(D5x{V5Po1FWA%1ticjZiuoc3h<}4hVN$Xtc~+YpWzA%&%;rYIV6g#!lUJG=`?|R|YZms|Nn7p*<Q`OOB~mRfy(2fZHWOn{tF@aiQyi{oh?mX)d>4@***T6_z*k!1Tt1$=y+tcx?4;R_gNTq!w4`LP1bVJ*P)q3!mK_DUWL|IbAPCFO4@$G=+W#vq=<0K`1&6@;+_%<k8=AI6Krp&-WGbz09#^{n7TWjxsvj-NNOu!mreq^#aX-gT+YKx;T{KS~IFvx1X8TQ+%LbaF4C=k|lCoudG?Dur!^X!-`3&Ps87B*_PfQ}^b6qeybvS4wt9KP7pF!@?wPnUK7kwsoi|WcP?6XW{-Lr%%FMG!w8QPfA675ETYd_e|k2QA{B;dJ@c6#Rr@h3eItlvsj*mWJmUX!6<{9b5v&M%0`Lbee2n%=bz!NbA_u<|32xDby!Co}S!Ukbq>4eX2`@%QFJfn*#6hcX=S%>}w^G?bm%@(ASLxd1!#Jl=VDOrqVBa31Qbeo>ARYs&k>YbDrNAB1BVQvrPSi5(s974B1|y^D*uQLKNFq-|Q=vsVvePAAMS#K0;&oll?JVVrAluPHd(d6H95Bh6qPU>4TJ%UOS!;phGs{{tezIz(WCAFUIhK)GRM**ENvygmw~#a!ppobmi=Z&E>h<tvb{c$R*}c_u$=)NUq1l-zm&ELtr%(`Z@@Eri#RL@}*869ln8;Z!&!6(BFcIpmmS0sxm>xWbitXsF}b8+PB=<%28^|2Yj4n#@n9{S*WQz7cDF-`Z1c-sr2y*b+MH8Y*wpU=tp*5AjhBO>cpm<$+O7Ck607jZSGT2y$6qpI(<I$0VlNY|0J~EoV*+TZEfdaVInp^~4D@u9pS9?lT8Yxj%i2$5yLkpgi$F=CKyQpzYm#5h_c-=PtIja6txN1@u6GZB&FICl10HMqHOIac}wZC0AWM7pUyT!2zVsnfi8Lvh3B$O@<xfGGZ<5*F0}%%OM<83sgD0hXj<Aq$(22z=~?+FMx$%UX@ffHQOkzgqN+$N|vg{8ipUB`K^ihd89s;g55&p9-6Jv+<mZc18DT!ndPqvz*qTEi-SE()PRsETnzDzR0yO_ktGM>jn702M=1Y#4fMv4cDo2q7d~2U{pBUZxY%|Pf);$C0BV%t4=2Y!I5=4<Nef)f8z0G*rfiR9CGQyul$c{eIdvJd$UHPXwsQWe!4RSh81lz*KISToxhr9bgK^jDOXR&v#LPsPF@aiD<tpo9(rOFd-mLA$m&x+JB!BtigW3G(yb5%V!z`v$PTwL^#7Y0J8#FKrK<uq*k#eG&<p}wor};7`emw-^wEXueCQzo-afP#U_$Y;1Y56{gdSQN!>3|_MAsZ5LeHZ+n1&r~rymIOrY1`yTVHaLoq%ZLsDt+*N?1dYL-Kory)68bVdqJf<upCsyLp+OZa=w>G<!{7KDJoPlk{pnUG4iD%FO>>(ejKonNsk!4Auciq8R`A6rGom&ur}g%_)<VACv2c%l@Y(UMFIh(r#qriS#h@pCVvQq)aovfic8CakU51^nNoZ(Niy3g60lfR7jj%W83N((;yN9I>boll2c)~e6c_%Py|ZEV+t3CakIVjsLnNTL{l;?AOVLM{t6%vo3qq-jCDi~!KqTJfylHG`jfR!2wGkS$n>o|`i5Zd}ecx(&b=;dZ^L$3LHQa?)cCESi#Xs5X06Qq$Y$DeWsmS)79Xc#|>55BV$IHuv1Oq+QO7IV0$OJ&%S&d~t37USC?Xz5i=mRC~s4~0LnE)!$dzsT09sMr(Wf2#&Jk5&yf?3^5y*s*aO6jd~81pHGA`%k;_5}4Qfqy>Gfav)>z@AJturx$p@<|XlmO`hRRFeW{m*pEdF$h`}?5I5M{)!bJBKJ60OMSFKEk|~6qV+`BH0D4jZ;yndR^M1<P~d>g=WcG>Tjw?|1@!che5=Xvp%z<SDs6=tTZX5_r`y;opV|?cHqZ9njzRAKfbYW5Uv*j!H-&YM03h~tu`u1PjOvi69f`Y>QCAB*fr1+vxVpT6^;<fmD~xTxVR@Gc;_y&V@A?Fe&xgCJVbh*}A<-mscR-0TuItasP%s+9Vqj@06P!L21{tmWA;Q2;s@F&=(L#eIrR?rSklL#uj<Z8>Fq(Lc4eV;1jsvT`S8fyg{cXNoqfO@I6wr+A1Bzhi(5@6YD#DWMSRergAxQS|9x8Z}xm!C;?iKa&4cNG;M_(E;`-2~6{(48CE`d)`>O9Q**@MUoM(D9T%--AVQ$$M$I0vXFMmtTSeF_4j)FS`6ywpuJXOGu^(q1V;L(S1ty+@P@7+~ciCbL13K^B}1nE68En{*B704fX|CN_PJi!|ui`^SImC@HVOrT<EXy&mNQYdWtZ68Kw1CBU86*Nf1AS<>KPR%|>1Sf$LDv&iDodT3a1AI&CG)WfM(3OVTw67qHn+_T)+kz79VAJvY^I!e;1wRX#*S2nu@x?UC-t=-GVNg`WWlgP#Lxi<hFWOeLp3IQ=Cb1rVryUr%{2^pX3ScuA!nE3%tx5^p9_jRut;is~lRfs_pHgKGIpt<fG9}7YN!D!-P6%S`|UCt*Crlt$d*@w=#)fWL=7E*_7tXVclmhRx9lP*YH4Ho?$tLW4XL3(nBAgY1)4~=dX(W62flHUePRYanU`mxPP8ssZ!0VdB3Ic=_Au~xwzH%Le`^&t8<3iXb2uP_Ez3>=aSf132bw;dbWLRl?hQucN=zW--ig}~UVS_dBmLv~ITl1`ax{T>PWfjDt3fK2Gmv&&HE2pn{$<ZYyWgPoJD#X@EFt|DojV(t!Dbgr@r0b<(A+Z(GLUYO*pX<z{PyaQ}Li2CU73Om6eCV>11z9)P;#Xj>CF8?b__R~di>{8~=ipdy?YSgmX5_RYB#WPqDIL%EF!6A4Bg{O}>iqpwL$b6o@C&S&DO-DHb4I16cINNft;}ignrjuRTC`|%3L}aTFLHRH_5^mom)Yz)(njILYLLNznWO5kc_CY6_m!OqNdBy=3Ns0(*B)zfIzxzORj3_d_4LJ3cuPf$`Y&;sPnTEFoOrb&iYGqgW#7p4|L4^DFEkL*#0r|VaCqCd(d`p{%8QoQ9yo_e|AmY-1me7)oD<h++ayDl|^{u8SKsfF8S;r22psOBtKrhZ)9R9205^T`3TK(jMvuZO8>BaI#Vfz;k$amcSNgIOBV^hy&%`R6FSd<z`t`t<P4;LBpgH+?*I6_Tsy`xx8+QtM^S6DzSp;1XA-;8!vOB6bZv!H%O*hDj;_mQFiX9f`;UUK2n<7$Q@w83%01&-EEw*d011CtSlX!@BKH^QagYCUE6?_QMfQbYTRv<5q>y{1+VBdWS6t@hR>&y~rk0}c^379E-RpGW{>mPM6rj(#-FgmdiIgjpmhx`&6aVVBq<p`q^P5P`NB3hfa$d|Se_!lp=4>J+)@(z?8@(!X!_Bog^J+}zIP8Q1mJ%0}`vHAzStnXG^|eFn;33lAi6|NaMdO9sV~^lg$N(pB~0@Sq%H0Ez&xO)885zDT`_x#*zWs$nFESMBC~=u=j4tI!xv;|WvipGYH$5Rn_80o)RGtBF}(x%0Mz3e3$D_a&<WRMKWPLiM9Wm#P#DQJ<%9*GjO(t~gs*QTsJPOM3aXB41}Z?BS0KfpYb&+=1d;9_?!V9uXC7)lY>#Bngz-Ln(Wt(Q7_mnb@-Hhwm;0N=o*j<sQ6TRPMR4UNA0_ZVTd_h&<dItP@Njd~uxRQGp4F0X9Zo0R0o83w$y?PY;lJ>8<k(a6mA#he~vR_*Ke*WakAs@gqSbMwMB};WKFk0m-(sMTAB9Gn|cdahID&j%ft7en-tx7A;z&Jg;gW0(=I8&Yf8+_5q8V>eurcCAmN)h1mcl$xK;B-w3&&tEVKLnTm7#QXxqk<-!(URO2&>s*Y0fUI^YJ@lVH6AqRA{0jj*1AVC0+I34`2Bi8*M>o@f>IKv&ualKq(AKb}!tblz0%>kL~0~?wv)*sIi5uw%6vrH+alv2`{E3KicWF`F{{f83Z0RsXV0?{+m#q>O>9KJTpjdE+af|<(dPJB<)+#oZ_ELUHubu;VfuYP37R0p?jpOrRcj29zsuHUV4S$f{pJi0S~sGQXBYFyJKoF-i!LP7<C3Bju!#@+N}##5=~k<9}q52c<>Z#;SHEDKyXE*q-ET3~gkv+neL<}}@=g%a<_=S+`hX`;$prKi5-<5GSBk$ScK&1VK_9OtNt{u(DT&8!DCH`{LO#wM=FGs*HjVD>Tr#IOaW&LU*NfLIVvC+bmc4SU{`n$LKcgPXtGa^+vM@-%5~m9t%Lrkcr4X6L0wS8mi==zR(WE+7g>9=*r&x|)+5%_*=}$1l}hvo$CgtmAtwK1U6Kd9+;OXEL^otu;!@mqHEXbaHP`<$p8-krW^>sZj-Y(l0I9I(u}}&EK%ZQkD!uaXCd%;`6_9#ozG|OTLw~qp&7o-{Y%qt*fmRHf`4Ey#L0PskYG#GX7Pnk%9voZ^LbtzC4dRoegWqii(@w_8DZCw4g#@J}k*B%z8seAv_z-=D%&EvrO+zWzWrnwwmqcag$w#vs5n}n2naq*|+rGG)=#=TjbyZWGSgiBt;)YoC^+-rqaDyW4gZ724(f;Il7D(C3_4d%j7I=t1&5S1t*+vFZbf&OU4hK0HA|r;6ub>YweibE?&2ljTNO6&m7P7R(-^W2o*#DgkS;%C-6k2YhLX=gqh|tt_7?)6)U#@^fkU-C%0PVMBQ?FqUR=qp@1lx^#syjA-SZa77)va2!=b=frH4UL<hw|O&l;JZly#*V%ic1cu>e|U46Cxw_uQG7wIk*l*rjxV@p{~OiW0o4k9qEq9m2b23#g0t7O#zqz@~UWdn0M#V=X33Q7ryM2QqDl;uK#1O^d9sltS0dre5B5)x&pur4H%i3pNaGEvUa!sMD-lqkoH_;AyDcFUKpMN6}ZWRV~*ro;%2NJL2GGQ3C}Or>-IVH_NxD8vQ`Nqlj2f|*SY-9%z}cz8Ha0Wl*iE(=_iBjbohQ2eu3g-SI`5~nI5r559092~ktvhzkZA`I7y#A+2JBHl?)(c*)`C8SMhF~+l7nlN6d?bv+I{LHC;$()YudRJ@9-g&8Zub7n0riv3{S4K<}yS}Qb&XuSi9#v+|-bOpP)Hm`ADx1yB6i+cxWPx0kTc<L^R}3@!tT!=mif%z}&M*^mNv!eoCb@N-mov6X3%TQLJ)F(!W~Au4%Eaw2eiUM@s!F|@)6sNVf77{?cWNVE+fFuS{>(W}PpKA6G+icEls}nhOF442_hY5EXgM3(Q|Ytanv4q#=rf6gCT>K=tD2mR^YfT4el~W0$MbIciPxI?vwmCkX3L$+x(^kVy=sox#6j7TjkV2k9iH^_ha7SHl=a6jv|Ok4i!(R}crr9JqP=L0G8q?}%G4pl=RyXQ(a{*e33Dt&9i~MBYqI!=q7|*FqADTENi<QS3ptrEghiAJ<)+E9d|8I+W=lz^0Tg{QL;wr``f!L2=wzT&Kwx@cE0`#uP*ewH1G`oPQ5NJr{bP-l0YEs3!e-pq-rXtd%x9lV^-2d~ovPL>&M=Dv1PO?*IA&~t5z$PSh{(vuT9k<K+M?lM<CiZ3VvS_@St0J?hP4zBi&7(!g^~<IXNf>Iv_fK_!eWEsu+ib6HKr}nGBIh+Dg>}tEao8@KUyBRWtk`z7O4>HQ0qgfjDtuR3U6ZAG<8@g7vix(JUT=uAs!s~K*xyHu|_N%i-jx}5{d9o6cQ1ViR43Lo6@q8Z(#*vE1s#`&N3^T_0>`0hz}7;`G~33E06Q!c_j<2YVS2%sWD7lhT14pa+GY9nLV@Zh5Jh(jac+qwohKFVL~WImTHWyjGGw~vLR~wu2EPPa~a|v|9XGBSNSicm&VHo<}M>rx`HesYMG!|++~3f3sGcHT$02Dl0g9yG6Jd)0SFVE*g#vinQtW$MA#9SeYQ*Mve}6fYl2;=hb!HF%iiq})(8>=DU@JA6p5L3$hQ4czisbc=l(alI%ACv_<(lvtl9sp4Us<^eKS88_yF-F=R*JpbTPnjveUYKRhjv3f8Bki{^o9oiAl&vcZ)Ke3=El1hYp{N-Zaj0`@ZXT@7|in(sLo=U|eKiWO6;YoNmv|rH%^~SNoOh&zqg;T*99V5%Yd76p+ExB%iMI?8ZFB_W6w0xxuj!+Rhv|4KkX{YQ~%2*}d`C+jEt*zJBO>>xLZ+8I4UYe}^~s`n$h*WA4+&uMz!gl=0EXfG!Hq@Y!Ui)BNzbwf4HUyZJa<s>jENkdP;8WG-Mt7%nh296lTg;{pWAAizZj)Y150D0Pw?&gM70+RAI1&b^BHy!iK)!v5idhqsJ&BmoK?3>^WME&|vDf&c*{>*IuSa@dNf-<ynys@O}tAKO3G9q}`_^|L?ociz^Pnd$%RiPxF8A38c3FhOjg-f$xSXh0gG_C%*qMgbhqCqvuIef877_wM`S=C9b<t$Ez;TkFi@|F)S<bJ#h%>8fUTpR-nFKJ8W6O!OO!WSy<S!})MFWZ;0ITWUA%%>HKFbzf|4KU>=)KWjJQ_oJkl$LqhTjgxg>H63(*_r;pN-w^_0KcoR2jHp4c5gpqM0SNejG8&naS*$dbER9zLKms#i02~^SNJ9deM9-o;?>^|)>Y~z{H1w0A?5hB(WNC6;3OIA{?E#xnO>IXj(rxAG&`+v5anVX%kVUGJlqsTE`2OH*0v*d+0T*snmnYfdUg;4*SFG&auXWhOU~!((E1y~6lg7yi(0(BTwyg}eNs`d;?n)fv?;{8ha@oTPJOKyYA9USnp_@3K9Mq+u)9l4^k#bvM;8bR0VKqhy%=QC-+7*ruFnbOcxw-&unPS7`s?n50Q=3+-tbqlz&^q68bFwOVuPgzE>~c^p7xV&GzUHzm7p(|gsvfqrA6Y~4qYCu`gl_8}u0JTc44fArJwS!H#@qs8{l1KBW{^@u#4jMSAyNmq7EnMyFVflyBNg_d5_RICdhuAZ#;ITIB~$K8>jJdrszXx3qS}-WC^}T9h?S&AjHUw<3nIH-X>w(ZSH*8RwTL`@yh=|Ir^%UD4O2kV*NJZa+b6=BVZBPg?VYe)8jp6!fF$^6R1cd;=B$cEjI9?@&fc!y|8ppLJ@Jhoe}re3{0*gk8TEjSd=jE3+`EK|c^6XoE5LqfBg)}Df_(_+R;Wi0=X!9$`4&qmyBoY;RbLIsYhR1?;ehmlSS)2ff(P>r>k|06@M=c*N-6G&f)ubw6$2Ut^<S~f^d5kP@GwQ#bLz*G-~`G}!4P>Zz(NEUBMt?aoQBdu3cFaf*2ms^l?m^NB&@K3M|7GXkc%DyN?0^I_RM%*;vlGXh#cS85O4INoaO$&56Q<bI#KO-m6KUj4fk<-;~H=hsBEIGT-;5gF+v=Vc`I#%-8?*d0P8g>NRF003v52I2JfDqGnJgoG6Rb*+u!@0+#l_p^pIK4j&{c=834gpW5VzJ;%R<w_4QIZm7teGJc$1FFq`a{WEZxl1e7wLjyOkH6tloE4&Cn-_Dr)8A;bNoCisfCXsfsjDMsVrZC4i|<-<=`Hmx~ixRnHlN-E?zB)E00G0z#oJE%GLLgYIzQ*u#H#J9YK2v}R!(g19ZNs&>1RuG?xYrBl@yV@B%YlHhY#i9>$V^DtnWQ|oDPNSTfCX(t^&`AM)bRAvfzeyQn)Jrrx>^AZPjS^%)S;$G9AhGP0*FDX#mffWJ=@RuqUG5#=2N=kj=*K&;JHp5<h4|%Mz4q)yWEi|WD=_heVN(D#C9J#IB~O8Pip)0dZXZKL!hUvlye;6@Ghi)6H1rECE1E8@4A?-Ph2^Ahcgn{MT<&P<F4$v({MjOkplH$Ms__0bF(Jb@N_j7u5s;rW2l7^y^SO+Q$3Wtk6k?EOJd^Y8+!lq>#J?VRgo(r>L}U+5#Q8zsO;vV%3~x*&@M-4rRH{YbH)o*O6U`QQ4&nEXz8T(Ld+lzaGDvXltst#pd43+R$a-&bnAImRkeomsQu>`7<>~ycctHq$k%t?`ZR85T=UT`XTLf&pQ}TXiGc{7sfZj6rgBd8LikQS*L#8H;ffZ<;YP}K*yMy4JITo0~yQmpvU4cj;!U-dfMJ>nw26OJ`Xlom`By2;_&8Lfno0<GAPSO6GW*eOxhu6^zZuA5+ZNj-Tf9d91UGcEDqY7>^H$FRkDWTFIes(U0J93W|6Yx@<XLy9{a)qA#{|GFz;VZSiSI$t`lMSa>D*&{5iTm3W68rppf@cvMgD!4MAWYP-EjDeEY19^RQA*fPnntkA(QK`@bMInZ$cR!k7i5S-zk)AgJI>xmu@|3OI7MozFz8Tn(4gC+vOs9C=OTTToWaKtb)OlqZXTYv?@gKkpNnd<-s#Tj?2IbQ-3{oHbWpClam)2CqQ^HR%+RFCFEQDJuGjWj%RHFj-(n;ZkQIEA8*J~?w$y5F+ndLj4OGX_li#5aN)ys%N5%6o0O*;&@=|VXO~^zO3<AP7h4qG`x79Kovic=KOBHOIIc=7&=;GCl;A@*m9@Ap)hr#pxfp|c#A;h4VS#?}+a*eitd>)O*2H!f)0h^m!A{Pb`(hag6hMVr_@Uz5JlAs$Q#<5QwAQn3zHIC%#Fbpae783C!u*2G2H9^+AUs5<NCznNEu5Q=cWEVmdR{KC^=JX1#xYe<RJ}?usG(bTNKhde24*Zfa{QCkTB|aPS*5Im+E^<<xHnrUoW%>^QuUKE4cM&oToVCG~w5+az2m3{?5|OyGgvFipUkPOBEOG#cHYw7IB5qs&jg8|p(pRUEJH$@W1k&Tx6{jSSjh@KMY<-{=aB=Wh`gvEE(Jl>x<CsLuk$~xA@lSlmJ_vOgU3aC$1TWX~#$k+#9JwpkWFj5dmRuHNv?(ib_;iQN>BZ;QaYsFrzbe59+6Yko<szZmltUS*MC=ne<dd#Dx)epAl1wqjcIbDk%G+?pbjUfwpMDZKw?{NMwyRLIGwD}wqR7g)4mJFGt~9{mF-a{-R2FC{&2lo3n!Kjr`42gaD=e7$EZHy0!crT}QIrI9K^KP2h2%r&NFQ%jQ@-t$A)2B6H8F&yNSIn{A=QFpz(dgoLt0^0fQ_Q5)3-t;!|8`~JQWL&hk_Q7XuQNV@kCTo&F#Jb9TXp8?|cefW)I)Sj~AX&aHpFiOq{}{&^m;sQ@7TwV_6i6i|90IGWY`_BaSkF3Yjb+gC7f4bpEUL^v$(M!4|pkC0tOF18lA@cE$Uv;P$8`uuG7JH;lGFgek$s;Ba85hsb==bs*LVsjHeham0vL=Dqk@zu?$fwM}l7G`f}hZmiH$4mr#99!r)kKG26q2Jlz!Z8i2m`K%U=Se*tQti2krfJJu!Auar|EFbv?j5+|=U<)kytjsmhYS^-!Ce{}*J4}hO#!VB0@w-lFP~H?-E)REG`&<;!Yz`~ziOyA&6=_Uo%!XM}y!YDwbKqY2W84IDNM<a}MqXWC*3l6x!?FB>mkvOvRMR#crgqCoge7|+-Fq1=p;WD@J|mO6y{oIyV+ARH2&15StiI%|RTGCh1r4*3M3O}nDPZHmKbd%c-BaZaxYU4Px>XLgRMm-mbYJp?vD*}w<X+cYU71)3M`-q#&>nPo?bOi+eK&R1t<FRlT89UQ>o)>ISqz=IWfuVOQ-+%AnG9>}CE*mx;@hBKxz=#Ww2VkIS@qV`5vmA}R)Q*Naekzx$8R7rJGZ~0QSA69ZZBnBhV%6y^CG?#R8j9LB({nkFj|K-9+km|Zj?plzD~HAfNcw@iSCyhY0gGws5WVPIx_a2X2z8+(JW~IvkqXgFTypm6;uP+Gz=2A6NAV&%~LpFD!3tP(q|1UU7UznWaMaUbr@it_VUh6bw6$S&$(~U%WW+;@kPFJpnOa_lP_IR2nPwD`K6_Otm{4O!aKUZK{_aigW?*|i$7BGFKQK|YD+|%``tUCP%!uaMJyew1&rM8(G#wrP)$#T{u$)dAe54@8-B{Q5S8W5;*2=x913%}vOTi+TWUXA;9I?I<ygbyg@_aMlxMux*h|ftNmbH_1HyAIA=l7^4+?--PId~j;Y9&i<gSIhvdaR3p7O>+V;5<FxF;u7Wdo9#MoUZW@;uq0?E(mP4Xxb9dkxS1ngg)5cY11H)H_Vj=q&b8&j;9e<~WthR2>SYG_5^-y;GI&?}csYlK;qDqiYBLsp*n;+zvM3M7<ijI~c}ymHCO*NnawY260`NzIhL(?fkNv3`{=Io4xYWc0#km7^W3}MSO8CEs$v7s=lVUYjmp^eZ;=%qOHY1$vzn=W-oSr7VaX01|8^Zfg6-NKrZsd$gtnBbG&0;WFD(6hko0=)Yl!cGg_URf(otN+|_OgNzpSode8`@1Egqy5^s8(wO(2mQ)Ij4utp!)(^}NhI?@?{?BjVZfBCue$UwO))+^?Q0<o@e%JyX&Un}~r<xt{I@@li#Aj)5bDI_oD5LX0~v+`eG>Df}?_KsIsfpnySGkBHzfQ5Dg0nG=t!nS9xk$C3Err48VT8kCa=T>ROs!%nyunJBd?L7m&z=hFaj1X8i4^iL2WkW~f4f-qNkyVW;w9Z>_*4d1d=u0fRNn8Vu0<7{B0l!%C#6YhghDqYK4J4%2F`sv3s)Q`F$|WSD!o1W^VI-f_>f_ly0m3{z7aVHB3ELDbrp}Tg$6|4=nb>!sA{uH6`5L@isS3=%YP$_U<WQ!?ApsD9jNWAblfw6T2;#--rc>}~OjMWEABV0Yz#lxZvC||lG)J+5Hc?}|ckp6*P<A1x;|lJ6(90R6fv>R-;mbvpXBnK;Ur6a-V9KrqKjlvmxw?RHI9O7nz$Hc|zIv)&JSE3g^0UBQn#gzgrrK?=aQ`rv78T{?eBw%k-HC8T%|fuf`?U&Jfv_NHKl=VHB~$Ypnm2Y+lv-^90z(baW4_2R_8?p51y{Us@dqBdw$T1>ix_LnN31-1&(d4kQk02d;R}x=g0?Bnb{B~Kb|ldBD<)J<Kl3C7^}`1tW=~?2Ewh>0P`M3;YEYC)8jfNUNoHF>Gc{zKLl4lAQjU=fAzuui%B4bJhY??A4K+x?cY!*YDQiH+u+`o|!U>E~te!W7dJ}~TPcN>V_1h*@GC{~IvxcLaxIm+a3|hXXHuU--|E$A^;AnMbZh0a-w^U6-di`Knet41EegWDet65qkeW&KmrfnRwLqxVs-R0V83{k)J^p?PJamTJB0svGP`!cR7?H3eEPYlF_`=#24!yyC$kSw+GeC``iDUdD+FSik{nx-7#us7=9bhu-p{fdZLYuX$2M8s9i&V?7WWowq=ZPJ>%m{%K4hcF37v7B6L4fDDf4)VZ&_AyFrF$!iivxj%1&_G=ir*H~*63#OKFK_x~VeGuZfc7}YFy0Yt(?^X5Ef!;3C&SUq^L6nZa|O<DannyK5)d$%xTcyDbp2RtP_^V)$ErW0jl)11S47c<%q^gmDxDZZhrK2+z#^57fWD@N5C5rT^aD2KOX*U9Ch_r=)&8T@&ZcV5V)V`=(3bxbH2viPL<k(tRcKRD`XW;1;~q5(4IP9?d#7NVjXCa~u~kUbqItXFXdRgwPx4-b=nG=`sARqSIUujZ66O&n{Sb6Rqv&a{E$BpLuS$GWIV!udiwNzMu^sw>t<FRYEM8@$*K*M7T&4dv2;;eM&^>s0Bc5!f8@j4Fo|dh%p<%&auJl$l(A2jmXp*libV4{r?`qO;s{<or=;ye=9B*RUvBBwBihzN$2y$|5{z;vRPqykqkt`l9kHa*fbY&7h=Q{+BqgDYG<SskV=s49xfs<b!>;w*D#M%T7TLoK4;H2P}H3El49yq>76dddm92SvbRDx4vCpfrdzYPoZCmxWj%-SQvAy?PsOx_6_^a`Y9S&4dA4EY0`N_ix3wi2GUv0-C$&6DU!Y?t!5@Cn=$=k`Ue_`T2^e_}92ogRrig8qfQj}&r)!AYTm5~O)4Uf8C?G+K~rMpHf@G|a-Jx;Cv`Lk%Owxh$$yk5wyKMF@a3nKl~nk?u+BA-NaWy)*Z&4#eEUd#sy;ODi<Alwt5jqZN6mp~?_@SPe<L4)NSJ5#W^C-f?VCpL;P+%RQSs*Z6L2W~(K3@e|pkYIhfF4mu0*@j*XI2O7TG8xht-`Brv>5<l?g&CusM*oVrKt<8t)YS%Ce*mtHAJJ{}OEDDH!E4Q}OUW^)uVg$D{Q<hdW#{ExOENbiECyiks#(;CCs$!#%;h*44(e15iwm6iQ_NX<j4Fq1RMK=bZYuyRPA4nVgOfX7QD~|$lc;%&sO5L~f2^$JV<Dal>C}&@>-IFDkI!>}BGqeGY2N3GRAEs4H<Itq2KxCWJ3*)lkylD9jgNsEYRfFj6kGk|h9|8Kr@~@&UdyLUolE^CYDg`rO&taOff*&7-jox*Q!nc@@mUQ%wbPXBlxp?Lm>v($@xYb1!InYuo9cdx|o{yS&ZzN#a@j&oR$^Uwh8i%t2yl(q?7PozcKp!1Q5+ER{*umRTYG_W-78?xe1uH@iSR$gQvO+-}S7C=@^rMDL((X%vC!B6xTUn>$F{r*fpHQySx_JDw#MI<x)6~T&Ua(}c$wKd&!aZ5spgN0c2yywhw5os-pcQlR-2`xZXY%;*L-y)02R=h*LL!=@f_2B1K|B^#9RdW|Wa9DQGLr{Q%orO@I8tD2evn{+a2s}j<(6<*CXvuT@BEU%3R&7^5Pql6m*HBhCPp9VUV`8Lpch;A2)~yau5}sXLc!9`HN92mGKc{8z4SE)r!Nj_zg@NFh;%GT!s!LJ8jJrA6j=usZvwM6IOvV?Ax7yQDuciAhK4l7`G?Bp*f$vk$%h^83h;xUyx`R0F0$}zJbg<TV_!wb;=ozMkX|fQG+qC?)74?CJac;#O$YR}DGH{_V{3i3i@QbgqIHW(=g25zTOQaCA2{iviiNkZa&qj<G0P$@g(hR=ZA4Be0C@&UO~W|=!dPqZ+@Wp+s-UlpgazY4HGUAZv9n2)RJzVhA8wl&2NTP2l4P-FYVVb7`(a?JjRJ@)Q>T1b_sd@xfK0=Sr=j!xLCY;FQlSATyf00NUJQ=sE-!$U`+gAklX7X#V$VpR1~=o4P2DMrdQ$#D6u)=R^Q#wupR{{_crV&aMS;kdBV#Yd2P9D&<xpw1_8_Ml-wY|NUa$8mYw>OEHqmbMPAxb8A*-K%3nS;72;Yv=n-MZUL0oM(=<I3n@-WW*Rv{0azstH79}vfJpT&z2|7nGX-Mx`We+sU!W%2re+8Of6`(WqkC7N)!PNy>L9<+I$%~16z-PNE3xB60F25ja;npICM`=}fl*u;&f&-42cSEFW!*z5lze-7Xy4^&e!0_IIeVXqw_V5gWu5W@vPl<lkiZAl>*)_?^)QSz-|8_vdQ=7pcgnU_GL*&R4sMm(rM-bNeXsI{IkJr{xQg+sam-}DttG67Ejr4lN0_OSP^Y_C+mVXUg|qI-}sKOoA;#ai-^NzPgNUo%2J!P&HjFgG`W>;X-uYf8QVa3=<8TObV!PzgqAr=Xzj8iUv{^0PV^tNEm=B-KMQ&lkwwdVFq&{^M5pT^@t-QVZ=9IVn`sV_(+!*`>ORRoF`_w4hYW*1K(%xm9C-c;+}p&`vbb0Pz4Na>+5=tI!Ay&^`qhbaw+r7=ERi4ajX>A&c!bn|VD>Jhh>#BT45mG?-6nQerT)M+kknC#P`jDvRZYrnoZ<j^^DbVlOflf)U})S6TbP#UhmTtr)G$H591e8&s(?tYoTp9Iv!&N&MZ(kVP>E+N5`+YX?YpGH!eh<J1;^Asnz)q?l6Jf#*%)29nQ|z6NVfSQ|-Kr!)_uGyMSOeJ2DB(n^0`L0HmEuNj>Ty!oy<od_8TD@>qC*S9!|5*|8?+?OlpO)Zg#b$AzbXLy+r8K;!Co3q2X#bE!_bQY0+WSFdTe5<LR2*@<7T=z2iM)cRI|0SV49SsUlX!uGZi84!WNJ|(YOCi+zcR+;jQ3R0s@IkW#>$iD4OvuuYfvOKP5y`Q3JihVjx1AWG%FVxx$bqWlR*?2c^eQTrNaT_+)Ly(C-(ys+t{YZBs`I|?krKnOuUl-S7Roe$B1MF77#Ro}%*b;x>hg(r*Dxy-Bq=!tm3#XIOc}L=afEqdO%;w>z@I^-Fy5E6Dcd{-Wi)v^Se;jvqOH%P=dVOXv^rOQR-o;h51z+T)>~W%#0`q`rx>zVWaClG2ru@@diJ;u;x8j~kN|>vRNz&fOW<2`KS?@O$ds=vn-+_CIT_L$(b8T^ur@-l6K^E7feEdQ;oDN$xSIPzb{ZHqz%C%Mo9bc}Rcy(twkBnp^|Ah3sHygW*LsntEs<Q=7h@a6C4R|&*%pH$iGL{fb@VYvKNnjlQZZsSwVKpu=5;$R6y6`C<DaXzqYWD1Qn)5YWf({5a0<~2OoEthb)f*IEA$+c=(?p$Xh~=MDPFQ=P2kQlW9>(4ByavZ(!_Q&415d}AL2I}p3|?&rNLQr&HQ#ozR;&{RdpzrO5ku-X&@2hh}UQ&jZ9OkOmyqgea?xma5N*lB!Vj)A0bG4V;+T7VA-yO2pF1=hmGR&;Cp<VcOB6?Ac02}h9}6bEFV&I{qu%?8~*Q2dke@>$RDlnP$?LX`euAT^i=4-!{nf}MQdXf8z863bO(^}7D=SsmG#R|EScUA$P;DEyuWhlU|{!|F9CTB&8H@QYgG36KJ;p9B<cu(xb-zQQ_qdHjF?0y3-ahw5X5p6q%3h|y6(U!3BSq(EDdEn=}=__`6b}jl}Hvi6*)7hKCqg0w8HiWe}BcWT#$uMl8a__S!5=8z=BJ)my8r35X4qZ5y8)l41r2{?*e2l+3czV-0)%yVg{4TU|`%07-l$l-CKSZI&jJZ##&YftswgdaK>8IoW6p=d3;UeUAr==Y?-}l1fiYS3v_KHkJMXt%4$VN)$np|7pO)<OvTaKy|5MiuBX)R%we<LTfYj8Msk&Cp<_xOB33k-AXJnY!ph2qaU%>}9tV>DZe)t^ApuM60lipX)1Jivr1e$C4laWIk3S~mI+$vJ6b2^TdJ*fv{EPIG#Uot3rGF>XP~D#p(-VVl_#X))%;&-0P)Lne7kXz&n<}HGRWAzNpGUlqIXNQhe^Ip5qI0eRJK0HNkJ=EzKt41lECx7#;2NZ?sKhEh95T?kV+~puJ|Nvo`K?GA7ZOl$;Eixr7huQS$-1B?M;>|w6fmjy2JEyy1OG}_es6!l#Bj6pbrGP#Q#ITUI{YEDv3m18ic=ueiEma5&Cmk{%n&7hyjwk%){P9SzQNzPTE{f)<^^cxo!f<n&_uhu-afX#8!NKd#+dJUES0_M*Ym~x-*qxWCr(udJLNK6xpy6J8HK8sZ+!PWZ(yjQg=@+k`@iN4EtpLYj*L=1n32usZJu{B6I2vxjm@CXG)m;bYp^R4=;6x<tKnHI(jPZ;NyDtGi!kB2A+CcM{1+G-q4oq2IBEw4wg$t!_9@smMPZ7+nNv&O!Q*X~ymJMh#%?FH@KfpzYjA;Ppcs+K8S;2DS-HH5HGbhWE)P&c-iIGdva&-o(GHcOM3ACK`~DQ4;kC4zNFSGLknKKZ&F(YnN1Nb`NM|&w1S;6C6qMXqkDW&j%r`4B<`!fUM<Z}h?g(S*R@o2gVjG<mAZAue3UU?8x<R86++SGXZ)0bET<l;0F+0)uDK|>M2W!&#FuHmskNVm)ItByLX;`lDF_jYdglNOupAZ>JG%BVGyUoVFW~wJ6=?cGMZ^9aM5DS{tCQ~*v8}|lKgEA}2aChC#b_y+ib?EHtSEOy35`sXw6kqAWfUr;WNyHXY{AmQiW+bc<RWpoN?mlhWFw4F9r{7*k-~zz}bH?f;1#nB-vuw|YpAd9`xsike%lnITdhq%mX3#id)7J^*6^I9~kr-_=Rx&_OXfZpe7*_`#7VC9hOn}j>q9xEQjv4hU%=Jcuz5=uy6>qV=;zI*2`%WquXE<$X@LekTy~dhTK&d#CS^kpnRkHvb$QW2%XhXOBOUCLrW9Tz_wEmIrsNRY@)-iFVW(4O~w==EpQY~cs>MpA3A`MRaN}2abiWqCGU(PtVG{=WYLpo|rRikGmxfdD!U1fz);wkP~JCu8_^Uu7j2O#HzGr(`!s=oQ0aSttQX~0Jrk$D7-_8CG{Xd~;Hf_@BFhm~lFXmr$Py~&1^3D#aiQ$bda(P<c1R;h$hR;Z@7$A$m9%M^%s-4dzV!w{Pvu1M{=;kbc{dUN1G3Im%f7+o1CZczGwjX;`{Qo2ocwZ&mDjMq^=iOdgzvchghUOoBF4ugCj><OOVI=QztT6sJDEhL;AKn+MfSqEvf*{?%O#j$?cnBI3!TY8_3Xc75J2G5CD>H<sMUNx>IKQc-{@H6be#C=u<qMDM<Hlu#f4&EOUsaU4VEu*1cRfYuQYT+uREwMv4VDV;SQ^0I|F;(Z1LE!Y4zNt}!?8#HhF0xy8R?xqi0FO44`ndu2Z0nQl4o(0BV>~DWqfl9m382!hv4vP=mD#U$rGMD_y`ZselSAuxXhEd@&8ajIGd=VLA)O3n%gZ|sumI0{_}`&zk2kg}Q<plq>!^nSHdK{1<QxC`EI;qEk3c?2fN*h2lP@|b^Pg4MWPxbc3|&@y1_Q({H;*o66V^7hyDX<baAHpPOO^UjhMfIP!3GZ^8ua?MOG@~hbf+PF5gVNJ0AnC|H9`xZ+C~u09Zq;v#|S!M$2N_J_vv={lA3x~G~IVq8eYEO9=l=Q?^S$fq|k?n|D_#X)n?&U716gID|SyjRG&K#r~QDC(puNQ<C~6%eP<X5U~}ep+r^ySnDnsL@~NL#i7x7Teq`!(Z!3>Jx9ob1kDL6LSOfc|4U#EZS5v8=Q3W6LkW0w~Mj8=a8c$sk&E4Id%4*m3+9*zylwuK^61w7CL;Ft|Y(qJ?)G#s#w_umWvHyw#fe((9&5qC}CM*UW@hb*VV(In+5MGt5GZehL>UJ#Y$7<FT7c!1bCgL}bhAErNRu@Y7b9#Fl<0x$(89qKbyoU-tAnNQc&FuVj1&yt?z`9(XGV5)G5fF*#)bTuFy~=Ov&!L>R8>PYfzA-e`+wXxvdd%QFuE+?>I%zjOkB_R-XB-#TO@ITMdA;1$rp==N#L^b3p2z4HVOp$u$z_pYCe&~c*wv$c5XZz}M6WzvzSXhb<v3V9R}e6UC)vllgpe-jU6l@yI|U^O>MTv0C(elafmXZz|DP(CBQ{fxKDAL(3x36^^4=L-)lTxUh%9hcd>k%^dxfL$GRfWLbYnhtfc(W_9`<{jp8S0_eS&M{+!k^b7HT_RIAWea=xiR&H<zt9R9%2)^IiLE**-H%#REPHljH|7RQ8IKIoxyX4OU!J9}}g3Y(^156}+@%Ap}ppZ$HZEKdee>&$rli(>N>YY<5y))>v@Au-}qAIXWhQOk;TFSx~B#arayJ4cb=8ia~^391eP7f!rO_2WE@(o7)JneL_=6HigZr+T8UK7}<1Y@T#Ivm27su#E2sMGs<X%&&qm5eNLH`r$QnD%EUNN5Bv|a_)UvS3xeZP^_%Vy2jRku4kw3=$wXeocn6>4FnO|Rs7I9QAo7In@vjr<*vkFM3?@=%??PbKnLw|N+M$O<=qk&p=U&UUau6L<wmHy-aa?e5pBb4Pf+b?{1_`v`nCbc;1}2<~$$|##2Yk)I)s$<!YUO_H$?v(<3hko+A}y*J)(Tz81bDQR16`idh}ct1Wd~|_3JJJ0l5ZqH6pcmI>^_p3WTSqzS<`jHdB1n~Gh6jF$j#X7LN?A8)JKk7Grbef3%kMS-V8Vry{GuIUQwaNS5tgL_@@yYk8CMgW0-nD7)3GaX+C4hn6v<TbrD^TtB|f@#6~Vzx?vGtf6Ip=mz64F_Ljad<TyjsrhG+(;ItLSEozuusi{skEn_HDBnRwa9z=FCvo<P90sdDi$=jS3K9WaaLHOV1MnGMH<!1seh(DDRovyNsMw*ebcKK>BC1eN^C1WA_1T>u5A8;1mu2e6a@9?L7Tt|&KysXDve2nJFnUF<F^Tk<P64*hxHO46=4d4|6E|OB-jHDH^?i>3cU=xs0<f02T%I2Q(q3-0G26-(vKOWpR8FC;P>V?Az7{cQv^Ed|zS9ie1$MI*jI3Z^W3<gmc8qGo7nsxuY_K@hfee0nO84<pO6<O@(-rr3s%i&l-b0=rXHw?YIy%Y9<oJ&lI*+78<OIuk|+CtWMBAs&oMgimd?kAdm#w=ZXChX~o>u+b%=-<eJPKISAa7iM;WF3U~)yEcmJi_^8?1gS2?N#Xw^|QO@eZ&fEZj}<`F0{>el8J3$0)x}?`c>61-_CQor|l3w9>NW38-z!tUJ({Uaem)TWYdPzs+bqMuMgxcI*tmlVFs(2t#GQLnI$(>6nCrX@P$mYJxRu#>*J&y(TDK9zTPo;K#R?&9Mn}6A-qmSf}^YxT$^K~3~5VmMD_9b#wE1wIYFX0oP|#pP(jM>D}5+A;YvjI7}Y2E4W{rZ2h?DO2l9892$C1(U*)V#cltJX6EI1UQB9yZaqkvsHzT`0vQfh>O#Se1Om{E`6;mvBRpOf&ZpQI^C6d$zLl{7byp{_4R;T<4G*mrb49xW(WQJI(EX`>k9TY7Z-+(Gy%MEi<lO0*cPo;Gbr<u+6d$CT6@4~MJIA+!kw9_gqw}rCfpDh2w8Q;KX9BZyQU29Lob;x;46S8wE^OhUQl3lo`C-q`7B*?ST>(zt9tpxu3^tD?v<n)(aXyt}i2p4%DGEBT0KMWJSv=OnN7IH72d(zq_2KV~@JVACWg1x3qIaKE8;sxbdD)zTCsovb67D|Ci&CpK*KSy?()fSA5oCyUTvYGTEZmaosP^b@sLgz7HlU_lb))q()*ocpvi?FoffTO*R&=N`RAfvYO#GgiY^(h{81t^m7N)w{z-A-i4#&#kh1{GG8q37~f`(?<ja<#&b)QRS}VgySPSXkkJU)e;o_gF$%51x8<*?C38W2e|@DRI}I6d8Xm?KdN9<Dx(2m7$o#kz>k;SCu<mm%vAv``7>tpzooz7~fXwB!p#14czkdiMPf1$Eg){b=0S4fuD3!lo-i~E{%uVE?J8P;=+X{*rxYD%m}h7O3w$1SC|1>va-mfCRA`-fhXrH%vlEP6SI41?>+XKbrcCL4MZzrD}vvZ0*fUeIV?8uV`o82TZ}trZ>$GagCw-e`AA7BRzr-Lc_djGHpJTNZkp@MR2Q4*XQ`x)3~<enuQW4{2-9^$EFkJ{e81rm>k6D18<kER7utT2XH$b+FaLWNoLi|QRB#J+rxU7araE*AR~N6jzwdAJf%xNK%tDs=Ncfcta@BUqKUX0{)kTMEdSqYBLCndWRNhBsDjszH4Wv3nqXGb+CDcyp$Uf`{I~LjJu9%#%liL#u!G8>y)Cwk}ep<JCnurQRvC{RRTe*{*TT8Oj<iq$k?}@g1NLHY&y^p2nBEXAUr&lN5(Og&8C5Fmwgh9mc%?4<OOP`=lb*{2moAtM+kDTHMFjcCeA%IuT>k8tx1c`}7odAH#h&K*fdaXjx!SIF(4E57h3OpowYO1K^g;IFTyW#=z8(P?&g>jyiP2VJb`KgDUZ5rS72p<+Do%8S!b0NJ(<54@GffR{AixOMelNVhYXP2;W$8+?bk@a9NTPbGVl;I9E;%v4oK@<q<Meu$&nBd}5SV0@(=D%`AzWCiM?FPgnU(u5{emOUgm~wY8v~W){OWw*{3m9C$qR-i@b7PPHqh7uaOP&|AZA_>_Cb{OEK5UliA{2tQu;X4Iu^6qzdY)_OP?WF@YVPHx52AE9kjqtxHT9oW|2Xc2Cy{Le>&oT!Ru5Qrp8%c;0si#hLkTU_bWX|269K0Yx0hc7-f)7noRMH16u%<SBe4h_t0e5B5L?=92IRpA2`w{g^Yu!hUU+;Q36>WeN|(;|-QWHPui2$UTxxx|nhdIygoxp^+1kn)OnWp5ey-E_`0HwscetR%2At0YIgoJ2Z%OoZ-0MV_;47r-=%F!aUyIFU2*2)kW*edG!>wck-5Zcl=|b9R#sA>?#wongpB$OaAa&5RcO2OY!*spx{=)>>A9k#<bptDuoS>pdyCr$pcZwEy-NOH}cy%7i?FWnc-78;6pDK1qub30zxHSN5Wx#}Bt7z??J3d5+6k=DIN3n%V(XrV_^?fAT787<V5@d>_l2P<4^Koqrn7Lqwd1q;|y{?5`X2lsH1YA@vg#u4jKPr>_AI-xJ`$~ZF>e}k_ew^~%k3Gj^El9WN1Un~ehgJ4`?|{p<BG&4GF&=gU_Z?0Zlg1&(<%USkwtznSRAn3>a!H~+2-!ZY{w4QSW?j3u>YO(3@n#4++|cIGA=;apXIik3l~Xh>k-QgzVfM9vNq0Gs%w1?Mw)lr4UHZ$GIk_z;-WLUiHTO06dzR6!yvBQ!^r07}-&;;<8(1Q5ZGQw>8q}#cDbgxgeswa@(HVd<&^?GrMJ4AvBy_R^w7OW~LPk?_eO9W+^FvfLT!oYJS`a3nY~&;oKsD!~XsS;l8eKiw2mFU{X!`@Xzx-IlU3ofI(~+nXMH9Bb8f^>pgg6Q15*84G#$4f;t=6lSK+t^)y(O-i3%<U1lCp}646<@~__O&Bli7)#<$+x+XH^Kfx>1Tr(eEpjCFsd=OuT0ceoGCfe6|K)@fvPLh$yp4EDQa`ne-EyE*1==e&Z?c-g!)-xMfVZ<s$xsCpp5_ifqqhw60B#32Igq&n&*p=K5g(=+=_RlzQxJvg&bH@M!Z1or(fFhP82p_2U`rA$S`?F*hvLu1n^-7)w4YK~qcsRS=<C000k-CxCgf4Io`W7XyfL0Li=;seu2_qy7fw?0KJ_Adcw?@-LAf_{Y+cr#-73X*Y7X9bMcGP}WVI1_bZ>eW2*S=G~Ld)JLp2e?k>mX4IJQ&cko$vK41iha~yYjOuV25L|TUhz5UfD1ccBBQsP5)F^^d<nT|WBb8S3K9%JOj9CtzZ*+M>lm>YfYW0MEL7ZEdg<aImEPSq8B-<58GmbA0h($x32Lh)7!H_)5W-+{s{^BBj%geIjvWntB*}*a>6J>|Skzm`f>Gt?&s@^8OYxM7c7Sde%a(m`XomcuCZ<yw5@$>_)eZ((OFNz(92m&eu`}LTMgeALn%qzvk0?Z+7oI3!qbodW#xv!UK{pqU%wkIfuR84jOw4R#2xboK(5VniyAPNWz>G{OfM`XwXvw{3|r+%5<l*Mw8eRZNqEP6aWXNndIS7@JZW+S74Z;5GbxVfTjz#lkPx&_O?B%{uSBv7rYr`C@GdclG1WQe#QU<WLi)hF?4s^<?700;oRVo(aVvg;+4SvlIxuXg)f2>V=+tWwegApzX5WtE>nb3(3sVp0hO>wsWe*|i_TXBE1#%L?uh{Jn%w^wf={E_y(yv4L~-IWj{n*?_)EH8^^m>f)5E{mYI?o~?risg%|W|ECVHhTgs;$R{?K@B>%p)RxOKJ5DE1VFSYy8=GN^%KlNIcWE<z^?}+c$}cz@H9_!H3)8|(vd|3F$>iw0PHZ2KW$;H64@4GIq$gNjT;9Nx@82->kcIXjCFg<|=+3sBX6)uLclLxQh}^zDtk&JQHr~22H$?{zbxVZ5vF7s4Sft=9$S!KG6IXnqe)d+7_GZ_Mc4ss&ZZ5SAGr<_tP1(4zQ+5t>K~cSGj|~*f9t%2mJ%R<MyfsOX_}*1HRR5oG=aaC`LED*m^GJ&4W52OZ{volL`Hgq(_TFPo@Hh?u=>R-D4uAT5440+<V30bf?^0+8Wyuj<YHDhG4vM{%6ov#WGtLGkIred;&X7W>B^g&*YXjWmcNiG!3kZ0q)l8O;1%$KIe6o+R6SgJ-wLpG)GrP8<jKMwc&f(|E&5{M&;s6?g#1}pwX^J`kW*}f(VB~OUBs2sSa^FtG(*Nh1zW0`LQPa`BB$hPN<qd6{J3Y_qWs)hSlu~Y2jKpQr6#&y>6HftU0a^h*Z7eI*a@p+boA1t@+|T|UA&%N9LWmDn#_{M{m<zlle6C%ev-)R#Mng2X*tz;cm<&gLox1O~=6*0V(c#}mh+)d&{M0%2=UnS3HsDiseOwH@nzB5G{QTIpI)3}ub^jCjXiQkcgu&ti2=M`0SQVzHb9Z*99WEEpWYM}fu_Mf+s;}y9d&di3^ZmjN(Z$Dd2u&tt*FRtXeRY2C384?@9f+&py5uGIlDe#(znZSxFJhd>f6DOnHfD$Z{$Ogv6yeD>4-sp>oX|0B&2{j3uD(kU3ZF?S2PUAL!s$EMC6QgR{UIw{cW2jKR_6f8>_kXh4cVpx5hWgT`3$?Z>*wCC^|`0q`+j{^K!OP(W||mP_b<;ae7^d;!BypTnC>QsFiP(!1PvMo0+KPAf0?e$&$+MdJ9qzbK7=CNZ+h5tB0LZvq7|wlOWpS69gCV)nC-qZok{M;{+>b+jE+?}IdC%1gRWD!JrZ$<KEBH*FwF+jymqfYZy(W#=s4fhXO54uI{i0co7m7j2mQ4NUwGnpI1-Nohz)!P)_blg^!^HK-D>~D6AS^fxpew35V}tGw;ZJ%)&rXPCx}f$eDJ`ZUAhOMAZe;GuXaDh%OTUmOb265_c)i8T^$Gww#hn?^9!F--$OVg9glTQT$+d2uxZa3E)02u@4}Q$5HKAKwsDx)T$Eo^-O@WHO*KgTZ@#a8E|RBmg18<$m;|#8zI2|fOSCkok$cvvIfhv^2Q{m#G9*=-R9kU;ELT~HP!A(pwXH^0e2cXcF1zdrj6=F+{xj_Tk59LT6ER`eMV-aDOXsQ&VRtWduSY5{I6@#GBMKpH<f6fQiOl`y=^G&A7QQY)n?ykhVvvM%SmxqD!fAdC;kN#}ZcS8W5NIS}-DPJ=C4?`(N1VGNumB<DR`qFCe7>e{TR-ud4-l;|mxbq__Mm|5@w_kf{pac+^K;sh#O0QwLWnQ!obcJ-yHo8wHMlZD&;R;derGCKlX)``p3L_@|FS-B+<f(&r%dK*YPt0;c5~gv&dq(D?u1!9U!di<{r|a}D*L+C>ER)2#BOTD^<gJ3r5q94W?cCRd7Bz}4>J-@18kEW6Aup!4-d+N^7z%hFoaPie*$msx5MVW?bP45tsufIE=ZjSY$9}ZI+O&~09D9jP(dmw9)(kUI|>J)V3*9jZrArW7jlBx+;djV`OB&`*Pm5Zt!fA`P%H>^LFwRkHvj}`==u7f2HS98=K}$~)xer2Y*pP_`Z2q({|A+lPzb5ea1NN~@}Rk%8P%r<m0desH9FpOJ#eA}Z+q{djo4RWnIvjDn}!RbU0?Guh{%GME3UIhyn_%@0lk~6`u^cA_<Jt9Q&l~^n?;;sXsJf3Hff|vsYGd%l7)p*DU~WFAPXjzs$wvrL>Ltj1_O*%Riielh&m>gOp7l=Rh1g)g2B?N5hYTpDiS4t6Df(R6=@SKF<exniG_i(78Itmg`yt|h=Bq^X{xfo0H<0p5UEyJD$Popq@}WGpf-)HhE%X9CBy=NXsaq?WHD*YLZie%DRERt928Q824V@Bgep)WN=S(cSxBMIP?k0tX`>lXs*pZyLShI35P`}vsskn>A{K1{sUlf~D5VOCLMoN0iqV8p#W~LfBug7r#Ofm}9!dov7*2pJWB7C^d^Qqj3>}_qG|Ghe$rwGrfCCX&KoF?1NhJW5W!RKuC?AnNHmZ(}*in5JI2?)$i?9iC@WD~BP!OUZB7%ev1rrJ^i$IZOA}~BCpaMxWSydJ;S_aTGC?ZTWMhhbv*~dnkfJ7f2DgwkH`WQ_<9iK@~6p<-q2p_Zm^HleTF^jP2y0YWtIJx{blB>>fbIHoTPk9xx=Y#je>oS>mSRVDx4pJV8t*B%YE_bOr2mk_uf&eHOj7NhKiCk5aSla_+gp1M05M}kqAjUEzhZtgn7z73g0A>&X00df%3{7<b=j{`yx}U#re9xaZAB4J9CCwXGEwu2f<{0FF5y#szG{4D@Z1Zs#?!iX`JVj?asbxQv{HcQ-4JwkoS>+5>k%Eeg+l)Ph2X?u52zE}gcygg?F!U}po53LcS&)V<gbxR=TpfwliY|)MrI#bH{n$E^g*f59@9ZW<JKwAuEg%>aY0?=i*#nF@kTvp{D<|vkO29&5a3Bf~$b{El<Exg8H$1=tV@tpyr_QMp#_+zJ$%OZ*l{B^dfyXdR)Icr5+Vpc#`C{t)bbDbnC~qx;UYXyYwbTLF|6B@sQFxyfO$0xVWQD|<RjyU~ZXoy#F_oL%|Mm8!%QDZP`6LSM;6n<6SN{Wk)RZ8rSlLW&f!Yq@pup*Mul6vrj;6~pJxDY};+wOR@fuBfPr8ET*7C~K?KP)2md;W_evyo608*~rEVHf&xvM*nGR^i~MVLU@1-9X=eo{Q@thtH=b?`9DeQ+gE%X+F&&(*$hT^{}Mi^$ILOmst5i3sL)ALhfh%+y&sPH{L9VS;kHc5-kd(%e?=qCwd3V%)GQ@|RUAFT7oaDb)4p6O7_B>)`D}om50{pk%JV4J*12B%#DHC}$AP#!{$Ki%z10sQ~Fr9Jd7wc8XeT$$$l4u1^ySd`D6THl>?1k%ofZEtqXRy0cnt^`Ah-6euLoC_0)Ssy`~V%<<E5I@|USwSMMQda%`sHZ7v3t`*eEUGC~hOu6VKf5gB;3G;GiAQq1g(CVL}P-Qur4IB-3LDU&A^V|m+$kk_AM3F6k(P5N<n16I>xdw<BdxvS^VHzA4<N&8PF;fkD`Z(lZVua7%0KM~~@-fHq9V=cA;)gIp3s{3Nfn><;4{S_?p90iUntKi|5s84o!-0-U<E-E20M1NJaCB$W&kA582M7z1_aO{IKdUqmwbx(YgvosfM-H?QUM@j{&{;r7!gK%L7~yVKXa**rfO_&_L~P5sXiqZ25Lfxng~c7&$WH4PTDIt}58(|t*UDjLbv8_#aN(@Cm-@1b3jj$W<W&GZ&s<8>rRx-mucYpo7A_NNg`~>`@u{Yndof#VzM$FR1r&0H0fpTI&iX)=Frk^Y%N4rIf^D=}>@YD~xPra*Y@v@s??D9Uiw*q~kfSnkwRJNuQpK5`^CkOh+Jy-o%hO@Rts1FBW7Lpc7?GkCo?Gf-Ot@)YvIHvYa5yVX^+fIC79ag891xN2*vn3Bc$v*00HsvH0lf{T-I3B$m=sz`IeiER5vQKgR4GX!kOWfL@OY<n!df@ap@7%W`0>yUpXXeUON%8&2E}jK4S*xO(~vbUnBff43R;{2mMXB4noG?dT6M$D5~>9<1mUJOb*s=(T`$xTGScRfh8_l086tJ#Zi39vS|E8LSnYO0+jLW2#691R30OUHlrUgIEUmEsGAEvsUty6OUL$0^%2A?CPZR0?$5&3~Q{!rOL4U7Ha$?s55HKr;KWzFCa-d+kg$1CR&h(-NWNo~JUbg0cKv8?FQZ{CTMYI4V)xWlo3F|&y4JILLQ_CYPgM~3E3jy2#jmJ@1=ZSC`qF*3Vu@0Qa{9qw%WnX<>MHyWkhzZj|A;RtWzb~x1<E1(Il!am(sckmDYs)VV%>3xf@}Ui!c&htlP^ca#6S<Q9fm|k!%khXo6)rAQm8HAgzg{t^K)ZrXhNjQak!f_Q`cEe<aSZ?B#%7^%iOKI^ChS7;T5K*q7B4)q@skGKsyZOscM`D?g0_42t2tK|a^g-b2gGerh-yeM>{>+GpLv@{!-IU&kQX{1s@Xj<X8m|w0M~#KncWO?>QqklJOUxr5D_7@zzNLp7UO@Lj^s>OuzPjy=hc6S*8W!r)}a_c=A36fWC;RAKO5nL$QT}tfV0w(U?*AMEqRR!AVW$+5TadO^KQ7=>5kx?ur#CsFEkE-K5FgcEAYDvH!R-<xxa9l>!{K5CAnJe;JM(3^aLJv<UD*GcgEskSn^<zm!$_{c?0NA<Hz1^&a5j`QiOIJBgg9;S8e}7veCVnY*bQJr3rlQqqp5)Ee+BsKF^Y5rmUB|=X-{h+&SkLG?K>YNQ=At(g_L_X99e9rcT|l+czZOLkCC_8O#|gGAS`{Zc*3T7QWRWILCm3nj`EpSav7n<8w`n9g>@blqN252aPM`OLbLma7hn7I2<QZI4)}DxlVM*5spnRd%c6=x5d$Kz=$aUaZJ~!#0S!-XP*;@bG$8XJw2FPSRbH{=V3!Ba_G-vqa8(T=E38nQgX_U_X6+(3OrVt%rAaHg6dBmp&Aj$#C-jJ#LdBWo-H3(Un_mtJv>)VM0nSyp4*3ZpLw&i!c{o}=s|aRv$CY}R~5`#_p8l;+R2R-6qqMr5cmybS*Q0cA0eF}E}(&CSd~_ew;t;BP)rSc#{Ia{-Dj~vJVpPCq;Apwiy1OLPgF!-3b_W00}RC5^fZ!PYWmM!<`g(K5&D%S^{Jycxkr_HG%6b+3wj`^Gt?gj%)Ud0xyfgHp-nx1n9F<H#HV!-<mf&-=XJL8_b0QJCd}1~xZ7wm_oF-OJr3CgQ&iPgn(33e3qVxTai4}za-A4P&mZ0fh_u!&)0iM_w8J<!)vjP3Ap4zvAv16(f@H^&?ldoob*e?Nqhwr|1Uvx!TNd?kQ(VGvXS6BcOLfJ#G1Ru&PKN|bpqla7pK6v<bRYpT(G?BeIsX=DGkv~V1E!6uzGza2786S<CuP(N1BEvt%cptR(nJ#=pH4y+x8+-5?46l<6Q-2#U-5_y<wM)a@%mOm!2`<KmrI>@fiX4bp<^4ZamvMyhV7^PuJycUN(bQZQF@a<aFc>JgpBfb`^f-hFQsgbWXLLqVK}aQjr{M*5HwG;6dC>rl9N$#ZQ~P{Nn^^_JG)@Jk!UNrE71@fl^8N&KxB?^%B$dJrv98xkUWqrB<@lIZ;X(^xE8!wst&Q2azIuyZwrXhrTDFYluPjoEZ|*<xGAIUm~?|0Twe2Yd0E3V_rp~hHDOr@jX)eHKzs&;&Z~+Z?OPT{{oftE$?8BitHG1~3%wCo@#?u7X%~0pabt7zMy-vifZI~58Mrl=RjC@otdrMAdo4$DYRVuJvs+HtJZ$=KZmQtYeg2wrY`@--+T1F>2_mKgPH3J1iSWh5X8yoqMbZH1o{<BDP*3aE+Z_74ma9UuAqJJ<le1Xj7YwQ%@3n8<K=6=6bApH9?z?~m_%7Wr;z`IyKR{60lpOWLRVe=*f-)unh^&is{tR)lYYVt?#xatD5<o&pJa~lrQ~(|)8B31~qm4qRU&r#OPA_RTO5IO&S9u(ny5S?am--K3+78r0I<e&ma7Yh=;Ekiy$l<i~+4G3y@Y~A*>+|AF0WSCMis7*10a$O=tiRBI`fLJ9sB+`8Ho@Hn{m>!950?iy{2^L2pg8sHXLbx6tIwR&atJeBL3_wMu_}6If}e3gk)}Pev??J}PC-RY$JegD_)r`X)#J#q`y(XdH{g21E|(fe5z#aJLQNZq{e>XcSw?9NRZ2{~n6@c0@jP=F2?OcgK>vIEAksb%z~XScN65PjTr+I#j>pvs{bt8rWcXWor5YrHr7z9wZ>`ReJZawAmL~;EZI?$u#svpac&&6*5$n8!n;YSwz60S+BZ-}KloJz<*BW7py$@-&3)#aSipEudi%juEE`7Yd4bp?xg8pS(rMG0@SL_xR_KTd)L_l>P&!l-c_G!=yVv*W%C621K_KXNE8?;#haiBoCWsa~9hT1cQ65+scB^lCOq2|4*6fc<fjprJH<Z)a{42~s8IJ$SwYU2{~LB?WOW5}>wGP6^(+2X%M@<1dVO2eG00|G4aCujR0v$E{NZs9tZ2R6OMH!|&B#ExyHKbk@@^-2!haebUM?$_vG*;O0mP?%}eHc2!Xi(I_V2eOFL{%aZwKNO1$eh!P9#Eu_WWO8K0^23EG0StUQtNBHo{Ec|B&|H~@j>+8d@d3h!9tJ1<k3q0sXIl#gp>`&4NDNBL5veztv_-Mtmvs$lDdo1lrFNBVz>nl#oWF2?&!h?Ue4^nEcfs^w7bZ2)#Xw)VqZP92q<<BMrlb9{?+thDB>|a>$|#_LU+4-<=HYGP^1DQ3tx_bb^~k+!alrK)H%)Q)EBqEELyh%t>8X;nAAi_fth}+pDa|RxGSCSwGqH5@!Z>lH>>ajhp)WKl9!g)9X7q$37TeC3%D_r7HNcZJ)hPypdo>wg-(-WV^nd2{c*E_cm1!6o(q*B8QbxiU&*UN3J&MwF0H*qvzreupjW|s=kc;9QMln1!;<w_9fPt^H37MgZ69@Cto*5Ngo>P@^Q`)>DqF%S!p}9amj!3=|(RcnF&;v!K;3}DSOmN*TMuJ;(7$AODhjj+A3xl9LjHSqY!HS4$^OOOz{*iUu16=1Ko)wFD5JH`Fy%j;5=C$8n3jc%Y62A!%%HRTJ2@f+h?DAx1k+)jYkI|($9CgBj`G{Tya*CJ<%sIZmBzH<c1Tu=oN8Ekj>pyL|sE@&*WKX(;iqyQjy*`IY&sNv8SI2%$`LprP{o4Q4Xl+CF%kqmV$F|%`%-E&4_!FZUNGoQv+4jLh0c%<Uk?KtAt_ni?sM0_d4i=1of60e(P?~B_ahC}tPFL-YpX<=+TS$6R2{<$gWU!l&aQZ=~_s4tp_54c#DwBP=qUq>pMdFr6*gy%EXyCBhHOy<70%D6~17lR0aar*?Pe))SSx@Z+7MP4ZDgg(&Q6xIUNuc*-OGL43@>KhHYf{i7`kT~_e+SGObQDLoP>wBEo$fN}t&?4zUmGO={(T;n#=|wxlaS@;&fi9L4X$tlc`*)`3+JisuOFeTCF*(T#3`jf>C(qHsD=$fjDJHtK~i5f8v)%7{zYW{_GxArO7{v-LIJhB_L|z3j=4$^@q6ZYwA^51sOh3v0Mc&Y6cUb}!#e+}MLpC=5gpoAhCy?j5<E;HVU<}ANw%VX(@dF_eGTosSk2%-%M?RJT^ZY%iWSeZc_fn|AnC&EXa-sCl=kr>DT*F*<G8>wqlKD%EvFrIDp8GH?w^+af$xV&gVs+@x|37M>(|91HpK(Tt)1q2_nj__CGfIr2hfpw_Z$&!5OhMir3k0!6$1lyJCePrva~|W{|5IaI2LRvUIiO=>1+1-JBt3J!LWxZW|fJO6v@x7=QEdyfp)|9dO@n$|G@LZQwsm6@L#t<TM6qUaXbrO>dSbKH_K#Sfe0h|WVXt-3ub&0`qOCOWlPK9UobZ5E2b<m9VcMdi^()OX92UUEdJZ{Q$E{bXXh-)kk!@j{=}ui-05hFilSGkiSw_NXT|0Nq9aTzFlnkkmO2@q!zvdU`S_dZNv{==K%BZmpNRO5SXEBUxsu?ECaewLH1h64hEZek1Xg5v$+$;TXy57dkLyasW%7QkK|^ZKIDf@$dkr_UAYpQhaq-C(LAOsCGKsv@x1LuerUmJ9O>!2m@?*Fw_8Qa32*7{~sF<yajN|$MG|;O_)J+6bhB-dq`AS}A5(CW6*nwk?DJu(~e{Uj$m-o}yl`eJ6Bm$8@-@i;GNxJPGQ$6OLSiPX9&o0A?NDc?<1x3DvqtOr?#3pr^UqrkRpIMSEKjd_0C4<~(8^=d*_2tDXE=j_JaHZDd>6U{SN0wVMQU!7(5UJMexwhwDIYE8IN;(U#56Ra46EEOv93ny?7u&l!U+i*&*LXCTUDBqw!R5SRZG_91;QN;N2uC<W>bVWXyvli|^hq%1LCQZerC!l7`w|L=khm{2C~}eY!mUFK;XWa}iu8Hsem+n4ni`U4jKRd@_u7iG7@{ce_xfCx-b|4yqTU8jTjd^rQ#RvhN?g8^8N!A9>Dxk@{Vl5|Sl9+z$}l}b%aTiSL)T$cK+fhubk=<CGl~QonLk5xTj`}?ANtS+dVv+T4^k8SgQH4)(+8$7vE~V-CCGDYcy8}s?g8+9o>CrT%#q;pJVlc9xK5+BH%6^36lqC5po1+RXP?OsbV$||BziW}v`kgXkeig**{vq-|K;H7cY?n%2RW;JST#N3wL>85a?3yt;O_Fr0`?N-Yl;lyn;ZK?4`P-?1&yXY7rT#VjklIZd+YX5aI02vz)$$OnL@|($rUDiFhO>2E}NwDW;2R}et-JO=|2qve@?zh--v+{IA7N`^K{ObZ(%l><^Ac-FNrQE5eix(H&64IBGdv+JhiOH3VU(3b;hq_R8-DDj)Oa7=u)<4{AJ46I$<WAhPNu3@6O5Z8b3y@#CgDZ$AloP%d7lWw1z1SHsC(RQUxI_t>9{$g9S)3Y4bZ^atKM*cMxLg{8QZHE!<?wtw}`+fuXO<wv;FI778825Za;YknI|F#3uq?@=OXtWUJz!R==Oh%4G!yE<uA6fGAJR8bW~I#M~yZACP*7+sgXo<#F$fR&y}kc*ezt{)&h!5yh6_A;<0?D^vMhtGl*q`jQmYDrtG-3uJyt6}HQJqj%$ZNAq>+;D}f2#XRRh7z~Z2rhy%#!`)UbN@}n0l4tg^QNyYW97AixDw^KCDZ{#2($KtDuh~I-xv*xy5CZmU#$xz=_I2rhYetjC2fl!|*w_^&I1&(q#klte58^SywDE=wg-^Yq33@9J8l*);M4>S~!0TTR6pB#zM$%Pc@|!N#CQ0Vo8lOiU_lS8$a*hbAJUDvY5!I9qOM5a1j!O3CFC%7`ZLufo+W~>(0fAlM7e^1Wfx9E!(OGyJtF2<yqHFGC^Giuz^a5#kRyi~M(qZ<BjJysv{yyUBHaxpr2fm|8sQhK>T`g|~JsY}s`~mBYhlBpOBo$EW*EkmoFipV))+HQTAc>&sUua@RoUOc&7NJ<(K~H`INV;M4O){HE>1#^Ee?$j39!|GPV;dmxChHV{yFJxVGX$F$7GpC(tH$dW-|i>5!z`&>#!qDIN3o2{4!tch<iqQH;)W-+EgQYtX1oOby|X#aecVSmii~%&$4_EKG`uNadNWv}2~tM3#jPn7Iw&*dH}+s;dMmRC3s-IDBNOlG+hE~3sw~j^5?__z#3180_&8N?H433R*}TQROaEMji;LSu>upu*h8fUVF#|SJF~S+-uyqvXwB;}(E$FjCi)W~WYfKgvTBP8$Of?YUzkF49i7le=;%~5b9cn>?8wyJMD=|ZnVYzI1&`Rx`&DQ&h0<r#8uK+JRD7bEB+MVs+yY)w|6~$+*K(DHAEv(XV%oyk=XkWECYpbEBL>P2EuAT-8Yne$GT0OuHVCZXt1bJGET#UpF1ciOKT$P1%Wm&-bf9hZ&LYT@V2Ea<CiYuIqj;P%X`2zm-DILAdBHX2k0O>`XiWRfFdWBb^L?3rPAPIIF6*)bD15~O2%3$COB~W#i12EHOW+UIa0@*bB2c^cNQMe>OnPielCh|6U3n{8b5C#STsQ{+{HbraeTo1|d#gh|F^1Joe5a&L9M#Rb~$MxWgKH?unxp8<Rw@6t+LbO|@9p~)rsxPSw6m-$yq5y#q0^~+ug8)aFMF<*Mgcwjljt~_aEF2p`ID{k|GvI^?61T!wG2{qP0b@c2MuQCl9L_Rc909|@0tBTE3<(b)XcUHp1Pyv|fgxi<LqUWKH8L<3oI(JH%!RQdL{yA$h>!pij3iJfh>$=-2m*zJjRR+e2?`)kOdtXX5CH-O8zDnufioyJG7`*CXkajCV1PuUp$c~Bpy8tGu&TlEp~47qT!4^^3v^M!1C?&YsoKodQauvmjYvCX&hMyhsB8c@^BXdW76F|3RO=G$*VXz;=@*s6*F0k0jP!1WyorSTkkmzJu8UZGUEOlIZ7)VPA(!;tj-DRLcSTH_)Q3l@OJde5w)=}C=7%bjn$3AMosVVA7iT(B-i;|z|JXgev1F3WaA<mpRF9OTa}Ux_M`x_IM7OK0oUC-AiC8ZxnaIlwOEo0xq{|!0-Z7ipb=SpXNun{!m*_(qTG6TZi{`;;&twjXBlL=U_n!eJyT$X?c!VZ7lW+W!EZ*ei+WeQfs=Qq(+FKzpX{mIRq?<1-w#Rsp*5tE3y2`|HUs9oniF>--DyrOl(dvDNLZnMv^|xA;R_)%ZOUf>bgf?YLQQuOPw8;}qDCCDHbcb>!TWW|zmwCF$_g=d;bbYzDC!T*_p^_v|N2Ega`wx8!S_rQ)G9tJ0>7Soe`1)tH&#83Q&~j{lBWIymZ>+m==><1t*He;CVr8X1EY{Q!T_$Vc`Pa?Lt|E~LD|eLeK_vSSlV44b@*V%Eo7YTvMK@BDCe@O~A5v%DdS!Upyw31Js})&V8MCNq$RsqB`)_!xmU}aIB*MDws2*<rp_+vHshcVzo^FrgEgZLp+@^k%9><$Inwz`KgXUCAt)8O?5k2gN_IUX*_QU?YL;i6#A{qz%il6GsMwzKA?nP*(JTcDcx<#V8ycmg`FGTMR4Vh>ciLIz~RoT5O=m0aq2w;f8d?x6D);pqg6avhV#+<{boQWV9L<Ck4$bud@;genUOZ0ophnq~g5KJqtGw-HowAfBV$Os3h-NkP~)Jm8ZZQ6xMo9r{B^2_By52~K6_b%QI_qq&xeEVlk1|-ZT3h}rufVyffFg`i90`4c_y2@_+Pe-t!5McO(2sEc;hz*hCIrII>saf!F?KN|jdXaIVfg9B!4N4uVOkyK6q6@|Yv+sERKXsj=$T`+>=LCT?h$rcK)q;Kb;A|cc1noe2o3LV*2NKas>o}gt#Xkg?Gy~on9!z8?Y7>4IW;<%jU-mUpl{Yq1#>1I)z#njzYtuD>2BLOs7$9kapkwj<Ep$YFC=UyNXJA;+r7}Jsf*yM@y;;%4-X`VAlW_KUjklE-CgD-ZJPJE%yXvKOVZOTs{O#b0qLUsdxBUfcs-q-o`7R8DF^6s_z;-aLO4h_dAG!Hv*~CMSxh_QJa6n<-PUn5UY-uHj1OE$kMHGWxus#d>{b1-F95qJT1=LnR8LjG@hk<ML8FlH(z&udx0C92UBQziC$gM`jFm4jXB%q-Zx}OwNm0%1@t_|E{%@eo;+SW3D?9gI)c@oeJ@Eqp+O``;}#vj11GeY~kBjfxhw3|SUm>7Tr>?Dw)vk`T!KEFm_-K^~`?%AqV<Z-N<UIS6zMC=LjNs(Ktfc)fb@H{c_$o<BLfeTVX($t_u=gplkbIaF)_lp+;r?NZx>aNckSs^#ZdnI@+cM}x_&XSvv8m^OTd?vb?RaE?lgGye&Yn5`o!xrk}2!Br96)lH92x=U7z-1SL6o$yOxZoD@ry>%bG1)fJcQmA*&DRBwLVk!MUxE9Li18cw_Qcd2X{6Y((@98JeAD@&D;@I;#ugpC&)BX9<lX9#__;?IhXg`Ghqz&fZO?n%NU!Xkr-&~C^l`o12KFAg#@YXtV1Fbg`8wI?Y}iwhhXMln*%&s?;!T@^=CE;Sm!dmqp8$i0(ww-hKh$1jeGh8<0Bb-Lpc2AC_#IAgCZ&GWM1B;$s;Q0KXjPtxSfI4wxN30SI!n+^8ECcJ^ABC20-B%Gb_u*W#3JDGVNo!y4kP5j4U@UXFp#l}8xSYaEI5oNwPkP^Fa|WbLZ2zvw!V1x;YUD1-)G)M<ROhB`W#P0bDAJxnG9=(i1!`ZpxHmecm8uT*MI2~^gpCO-~SQD(FBSM`nQW*{lMG}gMzCHV!ZC)@s9M{h2y`$eQ9hxPVsPC1>z;-^Io79^aPBCUWS<H1;SflopH><S@g^Y2Eu<@EB4HO`^kXc%II4AmbSI}Hq3|lCU+DP`|pJ$LYl;IaBKQEh-PuN!6x0_(sHe=_g=HISr0nC_5M@gdICn~^^#d#RS)+~!M0BTSEGGwDc5ArU3!?iB0NA4ncigN38k4DZg@w}$Bs9bgB~>1C>LGp3(=%?Rhs6k6I;j2I?cC!jocWj`t~@pKeudmY|<Or3X-J4Y+0K#5wAYc|Dxo=r6=-(H5Q2zGc7$32R{_l@9|l9d}Q5S+!eGRD+u!V0=z{?$sM30AN+d-`FVC$F-b{8tDbS?tWKu%vZsujLnBSO4&c3DuAn)lZR7;l^Y2N%I@*8V`Zi^lfvl82F5gX&(j}Beo38<R3BPwmoz%tJDkzeI<?WH%D@5$l&E?$IjM+DipH{$f=;=GH`Kh?)=bFuizPiK{stbo=(VykY$o(0^M=;?91S>hZJX!>+z58*phVD-BWu@){fT=q>i=D;hRZhgZOvsI{-%Kzt?1;ijZGl}UG%`gSuPm-$fE0j^GE2B`@l*y{e2A=~;)XrlDC%qr{H^yXH4%<FTD)x7%!r^VajZOqmcago?=;QM6y1n-y@p=X+TI%Qlg^PObMW;}S0hcVSjo<xkn~K;F3C8Ec*Yi7qsiEiAe#7h2M}@3-J=H@h$^HYpY7t9D#d}snq5`Vmxt*;ksw@Inxu`3WO&Hkc6%}%?>jLuQW#X}HsY)K?xiseb7IUcS3MwoQjm{2m1Q1@AhNw8fBrs<V%khI*Cz)x4>JL~Yg!oT%WRo6l0TBLuhc$m7mei0E-*Bo?~Q#ilLcpvEjwV^36ZolteyPZ;gkfPcJgpU(94Cs7=3%$%`bI5^~;Kgfc?@IkiSEiPeC{&Isf4DDOAv^RSOG1LMMc*z4And$RnBN9D<HEjKsKOkfe<iIrEBgG!#t*Q$JOq&wCvIGKn(+L%(O^KSQ#kfaf0^VnVL(h*PuzXFI-r&BAr4EDV~zcIbkVHQpmc2EL6uyPa!q`Pw3m>j;H8$3YL``pzaAXTbY}kxzOO&nW{WoTg*0x(iCqFQFE4Xi5W>&S<sR&W_)AfJ|JcqhXPiuWcfM2YK798;_+bR&x{Cs5Ae5yX4ojG?5WtM2W)mB3}I+i5>KR<8agpHTQrve@dP*!h&0=ePNam3a6~N+EvadY!{`pYU4r~NRpMAwZz>%iD1nPaMiFD4V9GngaRwd!pr<`4D|_y+*(xfw<%mnD?m>St+O&hpZ^wHElPv!rw-Kg7>roXU5~da9L5jh`Ti=jdlC&Pn<nyzvrTsV^pc%+=inMf+>OYrEF03EEe{!L%7<=C<P{MRTdpmh<Bo&y^ZjR>3mna6i^}@wxChGFj7*)e$CNt?e40F@8;5tc*nOb;8A}1(J3F@A4n*Tj)XNnteU+G6V@4P*XrH3c<)*sL)crIEif#SmttS6zX*;R$$=Rh+4A9V-?dQsQs~blIg@$gaW)~JMH@YWx7U5RNdXYQvH`MWLvf{A9=1K7K>&jOBZ>XhPOtnhc1u}$`ulf4K?;)E!d!`9hmC&8ybvnnYFOQo-h(pmYATfuA+B(<|eVqZltvn^+2Gm*Gf0nSGc|gYc^TMAcP#@1xXP6z~MwO)m`qMF^eRGmem^Jf~)ElVc7rrc=_of`$Lj2IhYD!EN<+&ox+L9v6;Sk;Lm5b7J6t5WHxeIR$9+!jK?~VaJdyNQi4<Jl1F3gc!Jg0T}H|-K#qdqMJ#dM+X(G|;UYVea&wS#~GC6w-`3*@5lw_9I{F+|Edu>nkzr>^RMA}}21Gkl1m^GfoBa;@DDp+_<|kDcMzqYH+c7MhBzMP2&SVRJl2#yb0^IT%o-xXW*=)*?mAUrxv^AU%Shu>?!wfUh*|J>Iq|XQ{xL()9PT3XSar-&B6-A0{D>mK(Uf#ojh?-9jwPB%{JX4k{}r_498><bP1Ec`l}rn`&nYkp(!9HE5~1@?wiXqln$V*qa5{>_ZLANs0u>Ro@Po!p-I<1(fi%pPuj{#&;uCalv%iOh#PwA#pA6;zO_JMRfr&XG*9_yy+cdpSpt9h0G->AqD=;+jiz2RyZHqls@v7K>18MlR?sV<kFIe;n!Vhk%M~^uAcW=@Yn=^16-C>Ts&RoW9KI8A2jd`7Gu*$sg@m*tWyI}O*d+>t1fn971BaD!yKzRDXFPB+Z(dk&|0Y@RKs%B**Hj~3=BBe&8PQz)f-pFegZ-F8fwsl)q`=mTO(gc$_yo{uDZmkpT<eanL8E(s>&#7VOGQ<G<!$_I38(W(!veA`Pm!FKafYSC>TG&ZzlUBJVY6HV(DfgW*OumSWQu`xUPgs#cByn&M^iMssU@>r8lz+EAV^_1pW$(cd>_I^sDa>hl85p>Ayw?r+<M4EBVzRs1O+lBD3|f2>l={%AQM8Z!FB|K-d!1Fw;QgVk8(!n*irV_HY6s=jP#|F4gD|JRPTpe2kCDiuo@HPanM)Ee7I?s#atbOP-@Ph&c4PZ8NP3Jx!e~U6WSwT<wR)W4Qa*SLu1E1__sk%tOZsgf7XWNMV)+lh#v-s3rU|2e^6uNLHJftCw?#VGl>mD#U$@1x{Dv4i{1jaq$SXP4;*Y9E%P(Y!o;E7dg8$bK#K$0C{xwMP6O)nB4lkUY8O(xP%@S>{{s`#9#}$2qe|DOc*pBffL9w0o!y{QvYc7(UQDwZDnjq(;B>oTIxlxg7C9uf7B)JBbU#x^!6%Y<||sSu>cH0Oz@FBw1X}1Vu7A|R~1BU6xdq^1d86cW&zAbGs~%ig(HHF%NE=&g6w8YvmiVzx&7U5GM;ZDG#n$*3k&Zn2mlv1)WJZ72(dLkBlqvvKx;YRKN(p@^At)gw0#5~TFadL%|PfkC{SI07RMPVeU+>4k}b0ls}K#A{Dif$V4mGH1}tc;UIh){95*OvF@`Kt#UUZ0g<JJ#V1Xrm12sA;>8``dVFrCLi}142H5cG6Ig3swuxJTli|E~dBUS1498yX#S}e=rCz<m%3(*S92hD(q1zdevRpxmlcuUNViZ}6I@uI;h{|{XMHWu(Ncl4^upcz|cO5k0!_Tz0Gti?`Mf%ER%r4YE45_|Jnf*Ph>i>DK!H5aM-I?ZYFfVM5L;X=iq0h?`>S1hwsh2BwJ;vqD13oC?6lX6MbkIx%wI1nFBtY8=j{4EH<2Iw(lvY24F#z%oAn-yEFGjW!mO&&)8_$L%*V)pRe9z$@Nb4v)q2_c<x>NG215I7Pwhex^>QfaS5Az4FT`P4h7`k*T4Avi?ZvH(i%EKraD$_32;3k>-Vrd{^K(4~0wM4aMYD6%j3j|^c-%SYHk*ZiuOY0X~55fhATBnT%a28+&Hy}<x*{Y+150m6hC$Fl@S#gcA$TPj=fh4A)`D3BkWV)WmlsFxZ>?FN99urYbJ7gV;$A$DkB*4f`hqHTYv9K`+AQ~+WL%TWNi2<xKqR=-%no0X^ypTdu!@O9w4K~ekfz~4c60(H{CC&;#vSE>3e6uqD4=*8a~41bGNI)x>#h%uWD4QPSdwqv3aN=RU)>9#J49-GQ#=;Ph(_)$*A;k&pi5qFnJ2|6(eG>L&yUxCP)kO;R>kX5m)qiNn=&oZ#IIJE6W(=H3+H`*eA=a(!d5aEum^G|P{<!1hB*?;<7gfX*J3LFP<oJ&!#T-?5C?Yw7u;u6Ul<!~11h0AbrdtF01!K6S+b+#$i^>>i3&1lg|^s-D<wse)(am9U2$blqO?dJxQ!e+FI4(B!r9iWY2#8>^}qFGgn=vLH}pirTKo5ZkaFB;G?G^QgJbTedg#iq@nW~8B;cvX{~()1*o82D%H`IY?^j$ut|#I<;H)!yYM#C?Nof4K9JxZOKN<uT@^_C(<VCZ>x<BM3#>L-iYS3HgPVM8vf;m<3uPEQeP7MNRGrXnf02vc*>^)?wzZT!5B^<5U0NIhSz39`rg&Fk9yLTLnL84?IL|HYwKwfTog?ap0M~YD~myjX+%V9eK>FW!aX!l`1#TjycR+my2(2^iI)wflfssd9ZpVPmmHM_bFK9Au^PP2Q9#5YdxtUNoR-D5Cdn$k*OtB3l}3aJ1-O<*6`w@tY*MYwy(|P6R(h8q5)4d0&drlv!dlwmDaXMT`nK~K7+*!kngIIr~PYD#zBqfnoQR$X)OnXh$0#?O6pMmjXxp{Q-LrIyp*p1e$MU*)QHWp+u7nNDYaES=~aH(XC<dZPk6LY#I-U5>_m%yb~8)bO?cKVNJ+@-FDklCE)Cuv3i740)2*ayi@fLV;U?-xAr57`K$6n!iZiBHbeu1*{Pxb0?Q^+Rg?g0PdHH~|lL|`46bCde*`H_>yDYbLRVKX!>l^E+f9vP=iG=xs*!v%k+h>WQ^;_ASsm$X!Hb|kUFI-bXNoYisg_5PM&kJ>?0hJ9PrA5Z^^+P0K-+p2sHFq#V;LBP`W*Kq|&M8_v0IMf;E(?m{nVk+;lVV5-pquEXRWf=s{4C5DU_QXVL&w{y=A>O*J5nKwy6b{i^tjmIAcp#IqtpiQED(2DD24&GkRlINo4{Wu?$E`ABxWVM^!LMQsKZ%TkS$$3fer!-0+KqfnQgir{WdiDgRR6=+1&biBg_|gCW7Fr0b~1t;v=pyi$I-Gzc-ET71**d$9-0=$u&N#(xt#7xQMhm8gck=g$|EDN(JPg0LpDJ4kbWUvK+$!$9P2J;@!c;Xix?kb&)vq{7Wg5OerPVj;NniG0cI+0Kx#o00&`MVyJ}N<K@U!(Zg!|OgJ$=n`+g{t1FU&$~2p;4Byw!(JG0_86308BPO>oGYyXu4L5X;Yh!eZXk={R8m7I*kyV3v8byhOXL1KmO%;bEjs4GFN7Z18%xnGQc|Mzp{W6)gbKVD`!_DY?r+E$?9c<PN;%J7Yn&mY7=XOfQ9;Tx<`7TwmN%bZ<v{DfaUq(`o+_9gAmw5-O`hlboiYSBZ%T!1&ZH8`xiMZDgZ88#+k%Wgv%ruFoN=e$o$6^W#Iz!2+ipI^(VPBky^2s$+L)jgq5uy2|CH2UH)p}9UDEmJ>jOg2x6eV{?$RuZU1(|Va*UN!|or^`BRl`D4j*!M8nPTqI9jD8t;ju_cPa2|zIc`+DiNo;FrVJHkFV&B{4x^ovHnRkg(-D2h(NvC#8B2Z>LriXyA}_<up)wOXNqIahKQ&t?^4c6$^@<{_Qh64632V+lKJLc#F;g-mXriQyC{;bvne&6Z9mYP{+$C%1<V*E3oyZ^C9CUf?KI5AVN>n{ohb|rB_;v#~v}&NGAzooLE{;({sasFFlo}>etQV5rv+SX@;UZqVW)UoFdfJRK9k1p0!<l)OBI5?{84f&44ztc4qk|CX#dT9zT@Ev|B^7(V4IIbGv$)dy=Q2Wbjg;t-`NQvo8deRhd@~DSX<9<4UUZU~Or3}Op+>|g^SmKtwA>{`s6v{YCZRdiC9!5s@+%2-R79o6l=ESUE8>E}+W6LpH=Z#JsoN_L@zk(ew*RZ=0X@tB2Mkc*gbV?M&kHv&0SSaqf&wRGP+@=u4h|{E-HjJC;L3o33Mf`e11G@*7Fh5L7!)gzL4gwtFu(x-Gzb8Lg9r)$;6Q^31PC!oLVQ4gyOL9)lv4u<h&Fgo00BaP6c1=XK>!gt_^p5fA0bA81qk2<bOr@HP~flu2qV~q01NXr1{W-lV1fuLc)$S&f@A<Mz~BM~4^Y4WM}hzm2&~{j3&cSX$C0&^3Oaf+N#WboAo)IH5)I#3d`PHfE+%Y0Q_=1vf@o%y6eNvTCsD+U7**PkuMFNdp{k*b522OC9CuQ|vgAlLyI-=#jzQ<7q}MgWl3z@n(2K5*J0g^B6D4noSdK-<^_KHh0f(-rBj_`)84g2o2r!T^A{9+&tK2c@?&I)ctF#cQFr}n9C8J3}p)kw={5f-M=ekY(!pEG-xB&-Q`n-zZJ1&-qx3#op*Z8Hw$b3qfPa%LfZ~>Vg5E3WE3m>S3G6Aw_M5y<&;z^}3*-ujT(=nrO2%C6AlEP|5CE9f9DSWur3(_85>2W@FC%fXOZAeCDdF1)RT1yeNzy{r@SknL+o*Qb5;=DMnLio$Y{+Kp=HI<oO)!7J2tl2fD4B%ddY5@FsmgW=A^1b=pw4`$>-~SfaR?Jfu3Oh7FDPm|&RIyqPRMP)FpRa-Vcj1@gLLetcC6WjmCn*)HNbq7*Ed;|H;m^Z?*K_?yY+_=1>!v*~=cI?G7QMkt6;7>G(4IzZssOlEU7%u>Fgr8Kvw<W3?S<hua|Dk2yAGqSxY-%C)Z}QX&rdMY-hb0)l7P)HQO@9@8t|gfH@$HMj)CfRn2>TQDY>^I`+h*k9!@*R1v4L!k*mLrae7SWkrVGYd42i<W)UVlq~imJoaH-%<mucbB#5_#@L54`@PqFpkRq}roo1BK*+p#|_rYn2(%4p8`sVH=Bi8~@nS>A&(H}aIU$B1gxqJlV7Sycm2fyG|w2hItZhz2?W~O<!*`p9TN#%mqWoIiSkr-za?S#_oWnPJ~mE2?j0Ksz+Rh;{1@D>F?d)blZk7$@QMN4%fd3aMdMWK(i%Ego+vXT+7VnUoy7kG0KD2KrjG%NgW(EoRig}U5Aq9V*dn%r<K_!$mR$8-IT<#cL*(`r;i#U!FXtSko-BPf6r4NkD}qQDAlA0X?nU8!f?a-g%eq3*zYu`1aBrMFV08BTm97tz+St_?wp?zPahYL2BdT)LEZGW%{wfva+acfo~j)Z)+4^1=6#`cTP0E1e)pqfkm3_f<w;F-mw3H!j+I=^2Q@QfxPhCk^`PN48%%{?h<*Kd?G2!(jnKO#sBVrzcM+y(ME@dh<W$%>Y-h8*I?&mN)ba@yY8kdz$ji^{plF%52FF#s?2P)*Xnb4ihCji#dkoN9_$t0WNOAm+0q-Ry-l#vS_B@vQpyGvBEowQwQd5+Duv?Di8ow<@vo7@%)BgmeHz2rZwkfs^9LWh-d>p6%GupC{BO)=DP~<{pp(WIc%;iGNtJ`k)XU_L6N99Z&hN8efvX=Nr1(JUk<_p0~&d|VDI%HX}<K4kugRj=UDWC?m;4+8T@hrJC^bH%I%Y*FS<YQx0wZKhXzbT7m!45O8hJ9casP}E2aJXT&QEF8@loD;ch#{<eS5!M04Bqb{LZ-IxA0-R{`!e%Uwdp9=Od<I19Xl@o8y>HUt?m@+p<`vF;0Es&_hZaBip4rW$}LZI>`dY-|>-%Ju&|-87J?XC}d$C@-h^{GzShrY4y2G%tZ^_`MR}TZQ*Sr-vQBds!L8+O3AAAWo(8tK%-o`zI<sio833ek@!I^a}44{N&37!*=yUuIxZI)BGhVw5W)92aNb%53Np`+l1D-582cU-USe}iOtxs5C3>^9ILd0iv7=+0WP5fA^U~>pQD;FN5Hcz8S7TlRm!}<KbX-8T6Ta+XT>l&4F~mgY5*_g=DpkECC}Spu1b*DjCU_5zP|a2)we@i;fF~Le8j3Vsr-tZLxPZK%UykURODffn6;4vi@I8^KFYnprpd_v<}I}8JJv%yS0a#-80QpSuXLu(HxQ_?Ej5C4^hVi3417%f(4&7|y3g2puO(u>P*AZ`8&46JW_;3LJ{HC74Z2a)fIXuw<6;il4J>m~u5Ao<FWURGR^pb`FMuEAd`RDm%5avrrCqSW#QNQj1AWyZfF)0EOd2yeUQ-Rk516Y3KxNykW9^R;hc7G~HFMH}F%FV?Pno1^d}2ifye0bowMGxy>nt6k!k4Aq(V+sg#ep}XimFW0PA+o*x^a!OSC9bn9b<<af-aKg7#K*M-&+~VK{30h+)GLqMnj_SA>iQ7ZqBX0lN1ZBM+QbO|0327)|s=%+uFRmxkADi-UTFYRq=0eM%|t8j^7iQ`gq?E1yGW&`aw>p<@d;;%-(7U7JxB!^9V*62btt8yCM#LS2=_9Qnr10w#M_(7Vy|&ru=cFcBF8=!6YOP;q*jGP`y-~^(%dWgpRp?tw&mF<jnQhzDB9;0LBs^yn;YU?PFm8<FDdY6-1cf4I${j2t0wJKt7nRozDke`&z}=3JlL76o-Bd<i+lz>AKp5BWd`4fA3<<;f8dFRSz$+(`Y9GoXzgtW&`{iB%A3DNPM0JI&44Nm^3gO_$WQNjCOOZWhB6eoITZOHFl~hNX<aW_avoQMX4&0r72Z{B*afp7h9&r8~Y`LaOUUqwpBj5CU^^;06r;lb9bFG%mH_e7WKh2C2H*{jbByiM-Xs}aQQSp^UM{&kE`Jfe@yPS>;=XcY-vhe0_0M(=W#Jb1o8|a{ncV;Ze*gK6l&j@%<vqf^?aw9va3VeW$;OJlg_|u2@2I#ftAk9@EL|=@wZrv3WRbo!f<<6ZmOF+<ZLdEyN+VXq^Up4{8KU)a{c|GShL>hHHzeEu|j_v{Jm{lTl+upJ52mu*CToTYO&Gy_)4Zl3?P;m(}5<0p2RE&GR@_4HS11*W7lL1ri|t*Kh?vx-rD>iD8L2iV_)j}{d&$sraq8H1Xc?u_DI80E&*h2XjID%6(V<WVM;jO$p`;)jaJClz`h4)BaTO{Jh8INUS0j+)XZI7yM1hGdJG8oH}=~O#sZxgD`nZ`gK{z)DD~|j7$8<8m~@jO(D)Pw79(RiF`uUk_V%&ZCh8P$Y5bXElrN!*chxl)yB~tmn2|sF&(jLH^$jdCW6+Z5nj2`yRDQpqXp7wU(-ZCE4T<j-Gq>O?fu<qh?67e)Bx_mTX4rl{Uae<vDiEI&v=qJ->+;-A@dCLi%wrLrW@-i4>^wc*zkVQiCM|R7+S=X%<~k8OL(TDUDN@}#5gq(QKEsZW?I&hJcqpx7!#@R8%KsMPX%goIxbYD~Rx|WdMfzdYqL)AhdfR%&n<L-LQ-?%mkrnv)Y1t+t^*9n=N+)Chjj@MJKgpvFE@&IFob^5#^}*zd)y8fgN>*9&-mghhQAV7(AhZr<5qFhs&C9)zKs1ts$kkX1p@=gHC>#Y_G>APqkb2v<ugJD5MdHsgJ*TV)h5wtv%sqArOvrF{y>4-N5Q8^_ujBb#s769isZ71{)bw0*JS5l}>W&xWJC2+A>7|-BS{`3LqYyXUGGIlNQiEDQZ%Vr)O2kF3Z*UXhU~Vj%#ta7uB1+B$vV7d6yo+~)Nu{G9--eF#h*td|KFUJ74cXuh4+0h6zpJJoH$zw$KW*$iCma?EKPj7o_{u}L>IvrXR|c9$+Q%LeSgn7z_(K&HOV5Q6dOmB=0zvdVdXA(pE-^}pe2EP)+y0g{u@s+Zt6E|}WiH@nb=UQp*=O+T%a-^SL(OZt1DbneVUW&rs)oIj45gD;ED&-?lkEFVYpot#bU4s|a+8ix#ZGGg0fz%EC~eTg9yD9O{gC-wnVQ=dQRl)82*q_Z9X0Xa`WMoh?|L0<MCVQC(L4@8o7Hep;&fChp?MHdHO4mYF`<X5dkL4OrpmZ79DQ+~uwg%pqT2$z20CA+!zH{x5bgDE9qpD*kixJCp*<TPFNrzSXx$h#IlH^m6KL$k1$oD7lgU_G8P25})ssut7g!Kn@k~oYRrX<bJ1NOJL@J3eFw1u^-`))S8kzBPXw_|9add7)<zWZ_2Mv<GAs)eLn&*o(S?8SN8A-Sfq~_?xCEog=3;TpEaT)~o21z=@9{;_*$%jDaEV#-E%$B8^2{97PS6g7`ZblSuw-e&?PVvezi_!5Hr4EY$?FK8r1bLZ-rK6qzm>hu+eC+2QX{tqaHG-46lJ(~RR3#v$=IRE@UQm^c&y9z@s+t-V^JLRfEd=E|eG8Bx_hZrw1ZA*`QON3dub8`6j5|hnLvV09WnEw`u4u?e^8|)bnn9|tpLP&VNu8lJOpyhWO4xO$Gcy>mhIzOt$h8TWs+_D<zG@QD7GagL=7SJQCr*5bIGi_|3;{3_d|cWD8_;>^?>(rO%UOF<d}vEGST$?C=2<`)6|=1eCKQ5tBjF;u?pM685N3Y|e9(_oNE!m#eA8^uUgJ_aL888~i#Zon=zF|%g>ZtH!xzFNYo}KvTMqou0sR@2pKeG(pqdoed2RK7Flt*UKMk>dK?kgtN)^Am4{0hz7fQ83UmL(02g2V#hTS|105Tmx;2fMEG1LXLrGOi~DCAu?s&7FEC6&4ig9A*;&W7hcQAEsq&ziN>;wu{4)@neHCk`>`OYCl_!p?6Si)t}nFoTlDu3WFLT`;Q`090bZO3Gu!hHo-8ZvB|lfiwW^*-hF4Mb+YDJ!>c|P5PB#@LB``QNN*dez*%K#scn-Sz|Bg4^Od|{CoVCY%eypeT3sn+Pns|`I!ECT*hOa^r*%~xk{u(nH%3s#Ecr5UxQN&012IAV*6L{(2KgsU$_%T0MtiMei+aPB|vVGTAJvKI7iD-$@K9dn^WN^1yPtb_)q4iO=H%wZmwWJlJ)I+V>lKvi>X}#qYb5hf)1;PibTB{tqkBQHuy>E^{Q@Reu9wr<8V99K^$c|bRc4W@k}c-CrEh8n(*kA!J&5K>P)XaN{vmcKl6xm!@;9K?_3cv7xt1RdvnAa4_#fQ&f*Xdo_xBj+RVDLsXtlnieqpQoM>T`W6>BMDQ=evk)H%hsO?_G$XWN8>>Zl~l}v~zdECd%eNwp-OPFK4d)age#P|L8=}>DWN}4-0@y8V=__i5Q&Afn32cc+(LtJh5CJ%)=Mdd^+(r6eM6rfh4Y}&X@xDmA`zq>Mz)mE22d%p(pqkkrLLS-H%Qp_m`zB%v6=SoGnD&yvK@hklf$IZ0WUUI&!oqD#`A!}`KoITZH?TMx?1V$A`!GgQV$r|3pk5b?DZDSP}<DTRT;q6ws<qib}s_VfNQGBc&zykxRBI7SINNi}Opxt71K8ZAS{_$}DV}I&8Ww3Yh$MvI5s+w!i3+@vn%<OwPSco`4l6JhCf5Nt$V?-favru;*OHB{HYaS|c>ZC~;e}r|p2ha`(dIJ0Ei_}et5XiPgIB_L#*R5*zS{a0;N0_OgT2bgAW-(YQg=nn$p!Q@>Sa4pWz~)NfV)?Rj)*O7pVv~dC3{*m}im^YL9cxqBa(+NqAwb=ip#S~)Lm#-1ry4JZ0TLcQn1a9dtxbf6KkDaWP$Tb7u{2+(wNQvf=3*bUE5TC~Ko)JomCi#|_&WRcm_d+PRH*T!4U4I!IZ$8lWs)zA-Efm2svMD_ZhAYP$VmNj?|lkck+L1!eF_OW@jkcwr@$x~aN;OQ6L9+vnmdwR-4<Xbp1u>pH7?EQK7fvXylrp&b*Ff1v5k#P{S<ETMX&caLGbg=SJ5eOhwDiW9gq3L0%Z|<i_hpV93?E1uB`4z@m$e;rL9Oa2V@cgYT67aJ@9OZ+lX8@C2UbdXnjWZ+bjt5!~p)7+GaM`cS;_!Xzv_8QqG}Xff6{j9}$V{-dx&}D;JYiJp)gJMTL|CU;<eJ@+DsKs<j&o)EDcLp9Opp!mvnAjdXPsFT$|Lo4DeVlbznW*qPnbNUk-J1cr%^rim;XjRw<bTB9eL3FyC55xdwMl8&M`9r+vu)Z2Gj((Vz1Z;KavFTpTvo}H{aE+5qDG*aSl;JsY^VO^VQ>zwi}?9)RlT3PAv2#V(scC7~L)~oZaf6q%uTC-#qo};J>l?tT75F$h>NF-7PQ02+X{SaY-WC$4K*AOA&D#8OK;!PbC?FSs)K@-5i<l3rHC7#u->XdD4aEG1f_hs|RP;4kM#-_;jIJ!nkjFuQZk;^FZBR!JKngUhHgGst+0bt@~h!{tCCG>Nm;-ffIs>;+UjNKg)F1%ZD1xTdgc4JaANQeSXw{^dk;tbQfn%(B?vMB_G1tJc&m1nBf2^J<u96;fQJF}%60my@cV}Pl)Q(9eWR=6un^FxJaC#Sipc&hbQs2~ACp6-|0OY<zQs-^U1>ZlM|Kmx_qYHOv~DNMPdHNpgln>A=mwP_m=S->3|?-hf(`}6<*PjmKsH2rA`_HmeMYuMZql_T)=iG85BqUPk6Iz)wstl>H}T{^kPjjs~D4d1r~)0Edb4PY`FD&^Q<PTU(pb+8Z|F;)2CLckEJ1p^`vQ$r@mg+wp_sV>G;go6VCda3G^r7$G{q0kxAj!>%`IRJutJLGDbJOT`m2&ZhWx~h?D9UvYSh~SWDuT<4JQ`fDm)>2$m5KN%*L@7H-w>Cgrn2<o{iunnyaf1oR|9b=gW<(Gl_-xM7qVW~Z86S=Vtr}GD3LYF1asvb##Da;C>&?LNFjZAfz$u{CN`yo6`+=oGd*Jv$g9{=YoDSrKEkGn(|2;7*l1Ko?6O>5POluAs59)8r|7Y0itgy$4u}@6BYO=Gs)6%dNg;SjnRGcQHstK>{NygH?$;2ihz7saxyrJPuRN^eX^R+B8-nK+qXT+JtN?B<wb!T%juucyr7%`msoa&d}4@D)yFss<5XWg<umbX*$c$CD`Mh4@d8yXpurr%q|=U;3v4b-$Tx3I6jY%5A<^l4f;KfX+3v)YY!DVtpY?ZRM9dtyHO8Towb<8mCmkC-Q(T+~G_nG+l@#E;G*aI(<5M3Td3Ne84vQbvkk$7Loyk6@gb^`uPnotB$PX-C{h*24NGJN-uz2XZ`@r7^AQj2;CokgKqTQZD&J6-#sPkbIi3isA;gOF7~|C_mo2*OEk>DpmQeg{<)Su!U)A>6B-+IQQFVWXj%tUe#G6h^-2zDs?lY@y*kv)jt%Q-=Z^J$*^lu(KD-POh(Hx27X51<wYu7_-p-D3-6@5oZN}c8durXLW!@1FN&h$*_UTT`_^e*YRdb#!2eWtxP37Bsg+MD--^(u%8vt@y#E^gTq4>3@JV@kN1=a-(RmHs4_-TC&eI{JE`<!!%<a}0;i{UC*so<vEW)i*AK3Ml;ykkRXxVq32suxD=t(c*N$RF)C60?#*W4GFI<f4cmO<)5qISa9c|09w5#f6n7@hmY$GWThgR97{(j3-w#cy(I@>PhC(aGeL4(immZO%=*bY;tEI?n1g*lqBAFsZGK#M8=9Fbu=GWnZxq$qX&S&>|Q!INxf<Pg75Gp4K8Ryv>F2xUzi;kOU&;1q|!(jFg=LGEeX|RZW~KI+PRzpL`eR9Q`Caqmxm^+CY?E$>L%mwa<JlB7D{zP7{lzo*IJk!3bVHI>q%`w>LsNt2lXl**-c|kJ0lgf>U(wTUGrmqoSlgbZfziN^Oepb<IvLA8vW1m{3e;8UPQ9mk@L_w6EqFMG;ri!guSNCiT~{UDHU5<pN_Asn``ZuCNwCNG)LZf7hqk5u~V32))i8p;Oqo_-Aw57+)0U_xE>XQx=FR?}{s*@QmPmRF$Gw`NkpiES(S7QC_|ZU*`#4w0Au3p6wS&BrtRyG!_VWk7l4hO}FlIKwxS<JRWO5Q`34rHGSRT*&LKeJLk32$}XeE4I3LMpS*6xC|@%W`Ddq<oM&cera3jul1HB*sZ+uykpb#t?A`&6zE>qM`Ciw>w^=mQ(ZkimWE|A26qMHes=n1{XZZD9q_#OQ8yFT6?78o_hMr<igKb*}X|~#xSZ951(}<+?h`fxno)H^N#_J?xd5h_tb;^h5;{{T)digGSUW@B53(I4<=w#FiQ{O1BH%dlRF*zlhxX4SqMA)s?Z@bmKp>Rz1DLC%*PEq+9D3sPE>JI!DPbylSt*(4YglZs6?rSinj+vV1&BDfYTe$=c?M^jV&>OX4Ypt2?Rf;<NR4U>q@j^VGe6GSz2Pu!LSK%2e^&rf3MoUH9xo2n`v{cP(@RXVAA~>-bN;NUW^wD`Pm%%2_u~wgEm2iTnd10*ZT^n6mZ^YHzR&U`7Pg!TyeK<$|kE+$*if(75EYec>tX#-^#q%do44D!EqOe?)Ov<dj*RQz?0e=m_#`Qt7hw+|0M(1Dlu*=g})>%epuWma2m)<}P6KKEodGVXSc##Eydh-BG{A(a+cUm5OKI8yo9}PiJ!{#5u0;fA_QX<)W<|mIq6YMdI2}ecD6}=Gij>u`Cs;)mC64OHxX8}+JM(y8@kLay-YCY=Hs_G-6NYb~qc~BgY_V0kDbT<&8fW@V08#^_=fJi&--o~@_I!ur6&d!@|Gr?P>2P=HfsTplD3j-sP-ecH{B#nnak>!Z~;atVH;Om%ccmF><9c4S)yzHcOy48BolU(N=w3v0K*`9WuHItZ+!pF2{TA=H~*G^auh+tnt7p5_X=-}W0J<j6kERwUx@9r$I;&lboAf{=u)9G}yzBCR8%Yax$#9SHh%5ac8UQCGO5q#03ufVRyYL)7Y`5zdO!;l;oyY7NS40^Wd@STI45b4kmtR<cCBnSx-hD5DxgKD>lH9q2l!>OI*w4@u@L<|_+4(lH-A*EOpIz>{7^e9Eb$SIUcr#yY%wr$(4elc4VNFp)F%5_(^U2IURU01IAx-PcvtG9lOLU~;#avA7h7=~q1%Utnk7wkGQyCCOjiiBOvW|yqm^_}KAl&HJpB{>Ycu-357uGT6TR=Hy3YR^Mh<-#J21!l2p%ad=(TB|NS2niKlkPt;*55OdjmZ+ymxhQ>6<a4@l6tBLfhmg=0B-n}VGw^uCPS<rjP?J#VHV>(T&*i<5nl^%$mM`g%o$h!%S7U3-XlpO=iVu0cl#KqG4r?{x%Q>pmjS+i9>!h@@)1!5-bVeOxqz(g@_o&2`>y%g%Kmo%*04N}lN<|{^Kuwb<_#V_FOBM@|WTfCMi9=EuMi>|X5D)+W01yBGWa`Ccg4#kx*=3uJ0{u{PN}*=NSfsLa+L)n76&gt3)~OJdzw}F$$Bw&W33>iI?ed@W4XcGCO;^emtO>z{K>X1zxSZer2^?)iWcHOTu&1RW^-^(swv?)xW^ZRwIJbKM>0x&ehvWRsMMf<qUlzzS>}5lS6c~3q_*!xaFD0mP0UiR(Uq!)f3CmNy=J}wJK$_`d8q94w@Fe`DlB3{3;`uKHWMx57NhAb8!}Z=~=&qL%P*a_B=HqNREH$M+<w51&z);)ums4O2My2;4DkqnQN{dMYTayqOCju|F*+RY4c>fIRXT=bI5%-+fk$>XHR_pN%6fY8s9iXu8^uY~cv?0aMDF*R5=kMSR#A9{$%FcTVE$4MXD>gN88;q)DenN}Mln`hIPx3!Zw6}esjJ4^GtZa_XuwWQjKb)2yPl>y@!0kVe(H1XxyauvI#z9}!s?YS!F;2s@3w*YFAvN=?4?|fl^nBC!DA|s|!i^1HI>LNco1pX&8CnL348Gh=LjiH^KGLt50t*L$^|!L<oeUMB!9l29pw9}L+vJ%f?-mV3^B*AWE;rZc`hr#_*Clx8v({yVahw(VpUa!^3WrDJ>Gex;8`o9!Q(;&Aa!6i}CPv=}5qTrm4kO~~V!09{obTI<+^jH4ybFrCVn-rMZ^8XWQAAZR2>;RW(+u(}?LGHs0-Dbm7}fX`-DoM(DM^F0UVX>Hk|i|t*JOaHrpDg~QpxZkeL1a7Rb{bVDdO>*vOdqp>n|L{-ouW`N)GBAI01I>?BtBhy(E;wx+fmT-2nfvRD>YPfVDAXB>Fb{Wit~MV2{LCvZ9?ztw$sIEk}?8lD)myU(~OCgpC<8-ZtDtxKii;^S|=Cb+&3nrjH#%YJwr&9S4>e6p}OZ+{SBWGqf7%Q)_e=cF$s2ZfVPyEiXgn`h)cjZ{7nzytGuPK%%yi8;AWIhQr;KIts5_%rqeWikMX4izbAOr*GMmV6$~EuWeSxmqbS$INRKUtkbpB-(^1=@ye^sUSnO>PqCajA~XBS@J9JdpxjI%WE2lanSu;|#SQIbX0R&##d?j9$9+HG<^YUcjgWRVq|IIJT>|eQ*|SC)J>*(z`i)6fFcA71G_|w^2k*-3v0f~3nKK@@BXy1;uh&V6D?jzEar+e4Zc9kn8PbdWDi;656iwTI%4mf!J1Thb9A};#D%>hEkmLTw%X^@G)C+ecE(`mb=wj@I2H1)+7zT~BZ=3^g0BWOv)8XXE8T<$UCk5bnbALVPsg|$0=lRhRIgOAV&A-&?R-Gjft=G>uj|(iy^2k_eV=k)1W!WMWm+89pr64jVeBcRd0WD{F4*S7|*+}@P@*pjXpQ?*3=^d;rYf0<T1gezZ)$<w75YBuwI!_MdS9C{ESivu*8@3uM@wjYLAlW4=f!hg-K;4_8;z2L4f;}RJMHFnBaDj8@x}^!A`c?cPjx3%8CedFRMoT<Nz#>4X1}i%I5x_eiMMZ`HhY6+#)k$xC2jQH$Os!hJ><u7Q8JAR8zmZAu%xoT%z%=(OOPqgt7wRl%nr~Lq$kXT=yChIdM-N+TJ(gwgH)1)W0D=<X{qt-nnhxwtXXH5ZmBLESaPW|XyZUiN@ZC$1^$+mH@8TndvqtO0q^^7i&Bb9|qF5%|m>-4-iA={$z}EU;#pH)2c@TnNrJEt*Vl9I;T3{QDyecr{kF6yxIi~H@nwL%SOU{d1PHm~(@S21a<-y^dwP;9t@*_wk;pGG2R5YUdnpkzPa4&uQIez>oOW(bf(2_Q=l|4OAQl$9eUv^V6Whj2u#h-O?XcEyu6Avn=6Tb$iDx0GfcknATstBZv<^f~GG*Q|Hu2-3>&EE~gzQ(lM_(`y>3%T@14F2j`B6>!}pPtTY96-@g2z&;j;O)D@>p}lXM5rTjFx7MmITG#EAC!!WQGp{Oj<tS8EY--hAg&fQH(_yjD{lTbq@kB{81~$_J@i<VZw84r!q1y?%tFkg@R)Qs`jW=2CXIq2DV3I)*B1kXFh<-mv+7N4w%Yc+^4O;B^K-%eGzNAcfp^3CA}~K^B4|zU*iTrw*p_rKUOR*l8wMRb!)dDts4$5%?13%<l6K5;xC8JHYofZgOJ)x4eKXfMc%CX{2_14*7EUXH49_!yXSZtr;TJU0MNg-YR=hzWbob;e$ft|CAj24RW;JCM{3nkdcgr<H5=K40RF}p{CPRgMq8PgsEN$ZPX;?LAsMYT&%CmWGbU0H1X8jc+h*Y4X1$S<fAzi{K<N=8puZ434im?86Q=klc5;rU_3T<I+3I+gPu9WpcoHHrPO!9amEfkwF4FDSLwl-Dvm0Pl;dWW%8Sv@d(hcVk}oIz}fr>^Zy6rx*3-}O5L6#*un)rJPrOX9~EEBM2#1B;Sc@$S1K$jE`mIFP1nwxH}|$6k_PMXa)ZA2S6Wq%l)`FVm$@<2m&x7QU6gutKt?gYW$bkE$|`e}VtQfjTQ(R+c|MIA-7(rZaafwC%mY`C{g(Ihp7@nZhfx%y-&!35)p{XXz1`-O>VSJD3d!8eee$GDs2GD|W7X({&gNJR_qSSXSWWI$$8*zK#u-#fNve#a@_0NGf;&ND_5-IlTL4Enm<?*Jodf*hOKQA_51`5`j`M5zEGTY)c1Ujn{O&l~5^U)j0QG86;K03Wo@NP#<XU1m7DsYF*C=;)or7yg=_Fv^uH+13GJ!k38Vozp7Yp3jiT5!ABd;q(FPi-~Gc6kr~YGco3t|pjTdD{B|^e()FlqXE0m)#08aaIuXxFd*SVOSP<42p3`{{5S4|kp^d+=^*~>R>oCQi^><}+G77Hn{=F%s7qe~9u&MX4XXFV!pj~t#?rpl)=Lu*WIJ{-x(@jhapRx?hagDZ<UwioZ*|r}F<KN;lY5+bHZ<gTZh~ygdXI<3}=8%{Of(w;el$HZCqhgShLb08v5Z6*M{3RLgVpQ`tryj4Oi53$qHUNwWq_!Jdl3vbtxV4Mg5|4?`$V!D^DR1Th8@EjK-S*&4)-y>>e1yA9WvUyX2x|ZPp9W|{Txn&<e&rdxaVV9Q705i9_$SWTs@eKll?<$<i3en3k~-zDA2jMza5~;Ny0#WzF0~NLy;*<@eyG`|AgI~S4C0z-eOrw*0@NoASm^QVi(WR8ShuT0cK9xvbz4KS@)@!|0iK$=CI$r*qgsuGDB|o2g6!iQ-<zk;#Tpfgy$STd{E(6R%}_V5OEsSFy1<s-8TFC01^0}qAjw6m)98t*-N7EYvt5tYU)^$KAxDA42XGd+jht-lgBs`KL=HIYTNQ5NypEj(!(saQ;DZto>_{J^dec!6-AnO56APFCg>Txw^aVH(iQj!`_s0eWR!63tpdzFQS+^QMR}WukfY>nr^<2cg^hk4tYC5<4y3{qtz%ZlKl`>-Gr1Fm0CY@*D&X(c7k^q3#vVXx)TpUI+_K=QVvA1Mk-VMvH6qPOqwuyl3*Tk@r2Fj#Mr-QP&esBz&x$*%(iqv)!=ymFXifRdh21a@pKlWRN?5ixgwi|32`^s;O6vv;W-Z}s_PnQz@&9Q~}X3Ao>4)!-HFR$Or47>BzdfjLJxbpef;OPoahezH6A4Wv5jeF#w?d9%G%y+hB;U%zihkHj0l~K<ztj}fJz6B--dpRXszykLKs2ZS}FyA0O@bPpJ1=wb0bYsmexnjqg|1xjODI#d(hoI<BJZLmc>Cf+tk<W10SQ;{mI%%val}64|WY2>PCFi7Bkk)~CPc-KjlLW|19`@v7vy46@_;O3apl62IwlRl8RB~8;sk~Vr&85~_u%{x1jcd_)5w(~egVP=PkaJv_!!f_fua@@5nG!00R@kSqnb`T}Rp;tYW^|I6QzcTUYU}wP6E+IRR)UAeOU{cML&pCo{Iof-`;AiXH!Q?)5Wc&eN;_c#5C`Uj9wUf0b_rIa>?BTv!AZQf$VkYxzUKL|2b_6PK5Pl~MaMOA2V1Z32E`HQ!IdyV<JKVGZ|(+ii!N{>T~mq)h60s;{EH4hyZK{MPe?`iRQlp_r&bPzI#Z3z;L=%rZhr5$^gm&zNOS4aNS#|h2FIpMnM*hGIuwiHP-f|=ON(pAaF0JqKjB`s*k<JSI?P;jh8t+FY4`b7kmwJQVgC|jN=T&M+_C)$pG$@v$)H%NPBOzT-jL<pF0J$gpN{Pwkhb6#@a5eLCfZLz1-_uA4ggVBY+1Gu6%rp+)s@|iWjCOwjZ#^N_2`PNNE)6e4ZrB2P@Db<i(w9S+IeRL-lQC?emne{5DIv1Lj+w51Pfl1u#xa%k2Q1)v(vplnwXKrayLe3^Q!sfA~>0CtipJiH%(w+dq#OT@_94E%5$*K4l^3wTwWBz(}+rolY@mTofQrrW7&;%W!bwh=V)$St8+tvD2_?^Afg35l8c)c6q}U58Mk6N1|euH3wS?RD6jmG%)w@hC!{S8ZUkkA^{`tZes{;VjVcFEY0jj!iOl!6htOP9V6FdH5z2Sa&zG}cEuoxW@+yn36o%&PiS&BBG}T7H5xB{WvqX&+{Jg82z*znvCr5`+kzYhcueFb97Rn?|5YJTDz|otQ&YQj{EWHlRBCOquC_EV0iw%o$Xd55rPsKy|_#xFU%HL4-3XicWk1sM*0YqrHTgbMchG((#gh#(nJZSdJ3_u#_NMN|^b5C1-8H0=$`D!}V^`G{oKHO$Vbo+9vr@pwK61s)N$~jgOb0NhES@7l>OdGCQnV|*@Eb_}q44D5Ycp%ctrj^Vel&U{hF`5gp<FJ|otu()EKK&BvBa_xmx@Nn3YVI|859+f16tX6Iz7Z8>7TQXgfP}`G4LQXm{F|B-g~%0rB|w^_8|I`=?ErvLHxh}zkg8=PRTmwK6#+cybEYPqrbwv<)<d1jyW)Q$D0ZyWR{#NwS}F6v*3#nMF*(J3_++mK8Y2eW0IiA|%`jE{q=+}hiIOqRj9?-pcbXhH$N@<*tv=cs&f9a&l%ij<IC0*8HDpeeva_nd_!r30YpA{()m++43|);W@H~0hGLgGffElU<AW7fy&`VSseyjN%6@eVG#J<xYj>PxlI=%xRRo^5lw+ezc!L)!jyD5YPta;oix*t>&+hx>}qLK`Q9$jgR(s6amBbOzle7h<Uc#$k}KVqm{C%i<@mUaiv4ggs>ix5Z?{}+tmwkCal<1Vo<P&g;_VJmgtDikF|$3-lL{E`@>ag>WOkOKY=ylA8TP<v{sZ2xKSdxgCrtnB#JJj^&NO*Ni`^mUN_!k5-JV%316zNQ8<xUUij{bIyB-U7v+q3-Ao20%liQd@gITeXUo5^m-W7MJll;U@b#;qSoLD0FWy)2)t7y)Ng3bAYKa9WfJTN3H0xa&bn?h6U}pgDm}&P_Xn3lSX++{Oj>S(v$Oyc=S11Ad#C)iN;yirgzf&0`j5`4Jl2fyRw1v(SooN4}&-yTLbi(**0;HxZy{-9pm8vh#n-Yu}J#VFoKkJM2X+ntDGt%@a>Vad@M*UR03Db)}pg&JB3o&1)?B2DE6|)I+8YEZ8&0dt$HUuu}gt%lojBF3?FbUiOq(U)^~ycK|)Ap=8T6@Plm=PbrRzaGlA4Lf2^F?CLu>~$su;lR`<H*W$xrb>0OFJTD0~l<)-@(fV9et;&A{XI?5KK0S629+}JLanBh@CpS(Z#7EDJ`FnmOw0A{{0uE2>~@f02ThmvCNb%L=RU_6;<JOB`{?6g4y@5iqqI4p(eEePB$jJ*UD5U9Guh{$^8_)Dgp8dL5tptYH;UrsWfjb?+-Z^H}@67AsuU{?2=L?BTML<SWoRjF$ej{Kw!52tD{VH%C<9|rbnkdmoKV5S5D`DZBH5vXz==jFL)FfUE)+G$A!&L0l)gGFyVD}p#yd78Gua||5k!X6H<l*>lt%xZ(@9oD-Df@s5Xt{gFAUrvLrsnV)%U+-x`1N?25>i#>*O9lPGaa0raIy1xb0*R{-%<)QnZPR8yLMtr0f*0SABkarr3w;nPjGLZ59p}PF5WoqV0G<q<-M|qwe=hmLcOv*QHQOYwoQrS+2)F}=J>IE@_gz^;!>*@O(-p6h*JVS9GmFDRZlslL=296)=LrR;A^$yQiEvjfWEn$xc*x$NG7?LTc9|^V4`B9{CPVLz@f+?J{V4+;meC$zT;X{E3#jK;Ggvw+5geKSglR;#dMKfkBDv9RRt)H~>TwO?04M<t3Zej#g9yIF_yxx6MIo>Y4{W{!8>chHroU!@Dot}1gd99;Gusb<SCgKp6v~#VbH3F9aHenqu;$TM-1`=N*D+9CY;={b7zqd<R`eeiIPzVF2jq()GR?S{_I;~HVIG&`P5AY^BwkNyb9bPIHVZrp&SQ>DxIhQMZve<j;-F9^vA|;%xd0(+{*}ixb7+a!Kx1vJW2#xu;#731A&Em5lCtf1)-w5EEc~a`IQzJDJ}#Om4grSjN}R8foF_*IGv_R#Cf2Ln=I=6T5C+HOW_=*kwlawUL8KD-BGx^cC%_G=D+-O&#MSaaGlT*soB^f6Z9ffXmq>02KrCs_ZfLVSMq^)Mj5>bg<M+;68Iio;jBa~(#_K3BD6WZTSV>C2-sjXI(L0yJuZ)-g|D=X3=<}U2@2__(o}vj*0pzH>Z5cH2tVh|?deYyPFX`p@P0)agYY?ng9Bo2v|64a~8Jpj|tPv+!CU!ZS?oanL;i~&+F@4q{`8e$iJT^D(`Srb)fBaGMhSw!7K+Sx12#c`5P%KoJj)2N^II%Q;>(VIQJv^zPIr}BvJyHQb2I;VGWxrhUX45V&;U7nfgp10EZgmEaN7e7<J7)pA*DX8T3u4WQJ_8K-ViH{ahTd%DjLFcTJjgY_Us4QYXv__7_NFki|LiyxAGoq4tvw-jH9E}tWF7NefaRMDMg{#%iEq!<qIRDj#u+T3CUmod0NY@I5k`u@GKK77l>;Q>*iM<;K5A8mV|kU!9w-J<dkSVfY#U2?D)c2aBzGz>;Bg{F%6&3T+KEd_;=?LVT}eD)XY<9&PL;ZGAXO_RCce$1S{yphhyo=f4AdSA6Ml!Lwl2jWkW1~R%YlhivY~MH5U>|CKIPP}6dSA)8u6n~5IG=N|L)8iuEbH{F!&*Sf!(g(Ee7#e(sE%3uab2Dqr1>!^5$cfK@ri)T*q6gBkNUQ8HYowhmwPE+iD@DX$R~%LA@3_)BM>q2>lizu9scvGVBT(LdtdbN$(%(N|it`mvDv3TxUY9LvHVE9kv^BOQDWt0YuG|-NwF_OmIjVj|?D1{%)dZxebqTK|Iyyi2%sdio+_kJrlRhJY59WxL6~x)4_v(uv5L%0~)b_F~=MpsY^ZGVO<<sf*4;I<;{h=)uDA#&g6tpazdq?DOe(}XGI~zvl=A=iG`;VP$Ho8pLHGZsa4pGtR{pe^jsHcxEkqCERNT6$89hj>s1_zy78bmJv)<@0{SpmBAejWY8nWv!L^Zx{+=&@+z4iEYYck3$FH-8nl{4<QY6ig882kPp!yW3?exM-NN*l(Uy`~Kbc|-b$;N!uWEUqa+f9@gj2loywjkEsK7FPQU7+q>KeYlR63h3Xv0vGtB)&NjtTYp+wv?MihZh~hI27D}2U(7)DOSK!xv`jV>Bx!@40auKxAvI_GEOF)E_ogOsZWreXxwzMWNXyS226l`HwZO;XPL(71m1U6N~ouZBFh){9ECFQysl%lTjoW*9jj16a@3t6kk_94f8GZ_Ryu3TCQcC{T7x4iu5RDL*Y=a$<4XFrqOZ=nK!_Y2u{$Vil<Q;gFxvCv#uZ2Vio-V}72W+5(FHFm^Ztv(*j@%s;IHol2bG5pvjZdx%SI>7YKxd=-AuY44sU>2Y{Iwo<-2!59?4CGY6y`dsX`dzZ#d}wt3k|W^CnBNj#hjrAeD0kmtSj^9y*3zN{i@jOcI3YyB-G%U48xA?8^N!jBkr{&ly=HEV{a3D^bF&s&CdRK|z76a?>H1{@nSgaYH_B&(9^FJ8f?lXc8$n8q8h`yR=u*&dTdRBPq$+2z%-O62$MloCRE%GVTy7F09@Y&D_l$?#n8wlS{+BLyW{O7V^q*&Tp9<?LuDY4q`bp44b5cxBD#Mh9TDk%!BuRZhJy5wN)OYV-I=B&#~l{o<iX#cz}T*V2jG60}o2-*alibe7EE#W1S5G1t>i)@5a4gm-RK0!5$%EdNnvR2PlRPdT<$!6XAiN)2Td&_7+~0NtD2+xG~!oqxY|9hLT?7&y~nf5(s)wstx;XaYX@_D-)4b@o^xE%88-okUI^(%aZLD$;mT~wLG1IX-~1>#Ca{Q^IHe$jnEJYjMw{t081?(K2F$<amQx|6))_Dh$XSf<ap*cx4cBNH`;6AsLFW#TXV{j<Rg$&SK0|K7OacOO8^xS7{r@#S+w*;e)DDXmO=+km)}YzX^@VXMj7N_hg&Wm@Z?-oz>m?q;TZle11m6H1Hxq~@`1FroB0B2_!7hchs72$Jh=S@biRGM##8Yrd3U#z;+T9yD6)8+j~PR1f`Omosqf01n*>=p<{~(geIQgewzTwepP@#T_>cAj_zw&!T@qA5S#W~e2C7+z=%Wl2^k-X=F<lmKRr(T(^07m0p$Sa}dUHn0xb@UlshknnH6|n7q<8p?3d4meHIwpE8A}SR$MK*=H@Ol)+DB;TG#8Vr81RsUT=7(EQIKWrepAM^K}gXfohj2cn(&!f$)13S;xkdQXYDlvsx5_GLraNfL(ah@!{no74~1z_z@M+7Tj(4OEchh*DFl$qgS;+N9svRN9Eo~1tVjq>ug3E8c!2!N;SgL(&4GLsn!%;a_vGyoDP=6vW%XMFW51$ExU95uZW^*om-N15<zkbM_q@|8Ny4{r=Zni*kW+OIiqs~rYQezN>cp57`>+9?x7yLVmWE-BJJ)r%PwcKv&DS>CK6@X`YKhPqfJ`IUPBGxQhYa!1mB@U8tzg83{3Md3lUBM;$|Hd)#f-R|m;~>Kg&u|4-Mu`!_O#e77rF6fH1p*SB)p@1#)|5H&`l@L#%*^hd7zk{yA$Jd%A(3Nm<;BsJ0%H&QK2;zYW{5lY|v+S75R~{6vZI#32J?*IR6Uc&Y{D=^<PdT<NxdXF`4_dL=HOplPvEoy=46$J<f&20Xmq#97nwkvmsnxbCOydYxmt1lT!NTpyGq8L<$rc$wfuixv5WKXe{^=oeT5_#{sx0Ue~#@Md!v)fT+@t58V%AUP*tX)+wDIVW~+u$io<bQ*g%lPo-(g$g>gY;G_q)P*qb&2knMnamZu3H10%7c#CeM7xeD=-dEG}g_nzglX!$=_tERbzzX}))0NffPey~9dK=E3c8?qLRXq#3gZIvR@B`ckjHz;#>LT=&bZwwrW5nDD05>sus_#J8aTI6G;G?xp2>a1X#reZLj8<Ol;OTkbYJ}yepz3YSQ}B7k_I$rh5SD6Db)HWp=`4pP0R@~4NnZLr1;+AJ{|<|uFGfraWU=9Nc4V~-k*Bt4k2_{fkToOSeT-&2G4eMCJIe}6o}>b$2-b}WAV%Tu1aQN27iyl0)6}UuW9gH9R2-RhT!{x2B~&)D<n;n>yH2Nla)VI_i_BZ%mx?8ZUMan*dDmsx=mLI25@IQo#=<+WDbhaHUWzV0&{(k>&F{sQ4#SuNBSa7=+*;29y7fb$fNx|*FCwE(F`mxJG3`WQC{}1RS^m!<*xg2=2u*61L%Kz~8a<7EUNCg>VH1^cQb7Zy4~~T}-u32F$k74`#>U9ATj^SBxwqh`dSdd_gC;2)XZi99i0)>z7QgJy`!AWC+y(n7jNI@TzL04%O~7i?z*r0t#k0mAzr!U!5*~6}r1zsz<RZSJ2fCgS8~o5pQaPp|KqYpvN1`}HRKWYbSL9B@z}O5tv_wZ*3{jPuDi?2<iQ%3hj5;f-C|mzg#PoYJ4na?l5HcWyd$;UYJ#lwi!nqc?#JrJ@a&*5&LEQFkmzk^#^V`VcK3EDchiq|az+<!zBhH56S>@?~kidz`hlQX7t(2R0z433+T%NcPA~3Ao#sq7NvSgqM2;N-Nn>#L+Lc}x#XTHUr5l@(<1?0{{_siZ00H}Xg>t-&{dGv^v5f-h63uW{RS2mj1pMZImA>qDlOwASYf-bY097q1@$o3=C1HK&Kz%K7KWIwUBfGGk|Rl*4f3~?1V9g20c!=;-y%b6r?cSydpu$I=?%V)ds>O?<8LkcOqeN1VnnV<^sKx6Mk&L?imm_&rMI{;sFy+7v#_+`$Sh&HftyJdf3`F#*;SYq@gnv+N*)Xb-(d_-Q87br>~Y{uDmfkTwU>~KXl#3ta<*y}he*>L&sWH{gPpoL%YJd55zUO-+sja`76nKA?X(H6ym#l$~f$W(HoRB8r&p#C#BdbcfHT{nCWyr~X8f2^esupt|Y5YYRs6%ru1%>nt(wc4VpQ;C@CT<4ybu|%=2!mtaHYK=NimcmdIEwc0%LyoAsRplCg6Ir<53B$B9I;?q-oNsW(%D*)?TOfxZutw}t6p9r<ify5PSd5(qm8<fzx@mHrmiRCOx^E8=m6z;r46Q%%V3LWdfFAcl!$KNogcN@gQsI<Hm__F3eQJc4MVuu7ScO#u3QrV`pZ`awPNF#c(gMk2ER#_A6CIrF_(MlVg;<y@73f)6cm(9Eu%&1ELb(q^5)IrGY7w49UkEvZZnH8`q73byd=$Xdag>@bl_&fKR8a@Bh%*=&mAepEwmN^&1Jt-A=r-I{L!0`{w)ynS|3I}_3ArH|c2>SCZZRKH)(j9i$YIkT*&QaGGu;xvPvdfE4Gr}%pD}uMqqbCT$0i#8*zW9a$sg_Ymxyq{c(%_koTmpC^6==5opwHEwuVJao-q|TVwwkoMv9XPiDH#S@NfV}OO9c3`*k3{y-w#Z7tK8m2n+<W9SNYr#h8vJ$Q#5qG-~8909+9$9`*{(>%a)T7*i}3-*e^nPG&d=i`heC#D64XB0OqrXwGqOg-u`c;<6$1a=EASb_Hyd-tRmFX(;{~+f#DEw-((UHMdj&6b^NqQ|D7I5S}A!p#B1>1n*9rggU5>p}>={#L$7juq*2-vAk<#l2bf9LIYUQD_J<iWPx{zGM!EFpk}=V8h^wYH3Tfu3jzIyU}8^-BM1S&w>GHiKh28Jq&gWGOKpl_R~hEq18f#eNXE#WpD<H4u4x!Z4`=Z*LA~03jPwW$stmuPSD|Oc{iiY_Es4e`8rC_KN_x#9vDfl~6D7J$C&7Oo!%t#F8t6b+&@wk13R)R-IftA}>GLP+(*3Hb_w7ZuW)Z`)c_4xnYpo3TV+b#fk^3=)?Z!Ya$G7{8Z#>d|BbS7Zi&ntqOp~)5WSbQNkUF>6iEuW(b7@-wRy;9mxeoqL79AT=|6#$}w3D0#P|ek!4s2(K0->p3qi_24I~0zAAC0(xNVW#Hm+w!7SKuy*s%EAyJ~>3+4evV30tRFtrHZa>srT0JYeJD9aunO!*wKARK(8ePRcJ35Kvi<zb|f(yy_M~uwbsz&I6;NzV&b}HtcaXgF6=;@9A7dhHRO0p3V|AT_f;kDCZvxwI&H%vzil5DHP-Rf0GF_f)P3<17c>|{K|AHzr!gp0+icTKpRfBBcKRO1I&_ht{K{61ip}W`z<>b!f~lp{t88bbDUH_+2>@ac$so;+P<tmp+rmBG!K&1Mcyc7CHd{AM?K6Pa^)XU1IMZ@SmKd(_ZxDrpUn+MFm}V%vCE5D7-_W?j_~Be?I#5>tyoV5`?4TP#L6jX`!1xa9r8s32Te_ERBw%0(LI8cd_y@&YMLoYbj740flKAoEiqiudC;}Zb%WLrj6ZOBCH|yO4WObiNi1YHe6O5pWBzoKZf(QjGr(XkTzQ5CRGnAtlhB1bYI<XAD+>KJh1_TaAkK+pouSHe!&ix_Uchz**5ZhoRV+9~b&?U-rNxc{p+xH=^rWAj5sEWoSMaH;2&pXO<dQCI>iqQcz?1_`4N+EqY?4|6_NCVv(-Kh*sTnP#r9qolQuySJ7GS>+=!%D^fIOnP8fFZW*S;ypVPttD|BwGqJB|Gi=HJ(czYmA;uCmqeHQ7werrmKJA#RL{q%3Oiy)(&kmq*kYD!y|EEe5sgj*<o%&rDbmj>B(&qqj$UPIwX<W@}nyWg?R8Gvs>LGCe*b9tOMW$Apiuh@J%>&H?JD|-)NZyyaIuzouv&iVv3pg@Jgh0gQnId^z=#vFm9d=PZ!`-2f~p~9O1B$W|bIb@r@O-0SDg+HX7xd%v7&uynorjlgn&%r8ipAPNcfU>BL73LUlMy>PwQk#~X*FF$rvh2L$vI=a+ehVa^MkZOnd(=EH)`z}%Cs5ls8%^+^I!(dmREp1^tp;$lYIUSaLqN5~1n#7{$o_HHT|Z<E71L}4SzLvh_9)S&1o=V>*L=E2LxjOPT7+%G78GG#FZwE|NLJ0Y5|rFtHZP;^Ny+{0lTup0)K^SHZ&Wf%885SYl{6L%RHv)E_o0`&^a#X#HsD(8NPP+T_L<NELjE$2dfSK|HvnZ$M-CC6AnK(5PtQ#=+ZTr1xQI7P0*3JM$s8KcKs%B5n?0C;(>j0JS1DVydP!Mrv4r>An__>}Dl{}b#wF<11N%Zna#6mq(;FE@*OoD}EsNTd11RPMl?E|8m%znqP@bC<;>7WK+6spGo+j3FHYxU1Nra10-$G_3Rs>tz}D3sc5AC8dGjeDWm^L=>FsjRRw+r_VAzmR{=l(5_RQb|1~S91VbJ@@JX=4YN$)wM0lZhza}STg9}!pkhcZKGKoPoTO79uYR=oYO9t{<#;18(vVEe6i<MQ^+F<>WpqGI?2d>x92OC;gYuD)<)hKMnJNR=r;<Vs7-!jt+e5dCEjD6Nw2TnDIodq_X&AP5d3xD6!WA-l5jv-e$GbYY7%Fg^QJ65Kh)l2)<=ibJYp{Mh2at#LZrL4E)A3o0ctDYaRwJE)I)nSp^T|gPjaH-|S|M3px#6(1<+*~^ROqNE*)2`{%@HXKjL3x~@idACPSyi*>9J!l&aOt87eQJ<cEQ+QX{4GNBius%rn_rV)+R!6^w6+of0|2Sgyv8Rjp*<gBAsf*rgWT~@#g5W&|3JHW0)Rf-6@Bb?tDi}CAFZ5lE34TtQ~|H-*tvb8s9VofpPKRi?K6-poaVNz8{y*Ejdj=iDXa<a|EF@1y^=HF~gvD<@&M>4dUhBtG)tXU@vzn)&)xak#PB0hG_nP2K}Fw*FF&v^E<(hjn(;9=PAi7u502he|JX202tw?1oaUNlRXvXFxbW^CMv3kMsY#}cPLon3sG_$Ndr3Is|c)cC<X|Lg>WcrqXakx3xo)f0#F8yWI}R8nV}z(H2#g=lE|Sqnrd!lV#l+bGOlckaI0nC@k&ms`9AE|m)7Tib2cT~;q9&=c9WS~x}BO1=b^c(N^LW(Nhdwlx!Hq%>sS!;RVhHU+1ggBNNZsa&5cM$kv?oI5dmO2!ClZ{s6MAeYU3K~l8O&Iv-OrO@V<vVOdd%{eA^ycX9pd*fu6y0z;<CdtdHNg4V+PO7-A^I)+_St598w)h+-d+Cjx?kIU~oz0uy0H`Wj5|>Qz`emz{(<0ztxF6-6~${=El25pl{E0GSf8a9DWlVwB*vEb=&k@ej+r18L(%@>WKDW<luLBrohvpLnwH8QgWOOijucE(TSJDj@u`OMVWOp+<d;)2xqC>lXE=*N@N3-_E7xAx7StXm8w=8cfHW)Yw#8iwRcs4Fpk%k{z^wjy?wO@`6F=wT_O6b~=chqsr2SunZZfYHltfbHoE(3=_U`w`vK3j>R8UQwk{U45=?M)`C9i%;XSIj&=lVAakyiY4IpgVqy)<Wa{690~Gt9H2aFs{0e^amucZthRl(#P>RM+VW`e=q7u|{23O+FY#q#`3-6Tckq!WCXSve@PLS&j_i~$Be#Z<>67Vvye3U^I>(VWD1C03IKKMowS?#d^yls&L58&Z4m3}&Hc_)w@=@Yt2idux~OE(}+Qog2_@<im{??{5fQ}<M=lBXjIj2cVzm*r+=T8W`T77=A*IF%bu<{y?xwK=`Ou!-isWVpCx5H!x#QyOyN0~TfyHnRr$U}G9Gs5svgDk`QN5oVC}4%rFCoDsCAShNx$7lr=kDH??}k95xuYPCCe`~=-*AiTpY-LENf3Ef_K8zi_HGe8W?Xgwg~T&vc;f6CELfS$PdM<1G<wwL1^LY0sJ<{6_Gtxt1UHVUVZFc8NBZY{dOr3<J|mmD*9H7e%=0Zh7C(;GcFFQJW~hBuPtEKV>&Y>$%(EMa%j7x#708dFhyK^`K^G1#nfH#*KJ`Kq{BUsP-2>$r56<<TpVIiq3N=SvQXDDJhfPOs}(tnC3xC)In&qk6y$xgG>{mMWRV!K4T(FPeZOTLt2HCI!MkF-NaXsmdq#OJ(M=Jw!_1>#Fw0&ed^`eSvU=nO2E!Qx0lDOu!AC<G-jC9PMl0FYS^5*5qR*4cJ>IMiw%Kv9)s7P2F5Ju-UP5<)dp5!)_F0Ru$0jiRa&chH=maEK#`E6B`gYv+z{Xcd$ebl0q&;Zo)O{dXbCBWy?4#nvZ*Y-A;|USw|OVMVjE-O;~x=H)cuD+N>;js;J2ogj>bYMPq`>b`Cpu5VyDj6ui_+0ZJwDqEuJ;zZ6f83kleA2i{5*j`i%wUs&%_<oD?16%Ayl+@uY@?x7n#C$a~MALAn(o4h*lZ4?TahiH6;qYSPf0=N~RXjuZP_V)%8-~+kq1e1RfXYFo8ONt}wiqnQjBrYVfD644smJ~sK3IQ28c#p6ad1(X{%@YR?KtQ~|Dj(ShT+F9HMU-%Fel%i~*5l<!x#dnz&4#YWmST(K!<S@*I&B`(1wz4NFKG=CO>xB9u(7M8z3~fkc`9}I)(iLEsymR2I>ggWio|%GT*VC|q?QDqJ-|+&nshKDTv<6#KrTFW$2hC1l(5d+8SYpV-^AzwSi+2hc&KQ0X~=ggu+5kmh!Wriof1^icsbciABlgd<#^cV5`vZyi~?At>0SOpz0)e({=99}8`py)Q1{=?Mx)b|WhMb*L3T8)#l#OA_p*go<rqHj$kt>;GNKWlBM9Cvq)6O>#zaKRP|@K^Ueb<2G>RYF)oqC)S{87$ATlql%Z8)gH#e>VLU)+P0aPO9gGt<vM06^HBTjS9utN`a;(DE3hr*~1IB+UPLV{FDF=Pbj9P*hkZ`H;5?jF{8m9xVeus^Z`0)>zS(1eRW1k-?TB%RhO)PV`x^(-^{|3waN8LRsqkll($Q}rp4W8Jw}N)6&3qIEM+aT_q>Mv;-SHP}5^aUIOd0Gbxlh@l@=)t^74eM8*ucpN2tC&ZZNnaD7jbNpcmq0kS{voai`o+q%l=s#=Sa?wX?7=<J4_bS(ey<(L@W8mS*gw>%p4pdB)D?6qk_+YHnpN`#*8=aT1t07L$wf*1h&oup7X1o)1nS_8lfkQw;AI8MvO`BV1^_i27=F`Pdx%sz?Azwzv)rl=QW(s3R4pRaA9M%VQAW51WVN5#!?G35WWkw^3CHw_glFCp#4h175((yQs>D^m5`|bg>whkkg%eqxKPEy9Gf!Qdua*Cg43N__gbZwmlll3*?rwYduYbdMnj7T$+5n*2{K`SXc*nP*`-Q5!`NE@fppi3P0Enh9#KY4bM^QV2Cl%%|)qhL=->zA1%0YO}Nc*96fRdhXDs*u5e^`3Lgp?Hq&`rJzzhWIPZl@`I1D)`UZWMjkP7I^Ke^LI7Qbl9ZOxz>iy`pHaPDBtwrv35$dHK|iOA!Q$$ZbKrA%3e%j8-31POZU}6<j<+Ud}vd!E!@(QhI6V#bkH>pEg>mDMM6KJ1hR3<$@W-Hs2DCs$k^AyilZ4EO8=!COJTLj_MpItWrF75I|+D@7f<}Rlf&K%LRBc7&Sawsp_N%O`?*?BILA)ZC~{gQcwVIaV<lsA5?_40a0GMljj2tO%2O6<xl8Y^DWpuzKAX@?zg%9_7+WJ6uv<ZAr{uzrSulyiR7^!oRHKJ<Q?Wwhzy2`*=Z+l=8wDZjj|FU3+r2b`r9Mm2A5wX$aEM+Kj-g;KSU0!vRBLAhI{snJD`*fjF<w0^OW>$Ue{tZ9XA{%%q56Ew>rkn!*VV-T0Smo!7%2&!#i{39n4mS0g&r{B=#+*@`Vc_nQk|_dvyEE6O!o8+k8Eo~f+1|aem@cTdasOKqc9&2|6XeQR~-mR#>m^^J*|87@FdHb+?~sL2W0@d9q`oVOy%s+!xi|jvMLjR^HTcSL?E<wf0oA=k~fUpmntQFZ(=oSpw%FjkX*~2?N!eQ|HA#waAcVIh`#a@P`O3KAp|AySBJNkkdHti>$%TpT!0!{d*)vrO@MyaZLD2wFZ9dRHDi0(&=kw>=jg5vNTEzkQL&bcj$dBPcK=#ev5H>XUtZhSBLF<`JBlxITi>iYbvD(nk}#P2#<(r8jpAiApa+DjqFK1@QAvZ5=VA>h<oPJtuMMul$<o?If|+0N6$NnSH#W7p5=w;?M{|W0_Me4?obzp-m+%fZ5Vq_0OlIT#d9uL_w%6b<>qCp_LW=_cGuvfkTfai;s-M+KmOAN)ItXNj-5Hwgp>J9`vu`Y%z%Lxzt^%iS+R*Ik<P6S?h8MX$1nJk{#4pX7Qa^halcDRyUE8@+Mv>)=Y^tG7-}G?DQ2wJnKaoGPkWi(+aF!<F^*(sfWsZ3yzCmgP=cm!TiCtwgrfFp*Aqsh%n)T_QTGYF0j<l)`Zwgjs5zLG=TKw1RiE<;}5*YihxRwm$&WEUBQ5GZfZWj<*4T_0nZ--I-3;|Wj%pN_xxfDjOIzc%tERuO7ByLZjg(IP>`$GzG=hK11D*PgO!bHh9NXbd0eN}olv%lM)D1_8lGjtIkBe%gk07QX0Pq1;A%KVNDwpX=nkghoe@gEz{;$jLrkbw{36&u=(v>sa37(9RdF!w{5ZqjN)sUdiqxv$aMd}I&zjNB46*b!6k_v3n(zvgKCH{-z*9ylu1+<L<)PGEA*zPT=EC*31mM`H?$ezmeyAZVXfsYT|#MEiM%P}Oqy(Wvy}`{tsAjP-l-@uQFU=FF~3WEJoJM$J+#TpjsI`N~bm&n{d65WV<#Oiv-}&OWcE4bR?J^QMjvd@$}Nc%+u|!jo~v1sln6i<UO)BE`#x3Pr_Sn=7jb=B<%ps{?j=CZD8}DP$QZaG-C<#<ywt<#!%x>pOn_Vkb(S16PwkCOue>6-?_r*)RP5x!{dhcB@9`B-^Ag%&@~~&|s0GONZW|6D+{1Xw*}<(B?y{gi`goQH~6NDg_l0YWs-80RuWa2LMT^HWAudUEXFEV?HFYV0k{h1j^(W8iC{Ffp{Omx>2~n6#ErvXKLFE;n)dNB-=(Y3>vJ5m#I&y^~s8oOw6caT-l5XZtErIAW)*1Mtu%Ex`U4Gmk2b}$SHadCo8Di_4wt+nn@vU)cDng(*#JBc~!_sZ!(F?2pehs8C*gu{eG4h&t_x-JHi&gIem~gzCdB&vwZfrVv5@OK4x7CRX!kMs5hwgQz7pq@JciZyXt~Bs2THUFtU9Zvy<<>b_WSm#sbC#gg_1=jh4!Onybv%<b;PQbV?D6dNKq-s*kc5=6F7sD<<Y1+kVN8=AKp&8S%lXOv)4x3&oN!8SOjSOkWT?I;fy%fjx?pI?V!#&R{lOB^fc4six|!<bfFwP_H)C70M?JR$21u+^DEl9iXsJ5DCApK|ofbYTw013;@naw`sIF3GjWuL%F&acgkkjZS31nIX)cVUSo&O!kT>0+hUB`C1G<lhtzJ*t$n&F(I1etG_e)RkALU!*gZR?OwTRHPZ|=T!xVg#z;t@Lth0|+M5iZ{2aMu17_6+L493~fqzG9CZ^S)iiq@kPjN#<cih?5K8b%kQAi5b$zXTo+EX29HCn44=#L^&$Ci7%Jbwx4)gw;-Apf7i!tfzQ!p;ULovwu92TTF$Q_bPT+$7P(dui0Ou;26NN@ai?|0P+@-bsehJ(y|)lO((dw3>AGcFk8V!)FEFE0en002}q+jFGXK^E88HIi+9E;W^aA1u01K7>eOb-HHB0Ma(4c3H5X_Lgn+OUT!aG@mNz?Nm>QCa!*|e1uJJ4aU3Uv@AR$VgtOOAUsnhlJ5v2;@00ff1%j!b5>%r0*%nym|_aaJ2VmwQug*a3<2Mr!`8s>jw)3=p0Qkr98`=MU_q6S0yZS7G*q7MPxqeYbs$#3wwOp3DFP1Ew6N$0_YMCs=l8rqhqp&%PxnUP7rh=*{|r?l3VhrF`bb{fEns!kKQwGE*WC$dTsf;s?a9ps<2i!Po2AEZTe;uaf*q|c)RbSEsI8Y%`8N%a!<(V`IeW2Ca$pDtKOHGdqo+B{uDGWeocPX6{<U)(S{wS1}a4idDPV2KA!+}LD;-b_iNnJCP#DN=H}xc5A_EbpGQF2lv`nU`!<xrsRS31{n^n&0|^50T%nY^R5$4;l$@FIqYb6}U7!up$UE9&HDV3>gBd<wz$guuQ29*}JPn1TmYXXGb8~(xJy}fUcizl$4p7<;jQ!*x=%y(w}1g;9Oz?lmfE?9i9#*oucb+x6T(G5>PmFhQwz@;x=Hug9ielr3u{RhhLx&2c*}A+z2UTG3x=qWRNV31%?$Ebtshpnf0PZD4G|KhXTR_@iImxWbj$mhhhnk>Bzje-=^G-PPxAwFHnhyzqgj2oW8E@-+go2$jRGHxjAQaxvo8P!}NE_&H1*kUFBYFm31a^YA!qfvZp7OJji{v$;<u7&gtte(-U1iceQWZ+BN5GtPE4RyRmng?Cr9BbN0*Hc7Mx#Wro|_(uS;xkGqKZpS~lX%Gyf&Y`AilA!oV9kLk;td23lO>dc;m#~w*|BHjgt#6(1HGz0uGJcf?~qHZz_C9m2t??k0qs3t2n>uoHMl>r*ZHjL~kr{*;q{1_U4fDTZLAw5_FI5u)a5<q&Z8P15L1Rp~c6BCn+gg|v2Dyz3<-~G&riw*<{9uP!ysQ+{NzVouWrs~_=TJ?T(%5C+#x=#0R&j3LxA}gA1Y(dy4CzSC8)dHy2xN~lmL!ukyC<{@6LN?2?F|`z{8ZDi80R&ZslRU}QZjRc?HH(krSM%|BF;9zM^Px$$)>6w|sihjSiss{SY<y@Qd}uhBV^uXL{_$A7xOV5>w$2`+ahVxu8VATGH{NPkBi`=ZL#S(X%+|O2*1!<`j0KjPy8F&f^yVD%dp5tfI&S|CtKQMpu6bjJ?%!tTb|1RAF)q;F-EO=6ZqC_7RHo0$6XD3Wp-M#7k|c;iNHS9fWH;-%r53cXv}j0JEF7Af$Fh_YssKHx4+mx=6-pk6B<Y`-toH!GMk8y0odHX!&*bE0qn2+{KFU;jO~s~qX<{;vr*^}@(HQVahP7HX8_r1h7^&uInvkOl990dRq@cmfG))Rht%gI_QmQkfSy;?47SpsG`|!m@$_uqH3WK5Y(NUw7k}f=jCvhxQDJUv0OBbZ2sZncX^CGz5b9kC25oWnaBob1yd?p$tg@oV=33;5=$>EG%1Q1XP=&jWfp}}DxOHyE?rPk;|HE5R6fatIg7BaGU;Ru;`iUKba7zGTtJP3ydltd89azX-$LV={DGa`L1Kqe%VS{Ou$*Rgz{@?i}OC58P)pkPd3;0TDPq8H_(GfhevJT?zDt?NMsds8Y%DpO&S;8{U)LuND#VRt4|w1YtCp$_$~ukybpu7y+0W^9c$CzzXEvuSo(^Ys9ITy}=Oai6y*H+l1F+lS6-W^!wHGBTVga3b+_yP*LzO>RmS<&+-Y$luwFnci8&lu0c<TUmj-bf91SWychaU8jLtHj!_qqujhT(;qyxH=E{WG+-P>B6Y3UygAX#6MJWO+-9fKiYXoXA(tO*BIeb0%pK=YtK-HLP5q(avD4{*dRoo=#ovsKjE9T|MAfCZQ0QI$4}L<<(G@Lzn>I8^9*<|jgYijZ2fe6m`|R{=nF(4{OzfzbpnzbY;G1!wkgK3QYLN~dB`y@WAFy*VF@aIQfXBjuVxnU)A<^+Du$bsjBv3#Jj0FcGTr74%!cjd`K3YEXQ1M{wZWKerXN9DSP6mT{1td&R*;5FGHbVFmEPfITA4bNSSX}Ws4-W<|G9EBeNfhXyhyX3{r{GB@pwU|<2{a_Md>#Xf#(FIu(S(to-_)6#>ow59xIlNz*68S78zvPSmA$(){)U)~3}cwldTM1n9=p_-XLD@T!qI9-uvS!qhe9n3CPSl4Bwp2W^+<+<L}i|c)2O$R7FINvt}Lvmq_9Gg86gNhh0Nn1ksis4hzY+)(&NYt0FjYMfvopLJ|>@)3pIiZK?%khG2v)V-V;fpk&1<a!cqzX2#U!Tz*IDrn+B}Gg<=?*1<6E0$r3coW34a`4*(kq6c8Q=&%#i6AQr|$0pXHi7#<Af<V0c{8Uh^-N?sVo$jEvl80#^hWI&iZGWL4M_}Q-}Gi(^vo~5pC$ubwOvR#^vIhVIE-k|>f;2?QoKKy!Fb`Gdcq7u=$sqQeM;_#w)an>49YjGNAyoZ5Ek<VKv>_hrEd879+QVMaiur8#NlM{{NWHb^3g;awE8X7Bug)Ciok^qnoRUzO+O(3B+3aLJL9wZPXBqYy-B!sQJtTkG2pExBcO6q0JI4D}rRM~2{K`&p+)--LDqSR1gz$e17@hqolnw%}3x@8zRHdd$1GH@mq62c#33gn?tkOm40Kp>Gzjar_gUPfzqSV$AH0QvARc^`~{k;-la2BI(`3Zs{ikjqF&!GqXj`PTAyE*{Bgk-!2{3~->OWwl6PVJsdOA<YP~VfIiE8QDfLGJd)QGx|#D!e0xW=SfDx(Pa!Gm5H!23cO5u@lduK3G*OH_&B@?@!?u4q)aXxKqV<7n3YS{T2AqjOoYh40T01?S&gHPGdVz+hNC?5Og>&K+sLK#GmoJidkh)ru{V0AEM2H$o8lCPr`DvFM81`V=A7L$KkRfpT}#zvx9{>%6pD(2hLgHMS@kw1D9dE2Y=9q`4;J#?N(je>D1mxN{wV2sS?RK-l2=mlDZ+duDF!1DmIeuHIaqx_3&VeLD$7k~D;K)>+LgM0AxfB(^(;9HJ)J}BlAH5(-Q;D))t1<j-&ZbbL+ys0x{S=vdSzp$if+9rdpcxa$G)4r=#ROb4L{qnKiwv)H`b=?8rhv|?4CE96(747+t;pC=4W-<K9{@sZo_o-Z{1IB#(r<z{#`bQ`q}Mpo3A6TH+9bCZ2Ib6|Jx>SHoB@?ZCmSa)^_R^n|9;x;$t#%Tz0+g`|t1@72P`K{8#ke*IlQ*yZr9$E!CA**Y{oT`uk$KHgrelwsD;IW^+Vc%w(_2`kCC=k$LOp{)@W(_>S#bYGcD+#B`t7jhAbBCKh8NBMV-1LdZ>Bm%pvU_2qB$<we(cIUPHrYdT&2Pj|j;JKeSR_HVn(>FCWJa=-U>YyFPdp510@qI1r<^mnddvRiljh7Ma}ZJF6vek%Sas!Mdo)-Ol*rjB?2^Kl=Ms6{Gb|9H5^cF{Cd<Pq{vGe%q>bF=e)_bPV3dsa>M<(#{}Hm@$bb~7t)a&lvCYwTRNSKn84H&<Jkx1Ig58~W?2)6d7%#@u+Fz1wed%v453C;BAjdw4{CIYSuwjzn4Ay3kZpcIE1ZE*(i4V#D3ZrJH|qm(sTXRn`5wZ)0Tlo>at_Ez7BA%gWX$TwY$-F>5P(v9)aHlHq=~mcH(A+x@k*e)q~OyJduqT`*b|nwR*fv=!^Lj0gY%Kms#z7$6#uM<g<dG|i$oY<?62OHxTr!=nf(5*6b~2xKsWi~<N07y%j>O&AaW{<4+{cnqEK$lcW(zRYrY<=*gMVmyaeh<m;2V{hPV2hhN`09dv{0IRYx9HMncPl;73aF6l)hZF?5Egk*pU4U#}h+w#e{M9lr5ppE+3G@{8tMNMOnOnp+F5P~SHo1T>{y>0B)e!R#%Qg#ra=Q(*5GyxDqZru0^P>SejT#+aNuwvs-XV!I(TCTd?qR@9N6GQv8}kWia0H-nQtmmUpwA3{8NU}$M_?8Nm|j5w1XX~Ec)2}d?qopIaM{3rG&SQ$hD3OsW)c~JZ*`eulp+w~tyOP^0Ae0ojJ$x^t@=O#-Ix@9jAg_O$*8Q+#PRArW;ScuJ{oJD+s?FMSUV=a6z^)5lgB0NXNL&)b-EH2Kx6sz8Ud^1aW<RgG9ZVcsSe;u_clBN0GhS?imT3++|PC5)FAA?<7<u3RcZtVknsNomqWEpWaEPAkg>P{D(WYf0Oh*w04h&kyEkBM%V|P`H$k?#k*@ILaR!1KQe;Y`c<CQi>;lLc=Mkj=q-a3n|GnFdozeROffW+#$d@vM9tWuW?J%!@z~Qx|s@9A;J<&>zSM%VXE(VICxIB?6gAM2YgPuPK{qVH^qh(E1I7<-br`IMBNpE+syq*qXz&qwPDmf+W<x*DW7#f{MQKkP4Y4tBhpzNF0mHu+BUv)@|f8kC8SEjQpOO)T(pJ1-0Mc>r$McY|{>o$~5bMX~Z6&$l9gPb-<p}n5yz{fKaa!YtCV&PszbtO}^yH|Mc9?yI@*Qar2COF_?G1`i{NiFb_l4!FwG1+)?@@10Ha3U7Y`}!!5ZW-4-iX(RtWg=emsq9-X!S_=-+9aEaJ?zzHtZjY}44Ph7!c+(z<@hqJ-U&`9bp^0UB6Jp{q97n)T{jKqFb!&22Bm4z7-<Lw7lfH43R{pY%1ijiEe-2Uv?x)@!|G!N8O4bXOTh}sDvtpal}w-p)1Ra`o(>SoGwI=`T$)GlL+ld2)b#863Va!ni1R_H7@1F)2bl*MCJJCSmRx7FvP&xbM@wWx<_if5=B&mF?JHgly3peLP?f##vvz<GI_%ToP7j9zz2UA*jgyFIYXU!IYm`OK`ApO3t^000(!ydv2Va4eSUd4c>1T=WS#S=H1bsd0q&YaKh%!iN>!>xHOvY(Q!^2E;1aw~FtUQdB9<P>?uY6OORD6H<wwAUe0_*C;PzI6*-qG9%wnl5{2@q@hmi4+-<58ff-&)hx$&J;K8&+)h4u!|cw8QktI$DQnd_qSuvMEV!`iBj@Spi~hY)9Mw+)})COTsP+54&?;cVIc-$|R*^3ta_^sGP>^z$FOMuP;Ce-W%j^p2aafX!Gx5vXu4`>SKjFX|Gp>L>_rR_Ywp%inDM?SMd8K_EIhM^euyRl@UvbX8*2QDDGLS2sP@=gDVcLpYhw+tNuM-Y$b}9i$<gRyPm7-2$8t(c5zT??@J&J=BMN;LiaPn$m;QqEsvu^;Pa<s24IHC=0-gu0t6$tT*&lPFfaNMd`FLcE;Wbv&}aEl4R;Gc_Gdu+=xzKR_hCYFo5fHNiAyXqkNSjf<raB|jVrkKs2e3RUPN^%b)3V{4zJ8splEH{$}w_C;@G#L`~9f?LdICof6TmoW57yV3SekywX$~hd^fm}+)@@nl>pGc=BMcPkn2)JNd#|Z41jmiFkAnl47i6J+1{P;Y6nqwjCH51VF#A3Q%Wquf`l(n6=a=?%T$6KZ94uQ7tF6axiM~7-Yk*;*w|m%BGI5D=>Apu(om#e0wKf{=f97`(b+W9mTDFj4h4-IK*pp;5=!oNcgi4Q8GUf<PktSgas6P#e9v9<dyA+%GI6h#|8Z{rF?EImdN{oUAPnYu|Mo^%%ps2Dg=+Yp#ddF=ooB4W-s=K4t%p-g3<6nGx$8t%Npb@n0cBFYVV>omp$A?o)kXCqBn}$4uQkLR(L+eoN*#)3AjNJx%dERdszBT4GP+&}_;k;}gzPI-BRjORhrb-fmQ>)+cB~FXqho@*^UbshF=yCc*6;eDEO4kVVZQwP5FA>(uk%5ClfsZF!+Inqf&TNJD~Y}qQN)MaWjCQt&M+!=gacG<fjb2|(dR!|qiM}qMx0S`$zG~;J=|yw(nK698XH@3g+nrv26VAROz_S=WqF*Qjo{M;POxa|XN=XHuzY;e`n{&4;)oC=f2Wy%abWV39y!vatgQMrMmkhLgoV<Ij0hyfJUTi!6Ylu=hD79KRx?a`8<cCy332RUN{|l&sxHWCSyj7et{N<uYaORQ9+;z^E{!O(2GIn<6v0@TI@Z+Z!h}+%4*jrPWh^bIC1SxR$QLy=?&@!gxe@GER_5^gx{jB%jdLS^G;bg~kT)97OKZ>18l&He&1yUEhFdWJM9lv~J1Q|q$$2zjy%QU!cMAuGDEBVdf0VT*{}9)n&;Ep$adLVrRV$fcp$@Tx$@!~Dd~|DZ!SS^Ei7ZUbAmpn&{I|!0fkI%!*j#+5{owI7H>N=;XTN>b*^XqH?}l!6zESc9>IrhO;M7t_p=L|+#)$QvC}8{+sUNW_h1K0N;G5^YR7p9tplH;LR4$=S+W2xtbOqQ!YH1&I4*gd|5ZC}S41WXMZ^XiwwdR@?8KN_soEp3`Ub>7kTu5GG<JaW=CwH{qI`Zt$eic8&qOT1lze`>pzP!<8;W?=D#ShuS%^fW!Z9#r<NoMl{^*_F-U<1-zPPmv+xh~x{aw`A@f++CJZ?iW94<4qm&qt~#+NiN|o?K;Ow-8~fol|gz`lf*%w5v*P3x*KCcJ?rhznX1n+JT-gQI&0<7IIhcCxN~vY;&;36T_$cHRe^R!;w(n=T7f<h?ZKFjt^F>V>oq(i2}Kp@apiO&@u+4Yzf^rlm&i;f)}O=Q)?#d`xMC>cq4EV^aX=XOahk`<G3sW&)wXtx8KaG!WbP}US;Bc;@B^B;6E*a00W((GWGY6Lm+<Op0R9>qOslVKdBL6za%YhX||>w7!}A%v)3DRUtF5aPeN>tcw!;7i4o#Z*$z3I2phTf7A8m>&-k`FmVt3xcG^Jo-D8^Ik9C!b;3<(fpJQq^ZF75cY1X8Av}QhVYP$)KCZ>7P%gn%J27mVf6Znf8o1n}RgBwxA>8C_r(Xb>~sv#xkB!a0|qvc3Z6<C@fM9%lNjF`0yu3awYdC;(FySGh?6iy*1^wate9Sq9zD`KX!4MM<Dy=!T+zeh<wF3a{=N{=zG;8F%^aml`1JN&@_N*Hv+LJ@!}e#m2~S`VyNLEpS3Tde}XbqGzaha~KrS8-<E&0RUrDxfR{W4U7NQd8*wl5qk8sX}GVgC3aQ4O!O-89AH`%{`-ZR*GlFFLjTKi*6qg<OzSm=usIPA80j=C`?p^M<G*{o`u4_2!dGeP&A`~ela1Q>yRX!^3Qe~sVM@X!61ZGSOkuw3`gHGCly1OeVm_L3>K9!3ATe$pREDv)lqxoNgJzk8AaFV67zRNa>ke?+sM^NhD-9JzvYE)!^k}8?%HW8j98?ljn#14Ee&=4HRSO32Eh1+JpwL5ChEiT1-e4&I%7i9j|Ov)*c><1u}GF;`85!^pPwx};gGG0->FY_#@UMcLa+`!VNg&nA|sL^aUVcrMz+!pjz?(8*<|QiRK?whw_@A_iy8rE$q4FFr}=1|KLj^Ny3$@M?bM7~4aJNytmu>~`x<H=6tJxkjJ1rBW97prh26~{x$kyW=p3a=ZXIuH7{&^}H`0FSA=>%7^AChV&<pE@uuo$nH%||g)Eue`G|}Gx2c~Kpm117u^ClG{dk|xZlya58ZY(t>n3XXii0-yX`_e!Z{qeiG?mF*fW>(r65VtEryTbr<gB?HQ#bFk|Ng?s%3lMZ-ryyzHrO9PqO{*?~GP2t%!^kf4!!cwzgeu0`&j@rX!OI8^%_KRKQ^Z}SrzB)#Xylx=y^Oec((|XwL+h!`t01kN=gPywM^N^#pU*?OkO*ozSC~zM;KsRijNtB`L|fR>a3<Z5F$$7hspJ-lWl=R~U2jAzhWehL(egq?)HASH81X>GaJzr*TP^Q5L1Bae)$ob)z=6%p<*Iyx0t4N%fi9dp9lxjhrofm(JS!7Cb5RL4gc-|2mJ3998$!t?y$3lD2X6(sOM=l28b6h<v%_5~0}w~NzVrYGT8)Nq*_uvCoiS(YCp!Z9&;Y+fxV_qfiBUGTTei0hDh!&_K^5cd?^2{ok#Vj&^<&kq8=W3i@h0yZ2gKwFkBW7VKJj3CW@A9B?N+F84ZK3?v(IqNb_}qn9hZlQMD9bfF7`QYW}e7LD*f<AB_rW8sEC%Bmt1yd!@1O2p(J$TXGEo>@TOY$4j7bSW5ywVv`JkIjoGJs!ccQ3rmu+4N_nn^R+`3$gACm22Mn+;weq0dRKbAms?r*)Ng`AA2BqJDtxKa2$Wx%YocK}3mc%Wr7qaA>>;!@owA~r-SANT7*Xc!lD%J~nxd0)Zf@{pP>oCa<d*>Zy$Y{YCx76lGI|dm)(4nKj42nTD>P_ngbM~E;C}lG>xH-E_2az=x8Z(4eQ?XQ@TNn0k|Be<aVvCxS648iH%q;$ijIu$V)?w&9$iFh5^crq;Fl*Lggqh7*Frb>5$clBTXGG1BS)lnd6g@}}jJD#7u<}&u(Uz>>Df+}ntsOEs1<4%#BD6^`1p!_bUT9l1lEUM9m|TD}?xNT_k*d*|NfZG*|6BXkA{$e<5!sb>LlE=8Q+2X$TCaMN==VxuEMZ={#eq&AY=t}!WZ)jzmB#t)A>3k<Eh0PqPK6}}dIlVTSngx~<lwqbC-XbE0AQ?qb*DW;7(F^CIdX+nx9FlUn>kTCg?C^JG(MYbiV9Se(%n@=%zr<t-#UiW7=cIkLxuY}DppaE0*EYtr6^71uTOE^hK{RT3By<%C&WNjj1N3VncMD$$Fnpbmjk%KT?Mc8UKZVMw(orOyeBnfRomUYS#g3Z%vjERCR;lFR*T(xDjD{MU)pCcP3RuvM-GHU{l>WQoulYL?2Cg+^=H7UBMrqUwbe-MN@1t#a?n-C!6&l-5t;_{=1D?Ahz@&Qo^AJV6PfjR%=+hLqh)aEMLFgxiiAkh*vLXbNDj0flq+-j1d)sv(~=#OM5^0hr^hEyS<)`<8K{>mv`V*m@|VCsqG+QqLEdLX5JBg9`-5PzL|}6K#{Llk^Nh26`~1QI>Rg8k+MyBr(DBM?yCxiF)8x!BgPKbuUU)d71KefLVTo%BwYWjqv<9A5(You*>J-pfpYd}2OxA#N&}R)2oX{<-v~>>m6w+;1?8b%|`sW&jteQiBWi;!Z3d{e(wn{vYW*9g*gbVjZMZn0Nf7PRyu#CBBW0j^G&Xz}PfkOrp#Ms)5X<fVnGPf~ipNUP_#|<W6+{wuT3A7`#F2eRu6M*LH_-_c7cP7oX6>V>>E6U+z4VWT)aljW4`lANc1zID}A#x7~C3JjRLHlhcL20e+JA?P*4#0M7unXiG|0LtHVIYnblnS45fdhev8D@w))087vOp=69DIM=!LThqjKLV=xq+gHZg#J=a_)g;!_Gge1-%*aGoIIdI0mTGHB5;oiQb_5>s>;oPiY2RYv`=MDDS;rSkhdP&DUVMru(>LjdY?)|$#l1va6sV;>n#jWTz|iQnuw`WgH5BpLbyC&*Eko4%M{U~pC>sLVjf{btOSUK5eIX}kXcs2&_af8EuQ?Q-qUCHCcJ34r0%Ip>|lT*c$K4rC!>+kKM?3Kf}C_Yq?zgc;Fh+HUfk+*hZZWX%1+$a{E;L3@uaLdHb;qa!WgA94TJY)1>d&wCR@odR+fRecvYNt$Gl4_9)3$M(oC&Kz|0ZktSB^?hP&jjP+FRlHcy#+R-w#FaNtUdVzi>=8et}3>MQpZtsBD!y9fk`kfQ5=uQi7cR2LbsS=#C)M58$ll0hJS7d~dGcq$B~Ja)8bm1J)sP2G^XUb&3klBin+@;pLof`>%#{q15188fgwNj|_+mE@N=E+aO3waPVHZuurwe$b2b45g~)x6jO9G>Rn?gfCM-R~vmI-qsY`RypOBy5<z6L$;T}D4bCpHfM>ZSMJ)~Z+YWRp!caj_)qP$8#fp(#7Iwucqqoa!7Z#!=2R^2Pz=lpOdp~@kyTvN3J?m+dZhSP^=>%x=59F1+Xr0*Mmc{nG7TAnq$WMt&?K?TQ7qP+GNE%jC?Ly-D&ipFW;U<AF{*FzE0lf|Y+FnYY@Rq4X*IutI{!dqvlNnp^YVC%Xk_tj{wPeX^(;>{%*#Y;BC>*Gp>`VLIo47w=f#hUA9z>V(-y}-)!fhVUZXZcX+(<1y#SP){ij~BPf`3Ef3eYYDXwkbY*<&%UJQLb#sKp$ftGvPLm^e&xrP4(3QEnX7zPp<6`MutOj~Ro?2YePAe$3Vb=WW^(vkR^C~;9(WC;Z{Zo>~SaMv*)3A%=U#;|_9s~=ZM`wgRutNb#+lNM#0)#5O|F-?-uRM4TPp154~-i1u4z(`}?Cq$|gZ_Z+P^(X;Oa77Nm;}JltAUA>QvIN(WniKrP%mz-`^W8jZ7Ou5jI#q;_92WiBoiQbhJ+!7Nvt$d*!V)~QKa@QvL77_T0BxL1P)TQ$1#^?w6SceL9mm<Q`GE)A5_Cg}Ktsrq|M~!MX*0^moOtK|Gu?yZa#-Cb%-GK|UfPY{8J=Ce{}Zhn=&$FncuDIiu8_0eYhYnMArlw=Ovj261A9w>@CH_TUR`2HC9o|{`?CCb9|D$fVTCA>kz2u5c>GbDT3od}Ay|Xpv&|6HFBJd1uu$3}6$-J~uI8s)mcM05-?R&fZ14g1A~bWU^~W`Z0{nfYdZ0GQ9l1IH2vRH<Ji_Ga9MG1=ha#Ti+xHNEnJAk-gAt3dGa;lYP)G;eTcx3uGInFvGzf%;pWWAm3DD4Rj?jch7j+B`$f%@<Ri6RJo-mIRTAT`tYHkLOxA6}y>%y-YxJy@Lks<yEpc5sekiHiPmg`qr4KV#Q=4zbNRoQXYTEtk0e~#MNr-XExq9oG>{*$|Lu}~!R^&<5#DJwbengWb6+-#g_CFw=yFU^R<r$&q{jqO%@u?8wnL{2bGU}d7by-?OSZW#bDx^TzA0kwSmpN4}Xb-;ek3?&?0g77RU0sI?h9{NRJn#6OvuoIJBrxbp+BR%|o>-ca<Mn}sftGaXy%*siE&q4joT$n#81UAPcWspyZ5(62Ev2|QG4aL|dk(-mX;VnwGIOipE22_2y%%e>4^G}n+(ao35pIjQu>BMz7#xYat1jb!gJZwRJ!XRGLmeAE9W@}|1F{w_Vp-Dy_OJGuTl2cb`a}pEHEhk4y83j)fxjC4}ER@=V^hoISDob!ax4INdQC<BjOf(G)NLRovY3*AFTY2plFA+GWG3bCk-63O(Nr5UU<JN1)j?Zzh9c{-g%XwzFn@}VKrMqxH$sDiUBVFBH91)W_oZbv)thDv|qVNWb@c%w3U$)Xg&@pw9+o(29^?@QvlcUr=l&|(A9GsX4Co-38zL#ZP@3hP7F;=47bTZ+&(1x4w5xEbg$ET203U_Py+ct})mjxsfP&fjtF+PFN460#pR#2F?JbpgZW~cCgQ<~Y9-vw&jPJZKUwl2H-Z#kkk36m2Aj{LE(lT>Ck&@5#rLx_6(GMI3Q6Hws+F#-_+0`kDaYOheNi#qVaba4=NJMssM*wQrk=5nHlHX)+AU!^;@c9P;Nny@@@Z;xlUyNN)=Gkt=)Wg`<U!oBFX|2#oysIqvWD*2IOUQAcS7i)SmhKX-Nsj{oR^c|5J5X)!;6vABA0@l?wVp9}bBGB>Jb+0NeL?|Rv_UFYH)7<AL0+Sm*;B@!Z3Vw1r##XI{55We2aC&iF8<Fy%jn{Q8TrcNWX_WZO_yx_1I_Kxe((($Km4*<DF#F<MRt>xO>XF|flV-lYM}GpEB^$>}?72f3yMfQznT%r<Z_or2AHF6;B2RUqgI{C(#AK;;&m?<p^W0l@j+^|t&a>$5c1!?^%}NpvDZz|2cvLe4%J@PSJp>0%&hpO2P#ze%8zKN)dO^n{Qht<p{QD~O!6Z~4uKavh6a(RFdt91Zm{0<ZSqKS19lVMQe1oth55yui4MAUYgA#6F^#`wjL_&V>-@k`aC|zhYil_=KEb%1hY1`(E6t3i1&DBM<JoO$qF1T_rtBphrL2=*c;LzhI4dU+~r#h8Mg4#0pv7pfPN{(H5*HTRRjzf^K0V21ZyURk0@0#n@s)&I7X0EZ33DFM~c0Vyd74>X^%QPDnk?JkLt<11pcu<?tih5Y2p?iyEo&>?%3XOK@wf;G+&f;!HK{udh!1?AbUS^${CV3Sk538n3xUAC%MVlz|X{CMUyaWFXw1~pCe@K)UF}flAdQ=itp%hw#jEbNniU~2bd!8(>4ZoF|7w5*36cW57X09!Msrm#8eb{{S<cFk+iL|lxI_lAQ2YYZXxlD-lyBvN(YVltD8N2}y6Y1TB-X$5I-c&ZE;L-t=taJ41WzsT6Ldn5IgLqp^Qxj<55>61Jaa0BkbIf>bXAUL82|slPe*V?woO?4PmMG>S2@8=?!Xa(UT~lYbM<U`78h<rk2n11cN^L-3ou98=<Z5kJU0^Av*3B6ml)>iG@IsxtxL2uEdrhRm2q~^y7m~j@X%G?WhGAzpYmu~Te*%7*f6Aqp(yia`*QzTp>FntJWZSaA70S+9XiAWzIvo6s>D3$rsO0^p;MU*|S(8jz9t>JCUpG%wp2+~)NaX3ZQZXK*D1Fe_hxi=hgJI`FT;vtE62gpYhgZb5j#_6+<t<f~o8$G)KrH|mWFNZ75RoY1o|g#_30ZctxNh!qy7|*xA!9f3&J(!mF;bfz{er@zRfUGeh?`s0ozSX^Dami$ssI%TqJ|2Qcr_V*qpbdk(aqw>GV-CvLzE^KDl_oqEf72a;h`g-q7e{&(ih7Wl`+fZ(>zCQ{FNAjFY1eU79ECdmA;&XxeZ9&C{dgqE`N1Ox%FBpnF*Gyj}v*g#-SW-y?$p^HV_*C(@Jm@eOC(s2L-L|+5`l=n>!>ehP)%qdw&@nx!YR~M3^BWn=eM!vNSnrT;g-U4VZEk#OB2HH5g}<g$arRRBA$HcCckduLIp-<91VJ^uMg;7g#%88;iC_(1ulN<#zbC4E7ji6NLqoER4qC5ORJemiS0tfxqoLl?{=;i4xp5(A+SPZeo$7l5b@%ozwlAoQMT4WT2%0R_OwqayUbr*2vUk0KEM38~f`0tpo}hz=eN8O&n2x1sDm;3{V4l_y$qCty<sXOmqBQIG!3Et8>rb+Q%l&M;OXs<Y)^sq-ojEA^qXk5a$m@EjhrlmKAY$D0m~y*XQ$x$B(fbHE}-Erc@;s+Yx=mV~t@6gLJ$)s1-;fMev%L^~SRTPd75A9qf;#*b!dMFzHTtTXBm!CAEI{NtS*(-U=zH>~-nd>n}30RpFc(6bla(47YU|Vtl!EqN0NDzV~3?$3Tp);(SR2`}-YGFo&Hmj7*dHP;3rBM501kGg|eY)}}cP4fmi!=QNC!s#)hrEY1CAZL;%h)$mn`wT1Y0;!+72y9(XvdQo=a2iYogD>mjCTo4fAi=U6^tK)x0eLtmiIl&ME()@FI%LEC<Ff@w~&L}bka{j_cDnj3mR_KTC>4fAUAkoVbX!B<nxDG@7hxH;rcc^=9-P6}NcZZmF;Zl8Poy*h289p-K0Xl8w=Dt28SuXmWig6GP1V2Ldcg322gbCqJZc4%byA|;TZ)NKokZ=>0SjSuOYIie?YGS_}^!nb3eP<sicKF&6bI@bcODmve#^4}x{d4pdSAd4rB}ng$i^jz)eMROH?cAlAY?>H5djTqh(>kkdgtJe6C-@9)NQD)+QyJW=bS{>!d8k%3i&?K#Dje<Y^pYf1Cj#g{7L|>d$UsuU2N!H+21#EzO^n~<DsCiaWT#&kSBGu2`~>cCm*t$Dz4hqHKM?NQ{{I>*L+5lGCA4E(l)Tt*WUG*^FkcaBJ2wie?k@}Awpd5)wRQGfatt5w+!=zLa@ZJj2mp#A3ws3@%`OD8%(xDumEtdAZQbn0(&{rvtLEsv4{^m*UcHSz-%{bKvXlQXUbeJiD@o+s;Gc@dFlc1YQr()kCj&Y@m3$NeAv{T)CxSS@xx5e=X;l2OY1gzf>I`~G+tL-vi6s~Z<=6_~Or3!nbS=qZWVhHP=PrNXGLqe*oEiwb_aKAVI5X#FVtuBr^0OMId+TAZrmNhHY|L$g=<(1I6~c!m{fCiV0K|5MI%}5V5c`)zB@djp!xxpx6RvLCh%;irGi|3cVGKJCACCT9)g+?HA$GP_2OT8T{^4%a0*7?GX&#w{w27yyka)V2cXVdaj4W`mdE7OZKk5)M9Kn7G%a|nY`q&8D@2AFoc4Rjq%)ag*Yg&OfQLB#juH|(wa%_iipjtUW`=vMO;+0~FAR^;i$qro+P*g<<66v_&ZfnFxZNVXAM{ok^TsusTh22q5W9-DjU6*?Flpc>-Pnbtm^&6=Aq=}y)5~nA?D@@-6L+z4EXe&CIO{mmIO4ZQ|KhIIt3aT}P=IjB;XZj7N)h{T@MwiHODk-x?3S&_O04G9JDYny#ZoK6@on{;B)M#`@3CWl{sQ%A#Rw1h>v<E-B3!(q!T_t1eGBM6DF8<PJ2lV|;l3=)dAi+wsf||=r@k{~iQ^=&*aMARSi4jmew9QX6jRutcv4$gF&C$djX!!;}iyZH->7)Z8d}1>NXkz>ppWMjZL>HCGf;?5EMESDt*S)a<`&VFAUutMxyV3KF#${8jQL$aGMr0$gYB1~Bk9y>@g<#J54Xo_n;D7?s8s_k@O}}<Wm^}hj9zi{r3Z`@;hK8}vzi*FSYY$hLk_8KbUo-I|qU5J|_q=yWGyGP1BXrqa6S~cdzr#xnBy1^NTD%SKq(!QD2NCkTg_LFsGA|Lm<$4~sutlxCmm?lWrMli8P@WA4Bv%zJUDw+s{q$eDMamV_wRA}W+@JQaYYt{ypt7xDU-r75dkp#eehN+p9tC=3I<V9(<Hq^`5g9dGenrWhmq{!XY~^@hqxT9fQM{ld{>5%I<Jv6c2KE65gSMFVcTI+C$YU81dwposRG2H1$C|LxoFyt9SJquE1#}A*eJRyDr(-o_1^J4BS#>^JqkJg=+1O_}jghtEI@4!`bDJIX!J(+=h1sMp161hG88YKXBE>j06A*`Msn)G8_n~X1D^rcPn^6@LuQ+FBE8aiYM(s1utDqWv_hbq?GP|eJqJz}42=@g13XA==WUr`j4Xi1xDjb#wUknzBl@zcig2fLG(yULRae<Huu>NS(F`UXkWbcVa%F<z2x+t9dTCJcw#!DTS_0+#WHl-C@ruQfagvnEOgF~EIaY4t^kONT9x`~&c(~uwyHmV3BmxKoqp>cuwE7<MkBxfV0k)KRM-0_VQG(4M3+zD$i3Pp!yIYBHzAIpHFEc7KK8X;&$N702PR_~5!6TJ0*?_zI%W{1gUqX00KR$fx;Vyd6J0039tr<7TJu*Y}uQ;&S_aTtoqjbkWIRcreN*@;zQT`LpJ9zj%?Y`w^SwaMs>lKBqv3<jRKb%G-WYuD@1Gtwa6q{y^@=B`xKDU^F9>13#vx;}&j_ZPy=r@89;R{VsUJdwd-2owsh+Ekkpc$ul*9@3k{?0iDH6Z5v$XyT|#b;tKuSZ*$2Oq#3H%5X~&T)LXPUXlo1HD!4Z;+pRCm_-muq<8~xW9pT@cb<rb2rR=1y-&yLh>B4Bvaaedun4sFA@tIX`KD*4?`t7Gv^WT9p5z@)^hc-1ooX#pM)ay6d>DGf%k=r6XF}uSreqm*rZL$f!f%?P2Mxa%9}*C)5Y`A5jG@}AUF_3RTpD)h|22|02U>vw6DZ0=|87J_Kt8m&r1OJ>O0~Hz`0X|{FHM=KM<FNy_by)N165>DRG#a9ZmLrO2?n}I9@`a8KRQrpg7E~8q%EpBi)KZtMP$}Yy_6+p4s>XGGc+doVLjXiw))MT%UaRbpBs>!F<?d?bsDlmu|o_mxLD%KO-#$9pMIl~1oU$$t46BfTN!&}yR1lO=G*<qCQlrJ`VMR`hc{*#=4IRHh;c_zG`xMMMFGg6hXdnb+o+oV_lrq<L}TEj1seK~3}wH=30$yD=vbWvmkb_Fdxe#%KRgiz%_ynR2T!%WQbt&NgvFiN&bG<a<}Gcv;^irHk;8ZE8!94js&o1GB?k<F3F*3XXSaSJ<axe|QuBnVT_W;=#=HEzw}x-t!#*$3?2boUAb<u&2)}u{jn(h28gDq^L2<OBn*nw8uTPmLt0>AVo{S_R0GSEm%H8>dL`F2$Zx-NCh`)Odo3i>b;q7Q$1pSl9oJ8;W){)SY$UIwGpovch>7xVHX~dzdi(#Gm7p#%6Xo^$q448D^GnX`E_4%O{8&lSbeZkkXrr@&>0XCb2XrkeTs9qG9%Z2j|>{)@f4CvYZ;e?9>Q9eimOG%)5ImUqEJFqdl)FK+SKE=Ig5W3s<%|e6WWFJkH5~H!cu>6gGnij*Z(tL<P?6S(1eWa-<;Xw%!YK<C9lTg)p+zh5ywR$!4<r}}jLwIzDWjE&APgC-qCf-9B8)dvFts+g7ak=};sE~<)gK}pGNFyzd724aF0aUb*M^IEpDDo7RqY3glCWRB*=mKD>dudi0r92esHf<Cr?wYUk%DH3WOJ(z<Zrdpi2*v;&U(660=ZX(Ettu_D)}il5)$Z^+99l-g&~{z)4-g-MDS{@(eh;v3<I0EKc}I~HOAs*2DyEQ+hT&QrFNKUO{;tGw7G`#s3?9|UFbDe?ZWww9Q}WW5jI>wS1?M{A%7N;)2N&uAiUkCFh(p=ZIiOR1_I(<xlmts0^A0c;yPO@7&pgImqXN!PYeeOX-iSnsL~*g;Wc!>e0Y_r@{78bkFh*lc4#$iM>@&EAzwiSRE|=!`n%Bhwaqnf28n#V*3_+e!*p6A0^RGE}XL*)JNPP!oQh9ibAy`df{{ae3Nr16vumuR~tk}wxP*`qpa@7MDZhkxZWCHkYN_><Po6p_m->Ol1Z5g{i`sJl7->jA7C?;Wzzf?nPFr%7MF~iOMH2a+1`}ryC|B@qNvn${_l=UA&-Ko0}rXbO}AL4hC#m}(B$eQ-<imB_s0If1xfd80O@D7cDq;j@!-xh($x?PR$w5Mt$A&@H&pR+>JnJeVNHM$(j)4sk%Z39+hi*BPr1<sSB9}$WYg;BsXf}}ye#{qpTeLvepW!AT}{o)li{GDxkon2SchV;QvT)R~5%xa2h4bQ(S2xi^@q+2oglK55RN+TxIiM5VVw{b65n8BlPYWTZCTYxjUJ9me-p;r=PR7EfRgE!PyD~Q;y<Rc7OqQ)P*bKiH2jEM@k6>>AE8)u@0{P#xuUuBs?s2Nhd6y(`kb1;&7CTSoOpMF4b;=a+gBe<lS39o^UsQlZQlhD^lC|p5^HXaxE()DVBg{3m6e6gY5S&U<w{vT?}M7+el%7{XRbsc2~pj%rCA#N|1_Ug-`qtuT0(Y*U{*OMm&K{}=QyiBV69+CrtLC9dJcE2roZ0kS1i>*H9Eqda{_SDy*?x**UFG@jeZk3Abd6{Z}rs|8C_P>o7PdjNjv~q!`dthfWXY3JP4L#GBDZ`Lj+6D6#laLH|QdUJAaOh;vPI#upV^GV5NFX@xPecVi<?rj>ZghHU;W!B8I+rtRV;M#|w*E98UU;7BGlIK8(2_e-()Z9v_j1W&j=?guB%nG6T7$HNH+Pn&9gcvZKbj*>Y!Zdi&Uy_OYSbgm)G7g%?fJ_x8X$E`?>=10OoG}^LE^6B{@3_ZW6(xKffy7tt6C7#fz~FQK(SX}2u~KjH>=pRLLw%0#MFF$t7_kZqW-)pa}}~=*3H?2uOOhCc|G$<*qVNz$a3Nno>oV4Q%XDIF3Yt={c=G$j0ncOi|u_%OlyW<)v;&xXJ){P#B!9W<nY_zV|OY$Ayk7kEKbcb-Q?t114yFf+!TI+(`4eIM+~hMc)FuaoCw_qDXvdfRx8efQFm-9V{Tev4+0N5;eXr(@QGw9RPnGm#=ilpd7v|bLKzerw<AUbS&B*~xf_Je05U(*O2FVLnf*}qn(+LoirpQcZHb9<9qf#u1PJVRRn>|^yi|?TL+3OGmfVn>sNB8JL1aQ0HGMX0TGk9#93+loSRN`W#KnR>xz57zyn<i+f;W>06o|U_7DDJ%N+EMMmi)7#v83Hn43m`EW--LPzL_R=B7ir^Kd}8Tl4?slXMXti<9Z)jrD{Gn6o?UO%JxH3WipsHvfs~rdu+XOH*f8Knid;{o$JYjtDdCYBg~%(DbhCO?x7F#9Md8Fz%|MP+fBTJ^Cly4<tUI(O;thx0iL`PaP$6lY7rMu&F!G>l&OZ|7MeBeu@V;i4^I;y+dOWIBu(NXPE=U{cJ;^?Bhjr2=y#EGF~72@++~j=6*e?RMBE;}y4okiKU2}5fsN`F(-<~bLU!!nk4C!2OIulNF1apUHzz-W3@xe;|8X5vDDd|zKJY6ulWnT{MJuU5b_?XXA!|jbm9lxXphq@e<Jc#!)YF#w1EH0&2^AYB0)CMo5@9$&yysUq7P$c7OSuu@r^?us{H$=f40A9L)qT76C_@~LZ=JnR;O7uW+t8w&ZU`;}e7}MzD7kT@i2gSWW39nN3)(3cJ}qEqoKI|7j-~iR0-y3`@Y9j66@cf5RYwZ0#~NkRF$aU}$!MaQjHp`P>e%9n{)@>S=7tOxmo?Uzo&>}Rp&YqaR!kj*!X73VU`Y_aZN=heR>mZGvydN{uWOZIjBv^LIB`M`EpIZ|zy+AKiPR>tUHYs#M;zHM+5C_}28}3NJWiHD!1|@UaE8RZ7rFyL1WPN|q+QDRbK|D58p_>>olppw(s7;3*1j~=1=*p;bDHOyH-wzijBM;68l}s$ZseLIY{qBqqyW`qUcX<#Z-10B<P-1!oa;_eEge89za9`#y{eH~PgqM<G2!yQhoR4adUsNDdeB6@mJB6^*Xy<82)`Ft@~c<oj=~@z<_+69Z9<sY80s47bSb5FFXtfQRlu>O>hHOK(>G*UFK@7jXy<0e_=E+q3`FE$0j~9%f~A7uW>fFqJgf?^NLv@h@kq<<WoDjp4VKmo2v1`1m}SFPV!|;bS0Ah}J|Vg%AKS;kjurB{)dn{Aa2_Yi+&_5yT`SgKOLf&A`#Gu%8y*Axe#xG)FFzCWmxwn8l2G4d2pNUiX;P=!eUQAmp3}=HOSM;KPF1SD14S{>lPmJ3&yt}B)nNB}3-#|i*fuO?k`_5TTe?wcguzlfZ*%&ZSDbG6ED+DtN2^=$`3U~`Z~%^1Abu)!^x|i%;~O!ul?;6eWm9Grtyx&fdVp^T>d2iJSJCvJr1m~cz!KqGIY9<R7&<5b<H1kEU4>JjJvKyL$-z{l%F1th@Ra$gIHkOuB`Mz?)w(s1C<-LeQ|b~a-g-8Q(m>DusI*m^<q%qX?~9!ii%u9E`FpkeVQeSSEVdDvlH{CQ5OycONrA)Ce)V|2!E246Ib>uS4D(Uq_8jhLLjs-KL`&8nAtIe>^v5y53}Q<prRNuVs^7#76zfRpr4mpSdCpZkGFAfYrFHiqILVIlVN$c44BAK2o_h_#iOF4-f<n*5ymBU9CnuI7<s(?vI@DhGlX#Ay{yB_bgrfNKr=X`rr%_WBva;2e4lxW06~+VPM;5)y+D{EuDpWsKu|;Xhb?u1yg06rMU$e;ze%*2r@0CGDlzhyH1%4z(3W4X|C_OM3g|q_xlnNYyVMa?XtIeP6$m8qr0y>omrIT@+I3DI-vx6du4p+t{prYvQH`2k`{g#Yjps|oveE2u!$0G#VWYkiU!F(%Ht7r=a7x1~l-BPiiPC`}evkq8K_<X>};-HQLOL8}C(Bt93qD)Yrp@uVqsj+ZOc^A4stZRkk$0Bv$550y+o=tcuNT`Dm<TRaZ^iS&n+>?53=JZ;<QFSy-HZF6UOOcXX+uZ^N>mg=SH>#%KpUI7dE;YoPD5P#-Zs2NiIqp+a342`9-la69YmVDUBE<@Aa{ThwHy~wCoEp752cnZA?cBpFbFArs+MJ%j%@>bYq>kS7m=MEGHOx!xo3^e!F{F)=DodlNLxb2A)`RM7*4YNOQZx!x&yuL*?4}PG-d8m;n)sC@rF{!RZi0G(TXRknN^Ne_UoZBeaszGP+y#r7pABe|Qr%u-S{%wMtan$UNJ3RYsUXcqv`;67oD**2FeXO<tvcH!96`!#qXEgL)UAp4W;cxcSr5QCv~-!JV@niOdvNZkcP-?77_bWm2jN>r%PyVa5&<*m=1jPw>P7wsuDK_w|DjEc_i@|E(cBcX{AANV8g<DLmSn*%nBZ#r)LiEXc@vikAJ~frQ*Z>LDU{<pkq3wj{cOl-93K)C7o6%Bz;+aA%x{!ai8m@_omCp){2l-*PaSwLhWNO<RK$)AVq-wy=tIZR97|0V@hlnvPJcrpvtZkx0~&-Y_j$@UkV##B-3#>hU@7GE)&IQtLz_Iqn45Fn(!UD6h2sDO;}I=|0XtI!RAW3t^;Jsq((dsfzrhrGk)}j@+)bFqnfk)=;jzk}4rim~Vir2iu*kE2q_Vmc@*c%m_BT1zlOM;weP&GfX<kU%wDGL$`nhp|fY$}FV8=)e<x;IRx&=P7vF=u+-0=Bi54a9(5&^#$aO@Qvgtzz*-eJOs>nhE*I?yhOZPqQt3TRDgd_fh5YerpEcRWY%RMSQX(2DF!%Ft|$s_|!yq1-QD6@;C|jo)2;J7vuCC8B`I_`Si1*?j|91z-?e_ybj0$jXI(#v&87Yk{<J$bg83{`kSOzaSx&gJ<zftPr_~A%9$R18Cjbl`H0+g8QuPCbnsiOrF#XBgEgPB?V_1b{kjKXl@wLn&(et3Bgmeh>L1^2D~zx@Xcp}9aMyUDg&*6I))fK-cu)z+7LR~e1I8Wyp11oFH+QZ#RFI>{#<u%`Pb{FP{pjqd^lsrmcdw$*02WumZFwlJ<{25C*gv^xV!(D#(2(Hco8`9mFyw_&@?Jr@?9roQYFF-<!P#AOfWk)VI!?xxaj=*U_(*j5cmT2B91P_^5E3iI?DD$Cv{-27BquQ)EHJ=-mO7K$Gn^&hR1hWQi>L!Claao<P3bnXIx2BP%YIj(Xa~2tin=4iz&@gJ2oxwx@HqFcSF|uy^RRatI`DOd$US_BnsfJ$&^PDJK-_j5;ys`#6q_ht;=C4?Xee&5gh=Jhz?qHNdY=jqMPSNzb4FL#$?5xs9jfzEMV%S##VTwQGbg(tvvxODl-SGYFeWFV{Y-<Mjc$qKYSKRtAMv?xT;_^M}VF+eSmt%J0Qy)cpD{x@j!<a+xnnYxS1d42+wXcgn9oox&=m*6t0yvDCxG=gW@Cn8nFJc*u8IvJ1gSee^Lk%SF2Ybb69~Y{*&dtjch$P&JD}Ztt$$+#Wbj(bg?enk)p^yin{rxrTh@d)=qzkYGXSqR*`uBy*InGI+m1KGzZwf7eIv`vmLim&Y_1uZ^O4Z=ogZ453W0GU<{{{x&M_!cmej?Lt{#wr#gHr2vC50M_t#&2?h}|gTuan$8~XYQ4Jzk4=)55FN27SmVNSwXy3+m;xPWnWct$u094CnI4YUuKWS&P6*9r3Ia&YL;dbbWu-!E%YGZ#bY8I<PdvJXR%*5V*VftP45t~6>n&`_64e1Du$LV6uNMWQdm@?pc&Yr=M?u*Z;=fvqD+2H$4=u5Gu7%ESsyl`fa`fqxk(d#A6OWmAW!pbToLkVGw`7>6J;xXR!$J|i(5$=4?h*OUk=Xvu*-HA=tD?rW@ND9_;A}<X3qC#x6%nt|J1`d<N5)D`4{a<ZpqZ_D(AA~}nb^$fQ0i9KlAU0la{U8V{M9Ni8Pswt%ihT5$^$iDg16^rlKkLNHGA{)%Nvj^EWnSDI_cKabDqDHA3w5nR6}H};Y=RK_<g`3-#NOm8V8|5URMgYikSmo7;Daklbb%aQEo><7P*NligV)BC5utnk-XLeC9N5O+cJ~fopNR@w@P4d6h|}^_)Wyo}OV-O}_X{ZCTuOwWQyQqu;-qRHU>~r;_KH;`st-Uj5Bvz^zAucaMFckwx$^9!{R`H0BL9313TTbkv@PjKB&S7>(alEa`{VDK!T`CbLX9NqFBdgKLsn1a<d0D|MDHq{I`XN+v<evMVMe5kRdeGCpANRAl8_q8V;jr+taB2-s;guPyykXf=FygO2EVIRGYRI~i|u5OV}O?oy<;_5nCCLU#;|ECOB%*)S27LmMHmR8%f=6`L4?!DpuSW;B9KX^f@Fi+7!mmt`2T(mn1*XfM^9(as~|B2`6hDvE1FU6D{t+RC4VpJdc3j~n(+-ERub@5)-OwJSo5w+=v=3o(DCCe+_uH=U1Wjw;_ojhLaV%)ua5V$4oNg5cjkF^hjg^JX2EfD0rVcZEtsR4tGGf|otDK#L7h^kvvU{<cKGcJO%-hUgGG2emPm`{?Ioxs-#!vglT)TEJHppQQ@OIwu7$crDiY)<^~T8HUkOk)rq2-TLs8X_ZmH@F6Z@}e*U2L5YEg&or@OltN2zg=2cH&9s5|AX1xHmn`&yChi}riEJpm)!qn1-a|AM>~!NG*Y&UeKYe*S0s8(nW&LGj85k$+o_GHlEWWem>VEhj6ib?JX0V4pywvtX6uJ!vM^)>K;(9oXBM+sB*YD(WG<qC$^yd&ZmU@gh(4loUb_D@)+1Q^l2=R`%;qWEe01thHVtw`}=vd>xrjX{l@;#8ftx-ucV0cCp|Fu2N?SvLsjIg#A~Q_;j_LV5C;OcecVY`u)|fD0^<ozFCOI0K~~mBoqN^1Q8z{5M7uKQENFukF$!$hBM|#DN~Xum9`4D0RSKXaMc0G0m=cDIcM5&#hqD+a4}u0!C-6n{p3^R!&-f{QCE&)Y8ooZ=P(^b*Qo!oF}3P6vSSn$k<aZAZE?cUBsx;tM3nn8yx_VNmFVafGFRe#I8o%cNyajryH{&gr&@zk;YekOf;%6mCL-ngIeLURE7GMxtwoeq-om+zqcNUE<x|esA>E8isa)vfcC8@}aSy4V9%N~9Krf^8RW5slDk84ZNMaIitY=LKMbX(wNmq&Camp0Zi3n#X-mgmW)w;Sui~W)4n?HQ%XOECiS|JKqp2jkMqDr-SX*^EJA44QU;<Ac<>0a2C30d=LvFry;kLJ+v$c7X(io_m77A3vxW=}GN!=Y0*dekcRIh1qG_D(}r5oc_vZc3t+O;C9Ng9^Ud1~UmpMo5qlI*uBiDTMlc_C9uQbd_9OwnsiL3@iCp*ux7qGG?8MJ|;3LqdPE6MJlTCBO^m|F64EhqJ><9QRRD1_U!LC`tS!WMh+8Et4HVXQ!ESBa&vXRWEEk3e8~>-X{}iwi3gUZo5ge=KRSj(i1HZ|aX53n$|MO-4kW?}5t)UnN-yZ}e+{aBf*X>^sbt2DsR=z5nzfW-O4g@b{5%Z$gG5+nmWm(;o=L~EdAL$SW7?z#bsu)#i}N^GmMtPWGh@6`#Q!l-B_kZtJ*M8PW-ILAaUH6Z%rW15&vdTvw2%}_BmdEEX!(#ROhVGCm~|l%Bl1*G6%99%%tO+qY_l^J6E)7oJ#8FC49BY>wiQ9?=_SsD9yzOVY1|9nwVmb6`cq8ol?<n6IVP;CX9;Q0OY2#)vd+=uvQcBsL-ru5+Zo9>o3K<on;D6l^6^Mzr;vITC9Tbf!zooC^KM+K2s@2Qcs^$?wGheNwTmTFdW`kSiYksJW|=8%H4ap#mTzford03OUxwp~&?)Mx=VX~VbD|mfE9Az^NN_Z}OKq0STr6x)$*Ik!*zYoATGDlY<<(nQ<Yb<bnVO2YxRJRQn?@N|30*}WM$to~L~M#eBSNuwC!9@7ULoa>)J-8S{wvDVXi6j%p{j>w^|}KcMyK&14kU+}v=g<l;=<GQsI`xjq-3P$?64O?C9<Wch+-^X(JvDvNyW^oRLSwQ)2*}Uxx-N;ryPkMA#*7TR%Ruxjdh<<!}T&FbBitIlQF9$EZ(m8<BG^scA_^E))6$GCzTc{a|n{DeHitIxYl_!TIZoLL$9@T*KOPr7U6iL!TBmg^@9&pVwR*ME|1ixRHGI~joT5u!l|(cX;YQzl=*OzREX%mSg7Y@v^D%Vt43&31yxuq`cJ}&V;*JBCDt#W?1Z6HYDi3Vo~gSMx}5fhOj*Zv8a-Ib5?#U*nwe$dO`I+f+H32#(~IQP=zq>7x=A8(pyA3RJSRhnJWR1<`}|QwR3bV3WM&f&K8W=cl{G{nqLh@_lsO8^t#}j%HiRTN{CN7KSF|?O1g)Hk89#awQ?6nyxT?7Kc$-Gej8WDz!HM1+l_!&T2vU8CO<FT7vzL_)qt~hKOQZNb-y)36LY-+kb}6T7pvQ$3^|xfChDFw_xUn`hi%IXUE2_fid7_c2*E;@)Hj{Yt(~U&i;;Z*)nI%TZm7*#M8H#C)bXMKN%4%XnrY*kC|Gh|!Xd;SaAzhtl%y<mq>o4&u_|~&<DK;;$BsN`yBy9&{N*tfYFI~qlMogFGiN?ua{xGQaih^<n2~}!ZeY_U)sf65jiKNP@R=-sxG#2tk3u$Pde37Sh>a^0L6ZyYJKMZ|1Hv8(yn9s1)4vE-9<Oh+wY_D8PqTFcG5c+G}t1hYzhXEyogF|I_K%g5mysBw%2Er+OndU_S;e(2pYjG1j{6E4)_2&Z+h+-mw7%gKTfZ$Fz8fPfn2MSnFfrAPF*x<kd1^_tJLlY=~I!K^^KkNVx3TOcV0AgSv01iAbU;qSe7y<=Q@L&Q0DhMzOKtKZy8Q74*2{gA0(ib?w8pwcx0A4g6(kfzN2rv*q2oF%uKnN3LKn|7=Av7>S1~!mDBG7b%l`?|E2*jl@0R|Wh)nTO}7!g=%!b%8XffiEGK!FJy2%&)mP=Ejh2XQC?71V(j&_RF#R#<_6n(#sgHk6|p^6+;p3^o*JE|Q;(^>TxV9k;Q{y=mw3HclSTEk&1^a)gPfs+Y>nkO$hFUX9tLzO*W2;*e<C){vB2{9Asb;r*J9Og$B5lmV`}JoUjaRI(3^L|Ldv<30!{RYK(XDKf`rlXk1XAQR&_F+`VI%SU9mMU~tX9KTcbl!vU!=66u$;F-mwqIAX9#ud~5lY9-2A%vlbh%Gb5vBqJFzfUqX@~5R*)md+3ig1NoQLoc|A&r?ZX{s+06^aW(hh$+nmlYrK3eD|HohvytPIM`;)|iB%sC5%w=;koH(h{*u=0*s8c9B$VhQjVuBI%f6Dk*AsO1p(P<>`omvgudBlC<Gj<uG_EChlk|Cc5xY(5T9FtYXh%lBgGRqD_oRS4TERX#d-rrgD;kH2I_>lX}~fs9!=AN{faiv?wBnvzK;v>@^wU>=fdXN2dXev8YrGk8NH6B0)d^6J`Mn5{bfiFpea-bLIo|f=$xN3Pr=17!VQS;v5b^L;x@b004m)2mt|O0zVHn&S8nbp$HFLvIw#R+MB4f*U?hB&wJy}<L<E?k7)BOgLodvUZJARu<n?7`H|?G$I-<APuX!zHis|JaT4dm86Yx=d3<=}4+S^|#%MukVxzwblAZZfP^f`pHKiz0sy{$CUX}g^E2nY9><IxOZ&o{NN6CXnM$zXT5lQIwOCCGLTYFSei|?4nO9y%XHbQ@v(9NGkF0x2%-0@EH#ViGb+p5MB7zy8^RCI+(!VA&t8Zak%pf~3QlOuJly&gVEq`r8p76hgIr!O<lN#o(1Mc|(Ry@-Su#%PA7a&c)$uK`Z-xq6vSq!J#o*r)PHKey%D1vhIZiPsRT021X3!_@Zxgj!59T3*yui7<3;4%yafj?-EaHq@LoLPp@fFLZ>iIm=;opEI<4#OmR>ji({l&NLVH(TY?MMj=1Cv>@Js5Be@-R)^~pej9GdMGOp@IgT&+Cyw;1j`&Q>Lv>edle<{Nw1#{r<mYfXuC!98eOZ7T1v!7OPA)S=9$&t8e|@_C_1bXFN6O`~=sVjFaSa9VY#99m<eI!#aa{=|PAr^V<7Ir`KA!?xk#8Su1u7eYK(uMVXrj!N#vvzx9I0rxF)R}BEviQ9bie;v6fT#WKr*P9?mij)=Z^ZXBo*P_2wqm$D<6?`RpD5Dbk4euzS`Xp*zNlT3^_>Rxb{5Q?4CJpEvV~t016s*Mu!cRG1g>=;OjxH82crP|E43QDW?|u!;O}M8FtQUM<To%YUIj4Hc1=Q)wLEgboE6VsXJFZG}_9gRB?l|+8@X;&X$J?x-&^NOg27ZNO?0xma_6>aygYoe8=QpMBM}#k!y$qUAH*}f69>B8vf)&ww<Z*HH7yY(TXi5IesztYKXMxC&o43B8311%Ek8lv02U3JWI4GK3`O$plfzNu#$S-NB3es%uFpWkWnVHdegD!VI-JSwa)+ZHhjq<)P@#5`~XfLj)%+(7B;2wKGL7of^GoT=|+N@tdoGKIMDmGcMzq=QZb^OAd9&eS^C|PnI|ykqU9QP_sW`XNM&iB5h%8mO^;GMk%#SPMTbzE??NgG-W4K@WkNPGbRei2#MK-+8r0VcW;Qa6w(vL8=2?!kyaM#>U*R;SD!dSCRGMBj!83Wj@-msz1pe+PxN6O4yBZm2XH09HDxT(nXC*&8dKaNHcKUEkp$JkW%gn+B%|v1vtrl-T7j!?gkjQy=k!VqtE`o&+c0^K05`fK4xyL7X>15%JXLx_@J30Wh+b+EYqHwG9uX>G>q35mF2eZtFj-1VdxXS02F#FOAt+LbvC>gJh-;sh%j*_UHDh${3(rMKUthV8{J=Y!7no0oJLeAN$B1QWyMh_-+wCd|mFa2gK^zHCz>!!fNemyxn2)P4>oZ`(<YXHvOEnKa{mcxAG-!j?HW%Tice-f!rV&*-GUtl5B)vlv?9hVIw?Y{GB8PANyto;;&bVne+J~Tw7^Hx#O9e=f<oIgM<b4JLI<9ZnSzm^69V{P0~yNQa$7xI!`F)PFUTc%mkR%pOLaZ~vNPzpAvu$HP=JXu-<mI=aDiHHc7SmsdZ!eOGn`gw;<9__WhB5vdlBvA^+RxuL$>Ttf#PPMj14>JpQy=tAUj~zD2k8%9!Z?{gD%s}n6H^n^2#Fp1yzfyBCdwq`kh)bmic?idK&(ySa;~fv(Y;3uGjs}+#gJ0)I6eM|3C=C!@FDg(VeUt#0AqCcpd>s!emPc*^e((wOFAM!u08a|gx|0(#?0RMHN+o2d9{e-6?-W4EiOGfKv^vx^s}3D+#bcoZ5}D^Y%<!ywxRTi9G!<YFk09~^MnK>PTAGE@qFP<;Fe_pw+4wvBwD8GXgzjBBL^LEac$Q$WoyrZpl0-Y*#N*Akqvmb-it%sP&mEcD)1g8D0nO=Bjs?q0MW2E-Z};pl_WLXrH+g#TW0?MDF~pI!stM^}@R_6xl#c^sLw(twL$7)_D~#PSFjkgHw3lBxTmaL_Y?fpnaI!yFv+Xet$vdXlPF~%5ga&UQ_d#V-T_@*_wMvk*janN6;~&zGMCoY#)G`ZmS3`ulo2KdWa`h53=ia`t7pYxZ2s*?4ohUT`rK`b}ig4Z!B=H`UKE;1@PS9X9f9%gDUeHQwD-Op6z^*?p{y+Vke1BgWSfFpiw6^~VUmDI4)MM?*`izkBNpYGhWLM4$xQB5%m|9UO5w#kAt64x~fKmfF`FSfL890BF-EDe9Y|Wh>YXOAzZj(&ncRjuRRHIgMwgAH!Q79BjIz4P$=xi~hhYoz0ePd~Sp-Br@hNlq#Z~c$NS1mcgxL$tl6=k?SkI~h$#tbL~t(#=QpNzRtxniA)9|GMS_H|Yp&A>&V^NATS(`!msFKNH=%yHvS5pcJ!OZ|2zzc79YETAHq+D7ndQFm@*!W(l0z`bkSe((-*=gR=e769sUH4R<}XLd$f_;CpC-P60*WZWK>T74{D<M49Sj^D__8CfSM!KUV@VdE7*j=6UB^YBdk5Haq~Y0@3Q_Ih7h547v!HzOjhRJ+A+@4$VwdHkRKpX@vQT*^JB%e?M*`Ik(HL|Lv^*mabdBZG{h@RyD1Rc}WqSO<!anFLut64VES{@ya+?Kep;qbQZbz30-uxjbDBnx&VSJE2tT3=(x;OJd5|nts^=7@RMOHlEr_OPbX2_4cFXvsI83<1bb{QUTSJ$tc_z;ZN7`oi#UQKewS`wzr(K9w5n*B@O8UtP{L>(FS>~K`u?g%;mzoW<=p;{ut`*crtd+<k%%d0cU%Fi1>b-@=l2aw(`om<vW+BzUV&a_bEU-3azXBsV9_7yOYk%A{XSr3&bnKjKm*cDA|~FE<fri5Xd+OHs;~D;xj)0>I+EmK^bB;o5w$aFpcp`3Wq00pajI2`^vfgljRszu#-I9EtWELt@5_*kWNqw;_JY3u0+-hwbbXrmjDjK`vu@dUSCkI{6hrvWIUqevcZK(hX`!KM%Z%g<!7#u&4Mjws(NUGEZ@HsBs5`ZvY>5rWVkZi6=<e~)qCcV4Z_+G$68?VHeMqJ*W^4*_>T#Du*kDm*a@2{co1C<*8s5&?y2`PFSZx09o+O&BcH3?^(kg{LL|p5y8(k>Ju8Qfk+=f$3hK(m95HP!1;mLGWHFnuR$RZ&elchNv}98sT>+dZM|w^PXbHZSwXd-^NJtPelF1qd)Zivt<m7<v9|kqU*-TJtki~Z2NE{6-ylh~zD9UOyHcE^wEr4g9tl|}=v7jdUh^C>^X+&t>-bWpFhUam#{kQ~4g=P=e>u#O<>;eY>E9|*-c&Q&{T*-{K=g8qCLHk&|5UUB<#V42$UJ<m-Gf(#a{YBiCz33zzF~}koB+rST9v8XSJO60gLqx>RolU1$=xliM&+uRcHG!7RCEFt=%p+r;CRo2O0P<LylKK4BQTWGF^Ul0y4tp&4ZFbWXplXz0O$xRiIl;`PR4KFwg)dRB6o+>km)Bs2Y4N!Dq}!dr`{rY0z8q!%tfq?12VLC&*{#e31!r=dW>GrXkg2BmgJqg=LYb`m3#Me&YPKC7(I`+YQ|qrW@-3i1M$MH{hGT=);VPd;7S^J=`9GXy#uEQsI(hxV0!TMup4sOsdkRC1f~4h6?nJcPGHO%RsKz-40HY||rQP8NRmCHqn)_~g=HTcP<7ikG3$6}h`WO)5X3lHP;|~%7lhd5MP*dtN2RQc}J27S-Gj*}YUZSVAFtD;aCvx+ffY<8TshzD5?_a)vR<Kf|2sd9~(=t9X2rLJw@&;f=JEl#_y-s!Qx{96qy!x7c?Q4<PJb|EY*eEMF)xn5%?$TU2MT%=w!@*9=;KUE?L93mE<41CX6*F4Q!^H2lAE_3v2C!w@<uM7^W|Nb*&-SyQd1OKsKbsuhP>kbcRo~kPDi`{!<{AJJsyU%#TUcHN=3NEjMD}R8@Cn6DIrY*rq23?a$o%Tzub7kQ(z2Iea?{xWu?HPj2y#_ptlfri)W%b88((PTvRvDRTBXcnNcqfu+7U>4P1{Z&OA!yvIR_zgV`{Hek}7|cX(e+2nWWat5_5s=oToBl@yLsHsw2NLE^ZO6q{2kB20+$^fF@&>OF*VuCwrHYUD}n_E7V&Le^E(Kh$}j&fL!f7I?3)X_f>OxF0xIQF=uHZR5&d~r$b$)_|>vSqZX)yJW`;E9f*ja;}ez@3EdMwy^>Yu5)<g`-=k?3d-C65tm(>GWEx}e?1W`rMiXW$RSL<<AV)37cD?Vk`Ba^v&-s|u`~!b>)*O7~N0T-#<0*C)g@~}`BS$?y(?c&;C}QPhOIFs^V%3JO#B_M4UKm}X;+ly3my!JkTN}hSG<7|`yEz+ZlU|Dwywn<#k%y4KIGN2z|4!6*nr!S}{sfk@cog6^8FF1{E6WLz-7>ir(TWqm!r4JqAg#puT4vwGFt|LD(%MZJt1n`<!w=%1Gc0;ZZhaj9VcA78w9c@_03;?0Ws_t1RgKj^1{nXH)|G@UaXvE|qJ6p3IA@Ym)F{}Xy)U8Ru5JADUJ;@lM~F>4uX}opWy~M)-r(<-{D?3K6ar4Cu7yTUYbYijt5h8JDQ>JSt7LfZd<<m)x_Us|p>nKFqAm#jeIWB{We>Wyst)ieK4mA6gYjZ_+1#E6nl{N(2RZxzw=n$6?r1GHw?`-lX#@j|0Tx!MF_bjrLMzL0wfku&#`QZ_F5Cb>4ZBD#@OUAQuO0WpyVC$~)stE{5hNaY<?wIOi`<?o<1EjWB>mg1C+xuP3l-&1D}dsYZ)+{al<am(%d+uo1lw%ipu~g(srkqIKgt$k@Db*%%Un=1Cf|OG5*2s^5!t`P)&|bGALShrgtHG=&l^sKX{U{E`VG7dfEC0myXaGd`Vwl8)o55e@~i_?0+;o*VtDvN?ya5mkphw&WY0epVNLio<%<2o1{At6-y!LHo1n8ZuMqc`0mwdFmbE;Ul?7f&wNI6+6<cQBJNz7oH!ifhnz7W&{7=m+TmYX1o64j{%^VF};sofPHyl5dU41`JF?83NgHI-ayk962$K;@<e5(r3m@oj<CQmWW$1^;b$MEMxzyHZ@dNLL!@EZDPxzmp{q}6)2kEnIH+)4z3)H=makG-(;&-Xg}|Ah5L>q(9M=3Yq=_~B69aZW<>@6k5*(uWpx+mJJPx?k+Afo2#rl^#-Wr$UP+90Ik?`m*WuqdX(nMFaPpK7=e}>Bap=If~y6pR^u`*!))D=eyl@4c~J3gDs(Z=P?i_JNoVzo2e_l(mWOO{%(I3<4DwoZ!^w(w1;HbjEDm<3lyEPG%!P!@4Fi10T=(6Dzvh$)>`eof`_fb&Ni}=!CDRKlW)MEt{D|5OshZK_OIoJ<Ic(B2ePK!f-xs<1a^+_&c}#dL;qKT6|`yh!>4A)_?<vMxJTt7m<qpW420epD(`Jfu>$|QxX;C(<3w?ytfb3dyYWxkh@k#21|Tcvz9qWHZMI2xdt2e@R10(;|DxMOyv@cyqP$lPi}Ms0(SM%7+fOl)OrnVSlSrgL0z&cXk>dd;nACai(&bP%``s!)YiD@2MpadQw_G|ZV+JW-O7vI@C2MbMSK3JR|05BuOg@<c2K`oypE?AR1wD6s3b1}vJZI&tPVH+_ZbU$+wu7l`g3F)({NJylxMM^Bj}`a;G_MU_)nzdOJnR>p`!~sa<(U4pKi1*TYb_ZXI4VdoE<XV%Pb7!-EU2GfxV#6-XtG|p2V570L)+i`=t|4tToMgusuti}7m4o9bREyAYkq(Pz<lK6FGAE+b4{22B{t>;aUa?7lf!5=@TCESnR#=G6-Q8f>H!>9TWmuvr)&t*u!401Sf(3bB5f*j+yUg!EhUN|%}$!d)iV!Bee^<gsNYh8JO8OcrPcLEK$;J=r!YSwvmZW8QLn0Ap%}6}&sj8}iT)6Gf&4)r0=n&F4)A&U*w;$(y<nf#gc;`HS{lbF_C{G7PM;jM6BPrzwBUFv0W#=jC++^d6y{B7tKAYJkT+Ih4=NexSV7igq-$(x9vm||+mr9ucC}f$DQH_qhX}d=-#q;*I>kJMAG`VDVDCo3cOYGshghQ}HR-`$+nXaNAjK~0pV%RzKe9C5n!ZNuCzdKumqi~vS5;t{F99P{W^O2R2=__<6qi=kT3gE{!1+2k2Q`i?%%ninkwmq!`|8N>1=Ov}&8{_xBdG30VM7jh|GI7S=3>(qN&@e_H1Qgj0ki-&tuTX7#O=Mgl%G71fq$?i+d?4ag?HG0q`hi5ccvN-V$T%Jd^8V3xVv<5Pd2mT<`#i(*C2Zl!K4&Dzo?s2)Rxi=G+WpK)A?r$pdY<q@U17-$<Nrjc-mI2H_pOglUvRd-xCnYyUm&cM!G*l<xC<Il(si<%Jkjv8D<D}$ZH#bTJj$RtVoK}I-Gmv{|tiWURIXo5{IfR(|ocms>F;_VSiJWSQ6;4{$^>ucZwg(@N~k@KC@#sJu5lm)-@fz1%(A3(c_)6>_{%28a&<eP47me(VU8T3@BO9gJRuQ^AKdZoX*v9Pb5}4#l`z37LR%*z*G$afZ2i`j)jQ&X}QAZg&V&ILFLQkCl8F?dCorB#6}#MkHYVo%qGyPUj_-V+QrEn=FyzlS#TSqxH^H<4#E?~;6HhBU;Z-CP@3fXtP@Dv=m=w~KEQ0p18oe(jLrI0k}^!V)tL8n9!x1lZWgT_+%sEwx>R{u!Xo0Ay<5%PCElxpnU9f62=0oCXOf&b0;-#khoQOyaQXjH<g_(${vt&L^FrqXY8Cwnx<)0>T0FA4t-7VY{a3KhEYn8fILo~92iwD__yRt#N5C3_So5L|P;$@k)cH7O?f};lNj$)x9?b29CFFoVm9!*`4wuP>QDDUMG7wQ{zUi6Lu2U1EBoKOscabOSO!@ld9QS=bJ~r69@dPQV`C!p)yo4R^=RxLU{G%pD*^xc_kQvgzIL+F@J_Jx23<W>4{A=tqpz_F#cS?YYIZd2U-<yQ&pW}682r|ERV1gjKP}W1Xe03Cq*hEIjZS3^^w@{>`o&YNBO<1IsBnTdcoa=iM-?V6qh+)F?pUlwOphwDLVxlZ((2)oyvUvZ*FfZ)MV$It9GVPIpK?MjJ<|$uk-zohqZye0SH530hN0y=_ma%N_nfX&bt>cnat|vn0rArIZ)eT0pu3gSH?xLB~oLk(ZMb+f|izphakjV<mw`3(ZQ%l`jId316VXVm!2I@ZHkG^AT#VMA_)vH(hoZiCY{OTxD@I`W5BW;~zrE$&`;sbhejpHKCg?SJz2*heg5c<g4<`w866QkF2tk7}o-|#UCXqPq(z$J`!aZ+hwwz?KqeN0XPGEtt@AKTSJC;H|Y5;5?D-mcZU9zP_ix`~}}Hc7l?;aiI{#ou1^=0bG&2@hc;C5z+zH!p*qqE#Fz6q&N}nWxg9e1tBKd;-g|C7H|%O#tLMBUmmc(n5&h%zV*!6=j92Idae@QH%#Yoz1O^!8w0O*J+!f3M8o5!G>tQZms`vj@zh#MV>|dK4|W~K&uhiUOEGPU9|X?3e)>f%EDO!<A6q$62C?ZD~1NN&ocuEdkYs(MAydvYUm<g|6jl~XOOmQ9r?T^=03!nDeDQF-hDoMxsZIWjojM<014a|>{z&rO;;_&GAE@C5hrHukn1iDK_G_H68XYC>30L6U4{eZK{o(-#vtG2jQ~S-t}>tP?2p=-O6@qOBo{{L^00B?cS{s6mzFI7V#aC0CXhf#V+7ZjJk83)TJ4nECoofO5ar(F{eKdxUQ|Tr&}Qm`YpV5MJpENEK`!aXrOYzwo;c+Yz)N*OBI280g(L==W{*iEN})^&Zlgvi=akZo(h(<~2}qH?F^`)}7qfTt_Y$r=W=NBvA7ef#9(C|p+fS}QnwU>^bF>q%N}fdJ0VPH^w%UsO&nniqW9vDcUGH*1s>covX)WWJu})c>xsfL_LcnM?48yWu&XtJPpmK?{nDi%K6xU&Hwah5^IU%(+yDiJp7W1}yrs$upoVChO3SBi~ZJZvG>c04Ypgb!qrE-ZlXhtR?<}B-ISW7>n({l`}&~3C=H+x^wXRZ@F1pyXIfX|l<K_X^=Nm4uO^a}mT8=!n9jMEsR^E1J46KG+<3^XY+xz@OdTnpA-&;4hs2H?E36ad-E`;&qXwwzxDSrApMfV83F_y|F_QA`S#JMGW_1Kim*KC$e&F9F+K{berQ3%4T>X1o3JP?MhbehURzT&Z<2NQGd1EBQC4177{Gw~iEd({BFERTKKzt_fN+6PI!WbvpRYr-0q}D!m%cd;Nrc@SjzD)%|?vHH`GMkB|R!a74^2WLUeTQMM;BO)*DnIzxcmC4SM~S&z(RmkC{cS=nj8<B0$0HOI^M^RcjAe~a&rooxaJ3Og1y&7|1>Qbw6ikpTQ`J@0e)$<T`h9rd52Cn9<E%(;KAMz=PHq!gKt&t-|UPq}}%biks$@G^${tNmL;$|o(k(@Q8reS|uXFHZI!wCMw}{1snPA?@e4yyFn5{Jpgi{B>LdS=Wdd+|KqHaYIc;P=|vi9{l`*OaH?FD^*P23~V`+BdLwmCg{h{ow;e~9G>wT?wahdkr2X;BvWM`eB9y<fbDaumr}cmANQcR0ow0N=?~mRKwu?Cz#ByO-^4HV0NNG#8?wHoRZzhdu1YiSPb?Rl@h+`9tgk*!^_M}&?ZcY16DPy+QyNPt<qxp8*=~xK8`OVwsIb5hKD(lagUdTOkcbFE4lxEHg<%hGDoy$o1By#haa57Qba{;%MdB8G_yTGU9WOQjX^h%D-KGDdIrMLQyBWZXf$^-zH>>l4bMXtl!Vd+%Pf*dV+_Y25$k>#G)HSI4{~!8)B_{*00=WVm5M7mJfrAGT3QV_!u35qmVW<h-pfDP3D9ccTXp%mDm~``3;3#GU%Csi8tS5|OTUL&u)yS=*H~4=2Eo>>5QPP4WBAQa><Dr`ZUGE{S72Vsp;PFh4XYx!>M`1ls@!?E&RMSWt3#ASjPBiBQW3#AE#iqp-@Ss&lloUn$o5EJi3f-^?2?+~^v7j(hEwq6Hnb9RO(U^)@6hyOVQG`Rnkw8(sGzL=_s8HBtBO*Y9yY3kY(GcgNh}j90sSc_I;eY{4EfEENK}*pA{f$-Jc?4h>ot>eEG^{F>ARx1v57vrcP6Wh*2nY{zW87Jd8&zp;5EDlfq87<UC%JiL?B?A_#KInlBoLa2!=Rfk#+4UWJK5_r?k|KcHf^)YOu0=}ql(ZlBHxLQ2c&1<7j9Mr45==g?dneygtm?-fik6Rn#`mv0ll&I_Tq96zQy71<bt&DUdOE5MtnwS&z(-^xpk|psw(1^N9C@fs$xnKy#_lWGP5Al(ta+)ryzoQVDzS$U8X^_>^Xr>j;is*KAwK`6J0li?c>ljOMaIQdsnjiuU|&EZzTc(FlYqCa=r|YmpQI`yTH;HSCS(9W4Fi=H(A}`>g(f3#2a+}bp%A-mhl|O;^M>D>K$3ktSdzjodyOA5v^lDM<UUQjRF$7CL|~+V=+}iCG>$#6j}CWN(0tFCnl&VF(-P{tV>CNN+1D=CD0&&)fKX6KuOGnK&&7Ev>}Rx=3#y?9v&Bu$0A8n)hZZ<L8)BW1*Kwnh%gsR=%W}CAP>Em9!i&5kBvU)Yz#EA;aL!-4+IH9^!a=~6M`yyrsY&-rB6lsgh1^=d3boRBu)_0fHWVP%UYF?h7tlPB@_aIJ~WZZnV1MkNPu)rPDnW*<$P!oD9ZywNgqzbkwQYD3tJYgs!AeYVnRY<D!@=3OCMu~sj6rxhH6GZYN0F%OVTQVLX{vBp&;p{Fe*!=AOb?tiV7Lw&r4=fCJv;D#(^#o&m%MkEMqRBl}N>b1}F{8`Jw11T2jX|BLE^GmSh0}q=-rnRDz<Rz|8-)xogMX7u%6}H^z#RtBHQy_4@ku>Y6O*)e4ch`8MvxAiHG4(7{n-xG-WZ??WiN{rO*9{7c{NU6yYBy*^*oxH|aH%8y%m^IPY*{rlHS85cge|6)Vm2f6uOKlk16QSzg+{CIDHzr(muLfO2%aQ|0X*TJQ8+_X^_6Z^<Qze2n23pTahE=m_MT+*CSry?p{JP$J5{%?DQPzu8Em*sRtYuSaQasFHq2NCXj{_Xyk-Qd8`nxvV(BfEco4W&1~^;Y9{YuRLc-rw%%aXU(P_wRN^*z$Q#2A=HL@xQQN+iv=CBfpLcA?QWd1Dunn^Y+&}AGVFW`neZl)F+*c;KT$y|HP8p;^#R2KgZ56zPCU>*Dy~()3NIJdL8Oi43##`EHS8gQ3o!j7{4(YJ2K1N;YnV1>H2+be7!Cw*QF6s4Fei*v};7}sqs<vE^c@F+Cs`T_Gb~&b?uFvrvq7pyft^fxxOB3k9v<xTJP1V=Nr-`-BZx;lCSCR^7`28x3T6GU!$Zbgkx%mVqkc1I0Yf)&^70htPV$NNoom{*-_3+SR3iI%_wBf)oH#$W~5<JP)4N_3kSb$C(a{u7u{~USnakw=7_KOFEW&n+q(SaoiH@4WtJWtZ13$TnL?L@Fuukyy{2GrXa|N#H#o-zhKJ{(eEIfG;KWTb3{T-=;_cZux}3Qee0H8L<U*IRp~J`b_$o1^`@)9(+uReDF+vP|e*7R~;D6dnae45$?YPTJI&PG@HL-q7ipcI8XL`eBcv#@zu)n<$%IK5seqONB*TKn41_%Sv$Xb#P3xnydt>3nc+tT0><p0+l9kV0D!a_5YfuzxLIwQ-1y6xZeBg4=^u&tw3VxdsnDyl>@G(r-la@48WJ*CO=wgK8IoadA#RVG4`L`d_Z6&U65GD@pRsF+a*XGSoHXn@cFWO3*?XkJWfl-5+@VB*tu)KpE}T16DK7%zmXYLe?!wRZI%WX7KCyG{0q=m&m2YyD498b1-W+NXV@Wh?%IYzqq;R|;Xd5xx=cctWUSp6bm4{F|&_CmGHI5ze_W=f<`##o+aA89qs@hw-(Etx1xm>EUoNEuEM*o=+`{#3&2%hC*VS$lQ3SMrIV55sYZDsH=n8c-Gsd7+}+KH$fU2vvLS0n#3YLGt-3?*s6$Hg;b$gz@ovl(O~sNO)6O^q<iy5cFUHstF-dOlr+89D|vHeSwsWatj*311m=c>)v?`-iK>EV>(!K$$z(Jz<Y#Yo{zh%E3}YCMX|d3ajg3bm1EZnz8&e<=nQNmfvXp^#Th@%wHtg)un|V8Gd7pXR>Xpy&Ip$6_{MQ(}V{`X*&^2@PjSxoZQDKCweHk{x#m`TrY`GTywqv17e!I>vbfq2lgWRyZyWn5S7x!0pi{B{S?w1?mdk>vi{=RoC`y=;r_>rIA-%I#p+x>*JBkFqJ6X?`EzJB)zV}$&@^1*f-xnpnqx1Qs;IQsZ8^p8L&-9fmk;kKnVswF<=^8Cep=o0dS)Fbo-U961qJIeR4!5x(Dc-P-MUhm>tcNu-~`qk-PhO*_d3zG|%TekPsMPiRV*p$ttvP@lB88Uo$aQFw^z2yGw=k5BRi(aqD%?}Bqa}us=tioI@i{s;$9pV4C?2Xb{y7x1L5N`iVxBWi0YzZYdv%Hx4?QY!XmcMl9D?L7DZhmHU*mxO*be=jo`u!vPhmM{1@pA=@#M<5T?ReK$;q}#(;l9Y*d_s8HEU~Yx02v5%Gc_0auHQOtZyEM$R6jS#8}LlL&ND#;4OAF8o=z1SGeWb>S)pt;k71+SKKpLkMf~jhm>X={2wUqG0^x?IL)*cP{O<95ju3wI+rttG0AsO@=6%yd5jL~4z#@uV#6?T~gCX(tL+8HA8@oTs*pFk+R;?AX?$?=LRY6*eFWdJ6bN6d^osb|}5(y`=*=#;iX?M=a@0aL9$Jf9to5UqM^ym_0_)<<@9emi3yp52=7{4VDmU|36;ff4|Mu*2|kPbSrTx1lpEELR4Xbsk;!z07u;G<b!9L!HeCE#d0EI<qv8O=r|0EZJ2zd?S4lecfu@Fwl+4erGU+Z`U<$Nu6s0|UcE7qmYa<2yu$C>x?)7Oe~?(h5yj7FnicVJ-_O5LqD?5S2KXi&iWejb;G_JUku}wVBYRZb>2%)e5C>U|ke|6kKMs4s<-Asg?wS$XceVQKLv$kY<Hz7DW+mfF0JE7+c=58`M<xEi89_59M|@w&eQ<MdYSnH9K&7jB-OSq>H@l`G;j%g^*M4q*S@FY%Z1-DwGH!5k(ZTq^&5H#LFsEn%XEVis1;Gi;^TcEmY<5LJ_7ylW!s_a;-qZvQ`93L*I`?tpf_pMghETNp9@pDfHXH#*_PV>Qiw~9SY1o3rZQEiZlC|V5_B~VFseK_bqk}t%mLUV;d__5qdwS_MSlQvRNko$&x{-e1hHjT}5I`T1%~n@tHo-|Hq^{GNcTpdJ`|sO@&e{UUdvm45)|4<5Ee}qoOcu<7s}cm~+i8H@3+oRwwErjE3<<O-qO|<~}ww5sDTh0g5aPqz=?N6bcFoi5<rFwsE)r$oigq4q<c-3J+(&_FU_C^~T+JdE;%3NS8!I(#ob`!^Z;~1N?)`FrdFc<Dd-d`YYYHHpkula3HgiL@q=@qNP#;gaBCEAM=LmvSm@t<SIpvMt5K=ub|OPkUkmvSHgHM636l!l~!VrSE;uY?C{%$A0wN9x%2YGo+k!(TTY<qgTdYj#1?u2Pw>GB7KknXR9vtH38As5gmy|wn*o3T0OLRa92^q~L;`t0AZJOw*au`H$`VSAq|_)a8We&$h-9Qe27v+tFaQG#BnSX^`4dN>-fD9?`Hj7>H0fIysNXLOzvCgSV+G9nMvr;>t|;MFt0xa=?f2N>rDD2uI0~*ZV*-3JI>uTnL-NF0dD5<lQPyR<s*BDlT+Dt11ncxcFDc+2JpTJe|DL?^VX2w#s{XsWs3@iB4Pf9@e}w~Ng^XW%$^+AZYuMtl3_}BPg9tD8@GS)}x>X3gM5iu1#T6-QsdHzI)LxJYGmE_TT*ivy>4sUF%gE+Xs><8QZXK4+^`X^5BkcP<K*y1Zc2f=7swg2<6~yn!R3s{OZNQT_uK4uShd$4nz^p1<Y^3awms^T7q$%1uK`p%i{#=C@SM&=CwN`L!eOS$w5#Xf@k`j4A<}tz6eHjUw*ndEii(nnU7uayMrR+U2$o^r42Hq90<N8eW=w8ybFB8B5R=jWps5Lg?kXhWXQSfeKfJCv8OxuL!e4*yBpala39-waA8Fh5zdve=ZFNy_^W5Q9bP?*hEiL5_0Ei$x-k++8wzPQI?!XC*U-eMk@`8Le(3S~lP$W`r*!lWFH>ISz`tvsmmgw%`(KT!H48OV-JdAm!wxY&2*=m*)*)M(}n3a05EC^v*u5LzP+l`>}vDMRT{u`pr`>_PqomwX;vGIjUTTQcN+hcR7tU4FY<GqGuI6RyY(lb~6{SQ=Iuue{Ca=96bcX%%rhXp@FTiqn^A*Iy-6nB$+qN<$n*?AiYtsQE+&ZT$&;yRh%h_d!zqyruD4P8lB}pjnDT7(wg1+Ot%94Y?Mjxi3q<iQ8yz3aHn(1v=1Jf712Dkr>JjzI=`boeu{p=N(Y9Hy@dLk9|f{sX&N(wH~WeB_S6^3HJ`3Uh-8%WJ?LEaiG$V)9DWSp6ni;4swK;^kn@H{s>~dG5{tlLV{uz$#Fd`DiL={&YTijJak6GLE;!nc;He6{;gvY3+=KWWo@6bep}5(B^O&=0%%3nUj2Uzomh0Q$N);_ZrlBU!)Bqw5(^XrnFI}kHU%JtZ=Jx<fK?^nR9Y7}Dl2@Trgr@Jywxt;?7%Sk%@$BBfj`^o8zc-LmRM3j@a?6P324^&aOC%7u@WbrqH9M-+)&+hOH&Un3f<xi6Rz%tArP*hQ<D?)MrxzV1$UuK3V6GN+4dxL14L0-F-db@@>igmUlHEaTc+c2lO}uyn}+v{N1ya>C-XD+;^pRQ05p$O)k+A<f{B`%M}LUZQ`d~NVf4ONgXq4K<^*uwCOebR|47;>ZqY>+gfBE3dPmF<-Js$UmaE}f-f*)nqOn19#j`t%6+Iwy%i@@)L2K<x)>8x6jvz}167tl}DoO=Ef1a!bx~J}5)urfIBWzfj0fg`syPPnrdAI=4_lffK5)gRO1z4s<a?j}5&`(0=9E}u2$_oY)OYJtGM5|$1wa+KjamqhVbA1R2O<i*-t=uf)@E(2ebk;4ihDd9GN8E@=?>)_?aZ(vL{Cf=q7<V%azoLClR>jI+iw~DiqKu%DBx*@a-~b_{clvN!ED1i<2O5#}o!SB*#ia?h`t+kC4IU~PMYOX#1IfL`%iv}{#<swF3j_z?Pz4eoU&wxtusu@G9g02&MnXwl=m%~S#lJh2CMZL~00;z96<MoCT!+2T7=s!WF}6!-#xWKvvuX}kExK)`u#M-oSYkQaC20uKZZ8X%)}+?cn-pZFN?PmZBq~jziLnv4@!;~m-u3&wNx@C_oL-=~UUVz8&<(UjL<zuIajQ~rnMMXa>NzAg^En5I;IqJP;ofIbOUIoIP0lV-249QT`80!Dfw?69CAlF+R4Qi9@{vu?#JS00u0@QG0*Wh=4{P{Xs5BYu3Bar~*Cigy7Zx2ciK(10`lhQN!j__4qKp+&yJAa3j#*ry+0#Pf9Pr2HklU8&?67@8w$3{p=3aEal7XG8sXi-DNuW}ACdML<uLV&n5Av=*e}HIGM4av)V~`WdpyetB{>+CXs#D&RqPE<Qn$Bl!QR=Nl?oqm7aPGXpdr{#?<(l(3s>x5D$PPm+n3^<O))j>hpZ#AeE{R+dgF-{{xF!yyIA8ps&3}bXBO-$NcfPJPgmSG5D$kGW^y4@Wej8NpQy-x4Ztb)TR!(d~L*2sDD`Yxt+;v2Qk;_k5tB`D{{a(g6NUst1FE4@;!RcGK?zLGhp)Y?Y97jkwj?uPzMFdLhiUrB3s?H^y=ROl!a$AzIgjR^y%d@m?Q!(l<S;15sXA~{cCJqDgrQ`3!t*vTsi9=vh;c(Ug02j3ia8Mmj56pxcp2EVir!ea&_Sl;34;3|^;9wM5epT(II`h*WmoQy>4bc0oSboXqOs~3(5?rDI2_SqG(*Lg@HoOu93S4|JX(j-Q+_<F+;1E{tkGVR6-vXQh7Doo<bzAHM80VcwHQsI=5=bGk?=+r3U>y>k*tk#7;UHSHtgP^-OxW7fd8O0bHp~>U1Yh%KaO8P2@Wa@g>6HqGdfdj9JLNGNbqm-K;F9(O=x&*;0ePvpUbX7w^<id2++<Msz?Z6UnbHZPm<S_sJL}IvP&Q0?{4c1MI?7ri4<cXwzN;Xp!a>_HEH8=WAh4R4NaHGx1pim0YVh42SwzEEq`)qz)=r{@xow&RS0WVOP}HjXS+VkfBOjJpOl_DpQ(0Uauuzmm7X`3Al(V)FSi(_nW<(R2Cl@0C>z_`okeZU7wrPgy)h03b*2@z{66eb%MHPd3EQ+W&*&gmd-5lZ1{2aPtD-rX`%#arnW@%cm`|y~d!m^gQzv3RjfgPVr7Ol=hbbps)O)5AP19#L*t70lcUkJ#iAQy@a@%A1z@l9Z3#(!A2!!#nwSGq9GQ!&VVK%**%X>6GjpYhKEoTipilR*;Da*gJz-a#gJjiKic4nAtg3~6^pI#bXIj+Zx82U4}uzl#bnK>8${;?Jv*hHmG*BHa>WjXVX=$Z3_l@g(1Hio-yr$JO?Z+p}q0Btad81KL61$pee<%znCOR6LA9`Eg+C$gS}AF@dF%2ASjH8I5njlurbo;SO;lmJ%T;i^we{0>Lvw*#fr9C%-^J;of8!I#jg99aoGP;#U~k^Zx?s0hXax1T4Y0kr1mkL$_bK7g+;L3N{y|yXI;oa}mg2&6dNbze2?9=PrD*8RtgJ`JtkO`35-tn?z}igrQ#m*$VWGdf}a_-cryun4gZc6T&`|{P~39+d4m)HNghwivt1`iKnzyx%}nT(sBM$ZR{)A^A4L=WWuKxY6A^}2Qa}~ZB{UtJShbiewM;!Ap6i7x>O?AoU=BT0b^KO-{}j}hkWkH$St7!sWnqLpPFv4FO+sh!?5r^+%%jVI<Shz8QX?$@9R_To@+Esa0^tm&wvuV{POAcc}^E<PEl6I<L;To^&ENKR}zqi6*)_e7^nOkw}ET(NI){L(-d1U#sPg^{IiCYqvTs9o_`6#=!o2tl73`Yai`3SRLYp5x2@aKBO>WZPrteBY-+Wg{0A1=%rU`ym<r|dQo*&{+}3#@0N@H^j2~9fuEMy?Fsm|cwu(X2k1|pmIZI#S+#k>i+~@wvP#%}Qkl5nuc!!mu09~HXla>iNN>0kEd3St<*2twH<U%Q5*%tDfv|61or9TVHc#67ldS|kEx07cAXqR2FJHZ7!0O9+M_kbE|xI@a`$q=GAAY%#+0rbPO7BE2EYTOvsV|@>Gd_rG17kp|Aa(8>kw~!{4QF~w}GD-1ec#d>(vByT@-MYE;1^h37b$B^`_3ae&-#NGNGyCKZiJYqG>TnxzRDd^H985+5|NFpF+kR^$;){J|>snZpxI&N1tzJOZ(|2Tf{EP5pj4Q=AM{|Z}y&q29b-?Rl4JdO;)s*d!7BmcZ@lH~7+&@?`h6e;PpmVjJmJiwhVF6x!$uR+ndA?S;g;;iN<L!3~%%ZWg`A!JrNRgZ`n=s;?cbGnhD*LfOd3_+54+Z3_LshLIPd>m@;IwYTXV^Z)?2pA>BPyUhMalB@XrD8ibF0m4yh!BK^UG~XM7hoav=wf})GotmA2J^xOfHv-+Nes&B_$FYG&hmemPhVQ4)gx}7pokh9Uzm(2<ae*^>u(22l}$-RZ=X%9GqYw{7&VBIp=)o%po$a1r5vpQqWat*pc+LAxe-*i?2(9j7X2g+LU97tQ(+P*P-38yxoFZ`kn+4LNz>Dtkp3s7q3zgDBtVOZvAWqJud)KzE^k<k*|Z5;YtcI(!&g~_9syBu#uhWBy%+$`NhyuT!F2x?$*cv*CY*vmenmpN0a)@9+GM8P+R}SPbj`pulBZ2LLJ&Tx8trJ8^$Hi^A6;J*ccc4A&4h&7nP0mz;kOjgqm^UuxN>NH60ep*fSa`&)*ebEdc??R9>|W1k!%YYE@rv)`1!pU-+;^Tt2RyWV^*IV2QCX`7!EuG=lYdp;FxQxuT*nbbTVNR;kUcWd$!!*f@L8p8uM)0u0m7Zrn6`AaT|5u*)uL2{W(;6oyo-j@OvvrdYWlbn*g1hjgK?HkO|0=cpAs{-((=AV+iM<s)7eibX_^Q#wNL^uv&Bg7K7HE1pumnYE%4U}@*555Q6Mr9mpgJC#Xk_y<!zP!c0W=`0h!veux%av^F)lkO5BR<=o*uZM?%bc=f_AmX%9gsj1|ptf0jhF;`CqyMS~6s&}MS&Gcujz@DA#Z&AIU!pCOTM$`HmF`S!{j3Ok=Wz?Q9RIKRju!a4_5@Y5XNfMB{|}5*Qq$z?g`(;#;qujM@>;$PG|&IpG6a?-TPcB~Tt9|;Vxd8v=8^Lu2_=9;2pYd;1Az4{2r=OciL{^?;-+Pe<#-qe(9F3fryDVp;QJ746lkAtF;V8Eu^%x~Utl=Kuc6y$W9W#!2$*>Yd2FzOq((@z%2fb&osgrLYoURFXx|2)4E15=)KBH@a8z!Z`m-iCh{h@Lpwd#DCK_FXSUgTrMx7X!cEY9<d?7_a&el;H&`5^wjHhy#qyf{hj6ZgVN_MDQ^;JfZaF`WOogvyGP-VW>JR3q#PvExl&V-J;<cg=baH+>&u%vZFyW@CtH^>err&x7s#v3;~mv`8p6?*{qQ1i%&?{tq7T*OI(I{~5gtp7kj3m&qRp2o*4Rzw?oADoltxk{@zEDP>Nk4EevN!*bo$v&QL2ZIIyKxs0_G*EHKCl-BdOKfXe#)9!v@!BQv?}{vI_puEqtQuzkj>2Lxv^4QFjIx{8Il1)EpMwy{<P4=Cn6T$qRuU-LPza!7dpHP_eHB<F7j_0$F9lSIbI0Oo$FLJx8_*~szL$D&fCj*cF&+H^R|dgK)kb`r9F9UmnvM*~uQ+*Hi-RGU)oJptn!&WJR<UXYO)d>yrufl&V@2r(h`oc*0)p^KN2z|E>1dUb_B8x!vE0DmM&L61M;GKCbKV5Y(5>x+*9A>{E5uJO5E{wFOk7A*E>tl<QRVW1vVBeR8=hi5?Q3Vi{$7`5kuj%fz2||GD#<g~w__V0Kna`HKi6p~R*)a}p;mMIfMkQt!@i4xzk@j1j4-Oa3Zr9x$gf8kz_pFIYw`^FWs1E4g{(H@hPDd0W92|Z^lbr$gRWHRCBdt8pC-ZqVVXAy59E3V{(04dDm!Ci#qklX1ej*AXkrH^i>R^ao9mm~cP$UF=L5f!$`er73K1?an_8XAD|kqR<ipW`rO{%*?n(Sg>!uFruWT5`7ni+GL3XE{B?}eQ{DG)vy9P}y<yxWwYKDfjg0un!mQwfs9XK-wI8vwrzrt*lf7xyiR>e@$8T<V5q34Fu-M~d)QNZQtLXi(j=Bjg@-8Zr2!(fO6D0PfjItwA=)F82!W>AJe!UjIs5D+H#Ra?G%g{d~DLGsMx@AcU#{Z?>9$>E;=c<gi5j2g$2ZJoCTE(_M=nx|_w$92ZmIsuaY&#RJckGihOr^;jZb+m;6{1OuGc(bsnl6rt^g`S%Cy@p!~2Vs}S$cSsD@&AjU*Nj6mP5!=NBqRJM?5ewGgmrLoYw4;*qiSJU%GOAT_SGWil??~rxB=V>>bV?0`q3ueFVGlR7t^IhKmP_PE-QDI6^0(1po(0px@bnvZ}w@7^_2k|Bl^?>X`FhkQ(wv93PF53pz5lP_ZNlILuSJ3g8b(w(NF*|pt0cx+!f=X<P!NpU0T{9aCK*Z7rgg)S%kU$ugJba5Pz6b+vjoqFZewe)c)R*+pkDVSfx1^Yg^|cCL-38XW))|F#Rq)O9v+x;>4K54iyQXvVtgx9YoLo)vyDk!50fV{NzKR1RW}N54d7`eR%>NzRsngsB5l0;&e$I;z*pDVsOBOOo(gcs}6tc;fW9?m`nG;f#puIp}MTF2qefXSe<vf^o^2`1StAR5m4vKiYjUons#sENfz}>?T#zBxCm<x#_e@k^BEaRn1aoTFt>c@vWCF#_@_zTv4oO1H_eR2XO8fV11b0fJca2|Dqv2PV0$dH+u{?95f@G509JWrX&z=p8&N-pD8T)t+6<HtfahF>Y%ldqD>RW*qHitK!bhomcLQOlAu6?niKz;h9Z|?T#Z;q$R7HF+Q3bX_K7_|M+eB8Wm;F@=QqE8zbOHyoQgM*|B$LZ-I*R0wU))86XjZE!=f_~ZzN6V~MZVEOGgB!{R`&0;m}Lp5x{B8hB%rX%w%;TkXYDe*BEK-^NB^Qdr-1~K7GXGlwsqLeryG+2gWyL<3;yG4)zEIFrZtYqOd=)`N@1XU;9KtI7*g@Eu$uLWJOGL?7Oi&l3AxTz!31;OZyDVwm%cxDz!J124b2!P639DlCH(H}J)JsXs$6^e1B3Q~7YdVUI}hyUB;=0QeLDfmkDh-|#pdiSbCP|82y!>3!k{agW$bOzJ9r(wqHCfUc>+DGV;ogHn23`K%E*zYMlck_7t#OSywG{-2>#%<K5`w4%c&FCHXthnGS)Z=%F)A*)DjA6C=92kLtaW66R{3yplvn@G7z-AJ&|jBz?~V27VEJDp?fz#a(LW%7GKVXhh|KQ46`m6S=4S!o{xCOYHtJRVvi9goN9Qz=e-gX<`hneY2-jSwSIZS4$Yf$c9n&2{MWsxLbV`BI|WR*b<8MYb{I7cCYc%<I306+#QuCL%jEL-`=2TR!qJ<$;s-=(=P^w82pq3Oh5kU7TXWNt_%*Y#)y3z^E-&<D&7%rGt*Ur91@0CyuSVL@@(7k$Ab<+e)Yw?anowIDN;leQU{ffvqA<2V1v+DmEH7BMuNtMa>3potVC(g;qg+J*O0YhU**pJxe$sw=AEtPNND8<;?i`IrqN4GJWlf5+a2RY`?Vm7t`kv+AKa^=d&HbLN))bDH_F+?%8$e$|^eB90Z4AS2_?cVF4uQMFf}v#!HBFeglz^$^lg@zd>tzc=3TUfZMG?Ef6EnK}z&yml>?f<xK6Mt>89AMMAE>-g@x+wAH`)wr1p5OMBKq-};yznq_-u3l&VGW9Jm@Jk?`X$ri9ztR`wexk73LK*Ejh@lvBY5Mr9wUa4}nUKW4tnp(*sC~5=*>1o*~>r`=j)Sy6K{XyeODfKOeKl`)4Gg@dZq-RXQWi-%2qmx6*N0gg8Enj|OvD2^ZV2?0J$thJV+E2oIGJ<cyY7*7f@b+==7Edh;wo7Jz{`oFkca9%6r#wLo>ae5_9Wk?5#tLJgH!>qEjiR0%!wrm(*#egh4JGNcSYGhT%6&^fUG!Ms<5orUa~;XK{Xzj$tfzpRPNp-2wO6%)Vnq8I<h{*Hj4COQi%3y;{BN3|fUP*SbVj41RceCnuF_j?50`Oi0CEh-f%;+u4W+0?zikl<~lJW`)T3YN}4Y$DPY8pjd`E6)M34vnm%@Ptk42#LVaBPraBR|_+oN2*d~A-FY=^;np3|N1I-RgJd{`GufFrT!$Z>g;-3coPM$UILihcU%*0`(8I~ztsvVYFoH?KyC)jut7h7Xi>#0a;7BpNK+(K%Z(v%j6y}U&)P2zEZDuG1GlXZ6m9ltOYDJlDvj1*!g(q#AZMoL7l)+7I!aW%%ZQJ~x4>`quKd;>bymUjG3_>neE^tP$o(>!&F!yoY$7?Z+kJG1;wmI-!FbtRk_*e_mmdFZZkw**@YF=AJ0J9FX8<EH=hHmm<fZ%7_`sPRDJ^Y@tVT7{r!H)^k`|12GNEWjQXYF0p4qVqMV4re5DWrR8@k!5!>*|A*^M4Az4Y8ZbeGHtNd!h&B9OkW<kEbTyU^t99bj)5y-yRrXh%@S*EyCzO^Do>$;>Gr_=LLS7(Q_G>ZQ3Q9Us{WiC4nNSOs|y9$h`7N84~z#L?m$IWKS2jEC^TRd@*l5t-D(GC?;l90Y&-<2+m8>sb;*REZp`ZQnKE>g=9oD%u(ll8|c9GRfqz)4;GWD7iN&PND`P&D({NjqoTLB0&7(_E?*4CYLn%09v*;tp=q`P<!M(WYj(h2AcLb%M?bCWyYpEWyd{`(V8<aG^;{>7jia>*eX_{WDL!}o(PUA73}Ggs-XUpGFdPH96m;1)WSDPTyr4+J_}lh>ER@@EX`F_DOO&%t+>&JQR(#rGOq|(!WlQ2V&g45l2hAUS6XfiDo7by4PjW(^B`&Pa8db@4oX633bzDPxZ<}zms<m7p}5fVP!oE5?Y-fdj0UFVr}CBuo@%vNvd^;KJ@5!(fcaG^OQuHubRASkQ^Ynt;-(PmM=}Y0FxBmDKuHf{vn*unC&`@T{duH~*IO=wk`Rsu9P}3sVBm-E-2X#>Q0N^)bc&D*bk$}$=fQr_K!lO?R4tT`W-BcGchrhAi~gB~ki}w+!E>JocNMGH(KvTRp|c}occ9)(T@zO#G1krj*EHc6C51V9FggQ%7?6Qv;J5Sxoq{ePsJDE~kTcvek=U>shUMs(Z0z2?Vuj{8T?{5B8mr9_j_+mk%o~S^Fxbv~+?x9O(ZQDS6Gw)J7@qJu7+@F?iJAI!0m?OC77)(3d;Ae-f~h8=>Ou>Y*XmNipwV1Y9g;UEu*NkFwIr#a@6LzI2;ugIrbmKQ91^`heeP(jks&*;Df;2J@MzsgPpm9N!|aZ2!n(a~f}Fvt!uvK8Vi|s-frFj_td5n+nkKU(Wk^ya`yG5Ng-;U<fa!eXp`h6CTC9IQb5L`h5_Fd9dU(DLqA(!kJc<#z#MoF2C>mp`w$`ULzEBKF!n11CH}i?-Og~a<E_FeRoD;pSKIqgU7PtXqF^^b?I*RguDlwNe#mE5Wc-wrijyv_o{_GMR^coN9Ij}64+=vNc-fkETHrLh_MG!g=5E^oPzp9J=;2YyT)ke7Z&tiZc_GC!-Dekqf^HQ+x^zJ1<-e845>-vL1Lvz?Y0-N*NyZRzUE#X<-G$7x_$K@~QfFT-fbrt!AumJKBI?_`%L)nS30uIU2UI1ck`!XEMkGui4IxyE^sxx-Z?6`GfOYUro7~aXt(gBcIq*wnPvza)^GyqZuh18B|(k8NKiuQQa|MFI?9mv`)qzL$2c77oG;vMg^IXH8&5UsH!FSa$(Ex*^&M@aG+78LbNV~2tE$t_C06U#Q;%N0pJ4mN!x3gyr`t)Uj8dx>;3>bIv)=yP?(pu)=Z%X`V;6P$~}=YJ1&&Rh8&cdyTE+*$U)9lQqak+PIej(Khey(~E+BWIcPL~kv4^SCY&(G*yE4)tSP%GQTQ0t(nWL^TW&=bSaBS0C5TDrvvCxDafQ_YKj$?9_eXDwTKG!#)9rc(;lGsOJ}Z(v`%@`e;;vqYel(4--<!7={o4^hDsJ$rTmTKbdml-1*FE%7=fuy4sy|4=n&Xgb$v}6^jk?m}s{s!?K8>+z=G3{H@cSY>^1;Ql7WHy}(N?KTiu!57nHU&(3E66H`XjMP4CF?v8(z^wuGja-Me#O^X88s1W6a{t5~B6Deby&0myT8iK9^5(?^ofJt2?+hyXD;DVDJBAoDO%L|sQD#}WTi`vLQ_a$t3^lWs}AjA#BGcC>EUt@M_O(|6I$Av1TvV1Bt9<mOB&ylFNrr)Ino7Yw=r>LB)gcwt%iG$?H!peHMH%&;Wnl9U}Y2Y54#@cMtr@{4B-153vPi|Vzg+EiNO7X@9mK03vnrr<!C*hrXG>wffz!u0oQPYOtjTR`Ww_ltJ>g(&SmA?M+!s702mpxxUbgh*0v7GX5j+kC$%~wW8z0gPR*5?b6$MtLSG5Tx}#_1{zg07dPLu7yTOr<m1508u@wq2_d@{NYks|Z7dFRZK;CB@{AzAI5e<v=~D3b$tzG7=9rIjihsGUsCG@;RX`in;<+c2$|;U5kuo<vZ8%m@&Jl*r5JQg$-VoDKa6p`#RR!ya>+V7aEDyN0;xaf`!pL3KGR^f~o2ILE-1dg%XDXgZHq=QS%MYw4%LD3k0Y6#KWTPjUS?tAL<{|kf3<W#`8cV^n*lVnIIf#RXW=OGykshH4ppW*ZWxnNk}im|Ju0O&!)XaI@&IHuGC-SVbsYfz9^!NT^PEL1lX^Heyhb`?Ros;$xRqn!8<<?)#_JOD_XWXb$>l@y)^|;gbe_l3CO4Cm+P45L3+vf6Faw(d(Ozvm$oTK)cRzveifqbUsN=nxY?*kQS(r&0L-6{D0C4;gDwL{f%~GxfRjWpQ5LL%U2z@HA_#1^3eoa}8Wvvm9}h_$AA4&IN9F;wVA^T8^Stw8>O6j{VQ8j$IziDtgzKhqB1(0M!9S(i9{xx46%!DHjH9Pwtxb4C<CdgUoGtIl1C8*n_$`S$tx6n^1P>|~;&q+zc6ij4Rn<oQcSK;6SA7C=+PDw|2~G<|)DWY?krntBc-0HcO3tgIu+QZz!x>7Pgn+cHTQ8NsF%%d1oTRIgN{JJd3K)3c5C6j`(H3q}3fp=?Ewx9YJP3AJFM*~dEzc}?#iW?<NEU$)7IuhCZ&0*-+*>+}X=jMm5a@3eXfsQqZR&qWu`3vOFm@m?W?-8bfQQtl0T{$h&6KYIl}Om65u6+PxPgYy*p<Q@Ztj6QEKuBg0}r+`XHdh^^HMk>wM=l*A^wt%-FA*S1Eh`1Di`lgRBEmaXUdAozFVjlI{)nkA3}<F-W@5f^)1e_EUUH8a#3lX>I)4FXC|J5@Re-?sH@YQKunX*tOk>R4ZDL(vQyEp!Z{=i2?jE&i_k?u*uresVBq&r))zj1FA78Zj8a9(QgeO_Uz21|S9WH-cT~7!k-&%r?01hapr_XfBz;6Td~uWNg<JTTl#~+Cy#=@gn5JoN?8|z-h82{Nl%WXehHmX*=rFi1<rbtIkcUL=Qzkd8Z!hnzTv^brjf(|hTVC;KO70_zZRfF;iLt1;a&bdP74Ux^56(9l1GJsmT5Ow#+;3m>LwYI}cz8LJHfOHsKX}@H-jl`NW-s8rpAluaG=1l`U~_HEvC~qrJ=aK;)f~BBk9l&zvR39{XCj-2kNH+kbmU`A2ahD~2h`F3^poGu>+w3<Qn3FM0wwj4;rwK&;WiHyMt*)oiuafy+kzoW&FZ4{B3Gs)+{TV9-I3VAo_+;4Eh?$)IW%>;$eFI0@Z|eoGf}w_Ci}ai<;MmtefBp8Lpe6eqtEga7*%>x#*{G+?wJH$%WMEY2MH(+J+Y8x!Xh;-(z}aFQWLH2mXvL*L>>Xe7pndjL*`2?2Ny+S0%|ufX~sEu8fI7*9OQ$?`)1%m%MvpoSq;${{1I1+^1Lr@KI+Qt<WmHUcZxPuW+gToq}U5x@#l(HBFB<F>_>BNGKQ0Z60*t>ooGa_{+=LAS1RAm?$u!GZ*9F?dN`wVw48g8q9O_wl5=wVM|Xy378GRHmWmrXFMrr7UxZDaT{3_7;&A|REhFJF(p0pZ#vF11gXgPow(!je`1|0d3bHP{Qq`CGCLh#ouK*V-QvjaAq-9$oHl|`nvG6OrM4lK7;v}wMbnbNHHOt7wSAWCbSbgqtHrZYEmi&AeV&P9pz2<^q_SgN3Nq8+wzGkS^DZh-FWN8wPM8Tx&YWXoer*L;89Uo}zIG4RsdXZWZr2ZHT1ad8i5VDEB1__Twf#-v|CxY~T?{!kZ#rL3}Xmgx{Adlh2mu_vq@hj<B0j1Om`?O=%;xe$iK!R4=2Hn>AJIC3fZ^x!JGBqgFbD5yVM6?h;*IXIx1)to^e$uu2nDb$&twxExuhqHbgi~bBSJUKH#@VHuWqv48N|uEC@5gf2vCTEMfv$m6287rQsIdQ$u7qoDA;gNX(u-)0DuxBU3Ku}D-INfk$`9E|RVJeuIV$F<Z3%+RYz$}oLE_rGhAIUVwu<ST1io~J-2pLf?y-$5mX!_nAE8f%vg+kV$wEju_*w?zD8Ms=9awutNroe4G^F#b?NFR9bF05-9MpxEO4}InN4ZPpKzHcP2`ChZLw*VVzWG8?CcFvk-LWsLykbk0u4T(>TsT<RXHmBxr)@c6h9ds#wj&9+A-Rf|tj<fZTL=_H8d4L_E)!qm&PYAakaCr()FG2BGI-q(HcLm~1`*<pz-6mL&aZY3bo&nz6q@-i#D+Irq=!Xn`P|k&lOAWOl;XH9Q*!$RFPi|=z?RTgQj}d0*yI;mVS8p*Yr}8Ni7pN>f$^~1wBfBb%1;tH=A%Q)gYX;ODE^OQ+yTu)B~K+4^L`n*Dy2M7jDyy@lRlu}D>)mHqAe(6xe$AhiT--#1q-Q5bCme5xhFdj149+0XXfJ-fAt{ahnsZvpqlXHu#yWGMSvfS$-n4$rt_ssFj!K1M~tVtf}Kx3VmAYZa^MA-fzrfN`s_}++vD(~^`NN$&}q>2Nhel)gn=Fh&pyawpLUVa08C!Ioxzmu<K1hDS$>+08UQh*)LeC=;0$+q@rI!b*;ko0Bbct#gB^;1Y6w8E(<ONS@}Kg|@n$R%gL7nIW&Y}_pvPgt!-sy-PZrUz*53m{bQ+`h+zu(x*Zti<-m5Yf@MxuHyhjTJ@ECSNG5Cil_U<ty^bHAJfGbwI6BcmiQXe-=2G;*PW!*;-=a_|hp`;flb^L77kn%6HV}F1gF`lhD__AzRi-uwCBmvT?&0$PGT7QtnUv_=Po_q0u{zh9$R1I=YE(8fPZ4U@<?f=YAAz!Jm(mcJs2-vB`ctWPe1p9ZpQp*Z_RFnA2JH2=2l2n`Sr>M4=dMbUe`BqC#OkV8Brp~h^vyuD`pf8<doM&a?+>InkZ@&aJ+)!l@o0$Ook_{G-U0T~M*pX0*e*X5+2q$b3w*~3L!2|)8;6nfV3Q;@2wafD(WID2d^+5`LMLU6|uCVuZrRQ5kk6ME^THXLcDHUQpT03OW0ULt!tJ-eX`h6K=dX5eb5Wj0a7n?p(bS+|j^=57inX+icI|B=pKE#3Pvl&P=^z85=j}T~h2a0xUBui+y%v5j8YHEtO8v}xe{2a%Gw>+c>2u^{x1l<eJ7J6tbf(?eDC%>|1C}zI}w<yOhj5ZfrEkUHn<bn5v_K=P~1g+%c)S!$M$}t_>lk7m07^ZO1Z?d%OR5xv>j#@{XkWlqJa1nOrnhQYp=DSMRx1V<cc41@|iC}vz#@BS&Zg!&5$@qaxu5HAwqi!yY(zzEy9K*tsL!ekc_|&mz<H4LygWocju`erW2|_61oK$o`8oRoDpjqI@GlZu(7r^BwW+aq@N$9&GA=C%o7bsmDpmEIria+1cDTuC&6^pmg-e<)SB$iDvk3kC@^H*dHcXF>GA!U*FI!T;kVYq%S;VPB-6RFj!tuG{`N4fCLN2c98fxm^l*X%j2Bec9o?XE{#oEES>E9&m-M8S1F3Cep=Aqr?EJB|@(#P~B{V%_neG%FOAXzeFzlJq@{sKk!{-=!bnQmI&mFwyqWTaRx~GMu-lro>lT$s4B<_`V?xREn2KU*8zyo0(j90&nTWQ!6l^=BR_l&+aV?b)ep0CT8$`>ID?ibOQUxjm~Q->!s8B|H&RfA5j+5<fBSFx1Ml6j<`%JW)f?wMyhpbDHTZ)Di@&`L#}Q;rcf4J4fFzOAz^8tXrz5h@N5v9{kob~ZB~>FUL*jFvPb%dEY{yxx!c$>lPFN}U6yVyBQFl~QlIc<Xyo;Y5;xGrN4jDw@QB|po!|r*G}TMwUb6{;m?9SivdDX6`75~}<@^Y7I#bkAX&H-ywUAUaN<W))in*GBU!!`@7Zd3E89^k*@1)%x<O2GoHE#&|C9H2$u_qeyj11wx&!6_Ad(8T4;EA-2a`VyJkOGEF1Y#Wb#xff)TBRj5yUrvNk!mfj7F8f$Guy=zX(iP#^p^}o8|55Qg$cY%l3O^~hLsP5tBGxtE(xzz6hI@i55HF=i1e@P2UzST7+}J`2uPvqvT)jn9-)eBQL8rUkGl2b@oS<fWJ#2bFd6TlxtxG=V#G6WP~$=#tm)d2moeY-<G;|={WeLAt{|^L+V<GS5LS!{N82k6C2oY*D!wtucy#I5fYHh1O5iNzzlL4-mcQw(ruBE4gs8LZ4HO~E0Gynrx(`vJO6wV!8t@_!5yG*yW*5{fG!gbmko`oAS_*AewkTRXo@SR+h?j^OoK~z+58w{^#~$Fys;bJlI-Fu2G<%N+f7u;2X3Srzda!5FZ=o^kcWyvhp1?D>hP|gwv>J+7vq&M25Eq2ikw@A0F7lY<e*l;IsUt^PcJ%j(Vl{xgNytkmkKopnqO#Yk%23sq>fi!cMNcq{+=H1&8{iG^<6iW^PH%t;=@hA_-Gzcz1l8j)yktW;IHQGhRkO*pOJTth$U6zbk>^{pZ&<<H8fK^KGl`@PDeoPRMXCbG(UX$U-ky~llH=ID%e2b}jkV^ex!+}didEWqscblG!_vOkob=1S_whtxOD{S0;2|gDHc`W<0^B4^>EXn9{ea;PH?<dqK`#eTK)~GTQ=0XPy5Si?5f$f>JLj$dD<tVInLX}}-j8XOXu=dp+AhUe?;UjOZch#X(C#XZvgcgsG&HhNq(%(USlqkag&>)AC1?IZY8Zl3@`l7$-Y*zu${r|>AM1-BZa8xGDntO}$@u}M4qzBmw#xo~{v(Z0Abv9TL@EG4e5WjTkk97I8Gw4<-X+Hc63T>pm-Y5`@vv=L30NVO%E%XRw|KUK)zsYMX;7F#oR^*(Q3tk-fH%ab)}zsFn@(uniyLd$cAY}W#QG1m!7>1ZBE~Tg6V$*uqy*@75lV0H6ashX&lw7IG$svQsV)nSzlNn^Fen`)>-}}1Dm#Y5pTbg?t-3r#a_n6|VI0Y0G^t^AiA?PahzEiUA8~B|t7d&Ug(19*?aC)f#%7BraDRb51?0u+0Fip_C58LKS<)(&N6m{ir~3A=Bwau2fXU_sZj)Rg7mnwefXc3p?v5mrfs(Vj)<Bx#RE<kaCx&q--<l+g36K>(VV?X6Z#bIH@H;za${PAhBOBe|{tXz(0KeTXl7!&io!S)VG%TO`LBbKw7P)}p#`I`ZZCHi&Zhc`9YS!(#h=f@YI<blym7HKg*WyFfuAF4Nsg_t!J0I&3rmto|$jwDk)^&5fPDH>RP=C9R7HOq&Z1g4EQ*bE2y!@$}H1%l6R60F*``QSEoMZgsMS-Yk&H+Yz>m50L(j~pQG)99g54l=9h)mLh&*BWhuNb;JJCw-Ko$O0zwnBWWsUQp*b|GyMdHf%2tMnvs&eW;p%XSW7s7o>(eUugZ@9)V>9r%?ho3m{KFX%)P<c2*mAtWSSsc37-5Shj#QTL5bwTBTi_<hR*akSOQZwZ!W%(u{&>2}bl_|#{%rLH{Sh0&_{6xzF1inui#-^o>p>hG&edQQLa7#oI(xTGeIf8(MkQGa$C@wabx<VVXu)H6#t$yA~~LxZMrD}FlJ$lkw&-sW_kJdu+SguXQ8^H{-D%Q`Iq*GXwt;lQ_J^bWy}+F?T!)7us`;3tViGPzsIWgX4;(RG-7TA>d_Z0GO-JPqn3xXUGJVkWEghT;}mo5E=#uR7J|`T^I^^`UiV%WVixJJ(vFNf3S)Q9QGAejrLo6u}hr<Z?PH0mLfJ<6%Lv*2V-h4n_^Q>4G)ss!EvN|68qFSz9#>y$KMSsL}QqN!(8rg7{+Yj~qNmjOH*uU2F35IU$$+?FFB?2^NSu5^?~vHI9BW>~TjUT?Ad4AgWgIPul43x43GA#GNLdYY(Pz{hDHGL`V@Sxn!ui5v_0<+Z&F!T?8h;f?ZesoYDkYlD8wHkOcukROGj%-f$cM$R40#HpC}C^C_+bLmVSYu7CUng-*KqiH2i*0`pCxP2~U4cyEg*DurY{if<F6I=}N<D1mxT#OocF9uS<-X}?Jhd9BZ4t)h5xy0r14&*c8ia&JUG><G{X<aQysoy)p@R)36ptxwYn<2dzr0&$aIFnfxC@AH+aTw6YSM7oDiERki_q*}dSigKE*$Cc9GWbN_KMFS9}o_AeQ=pZoF^3gL-S8~f+fHW{WJ+3G-)|l{G)#j00)O*z(Y}QEW{)N~CAANwF#Xym0FQBg^Bt_`v(<>o^LOoNDxku?W{<tv~Q88uny#CO{k!~M8E_jK14~lSz8^bkCl+2x|FfmPdQT^FuJNPsSDujtxt5kk|F8li*r0xW&Emykq?=8*Ia*`CUJ)*#{SW|==D@eSq=j=@kO-RtE6<`@%IVHS4>gmcl>kR$r@|{l=50#HXTgbu4=f54qj@e(u3rbr6`}Q7S0BO+GNYeN-?S)+my{S(cjdCG~!`5a0HOsZiPcUvJD+Z`4)TCUk`-<NG9X`H*Sml40M!%ZGIUT&th_4LEBWZ*acCaSu9_#JU>9@G{h7d9;sTsCrs@nZRd$+?6s*NcoC0Kf2ETUz|CSK?&0DA@?{mZ5gV8o&<1es5)>lbY)L+5cXpU=y7^P1X|4jjt>s6$SIDST$b9zaI0K+0D|<2N{3BvWVxgRqGR^r6q=&djxd$4h##ENA^==Hvlw17WZ59?dQ2Ve00ACjM({g2&Q{2X!y$bn3>fUP-}xBTzZH2L0Yb1Dn12{&B*Ug6Yt|VKlot1LK9G{RC+bh0dq$j4hjglE&}pRArn9lyvb*S9h#}XQS|!O=ALN%9QO$-2_R+N@5tiUH<|Ps}NbWO$}dTbfg;l2ZZw%AnaaAv-opM$U_YDi-}}4hZ|i_AZ{AI>Di$RFPX2wRp)OhIqfi@Nl)T#OE&IIH|X)k@lq!^3E21OoX=R2T*y`ddpTk=??1PBuYyme{dNS=&cM?~7C-=OJV`ayjHgdHozs(bT4)h!#lz%wg4T@gqYwR<liARN(7(-y*d?Ll&;)0)ESkm;Lo*$;yJ!f$8+Tu!X&u^=i)QcVj9Fif43519<Ng3_s6g=|l&ac>9v3iN-XC}jPFrdG!$ce4v}Ds&UCYu5G2B`S8AfA2Jv4nq+jhf>fG=-r)ilAlnB5Xzk)KvMb)J)?H#4AGkrZl?q_a{#s2jkQ1T#YZd#^nC!crgW;WUmnox~6@V^4(iJ<q!of?<U!zXbRZC3-!?utAjj^`{Kf4JG=Pw6Zz$6H4@8mNyBGunGUC#MjS1n5IcbC+9>1X69$?h*g`IYP(jY!y$050UDh$7R!f~e-3=;sENW&UeAY10)`=b2+fb8!FHC%O-k)4yCVZi$y_2vykr~rZ+oaL8j<2Mjg!rtgM&_smdjaOT0|&BULB|0zn+*`zt%Vf*ac}OK9{9q=|e$~l+Z!CJA}sL;#q8Si&5AX$?;82e^%MP#J1t8j?SlBq@~~vd#oV~;t127><m4sPUUz2W)2s-c&QYQDu<N{IV34`FCf^9n_)~qluKE<7Uy?*JL<1l$bLw#0goqYP7nY&zW^^z;#UlsQHo!!z{pJp%;QHoAb_St!L|0><C-R<W$Ker$s=I8;H$?i`2jt6;5a1{MkcWW0c_hk>T=0g$@t%uk|ZuL%=iKlo2BX<c~jlc7c?1>Ls>?&VUZSx5^0h5?w$}ei54p)j*b63`K&WdI0#>TQD;{X&^acSu&hW#ptXN}pFUT9h{{s9phd(DVBGw&IDt<353F2}gA&o)SBBrVT9mKnB>X5T{|+PqWcZJr9t#LU$oXR^<Sab!;y6ek&}Lj1)MPkiD$4Mqh~c*J<%?hnZX+=swq3DS1TzM_1L~^i9b4A)St!{BSwxqgf;7|K4<wad4=z(C+!!W^@&X9tt<rq(WyjM@=%xX+E=uC?VMbG&V<?OSd_4<L%ZuMNKN_-G6ep#up}{iY+lgMM_PHB2TK6n?6QZ<FLZmn2@TN>xn?6fGan;oDcQENsa_f||h0)#CJCr0{fG8OZ)o^ynR}i9!*Hxz0i?In4Yt_fcX}Vg?B1jxXDW*M8LgF#r>1#i;-naO=3^hw$b8cgqpYS2v>wZE&Uzc6wEIC$rHl%TA1C9RZK>8Ph2Zm#eC)`+4G6whJlSSyOQv+2XU@jtg-_iU#(Cgb)J1Wk4m6?cURIA)9a~w)b<<`Gvo<E{7A{kKG?L@*76^qR_!{@m?SiOPf{dO<5IB5Bq2yLKUUi0!gqT$1d6T!_iBc(dn;mpC05mW0Tsfqa?2^W26h-eYWLtj%7R_Ue4>xpr5rIO~}?oQP3>UrPQ^B~n{Y1v5%b+1g2`kh)!+LJACTCg?}J<W^g@c}D0Wk+<3l@|QpD|NWyD?5<t84e=7YFA{y`=&y_2<k*b{vtM?r-S-3n&FI@p%XcYw@~mAZKP9(T1e6>5ZpA5KtTUu?$iskK8duY{cd_1iMGm<WazakNjFy>F6>B)_J%`M#=OA7BJ%*u(w{<TnJCLNQ>ThsX{PT~xp6MEPc~J;ZO6NXgl_z;^z4B@UUEH(l?WMh0+-=Q*Z@r~5Lu$AMEVVa@-v+XV>{=+EYyFaJ+X1$@EBk_I5f!sj$x`s20&rT+ctLJqck<QJ804$qexh?B0C2hXoGt&RnPj5+blci&C2P`jM(?V0Lu(ap%nw*VgXs<(_g#*VJW<T<T72uD<NIyr|GT;#KHBuJjT$xvA!CKQH(Tsna`KNTm3&Ol*@xRjW=61%&T<av9>5|0M)P%g+NdcJY-**k~z=2h@e(3^8pxS@>i2}uTOc6ii1J31|=$W(;b8r^m<*^%NTUV;^f9_9I;H`{#|U<3sq$ogM87W&+7+c;QfjDg5WFJ{qx<BeE3I%J2PtN(`s~->oDO%?*gky5dm?ECQ?ZLK>n_m^}jF0jtho#|6jc~z!_SQHa&^1ZQk=s9^EYl;Jw0R1zYJL?C(kG5Gn!SCpo2I;It2g(#0MTzh}i<<w261l3D2!k0OXNRpkGY8Zuc~^x=S6`bvScOeN$L-h##YLuK0WC6inmVSI@ogc4WS=s@8+^5M(WBfrdO3N6H^p&-)2{}J(GaP4sOfk>+WQ_v<IJ-kyf$6%F!63$nZYGO!Sa40Z#+zo8=u^7PHDU9CM9)Lz0fqC(;`HDyCSAqS@P?iR5UTq_hCAsCi*Dse|>9WRfZw_x%c^$m60iPJ*(-JUyPH+0j=JlQK&WUs;zbV|y1|Fx>t{K@-5;~VYE{E6l|N4^zRAGrPM3&A|OSRmBnd}nBT*#vCNNcml)5J6P?RYMD-^Sw8JNxO<RWw>x`SXw3AOXt<(8T8??Z*LANyL$FY&a|z$y2x)T-@VSr@>pO4W`FutbAI9?*^~3ro|g&6qNbUPMm_%g^To6Bo#%(uDy_rC6HctT6!x2kxsyI^e?v)H1QcE>-z_R*+rGQkb%#~ZiKS0fXX_-jeH50(6!B!U`|vUOQw@hT%B)JeeKF4bWBDk%&;Lq$<Zs%9SH6u!)ag}uB&h*X)LcIVGjRyWJy_{OF0-YvKU{GUa%a}m~hmFoacwO?}jnCl}Pa)qDER6k2nmlk+)#s_03``MCygyoTOx408s-~0FW6`=CYS|h_Z=t*J%cPw=c)JrpbE8Cb;2WC{-)i7ZU80Z%3LA{fzN4kslzjAV8c4LJ65djh9-u%IyUeDnG$ynA<d23^fRu4B;}xk)Z36hcI9@Jm_bIWq>{suLQ;6fQL`9ju}-g9g<OIMN4!eXkuo9+ogawK<>KqZY35s*4mNkP8&=ls9zEAC}kmAa>sO__`g6Ab@!O^IK50wG6*#hJQ?Q*%=uOkkOx6h-(N=hM_X(^J|gLd76>@>&p&s~E?0E9FifULP`NHGKBt+BCJmN7y|ah{Q?wSRE$0@Uap)Pq%fwkSBi8p!1Y<_F`f~!q*es44Sll}YiqEtP4XF*cT`GA~)nXW>^7*x$VbS7H^cMhcj=Ey7YgX+TDWZ;Fdudtttq<@USObsmiSE`wO_CN^CpLC;LE|WBUZ{?amA@jqpcW7#g%kJ}k3sk+H(X}Gx|%xIU|q}y^{7}w%Lf=RHB}d6)7+~;15D_3xD(mZ;`HZ~*(2%qiATR`1nvGJcch!AegNI|-)y}J&=g6OvM`6&_giUp*Csk4b>Y1ms^((Aog%F&pynv41xFPLsyO}wLSo9A&SDulLOT+_J8D`n=XL*lIb!MbQIRJ>{3L0o=KTVumEG!%jKG&k>%*s^sqAkqrzm)XqfPTtdfVu=o5}x~W0;r_6JiK2VJ;U`4b5;R4wZ}cy$BM;e<)%*THpHDSURC(DK}1AeeqSBC&&d(bzjT;%6PwU+?H6!+v^pU{8FVFGT1$NW6v3Wg9jp!2_IWsLz!H?Hw4*@fQNdZS-GuNxq<TvuwCO2zAHfXYNBB(sG`WPzfMjK6y7$811h&X_>H3!fGP4)heFJccnFcrh?>TeNiF7Yu)DOyPyNXUy*|E1izNyYvsQbQJREQ~c&5AUVc$HndyDrkTzwV`vMypo6st#wNGUZ-x^Tt6PE`!yFfv8t6(@-p(x6A5%^D|&mlV-l=rw4@IY_B$5LzzD+-iljz;e<&*4J(Zab19U=k}K|CxLiVVCQ;eMj$LvJo(0aqS8tzQ6rzeQ(v7qP>P+p`!s`@Pb$8wIny9GR&>cS@=2s}D8EPJho|T7tyY101n{0n)>RQ7z!_XgnK!0lvskJyCxaKzklO%7dDSfWH49s+L|t=f8$ycMv&CfvK6pM9UqQFK8KcQxF4Xl*KCzYMl8?6942Gvf9TZbWq?mM&55#0GQd$j=2aA-=!Uo#H>5^obb+S!z3UHZ425%v?Nkr(tHlsVFN((ckP!wa59urd;W_^<k2Y8XGW<{#;3A;q(NadJoBYZ2&ni~ohOi%+0x82h*7U*y<QZhFP?L8nypqMaFML;6NkFm+mG0FD*#3#kd<PSt{15=8hsvr_c&*1y`@N{K7<D0PC8P--Ms;ilji+gbpkTx&1+yo<nAT>?F2FNCxap%qKh32xSS!qu)1iH3@V*j*7NnHoShI*2!E@f?%J*9_tjvW#loNh&;DV8pYyrdEwq3?(Ud;@&hDCntyUbnznpimK-zP5wMnIx<=fdaQk3WX?{P@*vMKs$x=4w)biN!|lkxBuun6BU4kkltFXjEj1+J6RDaab+#6mx+S?+Gi7@B97B|ox&fKA4Ykb9Q)f;ka5OALipg1+6rv3)pUN+mDL}S+*?iALnUm9=unmcT1%#pH6d}38M-P1JcgGLMQzM$0w!jqIsvBO+ZxycJW(gf1IIiL1Cqc72L2Y$5Lp;aFx>S2Y40L-ElXBDm>K4_%fObY)r<vMiMAT{c1<P#WHkRug63G0pvEIt>V3U6oFZLsFsIb7z}`JQB<wDdkd@grGfZJXAHHVN>Tj189HFMT&a{fwJc~z{L2$zgjrclz65N$ea&*9_p^Fe{4ra`;{yGm%49Q*S0CpS^*G%LMm$J->T3ya~b2(843Ih}yz6k>|dXG(H2G;FlxuycpW!b*K)RYaE;0Wi05PHKM(TO2%Qh0fkxq3<1k7SS>B_(-SKy6douM52wdhH0<$a5`ZLC^qx=zXOr)ERY#5pSYnS<mSQBEoZkCh~a(Xm9juV*Zu2*M<u=lvB1Y9}O_1|FAjXmJS@~ENmJhuOnZzXBSSKxFi|w#11rPFfp@;I2eW3Ivo~Ibx>8Ds3C3r^v)w@!FHx(+L8E(Mn0w!rUnne8t?fkX;zl(A2o~r56F<}KNp2e(W~K_9RC2ctzvsz|HRh7hQs<MyGt&IG^|~$DO_AI-%4nAY$fyD^c1J~`sj<B)gC)))No*p3ia<_o{y*UM;m}Tkn63?zS;uiK-6EYodOAKb^JcCKJ*^zHP>$A(SwtSfU1RSV}RDKIODNNzvf^-?4mwj`v$3@974F4z1}oz{h-pAs-!4)HUP7+>&}D{IfAjcEC?qNN*`Zc<tR~o@T#Y)Gqx*IR5uxmnRax^Q{1>L3X5Af%i!&EK){1?q{q2fGroyYr&*|Zt+#Sc=9N@K&qT%9ACu_sn+}bbV~u|?A6<wH&hc{k!;9ksRF|_6zn_ja@DfZb7_We5gdhe1&h1XX;3Yg5XhXb6hD!F}SCad|vh8s@*Ftz@FEaYGPAZ*Wgkeh>1i^o=#-mePVk2}`;Pwi)Z~WtA<aOv&t^^*QeIE8ED*X)t!i_Z&o-f%hlI%IDNAy}$Kno!lDL%}{=lQs8Fq5QV<nzX#y3Jgs;)rpV3$t}?p;$>8rk>pXu3TOjXO7mUfZH?a6AY4LKuCl_ic~;OnhT*zIOFtS6_2AZFS|u@>{`7kc--d;)4rn2OVWT>MPh+bRkR8Oo_vUK$n^9U;Sx)>vjr{TdW#cTS7lVp!&6oAyUy;cDi+tM(dd4Q350myja5|!pgVv+s;F|{g^2V!*(4Fu?~pDApCxs20NLWCaJAn$Gra4H0`Dfii{I;LD7{;Tq{jusl}E+rmgr#E!D6`gX)Lo#SB#Xq&&njB)ufWd^TfI=MMNCQtPdFSER-EK#@f;@24zr#2T82m_RgB54=(~C=1x27@27X~`Oh8yN-v=eLm?DC(Nx{N@(vXsfE@p_Wg!v-FHOW;s}3J;6BFQ%N_d_|xF$M%4r9$2A!%ZmOhspsk$FMdbCz^SckdoHr+kzI#XuB_{FDaq*v-DS(du@}(Pufu$Fh{#(<GTD)FP(RMwVQYOhT9HfN6E08#1-t*HrR5dw5;2Xz3jTYoBAtw@jt(*X)lv&I0sSg5)hba2}Gq==6Az3T@L0LD<>k!}9oYh8OVeyl9$Dh*FF@Mj=&ZfN5xLkAS@OJ^)@7Y(kn|h}J>zw|BKGz?n4W08Rr<kqM1}A?=K{^_|lg)tv|(y$MzyVZ&^vma+U#!ksk%@7RPD`0UtkB>9@zGC~U~u9i^!u(Tr@0)}>v*^E}2PJ)-eW)gr%Wtn5X9#Jy=$4tWjOl`{&$&x2UF&*I4C$f3stkJN+)C>B>@|3En30%rp1OaNav9ku)S$7`*kB4-V-OZ9{@~<^TzU;_kgQAP#u^@-_zc{opiWZDNJ-HZd<kymxk|KF1tSu?IWwF^K0`($$p~NN1pxX%=RJI$4G?q_?PcC&~BYy-$isZloscU>Fvcr;UpAUqWUfG7HBJBn~-2Sx#9TA4OpKpjpZ|>(WRrh0jc|V2x<nf2`?=bM8uJxlk1Xw@zG}^3thC1$O0ilR=q-5oC`5RVuk1dJLnrYJb1fFOCzPWIY=M)+^fY;C5aubLs0enxZxXA%qwYrI~K-t6!#?n%JG8xvloFc{5pSors$deh*U0)pAaF6N%_%V?Wqs|gC?)gzIoN@dC62mDBORWw^eaG0KbFCB*W8_FQ>p&#}1)L#-+zJjn$D=>pf)+E^W+hgWyuLGKNA5X}F&&Ow5!@<Jffmk8%{=WWAAm){KuIi3fr+)b@%frO7)*oxdJeLw2KB&0DQ6s-j2HK}U_;ile-XC4BD3iam7(&HTVZ6PUo1F)nPgJ7{O+vROW?&u`E@DV!9lH|stsuL6aF+pJ#Mh9$nu#QSMF~Y(HM6%4K;&a8!<ReI+G;6xkVgpy4^)9kg6_FpR`oNzlETvj*+xB1Y4!!^<w0h2pwnlQASisF89e@oOxl8<AkYiA=i!$2+?va-IH^N#IAq<;(_IGWfzxDk9wZbYeKa`=_sI_7>T3OOh=>b&_|o0xx%)Yh+ZbmO_Q6tnF(4b3(K?{R5}Il)GG`Kn#Rcf6Twq+QH72Kq3VbVctq6*)JvT$OiY}qx(Y#rse}cjE4seUM&q<}wcLxa*_SFk^7INi%po}3(Otr!6CMi68H-#H1!dI?(v35n4BFqx;~vt(?3K6}AMk`UcVS0!_GvVA6Va2dD*J0>^Drs$lGa;N1yGt);+!H^q2#Rah-N`^Oxg)=#X9h~<wZ0!g9jTD$>z>RMDtMNJGJRTJ^!ci2sO6W&G6T_0a_JonnsQ_ZVg8^X)mvCERsyITy$chY8MmNlz{jW>4`Y|`Y7m^Ql?esRqgM;#MWT!!noLd3PUZ}pYY@d2=uPFt%HJ?WR~+hM_2+Rxk~`|NABP<W8fznp6RNRk>Rm9AtWq3;j1SKBLB2^I>K(?qi}P&<dPb$soK0W=89LbfjQR+nt{7`|8^gQ*o~fC2^E)>btBI5@o%V)>Q7E!G13P++qj~9ra`ZuX6qetJNN~!Yuw&hyC~MdjQr9G&r4>N*^uwa%pYpi-n%ic%pncwr;)Jv{EC;W;+RARUV2YY+msSQPkW`RIe-%A)C?@Sln*jLH2i`g6tKYAm<oe1osE=!Tz(>^uZ~@Y9JY+o1wJIi#3r@|;O0h+J147S{zmQXX0w02Rj`PYz(CrQlbIgdvh070%&C-WY|je*B6Xg;&6xA#G`P}3&0@VoLFTEnZ=xzazY69bdCp7Ffu_LwI0M_I;>$P2Ke>?<cRxW8K6eB30%me@sXiP9O4r98AXe2Gv^z{=j<PS<mK3?x!6|BVy_w3y=#fFkCqh2X$b#2FZpf6d_n0y?(oHF}DwT=|7f~A!dy>J8uh4{3;({_WqKL)rN)iv^mo%Ntc<t(+=q|`JlN<O7IFq?*%4}lyW+crulFtJ3Bv>d%r%b`%tt<COP9M(594MHtMl@}oTp<wuuG~}_n02?rdw_jahA=mBC*fqbj&(5KFng}JX6&U`*R*wNMG{hbYf5+f8q^yh!CjCTCpG*rb|CzS>@}4gM!Ed{nteJ1Ff~|Fq?9eN4bU`e<#u0qT}<F$Y+*S|f&yV6V16oa>&)Y8gE9;56zu)>cp?9{Yz4OOI2@}rrpyqP;!$1du0xQyim6#sVtx*A8PrpvAPsG@$Ee222B#DpX5bJdg}{MwJ9Exx!QO`yULsF~#sdtFzl6+$=|<<fL`63X9ZlJTTgem7aHBHWPPcNOUxV)WSn1zuEfRNu5NRzG|0A#V+3+4$!IK16v}|+HhnfX`=!ot4@B@U`La;g?#i5eIp2L5>j`9#OBTl3mDH)M}cQhfV8lQkfZ{)CnC0a#!$76PZM?sUhjzlrM@E}Q82w@DnD0Qfef@V345vci<yHJu6?OVHKtKAVW{&aPOr^0I|=?&R#M=}KC2fOw}pi^_9`i=wMpGO;*r*uv5M%qodSYqe~zxMjREgs(m&_q&4oBTA8!(V$Ym7J#<Ey&B8S`__#Jtv&{$&bd`UlbG`Bc2z^N|UkpQf}%kjIoKKC6R@my<72vhQSoPn@WUEXx>OQMTRSq?7evoKf5>~jx1GCIu)V14#4vnBb_}S8DU!%!9J4q`S9r0)ChR@!&OZ>9E;t*GAY<_vxsDl48nPfrnh-vS+=n+aQN~qN0UAs9(?D`|C9V5-SdLc%p7b1%0F%d5JA9Lc7UhkFH7FpG-kWjMJ!A`jEa}yfDJ;P=5)n1^TOSQbPd^6omR9{@b+3~aN~m(iRQm~JG9UyyC?|!7rG?%?7S0$&3y>1No>p3kKdXfwI7#E{TGO+2c9stYojNrxYua|gxih@H2S-LfQ~Box?Y>Xn25#rupJ2TC>*Y}QyC5K%*hD!TrpZvFkhiowY(AQPIWj`W%Hshx3I3Uw}Sh}fMYln2L$gjdDqWC7>-hwvEu71InJVdq!}(>{(TL?Q_j#9AR9dZcyA#m^fjyoAkyo6EA<3`wDyI+%m8_t4e?)pE52U@sg-BkLn87G8@-oB(2493PS$mZ_zvNfY)S%yWnS-$i<vXu_l+P$m-1z&(4?Pc0vktLCgHXH%iRo{L`pQlfR0p$_YtiGR6OTShiOd+l5#Ue2%giksJO)95j-bf7v}Db5bBUa#k=aYwh-_nj6>ni6>DR<)fpGq+U)bE`CL*b6FytEyG#{JXX>Zff!1i3%eSNZ<5hI{-wB==py6OXw`G{*-0S|t6#t+!QV@S+GomY__wGTlsQ)0)#R0rW>jHpG>~jB*=9!~HuBvtqSnU=xMN+QK{R?_aob^%QtHIp-K;DL+K+4MKr!b$Qu9|0jeZIL;aFv-N+d1d-iBx7d_)B1UFosHie~7zceBttRDD*ZkP5GeNnPkpT|LUj84@m8jvE~JocU9GSRK4WhJgi>xuuMUkCpU<TfpCfqZ2g2R;&sA}qW1ZvGU4*3jVLw!LOkf&sp3Ow$%)&({ynNBcI^{*YE5q*vS1yyZiHyC+fyzd3qtHb{iC%qRjgs2od+yQ-o{%z%jPNwcW==yUzr5jP0UbXT-C)w*ihs&x~oCj_MCtVUe2prJTMi}tg)pNN393JdnRi0(U@cRvCh?%(Rq_sx!REla36!e$)WZ9WZDh1Ew)B?s;$AIEXUTg&fY8G<QDgwW@p#ibw2MLS?C?~YKIThxVgM6@@`NQmO1>f`#y<Tu#suoGcGX2zW*i!t9`;v<m6DOxTsC>-1QUYB_ep>MB{fjugG)z15&R4iSC|jeqobmFLglo5lscF-qyd1q^Au;-vEjW9R2(ym39!qf=oTI=O!ZTk!C<OsZ{!qc$j8(?+aT>+M04l->?aucY`}TkTuYPTDt$i&nnV<&_YO-&NL9Uo{T{3QiXD0tTwbaikRJ83Iw|ud~flu5nFdHtnKCa3lpBS4-4z$G!Q@85PBRJrz<jB?H$B+d!cJgje35Ygxm!gm=PGf_8$MWKj<w>fLUg<G@qGAHI^f|nS-CfcfN>PJG$IaB&Yazq%ReG9uURI`<ho`?pBI&uH4}qu(Lasv;LZIKmblhGHB?vGG`u(N)%Wdu!9!~I3nYmAs!v4X(R~+NcwZbOEr=8Z$sGxKb;L|UoLW)<VyV%JE^K1cMc?YR8rXait@|FD&JPmS%2cI5YD=$Yk3M0&bjAA`8!bszC0swvRdQ4{#F!pai|h<K%OVtb;W0MCzu{zu>A)@+Q5G9(G;Nuw-4MsP`N-#)go<<JG;9$E+;CMh=`OaX>lXugNzgM4Rl0rEZi;lU_?Bn!<+*PYuNqoM%v@zTYIm654LU;KE+d7M0{I-gGKlMq|Q9>K*@8&>%jy&1Gd;6nj4k#oA4Om9O4ZDXPRdU^Fa3{qQU*e@vXn>O#M8VxFHTT;s_d?WrQ4U*cig&E3vEBGGj^eUuJp9kfIn7<orqn7Yl2gx=%Vac9NsP1t__ltc6$59(tg?FeTc9cjKuGWd1+5LR&3~N_^&ri9N&yENV0DeH?WggVyFd2pkfNmV``k%Ofy$0{g))!F;`~W_GgVft(z!E+?I&!&Svc6?v^$wU9z4b%GNW_Dm=W1MI>C3gBr_MIcFt(*Xbs05$`hK!^oO1O+IOqQD#QkDx}d=R9jVBZGM1Z^x>fxQ)nAS{aFm%`tsmCYe%7De}vm_Llw7YzP2L!C_Yg=LFmYx}3VoMX|Lp7{_dC7pv8%^?PcYX9E2qr45v;Ky99fKNnjrnhUi(^JJ+o>O@RY>B^?7F|w2Yw_B!c+$zi+!I-(bibeTf(v=98m8r5XGU6_7aet|Zbd>Uc#n#2X8aL!z@21IBF7Ex}+m_p%rUO9*2s*fVOS+s)+BqOEHcv%H4n%aVPv-UVW!{#m%~{-L>&{-yZL#mh-A!IjU#0$RRYj-Ex@l`)#8vDCDTfA_2M!)4i;j6pUXHP0)7)HFWZcRdw=?Q%sxRjLD~shXl{}Ik)N|yK>6Ln;jOth*h6)X`pSV(ZfRuBi;y!WiBgVomV00!xs15!+RT9sXQ_mBrVvSM{Ak$~k>(y(^<prTz)osF)NQylOiD$yIlr&gEJQQY$c{xe*D5K&~l@FTsMKQsr@R{&bD`-#Dok?-*NeTrYMDbKgPY2%y1~DPiNFwo|UWMp!pfBaf2N{DnfO;TMLXu26$&h0M13sKQ2&E(>B<Vp(4?f`IphzAN6(}|)Fq2@SoAS1|1yPnBKto~2I+X8sN!fvPu|=3>rt~yl<m*9&gh*7!PF|n4u)z^M#l%y9@hBWV*W=+N7=F<yGKPsYWQWF2MTHRv1aQCu8h{T#089wroTMfX1WG9>iX!zeYWBm+R6NT?6=HgTL6kT}^-Z2gqe3JWgXl~gk@yg?yeG+69zK!xutA<cO4`_94?+cxx8cErvV;$SSZE}y0hB1rcp!(P;&Eg+?{T7!kdLn*fs;W_1!^P-CLU+vZE&*^OgyDDdLDn++c@jfs0YPZDZL;zo=ulFq+hD>n4%td(#J#TbXZxVjO3vd`q;njYASO&TYkINQ+*Ip5yoTjNIjH&3h9QTBE}p<$WlPLqsXYO^8c#SsFO2a*M_BU?JD0#=G*YmjCZkFGj;slSaVsEDeJx$^1KZp%w<wSyk%zF?N1TR2;X}T(1yfeL5emWLP8!mR-gXxC>-ukuZJnthm=?qL=J*u@}j43NF0&kR1I-RjG+&-pxTzYE(l1aThN7eQlOR+LUxXQP!d~Yt3WZdi8dM?R9_Di<)jr{SZqY#p4aa=zXA;PjBHpF4h;+zn@LYN89_$Vrji8540ODla7ZF#M|N;HB*@`#IBX$+BZmmhg^7C*9Sj^5P(2kJrE)}M<U@kO`uLb+e27d`#b#o`LNQdSIuA2+G7mze5_4Nn?-NOpYK*;&3d*YHKjw17N>4P|s0X1c@F~^kfzXYL3Fooqg`qG|ZFVI(o(&FsI#4fN%58x>kc=Wmp;O^$TS?*Qyh%qg()>%aQL?%cmFCKaVZeaO27ync;z=+u=`ci1bm++0K!XtnHoOfR@ImTvaA4@5VURD%Cn=5^6nQ=f^;A|ok_a?j#Dt1TqvI-`iUFt$CBej-NYFqOLDnvbfI)$L6&4Ed0n6)1QY4A8kx`=O)EO$JP;%x?UyA-IDsXdg0RaaDn+p#EN(Fc#%;KmHgdIp-`=fv^l?3~OfT;?#ha!n3ViZBr<FMF3kwQ|0DWOJE3D47)>VX~#q;Obkg7Z9ZaV83SSpK3gh>90M1}h$J6om!_gP7!bC<>;rIFCb-$|5t@>pW>B5gjCw5!7I8;_)UFiOORnAvP*H7!O0E0!vE90xKS?z|3SM5G>GPkjV_Ic$q<#!Iu@tDn>FbEHG08ADdtkFDI<Q$b`KO>*C=+%wlmQoM%MhfFtN&sgP0NsdyX}MsVbbP&^Co89;?(!)xtMm*1(BpNV20t9a|-;Ao}+v`Q-8`K=pE$o!YjU7gbLF(3wQq-O!6F?TQeyL`KMjJenEsU5QKdTwfCznjV3SwiM6p^c=Ms<-HcIC|hpAc$e2GN{o<c_Sj;?JS=iCP)tKb=JzjA$b!M5DGa@f}lu=!-*b;LZNur=~Sr2$b?muy-My*gb9-<U6Di~GbM)#j7^%-nmciU=-^s%w{FXB&jAC|0+bN3EH^b!U!aoS>Bes&7pYRTiS2kEq-xF_8Y8d5>vTKKmW(S~S>`rXGwfEtY51tvNe_|TsN7dFl_>Xa6s4(IY|sEZI^G1u0r7L7qvK7Oa5!XR&uz8a^Dl`?&~g2aj)rm_uYLzx(Z$27k2PTDf@5bYfvtL@STEm(nvp}zY~`hj8yT}k!iFBJbn$w4*HIn69~Js@TT556++4}a=>maTbv;DCQ7>nx6Bg(zBV}x8m6<s<`h#fb9%>Fs4HBzCH9X1?5~^x7plZO>fSF7tqu5C}IYZj!Uf*pQQZCzS3t>dNy1qdn(YutOfEo!whK2Ve5=at6$cRAXQR?Es17f|CuIt+P*chpBHYnnJ=!|4Up(2{?Kp7A*k{F1xq_H492_mVBC_x?uqAWa-biq`*fZ&J%BI$srjQ2EXc<?qL#mI$fAi;!WL_~F5sJBO0@G3Gm+%qD=fyQPPV8Nu*QQG>c3lJvoRa1eo$-I&0;em>=H`R@pW_~;v60*^Js5Wl~KsIbHn7@yuo(=;ezS%nUTR*w|^C#!JR!ye-&(L|YRrdXE^Iw&*)aJ6aGIr_7``P`DHEw+GedqsdS$8#;zd7UP>N3@R+kd9(wEZ_(vv<s$=f5lKM%~u7%<b;^wXI{^9BZq*+E^;PbJleCU$eRWf7h?uym_`?X3mcBbMxfYSKn0D9P@5hb>F(GE;n;?pWC}Hv*q7Ub=A~ob!TPWeABsEyI!{Le%ZEHRHncB-MQ?VbIz~Z)^)ul=Q=yb{;N&>S2Hv9lV8<!U7xkLUgp-DMaBjU9Fj@G`n=9srUaG4HaF&Et*Pgeh@>PXcrQU_DUA$vP@$!?|FhQTPR6aXfWw1`4UA3%8w(mNm`z0i$#WHF;Y+gHe@}wSLn49)mCj>fwxDRKj;F$cuDtkyC-KYkQOMXdupk111`Hw)fVoVTDPmD*AemYwCIZvVTxXC%1GN*i&zM6{SPuaYLg_L^-pJQOim`v-Ngf5BCxDKF08lw7%V)mGo}~l^G(&)2nn18ek<dnzo&^i4gR2`552S~^XG5{~HZ;tZ2BtESwIIC7V|by$rBkx6GMT&T66F#Oe4k5|VkpvzC;Fr)<_ZSzE_8TJu=7eIeddEEMblE+P`L3bo)LVgpno3gFu)BBd+#2>1TK5E`fjZ(Z70lXKFk%&rBUgwb#_f*HYT%=mmj?>S7U8mTPkDy_dw@6j3{Gu*+%Obxty(k)7Isjs`k26sn5#T&X$YCqV9@S>VwqCT;=;Ojr%8^D$}>Swpvwb<-c=TC8{!Ecx5hM)HTyVbpZ*OfV1i1fPsm@#6cHYTq&Ky<b7Wp$VI-qx}|Duvb0LB338xkPEO2t*yV7ZsM}RGwJ~<ft)k+0wzZj=t6O?onk$u;Zld1TT-!ds;(_Y1VSIQVRG-JH>*Dyq`RL}&S6ly%)pFy<fU;Zids}ABCcd<8``pqirq12o?Z3ho|J<m~#;&zp%e`oB6FE(rHs<c}xjh)!lvP#nW5I2us>LU=%69rTxSibR(#^~Vhx(~YLbO26#@o)xt+l(kEk~Ns5)Hol4a)PgwWRLLj9XW_#n5F9J`B&rZn+CXl={-burMf;Aj&665I~S1o8woly-oX^ec|->#@9HRlkzl^mw`euPjjM10&*-V`k)wQMxBbC{?0U=zMIK>Klg6pD*jv*F$?TFDb(}#E0kcO022oj2@PN-7YPp7ydMQ~PKZ2;k(Z~cYDDr*i_r*O*Ot1y?>Z@S2Fyo1W7Zd&Mz6`~P$6Ve+1-gN;j7BpkP_bk^O2&9=c&>M4YG&Y4=*H{6G<_l;K57q9>y*1-xKpkIQ!O^e<i|V;fYm#at-r3rOOKQjac=mP3@dbjA2Z-OEAIOQW_$JDP<yQ@7g<m>ggz_mCLlBE-}+vu$dy`yJ(wL{YK4Kaz50Nl%o{fUY)vjRTZ1DS!;-kU!{`+IJkXK>hfVh+|kvmbLv=Y%9hqV8S_LN?yK%%{$}PBLk`4?%GRdK3ftfHy!g6mxZ7?NyIkp3X00r1${4n6ekX7tNU4XRg*4jdQOZt{OIc0R1&dqj{4Oj{J1J(TcD$OEGjauLo9P23+OTJ?v~+`(<ZCA?WNL0cIal6U`tq2b_Tp~p3WmAAQy1ZyrLoCXcCt8Ta-ZCCL}L-{o-59Mo2ClJ{#t31H@b)(bZpyS_c<f)MYqZquDQm|_^g_Kw?-Gv`O-R9m(uJ0v#YoM3)CRv?3A2KRsWTd2yVDssN7#%TMd<v56wocVoUt;bs9wj;TojgFVtEi`|K{<j+@=JZ>?4N7g!oFh`>a!FkpZ|gb9Oz5CH-Nj06h<2@oJGc(A~t00}5CnM{}o3>H`*Oba-0P-)=6U_k^2B1{%&z+f^lm@uI*fq?`F69vn(-~ogJU@Q!#iv)x~1R6LrfZ)JEr2)%?0nBn>nFPRLnlOkknI;$s?0T_l|LV@nt(p1ya);d>;f<YdJ7|;nnA@K7J^Q(v^MhjUs<p(KkxG+p>hFV}zQkH)C$45|?Ul>zb(6cOx|Eu|tT)T(H@UU$u5az=c*x%3I<W&=YIO9~^ZM2*uZ^K=rb13)eISdQTZ23UG*OB%tfr2kvhVLs%Bbzc%)hCHztxjLoY&4WIg@?UWUbMHa)dwf)GC;Y<E(f-EBET!i&%3_iG&Kd^@mnKo!O;iU<KGf8BGwG>votrb|!N}rM8(@)n7euaEXzGZe2fw(Msv_EKF!DCgPH*I43ymDC_lI+!ki<uBN*fy7t-;+nTRVn2K_?T@)CM6rG6?Zyu@x1T%9}1Rb-;RIsMIx%1b&L|oL;&zH?-U=jfY`HFFNoLAg8n}4z-6>y@|Y*IRoV#mA-!?~hvu#8e#ZHT6hZSqf+3R^VF##H#imt@S_Qx!5se_B3xU;}9k0m2&W_9Z=S5g#Ef)Zs*JS4Snp-`>{qyBasswP&ZdcG)l$&P;__+@cs5%BT_pgB`|cSi&r?HfFAAQzE$ETDp5JxoyOpdMMgw>z2aUCd39(rV(>?ngRM&K?dTx4EC;RMj_FL-6hvjTlc5pY|or?3F0TYshWmpTk<N{#&o6HqZ0L;iS8M{`FdNosS<7L*0C=-XUS!W$s{2gD#w$>xkhKHMV!b*9^4rVmdWysTRYo4kBW19Ar&?nopROu)y6F~mGx>ew#H8k&~wzB7$gjp%3dy+xURKq?Ckixt<ym1o|<jt-qto5|F*&3P+OZ^MJ<}GD66NlhK;35KEnVKG7NypFu;Ti12D)i0LJSuW?S;Ma-#b)uBN1*2Oil&Di>;rXMza}OW`Pt3mK_-@?LZkwXut*#W9z6&MU4l%<Y@oxN$SSsQU#Dv>H80NiCx$Z6=#4Q(O4F%l%(9KRqWJwq?v_wH+AA>6mWL>6SH+OO5i3P;sljrnWAsxAh`ubqr`TN>=9(;|)>D-oM@ke^C6aO@hw4@&ps!`hc1psnT|6uC8g*UvI`ZoBPK?A))~X4knWZ4je3y;81aZ0n22vKm-Ra5+Y0xEXgcbQ>8i~;?flTv-!de7&I`sG_^R4YbiDI#+G$irf;~b=+4r!){fl`+HBnGq~Eml)wxxAlg!%EMcvx#zw=6Kwb18k=G;)Mt<icf2JvJno(Z{(DQz}qiLRS3;(SGo-<jAP8JS=A*$UTPiAbH~WSjqYil|KO5^n{Rd1uGUp>i;C5fds@9H=!)S5bi*5NosnDSvReq<<iea>E}myiMR{$L$^~B9@(xbsd{*rmsg#Yk7;aYoAav7u`R-ty+Gckt=Pnn=vl7bhq2t{@cX49>P$}ISX6T6~e>;%rt2roi~ZOl)bu<oZ@e`fwH65=igU-H|6SYx}NqQ8Qf7lYv|1B-K!U`R@6C9+V4IkQ??ha%Xv7Fvn4{=>at$#b(#zge2uHOdjBTzkVGI4<STjc-e?fIc*Z+fE*EcY;fZ~nuba}}8zg$Pt>Xqs=l=h)P`xp~l7DK&ExNx}AEaJUN*T*-o2n*1bEa)&n=X}T7o^gCWJsJ05eBk_FY6RnYAsrbmZXbSsxv$pG9X8}p3<e_e<pCW-`b~hHeI(&SEX$~bp)@5lr(T$EtZP=I*sz%9fTqMPrj8saia}qk|wVd?Xyu)vyAjX;crMA7ZA?|_l0_R$MCq&b<d#BKA#)nbf;G&#;WB5KHF60%OQ~k3vKD@zRh*>2VyvFRj!?9h$I=YWo4}HHg`9rW>%`X6!Njz`7NC@ex@nuCR6=&k9M=s-O^=?(`lV|(J7{SI*ipQQk|LFUNt50G49RD2BJXaGCL5?h=c4k6*(<Jm+Rfi`9z8n8ER2RuMB0teuuw_!P@lL(7hvO>y#fmRki9`k$RGPqzX!rAVM?<^5F50LxSR7+r1Qt#*{Uu&;9GOwOiEFx~{&2jlC^?e|Gw<%A3OXfLd28oEp#dinGRut*Y1CH;YOH0g<{h0(qL`&K&DHP7F-vnrj=zgNae2+vc*Os+_62>Py947_&ZC+ox{sWY=^fbek@xyc~Da<y~&a&Z`e;IDOgW)}8z^M{+Eg)n{B6^(p7;cHYh65u9fEi!&Q*NpYZ-p6fK4qzkm{s6@6|R;UO7fB*yuqd)){8kC6y5`jD(kK-_|JLKVs)rwE#!#FJ*6(JcUjU)&eAP|573;+NK01*Hf0%&$OUFTqcc(tO~j{Ikz0u@+0990FOld7Z<(WH4!P&UDGCFWAmk6H2B-P1B5jBTDOk*H8zhL_h;J|)GQd+2x{7aiF$A%)ES=b))c1WTZ$h)|5HD@t@W!$G$Kw@T+U+qw&!@>M#4cNExg^H`u@0$`2TN6%TC`{#6p47@YJHrA}^vStL?aE<f6YsJeqI{npl`D2pAw)4WMtSvLMtjtd)v9#g!E!8}~nzibC&XyhQAY!qQHY12FoAQ)T-XTB({Yc?DnnD%WKgjIoQuw+DDu?)WgU9GU(b#zgc(ETWC5aBF_e(FTrv@YNWH#Vttb=$E7)~TiI+QTX8D4m@Q!Vb5fyaFE)xZ9(@bDsnb68VR2q7Vemn*uqE|hSesWv=3a?LXP0N3m7xvFiQPK`!wNwjSNs5+hiSwKI8U7DekHcgAnLDTLEs8k?by=8oiZFLCQV5Cl=i+H`%9lx26uIgm70ZxvvHtWBLfT`ITH7C2uL+uKsM*}{?vNAZdjP6{Zvif}g!uV++A@oiU6P{T~;|~2NDD)FhoB14I@0~Ok^C=qt)lX8I5&hH}2G5*fjJ_r`8&o*)`-9h$BpE)~__VqgZg4-4-+`%=4)Plc`c>pcbU6f7=X9`Fi;GkLts>*fQ!m+U;L6vud|=I*6f29hcP)>u1hr%NfO{4pF&R<}()UiC^l#2e2!g40nY}}RMlCePX?Tk34oWM6CcE7m4I16TL&tIZIuN9ye+etm^Gb(Uh^47VS~3cT^<EBdvnA296TQnGzx2<MIDBg@XN4|wZPgv!Xo7Q7GcXaM&A;|Y{3B#e7s%rpyrQ<%!h478MlgbaY|dUxwW3xmkCao>V@hysUYpE<V1&_vEKnzFDpgaKF*EnscZUT<0MyJ<SqK=dE1gIg-xg5rJfU#R1XzUrlY-S@=%9vxcF1!uL?%RgAJ4`S%KMjIwpd9yAB601^QhWyP<|<h8y)wf0r_&3?*+*>)LS|Tz<WuHGVCICHq*R|v60+quayDpnuCuC)1>G}Lz=`?a3vs<M&GS*S=TJnFNef1UnA*811igvDAfX%<4&@!3RzF{>)%LIKs_mxpTijXAg8BXu}gY4Dz(6w>u~TKTo5yd%*b_Q0dFtoE(2B=j||ta>My!J{~a?Tzbl|*nPfqJj?|w!-@sxUZ;(?L`cxM22i^vVz{mw9&<R;2I50!NtY*$W@M|_XYIuQS<T!8IAV)&#vH9;RFcN_^uP)n!3gTSwX+{|8+T22(EQ-!+q{waO0$SxNv1M*6ms0qr$~XgMAUF{kPZ=buY;QlL>I;TM`cfZZ2(O@ZJ6126-LQ=tt7Ie{f@^BceUadQKS2p=L7x(?$%=7B2|*rzKP2*xi4}d^uT7!=b~c&9Q|c%->Hh#m%Vb3EZIX2Dm76fH_It~#2p3e-%LQldRZXzedclr~%;sNfiTBSdr>29i4*UVCs6!?MXw?*rM<syvl9ot8WSOk5aW>I&nF)&~-NX>&=rL+Qs)uYdfCYu<E1!!PxS^Bai)8|@L6(MQyt+L(yDeQinn>DSg*y9ZKDXt{en5@%mMcufj+!2^4Emh`5SqoHFe^++2T_nChQ6C0Ja6Gu{?lKGccIQ1|6M~xN&HLV4OL@<a)S_5>^QJM;-@D8)q@p7t%QVf(?ZKpiz*P;jV{Hyc;LibnV_#$I<Ph30jp9Pcu^A!5Db2LJb@Z<K)fUzmV1TRU6+^~o>}(czGD+XW4+ID4NDp-CEp296fC0&Hk&vUk~L%hJQhyq^MLFHMK6MKD~c+pS~Fj0ZaELmf<<)Rbq=dRn~eveZr;r@eMLrFPKZE1O7H|gle&g4{ef5Y!b+*F7>?Ys_Ur$FZNWs7`;MHb-Z@KTqhZ9DBjj8KO5uFtIfFmcXKiq@v%a}1ORzQV;+}VZXqy5gItU?!@FXXl{JA#9yc?d;;$2S2KF{Z+?UB`TUH$wtHj@zI@~l?P8bHSM&oihLT&`JSN^^mjBm!gpX(K}uPVf!xU`1x{s|U(&NLP`FA?67tQkVMPWzo78ksq)c8O9OKt4&cflN$C9inI<2u^{R$|FhK>NLx!4h@qn)ZWwrj2lUVxwtftp3fyHI<$w?rpTdf9Au6AO2ShE}KhV~^hJEdoHf?7sO%1t(FsXhICO|a8X}J?sW{}p)M(v`l^c?S2?M763a3M3t>0WV8JO;WTRNoFNS8%qTlQdv^7-5&X^~8xZ!f-J~G_U?-sJVp6$UL`O+})3cp{>nI?=R#9-Br*Vm@ZRt4~xE6OhMo{5`;*ct_TTu=jw<t17P%j(J(-@(hm?Y)boL6ez>fb3&k>`wWt+yX~GW*>{>8vVkmP@YIPm_sC|0<SoyW>mL41@)06T&A)nGnbGvEBwyHyU*1F(Cut!>HJsn6q;N>f{!9oqCk|K7lqpn)Zf~B|lrED6t$o0UkU5fj&jBr{Aw+;o3KHW{v>zcG_NrF!h>|4D|oh+Hp(||g&A<agR_LazA)~}#2oHgmwpVG_C0`|?khRzy&2}`{@O?$HI_h;$?S3edD4(bV+^N<b|uGX71yX5v3I`7-%^uo)56I_|yLwwL_L1-xf0CS9!&Kes%$aPi(wt&u4WHh}zYN9FnFzliTZON|<B6J}n4Kokd92uuOHHp_TJDWccl<jpj9H$i7u36qEGBx+|q0YF;Qz)1p)}^G2M`4`xk{O{c7M)oX;sDt2;ok8`$9AK-m9NW*r6Gy$onJ0hLDvqkbAxxOD-n)`2L6x6%L>m}#8|O-g!Fx!f}|*4ebBRlGJRiIhHVCOG}mX=_&W$lP-V672GdmRl;oPw-7s<Z?fY-_UtM=8`<E7JIL&fTNasaz#%_UfT(q8bV4-=1Dey{`<%T7|t?XZz@Dd9Oe$R(hb`WGiF<AgMWnnRje$*hc4nZSCJ8z`pAGwHU)*n<cq>X?r6KKoC3Lbwfs~o^2POP<=5(jP8*kJ69OJR^bfRE%i(6jAm>jO;N=w6JQs_RdZvPu=~hhspE<dI$&TW|2iegTi1;p_!^MAc^k^FXLVpBWtAq$CV<6V~l^oa3@q6V{4ES*Z4T6mXY{Ak`o~00hJjXksA3g}71Vr4TZ}GDbJ90><sUX@cc|9IAw9CQ#f*s1EVz7O@#ow(qmDJm6+Z2a-vR*y^bB^?aujlXe4pE}t(%Vu0Fq;fBT;KVXzwvCJtySBOJpV_GM`0=l6+Dx1!_LJl1jl--<vt|iw>lmk?m)4}!xlGTRWg8ZoAz}($bl?=c!*Wh`mw8k<(bho1tz27Cj_esZ!vZ7zd>{8{ye!0G(dQcdFu$tD8$7QO71|nm{{BQpZHBIJ~mq%s6o*_M`8fL;G;9m*T>`FL?kGq6o5Y%>2G&re(vz@q!IODtTNb>RA#9;TWV;V5R>ONJ|Z8W_riz}#kuj&2uDCZm+je1jOlpWe0NbchRP?~1;p(F~+$SzzDpxtYEOiMB7X7j>04Uhhn8NwBw9kgNm<LQvhV%6OV->`?MOEd>;LjxgvKq}Kt1Dh<E+G@V{1y0YYh4YPykna$F2pF@j0Og^ZOF_82aU;4u=<};&(ZS1UnpqvZ;Fg7$m__fWizCee9wxp>v$ICk0N6JN6o8mD0HUWyMmTZ0D`I&DG(R0lrwezprt3TxFtw8R#314?@GFK-8Nn>KZD(1Dc}AFqngo={7K@E@1-9%5dHy}Z7);=YM6B)j9c-CH!VIU|wjfP-joD|i&iFx~Q*9Y{q$9$|o?ENg@#jqu+ChkML%=XN$w&y$9;!lQ4(zBZ4Kol#Go(R^sGlDUB{o$-Uo)-;q2e0=a_Wf3dc%DYVElV@-pg=ymgQK)o5m=54<u{(E2pyz--J|9t(DhWv}JWpQb7q{=bTwF?F%6hRD4Z;hlzhTlf1Fejt^SbI4!Wmc&cu?z9i(z)wbV<tR>SP`Zut&Y{akrvCJjEj-qt*?mBRgUK>D4ncEQxu-nrey9^lcD3L&-InR^2Hd!#->=O1MF+TYlzUxNAjiRRZ8bhi+#KYO1c?Bf+%_+Ix*v;?vR=<2DiC&sYG+DunHE7VL@4Va&z+kt|w5dMVkFHUugJ66BkI&1xl3sOYy(A^<NDIb>H5{)k6h2#dg|2ndN6_AInLVZ=35KufhVoA%<W@Q}(fZB~B~U&+XEQCUYkaf&LYsFtn|2eR-IV_|Z60mS%8irILG~ZVZ@HJDCY%ZVI4uC|5QQ_QMmE6H3o>z#@-^Au&c+xfXUy_@Ux}JDU<kyiiicuhlWI~=!joFe^jPgbg2o{AGqopX=Q6jwl2^=4KcwaA@?nY2qjqcYX~eqdHajb3?_s69Q5>}Apg2wJY$iVbeUx#UzSTH38`Eab6b|rV_8zBusyCvW;MBsia!x5M-H2ag23=^Z@>Hv~<<h@1TBk>Gzt^_2IvSWGsiV7kH6QZ{>^LTm?<pW-xU@Oe9`-waDXq5zO!qVV56H;x3!AZ@goB3d;dH;RM-iKn>&p9PK>R$@oqkA1OYsp(2i<3LbC7ozqBTOi6i)FN_=}k9Jm;gd=O{eiU*{SFM!i3NKrs{anuVJAu^^pwt{S@8DyyxWZfZD>Q0>-eTnbO3Dx{Mg>B;M6r%BG}J#AUmD)Q7|%Pd3+_O%LRJ$}#IZ0c!njfh}7wMesEQt7Ty%VZ*TSW7L%VbaC~xY$nByn%&OX#^mVBKd_FS#dS?VY~sdLX)$aoA-iqn(qp^<Ooj~%a##szdUqw6I+FPN*7Qq*xdPPaW~X+cXUrzs2a(0>Q>L}j;-4q1d{T8eHI-!(-JG0N#u<r9f!_uokj?U2MXe}&;DbV1oxx5VRwG>Rm@x(j+SrVs15WUf&!F6JdEdPxb!!K*uZu~^}C~iq>3?kQZh*QTpU<(T!x68cO%58A2SDR1R-Qc;e2h*AVQ$x`CmdrMIj&{*E{UiQ|_gC_UYXc){3GChbJX%XO)qluXkm0R|Rl%X?v9tEE6EmCaqT=OWAnb!(jUo>QatY5~lw|%e>B8uI^F~BssjUklmIh>ZDWgq%nJV$XHMZD_bjM-jk!ch?lYk#{1Y>p1fPxbdfE!HyuFw(xP2*&F5CO4_wm&^0zoo6JM}&mM&;0|5Mm+OB<e0^08zL2MH(%($$)W7+ruprF4^K|A>L$Izh)IF!><1G!R#di~W@SY>T*ZRW>V8$kh1_T1UoXUf(-ltCW}Qav}-nhW_k%OAJ{6b`%rPEtwjyU%>A&sNt7R06$#u!Lwgpd+X+Y6tyLtBnQFxebwm6jiUPk6S_l;5parZ+62w6p(p*Nr3P|xOk>Md?m2#)cX!mK7ft!@vzI^&CW;lU^Ka#bzTszuA3((^DNKCdU+@XND&&JcAzW{U>wUUVz913Ow`?b0SJRCa#1uG*2n|`R+i2CneWfv=49s0ts8<uzQVe|I3IPgKV&>(kGm6Dl>_(Ss2Fp8-`{k4mi`H7xAxkZ*xWxe<kuG}c<*3wt;e26A>JAj>iL*2ka$!HEG4~Ce?!o7eA&~&*4^Gi9%T0eExyLy9h&&v)9|C;Aj<)d8dI&4;9nLTLtMF|>#oZoH;&Z7;m-&s7XMf7lPyV@6;?f8H83nhm>&pj{RTJ#?x&IF{V4dclD<ed7nrwwf#f1k1+Z;JL85zr!I01QH&Dl;kCTG!oB(V`BUIx%Jjdbvje#407G~=O&1YB@&rr;bfjfaL|jM~G3&jkx=*sHKg<a3crP6I2spk+A+2wgP>c~2T;E$2^=vp~FK_o$KD^<xkYp@qUDw^Q!H)Ns<^-{E|<kPt_vUml%=Q)Wc6)3Ds<_Arq;dP(Bwb@PkkFhDR`s)o5LtpY7u0*(vpCQU7EB31Q**gZoF52^FJ>GPSv!%Zc{EJO15p^zkDeb&>f2>yPS`>d7Vp@{4!LmsW?1~66$684JaRVjVr(q;+JB+vf>aXt|6J$4)1;QiZu(qFqW_BnWbyJf*;jq$ah;6Brsq}#zF0>byDv52d1toK@P!BU0-cM(8C>yRpoCz9GJC)UoEHAxSQ$ecA1c1i&d(h&f-^gDLf;aqwh0plsEo+KpCAQC`_E{ge<xMX$V`W7G-jm0K%*Zu6h4ConQUF{UQt1bMWA9Bh!3Lwq9jcz+!#bAWT`SkJsDy3+QSKsg)TVn-Ua>J_*wv+RHu^Q;b0fz*Xtw<TUP12d^6#6OLl!J!I66>+~dWfCWaMS>Q-5<}auDQKLmkFKWL(JwGWzX^#FTV@JCsoig!3h$UGmVw`9pN0LVo0Q5X^tIHNp-eIt#>0fTzc2Z<8u2iNslbhLGW@CG_*ATW_D-e4P3jOTg95x%ok!@Bfx=pGQII2o{^H023X=h@B^eMIy+<nM1o6EZcHIpmffl`e}gN~BIm)VHN!Tac1YsWMr*S<2JV8*3|`7gwC7TBhBVqeuCEE(M8j)p4~&5XFAhCgOBX^Z(6{mYKU6);_#aHt+!sd?&K|9pr>eUf7S6Q?<*@lsC!h8vR`%@bO|&_`(`mPY&7pfz#Mkl7=dj&UfvFp7ke)qZg3SF|vpa&ilhe@`Uz-&oP$|0l9`%hxSry66iK1kGdaj;O)npu)NmdH-?@FGxu|2lCEBYvxquZhC+@jHb%M`&TQS%ka!lglC*3kH(+Ap7Zo+1DUwZjb{Pv9gg58(KORVeJI8N(~EKa7@x6KHMq>%d|p6U4k?Rrw>B`0ktL{Pje#w;x`f6UXB|tKcjzSNo~6;$~Y6v=lG$HgP;j*Nteh1-&A_Kg2jQRA1noX1A{^xn<YBrzGWqfEMN|=~j=zTrUX}=tGPc8JzT*lZ=$e|AzzARFWcwUKpC4GRL~mcB9A(qf(=bk^E0#?$V@4YdpX(5o1>UwUp5(saog5dj?!Ox*uMXGyP*@32??MzPpmi3h*$iOa-X#>!u>KHZtsc4{s^7O&zJgu;*smyrfgAh6M-ulUpJEfn8dv7t@wC!3kHR*iy}WEt3%)*>R}}h|kCqZ|cNk_Q9ebkO<oYPUUY-HA$aWUs0+*@5f6(Jn}2Ydb6v{paN|?m)NLQiKlq^azlx@xx}C9*9<~74#z&lk(liVl&xJe=i;%1gW}OGBp<rn#Y9#FpJk#aQELV$O<<;b=nPt)O~+igDmdYk-7Y6E00_vHy6DtJi}Zu+%w#RnAC&3ivhsb1?bx60qAqIAf$*w$Ncjtlp$WIuZAbvEWUb*wC8tL?r{e#kUE>3g4`*z4wh$$~xG&u-qP*{;+S-eG-5S|F4pAEtvJAv1eTst?B}Oi^;5s&PRzr<SZD~XtO31~%KlfxE*64op=OQK)$gB^-A426~I?~$Z0N{-CZRiXgv=f62X4xscD5F&(F9DOiO(nZWVV-gQyWRHhxnkoraKwhBGMm%Fy5j!{h@P$9PZOu`ti#h1IcZhx=?#P&63qJ^R+)F<pR!$_S7yBokQN{AsNYER9vf%9to5u^MlZtuzKUjOq8fMFHJSp)nQd4yRN0_*bme#qzL~xVhDX3Aa;{=unhDTU*k$&IW|5#l^4s|vTyJj>B1KIC*YGp5fvB+h|0O(>NY;ocZXiH=kqKR7<2|`1GNeh7h;9^zHV*gu^hPgKVm(t?kwCYd9m|n)N3ZkcFks`1syyF-8#C^LB~)Fo=pkQpmbTvHyfyo~Ma-Kess|@(LmUGb*SixL%A74~P1Zm#D@#V=rQtmgN*0sO7Pu?a_i;#(Mp}?dfDkm~itoSk4(&7qPtTDf#-Jyv`E#!F8eXsArz5a@zGEO8Ej>!CUm$)P*JcS$&o7Elg}x*AP)K}Aq1+~^HBwKIFrW+iu{cd3ZuO96Og<^NDfFqru}0gnDgBP-TT6~m0brT{BfN5(BpIiR1B0kDZpz1ik;%>lp<0}R2s3@|JLh0L+kA_B8Z!KBKl8*yg@{jiy<jn-2>^B$X#(lzwW~f3y^-BAVK%xTZrHEDX;+)XL_pPLMmJ36Q7;lG|0Vrq@#~ht23nZ6-$B8QRMFnkQ!YmCvKR{j<=9u2HeZ~0EU;3Swl`VxXZ<l4DP(-;H=pEnS#oH<$QB#oYswf|4xslKlfsXfMt#HBU>RyxjoGhM8qyL;BX)BwJ`l1db_K`WDef3gv*MeT$F-i<K`4Gp;=E*&0LwGCKtsO0m4ftJy%&)LUues*Ly9b4^Q_@%asJg80n^MQ3U80@fTp?wCzNm(fSPMJ6+^bQ5_?rSZ)K|O#er~u0hn?j_cD`0bN3I7onq$$cmo)L(7^pc>{!Cb6hyG%y97CTur}ieB!)j|PjOr+5<dvO3{xm@PhBhkez9xBl(CZYEw-yX{Z;!s{5W!$#_y&i{uzmoB&OLOX4=<{Nod*h>TGiJ!Rdj^GYQgJZ89j)-cSa>mUG?WUPsbO8-@?jE{x8=aJ>E!M+IC5gtrg7t=H!L7bO^Rv~|a*f0pC$gS_Sq@(zMux`jw;Sb9lU9CRtFzcIm+O*`)sqeOw#!c)BG)v28@K$Sa^kJ@FJ;Zbs0G<S*MLoFaJV10r&fbl52(V@A$oeGq(%cuBj-eeO9mF~(3s~`@H=6N%W62rbd8pY5d`N1A`4CP_ekbY9C3r&k*$5RBfaSle6R^%7~23b^;%#BwfibOm!;yiBkojUMaB7kn6Uzr=W4VcGbC41_`>n^Y;jEn=tcR1BW8B#_z$&`Ewz0BE~%|3!+)19btt;3XfPp<O9J!femR%;fuHIaKnudiXw%gl{`;=7O&uyYgkQgf$J?xq@kpkEevIk}B^8yCH!=X1@N(ldfE@4sqKm-AhYhnc?syO2Sc#k~dTmJ+fT4nWXZs1{V!{)FopHs2RzyC+X~QH|pbFKP%^Y%-+Jq}rI2P(mJ_>@5iK=8gYeRT-MsJHks4lYVkj_SkIOFQ6akyG3xKkeVSAfZ&2}W9qqT&tyTl8LW=V^9jF4!k#?--w;OrQIU9hd&L`)juh#=|KB?E<{-(|L^YGK-N1+Pj>OuL&wxZx3Xz)y%{tXt`*05T=>7}|kj$fcE{T}GH47Dhl&^iSw`8T@XWMI{Rg7%Da6fCZKU|Z$L2IB2l5~H@B46C=WwB?8FqZ7oS(HcpC-eW(7Lv5Jfu+dy{ba!S@S;9eS9;6`t~ywNnY3_0F|re<D4^A4VN#0(uZeAhPpT0}hu!jyfSc7jxx8A8;?gmD{A02sNnEI-$ie(Ef5@f)+M2fpq{iCgXdDEqQY$%)9&y*^@1?H@oiAX3B}u$l{exKDxYpccq-|tNqJvkPYOpaq>nW~WY&w7TgN_2J)$nU!afZTp?3!T#)Avr>A@#&p#JL*z$?5RJJw`{V6{oPHBK#0KoqpFLhS}Ue0G3))WK|?}m}*|KOf2GY%7DVyI5*w}P0DJ4p%#_C=y84G6gtF~P-s`Zw+0t?MK@b=Gr~n%^Kj&sK`{3g2kfWzgTk}4ou$+J*Rya|@{v3<xil>;Dn$|(E%$h<AC_Su2<z5*<1*HeaQ2k1Psip3MxDeBYG7|Bm5xn=WCOw}2+Y&m)1pToU>IaC(#-MX0UL}uGBCqT=kp9s<^F9J(x}ftjg{+TpO#%d64LvG8gB4NHcm+4IvyIr$8Nh2<~{pKYC-Q<+q?P_hk>9YHT2q~0D#{{cII~0iknjLYmgn>I0VLoHakM0w*&w<sSm|B9pB)1d23@=G2QJC6$!C;lAmY6+_6vu2Py`@1tH)*B9Qp@nr2WjBm#<X0%oe$Kn<&~JO7$W7=668;6cKn3cLXG#5^P)*|8cHa_<*vUN8aF@#U5Ej-hGtZvM$-&6r~`DDw?V&39pvAW)=V<w2sU5ytsCDL^oVAb{~Ys|>+EFO}ow+(W~{V%tY;yXYLVGVH|J)uTL0(^co8mcXG@Cw0dkXg=N(&xG&egd6bkSq44O@K!?g->xmItq;~WCb*s+5XL2PpDzI5s-OU%*gsFAS<;+H8juwtpQBcuFBa7Hi3{u&4s*iZ%EeX{=d%+DsojTDb9KW3?P014#eZ|Jd;F{Zi{z9>TJ8L?mLxY2T}l>V){masFj>TmEp-k5*waK=ey;)QteAd$qcmujcJLF45Jv6Z8#IpCEhM9GMWu4Bw@&swL=GO2Oq_E5UVxUJs~yJIGS-T;U(%)Jc|X_53Ge$tR|q)BQ#lh2p3;+Y8bPAJB`-3tg5rkqq?9&qD+2sU4oe^EFgX7bP9W@@3|}-Zq8qyjq|xCu`GLUr^9c3HLTb%O)pj{|8{Eh?<82v&KL#FHztS}0WdwG*o}W`9=ey`f^9==bDKdF19)p`s5>UR3a<|J3U`Jl+Vx(Sa84I(hOR5NnpoqYS$t<Y`ILr?F*b125#P63OaFmpE#vE`uzHD?-LH)qanh+X88KfBZ1EK1>2}Oi~FB%wz77N7P>gQd+KUsiMiV4f}Nfv-BVeqrO-ydV)l;?k(%a5C6PgUP<RKhYCV%Yx}=<<Na)lmN&56$LpS%VB$0~V_&2$7)z7WjwcY~)8YOXe`4c7vcA1BozZ-6ag>R#1`w(ffH{F-J!33G!n@slF)A*zQpj5jhXg@ZqgEf%Hm8^Oz`2E=&>vtl6<NlM3W9)8B5Caw)p)?O{_b9{_nS3rWA^e4`bZdAe3T^m3jML>rZgJwaEYUcYAB&c{V7s&`;cr5lT|?Y|aHx+GVlkv6ilpy~I<uMA|3sHbov7t|K4%E%aV<{cktV~T{27h~mHi|vT*<Fvd*$!DIj<Pw*2#qdQ>+AKT8CYAM%q}O|>lg_}TQ}e)195&Gj_Z_zmH>ObXb>@z<VwEpXJ;?JMtPAcPbyLzuqw9>!M>C{{-J|!F?i_Jxs7V4M0IJYmxQL%FZE>z%x0OsjYYcS!Oe%!qw_nk_R&qQMV0d|{={vbQ-g>Oxj(dF1T=TcxMOjluVxrhN#0}i(2;$eS!SiKI=s1B`>3%Nf6y~V3AIKsJ-~|SDe_UHnNf_{HexoaZ2ky;Eo;Wmbo(hCR^C%0a&f`MBR7Nt~5+G6gvicDr5d>C|52V&apfD03UoYjnl{!q)!R^C+_u4|tv&$e1l!`hyOro&t7~!P(LM^=s+OC-J{(V+TN~CnTR86x+uK3O^6RAESjwH;=*|*3OQY<7!#f>@ZzK1QSx4HcsoK?5Fr=c{hv1%1vU{{AM{Nd8j)&qC4%z#qCa8`XvS!J=@z_QaoN^*D8eI7Q>01jyfg;NlynwY$*z+`>J8-j>%&!ou}Q$;XKV5*{ElBZroHB-el3&Cc^`0l^k8XC0R;!%u|Hr9YyNDI8PGnrj4$%P6z)n(K5-`P?sezvvv5|B8G$NQx~@WGP0q1=>*$1On%{R$)Em|me5Xq?QwPoV+QT@wr;*JMjDBPb(fmQ(lwNpS={mK_|6a1xy2ghw`Dpjx07zM9Kyr9QSK0nP_?0E`K^qxWh^YPx{bcDTlggK1}2zKeK36-Lb>meJYL*pKa=5t5~0ORZ>QnP>aGFsi^(D-g<N8V9nyamkL3$;^5!psoUqV3fSQ64=hpyOW;QXAh8ML48ZA-5YfU*n{_XF^B%1SCI|0z!#nS3Izu+53MPIqMci2qXWJ0r2b=)n~{!T<c&t;Tq6ZuyDnoQWSHnsb%#6mi>s0D*)<~t(>vH0b(5?cvydfPH7LEhF~A1LD!t(=2ErrvhD$D^z%pRiMtB6!^oaG{4phf<3qCkE!Muk34(WYGFZyFc_C_=bJH(UA)SJ~p6nW<xOoNFZ>840#fwcc0nC?!S-T6&JNM1ovT>KH%vJ21t4s6UJ3l$_t__#r{T9lrVF9;o4d{O9hZbf5!3aYHt?QA(Bx7-4A^Z_>&g~Ok#r}9*y`GuS9`}NK2L%BDG+{^OG;PUVw%0C}mo7HFseN?)UH;6}~PQ)wG!HRjTxK3dKIk%jUvrI+R5XbkJ5Z)S8D2_Lb1OVnpx=?`a%wptDgRrC1xaMi!`B2DQ%&xgRfD8gW0%8QT>l(wuA=2YwKtyx4fxE;HnoWgC4o`jL1>5938+3gnI11GF61xhpVMI?41xgmUiIdDaXstuiGl-fB)?Ve6heZ9f0bVv%mw;EP;uLIrPas9|O|kJ5;Z-|r5C`vWmUFR-ib2Gzd7hL38Z^F)Uf~|^F#-}6&k)ebic6;pWB(F8AiKgS!W=jz=Sz7C(GdnJo1<zhl9oX9*hJ#qfIv>RtV}KJHCxL$et)M<frOjF3R4lcpTt|9(TD?lnyOPwkF*1gN$jyiTnkC)heuy*$NPk{Ad%d80nCRI|0~HQZ*l`tj4ivk5h~GJ-e>{jtjy~33%Zuo88C|$7?7Ai^n_**dmJ0fu^)Zcr+_aDAD33P@`>*Ip5QI+Pr|zBYAwKJ!so9v;bpCBk}(ieHM}vGyy3;8r{AUnJ*PNoKe=3h39;xd-<1%E1y#xGs8jbMZO-<HEl$<rTD-JglH!~+7E@m=3u}_TQaL5VN;?7A(?SS9pCwu&r-L4Wi9<17Fq0z0wzI2%nTa0gv;B{DAHne!OmP<*fUwA|fA~wFt*eY{+?0)P+6||7$d@0>b-!*tHa>q943^iNYkgSsn}{J=p(wLt^xzW!q?VnG&`%*-v`r?cW@!@#5J`)a8~9K1(VgwYK3WkBW43n+1H9(-Nbnc!S=VgKQK-r9&|l`ozvvx}cY53;k5wG3dcjO86yRgos1eLTs;&6d=Hs3`tvGT>3so5+yO7RldD7#&R=}vk@89qBx0xlttWEqi7EL{%&XBs<Ww&cWm!%g7G)yrGiX(0sN{?rR1CkAmllH=P7*%-<dRWg71xz=06a}VSstqUJ&_V4vr6-$lv)HPbCPYx4jfjTu($1SRpK6|bk3B!YVM`=@g78|UJ<YG`FZ5+(5s+Fg)Vb%Ze69>GLMpmW7Br1ukYq~4V)FJt!8f<&!rAVjjM_hq98eD3GxIac$y8DEO2C*(o*u7e$&E*q@m3wxk*awx(vWw!u>m3rxDCXM8KaJMEWW(2d~3Z5-zz?o`vCsDJu2f^rWC-+N!ef%<H81pLy(XZHYA`RIMyI6M|f;m;jO{{-X}kx5p(J!Uk{1GiH^XsPbXQ@W>8|1N|{{sGRCAe6QcEgKk#qwBLv{hS8H3xk0!MZvYzYpdw@|rjBS@06`7J<+Wt1vu*%T(e~{taon6bluFM-J8=L9I-}VLpmi<aOMWyE2styQI4s)@>1=FrcuYWEIEXh*ldmYCz65xT2PO2Ww8C5@Q_gJ=9f|RWRTA-=c)(^LVA7e|*5+s)S`dR6GO*)ytIlyv`KEHnf!`=%@X}F9tVq}Qs4Q;Z;TF8lM%y2joRvv$BLZ*}ji1i<anX6yue!T@PU@BSLh+w=S2OvKEEfXC7VXZZnJD&Vju+oU2(jQXR*3FpJMY^ONrn8_{RUE9%CUm5mimp^>)Gq+?Ks<jMUZTNOH-lljOlA4cln}s!EQd4z|2k}hV%F_dN-8WD90Y~0Pf;V5dx}xNulYOB?rsm>$=#sd-x9^VNs<z5xJBk@obdKKIVwcEyVNzn5H~Hbm{7-x(@}eglV~dtKd8v4z=kRDr8`M61}l-;MEuoAs<#m0%l?>*0<)-La?L+^Mwu3FSx|Kaw!npUp?f7d(+dN`K;T6h541VfyL)^<TnDa#_4B$Vt)V=MiP5dQo;hq^y-prOcaXNaBF#x<#y83`d@bNOzN~!-YpsYPuH)K|U9cK)86$xrO=}X?Yj6?A^-TVF>Yj)enZ=oEp~sb{Romx`@ta|({TQr$)TfnBC^ms1G$X6?aziNDHVOz!c}wtnBdxU_eZqCC0*=2{fby#P2}dR5d_^;^M*8f5JqGG4>h#K&O_(1$mN+t&@z4kGDE|Oz{Q=s|So*0M(GPG76&!FGm}0o-2GooK)0%XzADlNmny0jZBR;=Qges?7Pa#crt^zjyEqyOUPxy**NIyC7*&C=z_}}GV?zUho;XT7`=AI7N^Q4K}k_V17E-4rJ7LEhJQ@_eZr;#IQ9YQ|}1rgwiW*7Xnli6E&`)AMqsUx~pesTWhjDemK_m;&>LRC;{y^Y%z{tWYpVA6i@8B_EaN0mbg;lHQC$mHIOo?+clW&^$nG9FMm@KhFqI1V<JDzRaSvB7*H$ijuVoOuqjUNCGjVNM#ol?=a7XGm_L`!SEA?Q^wmlZ?o5U!R}}fMN9o97qS!Th{F1$FpgeFfc(Tr+Dn8x2lb;{l@8d0m$<x0Dlye1&>ECEEf+$$dX7q2WJgO&eY;7WNq5iGHX4jE~Ju$c^5(Q(9x8^Kx2LVHP1FM6-Gb%^Ur=A*t)r{VR2W)UPQ#@P09#?TE5%x2F4>W;WcIyr}s5WGhi98x~|zPr^2|B5&~UHATy1&%5p4eLt~uhIlCsA>UoAAT~cmy84fp#_Mwm;0d1zm%^88J%E@<5O$X&H3dv2QQD8IL?0#%F?XgwdteX>tB{ACScboJQBlye37ZEW|8Ok_&a-603*(OxdE`x!iT!gdG@L>gF!=5W%Hd3N#>?kC4r1Mw>y6Dwv5OJL={#$#XV;66OXQN_{%HuRDw5~%VK4SX2VC_4|AOTG+Fu=s)+U|<tUPe%`%B7^R5xHk073BP+KJSe<%(JSF!u30{S^xVRW_+RUoj~yWhf+wn_F`wi^Fvmi@7LI7opgyP^t@3I@*FE3*dSF5A$+1(&}RB4MYLoKjH#$mDu~2lZmkE-%z2K%{tX9kI9raRKyINUrob5hBZ2N`FAwPE+!)3}DvT+7G3d@$8;f4O#-?hzGQi&VZr~A6;oJ*!GYc0XERmFuyD3rWl>=%Xs`1V#s1Df>ufd^(w}P9nS)>Q7y;Kr*X=9VPHxBgnMt%dzH!{=`Bl~SE=@S)nvY+H5iQv++LVWx%`+_#sf6EWm4num;rvMKm@4vD&$oqVsz@O*ATp$b&k;m#f9LDnq9JEh}T&_l2wlc~O<`S4RI>Zjp!WfRqg;4;o$(<2Vq&#;U2+z`0kTcpEfW6fsBJ1Uo$!8$rmarQGS^xfMyq3DpN=&@j^r$R4wMboYM<ZX$DmS@PV6uHdD34q)VMv0j%WkN04y(=@W&AxpDp{kxy@8{4Sa}xVVJw64f&4`e9dMsuVSj&%jR5ujU=>+)Zyl$(Y!ouA?^NDKqo9-phyukL;ZS>amk(2{+PMa<sO1FKfjl`;Itbm<)YWR=aFN~)KmaBn`vZ3Cde?^Z9g>N-r5;R~aFr0rhjG}P__?{*Bk${~8`%pbf!av;ZEZrH=Ii@bdg{gDZ~p#_eT}hO-P9z91h0LCys35^pA~mjH0j9IF0B9n3t0F1J>I5^YHy9i2rw)e{UW3p(W0lP;@bfVK;BliGF(UxZo^(kbIf}~oTSV{rhaWX)QPDNge&YLOsC{d!Qle|)&#vGr9v30|5RNFt`;|WsH&%QxSLA0WhEL02MlH)(+$>gF=X~vB1uU6snmK|PPCO6qGRc_CoJO~ier3vIGmuA@|(>RjDo%of5@u`4+WZl_DWvAgrjK<3E&PZ99P@zkg*~$Q<)WMnU{S|&$F8gn$FCgq=~zVDp*39WxgX_TEE>Hx6ad{5Y!tuCmJQlPg8^LCWUsoGpjc6=9`ki2g?1M6Exl5gk1UZm<&LX1jx>B1k09uwU7@@DE%Rs8<)RQuB0tm_1)r`SUvu^G|Y9h$$PmgXjo22`TxyiMM*+kQ8?Fy_XPZ!m8}I1u#MLzMU$SHydop2){aN|xSle^ix<%I0$%ITlz;764v!o}8ULKXxHlc78OLvd*cps9xDuC0Ef3KD|LZb?z*TV3ED018B#MauCy@;4x%h>K28z}>_ft*_zxP_gm+Zs60opGs$MLZLZr{X?mc2<HCs=e%1&CJ!=dhvP;(u9ouj0?$6Y{@4aAA?=9MWa#*1rmg?%i#R-)58`BhucNCM5Rh>d+j`BQ~68LKKYXRAod=?wgAVgxQBB4p<uWy+nd^7$fT4puwD$UAh6;hrrOYMOb$uXSh1MIatTv=NZEUA_G@w6Q}-v8WV-4r1re-Y1BkB`>;ju?T!cse;27lCSCZrY`=clSrIf&=@a;#Ux0p1zWFakzl*~r59b8=OI|>BVc9ZTlCDdJ|N4~C&{*1Nw1rxPOV}6$kqg*XipN7P!7zCO7n(aYCevv2l7XW8{EZSK&(>P#hI1I5IlcLj&uze3%lYhPAP0LU50S)0>Y3YN(hn@!n@bwym`lau-;FZCy2UM4+6cWc=f<Ol%*XB>7?c|#z{!vfr6N|maKZZqdkENpZx(W}<g?0!s|vyr4R?Y7W~Z)nxyByjSiHGZ;bNu6Hf>q9U<B<zsz98KLpRJ|r(&?k|5Wek@1$)d>L99MZ_y$|H@GJVVa4^`Dp8(<J8!)m9-5{?-T7eI{$vBMS{ubDihc&;zM|X&QVD5N6ZMcjIQ4XVb3Pvy#qy;9l#~gV$Kc7>6z;G%gBZkXbrPe}u~Z@=WGx_@=R{fYhvq_4vn&&#Dj9K{Y08S8`c#=!gk7p@VFMQ(t0i>gkmysP0|=sAOI744sVuO8KzgZ1JnEmQ?hV!i2^Ia?GPa_ox~=0zMwQr!jWznwfJ6ct%{yG2XItlu(AX?xez8>!1WdGT*V@Itf(DEtE-c!zt>W<IW=0Oj>FG@O#^W0ON*Qlq_arf6sV+E1O#+!@I@7vwoW%{_OWF8@A{Weez<W9qz5l=*5NS`uLzPy6Cu1<cQ)&AU1%B1A&U90fIMTm&fbR(uqx+Qw_rC}8oq8Dv0G|mTcFDAldaS&;xY}xxcPN^<T>`ajD|p#`?m*Ct5K%oi^s0;x#;UH2IhbT3+Rc?tMxnkq5P2R{^HIBoL)j4y7dZvvqq?G#K9R(T+8WwOq6;GXHS<(GP&_S=&L57)vL9T)=fqVr(>aNA9}l1)6{T3Tk15?jIz<{BlF#-x&m|5QVU6WFs!*w|2@kw`91P{rL3M@kq`>*$#=gysf{X<amcA{TxZm(68b0_F1K#wFW5O`}hct2lNU}Tw-zLL*{1g*Bz}`5{T>XxaV1ceh5cR?cH@%dB#TkiCvoqTYsTwNc2k$_-$?CkDX$<|;VeIbY62ggNZ%!zBId$|G=bMoDsg#Q`20JZ@C|vMIcm52Y_Q4afGUml@I|hT8LWe>r*Y4G4{WU5CuIj$`?u+o7gZM&5_!#g2cmw}0HzJs2Ss>=WP?TbjOuyL=%(BR{Zy%flEtTryB#^a?>ry&`a_MhAHABL&t}4O1F<IYvO=riNRV{6SV{~5UcnQ;qgwaUp80!bX%6MvTS4%}gYnx3eOkcQ`>Vln_ltw*0ao+MSR&VKt!^b*;Hy|>J3;1VM_hQ&;76P(k8%<~SwnrRjLo&a_idt*c4otfhUrQ*$kT-~zF<a?28J?Jv%i)IhYxOoy&ihJ9Y5tW)8SzcKfw#}a@jJQL9)ag<SMGp9%}}8Mf}yb6+kP^YYZ~8lw)C#>yn>s-mtwdMJcBD}l*RPn#HH@)G(C-vnd>Lp5rBsEn8aEyL~7<MTyuDxFeXJHg`QO|3Ky797x`ffy?58Zjt3qh2wU`F>wWq*rSriDS)$ApBa(6l1a>~$fr-o?^g#k~Cn-WZySL_OQ1yJ^S)P~p$y$rVsVCYdD^i&ylR^wG|5k;@k_Dv~<#yJ95E?4fPM2aJ;(`^@>);L;gggAnr5TJEsQQNlb3uEfYt+zhF>)cj1MSR`gR~%ADK(%tVFa|ZO`;poAVsZxrOJ+ALP)OdF@ccVp=C%#5(@KNB<fUaZzePIx*ow%T^Y`;GBXKWNcPydubNC0>F^*?#%U=^90HG9&q7~;AH>&mFycsEw~WjKOwi_bpoFxK6=gSAE2}W{rjT-`K)_o}=Q(w<wR}zRTp~Y}#(v8ApplDiDl?imsu7HCx0Onp&qpAGIkX5V&Y2)SVI9-4o5is3-ngE`fZBFC6x*^ex$cRu97DQw@#PzX@hLPO&te+}B9MZQ+bp#@#J&s`Ew#5C0?twRMU2o?DV2o{#cXO{DA8)tOVEvGMOnoII>Gf8j~)9<Lp)lBGAX2{WFq{erhG%-Wk5?NDWbmbd1c};DuGf9M#?MjBTbcNk~uwMuc?{Tw2*8_ORKKPUaof6y`#Y`js3|l!sbZ!k&P@hf*kTO>CoxL7I87+F?!T<N{ZG<JIL$j3Mu9BB)oS33s6K_(SaFL-_8irbK-+06MqLx2HTo$8gy;CNi&0W*EWz{nS@yQp`nFDnsnMi0SQO_5C5*SkH}G+1sJcX_5@mXa*i?j%CWp!`BV@-82AqUOOb1mI;>>^?Lx~!Ne=vU@w26QZmg~W(nqZ$UlauA+<n~>wB(NzoJDAnFmWocnY)%Avy%2dt0<gP_O@i-B@hafgGwEakBLFJ`0Ur8W77i8W%6lWq;slhp!P;^>mv;LC>29rpBC{n$s^m(KiezU<1M}+8|iZv;+jrbXhuKVOz%u%gp+@<4MH_*ov}@aV3nG$XN@sL(=OoK9&aw1SV|YzZGIz^Oq;o{Dc#eJYx(50XVoe6kg{yniAsRjwa>_EsdU{8F}jNZkWVlGK)`4Zrw|r4IhFGG@js1HN7H$;T!b{IBabWGBT)v-RgfwHcyM$KN2(YrrR(flik~W<Cm8!M46fUH=RbJi2RI&$B_QbLZ*HYSrM0+F@vy*jlP?4m?czkd(cE=F6(@*%X;cb>(#SB^KM@V6A}q}?8H1B|U1y8`3UW0gEh30&H%Nc9-GHOArDs%TWS5nG|D!+#*RWryBWCLy>Hxy7%^;It4%sL)<QGPnyrw#2mznQ6L*4`k-hfsWgFMjfxwIiU>HN`#d@zS+ni(^VSiDiF(@!v0`Ixdl9X!M^w(L?NB-b|VEli75OP*ehmQU4K(q+JY@nY7E_g&@mS(Ptt2!GA#qcMDMA1nfEw%ctf>QRHn|0O+B7SE;_@R9W3Mxu&~Ej<zZpzm^IARbPmF()(tv~x>B84k-%FzYw}8_DhFr&59d=UE{)pj4aNbM?Qr`>KQXntjkdHx=EgjgW(qqq{$-G&&5zohAXJaM{uxtr=TWk-tRG&J%46_n>N#-^ef-G@;pa{N9r3b_gdVWB(32_JEJB=qUPoZ)0enyH25Hu6>fnIi9cZm!7m`5k>tzPX4B~`v<-Bm2%H8RC<HAE!31_x0Rg`2<9L0>pmY<as%@ImG!b(JX=b8<Chx_k05~f1gm*k{4F4F{f8FVFnHb?UxwjhG!h0vb}qxf3sr`Yv@r$Ysy3eAwPUn1%)(qr`jax5N<S~y`RtEn4zUN2XVM?LFNn#t10fs(nJ`TF)L5wqCiS3|Fyo9zD4*8eL@PqyvN*?xN3*C>r>UW;b7q3iGYplL)(S=tVmZ<VRBAChLs!JwL}CwZN5I6qH-g}Ukjk6R>=xJ;GDm?WsZ3DKM1AMqqwBmUum1a{s82HfUMuch`%3=MFQC`96rKtYLkEtw(uW?@7i>R~7-|oxj(Q2m{qDcm!US%b_FN>fRL^EyCkBjTE0WzLUf)}VL}7GeH8BoJS8<O1M@9d*-q2qM2l^*tFn$7#QNc_1^t%2ZNAR|R1Q4#cm_79-k4B#lMR*AHkV;wM53j@t_1S{2b>dR7(_c6?Wvm?G29MHtLkhs^dTh2LSnCqx<QIjBOyKn#<uvL4WOBK#Qw$SBdsgL-vyZF#05V3~c8~`igQ(*|DkAMg|JAjkP)VUPM<R>qHw+D9Gl9@r%<+`u@%X6@1-}-t5FI`F{yMTi+t7pCUv&Ytd=HRC5Qnq3*aoGSyuwoSxk5^jI9d4ho6=g*oHNXt5=B8Viyy<N1ae7=Ozu<|SIq74tdLP)ki*JOj5XU+7fp$ujM9ZRE0jg<q$X%-s=RVx9cWcK-(*R9u*ALLJew#q-^DA?&{_Hs)Q{1a7I>gyn*N{cfwn!K;;~A_zc(s41O;ay>h{BJLkT96*56qonrm=5$HBEKsq0IF)^5OV5!stbk3kK%RRwB60a0952n@!NUvhSo5^}myCq|_%GC@t_#LVo5DKb)qr5CG2-ZvNST`F@%BTLZX`c%TJU<xhrSYvSEbYq#04c6kq34#`B$^yZpQJ%mg^ryckpe}d29BZ>N7EYe5X7jGdh`#oO@B)4u(RkA6T@ZZdmHQH4?9wS>(-0RQPgXIGy#x@Jma#MB&1(>?#nhP|&N$em-;Q~D4ljfD>s=2aMmlR+jb;=%C3Ek$9ET5;WLiR|#p&41y~Zvq@OSSKBr#JfCjS^z!$3kQO@b|UvIYcB!qlgRYNwIQhqe%q<%IwaF$BtNA_5DgBCFPugI*K4OY7xLsHuW#(lca<H5f(dCkCmxevhq4WfmMDDy(0;AMmGk2ZwEEG<j(yju`M*8U<uTlf-)Xbt%25V7&0rKmjBt$T`I0qa0RKqpk^y3iN~8XDfjNuQQ9Uu$BolQdmO2vA7k^Aa+yg-ur&tj&8WIV!V&KBL*=Xv!uu`Q#K=8U**r@FM=A_<J?rt7*3v4cRLbf4ZUqY*)FR!RQED1rI%s)#H4y47}838f?r6c7@LUC+!J|$cU!eYORozewX<2i@BPG2)6e%|tc`A3lCcA`;3&inXyIUe$UDPqrV=n%wjd#yzBeLudmXG*P(=&MJe8D&4F1U;g9bQPK$gY2q>^idasdF5K;7X0zULKm8;n2AVuPI!f!ZWl=N>6Nc#o#1FFzd_Prq?N-~3?B22~sDsr+2d`Zh_G(dX{QrbPM}cn~a0>?%BQ7|hF;GcK#%*f$~LHZv>N$yc!d<e`}c%1|Yx%|i3dw8oO>IyPni!U^RKwy7I20g$5QwDddyF1!SQJzMZ5$D~i2?2&Tkh)HVqKUC&pid>MS_<QNk=F5hF_(m9db-n>a0UXiWq|J3*t};nw0-rR&83UM0k(i-V_`Arzw-W0*N>KCvn9`g(LWkW{OV&I_Sm-YI#I8_VIBLMu;=m*;rkvKj0Gvt7uENZ3c==SK@M0<hZ>_kw88bBHTmjW8JK?JzDYDei+rJVem_#TQ5w97^P$}vZHV=3YIt@QDRnL%-*hnwZsQ2HsPLm8*JnVSJ1W?JpGBwaaIG7{ixvpCP%Fl5|QB)Z*kuS6S{xuahAZyCVjW1AnBAZTU6O8ur#9<GgQNA|*hYbN*tMjp5j+e-&@&XCei8AXYrXBhQ0DTG6t{Kdl8+kxp0!b_;J>R83{`^V5){rEpu}27F`*V8yLuMVs_+q>fRpkue8W62RT0>A~RSo<AVEhPila<!u90a7gDmc&-h=nIf@S$StP3`9Vmk2Geu8j7S8qh(IO%2xqx(49gc(}iGmg}dS9bdIY3kwEL*|GE4XPc3cR!#gS^d_S9zNy#vZ7lsC)Nqku%+YKXPzW6jb%C2K4apHCbDl3Xmc~yYc37yh_>ejZv#vu0Dux9!#XRWG*4a>?uM6+m7#fziD$q3Ig$E%VP!lu2JWs<hp^JPSR4fv*E>`Nm=askkfEq8<C~$hN(_5;`s$rY2A_=g4C#N_BWPUD?X-(T8hZ4R@L`WhuAYJCalrkNWJuWLq4Y>j8vZ}N_3oLs4F0DcXis2tP-haU&OSU6am1W1cyr>ATat|ub811wq6D)*nt6zdgS5^wu;-c<qa{{r-XAjtxHOgvhdq`<ho|IsYZa8WbOmym?0dGDHdZ_o~vvxuyl!|j%T^L)&x~c18-j%m_q-`1*<LQiA8PQ*{!a0rwUQ@ot1Re;z5X4;qkTIB8x6pmJL2>xmnG*ZQwh0GP^v;tAMp;o-0Kd(J{6eh%u+rnDHr^eHN>?*POPX3!K4(QY<-2Z_kW#fDR9S&o1`VzOvC`%0C{aYUp&1w{+NGLhy#PzWCG{oe!^q)4LD(Y}W>uE$w8KIFczd^z-NqbAVzeoELoi(tdMe-f-MF-qObE78EIy)rCm%4|0t)~KhqK!VC@Q;lVgQ7lnDAxdiyH!b^fz!!d1}Ug(fmk?wA`CelZyE`f=lvxrDR;hE10EQQ32VlW>Pcn#nN_y=G=^kcTG9lSoyNZ3YSBMU=%^qYuE$;VKs@LNg6Km2-@zy1)$tcySi#)jW!9N2+-Rw$EJSon`Edokj2|+^aZ;xC2Ro%w_E|q&(T6?m~BOfPl^<1!Tj+^qpf%>DedN!n(hKZE$1A&&7N|zh{{305^L#9J}A}(0^&Ua8aiFO1U+@6EWHNuXDMz;!{b0gjPO1ezW6+Fn%a$u`UCYQbds4^0H}@M4x<FsdmbJU(8R#YO^o>IHCD$#c7at|T}E7q!sZe*2`fPSJ|N1TdNAv1aSHXXb!PuSjtV`!Wm=?RnBWrtOAriWNg(?cj)9BRaQ|Jp)00eIpm(Y+0m~VI@6!3v9zr#=<{|8Y4(Ja@X(23TN;J5`SHGb&Cx>RIZz}v4fs`jbpBxrtJ0B!H=XOhYVK`_i+pG;|Ea<DsHMaGa%CjWqr+~9X0yakL&Do;jQ`vuaR}wI5$GC#}$G^ah!y1kLJ@3(Zy5MXCF8-CJ;)F^g-9INwcF&RRgJLK^lhKTk9ZD)k!GtDh7dfu^!^$kHUOh-2KU#)<Xhg@Hx8%$NTih|5q`D}QlzXeQ)q*`C7{QJNtYyx$LZulEI9v&0XGXZB@UhM6vW(7&Q2hWOjU}oc0043$p)(vClK3sV7Uh!>qSPEq+HA7M=sw`>ZTk2bfv_0z1DC#zy==aUa=Jvh$UEvRXk%cr3Z_p(3`S&N8brw2|HVa|4lBcK_zuv6DTv%zoHNJaREK0&wOtvyRvDN)^lK`&s4WcZ=^IF_kbIvG530YOEmHJ#EGpp?EO5&f8NW@cksL4rG$Ytb(?Hh(cF*T*y6Uxly;TT7bf*#9V+DuRVGa~qIV^$f*Qx=aP0WTdB?D(IPA@1bm9TP)2_}~)t^gS3<d!6kkR^&;E<G`Pinj!-RwZrtDl7$&JN!MN-2T_o49wwj6%2$GUqW6@V?%`u76I|~;BqK@0@?s&b#yf-06G7zt)OQcip!nlNhwCr5Q-M8CM@<Ff#cJ^s!r;ngb%%71{31ErMfOFS!8ipF@yU{Yp#p$Pn)K<D6ioP#1R~<awpYccr=R7C)?sE<%in5%7akXD%we!Xi3Yury%rDzedw_;*<)&hg|s@opqY)pY;O;cMX$b02K>U`%p!UwDFw~84H>)#^py_w?jbX+`_b7wNQAmMrXM<y_6dEBedvvg1*a4h|i-f+*wN<h%oe99^!!>bgAz?j3H@XG1G@4%V?jJX0WI$2-Lt2kZ4u5X@pX)iO#E_c$peLbdsSFbl9Ymu$>BoL!&jv;M-oO48Ve<Fo?D#-1%gZ)yjd|fxOqQyzC1JlkvE3pxhIG>}vzp7cXo<%^mp6^hD>&HgE>yy3PY#y^|o&yO@FC?Wsot_~U%t1VedjITD?bZRXQA{Yw3fblope?Xo!n#Q2e?n{hy2Pp#^o<F<SlyzVn#bGE!cyi*4>o@s12Eg_mrV-%-`i^n|_O^(LrI+W&eJEt!G1pYx6TQ^p*!YYK!tT_-lnb)X|NI%gV4fVHhjZycr&~A<O$qEHbpAT1F7VuQH5_mQ7wN(sYn!+FwUJs|9VPEK}5|8|l_0A_r@+-`bXrN7zU;_kB(}PMVWc5)Qi}UeUSkQbOq-9m@3U7M?jciQGXs#Z75w3W-XA4;VR#Cyo6OIo!uKA*z9dpfo9Vpwk6OZS_fb@F-PeeTwnx$)73(GP5Evf+td}_|{6-kkwR*(|F_&tAFQBXCcKb@eo_^LDQ?fVIW@^H0P2DW}g30HTbEd;Oi$wCZ*wIZp^(go32x+*&yh8Xv2j>8K*cfv9~X^wm#VWhBqSv0;n8tX|WHsQ>ik=kGfeXQGyjg})pP5*DQkBsuGlwp}zf+KfU-tH6}ew_iNh{4n%&OKt4W=Tte!wNTU1{%a|3(kp$+`9I_mQ3&SYz4?2D&}C_HfNYQ%bc(9`BSeNh+yd|r;*F#VLa$`9WKV%peF}r>r86qOT%QTnY4GQazU?vTiN<99EVu_VbA(siXHK4U(qar6%01>uIkH0iF6#M{qSp#LlmxUj=NJOH$1hlqm8?p-}MC!REyF7v!C88i(WH<GHCgIJSn17ZTl*zlxZ~MC!lU^df!2~v6O|G8tXbI0XR4$kQ-^G9p6TNJcPNDxxtXw_%rw0^Ulkk#B)@~Sr?j<Wx6qKkvM))imqNN0AZ|Ga&Tb&Nt-W(5^~um5jpl=pr&OpR`$?*ZNQJIavMgR3REIE=_O~uJ2b*CQPKmnwMZ1tbCn((t`9qr8#`Lw3Cd&MuOdIx;F<v<lCzD9;<dnrG4J&782M-hS5jO}ed-L(i2TGojzv{LPogS94`6Tbe^MLA$E@ZEY$$htC=J8dyZ+1p9l8X$PJ_F^FEY-h(HV>lwO^dO`&gg>ITJ-2=hMj6uINQ~IT5cS@9e!uSGG?<zC=<Y<gLR`-#bx};Az>YmwgA*ypPV&Lp$2G8n4(-3Ib8+3%Cvn!dYwty-1BDSSPI@VZBy&47ip6>lT90qcL(`sGVrtnPx}Z5vpL<=1AN^gJ@==Rz?^4ta@<Pr_Le+$p6vLNC@OcoGd6wRbgU7L^SHr!#$~YwtyRG3C8q_x;_blV7MG&!Gx_cXFb8d(MsPu64dl-2Oau}piOapz7f0{nv3>#%#ri(T~4rc0a9!2uq`QIyXBXe7F7ckYG0i6_B;Vs7noKiE<VI3iopV57G((2;22Z;jHHI08p8ZJq`9AP<$`wqqq(wL*1-Gz_l*F!%Q7WkF>;a0y>)pv(dy>GtUl1&lulgJm*zY)R#H+>@Y2xY91iyqy^L-JQAtaF-V4GF`W_v&JV(OEr1F@q6{vb!qKAsBilr;n_Uad2F+%O=A%Itnf^vxZoH%TkB?<6HMBc>1;%4r$CJ~ek69jIW3M4lv@hX<JebHTXj(!q_Lsvke;sFGhub*zaD>w+Syq(%5)s;DAh<cBuv+|5hRHK(~Mf+Jz=77XiSqY-i3M8Bol2v9Fs$M+Dn5SCu(0n-My-9J5r2>dO9Fp0Vw2sJIRQMAA7p0uRH{Hn(DDWQVgvwrNmoh^H5}G&LrV-?^VD{Pd)T75BSn(`k+IG(E4%YFw>3VXYp?zgaj+~j+)wA2hRwiu*hgjJnwOC)?s!5qXlM(d8FBZUzIBedNF5=UzBnj;a>lp+!J_YsJFDQVy6xX42jeO2CAv_TLPQo4SZ;eZc?OJa%0H>UEo}1swl>jTd>TPCv8h}mj!dC5Z2%kFg)&4g*zX0gn?QZAAlf#6nfk$A#+XSJG-iH#1c(*HXV^5~1w6+27^99bq*~2AwG1G&-!o@d~`za!ys)v3r7((PR69f)HhO8V$;VJ5D&CO6oC<j$~mRn0A7unHeb`o9DZ6(nTG7SUp_g|(+w}b<s-?#H^NjGXI*W%{vzw~<qpSe%kcY&7t_f7C{uP<?{W)FnCYXnqYHJOrU5X?%p=%Zv)o)a<>{}2)DNP{$&GNt9`%GDC|5;wOG>@VRGh!HGgT<r9D4DG0o`&7<J0XY0sRR}ay)&yftD<~B*Y-F=G{1Nj&-_2tpEFYq~M*rrbS+gSD7)_SQBy=?Iv=~xHorL-;7$u~4o|C%NjIWVW(GUk>Q5LTPSi1fbsn!k2l}>IfZ^}KX)0&J_6Wq*x>1bYteG-@sM90UFl)_O-&k|4%5SmJh=$IZP3#x=PNPO3(k;XzwGVBIv07Id2uw8rvuT^|SVcQcWI?Cg2(MoC(WOgj=NI`=?=-SX)h%|thPc1h1<+SMydGTlWT$xnB7t_keA5S9npu0SYpz1mVW#pz&qG3UDN-{|fV2K!NY;54jXK)BmL*2koQp}o*|1{EK93xEinE*_G_j9_@P&RwW!ChBD0rD`AFx0WQPQUzLFbs05(+hB+o`@gVwL(x)37SfmLOcXZD)Y{2AwSS396o0APrbvsoyn78ZgGW8W&2;SKUDlX^}*B4g_{suFa=f}=xTtNP^+s87<LQAd#O%Sku(jJp=pBsg1hg9q1OU$su`woU;Q&f`s@7U=&5s+o~C5`sPMU6yT)=x*q!KECrQ=1`#ZyCYmYK^EYIWZJ%Qi%b^x*{`gR0<uOQfvIU-AI7VwB$U@e-og!Z@_7eqn;kvQzuqY19I_(`!@J{<flbu~~14Q&CDSOJ##2f>1&p`7uG?BVYAsQoK#kR!5_$9=1CeO$UtK`1-V6&97;dZ(xOOw2#Zd5o@mBIy8nAMtGw&!RuYg-gYU!S)qt(+#7QY<qK>oBA`7n~5o)2kxg7VVl~i)_#;(_}Od?c=7+zn$iWTvfBV5{W%J=BjIG7@tI+#q#*lDts!K23SRtmHv?=Fz;JMZbU+FQqd+RXrmLqE+FZ|7f2Rin>E{c&>PdCb^?`X6!7WAFU6dv`L)6U^n?druGWIgVC_WK|%zGscHc~%xa)4FR00_5vFcJ-OYzOpQkEsL{_m#}C&E0j{cF+ogCrBd9k5kLRM*gS|VWX&u@FRRZeal8<p5xVTm-tdUSV}6MlgVwIH|FR&kkk;_b%}uaRCO{eg+UVBqeI10UkqHTxLpOC>No@31t0P?1zf8U$!g9BMBt7sLovfQb;s`(53`k|(6bCuVszdN6n#(APRm;+!D*vx37#n_RaeO_DAHaFss^}4&k~<poI1C@BJS(46^Me<4~_}9{n$OBes;~V`ArBM_3eox8VU>Kq&I8H=*Q6d_isXZ9oos9H@}|n3>UMrQ_9B#R>YehXmh*Yz@uQx5EMySWF}sur-f!EB<EHEwv0c`lH8Uk$Usq@&&HUK1z(-xL%IaRj39`7RPiRJFizyW@m=wUS~5ijgceb^ju0iGkVRv)9QcmZHWDkc{yp*o3~a(=Qmq@mibj;&_l9V2T-yv0c|ULngHW>=ksQQvsix(6`0{qz!=rVf$dY<Ol=SFL*<%olX?8WVo7|E-_7t@VFt`vbgbbSrVPJ&$Re*(!ei^_6ZQFmIOgLy0_~Q;JAHh9{ah_ps3|QdFamw7v9)vK^o{ww$6%S-Q1>P*HiYaCYDEZk%n+U#tb=jFO^4Tn<`FPmLTbqh%g>m;YjF4TUX@zziIz1YxQ<gkJnDZ@eKW~cdn++&f#abd<A>wl9=^hnIHk(<$Ajc;e#~=na1<-^DtR)4+z*r(tLI6M{NQ>WEhF7k5Z%S4|KQ&*3)xAdSPXjqh**CbTOm{xueeB!MpI1i^z7l-lo{odvzy|#gH3@WSdXNf)Xmb-q=C!L6VZZdCQpg@2<7PXjE#BHX&Ck#&sY_JseN{U+UsWTk!R%ZQa0FIXOd$!KlbC$hzY>YhfJtd%)CokuN|VgJCSc+eS7yj;u@xnqw3PpK8;gs&E1rj(qu-o3(BopCPwSmi{?Ma$k~@rqu0(XpAQlHvEievohfJI(<a0*~6rtHItTT~045d5ZQ)rELrfbz!O$X(MIgi$wg;18XUEAhLA+wiR5YX~0utV=xPLqsMP$g!<^!}}-6g-+BTJD$mHg87Byqx<30G`pQ9g>fM{zl!X0@N;sWfq<=WoXFThH8I~zm;%aX<_!!a^IZ|l(?*lYykO%0Vo1m2Q<nI>X|>jifl&Z_KS{Wm-1F9tYMNsHb>)*YKnm*VHak?^`LfmZH1LF(7qzPi{c`F7yAFfR|0&<lBKYsrT|PVG->kE#}p9*WBb^uC4p*f+}A>1zYK}sZ}$%$`#<Z~y1E7t+F9qamo(!gJp<1<EK3my>9ffOi$Zh)tDRF>HB!6K8&2`{3dnYF*1|DUUVF}0-^7c#gr{eY0cXXQGIyhn+LAqmNBlO)YQRc4M>Hx1NL8#ItcV)f1k?ilRXH39L4j87*)bJfP3=$uROp;yLrCFPKAFWSo_>)~#Gnq+$nAW!@=oI6Yr44t)HHb|658b?lIf4qd-&PA7Xs!KTSmxfpBbLtb!{qtsA&*6;~LaOQBxM0uT$?BwN`pV5^F_Dszo|$yAGj9%4!=WApeFjn<&XzV!*u+tG&c`4a2S)r}(VTd}Xg76Msq-wV^ZNMOBFG?Sp6qaI;tukkQ=yicSdww`@SR_vCxl!$Q$h&Rn868t6bN4th4z5cya2YIfCnZ^2=GcW*LV3kdxX(di~HPpo9%hHj7^8a+=hjw(j}3_k_xyeZl;>Je1VP?GZ%ZTi*i8jd9}vSO9vT!TG6Jmm>+lBGJD%72>h30hhmj)8xy&dxBKLkP;Hqk^Q9yrux>;$qKsCgJ(dC3Ps>=1gr%JQiprXM*QrVAs=NiSV|9u2`)c)xb@_os^TnOSS*D50Lj_T#wuN<$=jPISv4)eBg%Gj-28mte>ckqncTO_>sgqi#S=_b=Y|zwSYpMkCPBZj6nwD?L`<JnR~qTBx$XUTA<g&NSj3qAHMz8PHMiqn9J_Pp@Qvwrf6plBlfG%+7qYLij|_xlRVn{HW3_jb9g>*#(ygg(Bv?yc^-7!PFlAdXs(2Jcx)iRKONxvG02#|pj1QrYZK-18Gc^)|7(z`8Q`0KKotM|LRnP}Qjds#*#*$xCv2&9p>N^vZlgX}wMBb>Z&yNi*w@(=006J87GhsRvVR&f$NGf()p;+FMjL}_*h`CESkZw1Fa_>*6`))P4?NMpp2I2w>j8)0l3-PEXg3lelHS&YII(|A<7`vViO#1h)F4XRt`I^C&YieN<_*oad;(7L_fuS)CSZ#{wV!jlPdn`iA*g6G?N`<D2=fbH0L2>OUamc5-P-DU)J!}<%_1E_@WS!<_T7{_6z=_riAny=YXCQY4u5wR2xL3aS*n2Tvp4F=35Tc|@7=mC1Rd0=4i_8Fj{-H@V;M-_ChxB}G%mE@)8M}RCJ1HzCO<7nah5@S=-;dyRdWmvchh{&n;I5gCm}WkV8fEa?!5@=Q=*8OEm)_+WhnD<_HbNZY}3=kYhaQE+F7F*1{EIisPEw~Ua4T?%{{SLYuBKtBuJ8zT1%lD*SeG{Yj+z$g6bfx^(Z@QmJQ#690e3fjt&j<!;ld@TpULj56xT5rO9k~j?ol9&x7t2g_%9!7D&e33y}H=gP=U(@bZz@B#8K$TplGlZ2;scr8qX@Vq=RkT*%?iFg(b-#G^cM_}&^sg&QyJHWD1Q5@xmTSC2n@896vtEX+7Wro28-v4+kRQlT-0xCI*CR{XQFi$+C+SuM7<gs&P3HAMJ3xhs`uKPj4Hi~;@Qm=ea$=igE1z(%n*L`Z-y2e^PX1$)@JEDS}z)bXPxd%S{WnzN|{gA^DqbWpUdL(jPG{w{Jd6v*8~&W6+rER=atcrHQK4zCJfP=b#roETEJ)uJubd(GVFw;g?jf+P3QaCtqrWnJYX?;A5|m&%r@y!@uW^~vz1cI2p5X~TqNs0`&XlHqqf*U6H0GPRl15b>A?R4;Q+U|s;c-neiR5I*tfdj7WOX<yKvCt9>hkrY2%=xin)G2~?chvLXosxf-Bof5q{R5UwWcv-Yy7<u&MF1j^?(mUXjFBF#VN;h2r3_V4|CybA)d6Nf+*t+KIW`AwP(hR-5<PMo7*+Qiu{%i()p%eZ?_Eg^2ufX)yDtvit0NJdJvm-BDbfd&#fMpzirkRC`?rRePqp;g5h;BI4JXO#k;9l73y;cn0rZ0{Oj7s$c%kk?)_E<vvDV>YWw?J{&>j>fP{0w-A>h@^0TUP=p01ibeHX9D6U>@q;JdBnK9sZKGH3zJ2d9Wv_@s78vh#KZh2!V7JMM$4NTm2%Fku8Wlho1_@tDX2aC1W0dvh`IrTdxtUSfPTccccyb5odjPP=<ykk|W!N!}{KCCos=v9&Pco0w1bP^Nx}(h6oxSSvMH|${!uGn{C`v$mP0;7#~4AgRIaHR)OY1kJu1J^yf=Xd9aUmz;;!Je3up$)AA}4Fz!#2iHl-}-y{YPzUhc!zU5Phi5Ejrv$89@QoteVfWs4Qv{O_1sfOsU0B@NeW9XL27j0hf05G<`cv4m((g#-{h#|1QgnNuWxhInXYaL|sW<yQoYO;h~cjfA_%Y^rVzCM$)w2(iOE_Q$KNLx7z@<rb&75QlIkE7@EjtPy9?@%9b03)G*c4C#Z8-WhLsPuqdCnsfuI@lAcTrv3dD!(t59G^tnSN3mOJau3yvXgFsy!SW`RvOnJ{rjXEQJCSPWX`z%7I`GeQz-6RbKIA21~@}R!DD+0U9U#sO6Or5@xvq5hrHFHY|Xx9N#lpJ1i70<{B0<1VOJ$6aSHe+WE7C%w^E?yl<-O6!<FJ?4}L-orG`~ic5IQYMLhHbIgc|qCUO4i73I&E%GqoEIgt|e3HgPmT^7a0kTf>;_?X~->9vt<UCLJ%deTFx@M;>#7Ag^Mi5duW4q;WQU_m3MXIUtw)QQ4!U2Wp+70*?{Cx||cgbs$E@=P+q7*c>8up(J-(^cV`z|a*~E;whA4InV5;-zClo6#L7860BR64OB#v=AOgy~WgqFY#FB)5Yp!S^+gsD~Ji#?yi)IbVtH3BBg{;m6$H3Qz#NHutN}pJ9L0CJg^z5aMpD`#W(9_j4$1oH-~ArbGFpVl|smWW@TBH)1?_WxKsuz9C?}jw~#Lt0M$`Ko?-=T6kB8dhJx!4Q7says#abOHNXYj4V*o+hr6T-%s8i^33C5LN)~Wg!|A9Q(b6lDJ0E{91%z!pr&9!OOMTJK;E?;~4Rsjp#Zl%IRV)VRqcCk?iYpJ|+qZb}hvG0q&&)}9XU0v0n^uYBBs;L<O!i`Gh#G}08&$M{Kr{y(&RGh^cDRJT5owZ`xQoR1qMMTZ?<m1jt1(AXgXRn?=GZ)v+@ykq3wcP%8s@^?49p1~RrUArt5fmZIa+dQjo{=~S`k;xyI2ASf5%(RZY^O%D}{v5ASr(0b3gE}501w)6=@S8lmF@m;ZTUq2>KW~WQ?!%_2IaVQ;RhWnVhEp15tbYF@Fv3Gvm?lmf9-tNz!sCDr|5__~|{aI9pmV(nMX=&+#mE{<A^930<`>+nx&?)UBNWV{J3-<+WPS?mB{Cbjc-mdb&@uu5R2$?3eWJTKWk0Vvk?@CqZrTVp%||=zjc25wDx^eCURNexVNbG>+{AluoNNiMl)E*nOOOL(R_wLdoAA)fb9}7n3lKIvg?F(Sg<XEI~LI%Ve*>eP3UiIxsJm4Cq1wrRCI6vE>!8gWEmp8CT4Ev=Zec@<DCvnBPb8p#wKF8aeUw%Cf}9rxi#B{Sv(5GpDo!UCU`Kf%jFw#$BwMn!nW`(G0`c@pHIX2NziMRwi-G?j!n(US)>Ou)B7<z2oAGbUhuN4g~GjPqcP|UDIN<#aw1G@|OX<gIFdGQ6IvM-V{zriB~{RT(v<t1P86;w&-~qFW>H8ASoY|8nEF~ZRvnpape4rUc%nH@YqVs`GRG~2iA7?oBG&cPC7K<DE_d&b%vAFh0&6_mbJBDs_Oc`?uR()3XXtUlf3AFJxqRbdH{p3rhs(YA4(Y3dEjjx);Xfl8ytetMx`Fw-^a7t3f#lnSvT;tpDseY5kMrf8Qfcp+S75ubIsvMKHk(Y&&N$U{?pLBx05ml88u+~Vm4ux1F7hY5^4_}^_P8?<P^epJ&;Q~R}shLRS2f#7Gbrl9EA#aU=<a1<OPA?jDZAVOhXV8cDi8uOtzf^)l~@?YI-96=zuskNu-O$VEXb7X!f`Fc>%`por*fM;_!9-B1uLUcP$J2uN=j^%g-7$Ro>^_gKii)&vGf|P4$*ZCugXN_xYu64bmi8X<H4~>k}p>D<q+nCdx>7iiZ|JB9?=FgiV5G37i?U3ixJ0h>n|N+=w^*!L0v*HHacRUUE*cU8>KDy)w2$w~G56<Pp<kl-MpGHj0b;NKS+1&M{=w%nc0Cf~veA5dh(Y;I(@&nZ42sQzO6;4#&w;o})*!d{xivt4|nRA?lpw0|t)reXjcH`>^x^8SnE)5Q<+MpY9}*-tJIA&`QG|K$^WseR6P6e8Xkr&Dr){jnK4%Evmmep&+wlXiUuE#)N0hQ5`77WN;BF{~>wNGh=JJRyDl$<l)I|h>1S8cEfL=)11?Nv81b(5_2v_)@TxR0g`qQY871{{qu4_3gNs0v=yt?g9dg&Qn+Xm#elj%macvpaB{8URP6oUu<tj|)6jfj{3(T$+!p0^+!EtYedB7cHOo`4h%EPTV&FQq*`967a*L!QXge2Ja}M-B7iKgG7WlE<8Ez8Xr_M}YPdcxumQBpo`n|I-E6Z07nw!qa!9qXpb;0#fc$*8#wYfjq*949BwoMs!@@!G1!MFqIGWKOqLj4ROO0E05tRABYt9zsA8E=NNL<vJRc$yu6puvTBoS@MZ)S;I>b)q|RyDG_snkBOUCtJkTRo6}H^dH^36-*<)`I<4C(O?_SM_{Csf(->4{sKJ7|IGi1Do*vNkpfs*UrI#G7jSs|6u9YH!rWt+m_HEo(_2NOA^N;V#{=CfkHUq-ZUGhjz)-qdXQOqOrxyQT&+0vwPAGRJn<#j;9QbwY={1jE%>))RqsJm{Ld}q7G2bE8J0;9uTRo4wXEX%|QtUb=?mgzC7~?cYzCoGr<qL>9CD5awhEHujdJnO$9?l<$8ACYVoTLd#&X{#(tGGFE8Ibt}uPsk|<#`Hv2yjJ2QbUUgqFIri0>i;mLnJD)7oR_niK3Y&%BFZ1RQnHtzVm}$II-Gkp%|hM$d>vuxFeI|Ta{u}t|f5_UNHN^h11Tyn;0R6UtwcR@w4?PriW=U^8$%ypF{|sfj($Ou4@TOxZemE11E08W(RH!Cput#$$tJ0F^$^9-Bmd_c?(+5Co?iZ@q^7oQ*~BjVu$o%Mc@F=bdCS}i<}PWtBj$Qh#i_RlU>6j&>@Z>SkwjkF#oz4DQ^KeZ;Jk%bX^h(FKNEWo)Bah&F2X3_K+X9Hi>wf83iK6hh=1x7IVFnN?W6MZL=ZGi_tTe1Q8F_bME5aqce-8@4dOglgt{SH#s@Cqxmb@QUZGX&?2vx0HYdeGKD!NT#FysS?bYUp6Lb5925>Tu_@e1nH{mDG_nTg0P0l3{<gC3%}&mAP!wga{f0juJOC2fT{X<AC(j=*29i(Bb)HQ@15jf@#*08qYGa)Pl=vK1>lww7p-|o#+g=sG?NR733Y-H2Z^uZCpirk1DlEr<%|&s=X|t#%HnQM_Vm(94MfT&E@R?HwMOlRZp%TpF3*qYU>IQqW$@oZK|0Ga?5K9rlo(J8P$AitJ+3fvp-e^n!{3xvIfp2DAEc2hT`isW#D2DkdRPz^?MCGZrcNsyUeH0)>W)x7R0Z|a88llkQe}edg02*$T#Dx%C*IwKFXX=PtvA(nz+7lmAl%3u9Ds`yZ;gO*4P#08)u1?L6n2RvJ%^XjTa0OdTl0C<v+0OEO;Kq3&lY7BgOtMC?$Vs3iQ~&rae`^j&t0{=KF9%TxdZ$+{71?{3WvRl2&=~s#MT;I;;L>Uw*9(_^Af{-&>TiqhdrCbHN713dMT3LR@|13rsy~>MNwGZ(ORS!Bvz?HYGwGzY(SEaF>yu5U7)M>oX~-LX7}HuRJ0!}$Mmw*&4Gfwo!~qkrNNm{B98VsZT72r~BOv0{jZ}MZaQrM65wtMG+v?5X+JtF98ZO8w#e9h8XZ#`{be!xndu4Zro|n%Ho%o(IRP!M)_`D#vR1%`zjRgzcT_WzUb{PI9y#(zQNY4n5kTYpUMCR*&f;RE14a9&swK;*IgV}7+i_vmVkG%UWus{4rS+MOWg>hE%xdSlaRD0Q5db)#LBd_?ac8z=)R{@ck7amZ-c?iN$$m^ZDobXmT$%>y;*Kuz`><$7lVTmnu9s5wQ`T&-sK#U`;%e(}=kZj_mIyFq(Mlvz+>&h8xzEH)_3J{ooV$-`gQa=`AceuheBflSm+ChgcZ~5Q20zHGDrRu@kp}P61t=(Sk=JRRpj<res%Yoz*dBT!779fTSDOZC0I>m$?^qU1gzPS$ZWaX=k2r*FzKRsXfv^qpy`pCp7ejQC8A`=Alhfjhl3;a`Q&L5;GzrorvOk+m5>QnN+@EP12_i#!ZB8#HwdKACNVnSZOL{hK@0>rNv7Q6iv`zaI2r^|-1rHnq(-9hs2w97ThKc~8Sn0nkW>f)#$3mE$gI32PPwTGazeHl8~A@yHGJ{2bc9J+@dVZQc~kvgIsK{Uy)baYilRLpG9h5k6*NP$@(XpuJ}JuHL<PcOo|ehN7+6z8@GTItdtLc0bd+REyIw<0W*sKJgGXn7Exq};Sk<?LXj=a>%*W_8{5;l-gxgJ<V2f0s;*IIlz9374~Y`PE<<ft`ONpo)*>3t~X@ZNx%QZ|D!@j7uB|k>AbpRj5gKp7swGnu&5oRfP{BYji8<?LQPC<1S2)#y`Os?i>y&yW=%N$Rxw6AW0-l{00@Tw#`l}X6T5K=1LTYI}HKb&FgHdghk_Q19LOQbZ*;=oe!%YN7F$p<+mR1q~p3+juMX1oomXV9YY!zL?aV_cgGG61n&xw3T3M9p-Gl0gKlic_}U;X;Cs!3K)YWI02M<Hro6dz0s=U+C@_nEpHy~I6^dmd)(V6y5<&|sT<A=1Z89!NSNV*0pybIkrrlg}LUtth$hI>$5=(Lpw(X~gZ5<{#EW^NrPt{?;E)sR|(4W0lE<#<EewrVCjA(SD@I6Q&ouOm#y~Yb#8wJ{Hz&vG{Ar1FLV1^cI<Qg@gsx~<rNPZ*wY@ON>*w`FQDV{3Oz|=9dIc=P>N;xZ%5jDL78Yt+R-wylod@5<@Z8x^7LnLeM`q?B}=}?Acj&=x%H_DPu#VLJE#*A5d+ji!@-Q&PJm=jz8#(&uXw8n#63&l_WEJM8<FJUEoKtM?@T^yeO#?ZlGEtt*tIiOHJt9G}{AfL{8*M{Ct9m;f{Hy-^f97v+W7+m#<cnk5_9d-RSm#XT4h3R0y^+EzD2e;#nxQUSr^FdY3xwOQbi#8nMS7N3YxG~2MNlbS<2N(ZP@eEkmNYAw{m=Z4QFa%e?+HA+}G|_8UM^1^sZx0p>uA2M#QJ8LSh9B7qIbFNhO9(#u0#g#Z-PB~NPXe3ve#Q>wsMRWxEuMfO9Hjk+Eh*jaeJdnSMO5E|Y+7K)hzSMcCWQe$TL1A6I9tTP6`Sc$s{*gQrJ_)zWi}(<``JZe633xD*o)x)S_l;=gdB1Us$W-&Jk74Cbqb?Gh{(>CI~9X@ZC0@X7u4Tv$ihXocEJ_()KrRlbERf-$p2CAI24e<6A7Y3Ok72?L^5(=4*LVASvpkuB}$6M<Z#b#2!W3{f7iqd5?*6z5V_EVctAUF%HedQl*AQFujOVZ2Y*en2*s7!CyD3?fskW9MFrB^6e2`KP*vwEJpBuyc(TLnrl>!(MlPG0b0%^+=e{$h=^&>pTSp6fQlbR(x(3{4O~hf?{?d?d(IekKC~FaH23W!N=X0%o+G7R@C5}z~uo(|HY}7ml4X+c?Y8p34k4^|v3UqJ@gWS9dUxj?yhMm(vrT}it#i!DkoDXEA(L;v?;LRY{vqLoNPMhWCruy{+K-^~hb?IoEJNF4N@6t#?2iohT*bFNaI6ldM2$id($VXoQl7psltwyaSfz(+UJ=#&q8fW*M``bfTJ>Ja7P_A>C>@Q&qL&Piw1)w!xkw6XuX63P>Bp2?uurjFCx2@&yH@X8FF#HOsmh0n|fxC|QLW~WS2Tf!6km_>9#o$o%*OBM|nh+^*FRSWQ33`L@V46`{qRQ*?H?|AXm5v?kiJ!!Xg`j8GyPl>9r{Wp)`EAJW#fVd`TxDieSnrCEg1MB&jL6ROKKqwC&pWCF%a5buK0e$pQMtni&*h8^_atP|xaF+<i3ml!<qQb_h499vB9SiMaY>bzPX)ZARL)GO!b5?D?xP+BqpWb$n92mkZvbu4Zw|Bp_?5$DR|wH%8ek4iB_R$<R_kYXN<l`9rU5#T5ZIGVBnu*PHv13qzDS-!6l78C_Dk4;Ua5x@g8rtOj8qfwR8w$<IRb}uT8C(Kxd4OJEO~$#xw2|%D{TrB<-05?GSmmcN_dR1_S7qp$J6&sp=k3sW)TGD#yU7&FkH%kY;|e~r2wPE=Io<;JKdjz$|EYgSUbiF$uGp8yCjzBVHNq#b<l;-D!)fWSxfXE)B*)(_#EXe71y9WdK#|4N?q+*^jW4n12|BV>r84H_4-SC0F0PN=c2I2qZhljc`$&T<U0Jd0EQaue)`=`fp*0*w6ITTrKhNgUbFWSJ1JM^6badXG07p9^`cpk9ip?_IB|8-fF|HBt7Aa^Nq`f-2;(g_z`S$)O70|t+0q;b>XO6-IOl1Hv1k}|SPxqb)mrtOQefrx!APsF$D6ppNII_K7-H(~GM;vRfd9?cl9txnr5Y_P4FfiZRY_`y#)K^MjNk4Ipr$ZJS_S+y9(33q!kx|f&1Z6Jg>-vlwaay*CbZ)@iF#UX)OuyA!?a7|ps=lYGAK6O$$}7eI@V*%l0RyOju77(?__WEm9Dp3i6A`O8j&C3qhG}#Qse+XwdaTdb<zS5^>N+>hr=uQj7*1<`gsJZgSW2xS`fvHOy5)kS>j|Kb01(5qgFVWV4Y6u=X(9rZD6GyF1HpqW|i?$oIg>p_oj8O3Eu@f!X7C`)NYtR&Gy+3a#_nClc|x;IG;FpvO^_4B`|G5=?GI{;4X^RC6Np(k>Os$ro&m2ULZuZZhtP>|J#1_9+BB=!x@gE(L|U)m5XWrnjeWxS`>{XT66T25n56w3JD4Y?nlxNmDB^@Wl-Ao-@{-1_-~dE6K)fn8N<|4zyt{M5ddoxga|O2On9>5{q#u}6-7Bb4O#U21Ouy_GP+zxbv9ZW)etcjjJh|G*?w614Q7ZNaHG{U8MHKL$ZpH*g_?PP;-fj^&jpX@$BJA6(=_G}0UX@ODFXg&R!4=39fwv&A5nV$_S6VVndg*I#uWM5xzjXIe7Eu1^2Q)_pn}E&8j&5c6@n$e<$)B~PRI2;!(tJXthLUF;tadhOumxEz*C6+0V}c=j256<WfxKGx@Ot%9*yaC`SBsJCP@L0jvyi>Sp|`c3W3Ol!*r0s!ae@sh%~o%m3CsEU(gI2c&>z!=FJO3T<1mS@mB<eP&0a}9u}fdxmj(_1%{9$y~U<@#IY^)=ASQ83%>c|R4E&PyN`03O3aVf&qMejWKE=H2b^mplFQF;%ozb99WLvGMO-%{&JIHeCPv(NTzvpf73A&mJo&QjUsOSgln3Y1kc!L^VoL8CKwP-8122I+Sq@!PG%uJk`S!kZ38(R#*rN{HehWbwfT^1HcPSpkt`>FY2|q+(YTZ9zRh|~CD-G>XqM{xj^-Jy5$&f^JFKjh*Yp;#U%vcu&ygIHV<riKLhX#ZnD@l?qJuJ^w4lssmR>7mpUHO$Xx1Zs>__~3Zn^An1lOwnEtEXU<@n|KiJ-)+IbgQ`~xcpKFd=KL)i?=kyViJY)*Yd+8*i(F_*n`i#^c}q{CwrJziU|EblfkW@%<N;)i1NS^`{h5|tq=t-Pk{hc(Kb)?v*qBio4`E^7@LpiaICOcUYb<?XhDV`i2^b)^M1Muxyrp1LWP~KtYWEH5M<9Oq+I>UBXCiVj`A$riTF~%veaUAUjWDq0oI^Crg9G*l`f^TlUGbYrnhJY!a9E$TJXO_qJAQzSrTU$xc7SrS}gZ%!xB1zmcl!tlCAx1jce{!EU~g+Yw#~9pg{|cC`4#956w{*EzMwNH%sN5qzlwC9YB8ZygQ7fe@(ul*JZ>q$wRmVWHgM;OHJO3LQwNARJRPKDY$CY<MaseRgC|+C!h~pA^U3u48IW!y|emWEOar<VCZ>j48ACZ%PbY8xnW|pJOsdtqY0bU|4e2~sWMF!crG;M=>^u8vq$z>S2)R+!C=vI!^09mfCsaI1Jf%YAjsA7iXN%joiI5pNA3iAtOh<92)7{vmYAI~+5mDvZ5nwqM#aT>v^qX|1zDy!*ZWJd3r)nqdBl}>%t;(<2-9ajG?NBbKQacYrY$2DeBGQ!*M#8H#impa1h$td2Q5fx@c^}%322$K97zb8b4#{OZ>wWxS%xy~xHt9^wHi1v^+M|`Ys!Gp@j72}RkKhaV43VTc>_;FrwY%rS+riBhM@B3g=!||-XS%Jh>KhT`iu~Vsl~J?TA}nRQLXV9dL=x}|32&^@t^%|@dLnL24eX?p8AqoQDLIqiLS?kcm!)EgiI?A(NIwsB}^G$3u~N-Dzs_Wsvgk#pdZ}sgA`%$K678yJ9}5@q1m}Jm@KC>El-3S77W&Ih}EOwNdN`L0SgGqgveSyE<BgsnWg8Fa(@etDvoj;JxxM2%Wz2gYoNXkVz&-dayM+_9j1xGa$rm9wKA9*4>1xVTlLL94aOn$1pJ`st_%pQQ_o_-{Z3xYQzP9DZ!Y)W9nFD`ef!!<;7Z)~*$~v0(Id=IqETl=OUXm%4_E|ZqJS_a%=)S61`KNrugGS_U;hG+;4<xM62uOZ3dtwsqJ<)O;b;3QzirU{Bjs?dZG+RtxDzYMdp-Tw%qc}V*Z9j(u3^u?@0YJSmYK1e3YcQ^j2eQEw%A2>isHy1Um}TDz$bVswC6J@v~~zHGz>bfs`n3elJ$LewLoW(^fJRYo?Z$aTeo%Hb>~uM8X~KD<J9Kh#0mlTA4<X-jslx62A4DxTTyZeo|%r0eQrOLH+No2rDfpG1qVy8359xHePv2dd<?lDG{D;cUx%>lVb*$HDCZh!Osvamz?I`WVQ9WPvxhjGN?jJWOuNC@!HNERrri3dOR)z?G{$t9e-sFeM354>m<yro&+m9A1$g(qn*{i5v{qr8dM2i84+36&tfe-D&6MUoZ!eUl06N2+j|6xfTQ2!YdR%6VjSx~&XEgj>gS$y0@@*M#g-KEZC4r2deS1Webjgr6!r7Q!Nq$<bovFnnzE3e#jisponbgo%M-0a0HZoyX_>;|(Hw(ykQEKhdnP^SID27RBw3h7BTC&P6$0&^Ol*RT=N#ce33{BRlkEkXTsC(bB9Hp=>*Jy7<iMj&7OQ0wNX+FFf=s`=4_0O5bZh>#$thNu^;s67J!jAOtsjvwxo?r=ZIMYdxbHTvkrI8h-oqt*z>y*pB0?cZ2+}r;>&KSJV22%g=O&qEq<N{vt3yZ&D88YNF9AlD8G<I%10z!riJIAKtE)Dt_&=O;cX`eDl(;nqMVC7%gl`7>K3V7r%h4(buihK{vPW_Zb8p9W8#a6|v8@~l~o)0k!eVlN|%gdBq5@WWfTolt8mx*sB2>sw?6+3|<Z~Tx)=%p+Sy*AvKW|{V57-9`Y$RO%~xXsy!_;ozkGvEax!UeQnTK4Utep&W>4%PI2kZ9WURoj)XcA{u<yj<RKOEkPwDPJKKu?X$4a!N$3qqa%{9}7W>r1~7|eoT$SDfYpNFa)1VJ>l3{z)V-LV#KC;M20)4<xoHh5s~=1NvAGSqrp?bC}_Ay{&IS@yQ4v#4Z_H_<6QpTl`G%(BEXx}Yu~t&gvZR6+~X!fon%TS{W)Zk++|3l`{mu`;VvOts%98i;@SzX<Al}eqj81UORlMiBHy{<7A5Km;5j{By_G5JdU`NDz+cBF@<9Jy!h%znwF!dK7I;c~i6PSx=YWY%;-`T{f#NIO)}(qC+@FoAp80)&dfuEw5~Mm6$|h)f#Jv5=e0<6}ecg-?T3Gr?za7QQ+q`pWcGN&AQ6v%T8>I#wx|c~+8k((YYI$6+|AN~^Up<ZG!OXhHWc77*K+-Mr)HXNqrdYKYWeE1!kj*Pmw{2vsRu&vVP_h#RkEmggyMb@jK`OH?_{!bIn}S{XRD{V#2CSKpupKxt9o)iK%b30UY4l`Bg}CTkhEV?=QhL$!rkn?d;2mZ$-BGJ`eQ2f2*+|yPg+SOwc0o44nYb=Uok2Ci%3$b{o7D4+_5t<^i$fd~XhS}{O~wTGj2CedtDeKDN$BgaB6%bhNHZN$d_XDkbhUpy0TSIQh7mjh{_?r)>N-mfj+#KPebYw3sd@+^9%U*cPc5T%dq5a~S9{y+i>xmxiMu=|v?hQM>B!Hvp=_#`lgyF53UR5Hw?|qMHhI{~u2ny@my|-SZK?>0grXoncYRKnYdi6n`$)n=6|$0wwI3zZ(d~Z^n;P&-W=3M=OJ;GRQ!kk<)XD_UbdMKDx>>?DtDr*hi;gG%&Lyjk(WwJ?&f0mhQkTRpn86g+Ny>zOqtxQhnPb@~$H6N&N@NhvP;Tnpm?Tz|*F12XIUCFkww?)-hfI4M2xY@3_r;+<0M*#bqBtx{?cBCWMS|k_-k?OGDYQWM{G)T-ejqq!#XmWu2~@*V9-QEs%vC?YOQ$YgF15$)TTGu7J2fYqK*?Y6I3V_3O@z&v={&cDie*qMa07NmY0?OSV1~>gf6Lz8Vi^43Fb1sbzi@m%jXB<Abxj>m%F!^^vl?Q%GNb|^On^W7`)U)F+qZp(Q<xsf(EFD_b$pUa)dZF_NPJ<<Bk4_4pp$t+1r1&AsvDUoiLxdGDt(TVXf(u=K86y`$123B&lz2$aA8x4jk$g3wpDUn$}s`G%kQy|t6Dk+EH}ZeWtzdGEY5?A-f&wVyH!HNBqnP_Fb?V&a9Ge6NM$0&jj#q0-a2t$mGgH1nWip#fID;Cl?RSJaTwcGj<!o&K@uNTx@?3X9zRYHS)6~x9I_|-xKz64i?myz$sH1qCY<m)<ab!G=W62?qZ0h>cplAse7VQfO*sVDwYfhGkM-yTSwsO!YFudd-&oM3BK4}&f^0No=n_owi*U2pD{*h6zku{yF_|g@y#0s7nmpuY_avP`)^W9PA#{HDD(My&H&XYVZa4XZ<{uW2fQqZNE>&)E{FO){56?cdZ|WxR8pJ2pHSw04!NOk~MEon&zdF{gImrZDx*o=jsmYKrX@t<<jtpdh-VP^gg491Wgt&Li@-F`wdM?t_fxsz;k5X}tFAzNvU+7d1!;BY$YM&B&95@nqP8R2Bt~*SusL2qNke#_TGiU`aIC0Iuuj2cRv6elht+tNS1R@Y=WIYPL!y1RW#fe_@+Ax%QavcGP%sOWUm}K!haC^gF3F-7?+rn*>`gg^PwoTZ7q^h=p?qg8NbM(v;d_@-7!EuB*JeGZ6UO|Tz-Y64ryR-(dAV<s~1JxM3H2CC?6y)Z8e1exNz@Vw}{W9R_EjeM29tRrN>FfY1u#z1gF>B+A%LbovshsWlU|^k_hlI!1IlL&b??x^p0Rs|DESdvY$l@Uq&B7FvoGcO$kdHE?b<6`^042*{Zw_5GR^$9JCw38fu#W3!>&$En<0iHOPp7}{l$_`szFzQnVypuPK1gU;j+_?^-F&%Zld7?#LzouTaHsRG<}xA46y!TZfLK~dU@bE&^Cv7K_rhDqx#awj6mOotITlceQc#V8$vn<q5zHG1Vmm=mGeT6<&@Ej>Me&G3&_X_2@{SnpX~zw0k*XR-fJeJGa5_8-7$utUeHE(+UJT+w=wAc-gYX&W;i6^4P5HZXhIhuIz@qmUEf`bZDnKFO(TP8O!CgW)p{-YXZOE=o3G~n0%#c#y?i1x1HBWr9>rx9b<%^Xm%z{r8`thsKaL%k>&aDA%Wii*cVp4l7oYMS?9M+HNtG!nN+a7EzDbdAVid>(HaYilTH^y@)EkFx^HfCs)6$ed=HRmEA$+eX4uHIX>?cu2cBFN7fQ^4v6H>|$wx0Z7TU=X-{85Bb-6lhNO(G=4ZYW$uYFGMk$Dk%S81pwa-kfL2>;ghe&jX?)hPI1d?WZJ&6K_qcrRX58op_s_eFP7hgiy^stfl~Bw@4PR>*wcf#SM~^OLcz!)d&+OpYXqbp)6FLx{S*mD?2gq5967ZvCSm|nlc(Eb$+|&%1Kxs&ghh|9s~%T?M`u(;MO=HHu8V6Jgh0a{u+Ta|K!;|y;Q%6|VSUPjp-0t-T(EY{a&avWCC9GR&Vr7&@6?OxsCdQ#x{{XS7P47*9HDz%vz5<lX-vVmZiNToknA*bi4c>AR8XhQv4h2q^=??vqpX{lERFF=eAjs{HI#l(?6#I=Zc}F`lih<2pME=GX%bbJn$&4%y=5;p!4F%rw6uE40pw5_=WWFS`?P|TM1>O@Eb70+NFvq^KJk}Xim#QEeSVZ=&=M+AsxeC7fk@&d01dDbp(e;l+{L83m^LXNOSp=VlgU%HTt5K1W)P)3!v$B|Ce`8w10yvDw?AR|b`O$tJsVx*%xuin@Ot`a6Sd*Ggw>~3$%g5MXHzryn&^UlS8*Q&1K+2?fWTY4m88P77tFdrMnYaW$TUV|^iT&v29ieo@l*7b$9kZsMcMfu%L?6x(}n%qgLS^|d6k8Txfs3YuzRC!mc<ib6m?l?2QL_7=fj+E0jvssE;jzaQdCG1rY97mR<whIHMbK%yh?PhBJD++y+@8Lja5hvAW9Q-taa|f>|}(rvJ*7k#Pcp{PmO47bY#H6aEXV5UaF{cLAQ6_Zbn$52?!u)FF!^2x_8smD}U2L(L39udE?pU;xG*7>NB6I6r^9_OI%vdUF96Ch+E~ES%A8)=qf5*?()HPh{rU+)cvAQ1oU`FL5{Olo6z-rDwCUTD^E()$Xf;&grOoi#ZX`2{=HK4rlpnk%)(U+PPX>)51j$$$G`}jwObpTKI&GUmDUpT)l!SF&yg%mLe3;uxY?CCh+p`5nOqi+S=ZCIgZ<J_VPZ(<9R8e{l@Pmf?%GtRp<YLM6PR?&I=QG$T50$q8$GH@4GbxImf3jcI934p%xvxq8a+Jt>8;nnL{&{AFrtSJD7Xb!-~=h*z)Rsl)r_PZ@k7azy~Li4fmAr;yXCo-4c|Kt4Q`BDqED_diJAm~OFTea;KtQgwuQLTn{zayc$lbs2%8Zff4%P0JV&a3V`=|Y*^|1H8z5Jnw8?r95x_Of*T&Kc!sS~{a!L6G%#!4D&AbL}Gv?G!C1J9<bL3XY#RPPnXv$@0NjK)S8HCSbu5Oc&#|u!_1Gq!MzEMBkAq@xobd}~D7rMw-#$12u|0sj&Xu`a@)1!o^VuB!>d#D#4J`<mDa@<3`6SqCOA}nhMXZ7)o?fdqwtJl04Yfn(|9e0OP{y}rdue;*EKGE(^M897BXORKhui?>lz^5ZtbY6g^7H^nk(Cx0UN%<EqyxC3f!o?4dWF{++=keFatkEI**5Yk`yqrnel>(Gs**I-;7b}}Y#Zs)MHsFQB?x?%QF{ognEJEvB&_&RMPJ|gkEBw#I{jFY(=)DbHuvPd@rS7uzg+g)QjYR2zelwC8F`!&J8!yiD($@XB@4~xe=XfNnmbL5+X5C)zix1L>B_k%$G6=41&n-$McKWqh>^r~<7s9++Mw_4}SIg!VFC#*A_~qfVugE~CGXxoBZ*XnnN%hsERIq(XLpUmW9N+1~&<#L?A3uFI#wXnK6JW&w4cZpBq1z5hEVGH3Qql-A_twf{4eysuztXTwTAW4hsu<(vc2;>zj~srw6)lJ|@D(<UTmQYus<ASG)@Xg$1)iaDw!tz{k{r#TBhuzE^$tpZ{EyR$DOUJKPWv)XqvuY<Uy<a`r#uk76BDeY_6C3Ih4hqb<$TtDM@rUYm@oO*3n~y4Gg<W87<jN^&>_7zQtG_i9~^9gt1Zw+lk7-L3(Ri>+IZDKJrHR`)CK?m00ICb00213EDF_Db@yY9M=8*2(LWs0UGtoGc!DZG|FvXuE4z0}8Tq|wlS~9y000~W3<A&t_5%+D+9E&Zl;%W>{}7<kO^Z)(Jv9qbDHZx95$_qHp!vZd+2m`MB!s6!nX^}?X|<uN^MU46kI0f%WE6r5z)sy~r;J5ln7UJAN<6#NmBsStP$(VFY@k#JQdLNTF-;5&1cpe0B0V}RJsR8+GzXTm3{8{MS#@;wu}Dk}4$t*$FdHz9f(b%Erhx-!^rdT;@U2~Yw?5d&vc*WGUvs~Ne(ql4@gZw_t86W{29m(hJ@y*Ama^SBWauuC_HXbtWN$7y{AO=)X2^p3bK9@I!vjS{yf2slJGN}B5-!BJbRiOn9Hqn8(Bq5x+cGNC@G;5CEf8_K-(ziUyZ6i>H$TtRFWVAt&m(I!jJ&7R0{YzQ%Z*Dnt~XW38uSv^#tVQV_ZH{{b~Y?vr*!cmBue6Q-n|VITH$t+M&lm@;vfml{}70a?;`phdmoqAa?$^yA_D3S><apGXXqRli14)reYW5Y&d1&Tpxme*ncEphB2dE8IctYP+$+Ke-)dM8j|W16c+b{jQ5X=$#6<|?=aQiWdUVGxy4DfK{*I9y!+w6~8uDZA#=QVUz~bC{Z$Ccv{(pAv9J?1cs{g)PUQ+f4=ei-e{_h7n^-v{vnMR-?QXC4ez-<lUqv28^aeEuBU5r3UMDh>9?<@j};Hl<gIxK{UBGg$SE;82(*|GK_bMKmS&c%M!T(aoW<C;ar4Pr@mG<I$}*y=DH5F8PaKf6a7`r~GY?V6j{N}P1g`L~a<A<tfeU$U!@_`BmFf`|_-X}1@N@Pa>E`r5_DyxQlykj+YAlVaA9Yq1?@>7gz*i_?iX9SZxN&JLOo6Gbr*M|Ch1MuefDsXZ6#UQ37)=nwi*eoVpT$o&e>9b5K${sfQDJp-=UpLv^GJ5O*Dfd~~N6e2`6$Yo)C`Meq={k+AGtfPcsOJ9e0+z{B#xq}33^K<Xm$&TDBpM7`Zb-v&oANINi`S#jb#--3_19j1yyV!``FxU_VqYOpOD!PR1&mQC@aS-P&vUDf^zm<&p)N6!U%$g3&8((&}5upnb`H@A+7DXU&;V-MqyjjWi2$?11`F#To=o$++aLxOBUn@6L=olB=6>77?@O&d^gb~VZj~m_V2z_1C3AEpj&=Z$@oXk&uTgUjZAH(O?B;(e2NX+iZNR!@f<FD5yC%h=v-|GaZAmx*fHAAvxM;8}McTRD1f5z|3yY0BCN2&ery}#EVzcm6r_PjE(d%cliw?B92k#3k}hiezE#Joe^v_}Scxwlt!VlfjFnmM%r=Wb;`m2TyJ+;+F{4Z8SVx3~LN8{ISaq*LI7#seDr8+QUy>SSZmYtqEZeh`vOtaQvN)AQwtVign=x&;)y=J0p8gbVyy%LECOOm{sa-eU)e#QmpKKW*+jA<nGMK+%PY&1P$76lW&N?96heG55o<|8Hofr)gn)ujTvmg03SOd{T_8FfZMggwaV}b=-KVE0mJ=v5P2AuIDBuqJ9-yBjk0=udpDcziV#=f6Yy(bGe-;B0{~#h+J6Ul`Y-M=<6kWj4qHr%9v@QM6t1wjb-y!`rYeKwTWS<@2PYVDBYPyJU7TsF2vY4?OR2(_>rX>Gh@m7%n<F4hzNwRM{dWO0cj~EFyax0Xp2onYC$}VF#0>!{@*bAI&AIy3`(ZnJ5M|Uth_T~<U#kZAYXpWNJ!uX=PyPeO#vcNh|tOB`1{G{kca!R!Hk3E1`ZHlfQV}icCkJA>~32+xKTpp_vVM&&prBz?qYn-)kU}ty3-~_NT-e4b5Vph(38t1K!1+m`zPIF1^HzfTo0r~P(<Av3r3sweMMNJ=Me=8q&Iu04oc_l^=iaokBqy!_eB#+wqEJHnuvWhYw-`l^4WBOfiJC$oegsnG!+VZYBZD$gOjd#9_ZRNiCmB^UzG0-7}naZ1pWGes(Wm;x723yPhSRlSTd4gnJF#QsN3SvNQnw#ixIMJ^M!t{zAp}X&uUg6_WW>Hd%0D?LZts7l?+Ba-LoDUY@{l_f0%-Nu}dfMBGn`mH#CzpEL|eVY(9<74UcSa4Gj$mnuc%tz3*?-XbvL$EoB6@0>d^X9lKpaNPBNoe=Cu6f@8egOURfCSjb8oSkTMm0!h6hA}o_ZWj6CVW__;rRob-tOeQLn$<fWWlZ%9JFHhdh3<?9vzHisMMHW>s5zJ22ll&3+vFqhTC^RvvL0FEg0;&MF0&CSqo+tsMh}xkG2StI6Ov+@(Y--K#usKhZ$zy;Z848BJix*{t)CEUwZ9*XNYUO%(YI;68kmY`i%E>1keBLAO2P5Q|X7omQkjP5dIpRIx-S*ZmIZ&W*V1d}@c@&x^@2B#R;n1KN4-9rb%-C2ln01LHAeE6+0<t9bi73e2$U+)c%8W$-x)9r}_gW?s@6Gc}%+@9rXV%1KG+`;rU@sABPAb!7O%F%`^LY>w95^0+S_1HB#+(U2?-TuJphOBFl<H=);fVrT2?<uPpsB#29SEYQ$vUErDk>hPI*E0tOD7r=E4d{O(=i2QLBpoWWNQ1JKo^>a!)j{|3@Nqqd89{rc+dHe9*-N=<oY=W8$JjO&zcM*hyts+jb+2GhhP8^r^Kvcv|PVB9B2l7QzGMtf#d09%tv%|)_iz490n`ls9*dXm(|N!+|k+A9CaW^(&^a3B5D9-FmTX=*}$`#-K<qni?3cG42*Nlo8s+eb~Y1smLnsW&-p(}oQa*-*6BnFDb6~yQSo3Ega%hsY{fDs0u>ty0uuxVi;}(*wF?`B?2>0==N^$hpA!v-2<2`iKMV{8rfEMG1r-~pp~{Uxt4VBC=2De)sI1MDDip%71rr4CbUK}NPUMqnPSlfPPQ+8xrl&irI~{GM%vs&a7lKXXTjA68v^cWkG9ifEFqAt4$K9a`;hW9IG1fclQ?=DF9+1-2g>hV>hn>%%cBu(lfRHg)qaG}qZjGQwJ$lkz^zNVs>U=7u!{oUp6%G;-Z6z8D76MA6fhN5e%2FmK=OW``S0a*(9TSFT%y_CZ?zJ9~Ne$&FXibg8nsb500u+`}%39N*gMelms<6H9cF;)PSaB>^iL(|&l?9ECdc-8unz$_j!<-Zc2MlX-&Xz12v+E6)m%)02mA>4D=3q_)28$k4G&m$nW-}|<$Ff$HGEJ1`$@g+NkAqS9%lKZaTA>eD$QfrI287ulvzd)7k{%uqB=JL6o2t>Ag+nSmgC4Tcd_n1SVq+K+PZjYrjy_Q9R~ZWhB?DO)*a^Zcn5M}w2k2wrJiD_y3A&jx=j?Pk%Z}zOb1d3eYLD5V6CGHxK%AhL9ca@+00r7($ubb3z_j)_uqnA+K^QbS1zA&OXWyL8L63#Nuo4OYpIB@dAUIfPG9)l14J!fBIP5|MVx0JiiA;u)sn}*+`C|L`UjGLf!{uGctgjm03H%?KTSF3_A>5s1tlHl-M8Vs+dkAGTJDP<wH$*Z+2YI2}Wox<LnT}1}KXVEBnTVX(QqbGDer-GE-t#9TYnJj`hWR=3YD~N*t?cY<Q7)31djF5T*51u>?P8$M?)@(Qzl)%wu0=n`AZ#qY21{!lVF5VsXoDy?%M6F6_fx_l8E1oM&IBHi6acdDSpQ?3KmiO88O(<49NGD=@7wPO9GrK{2%mi3#mW0Z!_07SFei;cLE$63;0rA!5aREl|4R~Ff&!$qbNP{>w|B9<#t%0@4w@(ujb&=q|B;_;%%wNiF*1G*HU?pdp8y{u9Q0$B5x$oGV&j9UfP#rl>@IF!xAuLp*KvGz-v0F_dHIw38qr^KjvEAMi{HC$2?#(Tp|OAgBn^=4@G(Q#FuI1v=pFej_fA6h>?8`2=DZm{wh!Au5qFFaGG)hNOIY~G3;EZ&ckVfZlynlRs*G68fYLeSA<iGVxEj&#t~u{&i_U$!%G#wUD4LY}D75*rBMQw`8eV1;Www+?bjnU0pYimZ(b-=*?LwC1hlj^C-c~U-XUBg-eywe`v{uRZjwBu)Iv7Zz(|}N%g@~rUf7Dt*{K#Z96^&FRarAj$?XwcBee_^65;&F{<$2y<gPdcl31)(cS>^~RP;0Z(CPyi%bSjL6@g4;QMT{sYT4kcu;DV;wgomBFm)+@dX`69rETz%dYMXV|%y=^;ULZL*bb$pzTA<*O;cb&Q+cr$?g@TL4V45;2l*L#NP$-?Xob{jyn$6<$TGI7iN-$|Mno$5L?T2DuD7Y}VJeS$vl5uHVE|;gF2PPx4+sR~97lSZRZoJe*>%1_^(6~O)&<sQd1c6$(_O;5=tW1XSQe-UV^E?f0hXaZpE>-#fn;A`T@i^8HW&n+*8NU}C2CDl2Yp{pena{<}i+!}yd4MJdGr?3m@@Wih{5kjG32Rn1RtT4j%jIbY2Ma~e<Ol0!sdKhgA5g%y$1?-*Xz$Z_FhE1q`Jc$&_|ekS;sdoc_J@4XgPF0%q`c(VQunhZJuCY2&)`G*wMX;X?T)M!t8>zuj{?y_Nj92m0uEbt?)7LqQyXmF9+566f*c>e=1yw&m`RnbSX>tNf}+RNix0<esjAz?Ock^~IwD=$X?O|H)ZlqkLK}VLc6KPKWaB;0+`lB7)h=r~MdmO5w!??I_|OG?JtCNvM&`INv>IjvL8aepKxy!zN@YHeakHcj%?LqkPI5h~2OrMRyLw<$pHrCmu-*@CbQ+gOA%{W~%i*as^zN8ZCeLT7;m~m41q{qKXioPQ6pCt=C{V+wmXR7bG%Q@Av;2^NBnqZ}5Sxb*i6ClqyeurD*&8L5nq$R^H=1ZI@<XG~B;6-Ho0v|Mf}*)mohhzeQ>QX%CRGKg=Ss6trLtBt-BzTQVZkaH%5EkzD^Dhq$*k=(a2g(qG-Kj)8ZIhANi`ubJZtB)S;cCd#?c8a#jrU$6zbvP(N%p|7ASfU5K)_|0$QzDJfBP^lX)(7n<op*1s;2Ba#F*g|FMxeK@%tqlqVxj)v(z(TlXqe8(WRK2OkYfpE(|@_>PUP%evtj5~H-p2TV17)Lbo;asSZAAZa#WJ2lk%d(JDe=RodoI`5B$)zy%3dRwKn)|#6vJ~|Z@n@5ECX)=R;aa3!#qKk^1_$r+iX39(}PLo6CX*A2nBs3wDRLy2UGx+Fmqz2Y#JP-{U4Tf$1*oiVzDjO@u4b5jM2La%vKH7ai&-464CL!gHwQKhFCkzh*&wS>B25=!bNFnl(2a!^N7dS#+kj=KibFrEU)&U9Rwj05^{)-OBg7K8T6@&micp4kaL{=P&|Cl6050We#<k|*XlaHP#0>k`u2sE>)0kPJogtr++<A5HcFaRJPkxAs?cr+T$13eP=l);Eo%g+SJv06MT1!WA)NQ0081qNV11ONm903djhEf70rh^N<THG}Z)c9bOQRIM(vWA2Ivr$MdCQm-0}VZWcpcEV&ehCCS=B71U=P2;P)Fmg=8!5)ZIPmQ1!4VR`7<ru76N0Bul#S}hLQGl=8%oA4t!+nv&_;vTXT(0&*73}`PtXE<zQ<kzrnDS{vkrSO~-^N!uU2##`wC)(;KIm^)HU`t8Bqq2n)+kDriEBYfkfMI%2U3cMsZW)l(Xj~?KMceh2-AGSp#-r`M_L4NGF35g51Qebbd$K1C*`YDCP*d<PLBRvj8I~|n6_b!>#xLfbpNPZ;hK6-O<~a13}i3X6~Enes{?&1!@ez`%SLB}WcNMAo#m6Nb4l?#T`N5-aEi+jXrgo@3pNX^ZdfbbE#kX!n~NI_=Jm)&z!g+&O$D=Ri(7S523ox{2MM$r7g&^j)c>LMjx>Cb99)IPjpD~b$r=hVz~_agxPV0nc1Aqy!#PJKO4V%_0P2xAKk<9)+NaJ1!Ol`i$CcINP|R5f;U88#Q5<fd6yiJy?Ntv_DGDtxp2;1LfN@9-FFV2lR{Pm|8a=F#;&fU?6U@}9RMUkK#whpWcUEFKk&%WT<p$R?+*om?OdPtVa}Iv%?y()%M_JE8AQ^YeZ20}W7}6xRcH_$(%wcvB$bws$Nd?)T7Dz$n>U<n4s47o8GRsXW&jq{@IO~cZce%L$rfIJmbny+9t{h?}!0pj%3{)a;hJZ>lBWE^Y8(N!L2SW$BOp4&yOU=}_#_4JVbH|MDeb-i-<KHp;=uw0(E_Iy7U{c3rB$BtY#AvnK*^ZFU?X1s!f?g#=8s$5+w)k;^bued~BNV&__jkMv|JK03AeZP9Q+Bbcmm)jt4TdZ~hUc!olub9Cqz{W;96Et;zluCX{w71W@t9T*y&cg4?;Ms>pdG>9H2G1O#A*PAtl0=}Me>EJZ^5KYHp)}W$`=FUbsiDNF>nw1{3Te%=;yd_>O4S~5Z77#WM}ZHgQcq?uQ>-$RWh#fk%Pjwwes9`0G`WpJ03e<I}d@?PuZx+XpHhKAzn7A%)bZ=mt&#n9M9dx4#t&CcWfk*zGe}I<K1*=N9{B{i)gzg7`XJDW`OeE-T;d_S18Y_O(|VkBH^X?*;)V27w<EzQPg>sw1J&=Ze8-Y>Ec}XXTd+6rr3g;`&WRj(Gb9jn;dtL&O#rlpo+b{l~%ceimlaQxQEr^+}1}`e5=72tbuloXj(jzu-`Wj2TQrKARp9d;N`jyowd2t==d7^x^Rk*?=oJ?+5pH6QhuoXfvVnfWy@|b6GN~MA1o|2;eLIJL7E4Zv<<u3yb<bTi7Jci9QpWyxcq=q3p6Dfs*vo4t(y+u5v|DBlnE9^A8NRzi-L8r_Y88pC4@1Cmh@>5rx`c`)LPm-v2@`48yd=jqOLg4>%hc8GmBQbl%<DQ0*6!ykG}4p-%rQM#LWVv>>E;gl5-~A>{fBJsKn8sdLvJc3sKCL1BkH=3>{<v0?(x5&{JP=k+i<zPZwZNgx2Z332o6Mh1u4~7)`VA6z`Yx?PS=7{erUPR<Ri(Or$<qUB5-bCPsj|qpLuLlmYD6m8Jc4t2{f1v^6l%o5yLe0GcLu>P0{kLuL?$rT86F9+fsqzX$`Z2%m;&uILP;a{5~y42nZ|yC+)8(qit?bG1(4QMB|RyzZTcq;TPw`mh-hkrh_BV(l9yvSg_Lppw(XKnPGd5jS`NE)xPolO>I?rfTpLw(E%1CK6?Y+nP5ry=l#Z3PtSR5H^n_37gp)w&$&h5qrc84{{e)!O*#~9m&59w@`c>vO;_=8hI3q$+CTp|F7U{D8wb-!e=s?o`LCjp0j3JCskEfU@I{%%>kf@NwQe#wg9ot^RzV=&cy|AouzQREL?{5wO(vEa+OyY=U$%Gr38{zT_M?cDO>j$o~pX}(#1M$avt}7BxG3{%>Ce{E5;xc3i@_vCuCDyWS$X{dygy4fV69B5#bsght8yTPu5#%8m|pc*Aw5J+D<m-Te-}y4I+o2L?)-wU7mTOV;d+T!6q0I((bfAF0*o#2%m%uX1jpkF4O<8smSpx&(<1=pFAKG1ub99j8hd#WFX@c7Ei-AzyaBOkjf&Op0Bc@5hEZe2f&0E2R5sRH9@47pkD_9$r3f52hyPWK@KU8RpX_kWj;xR6?)YB>q!!+uYz#^Rs_~i53+*#zdm~dj}BwDUfVAV{XA-!J=d|)g(-G@6|sKg-yE8IVNYl=2}?6Q`Q<z91ifrc#0d96@)u#vhvg+1;?Yt2RBjao&@GBb6}Hz+-ErtDsPox@0%fi9oxCHrEb351X7;^A&+N0XqQjB<Eij6S?k(kLD&853PCZ`N{CdX%cA|32{?8O-GcGal572T=Bqk@=fEg2nK`ZJ_^-nfOY@|r&riN7C=TnFuStvw~HnyfLs+-u{#pMADdCR(40N!+!H@dFoV$(+NYX}hPimE?(D`jF~df;Kc+<~fOm;&m<vH{M?cP<Y+YTWKFMhp7z{lX`q`o{{W?diEEZPfy|H0_YA$k>=o%%(bKx*0MGxJMupP=h!jp-x9oLb%dM!3XtGU4l>UNycjLKp+{2;w_0*+EL^Q#?2x4nL6g*f(`ZCmpK?>M1zb+YjIIS@aLXbdFn4@0J5MGIrs?@RwfU<CW$(bUDPn%jw<x#DUQAQhZA8))G0?YMbTcc%^QpZ3u57opHZx~WdtY`-LT|;EQEO=luu-E@N=JrKb=$jiYO$}zTj2tmvf&XXoTBBNQUQM>R)-OUGnB3Zwc}jHc;6%`3Soa(G%K1qlY_f!Yu!T`)Q3ymp=qs-8M;v6h70^K~>Qsdmg3$LJ;0AZYLlxMUi*zEb=&Z2$Y37zmF(4rm$N!YaLURI4`h(>=DfU^sCfB=+i;pbx4;A_ZOSGLRk%|VwW_zN8!zE`pL2c@lccHt{KYTFp07~23gk5%Pr}s)*iFj2YbaN%FyZp{OEkUxYHzp0eYtx^?u7^%6uz5vgb6EbBh?#wSCV3nbOszkijDTiLdlGX{=-*aPfgN@WO<849OOvB9CX(7~shAj967}8|D+8>_@Szw+pQ>Lg1}8emk(oAN}5<$}{0alJw$<a*u>CuurGK^_mIi#xW*GFHXP`A{1fVAQfIsLGF+{`EgN~LVTLGW@rGOxCAH9aiisr549O9ka7(nKpM<N%HwEEg&+zr0*1d;9?O*H)yjfX^@&erEJ4f!P<%4M58KIl=DDm+hLQW@j3Q<T)*{^190-eStpl;Ev$&)N5bm!{z9{adUOV=I$I*FJrZ-ZQLN?>StyM>_D1Udjqq0Hic$|wzmfXliw3@g+;bq+x7?_aFUMP5h#Rve7V)`+j>DWfbTIi6HrzugQ)c$Zd7UY1ztEXE@m1XxL);Kc<CiVM%Nd~NNR#?{pR1o)|OG~-oVU3rx+%zuvY3wY@7AfW*g%w7zBI{WOYgh-r6V2>2JLEY@IPiuwX=#;BxEV)7vup{jxHgl-*QY2MIzvi-Tcuv*8S7F|ti_hYlUT6~Nz%I*wM=TsMJdkK^G6FROIBu)Ho5onwa!}12{e>p&2LF#<@?S!J?GW#u%6qrb320BQ3`Jb6*Vw}-Uz0Hn}e`zhg=b!3y{Ab=zz1cmxG%#g8W%MJtmDcx<oP$In5a`VmJarZ6>k;7sDsgu=_L3Cq*zll%koLS3Q{J#=%myZhj7yYXBjTN1HKgsu-;`Hk@Yvi2}KGqw1AL?})gxl2N|y=}GzM%v-0uEAZIHM|NH&0yui8NIukBCpbU9MBK{nseKbO3WS(%A<4jaKeATzR(!yeBIba94v(RF;+f!Xj&3oD|J-WlSfo#_wFs?SAB%+5EX(+4Vmpa@gu`-<Xn-L%vqj!aHc#xBLiqQXGU~VUGSFV$+(~vkXH?#xK~y3nKNsz(Q<um2qdLMbLKGWeyfW6r*FR9ogQlM>JCbBYsbh#R#;L<b-O8u%Dq`%3Le1nu-~O9K5>=nX6^J$LIJp=*u%ltb(|~R%etIrh=sodaFX=wev^>u#vidIy27>HpX=xVN(Q&cFM71-Z@!7JnW&5r;I;wO8{6Kd{6(9{ly1%0(chHg8SBG6rvoAlxRb17KBg;udNB(n<G>p{53vC2m>vD7XZK|IME-s&tTF5l%=vn=)!+y!~i&bC86xNQgGjeQgA68hrhBurKpj0pJ{Db-Q*i6YEaN(8n+cTG%E}@l!er`IXN#qBWD>aFGY4zU=E$b`T-WikBMN6tMv-fscwn$-2+{<~CdoS03y(!|<LDt88zj1dTs3%N*U&8H+$_rL8{xiqA?K5z@u2juvWOFZ>#6$B{G9=~HSbK6N{)L-Ru_cPxnQ{f1k>gignNk}b4*s8XW|V%8gHsmP37@=U7vVEhY6kR%3Q&KznJRN>T&Z#Y4|E{iMQKMk;TFI9aAG%oXz<w-F*+>2NLutLFAJ{`m`Sx_f2Z1tz&TlUzdaRKoYXrhXUSh#e@QmHaclj&?{XS2(z`lAXs?WJ$k|%!mRF?fg;QLJLIpcZo%@MtnG(<>j|Ln!Sl(&50K_;t6P7D^SM{=d)Dp3_WM)bllnhL|BKHm^*DY0;KSCOVu8!4~s-G?A;_e@pN(fx@jFTCHoo1om(SSNyc5Ds5eG#UQ+EIEzt`|gF<OoyyY8=`_lHGK0W_R(BmrRjG??!r15>QvOHIW|?cExp_=K_vRd3^_m@Wme73s%nme9Sh|W)c~9CXC=it)4fzRYnD~WkZ?4Ov7d}x@3<rwv^EZD-GE+03vs{XlZ1EsC+Ec^4N#usC^L=tRutaov99FAU*uR5Da=$nwR5fBeT}3ZplI$v7GDE%03|iLNiZbvRUYo!H^=(mje6lph@zn57o=+uuoAF3<B!4vc*rqYo5YW64nBzH?JC?zpw*6P5PbJGgz2#HaOET5Du`8REr!>qLsgp*8=nh)H5)6{1hFPV|p_TZRQA!OkSpnltnl*-oWl}ebTW-H91wl)B_zd&H+KAngqzIju?>?5C#haX!egzUcu+%s2tVn@sYvYqI`)k4y&8z%^r`G7yE=0<{?h@G<VU&EIBKErON)a()cH=ON+ZBf+Wjk1_cB9@ge&er{Z)&(h&bPNXQJG9NyYX)x4q5%9HR+5RE@KHrXXfd~UR!fGaCN2GUj7KGSVG{%tSlM=nmpyrJo=Ke18kBCG{Kd%Db%ct-)}knQ}h_IBA!(@TxZwGutW^k3mSpT8#fu^G+2v`FmNpU*r&H9l%>cB&^b+-G3J7#VSxT^el9RaLuYse~z@ol+axM{TV?O0`*NN_|!)<?I|%Nsi(YCy{E6S&gblsQ+X=>x^rQi1LG5_AyjXZ0CH~Zn9ZGm{dCGXjytY|BJO#^b77Pn~Hl==MOE#@gdoht{9hVYjr*7TW1FKXUQkR(qWsJ5qE_wJso}EO`HoTVGI`16;jzGQI22|BoPxJqR~)1D}nj3FqTBi?=w@x;q=tBR~u1d`)fc=>j{+>k3L5124Z5yH^CtefE-Zmh@8szm4eI>II)Av3~A<VGMss6DH|?s@gjnt*igN#;QJa{46rGVDp{I3^<xe@um)LRW9}VL5^T8?6<fm*WX~K!J-WbX^sb#S)k`(F1B4%iB<DiWQub5W{(IYl^{b$?3HBXEWPoV;lWLNe<di@hBe6;IdOFL9pB^O+Q)drxwUz1hQC*{@KKQl3aJJ4vs_Y6+P1ZnXj(z^i3HJVz6FE3UC?`o&7vkiLA$7FVx*RTNLCn+$*p?rbnt$FodoJuggSTR6dVX%1OUJfifwElHDS4$Lb1--klrk{jt^MlV`@p=;oL};VY%B;3|N23BIi_e5gtSKEV%4kM;jAr8l;ri$%}u!A;MyNK$nu;M<-%pShw4scQXidNymNDlocMnDvK~lYo5>`qJ0~NZDlDv^!K#OStWIp=ZZ?6u3XN8x4*BaV5!#YS4B~(NTXZRExEK}v6>B3EsVlX)Irt}40H9P$4Qtfw;AC?d(1P_^K*l_1)hUhsXeQgdlU(4T*9WAZP{8zoiJ&mgR~|>p;Ln^mgCQSicj+${lLLN1*~q)IB+n_%hk&Qf7w)#Nl}yEeyiJQv0AmNIqr3W}k|_05$chULfw%G1-OPa6h6le(U;yEWx@1_kFOX`RW1e5<<pFyP`kfX0DHb-XfC_`Etn1QNj&A2+RTL~5R_gg?uoeaM#de&qun1Q5S7SkQNZ>mx=Zb|wZgwx^IyBde=eS_Dx;N5VUhcl6`72`U0CoosMu#faO+>c;AK9!b&W++jaFwzAButZ`PJEdgRaQzsD5;PY9$UO3w<XT?DAh;0G>4k>xDI2D3Nv!o$)9R85X%zK&Nc{3n#i&_-jasN1=@LMhE4L2^v?av*UOG?lDaehlC0rR$x(8&g`S#qoca}k*{)-h<(AvlLRO`)**BR>2C_3Th<_$#*a%xo+*3y8xWf(p#>$Gg``+lky7U%xY5mK-t;J0@Dx+)NRPmfCe<!5h<5!S8pusFjfLo)aPN+5R9>DUy7Y7s)^^6SYG#b)pcozA`X?B=xk~hJplnD_;W}>Jv^>`j)`u5U<wJ6hgkY)Rxf3uz|wNVV>uG{ZFox;Kp?W1^BZ-0Nq)DAd-Pv8sLq}>hM++d~4U0Vnsm7B3;ojKZLJ3ye%W$yS{?5ASKk1TCbjM@{zZvn_>gEkOCqlgGaS#8T7yVHUki!R3nV%kM%XIaGH1l-m`Xs`S46C^O!m|n^nKaCB`IdHM&pJ#qSLPKGr!<WTF9W4`ZSj`Y_@i}^WJ47QN^s4dlM{J*$5G!C;`Kt`VZHK@L)EbBa{fGUGs1pd?KPfke8V)S~!$R`ja<mf?Gn4pqLb&T4e^(IBr1hi77stzu&U077wM57UTQ<@DYW4lAX+@y92eueE9*DH0%|>Hn4U#A>hL0ha3Fax_-SF+j8kIuWly;;kp7!d9l8KDmNx0dRn0@IfT*dEj4Utav7xvNTpq~FGM`H5fm#S)?`$*<N=NqDcpzY-3PUgs<zTQHv6srFugv|}pf*lI>2ysKu2iJKDcT~mLpkCUOjxJm-Zf1nBK`=f1?uifl1tI-D8vR7(#pS;{S{-mkJ8bP+Zs`L@CZkSNMGtekjkrg%XoQris8e4z!w9&wqI?NG12$kh`xyIL9jN^r@}z9EX%naybp1oY^UpLsu49K>upR8J3W%*{w+DtlVTQOX4?WzTP<x!7rtWjBTg}Mr(l&}JE(9BcSab`|^Z-&w1Zu)~F5n7pkEpJ$Rv)Sz*^hN=r{vUdASu&N6+p&d(@-$3|Da#Sry~l^u;daAiUI3U#NK5o(OduAIl}>CIZrQPGLo>%mueC!0t>PB6I<r68cH~y6cnN^j<+v!!hCUoRB#K$QpUFD)@J&MXP4~{qNc{=7#Ti&l_ROm%e&&_DyDb%LQ{@5j(1J{)=U(D9}!UB(bbFba%t8rfU5bW_|JFC=WrnS5;98<6%H4rD6CDDNRtBvg9KK%n+rDKo_3@8)f)H9rGT!QDq=em!1aUql|X`WS=ax}#ao;F)XZZ&>sOIrbiY(Uvb|*jG}jBN!J22_F_he$Q~I?N0{Bf}2dst@ZoXn=q9$dAiLRiJ4#x}#9CVr~CWbj>GC!@W^CSjEQ+S9l1riiBh|--t|AKQjlZ&JyV&TgtS-=5-KO~ai);>Y|1C6VZI`I5gcf%Ao`0u@)S?t~wi&BwIC@9XCR!!72B2oDo@Phj5EAp9GZ;y87`!V7n)4JeX<*dVv8fhIa&i}25<YR7O(*r91_U{Y=SP_J1Fv|);7xAl4LeO5n7xbL0z>yJKKW)P1s?ygyM;Br8+*%CKL#Ql@Vs`dqT}~z%@)%%?!p`$24RxhQcW_msL&+a5$n$g}Nq&j7M18%goRNHadM9o$a*jw7)(>gH0mr;3xS^E6GZ;*de`B(u6kA(#!GDpN9Y3%&y()uVW}Unm&YUSH@4*Z((uIJ@v0Mqhf%F`?*$6yP_&-heBh$vRs=|Px2w&C?`K1&f@p|h3*yI~=?W|Z=&`aaL4%>MP(BD?03-Rh?>GV{wZAP!&a&dGOvltTWM8GAF7aT#ATF{LfoN|ASeMT=#<u5I1u?x8&MWHMzD7#x#*Mrm`mOqNNN|{0=z6>VXsXY82qYf=iT;k8%mZmIK*wNlA%Iff)v1pQynx4eSD4sWRr4CYam{VJ+K6D32X<$LfT~82KnKt=D2TsH4r?PBGDXdZdO7T0K2X5f80bcvFoJjYYWs$%K**G|}4{d}6PCB}}{~gh`qXLD1E19-MM{<FwRfUoM6Tl>yTSNL_bZd6<D!<Cn-G_6Usd20eT%VGTQ7WmCVBbZ|y(H!YoZqQW{SLD1E3Z<r5=VvY$-U(Ci%TCp_VB^IvJywJx>;I_evbN<d{qO?8&!VHRw|cRih)rTZ&)*HzYG>Vl4?2er)eIujnt+#Q1I4=xN>B0gr=6~iyg;VXCZ8c|D?^Z4a2xyOhN&`;>e{Q3BnwlKR?4Wh0JZX?Vr=|X^mTbRBtPeGg!%jI0nS=1vhydsXXQb-<N6(kc9$>?64YNwPCtMKEsCvR6b-lx3J2Dz0Srf?_GG(xan1^jekw>rPY;pp{fcPui3Wjgo3F`S3Cl?UG$1|2O7j)Dz3@sh?R;D@lWft^~1?DW1%VqDfGINJx)p_(bVnsAd>+Z($|xz6YF|{PD@6l<v}qC5u|{FhMkMLm<$xym&U+mpaahF-tjQl|J~v!NMiy96V;Y_xkpspBv&JaX$1z7$Mgrmnu1-cs#zgo{tz2#Ve7CaHnH*JfHyuexewaU(PzYG#WIO)7N|wPnu2mNZmK~SUQ|)AznaJZOOjo)80ei^gVXPT62I8YHjlwuz4#`ORwEttR>>}s!t8wwasu_<mxhC6UhXZPVs|V}K27GZ9I9SZg(+3|F-)jATR1iJad4wI!SYj*o947G(;SPUUy_KWIj>YF5LAl!=w3BPJ=Et}na%B?xxqmaHFd6lkz)hzc~@w*wJ0l{JP$ql2DUnmaBCevv`J^xP3|=iHqGzs+F%Zv*I-f6;&aiz4>R|9ThY%`LSw($A=8cprFbRFZsp?@z!i85)lVFI_10y_Cy25nkyii|8RVd-Ry*XM7XqllokQRIm#GAG9WYFe5rT6#Wc~Wf|4yY_z6N;Fdv7jBIf5<UkQNel=yEe85nJ>l0xWt7jLAd>t(^s%F32r7G!<I4_+i40>kd2()zCv_bY$R=*L)ZSuL;Ds5k2W=H#xmiz9FkX*3e68RHBl-j8hEsgNtuO(g(GawELm)E!pC0P492%ofe^i4W0Q6X+nH_3r>mv6<BykZ9&MY>U$sf2kr74b56#sLZDP-zpof{u%@F>!XTo~?=k52*6bYM%pO5I{F%E5+Sgp#yo$W66WCGkzkyh&6GdTj731bcWd+viF6e<|*%VE^^Yw85kp3`I#{NfyMnM5z%{&s9V6VxOX8wekY1khx3Es!6{5DjKr1pHd=5$C~%uEqr{Er7Mj`(P8JunjZQatZ<a(sF&5q)>$Y*)yj<bg>cNYdqb05;_+`+(fn4dxuTT~tWfmFsM6eHSBr+-i!2?kXc8r$I0t&F=N!`03fhCsUYcA#9MGvX%o}6GUwx^>8$;q)gl$2v0RsvXX|L`<|6o0bnynU^Y%a5R6pL5otfqc|nb&uEI5GrF#+M--xlM-7dh<5QY9QT9S*(C6YLSrkVJidF5USF@q)~_pc8J+NJvsHG^QVplGjF(kiZS7pf!ui61W5GuZNU&^~$x|HXb`6%0}Y&G^U&WMkI$1PliSKZu+<5%45n^c`D?b4iop{Lsr6&MV;}{^2q;PD!mWaWsW1qS^=2qu^%k!X78irh34>Dk6v#`*RrIR2b4SE%TaqR_2|cgpE=q%fG8z48L^eu`(O^{=p7};ENU19M-IFU19c?wACfEd5^E>1Z@e$W|lU4HuA-6nmrW(#xUZATLo3vfWc>h_02gKg5)Wnv&Rv)yB@JGjX?wMmfU_;-u}}ZJ|^Rt0|@z5qw_G-zkPYV;*8ioN22zkT*pChe$#&vNAGAi*csLo(S%8Crc>1gjDtjG@eMa@J>lBp{k1ufqQe{z8nx~K+!f80pFz?_!{WXw;Vmuu&3s*g5Iw_>u`G1TOsJ78xh~Y(1I$520Q$=u!XZO~2@Saogq=&r1yrMPj^>?oh|`0*(ceJdpMj4Tz-O(zdEf{GyK)T4j$bN_r~Q-NiYWsCQfdK02fgxkSMt1!8`&IHJ^k^cufHa~1g}nMW#06Y5tk+Zye2Lt`N$!U6eFoVaVfI6`rGSy7;(s$?H+*sPQh+A%}DY^-xfs%n$4$F=sTF?oEzMM1Q5_zg9?E5z}oUvi1ac~{U<&>WPc(d(B=^w+D8D9K!myg@grS>SaY(AeR&wp68WNG&<eZ`ry+Y0gvxBRb2zWwzCQwQ3fdvFw__*T$@J+~Uk+E$-C7eHBJ+9H2H`=?$+dW!AqSRz|3vAFR?>|s#le}C*Iv!(t@c!DWlZQczyqVs|I<|~klJky2;bR$7gENWW-QbL!St5pMV0jKgLr&GtM}jOGcLr0!dOJ@w|K+NX%t!N;AYXFiU!7w*W&Pk^>TFFOT?r*v<)0dp7v$zry)<;-XJ{zRJrU{-!qa}k6kn@`i^NOz-lg^ClNeo0gX_=Zmvb{Dm6nT5|0JxZb>^~E|${+NImFTh&)@2T>yWY9u?VTZJ${Te1LNLj;ynTDD=A^112AfjlTfY5f<~Wx)d(SZf%AjV`IWKxLkYIPu~!iI*VIZ=8@tCLt|N?WziWh#dK1Xv=%pMOM$UIU_*s|#6VQ`#`|s1La8tT3DoE<!Q?i~qveLJNrTAIFsoBN5>Pg}75IYauJNmA|D)D6@6rJ(+++w&ULdXX3Aeyb167_+8|I5U$L3(=O5Nye79#3>(WE*}tg`yf?K6=sjWr}eGUqw4^ZEuj^PZQ<Nd-*SVvC+`9+lcJ=}DzLJTr3f?7O?deDz@s<5g3z+x5<VZ4XU9JT4^7nzz>>`Ad^$O~h>+6<8260``ZOUJG#X0UFkSQ{i9;p`xWGPsKl%atEDJsakz!gd)w{pA>0oy3W|4l0TA#VEWuMk#ErCe*;X1oLJx^jwY7cSu1F9s#YHS6r_M$lH5c;ENSAnH?LcQz7AAB6%Q-s_!*DD3c!x$(6cQ9!iR0_7^~^M|D#qAda_D9VxMGAdRCx~wRw)cy&KLKmWL%TPSt5AYHd?e)eN{Xy3xAfJ(Q}%9v~-AS@f+Vb3rKIx-hzAm#6Ev7i}J6JI=+v{8r^X^Pa%ub$`lQ%WS;}X+rs!s#uJcn<^b{Ci$XoKsE0bY)is_m7<s5cfPeA3s!>bHH>_z4fs074TYFoQX~~GWU2Vh#ZX7<%?Shk2jw4DWoYXsbssYT?@3RWU+<u)GnoMiTx8sJeU@JoW+=E_sY<#-LHFSFYy-4+FLki}^U{Op^ivVK_iOTuC=e+zliCA{<4O;FOB=W&I*cwf1H2<gI*hJj5MmLju}o%D(?jeS#&lb7++Q$2gec7d2(TSGsY0hhC(xhgs?zB>@G#{0+@%KaoY7`qn0P?&hCB|&X9}7eV2GV1?#I|enJVW13$qZhK#KkU;3<<93n3Ljn|l03;jc78P^A3=LCTzp?J41*3@+~$GVoM%Z9@l;Qci*ez$8)7Ip5kCUE`)geZ!H@0$qEjohhnSquHLXB((y#nAhNb6fJDjcKsum))a-V)|+{Sk@TapdkZx9Pt}G)M4g8P4buK7jYQSB|I!&xrE!q-K>v}t7ewNYc7<@FUv0#sog3|F6UQ?}D#7B$Ayq>8(4j|uq}MR9qQEt}?*b#h#;Z~SfEUvKF+aL5QT`4Nk9j-87*mrrQTt^ur>>*8nGU@r{V@m!oQq0l*&uPBzs+N4<5+^TCXi?30rEKI2NvhYXQp+MhWABHV1Z!Aww_xq(reUR4?ee?eWapc?pQ!YiKL0+2cgt5vQW)A7c3X50n)KJ3?F<FI3XhE);$44=YNP5r1Ix_LzB^Ak??jM)WFu{jA~k$vRx4b!&Inpd(404O|6CNGw0t|LJxb~e`PStf=D7^U=upkm>4^1`{*vgL5wyX%LS+qCTz~2nHl1}a8`&U^v-L0?s%AoW>xd8xba|T3mm8NP^z3KeE1YM$mi|x^M0gf<<lX#C6{`jpDe-EuA!--L>vKo)EsHa4TN>JGqas%ZhGpi6rwUBY5bgoSHuL@vcvQanuL@{34<R47&djO?i%|oMg-}a5O6aQ9j1)gQ|jlXvkL>eqbv{T&^GznNJE1bBW%=4zgwkM(zK%b@VX6Ds;UTCE=YtNwBO(hY87>TkXJ`H*NW={K}%)+aUfIvU{+w%z|wWc-erZT4IuR1U#|BS$BHZaYx$6!u+y$>(l=v-z}^QHY&o89wSH#%u;MLL@f#7#F%Ua?PCW<%NB<uwUr!IoFq-Bep}lGNNLbF$^h;7Zd~jEm_+Tp<(;GZ23E3b!dKLa+5E9h%5EZ2P(jwdn+%!L^ASa|(hn;^->@Bv4XB>*qkn%<8=f`uv1J7v@lm-|{!09gwJ(P)X9RfnoSCP^Ne6o)_kpt<R!10A<?yGD;yrhyC|9(+C?lXO=dY%cvc=ntC(szPpW|mU-07cV#^}ar8RlRK{2SNR1j;hji+paa}`H|M<!=nu}98150WP9qkucJ>n?&XF+4bZ02%6HoP=r+lPLtyZsi*N=}Wn6oj&I@69YcLMGhKRyBtA8DQNJc~`muD>(#{GdMa%B(_F9)vClVn{KQ(7tVVAoEY2N%*a5vDdr6uRjZjgHVz!;~<;$6X+y0HV;+?aUrF1&-33(WLitk3+R*H#Q?lXYhA4c;N*g0mPjG?ldrMZyKj!@l>V=$E;P$bF}0hvmS@DGG?_wY~i5I=NtGcB`R6g_6?J8z|uXG)oT7>p^eS9ZQ2mEO+}Fa4qa9LMnXNx(W4uAG13>iXuGU@92v{2n>V-z+c4+Rh*pWqsDInBn+x*_car7LrEX!Te0)7p-F+o~6<^kYx8Y*03LVS=FU#WjbH(xr(_(cwdH2Z4Ks~=kRY2<%B%@?ukd{WL-G}wg-o|B-W6hWaVzNXQMy#_AHuK`H+$GJYjl=gt5donl7?9}e7~DSCH<;^~y#;}e;tWt)T=DDdhRg!Ap8*26pg}8Tl`}1pa6;Sx(D8~!7~*}KS?pL@d!WmY7^`ZjL5H>&gg56#%FJ$)wQv+T6BMIHY>oc%joZ%(2eP1;jDU*NMG=s;^-N+EW;tFQr;BkdAX1vyeH`ynXV-o~KjLW&Qs?X!xM4l-q%k@jlw<62CM{^gU|s~Lc*%WW_~=ljm9@2m7fk-C@z;%*bTR}8&kjf>vFFQXgD;3{10xskQ5nxPeJ)~O1{v2rg7Gb9b=&STU8V3cafz4pIt4z4+O8+?viU#0(FfgXIh_y#ws}^h4k|)RwsQi@gc`o7D0QcbKc&boZf?%APva@UExGYn6feNC>hDoEK&Z+yQCxi(xUC~efu5>f(S&jvM9&N6LdkO=!`WWQZwVoh=;&khGD@aWPJ{zP7%|yyxo9|2?IyL+TB-!*LSUn=u|_J&B&E&%226fvj0a4Sh)q;}*cuQ<nACK!YZ+J|srW&1%buX+U>~Ei%&12fbA>rr>P_f%KjRZ~oFQc$jsA0kJ~@RE`FduMF=ml>d_j!i-qZ{%gpg~%BL@4(Y?j(UZefYhD>SuN2qpd-C5gQTC)?%g{)DmCtW2mx-=k)WSQQJp2Xz>+*e*4vJF$XbdJbr!PwW+C;B9JpbyGVun#K~85ZNjZ$FM_xc`xZK6X~@A_UlZ~b&u$|+3Y3E8P-Jf<f7_2sZ09evSmTqS^G_HQ4dz-6~@5l`(it0g#>8Ay;9-z_O=EqCaAZVbQ!IENDR^L3mh6aEfx2Pmw7p_KhX@>!l$!EBzKnOW@4?+?Ucp0U5Od`!p0JYX1BZ*G9*R_(i<b^&^DS;C*ZYin5qkTKs{UWKwE?rZuOL^%oS6;ab>@}KpQC8?JE-p2)OKh-5-=cf^q3KsR3$YF;UX%l^%BD5Y_v#U5!cCmzJP;Zutg@Y_h9?kETjcMb6w|2-0U6L=U0>f`mNRI<g$*&FEx7z_O7JqS;P~XBCtvc`~7FO9rk3vpk0x`*ww)gAzC#!&VoKTwqeMRuR$Q>Z;GG6goW-n3a1*jJeHiJx|ADLQ;tMqB!+&{vXy5+SyOy4;v`{JJSLAv+)Q&$uL%FM|)^Bqc74UHAf+vB9o=uLMJ!e<%h=|UVormR9$OEJ=)NP1zs4xTEYJv1j$GBgUf|ma-xZ8|JkSnOd(UyL)RI5BI*SC8PT%8tI<ZW=S<)s+S4)qR#t*l(%S#Gk+*3g@_v}rV^n{`&Fn!nj%(MRvLXV^^f?HOx(4fO{Y**S$XAM;TDdf46jFe+XCef-Gu*VGj-f6&E7Aw<NqQx%Z%<X@3Sc61lXY3JURkVpfmPouu~~&ntrIV`#<L*zbHudOYUg?s6(?X*2-9i+`)7~LR?2&Mmt=sDFJ<cx=LnQhY9Y@%hI<N9UT`3uf(O=9JVdIRbZc}Vx7lPBct_3Qb>~1hLj<&m!=SCKjM?e5!THMf^nn5`A?2){j82kZ$uFqN5^=9M^1+?tM6E+TM!-Kp{5K21g$Xw;=88dI(Mtfr+bMOZIJT%~ehteG($R#y@oWJ&oE3J!S&7UM&9kv9d!EQx4%<#GJRLb7poA)AVz`(cf$z{d#NES4jaD?WNw#Z{Vb%&h)eQ^G0pxl)HlEh-bVxO-3|jchOq5fi0Wb<S5Vo%`Lk^&8u<2H*bZTTd@jn|$jSl+WPX40Jp$kp#N68eIVgp=eC@6u!u7}((`RxWFFyq3o)Kh#q8jIoVd&TIy&HB^D1;--~$j^fBz@`bMEOdwTZu=-htd%kjuGE=!Li^ih3SWvAR<(oN*YM-|BrqRdFEc6tCP(JQ>w}Wo1BX@F(l}PoVoNY)z4|w0myY=jgvvrmfY}C|?%%H0>OVUr5;bnAn?P8R#Ks%KM}RVjNK|2&ak^HExisJoJPT06NvYAN=br;rM^BFm6MCSsTi?U0@>pdt(rbiMAPp+o!s(wzXpCTrWQc<CUBo^oMS~Lp^(=!;^htj5&`onVi9M$>Pv~_IiZR?N^oJCEbe_T5%wFd}gVk#+?gB|~tIdK@%x0=ie|4iM*mavukH0|W`j6<x*uwvYOAvEQuLkJpODg69==@W-9=Rcqq~Du@ZAsAHYGS7^K=s0cor14FL5pDVTqtGnInGS5nsQn2%Gq~dKb@hvk!pT(uCpzR-EGbeXoFFnzF`&!uT7~2Y0H7Y0c70e<igS3eWE6*<%Jw^<cp31s*w04vJ<45C!dadBs-eSWiFeN#~pg9Qg~0QcocoR6xP4XZh2x)@jNwI@*B4ekH+=;ao^X#=O?fp-7d40k{}pd2>Lh!hC1okP67q}$6u_5$kf0%C~YWiRtKOlUW#B_cPLzY@M9=&&7`LzFkft!D8WdDM7_{{l5P)<S)l-V|58M%QqQU7YYIC5CAiR4ovqfF8ta9(0`a5XAuQUQC&6+jT_)E!9wEtVo))<@hk1ihRP&5%3wXDnH^oIczo=MNWe;xRE2mS*GuhF+QB~!>wv0?*3Mr2YQ&uGy;cPHM%1|QKF|Nilb6}BCheGX2Mv)`IY87}N648rO@m1n_{Xk+;3HwMvTm|1Kh5LM+9juGvuLlRUx;{-UVqS^Z*?N=`yg~YKDj)*mb6<6wl(q`K89gwe#vZ4-By8!4!1w4<AO->2Sh2s;afxHZj*%&y6iTXo<D9E*GoJ)u=v|)B3sCCo#4LjU5c)c!`$zKhK5F~}>i}_aj2(Bf{JpgvG?57mMXI7_*AK3x{G2^W?z)>1Z@b1XOmjqRqD#8r$aD-k7iAGm{w!kmmB#aQC*#ReaC>{=%EuhwuvRWgCkT73Bnp%)(Z2Uu4?is~-hM5G^-ai!ImhZmWb(*?8Q1bH=wcQqL#<RaZKIo@yL|U8b~p&_p}Hi)@b$I&@w6VZ)P{hYh^$L~^vi!kIcOJ6pBC+d*UqnX-Wvs(zoZ+6dS?{qswr4|oW{?gG|&zc&^e4_9sbCp2@up|R+h&l(D}BhQGDV04(bx6znBsZsiA>vcYdaR;`_7-`zqMxd_CB_5X;_C4?6N-<HOjpTY&+CNH@<<=OV>MEDAKlkpkW+&?PF2Z2kSlx)=QA08T|_scXa9TAz{`J@@~ZZxFVC0{=n#sDU&J$7EyTqc{+?Skm5xyjSh!{9)?#i9+rxQ618>gWF2U0T7zO)M%H_SsR6H%GCJ+B_n-@i|rVkO#bKFd3=S;@<r<Z^41?pfUYSygb2vlu%_<A!!$yo;4Mn@Ak-qPbWFgqEe#w8Lj-m`003d~LDt`CF8gF>U7}t!&~(F5`f-3ybQE4jrlv~RMrg2SN*IA)AUEqg$^4##-aWH!f>hNj<BFG9EA3|sA94U<7`3P{XDM8ke*!Uk3~kfsPsRU?&^urM<nRy9?Y*_*9Ea@Bndhw~0hELl&BOLKzzA7>Jh;EbH=z`SAJP>WEYgHeaMm#&5cdLyxQhVe7TqqCi-|%u)rPNjE8h_D*1qE1_qLw#N8??N`Uh(}feh9^TqSSC9lAhx7t&ohr~F7TRm?_KPQ^*c%lKwQ10B^}r#T3-a9{rzBw-NH7DjrY7*^G!$X0`?3KY{+_p~b9#CG0w_y0OCLp=ll>8-WNmj4mzbh<t*Wcj(>hK(>#(ExiywjS}HU5(X1<k`%%W3W{yK|8KZTPQih^qLw(BH%{wKm0O5)^kI;tNS1uPGHxAqQPZ%P06>f27>Dr5G`#v@jZGlQ3@>p->qCZbERhnB~n`uF@FAopSmmpTWbeI;m92y;Qt*)H&f%%?2NXJfu_Uuo`PJsn&YDewPL^C22z0TAs%BUr3X%+N1f$>0Aoy<pn=dla|`YKpNHTVDggG2RBTS1C+R$h+)Y(c&DvWy6L5XwFA*P4K~#QJW8W=b{@H}yn?+iKHLk!%G$N8x(9>f=5$eOglgl9gfQy`VeqGLEO7U585Tu{pg|Du2H<TLutx5iFw{^SdzmGWmuuj`+gPtCB#{Mzas!z0*QhoBFPRH|PyQw9M(czEUCD|gT#h4bT&Bk^+O)leu{}*Wy8#M(T1=n~AFgtRl(DD@1HETO47~d3A!lsIRo1%k|M%zf#7J)K@@+P1HVLbs!O-;#D)(G&<U?#IeHBq>FlI6~MNld^?XqTv%e>L1Qr?QaT4opOiYo(Y1QMPxpZ5~o7{|LAtpHEvT@Hba><A)LitOCIQ?)|0(1aaH>6me9TBwxRyYIe#XXHWou9fdkPXfXN8xkq&FsK_%!0&rRP@*w&Zmqg{jE172Vo_^sNMes-Y=U?Q-AL(miWk)DC+LTkgc>4cTr@f(PNj@*3P;3nMR<Cngr`8Irrt}FSSuc@ViYO4;QoD$AQn<dm^5+whjbZ;HjZf~@PBgaDmi~vx0LA>V+F{rkQP8T9^#N&L#@X>~VKJA~LH6eb_C){m9h2fgpE~lqs#Wm}#DgNZ$Bqb{^=a5+M>tfNZRxqTU1HJ->o!Jiu*${Ke&XqY#SHS*rQ7y*vSlDG+gcgN?euCg)*n$mFJvq#+N_MNH60-nxGLtXAcyaMZ$ls$gCuR;Pa@!6_kk<=u}K$5EVwn5dZVlD*C|Jw<Hs|VmQp|sg~9A}{9t30mC{D^DwSP4!S%sw7>@oGR}M%p5PY(->Gj7XvHpM*uWLNtN2sM$A>v<aRL*!Cm4!hciGovyp!%JYFuGHd8JPFVuNv4(hrgNdy>mHRJPAFdQBlAm{4p%rY<ALJVbPZUDxV~i(r>ncL~-S|G!41g?{0-Q{^rr+6zZ7RnQ1K4rZX<U-(*y*0xLMkkem!8eM~TT9#C$6Lg;xF1Qkmp!LH1l0ea29RPQGc<=ywSiY`I7DN|zXV$D?*9rh(O77YHRkE@#STDFA|2f3qxY7-`}7Q7bwwC#4QYhnnnN4rq)e~$z&OEFdVs=I$#cB5(<K*pafDE$s*X^2Voz;WHVGMPe6jC~W?qZs*QF*MfrpqNyb#n0MER^AT_?&z7}&dV9mC#vAl{Z)=aM+elkahqO9@wVYlg#|M*ALdmaKZmj-A$ZY_?aDlHj_?Pj_$8OXmNbiIdc%UDfvhEMi~6B_l%#tR*je2XyY<1HnURj*+_H3{KhIF}d^<U@<jbp&uRXNKlu=)TWQ7d=cIk7%2Q8sipuJKqdYgtji2b(r`3HNv9BTlx{i$soEEu{f5zNbjgw8E;FtGH2enNX@SLkg)p6~ITF-w>5Q~1qWcEItTDANJ}@4dLnRI3Qo&??&*E>Q&xX2wdoNw4gL5DvD|)YyT;4zs>dW&onZPyo*a!u}*v4##bTIv*CrTj<Qq<y75&QeLmvQ88U2M%>4POM@vWEzupIeurg{ppcK*e;_b}AKve2FM+*RLp_3F4-DV-atGuTy7liqu=K^JH2m(QHQzsqpu3{h(OaVVCx%<R#(`RQn`V+TH^oK_z@nNH=-~qJegGgzG*=Xr%CM&&pHAK}-E-9dYa1x_&hwZUyk#j1UB>O9<ctckryq3>_euMscXpWVDPOWJqoJcvZPy$3EHT{sU;--4em^Vyf3gaT9KdUM?uEIJQ$H`Qr^mM8MI2%&a4+AurGV(i2uQ&b1H8-jip}Z|no3?_tZ38pM@cO)$%VrPDndIT4aZ(}RSQX2*_q@04m%n!<Rm064_JErN~H?vbD7sjhP(G3EtPp^vykmWyG8sLFBtO8$)bdK(_VmUi2ghA$EiT+EW`HHoK}(iqih#0+gdW@mZR6w&Cvtz4nz$KSMitZuR&lMC2ADQM#61xGh({|9jQ}<iZa)t|4|wGt%Q^Q%VtHNN++DOk^X0CO=E~~Eyw{wC;>v9Lg0<##0v}lI4OuMzdq(9EZtemXTI_x;TKdm?a&>G!h4b;8+scCNp1+g6o#AOtiMl6A&|WuHMp-_KLK#%3YsP?Msw}<g676{G0i&U@n4mW5*z{ED{TdaRapA758+m~2Qk#8=Zs`_Z9CEoL?ug;iPbl|poJwr(P!$#4|NoJt2lL@yBX!`q*B#HJMj<~*xD2Kbrdc#&kpUu9})g>TG0x&V*sgHAaWQv>ZM4h;7`;j9(mt^q4ilx$PAF+X#zM)fk0~FK5Nn3<JSIou`x@=;C`ynfS@4HLVrId*FENVXkJusRve6I!OA+1Luey{XR6UrT7&cy0)ANEj5h+Ex~53wdxI3jw<W@gDU#L90CEhGlrd2PA-LdVoMR)uI%{faO8@9>*f0XjaRc}jtD)8V;>zwVD?(&z86ir_kyW~w{2_nVkLm7NLT%JAC#I-Y0e1YRQ)ku1mErYDg*ILFVA_e!rSX&^L<bkNfJJ<2gf>3uQ`~llMgbYw2PDw{00-(Dz<sqBEgMwwp9}vr9JzDynTPg_rV7pG;7)zY>;thx6r0{=NnShFvjqF#w{ZfC3egB}S4j2C2X3kN)quxR2o_iaeT*vwxY0CB$3`m)LpLzAAvlGisH8pjRNHBu4ZF}D_zJL1$CJH!0)QV=ulKrOoG)OF)J)a*g(1x}w(pO_Z95F=hXD9>V*)Zjb6rt^k0G)j9m)XP-yOp*WtyLVua_fJ6RUn|WUhcRD$-$uN)vaoxEs&03W*8iw}aY)T7jPWx$_DX{d3o=nfp^k_}H<S{E^s{j-3lS))v`JH5Y&d64im44bj$FDS!}#BO_3L6VMn66ZzrGauu&jqy<@od&4<)gtXT7s1MWXB3|P#WLKfs_?S(U-PEES{8m0rb1^+r{?!(h^-2{#r&Z6040{^-&+qhE-#jNX>3g){aJ+sVU_Ssd(Xnx&Wj1Dv1acC*J)QCDtbf+;s1DO$gJL4`j?yWj4N_tG@&Qq<8{VW#Rmo-{f9MllBA*cp4(5xrs@q{~F>0x+J<{@jV0K-a^_rhYT{y7$d=_q@L9p){5r0c!S+K02#iT%plTI&dUg;eD;ImpCR#wy3&oC4=^OZttwz3wawum_(nPj)crWgzbcMK)#6NIIJvI&DoGAHauR2csC!Dyh=0G@R-E>)6^6AOyrTf1|Kb&5H%9W0%O>{JC-C@h?xc?A$$xT;`P<<I^$i4@7*)T#06ak3fK#>PRRzE7kow>Ri?w<@~T;wHVPvV3$Hg}VGF6$o2;(S7J{JwG}GGqKF@2Y`g`SIN-DSiF~gXc*H8`}BfK)OeFURX8SJ_b-pz-NIB+BCOK0-g&Vo(Cs-B&!4g8*eRu6wNy;a8~KDDXxmYHZg6&oJPQ)a&Y~7%qHqHxx*~|W^h{gC`PKZtBrubVhF!=419AIpXjyYw)6Nh_Ee<G%+#bwZYum73L`*>_OFNpC0;@P{jOrQVkmFh)Xj|?Z!~<hxM6`m&6O<9pQvpS%L$`PUDbRPznlI3*x)wVOa#gNkTPMG!rUQSfkdy5?zJi`|@qx|<@Dn3HN{*Hf%yZqi&By~DuhI3>(2<}7xv5G33M9Os;K}|ktTJ7+I+03%I+{(0du_-+fC+ulxEgUwG`2ybmW7O2WNpCL*Qs56vc#F2>y(>*TGrN%X}|KX<`;|-qqDTud6l7Pz86u4zkY?OF2-bb&@{V#l{BBf;TtajzXdSM4yn&)ou>_$QF}ORL>3bl6tw<Ts@d!iPkp&ZDujbYel4#t4jkk6nPk#>!I1p{%?ceelOdtahyPIYvsA0!h%h@g1)sr-Z)7mW%Ekxv|AHqU)oJ4$RG2};D8OyHWdp=wOVho0I^<`85)_Z0_!a8EP**dQWuyQ)n>qxwlM2G)0?M9ybPp2eKEHwmh=ODiJSgaAP&AT_GYLAfLKt-m;n{F=$jM2^kI5dfm?5OA`q%X|rkGIhxdOrk-?gaR(WjMlFxCGFpdCDZg=YUUNZhpc(Lzh7q5RmgdYo1MxIRS*Qd2C2Qr9&{gIX=Dr;?p0X?k6Zwa0?fYY<zBr+Hgqn<E2;ACeu`*NOjo8?F&H>y=!q1~`ffqMXb9uN&ogK6iJcJgyL|L)ZZ#!1OW29Ar|Tq>lP2ZxW5HX1`=Pke)w?%GP;sx*LK&!~gW>%_j?C(3@dST3E3C^p4x^-$c^ymfCl#3FyXG9@!cnYiM_Btbiz8NeQTlbD;4z1JJM$i64bTdrv0T!VtBJ-0A!fKvo>oVOpDZWk?+-LrUO1h8DpJA~(>5U5j!uqr-y~nV{H3k2<ED7M9)>L>jGru%O2oxUs&lKuV(m+7?r28AOq!Ma>Y-vEtQ840F&Bj*=wtH_0cGXK@w|V1@hIet}}h3rm8H>)QJ`Ph}$wL@=52y(ipBIL9^%`rwd~L8gCpd`)i-<TuZZxGtmgJ{|WIUpb)$Go~OfeT5xlOdCPl1_*jgd2Tf)DXKTo=d{*e92=AJxr1B&&5aIY-U4@Bo|oUBG8<3+Bo2JX#Bt;=k>E`!Q}9gWAgTw%2Gs$xiDL7?<-mD?bV)6(8_1A!fbnVlX%_fSjM#$E+zl<?@f^1jfK>S9+_KxQYg&oX(Z$>kRuhrz0<0FVf2r<hSzxaKUv8sW!ZK)}Nn7&Ssi@QBqrACUm2}qotj+9p8i{J_X=(aY6xWB<?CO>7veDO}G8aC7fhrQ5aSJ&@4{veq-trA#U{@Pf>QqjP3O?p`d}tgh23SVlvM>JfSk;xec3IsL*NX&?-Qvpsu;q@_T=f*p31m;Y;5K(Up6R!`rzK0V9dCGwB&obq+V7uHX^ewNE~{km$p^%nSaf3umTR=rr;&k^{m%@%`R6jva4bnk%i#uPd_n={$&Ux=vt{qQbi)*EDny}Wep-5QA2l&Ro4OFItzomWR=5+aN2OKO@H%yp5w?f`?X%lD6OeJuPQp5*Xc>W@!BG=QS?DOrA_JO38b>+iPsgY%-=cURks+2qXaz+|?e3~V$o*+?Nbt7SU$B%W)j)<+S4?JDkp(~wT&>Lpw+`OOSE98%WKFB7J^E;!piyiMhzg}9<Rl5voy6wzga{NCX*Hk-OF4xeco7vV0p19QJ83~ztXLBLsyhZiN{}keBHUPFfVz-S{t~VH<vh&<9g~`f#5OT7t;IV!(MKf3uSmR6fGZ>@{DSS^*g4Gp)w?kXVKfpM^NkFXFBYQ*xSbRRLK2XS*X^kjj9ZPV00o?4(mT;C6<ec20FiC0<rT6C<?7fp<R9Os5Q-9{#tR;5&`ZUg%jSS$cBxfsHWASRWsn;LlEM*wJ6spF(|(c+^jbAO5pYmi;T%6pz)B=G$cgU3lDQ?KuqLR<(N2swODZ+fMChFJuT&9KUhxcBr07{4M11t|sUdqB4N$?5VkxjqVs^-Hw45Z{<m*@p3d+R;RdfOd9j>(fSO!zze5VIuh>0m@y~F4$U5WUK!dU{v@N$k5>q-43m~4XZz49bim5aY9*{0$pNo}|GMo_LmB-<=~>H$;*`X)hwfW^?`sQ3wG5y>l0(Z4<bhCtJeLCQ0|<*gaQ8Ve=o3@*pGRH~K2gV=l}APfiCrV>)cJcLaGFFIMn2b9SOOUO_8MF~>;#XH^*#9Dj!6Yv6}6VXg|L4Us-%Z)m7pP?g#4;y$s8t?4J*e+X{4j%eYXdzEf8kF``f;9~$>Ev#SroSbnUwBNikTEdkR~Q-iP(h$~!Vsj{&p5q}3_uCnxWAY6WV5Ax8pC>5>a5V>k8{611!;cWKGRo52LESCBh6@6J`43J@Ix&>K32s}rF>aLuj$>N^Zlzo?b-8~+ZL7~plA^~;Qf|ANU^E5Y)LJ9hku+#1WC^(x@qT)*zr8W<yA87cH@7}p|&CPZEB*T8!)d4cgqN+L@9={VP2Qqd*KGgRUn@1u@l99az+1CEK_ZqDEZ)m(9Tl+>Sa(ZgwruZJ4#Svt5un2Bbli-2<S5!GA0S=9xTtb>SKu|e$o_wW1Y~0+wLa5Txb`=+ZY8{YrSk_iuxS=O+%KJO+))KNW7(8z%$9tE1xs1`5HWf3LNnhG4xF5@q=1%s?|FlW~iVUA+8GkCBAfylpy8s1w*KlfKHx}jT=?==U5|w0EyYbLeV0DyJ*jRI_kKvBRrOM+lRViYe?Q6MoHK>m24AjP#~LGPJXI-IvO}om5gV7)F7ZntE{}e+8FIdj1;@O*@Z1?i!;}KinBIDIEWIJG3XAy<4u>1EPmyd=ZV~i@k&IxJbmvSuyi#aZH1%_UKKb|j%9##09p3aYRZp5nzrubM2!AuMuqpsv0KTjC#mqnqv4-WPL(7s>jPqu$A1X-ZrDmJmd1K)_*U;a)q;us_{E$=96~3W0y76v;8Ohvu&TMz%slJ7zww7IL`d20bYP8P2UM{eD|ak51E4y3flT2%C~iYQpA2LH(=3s2=?It)73&=46s_XcsHh!gVWEZj;Yl;g7|4-OU^g}r<7+w!5S%ZQ11Jr67LDwO#mv1)sGR1Gn~Y0Q^J*4vI{Z14q6QC!Xb`gqX|Xnosdk8JEE@<Jec+qYEE}=zT9&MMCOz0fZHnu_!nn{B==JVO;fr>;8yZxsRM(XAi=U#>OO{#3B<~y#pDxT0aIzsTAFJhdeHW@<#FNaF7_?qossZIw#96n}2Rqhyqmn*Pu2OV373e1Yb1;J;hyL9y1KIcpPc$RXM#aKbPxw}B4kpWb?T6KP)cC1#1{V>dM7z(%Lrt3nOV;!miK423p$}+S!&w;KAlsYO;eXW!pOKOjXYd03l`P^GxDP^hUJ8frR2b3!pXi9Tq&zV04MFVe+H|cs4~A<KWxE{U-bgmMEbEN7#3O@S_#xEmgk*z3^NWZ^eZJc4*FUvYVPR4ck;l|z=&A(1T(G?$#1=lGP+~8h-hp@ra3<WZ(Zw5BG6J@?j7YHK;X4IRhFls37f!TsXa)%SAY<VFag%D3rZ0{wu_ZC7^{h$PB+j74uL4_L!0QCj!*MX3a#k&~jJ{9Lsc?+BAQ)ndYUu1>H_M*-`;}-oFgHQK;em8Jv@*&$Krpxsqy&A|{h=1Ucg}hd5C%Pmk=Nl^L30N1b7iccXKkrYZp+~tIV+d;2thxtPb)}eS_C)`iSa{v?6gm(<r!$22@V{hS*z3|uUoh})^h4EkOAZWu}Em<S7Vb#0KdYtW0p_WROwC*<zaI!S(Q52#}~qphWUdx#-c?!vX*O1*0AOh+*EYxfYyEKIqINF496--RRPH2r1sKGKr>nj|BOk3RKv(GH}2Uv=?;&y*)>100zxgty5sWaB*@w&dXV-F3LHs>zC@a;C(F2${2UNrzJ4+$ES|@*O|HNI(m&nv>wMNTFU}ME87^>cRzu@Nu<y9q(6ux`tI(hG4~<8#4v;SiIEm<4*>MJwWp$*rndGWhJmK2b#w}}Z1$r-A@Ou>uEiT`Mq0b(VlCC>8h8ptDq}&et#*VTA&x!*kEFGma3_vd<#>M9TS5jrfk#j;pWku=Pl(_UU2QYX&$Kc~So^VUm|9f7r^dVy0RGv(hNIGBuLc}^ajcj}aMW?gz|1TROTR!jGr*@43fzXjDZHuuQpO5PV_d0OHO>ULYDFu@<RB}AN0a2)eb^)buWPF#u+Q$lc0aD(rW+m$)J?SyOg2ec|zeqLsSL4#PrvV?!rBWx*8-j;qnkPu*vOp3ehZmz0{1xM|OmV6m%P|~{Uo}zo{XAJQhz*XdS|V=yBTb%%2+gq!1jPr~uV9G9eKw07hNW3s{vN~a&}n?K%o>Y~gnHS${StL(1b=>s9;%vSVKnmeL|xKxxn!|$s=$E93{xOnL@y`gd=#zdPy+gl`lY<LU&wVk?&gx;U?NwMas>S*tGhKimoFJ~x`lPn(M|*~x*Oq8wks|ezZHN-b)A|DW8zo;=KhXOIQ){;E--<F)VTIV2DhM)!dteR)PRx%u<Oi0-*ZVzSPpPYnZKcvsPfBCU*Ly3suF1z@Bgr0g;i82s{y-9NL<Ejb7T?L6T;_0blQZu)O^jBCf9h&$T_u$A@xCu(7Nn-E-GB9(5r;FPRu#JBv*Z}O4eV{5N~XkN^^1*;*@a4q6UK+b$aaT;36m*xXA4<e%O)D3=iH-a)5SR|DD==H^AxC<zE3SmF7`j$f;#WX$G`FnWqUzRWSllSD2)=`1-g=ReGFOUOSr}<S?-zbCl-sTxX!HwllRn?BS6rN*Ke!0AP)fQzCWR&>F$v`Q@$7IOFT)Qfpd%Us`W7m`O9j$@noPE{VD*)+-M_44D!nM?|?e9eaZ37fF0GHgwZk44gnvMzX^DwOq4{Fd{E*$8B0GGijS_Zguf>I%Mr7TmHTS=34Ao)Hs6pvcx1U!*m4{YeJ^#cp4uyX55lCi!@QKOs5W}jjxfx#;fY}cbPphz^fJD5}#LVy_(nFLR(`}<}}bQUv+mZ06b;@pG^hJJ4@LxY2;-waPL((QS|HMXBipx;R|0aIk=;Z2}BvDgi!?P$8&$-OAxruK!?dG(FH0gBZWR7wpVzlAxl_|CM6JVKuU;mpnWcNKn-wMNa^pAK?HZs(NYQ2@X7p}Bg=gNEZs0hGzoGjIO7+FO0Pzpvd^PJ_`Oc=N{{e7!D&;=&SV6@*zNxt<ldeN7U;U;WEzj?&SIgW9^D@_d3i4R(M&C%Y<Y?L4qbxa0Yy$^yq{D~*6Vx&baYN`FvP^h+qloLTFz4@*IICPjKrVF-R=w{+LD1iGjkn8<X|qhM|gM$0?5+JQFxV?2Y_KjWz)GQXLAA3k*EaY_l=x62&!oZ+EkBc5o4fz&g>vd+V)^fo0HkH*%%Lk!cWr|klu4tkg$U;I)KD1vg}NKK0p<mo?{;{;r9r?evXgI0>sSPEb!|wz-%HX;)Ea1Nxc)TBpNVfk(ckCb&R}VFgSs#p0%HZH&fuUF7}Mucm2c>o|g-}uLHS=pB2?kg7YxZM+^Xu0+s_4mNII1taSpT&^XF;hXS1ffdIaHb{+2C6D?cOgQlBex1L2pzCXK=nFwfK)Ex7*a<OjDFwPa*#bD`ybV;&hllpBk8f{BlXB+8oK9X68Ooy+))!daKW@q!_en5k15&OW0-H0FIae3#`v+>0;*t;JyYv6?_oydWAb3*zVW<tXHkg>h50_Yl}4i7?BBbKneGJwRi*-e25Ta^K8uul#_%{J8{p8!Z@9m(=a{*`ClX)45oju7Wi&!fA7K#}OUl6RZ6jZF7Y$CM^q8T+_xfDxtKyeNB+sV274XJ#coU~`XN!i0GxkZ!jCoyG9hD}p!__yR3lE_9L46G4%;ZzHg-^Lc+SJ`AkM13d+T>$DWw@`o1KFpJ^f%A-Y#eX*`mw^^<%<zp8!sxgpq)5oPr;lU<}@HGxc=qdb|o~ukgb1?<HU0=vt{Jwagym(fIB*<f)$8ce&kAUxoyabRBH-2#pB`OC?)MJ0tovo1+Q9Qzr3TJd%S9Ca$AS2IDgN}p=C1pjIXDy@p#`4tgZzb;PRi`{tEVkHKcW(59Ypk6kV?_ZftrKjRdiRZt=C5D^jfz&GmUS`;J8&ZnQ3oI#uvg;w&6(vrx%(EOdUp9%e(iOg*-pvFNhwOVrLxiKB<6DI>O%l<IIatC{kAS)q(%{Z6ZCxwv!lHL(di^*OG0hhX)veun(C&B^2#38WP9NtfAqeJ+1gzeh$psTiw(mslXo#5vzNT(2%~LO3i3;sX|`adh{nA=YGaI?M!>%yLcy9Orz?nDf}10UIt*TE;QQM$9Rv!=J#gz49{kcBxx%%6u%ozV_N=--r`*vu*}=6@|3DP*XkCP9K8fui5&wy;<%k)ql%Gg3r5UlG_OR55A)L?&ni^x2{wOm&OTe@_bLS4bI)~aAZm3nshu7pr#3j1^_qmcRYrz6lgA-oXzHsuPWHTo2ju0ipBOi~wF>D0%5~-a@D?O@w`oIBRU-WYW$>?j??7l}p8HEsRrd$9r;@!qj0!uP~b|9W-Z@KlfVA{0O(>yd}3s+MRgu6E+N2g6CY?_~zWO(n+T4nx=239=t5y|9dcXATN9S^n;s-`g+C;L80sOXmLJSqIp+pdJTL+;k7yzGR)Ly4^z$a>IWHH@Qd1fB5xrZJSK0Wn%%Lbd~e7_Img^U94>$SDOOm#Bd+`dE!u&S#y9G^3Hd%@J|3kcmx(xjRHmG<QcYgFY-g8&)5qxZMUU%z-L9h8Y(-5rUOMaMLu=I)Ez`I}T9*t=(FZSjoF4UZa98A)qQ|JgVmp=j;8oUEFOO6@VPcpZb>%!WZp;<4W)ag}+sLyGX+*s7|_T%x@P7gec+g#mJp!yJblb<YHTb6oYVLt6>`!O=jCn0TNb&wDCbNVY#fY&;c#=AQ*&OvoUT05@ws5LquZv$UJ(c5aoIc1>O^lXrP(|@3Jf9TOO4?7M9aQK3mfY8sQq+(_Oh+nd&g!6NuKqV=}^49DC9^o1;*E7&UEHdG1Gy4QrXqCs0Cp96zD85k#EWP<!c+HKY%1Vr;mRa~$49gwy8y!g*%jNpk)=z=Nwvdk*P#U~DqjeI5Lq_K_is&XAfuelK9gqV71t4*>Ck2_W~`4q)<m-et4F@Z_pYrjC25cRhBT*9MIh*M)Np4j_&yV1?SQ_M?>;?ab0Il%13IB-UHDJhg2-lVJ9`u+@r0NNj*RD|nm{uoD0J#2});Z=$!OvN3}R6rWyp{if0R1*P@_4Xw@E9!7B!4wzJ1Gl&xrr65J*3{D2e<K*_8Yq>Cx2yv_px`mo&I;ZqN50emL790w`k<+tbkj<m3T_CIx*JbHOK*KkPE7%+Q9834RUN6GV2QUAU{1-#*wETKBynBQ8s=1eTPsl-LMQM^n{#@=Obg#G*?(>x^*myxT#mP5iinlw@+XJY7_T&*3y(Z8FCe6zDN(#IT+<Ms#mt<mnbRwjDnTP-GYaqIy_FliZ4(mgd+zq0eVfC<l#Di5IcG-P{?4Yh&i8D`>@g7Fb{{ucPvoJ1t(gsI7L&q@fRLVpV>(E?0U|6Z6RN0sJg>WRAhed9?{Q02Tfpx=C*Tq3+_8ucoW^hCbQw?k9We?*zK00(_fA0G#F(Tu*m$OlpGU3_RNP@|o*9fk6J8zj|QO7HZohsCIBA(ig-E2OGxq-yHbZj3O2dLtg2;`mN;vr(Ly!Bga`v(8kvO}KaJzb<4D{7H#ObtjLC#%LDfAcW^7yLpHRl}*lO`{+Nfp{HSlO#>Dd7{S(LzxZeDOa9*`KIZ!c8q-ZVBu@7A|>|BFQV;3@;iepWXJt0w8Sgx1+|-r1~9`rG0FZ44!#TlGJ-W>Xv;AUCtL2-faec)dmg;*_Vj)do|E@|!$msg;qJcpILu4(P@)oaE?zNcsuTpLJoufoV9HvG4rD<S32bT>*6mOs9+XjDrtx2oiW>9kk<6<G-LU~Lbem2EysB_A4YH&lOV)y$M3kylC9X(!$+G0<rqUaDQKmiwsYNcWkTReXNM6ekTn+`m9laKdl&?v(Yog3nArl%}*8~e&<}N^XdU86m2JTEgw#-7991sE`xbH`PaPw$VxN2^0PIGle0*Gxzef4}@4tNkh=!P{5p)~PH<DS?e0{|VzYYx@if}|o>l&QF4HW(t^VuLqiU$W3SthSfKsW9_|SP{c*Sru<tq{lvt`Pm6<VH(6Hg@}=Cw{l#D{h*4qD7LtG9&%}AP&3Wi+5GB1eB|apAg&?%`_4Kq^}lyW0j%0oL@TSd;o32&I?84Zku(c-hq<U>7FF-CGX%gFv_9S$5iB6n9usWgTUic|<LO=>g(*2}QD8frZTW@+eH2r@@(=<hQz+K17Xg+YfYXPtqX({vrJ=HG#<lf;kA|664F94t-d#*G3@+qOY3^;{$1Y_fm1J1JtJy88QLp}mAL<64+}KsJR_{8CX>uvBTM$?NFB$a;CUZ|<DiCWNx7Tv7Q@#r0r_o2+pKMI#rcdu}H@|t!4Pcfma<j)WtTY=_-8UzJ&bRg)zO`s7saiTzi!ZTXoEA_Tvv_ebf_`Gc3_@VK-r}Te$i;=il(kdlA2A3An)y2j#v2BU)Gg)?J-3!uZd1EuZAe#lDI(Z7B5hQHNlaJwk;;nk+^2JrlS`9>tVijp@y>Mm+1So1P()dG={1n0zef0`hCKtV(##Ukj<Do?afx6Jig$mWL|%y*2bSW=b*=uEmjRzgE@B-zbFVB#2}oe^XiL=S!u<8qO-YC?<0&c0zG6&J%OdSAinK@O2j8s}jM(AAU^n~}MY>eC=#{eb`?lFTA*?w$<*8Bb0Gnc+Y?G@>dY@NBtCCXG%6+Tfp#RkIBIQ16F*SeV7@u{VSByev$3ML(BlXb^%xNAQqw>c7unBxm7#zVF%jND2uu}OCL%4^$_(ag7s=+CwQ+t+CGo?yEw)9ufCkD3O=sI-$iv6WipoH?ZAFn7QxT1zerl*+L;Of@;BotdlqE>s;<SoK}7B=c*FdazHAgxb1BU~*C+Zm*Ujs!3E`<)90IJn(tYL5Hj2+Lrh&b9A6`9TLKUS#t$)TF@^Ja3K!wyEGkP0=s1FG!`-QF%9~Y3xh?Rtg*kX+_4;OT0_MUNl^$V&K<_5k&e2&k=a6k){y-kOO+^yIUSQ&<ilBYFFh36dd*x)*4M{WI6^XaTnS4bQBt?2vk`{S!jP|7($z3AT^9uS`mW(Mu2=daY+|f2QAHj(*ge>hsnjh0rIo3#wto=&gQuMtRaOIU701ZXs=9$ma@Fz(0??TK=xF#zQ;h0H@t&prZ?fC=&XpxEuPZzOR?$9>CXpFMiC0lGoW4bgE{Hp2&DTh4zBrOsT8xa6ykXpDa6sJOr@Ldoht<x+>?*Oeh%i6?7SDz6P+S+`n5a(U?RLq*U@hWcR}H<*V{I$l4XLMPa=zBcD7Mju#YUXH0d*)irY0s<GNGFqWF_31*2AsYf{0eGKeu#QG^bqYMNQ&WRjVv;$u`|u{+Lg4=|*XA~`w2DYha)Jq{d^pIS#%E2)+988*!-T&%IB%kdJ~J!_41e74^wbYZaNuUYt#ci!QU_qYIsPtI&^0+QK*%}j{=ap!K+9n)wRJfF^c6!LV(&64tR4EKTrDV`?07vsA~8X(IJ8;cgge=DV7#!Rt$Up;{)Z0=a@x&RQjtWLrSwxCc*;UY5~zKKab-i)f$+-|W63bbP4Hj|nYdA1|I6!<P&GH3KV$oc5QDNI^-@$WiU=2jdxyZbtR4~{&<r7|PDym0gDYijo*K*O7n7@^S#YcZU`C=8brU3}L3tWfd5=Fi$lae!y-7Z{F5C*gsG$kLFCspL&6EnWXeF+6N^hg-$574k7b!%I87iJ~JiDYGfWYu;Ne4F<VsLNT5J04=OXQ~+t5k+$t+#K|hH%!?{$dql7Ugi$8*m}p!W1Fxop`q_wJhne8S>BO1Ci{sN+g$aa-#o+L$KvW=PQpApe$aDXp4RyrQFb>^YH-DjX6wj*A_z^vUHUA+4Yc1=P8KsU=_XXbN9zB)J)5RHks#PN>Ib(+71P{gm<~H<03~x50S|hViZH5beI+qKvaXDq+xFu&chT7M}-UD=%TTZpZ8b!eoBVh;BQ|N%0g#oDwGb;^VF)mQ71PZ01c)=c&T9VOA9tXV1Yn74I+LCTAj!mg9!KcF#8fNk(Z_o$wAy<>KO3FIahO?xyq<pb{mb2VbJ<+=KkN`#^;?tZ=7y5aeS?p;Gi=)oek43GA{or!^bR4oMr&F@Cv86Uqfk<3Rsr;l(+7sad8kT~2u+_1~6;r{*r6E23qSg0@Dad@Tix7tr9Eh}-I7g{uca(C;sfH08f<#U!DsAHoYGq^0RIo7YFzl)LihJ^;%kyVqS={+rsR1sY8QCyFTdg7@uO+x??S#=L5=fp@D-BArwTnR-3@%_ZR$m6-bR8hEtZuSFdiUar+S~8u^+ngBC6iM%mQ6~gRq&95u0~#*HAlMUKvTmTHRmBm6gv+8zuXEjiEaVRUpp(*m8v|q+D3}<=M5wsBAYZMK{+|0tMrq7#Ic@}V$IefQ9P+3*pnLDCp9KOsfBXN4-6+!#wW<D|EodiGT-5oB1eXMq2xi#^Z;lVe+m`JqjrmaMRHrsyHC6yF>2QyRW;c7`cQp|ip&J>VifAB=3Yc=Bd&+2V5+$y?&%}=#lb5Cgt{I1FDSBrdK^&vY?gyO$vEr~gj`K_Yc@i1#mF6)&Sy{=G*x(PO)x}=(Y~^k^*|g^2MCz!xWs8a?&MaZr)S0LK%Pm|3a6hdb)G7#H@7D%Oi_u%Y=(xx2uCuQT8<-_dH$&O0(TV1=H>ik-Q9IOms*|zj0JCpqyYek#+^gZB{+IPJ!|?r^H8yZ^J0o#eyn1dV^V=(Eo04X)2XA)2cs=$2;?PD<r0HsBD~5?iGKAjb3#fcf-&u2q>n+3=J^PUm<$h?7x0c6z4Vx&a>TvN7q^|3m%#-<k^pO|qZweWmzUa72pSJ!{wkVu{UW^{>(r!8hAcpDE^SZFJ%J>EzV8m5O0LO7{Uf@@93KpNUr5=!-6h>8M?S-OVX9Eiqh)+EFzf8GG~-edPEWz1rV6Jt_L4zy2t7tzh8ZuYBUZZ_(rGVf5*D}+W%o1<5sO*_cdo~St`kwgGba}IHiTz)Hn<{nXVtbTUTnJBnK;(`c`1zCS3=o@C%71+wYOj9UEM&F>Kul^l+Z2BZ&6Kb?%-9GEwL)gt(njtWgriAy4YLrW9a;)`^J8H_R~+WA9jkpvYG};UN%<wjX!|UXQC3!F=gNqIXuc6UJ|pPnW-*Rp<tRmeu3{27NM+|Q~9rDA}M9p$&(MqzS4U$n}*?P<hseVw}HBCRn^<0Y-Nd5C*}rF03rLcw8$?AkX?Alhvl_U&E*`<5b;N3R*(eS2@06`M$-QXfv2_Am>9kXN@09@FusoVx3Ii|eMVp@K0LVkyoJSgj|CRS$OJ$M_2TOBbt=qXty8uPaBE{ED2O074;cw1g4jz+r-!VTGlh#{JXfrez2`5S@+ZMH6fVKkKFKH%3skIHpHG;UE5|R5yeqV{1fev%`?FHtX1<2e`3Nn)E|jyk=#QDsZ|Cp5ZXZfmZ${sJvsbbl)Ahv<-M=X}y4h;BVx$H>+^PByH>Y2vks&pgY@<<0OX1OQTt%ERfmNIuPAZyH9zjRg1hy}uV$(28pt^WCrNJ-WfOv>rE*qb*DJ{deHB=C^!C=p;;x6fDgUTMQ>`XRx*BFDXlcM6O^^dNwx=1jX9vbO=pGSrH+9<xp)Y0+zfl}H=e>1Q*Gk2R0%U1q#k1cv>eI8LzDgGYsGUVD0O?=aDxqI|#Ir98E6e7(_8Qxo2xXg&yJ@?%aMrDQlMUw_x#$^<@(DWzyM#G{Tr#be@%3pTYi(Y}leadc-Q9o%`+FirY^vkUxqUzXnmOK2JSB+^ljkak@*s{))#tC0cl(K4!=ZhOkl6SZ69vYAHpptIR4Mw3l*NBw@cCwPLL{ZNu90%ZkFJNA_;c*+S_@>^9q-<8CU7oMa;UYcP!n|RvuKFcD+hRwuqeuq+O}_o77OMc-e&8a)9}r;+$t7+%%t3KUOr?EoS4DD=Q4{S1;?LEk9{e01ve1s_*aI%}eaR+85UUL$nOH&+n%+FRQ~~(|cCKFy<*R^3VEW@2Y6OMpU|P)(Nb(iScDc?2-B5wASnnf{DirbVNYM>+oHg{5Jk@Dn$!bfJpF@UJeHMoK-veAhrpyZi<j~20DNIlR@WjBnx8>zHr&V_QTnX<m$Ujw&p?XHC);;g0d5+`li?*)Nl6$7qcaj3IX0dDpw{odwiO_jSsHXYD_zi`Lm=bCY21}!DuhZYE$72C&joRYN7x@+Ov}o1(Xd!XO*Y6Nv*y=lL5{-Y78oScPYazCxqEMAejm~@^2C1!l#cR%1pHDw)d*Ya-tXRWwHh_*{@Z3E7D!Y^j!PuMQ!CHkdZghNc;i8(eKsg1Tjbhb)bRrtMhR{z^t(@*&su0s-Y~bC#c2az0Qw9+=Nv~F<tz|?dC3rm$aaw9*t%tV|o0^mcp)a+KCSIq&ESODYu~|i7K1h*}kk@w}+B(sN3=1XfA>I8<B$2id1=qpsJ#CCDH8RX*0BktpHn`+mM%_gCd%BzBr?#vYtVJ`GPSGir+g~{-@U-l>utaBsO-YoPL;no@4V^w9rKS7uZ7B8zXrd|#hfdToUQEp|k!$$}Z<tAXooqw3Nd^HVR6&X$AUH<!H|LR?cmN>H&%(P*zTni#%8(XcQ|Cy8m7qkSP6PG2@AH7b{ZQg2Ae*D8x$o@EWoqMKodC~MB8uoL6fI7wQ9|*YHAF>NZZYI9te^Zgfhl$5xRA!PDJ7GF#R>OUl`zN5Naou+8-#pJ_tJtKs{B>XdNIKPx+rMZmq&Zy>Re{HmO-h?p%D0(mQP%m2YRNFYh@Qbptp)~b0+S1HiMKjCpgr!F4RhYDMPZ~eo4F~>LNZs<0Svb@}P8?eNf1ElgWBsN(#)c6DR--o|aQR9BCvzQl(`!o0^{xwH1j`5dp=G4sb1ZZEje##~HhvRc6tpl<V~~zySC3)R9~xFls|5zV%P6uhlh?M{o2_8aXtquHCXQj|YfXNV$Bck!`PFx3IB>ai=Y5gle12%d;2JsG+6zyV<GFbbqEAaw?Ii_V7twiu541G&W>ZU0SSwqK2dmpq#R^NZ-?R+Jdac#j%3|r2<XR1BAeF20&Pnc8)U6@V`~BVRBh8B0dvseWgUPR&ynoMX<%g)wS72K>bTL$+0z%a8R2)Fv_gLt@PmUlxS^>#Amg$ejq5<e=<#D1J~L$2d#P^0)?&9>TNn$55re`)KxRX%RIj{ni}(wW7u8=a|KdslgV*_c`tAjP|>Oj%5`YW*Eu7Fv8{hqyixOeOg49pS~>sO1@QuUY~fp!m-5xEJDxUi+PL^TDU85dA?TK(_e>^I8YKWns6+p8p!y|YA7?@}yW^)_7ltG?(LmFwF?evzM9PwQTA<u<GvUNZOHVIltC$XY*WC*!u_qcgB7guaS&MzZYsKbnM4xDz*b@c4Mi@i8V9<O$1x)&-IuE)rJi06r`*I@84S|o{%Bq3VQ%0Mr0}Xu;VMbv_LK7OsfxJLvMW1CKUc$(D&XnU&FgMd;!17qId-%xf84`rC5N`IU%ju0Z)_nmrHra_}<T76qnkklOXg^f7{Nlq;i6CJbDSa46R`^6<333>X1O&gT65JYBk7isE=i}0oVTa?)?pLWNenlNb3IzGTdW$=d`KUuv-cS*u=BP=9cq#DiqKJOfLXV1yZk6InNmUK{Qo$><#wdz@=kQaDB>2ckzP<}4w6Y+u>rnJR?lz7U$lA6FsxIOVdktO~h`wWNDIad8S&)*op6ppT7v+l6bHBHFZfAr?U5rna;2ep=(l_VYO#K<gFV<A#u1{+ctO$h-*jsgr>T~4UADNfH<jRJjF*m|kbd?Zm$13pyy0S&AI6cx(9-v(>%^eT1T1CBQdb|0p&Rvo*LZFAO^4*OmWH(LOLYGO2>k8iv)hz|L%H9HTV1~PeIG%u<=iyI#U!n*l%Mj(-NgyK(A}buWsp+c=V7r*UMoBBxo_!K6ZSusW4@)rA|2rr$6jXo*x?z!#T~#sa>h$jegh3Vz*5d;6JY`7PZVxWQE}2j8qBz;HBeW3B@AgCs8~C|GP#MGr7`T4xhLpurGw^~#I=A*iYR642Sx!lCHah)ftctHuDHp@!VDrV7`t=)AzZL)`>T>U52OF32xWf5D?qweTCBPZ1$&qh>n@7i7T~X-_Oy@L$*F^;*Q!#Sm68He6o7w7LnGll;YY_3cN8^SGImxT-b6hOIg7F{mq#L<`cl-gCz6;YJ`0qT&i2JRuz8sWI1-eVwrNHm<J!9>TFsb0ScHw4h2L30xqHsE6Q|(XT7Zh6#?YDN{P1TYEOC6X6e_(g}hpW?zmy7NI0_V#(5(6ZlCtTgK%&7)|33%KqYXRWCgpyX*f`6ssQz~1DbeR4tRj_SUZOOU2)KrcUq*g#1rNOL7MvC1+jgQo6sr-(0wh=>8NV$S8Hu9Dqaa}_tYc=S0eBb_9OhX<w)i}EL0T;EUnAdPzU23U<b<Aqm^i#H9HbC=}0Xm5`;SScNC~Tk-lyEVh>^Z;6NLL^`uehfgP?nN(<U;TdE%k)>FXVy2YBvdcW#Y)9iWh;%sPlrefH^7wMznv5PsXX-76eDtM$>1Z9MvA%R@*28g6e~hJB1+Hco|+X!DD+alVb9WL1N5CIZ{<{_xo8>g877GO{JR);z><I++@LIxwtHV_huD_OVOm`IJMy^=qi8-<=2-OS^R;;Q`1I){IlGazMMsQbCz@`b!{$0nRPiasIRyWr;=D|(JuiObzBfk(u`VkUEWrIOwJMnPxOIO)yOq4;5M%wJwz@ze#$rG(B6i6avcbt)i>|=fzuW4cCX%aVC^(ef_`q{>S=ijG=*P=4~b31G+d)3LCXhxvk4JUHB2&Jp;v|#`!cJ}N#e<05dxRs53?gnB5De@G(Q~vWYq^4*_VLL0Dl~BOsti-<4)xKv0wT8j)PFCa60b*#v$k}PHXtPWLV|Jb7zQIAB&ml>YbkWvhMMb?yH8Hhzb7TS&knoz1>1%T*17~3rlPBR8`zpih%Vu^WIt=aNQXBaCU4JcgNxcg^U`+qQK#Ephu5k0TBL>yc9O2nCfIpM(Ggoj8pBxg+8#rW^QR>=a?Nj4vFZAR*BGqLK&L|0{uAalP~RP@_h9yujF)Pe-3>oFc`^RO4*O7k}hBiBYBa7iqCC7N{qB21^V0Ye(sQ>r}$-mOV0Sw>|yir=D+`B!zAhbFJquuv(c2W?|20W8IX~=pN^`98LA{Bl1~(O@|t|0OeD%U9U{T95YqpeY|7^BflFGtHqAgU<Kjg(o$@T4)9|Bx_K{C~DBo--{fZoLU9i|`^DabsYo!qaV+#Z?L}EBNZEb4F60$#J#aZ(aFOo+gM-a7gjC7SUy4;v<?x074N|jJ0G3l<X)@%F5;6t&=<_ZcE`7m{v4}=~3WfYWvb>bKo+=kX}<K`TM+^c;7TH~N>EU!mZH9eY}8?DsJTjIND1m=_(7Q?$8v=4g*)spa*u&{XzvPr->$02$gQ-m~unb2^>h~2}jPy#&RR>eU1;L87?-Y%~NwNasjDM*zJY$U;i1M6Y5N*Vp=dMn{2NRz*pA}JhnA4qn4P$kvZmAsN#Nim7l=KM9Ve5WMHx+C#u{Lk~E3mBH~k<J6*;$q104Q>E#egBpeuMGCm*#C?RUz<r#+188#jnCKQ+TH=m+dtTgsX(X_=cxpmI<!=yUzm!V!g2U5<T$1|?i!?YwYkb@9>Eav3@3#fwsay1C4li-k!P37V7~;dH1+fK!yN${2^I-d0&dAY+s~mjh4{_3cBz5ZESc468I3hGwlx|PVp45Ux2}`xQw&7{&Ko!PpY!Jp_cY?I-tb#}<O0virBg|fpopN8wL`}tE~Wz?$$%<gbZ&6KVV_pBvzP^_4MCK!kTKe76~f=g4I2)7EV#?1A!x@&auu)!(6nD=-?78|)=euyIKik5UX><Lz=EA`R(uAmSxO)$>483Yssd@&|3=!P#%d?NuJfP5x^ft@QsVz#ikS;&L-fFG&$xI_U5m13U7}%WQoS>d2)%RnawNBS9{wwE0RQ(c-V`Lp*Qgg}Xy{Er>;!@TOYim{NlWAqRY^wtX_nN<xp4ye@gQ!HiFHY_88D$T25A4v>JVsjOWux7ibX1+GA4iHuLtS`*M3DWiY%pC@YQ}%^xtE!_$6LQn)Ck}Fks7uJGf9K!jEVCMv%43>-?~p_LfH9N<Cu*&X`;TO9z9z6nk<TM7L;Y`!kcRQ#l_V#4D@`3z-of8SUE2>0yp_a0{6V$t~8vms>LoN=aVcx8NCmWkOgei=d9()0x#~lZNbQl~p&JgVZeYg-3U<-#kH|AfRc5c+kRgR&!y?Ox|&QNT!=~7M8>Su|o@(V;_aO5Y_K+cv-NJ{CDA}j7F+mPGG>jlzYM^Q%f4x9`1Gmp%Fs;j=2H&bTu{S6HrVdy1KI1kbBH6v>!vUaHMP{exbd<XFLRPK-)ne|IWl=Vd*_S6EzCX#WIqx_Dy!9fI93CsC!X~;Y;wPsKm5Bd8}igEf#lR61DH;$|{NCG?-|65Qwbk2WzVK5x2qror|Gy!a|5u!SOqx`InnmDC+!)RSv~v=95Y2S0OSU#r3~>K?swQgW9Xuq1`ZGRFOw!TcHn2KL8ljE!%m1n0v(GE|?M{PT4|ffXm?!BoJs}p?~T@ITPIA12rWg`x?It{dzt!CL~yNg|MKCj8IF5W+9oOOSr_;Ee)ea*6m<HE8r*V7P%VFsF5I?6Nrlz2D_`*P`=m*Gs0k1Bv!N>06S3_-t_lkW*JC?xEiIUhj|#`ITTZp^7RRN)drinLahpNdJX!_5SDGRi_ARqM4d?qz9rT+KYCjnaMEvMs7gh|A~6TImIV?iyu9ZgoZ4_whp2KSFhq#u8&lGvd~DoM6vc58<_R%tYABX4bJ2AJh(1nE-ohVb;X+?5sBDVM=Gum#y_H2SlE(7Pd~o>AY_SeT9Mc`fp^sv%9jA*JTiIq1wIw?x6*hH~H_FG`16KA&OtHxZOV2UFb_I6yXb`gwCEF&<=dj#kq^X`i@0i6N+ly}mwrLECFeHHMIcMIiAfd4do+cEMw7kUN5cx1KtO$qYHf$3f^Bd<sH5u;F>B=M~v(M_1T6N%(uaFZEJ2x==d8R^juTs~)7*v)H-1?7qU~;voa6op1MReEVK@8h&E3QtPi$WHph5=t;M)0FCv!_pfVv0}YPV&sMpyoF*?<&fJC*NYZT!=bz{&JDYznq%t(5%{ONvCUci3OLHNHsYzzViE&4MnRG;L6A`F`EYL8_t%5htR5-gM>>~o@{4v5ao+4zMJuiy@O#L(w1!btskdRTX8oUekUOe@+C-lwqRlD^spHf5T;}#)uO{*l#-z3`@AcWKUr}G4(alFb@2aqKA)+23VEeL$azK_4B-0rURXMB6&H4Zgv)uJH>h5C9Lfm>XJF=1T9q&$2qqD=SNxOD#o>2u7O?Kq*{eFZ^;M^nvgUgkgzA3tHu<q9Zi?jUi^xDB<PXfoJ)T2ptpd3GK?Fr=^mE@-wifj*p^pq56pBY-4<APvK*tV!NQZPASsRp`W|qqjVkL;Wl!fG!ZaPs1&ux!vZq;}E-Ij|mme=6FwF)|Heq`>yEhV=Lh_Ko&L!HRA47!aKXURZYD?>_-Jm?hSP$^%UF56oqNI^U@M0O0?L?d!RluFd+s3`GDWojjmj+O*$%>R>v&rG+_9SEWpb?k<1Vy~brbt3{lcLYrDE;Q?hua#@!5$u{$UAR-tVCl43tr&udq^)kwPSC@W_0dX|CZ!UczGtHcJ|V_p<y@c!JC18=q}9OTJwo0WMW(^*+I*l00n$`)s0%rcKwU^*YRC8^3;~@}EPU~zKIn^nNaPur+X~%F3UtS3ekT`w9H)Pz5G^%%Bd4r!nx>g252Q>4gG60|W+n3hQ;M1u>BZ_)W7oObB`}K=;ceAkhC)LA2mJm*KkwC`<)UnI<`mbUy>X*r6FM(<!be)Re)44eJ^Ozp;S%=8AS_+U6rP;(!HPFt3Jk-|vUr{-6(l-6r45~MuvxQ4t)aGk<x^f}GsI5Go}Fh<hijd5ov#B*C$MJ2`z9)^PEdZ491IeDFcz9>%X@V#u`@jfPpGmK0Eu}d!Ef!cX-U3fP2qi2ec!}(b!>;#WLNg?A?Bg$o^$VQ@K}>c<2jIV4``>r<3f<gT56gt|Cy;Ny>m~o?PX>+KvuUdLNqP55gJ&&CMa864q>c?8{r06Uw`M&QnckH9_*QvVh0FF$z=hr`o$+2QL;=F899lUVm<~{HeqK;yf2G@9&9g4cn{DsmK4~#eutS;8ftGk%IMIb>+2K_VW~Fk$$cz5+cdM0&M(oe-%O2Do{_`kh@QuUPhF?aeW>`nmbO_kxLi{3Tv5jkSOYsDN4POt#sM6}5g3!0&;wLlnc4_OM%D<1_lz2mjc8aIW^u5BDoha4X5SJtx{-~sE+$3Gs9L=u;!5N1pjjpRmpFrWE`3-zmDv<kkNj;B59DWcd6S0}Wgyd@HJvShxP}ZugLQ2SdcHkwP^`LsNtZs%^G)6XCn5nZ(B}=wV#_91*pWJZSGmqZ|CA93xtas4t$jy$M+GxJkZYo*LZN?v*X;ZsKi#$EOW+^d<U0Sy7YDe%R6QNGjB%Ek{Ee+S5Z)2HQmTLNfUr(R%uIOSs6oV#tntmKE0zBW*>j*b&G4&<r;F8qA<BX*SNO48$b&(4)iXt*`&3Op5n4&XRojz<C7|O*mY_+9xU$}k#1+Q}cQv|GaSX^#0{nlZ?-z!7<sYG~yy6?;=eb|d+`?|3J)tk|N})}*7@J#E21o0kw^d~P4GQtJg2T|oM}KhrV9k{EThNPpK)9}|CXb3n!}$PrwwjKOplE!7TEWc>G*@0Hak<qOo&UL^obx(6eO^F-jNHo~2m^X;-edZ?^9F$2qv4@t-F~~923}hAtcOte{NIiJ3X#7!<0Y1gZ}8q6mw`|t&fZF-WuA3{=Pn|aqcH$SB%lQh{(B&B!u>8{7NRjGt8jfD%p~cX7G4C_r|fckhA0%P0?Xr-Qw{7)MQPpnmUVI>b_tVAIA-e73fmk<vAYENZBa!!_g@JYT@{EKX4sK+ey|oQpF5%BE}+@0f>O%rTU}nBh||8Rc;g0seBPcnqfO>_Pv54I#~>o58kHO8ctpQJA3Ai5cw(v!a?77xgqL581OYm+pvFRRJ9%1uF=nPw3ew$Sy%0kUg*AZCme!=}-^bbJ;t$$(pgk3CVRu@B06X~FH~(iUJ88>lRtgUVOK7m1K?vSNwG)KZP!$UcOdCQS-0s`;KzCW$8#~@b_A4*4&=DLeBwf@5kwj==JGNN~T*<TxFpgTx8a@Rsw`D<36{qsD^?zUJ*{lDSGB!K8JN0RXY7i6V5d0d_6uHMz%RoMb;2qE&qicmCQ4;8PcO~x)BNfo77;ZN!5ciIil8IW&x)7p3JH5--zfG$*T7ZJyql|KV5jnqqFH;sTv~(~hH=TBU4xq^G{H5u7jBgUWt0=+>5MvsIy=gWph)d?PvB=AN1H!NPN>i>cn4^0R0))SenX?cK!q8u7zOJkrfe>2w-gxQ_@^nO-hx7D?)M`{lQo7=8L25WUYp+3@Ubk>dv}Bp}bO5~6l;2alq|@l(aO?C`u{V-SwQhw4WxGDQzq=~%R!)02eg^K3rSobg$`CMKuaq@8fPvpq?5p@mp`pO{B_*y&U;||3!HQ|QvgjO8dA$HgGfbhs5`CiX{N?v}!$e`7e8$C{zhZDP03!Yeful!$t&+ek*zWhr%^%=Ug74I_YjSZtfWzIISZeGxFD&6<E6Ug=qV8#hU5<7`C7W46OX(;`t$I(XA9;(iVQLzBi{yvMf}qK^e??rsou4ND?<s@xw_?%xk0wSKviaj1R?q~!tPtT8V$nWsGn;rqemdT&3vl;wAuA?)^eP#r4?g<4;H>P>iXD#$-oEj8z5kkPCLo&QEwuKB0_`+E$W)$g*jRe~E-8VXs{SHT*=#R%EMUzjKLMN%*;l6*1`E`q5p0rv=k`N|sV+P!TRkysO}*jz!4|>ZbU!;iMHXzVWWG85C5)7l0K6I20#u7dhQvz+k5CFg>STTtV@9QY=N7(Kf5g&Nf5-elc3)2A$KtJ;QYm?XWf{C5R0&u!lSD~cZw1uZ`QmYKMmbrK5I0UPWuP_r3yJx;o(t+kMPwl)E%`_dmLf>;RxuX(y27pGO#w{8#zgJ$6C0_Ew<^E_Hw#=-CSGOiU{J2X^0&7Bf+4b(^Prv7_s`u`)2YF!kUB$6X6T)Wjc(GId3Yvvd2RA#6uLaBIOjd?X}i!bexGf51!Uz*<p&9gq+GHi#kr1W-z<pw6?p@1*3CW#%7^*j-gxXT)j~;)jFZ9kXj(wa`-5g9^k28a+K!%85sMJ`jWKrtBpOa<mx~P@0ONA#F_FS$i|BoT2{I{}{*UYd(niM^x-3Cyu=J&{e0xomV31tNz7ugGCM}E(1zX%D%G6>2Ls3F`*tz*=7|(27&WLS+2-)4*f^A_$<5yw91Bm{@%O;vyFs?12S;YjMp55tHIECoJF)<QPw8&hzfOXj>3ZUJxhM0+esCla$lx2yVUB^siS0v$Fi5*6^&_yYm0Y=5>$Q*SmesJv>wh&9TA;27|ib7cDoVn?@>Z8#C5f{XOj@1V?R+W}_96e|pGeQQudXo|pbBZt7A^?)3^H-r^_0!AIyp<bc>$0al!>$79ise+kUe!b=%~;PmgS7vH&coQg=8B74*>j0wDic9E&)&HxT5Mht8^5v{{8T6yf5b+oM<u&Br`{X=>@D)1j`AzAz7hHNb;QsdCF|<G1~g&;%5v-zEWnac8{n4wQ7}=;=VEc5#7tF{i%E!tVRmU#Qc}sNrEVI{Be<@jfT1V=0YL!>0W|?_>C=ZH5g_4seI2)6cI+hVnSV2Ha#Qv`G?(}AO&}0PJdcnL2qy|B3Mb1$c|aL5Ae)!b!FuV43=)obi1K8mLvi4x;_(}a)>03{gA)S6E1y-`QcMiF0AeA^=Zb2x$xs)N%tQte9}f=@kdP2bO&<U<r00<VB3<4yZ=DK34SzB5y^)159#)W2PN`6yXW84T7<i!76_O!^goI>B3fktj6?&4!FVaaTM7%JS-bY)JFO7Pw+HD(68YP>Q@|TpzO{kFRFNacXa5JF<c@-CWD%x*NQc*q%Bl_uKRHjOZhv}oGb9(_n*{_uh%=iq<d-8=OK9+|WWy-}D^k80N6vXo+IRHD)zJ`Xzg`>7n(oaX^Y2f8)WV&RYkn@X@iQ#f-O@<r{#x<gq!g-V~Rji_ZRiNit<{3x|5f2oz(>WI|xiOA<c7AL0y%#&okK6Z7J5Sx*o!PBj%I||kN53tcOeU>)4lrQ<_TRag{Hc<qsI9}=@%~fy#obo7*J?-Iky&fc)Lp+aU0!btmDg!He{^(cj-jt>==}M*{rlVN`n~--Wq!?XY?Y&KIkCBAL*?w`{AB;kUEA*WUTuBNuJ^KbRJZHjZM${8w&pU~vQ6ebG#iZV>boy*{&dd#^)s1ocf0oe*j#hY{K`7H8Cm<2ZRa9u&U&}oGu>>bEZufC)(h7h)v43f*l}}RzssqusLdE_sEl!nU^{D!S^1r9+vpH^+nWEEHDfVsJRKH0kD)<ldA~I)FLt*998YSfvKB;z28Z%E4+D14vXE-IzS5=B`DMn~j4j8Fld1c3yxQ$5zq(tE`LE}-%K5%rOK#nF*6YEy-C8M876?=jMC_y_HzXb2Tus-SpJldA_g?p`8EQ9cuBo;~=Z<A>w*}knu(4<Muj(ciNa!%%cJ8YU-!c79_k6aE%>1*nnF)9>5dec(3@9=qJ&0I1eR8&*1Y|v!Xx5TgDmZk~py30CZqsBnPt@%<-EHPR9fY26RUohdiO><TcoYt*3l2m@2L=H!7{mvYWhn^~Y#fl_=y*EsJ&lX^GH4VO@X(;xT!c_~ya*Msc~J8t4MpF>4Wv9*Y7J$w^oAP*98kCgsRRK4!lD{m8x=Y=Z>Z~-+n0DY4$1pp<>hd}%d70(va|eFx8;t^+8X1u8c#mY0(^i4)&U6s@&TyzfPA2Y7hwSd0ut@4onpYm00{{K0yIo8Ys|SEknrI?Dd<VJtdz>eV%Me%+J&!FgchdJN05Y|AusQI6sIUuPwQv9-0f~ltp0j!1X~NU7T1X(DI)Xjod@(tKoM%nKoUtq$!KO-ASzxZ<Iu|}%f4r#-pCsnc@reP$0^nkFV@x@c?zDK5Kus$1aSr&;8<A2dm3eA5$%E=D7s9Mv!|6~(L(ilsw1-UJ&Oy*2al*NeO(iSB+Kh$akY{3B85ryp~Gv-q>YtS#CaKz<AMUm!zc%iur?E(Yi&MYEG~Yctd;847IGr)B|(pKkvt5FH9_(=7;93&00IVsc{Gtqd|@;{LG`e|u1&v}YRA|Xc86u}rugh`AKwhV5ihAVut)NZvo|R8pf>*8t%%tzw;FVkc@Y7R{irlp$+d!j00IEBU;rE*6pBXTfH)pUX&go$)ZxdI3lGIegvEGF#B>nQK%&6FfB+B#5C8zvmpQ-JMX<T?c=+>W?&xTlRYx5Q0-B9)T?{aON8}mRsAjiGyDJjH)YjSog<e0q%d0IHixgJ?aCN2;h;MBw5nLNg-r7TzCXwUZ)AccKL?q-m9axu>zUW8hL*aZ!!dq{OzZ*YX74w`iZQM-NH2ba@=?C9%MXw1Af#LDAvTHcmK;dx&`q+$7&mx@h)i+R>0<&rBl-pb&k38{GZwel+-H!o&`ld_J6z{p+2I2KZQBZAfSd|u(SKp9Ls5a2B1^9M6SJn-Th147PJJXFBnAN2G5uwU*^!XWEQr~C1qtG9YZLi=QY(V7*s{-9Xjx)z1IR3B@e3_VcydLlvbHzmntgC@?{FU#{w;#x-TgPFfe1ocSaK5R!eSX@p>X!SKH&$3VYGaFi%{rPw^3^9y4doQ+7`K4B_`D4Mt8Z6LTG#_h>+3OF7G5&hGG1fMH~FZzEnOE0pz4VmZCvHMk(-0Ht+a)}lu5_IsSa0_zi>xejK?ekIB}+Aly@|c8ZIkce@eGAd0J_JEddx6QDuc~W__o}nJ|Fgjw9U~GZ-%KvvP`b(V(|!Qtp&5!V42pwC)zj@oxdwWGXEcb8j<;WaFk*TogohMJ8o|j#{P($eqW(-Jy&wyLwsf?--__l*Q{ED4)5oqG$ubTlJXN|FVtj2l)-n{40SCZ(w8J!`*QcDNkp~YJ?J8S&743$JUp+xQqKdoHvnW{O*h>BvI2z4%XgEhuvm<H>4fsg?0D13VhajKg1fz=+%c;`iS$#_ClQsqtuJgq6{!*1ET}LGbAF5+vz4DiRHmxFZC6Fm$sszahMWOe=$-D3>gVknNqRdDIszhh%oP6e8PJ-;K@f8upqvKclx1U0&0AQJ5KGsOWI=OM>NFei5Th>xY#(FK|QCtH+G{1h(m$(ibbLTg*+&LAqN-~YvYrt@$rb<Iq~1jXu1kbCh57QnQa+{z8jxG-T`%wYeh<$R>^GO-eL!Uh44^-o}P@$AG&)0JSE}b@wb$eY49Qp!gRpa78qMtdDegf1=xKbzf;iNR$ao!q~^yOdmuUFcK#uJ096}|P15&@kRYgb9+67zH7yl5mI8Y326S)z?gR+`cZKAiS#(+*TZ{mSA5|7@@(~r*I2y?X+M}TF_|DF_*>-2l{q_8sRj;ON25XAlo|eVzkkZI+rU|UwdhVHoXP@&IPz9=}3l_xa7Ep%;)TKw)UD_;r<@f^F+lsXGDqHU_bL40nD5P0g!9>yE`3A=zJx?lMrSbjbH}O3S;(lOVw~BuzGi~$i=63#KYBUEj$!prXX`uZUfjC9Om%9KXhu^hko-Oi$tEA1YjHGKk#nPgDp^HCxhzWH05}(@JZcZcOeTYc>>mLf13<dSmmUY{O?nEaY!JZJfN}HTSXIs9c{~(3#aB3NsYCJ&?q&Xk0&+i#pK1@+n7Ta{T5W-Q2pQf|&n>}h+z8Vk>InP)^ZjmT<os?&QnvKCsEQb?-VxI%4;1zyz4e=dZGlNqf!@j?sdU_9{hZ^AUE${kCRzIW#B6;DhWdKTekNneZL)Mz$?A&#IrOZpaGH5=lhgG156L?Hp`SNkpu3xrvelI2{Z%}0vn1&y<z{%se_=-{%g63@5zdHX3nPJ)-E*%_Jev0+UYp1#BS|D#eoa(6Y702?m9snKzQBkje&c?H8Pe5;mj?tYC=W4LAFcAs~j^2+y<x{813t{N`1#p2w&G<Gbid107q@Ffu;0@%G?cV21=F%NOtV(>BsE2G;jyC&Qt9Pv6Udho_7?C~nY4eLtPG5HPE8oP96>ST+eMy#{(s!QQ3%YlA`?o^?F9T!t4ZP=9^#y{*g&IEORuP0hhjx!Y1uAOrwjUe)AkXapSnY%sbv{Dp66IX9=4}Oye7G%ePeMlw#@WUZOY%CJhuAeOH^ISM8pL`obSTd^*JgWf@W_k!QZ!tLfY)WZsDVmV$gr;5z}LCWJy-p*m69g#c<V8;hJ=d3ElVoc9a*>1&um2GV;BEYpC=S<dg{}-4#@^^XHodFGnYPoBGQqTdH*5UT#Z3UI5^YBP1t-J;qea*r51IA{G^S*6Kb4-1AGp#1O{C;JNZB6QdVcU4*w(4nny6IkyAo7v`Hd&1uk$y)J|xN=XAFyrIa**q?D#!g3PT4)Pr0`bLwCdh6pYibi#ieQAVY!bZi<cB%q3qnt_YIZRuN;?WWsNKgV2o9NXK5bd!jl(m;>MPh6$ex4NCtjZ$L0mh`T3EPf8zbAwfWSqnj^om23cWk)Qy0zs)q$eI#Xi$@A>7;l%CtgT}#yq>4E1^}I|8^3^73M&zHp}=Zc<&NHj8{llL(w|+Wrj?pFSUwY?7geNzE=?sbU&>MY4aLzl=v;0{fk#SB*mSHv*Y3M6OOFd9As#Vw6vbg}nGC}ryLNr5s4u%_*Q-8#Zq7eoX`zXwe9n25<j7|Jk6%suE=eCS@uT!;bTR?MsX&l!9d{VX2z{Y7$N~FVwLcWj+1^om<)9@nhD33~Onx*dveJ|l5k!+%5VK5HgKK3*qTjw64wZ9?>V(O+9ybMfE7=i`1&6FM4x>1erB(ypnmQ5XEzIm0p^Vn@4qS*`3%vL`Nuc*0&ES*e<WH&v0KK^j(?39GL=s@(af_Q09~`2!E8q8qtkf=Ct?4|kck{A|g9azRrM?*-1`6q39+lk_3@gLzAYeMFex1A%VJHZ0xRb7OCv}m*Os~g*1Jez4-9SVDMnMnOF*+?tL(QhltHsFYwITY`igMRURRQ9KjJ~>aeo^)N@qkgD^R%6Ai6nPXtc5PR%8H37d$KT75_94WR9{Satd7G%{{0PuNm34r9=exc!9qru=)*oTk%-$n5BLAv64kP^P^t^2EMzw0Ir?mM9}tXZK)r*bGq!;;>jB19WPCIHAN+{awX$+V&ZN-KkQSF*iuqP1UnN%PyL76eQ>=8imJG2d!vMHjPiuB-`)BKi?M#ANTEryhGAxIL)sj=8#CJ%EL`yLfU$3D<h0*l9h&CSCiJTMM7!QjLB%of+IB5)-KV#h2Xt;X`(ghZcEmQ48HYy|u*_#*hWpLq%<7X()lfo|I3O2HkSrZwtpcRGCH4l4IkTqTk&zGN%RX6x!=M|}uryl67r<174+3Sua17_8L#V$Wh4wkzPF(pVMxw^7hZIZuc4Qf}|AHi`bS<MrK#^|`64Ek~;zN%+~+NC!`0FegtG6EhV!uynj-wUHUMXH_)jK-<`?IqA7y8Wb#>k^;nT%dg5BJt(anD%eG1DIogBT^})$L0`e0Ujld%s;2Lq7Yj=HXM3o#hgXaW#WCIf&y{Rd$!|M10HZNFH7?1O9u;(PvL-DGv@0K^2o%wcIG8+|0rBxQ$l!ef^h))o6gGPd$Gsb^Pa^<wJ8CE7oDOZ*LZvu4*CzkGi%gvWZJnSBQ&Wh&oMELdkP|}i=H@DtH<Zg9;nbxXhr-nuoDwA;ZhzZKyX`s9sPI>QBBob9cl8n9U?&YB3Wd932i0$G@w%v?hiKJx_l)uAYyc|&78AK5Q<iZ?S5uxvXCG`?mgwsU!C{&8Hrd6aJ^3;H5vEXqnNOzqlOxRcnG6CVdQ{-#uA}pQR+I`)l!^&(3m5HWW;EcFI9~^8+%|)R!6CS$5Y#h?~*(KNVWG|ClE@0tT@+rYGPTr41<tFAo7|+%0f`NucP?51mU~rl{fLReBqviQT0}|VCmsFfvnNP6|q`vsl*3;g}EM!yn2Tnv8FPZ1$l#F!7BnI$g-{LWwJO>cQWBso5kMou{6t`jD8bq;;cDg1jS_`B(HB~BYFKBVOp$^$S$pR;M4(ycdy&oIgEfdp)5EjP8h*>g>gOn5+jXebO`~*VW!Aq=Mf^aFj?qxYY^p+BVLFXWY%|JuGwiKDf$L)RK$wf&q(%&2sFx#3C^_S!D#nZ#B)HD{z30qk|$Z!mxYfFc6l8OxpfxW*aefmD(3k92VCeGzJN$=hBTJLKG(DbnClY`Kz4})l!F;Bv-b?wBu{(b!(!*hbaMR&@V@(E%VH^n;J#<}ev)R>bMx=nB?Jf$`lO;M^$_sF0jsn{S?W`?C+;snz-A_!p^CpYoyx>g19$a?(q5s@^y<RqRyanofqI+-tE|&z_BV9zIKuo+!N_~%g6#<IbWGA)N!~*twH7<s+N~=BL1*?>GVURBzpDhpKpm2EbcVgS#G^_BN?{VVx5BvtRhgoUgN$CCWZs4I_h)*iMjh?25f%S&Jhz>JBbzwPO;aF-+I9{piF3r{rl{~!sQmfJ;x>@dZijkNfQu`3I7gDO6nuYS){Z%Pgqe^VjipG`VIk3!<FGLo?hNM@1Um}V<|n=ZW1sTNHL`NaQbTZI{3N%R&`BnqlbYl-dlM#^3=UpN&iNypYeFTIQ4vxjr8NkE9c+d6FcU*dr@@@?mMt_sOyCyRSvQ0YQWbL1(U0Pwlza~PKO@Vkqx|~s;mvo}!D(Hu?!x*_NP32UFH>p4fl_?}KM4S|Q%5(De(}0h4-glnO+S)#t!!9d`ZMlGeuUDJwI*hSb%HWUHBQ9oUFOtB=Vj;NM2=buvnk<Q2IRP)jJJI`;EL1QY@2ykHE_*8+Gr<;yyafdT!2%oGZGP32u7h6K^dJ#Ow4?Bm|^oxYHe##fhD{N#TvJ3_tKHt1-NUity{u9`|8#gqq%q}Q#eht95D~M36?fzo~|4hsYVPz1+E=0BO+celQ@dZ<}XZ$V<4jY<<nyFUU4pPfN<Wk-BiX2QdgjFjLCdU%VHbGsJ!D7sH3nbCqTo**{Zp4zztc1>3NG(E^XD^x4$4RAZSpf<b=R+Tc6HpZK9e-4(7<QNmt4wrppVkbi*Gz>@So@dTPKso_p|kQVfMeAUAymXGoW4gszg9yMM2}A}jl*C2_?fSrnl26RbUXpyD?3gEfiTR>XgYOfw4|#Q!Slx6$|YT6Vy5$p8{hqvvEm;xN%+=R#*xEvQI>X13w37B@<3^4R5?k?ovuE`2FOch9(va4OJiDuAt-;A8$gNGKou^>wShu(kJwhc^lnLr{>sieO@^IHtx7Dbv{W4zUt_fGXpT$pW3Au`cA)cu`E@Hv;JDzcPfBXbV+rTx90=-H0Oz^VRMp@~*Ca+EhFyU%!9q;a`?vv>8X{1$=a1T)N34Nd?~e5(AJ#Q%`Z7>azM(9dxlLgQU=&ZRI@5JK3w5IDA*qCtUF-hlt+$vg-;zLEvO3W3QQ;8b7PKH~yh=Q;$HmA22+#O;CMd!b)V8kkCO>mTFx&e-0r6s?4CpLR1hzj-jWwnuu&!uE2i!K+eB1G4K5JXJN(6f+mT*ids~IG@SJq+nWAtMqb2$fY=Isd}7o>_tC{mKHnQ<hD$gm&IlDyrgXwn1O!=P7W|=(K6x@Q@WTpyuYzt{k2A`V1uP){UT$ATGAl2xn=rwb;{dAXSe0s<aY;?}3dK%Kb5UD&0H8S}T5Babsy=TJMJ-E>jMap4>J0%Ehlio&f;~Kisz1&M%Jbuan7zn-nqdmTkNtTe)i#hB<l;+$XaOE2PRND$bdi^>;d8cn;e@>#@_>py%kzU&-AAXI<PHohUtZn&mzxau3`D8*=5t-u?Wj6}-ox26hYFOV2?SJv_%^vm;CR`3FS1^%1?3xEW}}D(no609KYFOF=DO`J=D8KB>R-|b(VDat*Jm0>q(vGz4q8j^{~gUSt5JM@u>qJds(85PO_gi_qupe$PdQHZ<W#ArM%H*K<6^zqq$&uh2hbdbG3~fPMwgsl5I~niwe!7^Kqk!@3RAGTsGhyLFCrOKCzN!Lmt$htGDnMbLb66wE~>Y}4)Re2!p<?hl&pk>kjS|#Rga7C&dS(o-)d$jIp<T1Pdxn6q5DQbRO6i<m&0V&_M(w?QQa+W1<Gvg|BzMuNdGs%4vwx?4)Ij;HWK;;0jxu#v}6oHjbb>oR?<krw_WiXjBIQ<EdJ(hUMNUx3HM-AbGot>P4QuI80|&`tcAU3n^|l>cjM6F5gqQ1HypGw1S3aa$*6`@j#NT%P4l3eL-Za4DYmx)#<FZ!V$vd2j>pu$?K@|?CePJHpZJ~!u<AJ36iF~~-wi)1tgz=oDb}qj*L2s2CD_zSW#(nLaJn)n;j&$Pq=c~{{Q!2I4n~|{$C`0!+4?PO2k$yxkpXH*Fz<S??KhgMs}2=9-dzrOLVAQcTKATa*u4xYtXe-CKL|nSJrBcUUgMOZ=DQZ*sJu~G+l#*)P@t<jKwL_+)!BXl-6WW{#4H7TFp?ly)ycEBc_r#DaCY5-jbdTQ!PC{Ce>~zQ0Lv<mN^B^Rn0q{CV04M{ro)n43tSHl7;MsZB}ye>-bs_(zEMDgxw#-ov%eGA1%cw%fFyxGT}>YKYETsvOA{Fx)~CGh9SjJhOwt%A6sW+lbaQLD0F!UgXnM<B9cv17bz#S_qZUgRs1=U%hA=5o4e`lP>Do1o&a13&WCO|ApC+o~+LfKoXun3vGBcuS&J^e9J4qtC+a+~3Q@8`-(RzQ>Cu^n7J9@0kgJJPSNjl@ev{75@U_3IqdQ|+#;_BP!Ue($=jKqIL<#gaePhRSTxeL!ifb4%KQASoEJA$=BM)BNWFtp3?+S)H#A|e1(M<Tdq_btCFfp4-A3Jll}Udb*+=0^s}NP?al<3C=%S9Br~IYtX1(t7wKq+F4@RD9;A(o}~+5*@V{Z=J{TsP2%3ZC;);*WZgCTvX#CI$@O8yiq3e?8RS034<2*9w)TJ>zhEs7n7HooQxn$92GrY09#-#nN0Sr>-|RrR8{Jg$hnf)VMKAyx0`Br)g;M8dCh@j9MXsPa`olz$Y`K}ak~~R>RAV$UoJ9zHPG77_f|p%QVBU3K}O!Sy(Im&QXht-o1h|$ij2)>yasoMHPl0@Xec?2k(vNmWh>oWWcm8uHMGO+kqMA23JFN}_W#p+39aQ?Ike`5fmt*4H<Y+1yB0XunDmN$_uX(v{08zAMVbpL!ox^i$oZ0Vs*S_*3=eT-(7c(#?7y1!Q9{&vC)9GOIyAC(o)apJa(-mQG0*z#U!rwxEb&UDkjJ$N`AbJ+uUNds@5y@AJ8f5k;ltzDVgAe#U&PBB+>*$bO#y1Oyx+u;rD#%?nP4);6Tn8&aRgwW6ER#RlyjFVDW-!e<(#v;CoR8I6rNt;`Zc7g*leXT*f&HJKZhB!wzqK-Rrn8YYLm+FC_HSFAj|MBO2YInh&9}hSCnD=Cp5{BcOmWY6JtPjT!Mw8am0(`J<Ce1mP&8%m*E;dGB{~C2S#B8pz1&F)F5RYX>_lyU`(p065}lCY9U|OpWJ`VF*|Wy?T~qD17W2k)>s(L%2$_mD;O)-&BgN0@wztRjYdz<M|3!+PSJg=wB@H&3{YfZtc%7DPpo`TPr$ADn&Hff#uYd-HQqWfrYg9C9GoLpYItmY^xZz`cONMeDJ_G~X;09oH7(T%i78O2d310UFU{LQP%Ar#SD<Kil3<-^JrI{@K1Hyoc#|U*ez!HHA}K&b%5I<E@%E9ZqovKS4B~z^xzthBIviC;c1P0u1Dr34fU35EZ?tPONO0WRTrJ6CoDzo4aZw!s1VDt2$T|jvMOG0zf!dms$F{#C>@qH%;9|DUm$V#L?n4XZ0%PqVw18>A8^JwAP5u2UG`E68{fT}U7@<l1?!@K80JGD)h!avVe^lj$B{T#O$c|a=m=r}*@vvf16QVrONMID>SmmDeZl!Oe0iY_+5~>3=nJ4d10$=$V)X)m|VDqRi1Hptw4xO@-BRIpdU~0&rxgoEPx{7zb7{i(nplRNS14~0)D?+a>w53KCs&K;1@ysYrFvRBhOM)J+<CLU`iQ)^BSb-W9JXvD07bQ`FovNxz<jVlHz*^7YZ{R7UV&Ki(!}S-~)0Lniy|O&f6V^j2J(vGAkI3x60&PA8G6>hZD&v*@XRwBZfI{ZO(|g6j&nRu>kIdv;3-uygLOs!>juSyIdVz!Q&%-ty1Q#78R_uG)MDG9j3FK6yV)N^r$pWhqbj|b8n<oH(roA=<K1ABp|AnK&S0nbxKOne^X+VAj6ZHKK$VO-I)Bh(G=3F<0@3=lG<;}iHH_+&WU?~M6C2L~DTn3HdQ1U-uz-1gYhnRV2O>ljw2N)=Z@uCk;u7Rx$Cy1Oyft~2-3V$(odej$6n9<8ta())1=?SUr+Jf&zc{ox(8qBFgMp6OFVgL;Z&JtxLtlfl7EiUhqD?-@P9*qoH4H<n%VWI^qEJIW+%*wuGlxeBgDto8~-+-qmcnl9sMoGoo6@P<y+@e#n|8WJ|c{_x_?m(>!*&^$)3+_jTH|DK-tl9bI{T`x8kr2Y;=MJ(|Ypgk;-*ilSyVD}>;UPWPMNN8kFO*Pt7Nb$&m7Q2@oj!zKtpYn7ls$~NoicFIuVhNDvOs|!VM2Zrk81KEi*0Lr)l?BUJV)|)TEtt<OH*oTKJ{Yp{6ieRl-zQXp#%WU2BZFnMe=Kri-LV1X|_H?#oxCsmWDOOR@)y2Ms6??=4mDI%yiXe(hboqX#kmwine%eFZa9ra#uCu<`151+T=W(VW7t90XLanHV&8*P5B6hrem2^3RQ#w!X}BookPp0txizY1v0aUdTZ|;SWLr9ivDE=9Rq4>OkYunZ}_EH7f#OCwakLL*T#f6cfaL2)%g@f4Daw-I&U9X5lX=CT71-U9X3IA;)dZ|u2=86w$-sO6e}I-nV^72t664IEHn}$T}Jk|(6?Fgds0J7=M$&E_mnzDBe#6(CfK@c&l<0nFQ}z`YVCN8>^f$6;Ic6f3N&BKPolQ|s-1EoR9BC*&WEt%Hw6z35@?d^*uWpj(k~Q?7qn+b-@krqex$Z#wj>S+2rJsS>z-k`SSALi)$my=+ZTk@LSu_W<*TSj$8XXcDLB;;bJ&zC;7@-Sat$3pKk4nmo7rRUH2|uh$aE!I%8%}C85TJ(xVg+w4pE1G#DUtV4NH{I)oo#;Ggrtk6~OH^%FH(GUC|`_%_r)(w{$V33CC%ZWP;DB2W9u?We5m)QMh6s6&V1?4B7470?dAvOUBAGw`5!j&Rm~Gosv^@_QWBpC{iI?^K?T@v_K3`-5i;>B};WR%CkKc0-!;8MAq4ewbZ_lWm)?D;peyu9>=bfy4xQc-pbD1PE%M8HH(E1B|6(W2F1FjM6Upn5^2(7;Mp12N3Fi!-#=aQsdiU*D+piI*ItP)sV5_8D32ZBdtVtLSi#a0E-zO8fUhfJr4-RaiHydO8baa5WCLW32n?e^GX0zrw?abji3-gKHlG)J%Fy@L2BDgnZr#dtAfH+*H-oc#|9=7bgus<|QP6t!(N>%Yi+zBa$aSfsvUo2TDBQ+aFiB-dLElOgzrDXFYu(?|KV{7H&^b~l&bxdN;5^k^+^X$;mEi&-?$^{KoOHSHV(jv1`!Up0EK{dajy=5Etu~L|cr7DS<f4H&wwj%J&<v85AQtikLIqOs5!o!g?VcSTcEIcW>QEWf=AgOktnQFiA=tE3iuYzu>Hj5e6B`@=56LtYVDVs*e@x`EJnqIyQ9=O_rn+ci@7z)D>s!cikDGyzgLLTZ2(G9&OFG9V%emv?8mdIZeh*4urL6H0#09<9U=O#%O4~*upX%aG6u0ZPivB`c%>}A7FNZD)&4Uvr0t=Tezk9hm`zyXlqL*2jzS5C4D2PA)sj-@_Coll)R9JG6F@{>|T#Qq9P6y`!XUR>Pi?<DBDuBNV>4dRFZ%x65(%bO;vMXzOexnokM4)h`@)Fuxn!19jg44PBg986J)QT0PS{f07VsENH0*kcrW2J19(iX<NwtKdc!Fm&MrsI43rSX^UepNgiT<Ol^MU0QS_GKGb1I9jq!r{_}gJnE5Q_=H26(h-ZnjZ?1!?ipkrz`*=CJRs*zh;5NWQmv7e7Q_8;*U&P^zu8Z2URhr5ZVO#$q5F$P&Y9wjr0#1g6f8nTh^LnhSp&;PzjP(XTpeZ^aYNPkk%;mq-coYJpEsUp5tJqbc~6;ipHt*kP#3KgD+!-g_<YuO_osoc6|*7mmD&P$iJ|<0svxF{fJVvcKZt37-|4ey|R0Fa)(%_@J`cPpdDl=9$1Jm0YQsS<gz}f-=DsS`Ix_VA<KTo1KrmN%C6P$Kg9Ubw~;4f_ZC7K%^t)PNuq6v>7xpP-iF!DGTqq)z7fZXiiU~7Q(y)i(Ca>ZufQS}X;5H1dRfaTd*PIU$D6780z5lk7uF@XlAI>#a!PezeN9nz`S^52!7!v$jVGRBK8~A?eq6vftGpV_>2y?R1FHdZ50Il$)5%BNgU=<&EW(JM|F6S>oG0dfIy-h#T{BAtTEkz7mXTJOT(68<IPZwb$S6UIpEwP~flzYbh0>DSc;lEv%tK8dH8ng>iEPvQn60S$h{2UcW9k`xrykS}9qUvKkJ2=|Frb1;ASJm`qIxUE<7jW-U|K@}b{kn@0WTt`D9ZD{>p15E-6(g9k8hc#LYHIw5}-m-$_vUM%-GNP3o8xB1A=-^;}#h1s>F4BH9w2sHjy0-6~ridjeDZZn>;Bdya?b(9qj!%DRaEn&_Z{UOo=N8aS?nNqr-#s#+7&x>ZJ=5YobW)al1)i%q6qZtmUmEzWfa%Q+Mb$k|d>c1T=lqXpwIsORmIF#u8w~1ta952gi=fxC#f<{s<^4`%DEvY~Oul1@a>p;!(2U|AK*^o*E@~<_Ltt^}s)HyO{(E162am*<M^k7`eHkBv~S*7EQ^=ObRahd;RhMKpna&r_y3}{;r?dvR{p-XG`-BtwcH6JPI;+LrMG6+Ti~>q9*Bgq%bG>HZ6o@XMHwxw94D5xck4V2gKEoc-g$viAal!Jt7Jya<1qJxn;bJWK1mq-6my=wbr<(J<=IGC1=>_NVi~<tyNCg;b;z#m&|AL4#tgFuv;nrDRlI3bua*p2UYYF&q_d;0cV@-%d}B{R=lwB*y~=;kL%_(rE7<ZzItptQ#TFqtX>OvslvP%qzhLI%Kr}IH{I}W!kO-v0QZFN`s34cqPie%NBKBRc<+wba(5~ynm<@z<w=qb32{<&rGYaw<3w}^2<^k8YFFvdY||Q+3tYWiD+h1D2^$9}jL;_@0PQ@?3thPTmX5=sf;h+VL5KZFLCtx7448Y({QnxPlA=B|Lan^Cn;(I)MT!HEPTIAKo0}ILW>a`%47H;{vA9*Y7J0$HP&Gf;DF6WI2ysrli5@8G*YceR8KYOwnYh(N937UpRb)&#@Vl1Ye}_AXXezchV)za_{(o+oWYb!$`xl4F_6i|Wm-)B!3qo3YZ&io1tIkmiz}zW+=*UAmp&If2Etc^x(L1fV;PRyv7wNqIVJV2w_lT^N-Q0{Swl4%=?>)+l=Ma4jD&3fCC=If@gGaNAr!eig2Q>~cd*NF8L>W$tOzi>l&aS3I3C<K9iq6=NRx<l)7K|zj#&wVHlfsuYqZB&Ek~>*d3Cderk{svcc{RMaM>$m7e%3t!QIpOj^D%mEU;ds(_o!h|9{W*=>3x7@6o}<h@odL+vr<e!v2r!-#Zi}o0z?vLo#kTO2<hM%>OiycFns_;>!*dHJTfxz>Xb74qS;S4iFe>JN_g^5SdfW&gGovpu6)oHhFVpRg<;iJH?nBZ*t7&$76(A?N=x#ts5NAy4k#+;&q%2Hg$1xE514kvUiB@k*Etb^9=@5tyN1P%D#%4ab+}ET4p^=9vMZVxAPooEY7KxG+n)R3N5vbFtu8(;teYaUBTVZ@uYe`nTfZk=r^Kf^2UI8v23L;9(Eg&?U8&RL5q#OOS-DxyVtMDEv+at`BL47|WLTDo?#y)4Zi6z?tCw4AWDhZx&L+Ix0cQt@2^OS6SC%!G)zvvLNXw-c{P|y<j2r^}6DQauf~hUMub{s!ZBmWS;E6kgJ#@&xE&<+0P$vxw9snlsTEkHy$UGbTvRcgx>NDCxy3cBip1QJWCyyY42*QroL@EEG<W);y`JGiyyBnup2Ba{zBdEuIg2yl7r4*zaxU!l8)MT=9tMw}PbdGk69Aa)9pA7r&ghO2_kOvl9<_hT|dfu%vb;1LfLCNwflOd=p$p)Zg|H+AT?9yGKtN72k3EUD<X&)+sgpM@`+%8q8^`NBLbyLYwJ=dM0gIv<q6J(n1-f}cfXUyH{E+#7vPH*+;mft{$;ARPSLNKSAaGD*h(`H{FMEfj6x2Ia_q>lq4iC3%Mz)$1wsZP>_msl_?m6CC$Rx>c_7V%-Gunq!DXEW<X6CIIbo7a$j*FXowGaBNYl`Y><Zsx@hB3@k~QrZcMuIy=M;Pqg*CTk=N`BQ7j>%8`I?sZoyR*@_T7o;7dfsMXl1QEv~3O?{}5<-S;)V1J$FRVP5mfBmd?Tqn#0*%aZLTyRK*=#W&6+2*|z2LR$iD8o?csK&g!@~qY*%KOOlL7|b()NNfJ7ra;SCNXTw2g>_+N5dxds(NIm8nj8zT4*`%0l%9gF@Q@CHBmZhv)KjY69~~R#Q5vPtspK!?I)y`bnfjW$B3O;7ETd9)U`~kG(POQCc~C-sME-#NveO`a42@Kx+2(xmfxjS)ubLd5iQ=qe8jmG3D42EBNKHfVh+ndAZ6JJs5F3X8QR$shgy#qd>Q6=Y7?kwrTV5oGb2~2K8bT8nFkh#C=^S!}LP?fvJNyr|oGe7j5`dzUsP$HptdY+CS@w`+I>&Z>WsuJ>oI2vP^9pG@*MaYMr|0g!=j}G5P8ndX|DZ0I}^mb3NDz-wFSFeuIK_^<(_BuUn}tzqi;KF>OT)dI3Izw<a6#g=hS3g1g`)J4^=fM%no)M7WarH+iBp5YQgi%S{DN&3Qw-=AD-(!9_hzv1M39ooM&YaSB8RHO-9ZA3kE7Y+xXdl_&rz>g48wn*`$XZB|IVD0I__dwy$Sv_%B~N*7!b1IpW&C`QnbXxji^nZ)tS9+G{aPNIJxKY;cY8X`;wiAYQe1C~9a*-X3=s2Zrjr2zr2Ey8CnvUYcO?~Lf~BoZd|#td?`5#;^?egc#NUILyG0}!x*q|@0pCstKuo)W9W)3HDV98Ffh2M^9=&5A_C!ep5bD6-5ZBS|(6(Bxhc%|<t#j0wit2q&BqEaR{HPY}|&tPXUZ@ZivZT`CleBQc3}vSFI$qAClcL#HyaMyk!j2DV+BCnH5lFpUvT$HKG^8yfaKa2T)w%FsBW*`QPz9Y>Cdg#zOt*-)yH6eA=nGz>#hVI!Ik)wNyKM~t{*jbI^}&9mWj&}f_#)nXx$(oNOTj94WbNBbbrK(SDCEX)QJ4f<OOZ`FpTz(^^dqgnA$Lo=dPAPA+<8BmBB8PF?%0cB)FP=vDsxs(!@+Vt%?g1hwi5Czbb-7$)js<rYNVD6F(E4pLK^bP)RyR03bb0(yV^Sd%<?JC{+m6g~kSocS1V`x6+Cy(xfNx3`^F(@3(T*ovoThhJ`*lXp#Pq)%LM%kA3JFYIfPXCt`Ukb<SJ!hTrf-~W+lY7nlKi>LX`L_21pOvq*_I-Deey8SL3l8qLk3A=t(rn?h<4JO|bmvc5M3Z^dS+6c-y%2_Y6vFZwU-Nn<0u(|8Qdauy{Oj+MN_wYkYUy>f)@r*o-1_7HNz#FJTG@#4Rx4j(T87`PoYH&gdxf;_(<>Rsiyg=5l!Hruf*=dzyL*-DPOYRsxb6@{_wTNB;s@-zon9yHDqqeL4Wpr^pl_Uz1@yqrw%Ai~V1Vczii+$hJNv{IaZU+$_Gypja)U;x^q$ixkE8c}Ed6#Wea^RyvF)dt&X*l)_RxR|fH)unpb`)Sji|KCp7onPN!E3m>hx@-jr&eJp+_g(I;*Wek0@D*_S{)ow`HM-EbDSFB^XHLrmfZ5w~p_7N_L+HPRQ^;3-ljPiRrx1?Y$kB5h0-2^~!7Oq}86#a^m{-<&Cz&x9(Enuk~H@>ThX<QGU+cy>d3x8N33&;`)=q(cVXTeCt2)ln+T<({?Q3(|9||XlKgD<9iB+6J{EnfUci6L~yo_-Sol)A^_sx0YMreE+a4?5>ST}-Mb%S$iw$Rra~t$u*`oC1x16L29iP4r&;sGi&%Q}W^`zk5EveP1Ixo;WK0cwFB%>(eqLT`{GAqBP9zT?-231cA~KS6Mn9UmE-Qntd$`|0T7Df(bU_ZV!=di|Q(pOT<dU{F7eG|F34g4Tsz1FF9qF7CdhuE)iWi!A7nHa_8XycD1`=3M4<_h}3GX0N2Nh3c0z-^WFNRsa!pF&(V>!vMo0wdw(v(_s2_{qmkn_TO@k)<+m5MAV3>aec%;X+$BA(23dw`yY<{%E?3qz!j&M#nydm)~t(_OvHM$|B%0|y3(5(F{~CRv;uZ{mGAi0~l7gM~#`LV(!dQ_e&u)+HOU`f)UQt_zQ6I=N1+5}s%}3E6~Lcsja7lm4UBrHmGP{COqhRL+m_-)o6w+xK7}dKf=R+v!u02plJt*#FguaedETuhfi@G$Pu!UoZBEsrW3l1ALUO-D~%%wAFoctHp|o-2a=LH!E^>&MPLu$o}a`E28@@fONO?>u>WyEarsV@>Crj#;Y*U!0S)92nT}#0bb<5=@AhO)K~}Qp`+PcBvzAXI-n-WXb6BbokrP!g%XSe7Ca=_FwVxK?O>i0l&Z!NYekhA!LE&s4HBA7L{p-<Dh?6fq_8jzNdY630UPGwfCEYl;L*AWt@4;uDc)xmG7sPo*1C;)AJkK?;kMPU7mxB>0HHomJbeP=-9}7Wqg#6I@Z+>T|KfSg`mB6?qr0y9kXATvY=;i->shhCN~`U7)*pIhl-6F4ky_id$_Y33`du4D??1hcv5v<0H|w~b)7FYL#Egg$Ev4xbHu^t>)}^~=@!vI2`t(s6>+EgojY8>sB1H<w(kg9fPld>fs(%OSETdhoDg%=xrk?|WOtM4Iq^+BnJo+ZCb9c^BMoZk*Hm%p^y{0sKX-8m0uu4CUD8oV7apc_1(IDCOw(Zldl3$fwZu;*<7A?olXw_dn`^d(wB~MMI_vU-iqdwfDc)A|b)c8$`qi5*(D?zJ&NKwWrr59<9FUGk*nTj?|C3Ml$D=b^onYxgsOaey>tyarmQqEO`NfagW$XFGIx^Gmb@=3OwbhNecqn7t^0$E#>Beni4nv3Y9v8$(S>8<lcwUIPc{VM803Ae3MfpE*}TVS@pY1=mVE*MD>WtsURiY=*BeOIt{pDvX%Rg^^+TGe<-UV*(&PaI7ylAMP{{%9I`SW3i{DE39dtW95$L|rL;JrAZ*QJ;1cN2e~g(JqudPyLDU-I=2(YbeWDR{6+jB1dr?(K<2{0+XW2(P+XfoMM(Dx1e4<Bhkk)r`x?K)14p3y$y~uiF<8fCSttP@s)08oS4>lFMh8WQ;O%`c^$X=Q(5no)G@9ezq(`8Sm~UXj~ZvoXq*paU{q=~c!r!VFH_Ddonp*5Giaq%ZkU&eJr&xTwwB815Nj%fVVRyH5U6FSHI_fvtMUj4gaMo?1nR5%<s3N(qN3>|L*1uuw!f}ixiKLSq&u2O<gKHgeGR+(lFeak$PHm%@5&scU9uCNVsBGRQ|@efKc5n#Ovy6YVnHn`O!Ss$3dzw=JKKJxQu4*)<9(gNwC%O^x_h?a7^^$Q=)=z;M0_v+W255&B4Yz|vE#bPE||zJTxhK+)iieYytAhks`8Ob9Av4NpM?drD%?|%GspYX2~ZB}?B|iEsL>u$hnI5@6yLMCP&n(RwC=vFpAMyzur#^!u6&>JYLzRwA{pH8wy6bMO6mNIuYIq@bqMva!|75ONjGwoR@f~T3MUo+A6A)rFH>pKw0<}(DF~ZUgySQgZn0p?N6wjR5-!uC9A)H~ePXWMJz7n2n@lDj?;}RiNrrNAZQp4f%IdnHn5j&B&xjwp2@ptw6%+s<MT4VNNEIp~YEp4gFMR0z=P9y2BK47x9tk%kC{2++6lI^QGgoPimSP!Yymm&Hmr5$H{I@t#_uJmoALV%h$y*5cp`L0)6L3j+2zn0%C0lTHhZSm;=PbD+Q;*78+cIp6FibiJb?oktTu(M_=`2;H7kf$)AGR;;;!67Z;C>X^eo<Fm<#}X5IbdfvDJVFZX9Ggo$lzX_lwuqP<Nod_mOZPa(&v*F|Id<k(enoCU^%7VXSqrx`p3`ml`WCy1abmxwUs9P=tN#*&xG|o$|%nA(uZqZNmI*8U#dR!OL&3ue7Y4{JkKeVlL%fwsyYT0+5f+&Da;-B&xG6QFzZDiP|mNmcb8Z%si`UV>h*}ads6fshiv5vor=0M)g=O=X{dDA__3M+00M(R02m-9l*q&3U^E&gQ5@+9^g+lH3{Zur;ZiiD0x}9_oKXaU0t7H10|){D#uZqZkMzsnDiZ%!w%`u(>J&ir2+F>50eHtKp+KQC+=eNnC_3bEq>m%Xw0_OmqGCyPoI<%JAWYMa%5@|WWn#oM_R|b{Yy4_%n5VP5j=CsaS%`u@c12;pqlWvcp2H%@Bw53Z86?2I+*Ee*$DxFKa4@dfT5P7kE(>+e*#iP<?YJ7a8jQB}-64@Ly#3o+t+N0X=~FOsQ!p$&B3u^VKM(SPbi2F=-W9AEH^m!%WiGJtNfXV8c_^#s2qDo%tF5X+=Jc{=Hb>DatbkJ)$xRlBH1NqgS^SXTQwXc{djfnTgoUhFVY%EcII>~n92-In#<^bSFQd-AR5YTLp1m1ej%g^Hs{;Z_tXdo!gL@0M>=%&)n$RQey5ZdtrTX;c65Fe`8lOVJ*O&%d0%fHc$!GHG%w%1O-D~(!knYyxIC8o{Se$yCvr!-lPr&}-;-h~MwP3P6c;@bWDw2o;VBEL}hhWvnA!M-)C}`B~;)v%_(N3bnQNZA`Q&tU5+ZvZ{L)9aEE!D3so48>Rkl_uslU2=hcaPh#X0ZbsJKROhh-5m^0W|W+$Y^+|)rm-ktmI5`lz^|B`v67|MM?uU;!8C(2QXqnbZ?EWh^YUeY{(cyo#IkVST%zH&wp7MfiA8B9qPIV28G0r$Q1Ny-BRJL;Ie|6``}*NV*B;3(u2($9;8DTpt)WFyV-W<AA(46Ey|KM#DVEY>b=l4-O-g(YW+1imuJTkDW($as86LBMCy4_M5OJPOp0Xcl<APbr$??E<w3gdL6gTU2)z2j@wpCfDV*eO_r`wE-L{XKr^iF4OxxkCnE=5sHK+R{a^wa0A_Kn^CM73c>W^@ks_d9z$$tehmJcrgD8J-$j6wjPV-?ze04Gfzo@sP#mpb4lnY#TN#<<?nnS(@2G+KA+X<bgwc>`{Wh@7i7*}@<=`Ehz&PzuA3b#UG^e`z~7H*xS3lpzfwC;ro+DE1A`_bjOs;Ra`=_HhslZEzl`V&z3X#9p{s>Yt?a^XSHCw61KghFpGD=Ek)i^Rfv_P^2a&j|tsHI7=apS?bMVu;11WS60&PEf`7mN_NyekkY0mr2iWD@hyok*at>~RfpJ<Ho?K=+3dtJrZ0s>#g#D`F*n}ut-rVfX93#+K(-d)Z18<Ub?jU#f{YpAkq~38SFcp(WXu)_v$TJt6Z@_KYTjBghb4@wOtPuo?Z0ZDxXDx)l>=a*ny;Hz#9?Hc7$u?aioMY)6e3ux9RP)K7HKfSDOjM<Cp))2H(S&>VINW01!215%M9@r^>rkPQ7A8%%RbL7bz3|KG_Yo8YcS6sne-UUhPm?jDhdweNoUF0i%R?9{aw_E^U^i=Ua2`YgI#QaI^P0vSto6Iie{9scnZ|m$Vx~<yR1dwH8+8b;xg^6#CA=Ufx<7tVU*Mbj67Vz;tw(x=TI~2O(whdbJd#EM&AH>xDWkP683+SP$$;ZWLoyqk$n*$=ktm`oJDH&kU3(|bV(^XD4Vv*ed`DXtXNffxO^PLAr%aE3J>|yMpIzP`1FK=1Da5@GYIKQvAnzH`zj9}6O!u>#)WzYYMRe5^1;ZE9Jf-xG;|yML<0~3Hri)iX1`E-ssSW`{wrN(Y-#Qry;JfMZg}J~m!V}E72O7FdOQe4CaG{5EFAt2;b%kgk|6a)q^%A~w9-~~Hvs57yCrh0@h<Gm%H^`qS{`locyataSZidkyUjUr_~*u|hJ}`+Hj{Tpcm^?rGs!g9^RQs8N;!YE{_pi-Ng3fd5a}1;x?@W)p%DE>365D#z(IG!Kek+qfW9ru4I{#Et@7msjAWAjNNmF%xM*RA^;HQAl;PKxhCgs7hOD#~p{(`Y%$!Bxo$KZN;1fN9i^v!PP~*2)*RjJ|+2WnTLuEK7UO#=)7CE`kUz`lkgs-~cWkGtbDcw*i)lXT~I)a`J*913SVy-Na6u5njAI`B}je&`*>|YZ#Px~6!sJ2CxdqM#)2(W8`yYyRCG_&9Sv9I&6E!R|#AJ`@xz~g9}v$&~q(^07zY6{)Ne06~mi`)Pv911s+V6(Yc>{16+4s0<RGMg<S_6G$0c^?S36MFl*gXE0nq})oHuj=cmqBr&1bLp;hY^5!kHM#i(G6{_Z2vS<^_`4H{mDE7!FQ@Li9_AU>Y6Xcrh<$99i+og*CGzt|zS^!>jH>5ShzzQDeYk9*wF<e4#1%_25wGJ^P~MzNsq!~~%+>NFU6F>{W<B8gw1~6jNkox@6zh|U?Vum);gN4($N3pQ=`)p$T$1#OrDy82;9PD|Va#l*tC}-{6y>=EKx*6yJ}x<4ky)-=bi5tZmFpqOjv^kbTz4fN@#y+ZZgr#e5b<*N?2^IKcpw#@FTJah^ZR#wm$Mb&R@zlml&Sq@29UbUO<o5u>IysI)3yD1@Di<FS#8*<R6XX7VI_ZS4At2|Xo%sQ>PHc^^M#mmVi9Ngum+~YD_KAz4sM@k`|EAw?&w%|2cX%wp{+KHoLnT)6Eqdg$}<Vf9kMV5-zZ@sJXx8nUqW07z-R;~Sb{*BWVh8DDO*^4)UEv|O3@lPnkwqrI<(Bh%tNVp$6vs~v(cEni`u3YR0=>QjiVY^RZTO4BJl-K`LNI9>cVhYhNgv(hdV<Bs<gr8xq;VWNy#Dp;eT1PtPj_M(DnaV7lDjiz9W>GFc61d#*c3IQC)AAXyu(Z@{Pj?2$jP#DlY3ajVOCxXlKSzLQtcbkq7=8SuvCipwTeTywRMhQ<FV7;a?uZp9c#JKD;aK1S-^#ZKbEa&HBA|4}Y%%v@yF*L$@>ZJP7YQAwu1NRW;{-@w!rKG4c9<k0zV?k7X~?Lp3T4-DEY{Bn3v0*JMMRNZ>b2?L!k^`3IteRoz3^_N#lkz8cx1O_3?fkAi-gLoBct(*Smf?}6!is+3dmHTmSa3Mz*X!pEVd0Gz2scFBXPx<)yu7%m6OAV5(BSCt48&XSJu#$6F%hG`RLo=P`#k5XL}+4v4+q?2T<+3x`d9OxV9xqY-r1D^K#*(vO-e3e>@PsnM13pZ(yBE;5$qiz=JIxLUjF<_pJa?lZE)Qwgul1UK$cfABUV=b(-R{&hYUrxXWrX5glSQy58J@N{u^v|+YIs!pL`73pcD~gKtM&5&$F$BBL0r(=#5UdZc1GfNddlDOiRd@G6{h1oCtzmdDx1wfSavFqDqo_mo4T9{Yy^YouqUSsjlS<Wx)$+oHSWu&7@lN_aLCdF9BmNiqh>9$Kh|bXn8U-1m?lc5a?5RU3X&v=%^lH6Bw&L2Q@xQ&FRblT$Bd2K?dMVt<X_4j7G+bw;-Hxqzvw@D}f$@Q&)xhOlK~vEaN)y&Z-T%FbL}+&lWC(RZW^jTX))q}jZ0u$!=f~wlzGZ1=VVejLgByN6pqeVKOQz~uPFHP6G1A_dJ-4og8`^V*uApO`xvGHuIek7@8EBB%D8JA0=l_|SnYs6V$T3qcKjWx6;qjJYDUqB(Zz<o>_1^ewmv8@;-^g03=s&2;3gI-{ZzzCLWPIXajX?U?;gd@1LK!$`^_^}GDe`!idYPtS>4o{T{4Ff}Xy)%1It^at1FB|<j01ZfW{(zN6wc-#tSvTinem1KGLUn03{D5&gArbxt}m{SnN@H$_TC^zT+2Dp9?+}Q-xvu_``Cn~GoC#WAN`T%B>UfDpj>h<qm^A?&D~5j%+c@vgxuAV`k)K}|C*-$D)QFeM%lRa+_iD+VnxN8&*N&mscmr~q2fksk}h~0IeTRLs*z@W@u$JH{YG(S9W%b1-)>T#JcC?vhqh90XC8-HcZznHkI0RRuy;rZr`c)(DW%1-@wYB7QYW(egxkKz<%6Qfi!0Ab0Bo_vB9x$u=T$yV9Aw?z?jEg=i-Bd7<ku;Tt=t3o_!GzPKRy`FXs^S^ei(+>3c8P8K1kW0*>k+c&CbMDa67XnMO6n$T3WN&<aXltM6sr)Ak7^dlRLW%BnDoE9;V-}3Xqrc&8=~UZTbfk-H2|TGWQD(w8|QwZVN;H;Y<D=Qi97X-1)js4u}V&!M-Imlskd>Zc1-Aah%UC5^(S9z7n<C%GK0GWl-Ul^Q5Jg_^0-PY(ZG049Ebl!En~_Cg!cZ>OZ~YQ#O~6M3pBY15`ZBGIbFcsnNWxe9(7$)YhkOSBNa5gZ*2X%n(qtD-^SbH}22ukkJr7Ui3_1QIijG&1W^olZZ`MgMAcG5PJII_ZLVt&?w2O&2vF=l^;M}&8b9Z1|%g*?W*&CbtpOc*^$K%)k=~vT+7y`28h%RW^-n+OA^Gs7{mLEpxgz_ao>=(rqE~?D!CKuk6x-R8Y&;Unp6aX=gnAiWk60FTwDybL=qTh%Lm|y;5G}K09%*5wvwKK2Cvjxviiz%o*V}R#HPl9AYK;;4Q~W46gmr?3&Uj|@{8m0F`<!bJ&<%1U#W=(I>G~(L8y^yod^i#(@mTI0abw<!Enb+28t9oe{+|jIna{s4mLkLOd_-xbIVm~ttH_62tbfWiV*_<F5vRT5DsfH&pKq-E{O8*Oc5^$1GJY*Yq{@nWmM(wl&~tJPTtZsfqNlW1+W1G(cH?hGOHf;L%-u~y<_{G@iIacw=<^iZ)xgx|G!O0Z?Aj9W51ZfnRvHoJFq*r5N{oy(Mp1Vooqn(Ra{HPclwqsBc-+G*EW+ym}msxf{Pibtjw49=S#&CM{USZ{(?mwQeYTLg6jj}*Bz10i}Z)F6M}b+!wME}N3VsDY7MH*=jRit1&XA6@p9;=e4IaeE9t+HdJPx|=;{$1988POPY}v!;TtjWf(|OspKJ58uSLFoX>mHMq3Hm%e0pR6S_0#+tG5d4Uqe^f$|R7f;4^acNb_^!O9>Z-I-=NY)NYJUTfCm9LLe9<(h;!J_aKzKY5QKtz~6($L4E=^uC1BPejMbF09|tOG$@sco)!Luj)%j%lFxT4I4~H%#3KXA)}b=gX08};?!^PqtuCEy+;h31M5`*Cv>ky|tEVmK)ERuLb@NTuZ5(JfM{FSv@n|zm59M|5QS71?b}&fr9#xHJ4_{P!48kB}OWh0y#vw)PXI=bciPoR-2wJ;wdTnxseaBrjSys~V(PwyU=~WC)hS24~Oi_QgID(snq<uZ*GsNrm(R1B6#sT@>zOeqrGKn_n`P-0X3N35Q#8?DRd2JVhn7I7>JD%@Nq>%+X6x0&qPnk6wdLw$*j*)qT?&F!pycEO^B+jKbkHt%%*sOzFZrD!?6{MeeMG3amn7kYgekLMjQ-JGGlpmhegq(k-;E#3BoLw&f4gj&SrpazS*<kNNe$p9xwd+s!E0f?V0J6oD-^Hrhv>CG?>g3)XY6K*`b~B#}PC~{0ZAcF1$XhK)N?S36WI5sbzJ`Kn&V~pEm(Zhjtc3>-&kuMrs$*+XWT4Bc7Q;?Z``F_X@&u{vBtRV#2n`5Pj~H(8Jx^OOQ!D}W8y)CQF#d_hizI664!fuuamXc(o+`QxW@&~s6xh1iK|S+2<Q8h*Y%vFtC1lG;4&1@!0EvOfz-63TCCFjJIV91zgxgNEgC;cH-Wlm8o2S+i{I&~sNi1$`5d~2(=aRF;l`3mPt;9$-q9C+@r>ykQFi-dyMv>nIkOKB3U=(F+GTt*o0iGFI@Mugi&aNe-WAGMzwl+WV<o0jqiRaxw4SagF$)GZ`#i$IC&LeLvwfq&sn7q+NGHqDwce@rgA#uzaY9lPO<32m_hrSVUQCi~5oT@fpb1yH5?UlLtg0`1nE2tlU>GFx+WO#hB!vM$q$Y9FuG+8pnWLQD%vx540ACpC<?IerqxoM@+Ko-HkqAMrzPUeXy+0h%6xA3*-^kBKH7LV+AJ{NYR>R{TIHe30i21lk&Tza|D5@!O(C$^xgT!A+SKSUZRAdCoLaI}(}utq;w70d;S6f)xTXFp-gcmb4xu*w;wfdYF6?q!WfasDY6tpn(n%L^kKl*m2*Xvuo0%<mN&3~Go7M{I1GI-Uf{Qj;Oih|a(wx41H8cbJ2nDolqp0YFqrRBA;zOdp_^u|P>tkhL4-!S>`ahrV$FK5kWvGhEjewr(&C=eAv7b$k*=rd9v)tNYK35g>$E7rG%72eXAl!5O%271mv6RaBRb-nBvIp{wUJLzUdodZhMHA)2J!3KEQFLnu^SE3ThjaO920vWO&%nUIWgq-FPZ9Mc6(0vR=~OWwOJn4T6~+(uS)&Kh1QmuFH~4A`;oCJZBH<fFkKi%ng567?8;VCt=gIno@f>Bj(q7QN;KrKTTid8@<3L#*}q!S^GT2>I~0{$9~%Hu`d8@r(kos`a9{zr+{c^nrm-Rdo#L`Mc;CXgunb_?p~aJ1>Is&xc%vH#bqDAFof^jChTkHjeNO*Nm!FuR-HD$FV)5f&Ss(881K<vim};mxO-*MN)G%$NfGbMTMz`48b&t#-9owyv8dlK1`6HUm+aSg-37HoNq)Lw!1d^+zyifisAkDP$`yS{xu`vm_Rp(qA1pSu07M^y+F0YY1bI5ji9)rUld#Db40Xdy7hfeCd2Bh!=@YJP{u}W<x6kv<NugOeN@wQV}~?N*RY2g0|MEJT(*lCzq7=TMU#ScbZ(`lanIEBGO%HFWC-7>O-Ha3X0}X=uaX|3OIXuDZA<@`ZbUboX9vyOTA9{0YUG{5oKz!1@k?~i8xuJOi!3&ei6xJhlSX4*LzXV5R4H%aLf&B|WeFpXK7)12t-3*x2e+kG+`RyMwDJ~$EAOH$V@^rt5uXW?ENbqu8R258SNgJVNsR2Yt>bjt)bb<wo;h-q3%GEelp0Z(qgY8_)N#kmHHJziFPkDj-%H#^$oFLhP8pd3Alf~9uct9}@eErOpXU?_8WrIz%qfIN&iRDq;i}YWz6nlHt}08qQ8yrSYGXnaM|z$|z865`xQx3<{0I}AF|meb3}!hc)^OuXzYf&`=aFG1AZsy@03`hMU=k%r5)x}E3j48cXtn}6188KfnEPgy)zmFA4($kDtQPHJF@X)rtt2BykF=9>1vv?F;Ni~rw6m>~OW30;iG~)w6h#tR%*M&+IwbV>JAzC!>{W}GYmx(~=w-Oa%aZ+mg}<|tis)cdT-qik3g4j8InRmh&)(JoT%Aw5#dO0)i%^|S0w={o=tco*$;k@N%gI_?M9lvqVKO+DRr#iC4ky;=(fJ8tNrz8aDOAzQCcAWR;_1@np!xqcCnipO!teC*l*8WEIR0=L+U`-!*~S$6=?tK+u+Z;E{&NT>XUP-Rwk8ZI2J~tF&fwfOTt1)W7ChX?^Z|!pE&-TB^T00z{Ha?W3(ucCi<wPVe-PknO}_#2@gk3hqY-Xd*F}c(YSLhn4H0%gW&|9Px0x9#Akgbq-ZZxnTAoSrWObnE1vJHE11{JgA)HBXtwyYEBI9+k&vZcagY_@6l_KnymUg-A*d=8lw30QNsW+FSvyhYZ!IyD93Wv7?Vq^q&Gbj>-b-e0hQ73J)&eCI~x|&-R2AR3pwF{k_1#Y8mCT85=1CVB|=A)IsQ~VmE73}1l+_1;O%qv{QyP?=^X0p|Q7J3{KRd9D6pAi`VJfn!-+symkt~AYz5^3ka7Tix4T1J_}p~zlit#SC0{_B=fWv_^@IxnM()$1tf9JgNksH^w-yx*?VYoZ$?iv(Qbbxe8@Rg?%nBCL`CyhR1}djl7R_hXnV3Q9^ck&BYzei^dXzYIAY(?tmdD=9yVhxoRbk?vEXP~L8AQ4`k6jB!nA+l?<O?fRl{xk5S6HAb+m=>=PEhHmJ=di3`22f!TCkscZliq$Qxwu@cEv6UOyE6mu&HNOt4$d{|__IoTNvEOSh*nK3lABVw?8(!!3!LAbJwn}Kvf&T?k4qYYO>?e6?@_fSCpy-B$M<;LRiAEm*$1h5`PtdZY?mv<>e=#RhouqMe+gKBVS9{-aC+*waF^Kr=1FJFowTra@UXzJBbsMccvTs;sa5&UXac1GC_(5NB!Gp<Bv<E_cCpslK>EKo{m*O#DK9)xOIORCNJVv+@KJSX`O(N~xNjs7@*AITC`q5+`{(LFJK<ECc@z8GLm~KJbtktf7l2kiM1e8z)pNU!2{7h;#0LC$Im!xM5?N1e?iX!LkKcJxz<5909w(@ak5<shM5lRw%_KA*nUU?v$46CA672n$*EHvNqZf}FYUXg@8JXTB`BpyGGcs9NqQ9%A|yBv&!_y8!vA9p}f$FooEO*{%BmR@+C2eVM5lX3@Q_0otQyYM|toU{((BRl)nQAAkQ^X(0GwJ5Knm2MCcuBto``uTLG(Iqd|XiQVsm^SL?<E%sSg<qrO9ZQ2`!Xf*^(iholHQ<U7bwxTY-J92P(iZBPq$1S3`HjarJ18`<y%s<h-d@Ovr0m`p1rXq^dcptrA}iHep64JF*9A$0kLFDVg>y5yd3jBxZVf+pt5)2kveZj(*EbEcY3q)Wi_7mRaTUZFItqk~g?NZFJj;8K`qYn>GPMG0@V>TG37^Ko{$De!PX$4OA^@O4gx5mGc2%LTBzb|@)@P)@Z2i$xJX`kO3NwQ=wOqoSQ%7pK--D<Y<UbnF9N?<&jfb<fpbp9}+5uF@l6>1KqLQl3o-&m)2zST+!f7<4dY2~b^h$NeM;=vQLQQ?;Tm>urA$q&kIlQS9x5NAWtFY2};V2TewMF-0<n6sgL^;0hW33C{OkFEv%_YMBB3~$qJ2(Nyu?N{yb%W!Qq-;(S^t1oUd9+=vMnInf@<WCtR>6{}RUyv+kk=)^bIy(7lmNmvM_LA<4;dn{9~;hP^<_h$G=yVG%Z%Wo57~Lo@ee(hQkc`8Y|>;A<5%ktBvx|1uIoGtpexegjgB(KPZr;U9OcwZ`r}okgx0lOee^V2gGh42ff+NT=Oc}JUK|&G^oAs$@MBdYhr=WMAW_Pc{TUsC)D~KJO6XwC>j$NGlKGF=u0)R7rRJvyl;FJ@b0f`*9cYgqK9UZ#+9izJi`V<{cYf1n7yZuNbWKb{!qR6js7WF8g(@W&<wX@VS161LJgQ}tnme$G-R*gyPslqaO$+Oy#<Y})1x2R}<p9gN35{8nZ;A>Z8g;g-jo{igOL`6JFSd?~Nh}I8OERH*wuD<ByeTL0^fqMsbnB2r$z-h-?K<JY)YClWVDv@-IT67du3oyhIPSoH06_1bM*|tA^#`<;?}4#u001g-D{Fds=DKIs0}OGp18Be95)4jvTh4M5r^gR7q!$t&m2J4ZzvwmGKj4e%D$NRx+bbF*IWg?DYCRVz9e(wcTEMbw3R_-RwUt87eGH-zi;kr*5W!a^O<Ya;K+u{2Uu^jFN1=QA5wKiG@`Wj7?dyh>#KL!P5hToS1wk#S&fUsI4weH0Rby}j#qD9#Y!zJjQEO&InD9MvA4l>;38m{Migpt+Wp3^w?uoF>+r^9W8pDiy`?Q91F5sPtj`qIua3`ixELW4Lq{$+A%616Yf=y%SFev(I{@$;ksYF2-QFK59U**Jia@`xLKTlfc#Lk`v{umUIkG5k@YyqtCvDV_d(<G4MH;FNuV|R@S@}qP0c_th30kA4;YrVvL@85C4LGib6L@gtTsd`beoBIqFPtP-J4gw!R+qw(&We4MCT=^HbaO+-9IegvSdXPq1l|Zn(CS;xqc}Q6Sg%$qbq)IGm0_T_LXwlXIMN%9!(<iQc*VQONwtkb>8y_Z&w6CTiqo2NZvK(1QFlH-VkTZC<=j!AFiYagRh}VXN0`B&5E@`o%Q?!wA+ouMdwXX>;eCJkgaY*v%@XdnP^TA4(?aFny8SzhC>D+BZ&QMW<82{v=%qMW`a>|(`N|vCZm8keFX3%XNXW<Lmv8~l9y==Oeb$h(bW~W@C=|h0z<+UPJes23TyTKtf!4MkH<P2}n(XKc1(ntaI(e#UBuz0>&{5+ah#yw6ELu<c-v9?HUg=#tK3Mw<D)YuNgb@6A{N^W^7{p>;-2#RO{7`%MfglxNwMPfqh`p4du!v9JvW}S0a-}~@v+k(+FM_0C=wOm=N-RE8jF@SLI4Z_N8(-xCU?Rq-*&}Rvamh7<0K?VLU;u+```q4tUya0AMCZ55aHP!I_FHNd4Ko&YJ7=%oxCL((VZihl&2&>_aQh1%Q5647+e<*`ZyL+08Dx{HSA&o#>cJSfX)j+3sKZyc{Ax$4uP!YyLJsT@bDrkircle<SFcvsk+U%{F@Wl;<{qeIA0vrT&*Qrv{Z8oT0917I}fo0EB9M`W1>rBq!T9VX`&0YF`L~!}1+=U9xJeZ6<ZY%TwUjK@<`fq5Ssl$d#mTk&&$tDRjU>RGOa7*5a?ae{U)S&I`)H>srJQVDGfn$+b-I^P@;9Xy`SWvQF_k!81zpPh3`iZPU>vhgKB7%@5D5>g<zBr0W*Jsb}l`+9nSUXA!nlS7Y29Mn#PReJ-9lQm$15SU82*I|gqqu2eE`=-aJCv2(@J$DsAuRPwZAZQ-(d;|}cGR<^c))$sP~F_^x<7|@$foE%l9^{@)zj->?RB_1uw4}7ZlHar?`aIVNEqzS?%bB}r-@rqtVH}`dPIrx-2nF&To1mP0c@%5hpNxI#CMSPs!l0D^g`3z9J=X#XA);wys#*+C_wU&03`2*#_hD6nnqpX9%LmesU&XZGEILozPLllWgwgEaUHcQU7N~2zsPp&cROG^eUMXQjG;=<*HQl1eXC9S%`WN)fMpMMr)$IA-{z;p3~2F4F3<3fTYMW3=3=&eM-bG5`<lE}>C|SGTO-mq=m!8%(33-EuL2EFEBH-1bF7FonATsYcCv5D?9iOrhiHOcE>)ey9WsaltRzMe<4^I%u`+o8an4d%5o|ZUIWCkySkxgV0}zX2!o=E0G>Px2H?d#xu|;~VmsB=<S`oYcUf+zx3ld#2Wlt9t><J)yf}fW@jDQr^pO0VtdS7be!l@{=>v%Lc79^~J?W+XIfl=daJ&N&|VEHR8(6G3cpM=+0z*k?v4bJX^zUK~z)7IV0+A$d$+b15^9S?6Nr?Vje$W&;h`szM>C~TgeaR1sVj$xr%f>63A+_-W`j<(>Hhf512aKgP9KjGf+xd|V9HYX%HcY&*-i}2GiTH-a!@jO*Y#gG>kuQ(l(jI7oUJ@u!=9*SgJtxl@R^wKkKbLY~!hLkp+8-TnVA3VE!@Q}AT=89LFYaQ6<*s^=XJGr^k*;H5B5&5Tq&@fE(^>8|Z3)ud2*DVfn2TeHTJFu(6JQN=09*S2f?BhKt`bpkul&Kc?-O>fhz^RFSHRIa$I)^*ZTw={uvB%*Tg&rooatq?NZkO~H+&2jo%0K)8R7gS*1as67IG0`NdMFWwW!jz5<YTmt#wR9`iaKj_7%+}k5vEzH%aNWXl$QFbDm<iq*owfSIW7AzkaACz-2l5*{TB{0Ws3Qm+>rHGD}f$}1Dc?>L`<KCK&rgaftv!B0M?f}$6kwaY_l4v@5x`KO`#wVZt3fqAVA-tXyS7a6W^VoAOx8ms#*3(!J@S{<m~b}9%TIKISwaTD>NYU><80-{265WE`||B(s7h#9qNJ1WUBWMt!M@hm)?PD(ft5N5;@JmJTP)gt<`5<_?l-8?u;e41de<9I?e<A^LAoc*Clm9&CBP8(dL*Sp+qQ<55q+fKZVDEnir46QYFZq9%2}FMfNS939bviX)(wM(t^y3&%`p%{GlgVx>ND30V7@}PgVg{8Fa6X*23POLJPG%V=IzRHZsS9Jfp&Ti9n%*Tm2>F{Mj$>cte;sLJ-N+XyBZ>ml8y8hsV3G$Y8|~gWiCQSIZLtHxN;xGI_*ygU(+zP;?kciS;mA;^`Y3ufIWwx^d4t;Xy5&S7U;CH-1Jh`#@6RvM@;<SIt*ss}LqY8%T4M<fi}UC<6S*x3QC$X1eeSuKY^ycqyfG%^lby7#*#Uz`WpCj6R*hc<nIXKv$FpK@OWO&#JI7JfKbn{D|TN8r`N*mS`q~YMWv5Rn<<cQG5I0saD>QVM-6{)5zuh+b&bnF2tb>{+g1vREM>-OBF2dgC>-X+X_g6TZwH+hF=tkBKbj;WLf$xY93vQ4Vmx=lKXIWqDd|{i;Qu<SPs?WId!9o3W#VdLdI`p<wfdE(BLnsO5}+h?}g|3p~OEEV>o_QaQS)(fts6|3yZ4E{o*ZDm7S7BjezKqsT3@?Gp#SI)KZ*VU3Nq$RQ4l9cx8k>3<AG3Scxo-!u$7A)fTHJ3>Zn96bi9`96G3>J;t2g0Tk0Az_j9MmE?0lv6U;T!Y21Ow$h!sV|nf*#;>Jk#=J52S>J$Zf#tUTUd>tXzi0^Ej<_76DpPnHm%Y1@D9xkM=)U=XhZ&2kA&`~s8F_NAFUm^vu6MY!nm_d*Ku+VjRGahCMQ%U^3W(dHaY?_Vrmi*|>GmnjE0xWxhPC6TEKxxW<s32BKpZPo`@$Yaj*P2-U*jVMs>d65gB>b}jD~$2sr>pNdbQ5T>-uo3$x1g*xz5RMBA)CXvFYoLy*hh}Ef}YS>yC6d*B!V`=L<(#%eQT$Sw^@K^5Y{hqgAs{z*_nrMx#UWVJMnwB?iy(<wueRfv@FZOD12bZ6Erw#aMp|@Uy`b6EdLa<CJVf$F~&X7kF~XiIwLq-|SCLK44lA8)j(~N8Kj0#K|1RvE~4S%bIzpIj?YZ4s{|Lpwr7URKIz>V0e}#K;uKb0Y{&^pdt7k0D&DM4*K01q5+ql!(ku1%f_HzH(Fv-)awJhRb`++L`Db%S-rj|fE)}xG*Fr3SrWnxv7a)-V%;YlP??CMe1k}cQwElVLG5}Y+BbnYJf{Qf9S22m`va$2j!;JAos2iT(N|e3T`g@~)>NI2;Jpxqf9-z`I5Gy0n?YQJlYTK+7fS=ydz~@$`}Vx({fdb&LyOqBN};-y+rk24$V{As%GI%8B8KeV<UG~@^eB#1v!^b9$cpL9(y!jbzR&}0Iyx{J6xvrm#MQ;oN#z+tFO^&Y5y_L+FAp8Yo+S3&Wwo9BQrDFW8oG7mW@)gCyj&m{R#&l|FdaBBDG3MpZ@Y0&59{{Fpze%i3}z`H6Sq)lA05=u!st->txkw2+lH*>C!lRe&znK&VSo+cOU(K?$Uc>8EU;XzRxiLrHJY-Z&*jSnf<pBB23JXnL9|<6l1TvrEwtXj&u{LP%$VVr^OS@7MM+~5Xm|K%s~#gBryJ)trdH*EOnuR7!}n>oaPxcfz-;D@*<)$N2;qj*32A@+3aCUJ2UEqESX5BE%y+>An0eb6r9aU%dd2&oMh@=>0G>?)KdKo(PrC<Xx|SQ``X?J{fewp0<ado%O?uHt#8&h5t0#hq13!?f?2bXOQhidF$oD$711lu4(=48pRwCB7WP4Z}`*Eg8&JhjQ3fY&(0UI>znon{*kY|EmfyoVcRDIRKNJ0c}yD6{OT_6^~Vs$j;)_@=Mi)`L4hOrM912fRTHx{lCWy%s#5XWUdd-Z*bDHBBv>|2uyOKT;b_XFiK+w2TKB)rXY##N*D3-TI$GMyI&^{*F5=&u7>byJ;g?ZhdmWGxk#R~SB?Ai1cE&QsX7n(yy8MEz2rb7>=f2C$oZ`8)8#6FGYE0<)#rD&dGyqg(d2X|f!^GgfgZNN=<QJlICIU;g~`d@YZKgX!}dC49WaH>DO~GUG)HkY~UFv(?DK?4wv)knD!E6yEKQ{GzN;J)=CfizbIt2k&oIz^-XEQIxSnlzo|BNnhtERVu>8gak2cNY?y3>FUtGJ*l#+f05H;#Hs`dee%Q*P>9o!g4&&g?t!K>;~iXk@G@5Ls5Y&ULmpO&t4wm0;@2=`k$z|WmuxK$rx-AFT6aSg$+4{u-rX9|ar+p-S9q6Ae>#*xw8jU4Am8zcG@?6PKt}EU7ZJ&OnAjD9Uj@CEezBf$_+34eP-{tAg5w;wP~mtPe<Tivj<cXL6bH{2YmSIwwUL*%@7QzxtV?Je?b~&%Sj9^V6P812XG=u9l)JIHsHs_EU`puvl=grR6yY}zhcAL$ajoZRwr5jwpwbw85HL^-lh<P9BAfrpktwsEhDxw@=cTBfLPw2fJn>I;{3cLKjLfv(Qa6pR@JI}pU<hAXCzWKnE2!*89t0rX99ywqe3b~&1EbWZyHWX}hIb7t9DZotdLqfux>U^if~M8BJ*qN4T!7C@#PmH%%32uUbdF*~Y3jCff;3MnJPXHMmc0?7S)!Tgk*Z0+S|np|b`)d?m|o}t8or1r{YuMO8~MVat<1C2mT!V=q8t)zpewj`NTMU%jWz{Jv48I;7nCopMu7w<HZX&Clq@?f*18l!q!Z}mC&Fy;frt{vM+QQ1vp);>y|^>qVs1T3X`V^^89Q&(B=ui6tUnM{#nGY}m$(N*p})<|B4Mdso=Xh5Q~M-cY$Fn+l0vR&OXw5^H?$hq%H_dw!UOP6f)v@zfkP1N>>dlBp=9^O?zbc}W+YV6@Ef(#Frq)l0mrVuCLf>Ec0<pVW2=yn!GuIw--E><PuLIiY~h3JM)MUhiBv}qU~lRBV;qrjZx-tAi81bj2v(*}q~Or$$<dfY7x$Ikn<s<1#ylGbD3ZFjCFt(QBjEms+tH#akzohAxCAs8Jq+YQ%(_%^O+NOETtT(OD~v)%a9l!`9l?AuED-(v{2?tOHSqLK=*84*io_Z$6_~Es<T<x4!qk#y%7lirrlT?p9bF{nu~{GrSSQ)%?lffDs~QA1p$n->&_OU5cSP8ZuIi6q_oEqG3beH03}S<2jGf0OhZ(eR=epK&(Jr+*c%Y|b=;Z17_!ZQ9Xa+d@3<F=bX2=4Zs0Ht^>TEs++VtbdCj?i9QIA&WE|hD|Vh}f^&#5&Y63|`y4N86hLq4-rV@7g4HW<`@gEQygJM6ix-qFn+``MuwT<tqBz>!<%of*d!j?6V}%@ScLcj09IQh@hpyvyg#vw9C&-a`m0z<bR|*flS)INrV7Ct?t~FuE4`qITcm8!?2JRfPdu0;>Xa`=CN04akk^z<p#@5_7xTHEby$*eA?QC-Os0zc`1{HGgiNRN4ioh1lgKYI%!x$wEeb6HVviJO^dHl+g6!&M>P83D=D}?XS>uufSeqS03Uc=ZX(vXdKrikw!j0?krDv_Ts?30CsD2S|RA7DT$;@lS~GkY$^#rO5Du>gn2BR1L7(jsjzn(<;G%J76td`BeNi(YPQJ8s)Z$gj&vhojyc@D7$Jsi$~3-JSXFl01In!62KX%&IUm63e8A43Nz61eDIZe80Lt1`P6EVquR_+58oE2tix`;avnk<QDMvTvlYaTll@!j5e*PdMqyAgUqpJ@vImS)OXlL_5+K~%X9XF&56z*DwK2ep#dlnnax$(bmh%`Apg<v{i{r8NqS`ewt&S>Aq>rGPRXT$az+GBDKB${eTepT&eip%xH7419spaU{6qDL0>;nt!EMqpCg%i~i|o8=}|zV8E<piQVyIdV{qwMP0JA#f%3m8~B?8xyr-@-Wz_x%Zk*;5YHz7*JkWQ{A#kA~4$uF-%yH8TP*g#2$s@cf6cb+~%OoT;re<c+{i6)}2}vs++{E0EtIe{NPBVG_&oNd2|Q9CoY0&hCIs=m3?$>r?p-Gs^kZL1#_*d7ANFajs0B@fpkz9;b)iC5BG_6XtCh3W8OtbBgaC$ee1i5NqiOkV)7<xp(NreTC_?-0{^Hp0MHj9+-~{T3JzjW>(GcSpcg;U4SPJDxgA%#gG$mAGJZ3ac8Rz0I@b~UB4b>bNPuANu}#~ur5`fryw`IoHZe&%fd<;_!ZO5Fd3B011kQ}B;GlI|h>{i57ybWs-yJzh{Em)pK~YHo@!jxmx75|38=i0j)u&6R&hqfX0rKAzqV**a1-J;P#KF71(bYHfA!SZ;J*A9kX_u}y!46!Sss>N9S}ioj7@sw$7bRPa>}+5c9IU$;j(Z$8!J^sKoXX8nOXQmJ<ZI+pEUrqv#UI+voa&@7X~)WpW7JQNRbSMuc9N5p{!%<R#qQ-7-n8@t8<PaEAP|Z1II<54)N{pY$)qYs{ArU^o@zag*Xc0mOo$Zf+Z@`MGTtc2Tv##R%BD3AX=?XnMsRm=8NdoA1y+y@ePW`$=>;%vCWUVc)q7MD{a8x{#0-2}UVN<+=f?<=c{70eYUQ>Ef&^LCAkf%o_VmsSs&0xTj5i1$mGsst8NU;jq4^OK-c6dr{Jcq%slMRVQXB-qoM4dT3)L`~Lj>tZ;BU;(Yej!_xjNaJ5knuo+AVf|NwZV*%Toc#yxe!-1BCLUt<R31UDhsdnYceda-K1-l7>(mid?@(EPE7@bfBohoRxw)+Z?O8wM<A^zVmw++eEA=B4sWYZxP;5QE69X9<?6nW5WZ=1%4=ave*imTZ@jvpaUT7%W{kLVEsB2uOQgjsmLyPeKKXQLJ<%8BtV9vOZk9oD__i=2X9NcVHIfw!G$6el{~!(g6!IC?rzE)kKMClgcW1tUN1T9JfiUg95uqjpF{mz%bX?_q|?i1wJyDY%<rzs^yuH0zJ!P4=?vt_HURvd3_5KD@;SxWq(tp1Y7O^Jv+2V04lmBl&QhcAFyR)HO$kk4^3hAki_W)V!FRbXGDSr%XM76%m^~Mp(=u03ypBVGyat(HP@EQqdqrBjyufS@QG!3or0B9r7$jrEgdmDD+C97sR~pg<y2{)Mjh_=&jrg$M=-NYMh8*Lodk$Ev@n3g9^3<w>alk+b-n4$ykj;rR#2i)4tNj>sp(;Dzfv{o~wU)%+2DJ}X0a>*!D3Jp;OqUl8O=$PqZ@{3Nx7~7OBaSZzya}Y$xu)P-+WKk==5Tr!2Hb)Ec_S=fN`4inWk{D1B^c1a9P?*85Z!17xW4oTl09hj<Byn%K*0UPbns>svg%vU#mhS+23crpgo_m39wD_h-lWqagXjVw)RvFF=RL(v)Z{9|_X5qna8e%$A0uX9G7K@TQgsyK6HLQ^>IzOu_A=Gks`<~{hY%GC1xVFH+#O$`2#7p1xz7WgmP((%z1*jhxaWnZ4wB00TKW`1J%cO?9p4QwGu#XfR$LDw-}Eh6{$vTJ1-KmT)B^687^1L?qu%c{M@|_wEVD;XRl|-jd4TaBA84WU5KG5b8jmDJYa0dQ0`G`5sWwBAF#G!(%#g_oCc^BAd`&L8E2}MmMZ*X_sr#zh1($&>myuHFq0&LZ4YTmbdEZRf#@zpPR(Yh!E$ky6908%Itz#eGS3_1AK;K%gAk2<0jNT>LZca<etlaSyC`9;hG;#{sKfK}x`8do|@j<5LtAhLTgn}^PTNboH6i24_WMX<y;!%cDa^wWUhQIdK2>1%sPWliz2fQ7Khk##b$f;eUMa@xQCTFg}eC%cO$Wlnrde30u4j};Qu*_d<)4?f>Z2!AiQ8xaEwn~@%S`Z;tCp~}_^~qJT^k${ks;6s&eS5w2Y#)WO6s)OhF%p#o0PWau(C6l2k<j)lB@A_Q<h|@EBy@AHS34u3jH}F(nUpG4#zyqQKOm{2T)?#W6poyXrEMmBSnQ5a^Tg-M`=Mp3+qti@xiXAbl|KTItQJ<|mi$<X*p=&EIrSu#O3Qh~#Riyi%X-i0kl_-2SQ7)2tqo@<n&ZilFg{M)q>_ia1KgV#h-%Js7n9yfgalC=<&rl5+NPpzX?&a#=tOdzev*?};?ue`Wb{Ntw)y)Zo16$H*df|XGx3cGyPQB6d<%Jr17KPuLEix%lN%V8I74-_up<#ZVFkC|Lp>9EOeBL<g&Aww^-3GZHqaSoY)g)~u}y;4QHK4B;_2IYS1R5lLC5vtt8vLG(IsV@zcET_DdnFqcw1*AUa-|kdq44>s3r_N2fK_4Z~)4LMOjFK*2T(-OKHXpxaYUZ*LEJA;(A@HIAA}U>n>EP`r5Fa-7of8aUE+>Y%}MP81&Pwy`4U&hAUB4y9?L#%QfHX%$2(r{l<xC-`aasG*=<#%V<0Lvwrla2ud}w2Mq4WV{MU8v|$rFa6)~}lxPcsWbe5$4m?ObKx%0;XSuFxp&$S~*1W1?Bzei#ku^fd!V@IY5>0W$uoc5rJ4)hYUt?}uBHAh;H!tg~4U4ZZe&d&;oF@8T%M_@(eMJGThUee#z~*S0oXI(Z7&6Ag45(SH>lFv;%e<+_Sy$hYmE#U~Ly$UO-wFHCdL1_+zlFYwU7*ObDyU1-sr@2Sd8~*&AnI{I;4e@=?d9AKRq{B|YB2#;Q)ZA>xzzC>oTsO_5${Hkm`7gna#(){c`Qsv9R{1}4oM@nwD_0WT95a1kc>Oq(SSethkTNj=ciwT=F?+1{lJYOC5s?nNx|CsJKGgmHR|d^Gf^3D<n#`^K#^+TF;KYL=4>Xkn4MkdnL%#Qi4i>Q1J-Y;>ZBpVk)Q_XA8bs1mR#v;;g^9b1$$?mRUhq$rb}7?^2f@t#PWwrN-a$%q(;<!Y4WI~G5JPs%U{X?wOi1@zY=pKHo6r;GFi2nfCc1^;JoaO<h20_P2J`PQQ-&+xHwA({tL8`Xc9(M4F<2j?^{W4U)&a{YDg%IlYTl=Gl|rjU{%YQ+33XR8Mt?8(o(d_?f|eYHRP`GM>pfO{m1W`UcL9&eF}*LMTH7aCwNn4)S6%vy)nFLVwL+Z=q|C299>RZESAg3nG-zr37$$e5a_*tj^i$2e7faPx{d!3mg^!i5`9?nAiVHVd>Y8jbNuDtpZ`HbiBU>DEqX>9yV10j6wkYYUvMyzAqX;rCB%KX<N@qJHPss0Oh=UL0|Bb@@(M@R@d)dCEdjpKbJTY^09&QR@S|u-2`B@6Jvjm+OFZxxHHs2D^;9zJd5LginrI(tz-$U+zuR65DYvI3j||%`wCc4)w82}VJ#(Dhx#7?z7|=(vBs-7Zbj7i8*>$%{-Icgl8Yjxk`{8!nLTezNx&!{0Wf*+?aPrr`ML$%<wkjkJ@z)UItFiDLN12Mb)?xK<FoRVvH$06Gw}C(&h?80&q1QNjV7{?TD$rA!OlXsf07GcaNNpR2EO6^M)}IU%q^giLL;)>5^uA)~*;KJ6<dPmMm};WSowDeo1k))bzQ>5dr*|!-z4G87Y1a$IB*k=%jV4T@|FmeZwF1&-7ZO9VzNMy&1BD?w4|XyhV{S33oJK~sW^?A>jxc9^LUn?-H-U9lCzS}0BvS%ZfnM;`Ho<@v?>~_Oa|PXX;=ze`UFKJoOHpyt;xl|zD0DJgNrLXq>z2!E-jXKmf{Z3KQ5KFPE@ZR-rjJuyM!7XXrf>DGS_1FzhU(Rt$EaH^fYU=TM%v9E5(iBplQ7(rNoapas{&mV{C2ndvV-oFE9dT_&x?NvvT8xRtlYl1v%047M7<a%tj3?w7m%Z2@;gUl&Z?aeCpv}bILz1QU*o#~<~)W6Hv$w*7{R%0zB9lGsc6NH8O9K2CN@<Krj83xg^E#iKv%c#>moyD^JYYMtEypt+K5NIXFnOaXIa_RHSgg@7+oqH;BN?Jv#d?j_wd=4bo$nmc(~gMIJi!&q#7JW3LlH7{5>4oBe5681|7?=Ns33n+_-eZ3(KN^mh?n=7Z30gbf8qnLs<uSR;uwPxO%giOpo~UasOMThArNV+aS<Y5ea6(P&?zRb=MAs<2Xd0igra)r<wx+1ww_AO5zm-kCWlf=juaL43Ts^V}E<>ig@H&slGgZj*ivFQVqSb(Q`l%E4iJKDO50AzoFDLF#l2luxbD>dh(X`t(1ShLTSfkG|As~Aa9%ZK_JV%d2VJqNWw|i9EpO2Gw;Szihch~7w9M|?Ksb>p%FiKs)1E9VP2P6=P3{_v)XZFZ%w-_tX<&`o5p_%n89t}>X8-w<dKC6*xw?%{CKjkN@R>C3vgvqS1B+$um)6?&)PXpxQ^-N`@pgv^z%c|3p-NE+Bi6f57kY2xFe*~-;h^6@cfZdt2MJL+DF}lk>P{+Hna}mdN6nk5>WCJF_*RijthJOH3?nLE2oK@vp&w)0!mGu0b}3`x46;0f&qsgTrro0FtFpAc<ogUwhm2<Bh!#n`RE<zbSwp^x|6Hbov8LkH&OJ5bZ2M)BZMw~vNxGUIQ(NUolp`Tn7(d*(-!cC$r(ASHF6H#!6fa$b90VmJn&uKoy!5cOj=T4C?N|DoV3Z>2osXvxrr<&F?{B8UCCz0OZwj?AxsFeva=9Me2|DAK48vsW%HR<Yz!#cr7UDw@w<fJZo8pb3}Hj5r?Q@!-!_xj?ryI5z6O+li6n)n4&feB$>h0MxJX}ac?w8MAB`Fb_Y&|4Y|@wWm6vclb0&dVkg{jli5gok$QlAuD@m{^rz$kSAc57!FlOgbk#cX49d<^(8r049z(pLKxT$EYR-anAC)7?@M`eVI$lk3KIGCO>Qs{n5ML>@6IT^X?mbABY()Xf5h>b`GrEs>~fZ||$5K~RGzwq#KG8z!(!SFp5BPD7x&($;!;@fB>!{xi9Ph32RncpU?vM<5wH&Igs6YF!xCI*C(UBvJ&n^J57-LaE>=9rRZUmi$TJ$xwDo?Q1jSuL(Nl5{Fn)CCdFyi@_n*$2Pt5y2(6Wov;yIglwnn_5b<+4<%}zurq^XLR6ZN)?jNI$jyP@u%bXa?$n@-@e4SN^Xz3hG9^(Z8|L@r{s)3Na(8GUrcx?h5(jmG4ZqTHc_e#vtkI+ob&kU&L0x31kQyYeu~f5dHtf|+$un_N3j8T0FjEyMonpL2L)~|o7ze@C7$c>mSOE@2ZFdFTfyGqtxtQEFh?tzmJiXXY7CAzCkxYffd!P}PTJ=jJ2UEn$lGD&E^<4Wv;!zyWcWK}vc0!WLoMu~#0gVUW=;N45ol~3@di^fs*+@s5ZKik{|Jl?MefKM49z{q-F3zPi-~^Iw+acem?d1D@JKLTOP<CzLcJ?|;(+$OGNg-zm#ERtqZkvj@L}B$-lF+nk(;Qnx`#ra(e@*J)e?T;!BR~C<y<q=B+tMZJ$b=^gHZxLK7sEaeEhy0O~H8-7K}+^&K6H4pJW!Aph@W^5=vDm#M>15U0fQT$xaf;40Ph&ZCDs>W&j24ZU*^^UD{B1q=P8(vJ`X%3+c@%N5n813XcdHA;Mr<!|GROAN~D?Zzddd!XJp}x<yR&{fm`CAu~Y|6>Lrhb5s#sE|m)M<yUNA?9LVMO<lE~f-pKPC2klNC@U1fO*3XiyOilv9qyQ2A<clx<jP0_=ZR=7%8Tmu4G9>=?&Y#7MOYRo){}*0yqtuOD{2T$vB}|Lz$m4(gsvbj+3nrGpx6rszC&T4ao#6J6|&=&DpeI<-IOfyzrvaSm=%qC8<uv0GeOEtxb1f^l9}a*>i9<+ZxDMH!bhN+qQ04?QKF1(7C3%gE13&@C!UhU6y|c)j}dC@L*EUWpi9*J7y2(cN@f}zJ6k9L`9YU|i~<OYq1UN5qNA_U55Sy98}dZtd`EVeajI!O>6buJ-+(J<P!bG+gD71@nj}{PonUVFM29+^8<4l?=+S(Ouh$|flW1k7<YtQA*2f`r<x|pwR0f})Cx7TwJgMq8HsmofcHcL!;AybXK|hxl`BFEis%NUxr75=sC~3cF_l34@F=zmrxE90Sq`J3AlP{xc-utHU>iBWSvC7iM3zwFLUcoWsgdP(fDyIJb0&5&9>X49@$DSTp4YmZ9Aj0!S9dr%?`eMg@i`t>^QQou5^$dHUfxB~-gA|n32x#jnj~A_h5m_4*Ja^VF)AJS;;!^(rF6cd4LKd=sf&m+Q{&JK|EwUP{Si;xQe$t;T5SqL#)Pi9^xH52NGogK8nKdVh36(=c2b1Jt|BeU1t`V_f{ea!5+V8Fb16?o4!Xtq0r!*EEKXs@)Bf51;Y~0|#dU~a=-Caizl)$|))~6PKu&C=c!3;>8l7w$c0>wm072JhNuh}?5tEU7w2_C6db|6Eq07S5$Uq~`KmyW{DBQA|o74qJvL}oL@&jB6uEfc=3v)-d`V44m`147-fi7+pUnVo0m0um$9BDhePyyV-W%BWRabr3KaDz!VGJR`tDoXQBZRqb1>R|5cpK`}{;k%V~G*=6Pwm+-w}3#HFohq4;jwW+`YdBE||1Hl$L;E+v9045_2HoC>zmNh9EOq(fcSSl`<11uLFF5-vwF3v7NLFD!+;BAyUOhEW_R4`#Fdh%p~eiB>^NAu#pJu|%XVuFFdlYyMGT+)d58o$zrF8{3j&?k!LW@s7U4A34x58GCn#o{wDCa0d7dzMIA7|#l79AHj8&sC(NnoO~YzV94zjTa;u^Zzr8eLDODFENeWY%ap&LLNk$#)~}c03N;CTE4&M&GhVRyr#k@JdiX@{)9JDm&Ai(X>7z~PalCOq47SbbYXyh3j|^?XGv{Lo0}PwkO#%xC@6WbFz)WfLWv6nGZx4lfwqBGEB$mZKGXAo5Viwb+XMMPm*j27c|E*g>|rPbW9VA?|0@>F`7$a(c?i>wc>Y_;2+yYgGNxT4GNv|l<y5@^l5jeM&Rg1z@glj<=&WK0(iqQ&I$=9v>-?r@f4oIvl{62900%wL>2lpkr_X_i;xxFF@?}Xh<|#SxS|gqyB+*4`zd^P~OjUS}yJ2}z2CVx?0fe~uvbM-Y0L!NI@LDd0-D^^ORK0(tNSheu<!;`q*-rT7_P}l>f#D5W4Sh=XkNqGjWZ0SkBsmAlT9dg=wm7O-{^hc?|Bkm?KPMmdvhf>wj-U#aM&-&&=ur_?^_e_dhbE&POL)SrJ;&iURu-1Wl5m2WO`Rwx%4Esi9>2on_a2%n+me4}r%31*v?P<eEd<gSUjeF+H=%Mfq$<d%ibx(q?9gS3O0p|Rx}J+d_-QpF7YSC+Dlsb7A_%$gt1ok9B$?u*G9Pm&KKc_EiLj%?>As7_H{mI&K_~bym6fFW80_n@k_xv90WF8q{g7VgqvVzd+d({TV3`(?$x@F-KM4!v1&-4%NLm)3CdE-2`1XNtQOt#m|7&1VZvq{)q3BZk5i@4QK(JKiAEmAl-%3h!?j(}66WOYd5}alL#US_Bf7n0ZIRHIm8V5uaA;H3dpA&=<JB|;?p&?kx8nKrQguZIRV1Ks)s4^L%l7DglWbya|&#q*PqE%IB@GQ}GuxQ?#_e5Jr@)%3%wv@DT;)+f?5y=uKQle{&W)Z0s_NL@QmkCY}bq&zMuSvd_KCNz&twC#SiN+ODK`gsxWYk!JpKq<YHmhv`e0HnME~@;2xV`dU``3P}!NB)jZb?j?Q9syV4JB|NUxZh!6o)Y^-09Is?`l<ZR%Z(Y7*5T`K)<;6V}?@}!YQ?(o<q83$SZc^lcFrjE%($I6Jj&&3&ER~6lIe`C68E;jvb#r1+LVYV(wnwSJt{Hi%O5?&C;w~4#~f{X-r0A)97&{W2xC0oSNZXlKPtIRHXoDFPFt2G*OCePvAsB(&7Tw5dLeouBUQpA785H9f-bJxhh~-Hj|%UWd&0ZFX|d^s=5LN)|)^+Sl=VUxKM5cPf)9u@?WI3%ZBe#i%lW}q{oVoM^G3l90Q=G$mh>~NG1%{W$6R)qOOPo6UIP!mby(@4*4WoRSaDrG$rJ0#P3lli9D@vD}Gq?GA`z?C~+k{;!yB&bo?oPsZ}X9Is7M$Omkt4p^#lfW}P)CgpZ%Q)z~u8?O8l%4bAgWiI|9Pn#LK)K&r+|5HvmAhOZf6zQpSkwJM&81S8NJQbCk>z-+$wzzn8|(?>Mo@PlX=NO<0WIzW_*S#ptPF^e<6!2tHp2@0^4{~>C;+_SU8{XcC90;d+>3tc7NnL<;vA`wUUm#B%O4ov6QU-dIs%iGU<iRW105ACOfSs^6>W$!wBcu+yzN2mU*s}%3QzmoMU)kjoxA;p~|`O76PVjdt~o^V$KVj%f~Tsn%V(k3?LN*<-h%T4}IkX3ZDCPysqdBy_)_`(uBs;?J2d_F$mM-c!XfsGaT)+0fSmHBF{!z8%(cvNyfAx^nKSxljy)~i%Gwufx%8*$lSJq^4g3H>R0<9zd|TlA}sB@VObX6gH8-6UC%&d-wLm)M{g$=Ivfq9z^g9r5N>mSe9f<H#NH*w$Sb6FlghhY?9SBu1XM8Y!aah@;BEvktl6NxU$Tns|~T007KXc!Jg3C8O9S^?Eo93IGe~odKbO*`6K?fT!SpD$d$p^HN3Cc@|cp$(Mk)8e7B&;9>;TNT2?E6_r=34yvLe7AKDw4s0@Gm5R>5^fFGJSU4_5j_3Zvvn{*d^+qx4^d@e5$lBo`!w8s!Fz8j}4P*QG4bn^B;HP|Py*2!?(5vPm&I?dQB)C5J&Fk;5JB71acqe$#l##56G(qp`n*AnHf#<dEjdeDFAA>*G5y(8!tf6>0|C)evUsQhr%CF>>uzTuP;EESgO0@7F%>T4V1Tt<fpYFe>^-}qluTHMZBM${qO;H1Jj;jLGq*D~3SBO*#qLBvwdj_r<%9defV`z#7Ps0b_EWQ4eOnZ#~;nE{u-64x|qH3FxsKM_AAiA|D^X@^<9@~bJ{y}Q?s|}<M5TD=W+sw>*ya;%OK+^AFR8B3q2Q|;q)hypoUFx0JIfaQ|qjVk{S;=+0YpUAFRa;K<R6+4U6}>2NY*q~9MyKvJ2wYC4_2gDr1YJW{jPMlNcXw4>bR>c2RFtbPUk*_P_xkqu)@)vhDTE>Y1sW^>0+@6#?-5J5l2*h`vQyDakYm7vW$8$AafcvYu~L`I>3`~Kz!tlCn<j|*jl*KxA%=VIV8!w2%;c(_mamm<v)pqh?km>Kj`q1jasuUYwHV+^B*R}^Bbl-5yIMj@u-aP$u{Vp_i#hPyLnu?7&_2{uBFtS+WlJs?#2jDf!h3PQrI|r#6W9Nu8$JXyGdP5ZPUDp=&X?mLIBB^QoSrNVyDx(Fi|~LY2%Ad*NYWXDT6%XX11ELg1WCBqWo*|udDB-YgimV_kP_q1)9UIJ-<amByK$)Ch7DpP^#M1$V*8wg|6u;F+5KO`gQ1ObSRdTYHV}|TP*whKEB(aUiRF*NW;Lvc6EURh1+3-!vwRTlO)x_l^F~Ri@^>)WUD$4mGHQ+rhB3gl>nY)(0NGtsL}G4^bxrbvfuUJN1Ti%PA@+w~io)U3EhXeK4hT)uA#|Ckfh_7|XRLX371VSSFwXs85*FIjwW2(vR@NPr-v|X<;lYFFW@g2Z&h$BCjdT5}IM}<j<A7FrMeDzchar<hvF>^~g(1Yg(I<coWh^_-2z{hv*-=!(FaWUpQkB{ylO!ewygEZzI4}vw|DP?NS5S)}Ut$~1mMr4yu|9&@D2C+tT4Yf#59J~n#?-qd*~@dU8!M=75qDeB%1Hh)_8}0EG`GV}m4bK(Una5gPhUv>8EAOj0VZERB_2enMnsUaZJVc$N5EblmL8G+tP}ShVEs~Uu*5PXcZKzXaejhCDTDROeenk-<Qo%(+=v6QIwXYVE-x@=R5WS=CQ`sj1grFrd5#52zx|B%iN&5)xZ#^+VY5QDb}KDwrO4@p7i7_HVrs%;Ln7_c_$QkqE&&hn%G}co9Q(Q*%BrMpZ(|x}wb>Md;er_~D(NL*L$lsJJHjx5Ne;;ZYAsLe!C?^4JYNaJFwkq8K$(cEGL0Mf937*Q18*x(kW})Q5hVXUk`_z|Gq*}Gwnh@?L8)+0A1RE^-BEjoQ3Z)GG*ep4qo(FWX2mv2Cdwnd|LOIg$pO-`I_Gamr0<o1F^>>ir&N)u8ct*28y6$K5sF?%zaiA%wYPda<p`u@8k7~$D7sQ@s2mAgc?kuu43^0_YkEC))DMUC3|#Vf^Z5<|=>$z~r!$a6(X}mfvMt)}pM`ZN&K+rdn44*p>Kbev+j<7vC<l*FxEjz9j*6|IwQbv0(Y<{mcEKiS#j>e7l|WvObKO2~mCFE9rQUp5TilW-`*0aSw+f<tEwxMP!GZN5-$B@(xuFw0iE}?V=1@a72w)vX+m=Phbf{%D;NG{ZdBpKd=Ss8oWYC-0ej~m{E=``t;rMXJmwgb4QtT^}!OR$g0kUC_?)S3470}9+)61(#g=-Dfsd<gWc7)8%3idj7n}~->NNRVF@1JTF?+?3q!cwgNkB0MLs0qN*YSn@vu49CXOQG038XpMvsAa9TcFr}`ujkX|?j@NoK<fu(t(Qvu>6tLi{(u**NZtjunl}@*f<TV&_BGMBT`m{@$RuC$x~spua6lMKp78EpQ61io8h8K^aej{T`&aIm_QD;J?M_cz1h{`Q4qXQOtN~{vuAJ6RPrIQd8JW}oWQ7PHFpwj6k9iw@{cjfVhG9RuS5Yf)-a>B6@Pr$_05#X`5cy;(3-J|=n|icQ7||eTSCt#&XV1&%E;9>eJ1;|@2o(C;ZxH5PD5P@NsW_6_h17^%8eQO{mx7mpru8S-2EN#k7!aS<4d~Cp-*1W9MwD0HN)_Qy3m?Fvlq6q0@12}H2(6*Wq?ldq2!3yTgb%=KDoHSbr6Qvf<EAtme|MdMC@c+zB1qXR@d0?xx#QZNoPtR3jyD}$U0(q?455h63q3o=?J#FDtS$<y1$__<Q%-W>v{HMBqlS7hY&Aw$uMs|4+;oK{1x9(ChtaxV0SwO`RFF(W+(iw7>w}HxBnEwgzK~5!MZmZR&DZSmXdilj&8td#d`@8}d>n-Ehb(t|0Xr(H1qFqxat!ZCYP_JkrI1dV<5zx@AoSp{@w_-xT(txP9*3&e5l_@e7Drb+ajpObhP$TwOdwi%tHdOX-m5%InY@lWF)K}?xC(-ZE;=Ee_wxlfVj8q)`acRCdS7o(>3!yXA!Z;d?D8`0tNb}(Uu!k>qt#qC$&*Ey?7a=87qdGN;j}t@uS-X!#R;mf6lu{uETZP-VrtsnyRdIRruF|$lz+;&fz+2UW`0PhMi-6ARgUTOF)B3q_IX@$uM~P$VXtrygvAp-WrE4D%DR~RR*8h54*7Zm!8MNldUs(_)P>s9Ri`a<CiHhof~lZO0C9^UHz4V|oG=S-jeFt_ZPc*11Z?<(xNnRccyk0#*ug(T$Yx@gQktItLWtXhzTW9j^(tRF<uW;OaB(l$-wXL&q5Xy;HU>!3osC!PWs#B0BOyvZM1ol_N|Q-JNi(NHWb^FR1yj&wW@)~cxa^qGxtNl<LB4jO<j%kjB8~D3b{G4P9eiDMo@{=SEQcYh^B04H@k@kmnrmM6ofW7|rttm?ECX`U3*g3<_pAe@E|xh@6uyrYGmY~Zb1Qm2qsW*D4E@r@V|KB+nWKZ5BI-G2L;VkHk=`s!a^;F{PeH21tglL#``}a&@gm5rL29R^1XT{b=d3Xe3TG&i@?%lW9}wwx7|pKIDpV1d8VZZ{%BfmH(8=BTRVzNg*~NLUTL%J6BOA?^pf9xlLbNm`*6LoA!s-i7Ct3lw#W&974EBo~f97oZ4cI!hzfdEp!*$gE#i5v$;t2vs_Fc_?4f{kz8d@@kfu-i*IUspN;%bynu#{BA)OhF~YM+Xu8sn^O)h{>z@^NIQ>q*3t;$+)RV3_rw=!(PAfUp#3aZriDRo;;5sA>@FGiHHXIB&(x{Nxu?kvDDN1~kB&S>zExU24Ld+>(L*dj_kxkuZ)Xr#444%rFuA=7wY7Ai|{WvqQc)fPPf7B^a>PLy()ob7O*D)0v{d;bd8uCcG^oc(sTzJxy(P_=42;@B)=?!Mjt6izaLzq9<iqAu5dFID6?Ta}S<1Lo!&cz_%cz6Z?|Ij_KgwlMnughpI>zv3DHE5kS||I3R8UgMfITJvvkRJ&Sgk+qly_lVIvfpr9~b$XGmo=d%Sp8L1(4HwSevEBy-BTDN1y_~jd}Qu1JMLRjmn@mQucO75V<gzOW~)AH2keEH4_{-5t2J&PD6_!5rbn!!Y;aMkQ9Ml=#(x~q_~5ZRgsX(jXam`4B%%Np6a;rARwwC}{aXI9+Die<QY9n8P@%Cvwwe6*>_x|>7p2oWKgN0-2t4Pb8OaYRxws0;9-j<?jty%>cA93LN|_CvD(d(Sm=G<x-c7;7vH(;V)gYy4A*bQ;jNpbyIUL-Mhsqi*_2lNo%ck;WI}6xboi+`&0cVEX=rRW&EVT^|C)H5#J{eYCoO&y8UuB(kioBeAI>sz@JfcBjr6oY3v6%uWp$%`|R{VB%jwdyAv1sP!h(bR;k=;(UYQsX%50@BVAt!v=@q6Z)tc%<zQ(|G>~KSmjir^y>1}@}ReGvgcjno76O1vMq!W7muOE)HNQnKnHFGFM(p12a_cdC)XQG@%52pS^-i!6Z#qA$r13Bg|mJhg)Z^=dZshSM5ahNwD!iVW!FN-TQY{rMV_#Ed*Ngr*nkW?25YwVla+p+2m%}>Fxf5`>P)@;+s3BCHtyGeQE-Zn=)eJ5l*sG<t$<Cek6Y)$k=cs+Er+<HG@+x?FB<s(;_FliPyELxg`}XT5Q!#5%loKp$7lzR<TXn2$hw)GA2;xQ)I8p`c1Asf{}Ly@i3x5Z8UA(OM<(_~%>y1VK1|H(_fKOKw>NVWLA#6al#l8#EZ>E!c7h)#P*5l*6fBSi!s}VruBqd~$Dr-PB&63~X_S+^H}*@1_KWI|ZgP*#j++sc(%1prigO?qY%gZ2jIs5@ZxOVa>%kE0ax$T|F}5g)+T$E=VIKYPh7M>UHfc__X~hU2);K0Y3;?V#<8y7+r)e*@_ytwBn%xk9^_B=}d?P|V*N|<4j|pj@&*bnU5B&Bnes+GGAjaYrXmZGJE>&&;V~<aZqKUI@S_3G-CHCf*7gm>UO(uI`%c4GjOO5PO5V+>=GYWJiMLgCxMETCH``+Qm%!jvWv-r>MV2AEZI~M2Yo;S9>{weH)S`Vp_L7y5X)QoK238y^ScO%g#Ey(I3BV^@@g-+#8RTfI(w!+N+$}qYW0_;H?36lZtUP3MaJF+QJ2q!@vhFpj;gS{Tg7<@fKb@N1bxgg;<XP8Qm#&R5%A<hck{OyO1y#v+Tz_tV34XXYol%n;);%U1}0bHfv>h#;!c*h`NnV9@yVd$(7HWTc%fa<Pi-r0lC+4{bR!Gg;mq&~aHdo^1hZ&`EM`n+P^xC_cagTOUxfnUQwvB;YikO-(Dk@B+*gkQ*xd()f1|G}`}^h3x7^mt5MLRjEYaa`KJiyY%JY%l^kgXkDb@Q^qi%)oNs8F+@+@8T4zVy;<PE>=#>AhzK$M@@ucp0(FM?2AvJmkLt$aRyj<I58?sn2D^V+%id-QWCjylLqdzgG^*A<9sw^0hs}Q0qmHIPbC^gpfG>%c){Gdm|)knK{VpAhA1cO>ao4&?AgtyQ`S#9dws7VHcWNH;c$TXDndl&0|yAs2YxShBILvk$}>b)WwEZ=|CJJrB!w~8U!P3eTzNWBeYri__EBb!sXfQ2DjL0+L6qG#sve(0m)@ZlLo4khO&mb>&{gTCgfeqb^bcjmn@+z&*Z%)m<~~0&eiANE+Vnvl-Sn=Ym9e9Q-tFX$xXN(M>6|^s7^?%Chn8s?jp6)e>X|IdI?F~b=k8d7P+lZ&nNHcy^kqiU4V3J%INLKin`uk$r!pv)T2#{c{7vT<FCU#U?HONx_GSGJKP(Gwo@VGnYT_~R@gd5PEH;%u%nfvHd6nM7xZg7b_&9P050RSrC6XH2VTAM~G3YMw#G^jY`eXi1HH?^!x@>3cmd*Z<WmYoba3De|rnY9ha}1?!JF&xqEjenRUs9M9V;Hr)=2odzDjpHlxe2yXDxFR$+!ln2BI^?Ve5$<~n^(SkZNkGrrMpf6&fZSN&LY2lzU)+1?(ej!G*l(o9mdG-(;^iLQK9-`wGq+T<^fp5#G;hiLI4S)m8*lXmCN%e#+BkeJ9bDEJLYxO#~ijPk5f`mfKDm(cI;tRDiQUIh$6$T7kR)Dd-#tSQ4!&Zk4^jX=guBaShW|uNjdrFx<4Ixf6?u+tyq46N%-)gv#3_Y>+J$)%(E>NP&k}SVT*)~1y}vqgDT8<mAonft~}y;K$TNRLxBV~Sp~vF0w9_I@7^FdI3a@w4<6jXd1~S2Sl|$YWtkwi;9?tdK*1&>T%+njCgx}_Sa6}DJfKr`R7ni_VEtxe^QH!~g#{1-6DSS(n-dg7P74^cXvj^5K?iTM;Ua|xC1`-+gbX&gz_hXPI2*L311Tr?Kn4ni3PhN}RIv*q;U&RrSQ1kwQ+0Xq6A#Sne(-|XJvrHMTG^2i%!WW0NrPymomNO(yCJVJB_uE^Cn_Z=m=Y<Qk}@JuxdNMvds!1>bPTfS<*8fuW%*utnYvUbA#|jQvD}(T?RR-DojWKJzY!%7&32D{9A+=lU5_oVdvMyNSFKOI+ONL;M40)^?B_eJ(aFgNQV9qMWGf4uq6~`@d9K98<Mkd0xnP*2k{<}^%R-Dqf`JaK!y>UD6%sSUc=A8PV+MuM5R8f7&-!QI`N0p>{~Sgk_peWm(@G=4C?D%lYH?ASEUNh<R_l@+21?CXeBruM;<DT)N&{8}z|UG)APRf<fya629XWf79#LiIN+uL$6l(c{^2XlVedw46FVcwSBAj(jq`go<y;?yL6sMRD84G-PTqo-p-Ss>BKZk6?lWnaHr2F8xITkSmJmD)?(3<NCI^<9&B)_$d&!RoTEOp&SrJ7>|IJOE=jqpf^*{UDRgF%YqF*4Fb3|*|1q1i^pOq}ctAT<^ewIUH{gNX-$J#{E%uFREU<_>iM=1w)hM70j}T8UHB(6%FlTP2Cs1cO{jutJ6^Y_&a=9yg8$nOh>uY=S@;^3Ts=#m=;CJkK7|>CZ2AG*D6^rF57(6;yeCh37NRf`D4^RL*&j;Q8=0ckWU=CCXFUkH>wzHRje#s!3}Ya9F`0E4G1<s;xq_i0;-2pVSfFjnb&9U~$4lMOpv=KnfI9TczBYl8{i0Eygd9Xl;xJGO}Df$QZ8pq7-A-U6?w88ML$BmSv(j(AKIpNRgr9p~DD)A=E#{m$^fK^5J{Z<9UCILMrm{6_M|;4l%~~kuQo!7$wV<(=ihp`zJ<U^Rv7!j?pFb8C`}jwbsf~K@4=@1!hK0%}*CQbI-k5hVfq5`=XlalW{jsFvtxdf6c&5Bb{`AS7Z_W>l(?(Q={Rtn`iSs%&BN%&k#1`>{m|TaLw%R7~}i<!go(zUh*`2jrodbpQU*Ygc+J?GEMZ=wCEXk4Xk}524@QvDdL2m6#5#|v#f@|7$qmOvH1y|&Zcm#>zHD!L^+G)B!U2=FaR7FkjUfFa3~rI$Ko`T4~Lm=+vF$anqNtrCi;q>9LJcQLApKw5k7n?9Mmo93MChgAwQN={*3S3veF_q73{!Ci<8`mn?Ohu>))Rm%q0YBJlG<sI0gUv$T$UGEf+p;tfFK<0_53|0>EX`BK4)&cdg+wX-$2%8C;%$Gqv|U;k$}O;z8-#4zm0o>U2eD5|l0&@{-^?BlqugMTU9uxkK~vf<({j(eTL2$Z&k=b+k5aI8=*HW_yNDQ^61OYy;fj<?_}lfSM|I54w4c0A^s!A9p(;qA0Io3X=u5TsFlCK2CKwicOq(w06xcp;N7!C(iuIh;Rl8nv7=%hrLqvcuSb<7ssx+PY|i~G8@irQt)jCsZBMNUXWHphWs<+gpQ~1*APY4`z>)b<J4=3{AUC=5C)lRQuzW*12#<OG|@VecwFeX&O%5{JBYfGDYW5qPXqqW)D{C;jzMgf)3^^+c)L&7nc@XWu0*U``P5{9udYl!e5m{B=PDL@^Ette<kwi88`YH1>Tcy0ka7wUppB*VcGK3GvO)W{>=?i$Q8Gy29VJDouA%vs1PaKxgjm=CVJ2CD-jeWE(OjOI%{FrKVJ5y5hYEpaT}!Tk_rIm4n>7#bi6J=Mtqnb*g=Jhql!OrCW&PnufBEJm3$m;36vUbm=@9n2Rt>7vQ<#=AIcTy(OJjOIs6$^N$br`)Ngz$vlUXMIY@)IU*&jV&vGvD2BDg|#LB?R~z?}@;cjR=s1hBv3H3IF9RxmVKD_T3Y22j~rEC=4*0``F<Yf0KEJH*uM3)!ddr35_|#{#Mup1m8k4d5n+Uo-Fg9~Bw=mm+7h^Ybv#YBAmhzx{*Q2Ws56>)-PL3K)Xut$T=};cih&&R_U|@<yW!ATTUgCW~wKhHiaR3U=|kuZ=A7fWqJqYt#A~`Nyc3MJ`-Qa;cRxm<$_x;RBU{ruAiUiL_{xuqZ{zWy+)kB(DBBK{3KE$Q;(21W$_{R2iZo1-VD_-{ApWP}3OLiCLVV_K)BK9}@^|a?f|5rc7^{te3^=sNWCWAT7=s+9vhe&{zE?o<XhpA;HYNgp%$cls7|#G<Carddb3i&H9u6Y`ActIMjP0F?L!0;@dzC&4zjY<_iM1*IlJVYXl$3oQt6U0#pWfDwqrh@7u6Pa?nRWK=vKpf9b*{+x!)c<D&*k1eQRLy;IKqI#W~K17V94I;Wi?64jmix&Y)drZE-LncLet3m<sWudlJ}g}|Wb%(=`$zMtL8u3o^P#nCG!8+hqQe4yQhJz^%Nr?v1ahs_T0xq1(2#faDLpqx-6J~lf}#Fv^v$cc_?%&&ig?&Ur@a4+ULGh4A5&Bd3(fg}Gud^w5RUYXgrtBP`GthUSAHW3&t!DZ(%$_m`H^^xj?h5ON^?aw}dbrve5_95)Fe8Ghrf8xK#v?-D%r`cth%@^yGKQf--t*o#v;lql!3O^#rOEg=B{Wm0tAcNS>>bF5t(q`+ej(zG~zVdrlXQ`&cw{}4e+@RGs&q))^z=}$tls<aKR6K_jvqgWSelBgyq%|fgseA$c4Vn3lvXiEfT_k1%(ub6H;}E749~D9FTS{lT9k*cUb?Qi03>}87@;61rgVvvD%1^Mt1+MkC;VgDqcSq8bk??wgQ~}r{BrAr^nGL{8nA6rV7v@Pm7D=dFCF!xc3arW~&wTS<``r@``E&2{K|dR5&~nqCNt+wu4pkxl5_?y!MiJeML8kV7J_Y1{-$zL!&Rj{-4H}rp`j-1Hruhx8bUFs9hf(wMG(dcx=mQc6lg)rPwQ3<YPhHTRv?-ViV^HKn6N@3}1;T(ZD5O+D!wE4;8@9z<^M5o+vX%%<3-C7ko8m;~beGkKNa2x}?}zNp3ReP>$)JXe+Yl-vgVRDkG7isBHpeSexx_z)LAOf*@F%1!PFq%`i8{;lnj@;x%+ph*!97B_beKRcQzn{+Gz|uwwLMWZS5)>7VYgU$7)NESU|{L}wrJla7?EbFBsE2sB8G>Hg3Ryb(UzyB=G(h1UtYgu(L_4@a;edTJ?~yBoAbWxNMp7hICoUxbbk`H?ZC&uo{}nOcW8{PJu@=Q_kJb*zlO<JSjw4Yux>TKGOu=PMO}EH1sqA94bi%ts7|R;YgeB`gBy$;N+y64Qw*wz|AwBa0BZxa^*E<ddnsly*!fBLg^V9G8_)U9En_rKM}F{@)WbjDc%CwP$mS4mF>bc~cExu$B+4?i@Y;w6CpR@-JA^eHbsil$!dga_k;%{pTn_gL(<Y$3RgGShjkz{!T}4*CEt@8H_v!y;OgH)JW@-TKi(K{zk;uPb%H<9epX26Ux2qIDYx8Ns(;)e0gTAh|XBkcnMP>FUGpC-YEqMd%veVgwHle|?qz_EduD8PSc80QBazu;8m98Guj6uiiFoKdgN$uzK-L(*>N9~^xHTlnjl9gaXPa;p)T+!_|omv*Bswtg+cFCyRC$S)}hC`2NRiirAuW<Bld!VS2tNy%!tWcz|-m4v#$7}JV?iO`o2UW1mSAF~s@QMz+gKlU0`V4pU0ilLnwh5>-W%kpB3yF-YyUDYV^#b#wnvdy*1Gnyf*Nb?iCh2z40MHx`nOK|wTiDlcc9(h}$I=zW<PGwBuY-S;1-7_HUHlK6RRzn~CX<D5lt72v)_c7>t^9!)_)MO^(~40LL#8`f!`y1Q6$WQZ1Uq5V9u}5C)Lg~GyV{zmuPywwN|=J5ssw-n#<H6CV+0X3e?vKMl?t4-HX~3AW&10cDgEWI-BG$P?CCn?S#p{{zr{kM=$e%QarmDeEM<9M0QlMFy-@cEkI@NDwJBIhxK7ylxTn{4*p}e1oU&y$(~Ebr22UXm(-@y^QXR09QZ<utD}re#_$4YUI!gOlW_T*!0@u81;91Z%3kP?w>-%_9dghgBHNPU>gm<CytXaVCSDHn*kMj?_ly(2a_`0cpHlTxF6gNVfxl6(>#K#e#RgO|aQ-Mb+M`ZS=lcWj?E&5wtDZfgAgZ2w52EM9!i<Z7BKDj+>-(b=vz$cPJGrX6a_bou58sF{U>{Qx(og13r$_C#lo3PNe-c(AEw`!fhgWYm?e9hLhNzPdL^PxqdH%_SLV=xoA_r~{q==j?mNeovyT4M3rO|mE|5vEh(PnxKItLMX>2p=X6YijBD1%u^1PsIolhCi41+`J4d(1GoV!LMD|20}bjHQuCa@C}H77Gc)PgNrzUF7Po&M7iY4NfU|!P5Tqu=yWIg_BX{}uwMOuLW{9o&vK}=bp1OcJK@M_?e?u2YXs9Zy8(wt=Gw%!uU9!jK#k!&p#!rD3<p~$Y@|fCmKU2(g-`l<LR)N^U@@0Ild=peJ5|(GOA?yR`4;Byh>IHeVnouOrh*-mW3E(gC2<A#oNvc2FsGsm=hX@Ut*>%~@xz2fngpkcgfF~H?rqD?zN*Ck!)<#74tXND;3D(UC!+w(QqE#tdRP)KxSD=Oobxwe%Y;GB`Ir7js<&4Kjaj3|`b!DGZuEu!4^z+vi8J`DQyxL)sm=VYP>1tFQ3`KeaadDuF6PBq0yHph5{~n1lw}TZ_NHnktf6n{wz#XM5>ZtOT}Ii?WL>9H*3?3HhPbh=qG~s>4A9nn3wdV))ATgPF4Mm63}EWUo)ut<)OpIWJYGGMj@iN)whDqBnkw?{O>mVZ+3=z?ev7|mLca!!O(s)7;jhR<i5q<WG#bE+a`oLa2##8HrkH^^0GzgV+(;o?{Yw@il~Ah=M8|q8bm@DEq<yR8+_){UM<{1G{#&|tR#NBGqH?X4(oKvBD7TO+Xqd8Z`|l8JwSLubIM01FN*!dR<Pny#r9{lY*_;YgK{RBx@0z~Un4?ehpH40*jDI|(lhYCWzW(z@n47SYvv7H*Q?N3>$Jc7pa&sTbYyYX1NSDkocQ_1Qk4e0fRAo_dBgGhj|5|PMKAnCw{MG1B`p}LI-+N$e6fB`pi#O58Dj2rIvg!85gB)q=>w~aMrmVDdyObT&$qB{q6mZ5f&0aOKD4M03+ZhX#0Lkx>WNgx#4`m!Ik+fi}-@Jn<4(^#Hf1Y#!ooPP7&?TUIU~Ar)YeE)+V+8mrL&cnT0Z`glcA&-@lpHaerAcX#XGe;{&Sdu8X0@;~1Mzmzl-_shEtI(3+~1R#mUxDZ7s1H9I925{TQC8yx9S}Zy3{s)fkp-j_N?u!;9PU(3-|=TgZM-v$5>zUl3`Gr$^f(=j*MmMsiH9qp~*n^XXL@IqUIJjSSLDKfv(|R`SC1I`E~CcCNFcA3SW&0A%dmmOfNL2-VAY*4@qX;2)CxlF~aS&B3__`s$t-Qsxm7(tO+V&>LO4FYpQ9u#^*g$;hk2+0Hp7&+w@A1V+Kokl57~QsX9G|ilVWT<8|<cnjkAJ?<Z4CD1)@QRFjG5xQNyqb0LHQjPRE%=j|h6$Qoi6$?U)zPI5W*i4gJ)`l9~xx+D$HS$6vqBEi_qNbUVuke6f9#Jj8MlG(hAD(ihMqb6A${Bo8yn_8#!e#lxiahgU7AHBea=$i@wc(m+T_M#7%<m8_jQb>V7OW_GUkd2ZdJlRn-E!PyX(ffp`3*3C*^E@9n3^KaU*7`~_p1D!WBh`dv8#@1vV^q#o{!&?oIC_!iw{C?&QnSkvj6zC3++VADmtXck-9D=%BV#&9>WQ6QoM@7(XzH?a3>?59*T1(_kMq`UylAFOWo=%Pu=zS;26cTmZxb)B%p|hjn}hetyOffue)i`%B@SjQN#|5L^`8b1B;Fc<1sg|uq~#WZrm<36bh-;(KkVE}50aS8t`#ADicC!8z3ssv28Ot$foG>~*y5j0EYNF^6xJVLPjQfv2XGzYJ&+GXVNPi|FvKAOw5X*zy8U0?!{=W{cNtXl)nl>w2~!PbxfzlJqycYRLuhjv#CD`O?6X}1Elp&r`vMnVM)wAz(tFW1tKT4$PZ6Ru1W4Kqrn7~;x3t?T+M?M}6CTCvPmu$eo_L~KafcOauqrgFvCnH0;-bccn};Id3_YcU0v(wfD7I#W?1K|e2b@ibc?%+Hv(jf~66O<2<aa<bVYVX`s>|MsD$Tn@2PVn`XmcQr!+>N3mH&}Hm1{u0L9@1kK_%N@dNg^OH&&ELY?po)uM>qw3AEYPE%~mO{>>*Q|8Aw$`w}x?Y7%i%O^?K~aJ-;SqS#`ql;I)chrn!lNqAR)-Z@YLy==WJ%D4D$O`aZD+aU%X&wx&Zp~N&^sm}Ta3p0W_6HNgaz=$ZO2-5)gjM&=;VLf^A(u2&JL*R}zq^sNqfW`%s)I=j5Jrl6F5>Hy^v-*_<0xk_<lsOf$eXuT?let>Lw1b2?P7YaeeLirjz*25jkQx%1sYObcb+24qp+nim_|hae<|C%YgoTOtAZF^*VPY2eTW`AcpSd&N0+fv~GNp1X5ss$a;j{OyGISh(<wn5ggf{|82U3{j)l1Di*vXcM4AY^A<$?6%u-(iMI;!jps?P3lBTB8M7G>NJKNJ`v(EU}@1`K0%Kp%OoK2GKO&e2x-QOUp|vyx*XQNm&k3-*rQO={{#*>xvtFATu`;@`uK>EK6>VQ`Xg%Fzi%)O#!RcgSMZ5cd(p1PANi9PO+3j?(Psuz6QO8-<5BVaDURW4mmPzt8&p04vhMW+QQ{nHy{3vjzg9^u3EXA@6}io2jL`L{A^MOOkmdxFIgqX1rFI`OfBkqDlHLUma-)ga;6~SZMfv$rv1=(X;l^EmY=h6~tQK@<Q(1YJ-<cgS{(+R-p1SK8XR`6=Ek3IL_Qpr6b@S>2Qw}^J}*70{NvoK<4Z-&AEm3TkkjoatBynr542!2lqS?OVlB%4JC-7UjhngHBd7p<@mbBIn89_y8*Yxbcf}IgI?qk1yzxq8XB7Vh}>%F2b_j=Qr6aDo7x`~K^f6h3efD#rvw@?kG_WRMFc4AW%u99?qEbt;)~q19OyP;0-OO#5vrOMb(C%aEO-LUT=#%#y(oyRY7%vsG6oVd7P85G6-to=#*uat!yI;MxI^X(XqF_um+Px@{JDq)qF1|ZAiiVZ^1)a7K(HuW`h8Capo_3DA7G(LrGV#8uSTiPAQGNlyN|0ARuY7>5LSXIg=a(8=GsO_*vSl9bA9z1AO}9n<*eGHn2{3V(ltdOYDxGU)|ge4SaV59feT(2h^oweR$V$5pA?1#auEM7*g&l<Vc?cXsXm8h|6Gk4mCosuO)vAEGviBzol)Qi_zo!yBUAs8eHw=8?SaS4@8&@rO2W_%(5)6W@!S#m7T|od3ooTGRHjBJuJ1v{#u81QYFE>%ysFt^Tfx<Ay|Zemty40ptVd&Ex9m{~Pu673D<__ZrDPrbdJ0cd3Ac@8rkKHz`zQmzE3b{afX5R6!$b65UBN%$DsF+>*NU$yj`S;XKV+<Z(M>HevK8p45C%qU_!$xaIO9<5XI>&{C#LyhM3%8d14T=bvPwgR7Zhvv6Y}g^%E28}9~>a?iD=l8i{9D<ep;X}%z?WOjIg6~A_|-!5Dn~#Q9k@nS9uiv!6Xi{EL`btt6$%E4Kc-Y@^}F*v?elIP%KsF9%_fD>mc(hwgBcpufg67i8x>koCK9!9$Y4<#awgMKh^g9m%yiv$3K0C-McOl=r{I6jQpMdt0b^n)1&e?&|M=m8LS#8GMaJy#X_9effRaueVfbs_c!n!f-UmWx;Nx;%z0%lPG;H+_U5sIySJm#o(1Td-kAT-9+nhyV{cN1Pi*OlvjRWw^IorgC3vlySKJ_0;K|u4QH#1V?(p#3G=-;lx$LDbvx&;emFkv^4#OJhx5FSkyk8#LRZzb1ez|60`nV8HsvqxMEdWI8c`8dV^vh1}x9&~sK5yM5ui`7l>d9tyf6vImBOyewHB$eD^n`@p?<KFS@{=(SRX8;I_i>iRe2LG)TO_*nkR@}2me9rA$QgBAU*Jcl4P;ntNRoP1(p|A>Yp7k@&N49;2uw+U*@d(OMDbNeuoOMkmCJ&Pv++^$l7pq!WPy}mf>%>V&JeZ({d2)s+?7~iLFuWGn0vG0g(`&`#uAf{iUi1eTY|%LP2$^gtmcfH<8Im|+6s=OhBuRpGIKM^8dP2o96a%Ba@RHCkJUR+TI2#y)0l7`ilL;8H3-LpyNzQ|e57?u2(%PvOU4%xHeg_2-4VO6nB-iZL$ML{2I<`A^Jh)4CvPTSjbv=e=YUvw1mC<%qq&^<hc!9`cC3TZ$6u5$e}RuCe*tT%(Bk%C5;7LrG@gou!+I!7$Gsjmon+W$fz4q}w}HizsxG!r(lJc)&!_ZF(Qpv}r(uF(c8am(OXBQR{4%Xjh2DSMp7q1_NQ{E%dj$#sq1K2GjyNS|;$uB%q~<-tS7V#H-5rbzP(j$UbEZ3qyj-QjdazoN`I}R_DF;H|q@1?PnqlgEkgtBDtv9KwuU`VVgo40{JJaj^P+0*_a5YBD?OTDDaib@HLv$05S%WXc=dxePOutG;%xv$%fLLA&8ee>=;zrl4{6Y+50}!U{)q@?*!^h-ndmpE_f~RDczT%7m)OMa9cQ)X~?tm!i5(O|X@QbOVJsXJcmd+eO;YpRfs@u`4&k|g)b?J;sKX-yF{Z0M+1wpljv^y6_#m%)65~}A18i&FEW9<c`QWhr0KdI>BfL5Eh{7n{@`BqLCHHWL_1eshQEP@2NfaEbQUB3>w*IhFRFtDbL;rGotlw9`QNdS)@pm#!<4O{^+Vo)y;y2{h`JWmj@XolqDB~C2_AG=a#9Zi$Z7NuunLABW%Ovs6`<|1>@vefo4CYQ-6Q)7M7<LS&fvy0jKkTO8m!3Hq<zlB*voScUU);l>wz>Iqfjr?AUguMr5NH&}L>Dl)**R<-PMAHa+ZU2I;=C{~Sf8@(r$19D7htAZ2pZS(*s??Wzb%8;pMI^_SMHCEHR>64p-p>H#oxkh8?ssB?RYvp0W=%a9jTKn2+86@iXjAvFf(^5of${R=?S|fI6E)A=YQ_m9cm*rIeUKcar>4dIhB$=eot%Dkr?oBe<5tgIq*99aD;pV&OR@?7X}zr>g0u;Pcza-pcwel1KcE^@Rl%w<Jg(tD64H1Js@z~VhR;^YWn)mU3(@n-Vn9FTfYC2_{h*dZqs8JwuSxaAuHW}Pn~bdKVdO%pj!a7~)ZxHeh5V^fIw)K_^wftynt(93%^jAbq|W9^Ha)jRbC{IB!THRAGB}2fzZ6x@SR%Dp`_%?DpN*Smn-q!J_le8htL?vu3ufS^dRL{UV3@Q!iSx&1nL^X!Zu;Ov!WbB*s`(eJ8ha;?vf<@<g}r$F_gdfJ7&-*$3ov42izx{SDH23XM$k<X-BLa6A6NaR{CvgNy*yN4oW~~FW!gGCH=XUq(!(#NJcuY-=T`q6$>|!s$aOmLc1JEcY6%$qAGdpzECp=RmQvMt9*OX6p>H-oxBz-G9W#tko6SZKj+hgGkm9QrJce;GE3X|Ljyzd4VuuTs3%1-~L<B~ut^K~M9ZaCZBV5RRhF?|f?)$lteDV7cw7gvD1z$(21WTvym{QQkeJLd_0MzI)FvTnc<4T+a+F35r?n16yIK6dxs3@@EiH%C4C*Hi*KFx|d`ebFX7r9ND&V~h%JmNR`2VS=}Xnib|@G$VQ>p}n?cOBV*y>~NP<-GGhM#&p^juJ^^0Ng>nxKaWHBcmzunZd>`{wRogxJp@eL~cmSBg*n?KTIV*z%g#XqH1$3ys-5uQxX9MD=><}(bUfN^okdV0dC+IYEYM@Wb5BdU7;ojclg8aws_%~aez<I-c?t3VVTZrXPHz-JRyTmWp)T@1u9>n=E)!rOd7*O1`as=X=<f>lI*RK%@emp`%YUhs*ZEu<$ZRk$s@+NSP6yn0M<QV&c{U=p`vG*lTcZlo=4RkCk>KDsXSNnwa=*bV53<44P9g6HJh~v(xgL8!qhF{OZ<=rDUf(hH)vO)#Altce=S+BCFNGdp(UPgHWc05d1_4GkdCOME|GgZPwUBhMmt`0+RmnF*#s*jmQdS7z~^$WScv}E7GnedWKCBpGdr`b_)+;S8nfIduOJ+^9rX%I=!pdE*gQXM8m4zX2xzfM+gq$GjsC#UeoQ;R;KPN7=uZ43ft*Q+)zq5d+#aP&)?&vgZGv)W)y~)rQ9HdE@AQs&NnJ(*l@bnf@H?0~U>|J|SE{+<G5`DmY{nHIz75867S^dy3-E^mIAgALyQEVx*WE<dyRTTf+6z)p;WA6TqFfn<Ix?NW0=_(@uNIC7bHj^*vF2H&hfOvJ6PXAW0E65fY9X;`eHf6zCox2UHc<yUK@JZlBwC<V!J-{H^pBsCs+Ob8#9;zThCcw`92$d&`dXP0AR0#554I%Q+qwZ3fM31^j!daMt15m+54>vaU#i)|IlWO-Mq;=x4}#2NY)Shvk1i!F9UaJ30gcS7jB0i6X$$U@LEc5{{8J|bv_6!|$iIi~eN<YYSlnLGpW{H*$xS+_o*7XtrjZm@H8LBA%~v>biMSgn2QedOW4}P>UCZS!r(|{H=3Sc0Z<;XVChbB$&(#Z0WM7*~(W*DS_Q`$c08ZParKDXzV3tpbT5`GE8UAcbLwH!ESmb7dAyX=mnfEoj4o%r=H6NJ;|2sr^5?k8JQEJ@P<9*il*+mv$g&wBBH<^OR*jFmZ=*s<PCJ|~a$=f@R1BcObwJ{(;^`W(&npja)Ff7exF06&pI7VcuOt8fj<;u%OB46}9PB)H@GnsI8ZA_GUeh_Y-7(xgw-`#kNEJsTf%j~2W{5s)^$=}qkglCd4kvCChzkC8)hh}9DK8feZ$f(vv>7xEGOg41S(PR!eUlh`t9j)q3Rc;r9xdbW#5$M^dq|_HT3C(~wv$U{e@HGonc;{N#%}9mzWmM4_fS{upEFv?!+s08C#3P*#h-Od!)u`_U;o~c&iK=3*9($j-jwp34EIP!{38QO_fWvLqFV)zz(lt5k=xQ|J#@MZ3@N4jg^@kbHrxJXV8aieF562Fj|H0q|*<+N*lc@>BQ|0#a9U@XEJcS3@>&~EXx~92cvhUI*>OMhh7r3wayf6KhmVq}wV@&mo9#p}n00>EN`65_XQb~vzi|U0L6e$%TcsM!)R69F|)c96R)~9P)CmuSQ`yiIMXc3CDauw+T4|jZq3LBxjfO;?S!g*)^;mu7}2`T6&#BB0-z}B-X42fsW6XokHfX9$Q^<LK&oRsXId<=BU&H5oOa*Fg^ait~3tI6;uK{TC?l2|)Dsx^a`4i*+HiiK^K(VlRUBrm|vGDJ~c7?1Ng!jYtZGrGkCPIgW|w9^yWx=wegAfLfF;%<4cfs1NG?5-&HY9PX>p}m|<S#PPHWvtCGL~&dp!d&d|iHyY+7y$5TN`+h-t=p%l*g#_44KjQ+Cy`^n&S>Q2a?xR$e4L5cO#k7>tzC#ehuRJo1`jgQKu<*k9OCS0PLi~r<Ie9X!pU>Z4Y^nC=D4!lUM8=BL+bA7eHL6*WC$4Tv4NYoLGk{{u3ji-e1=M`7`WyVK$v5-w=Lf_X_dCaBZm+rI*Y80IY`c?*GGuLKvr!oo}fT=ye}qnUQbcDZJ@gLLp(`APaacI2$I<SDGn>!qB|Y~lbM;=&irqbCujyPOko0Kt?23zjF4@&v2WW(K9{kZPGknYyS8$GZ`&dFF<o|5UBiBrxR@(uQ^AZY6E;aFn^HLUULoL$m1eSD<Z6as5I^=91d8RlDdaAyzXsd8ur0y%KP(Ei`-Vm8^IKQmP2~)ZisDGE5+))uW(jAj{C7e;1BLk6%goChO6Ha%`<_kd`=M7stX{GdbmFh*|L>eKH-<+TT$BA?rzk>mv`aEbYadiJKIm{*3!zLvJvjRN&g`~m)etAP@Vomu`&eW9DO#L}Vx<qYTqHhhv*23-K9F$O$?&`yNrB@-q>|q+Uf#MSCzYzkfFuvf$|XD0_W?7}`=o~DWT;w8R^%<K6`nvcC&sjQg5ofdcbMk)TB*oeyNlV>Omal2(IUW96`D*zMn?JRrL7M+?9wUB-=q8S14zoh9O_&(A{QBPbVF0y*|0$`uPSI5lBm4xAhmLcL5;VAKlLk5u#tLzIN0|)yoX%;vPEP2_3(32EQFDRSrT?QYr;dR-cO}m@{l!()>T#-*g8ikk4=$20934zHZrfnF=c~3f$w6A25-5K>!w=w|NfdSJY*l08d9F<`$6P2^c~<)MN5e5O-?uUed$E`baLhXA=P@XmywW_yY#^L&kuKQbufmLt&W|0tD_Jl!r_w~iNy#j5^(q(jh3<f)5Uin1EN7g&ul^*-J`XRzZzB(0T<TL7o--uoetRb%_*FI@E=|9Z+V%`9$*~m8r*<>HB+Tf=aJgKX^$5Py$Be5Cf9?C9+b;L&kfeK({onHF&J`#;;U8;q<2arCT=}~yl$*y@TLk10C&F5zD!6(zVGWDQ?nSVh(di58CSEv#8EebBtFJ5U&}Mv8{W5Q{4%l#6{#<z9y<BXxrY1j)5sk)nHMpwM#3<%MnK>~y1Xx<iN^LO3ZJr~KA!{Bb4Zwp)hiw}7R?fDpTn_7Mg^kA=ovxu0b(&sjC5{#9JdJ;Q+o!5$y?unEOZaBPb>s>C4!?aU~^aO$_!}$cmuU8P^i1PhU?!~pUFQ<(*0`5`LHO4cC@@b6x=GqxB7rNHm$zGVH=0{KTN)U!M3aXO$zospcRpBOyNahK8yd2*blNOYH$fCYx_e7H-=jzq9vQGuDuB-I0g03fz}dGhCJ>@<s9I|8_q6?<bo+=5Pt7u3`yr0JLw+4Q>Kz#?gt?1Uu<MZ517|xW_2q!2^OMjiWCYPndcxq#iV=b3cw7wS1|}AH9gj<<nbfmTZQKKFy_L0hm7}H|AP+$!ObM^!Fj^qe4Z(yxDfR#JWPhDCuU$`XO{^UlB=zN{LadF5ANlkRd42b+Z1?03vInDzn}2pkvMyWU?1@jvc-7;tEXswJy)xK`fGt&BC`jpmA=@d$o-bXVF26ixpDijuy-v5HK{Pdeaq=PL`XT42xX>Sac7WmB9@^$G5o|w36|Vz<s1VH`%<#S_~{-Rkyu<I73<%aR}kncyQBj67^*8h@UjhZh*;aLieoS7Lz>hYUnUc#`0l2`pJ;gYf|=mQZXee{c5e7zbOno&J)!*g%T-7D^Ob_wk{!Q5OGwWkvi&CwW4vw|CYw%}ttT~&Fp-9F&U9tP-A<sL4rYq*ep#{TL=*Gm@<?@n;5>mh&MT-2d_jj({F}nAkM$=%9OSXzokN(s`%cgF1l_%Kx=11tJMD(mm+Bp<_fgqSpp>4Sq0vZS_a3d>n8<K9*DUDEbulbr+u2xZ0}*Qrs1!3b`AN+ZfAAbIo6X+&N6Au$%#@bdqM74n1_GBMWcP0|bV(Xd#85ANInFdvf8(f)V#wjiq!FcoTz-W6T-Se!Kvw-UtEA(h?~pWlW4xtj&&2Z~9kmID+D_ec=pU=L*eCHe(wF6;Xjl@BzD#Y)%+K*HS!x@b8!eS1S4pI{6oK|rgJHHD1CJvdOE2f=sI7&na(GFHvHs?Ne%i*q@k9o{fFcJTg6Szw`Dr`(nK0PatLn#;uP@lTUc<l>J~D05#^i{|`7sP`wZpt4&}mS(%k~bJVyg9sUaUe<DOn0}L6j1;iDG%i3g&G;zP^emHSeK4PiJ<&C|gdn5XsUun(Q83b1z@P@Ay63@G8x~1?C-J)KCuw{zCz-x7itbI3%F(4c2+Sb-U+2?ZKN^&M_(frpX+fV!?$12T{I85depog`{UmEs3uQW!U>Lzu}NZHWrxRYxIJ?s~7iI;(Bpi^B*`$u{WXHuel+d%{9Me8GFy?iJ0iCtqqg&AXVZlVv1HFcWxt~AwNkZrQB3eMI(VB|0QYh%G31YN6xljHS1DD^pqT+VHFS{j)#qEgy90$kxw$=-B9FP@%^cGr(XcSDeSI3S9Kw#IG$FJ{c-Je_)Kcq;VPV<2<pt3e*_B$Wgsj}JBt5^WT;T3HNU1SRxmkURQJpi%Alzxk_>^ISDjIlV%FzM{-j)qQItCLTACc*K;lkd67q+!dgV*finz}00jDx=L(@O@*X4P~nLGxgdnj!EcSdq{zfcH~aFr4v)jvn*;)+0D$34GtaP?78h3#gAd$i;mOR7BpJ+fp#Dtp=_<BOhM@D3YrWNaz;D6loFwhF!g9Fc)Q;cQLiK$Z($@M!`PqG~o<dk~mNtU1wu$j**-h0~kkmnSR|amghRuM$F>N0dHpYPM(@q&W>Ul-ZD68xKt`l&iv#ls|wkq5)a6Hii!2lkGekC)kU6$T9eyu0D?j&|)tg+;vDYSPJd<!5L>oshT7e{pfp0f8UopJmNT9oBCcvmJ){=50jE1VHeUO%P9|OBWa>sf`CgxiQfobPms{`6YY}F$MH2R+k;Gj_z+*va;;Vx<?Z&w5~ijnJXu!<n<>;yydKQsaJbJ{Egp*5$dq<~EhwsMu;Af);1ENcCVq~DfS(h#7)Hl+NGG7^Ity_DdR#}tkG(9I49&qCQf2z4aHfc6kW^^67DY2#!~`H41QEw##VkmA`E`1Q@@TR1RW}-37iDL0JsS(mE3SFfkP6DwG&e+Z;oVWJB5p56z^$GrB@8UwR&+zbb}3WE7vc*H5Q+QzFbm5T5M}h5(*&ImbtIC?5BReqWPl_gq^cbw%nqV=J)u_x0p!(Ca`jNaK-_X>J7HbKam=kcvJ;hLlQfZTR!crQ2rPagXqf{1kVwy6mXeIR!AvbE6x_G{>x&-#{mFe$u~g_2Yyxs#;AIw>_}pfZU8ClVtgs20EZ;hPW0}wl<YQ?2$d^r*Ip|@!Df=<EjR`ziMY9MLVlW>z;L(id{}6=4Ic7DhA_&+N4J>TJb+VfB*`I*?JR6`>Wk|@Y&f2vQO^kC2+@FV{QLpEfGuK){K<<gbi<*H0H(m!y{pf6ysnN$m^V!GJFmU!rrlW;QJ9-M_)<EchDnkWLiz?_0+$<5SNz2&J*xYm#cs-qGQ^ej<^agG+-&^tVUn`13Wpsgjvw>Z2Ng}t(zq8pL{s7=sdqRRGGI!GBux+7atoMxbjKM{BTKYNQdJsE{T(mcZzJ|y{E8nK2h1g-b{akfTPDBSHCFT%BlYrRt=ep{tg>4*n7}uhC>}kvecW$RW2e%E;)e@cdh5=_n`gRp>YthBDeaGgl4K7CH5E*kmEX4)j{zxKSOmuwN<!HdSO|^@(?r%*8T$vQgy05onqwUKr%@O|8g2VliwB-B$UOEL_rtK9WG$D0YOExOWfQD__B;v2K%(VAHyyKb-M{d!_9WJ(;S&<wGA|nynYTHGSJ)(ngNlF&%Cnt+}=*%1zh-=vX<H1wVx8GBe92rvi&8IJNDE6#zNYDBrXYIpz*6FFN-gwQTH{9kKqGR|46(UjgZbQ<AHxC;+>D_g0(RQ^7{bv4jI|V0fz0O+bAvS(OJgv_D!U)tLX5)SOX)Dh!Za(y7SD0m(LqpDBs&jk{)rK9c?XtENwd~0+`NkV4B=1gR#;#w{8zoQ9w_j+w#i?2tH~Yy>(oh~bBtq|=)`K`S^=$*#deQec#D$P$rf*QrWh`#m@?C`9nNs)lSA#98IEOzRJuJFZqRd=Q|L=b}W*y;x{?U4CFriY1%Zv;eaMqyriBdm+a=Jsx@gRPaU}Y<~&Tm#_<VQ3)wqzm1;{=2Rj?Rsn%M6(ebe`5Nmh)+M&JWx5r&`f^ohh}zeI<VeKGB8{d~HpB3~6_uT4IR2?zwj+*(}EybTz0-gfBW1R0c}q(pLLW%}!>+q<Xw78!5v%iAkO(h<?P~G<#t18GGfV-hkBL<FW>Ku-kUWZGBCEWVf2>cAZfx7n7P5eC+LT8hom7tdaDaA&j=!4KP$z8OG-?)ZXC!EJUai+Q<@Hv8L%=?X+-N3PVSmPM3v#g45nw(oI3=)h(5cL@Z)0ini-jzG`|=!Y=pZ4cyjGedZW#ZP!Bl7KYGgLk$TzAf}6kpau*20zSC+fR8Qt$Ijlf8|3;l6ygB<rigki$EtPH1!AQ0O2-UigHF66JhZS^N^&=q;GP1JnOAo5ybAHE+np-C<`qLRpv8L6dsJdbVNl07#V3~zYcdaKZ#>1YJ+8I?hXM!c_Trs9(L11qA?r&gSm9_kq3eY=<qa060+XKoqE|Stz~VQ#sBBRChGB*S2*G|-jxdirLrq$=ZN#oEeUBTYU7!PU`M{TX2VDt;x3#G;$q#sqIr@*7Q!;(fUuuf<i_@|v5GcxN9sXx~&fXE5t`IcLKOl=tB$Xh}j^Y!3k}CvQX&REq>5#5k9(!OyLSw3%wDoA9>+3^=>?uZ^+ZF?SEUV@*fgwASL~1+kn>Q84A%c2t$ClkjJ<Q#bSO;~*<Jx)C$5OBB#mFYU2A^YwCwd8vGD#vApw$ac&@UB{IYW#L$D>R<rOD9-lDh(FL{RKbjRS6$dBbXMBS1i?M)Ekxt_$G4T@{NNGK4Sitm(K08yl|6=S88xz<7UWimwg%G%;crU=q)v_&ZHbCUcazJvJ`*Ntwx5k%dvVqcs{O-@};+1Dc-3ocj&!064OHntPrw@@!acV4_UkC{@6?k&;jJ=n$28AAg~`iyq*4%Fq}_bl`bb+)cL1?mlHdM+Xm}S9>WUYYqPA$=0_ZFdM5gX7fN=&M~o(UBr{id=d?KHM#T#S7;#k0@)p={}&L(Rv#L4S&|zy#*TGH>26bC;Mfm?Qcrm~35glR=>LcVk>Z?`4$cY5F?oO1^MzGznvLv7YXjapMPm(9gs4mRKqE$`IK!@}G}p^|Z=m-INp;=-uQ{6L#uAx5z}N5Lpbu<kR~Ya0E<c8oZMhap$v6#d^vO%nA1mQuLQ)>tvH2x)0I%<H{SzEzuF=j1?N$AwmX%8x8Mb$PIU5J8Y8-=sD|>_3z~3Tp7O{>vNG>L_)^sZP8!4Bxz${3X=asjjPy_ZQvci?$UDU>_q`-MryM!oqL|oaLTqB$4+)Hr1WXhE-_odU2T(jzs^9QEzjW!_&k?!*XL6ck6Zto8cs9lVIknbO3|Hl>)44s0=mn<8yMJlP04?KQ9peE(fCJqGlCe=?#{4ySuwY>n72;m+M%m^0>^|<-&8z9FP2Z-ugveWx$t|bwR&e>%MQv)S=PgeHX`yG$U9`evh==>~gactJXP+ygqCt}mKN7qq-il>Wh%<fI0G!SG2?b$vXweMK=Px0R}<J-5wix&WGlK(>x!FGvu--Q&7wX~1{YG^b{yR1rXXvKdMhBg!xUlSVAU1pDpgKn@m6Y+{eOu$b-JTWLyC3@76MNsYZvygZtmrJbHVjGSqfdTYEKTyNr<Qc{)rx(tbM5UD*X6;E?g$eU<1Y<TV2@Ga_Cgivv>Ir=W99}2!>G0Z`CL&6M$TeBPW$2?6J9S@YS=Xe2PRB`t)c-F~+wY~~(KNuaUrlXcMHt_=|1Uxq6p8A*gr>3M<eH6L@=C%z>)3|vaPkAC*7p)sBlm_qGrK?<1kv7R4TF??|3EjrSdHL*_(L%c=s<TH-S)d&4VPHnXz`eeIZ|Z`M$mEy)F=?w1@t$wKTaJYwZ(~j>6KSojUkXvZva$R!>7K*3<%?ui(24beijY|7=opgRs6a*Bj_+&6ET26bs5t%RRCnFwM3-!w+?rO!t(S3kw9Cg+Dc~gzviJUhaaW#^(r;QsC&NLV=IlLp0NfE()<B-UvX11B6A!|s(;G#wN*P$@=^h`%G({fg0IZ`o4XVq6D1<hCq~TzNR0LmIQnl+5sQ&Md`#7Cbbs-PTA8~gm%bD1uiwlJF`LrOII%?x7la_#ry~%^iA_cKczCp?NB}%ibuCe04!k5gJxn?lQ|3A;3}pf{)a0bk!c9n0l6JWoiLJ*Eeak&|oB(w*$ucf&aF}hfif}1n`}>h}B-%REG#^W|JaXa@I$8Si3g+s&Lujez0<Iu<h89$eLhM5T2t_1V8<?fByGq+Z-DZYly?bD(taq!1C^?=)b7(P~uM2do0%Z@yd9XG%3WTnJMHUHk=!$ov&x${qrL(gZf-4f^9-S5~$Wxur|B293!j2ci{yP~1w%+xZ4~9AB!(W9*Z&e}b$VFCO>JROAURHwwaX9G#EAgbDwVA{j1=kt2iUr&Dp!5xx&V#Wd-muR!IYo<sm)~|-#AIdU(h@Iwyo5-obh-!yDzdq%AeC3@c&ZGk2w{ou$M2z~@Y_yeAgeCTW$8DjiMNAF;zu1!F(5E`!11aFh$QpnRlngnZe!|F02p6up*r>xi<GqyAak}k_^O^EX18QB8Mx=b&nLx1y@984C3xrL3q<h-%702^E#3yT5Lb5mMHIxk4J^s0U@0&ToQj(zlOgsR8+Yob=R|K968|QMO$d4hQ**IA;l+R#>};3unj~Ejoxn$h$uwoQD<(=XB4U1TeN$}6G_y{+c=Qb9c}$nAm49WxHw^sOV7Lc}%MzrYyp45|vliDcIvP%36IeT4(61K%7=z;ZfGQY}#pv)G@QH-Q{db<7Z!qoaJF1tNSk0%SyJ8C}z-nJIBVW4QZ=l&w|H#pJ=AxKCLFA-kil=C*(uDng60DHz?bF(pBab@D+h2rN1ReyG3P|EuIOS{c%A&E8A$m5EREA+-NzjGC$v(vpbn88&n*Lt&T1FSvh#^@tEC27_7-9{!#VgG_6oPI`)fhdw8fxW=WyquX*4i_4=rAvm5`t1ePYlhWfj+O8YVxG_OP7%F?AP%{jx0O!YOhp}v7nEw-zzC8duu<(Q2(-LbP6V%H&tq7mvDAIHl?w*TXwuw``Yx_H}+sS3eD8Z)EJ@md3|e7^B*ruwvoSBb?OplWH6gbeoR1SCVq<R)vv6=cLfv08e8jf;53fqLks$L0DT_N*lDP?CIzAv)b-mgp(pC9;`Aw%u&-&GAOI2z59kG82J}+;<GIuGVo*T{?71AzmCcc<p+lfBnbTg)<)iuS__$akun$3c37R_x79$oMTrIIOuvno|E5{1Dibeaz3K#EYxRJs`Xu=kMh|j61v~7ZyEBM06(HpXEb@IVRDQ&*ZNErDN!K$^#VRAo^HH>I`2mxih;kS>#+wp&{Didb`bK$4n0x4VLzyYBjS3(2<^)#1_wR~IpMRO`H>tnWQXdk&Ss^X(!Smsi$GkT$BVc4CB5m-el2?GS~hsY<ZPkU>Q-S<Y$x#&gOcrPCV(#MV9FHDEp9{Qb)5lP_|m^u_%KxHx)H{)>v8zvkZvF=rtc;q^GSJ^K_5{?xW6PZ-xr<fimmGv6fmc@A^8#31@0~@PrGTB!K)P+ASk;Q+s?z$FYSGrn+BM<eCa9-5&wc3wbPXQ0ZgL<pgh?L>E?4hSj1#%tE>tA_9Rv0UNJbF?P6gE?IEZ|k#?%WS9Cx9XWI95q-eX+z3N%TFpHm-Jjx52U2@a1o+%CAO~KTabrONN5AiH8SRlRrf}xk<kPo+~KretqKgzSn`o4-$wGjIQKlhtChyOI@9zG$su!N<bIj!qaE+;pFjgf*)z(HWH8vLX{=WbTfsh2TUWmUSuqAppFS6(WwH${__lg6vTHh^-enEcxXP<juhsu!63^5xYe_R-nGel;kuyV0<qnFyY46!zzYX#hZS`!b+0Yh$DdeQL#FF|<83jHhW&TzBcKZ8faFPsye6&D$XX0Rd=MtA1Bry>RtO`ILb=M12BmMIVg>wBy&OVs5^L~DJ8&J_!(_U7z7DTRtw}_}Ecr4q@nJ%mAQbRk<|=g3%7Pux86d}kZLc$;Gu$Nbzp}Q;h)!0wl;Snu0fjFBsCAB%N0%E+D&EI}$Omq1-S0ieK=pc5>AOY$dWR^uV!|UDF{8gTD-I~|TWZa^0N8g%c#?}UZ;Zh09<9)q3Xe6)e4&m1i(!d(K!7OwbW%Ap-w7Oz9)!+yy%8FbG(Mq|Rq1v7aC3~}U0WgdY0-CL^(IC0<$>15m~YhZ*A!^+vhIUn>md2l5wPGfx|ujeIg4lll&pH`Kzx9kly*Su1>|3t<d<cB$Ed^@!GDteu}vnlU?yuwuXO;60>&#0(&_d>Ao=U+(taj*g(Y;7Y>7*8wjFeb<~}W+ZasnXA3~>FtJE1^?3VIdp+1?n3k5;>Eq&bG0Z)E!Qv3sf2<ALz8417Z(AF{>bdv5x&tCT^^jZ=`RxyGBVRCB^AD#@&C5tlw-p+nw0aW86x$=OJjtRRT4xw9==zg{=q&g4C%dHNS6NpY2-o;3a(2GBnI#keSI#`*tJk>MIHJZtr4Y&;?8eh5uq<2C|O;HFHO*bN=P>t)+D21lOZ@8=Z&0LWMF0Z=VJ7J`-J4U3<q0Q5Zp5+q{q<!0&<t1dBbDyr88@1bf1MRsXL9Z?O7|7+yW;$nAUD~Gq-{4ZeDTlk+Xzu1Lb_u{+%*Rsq<{H5KH;tUHI^>GEGiTuvNzEnl8B0-Dow8SXBDiF)XJpury+Za%$W?d($95hnq#w?qy{<{4C1|Y*seC9iA{8trf=x6kL}7iSnog|PAXrDJkmF5F=JO8<3^U+@dr{lOEK?HDEBABmbj*$Lxn8xN$rGh`!NVlw8eGz#^jqSQI(ebAf0(27gkz5AugQWS0J88z2|7g@FD%Yd`4$dG9#L~^^)_62gtp)vCU((kXn|&wZ(`zeMH%+(iZ9(jV^=nEn6&XWQXi?0Z-tvEh3E9@?YbKE_uO<|`cSRl^?J3SL1>Y)@X+}qa4e0ZuOz$i$K6;8kQ39Dus#ID$}a@b)zDfRjLS}8s>V*GCsF7)eNKZIW=$1$)7J8xj2_bWEuAi8;9~$Zctzwe%T=M5c-4M^AQnWLTC$sAu(-1@Wh9Zq!_IXmtxTwJ5nK<kV0BkSwj*14;?88orD>rv2S0(R6)bk(L=sp{pfi>?H#=;D3=(0vR&sY%K2uxA(VCHGTlPzu*WzBT-O)D`m(R6sbB~=0YO_EXtIhK!BPcMsu6=2vRJOX3{J4LWP@(l8hz{AUB$h1sC?mvdM1v&GKmd;qky(;{7W*>GhHmOhPI%vvvZ{$GGC7G!i`<W+74x5Smu;LeYMZf>Uuc?u=Z%>vBa&pLD#W?O*5^=F^1&;#gx_{G#|U_wb3mDJ2@ZnLxTMtbQihr7kik-tD$7m;k$4|`g4VXZWWb34u4Yi_drpqcUj<D)%w5c`^2BwXdj4z*KJ#xmxcbh^s2WZ9&latiE=qYi-fqc#W4PjcQQo$<T6)#T!Z;QWD@qekprdklUUz~|*pV3Z8s!v~n6Isq2oc)-xy}|uOYyumBnq+Q%=MhVx0+wtAEE@@jvi>OdGKJ+t<c_w9-fi9^z<ynrT0ag=uB0h)O70Dj#9fhjmSxE!_Fgakk4o~^a)B7Ex`f)zaZu8R$`+=O(hLmjL(*C(mzl~Jb(yASZb9W`-}EbqZ^lRWIkU%MFa8-fFd_<G0s<IRwUn-uuR9tu_53A_reLWGFj+HYFH*Hk+N&aKYSW?`l{96=Wk!d<2#+M-F2qu>#st`*pvnklGop`dXTze9((~e4ik(S-20n@7pdH%_DZDnH=_!6W=|0m@ilm%PN=va9h4*0kNt-Crbga}krjwNdnUxxz7T+U-U6Di%J5}0r7y>=I+I7bfi4Yh5yW-JjDasF2!<?3aPP{&LiJDPC@uw%A4Uoa%PAwIerUnO-1rZFU)u~!mg*4OnpfCV@{%^j*(uHDnRnPQr*Ut2Ky(+5C0N+6+7N8rL}m7z{>J9VT)S_Zg7^%{7>Z&!YC+p(5Zh>%jZ>$nQ<*9C-^t{G<CPEEZJhtI5H(BxMQrOXubbk=v-=>TBkaOBS%a1zGK)s<(k!tO_BPfLR+0ZUUbEk!NWX;$$53r1neNGvnI6(t%BG`z(ZA`xOU9F5r(FH~dodO1ScDvK8~8)<fyvFCF}|6#Q8ot0qYA8;KP*)MZ?RneA)c`gJlxpuhOGyq>fh|*+1Q>6hJ>hsh?u#uH?o3{Yu~U~?<S<ZNzwK}qtBnaQvT7!50M4{j%PU;YR%*}j0iPLuiE4iGj*C`k%B3Glu>p|le!CiKtJLjoN17M(^dhp!A~KX8BDbJP?Q7)xF?2Of6x?&F;uEbyeR@Yu}~j60E<>_Ox|UIz5Txj0M<6FP#;vK{|!fE*YCKfGg(-k*2;7=qTT0a%H2C<k{RhO6A`k#qpIqmYDxkE;Q`zMlcQ&56M*jGDip%7vznm|)P@ZkBs?A)Z$N7_2v6LT@MH_T7~Ei+3QV^X?bRPb!A_*Zg-%SnOJPelm+FSI0dY1gawuoc3HFYnC<=okuvQf*>Rp&nu-6-bOzli%i*-7>oQ)>DbEBgojh1}eibS7(szTFrFhY)hCu*?{rYffDwYHX=ux3GRaG*R3oq#J6xt*fTdiHQVF~-rIJ%1b>DrBtv{yPKlkni_pw_|sP6oqi$tm9}F(+Xic9-8PnuJ0wA);~X7hdojQYoP31<@k8x@vxFQ@WIV9H;?CO@W98Tv%may_tBi*cx1PCZX0IiY>OSy^x6_lEFx)`Ca6N%XykAk@plO(7@ov1G>J_U2>=KH@J!Y`o;huB)aQ|S*7pODNj=n9^IJ+f7G6SPqgVM&98&?;P`D27H|a1AbHZUxmc?6>RA!7#37bouM>$N$gtg?t!myF4fXBT~fWcZP`K<d%K?DpqcPzP>)UgtarOPc<434F%niI)xT%ZBSlu$R}Iy*;VH>%^@AyX7N#5C3g4hJfLNCH?ptBc7@A~Co9l(@H%SxrYzri29%G$25)TNOH#_fuy0m>7(=vo17mPCT>KWkW(jB{CUIg$mOH3y?mRsz0Qi1xTmr1Zg<;$U_jIsI}BbRyXKCp3@270w^DdX;q`!2ImBIQ97P+^u&ru2tWBM#;WIOeU$AxtZsJGJvSE^qs93t4Rw_wG-5iyvF_{IdaIV|m$X7N#s5+a&0VWQ7;QSo9F>$)dVFDk>9OD}s5`*nAST3g5bNXQ-am(I>nRmUY1a3eh65si!-}BqTkPiY|GCHQ0sln5KL)My4OZs1B+q*9!W540E@DGoH1wg53>I7Q;x3r}`4(sKi%#%=+n2u|JojvYh`KVoZ8!e6qI^y*5JcJbW29DPC}tFB+KoKsh&PV(+ZFp`V^g=3jd7H*dQf3RjBV%jx~(pTPQH}e|L#5K3|C5i+ZdzwRlQwpd)PcuxY->p{J!kJay$K96AI{c79H#4s{32%yX($U>Tf{F(%rr{bl>+3H`Zg2?f5nb-^P~jtD_rm^}!NwiT}PfTtolm)7RLjLL&$Z@n$ktiImeK$P!Vgs0v9!%w>?Oi^(*TF4DwN{`dPIx9MpYA&OWXiKse)!ooR3Myyre^zzuJq@&U3!-4L@mh(B_qwWLA=(=E^4yqw`Q3@&{qZulLWvGfzn;L`$;hk5Y^SXzwST1ZKf&>T@32M<x1PQHyn!(VVQ7Uzt8IUKBNj{pH3c0<V6AJj2nVA+ZwH+ql5@^37Ke&UjS-+;<E(p?Kz35<r1z&VqG04G;Q<|lUT8k}qX3rvDtrb-iH|p^`dpsRkA8uCkxv>B_3-|Y0bH9cXGVYvq<=fKRpI4WJ43xX}^;YY(^6TWg_yeS1mNNr2bEIO_bM#t;`o#UOJ@tl{rqG8YJ?7liP>2u*cGXP(J?7`Cv*1{lVUwYm9agNu^vAA9R2-0Y+-2G9{7hkXl?sbqdBk{yA>=?RSE4$T*`c5JD=|kmL#LU7V(pR&VR=i_@mD(HdK1fa<cs|Ne0-lr>G<GUm!1E|v7UQ11|Q{!A1Up+%dVlj*0@zZugC{~co6gK`tV|1ARrw2ng6+LZ@erx8Z4L!2EMacEWKohN}GjT^euUGNg<UD9yJlF99NE|H(b}S|3$~_(PLNN6lV5Fp?rnU3W}t7Y|j5v^zZU0vC>b0*2V<nmI&7^C=dm^!3K(wI!>IH<n~d!By&ti&+MUYH&GXadBHB5KV;lrC_4`el^sB~(vJ>$eKXv(s!;@Q*0eUGk!~WECZg1=G@6@{a%2?2N)f7wSSHe~LJ{T&=Dm@0YuV^gdi46WpGF%rEW=SY5w7ypTD!{@BrVNZ8u{vnVHpDz8ZI;x+GV3O+N$NGQ?)aicD)DJ^Y_^OMOxglw{w;FUd6X-zjt5zLvDS|kD*3ry_3RyX^9nk*pVej_Mua#o?ADcyzS~=VpHFa;PE0vfx%gIP?CBvEEwEhIj8UPZ+)A(m3`{?T-#|ukMY4Wt+thHFDv}7-@fyPBt^GaS=b#f&{Z&AVGT(2R&&2!-)VbYIHTn%r{!8~3$}PqmGgQh-f|F2FETcZ=tAyd=bPlU>!=WkmRES-R(N(X?&9L|x+%14w|PeM$^oA5Yv`ij61bS!@+`hhE+>f&#_4(AN!JzyeHaJ&6Z`rrY*T~}`m2zxyW)2{@ULfg&BaHbcazO=x5%d#j$kH3mBCm>HJ5~O5GAG(Ir`9d_wdRoNcq0Tk4LTkFwF5aw~c@7MA@MV4bYcU*{6TG#QnLUxmC=*MjE~veK1C7P3VP&P=%)YO!?Nea@~B}S6#)}P40g;YY0^Kwk+H0_?ots8g8seUCj&?ENC;wDJ|y2#>?HryPT0+Ym=cNvCSfBGAhL&RU6V&Ktr0F4Be1aQ~C83NgM9cmi_ne7{5Zv81wt~x#w1bS9VpBP$t0}*Ul%GG&;z;@+%LLf_W^MVyx8mi?Z6FNV8A?92SvD1Okyn9+9FX3FHrbdMtyJSLjQkuM3E$CSY@a_kD7q_atAs{M`O8y9*mONs37&^nGu+k|N6T?4OjpnX+b4giKKf$O6|cxZ_dO`aS-b<Zd$ze<U}_NHU!ZGw_xDcF+7faOcgbjGL2x(Df9E#Apz((5H?rO3k=tBOi;PL>mY`RFrT3OL)6@^kNN)+yuE;MN<gr&y01CxY;M!F{^}|op`NISe4fZq1eWL$fSvEdnidz>_afQPtA}_sR-jgCO%W<ItGg*l<)Pf@)*oDH#K242yTjYXE@e*g7fJKDmR3BMb2><r8Dt#99bo_9Py^m20GcHi|Z_$52@UnI|b8LPNLRV)y{@lTEN6hI{@8vSeTTruSx1V$a@o{3c-n2698;zr!ODjLC$FpDlVXC8M8rk>^I&Ao3DK(UEx@p6}|fRAd4{pC#+xJzJ_r0qbFTYmVo1TBi%O=mR>s#Z`N>p?jxiiKqB3M^$&<7NT?o#lB9xYKjE;j+!U(pCdgSxwbVIzvm^`-a}{8)&m5*Lw}1*^&cY&QS=zE~6=Vx%WEzS2rnuxZ@3x=^EksUqq)q83;8R8vTIH8pq)Xo%T*^}Gyb&RW5ds81tQM}@BmvN>a877%v=3}>Y)RGPfsB3I<9m}i-qwDqw>(BQKbG|?PvU?PYq8EjlbrO-wUPV64Gyqb?E|eGSk*ej>Ae70htS>9k+=ruViQ>;2N{I#9%FI?=LV^p7MKE`JJA^=?X4H#!_w{_$GGOZ&K~_a{Qnq?zw6&?;q+L`a~ejJ>uU%E5Mm-4jUxco&1H#8$a47ej+R}81H;a<u#1TjDAFbYIUOEMq7E<+WEO39HpjDz0_N{;3{dhO#p&s@azA15Px{i6*}C#EeEK5R<-92|SQE7VoY7|Lo6$(T_X&T8_Ev0JMEDM_8)C+X*Erk%%n`Sic*c$agkf-qdH@7$CwT*p4mdN|Ta`<I(bxDisb#mJm+mUUoF(&+d$Tc*T6yyn1+R~>D*HfGc|O&$G>N4YbCDFALG*xe*AV}RkAN)w(ZLnzS3=t8)qo~_U^9xGVL5obGfFP!ddEf5kH~70?z<pW|5+tli*iIgXq!@oL__~U1&I*=sRSyyt(G%9UN=#8qFN3J^&#x;Fk*nZRb_6(Yl_O}P28hD*<*zOZ1!e|Fa=6EHIU=)^J3{`%V?p1Ml_<~F+vVuCE#Om924oEdIL;z;0AQ;$&-69GW3H6Ebi3Se<}VA`5*wO40|A@v##AO7(hsQoBMmbg6oLEHHR1Lz$w5p=A$rq*YvZjLk?;nqci!4QcSMB-b{yB=3NFdoGjvST2(@8qK<ehC=-^hzMSZ=4%V!r#5TXmgy_6<OxRjX6n+G?4&6t=3`>UvlV830;lQhwx#PUM>1PoxRuBcJJ%=sX1}b5)Oe#U-u7zr+r)Ara&~9M1euzAGu*bkX;<0lNkz<3nkVT_IS~PIF9^kyB&u^8y)Z1vENuyp?25d0*J>yuH=~U8rre3C$Dd`R0>3joYg)LUH7Zu@02%T`H*v6~)hQjfZCc2RMJd2X-ohZOFu>aQpsYzNI?jhy@<&}P*hDbdkVuBvzU2dmDDou%RWGYrOiijvG4B~Z>{X1@L=y)dGf=zwbqh&f~nC=mXQcrf@jZT(x{ady>p<CF&W?CAR=jjS7Z8Zv1{br|slW<|)8rR^$XBn-fvr+fFo@%PAPal=iPewT7Wvvk^Ab1kLkWeCzfvA)yY0=>orz|~z3M3VnD@_pQaUP=sIQ!s~PPr{76*T|O&tEb_+5xT|$$OG{yf`Bpg0mL0njqV26g4yCK*9KuJ$K?zUYN{)kzCYP>j<Z&hs6ITa_mzex|b|I5@Ic{r((jyNG@+D=Tm{Q=9Qk%kr}e$gH3OlrgZ{xwX#BOU&@z*Mm*t7_PBf2Su3!z&4{O1!kR^f%=fUT;d%5uqgn6(#OP&+_j&UvW>$UxNPPe^<gjRz^3Fj=_w*10T(=Ya5p!Z^`MCq?I{8M9wiu|RRJ)}n89hZU0Mf=38`GG3YC%AuWls4SlS?`h5o)9(mm<LOZfda>mq=i>)mmsNJ?r>(EFA-_naHmrw*e01Yxw`B?=)XrSAPmAr0}8^kQWkwu&iZyPu`!3R+uq{z>yZkH%_k0jv0<}G%^GPaq0^R$gz$k!INAHL?w6T2ENqljov|xI(}}O-c=mzB)OB+tmK&^KFo^paN8fNv!vMQru@+;xY#-|zEHAPLbkGYK-<B-e+aqDcQ*zNdo}$sQQ_!hB#sDHRXVAGD`Pd<qf~hSBECkRL@R$09^F--B$f{nOdPq&Ph{QCqRvqV!sX&n<5*NRq<cm(9}a?&hl(;jAr@}6@#9$O5RxI&aE@YJ<q*?1SeQx%A2N@s{S`R=VRHB_w2jV=h=x_ny@VIi+3ZeHq(ptwpV|*GqyRXKS3IswybOJcWn+)yYIU6g;$spb&wWb>Hku-G{*+$Ih*Aal<LJNB5iVO~kX+I}FzfM4F>2Dix|g~5^!Q>qK;dz5uQJ}1y1ox1`y<>92(4G{y)ojhkP|I`qRyWZ!HXcWK@2{Cc<bR-k;Qo6gF2{JlX7GvgAzJH2}&<X<Kq|Xd(6arAO>CFN)s+Y-kW-S1H4pRfK?X_6w`*4DmgH?oP_~EtX{i{xytQfhcrP%s%i&@cQNz5(;8Bx0f(J4_?MdOHr!5V0_RV&*#+!T-@GpVYWq&zY8t_hpE<e}Theu@j!D2gd2XBzW?2?Y>-z*i`N?ql2(eYPyMmTM9se&ScuHhJ>Ilw+Z=M(Z^n|D5?!xt^X2|~8{8gw6ha3Rgn|%cyn9Z*IC6eNR1Y04S|LzBmnZEj|z*In-+s4Be;izdIp|>8*n3lj3i-B~OPJ*J28!?w}v;hy^C_}@9>(mpWf<vMz>coJN#b51cf_vD*L)^epBl0Mo4WlD}@v0|VqvmN9GPWbJ!+51&cV#AIOF3#vsPQ~*t_VAdS#$%j0I$;nRV4rXNLt+NE3pUSEc}E3ydO6tH4xM6y-If~gp-|@Qxz6fXSr>@4;VAJOmfqB==|KZ64lwE1Zs^20FF!Uo5g>lq=L$TmI^RdI(+EM(306LFO&<r&E*UM8#%EUHIYP34FdE>-T-S>_vxdEFHlGu0G1#kpgHa{Gig-Gx`^3hC^XbYC77iH?^m?fTW&g5EaD!Q`_vqC2%%zYN$8@qVvA>)*jmpZ^QqfE%z}M-tFFhKNKn^;3KE3#y@k^B@wR&AI&;Tzt0)%H+e`Axed_@M8CCFAJIJ^H?(ycN#l!q<Us}jSm_2(;r)ixch62{PtyW5y)j4C9RH0uws<{oClH0iU6UJmy^hYYdAkGWDqV!NzQCAdDFmjKg4+w3>+zhi)r0)6y*bSrVlNc<@0U1T89W4#RA0)sW%@jg$ehp8za>sxXLI?}pWTY)q@aW!SC-g-mL?FYjF3#EnlT3n=tpgY=Y0%~icq@XX3`|PV(zU2XD7!EYs;l%uD3spjw>ld;=71P!mO<3K)zjoejpLXJdF|{oqOl4zlgG;`Mgc*r$!ddirkw#d2b4Kw#hRSs<?J@7w3qjK2B=y_W3Y0ML5Y&<NCE3VhO4{sBs)%m=X4(WGHZ!p8D;U|B<*05aMvXar;vn#QG@OMhz!OV?X$Y6q<+Q8O8$ero(f%0rTcMGmu%~ASeiTkBt!og(bWM~jS1TmDT)a~q*o=##W<8OQY|4Ib%19+g7Q%__a})LTsA$2*y2<1QBA0z;3gvHN?O(nzTDLTK?1^Oiuq2(a>2z0RV6-4x*d${iA`72lBqJ#!Lvr>1O5Iq4W6%%HDUw{b6rf@_n#=Yuc$X=z$|eqb5&HHk?~0MF@@!GSB!TGJ3J2M?%pvIX@SKK5{K~P+tiIV4JAo>%1YqNo%;%%#^m>`54FrMT~UbQ$0o9IJ=6a-wQRJiIQ}}!Zr8b2%-7CB%T`ee9asx<@{qCa1yi#0N(xko1^<&@k5<CKS&(;rmQLvAkmbEg>A4K?39vvLBl!uB*TR^GoAm|%h@$GwLdkPQ<}E=}q9weGa@(rI?uggh<VzShv;AzYLdHt!{X-)i#~xrP=;dyo%3@ze3n0XEZsV(xn9GUxaS6{Z*i#X~?C0JJ1!p{Ss2Zw}$x6gL<=nv}lfkYKEG6Li7CT?~iCwcjq5lLsFr}oAo}uKICUixctz?;|YunF#b$+@j=X%WCrbl}kC$qP)+2a5@6&}F8iLp30vVMj#3hS$Kp{%V0x)E2!b7_I9!o_}o`^EUj;w5Ao&ljm-fJPqyT%`UzeYpI=JMVfsF#kE^sBpi3ZHnBI(B-W^cg-*;n!(J1A-zGwza^FF$=C;m@uwL>!Zii>%RtF598Yu@BN9PP+%RjKCE9QZ^r^k^rjAQ&J`&~j<CY`%d4_z%?mEZHph?ns=4Y4l!#R|`M20M9c(zH;0oUpv2O}ZJLhi38Hbdd4Uiz5s;Nm}*Nf@?yt;9Zz|K^;^rj$v=F{FCR#%I-h85Td1eowjEec_nTkr4G(137&_)m1NuMfcS&UwACtX*}B@fvatx8+gkSU7!We4A<9wQ_ZC|mdgq(O0mkm6VyKR3lxB<OF|H>h<2E|=d}{@vlx3}6l>#4%|BGPAGq^i(}YYCko^n8c6ICkS~s*A#dl!4BUFm%FvLom={CfJ#zAwxK<AB?gqg?M_SS5+eUad37tX~S+3np?9y0Bt!GLylz&-ucmp<Bf1REzDL<O~EFPUH`!rEV%Z<0wlj^3D|!DfO|O%^(V_7RY8lb9qyhQfy*IyQ^#bz8TDlvpkV&U%}VuEdf#CBcZJ)taSNfZ<DY=6kvki{yKCqi{zu0z{t;i=rUoy|>X{Po&$L_sPn4&&c&7>3#oZoBcB<$_oC7>XJAY7)0i@E(S(t34tM)lft8o2IOWKe;CO^23RLeIZU{Y5uiR^$Edy!;yl3M2#QV5NTP3djqcdR?77n(7U!k7T1=MZ|B^#L`URPN%Q{*eUXx<@2-dL^1f$w9Fmw_)LnCU&wm57&3VV9j#><YdWYIVUdu6WKHN*p?%<^@xC+cAIZBCQfkMDj=hzQ}oz-VUF$Z5>@#Vb7bO^y+RJ#*Q+ov5S-LT}oWl<cm55*$frv~`b9w417;9hnN8;IUXe0t4txyd~(R9>!YN--fOJE18JyBov8CTmHpIthVFyrFnvtB0`&=iCW@~kT<AjUTN#dIpd%b6Xgry708=ryk@YhAdb6@Oc}yM;d?D5zX$2`vr2qBa^s&m&-6*s!`p_-1)yY6!q^%Y(l-c>Q%PTj)-hlvx`A%s`rP`UOxY0|g~lm-J;+x3MozDA*~QAJ))5r#5O9+<ETdKgm7lmK2JW(eEXq))KeI8E{26VZ?S8xWHB=5Wfmr{`APL*s=2d}+cnCLTfxiw~e6`C?4P9BNG|v`yL?0SP!!_&fl0zESy0a3F9Ud5(-aNhL{~(`G;_<8c>zZ3N)6j6kk$gj!<#BJBr=G70?_39MnvEx`<_$<@ql5`ikP+#ppmw66LriS_zAaqw4tfRQ7m|Oqz*&P$m^f*HE<?(+M9=HcWf4d2k2ZdiFfx5|#9PB;`vbUYSDqB!BCjeZ(&v`+xpeO&?k^cT>!ET2SR8iq2@p)AdVeq(Nb3V)m`xyux1^b;aneIwk~silN)OvV)B#IS7ia~$?-vZ;I>UoSy*Fy$9Dom-@bM14{Mm&Jbdhg{lm~pqVxPktq_rnJ^fWmm{XqK!9(mkF6FWy|rOv1ds}_P$8WmOxFIpWG!cfAE+;|F!sqOvuH7`E5uCNHe!_#2WH}p^10&WQ$c-io|4@ut)??QP1nM#4##VRX}M^Pm1_nR}1*>xE4)<wkZIG?5R5{@slQ4D?o9Lv5<pYT6jc=&T(gutaZU^Qi|8_U}f!$TnL(8bl|w+)b8Ay4P01)*z%*OKG#u$=NOe@Yy-M)+Cu2SZO4;fmlG>Vyd|l0v#@7l^Ww_nSeDkqGn-HNQmOBI~y{uV@k5Ciq(iY1x+P79&I##j@TR({pCwlA$htEqOwuU(&7|Oo_I+9xgOELWdE2iMH_k{+v`s04GU@{C8U?i|(^nfdkP#;avqS$lG=%J?vmTr^KBZ28Jb6$NDP23$D2^-t90TDX?D=&?o<BnI0M`C{#WM0)x0iUSo+C5qp1;ez3ydH13$|bz>X(ZSchY>4*Elzfp$B0QUNWZ=GVG9~R-=dZK?N9@&a5k}cKxo|YcPscqM*Xl;;9J{Oq*9-5$WH&3Aa7u?`fDtKNu6p+VgH`?63G|SDD{QD@y>Ghf*m?-QzR|0^@aTl+f!U@V}?B_|?o)Y2oRWt(A4)gX={N6=U-$6Z*=2VEzqL~@`;M7jVUu8zrL&5aj*}=mK06pL^cMMrv<Ft;X3{Ibv=*xWt9p7{lg+L>N6A`OjHE8tdKlcwmEaiY9lVPHDnSe_-Pz8dUS<Krt;mi4m^pAebJwu=+(wlSDf)E`IH-6kRcS%OW<%rUE^8^f@@O4W$#<V4~{WL{+@q6rtPdJ>#Za6Q-V6AGj#XQA=-tCrL>O#uZ2GuQUJH8bpCExXXRlinE6zF7C_R5ru9lWYShWB7SL2`zkqU{8V&T1P#sAqlFLH~(v5DP84N8+9nCc+Ukhk7;u;ng@7R?IbHPBPXaHEG&GjdeQk4iB5!*Tqb1^9^jbA?rfS`yers(QgtF%UypXp@|+yzG4s6Kkrr`?9@H@BLqsKQ7?dC?q%OY7xlYDmcBF+mG0O;FrA0z(FSZ*DadDX?f+v%8l+6tgi5QCup*?2m{ZJ`$cqZ2f&kDa>6Uv1{3VM3_gk8hPb?36;UXB>>9xw*g{o&zgt=;MvT5@$mER>ujCNSO>xb0@*H(e*!<wUg@EcyS8uq%$N)9d4C?cnfYEE1yS>r~3p*}&9X#JG>=6Ts-mD3Am%htVlHB}!-bR`7GO=df9i#b1LLs#gDC|5Ew(N*5kC1|j>*-QkT{`g3vjEm&2dTT6rBruEFtmp4}7w1MHf>UiCP=5!~J?2?FP4b77el#t`Z1r<PhbZ*$+7i*8WKUxuyWw>*NZ-_x8SC=a$N54@O9d$6;<8}xaY`Gzk0;@0#VhaA+DM0iA*Id=RU@5HpHUMS>cF)u#3P$WMYm5US6f5q8Lj(E9ECFQ>L5-4vxr{nPC!PAV9KzC94{_(%z?aMBsBFO|3Qae>==6srvc&Ud(61O3=?bNc|ISU*wIA>UqHl6{#R)-AM`Hf9$7l3y53b8g@?S7JH4N>tS6k_^~$*gzYvLyZD9tR^5sF9POB~X2FSjHJT~pXj5EV=`#`45KD5yrxbsU!+Ac0tSf?Lm;*u=Pi&MZ<wc<l81R@V<hJkJD`jB&ch}AZmp1lFIe?6jB+?A+;)ww85oHNy43}8gtf>lVfU-iLo{FQbb9p)T*CadXDyQIH&z7*~D^%m%<#4!We*7%dYF5vulKVaG{7yRvmt}73;m3|{A#xT;{$`7pERe8S4a<#I8bdE|$e|jrhPyn*UdU~OhW%ma*yzHvlEZ3z+tG|8p$~yx6q!YE=u^TK8G#IQFs@NI@fYQSu{k7DY#w2)Ghz~2o5Y0;jA(DVYD;R4$yHV_h)s??(PQ@_W#RHg+H`!%D@7cIgBWnK#QB`&~j8C_H<Fjvec^;#eL>2-`Ikn7(XV@<`9{)jgLE)4OXzPux=Ma6PxbEb}(tL?>4!sT1H_7Whzva2Fz)LmEi-P~I$kOEdd5f6Dy;~iqOSJciG+(QW@B=rF1k5&Xk%F8nICIra95EcZ?g}npUBjl$=)BYfM=x66$IQebSnoUyQL$_Efq*3i3)TGT<H3?z4RcebK0i(FE89;A8XnjiVw}0%Qq;yl7o9TDGHx-M$*5wi#t^+;0b`8uDuh^>1@gE6puFuY3NRStJZ3u9v}sdPAgN^&!C;Cix2$y}9PuHz*X9*LA-^?wczaFoMu)$`qi-l9h`D<A#+xy!Acza6W!pnm*OLP^QSIA=;p_&aENWsofvzyEmt1oQHafDErXtf4%GQh4RpV9v+>=5XuL>|}RV*hsHn{u?i$6cQ?Ez0N?^C}|U}>ZAi`sjjeLBDBsA0AS3lopWz@)+Z{behcLLo)}jmJqfeCE9yh~d1T6l`jN%{)+oP)d%2sh#H_2ZBR<(SyKVPBBQoOT)QSVi8234xdyrp-yFm$Gox`Y^v4ZeWti(9bujQ%pBKynY|H-&s;amJ-b|kk$5*Q@tb7XA#8VL-oseluS!Vxdr>|QGJh6`l8$1ji=+;si=+78eyi<P>MW(55juXr6$wpkRL^3M_~gm{1g2@OgcbPBhnNzp37v_RNN6m1Ra^|4{jE>b1kW_e8@7Xrt;Nsw2u+l7xzh5>jZ5C}z6HzL?wYh|E?Z~=4>j#Gq4aH2;4$WNHSe<P2M->Ns{!sSHg#x&2cZ;KH=gb4sN`1c+@29Tu3^r@fba4-&=)m%Y$7L~?9_cDu010~vvQ!tHSpC-JWT{o`UPiR8?l1^%n~a8)890+WutkkYEFgH9@a67)8xPTzU=D0a87Lz3MF3?f^9D_9nb?2J2IoR3Pgkv5fwv%L@h%A;fSmc;3lopjVrRQkSoO%LxY9%<j9wrs1O120Up3xKY$AyQZBPJ+AyVbtha_&m3^eUXv<~+TSOV%mYU#5X)ZiS)WNRlIoLY4tk6=`ni4B119igdcTZs7v?gtmWFpLML&R2J)*|2aNAu}+7B~-ueui$8rJy=1l!wVFnDe;fg^KFL3sM37=i9CE2E&+Kn-14k?z`wv^7MA*=hm3dZvR#K!uY+v2@nKcIZ3gDV~#C8A#Qxf^Th<ACtpMc9itXYdUT8uMnq#Xd(~Uz{nU<JnP+A!!B{!rL?CAD2=v0GXpqpTBEsZ?K@nV;s%`cu)zMoMqqd|y6&fH(#Tv0t<_FC^b>CZh$zQDTJB!Dl=cO{M{2DU-pksK~)sqif#=uCe$J+#vBSDEYLR(GEY|;H}{Y>kDnyk>Ob`pc~M`rNm<<t^8M-wT%rJQ?$wIYZM<XZJz*eG*qJajs;?MEF85rsV0B&}>j@_A5jw|~u;`XVQ24SV#>R1(%QYjgDgy-#1P2`6Z&l7=*H4giY@h&qh#NsE+9<rql|M=mD7*r&suSsu+<3*Gh4$+P>H8Emct9lvch0=dNdE=n;_(`z@P@O+9KVP~|&@2t5fayxVrG)f_ptlzBdM*=2?h@rPN{r#Z<pV`qjdQ84(GzI>YKEsq;vJzF{$;K$ng_>&?h$J2LJ$Y&1^^NeBhGMZ{L(VpJ35D}g!%r=(_g~-?p5<a}5=-2QambKNrqU&iLGiYJ%rHr+I!w5feCF$m6ck2<5B2pU5_*UFS~Ms!+)K?O3{<YGgFK!3R(#|en-w3SVH}W^pD`~_tX&3m9QNk@ClLkg!8>?}xLY7Cy|rW06Pgg!ZG*z-CUle1ls$P2Mg>KOLzTXLe%a?;w1x$bBqw_t|6WLojiXruCRxU5ikPsYMcp(83~KnnF)2Lidw#s<a7GTsOz4NURP~m3+%yiHlXid(BWC=!70~8#yWtROZX<LMeWZf8Q;OT3x@2&$PY|Ldg>;Bf(@xe|1|S6Xz>hK^@hU@YGN3poe#Zu&q1U!KwemG?`Q9(NokADHnZ1W%;n2}(1Ffib`4f+zp~j>E>uqG&aadgRQzJSfbWo?o$WG(wyjMh}h|~}i1OU<RBxbHk`0;GJ3oT>6%@j|*(Se-&g1l0QSb;@HfzVt8=0xn0UfoBELC+PD2@lBZM3JBb!X=Bz4ptFRR|S^Qd%EcdRRCZOPzmvAcoP`GYi&U>>Ij<4t81Bq1fw(JlDLY;gGom@?2h3{0caWZUP>mLVHAkBkIBvKZ!f>Zr1m7yFA*E(#Z~@MB}IZ)L-{3=sQ{qplnIoRwLPW-QQV`!x3Qy54K0qEB9L><P?4x~mx$SVxbGio7r$Y<NK7G7`zGxOp8@WwkTJv5>D1MAgHN0?v0mli3AudEf^5U4#w|&LVH6vN5_lzr19vzKLlDl^x%GyD=nV6<C&(~9642%Z=t8bd>mZb{kix4wfqEJyv@QHFeV{3!L5l%bi?Mv}@f?>-iw2O_N12WDdZi}HKmMAB&*${3e>#QL+?ndZVI$&Mzc^HFt7wt=&~4Jr)XE+K=Ik}|AI>jo$Al?^>tlFLUEK|Q3$EE?4t=AnWF|dT4T#{?c-W$rl2J6l8QB=1b00&~@n#tNT~r&!+()njaaIl5%qqE!@AZXzi6djj6tSp$M1hzpvq#a8wynY>X@xlTSkN>d`1YgY@M;Z_D__qP=)!Is*0O<lk)xH!MuI}2GaLiAA0C9byAtmujA-pUz7mJOmB1Ts%;9Q-uhXQp0iUU7O3-L2)_+XB@2vgSRZ;mztq^qDlydi+NWiZh62x!HdK(~P9<4Uhwex0YDd791XtSe-jL&+mM|YtU@xK5e%pw8h;R=##r(xxG?CJ7Y6K@$rZSDe^{R@|4-i2}E5`p#D<Soumayof&cAQ+Vz>}Q3%3br%Ry%nO&CWMylkqnbdm)joZ4)vy3WifnDPLkh=K7tvGVcg$tyw2GIHa@}J*=|WCRIl+*x3x=!;t_)G@1`AJw9Mrr*?-nIVZ<TbS+&P115UhMT9{9WLgWsm>VK6koEV-xI>4F=*yHaZC~So@ol#2?H<wlF_KtHbh&sarOl)3In%#L(^XcKtWImmX~<?hih9XK&2TcuIE(XuaDTAPIc>!*)bvt=zjSSgi7N65|9bce&=h+HJ!%^{x6PJ7$TRJ>Nd}OA<`)R~K@{eu>Yh>bgWmCG*wB>;0vpe5!C<3;(YjIZKGN5}+In>Ft+a_g!|Jf6N%<J_D`|Z=;dC%9@;Ak@U3Im>x%KlB2|9<!aj^|~xJH67J=6s|ZeRC<noZDa-pOsKO=gZq!`nI{uVAWnkOit%01rKPT1xBMxeOGZ4C-QmzeAbt2hVoD-271qJb4*{I99<^-tCEWBg<0$V8FcW&2F8WHq^|ogM`uAIC?eT;t)Ub@>fdxVdR#M974>GlxPCnJ%Ug&h(irZ-3cs&%{91j94`!88U&Ft5k$U(@{W<W8NhJkG56-K3kYJbw4R3N!sEUC(+?OI28}e2kTKCs3!%U-emYxx?NbSt7d38wt0X{CE68KdY2Z#~JO&AlE;IwfuE9>3zwCn&Q~}FZ+z6E+dG@i&-~k>CKPiOs09o_O@p8T#Y&I;t&8H#`RDROa-IH0jz47b9J^J55i?|o@mrR)E8WV2J7hS3fxJ9;`>+%<+)U7_N{%p~}2EWfO2?UzV<P}bm;zk3l`gBZ*>7p8DWX&Ze53_DFJS`_u_F|ddy*>wx$Mg7z!TX%HdvS$Hu8-(j-z|XvrNZV)(JDT<NW@e~R8c^b{le_{6z;oJqVU)C@ORr9X^T56dmjn#SA-{qgsEI`TM0)Tn&rZuE;eLE@3MLt5=?Lr>xkRh;sLP5d^A&C%d;g?KVKxUhcFDhGVsQyB#J7O!>|rn0;@;Kq7~d`w9~O;cp_|;oUapI!hQP8r@0AtM{=JqRd+S0q%jg&n(@`Ev^TkHJ~*3i557c3q1cYLCPIvvN1H~M0OwuCxw5Iuhx|jr;>$)GoAEFfn-xLZCJ<2%7sGHImn96*2on%1yIpGK%`_K8N@hbm-s#hG<2NmeSQgq)h17om?60cg58Kq&+sK8Uz^3EXC-cj%8Lnd46VYa?T*zzXig~wAo&&*g55AWMFY7CB#|VP1hu=lRqc%^C!@A6{)*M}MQI0e+0+pP)LjD!$ph|bkJw>;``k}EqnFAW<;Qa(ejDHEV7`prJr+>v{_YX!)a9PB%Lhq1*<brM<_B5-oA_=K%jls)vZ%Mge#zyg3VS#R2yXlQJ3{Bv3Xfb0^S`TjYU3q>`SP|Iu$DG*~=O53pyN;F&|2@1cgF!?n9xZYC9{Vym$nZx;W3@|B%6qV-#?}gGnPz>Yql3r5Ta>IRN=Hh}=u6SThJDp)!c%@DaoKa}N*<REnfdGcits_bUx@Pc*N1v>E}L{o`%;yvLNaWW`n^t|g@|!bG+ftQ=@(zC@t5ArU<0{PjJTFiclW;r_zcPa(?tkuE43nNZq+KO$LLuAGg9p5Ma4(6R_GVsW`Bm@MVEcZe#^^S0E#CI5ras({+yFoS%s=GUSRq5ol)7`UhSjsCERzV=C@ej(YZto`S=#Vw0<-o)g1YH`$y{#A=MEqF<2GBNvL$nXMub<^43P5&nibGI=z86*u1Hsq@h7YI-*P<v;@PBpW~m9#dFLYw|h9N(VqG^X}SYh6~kj$8>{&uGbl=8$f>9ZAi^r7NSrhULL|4u>R!cauyLSyVw?1`Mhw$ghrEyYy~q)kZ+P`WA4DjbzV!yP?K4ZG0?%_mnbpOOnLLllpP45PvRtgTz$9fe=D?zVLZqPMV~S!+F&z-V<<oubiWPNtX)3Ya;H82&#R8)F>=Yh!BWvFTZDlmg<M>4I-lYaPgsxl*YUm88mu);(M%ME4A*^kmEpfDV&0h7RL<!kzN@38c7i|!Kyh{OyUe)4S>2()sc;!U7R4UeRV+h7Ji0gFWD8-VS>q%=asU7`DCEdX~eU4^0?&{_;!839E2#S}=r51Ax!)0!Peo2ocJzCuP3Mv{*5D;4<m*I?t=T#Ly#k~?=N)X10rLsO<yqjLwo?1+fe)pFFOxxW@QwLOPah+mE%p!?&Mk^5t`U<|yN;Q9UhVv1Dq3apxbypel3S!)CsggLszjNQ62EiZiuYJb)=(Q^1)OEzwqQ2}W`XC|9+->jJefLHXq+az?rQ_8}jwgyMMS@d^IgSEKk`m>X5}j?~8$$jteJRe!eE$yEKJ|cG)k$F0gI#V3fV{eJ+{cNvs#FrFNJAP49Y0S{ocajx|AYcPz^TqM7<^$&o$)W~pnzSI6Wl~YnBZU<CouH9aTi618(oV+R+Xzg;ve!iR!g$JcWDTBke72}&QJ)L^Yg-aNG#amYAn*tXC!u7^+`gch8_I|x~ao;liqK1$F6%XLXvC?B!ReFmgriC1$?@w6m#P-NG-WM6KCYK!8P%t-2FZ6oeYp5s=JG5c3PgNO3%?k*ouv7Shr0l4!`)=rC9lF%(tU(n5ahcccfe+Fjz-pame$LE#$(Okgj0sW<-Pptta%*$&ELe&i0pby&yhe#e^#~on#ulkl1oEXQ3<!eA?@1tZ)W3h5<JneD*ta;LOsvLG*L54<mAWN@3>&koPYLP@wgZGC<f_J$EB}q3wd6z^HLpVN3<a>7<sm6n}e?NeM@OjRAUi3s&HL>A;~VXwK}a{*bV0x&EYMp?s=WHZsAM&%p2&p1!WysU@+aCeqN*xN|I~vZ^ah%C^-G%fKO-n+Q_!5!v)j9F|>*+B4uit{QkEWc%t@t1&}KmJRCa7>J8TkIK<e1%yy+AZl5QbSZ<S;fYB#h*EBi?$`62WS5Di5UcLum?3QUxnZAbYr#@85GLGIpgd<Rc@W>Kz0a2OWG9yeNM$7UKEn@J+pld`=DCFI@TBm6p5uuD*s4npw!$NtYfqE#WTZ}a?72&lllZ1B?kGkM@p*zQID$^Fh=3Y8U15Ebwn!b6J^%QS;JXGfPsTSS5Yd^Qc|1hcF2K^QqBiAIp_PU+@hl3JT&@^^;DT*HM*M@H$Z!2a)OxiGx2Hb~#^_QRR#Z0`)R8IyFt~xSYX5%lwfL4z^ucxJD;%TP5UP}P$f@gUf<8A<ThLH;VGeXt@*I^1Ih!uwSCmmevRbo5qF%fU!nUTmF~zhaYBq<!E5d_A5K90<geAMhXa+yK1&f+RAUYD*nuY>ba$=7T<$%T)!8_)~Lt$>g>`Y1*$F?A^;q>;adxNf*r`!Qu4lhoGl9dsxF<=-$;@x2)C?=)-9TFJx8w=1<GFjkJLxjZ_P_61_B#xBbo>O%NvRA!TrR(-sSZRS=hsPXQl)}fnUU5Q%xr5L##o_fPDD%q+LT(5|K3W&c6ZktD`_sk0cK<Z|8fMl@em4b*&WbxqrM8DCiv+8gZ%R;%t6%^+)+n_qDPMO(ugfTOObcc(T2bpyq8x9=(mL^@Rdq@lrx6J_{^BsVU5FP1#l}va$P=rmolI8j`(>)Bkf6dv>(VUh#9l(I8sLq89;Tv&7odFz&IigMK?y0rWJ`pdP{+e2G20U7vMNJ`UfnC*eQm?b&(=35NyiF-Pdj<yEw=&b-1KWVh>@qC@M#ZlPSWibKrr!ujN-tF70@n?GyEMY45p}LQGY@7wDCbciDaABvSlsc2Rv>CJ|)b;E>MnEN9g{ciHxo;*k|Ak<#WL`1v+#uQ^Dw(<#BWV?(ng+6TD!8AX2N51OkjJJ%sLam0a+=q-@TLr~%=(sBi~G6nK;_6-c(x3MfecF#vB6VGW0aGICazG%Lz#+giskRI>41k2j*gX-Qpt+hD0?I)hmbQbgQUEV34GJ!hM)fLM>4s9eW0Oc~6BcL&vdjkFZ2Edwb(bk~a!5H1Jp(lB7K<#PJ<ReX&peLfhx%b-W>32z3bsKA4`=Z&_xtX<pD{uI^Nrx9);d(H_vi+dd^PUR30Y|GU<26=V-QCkU=w~8>4gMuokRfo_$i{Or_j1g5*?CtA+RbnXdg(t;~{wX!*&?a8R`-5IuU67XL0l(}Z6I5JCx%r`~ocYWlTm`u5=s6{Czz+u520v5{Ec~EQz}yHi2pv+A*!<{fXv#$4u!a_XKidGR!Rehe6De9t2;b_S6u3xq<gz6c`>=S>VhN*H<$}J1u-Coj=V8rXpu-Pa1-0AZCiH@u6VCobnBC4(K`mgysygYq?{Hx6u_iyt+!5EQiiAA*Pel;onp3OCM)*Pk{7XDaIM%2j=@p$2ne9i?&j=o8%$7TK)#30OJPp4V*wbnFrLIglYvK4eGIB7dbq|UYZ;Nu7Wg&ps6X<?BX<SLO*{P_GN{)4;!(Yhe7ayvQ_B68SNc{+V>U>Q?H69kZ=<Oo0l7dG+GP|f-x-q*(5p*5tAYS-s#-%&IyPw%kM+|`zlrOQB=ZZU*Hg{e>9=@!FTwmYKPRbZLO)))^F@A{|Pt<74P^Lh!vrfaT;A8K6w#cw#fi5AK%TwX8Uh*?`jFVjPXepX^9{rf=dcI3`n(`5T-+aYALW$Tm10FX6!pZVPzyF}dI2ipS?c{Qx0-9_TvUj0gnK*TEVywQgPL>|pHy%lLKE_jt^;uYl4t<=WYZu>|s$V#UVeXQ2bGi=93ErR2sjF}Np&Lt!Ta<+)N7yDOXdgZ(N4j`X#FJ9H6^7<dz%7cBnIk`BXH6?*$pATpLde7_)Egg>dxGYYY(hX)D^;V}Y$GK+>~>at&Fc5458$PKhp6sRi=&k!hjeyRnB>#NRSo4ho0@@2!Q?`3aVh2TPzn2!(m2o5ZsdA@MqAvG`uMD;yglg$N+9N!uC4d4WsdxHs3u{{!_QNvt3<|4V|3*8i;w)?ED^0`gf8%P3@Xlt2~=9hHfNFOqJ))Z=NQ`d$x6Y&*)n)E=z1Y9KuiRm1MvG>%V{4yrKMgfm$ThbCXpkR2dZnlpbf#%^f+*UU8sBt;h3skyx>+Uzi@j37=R+tXy=kdODW(`G`aLKw4OUK47|z6b3lxoBi1lZF(5;aaS;>(_U{;4{}256%104Y2a)tvN(#{)@**SdTRm+k#Xaln7Cfq6m#9ZC=@o)b+Z_F!lf{Vaw|@a~PL5d%v?uMTG;HJR5W+@{SsZMNLIJ|M)cop8!P?fdDGP-%4Kwg10a|rhJT_nu#Nru#R)xQqP^}>VtP&t0j-fxp25~T9FuTa&HfnqzsBFw2_Vg&7VDG6UbL=ZRNMnqpi`QNWpiRi3!(b>ICI>U%2<QYK4SyMIIbcKXbkV~P-yG37(#EU)FIZsvNE?Q<sz+gA7$|Y1i^<D1+9j$z5HY=JHWv^lz&$yP;YHpeoeb=76=bBB55r&ogON|}W&V-lUhVyofZ8yaGe92aL^<b<^yAQPkwC<>1x85rRZ-3TXhD!F-%<dQB-KLrGh<sQRNml<6SZO9@J?eLxp-GABc)n9Zm9x@q6@L2dSN;%vlsC6YevDk4wYqqw?g{Zppb0~UjYQ&fA1b-XH<y?y*dq}ew<(ewh8TY-@Moex|LgrhU0&<@gE+gdpOA9Tc<ET<Y*;LH>bS2=l(BAE?QDg^)~N|XQm8jny%Y)`>fHp2>*G7SOSj_<E}M>*M&+0JbJ^y1iFbag=M*#0NayQ%Ty#WHq}CXl~(^IQISEM<V(uD<;1rB)%I@Z_hA|3x)OJY?{b0vw`BRV^+$N)%yScZbtGo8)R_b*gh1UN<WhbaQSe;R1!Yytn7$08dcuz?E0oC4ar@GCV`i#kfL!}d^-FKyV|&fp(B}J^YE<#62SAMfffV4>2+speNZ7w#?RPobwMLJrq;@GZ7+c`G#(Xa2MQtM`o7ruk-KBQ2SFy3Shp?abr6+m$sULD^O~uzkO5wP?5ad-Sr!Fjxx)r{)1BsJ%F*+SMT+>=+<%64NjSo^s|DV6`W}`kXj#}jJp>_dc3Wy?%fuK4wW45c}QOuwBOU!Rh^LkMBrOFa8m|x`hy-Rn5F`jvMtQjteI;jZgV0kEmJwKk<%>G@s9!NE!J6QBsjs@8M5Q|yf-&-d}V*jXJSYouMeMb7H(xpMf58AoV!yetj1I>hN01ogcye@U?X0yD}Gv&e)PUFg^7oNuIGC^p?I5Nl>cq-l!&4GALn9WMk;6bDlc7cy2BM^m!WN^K+RXqv}|BUQOCvpkXH4%Kxs67=)ePZkQ2ff0vTd03Dr|>HVy;ZM-2`|oI_$Yalf{LPNXmZTNn_o(VCF8B;6IxTn_TQe+T}LQPV4^j1BG<y8K#d0xvmOY^4wzyB)$NAp(|G8ZjM-<?Z3qy6Jn$tKsVAadHhD*+x1}uFM|VIgNlV3Fk-0C4LG6L~%f0ht!)qoPy|8$t+iPw_aoj}fF}mKjszt$U8E`f;hH%!G<WU;Lp}d;>5hs0UJK%YNy-IpYXvGntWAaHX@LMSV(zB`34;6}DRciMYTNt3sV*h1IJ`~R0D!ZiegLV?`kh+CygAi99JHVQU_VLr8x$(U3N8!?=)BLh5=>2pL4}wbigqNRV<XJ}XQ_vZh6VC_vm1t>(*m*0cQ25`h((&g!@(;_1<E3z}0|Y>ONYWxy0Y;H>!W6Uw7rHjYOoyz0?)opQIT&|)uJaFO5FLL~e-)>3($2@)N66U$#ZaipX&pp*6wYUfBk*V^VQ!ujyIDYs9gt<PLx*sQ4d|ML5)x+6s)&*}tUk!4s(?WMAxMO(ZyX=DD3;U}`!@4Xc!u#a5+Jd#Y}Zz~5|K@;Uo-No&{FUd?jE)fr<%cbidtWe9i?b?h<5#@B4Qil3R9&JG98!_0$0zPUAlxRnP>*&q*gCRPGzW7qzfCGx-)3Q47EkyKm?Uzi?US_HA#(__0g#CcBdv-FHN<^Yye8l6E1}%YF@87h=_@8WC`EUCug{~J$z0|aTPV%9B+U`Qqyn6LI*4JNEp^JOp`aE2rc`vIcm55evBu7czvqNcCP31zDe5(AM^RsD5+3Ix#(AKVU-$lCXJyjn|aF{D@VMdxRoKysk%nRx66>p0Qe)MNB;`-D||2-_K8N%oyit+!qGTg1t3v~_Uph(DCzN*OLmP|FdnCbdnNaMHL1>lE<Xp00L;pZgt!|j<V3;v5M;Rtr+Szx$f7(xzB^j9xK6Jr*Hfx{iMa^2K8$bc<clv~3IZRYZN-ikbq6M!!d+u@71j;@ydeQrpN#EtBZ<EF3q#r|tp+O9Q(UEcUQWgt7`<?U<ftiw5<>bBS6jDIec#{g%5QNu-S6e1amsI;50L_s-=wx@XPaLF2C=F}Kf)WG!EZ=cYjx&ZT>{I4PE$R367DRorHvHPPg4@8rfQqrrR-=bKxLvJOY9<0)Cr{fOx!JFesJX$g}5VlTU!Y}F(7pE9&WLfkwU~SB}@`lMwrZqU{#(W*BS=>6Lc*#6KWlm098B=^qIdROmJ))pLp;fZ-cMHEqPolKGMg|e1lry^L?Szp0qK{Kom#zX6QvlRNLZ<Cx0FPTRr5_VD>8|Xk3!gmz~8T#FZ#ZN%P#{RknMg&4s(uLT7*hAP1gJ?~U&{i_+`D(c+X&d6l?|S=>s)R4g4m!btZ>Sp5*ZQnGOM&?|R6bZ*D<Hiw-C?RsR%m_q+|%B=9vQNR@Bj=^nyjAhQiy)$>?Od$@-xMJ$AS#!>n5mQKX)SI^5fLjJ}qX{Am6EEN(ph^{PE!9@Xhan><TS<)Q?b>*AA-IS3$aW`DYbZeZY3oS71w}_7m(Sp3S&u{;rB9Ke`duglfO?eg6rh)6vNBWU7Z5Q%Ks%A=l*^?Bj2cCf0(MZ~RT2yjcu85@T;phfULr+SD-cA6bAfjo^Jx~hC|5%wbK<}?2}^G#j*h$<z%OP(*gD+8f4~JiLhe2s**6r3;c-&TC;U&w@G}ZaWz{5Piy`jmsK-nIRjjM{xJ4tEOM^eyy%_lc?|~bRDx6mFQ$@am-0>lKw#Zr7>Ga3ntFdb^2)@qvW#NW(cUD+1e1jt!Rv@2Vr`Eg!@&Up)<`jR=2)`@1+$o#+YD;F!S1{<i;1I(ZolpHu#Bol->TZA-_uC2jIu)KHr&M)F09|%&#lTARNl!a#5*7iV$YmVQiH{ps?<a13umy&mjWDAgChFjlm)rt-DJX<1!{u`Uib5k1!i=JAb3jOYuW;xOYr1xElvB|byf^&p_Xm5)<eW}FkI5?%U#jJqv=pw;-dJ~X-<KO!26*b=I!pWJJA8kkvZUxK`M*RF4+RvJKq}>cY1-kAPpt`A8Xy8I$dkFIw@QCSFbd_+CtO8y{2Z4vKb*j%Q?=EH_q%95DvJP&ARCLWVKmn&?_^SuiIen!@IbnJD=HWKZ=T601MOD}T*AjH6ao)1D&5iuDZ4n9{V>QFEh@~V9Lc^dEtPVJj~_BdgT+ho%pL<gD0AMup>p=q;0QMej{(=)P5>St@IMx&J3UQvcSiA>ukrAg9m)VoG=f^|&Q`$sS*?YkH0O*DnOXXGbR-VD$24{Ur`v(?GbRKW=FNxbRx4h2TofT*O=gS8z(u|_ZBFeUbgju6mvX(lXTn_sP;oxoP2HmYj+U7Muho~xT~u*>4+(2FHf!j8g>e{1q3ea)X8roMDR`*-uDk`Ql=G*6>_Kb+NXbXJr_nqQs{3?yLLD{g_zloA$#-#WQrPr}|KR~CSoZb7w|f!(?<Ce-kmyVMfB$9>?05w*AWH_3PL~QTiPmGzy@ZZn47WN0RisO;ZSPdH@8UCJ;!nY|`cuL&w*ABwUj{#9)wBfBp{Bw!n~Y0CJYijJ;=97Qtk?%Y2M8;z6O2c&-P%+U5!s0jL4(Z>(4(NF6i%iE8=y>0TgV0vKoDVC3(%5-!Q#t?ShS<;U{pE{`{4s+#qCqc`uvE17ABJ5fa=-W%PXetp!|4tL%Juxt-9WUI`%3Su;xRfSU>_#Aybq-MGj}1r+7uhtRRrwr`&4Udt4cLCOddU)<O@l0{WYsic!LY7JYmlp8`5Zij5#aUz>yCkLddTW1BP`ZcJY#YZVUy6E5~nQ<bi9GMlQwxfyjj5M6fweBtr!#&f;aCtAG?4xaGat>j$4R9OsPslD0)OBDBXK0QGY)@v|C8m|I|Q4C;)El&N$-O2j%Q5~C$$8u!V^6>-cv7Tg{40#t=R*2bw8)sfYrGW~P+(0&O#-i=96h~4qP#_cGbi1wtWZK@kE)5zya5Lf(*a_Bn&UK?Ce5&($(72YzjJ!g%rshKZW%&5tBd;S)9af}X+eyB61u9nX9p7_Si4z?#Q%fKPY-)ZY-$!(u7_LlX9>Qx7?W*op{R#Zkm<JJpYA28q$tAb}75qH1Bk1eym=9rxapb5aIG1C5#)#5vIg=*zO}v$S=<m+(1(;c$@?yH5ejCnSRYDc6JY)-Fls%AnKN_KSALKQA$3Ro?&n}NHsF9s;d8ue0m8p6@wXt|&tq@kzgU7^d@fS|?e79&{_`JQm`<=1t6OJKlL0xxZHsXey<8+$Ef_#+|J5_c7u6Zs5&`F|hS1Bpd`MRZU!8{8aAu$w3hhZVZfZUkbgZUVe#tdzjjO^3}Z4TyUx=?U_VW?Eg);|PXqyW`rs=>JB0@|&Pa^+kpH1sqySQtbxY1YjHGz#W6N)q%00ve})95o=3(*c0sOUPywLIOBt_D6H@)?u%0g<LGvQRPb}XYbv6<6S9bN-3pel(HQzLy;f=3;+hV0lxvN0s2S__t#ZfLq2KsyqCwCuhr(EYb-s{L$U4Z(;eQes}>*z$2p(xuFjXY7P9V#-y2eH$P98@Zs`3mCBL0}n|u3gOS_AoSAK9Hdw-<Qw@*IUp!f4tuiccLJ`d!uFcwJlFZ}x~0dBt%Oft^0*Duq!X|wiyx>y&xezC%S=#L3>_V!WRw(gVbx4o?H)-i6WTZtd9scbQWY14FtiUj$_dg55)1VM=1+vDTdNzePb)-hd+zSm7xf8DA^+UZae6o?XNV%Ay5!Klpyp0F30u>&$<0*)AVF(JZ5$HWRA39@j{v~71%=g@6SI=z=JFFpOr+D+1bASuB|{3J=4H{0m)a<ngkmLIn)Ews(w&+FWD%eM_lE^?6bfDrb#2NCtrMZ#7+XzwqyY)1qrCEa)XF^%)j<5+SwTkKqf1BIu~mNFHA>~|7ll)z$Q@fH{s9`YH|QZ<l{N+qO&fQ}E41PLjL7|{d=ffz?1ihBAwX&W)Qa9c4dz|me45ef;?5+s5Y$SjMKS(6kHvPvAaNGw=TYAp;b0$wk-D~cH)C?BJwWb~%XkLlUG8d5>Ty375V!RJn+#+`56vkeB%L(oUAy=iK$4mvYWyt>}r?vFy<t^IiSxm=)!9#5}1yUR{c<kBO(n<hB%<7UV`zyFOdEVcXc^B~k7dhha}$Nx?x-(>hA2<YPcaS$9~M@=djGGxf0I)Ff$%tZqN1PusF3Aj%h4M7qD2E}ol3rhpSBsCy}G^mhYK`UsWrO`yC5kR6*j)wr2jY+fNA)vJ;YE(tzp^0jwLWRKwsFDFab?5s|+xD|Y3~8fH6bfa*)7HuRd0p1e^J}zV(S22z@ZY(x)ETgxb0L19R3ZulUnnUr54(2y^>uyxAufjOGG^_^?c--7WeGC%kJ(eaK4I5)nUi@eli}CYw6p$@ki^-1>Fw%L6y(jmFMfFjeJ`H*gmtVxIx_J>1jKcu+N8$nR)Tb2>VJLx`}}l1moESO@AC8_=qCtzKJ|N?pT?dW>Djz|+(UvVGt*shva{pxcGAUZZgePLtKPy`IClfYjgD!0mjJEK`MLWAV!ryOmzpwG+nbrB5t7F_32SbP+~u;WQUoEW+3HQ!c{B`bNk`DJZpy7;a=#Ig$Db(b$CSNUQ^W~tS9`D=cbbN?YdNd>z-bRG6sMY+PE?I-8mSMQk`mRnJE~IMNIXQ&ZJ>U3K!mX}&vaLeo|e6@zyI0$!q(Q;$ML%N`d#za<yx02kL4CAOPu7*OA)djNoT!I+)yoXNH{iH$%iL`B6j`m7FOzI&iS`}OYZ7>3_9n0)#<;xW!ri|_w1M1!((UPP51p3<t?mZ@1Hq?kP)!J!Lgk<x*QXwi-cp}<uB87+P1ZO{U+~v)ynJc9b<~rG@Vo1+=JfkE@bbO>#E1R-}FJ%wXl<!^4yrZGj`Ks=BTPuzK?U=KNhij`>7f><L3%nlPPh70}Nf7rrb5VDB-uOw>1xE@-rKSxj;~swO>HZ+lO3tYk1btx%caTOffSINxSzP@|S%9^>W$7Vduj{y`z4;kEF{M;MEhBnW=5izJ0fjch{eF$#b?(DXJ{no4BWL@%jc8;%o<~jV3!vq9m>#F&Pr&1Y&OYkstlKY)4cjyH~wKjw2s9*6V{E5m>59g+xR7s3=9UuiwKk6akrR9Ol+CQq|e3H)E$|bWnE1mY8fD1C<dEO2*8X89_``hO%^2D$!%wph00KN=a$S5h)FDWI_Ol5JN&zX!5C0a)M%kQ>nxlLaDSI@a-THV=7A~Q<R{@0u&qq0YY@3lsG{m8W;hwpf)k1B0M4<AtEXhqY|+ouuz+bnNWxn@}r_yW@MvbH7dxkuz*_Qh_S$df&&{E7g7TQ%Xs^l-gD)bq)XHfeEn?eUAg=HNbbS4IA-Y{TC<m}*Y56XyJra7OaC}%-L|%M_xqUtmGRTP`mC4!#ow8ueb%+AbGYjEE@jiLKi1tXMGd+-uKTLrwS9G`s5N%~UT(TH@?;JFzNw}`Ju7U)Gf`^u;m(XV<c7#bGE4vvVFT;#n|Pyu*no&0F+$qjS2An&*8aH<3H^90lu9PNWJ3s<lXQ9omz~C`{<oDmjN+_+VV)&?%%89G-tu@Yb@Xg?XIRwPe5Y4)mP|v^K?5er3>Gn|QECRJ{a+@@MedR$@gqIFO?O##yjwTDv<=$y)Gk!72)6pL)m6P+W9Ky6=g{w)TszCHl%$WRdY*TgJI1=p`F=<VM_e0WWE8V(`k)qDk{YG=-#!wQpopWNBA(=H$%wC}5tdP`G}mgj;(#6lVE_~mjf%w4a5NYYiegaf2W^sazV=WB)76izRQhx5sfzx=ajp+CQkC#Y4%QAAATE3S#zDkcjq(yU8rx~In=&q@`)NeR3#fg$B<6c)4y_$xtKJgcY^m`m^_>XiKTGGpZ(ITVgKLgc=zX8VC@2Z)4+6UD)kpi(((h#Pn@DBKlSWGJu|liqivzXq?rHxSeGX~d?<82GBQj!ibYp8Y>sPY-2lLQ8ahWnGZH0akg9wB79cj0PIXgmn`Gc=?GB?{@6X*R1S<NW@;iH(-f<D&73d<OK5BlbPx9bG>HBpbDTNWy%O=%mMDnhkr;TQf=wB!DSGi0ss<ijaSgN512kT=@<n@lRi=qn%MW|Yw@woG~rKKY=$L@o=={84iTB#bG@6AkAX3eg)e^#JWR=KY}$D4fH7B!fou`F7(ZZ$m^}tgrgdyRUjzUfCx)-brfE{<hp#XqUe4*ay{7w=_v5`}JSSU-p!{rqN8(X(jTd5<^U}d+#WQ_j~N9-QsYSi0Z03I=uhx@!JaTsaLv;v;MuUTAQh?_j}{^_aO;@VSQ%-XDi|D{QkxFD?%Nn^ziZSE_q7mA9H=hXX_d_{6(ytS}oVVS~Hr#T-^$b47b8ysNvN9i(dp70h~Kt0qWZ?d9SNzJJ*x47jO+b<K!K*yAXjN$>&Vj+ltZ$gxJ|8Hh?FuzI+ihvyw#%)Z%fKv|z$|p+6rmNI+VDlZRdHbAbQHL&)6;FHjgaTyDUirtfhLIXkKjaycaiHIW@9(?B0IG>xv~0=;<^h|&dWx(bL-Ba{%8d`ol+KEYi@I|LPDq7n`bu%HA!w?T4!l1OM{^gi9xLLWBFIjffE?*@)FI=mgdmNOem-!aqs(ibpF51xR17*>8<PS&E_wE}f7_8I%3e0Q-)b_m&d3&L4vSIn8k!<c!herOV!-w19?$v|RbS>)X}klhXT=1)H9mr73@s~Xj}idDBKk$>z~7-2ucq(+3a=u-{^Y)o2L>-kW?8l}Lqhz-O@aC*7D05`Ux_m2EA22N5H<5R>)VN7Tb{`H=nr3aVT=P-W8+sl8x*w_0Md1ThZzb=MO7`O^JOn`OR6a)-jgVM|A^rcxvR;12PI^VhiEF=mzmzx&`ZMe7886q~&j=OcTYyS_phgAwXt(q#g=r5GGklINY&j}p&$PRH`8$fJt6l0|_2<yLX;1ulebrjcFXB!St*l(e$^54r^6??MV<=Oq6vQssZ1^<5E0>E^x<#)UviRG_mpdAg85d}zLVf^8pYX-scxcis_uxtbV^*eHxAV>50;o>YC7y5+>wen~xd%&V`bApzR(Si4vH4}&FDtDhM8>1<39@CspLIzW#;Q&5~;bvTzd2Lu1Q+$YO7${2&Wpc7e7Vc}IQ(IA|F*sAGGa`Fq?eC+?zvBLYY;l?_0gB0}BrRQx1~zo}juJy@<8TN$$ayKq@ybO{iE2VO)YG4B0x09H6`i(^WZcJ%4VB8Qa~aA@Rn;S@O`DtN8XiTa*R*cT`=56j0KVi1P`Owy<i_$FMV>E9l#%(}sH|ychwS!ODN#hOp+IlhixwLjSE!Fiqg;4_@4lG#`1%Xo@beH)zBq-==nSh|OCeualpC1_vWf=Wpgpbmv#Or8BF!4k5W$)4_?7yXZZxqAw5;(4&=QEKw<Lk)V6)2TqHw9ih}Nxi=*r|tr*GIBVblY4pIEs3WwD~Y9~=ZLn?a(js_RcFhX`N_a@#@@Rh-H!5TA&Q)NS7C3g{6Dzh0zO2#ab#+^!g?(LVxk(D?h{t^+vD%AHB!H&P5bjVjiFF$+Zdj48dptr1x>;!96(5>GCR8!})UV_m%#VL!}+fvm9S`rKn5@Yo<(bNID2pauSaV_RRd`}Bl&%DgS+V%n`D9MVWMvX5D!OA?VjW!PeN$4OCjO@2;i>?kNK*er{Z&to@CTmvMk*lPjF$`D+j&UD6v9o6H<v<(_e^yCp5u#-U$fx;JS4xLYt7C3Ud@5h}G=F8<c$%KRvP2sl2)3!%F?Qd^sx*H+k1|S0B;XnY1F0Ys`t8wS;DL<ro>Z8}9;XH8H=x34HX8rhN|Ihp~NNa!pvQ+Ad)Tg75AFBrkk;Yx;y#S_OjmjM(r6uQpe9`INkNN(R#es%G6>GX_MzJo{f##B>cwM;RCggCK%jE{z;uH9pBlpf^c1@&$kLT2r5OLVCY&)c$Lk!A&MRtgyf;@}?TR>&GfB>3SZ()_awBQ8Dni5((#+l*}iFm%+x7-xW-+X3K5vVA+JG5q5jh8s;dCB}}gwbVDcEQ)sog;nh;ZR>W03nGY+9nd61cFm{2HYGsCe9nq&j<{{Ccd~`7?!D7Wc%ZY`uzXg2$=QHIEW1Dnq?WF_s?MfaD7WbEmb}i&1aE@P}4|VR%X8J3(Og($Ic%xSM)OI>-6KA<%_hbAf6IJrms42gX(Yme(xA0kx*;_^|d~QNe=C(nt=uWI4p=BycGmNQgX?|Zt=$27Wug}(1l`J)=e?#9Gf3^EHW*c5({G^glLnh9w3iQ!|wy5=ZNmmRF||jmeK2N#H>q^{6}vloCBZ^E;#YZ6+N?m>Ls=GJ>n6zZ^9AS1UoZou5m)Z*xP~g^IbV-2TC;)$F>Ab?YE0t*%o<L_2EvqHP<4Z2Uz~}*q>w+2mw5XX>ZK=z2Qy_(eeX>2*H9vot6LZ@o_{em|H;)37y}K*>%v!Oh#<p`P`ZK9&Yh2^cn@{y+O|I?NadodI3Dr@9W{_Rcs`9KjV(c-CpUcuR=EN=Q9kITO?zyQ&CIE{G08GGJmd5ygB?mjNbC*aWjaFN0%*?umC>VmX@igh^S-?E7klxwE`Tg3)-6hmbENlkYV7Inm-b&!3T??38?wcm62b4HveY&APGrgZnK<i3~GPYGH~?O(469BZJYvGeZb4kq%UeTD`jS~c2VO7*Ae+BWg`V~0UWlJXQRhw>x72fT-_FIxNBstsB4sZy#-8mEIXJWP`f`cT$F^z$`>;2s==NS)3m{7^scf)px;puS@Z8RTTe$^!!CaoWh8=5TFZ7hyU897GYZ&#95n9FJAETj-hAxx>_No=JJTcl4q9{t8!}iu&wCU=E7Uh!<KqT)DCFI@fJBhMz08r8f5`CR{8<_VS6>>Qz~*MST^4~M5Pwpzan{1<>5_URc#!J*Whu6)X*mPG&i~F0#8$nQ?qOb#LjuR%X3f?f-{Q^f=zL8(9Q&9Hvklf*P9rdRb}?!K-d$LvpjSD8h#G(@4N?QVbrrB$DQh)|uXUs-sFv8}+{j5o+oW9YM=TbD2*HmJK~)e}qVeEzH#tc5%+t`ZG>k|geEX!&p$Q>Njn{y|#c!TZq!w`Dy@T}l@D&>@8hrkNJ_#`=bC(2JtP+>QM5t@#+st26&!jk$ytbL2(!^3AS7!tOm+2m#%E6PMCeay~pyy`I%Z7rf&D&fh`Gy8OFp2diZ4>AW`Dq)et7KY9=Px8<m*hE-!odLdn-qGq-9NHbzW@(?@&^{8qw_e-1F107ZD0_s_OVP`FM%E!L5gX#2Z)iMJJk-(YC-K5_*rOC*Leb%b+#1EAK5Jb18|6}h3NI~cIM;%uq_bZLgFxdJD_bWy<+`BL$7w8)3ed+s4U3`BJayY2(pa4+)DcWfU=}dSA9|tRy5ZXeUAFowC09*YSeP<9`2kzOYa-So4cAFoBCUJ)H8AYz<4QVSOnptpkEz8T*IH5O6cEP;g+_N52sRyFhu>Ub&X*F9=)v#F<I+TKs1xfUiA!2_EIrs*v_mn;UUFBd~*sL`>yJyjDS~K-YVdv<Rc~MIUmQj+x3zsA9<hks%&Pw_5^w7V#=f`J0>=zK)(rEo|_WZG4twoouCrPAGjc#>INsJq~dCX4h1El)o<F$H(a6}Xl060_I3=>|27rt)C$80w32Y!48}p!f$v9XNAA*(Wn`bmz+?kX+z*B8q=h-$;Oej`d4K&sn>O10^A`}duRw%<M1Xl-6~3P<5UoqFS{m@7|LRdyie}6AEQvQ|jBZ?y`}>)-a`bz@3o|d8OrdbsyeA959%BVE-Lx8h-I)RW8C8&p>l6_APq6*H|M6<=c%fmfDcHsy_fP4(BO}^Xc7$31guSKzT0=qv35)Cg9^dm!-zFY_#$5D~28;WY(3=Ea4j8>dBi5pw|JF&z080=TEBL^nuz+B38>)7`()aIriIal3I$${W>t|bqaZqK&4hY0Xf@kUX+>ruR%TvEhc>fqX?&vc<h@FJb7Q#Gx7U0DcE;=z0vdt8@tdN{Brqe&#W7(Q8^pR+!cBnmhG65GlA!{A2wr9;se~;Me8`4%gVrU7M*BUE25HfeVMTP>`MI|m7#sg#lKHp=#CV;z9ECa&E9s&%I;4<jN18?q6;!pvH1eXh^mR!;5m-PXQqEj|-#};s5JmK`0N7BPz#Nm?I(CAnMqHLbs93rK-B=+{bx>Up+Alf#j7SxVNdt<Fi*0II>jYJ&Fhu`FT1+E|Ag`NZlewj1;X;f77Jk~tNFuM+qsoPjOd*ipSTh<;2Wn<`LCs27BbFlfg|C)~qMYx%g`>GmhGMnGa_}AjNlHUcStifmaO*JPn{-d~Zo-885{E%<`ttkNZ4<bTnfc~P%{<nf~Ui#oY60U=xo)V6z{M*bu+Q1X6Z|84Ulsm>NYJn?2NhA!*zw}4CVns|{*DPK4=ROOT9}yK5@pGVt%v!&kGtTQPzmmi7l`X7G4r%_b^y@)sq{#wlY<z4paD@y_^Og?;|5`KK6%g3BU?MZQFoJ?Z07G~s<DtN{`c(oOY8`nVcz_Cn9>HP=qDB9U{(Pe{7fR1ARA->JQv**X9U<lp7>h=OUSxyjYDIsf!>2_VnYvN!odLs6PTr#ckO*Y;LQZ=~75&fx=vP)^LzBIsrSRRK+ayOG!GZDe&BVovR*1v5(6pra3DOb;65QIfEU!P4qI5|QK{BIH!{>V1R&~G1a6@I&+KbqvoT1N%z)AM0A9Q()SzBdDP>IfU<7mZ)pM8pee6pzzqku+g;6p<FQ;Z#w=I+3Egq;;f#_fvRe(}|KOL6yZQ<^r7dHcy6=#S#=q>GE|k*9?|JU~=x|A77SdrvUdPvHdNe7F(^Z~8D`5sltp;pj6clAjrA`YhpR`uvN*U+V#MjEHYdoPjQXiiGkXX=7Asnt>NFf(s>3*xFCH5b-9yZcRqy7;aVoKHOzG$ms4jht@)T0=wUWV<14~k8m%W(XaX&K4!hp6dDrcRH2&x>ka+T|5^TU4t99wA$Pv&0|q5_t8oP4BV|tN44mBp@hP7}cNoI}cG}w`zkbY;UZvJ~&LGMO7R0T~zF$;s-z#u<E>Azmy-A%N-fO)yXKHm1(w(?hbX|lIViH0hf<U_t#-uQ8Ki;U3VgjX)pxc{j*J0c<N*&)2=9o48I(QbtLgzAoOHD1TLfBz(1{FhJAH*M*5Llc_BFlC%Jt^4n)0rWqvBwwg^Sz$nJ}^`Ya@N3tjzA!eRZ+e>SV)Z<WYTV+;AzC+bM5{GngfRwL+1U9&!LvK18~4U%4{$?Zy7JJ=1!;58xpvoW5`2W!3Qq6uE$`F{`o%hq1KDL#}(7Bp*idFi*Y#7T^T%01yw2KZ8iPsfa8(8wBpLH&$o67R7+Jsr)l<`92FZwyBTUiF!=l<3aQVzJ!Zf=n2N&;*_3eu6|5tQ;!J6?<fqh}CUp=(@XxdLCa3WwVDyb+mwwN`eD$Uy&lK4&P4NCv#xr2L@k=4XGDawcfug>#=U@UN3*D|X1=NH!TeLL(n^jSagwYW~&L@J3!ezPk7staQnov}O{t^wsBa<OB2x>xZOfkc8#3dh|l)_>&o)cz&bqDB@T@~ewLE_gy7!`q?|0{o+eSrMuq1de^WeurBVmr<n`LuHvYJqBDhQ1)!>`qr``)CYgJ2`gC=G7IZy2j%1%S*<JLNYnn@IwO9p0Oe|)ER!$_xl~|M4~4`X6yTq01a$HEoDZ15a@P2T%HY#Lq|v~%Lq$dm>CbNh3!4IfR%P*-QaunTje{x#M!v}V4v#ySbbpG#s_2)vIPU7-+y8J>vnzHmm*R0aa62Qf&|Wrp~ODtRkRj-hkrLOc9R~@_KPDB8W#4k47k%^3UBY~D(;?9qcD4bdO+XHwN^da!0hO;Szs=!oG<`;NOIiJO9>H5BRY8vjwBJr0Re8Ug*1OwsAdH1!CW`ynW^s>U1ZF(NUmhzP<Z@c5?fJTE^(LGX(+ll!Z$83yhA%DHz-MWf#pdfV?#|mKqYqPX8AM*KF~htH*twklziCd1F9aTZZkKz+meSgOFA5G*t~@Kk$PS`xDPX1e{=L0!xHe(;0GbQfIC5zSH`OH;+ReBwzznwSQ8cBNG^>4$J1FNG*IJKz>&<F9M2DoK;YK!<=Anp!vQ!FJ$Qc$d1j%+g5U1z*}Hi@S!;ksG00iztD*E6-YVkxd~bWmEe#j(>ud607N*PVPn=*E8ysj;J!-G?yZW(}^W64OKBhMDk&SjC)48%K9MUZR?N<t7+UGu(@P5|3ZBbN*;xtH*KrsJLw97W!z!F`q=4^Q44@;`4-{;*4Pm%|>C6kpVe-(+g1cy!wKk$5EWY1vt*u+-?<57BWrC^WwHip;k0B#A@vsOTR`VwHPCWR`ea>Q_|UQCyVY?(_(`v>aY3Cext(2&}0)TW5k#h{z8Lnj^MO?Vbp2t~a)UUvrh0tn#>aU+Se!q=Y<soE|PsdEO;-_^)RbS65E3`D)$k+_BxO9ej;l=Ci$CtdC_lFwj;WFUYRe*`cs2MGG`U-I^H_|F58aikR0!}ePO3oyna46sBuXex$DWvt>B<?OloXGutj(g`KFu=w-6+3CwNdaT9;7NJnn*pk6^HbEjRJ$lg+7oceqD!=fY!m%C?HYoh#-6AgBF?t@lQAs!jk*61r;0&P_EaMRpMhp<KZrs8N+S=W5?Q<1L5=TVmtAi4>P;M-h)<^{mLNLGt2PsH?MJ!GpxNp6if$c=q^E3QH1Bt6abXh`j2%`U`7~kGTOxn<pcgK?5p5P>hl#CIqww?uxT11AP5|V^QsTB<|5JBo0XL9*ESRPv}tx$5ok;rtnlK@1_Gf;{EA*a;-HXJ~TFWIELcoXK22tbS8Gh=287w==DGX(@^>>Ej)Br^{1yD^T+b>0o}e<G!8t;BTP(-2^j|K_~65Um`gD9~VTc}uc<ubA3%RIWTvsCA69E}tf=OelcJ2v+cbctnXaDbT#`S@6{5Ve8eUR-8B5VI&Z<^S>Qpp1CCEMdIVCJt+QqzV(E<7x+r%iCRnWK@0L`tXm$$pQ*)g8@*P&xcc2rtIS_Nk8mX@E#x;}>0o$8!KGf=+*j-v?df$`we&(ey%Zd9dwN|dqOt#8^y)jEzKRZ1tk)=^%E#A^Zn#s!<pr-d>~5$iVbtab7{<ZY*h>hKSHYVZ8GThIWNT$rv-VOQF@lQI&N{JEosO?-nJo)@UcdLW7Kg$tezay@UNZm%Trfn((dfJK0rzS(_EnUHM1{)YlXs+?gm^&Gpo3y@$k?Lbi1DOfL4hC=RDMbx8++0&Vq_bMAKTTj?)nc9&kAI)O6J4<>C~iX@Ql`>Xeo1!)chf8NE&~EpPUK&DUiQ=fd=e&`$B}Lyd{As98>l&Qxs?+=n81vykN}oE(CI|O)1E{m@Pm2satg?CG084r^mVIQDOgEThTUQ*XY>~)Wk#ph_cV26GIV2TAY-?M-<-vY}pfc<)0R+q>SGYlvqM&--OAvg>unjp^j(nLz4{VR@qA?kv@p@0!E=&q=o)k#j_+oCafy_W<D4QdV9rUz;U~o-YLX-mjbE2AE`0JTEaooLwn<*N%Gu-R`!(g_CccIGN%=fMR2*Gub;7=VY|q$VHu1_i`h{mo?Es355VX7JsB2Q!39>n+EgS`dEC}M?G#&v_*@Ta0=)=zMe%lbV$2bUaa76TLJVNVOdmJ#w3e=JIiJVt=`%_?{S|I)b9grH(e;a2PohWF8HO|OCbOY@tOOC$3IZTrayprORE%|60dQF%@)qrhryXNd=V-%7B95rdc>2EuhhL9Tq=Fe2xALY{gl7(od~}acD{U#A2KOG+z~kQD)B#K9$Bhy<OV^;{gy~>>rwc15*$*ARPov7;JxC5H%7>6An<!)X@VisGyQu{E?iQ2vUHuPR4vBLp&_hG8;Z}pdS&@URgM5X$J#v6#NlRd~h!Tf1h$baIeI+FY31#D9Bb!Lh2Q52qhs#%(tl*B1J%ON6QWuAI?KFzjnW|nQq7bic0JOB3AxFtIf$GsueQbyQ&D(#gsI>f_DN>+}YtcMfq5ss`7ZB2@YKkD~YOMU5lR)A?E;)q40|{#`pVlD>-jtf=tK}^{Z#tMqLsUKTAO)cb{3$!ddU>|aF($8k|MHUh$UA-xTY-C}AVj|+46BFY&LV5r3Tfm<buJkHxn09ARnHbs=f=k{8-&*t-DE)3lM^pnmaMq^c&!upyVt7Q6|2$<_IRBDIejs4{SivZk6ix%3c$(9`A5-fD+wlxpW-KRQ80`-nqwMYyhjGWQoLzDw2{Q4X8w>=dTKYJAptD`OX&wr$2?3Etu&FuL^$k#N#rDYhJ?3@zlT!RjI|RZn9rl^v>9`tC0ewM(Ef<3Q0JznjRO~LjwE4KC){OM`h#)BbF44Wqp9dmCkP{N_tDJ#mS%mwBtyu!d;z=u7HMLNHhWp54s-7*8BXs*OVUm*7Gd;4??0slV>GYAK6FLDl7D7%Wq#7I2&#kow)Sst?uoawBZ~&pN+Xbi)K&&J0+fF^sUy+gW!|~OFk~ZRf+?G=@CdU8s0n^hUO}PJl~~E9-q>fTS7O0wep4-R#OjO5#Wp7Ke~8J-Y;u^aW_?!0um%r1?s=Ev6>i-$z+jIyUg;JWPiLH+J}xd4au`2WiMIh9+pENzgqfa=s-s{%d=XY0(!Qh<TyCJ^W}woAVh$Z&)<HN@KY1C{B0#^2>v!Hv2*(}shvbmT>x-s9p_Dm352X6<)LgF75G{&8HS%Lq$iwy2Jj16gB#}prv1b^9j){Ha_*UQPFz3Q7jp<@`M#Y80mpXErZ$Co$myY~mZHag0a{DAbig|R(IogDz-28|Wdo!nqWB_5$BXqA%*bdi6Aav;uw^kby%Bqwpzz1vPvAejeJp1uDi8epZ*ZV^l##*qIv5?hfeTfAOO-54@)~*+LICw65PF|0kbc#J{d+cv;^(F+UX42p;qd&kpvSjlg5T!SL!{${Hb1*i3Lx}<A6v><FlKnpzu5b=^bz%^ffxvZ9nmYtG5)KAaV`|>NoUQ=>3vX3UlT3;d11AjBd>6`9>H_u1lzIzHih%U2C6gySA$yQN&b=I#J7Y**?fwK;Kz-Ef=AjF%ET@}&4)E<WRbkH5_El=`pfHHzAds3rS9D$T{drOU74#4O&bz6!grSiSAlj#gcwpbn8up!^t?qaGoh9B2RAX>^9hsOdp^lDtA{}JY)JHUR_X~27_|xbKR=>m?CwzuXtZ!DJ!W5C|1RVKsJpv-EXR3A{miFPZ{*-x!O?;S0V=E8~Tbp$a{TZp<-_06+A$n}vskS<BdOmq!!05!eLG5br?O_}RcVyq(B!fc(c1UIUp52$avU{xt>0a|SIkdXm%Vo{>BFJe8wK3s-_8Yr7;N2^i&x5zfpUYa)193}Cgx=?!xf))hO4)F5A7yA@bo#?2y-a{JOaFWrdk88h9}R;wf+aEQC8%r2yg;S-dpO#HCxQXOQ}3kezyZQFd%MlgRZ71o($N}8b`{lb>Cy{EePTxRq2xnfXh5PpFqvG~f5X$M(k8=qC@Ez$ksmZc?mB}>qyMHN=L!W!w{aHE+F|`8?a**7>dC$+a!j}{9EnJzz?SDFDS0aPuMu@`8iHHm-*c2qigSyS_1b4jfbxMS(qJ&Z5q3yHrR=r6saOe7&GQCI3dk_p5$wM4@HqVXfo6Yr&Y3bmA!pnAhKxbQ!-<g!C?58EMXUp>WHQv5`JKpMSf^@Vfe~H!eN4CUt~aem#p8O2fb|IV0!_50qVDgyWYj?lbgJ9gVGB<8%nl30+h&KKfA|idv4RZg9p=FQ&x2|)>-BO`K4*7(>nh=S+u%&~%51f**Q(;<IIJzlVxSxh-U|y{Wa%#_jZwK1*{YCX;YKU#d)~c4LwqtQ52^<Q4Kl7#q)P+s@=mgz+!%s!g&}5Rhpg2Go&?EN;=19fQwqt0xeR<Bw)ra|Z=n>Hxrgphn^nZ6OYLy3LdbPOEFCZH0aPWx5vm32MT?0ZZMVzDhde<5Wo%&Egmf?3;N$A5it_RAKO7N(f}^V5Or2HvPcfMg7=mOPC#Te#O*jL05l6?7^C|#N-F6Pws;JS%sQSO>lVcH7$iY1^U2Q<bLoz3a7syZI+hKk=3ut%e7!^y~hJj$BZ(Nk<pBUm}>b~=V0e9&qrgq7rH6r3>j~<pNRYq)abGK}<_N&!0qJ1XOHXjGP2`+|bLsc6m*w>*^hL7Z}(3}GEJ6NMsfgBm?vKFg^pdS87Rr~k55D_vS7!6{4Pf|rv^I7;JDU>YBx8~b~C~_>+>?z~8xPbuzBp?sVk2ELgv0eqPfTzN(`Yyw8$gedV1iI)WO<P|rj@sm-mG(3EsZ4dccl9I9)!@2R)dp;4oN?;wH<mIg5{I0KW5pth!V??mPVfP<fTv2M<q1m*p*OI*1A(>n1e&Md0ae+mbspJ7Q#ON<8$&|ORHCam+>L4t(~(0fw*$l)dbHXi8VfP{9YsD}U^AqOY?6j|oc1_SunD!B$hdf#wCP1(t_6F+s2u&S1MKuTRPqmIETEqPkfZzW^QpPHSkVXY%a`{?Dc_{_8i{>0rc3Ba9ZBt%aE&Wuhm6ryN1a-E17C}G;OrniL8^y1nXEtL2F}}DkXE`;R3;j~-q-hT_T=G-$`wq!X7FbEz4v9J_krjP=b^gd1YXpBVo6m91A16dtRulJ5}}=A4H+LR;Ru!U7o>MzjuoFLHlpYAbif!=yZrgd;(l0gGD+zglk}ZEVZS=;YTmH#y^Kzh5^0MqPV^D4qh?fFYN6V-aWUoBLJ?97cfUw8pj=Jg&?7c4I&cQ)?}P<6WG-Z`fFCZ{8{3R3*!6hgTR1KeRIM$BX@lwu`*$y4ghI$zRuw=CeL9kXhJ^?fpecvE))^r`BhDG|OcmqC8Bx<WBY4SpBC0;LZn=<6W(rg>>mel?Kad3exRkD#d5D~s^#-d+OZ=!3d8%3TWeA2Rq&TW?-jz^L)-)VAny_M-^(LP9_)j3W%1QaF&OFWKfq<6~Esj^Oz0k}%QZQ-sKCORUW6FO^<0Om-@)_&`#35?vCMbrJBXEa!3m+o3@m|Xtj9uQKQzBY*z2MB<hl+4)SzPoN^g~kpN^nRFbbtgXQfo`^;m_OoKQ`DD-GYq;HN1D_nT3Jf8b_#Nss&vUTp>4(7moW-H&U?G3vJE<l!Vu4^Dcx9Ut<7&@mpSLD)@no2r-=H@{22+O6s^GzZ;RTb$lwc+`#O7hqdlE2*7q2^^<d(o(wTDyhqV@;V{At{5@IqBYimEQCy?q5j|x1k^T9hNf@B)eeH*xwzE)4PeLJWfZgSN1&t)-B=@#yf9k7?f-E=!HwvSBqHT~R4kHxGLKan{CCA8Zq4Nhg30bu0dn^!I&1%{eNc}HX)xju9B~wXM#U~eB)5$2sT9vlZ{<+8(O0sz0c}}^ddt1M)<h?y$1{HAqGTLOh!ezUOS1da>WM%l9(UCdqyMtU)=pEEsSYy`(xc*50c~`|itH2A0+wOqtPIv2;77emVTA-6(98(#JzVdkPG7Rr=)=cKNo=km2or1qSSe`ivRkd&?u@i+ljb=H2URQ37UA-p{l{FSI7Exm1&>tRzNn_91QTaP1l2qBJU%|s}Qc#V{vZYS*?XAan`T!QDS*AZS1~!E?tk5iv1BNH16~5hMYrsC1ujbYw|89mV1D5<~ab5NvLG=;9&rwSTav#|pSXVKZrkuT6xh8^F;}Z5!SEIheMy~cQlE-XSo1)hUuB8c<V>M9arf&qRz4!bjt!Ih;Glq39uv_hfxx{BH+En-ZfOd>?*EP}M4nrno)1_CDi(XU|UkpgBb?0g{7_RCU=rOPkoDmk4rRJbjOp7Tbpb833JVqm>*ov|5(gnI1HLnz?LQZWu$;dwNqkj&;lOz6kiRI(ZJfCj}sRwh(**0XXUCBOWc(B^E9pAJWfi7X7E)MBRa#s+30h~fdZ5NJaGbI8;{b+!4fLYZE1l@VfEb=RSSRqiImvNaPvO`~EMOPqy#iZdMb1tZodB)$fm=(2b<$-gt7MvMX9Uw_nS~gG$W_HuN*hOkPd(ozKfqoaYw23(;n3Xm9O{L{k(aE{i8$mGa>Dpfl_1I%YBOlthupT_?s9Z0}{6R{7z$5>4k?4`k{?{!~O8k`hK&VvZD79*ot61mrEdC$}g6xs{RkjaQZ39a2<at-~wnKtvmvUS(su@W<f6TI5jFwQ|*9iTZkzu>`20)JOB#kMx)luM;nw02R89S_Q;I1*J4oW>7OS7(L_=x%;@LI3a&h+0~d{0^yQ&k|56hEVnnMOf9RcISOXQF28d~ewN43^SN<W${A*VOD4b!M>@Pv~vP-CmlWtKIS4#e0fW33wio(l4tc)7$vA@(5;V%?0+}X8bp^pcMO)JdC<^A`c}P*(J1*SU8iMdYM#W{zaV(abGP?<PTKN64!jcQ!Rz9nL7Dvca{~KewL}Pn<eFi%-=rr&RNY-Oy@IZ>j>2a5d|VA$r-vvj@@`Of;S#|VlcZQcKh#ZL`%}5w?5%U*e&^*d5@pe9OxWOb}=Sq?tm%H-@EdIS#r*$OpjpLk<520T4#`6f93db=k!{XEF#p+MkUtG5R^9a2f%#OOZ95=)^z045-}X?ug0w?QDO#ZrhE&Qe3keA-Zx=*&0q>^IT_MuFJ-IEu+EsS|53UMmdlprJo9xYE>$W!fUL6Ow>e#JLmW;lePxbP^NSy<@P^%YU^S8X+=3_X)WKulVLLfuekVH3G}fyKTElTJ4{heT-^&|;eoZ@4wu7f!1l(*a9pzF`w7w2X?g5Mq6H%3l|F%o4C_45(eXM&n*e<UQ2X*=Q?>Q{9pAD%&Ip;V1z?uhVT7r#{$U}IjNVFN?uH+*~&EX3(zBiE<#H?`wpv!R~S{h;0W#LYtfeho<r4q&sW;^gDW{%w@yq!l5hsVQGZ|b9UJ0N`H!Z7e{P&Y_()gj^10_*Rn@8EgDg{)b!oQl`IVz2=ey5}A-x*>zMRw&QujFziJPYDG_coGf&S6Q=?o;Y#5Zy<#n6%a&<QzO9@&^CIZZ&m+LMTk)ng*ojeP3!%t-QjiPjpDByOkx6(#FP2MU%4jo)i6U9@&-2c{^q>8G+*p9s9|G_pmnT(zrhk2T*ae}wM%;Krh3W?wl;~U_j(pU7;c@Yq5#bDYU~gLdjP*F#U0u2Z<AN{uB<{8WqMn74BxnxfdVUP?kE7!Y(g$^$e_M&*T{EfEC3$tnEgR@fxC~y`Cbt2RM)>UF}7O_45)<K(}gOV=3FB@rGT2BfHvojlDnUQZl~&6S20JX?vI=O-8PYe)j6<zAQr{CF3o>1@1{n#fI*ad7B(6)xpF(Pc_42w66q`6eg<;7E_d=$1=!A>!B%7kd|8N2A~1zoRcE0*`~s4~)^e*R81~l9B7F$LJ1gRdv`=urZVed38~#=Vf(O?DEHbJggr}lr?(7mnPbbnVNT|Um{`;6~k`0V%Iudf<XcA?4jfkX{2+t-8O(vpxnZ6?IU>OA41T~)ziXXOHbb#li{1E_T(g2xE@NPj?qJ1O~un2-akrA#Yh;t%ytjz0M8+KX($!n$p1?#wr!<`pau!i(i{_kpZF2r3-3P?Fy2;yEg3SB??C-ClbpJD2}ei)Aehs>+wb{^MQh&t~!o?aKwtoVWFG`{F~_1FAKL{&RnY_&jqv&4+301Eky+bTm}dl;$_AN;z99eqbfOgR;#jG~(-CbED?q>6@~g^O3bi$|L}`GYj$&4;2VzzJRPkZOGcwQUo!GU@_#%?)hBMb-oay;e?gC|`ZSJ{VTmW*vLt#?SQ9Vr3nfoqC4dTjMh!v6cTC+v7!n_8-r2(So_^Qiis9vPyWIg%a~ukc{p-NX%#rB8_Ek2v^ziAlG@@ttLuHI2Q{XH80?K85H1#aVc<cF}gHl4Ue@l<LPoSG^eu~>N$19190PMw|%qOO2p3!^6&Otw@-x+y18LWDj9#&tyg`i<sZOvI)%yM8&~_Ic=A7jJk$r*J?ZPT&2Q)T>iq=YJKibm7L7x)Pe=$mcUHQALlt~YI)zmW{?@-UMWj~@?s-L3HpGT}_X&6QAkubgeo@M}R<EL;;s~+hKj(r=b8wYvGGH?sR^|=NEU|e!HcE1rfLLS8zODY`QyZvF0fWra0)JmzQ0;J;-~)~rqJNM`LX{29)~v?(xLXP4gJMWM8k+r<;l*WPe=G@X!4IZCmRsoI&{E@dHZvPbTP_n280`=Nu1*4?aWOxQir=nGnsjIl-+FnO*qLp99MoCd<avwcsOGYm;V|v`UN*{$s*2KGk^+=fO0Ql0XpNOzZ%b3mV2BMR{WHI!qHqACmzuc02mDnZ7r5{Qp6^rNm4IF6ehN1|JDTz8EaFcBHF^GZ5t0N?YDu-bI_ZU9)>1jAXj)fSr<bkaMP|CuVAiu^SPsr!{~rLTDs*9$%P_Ml=kzQU$FTw}mU`!EiNh4Q37|_Fe#?_4{KJp!=FF`}qwvB6-5e^MuD^imI1NX_bU0nAwAr_HtwA!73iqJA1#?-fGZwXKUI495J9`-^vu&Pqpkcix!{%g^UeQ3G!+C+T3`B1LlLUk+vgxp7b2Y)-`-(0&p&az^4A1cW$myq6Fn2&8Dr<qx2Mnf3)}(UUIItSCID~rBf_GTsBj?Y@Sj|m6w2>ef=(3EjKf%Eym<xnPugf-g@fL;35hMSHL7Ws1GG)3czy?{Q6zw`}x#BHnCU$fPp0>0HET}wcC`?gjk+C^p!)z*zt$zn{q9E=>@1DZfVF7AG7z}0mL4u?JzU*idd1AccBS3EL*xCti89M!!b%J2`+nun8zU9CLJ-xs>_48=2_&h`=xm9S;M%?RDQE=!^zuuxL&f*{7M%OK~b*yrbCfSW5fTx#lxBM*B)zpft#mE+bmEpca6J*eBA>bol$%`I=x+*?jePV844-v3`w9?u$#PS9wGatq#Z{IGvI}yJ4v_4Q&9`4~Q|2Gt<;;pBMUWNtfT09R5MXtO-RO2>1r>F2IqE;HFdmVwOZ<1`aT!ZL|!0CmHEdQk5?g`>EzU<Ay!9cxHIZzqGGdd~j_Gvhu))|OZj|#OO-S~(m@2jX6nKOlP$XN8iP82foECA2rV)bb2pUyz;3&LVO*y6r(=LqRF2yP(bR{*YDhn24#)Z19<7LfEO&a!pVx46yJdgq5kDyLuO4!hMS56hu*wca@IcnUMASkhH}MAs&b?y_Xvx%M2v`=9h!vOQO$cJ6_dGlG{V2ive22n*yJpb^oNCYmA*ZMCQgm_{zh=~<DaJPO}9^+yd;<9#ptCw|Fh;|FXg&8?o2o*U#ft)X$WJzA9|<<F)EFU0o-WKrbj4cM3fS}loe*G+F`9#TZPM*=y&w(Ew)#rPl5FARD0X4D|x^3oOtIX$pEp(~O~K)+tQ`Gf|wqL*zFe0uRu{KihX*>Z`gfuXOafrZvdIu&7wdlH=x-1WGTyrA-^U1k4YGoH_eMj1nXJ<Ix$`e%|fz7)g~bvBa*C2HHdx}Fl&h<El$U1JNMgr;QEd0^20T`l(x!kdQPj8@k~gv(A!VaD+8MN>)~XOoQEqS0%^?A(s^XS~$0adD!Oy=iFhI^sY))IClj(*1Q%-Q<v$>XGASn3aVifgIH#J?eu?$^iv;PojU+VgRE7>;nT26%M$<RM0a7`qH1dy6Fu!z5On0I<JD|TW`KaxWJWMBcO1(aNsjEii_)ye)L~ezzevyF>aAA(#~{rK!70MN>9YvP8{T++sT7Nt6L$=HWq(#%-3()i-yrd_z%3y6;xtvE0|bi{Li1-Usql!+p1k)`Xh=L411Q}AuiaiGZ)F1x%3SvsuZzZL_`msez^?uavr1)v;l4v96aM45r~~tn~oaapr4js&{go;5;t5y)ZLH~7;x}@3&U<1yxq=j4a6rOfLN2i7HNc~)RakRbhk>&jL$&(LUl-aGC;ZuQ;a)N^l1)?s?U3OiM=o1ikK`hjv&wwrY+bZk7fQ6R}0)$7sdrWao1ghl#UXuCnYUY8_Y4(!4$+3rj;NP+f;ApENWU~<@}#QkF!hLv<ID@v`TNe_GnccesygNrUt}&ahm0phv2H4t5H_XvuYa+3NE7Hvt{p~&Vig4VeDc08sSki@n9=zp61Ynu}vG)<ZxbZW5CH?Zvu)uipSBN^m8<yOiQx$<G0=%%sP*(P(7(xBUJ-*jIC$jdYyq@6nrih8&7Q-^=UBW=Y(ffjW20XMGGF^1r70f3W37apciE9);hjKkx_8>jH))T39n#>?1?UF9P^f1dr<t3S%wiZ4WZU&Xu^;FkS*XEm6M{rP&FB^rqDY@Hc~A_Q<M4l<7Sf7h89%)e`71YCiAm3JV0Qfr$eWea<Axnue&VkAe%V=*OEmBg7_U>WVAxYro_(J87(6ahu+F7GPbmD=saX<R9q|tY2``(O%L-2O*cN3PZS>cAidx?L(f*nhe+@Q^fvT(yQzpn%LpIB@#`K>?uDXhT$STeX4VJN!u0Vto+L1m@-DyBe#Kl-Zn3AB=?|GcPCEzT@lDd{=dGb521C~#=^ZJQg2YjOLR<nykYbEX9jTR{tS6-uF!$BHflptL>JvRZIW`c=AHlQ*1LpJgqFmOS5ARZ*_e2K*#rF@KUY5zKaBRwCM(Zp`J1soCQ_LkE`d7GxmH<Hppz;7q0c&!@;(iFlIEvz#stH||>YF=|%GviKlH{Yt@qboqB3A*hd<wNp)#^kxtzvHrJi38JPYfF+JQ8-@7bdh^tXA6A@pmQz+2=ZlmB)l_FiAjMi6KNQ(R^DNfw!Mp__V}c%Qzli|0Ht|URqhNu}sN6)0IvxQlUQNmJry;j-;l!jb{~gM@0?CFqGM1<;IoOreg)JB%|Gl-!?6&pzs3#rcSz5$myd9dXQyG<L<^fW@n-&CIW}0)VKBvyO;@)iG-`@D^b~&G9r@LP%4^2m-{<XP@R(bpVhnodTCUnQGiA&B>U%YQht{Dmj?GhiaZm!aLHCR*#x)EGJDfJEMrJjkU^b07A7y)GXg8t@|o@PvukX(6Fiw-E;?Pl9}YDWJX%RD5;Y&u13yTE1PVfuotqxW+|=Q>)5>Vh?QhK3o<9IhAqj_f6~`54F=cjaNgFzy0lhPDb5c{J8Q)eMW;_Fos`$fE($O43fXLChw`Jr~c>;g(kB0@FHs8Z)NBF(%etQJ<ADt^^z=v>s(ZWC@KFz46Rz-@6n3swBmwuJYvPhljO9lw#zW<Ee@fQUudPXW&*)xfUm_Ales6e7voOROW^p7_NQUZQO^OfuU6qbuna%v<wIXkf)6s#?~sK0jD2v>woxVN}^bVE6^=Rg`1+?M8FiFuG^TIk8$zhfXubyAvoIh!y^ylm%`#Kz_f{;i$+mHeL5gF>DdLXu|pk#I+616DWZct(So+^ttuds9fyms_-`NVlY<59JvuPtx^R=DOvDUOH73_jV<aC-maxtZ%X&1DYn`;>ffuar-v72GZ^*#DJ`m?qK1#>q>AsERpUh)D}D}<Wp@dy)Iilfs@h|NL&3eIka{l=?MIG11Vc~skX5hDQn54cYGdDc@g~pMHZ`dKn3b8N-EI6{HcI4&FREWKLHhbQ3Z;8H%M_W-IGSAzopk+U^~i178js|eMhn9*N_W75u|?qE6)e|1l)ity(@S&#hU@(J|~Cm@Q;gN;o+HLzZ2AVGIHK8!}IX_#Q`GgnN3|Fo>;o!b^Mi2biV2uVA5q;<6&MOZ5Nn`<qoaGtA;pe*!q_+oC7=n5~ax@OaNvudi#dD@7R^d^FrZN!2!;?<||i<U^+>h{ar1I{u7EkOlqM4yMa`x?h*t=mH<g)n$?bG#gk&-t8SnmDCQPmOUU>4wjC#N<&;&xib9kK%*){eI`rF?$lT1D9`C*BI9Cw&s@@u6^03-g)3__`wlRFqB6{xOQxmGFp(ldlW@f~w0N=Kik5Lpe1;u4ux%!Quta`A`jK1+vGWAjW(?E76b5{U8T#ZQ?v{L4zv=TKRA{&cl7Nm6mb#A1N8Z6$%?lHVUp)a>F<Q!-Kx00z(BPfD;EyHu&WmQYLCeCE*El4KdnwAwlHp~Zl$s%7`Jph;|qI1Xs#jRBfF0T9ca~7hNdtT1?H~+-}qpuP*bG_Pyx6CeK9(h^Mi-MRMR0>Q_qk$x?I3_M-tal-hjhj=O&CW;rB~s<V$)AM!Lv}vO!VwerD>k||ZZy8kAI#oE4_H`sGZP@iJSCRr8r0{Im<T8Gy+hgVO!Y-o|Btw)8*+81Xa=}dn>wj1m7KX1$t0?PnWtGs6309QM<17g<}s`H8Z#hETT<8>1Wf!fDFch1?!b};L}m?|TK?m;Jo1S=v1$x8^kuJsyAl=az@nBi;{SAM$v8?K*zJ_Vm}Caa@-+P1dzJk)P<LPyh@d--JgvTb13PLz&G1EYq*`=c_$unee1jz=!4r;BLxmZCOZ39Cc9NSZ7Ngpy8`zT&#^ry2FdR#HhE#3RfgBsURd(75xDciJES$O%L4x?{kB~$i<E+f`)<>H(QlNa<%jKYhc)BFG<t9WXYt#dfI=d9gNu4O+a(le&yGV_`PbUz0#OT<!`YVgvTms@MJ5!^}zN~P+GP!eVT&nWaXvw*Q_)u|<T0=oWlKw;oR!FOq>L1#hRwF8h1Tbr~EuY8aj+R>vDz*kZ=l}*`Y$-r@4#UV_Qj$&=TEG@Ws{jDUq_Ny{Clb-oqhG5DZ;XT}X6{@?0BcNM0Ac`O0KR&G{MB04Z4T-unUQls*<0%Wm8o5#pcB9XReh8HEIZ0t&*@@?T*fi`{r#;!B$`OXWf?2RREsI`V)7OL-(`spFTj7rF8$+?W$ci62W_ya*)7JSs!auQITivg`_)qv<`{p~o~ZqNP5_P<w4KsSj{hfT$TlvNhfMTwhO@AJMJVKjVU+@*o+7<^HqEYGl6cVvY)h(|sx}NW2@*%W%$xoL63Z0199Q2N;}i-J!V9cWg;-udKZ?`%Xrcf890-I=Fd$+dQ7oH{HXVpkkIE8(;J_Id2qa13$i4qFm0L`g8RcONJ`8;wxK|t%hCd)}ehm<JGy#rD$EI(sGSf6e6a+$lw?)vkJ)>a{a}C*r>7#ucWcxeyHKu#5=~t`O-MWvS8Ov9zM_|0H4ijM_?2a&)rHIrt1*z)iH1!MMIb|*^)L=A!73CIPV67k$&wI!7raUo8`%@c^zT5Bb`HRym-LCFlX%D-@u*ETdix7i>kV^!Kvo4B!sDzt-CIDkF061ufI3Sfs<k5JPB<UJ{MBxPwNRdNGA_w897%IhK0T7}Yl3@fI-~cHY(?%Ge^~xZo=H9ty=1w~Nl(TT}8iZ6D;>cr^B!aqzhDfY0&=8%SAh}0{u`s0{UEF30^P*^wv}b}foE!vo6QkF+IWG~i;~z5NSQ9%hK(4%yDA{%-;04jO9Sdk)50%5prbXc`6Y2GXV$sAYR`i#H6X)n#B2KYfR$*zu*^-E2m|tzyk!A!InpsH+z0vX0y=RnxAp|Ym*X2~t`)CN*=H!hT0gy)?VeYI^IcCOia5XE-&K^wN`3yhYktly7Nh0;jN)jOVh2px$Qz{qH4Gg@g?rgi=!lp*JN8A}8*IQdoU7uY>-F)b-7yD-L=Cz+XS0YvaRjDi*P^M4`Vjp!nY;NJ;jUOyoY@MO`MfY}+Bk*bGXg{bQx-pLJ2WYnKWRL*ErfdXxj(xnLMEb|9q+Vh^p8A_-36{V+!74^ou@!L4ap^;x`8H$94Y53rY8q&xXEfWh8IR&*EL_M$3>pbzpdr&0k_HqX3Q8cnM>kI~7*?t{Jh{CVCOcFs*vEquJ<3=Lfu^CJ?~(?GZaXx*d-<hWa*?gUX&8IB%w~l%RUxZ}>|*qwwL;OT40OW%GPbU$S#%3;4>+SOP{dca;LHdE-=ZM~#@@o4>o`|*Xb}ldBL%l)=-x>N*h-M}<uL@x*%qpHJWuKXxK+M%ig1`JYCw{R%%IPD0U}AsK4UW=VX&u)c0_TXR`R$&@A`?{7D=}#%sjJes7ZUqeQ;R0KxhdAlD-A*bwDY^3?6E;#cX!ALuudQ4#G!5ia@H+!elAjNl^9=`EdGr&J>n9q#o=VJhU9$;JIk(sU?)oj+rR)m}b*Nj)mZn7CnQ31=W6Yke`)k<V|qKq%<()0136BxQQfJ{MhZ{Ymd{7@qL-_5ZZ$jGQLPd9VXL4-eXKQ2FP1LHpSyhFqzh@L1hiLF{jX}xzYgGQL-s(SGY5CbxL8>F&@0P1PVWtKt?nKLX{&M*=Bo7Cw5_%sx`eWH*T#NCI{}q-!vi+?nz4K9z%ZopFEVMD<2t|J5x6bOP*v#84e*QV2mJ9W+F@#@Q0}}+WAi2lFP}#!9r)aa0cT&1m)d1A@dfVIUseA)oS{7mwPybnZ^F7_%+V_VX%k@sXmXKZpiFO0>f;?UQH23@!RCWn?^<xz{_xS9STbRQ{oFTw7!298EDEjN7f@Tm`bj_F55ronQ~w5q*y9RPDS~Uj5$MUI84FI7##{Q;g4S<W<5zECcyhUAh?n{c)|*ty6}Odb8GyV#JaKy@lx&glahU!F0-02aR@YXA65KFm@@2one3%!R=KlP(t%uk0w_|2R}55`g+Oa2dP-89m@Y4*UXQ4%eQ`pm5uqD$5+5;s2#k-8InnQ@MlsNTk@bWVBcIQ#eh}bG`<mjGQ^ls4nN^0BuvWoY%-1-FSR8>pdtFH;A!kEIPM__O;;qEo?C_=;#fxu3pl&yw;U2$<;RrkBUSAJ^?Fw98Q;`z^g;HUSQW_8IP%a^ckR%p1Adk`&;2Mq?A~UkZUo@pqns!kRkrc%y^jx?c*E%+YLo5Bz`^S<;k==C0J9b<>b_r&oq{gz)@|rd2^j-p8gCm_2%UrNt9Gg!M;3-bd(K&qsN@SO?2(O)kzbhE3k(X`JYHGs~@rqz4P`{iAMzeB*bW%rA;^JPbr`6lUeFzPWBKMTrPx~nBPg=@TAHfGA%mL!EsgCd}oQOrD#WM8MPa|%CAS-f=6|zp>=fVX%cui8BgwZ~l{L`!^kSGyJO7*$`G#-Qx3z-`Qko6Hlk>S~ZkzyAUkYDSBQeFKPGI0^^prg0`NBY(e9Oe^uNyQ@zLfZk#L`X8PW2hKxRYc?EVoV;PiY4bIv!aiI!(f<&f1E3(clWrlv7uEh12&6i_kN1VK_A(53O0GEu$SSw6-nKi)P0W#c~*$2GHN<h*HK7SLn{ZU$#Bfb(glSTtBCEA*FI&z&hyFJbN_Jd@CD~n@yLW9W{`{`K~Y8oru+V)gCRRq|Bi%b`@XMeIgN<5p!iM^YQ!j?m8Pxfq|?5ZABn#)BoP~162TYAF|Ec>c(%H}p_?bM*Yv`!BfumUr8ue7jy?<7sTC!lP}*tHeXyDms_;Utm&?ce$b&C#KcxfbUL1sW5#KxETY~ikNA=I>v|DyV))T;PmSR0ejI;w~GO|EfYaga;j1`hZRM=QaDs=egqTj5@<<|1fc>kREA3<a)bYUJQe(M*J*@Z9;pidGpQJ(@ngR;opG<A58C<rLnK700-u5c3G|4hJ*CmK}Tc_<?ji0;rC!JUF3r~1%=P;>jH;t@jZ8>Gg&`y=}}<nwU-54p?y8%QwANL?KF9mC&n`Wmkz4uVB&Lq$mbLnZR7))M)dgd*hBo*(8JI4dZXgm?h^PlAr6SCQGc4t;Xdum0Kz@Sl^fT%J7EUX{yMtG1998LehEwVGZm%$V#{xpuo@wK2JK1$QIv0*jJb2Cm(fFwAf5u6*gix^+2|Mk2e$;?suEt@xaXv(%d<IulDXDW*>GuQ<}FQ+mzz76G7&bi+ER`9`m0pxO;9oGuml%*q}^r^GOm2q)kTy#?ObqadZWNTcSu&&lVi)gRl%g?Y~UdXkuPo38{(_?}1-!9|)lcw#_wou|;ae*=tF38+6pZe?J5M*#WqZVcpmkscINl%Jwo9V_>vk^DuV&~NJsY6>@>Fn>!njhqZ|*-cDfPZZ4ApHr-XHxbACl03gd`L3kEO<=Uo#hx$JN(7n-pgs!f2!|A61~APB-9&t`j?Z~IuKLew&7A{%@!fOMdLp3C_#njKGv->t;KlD9)q>|+SHS_A_T<kCXyP@oYgovD9!xo2tux^`;m|>5>)T6B%}!+u`(g$MKxBH&0Fe7DV*kZTM(6rVKm_4LauWcRaVH1z79QP;0*tXCd?8}<Yz*yYX)l4D1&(=kvK;0pypLB}djJEFjC7RQ)?9fbvPNZ}NktHuS#ZMYILh6~>u5P?(I7~CxPCx^%ML7~cTvVPvhJT}zgBt_Fz!5s(i&lz!#*z!S@5uGJuXJsB1?oi`7FvaJ#+zbK0cHL@6r*qsO!i?|3L6CI@<EB_DZ;L>U0v1Qzp||aXHO;U?W*vBxW`SF(=VR?(q_y_)O?0RfcJovoIw>C=Z#WZ*c?dw{mB|JMODavhEmwUpiI8e<`XgZmy)EoF&s1v`bytEoFPrX&xs$AHtLSGLJj3>fDrLP~68md4NkW%@aRAhKC?Fao6G<`HN@y8|?Bn_8ar^+H`C|L4~fHze@fSH7_^B7?B45OY42b$)HHgwcd}w_Ftz6;B21)1=)%ANBk|`0oN12ZVp;--q&yqj*BZGI!eM@W$NOR2J-D~vwE0uKq+(*-4qi4HVXHWlrbOC#w!3Tk-}Oj<b3Px-lOPS|1}z$RN0m}cmJp%j+gN+2Wr-+o1$Oz01(A4d5K$q{5eVTe7PhqZu%szJBmN9U!!Wi)f>Rp4<fvd@c4J66Ujs6N_<Z)#2Vlt{V$0$+J*VIEDf@F>w_8-Ml_QTr;oxj{NTwoB-6-~Ve=t2I5wGb+->{WyDIEouoCLGp^PP$?zIfqC(W4Q*c^+Lq(70$!AGIldr+jl-V89s*L<i2WrYGB25f~_7Q3@D_2i(imU9E1T0-x-mr-5gOFV}#Bb-`pJn|ikh~i*(`nNM|G5SEh1*z9?;Fh@PGdI+X^mN$M;l{>Dzzp=NYLPTnC|&5#@z3{|J}ka`i;Dss)q#aMChJ*12W)i<u8{(jZes=$4xmH_%e(w+#insMj46Ks^w}F7-C)_E1A`vUq~^lnrj1J&YH$RLpW~W*urhuOM=rGX3^?^3&fC`G{-R`jUu?w+spt-J$MTFpBBqFGMH_Z>Ly7Rz&Cv9?yF>=DJ!wv?TDB6w=nCLg_b`BDRNbvcPhOf+h>?g5Z62d$6_%OkJ#nzfAWjBTec`(nH}#>Zl<sPG`F^@-SN=)rJH^%9pjtYeB!uia6=&*c=N6!eoS*tlx7JoAf&u+eZYm@=%P|bw9pk93$fc)y^Kq*m(}c<(Bh-5)Tp^CUC<fz)RC8CUlra4P>9HyuBw{Zxg3F>hfiv=Od0C|gKc^NEx-pB{VaVkrq`{pNeFsG?y^*}xq*|@jk|uZqF{adtKH0dt?ZJa*niT_t`I@3%ZD)9w1Y|h^9=b-%f@bs-y@T9x-&LxIK|7NuUR&*e#J(eq<XRABM$`@f)nH`DNFAdvqOHLit!EAYAKK537tTrS%Il)LcZ&<W5>-Tl)>!`-t+z^@lFUk(kSrM>Ym%WQ0H`~R)z=ZE+XT9@QBpZPqcQ2EM(d0*0(HXzw<ZzFurnM8(s-qWYn#`L=CwW1p}r%{l6$+jK;3vZLm)cjMSCtx(2VUubC+nHIs~JeUm+l@({Oqi!coUf`sr}PPB>wms-X;wSD{tdsL!GdOewO3`zJNP7MCH9KZu>t3YbBbR05QNH*UZHf(ad(@pBGNYRci3WGqo4*N*6p`ccZcByEIgP2CN>xn~`l7o_HeI?`E0lOi3w*FLbdapaO8Eh&~R(JMdmKK8@6aTBH4o;NA><L%(~t)Yt7FMwvRztm|b2QWiE|MQJ}eCf2cm|X83LcTh-Bs%e;_h&}3H3kte_Jo^bj*Pxo(6sCAauufyYWOAKvLYC$0v^j{nbCHCxv&Z7&<rb4PSnQzYwM;N;6z%i0As_I;!+pP?5S+jki)kKLUz9%6R|Vv8euOPLGCqruZrZd`dYJlMcyV04PRcbk5}-xX8`m#cT)411Ht6kHK7IMIh}%OwYeT!YUYiuM_(&MVzm{-$dOXq&E;>l*f=a0$!nc>d37i(LU8d+B_aF!db4`Wx_5&<g=~gzJCf#-Vg3J|2po`rR0uL8z`1c@5($?8t!}##JC6l7Dp|PJT;@d6myXd9Y0YpxU9eU#uFxMm{6S0&A{6E7fy8OslxCDRiwH@SiVGtc+6>C;Ddk_h|3AYdT6QVOt=gZJ9Ol7lD(^F8n(5gBH@DZt>=cLXCfht%e3RPJh7k+MJZCVw4MHAP^lgIATBY;9FKqkVw}ovo$j;a2xllYo*53%J7N;-jRCWZJ<9inlR1rnEgXcfrmt=<Qx^8dG4+FXIhmM43yMp6P&ULsql$Hi;Hb=P`dFX}PF_H$2p<9VtVL+N(QDIo1IvdgQ@#`!G#VfjT34U>8crtmh=zCPIpb-}W2NLtZ){hJ*mDc{|>aq;=?%@=`2YZRYdg0OaxlVlsUmzbG8d~yfc;G^BUIt4w+U|`AYEl`~f1*s56%O>(?H%NSj~DsTp_aYQE5UbmpFe!G3V_}mLpq%(gw2`UPZA({f-(71{=b*P&eLB#)U2iBh=|6~0tD+Q!<f9`u{o9A)jZHnTYYR(cmTY{@E)Nj`}W`S3U5ccl&_&WaE`p>4C-hs9S|!~A4^PSk8!BFjg1m~oX?~jvxd~$fyY`fiF_dM5I!9DcA-<(id`L2Rlt+HxS=y*9Md}TO#%lAPTmKnwKC+Oe`=4A&=-meJ5jJlEXUcWf<2n$a%{BIT%#HVEutgy(|4W9J?Z7>-6}eh39+pqQYH#(fL!`FiGm*qr)Hm+4oXlDX5K^`*A__)`$-4{x|Tc;dkZ2()U0;lmlppIE-M2y$&2cuL8O80d+y{cybzj7B@hkE2{ldsR8~eL>k!Q_;=+?lwBR!;;fY}Fvc1DWsN*()YjNNVAj6N+Dagig)=7Yd?ElgKVuWBRfp3tl&WcG@J!!|CgKgg@kWes#kwwdH$Bqnu?UFHf5q)RIWH(Yh>eGF&x|7xs;W%EB{dqTmHA+MRf5%srFwjHd1u$X`F+vJ}(W?Nt{m3d55ScDxq2e-?;+XdYe+<pkA@FLNN5oQ4eeHpJbOaB@=#5R&#r0wfunpriXRt>4vebdiSm|m?<poZ>i{M~d)I?in4TH~7=x(BvEUY1C^kr4_ivJI(oCWQ)tEQPFIHRFU8<6xC(sg3zODe~p8hecG@($xc1FF*o8VTsw7t?l?i_#-*$q75G!@zgmFLP4c#}HEZ=)>#QiU|z9`UU_9?w<f{xe(|I>YosRL9s!4THsA?8IouIk+wmPnJS=zaeG&`&GP3Nj}DX;Ay*sogu@8vi!~MSYz+aWr`$Yt69DQf6~e&N5bo?iNc=P-V)k2Rks5Od#Gk)8a)t~Z+zbO@KNNo7nMEYS;QV?ni9~5%lvfu^hVnpBU+hjYG3*mqfO9djlE@$QtgH@J3Ticg7oG?~O4lvGBo|5=<kfCRCI=ply>0(_LVXC0z<}k-DEl4jA3e_?oU{O>S11{%6XO`&u&Z!B5=N!AQh+)GjjvM1M2ZLiZHg0>%e$T|Tg>kXxW~oxVkA7sh3$6cSDt~JrV4}CmEZwCRj*86tP;L0BFsRlSYi0v3wifi#8>3W=ncUC{n_x=Q$esH4xX@E6xbb#Qa99758M`>OQm|W(rRnYs@N{>JN>!G52lZM!FkfSp-h9B#uuL(G<D!@0t8K*`CA%#29WP{(7VlCTj0>L{`Rs~lH2J(AN6Wq_la~?VBc(qG6wF8<|Yd&x=0p#F?%?FH23M;_n=eGin`5m)JT7Xch+ICvp1rmuxov+*+zEcv)V$HG6uJ!M)Nl^8R@M}FNLU)8zoBTYXLf-yX+2WC@=v9#xP?bGnBoq2ZDs1N3D!@*v{;1%aB~!=5Z;>oSR}n!ex%;&Tg{w3&K!9U!CuszFR(*iw{&;Zb{Q`2Y16RY_-?lhHc)a-*1(L)b4sQ3c@e#KOczzGB<=$RFnKt9^hgYiYOa_ZM;hLJWDl@KZ~mvteNOZl7pKSDy)WIh`PA1gkviKIBBXt$h3e?b1eM#;%XG0HR=kgM0-%=$@)Aui12b@a=8S6VEL0Sc%->QK8|@#6oE+hj3(JDob={s7YD4=H>Z}a&+@IgyK#|Y^IZx}^%Q~I%Ih4fhZ=63VFch}HIo2(k^|JvR%iQ9IAMrQSpQF9zW*2tYG=lz0N>E@pTr{QJTgGc`wQh0aWgzF#Q@cbqSe5EI?2vJGt{PXwD}{GE|;L1|Io`#e5+(4Nkcf{`yM}=n&Zg^r^51%TQI|;`Gb<KUIJ9%S5y|Y!)&uc3UtE~&+8<&%haO>B*RJx#^Q5GQ_8i&)z3ftTq14b6&_rVBWZ(uBE9$QC*Tqu@Lq=w*o^(|Rq2k`Wwbr!)g;ookovppw77T;lnAvpkxy}OefXecT4Byz4)6$?Pu5y{T6VHR#xzyd@y@d?FL+gmor=NdtP$b>vKhi9%0}GW>#t7q#V9Wn*Iy_O;I*Tvh0@qO0zQ^D98tRGfw7{sj0^2v)+7@mV;yi<kWZQ2t=Su&ltI#&?;)8?ClLQF-&YyN6vvI;8_>9Lip&Sw^_yUq?%^KS3?cLK4Lv>eaWTbN_q=<E$vQw?WEeAq;C6iG->d&=@y_$4U(?cXG%V9W0_y75tQVH>r6bv|Q%dlDjnJ}AX*@W>ZR)Sbf>O^%NAx{-gc|LrLoeD)?5{IgOOx|exxmc~)OflaHLqa0h!LM!OS%D0mI{`vhi+{Nac;8v9ZBl}ZO=2pMrgj*^{~|PuM;ltiR@K(`tYzcF2WYgJ-?R<Q>RIJt<Co=ja0>bAxfWYYKI4DIR0{LAt08l3E|kcr8e)bxA8Sc*V!!(j}mdv8k>Y#W`A_?J>VBvUJ~6D$i&iBRHAAWQn;}ZV3}U3Qo2yW5qLOsKcAin>3fbV!B<WjyF`dOPQ1lV{ambZI)id{k4gf^6-875A@gT+K&(jjgA|>rEMBIuxycy+9{L`NArAcgITw{wbPU?HVn{>h9y^_(tlgI}E6@GcT8Y1O(+P2ykOU{xeR(7w<SEY2$$8M$Crx@CJUcn_;0c9|0ce-2F*h(QweMgK2U|QY!TZ`8FVXgU%dlSE>P6EHCm8=_yK-rUocu*WoDlvG5(|~=pOC;^7=f@NPF(UfN$L}4z8iHL7Qnn*?cIW3EZ#V3F=S$4W&B=&4?sxB>;3I39WZHb6u+YFiv#K!rn85zaqpgfV@OhF(njq87m%y@Q+;83Z-bdqJ8LlMXYaA0Jp0c$xn|(i6;IijAkfT3lO&eq@5cK7A6fFnY3Hvs%NPZP@Q5Z3&CK&rs5pEQz%nw=?XJg*I^xrLlCm+H#%qz=Tn3&$D9}Vo-SD)XFN3<q@xZOOuDjC_+SY5IuO6}ITUU?sz+mw`_fBT#5Ze{2bEHf5+j!9`n2n$ogHTN>L?$GHRE>sO{rr9Pa6v%a@_>VD=X$tpg<0W6WRPxmhnw%gjCd%&1bx^g-gUdc!A3IBvQe8K4`6}{O2C*wvOt=%;f+amAq;tljDmR3cC6I9XvF(BJZLELa-(K)$D;c3wGtA+Q%kDQW~UA~5-qfq14#$87e0(XWY7dHT3jk7xH5W?vjO8~a>Ps$+(@>0K}v14PRnIfes%)zj3NV64?NWHvd505K@Cu<mDBmeAuXV0_`5)7dS5-<7cpScA3<|v*&2$pj`J9_-+cqj3wBgo_V)i9rA%`)wmb?!&vwzEc`RL&Si!n_^It-V0f*^VO(C8uTMi~46fXP&XZIbbUk!o}?QR1MW}MuKoD=u|PJi<jzZve-JcOrIAzN?Dli0iRzp^G>yakMRNg04tbEU;4cD#)|+@ymD0sU9nlwcc9Y+q5=2VL_G4JN>^SBKqzdpN-css%6oQ<qI;g6yN?wKBg^G2nng)8!HrZps41bctz?xE)7JVcNudfM&L{$C_}u&YOt?1ja>w#ZGe}Ie}ue>A=)2x$6JPT1t>nF-Ac|4I>pL$67R$f7DBQLoLyh(4AhRhX%G0s#}Wy!psIk-lgAsV&@<$E*a@%g@N{F+cztrfEh9InCa30G=@AMu)ga!qtBpEy~kJ=3F}po=Zi2ut@k|$e$yz)6O*GJenkZ$fDg77FLB6d$PquK1DuryzPVvhAEG+7t+WZ$dMRDC_m)1<1MK<$+D}{#HvqGy1G9eVP!v@ilu|k+Wu6&Ug_i2PZ^Kch)F7ptw>BY8?_MUEQc5W)?p3o={O0=qhu4P?-T=7(_W;Q8VE*8OqhPbZQ-Xj~^4zSNnT*f>o@f61-_&GY=FR4<`Ox{>S9fjs?fQG`u5YtxyFT~2{>9cJL?%YELY#|Yje2vc?`~I6lKr}7sk~wOT-G#mw8kAX;bbnV<fEz^UTFrjT-n%1h*U{zz~!N7Lxz%UqRxWbD&=4*SB7?xbW!LU5aoe$QBZGI3pH6dQC_7iA5lDksi&ZGkTPPo0>HqGtk8Fm&`vZSNDKq}=(a}fC1Xh=#hj=Pd~F)VT+McBkwy~J#v*~5o9m!p>~}@2l(s1x7>Hs4ZvVAYXZ74>b#D>hpKm+z<B#X~NT>1?xRBYuh)$im_xxHWE5F27{sfuPiMj9E&(2?Chs)af*!dgxIfw4vlXcNGZ=64RNfMNRfL2a+Ss8slTe@`4{hwp}m%i`)_w(JCuk~}-&2Rm?b^BSL>Tf)B<ZbaGuXl6&-irIpwZ10m!*tEN>6(XbUM1pyN2EG1B9bALqRfx;Id`py$*Jt<z3UtzzwAcWe)&J~@ikSIpL2gk&M+EUAOwgY@OTh#5)|-Qfv^I>Vo{=DH&(Vpuc8&tm0=(w)Fk2*i5g}$ynH@!Rjb|BO(}I<JWVH1gIyPksIgciEZZmsz=lY4sWkRS=iuONE>&|m{B&w2&l?k0_>#pU$-E$8;>4%ZQIHOUK8!(vO`9^Ci2;IJdMab>Jyf|}ph+YWwFh6x8JJ0zg{H)*v5<~VLM@ECGAfZsk_(lIxkiXtX-m@(GGZs7PlrmVc}~cV&qu=t<pV&|65w-vq$>hT7nV(PVU1=I3-lt1HjE`_X(|Dt49i3?37~SRSO{Wa*-OEu<G{g&K!un3{f^GL>C$3eZPtDF&ozH9IrsAr|JCJN-`&(y3ZeGUJJmV$cXqY#X|L|u`qI68ZnM#4E5B^_`FyO|sxR3&R&Lk0oWUPI=WfMR&1P1opu*}ho1ZHFyZ1EnWisn?<vLwDyr_6O21YEB%L-vGBaPOsD;anScz8-C6H^Mt_+{0>)w5d4S{qEHN}(21FqEol7)xnjg*2z3mkVY2SJG&hnf9u1T<7j9s}&<~o2II2m~yyShmq4O4$?dB<iDngV`>uPM$I(J#gY+<eXMl&*d?L?03ZPf60=YM7#a@9B+^(g9E|5UKnOn-$g=6-Yn{bE`2cknwgl)vK}UNp)wgy2Fs-A^lJoA1%ga5Dtuhi9P|wErD6dWRruXoRb78dOIdZ?UdbtoNZ%9yYuglzuM1iTn$m@uvWGe&!0-eR4YcUL&U!+slD)TA_j0%HTKi-rWA^>ZffWpFa`Y=WSkD{+p=i_pf^mR=5$9GvZJhd-Shk^*5in^&4+Kwtd(s^yu-uDbGO1!HB-mE_35437=3K=bScTy^Tgcg}_&HziLLQ-0?5ub7i`3SdV@m{mSMIrOXIjpg7<XY@ilu2-Fw}4F<i>4o_Y**}C<DNdod{I~7tIxH=?AY4S_a6xWwlk0tg<w)2kvmrRUg%db2Xk1)n5`h=ffffY3zH^YdWXx_=^5)NnJK(!vhSNCMrXYYG?2d-i2I+S>cw1qtCPss%r2p5j&Ign>PGZ3EZPO&?j!@w(WwX!XvyV{iBDqjNeg-n=-O!c)HVwBzo4)sX6tD?yDJg3@SeBDH`WMK+?}khDnW054@XY$Vbhkl%1I7G<p}=7m%O?wEBz^RP`Aq9CtRv=(KiAlze@xkW)6N~P{S{{fiTp0fa2^Rx3b8fZqp>oYgz6?QNX~v_8iY5a-Q`D<&LMs4eBl-6OpTReObl?k2lF+&ITt22F|y~d%v)HMJOc^PR)ZfLO9kd8)jkYBt2#4Uz&I)2@1mf&UpeS`ppDJ;Mlq>e?@gj5mSvxnBB+n_ap`O9)vIBpTWg}Kch~1espDo=;uu*_N^lV`zpy^qoVFz9XevtGF(GbH^V!Bob|IE&VRK9rL~tvGHcDmd=N(uzKq?2<{~NOFpa~Z^x)y}2%Umg;Mg#v%ddk`e}E;B?$gPhY!u?_MHGU{@)emlIEs;d^f<&)HV1CKB*fWOo6LANMaqVzJLsAuC*obA?~T%ccgEl41O{{<u6clHP_kt9@LX;Ft4utQ$l8qn2-ZhzNjm*vEKaCNwgg0$ToH*K3t4DR7@Cy-KNT%!+EI1v_jD>Ob;&rIhLrPO!x)+_DoDS0)Q6xe*-<O^KzZ@1L?8*7Xa_<_U(EK>5I(CtR4o#Bt-@79<R5_@B_cR(Oce%xLOU5rpvA8^QI6M_B%xK6Vfo`BU&{vhDY(;q)SLr)2*J*B@Py~OrR!=|b7u^if?Sc5E$}A@RM^sf!-Q)c@ebIwi)+>&&49YI&#Y{^gfswcX4%rp`mB{ijTKZmW+&QzZ@k{)AZ$BrS&{ke!i!K$hlkqZ0;ESedIZRgu<TCd^G=vS$xVGbdX&adB`&8ct_=~e5WHWcDA7LbXv0i^<KzhE`P|2IN>uA(pW`W#D;3+jccgD$yFM{(&AU8CnGcYNFlB=rjSg~S_Ss&9a$I5<^>%HPPq1DwNj<Ze5-<|z<iB!0KGiNdwh7G~hO+;o2jrs)!=_O=)EeH?G}Q-o`=!KutdAfs3#W<2&~oWaBfhMV;g*;Z!T=|v!lHmhUyG6k)`VIWRZ(Ytnc@;&N^GPyDU9RmsKNOOJdm&VAUdbwC8K6eWV}AfWSv0n=o@msA1tEc4;pOfwP|-LH3N$y#{MQ|4GfvPQ<nh57XYs#+i<wcn)+?B%2n${8~XpiZ%RiN%xTBGw&WXQo#dbj9hmtVbr;FyMTe@VF<P1E9|SnWauAe2bNV#qzpkL%NvIs|XN?E7mdPec)0`6-dc4znieJK+J>Fz-@`i*~^(^rhA)ANHImLYykK`w#StN@*2Nsb)Mh$3hsFWk*;=qG}nQ_?g#pBiz9~rHG{GmP8^hX8`;vg?2e7jq8GnUf~tOr3J4(M1eBh6wz{yAXig>12CBQ{jTij?75|3U(KVYnYNAki`wf$YNE15iUDqgU3-hZ9{8x*?7Ex-pZhq_E^*$1B;x0a}R-4HC3%^{S>;0m6y}zv+=@c@&Sq;}?jhP_0(BWm6S9Pf^H`i*}i(d*1@cY}!RsbWeA<Nz~&#W^sk13swtA|8A;#SW@;_0<QU+Rqk6QNu4F$CbHECvK{yO_6!gX>zf6_O>IDHhrm?@@XKz7S07Wx%$GMMH>MOHJVDKsxNJPR?hxM#;@kj*x)dtP>aeBo6mcosMrHQoch3&nHQ!j|dRD9UH56HBesEj@a6mveHE1ymQ4R0%$(ZUlevYVwTm!nPihbQEP-ppUq1?4p`~K&y$w$%3;K@ulUUO#z;`D1|xwg7>$`YZH7-wT^EOR~*MuacnIrOt+Ai`QO&V;H@Vs>%c#N@r8{}uGjSE2v1hQp>aWz^dFc12t&6-uvOrdIu5i2LLSUW8<tjM=OFtT9cnBjy;b;D9?4hiBr#zzs?>{2zeGdRkL>e_6EWF%%r55w38{p>In94u{lV^^4Fql#+b0!J&x1F<_9pJpY!N`7Yr)zOGj9b`XP5;NZ}kazOk(Bh?wazXE`Rr9R(VNUij`4ldspt}7txl%0;7%O2|784vVu%j_p5&>m`%pdYq8CQ*R7&308*VF(ap1F(l-3B}WM{z*VQHgb(q1!Dc7nar)R8?*^zl2iGX^-<zDF(HU(4GOK7pFbB(yAJwHp(e0&0BB5`gO}51-~Tj7L^R187!RjUs(M=JIN9XRE6?Z~St?9_U8^t4eK|Z(TUHLH)91xE5XY-x!tIE3IKrDX8T^7op(H>G<xx#GAapjvV&7{V!wk@1lCD3u-YAL2*<p*kc<%C@WGIe+Q=}la3tg=L>&NZaQF&`Gp6_chdC!q4tr^QHPNbOnvl*0AjO5-MNhZ1D_FPibt4J*|`b(T;0+!=3d**vF7Lz7>X7^ODJU%p6@sk%AGXQh!2Vje+QvSDWRjul@1i!$@{@CIz_W_UgRE>Ajm;{HL{mCAtU;haoUBA{vlrQHklkP)uZNP8~>1O`%H587c`Vimn|7|3k3gr@%u@n+_$#O%ZbxCwM+e!)q3Q3Z!Uk;jGtVlk&1*5?Wq(1N9Kq<%}tG6~-tQecgJp<o2YlG|wmtgD2P&;{CbxS|jkAk(q{ap~3SLn3B01sS0n1T&8_JFaTZ7R8|!Qj_a!KIvHccI=cR$~}`FA+?0nvY-=bop%>0b~Jw{TbCij6{|W#{6W0AwXXDS-JaDu?Jf+H$+;-L*A0U%WoyYA!T`%?cezn(G826!7Zs{7l8`&iw3$Ra97guKvvF-xr@rhwItrax;KLK`QS;hKBR?j{9<UqRpayu)2&(&74YodS^Ne*m-|Bvd#&y<mur4wzs=RhVyiatFpt+9%Kpo57w61*+P{FaV1s5>cKO<Tq)n*f9l3k?F%}AY3w?mh0hi3D=I<zu<XbpGBBhFtDXnoj$C^`6k|oT3*L(I51$}IcNRKH>cLZ31Br(j4ynTSg0&QJBtX>)`?e!cR^VfhdkwznH?`D)*VRA08U)ckXz(N6@!wY8fjDd%G;8k$A2yV9K{izba0S)icL%V0@ZsV=cM^onZxVR@u8?a^ia*EP^%QgllAE6T^EFOiqWbW@u&3lB9UzkBv9^elVoekOU3vg9!eTeZ+4#ce0vO8niw7C~q8^vkEhb3g(>(nFq!DL$R4>K*^2nr5)kG{9N4-?LeY3V?5kAC`{n%1S(v~}^aX_+;mz&5l$f@+o@kZtnjnaX@k9g0?7o(XE9eE)pFpU@bJOl#Urw;|SM`GS_Xo@IZue&lH)=gz$rR(1VGN79r=D31PIn?-l|;X${X4X5Pjn+@`k>!(`Ll~=;9FP-#(eW&&8#CVWA49FWQQ;{YU_v1;pYp*18;Sb$~!eQ-zU3?7Klg>7`L#VhGh^S^~{dIooHA^pMd$wk(a1CN*S9mR`GBPmXkgxICa4o4<z|hgUUK_jVZl=tqLS9Gof!PJt7RtD5)>BWhrA8$-7^_&i(@k*!#rUJ=nJKD5zdKqlyoZ*mZItmwb4H?75@L;nLA+>Azu>=RI6zmO9(r>81n#M&m4#j99WQF8%VjmR@{oUAcwW~IQfk`t7OPtxjna2vj-|8_bw>_gf}x8-E!Vj&B^o50*>z6SWj8cePU|1FgkXw-81DE)@@VR)6KnfN&PvXFGMN8W?0E;?w0X@vTf8mM$#~Y3uvld>8nx_=b4ld$Pdwy*M7vMi4lAUAIrOe0)*y=!oQ1bVZt&MS<|&wHu%d(qK^`36>n2{APK>NNCj1y`Ow4_eBThKKWnc0RakPV-UN`%lR*R25drsT!u%S6&v3fPWX>ks)V0OoPyLHhGt{<F1>59S7!F8TF-h4ZGko2yl+LuuLK#?@?SeLbeW_Bc9qJs}xRm+l9Rc^lIv5h1T_G1+8BRizW##b`wvgEOL2cAN{?C)D++~{0yr+&qfkW(e%eO{#(H?QG20g(gWb`~xaCMOCZ=Ip(z<I|$&wVDR<yj-oF<#;8fgK{u6M+J%Cq87h}*fy1j`&(Y(JR>LtT*L?H-HZtD>fB`7dH0mmRG0Lwr-Sl?ammf_dG>b71!lp=`;Y~b%+d%05Bs7j1Yw60m?$~@8hQX)Dr#fVyQKb!>+t=yO&CUFnk!h=EI7?Lu&HTKuCq@E1&h8wa1@$k)9@*w4&9f$(8k@_e8o*Ag8T&Z6_6G5O>uWbnYFkDjy-w$BDpq6A~5vKyQ%}>Gw{1`21ZG|6Dt6tY$L<|y_0zo)H}qm?I9RIYXGQsn0U4G`>PbAZg1$3tl7P~P7G|Th4~nNRA2Rn<Nx<K15MSEO$b2-na4ba=f47w(mTKc6|$z&a@(=I<0N3}oM)-Ys<WFDE-&>ugx?-tn5e!|%IiPliEH^+8cjcWOPf^n(3e}rLSA%+1H8tt!*_}@G!w3v2j5BS+n7Z$&@b~-0vo@%!1c|ul7uCaolkW=(VF$a8Yu93v*Dt#_3=-!GBg<AyF>1%{4^7;Bm5fuC&WL*eshwr(?kf`+`hPjo<>&mikw6FwR^2{YUI|IKV@p%pg~ttUO%SXTrR*rPcr<x_3aHooue_^eQ!s(ke;0JUr(ie3SpjyMacB=FiBk*n$4|9fS7{t=&khp&_NPw|Csb+dRDPbXOW&}^icmd>p`neAi_o}>^c}+1I>uv4UMM{T_Iq7&&c(yHpV;0Womayp5nA%TD_h~=y>#g8m?k!fT1$6D@{(`CgG&?Z<_TwhCC&eAwMBh%26c|k|scgqWB8bEv6!^uc;j7OWluhH7o!&e>okEY)yok)}cr7y|HZ{lRaq6nwTfOPSkzTF!kGHxI$N?m27LvHI<%g`7q5tI>XLzNmw%I>O7M5uwsGmw+ChQNBN&J^s$Ii<+lY~+A&Kp4-wG->(~M;K~fRKUE1Rt`w}^rfb3j9(Aps}htdeOni4a=8A|yiO)R7Jy(Y_nU|!%)CTY@W3nyYjFqrMCbn_AMQ=JWI27ln2Q&|9^w+sA$o(1eYGQvU+I0F*{yImFO;t^l%JSK`VH3zl^*n#Y0Fb(_%g2o-`Cx0xeG-=eSfZIF|7qC9TH6Edi|LcnLVNuGbPrPsEU!!^0eQU88n$4_rWv6il^|gq_FCo|qI)p@dN>)=$7E(X2ndKTLrk77erCF=23J<ymvL<}No1`yW`axcpO9M!3$O^89iJ_#zTy{S)xTY8prk{5l{&-S%Hq)D>r$;<8J*OM}8;)@+f%~9ESHu|b|73zR!a&f`zngT0<_u0(0!TGUWJGNMFAfHqSsB97CQ;FJXH=(p;LNQ!fGz4EmKG{5s-K;O26A+Uo3GB~xszL8UQv@?=BWBw*5-vCn5wddPKDaO=HvY7XEgO%r4EXlfoALE0vj0^qL<kX{TmpicEgD*CzU?xNKan}9k`*rIBOdA7sO#=VLj4o(wJ7SM^{CD3Tiu;o&=IpGNqm+@i$TD2i;L>B<07YB?47Xh1VoP#L4uQ_GER~?y!w$!t3T1Y!5YO*-CF~oQgA4i~COC3NdemW^HK2hsoRF9=fatAm{|e-oOsm-0FcRI}%pXTAB4}DpVTbToZPJ7tl+IzLE>%8A-{=qxe`0NTc#Xp6ZD!7+Um^2w!7RZOHoD6Q1^==5qhKn+gY(W(}^t*<<Y$D;P;KotIYjp!dXZ$2>Z;X6fs>!bQ&@eh=U@koA`)gKR)&uinyd6iPtL<k&c=xymAVS1Bv!(zco&Aoo;jb1M!ta^@dcyK@~v<oTdxc)!$nmSX;JKz_fQu-i9v4TMLJax}wJvna1-uf@ua&E!7#=aS{FZubR4A*5E-FEr1QuH_&6mfL*NulDT^XH+&Mk02Wsw;u=W=&L07h$5kGMIVRpwe2|OUdad6qHG3%==^9zz=U#D4b|;#443A`ZF@}&NJeO7@*9_|Mop)-uJN5p9}lTm1ThueH-jGoyZ;nWHKVJ$#Qj*)lCG%g_YAg=_yI7slIgL9#)wN{EUsmnCSfj7`Kn)dK~=+UMdFbIoT<4#6fV}(2YP>e*wnUdI``wRo$%696D}&WvjE;c2di-z1C*6GV=XYV2<voAsJGR-l3#%=G%#a(_^6_;ThO^34$T-Rb12Zrrs6Q)M+o~Aa8{8!0oT6CkWf@d#yUeq%`=Z+AiIX7+Z%=ftb0WhMBAu@(><(*Z;FbM+Yd<FoN@j?k^&jU-=I~r4<kk|LF4fz`MQlmAo;1MddqwWQ&chBd>=xh`sDiR9sAFDTUyu#jKSViA>-p9y#Tb~!<jLgi8?r(MPh#Ji_ge;{+fa83obCVF~Roe{C$&3<N1ZdZZ8r^X@tL0?>~=N1&<j)SpX8twSjZNf#1terwX&NQ5VqjL8A><L%=M38(L&rKs#r8SKk*~6dc`gMKHC)!ZKxCSdNnX$BG)1$~T(aXy(#Ab(E4oHH&y*b)a{7=Zp16za8&8?%pQ;4lHK$%S$^(DXMO?yJbv!#Y8(?p~mVLY4HI~*nE35chY4!+z~@5FSE0U!A;iwk;bo*Ebh8OH~6c7;QJsEd%)!<ItZh`Sd24f=^QP+C-n3ncraW)YZP$$Ky)p6wJ{g-4L51QX;VFbe+Q`W=6&*zuz=#j>6*-a<R~ZRcw_se8b{is_+W|Bc83s0K1$?3=6q1&G<}y2!Q}%=Df<mm^ocUBfRSpR2D^2{027wN<2zLq;Oe)7y1V;QHKdP@$7oa9hBbc^&pv)3BI2MK0_%<qz0GF2XMB?n%~8rtf??w^R9zDCc!y_JGAwpHRl)*T0jScH3s5_`cZ*U?Q+!K31Y#N9<;v~G!5uB`Dv7Ohbo%V<MhTB(eNX8W0l|zasCD}5wr;p23ij6K|DC)V92nsUI)>!H58|cev{QIUFGEVh2psv8NK)TgELF(4H>c8w9YV5x=M&NyfLKGb1sn&XTU^j<Pn{S2VBK---p68Q+S^|;AB|iuw~}o~ZO^VP>MQaCV$`axeWV(j;{0gU!}^b<yw^Bv{>_J}VtHiXY4T=bse{tg*nm|ED`%Tlm3;%2*ZCNott9uK>n<E@PAR!+P;@i&g1!*{8Px{GT_@&jZ!ot`OZ((S?UO*l=WNd%XJNmwa}{snKP10~m*U@=ocwnvB3@w+jQFINamMr~ic43HkhXRJP0u$58_LFQTL6&iy6g<>A?KCz#OpnZe4>E{=X=08^g#t_)9?YV?qk6FXmoJ#H{?dgOeN8gMW^CrlvN%X8H5mbF8d35YF-p4A*<l^<|7+(n^RGy^8j`4f2cvzHadiPrhqdnqI{@5J7kJblnt7hsGUP>{xp%GdJEx1!<-y5!o*v=wjI7q02F}&?oB(YI9j+#qKHVL!NlAEZFu3KT(=vJ4AiYtrnABJ+{*$^+_G8ZQ_c;NF|)4JMgy%co@?Q8w*QbPWQkB@&`jMImdiZ~r3OiWSzrWFyeHr%Ty^O*l8ax9Ar}h>Q3oOX2}l!EhmT-FJmDZw+^mYYRt0qRMfWP`I_RR+7p=#Pjj%IRCB29Af(&4zK8)~eLyc-7c?)2&f8odlHlQ`mO=VdC)i(LLkpK#)y^d+1;L%ANaxiGEh0He6#{Hn(c5x;dgZj;SucduOd^rrRY?fhlq9T_o=MI-52-RobGOZ3!;%(grEve6vRZAHtUL%g;yhGh))xuhD?Vybp(fQTq&hh>p^Gp@Ml4OaQ85OuMWc@?eQn&_tsh~9g(7{IGiwqx$;uTH{Kkc@pxJMPwpeAHdPKJq2cdX{^B4cry`!pho_G*H{9%HK+nc*UIN<fn6#W2`#!>gAH*3?m-XV$Xtv-e}Gm*_wbcSgM-FT#u}U~tb~q-8Ryrsw!=hZHrxeptmn0#oT7)Sik=Oghp7pG4@K+ib=sKHomm%HwIByb^O!Lor5i)W>b1&^zlE_DPL4VYH4iSle^<DukZSG@8THf}rDu(i0p=f&t!}d9a@I>qrQ6f02{G?P9N1o+0uL>X*Xku*{dPN}v|ldW=;VLl~1GG;_6LYZ0hLtdr1`|Gw>;CJ~rZX7aL+S%hMhQ);NQ=#1>-F3xMgRay^GHWxvUg=hw?jF^L62rs`KqJl>t2;*D;@6FfnFn(?tO{ivU-_T^FDd2&!{bs+Ism%ALizlmu(;Y@*TXZAXEQw>fdSl{$%JK*T_{v_))MD!Vlf)tGy`rhyxHdik6#KISKJNkoajGRD^uCag@cyE#;ffo=-dYv{K51c0%YqVfh;|;qyhL(Em;QNkvLZz_c<JF$iA^&vkZ$nLIC5j8PY)3`Vqu*9hzL@|HFwqZ1oQT-F(9u1N&MOfkQ-5~={N;HJq>h0S+AGXUBlSJG&x9)vgZ&EI`L+ke3Fk?<WFp+$A&piXRX4jLkEgN^e=XENzd==1K&UqaR&d1h=ZC$#<t6EwoQx1=t{5Av2J!mJUf{=UiHk;p1bN`p(ks2=q3H{!0I75_8_E1*mOcq>J;uAftyCmB5T7&diBGQ<_vG(Rv@|#{gl9pk^K}xwau(wL`P%fkODt4RVUxc)ID+<)JCrt#Q-;U3^OJxr$l`D1|OGdP&34ID#%)F*T>}lHIhUJYUg~d4xM9{GjdJgz^XPj`sHH33;>`T`P#GyDp0^Lk7EAv)`klWFqiran0G^QNMM7*R3>5a(1{|^M^7x+P901ua3OqoMu%y{=TzLt+)o?@Q5<tPxhzR<o|185NuVTnT9W^w4bn!7c_tA|M1#sqp}Hn=(1kQ8#ToRiiBHG@XE8=HaQ2R#I|`q}5NIF@0c2MI=BITmAeB0g$1L6w-`GSD5x|K8HrQMS|8}vXnDm!gCPGa~rj%rwY#Ko*KnQ@YTL4`EcmSTL>;KO+qC;%W&sBZeh^$UoKesn-x_mEDnLF3He(Gw!^v3Wt7uS8W?mP4H_b#TxGX=-Pb08WRA$T}hoxK^X`0sUGx{1n|`TKb4&`|tV*0=1`xqXxM1MVxbDy91AX9_4Af5*LpG>v^MSd7iEg^?Dg<YJ+!Yj5}Ry=%oy^=-HQ=!}@@zQ5D4b~C42fBcxA{cU3BtLJOZ{ZwA3>iV6swsU-}+s(Zd5ARhu^WT5>IsJ`+po9om!rG+TN^>R{z5*W+SL#$kyg8wm_=ngwV3xGHts*E5)vrqKzKl4;>KjT1T&s>tR*Mr#9j6;rdudt<D6S4MK}al&L?9+~q48bUMkEA|U`RqBaa1T3d+SSUq#`4tAM%?f++Cw-DLiaWj!}Y3w;NZ+WpOFE#^Uz)HxGcuY7C@RsoAGtm?l0T7GsPtwqQWOn1_df)Km!^m8v1M>Q)0%R98cu3Jrj`210czd45#XG1?B~7awnsyAO9N0mEvieH@9pj<R?Qm7OMPohdo(kiSgFg^G88n>SpqhrW@SH-pQlQngTtCP~r(k|2bkKo-bRnu7?LL9+wWh*->I5J7@SAR-fph=_<JDJV##14%T371~I`VDDF?JQ_U8XJx4s%e`N*BnMdZPvUHLe-0=HI>F5=_$`|uZGP1Njc7)L>O$#YZ9EpGf$dTO;7JDQ5*KiQ7W*ruRiwZ?J3zdXTlWijCb<Y2Swi+A!|rIXbtx=YToOu~;R0>wVxI=V^skZCrw;CT_w4*oqXcL6NvCqC7pX?`BP3}i*GyZ*4gWm5IN%JY2QfE~zt09W|7W6ZSci#5GdQm|V_Q!;l}9CD8bJ0#$7HX*udmz<ycdQfucKEaumc*v3n{geUVLym&1b^iHrv@8+~Z>3vut-tMy=_k(w>o*Cb;lk<|Oa_(8Pv7Mt0AaD~JLlT@%#BJo&S`b&_*UmqMwIk=mu^M<UN@K`<TTqo*z<gP_V{ARec~2{igqMUihvr`z=d?zRh@BE+$Db2I@c2jGs9tL?mZss?0rS&U3Z&KU^DDjrpmm;F=KSl{KH%i1B2&n!d~V6m$Qjt|{#-^NUgQO?)l2QLd~V*u<H8(0x!dk&1eE?RV&yt0y`9eK(}{}r{)*FEU1!_q9VL3@_>b5Ia=Usu8Dm^PG8B~RzWcOrTSIDXcDWR4nDlv)Sqo@UWIz7~~Ix)`36E4LusY_9=i%~lELScCFk-aRuRNy|bqR-;)gi*}87_eRnxoB*%*$G?}Sq-leLz#C2d112!AHsFpyp;=Fsc?uhL^lSGCGb*2;yTR;ir~em@gS)Q@YsegVh{iqh+!Pt@>Ak7q5R8LmC+T$I3rir5)&cXjVk~SRuLa%K2BICr)#{!ot{M}Hd~mM}$yF8QO6_PC%t*|HEa6l3lZ^)a*-Tmf2cs4V_xvxkRGRuBxx{;VuWSEI{7XQk>|xxWJPg?9J(exNfNxjP8FQMeYuDxHg8=WP8o85Nf8`E^VpT(dsD0DohpUv;wWMWo{z(-VP<`NjcTDs_RwZ*nHiaEnWkk|)Qj`9wwKY}L%~A17hSi!{GQP}P+K*zP_e0|NvXpbQSN~|Q&<xomlhI*p5Ks+h7fs5I&gg&T;qy^N9p0<qSGDg@%aB2ZFaVkb3qK~ACW|=1=7ES`npdmNa2Am(a0iD28~7Iv57HHyyDSD$3IFwE>;eD{4UIm3HwJnPbe$zQ<@Dp8%2{*JSV6`cG;<(<Cm12UOno*M6Obks1&cwvR<yI*#iV1=Z(u!b50Q^)gtxq7<&!t>_CB5%QTE5ck-vwiYEC?QH!k=#r$0PeJG=ha6SK2AV7Nv@hSZTXf5~aJ+R|&e1Fw>E1)Zurkte&BFzl*TD9u5c^E1Hrsev0{qD~5*g%A<$3e(t9B8{4%eecH^{=4bzCHkp#dRo#-N6cIVx{lROxM~c8X30`Zi-R0!4EgWW1JLk+;8%w)IiU{WZ2w#NgyUE>lt23T_+Pj?>xK0v2PBb<fYeM2K@fA5r;!X*>4lmDJ`Pkx!HU%NB1ln4<tYm`4s+6nt-q*Mh9YFx?7m3E5!kcHy!`ocL}CJ&WgGLy%Io)4cXN*5wAMG>hum7C)I-KvjU{Xlfa#iXciKyKv<yKcA7oCUXggFQdc+k9c8q}dwe>#IV1)TZ)Y^o2K;VbxxF;D8#n$ls9XTv>V)07O5{%1k&=*}9fOP+DDV+M=E-;U06@1<a$i;-UO*|gJaS%)%931r3x|>63zI2IisDPrbdw;T>5dmgO&yXJ|xsWJ3`wJ`eN^Sr|B2tB-NjMl?BOcS%=p`_lC_XU^ptwhor$GWG{#OV78@v&>Y0mR~M2&r!v{k>fi2p)F`6b^080zxCIc~;2eOQH{G7(^R_K^`17?<0CqW6<DH<S-SNg;FJyHUYhX!^%nwH5&wRC08QygX|B?trJfs2kB}R%xT>{V`z^N#GUu3Rp5U{d*IY5;io4-lp{3Ixar>2rnJzKXp4!!InzVT@KWPSlGb*c`IGFkh^KYex&P={7(^@7NPR${KgsW_iIJ7Ph+3wGtC_(Mjpk9&uQb+-zgJc@<e)vD;EOh_haFb!mZ_QH$35hRdFEc1E@;>MXe<gN{*_pfAI$-d!|9q`#~y_-C~_RsoHs$gY*t{ELea*NXGV#!V*^$o1{%5v3t<F?PzCHGUAk9vL5#|yJwK;%mA4Q+*A=2y0^KGV%WMgNIP$z`=O*3;5eoRpD-h3$mrQMD@XIIcoh0h*b!X<#*?z^j7ZGy8UU{|?8J6^n~;}iDDI@V1m6)8kx`&L%CZz(A@KavgkjpJN%rXSJ`iwVvikXVV9Uf7QFQMl8ZCdN1IUa2{N@m_)NcDSBp{z`DRPMWutiEM+SMP#^M5+W%_|=3mOT>}ngrUhoh*If%*dlaKcbxZcYJ{87O!FU%mPo=OK=Q%hi_+qMN=>X33{tEIbY)Sq&0+1x@rFf$?N$yP$Cg6ECQK2Y{E$jj<;|#2PEXgGO#S1i+MAi_}Wz`Pg+34K7kl-{mBJ~t^@+ji`+ue;&Zp-E}c9Ov<ADMC+0|Am`dU99eH;rnf_2vZ)Fe?R8!0w16}CwQ&U3^Ok<jmQjELPCMSefxJn0+1Nfi>ipG~GQyYLFpcuA<8e?^5vtX`LIzxulmV?yM3rfy^4=hNjk%>3UQkJ2&lG!ijsZD{xUyqcW;Omi*53LO3a3{Ie5A`aIML#^{L$`PIQ0ov(C2s)utC!GSYL#}MTq}DM{mFmQ5H?qwACh=!%%wD5d$H7qQD_K;ZM>~P@kBnh@x$WW2LHdspWrZ&ANl8T!L<s>HqyZHBc)x2!)P%H+43O4O<?GHd}?t7FD{WF{@Su8$>5hNuE~mo#Wu*aVVYm;Q&uP3@IHpFIAozawW6~qANU86#A^j{-0Kd*!a7TT1x<kHcU2jOS?B!t%Hwa=6s2>w%RWZvz1BJ)@Gc{sL`bK;|E72nc9%aI@Bm9WU5wGF>jQMH!G(cYj`&ip$Ip=KFN-j3Zwhr9wG>zb94-Xf8-X-O&~ApP4Jg<xhu1Q0fgGs8VHx(uh2{zU2lZR|R;UvH#sB0Grh_w8L=&#eQ*)~5@|g%Fmsa-9$nTv9>3Z87;EPAW)dmDP10w@610WJFH6EF3$B=XRoG>yw1s)xoptT`2HmILe@in|Vr{JnS<YLHrNmgZ9<w75_JR}KeT&VJR%U6BqMi1R@8i~iF`s<cHhANd}wDxlPbb7rYwURo$q<ig29m-i@jW%BP-|a=;zg}~Gm9tKIMQCA+vqmpPqE8y%e)UQ(bjnB_M*H%j(C4fXE2Y=!@v<;!cqkNZ)@mMynIecaO80UIMWOs;Q{g=DT?2#ZVkp?{-7u8)FmA}iwR2RZ=ad$9DWtc;!cVZ7DU6h)BB*(oavNt^ROI<?HKC*NZU-ZTl{`G!^_ac`cGPcZCty&axOV~~oYqy&O8r%#q_ID)6JZRe1?d%e1|krMZdnviH)H|~4K$i>LxW75Y;Nf-Ei0X+RVgRohi)~s^yR8YQ!D8{EFh~J&?uj=KRkUSolfNWX!1oOQIjGO6kWRiYtw!UqU6)diQH^2uPBr6->|xi7K%fBdh==d7tloHX>C3fosL#X<=x!R2AF$28u4Z*jLZd76QB=-N)(O9x+j+p7P%h`v*^GE7Zd{V@OJ<N=Es&!-`1`X_^Ydu)(Lv12nX_IBTF_j!(>xY(bMDM>oI{T6bM8v6=|0exq$AYU@#_nDn$tcri4#L=0#ZmLWeJLE`julE|IuH>F`A~V0gJC;*$?*KFse&$LqVHJc_j$Rk#X{5jQt!Gir`egc8CLj2-|L(sV{^nMNN|6t}$zhl{UTpEIQPyKykr3(DvC&(fy&?EjA)UHawHD?cNQP^t{QNSh4(k)cBlb2`w7OGa4ArCf@K<ADW)FpB~rk%$K(krB9wj*bh9)>QZ9<I!=skT8lTia_BYLIHvhffxvuV7GZOM_oV(Ky#*|sH}RuOj9hLMZ>=EC^ubzz1y5$7P(#GV4ZP!T6Vt5;yBE|YP=LbFDYSO5Y%A;g-Ug=$AjJb8fCpoDaeJWfUs~6>4b^;DA()wYP%h#nEYPMLZeBMH2RT-hNWcVHT{wimS&v~LSj<r&qeqUzJC)sP&geOcjL<XB-O1xHt2jGQ-4g63Obn!GB?BS@l0HIZ@*rB5EZhH3<0HhK@}<w>552lb0wRI2lgj5G8vIb#3Fc2)8&nfjCYQ5_gQY;Z^%Bd`#$S{Iv`N<WX)7(%4obF7q%pWd*Lay<#sIgO+X+@ViICmRk=K6mNo9YKc^XU7>7wCDzmcrRYqBkKN$_WZiXK?;{!=3TxUVUP)SHw9ug8B%~enqoW#3~{~Bi8xXWp-KNnQ6sU+0Q(9N$4Vvyu|pLAyReU~RxNF$Lht}mnur(r6LvBq3u9uBK6h}i-Qu9X2}L30&TmWSnGvFN2MrVGYAfk8)Ap-07smBEdirlsY18IvwtsHmVS3pW%Badq7X=2&8pM$aPg3)jM?YO8rXF3(cs744LM**RhTKz5%ArL8h}MNI08t3H}E>I_xqVlj2AP6^I<0m3C!K&UK0fR8gyS{=%<y&lC-{tf?LfY22X+5&|3wo_S}DY~h=nW{8!es69!yf&P_S)T^}IvPy?EG!rMH($@MwIyxxqVs(d!ZJ5Ra%IUxWZt3{&U~E7<9H9$6KB-l91eC2#84g>Omm32n66FvG+xfgb!h`6_H^$oV@w0PO>-R064!3#y^iRQ(AzUz)XPHpgu$}V(+TBU>fTev`@Uo3T|R`M+&FQJ@-3H_bjxXFNeR0@w-!f6M#Y`UR4PlHe4*RIbS(#AyPhQEN|%)VAW)@Lr&NBKONM-Ea%p?Mx3p!&!R6OCAJRvsa}|8~R;cg9n4@?~o)2M@N5UxWl>L)3A?8K<r}boX_B#k=+x)+%5(T<gti(#aKt0`ON3QsTXZY&K8IOl6l=e~GFuwb{;0Y`qdvt~|I;1bY>i!~q5=N{3)iT-%=SK_U%ch<9-}?hu%ML$M)ddJ-iaXRn^dWte)wlgeg^_9*sW*t9k-D_v#FC=}y@1%8LnHH^rDU;Kz^9<%SR78H7)*N|ucPGXPa%hvmlNXP$?xz`sf{)2fniF8GA|k*zQz<KIGMV`tdV~0ua7|-ebSzk<8@v3DLi35@2gFYu=y=_BqGu!Z_dq7iX_H^sV3)iRkkXs7!6Crqd*-Bp7Wo%F=;fLVYE=tBuN&HF4&4o(w@{cTE=&)({610Ou9ysS@h}n);~r`Gwsw#6~~(T!2!a-1J@fHm86nfaZY-vKWOS0Kx;y8{%=-LY^{YZ9<8-mEmUT-)*vM4!x$?ZB0xO!`@P`cU8qYnO!AxGtHHHF16~!RtZ4nK4$immUFs3(wLL<!cZa;?`drlDotxWPkg^=8NyAh~02GLJLm(KW;SBT0-BCp~jH*#Z1wRSY@1Z$75tLwq4X!CEjP?EEpHC%avGn+kH-1K!bE1__&C^_N0V?~Whva=43%rKmh`E|Ze;O8UQCU&%QGVxX=;vQkU<LlirBkm+w$UM4T3On9*?0K=irWg|$5Xc+^5j}w(sz&#^RkqFO0l)Zz8pq~2x-gsv_e=R&uJ~CLR9D+9S{%ya8(>fjSmRQ>L9D~GGfN-YFX*^b@pF9V+EqA<iMg&nAhpBW_p^Q@GKe`v{Mc+2M$Q2Nc42Po;XgRj4fHq*gxL@p-ua<fgybtaUggn_D&p6*+BJFF|-k0CSk{pVFVcIte3l3gC7lo7ZxzWe;Vhb&;5d=oB(n+_p{kt&(xSX9u{9%P;|z>kWo<FNF)8!{_>n$keo{rgyWr*9z-<X2OZIuV|wZqm=1siRv_0PcR>|f%oa(G?k2<S$vU!|l{y}tESV~#FM67^>7zr<_hy_<$rI_w#A>*o=BTj18J(40C$q>tATW@408+YK_(v{k<~Smi=!QhfHb$e&gP}(l-s3K^%wzFzMVx-vut+0Li!hfYdKkGoB3*9lklcy$Mc@C2s`)X*UbzuNNG+UDPIjY@Dq0l=gP~1nZwk|0B*n+jIvm4S8Y}|O3NvY}jH)0JQM9_&NK;kTXj5q_%#kot1nQqhxEWWmBSpyYyVV>k&W#xQF|=c#cl7a4{>VKTpMz2LZ!yx`(FlV`zGo{biH2$<3e6UaMWm@j6k0;Ul&c`2D(DgqC!$CXJ$h)-!$cZsCYXTI5u{OH62>yIp-z0?9O@_vX%LAng+c3Lbh0<wb`@I=n?f~)Vx$vmtR!EgCz%@+@J}X*B$x)>(gk^*##2I9QA|Z(fZTf#vC#OukO&J9B&du~t6HYYvIqb&3-4W6TnG{ox)Nc5lEJNje1tDj*r&Tg?rkhHu|(u%P`S6^b6chXHawI-?gNF!Yf`M#z)vY{EI>zxhYO-2f$!4$bUM*-MmYhmu>voG0yF>t)7?SZMuDpyfCE3#;-m>^1zf;Ca=-(#0t0|D5%Zk`7#Rt`0M`;41qqX)RRdI@MLGgz(7s|lShXE^0K|iB63E$+#wyr0<A{PwAo$n~EMUURmZ;q!sGxCF+6FojnIgAaW<<|Ne9E4{f+T7P>M|mtLLX*#g)1UPP^hFtJX8x&Wxb#R1;1tm0-_=xV#Q(7QgpD^g90g+1C>{$7ETGFzkSzFzYi!TLQ~qO6I!nhiZ0<L-6@1I#&}7LP=_X3dqMAyvwofaFhiqJ?feMoeEZhn!NY`-&goP_O5t^5btx|y?frVq`f$>Fxs`TGSRtKHWAr<(mo6c-UayoiMk!;ws(ZXHXkqmF7EVa(eCQaC;nJVdX}>~`^j+4Me>rqXA%t{Z9RIUcJLCIRuR3GXYAc=e;Z-kKH!$qPxay}~?iYMJXN|L3Ijz5})7l9i&T1vC(5>wVMx;(Fy=sQy&}@-_i4edN0Sz$bl4%b7oMObGsfF*Tsz%!Y>1)lkI69W>C@%HCzabAZHRhPnpnrK<tx4!~I!sZwVS1B;lh&XGeS<628;?76_XRh`;W2qWn-PUw8b(Rz(!Ho#>pKNkrrpsjDL(}n%1KHANau4q-0759_QhbK`;v+K+_p%-D$TRQ6X|qX$%3>FzOQ4!9W}bviA1KBxU?+GZeuhUbV1@)hIv^7=5Yz5tme$S)HW{2Bx!sZAS_W9=0Td#;6JxCaVR^wC1`L$jDbY=#2BBCS|=8U6w}^^%D`CWe5`pe3<FtbFit|Ijm!d@vT-JvyBVkB!i9>8c5jA`&OlX&0A*D6t`5N<<uY?LI-9UXCO>-;?#Cs|vMkF=6RZfYHEEseI*!{nG^Q*LVI()iaSP|-ot7>I>T;^Y#DfSG6ec7<P*i9N6id1!JT=Q_+00k2bErhPsVN!&2mn9>vp@hC91%za@@O~~N}?>!G(S|r2@?tsCB#T27>IZXq8Ub@QAUvgAOL}k0001tmY33_XVK-pPT_(@1WMU&#gdwddry=R0ka^{$-$nRLReaof~0MxM}1VS{KT-%RGoUy@L99}y8Saghsn$vz1fU<@X_A450DM%_2oMRYLCGix6De-g7cTJ@k~Zjbxs@yJXiF;B&4HjGVL_VfPhVz+N8ogiaBdr!HfxANW4}%<n~D9s!dkc1VVU;Cx1&?L_E|v@p=}o|7K^mosC2sMDLNs_+-2He<gur9-V?s;656zXi;hWVK<FDS0nY~a3?SLsK0mN6VMdCTV8iP1%YlsKx+c>&z#ZPud|2#o6vNUtsl960tg1bwZ^MUd;_B~P)vFC5-m(g0mfdCrU(s5ZrX)HB@*#<FZLAFUG4^Z|K%iwT-#=0n?;gMZ4E#wJ&McD*rhX=M%ncp@1!kFmd?aToBvU#4@4@`EM|_vaBV~C^~Iiy&u&$4<Gd%v6UXhyRcxs8Lt*=8-Y&3>nhI_>3{E+iJeJu!D>^nlBc!pPB}Pc;@Jyn4-@@dnbeG|01tsFOeg?IDFGy_|u-7RoEBbwpLC(po#oQ1GHIe3EdH@T+0bxrceLYX{niB}5kr=6!veiGOhXzTr(n;z0R=8ZwUh$p<%K*m~T)aFN_jpbUOqm$s_PKaQO2DS>FMXJ_vW3kR=CycvrlGFBs$|MJ?P5L29tf0J49||TASQ~E+j76~d__ZI$w8CqXnzVMz4(`Alcrn;Sc#0HF=sZufAS9K2G5&EE2|2kuue}sDUR=mSlk#=kVD5U-uG%U!W0TN8y4Q;b`7M8{dk6gut5e}MFbC;(PI&x=7P+As4Dg1_%?cYV^$F9Nuu2kIOcqQtj>De@dhk2&oU*zWj2{YHCSt-_@3vR@3|G^u)1dxp9j!NnZ^=U&>sLWRn!O=ogja>OD6zv@LmC%A{4Tl?1AG};zoNqn?qW1pAuwAVp)OEm8I}jDc;hy%9$7jYpA2)kX!}>C9?x@2TFY<+KRy(2xuXJ+kCe;Sh~x*cYc_;S<IgWzbXZJvr2yT6d@%-GQ6dn*zAYooPTg)^nL4=%j?_L?WW1<_qiq+UVmH9*+io*x%OAe?)^mu|4tfS%49N}*inHN+Cik`vgceyF4lmV)YJb=R5W*cK?r76vL!6h{|p8M-E@cw8IIh^TU(}F38ty)jlMU)3bSF2D{vu(Zchww#lSws_~@=nuY<$WohK7K^0&}hRzfYVS16P@{F@+?dY{!851cro0D#vQecxdKNPR$aXZ|!D+_r1eQ@kcGLOoK>!vejfN+A0WfP(ssmc_>r+3PM02lEOWhqkw&_>`Dl>_DKog+&&pUp}isGH8<fkBudl?!sjOHmZ~WvO^!H9Bamirha%+)%)j7Jg>Ce=zZO(gTEb0Pshx|9WyMFkrYG#O7ayg^!<@60(oGxD{?&LbE=p?bK^i0c!rh_oK{6BARanFc7l)S<0~AZ-V$+?7_Myp9i+^uf(;#$_DDsd1MWW^Q*5~<f?`ic4Fe4gK=>TyG6^a^BXjL1Miaj81PV@+&t?}K^DFAGrSo=#P0R%Nj1S~9l$T_D^yWzh-AwSf;=zjJ@L_;xcEkOv>TL{@yItKNcb^BbWlndAo&J!$1v)8utUT%z=@Q;NLspxW!R5eb9hQ&Iid!$aAb=^X*4T?J-F|*5T`3pcPdM+6H>+F_fWV=*BF1ES0_0?)*t0ett!1TtgmcykgA*6b^-C6Yqh){_4UdICL~RZV-=(?YJc7w2B=O7{0iG-y5%g2As5*?^jjvV={aZBVhYgf@qbna<fF@r8XrKM7=GibFf_Fjtk^K-=@-P1RoOPM6^o_b+)*k0jj70+MePJ%En(P;z{_q*w*}^5s#X*+)-?(_{GoznUidPjU8HPP^ST*Vl`24$!FT>Ct4l=-NLJaG0z=q|^-RMurRvA6Q3yWl48vH=$b*3Bo-x+C%%FED0AwFV5EJzZRy*Z^(A3~d~mC?g@?fHZBO6mgMH5JEgQI~4JVd{aP6bJDdR-ardN?`FVHzw%XjbcEovW$>lBLdy~=b*ahMsR#|pbhmqC{TY$yDi=`gg^*ZTJRHCV-J>CBc+buBtl3`4pg`SOM;PGSObCaaAc<(-c8eB{y=`K)mq!NGPKN-)(yY`Y<6jmYSuC0)E0g8&s{(@y_CPy>^idEX40fUh3($Do2T7ffmO>%<$yv)ThwsvWIh*6y5%vGab4Pp3<*aTgC4X%PdShhD2y}-HF8paFkbrdY+@w!yNr`d<VR7kmXlOciF1;%0Sz0u`<%$`{M4aOjBn<7UhXJS2!Mbvc92~vQM(EVq@<)r0geyUJkU{)7CtmIKbKN|RkDj>n?k~j#W=RlrUBRP$cmHFM>HEkc9WJJL6f~`og*yoSHn=KJ||w38M9(LN$z!xS!KJ)Ih03>lH-@EU9e~cLgRsHyu0bGYo2br8;!C}dZ{QC=zyz`M!&OXXZG(-kw22z-Hh0_G-JoafJ&EJbma9uf$}cp4qda6G@-V4@Bt<3UNIv6VL0ITX1&_kFHamq;p>}L7{~C<IiCIQ(il2nCdZ2)Xg_EVb-YP=cVGD-Y+}2q@WW82MaFQn8lEj#ZLtOV;8A)o8%#<j`b|hv8NNFNId@(_Q<htdSfF<x6!6%4e02*6{7oc~B#P*cR}3ue(I0rUrI=WjLt)-}K*4rb;~*w#vlFfaYsVg^`8AaJ>q+jT3|oNW`p6+%bnZGvzCoeauRh`FW85_9=PNZINKnN>90Fs>6SDi_Wjav0Sr@?IPLP6-5xWJy);8ED6#3G57k0y&jGIfiZE$i3CDTBx+Z)nXd7AruM3{vqG3vlj`0^T%@uk2JNxgA&tHQ_Xa1uFZeR|Ruj4nk)@u6YOW7xK{#Mi)WY{o`H;XxLga)yy)8_eMlpPMP=b3d|&sP0yJ5RwElH(s2{e}{b?b@`x)iXx2pUMsEL5Dj6`t8g;efjxlZG4%I~dT=e93tr)6omHI6>tIs$M-c|%L>?j9H$}*idQU_8bo-a^p#xZ+%@vXtB|uqDi8medjOj=!h4~N(JjeK8R9Y&W4~Bee9K@ILTU}dx%hzAw^#u&-MvS<QA^~DXB#?oVy()S$vgDofXuOWrT~4a~Qw-8ar@a`I1E8GayxWvvlV@E5UMC<E+GuQ2iFM4fk!eBqE-^nVDq|vwj1z;)!QJOXXn=|kZEEac{@=;Q5LugRTzYsTi=+BRct}H4HHb;zNx#_Gc<m4Sz!np6!s8ZQQIMPKi5wL6VZ)y6lo(&qKfd|JcIz|hrVbM%d?)ewHeNw&a5(zA?CBGBg&U2zy|yJZ?NtkqK}%1rs8c|6@rHedOsm8d>-O8?y-ODFtG<fenih{bRN-6#j(8W_NqS%%$m>(w21rp02PE1Ln$G+QF<OJ^8rrk;?G#_A)<(o*HWIk!>sNScMgRkpl{ga6%S8gT3T4NbFST*cY;Y+)<}aa4dPl--yNPB!t0HDcgrnf(f?tpJPNtnYx-GXpvQnCs8(h+_Kw8v@RwAz@tV2_;4W93PO&Go+BWZefR*oTo5cs^NJUSmzqG_mu3skxU!X2rljDf#rE16Mcz=!^~ua4_M!dl2D$?vPVSSPuVt64-^F48x*)s<huaRec@tqmGkMqgvrH}w@+Q*hM!!?&}@h(DqlR+uGoObHW(_+i2%$akJ?T&F9u*J&y=-0m|U)LgLO;Dh=r`eM^TUr6TfKbNBiJo^Ybw{uywkgWZFW#8m_>l|F77KCbms^pqxD^z<Q6p`Kx?rip`XWNOWI~v5cZq_1ntpx|vRK#ooGYhb!b>S=)V2+sfnGwTT9-d@i9n=V`D)X)UApl%%p%WF<@+F-R#4PY;02&9FVho}KpRRFHCo>qA5NR7|bNY_Or`daUs0g;WjXNl4M+lgbwJ}}(Xlc*NkP(ynv!ezs?*P#|g;8^jjR(k?&OotyA%(oupC)-HbvK!jk@U~JGY)nZp~S*)FPb$rga)vwQ8woS2wz)%V9lM^39Q?B_aL4?G*`V75?HTq4y=0uHW#ditEXck?)-ZO1j?kGJ@jY+PDW;BahepP371AOqo1*XRWV%pHb}$|+D6L*Zk3GrgR;th%JdeU+4E<lt>waFgY~CDOt_ny9hs0OFl8bFdP6@H0sp2$Qfp;n{l|<RGpP>iyUu`jp1Q$+SuVH8^*#K0ws(a#SdL6P*sTUQP{4O}X!eTGeJ`07PZ}DJt;ts}w(vL7I>+szqEpl0E;lwHYCCfg-r{nR4#d3BDxZb?M!%eq^90y<_w*PrzYVuvHSQS^^0p(O>vS^CuoPQ@=f|8}p}y$;Nc-wGwjyObMGyPZvdwi{2%R55GMF4lM)VE9KJFa6-0R28)bMW%SoTkD%~d$t?-E?M>WLEZubDN$ow&qRm+&=*UfQq=x$LyJW0*8Dor?{OJYeLKJsC(4YaBPXkx3ZaXX&e1Uhs4{fZ)8ddU8*WZ%Kqkv<EogIox@e^Au^no3e@mtMf(AXt^O~k~%1^;H>J!(72?AQh-y|ROBcU#fP}vCu_=%%ah#f)hn6@zEf<C+KnV+Pn6Nx*qa|dZIEjMU8kibl$iO%g^XHdmXp`d&DeBc?KNLG1MRcn{(F85h1lJMhwX>Wgn~4ZPqqbepobSkKwmB|XN8JAYq0R(KF!4;sxY#4o>dbCG{M|W9~QZ;l25yJY(nVGp|k=>Y6aG)#ztf8r}aUNcn3A4BR289(S@v0s>sLr$u5E-wNNEzscBH3__$8xKl+8z3S{5uHXdF=qcm=T`eqDu+-@4B-LZ^wht_G`gD-4k>m)Q*;Kk)>DtY3GxbA<zIh(~$pTnSVZgD{wUk<oS3sGkRYbs<ml-taPMgZUmMG>mRxap_{qF%U*B`njIdPoMjHAm=>=t!S@wo)fSDX<|ZA))5lK>znCd^<b{OPVp|o8_x0agx?)hcysoXpNN;dX1hri!~8`1)kCjjx59TtbdY$v_ts|bif9d3O5tELMtRXN1Tl?Ck)vZGUWdEN*^9g3r{F`O+E1}+wws)DTE_XRR2F09{*%Oz9vzq1o`u%u*OI85s=K$c(-U|k8Ua(-i^sG1fGGWV3s!&nAJ>ag{fmWZ#lu7-@q^Y0Ge1;vT)2M@MCUgkN^=zZlN%X4#s>CJLd9-&Ypn3!1=m;Q78+eNx(+UvW_B`S7eGUt-l$^UomzY)Ng?C#O<g(c#&c+(~_0yx|w9H$ca8BJL0H_*cRA8?QLq%M&h3)WAP0aa-wn%^`qOsI(o5-&}!YA+%PKO-8BbtH&b@24=Piaj?rXuK#iK9jL0NohXV+<D3rxqc%1Nr83}zZ?KSbSn$pIrbh4orpGR;D!Iglm(le%Dh4}rlMjtuIRuZZpM)lqkgSfb$bt;r{1JX6`&>sJ1gu(80C}>dL8tO`aum-6egz--JiTE!Z1ufj~$oA6R;bR>X5$jWut`AYh{rJUdlgyT<AvY@|%#nv98?gC7EI7vEwD5cjK_kCjo%sbZe@`P--HyJdeqD7sou+?V5D*Ku-n!HozM(^4HX*jaL4^9&XYzuHGTopFW}nMtl03u!=*zhE5_B!>gYaP9C!gow5(xymV^*q>1e(}jyj5tti2XIHKCd-FE7ejP>6C?Ol}%}X2kzVC&fa<$m@QLs-pKKd=9#GLvZgsBThPm;`?H^Teib30%mCjxpxg83++}R&&@LwQb%JD=l@b$pgas=;KCmPqU8JclRwj3Hwr#Oe^`7-)J2Nb$ij&LP0efYoMMP;qvMz~OG=hCiIqXZH28av4=MWy)A3p(l5%v2i{gL;Sdq)s5V(Rr{P39~g5b5I(NO~m+s2tA?f9f6@Q^mJ*dOeCoQ`0yL4~qE#W-?s1)B;Tk>B>;?4e>faZzpOoqrSz_f&w@^1F{O+M1H3Fbiu+vT4gk>Yw{I42G9;73p6Xk2^n@Tc`85*a}lm08m9t?4@~FBqivePnp|Ku`OlqxCl9K(AQx}ff@LmEVT&lQRD%i4ns7zFmy=ljXas0X8x`ZFl0`%={Vse3{k@W1oYEGF(t|Cpv)`#$C~8`5<d~9h^dKGGbBvaB^$)1)oy<OCxt&Hp{{xGA%)KnY=R;$9^ZA={4DgM*AmG<xo<>jlY`L&`%Xn>JpkOnuBpEC-dMey{FF^jrPaP8gs{TWOD@TIs=MRl*v#9rY6J`pk9eIpb&N{6%cBdkVsz4dEZz+tJ)rpr>st=L3o~)^Gh#GUyt!}1mnAF<(-!<C^BSX?Xe`P=BuoI*9+b#)^Y=G~6BsI7#uyZE}g$QdMo|kpC6DFJtTl!*_;p<cj(4!wx_&hMJFT?zrFj*AR^z)UP*Nc!PTA6SroD~vlrBUws`PL{Hx%#6Hwqd0b>=QG|<XtCQrDP%p71e&Iv|&5NM-bp3!<idzhc&87HWcpa^+iSqBZu*c7^7fbyu$~`kvGov+(yRH71jpYc)-t7x4wF;{Q(_#$Qj0;cQM7lD<~uj#d3`#Bl9Pp=L&eLJbT2eiP736BlpUeq0xNj9uo~6MFM8QyqGUplu_>~rdXWDGvH3J82bp?#6<UvQSi30xI76nsyZejk*yMv8N~zLvu9huDpSpbsJ5aSw%UqATpaX)sc>KS!xKpMZXQtIK?y5`a_~tz&XL9`Nl6Ej5^_SgK^P$%9L}gz$Q`k)C1sopZzOLnMEZLaJ_9a|Yw4g<;4oCbRb{Utk1zKXH^xdxS|mO3MD%AyGNBr%lKMc;Y{VLZv*fulzTtn7kt&y2_?dO;Dlju}<jH^Abw1&Mt_Z7qx3N^Sg;SaYax9rBO|`D0DF?Zb(6qJ9^oP~!5?yPN^`C?sF$&j~IZL0dY2-;WZj3#IPFmPz0=)p3h%^r4SRVd?$yKlZNVyX_P=aRvrMl2~MG#BR$_PGM$oh5+W#f8f3Eep`AFZ+PxyyOoxST$6PRegZ2vyqhNm0Hnrgq#@f~|~94*M2d(Um7%d2l2RSGpDcL*c<zLe9vZvAZ!dDN<Ye#6NlP32{RD)thb?KesHL2OImmH;S)$Bgk2xi-KacpiMH_aqiC?Hb4}oT^vs81N!zifgfI)0iFqkGHyX(?=eT}K!f~mY1Kd9(2aVjRjQ;pgy?T!(~0|@+YfoCF3A~eyZDOm#jNW$AV5?~1-w$BSnNzJN>%;^M4MuX*<)L&Dx7j_qT&!c=z_Q{-kc}$!Y#qNkaND<i#*}2TiLAFTQ<}JTvwl`2`#%Fa%UkbNguSHpTHm#Ng{O1!$@S0^V+sVnxG7_UnK-GUl2s~*h0B!of63C$xUteIe}-?Tb;&u3g&#};)VXKQwO|^2G?|iQ1JK5dZXo4`*~9@8+|Ey)U3l#_LD~bvjYYtmg-NP_vpzWv2NC0@T@D$cg*-I;fIYW5ZqzvUNM~}M;if?_m+P6konYuYHwqMAe=b}w=MF%gN*36cHmtWR(5Uc&#B~D(2(UmIrQKdP%$6vK+O=bSYn75YL>7fe#d7C^W!x#-UhryE|Fi8|1Vd(Z4|oVJkH`i{v(TWp@R^L8&!8|rdM#tUJY@k52V)1!mCjc;X-=_oMWxK6;(129~o>Yz@0WR{j0@el$bnKHZbWXYY=AsqrwU4jg$?XwvN5P+UST6RX{}6Q4@m8ZLiy9wGpVFg#B_|-az>Zf1(P{ALXvs-)*3aXV^q`&Ti}9<e1kOP{BGV@1K}3p77ZSI#Lk*J<&F%c<(OV@D{p;hooPT^q8Q40!yHqUvPU}Eq`YZfahSbvRW^D^;42}J0*GQ1OFE|#BeKqh!|`IO*ynln3CJY$F6#6Cd_kTn{R+y(IP8w>m&^Cfg<SpBy21rorP6vch5)0^Yz~WcH+m*vu+4oib2LI?n=cumu|MN3M(x4rAn&iXAI~gd`Z4JI!_c9tJ=5mftG2#FEkG7kRXPxpq3&)K#^Yf_2!@=H;ADKa%@e+dxDA{iE)UWOd<H8-u$PpWHb7x^hRW~dw1wcL=^PGeKjj7=->jpwLyi!l<97O9>m9?-KtTDaF6G?Hs40rjZ4_b?F4b(PfIvKJYEFR%x^KJVrCd&SnAYoI70w8u2qLWptQrl4n&#2>7_@h=&IM7u<PX;aOf5d-^`r8Ujj;aF)8j1sGp%otZc0OcK4Xp!D|^h;g$Da0Xhd`KU2GJcVF9n2x7lT#+IIGZVwc^>H{{xjUSSH?8IMs3J%mPeZ{0oI&h|;gYM8*aV#Gb4PZa3t+|y-q-W4$0!=^)1FC&(10`+~@-1XIU3k*iGX=T|(@`L9&i~J)#@;ip)2@$x5J94in8;anoKbO}-Q_zs6{aV#mT;4OZ7H)^B6xI=5IgpDxNZ4x`?MsAGwIfOgz6O%N`+E+`Dz|}bG+wj0kl65rdD#)@$i%UW86!oFZVpn>r<_th|pj4_!0L21g9w{^)PW!OS!@sYG3W#hd9Cldq0R|qIyrDAx!KZk^V7{N}zK8tG!`2zuP_p2QV;1IQnR>UIXwl=VKA$Ish*A-*sZ-s$<GZZCaOwrdrP%aT}(%-$!fJX*<0WbSk47`2s|KGGb2(F%Zo3e4LM-V12J(i;h3es)V=}(!)X#Hsm1t6vX_#0c(K@O$D%`q!&54d^gxR$ZV?fC!_}Jj6^3pX{ztU=Xmp0TKK9D5>~4X@R3_JP6E1H!z32xOimLhEcjFl*P1{~`%VUy)2!J@ZtWo+xap(<-K>0=PH_Yl%3e7GtN&_%RTc(4>M1;`*An(vTMXe5`)<gMmveV;%Q^cWu#LfH0;#rVPxF^DD}f&a`~4_G4PGj^p+hXG&U+)L7C#O3%qLv%glD>&?IfF8gf^Rb9J}d|WnK90s)1cZ9k0=$5Em8{G_E4J*XV?CQQ5=_@9->$gCCWal$3Rh^jD^@b>L4okRP!0EK?(R(r%&-#%xRRI_P8WzIMh_Bvdq!l8M2+=xuB22%%Gd1uNf_a-`hQYpgGpSS`c;b`2t8BGf`qj{M*9Ge6O0B}4uijO|5PIHV)fFg0Wob9rlMm#l6sQVVC)(+-~tLJwkwUHm<HXTh?_*73L|SPy4mh;Q$ne(9A)!6ZkiSLDfPv9ig#H-c-_sz|`7!iIy8ml>GF3b{zGTT_Fz>(9_T_iR*Ko=|fLD}-L4X9$i%yoJzb9xf_b81x187lWw;%nXrJYmQPze3NufJjhLXhj>Z7VUt$A(RIzp?OLqjYSQgeONbv3BceNU`4ne<!MB=LQ7?Hko6iT7d{{uUhSvr-<;+YMLHTaO)_G{fYDMgWF<O^YE3hC^uE|O&{N+RjleIK(;Mmon2zy<<hE&`~mEnyyaUUR+Ds_i3_=zF~d#fCTTsFLY(__Y9Ixzt_O+j66`K{HZjIPlW4x-kQse+E0bKB7g7zqPvK93puo=k%?#1BxY%7~^X!i-sLFkYXZOqGX9hJ;;78P?b7fH{c!p7O>&x55wbV$pCLVhs-+b_!{+b~3<)#J8u}Q6cGMWY`i&nQz5)YjY8W=;)D<<NQSyhQ2vx?k_A9LoKpGr+1;y(y4ra*jlxx6r8%~)*-c9MQ#YnB<qdc&pE`E%y_0iO)UOfu*$tjh7CtJ8gC;^k7-Csx*<d$XFMR)Uv0N+S8zQcqiGfQbp$$%IC0B-LMV(*_xL5vvvc1V?E!+IXxalcm3o$vCL*j(98Mbnh6N+LA!#TL7>K%pggB@{jMxjWJ%T?~G<ztpOBEI5&n-lxE%pf6YRFCr!%z*m#%-$}JaC0ERD&3VwYi77o)3Rwy1+c)aXg4H61f-#W4kcoumZwnVj`s48=#Gt3y{_!@U7Ayl-;3D$d3j<p)NW7VadNio9*}<-7tBv&<arE_;N}R{|LBL_G+hRz+=2cdEKC)-6W<9Z7L4>DD)WUQf+b|LNkPhcGPh;eb$>W$}1Rryew=WGkNAp@viw18!3E4uKZd%M_;SvuFcf2RE^PdrVseL@T?_tMkEo+(ql9sE+|vV37+0Dzj-r3u)(cNY)1^*jy6UgZpUY-4>c~L?J29OrBI|lB-x%A1P+kR^is~@CK7ZsvGM4wFB$I=FnClYf=+HEXyJP#Ba}&X`C~*^`Y+r)ED03(4N%iiMCiX%8r1g=xj=^-r0eL1IG9?hY^-Oz<q<z)TS;&Hil@92fw#CsqOi%GaWN@}cOcLLNN@#M7@rA;NIkA)+n_app>sD&JFEoQ5xhz$(iu13Tl>wo@%HRI8@eA%AY+sobNU6p;V@Cr2Xztbv8bQ8iR$IOBUH5ZN$ZZ)<_*_%42QYHY9oBNl1c}t{d;1=^-&%R*Ing#2%fYMFw@rb#?%RV6!lN(nFi1KqA;_oGIQ&Rb|lma_yx3Li99IaubyvP5g=q|H%QO!0nICvNT!CVEBd)`{HnL+y)v=j3dg*j30oi@?ShC%qtR=xd)<J0FI?RA`7ZA!4PvlyI+~EuYS`l%N<zBL$%A5d(Fe}F9tVp1^)Vyicn<5ZHSM|yAEB;BkvmH;0HfhX$3N(hNPg_A(*d5=Y^$-tUi5XR13RAN|F+wI1U7@DW<DP(R0>?#78&gi4`fQ8L&9ya$o-B9<EsZkByD|=bjMOO2vIa{8$vyV<^E_H10@BS0PG@dElk8($qgPPsspxO%UPS@p<ia1Ex~&Kq?!`qtB0}}nqy_a+_Ffm>q3HXojm=mOdznBfYAWBCk#{0@_6>-p}xO(38`F|DoaYb(8&^#I1F8ar#cXj?9Mu>gaGHTf2SSRdpYegGXeaR%(<|asiN>H+0D`y7=?M;At>PnAY@jBpa;OsjMAD-lt*Q1ve>C~FTV=BVB@ExVfgB2hepa&<-eilnbPzOeRFzTa|_JX!}Abe+3_e;3}(LNx@rM4<RXm}^qd_tFrr2758O^wb~5%U^1?<{9xVhqAYbyM$m}8DXP;(nz%zYmhh`Ob9T`BGrT;t;SrXh6qU3CTV~hGkeoIspDfdUaKng>1!xcxLCfa0UrbvjilD9Rg4HF;jdHnzA8x6xpbG+3?KeLG(w0Jl*jw5DCYapRJ0FdNM%?&_Qdq3HV7%FfaF-ns^7IDDSVE&Pspm^rYfP#-t^6qXCdcY)g;Uexg@X}REuA)Q<Io>Z`c8r5H5>(zjMoRS)VJCs66)0ha!~;cx8c#{}-v(jAKAp_Fk4s<lwQ<J>`Skc<RMP-2dJx__EXT^%`y!XK<h$1z{RWP?;N#5Jz@3^+st(<`yAw!Ud^t4fGPe#3C{HBRUdhM16RgP_1GG0t!VB*KpYuZX2#W~HCd7_Bl7!jYEuXGQxX&>2mCg6p;kU;R9ZJ!*VJP!wZY+zjbfiFx4Xvq7w)!<84DjC~a@C;pwqFQnP7M}6l8xQSv_40(gJhq&v>@H|v#sBUf@)B0{GtMC#h4%+q2PmwjFl~Mh@pxV^*&@SeGTkVvD|Vv5qeKbJ(wOj6(90A^a#NVWIsQX8W%G$nWOY<zjFIbR;lO7;#?%g%6!Bp<FbAcT?dR{1lb|BY!Rh2a1pf|QSIzfN3N($Z>6cGJCr+7=}kMGO#`?hB$LDHzQuX*B1i&Ap7(w|=u8sI54C|zPiXySR4DF&&I3ym<?~c~-X$Gfu*@O&Ku|P1#d|m@K@*|b#8YxLJ_JD#Px<YIC>bHho6^g&1dxPUc?b!=3!`EwM1X*g>C2s^<{K?#n!8{(nANlK9!O$^rYhnL_*)+xlHk_rE1+Yzx$TQXv-PtB?c_;2Jvd^<L+uB8X&T;Olce2A>kG2L+e{+>j>OhY=5L{UufKF86KlCe5Q8Tyw+#^V!Xf;eoandWnXlR)s9O%`>|`5XPjxn|2z1z1BVU2lBr-4mC{qx_Y_2490!8oa7xh1fk1#y#qX$LJOalSH-^NjM<-)eN1jRG1S{cEG^J8(LJ+&hzDWiSJJvU$rM8t||h(K^Cjx~1BeD0$g3jKmXa|4Ayr<HBi6~q))V#-LJZ@{p`O#sMR=F$&THC5Wi0hUd3Nv>6o9=x@zs3(YQ34zHL%|;xGL>?`ON~JSILUIpqk2<wA3A4Y};hLRHhT!Q!v%*GzP1aI>D02<x>D5pVWs71%Mab>0IEOwotMMH0FO<>Hm4nd(F%Ru58?8EFdN+rT{u&QW;ZLgz8G~(G^oknApNOH3-am!k%_z+;U@FCc^6-c*YjLt1nv_lm7Wg|^-!oOUw~t(iwt~35B&$Q3L>RmR^^*PF$8gNix!}zpLlBXBxp<ZhT2LRbrk>B7`yx&S#i$CFg2I$hUqf9?ACc1<Pl?wQcvFJ@!fiqvo*I8&aDiZK91F3Kl(X!`2r4G#f+f60G^bOk6rY@#I3I~g#P#>G25F3CH#4w(XaUvZqw$~-pq=SMDEVe*><PCUc=cw7BpvBx6}KCZq`LCWK9Z0dhW5kVC|N&UPy?GO9Mf+dq6(U2iXMk|K;X@WXij3dXIL?MDA)n1qVYNYj`)yQA&q+lFR>E7UVKdHn>4ZFCa(r<YbD0jxCGYW{amHFMSTKJ=26o}9ZsiDn`(T)q@cxbW3Sp8?fzi@W;pIxt~+BH#AeNSAfhft|9E*D$+Lj~g5JwGxIRLVbcb&Cq2lXzAc^S5pw3oLD&M_YHT5GHmGoj_fi^(a8AjK}N<w%I$iRP~lC7s+Lj4iT&G!OM$M7bZ*y-MIPe9>FjUVOX4+xWEFaBU0-`gXt3~WCn^8|S)X$gPN%oO9I0We!2o6-99w0~9q!iGTvDl`-}_@(2M#(S?pe^eOsZYc<;SCxy1KNZ3(9(4{2VUUzFEN=h84F~i43DTbiV`8`Ws&6gSR!OxgO8$SqQp&m^zv6JE0bYn2g_E`(E%-@iAN;?lndZTV0gI5dWR?2<+5BIhJgbQ)rt{`hLY9T$<o~n@9&s|Y>m-rtuzbD?3qvdLmVPFjl^JDQ1oI(E%?O#&RnlR1Rx@DQLpBDzSJr{sV_irw?>CPO8rmM3=knBGbcfQT*HbFA<?6P)u+I-K2ZN(OA_v8<8X&vr5`ACxZw-V$mm7Yv|Gk%*7#ENMkZ@rsJtas+N+o0Nx?Fbw2df=;W12xdr;sFJLLdE;Nnta6IQw3wjZ2$B;XjML!lt?gUj)?m9#<rCeBFf>V}>vRqHHQ@5n)}XEgv6js}h{YedAa6I~=x6U`3kVIyw9TtS@LVl#$y%XQ!@BJ&2@Iy}cAZlB7ZkL`kmckqY`fQsI6M&FJ=Q*8L%=@R;<WJ}TJ7Riq*WB;YSnQNBm%+LRzU;2PGw`3HPaG+)oTI&K6SCY2)y9YBWAeNFO}Z1y9vU}NGtSzdOkL+Pb+%S&&yR&*PA(xn4-JRluy4u`y8g=g0}_{1WpqD5Ol15w@X79d**;^mVv&0ZomIHLk0rv;`(?k=Yb<7zP~w}B>NaPkJ@D68?3W7n|~U))&P7yp%GaJ7(sQM4a6A0ciV_4;joS{T%~3KKm<!P{ODo}Bhbz0t;qpFQ~`o;36*Y7=CRQkE5&i0=>cOPRP=n&e9{wrke&qT0l%)GXO1#d*#iYqQe|u|r!tl+93Ue5COUT5ahm2^#Y`wS4rW?_HUJYf^Nxt{S#4bqUUV8DfuvVx^?Rcxg~6+lAlAE;7@kBOAGBSF03@GTmGvA8KQBh%LBRls4LcE+c%{Xj8$(J@6hs%78v0%3*F93c1k|Rn_nWPio>ZeB)nlKxBS*0eT7O(v_ggQVuRoAue|7-B|{><nFBLmk^?cie`CJRc5~GZN@7!Gnc%qQ%Ar#lV=`K;Q5vib@n>c*okH<Zyprz6aoeZ^jxy!3Jr11m`;QpB_1eWM<ew;uIhsc1wdfaO)fpK3Dc5+GzOk$RM`b{G_yRF@)o2YO^pp}dIcdI(;GXOpks#yyIDBm?5DRi65%A;?#|6@0&%erkfI&t9slXT+lgHimon1BCc5gE5n$N85F)n)QGqn&nLWBWH^U>UuVd^2Q5yG<@DHRIX~{@O1IZX~em1MB>vP-#9!F(QK>+GbG&v9Z5ykTSqIvSbl?$@Gv6Or0N4BMww*(N|lEq|Wrwkgts`q(k{6%4HmwnYzMJhRQ9`ujotR%f}?lClEx|o!^5~_JM*TP5bi5AiuY>i9mYHjNNqt?(>nnHd`+A@6k|M#GzdY&1HPh-TWfA9pU3uZ*g-J1uBn|<=F+|GimSN)SSjzsI&Ryl0*(U`cOYSt2ELDX$E8buT=?g3HRP)7vUasfJ>-mm^ZC`IE7g{2>e=%+qpZ892&Au1df#hon*4cw=#f3J_iKvQMU>|s2Q7jJh2r(46o);aJu`8&D2PiuKp7DHf!WFDEa5}DAJk?9_HhY@QbqG4<1c4lm*3gq1Y9=JCHBh00MSf{Z0AZ2CBIwTt;#fU7aP>1M|9>?GJ*bF^T*4g@!%+)-|*aayaHjhunKt(@4W^of$WPUV0IwsY=j$P*<{_mB?814h@<hPu`54}|G97q9yWxFrugh)6W?BhiTN1x{%yTs<dn3B0M2=Z6+WqW8c-)D%LIX2VuVxrfN!-K?-gwVep)nApvd?DKpL+BBAhM(KV6aC?~nA6wB5R@!@VX}ckvtA9ZuTCs+;cCXaD%k^)3Wr7^ECJOQ61+ragSbYyn5ghY6gBNQ+_W{y+CrDS0~b@3jFe_9h6j7OQmE?Isx&tZjWjpvarmCgf#aaB6e4o@^SD%RA6(YIVd?GDi{})J;Y!YT@|`}U)agg)8G!mDz5FKYnF64#o#n3?u=Iz#Lrzkv?*)DDB`~sfO{v8EpX*IH^@?7I(>|4n)*6$Cn%eg#jn){Cil8-S)epSa;PAiL7#jcbxcdu7il*%!>$P=f7>5~Jj%Q+z!}s29@qZ7LT|CoTobRtR4<OF()K#hcNKu7o0Xs?0x~UM`x|47M6|}~xcM<}%Zm|X(8Ciw*Cj|!`QL|V=R1Q=z&CpYlUj0!HAHM;K9QdhNI33uH0)CV@A6Xw$_=$Z?R$Ui{>AD)){&`*=*Gmwjb<%|(NM(ebG-bDJ?T5lU>J96dvN%JYkZ@>t4Kz2~d~Upedz6E5^bp3Ya&!}X#VG~8LuEL3s(!jb{<Wuac|Zjd@hQf*#?ac+AmB$>t$U=DK(iF4e4I(w6><f5?)V)xFPr2?q4y2CWHdHWS;tSbY1t#u_>Tk}A!^S9xP=CGfSqPW6g{D{V9V}PFcuz~j97Dr*!9&zai03ets&P)DtE}Ru_zED3Y)eMdp<%oXp>~g?c9f}Nq={$1uEwaPrFKGRk7BVUL@_1ly|5ZF(*opPL5=*0qJB;)8*=4&9m@(b{7!5nWM9Y2HTUBg1V3&fIVK=xD66}?~=4dhLcQc937D`V%>n3xhPSX@mN%v+7EOu_r};8l<sAAEXzIqT8F#YcBcAp%<GB_G&hnh4k3x^9fuCtu*SoIiBj+ILdqM5)yNT{ZT>B}aGMVZXlbrq-#Au0Pejb#H6;af+`+gQN0gy}uV0W)H~(sD3NRZH`FD8L+<JdzMhJNdv84;}lZKg%1MjoWa?y-Cd@C0f%$|>+2N{Pf(-E^9b_x+4u!doWWF0LTk}YF=0EmNM8=hg{yhW>+%v>vW`MQxd?{J9#1dUQiyjJm5-cp4QKij^pXom}9bI~Z8Vx>S9k??a07nikw$C6o^|6Kbhd^<vgt?$_TK%ZCJM>5Y!>Mz51(U9KeK_vPrnkc{XMbr|hwRkq7e+umH4KFHL!efCxBov<{>IUSTz&f}yy8_RA1A;O77wG86;H3hWcX{;vj!IR6R;5D5Q#HGwu5~|D1V+EzZ*YQP7a6HH6BXe5$Zzler*{O%QfChtbd?59Y*J|n`43PYpoTpxqN~Cn@!LE7`#1u;ijStAk1fEi<H3t6W(i`$&8a*bx2u;j(%Z~`-6~^m9Vj+65ffYZFqyj}#lrK8y6nQThNhOXdJ#IxTACayG&i-#HwXb!5-j#d=#x7_>e&+AFuh6i#OTbe+}&9;d}mK0=^(>zMzzPc|4J;c8el>5>;Z?i09;Z|l#(jWDE9OCXA{l(d&tLC8WgdRy>n>!cQ{%ANt~i(U-Wyq`Lu$hCmqFvo-laD)91xSy<8X;N9K!gtvRQRJF+?UJ`Bi_Fy>~g2x9I17BcyAtE3h`j*-B<p(v2gbJZfSYoCU+#R89ESZ4v)G+%87XgDE|sKf`@0Ky+sevc3=X&Y*(uwzIO;{eEmn)tx5?#OxU@HHQCcS5=oT!;J<fuJK?aWE2_=KxbmssSWu<HIblz>=@5fD};N4#v{a2au33p{NA-Y^;fXNg)#B`E9)-)F{0iZVyEECZW7O=I*R2I&y}1u{eOrAE!apMSm1-#`^`uFkvf&%1VS&7fl`0cwQYY8p3=%G-ke**g#z4E5t(a-|W-GXuj5s+kEA|oUg1Q*TJCk)u_@Af7IY;A_%qUk23$t3wU7yZ2viyURSvl1r37`nYq|B$1{!9)X{!9ka{m7+)#<w%S?0<Z$~ZN5RysuqWkdZ+`7DU8i}LPk*JcpP<mu>B+3{CvIS2MD?24r_ORCBBE!FgiGa1{<$gTO{9*W~q=2$XpCsgWfFiv?fY@uW6TEqehQUmhJFfWUBHA(}8K?gUeH-j`EmhHu0+d8k8eN(!z^34K)`mniatDjVDEUjcB^)wZXyZgEw$&E>kg6I?#ji@P7>4mH@)pb(%~=b7tG)9O;%(&fb|{wLoqS1TvWVRo6n<_CR*uXA#?^^~&(o{A6;w_L)s<MP2{kS062!?l+JXlBIwRm{|0=|Bal-WSU9c(u!7h<yG0_RW=tXkhb6(M$?H^H`s0#^hE8}LNu4*qn`rh!;HpdR(yZf2J{x=t-yCzTn3n`@--F22HxF&aK-gHQsDBX?thY}$Q`6&-V3=YKc$(zx;_$2?C7b<T~wC`2JxZ<C@Kp{Ot$n)?Kg_Pr&x!Tj8#Mrlrn-|%tQJMOC{;$t_ev(|p!qf=T06f+Xt!yhW`tyh3y%Wk3siU-C9<t^uz1=$$au#C=i-#e_!bm(-Ju~SJ5U;w3neSsOO8~>+X)&qG+*LAGWq+KpOuj$nm~g4#F35^nO4*1;9u>gzhC`q}$!26Zg3A<AkBX2|1+f=*K5RtoB{>!Xd|JR3456T=uwinRs-*pcnhu{rKI3Jj@*8p{V=``+Q#9s*dNHGp1fSya-u=ln00|te^-PY&y-^xeYPQuEjX5d?vCs-}ffL)~ptxMKG>;OT#|@%?pSt6!d34gF9z20s`hT_HI7eHyWm%ggmRvV0yA^%|QG>9ut~XnWqwFi^UzckpIRuVEfjCfRH{imtnm_lh6W3KK$8TRJ$~8Sz$t3t=zDQ?5(`D|P>Y*ETp`{jP?C&4YVc`3dTh&k>A)Vn78mj~R|Ghst2Ip4ONh?J<@)&{Y9ZpY!k~j;S!}@TTtQExdcRCl<<y}-6-KU;#?oltC>d&#_K8_d}VTP<d#gwdkoFq1|bH@Oc#&fN2Nh6-vM~=lGu5wg8p%~L5k5x$5ALDP~JMQ|OfZ8$R)32~{_8eMT1t05K*%^NIdrFxxuz#5<ULM>@o*|ZdlpUm%*zX1`5Y{^sDA!*5MLXP*<6y7v6kB5C$ah20ZLbV@klM+}UT%<>biT`SWF?WCTFDAhkC{7-fqcx?;lW8@IC!-^Y^y{1P%YG>U75B4q}`#{cyHpfU1@fwMdy7J-e!G7Sk!g)H^s_&`D*QA+T9gw5St)tZwB8G?GHz|NMUA)7hUdz+uTs6TfoHGE=9s!f}TS$7^KIN&5P~FiqcY9fEuAcN^Q|?eL}#xcJXvn8xs!RYmPs-y8V7okpa9y%57Q*p;&Rx6USav#Bmm+`!azJ9rNd}6wMKy?+M2l^hO%^zG-A~hNW17QPOY)g-si%;U+)v4vrxKXJd0Yilmq|yCozhVBND@NuByC$7_VPePa9J!9|)`&!;qkPxLrBO^d7uv2vbmKGSA=AS3qpJz5Z+*UI=-7epry!t&5ARQ?dMSEzYWq$^fiP3Q?7WPh;cJ+v3iE<W`Zj!b=MD$9XhZs4(~KToa`)5{j56)W7Uaz!Q@Nd=-7{J|)5p~gB$0}|N8)rlRNfH@!1pkpXJLVRG4u;;XRu>pJ#qo{}F&wGy=G|mi#_rqOz%46&%te?e|Z>q-F$cRiqBY8l}fmZ;u#^p@NgwmVV73#U^b?g@DL6(O3u9{AyF!^LLAGnlf4p>l1{S)7WoeyFy0pr9T-d<-~x%6I`UoMd|sy;8Rgd&!%%enTMYNkA=&{h>jFxUu&p!l@29^f8*Y_k-Ka&G|JK>FLlTRbaS0gx0+{<_ch?rx?U+AeBGZ@FHzp`}SQ`n?hPWn8ohAWBnIiq;h(rE`Y*s^mKeh=g8gsErIJm58C8ksRv8ElF+4vu!d#!5)Z6pE$HA<otIfrNYUuWdbkUBvWA;P($7=+-6lqhVm$#WfX*1jw-!aTVt`adu%qDB#)ZeLd`0Qbp~YZ%hMED9t~-maRDc(8TVx*2vn)ZL~%fSn<H*r_xTk9?&0(g;ZjKfRuS+Mgn_~ZwDf%^>dy>=3Nh*7W&BCRKg5D++cf$o^|*zYGt_f~cDYcho*;&~|2lV~*|?Yy4X9JWccI-dBdco>U$~sYWd;<WP${8t9j8Un9i-?SnJ4=y9GD3{_PtD|(4bQNgJzdwmhRwE=K4VGMaaSjMh8OB2;FVHJGYbHYdfS-9~J4Pn_3@yUDlwXPrx%M%&>mei}7~`gQi;K?zKJr<w1}%TU|E(n7FV-R_5aH4<S!<ju+sLstSS=f+cHqFR`|8lB6&5Hh`?U--VeZymj=R{NkSKJ2v6RS%nf0G&XuxFR3o$c)%V*SeQ`4wJWioT_xTQB*U^k=#QI?Yfng(qeLkLJ|PPwOhf;DJSZ>K4hqQJ%QuHLxRO99{xTBQHh~GF{D?lQ)p(ea)B)8jwMf__l|7ADw_+-@PASxfjbtfvLfAoWXaviLCMeDihiZVYCxwj55QwDMjs}>}bvkgvw?hrP@+~G&Bwb77WZt;g-`ed?_;~9Gj)RPpitVD(CG;`w+YCaRv9YF?4`$0O%Z0V1w^mWTgHBVtqmQpCipQ&jeWlpg_$!i*^3@bVC|CDm>Y<KsHl9Cii_Q<1e002_?i#$Wr4Aw(xBj%4J!|TAYxVDBAkgt<7^F9Dj<fI(wE=}aW2&A|jqMQy&PO$hJdWWvz?+#&88yE-?Gj9hS;wQxMv{&N_93Ia*A^Cg7O26#7<OjCGg-m4^grH&d^(i~l7B1YfzqTK3Y(o8+Rkwj`q%NvCnFQZ=c8k(JfVq;P_fJk=;GhMomdgkfX@1JxHtV^`q!lFaH<U{=P*ZyS5wn|H9m$gSX0G6{W&K;uNU*(6=`dGNyCA)_+7WPi6*Rau$tZk#u?g77~(<-Gjx`Sb<fJ3mYvOjVi%<!Iv6KPcyW599++(tfX2xF0z^oC)LLU#2t;!-N={s77O*K$r9X4YU~Gs&f6f3Q9sI&yG2_D02<iJG8*eFo%~S0{S_5&6yleJAXJFXu!3)z;zKkV-&gLDP{^NmAOkh*^Jy7)~f4rm^0&=hIoCOLOFbizMpCbVO<(w|Xy%#cRK}s=TYF8%*)`6UR=0Cin!#@~{2djCb4_S>@c`_Jhp=~cW<NuMW!9BIwTPx@6r0Yf!V)pYO>5b2KX&0?9R2wL9*&yo7JcxsQ<*~r-WUuKQKI&vV0ym!ehV95MeS{%}gZF9)%Nd2v(o0xWV>d^nx{tOuLoii{8Z~~7Nx3qOxz5;!KHUYrFS?8}RHyZ5d4!_QV^;Y%>+r+^b0?z(zwsO~!mVh9XZpUMhN<-6S6^`;HMjSn66jIgP3N0_FCPysbJkQuJCCYT1ny>7Arx9fW79AQv@*Ux<`Zj<3t`D$xu5_5oz+rz1QOOeYRm#?38kW0<9o{r9$<Hmz;@p+&DV9=uq6R;QB$+rZ0?y<70VwiK)K<CIGYbeosYEgf?+T_kM726{KPxe^oTS_9?9;>0-6#x%MU+sMdefHt?Z#Xi>{)q0-Cj-p;KhT86C3G@<4VUIxm*JlFl6Bgz0p@9?c|WXe1siC-yNcKu;;upw2Rs1fQNj4KJ8z^M)M(UJDZEfyLwK!?M)Z?CcC8D#YU)<dwQ!#rA^v@Jb3hB*M$Ho=)hhNr)iM{534td^O3gv&;_Ek*P&Vv4sKzMNMjH;(w_gkV5tt^DO)}`H#!`mB-J;d`YxOZ1o*e#>0+c0JI~F4UfcZ`=$kg&G;rIR4MkWfrt>}hoThq;JkNWKL&wjH{}Ac16rx)dz(HNr<|nyXnjJD)B!GOn+fbflX$v_AvuT1^m*5jBXsulIMYyA$qhhYi4YbZU#?|&{vje~xjv$hVc+b1b|ysv4M$MO*gFD&fVH0Vj<bzAN;%d;kSOsYLUdZh?+}$vD*g=SzS&A5BF(f!CXlLngb<BcC;966DjK~dDv0p`&KB+bD3&8Iyi=Lo+drMiV|4yy+xhtu8S2{{By-fUPfT;(mh_UDuoHDa${W}WA{QKOKK0o_DY}$5fD3rO`rf~Rl>xFnBk}vF2zTU4Cj%E78?{lo=b!}dLdZUc{URvy;$L7>Z78<&$4p6AIzd@p_-e5tOk%Vyspv#-k^fS$bR)N=C7f<r+6H@-L`qZnP9nVsbpA#j2=*xlMyH(G8}CIf=K`QKvZon_bznISXZW0<P0u(s3=#@8qtjUyG_yUJW74Io4C5M#CO^~zv`kwS(ROG;#Y&nc6j(-oECPbv_Cn|t3~9%9aQaF)uxQk?1ItBt_XW40rx$A!MD(C^W3glEgB4^jCfiusj4YqQp{}pVp;&j>4UdMENUfqeYO*vMwiGM%{ocU@Y0AIeE*zvOW3etQGW5EUg%-52!~5|lWqL_K`eMTPFYdy`xX73UyrTE2-CIz)_LMFvMk1V$RZaQcSz?X?G(*(gjv{YyCjeVW1D{2lYX;hsVi(O$Xz&k0;(}yL{whzHdaSuFm+$HCBoSS8jC$VM(BwtB6<v!C;@V`w&$T14E^<>P$Ug?-b?irzH2^>7*a90ucuRDybrDgf8j<m5SJFcfehv7)Db2$s1aNXys#=X~Ga%!&4NgKfq=IoZ-G>hk|2Bh{E-5%ppB2WT2-n1oQ2-|Z6tsg5MdZR2A$gjpop1Am;@8@y@S^%3nMnJ_BxZMicp8>HAbqsD)uTD;IBDGb$(Vue{(Uhit5m7|BRm@%zptx&k(u>=fH=Fr4fGhwS81#oF{-G67^!<G?oA$-ph3x{5NkDVUEV1;A$y3L?+fQmJYA8Mmuzt<Y6Y%yNn2c+rN`^POi!7GJ^j75yt-DNtQIM|l+HtG*hTNp?Hj07gAQTr{f>ZULsO5`qM!r;3EOKk9UK>YvnlN?tDvRYkr7JT3xwot5Xl6GtK}HIJM!8gs+NEfG%tRoq<&QtmG3jk7~{VgP1P+fFI*#$KQpF1t&rs#)0}Ay&+{4~e0abQC*wcAsaESjTJ@a$0%?1C@YnFUlh?cL33uK&Vvud;wCY1|H1-xu5OC<=n4O#8MOQ;Fbd9Vgu|4G=R$9l72$G{Y@Cyx*T$F{J+z7VaHRW>WC?E2ozhU`=z*!H48u@^aNzVH)k&WC^(KO(|4P~uP)4|=ngq`6F5FTj!*pj&*3&AVv`w;oGJ*O%`4QJf>!Kwo8v&UD6`nUi@T|rYPcjek$^hpzUMcH?^Z!|U{tFvke$B|&y^BUm%r`Ns5Lh_J^w9E1auJOeO_kD#J?z@Nnm`{H%U&VXuOw3K0)LNB<T}8Lm2>S(&!T}9{-JkTj1koIjFe}HUPRv1vlMjzD%x49-_;VEx`=_KUQNYa)KU4se+}tOO?<_t7eq|Ye&_2F9f-Rc59QnhX3;j37)ybT`iq}_lq^6|{cC&GiV|d34oN#mmnZi!rsE!wcMF<=7cgYL{rY($Y%TU-fR6H0#Xz6Z)Gw-8fzs?6v4aLfair2g59livMBjmn@JL-cbzJ@`c<_pHBf=ihb47Oah^OdYSS&DVZ2I)QzZom{~6~ubI`%U3T!V6W>gMezn<4)75HzeDKTJfADydG@qT0sP*>3lL#V*3ncWSO%*%o4}LjNk&)5-9T*g-yDExJ&~YD=@gv)xhL{_fvw$thbcw6Pz_1KK4TDJ~U%{#p8T`=V5Iu$l0|bk(o&w_=^f^dDa^FKnrIczeafx)_0~CiasJhS0iHGF%8!sCn~ECW5n!XjHI^TY3Kw;b7c)nRLAP}Bk}+FI+K1(D9;~77K59@IWZ!rjF(aJTxOk2;eQ$7WuyV~q4vPLl-E9*d3f%!!0^V+j}32DyFLwp+pS$_-vbM4uH=X<;ah^3U*i*!Yqtkf=f~~?*BIeOquBH0Np&Fx0SBu9VDk<B>d?SQKLF*M(HWV5O7J2Sx@CzbRt2e;8{q-75k27m-6a*+M?@~7tuTl>s$YmQMo_WdqQmd=<uh+3{#*`(l2Y~gw)FsOeM=6_tvyUy>;P+vcQbuHztJwyL!62>y7XTmEF_(zKT$E0<DA_000A54{5cU;T&F!SCM-uR3ht@|qfx%MdTMwRZYkEZoOz2Gx|a6N?_GueEgFX#lLh7Kd}`T3vR#J7vQX3j|L!e@*yW9k%TbxI36<W9#{gr>&cPCmXmQV5u|1YQ{jwo5h<ut$=Wc6ft*IWuShcpUMCw`<p{dW6`!`9gg(whBs7^kukflW|*_k<jtdKHo@<Fwl%PgcgtGPKR7S`1YK5|B~1D>6r0tP(0n-}=D0tJw+>_w&E)A%P^n3V$KCgp?Dzy(1fjJi;Rb0vnd;>w2{)Q(=nB8QV4p*#O4OvaJW{PS4KHL+4K==0`}zl`JBdf_UG2$si-R-VFobo5mkmqZRoCZ9NFNxS93<6F*)7M11-329I%b>G0&kJw87X-JG5elF|^>S?OI?3l%?I)9QueBi^o$f5&%7<VP_MR?BMY)h#?jIA6bJRpdm-`T-4<S~zs06pI0^bJJrE2Vq!&gIcTrjwH~o)kP?D24|p-KH=}k!&xMRD${K1+19#@d3pDIWFJ4=f;2z!8;4afl-PDFBX8KVII58)~>$>336Sd?O(L@)K932xTLSHuQn;VRhM>h!kpBqF!;njLvYgeMnF8oiGp{5p($hQ()Sz%Fs#fiZLYl4-MJo7xG`T@XImn&G9+XJ@H9HpK7RFXu~zuqvUzMr&3{6E;#F(rxXCUL69}?$d7|--)GWH)Jsy=oIBSX>(>X>2TM3!knfVDju3fln7i*ug(<6dup={%p1lH5Dr*nx?hfR~Sz+%{i6I6UXDh?ofaW$@ytH!}X%hcAxVBs_0s!NJaz!BJVWoOg2BH_TE`ZW~flckJ(MV%b*%KsFQzI-K)p$pfyR`i&`E`lgDZnNrO!;%7)w{N$!^_2Ap{V8D!Uq~z8=>*w12a3jZw{imD<_Nf%<94vEH0m<1FW<UoazU!>t(@L8Uf};oNfq>;0^V}S@CKn*$18!Nio#VHiQ}}bL&^*sWI*=Y)iV8zq6|P^xqbGl47=0xJt()uvJ>S^49ZZ1CTe~Tgqk6RvOIG99rk0fUw%AKFRnEE(cPHVVdjsM{RKd$%{_mA9q)$W2wV`W;-&9{pu(MskwZr$P`4RvN8mTE$?29@01@V<h6~EgbT|m6Pza!aN#iTEZ<73lTI=Z~m`fhwWIVyB?@^V2loL{L652bnIwH)-j*Km*t38=I3!lOG5GEJs00q1BiuQ^{S<qe(bU6Vqf?-UQANE{rJHV#&;t<*nUon#XJbgGG;p;v`6S&E$E=2&i9-WfKOtMVS?_`NcK*i77A^gp*++|=5m-!9zZ}l39P;Ug7axFd;2VjbgVW+PEfqtul2%7%lhuS6shHF+tIoqhtqRw}*SQIcOTx?J}LT)RT>Me6JBn#MWcedP3vrM($A+S680MvPm-sypc1)OdW73G5ZCpOK^{uFdb__gO3m9R0fiZ|8ak5Uol_mLreI4{3^_CsLvJK&soPngdr3nif934<Cpu4?d8+1viTs>9R4I3dfTh;L3@<OX}ekP3y%c;=D6nSvYVJest$**4R_56K{%`gIr09s~&hFe3EDP#x<v?+vmSQjC(kz6|MfYTsszwzjxp`33rI-LPmkHa6#HLJM@v$y-dXUJ=^;=ztpqT{-|0R-X|2bJ*5{tH>iVim4(smAe3dc6cMWf=Akkg0+ccc<!X1BV`Wd`akVUxA&B}9+v5-e8ybP9s6C4bPec4H2=DRNSd=$evCD@-X$b+CItggm`Tv0aN{6GO{&bWc<a$m6!(oy&OGUEolMInhY#3NU-DrkhSuwZwqn^;wR-3b>D^Ke@qPapQuLU9%>*pjdtWm!G_ZFNEz4^BGccKPXxEPJ>*fOs-MX>{kSadp0fX+pB7%tGzteS;eoCt($!Wi@^zxvokOu?z1P)}T--DbB`77D4b_05^lcOJ%lkl|Wp`d5%%Y}jyjt&mKZr7OTy%ef{HnFWXZ&V69Oy|NQ&c)6QHbZ(_9uQ_b*ei@ve>{aQ@=XOLwQL}#z+S;A_DS8%+mDezuNIWY-_thR%>Wv9_yGTo^45><n7i88v#I8o)WO>D;&dpI%~hlTM(qLPRNimM1sWV;GwyM4K-;=A8jtpQpMnL>75d|i&<Y<_#4C{H=BUF|28h=_lT=2NAP2fsfK4~CK;cp@##u)RK>1I8N2bRW$Nghj?H>kTEAbUqt-S_JHbF$N9X;%4(kjR20XqQI2cp7L782RU#q5Te4vMed?64b2^JmDGcH{wgobI`xy2w9=e8L`W2T%~f>=Vws?n7Woc5|=^E3UG7kPbhj_ANzHU0{24Ca+hQx4fh$4dT**R{*PvQ{n;@!2g~UswxF7^Avf|wDl<|h|vdxz}1J2gHYQky9BH*P{@5;y37o>4Z!n!3Mlv%p7BY+JyV^NENe4`BS&A5Uakz!N~bA~6U?AHHox<#ro~s&nFu#eeIxL1?SJOe#H5mGPt-Kzp8=??2b`dZD{lci<9x-?H!EaAGa@lexyf*LOOw=1{>;1y7+_nG6c{DwYX36+q7?&&Co=<o-_|ks|NVCQh9t@cXP}|28(#orGdaWslOuzF0pptWh4=TwD31%{_rMwb-t<>kUEn<!>X*B>N2IX}n}qig-`ae2Ced}niEEgRjM?d1iTE&O_1gDq3<=00n8V^~o%x#1?G?jFdr_=sd+*8;*UR3wnN)lI3RaQOOr7?I{{7IM=53j0Z?EjDy#hh>qL%Squcy-)ldX-r@-wbxo5l*07G0Rv@uiT=31+kZ*R8WOxvz`a8xmYxO}RXuAcBn;2q9v!eaNdrd6ry?ETC&BC5mrlTqB!E?*gfim3c4z|L6tlN#w6w{JzkVOfafORc!`(dhjv1r$R{y1^h}@_Ppn4mm)HE#`V0`P#JpVZ>jVh(on+yOULuQr8l*;^SwN}8K)W02-w{^N?AU#z%yI7&1GbaqXb=}2B<h65Y<BJ2X?5Cgg(+sIz(HF%^M%<7)CN4zo4(|Y}YABrJT^&Ez-V<T|u=Oe~_0bVJvwT=gn^Ih|QbOdTRS#E};Pt!z|)AZuuz@8Zy`{&w0^Mq5Ee9jfL01Q{@RN5i)?k9;)M7k~4uJRCSSD#-e{^aqEqZN>13b#&49-HD=#W`%ZA|OFU)8Pm&Lev;XGqc{p3~z1(y&ei6bc1_U#sN3SJ>KZTY0wqZYm5<L6FyYH>x#Q(>I)|o4Jev;-Q8xgpwU@sNKuJYlrOe7+vkUcdOYh&)>8$GYR;DyA5KH7C@LTCzo*%TN5v*diK%3v-4IC~6l%uBEmL@!II1@k2<eKUHjIKm=FCX+yzCnh+;d}~}vVR0@i!<(h5?Y$q11RVA&OA^Y2uC;MOJfPUSB+)`NQ$%1I>alf^1rE%<8mQiQ9_j07meF2%zE6Xf-DFm8h;QyRXW^E74s1T*6(om$zE$tdVH-x;V#>`nCpx>1<q7323gvvnzJsleq;^ZQ*CR2=d0W_sNXKwdZD^jgQ8TUn*ks=hkms*_D1&GH2x4Hg(T7nI3%!n8LJ9CJZTn5&Z}>t|%`g0*D`h{&8RNb(r?aROxBKLZC$LdUaqH!>MG$S;!Sa|%Ag0vw3@tXpl!_mlxO`Cv&i+sm(0{=oM>vf%TVobY69mDo`B<4@RM|{4(;P<WTm3+3UfT1=F9c;UC<CmFa>%H+X7Gdqp1G#?IER9=*7GFA9;YjkY4o}06A6kIwGSCiv68C%A&FG$hz5YdFJLkHS3V^Y0w@~fV^K1eylkO>O4@os&@L@AultA;6uibKTT#GZ1SHV)OY)@{DW?j5*-v$J=VY-HyDUG-yVJump?6M{T!pa2(^Pj&kn77*^;$falx&!YxK=Udx+hx!=qs5{irYZWaH^_*`-!Z<;zIe%SIUf_S=tj49<X*2KNUJa_lWEbXB`)UD@S=S?zyU7p2Lg2+Am&seOUxsKH4?h?U;of6HSPadYa1-;{vCd2V!gal}h>on#o+guAz8lgVGKidj~Q(cUBfZ$yRPZ2znL8SiB%C2}m|;uva54`lzlQ%>q!E<*msyGXj2y#|5~+1Fdsszeh}?74Ko$|36T3(+vy$WgCsoIax<zq6tJ&sSHa_y~6B#NYdRKf{_bi&pso21@a^N%x<*=gWjRxU2GNa7GeI-hW4GLyVuytk0iH$;HVrsFrf%!bEq1ko$Mv4e<|N%@;EnJ$uAa4k}ijAN`Y#O(<piOo0lk->FVWEn*9R+`V7FE<NI>knB>gRWy4hwp(9K$`7Ji&YVMnek(j&_BDx|=g+eaYZ_~kM;Zl_g;N3BD(Jq<lFb{^2VId+MlU&1r00QjUa$n|J8gKNIjwPafK%qwo;F+og9xIxQ&0T%kOP(^aMvve3c&%Y52rAiZfviez^&6ddQ&_ksCPVQ?d*>+LIBtj!yH~s^9NanaE>f+PPfxQsl=eS7+j0c@##s?d^nmdq?MxaD$sj$Dh5@^;j7wE+7S*WAQO~kTZ8&wWMG__+{1Qq60I5PHG0bX^5XM7U{I?wk`%kvm?3i31mi|V4CzFf(Y*$WQu@Ljky^X!i{o9x*mbJTp=LzmffEN}PQe|}*$@Pv>*nAkY^@JNbPUr%~jjrti`8K+P)!wvjB;HF;;!Pn$jNR^shK@nC3T_S*f)SgADaALE{!*;#J;~6%i_Km$DmNIKPCkT`;%0f2j4<beN*>Ns8OV{zTTeuW6<~t>7N*io7IrGowB)ReFq9$W-IVG9GCW6~5#tvA&7E1{rJQr5A+Rd($Vx;;Hut=Ua`0estw0|HZFQ6P$b^~1{sH31nePf{XI9=2`*E*gs95B&0rerTS#J^ECC%1xDU*SzL!UQrIw{h?B{-PTK=5)7?E_6Pu|JnMP4(hs0%~1y83)(y>K|@>zYEN3w)Soi(_u(6tIof=7*v0+0!H$7(Ok~V(#!z!^D}&C9Zs2^8q7Cgo4_XfdhH%7gU?$Fm6DMQlCM*-A05~Afr|I&Yw{%x$OZtCFzsc=n47f>!)>iNf@PkdSFzN@+5ckPW?ZCI_1Gz3Bexw~G=@uc5t2hyA~YU<AyzTmw-%<p1Ny$UntLHkptzlEls-fEIO*^s8UIS88XE0?Rb<^(!1NshWn*q}3Tj*b$M%?K#iTsuj?Vf0Zz?zJ5%E$*sXatlFrQ`Rr(UkWoEk;W&obzw_R)ls(t*wt?4b+O4((DuR0ZZ=jY^f#jn$e!M|!pZ0834(?lqLRw^z7?C+WKXJ)+G$_Yjfw3YP`aub(#0a!mTKdK&-VL@RN#ZgPflhS+``8}rx5#Rc>6e?|}@t%COv$pv6+*|TQ&H3*c+@1(;!iS+~^-TQt{n6JWmC#xa?Tg|`UNo=UH35Ma~!QVuK(@PxJp=BAN!ZVk+$y<^Csqy!^c6_{mJCzC~WK^0y|3VEiVI03Y*!{4uCtaCmHUaU7&Lxsfu}0V{*B^WPu5v<fHmnq83ZK*eA|Gpy1~T<3Zv374Kwu1M(#Cn(3${jTpRU$$`_UKFy2$|Xe)b9q=r*823xVI-9cs+si0bZRwM@1E?4sDxFWk;dJj9a1ItHOpTw6~;DXy2j2Rbe(&ZRZEL(X)|eef3%NmmWV@G2c7!|Ff7u_qbyL+Sg;nf+AP9-Lj=p-=91;QXZuaV3Sm&{s}>{ncX3${yfrEA>-5?hMc<4jxq><$I?GaCw5hw7?-Ouzq>~7!HN}e~6D)?dPYs=zwHWz`lhn;HTw4c@B1V{U&0)j>aHQX&k<TCmZK5Vyz0^N!ibh=neO5P}vJtAiqWhnR3tVE7A-^aw7<_L<GyHUXONS(G{NQ3>nAXLLIN8-jON?@<-<T`R~Z;I~N`2$M)ai8%*Qzvi^A!1`U`x9|aRP0R;XJKg0X3>1y;;{;sq)>ymounT!G%EQ=2zEao~jEt*<I2WKSyLGVshD<{Ji&AL7o44-BP@%SSDM5X9%V+N%B{$Fi8zkRxzW8yJT-R9V=rr2h4Tfs7l>~^UWqG<$Vh@6sCzEaD=9ftwYP{=lkCd#kjN}%a@SoSUdxiDFvcwOGBy2E1AnDW#JK0lYZugL5WfA=v{Uk3)p=wmzeMaVhN!PwW^xMLAh`@CfJJq#PT(VUv11^H++NwGmdjH9r~HlVJWb@)qYyy<V8r*H|zS$nj9zjQv@36GlW)I2JQ^AIJ%>v=;HK!NQHJWhgf>;vFrf?R0J@xI889m~8f3?1a|Nb7Iv(?33zShHvCGH7dFL1$Vy;qfkc$v36YRtUG^+XKfIc%f|A@G{3RzWnS0Id}11y`HWxjHxibFXH$*V1g{<x#ABn%ZYdEQB#jDerF;yc}p7Il@8d#Rt?G<sLc-6f<^!k{J*7?3uAY*gJ3iOHX6H(L{9jr_k&2iUU^HPr!MZDRHnlNLYN*#7DbBzH|-HpS`iSL)x@Q5%Y+6Z#ZzG(jSZ<V^MtvwN6D%$No6nV2cn?T5#fM497Y8x!`Z;Qs2UOYR%jsTqd`{FU1zZgu>Z1pBCi1+3*9AcSYHo-h-)PWqY#ac>J*&mNgo@Mm7otxyg?KFs(*c<U12|{7Qx*Fq^V9~5u^UtaAltTH}Q%8tuiGKOqcS)!z={z=5CJVVE@d@s3@dWy%879{B6rD%PNCBg*;8+IQ0!sq_O6bDIj3kCq7&VXh=E*#<r-=G6De;(X%&n31*Fi5&kT-NkxW}fIeX|Zn1DQ1as*PK}z#;z7L#G?md0SInj@RTZNeyYPk5`dCPw74gz$|8g{+wgzGePIa=+cfz24fUyEP3?A-j&is5girT*Z1pn}SlC28@HYssp)E1)T2`?tPQuvht_lid$cyc~tc9?;YKoYZ@qrjy%#icH}^vDO%=5(<BmGiryZ%REN!9m%)dC9}4?h<lH_!O5yrkzai%qKg(~>xW~EinuB~jd<ckXolt5Zz%Gz|Bop0;rvC9b5L9n(%%FH=jmLX<Sjzg43U1*l5GN&)K%YADw|7IlN}*K%7Dv`u_DiR-yvcZ^!<y@5@55|TU6qD=^s;KBcY9S2y@X+)uSq9>Kb_D)VDR<ca{uX944DIUS$41Kj0OxQ<z3s8WY9wGpmSt;$tY4<)7m&x=wdcYw$Lnf+EE)Tn<f<+zeD)j%6rf1@(lDw8&9}lz}u`j5_6^_-Lv_$uGZ-4Zu;Va`^&dF{}jU*Ww?;Tkp(bFa9>1Sg-*~A}|C1Fn;o(n~vtQKK4&}f|sj2uQlFd(GT%QKx1Cv?G7#<6a+tTVUKy>Sj2+q^P?9^one{xd|C}jEZaFOEAO>l-PWf3fRbv(L6XOnnY??*B5iQVm73L_r3&EM*KO5AF1_<DaMu$rs$og!a&S2@4+(1$`@0<^!br<9Q;10<RDn3GsR)8h%;s^ml(+bt{?Uj%8r(`(#2uJO^Da!M&G0r$`X<8fF!>ta2VUDu3^za7@WJ}bUo*6;-H;S?U!iQVOEozG{p6&K&zb<uDJj8GV*Qfi1NfR0%`)d?-bNfa(u#i+sZTRUjbCxJOuBE|Gpu`>Hz2|D19d#;rFN&zlRG`#0GC-SiDqF`AZ}%FoYiE?hdhEOno0-zXsSgIhh!cInRF_|&AZ#1Vs0*x`EpA%$+~A|&kJv$G-anPv43h0WMIzY)UtSkRpa$POsNbxd}c)>r@tP9cYTSD-8;+q_-hz&Qb3CLjxMb3bo7(r3T(iG<ps|uSZ?*?Jgn1QP9srMvX$}(8BMU{e71m))p`V>9T6E_5nmO^f?A0{)TYZYTQdy)lij@|-z#wZQ;V9|EXwlY(-b*K&E|V{8$%%4{G%{d)N19}#^z^Ykax_g&df#-<?s-k7{Yi9?<{VDQ)0YHx`ECeDxq(>A(-NX-*?K2$vsnp{5PEI{YOD>@x5q^E0w7B8_*|CR@|ippD*=(W*xY(QiaK^E%e(kW9<Q74d3R&b=3ayx!?yJ5)TWBd;L&8Sp#e}ID^oar$l{PoE)rcYM0D&h=j6bfOom8&g0_PyKXh@um0nFi0SD&6<XB}27+?bm}DVGKzVbiDD?zOf~~}RdBGDCz<Yv6$)Hb-W}`km!r(iG;)570m#V(S70A6-EoX4@aYxb&WyV;44m(Nkm}z#eXJ^ufMko{d8+~>Aj#18rI``@f8#lI`=9(Wn)1x$l*fri=z5>z}ks5djXAa&cbmnX)aM`QJbcfPmHzDsMz!qIAqG;#Z@6Gr%1bkp4YjbJpCD^>UIu&rJ1>7GI(q}cB^9{T)Jex`b&1iP~sf^s5UnubH8~3U_iz_Ca)!ycv<ISW2`hgvn$yDi&H8)td<32`4G=1j5Zv8H&QzNL|0)rkJ;L!SPt(Z()0|iP}en=Pr+c%CSWQOg@HBkyKkFG#@t=-8C0e$i2e0&AgI7%0(;OJVV4(l)hdg)Ki$#3`Ilp&iTuE>as^@eDNlHAF7zg{Yg5mGU}!5G4Qn1CAJa2$<qEI#M!8^2C^i-;3yEIBh2l9D%hmtfoV+tl$5Pe^@BN<sxyJ0RyyhUG8Kfbxxn#<lodbt2)=(&BrW!%1cVdE~-NdT8YV{Kg%L$s@zQ`sdlnnG<6q9E6Vg&E2bq{GZFskG*gS!ON4NjC~LHWRQ+_NGfeqkq`G^Jux`bf=LB?l?Z;cFt?`EPC*11*~n#E69Ym~sFPZ~=PL|Cfhd!BnF}<CnCO}{!yHo`!KGo6e}#xmlZ+R=SE&*!XqIvNRI0bgO8!WqiVzKj@98VrN^*26l~-8$Z2_(vx=o)gWGstv4Fz>nn8Iwd1XnA%7v87$pZR-<>!+TmoTjjN<h+rP=LD0^NTNKpTDiB{ks)Y}?vVaoGn{d`5Lg;$!}GbFoE9wEOIGwWJaQ)*3vcD+*dG$8OB3o6g)ZFNg!ny87fK)v{-`X?>oTh3^DYsh5(e+ECj~V!v~Fbg5G03+R|S<AIa;sC^+e5IPh_=cJEKJv<a`Nvn_fM|0Yg0N(%Y+p!oW)JFbq*?;3S*v)}>(aU<*DPBL^+nJLcv-v#v-;ANc%ucH1XV03iI~-s}L>>V0@)S2S7&i~_r?*Fqbtg|{?PlV$LX#8)ha>90kwTg5?E!UUf}rQ>?51?<RRs0<CO#TYaxo4f`=GJ-90J1&j%)48ekiTV2-O37%fY{0!D$(RBfT0_zn0P3)I%7WKE(H(#H+h#%n?c!i42SVTM&mHa99WN1H@=A{%Q<4x|g##>KDv+HcZ0nPaId=zOMAmX7K@n#2WWYzyE33QmrbA)g7k46~xuqx?JhN~of|Bp55M*+CL|~%?OSmSx43G8U*gaW6>Q4*s6}pmf_F68q%w8%2^cF_nepdJAV1A_Tz1RX;<78xd!8S|vKn9jw1;urYfWsYpsgXDb3X-_H$Lq~CiQ25vHb0NaKfL|xfe4vea-=cmlcp!HYAZM-GZu>Su%~~T9ZQ<0-y@|KThW)L41M2`1Tqb!wBo%W!=jL%-*FenLl_VLRwQBCM2rNlYYS`H0-iVXFLL^Y2{{3rhJ+9N1vB)rM@+ss2Re5AgE(5f|G-aS^YxZ>icC?s!|WR|VeFew;ZhM5436><BYaqW7yZs@gp63?A@$hmGf>m`W1~$^ULoh)^iUqdPoeWk##CddjINPJY#=y$Oz4bCs=;P^_K<vut_AE++Egn=x)NZoe!pZRt-H;uRk6zrv<p#PJmvFfL=GYH^iHFCT`W74rO=BHNko2EZag>2R8#gxO#1BhA-K%20NpQf6!)$R8+9pKfQSXUDMxpupbFRG?u2M27N1rv9nlHm6bQm|Q=l<6@%9VL==UJ)4A_iiV2CwArV$XmBZM~Dqhws4g@!?sKS<1}y|vng<UnOHCxj5A2g7jg$0C$cW(2ZJ-{|VxTJcRnbEElZK`$&V8aU9eDr+*sEyT;<LD9@$yQ~~!TDV|0BvK}#KOR9?w(OL_ZKm)dAaJRE8k-hXf)%}~oENOMdM`OL&@9*NcS`Ua8apW#5Zeilt&vXg_zx_N1)x*_*&(<Gp_H19769W|_J82sPaB()oBdCUY%GW)@d!j`zrE;~dSvuMr!c~F@v|Hr7h&D-#3B4>%g4({Wl}(ll~i?FR!cx`@*vO`L0CTSTD5T>XH!^V8(}ey2s+G7+JqoGZlJmAChaO&(nyo|92f`(Qr;Fsg$SCmOOf*Udp|KFEVO9PIWRiU+engG8*QU-aYAGqSF&kE4!w5}zIK~z__R>d-SPr-GwwbJv7VWwk|sTS$xT5ZdGJH=?sS#9Yld8>J;%WTSPE)*76Q+E{-*nxIk&x9^Hmkdoua-=sM(o$nn+oqE<dD{ljT3uS$t-cio7BHuGC`yhx)48K>UrI2R)&QWb=RMgmZ!!4K!5~KTgQ4=xV?hwk{vn3ehqBjhLKShFKn8#M<Dw;fb<;;LW4PWqH`@<V2?d=s_+RAcO%zj)&!5anS-SdFEIkXAlFnZ1A;9^H8cS_@RS*)zmmFANc-oqNvIUo-h?<>M0`K&mt^ArV@u~X03nbi~)I8ZG5&>5-lzbee6=VPFEer5##<TGT>%;0FC!S0@s4%|3d<KA|ot*O`O<Xo>l`*UXNY>cdEJuLfL-RK>RbbEmW^TD=O|y3cB%US{k4!3Jv86sOPf<J<GOpaA@K#7$-r5QU<<nQ{bi&teqVGrwU)%2>Wn~EX99P9~#4mizSPco;#;iLO!WJUM)7}PouVNZq*@F2bUpDx4H{XNRR3h?z15rDS|cibe6W%Kx16LsHS+ajV1qr!uiSu7%X?rw=6Khtaf#tBe-dmSm+8$)slB#bt5?wiIf?%V02DKG$TgZD8xU)`=H@x?9wVsMUyy1QH0N-+lpS~Iy(0maL1G>9qJb;O`EQKXe-IO!Ev)6E^ib~u?4gAp$5H?uthx_Q7wWq*c|vq<y@(5rr_|uc?hSmI;aIRF8Ye%gnT)-Xsf@I#E2Rutvy5NaYgCaD;2q{5Ig->Qu)>Z3~Sm$6Uy0OoYb*o*Jdy{m2wn6*DB&T$30^U5wsI;iUIZa;V|AshZKykg-rTu7=asLtvQw=tB4h3gko3B6R)$l#SD1)=p_A}0f)i}C<_eb<ZcTXswiD*1OPLQ$QQ?Vkp$L{A{yHxa}c~bT!A*{EzTEId5#<xwP|j7dOb8uW?lZFA=eKD$F5;8J(VO1q-6P@VJVdVRc<l-ek$H$0uHD{ULOb+OH&WK&B_uoVN*;Zm{;x-{9|ahQ(?>rIbJw?9@97;S|#{Yq=9tMa3%LOnZIg%h))}S>;$#5Zo)*(8<_=ot0Lx{TjTNoP<-Bp-CJ>1F-iJGaJ%O`QxK?LZ$=3CI`iXsqU(^vA$|YBLH!+quw8?DHe%RG2ixuE8(@Wd&gk^eU9un@b2{fX1huzc-krm9pXqcgcb8a2PW30(_^#PoF#{NhMFV3>Sg2a`@cdWfMaKy`x3g|KQy-74?VrP6N(Hw4;bL0geFDdu&J+*?EYwouGag7!3K>Pa|K&0)0-aIJU<Yhg3AjX>xGV5~V%<ASYeCd8|BmzlE5SIV!=x@UB|AN|2X?U2XYjwA^l-NX2jnTk#(=R3M3tMwhZ-j)`*BKgno%TdO-_>;_d-r^3t*L`7d9mZ6a)J_0)^dNQlJ1RBE<Jkl-OLfb<YR*U&SKN8GgW`*z_8(I7^#hT7yh+iMOL?Rf-2fZ&O6h_G|<wTio}9^o61E?BK61v|e#RQdfxE*?I8XJZR3c0d9Qrqx-`e#h*5SRb$NMNP0$03|%6}BKR2}<QGOJsh2EgpuCJ4GC8T{uC8&MIA<NOhE%vGsaDBQh}XcnQkB-}s6#}AGmzw?H=v0$Wh#aHYT3)lh{BU2z`PcSh+VK3pkgz<YkntPT&8Hiv0f+P;HojF`#Zzkcd`woqSJcy9djv|<dZ^3eee<o=!Y}$dVAGuqRHpk{qFD`J-O7O&QU$hH-N^Yhx;~!&*l8e?eY>b=uT?xYA@8IoxefJWpE4K)oOg{J^vlSNWnWo(A(CqfNqqU{Cv-uo9K{W^+T?mvt$ZU9Uu@A1LY=8D6A-NqG;oZ-s}ao6bpmzAe%U1tiu^6Q`ta2;0~}im6f4sQmjWHlWO#wj%W16v;JO5FX@N-w9Qz>KLCG)wP1A4Rd37=a08iAQEMJFxq?LYA#q1$=H95VqgU)kWSx+3t?CO{%(=c3<h497pOgL~$)=-$_lqcNaT=dHAPMT#Nwx=7d;OLKc3FfX=UYl9n71;vtN`CEhz<QeWY}0GH8{D7k?!a`2g8i=fz}b5Lbel5zLL4r(#IzJQjrd}dOZEPnxhGyFRGQ;iV_o|gec`soX(fsFkh==)3s?WT8(eK$m9b07l4)70YRqAtmmEz>WjWG9syEhoq&WA_>k4o;V23@#$~4UI-tyU(4a5Js!atHi&u@XGt@rdH}j~MD|`|*z-iT2Lsb=b-H+)RE{mJjDPYGJvdJ9+GID-XC+6U$({F6x<tD8<$?vM`w%OhAsgfaj)J`mFU_gjZ3`}b;(9{p@INAlHHoZWt9a^(IH*Jn-SglK=2?Vz*b>uSHdK^TNVQ;XBW5bw6;`fbUm&Ecjx!gc!3@fkUt+hu?>iI|&a)BxXtOdiYsh+uOIEO?prRktuj-8TJ17WE-Y;p|%ICpY1)rxi~owGuX6)=KWxI-~4XG~EL^t7;eF}KN(yXp!VaT#a9Y&anI7qt*rWLRs-p_q~QFO-kDUd~WQ`u-}zCA0xP=i4ZoIpOP*j$%mYG-vQN=@11mG2)jC))zsZmH4@KjV1hk7mkYpYL@wo_>rOu-uptA4KR3=ljLHQV?O{q9X%Pi2&*ST1wUaJU^0OoyHn1#4Rc5z(PRSg=z&+Y%;ba~pX5?(q?1K{8L7)^gNAmKI%{Pw<=d?6&RR!YIaiO)mx*MC$gZJkozOQ9Yjo=_KUEmgV)V!{(T@&pGs5R|%8E0t!)wCyfuby?e`V^bfOu`~v_j_+Cyf=eCgYLihwUbQSAr>WxD4ZWVLp%f*fR!RMJxG-c1-TzkhA~Czbh_j-DxDz1#15KZtbjjRZqP;`P?Y3#h<CvWrNzh$p*kg<Q>u(9Kt+>|E-f<`XEdBpzjkCxEpi{N8=qM6@vdE0*<m%`7&=r#*TJU&m)ih26gFb|4|oT&M-b!P32&@7#sYya`aiV+(yV<V?ufNdxK${c(|B}Cd?uLry5LiA<N>I&fsngM?5)d_>2QfWOZv&%Z9}J?0fx576h4{0_GkNb?kkk8x6vtq|F3jp}ZlcSS+ye)ZEjnt`z2lzOuR^o0!mE3>FGWfx4fH_SKXUoSJVHU&XQ=vU$OE%gFaYF)B`%1_PljgG@lyXIF=v3?P;bPh*eF%wb$jq(`6RMvwa(8~*P&s!g79GR>(!kSrNfM7q`QJ3f7}r&^xvF!F4&YpDauYzD+x0x6+jr#}ShGg;_2>S*a57guY+VqtZN&C5)*Q_uT2a&8Z|tIlH_^3XL;7!k1G1JnKKl<Ois;G?ql8#|!EO0V&Q2>Zl6+&K&{%lCk%V(dx=;V81*w-KyjmMgKw2ic~#2fZbcH_=<3KXcU4xAVo_MxsNgm-49B(|cUfvM~WwO-IhjC~JfE0h(Lol!5WQlG2|;F%L=$^(0oZ%v=#=>%}dA_cYtrgYL-r3J3i~1OsV)Srd{38nIfqx1<Cb*JR984?ue%FKKnVEFZbq_m}{Oi4_8ku75`LS*%Mco^I6MVk|+4?T}-sVAQh>pxW-ua0X2mss!$uZ`o8Gii*zLqGV_yn%tf~vHH9ifI4R^(*Q>p@nXB-;cH&i0Giz9I49YMrV~HREkak}I6JOsLRonLkvls<i&V=5k^&#!2!;}sF|N0L)U`*6PMnbw(-NATRYv|I57}!Y*~`}DtSt*rgaz0c05pk~$r>5(P2oXu<(9qqFC${bF1dCb2ER>o?=(4?_IM{(0PsK!7)&GLG~@QaIp+WmVr6Sj7jDL~NN^lp70}UtQ8wU#L-fDiW=^FrIp1iR=kJ+(Xo}%<i5u+;Vz9w0?o~iD;8G)G0d21wAW_1PbNZEY!bw(+8rlv-R3|zH2K~upC;|)AX3#vwNdz_3f;r=mUactu3ob*t<PO0f$Wa##@(>==0F6jjJ(_4;kkh#bx$A4cSa}{0JL3w;WBRdB!yg4{jQ}OZh8)TT$GNliagfmA13AwKQ{XRfUMQt~Em>}M+7p!g#(&OiL>Ek?)s?M<F|o@x7v`4FOtPDFpv;p<Gke_W$?q1JuaJ^0neMrx9}FC_G{BPkaNw(pSDtR^oOBhDgK_pMDdnEs<YtGeY{{_tR9g(@d?w$wVxIcRG6^NXy&kV4=C>Rz3PPN^qX$G9u=oA};_ES0%ZEEbF2Mf)h!wOek^PA`VC9I~m;0<9AbK8Jx-HpL(or8*5tcemP3f<L<zqsYsOKeb<NnQwdM~Wr;krMd=9RDqkgrGMDUwiE<B4Oqt)DzaIKBoD=bp1pf2^8!&q;!&9Gt7`ZRY27?2NRv=aTB<09Jf;wO7Q29a*unj~d&H5zGUyaMTae<W1~qYPARb$U9hgdTU|NN%oFtrk5QnV}m{-Kn!~h!3_xYIGNB~)nPjQa2MG-Hc%#juBiJr5p4{)NpG=5o_4$}$NV%D<B;>@j5@u6z*evBt&P1L^0rzaoS%uf*#*#*JT9%hfzB+qs=b*mC|vP(9sj5ZHy8*)c%_;ffT~o=S*0DBP#Hv-#StIrJg_KbM<&bvJy`%^U$C^v6t-(9&8}T|(lhw#vb*PrBIq<u9Z(c5_&LITU`1RXjSUOBH-oT>(IbS8?xrL?k;F<s!oo-Np(w9F(_<@Wo38gxgKvJ9TdkanrjIw_h$S4Z?$rC*v`S+Q9>pIifOgw$uGQ=R#2<uREHoV;FYr%Cjn}<g#azRe0&H9KraC0(gtCzbl$fo^l9y!<kZs8uogPMwBbU1@z>xozd6diKzq;l*0t)SFBti#X6`w7nTiql%q;dfc=rbYZi_miClFG$mg=bE-V}x=Mj>SwCU{xSO{liAnKVr?H!w@X0Y&`jb$(WnvgPy#ZrJ;-_0Eu&i4oA|gIy2Y%kNoUn4!dd(&_%*PO&DcTV3}+n=^I~!tCi5>y5q<XURj;%c2pp|4SUW>;-xMl(eF};A0rD5WKC?i2}!yk%mMsEvjmbUXjo=$j#}tj%PI9>@gWw_rc&82&fNUZ@IYl9Bw7h$!UmN>BMx_oN39Op@&Z7|cidQR$RIB~ZHG!W^0rCiAjA&Egcl?vO{c8mQUCEXibBlLEyNI%PJN<Twoy6&NUU)SWh?|)?Gg1|_LVuOW+*KcHB%c__#h-T2yxr~<$(PN%#lP*cPNvT!l2P`aLo|WM>MZLcQY+?N|Bs7M5}Qqcq-o7;`%V_eF$+jaFmV^d3V%x{gE`A2v2$&r`XQwR=wTxj6K>{g#b*ZaRk*R4=Ai$?(%s)HKS8BGR1yZTe4F#K}l?{{y{3lj5+*^V_H@tDmLb^bgbAp=iEgrs+U9ce_dnlyB`_S>mL6z;FkR3j`aSO<t)86D=2PH6e=!;WrC_i(gv&R?muG71b&m5;C;jIbM#FwSneUi@VEV*wB8`tYLIvh<glMC8-waX(l5Bsh&;QlaiIk5ML-7tk1Lad_C^J1BbGz&<E&#STy=zL$Uq$O!pZoMp;Cv#&vepAO+#h}IV(N>CvO5&iUwUn@!lXKXT;2emb>y)?&T0JO_Kmnte^M#cBH+3)C}fqGvuDtK5jju-<ZWO=clZ2AOi12PM30qk)*_ZL`ZHK!zq$tDfUHGnOL1wgg7{>^oIfXto@pEFp_ql3x0)zrGr=yRqL#J1+~M}tpMR>>kp@Q+%!$|-B{$y5$SBXJe<aSpLjXG)+7eZ%s<|8aP4HJ>t8VRvM4lZXSdQ{Z>36@v-SW5hoBHvB$$LGC_ACFr;nrs5oL%_M?sEJNn|>ur2`JeBLr}T7$~ShhDR;TBTxjrfXPI<32Dri1Uv9$xTgPIPGj<<*7AfqbK$-McZC)b1ntJsAFhbtJ8rAEGudc=JU@Iw(~;Z4n6NXZr|kayACV&}l+A34gu!z(^wi+?l3JE#Vd#EcnmWD`TbV&04enc!K^Bh7+Y53c+qL!}Zec)VWGOa={lY3CctT_$Zx+8bl-nOb#9g4dGlKu1VA#Y&69DvV34p`HwH_FdDusdK@|FPfRXG%sqA~){embEkbUy=-t&v?zx=qTpltm6=P}@c_=~Tp~Pe2jEtT66UOoQJ%5Hfrj!|vhZq?Lr+{S3_QoXyd1KBo4pHV!rH0f7Oidt?CW@iC81%~=>85GnCzy_(oAP~SV6lRD!XWj%fuV@Q*P%B%oavzq`k*nJd4!#6QS2GJ|ue#h*gIC%0{c#rdCj$P2>?ENkZvu+?DziYqAK1LGE<DQU%IW#8Ns-kk>o#ihRm|hdpQT8*l<SZ?;NKMg$l0y12yIOtr%pUE;L)p)>KUce;$`bUfR^5i|TYWX8IuBX7Ib&H?zEZE{8{&M8Dd*dI^@?9j?5I#c=H0&m)zDmtoO31~S&VNBh5`0h(EU&7F2ABK+ruE<qEBqykw`4CISYjTGpO;8Bn?3lj#qr1Fd(qG9tLrE@PPIiLqu&vFqQFx3-~uz3t70C6k%xn!=^wER{Mv4kQsU&$h+2cW8l0&<Yaq8f}Bx_cwG$nL^T^zQBc>;1q%Z>BYFQ!ZnonFTJwrGpJR?rgkEQexf!fjB6s;Ir_!2q>?~c&^VBK^gZ9Qnp2rtTUD46^;$gzpHMD?nVL%p<1=3v{_J6c6lGPOrOC%jpa?#ajv{lJuzV1FFjs5j!LBT#`l6zFB*}wh7sC+`>;6Z_%bP=6uS*k{6`MuGi<6=5&!79;k?v)(Jxpx65R?QQrNig<Qr@~U@3>5h*UT6q<JV+h~zcKZQW@-Y~(IR~Rzc=X=5#TP;KuV5_<K95;SvnGs6()&}6$-(1TP!#LJ~+*aKM^1%IsQR^p{8*fD9ec|1w1*c-<&GS)05h)Uh6tK5a99wYn56qxfK{pXo{}sSXr{$RWgt#X(;9k-QVOlrEK=#l5L=0&jfRXn+rHJT0rS#%tp8gI{;1tqQH)GI?%_(I^t<P36_FbX77{qpR0pKHP^{Sc{j~~BdjT$Af^D-61BTnO!7?FObrkN+HEnS7_m79ryD;cJ^|u;5|BUmd9q3szHn)69*vPhcIaT~LgyeprS`;q3_+7A^X70q{2uEOE{MP#lTe%mEreOqGd3C0o&OqwL;`S>N7Ji$A_X)K1iJM|EIj~gsM?&XDzdw<zr6*(vUZH>H>8%|wjlaBukSB{#{*7wW>VnQ+P0wH=vH=jZ(4py5}^b)f&c$Y|DgoR0<8kJ0@5GO3Z;clJ<1p5SNk6;mDXo`ua-t?>BBgq+ZX4g@8OfQ+6YA$3e(x`;D}CB&hp=~ONm4ucA4i|L_oODrEniN`K7q%NdpJ%P@yzT6P-4^Y1Ud7VRSnz1dK8#SuTE3ASKF3yI#Ma&D+>mh_Xq@Nmv(^;lf*FjYjSA_67^UH1ffpliP0~#BVlTqVPR+S*7iV^SzC*x`$2QgpQ-qF4^eCv^B``J{n)^b}Ta8T_p}0WDXJf!2}6SKtpE0yghHrj<?g_68<-cz#)NwL#ex~s;au;xNdq$7tk=$X`k-Pcf=B&j{6>`gW^vG5fI#tYAV^j)4jLb0>7T`95+$MU0GQEbu|-+zjsj#jCOzjm?Uugt_@t{OH3l`$I*SrO)_ytj~IHcCFDA#<%bbExZoC_166#BHD9h#6i-tBelN(Sb<xfcbYXn`;5IM%uV?UH!{-(Ekup`ri$sks(ui_MBoeo!I|RZ15&Ine0$nSf-+wRiIZPNGngfHXCu$m?QNhunA6J=<B_Sa(aWo$4W1R@0SBLb`?k+9Y%~eG~0+vYTASc$sh^$Pcosedgh-BiFiT%k#7~jW8BQv8OBQg62?R&RS6AyAMT!4`&f!V}nvI1p8$$ZbPKNyFKEz(18h#oy*A8rzlb?5iC3#5$;tzG809M=H^2ZvGw1jjA)!~_Mw6CY}xsC!Et91{=>Awgl8m}m>G1lKWfXhJ+8ZG%VyOM?Pjgqf#C(WOaRh9>gapXq^EN$6zyG*`}bbGoN4i8>$}7gJsMQXRMB;dCKHMcw%z6kX!D?K-ITSTaJD{`7}8L>=M@tl$?i8g)q822d3!@a=dVpmrl5CcJ>LcBy;arI^`K9JjTG5Qc#SghXR>K-~MmGz<oVxtG(iOe|;&FfkDcK`h|vQbX@vrvJMj{h|pXilOMiU0q>gd0kCUS-n2%dg^#>@myS4=sL^0svF}@IJpetLTR8lxDBE_q>HP;NH!?h#hB<qq9!^9QAQ#?Tm~m9b(ER{;}G~PUoW<2;`E=RzhLQXcOLcN*WOf;^7hzmJuW7C_o~jCj{(9Fy?ikDH)}|rt_xYF5#^UlFxD=X^<m%g_we8n*Hq!5D_nRWJ#d&t%|%s#D3GYRp@k<JJ*>ex;t_<Xk+6SY8}0yXv&r0>$?$kn*0B!9M+#vajH9{S5u@TYO+4e}6IRX?<<+1sEt8u6VfJD3;n(Y*eLmm4A&F2aYW!Ui!bp8m@_9)yZp8PKtH-?e(4kI;AG*`&2;F<3b1_)sK1{koR>L?QvM>z|C-fB7IU$_pjVhzETV-$JR#+?$%bu8^v{q0!c%bkg9fiq(^4KB#jNWp>Q`UFq$9Tf4w)mLKZa0U^CZ`Szp_TJ7Fctac`^?`nQQ>d+rdK?p|Lw3p(x#DRtdorJCB!UHXI$)PqsNoUNPqw6t8!jYXD~7`HoF7~|AbQVF6+IS*Jz%``k=HAyGnkx>sJ{qeeLnSepo*!_&qz@erz}LNp}<N&Bne>j7`5U*r>jz9*?Gwd#K~_yv0&t;KdSN3T%FBDKh;16A=+U%BvEmKdF1sEle<n!{Ja_gD+G&LK_N&+^y?E-t#zYY`8-#?*`Mjb+a5#-q&+I8ftz^>LRAb7#@nlnVRRpXrzXE45og##ye_B^nVp4|47QDL^!K1EtKq>$Ohxz&s5o{{NwAP0w6{)fLj`kJT`iNe3GN(w3bZL4h;|@{h)!v1PBW<2c-#}dMQGu5xR`=>$DVdN_5&M;hZ&6Xse|1JzMF|e-0o>S>MuGslWR6$yw*y>R%z063(9i79NB&92nQyFt9Cd3<eublT)y5S6ZuW38%xoj^YRw-PLodPe#?1tUujHm|$6Vq7I-Aa276hF?|mJad>X2E!qL4ukI~iTb;BM$F5XN>n4e1H8;zpg^^BIqtpDk^DbEK+LHVaVq9x$OeX1x=ARfCd&D<2>UMKPwZNwclq+#nhhjnt6_<8S<hMgHKMe1M!6=O8mP~sz>{%p?b?-ynN8^^R27@qak=@H@LdU)PC?373017Z7!5UtKq9CE+Cuky$0B&EJ7CEAb*HeM7;XnYy#nfcNf5?0gKQMh*H8Nc6KpszX9uQ@HFc&3mmwTty=~SG{KzhLFJUm=a2tq!-H#FSLaCI(*HHo_H9-0D+T;||1=P;g&doL*DW-)SyC4SFzyqS)M%XFJnkx*5W2AS^Zg1sfv*kTOLGQE;~3}uwyNSPA<<(a@5d=4gk`M^BR`5G3}$dA&+AnRcb3?`l|V{4bx>PJ<1y_KK_0!b_7V~2G*<@qe6Oj8E;7-c+1K^^_;!`_mzLTAQI?$)HTWsP0jJ@V(CoL55k>}!d!p422ubhW$D79FD+-{URI#qX%!XIjQ0V{u2BW~?ickz@w7yK1QKrSnC-tFlh-toKyv9`(Ic-iR?W2+*QppU)AHBjST_IPIrl-QD!xuhNHAO6p8q48FV<(aHN=9%(-l9oEeppJtO|U$_7O#Dx+^kJ{}+N}u*>c`pTjq%g9ZImDt~k$HY=fBC&s*IK(I|6MI3!+UgB<&e^GJXm6y8lonCP&@5^jYm*FxLpu?S7>Sa!4+{nZBZg!Xs*{8Zv5%=g|kb0S|g#f@rv3FF{D_=t08sQMfzl14PSG8{>gZb9l_t&+r|gsj`U6yfvZnOPt6wmux^Ou!kp&rkJ2>}R{^)usb&Kj-NFM(#uruGG;JVAxX7?XD3WH6#l@K5i{Fa8eAHPBT&Fi}Z8nq3aKDQK;WXTaCc;e5$p_&yOkbJI!>+9Eg7$*{)W!Qa9czO(Br+-}s_K@Yjnb$8bVwtFwSF@C9lEt}!YSo@uM&Uy$LLSW7o`MN=&?p#^3F<Zv`(q<pUVp0{;bF<i50i=XN<DCo$+h+x3fymBsGhaC>^AZMkMgv(ipQ^J=)59lUJ!rs@sf4D(BO$ZaM|Zhcc4cN+y|<{@XhJO?OgOBoR(&>(6I@MoOLjU?mc5HnG#E(|<F{`Y^t~k9<}wMUqXP61|eSjBn}Jw-q^&6boIQaK7iz-Q7#+Y9^Ukm3T$kNs&*T!e}Y9(oDXT^38XXlGUtE{M~tcr_jzRkr9ct*?ZJw^hj1I)!#;%%_=`qpt~2LtTDRSrR<Jse9+<FtTTsB61m7|iG-Q-%i-u)vP^<Kp5Q9bCF)kpUpe-u51?6g_rwu4lv91F4zAKE<;>jf#pMXAPhQ(C)-J|qYxB9q&3l5ng!#Ce*lW!!|EYsmbhLG|{UEV?&h5Lgd@4{+vUu2uSvZKroisM*Z(yXWa6#eVk~-J&ZTEUu!!8BJn2!~mrdd@|6)4Z-e6<JmM(r}X?m>fz+am^sb@9J@Nfv(VLH;#+yi8!3crOz?FU$0gj($5974>$c*H=}R-n8zD=88?Gs<>5-0SNO&)!qIcUoN(pcsxO@N01T2Xw=N@{kdo|r2KqbRdvXH9!Klq@&{uV5Q>M6fw}-LN1!e>JqCUl0+4tquFzm}tDNs+`eEXvsCHm_yPX~{=z_Yc7z@xq1P_;a3Eta4`o@QWGEX*Vx~ekw6G4A6GJJ_#=CcE>_o(Dpim3qr1ONo1KmZsV97zP?U^Ezu!!(kc4+H|pk%^8(N&}XFNQmbkpkW3AW*8s?1p~ln5&&R_b_OeCNkS!{B-{UA9nt;l&IoFFJx4+AX}Ef+4L0!Yumn?0^nYaz$=)|qFE<tI<e6CPo3P?24DRQZYG*(-pH4x;MKcUCX7Q0u+O^e74Ju#=PM*V_r!Z@aG|rzKa8h+hQg*#;4529nVrVOIm7XQQ)3lxS?H$?e%U6Koxdf~6n1?5~XU?z6QVVT~2kvHW<fs_sHW9A?qCsEoa-3^o*&&%+<Y9TEU~fSKlBt7LjG<-VsFAzwn7#o3ZYd6L{1F|$J6L5<3I(~~b@s(1{|^J*oBAhjPjV()3r?#OAjOnvKS=mk&Oa3|fw7QX$|3Y<P%$)lGIvBb@N0(KHiZ)1@n>>Z!D%Z!U&Z33Dse7f9bd{+RMkDLw<kdp*5TC&3J0ibBN$~3VN&7-L|cT>8G_hA9Zi;WJ|GUzOqt}eLgWt%lFlsi@QxH16BZOT;-*uQ2__?!BH&Q{^(j$|Q3&cvY7!7_t9A3ODhr*8xN6OskX;n(k$rrC<lxnfuk|uEy05wsCd}Qzr~#!uKEPOXfUnpEMl}(7G!mIBz@Q{pCG4s~_xgyW@XRL=19AwfNe-n9HTYY+G~1wtu3)YzOk@m<?<6-dm;+w3_{hU~m`|1uERJqgI=H7~B%Xji=e1+>=;pyrN+;L#m)EEFw=1|7GbNYriA0!Vf|E{yTf3p*qX4Rc`;|eb*tqfq=>-lm9Vv)b@Zo8}!^KIZ@;BF%2Na@qeBEVD^jBhbRj>oUX2zN+0XllJqWVl-aiOTo0JKl8xFRKsBm_!iEb49!9WMe#4xt>WWr+0%xxxLn0-o0JGjkqD4SNrP%_e1wR%_1Gueml<Sz4D9<p!*eIW8%GEg1Yy3&g$SRIDuXViSSjJ2weqiZlM|4@|XNcYkHMK~HfKRLTZYw7}+*#uMiCxPh^>-V3lt<AK-sx7(k=k4TBUWB>@sx+^n%D711b)B+F)Gr_18nGcMvJ7>Nkj^Lg609&8RsE!hQ4WvE0&0^fCPYw=%_9=xL#H(UJ<i#VlR;;`hf1z<5Y`VFQ>X8GZZ)2n#V0`l8ckLWdadawpq(y)757+;k_xAhl3&gDS_`?|%s1Bbmyg_@Q^HXZ)>SnWr_eM(s<{e~!Ta$Gl);x-x5?gy{kv1;e3y>Fc`(t4EG&3#@j(p24S+_47pA-0MqoO>xAOktD6BC8LR5%VRd@%U+iM=O)Y5Esekx%BZL(>L5q^nO$3$bYt-r#@#Fc{@ueWy$|-hJmj#ks;9@-+uWD=--S#X_S55121+E;K7C|4cSX3u~qG5t>wSbE8$nodz)x$M;D5%VQ2OZ~pqtd1kHgVC}>}vgD9z)*mn5PrA`<p&`JqKuef$KsbE|ac_Q4L{hqXypHytlHF5Qpz^}fGGId(3EI}5wj7zp<e;^QG8y&1+J7SuNx-13flcnjpJ$dci)9o4ct2Il?)n?mJvCQxdu62)(@c?<i(k}6WR6{+u}rrS>ax)kpC-El-fyuy(T}K@TwW1oXm+tZlQ*IFF!a^T9oA5Rpo&-19t0ob!JF*EBR(5TC;DvCp0o{XSfm+K8U<m1a3#`GKFn%la$1m=K#U8(#d0;{6B&jWDwcmzm!{GWxGGaFsSNS}T~QQ$7X_%p`v5WUYS7hMi9PUClRK<I0rXZ1G7wc(1|j@hs_re5Z<uQFroT-(=Mx^cVjab)8c;RHA*fg*>e3o&W(xVRj2(Fb(t#da;2DhxB6)`5KX!Q&H3`Zyco*Kfb=MJFX@E5->0Jg}?!AIBeSx3Bky1+xh&mj2%9Y*s8BB8pq(h;}Jc<84VP0yv$n>BF7`Hud!IM9<3fRDOL=^@|FK`HLG*wxA&cAxaweAzn5K&9~but@cAs)5OkJ)P#sCUJTS)nf;8fuCfGokCU3s_4(V6e$k+%8p~A1QLGy5RPclXdJ-b+&6Z@005iui2bW3gZ!!LW5WW>M?H`KHrWTPPU&WBx$3iAqvAJ?qsA3fcRGzXl$rSnAzt;|3*i;G7e2jCoJdE>_ssJ`M;c$r=OZQX<$PzAe{k!10NpDXQasv8){<F6txfj&#*56|NOLlR4>0t+)0}9eD;#^<KVLg3P2G55WGZ303kaUpkbaFLlSqZsEn)3F6E&sJ}O6TB|;xPu*kiQrmu(i{~4oX%5UEs?8X3}hmM6&*O_YN;QZ?U*MVR=4|7taDGGXZ${KaGq<6+)=bTs?g&4ugf?t_1D8{0;c%Ceb@4|^Wu@?t6*{bfy;~C26n)x83>lrsGq|BxRJ>BU&2D)x51FND(QGCS<<Pe4qQ#Bz+ApDBc1<qK!JB%WIab@6u;fT+puETZr4Hq}TqQanHlzmlQcaRQ>M#-<{qLlzyxVvQ_{+oCn!Sy9&U|Iqn0sEZ*ZAIq22G?e3N#}BZiUz!c9$kVmrMoz~HIt;l^s5&H{?350@ej-1g|Qs4@7d2|kPN-w6s#rzb_i<}^piXt2{~%{u^$vM4rx|;P9$EP!YZyne|e7ULgRj?PmGs<4%>9*{sf!J5eDEn?{K0^`2amLIp`|>rO8{>gr*VR5VLRw2uv#WDl<&hX7~<k*To^{b?g*&F$<KW!xRooSv`jyx4l;SWebB3k}0@^^3&BfW`#Mn@p&((PMnFQt{L+w2YU$#*F>O*n3aQHM^c0m5HiyW2C1W;9LkL)oeIBvMtF#-&k7s#u`h0#B-<iKh*;j@WFA{aWssB8N9M40d^XSKQ7zrg&1VT5FE+~C%r_wusdyWaFBY<7r1u@H+N_wfEHPM4eb$f~8w8g+XeGhW$=cC>{_ZrV4%OLNM%0NFZ0zDR((EvYQytA;PmhPcFHoXzK*AdtVq1fLuQr9D{R#3(iiKQBMH0yEeNmFvvRQh(Z`pSLm4YwOQ*&5O%jiU3<0>EUO}Yx8h)Ie#9&@t;T%K&?vq-nueAR;#isnWhsjtc9Qv(h!B|{HfjD1Et!AKx>B<e|<EB-?v13?Xw#p3q}&$^97xaG!yShj@;-;t+o`n6^Z--m!c5LdQw-DBCw2JN_-aAx37Ut_a2LU?sF?NHKrKMJqOzf`5iqloQ>2A~}*c_oB3>3w1)#SQBryY&r~8u!l<z#_1<4V-XE0ILcHa>C6k3KCiX1Q`2?f^2DYMC1x8QVBJla+h$9HMqb1oRu0$rB-0{U%-E}P{et-lP||d%H*D_gyc4k0VdE{Ra1~A>794a->ZF?AEE#zi)cms7r5$m`|wpOs`;|kK+{n~j~bnW-BJtk8T;E0+JGxJIyn`K&lAk&Edrx}`DU9Cig;5fl4u=-bL&w;6_|qk#;_OSW4KRkrx=g<G%?}Q8m~UGvW*AiaH4429%W$%x+cz{F3q}x2r7|XWWUi;npm!e;^wuBaZOi}&t`B5s`^kGw7@y~DgKqp%_L9R*_TZ5M9yVwG#j*Ck&_>~#6eQLztiVc*31#TgLUG*t9X6Mt{l-8qM#=S3$8$=L7CF(PWufMps%&GB6$LZDqtB{67YbG&SwFsVK5t?MfkZ%E0lla{Gr1?sL^YS+F*o2If3#DT}#E!Molc>0I}tok~F9+U2m6K`yuJrzvf3qHk|9QkxRI!t5Qc&Y!Zz#i!Aku;@9b?e3gLncBl3T58w-R6$j%E8Jfgr4V>m>H9CNT>oH*j3I_9BXFcF*<_+jUyHEIx2JD(9x0@g+=K6~{XW~=N%$MUHI23q_$4FLKbBmZr{tV$$Y)D?HcA)DK%RJ!84QdvFz&b|#iw^;0lnu98nL-EcQ`nurY#mg{+fc#945^0hG^5Oq64y?kkB)Nw^(a9=!*G&$9DO;KM;S04$E57Y5n?E5xX0!Un5qZ2Zibn8%e26~=JsTp$-q-xKQtPKGuYSA4m@QEF(qe9yveJPf(DGElE0&MsfGsm+!=p|ZRB*7-Db$Aw!Bpicw<U$s2<Jg{u`F*)Y~bj=<2s8Sn!I3nBnELQ0JBG)f;Wogt2HnIGl#nOvbuAt=lUNqR)9>v}(Xf!l;ttykWKDwQ`(P%|_*HY9m!Xo4A!?BwR#lA_VXBw9zQ6uu!(24;)RzV128pX{E|JjE%YyfuprAarD<+%eT>_FC_6U?(_3H35W~L9UlXQ!{JCpc^0(}hY%#hYjk54g*W`MsRA%@rpwuPG{um5nR;9-h)2<G^z?ZQK|Z4Q=(i0o3B-{Zu`KQ@o91(~IfuHbGQ+^`!W`cRlF99u)x430VO)y<xN--`vCpOHmgsiJ6w>`C=oD)^xy`Y;IyH!$Y?!MC0auj>Tc!4ts_&Q;^C>VQM`c_p^`=|CVTItIoQh7*y3$?;QIJ#R3pDQj)rl81`a02Rj*&et&P6qCg%ODeZkwRcdf~cU*B72%c-YdbQ=(g15O33X!ojAvZnOnp_ohAOq4nnj?ftJn+<)Bx8Fsm&jTw!sn}huUW$MTP!N|5My-P=#>6XC|Js`{~8ufKc{~!|T{Hvfms4GU?U=bnEHANZR#2;_8mS@C?p>#6n=%K*dknn0K1c5t}EoWeHVxQGXEZ+~MUB^uj`GIAc&roSwE&~K-U9s4%p5shs=--4>)~}9?(G7FPEp=m;Cr8VLCpn#J8qf$v*0X~(OPZCA995S1GUeoZ9CG;*pzlkdp-oE6OK|<K!q~2=E<~uAr@xC>yK^rIEn|N~f6Jw39>Sgd8wG}BoXyHyQeH0$!B*5pw#cAA!=}L*_+vmSTY;GlD_*RdA0u2D7uuItD?=C5K_fOsu#dhw0{HmTTX0lD3{>qU(DObZ`NJzjn&)beEa)hAW4^iNLujz;Zi+bm2SOCly@XQ~lgEpirp8^*do2Xg+ZeTtKiQCtW*n{O&P@+i)ul9UWn$Hh`8rZ@M<nHk8(uinz=pS$*Tq6WM!{Z19tZr3+&Dd#XDn}RYCn0%dqrQz2MJRVW)Fyn62BJUIeyQAh4H()6CoYAE^tDJojYX#H51C|s=Z81(Q!CFwNkl$gu)8P$X6sBdo8P)t6jT^yoF0YR%lNpGTSOG7cx*y`s?X75Ld6Gwgzb(L!-KVIULDRqb`**F-!w^`5>9sGI7<$ZM4R&qzQk7^a#lHikS*Fmj7eetP?XfHE1uw^EAxKIKn3NlIV-9g@P9%VI(RXJ0Qy%T7e4B)%9F!f6`BF)(Y4@khRq69+3|u0D-p%Yd%LmC7m%Rji=5A22HJmCE>WUR92OlVeiS$srj(kiz<PBtXGTH)@K>YWsdc%U)q0N-(!S>N%O@MFX#p`IYcbbNdWEL+M(@@!BLk^xMZ3<^$+DWH22{6#r@*89mjunL8k?;fM_Z+r0lb}W1548ns!Mx5(vhMvDma7InPLh$AM|wC`B%+pT=$S&QTp?#jAvMM%Rn@=+5JT4}7Iy?2l3I@8mO?JjsnszLT?NNK999^GZ6Ty2wG}8Hin?DS<x-iBQX7jf#ch3Zn(br|BLT55aNeRfu3WzlLl8vYfRC0bi!ZUE*G1#pu1FRsH-aUsY9;GQba;FR>=_28QWt^@f^H)GvUF=$glA7Kc1Oah?!`QYpsaT!cbexIdUfW*aAOeUYqD?FEajKz-tLk(H<d8RSiU$f_tEK{B*iY5c2nXa#t+QI!g6zg4}Ms8Iifc*rahWT`rE2Lhor8Jq$!8q*ERq5K4jj--r0_xP?9@`A_I30Cfz%aKSIyYhsG|0w+Bb1}3%yMRD&_r73OjA&=JP$+q_rC7kNN>gra{j19l7zJw^r^+_Yhl_rjRuPaLC;Sw}n5Y2WZryflA6l*XvNw_hn)&fU9mZ3x{%qRJd(OUVg78(*s0iK{hN)IOfOJdD6RR@T#2ze}H=|(G*qE$r{IuwC-0s?*>97$@i(8t0YAI(@|BFF7jQ+N(YC3BzFzBf7K?P8AYl=f*0|jC4&9Ko>y!yW;&==B;*P0=Gsi4gvOcZw9HhcsQhek+K4DtX#z-<qaPE1Dx04kUyrTaNu_OJ)x2>4!i4WNZLK(7GdX92-5|6(M`-8XM~@1|#Oa7Q3JgafP~JBL3`>SCb-iNy1fpt=$>E+WZL5JU<2G&@ZT$I6Xl9!R^d%_UxGdMiQzIw6%U0E9W7mb&WwH(*%d(z^Hv#{0FuVc=-Av8(VwSg{=LPx<(qOtzY1+n>-A@Vpl&G{Og5D6g1TQsN}Yme#$u4y>oh%U1EtAjcq|g!_8W4RTys;QzW|$TOK#EB9-2KBc*+Dpkyq2u9GF|Fxz}?T#oewX&n6h`}XSf^QbY865WqUs|647!DU%X<^;&1O)pp^PVeq+X-221kAunw4Ph5v(chEw`SZZn1RJUEnK}tz4K~h(wF`guA8m2mqC6V#wJu=g8RMKL~~}-gt68S1Md{~+fhdCHg<w;&M4lAuM9mOwJgOi;-yo-N6|eD_Vf8qgJOl}bq@dMffPkTmsuJ|Lpp~AhGGSfgx;y_xMeOWVWXBWzon>8D1d$tG}gop9w#sCl&%8jCbC5Q#MB+Eo74S8=;2-Hx|&jcqmVg)jIMrJJzg6R1St<NZi@=bHy6;xy)d{I6);}?OyW307BH)=uRPZ4w(4~6!ULTMbHS~;UR$HOCKIU^p@BggA-rYZq&0tk2r8;bdZ)GRGQx$j>w|&cQ?$XLZ-1h*RXR<0%5l0y{O8ju5^ebkS1D|Nx|+~IgJ&~9PA@HjrqMl8OdaH())aw8B8XWS3#&%4BNE9aOdp?SJ!V7K{~n?0V9$_^uM#O|@WOoSDZu{1geStIGU=qWMtFS7fmD%njXifK>u1=<Q%SiaCTqUP-7=S4db@P40Gf>{e21f`0xRCqw8#ZKME8(@Su54NcJ`^1P(UXI?{jB*GLXN4LT$!0YRi#r#(c`%s8Pz)3FIgn<))U3mQ?~$L>J?T(>r+@{|evAAocF@S`wJfmK~;85A8yac17#ya*p|zWp^T+<XZ8=9324c47{A_09(1+5zyGCpw-~SQIJV!sS<FON@Q6v8p3kck~8}g0$ta-*F#&4AG^{+?JzlyKtf@)LZ(abD0q;^g0?`oM_j6jTHq<bFI?5DY+hg?jGCJNmXi^Jmw-q_oIH7ix~tormbqlj5qK|N)>)QsNxd&B2BL|JQurpQYC=UV6`~rvomud~wX4HGqs|*vJwu%U2l)C@gp8#^G~J?Ae-4aX!#ws}^Qrc{s~GCz6-~dMm%6FjfWj>$IT1HcXDx0w`ix|efK5^Gh4U#@PENQ#(p13^m}n0Rz-myZLN_*1-A5MGK(GzgM#wqCp<_3CU?#JT9nw=;v&CI$ZA+j9)y~g%Icsrkj@P9<mdMAVw4jR9`m#Wc%;6ChK^I{BPUhj44%NJfNy-bJ*`v3=tEY#k#uVk8T|Q8|DT5JPTfhpSyE;ZX4SCiI)6?=JOjBy@883!5d#<o#t8E12wu3uQnB;WUY1Y$Qa*#9=C2OVVK6Wropf{=D1)o`a>%CJF;&X0iysUfMTe};V8=06SYMqhGq~>b&X0Yg9_d1?Xi8Z8xCqCT~q^YKLd>m13Dyh2O=%jcFN2{ttAE@UrpLEAs&?=cFQYHl~sG_tY=h8Bzi+QA2Gn--*!Ec5W<V!jz4`HF$5!nl#>kI^P2?&7rDfdVWHt02%NTnLc6`hWoSGK$U%0tR&CHOXLz82R`+<+(~w=H|p_amAU&b1FWm&K`urK89G7`-JoS1pryE($@2%2&h_v5=UmIv^tS|3wlRm$rt<GSakoRIs5~*BG$h2D+ZGfqoMa7f^?aOTRBwT$YaZUzKKk1!nyRWX+|m+qd#($FY=QkRB`A|2k};t_EIFx{B;Nt0N>(Q{!4)vu{u5v?xF0X07gXffhdvXnU2QbIiR;Xp$nHd3`Lb3aB%_D{xj5cNw;hCQP}^oQ@3IC^NbUJ{X@Us6YI&JalI60Jbgeh<%0CnX1y=-N7H>CoU8*VO6On7w-q-%LxB`ULe;&YL$xRh&o8oi`G_Aj0bh0u!^NH#*vCM?(Lic#Yi;cY$PN&HPKin)4vRW#WA|`GC=#DQ>ciHS;`cc2~EC9Ig(b-nUAJ&2Am|hf0f9(Tf*c=uP^*~U>d1r@GsF^n2=P~qLP#`B%;rK82US`C_aCdJnK2sc*D=1K<99zj0D<d=b0nKQ&HlITv&+ECpqAh4^$-fi-Aky&;NtVU1?PX`A>FBm??1~$52O=3>KWwPa&n9p^&sQ=8FRqL!_F8R5r~ebsdI4td0QiNPF|N7K=J1*;@u$QMb`Dm4smQ>zokuZx+&CdQr8)#Dd9p^*@+~S=A5===f1MEP9@<h{+6%VJTOnsKi$ke*WcXvHAV6weQ=70DLcGk=HFOLe<z&vhtcR<^oCwCF$<}cq2<FTtRFysYvUP86o9eISdqsH~_;?2<2DaFh|Ed!dTG=&o+GSg~aZsrWAy~C22hO7@x!BIrscw@)ybfmY)~%2o|nXm??I&Rjh$F7Tq5)_$~FKWulfZOkC#ACi&7PCjpd`^*-=PH$_glg>e_>3H<@IqN9%~RZxqZzy#i5qsB%${Uw@vG?0!<VfPVQ<8@scq0so%P|mG!ZM2o^wl!4nM}?*3X{tZb&X9r6aH000>)Uip#$?}^FmsLF!A8%$&5A)~p5A_dIroDLNT+P0^dNDykCTED)PQtyNHjv|E|42l0qJm+iy;c6<9{=pnZ)2j6R5~tszN{yUCsVT$y^sc7pQ~0#x1ZWr4zQ<ItKmhrI<9tajqkkB!P`0kKWfu4l^sRtI7e37(HfP)T+55R5?^p)T~_7olU7$PZ`WN{31fXWKyAV0dm;A&{N#)Ai3AXN=t4<N@Qhj%d>I8$FLobacCH=V|oOQmJ8M_b^R-?bZ78YZeES4C#}2g_~Nz#!73C6eguPU-9g7U0l0c1#8VeLo7<i$3>vX`62)o_$7y3t{4R?8@87`1doK#8x(u+aE5STP&!j|tY)i+W7C`L;+{e{c^KYll0c_xzi1qI~&~TYulNAv&oG4q9$1XIy=iJYr^fW&o2u0<{pKuK#ezTxa-$hVp>A@JC!}a8WiCkx*qNJ*(n|^CO0DMqOx=@bbR#-Q*mEC05x(rN(%nY9ifb(}_BrC)PS|Io7Jyz)3%NPs@B;}aXERz8}@vaJ0@-xjRlqDMqIT@Fup~osm8qx2k8}9#)hyqs=`(XER-);7e4y>%*coB18s0hr9(JgD^A=9CTjXJxTQD8VL`{6~st3HDbs4=o%rsV-oit>=rIMN4BqrpiSdCjXb5|Gc!R9#P|;56$!(hJ4MLL^PFDNE~)5I<ZFt<=<q_paflb<%p&cb|*$96C~93CXri`VDDqX|mV0a&8Ul8ApD-v7V6RAY_D5^sS{*8sMzt0>i<0h#4M@0s;#z+(f>O=kdu@{Tz{hmYQbqR8IJv^rdc#E0Fvh$hg&ImBlp68nK(}&A)bOYa|P{^JlrUiZn=j3Z&-T?BTXrJSynGqT8L)zG!!rird<{kP7hf<aTjmTks)=AHVlMx@zXBY2|;ioT~tnx*44B-IEn+iO@kRXq5~rQ~$j-_UQ2iJHBBNj!>Z_PWAnjK=56Cm|-h;G|DR%%2Xv08E2b_FC@L)g`?Ls!@7y|(q(Tv6CNAyM|*mPy(AL=;Gl0XP|VW4x~Pia!yH_WGhOMjpcFQ0&vsx>SBRViCJC*NV5J#I8#+;IHGM1Xs79=l=w3(NRB$>B`6!ecz1C0p9qgzy?K!TE0BMGXtunt8qCO@?Bf)}JZfpo33yxyy{BGJEv|=re|DbdPOf78t*v&!iT>^$5$r9jQ?02;VZtFEk4_X`)I!Nomefy#r?WzQ7ho#|xh1Df8x|4CIdxhAAm|y!0*aEjmg=jPd6g29&S$mGf5C$YpG7{PexJl{|wC<GArpn-Qka>IR<_sVv>M|)r)^*z)X)twAiwK);TXME|Y(n!I+=UcHAy|s@7JzI#bUZp2f^(dYZg%Fr_p2S6Sxz3v^>UI{|C162v}zjp%4~f8*FhV<3s8>E7}@|b7vvoJ1(1`Wk}4QO|8VI%O?&(aBzMG}qB7=S13rxP<$>wE095JGH4ydGs>q$X0*+C1%RP~gP<&S&7oOX`bQ9n@7_kRnfsr|!Ab$tYDKZ}m{h9cr5-K)wZ^cmquoW?=@ce`ie7Rx%+U}UDAs(k+C$EFGE7AG}jw<ik=+N_-d#E5#2n;#iS*nnc2728h%Tw?z&|vdexJ1q~JfJ%s@}PILV!!?AQ_?~8iCoX-3E+M7RPZeMQutuw_#fIzL_T6Dx#kiCz0<Cq(euNT)p$=N%1$8gOXhm$f@PWwU|xF1rf;z2=XT+J$6-Mo&_LIfgGC_CjEL(U8LF;<0TKh;7BbLjcdQi)MBD$D<Tx8I0=qX!*8iNO&Y$IOA21IHN*2=1wma<(;r^H5K58hkU$}L_QDv*G>jq_-_~cnc4{Z9SeJF~AnJl|cnfhCvP!s4`$_oNbm@cM|i_C~6m@H;UV|xo>enauNsvhsN`XZ4d@&5xDh}z_UWI#wT-<1xbQTBHdP7yIPd?06mtvT^$fHOd5T&G45%pVZs7apeo8Z#2&6`@<;(wE>rzViX4f6sz&!8U3urTeElDO4^YP${Z8LhLdh*ecG#S$zfMNXdizBnP*Idg#bf??;(=IU6hpc;qwn@@~oXV5z#kMSgTCgCM$c=jt+r@Yg5%{z=Sv3e+20PYitrzlEdHA76y8z=}E0_ar?TDtZl3fEk#GDW&chKwbH>-1Oc8d+ycSQjt1V>9X!d-sj3`B35~*lBpOiA~MI&-`K8rt9=uaKLJ!wiBGt_CR&2lZ92ZINiKKdn%0z9)q9i{X;mYR74{jkX8AI+EGn$blP^Z66Es`$`vD#<!Y*BzLC3*2g-_Ap)U+CVVr<(le2rJyft%U9mp@vIO&<bV5pSMj81h_D<h7QPO}4N2g+6q9E3%3>Pi_x&Vmik`V)o8i)8ScV7xU#`>v!3laT5L_QbeA15L6xp*lQtQ1I&RBSCmydRIV5?eXSa4{?IU}GhJK{w1GZrg*iNX%;+NhIFwz4>w)lGGFA2+A5<OtsIPjDXI}y^8tB{@ig?J~HY@r?Lp#=tg*IylrZ=7Oren!?pR)1(0m|SU5}^U{d?9lt|G&h8ei;~Oj=OI40O$$fn>O>S--p*RCLjL6o~0kO#2g$hr#^^dO?}CRWaSR0x&WCJs(#Kt`fVbA2FxLsFRW@B2T6@Ozov;;mJ$XAoM9W5Mr_E2RL*&^(jwrM)Yrzl#ukpoZ;_1Uh7C0FA32wcmPRMu#nX)y?*1YJ9(31b1R+_q+abESc>LkxFb~M0k?vaz)W$iiSE@`O@ckbHKdfSfXqQ86@wk^-LQ&z<DK&=+%pPc+4VE#6*-H#Mml>$93_z2XK?c6w*cb3IdH=NYY{xAMN>U-dFp4XHp|1=G2x1DicFQdip0T#J;XwGF)yH0*DQ)hV6(7(8t?`$((@)j|CikCA1%xvXSOxXI1cYg>%_^yJfJtx35MAm*P0)!%x`Z~19VvkB5wE7DCj;8A4WlFYcG6_|oUWbfG`1O?0)$~J%ue}DQTVv&7cr~I++RKkeeD5k2Xr_6RZy6vpN?K5@Xy-BP%ta&9(t*eD7aLi*5L;7OY~5G%k}?mb<-l@kGzSc@w1g%4Vu?7fMW0*+h{i5qh0KblWpQGLqa3Up8iAM2yfCht!w129je|^Rz6Bxf@HZ_GJi_ck?*k3XzbplLVhb(Tt4<TQ+C@UXsN#Ub2lq|3|E<WUnQJWX%Mhj0kFz4*W!!Hnt=!So~U>ejs)n(>BOH(Y`KIArQGnng^p6zjJ^H;@{(Fl{|gjR^4W&vg>vkC9AO;L&q}4@NaPSPPO9o#J8{C*{kiGQ0@!|Vm9wI3!<67mJ73-D29c$Z8;&bhyhhvGW?bVwRTcrE!LW{fmG4pc3OH9f4eeh5R=u_6H7#%(6VQT&f2~O><)J=|V73+npSHO;$c1cKdW>ouc`v<f^Zxx^-cB#iqOcq<Vv!s1Dub3n5=yEn_bSr{l3P=oGqE{fC12*>fzMHo$D5crt0Y8vN+hsy@K=3nIUeOB_d&|fdqr$u=BWhn#yjV1xLrz{9F5k^a1x2`-)q`W&N6hWV>72WN7MHCKLt3x2;rE++>yk5rE-LTgsv}b_~@ZnKG(?dtaORPyf83!>1-=+Bjz{}#35vFM2Mo(k!otN(Aq$mIb@HV^!g;EXk7_?O!_VHYcR5yp2?TQ*=4Oh=P57H>ZpvH1WiONlqVok<u>GoR8LOw5Dkmn{%36qu?qFkKLHR+ux7AmekZ5z;gzC=uLm=@aO|s7$(IW6cO-#M3Nf!6;~`Wtcw?NZ79J={tmT9sB*+DYmlaY!<{l{55(59x_gEj;?yYkNzsrO64yF(MKQi*=o|FCVtO86aG3x^qHIX>YuMzqSff;$^J42xC?8D%gJ%+wTJlIO4Jgk^9;f6HECkT6r%db)w(6H+|$p1I7{AkSvAfGT8d8IYDi)%HUW|sh}mDxuLOm2!u*Gk_13d$rN9L#1hs**FNot-Y0$X2x3gqjc_{gCqAWLF_kXgcd7ZHZA<9}Ro6C}ZAWR{l%??6w4)B%OdF?*VR5{H$Wp;Ydu)KSbzMeJ1Dx7yyU-MLATKztJ@hmuQ3(;mH?=UwcFldfA;#4D*pJiRDhQT)2AingqTuCg&|KO<{6<!90o#_90XS1PvKsPqghEOAH)fwqIlqKCRk>ed(i=+d!(*sK%O3rsCxYTn*%j;xebNTDrDq88lD;hteqX1)T%S0JL{OmU!%rh0cVUxK%LH#F(oB!fHEKTpZ=)q_ek+d?;bKxiRUh>BlO;irR9rK`a4l)!#hituRftM0<bGlBbN&l2rYqj?P{Yzq|&qdE?Xj8(Cty+R2M42Y^GRk_Q!;{UjnG_M@y5{GZ^I^00Fy2F;lYGL-Xon-sJSBbF#}aDWCYrV+N_1Vy@`l&7#y6Sl8QwrNBl5j48mn{0TXjOZznY!HgEW(cJyDhd9Y;Lw(m{-#P4k*LC3Kv!$YSd7obyA+G@QtoE=ypbwQv*ZElfbXfINx&w(GO)BJuvpmy=J9$?qm|<~QAyAX6+Xeu8oW<o{sXd)81zOyjlO98bO7g;dP$A@JAj2$Cs$_Y5XMFB()1Kx*(;PyG{a-=N6*&XVPog1z&ET|Y<?ANS_B4ve2;rc>-5*id379YUR`~66ay<{?!C%kG9$$BJn&<K`Cpy;j-FTu6P+oUJmQOL;#l19FOi(xO#RMur3<cP7ibI$x}+3-vnzr4?q&m~o#qUg-us*z6yVTW3_u`dSIk@@Uwr~ObWK|-T@NKb%>S`TlwwCRHP`FOeJ&i|6e|=YnR98*n;TEK#hf2A{?S1d<AAeEmq&Zy;A<jJcQG+mi7W;TU<`!*uGAz+rt<8{;X<s7;Q%SS3fA6S2ZAU0aIHsMKY~?<00-D*J(3E8+t8mi%-Ow;6>hA_0JoZMBp>q!nKAZo-FsoSh~#pl3U}2ywq=3ktLD`4kt^#V!GDR95ZVV{CZ#)hoAI8$7O8DGq`sJF3dIVIf)yZ#Lp&5YIZ8tFAl%06wzcVwc;B+#WkZ}T<`O2Au9r{wSOve$%0i?ezlXO*>`+3xO?<8iWdgcrFDs57yi<{yuM!KzGDKG%Nxc?QK?Na(tY1xZ)8EL(8dlf<1ix4V#gl3a&D>}GzLP^#l0nNVUIfis5N-w-Pb!(6Tt@q(aS_O7DkidYT2P@%^z|Rz5v}7e)iH#nD_6bu81WweVcGO(JGL!*FnRABjKr0`e<39y-orvzX(WIehov0hf>4T}%_d6_a4KhOns|iOfi_)7W@Hs4f#a8UZ0Md#4a!WO>HmRU$4Jo>68@d4)wKjZvTK;ZaoBbC_kIy6N{3s5FH;DgibK76FXo_mtc6iLkSyywihEW%%_a*iK4VkQ2ndf)LVd+7TkN|RHU_xZFht?$jB0*bDjd)*h&JP>u^}b|OmtxK<!Xt)IoJ^A_6jv2efdDRh06oot+$Iz;)@!H4Q}lgVX0%o&-*J@R8*+Zl~;p6Ta2}VcYuoaq^U&MtE78yj-x&8a{(2CLXPCP11Omn9$JP4X7$bSFBocs|1$){<%Wi4{!y=jm3zcokrTVOagoYen$`FO$sIPOh9zMoK_->x6jg4=Ks0g?R@h1}^Q{_$?3)_{SPmBxNQxp?YDk>usRTR=!Zu@y7mE<Y`~Vt!S`3G%RpL*VsWduT^f&2iQ&14k<_Czco*Hv#)pg$qj(oQ$N<oENs(c{#Xb~S)uX>qM3MN1SlNtzKZYQn6zBEXXQB7Exh<iq`SKUjMn$*+4v-X=O*4rjn6~O#a#mM6?_Pf2o%4*4BXp_Ii#NDmrSOkbWyl3Xa&KmTwy$`G%Zes`{)UPCOm&a{yXb>{LbIlD10<rE!2Y_5Y(|f`v@YWj2DH@8V{OMqaw%!e_!0aiU%dVTjL$;g#70Hb{{1v^qngP&c^j-S~#s;@~)7l^Cq|p=kYkRKgT{5WJ`M8Xx6>gu2s;OeM#;c7UWh#e#QB~G8mW#2fYd*-rp?p~5^PF|;+185Brio-5z*_d`g<RQM`x1ApkppxM^#kDqdm_-|5ecK~c6X;?s>u}c0W+-hYRa*9dS^X7j$&|5;?g%)sSAK)-?oVlFVVa{<TDD`T>k*utB_Tgmb6Tgpy6Ig*;v$fo{1j3F+duJe%{@us8!dFP=%0mM`Ii9lhYrTAmo$LX#r?nJ7}ry-P&y)`<9(Y(Mjrz6?O{-Ke(0I?$;uDL&`q<2?ILOxeVRCiW*nSlr1xWeZV;xwSZU!S?j2Vo4nh-rr3aCcG)oM9>HEjIs{1_#);L^IruTyn}|K^e?9Do^en5x0veuGcFu$9VG&nq@k0ik-6}*nvsLe`B+3xM&!AS*<~X5YcjHqS(v_47HbbfGbjLBPk>2hkmJY0}D4fWoX?VVLw&la+2ALYFj^QP{tp#_P>L0jN`fY&Vf{QBFQ0TT~yvYA0$Er?+xJ#6!PCXsDjB7j7z2<ED%nth1Tt?9<g80%zA#LKd6dfA!`e6G_*w`H}?KPq^B(&gTz=Bzsguc9BVpE<tI)2Se9XKxb5?9}*Uv6Nc@Isl%fn{nvM?rF=TA9wKB91(%r_AAZfP&GwobfrM`0kMIQAyOV${I-*1zl^m>=9&57A%VvlX0MQE-V#sj2D@0r!n;1fq*gqF48d@l&dl{pOcBMQbw6%8#+9R;fvZ-a6%<Vv@0pW5;s8A@PU(P90Cer15@2tQvhr4_S)I(1`#+0iAdT!-RQ}y-t-PQ)hP|_5<2p$NqlZ30Us8YLkPx()ZIO0Jl|_(@9{~xbG_|^3U8zny~oq{WS5c;lCHXBqpY5%L>0<%xQV$IDp9_ptOV$QRQ0sDnWw8eawVCvm;%DaR1kx3rmaf~ULB#FQM?1ao|gg2=v^t$b@|#0xw*A)&M{pgIBIS+jaq03e$BJoiPmLQBu(=7nzm|Ck}x|xB3DgDI%Z7_M}Sc5-VX|Pyl?JX?smkv>4=R;8x$p8i_++x4Gg5ZGSv>Z=4V|cZH)qmRpAeCv&h{4T=l2lNFxo*0j})WSr4i`PI-sPvEz9(_7@9M*{(J{VR%7G1>JG_xjLd5y)eq%1ilG73GL5sguE6*wt|eIJ;D}%nUqHnQxp{>;b2`dcn+@?cP}Rw?FHg4pT#1OfbeJVFrI+;VoTWE@jgQyT3<$IVEb!at&XWjhZ+w6`1Uc%v#_?nn6ee_d6h-(-mJWa81{YDo_R|jOEiAtXs&UD0^Fux>XD5l$N_1gS|QlI+3^_+a8mBE1IrT52vhcYPvRns$!WdL%$F{vTI5X!t2Cps-Kv4W##{3<j#P~Rm>fAuV+xJjsh&Wb+UKC}6U%co4ux|+1S^oM>aj}LRfTLbP9;QA_l<5z4dI02VWE|TMc3};q_p*C60{U(Sj37L<#pA>Of+@~Rf=Obyg``q8=6}3b+mgsl*pzKe+ww!^g+;N2I5^dreR3IfTL)_)TxRZ*-0V@=WT;0XX5uJEt-2-zDcIh+RAyV7EbGRLiyK+7d`f8_@0wsvlJ7iOnVGC0~Q_(^~|f+mR`)|7kA)VeN~z5lzz*6AT7pYqO|a|+w)0h;?LFtd06N$r#=co-KBWntm<9AyXA2Tb&>BMBy<Z+ZVTl~U+nsJ?HMYtjy@?v=*VJ2z$Dt+$<|~ZNw~2&@CV>xG1Bv_U&J>`RRE4M7&@RNgF`6$E;3%NBnZ2g%)@ZC>tdrqHnt!$EB)DP`MX-Vp&C9v0PjWP^->ML1j=x@HI<YmVO7Rrlz=+~{2}=L#C$<hz>e`T_&56XG}#0#z;1pcn^$p>23BSD6Y|W|@TG4ur$Z!=WzzINO4NWXXUiOb<3Ic+s{Vsn)#;nCxe%>OK^z>=G%&aJoU$XbHvUMo8%bbCmgWB8lZ1aMWmiR|iqZ|k4VwOHeX%@vk?AwM=LEAMPA9;&J-t_vUQ28@&hwjS)Q)i?o905z$?i*--KOpiM^~KyyW!;c0?03|#EN)Wj&SmVY+Y6r8suZ0(gpUn%qJB2E0b%J!oEJB+>hDf`m0fn*l>{j=r>b+0AFq@ZZ_+c3j=mm7`hEqb$6PZ*Yz6ZDG4Q;aAu6sPP4pnCc&Juv&U^5XXj;dKs;<b3v(l%nG1gtu`mkuk?e#itfDVb(#QwzHDj%v8i;^q=E`YLH^ME15QzgOYyV)aTKwXS^c^ue%yp!Qe|tj3>(s`QaZ5h5%dy{h%W=eZ;ON|kyh{=5LS88+E<LXa9KqQcl~1VJgP9k6P_4Y&F?QK6c+wLtoCO;ZHNYCL>LgTr3UIR}I?D`!lh_<}MQqrhP$z5t0!gV)B<68D)w;ZcBW7<5t6=ExB2&#B`Ma2T1{<hr*QdzrCz<>Y{>12-c5==L3n16Z1WQ6N!Ik>+t?pJ%8if`g6YxpWOh1HR6}`7ylKT;=90TpIFq~+l_Q*h~PQXPzNJJ8eZ;=%c<}}%htE$L*beRFi(#G=-{4!?E_Bob0Ux9gk3D1-a7(IUwjhtf-_qK^yMX6r@ZBQ?EF&j~DWCWk82@^>f<0ZQljR};9J}CJLuw2O+YeB@t&~@rr#=ANsj~x_A31ZoAt?+f%fm{Vw#~Uz9C{RQ`YK2H2p`0n+rErfmdQ{#tsU6wreslU?8P!j@U_`{bTA34Fs5+tI<?7mey(+5+scX0wz|O#R35+^DU{@{)*xoBPzv&&!S)aSbWz$@aBusY%{^%?E#CKXUNOLb$X_4izF}i=xYNkJstmf8>V4r#_%-WAlz<_}jo$7*(n9YfE^<~qzvW>VL?!+%h9F2f0l|pl_7EL4f!8j^+B~Xi<eGJP8({p%)ok?{Gcx$Y!3Uqr0TR_oMEEzH6p?v52{%IHP6PG`SjlZh@Kr!0kt}4BG{zVs|&0iMBqNFm*+$%BnhJl^fCzBNaSwmv++lG6pRxB6y$`1sq5`=c0m<pEVMhf-Z{B-3mkq|(5mb~1wikI+5dn&wcy!m~&SH5!Xtlg6ax<EJKm?@_iS<#i=D!M;=av}+KysZGzx9aC!-H_X2?O#YraHJD`qzYLANMdGLQ{A-^NVD4~>uyer%Oz%XlGr>bVPReI{s%s}5T6fj!K~~)#U@rojNvItXzE?xw;?!yK$hL1ixx$4HYV;3`*|w$g2i>isVQv3v|LMkq--D%ndOSV7K2;E>4A`2f|P6vV@X}SO9QS33(+gI*;ue9gyHfOA3^_h9qW`hNXNG(SXDMsPvabcX4~cx|K;B@Lp&|R1wuH)hvi6Vy-JYFUBo3r7Eq1L1!z_Qq(LUcd1Jy&g@O+p$gXCBmfzBKedUjVxn)Itgj{-^Ta6j~2OD8xK<tguZ)gR0(|kY6Hn_UaZ*UB{bC6p0aVp}<o&&$*S`XRPQ}2qQY~MMn_nSC$Vy*VQDVMX?(K5W~OxHwO<6%OogX>+QuZ<0waYFN+ETnnLd6qkL>tw#Krs&@EtBKM-n0Ig|V7RHHz+aUt9koFY>jv(+KhJ#7(-t5RqY82prT^$a<5V$tgKg}s|GM^3>mlP9!*jEYb?}irXxN-M*f`ciTuX6b-f#>}6UbC&6{b2i)lilUyI=5dw3WeSnx#34bXK~duYXIXZh$;}c*%r~t;9I+#q}f`<3#8)J85<sYwN)&fKvayHc$!M%4LEHk8&gStW447s*L9ChiN{2tAmgiz<;(p82IHCOzz!@wp(SE7DAi;jHeP?J-JOGjGQ7x4WY)FFY^oGlR+NvQO@wLb@fD4>_-V}tShnGiNC~>j@fcE)yRPsikRAj<6_8dgBl=A+|OJo^V_@Qh?fk=+5SsUW&4HuFDS}Yor;HPjmRhrqOBs54+_5eMQ}p}=v1U?9jIINr$R4*L6NmjCm>CpVkJ^=cN$$eHkyA!tJ2b^DrjyX!bzb}c2+eGr8|xiDla@|lp<7f76tO2dLhcmTsKn7HiuKS=d*j-D1%|4>Qlr*jshK4e$DX?3J5dFEr@8#i*7Q0+J;Yq?mGbx*$1gR%SH!(y+&Ppl9{Jm@c=|FsH`hB-0&BW6giP@{3>w^j;sYOu%!X}kU_)3PDp@N_0a3ye)UVCYvT73{+|#)sVV8K8u_a$KoOlF+rbPQ+_NJ`TQJE@f+G|amMjp`XhPW8aXHqcwy-+*zR00y4k8vQo&IN<y*`M^Q^=FVFoktGYK<8GpjFQ!Uw|QN9acb04g=y_3IVR}2w(b|-}BQa_^IY|$EDFL{+e`!`n!-Y7dnlv4&t5oCmfU_WY{77-2UW;l*qmftc!Ihh`C_3+EjY9en&Ax;Q*(5#GKyZs)+Vh=<U*d9iE-BYofetn$j9vQ!$SP7}Lu%bqe43z`T~1Nbx<UkA6NcE~DrKVno`gS)tfjdk6oCgdR=~oR;<STwn2KnioG9E!*8#nxvPVzhRq=h7w<a4wK2%o8u(3|KV?K@2RS+r_N!RI|n_i3ia;l4i}XE4^XoV?S$7vdQ{tg^}ORqP=U4)&r_GlWYxpC{+Bcd^|4!peqd(+%@&IbHmGdiia(j+;!LQ&kTazAgO78#(um9}E*zG-t@2&3B(9T_;{0JVc;t(ssh6`CE>OHP&|XDd!>!2`7^r%4H_Fwq2MUu!|0`~r8=U3=+$TZ25oO@1g(D;IPz~G3NI?i~pfp@iqKNR-P(4ra4oHpiqypl09=J&Z@o<11Y9mYFr>`j|aZ0z~_2cR{%?e#SEs;`&nm-$>`>qKzn1)!R-C(DSy2hmW`5zE+N(p+*NjRb!Y608slO>P>9YO8mkHu3dDOKxV2z&J%a}hzWMx1o=B&RthX@q9M_eqSqBxy968`D|T&|bIUjy$c5r}c-;M>vuKZg|q7Z(|Ys`f~536XODLH&G`6(U-89^p^UP>7c*JksRZb7P<U<Y^2>SdoY$)3s8>L?NHg?M)!cQCGaS$gcmIUQEG<oqhy+xHqIyjG48C3g#~K8oFhguTCt|vpwepJ%Cs4{UuHArj37j(##pSd8X~aQS&ik(2Cyfm5gwGz#guEQ-8Q=uvoK8<eMY~|G>x8dDcl4c5ov1uh`YNdOrJW%yk1(MX1sp7`!qfBHq*^iIni~DSPZeWV*gtJIs&0;t-*c|cuYP7c%`=^u7KXj1@jtA(WjFJ1r5?hmgsq|P5_`+<N!7KTu)e(Ko&`W4ZGRV&u_hZPJ_%~?`7w4E-#@!w($%mp|H{Cx{Jm-j34azo`Jet7N{r3{n+gddZoRM*VvBY(ix3>I`&7^MwCIKy3314^*<ph>(mx~qSIpb+TiXA$kher5$_ktgS4Q%N{UpM37P$n*kmy5?K#e7U8ceU0KQ*kI(?tfqR*=t4uNV&-d+3Etc+JC!S)fgq;H5&eK}{-P^pT9jk{d!!Hpw5$lgV^phnlJlPf*2pE5!$Jc#2$LUx0Q&G!A6AhZLfZN{o+_K<+k;3zh%K+Q9f4OT@Om*)WzWwQ*?6vTuf1OV<hlEanc?>Wl!0+Ba>lxf(xOIfkH_UWq-DYf>ce8iD117jaYwttQ)_+n6l{$RP|Uehg(c0Z_=yLNOFXJvPIO*PZ1VseuGo<I-Cy=NSS5j-^gxsq#iK^jr=!Z~`xaeE{~@Q~oCU354)jhwB$_;lK=rbC|M^^f9o?363D1LdL(ZQ29s@j}hOPRlVEKhiu;J0!ntF5MFDXHKa30U>kR#gt62u3b_^Smj3#iUSS-E_D$!ke@Dusts{15S~<}i|*=7YJO*N&y`UTzEMJtLPiF;y8iwI^k)S(<_Ca_lJ_C4`HAD!B&%xt#0e6sFylY_I46jjX~8&}20s;iRpzvsBBfUS@(TS@Y}>PWnmOqBtziYX!(T5!o5!zw(&#oygE2_>6W(JRuKwdH^-?_g2V5D`fV@8OdIKXIn1UMS6Yem8e7I42=DFMQ4Vr3{svRZD$b&pm-X^(8h1b*~^J0qOEbs}d%fcCc&AI=p3Uk{b8X;6vYr61A^-Uiwc0S!K(6XX)&v+m-*CliZ_^A`q1Qp{)Fs#h4@BjN#+o|c()QR3?73nKkh-Ve`BnnA@wuUTwgvV5>Y5n1TDvtdH#jTGzQ^xes_5NAoYNqFEtEaMGVZ-pdlb9{h=vDl+mj<vEs}3|uw%zM`>JA7SP}JI`l2H*J_-29k?8OF=Bq2nI5C=J5D?b>jp6g#6J^Z~Jk7y%b#y@JtfALWiz+kumquF$rxo<@vq}#A1#pK?<GRHi0zTa^I!2WYr_PV8f(`M&Q7JNorY4$s%vZ{r+I=pi{OD#bJ%~~<N8Fu|w?fP08EeicDK-7UX>P?Z-2*qQ;i|FzY<`HUJa&N+5?hNtVPu>K9?#NK#Y*#4fEhqNET?1*(-X81g6$bR7BJYuh%?9PUy4ur}1pPdbvMmN&`)YsXG>OuKVn8|q%7uxe7LpD*?bN1dPHqlE7zzdej8=8Qr0cJ+5*d+0#d|cI743WTMyfhTtOikTIy`^vFEJ0)P#p5`EdvDh2Vy`MvKKoO*tq$5ajM!U-GWR%)&+fkCC2_J%sA6)oVW+h>{!={ZEE?9F*3}9sRDfXal~#00zOqrdUL+H6<BoR{2zp3{NwR%xADnTmBt3_tz%q+tAtobFH>aNCuAw1wkb8y!G7Q?TKv^uCOPAbKU;WCb<i0vTKidc9(q=V;8aH-7UKR|YcZnxBZ%Y*4Dw)3MjwEj!>!ba+N|RObK1xp9Kadf2fy^%`%s<tV){?X6a3i~hICRv!91m&!+ww-Vo;oBzSOFmKnjSw3Gfw%zO-gS+hx&C8zP}!fEJgVtg*`o14Z7~qSqJb|KyHkKKgi&_kl&~`6g!OgJclF@V6lPgv%=Dj<J59M(m5l$Gg}FZI&K{OrR26XKsowUP^@&SlBRLuOV@eCHa}m>ypJZf#*s>a!|uv=;L=FlQ9Ei@|Jc&5!IY?fH<st`o<<Q&Hu0hDq$xJC^kd4L@aLg#a|+F$+x*{sU$=O2q;t0z;p~90f;k1G6j1F9wMBw{iXWF3*zulI@Mh$mLy=1<bI0R3x;7dd@4d0+W)i)97Aovlg0bJ;-^R|><Cr3PVT*s<qamoMRmXzWPhb!F4<BE2Gr1qUtR-bYrFw27n>P++RjL^bA*+HS$AeIn;{?#;gVS#KxjQ~9}%g#O}KrQ8+*ca9Vn#b-17sToKa+e8mbyIJ~q~1#2P~(q%2Xyj~wyE(K)#kPlj&4+^3-;C`D<-<T|t1s#M>w%>>5P!Ph%B{!_Svh0u~QpRu)Dof=IJjbkix#>t#OTn$-24rC9#OIUxP3Zbjhr16J}q10phz+8fFW;)d*OVWGqimKl!4Tqu8-z3`*RKwA3%+DYI8TosR`3=M#ArAsU4lr(C94@YV{lHfxpyeKTi9yO?KvawlLHX#}m%<zv|79Rnn8AlHWFq5j&EfdQK@mF390V12HL(qZM<o*0w+v7CWZPASaAhw97(;ffBZhuUnf<EmMh}0w0&pU&#a|dAZh7dj?$?@A1pHM9w7K7NKO^utH8XdDQ4CEOUye$95KYhYJu-%(V<Lcaz7#DjkLr)EeNYT~JDf&=OI*ItEyEU_Dr^SiEF*zv>j4e3kglTqJm4%0(Y6=-Oh4u?YO>O~ydDJI1J`BL4NgI0H%(X6Xe*gX{hkbG^hdc9zovUqHdg{ytD~`~=9DVSfN`NLrLPo1q%7V8Wrm=MB(dyX8@7)C{N#fgG2-cZrZ!#g`aO>=l+PXj1a&Tx|A~Y@WIC1JcinpNXv#*2w;z5Z?kM!b$bkW%X#+@L{nhx#NKGvCvq9|;Q7ICcru>Eb!237xd|u{P&<{xvH8bv9dGR&R(d_V`RK+OOeRi;`Dgog$1pF7dt$#c=$zb~gBYEtaA9vhs4(UkJ`&a1F{oE1i9_<ktg1IPY2NB7BlDpXVY5I9<tY#ism1hGCY!VA3$o48m^|fCmqtlL{P4-SCZ)BQ<A&H5{G%&Xkb_}OZK!#x;5M4kwk_(^p{aN9pR16)4EdBID2<(rVN${?=4H+^8Thh4pz<=-4shh4dkOs&4Hl{k_@x9e7PHC?0W82-f4>;Qw{Po}W7g{h65_&Re>LMn737QBju1Myfror=K^ekg&zFVvwGw=u02*21cH<pY6mpfnV^?-ZUA*u*}$V9=<<?ze#frl(pjmiSnX+LYph{~6;Xp5zUvw#v$cNio~HG^qvquIeEf@_Vf_ENHss?>EV=hVF~wyvmTpf70UV2Brt%5!-;O9!j0u_e`ND-T<ovu*d3l!#SjWG5w1OuOpM{H{mc8t_XIa$wpCnoOEYyPXKfVy$ZM`I2w+H)Gj*le<H?&}o$^{>X#Bq=kI!6$b}N{Z#w>$RN6<V1?;IwlBTpj1ABwH{As_oIDqjs_fA=_)47PG&^LKtl#}8v&S`J%iE{M>dN@Ps<|*b+nR}F)N56r>*_5eGni(pe#89oI*d*Bw#9ftEZe21CpJ&`+t)f?qF%(%YqX+K;x?FSM>Y|16N1pSw4H%Udyyi9F;j;7kI!X(1vmc@Ojrx#E=#YxEVg7}ndD#z)C$(txhWV{n7qW0@p<R3-wonBfB6b6;X5O=zk?M*FlMB6fUNqr-lUofr5@~~4w<^$)CmPpR02uXb&!i!=F#QS!W0YVEJ>L0oV26<;pl}a?%dp}chXd0Jb*XI_vKyy?g(k|C)xQY*u5R$hqxm<-Z_yS9OE{b``OukM57KSIPGr8Ed=`3%qgy35sU)TPH9KsSSjhQj>p82J!DhHfcBDMv<LuTJbnC@h<jt{mXZOML0Uw{wT{4Hz6IxSRk8esn5TXaANSLOHnBSEh#_MhIbE?O19r0o{h2=@1Hiqv{7%sB@?75ihTQRBZSZ{mzTMW`4wO{7tyc^{?M$DpBmvPf!j#|1xEd=(cTQ%G<<LP&9Y_t@gXmn<as$m+MRU^|hJP-9P%-3qAozHGu4Tz8o6F^b!0OwekhLEm=+1e#bxb(zQ^>a%)&pr12#=DH5nV97J1Y{HJ;vC|(I~Wm7~<iS9v!(O>mU}SFH^a9%t_kN&+&_wQ;72RMK=ds6f5YCKv`Ds%j2~dklRs8o8&R0DAcbBIH5n_n2DKU94x-Q+gz=_093<9nF7GAJ=?W1K#WtMEZvpU>_aES=qiI##`+o(R^qqk-H{jyo)?{E__+1xw)lz^zQm?cg_#y3h|WX6q$(-fyneJx9y)or1h8;4JoWR!F_ndVh`VRbjztwhL%05C71ENyk8Q7RH`iG{wz?irxTp|Z2c21>IHZ8xietkM!U*0Wvc7B=?VKWtLO)6rta=HtYgyAMNmEXYMjlwnvl7F~EXLR&mn2$BWb0swCt^SpCh0(WDw)lq`DDlxjPQ+E^`d@1tw7>aFIe_{qH&xW8=B0?Iv(s)w7E5dRV{KbFf#JRnd)#}z6KvD`ZYb0-(%hB_xEV=(N*sjSNsP_RxtM*bQNFiKxqs2K)a{kg54}gMp`in2}f=-0!Wnq$X)o+h4_2<9Uw=3qPn88Kt`8#IMcsM@c;^bVdXLhc|6ih<{q#|&E+LrcZQ&wsU71#lUbhm6t#XF`Q}rXO}=HrSKySp$4GXTk|p}8F;hrHD6LFs2}&i)@&y=IF)Dn-P4qFlWyU^bg|}p!h+<(Djfx%KYCP>i#?mNQTxN5FOY#TOv|MWi(?y)SYnrv}k^H<tseOYqb?xaM5kL(89YK&z-IjqDqR_1OJ8V97jY^Hf*c8?j@c>n<s?LR6>h2s8cG`<9(LwA2SryTvt7&Azox8ZRqliO%szHZRMok0P=fwYvA4#s95^pF9;Z5W!3E{E<DKNh+wnByw3KTn#WO>8n^QRb~bN|j26j*~UPN{V2ADEYR34`q{sYv{|*`9_B4kCpjn>3IlLCi2L1EItt7y>a*&Zo~kITJl=6s&+kqY6#32QYU|0Z8I3P-)n*xPWniv>*s2F+cv6Mh+-}WI6_N9NX$^Pq@J_*V}BYDqWr*3l%uZ_0WPF9|56@0=eVPe#qadN61q%J@y+dRtgaQE72hvOc+30s@$W2@Da9-|Jn}3;v!(@Fb=Ra8yb-)Ev|2Yp*#lZB!hRry^eivowEz^U(;>Mvee%%4v9aG1P5B+w@wb0IgfC-PPGNwNL*Y{HY{%YL{yN$rzj3)A7D7yk_4^1ZPzUEUZfv$>3pAa+ffR!XwL`qL+H8?X?wjRbQK`qj|t(b0}z{fgVQ+xX`IXfyZ7;loziTQNobc+Jg6L_5sR>a5)LEnw|Gp1w<Igb!lnD#l-|}^e`QS4h*}x%vd}HD?+J*+O}OcP_4KzXhBc!C{OuFtXWPVe-|>K`^vBSPV_^f>G{Q)naGBdel**K~1ka)$wVefEASu`vTH@%O$`=@s6eK$F<3_E~g-C}>Di3J|fmqyk8pHq!8tNUb2bqi|N1)Xpg+;iG*K+dA<tce;(V6OpF3aPy6J_b1tkDbw;1<1BJmhB)hW9!JvjpJN=yvv@MQ6xp2oK->AN2-&_P+Soh&CV16X=k~G7LTASJ6~~#=;SxiI2{r1k}JC14to~^4-L8suRPiCJ=CCTj_Eddp>$Fx_9ws1KcV?5*Tg1q!kET6URqQOA&JTj&%Bc^QEV$E(zbs)*(teh<)LgWZhR3=Pn>5QKV7;>9y^ut@i;#6^=G1&HiM59+Mc$)5@u%h!8>2lk_ukVeO(1d)OjmqL=*dXFc|eTYK|cL}6$jEtXJ3eh<3b1j08@_1FrVDYX&0%i(*$0Teu96OmcO#uBsxosd7Ydi|TB4VwM2TaXpRCEQ|)gdfm)XbW+gt6qMAZ3&@~7U2F$C{r|}?aw3fv5S;8xWO{Rb*8mnJybe0QGE31X|l?*>H0Xd6>4e)&alWQ%<mo?XHLZmbg!(Ovu&y9v&dA%L2$8!sTuhb`8~@2@Tc5Yjm_ovMIXD{kG8TWPb#MvF#&l=={Y{{8b=;`1@(;0AVHU0ih<hN476d<V+jmy8@FQ#CCUeN8|=gqH9-DGeAihH^dqqrD_pE-WEaGsh$!Qubw8W;I4tta^SvKV2?+tIyoW%3VA{s0gu+&DmcN)kWA(*Cs5cweGV7yug%T$~2CLOfsKA9J7>obtJjmddN=L_jMAT6mBeJm^zKpkf@8DKKxZ^&Wj1X2K&^(ZBn`z=WhjFtl%|?+^G?E=w##R!Ffh%$O9|I&v!lW9NXl<dQ#8M!y`#|yHDZ^uRfpW8?3Sjd4QCxUjZ(Tn5X*Xfni-hXrWVA@*NhPvjSR|4AMSuqk?|9-qbix!NsD<pM5!wG3*9$tY5;Lsd{48%QG&@I3ZA_(#u)P|o2IPbktFe#LkZe&s(e^d)$a1v^w~zm!7~+XNDI3wNc6eCH?o6QhJxx^#S%yK+W&a4^|I64N&U1$>Ne+l=qsgKYRbaHbD1K!N$*2lzb2Wqj8M`2DA@!O*=i$~SK-jZ+dFsh;ZKYRcmd+3w)9+{Rf!4!3W3_GEVfVFv1>tLSQJeW;1db&FTs{Yw-so^E?OQNiVb{<e^ZWXf4KECgG(-48l<GUMD`fzbSWXll=nL=U{ty-OzYZX4`UEM^PE{9ef<;LY<N4nf<|NE!mMz(d1ohD=uSfYvmAAC3`Ka)Mn4b8s{^(rHK$kPna@|wV1jLl3T=@8;c@}N*_<qw67q5E-N7qKJYyOQ((|`<+b%#2%z*N-`N(QZ6v;Ys`TTM!t4c>nNO7~$l=2*z51?Rk^i3*?}q+zi<bw*gkwj~9UvL6#5b>ZaMY~8Mi74U7)GDCdXhDcth$6%xCz;UhG?d}|uE>&kJ!am<B8REmsV*VO^DdEynk8pC3mT~*UU*hY&f*Fsz0zU<ZjDY6qi`+%`8QW3i0r)NIqOpjwB14qp)Fjk!QxaNE8CTRrC8d~er7E3?KLTT}Fx>v|`0xI}*{64Nd_+31JutzX!bRe1e}jOC0-i~1seY|lFb``lP^m(Loxfy1dYT78uA{sb5gGs^Pqbo5k$6+{Ir0RU$AS|&TDj6=NAxiP?0e;g)ip9xs7!apOUD#;;$?jY0g7aPU_O}zJ%uSep!tXvr(4n|zza}711|dYDhM?hcmJbv8j$Mm{2AWw@8Hz(H>^iDvFdehf6JJrj6=qgW{*WtsU+`g-fB1iecV8Dw?^%5a5#||<vS6Gb?8@%?||Kw4@kzQ%KlUr0RN+5#ui~5$G~z+?CuK;XW)7bkB-*j{r(_B^-!D>77?5L#Bxuna6bLgEvr5jAUULziIZ!d+``z+W_(cTdzH3Q@XSEX@eHPuepi?fEq3{Itq%Ya@tt9y>1CSd7Q~jta%m8+kiEKlaF`;y4E2O1@42L|6ArXh+WYpm)I9DdSWw?SVQpX(hguSI2s8N<6%}+aAHO<-QULr}0_ZE7j}&#vr;PXw_Ui)OoJWsJ9yl1@YVDqP_d|Hq=1&j{O(YtayTkqZk;Ptx-<sG69s|>?SBoL;Vodaf7r0Ls(6ZmJc@=GCQ#uIWNNElY=&2X#b-1dto(e#`rXImW%vW9mmFpYOoi&w`tTbHcf{#3>k|{a?eI0VlIKl3B1VYi~?=1|=&z?nCMhbS;wNUzydYwe{3ow495&43C>qkG`3*cf0EyVd0J}+=PzHnFxFZcu?9T1g)tSYArg#W1wB-D~al2K&3il~J6!&z~+ruI-M;q@h<%~7&iM+T3IkR(eSI;{yT#*{F-g#*{f%&~x^K=b}87&Ou>Bmx4|w{;zk<f5YhI42)3Fgq=mm&Z!lH?mnv<dv~#O5?W=c#V!Gb<>W?lA~C0zPRVH)X1pCBik<>gut^LME9siPxCWd{@oA$f)3;}EcrAt0n+8XA@FnVUzLq(u(;Ld>CFJK)G9TVF)^@>+0?#02hb?H?^iNTDQzeN3C{)w|1&1--?cz=dHfKDjMQ~TmwvVAnyLWYCMN~E{XR7&Omb<eu4Q=7s`LgiIKery3NjX*A4LmRCo<4I(Mnu>?m<nEhGh3-9^C>Z{gtKrfugSH1&EYBmev--xnXZHZK`9!5=rJWEIG;pnUVf@?%)a2Sk?<QxH{UDz%8p}OWPEV6S{2|2##-6&1N!Ywk8Wq>p}OyE>CYdKy@1BVGR>)coSqkz@QlfX-?mwVa2u~e9_~yh}Xlfl7+6iic+{;+0yjlZxoePt*uNfLVSq9+}_A}NEOH(zF74$79^}GoLC7=1_~2=GCSIYSAC1}?SNrvM{clUm<in!8iKKE7GY+GE<IPJs0+G%u&zq;Aov)dAYb^1yc5z!f@<I0eR5NHdm#n5M1;`9e@w=w1Aq&w*K46b(82<PrZqer6YScp-xM{6fC{k+4gY{OoXA#;rZHQ;rDY5A2v~^y8>LVTQ5WNU0Bz^?co@5;K(oL8+_B*`stjlgFwC|BWifuj@ZDF)s*Ho!#3*d{f<BP>{R`7~5)@Z2W<RY71i-cYY|8#B7|0wBk?_W2?y;I)X>>^XhcgGep2`com4_Bitrm)u?J|GuqKXa&;DJ;0VQj2N&p35Z(5DJ*Ns((GQMu5Qu~x=j<unJ8y<ZW?f{5XII5x!PnQI#oz0SDo$yaE4GsKDvEnMarUr-`7SL&$OKE@5eq@;;NlH^A$9DTq$+&t9_Q6@cC`*0@e`kXX|p{52MMLoqA)H@TUb*#Klpz-}>J<|l$?m{2;9W>q;6;|!54i}%pfic?qy39esI1m!eUUU~bs2so!vw?$B^izfDIH>4anFk5R^MX-_(W|`A7C_nle2aOo{oNOZ10+DWT4F#Ouf@q^0)Es}f+Q=~{CRH9&ktlj7WCYSco(vZ0Je9+=S;i~MG^Yh6XPP=aoveC%PI0AQO7IMWXSi67va6g69)&Xnp3aB<dC)}Ii!|J@i5#{fM3&h_n?Wc_th=|xAD6~_8|zZQ-Kf6#3|tZ$UYB<wZZ)0y-ffVEGn4@fI~5aghM*th*s2oV@*G}Mm~XAg=+LqY=|r-sUux%m&!j<1%;f49FX7htLD-LM?A9y-EQ3i_ZcAZ+bVj(O;E0*X$u2Am?Pbk-;L+qT4U{l_~B614n7d)A^L#|F47*`%fOg)+Q|A0^PLFj5f_i8J=lGOF!U%>Cz+D1lE7)5B)MVoyrd+gf8Za=>K=FC*JWQFJ;ASxLq$?*LvhvD4Z-g$Qc<?;p|3KyE)<qm1gA>dzQ^pI)vzxqDGA&+-L3=a`=+h35YX%npd(w;CJX$OQXHMMb&PDzWj5#T5S3U9E^kQcLvjC=G^?w?Lf7^DQ5e?~2EbuVG1^eF^k&=<`Z}?3V7d@YT^*AoqDF)#7$iJnF5U+l?GDe~a5Ga6>1Z*wf+M54^30Bno>?Pxf{0RNNV=^3wuop!`r-nLL+ATvV=wOY*e=bzY@=NO`k0k5*Met|5$|Y0AodEly7y6Lu7Bp=lf!T_075`q@RjTHTjqiWFVNrwKJh->ZZqXa`Hl=4vhGTU2-O(Ck1EzRt00bIe*>n+3Bh_@RvKMhXONdn8{U<VT8DBe0rQ?Uqr|u90^TvmrjI&}A!J&!-kDzov-ARnO4S%y%_h3E5ouxA4+%#!P!KY5ragv7i6~jJ(KSsoX0x8OjDQw*N-=g%rg&)7b=g1fr5!)dObTtp+4GSt9cR!D(t@;SaxUqISgZ?nM;{a5>$kSBuIp-~pY+69d*KZpomKxSrR1PGiV%1=*<nLIT@EmtcNw|B_VUlCjyP8vnFoIbF{N5*sUVHukT@ULk4C1!U1G9G?iA*1JZTBwd9?p?XCsuZHyvLDEh}|tPFoJxy;X;Av1QTADD=095WGK{P?)3r3PZY?745|@9gP%UvsV%~N0U^kVrrKDO{&~R%pqM&<l_ZG|L(4~4y1wgh2>g3dEd@s<#rq!QO_1i+LXU?#6DjQ335NL^hU&txE@}4Gv7gpMcc`shdprx1N%cHTkpcsN$=smd{U=x*<{8#w<yawzdxj!cP<13rMkM&)RV4F?gH0dCq;r@#dk>8_z7GRrA92^{jc)*A?lK=djsCIA&oK{_?HSnjV`QfuAWxNunaIg*I>a3&whh7f=p{v{=Nnj;R`=6!wkqW<M7H6rCw)zqPi)Ny}7lx7!kMthpBKCu&ayWOTeC$gjpOH5r&3p`VfwGJUoX0!)uXn4x+b>Pvw<(2a|+r3)GVFmbX&XW9tw)m7DVnzBb0%Vrg9Tep(d@eZwq0a>fM4Bf{Da61dbvjkWSt)c`FA1N97+F(0n;aXk;@Q3qYw??`@#e%PVy+r?cc{;ubsYqux>In`C(_xS#F-g{V;zWV~;fY2|_0|LmAC1}9-)R=*A5dS=(QBdNFCE=fsb?wa(fBh5Nr){`bK|Gc8bHDrt+RyC*wExr80-$1{pU-w5fH9GCVnQqe6s!d(bVN{<e2|VM{E0i9c+aSE&=3Pp2^o_3TQvVKVZrT`(7y%Rf{4DnfM<uSo?+}4Ly)sY4LlVl@9&{=4jeu$8^bcWQzz|k7A^7oxaBnu7`0WZ9Gu@DH@cN2_eJWmPEIkX9=<66F;+HuJsgoLGSW8<YI_Y?K14~Z_z`IICK6=apH)@l`Uxt*z!P}67`bQeEL5SoZFFlp%o!qo;N_j<*h<l|?LNrF3(3FgJ^J&&Y62T7_zO%Xt{PTHl$|HTW`axE#-t_r%`s87zk-&xBE0I|*HGs0G*ltw8payd(Tfb6lIu5wYQ}rai=D-K=1zY`h^>eQRPrU2l8z(pG1xs1&PV8^4^{T(?&}UEifV&dkGb|D=SAHFsg)*UxATgKv2N0WUTHOUj@F~_;PizRZ3hF@FQ))%Bc9#3r>fyhe43E}0||@2Sp8-_F~+u|>&+?%;mfJT@X}!4$+Vb0MJ{A3CaXDt^{#Rep}}KH88y4j1Ja#n(5Mq<$hGU1l`w`Am(bQZ>9>>H>mYxIfU)&I%h}zm_0?>|>o;V=(6qYBFs~1WNsgtfkr@*!|Hh3t#Dzfb7g*HS(i35W3UQcR+=gK%B@xkOS;|_*AvGg%F>Szn7jAk9p+#g_DnYp6^N54j&=+I-4j}W9?fJ1$)Q3bF?5<Ck)%qqy@cmH2UIysLtj;tOq`AS47DX9pX9(y=W}x1v?|9E7n=?hHDigZD9CAcxvbGhJ-g*2J^bHEZv|Agu*?2FCgV(B^8vsuTY0smIVUxfXL1-rqaoB}ZG!fK?NkW1MW`1St{-uCjpW!^2e2W~mp0(-S9|9M#S5x&WLC8`tQh<F4FT9A5{Loe29xwX8S(c&PB6}DiA59BXxbxw}BF%Gy=z$YpkQNX8XWdA(8(P;|s<J>uMc2x@N91^vUbkXW0wnH|VHrt5EcL<c60_z-2?P?wvofRN^wq`3WF0Yd25-@I1LU^G$EtR>2w&P=dR_3-RV;P>K}OOamnlJn-q@bQFQHtID$<6l?U9%OAz%`a7~SIck+PLN`&%&$4K+hl6_j>2@Bn%jmRe((#6=J38Sc1`khtweTCYf6QjY$0A+uh3s&|v(>`xJgmq3?DLOs^~DUxQ{ByC<QYF$2*YC$E!WrTxkKun#Mq|NX;an1I8-jT<Ze9vDxmFewj5Mwb0WG7g?JZapa6;Zw9fA&$x?LO_=v|=6bbnxOn1~9blD8Hm9u&r7X0AC8%7fP4Iu$gr<Rlq2V{cQAsV<qe$>!tJw$0BziZnk`;PKCFp(x#-tt_Dbr*uhdl!GSP1*H`*VqOrCF)M5ET0ct!99$r+VAbT@?9cKhQTf*C2q#n(AIl@`6-5dtxXi(J(f<vGS()o})QQ1AvZVcx2>us#OJ%sktQJcgFdhOGY2um#vGU{sjfp%(sVgH&$QjO$7z{wB>^E+}yod!T#MS}&EUtgmn{*$u3e1(aN?j|MOChIAx2J7fSg9x%(L?T~l-R%`3lOXaZlQ0nxw(46j9pyB;*RSZR7Qq87N()vUkts1z#U3Adj^Rrfc5_YtsUDOrJ*9X%O6B&MaRUPG>IaQePBo)IVAwkOM+mcmQ$Zvl%wpYJ9On`}K4C8ilO|tU-VhN2M?R6-szZFg25F;?`g`1NaU=A2_rIt~0OF8Cp(1ydoe~bwWS_G~hE7m;S_dbu!Wf3wH+ny_WO-xkvb0Z%mi0P?o=rZ_!OSTpWi-^62&gIh^~8#LK!<KvagE}8a{wcJY47!o9KID;1|VOHS$V>LNld`~d<ZA2hjN;U)|Cg;;0@KiRZ`8&<Wa!U#li22mkAKRkV^Y%FECkHDuvqqQS|Cjc>-pnUQ@T}ji7x!oaLozWdIL@mswsiuxgY6;AHkKN!d)oe{_N9uJ@r^*F0j>%De_Z9lNVx?QA7Rpr2FQ&u;^ic4Xb5oo#gYlA(T<?t(Ah-oQvk5mvr8*7pIRIgBFx!oZ>;ECPh)D;N(0$<(nyc?E;O!<q&ZA=b5Q70ij_HwG$l)kudyh3%rN?y(Rm0IXq(9J`WIs>$GGWh$xJy_$|=UF$-|ZB88NVina__NYP2GV-~EzZKTUrNd%=ua^iqu7ev=XR-QG_>K@71HDxg>448>jPtvog3YImSogk*E|PEu<IZLRZU`f7g*1a4WD*MW5zsE^1?9g)9TLfgII%e*N@It06#|*-?m;c$wKTW>)r!1P1LBoi#qkCxW?p%nl%<niNyEMDDx@H%TY?V5fOR1m$4a3UQ{F6nAt>dEd}6V4FUkq^v>@M%7cxV#eELok;F>Q?$ByS&CNBAvao(LvWW3Oiml}@m6n#ngmh1!(Ct*AsFSjYd^U7FBxGt6%|3JO*!iV%i6a#ubaq|jL!-Zk~*K|`S$x1A;(2<S)mB0`WKi?^M9ec?^KCk;OO}a@!P54<({3l?*-FQQ!LCf6AnAg~)u}8k^WjD60x)p|5?^tUSy$4o*5u<jmQ8X6cCC55yW8b5O*>H|OyN5w;f(|7;>6KJm9U>8u*(9e}Uc^{KKe(Mdzr?8MV4U<aNDG=53Gm+pv3uc@-W(6Unb;@@hhlg_itQXG2O!$H4YC7TUMi)$(WXvK{G}OGVQW=;+%<!EG}OB6HRGhs&%W?o?)s(~u8OmOMPN6BD=lx?D7ivCEUNK!R6NkYnbb-=``)SXVI`50qxCCv!De#;wxWx4(FvmN$*LLQD0ME6U9e0)EOr>gB+_9{4qdd<9PoKsrvd<(g}>CI@wqg8?BZ<xdjRCsb68ESr_wcy9usfD*CT}|v2<_u+m#G>Y6<OQV?cyVIh1d7O)CUAw8Qh$=|s2QH>zwCy)vJ2=?*%o(F5q3jdAyw%i_$-D^)YOh@ZHOZW^VO$R%PJzwDRb2sY6^9%)$@j(y7CjE_s+H^EQwct7t!V<hpsXcpr4aRoh&M*IJtnDwV;+=&SnP}%>LD1Zj~4Pm(|VvS4m_`459?HgP4&Hwu-(Z`-Ip*?(YezA0lFfzp0!zGdnyH+QtVB9;h(!Wa>3GXuB3NdOzeA=}*Ru;nl`2{g%(2;$th5OX`QITW-it&v#<r`nD-Kw~3mq4-{O_Zo1nH9eCwP>Q?Em3zk+InTC_I<K*y(#7S&_`;8J~7~yC<{!CPjZuv?ChgCAvY1En7qac$5JFNAx@V6R4svC5d}IS4D``HN9XJpG3q;K%<q5gE69HF7dFVFJxkaxs5@EArvjZeITX=3D->D&L0E}wdOGM;BKX%w)8Q-A`X#i=oyE0KT`<irCJ-HAF^LKIM1xI2q`Iy|78^-*TmucPv@_AdWdl@;TN1g$OLfe>1mUg7^}HqE1|@ZjRwD6V;WHO}06HnNP={1r32;E!BT-9MwybxVs&p=Th+J%|D4k>LI8U|OqR2O8tzGk3L3`LiD1CTJm{05Dk=4VqIpyXuO2c9-Cn=jC0}1oQOb6+RA|3e^4otQn?l?#W;*OKdVBO1iu_;i4w$_PoD#@wN)b%id^$nRLSDg8#Ekj*@D0H$G3uKme&6A;K$`~$f3aQ>Cr`qtOHBO;X^f{U(w3w2wUR_sP%)VZ)Xf?8_6TJ#(|G4xT{z~%wZ|0|sLIGp}3oS9oXTSD8X5~|^$sZ-lk(!+XK|u14jYL@jbyX!%_CoaOti~BDCA5er*nKeEa#eF(2r?)?)f5Ak(IQbrPn0n$zfiKP4PPE;<fZ)|)pALoH%Dci$?1A(pF#nu7tcg0+gS-U^A~mw)G?Cx{*fX|+lFsF<xg!r;W#RQIZ_M3E<MH;LgUDdhPiZTJY6lM?i%(G@Pvj@>}B7?mRXMjwp)j!%N!^jmG2)<6C*&2%&Nm<Pk0xyIyp=ZqEbs01bt#G$0f+`fXdv0T1EvAQw2sit)BuPuGaG2&){0b<3Q+Q!?2OgtY4(bSf2~TL6jGyu6R8pM8LA4fyy2deo0k<zu&yPE|E^asc%g3c=%3>5k4u?6)7xvtVZnG39(~LcvZJ8@2|(q91#aOr(zjC4rB_CL{le)-b2YvRbRjfL5klSIGe59<{B^*je(o1L7=I_se1^XlpcKX(R>T09IYYB6`5x;B{)S9*17$<f3*d0g#&oYv(f~RxpWo~;GY80B?KK5f=F@Xu5PQ|1Fi0=N%rxE28(OrDiwYIu>8!}6KYcH;_&SW2#WH>DAAzof`n02!r}pZ@k+9n?;yZpeF4d}4_0aIM7^!w5l!2Us4)P~9QtI=+GIa;bD;KmuNlTs8ie52w~(poU3da7hDxG~NVQ?TcEp;A6^?eWeE0ORBUOh0_H!N=C0%Uq^{Unq3TXj~ge;`^r!3~l+H%uQ;7o)Qau3e|qF4TH;4GrbEn0X0i6ui@>|4(X4Hv4g<M}>joCO2V&SoeXJxkZA?SgU+1%7(o2vRDV;m7`X`Xi9V@}#`hSXtMB8?eA)2hXm41$~Ick^G7bov@y`FF@tlwbg?F{%Qo?bTv4)r4V&#k7<9#z&w{tP6Txs51&m2;!U<FaF2LsD3=_Pp_rq~>d2-mb`<MvjUzE6OUlDVteBodpho3+Sl3$@dMKLdk~;R-phL%%+$_kazyy>gLcoU|iH8I2jIf{mC=?#y=I=t#N^V__O=Rxx_|U1KZ9><Da+t##0n`88M?Fo(#k6O{nUWGg<~VsjDsBSPIQO!8Hk;v+&|R$7)jYovXWI%|@V)Edk&B;%Je6=1$tAx^H2-6Bh8T{Y;DXamXUaMyU;#?5-CT3?uMrRCpJ|xYHbywFrW9K6Dp$m`m$Tct;0nOK=EB(E{j<qgLT;>PZy`Lu%<dzi!F;2tC&I@z`NWxtsP16bOpo%paBJ=iOuPR{ztu&hXH~z@#OQM4WC~FdIPXMJ8vYnaTNrOw-))m&L|qIey770IF1~PzgAnrKwv~JY{*De+IlTXED}%M328gAO+TWn_m7b}n;d%3>|8>bT>-I)ZuEq@o8gTskInPdAiP033lgr14HGy@goAm0;ad;+QVJQ=CJo%=ZXyK#vF(~%K;)C%5ZbVV|T*|g-{52v#5(G^5sTG&Cq%SLu73{|HH2MM#AjMedg$xzsoINa-c(=n#d_r)h!sCgw#Yr|TQFZ2FjyR4~JO1C~2O_WsS9V>L6Kw)-7Kpruu)r--=2=1%W}D-yJ^UPuRT<{+VTB+oFjeIPy9GV|SG1C%j9)=&WeYQHIC`pJx4O#GZv$Ha%`0Gw8)55-<0K||zpf0aEP+m0(TtR_*g0&BA}?yqjo2$8QKHmLcMvb7n#~-%7p2b~?eic;?5sm+^D9njKH)&QL5P<Q3UOXWtCH2{_@DxxG&A1K6uYt9wqM6`PXt^%8j{S=z)ednzM+4-#Cbe4g!%!%ifi^H(Qi-+qu+-0HxQ&T5}s&1%n3$IL0etwTmZ;g9|v`7$#`vUG@J~cKUe`74XbN}Snn$r;XzBR8kjv@;WS)jEv|?3<7QVwf?EJak9CB&<=>2a2O@j7DggBAqoIN%jprKHF-;6PJET>4c<~(z>*xuXo<MLCw0xRnsKn-EEul^(s=YfFCl|_^kb6*#Ur*(0w#;F3eB>KkPlq#`HX^8p51AO=R11`(&JLakW-jhT-ln98ni4T>XjjdVRz8nNVak;Wb8;OFvdo@9K(hp{xU$k|pIY#l)r?^4zXA$HxSb~ryDoB^mJbJd;wQ-OgMgA_duhbth#Bq2UKz8m@A5cvikiHLr*H8G$i?yn1~A*^^n42QQ%bkB&T0n*6t7%dsW3CLCEN^*`DhX0sSk2gP~sLju*|t~nXzYrD}iMohu??Ef=0Ru<REkWauB0nMfctoTf{5G+02V=L8AB-HW<cr?lO3v0o9XnQF?i2eveEgXW5{BF<zM`VRKR8&{wHMbKxU<$015`SeNt>O6hi7#VaHow5N?Sk{ih4GOW1Fprb~EEgI*sb;r|R=N$rrlG(!zcV^l*n18+v2CoPD90==A=-}>b07;=Ex>;4|D6NCU5WYMDgcY}?M4^L=F02a=sLyXvf*h3J#?Wz{_CQgk4^1tH4mr6XzJDT4fx*P}xa|zX8=nSyt0c@P#o|BgDxzWY&$c0u4TO-5u$sur8bJIRh3&>Gthu_0WEaHrv%*cy#tAX#C>dxD0N>j3o$7ORgLTf)Np}t?tzwFARtF~YEEUA`jM$??ZC!-+`nbG~j?4Xr`T)?;5tkRV_M~Ezb95A|*{+q6>4=tg#EPaNY)2Dl=Q&XaR~5pCv4SP)C?#fo8=`5Xg!KRW>o_2znc>GoE14#jA+YP1X<DhgIT)jzk2gnV^1smGvx6K&ete96h+KNqN?4eVgTN=r^)}uEN6LBA*nMmM*XGi~z=uJnIfx25pTHkOQ48KtZ-|7?r~q!)r4_C*+_NKe!90EPR-o>{vLi}yX?;(cmT*MAAqz6R3E&b;*$&wBu^6vcg?uNGU?uY_<}0*PXvzBYlV2f3EtqIuc`T6tG1uU@KGmJD)lC92fow6Y6@ewu1iux$9&$k}tzGbfj~Rc%jVVlf&BM+<AgWQwt%L<#GmtmhhvewX+|QzakVMEm^Wsp1ZmEfJ+z<J1*h!Kbs#VcIu?gSoZ-dra`@PEpU1x%wE#|&D!<Y_)AHy{uJzpnDp#WlrgFjyd#Z@MdkkXPn=*BYZQlJKVKgjNQb3_ioKMTb(1CjI>;EYqlzToZ4ab6Gy`Eodm#+*D;(_ms3$!k5zr8!9JSy3;AA8D$eVdt$&!%Hv?@A<kP1b1b@_?uDTu0OFwJVV8as<~7d+Nn)=P}9F6s^x9Iw#ZpKnyoEI=OMlbcV3@n(Sk1JtoC@zp`wX#cRQvn<8%v~PslTzc;H%`UM28{#g28Ff~uOzOVl3ZuM&tC8ps3%wr9QGv3=;3&}spSB_N%PJ==aIylppy9oYT7CSuQ3Ks2D}x>&{4FsRCY+Tbm=KK7|joI$%t`DpqNlkVp_3@T~wJK&lAn~rD8OVB4isg2AZf(n^D89z*>pPPt`JDxFz|0BjH(ENO|LEO^u;5nzqFG~lL@I_rgM$C?2WR^W2pqE+K`|Ba<er=sN;S)TV0d4LroYz^;g<lrNSm=cSy>;OZ(}m;MY!QpJ3FY;Xg$R0R#x5z_s`|HDl8jT=B%qaYJyfUk@gnZISiLgEZleOxnu=97Akon1Mb4a}h(Hj=Of|r?_#<0*gK9XOZKFuHm}?d5DNTl>LSwF)k1Rep$r_~S=#s6yZKa!rj$HMm*gnTxIG_2s6|<@!-*-XxTBOdcOzIH6Ujl%YVGHO1>Di%-qq(uAL5l#x<^wRMZq9s)Kzv}iLD|Ts@ufxwUU86m*J@bdumiu%Wp9;W3NDI57FYLL;|#0wbGaUT`=OBOqMGcYtwHQAKPcx=gbN3QtqoH6dP;z}gGP7R0s$z@4xbqbxd<KW5N2n!h-E|owvZHelSj2bD~OViNH72E%a;tH?7goicjr^opE|*NU-i1*q~vk$8Nh9L2dhu+_8^yp&RWlUTD_bsjG(CDOq<Ajz9uOkT#X0vF>#3bQAgL%68Zv-hqVcG(EqoF`?$Pf@F&#kxJ)|?+TvxLTQ<&fie<XP&O9OR?iOz}1zRL~XSicgY6A#^o@m1WhpJXR_1uvj!s5z7y4kMR$2ufx2!txSp1{QABs_<=7tpAFp91jgrq5XTmRyl(k;~p};KrcT=d1g6;!NYA&+|8wgScMV33`+DsfkBbZMnll3ClK9v=r<0K+HW;y4$5_4V(V2MptMxh!zT3&*X}>SXBkWd!~zdNk6;uQ+_KpL`A9=(X6_MZzS1f`=_?>-z5FiWVryiN)x&X9%@`446`pU;ucbCarpe>JLOYfOpm2OhN80b1|QMP3S2NCjNFV1EDjQfA+Nf5rJ;I|O`<xXq^qXheQ=}V_{|!=cHlGrz&y)juFK;B)%{jrw;R5D!5FbjX*Sy7<v?n8uuwcf+9lz#+wOPe`R&G<W<U{NQM1GuyWSS|pBWjzcTyWua@cbQjO>7Ksk8;^M~(td^6+lq*%!WL*z~`#;ehlb!e&MDM)eAmD}~iHq3@U(+$WikcBU3mK~NMCoH-gt+;vN&Efjte;=WtnZokn2AO3jf?-KwUGw9nkKYk%ZzP8b$);)@Tk)3FQpFx#9Rgou(C(OxaQUEGh!E_B-`=)TkcnoC-)IOeiafQP9jUBs7Y?!^MDI^u=C~`#2=Z2VoAr%M7>jF_x5+G1}3%H!2as(X_3{gO00liehtsNU2!b)&wpdroZCZw1yOlB{#MfooKzzKWGGMGO89kL)cLvxiWG|;?IO{3gmtN^jx@)IZ_@#p;N<+yn<b7NK-KF-m~U>V%+G`aPB`Ih-~ln2=JqCQXvpFwfxX$lSArV7E1x2VS<q`dfIL`?6~Ax1k->es-G3-*Fda>a*aX0U|RhJ4i3nJNs4@60+XvWs^(8Ni%yIg&AL9Pa-8pu03j(|hC@0Q`?N;+|Q&$F?o=15cf|SY5ZQakS3`;}(^MExxUphnCl!ju^f{1zLV|=^_Mj|7A9au8a<aGUABRM-pwr6Yg1l8RrV*<rF1gw%&~hS|t2LQ#{E_4qP#xOs4)1r%@_CtU?)|bDCQ5f!b&Xh>}oMtGP;DOTH}*7xJd-azU$x7@($hA)H9LJ!hnjnO*3cU8H9ym0GPZT^6wUMBtUw(~F2fmgxzFl<1I@@USu`5(yHx(+az%_fCl9foKzn!LY<ok&q;+FA2FsJvf98vtAPx^r*s$>5MVe>xysW<K-u$POX=n0?|*tlzu)_SiykrA<a8rMua~_#fqNtKor9@>~y3cDERRr9#t-!jNbnWJ_v>HY01tM1k`!YRl%Dt?L$EQITV}gHHeN6AOjJW36qUM^2Q$TJq<q_IJ!tOIsz$b3H1_zjgL>zRosn30-XPJ5q1a9>AvaCn*ByEv655-dEEGDF7QAFX~e3Uwrru1xO*svEOr1mxj%|@`Z@OOv&4m`tIM%O@09kvXw|ja>By!ly_T(}_rBK=pchvq;_O*zFS+rYlKC(y^g?|J?96lt+L{a_$Kj>XY%k#9Mm}YOqp?_E5aCJy3E|KeU;B3?FvL782XCXed+7TS7ND3O<3Q6lgYR)zM1qJD@WFRe@~BL01@&y5>h=u702BYq?P*|<(CZSVd|APFx|~KhGPVcs<by?*V=lB2Y=*k=4*Zd4xJ+jUYbemeJaR~n*xF^_h4E(ybOEEWxg>pLo&s8|L?1r@ZHU_3>EB7i7J>l8APmeClG!uZ7w6figvkm!KiJ3|2jkQE>~PKJ7{m5DEn3-|c1C`0+9ZA3T>8KCA4=r`=mF;e&~-WvqM|#rvrF;UFM`({!cM0nT_iXbQuSl04^z(lJ;%BqRXfaiETd7Ca~T^h6y3$#Q$_?~&Cp<q#_6Ue-FfVQ@j|aDT1gji-7u`-Fq!yH<$Ry^y+p&f>Z&hl8wW~G)b147>O{-SB8tOy@-%8214+-sC#p5|arbODjIHyY?{=Cdqcm5v6y;5JRk`~>Z5RU7#2SN9MkZ4ol-q3E%34zoZK_=5$|##8p)yrlpR8l!0Wt=~rKD`wUbn^=owTpJusun6kS1-vt$Yt2JlL-DFttzJbgT;<8}agXXy~X?>n5BUEokBoOY0wuO(4s16)F}K7z#wdP#}Wy_Kwm$%s5@Qblny1?J5Nc23Y$f)d1|}fs0k6@lNqu3jLjHt|*sEPgOfLNz(2L@+K2Cp?3Xn>14y5Vins-`w<hKy-Lz@OB+d%By~EG=A(XSsJNyo)rbi^F)=}-N8VY=sjC#b*)J}1-W3&R^KF!NL^DRwAB%7^)-J5ngs57ag}E&gReA@YP8gKQ@}lea-bd(`y0f@*>A|^if&kKsURzuwVaBpFZ35t%wPSIRrVRm`%~Yc&rQ|q75<t(wS)MiD<67&64h;zt9JH(o8WA=Ma27HYHW3pOmo$3p?)cvQKGVu&?5=2>Fv2+HLkJ_C9{Fcik1oZTBA97L-Ouirrd96RKq*gUpLKqYP14VYE@giT3JCjgw?}A~TfUa_<wLrVSNT8!Ap{8aFCvPQ7{k&=JHfheMI8}8uLKc5AOUQ!L>nNGiJ}25WEId@>c_?LD~a-mTJ~Y#K-Em8wlN4p7KSXWN;(v-N$Q7XCrLt*6J#K92N*C{Di{mWRGHv@aT{9*_-IFMqfz86Q^)djtQuL|VriD;hai65V%*@`Sap}HOlDzGFVb{<Ox<B)EuBjOcecYt<<!uJS}hG%X&R5T*RWG<*&k~fXXn;X!JhPqHuGHGB$cq5QC2P`Y?nyB_nW`InK)zrqncO2_hclVs&N&LDBx7z$AS!mL-<e$I9vsy;?nl>nLZr6e%aqxLGO#h>_kDbP!Jeibc@0JhHkwt|DGh><wuTBVefNDl}+0>&C`7i2S%M_inx0fZ{SSRwf|g&gVo4bmbKY*xLDRd<*GZp=N<aJV`Bg*Mx0Lin;lw*^1}oiqTtE*)H9#VL--JjnZm+}svJZGLk=Ayhy@bO<w-M`cGa<|{<~MnG58sSNlHdW2GyX88H`;B?k1^|#$XE$@8KRyGLa%Ebb_)~714_#%VLXVSuaCIMp}o5Qir8(auL}KRYg&eu63vNL?hDJWK`n2jy=Iu;(XIltyvaM+SqJ1(r1=mzrWnC>*7!xj<jw$CQs!g``HY!sfg-SKNeObms&Ywn<^aM*a$&3cz_`uFu;%o9I)^}1eGHwkV>I|R0^(em?QuWiBPxn*q3-wN-vV`(#yVVOFnMMg;}dKUz8DeO7QoG3N+aFA14{;C8DrRLLb=K8+8OC+nn)cw2b!Ytl|GsN&g9V?tA>^L3=G2h70V|andK3K3_{2OAJP4MDSif%Aye6tK8ko4M9pN3~Ae=IZx-=64W)C&OcWndvT(R#u*#d*r^PU$4MO2aWLzvIr_s41H!Zm41@T2m$7dAaIy@*c<@seOg3u*^1xVNKo!j_Fc|ia?6>RU>RDqSsZVYDNXH*gVJR5h>`MAc)y;iZ4jTsY{zZB=5J!5kgVVv0jrwzl)R?{QN2U7(E_kwK<(g!=DKB>|ZQAc(wG}q<<tH|g%Mw--#gC^~ow-X@OXTG9=6elmEQq-S@vbB45>faZuA$J^3uSp-mvr#K$t7LZrTz6|<MB)`N}xztO*~7uKp~*kC}NUrM*uGdFO3lCVYS(8I{Ur?t>o8py3c<PQNkIkIVJpA%_sX&kCRsKXQWj}*t8qM_Svpyd|1H<XGP_Ev3g#;&!$yH`}rXoyn<6s*$laONvn^tqVE0*J%y6;oUrOAU(%}j87;tBNjaZ<vWm0YR}WHnFgAtrDdnEt-OZK!?tjm{s_{?>`czWF_|YG=06SI}1^%fG6?=+^m{3Tx3l}6D3mglR$YPLa6eg~#;jBsZEdkBR2P1lqhdDwX9La_w;FIOY<P05%3fIX@6(BP2p~A&K<yV7kh0?{vLdujzNhg?z+E1%k8k2cM;%nF0jcU|BdufzK+xA=}MQ=-4_OORtrc1k64rwP0E(3-N{Lo`BL!S~6(mbK;=^I)8>!vb355afwKWs+2{!a9qC2&T9-Zg?RFvkL=468~Z!5AbcZv@J#C~ScBdJRDNN{|1rC*;#08Nc*N%|NzEAVc-wmjH`=CaGi77@aA!>6?&JDL+C5Ut;>xiH8?wY-6F6lqdlol<-567DmR_C2Vs9=#c(LknQKOFGK4LtuaiJ_6$8*VXMuN5k5(c$WA%)KF+k(-p*qF9GywXFqG9ku3X4g=TSMP;nS{9q_q#n)M21jL6Qd-z+Rygd@0@AMW<f<CXNA}GpvNz`7Ht<0HaU<ARv<oq~TyJ5=o*kkQ6^pb0o5(8#%85^&=id{qX-^nDqN!s!gAzxIEverR*Q0zYx6Sbb`7c81RvbgGf@MKw0yYN+P1N@dR6C@WcmTh9?3Bk>8s_U`5qzPmb+wYq(-s^BYyxpyY#&OnKUXE>J|^mKEWO1(=q20^oc%4kDBC{Jk^b5|-QFppaP3e9P*2LHloY7X<OTfqp_hFIVytFLy?-1j)o?L<4|%as4OS+};U;Kx$na4qsj@_8DG%GcqBPR`o!3&{nH!nx)sqF5*g#YKiK!5zg!-DuENxHo757eLd>M-k~$V6RK+UxiaNRn(9O+Lc)+t9KD-{?Qe!2=RIWRVTij~SQ6s4c7iFPq#%x#@p2FeNMRnP2H*ldv-F!y$w;(%0+l_jSFC>dme61#c1xZVvbt%cza0jT_J%q|P98mt-Y8CooMEQn$fOI+ucP~f1kmP3G4trs4%#TU;w-Zl!W;*}9^pEeJEhk!x<;mmTK^7rpy_<VT3zRSgZ<Vpg?MomvaW^3z=x$skq-;27~(>B5wtgvfu6W1MlfQ|_o>mM*$1OzNM#8qh^830N@yEH9&f0rK?ktC59ZVmJ!ad~wkM#^sk2}N2FpUMV-5Q!f7fQ5DOrY=4GB~Z3iNu#(KoROs8l912Q|tLQTNl#W;t+W|H3m;E^dka@=>lH(X9|Ve>G#12Qaa5h7gyTU6oM|_EwHv-p$?TX6xR@R%5*yLo|0U!*T0iQd}%iky{%Q2ti1u0T??owH}wU@xsy9HBV>gf3HO{3y25SZHj6+%m|1m+ivfc6r!*%pQ*!9>5ALLf0DV8q$_VIB}wrZf%uyMuL1B(7g4Xf<cB8y!Xsz9ZY?i`Y?fvkUQ1lfx`cd_00RokyV{FS$PH?M8i``{%t{7Q+Wc~H2f_zG4O$fpFutqyA?wu9w<g^oOT{0y8G?ldzIFKY;jED)SH50|>}FdmszqMXrNpjcDxq*2^A+QolWJv*?K~&9#V=?OA&5$V*L7a%%W{hpZ?|@7s!RXXeM5p~<64_{R-AGtmwO8Q9Pmlg9ftU(A0jF&nB;V~%jN#i!|3#wN%CTY#jk5JbHno^Sd(xN{|MZd0ifdr)&4h6NI#TUYri84aGpB;#*c|tGEH=4Bm_@8Im;edHKA#61Ii6}$}(L)Xeam9>Xd0fkyvDUO=%ap$7S%)_WuwhG@O#{x(B`p3TMz>p;XMLq2brP*@^0$SSutpWm&}e;PECQ%pUp_17?9i)8rZ1ei)63k8Q4SxUCx>wU#qynAd;YFt#`ON{=$jTi4Oz&Dy`($>4_<s41tXrorj^fDPAUC*$#WWjPSyN9)s6E^#J)*rK3o#Z_XJ1m9c>&<2o0I`4+OxCz?FWbbJtvwkqv%>&5IGc)Q?zv2N?nNIjG5&RBf<&um_jh9Y4anb&S7L$Rmq(q=un(uO~0*T1&j)oDT={Oa7LPBd3HQV;xWV8%p`UI}6vf?pSD}5kvP}R;Sl+GDqI`##3c>>;bu~<MK<(~qvvQbFanJ$d<aP4b1dU?gLd~3d|?^oWj5T>82)s9}*y(8*dwYpwRA$x`7ue%sio+jsm*>pGQ{3K2Wf!SrB`6x(U-%r`jZfB%;n?!y5lEU7kx!GNIjI8b0rZ2YH=zog`R?85St>hC(`hz#mfl<Ma5si*Lk2)nIns;ms-Hctvt&W3If%R12^_RZ!S}M`F3FC&C&}>+NK5)=7Z~C-N!W@M~r>8~1wkK7$-+n~zNH<GAq~G2y8bS7>c#%8|SSrK#N;e3tYp14^+8GWJ_dn?+R;{=x6+v-ZR$nMHiXD^<(`B&D{;k<omJlmTELMd_ur)fmg3@K9B$x}CCQb(Ux8up$SkyQaQsF^ocp~mH$bmf!RngCK1`hG6ER#F@J$=&6<C46#ZG;ApD5*A_o`58Uu`<aGz2blrrXTw+0GVkR$!Y7>d7WoQ8o5So#&jEb2zg;vjX&&&HgfX{%AwfI;wJAYs7`>9sSJ}(U01;6Q{I+LM$JUC!a6#agWM;k#{bymP%!V@Qi_*7>J|}$pJmY`RkXvFL5wx!P$6`RmfcN9cZE{#m=#b*0kY;F(nuoZB;xp!Dl{jhDo`VUtvv!tq*aft_INEtaT>sOr**%2TS7#NXh}mI;sLk<)rQ#H^|zJ8?z-@Rl~``kweXNj$}o9cir~%#q)>(-_MB-YC?F|#6oSmNu_F#9qLP@X!El_GbSH@K?2aV``Gb0GaLt#fOO$evD}H8)ef6=uSPE<mrLf&Q#QhN7^eEUAoY`acsO1?i=XHYV14B8y3tJ>vj5oZ6IHmX*LC%5lwWPLVGNF2%4i;!ItT_(yl(DDMvA_YOMq~STSMr-%Ar>_TW#lGX8&M;q&0wq*rnZmpq14XcbOS?8du&{LV4(AaXG3y>lWdx%8fT;I#v>vC;f}+Sg!iW%uw)ji{bm5kK=MF1@;b8^J%mj#DOAA<trKaBj^6p)a6A<pvr27rX=1}US23N1pgm1DOK#k%fWX+l5q#{IDz&2<8g(k|wueVbRFwIEhrDRpwI7G_uGA0fA`>vH(SyR%tZ%0Z`8N5ZaHey5C|JHKSn~O6a^yoO7pV^qhqChqVf_ig%u}DK<sC(*Y-KhU^$R^Q1h~=4*LY6JL_Um%t`-H`qs%knX3Q;PQp%B9FSlw<HiW^P)Y)<kv$FDgqsK-z6&*gceqyNB|1*K*!N>*>7ie%PJa?h~4zq|nwj^UtN(wIeO5AZOj<P&SK1q?)PemCD6aX~dl!WE!%<<6Mrk|w1^J6q_XO(r1NV;3$EVydcN9+xE_`Ph*RIz%-qu3FX=BP3$f(!p5N>KzQp_HX3;bAP&h^TnS1s1-;Cf(p0VCh~a_2|MR0|7)$xPy)!kl@Jf(b}4M2(c}+OF7w&Eu+Dj6v3YgA^GAHiA~7Z&1IqdNS$!iLb?G#@dVu_SnLRe@?#gV!_5UDp5^KZbX1S=3h?4m5BN4)+g4|xZkB8}Rnd%ei}JDf=XUgBI8T_26B;o$PQZVOpC3y{X0K(OUUl@lxa%{W!|j?r_q=o=c^pw1%vn))ap^vc-0~*ZACAX{#fTR=cN9AfQw9`yW5cqVa0&b4MFv+*pBQ4c1I7TceisgMTkdYy`1Rd*L=o;zYJENmE0z0OWM^A3rA2KCsK;sgt$`>$60f;XXU80om{o#AekpL*8CItIU;3)};=wgaIExja_B+%JNUu{-D9f~uP{k{(KhM(ViBGN&kH#Os>py0AbXtff^;E(_JjtdZUOciPo<;Egsh-K3gY2n`5~RIJg76SJOMUU&k4GW##1l|OGEQJ9Z}Wh+**KUF#mnGvZ%LqF_xvWAgsukAIv^>eDV58vcJJRdF}?GP7at3iQE-B0hL$GaV(`GE$|#|4X!kZlP-o~8Se>rniTVc?M9=;5CbGRoT=d;$isj_M>7U*v{kSwK3Umt~f%=-WRF?*Qfms(<;qcm+?CQ=#kg>&Gm?S3w@;Vw~f{%@zUgYq)_>NYS8UB?gHMa04<moYKT%3=bSSw9GUnkNq9DHdy@XA&8O%tSXzj*bIUiIH$>RyIi<5ji#U0d*f{u%F3pzdrRGLvx+?Rq^@nt?QJ<ygLjd9fB0yKfZ(T*m@U)m$I~{OL7!C_EZbw0Ir?Fm}~6(dPhdR_h6?V+{Q;X-|MWlFQHw4ST<7_*5a+?&>Op&!I3GEg{Ky$Iq_Z9p5PvRCHT}TYl%HZ`DJU;@7Zt8+M<1NHD)OZ^kpW@OxMZcp_8`;b1*#b)*J`cs=op?i=wqn$hJA?~v;uJJhT4<PzHd(+7}1R-B8~rXs#vSwG2;UFWDbxrMz1xpH+gdL440WgvPZfktj?c8!9eIzT@@3Ck?y_LT63u&4+(!s_)$puh3pLhVf*lUxcOQgr}}1+J?hHE^;ijlPu+aDWl55(WM!yKnByA<2fU1}*lm?>2$TR43t%qY5Q5x`U&Jk~mIEl^9^A2|ZL{v1I}HNv;S>)G-A(Jj6QQyqD*W3pCCH`U*MWn9ugCcY_C0{$mBNAyAtj;T;3$5^<U6pZes%>&5t;LtX%>K_E+YY53lu>8%UCa)WmO0b(u}H{&mW49qu~_QHMO7eJ)uD=4MJ9JA{Fb~7B*UZ;ZvqrZjA{LWL{;SgUNNkru;)Uqa@5EeI001f0mYnh8jMlB>sE{-0C8aPd*NftOGmFx+~${UWlOgG9x|1S?SlryWDH)5Zf-zn5Nc3Y`_>_v|gAv&K^5G=VtX*ypl9-j=)o(tX2WkR}XhHNs1d+XkT)Y%mVqJKy;kQgtFa1)Ceu^aJr&KB4VD)(aKsKVxLkW|p#Z<}{1l}UtwAVE*EtIc@yNmQ!drQ5T<{{0#eSSz4(3y5^M-0@G|TViV`LQ8-`B%ym2zLAnGYDK~e%Vfr)_#=i92N0I@-pFUN!;~OHEK54B@WsBf|L?RTSMi3Mj1SP0JYvtCCxcIV#Ly7<m~vA~5K-8l<-vtn!PKIwJVOMz2RcZRM5q|fRtyiR6-I0_KQzt@s^Gm#1Jb+bm1hkRNo{$5oT)7~m4}IouI?fT`jIPuIu*F$)xp<l&0j-ooa!~(jS$5RggrLZC(R{qz<7EFH*<hZ0hO=KM`dONkOf>}gVg5OjqqFLSJ4o=JXExQe9j@yxALEEU81AyQGGnVM9A;njvtjdDHX?7Aez%3-CwxTE~fEDB3=;e=QmYhwr&QFnVy=M<!pT1tW1Do$0u|d_5p5u2A{Iw&vSvZa#4g1g|nFzEsJeV=0(`th#S<3p)~76J)9t_C`C2Zr9AQ<@mfj#LB+X%Ve}k~0CGn4*`rd=>$6RDXG-Zn9~UKA)!s)blX-d$9>Cco7)gE`s%<E#WoXx_nag`s?f7zY1JNtb(NHaLt>!j!Yc5-6b15e0zHV;+xW(@47+!3I!ey3oe=tMxQ3UdaK@dR(8S3Q|iQThFV!EBg-aMF)Q@SuDx>g(5FJHdG!4)DM{rqPZTD}`kl+{!?Gj!%Mmn?ZJCw5F8FeY#t8mSR3R((uDe&7>uoxwtpG0v#S!-;=tT3ApW789g5bMcXL63o1dmdEiKx)0@A9V}fE`1TuAAmNN$%rNHqBu=|Sd0Ok2ZQI4gctNj*m41$F6*_R_Po_g61$Z#R=#krenRUFsD9#<>Jl){RyHe57C`0}80xLx`2)~g5bCky*gYQT3FL3!W7Li8vCk4@W>bwYPK0am#-qf2%Eb`9<Zz3`RCJ}#=CRp*sHCz`NnIxmVzM_bUUMt7%z}Jt~R!dwl^nU$(NRvVaiVDmD!MyDg=Em4l@?%*95>}4<)`u)GVG<!$exd8V7e$8$%C2ZD%a=D`wB(Ist968)sxN7GI_C$ZHLFOr4hkcChMX_vy;AJZ9>dLyrX~F3%@woN#wQkHQvN4@$U~mOPU)}nnI2(z-T94lYiA9iTH$W6Fv6W>^<Umty#~WXJud8P;9`lJIh7t$MTd6M+q8nhc~|~g+$yBbc8a9MJ3Uq1`X62T_efO@)QAO~*2<is6U8JQwF5tkbVLZ8_`usL8!(MddIqg-M31+l_H78-!<QZCvWLYgzmnW0oE;j8v#j^!N;=PnU1oOh5};VyIZ+Z(8Xh3Bepc<#HMxF;1bhaq3T~7<(oE9sTKu{#>}V5b439l-e*v+>rfd$c?u6LY|E|6$#t-<3NF);61%kDO=VNtdi43SU$#=w}GR%yJA+5c3I%M(eI5^xSv#n)`Ei6Mbw`Km03JQOm^bHB+8pUx$Jgo1{kDVv;54`rJ>Ywzv*70=pF*}E#BQg*K2-q$}CD?&{*UlLxrsy{`!z)|P=nH1E%@i}mKOTzF$Bo}8y8D1(A1g?3<M6jwpgTJ_i6dox?{>-5g)MWUcWf=Z7a#%V1?pKwaEBw^2fptB1nK%ZvMM@m#t6D5b$p1Yy!0oi)r3jC%b$K-QHNcu2cFI|cugb^*Hlg`25^cvy@(Z-@1yh6QAKk|iew-pJ|$Caq5++Q0E2P|P@+`*#AGR;Jp{<{W}t2?!!7L7o`Q$3C&5qi^M{`^l+W?#LR7=)uFRdk5XU2+6oBbz2c^Ot=RMHZAJ@hHr;{~$ni!SawO=ywkBVB=1q9>R)9n`kD+7sK$5DDw2rUp_q7dW;BL>5Ky8YncH_C>M-KeI#*S5(t7_gIV$VOp0WZxc_>M?E>CK+t01h~(oN74o7ayp1w&mcvP<0g!RJCEr7bBHiH&OA@JkGT4$6i5@m_9**nNvSfz8`U8p|9>_ED?+|jFe06j$fr>@BhX_3T0P1pwUn0}8caAyf9yS!peSl9v*{1CaB(YKcsv4zcdq;|D>$|w&;X5G?noFRMI)rIW}p$Z@xH#;_?MF0)w)F`q!AR!K0jQglu8j$0|9om!TVNI5}9BR^)+YLh@=i1c*5Tx+4x*8dt(3^HN{$@?*FT<U`iE3tB^*4y26B+N4t@33Aw+c9MtPZaPFRDznrnr=mab+z=ER2;IM{NY}@noU`>Y`z?^h&@jLSfCfOlUC&JQy;P$PbZd$+vWbx;+n4Rd~^V3a{B@nXOGvd?rYj?(~J=7HRz>>3X^?#O-z{pZA8E=uq@rCfT;p^TH#gqUj%>G^}trzTO5uBMHnM`+e76=;%6aW0`nkoK3_u5lS_UpjlkgdNk6I=Y&P(?keZMGBx2MCzb*U8?kQw&rE{l`$R-_{_Ge~cqk9&l%Zh=W|731c@F+t+S2+=o{}2{j9-lA`SBW(huUa9bf-@$)Cz(N)WwS@O1thV~{C`UJ|h^vQzsa4lJ1++n{vt*6YW-LCW6eKz3XDKRlrUO6d_*M&5H7>k3xM$XD=kThME#ySwhe9lDkSdmK|!9CI|Wl|=^wwnd5Xdb(#)?O_C?;RgUrXZV1p;1yrptRJer}+*=BFM@->TNYo3acW7a|{1xsRkYy88%5+66qz#^IS2JS-|4b9p16Q$-5`ap|N7+Q&XvvVtHs+<+hz=!kzSXI1t=~dI&R(H!-*lnkypz-L677Qq!VZ-p)xGUA#<ZKBC}W9>}JJEW$1koaQ<wK&WV4WJ5yNRPI-$6@V*fqS@|~_+*XS#pP6P;Z9WKj>E~sI?5-w+mm*R2FCRs^n78&KmJZuzQ4w3#OxX6J?&m!s9eH8xIKR-8e%;FS{=AWi}PYnZOY4&9kLf0hi3<*nN>+(h7N!zedNoUX0(9fs?rWmcKT;>ZP-V44#vBpdKKBI9#jg}U<`bnL&MCbX#+I78VraYvy@bLtD?eRq{)O#E~i`fyCT1^4*nQl+s={FkAOoha<dp&L&T9lSK-BxVsmvnwI-a$3r$q5ne$?Z8p55md>TH=p13t!6V?W2X_OGu4s&M$U-YxAEn0}z5hP>E!-*K%*f2=qvL_KzG|IFB1uQH<DH4qR-keO>dlj|SExKCuuDH7@$dcW4xL6BXfw|hQ1I~?z(VzIOMH4m)kdYWoqnjlcjYC0vUB>&w$lrFY=fxG}eH`$PYWi<7NHn?t`zhSuW`&Q&*c3Lw&H1$iyzvb`gp(iJm=5=ivWnrqPh-+z_4OVSijkDMD{iQ;5ZD?FOB<+f?cGa2v6#3Vf{hMqu#4^m2+|3%nAVz)z7?Arapof^xVr2zJyry6G@uS7mxW>m_w3l>o)5HkHD(xiCKv<HQUlb)MfR9lPr`5Xg{Lv|4Y8wf%rkk%kw^_?D=|hiJy$n~Dt&G(YU*3ZRu`UXYD{~g|1LSh;AMJ6<se-D3lt(sQB$Zj?FW1Lk6>sjNGS%yn*u`jTjyDL0xHdg2g2syqi2(cd?RII5Z`w4LtZ+2g3v1YP?B1Z+xtI^>vt)R3BSz~{lg!X5Ei#!-<3Ve%S;#BQUDNsX)s#qgKJ{`t%qfvP;|q{UKdcWe~{yj(dI|wofQW{@o-y0TLAO*wG_U$FdS!V(bLoMmxv~|r^I+izxPq@X#a4whQ0eILXkTm@4FQ`Iv`6^H#4lvD{|b%9!fx~s_Z;VdV5Wjje<SY1B3t7G^!9RTY278b$*GQ8W|q4^`7Pm9EM9m%!-GFrD0nm7X$}~4!zJtGiIJfhrw0P4?>ca_Ad!0*L8E%NciOG19u%HPt$>(k6F)h*lC&q4Xmb|W6#z&;qF_zqRj8DV<DL5s$=@ta;HeRvhp62EIa*$r7I`2(2<fm-+R=bq0o-C23$y_nx3$y!Si*SKSRWkxEED?{d3}Z0zIw3$0N_Y6{`dx_a+_c0FxS4vPS%^PT@nM_ACL|5V1(sPu@LuHt{L^KW`(#+#8UU)cEx&AQWy69mX0FR+=oRrtO`6vqbr72FkVViQ@(=U?UFa{H=t<SR%<?EelIOkm#EWf+!9|baKo&Q`@|VPlytm3!7;)VF{j-U7a9A3vA5zoxD}gKtaTOC*^fy_N!mThFjgwsxJw`ahyv4#wp!xWnubCBIBz1KUl$ReZ`o;28qa?l=1+g;VPD=W}l){9TsOBzRu=P_gAN_6HdUZ=HWPEi$9LM6X2+ck_u>2WOu$Kfn5B<%O-<+<jQCaM(~%TcjT?$iqxs(!{)k>a%tc5?rx>azWs3nGV9drbO_#5dwxWwjyy;M+j~%2Vrp{*=Y_M|z+<JEX1zKcRe>M_E^>7um}`Qfeni57TR6KlPyMloN9wO=@!Vv!&-XRb^TCDjsy^ioJ^)AZQA4SrNP<a*aJ}#Oy3PJqm%7zZPA+_UD6ilG1`MA$D*y8$KzzmFqjD<!6_BJqBDdx3@C6Dv&>x0Ax+CvDpaY4LQ&1}mP$T~#dpZH?Kh}*XG%ggSnPh&!DlW@SY(aDD5_EJL4<0Zu)-ZEsl?8jvi+kj!oW(pqMgL>Y5wUf+R+J;M4aLQ04p>)_tQ<orCLfl4ABGlDAsQZcc4EA2QFuinABzTXENn%JXPIKUmwDMQJ2B-6I*gClUh0`dTg;+(i)u<p9g!@FY%WjQLf`=_QwC7CN+k;lDt7`3(FiBO9{I5Xz#-rqNLG`eKZRg|1xV;~>>LBP1`h<seuvYW!Z>@551Yw5IU}?K7gP>HLkH!8g6-kui{PkGSa#irPaQ2RxdJ0k>+RzFJWk=^#U(aywUp5V5bxHD<YI$mZ4>J)woRiem_aE6-_R)t=sW%)y-?C|)H{O(F3pQ3st4rlB`br`t2UF~!o-Aep75)#3-jq6OA5LIE-4YQy;l>eQcu;j&qA4oEF2W}wlgk*q)%^^?PkMQ3-$zaF>z{0C@)&T5{6z&d%%Rn(W0h$S=Z1Z%QSH3Q2h{Sd}fEKXeviB6-7bZXVt6eJEd};IwsEmi^p%9-<NeGho!9uTMdkfdx5-v(1NO`u9vu0{x85=i<3R8m~ibfP_!Y(`WIJwWV25%!{WahLs+CV<1h$H+Uk34klim+BOT&`G1rhKY8VbB+_@2Z*<U-EM9kqu)v8Ca9yM0SaS0PH6Qpn}vs;{v&QWxWEks|il4-J;d3ptne;5luQY`>U-5ch?()N1hrbh&8o`?8=OONQ$Z$YLFTHX%8=YaJx+Z%Dogsg(3H#&$d;_XkN-iTjKBOo7B8OB)nN7?c<v)FA5e`LnxEuvpTKn4rGw51THG|6MiM50z{D;cKwj+G(Pwb<|v@d<XgN=$In@)5;W3sM`JzK>UstcaN&b0(cI7^j~+mpzRv`Ahg{fVgc6DMjN@_)0xF4rn>pV?`P*e$8i^U&@HgLeZ(k=OQw`4GDiYlpv3>+xCC(g0ZTvNlG_uK5x@TL>;LpN?!j+o>cDTFf@YU{*B0@B&MLEdfVE0cSYoPU(T8j%RLfHD&}2B#P_hXZ7l=weJkf<^OkQ^-tpd?HtMN`kDa?yzp9!UU!shK9Z(q0v@=FYgAWp-QFxg7K-U8W`|*#@Z!8Bo1qFh>)Gtd^i{u1wD=q@Ov8_O5?BW5<p*rWmHiFSsaR+GRA6D16G%#IkI`ZU0qeF-YG)|v~5j{9dFXNn4Ba15-KgfCWA;7%*#*<~Kk_G{>>*IZ|2l}jnf(wk})r@Th!c2k5Tb+-Mt<JZBW-TxDyHrH|vwf8{`CUiv1sGPRpB_ItBbt93?t<__L%d)(?01;~8!fBC&ud!n{5dh(4T#I~v9Vb`vJ#x@W$F7+TSYh>n%ewR2((P}!ySKt*^y~{#}f6GjGD_3!8OVLz1D>mht<K!{iQ?T(_PU1Hx`QD;sKM$td?c8GuQ5uTaZuwN7BpRgI$6;U1Q&p3XVMIN0l5L3+`Gh`;%~jU!h-5E<;x}ey=^gNE1@};*Ty{QY$r#G(v6)DwQ>N7!nHmXk(QoSBk87zPA_;#C}qlE+^?(Vec?tGmkAW9Pe*>@)Pm-QJmgO;bqFmfQp6<7Yz-C(KH{X<sGR_-q6?!y=nY!Z!!DlO&eVb3aL}os82r>rPb7b=hG?H$Tm3g+E4O_kghjs635?E|0m@o&n`FRqk#4H>P^!N83P%S<O_yPJ?g+HmnRw0DLau2r&Q!n5*-}1$C;Syh*Q=e0O)XSmIm!<vdYC|Mu3Gz-yVU_C`tou3d!!&;T>UuA((WwC~{a?Tu*MS;7()Y%?E`?t~#QR;PcG${N2Y<zBasNVkfIS^K^h^Vz(BCFcu5i$KbS+)HEb!Ji8Wigxr|%BXBOd+?TUGQM$X*HW{ha*_@Xdl34rN?VkS7XCX!v`Jw)q-h05#SlqG5A?%}xfPcpU1=PGzjf6EMC63NAkh&s?PLi!>9d%8Qso}k@v1c9DEqo<`f(!1<-FPz`GU0rI{b#<3zqikZb6Olo>!jUeI6gn=&&x7#F|CLXS_LF@#P=po%@84L4W5CDBHQ9T&fwHK8x%0KXMKHDuut{RR0oRT7E%hlxah+oFL&QeI^k`h2NQPb`k;ML)VtjSEOyA+cC^&sq0*;ZLMbXs3Wx4{d*{<tJE?36eS-Fgq2KkdK)DGIZ)_;3el>*T#A3Ifu3J>0A0NV)!SK8{GAV-0>U0n{=HG|RFVKWSbK>hJFhtx7@GZU#8L+GV&IJR|@vyQr=G(fSN{v69-ate*$PtFGsOVH&j}<j7p}%oP%Lg&zo+ET;7i`LEF<@oZ<Tz;#a~~+D6(9)og@HJWS>-2}WX$$$t2Xrv=rmCz{4sTX?T9GSoz&EZk3~JcIg+*Y-ysWy_6k*F1J%7E%$T67_dvM}7agqf8}(F*Ry0yE^RJhuRj^N1-a|l=+Cp^ckEjRO@yiJg3Ge5Ah0P0^+#v!rVW#t&#=dYen9C|;dFX`#pYK;;GE!n(aFCea=%v>sDtd@iA>w^udtV7&3R7fT&!8;Rk$)r1Ve*MWO68xIep$XHv4I;iKvzoI9_Y1Xy(E1tfE$@k4YRS|q`Q#+Fk4388YN@j4zvZ7fUZURVJWT!S&5U;j1^dLnwhYvYqMenxdn?=ww*&do)CwHF+!<J6{?hD0vXYhaSKv;YGKEO%LE~n*9|Z1)fHKx6&Wy?yxh03e%(002Ylg)TLg9+?O2*`je~-aw@KRcECSQJ1~=JBaj=?lS{w$_X@as#m0mW=C*oZfve|%PXo#|GfV&c^L)gjoied@Rj7)eA;W|L8cKQ^GOPKw~`JhO%o$?5HpEt)Fr^Its#^>@@6;O<lj2V;u!8~$4^_|V${vMV>FPTdX3xrBbNr)YWmHwV*5#K+lEqVo*Vac44NiYQ;k@p720W}giDK}Wa(@pt3JhNv2X=)%V7^IS0gk;K#f~a5^HG$z~LHv^mTt09T)T`()a$I)9UMV$>hM;8iFyhsO3SD-xrm-sfT`kk%R!=RFU8tJa2r{>7)C%}Tr%>2*yM4VMjsS3*C82LK$*IJ?0@u1!$4@$dP<m)sVspL!lY=&ez@!=#MK|cjp=ZeoQ6D!D9`@%OQ{4&&Ii0sY)CM=p*A2sf4Or`0v*lUo{c2%miGYd=Uf+53CUF*UEXVxLz@aBiA_iwXa|&H4-qYD83kx)R7*S|?a(9vEP1_1wNzaKmJO1zhab-9=t_WBB7%SgVW!@vxpNEdD*_~T9>;Wya;7k>MruqlYg9rFTlAUK}ST^D>&DWuJ2U0d~6}e)9%AwWXTAwIiVW4~Kl0t4+Ih{P#TOLqz$3e<mbyYGO#*LjtQ#^$gfE`is`(RlSG7Kh=8}T?C#M<O}Wum_%Wd$2_Dj;AbsDvR0%@Wi_a!_*3_;X=lx;!MhBx`dOe(NnI7LgQL5!<lF(h8c0@mxe8IEK;l{2Ejsd{Sagf`Wq#IuSp!Z7wWE;7!}~_`wt7*k{s$=`K95;bq_M+HmG|qynYw=Y)%`@E9wPCn%UOZ)IJibv^fMi6?EybtmZ+qX>t}E;}5^2c`?mjR=hhX~46eI{ZLZ;wo?2HUR`M&Po$FeYj`nbSwom!3}6$tZcGm%Bt8<Z66J&Dp4qGEGb~SeTg9Cfl~JT7)hBqzn7XGfhL0gfi`iJ06{<7x)9MJ4rrvlaidFfP-g;(>t|uANPe8$!c!K)g?x@p0jj?1d<DmaD&P=cb)iT-?Yvx~fOEca9k08p>-pmh`TGjE!A)H1zpY>*(~&FvoU|aITMA=Aa673dGLVxDG_r=nRt3aH-P=2V?QBxz(8L(7xdWL;d_-XBe^9SE)ZkL)E>g)^i37#_1S;Zg`w<z&Cc%2f;@Lo-P<>E~a|%Mpe}lXdBG{;{%Oy2{fGS5*N=wXw`47>(`)^oBNA_GX%w}2vmZgMryVp;Wv&aLac12}5c=YIi$a&-W*vT*<Jc)9i?#X`1>Q|0Dtw41_PN>0@Ngt`N^PUF5ymR*4s=>)-LD^iB@=!@OG%fxtm8Pg#N@Q?BM&s=#6SDa#X9S}3LIw$jHexFRN`6tFggb_T6U{7y5AlK@BkSW&N?_{?K<=eqGnRziyG*7?v<rOXlsQ-ypt+yFYbylT2*+iXwup00bXrp|^vTl^$nD(tYkf`D<pBV8l-afd2mx{BMRsTmR&!!CDq@5=Jwrs+5SA3`%yWhy2slM)Nw|TdoW<(m2iE?g^&@}Gmpf9_#TYOju6=`rF4a{K^%yHQi<l-_yq+<{3p%44y|QHpJv}x+1?(C&N@4CW&J({^xMJ^BE$QOPPq3xI4<VvQSZ~EyFEg3!{+xog4QVhv%8GT^4{KLQ_=QG9j3K0x?VVNwQy+ijvBQoao|_8Ty$O&IAyfu9<=~=wyS=8s#+w3QO%2SY#1u3YWa}Zs|0+2^xAkapH9<05%Vo17lN#-Vg`RLTuD<VmQ|u2mW;OlL0onxYqa=lCY_Vh^Q3zGtjPu5Ews#_{Ts=5Z7aZ@y1z+<j^grDz58eb<hU2r;8r4)fMjP>7tU%jvP#xBdTdp~95vfGQ1Lt<A%~GOSX!#MHUkr#}@d(an?8k7f@g@Ms^%;$_X}qoimKZtiKzv1>c~4kk=%=hPPoAusg}A@^ntKeTm<L|sBa5-3!<BoQiKhbS$E>Aa)hyrYa~mFo)>sFtWvjns#_0vs3A$6j&}t-ma4xxZu4L|N31x<rmcP>7&MJR1^r}SX5}J=oR47}UCmf>A!DYM=EgB$2Dp+W;gFN~2Hwf*|V1|7OyPMz{PQHTi^`ateAq+;Ius}zDqHd>61`^fw9hrKHlRA2%ehA9+o+2m7$Vao{Q^OWn3s9k6_CxJ+OsO(6f}45OI)SeQ=;?w@iQ$dRid>xq7GV#We(3=^C7~GA?o<TR^YB0iCFErKisUw=P?Rq+!|K$fxtE(?Zp??tFsYgO`LLy$vbx%`Jvu^C?N*v@<#BKgdbzvTU&O2tNw6IM1{*5jh*-*cQkD_D)a1S-xGn3+G;w|!wz*qk`HPk%{aU<0OV9wiN@4%k;%FNVn6fnlo8Q<{jp9vM0GA1<z1H_Ss~RfGu#ho)3W|C?CicT)g<fAzL=6iKySt6ZVsD#}XWH0+a+P1x8_==tQK(Cn!XBj?=C^osjCBq<y661UGTPMa;B77KW3>}x`34C&FFJxFq0ryA%s@$9{ca7gyv!03iN_K9oQ%~KRkK?=+N!#Ylxe<H{JDlKbcgu7;qB}z`{HTl;zFw^SVImOWW89jwq$cJOPh{6vFbyH%_T$`lDIjOLr2t)lD?jqgmy@w08ZXUA6XX&m24YTG29_eOyW$Y+!C!i8LPJge?lM28%~tC>p}#6<G#s6_~OuUVf(*<3?d>-=A5|Y<X&Z8dHX3KWp={fBDbfbN;TE_dW5J37}MWo_57Q-gu0*>f!v^|5Zw_<==qS@0RguY_n1KRJ2X+3DG?<NAnMRh&KPx84ysF7plgI?7D}q3?~JL|L5b2V?ZdEg(}<{4jg!74gUdsnlx%aMc>2QAB~ZZqapqC}(PfA|lDoz{A{uZYu2*;IGpP7bzckpZ0Z|72Py#gqqBQ)n^`qF;I-$%Oqv|^+GhWuSt`Dyn`m^5Fs`S^Hd01OhypAxhr@3U+xrwY&NJ0Mmr`XXtPcrbya)4lZ1E>ly$k*B5#rGq+G~mUscG>pf56^_Mj3GWR(HEI<F%O-}gS>{!5_!M(#=yUk@grLN(W%rTGVIWPuP&By8JpPMP(yQgfTU6W79uR0Z73J4!D}qiz4>w*rVaAI2P8Y_TepNbKbMozNNIHJd(fQob&eG&G`={IIsjk<jk*??Jx7)OE~JnzxGrxXwU9MG>-6VMVigol>h`W`&oc_LYxkPk9L811*=~sTec9B;MEg#;l<Px1rq*akjBP;Bn|9zfdjz{&Ya6pNdbo1{uT$m%X6vvf?%P|0Lm2^O&MuhU$)LLesY60~qH-Ok5FVC;Fmr<<Pj<jJkJLlyAtZ@XFG}o%-CaCfm^8OpxevLrjnF(4Yyi_RF~%t%!DzUu8vrzv5_F*WG6kd)2`+X<vn)p$ESN85X>gmp8L+I99Ai7cJDAw)L$D_GYacLy%|X)N8-IB?$f?DO^mpdz2|I&OxlkjWCC&}Ig~qz>JcJD3Wc3M<_#Tu-Ah`c|L%>N*v^HNf&O;5Tf?M!fmv5@Mz8ev(^-uxJE+3Xk4qHo#T7Dd_fveKsY$~?{KS#(d-zw}VaQy#Z_BzJm&}mSCUD!(Y6W#WOZOJ_GFNQykx*vD`R|DC}(tbd@$lut+?eUv^+WquJgdj1lNA8CMHObew!5Pw}t|a2S;q*Fo$;Prw|3qF8dbexj4dlHAYa7pQhj!DhX<#5!NH%WdOgR$Q+y2(onfjNSp371(xaVM;pc$ncU!O*&R0OuGkV7k3*RzaHm_SouAnT~UKQ1Yv9onALyq$|zQ@%hcP4rt@vC+-JzT3FqJvY(c)W(onFnwsY<&HI@Pn~lTHB3KHXE=UunpUxEX|cI1EV)5nAP|`jl$rtg16!)O_)|jjFyEUGb4aq22a;c!N^sRZox0BQX8|d7St-@3AE)1<AYNY_k}XplAfW6$HLE5`@Z2MKtqS>43#oXZ!n@uv2xvu>IGzd$(Iz)MXzZRq&9pAyQqsp3@xUZuENReWgB-%)0=4!e_RoS4rcEZgFT&=$P0dRF$rpAqGJ@?A%~4-z*UB|PzsU;v;b##D&!39B4>OtZ>1l`P`L;$+v+&u6QA>r*QeI*26*#%z;hpcLMyWQ7(d$l)9V?BPNL~FhGLfrC<0u<3BO@&qGPo4s>}G-w&&7(aGVl!~7x5nK4HGUSj@dgbDTy+`mEn{M6np?-Wo31i)zt5x%-4zzsowOo8lVYJM6n7{Kl#f-Gae1Q)$}UZkXnW^q>M9^6v<Ok<0SPz1}8IW$um|lEPdO)g!c(2xHI0cZitGR+YsD=Ku3B!4xaDo0wv}o!--Ng=Gq`?mx+fpBnOvLja)3)c1dtU#iFefvF`Ru-UAz|=UW;7zt*9yAr=@#uKUdB-Ty6$Nm&0Bry|7nM$Y!w{OcHdMf|-a{Ny~FJw{3_R`)nzaBr<SpxTja8>W`>%H6ZZb+MWV8blE`5i+yNZ*stPO$x#uCaHMky2`scpr*%`ztYXsMOb_w`<n`T02jS(e<M7IDTKeFp1vU)njCMIGP=Z>#x1U;gFc>YeT^a?C28<N7DS2OAq8(LM8AJ^BIny>OKPOP<#AlJ@{^C;F7BhZivxI_6%Nk3D&or%_dmlK_=f}j8}DVL9CVWdnVTgfJ0?6C!A@>etL&y`K(+(3f3YlmNeYs`<AO6oV@WjEPHLmw4Lp1iA6dh|r3MN2E51Y8{|3(ytWNJNAd?flmdvlT4+}uSO8EGmu|$D>dl+E=0}Sx?jP<V^M$q<73%HCo_8K=&SQq-CDpi~47-_Rq-Ckjr4B3E8=La^~8Vmk0Ya(fdlj2|W^vPx7hK%~FJn<gIVxmu|Pj*MsVFC8Owt(|Dx0#uA!Rb~C4g(QweZj)>L{N+zq=GF-5aXx?t+)cK)oTGj57S1;Zv6WQ<_TOE=;?q4J6o};nyWz`c7+DIayo1LieI_|qu6Ywx&<7Mh6Zy%#VV5mtOF_qsmHP^AdOSIYA}LxR^xqOC$l^vSEC#ev`O?qss$^uaE^BC?JWqN_&Im#lgH3vp`cqZ7Fb7(LYvglUTq$PH0kPN?C(&?(_=TPqTx>Ln@2B2N-)I=t4q-FALIuRtQ@#M%XYYB0$&mf>rVeZGo2j3qL|!!K|G+71D&UFe=5xZFb?ziM`B;9rV4F9VCRS?=5rEY@xYk3#sAGAtTe+ENvnpGWDBBs?sG_*Mx5<K&idq(=NQ@x-A7m=J$_}3c#Cd3141|1Fqi;8Mjkh$CvAdA6A*u+L}gGZo6SxY4PpsiM}GGD>f3rTJ<g2daovih^(m|9i=OlA2gs{HZ1FNEa^6Z+-(^huBT<-(;9$!LPEyGvQIoVkO$4RlBhmIBCi|;aZP6|l8rs)fKuliH2yrvPfYDJ{8$bg>KOj93+Ed*AipDOuVwRuKC2=!;E+MsCApUePnY>!Xk<GBMU2Ey57nei?{J(C0$d<k)`qVt>iG2p{Tdd}$$o-Y*ls;fmPAReJJ}us8X~`0l9h0Y18YJm5Wti{(u0{5B)d7ovkh3B~Fu1grQkY)3cY!4oi2gQXE|B!g!-_AwtE31lAYhK?Gg3J1R|~r39ohrN<BSFZf6-ijrPWk}MO6(IsqF=W^CY4^>>cYE?(9X_Pf1r%@}ch-J)?;OU{DQM_?6EX;tXM)=8E3A(Qo^w=(@l__50`xZw)+=YwrI6iH!3E%Bk12Wbz)_4EOTCfb6O*W6ob-)=UsQj-io;{>%3}u2=kVq}#WNgqHrx5Uh&toiEI8b@nYxBrxnc`r6i~v95e?vPe;6z=4YEc0$?A5^hv4PRLS9I$Yuhs*<;9U+u=jzCepE2CK(<AWx_^`ti}3eBlB9l+?ubi3U5lJd|#ObDeT8OjRJqaqSAiuylp}uHm`vE)TqojR)v`O^9+7Tj@<ifFW;-U@zgcrs-~?WySNanO=*?@dJq=gsyD!N5&MPzE^3#{$qZ+#+o8GW>i_4jmSG5JY^_y+N`!3*yV#6q4GzpWu<ec*79yG_U2Vog;Hhu0kCB}rVvA_|MVaEXyGv!UqCLPSLWK)6-TbJ=`e*&VN|x}7}BfkKrkoLX(7?;eTVtas-d(fR@eXCfEn62`5L6yZ-dhJ_3}EF1@uJmS`arexkfkCQ#&i$kawFW((`s?|6A1Z+LS8bNYPapt>wHS;A2q^iSkx=k#0_m9m@M*(hZ%wqr8b}r|<L!yY02a#TMP<;VxPf?F#VY+c(wIW8^NRtB?RU?T`)^y4{Pk%>_3eWXG96Oa8SRl4-{*A3^=D|EgvEu==Vmtsp>KH>Xa(peFav&i&G0t4nL)x7Doel?>($!B>`SZn_!WLR?wCa+S<aeznUfGa>QS3?j09wSMmrb9W%jRNLxC`;f)JU70%&-%d2GWDdY`tt?dT1ke?;w)y<ZiXcUptP?Bb7A7D|>pQ#_dHMNfRct~I(oMg&YnaRe+3nWt8=-E0Q%KbZ@=I6N%}M(p@TvCQk`fKUV!Vgj9MwyoNc=evy*Q-gytT=Gs=Hzu_6-Azk@Vvf%W{b0DesSP=dRGz+f6=;GYp<GC<@J)<;f)bd7I{fhP&PKr=lPw7N-1qk8d~dYWc{i;<+lBNxuXb;Z%VtTe>FN1jS3fQ7iHV-}Iv#0`tpN?QKbFKh8c0lF7kYt;24E3)QGmOz~7_@W-Wfz~NAitAhv!{3Y6;??tvx*fHvfH94kmOcNYm()p#Ry4W8eu)mpHG-U0(G(GkPyaFYm7e0|_WnE)3Me~h83OviCA^BXWq6}O+08Rir_ADyL4?m&Y>@YIRPhGsqBaQ0X2rdglbl~EfaM`evyf|N|m~~m6`s*l<Ui)(tU9nM*Zpb+JSpXOhf0Sp3N|K|KKh^oA^%&U_ZieSzH!70zBw_0t(5%{2xXkEe8O$>tyE{)KcW?rg2%VC4)=B6?)y~4|KM=!xBqXHnaA&tWuFw&$W;|9(GR1*`szS+U;iN(;klqIb%Zi#bgeMl-763w-mDah6bK1bC^LYOic#bw_+&L6bF`#B28>Bh=V$?ww|1z+TKry)fL8CRG7`(a`Fl@HtgTh<uIlG%Zwo&u%vL56wMB|Z^%&`bX<JBepSbva~`}`&keM(f)(W<B+454a1d3eHroHZ6x(y)-3Z6OoWTKoI7|2CVa70QP8ue_-6e3VkMt($!rNuj4b^!F5;l7}gp)@B=}htJK;pcD$Gn(RD{hLTRcieI9!)>^Exx5DTVtao0Y7#>3N-9XrLjgwQPI2nJM)Jm2>PlSD8>jXYD3+#AUdyrFeO9Yys_tP>@3XAtvd=6Ys45tkiu8WenbS6oieQyxw(?A`_on~RW0)L#gsD~0ILl{1ha_winOQ7Mo2{(|A6kPI2L#{Ak9mf&2R7Fj*z>h9>YU#-K__&1pfOfxk#|pX_aA~b&{16~w#E_nza^R>+vqLCN8*h981M3x1wPnR8>Zs6+Er|*d8<a{MBaT@qtAqEymNG#jGOBd%=N!Os9KwmIE_|GL7bl9@g_zMRWM5`@Lu=EbT5U0)T8aW%Rj#?5SWM8uyDDd;m{nBHm?A+Cgwt;~ROGb4<5bd{>}&|2@$QMGv#e#jqLhtZpaDBUZ|uf&l9CA7=PlVT^hc9hvzn87l|(&kv;9XvqgG(+S_Cdd;}wej7D4zOH_E*e;a!=L{shI(YzxcF-?L|ST!zG^-mo+G8C>Sanao7>bdcby@V4S0_kyX4>C+7Lahr90++)GKSeMj4J|x@+&FC2C_K8UQou+b_RYvM7&#*6s?mY;5Ok(NVqN8{dKq=VDKl$+N{L|nlKgPiQksLd^?E9-ERY+<za|<POFMM}x>aiJVv8xb+C>9&IMpnwTxT|M2EaBZ1fN<|LDYlhu;Yyabo>URpm^5`Z5=Zibze9P|LmBNu36|;dz>E{}S`y>nP@AkWNP&X&*ivVK$is+|lFZ<<LTgE+T_AUAh~3=#C<$5@>EFd69;(TIQ0QNaQKtaX1iQixq&Vo0RpGkEoha0-?v&6>?#q4i%3PwuA6$b!7bN`o#~;yrNNr)9yPOtxS@^1rh^J;%mSkpJZI_curzY@1O?ku05GW*r4?P$!T|<%v*ao@(6lj+j9LJ#<oScL%rjR(QN3%D57RfmOv9ti;q77yW8z0a@6uztsE)DFSOTyq2?P_FXn^japK}s3j`qjEXRm+_wHETQ%x=5BoJX{U}>ns*tt#UOdZ2MLz9N&W@Rut%WB%*nrna<u{E!W-GL2FIE%+G?g6X4{*FV-xc(4f&h)q#f@Y4n8BXx2q&bs*j=G$h0A?Wo=NC|M6t4j{OrzJ0unw+N9z5{r1|NzU^m9wKGEBIKSB>k0Q$ST(G1T-4?D<0DrKNORvrTjP-&h?qISuR4OcEq1?Zu#?eW+AAT7j0n=>7Z6Hp<$QeLf_XmS)66)Q+)F5>yky>O$a)=KAv8|)a6J&a;}Sqs{0cVri}lq4FsOej*1^ukjRz;n0h6#?XCjwXiE@hA%DSKGA;+Oi0ulY1%0bb;hP1a_AR18_6!}7WO^_Ft)(Zy^z~|gB`!Syr!Pw6Fm;y<8JqtR$M^K{Nav4`#+ke|tx|L9}sw(pH>i5I0IH>+QmTV#U&=&sS4rsy$w6P14k(uxdEHtbu;PrvM5d&c0MX4O!y)v7Mvo$$+_sP5hQy)@Kt^jSPpNz};^y~Zu%e^wx@W52^GDJ?n++)KiyaV%$ecJu=l7Rnml%M<L_Wh}Zhra*8>d+&h;G-18HxyB?ezU`kWIseDj|0?@(l<+Uw1Y+H<=J$B%YbHpqO9x@J2#>0E>SVA2h;&&Qo!G*!DycOW%>*In&3RfHR;*B)#D>EI^b4}34o_#WRB-Y(#aP!zyGE~e%9TMSaA%3pIaNlOm%Zgh_=IbKkzezGO`YoMB6Hut=Gg<(F)C!v(+x;Vz{ch%#S&S)G8UX=i~<Z)s-J-2@qu3_oB_rnTTvusrl=_)Th;;PR@#1*T_jUqMwJpF@f<o#1L<C3^t*P$7N;}zi@2G5l<~bv*wug2-5)XbJQU^cE=IJ40?x@QnhX;zA(ls3j4AzLZ#S*s8KQaXQfgpdxsO_dsCATG-#^WsW>EFl-%yN?a<c*%SH!pl1-NBAER7L05^UxA*t|eLT<m7MY4QWGK8L#FG*WJTZnigiQRZka)e+yB$GN`K=}&5Qkqe~gGxOB)C!`r@K3!X{>iY`d%C+VW}oe}hk56EpPP~>{O7^;{jr4kbJj2^;-^NldRj%^jCi;nM9(JcTM^T*6n+~<RG&d7?`Q4R1b0%Y=)pwWbP$Ff1PT?twqaFJTQ})*h^zf+o_t_*-9>PwVaIqpdzr}OQ-L+>tCtD+8R3!zn>Zl46piTu(5`XTEM`}?Yzj$oUgBm&o`ue%S!XQg+mjG;5@(_V5C`}dtD*1Cgd{x^9MP32=F`%ZOl@0WbEhiiVOEWndcllqAWp?!7>z(qib=lA*T!QTXkt!yml<3;<~G4lkD8^Q2Q=@=j8W?>clcCKNLLXn@0BaT@yL@>k*l@}dh^vueI4g&rNWTB0k9yqSc?%}*CE>z1Q+UlrMS(#x?(SWWPFHq*XaF@&|+ws{mZ3m-pj8B_oTKmE|nc%YKoq1K{UF^mTo(B4iNZ`qj|Mz`I+(UXErYGQ(mmO+Dk2U{yUUWT{9su5xF~HXh<-@Y$gh9&}oTQPa9T|6M0Z?nb6k^0%?8=R+7cJ={?QN_S>D=MgMsXawt)jSyHH1*xqpUT3cAk^vu9G?PPa}Eu*pkGR+)WrY$2v3`L7p9JkOAD&$Q(Jw!9B(+2F}S9paw_6(%)U_?$J&v9`o>4JozoEiIqYyeb)+@!I#x!in@`4LE^<1<3pX=h1@cy_j1JU!)A&JULMz&Hqwh@v$zrNWtavq+@n$dLM;R0Xg92N;iiWV}ui)&)EXENJVzPS641A^_0X2f?r|^PHD7?r?0-lR`P-3*zba9b8z2<}*31K&=NC1KiQyEZB;`WgB-Q93Tv_{_xEqw&~U?Vgq>1)rJRXL_;ix4Xc|+^N&GHEo@`#jWX7ShuPgE<I0+&slqCb+P9w12brc)oT-o~nfqx!g=z}=c;hj{>i}>Y2=odW^?);4_Q?cjMSV)IB)iBdU-lu25n=#DO6aHlsV3;92DXOjWVz6uO{(NoNSIxHH##^864CiK)0P~d_)vD`wRlM&MS2<w(V<we(90G7#Ydo@nqI}rC*)!wH8nf__{y$<cg+73Gmn!7AJ7odDJ;#g`7_kN@x2se;%ReYpBR^Ux&fky5Va_O^f8YM?E%EZnJ;)x^x-dG$NSE0y;*jFT{m-OBFNm9SOtW$xrkHzAeN!JyxhplaIER|pjr6lg?N2aH`6Hoapgt(0viMBdBtHD9ZMyu!MH0~EmAaEylO;~DS<iNqC-J4+f1CpZe}cgv>`~;?W*TsYXDPP{_uxA*To3?5B@;um<UQ?Av}C`2);TCsh1*(q12OwW-cwF2XE5VSacgOYvXeOid@L)Xuv=Sc+_me+rzHZ3+vFbwsqpl_FBhA81NW>r-3CLE*S(Umg@OB==@aRca%Q&0|bNOQ|=PhIC{&1l;|l0y}bIhqV$<w<m!H}MS^+e`t5=f8O$N-qHAC<Z)Ib7AxZ`NQI@7P{&d%<Wa(O4IS&lQ%z4`5?GmoQUBfQhvThjaVy*Y8HQKTGDo%?h5|ELo-~O;3nf)cPqs83p=2ZaCVyKehT6FN*xCu+x47uM1s>a5vxY&QxQWyW@2nIl9``z5}fo0~-s{6mAn;1OT<{w=dO!0-8Wk3~koVw$?9*yhxe+T_@cHoQ=91v}xOj9d3#>hpvqR3?fk6iw!%q78qWvu1bD8$`Pxw>Tiu1nY=yM$Ej62i74Rqb;Oun~RPXO|EX0SA8{=0?=!e=IBvnI%9Q-~5;_7`|ZQt2lZFW_QCDDtqy*?gZOHjhnmXyDR$1&T$=o$U}gL?-CnR)W;xb>1?Y$GZ_xW=9CDU-6+Q~;=gSx71<JrzERWjui1WxXxU8<4~gU=kwy5FNYHu)y2oeZUeDOmkpp?^DX?xJp6ev~04xG2$`5J|$uFY>PR}{HY5%DOh98!}DXyE)!ZRcL&sD?XSXWZ?{&HaMFAl^r4>+(Sm#|8({JdyFH7w9U&8r$JBspotT$r6!IS(5rT78Njv9}t#%+Scp2Eo~0!f9*f-?X)2AlDM>5xY4#q7iw|hdmuY&r~}Pa7*pTTBCx&%NdnQGgL^vOr&{=njZJB??Z<YBOD;c^m3C}!UJ@tgO7OVw^_0jc9%CM)koI^j?1t_Z`~`$RrrlQ8%a*O)@l0Hb&7}8iBxtACj@wuPFnFOfLw|t!HnIh<x<CgO^1rk^HHB|3+)*GgH}ZI<(OT?%^Vd5y(q*p_+bk*{-KwJLTW|LOa!p6>ED)fa+g$sdGQbAcn35xYZA&h&;_zGd7k79lM|jR?mK2gDhwJVX~;Ms_RdVl`;HA9`w_z}E)k$Tb14p_SO+54H=%*BJ8125t>ZSfoN+fpm|1xZ(g1)u74CBhJn_@p70q0pk_eOoOFg4E`Z`j0I8Bo>>w&GL14Rrzl&yt)H19z1OR8neFAw?&0i%HA1(p4=zQqntfjk{H!%LrqL#z@d2<yvi&09ygB9z>zKHC|gp3{!BSEA+8VbeY%SbnM=xdNyQXHfH=ei_|uI`JOpj04z2N$vJy{$W~hCb*T6qJ7Flp<%(A{z6iG@mG>1^`mHbpO5UOIpp@_sG%#z5;o$sIoT6!oyAD20b6kwJ95M^$7x21k|Ie7$$y=AlJ!DAb&&VGME>RU`1Y@5@v+S>he;i)N@sDO$=I0kGT{djbLp_Ja9-+=^9R6~wD;?~3}%m>gS7!~j23+fQC;{xM+>D%j}lX4nLV9dmt~g0T9mrEmmpxHQ8fW8s*4mGvl&pr_;W_UfO|GKD7<-II{ir4T$Qkob?Jv4Fv%3bw~QD7=sHUbNt<qti^i09>HmmUH?MWuDbBhEH;Ra`DKGlw4G#J!D!$%*2RhDDW85Q%wb!{$c6`2l+0M4RS!W*^V?{<p5{9V;mV3^XP<f!+Lz%6I<0@UNzucFzvx~}NT#x`Ezk~Pk6UY`I-jIv4>Sd`hm579D*AYO8JTHhF7&>dkUo_v!zo%{1arqm!o`g`io(pvhphQwa>QCW`;g-wFT$mrIgh_H1g)!#bJi*^K9#wQ;z(%~Z2eE{ITyPl8v{@av^TQ>fuSOsEWuWQSntKOE1DKT&rQj5zPR5EIwws-g@%EiMflgQ@3@1@+5=<V#LPPQadBB4goYt8$UQy#f7=bM5DUA7^&h2o`$9@AY>{cq@LoC-T(+epLDRw#&f;F1I<Gv(Q=N(YIz9uU7mdeM6<7979Q^o7P?eXEY1muP7!63IazkRC_H6M&ieq=IjXlPZYXvk)rVVQ&mb~u#8w%2|b+Na3S)`=~ym5G3xW%yiqY*r${t>Qa=L6Js|SA0!u+X&2uEgjjY<W-;eg%8+dr2G3aa!8-uoGf`e*cv(DHf_TQB!nd_08zA0=wTk%_O+Cm9DqRUFG^cUzHOe!Ix<N-?CC3jH!ScjipZ?ZHRBpqVV`$pKIr}*$2~AUh!9wACevb|+VV|RC&f!rdaXGS9BcgbY3|1i)JuOL+Q6m<!TmxGM?my$fm*mIKaQKwjUF*QWaMth&LZm5GiMlLjjs2l#J%9rf~(lrJ6GEU!<bRshI>YK89kYc^#kf!;8G@YDd_#M4Y#2cGVIiJ8BT+Q7-%i$rzoEbsCli_ie1OL#`rqU;Cj?Q)AJlMMBuo0!m&lqOv$g@%h|iC+cM4ca&Yz0o-rDsRb2fcl+kv@C$fN}PVv_c2NmAkpggwUOmOisfIfQWJ)Y$};oZbtf(GtfD8>_>5aA^~Aw4kmi84fvxt<ji#!ZT`Q&T2oW-((-S=s}QXy={&cKe3mKx2!l1zAOQS_!i*7oje3!csE#E&n#J%}Eo~@T9xJYeJ$`TkgsPoBZ*qNB$e4x~98Obx+e(=EtNFc3K;){B4z=g|)XSQX=+^2Vx?=KZiDVB|2lV64FQI(&+1aIe`Z*dE;s3zEco*fRnF4-JEg6aI-6YG<8l<YP!IK&*3{WFG5uaN9b(emQ-6xZRlt6WcpPVihx&Pqe4t(BeD+=6T|mTk0wb(5ecXBu?J9?q2PyT<2${Zj*&_jSNbNPv4gltA-6UZhaSn}1*fP?Js@CN?aCYu?i~UmD1#KIuh{{+CI%sSj?rig#|&kXio{R-W*~m}_$OU!6D_HDUJmEc-1|7Xy1R2-c~L<NQw4r#uLPTj3BfQL?^z}6WI5fFlR!@|+t7NQPf4|*1iXdeSr!VH^DRajbn4iUdGv-{4F=mP$dFm$h#+&ze-^yYY$s7&*SB1m%Q^a0LL=)Zk~EU}+|??aPy-=D{(L)Kd0?Q1FGWSkcG>fk;h_gagu1G^s9BaV2zY`PCb$qk;bFk1lkKH7LsObp()gyY&Y(uQX*6vW>CF+Q;7GV^mA~K<7IuXwK`}StKkB<7oxu;gxE6GHoLP!{-3xU2cJ`qmVsBX3FT*57&?6V+=c9Te|8X{d-JtXw0qO^_9UV|hl0ptMjic2xOawz?Ak%Bhij<YevG35$%*-0#0nh=-0Vb`GL4)KnlI<nH9<E9sdIMLBtcVcJAVV@TmRlM<a+-EVPlqNPgG+2d4D&*8Ah1*t6_HV6i5Xec+a$=jEJtitp3xg7@0}nK6rmCp%;v(OBJDn^_vwcT;e;BYBGr0tIB|xKT?|K-_7JU;5gFEW1}t!P5yDtqBAtsHXb*<bR5RR!h>gP`Hb|)Zaw32OXsyGP_gZf%H^c<WRP2I;bXXW&ADyCk1%iKrXU-XiwhgKXn+YB?A^`#riHHQL(1FMt{^`_LC6r_!${`dTPnZd{wA@ZwJ|V+L%x@YNK@>CyYOFZZ710{G|4^Pu6kPCB8flD1r^4X_K>`8LAUw}Pxepr>mM63)zO%o?%^reB>=-JA2&FqFWQIq=lmGw(5?>GjOK?+wMsT`#-5?!xUTcWFV8tR>+R9hw+^--GF#<}+TA&17&*LMNFk!pWME!2Y(V%CNAPjaVLL)mN``DL0*6~zFNPi0<$29L38WTryh@dDK4yr=pN27g^hXyb}0b<#;fev9&HB0U|)N$4r%a+F{9~HI^o`<8L4kn;1)&K%reaP>33eDs|{d@`YSYctx<X6rn_~#xXu5`32gl3BwEmT1u5PBd46IVnbFs|Ng0hYo&{bCZ4nY_ZPX(GCiT?h~-3`IE)WrlM|ySHLHDD?2j`4N5>QPupFgpigF#;lzLagi9gh{UH@sE`XDPsxm=$N$3Xu$!`CQ3SKCT!a=#$S!d)8zPJ)#@7iUHb});+~>q18pp@Kj}VhkSvY6L^!N(XXaqVdj!4ifm&<t>bFulh?&Ts=#U>FXI2exkVf9Rf9t7*~Q(36_f5?&LsurH8#J`!K!x;FF>&PNJvJpZ$!Hjx*4)QkfqY8b;byye_h%esi(jvHOs6%Kuevc3|Ql42i^VtWB1btGDDQ;NA1_g%fgqWtm1*X^paRToVZj<08EW`^U5E!iD{!q=$ChCTs`+5yo;tsp*Zytn(iup)He_i}%hFC?sFegOiQs6paF$2={(!zvrCSj2{9XrhFPQDUt^wP#OCWldEB32-VtU|`BaAu;k8c`6bZjfh!JA}(hpo7tHaAGGqE3%mWk9m|~-z$TM0zF~e55yE=Mz!BPTtmz5Yn?F;=SuA&mOB<2IhjpaO|eIGNUv{2hUG*sP=xn%P(X~wW?vTZ)T8OSI7OVS4=_M@)N!9FenN#@M*1p4h`-U9loPcd;|q#x7pzQJA<pD`Dx|!%U&F^l|6$S~5o4IUlM%(IMb<Nyel3~mA@d2AiLjtFiAi*ahaJ3*Cd7m=#6eB|DmWs^jhG!0W*SNIjHVhwNSMsRKm`p=#|l!98{*d8MLQ?V{`KDcQ&4lp%=d^nHJ#7~#YDJck@;Apzx3LUt_h5bC}vvRGtB`ncX>V_S|YDi&fj&aAOl<cB1vSX>g^tr7LO3!gv?YM!GdgZXzn*Fl1fx&iqz;eHrcF6g%hmtmU5{NQJ!RoJ%8}-{!nqgC&kPhm0>6}v`Y{(3-B@}L^5R;yF6z0Av{KkJeklUYHUY%+~aBI9kd||zHEk617!pcT7j4{ma`X;a@wyQe>VL!tXy8mP#z;oW;`WC4j)LzlmX6u2F8?oV}kNb+Ld{7*?cz?U+uXur`K@Q^+t&W2}KCX5Rrzt&tP*Vre?u%S_#pb1R0|Kws&aH)LmmDEc-uD%5#}N;F0dTUP?$hlM;hSw-+~f!Z}eX>^M$uz=JqrLevN?<%Q4>5w&Tc>!2iAA%n#f>Vo%Ql0+eaLVuL(yOW&Bo}f7D-uUWJ_|wJ<6*HTMav=#K?zQA%7=qSxvI7G+fB^;(@XSC66mK|;9GU-pB*mCPu)aQ783n0%$wMX{%i`BO!bFij6$2$QVwqrPQ;8t+Ihs~zV}X@-LB{@&58_$>#~dj|`d9Y2MvXvbwrvbi8Ju4Atuh>X93J~ItR}qwu<7fUwii`_k8p+k0yPBz+iRU(;ZZM_?w2|yh=N*<DOc~Ai-h!n5ek`xcK9*pSHffwJgUR7WH=~-{uS8w4U}*b!n;zANW3wZAc_#B*#{wq;%$aBKR>@+_^Nszu?4547CuvjxC)6iWE%;^PO+Se@)N=#DS0&XAPh5QMIbUx$RA}6lrX$17Yiv9CeaGRBMt}6B9*a09Ik8OI*20F6pObD>ow**YaD?sJ60#184d0KP*IVXX?3a(l3A!#VUIsD_1j9!w2ei#MU%9Qn26|&RM~?kOGELhC*eWR;7O2({T?wTV;wvaUq>^s5GBKyV1_c`oGvG0x9bO@a6(fVh`mEFOv6M}UTCZdW??A$o5MNkLN4+xBEoZ(VNr}0=?}ADGO~OpBNSR#a@kO3s#O~6R3yl!pm~Q%gTtW(L<l02JPUsW9Wsqwo_U8PI$OldLhM3`=!eeqQZ-*a0gZa7L@jM>%n1s!v;hDV1&YDQG*Kii0?0fR;fEBTnum?UVpv!R55#DSVZexFARq`30001hv7sIXTKKFHK^;d=25bkhSn=>~&5IHaFu%5}nNFsE4UE3`R(KSC?U-@%q!52I;G13+Y(uEXC$;O(BaT)HL#rq!H=5C4@(I)ub{XMd<3MbBnY$|v4D;s`s}V>ryxFn2YZfG`V@pN?{RM9YY#ap*oE!dDrIsfvq~57hPvg_*@{yN^H(E_tL3gx~^o87ONggU>0Yi;_-oeL7PWLGUdEMS0=f3wovywD{cK)G*>lvu}Kq&D?ekv?9Ovaf*Dip8U3GMR-M_7(EhP|*yp(jh#2){e}UNgrMXcQL`IWQE?%8E&R{g*A^A05R>irk_8(ETW?0cMzhdBH4Vrz;hJ2eI=ALm7@`qRW|#Olf_6c1=zxsOrXu0A2Z+o2wzOhGmqRRhw)Z!AQ#dKN}}rMr53f3}bZ&g$!tGg3`9RX7z;~-G7URvkSb&KBFLJKMDfy4yrCGETEQMz(b%(dp?8pu#XB2VPObAQ~kETVW0q(R1O!l$x4E_LqTvHPgzXT9P|fJDPy@Sq4VX2x*se931^qoM4Gd21*o|R{#C>GhzB<fnU4e;PH6Yzi3Ko$$k!lFomcsD<iId~3qZs>+WL&FRw}vW7Zw7@gzEGTFn}US`Oy_}>y2lt%HSA5?HSY!6E||ig&@L<0RnlM4D$VKHhp`h<gAPFq>KWuQF$$R5f+kggWc_sq=EO^9*Zh-W*js5c%oEN=4eCpFL+*2Gen4JQUm3X{7~ec$R4ZT!kjpkVy&M`!2Hs0=p{-1FS(Cg>hbZ3`{Hhu)W*hNfuua$fXfFD$pfH~?>Q4M@<5eAIN{vly%QO$8RUq-S%pcWX>E>rf&UY|)cSY3SEu4_P`$N7mEA;z1q}@N1Rpd&l)~Z}b+qPK+gQ?Z00SZcU%-gM&q{3MRu7K78td1HUZBi7;0vs&ba550|M`)}^R1T{403RyK-~s9`(gqb1{hlugM8Uv+i-FM!oJC%nMTF#x9g=CX7zK*=%DiZM*0HGe<4ue{LP`J(-{FH=^Fo_-3xEH{l&5f@`7yt)EKVko;WnjU#R$QOPhwU2J=`9W~Z)DXeTR--DvH3G$-Iwx{B=y5uVg4iMwysS3?mtDe;jZ<!q(Ny7ad{g|xBX6-OLm_Hm8bFG+&>a3O4hEU}Ob)n^o_2tuTPCn%K*NYU+;1s#Z{@gvlGYw{eu9}B{*GTt!k$7evGUIiVvBJn&5QZ`PSU|NY0d8Ko=wzEn?G%*pi!4X1fvZEl|DafFpSO{p6<%au2KhO^Req>`Oo{|XpI9RYTb~TiLPw?w9P*mzez@2OkmcPvSU*IFvQXsWDOK^%M@W1$a2-1P0z?BsDhFIT)RXC{i$2)3J<31X_&Pny?V|19vR(OYSywg_1p>vy@twl~zsQZ?hBp+yplu{MvRb(ooYHxLnWdm(5F9fhNAN%z51!P3i<bahgkStK@ik3mO*ABlI)(F08dt&WtcY|mEOx_0q_;Ti*XkhgdT=#&;DM=*4Korrhh2ktB2+d~c*lJHrc4>Oyj8AFxs?I;k%pJxSA~F;bKs77I%x#u#D{SVUo8FF;E?%upW8evz?;X6NuQANK#6%tA4C!htTm8@mh6S@)lQ|AR<_*}6){(tscZs4hD|k0tBW_5L@OtoVn1xGW@xzLC#!L1VMg2ei9s*ilJ$^y(hI%+M0=g)Vsmj)((v}R908Lj=)z(wbTAfO}7)k?Z8RS68D!4xy18t*CeX4?xU(PpG*vp86LI6p;y&E4*&D$YXkuYSqFy~i;w9_~aDYhzX2jUq1QK2;9Z^&`@YG}IGRf8qTH3Eeso|zt!mlv0h6q*EQFQzvGubxusjAB5d0VF!7_2@ho<2!Xzxq^EcfF)?^V`5Y|zNV0Hf{13AgWTnf&-2-Tu*?mhql0z2o0t5^tzNuzvpDukr15)oK@mi#_P3Oyy9hzttm9GC7nahtt+)kW@@nazT2sX6o&pt6!0bPW4$bUKI(_(ZZ&PIc!$D{6<3r{tvJ&gN*x`GO<{dr+ZOWWKeE>yw7^5<+FqN8hMw(xd&2id{{zegb*n!#{3Ak-5<U7_l9ReBw9&`Kv<g=_+9`<~37>1As&Et?C+jAusiJ=T@a|}EZMs&Hf1ID}OD%b9+R*=xaoU0a$@9qVJuZ9}gxl3-o>t}1%6m-u7ZwEhWMC;kufuhu`thJYq>J@<f8FzBkdF_%;%!*WJ1z>HvZKOr`l^;MBcqFL@qXTH?Fl$@H<Mm1hF}=ox<or82eZR?8u#PtUQw>%}dB;(me6!#wjYYpoRJr8TcKsXfz^+$@H6s0i^Z_(c3IK2B%9HfbvKc6$E}11A08AkYFb)>jd#s`ctXa|gb-p{&u%|=%r>GV=?9@qdL|%6}0XRe%!fVG>o_FC`-*QmrCE1&?*qsZ^cxbpe*qB<9BT`my6*-9MEyJr-t^b8hBN2XC0p3WcPDVT`59t*AaND5o&76WYErvcrJN$AYB!*e7aKfdkTlT>ULH4AmV$$~4*pzNj(U+=lXhe6INm>QhUdw1E-V~&5rh~kwKpEB+U>QVUu-4NB8m?wX8A19`uS$>{8icCG;-lSRf+$P~9@AcIzJ9o&+A-7(6LtP<v4-Y&%BkGd5a@Da&hC@`YZl+T<(z)5ps6cSg*X8>xyhE&B-D2v%Frz8iZHeBF!|Lb0|JR2;15^S<ByX{CO{B!jY-rw_j7x4pHm^vp3$D(8|QEVe?Q=LNLHKX4Ab8Q-gBJP{ZW95N@C-GrGUf5-7T*MjZA#gS8G~Cd~+o%QDg-s87)w0H380~P?C&EQdI?XTqzEy7~o@ZN=uv#?g;$5@{l`zCl|>N(_WILVTnDy$V4bX$lX(EaFl-W>3qpOW>oy5-d4ac!9WS<O>!xpadAp;%@HEMW^^zGWixTui|xpO1&hx00VH#u*1_Z)y*|G3<an=q3ms<yaqga{+GEsblgtGP((d8z5!Ky-54hT6p~cNOZx3dx$DV<%=M2hYUF|M@NWV8lIS>&3S0U2?t3~<1_WG`0y`S;Rlf6tI{2OSjlOb!Ku-z9kAky{NfUGuT0ohxdaSv)g2t%|4QC_=6LBNZAeP%6<d`U)jMcs2{#30^LfPI5dea3rToo+}J*cW=v6&PN79CY)G3V_g9T#D1j1S%L>OQ2-6{lS4opK?(dn9V9y5cb{S&usZpC)xt^inUi>AWIpg<I(Ajm-9R>!=;&;M5zvRyTD<-R4K3Ip;;-_Y(n3Ca$$Z3s`%t)Rqorq1Qie(mp*rrNv|mdSfm_7tHVhQHgC0K$-X;YC1TiUbsxa*A@qD7tRyzp67$lU0nl7ihusa{d#~?j25wXjX?B5$kn)YG$~P~GsX3bM*e@@>gpS)$IqR^?zqq;-`&V9g7C)shS$=YCjPjW`mb(tmc&OOn7KrZ(B5paA_!-5nCbOzbw1c(j2?qZ;oI=YP@Ty|dFKcNl(q9f$Te5Zs^nbIfS9#Y?0+dJOnpo0pubTWa`Q&E|G>mOA*9Ln$piHqZ!BQ0(u^q%}1Y&LBMTDCHC=;$yiG=DLG6DImNW~q+Z9%$Rs+Rf7o23{fm;y`Ku3Y4dla3&riB4hc2<DchE7+nA6{OXx&bOnXkzE-E>XqTqePuhne6=I}YQCf|!>_9#O}cc5t=UMwC2#Zpa-d;~Si%zeVqzlwgi%nt?~EfFhICP7b0gGw>G=LB{TQV-qgRIewszV1hLC>$ITC)&An!H@sVKJV0t^~wcqb26zi3FTcUaP23fZ20Br;tSMY9WiQ}%iL7szSb?4Y>!@T{YO)V_aZl~gAebP(Y?Az~$m>OC<Ie%A$uz2}aZD@m4-jAp?k)oA3doE9Y*j_#+I2=~EaKh~uc;KJ%rHRJEE>$H2_;%J@`SD3O_ZxxVlmB8kqWgWnN5D__!K4iAS3Egr_`^MY{+YZ0yEE6-8e4T|gq<$CuRlhz!4I~J`91p!FILMae9lr2mLPY*^runPcf2aW_3j5w<dKiwE^2Z(rE?KCzk$|(x^c1<%M6@F<5u>2S&icai*aD&b2=bw|X5LX?%~<8eA|YW+rMv7e1s;EDiaVP2x9@rF;mY-B^Xq6+T03TdF}8H=jN1U|tV!BbUQ(E~{@uuYMuxJXvGll>TpQ^~KiYD=I=D}W&S3v`j4#RSBi)oD?zoDE4EZB`Fp8*Dl!VDtNpjn1WPw&!JyC<MW>!q$5e6{oj;ju;h)YBa>>TqYQdVd)trigqCj~!sA*$#qbkm^yzcCmkRN+a)BH1#0wTNDcs_~&*&2&ZnCqdN7aa^5Sp>al4&}UB`Y8@jrTuiH9<^o|9mnBW2B!W^#AgiZn!x|cXKMae?5f#<r(PAwMzY!jRV9;(EIi>q?Um4r$rGwpl4xiIc?AT0c0x5dz@q=x-Jek?PHvew{!=QL0LKEQ_AidL&mezrR(TP?{9ecj)Brp_A4UPh-SSZgRD+J`)w_u$RW4~Ha!l}{<e%JvAApe4`nw~BFhRS|Xf4qlrZ?98y#8C9ruTz{qQh~<W0r8>FOlgrQ1gv?bB_W0LfJRXdoh4aCH=owdt-O?yAB=)`36maN5?2LR{lHfCiH&X)?OAF^ylZq_<B=Ba4T_JrcJA$=z?Nomy+p(7mkz>L_BiSYy{BvD1U(V5$5oISFd;Idjs1P?;;W?U85@cEe)t(cb-<FxuYM*!p!SdaIDoZ1)fe%1da3g?)1Vn7>agivxmh>GfOULC6_OZ_pr06-2pwB#Zu29kO05$|Ti#=0{`gT8t3>pzFAY=*Yw745-Ov>9EA1Bj+CbsnnlOs<DWHjFFaH2?^0OL)Sn{rqU{e`isqaux{uyG15lLEDG>>ei?DT)NyY{J?XLTijHAo0NhHo0))FV!6PWT_rJ?r@nAaUOvrodo=R>I(HrsW6QI|6V3k6lru?7hVsQEmw&wyBntksYe`@Hj^PYcimeIDnE8T{5*CqtYGZ(-Bs&CF<m=W^?+@@LLk3;!DmiXZ5Fho;>!Dh(1UaNz%YHh=_6v0~!nARriRiR5zThp{If>6-cNlZM;i$0-5k0<B_Ci+x#O6^(!(Hi`pHQgwYQB-W4DMkbr_DaN&fK882VHcGx|Q<IyyVrI`fr*IfjBB>HhDD`9gH3Z{snu{v{@J#(y3?4s**PpFC{`BOkfrbzPl#=qCF;@pTosH+Y8h>oc6)INQvx`r7fYDSZYo85ueGL7JSngHnkOrx&U5DNBWv*q1kG0<ZgA-z=uXVxE}vo*TM_VHx_D_h7Ff2)0qF}3vG#&C~femNK%H+xAO2rRP@5JmZ^gnaz|MA^%3-plEk#?Lprzs96Na*{kfT44cz(MkKi*`gM3l$YEeAo9FF0z>D!Jy+%U|2Y}Xr~~++fCB5WLiKshn<a(!>>``zhpHQJ771wsd9o8-9U#!u`_6Kl&fus8M6Z7~`6L4A5QOTD9{@M;2E1S?fj^hfy+EImY4@NH0Dw-A{U~ISel8x6<893@VE<Pgy($25^=H<(3V69ZBBnGKA?=4s{(vdkBuL~LW+YoldSxI|U6vYT)-afo9<p^HCfio>)6X2J<KUkfr8j_y;uKLw9omT$lrot6uLHg;D(RLc%onKVJ$p@PjI|aU#ZTLvFUi`v?vX&#7y|h7*e;C%Lm<WzaPn}~@7^rfnolLdr!ZlmujC~C0(_cqg5)0WeI2ua*~iJDO>v%}Nec)}+SEh_kAKfiKHMsxLJ+VPN%u(R_4s3xpaiV1DVhA+L81CY#a4ws`suY;nF%@EkSz!Ch9zd!mH+o4BabQn2(j)SSEIRN`NU<8dlc#LCi$u`hzyY(`Ld6N)s+L^rV!S}jzfgP60;M}5uVh)wz3#K#CajYGD*=jd6W@jHKjxnj$knCgC`JmlNFac%OIQ(pKfM2JHU$b<bs^;J^roF)zjU`K&T9XSXOHP!~$n4=4P2dk2>+PQ`@dzV*?pUz#vE6jBZh1=H_$d-K-Cf4qG=0B}G>RXtwtn{wnE*s?U^7t@lh!e-4n%^P1@@Vb6df%`0?^L)-n&|F`9$k~`9=L}EuZ{D~^NPkr<kaiCy&_9zpNi}5zh*=Xol;uUT*6fBeP_eL$#WVEC8sGTk~m8<XZGlwR@5)*rEsAp}&RN#@J+XNBxr~<b3h}RbKZcKvdDO=-{#rS6E>Y}{?hZe}XtWC~eN)T@5K+T}4N))d;2W~R$5RD1Q{lgyRgvN1|A4%rV-Qp=bY$QVbwU3!ixJXsWU|21_pz|5!hPoar{RZn$0#mfpJHsc3p-b`(Vr2Vf8^E3aPHH^H(@M8^b&P)<Z)36vFCgWZ03@ye(|?A&Boc0CI3U(3C&}BolaYCV7m<AQ$#M#p8HIi*%jMi5F=eEt#~5XZ_IffoFw4J1^91pQ76i80jcFTVsHy(z@Htw-abPv0oSIECyW&u^Kf6C2y6l~iEQ7;~(s!&A4{Zu%tyh}e2$T8#A8+q_(sXcolGhbU?Y<`26>CzK3h=?0-T<5ec7BxaPK5;oiW)T;OG5Z)M7+nKG8%x?5TEE~25M((%fKRuZn?<@%7IG6l~A_YlTKj1<8d42umuNYJwffBm@`nb+D532LugvA&g;ba%rV;kHm9&mELfn5Ox`tCsiQqd%(Q3G+ncZmi4Ecp6A_}{COr&Oi{e#ZrTanaEukZjw}PxBIl4xX@oVQ#R}|WFaqJ~~6Lg|5d}0ulOYhd;d_RL7t(1d2!U&YCtMUT8L^M5p@R2<G#Xij;PIK1?gfxSmsE!Bj!;<uX;AJZrc<MjM1BT3r>Z*-7u|DQ{QlYb89^Ye9ZaY$uj4sy_^P#&|&#p4m-xwT5r3Ee}$6Cvrk|#`W$Dib(?_)c3kDcmGlJ+wea}&Xam5TZwPiI-kMWtLxd)QX~m7kN!#l6~{-B#QpP9zZn^^4f<2(0<qgum^=2S(hmpWj7ktW1;HB))xJZmldDua~9FFrsAN2xN4s$?})P-|dWho;9yA3){a^xDAHsnkLHE?$=<+UOTjWhyf3n=uvon2lIEEC>s8wttH%GCBA<4;vRl7JX1&kQ&81@_<FisHyKQ~t8s!~_iD2=6Fep#_yQorf)ZJ^?7rX-?5_ITy+zwWt5$x&4Uh$fy><}{@}hKRM%X@9nUn1fc6Bc7GA>!tkNN4Ew%b&gB8TPo25x0@v&k`mXWRjO1M!-ur#UeB(~k87(^Ss4Rr)B*UH8vdOZItZZvXleDNwbZ*%pzTGya-nSdWgJ%#i1g{`(qOEP+b%R;T9fBH?5J%h}7z7!`-PdsM+LD$Fk7kB4pFe8T)*c2vwB1N=X8Bp3Qq@q%q#3XcexGcW2_;`Pn90<i2Ni17hqA?H|nab^gkG@>g-g_$xA=GB>(cBn{#rpdv@{ZQ2PUkWhBO_fhSovQx&#LJ#m=yKYo_>0n=GeaFD5+eW~K0<jKT|D^vEw(x>fd+z}D$ZfGf~+L%@C?Y>!untnm@4(SnSUHi#pmE*YL`<+qOP#4@2G!OZHSGNOT7m)KqT&5ErRGJ4t*@P^AFQ~65#uAtJY-cC)!J)E{s4QY*;xx5KvZ3n(60el@7`sD3U20AHVDsZ>=uUmu>`@?;@3lg;NRf51EBD_(6MbY?)gxl;<DKFNM3mZXg1hT9nqrQK)8cm@l%QkjmnL)m7T=v;yY*T^2x&XQAyg$J%>@nMBI%c5IzyBH-IXe|sbLU9gJXt??9NL@$!iVGDI=)2gtn!%{~Wi>FxV%ij35s_4*19ip-xK5`pML}H|I6VCc8SCAy|;zaeUeZsn+yGTCqAtFEoTFX#eGI@Awq+G$_z5xK6c)Ne-xW!1GQ^xo|4un2B<&8kpqFg5Xnbjcv5N$^%gcwWLvnmqN$lqM0HhT>ri*TF@rtLK+0E-M@Mm+!_^9%!#Ro5!wV0zpJBz1HmkMWI8penl!<EoLHBYYUq2{B>kwPBpO*`f8iT%lz3CsFmC80GdXT<1aiZG)s?fh=^${v)D>?Yw=WKwsu`lPVt5FRh0JARe=GeQZEeSFzA&>TUv*MmuIZk>Q)|ZbSJ<Qg}GDSlT7xHXZDlIII0+#VFB=Bp#uc-~$rt;Q~3(KO<8yAW<rWs6Gi)qj3d7+?6;hM4n5DsM36ZtxE<JSHM9y8vdR1g*EAI+`V&?`26?X*WBYJ9-dVQ4+7dCyF!)t2Llf4616S7$pfoa2=dXmBe&0mRbrxq9!a16pzN0V0kD&Vc=>wGmf*}1Q$(oSraGeZQ|h&!O+h>F;eU;1QFcmv6fYyFsD%nzB=yG;_$+rjKqFkDMJs1^HVNMe+A+wZ%ji^$E9q&I`<AI(40mVJX_37vj77Yyc75DPQ2}db^NQhzaC5@H0X7(~Yzi+;Yk|i;Zl!$N!*2$mps$jgvyE)@1qnBZ`}h034flu27e|W|3t^An;<97Iolmt}u+3hAIMnd05#P=Bhg*GLg1JmkNs4-XAeaG5x^?9SwbvQ706HPun1URwlq6MMPt4?{!oB<bzY5amHbBVqtNj5mMcmkq&`D+u$4HCv3j)K=xxSDX0;XAmS>+F%s6KQX;f|E8{Wv2lB<duJkgm&+pUhnLj(&e2%n@E+Bo9ng$%~q0WBHIm8=G^Kw(agVOQUjymN#Xi{#(V(o^r6LE|cwq@3Jyw%Sq6Pn=(tBpU)(M*rH@sDyyp<tNz`jqvqK9NdM<iNt4uk7Nj|eL4Da0#s7&bn_aI;{(stx=8`Wd;PsCQX`K1&lA1pbv}WV0;kc~75d`Z}6$f_oLnf0~$l&5jwEcR=2={H;XsVYa=_RFB0Nx+px`a>LwOVrSrhZ#04=@>;x4+gf307TWrZRI{A_PfmaM(ELeD}t%1S&>AaGgGe_AH5^JQN$95Xjn=xL}g-&F_Y`Ei;*Bj+mGq765G_ncoQX*Y*hfMx1I};z=*ZUFzB%4P!^V(JopSz>K{(U*{%A2!3nOi78|awgE$t(-}=|`u)u9HVjUtu`Hb}-WO9hL~?IE*St38*TpW~y5<u$M_|ycPdWl`=x9T%m@6yF;y7UkUG}G!m`{&Y=Pdtu&ohb88Msc<reggx*-Jm{%J1HtGj{#DnFl@!5C_$gPZL5UD`pG#CE*unrfw+yfQeNIcOng5YBU&nFG?s8E7}=UjrKs=w!QI?6sM(`D0fgqJ=k2-+E?KRCq37;)!6JVTu9(sr0MBhf><3*R(`NJ5LHNw=b2NLQ$hlaF#u*HQy*Y!Qfx4k{`9l@?PcHlApCJER_>H3WoxN93IG8F4nhD!06_r7j&zQCRU|FxJXJ^XIq&n=RkHj<C++Un)Joj4tj9EL6<wn&qqkJ|IwI=t-{_~i(v9dmsbPiaj6KV-uIQ#D0aq34Pud7i#J?ce!#L`RUOwksHDWhjX<ohf<mJAsnq$&hiCjV)G8Z>;xm-fCGx9&*)k<W#nMe3BoikE4@=!PdQz@dIf5)Lsp>zGDQ(O6^(UW%l%eLFYdVW35kGAhdm-8D}xvu8l^w_Gr*@@$;o1v0VYsR?kh(wfAU$M8U0SX0$LXqIXV-Y}r5J*TQI5+^vJ3xV9s+&}85F{{wNQjVdXkb`4P@tD6bGU|L_<|WUSRCTugIO2{JwT{oFF`y!B#Z?LN7ZM#Tc$2YC!XoJubN)XJ6Ez5BM(i?0fHQ?!uuxcFb85v1mPeOf>1~)$DFd_0c(H!QN+aqaz9T@rL{Dt;@*m*S(Z{#J#JxG;Twjj#&fGsBIv}K{jAh4+udrq*I)kudH-rQh9*A8$5bG!bQ6IT8yATPdd2;w$M)}P>g+OdbF+Bh?X6*<*YFAp+&HuH?4*Av%v(XJ>$;{K{-28FZKc-N269;l#-<G?6xocYXa8y{aCoQ7<VOmO5A&pVleGw{8f0-2%P~g<T<Zq3P^0gqCVx!0h~lTNLhhj2BSqKda7AOmv3MReV}nT`=kua-2nMV+dGf1zJ`XuVN5bkt4=G(@YY<c9{id(^uTjR6WTt`RL<^eRgGW*=IA}S7!#AIu7YLxjCs(Jx<6wCL^#)Q64y;VT0Lc<8_yBnL1Jb+fUj+5MpXl(c2n|%M_V;RSNaEryy>?I#vq5QLrIqjY-ko=N^EJ>A74zyrI)iJ3g`%G5!j97`;(BD|1;z9T)mtyq9JTsLUsW%TAZ!lFE`&*Laq`pq252ZRfjz!Qk6u6oS1tv?z{XvpDdFTqfi@f|yC4Gy)Nqxd67W?{GN)F!w|5_a6wg{7Li`_NmA`j5G`x2Jl;JR+ZA)CaKvmv9t{FZXWUON%>>WAeN3JBgC0ee(dAwM3x4V=0fg_m61kC3m1+yZ|z`ad8S>mKi@bE}Wig`n-=2WbQxE=Y^+Pm&8yVK*va+d*%#B)VpZ<0J14@kTm*}M9=8_nBhKNwyx++_|OE)KO(G8aFVb7(<U?Pb};(!t)VaK8?$vS%8s^6TK|C&R*744Jom2k_YDhZPeLUUXtlLU)mif&X?9=Un|pJKS+@X9sx?Jl*%V_j?O~04b4;oq-_TS3srTggY!`i5DS>SQaL@#3F=Nct)1v6m#TKfep56Pa~K)=yS74qFwpv6A}2+xu`KeAxvmlx*4p(Wk=|YWyA$yHD#?;IUmf%8|x=}Ag3(x{3x}aTRf2#5pq5>C1$I)%^ZZfkPA)(J+U~YI7Ib2!IY3yIcV_Pni_x{m%L#}uXv_wehe-c$=e=gCg!q5&~RDUWPKprf!~=tD&v-q@&KSFK7vUW>18tufj6~Uc#s=H+-7q;jGGMdfJdeU!pM$SJK!A(e(UDy*5z5Iq+-~FwigAXA1o)w;e%3a6$G`ZO2sBSd$2NMTw?<&p%+`*K0%q)Ggd(fn-z)$S`Edwbz|mC4!~UDOfL9F=HDE{g!d6i^Kvx%DE}aXhg!!WdS{78^dIo0w)c;P99oXs0>#rIqn=)T7oI8&(D0-qNE~wL+3ve2)zB_EObtbBn$|W!){J3IR^RzX7KN7QIZzsQdST>Eu`tqwiZS&9@Z`YjoACB%+5%r^ZIte(Tci7;fr%y(myukC_i&U|AH{KP+E+MQ62P&8p|fz)!b!I5GVV!Z0=-VB2Q0d^O&(m-#JhltIu2biE5ZazX!21VIrJeb&x{)Fao&VO#w_>|fw9s27eQwyAuDzWnwy!Ut;+mnY3D*l*dNHpCk`ksQIvznB0`?x=aZ`dJDOWXvqwHSXSO@_<UUlR)fRuyXC4B{YP8Xpx<XKPH2AYf>v0mOJ&LkzEj=+EOYN+nwc+`Js?kDei$hh9pvp$1F#-y{Y#}l5j%pjsz%wveX2u0NG>(Vw{2WaAr~(Q|@V1cfVMb|@y=kYU%FRZ}KhZPrwDd{^@&V`pJOa>t{C_aIw!Tb3cinxSrQ~z%qC<~nf}479MI2BNaUcQ)%EW;Qke`ucPB+1C0+@o3u}$TF&;aDYo0)5>D@1jrr6}dxUt?Z%*Y6v4Kln(!$owb>p-cEr8j$b5V#%ne@=KG9P&N;*vH0LiewPlNT^~Xin}e6fD!pvxy&1^=9hpD6OMfRhatz6iFM8x|s$s*okl|Z?_GN|6oxa=9{(77e1uV<5tZQFB>LZc)cZ@Tfh43OT8U+z9aTL;!ipz5p9jEB93lF5p*+;81(N#4?!6y01`0>fckfnT$<tgzuT{a$f9)pqib&Dh^Wxu4G%K_Ux)$k+qhis^9F8Lf`e0O%u7CHnKw{z}lA(YM)0gUZnyV)c#v`GY@kZ|a;cRPEKVSFtg^3}Om-a#5bLQG>HPn?kS<vHhch<)fq<Gs!9*L)rjFGDY@njWU5lq3_)W?9oR0I|Ch#Iv_|u2J@D*&I7Q*Y2NU$KCJTp+f)x0D<ngN=7j|b#IYu|97or`yrv0y(|}ry%ZB+deV%fn3o!PxSHJ5DfmtL*Qk5LV0}*GoAc|1PH8`OttZY_UUzHhH>O?p_!6n(eU&(@!*MhXN9t(8nkVoj9F2xZVyZcwq`2*UK53fwBs-_x!nY3{_HTj>%QJK_mtt!By6g77K?-OD-*b_ha^CuS-|P79I@-|SXr?8)ps-llBYTvh&tu~*M|Ht7fPX+6p9%5}Z5O<)6|PltCYW=9%V-sa1fBolx0FityQms(Z~6c5y`|*Je-!U?UkN!n=v=>hFhY0TQa-2rQL>$4N5zINoqEwd=paY-mrp|Ykef}OQ17`feCO=?@jbqLmhK+xeD`xrDS((@(7g;DK6fV_<^2$M{kT2n+fPP~SEQK<nFKHTGi2w;z3<ym?Hr?bgbUPj>CWvWI~Dt}a}=|Ll7iHG`QH-QJLK)|!PqDWqod%4GWw%)j&eSs0t6DhF-v|Flm;YBR>E4#U&d}BO0)3x{xP;bc<JY(*LBgDhU6oCTIQqOx@sAS*P@h}84LLSE!}He_zWHM-tCYO9Y;q>%^V@;`1vl33#nyy7~#89W!#_YlkxauH09`826PJBkgNa{s&6?Ae@m$i45k>-yL;p?skeY=JGw*XZ80#mBW+;Xon<FoVynj1QlzRXX>_}@`)lY=dS@y4Ium~wPnMIPO3?c~L%m3npSQos|L)*xW-KRl443YqbLbp_fdlfu<@#Yx&SQ7f$L^;b6u8vee}BvzU7Qw*q&RMDgzj2@2Y&A|7DWVw1pQ1HQxJtR>6{Ul3>hw5kPuNyfOnRqv7UeDhzLLt@oCx{B6hi&Bq+#`p}4@i5>`QILmeXTB;Fkcs&v?=5?K~YUO7dP<hno<#cVc|_Y<>;R4Jgz#6Ju~`A{SVTJ~`p*jB8Ej!Yd(#j@6#)@I|NOem2Gofk!7QK^6`jJZ#It+T75OI4~)6-|8s(bSMWNmJ#icszUYL_BL*%45<jbIMAL*lnyOwAzWNhk150Hy-Xx69iIA_H|Wshh3Tt9Im-jPZJZ26PXCmVVj|3VqyaGxcFMi&dF|1-jRmsSgV;Xhh8AiUK?w&I;&R1Vv^1#vSAvQ;k>N9Hk*Y|&we&6z??lzG*C7>iRi_-mO~Nh>0RT5csIlyrqEU>9HDAw0E*@I69F|P2uR2mfx1@0EGt_{s!T-&HVMQ&&?6V@gYmlY^w6Gb&^5-dfGpsU39x}@$0&wDu%yadlj8x=SU4KX<TOq+Ks9<i7XrBwJe=woNqT?vNv$y#pG#9T;bY$-hTcA-l5{$>S#xHvwV_q4vwqIb3=ZlIgH(-qQCv?_I8X@DgTjFX4K4!vphJL*=T;@p0!v^r(F_>chd-ak=W}U9m<qQm%hak>6p_PX!N6Em)wkEhqt;>?rcG8SmDQ+bMaY6~7Gn)?UW+0OP)tNvfFR;xt4*M@^H^iT0RkU^fU20^+XF%#pp>S%bRr9NkZ<@$W#lnw2(S=A5p5padV0`y3(?(-j*sa7<EKiZruaRpHta=|$tGXxehWR~q?O)WNbV+5Z6594DCXERs-;PvM-jaq{L5}RzFz4f+*7kkLdYcS-|Vu06Fcf(sb&~qDsr)Z$sNoTbLy5m=(4RgY!NAYv&3<+4I6fCG;d)q>uuSSv=T0Jm&)DB+q68ItfssLDYJyrIzpgjj?xB*NyFpP^js^ETx0Ws?B{ebzpc2-O%Qv%d3iju!eFKc4H_bLO({{EV4{r#laSEN_Rh(=m)A|r*K!=sK(QlG0>WUvIh=?sD8quW^YBl#93f_olF3xhW!Pb6WLV6Mji|l9*v<@JXnq_NyEGR9a6(}Vh=l0DHZv|3b1GZ+sWie=Ys7=3W9e*1m6v@%Al6}@xP3W0u`tkH(`SM(`|)4cB96pSPF1O<g-aP6N@m7$S-m)TGDXb`2c1l%@&I8%bCn}Ii^Rt!b-1bX?wgA|gg3~vim+o&60umPX{M@aAfk+>VHyqJ+_A`{?;?p=62xV)CaTh#N%vp9tl6k+<=`3O%d%!wRhF{9=pj{;IrY^XllR@s427=QaI$lz5oEK&I#txMG>v5~ot@J(JtB6o3vJ$uYo`db6&Hzl*=Sl_XWOf~3V~6|gtF2nm*6ln4FYv%;!mS|C=!loSqibiNHl1I=H$=L4ij|3gk7DaPhb`on=C4t1(=hl<d%xo69Ds2030BY&Lc8;Jf6iElE%#s<N=6P4o!t5IVqTmSO|h4M5Ix~fCvl>gh3JjOS1UoW#~ri{YKKA0OX+!7)EDAFidGZ1g|{-V?<Zr193$ji&NR~oKr(Wguihqi34Ttwd}SE6c>6KDF?ll>;hx-5gwzCL!4xJ9u&M;;J27|&3ugY8G>t27x1iJv;O;@$C`gA1Qr`;Xb|iIWK1iZfpWiKg=h#<e(Nw@-3FjdXO%^f*+F>L75d&9w?5#3Q`W4{4~fjLt`t}#LPG}GW&X^7jgaTcvI=@>r|fAnZ~}WCSQbVMm==>@f;79j0rGpbo<HVxXm!+4imoseB-~6S_I$H>84Ihe7IW>=dm2l^mP$J6cJ$Ml7?OIYIXj;5Vk_|tiQJuuHY5ceuXzE~VL3q+6~27}%vz?o<~G+sz70qb+D2JTNXZDzA@&!4xt0mhyNG~ybS?nI@hq)Oslbb&GUTm)aOkJioqYomvJJ}>3eu)=x>uDoajhHl=5Y4F`sz!z5oax4#7M9uAICj+%Y_gbo0TVD2$v+LXL@V`<Vg|5cYwrn_*5iYT+Y7tg=niJhuv^W8;2gt!)){nNlcwpM%7>K*0JXId8**N(y_PEn*o7rxFg~-SkG_$ws6%b&firwzQ>8T{j)e<kF7S{6+3L68l+gt`rDQ8skgt<7(Ac$NrVXWQP3X;bh|vZF|TivPlr>tpUC5x*NO0uV6{AibJK5{xAP43e9Xz`y7$Lh0fK0}%MNv6gbtwl&s-yiqVzN@`h!`Lo#tpkZBFK1K}AxE_8f(q4mB^X#OSQW8J_sRB48kY>R@$mCv3MkWTcA9V^1PvT$R#Ga5ahAYY`tsSW#~iIhRt(a}H!(!0>U^fWZR;Q6pa3c7bHniT)e;-U6OTQCog0*Joj{@3wxhz~gVi_!XH3qvL=(;lAX>{Gic4q=@YEeU$DGHk-~A%b4>)co#&tWa>30Ycb7r#JGtP;i4>cGk-$gzO;ITU-7wGUe`qKGxu(Oq5ls@F2Aq`MmQH3a@Eebqol-=hs$>Y{9~8m8#(h>mJ#^e*;3iZZ%RXWvMQ&es|{TGc=rvJVlULa1)^dK_ZV<9zV_GdWA*l0uK2oM&TiXh6=C_AQO3LrY09Fy4#Agfy~ZHB2BtiGyfgir5frEq<6bJ#sGKOtT16IJ{kI;MI-`jjcD@WqIdoFl?q_7xf)Vx;@h%B~pD;t}bY!vZ%`uXc%ElSFpF<qJwSQD?!r{^5VUUK<1k0<JWf3UdU1!rCn2=YN>x!;sL7RePES0!IFh+T3kN5bT4_7$XT1!M<rSFYDJTEJbx^52?^z)@PMPup?@82x&sh7-+LP~b$WzqgJ`7LC0I<jpwQ=blhU2?f7)y|VQojsYtO)r{4a}SsAb!xw62Yvf<jN$Wm1xFu@QQ4C(+8(0~HuE5_8H4Iof=PY$4yN9>i)B@7T|9T2iqRSGTQgo5Z~VWxe*L26zPv!3RE2`DDO+S*HjSmy5f89Pg+XojdUQDAE;@pQy!uM$7@Iq%oOd)}9suO6xIU@-8c5r5$CEw+dr#Zl!@~LAYoxV&!qVChU&MVQR_Ec+6Q-|PYuc<RmgGxCJu!?=Y)WyN91@77&sP}Hb~12MI{exbsPKF0dSWb;S2HIqS9=Lhp?Bi0!<)a6fV6UE68Ra#<W{5T+jlE2xYT~IvaHScDV03~S77v<nYjh77Lz`gS3}1oGiwt679>|Y$pLvvvdlyI8cC$Ue(lmu?I6J^0LY*I4nhGYf-YK{Ffm6_M)#=kwQ+RiIqCoW<2^QHRdfSw$(7`6nWq@b9S=1|dH2`<ZNWZ8KA|=$0^^{*vZsjnuM-G1Q)07}C7x_Sc50E|0KhU8S^_hOnVE@1$2pFm4Ohk2<^ZDRDy#z~^FO=<+!Avm{d3!~K0E;dGe*$k|CD*u_BzHbV<VxfsC@7#=+n@?Dhw8aI~eUm1miZDalT=VTwkk<^E)h=zm+M;9QxpqSnSB<qSomI>eqvuE2|D-UoK0-zN@&UciBp}jPrnn`@8#-H(PLD51@q$id_To^DV>~Nilus?#97RL}t$>>-*2hI-NJym%#vC(D2LgsgWSm<dQ7pcgQket%AuzmhmdQ*P^2u3o8%t388+IPzfOg{OC5ElMtp!HK&VD;Fo}~6Hg|sYwEiqn}r-GNYO<eo}<$c3!ZB*jh@C2xI$+2^M9zKa}$?gRehSw<Cnmgm8i$oAEJ*lPSi^AjbRB8<J0)>dmAk5n8r>f|HSlkC)msNS%KXX(Ga*yR*}4!LFnRc4M`T5eReD?-D-X`exud}$Eg1G#OY)z>R3V2H+dw)=+Aoat?J&wT1ggp1P_F)J7i@i>FlsISOWf*>n}!7j@ztW8!miy_|sGWiw|~yV-q!=<?ewC^||#7$l%dgyxRcf=o1lwtRjwxB2EKa^P8l<(+p$*qFu;&ke;*{A7q?M9vUN!HsM}oC}FcZ;%ZIHp27C}$5>|E>Pbgz!at;xnt7W|7=?ohGv0phK|GlAw=nGhSnThLNSzO=jSH%T@!~w8J#JVu?uChX&IeVe_R0A13|2=EQd<uqz>rw3@i|&!59#0K5uAcJE$szT?tH)h-;)1CggMk-aqk=4z<3>UBa#&T*+h1t{1Pv|)bJw}7ix}X07|MMVf`qcrH{u$3CLuCU}p<=Nk@=lsiQ#^4KE=;W<D_361!6uV*X-u1Jz%X-q%KB@up{>l1f>jR3Xnuhsa77`A6HR2PTjn{~A29L1C^jP!jjO*SLIZ0Hg{zyu-9<LYs4|E*W!&|24-d@B-aROea(}Fv8Pv2Wj_a{?`kcX5RAG7Hhr*P78ln3b8^-4`qYc+zVH^a%zc!H*p-HIF*^Hl`iRsPO@_M6|{A@M8wzCrZ9zoAt7i)>0x1vyUj#`=^#nxjAI1iErA)}A8Us{+M3*se1A8yrPH0uVf%7nE0Fwio3>{2jVodHWsixDfP2D*JXb!{GRg~U6^Z|Xtx6LD_3#|kszOeS*uhE}jh2^`8p{dy1-8{?=65W0hIhD7GG1u+-jM2WNx~sr(r_O<cL0inyJHK$ojB{>%W3cO>U^N5-QNG=VC8DTR?~fZn)`}w8$Yi*xBHqTl!@$MgjiWQbIPsf(WiCFf<&(E!_ZwvA}<WL5GQC>g{BxLhos1CFP^DJYGyg%$c8{Iz}}%E%M*<KpE&z)c3-)TI4Me_(F$kgoY?VzUJ4CxH-Ehu0S5|X*|M^K)o%mS<8#kMrkk1&Y3ErI!HXzVbs9z}xPuANHk3b|5gYHQarV9vd1Dc3VDMaK>J*Je^j<{`y~x{&C#4eZI>S`-i-1F-PB~3m79(azWVbfe_=1F$6`l-ThCis8Da)M#sfRUM!(lI+okFmcRamQGUnRO5#l7eq+$D8zfeKW$av+5t^HPi_O(U<LuhjaRgf7JFMMiahw%h<F@Jen@Y<kqU2E7_{T%W8zUmH5lb~YYO*Y0RzJ}PYtVDr@aLrHB0vlkqHWC144=j#eVD$OY?*-!W$`+U*NUX{3x=J1IE2ip=^8yBG}-a`5yoe+yDo7;%gnCALvIC7LJkzAdRqpC-#qZ+HydsUG@oPgk<=Z&7raJp2EK*DmxCe$jlYE0$esmU@2vu}s$Xh-J_&}iTUHJ0vWm%E2~&wtBERe<qw{IvxlTwWTnVezb{0=HFpFG4h%jt2Wpb__<m%mb@EQ8rwcCz`XrTRLAkme#7@6N<AFqpZI=u~FM-I%mJE!YTg4{X-|^NW~=*bw2T16Us~-C{r6rT8J$sfee{#E?Z0kL}rj(GPXv!maJb}m}t6UY1ph6=~j)FO;o#UVmJuTOFN%>=SmXtkg2!VFy@-v;i+I&1cYkZ^ymJ=`AJ)}CWTWw=8H{I+M2)O&LO1|Pzp#69YK#EtC%^8Y^Hmd3@eMoIfzZ1N@1wqC3;80>4dZ2zkeWoT!r3G)^02;#1TBF)KTsv!6-6v{Js8weDQe|_RRWA>t$%0;y2@UBsCoFcye3M*G|r3kdy<Ho_zV<$Q@LYMR9Qv`wHwiWg34xm9p7}^ZM`lNfljjZLbFx$xREb-C*u@#oJ5W0~TE{_waO-enpB?TBr&SBn<WlwR)}}n0X1Hh=f7a6^Ug^>!zY9aMd+SeY8H?CtYk%$a*m_7V4V#Vb>@w{CCThLM`|CvG>BdYscjvJZJc(z*a<=nUhn=Ekmj_;UP>EIh8RiEb;#BWskTSye6*${@*+UV94K4qYv|_yQ675lQ01dF{#m4f`Ubcj?<kx^yey~Yla5-92hUmfNQmimhtiSpTsL)il*vz{>5pMSjyi9XL}n8_a%n5XV1O?zaG@T-LJ3M(X1DBk)zsB?GQ+RLBI5Vn2@%I-?N;;Iftf9u|?H*CrL^We*BFjvQRc9Pn*vwy9AS_mZE3U|0rpf<aR+dQvIR+^zuD3Dw_q=2bQNmMhMxjxn?)DSOtzEBTaI|P!@IUYvF3H6ZNP3E9Odw$zbruhL;-r=o?5OekWf*0>5+T`GyhkbK_+<Ykl*o3fh0GXSH2l#A9sw?DSo0#Ig7~DkK%7I$b=wG=0n#L^QaA0K)6w7DCVRNVkhI+{T3;Ua;{p&G(3QrR!Wi#heE6Br+tjI~jLKow){YPe%oaI5up1;^p`=0MuBQrbm0EUla8KIE+WuYA<vSGSgBLTP;%t3AL|0-_giaP*sV|E~hYuTH^WIt??|p{c_y`)&WZI@;<qRlY=L1{IwUt$>{KQmQ~cwmJY=-Oc931-#g;+4}8vc=ii3DMfMd)bqY?&SD;4YD`JwmfX?G;bZ&`k3u3%gp+8n8-mPH9Hr&Y_+!rg?k4;W0zEnL*6TrV-=L9sBIJLnzaMNe4vrNm+f<XkG6U>mvWkN&a$W{~%-Qu63aG(XEGz2RTP$3-Rp8QOtSRE1xJxZMtx`wSP6&m2|ZFPx&VJ4`@WkSdyl>sOfR2pf(T}ax@3`-O1$zOIvBf%jQ43)I==KxbmP7F@n@g@X>PjS($Kc8g@yeq$QQH3-FO9jq4_vQPBo)$_PCiRn3iK+wu|BuZaNo+lFpGWwZ0`sXn8dR$Yq$exYlE>v*gD=+tcp$^tv1@&fz1ER59Y`I!EmN|NjF-lr`GTX|5g`f-1$ljxvC1GexePC~F@EHx<(@lipbRl0SjDI;uhRg)mr6f8E<FL02(^@HjkCYnCb}a;Z|yiYX$k2>n*$dPlrc$g0;*g4rXFWDz`Dg0h5aUxM*Fue#UG@@FJlA4=so|O0OvU^`TziSUhcq0NUDQ?$=0&%0KKc#68w!yz$(v#F_eN?YQ;$;Fh6M{+UHw`@fOnzLfaZ-RnQyuv`Xmzo6g@0(*)R$fzAVcz_vzqIi~z5l@6RVeEiN)Nauf39BZXx>uD%3A3IrsRt<uSCW637wgQ2(bCD9@M@3KRk8}8?i_LT&4v6;9AKGx-*oAhu>pYJ%El{Wx$&@z?+A37F>bhN7tSd57L*z#Ur+Q7~dLI<4OgBXQc+?v6pfkTz(qRggqL6hM3N(-r`w%tBUL3a<;WNL&1Z>u$33#-52v{CZnsIYTbOMMN<MZ{%@hK`O^^X9EfzRdv4De*BB}Ou?$T~83Pmy0JAh6(z6~`e_T-luX-LJF<sbPu*PKDYs;kd-uDxr^~v*saUW%?K!&5Mfn%cxLkun;;*t%e&!w^N@mFmJ*1)v6g_t>Uz*cO7H<E2|J%!?s$NU$y~MpgBY!*jus3V^RmnjsseHb)w`%aqMGvsvT095Mu#1Vu`PYAg7ythFi`aEQ{>UJ^I!NZ2Ksfw;JVK<rX)%o3uWH!@XGN86&5L8>3rTS_O+Zi#bCP$mI7vqL1eVH4aNa0;aO4a>mXuK~D*dAtd&lg|<;`LG_%yk<h_F{tM_e7X>&W{oVsOtLTp-8D3~fy)!gHC#p7Yr!;qO`3uDMATo9>jHE-P3_r%N-3?1;*%x^{Jc4?d*Dhqhj;}ErRYaodn)E7z5Oo5iig#a>vymuir61mtAALm)9Zw2lGVH^fi*2QA5;YOpzK4$$ppGcJ5(|xZ`0@J>?(ab?W{!xn?vuDk>~c@FG0cp>d|sVl=FX9cZ*O8|$p%DM6a~b20+2x~&7Gm=7`&y?wq`wLvwN;evuod;CtxfGRIrrTpAu!$H(mRe>cm3!L=`+Ss}x}DnL!8i$D2LaDd&M+{@U0J^NJP=q#*&m^|GpiBVRKvnMvD^nqkZ&wl&Wuq__Y#m6u|UJ+#BTGH>2{i1D#can)wZvHJ?9|25cwf2@s_$ONYRHkbUR5CM*$v&JNYV7ZsQuq0r`X*ug(N#{pL_@p!W2f4C-&2O(!$5;92V3vz~x=C8DL+Y#VILL@3twODZ;<oxEgzJ{7o5iaWLR#prPZApjQ_%@TJBReZzlJ*uhhN)&CMRHYS>bl4xoLC&PI<QGt_otJbwn$V0IHKr63}&*k*bLRn@jDlP{5!FC_=%{^*Ep)wTchwTW{@$|C^T1F$u#;sC<}1Zc|IrC-b8Z!|#Av0{R)%64>K2o&?JPzot0$UX}JLIiZ-=r^bhoqrPr5IH<hf|G!)wUa=tZ))NDSjE_Vnv;7`XgN%SE2V=uuMpSF2Yd0c@X;g9U9vnqtjIAT%m>|YjDa0sZZ(3Z?r}t#_)kfU%FzrT(i%K!kGX<lxpGX_@_~<7fFoso<nQu&>5B~H4h>FDvQAwzR>Bb;~;fpN=g#Oi^2$-TOd#Fhd&<k1TU4U08v-2g%g#p$qxz#6fVAj7FZx?0)bUoM*#3fiiRZl#$l^8#s{zZ5?lu1Ctu#E{URAF)*Jpy~kHWm!W7uGwI_&$JZydl7ZO!0TRrl*4T;hRDC^4^g%MEYsTpp{`Z{S8#i!Eyk$>Q){9HEazbZpiu|6!c)Q!=NTs9J1h73R<R<aGdQA(cnK^d+bM_j|@K@AAr5W?~Nmd(J6Pu))tlg%_VD~F+dlr(#r=LqOmPUN!I{+M#E^yfdWk}%yF>ZP+%zIUMkp3mV3mQ2H4w}|7Z`MV`K=jfWTccNla@hWdG6sAl8imH-vlD9!L!st!vGZO3n=ZB26*-a=|7h>B%7-l?2}E306?)D8rrl;B5`2qeSr?tFbJXi5$~6)Ug081Zm|PG17$N%t%E?<`6+r8D2<;q&Sx65TdFo^(trnhR9NJOd5^*@RP!+6qS5(6h9K?BNZaz(VO!d?B2jh)L2=h5_9vi<;o8Hm3;+1a4(qxWR`84(HU9vz_voF<0#EdUZp(y51}Rz*q0|EgdTN5YuP-QMe^vaun%g{9e_-g^Q7QG#$7$Ey6^jK2kltnEemJ{`gAT+{6W~+6{cb5xA`%UyG!RW3aSz4zC_8%)?n-6PwQvde8s;ag+5rMY--caiG)W1@u78$0NO`51mYXvGbHk6<K{4M#3Tq?`wU*CqjOy=;H)M7ky^N+6h^XK{OK~&CN8uSF7b~DrINuhQ+Qug4Y9Qs!*BYeU*4O`v;cL_CLz|bC!^YzzT9dCWj2>4OI)1gz5Ydtx1XR>&dO~jcI8K8iy4&tLSS+_&`LakYw<}=U!aD-2i3<8tCq5NsK6aE;;Hz?mzm_U!ZN$9f;16XEDz~Ol;{4RR6x9LGcE|<0d%c+Ghl&`XCOw=Ejom;71|pGRXLX>icdVl`haJ@q=`aD58E7BGt5#I7yl_n1aM>8puudJcx>vMH}z1QZFrKQKu-6lO6`U`<|<0sG}AGd(~pU^^t;J6AJG_izs4)Dq*@_&WS&YqooorN#&0|cJ@qR(U*mFT1kB5Vw84df1KK*rkTIG$)cQz;Tt?!Rh0rgB`Jzcw2RSmvRaP0pcIZ|TTte{!$ew3<>g)p`XF?J0;K#G<jJvI<3F)?yQ*+YMjym-)lt>lN_5!8%6x@57%m>sC(IPYvz)<@B6K)oUHP5ENJWxx`Ma^+XL~aHEPIR4Bmu@+jGiGJ&$qwmbqalwf1+%TT4hHBuUMc`YtYO8D8$hus;Qdie*t`Y6a$*(vIk29FMDK?&LxeLF;{mUEfISB7N--|jeWJTm0LxKMIwCj<Av}@IK=|{)iVibA`qbXYzkd)F_#nWF7cM=o3r@C9$rAbO7cfvVtO>UU18pu$I<Zlm<UtMDcfka@vO_g%9{pNYj~;C4wY46U;3(dTnbUyu7<{ptBE#ufDPNdg?|rwej=Q3zFrKCUSdptLw%TuHBSdNebon~gC4CoMf70}oU!<*@PaPe582sY*Ka`mag1aE>k1ejA8c70^&uKjBzKjx^^x$M}g<@#T=gSN?RleoZOSe|%NnBzkeoibpElxDJ_v?pqY#LO+{x|{yno|0fZAA?)<@CNjj*T{ia<)A?3;C86C9Im@KAhUWLqJpLT}cTFg9g+ffCr;N{ZxY;5}{GK^P1Q(LM_+Sm!Hbg>~5en{n33ds~AmIBuJC8dXNOD$XYdPg_=2=iz+sH00L8RpNtr?eyM2xy6xN>RNgvOnh}cGkr5^-B)I4IPv8CygCat|2Ez*E%vnGqTbyd(>3tq!{z4!*!B&>ib$bJZLEXQ4&+sNpel3Pieov@Fgs>=xUsJ|(p(BJa{!^kUz+5W;*%sz%@{cS6K>3+7%f#(+vk<O_ARnGtr^p_0;-SiTT%BL2f&V$EpikUG4hf1G{<Q&Yj_^qRut13cUjo|I^a}0!C**on;4HfMmt}Eo`ALy#Ht?sk-SFYWITeQ>al9znSWr0Bd2rc@)os>w=spq|$#4nlIpvB<Y{{3w49sE;Hym>jgGL4(RR%zi$~Y)q)mD=nPm`0f=4+|foIS7G$A>K<k5B7^gX$M%7pL)6=)XcdnuFJP$pxwnQ|xr$nh>Jj&X*Y5H`sT&lU4I8FZUSBB()#Gjh?^_s83#?56fx;V1IfeENRysUE-2PK+yY`z{VVr`S~mkPc^C#x73CaLOX+yuF`-SDb=Q(R5L7fxCHSp*4)_gIVweLC}Bi}mvLdJ-+Ih}d=w~bQzq5c${PGc&k<>B0)5;#&;@Iu?+)bbU3RcoF3r7(Gr-Y&L`}>rQUat2lu~ex@swxvQm!7U@)o-)AP{+GQQ+kb$eobDyWxA?${$8U44`LFBDHqiokvrZUv1vmK0yGEtK|!xMl0j)KBs$njK+spJV$gt7lS+c5BG@tUQ%pIxjhrF!r^#9rP#e&Aj<$dY+qY!az(@|)j3M!yTgAVOQRhB^p_<@0r?F$zXIEN;HIA)2rCpol#RlH$MSvCO`A^A&#<**1rK8gtQDyPf%^6&pyVTfV@P`nm@``l-z&ZhN)A`am@;Y;oETr79xh;gWm`6jKmPz`nn@Tz*S_1~M@hdjY&2kw*a0n$CpsYcNf}TSCuGm$`>4V1%6dSqxrFTiurLIgP##wvxHi2Y`-54@nor$MNI$ji90-x{v7r&^R<}NwkQCIg)eFS(Vr^lixV2Ky^U_UfIk{0G`lTTkvcY5~f{_d;`?|Fp*wDM?h3IS}rH38ye+kxWZf}v+d#u^yHuw8|CYQMRmrc{<!6FRSOz3whEo<zvmMYgMEvJhW^f;C+BX1RS<SGl*!6U@Wj^)cCkBDT{-^U)0INs8paXf-QnLNu74uGE9<hpGU-&idY-I@&sBGn#*SXeFbTv4R)Fpz~E$c}K^J2#o4=b_?3Jcx>XxRnuicx=A<8X@f&J5ISsviZ0IVAaNr{T7~8Z2&*Q+>sYr2y+I=(CiT!!~1nA@|60;JXBIkNQIWL#sX&6udPU-#tF!lffO7v$Xzj9EDEuDLUf*SSvMD`mOiTytsL5EP(NLr$5B7yMW@Gu-B$xF6c%oJfS|uucMGkm6i3tn1)lT&O3oeu220X3aN$QNQM$uyaP_i}#0`mz6QCuY=8)Qc@-{gfwtD|4N#pT0(+{xc+3B!|q>aj_R(PdX09(XqUZ31t2VVji7r-<Ij57T>G_Dm}!7T+akLFr$$fgtkm`+m`no6Y%cbSH|xw@q8mTDu*gBPBgYQ=e|=gr+5%2n7-0fv>7#+X$&d8=!ew;68ZXDub3s%HHb0hOQblbBBlmk{zZFkF`*M~jliF$@AUwpm%Pghr?+@q%jgGeb?Oi?yY#KBn+=-BE5rKf7x`J>FcP9@CFyS+EDRO`=WcTsWls8{TE|E^~;A&XWanR04>R19P4Nsku^a?ef|`3~3RoL^>z-I$3AL_cJbF?6?lid&qHZ!Ghw9q8r?ss^_DaVcMO(W<Uj^dT}a&OBnqEL#2b$1-=v=Km*Alus~?sQk3(w!HL#@`>-K7@F+C*`wfR`i?E_O_Dlyh=Pzb99033XbLV(4DxeEesW$M?ct0vy8tPbi3w20omNU>^B6}uWyMQCBGnS=zqD#@nWxMI2c12;v-~sYhK(3p>LtMyoX|Am=5So{f<rb{)*aPKKd6mOj5KW$mLo{xf$;0w;kpZVU)%SRyQ|KiOOetAA^<tnaD@Bq06tI<N&{?f?xr2KGIsy}v00S5W8PEv;Ir-N(nj|)a@#W(ITnkM2%bnE+5KUkxSHOEAVl8UR3y@pdN-0G1Xm0w<2vTlPjMA=c8u8FuQ9P%qivl<D+LY&v#1sX{cBA@oA-d_T`gNhHWhi7R6oY@45VT=1s@uCE10mss86>zVc!_o#LByw}^}ZGrU=!hvRyNIoO6F=Pf9Mv<<PEw$lzRjs2Z?6P$#kH6z-oWKC5*qSy;81V14e?4YGF}?`;UUY=EZD5@-?BX>mz3Ye!g;W*!6h+Zj*F+y1s=!d4Mn;Y4Df)?7#O!ULZ8Y=vOT*JC@=%&%2<(yUexGm$fl_?TE0j1(HYqf*@31BYvy~=>uU;q{R^Sq-)CYA1@QvXN+-TIkv^C!5g;efEjR#D25pFvHl7<%^R5NoS5KJbY?_sATCZ)CnD5)NGA#Jota^iOcYpvv%*+*%Y|eC`?^9Kj}cI{^;$uGTT=<9FNj&Y#Ju<gYrkA)uAyZ*fM`g18MEGm9D2<V<p6+rr{V&Uxg|}}7{Ge|du|ID^(+dy%)GB*Ip{ur`O#*Gt-z#VbzF~ziSTrsl)JgWt{%>B{VE(g=J^kfETXj)C+188ZG|#2A)jF?pxwB-Bd8s@JNK&d3*LY<b{8<Trj1_QNEOL$l-1l!6KDdwNQs#Kt?t^GMy_zxU!`EEHn4*5&dOtR6^OQBjL6+cqg-q%q{~Ohd@*~eGHR3no5qXPx(ISG;)K=*a%91WJ|vT+R0CD8<Egc2JV)F=z(*xP|M9?(;&ZW;|90^xDA*oY2MnX)#Ws&GOJ?OsdOdZ6CZ?|5V_Q%NH}DlGawC0jge*;V1aZVKmxe%tRZ!s55MxmWL5bSTK8cvnR|VrYmX)R#9$;?1_S9{BN2<e2@_sdl5N5|wYe*F>on2Vm{~(WN00B<T<I#udugKvlcJ9%R%MFh%%9HBkeWIil#k4C3dXapm9n0Uh&oP!^tXV+ILPeBVTGQARA_8$FFQ6KvMg7K`QOQOO@g!&gF~#g6T)|C-JLUayPhAV+gNE&<wf5ek?nOvU5CkJjw%r{b15#_&i;Kp%Ba)kD5FzkI88<Ub@2`&j9MjSQZ5~BER?6$G%=~RLWtDTyF&MY?Y#&d={mNpf56ggrq3F7iacDd)u}cUEtlapogETg1l#iGPi$_v@Fp1dU&^XA?;bdyyLEBe!M|;DggLs-x$40edJXX>Oj;G(yy{<PPOUd;GOUe&02TDcdd{0}6u`V525M0k-Xwy0P^_>`2-n0zo3GsF@^X7&Osg(6qOqL+gJX1~^QV3Ju-bTM7QMLe`Iieq+no6-Ek|-YHi2c*Va$j<yx>7)DN?J)vImc~zdFfYQh?6u53mbr7RzykZ%#@GNL2LkbN2zX?BTTQ#d+&2AZ?RxVn5+<k^@fnI$#s&p3oc~{-tR_ui=2@Nkp7mf!}HVVsM0+!J@a`Q1?4Z}9ZqiZzdM%0X}Np3rrliV6O3K0#p(|1f~UB|6_6yfNAKY|+EK23yJmEzdX?UQUIMH4*et*EL)R2F4jpC>`#(|<!HI6{(<LXJF88bVf7DNd<k69iYb3}nYs@}|0I|TeSo!sA+6Q9Wla6~tu^mn*_1deW`)3pTf<>;t*c}rIbdS41MwI4(zBbc>zT;YRc*eiUJ?j45-J=zLQ^@tl0CwqWo8N$Wg4bXi>_%F=%XfQ1Bo)fvkcVW%wd+nKdb3Y%;PZm1O9Ca8JJzo#La-)SAY`Ga0uzDM@$In`WSs{JL;ZZ~oMMoY#seoxo?DU@q}0GZUu{^Dddt(9J@HXm!I^4#GhgEs^TIZxO%rL>CD;lf{Eh{vOMo-K5ouK4q_zIXb=m)_@_Rn#@a^+mm#Gl=l@Tj_p5~~&nAPv~h)+Up+ruwUrIj?Q7I@@@9=sOZg=3-gn8g^e9<2)Tf;{43&Y|sX%i`re2Gq?^_1LGnVrd$&^vKcEr>p#sq36%oyJgvHjPQM@6%$XPlLm_$lmDk)JW_SZi#oq%P#K9CE;ZR5>&9fsXEu-&I`8WlrpKh}AfVFY_cF|L%sS(AS+`dt&^g3ahxvr{If#|Ea6S8gX`C3o%mz$h9|brqe*1O*G2IBmJc6LUe^P~8Iv5dnF^X!g4OKbYON(v4tTzOc*(|m*RBZ5tbQDt%69Hb!&`xq_%>#P0QFFBC&{j4;5VH`~l6Mpw9KZPaD&}do=Ot`3w#_~2aZ_iEb-Hp=Amaba>}?40BTuj88>$HQe@1B!f*-KM2tP8(F{U+@s9k<p^B53Zr~Fv)4t+Y31x~3LNob`TIlT_SfMVQpssp$oZXLRl8lP&xZSGk=swj+emgP+F{9|#={@cR#S}hc`(y#hJm99++cx$sMtm~_>5oK%68kvHMNMP?GZ(eKtK!G4C%Z;Yy6y4)<W9TA%9Wp#rA0SiM0VVju?_dZot^#n=DkiYimw9CQqM-a7;kW+K)3yr<_|z<;2*ImM)1CtZDMnjp<!jI~krbS7*rc8GdbqnrJF-Ky@Nz_TAXJ`|;O!NQP#0(TRt}+xS|W3$^U4)PX0>#0<LR4TJX+Jc@>V>|K#nSFm>dwdCFNFMy~=uHPxNCF<<tpp4LtpQ<W*5m5B2_?xYoqd<!50Uqsl>dzJGjZh|J1XET~0n-HQugfQ%>9H}q%3zh^R*7apF;cT=cfhMsb*Mb3M(h7Ps!6rnb<LP$`ms4mib&8>ZS(M2H^S}kyZ6$i^{2(-(nf(fhIL#6~945257pnaJB`Puk2`yk%E`_!N!_=&1s;_x%{$Zd_t$akuGgogpB#Bn|Ta#&D-coMfNw#dM<3vS(j5E#bB4~uHs7ICw{{zzp!SfNX?r>g?4B##EZUh*p-7&qp&irtSx%ZJ2H&S_{Z?hrS|s5=CPN|U*19Lbn#3xx|Xo<6`=S023Pgim{Sw`H!sv@x|bAXkpr0xxIoDp%>2vGFTEs?AxJuq<Tn)tkzcza2OXaPtHSMN602-PDCZh?n=!%g{1Z6T%xkO>Gy7HSo=a(KpB}8&Cd(B8qaDjz9vn9)xr+R;|$=CX%KMWySr7CvyX5%f@wqhmL=ftP)y&W#DAbPyNeM6`Tb^uoU;0(`WQ=_aj4^9vEc*#Ip3zn(6eDY9=3XM?v@lL&UDF8<URmgot2yTEU?Pv44W6B8?E?3NwxjR0z`2b~H#}=n*HXPzQRr#vZgWDcr}TfnXNDf-)1RJ;s4-JoI7lS&#mNTZS3v)JBZ)zYyRBCG0aJgl^)(LXj2<(%`$zGCLBwXt4!hBM7)PD5FmM^`ggOp`04+ZC)4wu>vU%2L&qMIKC3(Z-aD43bGD5$P|CgE%o>oG8n;Ig{IT4dxWrNWAx1cKZzK4brtB`Ps{saup{x~#v1kH2{ibCUpE^^*Lqm8haO7nWN(B<tZ3%j{7hCXgUHh1n`Fkz<aw2UQk}h71o7zps)osWo!Tg+_&YkwNiky8o9a{DlI(lLO@fJyY)$WSqg|D2UNP_py*CO%`8{*hvt?!yGs+uj2SR5#{KIDOLIYCb=e;&Ec<rs3d%fDgAj_syOla5T04#xKZ76z&o|;~pnFRF~6VzJEG8{3?)Sy>&gdk%Jw}rU-f?Ri->2pJ<B$8gfSae}R2qo|=3IVwUJjtA+{LSOiIlQF>BUXoM?1D-dK$P9te1>U5c5ou?LZrw6(ey_`AE7cbb&6A71pG79dKRF~lbujLDX!?4Ywi=h6)d<F(Y-3dfrxtN4#BG0;-n8XR02JCHud_CnoxUbl;R;dQsqo%6cqvG<iD>8F^uYRb}nZDYBCVBlR?+61Mgpe0ojD$3?rm~3pnF7*RL6q*g{>C*Ds_tvv@5;wAvA;x;+o$`pE`qjbBq^bQaDu)q=1-NTUCp%a$(0tvsPQB>&ue0w=9v)B#Jj2`51aqZvBD(OdI(*U-UVJl+$a?r{VX{+ZZf{E@d=5|A_igDxEe{Rj0t6)NApQ5b$nt_}^mULtkW5_PBIQ!by_I9#4=-JlYQSd+{^il}G`p?vQ6WZbV^0oIa6xIEXy@a08X1uni$O*D&IfY(9g+UscOJ^HTlW#_LzlDNxOv9Y7}9AP?6&m0r7Gc4>)>s3#NI*i$SL@a+=Xe`O+nQ97yBU<khmnsk-RT~`4%!iw9&qh~ZO`>~u0k(r)=3R(Nh9$VH>^O`|3M(9uBEpp*+0b*fmIua6(fGpQa5})XJzN`MWJQ2b5Z}q!s0;uC3dD9PQTz-8fWrt!Py~*z7Sq)!Z#s|+29<KH?3G1xKG7KSP={_6DnR@`HDDAN?n7q;=Q~2^I#3dsoWhG?z%Qr^vxlxNfXy@UK2URJI6#0HPy>_KG2~usbT0LlG0wm#BWx4uSPKl*ecz!zJ&PG2ofCwIW?;KNRtu5)uqU?~;OZ!TNTu^g&B;P2ATXB^a4phkrkCS3R82w-*|0E)=1iysN%f)8(x36|O2z4PMDJOs-UdW!VLc@iE>b%uB^wBLVw?-}BbMcABP#reggasSoS-Us$P{D&M-yKy>%nSAZ=*T07_tWEKDL|7sQ@$-X8$Fq8jy`CN^wcor|oiTi%G>o1gMLLT~ng0X_6ghtF#Gn5u5tYDC1J`smgVpp_4?sFlW+%wL+BCPByWKl#!sR)5@l*4-+dht`}+hxg)F173w0G3gH4^e5pE2<dEf6aEbK^?l2U(7cEZ`CPe-)AThC%iEmW+G&w_d@>k?2)gCoL#o3v*WpxfuC8L}1XEUFDJO`Xz&~LfF84yL{FU*;dnYvKl#0m-(<{YUdclx7&e*pNTx?+I>9gmwbe>X(d<mQC|CbW*X;8KC`daM+K;$Eystr~Raq;}do@*D-jM#g0+4A<wnv6~4l%d^ltA?zc63E<VtWunJ!DN==SG7a8hRNAsM*P^Ysa;Z|Uu0F^igOg6H-3MZEfQs1a*Oou5od?!#rVrUlu`+)PZuQ-B;=VZ~Z`tST67#;@GKS}6gb%@@x4wUo`AJKc<%tEbN9@0$>!g&dCC{#KecX{Yh%X|>>mE)athEg>5Vc^+Rv3p(GdG<^xI&Xcdd4htXa34!&|?O5Te{_~rVkVl;e`HBubyOfbZhlt?(sIyPolwpRsGUu;D}~|*m~GL!^78#v@g~+djRnF2>-YiM-JL-P0DDV+Xg0MTO`PL4}Kf3HG~2~!=_4#B@jSl$mN-J)mAV(7s<9umdA}7^VNg5rHSIK@h06dRv&+^h7l-j?IWM<JM+#~C?&mXGtOOgui1O^RIb_nAln3njj;6TcP;Vf^vM3$FI==-t^{btCk~Ct-Y5tw%7bkd8Px*A?$L1VKfE8GuM2X1D0lE$1Ox#4NP);(89$ZW=HYXI!(Sq<jc)K{TyQq%+UhVGYa=iRG0bzXIl81BGw(b5M%wd}xR(-OVf2_-2KXVXgCC6;lXPZQo-D%uFS8J#jk_}qL=$KhM|HO##rLdff7Jsu=3MZIcvofByFIHXvV&OUh34`%d;o~lB>1K<RY7xFU-cb;Yu5I2%1mQu^@iJ9SP?*-j!+~?;mY<Vt3|(~UjqrtxJsmKBUxC?L=ao3KnluKtw`hyl6Hy(OL45sKW@&2j=_5~!J0rB<k;tgx2RzG5*)I?J0PXb?e7G2JQp`9jZX=m-x{W8kp;L#btf$w*aWX1R#HPv|M8?!CNs5Sh%2_)bF~^+6o}-6z!IBm)%s2SnXa4th1hn*F^jS|^PU%XuuG9Qpg{MSU_;$RL}@BFz+3LXjltk6DLz$~;tVdG468sPY#Ux2<wU&|7sMDm1TPXsFV>5mSY2l_M;?QL2sRY+%>k$ThmV3b`Zl+z&}5}Bkg*M=a)dnvnu#zrRqQ?seqwc~CJ|?pN#0=C(#Kr*x72aIl8|=&0A029O<o)rBwWCtof8lr?L!FyBSFF!p4C0{lmqU3&XmB)l<a=^%DM&*lcYWuZ@EJ$XqD@fxiE(7$rwhVyX6b_qV2IX61gQQWrw^!FgJV(Nm~lc(4KL7@cKP>8#>9IPuEG3zqsdU3+sp~uRO4jZL`0ta=yQjq_(bu<J>S@E<MY{$|!=JFLSbqRZ^48OK)MWW57t2Ybji}ij%h1^0qKjs+kxTuSrM1!9h^^-G0A@Cdu9UkI}Gkqhwkzfb(aG+WG{#X~P-b^Eye3rvr!Y2*wh$>!+$Z9LIj=DY>jv4x9*6eCmiXv9O-}y@bB-n$6w4XX?EjTb0^3(kd*)C?51^;z8(<TJvj}5VFVt02Vn28o>{I44qfM@#Te;9UnwGLJ3ML_Kp8aZc&Yu7LJ#Q!5tYGK0EL%0e;f935;Y?X&KS;@w!eB!Qw(Jd+75QCr#r=PY*(hss3CtQ^e7FfC;KT+F(J7_-}UMp!M;Eqf*bT&Y6C#aq2o?ta>Kbe%OT3A4Y7Y#A++-*X0=)z!!`Tv=QTz_wVQ1UdODKB=k;n4G3{GEnQ#BN9ku(cIOD9XJKuO>TJD9bM~*C%9SylqPESN)e{V583YOd*x;Hn7!6?4Y8jA&Vl!-mt~9#zN^=#rPWI!?F*I4?yu+VD`ZbJ%=z7^R4KqfdK@J#`G1XkW8QEIZGd|=ZV}!_oPp{x<*lNDs@r$C6pM&)6S`cjG3_6OgF&hR_Su3iNb}YsO$ET%)7Np!WhSB3lzqN!DVc<l*?zepTKmi5bX`oqA1tbuwlhmMYgLzhuIBfw776D9oJiFToia|?sv_V*}E4JT2kBHaIL$48!0layd0I`BLsY(V%(2?G>fvx#KEZTWdXa+?81W<gAY}ZZUdK@QRrgOj~rfK@^9f6gxCmtg9B3$GLn2YhScu0!LcBee-oU)1?+YPmJgQv$#wsGw<#ts)%VVDpesRA?E7D{$zA)+VU=ZF%@Pq)+XL_SyG<wf5jn~z*r$nR$(-OJhCHXy!M%TsO=!>jf_nC;XaIM;D3hHd<B3VbMF|DmRI-WVXtyY&JmI4NczRDLzg=xDvqkXnKA>F0br7)WhPiN%m$r*E139SZq!Y=})v5#4CJ)6qO3)H^h$aOIMD83x$Fmq%@qKfTVN$)mI<Y)lR*%5g_Ru!hkIZ1R8}#lsm37GBd<_=*37zufN@{#m_Gi7F+0QpY0#k3n^xj6(7(LX9NQn^4G4en@nd-(cS&S%wG(oQ{y%c?P1T?`@6c3{mLM;VW+b;s>xvDX8ghYynpAO(Ib7clL}e*;3uP>eew>R!kQAw<=5mPEMv3Wg;uuq}qnqrGd|9s^7~(i_v;+U@BCkIck6)+lGB1o9$&@=c~tcS=ok_zaY%3fsTw88<{--GEY*`QHDHR%`(-^y3uV>#S8$#Eiv>~p<)o#wT<Q8>I4s6S)7iyAOQl|n8;t${P;10+a)zo(Nq6#WTR3bt>m_Xq#bXmPKs`*vD2(B5krC8mnLCRfk+C$Ss?!_s{WCZZevRhQ@i(<Ve1eZ2$G4pdXvez7vR2B8HHB#fl)1Mh{qK$uO>TrIqr8`ZZF_O75)DzPpVmUsLT+YkTMWjV5!eP8sBj-O@~y7JJpkM@?c6)77s6=bli!zY<iX1l3(2(Cb3#Lfg2!0x@R|rfs?M0Daj<g<&{F;9T`iu1(DRp8A?v0a9r>PcFa}LfDs~>p*q`k1Fhj*@_POuW_XjQs)WuBrM=0pyUq!8onpO%b^g$8PGA3#UCkoiHv&LIj@{LcI+`V0Iekuy`4vAiZrYs)7hnWe;Crg7oM1vck;?Azekq4tPi;|rKxXVM{zHr2(U=;s>a!_2O=m*L;YUUcQ}R(*0yi40>I~26lu;v{!1M>pr69~j6s+RjCOqF&JK>vBr|>jiE?A>77Wsh8O%>l<Ot&xK=lMtsw1|J0I&aJ;pC}%5sGb_t$Uq;NM^su7!xo!jTo`231~XT+pFnKg8B`P$>GZ%h58P0ItPq3DDGyd8qCPYNRf%Am`h4s-)WSCOCsV*#317h2Tj!VhDAun3x}7+WkSx2g<mb3&Jb+awDs?9MG$AhN(9~CDCY#yQjH@7r0Ixu;imm`*0!QiFvbU7w2}~P>Zh)U)XxsQ$DdL762~{aR`?3)Z11u8rf)O!K+jq&vw~&qYCpk^eP6ndU+Wx||Vt>1(08=*kn-tdxzM>aS4s$aU5RZ#nFH1&lEMupbNZ%GCKyWBBuiJe&L@`RSWP>t3Wtx12Y)hr{q#o^Sb2bHdDZj`Jos4!3A*zFkBFaR}=re70?KUUj{=f`lCFD`Dh{T<is_UrOHnw#2t(H$a9VADu+Sv$j;K_<0je(6M)vIv4CXjup3~P`GK-h<@;vWnh&XDD5Ibv+;s*>36CQn4KN>%CZHcs<NLp%U?;WToSgv|vsFd_?VCaq<8u(lU>2W<&=$_@CwOTuu9@6M<(CL23fIyFZj0fcrQw@#K!`K6VSq<9Uw(<F^=HshqzwQ}!M59UwTSl+i-szl-QAj4!e>qsrWu|t!3aw9Tez>r}cc4yafW6FicN`SVMRU<1yKMhaH&wFC@0Y^<M`+)txt^bBsrE=`XODGz@|6|CBnl7^n@b4fr?*<6Fsme?murPB$GU+a+?~@6H!#K%;60nksOSpRkIs7M(@s<$%Zzr{V)V!Q=X~uXs`s1W<jj{ma6TQ}6_1?SS+}?2igd!TE`4NBVxfvuI^vung1qekxGM!*7b}G@0gd%*{9*^6sV?oN;+Fdu7_0V8D2;fniYZ3dL?uHivJzzNdokz|F^X?ll^`kv^v<3jDK@c9TLhAQwg&Q&g&mMFSFh7MsaxxCqhhAiN^&0X>x|w;fZR<BW0EYSjg;aLRG<(^7PgdxnUhwuaM6d0%kFrK*CdCeqe=Dc(e!yQVJbEL@ma5G=_5u#XFr!CKXXa%?02#L&Or7k02j&4jd1punf2NdF3xyx!Hdg|F`4_$Flg<*YgB(i_kMyIf&JGEP!;yY<`RQOUvIE&m{qZ)Od&z`<Vj(T_kk>J|u8x@Bu%ZMO$AFzJEpM!d76^BO^BJf};L?#Yyyq4mDh$3t6v_kzdXA-;ZvebXUM#)Y4Pn;;%Dr5|OQZunq&#JC7-pn}{)mj(KK*Q!4|NPs81m+MaZc@;I^keL=yL$tqn}1noens*Y?eZse9qF4|BFs3k&2+_k;}Bsq2tfNmf_~8i@!CWkl&}6Gs@itcl=C}eE%^r`Pa3Cgmz=d%;xSayJXi#ks}ZWG$L6S;M;@_PDu-~GiFK*IB;;_iyl<22ZrCM<yfOC;atAcYS-8Bkaq16BprAvfscg#C{T%Fqp0S!CQ7Tr)^LG;rJe#?)J4vc6KJJgH86xc2E?O>wP9dR%@aD1pWDx<h?!H*foeSO|A~<N<bTI<v}eWhPVwPX2&!w~+z5ataxA>cZal=qqs>EFvqX_43;B~<Yernm9q<3^sKd#Au}16=Xxk6?AfQqWxw{vR>IfvR>zJdY6Y2ER6X7yDcKe$H(Nh4?aH88(_~|muEx8xO0u;`cR9hpvfC2^gs7*$9-c>a*aZk0ObJ6ha;!XyOf<oX2XpnIJ%<NDWNQd~T{sDvCcAdTb9~B)3%YeTG=~N+xARx>}^cdL+E?NTY$ehu0iPq$O9SN?GylUHLFrh+u$8r8jqwloOy|ODAk{2S!xEBxvk6_MJdjYe8WrzpVR5IBJO;wUsngJGtW-8$*V3F}f^KxLX=^M{I-cHYlm-25Jr&YJVFK9~A)t6aS-bTVX^U|nEvA8y6_i@}Wh!`J^TV^#r<WeF4U6!R&cO3i?<OmeMj)wfq;t2u%LR}#1!6C=Sz`OziKmu5T&mOLFg9j`9E3DFo)YPl|G*ufVVpfA8UdlNA;l3D<_2u$uX4(OEEj`W9s#(6VqZI09SbCQtb?bmM&&`0viO`e9Oq;NH&|d7tP|`NWwBKV!rK!xJampg?70jCV&T&P1UM}&W815g{>jPvR0h&xu4mdDxn*)GR7NB$HufWwB49hgO79{K@P{a)?ZfBhWw+bIP2lr#kJ`o~ik}^}1lAGjIhm0r$SOU=i(E!%~pOH~zro<f>EoJR+8mK+;L!-ewXCH4hvk}!8C)oz1*?=-tiXjhkPqCuaYM?jCaMWc7itp-Wf&@*JL#R3$8jeQYNwP0ljk21H>h8bXJ`fCs#_QUv)(PdBa}#J`dQz5oTY4)QdX09zoH$oKRjqse9%@b`k9x-%>3i=LPf&zBAp~vQT*bp<nI*-PNAxK?eo=IjG52&+ye;EKMPsX`fkCKgl~#*Q>d{thldV=X#w5qAohE!-+39)YU4Dz5xRKg^q=}4_R{hUGQUCI11>uigO)By_bVoVh4WsEFqn-RE3|_SUB(tgYnR;Qj#FHtzmp&!jDxEXi9iy4^hyWt>%FO<tfu)`5xU+2Cw!4^5^{|#wLL9HN&KLkvIGlu+@7i!r$;v1S6eP*I74^otII2CN^pD5?^wQLYsxA~>=!8zUrIv20A~s!?WtS@dbv#@Nsa$kWd_sQ}+?rIdoLffn@#~3u=~e^c@O51uYxTBUsu;`W$~I$H_u1KKDhRIzq}B_2m1UWg@jRzlpjRy>d78}OzyuPNC^a{HoIHMvOr?g6hz%S*K&Ni5>w?$Dm<d_N%pf0{x?rV<mmgwmgJrIUIJQ`7=2*^yP{ndeL54Zo43PsYWu)T-X7F@UGxmIUcxvX#lnd|yC-c%j?T;E39lofyy3H8Gws#~5M|_;^jRo3Jf|$x!oq__9`cvhgfwS@6Zl&|5;xv6@oB;?x5FR{=3jqiOBoOc{M<T9D3`Tn>{ncuT^ke&Ozr?2AREuNz7^ygi?<I3erXOW@oDud8+c^*}uJ~xf=^yB9K2DILAeB6R2O%hhhec5ofk_%LHRs~t@hTS4Yg5QJK>G)@ywDX>oSHy42Rczq3nDTMj1LSTG!rKx-Qk(+PePJUi3n3M;<3atf~9v4)7;=t&lq*j47OyRhSkcFnYcd=2TdvJ={;)$45wn7VzyZ0hZWjBF!1tRE*r+%vcy@=I)r4LOzx8HmeDnBqBx3N$sdV=lnRm>z8b+f!TBiB!$*0Nbvz|avO#MdQru&UBYYdI;0;!6^I`pV-UwPa3_T$10^ka%`IPWI1s!f1iCBoBg+*`L1=O?}BVgQ<0gOthR2bSZil7LyFaRVTk%;5bcrX-@#vmGq{gfd`k_`_<N+hL_Sd7Ln96~?>V-$da2?hcP0|0B!$y3%Q%(R4UqxP@cW(a~()!0tA0cks4M_u6kMXt;uJH^?2W{9`fr#W<l>B%)UxxVC}tcvg2^Lh<n34oHZEPa1!OH}Git3B-f3>F<%J+`*j?(<6KqYL@CIS-5ggTYs`ySph#m5}GBi?$Ss4`?kiUIeE%QED8~hJ+BF?vAR2>tjkEZH3wtKbq28MD))&lI$l@fp$sD>6{Iv!nIY~$K(Q7MuZ9i!e%%{ro?;?$x#^XhM)pijIbKhBukv*kW#{)D+&(m&>GkKacl9}dCTBBdNuli5I7Ogm5ppi%P$n7GtPVk09&F)Vw1ULFaRPJF3EdDib#Yv;++?x!w;=*d)fmWdvx0IQD^dnLd3<iqz+2S;+RiEhs?anGu|=2Bt8$Ej49+U*qunfP5Z;;eI+hFm&|#F_CR}oYz7{=nY}iGFE;k8C3h=*(@r(6HL3>$s~x8A_VzJ!NE`jOjxsi~6Y*!g{c`>q6;WZpbtJD8+6|7H140rvNk)nGv|?iprgiv>grgB*p^>Jk5CPyJ=1qaNPv`w4aYdIB7;NDYTIwA)%B))%u;ViTHh3NWDQ6505XjU<cLOOi#4{oE!;FZD5hPsX`SPhZZxQm$Lw!5|7_GhTsb7(@qd*9nTz7i1gMVI`Q(p(?ngvDAXVZEi3AE<yR*T)sjT7t1GaQ@xDeMzO@vw@T2?C*o`3Oy1)kE5IlS3V(_}xW_1+F!dASCWT(qNfbc6|qj6dDuAZlSLv(V8eonz?Re{gFbYFZtXG)XQR3y;3!O?MF?>3~+J;xFTM-FPbRQ&<CQ@gf;c*H$dAot_VKM=9o)_6F|oT(9by|Qo`<^nyu}r6jIkqF_kohZZAE)qPbbN7R(RiRjOL)Z7zJ+F4=iAv4BJ3L=`lTa%crGPF&sq^cFgm&{0`*;!*}eO$6A4_P%R**%Pi^^qweG$U}l7Re5iTa?L@@U=4wM4fY4#D$F9TdNNFF$&yyq-|SimYDi_E%wTm}qyhO9C(h^EY@3|KB$HWYby(|H|AV5yq5AJXj#eIZ08AJ`@N_Xj%h#hC+0%Dpw2jjLAq~2$XH%SD`OEuLFlyVGfokqZj!7cJxy_>mYd}o_>sSJru+fi>FRV_kYTbb?s<o?F@lv{H=lC{)&1j3n5*=EWeyfv}OEGOXptGi&;YOqMTg6dRbOb8uVt^({&~VKW8mc5T2~ezVvInUeu8c&XZb96uktu*Q-H^ACtJYe1pz)7&vrOrHsyn^Qyf!4*xk)DHC}6zN6Mi{b!~`7j*C0!$>VBx&k;ohP5l54tu)=!wLr1XbGcjd`8PGtG7X6}|X~unmf<pcw(BO1c09xfYf>|m#{sR1^j^q;RjW(RDHd7n53G{0#FR4@K(Ko7Mt|NW;GYG1m_uo2T^MC5Q0D3gmi?c@w_xM*>Ar*bKz_oyMb$&fDtjaSmw}{i4)qW~V<OWqz&8~J1F`S!Q1MaT<j)li4%vmp0HoHLpmv{Xw<dcYr9;x96$JI=Et-=vn+Qf0GLO(%@VkrwWYp|<j!|K{FwMY_g7~A-#`a--O1Ah^pM1ac?B7ZdV&S-F}l-zOaQs=D&JFiF(semWhhSvmcE|esUK6sC`Yp7|bnV@uhpu>DXkqv3r2(GMfN@mK3|D~l0t_)92rSa(;B;@*;7l6U<1s^P73Rrv7!5O!gi%hS^1PV7#2c#hqzYc5<LPx48VS$f07bG39lD}Frm9=9~yeNW>3oOK3M$`wR44wktC&xx#KOg{CYV`C<uhHV}pYJK2b2K#EISZQN(%@k!ox9NVm$jy2p3OqvcDN@sZYWSesL3dxf!ew+7-kJA22T}V;Vz9c?eFy+t>lg$#`gtD1f0xwcw@^!QBXNtj<wsY)4D23nPipq=j4<#cI^(mSuUoh9a*^eM{<ZU-<NEN?w6o|fjw0Fk{JnZmWj#>^%%oSH)P()Ln7S|$|VfH6xXn|UuElJg~`(OnSQheXl*3eWAbx$^s<iQEqZ#xVIk!j9XgC!z(*ZAE{sBvS<c9BN_?!?(O118Pw^xPvAjnD6dr!H2@;kO9f;zOvd{RlSRJ;0L~4mf@^W1PsX`6VG<V&tQpNFhz<w;R1Z#iuAVrO2ohu=ZjpT&0y4sFzROk2W%gbgW=sLIa+6EKU3cE|UG@!cZu>E}60HM0+71-iJw{0MgBvqW%og3Yq&^1%>jzb3kZl`g+oI$3uMNS!`fxr8WOJ{F+%6Gt(tbJ@ndS6!Al^xj8-7>~s8*!%$(@cmk=&%JO_i<OTR_FO(hb5s^tI?CS5i!02GLI*nBd~Z*<{vAAN!`;N)l-$bg-ImZSdsxVt;o%SN<?+##U#0%23`hGhSLC{Jk>`;23Z3o?78t9%1<bW=8;d}M+MayP$*u&T19>nSTTh_0416)@Rb{qj~1$>)<sq-Pa`zCut$_G!4oWRst@uCGx_muzbf#+W<(Z!rN)BMB=TuYm?NWS7O`2#1s!qAVd9^Dm)NvUduMX{&7trpyNfzXx^tdnB*bznwc9?LgNuW<j)`mS%$PJN+YISf81};c?ba^>PooQ+BRMiP`@(I}lYypcw7V_tLU$9~(788q3K~tK%XC_gsQNGeG}qz1$0me@0|!9H%fFD>HDT!RBxYWZByyimb!j>k@8IB#=@V(Nk^o5WP(5lsC!V3^&oVQ4Wx2MW**hfAV|D(##)w=bKZThq?02OIiw_?BNaw2%uI9-J*dx@T(TsK~bf}+mW96J9Fo*YLH8chTgnZo-i$la+4<u^7kIGs`s!G%G#g)0}BV*LmA#IlfQ6L&Zi4WX&16|Gz{823G+Oh*^nGYk&uR=#$j#>ISVi&ujf3pk%R%47!HQw=-mAi3FG6Fy3bm9yqoR3t8ZR25JVUrezu#@YvOfr9oB|u!z7B&YbIoF3-y$r_CBMz!hH#bKm-b}t9%-LRh-5&9}fPq5t{|P!VD;Y=~5eIn~kmLi)RV9e4>+4@ZG0LplwssD?)3{KK8HxOE?KAnF%IjZKe+;_pIVBpmW>;1bqh6RiMbb?bqTrQfMdTe!3Qzu0nez)zKKCuCIzYQ^$sxcIt+s{_N!GZ#C3?RSwd*AW_||&*Ek+cI2MxhE&vuQUi9jh_fIzI0QRdpxsHue8Jii`<m2KDWxsU%Uh=itfYcMwSol@Yj7KDf)qlQ`fCD@sE>!mxMOo-pXa&~?PM8Ah_!NDV6e9YUW!PwIUyD~8N1%x)BD4~5>bUQ+v04i-wL?LLP8X`ZayiE-`V=uirz(XAl{yEUW(`Oa*Qn^g2AM_YX5NC$-d|DCRyJ)p{IyRFbRsxFWJ8M14)ZuOr9K7&+7v@+q@u$}iR_SQS;`|gOmi%`zo9l=2Y=nZ@r8kyOL9)c3-T@?KKn1+TArQ#`zxdC6<&cHG4xsshwPc+z{SbS=rZ$33TYoz=ds4+=im3vDr^ju)i$$fP+6;@zyQ!NO;tuu@&&NOCc(0S1<9vpNWoRdFO8v4GBkTOCp}C33$5Z86<r{8w+7f+LA2Dk&AVe%OSEdqR@TSzp`GeGe362{*-@AP{v|v#*BKw1H00nmY5k2yC!;+nCN7uV{{I*i_sxqod2i+P;+@o04>U6MKd_mF$e&TkN+71;1t&-$+9gVO<Jf)?id3)VVm(a>ww`O}R={6-|pNap))uk-VWJc&xDDptMM)|jx+=DJ3L^JtkDr(!j5<AyPcvg{wah{UTi6=bb@nr>=bFK}ohr1Hmmty9#t4X8~jfuxAei(DX4qkrzLOsd+MS243#>m;v8vP>wpP_sx-bxfU`m;Pk2hF&T*Zs%@?h$OVncf#4k@0!oNd}u!W8b=2!l&06;Mqg|KVAQKpr~^{5Kpur9VkK8857>HABTzC?liZbQ!JHna+;Hi=9fwRXK99`7tkp{0_#a+eB@q&K^FOn(LNjZT;MHlSK)b$OkGSPr0MkLNrpb1%G6l!GIYk(CpEwZabIZF$;j-!+td-NrkbDj+*I7;{Q5hf>qKD)DuH+lDWc(?cymE;)^QyATVA2fZk-Uun26sQ;u~O(Q#9ME1Rm`+)`c_GGHIdW=%@o1jc_2#AW2K)lE6`0eYX+iZRU?*gcKb)ox9AzxLDGI`-kOrL{&3dg!jzv#*5vCh=A&!)eer|;LToNDRFM&%SREopxrj?eGvl$CmmQ&>{nC34Fjr08Y&U__@rV`l49!7{rS+$K~JAiVs0S<MeY=k@g-AmvL@TeJdFB1-HIN!q<EGLwu$-Cb-t^z;_W?@#l0hP79G$5{Se}KbvV0?QYMUMuHwiUX&tQN8uaT_dNAP4D~hyWSL-7XHZZpV^2&$0B1sU#IOS-ZtPaaqaM7$~M}qS>(0UC7k+OlP#gm%1rY)97`WBKP&t?}}=-ajsAGoNjV$94@ZQ%sbHtf*yo79K^;ynbsgikrIf=R>IRqtAaS+Ua`v;<Pn=|we}hP2r~_Lb1y6YX|x&SAQYPBg>#ultR{Jct|$3tiYkI{8bo0vv^FxJz&k^w-#Y^5?&mQp|*+JyM&qDwb2Yk=DQ7-54gu(+)clU?#LiE4mLoaif+4V`4DNs7;f^vkBJ@kiv+pE62M;$JAkzJavPWs^%287NKpqGf5XLO~K)Diwn~qET7#nEAVR?P#TF)3(|YC#DtpA$3@q~2gx<e;ttuznlL5nlIJ2|f8Ud;V#ILZA)ds|Yi*clBS29OrDTH{Qfzc8oF;@>e0kM*+KC(nG+eqdE2O>0$y_pJM=5yS;X|M@Q?lb9(l3_aVyagHym40f0R%Bgcu_BRD%490$q-ioi~`1RZzAh++_tRut;v}18`{i#j%*l-KG+3YS2w)wV7UicXrj3dNhQ!FU6F!7Y8UYlPAT;c$iFg>yTJSsC@n0z#!4BR2QBs@N(ATRg2E<y7RpaOO>%#k$YozZk!=1|cz&CS;P@amymXjj%C6DV0~c=t=xGr1>^ydV|Ih#~YX&YLC)<A+lRF%f<TRjR(!$#s-{g%a7!jV^!#ngbB&je7ivBFQ4?#d#;X!C^+^H#Uo2%QfP6U5Xl3NdPvkJD#Z3J+53KWie{^u3$dfycomq2>;2E~Pu+g5!;`LK7OlF6cGmG1VN%a;<So@SZBtnV^St(I!IBw8mr#`s!N`3|MGY2NLpS|ETdRHmUr^<zrkt6@P4A<orxm1QTEp~GeU4^nQ_Jh?a3{jWfv48yHD6D?c$<@g@w6OfX+w>M&7@%bFV>R5AJB5ozQVY@1l13<JVVkNtDaH=Clr0>_o>E6bZSSE851tpubtZ?N`_(rOv5<ZG`k}0ferec<XSw2-IIi`%?^#1`<0~x4mfRv=Lwjzp3&~<L6?d6EM{0dXD<%A<y^6M4gQFU&wrL)tpEa#VAsIM30g*=p)C&8j&_co>B`+VL1@MCm9ETv2MVav(o=|Kzj;G~xUf*{c|pe}Ty)Q*b`A6D%c;Qdviw(q766+<&=(hK~GadF5RcEkY+h|RU&oPmSD@vvHd=ND(8F*5Zw?tET3Nu#*oV)8xLqDkoq#)}c}(44OqfV>S!(V#XtQd>N{qW^u3=hvpQq@yU+skx&EshYW_o(rqkBcwyR`gpSiVa@<P9wff(XA2fFQ?7CtX#gcQKqAM{rOWLC7xg#Zun|FluelF-M?A)L0!Wff*S@NtY>3qb?=)t|eQ{189ZZBLgT*M~2or5xB#S+i*Z;W`8%n8P1HQ#;=&vpANCCxhx^~mneWhQH3#hj!-R(jZZzDHNx>^gX!t@q`5jV1i5lNDM?<AEQwb?D3pQvbyx_-QKk&e?*rp!~mDe&0se`(QJw!gJ;(2Lj?Gq(Z@Kl#i)q;zAs>je$<ASb#z3JMKuZ<~t0n-Eo~bMKuuNISH<oe@x^77Zhasq#j|HT&FN#e79jjD-^(P_>f>nnmoO%n<lZU!i}t{7cNS`x4;w(1`oBJvrho!yzn}0EB5eOVK465wR+gcOQT8F6911rOr7iaB*<}dXm#L$`<=J6r3aNMRZ6>pXXqSpTZz4B6%W`RUS>2#Bai+uNrBoUM(T+(-R{ZFX(UjB-FIbZ;vu~+mW>F<2YvDA75b9q#qri>Btb)4}#L3G$-1*Qq~H}2hQ<jt1tF{3s!jYa}r%3u*teiYZ1QjFfSydpn&JevGlnere8bS5>r14+%y?b$!M+obgqqaYjCvU%;O>#9vRBn(MYZl6WPm=9_<32$Ob;|ZtV$*UXPjyPMp97C1S9z$!ZtuE&;ELerwo@_TPEF`Hiy0Z~BWUA-hLZKTDmcSs_wIM-t^`BHD?_q4m-NF=8$2m4+eP3>!4-KrV!2=E&2S(JtU@pJuiJqYdZmlxxw*ZNp^g!Ech&YTV5`Ljz^U$VT>B;$xaT5i=+<==XoH&i6%eyL!{=oy#-Z7H1Fq41P?iscH}5upGH!{7|{WO~=-BfqEV~t~2TJN=2$~t_oMPI;+#22=!B)stGd<MaOo#aL*48S{IF5heD$Ro9u}JyH39H+S;9m&8IYQKKzDk2OqSgtFfOwN!Q^G8lC4FX;K=Ww|GCou<ZWq><35{dIW|%T$(f&8Vg_4WN35{<iJ{?gs!1BFzWiKhbdaisjXoUFAgUCd=y~)BTV^*+`+?^IOjK+2!xdF+Qsm|p642se0C+2a6{okuq}pjlrGhy35;M6ge2oA3PdCi!=GhYq9}9!zJ}t%L3rJvwzm%t6RQVp;izp%keR|a|LE`|=Lp#eqAnOC1Vp!e@lPf=BP!Frp=Da@Z=f&WLme@I5hi^rap_Ir(@a2Nd{s)rQM;Sm)_AYeq74&hE2SC>*6ZrKSB@LKWekQeVbttEHhgZZ7S3DIQ+*tY<H-cIIS%;dS7afzf8H2y*$+4j>o03V(wQ5NY24~q2~{R?f#%e5fmy%J;j12xI=B|U0n=v!z00x|fS`;Y2Coyei~i{?l+C%3-vDLbgG6rV$!y1chbvOc8?!@GUlp6gsI~m{`nTYo=L>|-B91Jq0BojnDVa0Fxp&|r$oi-HSunpYbzwfS(ndH#0?*kL8zLngnX>!kufDi;>l;VU9^PI^DaS?w-9k!EEr3-4E-R$eaFMa~mZW4LHdK<*zzw?cs;FiJx#E~nSO6KTvJH8gaT`iXG@Ua0O%%0=k`OfXDC8YQ8x2$3n2^Glf2*PwX8%TTW_ZF+82bx?(}x@>+L^~sB1Q%ZN6~`q<k2?0m(AY^8k#O<Gm)`VDvJ=%%W!X;2NDm?NQTM|8+eJ4FKcf~w9=*A$Q$hgE6Fme53dZ~L={IKf5DbzH7Y}Zr5WCcsw(Y;1aekHwaLCUOVieZpiRdf)DykvsjctKFV#OP^byCLjwjQTLyc}lCSN=1f|!IlbljIotDr>IHn_T@1H5P9x$ei{Olf49MDX0qz`@_&7ck*@!2cV9@xoEC%&@bIRw6g=W~J59Ao#d&iTkf#8EB5$TFN*AS&xNnW1?IDmXD(=@oP@u&|33=PRPm<_reM$On|Im>z%<I5yr#dNre|`n0w$|sk_0rq6I{ns5v-7x3ZsRDQB07W~nDHwH2DpXLMV^&1V=jCQu;L`&JKUfk)T+YECp76-qpIS=WECe*JLw6e2VBAgzq;tEa+^rD5EE+q+k=_eVfuBSsq1^^!vq;tQbWhwDXtE^K+L(h~($zWW&VWiE5=os>XN!lNsq{>Y>s1-M22aP)#y42@b>Xq#<n;x1&7p?MUHwk0;iGf`nhI5^=F-rG^m9Nbg}$k5KVs^EB5C29!y5+O}hEHXWsY$VILY)4#wa};qdJ7sFDxbqvW=RU-dXegy|yvs?<RupMX_%v9r&J`aTbf?i{pN|qPu>~=iovk-2dX6R90$fZ3`m&3Rk~Umo-mJ!3quw~HoiJXdH<uv(r~>LZ0evf~K91-WTKM0M5P?LqTHOZOrVeW91)a%Bawj77gSf+YX7o3{wlMB2>sq)P&SKP;F&{jRSoL3Hr=Ud!64@@XE1+adBQ%1eBa46><h(<?k|p9n=DyCOf`DqNavtao5Ozf);;lF6&$QOge&E&8YBwmA4aV_}R2_4oKBQ5R`(6_+fy;3S;lkbBElfQ(NYu~i4gxq;W0f>rmTHH!qlT5tI^vgT{NLTH{D0b58FC5j4+WcU4&|e)<?kHJ1E|$y%it%53W-&UB}C|lpeaXvmYrSHgfTT~`wIB*EBBSk+XR6Un6w1kgQ;Yw8yPH&mLW5)UyI!UQuruy&)s0nF)|6kT)spz!HRme$br7n+PYt-C1b)cg)RV0CCN9`!0@*KP6B4O5kPQU%%cNQF<P<fs*%(B8b`OgZXW5dDTEFH<lB_V-=;otVB*}o4;ZF@)Z9|2pgwg7!DQAE64hFW)f;Tb;9`)cZHEx#X=$6!K%TnK5y8qIjmF(J3z8iLasY$v5XaNALQ~`^Jcx)qy;N*TbTFQd3fgSl#(9H0jX~roQv#UMGC(xZTc(IgyN`c4&{M3F2tHcYbKZFx<TjpeQ7%uprSr7g*^k0i!8sYHyOR4i8BfHbaaX)y#ZlTI29WhVgDHiuzsJZr)vXYIKnkvRwPNCzVJte6@C79`&hRmmk!6s)5||`7G?<Oj+hIPwNL)mpna-joMGRzAMNapisz?@P{o)J~;X~OJ31l#h6g@e~)RoI@KhO0v0S6B=nULf<S)Eh^6f&U>L@cI73>QAC00K*E*h@QuYACrkSzk||&B_zHH*e)qV;qrQUFCxbuvRM}A?uK&P*dLT$nv9oPD-mXfv#Z-1LwOBv5!#`i6{b7bS3o$fD>_uEQ*g$Of$eHPW<CC*Jj?uJYKahc9u!#Icr;$d;*KX6ej>m@r#B)FlKlhmpesbfJS#d1r$5~MV=C34j=^#a5dIt8CglVJD{@Y*c&afC{ly8AqXnJ0GLTbKX*gnv{YLWzd2Ie_7<xn86GxDfq)5k1G6uq+Gi6N<P-7W6z++$u5?uC<h}>>wMyRt0i;#v!SFTh<KT%HF|aUecleC$2O!cG2_GL)AD`t%wXeO_Ams%Hs4rDOjm(wvJVE*TOew2Na=JYD1zCd==)6;dfy>7J8Rs-{oYaD}Wc@fLjKStR*{3I+Tt_<&33AXOQ+qpTL!@Sr+LYup>LB2UMM2(L6B1V*x>^RtLr%_a2b!BQt7hSW+?ISM0+?nv;>JCx#uXhnWyNEsJ}18`!u439`fsBX$2gcYT@_Ii{<Q8d=9^`Wqg?1oiU`_5Z5C91w+~a#*l`8ZcW#BVA|m+QjfBWzbMZ_ACAOJnf$v}@3ISywT_$!VlZaBQ65>R&PQ9IKFn$Pd<AZ?)mki59_o`LivUK4*Um_c!fZ$gOjqw;h?M~}E?EuUK;QmFb-2{$qxHk=AXTA+Xs>R>Jq}3=8TIySOf{_yX<y+8IKmX!T0sQ3(LRq9g+VkL5HI=j9Wzo*Sd~*DW*%SRto@ZI(`8qT3;gUO3KE)A`uaE8NORS;9Q1Kv~=Aw!Mrl$t<_(z8<(E@rjfnb~<erKRUc$cLMLGGnEQ#@=`q$dFzw%JW2%3l7(voEbV96kYi#Mnbs;DBLun*0+2OcGQmTIm@h>rbraG-GsBq{jGpSr@?S1qA9YT_&iFN7!%~p^M~a!my;Agg)|AL6cWlTxCWFI69=tZn)0GZ)w(wQQ+Lh0sfN=J{Mu#v>@VCrZjqQ9^V8|DY+R|b$r5{pi@}q1DET@JCP)do?<v^7eVaBE}!JCcGOL<<|?D@8XtRja^V?5RP9+;LIMrDPq_*6Uw?zycn<X|{{L!GaFWo7^~Np`6b>y9b0`9`G1|F9&$S^pLeqqWdQ>#l`6wGo^CTI$JTS3zAI!>xj`Fw<=Xhgnd`+imGMZ8GWP}f-FO@`zwHmg28}kt&t!9n{6R2T8jMrz50BA)53D<YFP<}$zwovNnFM(cz4he}HJCxyE+R2U%_6?)dO3dLXrDFR$o2wN4zj54+CKffa57TPkgM{f3EK4o=XRZnnr25Tp%f+~4Fx?jK1hbK2Jk_0|qS{I03J(;M+HU9|!kTR%fuIRkQwznJ4&Cj=*+-Yi5pl<W6=&afn7LxouqS^eOg>7Y?#me6JKQh^60CT6m%6G!<w^6#R;Ej!QxuY)Mf$uWw0<CpK!ZdPx%$6^<?N=;*)S|sE9FPlaLk>tJxKHw++fkb2ThH?yXsaH(@voYH-bj%<MGu8^FGG1H?hDvAk9NiE+0Uz%9Xp?JBk_V1iGJ*?HdlozJRSd7phjtOyUO3eaWMMc>(r-kI?SI=?P+pP!+`Z#G_U4zHspLgb99Xrwddtd`ld60x+2KE$oq_rNMV&-P_Vy?S2047dH(%r2TBWDZT^*hM4j9Mr|!p_MeZZTZ<6(e8v;8OvjQ7dOvT)(F$_oQ}PRk;K&nI<Q}DMb<YB6t^lA2ZNqa0^tFghP2fj}bUxKaGnLJUu1Mhlffu1F<$t`Q!LS&~xTupwYGs8Un@si*U-LjQg^J_U@;Pv?Ca6X9BTPI71eHLqHB1EoHYkQP0JYkws;xr=H+KpX*~x8%7DY=%hT~EM0IppE4*){^KLJ|m?}S!%_h#vSz8(Te|F=GbcK~+)djKLQ?q2k*C!N`&bP(ShwWSKqVduqp$t@?N(_(a;kwxh9>(YzH0o<9jE!_^KQx>#U0N}r!>BNwrD=j#caJ6rGxgu=pmh#NSssXlu`fP7$rts-;LC0#LYRwpHR6)h~9x&CYf1DFBu|ipD`c&=m32RfA`k#9|XOtr|SBt_wT-Hb-(y=Udqfu2n2pSd8w=F!$z02V2Tcn?9)K^Ad<Dd0m{PT@lnX^WGZH~<b1<(1g?J^SFceh8_^F>k%j-i7pAZ#MKvtscja`!|Y4&>*%)MdJRI`Sw#*^#lG<mr3Jt9b}y<1`rqGvf|NTkk6D7VYe)-_Bn)KyZLi5ug%?Mb#g$RIn9G^()nAhg{YoDI`64BQdtjNsCdRekEQ)6Go1QvF4@SpG_(^4ZI+hno#bY8vnq#fH4OexrbuR_q8uxizJWMi>a~oR*Bb)1hu$(Zob9eSEJz2aU+EzAQCM;I=HT*xNiM8%!#4RSmf|>T}=BOJSH>GOk(!MHUEgnhD>U^d#ARv)nL;zu<!NHQgRjJoo#Il3_NeK5+Fi6ezxGwnD)0%?blkb!qxM60oRVwo6g_8(-fB9ODWZ~v;JCdgh0R9Vv*?D>kSeXt>`g~N~pA3W;LJygCGD542Ok;^2uN_)&azb;0N@8%G69#gtovH3pEfCNB{^16M%q#1Rwx5l*ud*_ODt-JG-ST?N?Tkj&T(}eW@-buf8I(7;vh+(%zkcKpQx^VVOU5{Zy?_PDzh$`yr*89UGro=@BCA2Rcwf8SzQrE<d+rvFr$pvy7b_bCR0ZvhoZ55+MC3L2hP*vi`jomYMORKf!$nuBrj|s755g+Uzy=jrnD*d#Ihk>hC*Zo^PAG$Z8`9w;E6XE}*>^JKb{#Cyi~-8BhZ*!Zu-2{x1V`2?{&OuYr~8A0nL0in($LIQ~l_W8}z=&WWqF1}7I}fc`NJswVyAr=hst?Z(G2M2V*%%8jhijEV23rN`zfv?pz(XF=}l@q<tHSl}YNZ?#$!68oO|IBz7#GYd8XrOf8-Fw?CpeKkoeB%E8pCOfXpN+yc-D@<z41^z>&K~i^GCc)~{(gnkjGhp;@o@&UJFs<M%D*~=CY>$H_hNJHYtQ(l>`L4Mn;o28hsI+Bp<2p>78|7Rkly<Y_TK_^f8n*;qGlU*||Ke1F2v>z?`EW4H-<D3&<mp2o2tm(mjaPkm16GLrUZ_`hos73T$B2(_-H-735q<W$=z)bJlMIC&bj2wJ263~h8$iV+9bQ(^qk7FV9nIXH-F4wX!AXHGOGZ{bd#9X*x;)cT>FZkpSzwFibbr%IqfDhC|K<+t9dN2{`#@uU`_VWz`xXDOF7AeKqWEvgTmN%w6P#(kJgw>3CScZ)i}=C<+|EJ>LJhbc#((o)<bjw9D?Cz4idC|oHy8f8C5nx#7DK<OtCTp50R^xcbGvNenx(`}`vfqoIA6C5AiU*Yuki>lvB2+x_KNk`0ng7QVgsP85e`8~UDZWv94J{6zhD54PgL3mAfNem4fxJmE3Ht}FU_!2*P1%)M~DZF%|CwqB18^?1f@%ib~IoX8n5LPf5{p6kjNoFHm_ROVwGBe&uK%V5&47c*)2aEwP=z%oA7rDz~Z8iqgB$f>lqMo=jPchvc|%6N+$XE%c76r!Y`|iZxe*Rk#Fcj7mjy1VySHHdjk+$eQ<O|8q~K!w*jy;GyXbwGN3U_Wk@c@xD?Q^GE)H;1EbD#mIvXH<U%V01U$wQWv~P0bjrA{tc?8{cHdZT^@9PM2{Gh)I5B4orO-j#HU^ND$RzeLTfVQKxuK{XXfS{UQ@|g$D>nWfy;}PBW;Fw1b))pc5=Pp#eQx-?142eGyI~4JY&w@R%VCm`!}Mnk^Mb{p4)VUx6cu&#mju-5GL8lOiUF`v5MI&(HUoo*bQ^(|T$?}(oAzQwXlbasjz4QoqACg{IhdH=x17t}mm{vl8oD^90`;cceHOP7LTy30nx%(dEnI)TX;`(Wad#>NSI#cfnOfnG3dUv%dEW}Hzeqec7xM=i<y3D!&u!wxJTIO!Zh+<M3yL*?s~^(=aL`wFGy(Sy#AmuDZ55B0rcC}ja(I-6U_WSycNDfc2tCl9Y;Zo*Q3LglWA!4&m|aF<eR;dRp;Ol+t(w8%6~CY5{Ndp?aMYL@(@~6SPo|q?Yn_GLkM><fp%vOw(0&Orl#!W&O71aSJ6W9J`o3!bBn!ky2~ArD^YiG?(15))xobe)Xp;FNC(9F^O6~>}!&9vre=zwgIgD0PQ?9~X$VcM>4r|g{byrG<US6&aL-ZlP7EX1MD>0P*s3K37QaPWic9mpISAo>lkzY+@4t$Rcb~b;#GO6i&u{ZVtO!i>rkZ+_XLYvZ?x18kW%RbQ@rDV*H`a%%!^JqITC3$cBnNY71lxEUH1Lmn~J_{RO_o**(kXGYpE(V^HpLsiTp$6%v0HjL2zo4xe#>^xp(aVD+W(|sNhefyc>;q9PM0Q$83>rrTIs}CnbIcTDBifpaIj`Hcc|e>9)MGoF;8ml_Iu?q&rgju5f0X9TwMEKI_n|Djj%&zafJHVvhI5!270_9}*w>dP`&pyk-vaw?0-{`F4KeeL`}$P6ldN{Um(eua)_~G?I`b04^G-qN)<1P^M{H@g@)G`!@$~$neBRDlWdh`2vC%9eMIU>fR#nz4jYhG{B?Tn2jXkaHCLg5f0Z;3=gsGiaW>=@0UDAbyJGgJ2!yy^<HD_{Z1yN9FGTpB<j{yqcy}X)X2^HH*oL-hrmt1czmK;^*jjbmX>PsQhtO#IDoYKs_RaFf4Ue||)6eHC8?HvvV0EH1dLh^?Gx+?;l+%!Ij=IhUjm79uO(lJQ}B7yO(c_B^{$OW`+wjc#N*7{SBL!&@b<S_Za5N9vn9;fN=T09p_*}N+MFZ82|EaEoEzyXd-o}lCjudP^NAM{Fd7aH{O8PO}}zfmYJ$OzV8?I_;3vAXMeMqe;1pQ%0bJ;R7+F1MYLi%c!n8&24kX7+%vhVn_F1;RZgJ6LZr2sYuXBi>q(Zl0y08+K?K)-{eCpd+fvm<j;G_gvw%_arRM!OFKQ$${lH5)cN`3sRhXZ7M{5-ez|SwEy#qUsXtW7*uJwTDv76&pMqGh%5Ig><W)p5=u_z!rAwh9c9rsR~thY`Y~-490p_?N+BURzTco@2v3xgjy9lRT?;TN6eC@1rNmLI4Dbda48w^^&(Ffw(Qs{er;NJIBeA5xulMvQlw-Bo)hV*l6fBy&os2YGMJf^&URsGcRQWlRaWE%%cULKj^OX&bUg-Q2=%+%{O0P0+xOfTIK_ksGR-#<Kg);64t!xgtFEw+!WU>+Yqg`DGgy%LkaGsF02h>8_FCLcqB3Y2(7*iI^FWD4&L1f}k*7|ts{SKy--<-Co$#G-UvTjQ>yIQ+Qk1A_-RdHB{%8<0>hl05nh1J?<gMnh*{p`D{%@uyObz(@qd1KNI)~B8iD^3dBHMmOZZx)hNG9av0ssxtrUEpE;i=7TXMd2hTzrh+D|H362b->zhDv5vDVl*B%n~9LH(B@Fst!ZeG&=A+nZ4a~g_*)sN<<xFYter(SMforwrvLvMm!eav0uis*_FwHYQLEzi<jf)DLseVXCmavo!xI~qEY7XhV3Hh+O4-sUO*y<X%FAU9z+SPv8{y3lL|&;iy&c7eAL?7u5}KMXuwg2D|2DlWZ^ubPF)FyNSPKYm`zM3j$yy<{ECImWM&52>(rP^PP2t5OVX3sq%`#?T`XlIdTdK0osqs39+KaZlMV?FPgAzh*851<*BhYLenCvw(bko6A5O8Ep<5nrUf;ME`xd#oa0ahc&O+y5l*szJLOd{3ZFLd86D>_bMO=`tZeTJ-9qDaVK80kS!=hdsPS(LYXU1dU25wZ1`j|Zr<XNG#r048PSYlH0H@G}GM&{C{0-^wj!N@SeyaY1P$pJ-i}g`zxl294K{e)FZ))^|rIaFD}6MVvR-LPq<D(gf6*^C_x1f`@#Y=56;Ace%<ms0xS!DG<)843aFqE36x#B}1{y?|U33mM&=HY=0znXLWS`Vt_+-{O*KK3$UryP0EA@zePO)cu@#EdXb&vhNqTjPeYgz{=2b+fqcZgWZwZ@PC<Fr=G}#-x7BetW5jP3IjP%}>C|#@TjL+)?ntcb?xPtcjS|33I|cH99@dmSY})quVQM3#P8M0v6s)n3kx(QBP6#+FE#Ox+^WnjX;BmE7a1BigrH+!SV7b#PAQ{h4Z>w81&?Juinb+WsnNg54ARu|3>2M&$;d?R{_M-W|7!ues(M3z<RRCMW>s5&|64u4cy9DjO`s_Y8HGKdo_2K4pOi2ud?@u2XN%@F}lpfHjhp#F#hrw0eYmOEUD#p29%5<AX&Cbu03i5mq6|yeywZOgx_UX_pwVkp&pA*(RxmC@PX=hr}z;u7Yv?#*(x3TUVYzM(3l<mFSOoiSF^&sC|8*Xc8jE@?T?+14`uI$11F#-U!XbV(Fy3^ikyTSo8-*k~PSRP6&<^QikS!4Q)AO%!;<$Cp()1?%oWdO!|y(v9~Hyub8_WCgqVUf<%m!wUt%f}0Qjh2Tl$c{si5+5pPw5aUNowR0-1X1dGCU`l#tPL|a%tO51{knA5FzzO?bWcLUM0gI|xa)@T;dt_Zz|6|O7L$+h*Tc1T@nW6b5F!sHx}+1;cQ%f3-9r1t)A?RMxcdzEeW?nSojs>+5A$T~9uXxXZ!0x8krAeRfT-ehr(kPcr@a5{q2m5Zn+N)6f8gVzghkJ#8_Xm$zC1iVHVbptF0I%^X<Pt+`y#@^d;?~|Yew|*B-$ycFg9Tnd9EfW_wd{us|*lS**QP+6TxSc#mLo<AqlU09L%?QD!-4g`nxcEz^>E>N!cK>0ypmsa!_d5^y@&`!LBO|MW+RKdl9uReiXVj;MUK>3DQn<5YX{sIWarWdn1|}jWQu-$dUNd#1bFg`#J~rmbV929dL7N5^M~2FTCP>oLTj&lc>l;tz~dVH5^p7mt0hpLtnp?dRdeqHg4?wxf6Uv4owWv#NJU$SpPBJJh82VLBTi0gH9mUbG4<W{0pkk`WbmP+r_#5I83Hgw%SHSNGZS}6{+nR_Ixa&o<X2rImbPX7hwmW_=bL;Be(79_rHb(Uc|+tQh86Z+lALfbT!5(hsy|MN5Vh3&ToqXOYLW_;&P}+eU^TN&c|D(e#`T-)<BiHx+ZW(w3w^8i8%j-2ANzW)nRa9fz9yDrTD^TjjCdZJ;G_5ajbA&wzXuLt1RB+Ysu=b8k+ihuR3UXBkzcF!&nZ2+4YHtw19ywhTJ<4tT)Y#F9_(Jps{*y{(&IXQ;C`NT)@VnguBp9u&Rxm6D31%-!)Z8RDUped09XIYPn@^n5Nx!=zPUe6%?r`^eFC49}dbod~D%s>-4rzGgnKH@NNvli>UM>`eVglYhbDv^$wgTp$;A=f2YVpN#Xf{Nol*0z%;^j)4*dm-YV%BFjC%L3%4SYF9`Th+%_ne`}ArU6uWWt!PkuVZGu-RI^UVy2WX=L0*|G!(+qIg2~iSvy{B7gd)27!fe~0BI3GX<hZ%K5z<e<yIi9`iFhlH6#FmsLL9+9b)zK|9Oj>AXG_o>+2l*k(`=ke4MCIZVEaF-4rVofsT$0t>_q$@vU$6mTdn(fxY%XB!b3^h4xenhZ;QS3wjH2-|EX7m3FG_9ND|J>X?ld>ygM1v*;@c-t3Sfq+5*}iE^PmLJww^l#Xd?46e+Xuckyc!R;T5a+sqkT;2?1>+kjyM)Ph2rh<BaFXQruioy21++(=!6V#@w*++0NQ+oCf#gE};*2b=PDq?`#(V6+65@d*s}>g|}rI-|htUvY~<TFw9K%+%77WT|&J}@CQ0vs;2zp(-#Zo;9@0B9gKhq`$_Ue$tOIxLpLo9_Zdx8!wR#;2|A<o1}8+}lGU|{>O?BWDteXkTKyGragp9NzKDr3an;v@1#k%B(vD#Disq33T|PwFh5uJ0L3#p;|0q-!ucC%Up!gSO+Vr0DN`eUfI_|b$Bnfk~;Wo2TTPD5f6^{JfYklA;+w7Ned`O7ngiC;7LUC1HindPSU4gbjR^RIP^L>N=WY2p~f-X-~jTSW!WFLQ<dLNQF{jI)YM)T_cnR+u*?k%)!SKsmPiBdKK5)#8=1P4rzE6I3S4HYl_d3jtmYtLYQuo-qYeUS%##iV=So>r&2wHd~^1g8#d!Aa|`7t=6RAF$Ly3#Nf0i&?PY^<3(Y?no=+r)n5%r1Sr+{shl(VRny(Dtr%&Si!L_jlX&RsIyYBz0qw>@Toc}+SSD3j?RS{{;7x2j|Ut5VT`96$}t9eDS>x!+8s)Lcfz2#uK<M74@p2DN&bv*Ej62%5`_l;VnjSgPC>Uh3A2KY@3;)dW^V!9@Mar1OR}Sl5>B{lLiDrQ+OU1dv-bf;k6l;0Fl}brE<#%F_Jqwdvc-I_D5Gm$-D+oo&&!q5${vfDIc`1+ORK2etyNQAh=}d?LvO}#2=<7*V=DA5<9^v+ZtJe6AlTj}=D`cYYilu1<#CL*F*uGSCCmNAEI=v;f^476Nxp0oe0<J8XcF|tC@R^!;}$9TdP+qun>%s0RW2i}SbvDD6N#U3Oi>iLUhZQ1pzhP~MX0ei_!hkXW7v-z=v-C5IXQ@HfU%@>MG+Lp$aO+c8++2xyB?$|O?CP!3Ci#&P$O=cLO?Okjd`mcK-EQeTBouo!bew;k$^bF_k8Tum7|8m2FH1VJomciR1d^^t=Uoxx7P3G&CMm4rp1l?JA~(@cD0{zu!&NT<C*?s4Xu05hSOy!a-gzYnWhTQ+YE(P0b(l#vSd8&ro{8pt4ZdBl?f$`)d=pW42(V>v>A%UyKJzbz71C_NRfXig%?_nLZTKOO7px!wXp#vaov#QueLJZR&sXfuDLo&Pa~S+owJZ@K*-8l#WIObWroDST2);Z>6rE1L~~tr<T|b&)Moov**UO}F$pvW`Ryo^MK{t5tRC3&mo({shW@Z2d<m}GF7Eu}J>nb#N{$wbLLUgaNbG?pf)sy`Ua|E}!g6+Y%uP8|3x%KMzfF}_`A5bzZ_;)7oG#gx7&|HNTw#KYtO9}W^G3A%T$7P2jO1(3FyARanKiz*%?>ptf(P=s0j8^c;3{#1scBe?KcObyX)q0onE^=aKR;;otW?*h|I%N#<<{Y$*j3bs<k5bUzqVfKE$C%HO?YKt9oAJl?co>#vH{Jjp%y^Px+kWe%0et8x|h2y9=A7+r0gssxQ+WQQ;qQNZ>&s;j)CZ6m*CNq$4*<}H=KDVu<21MFrHm2;bW-f+W)Z1UB6%%)GsPJ(@#4$h`$gFh)_%JFu3bYK%-VU`0TiSb;fNxj2hj*z%iR4*fgaFufNmpo57>nV|#*u<?TU<A`RS75VgRna>B>K+KUKYc>cL{NCT~f<_OsP!;^Azi~Y+9pYY?zy#&%L)ZQwCZRw$`yzedIxv0q1WdVSQBk*L1UI;HUakt|;Ql~ov%Cg_GMGN{QL8Ei<lJO}fY~Jh)FfDbUbsP$}x=KdaqSqt9lPm)+QAH#549eOFZhydSDLxQ+wACe*(-6jn9FbGBr$LAfPOKdT>|2Zk8`XJ<2im(*E`<{I2$Q&IH-M{nMafgmPEMd~Oc*Q`pu=z_!XC2I+m)?zTL5J_-J~vFEiE;|h?(s7@dg_}%<BMgq#x=livAesUP0sWkT|;d?`i3qY^mS6GGSu3n&25C2&1$y&>DuG;C<y>Z}O{!5a15&`W648%wY2>NgzjHgzJ~Kz7vVa_8aL8ze9ILo#p{3<fAG<g^Mik0n)oTfl<F!8DX@)2#|-XxNuutC%=1Oa_v3s6Z)~CyljI6S*(FbYLDHig*5_o?_z9cAiiHBmm+E|AGq@31!+G9_za#Z#NLy@fP|O4u2B?Z!fR=Q15BQA_wp6UIGb&|gD8u_6<Z}QVMILn7eb{D^by{q?9}}_1$I?8@?VZi5axmoXV`{dY1({EpwyUm0L4Y=X#3<V(d9Bb$*x95yoMlI-Z>HQag%I?O0o;t8_-hCO<!RxXLM<!lutc+C5aKJwQ;Mj44u}ai{!L+T(wCLta4URJBA9sr1~~NVBYWOngz6n<icLe1SiX_y0Iggj|SW5M7V4Ie#BiODJGXvnM+ITT(_Dy?GqxS0K)tF`t#-(G?=^?)IuIhD^s2YfCl`q%2>hY`17>}J1RMSky6srxz;TIC^M-=G6FHVP6l3(UdvH;W=!TXJ<jN6&;;q-TKn$2cMevWHFPBANCe#bHw#P_N=6e~lK<Cbr1%#24=67b*s*IK)2i9ylleDOgam^({fwS11S2jJ`Prj)5(<|{M0>n;1<pXtDq!L-)DQtj>o;KrFxME&n%2`wgndW0T9;MdppyXzk>r-9=)&mr+uv0P!xK$hxMQ^RE3}Za>7fKU=y?(hJUl)T+buhh*i?N*7j9)#NsN2#F-iw1FGVh>V743h>7&V5C>NF84&`+1f=z`DOl7WIY98oIRPF$){D3v`d;rxi%f9uvNzK20QPuh+bTb|UHZ!*qwELrY?@H||NgKm_Jc`7&nZSFsh`l=5Y<UihZ*kq(3~U#DBGN9wX&gME&DQL1dYzSO3dK2go<kJ1ux*{cUN{&%()Fr%1((hM1X~^~Y+Mq>`=hDdM43fMplZjkK^=L{UMSHYNuZxEn0qCGWP>D8^y+YqV^Ai^_52cJhKGgPzv(3&gzeDpEP>>Jke9pFl#F}0kq^}zUUg+LXf;>rp9-t^-wYd|dVY1y)gN($Wla)x3qka!ju?;NaIFYPo}gz<ZE8S@vU_dH#i-89UDn5J^<gw$oaIs_o@&n68QB>bQ$DR8@?68H9BTpGa6yB|`Y#1|XZ@APoJd%0{)WXq+SKB}wCO_?mg(^Q>>-S`G_#@?SS{wMp|25egPDFve{kosm64KZY>Dr-J_?_R(hgzOU`SK`=da{^UbqV6GR3Z$Iw6oh@qHjoI!W;Q#CS59-&-lt4k(&a$ndMV3qf$#Lu&{H{r75_o{m(2T^z$=W=B;cb8SMfw5lert#DFr3hCW0pCGw&>@<a6qFOP-Kpw{WU&6omB2M1|9_b4LR9tc~Ps&nt#}+0nphPe#6X0Orz|zyNVYOr3H6zTEtCjmUn5o2s7VT}MRsPBIsB72bgjz5DC1y*A8D!qA78S&rNF`EHl|iW{ch4OQ{iGQ;V_d4tQUFAK9(J_mBkspCMi_hr{()tc+Mgw|X9pX9j{d_@g#pWYCLX3O)Y5^bLjJnJ4T}oEOv7h150273^V&vCSFtf~(Z0^&&sXH11TvSED?Lm(@zU*#ErELU*Cs}3f>qcrG3!F9qvnd-dYhLN6#KoOw^%o9Gs8Zh3mghv0)Bt5CZ~^YP}Qn{<6$PTG-zb^R3+e-_8S~Q;K`d@tjzP4Q|r7vGERH6gu%uD>dwk>lEr0(0PyV(8{ANqT?m3;bGrOz^1#R%0uhbqwEvLCTG}ooVqlYGX)^^U@=b+kloSkgLU`j&J!;<SFi~7FT6(!uO|@;Gxsj%l*OhJHYJSTzM^;;P?C16-^Hji$Z%Vgm;1Se#)HruMlgCt7l)52t!4oY-1PeFpKcyK_`ch4Ws)A@H;ZjhpFFx!LAsgzy+Wd9j(`WQe54pDqV!N&V$_`WbH>RD{kkX9-<L?}2RZK}jT>QwsK)!N;Ul)3#jg0-0&$pABb~>`z_l@!S{7G>T1H-^w#E`hoJ<i!JVFH82tH;b$;k1pX&lGgMG8zG)kq3CU1Fz)1*pZZk473qmMj$?sa@MwPR$G|RpfGu8MRwX;4|pNwTW%3UFf%Nrl}==z0c?%|i}SWIX(Dka(9bSe+6aT3bZ|^bsf@E?;*9Aua^tD>5jmaXG)5@sfmh3p8vQ697A;ai49FLf%^jvL5(z~U&8F4fLk)gvi43^3jmK;I&cqU7UeN05Z*eVZZFGh&CIy*#{CkoGO^I<gBeb?r1FtwE?4VWmcMt>;CDG(CWalZ_r5iFPQt=}-VnqI2!$U-qIf=}OW~izDR0@58U012D7!k^SMcpKl;GCef+D^^D(`_UVA^TSnYlC*ZuzepGxD+sW*6ASWhX>(O=H5l5G4*2n&Ocu4pT;;+!yQTvGi6<eI98~hrZC)UlMB7s=icmp>?BQajIQlR;6St=VoJHpl8A)0t<7q^Tq)J;(uc=C_1wF|p+89d{;uPwr+9;PWQyBG8*zbGUDaNqGqmCCIlCEF0Qo98%OEYz#ega93Moh^o4KK%O@m<ID8$MN^dR21?}FaEd8qDT`w?;n@`T2m`9F=@DlVoss%zu)e~U3Q^1}_N0r}e`p~5VslnC`+Y4Am8i`4Aq&xES7^FZb~yi*$Kw>PUg38KniITB=MI%2->at*>v&B7nJggkI)8{WO_L(o$NpG%E_2<*v#B6)vN3o-`iO-SiKqFjXJ_`h{v0RrJwO^AZRKC@({8wtTXR`UhRIdN?3G|gjRa5a&QPN(1<#2kN_ihY{a0#t0$(TAhQPq9N6hzB&8VA{e{c?M;BZGJzFD*Xln3H1^5xEbC0>Y?i6huE5RgpLKn8R>zYL49q|Mol5s<~iQ(5Wqp;WC1-M<Ab+H{C+dr60z3~frcQhp>#Ju9`2kQA?flc(xI0OzS*V<{+{+lG5k#cf{rdDa9IbG{^y71@DKe{Ibw0H?BP{TWVof2DWz13vP{_ult3I<CN-(KcugOpC-mD8UKsDD<Q&Eec^nduhvu6-W_HI>vl*LRGqTvWoHQVRfva8m0)jz6;Q)>=Xj(P|;L>jf!r&eGwf4qRg)cVy$?@{SsIUBvUt9u)U`fV<aWle{!WSR5o3uwJUlA`a{FgbiFK3@`PKTAR_sPz_>ZiNCYULxP%jnu57V2H2R8*}8Vd}Po5`%`Q!e%zD0a6eI2nFI`k_1_n$ca$t143{-o~m#L6XXOWQX(Rf6eKAuW8Pl{6D&QS6USbsX3yOZK0C0Ki-d6ipGOx>fv0bMITQ6b2v;QZY~Z~DDc~gb0?_}0-3|GSp{t0t9OEdhQTR^E{YPG$Fb7BD=-}9UZVwdmn(T%GZ|dgGicmO$d_Gg-vyoWyolEp+Rq3dKSW+Vum-b;(1N>^za82}N<X}c$iUKOWloc!B(ebRtNOP|5(hu5g9?Huv)8VtNqJb5#Z@ga++yB;*!G#SbKUGJw&)E8KEyiDRB^`BRg87|$&;4t7%nBohi_n_BGmELROfCI^mpqd(x0@MDTxlI@StOhEN`KTlLX3x9uQ))Py2Vq<Y3qug_jGUZxf?1E14D!hcKx*xJDgFZr(M{<n9TxCxTOup3XA15S=!CrBLl2yi!egKk~1~XV4|98z=_OQGf3scv2PVk$=QzSl?%ESH3HMbvOrov1!0<Gpg3FFoHG4k&clSjzOFzf3JZUB$7HVulr=>8QUw+XebRB!u~Yk-#K=sg^Mb>mxTugP^~g-QfVQ2XYxG-iINi`<h=%=)SDrz4IZ}>5i%<<V8Z=yh5RRFuQo-IEk?q}UN(fMjNtmNN35ESa358)+F8@Oh0w2}O=#{JD$Q~xy6P7MZfbp{1mkN2M)WdL1Ah8anRdg=DdD}e4z@Bw}?xK??gI)ArJ*b&Ax0t<kd*zB<3_$I;R5KY$Mcv^DZIzQ?F0ND;>k^xe{H^W+HDt5W9|k0g@2?a_go)^DXKlqO@$9SuNomFd?R}hOH2vsloweNM88kjqJxbn~dS#3P)uCiZhHvxT*vR_W^7zq_zpehRb@cl0dz@lWm<wf?4O1ketGtMqOPsw2(0m8kV^^J%M+W^;AC7HRk5)i{0b9;sksKK%0XaxajQ*8B-jG;1^T6Yqb^ikO{{vsKb(s|^!Sae*VBCWYq#02{5dl)}r9-0*st?lB0ww#kO%o`)SYln2a?Osf*Xrr19%nYi%U*2K+iPlUQbYwAhB{@BqR8c@Q;iFR;P0>x51G7^0Th7>*gN0~q|U%@Y}AGm-ljOe(2>0n&|7rBD6B|~N{n`GKin;6hHGo4ak2>kMF-0(y_Q3~{O~g`i}p0I?#982&6*%apX1xB6{5lrADLG<#ct7wjfPwU(3{LAfTjbJ_*}TXJy0>(iSPlkD`y?sE`oT|I?nKC+t%p_Phb|y8N;ddTuw4h_dJ&)<KP1PIi0@AqhsbrB(X%j>GXK_{(B@Bl|g8qognzl8tP%dIv9p5xSlKg*%?w^GtRCYR5+8P>8NmuNu6(8>&|=@j6GK_)bd4`u=IF}@LSNrXcbty%7=56_P12#V_8j>b7r6B6T!R*ae4}5F;@G6mUDNK#UQ?5-S}7YYKIlK8`6^l-YZFr^LarI(0rvN)aT#1Wq}vhVfHvsa9D^2!>S0RO1s_hUB|(%ZtO>~FhP7Wr$E`f_+fPpN1(Lmro7faYAuN0wCpZ`s9PqE&-<GbA&R%CH-s_49Ln8ui*i^2HoNdJ8k7pn!N(edU7@CIvJZOwi;EJEM}(!sXaN1MBhKA3pDr_AGf7CF0ob(k&_BK}(QKk^tIlWoAWGzGG`;pw{ZQ8dC@4q4YCWS_R+HLlc~vC|@ZJ+tz?~pf`jFFr?T(Gs%o3&KuH4#<S}=afugPgd6-K;%w41qduXGF@G)YvFowU4K(~6xdUB~DVMd5TaFXQkc385~Bkj3L30rP-Hl(yWDQ*Vv@k!+g2Bqa`C4ENPzM8_&)3vs#)*%<Iq1aqpI$UK<;eYIkUs}+JYjy38;)rR_bHlSL-V9I$R__`#bTTy&+S)Gt;KeT_EP`iYXH*nsM<6Rn&RlRi)eI?elMhNr_D+U2dOP~JVFq8<=1yLY@_819B9iH_WKGA&pz!CE0+|{i+p>!kk4B4Sh9pQ-Lg6|#>W@>t?Vl!o9^Fu7XGHW7)F{mQt%KxOE<pw#CMSeB=ACY#EsoD%GTGDqpQ1Jb%7JaJ@yOPTxdCS}wyh);8l&_0x78}`dvj`Nc{?LnIj{p!IU7%Rmj#`d}s(k`7GCR2Y7B86*F$O^|$4p-Wqgops0mX$E;cJ)2{lTcy35R~`VW497E5_nyZ#|g=?806J`=>@6rO5DgOvaN{04~y`!?SVH?7ynF>0TyGH|iAT7G(~>pHiBj`<`iE;kw65#fJ@<Q1uWJTJJDXW)gr+fzb}7{UsKn2e_!ex#Pcx!m~b@$=vtl8}dg<4sbrxA#)Ybt3vQMQU|uG)V5L3R{8z4T=>0fLQWJ0U>$vYEpZ8u0q`Vb#2wu6Mjp$%{wRqvEgJ*VMYygY8=v7uU5nfy71T1H^1DkgXEpD})GZZN#N-!z3LU97g=vLK)lFK8GIxM>L$_vWg|vxWy7)EqsuCXx1@0S}E2vEp#NekP|I0Y@Fe;)1zwwc4eE?k(+9%yGtP`xg=xDipjy8yXX=DI9lqW;VU&8}E?ep(5RG$R3D_}0fZwmKa!stslS)+TDN|5X|>rB#n%18uc=E;Egi<_~eoa(up-O%w6t)12BQzvkr4kdewj0N?=58ndU1CJ4~eKBdchRqX7O!RogeFQGOd<>#404e<HR!}U~#~%9MIyy3xO8brM>m9^Pu}`)aST!V53Mj*^*K`PT%ylwQEfM8a?#R;^Z{~4aSFxEYXRYJ+ncjFife6ek@dS4+x6Kt8?d1v_Ab1{B`66gz%0(mMK~Bp4F!_kldfd_qf`~1Ks`;6Li!!(fpS4OeOKG>i9_W2{6(1Qx9&f|`Z_6#nPu6d91n`|)$kPp%Vt}oLZxF#2iYTTWgkHeMj?H%q0FdYgt_|sIy?hI?xaa5G<UQLd6C%j_H=nH^=1n@``F+bfYVBcie?K?k-{qa_H^R2aB&#wLCKKT1OzH$CpUv<IG@%IRhrONI0~)X^6QPIIXxssu#skX9xFkpLa@!otz%%gN+|-5N)9b3}{;gAWJ!{%#tT||L+xmO3*H`-u^W3VZs=_&Z7_R!NkXzua+)^f)GMiA6j@h6Zcm{qZrvXR;DFP`1Dj>Ale_daCFWf#6;s3tn{or~hMUfU73(R8OyJXF?N0(B)Lv{p{?~p@nupy}5g9`bz=e7OvVAO;H@qA#`lV#jxQP1iK*B%PH<cVIhcumtjC`trd-fWbks-4e*L~u;#bF<G#H%27b<6j{w+8jA<MKqd|(#(toL;B9AVl6iY{LF}%`O9a?rGtSFspQ%T!cg^KY8kJonVKoZs{^;e*l-e1=8iI&jn%YC%^B%N-TZuX(^$@mJm&5$2~3DF9hO~nf^ZWOl2xyQO)&4N+l5?kIMaG8ySm&KGgDI}WLBIE=e<r#dse88V?@c!YvZjc8*1`CBh6BC)4iBEm4d&kO;npYl{D+HQ=?Y(Exb5VOxUcfRCPSBI=WNMPSf_RR8c2gBCT*m<3cmTqZpaSXrzfz0ojc{b(UNn8F#AVnmi`UO565P{gh}|A#*<=JIzY3OCz$)kmV$4?!@TeRMRjOg%mAhLX5WBcITs2n9is3(E&!Lp3@3WM4Fbv;e1@%CBikO5KW6YE1IcFQJWRnIa`cCF7#YQgSwFp|ME)O*Q$mQ;dpSfxv3n-SvV=g>9~&!{>=ILWIi2_XKtShog)SFODNr$;qo^}=qY+y66Jx}l@Tj&LGPxNc}&inyPfHbA<YsDGMcF!>4X+IkVu#!{VeFZT(rHcMi?F{s%hywd{m_|JTeuQMAEg8MrMhI(?+PsbU<VrK;nVx>}E+kcb55HoF4B%nONpU0G15Jfh;5*xZyu8ATWkP@fr5Z_pkZ<N1rYWX8uVXM393&eeZk&1sxHBWFWhG{AcOW<Q8k_&Tsu;Ydo}^8BQHUHS)&SnTs-lbU|rJY#+{PnrOdue<3m&7bFAW_ire)O^ew)x^J7*-<?+BXB5=%n16=|GD5BVe}}K5_V2xtznoW`Ct_AKJC7b*Ffl)rokj&POMWS%5<FXtQcG4$I#KG;G2N8Q$dARp@L+oHg^#()j=sV5<^1`%UFK=3Qr4xRUqvB0fcPjXx2pl9i(0q%#peN7v+7=_ER@~x>y_-D%3oM_y%3!_?2Q%)N$Y#G9w!qSiapD}9UF;WgQz4~4<IzdPGUe|x+W4VNgUZIG4bEE;Mf$qANOOroW)<+AuE<CQ>O)q>Cv?rQshSYCY6=PQ%%!y*uI3Bm&@{V%JPcmUCT0<VLhx!DA*csz~QoCfXQ_=QI_2+pHw94nt{aDJA3d&=~lM?VMJauFQZTY+B@Jj9<B0d8;VNn!oA05y?7{%#snfWHH?XAni>?Gh@=!ZcbX<>wHCV|O2Ei<7}Y?rlJo#IRU;`xm)e!OuIsuew4v9nciY|kyk6Pyz4vZnY%0(<{64O7JH}Ev5VO_yC~m^o^QY*Ntk7snCG?wBali7oDl^M-ViK|F-KUdWz2(P;B`XK1Ha4rrFRtuVB_F)16T10+?QmB96iMusk&?kla$>@elfa9-CHB1?gHdjG0vg7mB8<wb>QlW1G{mARGlXL{Bc(JLA}|<sOQpU_LWOQgtgVi!lf=r?6ZT6KC!#Hxv&G~BhQdf3T+k9>IxwM(hM5-@<=q#lCQ+Rae`RxF*+?Z90TP#VXqpz9krYXqbZxg&_j;!(k|xGFO4^04cI<Jy_c;XCLB9OZp5Z}RXxuw2`j)vTDl*qAIN4k}8FLCF6LID_#tVBMi2yK7b`g;XzGq_xX4jLj)44j{Zm7dt6szN`VDM8gHuFz*q98<Jil)?!P(9tIOeFO{D<7H*kZR%Or-=hDp`IH0z*5ztB^U)dEbI(bW~<qW?+3U42)Q@k6vp^h#OAiCL)U-O`Q__hhrZnElCpfYs7<d#aG>Dumx-YG`8gH^#{}XRyS+I^slCn`3*q=0-~DMAp;^h^pG)~dJ6$-?Ws3iEhC=Gr2+P&?wkC=nWao^sRO24<eV7|nV{Kf_4UdzJi*A)Jc1nz|YR$^~2COU_D@a_K#eCXKu5OrX*2~d~n6+8n%55KV1jWfeou-{MsxmpIDY2_;>He2v(F7H|;2)o}3QI$T8yEIY?&~eB6w=4{B-tFLf17l7hZ1s>a3cM^BsC0a+ZQniq7V$2_T%J~YuP<4B<YX+7X<F--;r~SaaxCQWsH;P+wOjiC|CbA_{!xnRQ;=mlZ)lZAEESUgu~A(_RZir1QOeB6yBRY8n^V`-VGu&=iFV;v;r)mPzXZM2ofMVJom3>kTK_vtFd&N?O^Yl0D%DX_~J|7{goU3aU~WTYwbYnc_y9-#*Fy|vB}NN>%{qr@1j^8iqe^A;$v60@aioQnkCd{$fPO!CW{gaXik?4h{!~VjS(U^PFxiD(4jRAgYiquW4;;VFXNHXGL4^yV_wFW`~CeGI`oWdk3EzhFB3E084Sc|S<J*qQo&+F0|LziG6zI@?QUjEWE`+1OmK{N5yA)ILVuu82wq5}DDl5<K6m%+?hn2!P{nLpGgKjve6U}pLv&^Fv2+%W?pR^r*d`71uWQJJLxk(J&x-B+?BsyY?UFZJ@tF5x&mV7tCP(P42pD4YU<Ao=gJ}Zz-T?+ZoD&|@pk?^LG01B|3M9Y?CB`v>a3>IfgpTp@hCo^jA`9#t<@*n$1tC;nH3;DyyBdWI{8_%}J2|s#=`U-A>0>6NjGbXJ!#uwC5<Zq3B?=Q0zs?{>#-zkDKo~$`M2OH<pjRK22}A()pB@1=0XnXQhi)UXE{}E>)y@#a9*nQMiE+Ms+cy7g+qRdop>toZ%4V~vXmhhu!<i!_8gXtogzqZ8<Lk$Ny|$DgCAqRwA0`$aCLwQa!mF}kyxO8D9OvD1%}$H!+R$uBk_Wta1O9sw#%1i9mz`0>x;Jvq;wCQRreBfl+a`)t*tSi!xlux5CQ+8^itzKU;<73?`B(W{vC25^Lkd|FWND42F}dAcZfa-)J1?p+A%&8n2>PVjW^W~1<91&Ss!FKDnWy0d5D);9FaQ)7kw?Vwa5xx^W?2x3{S?6ll9n3?mjw>uu_>U#c!*;tPy_-I7$6u7Gz0)py%7Mk3y|mu_XAjFR^spOTuQ5bV_r6W_!ahOhQPKU^zx+g*QHC7xp4uSzaLE40yu9sU>Gc6QFDN3K4bC?Lx%a`U(KWI8Aj|M+#LoXRkhf5g+N2r!XS^!V0dcY#4IA*eDykRt2_y2Uo=^<CAlmo{aA08-}o!04%quRVpeeWOk<vm7U8CKhn;f}I!1Zj1A38?@Krt_2K3m(V0bqBIWQdI47S68ZH{(u(jj>0UL?OcoRd`=aQjL6O+@yg<uBf62Jd_<e&GmGyrgUI?4Kgi^Z2lP1e{8#Lb-0zw2uO-#g!HO?-`pC1mvCUzX*^me3vPQS_Dk^1sTtdD_eJ!qGe+nfRb>V^QP8>xKdfUq#&`AAym;-UIv>kv3a@$ylIsmF)lcir@4A;9odh#)iHw$9-oEIp9sr{aya+brCuqeQzKcwgX$;RmMz+pp<%nTZob+KOE&JC$Pcc}j`8|FI6zIwg6nNb%UBET4*rh8zWI@*(EF67X=^-#$%^#G6zYIt^k5-fgD6X56tRamUsGT5C5)HMeYxGz7NJDC<UJ!mBO>M)Ws&huMtSMI=Lr+F$qnzHkA#7?a9deMNIim}X1FOauk(#?vsAFM2DX6fEo>v)L31)N_$J%{b%B%sWRt&bCS$s*z)+x+O*AcjxMpkiExvP$<70Vgdc=Yi^zJ}?zvM`5<bFv}78cm5cf7FSf+a2z#5k&%0{`Y!fxIN!^5_mXwG|0Hx7tThGy^@Q0O6UHQZ$&3(&HB)Lw2gwn+a0LJrsbAvcR&mmE&CRkX7;G+R%Ymnw+TX)rA^+w&VQiLzPu%11tjVnR!KdYw_`jQ&CD1<`zlX-BO1LsYJhu10tsw8zNApn@)){72aTKyJGIvwbL-+GuVJ1f&xc{%_~%cPhv6tT+LUKi1nZ=5Nf99jY}~UgO}A1b|_?CphrkGvRLrdfeQmc<v+1r_45V7WVSvi#<)UB*Gwy*AT2Rd8m^EL3vZ;Ubm&=aaNbSfnwm-8Ltpp|;NShQ)j0*;?FH_#iDZDD0|aBx1wrqqg1ihSaxk`wUK(qcxkK^i*Z(p@KMhKJR55-c^bn#CR!g*SjC4f&lDX%AbH3I&>Bzp;bGuEivANzD4QPXdVjF5UN^g`t+a6?}gHE4w>)(_xj}ruzOEIFoC=60_pIz(XS4Q}t77X)oj{ws{<S{T$l}V6aGX^1$z3Y<zUOAfta3oY8Oxs_fvh^ep)JEu89Xk68RJh*j;oQ);AZP442-+nz4dP~yLSi4;9;!)g#iJk<^dSs0F`0r<N~8<nd#BNa5D}sf$aac92)vdqa%Vi$8wKmBsJ1gBf}*LlopPcMCt>eSD3lw(yRC4}QJ!U%p+>hQqzg6Q5xncLdX1MgW2HmYr<PYxaKbL9fV<(TA&OOJ+pz*DdVA;P1Y$4jXEWhHEu_YeuL}9!9-q+!!zw97aO|H*iB`$j9`%{iX~>CNh|$<G6LjT!bmvblK6>epP`_+TgAh386Xtl`v_-_VG%~wQsI7HIj_<q{R$DFnOtWS$VUO0<$O*>~eu&lt#o$novW;jGF^c@H&JAXXaEG$IHbO%o<$Y=j3f8&YP+F`#Pi7)tZC~@4whalV0Sx9fJ~3ITmLB?#pLBv3du4Rx9L|NcW|rqNUSu)C`c52(Ra-2>*{9V{3lsOltm|$7xxT08v(|~|1gvTA9`UbM*oaJ`m!pUBr6JQ=O+$mBiB>b2QS{I~t6_lEkb13B%=&q*nhx9^BYnGU8mh<!{#M11rdNV^qVblGMG?7!n^ee9X5nERw%9@{J5U!!JVY5-`i%TMUxc=hIYfu<%oa)^*2~VnhwctcaLFvFULBgrNm4l$G$?g$px+18Fji4L04*tUfPPkgf#(T&5Y5}32O)HS7KJ?@&;bZOavD+z;)pF|{t5@(SWR=voBr_mFbTp(FPVgk1ZS#4e6O1JJ~ztE#uGhB!I!L-SYNZ;7R~*8xcFnB-d7gLo2iEwjTd&PKK|g4fn1i4Hn<V^IZ?eRGr&LmTD})Yo#<eH`C$7!^)SNOd!3d&()1x@aludJps_c>T@)J}+dhWfAMzrl533b+lq5Zvg(+ZeFn+6U4q8GovqQmv+l!<qA_(ry_`nsT8QSbJ6;<f{==EMVg6xHLN|~__x3f?v=OASkVopOxb%t^*1ln-`BWrl|>>^r`16|86+NlV#8<Quy$v;6Y5%ZGg!5+zpTW3CgNcZ`3>!Q(cki<X$tpg@pRTpHw_64<9#!-r=4o9IFjq0s1io8Y&$?Z*<HLtx)ZBCW!nMnD&UWVADwHV;kcPKA}wFaruG|j`xtT|&^E70I*EAnTIMeI>C5P3h`s-DiEvKpmvvoTRw_ZXFhZR8zf#3B*ss0b(E_s|Tt9;zrXWDEy}2iVHq^A}=7I!YG=FmIvlEduPnE2r!SA|Uuu4cP5@`-RRHoUaF<r(5e+@JBjENd2xes@kwbja9n~AaEksqH1BEyj+~=Xv=IfUYqu?>eJ*6Y=F4TRAO4__N53ewPX}f3_}{Kz`i0|JHlgDB8B+?HVf<K!h+e+aw4=E;~h+0Y4tdQj_n3h_vdhW>sei#dn6LT;teO!$fEcg^8RGXNaH1p1drNk(BHwjy%Y^N>?{)HrJJDi`sLNpN8~=i-d_su!)m(%0rT#%E8^ak%Ls6FYs3dYQppA6$5E-~!i)!-nRj-fkiFo;uH)EH#rR9ht#LSY<;3hqpQZtNtmlN(Ke0!rNvn^{_+Y}QpW?Fp#riqO!lvcLyU(6Q=Zk5UawL@+#EHuSl?AI69_HaV3QXTyC1eMZ%UroXDKo=waB2W&Y*ChxG9!i)eXB=f!a`A_VT_b|B}12ry<3AwDA@6n7mAx9p_M}14k2XY>4u0|`o|$`^xtZiZkS4=XpJ^zp&>KiAAj#OrNI`CgfUfKN<*V`z$zsXsAe<)ov%h?yr1qBeIO)RQtv6*@m+@yBc@lX_5()Nxc|80EN175F(l`AfXGw2r^>^C+bpYVanjACvn?)pI9y7;RI_g@HTmgyL=f7`#Ot0XDMV&j09qAL5y=75|G}N_RJsM!%pXH0_rfh_PRSs=Os)g6fa$3%qEgR|J}cpN4A9Q8E_Yf>*{_ei&~M~PJW-ccX5@1<eoL#yNb#PS>emYX6cz5c$2D7AYNjdr1Y@@HSOVKTZ5wbjUTF`z&W>C7CP*);@by(AkrXr6#yqKW0FAEOX6i=5F;$q2O~G1+;@y%CM)f?|bmgzdmTZ;Y%?`cFitdT~25j0*W714&eTdm+TgWcNkN=jnHsni=(AW8?7|wr(Nz%oJ&pwMpgTQKmbn1bTgaRg%$2xb?5!sCkl8gr$bU=MxSl(S#X|OXs?Iq7Cs4(laPG|ZC^=oBp$$>KM8B2`cV)L0-8gFTk9sb)(#HHeC?32ijNrr*QpRy9_WbS1Th1OGQdfr>`Qm#1We~CazFGa=f+FYe6)x4KSCl#bwt>f?Iif*m>(Z>&t%wlQY#8hCb%zVX@!Cf@a0sqQ^wAG?+DyKYe+$Zuje6;)L={G$nVu66mjG=*9?Mn!vcn`?Il;0_>Yh#CM)0z#GGa^Hu9=>?_!*k$8Ck|wMc-FQi=&+Sh(%nZjZ!<7wLvC$v`yx~$u$7b>u>cuAK8R36_@ai<EXJJ^ktn9DK?f5Xn-l;Rp5c}Sr|^x!YjEoQRLKNXNXFg5%X~B3uBG+RuHcnP7+3QmaM`4;cc*?G4Ro*)q(v)g>FcR9ayj6U;C^*Pfy{H~n!u0z$+LDhQUPy`9yL(T-Ysf0GC{Ym1${eJqH7P%0WRi}0jj7J=0}jp>#2u+((k`B<qf}yNv@6PH$L1LK&p14zJq&7wV4#q-1>yxsL0hsP5FrO0nhOYiEE3P=;WJ9R~mr2kV(1p!qw1S7D@?rKPsi%JLSCI-r|f(-BwpQ_VpQlsD@|$Ut2h|1bQOETY48<9az3amQwq;9QNSSUXx5rb5)wZa3nT%Ja|l?di+!A-D5Q6e5@bc@wP1|o?QXq!FyxbRkVcf07I<0IOO^-1;%_|nJ8;gG&F<T4R7#$ROlPTCWccD(wv2B+cR2bjh7J_4niePk}^l#8h$|PtgbG2x>1!=zhySL$ud$LW01p~qRPXUpR7`R8I;%EF5m1pG=F^#Iqj8C3+Pm>{-^&%N%--B-%>N~&DMinfh#fGMFVE!iibVe#*;IO(~5d-a$xl-f=m2SLIuwtnBbm^LmP)X8+gD#WJsrE`ub&L3i$R>L>#}f`P-0Pw<UXU+r*#%pjeRX-R&PDbxHJ!5NZZ0s#SoiaU#Yif$)#qFozG@JZVOv2~_Yu%;V&E&)zX!qT_e$B1kb4uomLZge|q14Y*`ho&16U@Y!5S-BMp2HcynF65Uho@M=S(t_X*qXwc8Jh_W@I(s)?V<wyAJwNT8NQaQk3b1`i3l}`KoA`{`kN+~3t^N_%kUjy`OZa7L!VO1%PN2R|=kG*)TnG~Y-^qx!ECB{bm5K`bd@O28DhcnV8UNE42LfpH$NDeYpfmvMIFyq9o{P+0dBtt3Jg(BKy8FX10O=E*YfBBC%l!4h<zA)m<AOq#lPLxWG-83VS{?h~V(S}V1mWI3!5ulIro$Mg8t8eBGIeTMHK8UF6!<~Iezwq`iN%CV<0F+Y^2cnhx)i*;s$lkd|q;v-TZ`R@q))kNe8s4wlX78CsidvdRAf<0{e~;nCOTmzZfT^uo-$LS|SN><fhltI-wKRBqfv|oRfz-IjkRPFx6yCrim?kRiZzZNx8_k0dUK9VXi#5HZR53QH4bZ;Q{vJPb%*)O5()MXi&$VG_A_M+kK+v%*+CWt#iRd(bD$s+|9)OkaSHcWIY-xP3pVQ9xDv70=TK>hOMBgwhpgIglUwJxf|2WDyPf+*LPQ{14EFoGI#jsCjRd1U_EWHpwzmVp@SHya(F1dquigg|=ML1$5MCzSDtGh~_f<`L;&P5Qwv8&5357rlw5g;nc=JIH4hett#qZA=l)>DT**S}`8G)9d9Rm$qyQ(X(qm(<ZgtKIckb~E15O8@|m!wY~XQ2QHlQFE-~q@p#cPK9?piqgS)&m$}xgms$wUC4v%!TCX)iVsQ?Vgalt>j;tXpE=s?l{HQRB#AP*I91HBa|hGXp+fM4W)Ozb8c09o7+e+I2dOJoX#y*c+;_Q~L!qD?XUoL47=>xBqT2b0!N}wv;Uh~%gq7uiP&?3yM0ujV^0;yo1F*Ow)zWlUViP9CowM=9nE!a3G>%z=@UMaWED@N}aQ9;urcIUvm8jA!%b+C6Bt(_)`W>UE5mfO9D}NT31{7-?J!T7$w0&aZuBKgx98KWzT0oZaD<4emprNgHF}3vb_HzW&$5vSOp>Tq1)Jv0iRLTu9;eFATSrZA+qI%M<^I1gU@LyNUI6Fw^388uOMT2LvTKq0Idn;g!sWO$R9wFDJ1#r9vkC?r?l4a=)bvB%joA-&{n%o(0q{$yXrPj7cfI=AtNEL2gX7#Grml&M|TX%zoPY2A==imZX#iT$Q-xFCzd~Sw45n-#aR$6R-p@}qRVFWe8@;LB!{rN1ayn=J3l^ERBrMDbPb*)!#%y{yD^3B53)c=S9B$Uifmajk=#o4^M{Y=0-!bjm7{~N4&ux5z40a4H9yC3!PP2ecQ2oYu)klT|fm|46EQq4ZI+h_40U5s`djd8<#hc(RD(FyXH=O*(^4I>Cw2ULWf>v7YHnE6P!5Iw8*Z$vO#IkH3EE?SZA@!=$)M3gzmeqSl2rT5hvj{lJO4oxfQoh-%ki00$jy$;f3@raF?51+)|pgtHN5HNLHcQ4;3hIHc`TFqbjD54~NxeoBb7=fW&yzABiZXulpaRb$5xa#fr?Ydf4i=(2h%p~?PbqFVfGl(<880S~#Z?-a7XYC*cu!_wk{`4S@&K>|pw?(Tl(DF%B>T1$u(L3;tNsYgju_D-q>?y{XGm;a=`&vd(j|?oS>e9-_XsZb#F9gs1A6*1RAAeXJ&HQ8=Yt_gq9@>1_3E7({4whwW)RUklpw=%R!X(`5G>14{C;&p-YfmM+ZCpOUL!`lF-z>rjz~_7U*=@c|SjdCl@{vqZ<=!-k>W^uu0sJb``8xekybRlFO-cw9A0V@VGrTkBS>(9G&UTdrB@pJ>pv1+i8@#H&brgeDXIUdhpu=;_*~q5yt`3Xy>F3pB1MVYr(Y6h!H?udJ8q2<QeH%PyCDnmYUZmqR^Hrspd1zZja^#j+V;TVOoXV?&;(w-=HI@G%BGhexi`OHv_}J6r-hrJc*8qBQ40)4;cdlMSn!@#XO1-miw9KXbXmUC*7d)i;wTz({62e1PV}usXoY$v;YIe=>d7;kc7YrAg`LOH5dU4zZ;k)h2`Oujq&xZ&Y7u=?0YpV0%1yU}3xO$(TJ}moY`r%CNqgOA4v|D__pwHL-3;{8o)~$g!e_+-w9m6BiWxYmt4<RL6hrvtr=wg?t2Sow^%rdP(k)S$&9u11DXB-qe_B{xtB)jTEP>7ami3czkSl7ctC{981aG*r8*ifjN?l0Xsc^9Ha@v@*sabJ%I<@rYdFY4D~K!X}ZH$Rkz&r74oz0xSQBNQlNBQyqztLBflgk>3Go>V)eT`nn{Q{GW@^LTxNqC=fRJvq;N;t?&zFJk5lN4#K2*=O|a>)Eu(0tlhF`J+Lxwk>S)i4N!mV@+u9P^2_2WO^$4;n<BIPQ%d=?HohVrh+|&%24DVyfYy@4@Pc^**XH{`4@(tNtE)Pent7e9>8IDU{?^Nf%9B2JCNSNQmUtBTk9CSG0lT@CoE5<TZ7(w5-MOkGo<i?@<ixLDHMwhkM2PqG0<%3<o7=~MRMpkBjn?WHCkMrWo(<5iQ-0^xa2C@$L9LYJ%JQRR#y3RoE%l5=PHAtwjk@tDE?eioaATY#gEdJ1s)C{cw!Pjc|Gr{%Mri4eT&npghRS>$p{0vb5@D*{QhU9QwXAkXxur9UEf7jB_*iKD|;kscm;KQwOA47gy?7RUsh757Cf;^yNfF_%U1K+91bya`U$zdw>?{-lYlI;FbDN+y>t>=`Eww%n~`iGKjkG!*=R(|N78wJMqn&%oFw*;hETsZ=AT5$0EqI+Cq=i6IyA^kROI#uuS~A@nfyRyV@e8GsC7NRJeL(4wMdAIJ0rfBAIClp$iwAC=W^qe?7M7#R(uJj$^%mUN<%~+(FBuLU~f)he;>9LEO7PbT(V2fmrI8pqo?EdfxXX=m=4IX;;ckHR;0@6BAq?#Qxg2ilsEr5%Dx!(*$#rFjd2ODB#?R=xMPM?j168dp7>LvVIE|U_#?)ag51O&bUHOLV?dR-4eo;{DUF7nrbHX8Cmz>|+N5DBE9oV=gv%|UbpC6gr)VV=iZ~<p0F#o0OjLQFe4=iK5$-i>3VUauOr|y23e$(xko#aqa5pw1D@s>|jio#8VokBQ$JSdx?s!w0W%}R>NQo{TcNZ-cTiBDjoIJ@#NXAW+(V)Mwa9;><3qOu+b9I0%ZP4=ho$OA=WCSPolOch?v_nPRY)92)Tx*Uz$`2&gd!m;XE5yy{w^2csdA6t#t2ku=q;yo%<^?TW8Sv#0{jxMs;4-c>9M{K`nA+a*S^VJtb+o!IcU3&BR#r7MJIlKvse#I%RvF*3^;fIIik=LX=v?rphw;_xRLw91SPPPfTCsRn3YX|fsm{^a7CWKSU%lXc@fsy{c)4Y7AoL<Sa&g}q$TY0PIx@p@l5zl#@RG2TO^6Ky_FN2@aj;Mu1o#KFJUqj>Hl`L_4Y!SxA_X&HY|MgoHp%;fdRk<NSf82Qf9$M;7#i=#(27M#3yG+3N2m4WL@q56BBh~TjQ(Jd6rDl2BzX8(A?fGLv|JTRos~TkUL{B=*(LYT(wsoy?jHGML`+|o1t;ZA68>|Wi%|tfJAtVg)b73YVo!EI0fufCejZui(~4vBAPQJlbOW*MUz{BT6s^q*@1!tFMO@RfLoy1}#?m^@pR`R#XjzS618lEQwN&_8QOCgKJ$$#;ifdZ^@$dg|yecja^#SGhs5AF*>Zd-v#h@{dcD!9-TMfcCQt>CeAE@U{YgM#c;?#~(uAUZ?I2#4&rSa9YxpjpnYS5bea8TggM&!PEDvf{vgv=lyqST=}L!)fNrR;0-{GkX_4cE=fb}d{b-kgGag>qz!;cGU&b1qNdlS3CUf|5{kJc16P)0@afwWQIASGa(Z9XoO-xzcdDl#|Qi#x3DcAyp>ux1Tal?e9&=D|&_*sGA&O#sKt{3&7bCNC^zs9-6wZ25^hfNL-3M8YNSWaAw@>Rb-P~yuj}pvvaW3DigZXrw6G*JwnyP53nDK(0D44HY{OqGbZH4Xp>IY>*DfV6KR#L%9VwX`K3Co_PIrxZ;A0hAp&ahNYpXMV{R?32@E=ay_xf^18P)-ydevbI@eHX3Ro#+EVFE0u7w7Ud`AHNS%sm2RNx#bD;SDRbx9T&JShCSUB_jss>9_&V3!~&jp_ty>lentE%4i5d_f<+1|it+5YZ0TT;H;Zz4_+STURgHgFIH@p;(4q8AMc0Mic^cagZajSnem$sDx$pKu(By<$b&q-drP};n{%>9}iDXefl>UBA|8&$89;Qz?0jW_l^OAVh=AVCSI2P>rjagw`QWW#c!rT0r0!bB%AxL%=Q*QevH(2E1;}D<dP9Mu4u~*cVcd+w}xpechE%HPWlI8!jmbK7QAFjnRy$k8$S2b0<mQ_i2zT?u3dEOsNZ27_dcnbzB1zR?K#OHw*hOaN~2tGMu4mY*!VkjhlV1Q?Q|T(?Iby%Y@Bj>iNewJ-hzcjW7DGk;MyE+-+I4QfMj5Z7vEYbt7p%GV5v>W-!R&PiHN&GTLG4`BYaJTW$>bUp<sF)oM%1y(89V<KuNt{jL~Sj{Lvp2)-mM$2<+r%G<fa-sF;L{50)5e-vTlr=H{jqw9B1dtlD#xOp%;s)+1|#0jlwET*N>djGcusdqGNpJbv7Y84;dAi~@5n%bYU`Lo`+htZU#u5>j?ccCJbgLV|9`9WUZVLQK)Fh4zZF@wx8WM3w)Q>8FoArhRHZTrfEFqzMX=`3~$0F9iB=oTC8*QrfzmLH6)5-@3aM(GAn{jT0&7*?Tl09F&JjwLC$}MHVa;`(kMRSE-jA&B80I7UlrZ*r7(0Wa?#`6|n{|;Zf`Lk7Y4lm&smG(!>AYIP=ksQMyVH6odn|r-k`y(*A)Vd+pTcia~MP!P0XNavdfOzG!f8rx3h`kDjcR>2^bS2MhNFlGLe+3DWket%&ob5Q3?qa^V7+QH~n#835>xCWJ!pCf?Jnre_q~#tKMy_52?#E7nn=euYhA#~0G@eT*5!#v5QKl}}i=SBvrTb=JAnWNk1%t>|j)PN=c_1bwM0Mjp3nfPB=7bBK50uMG7k`uLV}nWp1NX%Vr&$pC=U2P`OX5d@ORfJ9GbbTSW6lP#VU#>9kzh|!g9pMfB2Ij3}1{9LoJ!H2SLBYAv78ysaSK>}8c1X1yG7!ri?_5$9$pcBP<-g+Jp?888wKL`o;T+$FWjl?Pkj9IVr?q(b#)z&aem_MXctzSAKWiWt=xAz=Y)<5J|>ns;oa~0@kYIo-L)7(}?Kt~PyV@>}VT*}$InogA~Q~Gdi-g=#_E)aoB5g!EAOGQYt=RC#=k8~{Qzu5?(yJ6>XP;1L>%-g)IO3VwpX=g0DhpTHLeZy?jLawDa{Ff&Kp~K2xh?6KTrGRbl2681b#jc1&d<_2=$tov!+8lhXHf_5<kYr0|_P4Bh5TT_*?jskc+j)IJN+X8#a{Tk<vlxyM-Q^1@%#U?yreoS8|JC__XeY<Bjipi@*}=R2&Z%>@s6pYVu|#A%HQcuFlRc~-1(;LH87!MQ<Trm9XF>tEay=Be>O=rlBY(E3i_9fJsVe~{;$m-q7fE5%X4=Euu>&1eSGY04ICz%AxEHC12%|Cp;aYA<x!KNgSjJqhk=ZK3Yp3z$kP5CU39AHKLHf^>yv4z`6|(mxDad}6cC*LiRLOY6#D~f}p~p$Bedo5#b~{DLDmdytciHULw@AdCW~ReuO;&uB@%>z1_Mra-W9!vAR4toM;JZ#Q#8pU3`$A-G-Gs{_Alxq*(%$->Hnw`ROd4%cC^Se~2|?t#&7i|1>qs^U{^jjF^8l~>!1~ctwNxCfR}M0K)7Fpi_$#lwOwc?c3C!@X(O~%&ng4vqg(uagx5KWD8OG^wc8b6IM4uBV!}9h?529VNh|%p+Mv5eXsWMaJJc8)#nzep@APk7F_TkQzK!mbOMM(EVI%Iu6`HA*{JGeXTVU5!p7*dd|)h1<c8=HbLxMQsd5ivwCMe7?@8*YLSOME2Ibd)aZFMURd>3P7QW1isvA!gt=13LV2Fog}07doFc4*a9Ro=p*ExgX0Z)KTS}g}%V{3x-TuZXSIV{yfjVE0m~fW8c=*wAiq(ISNe6OK`2G2(X5cXq1zHgkmZ`Fpfjm`%8VGmA=SzN_dB075E9tytlKT(j1CNs!KmhJNlO3@Xj0L7($OA5W|YJzQDxMqmRoa3;&%ht&3C?zzgTf1doMeQUzraV%I+-Vx^}e#O6VMR26}D^S$iUQUS09U`BgomKBxp9ZUkR0X~ki;e_wW29)b(VkKZw1|4TP_`I>W)><QwLj13>qw~7PqHnKCA?dA@zTh6Rp5ib9Q^rYZx!xX%SjG$aTJ9N9EMyyx7g{(d+@1b;z}!34#YNc$yOGC90vzd91OBW5bGzjl2C7_!17&K!Op>Jqk6C)eq-m_B49cjoJ5B-zpiznM=rB&W;pN!-(=8+{Yirda(P$yO{KBz1HpNIbd9m%q2j>}skH`cSmPf)G>7UDvR73cA_-b2wPg*=@VKja_93L#gdTD7UzOD$nCqKmgusi&H;O?|Xi}Ap|y8Rt=i#`u)3S$A^zdRXfur`4mod?IsrbA0Qz;owXX8`(j1CW>^h9WIyxzO;<D-zk)-4upk(rUY=)S~xG<72mldLnQ~#kJtJegXq_C;l#`SaR-bgjfB*Xyu$t7&8>x8t@`wS8T~BF8I{JIlmAeeXN|Unt4&}Nm@tv-czE;Ve>@i*Vu;2yg!0tk&Pp$SBU0){;eIpgV0Zaj;d-Y+x@)F-#b&2BZ(@y{R5ueBF_%F@{LY`^tXK}aMYRQbF}u2NMhKmy?V-LW=T0d_Hz1#yZlnFz4CytI&<yLToc1xEAGxiC1vDeErd1TW|&7YC^FV-;BPAPhQ&I<B&d=Bx#&PozZP+E=c+~NtMeid2(Wv%mxUKj?hU&_VYn+wFJqDs)#<XH7HJ`etIb<UDI6Gy?&FRx-V4Dm(^oPKP*N9n55Hh7+&}6LP7yUQ>~<cTOM)}-NCtk#qB|t{gECvZVwJrGSq_`_3(h%;OK&or+D5t<jik7daz)OQTL6m|kcjC(Q%cuFy6kc-rKbcy_*T9*-Laf?!oea2qLun*(`s2R4Ig?PD)g*eYJpd<fs2+#T(J~$0mGNv@|x?$YZd(i%c62+&U6n?nZzGl#=1THUeWS3*~WA-c<BkFtmPW$^!ERq1jvXNlR*#hGhBROJWv@wIQoHJ#>d-XBaw*c5I_l1($JNvtZGSM``sOEIs<M7=HF(-3$;!syxEo}?ze*TVr}m>QJg`{;?W~MOxuS;iAlO0ENX&j398}b?Ru#gQ+U=LQ?2zW<73`_Y`O?w{dmWWFlb#p3hSbT;?oNOJQ*Ali$@~dRiD5U=QT$4uYX4b1qY-Pv3NS6O{Ck4TH*ouDK`NoMcfdGVCj6LdB1kuVtSPacj_<Mb+CrPWT;v)+LTPU!d{8N$j>F&8iS=BO6WqiCFOf`DBA8!*EUvEWzw-!%kCdLd1fPlR0Hg?`<1I{RbQXwn1s0<Onn^>e^bsjM`g{=xn7dGeZ8?^>*NWTUtOT|#evp}<T!X032uO*Kjgzpj1U|zZbthbOWw@t1E|J{ED`zyOK(S#Ga|`t$ON3Z0XLff{z82)GbZr<tRD?vkW#$6g3*sm$g1#8>MlQj{9dzxRRI)}4&-K$fzvq=nFrKLtRDL*ZJ_~pQeDKX#Zwu<Uhbzx3-GKhZ%kYym55lQMgO2~lD{NGnDo{lpUxy_{y6=dAYjO`cnXdc&_zg~17UGEHH{H8O=G$|Zk4{99wD)dWEp1h5)0V}f7p{aZJ>msZ6*M)Ec`!%%<{qLh?yzd$@K2fz07mi;SEwT!>mRxm4}xwjszgCP#ZGOsZtgnL8yDPFNPWcAobPr(tu9`y+vmCZ1D>B$ymn2=U0&0nq4{r+YBX?|E%Cz66Ltx5C6^3kxFac#~wv#c^gK?&r)1NeAt;8DBI%S;#Vsy<p`^2PW(z)E4~}!zf;@8>O3F#RuuW<;76Gx-=B3o;$7Csb3cjvFwib^aKb`F*_PsG%7<WB2@+24w`?MH)0#BiP0C6vkhmNiTXzO%Nb7(Hl?L!L0HauU;tb1(3&fTF@w;v^Yc9jaBmkQwS$Y@#a#~zOrfZZ>f`hE%x?X@Qz58e8z*2AsoGeIW!{ehn%IcA~VCCe4CbXcB!^tF8;U40jS%#McGf=^RE3>|dh}6)o`XDv+Xu$!H@BzGV=`QJ1e&JhEmV#+o6JC??4fQXkIK@~K5Z}iy?MTQQ^pYrM!sw-k1YWd~$evOEQY4XW&Y>h7r@@iP?o)#!tG=WX_oa-G5s+1JYMeOd2ocu)LTb|=Sy{u_e2C$cqJl<??YN-AqJHmaf!p3sZB*Y{_Owa>Kx>pr<g?{iRNY@d!ndcwrJ|04!rpw&M_qEH4&Du(YtIJ*z#0<+3xLViJ5-|NC`m}9In<Nynd?rhGrQOrOTF!kCjE#UEuR0BHN)FXg^HDyz&<$XM(MaF=nJO7V;yvr&Awxd5WQ88^B@^I38(zeSt?&xif<%pGle2~z{1j02O?h7*ad{95y^dr;@j`kc$bTLZuf~Hb}O}|3!hM@XK^5T8%^xzBrIxDB)^`OkziZ{b{G08-H)f(^Be{f<yO%8uw05~Or@BQuUm%VYx5FqbDozOY0(3nhC1R#>w|xr_IIFSjhq=fU>|}!8U~4FhG9sZx@%{wk{SS9Y=~(S4S59$zKAb78gYdHphksZNYm{zq1uB82fB8^9}rbVTAXZ>1)cE^RDdcMXg=ttTw~&Xz6fT(J3jg!0I`!tcZpY7QmTIw&R#IhJmE;C8eTb#z#$9!lqi;D%0jGa7RG(!<X+~-l)@fv2p@iU#f1B*E0{VU+wo#%I{L}}i#!&0@_k%j+IPC9Y!=WRyxVbIc#syh6@427K6e_*Jh~nVq!A4Px2d#dwvdR*j=*=Z&=V^|&e5TiL2S%2=havcSh0Lvr_%bCu44;!Ge^=OsC%EnO4^;HiXDie>Ah<^M3;tc0?A_XABxl9*lkt*Ag@j6^?pjzDVZcGgLJKN10qu>^uace8_>ameXmv5Lp8rCIqfz4Y$kGvODohGSu*gR?wPYkZM8YuUaxBCrgq@Iw1A=c4WpA|`2_`~m#`POAtP0})~^CvlC|CHk1QWS9xmvx!kOV<n;Yajqs>VQcD5-0KJU`aO}<4(u&u|J<_j%JI=SLgrtkJXO<!i7UN^vGMu*%7m8KyI+|uLCI6-W0gT=iSk=|O`Sd2zl8}#!h?#u+j*8z72cb`gvAw<Xj{nJ$d<?RC$&8Hjp1c-7r<vD*6A%mzF>B#6n!DHOkRMU54hco<Ii#lMIO9JQv$jMMg2oo|jlMO^<`RsR)Ni(&z!K)uOeQWe1i<)d?2paDR9VV^7PUbHBkW{)vl_f$q7<YVa=6*&i#JD*$>WgR+rGd2g%rt6$I`zO<0RST#F9kF=zV1>)FL4zbk%+q=Qtj&2g21*CmpZhwH!~R^`^>s*EapG8^etX<ob(UrkZ@<8dtb*FQ^GxY>E4hWLxu}FI4Bww7NzR-Xbgdhphm17|HV!s<hHJu^epVBsk^)#DBE+tVl0e2yU2;8#ZWP`BQ<JFQqzRSR?vqUB)(r-*DSC4TDZcBJuinkL%<!Va&--$STGWWve1+?2{S+5*9D#YqX-xmYxAlrX0n4hfdJ?=Lp-pF3k?uA#%_oWF3P(tJS4lz&QpArZ^iGWkvx6v+8<MHE}UkVjpLzloA+c}dd8Z4oykr%cIL5|kw;=eVU|Ex<weMrzs5b<J|b6ScR<RTOID*D*)E;scNlP2U(<iCL6}uxGr?K{>E=djLoq~vot^o34(n!Zm^Z$nhsR3Y|E9Lt2Nixu4l=BMp$f3%<{??dAC%ljF|>VWQ%S6wLQLAcxm%Elu=bph2g8BiA1gFW3e7e96G&I#2TI%|qTec5%`e4x%I=?2LBg+OeXffLV=)Tw2ET+GtDu%Wulf8$6Hbk@$Bb@DzLY6Y$c0=0ydx%YJ{!D<W}@8Fm@R=yND5fr&KQvQNzXne9jssFHgy4-foPgOybZhXWw+#lf?^`l?IDt!PEL`X6Y`Pv3wpCmCKj2@tpd!~@k-~YecwDa3GT(A80`HV7&x84TdyEpcMakf3t@`YTW1pKtL43?ePh`sQKFHNC$B4YtSruyZ>W-GVuEiN<eO@|+EeyVmNLG;@8RB9GX8&DUZL(E%$rG(ITNb~@u*cWfTeIvjPZH6xE}@C-W=vEizK>yB{*p<i5*DTSbj4hX??g~Cw-z}(nRal+D7H*%h^X0f>}Rgv!io4v=FmkH+eq@imAoCNE0pm+84JIciM_N*A+CuW7<|JJfYQKrkGEg+<6FX66n?{08Dq5p*+pAd*4MSsd2phupHRrK-l7$m;PNn@k@F3Emw;9U1g6)?`kETY&!^_kTjVtQ_uotthG_NXAo6j<~_%;qID?$3zi$P6Z6#<s#frt`cO_-jQ-o<FlfzoQvEp)v*-6z1X<E^mjrv>Y9GI7@q1r$Mgppz;f?`IZyzl8lgcr!xNbx8X<e1Yu8ge+H=>1qSOmO}IGdE|)_KC{dTE<JdI|MWgknvdEW+4;I6rW-(y5T^gA;lny54cfKmWsJhuI0{wML`5;mPYQ-6~q;4X2B#ah)uMagg{4HYg;tyn-gpm02}f52J}CY#EL{xse<bHNV{H(VPz%t=<`Gp=+QH;*uDvr>df|6|kXKhE1~ln-2Y)q1T-x@OU}}>KUl_^J2&OxctLP5+boqN5gUUAqC9sMW&820D1B?w82ago2GHQz406tn9a*Ppa!;_6v{?1GsfKtk@`ISZ2pn`ARr9&i2)s;OhLODw~k73m)kQ=ZrKF6K0tay|293YZ#0{U+5!_u%0}*?w5yb>lwJ758{GMKVXWc}UWSJmj3_SB_vzo746(}X#?+==k8JgEFDTlCJkji^*I&4vrVhfz960F<`y%S$P9n=;Ub?}gNui=MZofA=2F5&~Z1i|4UM6`evv5*Xd`Th7SAN37{&8@pdfvoP1`H7?-)f5CH3*NBm7IzsCkRLK-JbL&Um?yQ0%urLcJQ%)JqIj6i@IvD@=>%nDBgrip*(viv;0^#!K(m<EVgoGff(*3T@x!>dM#5MF!nZO+D*YVi9x_806uQ%*xa-!<d=u>Z`1-y6^Y3k*n;5JI>Z&IaCYMrAyp#5H1Peob}PfjdlWRY-Ne<?rK^c1?2pake?-2kLEc+20Hnf*q#z}@OO{Clavr#)xuaU(_W73B1}*m~NX4>;$8X#ASvK|t=$Z+A!aZP6*X~XY73-HFV}*S=2PVVA)|2Y5I_z8t_QUUK&zq>g9*j6D@eSC`j6aw$r0CeSVz*GL0p;a|?WhweQ|5odQqLtU3zN1AbE3}HCdd=}M?9M~n@{5*9Y#HNPaE5U&SU7PQ7R_;`sp_LNg2N494Xs%UI$*ba+923z*X%Qt7FSVi3F%f_z8_{m9zD(Zflk0$^rBC?owGU;_znQtXcP9$waZIu{4u~`hol?EN%NA`h@Fd=I&W3Mv6qVIn7?8KhD-3pJ>?pbGTlez!Q~xmfN4mnlvgFCIy1RAVsT%b*F8R`keP^jMq~|GH~J`3X-n9XbGazli{(^>8*>&0MBSMkcv}w((<!Ir5=)!Ei)aw=Tdva1G;LCF5Ks;pX-X=^vTSZ_R{8Rn|IW9Jd#2b#DmfW&voe*PC@!L9*VEecs!W!Ai8&IP0}+BY}^M|bH%~0gwhkpJ8Irq*L_Q<L7Tesc|jN&X572j;XEQ*GIdc(%>Mx+lAU<5%m6%)aoXayt#wysEcyCT2rzLI+0N~V9d)N5@KLDG#@%WO68zeeaF5Z%Sdz|A$>5^TM#;qZ2<1Fh%5cINL!v85d3N;pP}HMmucj#AZZt9ti0PHr>h)voFHyM=?90^#ndG^zn50)nAUE?U*@pL*?+$1}=<&>ORn>?xSUEWISt^8Nkh%?4lnYG2jX(xzab>nvp`y!PYsYQ88n&Nw^x8nVugUI#N-&bA#B4r&C)A`9`dbJvVJezKd2s|>7aJ3)uGt?O#D6lr5X_q1FdLB)Aawdr^DS@<wo(+rR1=}mDQSRSHn(Pj9IzcaoG&TIlwsBSX^QAJO~*e=2x<-6iWVxJ&$}5We*A1R_qj=;UG+Y`4af^4WQj;dn$~R|GYGjTx(43;oGMhy{)Hqt(*1{-7A?`lC9NeaKrXe+#1kbmSSpbQbICL&EMeN1_SG8PN{vWxtQnE4W_5m`d^l6HC*0-lYfzk%!=g<&-;u(!@HC?)llD@yCa!b}>Dj0iKY7PB!V~AP$*;yU(VPO4%@-v8#>bmMHedJdj&i%w27B}_r7}vkMsi<GzdRRbBBf@H8$kgTM%~XQaY69uBR=H}xI`Jwp^fF(r>*7K!_t+Ruh4mR_<9|LlYUi*pRVvXQDCy+No~6L`M8cmpDq|m>8N4@e4H$DNv8F2cxos@FY51V^K3&qDL*eQKYdEPDustdW%eeJSM2%S3bkj9Ta9i;f^kKK{1(2StqoP_Nc6YmC*{-klae*vcVX{*()fW1X*#Ts56;|VllY7TA?d+uj}9Tbs&uE=D*O^<;ZF^tv$Mk;eYO}71SK)?Pjj`|nlTFnE@Ax4fy#e!8@uf}V8TeFDV>YW3vTr#j_x2bx%IdB#p;;28!f;i_<4)axn6ocn$wA{leLjVJDTlp3fp$$tPu|^GPmy01xzIqF2N^G6xEQ_?%%1jMH9DIh>{)xHM?wwSnFh|1#&g5ji-wE6^{7Z3OmH95H5t>8VPG8y=!xxa8f;`3ks`92QsQTNkGzj#88-4U0;30h_YPMd>c?W-KR@(w(Bt+?$Te6gn$U7S^`tHI#(TX5k-b)LEM{YK;FPAvw~580N!7G0>Sh!K+3#c_7bG0-HZ!&tB_~LDH5+Sk9E1cw|Pe%ycYS)3tFPyg%_groh~;IUh!q)|EaWW-6m@{!6Y>A9M@09kI9zCt$(y+3B!*iveWv85Ktw~u0?DmSd5!<NHF#3yv*1jViWOOWS_Ul#co+6u9~CaGPdcWeXI;h%g(eO2Kt?g`LJQ-_`wuFAcvyC5?R6lDD>5C{VA=2HI_!xul9Th%X90cOs!ybdD=i}%+ptPQmb~RzSc4jVi5em;ohU?=+n15fjY)Vq7dFWE&3fmD-E~N-oM{uKtv)$Vq+q8s>}xeJ%ukGK5g87ahM4}jgX`VODN7Zb$8%Y+9#|^J<i)Yg}41k9%n%WW*(jK;5RW#IR1r3YQUXUf-tC^v2Tmw)hE&nt&@+jJ0qNl^YA`-3r!|xWNt~1gO5DKFxrO<WbcvO6(A`1@(pZ?aqxV70a-<UR0;2=om6xn<pl+o^iG1nPuuq8%8oYi@v4N{piYh56r0g7!$8T3pj}5B_LD6CV-vOel6k?WI+q;<#HZ@cfH~d+j-8Dcf?`BbkCyK52q-ELM-|6$0=&7r5n2Gm4;T>?{w{=AfUB(n``#rY)=-qGBMYIFKx&#nijmmX_k&ZydJS5+s$fnHp)1MIxA(ars<4vW>5*K>R#CFh=l|>xhqS1_|J^!b%Nf<g`XBYGrK~8$Zp@oY0;*Ck?zPcS1!vc)chQ%)A%_-xd8O5~?!Nv4HkwxG0c3iR;c!?1fScd!-#botk_BLLzDto$tAY?IZE~Uw^eCgf;iC+uHFE@G{+}6F8I@b!$hKZ_t;z<%sN*Q)uYSEWJVo`bW6kRXUm#KRB;ZlrV3vYmEI|BD{yn<u>hv-5_Rb3R<_|&KS=vLMPeOp<q#mUfTM&^745v(ad#$crJ3Is#*fo3I?PGE(+(4<_7j+?H-Pf=HCgB}~;6<DK>c&yh!U4!FTqKU60~jCucZ8@CTD=@Y!<_I(jJ%s~NI5&`K5R-uy85eOPt@u`vlFU})8m?^fhKvKFWY#jE2`r%@mOUX3q>UOhmZEpuhWvSSx_$k_R1Yk0YgW$Bur_wD@zi5A+q?zTcHL)3!}(SijlIJFa@Qt5oR7WdZN6kQY#h!h}o0!TI(FF2;CV%%sVqiQN?FckkeYfhbd%I?>->&n9$gkS-Ie|Nrf4qr+3j^F+qUxlSc0A$>%7k0Tl#ufTMDxOg@y39P*oX$`d?;dO^@UnIt$b!A>YiJQr%wA2h>n9#y-C#u`2e5~@X@LPmnl{i<WL8HF5xF}fWIIs6$X+PFr`Ec8vaQD9m)+AG<Y-?C~tdUu|jlvIfUP86>(NC^VSk^@uW0FQ`;W6FuT9t^*`MV^?_SMWUCNOI>cEv4-zE|`fd5dPv<u5}fb2RH>;V}45AG)eF^Mi7JP8V*T@YeW>E3wsveEXL7mnSlAIWDkNg<wNwp-K(l14+QWATIOS7{X6{9sP_STxx}IRSm3E7R5U1N*l7SAP6Ciok}0#x_q0y!ny~Nm2#pul9xV5toV;;O{v4_3vYi%Htxq<0?b&F_KZau+seeD$Y60e4w<6lOK{&&kf*zq_thdp*9A6Y(tsv$?tkWQQo&!*Z1vt_4|3!|7nN129G&jj&+OSL;`iGnC2{QC;JwKr0<LC{OI*E3_&~#5mj4oX?(-&$+IV8RV<T08&LOq&PXl>oWNkoDm6?HLS#&C=S3NX?>f3`s%z9(cAhx%P^Rax|9zfbuaz2LtpR8=o{s{u;;{ckW3LUE!Do~e;<uZW})(<~JBvc$X%v6X%kK%46522e$=#!0#AR_2EP9bZl>UL057jzViB!&;9$Guv?!uzu#I0Jcx~H~Z4uYHOe^IZ}cYzAqAM_{oDG0q7Fbow~PIhcIiZZaviq?%frxUr_1WwicPr_t%GoiKP^<2rxlN0~=!>MbCP-9vI}-mewz-vs*32CqU@*Ib;gn9k?!9l4-;+8KN%hnKX~7?ryw5>>re@B47sYkm4I7B*rhz5x@+n?zAu1c!%LEqk>;jn1YRGGSe96Jc*M%<W}>bofEHVlI0hO9Y)+caO{xQPr*}5Ls->$k-LE8M~C5CbBH6r1IPo!_@D)79UR=B&c!U^tKdU-*RJm5ELl{KmB`Oth*`<&6e9Uw$ZkbhR9cN53gjtG12!zR5FcC%_mvNrr9nwdc!4?dIBS3+v=Wsg!EM%6S!K_ptG1&ard1D8_^!hbHKGrl5M|^Gcuq)4fsAnV*O}ELT{R%db2Sc))ceR{jf8SWtQ}Niq!X^EzHXyEl7uEbS|g?jHSA}W)aUo~s?2)eIhAwU1`z>w84qeaI0!*7e{<@$<N@)VGTYf2ViLV+?z}!QsyW8B(t^R!Qo(~p`?a&M$*NwRaM24SEjwE(?Z7i(COBLrF4zCxxzTz(RY?fd8R-?RPo^Ok2-%D&Gp6cp;OQyd!c8upWVX<{NLZNTAq;u>06o{gTKW=C4BH6FY)_XKBkN_gvW)uFB_9Q8$t+aT>1ovi8G|zA5Wy`|hvE%27ny0}?+T|B7*ZYX<_>VXP)<I#CK-`Yu6Z1`3j_uicx3U6S2?BNw!kA?OUC^yi^>CLAwHt+7P&dfWCf-=9Gyg2`ODmv<I6${BAD_(;wW5^Heg0c8r<4b30)TuewYSJXkiSjh)g43HhktSD-um`L`USfpcj=eNULSKHiuinHL<4-R8a}v?Z>!>u{UEY1}}YgSGoR#W2nN?!^N+k^!{Wiq2&IVY^X>tZ}`!7+w9$7-IrGLydMjJWm}P}G7Oita<Y9J^kT`7V>GjP9v)18${T5j`BYLND;^UY`5)q<OBD2gDdL7rU$lXO5%71nw~>`*sk09b_e9qR@SB7{=%w*fd`?*ux60eO%5<ghd;m@?0MnlNl|mO)OpaQYRwPk33m9$<`Ruq9?KL8)%r>Q{fMA_4S<S_HhN@RIWxBw}kX27zZDC-`qIK1KQ-uyoQ}L<`25|LtbP3Xd)s)r_Q4%Cp{XU40Etv;LGSny>y*GAAp)Xzy?cVIhPR}%NXJos<j@0ZbrHstfifzakoKD0(BhDSl9uVOKiyy|uZYl#S#9fc5OC-^JKLfu$X0pNqB_wXVZZKb({2?>QclrM~j{B1o>LHEwCPcrr=K(>7gVG%srT@bP{jNfBT4?s8_;O=M`Y;d>)+XzLw!-PKExxVANL3WCRChT4I+RiKx;Iv#sZ@_(0L=P(uoP_zA`^j#IYj(p1cNh@IYV3rI?EO6#~&Ek%?E1ykDS3ZALPo9TmyRgU_6zv6ONP{??%T%(8C=l2uao&aBCRBwDlFB#EfTRXfRCsagKDpNdcI|O-9WHLFyo{Pz)y;gvb=mbE7zxm}FBFDseLuRdJjt+}!bjFuwm#91;R_q9{VY5zV7)_IZU=2O@D0;*lgpanv`7B_ih@VeFQ^(Ot0!_Oq8xw{X73w7VsNYBwZlwf3$}f&dI-z!aqXLKXBz-TpzO^|A?T!0pxGpn2q3Km<nKkPrB{W9Bco^nm7UFOV|<It+8G!|v`<eM|>^6c=dG;N0<+2VHpUnZso7Cz(1!PVU%V-D&!w?xw$V9cJIR{Sdu7UoNu^2V6p~fF=<1nGkLnQ?=+h)NhxcX8Zl{h90)Q42OWSmH16owVIvn+epUsdT#>*z1(|^yhUe$tk$Z$V~lAmK)(loh2pw!wC>?W_evx1(0`&>V{1$1)gmj?+YJo+xbk0e5XMAIc8=nhxnc7%p0>BCu{R_;og%#*4y`RW!yK9+yxdWVONDgt*=}>puPYbS^_c9<9H?o2Daleyw|j$_PQMtv7Hfty3C$SDumW%v#S;eRfQmx?D3T>*7>uE!_KB#79p5E?{6=NWN@ch%%o8{@*nk9ftLHgUofQ(1ZQjQU*~a(i`pieuRK7N`BSJr%VB8HUT6}P1Z`XOTz9Qj0Hpw%OIJHaK!9NV8H<HaPN)HYVmuJ7_9%UapKmaejtvSzPPf<QNk)YY%)Wiao67vd%@>mMbI~DLnfJ(Qp%xpKF3Om<*-XaZSJYOI+u@qQabF*iMWG#PYD3bYh3f2UcB+LS}jA)+36iF08shyEVFq3}fL1Pf&0-qp?N?(r^*hkZlarMV+bxA-qguhVI=QbS81rBaAE>o18BV#GM_RXgpY`hmq&hZ(E!1&Qc79t1Ii9dm5L?iP!d4L~{ns>?Hy6LtqGa46Ha96rg$$I_+a@w#U1b5C!(!-VlHG}}NMwS?OtARk{96V*rKs)ktf_W}=Jidd-#9;A0|GUKI%rKcYjMwzm8N)aSUo+aJ$|Vn;Jai%%2+Fcp9+TK}!j<`80UeetWN90H8-zHXIGB$71;i<>cM;Ao4bx0~O3I{+^v3(&sZ<yfO{Da$Sv{jwf0ax7g@Y`7Kid80l0gorjZm-RhxqIIm5{Kw%fHi6J*LxmF6X5i6f>fL(dEVA=D8JelW-`rrX{>ze$+i;Qs0%X+V#<xfj?$9-3`u+vAvGaO3xC!bVLViDg#C_#fc!%?))sn3>}wJcZWryDEs##Gt*|#2q#3QnK%wh-p?@zu3ysa6uZmA{1ZH=!_G{5RntRZ0Qm<Ept?*(2((r$ZRL!_g6uS2`H*y(w&Coi<gut#fhbq?j?n}qHrlMo&pLx}v);s*SL)qm84>L|(m>0g3qIhRvMoIiL9j}fO15|a6l7GJ8Fw{-Bom$5e{88aoWhqUdo%hgx^=^D$^-1N^PCm<*DCk4?1K}2No$i55aNoLu_;`Fry;Zb%X_G~xB>T}=bJv(biT%HBqL{*RFmQ@BOLYEd?2fXEaCx!Zrp?*e&s_Cu{MJ^l8W7?EqepjrKhfvw~Om{asJNX!q)VP+PdSrUxHnyk}|e&Q}I^H+RGbtpKY8nDE}x~pi@RUA(-uN@s)Wjy#)b%lrpS5I5>346H>>rLsuIWa2NKsKtR<s@>MJ^OFBY|XEK$9Ic^WUm~8;54~NUA6i*^|yOuJ3T$|P5KN1964RNbeh8Y4=5alLaPC61DMM}Zjb5I)Dth3w&^}mrW#Yw8fgGl4mc%yW(t$0t((qUOWNvDamCIS2S9*LOZkc6(ev=RbIM|TH==?&c0FwHeVCkHT+>l6m46~3BjltwYbXVVz$(|5UVH6~BV#hZFhbei~_rzWJ7N0z-&ac3P0rku1f7GRN4Jzgm(%_53jfipLVQG|XmKP#~yaW)C%XmYv#U~gngP$f_a6F81P37wM$L~2|%q6QT4t!%E=I})ovZ(})EM8x{@3{NWg73SG7*e;enFKGD=;?{dmR)>H-DgeCo)0}R;SG{Bk+wVQ)yiMAb$d%~zu5{}6UBT)mY&Rvyu^+s}Fw+&X8cbh`>b_dLdqt!`6q2S!gb_T7!8*z9T8UGZ2J)IIR5-Rr*N@)mP9_pUvYG6WeyAyd;FYn{FDil~k9iYR@N(E>G%{zdmvB`g5j(@lXw}DsK`Pov-q72cDtd{dfFPiSaM<*Nt3XSlZl?g?{eKdV^f;&h%?Kic^^2ZNyu;DF+Nxt97X5RKsXPvMW{Q9Iy@bh%4365gs=Vfe#wh%&q`9%lY&Sun#GBJt2@S73b0KvNrrCrD_5XRm1np=ix5GXXH?qRlC}O<yWjx^%oU}lF0lscdwUC|*<=!OA1j|GVe<b%!QhOpO2BU`6)CHzo9$N^^)Xw%m#5*dXuo4k6=C1+jhZ1sN=4nl4Xm^diOUWzOJn_4W8SlkBGznV=1v~CvJAi0T`jP|WL4L0UBRixbhR7k<cbfMA=$69_z(9Z$Z`xzRaaMONBHa767sfDLJ|*^;We;txRN*fXMGdX95TL--s(Sx~?GuVv<d-E$_Ok_XcVlY5zS!pR-|cLrG<<BQLW=#6i4+VONcSLVh2uOiBRwCt1Ry+}8!m>Ck+{NeJ9YMz$U!Pd*yd0Jl0F<Ab2^rS)u`Nj(f11>lHk~Fu_|t@pCOFVrK26E52+-{UNLKi!&kO?qjV%ASIN%}XECg}ribG|ZeHWJeK<3NWHFVZ2(yp2x%=RhD8k9&37W2r>lr7J3fj$wb;ariH#jV#Bq*Z{V?!cERD6b7pwYapNPM(fPO+cnsY01b)uYFNNa=RFkU#&&JRmO)5;eGk3?n4#H$+w7>DxpCHAob!;8(|>{U?dVY>2}dIbMFYvaBq~Yi<FL;MhTBfVxOvyp~L<ZCIZ&CLUp>_8sZr84tY+xX2}f5~bv2*7UWjVMlCTGgjw`p_~=UxN2_S{Qf`>QLJKM67nG)QQ=@7K03%XFRiBIdUN&bD|E>EVWcBL{VZU7IJUG;;Z=HQ*FXrl6)659ucx<?w(u}00~G4;rdV<@<6!SQ4Q%a&I_^DNhIo-v7LUzJ&`#r-=`gZl3|qlhv-5iRm5H@Q+K%&Sl;%zRYL5DPfLuCm!n8a-19CV*p|Thnc7t}Oet}X7)X{t2pPr*oP3@Mj-4A3e7Iohi*9I2R<vDM#zoo!SNRL1beYLwi=S?wCp4)Dis2Q0Qt}+;aP|V_}wsDL!35l?=A(y(>TWm|JBS(z&C#%+|Ctb>Wu|wJ%vG^Le)|Vc4CGnF25gOt==7i8|pNZKZ&W9fYzKt&{oU?oy{qa(l7t?`iic|oLtiR*3A#t2+;@6MKgU}YXOMeav7fKKc*o1(EGr=cp?F4-Dn;V!hzt`g?#hidHXZNnTnM-Xu<zsMiI2PX{`#J)U={T@#QszFthyqjCcPQFJ(SLdHl~E2eZFg9}3x*Y4W)zmsP)veJ?MdDM%xQIy0+63}4SZ7I%q<Bjh%{N?cfAM~`p6(5Tu{M+q@uu<z(Ly&N~b>-xUjgnHy-H^vxjc|+cYZx#y|vM?i}Kcq{pFSO_!Ce(F2o}adOUXwq@gGWrEB8vLY>_v81s}LL0C+Eh}h8;O&VLa`mz-?4yOpW6e5aYg}dq6#*-9Kqm0r7hG|49|PA_^5lw_i_LZQL3n%HH;Y{P7XZ=|W;FkBNEf9NgvxRNA*R{fdv$&B!2XB1$yP3m;RYoZTDfwCBi<7H-KxZNCUUIfs0!JriMG${oxPQivJ8XL7yCT!cimXHLUhZ7g~VZ<au;S&;;1XwG_s=T=N!>IDWsEOep!~WwNlCUwy;0^ACxil(V%cnAMTuQMA@mhDzK?_K&=Qe@k!HRh!H73K=V)&u3cX_@3BYX?JB4imYB+pfvl2rvWE|OGE^W^C`v<V!@6*yNJP{bm^c7py!a@Go_8Yr?5T9n8k5|=;cN=g<x8Qp*!<U=XE#}8wI;=@<T#!0*e9NGsZX*{2kHve)k8ByUNmhakC&$aSYFC?_l@zcMoZR(jHISF89WQ>MrF#}l``IkWpo|2wN^ILP%B$Q(_Nx+5bX+=W6`4}7A<FFB`w)4K<#mlry3Mkp1yTeQb_>)_<kaDWh^x`MV@KMsv(Qju}G=z@nzb3C}ULYcJd{;5JL*mOD;8AEuG3*eK=*u*cLE06n>qU6mz-rb|<N5`7*Est)8>499LRk<B@V;JZew_?F?L52E1(4r>`X-bwlP3=0uN7{ZFp?hW)z~IFgGFMVH!y(NX)9CMlQ-m^r@e;G=7;j@XZ-VkwY?y!BYxqUnk@nMBk~HJVP>Z7c=A{BywwgWomT<5Vr3d-NP0{d$V7`<=W;2`QJK)DxGB*G^s^FrP4AjZPUxkY|{DWPUFf&o4<)*_zF=FUtpR14xWp-|{M|1-{P6gTx^=uA-4~b?>yeuF{!RNL=Z(BH~J6P@>>kBXCU~uNL6y7DR9bmQ`0~E06eqWWj-F{_qr@=+f16dE{}yg15(XpR~)S51>M`Zjd|;!*TX!G=dYurlf0t-TVh9mm5V`d~sfbq|wAaVOSC&`+W;v2mf)RW>FFAMRX;V*CHd1TC_5$5RSlJ4ixc`hUNcY&ZhAi6r?vZnRyDQlPCl|DGyFXI8bFTN_D(1j#2Fd+uZ-EBA&7fLH&TAm9+qy$S6FyM%oW4@&nkv<A1{wqxCrKh{B^V6=*ifL;r@zI9_eh3-MwlJE~i}V;+l!=MM0AK5y=Ve{PqfLD=+yPxs62j@I<Ol{u+cf*A5ucvF?`3LqOW9OIt^44r>S`Y%B7u42VN)^&|xqr{b*m6^HeUXX9xw6`r@H>qf=;$gS@@0|!Po=_vdeB%2pU(J;WiJsFxWSmZJ2Si+e9t7w(MPSn%)AhS^G(}{4f%7L!j%XM$m#9`B3V^g3Rl4-f(B3qagEW2p!Wb~d^CnV7W7N<<9;QZ?rP!!fFBDisX<Y!)3Y+%kIdePDLvO@ig2WsWec+0WTUl^cOmCT$TLVztw^Ts3n_}H2;WyZD?XXQ%bcur%Y@5(>?BQuR5~d_{IZZ;96~P_nZI%(2fodY31cg`e96i@z8VZ5xIi8;cHV3E#Z4AaCf#TIfB;mrtn^4PEL#!RoDZ%7Xh9Qj$-eB|x6514R7`fcY&vHi~PeRz2@T_|X(wpa=02aB1^1gb?N`^pLSZmQT%U_hJQWV8;(7b*WUFI<QRND#3>c=lIQ#F3Waz{ZrKxgMS@U-xRa-hj`?1gTFhxN<T{@={egQdHS(+9Dn-O(-M=_UEwirygP=5C8=Ds{p{M~y<Q)a|#GsxXA?aA9CJ7&sNys;b(%zGRw$+P<f?PKDLyL`eHRJkhVyqpE3|qLr%gSutiVzD2V4%mYe?y4-xaL${n=Hi$zv4GB;XGO%vXnz|kk!FO-<h8w$l(KDlC1y?J`!Jvd1xdL`<0RO%tCTkPew`B=+W6;4PSi`OMA*Ak%?dmeV6YMEhv2!E6!<RBc>kl3?$dk9c?kxQAnmeG(TukvsmjFs`Y~AKfwA(cr6J#{;OfDi9iHk?V2;X>@IFQm5-z>A1X91X(iE*s2E+?;6;X~X1;V6UJX-g%Jl!#%3rZEa}y*l!kE&q`8S#}mNiuyq)Q#=Ms5EYx3Kg3Wn#oii*R~!|K07uOo&V{M0#iCDbD)pr}Kidmu%?rF(=dETNX4SAavv?x#R~M-kN-~V;%m)TLgL&wlx5}6+^@Ok0Uk!@>@@edmRaL-Ox=h3#A<f@M+yA6HQ7nCdsAZ2`3)ho)*`}u^B}%;-idTM^b%^58WzERReW)<)h1Tg!HKEEnzdFZHVQsKOZF|<3fo2Z(Ftn9q+A!dJU`e{V?IUT|uR271UkxkAfr(s-k=}J5Icg%5amV&!sNUXw<U)vmSCvq($K{%zJ;_vzSSCJjk4X?pwAF3B4^va!KpQ)jeYgctV<YlsN**t27V)qbZ<WZv5n62QC>&9&TTVN}PLIgso?CUIW+UYhji$x3GhCq~o3JTN#_m<7=4b5$d1CbO*TEx_#ehVsYUEyRN&aK4i6NVr^ZVD^)6$$<Xv&0!lPAS|%jqz^HpmE8Ed(kY{&s<jUGe*fIm0NHV(1IdiA=R_wAi|@UPI2L$!f-i1&&-RH=)V!Gq-94TZr|&8J{m2vK&*`rstZ_2mqpgh(X_^`Vqqe276&6qL{rQrT9kah@|bdV#ePo((i?_@liNMTBan+p%1nMY#0N6j>lv`L$vtXclMzP)VR+Qx!WN}Lt0+~U~OTWfj<Qf@C6ms_)WW6DM&ksV6a}nyFI``h$UymR*DGB11unS12p%$w4iK&KAH~K@kO^2P<M79Uk9+Y>!t4g9wG<xFb)dIytXtnLv_`(6JdM`uQ(6PXL^#X{f2NUEw`ftKes<@GP11_!tt<=@7S|%HyvH6Rf8CbdnUXJuOsB8F(;5{Wj0){gz#CXlmf%*q>U1YP(MHfOugHP{`Y?vFOa{X@qwYOMQkEYezY=U{4`&u>1ufMbApDJED^Q6MmT<_&G6yddyir-nc(~fqsiA2l9zf}5_wX!Pu@+w1^JRfbvRYbvxRDOlEFbCN`p6PFRaj2@iFisOXq0_II<Vsi?PuwDb~V`I~>;obE~>h(=^|I4hZvZVW)j_br|EBFbLLH&s+)2fOJ)|Cv#xN_0~8L==V+xfyamwaL)8^F^y4XP0yirPizO#gP%`B&y9N@$DcXWF#GkWq4bd&Zk)qh#$25YkC$~Y6VKK`+|X#$koBo<8Fd)@%bylmpL}eCHKeQ+Ip;2q{xN%^Un@BcDXF6GW4V9L=zRF3vtqOuQr5(@ACu^X;fACCcN;`ZUUytD7OpQ1ZW>t_3;U{yU^MwRYwL~kE~RGCZCGk;DNKWIL*B_N#?I~X2>pv7XwbX@2o}~G<YQtlomkx|eHgFBF=|4n;l3l5D0lpRtyCC`;%vu;Je}MdTNZJRMTl>|4pM2Jqa2rb1Qk$B-Y)_T(4GnvtcSQ@85^qk&rqwP;nE`!Fc1pd?+H_{jjV65FU}9j=StE=?CJD>4gpq5xfa&B#GnHWx#Nh8idj7#Amz-U3n~dYhc3_%+S&}XXDEzK^KD^{sV`?Sa3D9z1zYy$O=zb1#o75Bs(I#m&8*iwRnh9nX}<<bfu(kps3}hv^Hx{+LL~~jq@nZMNKyC$0rE|aV|88XapXf<ncFy$m<^PH`^8S<o2~6?L{?^h7GBqs>i28G3w>}TU6t5Fus>NU+T|ZNNFyFfQZ@%DhyX)Go#_cTgjL%$KnNCS8bZEtQ=Z#!j;FUhr4>~sU~*Ih`DJvguHgLGIx%yl$i<P)3t)sB@2!ewsXp-9c~8GcP!QRzifCTC##<G~hbx;>)Ge{wph_ELTWk0!<P8z<+VfO>WiJ}uNf~00KCgABoo>@ZrHM1g*Ir6aUE56kPc>wXKYCJmnIooUkX=m4pflo+=b$eTr{GG{v-*@)fLB`42~jF@b~?z9)HGJXcbx_a?vx3s#eYIf1uKn4a#55-6%0ywFkzf<wBej_FBog|=<EqXO!#>dq=ggy8}*gJj2#24T!db&R~fvn1KQ7Z!&6LrT)bIcRW2?UEF!}(<9tg@>6DsP?fc6Is+;Rzj@-|VP=d4t2)aVn{DBh=D<v~`g`ABHu7)H)Fao25zh3JUZftTHC@Nsrdhcbwk=Q5EiPp7p%k9C<_2hFJtI%bwQj*%z^ZM9HA@wex!LWnROUaBtW#Y1c<2LaCciop`WLchqHfpd7GjIXn@V)y{cj>B#=&%4>!Wbt1J4O265~*u|3iNmw6T80P-;c?|e0`;P7jW+60f&epfueTrs6l0T5~CY9(fBVjX&7bmx$)FVD{-5Cz@0LtSfl`NfcJl7{9+(LSXwzC{q%WhI|2#)WPe~-h4e$xL#mtTkY&S?Nue4V(hUnnjyG%~(#bx;#WdD!Pr928y4JirL`c|wW#gUS1`t9`NS7}vK{9$|WxHgSMVccZj8PKb9q431*7en<&{+))ES4y!DUD`UyeT$mOa?9RhNnh~gUk8mwSl4@N~4QGAeWTkco%0vILJSbgr(dRD{{!LGd%K~c%n|Xra|&Y|9}Tad<V56zJ{b@Py>PZZ$D^AsGo|dV<&5tk}+yGL<>+FpiNYp4GP1u7DVTDx$+TOA%JqmV5Qfrf3JC3Ipp~ZhAj9WNBJlGz|E;5cqKqxHufpea;b~m7LllpE{R$}#*JotC&1WUClX1NT?U%!)Vvt2GScNe&971#!|J3k!~A*>z>y3~IO@6sU*Wxn!p`3eETjY>xZ@^f3wp)k%!fisQf<T;0T1{UoQmSxVhk|2QB5bxV+=t<d<VQ2t9#ZwTuDPZj|1Z5i+Pxnot$b#&$$~^M(3uDZ{`{D5hHLCbW5vrcegOn#x`oj7QIwuUJ40K1=~h(aeo?8K#e4D618H#Kh}eiuK>bsWIMLqj@G)!zP!>vtr{@)*E3{Z4j)xrh8)*mZ8vQED}syfHh8_T4f(w7z`s+bvc&ON0@3tHBc|~V6D#4;2b|{hi^}BISYNTp>AKgsV8FLSqeTtphCru*x}Ifim1FQN2|&@D8u%kJsAC2`I98KoQpPswqzy7Jx`w6uI6y@+I_=vuFg((CZbgZKu$K(>VnTU*{&U7`2p%%*Dx6Fvw~y;Z6oD*1)s)uvyl6Y@FdwTUPGlp7VflSyoj;!;YiLAlmb=u+&{Lv(vld@Z&e7*R(BQJqyU*7jOI+=br5?(d_cyuqEITEz-*)Ji(}=OYT?t3!47<rkN*pJWjT3egHIh67=o_HV9yUa*Pc|?IaM#=<e<^Upmi<&>Ip};FN_PZTwAJ`3V%7RnbxIVAPOrI2uc#~QRGH+q`x4foV=*u#UD)TMcin1TbTL2~uO-={K#444HDjKldm1Apg3eEiHYKC)g=H6wd{5HFkvvDyte@;av)Uo#KSLHkb>kn<tc2BAqG}50#3^pLY@xb5)koDf><-tFz%pUZi`3>3P~b#~L1-J#;nRcZsub>hyZUD|1Uxd?i-x*H$c;-w!R~8DiIQl73l(B8jTwd3BU=dqHecj$-3%5G^UuAQl3OG%2g?G3ePYBv?hFLbr*Qxu6?>g_1((z4s+K#YOq}0wW(Ae+-*gJx19-vllm`@q1QC=i|7*63pk!ESTf8ol=Exoj;9ZsEzw&CFHP9aMj4hDP*wmg2A)G>eW}4!m)YycKWx03UO^E^G%|~{S5WO)w7K2cT<{c>0cTsC$rvXp&E03-t))_(~N23%#7UyQ?bioOlvpqzO+~lnf$7-qk6MvI6D4-LYQ4MC&K0j0+-G3QJG}9%Jbm%s#k@0p2vY&amfVZUZHE&HuY6rEORPpIyWf2IIKqc<v@v}YilOzlRtSFoLlFGu2c=iiK!E?ontwrnzA<44Zh=I?>CD(GGh@L=&kIUnE&Q6e~51-^!<bm|36i3_WkNj9@pNsx3zn9D^%S^O)u8loB&l4G|OpvztUwJ5z{iCESR~n^Fpp=w0rUB)wOzIL?KJ+Y-UdS#dHTt1>NH)*(jzgX;NQvw~z9_0R_9YTu7$y7w{T_k@kl3AvZ{;>8II4edc-paZ?hJb;A}U<I=Q+tYcSpqg<-^ifS(PYenT8Gl0AbFWy@Md2WO*Hom%SUD8?CiX;{Q4A%T}^7p@^|*-6G<wc%V)Yw^@<#MYKAr(-O75WOm&aP|<=>6>cFNwgDQaMU_bxjyQg`&3^m;$0Y>t9of?-q@_UUq)HH-fTncYi;WPy2IpKw`!Rg+C9N5ubA;}ayg6)!61bBA0(D!#bCaKsDze)Yql~*dM$)nVC2k$TTYIeS02@n;Z=K8(Dlt--FcBDS3jDlE^ZNFt1jkY^gvy#lrG?Q`b|=bGwq6iB*_1HW{Uz-pjE!$^EPeVn9Vi_hn+AW<j##QbW6N!P^Zp&(OA%_w6gEhuA`<8htg4`FIC!a|3*5lkQ0)fkt+%dmkamzloH`)d9JJav<IS7&!6o@Mv19Z#83QWw10^SK=mipw#Sq8Q>xmBW;@7m{zeU*XQ%hT{_I(tE2OUq}5>;tMU1Y_n+iF4~!vN}ug#&<P(?Ovl33AnYHQP&BtK=5glq%2<xrT|K6z_%{AR7-ZDFStD(gBT@m$(|2XgUFy4eoVs+QC4D^OA#&1pIZ#^K$@hdotjV*T`*VNh8Xl&4W`sl}yW8=x1``3cz#JphvCOQrQM6LT7mbG1Sfhx%7%^1@C%d+;(MqiPM@iXPJbj5OZqM5pn2f^eG<iC=u&wRIVGTq;0`=-NmRB$BOu28R=18a=y{$k-9gP*i!M%Y3HrUh6jMM;rYlA(<^N~J$m6;bn8LSXqkbFL9@$Yt*8XiU3Awka|c0}wP8uVgiY|0QLtLD*NV$T%wov3Riy2A0*>Hr??#}9i8aTJ&Peuk50!4WhCH(qONsQ9ZntERA(spQ2M8h_Us1hROqoS<K@s`1ER8Ynrn@*N20{*))Jt`g7LcBT@_#V&1Y8bIwqzk9<^T{}HQ)=gCakVz*((Jv<fj4U05BS03Pn8wN+ckSxF9R9y=~G*X@%TCB@Ef?hGUdEwY8;)4AaPKZ$=o$pMH%d2-DmZ(Wmjl4*X}TP>@6pI)Qf>`@3;uRy?y@(|75vV;`fDqO^Vkh5Z;sLWzcg(8gO!elCY>)6dG&<Tk>Ddn&ldZqBuvw+^M`<K)zIca;d!0D-uIBDVeZz%qoB;@PW>fa`l3JqVyF<_SR322o!QwV-_@cIgmMW3!VofPgGCzN*&3xk1Zl$vu_TmL`IOU;(4Nh4WDnb$yrQ38-+kdqSA&EA=&4u3q3Wf=&lnd}EyYrq~48!h9*`0Fg59VfS)S7zyekjb-!7mJ_PJ9#L-g`LSf}=~<+GQ@l<p+T4%q_)hxqo(P<k>w7*P<){zL#l2jgOsYWBB!PJh0zHdBc#p;sc^6o=l5_3wFFVf4?{3SL{+oN0*J&qzxG*z#o~l4S&rjUphJGD$7im+gZ`DSyjKZg8(_EHic_{P($6ef|RJ<#0r=$I=N+fFEatO#}GmeKrbbU;aQEWVnp8{TA2Kt*B4bZ{N8dgof(x}ynQw~hxoTEpew;IEgiYsPN`uq3yt<reL3lFQ5{T7Zwdvjs3!v{cOWK3ikSJm5BTQ;-_0dhjXG#D#d7{c!~P-d$)QYQ$S!{|}!Qt-o2*>u6o7~l|Xw609xo3O<NKr?!Kk2ZU;(CV9C%?Vm2Ja}~Djgk8xg+4;iAcuB>bg8ny(j*FOsXky@&AF%!f&-7xd3?y#<2f&1*m$kGW-C-l&lT-stqUSxUK=@IjQ2<1@f+Bq(trffnF_S3C0F^44TNf~z~_eOM{|`F@rq5n%KAE_nK@pUuzKEY$;lv}A<3h0(M1)eoL;OkLUQQg29aymJ3i~sgB2e{kBUPWs8%a7cr4Fq2I_Yvx;TK&KeiabAK5>`J&3}8<-HGw0j9bmvRbuIPzAvr8wz>CjUZ)Yk>X=2v7JB>r1l2CjmK0Lk+PPr5CRf!)F`*oB7S{0_bq&y+i$LROFT{D)XK-&-s$$=Xtt<prp7DxyRHS(v@9;vKqwhHnEzyMxes_(a=z62xjz{T;!xH$uZ9na86bQ;EYzN3fdRxsu-kp+oeTcV>;|1;l~62oGqXk4LnQpg+2#cpYGUkyW&9YgwyyTA8wmK$1b2G1VeGe+w6kkf<5_bkL~}sB!2g?WxYM^(SB4bEl;L9T_SQ*^(t+3~{rs;k9QH()Sho>x=&;2kI7jM0<d=MqW<eSL8T#VA=A@h?@fhN|OGb8o{USg9qRpr8D812R4eYmwb{Yeq<5z?u!8);GAj6e<pIbdd3#0)AEPQ#%Nb4!3MQJF|z+K7d|G^%7k%Uvh#GkQykJ~+d1Mm>RxCsW|7)iGzjE`?7x4cG3XPYFs>RlwiJl1W~UbjAl8>k^pa8(BQFD7xf$cK4Eo)m8TK#thVvMjCOgZw?I_0Y75Q%iHiuBq^}A4M;Od$78+X%v+qKU$Wx0|H+0luH?_d5i?J($VyEkk*(+rw$d_2S>aK>d+;9B6-ZcOxVc`JKJVZrIIH@NV*iR9?6^yQCnSO$TOTx7!wkpZ7&nM$arX>Gx*jBS)cY4g+V0KUs|)ee`E8bc<%U{7En%S<vxMo`yq92|FnCjZBuCNK#^wcK48TmyhX_o6gK~LhbdqVLR9%SjJm(!$<%r0YzSIEFuL#Bu)3NFqIu*xNzPGcG8}L&EKa|QTFOUD^Yi=U?xm$A<b8pJu{Q8a89j*Z_`Jr#n}C<|yIHdZlT37_Ag0cPjk-3RbTeLdt(Ae`axD6FulO44T-)zu?i2va;J1)p?#W6nDikv87DehQ>;mQKiplcgpj(f3++gbbvTeDaf!BK%f8DbGW43u6F$L;p&w(j#eXV$JxEncxhhD$UJWd*RoEd~@rf|FnaUnpa9@>eCGpehTR3uC0XdA^^;lit3;*1GTjst3(vED*NGDWz4LEqLkpgCv3M#f=D1qXK}7rDjDl0?nQpW4vg1ei_@E#`j^=>TPL221Mo8*`2Xs+J1N4$EABO~U)ct-es<U1#h|6EqNfAoQZ%$p^&*z9bLkB18sMVcgU3vZhlFZ&(b=7FMfXGggTzTeV&L`)>vu=qfYyHUA|M{Si?IJf_|NWv^InGJ-gdP_ox#tNv&72<Zyg8xcIt)s-*(Lg)t-j<kkM)kbWu>iUESZ#2!}c&3U1pE>%z!_{m(^i*t`bu-?NyWz-HkYtPr*yjEv5DYlAhR@M=f2<qvjIvEAU1oD;_oqm3M4l}5LB<YzG85YafL@nZoC_u0sps-Nf<Nf>j{rBqG3ybId5NFaU7R<r;iZW2K(k_|+?3>j%yU;9!{pzdhHuRtp}M9f5YT%M5OM@p3hT}od!R5fIAduv`7EZCMW%v_7X5X4dK!(pYxv}Hp5USywXbXrzoKW)5JFTVEL7xcJ86bo%B)(FyTrPL6sS%R*to<Dn}9*PI=B>4DN~<m5p{C=p5(mk<lnth7MV%T2Hh1c?HSn->ONu`^6<oP!dl-XN-D(h1O+7)P$Pog>;}M|o8e^VlnBghd%isDvxQ=!I4xM;{*xd`lKM<(uR#nK%L`hC@JsOt4~iNvqn_8Y9XeAZd+t7}tP#;7zRo4g1sB|Kg0CT!oG1?lYF|JbyzP2pmRrOqw=25b;>LyXaU=vO<00n3pq0_>Lm^72z?oO#u`vdwHoUY`iGl{e4trx0=7g(+42#NwTM~opQ+-Rtcu}!^!0q=^%y!m?<t|x<I|<R%KBzn$7U~QWH|w<N2;#l83FF^%BvPnBi=Q^gwytk&H^yxT`ubF|a5tE6myX=!542Dj5nfeXXJ6RqAHdt;GQ)EwXpX&V{Nw;Zbq@A+4F>9H<*XwDN#R$`ZVePABe3xMSJCPv3vPZ%N=3Nj5+S2OUBF(q+|LoKK*)MGQKF@II8U>Dg@AII>D0;$&{|<n*UUy}o!D;?AU<HU84FMgOxhpVjsnGuQN45CC|G@UE=@TJxIlLn6b$_L2Y+qB5Y1smjRrHo$rwlUS8Yf6!b+F^sN`hZJmWD2D^G*>A3}bUk=MDAJ;=4&4pnE_y$YNWA@f$OZhzOU7#CndljE#U?CW?GIvRfU9wBQvM+oZ_M2gF%!98l5xSNHe0zu3F=)<0cAZl`Rt~3L8FZWZ{@l!k%7z>|Cb0qM3dVdR#-*poye*o8f0Byn_pvqCQ3Y#M{DM#5U@sXkQiWI0{DPIi~9VJ7|&jv9%%JkE`4LV9-nC!wFL9H8cgSEuL#Sm8{=t<C-+--ki;YXOP3hD<3BEa}c_?niiBR%50Uxur`<p=!v2U8w`8>4)#i4caQDv6XpvX&>v-nq)brd$;Y&C$hof3rZLF2{bRxeo&NOs}_1ElQPFdkCe-)>Vz7jcr$U)#WAF+1n=#aNImGyN6jO?sSHs%Fb7nRP2T<UEd#~s3OBY2Nm5M2AlaE3G76bu0X!})L_hCx(40acs8I=;lxxB&0kzi7q#JW_XtpQF@$?;#m#wS<&t%7lBn_3oZ%B&l|r1&brY-7&9HnMi$4q2frT(-_gD>i^$wGdyOFZvZ&wFv@XqvuLS0)5HVeiV=86NKm?e_x!dxmViJunmQSA&lN>`AU^M<&^(-aHNUl@8SR{(0~xkqrJ0}^6x*xy4!VG`18gcg##%*53vK;`%H1^(`n&)T+ZkN1`Q2bWyvyF^5<k5D4TrUV09KnI4&;aq2H_sB>L8PD~*TfhMSeR`&*C$`DVa;EWo(+~<!c{?M9>NWFDXbcU3YxGww;mL-#F@8HTrMLD}sy<O#&tEig&zrM?*#*SY=ac9q98kO{9nfpfz&gE0?rXN`&3#!luRdljim{(IqPkHz9upk`6CWZKToA{1SY2wq11O-tR_zeX0LXFt7@epjV^W`RS-UIye_!9%X<7V-Fc1WAPRvcCaip9{B5rcP<pS&sO~6?wi=Gnk6^R8^c@a7SOAb?=BqKs1Zfo|Hz9>36(>Si`H;@8@ulkppYQ36eIJ#(AZ1r|f9j;-d!vopqsvE4m%0gUp;OIwZ<%?E6K@y02>Bs*Kw8lk;8xv^zEsYR1l_}I^Q6%P!uWBFCQd|&SQ5Spw6Q-5AlR~j$8Bu}otZb|CgmKgM@wm%$t(f4!fa^8K*OLTJh0Bykm`EWolYG%$SC}xhi33VF$2<mV4-2ge%rajGB<8xq1NQyL!5LmLU<UdAP4iQ3c;q-4#M1AH8IdS6g-Iy%h|#re?f+uF9~kSkhjCceNMfevXs^mM^Lx})SJ+ce-U=-M%LLD{XnX%W1bnJ2E}4K;NlGZDRfPDSuQSL%arK817~v7SAej9K`m-EZlbPd?Mu?~Od|35G&g(!vIgdhbwiMtBSO6XZR)~J>z%h+wE8yEG2vx(GM1saosy7=2LY+#czZ4NK7<2Wl(M8*Jo=`8X8y${n$<V>Rkbw4<CIVJj5koWRA(1!H^hJ5iW%!r7YIN#WRflVbaUzJ*v)GkVdidtH8e3olsbGwlY9;qsnoShOgj)S7+Bwwd9MP2Y?3aa<&><9wd2x<pp`LOX@q~GJNb&N*L?RS|CI#6{L9v1h5M|WdHj4^E{XKzkAxVbyWBeiB>kv6{bt3HI^~hIz_b4RT_OkC1=LzZzj(lXq!9tA0<sG(%^mcu8B0NS~VjU?7K@r9-Zg6veGkcg*F;^d5C5L5b^)oA-_E<q2Q7Ywn0hOSz;j4pZL9PTPmF7W$nc&AJBd>0wi#b>i@a`C(g%agOnmz<S5rSnO+qF@;8Z>bk9V0QQ<2S(pf;F<9VSiT3cO=9!CFyr9ts240Xfp)f+fpWURvL-q_+xbw-bDC;R3FZ)F4hs{P}s{BISy?<bs=5m7G-B}3N_QqD+I!QX&FIR3lU81&!BufBSz$=B{8x+7Jg3HOnwW=$-8e6P1TrWkrf3fOf%)ege(GQIfn3ZA?ye!G6jjyp<;F~#OUwK5RNpN7JQQ1O@AqM#1o<u<H8Ooau$>p54uU$kCu|*2{m2Q00pI$@TH(|jBS4pv)r=L!NBnlU!j<YE|@9=e|%I=_uKoQB4H(DS40k5qF#Crdf3_^kX`6?a_FtX*y9HC;O1IX$HHMi8-Q;&AU3Uc)Ay+14*PcFDS=7)E#{LTkmNBAB*TO$E558Qao|8$N5&-6YYNaJTI}Co5f>taV0)iUkm>H(Y$xadrfh{s*57HZ1+fSiM+Yn(JcJlsnVKOX>{5xFng!9G;9~J(qksXL!dT^2Wo{0Xi3IN&8z2{0tL9=ww>{0~MnjFif$hI$yYw!fG25-}m<C9BPmwqu3v;}r#@U!$02TJ>MsFCkhSxe{9eL>5K<@k19qIm=#keEd(YXD?se<mp%$}OdLfkOE4F&3BY0v9p8|^1Nky}ZvlAl&#n+OUz6mA|pk%oi4a2n+mq!2Ecr(M4&!}VDcH-A2LZ?ZW+=%PJAbM#HCK^}VL1fo(JjJbjsj6NaQt>`x8iN!D6NJFM2t<MK`c&57IRlMy9Q2Ypaze$#1CP3hfG2}lhfv{2%FTA1kyhD;GRXJ;-(fZ=W|8S1jTE!h~0n8ZzhUR)OAg{Io07M`KCO`nPW1EC`No^lcxsUqIQS%=79mvGOsbiDK?%r=_^)%udK+;N0ZvbZiaR8U|xWs#!*VVCYNF_f-uj`5$CnjJCzERYip6CKfyrCvFjiOGb|5JxqFbbHq{qycP+w=eb>H!7yRu#{BF$&d|3@~|HE|DkBZS8GqR%?*yJTICP_b3n?XD}(EPznkHE)t@-=P3F4WFG8~0-TRZMXH_S{=K)DPHZX7wSi_!eNt&ulv?c8a%->SI_ss^b{l-{rgpU2?%G?i-<vDjbr@<Zy|`MHUsROldM%$@rMA}Enb0~bi-uIzjx5EVW2ffNa}k}{aWZqg&w1b1`uEHM@{+v&>2&hQR&tNq0gYgoFg7NQsRF84<fVBo+h@MK09rC2ulg9wgIixo$TAMsg`qMh{e=s|6^q7ubW@gm-Qjfp&qEGDq3tyY^xyuSD6(xXHA=y2=usV|lmnSo>vpMRFB-Zv5=nCiJDRFc519F1$~waCSnZQ$T9I8dn^@Um?$ulQYAmG-M0X0#zoWO0IL|_zgZJ>iDHFyDf=n)8`dViFxnOh<_!}NQ#^>0c1pdh4p#DF+e{H}qdGuIFB9~;ifr3T%oMSM42p~wCm?s2~4n$ArBLR%~ti)Sx1ORg|02CG|6AGmfc`%klS(N4d396l#e7=^GopJ^&kMbrE;ZR7clk5ntUn#ad?(!&M_d3O!85vc<IHh=pTboXgNqk9w|87`}Dr{osDVjKKCDO#L?X3S0N;A9#nwT{*1IRD~>MF%%QqCausO=1wB&rC8L6Obq+289sAINjreYxp~L-ZMoIFTm`^JFtqX!Z+>b$TD0r~Qb3=CG-Araql7Jw;p=Ua_)`Gw{TJ0PVf-j2SwH%s@6WW{+u-Ra^ZA|4CMHjl<Fe9xmm#<C&xWZ@CP`z<?yNz5tOsMJx1?-p;y#$C^W=9GG&f|IDp|f7)$are(&Bn3fqoiF*%BPre6sj?Md_Zv(YujM{N$H_uB<#X9v6RNWmPYy`U1aL{AvK`-*5R+_!li^9%g;saV)e&|xLTY=qMnv0!;SJDT^eN*YE!E&fyZkj>j2T^MLK(}DgD(%sFA3AOeH>j!!L8g?Q{<mdz$*`*I5bWN?wtGrDet(;1)VmQyrZl8fc2ZD;;pHm+vzM^*gbQ;#U<eQ01r%n5<T+(dkIokKKomj2_FG%5NFVB4w9qK=lR=;EvaxjI#mC2p2qDxaf9b;y-^1vbnZ}qdPI%sO^-ieys{kTbNVw0-cJgsk1?3f6FExAqU7DkH<)xlgkrs2~luTln4V_jqORh=w0-?}Ark436$#h+&4sYLDRNIYH=rIGFXk0i`bWs9(hrmk-nux9$Gn5?zODx#DZ!=J;z=xs>6>hQiW%CF0dk3JJx<E*0yoO(SLOME!cjH($Ap>%mMn_ML0xB_G-Z;i$us#f>(Ty-JIOM}L35c3#7kPeiOZ`e6!=%dEB6qea1AWSHo?eSYSP?UDJEJ<|Q>z`oKq=DNepT);S2?a3ZhcjsUS?cNXImc?f@&2Oe0jiJm+>az`?)M?*1hl)xYHdFg=eH>Ap5W}I0{nuL$*X#PLSMFY3sspQ)rV%uOrtZXA1X2^dt0^GeAv3d|dds0Qyz>ep?;`cTQ*A(KR9NurN(^;DZVEpqRG4oV)&C&h_WG$t9kMo+|RWE#L5eBI*-GJ~qd!(Pq(tU2Pi93dEva{c|9<wxWhqUw4q$rbL_@PfX6ez9z9UB2_EGS0iB9=sTo7_6wgF@Mo!8F{~{+!P*ldv_ypI93YaMiVfNz2BAySvJA2m6VSxPSZ9CWNf7bjoQDKp&iB{gCUZK!`5b`2wL}em&&1vIR?I!*ceU(fNt2j54Fg3n4nzi%8Yio5GRHq$4u|K>H%DvN^phyOHqwY*NJC7rjyjVp{oyl3cHijR-Rj~@GJ8!%4PCF;L+L4l6tF9A+rA`#TKAW{qmNrAF`xKg_y9!JXt|v=%!#Jz%Wf-l1doKPNXT^TNVV{rOu4SGWwROXBF&s4n$=ZB0UsmYxmry!VBA!pxhB=JJwK2X=5%BJS3q0$7VWfQq*0w7PmJ|~>n<n3Tfb1R6~t4kZMaw3Rf-y>61q624$As29%bi+86tHa`e0F9I5OGxn`UA$uenItJ=C5Y>W?hfAbr?qFc~&3ZEfDy9t}$3YDdMW^=}ouG=W^LnZgdTM&mQQaNnTgUHZ&|ZrjjLm{159O`$8D_$34BB_&KJrihk7<O`y=QxuwhamnVZu~bA2>{9F8fhSt<ETS;TQ^WL4><%^dE^N+X-d?jMNrp|Z>pV5L-~R<ui)*nK4t>O25NOnn+w2>UZD;XjR3j@?9T6;;U<Y0(yEa;DTyRN{8E0RoxhnLbKLs`NSvsN0--bib6BvFDk143h;H1d)m31z<vkmE|<0m{TTrxghxNIM#n{JpdEw=QhbFx@AOhqlc1^}rK1s`#7IA8#iNi=XY`;;A3JUqS^Drv8wA?SvKlBVqC6G5Xp9g#NRmBub;!fWWC*dJT)=3O#Yo9!)NO9v=8QCDsADEpcnj((Q2uLe`VFiz?N7-&kRJfN;dyX!;Nk4}NrlDyM&1gI|6(9Ytj7{&DU3+rPvH$6*u;N`y1!4MoC!3~RGDjaijZvp(B(qykk5B+NocabB0ed@sew3MEITj$voXjOU5$JM%8a!sugWmS?^3jGBiRjEQfwQ9xvC)s}Z3au9tKJ%m?eJ#meT7XnhqsdRZD!QW8Y2T7{$15vswJ;J@NWI9r_}x-x*h(MrZTU%EPDDj{3hL@gJO56-2p4KZSe*{p$M5(n1n)|LJrOw8re?nns@(&`pe7qiA>C-rQCYASzuv{b=@E}_{~k!Sh<MXd1WRk$YMJD_egA0wvaI_NRA7iVKBV9bH~k0^rHV*gwJ#xP*-bQ13}#Mjl;le2q15ZOW#2fn2)rVO!Kq2kAUuoUeWkIql&l;``rv0ZRUrbYELD9b)`*qi3X~nvW`Z~q5=-xZ8>fs2fZg4!NXV!t<1Ax<#1n#Mltm+Di9!w8*36&C^@O1*k6ww1^#B1yx<PA~o$8G=;|kcNZuj1^4a9@tP^{(^h6fNBAN?SRM7ee8wCeWl{VYeB4h}oEtZv|V^7ajJG7aAxs6lM!vMD}t57E?Oh7z1&MINhBT6K;Xz_-rTiRmB^8QGa!)YAwBKo8Eib36M7_VQg=H5^5YIbTtot9D$><Nu;(kI6$L8(vVV(Lr{4Mu#b1DGgY4LXja(tj{P=_l*uFF}`%hRBS&QCf989@!wg?EH5Xm8qgg6rZii+#7Ur+LOT83MKC!=n)YGJaB{pwaEXE}iHX75C0}d{26}4r98FRVLX&b`kG1U0O}2*5H@2VAYoPZ;&ow;g1Vp_DOY`?{NaH$kXe-E~bl6(~Fcve0=6YC_LRhXF7-%#F8dF+-;x$P9o)6wT3XJW*Iw{$@)&~MD@C~YXOR^B_%Iy<ji+~qE;jLw3k+mNe+hzlgYvdds4gNklLA2BR&3a*Q6FQIzUh}@XKZcxH`+XyewR9(mrrAN(!s0u*m7Q4i2#aoLAwRX!niTN0!Uij)zz6U8?18nyi_us__=FE05s^WXo+L)Eju@9WNw9pY$^isj`{s^UV94MhG=YUJA171>6Nr2%Ka1E1g~kWZ(+goLil5Z4VZ!E*k2&%G+3NS?hop)MJSQ3><g3v_hdR-M$`F;q++k&SUj&{!<N3><c;zr_4rHuSw*y&*Tcny(N8U^rGHo89t@L8&aAYG)HjbFT9(y?ujZ2ryV2#y?VWyLqP>n!#+q@~({*S~P@Xae-Cc@2(@%G=&i=Fp1vAWaMYQwm>|3=*N;1M#5H0;JLUYb-0!S+Te&;G%A3DAL|XYySDN7Q_BEY@KtL7}K@C-Sh`-t~-)z_*%XTR`r^5wY5OHS0FUA0~`J2Cc5^2?!KYqnKfC^NVW`KYZ7VpEh8~8AV8L^Ay#6t~?r9<fH!reg0jdb@C5n+%Z1KLXh4`Q!%9)bf5cg`bb@?M9}D^(rckr=ZMsFi&R3`Ky6)4St?a=0(L^qJe4aWgX7IN;{8o3G9fqBhyyy*KP(*@$sdrmtp2;Zj0J_Y@!@}X_JUO?Ncnu2XZzGfiLmzVpRt;;9h%5CvQnZhpgZb809Wu>98S8f?B-NIftqUE5|Ca5>RLAa)BkTUT9e~TUJ{fD_0f~tculyPjS&)?jQp@SkRFlYQ-YF0$6+PYPZD9EtZ_aMl9#~MiK<`m@e{5JlNg}HL@s1dU0DV9UqH>X%-xC<6YiHk0R>bOK;F(7fc)vqTBGv`fU<&H6mZ+|&p2`6;>6ajiW(??XthAB6@&yd(drD0BjSQ(ccG08eib=}Kupn7Ej^rTdVio3DqzN8ejc%@$5Yj^G%S`aW`EUf*NIdJI3gstxnGr<)cjSR{NGvd00l5(u6BN0h-)M}RUdfwEvm9Y4VbMZn^K&<!rm7QErLtK*twr3eQkCSbBUX7`3f1eaGqlY9^pN_{!8M`dAGU*%wcD}Qeu2p(rMtt(6s9%ue^Rbhk`vDA2bJzQ%9j))IYuIWr_x<Kp$pmgz>e+mLE(Zsnd$G?3WCn2|n?M9`oFsGHANvB`4lQf(Kouv9G#B1(o(mcyRSj{M7r~Ct}xaVMOmTiU&)~F-{j%PUCL!e>Mr}kL1z;Ir%wpU?TM1IHm3C;D@CElt)ZsWwaw0T~Ac573vE!AvXZt38lix#7S9U05UHZ?}8>-hPcVJc8`F*fIOb*f7X|tuq;F_XFtBgF?S0AV6{$zHS%9g<-Rv~uon-)+_H??wEW_he6)>^#y0Hc%F5VtK`bDhId&VYC@>aH_pd*>KDn9c#4|S1&`j-JKpLO5G+ypdeyynFv`X4CLRz7P2AxFlK7XCXc}g8_d^%JF@$R894Wt<{$zzRz_O4Pg-XW&5PT}rIhT3%wBm|hgdS?+#v2ATKp_N+I5P@3aO{#dXe-AsKJhVsRsI%MlXti*d{L%s-nwzuIW{)Z9MOxpnxOp4N#5QnY2UQh+nZan*b6^DB3z4id#Ay`Bb1w8~da!WkrNt29#0!E0WFur{3db632(U>m-Z)TovwapO$yLR)o@<RVS$on_#gCd}ESOqkl-VtWRM;N$2uxZiQFM&r%uOJ>)q4Xp0)Xe+wXqk}oW(ier=e#7Ct+e3Bk`6;9Yw+nY&>oD+=&I!p-#>{zefK3O{8*^`cScSLfGDy^CnT3ni|w@l|yLt*ds?Rlo(N1^sUSEs+UA94`nwt`zg!`m220pB><;xu<vSZ5*$RCFeQwdNSUUWkbwiMM1Y}^d#-RVKU#hgN5WhXT1~{h6Rks3xppjzeoGjuUO51l<0T0aDC&^biXnzK6y5>?Pf!0QpY{|bq?v%?+t&M)#X|q#kMG42xom6H0{;koje7Tl2DJt-%sV4M@nef#W9ihJ2(t3|gV#lbgK(kBLVdrE4FwqS|3)9BRip<>Viq)bzf2h-BnC5Lu~f^<>vD0SJ>y6OFNy(L2hjcfkHjw2pztQlIKS}`Y4HEhF>xJM@rRx)O=`+1qkyQ{p&?rAvO+SHT0U$P+FzarJS55TVy1OP06tH2UFN#2-{>8f+7$`r4$!zp@=30>A^b-PW_kuZg9oaTV(tjcTv4=zZ)@0>Gv^06W7a(}S;zk1G(%`3?vTBFK6MTLdeQ}alZ&R<K?u?9-Any&Yhwryw#bZoBLkg^{<??@c@or*6l=sB1M^F}Qu?xsvOMcyezyA!HOkZi<C9F@@9T;w92-8qk+WKj+UhzB_}4!p0fMD7B;X=cAWVQ{B}WIcM0Zn%o6b-XH4S|+Wqn1GWXpc>xu{cOX34a0qS$o-<}svNbyegPt{A{j{b`*9M~A$?WYjl}n`Mj(sPI<8mPm}7F#{F7t}ye|tC6d|#0(BQw-RabJIOdmotYFDKFK5~;HuCj%0K~<8>$AiwXy`_xbA=)>HXLrU56lLILWud#z?0^3&`$%XT3Rv!2at?-e*8j;oKuM%n^1z1#?r%;H%o<dRqD{3lv{$k(Ir6Zr64GMMc4Ojx5p-K@~IffJZUdhG!lWtP7rNx)zVh)$CnXLouiDFY|!G2rCUT)46l$U`Ye-hA#lx=zpgh!J!OrYM$fKQuSCt)e2xWPsKtpM_mM7wVDCTHy1p~2er>!#XU<{q7%g%AKy!3{^EIo<(AyMW_<$LY;*d=D@n;?SmUT9+R?bPVJQjbFb&Xe8+g|Mg~NzrUpz1e=@Aw1wBcLPMg5pr4A`iK>>Hd!{d&q9K@7A3OV;OShQMzDzZDzz*0v^+{dk>Qg_=Nuzjd7vD2KD^Xa%?;v&t8c<_D2~s2cnbx93Uew7JBHnBo<d7sZ({UA`%CRRRe%)-DiI7u3T@8{GbyRi8}EkYwN?QY&9Lf&z93mE<L|c18OZ8|c7GIv|qV4e;xI+<LLh_`apFO*Ec0u>3iWkt5i_#^!G91iivXx%i0r^T6nKj!`AVlOV~6!N#vd>{%5R-T=>=D>2yPSKFcfg>lF5IXlACjuE(R>~Pw8_)`)qtQnUQ+oyTbj}eB84CH0$4P)!NMe<{@$sg6xMY&0#rjP(n0>LRr6t0oHq(JCG?1#ab=A|aU(bNqTnoo2gtxI@F>ah@7^25wgG3sh5Km93_K_;DOJRLW(o2p0NaQ%`vYW}2kZs=AfeLWViqfkK?YL9<-RCB%wM$d6B#cU{qI68mE(ybB_RJWt$kl%;4)}y8_oK<X{g{w=0&dCiZttm#u?p5bz1=`G<Zo4!je2Q?;=8*8NF=>VJNCiz9&No8Pn70pk>}yyBWt2eZV*h2NW4LRPf;^{GgKT4z<d$|H%~0mr(TJQFqG%8g1C61+nw^TYradoPxkV*8Qu*5c1jd=NR=F>uWG#LGP+(xSFs1qq9KRuY_jmRi<B{CA`{wO`x_AzwtQv`k_3YSNa3ukO8<r~A;=UMXalD79<2z<jSwOzlTDYN@lQ~@ga2RM!2qEeQCrTPVK^h4z%_i3#wND;YsCBeJ?L^R{tu9j~xb7{X(N!&BC@K!r^H6FP+|KcT7%!gpl1`CAB284DAkXYXHT6XNSoUOx*9Rk!p>PfCUI7yJncK>&2yl;q(^v>PD<z<{Eocx31xQ$ZWDA8q{3&pIv|IJ9D(*#TM%b2|JG6W5ePZ{Yojp*Eu>{n~*%Gn@d<%#Zu(){p>r8?$ZhiKm=tQoNz!87x2Cje0Hq$uZH|_iT>^+R3H;mL~CT?vFi2$+%k(NmTP5}L*WlxLLUqz!YgCA&tWlMCfJvo*4d#$W?=PrlmMWl;w*#3<S{`JeQLp>W_iOLV(D$nWAqB2ayFg?SLT<Jd0GS#sYc)OTmszBH6<C2q^uHhkPKe6LzWB;8`jf07L08wTUENK(+T2eeYXD&m4mM+){yxoL<t_o80WvspzVj>41O)PZ6nN2vf-y=E6Yc``G{b%4M0+K10ZG5QeYx$xAe{*`@O^8a887n6->Zcg~#<mgJq{ids1N(+j1YIX9`OhOjy(M240iV}<09^w5-}vNKK&q#V{J{R}fE<B2&f~K=!41tZd6L`QAjFmu0~N0j$Jri?k&Et*?@eANkG>N(@c-v&Ke)~tr;lNhYTsjkRVQ3{ph-_p58gJe9Crpy4=ur=q#T?4o2zb4UD{cEBXgnpi5Q_W12j<*aSGtN-ZqCwK+VBg%ryYuH2Y5E<ef<QY}W1H%qhjR4-Jw)8&D+@csOFxXYG^HWH`WM&mqZeH|A4|Ym?av_V9o%|325zp>%iTS4>MJ2po{BESyhoM}Dt){6_pAP<5gu=pVmt^-l=SCG2i3MedwDSxs9W?v%vc%Qjm6zgxh}1{~UqGu<Kwve(zi1MhFnw39FoO#QApMKGzk0k{W?dK>v);ak?hgo76BqMgJ7jrTB|r-jZAZ$Hrh7y(F$HO0|r16bL2NH!#ZD(iCl<9{9z^1u{hJDY&*GXu9k<F~kZ^so{wO5M?;H>hWmTi;-Fv?*BxchG-?3(~Xx*g%NVirzwJ{f3SW!oj+(6i)#EuyVS-jCOVVS8;v7&J|)G(nN)tVBprSnJ6821fG5`si%$~?V$O`lKOpjQcGjQ^c);h$l#X>Jr5O~$WEg_kO1@$54RTe)C&oz;C}At+Fj5Di>u<f5C0cZ_@mXlNPy2XXLG>Q7{PcLYZD9MUI_Ls-owp>m0;htS}7rWPF=lr1dv;(mS2#gOx#ztc<pw}4nARO7bxp56{OVcwg9_Dy#-{>)w$Jk!cEBvWlf7%D32FWcMX<4K(4j(_oD*edWN21*WZuTF$ww;+3abqM8y^=DdBC3ggZevc1#5s@`AQVVvrKGe&h=%cT(dw%H5lattod~r1CRI+F33>u@W<|STM;<l*6i^vI3MWi^U40y#6l6>&%*bj|sLU$YKSNm}7P1-Y`6L_IZshFRxKC)`~w*i3V><5jgT%<eW*6B@0A$=^D=FVetjjYe)#CUZv3B0VE3_a%<*8*5$Zc&}F?J@Nr~v92M}-rYni8ZuusQHbA~qQ4E5mEXU<DSR6g3R)s4aBsUnGg*(=0(}K!!Con)+W{7b&j}Q#qA)D~OoVaqWdyA^Zc)!0*=i6^b`MrSZ89@|LbYs`ZJ!!6)AKl+|wH}LG=;sdn1GWLeB}n4S9j29RBnVW8iM+<tDc8Dnnfb{LtY*n+e>rrIkU?BFW-DdoHN+kL4;+yV;cuRlm_TwE+m<o*Q^QW|GpXotEilqBi~6CT`h5#<m+5%=TE_O>XGTab87O{Hd)@0NPm@>w^(jRxo@PMeh$+}8om_VCH)W17X1LVp0b|t9OKE|r8bK(j=Kfw*@ijWP?~<cit(AiTj+@kVH^N4Pe8Lf*Q}xD3(GBjId$?xbHeX(gu2B2Fsq?GyyZCDTaD7US<y6i!JZLMHng!+I`$NQZ{k*YLxiqmTj7R`0wsVnK`9)y}xPFTAWEEVbl(O?jd^G1c*6K&lxj1vFi#L}o0ezKX`}1Dw8&h&2LGW~RC|xsVs-Q&470{%3o#L_M|0PwNH?9?$IZYNs*s>}9fhv*_5tjOS19njZ1dBfpM<d6Jy*lE6kRd*TS=Eq8&`VL$;31Jy7^)aS?TTQ7^-Z(&5`6?$-$M;i>Yo}+2V5L_Yr#4cQpS}k#;Hmi*fZ51b_e|0|B)GXO*M-M<|8E3k+e|=co1u{ISM8gBLhRyOvs?)rS{k=j?2es%^ho=F{9qXXVfHL6M>$GI0_U};=^8^GNRVSF3p^_0@<UD^*y(na1>GJcIu~R9aS#Y^PF&4BciP7ICzo-*9LYDay5W5k9wIfKp(S^mnw4Q;$L#}Nj$vO&bpd+J#LnmWy9lXN!T4UoQ&w{C3Iy>hNWBRY74J`jktq{X`EjL$dd$6Q})>$v}cIo_)$Mw)4)SI<&_7m#hpEAm7LkMS7j(M845TSAg<?KqC*>!MrHnIs4)t@ewN4Ut2yk90U}xAD_riU7jEIiuY^LlbwJkr&}w#pdtM6@@$tWI-JxeEein(wfzs29U%GJ5&NhaEFp6CMI@eC|E)9}btFPxfRt@8;OKTKrVT&+~II(v(B>p~U@|SN{-w-Qn-KeH!JyTP)z@Ri_nlJh8!2dMl$e!~Gw-QeX!GH-Tk&A73%9V<Uy97aBNQxh5U5i5J)koI5vl&ubIKGZTc5m~Xj(lc94Rz%<CTa>B%(sG0pbTj3q$i;W1xrF1S~tNG=dv)754wO_2>Q%x7IwA4Z2(2mqGyKH4;`w9LGWbK#ifQ83n5;xC^%5Ci77Tf5m?<Va^e==2PBy6iiDlG(cTx-?;;WsVd$oYfICE*0KwCG&T?(NKqzNl09U=ToZKgIuE7++Zs)ufa+L5);3WM`LcM#8vROHg4dxb3Atd#<bx6yelChi|Z;s7XND6A(k;^a@P-fUPnY%De7`$)gLwr>aaK~AM-$JUG4f-US>h=diRx0K6k>+zs_;8c#nNSCkl;dm~|As-!(#jTBzMD~z5>6pM@onWrC$5%;*^A<qgAm==#xughWWi&yLRw;OEjfJYvy?bG3)R;ZXQI>y+y;x?UTCHYJpb1OUrqTviSle`7W`XF(!1VxFv<d1Cvn5!h+~)FroW(;vs+VW>g!ywp8K4T8o7`=5_w8`AC_c4CUtKn8fI}s)7>~1a5>dTbZ;Ce>v3@@wjN<XfqHz%0$8Vv5)#J2t;eON2nx1}))1rrTL8s`ee6lQK(frjL!b)A(dY+IbMAzw9&6E+L@Bv*hSrG%$f`5l+LI{)53D@|@i}J8)oqw4P<TPFJFn)*(^|V?7M3#Qg)SU3#F0kQU0&b<CCQ!{4ycTpljT5m`?%=C=4Q6Si;${ret@YTrJr^sW#z{;c6<7&U_V-$?4~6U4MFW$Tq_gcxCF^UYV%+-r`!@^4SvF|&M;Y2I^YQkXl!C+Po9yYO**rzgXe&TvVMY?zaGhEk5Ux0w{G;n4!E4V$hn4oplA=bRx7bT0UYt|$@agHZQ`fS4wW6LOqV0FbsG(+CD&kgiw!|rW*6lF)iXzwHilA-G`^&^l#Gcau#4+9zS`G#4qt`%#p4_-CD)Mkbyu${Ym4?a&5Px3E|Zp!HITq73ok@0eO#3Ir;bXpsow-{toN3_s>zH2;bZ`9;_?MPal%p2Z!2Plpfe{MF&1TxuAnj^r^(#6zAyh$AaqA+*rSt*4@8CKBao4QaTR53LC&AF0Y%YoT1H6s7&c+8&va|!wr>CV_gnd2^!te@#rSZb&xTG<KoI5zil%Js`MnarZxNaJ70XN9`FUq*lSE1?)IUOo8IDFq5u1ol!b`Y4GFE`X`)!DI@J`U?SK)KJbZLh&s0L`Lfb3KrB!~oe$3M0XCEc*(??ssYexhNt@>!63CotSL8Sd)_*lViA7Z~xx1cnKsZ?s^LMeX-uyze9^WtW1hZq<;R(pbZQ#?Gvrv-zg0(_n(ppC=^jUwuNgx#nr^AIl;aNdqJ+;(!hs>T6x<LLw2a?gG|`7m80DA!e*<%fh*Rm8WzLWutauT}xYcIQ07FEhj)PC6kma%qk7f^s2x}Z%;U$SM*I^Zw`cpwWe2pVbXT5L~VD1FexC4+8~?fFls%N*C8+et7~9<IOE#py|^%j@+2fim7;Ob7-V6s?=|kl+Xb)F=EyG0Fb3hf*felU=>^3bmufsW{X&b4(h{5e*h(<We;&4`Sz?Xk3Q8k7q_dg#z1s<ks_w|tq3pxM*)+1Z0jpRs_9OYKrR?zLU^_W}b!q#*)o@XsYOfXXX5eN#$e`nyfUZ0jh@k2yJINS8wee!yTyJl-k1qP&O@wLE96Xg;&jV-Gc`i7uN2#X0NSEDC=J%(Kn!>-64~9W8wo7{tx+XmA5yehJvTa+|VGK77mhUuemdVNhLsNKS518eDK`7{czHaeI1lkVOQaHN!(laINypx9ov_j2vs_zOIW9HUw@|?c?WM&l)&~Lsf=PIsDU8L^pdFi)!CcP5zrinNUy&vUWO#;N`3^i2BOA0dsEt#<b&6qJrNgAU}u{c^64Ky%*Rjy?Gv+?nyh#}YeG{5kj)idYIRPDps0o@Y;x?{i%DR4_t==}f3)n^dIVzkvlxe-DJY`;Jg1+oTACMl&%i5z>S6kMso{X*dY#{j?pe`T|7LqWT2*1eSBjZwPN;WovnW-Jz4xnAv&v6Gmp#4TQawQx{W@fW?IHI3JzC)w<IQ--Wbx5`ee8?vKcvoR(UY5ikNXGp)UxZ)D$@%-*?8Vwf8C^RJW3<<-un$?Dwn6`aIXQhIskeFf(86jppp1Ecci>1;HY^`?FAf#JWx=4wcuhf0es40yaS@r&vXy`!!1;nr*f(jH07yuv;10WzAXh2xVAOl1~nP7220tN-Vifn$(iR$c@M(1Xh#%CE(H$*)Kp*8`&8G$%@J14-y!vo?$0t+A@K`lM$cvh|(Bv4Ul=<a$&(H$5T4m6%3v({Z*$FIyh^LSmk5-GyLA{XnFW2u%YB`R2T%JM1flp~k_1<ziV`5Rr4QRRwzrL4?M`25|IrNOg1V8pe!#2XTdavCpDE*qUzyya^r5?Zy2>M|X4cC4Sz>ojlUbB~ZDowqk7YkkWfSaUXAMg|(M<35^H(!z4fZT)y<=a;E1hGIyZCr!=j@Tt3x7Ztn3DH09FD-RN}vvRRx?o^|emCQA7q(pT!sASR({@w7bT+fg%-=Q31f5MVW9&;tw7RsT^QFcnwF}V$Fj+#;VkF4m4R@cj-PSIyb`Ds}1a;~b1@Tj<HmB-qs>`s%6kEEK+_N!7h2RRdeCMsFfr%PKeSC>b391W^z;m7W@qG@6cu_<V{a(&dS9F^z-i;2V&pDguhPTs9jshHDaYnpB#k!7*UPRI4mC<hglc61E;P@dJ)m{~@6HkVzK$4P&O(s#chTe)pgr}-)?RhdgPl*hwTR_^NohyflTX7YiC0RaRIiINb&LX8?NiU$r93IGOS#=~F$F%BFw$m3a!#R9QtpaBK2pinSi0Rs*w<CgkF2(j<d?lk{NcO)4WxNyj;tEtz<`nz$2pX&R&8!G93$dLx?$M^L#?gnMapeoB57o6s&>WZjl$VI~O(MKzx7>7Z-GpEW;Uv@`#Ce!2mba-x!rMXhg*z#y)#M98-KGxP54HmhW$8x#7D(y15WfEo+@A9Sf<lAl5sU%Tr?wH5UsLj}hzoX)NWHV|d=y|hG8_%k!bfUHbjQOb4)~vA-asU9cu>cGXBum5bpiq>fh#{yw^k7F7l@$h%gNgxhAv6ku1wa4_FaVBl9EKqrf{2AUh6Vu2f;aym?T`2gX43`J0U2f5E#YO5416bp1nC$SBVtEhf@6>WF7-HW&wcw4yAxKR-N(vUfb$aNk<G&-J2ifQ_`#>YaaR={Q-{|Q^EdJ?^{~$0NFU`0f~e7mjh&<O`rOsLe5Fvd{!-VW1BV`h{-(XL+h5*!4eR!Rl>-BB-{Heo`6Lr+X`hI!<eB{g>`sb!o+eF2j?Nmwd`MnmGPVZFT6Mk^)BJh7)^nj1FgRllS`A6)08nwLt5xGZRekC$KU>7roL<#A!jM-%Z(?FSxZM^5OwjXL_+gJQ2;MmLHvsD0t#V%K^C9`8$dH9ji6S)Z64pXcaAKGeZVP>jpD`?}``VdIq7vo0i3J5^HhlCjd-Gb1QU6U#jSO3A@Pwuxn8bM-sf$__89Ts*J2C0~4THQQ5Y$fMu-8s4uZQhQADc$))T_-d1?|})RxClEnYe~r8X_DaI@DdzpT`4^i(HynD1dv!yrTkLf>VHtceEWFO6AvVKB)_YD8%{vMKi)GmE-;0Z&ox2ggpo)^zr!_Mj*;zp)2g8)k1I$drjeWXa12TubMRijFD!iUX8eAD%HeNY^GN-lz<Cdo>U!7f7<b!yI8fLbM`-hHo*E@Wh%H%tV1PiJguAMpeP=0$uv?^^t<H`&!Z0xYF14|x!kqG(1N0qZr8%P-p@=c)r9-3u77fZq@x|(qI+JGRy!8c#0JugH}+ed)m4OHxidtTmdwh1LD1xw-b-fcRDxqt0kE7cNk^sd>3+Y8Vw6DX{w}4eo*mu7Ji?Jwqfyq_+H+93QT}13vIjOBDc@HO1owk-cMZ>yv9&n$YyooUi|Jtd|MPRgr`g+1eg+B3k6Hg-fSb&=PYOzc90<_Wi5|GYYU>G`At&cg3eG2Cw1&~_nK#8ERk#_<5Kf-m`k@)0d=b6DTgvRU2!da(YJW|IdDCE3Y4(G2#7V%U+?}l~5u_+#cO@W22}|OAbg-2BOm6~<;N!~~;E&D{{TQ$vB}n*Snnyr&8`|1t%~~{^qj8wXVo2#_*gLW1WH@O%n?o_0?Kq?k<8!#X_ASu+8``4RQM)m;b~dY$?`zVSe5nB^=~5d+5g5}!F=X4YI~Y}NTVwg`=mocAz}|%tF_&76vGUx&o;Zh#O~w_|MuYQsY=bjQW*OvDM%f`)nR6+wW&p3ek=2jw%tXzYf{C*wr?~wOB5YB5W!^N(?|oH3Tdtb>ia&wGGLF$9t3VJIho?vdN4%3y*EAI(Fz-Bq+-1OVKe`M^0I+)8L}nkHQ39Clctsi9PUJMbL-_9G9c5UF<?aVDm=Flard*DAi0nh^Y~tm_4sEocv+8~~+_j6aEY400r+g3^vAu`*J^rRH_SYN6pY8o31(l6tSF+Q5VVUd5<{2wr198?W(y>ZTN@M-izc&~(6-g$m=<S|$I|<SY=}y`YiQbXnSn@|2APf9ts}RMy)G)=^vR5{XADp<b<;kYK_OQvsJ5AZ7^g08J&TZrIgsae3t~+jx+@s2KlrUd_pbStng$D3U5`!4FkWejZ)riv#(Qik_1r$dABw{rwGefQZ6PU21>>PoD!v*7`Um#k`P_Y{<(E7vIfkogbh~eZ3Q^W|bYHU%sFvnr`gqI#jGvg5TbP(z&j3|Mk`j2JUQJD3?^VNH}2>B%a(Q{F+2AI=oX=ayqf7W=sk8_P()JerP+Oc=nMy0p)SDuU}%1|}#`rsKWctw8K`3p_yfw4wYM_@#OXl0BzlyYRB4qdQBe_s?O@*|{%0M*`*-nY$EN;r@xewd;JqS{5rjYBUtJLlb4q?#-5oEBskgcQu;#z0Dl8h+2#>lqypT9PeSPp`rch~wsSM<3^`hEOO$W!OdE704j@$|()UPK52&!|1m|sp>jV1>LkR;1FMd_4$|+m07o;Xhzp5I%I<dNdT3R!N4@S&kVfKyflq-d&Zi-{Fr{GD}^jLVw!{R%$dxTee*cTyyRsx`vS!3re)2iSSlRdPH)~sY>=Cv$5tRmRFV}Z&X3iD_L6>ktS_!1COWDyqQYf_uz%&}T*%G`hf)UHwYPt~x@y@5%L!oQl_K9zBxje6`Wc%#um9ZbcSroG=Yw6-bHT=2`O|hh7pcamzF`wcgGP{XL25C+NsCXe_VM}jL}7OHttXTEY12YZ>ZaXvspNzr5dFUqN&i687ciIf9@f6lwPk1>x3+izty&(P_`)E$!GUFfM_=XIm7j^MBbeD(G;ae@OBRCddHQYe)JsS=7mN`ezF77UEZ;hh5vKnn4fHn6#GyFYD(Xk2R_<(G=OD&UoB-JrJtx&v4Z7N0C;6O@Rw15PbnTJSF|0?*vwCL07t%E7l8(j=$b|kqiN<kpuX0Q!(8%tC#_LAg?F<t2Cg^jsFo`tQ0Yr>&y>+CU5qToEnAMzXqyYuu5OTknjaoKmTx&;ZuB}P1VH#q(p;-1<!(NmbHugzN#PG&0Y>oIRCHO&mWb7rpkPn0Lk!1$@+-a}VeRW<sIFS(UaA*-5l$v%n#iGDghs;I*vJbXsC^+pIplv3*2eESRcV$~4WXDQ;(ELLND;dj4=8ucvJD+i0(A>zQ;7$MH68&Xiy;?P$E=QtcnY1$UNv|mAR2R)R*ND+v8CcASCCh%u<foKi+KD;a_oO>Z3kl$hLcgQO{;dGJAPBOVbes~6qRlpeioETcg_V0pzX&l$3O$En_)_`>zDs<ay-dKRB_(*6<w)(kv18nodnqi^KJ}N4vv&n?vxgRL!KE=Xq~EUQX)Pezzx@DJl<?TXecT{}pqIW-f66HVw@lywQQxFYWD|T-s1I&SnH;BGVW>nHEtQMB@kp`>U-KQ6u&2!%-R5mSu)5_XAI%W*t5k@#o}JXq8oK|5)^bWfUQkL6JwPDJL3e{YNd0WkRQ-kGIl4PSt4h!%gp9z_j<L|{BB^k?40j%qrdCnOtGbSQL2U;-(pZkwjj}5RlUGLC^v*-+5w-TKzZj0w&0)R^JiY{uCaR>2;1!29FRr~SwzLTG^9mN}G#wNc5`ZdI5q1+u1E$RZ;3CE$5w4S#YEaA1`rm&nkfSi;6(xhwGlXkxns3IG8nT;NZ@Ec`+KjqLlxzmQJi-Q9v+(e+Dy5Z%EWU+uXD(bhD!NxmS<#6q9p@Eru2kI3#0^FpWJT!Q7wYDMKLwb*Pw4@e5c@Co4ud==!b=2(UbANMGIA^)!Ue1eXtuoK?z%w>KaEs|SeHzIKZXZXAd36&%xP-O9?v6znX3c_gR;{{+0Xd<IG3igC_KewMbccl%R}e*tGOvv9W(?zN3Iu?wSjDA%YSZ6K*bKcZ^1G9>G<|4K;tEQFDcHFqZ-xGvUoF^m->cqJm&cj_$D_<Tq$D-w0o=zbspCn=_{PG9ugF(Hc6xXz`CB$c*s$I26Qa{*|=oeaIY*RgQaZgJ&hG!!xAV0jkJo&7{4tmHU<X$T;9kdz5mD+6dngrO?GYSU``NjK|L3KrSAl0)(vQ+nl4<Nnvk&_DU@^L>Nvf;^8y@-@i9NiEmi`@Jq1bkgBxDKNjX}AVL9|ifbeSR+6>r6`&uM(OU55iiMn#C=P#KVmMOV~V5z8;P1Prv*wb0917%zzsO2E<o@I`Z)JYloY^MC-Bhv=~c3<0pm)M>&UQkTlQMRdGW`V_<{AkU~IweP9gxwGLR8$EPoPpWcyPyhgY`{I>rI}5c&pVsezctT+Ri<y2kxC!S<zDdR89P6h>5obZTUlnk8eLkDoaHGp2uNJ7z#FH}Ar29C=<qkqHp7ab`<`X{H!QzeO9K#RYPDbH4>E5C6o5*2#WZU0!}vfOLq>wIjwu)Kx&D`dLs25b&Z*CLUs71T8WsC)Eb(87<_ci6n&35uB|xTxBox-g(G{aj4FEvAl4Jsf8(8I`jGpuJj8(b46eU`HFA_{-v*?%K$<P$#_JqZVe3u|QMOu-wD%yV4k(~;|aWU!oaIaA9Rg*tx=a_BcZU+z9py(YtWRg;KQJwoEXx*MFDJ@I9jG77r2LU@TqdCDSry1f<M)o-Q$SB(I=|R2FWVGGY9)`P7%>LNa#`vRk`Iofd3eukoJX<c!5_oe~4G@C$?}{EhEs1Rvgf+-)%8_LsffLb*fW{1fI3*e&=Y9}va`G4?KqTE3imqfXm{cnor%JR<0bru<u_y$t*g^dOITvtuFvRd>Jb49#B|JREYY<BHxjQ-VaGZ;g+=ivS<JJmhOmXaR@e?5Uu)m)>CcqB?snNEHb+8W_)ZIZQK_BNj;!i6P&WD@YGGj|zo<7n^udjdnNV#eFlqxEippn|-F%F2lt^vnbz&1cJT1)}8HEPPtz3Ya@%*0cwxa)Jo>$@W|;k#^cX4Ypxu5T+SuKD|1o=2Y<XZ=9PM!XbT^6N0tG+cp~(@Jt`!ce0NwOB{E3ksrU#EbTM2=xv?9MKiY`6DGP?1`OUGUFS|CpDL5-VM#nl-oU_x1l3J3uQh14_ST;AW(Y23#<*?HG;yAs(kQ4c|+uvUvyj$Q=5(Q66~VbEf%J(62riKg9RTL4{ERjC$zD-qx^O&)g7MT01~4pFr#YvS*Wc27F0_qv8}&W{%vZJ=^^eO@v032ml|y}I4Fm$0YabfV|WfZq^M;Ptve@4NB9#k9=LVD4y2m$l0@HH+><<+*P88EV~11zc^6-?8<~b*`Yeiwg4e}(lL}h7S*Vefbt&k1CUR}92W+`A>}d8x)?>!{B4MqCtTg51m<?^E)mMht!j@(k({?NFrTfOj#Rm|V3U47a)_jrEQ3OuU98D1>YNr(_y$&)2o~6=<131p7lc8Ht67LfZb9Mbn?QN-xbPRT!QXQIG;hd~PDicO^dJl-#@s*J+T`by3`?Z?}NG=mgJY*nC`H9VG0hke>1qBG#Sp4GacB>KjG-^Yd-8^L99C%*+ahe`|Tqa%pYwdp@>!BXFwLcOmd`QICI}+qM5Vej5elU2ba72`DV`K23vSc)mTuU@^3^36StRIEb4I5siQ!X{>N}wjJq*#l<)bW$YDC1pk(na>AWCu;|in?%rfaSFCvC<B=z*Y_sU=`C{MEcM#?q?G$&SGU3$fB-ygy|+h6flXA;$`jDj;h9^Uyu*Glo}CBYF8U`Q!FM@p`>D=c*6h%iP}D4RXra9hOktRc=~MSPFE-GN7qKQa$n4=1KQ0pIW7RyoscsEg&QK2rd@NswM@?e{Cc*1rR;MW5Z1}k0Bzy3|I?VkO@CQTX$`M3@5<OK6#@OgS$=1Cam!SoLUzfy;}cnePw)a`d$?VtRWB$lJYN6~P?3fTY35khGdn9B8OtDoAeE!6;8z@T@Px`rBO0D?#@B$rRERE+=z-0FAWc0F*9HA;yM@fYufN$N04sK79e{V^3HA4QZV|MbpgH}{o#*YI3j_2V)0@-x%4Cl>@B!@yqab$~ENS!w2S1;Zv+A$3YJM^q3$pM~^_;*a6=s$S0vO=i=OFH|JrE&~;KAcG#UV4ouzK(^R&7JSF({uQ*7BdQR;i~4r*vm!8<GdlY=?rCn+RJf<-{Q61?&XP`g$5{qWUZlaEuEIa|JW}iALEV(+F=iMhXo7zpl@OIAFO>T41e%Zb*-7Q6&5D^*Aopc*D|ZROH@_Y5VMUtS!^`#K$UM@P6zE_YFK>>VVh}^fjy18EGV(MK=(`wM2W3mD1P%&_}kadW~&JV@2IC^yWW4%^fpn2Jr77k9j0&k|T)m{$#GU6;1~F<*f_rw<|ce-Gc#gZSx;ib1$RQmf4$7_C=sEYVLLaF*HSuJXQd@=FkgENu&roMytbbo|9v9Is$Snpzwv8PR_r<=^MK$OIyPcbT0`@LM=(zVoinXHh9vP7U^;hdfsiLWj2inf2p3mM(*O@TA&WyQ>C3kt6O^<5Dcp~j2G8>W~*eG;R)EBpy;<IWgc(+&}Bifp67bbj0V*gjbKedH0su{fS^(W<drjRlha?MU0CbEM2o2(ghL*)4ai^E0F%Ckt5kVt_RPo*#l|M;44acMYk&Ow?X(c)%|t;}(WR4QEf?Ykg5MRl$pp<+whE;sjQEQrZ&^ZI74nntm>{ms;|b78amqh=;}O8{2lD1{2N=rgAKf%x&*<el4k5W_(wQU=1<u6ZLVn<8+9+{@X+M3$^)}D9b#EY-FLo;DU^}W#K2|N!%cmJV|Kt(oVK)AcU^Hx@1UkwJXK0;SeaCmR)hFevWJ49lhmhJ{x84g#I#85KhW5ddHi=ad&BkbcOT;AddYZp^5y$mdviF5uW#Q*x1jwK!Pw8lxOMSH6{rEL3g!e!Cce!qv4pm9V1pM2(-goq?ls!|m031J!ARD^AMR9vd4~q9}%xAQl-lBszjk4M2s?rB7(=tw5XCTn$U{A8oy`_KB>YdHr5e#{)Y0{(Nt|)b#k_GSBe1_<GQT64ZMzPKr8nO-VcKT`%RQ-FE2s8lkr@%h#SwlrmI5#RPsBv8dr_U2HmewFc79#S?$Q>cvV#f^EFxHu6+qu*XX}oCJa4zUA_%qb2P<A0kr+Q9FB;Vtip>H~esaGp1ecKAp%qog+)Pm<~g5o*Ivjh&~;n@ZP8z5a^Nk!HchSucYD>4FG4^3~?)mM}@04b!l>5!<b;!%qR37LQx$Up^)AT;4=CMLRc@d~~<^6x~?ie7R0R=_e<>#-#&R&}pP8Q_Mn8W>)o>b4E`2ef6^fgSYg_{R7|G_ICjN95_Hs41d!!wNG*MTyK0B}x7mK;DFtaWjV!auNUyDc8sXQYXY67o>xPyRgFTSmPUWeJePUsq8+j$Lg!;Cnw7PZ0V2dMh$1G7XHj#IRKXt0txY))e`G<GH2a=!)RR=zLyW#77`NC7CX11CS}xsVzY12tGB<;Yu8DV`ueyBRFU&;^Jnm+>yotin`AXufeYK$(}F){`V`jkx}QVpRyRxalIA(K->eRz*OU+L;>EASiLGD&SxRORS+&fe9T?D6Mj?te3G+y)3e5GR+8V9+IWn*kR&P+`7p1<XUm&bi5{oG|0PYUW_o@g`3ne8xLHg6FM`Gj-33K|_RT*K(<rn8A>C<0xH4Fm|lO2A{RtT-2OZdJrk)X}r?!eJ2ixk~ek)_PDj_L4%qraboFXG92M4L=WabFqz0{PkNica$4Da?y{Kt^=xiP;psNC(`dNpT_+%Mcj#pOW-+3z0VZlZ9hap#*0*1|Y|As)B8KY^89LhPB{4!HI<ko03_C)F8VuUsN2&K5P)SEhj(Ye5j``zYvkfXlYNd?Oj^zs49nwthY|ZEr$I+g)W%z#2xB&uyhIIf;S8Zx(_ua@@&Y3OUWuOqh3Tvx`+ThqalXM?goW8=&+=>sQ}%aGg9m8<gRR=t3^`&#f8i+(Seb^R!bHAa8wOC{8RMTB0v%Z-%)d|7^k#QN+$Z3lVMb~^J1r5xu00=0XxX!^po*2k!<WS02<Qz@+i!EjErC~iIs?h*!0DtFl_$L=!l`uc*zo-M4~|jFPe+$iODvfb|>18r13OcFVgTJE74lx@~Y6SbNKtphtKw`@CWEiH?}nAii#;!zE00b&_FZmNx9uL=z}w{YJ$lbq3sw6hW9x|CIMD|s|=!hIu6V#S<<>r7$px7*@c`%TG*$zm`o~{A>%1k@A>l8!+(6?3l3Q$1P=0W*M^gmRvM07{tko2-qx+6J-)4M(GnnErUk~OT@ltBj3n?#lavU?(8?y!rJ>1We#{T7$~lwynBR#<{6hJEgxs@<hq|Q_c&IZ}ex6U$So$Jw17y&T3&V<N1VdUzhPHdKsbt_Ed*c#Zt%k&Y4+gH{9FNs!)A2A(g{p2OpUNx4d*pP+%!buB4h@thJIKyQVxTwcBP2|f1v%Q)OwRqesYt0nUJ!90{lzk7(nFrZb9u2KF3w>PGQnaPs#2`!{PTRFb(v*Fl{k01gc&)w%tW`f0Xris?qo~x(#vSfa8lcvr7ci^D;=A&F_fvZ3(B)G-x(T&lIk4Ib_b)HdA>~Wh+?a-dR6McPX-O+6{M@}+zZcM!W=0;nVFb4C9T-ao)J>k0o}C;%!F)Gkc`h{jwsM^-694_zK@h5X4SnBm6(j}&O*^X>##D!Ilhl<!9nSax6Gf=fGkW~dAxp-UXrf)U(vaEYKsP7knD&M=O${yi}&e4dgf7cf<rVWrLlD*+3+fY;|S55m#L|M@kI_S$Lv3eG8l)$0ChbBpF#-UAbmE4h($(|Ut$>Kp?0cXhvU>NtbZwumGSY5PrQE*Vy~5u27re6M|LoMqs%%bqA<l_gRn_-6~d}9nt8kqo6J8-)9k$D^k^dBV}YO8X(S(C_mKiwWwD=b^YipGix761-35wg@Ymv!qD5I@L?!p+z*t%^PCx-BBig?_sdd1-;nf!ohwOD@ey1>$a9^ZX)tBy22lv*d2@-ntU8~qhpYk${fl$8gGyqsg_RNwHSxn`Dkl>q@)k`yuDzh_y8Xl@Zy-KJF=)*rXHb{u-TaYBsqKyoA9F+A0-hJ7=_)zs$6@QJ?Fs%{L;I|OP3io(OvFcQq8_QGkr;Y+jIu6|@7C^Ct#~=O$u*s&q5ByUM07!(YA9_kpxKAW>4e7yEj=l-uJB#4=lya8YO64P|j_4{D!xeuOeW=(<R>(?rg!icpndkR51Df*zlnW=g3iZn$Z1Di4=~avPUV%l(#R)Z2iwb00O80zr;&X5Oy_{d>n!dVb=X)5`+2|6<=52>~3{koaC6_3BBjqjb1^|_e!5Efzr%@*t0-X--{;Dd64Nib5%Kc6D>!bxX%~$CDu5=5p#!fo%Le{y71H$=bk6)hs@IwooE~^}(gUME?5vX(ETuG1B`@Z6~EJh3PAf;{0?a+Ew9=e|8h>DXQl9=RL0am`7<^wfYM7}rAgAIj?t(=e?if7~M4c(Xjjf3@bw4Rud4>tv^I18G5S$qj@sDC8nKAWyaP(F#wHSWgJ=0@Bi1ayK-eJJMUGC-5)j_>Q|Jh2R^Va+(qm$<ke@CToHM?XW-GG|m<zhy$-+r;duB)(;Cn2UCozZ^@Uf(Tb9+|mAg8plNeKVlSW=lsi7pp-~}^TKYi&U&PAIP<_M-5pS+i#<J%DcqTGIbi_{Bo|B|fs0gttc6Ila8d^RbG{N|dWl=TFn41R)R%`lS7O;}*AK1@vR4U9Wxl-X_DhxmJb28Y_WIDw^HoblXg#L$whn}f;PpWYjp9sk$T`$$T5OPj{#f4F=%n3rPnAP@uoj7XBuyDARVp=5y454L^!Aj+c}AwS37zNl0LFG(&!T*j#qLRIO5>bu<PNo{859FF?h|YLaz%C7I3AD4@C&TnJ{LR28SE)|ha$|?q1(pNfw*R>5#6|u=~V}$=ucy3axsjZG}8TBz<kamTy}|@Yk@7!8?4r(^%~YZUq0QqzoP~i@K7^Ax~ZjUjGDn4vdXH?*SuLOd6B81)|oA>5J%+|>oGTNtAXH?d3z$c{AveA8;lFirUq}F5fb!X)TLorsh~)P>RAyw3}SrMbhfArWX*vW?oxLm5|fU9WEKS+nX(+Ra8kh+IFaqYzPQV+;a<03eMRO$%E4BqPZAsUQ8gFi{wsCSUK9LO+SlI49Ma$35&i-JpyP-TTj@^N($!(E%vr2i!S>--f~u<PpACaI^<ivj<sFs|QIsis`d^h@Z{ljiDym=1TK!&TKH{AsTIk5{-Gs@ANAbFl1>n%k(^4yH<4;aL!v+7#K0+*R*00J@z>q?(phrb?xGH-=AooH$G(E20qd)-m*L~gE_2T%^A83oc=0lm0fP@f`$3jJRib`8g%=4k5OJaC<ESif0xG?@3>{cZMS*+D2SCy_8tdP|IzOulR1K#WWPXrmE)U&?HzU-*Agqx<|s~fa_ACj2$pfawV2K&TN?I%^*vWH>(Q|?LtOFJ|Y&&set+q`N=5^oJ_9yF}KcIj9=jWz{<5^Su&hC+-2d2*M0l39fk6?wFmg2$M|7v5PI1k)Z!I}6%vWBI~#Go{BI=h?>P_eUYaZvBW>7zTU87IZ<bZmJl-0Qcb|@V+e9mfh^vV_)P7Uy8SzV|K?-HAhZw3cq;dFn|x(qM)yA>dLBLU$W(Pk0l%k>IBBoHANvKR^ZMx9@lu{*ThMZ^@R1hQ~3Vc0enA_puPv4RwWnCXhP+ff=F6j#`zRp$li~xeC=BE3{JYF$?ZOay0{{v)sij%",557563),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
for _,q in ipairs({{"Airport",20230},{"Copter",47618},{"Guards",16821},{"Convoy",11461},{"Atlas",25206},{"Heist",44655},{"Showroom",20155},{"Yard",14136},{"Market",33938},{"Gang",35085},{"Perks",14514},{"Aurora",9288},{"Armour",7314},{"Liberty",24394},{"Story",19570},{"Motors",24388},{"Region",57655},{"Dynamics",27658},{"Geometry",149141},{"Coachwork",28461},{"CoachMesh",16032},{"Peds",52607},{"Venues",15809},{"Midtown",99806},{"Shell",10074},{"Wreck",5982},{"Scenery",12130},{"Traffic",89382},{"Mix",24138},{"Display",29408},{"Force",31563},{"Cops",25333},{"Teller",19676},{"Life",49895},{"Hustle",20460},{"Shine",7097},{"Villa",38090},{"Estate",114361},{"Radio",14955},{"Guns",39183},{"Boom",14919},{"Lamps",6068},{"Roll",6068},{"Posts",3230},{"Dents",13927},{"Lock",13270},{"Ride",23753},{"Boutique",45994},{"Arms",92446},{"Skies",13849},{"Motion",13684},{"Photo",22362},{"Opening",3838},{"Moments",5081},{"Water",5644},{"Prompts",10854},{"Radar",10349},{"CabinData",56666},{"Cabin",43780},{"Chase",50296},{"Rivals",3109},{"Career",67473},{"Phone",67502},{"Rise",10341},{"Works",39053},{"Auction",20758},{"RoomsData",44402},{"Rooms",3190}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=all:sub(at,at+q[2]-1) at+=q[2] m.Parent=box MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
guard("homes92",function() 
local V=Vector3.new local X=R.origin local pr=H.profile[me]local Rooms=module("Rooms")local E=H.estate or H.atelier.estate local S=H.atelier.aurora local t0=os.clock()
while not(workspace:FindFirstChild("NYDHall_house")and G.estate)and os.clock()-t0<60 do wait_(.5)end wait_(1)
local ids={"brick","kyoto","duplex","cedar","manor"}local function flat(id)return R.flatBy[({brick="lot72",kyoto="lot58",duplex="lot31"})[id]or id]end
local function solidIn(cf,size,skip)local n=0 local first for _,p in ipairs(workspace:GetPartBoundsInBox(cf,size))do if p.CanCollide and not p:IsDescendantOf(player.Character)and not p:IsA("Seat")then n+=1 first=first or p:GetFullName()end end return n,first end
for _,id in ipairs(ids)do local f=flat(id)assert(f and f.id==id,"no home "..id)
player:SetAttribute("OnFoot",true)G.limbo=false player:SetAttribute("InApartment",id)player:SetAttribute("InParking",false)player.Character:PivotTo(CFrame.new(Rooms.mark(f.room,f.base,"in").Position))live_(1.5)
local model=workspace:FindFirstChild("NYDApartment_"..id)local room=model and model:FindFirstChild("Room_"..f.room)assert(room,"not built "..id)
local ch=player.Character player:SetAttribute("OnFoot",true)me:SetAttribute("Wanted",0)player:SetAttribute("Wanted",0)G.limbo=false
local at=Rooms.mark(f.room,f.base,"in")local hits,what=solidIn(CFrame.new(at.Position),V(2.6,4.6,2.6))assert(hits==0,id..": he arrives inside of "..tostring(what))local hits2,what2=solidIn(CFrame.new(Rooms.mark(f.room,f.base,"bylift").Position),V(2.6,4.6,2.6))assert(hits2==0,id..": from the lift into "..tostring(what2))
player:SetAttribute("InApartment",id)player:SetAttribute("InParking",false)ch:PivotTo(CFrame.new(at.Position))live_(1.6)local t1=os.clock()while(room:GetAttribute("Baked")or 0)==0 and os.clock()-t1<60 do wait_(.5)end
local rp=RaycastParams.new()rp.FilterDescendantsInstances={ch}local floor_=workspace:Raycast(ch.HumanoidRootPart.Position,V(0,-8,0),rp)local seats=0 for _,p in ipairs(model:GetDescendants())do if p:IsA("Seat")then seats+=1 end end
local L=game:GetService("Lighting")report("HOMES92",id,"baked",room:GetAttribute("Baked"),"stands",ch.HumanoidRootPart.Position.Y-f.base.Position.Y,"floor",floor_ and floor_.Instance.Name,"seats",seats,"roof",model:FindFirstChild("ProximityPrompt",true)~=nil,"ambient",math.floor(L.Ambient.R*255+.5),math.floor(L.OutdoorAmbient.R*255+.5),"hour",string.format("%.1f",L.ClockTime))assert((room:GetAttribute("Baked")or 0)>=4 and floor_ and seats>=4)assert(L.Ambient.R>.8,"the room is lit like the street")
do local w_,d_=(f.wide-2)/2,(f.villa and 16 or 20)local open_,seen,queue={},{},{}local function key(a,b)return a*1000+b end local n,all=0,0
for a=math.ceil((-w_+1.4)/2),math.floor((w_-1.4)/2)do for b=math.ceil((-d_+1.6)/2),math.floor((d_-1.6)/2)do local hit=solidIn(f.base*CFrame.new(a*2,2.6,b*2),V(1.7,3.4,1.7))if hit==0 then open_[key(a,b)]={a,b}n+=1 end end end
local q=f.base:PointToObjectSpace(at.Position)local s0=key(math.floor(q.X/2+.5),math.floor(q.Z/2+.5))assert(open_[s0],"the door is shut in")queue={open_[s0]}seen[s0]=true local glass,k=0,1 while queue[k]do local c0=queue[k]k+=1 all+=1 if c0[2]*2<-d_+5 then glass+=1 end for _,o in ipairs({{1,0},{-1,0},{0,1},{0,-1}})do local e=key(c0[1]+o[1],c0[2]+o[2])if open_[e]and not seen[e]then seen[e]=true queue[#queue+1]=open_[e]end end end
local ql=f.base:PointToObjectSpace(Rooms.mark(f.room,f.base,"bylift").Position)local lift=seen[key(math.floor(ql.X/2+.5),math.floor(ql.Z/2+.5))]report("HOMES92",id,"free cells",n,"reached",all,"at the glass",glass,"the lift",lift)assert(all>n*.8 and glass>=6 and lift,"part of the home cannot be reached")end
player:SetAttribute("InApartment",false)live_(.3)assert(L.Ambient.R<.8 or not(player:GetAttribute("InApartment")),"the light of the room stays outside")
local out=(f.door*CFrame.new(0,3.6,-7))ch:PivotTo(out)for _=1,20 do frames(3)task.wait(.05)end local n3,w3=solidIn(out,V(2.6,4.6,2.6))assert(n3==0,id..": outside he stands in "..tostring(w3))
if f.villa then 
local yard=workspace:FindFirstChild("NYDPortal_"..id)assert(yard and yard:FindFirstChild("Room_"..f.outer),"no house")local t2=os.clock()while(yard["Room_"..f.outer]:GetAttribute("Baked")or 0)==0 and os.clock()-t2<40 do wait_(.5)end live_(1.5)
local p,yaw=module("Estate").curb(R,f.gate)player:SetAttribute("OnFoot",false)player:SetAttribute("NoCar",false)index=1 spawn()place({x=p.X,y=0,z=p.Z,yaw=yaw})v.speed=0 v.cool=0 flow.enabled=false frames(6)local s0=v.serial down={}down[Enum.KeyCode.W]=true local x0,z0=v.x,v.z local far=0 for i=1,150 do frames(1,1/30)far=math.sqrt((v.x-x0)^2+(v.z-z0)^2)if far>85 then break end end down={}flow.enabled=true
report("HOMES92",id,"drives out",math.floor(far),"studs, blows",v.serial-s0,"baked outside",yard["Room_"..f.outer]:GetAttribute("Baked"))assert(far>60 and v.serial==s0,"the way out is blocked")
place({x=(f.base*CFrame.new(0,0,60)).Position.X-12,y=0,z=(f.base*CFrame.new(0,0,60)).Position.Z,yaw=math.atan2(-f.base.ZVector.X,f.base.ZVector.Z)})player:SetAttribute("OnFoot",true)live_(.3)
end end
local P=module("Perks")assert(P.byId.duplex and P.byId.duplex.flat=="duplex")local tt=os.clock()while not H.atelier.perks.has(me,"duplex")and os.clock()-tt<20 do pr.boss=true H.atelier.perks.check(me)wait_(.5)end assert(pr.owned.duplex,"the owner does not have it")for _,f in ipairs(module("Rise").ladder(R))do assert(f.id~="duplex","on the ladder")end
assert(S,"no restaurant")local d=R.aurora local ch=player.Character local function at_(cf)ch:PivotTo(cf)for _=1,10 do frames(2)task.wait(.05)end end local door=S.model:FindFirstChild("AuroraDoor")assert(door)report("HOMES92 aurora seats",S.seats)assert(S.seats>=40)
player:SetAttribute("InStore",false)player:SetAttribute("OnFoot",true)at_(door.CFrame*CFrame.new(0,0,4))me:SetAttribute("Wanted",2)player:SetAttribute("Wanted",2)assert(not S.enter(me),"with stars into a restaurant")me:SetAttribute("Wanted",0)player:SetAttribute("Wanted",0)
assert(S.enter(me))live_(1.6)assert(S.here(me)and ch.HumanoidRootPart.Position.Y>170)local room=S.model:FindFirstChild("Room_room_aurora")or G.aurora.room local t3=os.clock()while(room:GetAttribute("Baked")or 0)==0 and os.clock()-t3<60 do wait_(.5)end report("HOMES92 aurora baked",room:GetAttribute("Baked"),"ambient",math.floor(game:GetService("Lighting").Ambient.R*255+.5),"jazz",game:GetService("SoundService"):FindFirstChild("AuroraJazz")~=nil)assert(room.Parent and game:GetService("Lighting").Ambient.R>.8)
local c0=pr.cash pr.cash=5000 local bar=Rooms.mark(d.room,d.base,"bar").Position at_(CFrame.new(bar+V(0,0,-6)))local h=ch:FindFirstChildOfClass("Humanoid")h.Health=40 assert(S.dine(me)==true and pr.cash==5000-module("Aurora").DINNER and h.Health==h.MaxHealth)assert(S.dine(me)=="full"and pr.cash==5000-150)h.Health=50 S.tick()S.tick()assert(h.Health>51,"wounds do not heal")assert(S.treat(me)=="alone")
S.leave(me)live_(.8)assert(not S.here(me)and ch.HumanoidRootPart.Position.Y<12 and not game:GetService("SoundService"):FindFirstChild("AuroraJazz"))local n4,w4=solidIn(CFrame.new(ch.HumanoidRootPart.Position),V(2.4,4.4,2.4))report("HOMES92 aurora out at",ch.HumanoidRootPart.Position.Y,w4)pr.cash=c0
local shot,pics=shooter()VIEW=Vector2.new(844,390)assert(G.perks.open("duplex"))live_(1)shot("phone_duplex")G.perks.close()_G.DUMP=table.concat(pics,"\n")player:SetAttribute("OnFoot",false)report("HOMES92 PASS")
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
