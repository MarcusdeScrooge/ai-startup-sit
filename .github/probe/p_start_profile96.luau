local PART={start=true,profile96=true}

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
local all=buffer.tostring(E:DecompressBuffer(b85("D77#Bpuo@{0MxYts?$|kRIrYQxDEWEe-*n^`bPcCCL}gHtW*SD+Rlr~;Rp2O!p$c)#RIC?B%>wJv#+>BNwj(qRrMvLxVV%;0spz&!iI=Mc6WC+h2C0h!t|%~r`nwk2WbVJ1)~KZY{DRm!7$pSIg^wU;<D9VOlulywhYF#Z|i5+TbW@MMcg7gq9lO}<Z7{OF@AmLycSoC-{#M<>u(694tU@K6A2}d_&`YmB$Or)N+Tu<lsYJ(L@kxUgqbu<854%7W4bVHP_^34t60S|gC!c@3D0AUmf5s*R?T9oYt^^bjLp=HzFM^z4I}T&w#(z|wQ$Du(wCaCmh_NWJMp!cM73*^vdXPgv`Z&_tj%h#*BE0-mWTC0f*${&>a@q1r940Z%OGIjgAogOLCyAxFaimUwbyxCdoScA$~0qb=U@H$vNWSuRHJkjwYct)9@2Yp{;Xj%YmBvAHA{9gO*Ndg)~Lo=+j~FDwqm=HHV>p)g!RoRre$oki)CLiI<bncee20zY1JBA{gd3h?yJ+<S*zGLcfQ=JuM;h{Z1wCd+xd8dbKN2eg%L_5NEpBa4lGb2QNlnegpvoPsf3aRN)<4nM17``vb0th_@GomX+$Xl115tBqag!B$At|l%PMwXq_z1n+bcw6(F++uPmS+=Z01@ml14Ey_76Y4uUQrEE!rcG_?U*#S+C8u+I+L76lN)nQWoNaog(Hev*6D%CB(H_oAT$Y)~xf@Hq#bUt8u2&R*N;JGv~ipV;a`5tm5o*RxQpK)1>86YAwy2$2$(zne^6DEL%&_f!9+VEZ_yxG+i)YGBQ&KhXw{C0|WKgW0>C2Bl&8nU}pXdYgX#{_czrh<Rz-;-k82M*S#evXFBt}EJX;{h5SBtFYUgqQrBx#Rhwy;PTD13G8k80FXAkb^i-mTg0E~lOfrq)*`h7t{=L4=HQcLn{(I|RTp!c2cI_r*itW{(Wmu+_@XgmPqqlWHu`-1gxTguX$@5GGYph+YEf~(1i{+wSM6~34&-Ogt5lN;_$j3RZ%fPd_kK*E{q4o}q-4`M?*H&qy#@ecCtav&j*Nwd9w~BwASF$(BZ@N+3JPw_)_s_=6VDH@gDB|N6(n)U{d4`#xn#k=#w(&Qjt_gjeG_r*p-+014GLcW;^3pTmyq*css6s9ha&fZ3sqWE6{I-yTi{8fBolU57d|N0SH^;-?*?bkwX77y&&PjpDV4${!364~?5x<Nr!RI8d^Ewr7A>ZrFQu`u`X~v?Ek8}=7`|RSY@toMi>HS*l;#svyuV%5mRl}<1Z5d?q^W*usVofc6s$FU`rqzyg57gJU^=Zxab*(vPTBfzGH`5y5i=`%g))Z0aOw%-1lFWD3$8RUS6nx)$-6l&aNhOBe26ofeO`Pk*2l4UFI8n`F3(+=Ftl51bnmApZmK<@EYSkEmL|R!WoXt~=xa!-+jXte7C^ApVh_gnYtF<|s(Ix4%IFa>rAzj#~Mm26i+}4RqjXk3GX?F3`oY^gs6t{H^>M8d2Ev?#qy)rv}_8+2B`}q2fLg}p*%^D6db#AIpcUN_IX?cqKLOrxVO<|v^iR8Y{^W1lS<VinzQKi{DQI6e*zeeTRaBfy6+{b0-b+!{y-<&l?rwV)bI2DEkjZY6bUbo0jr3neA4xF8F`|J+9m|~d<u4L_2Fih8+xnM3DzF=fB+Rf~(BKj4K1*0({y1Cv*UKBSk<UP*EP4}PeJ$&psBi`19eB3h3Pw2z!3?lbJzRC^zxZxdsgnu*4ST@IZc#D)2RdHU|v4lM{cAJNa@#EpfVOD!IhFsHOC?VOE$=f#Fn@nUiNs)WH$k#o_!X-lk<1ZRAFy2Cj2FGK-P{C+qWWIyO##;dKoX)|~_&n@FARhh*cHu^R{@FsRuXp3-3vs3|42?VtEoeXq2$XoQcTl|aQ(JSTI@gN9V0b#sQ@w9Q5LM%vk!NErWMGu6ph5~FD5)^L2vRVqkirV{03|pWfz4BA8Bc4qOlJ(k7Sqsx!?Hm`NT=bO{;gmIBv@etDOiC4O0=NF0uD+{kAji|O0b}Wf)togwd-}oHq$1}uFbU8JZY$8U@~ys=i55|`4TFH1E`?X0tJ+CfB{OVP;x<Oia-e!Oe|1ANdzSoN+p=)0ZJI4L<c2OC`~JrCKQxbD5ao8f>H-1DlmC0_007e@y=Ms*INvA+!l6W$bO5r=JR&r;&&nVl$|_m(9o!G;NIAc9tewl*pW;=^Z)bzyYiOr0CtP4<fQVcAoc?UxgQpg`T=&}#imT8)GT@{%0*XYe03GowBm}x$B?EA$FcGxPkFp;g!*dkty;UQ78sB+J+IUnc4_S*o0QOn>55^OMQD>`hCjpC%g~i!Yq2{m#@1Sz(&bELXrc24Rut3P|G%X4hTT?6Y0Y2R4J@opFU=S9;_HcBwsT)(%wC8_Zcj*4<Ud@ZDI!PiMK+pg(!;T$6FZTwrjS)F#g?JU^1+!%EN5LY3#B^IHdactjBl1*n`x#!R&D--IvLjbKa4(>YcVK>>W#%N%@>SJgUK+MmM;&ntu;TP{(akPN^{n#R<*_U2F}mdr#9rCje`@;={#@ycxN+;9h|`ZA$~@lvq3phaojei#ul+T-X7U-zR>0#*g5ER<I`{RA{)v6Y?0#}I&V`cb_1F5tn~4vH%r+<*WNUmX{}hj_P)ldy+W1FSZ4ZKotHK#R)`X!;E64X>lJ!hiM9_HskI2vYA41W;)t>uRfv;+LSFBH*-81j35T;m1H<g*q$nsVxNZ|^!i*U{*t_>!_Z=77B-gR<`JID{^b8&^gi*0Ux(^=84Hv&|ZsRs~jY*Lnio80pSCwUZ8;}oiGkGW*&r$*IEduO_JOfo##Ec41%4*w)`~rRn=Q*7I;>M(~Q$Cf!XlxD-L1;SMn~)MmE{c^)hlVkesgT<S2XY?rjgecZ*c=|B<YKj@)`Gal4)kog<?W?nv1~EqI|jJ##CaX#vsswq*E6zyt@wuhbQcYt!oa~b6zknxL|X=mit<+6L_C`fgJW_T-u4N*2C(nU44HHx3w*P2!q7&Dh>Kazx<!$HA;#V`rZ;&Kd<sLC|5XQ4$i0zea&Qo<+}q5n=iE9Qqlj5}bWlFb4O%9nkcSAs!D<Y*i6iT__TpT1j<Jh$94bIC@Kih8HX8(k36E7jwntuVk*i6&SWCrd3<D!yo2iz|1>=&9Ul-ZJ?jy2!I%BtmBbyM8X<i3I9`f;x#+-WUjvzLjNVlO#ws<|x^$eSi!`U9ov*s*w@6A@~YGSp`S?kPVjb&P`OUV<RrLCS?Xx*B3sA+d%)mE(KOLf**(^hMmVV!+n>x9H8Uu9uSIhC9iutx7i%CLn630n&(ni!6Xg->?IFQeMkSku?qS~Ur0YOlSzezqE4iK~gXmy9+^SgzZeVD~E+S(D<E=oZ1x=4JI>TCw%M)pXWhwbeAMT5DFbREjM|ueIpC7sXf0cKrB<i)<XUO2xn!*kX5I$kEt&TL?5QRJ$WNukjYDkMl5O=B#4(>WlAdJ29=8rd2M~6hbKjBa|qcbG;Lr*24DEI$N79t{29a)*G^cRO?QJ_>d(SHghpZs=uG-4Y5a$Ye*~^%NC4X*;jil_`!%02P&nodVL3K8n%|^6Dm+AP!geoTr0E@CS2gs5f~UjaYaVI0-#W$2mys#|7vebs=oTZhA&M?I={}D%#!7-V!>ESb=5LEk>x8-TI+?Z8o*U!STGigMMSGsGdsC(>zZs`Fw4alI%6lYf2r-PlyvhJV_<Z2bXZ+SN)Hc@PT0LX-_!Y!`mXaOeDfz6IhXvI;~cD?ZsZ)vWr?iwD>g|q@cOxC5Z~aU$SINI<_81^q!33QhB$_Mn+{`=g3?kW9{|Ne=xV9Pd3UhR>q@atHe$!U#tUiawBPDUnI8(}d7%!-*n8M14&i3mHq#7Enoiix$<~cIT;qb+4en_|{nB^eVDEi~!l(P|K=D7JkA+Z)*KL_rYF4qXq3yMw?_j_cY~1+9q*m&eTz-C5am7%QePP1}3>zLD|A8YiWuDd8Z6kGaTxEmPfuV}UI^Rk0T(x>EJS)axHRhhiUIcT4NkCUc00AZPV=d(C$jAsqfecV1(}?6DkMm_vyhF}G)P+nEtGCkn_4P|k+xB9yXgjmN^I}Y9Q+rzTi+YE0bzWPFrgLqYty<UXYgK>A?2?c1m01s}I@q^1o4UTOS!UU8P@|Z|Gf!DY%X_y;Up{`e?sCyrYdO=)T2+<Sx>Ri`E))=jD;Hm~`E?^o(+Qi0gmhA4K81i1C1`*Os1zQsLJKg3fmUe7>ib!q7quBimg~eAn^`=$5JWd*Xt2TAAZpYqV&@J+mkhdP#4l{9%y1Gzmg$Ygjmcpo>LG~M5%+uuP5<pdj9@m$eGx}oM`Y(e8wY_vAke3eW5?JX5C{YU^$ur4Wx(Z#+8gBmece(ay-^HlC?0~4pE;AKJ{>fPTS$TlApl`2@%S+7<X#<f$`hk-*6zZumBM{R*YQ*oY{@O$&^apJRvrgMu2Hh-Ox{L>nIjIb%S<qo;%6JhZ8O?5HW*4z38k^YJ^!hE8I)&|qd0w@_nOzdvI8l$nwT7VJ4lbq&|rcOdeY@_eV8FAl=P}#YcsyA7ilD#oTnzb_eI^-$i3z{9DQLyqM7yK0$(32MA=#wqwKO6m5{cGWNR>;7L#*Hi+LrDDo*$v_#Zj3lu*sfO6+_5(cT{tDRO|H1{E7ngbh@{10qZhcrXGA7@+fWAvbL=NZ1<9{vx(TXY@9nLGPii`RW_-h@%JbgAxcKknmtby*NJ>BM+IQPshxSq$WUt4yG9b5+x9nLZE@kgc1czC`}@ayl(?Ip(c9*@*y?tM<LDFLr&ry!i|3&hLNZFd}iFljazislFED=I2(EoEu#dHbz+==Kp+l+=yx1Ro$!I5PM9P>acaWg1H>qH9=MH&TjI%87Rcr{zRpxp6qNz^!9Tq-H#|CigJAG6c{J36^kH7TgLVhE2#~Bm-w1NpbHn=Z{}jICID$O&+vX{8qXL|CaZ(l3oLq;&M+wJ~>}p{#w)Mi<y_c>JVy~pzHh*)!bw>JEa?bf+e?IMwt5&r|z_BxDXMZETvpai+-~<AGaC!)aU`4VwsF9ZmKMgk2$Tdhx1oPn<BmX#vAqQV$ZuW=Q*jP!el`Z6GgsU}j6kBJde6|INB$}G7+T-SNG{5~PgnN=idN~@s6p6l%`$GW$WKM7s9|E|zi7Ein+9s+Es28iwW>aFtZ9II6b1kRNi2!gD0T3ssYL09puG<#VxAzy?5*&@)kKNaCI_{f38|3rx;W9=Vt?CWb`6bn|x{Wf^4qGFm!U3b9^}b-iT&DY36ymO}_I0*nA9-r_R%aQ>_I#WRw~*H;uDM>4jcc?@Z5?r@zhYqre)yM^Xie{Zdp&U!b~ay<F(ujdVvoi!O>uVZ*F`SW`4XJj49hewhI$9g*p8g;alU4?{-yRYi!YKrij?NMEo5LUm1-*$4O=oyGng!cFB!!YS1$MU4Hq$0)7nJ>SXQwX4w!H&_`<;iECvCCWvoTWGNnjlp!5M&YY80C%!Q&r355_!GOOL3X&AG&YK*JZ8fIy&H(#w{*kannYSr~#tg);!5~>8HQv@Xjs8BLN2>~TOF!}#{R;ePoxwKhd*XL=sdv~_i=HKT1t#x1CTDv{G=ARlXTSEb$0;KtkvOs==4>5$};+zx!sNaD4Iw84<imEgrF{DCPJggYI+#se3oM2xqu8ABsh^ot}&TVmVdz$9nB1TY|ofMg;B~FlF0tZSIBupHI;z>+&aKZ^AI2RPn5<{Dwk@PL-9XD%-9hY+lJnvOi9d>S^Wlla9wzJyO;%P5JC}H{wDW8g#95r22Cx>E>5W)z0^AL_-$k*m`QwLtM123#r*JXFUz--3u6erTdcfPYPNijwJ-MQc+oQ0jh7uVQ(bs5EQ+mMjDr0+oq`GSNCgunyS2_EcmazY>fOi3}`WkM(sPACBd4wR<XfCmx)p-)0Wz8ymK4u_}2Px#49%P1GdHp?)kfuaAnd)3ERTPp8FZMGQ04o+ERs7wnW_Q=PHUByY8$z&A&Nh1*v5C{bNzB|d5q|t+n6}(;+AMxD5LXk4$9L~urI~#BNN=Sacl%H<z5UfD#f(T$hi4%k!1cDT}K`N{FwjMIOv;g|uOFp0PT~5#z!F3?e$ZmkIXiAU>aPx0okYKg>Mq+683hW`rFVojM-Z-VKLU4Pd7g+?rT-&>BfEsuhbyO}1a+#j0vMO;CYD^y6vlu#Fa(mR_z;%8lbcfzkDss`ZH}_#m_KzFMmR43=WaD0Db3c*Qnlz<zUlVRypWe-$VcdHH+8}+pHps_)d<}hoUemi>GtAz7TL{O<=y;kbq3`N=TPMfudLb>YDC8wODoeq~kk>^`MQZcu9xEce>+qiMQxTf%yp<)zYP5;-g4azZ@)PPfp5bK$gKg#n7&JI63P|AqB`#Ct1S}}Q#^ix|X{{AU(sC^cTy3snXa)3s^gfk>1YSUWmOZAnUUlF3S`*4RyVqkGc1wpTv&4@z?OJ_``uucr8jaRy`WUL%snKXO7+)X9aT>>Q{5l7Jo*Fash24@tcjr{{w+`rywij&=zSMGN!Cqdf9zP7#;f9g(uzw*L8{dYJQ=2a2VPDuDINuTf-$Drdy1yVPZJpD8mM<@kh0#g5?7TMK*?3wqR|?%0`>E9U(k`lPVTBv~gft#gzLaf=tiJfFYs-;EHHD;H=qrD|EUw)#>aaCRhRupHY0Wmp4YD{7qHy+4KvL$J$?BhDDIyZ*dJ=~s;!rl|rMO9)7j68KBD?cLnIcIfGT9%Esy%v<I4Kn<;<cj4tFrp0+iKGSoE~2MPX+SPgLd&A9v+xwAwgSe3)c{q#|Mz}zQGW-BF3%r^^oU0-gz)Ifj}M|uxSxeG_W4rpm0w)50b|m`Hn5E(5fiahKJ5k@lEv-d8B^fLHh6#FDddislVtsn-?vtiw=_aq8~@j*~I@UrSl43qc0E-;^~hSk!z*}YFk`*;=C+8OyNsQ^kC_mYL69Xdhh^t9`W;`KHP?eNm)1>UW4oUw|zeQH|0KLb<r6@-f=ol6vOdC#s(KR4DQ2qHeqFMaev;^w@&xEiEG$AXnIwP&3iE!k93WPsae$~$=;xL^6$d+C7EP{T?QH?n<HZ*B&Gbiyfdp8lb+gwV@eJ9R&#2qJ$Bwi*J)ujIxXz16SW#guG$_7%@)NK17`@Fvz?c|AxqS3l&o4(f2D9+MWJMRTJ}y^DWt9Q@>F$BCKV_`BC<o>6JhDR@K8&smg3nHDY1G<J1Iuay4X_{(y_9Hl-+fey*V3jleq#zj-g^3VQea(t$rKyZINoL@zt_=v8UMQt5IDsYHdcfTQ~nk5z0djF7jne5fKrQjq@OW({&L|-^bTdUQ_ClJ2djc+#2Ug(y!aMa$dA*OKMNm$$dF)0i439lv3=KJ?qQ>000001mi#$Bp{Uv#ZviT*xU!yWsK4Y&ZLuA5`-a^G6p$g$iTn=00e*l06;f{oDP-I3Q*lTbVVw|wtB3g)L2m|{yUBL5C3F|ovt5YJnj>^&wX7)(O)uJ1merWunGmVv~&{v0JqDQJ4jpBvB%x@6{k*>W8JT+YwnO~4P*3HBHg~<<4d%5KF?V!8!nnH+YT`HZGlVSxaUv}A0tlq5gu2*i%RfAGxaU%3e4dv0^{Ke@qC0^{EWr%d@)x>s~(E}G#F|5uzVtbL@|@pegt#)%hzPRk~z%$s%**fy?|A{mX}f;__xN$+*M)Rn95Q@X?Z}B7N@-qF2si3lLMjwM66=f9cWS$0iYNT{5DQPlb-)rE?V0Ur+z;_nHjIs5M{3i;`4h;8y(a~p`VWKt+xRwo7?dmy!GFN@H-J7<PJ!;DhTuXGVYe6hb%^@13lhxub+&>e0i3vT`TP%eOhglS-?xejm$4Z47?36<;ogz2}zE_4Yvu)J)v}G6_Qlh(d|w`3+%}<2s+wu1K|ye)w})2w%j`y`6fu&hfYtsEcstsQt4s#acl>3vaYUr+zc7=3lOOv7MaJkoHjqB<HDQaP<P$Aeb=MZRILL;5Kz$85d#u7a_+N7eHuf50CWY^@=?s)ZMZ0+i&uZ|Gd<Z2y!>FSz<RKNp_eD9&+ylU6+a%n;h@y37fGh~`<PjLZw|ySL-k*W*!RsaPu0#NjrTz%>dkdE`#g^JYUVv{a%I%+CpcHz%G4VAxL`Mz8gO$9(U(hqn9c#31+<MP8+fw_YA3wZj#d=pS_UQ4Ip+bDwLSIpucajW%-(MH8}UAq%e<M;I1eyx?}dS*E{vh`xb=Z-aOcZ&sq5UPuy3E62(m4<D6f#e`4EX*HS}|Q<gY}X7=bbK-xBOMSo3gRYw~(iNqQkauIarGr1-g8M2>UKI!G&Ip(dQ3ZUsPEl`c%+R3OgxFLb3m8|TtUCgar(DAt%up%j6NVZSi%7%w9*+7#Te>gCGOJV$C81ZUHKgZ9HBIf3nfh?t`1wB7|nP1Q+wc$A>z^wy3KYD~D|+;l$;Ro%Oi{e|Asamy*>$C^VArzrh7+MhTf5s_gsJcgP?_#S_SNDN(T$RK02ica}XS3IR5ELCZNI&7YInRqM<1EI}#!6PD};84g;i?)^)H9A|d5j{8Z!buZ~QbyLWP<grV(ikP>rn7V5u7T62S74Qq6@)l{#q~<ANKU8hp-C>4K8?^=%F_{rGF8GAY{SbX{GJpua?IAKqJx(g0O+|;K0smZ@^ov%YnjUz=izy=ncjVWF}aCD9>{aEwlM-Ri$0Q$_EW29{hr&Bc3s6Rxrl+*sBdYtg!-EJA^4{c!C>I7`1A7Xm7GK6PN`|p+sPXVOqP*k%aZrQMI;+Wlmpckj%`}>+)GGiCJN9ejJh*iiAg>bIgSwf!BqmDI+$~9>7%G6x=OQ?eZw+yA2MmeUMtWX_~#?q+vs6;TFDi6OZyy(4ZU+f*s(|S&}4ZoCYNhpvpmLT9|O@x)x>y;SZO5>NdZ`qmnqbp-VDC!V~NX_Q{#T#odcOZx?XdWU^nkQFUUi1k7`q;l=qyKFk6&PU}lbQ+NW}B(M%o50&#kT{Z$tHqW}*z8P1{|(517el>VE;>a8i9+FWU<B~>qxfXEC;0}fh!wEST6paZ`QJ7G0!lmbf{%!kQ@gOG28lByx_rw~@fGs*FRFUqYdWpe8N9f-i=XcMKKF5W`kJfdJi>EC~#sX<Lss1KkeoYS5Q*FS@T-7p0`7r^~T;^1`t_hg}!ZN^VsO$5!ge{FLp$C6XyJPZ>9XS}KeKTzvqad*7m=+Pg1ViPc(&(3;nxk&AK<Q$L&{hY^Pl3a_JM@*qD5x~MCB@3>EDovF<J-8zPMAC^VL&;wf0WNZEkb#s}*G60_^{N`{A4)ByuK|U#xwjoKPpS$q_f4{=Zp^WpK@T_VmkqyW&etW8#TO9M!}HzE^{Y6nE!YBa$T!}EY@v(vv5gj%4D--X23elswhL@QP^8XY2Y^k+Xz(WgC~v}XK7JTGEHFy+TDQZP38;%&4Gy!~bwP>1)#m_G5g`GDHU}A;fIsaRNNt&>vaw^7Dym(Y6}xCK{mC_i=n39}3y#6y^q>4XDyW*R(t8zsNPQCkT?pEZ{f)cN-7Wz(FX~QN2%m>YoMzN;4H5=a1kmwvaSoz7P3mS~r(%GKlv0BixjEBv9~mmDUC}_{elxz@U1gNBe&KWkyNbat-TV6p8iaDXl`^I{9I9E3J-|3O+O}sF)+i<{fX^20qH>c(W{+bOSPvNC`u$6nDL|_E7F*md?AsF(Ng65Wz|#TN)dEoaOziq>;=0~^3*yN_HTLeFv|m#buXG-{J-Y{hlw#Y+Eo|yFfL3Byp;Yl5fXaJpw;|!!e5ktiU{#f1@_?(X9|ax7OnXmusYyb1>r6}A*EVakNnF=<Vc!l+`fL?>1F>Qt{EaG*A~uZZB&k^-RuxLosijiBMlC8WC3fsla&a~$fcZl*KsA`a`LG%a1Edd&D)FYMdG`SA0he5S28qc9mR@&auWgr924B*>jWX7W9~2HisMN^zPlR;qPdNNft+4Q$o4(B~GMUTA%O5=aBx;6z+$QCrEaSx!6FRQmAz&tzeEscDvp=h1<O{1dRt1O^osUDy74;pEIt0*~Kl3yoC%9s<z0Bl{CyB!XN0-NE#>#e9@mTXwd`Lv|@!AcW`KF7hVdqoyISzw*6naN3Xz1TlQ79V;L_Zug%~Pa;gf2;mlFTt~|GhB2{JjX@YkV$(@ZRa0mguqxJg)vs<S|2Y;Mn?6EINzFt#<U(#nQ4lMB|+)NYt16>qH=Gsn&Vah}hy$7mXNPOGPnz%;OB$OKidf%YMngx!sDNk;M4xow3X5Wct(D;~V+lfSj$R@ppL%(t(heW!LGbqAM!1p|`$cot;eII-p(GSLnXu`T=4c)EWwC*r~VR{d$mtIC>ChZM`SW;kw>1#7Bt&Hq(N6N|z^RH768~DUXz6Plw6fuBumW<tZWWvoW@}KdsKaDsLBA^^mgKhsBe2ub@Qnq%jSV!3QP3?6in-yF`VC=Ho{LUwUwu3BT3S=!Ghp*5Es_cJE9v6duJb`DhNNyM$4b`74;P@Wr&SIbCQY^Wz^2XQ3pAl5F>>ttqd)7RCQ%#T1zXBUsM21i1(duRX$PGk3eI;--Ifyz5j`Ln5Oz0X6!CT2w#LUl9A1m|4S7NHiH9siXqmW_aTL->&Ib+PGV-U*)~9E{C;qSyr|A_+B$-KjS+92|#|qpD1Sy^Pa|<*PYR#b1b1<ebR|FZX{kuyM#{XHHxHrMT;bCOD|F(I^m42z@{n`xNd8@E;<f)4R3v0q|U-@sfp|GjiVlvTKvjc>XGQH;d#W~U5>Y<c5myY#}ix!i9)zlB9<pD4_y)q#gCL6#2$|T39QWcDgpk1W$%i}+){<CQ>1kIY`rX^3Rq$SR9}<0ce4E_(6|#=MZ!vHl5Nl&0LDmq_W7_jv&uYDW)VfS=E*H^0IpoF_6XX`WIT$IZDuUbp}z%amipZ>f&~JhRiIi{7NP75@NcJ0z%9Jls4ELk=H9!Kt`f$9_33mvo7pQIu<UvhD&g(BnT#ebkd&fs>t+rMr&al(Hl*yT-4R}`@VLS>uPZT-1wGYGZxZG(Ty_(o*hWg;_|2v^#PeF+s=z8?ZXjsAb0&Ekj8KSYbo?_?5%tq0;#&f~KV1=kW8XN(TdsLfy(yc)bdHj*!4`3pAhj9)la9lX1HEbl<$l<o7sWXmzMi$EO$e$|d-djbWPq^l(3rGT{{}haSf^X9)VS}pslGwnoR3q~9c4ycPebi((4#`}t3d_a=gN33^)Gs7vW;dh9Y&P)t*Gv`-@ciw#Y-sOlFS9+bgcLk(@A`K6lBY&dw2k_!*G%J%*#OqYV2PB{;vWh_#Kw}Tv%Y2RN*oij%gjtKU7S6x!~?6$w!E@I%Z2}6u9FXjDckT@#`bg0#Z{<#Zqm~wE`&gve9+%N+ncW`K;*FH1vUYu)x`F`4u!+mfvO;rOXAq3B3@F<*bhNU8Cs+1Mi%Bc*qH^F6R<Vs4+gMpgo`uhLfdk`mUU6_5n?R9y$hdV;czH5c4VuT_-6mBMX<*Cx(}GN*Z}KHP2&D+l#2lt0T*DC-KsNPzpmmVO1%!=_;sPeB)KhnBQK<3?KnQ{lmJQUCY&Z2u<w44Q$hosFl<B1(UUZnp7d0!@#bKgUEf|Vy@w<ufn3A8dwG+mR5PGPKr&W2KxS}$R<iO`XfTATw9HdRYoI;S)}1zhml|G_z&nF+i$OublE4oFZ4lO9*&m;5aQwEr7EpBM;wjMf`-(w-W2fB24+!$GtLKwmP9@&XC1}$bpnw%sJxs6Ihh}OLDQ<V?MCRo2T2n}uvl!NS8K_O%Uj`CmNOl-N6P^9^EUP&bbJnceeq*yq46AJIsGw((Bz-{nin?z|NKYS%NGlP1gVg(+8TeCtDJ}yBpaZ?TIBpRi+;*Y8|*)+EpH?^?EsrXbpdfhZzSgIEQ6-rt^a#`*TH+;i<K^A@Y}DDQI6+LO?%;kIRI^qU*5V)MBuF+rRrTG5ZgC-CsrWs0Wx*@LED1eFLyxOUXnk`?ubE*U^f+woD4OIG-@Umb~L?Wf(RD8r5&RpB(zb`w8^GB@yKRVAIG02Hl1V#fn9Ku{A+9k0Tf#5QpE^Jj>eY=o%8pC1PFL=b2P17Xe0=swapb2y>J4W)J9V<;W_k1Dvy@n?L+>23OgMgLk5w1NDUVxqCF)PCS}#X|7M38CqHz+6cj)FHy>qD_ww0v_bo)lON5o!tt8qZ8wBp70J1XYiG&#_|LF~z$_Y=m+Od>6kXLxhWgr9eiqF|%AIoE!s<w_dAW+q@k^ZA$kSeb)8-45M;Ik5b?m6%}W~EaSc0!}VCkbHUG<<LY3#%!?y<`*58`ga5-U_PaPnz_GQ!UW$!AizIs2oyr)9J#q>q*JC!677$BwV`fWS4sjPgbD-==fa5Q@32H1(MX<Cg(L;n-F58ACZiT_<1i$TgZHUv78)CvZ%~vBLLJ`u1G*~CrKe#<Qxdn1)bm<M9J|ArNS?vG;vyKD<z$gwlzvS0DQ%y+j$J;IHOZ|Xqhr*Koqr#zMQE@D!$jLjr@YCLKH_<o58hb+}U19gIINc?i8U^2^+a1&_PFV;&fq&Q48{eU`hUs$~jITqlMfCGB9NAOj|%m#%E1P(y2>&2Z|V{C7MGMOTfY$wo~Sy&AxZvIdTZ=jwD_MN26PjU9<7HG~N4lEu=fW16+umBuzxMjt*xpqFgBWhO)#Re+bR4?t$Kj-P(-s0fDAQer1yfyxjQ|L;`DDNi9V8oARY;rmlE0_lGK0j^>U-C|Q;M3$Z*@b}xI9pB|N`75uo=t~DSyJIEn$UkJ)WBs3vCW%E|d$blUJJ=jPGdy&>IC;e-_QgW^cygB>DP(%#TQ<fu7`7Yt#-bH|pP(r89iu5I$lmNa$;R|S{`r5xK&gh<!3{g)8oWJBfgEUWYxn?|gIli^nstjvhvxJ6AOXGw1QMFN;Q~)oDJC|?A<9y&+{5kcg)J67=aLvX8`M^0JAT#htCK3Rw;&T-iJ?fLnJ$YOtN=G5+b>^);$KZEc3WPZYW_a=eVt{>q11Ym{`x#UVnu(!^>h-qL(OM<UJTgvlk@v+h$X`hEf?;G3Z*6X<&J|zl)e!9el-d64%#>*1^)d))wE%6~W+D>Am7?qzc3VSjw2V*lt5^*jR(^#~`I(Vx%kfy60yE`U_0epFSp+znLtrcwFe*~u1dHm@Tz4YtyoiQcV2e0xH|D-PwD?N9s%FN8BmUj%23&zafI7+V$~=O-{)@DoxnT~c10*(3d|PNrV`Ik_vD>?C99c0c>gKdGi3n3H^;=SLdxmzhcpidKwR$vp0U<rRiQ=<cF=u1H$N*xUJMRg*(i+yn-*8|ZS}o!^bY#Ecnotkot}yd#Dq%&NT|K;kF*Xu8`U61Zjs4x5Py7{7sAbTNSon~JG^ejwrC#GWixOY8B;4p-yqR?&y+$){T8AZh?Cjb=6d#zat#FuJN_TLtKqv5#QFjiEpo5G`I;^V6(|?ICrDzjUR{a&Fj^l#d#eF)d^_1!<r8jUVQpQ;}IXGnr?vvCcr^ERE*5dbM>{GGP)n!Nt)zHHWLKC0y!5gEr1l5gG1`k?NGTzU(U=gqxMpG}cl=@|_72?RWBc@8J%?t()PLD0z@r2=*ZT4AV`IH7uhu)uF7(`p)l6bsLgOHXEk(THUF?_8fi5D}(aDZoOE`150F99LBfNFgKbV^c{z?CFOV8wZ}tA$3JzFh9ni0orDE|e32L@NY^q?>bof9!lB2jv5BeHrIlL$IjV-sfFCnx@3IZ6R3!f-%MyG%U>NVB||<`R!I~ALSMcoWF^GLu1G~xjY{t)urzrw090gJz4MtCkvBGPZQssn-(_~!Q>~ZxL*)%AUJ<kB#|-C{J8yO<?ZGSTipu*^RC3sB)7b0=lCl6vWg5;lXN09b)s2SG$t1iw9Ic1)I|tvvj(aVuDbY3iOmZ+%xj_^&kX6LK%{9juPE;%jU$JqIFC-d>6v_ZDQ1}?i$|COvdI*`ll652bjw6KouZ8OP#Ffl%3)TtK3I$vVOS#ENyBfVjq}Psjz}PO??k6lK{Q1(lL|AkAk-aYd}m3iT@Fc5{V^Vag~e#gbVM|1?5wl{4Kn<3(WCG*#R9gn^T?L;<lbc(0jNF?Tis0=XJO^xUyhrY!mKP*$*(G*(PJ9H#0V1TorDKym~8ss;$VPs=+*khlYNsk$IDFyxKMb2G>CuKB{;&c5xm68317Cgd<;?VO5dSF3w+{3{^v-Z1A_;4l!1jh0^230iCm+`f8Aj_t*jRBJ;Mh!-cuqPy$_lxnHxQ|ckg#jo_{k8?FH_!KE}1Z?-GcQcM?0rBB)e_7kHfTU&84T{;UcU98kCj61I8N3K67)gUSj{Iall70-=e`2q34;WU|)`!)UOtnCo;dL;q%wHojP2f18-iX^jSnWs4b3#@+e!$j59?@nC)Nl)KUdB8yNe8iwjH!`r=#3@CyT<q&BmwK9|n;M#<py;?MjL83zp69^I)Ji+(@#duIeZzGmBA#<h^n8gjOR8o7fw1A=#I>kKaa*ayl(IGGhEHaAzGbgsRxG=bdQ_b|c&xUb5mk8V>KLf770KMDV`D%n`=-yzOEfoF=S}PE+nga-#I4<&|2rMSTZAZN&ih1cSn6B90u5GWZoC%D%uA>KyW<|c1<|f3NpZtyC#^4C1Ss$zQcLAjoFu%sDffuLUf>J6zx2*LZyFDwWi;*xyJ7v=WL?<nHou*OdbXEu}b&a^%t{w=V&!2FPS$D(a0J+Dsn!@?Zq3cexXnN0ryz{zjHoMJ`yV(3V+@FVd7GI3kRSK1&Q{4p(H(QbI?#gLX{o^)hc;JHEg;4iOx6wmhP6Fkq4njThC>A}0jHjSRIHit@XZqHBgN=u0QN$lxVLV5mMJoDADMlyxeB1y)vUw>OfrwV^20rk>g!FexG7}X)l76%@XHe`ik7I6&rbbyIxdn5bXnDCn7!6?IVUKiwJEA_8yH~>Dd68eISk4<E@J9n>g}MTIzi$vM$UqQy?1@-r4^h-F<3b`s#HAZ_6T5fsZn2fG0mXY+T?(T?6(6{x`$$=DjvEm{ne56c5!1lXQ~zF~Qumr2h`E)Ver`8EpP<eHmFoR6g<w>!uk%JoGY7r!MC5OMpxI0ZGLo<Uf|b#dA$l*@X;*6vw$=3hI5*-Shx-*)zl%B0j$Z>Q5rqBSkMTtjr1ukNN79yJ3NZLoR#1?WoH@gohkwI3UOq6233D$>=Ap~w74#&QR*8>tnDY-9(_MO{Y^)foo<YRQE--{<XfZvHCv%n^RgZ`&;1y$@B(oyU2O7mrxrO=H5%Nr<q~{te{~$G<^MvaZP7U83=2-$vz-J}+&KxDM+fR~XX?C?`IWq)vpH$}y&8wC`_%IoVE(7v#01f-(7=7=~AQj;_LO0@W+;N4@*bS+U#pV@t)V?c2ifIiT)Q3%5_iptdTUT1Wm%*=E*x1;MMZf=Q;%uDR8l%}W#Ww5J9@)9a$D9CgB>VV;d@p4VfzL@^8w4Z{u(2Q6o^dWG85vXxk___gN>Gynz1{4RfU5uu&gvTX`milIpmdp=<532{C^MzjM?>gwezlPb@`4WVLS|o+dP?pkh|ZhO)5cIXQv1NYMcmya=9#9WQw5?#9aT&H&F5VPPZSHDeT>-n1k}x3IK|QwD6o0gu*_~X2s@2lQ!mR!VU8J<x#L^wcY%_wg`B1ny>p<aqI_cwe5+K`G6)oQ=j(vDCI9Cvs*aCZAExEqHj32^;OZRqx4z3!hKKIl^%ojyIEEvN`3N{LYYT^2$TtklsPIgO%b$QLtMn&!%*INhB(<{1=nIY19Q#SF3k1JfEI#h3W_a=DQPu9NuHnVr(A7TM(j(p{Bt6$O8>F*}DDhXlwO}zrmm3R#fG20>9cFmkumufG&kyc2Fk%Yz#z>e8LidCKoEvLWs-(-bn+wn~&<mhH&5=uL=)$T3Q3Vm=R4O71&6_ZiFtNAN?w_Lx!k_Wl`lSi#wk(km$yVeW)Eh!X2n=A@QU4zkzGgp*nb9D=wxm#}Rc;`x1uQV-H2<0gZ-y9r$POwXMr690PFn6PEXizW;NAhMU}=K7JaL?qTiG8|%rJfWe-B8I?=Z;Aq>PDm8p%Q8FX2m0V}{RKw=*onXQCaLD?0%R2V+Acgye-(!;+rBrb)%N!2+cu<xsER4kFc=k~oNF+X(P!)R8%ZDIAuPD6-)v!cV-KmU?OfP)!dB*i=ESGY4pn!a1bMXQjD)VJBewOIEDLMjeF4DC7d~TuUm;^r~FI&Cf@lU}Kb_Cchu>p{PDzVT(!Wq?7iASoR+&o6vgIz6l45NIBOx`&ht(gmk(11RNvt`Quy6g;qfww`lFESkC|fNR8ndP2yOR-%680ta=q<>0v;g+df8W&CVuq0BG;ODe7f_5VKUB(vo$GQx9rG7ZJK#vYBaJ9v&bU&Bdg;ZxW84NTrg!-q%->s-VY1=0=ynCgtv7sf}fuFb%Mab5Vj+O*$rsXA~5E-2Y}kth=1*ak&BpQ2+w0tfN5}7x<<4RK>AY>k`B%T6~v>C8G1bUMgi=CsPCO%rtbImpKsZ)gBGcZhlxhvSh(k5NR-gXEP@_9*Ph3?Jd={1^ZTLh#O5lQTs%Zbp4|{4W&O=dqk|(%IE2Pms|+)nV@v6|DNQ)Nr{(Hn0W7RB8l26)e;{R6lWoSBopr&R;`>$!X7MnQgGI3sMhG3aA$4M!QYw*vZKeMwH9Su0O=}oC1oG|X&_%+ByIT#jJo>;Dr;@<@TZhE__Ks;rW;~vTmkt6*Ueb8+WKm|a4iC`Rv<FIL1YrNJwE?h09lYY<6_Kl-Wm0)p&yhdv~+?*!q@p>Df@-7M+em6Er_#^7zU04iB`M?(y-X|1#!c0e5svFnDFfD=hW}`mcX#3)T-_Z&iXCkc}Br#T#ury@E|1-VU!pyCeYR(dP$^b1=upCb|sEc$D5xvGIy=eksq7o=3&7qE$+mXcph2ovl6LUc<x5B7HzHW7rWLnsz8uV072<QtaF^uy$|~MwL4q7GdRqP6J*@&pcCkn<OI4mCs2tJCL2f7>471#I-fN|?|9$=fl<5^i4Dc|PCH<bTmybYhh*J1AalGHI?W8C(|WNJs|cTwlH+OK=D;(1N|)GSz>8Q@F)+KwH`aQw{#d=_p({mRDL8SNdb4iUY4*O55>l8ZTpH0ls%(Dd0eSVpj1jKt$hrWa->%ZQ@AQE;m?o|QwUdN4(;`4jBSIladT3hk-%GdX8k8FY<;vOV*zTb;jd)N7K4sdS5*Fp5v$@yyb}cRn{(6M7HN5d+pLE&*RC7DE<dG)_DLD)BiDH0Q$d6!Q(&SHn0r;Tx^S7MHBJ=a>a*KNhZK!n4e7jz6jnRh#jZ-eX%yOyLxsX)ydkH_Av@A&|E><<;Vj1{_f=HovmIDz(X1rq-*dKu9)_G7Uy~<oDC2zsb4t7WE;7B4nv+PI{-)2pv`hA6nE=?dQ7#QV-jmRRldnjfS)b-^vcf5ckj;3-kYXfp_RJaBghgLMOXlyq^lLNQY;7hfI`e(rVv=Nbug?8n;DFb9#y)5By4L<z6Kruh&d`)uw(Qty{1`X)GCGO^Og^bucH-nrIL+DFWy{EBQKTAz)KS`;h0&qh~$@Y)J1N(}lW+Z=N-w6fF;YrP4O55u*LUM4eS86V2nw?wP>9YkAXnb0*<rIpvXL3q%z<~M|DdIG!PS4P;RlebCV_(cXUd&is)6xz8l}2MSY~YedW@Hu-+!Lc8cpMNqezI-~;a?>bMes#n5D>nSYmxXVQGq4M4iOPKh%H`nD%}$M<e!Xg<itqv2ouDr$8JXrnj<;vvO;)c0Sijgok=ldxk5CfbR%XI+JcsxvPRk!-I|M+DRlRjj{)(LG?7?ECp)~I&ISO&*sb*l7=toIGcZ`?JWo0tLA|}Wj}o~xFJKuDk;-a?u=*3+AMV>Uf<)X;#Nc6f)v@7xHuqA;<k5ySu~?tH*kDQV$meKt0|C^S0ik}f*4UBtA1=<UD4JZ3?j`%)yGoZBzC^K+xTYZxNckF-y?n9K<*bWYRRh*SP0F-l%07m&rpcsXv^g0^#{B(H9%3MD6vDI?g`JLj0WkD%SQm5T{WXgBPl3)80%W4r7<HgPk(zE{UZARJSZfU0HOGsWA#7|t$Uo#26_X4ZA7tjSViDG&b4R?r&n;>>dT&umAeqJjerKtUA36Z>SQmZ%@6G>bX&zP1n?4T9{AxxtEC7)Wh&xysfM`xo$OIDPl;vm+PwJKdI%FWDGoxYu!vCXD_9s3p78u)aFWYAO)F)rkB(5FRz);#|=BBH_?Cj(z{?`7{IqB9tY6e4qv(bu#P%wqQ%$>nq90yvryy_~Sbp{jCPx{ui)PX%@zbD7hKzGZ+@4j4cD`unJpy}h>ZFBjfwKli19!H8&POwETFSmTsbwAy>HWE7j$01Nhd@m_XR`9Eh*4Yh|9-JGREJSFkmzhj_5f6Yptgh3`&n!$I{CI`0?I4k$xDr~XW{IZ;>oSOfEFjBZ&~*2a_p}-V>zsDVP_!}pz?%W1=KZUA0p40}k92zbu}LN5I8*r)V#g4YV+M9KTjHO@e{SJ%1j(x-@;zmNij^nvRyF6KqDT4!f(W1yjhT6dpl=eJ<<S_d1}He-I&k;m$GrqR8BnsmS3pp(j^|W;1N#!e>CUq&V4NAoM$7<&7$rNZugjY~#u05^s+rc9YxbNDnc`bGS0-cQc-}K{W^)$BGa9bY)Z>J2pqoSl9^e5{F&m;mM(p{+V#N*?5vDztcbHF}P{Rh%JhZ-)HZQQLz<JP13Ev}NT`Eu2@^tlN4+FQ`kTB~cSwGOwzQBRx%;6f8vo>2z1cur$A{!~IZokh+1xNs2O;<*BZpAk_2xhV^pU{kO;xa%R&?>9_cY|7>#cfME=P%l%>e&2wpeJ106W_PfjO4C8T9>U6xO{y5Obg+!8{7L2@nC-#`ql}fV&KreOI~GJ_5ja-$Rr*kZRPHMapj(b&tQ=DN1I6#U`>tlGei*r)7g%&v1MG*@o2u+<1?95Dqc^-;P1`Z?{tYzInA#0-vktfwoq7r)Q_k;RmiGw^bB+ahBC9u1)Zni^g%-zjAmlz*>L-Vsnq?xuDOH;of<S!NW&;W1ma|t7MR$|<`R_S9$;-srPDuD-Ig%<VR8gPef{oJ)im=~5&Wsbewdb^LWS7-*=Uw>zKEtr%%r{L?Tv~o)3=->DQG{Yov0CA^4#P^DiYtsENZaCP;Gx}5n8C;2|d3GmF~lK4A)OTzq=j-WC!3WvQR<!{RdF50f=ROrb5DBUNNOj_uW{<=o*}PSfi#6#AlA<7Tcm`Co}cB$D0(G%0roSs;ar~Pi}%GkO~e`4N0Ut-)4|e-1Us62kX_Pjps1s2F|{|8(H7537&8b1jcHU%$DcTCnai|EKrDpdw-(wMgot)u^Qa<nqeu6=a|EUZaq@e3M*15;DX*PGK8F??P`T4f~w{?DB^I0a0fUQKJMacmR9<14vji~YBXSqLW*lKQfAV`@;48Adjv2U?UE&9asgd+6BWc$c$xxOemYKTr4H=%XYA5=+Nm8=w+rtNtOEtL&XzspX;0+c2D>yy7KPqrSim;hvA4=)5|#(Vy-WERgv^{S5lmspg~ad8rTl^c<yf0sMvy0G&h7`H>Sz<Vk`H)MRbwVp>330XJAYkPXy(+r7%?l%d!YcO=`=PD2Tz~LcBQE!Cc^NWz*|)_Dii>~WuS8rs46jQ0&gc3qu0_IRDT5*8m@mHDbl#n59uB%vFH0wSs@<S4VJhRg5k;!wQ7L3+w-M1xp+jM<%^4c)j{fx?vTvB2<L*DDR`pdf%wHtzXXh$gRVmABeUkhL(t?1Be|=ajJG6!SVSJj6q28D&U2SGuCs6!Q$7rEW<`vGq?kNi7&J8>>cL=rGh2H`+jy24!H?;Ug-fJh?U2kvlPDCKNJnk&4u#R<gh<iA%y6raWP<VlZF2cj23`g2W=_{sF;);I7H?NWsqyC+wrtDBY459?w*+}@m!DAuCX$+6+FVqv67!(pJXTa|_Ci`X5KJNlG0q3X0{zldk-^2@P-mW-eA}CUk5xbv=?h=PepB(EXT)hnzyhfG5**q0Y`!_d=4$&wvllg*!c8@NHgnv3wD(x^?J!j0e>^N3l_(cfn*7eC)~RiW1?+%(j<Sx0>}oV<sM+;hW7PK+ZzZyqZjl94f5&gb9-7I&p!Mtd>Wwlp<7Sq^KZsB?NM=yvMRwBYzB0{g>Q~ja>gvBK9Uo9Egt1U-8=wV?o{n-_F7{jaLFAro+bqV5doqZrwvSkEV2|Lnzje#r8i|B|_1E%3gO-v^7^9hvWN#euCmNkC7_XE&0+Mp+RD2rT)kpi20EM0?6o8zrWw`&gs;S{Sgrg(OVDv{FVvJRI|8t7WCt<0KYS6HO$Rw~)DlCnv)$)BcoAagUf*k5AvRIhQ2}z|XwA<vMqF(riWHo@7RiT$afh?p+oqlY)fM*<j>~wxAxkP9Kpai+2e6{hmd(IjfAD6s!IWU5{-(|r2elujd9JA#ZkvK}tJUjDr53@zZrBDOFXx?r(;fbsT&mxk_Rk%XLv~G3_nnvqA1h0|;^i%BLwJC$J#|GD=@xv__b_gu7a1!JG@wcJ_*u;d`iZ6n-2`Rm(If}EX8nV)l)VSujfpt@|0Pv-_rnCyTN@MJygD&wiTdA9o*PR!{P0jlQ8@Ava&7OgH3_>uV`Y?EuShEIW3_?d&Y;LJJk?k#-bHN3zc4NtcNf5Pk&BrZJq<27UFNricb~+cdAT*j1f%AN5I-}!;m%iays<)kw7#({0IW!Qp2I2QdB=aj1RxZkLynquF;bhc3`ITIXgslk7$HNb44I<@`*mBAKoo+aSMj437Ng8xn2LqlD4A+RLjcc8*oSK}ma`AGWFS1R$B}Xq_QWQ2AsiqLl1XxLlBUU}rScaYDIs_v&^#Ulas3sPHxX@4v6N<{Rk500X@xsc^;_<g!bYL&GhX#x9Rgw>XccYiYub~gxce=6eh^T3cqV%CeVk4DXy7xLBx3cM!rcgTxSfKZ&r}l<@x&89B{z4VD;QD=E%ps!<F~t~05k+I{1w)SzoH6SZCQETxUOS=Q@u%b_G%G3bfK75wf2MltXyySmFdH-~`pKBO<Y_<4LTGHPyRg|o?5|G3@z*yetI-`}O<4L%_A#l((aR-(-?R=eG)D25VMX(SulV(^Uq#P(JK%|)Ad5cSH>r*>5w2s?+X^Eb^fudp{c}Z`x2KS3tqvn}Oh@DYzcG__&RL6A(SRF3L#K^)nxJ;rv1^^f0y~E#w;)_}AMk2cLebS<ZIXX@-h6<2M$lAI?4NThX3nT5fCN_wQ41vza~h(lA%YlsXT>ljedj_@y3UpAoiWN5I{NNNtas3l-V3h}M4?-qEzLAuh7iFJz;Y#~uHGDc{a{Cwqa_C=lt^3T>Cc7@1sejxu-rmkgaHx6xOy1#OPkAXeG3WM=!1dvLk%v<@&Qc^IYR`_aKe}OK*6<LFu$`-d&H#&jcFRfJi!CPAT;h7HjMd>H1xy1?xR9n@Jk6{CWI2c%;S)06m7FsF+p}cs)4QKO;NU?@>v0`kUpc>r)__DZ`h}CfjnBuvWPrz0SEe&f%$JXQNYPLfV6_DG5GkN(uJYE$QwJPbc6j$Z6sWB^*HsLOl?~?zCa52462YCIvn@H5sB^hgrcCoGqftc^~D34UF?bYh6U_*065Wx4rh0XXv}jmp)|!n6YWt;u9vXRlnZeSSb_`gT-BM_ug>6()){+ZKoWofk%IbRX`P$T3k7)^7E8AtN82LK3WWGKs+w(z7<XbT$wxbf4jDTkcX;49McWW2JcUJPcPIn|$U3Ra+A?6_h(T${P_RaXF^hl|A33MHNbWhdh&p;}DzvMrQ@3r8oM<LFBS=BJF!{Fy_5X$`m2VK$q3*V4%(Y5>0YcIlXai*0_l`oG2l&njDgfer_WPu&H_-$}3J%4%8l8H@&LUIPN|4-!ouriDBc?hGbpMhu1-1q`mc{~XVfmdf7j4|d9F`M=pvHNnyR7KR5-)}4MU@ETMy4hCV#$_9lG8m0FFT8f`*##Kyub=|2c+V(-fH08ODAI*bVT)Ds(50=gZ;LrhPm3~Wb@4oi?@_gn>w#%7iOO$E=WaDxo8T2J$+R%P#2w3GY)Y)-%MaQ62{xau|~4H_aUbw2P}rpBTJrz{x#Ba^c}$K^ha|P(@Da$ON5!U4~u}-{CXEk>QEyEgo{B;*q{}lNt95JOdKBXit`2_$UI8a#&3*Eq4macAMy6;PhL{I*oHBfOJw_($4(pE`G7&hg)(F9NTrC<DB!h&jOaK&;nQ1zi~#s{sGMG)%+E#EFcUJ|bKvwxvUqba6RS8a&2qFyW3VpLaLQqnl&Hj(JKt0#T)#2LtzU-or|rfK7M2oc#{g(CPk^F~!*3p?&b5ip_)>cLOi&jW3Lc2>vJZ!nu@RXdk3IZE`0}P5BhEQBaln&;-|a?s!Nz#3evZ#31yF;3t_A+?#N+1xZ1C1tppB&~&D@k+zE-MyeP`{xVfsUaOF>u*Ih{1e1zMdi5NdBmRQYOx8lKC^Lj=vdgz;Q%H$zKwv6(hF5xK$BykTK3epu;Q?`W6fQ+MNF+8rmennYCI#jr&vrjV#=k-+R8Lte=-A%4Z7CJLk4BBtwc{*(z#jDkP3k)9g*#wa#lBj=JvcFR$K-E<b64NN(mw3Bu3cYzRrhQgWJPB?_Ys*qME7pUKh5l*cu(;4r~CE79Yin$|8DK4}z^^$3?xDF!ZJo+vfZcM_*p)lke^m#oMZvHFNc26CbXS;L9#E1c;gOJ>uSb~KE1@=%StlD@Y4F1%B1{=@@dKe4MJ(C`tWhQxm4>Sk}!i@%IM;&n{QuBG5u%=TsCF=N1l*?dJI+%y&I6yw~{I3?x_-lIt_KqKInEtWYz(C&4!x|V%kcpKkfhFbkSz)UmNajXvl=Yds_&*z8lcpRTJ;Tj?yVHEKH|4-#T*gOdX;lC5H7GimhprzLuIkd-+L}j`{d#IfdtD?!xo4Fc^4}GJRH6@;X%^j_F%j>n*``{AyV-@y)R@-Gz#Kj}c6KTXtA&1fOq%g-j>dGJ|G<j989j@;l?u3np?h8wA9p9hgu_aBVCuq<Lk7pDBV)(grJoXy0ouEAE*=Y+LRda2k~#!w9F#XG9)&X*uWp3aDQc3v&Xy=rAD@|B|JDX~Wv~J~D}#(=e4-6h1jJ^yS3Hd|e?_~x%-Nm7b|=m3L6(rsCG%f9U5mJ9&IdmW8J*_RSkof-MGZdnue4!OIVz-JL_ZtX%a6Re#^xpba?b**qZ%~oKUV8=14a|Xiq#E^w9A#;Wrf+Q^s3CD7kR5YiDA)2*Xp^=e`#l9Xl`<4XjDY>08QNy&ip~<21VcQ-!9U|zhmKCccmbyFTFX(-~nB`dl9%aWMLcVFOSla^+8bIs4?24*oOwv_LmC{7#w2S@|hqUakk?f;G5cUC_biQ<7u@45V4;x;eiv1^F#**m|!RzRlxjJTL^mv)LIN@Pp7hjYB-H$dAuNGh*50PIftWHO~$IP=Kq>?FBxB^kQP?XHJHLtUo~oGi{U9Bo{1D6P%=|EK0}%Lj$S%{xN<!?_zGH}*HW5X6U}Dy4<?s+xYDY{oA3r|;_R8EvH+;2c)UZ7H}jVyfNHj(u^*dXJEX>NQOw2^_~itkBhk#~*o#}}2Wg={hII8fUdPbAZ)=22mo@(Rn{DlKZAJP}z+bUJ5Ixy(Q4;2Ch7hh2+<tLJSD<H7w$|%o63$O;MH!xp_rIxbU>=Z`)9hd)y(XN9`4?8^dW!w_8_^6`Gn^fKK*(=;GKyyKv^Bx>aonJqr>qGB(`j8RdUuSN;<L>7)nF`x-IX$p7Qcq>WfOW})0=+;TxAU=iTm{fUaHTv8s@|lCph)z(w>*zR21kC`jKb_)?)FHE0JsKfB|KafO@gi*gS{N(aIZbjEH}IiZ^3m(kcnX0j|d6%o@Y`=3c62_G`%sby#2G$#&1<N|gG#oY@>6(ya$rzIU$oqQ5s;v3n;)fdD1{$j5AU^Y|uVk6Psl1>7w)c#Z@HrH<dZR*TF3<cWdthPZUglxf@D$(GQK2liXvEneHfUKWY>))EYxm62YLn`dBd$96m4S`BXvQv4P+Zq-wDN)qif!pAerd@0rNoyg;DBxNvB#b5Q)rVRk)_sJb2>udOhwlJBeOBDiJ;!wQcT?Rr4mt*?h_kFm`oC8Vem`Ap0YVwDaG~$v(=T%UCTw<uIl|v<<hB6!JDMelZ_-0aEOKNrl_}Gx#x{iJs-9!clW#xwelaSp-BZ586s#tGaGK8fudTBD=-(-^7MKB4(ihrwPAA-L$8lY6d%ff?&<Ii-$>~|m+;~Q1KW|F?v^YeMVp`BEY=n{~sI7p}tev*Zxme!~zHKv_y+V*<=<sNU7nP-XpgYU%sZyGlBqN>^^dX}Ul8s^+c&yaH-ibAv_Q3E$r^60l$rQ!nF@SCa!!E1giZrgHCIVpFE08gKB7lb`Za+pnykBE3h&r#uYos&=M3mc1Y&~$`6y#f+aJ4tkfRu<Na28CPDI&nJGBd^yPs>^eja$hJ?!=ddK1~pEDz=w~+K)m+dsMA5!6a<>sE(6*GEWEWXi}hRfvc2bL+?1=4uG+icjfa2NyIY#|x$&*GPQx1-zbk=JgK3Zf9;*~6`J3B{&GYpeh8h*}_81zi5#NgjZfC$CCpbQ~AmZbPOx)c>^Y#vJwQxn+(c9IdjAW8(-ni}!oxeJtEmwdo?Dj)bf$<p`VwTQiJVz2b)C$9Lx}@S!H3~LINxHz2)F-<`Q5Do6e{6G$EBo?J0C$Ri)+!m|A@sp}rzC7CpBgj7zjcW=gGb2PIdD#*`O(yKxD|QiX=0@<H3!klSXK~*3mjFY;dMCU0R8$DHocK!+Q5%5r+DAHL{XxdOtgK*?dPP9K`$oyQ7^%Bm-kF_cVj<3sq7B70Z5hv3GHc>OKkbomD(BmgGk_4564ddC<*_Q?-*}JWHNU#6_Tbt3GI^@q}2{9TAg#@JFEmY!)ZU*_+z#RE#v!|=PjMidw3<ALlKb%$|;2ksK`l>!bLN#+gq2Rmn+1a-9IBMAE9~%@$x;sP7s<2D2jNy6%uNw7%2XVsS{*R8t=p1l2sPIVrJ$Q(X$TU%yUw3CypnEwE`2MJ3REk@zhKUL{g;{um*X2I1Wa+$6;!$piXV<^u}v(7@12SZS7hKne2yzM46=rLr&<KME!t_{4f#CCjEWIJlL?B!AC$8cxj|n`rDa|(#ifx7Z(A{22!R!ij5nOwj>L9@0l?D)d*J|J~3%E1wh`KFi_di^T|4MPr3i;(ZfY{G_6g9vB&z6fB{rIWWaNUfAoJ-n}B7l@m75Rb(*>4w~z%ihS^vHQY(DYn^tDJC5YKuFC-A*#wvo06NymEEz<$ss0C<(u?LI&iUgWH+4CT!P0<c)0?2qLRlwqy0ca5&Fj_fEl*xLxu)~O15`oW3#~}s7dDj#b40V6RMoQ7kf-6Lj!S58F8)UX9nA)EyAJKv<S-X4?-lxP6Y%RHqF3ppa0nT$ptkFQbcoW7gN$RdKM?xn-7N1$2K=HR~VsuC&%$BBv3g1(Im53G022_TBBaT@U39lKEE>InEJCm=6zSnsk_xM%JbrBE}*|fzK7Ve4s2%{JZ{%-xAXMuRi5MWD&VcPyG!!AyG@y*o#x2PpL@0A|T|8BZT%MyTI;oSV~30u;aZ0ZR8>%L^j3$wZT0Ac>t1SW_FOt3E=ow4KEMCRMCFH9Suv!{2ks1Z%8)O32&ContLUQx}$go1y*HbcTGemOC_(S1QFt)a}H6H^`mXjD%G7gS?Z6h^_$<3B7Rz@5tI=}+K8v*Xjz#t8Skuk@vN5~fp#E~s{06ynZiNU-Wi;9pBTb<YFwNxZ1U=Q!M&)_lA|kRjS)DHciK<#qg&b4xKc$nvtUnOHje#EdHCg}Lfw2xW}VTV(rlJQs19V~^j{A3IUyfl+R7ud&0cU?IxBU&M2a$e$ZkbGXz&{{~%7O%nro?8a5qiMRy%=nbe%p`zs%B{kG=rAP&kk#S%BbXceBIRbFe0e}IUv7QPx2kFVzZh%+hjxe%i?PK=u>NW$Vd1O_&3C@i990W42)((U+_jzm5Rgm!WS&wBI3oQc?nJl~Kw}y`h9FF9PKPSdK5G0`7$-+9v?KR!asER;TIz0oSYT6Xz6sN7TiI79fp*G1sk69CQUI~3%sd(Po#fIh~&DVgfcXM2!tefi|1ITXKTy$UswmA(Vf2|ZN{5a6L=g4`!on{-Shv5QXovP1p+GpCuvEtck9`k|09vvH*G*Y9@@3A_-D%ZcyqqQc|7gePVonk9|KacbsjN_{6l2Dt(PloDQil{p}8lcxX2c|+^(Th0mUwKcl1*{i}KLdyZtVxl|++pbZ9AQP2W=d53G{VRFif#fTU#4m_?cWmh*vZRaiN-OCU+EYGq!@?Tye0dxi=-7QBm}m4<_h!!HoEn+jpc!0fs>{(f$sMKvQFM#=vR@2un;rugs8hO9upVZZ_%GAg~Q^SkqE4}?(V!KQ9j}sJ^Nrp#0LH1gLQg7Bh0hRnA=M7{fHvH(=~?cd2t$7`oGxjbgrCtJrL~@Bef3If%7HV9_bjf?oe5l@;+TE;LuPdiG?tmT+&)0yON#olJB<^onh^<1Pxf)+A&$C+fnLQ)rC(^L3@I@)&ERtjm+vE!2z@0eU0wfal0lyVPOpBU8kLwIl^@w57@@Wdb6H+EW2ohp+{c6M<<hjG!CV{0w1rB?f7fjjf(4N$`OhvFy?S8V-jwPZUO}k&w!A5A$N{bOe><r)Cw7alTnTdO1CUw(JK@42VyTan`vj=uMu&-mi+KF?Y3?KPx`8g$o|KZsEwT$a83nU!31v-2%xqNM)SQ@Z!8KnjkQY6dXs#eFeIh`o!mNi+T>F21kb%h4hfERA-#qaMC&+17UZA0$&zE<h1LvwMVfjSNz@u2KA<dNg(GrS)RdV3tzo?rECgkOm*{)Ta5cHI_5aT0rv<+g*y_uRGH9dAmrC@W*BB6W&T;P5ND`ez-Em!{UPWklC4O^(1BiqwOa_wUC#1&iq)>@^EpNLG!$-p*|2CC1UWVCDpe)L<hvC|Evy!G|3GcB?*5T;+eKwD^nWzxRrYyU)w!^g<xB$c^PH^g4>Hs&izY_NVJju9bmaM2lLtPxXpe!+PqNa=#1p-*J)v8q*!6-4uDsAn2*?Yw_LMERrJSjFb;4dV}4D|~)xa!#f25wrkOoWGt98mhhgH;?pQm0jh5Bd)PN5ntT=y=BHv^AX;(d0C8SSjk)eaA<fGknS?KYMr}!3;Vwg?7PzhRYu|{X`@!wd*u+weKgei*Dtke!4Dlh;o8koad0Sw9#j{SzTx^8H0@Oq;z7=G3}o^2GE($Dz`@?9)roa2rzCR$#x9HSNj`Dzm#fnjwb<R=t6t4Y!oa#`N@<t-N_S*D+UaGRm-Ts&~VvX=nec@YKR9kU24`g=0pO9xjf+JJA`yH8P-NhiHm=L9@DXBh9`I9h<4^+YgJNo%D*HXPC?H1Tm~^ffa=y1T(E0f%6hYD5_=WMV4Krkij;1Uvh;=<LRN%xelgrvuUQ1c6H`Zd>X5TT>SWB|24Tt1g7S4LqWIR(Jy_SAXWoo))5!Ky@?I9}Ul?t<x)V*^tm9t>EF{`7&}RABTp+?jRi4QuRpDp-8J?`k?<5X6{|{^LSjP+^LE(cFkMO%wbKoRlYEgKBQR|JX_M*ve-<Hz7`h#UCfs=xsEChootQ)mrh!G|kdk7q}+>c%Gb_=?es)XZ}O-=O2tK(3HJh!Ggj(@8DA|}&AR0MeG%&Ww;&p*0~Kq>(lOuBz^TWn@Y8raTVHEErbnPJGrmU?T@<lvTdnIVo@CqPZ?_52+D?4l|<O&6NUC1IyE2kI@{i#yclk?w!f+`FO`$9s4XLM)j;ou-+E=2F9LrrP~@`8K>mmv`6G5|_tagt{BU_BqU`mfk!sbm_Jw1zuK>#NHyZZ&6siQ|zD7jZfO~=t2^;4q-9~(EqG;#r*KDC->|-A;;Adw@7w`q`kVdZEbsq?c6EULw4vc-HZ`Zm?sJ-F!@T^(CiNTr+TXG2QLV`!J~J2gqkKD1xsq1LPi%VJR79}R4I{-pBy*D=iXC?i#?d5i31Z0jiTVnc~U;#rB~YOBhzgZ$GYGn^vRwU3i-va3g3SqR&sm)Lo5>jeRI-=jld)Cy8XuW_s>ax0VF@q(xe-t3+X9MO0R?me4#3JtlnNiFQIpK$9DJ=;rxxgeHR1^ANtXn_<r))<%+^MzK4tXTE<a0gbOZk0P)DUg~y&i<$aAn)||em>-+3FXd<FgO;O}^vwKVH<g&=-^kd>Ut^PK#1df08*m35tCJDY>+WT(zA^Ul{t$;}W^S50-5Z>fPmv1rK;9llgH{~SPGv8oUAbzBV0$LC~HA~=f#yK#|P&2HDkXvddD`vu~Dz2)kD*ERF=|OzQG?9#J?YZCO+YR&s;{-6|!NErc2Z6t0_@ld5_Lfp)OUAzIM(G)5n1vXA0WSkM14jeZgrQU_%~FTcQ9-5nVQ5%)u1iyg?cBngh>mE+^}enfc5S^wGKr`i4~3vdje7)+CqTGjTtStto~vunMhPyv<))5QskhZF`?{BZalD}A$2AoSci;8pXO)+YX6(BaDk6dzz}*aEx(_g}rJHdv*e3uQkig>BQt4CnNp4d5a$h7w;pie+RUcVpp6>+>(HUkd61YFRZXPxAFucNWJYjX-xeFG8Mteay_mRmju73Z)OGEhz6)90IzyPPXmfas%ELatQAYPk`&X;nVVH2^U^F!A<@4jo@y1kzA)SOOD#DA;vhhRQ7qx<NnPerQZl<LtGBii-tnp~re@eu+<=|%1mCO&<7EY25Nsv9hO#<WE*tn}<C6Nkf9%9Sg&8J_d6C%1d)e*HM|R;K-?`ZCO>>Si@xnoLC`yIOW}T@;$-i(>tTqvl>+FW~j4eY?6J^A}cjwaj{Pe<UZ|@4qg);~}~YV~Plb@feDTY@Z_#b2SX*sc5notJ`-$Ne~5j=~NuC>Jfg3E|MR|l$a5yD}`R8aI9>RB%OrKPG?W|5tXEFE~E`oKa^Trx~<B~Th#(Z`vZP1iKOAr-m)90ekx0TA70)yf&@qJ!>GKn#K;-k8P#pOCpnzim$$cnoD||qx0ieDjQ#<~N{S(;5_1Jb;za~iAS=V43Xmj)`nx}dAE#ZF`)&OyouXata<i?bj&+a5?e<9rAM|&xDtvqpiKJt!n~^nE7^DtzfJ_Bd58{9zkn;CO`I&Wem7u4JAD`lA{)p4$2)ci+(8Rnd5J>zuAkLFWB+_-#wm*@PK_WHn#+9QdnLee@i^)9T=ySW4C@e`(Eb%eo<7;JYL{8Fq`a}#lUgSu2#%&ToqI|bFvs_qdDJlb+wsln2f#%c7Km!d@Yye!iV3N9K-*mf2Wb$Z89kr71uPB!3D+-QGe}e57M-WK_c#%FaeD_Iy2qXbM1wC|)VOWN)R4QlnTI{tfo~uCuSX*cUmd93~EOgl7fDe`&e0!D8IxC&p<*IcYIkn(h@wiAx70Ye%wVJ{5tk6NorvMB15JNF&G|bjQ1gvE=+Y1^R7&C9MQV@9)1I(6zLk}%Hg*y#K1|}5=kTkLhK>|}I88h^tM5Bri#1WCU3M)i<qtGLntk5Wir6@9mNYaG*tPezC5FA611D-ZGG9fVT&K^IHC89o%_<cU3=?i(*{yNsouKi|HqC=C~I*YYTXE@7Q>vYDQ*4w7DhB<4wjKdgPooQU|ww!fYrn#)^HZEIjIon};HLPuRvzfj*XE$pZr*T))R$uMfF1wf8?#+19?A6<~H{&dKGtQaQId4{LT-IUdxQn~3+jNJs4c|{O@0}whaHloA+1zP*v-d5=8h4q^_-0!78xtLx5m>|I_sICbWSzCW8T$<o5w|F+&kpD!@Z-2+1H6DODlu017udb%%99GHcILAMD?|k@<cs~u-j!CN#=5ONqF0D-L_J0*(&V{Q4_K@iAp{mGaFD?T?lVLSA2<sq-Q&RW1^AY7HA)p-RV2c`^8Lw0$@eG6?-Y(k+}kv+>onO1rrd<fHmz-3z1pqWJB)$XdvD?tXAmQmq#4^;&Th8znGwN6N<0L0QsLi75{4X->}t-xN0UE!occ9A7&^MFu!;z&gQm)nnk?k66G8v>=pKv1DW=+Xae>jTmOn%Dy6WG@uuQwOt7HXwl&4*glZ4~=BrQSGNlH$io#_|((MpD5DTbiUM;e*Pi*nye<+v^-^z<kCyO+{`NxV47@&L~C>sNNEBn|Tz{)tHa|Ep=W>lSA?>$XbBxurUDeQB;!n90ywL5(GcVP1Mb5E+&`tWu?qKWPj-r!>3xCS8@y0Ko;*1_~0;p~Fs$lI3}GG=(Xx9pgOn&h@s*lX^Hl%W8DgC(aFNJxR%u^r@*Fm7}Y8_4~_3`8s?2)USf7yM7*_$VHzDx1XtF@*JEh<zXAU6e}#TQb~lfN6N8h%s1>~(~(M1ZL!C**42d-o}!%2IIio1=Eg*a#|VwA|HDMeV(d0w%|B3NnE2RS{|yl%HXNj*L`6|6gq31sUY?KRN40Bl_i|YsrqRW^e?CcAc0i8J0smI`q4)_u_<~3!dR^a(lygG1C_<~7Ed?NahibLbv2?7xf6;MI$NXA1IboonffhG}DhCAxLMm`bPDPSG!w*S@AM)P|2Qcy9sa}Wx=^B^2**)Eg+Z!^1Pz>X6#bT|3F;>ZUPS+LJ7dw?$=cn=mBr7cyj7bjVILYBM2F>I4@YI~3+A-YO4QefxF_D6?&U-?f#kd$8qJDk8PL;XUo-3%!@9C;MvkWmjR_5{0t|MtBrD9JWk%ba^%l&*Gzo??Hi@K*L-O5Gz6)g&cU$PWIPLo9X6B3D3(JF;~f9WU`#^k2jGu52a9CeZGMP=EuxJd#-kFeuaU{_{%x>q^><dg2+dnO!`qdn5A+(jz+WaVJGN^4uE-N8S3>*R#2rI%vlr?^M8#HSbmKcr%lzLt2<r$Qg{P#&Ue4Bt@5qM^_ACmyY<mr`g7QM#h29#80k{<7TX08c2$g{qL2Q;2zq@|B}N7#;Ztvrv-1ko+mEY(^0g`Bo{;VM>BxwW}{n#u{f6wL$1bg+ifH%UItsm()27C1KB`%W4_xoM(r#&kaUcQGyBCau|2O<qR+`%P{6FOz6Pc4Vx<}K!G&=<>`G+7?y14B}GuAnFd%G2C~6vm9nuxL9oU)TObdjO>uLGlwjEDI@Oz9+diO|Wf?75?7c9qPh#T&@?}MVH8!Ks;IvF<u*KZHSMwuK6n&&EZh(}0!$C@vARTnit1w74SK~JCLDE8rL=mG^(1&(4Y{rrwO0(<QKc7*==bO_bKj4W!0V|j1S|LI4%XckH_64ZKyOit;l3G?y-sM!w(xTed>j}wv;<|W|^!(&`33&qal(F(96i(%Tn_$O&F&e@-8<q!^PBKfpp0KPDB72u$my<YQSIXp1l(;?lN5K)`1%eo)6v|P!07&(n!}r1-^eYICsOreqkdM?*$RbOy^Zk?8obPkK&-wHJPjqZ-Iyz@$x{S7-@|1>#&Uh+oU}S6=8cxg5p2B2U^C**zkB*EH1rQLDNr9oK&?C}QXr4j;kx)pc$}})&n}LDB$R?n{1dM^!WDE@)CML5tn1FQ#$7Qr`!2yS{7@KB;3?Pi*)@5WI@Zkj-x-G*<fP{_&K4f5EXkfC<1Q@8`Z5NrgiUX#1cI8+^n3Pl*nMjcZ7MGLO7OfULh~R>iS0qsS3a;3_^j1!EwN5jwZk3}$J9KKelGUv;C-t(+Dmlg6Ex9hX<hl^q?ge8PAz3c>m#%nC&qxH4D7`2kzN{oIaW3{LJq9Z*2uVt<wp=p-4Oo<}53G{iuo5-l@1+7-8+acQjbM6|de^Qz(!P`4{>!6ah{6|R*IBEWU&?92wK~<<I=0nb8mA&Sq?UNT^_E-)R3#+$ZAk(`QsUrvIFyp-1ATIc7bSN`G<i%&9*;ULkqA^yNj;S3g(4N31W|?^(BoFqC}hdWAHQ1iQYHTHl*yAk*4*^JrcBCRZtFn~;)sM)6{70#ozD|`iIJ$~Ee^l+l+Ro7uUsnm7g|16{aRbGzqq(1|HWl#xN5HPb6^I*_~;nnfsqU7@Sq1Q%N+RDWz1s1=}zm6U7%go7n^Ks-A4uq4-ChHBQQ)r0Sldj1vJc{VXFqaEr7vjBhVrOA7Zeq)o=zaP8b2-989o*0Ui8?9BKe<I5Iv)d~7m2vg;4=@W5z%BLb7LQu=zwiCX;zwW!v8ltY3ip$a#Jp9+y;=cLt<oG6MT9Q5K)k?$K#np%QXdrC;zp`dWr6^ufiP85oTD&3#>#^r+I0!0<StQRB{BcbHK9fc?xL}j$=#t-n2m-~d{Pvj-y_5-x6Uj8H`q*FmrtJ1}HYU%z#oDlr4s>(q>{G-IUfA(0VF41#%q0;a`104J?IpD#vG_X{#tVo4~MZDZ{fTd+JZiaTj2rM?p7>Qcy8yKz&(E-&Oc=|?*vlMj7U6s+2)jLfd#i5)yA&UFSw}&oNhT0R1>PnW07#Jhd;LPXzKI=ned~UNIWoz}v>av0w8RreZE=xL{t6++~A*=wbwpOf=S*&?T+8LX1iz}IeLkgmDw6CC2lpq{e_)+C}@h+az{iBPX?~;}x5heun(a1a3T6{4lA-Q88HAaH54)!E5Tv{XPSUMGaN0MaJa0bh+qnz}}9%Mvg%V>-hQmt&<8Ir>=d|hi?8N-i;qC68ERJ(2kXEtQ{aTja6#GKCM3JIL+>l9a<eJACv(+fk1u#Mkvi=y-joWrOT7AwMJ1OOBi0D~|9BtS?el1PMd@lX|hRAft%$xr2@*eFR;G^Y?^MwtPD0T37n0t5i2qfKaqC}N?4Tu{Z`7&?$X?F_J2TP~}tUvlT=Vc<@#G>Z%EmOz@=pw@U^%{8lhDozc=hlQ0I|I^2J^6za1wRrJ{(ob1bzG&(wF#5>!%w8hacxPH;cjRUtg*@Ev(1bQ9irX?WY(ktaN4}7TXvC1%-dh$o*SnK!zD9DJ!Jf0=X$y>EM9A7a&?l$oIw2~=3Wx*Q2_r}{Ot1BAh_&j#e)KTVU5bz58Hm^-aLGF?YX^p%Jj4?gllAcG#@fEhLHIl76yZn$!UdWbcS}MJR2Cp<lO!w;Y$Lpl@_q9zCdLLepvzb24S)@oa&@IIGhvJZQLFh|93?^^lr)q@VS@RN0@<h2=AW%}K8Px{?j1R5uB~$!(<TdM=BY_}g;mfMm9R!gviw_f(CgCW#D`)$UGa}1!TXm>fOag`N(wF9DilowGfEs5xo(GZ0dXj+ARiM*;kfyPbw}o>L6x2HlD)Ob=|seQNtNrF0x?!IO<TzB0M-})u@dw;YbJ==FBVs^JPycf%J5XEGv?(HQ`r0J*~Ui2m-b}!jT8?DZna{m`y*wsInAWXlC8sE&f!^|<~er@V>?^3ZQrZ}Ill%_FK19CK0OtJpOdl;VYwbgt_h-akoK{Ha8}AvlNma6jg17BI?7DycojWL-eTFl0H*J_`C}&^pzxN6{Y`U#st#IhGm4kNukVyR(gheOIvFLm7`SK)J*flV*$Bkz7)W>WQYsrWJEq$c?qVOZ4MU;G9Zg90vb?bB3~JqHcVuUy!~LCD!#WbNxQpbbv08|~!uzQtbK%P8ivX!U@vfc@x_pN~h2#tK<dImyWQ=yoY=qAvIjxcom@Hv>@pkCsKhy-P!ytzA125G|ccLN~(LO<0aOa5JTZfkbR76v57Rcc0n(J?IJFBqdB#iHClBgWJkeSg0h3i5{KxRbe6-*hix#dspo<1XRXcv8GZIqfokZ4Q>YBH1wpNP9m@^Yj<B#9NV7{VFiRlFE-HUfA2QNZ{hp;Sw{xIn^O!t@jHV{N+Bc>&xyC1_<T&x;DBrg#)rC4rhcTaCWZ^=bv8mtU~F8EFQ@b6t1C>x}ZaEr!$8+PZOsh9ryUtOaS2JkLDeoZ_#DZxUMh{~TuD#s7zuUq55zNAu>)yWu`y`C_zgIdH52mIBNFfN<t%Y(w0(Uf}_ga<m$3tLHl^_({0I&KVAo3EdU|F@RX?MilIVvrL|6OIUOP`GXzphf;<|a}?6&6G%lE3$ujV5Y{qSnxoarMx@>gS}!-d;IS)cljkJrL-vVJ$EYN#;LO@IOs;&DPVy;uW|{L3G1EYjYEbxdt4c}_$B}fR&6|VlKQ9QWdPBTwqRGMlWN6U$-t}!>v}iW%d|XSXg+U%2TDw>m3h4R81vCw3&hM^8kAi-faBIG%B49>omOixDVK2kyI7P^W*=1kpiw%H$!zE4WsxFBe19aUaz<8;`+7&Iv_K$RlwMWFw6F-eatTJJ6W~C@i9S@uV>1Nb!e2_p9SO((^$uJJGT@E8sAsXw<U^d~Z9(Guyk<}p#eaCh@=9fCj)I-1yo>U+cvw*TyV1ft+qpF0$x(<{&;WMRY1OmdBK*&6p)=_a*o~y)Yn#Fj@8l6z&>H}qyQ3g`}M#8<R>NPi+tj+l|CouuY`@ID3^^U}&A9Q4>@gcw%dNW=6F#L-dRXJf+p%R2Eb|{MK=B7q-i5k-1qny+~PeW?haIa2LMR7lU`z)HcirT=9Ff==u5Q+eSq4Fk;GtFZ6#0=K$AQ}iFeu$b~(A1``<RaPCYN2&`i}p#9)_}2){#|o%p=bakdD>}46zzAyr;_^l_Ft<NUV-}KlpFZ68f=oyM^{F#y~8+J$*F16**{1NMBQfp3Z8v@i0+I7KA1+TeQK;AMA$K+ieC=!5}?t!+yQAPQjw165uu9xL!W>KcdN8GN~+Nejacx8{h4D+YKVx!r41=yx&W@V{R55*oHj-h+=W!7P8WoT8v1mU`A|~ZZ12E%5ir_IFT>TY6)cCWbG@L(1Xz<Pdu9%g6|ztb*`88K;g{yFEb=pkY0V3&kBeVaq2>DY?BKzNegE_1f)<+@0YccEXb{*9DBPJam_fK<?~}6Cp?o+{$exb@JtQRSfiJKTP6a_|*i?gB)pX!}gf?wQq?;tx`WTKWSJu!eaj}|lG7+F`&K;u{C*d$;gUXAb8V=ePcLM~Y1sg-``!ZqTZG#x}Uy-E4V6$?!L0uc=m$Yz2ynG4F+b;`5MGps!dTfLMb?8pMmEc;W&;_mxap*H?5+OA(c1E39O7Ej=5=0sV=>|qDUkW}$JXG>f)exP}x5K8~%*MF0fq}A=phL-rP4rh7{ILB1jfbSD`<(3lu)YAbf>`m##e8TjmdRc|dVurP*eyn02~+*+!!|xp$x4^kQUXwHqqM@V^P3wSOUV+Ei_7cOeW}#6wSMAi*&h8X&6?Lpzq}L%7;46>v}1j8cTcHz8Xw9G@y;nzcD{HBx|4dQ$KPWrl0wL7<|HZF!%{3<F@~-e+q8#lt=$PX(O4xw$9pNOO%R`!ac4EUlP+F4(llw{6AgX*rjxjdD6#r#B`mQ5KZUFp=X=LTHeVi5F-9pB%9GorDWM-w(-NU-Gx#|fdR_N7jCg@H4%f=%8kdwOD1<cFEV-Cb8>4CLas`nTfLMv2u^WabQj1r#kAF2_<S`p91~@Upt74!gfNV*KF90msX#+ci-(B$~2c!{#1T=-I1jOKx2OqV(b7`e&wkXbWf=0yhjYv{ZtvvTfQG_mldjOy&i;bu5fyK&<55gW6O-yFoE3?V4F-v=ESoGWU`qcy7CtTQw00dBRNfIR&;u9`yjc7t0ESiYk%0Vl@MKx-tP0wUAHe04Mz8AElB_WUox94^x{MvO1m{Oea0usE1=4Psdj+DjNtP9E*KGKBI(d`awiHegQ)ZL|MR>H6aDP%ZAcVlmP69L_?DfY{z7uJXxQok*JIBN?~w|HlL2YnIp&9;s4<91vpyL1vaBUg4!M2*~Wp*@}cExzn#lRw2K0^>4@@LsTL+NP&;MaiGTGLS8Tgy9e3kTM8Vs+I*hPtWfq95>qg`K*G<88}9ka({l34=D3Hr*q}#l*5-PKQIbJTtvat%8B5bNl$`}a=)6?@FZ_Q4?t|TLlD_qJYw%^s_ECUbY#huSSKha{~}FPE{Uxt5&~cjmP9K3-vYj#SJRsAvQTwPp(yD<Xsn6C>+L@>Iydi@noU#>BC&*=pxD@<PCIP-`4Jux-E=nW*oG>QCNeVE=iM?-t70=QEhpxQKfu{{d_7MqSW2QP)v#heR_2LXBdj8kgW~#b#li}C=(#Z+M&o&+%)_r!Pn;;VZ#q(cJj5&=4b*2x&zXOi$du)8@lSXeq~fdTI+oTRfIk-lTf8Gg+mB?}I*Bn^4;t;QdcWqd-*~l$=?npGq`HPM0CYR8Z@1sgl*$zlsaQ6S@fpe0*3>z$V=nykNvdkA#a0C_-r51eOwlij3@;fQ#S}cr&|!@f`==M%cc}y30K{ubOqpkc6Q~9HL+YuRK%wnvZg@0Ya*2o0kPPf0X!24&=&~Y@gJ4dek7yi<wDWdK_WS4>#P&p$<wKu*`U**OW<QM&+%tt}Z2*<lLcuE|T^G2+IWQiu_5$~H*xj;1NlBNUd0fSyl?cz+;V3=bBq^`6EJ+r_HA4#mO16c}GXIXj$Z|5MgbIY5jNk<dSzejV<+^f(&u(6rVC9ANE2Q$0QoA{By#3#}`xl3(9_J?{$>i$tHF7bWEb_Bfw*Jp@N5pc>oEQsp{IaEZse{g?eLYe68s&E2`??iVw1={Xt6|Q1-pnNAp>Ta5UvG|gD&A8{xm97kvV;JvA<7F=LdjOV<c^<e2{+x3phieX&=k4K5vx0<N^%mExpJA4DnUZS@D#PU8`i6waBVzY9x~z}Op;!k$_{bO#}J87#BOX?244(+5GKT$r3i?ehihU8MNq=)6>uRg?_@q!7VTE}5K3g(&xs43x2FTo-h~dK(;XB6%sCPBY>fLM&Ebxw`ct^xJVT5T(3Uf4YF4sC1_HXNOcA-jnpAObo05f`p1b|`S9z`ABZLk9tB^FDwq_trhs1P)I}Vw5la!8un6BtyO%)Bim|^Dtm&81lb~2^j4|tjAADdS4fLTveD^k!6QYj}XE``RSjENDY4=b3RS29V_zAQYDVa+Z%3A@Rfk@|!)$Y0F9+H8TPD}-kk_M$@Em8d~OU^L0rRIbIweT|wdW_}0$il%pbnj7ROLO@3{1FqP9=+$iln#MdiVEvYn2vVZK)nB^F89t%^oLsi<2r<~)&na!)<XVt(0ADMg3X5MKpt2ESe!g`e-SR*T30wl{C5JX0ZYyTKXdHBjrheI75YK#UMeQM#sccuDwEv-rr+Abf9YHP?FTohjB5*WF3Xlw?uK28ikf0nKNeX@-rhF~s!osGE_LYnQ9HdjLxaEm;5=r*>IA4!H%6ydLmlprz-FWCOLbx_`9Yr+~(tlmUPs2m!O7m%{hv8bc@ZPLO3<&1P=bz8$BiG1g133Pa808=!g;3{2AMEZNCs%MTKzABynti#ES{kra)BkzrWa6N8zssSzGx8K+4BYuLTb!a*GFtZtRocUKoW@t;wC5&82}prbV?E;Gdb<!T8sEep=o!U7tiH<XmHuW#T0J31mavDYwXb>9(S-Hhc7b6k_ftKt_ArGk^%3T-EBdk6B<e~I<!XIb0(J)<uIfpuoKH?m2dh;VH7oifrBl<8iYKX-tsNvSl<BAUw?tO@E|>`Zmgw%oIGh%-&EWVTeNkheNB_O!nWw8GQ@{)yD@9F8ybztVC>isW?Xy790yI1Y0GWpKH8CK(Zh9!aKc6nCG+WK$_XRWB<XNA3GK|jq?^nblU2+)votYF&>m6<Aw9l5a)4EZ)-pB9*wm!hURDevE1rB6IL*RQ{QSb4Mjr|3O=qDm?e2PFnDDvKVV19Qww>qI(ZSM5Y29=UWcv`{$AOFRo(^(^YnISI#S5n?=5D!x*M@vRH)MBIZF>hn%Dw9P4MFo`jjm#zkM}|mypzbfj_+p&26x~a0sG9$B%>_N6vQY!oPMj#Vg9v;J8o_PAe|)})*8*bF$wbm><Yo1iIILlGrnE$t0zH)Y>V?08Abj>qeh{9h$9R?8dOe%MwT`^&BNKNt!1dk4pL-f{?>WW|49-DM(~II{4Sh+xr@RGm`U0WAGC=7|<ay2V7lBqoAOMB}z<s&@^%OSL6ErshvtTQPR`<c-$MRn!Dwupweu*Y1xf;64KSovTWH6&&?VBK)1W=Ine00k(G$^z{VcbrS>ix%l=8br=<)Y}Dlnb3$lVtrH!w*O2GCC>}4H;OGO|$+O$L_Gl;IkmZAF31LZ6O{S;L-6Zx}-{(NWS5sSQ{}L{Es^wj7OOsRdoU@8Jv8p_gAMFo_X0>(X+^|#jGyhV`bwZ=d!Vy-fnnT5aI9rj~EO#-CjE5KkrTL9XI1f&yaiHH_^Sl^u`sXg^vO*GDuBWw@pKq-GPf-&{(HcovAGiMRmH&k)pBBqi46?o?eSjZ7qw-AYLO=8UGqnA|*^vUj|zX6%TqpD)&zxkmM<WQ}lQ(Bf59hI{Xq2VUORV9MMCz4_4s&sKJAm59-0IEFt)?Q}1n-{vPEYpM^!}S49X0#5SwCBD!K=f!M1=Cx=G+8#K57#B=}`!OCUK0Xv66nJdh1IjLycc`q)@l&)I+9a-6eg_u>s6f|Fjys11dViZwnPo<{wF(tt%h44RN<vCzog-ly+2`dv*#p$e-0>eW-p#bli>+4W8Z9Ra2+EE?X2h_9x2p#uQgSl~gWF_!?bUkjF-n>GVf`Q`O@yCH0j$WDX2PRrgq`xbrFiVjZLi^Mc@tSiSnLW<^$E(43d38y*Q>KY^*@Gl&XV2fZ^z?bzu6@78PgZq}X3bne04(T|d1yIpk0>-;sW`#$c95_ARzl73%6`oP?d+IUPI(;6H+YF#{Owg?xEN6S)Uf&W&G?DlJ;Wdlhm#^q8d?dwm`=P*@~z`0p^E3)QH1D`l7p_PugD}yC;AbH5;n!(nOX*k!qx+EBgsa#gpr^wl6PE{`!vH*#*sD_=E`iRMlYC#&OxvXBGA)OW43EiK%DUvusE&WYAn~mV_U8jAbiYS86<BoEb_7P>bvMbH-+#lp)(h|m<4<4h24iKD?_t-vT5L&%}uyPKdH&o?g&T61@Ud0!17srkrCYS3@KD7O$qC)yxg1Pzs6=RGnH^V?L8m8m_@z;9)YaEydbI4ouYmNv%nc<*S6x^8gkeH|6vmYG`W)LR7b<DqC|GUy&Nv&>nZp6r%Qy8{9UytC0Ht~O?hJ1ip4LL99XGkkt!vgYy0+|i7!eqZ4eQ1HQ0>c7kACB@XW%~Ic)f-)w_#snKW^!NZi((5KRt~>tqlebz>ak+f2VsH}}-+Zk!$U<(dA3r8*RyjR@E4!c63ivW{y^V<9>f>w*f!z>p5dam@K@2U$i{Jvx_Wn(_hl5uaG}<8&dFM!Wdi`}=Rlu)VG43|eJOcjX}^TB5k@Ivon)9hSogW*JyE2?#5s7!(7458EUYp_x<|xX8f{v4EiJfC_hoEA5xH)at=p1Bs@hY=PJ6J@X6K&M!>NqPSg<v>k|9bxOuUp|rT$Y<Q-<)cN~MlPb=3a0F=*XfmtxPz&x0U|!xfA6auqOB};wx9Aq3e8A(Kw&n}JGDdrmEVo(Xqd=2_<1&1ykl}R3^G<cihg*RO_cE!xBy@efY8*f}0W*rw%XN__``dfiK+|DJzd#uOP^kr8Y-rR^I_SC1lCm;C^p*R1#N<K^V+UULCU`X})Adisu+fj5+Qknz*GMp-7!{x@%z9_pM6q&VY|j4cA1{+8o_~%_^mgU0a~AggFli-N*7tr8BA^ctn}IL(0RuHGbRliHz1;IHSkFpW@bQaooXrvJs3I7c(>@weYSVS|<!zz5bVgS<QWvDSC6Pkb09T&C+ZdMxh%+N38_+--S^tzbBlS~f4a>qaH;M0A?-3x*z#8i?*Y;{#wg`ZlTw<0&sbygv_dAKJ0HJEIIq83msv{XS60c)nGLE%3f%mZD+f7nU4LyJ1A%&_%Wcpfm#V#a;Fvq6H7Xwf;YNh!)&x8<z?P-%U+9>j&{nB<J*EUxwGeWMiAXWuwO%XI$D%6X~F!<YyIyCbv9Rkhoj{F%PfEN#8s)W#)7>o53_Qj)=VM#l`z`eko>`7?yGzRmGk#Xu%BiR;!HOPh@YX(odBG#O3h)E&E)0=nOtS}Qk;*HkaFG%Wxwg72pYaOk5>CFP0sknN35V;Q{FzkDOOIR)G5Xy;{r-A=q9G)~4C(N1<Cc+F2&XE4gNbIlP#n<J>%N3I))?#9=<ge4=){s+1wQ_Y<XVH8qsYI1KnQvpujkOE1z%*S~rK3sO{ZqS*)2k@ac#85Wg0`tH?x-Go0a<F*!xueYcK*L=|30X)<5C>qql_M);-&4>JO*}4k{Vm`>a}}2`rbi1#DRbx40VF^$AzyADb{#-0tQ!|iRh;opdBp8$ZdL1N_@XfQyj$j&m!+g1fNk?gsqg5-Z>s^js3EHZMGM3%0y<#J((YS6&3K1Ta(&rL^xi(y4S@Z@Ei1zaXssDs?$9o9pLr0>Z)a|Qn13t+Xa*uM$?PNszl^G7mXSWa?1p^3o!!p+7eCV;i?JcFLL37V7i{YIJ#Fag}#T<H!&emk}&;fYL9$hsWjQwQSdwqy!IVZeIA`YqD6(+E+3k5D@~Jo0ZH=tND#7E^0Ih(a1})!_}u7@Zo@kKCM>L#$1L~^*SKL=!1h_d<iYG}t=GXQB9(3iX!*7CS9Fx_+0t1#ScjRMd4(`78-PbgJ>`g9RRVlO*o2c=3y#I={LYcJTsF0kPC$%NIPWb=Q?QswhNDs(3K%(RC~in7F<gJ5lxPnu-~u1^{S(s(|D)BrsmPiwLx(TszB$%48<y`jyepz00Ea~Q!WPj5eFX{9YMl6kRt~2Th+~DoEFf-?A+zFNau%_^P8+}07Ay<a($}Zux1LHv;R5-1r4g6PIsXSgv^%PW2lTn+`SX)(NClU8{M<$}fhtP45Ibg>4~|Xwxn)X*2VfbRgz;Y}FQG2@zXGelvsFpYap<9$2_8!zA+Tm1eI}(>qVo~xEd*Q}>Il=A;Q089f#RaexGNQrKC?8%;CzQ~ZqIXg;T3%Pv97FPaQkQ2>zSay*%Q}0Lv=AK>C$GW<%l7*BG!mX0LfgL9m{4FNU;N6K@|@`U#X;#O2!pFM6;OXYQt;x1|AX!D&bX--@hNw=4!PfFW<J3|LMy&xkN5uL+>o|nF!F{qnT|_A-~$c{49tG_77)y91<!G1zuxS({=Jb=@^1|vjL3*_H{I^TsaE;J$WZhtP)$<Pz#OXb<aoehpu?^v*;zPl^lWp@M)&%3eNFJ&)>`QaKJj#rcHG1-Y(fT8Y8aI^5BeM<LG$w;j3VnRID)cfZ_i)TZe0OfU!8(t9ECzli3xQcX#b;0z`tYA1~7pV%OvP1B@_rL>rcU9gyHUfiEAFXo&-DU5;a!YvZEYH24R6$!~=4zAsVP>kd!~11~Zi7+n5Z-9VU3xJexi$V3NX^Y~3*i|H5yW4#M}7@3nf56I3J(Rav@0`QNgeC8ZRGLIAji5D^;iilsCzV=)t-Qyo<PEL9bo2VmaNKI2!oXS*?M+~X3J*#))E8C`E%&b;yi>Nf|js_u9cDnqRtWO7j!#JNXz{p2Gy6gmOP*CWMlgElObMogWBQ^F2qST2r&vnrpM~}T%9yn7V@hd4glQlu<BlmxObyFN9WcPlS!0@GpFB3;v6ZU*(^57wM?0du?YW}#C_YM?e;w|Fo$9K4+R{ofdlP$iOA1e?iGgLByhAf_hQD#U}MwQFaQ)WM4<i6r&wf)?BxW6=sn_33@X)UoNNX?48Zj7r}*3Lf&A6%Psi#sQH1+;lj36mX-B~Fi0iqLJ%)khUsD8Ly2<v99)JBZWMHj@LfNit}(+BR1mRGF$t9e`axNyqc@&c`YDlw(Si9NP)fk%$mxu3e0YF7*L1vd|$(_jcL&<p^V^`fLz$Pa8#V(m!4=(+(Lyr0T(W45oB$`AqCDmmz2rI$8GFHZr2$7@`3QUfajQ<wT0kq}JZOWKy(O33-PFanHW@-*8e0BYm?|K=oBpK6C|01Sm*UF%tf8jQYe6b~8MkY#?gQ*baSHX<gI<cbVeA*Mrz;MVVo@HD-hoA+&8$;sRx|aZLQTlQ7^5iaH?j(LwzL^QCCnXV2lQ2Bsf~e_snUd?^UEbzBhSZJC)iG$61nP6DNgt}7YaZhl}BzU&)C=*yPKYTJ}0G~^*E<A48x2e#zBhR-&nyz?i3j&K`nsb(l4*`mIYA4R<yGs+B!3I$wBucrsF57$bhPa-mgae^=?+FI5Jl2pM=R_sO|MzRYch31pdiKb9#%}IIQ_M^m?vtv1<P2qM13%;3S!xW$E<v$2gApyfqX;0-rOH!h;?7O4Xhe~ANzy8UfJhT?dqLhTtcMx;vvB?#CW+I7w$_T*AE)I^+;PiTj0-C;|0W2>A^DT$MTab$Sk~|hw@%t^AX8&*1?5{beyofOB1sio^(7CEFlzetZ|C7Zo<J5HtnK5i~{leHT;NI~ZSWlV~jj1T1sF<&yLn)E`UFC+<d<KNIBR1rA3}f=3oxSp>CV?4yeidigP=Wn>W1LY`A1(5xaf^)@>Q?|>4}wKDN#V`xZ%)<0Ms;4K8l4KC(UAzCgJs^?%AiH5st&FeLv|FefQ<$t!sFnQRnU6DZx7v{49N9!g3<qL>}$vvDEbjxt9ZUjn<dFgGz}(FcW?_4Ypycmfw3n<<X^DJF6_^f^RRrf!BlEt#UJi7(<vl&1S5V-c_%VUVHb#n7u3<1b!qCL!pF#tG1m1v)H_%Lw>kL?6JGcu6kRr?4!B&V#Wu))O#A}w<T`D+ok-?w3=mh91T$gj1vOQ@DiJy(fnksFhv)--W$&0Z9sS4+M-to>_wsV#1Mg!g>i^3rL@gq&6Up2~5l*8xUm!<3;y)IVtZhD<|Gyo%nUlyzFA-&^{Kz0Sj5$iAq35-lHw=LbI0>Mw^9T3&2$4N>8?LBAQS@t@2`scVvAEBDywu)B9*_>*&u^g2FGRRwIAQHQ^k;gBtGG{FFFV>6co3eL=zMefIT}oEigDqPw2Dxc_~4`BUn6+&eue?aKB%^#nWg>~bz|t^2tx~xu@VHZdj?l$XKkSO)hJIyP`POV#F)((W4WGbU8o;!w31$NxoVx0ZUBTD+~JNy*LF2s!qQ&SmvE56<cXDBiK=5)0IYS&k-XJL06<D;13>q3;Q2(g>~0GD0T37u6Zn%^+vueOj42ZKtIRKO3(jB>BzP8>T1#y~xnAwamkO1(U0`Z_qk2I_2r9TPns}NzqJ~SOH*q6nR=djse>yWP{n^LmQ^WVq0SoV7woPS{-wKD(&<d;cCt#q3C%(LaI2mF+ID0T;R97amz;Pb$Ao7BKP?lCqX2O8KJhci+<6Mz6ksy%R1~WVFg+5Fsf(;exf})-oTe3^_y!;1n4_Ww$yQE}W_7oh-KT1kB7EAm6!F$BF(IKU^Z$tJ$wfjE)N4j6|w6l$p<U!S({Bm)rV;u&Bm=x5^;VPL{OVko!{PI;pt_>V-?k2^e73JE+3GFq2aLp9Vkm!%{TfN+D0c^ttPNPLOUU)}GF|`ZdaoZBt1>Hb^?IHdNkj?o&{Ade2Y;*Q}`6)vAq)i|V2`ud_0wI+k`?xIHIU9M{gpVUUSV?0UMq4-*1@N=XGx;9@4<dHtN5VG2PsqKcYT$&#00k5dKgZ{#KbH3zZM$<EY7f-daO2r9D8X0<U1ewERa0DHu__m37|BzuAlw>}AQ6nb-VC7zVV|Nz;>qrjan)3AV#}Iace|Iszbr<9V&9aNK0aX9^O?AYaP}c^(%S=wYMm3FyyK!16A3v*gR5l14U?C(^e2t4p|nP!uzk$(AFyMq4y#K#_w1o%Fck9rGbtu>!>D$uXo#PPe_BA9YE%-Dq=2ni8GwMou6O+SVCGK%Y_eF0UbS3t9@f}~tCJ85iERNAMi<%w)!8IbQrgM^<q@VpUK(&<427deg$kigLOkpvkId_Z3<#<b94Pg1t~}%X{PEs9WM$COGgmyeGnxtdgT2}h5Ck0Fxya39k`_ku=4Xc4fGUXX#(CYLR}#<nKhUx`i>1|QR>vR+5!k<aX|A48tdRDYUvM1Hvofz#00bdpe2PFf9j%#OXs@$BrdPvmxCdS-%esf=|EOMVIg?3VDDn>M7yh`r`h>^rG2;g8Z4F<210h&5O>vXXX2+bJ0vJcP=m_esJRtdpf!K)%nD@{0PV<PhAyr(?Hx8h-p`L4~t+qmCeQ=Exm(;U1ogyK@ldal<44(3NfCqLiedAwWCL6IgX${3l2{QjpKNki;<q!d<1~vj<ky1~O740rq!njRTH_jDaf{Zv8x>#yBO`8x<lz~{=d9$0hBu}pN_!>O}dVQkXcPw#U(-NF~4RLHNL|Z6lT=n(hel7_{T>r)ipqq|M)^3y<aIF!9!~1C1X9li??~0ZuwRzc>^G-3w8Nd}5n1hfxRXz0NEw>j0eQ#fC3xk5CNCFPP48!8wXc|V=jwhuFIbKQaNPl@!Jajf(%r;L>65>A&k8Yoa5<)Bkro$lQ_u`Znk6!q;4#)uejh$0e!BbLC4^yA((hf7FAkH~=Rd4SB$Da<B*3-{QvCDz}yOIis?<Z9fjmHv0O4v&hv!j^3gP4_0+*ECI3=t_3oG+BtHh7h{jZu&PWuJORS)R@FDT_gvotun!ROL_s?|mXm{8XSI_WfH`MVj^j<^f2IChO*>Ub&I98+VRV+ER!O>z7q%+!kzbRO?%h@(>C=ckA8|1K4=I{>Sp7U-wY(!;#5hEcl+w5+$Fj`h%^`+5RqI&B5b0j>7SR3aPJ`(|ql@`x>~5iq6)7-MQGfY}oE;Ut~qC1Iy`JB(2-?aLD;vLJY-Y5$7CkRV5;fwjmCM>i-<y9Oy^xfQ%LS+?mCZ*^bD0f+l62bEeTQFTqq)UwNpUCVie8{{Py{_l(%taj&N{+}=V@q<n_b6M#3*w!Vvvm5K4P`LAsR4n!r}cuU5H9@VuyQeqa2Ae^j={W#Zd<WzyPFnd~2noof_XmN5i2Xt=5tMc>I2&piTc<fR=w2!j-y89!6$$?1m_-&Wm%Ii+OJ)-=eRHOqmY-;L_q>$mBpa|#ou?<74{L0v-ZE`lKs^H(3!Y;~m_f$B4F&mEOJ8GEDwI8d*K52L;Y@-HF5FjT~q90l$3UUsCXnF2gqpVo`n7iiB0=NbGtHM3=Q$xv$AX6a>$AY$XO9U+0>-cSM)>lvj@w>>F<*TX|B46-fd^L5<^3oKQzLQud(cDx<@5JnkUqm1p8=T~Mt*UmH?6s!;9peo#J0uM+ImK5{>%6G)GWF&Z2++WumDIX);akJo3s96`ZGVP0!~`$E@EAzBnSf|Yfi1g-8VOofLL+y1SJWoD^)NpbzpIoE7jq{>AYd&CH}2JB?d?-{4(J(yBC_7AbRa_+g;mfayyctoziP6-NUPZ(HNo-!9+Qb6_@`4EPCWmxDa$B&R3u`tnn1Dl#-BQ!Ks;P|5fYNn%Z^0HY|;z>Gak*b2LwZlO=x~D3Y6O=gW$Jg`J}<dSjnQIt8L^<0YJISEML7z>9iYckm>WlWiEY$d%G6Dr4$e~@NnNt*W|-_wNiE$?r_nT9tz;K-^a)636t!!Da4})2La%EXkx5nh4!wHl9zI9r{^nTHCqnGQMw!<EP*!}AHu8lLJY+g-t6+gPY~dfBT1`(f(eh48!MVGV2^|q$Oxs`jrcW2`NnpJ{>2!&4i$wO6l+l?I(d7b1#05O9D*g4^6tnVH|JJsj*>L!QSy#~F0xEla}_mO{PvxHfqty3a5gmiH`@t5YTie)WshO+=)#8VMlA+n9-uIL>dc!=+QMh1(I(G~<gN{EE^f&aH4(OTb1h*fG&X_Lgd`NQ0$*@U%L<XUw*1!=OQ{c*mjIjS4@ecP##zy`F7DJje0YZBO0o;JSW0s)_H-}mN@1jMp<&#eZuKp~UVU(Z_IpR>j#<xWsOY*YB*%Yna`iQCaG1<cX%DtGkuhVFGa^20g7c_1(p!6u8-~7phFwm;G70vwLbYlqdK!U`^^U}?T7(TEVjn>|c=1ZocrH34yvzl4^M)cmm8LAt`@T*Y+{?(#L2X-0C?^6mX-7c{L%}^kc-?iIcKTopKEycZuORnRG_m<`ThBh|rCf;|3$25i?7H+T*@m?=!T1U(?$8xCXqbMFon*+A?$w?ue4guQpUxEmz>v!RX7XHNXx~XzN%_=8I4<4jHfa>ozePJw?AN4%QUsZnh+YfelW%wXa!up>4)NaL&u){X$6XRb^$Og~nw#b^jXclQf(f<xQoEw4UV6lAIn`a#u#04R1BV}i2*^sVweU9tSyygTA?6ON!)FlVSpSsFOjNBtIF`GAvxlKAJm21FFjhpOajfBGFxcSnzcJwlSi{#!%1>>e^SKX!is8(C%8h5`76R7Qt_{gD{)mg$I_(NoTA%;T>_W=~=&CuY^Wsen;ggD@q(igpMbWQ$CA&0Zj}aVW+amC+r%(2PC}Lf{7NwK4U|5u$WN2J79c7AjLS@lnRD#KnuG$h2sc?S7Xz1G+y0x;pH(x(VkjtnMcGLCyd<(VCAh}_R-)DNu>N`0Wt7vq8_;ZsOT_DB{k?F6wF+lk`OIIE~R9ZsKmFwC;f#9<UW3o_&yfkZ_3%KhO=&Z{eCiosaJ_Fi`9x|M4;mXVL+>@q27!z2F@`8w6@x>A8pqTCV`>pa4JXr?lz)uzCQV=@_NIcT{6Vy@bZ+%!ZKjSHTqm7Obyc+P_eum=5X}qhyRD7UxTGnJadtN1wXH9cpn7BE4)?TLe?0c&NXKoXaD{p970LxUrfDtMMJ>-%|1*Bb;g{lP9^<{4>KLxW%p9uwwE^+(?o>2yKc2o<wlpCqtfrzZcH8^82PP$ck3+8%(nr}*P5MmKCLsXI?BEi~2Yj)iTIuNuq-_{hyIL%BM>P#VN^t$Qc#%C-VP~=APH%Yu2pV5{!V2RUn5mK&{1rb;BkKOI=3Edv0C{ZFTpS3LIpQDSwugmYp@p5==S(?Q8K27m^&uZ8xNh#O|_#=*Op67M^XJJ{l#zq^R6)U57{NCQ^K1dBHy20uYPm~9BEF8(!>;CFP&svrEcISl0QBzB$(RS^QPM%NYZp%%7u7|u9(2=HV4@rwuP<IylPedW1{~+d#aehhw1Pluh%y+UdRZy%>Sni)VG{GG~A>i1x0I0?J+=0&^cejGoGTX$|u{BmX4tFKBi0P7)y6*xIe-_nOpnNF)LJVliRHJUvHUwC}dI3io#)3466GZ6Qq+5<<p#azSQ1zi<gp`oAwn(mpEttZ~@BqTGEF9>bV#B3Iv3kE*VV|`lRJ*18Ms&ztZ7OmAD7Jv;Y?94IsN{&SkrgEbGx6z(K^XW)0#i8B$~!O#bkWBogw)E55|(4hN!M!~XVSTA0#G9rW@#1Df9c<D>cXq4yd<GKddzTCW7xLnI^v1Hp+3esPl_I(i&H*B6mFCF8x%(qj9egsUWw9A4nL%M{{`5dWrItEj@o1ozJqS|KQ@W5Ao%ua!*eFL3TfynEybcDaT)VB7!A@Sd-KtDM`5q#8Y~fbJB6y+6sb9HN?$B0B+s169Z+a)z+6|*QYIplvjM6Wxte;{XMG0p^7&GS1lTc$wKdq3=k5I!rs&Hyh8gE{Fr`ytFsK*yOvxw_ATqBL*Xc-;-nxB;Vnat&8C=L<ArUmTI!#|{*feb(8gVoqPbNz>mnYLdUWvxy<+upYzI?^T<v@SycF!K&A&b=knJMQuReWAS{Xe%%v0=!|=WQ#+n9CT=Z!<qy&Fa>AaJ-cr&v6)go+TqOZhFKpJ`zRj-KPgT0l;90i-iGc*xFR9P@)<dB=nYo0cmC4SKgh!S}AqfO=Pur5#ZeO9E8l5LH)x>O3sp%BL4#k!<g7huE)Bh8k75fCkqd+rYO$L5yBi%xLyjkmf)$o#!!#4LXoZ7-~x=-T}MHw9)#(d^-alKugmC~+FUtwwcJOUy}4GcD<b4Fz&<VxvMk{3O}&&JLlQl}O3=iQc>7S`BYT9GM-a1Ift*Q<|G(IS*<{O*`ea)qttQ(%KH=y<J>Gc$yLG{3KOMe!v|~jV048!TB{19xt$eTWZ4WDl-dqVEVi;u7e_*nyPf>(yCK49`$Q;eR;R@tL633;2V4IQiX(m<$*K4<q@x`X9T&}Qwko;@EM>p$cuC8&LNB$RxlNy<|Dx@GCG_1##i{*}4Pk0dGqR;5ueM#o2(hS74#D>{o>G-(CuzMU{4g#2vg65OmvZH6MKQx_Ap--k3SCB}E1r9?f7`5dvu*M4ZW)F3RGIS{8>Wk)Q<01-wguxE>hVcTIK?la;3gpZf!s!_NCYNsJYo@JUztVtis{Q_xu-dV&YVgS68*tzA#`;DELT;*5ldRTlQnG9Yk_E2JBT<EG;5rOg?5l6Ua}D9X{2YRk&4+{?Dw|pnblQ=q{L!)qxNvUttwPj&5@#CYAbn*+#u^t`Uc??5AT-h$<RibOWEJlqSnr(JMskO`lemuLl>eg&gD_WGlj1FBZy;CiybTbQ^v1Yvj600q*{78^cnGwl>L8KV-J@qqbBpOJo4edtnjN}8NOgDaloYa;k`bMcK9c5t>oBQ|IgQ>`@xi!WW>HVy&5m1bN%XDUwD+K!Dqx>t-DhojE6wk}&)%Z`_N8eGl~|!-jbmge(tYw<q9|M#$+OqK0w~-74)osA6yg7)({!wL|B4Hk4dqpPuzV0VO-RqoR79m~sm!sko_+r&xAl$Pz}P}1+i*p!EP;)pygZm`#IuWJ)TO5u{V*bM7vW!+J)qshuH!&N%6;#3yrtpBefX1DI&Bk?_6njEe*V=Ma7fuQoF1o78Hr1+Gxl(3bIMrUd{ZiBG)QY|zzay`g29qh3<NTeSWhnC>BP?h0`DcGl!7NHI&WB@4gw&MqC7xiPXGbpRx8I6w-Mx=N{fBw`?j6uGou{+G_5b74r)v;Sr`!j_i$bFi~!qDpjiuAylhI#;zG$t-r%aa3Ify|XRN4=J~jE);%)V=l|zgPtNVaiaihW^!@i4g?$Kde{GmF4{4}2G!;U(7TwkhrR(&wAMHcCgv|vUI>Q9iba&;CHa4`NtwEPX%9%{#603qAFO@8c7+NOjdG9KoW1)PR>N6KtFMvejGFY)2CZcMEB2yp(nk9>5=diB<rF5v(i1=n12PV`*Xj+hdh6-QM|n=%Vb$k#g2taS}c<G9PbbYMzKeF?I=T&Qe-uop^DM`M@r?}|hSy<-$@K1C{F8tt`8cK#YR#OJXAtN&U_eadZPgjYp#lE&BjTCW!58!MvG=){Pg*W08CJIG2Gb#hC3kF8MbkQkY?Q%7yzM%B{^*SRW7DAS5)t*;!K#@#UD0#XR<%{Z86o$0`XG6tjfu!1=cb71jc9k^~c#;hZK`Jl(li#mA{xvLO+zq=DS2kODug41X4^psLmC8AMfm^^P^7kw%UfU2)NVsnH~Q<}>AX1Z@um8c@(f^HVkmKDPUom?M&KPv_m^>w1u1jWaC+%C(>AvC^>PBJ4`_H%e-$m@W`jJloO(kLlu_lMd{cjdZ6c^3lo=`HJR2d&x>x=GxeYFT``Ev<NT$MXGIP)>Hq0CD<3_sMS5OFsX^#^*2siUOw>{UIe+n6WP#^t2X^HR#f8j5B3Tz+iBrGzOE=Xty#)|D#X~2Eja>sr?&ZWb*1Ipc|sG9CUU?C8c{DLxhQ<%rOZ%O)s6?f0b$M)(?qN&HcoDcBWdKb{fQr-3~Zp@cvaZRPOfmh2lk7GhKTpp=?WR{CBK0nR5wLbwn+iY(rz^mYNNEY3I&MZQ?e8@~?X`EO+LkH9%djoXnOw*lDZcs&s;l@r42YlF|lmoQN`C!NdzN-dp*R%M}faoA$<Fs$-aNcER2zO4Dq?RRrR?o3*r)H_DZ79B^<joXfz8CD!a3ycCfA1)EE@dt(z!B~4cH)W#t#l4Gw$+}g+U3g8~#&7fP*`m?+%BU5(G2i2+y+Tr3OS(mM*M;8s@enfr>a1m}C$J_w{y^yAe+Vuvxb3KX<K#E3*2wVUL|KA5g$5_9!VIPz;X;PMt_5*o!qsa7E!vxyw=crNbt=8^@pZ;+xyOxvT4N?BKIHQG$lM9Nezsv|`_CXM4C<P2mMfo|3szTHH!eB>aalvq;spX3TsGY%!?IRBRT9;o0fnQK}R_jjROGZZqII<YGULRU9BLWpq`(Z$uVOsePFZ%(BA^wJ=TVvLD0UWjAkh0W2=}vJiYPHBIO%sngG$l#6EpdVEf{{Rc_@8GU4o^nR3P+|UB|>2@X?4(3g|#5e8%!|HmZTdL$(j&0CSE|%|Du2^J$4o@%bn~gL?z}$^bZUfs{m-CI9d$7%n_FDCODJQE<wkVrzh}WR0@})``OfwMg6c9U69J5SG2bt_e3XU!;EbwXMSXeC_S6jFfanO#%=7b9M!FUyQ>8y#43o4>L*-~ZpPRq5k2=~&4ww1_2<{HA^`%%L5^Li!;Bv)<e#EE-S8>ks#VfjK=>7(kA%%DK`lt(#)?=3Kyd?(pmeYl`s8Me41fIAJ0XY}m$fp{fN;2hs*43zL!9~F4K#<3a{~JbsM_gh1yZjYP}Me(ekh_1Qp<hH32FjNY9Z|0M5YSD4Id>s$oyh&ikO6Q8)0kur$Sae$e{;dD~m98oKmj!Z#<FJBFnS&DQSUAxFVe)I@%->W<SJ`9OQa+l=-_#Q)=uYAq;@QvTGRLY#lO{z(Ac~jg@-va<2b~@<*}}55AS$!I=S^=loy{(fLQD*lw}uinZ*6AXf~N=V3lc?3O@#W+H!rD`(HwB01)tVvXwTJ-}4Z3z?>s;uz#6YOw+eFwM(h%~8_>#+f!w9HZ%Ko;)nd1!cz57-i)K8y_7srrcN`lPH#=z5NNY;SYL81}UJ%zv$aQY;jeP;a_?Nomp(uJRObqi4$!v$zcp{<v0(Ds|%mr&+@A70}1K<!c#FbkX$;@TX7SMaz0wj&cIkaOS)_&Cwf@ne|;u9<YhX(&*SOCW@@&=lIwLLn`HkDH4C%jYP=vNs>%;fRFN1>@r@Q%jO0Wl1UsOY^;O8CDMATcH`GS#P|i*4Ka+EryO%$SM8pt;{T{%#yh}E~FqTEXLxI5Jz0L~X!y8!QCumOgW9%7ZLdGi*u_-K0-=GNeF?qZ=OZO0770G@6mOtqL0bBtDg=MxcPqNqs9Q%&wG1?6c6+@GNUU&6mZbmEzxL|pap?0o%J84DRE9%X$dmk%x48m#c^0xdu#JM>X!`Ezgl9Xu)9)4R?`!v9oyo{6IWp?1P&b!2P7B`S@)ELNfT^3DcfyAOHu5`#wKtx1o?nfjEsZ?|q@D)|V98YnA%@05fhEX~buItB>{Guc&LBy1w;&CWlPmPv@;9{FqhYsH#w->Ouz!bpC)nTtgu2p8k<shTsvmKxec^w0sN_!uU9vbfwt4xvLY%0cFV6;ZyQvFlW=`2h&J?11X(%h*dZKN)~8OyrQ%O0zO!uQ-N<5fR~GAj;yOFiT(eiS|9JdSVEGSn4x_m#2EF^JOhoXAcA80$*_la-$ym(bIxS&kP=;&xiN+-sb&j?IR*#w(4rcJigKj+c=rY6P>%gv&v>6fQJQ1};H!y_?hYZ@Y3hP!Dv939uqbOA_$D^2+VnH?EP+W?>OX6sD8IY+gl@<oTC=>_%K3-mJCfHzCOQm?jBq!`y2SJ|x?~(70uy#q*`?tnxg)qQwT|3Ia?`0#64=Ahph=^XHp&Rh0^rFm-hMYwdx;6+8BQ-#UX72g8^$Jk#tk64%a%@3U7(@1?*dg>)PS3wwUWiEtv*zz2W7+Nft13QCjJjNA>J`<OKtHMVy`n7QIB@^b9Cmg&ZXvs{1drvyzK8#8@qoZ#Tq2jn)Q=y}L=&}m9VmSr!?nyi;r3_hJF=fP1^*a`Lp%>)#RQ*DHA)Kh_)?ARO3kq&ooiXUrijR1+;jQU?Qgp=M+o0_oOg9}$48Iwo6qzi~$z?iQyK&ts;$pC=wvLBPMwOFE(^#21K?0RBBfmUD{oh}sD!}natB;j*pT?|aY95juUqa@PaLYNh2=1~Q2oc1KN!Cp)_#04);R7gf|a7vxHCU7F<W@_bH1}<lsff)&2!)HOZqfih|JRehXCr|Dqd_aW>#4l=vMhNwuRvIN8eJ8CUSxG2bl=|J*iYXA<$PW%1a&X_D4@wlO6Xi6cSZl-TTQ&L0*m9m-tnjg#aogp~CnNk-D>s!UcFj%*aH?Obe$F`)1LL(9AW+d<2xM=&ozoeO;~A@A>CB~9W~hzMBa3*+Nf{aT14@Qqapijxev<t4(*aiGx1#79=;!QA@Uw3&L&|4rJKdlK!a?OZG#JOkhEz+)Z}Dkm2L+1V1fM(2^G|f^aBNLpE!ssU-qv=e68n_)gH5iYuHCLZ?lol-Tg<0Tq`%kTmul^SNFfKklahdg37dput}7^~D*kGzORs0rJ|@%TFy7}0R*Pqc$80ek#i6N+Bb}HgU^+BLrZea|Nv;IBjiW(Vo=y<dRe#Cc=B-epXBe*kwu*Tu?~G!&E9R_N#b%=R;P4Eg9w>{IU)MiU9JlsPKv9UN9VPpynVXCeTxc*Q`j@LiEW-WKMRoHrkkd3f7grvixaI<X5nN_V|Bf)aIucJ&NqeYMelXh2AZ+(#5iAxo{pwH&*Yw34OI&CNFyGEYf6>rm;Ffc<@Yev=Luj44?JkZe!=Tyu>nCRj-X^MEAjrCS1WhsHNY*mO97q{BXvlnWcx-9J7b7qNV^z3m(S8dx0(`SXsE*ZkdrM$Ssiyr&3}zt*<iLtv`6<>W;4Z!Ofs|<Osz8|U@{uW_<X(k`B;@1X75PX{{YUwHV7rY+?G2GKbvHWJBD<|iV{Q066i}8btwkbbOb}X3VB(kvawivMMO)?g)>iKaUb)uziX!Re><r+_<VwyRTq=`#HR0&7v(?zOL<i6#bvCdALQ!Bk3@1O!8S8`8SM7)y@Gx-{>lHklDfL27i16@zkbxde$r4t0T^OywP1A~lUF?Rc>p>P(lx2@Tt@1j}{3IrAK69;QPbV>Ns{Blwgt@1LbZ@~gnhJGrQqe*b`>&ycl|B1sIG3Sya*53~pLJr#&wzBJ-#OKW1qhyQS@jFwE5%pmw_UiOp(B<U+E{h3@KDCJqU1Ip+=l?wcy<U(5)qORvc3HjFsPE_v2IN&Q19fAvoo5HGny<*Q4am^DHN(?i*LD2p_riOQ9n9di!ii~=gZHC{k<&;gVvz)hgyZHVpaqp!Q(-=VOS)mM^VnqT6kDzxlMmYt(Pn#arZ;gls!Rb62iwes#-^(ve-{~R(<pI8Eq(J&@xSZDkQ}~_;X*jsFg2MNA^mh98t2K%njC;e>yWQib23({Zv*xpVt)ovR+%nP}a373EXxg7=eKt^+i3TE;GOqC5Tr2ZD#HJmhC3B@=C)WAXeHgA&R=7Nt7I5UVx>biV8VnTp^pNLT11j)bOXnAsYk1ps#RNtH2uwa5|vmd(L$$gxBtKI&0eFMPM(Yd|7NFC&(Gczou~&?O(7bu(_^-Co^{Q6y7BHV*Mt3`%Td9b0X4PwHYUth<`;;R>~16tSNKwJI<Tw3NQMjiYB0iL^Mc?c&p!T*x$N+j8)%nr{NF<lc9YyEXW5cN(W9`wjZ+qo563dyPv0G#xHKDsj=JnTI4o7u@djA={hSvPW_~0`7gudTqV+%FG<#)osCWVP6ntQVZEibISp-*<^UO!k;d253^VDJxoA9l6=W)?)dlICP%CV7rp!edKz1(BG}}-AYXGig|9_nZQ`VS#5|my?TmJYb^L@Ah9)FD>`rDzKW*pZ_7`YRty5V;WPDU#$un!e3wBxmAg=8ksTXc6+6&UQrlJSi2<8Vmn$c=|m2RFz_`@BH6xe`nV<m^a-ypFnkZY^if7~Hi<M~3&Z1%U1JP?y>rlOXWW<cIV&T8OFW&^J3etOO*I)-*in1_pN^KMcS%v9oX<Cq7|uOHxzV-B$~>dm)7kFs{S1u{}&|3Jy1A(L&XEVmuy$h`P$-WCJY?#V=I+N@d1GXiO+m;0i-`1?RtP|JvDBo51UzW$s+mz|wcd5T%r#CM9fZD0U-#CavWu&PGZG5-9w2>yMAl-YuVSU&_A;-8gC7>)UriQb)nk?@geVpdcFMxV(pOt}qMWU&l7=xBbqFVFW9UB!;qFHZh9LyW$wM5iboJ(4`rc1yfG>Iwni8i^pJ_?tGR!QBZ?_6V+a4f{%h3{ApB50bqTwg7pPiML5}8Q8;R3Ck(R-<zr;6rPmIBkIQ5SszXzOqyi^t1ZvaO`>$W{319$422RIF?_2-#<+lCNah>hK5u@BR?>JUqUS+!PCqNztJ1hX<m!pe^fCb7!5}TH||E%pqh=tujxj1c8w-gv4s9bM8xDML_7>xAEPr>^-z1q620hZ^c%pioC!EcTqcD~s{Q-BxYH?F$nK~L;y<;$_AO9~#_a9AKq&6<`86w)5!F)-sLUew<bHD+lGfcJOpIiWjsFL%N7o?4ku#DHSZLaML@my`W#Weo({7kd$7geuKRjj7!M6acTJQ`W@X5GIcPu)@sCLk6DEE=uKp&=(xQB^kQU<U2e_<Ih1Gq!;uTg;I+~=j*<RAxQYqy=W&FhF~}G(FZKzcy-z;fa3)oa8-cU>q9t*7smx(sYd{Gm^0P=&|&^=Xm3D(U~s!W%^dLaCs$?msubDi!=o0>{>@=pU08RX#mB1(&`_l+>h$k=FYqo+>JyOBNsCZ2t|7KSANn>Qb{mvkS63-e6}eso)g`${E<Re!Yf9EGLi40DluH>q*qkZ4x+Gs~sj2y)!}2&qcy-w2D#4@{VAEPQD6sEikQbw7Bvz{}ND)u>@<pTwykw5*v9K3aU}V7V?H4i6_&@Ryk?3*Pr2Uy1gChYp9s==T$^dc9+7;4l&2WeOjFOI=@>RccUyPHHq+esrC=9z*?NfmitJa>do{EAfLl)2+Z4qdA2WuPLyOY6w$^`Y3F^nx=qv7>9429rpZg4<~y_{_Xig0B|OQ065bHMBH3cMEZR(yk@Aq6uzM}>73;fQ0tM*aV)yW8*o?|9$$H3hwRi&QI~x?%nA1Lf-=Nu-oAiB!4St;f*5@p8NzodvH{Wdu(IUj!nfQU-%(q)o~nz;KC4%us@cona`@kTIZ;7YNkqV4V!(zz7V6=Y^i0JF=t6ER)`}IM8{?5BsEBIbMG1%b1P6$4&J@O==|3l0-=oe}5lVVt-1VPKpQ!VyEv*LHcMdRXDZR>xLI9EYB-M4NJb6^SG+#rsuWWON!_J%EnV?06gw=&Trj%#q>9i^XB`@H!#7z<i6W;ZaMsOUPLM@F$eB0O_#@*>+0rSf`SgioMP<X-HW~JT!sWjNbp(X`_}Wk{(Aku!wxcL1T{3kb7jT4{LH!M_wLMpW=z(TODRq6F-etA<bU#d(&jcHV!+4Fcw;lhncHQ&ARg$Dft8SPJ1~clZA-;aw-US58qJI3zsuUm%t=wx_GWo3Lo$A)jQ#dbefe|M`Z{TjY(-@-UgV$AZdZ|4>hb@rdaLC#FxO!S9<mp>d(n(TB*pRre{>uV&+dI9?mg0CtK8-~_GlS(YL-WGjyTyNHJz8uq)AK@H%;1?jZ&Z(cY7>-vUI`pqMuIgr>Se9tv(ui1s&WcElj``vNPaBiG2!vRyyl(KYqIwz2QqM)Es5CQkT_dQ<*=bO)tG19{tg_ynH*od9#|QyNs`W7Aq7`kpKcIPM8o0IRK=956(v80g_^cNCCN(;;}m<)lgqOm9>Y>d|32G3P)c@bE^f}3u@rdfeJxje!;z<u2$|l&U@~==g>A2RrtS?LSK!%HFDM{l$k^73+8lQwYKdyYt*u2$@)&7Z)AoW<R^ND<P$$^g})aA8Z;*M!1e33Fq4?cOpu@lhJWRp?pDiY@<m=;yJ?cF)sW#kI939~<^~yau5aa99H~XggOHhLS>|0v+nj5MdcO5FIs>}3`suScuW320+QxPu0Y>qCtOV6H*Y8|o&cECE<-5#TXQUSH@A+=!uqCy~9_K1apCz-4S$@50t7ktDF=K-nh^X40fZgmWNpHw&1!sNlR#`eV*Br!2D@%r2usv0nYOA!B){<oww9UlO3fa}W()@N82nt*XryS78?^koH@3eJo|4S+<1LVqb?`mIe^f7z*=Iqkr=}25ZTaVZ8@7?MdS|6)ECC^kurw@mi!b3C$h-j{hHOo#o5_vEe`N-p$y+<Mn1VIo4O{Q()p!sr`M2rRVgkLG-q45j>QH^5&t<23}cM~HhJ=Jkg=Mxz{{8F;qbrerjDRn|gDZg@dqEbLq$3xB!hK>}p!v@3y5F*?_(lS&4A$=oxvyc-Rj}jc-Gv^zHQb-TGL5CXhPR}#CP1161r{`%4?SNw#ev$<Vx=M<nmV;sn1UpcvoZbxzNpNqhC5nKFDXO~dQRyRNxKKI);qSgf+qnY-L=h%TF+}CJP^Ya>ntav=3SwYmDrIL*<r-FJ)!Q<%FdO@7*LZ{Z-mJ!qnaOcaF$1E9Ec29<ozkIkqlRyX*0GP_I$?^luCiEm1I4vtw5Y`D0>y&SuN_$VU1F;rQ+xGX>5c6=Z|1I!GSl8J|HpgS&RJfyv#UQjj6bf&#r3<~eH4F~rWO#jm9E~je?Mow;`g{Z@iunkTcp=&@1)(-)^fhquN!;xayXn??fvW%n)&IOC7sRO)tegwd(nXhE<2Yc7H>YD_%|C3$9qgcVfb<BS37O3-PHHx%P0M6t>vfpm(p|EEjH&YHLaKP)3>_XvhLcbOIH_5lk&R^mA9LFg?eZ*IdiJNuSefbuk)rjO4K7eoJYfc-aEg$;N>SLZeE@)v$p6?v&r~+oO>3Nc@MAZ>K@J)u-=W$So_tbw%SYdt&Fo|mblb*iQHfy7u|it!!uUvF4JlLHy+1+RQ<1E(H(Na01?g#FL4tZ-*B|nG<$@jIgzpC>oxBUwe-$g_itFJP=IzD34^I}2UfWc^N)L$X(3T3G%`_K(x=2pwlWzp3_}V((6&tyq)82va=RFfJmn?2X`8T3BDtw<6Z~mGw_x8EKk*}tFf96b6NK}w&dYX@G|#%n&?xLY#(0x5&%dm2dAV?4dD=~Z?V?@&I|;%;-zA4saiQLH6&gtNdw0iGe#NJS!VT@icUg+c-S@1A29Cg<@y4mN(_CK`xEC5Y!i4#yuwUg{uH^xDhehL*l24Mxa~$W&wd}Ul$Z_eo?4$$>FL*whw2r$v{@+?_2J_Wf{<m7^+hy6DpSJTut3UR*tLi>l=0ND*|6pyqo+V-5S=0P575hVxlwwaZX4vIPwwy?kxVNZT+|yP}dO49Uumwe$%%AVz7FC=E5`E6DW1Bo6NehuA38V7Fp<RBfzA+~d?bz5LO@k|qbB@KveLCB6;zfFNl&?^Qyx?m|WpKwmw%}?tY3-eIbwN4mVna{nJ?o)I>u4F73O(*9f6mjf9=b^G8)=&*nqXVhFk%K@552LP-&9RV%-UW4GJjw?U3(KdeU25+!M!$2Fw$6}Lg0gaSB{v-CkO&{Qixt8x>cmW{M3AJzD~Ozi7q;(vd~JJAS+R+RMW%Grju0KoAk;?GS;KDn_pKyZT&iNhb^6z^S>(=EDK3Mm?V*O@L`2X%3L@pO{u58tdQ%c6N0uG$3-MDQ5s4Np}MKv&iC%Jji5jw@}ZUXG*P_s-5al+iWT#t!X?N@CP@3n1i3gr8fO&eh(~^p&WZrg03w1NwqvtKD^yL)Qey@Q8W^zwjZAb7f*wrRK!XRc5;#y`ApiqnLNFtn7yvU?_6Q0U9*f7bVs<<MJUgnVgIQr53vX6!>`>}byJ((r6PGOs#{>!xJb!aeWJIto&s;Z1Nea%!Q*cPO3zbD~@J=bW=wj@sNU~HX0Tjxy&n#S;l_}140dDOR+MGZ^azKf_U939(KR<<upJzA441dO!dfrp4t*usTr(LBP<ENqU13Sjr|GSrIC#$KO82f97A%bWDd%+MXU<a9f3R7zJ(kAn(HTpTP@!)ueKUPTctw-h{+-AC{;INgoZm5%F7V5dAkKMH8#g;>In%}D}he~B!p;9Rc5lf(#IDMxs$8pT8%FFTYtoF)Rwq?$(UuGPhTBFgLtMQ;RpCws}EcBBQ`;>g6I;QEtm^>4-K|5rAVOS!>lk#{l>{c-(63r4;Dm9io;pZbt1IhapQ#+MKomLX5ly>TbsZvWNb1X;GVGqrDO?SJG?D^|&swQtXo7A^4hi;W`zFWyaBEA?mW_*M0l-?&MA1+0eYLZA8Fl5j$mc`QYY*KopS1x3rYFzcOTH4;*<*F0RP*6G>fJp-SHwwehBDoVVVR%6WC?Gk(4J!HQ0~V{*@@L5`%lzdlm<)wmg(|(WY{l!`rqTVSrM&jXGRl1-hao~6St5NW9CEOrqXtR?0tsNuPqtlzHYR#f=BG|ieJk1LN_9-x2?VjN+B<~uar}II96=D=Fu_z*_MD?snLd{#KY6%MzOqAbgP{C~o{2jJ<b^`{C*_{PDrS;nxJg{2G~2KH!<|SvFWcv-T}qzqZ^OTKd>fyCugug*>5y2VQg~M<8zvcp*<5G}cQ{ElG!!sYqXZH%XrV?A9mLS#haxgCB6EUOQVNOt)$)W=%lg?Lr{m}%+)wS4r=+;bNgdw_Be$b=XuC*Jg&3%`PfSisq-cIB2~TaA;`zdq4hj`I?UU%(sWVBulDN!jD>QLBb?D9dvQsF)c})zX8}w17TzWcYC&XpSQB<~yYbnu2@s!9B2+dFy@Y*W7qXL>FD_Mpr%`hBKOkBiX-rg(EPVM#RF3DsNOn^D1;Lgw#<Dt&ou`|BdqjzphsF6NW%8Mpiu*y-c8daaGa8V<Tm%J^Q&duR`P`gQ1*sXwNUu$1Jog~pV{`Pj-($;09cH;R7ts>9voV3`is9`B?Ew;OH-jppaKesxoCek)cx4<iV0k;!f_ZDAt)yA}Hll0QnE${7aKRb)Zp-SKa8ZWZ57wJtE#(QeD4o<@)ixZtF8wIo)Lmv5ZDZ7;|=az@*yN9JZCPJQ+5{r~K`>iLH2;8mL7VDKDU>?+2uh#c=*LEk?a(A|>$78EAZ~yPTr4DENZoS)KZYyoLk|=2$N=x36q#HUP<2&^~M_+pubE-=M#bn}f6-G+cW|1QYO6P8rKe_j2w~xK9(2era8Jlxn*`DQcwR6jwi=X2$K7BXjyyl!ga0Z7oYrSEz^Z&#y?`-*{9oONfG=Q91K&0ozwYSJ^rEja#6qP=<VFb~Np82X=F?{6tceqyX0&W?*!5{B(Icsh*DO|M3F15gl5(6|7g$Yi~JZhKg{jcM#+}O!pKUaK*5*TC3@y+(JG)ekSy=<|Vhlg97tt8lnLsI8^#+H-st&{>r5zZ!~FoAJIG$#<qvvxUWC;8l2jwE}2dFj9PK7V&+T(hos+IlH*8Q-5Z3tC8K65`n@5sR`|EY{!0ELK<lW(z81ZmWZyeIyl<zUv8|To}r!`%^ugQd$^V<bOtcPN_BFYegcO`MgxV!QLq;jC#I9cg6rARl=CN=+gGi{5qD+y<M7~@4*Vg!DBLcN7F!b+$ERsNu|DfNuSclOP%dFf>%@uu^q3@hKU>p=-|Md2+)BsNp)lc%sD`Y89);i$dtqeD@5{mq$%sTm>$zNdP(av*WGc)7>P<P1j^LvjYe6AXS7{tT#{zUm}y?TV4Ym(pasjcA@dlSr?$(b;mLs1HYju!E|vozOQAMr44U}a`<s|$x}+-vOYy2ZCArbFkEvqr?Ru%)<zB(m8#Vn*N<G@$m%dU*+qkm1t{wCrBTr0H+QrUoo2JfJ7j}c*>OM7>$z;J|uCx{AzF~4vC=cdyF&opePn)#zal^rljaCc{Eo={kDbKR`!7jQ-qZHCe_0#OM-i!0Rn#=y;_67-)O}l6#uC6?{6o;(t<G07pwJE+xiaEB4#Tv~}o=P5%tEOvzE2UM(<XH+T^BPJ4sf0Y6)SP6a^f3_B_Qs~^l0upvaNIl8A~^^ubwm#p3}68un2iAXXK%5JV5Ej&Uc#xxN?45aJT3%+CJl@jVuKx|Z17Vu(HDYxo3<-(Q6mL{3S!8S2jI@&L`L}0z??=1SqRiYjrPk#BL|ad#^_NBrIb|T=%{fdV+xBabd6jt60GB8+5j;oaGSu=2-2|w1b52xO-GT78{_CCN3QbtXi_JnXP78{9?xhrNjw;Av^VIgk^3YGg+@fBlxd`?S6`gLdkkSV^F%UNL}r>yV>3E;yq{GF5<)1ISeG?(9n!YC;8kaXAoo|(`V-fm8?4;b{6=p^@W>iwBX73+sr-nZx;9T0_UY{M2#5XUqF?{3<D!sQ>V&f+K^B)Nl$nUaT-LhobBsos%S0S;*$wi6@!TaN2!On<0hDgvoRCb(NVXlMe4<xtCILn#M7^8x7k7V$uwsE}Hi<|^gF@tb{C70-LA_1wsK#FFp~;%hXl%VZg5q_<3O2wP;RYIFU?GGPv}=WtoRrQ=;Kaj7IWM7y7pZM`F(i&v=ptY9bhP_zqBaDgg&|RtrcX6W`tegHKMoQ@2_nbO(veyWxjQyp^R{g!IQpTBJhuupj1_+N%5GMuQbBF2sJuEmKX2xX<usLsSuD4-tQ@nrxL+N`UvMvKKtW*`O;@*FeW@CiJnnzpzB)<e+O^c2<~mir*v0aOMAAvV-#jA-4KU|ioLX?bpUD*mS7!#Jf+I2w9LQ{?xpFI)|1u;)2kAH46WC2j(VFa@4|&F^%s=7|E%+mTL~6O!iPmj(+E}MtJA2Zc)Ho2*X9KaWx4NBl^3}<AxTUtem09-HKQ>v{kIM06-d3zpX3lbG*weYLMsJP&LZL*+JT!>FQX5V;D&?N~mismn$^3S>+UogcADGZ_stL-&6^;+Zg-&62KmKXvR5;E+0kWy6bT|4fqX8g*0Fyuf7#fgBMDmbKB9i6d2Q&i<(T5PEqzEOFiD-_(Fw!8Si~<8AFat2a004R%Z%=9bxIUU>pmgbV9Mj@pc-S&gi;TA-IS;wAKJ;9evsXytL*wK>e*rOdU!GKa)4Qdt2SxOyV5Ox+dz>W=L51Wa#^E2sgY#K<FAx)NP<?kHAZx^<MFKmoecvFG(x<gR4KM99m}fw@G(vmgn48`5-{>U8?nnxfS1V3Z3ngc;BijiDjti~1s3DmyoLhX$RzRmLKO7;_A#veIHnamAsM{SAy@rzsWpn@9`!TN$ULc9-WZq)P{3cWAJEh53zd4Da)ShPcF#MMmH`cX)@;KXFg`Y^mpNu>(@c!<p27^o`k68k<n&e?s7*SS~<L%X3f*V4l@K3(v{e*ViAP9NOM;vbrTK26%V>87qT3ae(7~5xoXvwk=?vq9YPm9aq^HQ?=QLyD3DT4DuEz}eunm`_+4GJKD43{+gITH9_A1hw8=GC3!V8J8c%GZf^^F9S@(?%k||JU&`hJUuB(k}5$@0pA}AV%(hU@SI)WkYowTNU`Ka|b8($PH#<0JFXsW0%FZtbk(l-5igQHAt){(&Z|ix1grYSEG<^0pJg^!4qT!6dR9ue9P_jBlohJUp8v@U;c4Uq8%G(E2bo-6&`$?63V=p=k+o3_k;3G9SKdv^Eg(MB;1M=rjYneMq@OEsAfMVBIa?4hq=W*X)lkDxV$Xg4_G!#b_Qn8B`p9h2$O?c{%6ejE!c9PvN<G$A)3i)@>$hqn#<r~TOv{DBe9B@NmA(=*C)Fadot2P^FbVHwZH+up@m(1m0Y;%VIav?lo!c27egC7dwVSokYRrO#*e$ajuqur+`8|Td-$LY>y7rgKWymCrm0riUSF)M%E$eg5S{snl93l5uq*(yN#O4>5pQ{C3u!9M9!bA;Bisw2T7FP?H-`3P(fIgw=2H}Zs+;W6mt=2k$SDH6I#$1FNw+lWHB^uZV7_YI(>hNWW%!aeq=_;b)?C$g=hFT-v??vw`F}i5JOgcA`eK(UQ4qVECdH|ZC|yJC8#i*CzwtgCm34PD_$lhwf&?aag)o@lBK|9KPl0+rrr+A#?+4B}qD=dj5dvkQ-V((94VW?;L?``3BXr$(#l}NRLx;hmm691Oom}JQ?X<iO?1l~?F2@NegN7{WgbfB}8#&{%p&u?FyXd@7uSAO+fiV~>I8riWNmsXpP#o*+ct24bmcxMaN$R(IR>YbYK(YWPgU)HS97M)Sv$FmQry=~GM&S()24VW&uqzTwS+&A+Z$=Llu|Y^2fjx2|DJBjq-~dzN-&3Frd0B(XkZ<L&3^`1s3-#|Y3roit^69qN!y=>vghLyETx2fh*JYX-iis~%olpP9XdT%UMyCEuuc{9ieV0|XNY_Q0OC{Y0_kv;Zk%*JcE0lB4g4&7^N3r8Z0pJjXWH3hcyZylAf5^MLFmO&hPgO@h)QUxV<&P}9@gYQh*Furs7T%v`ee)od#QEYWdbgbt1sUKbeyfUtHY^MQIY11^{Xy<O11hzu7xnzze_f4?hO;?9xa(Mh6~6Ofu=c$X_SC%aJ26!>Zva(voUXb)?CQhTPlwA9yVDBPSMAxNMtdn|g9;FJLQFbndM#J3_d?_9HOak=W~Nb8v4l>%{7D`VHACKK)Ebd<G{Svtb1bs4HEoaDEiw(unXy*#neRqroZeVcO}Lvl2!mY5S3jlzx;Ew>$roAiFtJ>(<&zwhu#><9DU(3}%Tb*SYosf*>~Oi{*r_Agp&z_FF#~1(((a^5k1tmIKuov+!ec-k^?hdkwhES^^?bWuv5+Y^tXO1%Z)$~psVZt80mu5pnlKmjt~y?aVE1y-VzKdr1#<mz@7i=LT&s)RJ~0k_Mjd}4J{W|3NXrO}F$P%P8+h_6QNu?-I~rYuj_GwiSu-|(n^x_@gX0IahnKzFc694(yrr|tHs`dg0aXVQ1|W_;6Y3oEE(L3ZLc^9(^b=fqrHd~}-f*8CN0yeh{9n6H)k}C6edZrlAlI!IEq8_-xTJ|PFu~t#kA1G&&x@x9>YBaTq91(DSio*f-sYm8ks%m`gwJRb{JYzp7)ECs%``gaE!NlOCi=&)<|O_8`UDo*j2b{Sh$+VBdb}3XaOzr*R3+6KY<IL089k4jLu|(&atF)()|VMgW|9?iCm~0-jf-?BdfR-v00q4!q8q?cg%*#5S&SR5horC08?3kR7`vd~`+MvM`g<5R1wSO9@x_X`%ksw!ma45w6~=08uGQu8fB%EEts%@<>sT1(x_y>B0KdP(I4})O(D0Q<AV6FjSLIexeLn0h?dv9|&tV>pxtNzNS;C84N4*DXaZepp`5k~!v@+-bW<@_GAp#ZQ%m-l?_FC5c!!?Q80y~M!L2N9(m)#H5aZki*<vw2BMU5{SmxO=0cvGVwjMy*k{oQud{tkTU@$!l5TW$5+CUZKg+l9>F#k0dIffrnXK?yHN>Tlo@P@JhX0VLCd5^6ehJ5_XxzZ0c>pnrwjQQ?~1S2c3R6+(U|Fht|yO+jG2>5(`B`+wqC;zDMW=1H6~gKs>I$dzT>`Y)qagYBLyNxwYCNofdsD7T+;v#D4qu~;@)EGEfgNK|D;jmMpr2bB{iMgM&*K(&7=BQQU6ry7zHq4same#NfTY+nF@HIOgxz*Z^gEgBBylo{?=>E^{dJkjxq6i(8h<NsAOPJz!a1Q!$0RBAcF3xrXdb374rA5htxIC7>qX`OonhiFT5o5>jcZ<BypbCQ2)^?ng6Kldr(hgOb!s&fZ2I7GQ!jcI-`8L$(-N%pGQ!&%Dn<yQBH!!nXv+hsn%yG5+enHWW&!=eI-)@>fIuib`h&=MI*+zw)iGra4;f-wguCYQ(Fr$GLs%w7UrU|#O}zbJgHj2-KAR_clphFJ9rFzDLh4o6CCe8y^-^o++35Ar50$f>GU_Kd`!sYk?NY;RnFSp{en^YMUui6GZ*l-vR)K064vy^4aW)6=!7R)1bI!6a%_zSSqdK}^`&JOUD`ART>a^}n)eo=2C-;m%*c&*S<=n-&uos-E85=`w=<etL0GsY?lTAU7C3S&?y_4--FfPmDas#HO=QO#JWX>&w?slm|}VwCZvCZ4P{R*s<;+F4r?*gvLep!_|3rPqtVIhB}5YM8b5>?<wNNzLc}LH=*OZ&`N#f`@75!;cybkZZDc+jCP{pWM<_F2v_y}Bn-2U@zl)cYHMk~pX%BwS31$-h3XV5p#|=rW8w5V4MASl@x%?$6=n_w#!B2nq_+e!TIwx8VC_SV?(7q_EZcyT+llfxl#b58m@}SE4>b0IADN^>mE+|zO4hrkWP<s2lWqrbm~a=*hM;vA9qbV9sYZ;D*yl{KDz(3S2pkU0HuWctH+@yK;-Zne<sV=cI+Cc&@FFtKtS(#ywHs(0RyU|t8~Ynq?LS>&(5g=XaMl3aLa>||4Hc&;obYVi6xU%+2<7NaxYNsaa^vBU-blu2HJua3Ey0yX!|^_7JBPGH*=oHY*K6Lmf0|)k&WIwhTpf*39?+;O)y2TZ#YY(Q9}2ueHlqXTL`Lw+DN}t(fs<?shi6v>iZS{I`?IZBkC%=jdc2MK3!(!wG>ba&ig~yk1)nrrdwS7B>;!ilAY<olT3<O>j)VIZ)T)mQcmUcUr_XJb2oo-FDRSyf-n7?y^H;2^-#d_X)F9ivWp6WlL~1%D&+XONm<)B)DLehlfULm{{8C!YXGz!{voqEx*4eNpFUd)1vi92{FG+#1;{qO6LAE1mb_OPL3$`qj2=8GfU6E`7t)Ber*0qV9*v)VyaIFfs8l(<OS2U3AOBuy=HhKbQvglrrrAJ5ACd}MuB61KO;6^sh-H$O!qCW&dL~S!yj*Xj>9Gh9dn8p#HAFvw;xEw^Wf%ou}aNGa6le2~TNH=JWTiHOllg-y<H?3`>km~v@f|v?b0-=Ie_`}pujrgRUo=@bU0Tn;KQJ2;!4W+|xB__@gS&^*&gUAP*gV`3U%yacXP{E`b=AXn>53TV4#IHmS6*0H)XzOe7W8Xx^6q-Ak&iSS!yQi|bO{)7*y~IX5tCP;M%Fp15onBIjT)>X!VnAsi5h&fd94+leZ)1*547~xROLM%zTP=I#tL8+2x?}TraKq@mbnWe(n66_|N4c8jN4=$^UQ(1%`zK1B-d;OX4hipl1yATzxKY|wb9?_2|4@d5t?NNqobSx?_cmo6^&C0ohou#!O&X28cBmh0shxhQ<Y+<aRbys*kYBz_m1p)P`OBDZciu6VDF|XM1Aoh4GUx4QrmjP@`6ndRn=EZ@e!!)}0v)1$eBR7);-!b|rP{)>lX@lEfVZ|C#6XCScS+UfP)hQnN!#c@C@09Jd)dT8#m(H7MC7<i3sRoNM+wM}(1}Wc{J69~PJM6>@5LWOZ8}-u?j$0y)I1&A-1`U*JB31qHNrZkG2Nz=Gu$gVHOnh`q>4kwsLLihM5p=fgaa0If_Tuugkr`Q%UPn!wW<%+GwWCy6;KlLhK^?SZCW4aj<Vu9e%*cCB{#o(MD`SWF1g}qi&#1y$;Adsz%Cc0D*=2t7wH-|_n}96?}}-$?@=4o9wSBNhj|phM$N;7@Bga@KCCnJ7JHW;z#5$QOEAg++PwqXCpwuOI)PUdL~<tOJT<Le*GbbaL6zMK*J<~kiZ+0G+Epl%u*fa^c0zNgy3TZY3NBVjHa@RAj!g}V6x(N}>(<=k1!k0(R?MHeSDTnYb2N{UqV7sr02h)d`p1Cl1h{qeBQpCO%o@pU=xFwSH{-VH;h=zZa-!pKGP_bB-*&tl^3DAmpJe*uojo+M6DsM&!g&hrM_26tJf@Q7TxftQ3UC!oDdboMi+Aj=2OmCzZ6W<+PvMM5;Ck#-E3zh<D>4{nU<O-TAJ?(nq#w2Kq?}$F9DG*U#m4j<?CXg|Ojm$$BAC0^LbVJgQ^JKTgFn{8%S`I+q6*IbOgz-lKdiqGf3@34-&+e^>&0tFqc4Zr{!}y0B>MHME~Wf}{OQnjwj*6BXHt+fm^JF4vAy<3y1J|YTB~oJSP5uzJFt==8yfD)=};H`L=BmcP)Oe406@v26uA}>y3JQWr~r<siUU1`UmCS0)e~7qK`4+nzRKxEJJI8}1_zjbsSqGfrrI?1WVuqp#2b6VF@4*F0Zk-Xb}kSH2gn<^!|Z7wJe-&*MJPcSNmznmq9uBFu}DNoCLJG1s{<D!+Dz$7K;A=X1zH^BuC;bB{Z=>C?Je>;+=(j2=}Ucl;+F~kWe@?<gube(43FRH=4`o94HlJ25UEgg9QCk5i3ZSyHk%$~`O0lvtyHw<^Q<i<E9WcV%0<N922klvb}w?UM&_ec^`F4qVQlt{INpRq^UF-kcxAEEh!A`0LC?dQR>x%kW4Hbc5kPTZc<HY9PFD0&Gapu7n^Gs4WRgi!-<uxMn<Pl_-0w_D^5^D>v|{0C5gwwAp2Qw<t^6UU$~a=zKJuUPPR2_=*-mJ9Fu}UdekfnhAWz0tOM?3)J@(7jDzA|pNSCmUOge2>@4k%iz}UqYviNUMXc@w`_;w{v7tX>a_(X(ZeDoF`n9tQku|G+eShV|@oW@niZ&9juO{4x>V6(`!?Kqt6E&i1lCZgLcF>lCRIK$i1XrrZ7{c>0#0M86ExKPNFR?G$5=!@*nx)7y*{r07)LM#R8N+CNnl0fq+(s+PafNb74DF@&-!Fk+oQL_9p%oWOTsqTN6%q{Il+T34XsxV%6R-%-{((O;6r2?|d?z0(8)j*dCKWK~=IetgrYgoy0z>0mZFM|Dix1CWIj6VFPpc5WFD?%(nk}SD|&9W@~8m71BvN=3ywL?EMUBY+w9XDVHO8$~~H#0t5uAEfM)y(OOyWCLsUUHBp>_+O2dgVtNs_xMM(;Ns1w?w7(nHu%gc16v?&cLFNS#768rxO$}X_{8beMik-2U75}EX1~Fo&~)l9?n7hQS$ocK_4_b=n}-&VmWD_h&<wYkx4&c7I3YkgHm^7!n9Qmf~{TdGf{g_uuDh*o=}VVq|95}ndZ~Siq@~5-SnP7h-^T$k5>MPf&4*-43*#fbdO=doPn?C&3f8AiMtCE5T4uqoCE#Ec^!!c_g#><eXW9ehbjP?(cCFZPN#8X(=!<Zw(TMzM_P%0_X*+7-0%B&Z<O?dSw3f<vD)A0XutLoRc9-KG9X3p4I>q^lpEuQH#mMMy{^-Rn?i7wlO^^8&6g4RL{w;fF)?oynRevn=jl^9(-P$~<B17e=`pThH{*3LOMw@5fv)Cm!yJ)L?VGbE?9K3cRU33O<2fEn@*0g-<SCZS<Iwt9LojZzvV;_bZ^N#=5htL(W+2UE9f`-HhDUMkw#oG68gFn=hE!d=N)fI)Enl22E}Vc8l>-lo^y`iwP_s7RA$O3`1cf@3&zlRN*m%7lPj4w$t%EppNl#rs8Z!63O_qOPx;2b=ca)ltZy;mPQy*f2vp^F@QgP9wU9fs?h?k7w2bqgF>VCI-3<|Sr9s~TlCP3*Sy|klTR(j(NCzz$k@}yG$#AaDM_RMp;dW*MpGqcyeRNy(|&xm%|LX9qCu2z%xJ77;*7?iW4N^5eBkTgTs{Xe;sCk#|g<qcfTYZ51k@&Yv3X%g<bmBmcOUlktRb&9w-%AuV;PB3|>D8e;c;J571EaA`7)QVi~%;jvejaUX0fCrj-#&;`KFvogaN$d5_Hri>9(7q9}%wbkj5ZJ0U*IV9d@iI-<e**lYC1!OktDqd~o!|D=FzM85-d6<liFMEq>N7SB^$+u;d4t79k|mV706q^#&|<`1t5}4`m-krnS!X<~unBNUSBucBwzfeMsj3Js`{q21#F;G;>-mfFth)k2^8ljvT78^O>`{`~JtK0{szsCKNVo#EBjVbA6Wfj-Bcj9KY>8RBvWDQPA`pVcJyuM^-AkCn&M5z>E>6cOUh-T`Q}{*wcPX?+u>oFBkW5{xy}q}!<tug|x(S|4x~2Ib!}SxuhTC^-TFlU#mtOr5cBF+6|1cVWl-S4&J^XUg{rJ-vTxZj65)tE-uCkZBE9jT}Yp>E$nc8>6_lu&H|A?6NC!+EE#AG=rv3{yOLDoi$&X!#Fu$O0nHYplhL#ep$inFTMf@>Ios}BrzdWl`axk`Bn{IKVg@_EC9IpgOwDX76+>3w$gl-HAD6&sOS4*wdzH$Ww>3<ng+yqM}|5{zus1<RO!391ehDkF;akTUl_lXz3^VyUqtz&k^^pUe=#XpR9*pW<Uct4CeKFi0Wo)kQVsi0`sS0bUPyCaL5M86B<=m0pfvuo4W`?J%e!K*_2u%Ly^p6-#Ny)Ht<pLSpsJPLP>tJHeE7g5;>YGwcHtS6%6$jh~+2k8y{{k4b$ECyc)ntTF}JkWm2jLTBDI;ZL3PKE&TkX`kq%yIvien?V!@Z4>&?5J(vDU$5QFaX~@|TB)Ig*x+guJRhkykIwlysaTC3_OdwU=z4)OxCJH2^kHSZv@If&DxJh<aEWz!PXncQ;t~|SfC!%QH`$;8TbNV~aE~SD3_R0xj0E--OdEoe!`Z)%bMgC9(&OrA5RZMofM#ot07F8SXQ^6G&u&)5ra?O>$Dj9scL;|30W^*l8+Q<(H%ryz&=MWj2_PwHzP4#B{vR1h<Ur$L_ai;n^2xE>HHkC@F8Qok{5|}?St{X0T3KwbLBLcW%!n>Lq-VT`jin_hOTU5+`?;?=Sz#IHl_O1zp?SoakbDx4s+S!zvc!76MX7)t?hD-l+%uYL=_k+k&5Cj|X3G$#d)_PKg<UjdkeOd+_2bhO_tfEg*fUJN@#J~`iSso#G>;||(0QeSJY~T<vyOYv=m2oFm;O3IgSKq=U(jhg_1mkli^`skR%PIxkOKRalp`3$ZiD;`6-^lyTgp7g%zVUQPhJOnL~}`V9N<X8jbS<Gn316w=L3+wV3u>_OpMJd8fYMZ!x}E<@m63Cu#ilkV|6!}NYy(5SahjD)2P>L^yGsFzzq8V3N>e^JEw+!-vze)$GfJ>E~!v40LWI7yZDlKa4;52q+QADC%Lc@ALxn~et<d8w;kCP;WaOipP3bxt${kDA2Gm-a5mPa0>n0TR@7C2Lw=@1&Lj9#zYmT2^poJljvsqCNf}HEg+NDMw(&_LP%3=!F;n|HX7(P10q2VfMpDoVxR};zg;f*$KS!k|o?Z6sU|}~*2bRYmZkx-G%+e{DX(CJP;m-;^9(geXE7YWs_UOB3og#0~sG9*z%S*#7bR$2Ef_7>j*<U|Up*{#qNh9A;F$`1G%APpbSle*t<)CA#&v3a8PNuUaH3?i$E2dh&Yv;sD%i!!Bwp$4P1EaFhm8Z8ObSWfc5w6oIPtu8crD>(;FJfr{aiw_S5*_SVt5(*6D<~a3V9iVa%Weow1Q<)Ibj^*AveCtMZiDm64j5w+AuYp6PCW9w$qT&gMyO?wNSc;c$0z!1xp?~lB|MrXMU;S376+5yGJW!JPZAzwwEyVmiM&qKu)K?}q(~jJ;yAzLY)?BfyGA}{DmY}_A%{?}OHXdOL(EB&-=y8lU;~6%e2j<6OYyhh(MeaObY!x1SE`|s{nVpS@$$KRoN;w$i#~&_`e~tSeOqY=XL3443Uoqg*CEE$yGymrd<O05X}S<jwqdTrnJ0uFfUjaY`)JT|z3q;FE6A$;v3Jyu<qnH#Ds!Rtb_O_S4CAQtbQ&8J53tx`1-a%f0z56U`sb3}EZm~yC(e-+c-PcqTQrD~l57Kr$JUunM!Ibx=2KeM6CD}KW|Z}F-JP0RKD)*)d{R8&Y2Z3)7(E5{7y`2@+l#yiffcU+w>tKJKpH=_4kKtnG^Hhag_NO_MCA~B>WGlM{qZg`1DY`HH{XQa8wcEh69~%%YDCUv^LSNMb3PddZ`6CjEQ9Z!`?fLnuz31zPwK)2KeN^Ba!M0oPcz+RfmstIR&`NiBG=u_#F`~^G(SpyWJAyxMOEXUlLm&`;fhWP!x;G+8)RzPON-Vo?I&+^m?{!ISJ`wgftcgADVR~pv1SKQe#2bKtj|=?#@Cbgw#}iy61lF>et2kJ=uF6r{rLynK`d_+BVy}H;JX432#Ld1T95)vo-$u>h&lD23JvDU9Ygw{<3VFBd#r0icj#y-$K9EbgG?vi6dUeVqv&|f&2w(2fGP;PY<+=WGvqYNVnu7mInI#ZtiN;GT>hNF$IK(f#*bq4u-QYXyz~c(n%p0<Ny~1XWTY^#D&-N6HCOJ1C;G!$$(o<5>1z94;H_#3P7tT5)?MX$Cg*RaxBe0v<lWY6zf}*8-fLHsJjflc=D#1LyfE{QSXvNa*m`jnYeCmwC=@x$<l0Dgz*nP2yc^d8FOEK*M%F`lP)hQ>DXhJ?fKhb%hqXSg93%icg501faFOi<JzZ`=IOZClAU8Lk>lcLXznCX6et4C0@CIJSdsn{FvF?|a$vxmCq3To?fVz@^@JF{KvpEWfoqS6;mW_$<%{S(0P)aAHWR42Zot;+(%)blKbc<o3DUW@oXAXQ5)aLCoGZgj(2Y!!c=nm|nsg$Zb?IfQ1{2~MbJL9t>FEC|^|NPyuA+8gzjne~A2KG9bT0}#|9#N{>1bQvNmle)V>)UQZT%mTmF_EW&v3J(%Wsh!c{M<6m>Rv~S9H)90AA@0OAn?i8&_GNWJC6V|6qQ#?7UletD7m9$CH=v)jyEWO`iFx$r^+v#nY!9=i|Jw!|DFWeOA>)VFi0Vg6ib!?@?JS0%OXS-g||~%)bcy0+EjhW@*wz#(H8yOi*hC1^*vgJOj`HT;XMcXjBAH!dRV(4CtQ0uAsdu#I|BrWjxNl4-U>X5yF(f(SuF7G=k8@)Mc|M}@Q&4xkK!ZKT9xbB75*{Ny44_(8h1NKA2fOLL&Sni9@q#>2hvgE)ZhwFm`+4cpCfmmjo>^xMr#DAYq2Il=z540mk?s;Y6f!%5Zhl6U|NNj3pM1mSSN69T0%j(1o=`pqP}T)0K-;5CWAFc%V7EG-GbF2D-qRtvrJy92VJ{OdHOVV*jK5jht<X?LSW{6x}WcEoQrt{&GRLXl;M^!c;9I)Mu6kFuq!A&6vcTg?$LxutWFcNe7u@&h8w1-ft6=ISTbxK3N%1jV4~WF`vo5FBhLZRK+rj|tDXqEW8*nw|3*lsDl5rtxg=zP$e<A%*s?(ow-*TiW{^<vnq(90@#E%DKJ6E4?dB<$ke~*vI6QMT0G*ICLAb{}x8a;p7W?ulr!<|G>?&Pv^6);|{q*H0ErV2H@=O-;hI(kP3Ee?5BtPRZ49wVt2e4GwznPgoV8C#&G33brFgOtK-LBy^NUG<iB`dsCg~qt(_UWb+4VYKbFMS$Mnt0tlGuRjRivu9Rhe-}NwM(WUo<znAxS8BPW^BS;|Cur}nKoGd!3#d1`0PlUVGB6}cL({M%$oE-!eb}Q9~71`it?fb4)*r}Z^5MwaS^GG4f8x2W{k*_(Jk5Vt1-1@lY*WH-#f78%CA4<W7}=Q0;MsfttoE{xK1s(H#SCp8$CYS;tl1fp?H-_NC)*`DiO4=um$Qgr0qGY+SrMW_dUEW7{aF&H_u`(>FEO~V%8HnVUx5Ql(A{fC?$v^<!NO)lIig6nEm)V>L(=pzi1N9(0vTfhKm6%&XiMQK^l$&nEas?i&vr3HV-Uu@|)RNm$?W>uz3q<XDi}{{rHgjeKY;c*#KCiV*{H28WMw+H}Be9&Nr=3JI!%?i^sI|)d@2ET(8tF%eiWWrC~^^)XKq$uuphA3!VWQR5T6<y!Y2D#l?`z37ajny<WPPHKtn0dQr}Ff6S2%$)Iz4>?L<aWTZf`i0KZ^mbOI0J*IRDY(TSQzNS@LDV>062$kE3cCMIaWNe9^+IqB~8g8l27#m4JRYwNu_}<0dVHfc>r&A6Wg(rr{fKyzZQTX7z#hWvx8q^G%X5^dO-nyq!1<`XdidI=NuB4<=J#`Wuv=?fY4e9&z+h+TBIHfqydTs<L@GT}7iCY(MB~;FIzivcG*4cs&Fy4Vrx+_-s*b1%VNSL&**3_2CVVhlUphxu+7P>1ItXz|O@`Z?!xweGE5J?5nz2UTj4<AQg<G>G~tMIqZwVQ5ut5#JLr{y@rrFy5R2?u*uSvaM8v_9FE59>9aK<(;{=R*iPH-|*;8uMNPyBZ*iO-Qs$d~UA~+^6~rpW|%K;+$qfCU#|h?AttDGq&V+V*3z+pf10MhFfdVVqc4O>&l)~>O_TDfG940HUuG`-hg_jTM<<lqd{$kDS2`bc;oVi*VJgG7bn!)%JWXQWVoCq1)6-*%wHbMtj;rMMr9^BB2CTM;_DKghJ}Y(X1y-hc$5Sk)FbawemAsoUOY{T#YKfk4YS>~^*jV{09K;qE8Xb6+-UsT18}5?I4TybJ+<LxrZ;~_a63~iX*70h&abw+nlW!^XCTd({5AonHl@3^Fv}mXONn~_=^Cukvog<1x#kg#41o}dwZ#F4+7yY`>yiv`m1?HvjB8*N=ht-tvYtUCwkmXQn7|lU%PTR|4pGpkGynbdyM=rB7Fby=DCkQxI0WD_-r<wL#gtAL7BN`41$`3|+$+wDor=A$cOG2|kIk@2u+(zdKc~i7!X~<`-9SoF))h3zXf3-hg-i{0mu2Nrzl(2+4_mbx=dhHow9kkj0q9T-%X!R6RzyaC18sy}Qn^K?l%<JxRNpS3zz=%`E%Gav__U8v2EVwzqEt>AAJWDUsBlgK#7r=G>mJHpHt8wU45WoO5MSW}`s5X=QwPNSi0dL(oln9%t(3mE4DoU@u!TrKmySGA8tH)TV#_~k-yPJ)2%-m4wLa1kZ0B>7FpRt17wdtL_qh)ERmll_@n(5yIl0r&PE*FJX;iv|7`vOUu_d^<sIO?EprDUYb^seWv0}+SfuGiNE0F8ruk?Dui$6-P^(0p{xF1n`+o9vDtguA0M4kwUkw2=q+nWen8#M06I_uT9lkb&lBW27u=%C&%1?|<4Dg~YH$6Pc4XY*l}HFr#WZWXDjgJP@N#bkRPvi2gUeHdv5DWE8V5`o4>IWKo?YDbPw0M_&?@74j_)!llACp+~dq6CqJJ>^7>z0Nt=w72r|qTy`4GIbG`&V%0XIQDm$SF**F;Gy0yhbX5dJbK($!$?P8H1TSXC4L~>%i5ersOGz(Y_iibR(f(BtGgj;%#QK%=xrxFgdq8Fa~j?*t^>GSAM?gf+G;nKvJ7ClF9@cyv4~Q)fp$bddUE<5F#+GnqqQ{ESl`~g$=$p>(vEzS2$qG%<1vki|G#Sg&i(|j61%e3q1C1PMR6@bFe_~hiXqb5YDfsdfQcbYsr|1{xEtIaUb|R_rt@@WPXBtWAm4VJ3qL3LS$k9}r!vvDay%dVHQE3T^laJ&D0dL(t)5NVO6mG=5%ux_FwOaF)%iZiO%I}uI_If#bY{Cg*va6wR~}oiv4i{^+Blr+0jZ9RlwyYd>o->4XuqHB%ExduG1H==^h$(siW+*lH3~IwAh|e<fm74rHTq@_nKNDOaHP;-cLD`ka`Gb#OwT0aN^#$9Bod*`CV&U=p+%?0g9CcbR^I7hkg3KPqW{KG@G#7f&E^1|OTH5twGI9zZ-QLc(zx6MR=6Os*Q{*yeRcE-yAN8YfJjcnKJGlWnZ|m1K}?eTs*|Q*;`Mr&`4skLsnv`Bkwl{m&KHenEYLFn=oVo`vAoMnl1BUP+Cb(ljF}de4oI+iN=Wg14S*$n#((?ZSDA&)%TnmW%NCRQ4;3slyTr$bwsdDGb5`JVhwm{Yxfrq<lb0pk^A=|qH1RnD=RdziK98BS%*44=Rf_K2StvD9K+~Fuv+H{rW(<nC^wyk<#o*B3FXe2M#^s-UA`x}_V9yqz_<GMq23v?GbGR1Wg*;=tEd}T9w~CfsXIW#XqJFdrNtDgIBUShsc4Zt9lwq~(A>R)UZsl0OPl_H4GUV~`AmlM-N9shNB5HRGMb1)#b>gQZnUy%-#sHY#(dPFaAx9jvM$xRu_i2$G6AG#e)j?=f^?mvBNGnI<;0v8E|3$kMEt`O~Qv~M?AR@EUl|bMNDz6<-fmEuZXbndMB)H~z>MRp6rZCi^n?V$qYn1mExzB0AbWhU5A;(4G2kG%=u2~UGrvI8QYAJtxyJ_Hy+ICTsaEL0)kCWlC7>7FkBt+H8p&9LC_d30jB}unuD0p%Yi_=$dIxVoP2yswFmnBkManWTx&2bl9;7}0-?bAt@HAEin)ot8Ehr4yA^+fvc*2tVZQGSJ@k6=s(P*CITWY@ksCKIJu?WdBkIY^{L{R4@QP|T9{%-hQU$GVJg26iZtfV%q(HbAms@9EAWSEH{UXuRw(X$@m{c`kys!6I3nQ~)T6{F1QYfsSrx4FZ4ie%4M>$*1TQihnadMPBbi5wZeFHI?UP{<I1$Su@r%)ewIDwG*HUpa_azNqET3p1(SFUig=Rs~OGbc8N~`0$0@2GmOFil|)47KkWJU8GXUQiW!wj?X>Q+Xj!+x^+ZgHoYKJPSWD?k^7Ww;r2#T<EKA(`*fm1Y{$@{N2g-TK(FlY*EFWjshb?ltZ_0<pLB1roj^D!zY&ec8^S;G9c*oFD&>Zm`XF0$c{ySELI#0b2p#k=v6doyiYSdc2DiY^o9@QyaoGaA)G>UkYN_Qu<j-~kE@F^H)%{eHt4nm`Xm%<LuWaidd61T^S3sl(?O&*6tL7Mx>uCp<Tf+3ZwPwDuotje(J@~Vevn?}VRD5j_#!#}@;soA@~ss#pD{Xl1ri_8zzuT)NO3vyMej0x4rF<1?;TaAkdqB1JWZ*tcFqGNxoz}x0zn|~Nom_?H2x?f7&I8)TR`0tYFVW@w8bh~h{G7o6f1DjCiEAN+3f0BWCbz<%Yf<}03kQ;{P7y`4rO1XN3whXa*qwQXsR1Mt`0XxC-_K+fi$HrHxAHr*{F`aaR)3)QWx~;Cs$Hz`prfn4I@a+CaFP|co6h~pAsx7lLp{;hZHA4NU#*c}0?ywfaEqbX9mx!&}&Dd!>dl}2D*UfDvKhbmYq7Fde_*QiigmR#^+KXvv?=N;PETihh^(<!$>|x7$?qqm6^+GkW2j)s<Z!%EKGGG+U=3rf5t-{u{^U>8&WXe2QQG5vAO28cQPl=i1762G5>J0Dv@zX0_O3L@RSAllZgMu>dZ~N|`2?v2<{{`3-a2eV{aCkyx1Hl$O#k_sLbzMM5H0D_U1K6DHBTCeTJ#z}NinL?marlZ?*t7~3a=I%vSQ$t`udqP&bhW}ED-q@)sKM`#Lm>tAa4^CC$eLn8d}KSioa?2~TU4@N<6F;+vu9>QnUrmrp?OVJD?7-JT*Ea#6&%L$KTSSo?i-IgDwPb0Fg9trr<9C0;dw^N#!zSJ&!Z5;;lMx_`{X|78V9kHPn;(X9yXI@)<DE06X0JDqa(91CFLJ|k;lMKs&)kG9{CGHm>tefg0Bp15E@+JH)B$5U`%dN!`}n$i+s~%#TVF)z0Fl9$FX~Gk(G-(4$B1=Mnny=jcn0trmI<8_!4-`Fgh0*RE7%bW?ON%1kwssJ#XMDk&?Yh{HZEexQZ6vZ45?2iT=zMY9Vux_n<Z)P~qV&&@dCsw{%vo*TZ0dt{|1Cx-}Q`&cyt-W4M|)*BsywM@;3)<m|Yc#yVkKE>dxgex1EMfTqB2A2D>Pv&uMFpmLqJLsGAq#B7bj{Qzvxw2B^I&uvB^7qRhF9E;F~;Q5+YFpY<tA*CfTu@86mllBgNk+ubwSfFilAgBEYL2L{wkF0(Jy3>N?Rsz66D0AGqAvJ_gVJ+&!W17Ehnx<sN<r>~DgNh`Jxg5J~&Q9Qsk(xSPhq{GOs*kPv<`=4=v%%uQ(c(sUgr4RLS{+CZYbxcQTa!~(NFIq{P1ul1=<1A8ANyuZA<Wp*&J52M!<sA9GEzIqUb$5Q_J2du2&*M|Cz~tziQRmE@^^v3H;g1CZJ{*sco=k_Qp837_7-B^JIG*!$v3p_->IiOyC53@s^4&Z(>t#J0AN~7=}LH+po0pj%uzYCWbRT^L82aX%<dPO;~_egfUM$7ENO*UoZ~X9d}#yZDE5vi`D<1qLttFzfwY^_*}${gkbaT+Wl`K<xWS!l8mEz}Jaa13bhm?QE2s7mwFS*a#>rGbW?xiZ5O^4C1%?*AV~nKyMSmGIthGK509KA-O!y$}gD{Lb1SM0SC1}fpC^U34$5Ub+0T#07ypQZQ+SdB$(0A)*K!pza`FbkhSy>|7;e0fv{$d=iHp2k^M~gX@hDTPbAKyDww(#3ZH49%QA~>+-Gfu}V4r>GmfOYHvReLs^c{b#yC*Vbv)%kzXw(<9gk%9y-v(5VtRMnQ@KE)+tZPP{PbN}&Zd_u$l=kLt^XfiJD^mUGLN$Tpp{5;(T7L%<(Gq0ZCB1yIS);O|<;d6w9*^%kywzh?5Huu^MkJ)Vr(_o3Cpqw5R?s-*zB-c}U=+(K*uKPteW)IIxb1;j)o3>?guZ6mn`4cc8x4kJ`V0AQ_wtK8*+ElD=Vh~8k%aO#1z={9PnIcnC48?-zKdnu;j>hvg8M_87?;D}jg@UWr779MO^$KvYEp94~7XxWby-vP|l6X1COaT;dfxq*GFHnp${>O&tAc&MLyTzctYfQ9_Xr0-9eH%8R3owfAAueXj`0#j46qxH0oNcP4&$`G-hEnN-6@)*#$>kJGPML&HNq?;lrye|L23nhB08kG2zy@?mAC*gmCrADCSly$_#T^PxU<;_cgO!$(RH{371pRS_pcM15d_KekH7IA-540Mtcz6uoWeaxyjJMelweY5Iw^^e0CyES^OB1{j_47PuWJWIE)1NC9j|48KiM^zH3s-5#?)=r`K4+w|e|=V>+0wdwk&L=X^wYp4-I{(wo5Hvd$=8zhJcRnqu|w;9)!}YqQ_Cqr=>Yrbfr{G}YodD>H7~#_LMBz}k;*<{a2+Ttw~9oNMg>QUo^Kx~3mpqMw59A8Q8UGB)?o~=)-sH8jjD=ndVDL2A*ARAFmK7Cu}G4G>emg)^tTTAWy8SKw5Kg>VEsJ+0)OP}vyrX#Tc_4mfrjSJp<B{&yv!wIOu3P;5C0her5R12P;WSAQ={8e5_8lI5_m<wfl`vAQ~(>ap8~4y_b-Dr^n9{0>U{$KqjVYCS4EalX2W|f!lZ!qY#H^L4e#HW1=_jTGB1G%0leTN9L!(ULjS3T1Kh7)rrzp&^XdBxmsTgUAmUcqg(q);ytlt<I;*HpZdnhqB(%5{dCfX(AP0J!cC`l661>Fe>c%~in~*DgV8DikhfAsVx0)cJYOLnOE4Ewmyg^=rSN(9nQxY%SHt^sVw}DsG=Wbb3OX>wBtu9QCl%gOc&Ix0q_`B_OoVo446gMPXFk0(!5ZXPkIC8LJGh^M}61n9CUqBxs{-Dyf3Kjyv102leYQ#MqqF5Hh1EAk1SP^U;ffSvLPp|+Ved2I{Mu7%0ia*dC3@1u_es53LCkSRFDV3xL?;yVW9trRtE2=Q0!22H{-IsHhaEega*(@&Q-q<r#k~$V*cNHi8rw{^44e?i2T)W?lL?k>*_Hs=76YdO-;)?Yv)VA~@sp8DdNk>GjafQdS6HP1^QtYFyJF$DVx4VS~Og-H>AYqRm7-f_qKs7czMN}iziEeNPZgk0>i)%<$UAA+&RemLeGIOQ2xBpM)Fm#k+7)+nd+#LfKM&gCg)1o`7h@mD>Nv_(=8kgU2dD>dzd=V$_0wiA8f}78(SqNOVDGL+8N~9??`^vmS-UcW+YmsxQgXlpZ0Evj}=K>(wM#6d0x;=n&HWN_8Ie_4uOt7=Xj9<)HW}ubWil3sqZT*8Llh>N~0KjNf)3*hFKHv?5B_Ieat#`0_ZZZ-wN*Bj*z#kde+6*mdvYPdEpg)LOAj<L?^Fnq5*<YR^8j0gGKjW6KqSku+in$nOO%Ho6P+DxbIUa$?=Ou?zXmAvPo2R3?_B_3iZuw^DhLb|!VHOZDK|<kmL2gt|8qcO&6&1@}0Eg8bcxzwQ(jj{B$?{M<(Mf_>hK^sQU*8ezfk{y{kT=Jc5_Y8f8yr!a3ZR0Cchj6E$Wud(rqk3Dh&lECw?Bk>)3I^+Y?ce#y~b<@$;Scz*?gdA#rg3BCqH5NB(g|pLl}_&#BbSAi<JB<$fBmxsu4L-ph2bS&Mksu2`x=HVaqwd@oPfBuqHj*5hQv!I=jvuU8S5b`?Lt{+Ov_fV9^`@LTs}ZKFIqIB7o*mInZb6M0B9Mq<qVydbG>J07`X81w#!+coVjm3UGVUQ1tOLKxbIK`P-?~0R@OjlGjXA!F-^<by+<8qhb$JW!`~NGpu_!&<Y`ELNN`GHg>5~%SGP;4E(+u7*NAP!;d2{(nw5WIHYrWEK$ZUL+k-&PCF7slsHj4Kom${6#f4~DH18VoKW@ag|v2xZxm1yBb1=A3ii1mF=;qeu@~Vm1!JtKC_#@E<UR=uRCo4)9&v_{u}Gk~V0!6f?jn5tLM+}Gr;Wb1!kfd`1RP}pG)keP5TU{+PKkdU0VCxP1@Jw1o4MtA;~oXiLPBN<2o*F0%<29`FXSQ7?vhjW;Z|8lb=O2x(pay~`ao!c2^)Unj?K$fFNO!sqN*#5hf%8>OJcDP!PQb>MoM5^w1$@WE1$=JA2>X^eG(mE6RkB`$wIOQ5Bx$NB=2C!5sj@3s4dpJP_>XN5{mAgfLrALpj2?B5ucMR4wyTEc4y3YYp06LTGPJP8EC2ucGM6oO)RD)Y(zAz5ZMj^A;$^N<2(gNJAVw<o?$%O2r?zWT&!X~x+tv>;VgJ$BL$}4Ei^4WKNZ2#s>&1NRkclMylxJAU!@YQ8pkt%f?m$V><<L1dVaCL0)JE`7Zp%n1=mI?GjNuxtOlq~VR6T@Yq>{onN&rCK!rTvkY;(n<pqd~@J~8WBV#op0#7joXEU?q>jCcF#~sieElfkiKUoUvqn2npJ`m(LqJS^6X~<wqf|I$1tjkK=&y=vmd|NuaM)Fg<rb-j7cqe5I%TOY+;B<2?#ki#0NeSPNKr@erQ5<K)+Q9hyV*Gbnix&__9oPq|J*gxUmXWP=wuh|C=W`chcBte?93H9WrHlNI01$dODg%K6pQxaqxD3U$ycQi_<UB7-Wu)pn#I6pEEqw4{H9DumvyuaQAlLaQ?k8c#(xK!uyQUP&a54v7cEg37g<ZU|3l8PI|1bfKD*a*|4xiNzM2oo%<9|Lff?gX39qnwicN;kpdt{}ontW9?SC#WH<00i<ny2(RAnFxESfjQUIEj{WaGxR2BE35^UAvS+RuI1HL?cC_e6GNFTz_^vAU$;Fz`W>Zd+`N42sE;v5>kcRIq%#$-3@B9c7F6ys_yjU2cIMr`A$ix)K?Ii%J~BFGotNvKIK?wLnINc16{@55xBtnB*4g4%q(3T#QM+3_B+_P`g<!X0#_4lpbwI4mT+X;xtxQlTqjXU(r-|N+B#f@{n_Pok4YIh4Py9IA-R~15(jtZ<m=tb(gF#e$llupEeoa*6O#6E+h{9V0XRQ{XoAbB3_(CkzK8LRhpVDl0Co3BPhnK$MruoWz`?WKAjc2Z4+#NfbDGyHjNoEQV3k`nBlh$Y)McrN*ikACZB0*QhnF7?i;{n0?(>fuA2f2!`6}RG*Y@A*Ck0%_#T+Uvw>!btySL<=@6xe#<4WTdl|+W<0C?V{DKRdgg{@hZ^VuIxfD%7=PXymA45a@7mkwJvUQOu*W;VH;Aspwy83p$EB@+yx{!rZQAZv^+<1T5Fs(NA0EA^(?n$-CL&W&#i{PZtmP`!zocUW@%0Hwols1`!1;`bvI2VHJrPS+whb7nbmj{d!i3TVY>1NPsb@9l?HL^-cILZLZI47lJCaFv`DwqSE@7QWq#1hnoK9`;7-##Y?uKl$;I_k967#yuWtD=(l27{Li-&C))3+dK-3R{$AX<Z`=sIL2SeJCz^Ep{PFN0alaV0uqw>i{`~-H!9<-=f*U?>;`~J2!&Ijds^N?iK=_nBiAKntDVHhp(KiqYs-Xf!2n2PQX~G8lLkO%HHnw#W5Y^6ABp6ELIbw)ThvI<u0_c0`yc0o@Ivb#PYFCZ5gLlve!)MfWv9%xS7(j)pP%?Z^_6Q7gZ4#drnunF{ma%;UqU0<C%A0@XkAuakbheyVeY_t!H_g!9(wMAlQVals~7oquGbS#CXO6Z)PP0y;k;p|xPE=C8a+492wVI%#pVtZ8&eL|63-`>u0G)_5OCYM(PCqA+7;cJ(gL`AGJLdW^ldpPcK^o-1PgqOxO-a6XRBPrz~e5fzakRyfBqr}AyUKSz|9*CPp#q@-USMsOc)ML)J57>h_L1*fi@05D*VZNTHI?|z&LV+Mm7el2^%BNkpSgHm1VYvY)Mo#a%lIe_KKh&vVoRVN6TI3d5tR+Xg!z0JgL0*V)%>78O?6+_6zaM>xQ0%xl+}iWTDe-9SEM>>@{C6SO=88DM}!VHc1P@ERUG0dtFF%bKt;<)FpO1`sr+L>O60gJzl_?;aD-ScQ6uDkd4KwU`W2<#~^G>?+<i$x4i#{2?gKGY;`!A#?Qt=EOC3$4-}zvkGwKAS~qnn=YxkwV^tA;A7Ezf9>D%r3l`>M`o#ND`?cpI4ohk*#j=P_-SWa(F@#Tv$nkuHW_+PE2d8pPYA|s9jTY&B1mKJf1joLyB`{*K?^XP7pczs+zVr^X$DroBv&?%i0>CKo4%o90x|Akz7b*}mzw(-i#0RG3?W^yv(zcI649&0LB7|8fWOd!hhRN()cqfqxM`NXOuF1jgMV0qpJv3oi?ZPV^MIAvGnt{!_%5q3Bv>k$Fc^Abzo}nCos}EJ6tHA~wCWGd8seU$HBXzz)u<ItE&57tnnMHg~G_MS45c8AyqGt^NS^MhL`hoi6@2kkgju>j(39sraYED7blq8Sat~IxuZ!)>A0<Vt}1t%Y9WGILAYtsotr0f3~V+DK*eL5_-Th`{&`A_LmtK2uRNzM{TX8mdh35|^MVf!+Qy2_NbxGCL5S~}p-lToFQEpc?dx=vSc-#EU-)HW|tB{$=TI=&a5;qOKiR<o*_961`YMm-yt`qWYBhovA76bZkJ!5UzzklVvVR<8bheql8=Hyfoatf#+0BPlL%pqW)e)x}WhI?iSgGEcBEe;qCnw1Pzr7g#kBoD(aWjC)-O`&I~Pv8|?Fvl-Ei<4F#+qhP{kl#9H5-{sZ^uJ7HT;Crwfr6=C48G`~-%1^_#&ToqPp4d`7B=d1hNVi03%qW2S*HU&Qhi5a@2uAN#A%53cod$*pf8wIXmXp3P)X|4japaQ0(lGQ^2*|mh62-RIhmX7E)Q@AH;6-FGXd`!s0czVg9v%QEuje-%##!;X5@96XyUf?I#OG=`II5gz^8if@{-i%yI#CIdu<C8#Cn;x)E7;9S;kpu#@1T?YNWH?Mbf*>mBonmeKlMV}T%*hklVS?fn68}_nl|#PlWt;tijK8fV&Nn<qJ0u-*CWouu#)Mg@cp}aqaIu<^D@UHJ#uY;4Q@9_c;l`uSBOqER;ve{k-tIsb;*=MP(pQ4R44@{OgCx5Q58U~pUi)BE53{iDiP3%C^O~|GQ+HcXx}#SF9pL^t1lJ&?=)#(#_Khnl~8$eVBlV}s`VWM)Y_{6dBU9mBWJKdQes`om39$zX*bRK;fb*xDjZ17WR26dX4&~4a{HEvYLF@$Ow-zYg^G(Jl&|D%QOd*7Qczk0ZhkRiqj7@Jf!Tn%M6D^cvq5hI8jIW8+5(X3I+Qpzi9qx^Iwx&Yoy7cc(uK`i+m3Lx#iL6h1H%=+m#M%#e1CPk;lMPE3XPNaR(R(LvOc8H>Yf8YlWCjCLsc8K(;mk{NExQ5JBme^;6B&GAYZ*!Fn$ew;zaz}6Vl`=LTgfq0<Ug>Y0MsYuCDPxLTQDa8*gd-M;Zd?H^s$&X}g!~)bbPo_C?TG2EPh7$#%n3z5GF_jG&WPxp)ygm~-Oji2>osfU>ywuHlKnD9Zm&urr(tT}79I1sw)_4XXs_3u{B{m>3iLZ4-QH>qg=8)?9Op?U<~&k|r-nL1ek%==}o)z`-!mf!JcpXk4r;ay(L=seBT!nrf2;bec~PJYr<*C-gwnl9)_S<KSC^(`M&rtmCxO#z%<G;H*;US8#=K>CUvNkNp%WIu;wxg!YiR;@xRX#V?-ZLM0MQNM*{pJe(~|5zLV-2Am|i|NJ8ayk`-#2N6b{sKCJ*@*bpDObk4&c)4Cer8lRxG88YTkQ^1^mk_ysh4I$z=|=@ewPYhz5~k+Hg^a-FFxMz&c%XR+hlNKv(H#%dAG~{5SCSoU+J*#=JC1iH6W{3N|I`u`Ay+=x4pL-efy|^nXNKcGw>#jIj!a)-P#NqN%ZzY>b6oDEI(N~lLpTnai8?L>aPyvb8fQ4>J-sQNR0Ol#uCq?*cAN4IefHqr9Cw@QWkufv6XYMaNospurpm-5WO<n8n6b03Fiy#9okzpgfAuZt^DmsZuAqm?a^r6p1<3bSrYegCI%?#PM66YUF8M4pbD6RtGXAI6j60nMj+_Y0(<ggoq3B#3qn2^(jhQiuoH>~Imo-i!SE(#PH0Oo8zLyrdCCdL+m-dL8*I%9HxPL)WyOl4XRhDf4pExhg0hdoU;?y&O&w5O%ojZNHU2vfKjMYmOroCsiYC(GiGN_e%0pbn>jRPHN9R`TAVphT_7)BwK;_6JMM))R0Mmh|}@?YDvG|?t&ToJ8N#gX~eW;_&-5aG*mB+gb?ocJk3^f$I!PRPC_GG-`m3ERF#lXFyMDe^PEhPda`{~}>zTfe#F^R(c8$ZFH_=&pcF<FP*thELle<~nY>sc{Eajun2!?R<8(C6-t56yUz)a*Cr;4;qy#trbo)rr+%ZaKQypJBd1O@O-aFw&PB-fN{b8UlZvQswIxess_O0P7tdFOZT!w5;-IYlZ9Kemf^JulGo&OQ*$Ey{p*)wI7NA+R<XqITM8j+rSI2PMTjYvHBoQ0xg=J0PBBKy7Qv@Zb7$NkTTUw`_a6n-)~_>z_tQ_?uRV~H_@n5mfB|1C3h4AWwCNDyJ{j>fnfW#qw9&0JohB_Uj&MK|qE1!sXqgFrp~sUff&Dp5Kb1Xb^l_e8HI%w|a&BD+3i%tzqVYA-H2;ZEB6DMTffL%wVordfM(?`SaTVS?-(6bd2n24d*2`W8qoVXFJ8yYD|LnIv%7IJo)!u>AJ!Tw!hhhrJ6|8Tr=;gDUatd-&h(ROI(tCl|D!&58#w2kg;14knlik6<BdYQhvhyS3`YL0ssJz|yJw;KGcY^eMU5T%ay15kB@l{s;*+$2<Y+`I5^Nz5HB?w0qJJicrXf!nz{uMv;4rUmK38S;WOBprEl{D1^6cO}Dc%Krv1+MdBk{U1MGRN!kj=Wk_%6ubHh$;Rr?~DJyJs}qv4|mn}A14@t4ktpfR%9CI<Vd9V?rEn0Cy<i-_DjEz3G>x!GfAg6954!}k{L+2WmMSRF9BH$3VsD9-0tT1nke)_!N=Wv*R7&U6d-WHJI}xIWT4l2o9MVOR(F{mQ@;~|Or5QjcTpuD^gQi`;K1%osGC8V-UQv+GE5bZmA+~c#ONeFk11M^LUhaI`*M!49`|b&$c^&JS`JzhC`Z>>wN~-0>Q+xOJ~S97qVoAvO~|0WAXuc6F^WGBPX%<x;>B6Ic=2)31i#=M8NZ;eYy5F`wTAjP!$<X^V~F`DafDOqkN%LmO2Y(`08i_!V$gF_6aH45@$~Z1mrqj$+eLPwJsdn_?iOOXv9LniF6Ml(tI366{vhW;YS(du<5G0cKyry3^mc|pxc!vZasjn5gOksJu3Nw~s<eVA!-&jV%(D1`SgdR};*-CVZ!Rbh6LS7Hn&*c}-dOq&=HK~b+F}$qSPUYQpHEf9+A{@Z9R5zC3RCO|P(;OtDAphG(0Ux|<rkL5v=ehp&s``6s`MN2jp<V{O1Ey#y@rlcM!53}kKuZ~>(u!=O9(Rim4$e1Jmw8}_@iq8y@TF$t~SUQ=ReLDDSILsmy?p0Gn{cwIj@m-6jS=;Jmr{f2jD)I0W!-l+x7JOji9HmTF+zSKat4E=Rr^ly^YBTaBIJt5+O_(ElaMnG=#KhuJ@L{`6z3FFf&xdH=fUVX)wq>?zjsbs=s=A59n>jVQs$GzZUi$`){`8mUN)#Wabt}yLrt(gWuHfLC@pHV9eH(#8Qu>T$ViuUuJU3zE;1nekm;;xOY(O7?^9Km10O_$;ku*X_lxd+DVpUflD-n(W+BQr7M80@dj?f5P)3U&FbxnV;`1-=}2{Y$$gFL8f=R^L1nt#A*8I;3%$Z2BN^UG!JMpuYrLMH>US6X4HRJ3jywJNS}l}l9=KYa_wGWz0fv5Z3rn(5S{bnc!l!ntdKFw;wPY6RMssW>X<S+iDyyTsu8jCinWYw}qw?2((I%GY8sQfrZYj_O6!4cSzo|B#7VP-6|MGJ+pCq&^L@9V{%ZW@4K!^sYmwKqD(u~%IzaQ&}wtx9y=~M!V02)*)OElm1QTdZTH#f%%dU-m^7uXr?_>Lyk8x=&K=c0y1OStA?^D&sZ8ZaFb@%^h}`gqEABZ}IErs)sd0K<@*_$G?@Q=B|lOQSi28R&##dT#wPNytiQQ<wxOCK^vaNPdnl`ge?L|3~Or$K*QsDT!Zku_{)N;fByX?>PrK>syzlW+5JXW?tG6^s;{#wAl?BuEie84m8M(DGN0^mT+wqErWbTB+!jhs>7I#9o(p$>@>R|-Dj5)HGum%UrQ$V>nJ=`3m~d{lLFzu6Y8tw%Do9N0$cZ6nnw@5CbEo}sjimQ@Uz=yHM%G6dmF9yp$9p|F&F{5A(q&~g;FxJ{h>ojLGDPPKbxMuSrLEgTV`Ly2|@fQpd-2e_sYa8FEMkv1uPjixV0kTPV$H%3Y(@-?Bnk@YJ?!PhuwjRrl!&{B$6hq)}!oM%mFwCcaGh}gT%5@L4dkC65cC%*6hb#MSeHITjl1#;N1NjJpQz<OqC3k^WQjz!~_9FyPQ-_fFNQH21nL5e!<IE(vv`;#qoo+eV6D?nYdqJeXwQ>I@17zged?Ig|mf4j&-OQu)XgEW@H?SAK<Olxs$B%2&{uF(`$v*FT!(`6c2d6S~9L6^&01k!++~0Sw@lsAm^!pW>rvgv8ZOBT*8PDN6WTdViUC7-lWk?6T+ug?JPA<ds)zm>469R&MLIrCy%7E2+}3;&6Wt1@j^%mlJ4lKf}O6igdp(nEF+s0OK}-VYwkssC;c~CkA|}k^0~IVsp`kTxkAuek|e@7^r`eMIbrr#>ji6cn-n>;^{?zVQ%M@5jY=Dy<KVwaDB4uQU>rn-U^2}n9NoX8=!WmO$2<H?uppa)9mIjfLX>wx#JP3q3__d<fXnh<fq>-2g8A;#@S5)p=8Ila$Y5jw_+H87=O?g|8z1-JVkak>AGwyCN4;$|A`F7LX$nQd2k>+$u-2q4ZuNHuxWP1ch8Z!-)O@p?bO0zf*ZxsEuWU_y@^UV4ug5SMC-Fc|Ze)9H<;Xh6awot4uK5}cJcr<<V$nq=2fiLzRSzqdAy!{Yt2!YokD}~Njll;xv$uNPBy(`uz4EWA7W3++Nslc(xxq?M##puPsle0LETUqLlr1x8cIi^&$On1<>Ja()_CDVu(fvz*)Z<8OdgcU9qlfbgFH?^~eNd=+a>rVwr^3Fip9v+je=*|`pXY{gz$LAz^WU4HpDd7-np%D0L94pfuiWH%R(CAcTv$Fju)qNg*TFDfmIs@&!LlB^j|`=p0&kAk|7~`5E@U51TM8KhZP`BWs7NnC4kU)+oXGD}y<HpMzRCZQn`$YU64jG1*Se^&EiVi;H_GhDQ2{NdUm~j791@zny+vapOz5Kgk=f{YUsxiE3&)H-f29yI{5CwZXuunAhrL>CYbgURl`#V&I1<u9H%cZ>;Sg-yj3X%kUbn=zyK_nf3p8_ro5@rJ0gPVE@d?6@s4Wt0@Qm_?S}yCU?VPSZwt&!fZc5k~*3*ue1z|zH{h<M!RDV)^;Z1355uI9c?Bwbg4CM^zsONb;iV{ah)4ZrN34lW1Rs_lk?>Qy!)xKn%#d>m&h@`UOpQDHphunD1^<rEkO#*L54NmcT64!G@J;MhfMKwCfxNs_ryQmn+f+Z`-JwY_UO@CcQ;*T1qk*R8vtGcey@vrOrrqV~jp@>~5d&*j{bJhf;!33w=5O(qYf?``ARG@8YM=Lk+NZ>0)z1%rvlG#D@H-H?=gWD<pYey$FvwssC^0gm_LMZ5|f%scZbelr@-bP8Y!=scKK<#t&rP*Tv_)U+LfD%~66FMGVzfH$K5<X0Ts_cazlBR873c;@0!DLMCq$qknfKH!6-oFt=Mk^-MWy?^1<lQimG<yS;vW&O3;NGe)JqSCT298Mko(cRh$U|$vMcN><aHr4fNW%;Qg9BW4>+oj!uP-j9l$SgdC9n_53yB|jq^nzGE3H5~LE__BhasWU3T@9?k_>%&T`B$7RS2IN3^ZX2iF>f8#d^(Jpi4$)sM5L5Tkd-X5w^jGCi~dCx%b03z3$iIkaW_e732MdWTp?ZV%oj|xoT$LBuscAB$|0VaZir5R$6HMe9I!Sg}ep?I#D+f5^V-&)6f&iGhJX{JQSO2W%0t8VC#Q^Ape3<N?boIc7cr)vA$-XoL6G|ka1C4B6k?~Jd}G9ngNR}@*2$OURX(w0n<SE?bQLc;0%GpYbZ%L`TxwXbrTmP8pHdY;6%seUA|;<Y6#m{m~jpc-usZW5n|`=HJsOon_eKKU@8l!rG}FP3@GXos$KnXSK&|9$kiU(K_d61+;!5nSBYG6J=sW;d3qgro9Ce;#vq>1ftJDubY$8~i48s-3UJ|h5;l-~gI(_eK^vvEsbyxnAQk)`K@4RsrtwFhi!b#NypG~EhGTjDJ|#(Qyr`aOS~CUr(FtB`;Hyhq5D=&<U_*SvB-Avt5mdD$p;!=pPA)=ANDAcW2c<X(Ai!6nX%SNKW9R3i2$FUf3JByPK%N>5Y5YzHS^llf4$_+tZex+8y%pgxcWErt2<?n&Th7*iMJNerfmFg=QoUjWXyD8Z4m2q%0W3sH+eF==UaNHeFY~sXYklZ`+Xr&5#B0BUU>{h2Q#wss1Qt7}ma!oHhqM-x|04o=d!R4Qd_Mgk@CJph;hyQm)rEb2!CH)tcs`~ZfZbWG8B5?diLbZ@+B9m$hJ%`475p?4o$h?1Vzj*~(dWBa2XV^^%-Y*JY*=bL=MYuWLAlGCYR^n~a|nN~_^y;iBqo0z7cXo$`DKCMOGkBN4$%^fJ7R`F{h$j=fyfMd6YzdQV6^@QMeulmGGSqX<!LLFfH69#o6KW&>wPP}#4U0loFuCMY)697Y*}o4#96^Qh(Yb<z?VXz*q2{3VYS1PAJBs?be#!xA3ad6u@Uk;DKO->Bg*bH2rjU=^WVdBl8Z=xH2O|#FC!`I3>;OT+Y&DfD0RNgx|roEK<U@%S(tJ<uM6a;IEM*r-%*oNVtXS*bd2Ch5rY`F{EDUZBZ7xUpXK0z1>_Wss=TsKAxA|#Qcm8>WKr!KM&P*+6u|eDL{36SA3E6Ok47FOTT@#;=r+}9C(;4JuX_Z>ww2HXJ;&okuirYo*5R+EF#{Mt+fYdjbF7Amhp(8+c3Aj)nRE+R^RLMSOJJ1(8Vb3b92!TgNb-F9zv!4NIX1X+G~k*75nLRw!`^`>OxBUR6A7#tJeC~^_0uo77`qnw&)`j=rFXP4!sURX$7u*Q-1DMU!a$iCbfCSmB?VJjS!VHS!Y!7{1sjuyk&VH~aOb)DSm$64ZrLMuI74I}oz|a-E)A(eBw*Utv`_P67d<>Hra2UhF6cTzTN6QW4S2IIJ9{tubc_?z&$J{j-CX`0r^&w(aEh+&t^`Y~J_F9H6!nPfGH98lTwdAU*F4H}s{MekHo?XK1R!fK=i;u$kyoA~wBQH02_dYU3Dua}mz&b#LDT%08!Xk8_pjg}yY#OVIaHiDfHcsL$Y_~~x)rF|+TN*ddSbV@0Auqu{M;yOx*}_}q6}_OM=u|5=B7to#pq+ZynWZlMq<OQPI*AIjMTqMa$rrdxzbrba`sKOW@Hm9ah(nZTk}vJs?aLw*|NK*txEsPaMd%JPUBjDitOO>^XX@D32X}s&lS+}fIF#``?7bdTkXTOk>bv6=^8vr#*if@T%B$D<mu6-!VJFRotc(&Lmwxn^bh8rQlB4$P_<-7CF!Hh{;U!n_4A_HkKcn6AfWaNfHXR2?0IB=Yy(>Dd?WX6!~^0Vf0^{H=2f)oYDt7=%m|cAtd3ka012mw{!o$^G@hT3-2sf}%}=6hYXD@n7{R!Z2CLnc5iAyFiZRn!{R;z*)duY;J(V^OyZ(JTyUoL`l(h#+k(j*O9JFsp8&1#ZWddt^Q?b}`)?|-@#C7R4P}NzQ`;x-6q~&1#yxZbcdMZ)0q%ff{dHF;zAj{VSMFhXYI)ex%z$y{9U0AANpxM<*3B3Fv>ywEq{IywRKc+qew7Yji3MNJ=M->G%{Hq^7Vpj@nDYTuE3*vyQF%vNg(kgD$?+N%0PdQZ6g_;5LK09Grko+;<3r{S@TJ@CQ#Vc(K9tbjB`i&HWFPn#-zm9=#{sL4U&6t5Wz5j8+66kV8*hz9>A2sUJ@CY9ml6r`h0@}NaGI+-baqpHW?;hlVFE`Q_v+-I>%T3YAgPP?cJ%XA^i<P)A6u@;G;iE+8o$0Je#-~>y4?y2Fr?7`JC^kM3Lf%vji8Pq{galv(G~&b@eE1)=CT7NUB9_wOl}=k3e*sq=9ssnDV9~**8D69#-6RJEmRa7`I~oJ)=)i6&V21X60|=pn3X+T32bQ(~8<?73V*_UbeJ6=qHTxw*&x83X5uRdM@pK|WovzjdtJ#_SGdXKf8|MV<o1y7v22t$*7%Uh*w*`ah?{Vr-=rXc!M|>#wC{LPoF;wpge6>apcsVMtA&Kcvh9}6D#p)}0ecO6Ge;b+=@HR#`^;9{~j*AnS$3*-4^wMqF{m0D_nT-Af4%HYB@swjMGzG#b<to_B!-v<zXbOy&_kHr!^uPB;MBxl=U4H!>!R$o{rAYdQxNup}HP>(Qpe24S^B`_8dxG{&CU0=4z(K7&+%Jin`gK8fez8~H$@PT-MifG5F4}1s`rViMAkDVjeJkD0qtZZIk#LwmntBK0tU(UYudMyQX_#QlFNM9H@yCR6J-r<atOCtRqr3_qd_^qwQ}05T>*)El1vak3(FmKEeU4@fh)Bq+3q7N%6^zssEM}iVTQTwxNjL781>3LI+D+)@YbcjjRx7^1g&~36bzGEGaBG|&z)N;tfK2BDx4{I4KH=#0p{`b5?#*=a&(^#7OB_a&-&Gl{!>YOOd6Ow=u7wpTam8_*1o098e4b+^kR!lMdu@X~+myHsXcO$UZ<&rj0AOa9M+XM_j)Ovj48lnBFwHm=;>!VwnGH@JD)WwPEqg#^B?D^fx%bfJFhost!`K83NT8|8imQGzoGtfah}j02hptj5;+*I*nqWFl<g&g=A}Bp;`=mq2${`v%gu@|ZG&(5l{hqp?MejL|DDg5ORt=KFOwFyS0%o=*R?oF}(-opQF+r_ldwWHvqCW$rwB*Ftf}zzm8#cC`eR7^M(;;KOb}dEIYY+e?{L#Ylzss;>rjyJ>8qH9me%Cx<4-i(EeMeZtH-egOlci^Sv{Gj#dXkEtb0N`!-0kwnvcP7nTz$A+p|S9C2+}Lv=~w1#t==~KpFKcnDhT;=SnwYV#33JG*=>Me8?3()CWd9V7o5d<)HF(v`mqnN#<fJTfXXwJ_lyqiL_h$L?N=VsQK!r1#ucCOM~lT0*#W!Dx?_6Fum@Uem{B0W4+^=Vz2(#4a2veU{|#>)Z<jKqY$*%(Qtd4vZdoA`dU5ra*rJg!FngdwP#ye_Jq9h$5qc812}k`4Nv{c_?Re~prWga_u=)F@(PEO6*$BF7_p@JB`V7|I4{HPy>kK*r(JU%5*3<UXIyk;)D1n9miDhr8Ro=NdneVgql5rp#{rop#ZJwwvQP9_C(pZ>)>}>#bAB?T(M5fJiX1GXkzKLHvUG#l1Z!R@}hd<0;VedqzDLAigXRFQ_jP`x5@MZ9c0U(K}Y8`5VWs<xveS+ZR<<e53fGxB^WOQK8kcYd_<|?Lk2hjON^e-oeeMd-jsnnT=89l#dI2~)itmDNRNW?S8^0SmpzVjQ{U^K1Jr;<qxS+`%9u+C$0V196a)AmwrP~cr-_(IWeVlAF6!2MI^xsb%1uDT&fz&6+6uOxvr>+%ygA^ntV?~0N9ltrMD`0*lJmsK@+H}Z-m7pokghNzW9(kRWNqSoRvn4hK;+Ns5v4tZv*aBB8@hSZQIKjOBq;TQXJ6Tzn|N3BQ|ZxZU^k5kw6eS>ur)|(;f^`q^j13B=y#%JM)W7xVwec>;({S%?l|H~R)h4I*wimpTr+Hzpl8hGZp#!G8Ah}f%q$Q<FYB<k0t3|o|oZ5k~#tvS3+;QaW|v~2QmsR>3$T&CixH|mivg|OgH^6EStAjX^f_*}jYt5xYcaUAH|!c6a7<lL(vY|7}I(Ad$Zk+7FuTFjxnOQl!04(8$Do@U>f`v}9?AywBCR$3kyVdPKa%I~t7p`oKd9@Fi0BG<vL_0{iXw2|P~x-geqElNRq9U`nef9~rt4rV}TOKPDDnchjF>7{}{5EHWwJ#jc%@G(6Rm_(Eop*JMPyR->4+{yE^4cE5{fUg~l`8J8=Xqu>tKU~hWrE@U$r)O83_fzQ)ZhDsv!aC;U6FBD{UBUn*gK!A6R$^}Wb9M}4JbZE{cA<vftM!~VK#2cQ<w%1H!G|@yEPt^p9+BwA4(Y}NOG6j<v2<JhFRMVydVP@q*UwQpHY@AgCFWbUS!WE_rJ$i&RO;N+EKgGwoav}2$aF+d45>S4Nd*~E_8zHus6M_qw4uY|(hfMI;{tqo^rl|zSEll1Y;gfVqnZI6d4k?d#N&Tp@$zf@bPCzQQA#F$3ZTlk<qUa;9#Cq_MAe^8iP<R=arWHjdSCwvb*hZNM1o)pn6n(=ej=&MZQ~e^_QCW-ia^@`WwJ{Bv^8Rq=CGo`UiV>-W>-##CpB5dhHSsR;BGKwriz%lTIy8Xf^(Ee)or=|^Bj8Gq>jZnJ)@+5Ihj}Jh78$%m_E>8yDr1fG+>_vsQ|OjV(g;q%Q7GF$aTt8M8AJS8aK8^bvZRm*`QnL?`D+AY$rvd79)?bVI{8$x517mQUoY1__F!HMo?zYrjg+~*1yVf9Sea;^wg_m{24A!BDqN%hOV8g7I7et-)<)uQ(G215~H$at!`D@QJ)InirO@NP`TcxC2+geQ}{@Sl4yyVb7Uqir>A*67~}RS9_yzf>TvccB=!XsZ4M(!^<%zJ@F9mcM-UhlJE%Ur23N|Y*4M%`7e^e$$k@|t?*<WYrcJlJ$zpftZ(bn-#;voScC4nY2J!e9Tp&7NZ;I|@xr-Zn`m+NaFmcn8`dSc5!}tfqe^zexi0h6qmo*X4I4@!(d$7HfeF>@%R@pyA1q~NBx_m}4wolc!iQLAl(N=kqC7(I2PM%{bTVQokN{1S%x-sJ<8=*wt@OU`A@_12Q9uF;q&EpE=Xy`;8EG=15WstE|mqy8x74M{a^-prSF-se{Gah3UUt$(7Cim{352-u+3{AzXd2M3ZN!lX$QfnH?$xZ8NC$rNjUf95Hj>n@MzBu`3bHw8{r-e;E@Z>kL)}%oLmD-aG^jPJVA43!cdGT}Cg0K^GbUMUg^vAnPKMP*Wy_5mkBzw&8p2T1)X1LLFTt}NW>(lo)Cw~nzUq6~7$1sufVwn~jmg=YIWP-eSO7quK`yoK$0MeG5y;|8S%-M@HYgEl%HXj$`n{LeB_E^(fuyqQSTeU<i?}-!Fj^QISM(U&K3Vcfc%@+`88MDj>xi3x_9GCxBkdQvEosb;fu9@#IB<Kg5@wy<EQ}YPHOD%Rmc&q()``;(pk*=!7@?qPB6K2&;T07TWuo>9Z1Cw+sR&an;w@t&ljRO)^U7W8-U+6l68#682qQMm(D}q5_hEZ)Y<X`OvT7DUtHWhQ5mKVS8xg&sHbqOr&|C^y<P^$oVEEuUGV=mm#g4ck-TWPjz1t8j}vr(O9Jjp~TE&#^&#;(0JwYxUw?7sb0E|`?`Bz@6RA_M4jw}RF<gI&lg8o{&e<Tq!)g28+HCbo7fTru=5wKBMEIWblWPCdX(MjZI}#x;!st^cWu`L1U%sTdhY2dy|`>`dno=>R}O&3Ql~{%?x<Hz6@qJ?<Ie-GC+c0+mTR&jO|}y6uUXrC2Q`Svc<FgkZr0`lYCn{?ZO(J+B48o;`yXZ02il&O4Vb!QCsbsbG@D2;A4zg^DdC${>mq$mA8{RR{vTEri(CCYJ&k=u*lqE6kOUB|lR%FSm0UMTc3C58kKOL7LBT3)Y4{?o{qBKY71!eYPs4;g%d?XetD=QnuP8SuOO*nP)7(0SjQXHL|<vQ&b31{(<dQDZ+lh626j|X8PHT0bTv<Y`nL$nMmj5PyKs93s&}iWQ<Pls*RXl?^*G-cZn4?GJb#`qK6X~@L=Vt<sZi6^36MY6$VRrZ~3ERpa)Q%Kw8Ay1`SK1NmO95_ws|uMz3p)F)vYuDSk7fTSbh^KOp3KBGQl>QEcSpZNQoqvDYiFgEK#Y2o_>ufOSjrnxdUp)C$~{WpJXoN8ybybRt@>H|d#3lLMFAR6?6|YZU>vti%DGk-9QPl1~Uq2<3Si;T-5dEca5ye2cjk7y<m!&&ttca#t1)=UW-lCF7P;byI#qd02pS@PibFawhu4;0b#)So-{?$I!4fCA^eI$6{b0IJunSq&6U%q#I0HP=k|E7VDctYg@*(_m`_eYS?PsTf$cdwWW>+-yE-mQl*gj6I*}dYr(K7{vB&#Me{dD-@x;DNlL^Ji$C6Ojmxf{WOorYXjRbl!^5*udINp!y$}L#BakDlo&6FZo3*KfXMIA6Rm0O3hHk3bqp1)Q{E~CI+PWE<P0)bc`<RZ{0||d7;bn^zGY)$EZHa;a#ezU~?^fz^KYW)?y!6v@o7hP39jUlV4z!d29Qa9RhQ%H~@8SJ>O|wSH{1~L9U3#e`nu!gm66)(Jv3MzaDyqWqRrb9o@p~8gy=ikfGX7dckqMN{ViveZ#t9nSIZ~^xJAFQgW^mODkN2m0N0wO%Poa9HIQ~Ht`)UY9HmPz7D}tV$n5fCLmWy1-H>2g_K&Rc*syQ9^x_%M-1}a<0cI>7a-_HPNF*U`iNQ-Q>V{kA;3Jld;4NzW@^h$F%&gSG}Fp`JwQ_qF)TVTbqihE7#6(!^2Bp|_2MUwzLScY!It3l_UpU`u5bY7jV!kzn3p>Mg2Lb*4r)xGugY)@-<@FI@DGZ|h(bXMJtN=<@rW1|gyg{q9<)+@F<+)CN8B1*NpE9hp#CK8S3**73T%J#+l%B@`BxsJ4flTf{$>7G=XX6Cor8qJ;n0B<3n^al3u!8mBkjBPk5{S;+1M%>X;-hp{K_d#fpKV?*>2d;b=s*yp*4typW^z(*9$CO?}`Vi;a2!bpnAt?mV*O3PqcuW;R21*XXFUsV37=c5kNUG|_tYsfs7NHs0UEx*yJhWj1){AQ>&se$0iKD2T4NtmRfjA!f^@aDG8;SIy*9y7!s@d>QM9CeA2}MWl=bONFgsU6CfLtw=9w<A~A~L$czyT~GdfF$V2r?@UK8#%Rn_=$nCtwcuw<7MLt*JyokosPYgasw{3Km!_7)<eZTSU24?U15%#}2Vy#MYov4et<*1Bv7x3ctey$`^6mnkOfZ5MA12sO5qMCCDc5;=PNsrT3M3(e-W6=E%3!1DU@NQk1iFm!EazM!*ALsE9vKmMSU_Lws5FXTYQ|hFCI+?!epe3NgG8TNUjpU{|oSf?FUWxYG}718iKwk01`*y3jakoEcQiO#|TA?)<AR#D8Op<pbg538+Q9Z!neu_&giDhSa6vFgLdGzhl<ZP$o%;4BlAOv?_DqbcT?t=^p^>r>0JOeQ*CgKN>^17pbgZ3x}9Ixs~n**hI1EQ6<+(W~$|~DqD+bsuc7p%|-FWgQ~zI0$|P$W{NoYL}D?6>3bPQ?feQyJ%d{><~SCQPB~J6XgiQcz2Fgxc_F3r@+JHG->xRmVzsT-QWV=0&87=|S-HlBy?940qU{QJL7v-J5X*-Ei>Bp73^DK2pfz|;(O6`3>68{{bYnO*C`ZNS(E^T%3cVp;zfvG$4ca7FExb)3X~Y0b{U6i#7!u1v?HQxYMjEmaaZew!q7v}-D;Ssx!%r$_W`2x3&;`Kwi*J=3$%qpf^W(Ag%!Xh=K&%5&R6bcBC-JUBZhah?&ElIBH<wjLZ!fj{vI9LQ4K;s`erw0phB<JFVlyjPqw9;tKS~GCw=ELC<u~ysZD~mA5pD5@rrpZFH_v)(?&(J%ff$yTa<nK0YcN&z7O-&8jEm%=VdREn63x&PQo3F;`#21|$PS~`>#7P{0%}syOrafs`W`hLvq7g9qbaiOPE-rDWm+VrfRq~u&VcN^A|b96V6M^_S^3{MC$=V7C2TR=azH3ZnVo)-P02!usVxUtnQIIRYWBN#NXIxNP!KI|1lVj7R-VJB7SVZDCia@44}yM_bMjTTv>kCR)}A{7hy&eeSb9KdEE7N7MbVeVz1|UZm>ecxau6!&IT(`>evEQ)xYK6>cyKbMTdUo!zpD{AgKIqbcBpv3>%0@PC0M-8e++#96KBLDR9DNwwtw@g?p{*-w<NEA8+Rszf7kznZWr_OvTN3Jsyz9?@K;*CP)B|0xnMZQ+1&hSHMzQuz88v~5qlwASdHat|A*s8{%}IaVL*(dJR-Oj0<X{)L@@p-%(JrF$1+Kl?KgDJyo&F(Gb`}nA^wR6I4eZ0Wc?7|*a)fU5D4u9s{=!btY_{B;)FId61BUb^87Mn979AAbWTV<D-^L9U91+tf(s^`vBvz3aF0(fhkhfagNzyIf@dHtDwNkto;as4`YDOni__92N40@jw%n#Nl5R-z94130>5-KyA#EfegWD!4Q)}0zV=o&T@q2BGDTQaH5|nV9A`bGQN%I}hzT}le-$T@X<s7ABKpihlD;2spKUXrB=fA4Y+|Gq6Je~pbE2TX9tED`SL({w#kUUOIo_Lroc5ISqE_2-3ZpC@QYc2lyq@8u$zg8a!*HnT#JFo?*?bs;l6jy!^fv)QirCeg{%i$yAl)6_%kU~Y~PEpR585gKSm$kSwz_0MSWJPdgOnR1wkepFsqps&6F20eL;Y%;c6h#bTTEqN`kCIN~_xWuVzJ7U<irJV>cD$)wKD_KBq*@HX>$IuyyJUufp9&>Lr!sATXDl_8JliF|@lZsPwH|gU(<=iHY&>NHf<8>!18FQ`U@5*8cM09r#TZ^rv3To?MSX+^{=kG+7+sg(2v}&qZC^`APiAg+i`8Vx^C5Uh_AZOJqTP18qs+R}^5OFc%7U#rp7^`l1xwzsgrqyj{%&6HDXh~wxzcrl0j`oUMMPc$_A+x~F(WeTOTn1dq&<5m1}bNJ@E;>+wviITp1`azL{gWY_&B<V-6G}cS%k=5xyR|I-Qo_U40}wBI)dFz^={qVkSa4^i$ofdfV=k55sPOSK&WOA)6a+^zP;0$-09B6T^_1J`K_&8-4quwRHN6NACpUzU%<d@X=j)5h)g(<Gg_!SE(@9m{x;cL6j_F6Y{iSPxgnYF{L6<NbX<K1M575rkmrVmPqfKRA?j}sJk@H|%_=DUVS`(kRXNhaO72A4A%wO{+SrIK@^aPvpXQj=4idF<^!qiIO-FtC{0i-jKJu&5XA6%>KxP|{m#Os3e*^amWauD%Fsd6vXr;DCGT2^;iN<gf>gTBBB!GFhN4}*P#uZ#3CL-vPryv%!p1*Sp0!5PnQf-Z7phK*Q+0#Vsq5zPJVJ?e%BXCwDN~-*a=j31+grMuoP*sW~I~<y6xFaU<>U$LG8%iCij?gR+KF32bwf32<4DOM5t{$A*IAzj~CZJL%S!ZCZS%QtBmHUg2t2PFxcxAU*a~PU}l2Z=_8PlBDLg)IXdkjaG%nyuE$_O*SGZ*}eb^*P_@887_aN?(aghp1~IWReXsFF=9*mT9DVL}SP2#0hr1d#bZ9#?b8!mH|iN8`JnN)HT7cd7VGoR^^-N#({fGRh~odc%s&u7#Kji1B66@TK87#RJKXiKqf0fh)q^T%}4ovjZdt+JO;y>Vc4D%q=pBYwS=nuLH!1K~Lic8F_r&OiO+Keuz33oL@VZjDJp75QL>>H<4`%U<2Vye_%PrCZYWaU53wh)&K$hih^CWlzcw12eK7U<7s6`$9xVF^>dwEr7Bot!Mk};)N9@=uirv($2icN?Z|-<c?(m8`LP?0|E-AQeX&7&LA(A!II#W{q1jS}>u=$nfZ`t9OW$9DIfYSae!$U%Vm3(1bBXfl7J--*UCX=O=^oZ5IzC@*=twMv${!$H7{dOGf)%e1NP!PUpZ?JHVkxQyl1%vIQ+2!Iq$||n&G}ZCIs)65k@h{*;V9NBZeF|-#v7<BNmvphW>>+X{Sd$)SUKtHimNd*c+jAssf$<~=Z{rqdvfbe(ea?vpy!DBp>bwBUyI-i^uG>v$^iv^y?>-gjSFcBX@j5H<DRl#yz$sfOwY#5l|3!IYScoBl30(tk5qopP;_c}4QP&!vWYc)hJu<7g-BE+^NF(x-?YInAyPFC(6zteS(6rfizVwEMDTEl`U^^&+M(898yx5eu$^%HdqxpyRrV&|uKLGW)1oW<6r+XBw#__an;tQ$ID9GwwF5*kd^kxqU@h%?bx^T0zC(_tLCA}oOVcLjB4E;<ERT=2%%JMg4|G^)OhSOV&`k(g_nl(o$`H8QL3c;Nac8>t;HgkwH6vy2En_qmi{fX!XGmwlRF#EHC>>HO(0fCx#}|Vm<SOYsL;00>s2$iiA@N6%qKNYrzxF;AK_7!g?~kw)o5gxuHI?f-4OR%gG*1JWI^VeZRq^Cv^JbnQibIHID{W8C-9Fi1Lh;Srx*e}PJSnZno?fOTrgh2J9=<G@3#k^{&%PMvGJGuf8cG0?>+~X(NO@odQ+ya=8p+PQz_BP8&GgZOpZg1a9k%m6i8*K;d(kUg%o8)_o{9BH>q3?EpO<1vS6|nqn8}0iJ6VG<<OGb>2+;p!tq_~HLXK!id)*K-Uo}y*FrW&OSrAs6|GF7S&YQiLs!io4NrFXE^*Yu;))l+vQ!on#DT92hhuW{MfiCU)=sI^2rWlurpC*bbG3WFy&fpBZooLo5#rv@)f<r2#oR&#00b98piZ}10H?o839xyd@81c}XqSkK)R{_UiU4UwZ-UAkTNWCi4h|n351%`>dlszoXzU_Pm^PJh@3B}(%uE);}3AITU+#UBlcoTe>g(BnGC^8~LjJ8CYu*aN_R4_rA8Letgmozt!k$p9|X5Kmd?N}hy>u}vMFpTNlPN{5w#)i&6=}SwJg>-Jiw4^eQM1#<2NN%Gb4S@L>E@e@xw_Du`yjlFWm;sp0eLt{fG=ePNwLV0IREr08L}h<0_CgAUsUh6j0q6D=Gt2piI?l123A4&i**@=!u*B_VdM&+Hc+7$zbx;hm0;?H-Zka<Mjco&+yB$5I^-#t5e=l%`vy^M;{i9Vdu%VDA00a*J^ZpGsOEx*8MhRT!w{UiUnCW5+&+p>t_<W^DdR$ZOjFak`1%dcjuei)%7@jT*Md1l%(tWAKRMll3dTg}T&lk#l0(@^|%m;&X;4LI%V>)@RTuDw5?tvGNx7x?(2QTI~#!4!t3;_w(?h?UsC8vl=%{0CBUp$K*$I!w7s&Gzplf?=4SgBR<s?<WeyL{%LY2{iBlgRwC6%-fa&%Y8+LW?}pvkw_nPxe7m+eaMr9tcVLfQ4o-GZUs(g^R0_vqr*m83Dw+Uh%;=cm9pR^h)Pp=VXoX{2zcAfvfvy!poWYz(iD`=DI=wyfS@B3S9snhf2I#N5i+qM_hGtcjg3B`5VITrHvzF-=@I8mzTB%u}IMX7gJG>04*M2JT6O_ZmM`DSLVDZ5h+BMBZ47|b&v95wT$#A?WQ{f>Bz|TXVel(`q?ZKWoK6KWnxoD#ckr@XruV$Hw`5^apKp(wcVDL>k&E0qntzU&T?Z+I@`!(&ANT@q|jkZsz&hQO2xYAL55&ZvI~vIgwPNUgke0a@!Mf6*WrvsJ$&V$F)H3&s;_<8z45?&$oL1P#B>u)X6R%)YZncRgWL1>xXe7eMTJsn5amh*x_diFtHo}Ou>++`oR&kEfqAb&&B1w3WajP>;zB|+RKtwF`gw3Gh>in2SUQgbp&xsk4Wz)3ESWweje*2IJg1Z30xx-z_}Ixm_@=_2!E;Im$};ewDrsYjnMOE-lhF=wE>;a!rUb+};=gCIBpPQhu;GS2-tnXur}!R@CVuQ`OwShZvNyI+Jp>MG-u2K1&P@_)RtWg=@n;ZsUdrH;du9^NElxKomKCbyxok%cYvAEuSz3_kWODXc<73vQz@tpZ2kAg`1eJg_o^P1%1;JuQ*O#3`jdmQ!N{p|U<-Y5#VH}0wROJdR+cRNu>?%@^o2e}mc*|<*DiqO%l^t`rSOK|V`|-2iGO6_mc$6gzo;8vUfPqFTh!4hjVD{3uMpXN1v1^kLzT|(j@bG-bb`tp>R<=VElRMx9hOhos&ucT6xgJv0TvieSJ@uC}Fl2$x4w!YH)nJ9>0*GG|zdI)&^Z-rZ!j}-75+(rPeaFcQH<fAFV$BPod2OgZ>Teo1)?lk)PREsg7}&V}oQ!I;Vb2At>`)GwL#A1VE<Q#>m`VqQ>NeG_X=`S|KsI$S2dQJZJTaP0_?F@LslrxM;3?gq&s?9I$O1tIxf2=bTZGsqFGRmFjBq5_BP`MqiLe2x53sUlph6A)@!%nVn0*sIXsos`49b<kAPj@jTZ26UQ4@KyY>AGo<ZCRW{ymfH_S&?-q+D24chKpcQQ_JMCz_P}EUQmH&DcI1I!mt{W)Z8;b6V=MiqRbyEVxc>Csk~-D+b*_>xzkdj?Z$%06KAC0mZCuOGktQ=&b8BivUe4fCnIP&u66r0S{N%VAbH<gG>}<m5+C4!v&pWVFy$jVWZDrF<Vun!Lu3me~-@310q1W)PH-~K+Jh&=)fe1xuNTfKFRw(`RE;*<Rx<ZA<*JRe)+g1=pgQrqoxy6o%V?x?u5gdxANJy-t9YzrL7HES0ac!KQjbmY1n~S%^-SF8$@ou(2mbBhhHR6)}s&S8T4fH_`(;<Dz)wr5tn~9l0;8~cSOR7I9E!TYerm6i9(Gic7f9q^+(e(|82bY%<fZBV(S1q8qkA&&tn{dO3<Rc5iNNf=6sVkwr(ZdI9cY<*_a(MW+Fbfxjp<NIC7;A>i!5YfepCtMBO);Fy5bwih#?ccelqepE89?MFpHTJ~$15M}M&E(xhqnCe1ibplW+Kq8__6+@Kf2eO)OWH9g{c4f!j6?6KS&zKNeX<VD2KLppfRfkCKNaitUiFZibC;3G>4WCg)izS+587nQW^=EDrc-Si)<AdC>#2QbHpwUj8rWrhQK`Vd^wKM@J0j8w6kF6_5hnj8itw41k!xq5}adlmouG0GmeLqEHrIj9vuO7(LCu46U99A#d1%-->v4#cL2uL91?8~`Z8tOo!ggr*Ka4i9YA=H3SV7KkT|THvEYA=V`TF)eL~#f?9@$y8;(shLg{tDxydA*7P_r%kYwPax-p-A1}ygAzj;Z3@tQ^#qM(sVuwpBT=VMwJaw0T#$7)l>}vjs3T@-RUOcv3(XK(fx8SY9Yn0vA!cXV#WO~5FhW5-52r8p9fwIyLtRZWn-0U0ch@S^Gw6xekRVF5I0jj*g<S>mgxzLXB8e#S@vnlN{F^Vktxu|L@XBMJAA`ULN9em?y*i=8&c5b_GAi2wtCb-^%oNFrAm)R`cI>VFy3M`T4lgGRRK%$rx?*aYbR^^}ox58%ck1GzJ$3FJZx~juhN|2vpr~~d@w58()I>2h5&!XlmIqCWak)@@nyhwBvkYy!e-<KQz=r=^hyHVc7!wi3WX8A1`h5wUj3c!P5{M-5MzOpm<b0@zi!dkU6t;zy3o>C~Rv?N7h#645hznvG{J!s2(c0NUP!(2aW`Y|fM4i<Xsb-7)BwKQOaSP3$QNjxeu&N+%Nf~_pn%r*?heXnrQ&?dGLavZBRM%NO?z8HH#g75#A}TeR)D$%SG<Q6v<VF|Dp^V$N5yK;>wkEQiOEMbVBUI>FG$AH*YBNhgM9u<MzVi_6TGtqGgP=#@TIkE<m1yJ}uqdO4rc}tmz{m_xu+?ch62~|dmE!=ZZ=fS-?uOA1#tS#f3jH)1P}YF$Liv`7fge~#L?v^Xj*+N5tdiok{F(32F*unvoOpFW46K1*xTQjj(sMrWExPauupZ=x$qFEh1{hz_WHL)z$^jq>r!V^n?XH@nQ?3MKyb?hz5aqkgSMQd}os;n-i-WsNS))p~a@e*$AdV&_DX43IP%VMys#y4_E8WBAD4=i#zu~~pFM_QFtbKs{rZGW$;`-~*-_Vq<Svm=fqb%s=eDVtxzB;%f$4e4j(c5HzP?gnF2NY#e+7T7g#2m2S(+j8+hmNXq*Egk7HN-VCRRCPe%4WK#?8;eZfLc7@E83XX&^PD!ciTxv_UY>0Ls-2)b_nAN{#O0E*u5w>F^ZEkL>vNmBG~1e;dK~^oUi^nb4IStL`3R=GM)bprQ#N4d$2KMkPVY6TrJ$xroiW3*w0a5gz5w!A3HAvu`9bnVC@=|K6%y(-GW)5T5!YcK%r%mQ)=4(@N0U|KO6STw~V3dxU;Ew$;^Q~);b}C#SHlJ6aO-N<8<%w{d&Dz&hIDPq5`M0S8b&zQw9iRjaqZdPSp$`ZTXGho_o-;_Izoeu{oq;o;NKRfGJ$GEF}-PV(Wq#`M?N+V;V>kumaQe#cnsTFYUE8n3W7G|8#Q$2nfQ`Wy`6ej6BhT1moAhATWS>z2)+^+;CFVN$oB6#j4ylt|a}Ngf<=F<HY=7mkBJmLe@0fLQ)OJw5;T6$-GdeAE`g8#-BO%&uDcd!Ne<R^S`3V+Md)sd|1Kn#M#C&og7bjPcxo&KXC?Gu!GGm@@&0uHJnxAfB?O~DPRwOub8|SLBPgOW63kosXLd`jvQF<pHs#uJJ?OtKa~(qWXxu)knaG)>K>p*GBLYNAI}gkBP*1(3G1gGJ)&4oF_S)Nrr9_V^u#8`op)l70B=F2<MQ-$baFqI)iDS0f3fMdi41};_n$Rt6n+)|HGTg?PaHAdY>_P8xgF-O((YW<sPePCHdW)`lmnxDGz`v$&uoM9um*Z3hnfx{Gpf4AKf`j*zq`M<oJcqtdmI|!u3(Y)b-L42j;=?RRJC>Hky9$p<o3wAHoAp^gO--<HVGtg#5XsQV25kA>Kx9Kv*VLqYMw>@3=A&8!+5(yIgsmg4c@}jlXztxMog{k6s7HWAMTcXM~T9KsL4107nZ-Vjmw-y59l`o^8Bs$NHHttfz%Rfe<vsdG3Za7a9u@UK~@cI`tWcz2NEQzAkT0>(h&~2v5K~LEwd=$!U;W4oDH>@>pt=WmRTmmjhKy5V*JniZ^SG%(bbP9n(^{yR4tqvuLMR2PnQ&4|I18!pP$*WfU%%6px%xsz4#pfGXhJcczS@%G-+;FPztozK0k^FQ?M1_Z*?cjBgXg?A)+vWGw2ZP*8vNka2?zM;{nS7qStp`&dnN*hxYhuGymX7a?pz1zVy2J65Gu6z}Gp=>%Wif&!<<E97}O`tLWM0%VC8VR_GGFm1!_JQ8Sb%&opsXU;Tfd^iQT}*QGw8BK8sbgefU7xo0H-1@Y6_dy<@pVkd<dYHdtzKLJPC`Mg#i`0^V>c%eP4r|BsDin#>b2q#2iK!~;;NACav43d%&6d$-=Y%$GUcIrW0#t-8Q4?s!`I6<lQz#kRVa2g(rP~(Lhe$e@PRu#ZTR)D17u)tpSJr8@HDaMz2_AIS7^y}64^60k9UB3CRcb&HPKM#o|g(}6J9a^&6-Q?X$D;GQ{vGQ;$&t7@3>v5!zIaA(d`&2viK7Y6RUR=t@Ug?MLyPYX6&;IU7p(sfaS-Dm&52bt<-mA~Mg?aQP*wB^Qy@4>DI~P-w%$Fm5#nz;GzAsar?0kOs!&~cTKF8SUH?an4cnO;QA}MxCZ~avsHIC9!<J$4alBt8eOWfz|auYeEcuD0eFQ;ww;l6d7g4IoeTjeAON|EnzU%fLj@wR^C1_^Dedw&jYaKi+&w-(Muqp!p>*A<2iK4klrl$nA98%O}*zrIq*R;!gUCD2Uaw{j_Fis&<CTV%>;0|!nBoUP({)@^GXp0xvG+l3`8fkG0U8HY((S{4tm)VsxE2V@i=!7bf-PObtdJZ_aPx6AHwZZXAjM5`CtN)cV`4$ua9HeLY8G||K{YM>STC{mDk{@vz~7*Im(Zx9WZO?b(N0R>D;NwrHV6>_`49;I`sr<Hh1p4_HZNjs;Vu9QkmMOtYaHCGI9tpwXhly*sGE?4IO%g?&Gl&6o!Gd&S_eiXBk>N7Wq%-!di3<*l)t5y(z6wrcU1Z3ledz}+V#*GU$Vzj=HGJB2#$t;ws@5G)Yny4`hg}WL~Bb}5(?Pc9t@$6R2Gb1QQ5ZGkd4zK8=a_}dnKM)jsc7|n3ul))-$=C!0JKbHc-espLAP*-<zB<?hWt|BEg|er!t@yKdZM_y>UA<CzEB5IB)tGuUV_IF~+ueIBwsmD|3?M<k1m|OfbK-;nn;E8L0DvGk>2^P<?d4)6OlqFY^{~I4_GtA^7Ql!NvV*Vw;c-2@%&j<ot(t-zitFy=EH(GrO1o@m3P?__8NYkRa^^tryUyQfYpcIUrq$}e!QYU%)2}yUcFPhg(ES4u9ykU&U~_jSYNO_dqFCG)l=Rpj5C}yry^mp^i26)kB#zZKZESjSyYpp@sDujiJHKA`yw0nh_v$*Uugw+L>S@odrkL8?eXXwX=hqs$uHEBnKhytOvBn+#YHRm@sdv5mk8Rfes$SRO>D95m9i=nGW-Wz<nBc(&TnDmN3xXqQr!e+Aw8^oRv`gz-OeV20EhMx;dkA|D^Al6TbXJZDf}ltw5@8?J8j6!#u4pe{Bw!c-*xoRCxmvO%?k$QXR%T3nbx&|4W1)I(^pY!{e=)}HyC-%eaeii1sHs8`QDk>f{cBq-cve(MBnpXAR3)t85c&B1UdI{*CG^Ov^|jWM-S41SDAo&0G^00HgEg0qI}fB^r-NR=o%kY0ud~_C-mX@CL%iu-sXb;3Piix^{@>3Q--~F`e@SjJ#n{g6J$ceekZZlVn^Mq%9_i9^{Mc`nBeaBMrb?Aj?T&b|Sl>t&(#4XQKv!*;I4leZ@hs;>Ga6?O=i0X#&u&Kk(my}yttb{T<fSjpbe#8S#<QEs>FRxt>Y2;Q=uPL^<NxjEI>s7~W?KAl9a{~j<5*6n*K*lk8GJQ1(|PueT6Fid?lDX$Kr4Y<?skBAhMegF(qsln&<30y?i)P?ijmFcE-KUG0ZB2_EH6n#Hk^50jjs16<!rp#d+}@??`Jo)_j-2Sq_@JT^EruO9A*QyF<=Gek>&iJH|_0Qb}XJXdSh{|7@j}1`160`*30!R?jj{Fe@aqomXy@ra{i0q&-AxiH*48$XEWaN*K6yg_Rdb$=d{K1TW5K8Hx{)Xt=0Nx?ILPT>%}&6c(dE4aqgNU4r#gPSj`c~nxpM$rZ#)sb#0}-Crhh#*AxG|nr2)reg-hd<?D85wyZClBK1zHvF0)g6dtd?d-e1&*4-;&(Y&@;WM|WNvuC|RWbu`h_)PF3wMw1S_7<Y;?Jiu!JN_btRJ_%(^BvnaQ;uqvi`=BkS<{0#T{<RDu2aLvO|9)XnXpS|>{dt?n5)nZZ8Q>nESCT4l|;iZIihF}DTOIJbZiktP92T1Q|a?Kx_OvN`HU8+Z4>jC4xAb@zFl-)(xtp?7q1|v^wQ~|RP=gahh1A_y)^Tne?#jfZ?@SinVG3#?y<8HSN3KkgTjNm)7u;o7A)=w6b76)fj|k01Pn+)AHT-haauoym3;z%0;c6PO+=LJm0=>aRO{|itUF!1UFof!FV&vs;qG;{wt60YjW6!J>MrL@b?!P3{|%HVtfaTeH6s!LAOMp<02mgKN5tV^JRXq<)Aj>lkz4^m=fR00sCVP*AG7%Wna@ihI}$)SoPkDCtGIEKR2ZhxQ158YGi~t8QloVa@B^gP*SB=ce7&6!wdn4we%<`Crc3_C!nzy&d+-aheTQp6HIL!aCwueq34~cQ;N&h1V4ZM=ZJ22<6jkbmmgA#N`HBc>uH(zhBgL#xB*{4PQI9_o)CE<ut=N=g?b2)l8M=nG{?hsLV}PlpQhrUWy(_Lgw)HE56LJT^a&JE?v7BmW#30-Y?az^*l%dVoQttMmkJ-`D_NhvoP5c0?2}o3OEAN7t@b37Mf+hyfW+1Jx!EiQAnR{Tz>aCg1?o2BO%={D4x%^>WX@pX<WQ0&u>E;kATb-Sl0s7UvkNdobzpKRJE>t?!m_8eB#m(UklHS$E4Glp`;!@BJQ`57v*jou9m4GCZ*?}|19(nsSRBUC~<4U=$aL4jH7EJX*1D;jQHY*DK$7S^56HhrgSyfCB7I;awW)C|8WiT#|-QXN<>KaRb$+^^>g8wL*x1vEPwK=ld(ixCuHSUnu{0k(2l|im8ohso)8<<H?3c3dkojRu=G_*(6ks?%~TbQ6%G5*8o%oS4Y2l)82A-%C&xy)q?%_j<=i=(WB4)#yJzYsC*Q}N6W(g6J0-9!rQR;F*YoDtiq!$m1n@CYVW{Q79Mqp`VCUw#R+shx%NtzD!Fkal^=qvh<d{9J@IjPuUR<I5aE9m5AgvCJw;j)k>-;j`pTnIFgXGU&8J8XheN#{pw+MJ<v+5#R`I@WJwBewva2H&=3tgO+aBkyw5Q^JektPdV;Sw!-lz`B9#o_VH0Z)r%sw3)*3s2}=?3{TR{VmHUW1A}$Lcz3UaI)KlS>8B_dB%u<{n07|SB_`nnDEmh5gyr*L3I@3T5LFp)F8j5FSjBNFy6E*N#X!3@+LCT^;G}==TWDtXc{nrOjb1n^m;o-*WDUJX{iPAjg=Y;$8X@XyfK7#dM)Zu!j7p+`M(Gi1fV~lkU_V7DL8Fe7h@b12wNtT2gHv`c-G)7EPstv@VugzEh2)nf8dP&Ckg^gf2(AV=3WMCuKo7dx(-c)h^PHw|9J_TAPI(d53h3M}k5E3*y33L@u-jepE{o3ZoD22#UY3>$5R&U*KM>H9d1rg_JK%ZsAG%r=x5zf$i2i&5e)4ls%H1y>-)3jjCxae>r3{LlR*pvJ}L&MxTvg_wX1hNXqX}7hYhC-d=MWat9;j#0pbxcIP<2nL^0L*Zylf<7<zpZJ-hGG*p4A1-2@OCKk`beQRg^)XKJPl(7<E$7~82Qc;`3CD4r4K3^jnbyike1n;1oBO}6DF|UF*KwODqx-O-8l?R>3tj|w7;I^zkR)ud#ODLy1yTij&V|+U$5M;6D)_)OTr_$ppIFs<Y{dLNx#vFVKT7YX4dH0AgXv2<Xz`<z&sR&#cUail^B^mDmd}!%`I6FzUZxQnxSsu)&x#zO94GNv?rke<amAgrBR0(5&$Cj#N))*?m=3@i;r&c>tj8-w3{CWDZ_Ds5A2E2kJ$E%H(cEwC{ywl^0P@`l_iSZn7Bdk#-Mz;Xpq^qerA)ICqs|gwqdSS55J_@M89`aNCJw`YlL|yQT80^g*zIc&@Y5!H6F%YUmtjTm=WkEHJ2gPbz+95*!DG5<%*zX%WeoWhWSbkjKZT0T0+g%;rA)RjDDfMChgR0q48;}myW+U<FkMrMpL79I|khk0C{zqqu`01j)a{g_YyG5jj<y45qac^+)WXd>w0^Jdi$)LeDaEijJ(wUfT9BczX;|-hhX_IRa&<@x`$Kh_7uYQP9((SW~P1xIqh+uIH&ho!Dx5<_w`KKA}yO36^LA9XpA1bK*CwV3I@(0ezbgVPX8pNFKK~ZaAeGEF2b-?L(~%CN`^HAYr!O7iy1x$Ofb@HWjqR%aIg?3N<NW<dtVZ2VV#BxPo(_(<aem^31{aj6#yC<*f>7nZN!&BYIaS1^Bx&fAIS+WDd+@8c(dB(+n*FZ2geNCmuFe$q7un=ndHWEU1+vfQ?lBLwUts8Bbi18Zqx)n|GXmi3>f^EsvG@Dqp}#(q`G4370V?%N@<qI?|`Mrm)C+N7`cYcXE-w3w?*i@D0ZGZCq}tqDd|!fzlbYDka0>uHr}DeH~HwlU~GJMmXMa`PlgFY=x^A6b^D?y-mO`EycBVw9;vA1scg`wvU~4|b{&@POl3$rX6(S0acQ5?>ht61Q~>ER;t_^kw3+TSxON3Ll>`sFViXdHN6vJbSz(;6O0?J00I-J>tw7(WxX-limM(aK!W{Ca&h#tl*I^jZP=E|fzZH2h3VENYkAa+n9Ev2br_?dXTh=ldxBiAd*E2oCWsk}5AY_%Fet0R(VR$WL_mq+Li6jNvJ1?8z^42)RB|ndvGp)j~$b`+vWx5gAk|99|Zw%|O8R*x1fY|^PmbF!xJ-IXVVyULFMvP<J9wNkLjY##kE$|^=2qCGXuv~I$kv5ab^n0Anq|}7Z+gPFmRi4+{jz5;zKfuYU>9@Wp2#JB)FXS_2r%#`)%NmH)FjOuT{mOWVklA<a=)CBu_|$$_=(=Ucje65LRL*D!Oa2rhWl6x-nDcI!$34~)fO$Nq);LCKWLXoOr3Bl5cM*XYsCf9N1fD=7(k^N-Q*pW~z4iupJZq3rMW}m+@}R=5CJzy;CUXC9YpaM5dRA{?i9j>qSrLicB%axaDJisQ4P+pN{knz-(cY5QNDhXAsIGnZr+_9w(dI+&JS3V%3)+)w1y;LhV_7byBt})O$|b4-os{LENo=mOk(%*TTy#fy1o0Ie%5phMw}UM2c>)POFyB>N9-yM7-gR;wbU>6y`PW!R^0vA+*t0Hw@VZX$gqCoy{&HekLtLxtBjkYYB{&n`NHpt*l-S#=LJP=+#oZ`?26iyTjd?E)xB&bED(ooqyo3`IAAydO$~usod^)f2Nfiuy=v6q`yzWSS!R@K6=F&WpJ#N=&$?X^sy?1!tY6hH?A86Ykp%P$sA`x3{X%O~$!*ag=#`bj;YeSDlgAPuWs1Vwg3aBCJHfmHx?ATHU54??eB`(m}iJx-h5)<aqm7V+tIm1D>0p{8x`_j-Ex{(mbwVIu;;J#sTp}>Cz+8^k@z#EWyYtJs@t@cj@4WX0T|ISknEdMYIWyJ%=5j2zrh-R07tpOlqi7K52)*4c@Y_64~7KJ&GruPFx9o$iDK#@Ic=Ch89SMq@HhX1m%*I-mCnT1A1*B}^^pw7W^C$czzpvCd^dyZ|&nNI}DsMSCq{BAu$90`E#KMd5^$}skgnNm|Hy>Ye_N6wf9GcW&H2@F4d_V}Z*U%3!5T45nQpE2>7R(by?Swc7ZohbS~_Ri{!X<Ri68;{rwq}OUqAl=I+L0DSJQr7#L%?Lw7M;I%cV;bN>kn&b58`v#pSQ5~mfeaEp7@WT;wIfZ+HLUGO#xFb%Wg%GpldW<kh7n#JbX~V%YhrHxjVt2aDpvqcn-cl{@J$VOHNqDy4$Hro>&Yw|{FZYqV0Q5=q$=`tL&>o`^A5qApoK(XDgWi@wYq9f9)^X~LV?H3twKOpbA=(GSjH`mzIrSHAhffT2+`0w71-{xzerYE!3|};B7VUBV=LI#cEWU!qsQnG3NZYsG~y?kIhR(=E*1YoWpH1ZCm<7~WY8j~8U&%B9nCi!CG1vcQR@afH-Yqb1nFvE!HNjLYSf)a5^~$eASs(nKw745!m>8PCjSuTtWe$%QErX~9_ao#5E21YPpnTg;0I}7lj3;<M500n0O$(mj<b14{R5@w)0R+hH`KS@$9tcB!E{TkMl4nWa~mZ_(L*R!hk9vOA2h;An*=OpI^S>{5f*>+D4W-$KK2fkJ)_x2ZUSo4Sd=AF;Ms2)NB6(#6cy3zD0~R1UFFoH67=Cbj7h}zYcPQ#S4)%82L}p}V(4qWYhBA|#p@@!sqhP)L<LDD9*=q++@;OoOE?h}5>8Z(>Rw+gFXxppQL9zZl}4Q9UFnwRNxpsch5x<^1ksq4J-@?YCPK|Nu=-(!j&?~pw!|CZnQxPKvmMJXDIFUYZgXH87tPOk<Rc*cWsC+@)*1sU8C1AZK)<Wl0`r9=_sWh@H&GuI*{qA)DXUVRZHGM<dmT!!S9p9>h=3(QrZ#~cF>nV8nOGcB^MF<@-f|Pg;GU<sJ*#5?)@4tzNwx6cp%e4?p&lfC&rm>vR5T{&?b-wnhxXCdg+dnSD&|Kx8^uLTVsh`2Xc8Aobg>&PrBC(n&FX4nRmG>T>CV@jaG~IpNccu%pCI=BQ`AGo+m)ZbP8oQ!Fkc{8^ZKp}A@@@GQz%)NQ8yel&ISTJ3P-6wdFaaTv-{?+w*=EB`X5zhQbHU@-C9Eve29d!;~)xV%I*NWAWawd9-<()fU364%v$=%DEb#{Z>ppH|JgI#1oW?FFgkzJB2=>CEt*cI{|}ryBud9><Jfuy>2q{4Oas0e4g1F5&>f+h7I!n^p-CQ(hb2AX<%+b<=1FWfAO}tU%#8y-&6Sl++mmb8Ic71TtGWn<(-dL9S(C{iLR!1I`o`pZ;GvT~CD8M0a<)b1M7~>xprWLMzLE0niwR;g8g095aF*D^QwyzSAzLtDz~nKXn^hBNA0xTxw>KS+c?{Sdi6NJBFauV{+h1eAO9H1$;ow3d4&kORnzv!3Hes8tr2Vn{Ei%!Ktn_5nP@*~5iFEpuJ{S@!5uY5bEa6OdANwuy3M78sJ8T02?7N(W|3uYUY?0@aE5)q9%7rL~i_BAR7~(zlEQk&$+}WTHm2t3&B)P6_BC8`uRR*jL2rt7^3w|;w1+Hu6#CQvony`p?=WfFcu%_;>10bX#U4&-Eg1OxQNRE|3LeHc`Il#<is+BF!JI%oDgGW`Ca|Np36RHdBvy1nGXSw);Mim1r7jHurpW-r5X2YM1C=rQS1_^hJCb)^-im6u#JQy<)_*eK$wQO#lfr=iDaB~($Cq|+<Bjyd+G!gTdy(hT#t;Afo@c1GiDjfaFF=fI3LnY*^_s6X5$4a{P6;Lny5wWtuB@P%<B5CSd9#wtPMEzXP*kL46M^2NiP~$if1tbv^mB~Tub;$|Woz}R%vO!0Ex=g^fpcVd}Thz32+`zxP?{OtnflFQsC(^Dhl8;4Z1HN%;lAlebzv7Gvz8*y`4SzjHwr9kVnKR?}D@PB|4FiDAm*CS4Jqe1>aqr8N0?RyF6{}&1Oa`MAAO~ji*|{(aB58TRt#z;ew|o;ov+8jZy^6RV9MXc4AI@bRuA#*^25?w-uynnzw^YHxg~e!)xAp6;&aKp4K_ZiO$VyE^J}B}!&0%oFwB$g|?mLJ<WFYmK)0+%jrMPhNQ^z?zalgK-)QNO6MC9(MdiGH08kz`CohvUQM3Of~0Il^8X3N8HO)B-dr5qBf`rILMw5oYz?2WerZT-b*b7h|9vEgM5=kWi(AKJzv*IBg9h^1YD-uTUYlnE|k3dO-=!jrzGHJo~nNII31i-a5l!I;f)3z&F6W8<I>sFc?@m{B5Lh{*omuV#>2;Vg7mWZYDX71aEr*Aq$p*wpU&ATwrdvRSBdEij%I?I8g`<lQ)x3;MR8O)uaFBDAS(LE|wgdvx$+<#}UrBy88cku{UMX(JdpZK`dKQ@~m&Y_L64ID}9-Cm|9c_=S$hj*jr(Yr=QenW=5!pb9ypmS_<mXWf&>0ZMr~UIx_e)FlC#f`40_)+|b4LDT(KiWsKZBh86X&?^fOA!U4Vz_jzEEi1a7lB8t!09FZBZ?&c;0z<O`5{beF{AmlEf!uPCfep4hfNf!9`12^($jKgkzjLM|N#~F_05Qt29ao#{shQX`CVx;X;_N8{fzUw{No(NR+8Xd_|Bd2mX{-tB^fncBh-w^eHT|}%O|4qiNvhI&jv~wcO=jvmjRytKT0&j+v3%6G$k_u-X-u00{5@xu4As!rhtKgZ6EE!CBWpf8I`NIxzrJh?;x(oOmS&SUUHWq$MMZ(ojHO`0+@B)fz$upq#7C$GupdGH?)%o*HKj<Stev%AW5cvJiByUC69btt!0DWwZsN&d*i#P0h$m$L_q7?{8o=qW`pp}RJzb6gf7%*@tq##vOhe&*8~M5@2i!>ckhI4k8bbk*u>)*BMLMf|rGQ?8`}-FWTgBtb4Pakjb%c{Q9RLTb#VbDjV#A3Z%N+P`Q4h*8ah`+&J-X?U;V1dTdR><yGJblQkweiGwNG0pNe6cPPAy|c<5#9D%Oh1$$Lum*Avh}a?d{Ty^eDf+9hsj+@VKZhI?F5sj5gIKKyJ`y%fq9Ru_l)>|LhPuQ=#z+6>H_{k_7>+{YN%~I(74;j2ohOOO$If&q76-N=hhU+xVKKw0At#XH_L7TtYfb+?`BxHrEz#O@I%2#S8cU&Ykd}^BVIvMKblZ*kaQ!tC=JGM$X58<1yN;s}YM{`64!om1h(Mb~Ef0*_@npVUvA}(XS_+Umn-Y^Bfn<079n9H?+SCN;}G!SR6=sfi)%*_L@|{WK>8Z2T<IMJy1+3t@$sQ!Ikq2DXYHN5`6VS&15z~y<s_Nf?QgOI0`A>c%xqCh>zb={L!_=zK?mF>>U(ohFy?J*X05XEM1Y%9m}{X6Zt8pRO)UjdxAp;f2*AIu%h1=qjvS_{EbJ~;il{=1cQomDGQ>ze5ryut^_PCKjhzsq1;o$5N5^$ZwolFC{>^#bF*Xn*<f%pQW@3_nFnMWTB}+p-(~xuagqkjA9p-6NPSUV{W7P7B;p!Nr;mR8O_t{->|8y#4i@gmOOC{xqCMt%^=2iSLQ&yuRK8<KOK?Gne`)E_uwV!~V6h&<aRp2PVV$H~5LKOsIEGkNu?vNbqPfnGv2Fp}Qz2X}g};sZ=>JIN9?N(Ob8=D(y206dijr=_o1Xa+V@~vkQMpdXv|DiVzeOP<mA{q7s6B8MYc^OM8v)AKmQVXG;!-Z!?)gHxb1PNRlK>AVmsp1?{fHhKY+2olfR<+X<1F1sOpcutYXn5+438QCy`88&DSw{SNB)b!BD0l%e6QJGj<CpYZANRc3Vu3}X7Q<LXR5@0Q}XLm-4!_05dFsXm&xkn5!Ix>BJ|GRzk4>k8UC9g9F!C{K7Qte9;`zO(;YzHIg14?0^GSL5!Vh&5hni8jto_ipuv%OR9rA4Q<ynqEhRUUFSbmkZ+u@TM<>x|%q<ZMn*WMRKp3Fw)0u~q!L+3_MHD2Cb)PN*ASp1KTD12OBG!N;A2`meUle!@@$}A&HG2>-2?|Ld;0Rpzw6;MmxBn4TLg<Y7k@r@X$!ENMrH$jH-|)aldM#<+OoKSti5+I*b8Yfq4`(ysYEZO6Yi0}gX%HW8b|-o)Deu+(f^H9c;$u}TY_wsSy-=dQin>dhN1oWB^*pfF1A6f_y(0w8H8zIcVc?zanob7|9Op0X#85rc;9909r9s-R!e~X>PD_1e<M2kQ-Y9<;x#Qr_O)aM{0x79NZ2HD9EJfK7!F?#2I&c<GUI^1(ceH~I(iIyqOk>O=h#Sz<-PE{13;LIdn!`;A&y2B&&G@64C~W?_KkBFLxP8jyyoAaa=?%cK#kB62fFffoVZUXr<TpQll?=7(sYw9dHw-N$-~gOaM)lG?1>8r!AHJ|hOLTuqSPpOpZka)X=TmD>-3yLOts}=T_kgI%KWb^0t>Md>d{Bsi6^b(go|!;XuN-G#5O>E}Fpz)2Q*z5x?~;Va$q|e>*TEfhbKT;i9Bgt5#77~Zn<avw#*XUZb=9;vNvAy-0-b$t5Yg6uaLfHl;T%VEUzJ`!>w|WTKo>()=6)~(kpXJDAMqE6seWkQJZO|8%cya*OX-Jf02*yJ=pj>wB;BorS=e>J10(qYp<0|{MUDyv#j7ra%}%B67TsWCLydVxg5AI}Oc6nn(kHrF3gKFhI<xnN9QBqd?Rtrb!H60zA&fvDin+2$5MQ}?7g#-wD&T{kejjQH!h9B@imf1gBPJS~S>)rbBOwZ!;oWi%bW;O>+p)<?Q<{$<N$f;njievsoAuOX-aRyOf9Qq2tWd?S=c)J-vGoCHN~F+JfC=|=ydw2Hh_qoHu>IK322`+jBwU4!Z=^MI1cg}a$0#CT)E#zAB{(2znNCGQlahj?Y=3{$^@s7WEZ1R8d`-90zjSd{+}gs9SI-doGTBuG=0~j(aPc6ehLdz6>ZeaI#a4=SfJYVUiXS{9so~OBKLZCe_D=|~X_u%>{r!%Z{aRlu(oOsvR`hCXHhG3|cPwV`36F1khTj_3JV2Io-x6$YQ%d!sq@ZVl6pNUVP-Xl+epva0hPCxdY2;4)&w9ICe}@&*)7)PVZ9l$$>Z$J7bKSj!jZ`LPRNW)|mAD7u@U;^fbN`SKIC*L#FZXT5G~KI+hBfhcH2U*jN8gx<t#$iSq|}S`o2+ke>Xl^e;hWE9jv%-*tK33*RA6EQ*E&$hr;sQSQGm>Z!TZR;vS<*%bWM0|66pvIEkU4AxR&)B1FnGcYkkf$_Ac*LikTAV%v8RVxKA#bf#nb|S_ZFyR&TdHC=?C&Mtrg#MVjoxb?xSnx#`#&C1;!CyBA_H@dL1dOW>;&`0?wf@x(Ax5`*lDWD^``!G(q;EZg|3MGI>RhnpvoSh>e}Fq0w}t1b1mT0GC)ADqiS^ET{I%Z0IR#1<l~7@0bARZ!&(F<{l`$Zv+oJWI3+CH+<-lN!g1224Y)bV*}0A=toP<<Kr+4&<@AljT8%iBafSN6_Y8Ks@X+i?TXi7OgsUADT2xYS&g+Pc+xxX~U6c;_SMn<q=ws&u5PAj^>rf{@E)D{=ruwR$IKw5fGL%ssQ>CY-Nd6fN*UI?p8+c;LGq!U{~bPZ6puJwSzTBwL}fVlk>bjuY4`CG;)?50hU~WoGlxGAH;OLS&k)!&kSnGrf_jKTvNOE&L|N4UBMsCcCUI8U+|kEXEQ^<9hifKj<G&}5<^yB#5t0$lxc6W*xW`H$dQe&)UH@9_l*`ZWEKCOu{yln3ffa2H)2W)MCr$|1s-t;^pSnQ%3hUP8+O-v6meaaPqOK#hV|#k00#Rbd-5V;pu}drZHRV~C3$p@VWrUALiWAOYe{l|Ud5#3fp(gL;5aR3>ONL?y{NA2tOm(Ny#%>XiE#VqRr!hXdFug2ae7YIpz)(yRQfIVDYCk4PJq8YG3Twy<bIv~A5JUsfFS5>_ee+5V_EM+_}EXT&iir6F9>SvS}BUiRg;>el^G&hrKEuXJP2_wzJ!#+s84%x8q)agNCyep#f6H1CX#N}3p5vVM})O_qSXL9*c0NIV#Xd+Ogl;-IZda4Ds?k@eEllnYpi+-M>JF~goWZ>Gqdx$y@=oY2=g6K>ueo_D~qBAL-y*W6VU+(dsqY&gQ>TGm(8GZc(KH}mj7Xpn8KrM^`-~VwVZ${6i3f2NWh{(4>+a5_Zic+1tZWl{TM^{j*{vO#EilZ+pa<e>Rx-KoqR`M_aiM-N)`0>%{A4l_+S9;5VwX?v1;A^QfzZ<VXl#DawhIiylg={goE)l44Mbi<HVFmc*-PwWotY>mJG(xfY_dp!KEDKF}&iE#s2^kH0hc244H4G;VP?fGeICBeoiugqks@7w|mKv{#n820{{EI$p6gXgDZoODzotBJ$i6ZpVZQLg{w!TH;=amCypU9tS;$^%ZDFpL1e$RZgy(uFLoz*cDTHH?Iy(8eVAcAa#Uvb1(<zm-kt7Fcl)`Pstc-{h}6WpHSj@WR-#F$sfy6wNBFN)r|<SdSMZL^#Y#hfq_g-U=Q(s*Wftg}Gd|8$5oQgF>q08#MSQpF1nr%(PnbD<g(Mhl!a+S3DLSS(4%)Zn8}8BjbNPmk6-CuPhb`sv@~vJc^&U&98__Uju7APC2z?43Y)3PtwloHAd&=va(X-^8o$JP92&c{hWuriHh>UAhjYMS@E}%(%zx8c&z*!v8oG*ZMAjI`(7TG{y{D)j=G;Do1*UK~~Cc5(183aX5gE>Rulab^B@_oQh9@7N(mVLuU$P1xg`#u_5>3hBjETW^HOattrn?={D(UCBC4s{8=q#T7D%JN*nQ^`{T)~26e+Vw=cFRjC1Oy130Dw~%Dt7j3_09Ko7`In>!U^AgXxEmomsDE$B_FL)P!N|TBy#RV?sarKf_*O%l*?toCp!@nKu{ywD_&<nUfIpBwVG2kOopHz+bPY`lBP|K8O`L~Rc5IRKK;iRf+&hb@p?QV>Qsn;s)bAh^l1rD)tUM)&ev|4{=jni(SLe{eaJrl<(d)iMVo=Wl++Pnvvzl+f7~L>)0_G6g%!zo$1&%ySX%^m4eNWo&7;=N}Hj)n}=K<NMkx@^{(f}+4TxH#{oB}itZpQzbn3{!Oj<X_{ZK=+%dZ(4%V@^|N@BnN)LxR{P<QS?b&V6`fCkeW^1NMDhRZ}rM9-in+@nmAwMd`;}L;`1hkWQw=Y>J{-rp%K=#%Z5!ntJsIN~Wn^2=raf8O8Q6eJ8SHMO3fZO*%H#Q><6(AP0mXZ?VWpk;G(mFT*hOO6!MM8Xvnzn#2zWPgF=?E>10n3GOL}?6L1dH*7mwH|(N==SvN}cP$98!QP`UJr_$B4ZVn^AA{Sy(fafQ{+@V@ng|vwK+Z{O$pKUM$j!g84d6fGv8`=o{nY#Nl^V@dG%P--_0#G$?kR41_OzhMWM)$^>Raj~JzSXG^dD5YD0B%ezgkTO@QPO+vAsy10?27{Vjl^5>eI<MMrRqfEuWTesUr1q+gt9w5MBQHK8Tb3V7G?BwfZ1@<@v!$hjgcM8nQ^+25#?z=~$&${|DnIf^hXb52Bp8A$QUuY|*TE;#2J);by3e7F`xhdF>57QHgUV^qVb8P&m)yDVk+$&SBkT7_$=fZhz9s?BuX3bXeX7-&%{XZAs7h(ju@lK^?n+Lc_F0Xucz$e999OyD!l>CzH0PHI?(x=(HjQGuw~Paf)u&W|gu$-Jp+PHrK0P#^$$~d^fZQ&=cnX&X~4B4!P>XR%Ni*W=QYETn6*Xh`DJn1j8<#6dGxVAI`-C%G+jCKjNPz%XK+^p3PSgSj{d>m1e?(QjTy~*J9}HKR7)%&nS!!B2OROZqt2iyI854aOHRvTpjaCM*|;~{kXlxo?o=_?m3$_%1E1D*NO|+#==GCNV=(lflbKP23=~xQpcz_)KZ(5MF+7UFzh$`#KXfKe6mK(rBVH+^cf^YdOh}Be*daP?84Zn4h$PjU33(#r`XzgU8IhJk%|eP-@vq#i`1ENe$cjie*!bnJ8q(?sz&{!8MME0@N?K~vFcpG86DY!g#%2usMXrrPyg#w&Q@gAgi{oNbaEi}pr`{lj8rKZ4da3cWX?ev0S7aMX4*g3WUNZNN<+73)keQtjupDTK+$EsGDkX?dP-<%(ed6G`W_k+-*NpB8{Cd6#Gi$TxiRwfz_>O_33PEDfWkFQv?RAO&r%vgqk3nx<@J|_HhdlTCXCA<;~tb&E6ye;SZ{L|$qtuoEBa*L)7CC6xC!{sdwQD`j`cKapD2CI>Hu`H&Lcb7jzkH{49R2El&O7bU@TI6=$%Vh*c5e*Ft*U=F@#mdaK?^}Q(Yy^o6%^GY2Xjc;t4hapLuy{$MK6kWXNFh0f~2}3WxDf?a0(>dq{IHU^8sA^;XFVLO}|JGV}{xkcx5`N?(xOUL<*Mnc=IBA-;__QTDrtFLdSNx$?XazVLl~>%fn&_h+t_qRdy(Zn0eky+8AHoLl4!%@_4iIfPxGnYo&sUWlJkHBDQXhnKak_ma<y0$Mh!(%5leWRgz%XXAbgDD!D-0yEf`vp~AeP_mM2%t{Ndyc~~C%+v7oev%+rHXZP)G!+7z)cRYoBD;zLTsM<Vk)r%;<z#|B>RdTk8&FQ9-3qt4<PY+mKnlC0b~e(7s-B3d*^ugJGDHAsjzPV$6YrP-dPBdZ?w^8Cqtu1KCB)6mwgB2dcgy>TG_W-C*Bd^^mVrDpmt-Laqgnrd%T8(tTSN9~4H?&wB)0piRfDc05gH$NdZWjX>Zf!NaBp$)+|(7LY>J(?1evv|VphU$ZG_WE<Ss-ZU6ZRj&<_$s^1OBU?}wsl@?9bCvgyBai&zko?Q_ci_Ey1nGe#|qQ>OU!{=;foZUy7D{I}v1OP0tS3eyI8NkT^XYQLb1JWsV3XM??B><XHT`xXfq9iS$&h9Q1jiV=-vem5eCi9u~i_`9BR;S^&3(Yc=9;ldN|_$@Vyb$zgZs4oUdR%;J-PST#??%;h-En$&QS}l{PEn8j;iq#lb#{#8y1P}g&zx#S1O8m?3b&sLwsATFou&8|kVtc>}kF(|0Z(w-3tWa(Z9h17CMohy4^lj;*MP4c>M@DcHYI1vK?JXr5rqL}-xjA<7#Sc$I4tKN8W}XyjE_efx8Ng(X&{?FRCOV319fdaA2WZ^F>VQFNbPh@i-Uof?eOEh?bZ*{gzeT$sRb$CZwRDVF!W8GBx}rtdgRGLlH?l(XWjv{34XrFMtqhtuPS?Tn&lN1R@Jv0xAlR`Uh;(p+dn^Nz-JV#&dQP%7_Td0I&UqAQhfPdXdf+ob`W;4Max(p%?u&qeU1bhhQdyIh<&^D}*1>cj=ILJQs!+<_$>>)IRf8=14gwe|DZ6a6FcPvFO%Uu!yiJJ76MR)J$r2jry|wx>p)N4*a!@eSVWYn%{=A=2>kjm7)a1Ayg5W+z6$Z5MjkJ88|JTfYDeE{NBqV9AvLL4kNeR2x@1Co#YY(L=NcHWk&_75uQ5aOb0*iKy78^2PhQpX5SC&kG+0P*{X7WmNRwmo5!nJS*bOl}eE9^`1op1)Hz3FdaZkB!oGDa&e>57N7k{2T{donAO-at0)Dh#hDSQz*K{=THx*|Ah_tjN%k%;aHY=1p@C-=W~oiWbt8B8gICf^NtZTFFy|CP7<p)U4R<yM{S9n`CC@Q1BC4nDXW-?7u@*8=@fE@1IqhbSHTT{|O%jvxu5^TBSY^YF>NfSf?{sA1b<E;^_}|1A~P9?u6w*b%p)?q1(5Fg-v~V-mpa<vkn_HDe=V)8h;2%#YyR!>{)Jp)HRzaGvAF21I9i8oxW+<7+B=q?Afx<j@o$tfO~MQmC3cbG|#zFY@3X6x?=mhmBwM3PFy@^#0L>F5}#v20;19?cjfE3`)jl##?9I-$;b%8OUq6MOYn2(2D_E+fZ11oN~Y^k9;(1>|DZS<y7|B2g04SbUr>nb&wFd%E~R*bXbxuA#fNOWYwLO!I3RvIUR6SmlJ0Vc$`xePtkctJ>AROA(Z%5eaynATgJ^AMx>5iu&QPpp-dWqmN+)!YWBB;dBBQ~bDF(`}^}&fqd6FAUP8}XK%IaQ(>SvdFd$-!S%uS!g-=nya3*uNV^43_ywb$kuN7ilZafxc9h_xqd>(AP{3Z)=fXFadyhxjLY5cV%6Q>g1AL@m>SVE$at>|8I7NrLPn$QnIsE#k*T2hg%(fUpV3D<w4MO)v`q;TY^k8};AjL<poD0tYh=e+>qD*Jr4l;<5<r*F6rF;Ca+}a7?HDGw@6#uYj-|<!Ok#A6HA-SQHA+P>d4zG*LS?zF+vxYWq}9&W8BCb?I^6G{}v58of><e<VXI8R;T?!VaUZpleOSfyym8xteK4*CA$OMeMw_mJj^hf#&A#qV_=oDErbP<pL9jmKqQfr{n~nL2}_dubFSopvN{<Ht&3l@)j5GTRh3Qca@TArs*<>o&d;v1$=bE*U;E7`zTfXZifO7VUl#dPUWiRCm0Zd@=pO&6AXOFf(KR8b?ut{5SCYg7Qk_wj1x)b^J#rbf&hNV3O{ZAsWN{=m3Xv98|xw}^JlclKeNUZA{{VZldP$LaZ4u&uzedBX#h~<LSPL&FN?;eVRL)R4u4qETOPZVd+e1>A{O^M2`pbQi@xtvCywt>`Vmi%ws~MR;%w##6V$-%>V}aj3&82FwkOy?17UIYLCB4_(qX3%=@dhx){VgT?^2boZXQ=x#>L4w<gQDtu_c0@>L#eo2=N)Vl=5q~HMQ(O9wY+-IsA__O8QJ$WNSdBdSyF+!$5D1LK=6zF|DKqYr9F8uqzvgAA<O;33WkGXP2_wg2O?aEtA}Q(C`9?^j+CytqR45^1~()hM4df0nykw%y+72kUU9?4%Qoyk}Zr-{D(LA8ROLP!rrfZt{m%=nGj-k`$YsU)CuJPqZU6-hJo~cvQ-i;1wW@8HOX$r+7wx8S7LdG>c$Wx_9rh_E;H}>xiyi)@*2XDfmuD6$;%vE<N8uW0%3mze@e2>6f^%(rfbltYbb?X`_xVYxP{f-@3%>LXYz*}a+&P@jbEWV%OL_4YNrrL6_~{T@C^Ia1eo`RvZkbnPIAXkz=-pnH+n_T@mkXdiXl{Lbs)mcNrWyXKykS%*j|kNXtcncs*o+IFx>{>Zz0P3$gZ9E4WNw@q0;VNV<eLRHdng$w(-Pm#_)hm(>Jw=^2Sc7Tvr}22OEEgZt}jED{^?%UuhI9jWl17i#ZZ|VsAkWu6(B0$jFNt-x$~T4jWxRth}&_G_Vyr4`F9W<+vNKT;&|cH%K7{cy?$iGF#{l!O52bQXp&}2-S;!Nr;Uyh|4>r1$#KGhrK5tI}g~0U~coXDJ0lZ?$N%+X&1$>41=XY?yvH^)LlU|ApHYOLI3YIb~a@HhBo~7xZH0!M522e-z+D!6#Ce5^{dXZBD89;WHew1DB@klo5r4&Xjs8|8zE5(nFEzS58>(2m#qe_$a%A7&S!b8;V`^1&@~so=$FkB*onfM9d!N0I$7Ttu)_i`T@m$lym*<=FwkeU39bPQNdWAdRay)vr0Iu{eUw{JeSoAL)pmEBxuFuxFB5vFqu(Mg4CVrTPpc$XFsr-NvPTxDyt+XS(?6w9ATc4pHcNdf@SFz_Au4_kxFwSnl!oM$d=^B{rtnk~Xi~`OXIV!l7KK(Z9hFDyuUG+1<QfNSEsr+H#K;bg7M=(j!yM@3?V<72>NBfMOPsO!;>>Bib$RAifc|_XN1c2)dhz5%C9F_u%kcF0bQ*glvi5+|=Gne(W60e%{9U;5uX@x&UlE-k07U(|SQ%|oN@XOl-NYR!G<yQykl>FDTrW4m`i&0BGR8L6p?JsqbaV*RZ(Rb1#>a81ZRyIt;55nI9bLj0to3JeC|DTdv0$ky6D&RogBq>%5#i%bs?vxn(M+4=AnWdrkix4W3TM~gU^sux7Yu7o=VMlWRAwdd`<tDwr?1S(DL@_D1qH#-&@L5nu!se#SzrMS!j$dfJSskwxw~{u?g;hDO>ErLL*E{n{gIzyemx|hE{bneDu2xTse?$EjPOw&=FGS4Q^Y0<I18vJLW3qzHU&bV)G8mly!IyA*yg1_>8~mSqULC-y+_srhO_dKN!jp8U=7RzdVHbVn|y_I1}Y2?5}JL!i!}0B``dr)XeqD3r~kT#y$tffYIdGRA@G`_62Pt3*Nf4FQPTDxD=rQJuR6@Xvp8|-JTxqOjbsxk>fszSg&g#cgk0PY?^$8&7#1H{N44Xz{wnEZ*3Po%lFdE{?Vk-sZ}xI_B#~9tByzEQ;u!#mTK#!8MF3vOtcu(7uOmtI_!ysC6e2K5M1Fv;v-%lA_U22Cz^ja`)sG<rHg}wGpkK?J9t%PM!RYny6%S`IUEZfkOf441-G$D%?JEde7O6wytWh?I7Tvj_(<~*R4j=s=OX={<L3*M3C@KK{hc;h}sG&kL%I^kCT>{XID%Ipk8sLSr0FP$`A?=r6F|5QMBS=V#dLZ^VO7#wKuRg}F7|4|jeVW{WZaXcs<+4=8B=&aI-2Pvz3IS8A>KhgXL*lF|D1|cT`aKfp2XUIV0FlZy&nBbLA?P4Im$$k48F(gcDGTB3-Gy{_-nct%D4ena?1%{`Z?9PGd}A_ZO#%bt!vJ9OK-335RM;7Ym<;kG@;<@eDc+f<y#604foB&zF_%6#D<)xJdZU(R!qlDL7jKXi@i}FR3=d%|s5tuADNY6pW9EabJR9cDY#jwMXwc|Nj`KIbFjoQZG@abiqS8#LAu3yi2+N1#NW1zjp~?nTXLg{R3dxi;a>+1)nh(5a-V^OjidhHTPEzFfmGUi5-|ijJQG&=6n_<37uJ@Tc(r`4kXBu9~fI_qI(`8reiPysy@(6d|xA1T?%JO%G9zLK^{FO!(Gs3H3yo}23#fV)2Eny`bS4PD_<?PNB;ydgiKr}7p6C5KlAXj_bExiagInZB6Ot3AR>pII1Vm*T#*2OXpwe>GX$j@>6u{8wE{zl7YZCt)WU|BYj{V8Z$-%ex<ioxT(aiB_WwL`I++|MLaudstmp;4@2ezNYYjwo~$x3K(*xJ5Hl_ZdY2ni-T1)TG0tjcW);cnill7Z9zT_EzMF1*SwwkkMzJcEn2GD)N-+`CgRfOO5u4qy{@y_nJ-}hFf(JWZ7Mp080i_haDn3HagPtKe+<zmPL7u9Q_EI3FFw$$g@aNv_}bF=`PbEy+YZ|!GZ>9C?pdl>^6jHC79w#sVlnKpmlj(CHlTyQAqr8xV4>&a865Ha~jFd^dvoPgmZ=P6c{LfE&P#y{r7UPFB=p?(ziqv5zx1X!{g<cfnNf}Dfuu3@>1$mz#>A*trjCeubK((!#J^oH;cxY8c)2mzDkBKLWH^j4!~`ZTOG#w)<5qbDtzud5tr;JpwcX6Bawe2x~)pVkoq7Cw^I*W?2g*vg4!>LSJKPZieTN-;SWD<Lt4|fWd{=H0=SEH_XsNst9}yxh)AHIA4=mRjlJfxl!@)Re%N*?NTy_8TJFG$Mdi+o^&;Y8>9%OzX~@I9!E!+qgs+lPJ{1^(NQjNm3lJZ%yR@H%ll1ADm)>;l01F7_^iWCE54B1-k@R_iPCXDpP{f*rfP7|D2<T=@v_t@wC&PJ2mvy;`l$b^kRPOjGW#K}LB=f5NM*z;i;M|P0WgmKRQ%#*;qa+uoBt0vjB$+A8m>ZcaDD){w+jij`Z)r%<N4eO-7p3ux`YJ~`xi^CDk?5ymk?aD5S^+wI&=o!~ZJQ3jAg$9hqz%}SjN4h%U~EiiT8PlB!=m5*uZrudCm0S+mSbw8obNWHOfsdEQYI@m8*$?z)xuaE<2wN_0c-)e6gts7!6urt$26o=7>P#nS~{8aq7<e|-G#P`oG#R=S1yW&5r;@cM1#^STW)cD)oDW32_DSXKfhHkms?F$R*UMJex70xjO5q!S-%_8C>X^m=&`ltS_)rsm9;VZYGBQS7)6)<1_`4!PBf7O6YXW!C;IXiop{QnDU$V>o1Q*;Z%@+%<k;f&wM$Wpsw?K6RuoTg{)h!4m<1&Em&>11D8&RWaA)zS+OPVBho5O9%hiy4MyUC!+}WC^q}ZuU3X3wM($DaPp%EAoT}YxW$|6k{v%YM_y}#v$+ZBO2L6GM6|2BkuW_o<{X!!JMrsJpj=F96!Wn1qHmS<mKyHu-eKP%-KQIV~=CHqo#OtCGN%4*qLac)o12}(m()XP~z(zsM8D*sJ`vZczJb=P;(pk0#)hsd$y0CkA?U%!i0D&<Sr>Ock2D0Qo1RaES8xT3DxXyAaL4-5ePI<84{K+V(Q<|O0k4-%_%En(_SJF73(S$ZSu@78_PZe`if`C7}?yq@)`hQFx~Yun8!(;=IVYL@%E%Jnq&vfDkuSXoQnGKN?M5LWMAo4BdTahM2q^9HGIul!akDgC`TdB9B;WjD4G1J%@%dg9_0?dE-~)0Z#X!WLgBD!;7Irj)^!6$s?#eAYPLUCGZWEE5*ruehFKuIriD*rKf$`=&q&pL8dHXnP<I@;v?foIteO3gvaqIAsmuR!?WD_7^ksy_Qqi2L$sswX*FK4M_^*+%=zRu2yn&D94s@x~J5=xPSh+bSX=+BY&%Ht2rUo*uJ|`Zt0t^UAR*o1FYDqjd(^j5{zslWosc)2jZDvgo9>jA_|CzXvc&pAOe%wSdak01`&j~V13!Uk);nhU=Mn|I+G67SBMZ70iP}=OUU2UnVp04Kzd*V5Ga5|_-N;L&TG`p*My+(KnCt1<H1A524`yxdm(e8x6{^}QixwHkuCDF4jCOx00F>32oi+IkCo8%+OtfrRqkX8mag{JO$agt$JXfgf!81(3b~bOGObVoAOKQdK3Omz;zU&12onW>s1V4&5&3|C%AlqU66J|M9I!!UAG2lG{(qtx^D81@Wb#0)*=p-l)ai6M69OBOCgGt<LUlMWWQXHCcqf?0F(p)_A$3C4FHM@n<H3<0Xj4K(k&X@vpp}wDhr`Ytj^x2n5#ki#Oq~sga~{)!EGHdoJMn<94h-OQ&#z;**^V>v6>&J(EUADtDwOidh*YtZN)gPesL()~RY4<lgsG3Du(k%Lj=Q+HXh1@RCmc38NpNKprcRUsH%&4i=%AY*3Zi*F8knHzfiUwiWoAJS<hekLh&#ed;=WEvX@CW200AHh6)X&p0Xo1UzyrZRLIRTmECGba^C*i4!$RN0s3_ap?c?%<RKQ>ymA<+yMnv4@I_a<1Q_d1%9Ik3DVoP!y3=YOiV6UD?Hhk@IaBMbr57dbsT~NB78z~sKq4c+6Obo|QbQVf&r07u%Mi6EtBo7i33>qvpG|X~|N78ZB=`^+^Cbu@|>d%P70la8>G%8w<(x}T&nMhF-21cShlGfF%k~K{h(Sw({u;6$y7ZvHiS=`3rR_0a)+PF~a;c##!PR0fHrk;(L5QZ?-ZD&grQek!uX?Doi*yopOeu}Lh-=|B%yUy5>rM6O+S8j_?+K?{Z?)AOcFZnq_+C=+H+c!xjVsol>vR>`ok_=}QJ7SB7Sc0nYpO4PZ?g5W(th81eJ}U+U3DZCTAQ};gBO-}Ro`!KC`vED=5bo$TGV6x+PIE_nOnp3{>6IZj7=1TPkN<98SxD_Ga+s6a9aoArP#H{-$9CLrSe0($gw;ys4F0JE>A5wcL6QB1q7{>lfgFo$$34`rujdu9YS$#Rs8LzKOX-)9L5Sit9S<-JL9AlSs^8LnI~El0QA0tJ&_yj!uBPILXry1;>@xr6Sy`EpzC<W3(zE9lQ3zJh&-9CwVX{|<6_6+#Sa~ZnHkv++?NOhAd=+R7>DX7A#Uu(?y(y4K>WU9$?R<*4Oc<|(n#Z0b<8U`GNE$++$TEzkQ+TbYW!Vvq#;i1HI`|_H7sd-f4cV-au@?(eH21S>``fk5!7Fn83!DH}B5bcOc7^v<!R5&Paa)XrZxC%ggjf$%;c#N8N60?WdLYt-L@PP6;=o9(g!if!FF_z%wN2hCd4v|^*;b)J8N?*l{mEHbT55$x25_w2iy-##hZA`k9cdc)nr&z_q=Rq^{4FaVu?UQo09Yyu^p9DWH!(46`6h*Rrc;KiPSUt-oj(4XNDq|9qDK&Lk3*r0QZ{pk1?EKPEBb3{2B0JlOBKBL*86ktw{lS2gy)bXEV+$ZeK!cxVXThX$pc9zkGSZ78y%)-%Sptt&V0A~<Pn%!dZ{nj(2wG-)l6Wwo~}ERA6&W{R(=G-@Lc_Yup{<cl=FXopckuWItni;53+yHErhw2RQ?9RkN-3I6RhMOt6nm=T=LSWJ5004>svzWnvvg42hWNd6vYU0AxHV^YOCQ_<(6Fzz)u-k)%2&`{3FCEl$E!`+<n)1KZS5a#`hhn<Dnv4_yje!`Awfr%Wn;u$=ly*6e;{u+DjiO!`bx^t{GM1tOxq4)sEx=M?)fdFoMW=u^^X6?`?(gwXT!byTYbb?z8hvfr7H9tSq@FwsNH%n&k+HB(aHi5eS>Dha)~GhC{jCTJ*`^JXwS}3^zm_efxk?;v@nDg&Y~J;vSflUiz_8|4El0F!$@c)2t<HKjkY2%ZGZ1J$L|x8!&n9my_-zU-!&~?&$u-ARprmgoHl|<QHlSC9{;etmodHP(m2Q0YzUS<^#56aP-;>7jo`X;XH#}P4X-VyWzK7g{XK61z;hM978!AX0}Jp|0V862~4ZUQVu^zUXBP^ukr@#6?duGV^T;OK2v0aCBQVa<UtV-%a^b|Zg^Ed7Is%qNZ-W)fgA9~r*fJeAa0VAs;~jyPa~zGHhEs{yzMds(}q^S{Cf?}{h9-)vS)s(bkxx%<>>uZVbA4wS>}-Q$ySHPQ86x(7A#eXXx=3)*Yh7ZDoTFiUmh-Y$2(>dtm?J<wZn$*=Kn>vCf2fNJ<+ej(FX5(-Y#dhZPtndz29}7WT&$~IEP?GUs8B+Tz(*|3th!u^?|;+Mr=kMQO_!tgil67+Ywqn0PYl93>u)a>1EJO0Xdm3Mhf&hbjBz4Pv&uLE%XcAxxU7UE*;&jDO{nO!F&6b2pqH1=|LqVSRSLr)wq!ntaR4(mqnmkDo*;?ou;Q$)sYwsvW?d1_511VB?Ed|>nqzwk?XEE&GNOCTWh*EkWpeFfh$6&z^Io*GR#YBge%2n%611PJwujV?-(g3NGBSA;e#d*A!Rof>RYN6wja7&#$Y}+$UPaSc&wd1e^n}$hXMm7@bXF=ij!V#*D(4IGX%ceLs0s>r$&yHI}3Iw)1PNWIkdacg#k~AOT=QE#8r6I{OwMM^9%dbQA{j-Eo-(GUSeNr{!phXbo>_fQIJC>a?$r3Kp)J@z|U#ajQgv!Qiljk+|+6ez^zW1UWxUy|EcxVeG0rVVeA<y7KrM*>xsJU8T^NJoa!`TF=}F%fo9Y*^$w~qA>1x3((whmAN1vmY2fSZgFTdsAW#&AE*>dYro1!waf8La>*kMZ*pdJaTxF!OMWfcsGVb*d%Q>ZTX`uP8FxALIkNeTVnjk7KPK{=`c4u<qfgpl4|KZu*oo_+P|L7986d&^(+;(Cmq(<f?+($o^9xBPOX_(@pMr<*9mWM2_EpGo;A;ul|OpUC0O1Nn=EMze(@j|hJZ<^X{cca*^V=;=qVxm1bi>XGd4?oi>B<@B={PvSPi2@ZY1Jbd8ojJwkonhNd=JRlzO=LC%T(VX2*h@Y@fAKdIJ&acG=bMZa{4DBkD9UGtzX!Mu5-w6xylME+67__WXeK_+Vyp_}I7k)Gj;eTZ;ME*bd^u(4{6qcidfP45y#AG)-E!Ls3CKPes28OY=o_j3NMZOh+;=4I<k>K4t072ME#=4!A@P*%Cv1ddt9PtL4hI0jhzY=7>O`UVOtj}fhH&A?Rmv5#Km;s{mOP%mp-76+C9&hU-`LZXScKXq0X-x|biCEYx&2KIR!?PI=j<fmK~;CBDD0OJx!g=0IMs_u8}lpJ#nI>)hdU4mi|?4g5*z<8d}ZVcl|(2Cr^S;@FMGj59IFC}{XuHddX6>i{RF{B1;7dv<8=??=pZtyFczy84shn-Z5B#+Km!~-ns5j<qAwq9cF|;r$8kv`uj~~6e#>a3L?@Dsg9KWv0{{_M0*>^x?0vwW#)f``#vYtE6>7;2e_8ZjB~J<>jalrTnFO+Bc@wm}F3-M`j8IZhRtu8K=T05X8w;UB+ijP)n}@m4vAWQ0ufIJ2xX$BEMs$401@cjFRT8~BI$$RWffixa{t)RxgQjKsqH-tfRweRRIpQ6DMI;~tS3ZK!4-x1uvNE|9FW_6RO3YQOJQsBCL8G??ph$H?361frtT;9_P<Y>!TB!y+RRaYr5HT2pxC-e#CEBvYN&UF^c>$CCw>$&4YKj#Nf=nX}t<;$cm2~UdkSzMrSp`Wnofsw8+K$5G2oylYIfNZF9i@^itKiGQR#rU*_A0B=D&B&!3WYDj$tnn-Rk&5HLYrnhwQ402=1!}KB(-Ww|EN|-f8qem1=XH;m6+O>Gvf!?pttvfv69+vr+H#kBz<2Zy$Da$*xMMPtg`*bKqY&b8yEbMha1tpU~RwWjsL&Mis7@A!{IVYpap&t0W>N~L=HnbFU93LShAxN<n`F|X<Ab<{#La+@(nc}QKUz4i%^Uk*ez}#ZP>7A$V0kGOf$(HK}lyWtLTWiZiadfi<c|)LewyLL!;%KP@xLQ&xEF=C5L$MxCwAd?R6eo==DtI#N0mxXN~V}oUUGDH=l{MQ0@-=xLiGa97BXMhK6|myz2Huewf9mI%xO@XRv_@Ez{)5b{`!TQFt+w<Y#|khuKM;<p{X<a%(&7g{0682;A1f2|CLY`d>;D2I)heG@@CO0q??1&Act&ALzox_a<@+fJ#&G$liuZk}qk^83WR_wgmA9+6?{|_t$9c(_I>`yy;O>_htXEP!M{q&D2K$>XRJX)Vg5DqgeWc#>oAFfbw#sY1Q^TJRv+0=ceSsw#<2M6sL9YLedCo2<3CIH}l?0yYOP++SR|Tz*s`_OFa~KqmY1m4$vwoIH{Cm^sXBew#7X|=BM&V7sy<98^mf}Fefc5^$U}u<;Y6;bc_hk_I!lQ8j&Enw}SwlQvMr}x?NieNZZA2FK*xp5=|z_5->o$i1_Sq57sisX@l`+L6(uyJuxn!w<ew4(fUPbsMIe+?so-Go{lyhS-WGh2qruIvWurYmg?~St>k2;>5DCyd&wxy1g*CP11PkIB?)=-f%#c^RUs0>NbB-XWp}u<c|56gd-a(`PgOJGAH;E&ILDST9LI#X2O6IK#PMKdP9C7x*=fiyBxI+5QSU*x1zVPATO<)eX_8Oc@0wA9<kdEWqo@1tNLPa7$s@JRq3>ttMaaD6Hv<PUGM?xtSnvE+i*_x;K6NsKTc-i2iOR;8Y6?Ybc5sAK)Shz{jUs0ev@|$t%ZgOqKJkbg^a$WLk3S$Sam$^Mhqopgeh_=OOW+4FcmYw1y~?sL^7bt@OU-uQ#X|R|kRC4W{_A71aHX&n-t0Py(v6=oMdCDgY*}BoF!!V<wU-3`#LOZqlDYlp!HHC=P`m|_C&$YLvjA|h5Qwa-4#<SUF#mv@Je(Q^Fl!g5vG_;eJ?gF5VL?48j32n0J~K%)xN3|X8)Ttz2RD{+qOz?fz2}u2{V*ieHUUMRiBUeZan=_Wkc{Guq^0xCk+WJ*QdI+BycvywUI54EwvBz`|6GFq7GB!1+7B6oBR8VXR_l)9A20ttir>8VLjY#A0tbFF(0k;cdOQ`K#4-#qy_h^CAqm9SRx>k!_F8Smd?Ey^dPi2R$F@TgCvq?0as$z_CNyM(|0I->+R+0u0_!Jmm&=jBo)Ufbr_FCoa<I8~*{b#d@Eql?dy3G(%5u)#3yQ2yy$MSeuMfyS6Tg%REI(Z^Y7W%UX#~3lX^=aQp?-QNdt32VFBuCmTTaAYvzge3N*)OlZe*TEZjU%j%?h)p|IhrXfsZ^YqL}9zp6Q(LwIFx66j2PFxj^I`W8I)75n^bAaOjDWwFC=sRwlKbyJJYSC2(oh0k@o$76L%K(G`wXb9$PO5a_lLx+|1lOHwqI4SG$f86x8z=EXl-PxT8KtA#Fl8Y%Mx(~NBMYAN73{|s0UD$(}m%|>eiZYHY-7^m*me9^IU3Z<_=unSProxnd*L3=qt$S_i5wI8dS097zoVO{4-#V`y;w<BoMvZ7paoGeBNyT}iMO|tkt)<ym6E(d2X5}{6NrPV!)n%v5T(s+i$jMyZa4FHi1h3OI)xc##I+R#D_jWl+2X2B0_%Eps3G23;LOzU||C)jRN*{cV_=^J1!t5F!7+lz#v{I%*{+L-`Z!~rlVTQ&Ez&4UMQAV@~C+m*+D@LohLA01Jzz6K5zYygqWjJ_~cM~<~Gt4>@YWzLI&2&72ewpNId{wNoUEwb85)Cl4bv(kxAL&%Khh%|7Xe%2X8K-ZOE)csk7oPOg0R9prK&fv}d0R^X`Qd>22FnBX=bLPf~ByM3KRWQTF2~K$FVXz)qLce24r`QJRVsRO}XZYd)r_AOAL0SA@Kep7{(zNPotdH;uQO;y55f{CxoT^#|v8{PA#FL;ErGn-kCH+isO7oCmKawb=UGLvQgyx_~-6Z1&Ru`;H>cO^zVDK?h{f7~04HhfhH%CGiCrZj`3#2@A{If1nN+%_%C+cro&wCst)x3;9>-ld;sIa>z9)mF6DhB`Gx?TokMC}AcpclebXP}5w!Vo0<q3Z;@HUSsKpCs0d<ItZ1SWp$%`B0VEVg++;bIAAJc*fs4oJJnJ^9YWAi63BlRoy(Yxs_1Qv@Zprpy$<n(Y6Dt^`t<aKe04*BD-Q+7UOX|yEWwyFjw2{4H+ZhLS<J=yp)kOUx6g;@+nURZK|v2l?qmDbj6jxqIO_3S27A~dnI(DtOH4fyj27Lz)pj~2B-zq1Q5T8gFAfi<ym#rqkybqFVa>214qcnEFMU2yNY7m@#!YhA&Sc)X6!zczp?6|Q+=+Q5i>F|E9xqwwo;ZzAyeKz@oso7DNGPW<2vz8hhP}nN$%9T`Aq`Zy2AoCW;&5M-{@+m>`$^^LjVXqB0^qwI=O5xB0o$FC|fy`ZWk$+#m6~5s`Z~N`WH~Ggk!&{E(iJy8W5AMUo#HQGRh><+J(~5>34OVYh7AMq`iz}IN>cbq|>>vgeg~}jFvIUx)PwmQ$GGjP7X-lBWqrBM(>6Vlu;0h1fK}UnHR|9`%N4E?1%SM$Wg4HW@O<QvRH*=d@~>D9>{V&0NZ^UaEgt+scybL`FIoCoSx3%c@gAk83K(c?I7b<(gFtmG4t8!T^sT7ssW5@OGA5CCFcF2xcl2Fss}!yVliQkQSwMQu+EW8o-w)Spx=QI`*APlEPhH&BDjm$>?I)UmHY^NtaMwUc32R%SYi7DT7M^38k++rZ_!IG%f(GuOmIK+6<Zx>BBRQx2*DXtWW`TtEGTG6M92k#z|^uZXl{drG9F&vExv^<`LhABcBKO~$asn{Cus1lUV^VZzAmwc;z%m@yk2Q$eoU<ts7g{r>a9D)8vI)gv*-E(6(qzo9If5Sd(p)Ze&?y8S?I0V0Rww|1)i(p6eOXV9*E$hfZz&<7c0ny0oxwf<`-@V5*!o^qb5Ns-c5ms;;MB`POWbX>;Uqs1l#;h2IwX-!|H+=D%?<dV}|cHqg!Nl;vbX&MfdtQ_^{ty_FJZE(xSE?)VRVs!-#<Dm_}I=x7Z$u4jIpZuN{l<(z?zG40uq}8F$qBLJZPDbAn>1`3GkvUq=JhGy&Pb+6C1qg#iXcdy%}j0f|DERh&`gG&^zU>cYevDa{qI<9vWL0B8YKG?b2nEz7+f4Z4{JVt%2rQr2)=-QW<Atl2}0;B%30iVJMe69-HlrD43EdgQJ%WeuD~ysctACI8X}@}!N7hVV2INN44HvA_@&(Y~k7?5(NoE8+F`*yA{?@<4o=CG^8GfKqOc=2}poX3sZ{y}KXy@LUO>l%ByK;Y=XFCfP^sq6XMRll3;>{mKVJh1$jD#V44ip5q$)IL{x}7^yt6%SD3B4Q}hTCUuEUt_O2<)WCn1oWoTofOn^{h`=B#5VI-$KO6!n99o(*=sUpu&JsyK2&+zZnhXEB?zBcPpax1M8KL5x0u!v*m#M!OC~s4UJmeMqVEIQ6#xQbFetj>V-U;hvyYtqJ9aF8aLjuu0W_NeceD7>|2KjE+iZAu{zchFyKE@9gyb0S3<EangKp0XKT$(y!m5E>1)M`qpzMhkTmCrhBFlg8;#z9$8-%dNV3hG3GlAX}}s9ROwqjhP07`?R8!V1PcG{(n8CvdLu<ERqQshu+l-b!x#t<WIsJKK28tgaG9R8an1)MV1(<U45ntg{i$c?OOZKuLXGNz}#cr0wIwgAS#>=;(qfAn>BSDI`PCm1%QQV4d3$KOrd8zVu5}L1nz=$fLhuR|@w}*L@&D1B-w92GU775Cg*4q3-M>*L_`qCm7|50`D&m&0_rje?W1-;=-I!jF-}&jl@UC194qB^C~x>Tdt0ODCpJftg_G9r;B4;F8V`}^bU#6IN1(~SE26WLk%Kqy8fFxP3h6SspR|Y{b?f0oS3a&@>%Ty;2;i!1&JmFOXg&Z8I%p$VpZ#xbMNs=#>&kmk74LS)a}gj@8f5OKE!HGLo{gZyFk2s=ZLS*K4bkrk3)3oGZ8qdBesOn{bZAIk#YSN>^QluF0lW1`f~kC&4Y*lR6RIUnX6#3Xpx57(L%MxE{e!}M{2!ADP)BiX}dKPJW^hS=E|f>C@{jNzS#*b+YGEyJQ?HCFs!UP38SP~ZGC$LHz->a#@X5>f;E8g+<bRMM%N7o3@YoJ3=gOnIJv^eBy+MahJ)IOr#VHX-{e=D9fJX`j_v^SjR`6WJv(>x#5=nW`9Iiu;QQ8*ZfLaR@AL<ea37@dVcJ~B?6T~4Kui6to^7UAw5M0PughN{UzxpgB8q#@v6E|!TltTQ5+ryq=mFGySO!9x61{DN`dKr0ZBQDcS$_uNSa(?9WpfqIZQH>Y&{ZLV0m$_ccYQ2XW#-|2{z<3w07S;*<s}#SmtG|CuO`N?WhVE2H%SENmbWNg7#X?MbWFXOrThTuY2?MKRU(7@knf@*M^hh^hi&ren}?<;v{G{s+da}mA)Oq!navkT2qe!Z{EuPV$~K;zAAoftd()f%EUBty<QrTyKOoXRNRlLiZ$6wnj6^~0F4!0>kl&Iag~baW!U=tIbj`hHwU*t*nG(s#ysxG$>xT(L>~DY#mL^sD9*_M>{%dxo8N4Z!!+Qjto@{xM3830c!Q2iT)bTm4GrR2$J&5(S?p1!eLI3IEAgF8DyPL?J-_Gx<tOJoHp-$BYb;|LNpwTnv!~<P4cillBqL+lo=GDB+K9rLMS~@%8v31Tird))#IZch!g-gs2@CKrz3dtkt*^M3u99n4hYfuzNVdF+m*!2;7-h)mw|D0%#bWJ>UNow+TcPcv-R6gEz=%$1+iQD1~k#7|&LK>at;MzEqVUVX?pFHzdu#kFykYRQdZ8(Jo@<<RMMmSsFpP+x&ugn-QF4yfC>s`a83GZ?<{;WxE8HXt`x6oOXa%Z|HGi$DFpI>$=G-eMCd_dHpO{41c>k3h5G68XUo-+4z`Vn2YaB4k)2$OYy@(h&o5vNxDzOi6iZ<%=^l9djtSdrn(_|k4%Ux!|)3h4~j?U&=$oHFv)egw-zI7=^Bi3;QoLA0{eL6@DZZ4MO&fgvCDhH>m227B@G;;oKym&t((!GVl5FqSyglta>q-sRPYeAcYIf*R$ub<756=^Lsx{hME^bsgetgQHGqG*pIPO{&^IzPH-Tn>R`pcxgUPmm}|jBYEcp&IRd4tZwTkG3(o8=w{yU(T82D<S(VSNGrwPUN?23*bGnk?H^m1s;b(n`}Vbjrr8X#)HvXKFwTFVR;jLdnTs~hpKs=K1Dz=KTCk~1T12K9i4gDrHK0+pht7pw|2CrSesF4)sLe@T)5AzUVj6+7wl~zyjPlAzEGQ(DQM6pRA#HQQV%|%VIv~Y@7C;%pWCt(51bBqn&1i{dX=!_k+gu;kN^wdCYb^?O$#C|&i~+j8#u@GYth`q!fVM4SR9I;MburZRVEFJCsu?t0s)kHwj^hdGi;hZ$4Z8`5;&zAW<S6J#)e#<kuD)MF7tF7#hgjSjqR#n9Xz#AW=w`aQZjhmeqR^R_gA4mwF6H>UkJIKvA7*pGB_amc4k=cE#W@tD&Cg)e2W(6zEhePegdYgMW1bF)zl9Fbz&#(*7dk7C!daf3t_&TmBom&|Y6iAEq9Zh(`c(U=A;(JqNFy3X8Yr?CrM3HzmXQN&4J5@W8}=ELVg9MFrI+j2#UxNPv>Q38G@3Ng0tQDjw1v1Na|M%XNoyi#@$tfwCSJ-MO=b<8db4u?R_e!uJW69C0g=T;w27<et}==}U2=hk1^%i~J~nb;R&kq|^k*RHnfq+IDsm!!7m${eI5A^Y-PW|;sHP<c*I|3ao=FCDSd^UluPNNyf-Nv>_U05q>NeQ~01;R?6Sg5<qkOh%juINB_D%QYXKYH3gwRwntk5SzK*JQDpdhh1QTkH@bD>6YypnNkKIZ=9a&~<a^=et$31&rkEYrnj2CNkWn52|#(o(^9Q#wc1Q6PiJRs$Q$jy<|Teatmc@`Bvhd?h$L5eKo*E%eNrjXmJ|XBg<8x&<B@%b#N44{jtd0wOSIcob!8*8S7zF0-%gq1$cEh=^-gF$;U``Ehf|Qo3_?-3eN_JWlOxun%XsAcq(g1x_uv#r{+SvdYFJj)S=;OU}RAT;4Obx^_*tXga0e&Z43pBLhXbmz|6+BFZ%WAw)_aQQ+vo`5@g4f$rBY2P^7_+%4=8`N68pY=YE;LjDd(`|js<P#j)wRo&w4u#p`F3-i+<+^)t+cvb2z#abYof4d1^!LbCLIEz)+e|d{QM~2v%$67`!oN8zW$)E~i&ng`<h!_p-l96+HIN3*MJJ}FlJ55%C&T6~>zd#k)UJ3C*Oxbs?jX*9B+0ZuX*`Z3Nk!n#L%gVjD1$4jaI4L=#02<h1a8KZ85au>aa6~9z(N(U*VP9D2s$#v{=_8q&U@65!HDQes-?nHU_*vVdni6MmYv_(8{Q=WZG0S4tCEufPbBw1;B2Ts+!U9I*cS+dGI-*akP1*UPfVuur768k;WwQ}Sr+O!%H(DO9b*pkh$xcl6uhKe*-{?HW^SUbl>cXuII5y7?Y|{=bYJkxHSb(*`dA^%wI8?4?V8<UKGeMR|lu!oasmw@jL{Rwtrw%<Aod`nSrx$7k&#a&L_vov39ogwS`2n4a7#Aq&eM+qNs$MXRENzJ?IPn^->5RQcd8UqV16&w8Zh{Sco48bF`Qi)Z4Hd)Nwy9pmP>WQc(Pp40p`Rmvp4A?-q?`;1hg?h=iCe0ESt{x?h|qHwaOoA4Uu#R=!&~B@WC!hgbHLtSpU|c(cbuqQ{Ki0w-1;j9<=hZ3lIw8@@#5XMV#=m;A}^y1tH-J5&Q}@uu&1^KiH{T#n!$<;Er~(GDhK!#&SQL!Ey#NNC^eV$FXFx%gB6ydmIc5m<1b2k&BAD0<d3aBnDJ>PnDT|MN_XQWFx^|A8zYh4_na+o-jM1+g2iP{#Qtdu-j(z1PHO7UF**xrFc*l`&2D9pv%0hcjFaX*4XO(l1xR_-1F;c^R21DljR$B6jAf<zrQTSpl7Ru|>l#?r?K#_v>1P=AI(!rljS~=%j0uz89vzm60FP)f84G`g533mFm;=2$Op+@Qe8Lj26tZG#VmRF+{mL+B)&_p3nO>%JaY_Fr^MPat>yE72LiwWHt`mWPyt9+Pjghc|;0&xPlHM~^zsR#ugFP?*Q+ZjorOv337VLCZmA_$!CQ`sQ<JTUW`}qN>9K^o{$t>eeWmZ6$AX`<Z#B)_bsxD4m;78uZoXXtYNo(MvrrJ?95Y`m^4nUtuv;}H1`?LoLF{a*e7bHw<;yST7{%f3ZWgKXz*H-JAc2aRzY_uM9R^}*YRU=S~CSE8V$`#<<^>^^h9PqK&Tx9X0{=fg=!MZY+5-NKMgBU@Z4FC+6Fafyg(u$RNM=QA7*c4X)=Ax=9TyW)hSE2YzWMf{*f45Mp<c)@wU#rw;Fr=WtL;ZM^0xXG^nj*K{QA!`$em{sVhYH$LAUf}b+pWQ0KJ0OKo5e>c!O!)KXD)t3J*1?uJa5nEfFdTKMUGW=W2S!W*&<lr5gh!>5D{VD&+N20%1|35q5CvvUj@>7(Ro3KFIe&MTtP`0fxkR5Uk2Uld<R@4|1g!Ivm6P~HD#n=a>5alS%+45Ui)(cwl8OU?TzJ@ihBR+3UJoT?qSFZfyl4t?4;{bT?&PwE$q18i};M$Vg=6?btrDwhP7jr@Ika14{}@Bpk14f(+PFqtfScz=7>NEp6Y6Ru*Nxf235Wyc^k^M%<mvz4>?>4w5144P6V8ch<#QEe8+@)yTFFESELHVyM-|{R!_itQ)<Q*<`MV65Tjpf=PbB^0@K`16WkY^v*WxGK^u_&F6J(Ps7k#Azp9{02^4Is%xi%mRWLQE9Q>Y7yW^^>q21wv73*l;1bGIBw|UEXWXHNrfDF|oU8fcr3l@%w-(<kLXJN0Q*cHYilEKa)xucV0=OO<S)dEgALVr%kxIv1Y)1I=(?i{~1swWka$$p)fumSQ9%vhFzYN52-$b76APo)HH_)iKdm<PCRUgUB7`9ezY+J5?x=}#ZGmmq#KFsT?Q+WBYG4`Gu+`&IJx+mI9utqGM!U}Joy!cO9Y%mG{oPq;DwYMTu|AMD7w6PxYZV1kh(_|yEDn81ql_653hip6V{0rzk7P?~-0+Gg#uJ%F{=4Ha*2Ndgc^`)Dy+BW!n7ey85Pi_+Sx_yT!6yoLWws4AL~ek**#%48RzuZOD=4S<~G-yFhqfz$t#f;6XAZp?Ddh(~cVfH_ep=b{6Yo7yu!B<EDWbkSEL87`2v+2aY2^(-yQ^n&KHMZYNe9luuAncG0|c&+4Hch^T3-;fObfVWVOj&)H{jQCne{VpWY%HAJwzb>fjrHWZo4B$zHXVDqJ80Y|q5lk&zFyF-v{&mrZ<^Lw;N><YF=Ygo0i0UWhs7087l7W++0NS1BBeAquRFI6cD=^T-!C2+#-vD76_uw^~X34)M$_E_5Ahli4^XeqcOIRQls^TQuFZ3s$wy1e4ydf^yRG9iwNQ*hwAZrp!`EKpcq8{ebo351FE*6d5{j1+7q?g?<5|u^!Wcj<_vk&)G3Q?bxaq}bz*GHC!yH=Eo{H2o=5<D%ID9Cz~b6&XfkWA;>pytO7erIIV!Fd(3JPCSTnjD){)pb@5e|*IFmXAnIMr4_Kd7$0yV*%mZ=Hp~OeNi%nC=Qf?k3G7#DHmVUK4z)pAQPbZu?IcK0&t<)LIE&1O$Y$_M#awnP8@(>00RdwPh)v1fU3_`_y#=vdyG$zrJacKOElF#+vbPUGS%a?1MlOf{?!4Bb<d;$fAc>si}h(7{i&~2nR-yYauWm6Z7hH;?q_q^PCn$mO!o)Anz09E_R_QSo`y^T6ex4GN;D{BwaA`Qim-rUnb20ReH!!$C|T;BZ{mXKC}#&0O7sxy*>X$p2L14E9N-biwNzJ11~H_^=vi2_!+F|N8jB2(vq){n2E-Q1qCOkQ6*A@)7Yb;Kh|$;0T`97(!-m?*BbMrC=oK@6KfDah)s^QPQF7Et`+UP@UVG;sZ1G;YOfzll5K2&@1HXKaqF6+86P)p>^N+w4W8zFetbOG!Nb$Vh<nzTr5860IJ;W7cJ1UwmAnHYAmA+&EN;!ZM8k3u@g0$a=LT6cd^3HXO*CF$3D?55^wJX*z?cGXs+Ejr0F8pf_lGr?@$*!a(35Y5ANCl;B^e3)BW($yDNQRXQLO@j}kNQ8V_Lu{Q10Z64fPG-iY)%XHRnKO-LVzETB_30>JEw0b8<}3*{Ic5T!rAvid2W?n2ok`J?)m;%+RBHb!zRJ(5=RIY=e+1J4AP?Vl7l>50czQNB|i{rY&rly5dh!{z0AhPx?tf%mGPH>0ssIM@{G>TNVB#^>y3#ogZRDFlsxAkQ%WhNlmxrNsCTph0DvmE0UrWA0!jjVo%`SH>JzJk;kh>Rtl9sp4Us<^eKS8yK0r39@l0G7$H8gRYTdr7%>1{{?mkn0b9ZDk8ae51Qe}ZUl_x?352!Ou^W47gy4}0C=1sYgkTf3-=u_oxa5deYi3}B4dzS3ao1N*L!X62Uc|8&p6(%P6l%;1k<|($%XYAbI*br@3$L)a%Q>|9s{Lb!;zuum!Q|s%8uD5Pzb*hU@F2BW_d;Q(A`<plBK5hIL(!WX|&qZ}{Dl9yiw5;Zb$E~$jw%yIg*-}SDo_JA7e54NNlgaRCE*C`v$GWTw&&Og}NsT7+nP!dUHBIMU&1c5Hw+!r|Pz7(5wxoasR>z89$|fdi;)H#yFsvN5BI@@hW1=cHQ}4(2PjyH9%x(SbKlwYiw#@W@cD&BKMHwMBQD-!gdoY)U)Entk0##@(4@KL{ef877_wM`S=C9b<t$Ez;TkFi@|F)IY8g|ZZx~kcIKD8?I=~mKbJ~?%^#YW@NK%mIzbW82Vo!Q@vyY7pv?PqIy<Y(<h{C>?mUjI#PoUHqbvC#S58Eg7Jg%JxI$_Lg*>gzA0n-&x?;kl}d3IpO`E)PW_qPP(!Ue)AmoS!%8;%8&`cRcU5pLngQzpH**^`4eHcj`V=pH!z;%<)8VFl@>O+n$mgt~6$2&!H5#eFpY7p@_Ls>=}bJ7#q;Vg|wVTsRD5_4O9dQk3@BWtcw=kOO+*YajFfdvy0~yR_3xm6r7Id0#y~S?HBVKg?$6aB4a_YI1^Qbhk0+)7V4@wW~Y=gG$2jKBLTsK$#tHXVKX-H6mjvd_^rKxY4`~x3Twim)1Xn-9D5}U&y~T1OrrZuie0kXh7`M&NFjv)NCU+zlu{!mx)f3>)5MBWOes;O`phPK;wNjmhYUd@ft`r|xQ+EqHkdgT9|@Cpxjwwk{MMLR+c~drSQrVNoQMoSVJj3I_+MQ28=gKus6ASHLb8VJ$d2upfY;ez9yC<&`nIN=|HsU!GPk2cG(r22u_aF?gPA$p)@H@;UdH9$eiD?MRH`zn3G1q`NX=+44TH^(JH0pi5g&vp99Vmu{jK4)7544*vRjoCb;AOul6e2BX?D8wdfsjO9jB;*pry<DN;S>m>Ehe=*Y`MYU44)FU1cLg>O@GIPKA+CO|;8qHf+4^-o7L`Y=CoB8Lrv}Gg~uN+21O*|3rUnA|DhsGEKqRRG0PM+OMCz-&`SN(i%izMOYZbpkgp}v+*^tbJ;7+b@iUxoR#f%>u+zEAL(Opc_yk3dtGd|jT7~nH){Uji2)l@P7z!%T{cU4P{+Estcv^FX4CH8PSwpGIY9({F06>l1EQ!dUW56~cJi@z^YQ(3{`~p7fCUmob#baHQy=4}&0Eu(HO*Y@tMFlA<en5na3mt&YBukPoxH!O&h&ekwO<#%HI-$TCOn{zMFvHcNvzu8wC$hzZF>Wk1dVGW!2yE+s-uB}6a)hWhAc!wf+a-6uo7~ah%igXhl$1X>2UZk5m`1!HY_M<R6FIi=DYpgnBCv1t7<H@b8mGk>Cge`*$QgjEj!%YSI^aK+lV3E^cIzcu~<qjK7H@CsdK{C9G_RNI}u=LZ92{LM2^Q#Y~{>Dc#g?QQW^|{ilp}jmy~RYH(S~I-g#};FIl><PDd_;7Sp}he%rr$;%3Q#1rqZ9L)87=2{&<9Hxw3|=l^}(^k&Oi^LwSu#$uW2%wNT<Q`z>iZoO2g<ME4WnOpAvUuK!xdYaP2L={poPb;0@7+0s<PsJ3(!p64B(~5uFG*md~c#y<WQc@C9QZkiHC9lbt%@A$yE3C3UcVo@Um+jB=!biu0LJH{9fe^AlplQN}bX-7WK(z@qT%$FfPvbf?_HdW=R9jz>p&`3pq}a71#n|y9g%qP00uCD5(Lv#XWWT$Bjt*{(pWZkfPeo&7#(vWA83!3j>S*R^CcnC@&Odu^IW>fwM8^U%k*JMWWlL4d?PTl>A#ur?sHh}XnSX~wDz>n5HB=msC&HrOPUqD<`N%YkRq0(W{#t9(WqxGxlri6(io@BE?|H);T=s4EY$_H=G@B$*aal~HUN&XX$H>Q5ZZ(7s$J60_GHZLY|A0QAYsLH>*~rbycd6s4xSd~X=aR*&RAEukVDW&$)BZum{aCi<=g8=3@=FV0Gc+Cyh#%A1F>Zh6rUY#sz+3HRU!w3tR2Ufjdw73hKm*IHFp8{u^F7sn*W2%#@AP|{v*l*0V&~?s>SH>lvnJ>3em^TtiMy?}6H^mUf3LT-U;j@>PT%F$+o;#_IorKv>;3m`qoXE%zdqufZ{jAdH&6MT-86sly!XUxci(rLe0rMQ%bVU3Kli=yJ|A;PN`X)f7?e2NI|B~~#(pVD*GmZmpRy8*$AulcOkoHy0Rwuy7EcRmg`ufD7sf(I=#xGF8dOzGSgTiM@!-SZD#FII6s5U15}?22XsU^a(7+BU&piOeasWeVz;LyYBu+n4#g+NYz>xSzppS*2$<P4$NVy;lXQDOIrP&}#oQlGONtHBRQ7s7q(n0YuXU2_@j02QWBnm;Pi0JA&C-ORC+dkf==h^UX7r7I^HRXoN?F@<d4YgDA!m6m5{@;|L-4B^DGaH+ERqnQ3s1=G?SPH~w^uQiQ9+wA*(ddN3aw34`LQxDv(}x9!4+{(|Fp3f}5yS_H<$`!=b)cvbOQGO!VU%c68BtWq)ZkP`AC#&vOO6~UP$`y+!-IM}>;qpOa^uqB@Nn|L6NCT-TqecfBa`DoB|<O@UMLUN!K4*Ulna-9K)C?$p%jS7!@`(H$Y|tYGy;(_@{lsRz)mhGme7SM^nfy&LYI^fV+cngEJcJBFoH<gV3rhz5C9UU3xqnrqM|aQMjlLn6e`6d^e}=*c}N+JCJs@B5yV}i04W#7VKO4(s3;SJ=nw{gVz~y_<zQmKhDZX;fyCkxi4YrZfQVLBBzPc#3N9xIP?v>j(7CRTbZw?ys(~oQM1*3fsL;4N5<DmmOhzC)0ze7iBVhtc02Yl-k8h}?k<O>BGXVes<FWuGB#lU8LWv|uA+_=WBm|7o2#`ev*^ojR$BZ%xhztx207eJ^00Kh=kE~gY;Od5^1dv&3W_k*P7?v2S$YZa%O;o|RVAxKIqA=sdFQ1i9MYyfNh%*}%4~%qk)ns3X;N5H%F3R*?p+p1UjKxk5-Pi!j%K?3^hr-RdGbL-fj&_!@WhJYslo={_U2?(f(A#CIbKih|%TrVanVFl=WwBPasRM*x5;Ux#(1|e>8uwhsYFbr6LDXOIuw!mPAK?^P?UJsJqiyDJ2Yhh8Le7D}xSQ}`0l0ETrV17RF<~Y5E8dbb@+3E#AUvw@@!5i9nX%H_Pe~x#6gHb6jN#hU8Ru<KH6?&d-YFw=7vpdx!9$Wwul#QKwC$iOX+s83O#_Qua<>5N5~#bxjY0EJ$*+S#pQdH_Zo0ChPWmqt;owkj%y@+x&8TH*SL-b*6E7K8%j%9$Ks*ix#(=wFg97fhlfl<A1)6JSdDDVvJXsgE^8&1d$`c81`!NbPkMqZvV~dS1E5?NzaVUS4c!3Mh-hGIvw4Czn?}@c7h$;D?MK)xB%B2}27O1drID8;9n?>SNlx{g125iCgw*r%I5Sdl!kVo@UZMEY7GXnOms!?@0*xqx4|KS=4oB+7MHwh<r81r94g@=X39&wE0+I3sDxO}ZcWPJ2U+lKLY{Kge#Bar;E-4Aoy@T4EKM}aD7wx!-57|s_HqI3&6NGlf4R9@L|EQ56Vy`U|5+Pwpb(o`{<3C4U0gw}b4-15!Keda${kMG@u_ryrW`8bwHgF}^EG(A2Y^AxAM-SQGStc3J(FbvXJQ$8M(hg>T1EyT{fGC-i+=`j*d8RvQ$ebqd!Q>ZyRknR=v8NehO!&o}3+oUJKzE--e@s~|1noL>L{&SWRa)pMt%qH0<8nq3ru~fzy%jQx@n@b$hnw!?DsGZ7dhs_)458kUN`zVT;V&x?hh(2s<f4>2jV`zWC0Kf3>B4tDz<LUoIL6~d09wjd(NSiPHhttFbg_;PLK{^)rF=4TUizRK(Stp3?#EVAfq__Aqilvuz{3O%k)AZlDU^@Q#y-*UOEwlI=>p*MY57DUX#I`Sh6unFJU;(qXDh%<?Eu3e)d&cIglZ<q^rBpj;eTSKkxj2SK<Mh7Xr&H;i7(cL+KnadN1vLke6#x%r$=h>zQi~*=MQV@*yy63RHFoIbA3EA4+XBfA`@uSm8}4L>vL$|tNPejUte{%(w7Pv(Tdu3p#uiC2@)!FIhyjrAuaCI<FN#vTN}#!!K5T+pXADY<8kjK^L+)?nRR*WCH;E?YV*$U3_k@Gk9Co{Q_K5x*M*pjL+c(jl=?;&Yi_DjGup_rPOE(}>Si(>P4|0%-AfsH=&u#ZKw*LvpsLCm}k{&MNdv`z7M1RB0-QV$Cy2n7qP{f(7{|&0v#_i>Y?SmVGg+9~9?y9KHrZ~`8XP;;Z^LB4lWze@E`szCBpr2uigs3I<b&1D^UEM?z*KOTWdUS=UY!oY$5uprJVNsUY_HoPBfLR0lweWjA3{6RRo*5a4#2pb4?6PWR7GrLqJ9T~U4x{+$LJJCzPVCLqd>J@PjYyBH<Z;n?4d%$uI-t#=r)ZsDK{;|qe87|tC5Tm?)og@`<tz^@(f}SZaTn5`Td_psp=W#Z>mcs6>$GzWNP}u00TDMkoCy-ys?`JN{IanKO^x+*+pb(NYH-H|g~=rdxZyK5{!P73JZP-mfUbLSI$hl1sd<OB1-Z0a76J^u;bN0(`(fQZB_xtvES-s#m~IYm1npOAbX4jqBRAd>g@69b6;PdaJ}7)0NgCeoeDEY$=J4`rk#R@X{5Of5ZF&t0JNQ5~Pr2ewYV-^HKQ%C?d|ivV$Xrk@QbFap+rH;az%GVI!G`(PE_=z|#CMMpy@_kevNB8{{5|-uI+6*#2pfbD$Z9M#lBGI<yzlNVylZq;T~io>rfPB#!ssqzL(1BBOiPpXE^GIaENn!q17yMaZ=2i*Rs~7oVImWdTxRD~9ix(G&P2ld1S3u5U-}q!6BSI0@JM{uZr_0WO<rBN18T4JpiSp@z}j#Cke@jPmx|XXQWNHnGiwYgnYEi$DsEu&jZ2@VA9x*qlysCcP(0NQelXP(oK@eM-dialtLA6(-(p7^g-{LBBe}XO!VElaCjC1UM6a7oX(kdedZMm7xgmL_b9;%?dzL0Dp}0Lp0DuH2u9}o*mdEyA_<UeHOA#rkK!G4QxF6!5CM>R^y-ujlR8OR{r~!slBV%X~h&acz1ry<Q?nHS>S>l$twi7O_Ei*<|K}Sp`=Y^VruI&p_stlPdw|KA{+8QtFMRv6q<=g}2F!{fJx-wN5Gx@y9qLX@lcS4I5DZ`4o+e@f;43!y-X$uspE~41VXCd$%5n0cm<m{HWCIdQrp?;be)w6@uqaj@^lQ0ZfcyB#x`Mqj6F!%&TuC_TFK=l6JFZWSt7{{+K@ZzJ|SYf!@M}}Y&32jN$B$~QX!VcMNr8H}r{$>UXq*Ke8fxtujibTKRgVl0Zc6&625<sTJT=^O*lZ&8bQ6*~uMw75Qk;tiGn+>>-!nTGlIwH^D0z1t!vh4L}XX!|X5!(I@v|QdUT0txYXx*a`zw``^{Av)%kvVj|z!-=yb%45x$kWj-qF>l895^AV&8pNq?aWq5S7Yb4jc3)%I-_FTc#HK`sRPvB4WXkZcR)CD>_H%Bq!YwaV*z(e<ER_s{@qi;z$-scZ*mwBo#08DdL=4&6Cz-f-1v>`qIMTn6dm>Ne?y5{xwyPs=MYm^D{JF2^)3L0Mo|UN8Q`gBRan5L2wkjG@B7aZ4USsP)O|%PYSWB)F)Ijeqge$8MNw}s<5!3q-b9rZnwcUa$>pkWNk+|T#WXy8B(IP27(&v+wN?svVzrA`do%n1S6SC}a}uz>SYMc&tNknN=}`~Pl#M~vm|@2B0B?~3V*()X=Y?;-ud-cnrp;<&TYMbVd4P0BpD)eY$Zy<(j7sf-E>lyIRXd^}w8$HLED`Z(UDMR08vr^dg?Aqx{tj1bD(0uYmr+8A)aU7`*fR>nl5-Hnl#l{(;MT>{x~RiY&M+IOJD`W9(pFMe&#|Qg?VR9Eg$4lxWNL9Ft3WtiFNFwMkH-A~dM;EwMNP$Fgb69;7KVD3=$WbdYkQnhIN&Z^rLvhzl4oy2(AF9=Ds!StQYB0^k4^EmUQ{a4E=m(&K4)Ef^Et|fE|}lz=yPHt00^pE-rz*O5pqy4^xD+WOK0Lh4U$Ak<C9`~W!P0F>lJRY!P2P!rQl!d8Cn+8EA;!SY)N~hsD>=Zkte|(I7%~|JeSb;Mj)&<iJLKh7gTgbSD(o#^0G<j!?c4C)Boh)@7g>8C{a7w&H_A*1=##RpI-#q@T0H9mm)#flY1>Af(iy@lveQ1aK*F?0#b3V!hUke?}l6Edy7fMvpe%^HxdpnlW(fHzgb2`G490~o0ZCupjqWCc`UZTFQ%9IY{b=|r7B;M?XZG;__q?IRhteavYoi1uB$k|C{QybfcP!c+^>5-MpI*yOO{-X2m9=pjG2FQU4X;@f05lEbC=5JQ^^(y|K@ZcF5w^Qfqs6_e_*tRxx#N8ss&iiTXI2qvJo<&m3L1DAZdaE_j-i^XI-~6TRlOB;)+{zUKQNCaW4tk4SzVJK%EJG96)LW>d2$;4;s!Z+a+^<M|+xdwI^yc6$v2TLFl9>YKkf!*&+pUToM8Hn^BZ!4ut`fNq=m;-|->s@$$%)(7?sWQOI%ad3YIm;noVAHWNT;VoUt!!)~3HVd4C;7b3|dS!}$?{!#Q{=Om-R3#-#PCRPfU&cz^zY2zhP`t73owy6fSYu!i+WPfKHmrYCd0!CchShpI5;h?RcL<IW`Ox(%J{B%C*{Pu0ph-+HNLN{yCG-81^xUbO*f5!<N7XfEe&_Nw?NVEH8bZ-Ovwp0`XP-IFVm#V2n50o_O$TxuU2pE!PThMg%>jE(1dAK@tfC#7l?ac^Q`c|NpdB1uR<wcNd=J4n-8K&#ZAUA#j&a4r<OhE4650p93!n0)p7i(o=ZVx|v9uV@bsYl(5-M`svV>2j6>^jk1$2M7p{grzE;(n$asB^zD6`3p&HXFZ8(}E?wP2rs+NGfPpGNfE9YsaQv#ZoLyKjVIreI@<kmOXub73FRR`j-RpmnZs!zRchnhy<pN#o>-*7u@~l1m;8rG*QBp+bjSZVlt&F&1$4OgfF-d`PESW2dGh>)`CQ-RX=~cDQ;e3i8?vkyq21yCmE}$M9fMnSyNCv8+C;6=yK#6hnANqPKlL9&{BhLGM01?PTML$CuaNeXSM-ICNEaGF?}UXhmqG7TUVWjRs8!exLAf*-MX8!C@N)v9acKylIY?9=HIeF^fuMnkhKXn1%gstBRAIFs<zXV05+N!C;0Qza#{rfWuo3>@CNrIf#&7k*t)-%%V^Q^LxNANi90F#-!+)55xG3gn;=baN2wSQ^0TcQ3}Y?K(wiWv#Qz#LZ79Ar4R8Fd@|I_>bVo1!cfm?()`^Y-wT5#l8PV|F)Z$uad$!gAAUf(|=MU@Bm<@^CKDPB_U=F7=6C%O&l8lflR|by!pD}31BuGU%ej=}vQIc%H%~aALDLeTtO5cdwiu@H&<U1uqj~En~BhcmTaobqGUw0;t#6$dUHbFl|AYj~w_w}%cz(~13SF>&l;&mzTSHLlsf}B`@n<gS&Mu9L13w^mvJkhw|B%o0mQ2vaEMltReh<L`Aey(<p#wg30KIGHANkdLI4Rs)vCwt>WVaf4sxGcE$<_5*l>>O<X2LL9mnm5)6e{k5<fNq_cK8DsZG#5_!ygJ$dl+ATt8cy1xFO?!{vxY6BccdP-takWV0>xoe&!9y3cy2S18z_=d3~1a)l(Z0^_4C#o`k5845a1A)%Fx1DoDntTOOVvwH@Ed?NHX&chmgX%AV0K(s3`G#JlGEhWXC0EbvRhcf7eUKaw*a0Vy}OOx3|m!zSZM$F+rpw^l9K6Id<B65GRI8imM!veW$&S)T91h{5D>_pOdblIx=&^m%dn1KhzpKpgKuj@9x+ks!9THZj=0m1JY-w5r5&hDhtNW%M%59ID1$Ai~a3R?yNDWAz;x*J)q|+H>BG9b=&2)^M+e5kAC3~Qlh_#-SapTW8lI245T)woFv(3|GLwi(Z96(ydOmx=ijA$30-jtl8?mjzWQoIGNN)Fi(@B8A#*V7gmRbbJ2DVS8J<iHDw4oPFFoR=G(0K6OTCC_Q%><@1sKsL(zSp-+4zC9eL#VQvg5@<_RGNYu{C=fMIQAxoBa#JUzS(JAV4pDTg?9E>XbN7Tz+i`w$u(c3UbJB@Y`#RS1z&cMz|3p3PXAzY-ywuFOvz234!qTTg=|U+E=smurDTX6|6;8dZI;s{G<)?%!h{JGRRhMA=<Cld@S&mJ4cRSsQ=@KaBMZ;SYj=<MN4oTYrHd}G;7e9Fc5EBnA^0UJ;c<09o!2y)s^0m=9d}*lLJ_A&^w-O1d_pVWrA`nStatjyXEGwFn$;ogFA*2w~JsW84_C%g2>wt$&b>2PE`&8kn&H$|L|tzMTgy(b@ua;K8f%3E^P#l?XEu{jAHhZ9Hzx}0pFbOqr)m!eRoD-URNZX(co@eI_nQ4+Hxo_91C?J7XBO?77S^;9$2W%$gkyR_)Q7<@a;9kFT&)zwkK!jDiC~4CWy~4Lm1JA!O#EG6A;qbl7)j&oe3T##@p%DRykALf<&gu*5WN?{MJXKUAztbmRjJR8*u-g8iyvI`5}dNVT~9hCPgsC02r^+9Kz-`+hUCtsJ*`L1$Glx0z?-DL`46+k)**KgaKkKIPA!^N@=cEmHX`{1FjZ$NoDivY+2|7HHwAnu=`}l{F$>X#=>Azs<RwHp-wR<q@lY=NaaM<zQef|@(IlihSCa4clr4dBUVpKRqbOkm7@P@Dm=9T?#ZL$zL^DQNBb|YCkJluw8C4PyDk&zJVhHAw@vtf$$(y(c9{u7nHP9Cy^+J~&br#)bQc*@qp6m;J6QL6OyC%%IL$C+ZL3i^Yh9{NZ~B85E9zx}H+O`fFG1*;D4nI^B$1%}6m`Q>Y~FXl|680KZPCL3_t+rTH^q{z?Cw04I#>mFM0D7b1I**cUU7JE&6@b8SmZ(s?Bw}VBk28b|2Sx^e;`qbZv}{L#E_nagDo}eq7s>uF_-BFFr+y}bdQ7K$`J~!Y%zm}b6|`~-nf9aU=)BOtf~Xm{FG8wANhiEcT%b-Qoj9f6YiSSUIm=#epBLX9$^2{huCO6K(%10Z}n4DZlYv6rJ($Q<jD*1Fq*NA<e^-`8s|xA6VnR;AvY>7g)A5)@DO=1$TLVh#ecyT2u=8TFl%&wuB)b)kj|INXW6un!E;8~?*|l`KegXS@GniOOdjdQ(8f(Gs=tF^O(|OLz^Jyb&1-^!manfB#Hcj~-Eile)QuJTliEG3EwT$#oCYy*Je{B=$n7#fqqsSz87|AYIMg=(&EbDq0p<q%HR&dc`|4FcUS0Z(D@+An8~=dcED!4vgNt~4{OG3L#@HGv>^<aSJaGi)6YkH75^Y%2#OX;>N<%r4fAmypRiU%Lkug$FmsK{vU^HJey~_uLY}?yjbR{~HxYcGiY`vIs5+c%xl~$`x&qkOP%@43hE=VEMsOP|;xT@CEA1QfkdX*8h>s4<sj3yb%dK@zDYK`V`$n3}v&BZbXCbV8Gadl-Y%Ic1I)X5blA%Vm;FVYMeaxq$t&#H8L%&EqaH71gHrY+5mXO&z`OfI&Ttbv~oX7i;_IlGey=g|EoTaV)Y<VJNU!+ck%#e%1eTOc}8PX9uL`>vdFZSBWt3|M9`-cG~bBxS4^8_<C3sK=BoWeZ%xX8oHv`@7>t$*$m5Zd~toKYPz7(-x!e=IokSR1@65>xU%@f8V2jia}2z!qCa_Y?7}pU;lWE3vz)7ZDb&`fo<o^x1s*Do8e;fqWKpTH-Rc96J!l1z(^z}-p`$O%<}q4hm5}XVTmO-XQ2)5umom_%WQGyslitDGUqGIzo7JrjSYy_m;vP7RI7zMN<aFHG|BpBSVskZWm<t?tvk*{1}-&8{=_Ih3BqYY)$nb0pA2p;D_iYRMj~@Mw9W&@&{ic~tFlQzc-E95bygnTifzj@n@=fW0*gt5Pm&7yZ^{fLp0wC{^g?DpL4uymc|T^O7kdXZ5@NvI5KuL@Bc8cH0~R7jt>b$;LOKm+QyM)EoaDsT8<4?aU6f4zoi|;2d1=*}<vqOZL<pGs{(y;e-fh=o+9TcxM=wa}v%xwT$ytN-UL&8RqhSvYjv{qnUqtpHzQH8hfa1|Qt4-9vU0ghZRYyklQVO9m^R3c6M7OBKIHOz|B9$eg1R{qUH`gFo4^A)(G4?u(1cw4@e^@c^HTdTdja?T<qD%SWL$Z7JGo?+tf2y_N)e0B!G2d44g=jbfK~7sbt$5Pn6Ndjmhj(Pty=FfN6H<qezAZ$t<RbIPt<pybd<b|HnS1BVF2-yxL{&8yb7Kr<b$**#)Z`FVRxXG%xpY_+2?o@oSE|%Z#ZERN)Jj~G>Q-EBtuwX--uDM^C4#;Hcoj{0Gzv>j&wWvcfsvdmEUBBvxqlEPa0vbb0losq`Z^|B?f;_?wvS2U{qbCtA|?P_VdBpFAXku0Yq;?5U-$zqm6TG}VT^zR^!zN5bW%D^TyG3Rwt%4}nLZuRf|`D2c0rdcK|zrJW<qtQg3|>U9dC7Qj5GZKWeH4iD3j)A)p^GukLWlQ$kNjCbOZ=4hhV@?&3wU_flzP6zBof5>r5dfsIP5#wiJUR-k`mGRmF;xq&UV;Savho$8<;%W+2$Hb+49eQY0`Nlt_T~vY-6?(}wiVxlz(UVq6YBkhS@FngZP$DXNm?T?tE<#A|Yv^`JP7P-nIU!jNjY?s3v{Hc41t!z5GAu#1BUl%Y4<-uIblu>Fztn}?@IG#dd^nVN2lLW=X(y~|4w5SCZ_Ll5Rsnraet3S|jiTzc=La}L-@2#mtN<311Br!9+S4eaKNdxiyQ!LrL`v79uy-KBreEGR)q$I^y7B#ZlY^*cf>1KwIA8$+zJ;xJafk;)*&QV06cIKd<36|IIqyx#<h>A`W(xC6IEwhGJRdOxl1DD0Mu+vxj4*}SkuPln4dt2`>xxF2G_wn6$PQZ%%r4bc}27@2C=?){VPrs{6N*Dv50&+bJK<ax#zIzUZ(tf-EIHmWF>UN;N=*(+TQ_uX;Kw7>!f6rYCl3bYK_YPCZPqIv-X;*vmXqzqwVuhx2oac7T~UNH}>u~rCwV*$VfVFH3Bg1SG<2{te+GG11qFfU_hwBMdc>uM4A3yn=N@T$6pEJcjcM)Cw=tXGi3mn4R5)qzJv@x?q^%=v@=ggJV(HP!YVMtd^GJw@^6o}|mJWHBe-+hG)82Nb*7FP<Kd6<ot|qqE>NPFvb4X0Cmf?ZuKlPYz^=*8tA+ScZ{^EUr30a{Uo+w~?634eNIV?6JNKps0<lXqyd0GW>z{f`|V7c(D|a*4Y(_MVP0cmcu0!w!rV9Ypas}GS13*QVV`lSBFm?4c595elyDkarBkA#r{YRaG*xFu4x;=@to^U)m;$P05qH%F-%GHPYdhc|8JAP)nR5%Zu9FM`?V|sO^2_x7BLKi%gb=0wx-b^+rX2cZ*Mk%xsSegW>o2&#PO41=2TVM-@rOsqMN#P#7#H}@leJO;qd&Kr<}|J4u@rVBJ=Jk*}UQ0szM<ACE6`P!ywc0)HMfxHK@`u+2yMRIX1Wbq~z9H+hRp^a~bGH&3ez&rj0YCXUiTo8FHOYFZEpEqcc;0D{z>F#ar<zKn+OL1g1+b-=(QX#H;by-<6N!Ek;Tq4OEej(t=bOq9U_qsEfDN2L)vIS6BhU%D8e_$@EkZYL5{TjMj`jYjb<$d8>~rEu6~0GOv9_zT&om*;UwdeoRGNZe68oQ51h@EeF%~)K_8>6r=Vov1s>7B~BTXWLYRj_6W=VmjjN`{<KugRD4x{t9gz0SEo4g#a$U^T~WJo5wP}EQ$dQ^Y+dvfaCmFZhX=w~L<Qq!^wcU4>E(dYrYL_9U_7pnaw#j~;PN6?^kjop`q?@y0bEtGT(KHXpi~Tzl!tDy2KK=Q0((Xq1uo~aFy+dgm(siYF4nI7YB`6qc1eD(oXiSy8NihQuoogd_*W@FA|WQDEAu>}hJb`I1Sf{baFF}1V=J!RL}3SXz+sy2SZj$(nVtAm0ajLIU{*a)UstR?fcScq=nF7`LTz<5uBoo304pT+V*zTkhPTwst?J#28E-+C1FT%p#Y2BV+e*ZW7^N!2w>--#AwQ&{7qXP^L2)(mj9!!%ur)wkx%AxvuPa|8HnaFHqK{p`vO{E(xnvf=&Wq}Dz`UIfC9nNKbu(zQ2<R81%d|VuDzfKd&uB>iVhoHdxC2fl6^K??6JIJ|B_X8iM3b4vSo`rI(3j1V8Ltns!s*ozf$O#64V~Eeh5a^GQ|VQ19PH#pQX<-wF)Gx-KkW9**L}le(TK{tYl0f`H$&S>jw3pb8ht%KS?d3)9ylbwN3@1k@)@CCq(!5E=a)XR*J>0^2!IHKM`PuBILdi)ssOivuc}aN<n<6^5pvM9Aeg%tcktlP!IxkLjaU8N*VSzo9vE#6xCBwgOZAJTh-Qc7mvIs+CEaBxJ84Ja<p8EMuseqwBp3Lk6W<jt<j2DI0#=TdRu}*ZS&8FPGN3*Jr9-@+&j!;sLsqSWCS7a}mw9oNrIw~n@)J?DYS<SA0#!BTK3r~GL?=OWEZU7yH)eOk6VHNin|A~}KCj9wu~@@Qd6f=)2lIVu@aXyWP`M#i1|<HVwR<ji-s>9wXvmSSX>RtA9P=1HhB4i;Hf1r-VR_$r$)0NA3^0px%2FQQm0<R&z2|+Qz~>HAgoXdQVII0aDEu9cRV&Q+Nj^-9gCeW&f*?l0;ZnJ@Q<cz7*J)bo*)V(rp_l@tz(YbPUAgBzt3AI>&Oa`k7sBCEvQM_pi!<pQ7k<3!@eq)?;-kovXD*0$-L_-VWmUWXuXUa>1%W==G+35WVuL-s8iik`WE4)&2mzeQHT5FGn-s%JR<tkd;t~{{BFG%UkX3r^4R+JJL4J(G4$pYvq*hWCR00@)-PqIG`#$2vVWO7SJz?&Go_VLWaFUk*QeTMGz~vOt?sPAq04t}!+bniNHv}#A1JZgk{RJF(XRPnK5<EXIdt1w*f?Pf`0szfIABMSWN&|)Y#xcPB8+Fh9G`6wz@^H$zT-Dycg(5b-qW0cB6A*%2CGtd{X;KIkoD*~q>A=?X@qiR?&KU*C@mCVOh|p(QM3AAhxW5V>SKVG$;cZBoI;C2)ky5caImM=-WotidzjvZt_!wHPyZ1_b(YZq9jf&wd^9UoR-gaS{Kgy`#r$icl7mc!WjIX#sPRy0ZEleBa^73<4p~cqn(>prv&TMzv1)1#4;d_0ntSWjEBs8YJ*ER(ut5&G*=x#{PTol{<J2h-rSB@=z`Vgb{&@JcUn>n6ypKB0BWkWaNs5B>Uq1~;7bO@P0wT5-usJ(HcR1Z$rFBS?6rz!kR>bE`k;OBmD6KK8z;!_YxFaPYU7~bJ{EN#Hs1J4=>2jmI>q_qp64XLW1lbca$55RCcwOX%KAkJ$`qZc4Bz7)J-sEI2E8Xdx`dsHG5)@tI2NZuoTBY4co+M3(Gwg6mImnoufZ!na3y(oNdJ?^5Z*gKyfC?!>^W&%U595j1W3m198l3W})ejnH1NAo|=B`0zACs_loziZ<ano_NE*xj0Ls$7y@5>DXe3{QH=?U0aJlSTxIezsHB*jp<-W(T9)B_m{o6y!GaM7K#>Bf}nH#&w{k4z2u-ttnPC_Kq0uXn@MYk21Qseo{3l09!;2rgt(1)6zTX+1k)h(JE0*!DjGLT_EU2^w}oD;;sgJW$^ttp%EC@WH3?>+b9GI)}D+Bf>PqTRKz0UX46TA#R)b#pgg3xU^qbeGvSpa+#qbk7eAcm&ShyX*0k~-HSUxBBmkPas}WKlu%>aG<{4-?y$c~xhMN@CzS~&%9kU*RyLzFoYyx!x$V5?_J}M`r1+rc51EGtE*pPtqKUeRTyDZ5)F_Q}>P{(p5Kh?_rZ`NRvv`3e<(h8H(iKC<xHB3tPhMU-P;(ZY$b%#g;pSW=xDSMvnYC5kfijvp{HdWR+CtR=?z*JFDerS0xNK^J$+*{qf4P<Gtb{yjb+jl||rSVV1AvUM6LHoLPTx>6s>!q7vG$Y)9%{4NSCT}{Ii7KQLEP()uQXB~kpe5;POTv|a9RN5di2#TIk^miUpR{h!zDz@3mA*t7CEwu5oPJa9R^%Na@(al&23La8%hVN%+x80Kpl})Q!_ez6d{;6ZBp-*WXj$EmDX$#n7f$9Ey@)zf4Pp1siFKbf^TMrDIWtp|f8ib<*f2vIN7EBVJvG!#!1!aL6DVyXZp(m5TRlSKq9Z7mXgJ7gV<TiF?aRq=lZ=}$E!zvc)H;0DLyI`H6r6ieMJdQVEv`sZ?%fN6yzi(WEwad8sZ^DQd8Mu`61$WT!^D(C--eX5$p?cd^5cl^sA<@e1%noLkDGkwt=%xXzNYPi=igWHk_@kts(AhW3;sC3fH>7O>0$i%_wg#e{)C3_(KuzahV5q>iy`!Za#vU5WHkipSU41$;MDvx4yEGGHWL!%4igf%{TFpW2}M7di7bMThd}uFL!gJ%L5H)M*lZ|X3u2F24fQ61hzP=rA-Fi09oV0D<b#<yM8p8`5q{!c9H_0X+)J^Qqrjc6D~zbiD}*$@;*NLP#ll-KOe5U#UYRF4G!73h|0IPEdT<^5ORz|JyAp<%RVb*91`&ePtWr_UCZ1(RHkoiQL4=G%*0M`9h^yHTw5$t0Q<@BNDN4Pygb?2Gg}?@&Kj#VmCP73QFAVOGR+gt19un^>5rIRc!LC;VWbsfqpk*Z=g)*5SH)1WGzdQu7MHnHmIzYrANH$Q=r;b28!v`|EY~@JIRFgr{hDBKZ7=e^-ue=&ho70T}LxY6fP^*WwsAFnkp9h1|2w;$5I#UEiirS<D!yr>);1IJ!W=dp4<icba12`~}@C>OLMyQwl7*9<$u%1qGEPRmo%XkDCw60Fld8n3q06G*wfMm}>heSLO=h^m!=vNw7Y7xIcWpKCT$KAPrAa*)nSi*%eg=0kcgT!-Siv`ciD<FCmbRlqA(3&&uhB@*N81K4i#7brJSpfZ;b;~gZ!hk=}@d#SMADP+@2r^hkxiE^>AO0|1zPh#MkTbt<KR=Nkc^h7^DsoDj!eV4z_CZ-UQ~uaR7P;?{=Ar2LS~Tnz*56|xdySu=^%N4HrKdJ4*+iz=q)7y=6fKKBxb08m?EG{6^ciMpWz^v2Q)uDTT5jVH{3t;=B`cv$fW|*4+Hv8Uy9Mc!*5{gVJ}XVSuk?;&=eBK^>X*bSaeD+gwPAc@_{~jy@cS;zbBYX!DaSGDhh<7sW_3n2GH)nd(JOe12NX4H+(>E!@=1qlC||O9LUWga2m#O-L3&MJD<w*X1StGKJN=`+)8hAbrE2^7j8(bHILe?}Xsghrnqi__<{9Pw9?5JO{)s&SLe^Ac1cQ+&II6tb<vFV8RPKLz#0Hzkz%xXtPU$}zjD#N}pqt9vgBD-1RjHRxuMc#Khjfg_eVNck9Kwq10sMCA{|mbgSHv7^aRUWYa`KtftLmwbq8!pgE5Ub2@wQE{df-fU@Op{oN%?;S25cNQ>BEtS;%CJC!e^s6%7UZ{<uj4uS)WxqAVC-s%s~7O;{gRE)OM_{kB81V4VB@{1Po*aw5UiUM1Vps0G{nHVy_J;oXB25wdKE1RV5Rzo>pq|3-B#(-)<jKFTVT>>n|v$j6mYd^=>qXIYm_uq@}*9GZZv8pC~Ij(4&hn`lLvpG}v?xxDo%pCR?ulKwgR{-(P+okFjrO4jd!y>OehTM})#1rP6OdA(ACCm<FN)CbZcPMnU}E!7V(>a6gD132(F_)c3|zuP}!t3mV*GJtx>P&j9x+Q)?#r!zEq@V2&B*f2&5~!Ghh$#vEk^VdB+g2MV#5K*IKdwW1RRYR%5RWW%~C-req&m5<~CS+{=xue1lDZ^_3T=P?2F{oaQD2h@VFenST-MUNURTIY=#$lQi%VL#%F!F}1=dzBMr{aYcoL!lC|I^N_Eie-tKcp5H}fq$mC%=$?DZq`a-NY+&f;;|xkX4rP84u^zutokaB4P8&F(<yFRT!HE1PfgOWF?lu7$ryrP&J#zllO*XDtApFe%5baLVCB>v`HGawX-trC`TTp)@Zov3LJtSG58m}Kq_=uCN`gm7ke)?CTTIwti}KzF`+_D<m!puy859@kA=M+z5bDbnbV=G2QJT$*t-nHf2)_TbD)h->|C54_Awi)nQJ86eK!ZVPq>?lqDr#jP9TfBc+lcgYLYWZ;mJ^7QBA+!07`1XW(~_I3%5w_~gJ?L$3_gU;ve>2u`0n<Mp{-Q_?Ah3^s4zmTaN~!;sIv~+?79uJxW@Vbu?uOtXpS|&q3X4+(=gZvByshr1TSdn_;dIri1YX1UPR#6Oc58B6S1ljM9foXc!+b~?z)csb3XDPU|9btZ>9g)E<pb`hgB1(O~7l_-q%rzVM0NpWn{c*@C17GHP&n#<%_Z1fQrYZt0A5tpI1Y8(8K%~dis;1ha_P&JmXSM0?{+k2GW&wt4~qC8QkDEIO=TQmJUtd&Rs&j4Xuzm?9RaYAG~q!Of<N`-*21^ZV8f>c7)0*_P0l{UV=^Qv6sX3PF&O13pIa*7w!uT+&%;aSo>B|jg!4v^iaA*D8U~=+n4d*rP*9acz++H#`}_j-JfcinbsO&eQ7Nb>vPstPF2>5%gvF&gIkhscQX0BrASA1K%gy*a1YJa*PJU>441AtQ%IjnZ_7_K*44WqTRo!*yV%!WZ+JY8CmH+TRg^fM9SJ?gtQJA@I_464l#2xkVQ>*R2~AW3pK1649Yq!8LK#X9ozBUQP`zSX;do5P;wU`j*x_Dv+ka2%Hm0x#LL)1<M4KuFmV_DvzLWsYx@o$Uy3PHaDQHd~)xFlkF5Y;~rC6-8iTvWhg`WFq2u|b5pX`i3I`fg8P+jWW4HlCD{WIdv&xDT&2G*I>BM~f>_rGTj+})wBtVArnPMzPeSSi$;>Rej~1?o||n=(W7FHR~6Ecfz5ccmaPlEDH8NH@?F_3yiFmH@okRf-hGzBsZIEZ1`HxAYPY>=?m&5JYN(P+Hl+(00RnNpKLFMJbjq<}V!gY3a8B&?o&!^5uo}&Z`}|V2{b7-qrnd3)<KY@<6bKCGp9JIzbfpcR4-4e|P^qsx6E;pChO?73sAEm^%WcFL+e}gd<GYo2gwHab!vCcBv%CSX^T6&%*5Z0^$Q8`YbV_jf5C=$8jKjysVEJnFV@C5NEqQ2Yny1Vmm+`-j{>G*v#%9UoA$7m!M24lA~Oh*U>Nq)g-y$=TY?0oi^l*apt_WgVbt>Aftio<j0#}soy=E68d7I?{nWR2J^eL7CQHWN$@_6d&>a=1WO3t%K%rhGldOWwaR4)sQ)~XxYL|h?l=xHd9c>@AnkW-E{V}IWnM#$*0QN!_@~4}24m02a^_(;C)@aS=vH)NrXniM${a6DMJ6D&=<7=J%@5-8q)lsAyAspf*C5E$Ho>I(Q@bS(6*YcEs)P9mGVttOkSH(%_*0o5shxQ0j345(era_FJing>709AlWnMa=tF?2BVQ=gdgkdJz*K~2gQ$AkS)yJ~3uVITQN|NU)yNuREm)H{Mp+x#Ljj8`|iMjNCQwwSxHNB~Je|xSr;>giczF3}xf>E-+nl3Li^cm%}n)2GRN@AO_waVRQi*T1IaJ{j%#*qWOl4H-i?JFNChSq^emX@jeHgPM*z0k&(WmdfRQ**Ie!`NW=)P8R~hIW_!_^pq^+r`5opTDYhD`N*`8$@0o+p1<h{m@f$5L{;jn@XCsaf4gr<zc~^vhHXtc_Ba58n<P~kM=ozZ|C-Wvu5+lF!wkmG)yT?9N0C=%>;W*ilpP9Su7_|h#5QU+*>+!zTM9TOY{pkWU<OLr6?whpR*UDV?nRZ+9>}#$NnZA=vR|UXkneWiDp+%5;tt9B$>v^{@$iY=G0$Q(eE)LX1J02n)RNcu@Z^Pfcam2#lahoZ|v7ZXIM3Snbv4gpjGKI2EtZf>PdR&**JJUBL=uq+#Tm>&UMP8PySu(U`b0@TnA|#^!GgOV7#p<*}_eYi%tA2uHplU#CrI`54Ez75zNlV9QQ^keF^hfGJ<^2Db8$cPH*!?5clu>@+kjG*|{oPFH2L$vdG*O!E_eLzcvo<mvrXpMTdxP!=pRP*~cR#Q=2<C;JzL|0@T`tZNnuqbFSq{UGsBHjJ_;TbwMKibP1isXjKjOWK=s87_Urmf1*H67JsnyX%a&b%#-!RDhYg*jb{yp%65}jBz|5AN+=hlNiQ@Iv*oeBPB=P{&cG)ELI~7`7Y~}_f*{@Hm(poK$iNZY_NOw6j6a=F#6tRveTWw?J;Arq?W(-va>uN;(KHk8eFPdN3l>mz5_q6PhFbo;K6Bix;daF`$CMv=0s%{zyHx=fpCL=ccqR&w^VI&-kOa`rkkImRbJ2}31DDBvA<PP?+J`dDp@~GbuK0gWQP9Le6lI&?2?EL}!RRR5U0t+P#|diO0VT^lD{4~66j}sMK`ZqJ)(}?Rb!hdWEawu^EyFa}P#$4ybMzhfB)_D;Y)Qg3frI%UKeAIqKx&@=<u<+<SMXjt$bAC+7$h1s$&X+@nBR~!Xb60|1)s!Me2>Gj>+S$J(oK=<v3=?khE&Lx2Zv9mSBNU`($oNcEtE7P_7Coml(QG&&%j~2VLViO(YAt?2r?9QPy_M!`U}B^8hm$v*)!rVELB$Td2;cYf^Z|<O24errSB6CFFOC2P+y4cp3OuV3&g+qjYGv>ujjcJ9#PddtVJ}At0u|oSkuC*!o375I_LT-nqZfAoDQo?DlLR13aU?duY_?seo#X64)b)hHWQ~!hKAU^?jT?*asVQ+H7PrNrx{DTmkM5LOy9Mb^{RQ*Qjp77Fz7b5l+UbwlBwo?<za8F!56q3ql9cApPqj6_ka`q*9*P4VSiQ?nbmvpEZX>iqst?h3FpvP;tA$8Z641sV@OiK-P`V&o+>rMDvLcQK1c95LOqlUgKVD;k;-OOGA*;C-T7m3w_At2Y({B&mNl!0cwMaF=@71NIjRPim2ge02M0lT(Pb^8uKj<putSuKTapq;;pn~=>MHr<pYMN~oEXV!1Yogi0}En}zgamb^E-rq(+Pgg^bzi)tM1gjo{t8)>+Z!2qjcZI1E(cR3?GEz(sK99MQ2fZkZ#2JmYcAF0VGm>;>b8!sw@DO0uNoP^+=Wx94>1GZhEK92pEfJO{p7$M+7Vu`{(WjJ!^YQ!T3DD?I*t1n(g$`aPGvfP<cPg0C=&34mMO|CU*EBeob8p$|?b@C!J*;&oJqQ+<);0YiZ7p5kh#g0`Y>f4th#w?m9nY`)Fj<h0MK4V(oFTWJetJR$i+wn+&+@A7m7<V<ZRCfO_+Yx57Gm*=H1yKEdJvq)Py2G+$o;UI1JG6BqT3wSB`I!4LqJ{=kL1p|epD=5LVDMk!pVAA@WFrN4*~QON}jGYljjT6^tcA3!OxF2)XBgTumTwoE<?lZartfjn@j2%aCCH3UJnj8f+wrhySid{*%T?KJ}3P=phot|A^`lpzp@#>Q0=Dv%XIkP<yuBS9%X(GbeuKpYV$x)*OM3vQ4>0^P4gCM+Q?VryFip(+X=A;nn^2H8dtY(|F(C#BbZHWA{9315B62)>pv0ej(95f@_}&KWkL%0n;+KYXv??yh{xLa5`AG{b!OL*=-A=AMCSL}2^CsAO0symt|(h)H~56`c&R-+>(asYYQOv3vfKlG|iR%K{gIkTAI~)6l@6!-Op+;#mkb5sS-XpFeJeU~piZn{%RY=9nPeXev-LZZ{35511>P?L~tpHZbDPd|a3v7#>Cln);pa36#0wgUEv|F%k^|5GPKI=krl!J4CQw-a_z-H$sq?WEeZv%T<=J1ObEFs1h70Zvr6#gycw)29sP;Yf`vql8dx)W=yIi>6ef!4Y`x+Ut~ki0Nig}>_Y()>Pf4%lQ&R2XXKt?G-ADWX$zlT^|N%G*+B3>?E$Q+-3-n#k|o_zvDyhG010Ql1hNxuFq4V7ZSETN_mRf#bo-~*TuA-UM8Q~3^K}%>FbCLY|G}}^wfddmX7;f6zpfdo^`FYh#;z!tv~X}N;f(>dTsVm{2xguO?9>9CP{!`O?kN}g${wcv)>6&i4h0;6zBo{=|FNglWI6<LDR59A+QV8)ZvyyiD6Se0RWWnP8GZHD&4USDQxsATu&04GBF>=pS8U*A#~0egQ26e-t(%$*2ZZDs!)^CsNnppyEekMcE5p5|zDa_ku^NV9b;_fTAP(R`23Z0=?-p$Tv2Y937GVBf#u6o+dc}L5qq!ud(SkGlM^@$K`XWzG7{sQf`QU(0W!+VYmgBxBhG;9?P@`kbT*6+7GxXNk$m2H2`hHsn+Zqz1{U0w1B6ISW0zR|udpkcDx~K5FMLa)8E7F1iPyerF2~4DU%wb#KTUM`)v6HqUzbRE6rPJWxPR^ay5-f<Aoo7#JIX3)sR^=T%bKQ-6A?_Rzrm%kUE>+$d0gy#{^ag5H(t}aR7p8QmZYfxyoga*C<J7k<p(tIQflP`G$*@6QH3Fig92=YKWJHO{$?Cz53?<cFdC&Dp2`E!DVR129Ota8X%T9TfSV%rMG9h@CUZGB0m;j3?P}d;u(Jkq1wY(y;*K5GrB0k@*2;%?cVJHxLWX1_jJ=yJ09&+GN@JXIm!*L{CLjlf}C(^T=V~}95AjQxUCb-#^#<9s$<uRbAL4?SbAZu(&HEX%OIdBQu#f@;T@@5fXC6~=-;eeQkTNQx<6F0eafr2o(bkq4(?Z{h16T}s%Hiu@h9Vh}%-qfpxBeyeONCDVbp_8#dT}j!E{%24ehfFXAPcT3rX*2dvr&Y1{DnD0Ip=U0{*yoG51%lNpnde9W#`T7!$y#E4W)YwLCl=0$c7P=TR8}@Vc3-z*R?b+~eJ-JO43yU;52z=}B96{bR9U@y4rLixtcH7emi+Ne+TMmKJRGY3*aY96Se_b6;eg!&@CGpK5zXMY2{>X-sqtM@{kaX3Tiv-+!vCIFNU1>L>kcA12%YZ+K6GLe!*=3WI4ps0P@dY#UG^B)p`t$(X)@l^Yr@e5<t+`XFw)-2z&ri(V>6t`0)euZ(CX8ln;;Lch?#rl4~q(Oc+|QBHXysr^~sUr1y2>nE65~8Y!`=wu^QxN|N1A0t#~V>1NAj5YbP_=3#1AG1@35(=9e}@OhT@I&Y`-{6*K3GD~o}YjWiemtnqxLX`Wy7S)o3sAISt9^yb*(@^yW{g`6-$OauG93$!n@&rJ7YI%KL7!BsBsEsKjLNSc^`)JE!D=O}_o`;qn27z_T|>F^Ss+{`hUASg3S8#xJp>k*E@(>}MLsivy*rzMV(OL0)9QW~cCy47WYYbBR+qp(P-fmKnr>|ixA5=(j1znP_4J&?2lK}RfQRL=UR3V(V<-O-;n1i{{v{lPLK%}Dv-RYjF%fv`!05Z-WLCIP~fZ<UzEP8u_iS;IkX>Px~zOhw|UG#Ok8K;+x9X@doIG7|@j1G!}zf?!0nxS$5Mbvz81m~08QGekS)i@*w}s*TCgGfgu&W|jl1FoNn#8b-DQ1@Vp|wETt6f#Y2xGen7e;~-$*dNyHW1GDp+3$yPhyH!uP4Tt-pDan%cZAl7&i5Aco0|V2ouJE8H7Ixl5{*PPW6sl1JQ}4)y^=v8C-#bF>rzl$r9r|7XzBu83cVSo)T%f~rk^%yG#EfB7HEK+jdsP5XWz^X+4W&t4M#3ROTc12p;AR$Q1>3hUipKA%y#~jVhIk_rBN{F%?U>npspT4A<|hp$O}$o)g7KOIh=K*yD-T3AOu|)g&2jYAy>?~+`}YMjN)>4qC)as7EbK=ALwX!xG%e%<LbzgeWO#-X|CBpyv=8(JaU^+|L+<g>g!34?EhU^~NSkZmM~{Q8$A28`gvV%HE?0S9=n><UiA<>3`PE7>UPv&DN!*|9p*6a6e_;!b)6<6^?8^lz!Fr3)azTG8m(it0KE!z{O{Iu(Y@<H0mp1#Co@b-q?1BOy>)p~#{8*0{^Kwz54U~U|4yC{}c=33O1h5gdPDl=0yo7}X5Cn1IC=46N2{``K5}C-f#TOB?y~geY-4hqWvu=!g%XOgBK=u?G&98okBZM7`M~xmq^-!+BlB4x5h}#Z5xZ2+01qcDgT;?_lu1M$;%V%*~E+L7WM;YsIke*`RD(Lh?OTw{x7Y4IN#m0B$q-ruAqO5TrI0vRuFO~?K@w(6HDvE;poziKn^*~yB>IdTr5jeK#q4v13UUTRejdi<XvM7{QtRiB8L6c<Af~pT=+iHnxp~l8fSq8##HTX35>jW?1&!m`8cf;&F271gt#7pv#q#j<?xD>j=RWR-CW-3+RW4;e$)QP_-FLEY4ft4W&xhOHT_ucJuHu15dceYWUw!XPlad;fdzMydno<3{~R*!1U;LAW~oIYrk+R^!f25}B@MZpYVi5%**_+Egxf66*a1dr+uw3(_>HUB{(_X;FVcD5WAjDZK7Cjd7lMMMBb07C%7FdYDf%A`45u(X3E$kz!HZxCB`Ob*xpBE$<}5(dkP<m0(7>-z{+;~{C3H8><eMQ{>%2tP5yp_d0g8ay{^Fi8hOg)G$$h{qP@E%8v_YhfYpFsBV)04$w6VG@HA!e1CAMCfAba9~(z21P;vodW^QksvI>Jk}n_c@Gy0Asb5&RtCTkd>lVvu7jMB9CdRNd?y5s*wV-39(Eieh)`k+ADveG?SkjzR8x!#S4_{a(=p}{>XM?U<3zYvBAlUa0bKY7zzRT)46+Eyh*kI{uezPk#d8SdALs~^!{xIWrwJpxe%OXZ`d3cyA|JXjf5~%d;tQlF(0P;31j=a1H<dCpCQ~sOWP$Chu{Fjs2BD0AK*Jb>tZLE$iCS?A3kpO*9wZ|z_VGtXOdXc3{q~SN=-TwUX79uxrVtS$BXlgxJI8bkv;``nieWdWtfK(`E+C3I`oi?bd_!7*IJCqX;(;W5uk_NDmHQ+yq2YP^NiB>qjT$Z?zvt#i!KWw;hBU8TYcIg0PY1S><gO^V%`RQ`*;}%$g2958AiB@ZxSt>}Ms5}El#;xlsov(iJzxu`O&<cU-!3_hIF$)yHEH;lwVU=%>Lms6Hp|3neqYf=Zd2dScpMqeq-VXv7OaZ)anOSh{&ZHZ#!6Ac9#DkRu`I;pB&{FcoF$q(;Q9t!_fVb0hJC`9`Nul%hqE#g*)Ws-hL%SW;RRUaUpvyA)ZRq$b-&KuDSgMsLmzu=Xb%5?I5Jn=;$ch<F9WQg1BLLf)_=v-#4{T_nQbaWj`$td%wNV&3X+@zJ=K5%*-v=Y30A0p4wf@{C*wkJDUkhOY8I|#fqs6*G%z$&b+H*u<cAUjv;FG|!g18y9J{qjJ?b&5@kY7HGEK`0ZeD;5h_N8n`HIvq97vcsA=gnm7x=*t6+jf2q2o%F6~aK>NfdgdImF%tHf~EpO!)=FbZV21I3>o%zvpAUX3y`9iU#~LN*$NtKzsvsF8f-f$+wfqO-Loqf%@h7Q4b%oE;|`45;AG)rZI7km3`2JUJz)>BN>zPFh|jqlj8tP<NyR-k#*$vQPQxmq^RYf5;P8yy{B%aYhMB0RnkYR|G&n$aZ$M{JNg3I_eG7+vV#vKMjAoW#&dL%I?%zX2(Gxo5hOUM+tM^oCp=#8Rz}SrXWh}g_q!n)hMo*62XAc%F8MNmE)Bs5_J4v+sB%>h7F_d2bA-aMyi2=T3W2V)m@r$v31EWbjYbq*>R-hWGl7WL=ulP}V2H|qv3cnOV~A6gbjv0f5gG-Wq2VbzWsYA%^3f-FsnE(R4e5kbJ$sTk_fQK>q+~XvLR-IDDNqQSF2j1!mY*E)J%(&d!oSNuF3uT)#`&l08*bnDG2D+p1nPU^nVuO@AkYrS!Nf3w4ZN^x1=)%Q&-)ZnKQlhXo~fO#R^u47px@WK#9T2*>mceuSeK2{$I!EB$<hMU+gM6tGg-iy=OLi8^=b{Lfn%0Lsh?{#Hix8)K8>*XX+dA+NUHWXBQ)HTR9KhxOtG1!8L|W-WKU2PBZL~??HPm2#822wdI7<&;K4Ul@aEq8dB6e27+LfImy|WyZyLYZl`;sV=;m@XAK=G}4Om{7NQ|+q{DK%J5si1Y1C%fT#?nG4Ae9>dVsntAz&a8I@CQRxP4*~M{A4IHl`kU_*_+6yVmzl5fJg#qH~=*OHvpoPa}L5`FW9%d_Ijp&mJUekanK5R&NWA(q74V*G|L74{~DXYCgy{DP_$t@SixKovWgchJ{YJ%^7yyzUN3cB38<hxQk{IC4k$0lZt-yzVUE=q95?@s^KUNRw>aMnXSt5u;|ne-b4^>9-tULO1Sk!z%OBX49SUGeUd5U}-*3^D;2HIjhYH;7@|{$h>zv1zm<Byk$Wz2%{(T>8IM5ddIGZ{5HmN>tE;^+K{3rM_YeM83i$rcZ2mV@C&2W6rl_LH%kQxGY4YoNitwL&QH!s{MnFxXIsG&BSENejs0bwZ2A%hSh#7TP6&}hm;(lA3LGE$ftg<%d)>GIRv6I8EPtcV60s<+6znoe%T7IYoDKo7bLn`j5`Mgu!y_#e+K7E^2GU1l1xTt*@GN&Q8S7#_6nyDM(Z#p!o!vQ&ifvDj3D*mQzVW$4-`P0kL`RS9dsd5}6CsE|gJm!eI3*)|Ao@y?Fq6BD&!3y1Bg{xosliuxU>-Lb+|J-kO1GL2nQK@3nZBs*i66oOP7wh}J_0?(q%>sVnY2@!S4atc<|teRLtE{PC+qX7XFB3{UfJ#e%J^aHci;HQMN$7hm}q#OpA=@uU|f4(JT0NYALQW8^%AKecI>Ty)E3turLg5)TDG3BV=oOACcbd#-XAXqq)YH}^s_+d27B0Lwvq$a~5dYCP)W|z{sBq#Es|F&fUGXX-w;L_tFNSxG4B4YFKvzZQ(h`!s{ih95o%OHsyI{jh;1!-By!xN?~ewL}C8pK65-2^U(W27YQPlMM{?~lXfQ@jO|!6LMO|IxI*&@jo3reArH2_6t4=F`QEN!+ktrbnVt5@yszN(LWo8<1N;-ID=kxG;J4BAZ-p>RJ`~nsch$>yH75BEzybJ%0LpAYttdOoyq!r@;zqQ{aqO2Se^Cr;U9oW=agr18l%-huqHk&GAMprPz`21&PdOKnA5j5V8~gf)KF~uNg*yS|GSVn0zlQM|yBfl8uUen_0}a#D<c&Qdq&Sgl4*Ugb$x}XxgKtXG~$JYAViTdm1Ar^B{r>e^2FEawB{+MXgMV3cOxiB^|`a8^k_NmEKhyEhtftuJe`e_w#B1JUvVM_vd1{9z@DUc_p_Y^d-c)0P4`t2k&SsbAlXLL@Mn0L=RcNE$X<yG$*&Nr^Lo7Ua?|<7fjGtovhk>I6S6d`1d9jPH&<1vYhW1!=d>Nb~%W{C}`Q(;Ud7TxP`^l?>aMt*}w>hX$d4}4sXZ9$eSu%O0H<BOs5dG_m6!hEo@f|lyktMGiI5X9~%ebIB3skL##rnv$w*fen8`R`1&y9U|!k+%hle-lj-y1sgbF10y)hB){D^i5qI;z1<X=E{P6E4v4%i3MaT>d;0HblWR4gi8w`8tG_@S}fmGt{7Nf5Lmdqysz$PJ0BwhY02Cg5t<SXoq)N%WP4qn9w$p0#jycRQ^AyQ6K7_SRtD||WQtU8<|8m~;_u0i-LFy6sOf1apf)1yHl9$-)oLGup?p)^H@mnIJ{h|g}^yg?_*5c@JOR!P{PF0ix+)DYcIgDJph8i6C%c%4Swgc-=Wp;_n8Bx>)EjI)b4wZ%o0il~29lRs`WeNIb|dw!m!V`2WwdVL_G@rChLL199#L3GC-yP1{%V7!x)n++gXU0Vmt<s#~SB|Oy}=-NCy<sE2t<<9XV<B@XXd2=`BUc=4QB?YWDC%8pYxc`FF?<^b=@d{ziPnbmk0}utgDRJ<N`4%oe#o0xz5Q4fCT>E+gptYxGSN4LdJWqBua;8%Cx=6tax)@dXKzsswz)n-u>)V)^J!sI*!qV;ob+8eYI#KdH<~RV5H$g3Fhu?d6VU}pQfoJ-WPvn9*5C6-3ncer{+2&S+sN4(}BhTmCIrxTOHG)=U<W!&gvx{e;HZ!j3`qQ7fKb;xAPqL;A7&aAK92ZT65eL-G0s7DkCOZIYh}#$dSg>I255Qs%8ySIb9T<+Ln+5Q{O*)%kk-4tTw3waqya1W9msWOfZc36XSKA$>{~!H_5_JMY0y_eb1SU9zs>-ZGOg(0Z9N{LVnTn?^ljXXL=VHs2r>a_<4LFF(8pJ4EtEz`{OZkY!O<x(@c;=XhHKsvSkmy*LR>5E}7))z4M&ikNV*xYR8xa{rXErfo6i;7y(-Hj-tLH9AJ(nXYIK94+^yVR_3}RS@i5Mor@qlx8{$rvtlTP=TC;QHkl9Xt4`~(X3t*R4){K-wvQ_h^6AtHK0Wej5q4}}7eYy$@o2@;7&0Z3N@+4U#fZ3hPt<TkM2ItB;VN)8+#k(UlE8v;jX&;($xF;VH%m{Ceon$e|@;T<%RIn$O*=R%R0KnQyho8#ySClFR3<UmX^iJi!an4~Aqgg8}1<`n=WoCRntj5T5`*`pevllDq1UHRDBf5!s~7!2v^v=Sf@%F~UBX(2uoWOUR2N~N{npJ5uD_vyVKTRucsAmVr`{l#-aPyhnN0oYn#sD3Ga1RxF#jsc?CFQrtmOSUB|uY&|fqnB5jHu5>E1PKosT>r0<QW!_AG^v#JN<1ABA`3j2&^hUx(td>KN^&}Y@K7ZT8qsXY0KtIB0`J(!KdYy^J2~f^v%Htn!E~o5RqHfFvo&r<_)f6(C#Zw8687k;{09jR5{CLXsxtbA8+k&q_H(%_6+Ow;#(@eA!^DmYeB!?w%mxav6C%kv)CRV}RKS3UgM<bSQ9~j~g-j?Q0RtF-NYz?Ap}~QGtZ_c3*kTAsguYg`gDKU>0S*4U;Yv~T5>$XpcucR<(u`Ev@Zhk30|!L^#8Tgj>(e+Xl~$4>fPil#F^!-)86GG=NTBbm$P;$L3nUyl=Z641O?&7Bw)$&%Jp+S_WVAPa-#S$ytX+X}I<!~9iD{%1SMQ9=n^AtzgB2MwXSA)gLqTcQ;Wh0;j{fzj@>DW)%){Ymqm4@iM{2AM4b7xw?u+uCFJvmr)3USfRA8#dJ$+r@y-Ou29e(8Ysq_rpr7NFw!&OZ03t&+dRm=8@EXf|}bmpUCn5++YJ^Bo^j<u|PgilylpMA6>@*?^;3*<5l`Zq<#n>6SGwYT|rf$rObUQG_Vw7lt<@ku*iCgTvLZ@P#^IX5WdWpJoUTWNZ8_*EVzS%0{S#1DObD3!*t!>i^d^pQWQ!OZK2Zp(PjeK=R^6wxv!G^48*5u-6I9y&W!w4^e+KB>L!G8)gri)n55()8J$t;ln-csy~vkhb+kRnG5B=*<^>X^NzZ6Bg|fi>|m>5(xv@BhTU@5-8+K-%a{z`#4c2sHE+TJ?V?K(&t)(4oBUEyveRJ@`^pyhvntY{C`)cik&IF$CxMhbY|>4V8xoVB|DZD`{n!`bp12=<cP6x4BhTk>hNCw_i&9MsW5)k>CH-#KVZ9#9V_^*&3sf;rWoVIjAKc1#(@vx!2CGKT^m7J<P^fNcC$jM=j{s>({0S4C3*M)B&k1_aX1-v0iSai7=7EpTy;jt4~!BsN@Et&7Ws;9MJK_5W+RCn9aqls<zJWkWm%eXT`(CoW!KBD=Q<VC(<NG;E|Z5<RaJGzrr@SUjU~ab+JhH+tK_iLlG7NcElE$nz&Hh$p)elQr8z<rIX+LlkGgriHE1QL&((Qxk;``-yQS*!EljLbEDtt_Vb9lAvQ~RfDq#P!s~>r{hvoZwT;B)2mv3_+J9?W!=o<9gxwA&go7lMWEdHKW`p9~F?(l>fls=RB_c$v3@v=#dZa&vHdKN1?+-HuqYY`9?HVzmC2yjkXkU8?7s!z`GV6i_q9O{#X=8JuDAGLIyS#Rt+B2xECeRB6>Ys;{avBVc$tUo~*T{95LjyjDP2LK7zU?PuNUg%raL`;v*L0EXQ2($bECY_rQRdg=PpmSAU9=XUIte<YqN)B0I#l?YrQdHRLc2d{*-na8~mS|m$iVcj5h$>?_!}`gxa+vD6vL{b4*K7)$J~f?X?9ym)dPH(;R{MlZg~ny^sbp$p_381!$<Xq!OF25r^?E^N>SE$lE^IVYvhuHq>uYksSVTXONLZo;T3S^n{n|fuXDA#|%@G_m%8zAq4Dv<#kbH;D)jEb#Mx`2aL_}g5Ow^3Qh#Foj(U$@n^{Mm|F!VoWsGv6{opW9?H?e&CIukc+0_(HxV#em{WDkFnoMatN?B2W6A;r*U{~8N>6wgb>db~JmZ-QPXS91HTd}N%8U8?9Wobw}}@kI~z`rv%7(pKfH(9VA<%{*DDF?JhCS~68<uYb$g;W<A~@To&wi52OcLgA99^*qs_#3a)4(pJNUdpdU|=Pa>5U9u0|+INec6j7I|Pa0H`FPi><VdM`>{wnQ>Yu$vz6<>7L27l<P_swLP=+z0iH=lEly=5d521bKit}53cjSP9(<Y?L1E5STjZ{WFxcXpO@c20)r=5mU<lu@0NYc67&++aaTOE6cKeSJzG+{u?Kn&Xv+qMWVN-#nnbzR;+Ot{PxNL&M{+3MZ>XtP*o~R)H3-EuQr%%Zi)LW@9yFWn@&ES7~4crFoR50eX1BA<(zy;J0j1QMsBEnhtM%U_cBbVi?Ra3IeOgxx67~4bdU7p&_m6h}Jmh;Q@pJ$?4&`o|$Ffgb<TFoFrQCk&!X8n9&jKKn7O8=ypu`v1!f6CnuA9KZ$YzIXQ{1{Y1+6lPvRJ*L7VN)h=`JPLn4hR)`bJsAo}<>%#S{nf1iFDeA)2P4(4znoL}Ff!O77RaI4zXk94iEb3(&D4`z4fv`zWpllMWT2ToV+nN@YvrS{0$t7kjqaqcts-mj4s+Le~QL2hUK?>EJ{8SXGY8jZylfbMiF6N4)t@)69crYJ@2d(9KKou>lw2r7rQ<Io8x^070Q&E0+&=ej}w=^^Gc)(4TZ8*=056UtRD0}W>tq?nHkFqWmIdRh)4u@(xU7BtJI7%&$g8BJbacr6Le^c`3?rl@55ZZ5Yx|9<2hxC6+Zw(=o@kY-zmZA&^{)-qt7hSdYwj9OQWU*1E%p+xmE-V*Nzu$TR-@_)3{=bM?sH1*fbgw;2hA-``^l62Ux&)(#?oubC`LMZ{+KXDPd6H(9Xe1mzzo*laWVE7Y>svJX`1tAJouH7gEC3z>l(eWsm20KRCV&FNKmaTv5=%ug@jy?Ll4B3F<4cuGP$Z>jl!PhAj3NvS07xJJ000mO0F6Tw9SmVTke<AK02&`uNFqWyl7*=pw}>O*y#C~5Tu+4+5r3@m?_&v!oCI+d*F6~dxC*%WER%+cyJ1-M#;xkH4h$I-vJqAqP3H<RFNI^$Gsq=9;WX(96WvV!VqQOG3E}I*Wp=Kg+LW{Hy9*-b1<wyq_|pOG+YJvE&PU+dIb)BQKn9<%^`danJ6`)JMl9Pq_+fJUm%g5o5ZD7-<VvdFUMV-=dDg@^tYhYX?xjwyX?gx!%6<!ZD;LgEfQ<JU{btX#fS?N+WOq&HM2ox8A#{G~G)T_{U$8Ld2eX>(%Kjr3kGty{A_?0*&(o!&lH{gBhF^@O3Z6H8*yTEJ8mjI4)UkPAi@N?)0D2#VD5MIsu;4LmoNAZQ0x2(v?3x_NryZAWTMLx=AjmD{Wu+~GO|=0HlG|m_Kj#3&P-l|CHsNmoFxpinmCaUe*-CX2Mi{bwV9p=LRHAW)u_c<Cv#%)Q2HSk!JVbS=O+M2PZTcDF9yV4Gvso9466?9{+g{iSOONq1&-Tu!Vx)~ra>ok0GJUr)@i<5!r1(bPMI8%82u?P968qLWS;K?B`Gj9o8Jl8(pUX`hKU{`)eEunRU>SOuq8g;_J%i(7_NseY(cxeUb7tAUg6SHF`2f!45m39Ow9;OzlyEyqd3H*qNZTrQWcMciF?KwoBQhW+hMV<Fkz{>M3XR3F3rVd&VHTHI;0d6EsQY8sZUFs}8YepGxGQ2)g=v4_IC!K2C8$a)`*0GqYCc@4>1sa2!WdZ|xit+}Ludq8@IaaePo7{Dc4P7NWEd=+RIeB5`vk2*#dlywt@25S+wr#tdtC!t8HWCZ<C&C0XZT&a{Rk^%jtS5ZhYG!Wh7qsb0En%JsCFjqyv3x#<fIel661+)KO_ZV26H)`@W^da+D6tua=D&1ud7>A@Qk%9=_aGf18&!wH8*M9hDDI(oD2Z3<Nc+J?q<)V`#_!m@ZrQ;#t3%U()K~lz}y9FJK^e(&#79nArk+FQAUlPk^FpkjCV=VD?EV}-SJRjc?driWmi@Nu?+YiT{gyb9*E0XAVUnRGwt({TLqAz2|p$}wt4Ipr&b(WA-y~%o+aW<HxEI4CX15AV&O3xv`oOyIuxDZrb+dD^72e=QUC!4g8HqWYG_Zf(tgNR?HTF%6sgVAio^K<+v#&dUTLzOY$4V=l`sz$b(T$sBM4^b4wzj5yhb-k;6fj|RZ}KwRvj>q8r=NcG>stggyC3v90j6R10|jNYvRa!Cs6G;B1`zdS?|E7m#$O;H>$^4D#=bnbzwt=fyDdGllWpy2x^@^H2KR9d+!EfsmAi<4xkO7P%s*P!TnIJPIAdx`mQl}_l>Jty^(VMV!@p&>V6d}aP@U;<YKjt+gOs$IN){f0o?@UQhUY?!Ss{E=OrT84>3sSI=$k$mzn=6))0Z}&+NZz6XyDer9S5MCxgO?M^>D87BYzpWLl!Wwa{wE{$BNT$GyXmA_diS-tg59*N&LNjI@>9#O+Mnj@i2<t=(l@hEI|J-df9c07F>aRL|@oF1>=?l7Xu?D%f>0GbzzD`xQGZ{ed#wNT>5Xw0=qj#|J-dNs-b>0&$(2C2=}N^frs_7Y1{_1naDB3CmbT-WcM7*V)CaGgBT$fA~j7pT(EL#m*Y<4?&(>zb!K?53BXVo3*`?&5-TsGTnv%yFx$QfZzos!V}Wr8}NS+pH=%y0OE{#E-P*GqGLFl3(xVx%6t!BL+Xt9MCC{B1<F_h;WD!^*lGi}x@0WY3WJJR8(V!)G>C^vLQ@9S-&<~d(vYE`la5WPW^xwu=?^lDAV;Ty1ZD;|RhwUaNgx$G3`vX>s`?>;o}~tmo|MI{GKYkys8}9Ck(9_Pd|i}V*C>W}*MeRV6(l`3+ZFN?=Rld`V}3{w9zvWSh9rLykbR<(%~yRq(x2*BNm5Ofi9*i3)O*<6C}g)1;vTOQFBpuBb{6sHc4GBDO7GnuG{!-A==vw^b~hkSc2b}VLA<bsX?fF;_(mRDF4`g@A)UVOUX|>Cf#<~|W24j;N1jqj1izvj#3F1A?*9n<TSq*0dp1ZkHG<{v5c^IrXsDHA8GUZzgJ1mSCC}{E=q_4wY9(i=d(My<tUQs)zt62}ty6UxXZd;>rL*{tJ6M%LTB3w%WMTyjIWGNYmgI>HH}gk<D%_)kZJPXEIWlKI7(se6{XeyW3jHBx``1}Li>BSHC$~SU=MeEGor=|@^V_f+85+P!OZ)uLI>Z7_R5UbXebsxx(fbK`;0xW<F%p4_l>tQ(mE>xzxUvwjEC4-evzLWdM^}qP(rkaytRA!UUG1NGM<)?0#XEEI=ElK_c-*g{vTV2-60K`N!A3bmo3LKo0x%ud-hLs^)V49Q<VCF?uYo5-<75oX-mL~qnz83SHJ=9+aUWK6cFQy=duc5qn*s`2_8ct6?5srjz`_n~4aqhfI!Ax&xX$etf*g||hlqA&<t2Pw4i{Gfi}i}-Pl{geFdI@}K~G_cWUS55JLj~VxYKI_td-pc1#$P+HkS50Rh`L*LxAj03WR2^Q2Ynly_Nl-D=+5~Y^9v<=Uvv<D85F8$FP2zn@|)BauNY-XB-0LHTalb4Fo*!IGlhygX;e#8Ift9O)`v0yntpX*72h^NuA#WE5xZHWf6Xb7l|JXix;y*th7x_>NfG9ZorVj7FchHd#%Tiug4cTsz5Nb%<XPlxZ$Zn8urQDmL4=`Z3aY*IwW9x_IZ-8-2Q>^i;Qfnx+|>WwmzXVB-(w^oJl#mpCLS>XUaLz38^i`0qu5=3@9tnurjk4@CEbB83r`^OmG;|w`M>docq)cE)&hgro%uL1+DHTn}Rx3>bDbxn>1qid#dKO#s>qi{!&@z1!;5{mc(fZSB{+OARF2-$@J?)$3nDy@SlY@Yw8pk0ARDz)VdZ@XKAF4qoLRxz>PjV_5^5(oeF2cPNyQNNnIt9l^rlVY|vAyM=&2)Ev@d|l5^O{Df<Z!2f2eAAu77TjOCiEb40=j`3Qq72S!5jq)B%NX>Z9~>Cu94EI5Z}DB881OX2;+P{1;mouTUCerV1#!e_UN=2kH*bhS*t4e}CJM6Rh|#cM52Bt6L^lzeXZrA>F#5p#f#oSy};QYgn&18hFoeUsu4YN)x1)j(|cR!DJ}dG=F4f2c6F%iWUtAsI$1`hqRMcXj5+8%qd@619I~V+iHu#ag9Jy!7q%*!Rv(9a&%`4Z$aV*ce-Awfk^Qu+&9YUe4jbOX{^LDj-Cl#v6uMlNf_@wA?XZ2|o@zZ=+18O*>UKVHps6b^Qc3IOZ}>Le5GMH7tqbC8WQ|N_IM837eurW*9RLSBcmCV)7mK0z7UW>|%pQ&;)gX?+`+kqeWc_K63&K(|Dbb?&VJ7hRj@5o;M0J?d41(_*LLSg+i`VtdW9*S3k?!Rdg}i3(RRWvfvS7?-^S-jfRnRuZP2_XW)$J(R>t0TCg&O#Muu`i_-T+^r95TS(?s0(8|`MRk7k6#!5c64y81UHo*s4aPa_ZtOATaNXxN=sfA(uuiAi#pS8z#RSZ%8>9Al})hylw@XXe<Gj0o9O63ORsD!JD!@)YTtkVhR2$JUgTnYoxo`7g%9Ea=3H&U#$d<nu35ki^qV?07Vjf^kW)5(g^1V7pqpyGDhiyUEMLp(Rzy)QH`ACt$yy9fYjSnU&>d)-5L(5{*Cab!evcq~T83>M&e*_%+L!K2=M@_Nj-fR1Uw$PfVm;2MQduamZFP6WCRC3(L!5j?B2xI@tpVMt!uyFuvu{1sK^&Z3zGVQ=^CUXcixQI{AJ>6m8xMP!%7R!I2hP^Pjkf8YFIvqAS)l7o>%KNFx8sQb~Pe%At<K}At@F|-LWzf6bDDGlZ@23h^Afk6jILH`JtrUa_{8HVHtqz&)Ya^T5{*Y?Hma6aP5KY2e779)s$6}H;S-7&CBF5qy?q#SE12d*~6xkI>%M?_PW(`mdJR5%S-fl7G&A-y*le8JzW-p7woo;y$y4na-S9Ge-Y#YbEPA;&fSwMg^z5yr4~3*Nt@WFjpOz;rj3FJ3*VI?nwcL7)>fJGk;`AdVpTbM%E*iC|A^Fq1I&JHk8=j0RYLyk#HWie8C^hEJ!iYrJX}q75-L1i_X4p%tsl1&kv~hk|Z^&K~1nu&Wl4jG;C>w|6L##G6KcLKfXhFgQ+=xTo9r1$;#}ngP3V3u}&*d1`_L)Kse_ONTIoW8OdYF>Y4>BotDSCc1x%@%rp9N+1r;(0@>PbRjv(;EUD|a=b!R0$bt0rbq&DI-%GsY6d{mG*dyu(32=L+#%@I?wK0S_A(`6O??1t5{@-%?&FFJzQq8Ox)l_UZjv=80s?lF&SPpz`G<Z$TW&=5m=OOSvuYPskw4yoU#~W+twj#*)`X!Aqh|qsOz(-f?f@7C04hmr6gn;zbXf!rp!$~MaZt)!Y$#wguG>_75V`s~g(KWTbCQzQ@p3cyA}=LTQu<aoWj@84VKD)^?aIJ?l$=M3PHQJ_L=V<i>!xuhC4^6Ra+BPeTGpudD~sfub0dtc8zeJ|hfayBk3nw<6@PhrtOj;E8qO+_{}QOOe3RWUS$RQPUvgR<JN7KZmbU^Ec_C<Y+jNm!1e{7A?-^D}3DFxbJ|vZ^tq7G78{ij3*h1tSTPEk);o=D>Kf{GOZ`)>6d1jz&*H?mU%c=Bgyg2Ci#WgzChDM90hK^k~Ddm)3?`FiYEXBK)pD7%i)5)s)(PG>MVRg3vi_MPvVU1tQ8Gk%@bGG88teMV-rXmIm{gLYOU{j$^6HEN*-i_Y7Q!^Pf54eKujwqn0!G!D?>~m1OXxdjwfXD440Zv)dZF|9WQAKIKyL4fHyQR^4;jXpTXAp*NT;A2Lp*dTf0UH`Xhwk!^ZN;F0#sKHdLbNJztbQB`pI{po;`ZpUt|#Zr-&-s%UCI~8FeQjRbc+UjmKg2B9aW>p4}x}sLHl?qqRY<Nm98k2j6rdNbBm}&JKXYDTozqyeC-`g!pIeiz*FQ(WJ`85nPLC+Db(|cw=@G?iU~ZcZpeOlft|${->hN`jl-`RIx%r1590#hd?IR;JYklPIp+MX)b4GJ$Gg<st*vIbz?v>BGX&f_nnE1zs~3-8QA7OQ3BZRz>)*~!jj`0}au{fZFE4Iar$r1rthD^V!GB!`dgv8;EZ)#<Vh}{FjKJ8zNfwx94u=LIxp>x^NmIdqB+UYrKNT4S&>|G-rA8eHyMh_exb70oJFkv~6)w!hRN;Hq`lz+mt*TwdkRoQhA>d|hEk<8+9yq#<6G+eqUmv1rxeb$1FrTXFne2FPMbl<h#FDs8PRg#~w#JOpfjs}fQuVn9WM}~)!W`wKMLm_%x;V20(w;^n%;j;b`}KX!<bh;zP3aF!*^n>!l<MHwgAzT(B9I9v6;O~-*f{mn3aTP#Ey@r&%?~vEARP*-3fwK?wmn_x869H#p=6()aY~DLeTXEPMcivu01wveZ$wUiQxuRj&an0~#@0mY*G@xC;IM*ER-v|r_pnq@y%?x`dSUMjs)n|28@Vb;O?Bn6G4WT+E*34@X_TjoYf(u?P^`N(Kf;ChQ1^B>S|}0;$oJ3~kaJRKxQzkiBs-<PnVZRu7fr-8RHV-iYDQF3EZr1HcudvO@r<nTVx$B&{gZ?6k;;ee0crn9AwGGJ#(AX%pIKo-;+M;)CGIR^PA81@y;3eXj$;-AVV9tg0x#+6K($+MW}yVi(K{nRUd;LO<qrnz3YQjioFWzkfrwUo+S<ZLDcIgeD|xgnUbTO*7P&uG?@+J}tq-)r$mB^ht_a&JUfYZ*>F#PoE4*3ozBoC?qM2#hd3^|nyN~{|1HcHDgid@7OGcU1N6LRVp+K_OjPvVTVK<}{w595I2$@7uhp1)GaHM-ggYe)}uDGJBR!ln}seAlf8rR%CR0lYv*cnq`N1DSdtS5v8K3@GXyVCZI-G4*6=M8xhDzLgKE>TjyR=3uw8Zm)v=yrxoPu}@a+>$=lzM&=$bK0;AR1xtSEyrFXy{=cTPX5wRDvij(geLHHtHckvoaZo1`B;c0x~qFqYwiXL^s*}2=_=r>A!Mk>PWk41bD&H&>jP~o1u-);3`tT#TzfHc*NuGy&J4&7=fo^Np>{ocg&5MJ)9l2Uo&wq@w1Pn>U~AMQp9lS1Y*Vy?NW|otX<fSm3N(E~@5W7N*h(?_VmDgUyc#BwQ$KbF1Gvn`3GGBtWGeTDE6*(~Lc#u3tWfl?(EE5e!wpv_at&vT1X50xTE~9tSh3{F6^LY2RX7ky=j2xBD5Zwqg<-T^asr7)^G{>K#8a$!<HZ)j1Wnrdc9Ia7l$UN`W~q@A-w7j`xFgv?YaZ-lFCeiQ=6F4un-oE%5$$qe9Adma+9utx<SR|GY}!#QL>tP)4WNi9P7!d-2`vRwx@nMk3yy(H&krn<giS{bLNX}Pn{P2P@^*kgGC9?pOk?<j1Ird&118H-(gbPYY>WcJk`1B~4rWIxJZAkR#J}xdbG{<5b9Z+x*#P;7Q)B_oH%^Ac2Rg_0snhijHwp5Tqs7!r_I)S?Z286IUdHXQj2`U{`A-n26rc!-zTgX&3?lCu=72Jw^UtsZVOm<erEXO$ipD<dn72eZ@XH|?lh)IWd4n>g*Za}C4a}=CHb)v%sW3B;%FsX<TXP3~HKJ7q>^{Oeca;3m4&pjM+bX(h09>6xcAS*)1RXAVLOP+ejs1n(;$u&Ms`yy6>={6hwoRu{T`}4kv22xtOgjI{WfZ2r0M@<)Zn$zhw0KI|uN=@$4~t)>F#@63@DY^}tXmKatc3dGyIU+Xd<pp^>fmA(n!ts{6Xm@$K1)?7=?=JopkEQzAbozv?=xhX7wDVF$_*wT(cB3uNd%j}^Sa4fn21m~%+)4WwwPnG=EPVS`-T9IrRLH4dBbFnire+v$(B){>uW2?PQ(w&TN1TiFH<3GCnZEe#Da(0L>33OkS{LG2hC)kv|>e47z+d&YsBUJC3t@+^mnMm?B&2mp(&i{&yBmFnQ`}Q<Q<<fmQ(*B721`?sqm;`9g5}L%{<OPE2@kQlM4svDX0tv|JGEXR%%;tgFc4i<44b>q{BET(DWt$Kq3sRL+qpL4>u{`S3w3wB<`U^e&gtqtlL}Rh?!q<&K2bV-H(7B$I!+>A?iM6lG>}e<Lt5nfZiGkGCWDdK$$w5v0j%poeBfD0$sbgfcfC~&zs)sJXWS}9jHo=e{>4Q$faH<@J{qW2&CqjXC6jtoB|;i2r8LM`%qLE4i!BJLQ_-0n#3ET#9@Z1<a{KK!=rcab45?XrV8hRm$3luH4%7sm9OgoyVxa8p4H!z47M7!O@lq{1UFo(7zvR9?5{r<IoyZ`_IZWrB2Fa<UeGQw@?S)Pn>a4j4Wg?b1x2I#(ZwhD`B_A*`UyD<EKF<lbPf1=!Zu=7^?&oceTLs&q+vwLTeXzW1C)~B%5hgfxs+L#r@q&KAr$rg!*Z7k98&{GY!%K9UTI3?DQo&>$FwF^&3Jb&G#PJ<Jc_}6S#QYSNM`@DMwtNLC<09o+dJKw8me+Vbx_V_0%M<!qcx7Oc|b)8f<{0d`M}}U={n@fu$>SVcnkYdxue3Drq^$A*n1nzBZiTH6;moZ9LFnW%wsL2^$q|HJ9g##L2ijM>`x(Lg|l!9xo75DKNtwS0Wzd0IO>y6Q$y@+Xr)rsLdnXUvIk`Mfv_kvi`y$>7OksE`HE+_fhVgH<9ncP6-2uCy|IM*d2C*UoGt)jOo;sdmFBh0db^2OO(;)Kur-6`EEn7kk!;4u!pr_|!vx@F6c~=e$QIGVSD%`J2Y$N<NoiP_FCtR)JNy8-$AfIcz2BceY|U2!P}LdD;P+A_mDj2PR9Yu{e8p;H5!{n|RpGr4SPt{mg=C~JL|U~8E`VZ&Klc(L^SPq7SnCs>rr%xT_<7*N2?RNQ`!en7$?JxI*qYf=Oe0_1k$r21x>nv<`9!b%tJ9)E5HN&Cw*WV2V;~JE4vXT)^WK1vs&nKMK*5`!DWQsb|BI=9JFyoW;<&<&2ye6Hox(8k++5Q$cZ`ZcmNG)j{GX)}&yj^0<lZUaZC3hIpBKeKd%N!E!Ad(L7Me*L1*I01Y&4&Jllijw<W)_=Y5vEoEr`K=_6VAwTFjh+E@RsrujTry*1}Z|&Z5#480x9Og(-I3k*x6hEN4))-2wg5%Ia9CU*3OE3zUAQhg3^?pK;jGKtToOA;H*fk2VPwl0*V<cK{~Sm3SBnaLHXlnc7frd!+Q4Eu=-Qagh-g)SIZ2P@_GK^N8d99~E|UosDMZ`RkTSS7eBJLRl)U0%yfFE;pMDgZ{BhY0cPVku?kp$V;HH`=DkVp58y&N+Gmp@uwzQSzeaP&7cqP{|rQN)FIdO9`D&U0o3OYQ20DLZMoSSyx%t=nUJ+PApBhCS`;VroVk`F`a&|6g?M+$3cb>xSPCa?vRT~Hj=PTxWy#y-=YLO;UIn!8X=5G~zj*81(1SEVk{XGjC<IsVifzmP;ezcvuS)#t2Gw~7;=?S|VSQ58drJK;I)CH<`y#3*^jHXutqIJODgG2+g)^gwMOMilN+X<xIICzd2&+mTp6EG#ULR?iM0fa^WrB{eETFOmbnwjSC!?t15-}|(?nbkW7|!(NG+*hf!+pq4G?tU7O}Ir{5dsC3VP!&0k4j3i4It8yiagaiCtQSa5DA$!CJq_J%OI|boxjWn=uvXQ_v!&dqvY9D<{7frqucgD#P)*WJ5wd~7Auvqt_~+?8%uAXbEYE$neljw);ud8GfG3QlAiP~<0o1~KlZu(<@kqw?<HbeFrLE$E58fT2U<IN!(BUvS(D#fSb>u=Vf^|I&y18l6$l~&i?FEz4pGi%QtJhTJaNH;$TFAEBhccJjcy)?gKURfAV#)5BZnHmMFXwju;BHOsl-bfMYXu>WE?Pw+TnQFN<TCfzXBO!%&5R-n{;S{uxT#uif!V)3w;&F)NB*=jOXx6@bDYjp7sl$cz1W`+)D-MJMwW3J2!CQcWbbRx<*J9TuWht`GGE`1}MTRgL45mtW2cT@(${xUg_`-4d7_6=x->*0?!pipPdAu1ib~oeC?SlBAj`v0;n<sxy(`$LC68e+^p0zs_IxyGQtvyVmR6n5`qA3T$AK@5a;Lil*TnM22#~5qa=u1d*(<!_5fMK4`LLutGJ(~jPfT@3`IyX=T*rF9TG2(1Oy$4%Jv%g|IYqNl%&y41|u&OXgJhL4|15H&+l7D%C9O)V_vju7A(A+%UqhVc4Iiv#+;@@?t>{j0ge%Mb-SuqgGc%@a#@^6wOVIR6_X<<M6^OjJ(0Ow9~Yjq9rCmFWPpb>dHCn$&j1_IUU8O9wO(&JQyv!Tg}Q>R-QeoCI~)i-in}l++2S^Vx(_H`k+&pY&3<1*dI&3FlB_$u7~mE`%Fs5FpX%B#O$-`~qOfoCnLUqcbhJ=BCjTN6C?)qZh!RuRTiHImW+6>33o1krif;O`BI@x6jT0XyS4sv6tsS)_g`~z!+*!%{YxS`|r^r9@5!*XPAwISmz#L}Uxu6@Vig*$zm@o{=9X4B6x4Tfnp$mFsu~sY7hTF<kc#6$b0>HqPebsrE)a#cg&3wh{=0-zfhXfu^tXRAggKexHugkA-vQa5i1~<)K9s7NMhLt1F-fvCnXVo+>D9^!>m2(5eCnU-fZoL)EjnX^t(m-BUkRYNM9Hr2m@{B|wC9?Vs>(jQy+q6AX<Z@Urib4P~f%cPIz097H9FIj@$&&cG=ZZ4}V*!?qS_^oYiFF68N$+|W8+5auh{_Y{xCcs$5pRH<T*bmfl*L&z$~Y+As?Bj!qM^T{BPvas(fLNvXajC^FD>~(PPC{#w{yRveU~LV?ZY;}lD^>b0Cw!Ode&k`viH>-qovM(s#Jx^qGMx(JkNpi+Ebcl%nQfn8g`X4Ijbn)bJ&UI&!_{^8llsTtz#>LdnBe8Qd;FiD@U#qPJ_fiV8FanQEG<Nb9Rl%d)r)dp-DzUfYdtLR(HIbdYl7hLd4IqXFuvtA?Wm|PrR{U=1WB`z_b%X@Iz|BeH&8Bgd4x&r{g;WY_C`nXCNW4ZF-8-bre{ThsSY{Y*k|Z<$77jTNB9Ifc1~?g8BpkPk1gI`yeAsyBh{(38_Hfc1Nvdffz~#JG^uWX3*5AQGfEJ!U;$43#Yr*^+y=ku@ny*#jKT~FurkIHa+p3Uq)lR$-M9N#qBIRfaQ`Fb-NF=oikduA)WY|GgJqjN)JX-KT~ZgHHHG#^H9X#|J=FoVR&<4_{NN%B4?CfGmJd74q{9{RHsOQ6r{xP<6*5gaIWoW+XC0V0|YmMHStrZ5ZZ0K@m4sd0|7Q$q7?TW@>Z1Qcb;q)X%4+iUGbd7k@iC4CmT8xUxHyu4HI54Z13~<f~6j8q1y>;GjqU5Ik0z^cf0u3Ku{37zm8W8o2gaURY0LYKn&#8aDmcS7<Oed7}vE&xG)#odnJAX^vBGeVJXWd1CWcTGvcvB;WGIH;3<neOi+L{NOwJFQj`r7%3R>85`nJd@)^=Tc$k`de^Ml1Put$qKVNQcXs9N!yoa$VA-gwr;byr4NRw|*Dwe;vo(}ZvLce+H%h8BC@pAW@q8JvC3aOjIIM=c7y|<Tu9g_=E{wOhpHnYUQ!=$qgN@<|v#CXY*eTB;v%mI}4)8-6FrMCmLDAOtayJO}{hibr*{7G#_L$7JfU=iCG4EH_kxa9XVs1#Rwo{Y%fT=7yL>8U&fYr@kVLva(Bn;{iuiV=XN^@<{A$UtOCVZkILs)~p=pel1@@X@N>OpF2IQ;DVvfi4X3J<;{B^+BwwOG?CWM}fywkKlN2j^7^Q@}f#FQtf!~csD1{3;i#aEeJ!lBLiMUF?Hi+jR(gQ5b}77@b=5h<oVOG95f?o)xf?(F@U}AJUKx`<BO^#(h;A34~GS@ykZ#9+YgzNT~FeVCzxSKA#zNZo)XyuGbd`l-4H2LC{0-ap<e;JW^ANrq?NoQ%wfJ~cNam{P>y2gp|Ouwjkz;QY;lEJ=mH3_GgWX2I#!+hbG)<QEX>>!TpY4x%Cnd5oYqpwxzKd#wc}f^o>%0%oxwKkh91J>C<D+DBmU%0-|NE5q$Rr)AQBnGAW?7@3<HOqcFeq7hjd=1js~&+W!4A(<?iJHN7$pXABk!Jv}3v(&7%JodIL{{g@nWmYO&VTz=6etrN8F6D?XiBGLUMln6Uh!sWVT-$%fT9#pH`Bno)QhF$PYqVIxr$$B_V*|B;|9Uf?Q1q;vuWs&QA2TA@h_QvDR)Qd>D3Szv@sg_O0yw3I~XjclM#Y8ZHyPDWm55Vh0-2VOB_HD8APf2I2zCt_3Lqu;Jf_c!r51GmXjP#&7-snn{|niNlCm6_%8Z%u-iC!M-jTi3Q8R9ahnC}c!N<NCaAQ&|AtFUHgkgZiBEsfF_l(;&VZ%$62oiP(15B@KR?{wKqZJJLTrALsH7jOD^lm~lloqvd0WVT+1a^xmJ~qt6q?D9CM8MT7Ar$4>*}a1HuO6?o;Wj3gnRgeC*w2(M&|H(QxrR-e{z?iWxq{j-o?xbMPDXj@5r*Nm!%J==k-Ubc91q(8GDu<ozqxica@yFT{myyjk=z9kl8t@IV5f668ayV9?*T7!D)7uCjqPZ)&usl)fajLhc&TGo4_MwOUmHMR_DvBht{-*6&vVF%Ys)5ok`rZq_MhE)s*T?f%+u_$dIcTWbhG?)v=y!1f4V3N<Y?-oJm;kvOXn1Vbm!|Ef(j;>!mZl@4cGE<NaSj;G8t{-J{F|m5aD!l_zK7gNnRoDCq+R@EC;f&#|kY6F9_<47YD{!1M$Vj)2b1;Ekc2`%Ad<S4X%Q+cvD%-RYEDJ31J8PJ)0BiJ;%W$=TOXfN&+r{_7+UJ`{%$@~sN&k%XfCI|Y)2H5nN*mEx!w^Tel!mAdIqmyM`7FHT60`5Ws|vy%%qw3_Sw|)iJXnI?klVqAPYj4m8D$H1x<50S3Ph%5(|Q8KhvuudqVa_wNSdu1KcvVzFDxl+X&#8fMtS$CV67?EDz-WmW~AeeyB$Q55tO1%*PH>aFFc>H4i1h{t6h2GH_~l^UA%Qe`bHxvZ>J2cp92sIpJC5~bS;ZF4V-g|CIBa1^&?VBq2Z-B;r1$o0K6Sz)ZZP7F1r?vfXK_ZiTP-{F%wUh!D29GZaG!7DQ)+<S!NAAh!X!9!4@#H9<VsYFgk5b&R|iN9`<N+p*8G{>Ra~cH^PBIFn6PL@T)<FRNHA!HFX_dcA9`RtQm#}=PQ-G98~&=os_XC*T1iQ4wOLIw&jBACpqN$P<mLy@!FGvmBiNnW%(5WDHcM56u1J#?_Q-+mD}cDhMD{J@R7cDp|~^KR!7Y71@g{0Z5Cfx`N2Y_jvFX0vr#Lw9oJlM#=ZdTu285x#&4-Hvd<L!td;*aB_Y{Bm&h`eSl3VtJ4ukZT>#>Hx<h^{z-bNGr1<_rrb6T-f>%l3dL?pVEA$k(^)9RHB_$&Fyy6IXDu?^)ws!8N959(O-3ivq^|NU8ZCMhOHmemLokw&~D!1y{5l5cNCha?T33lT;n=ued;@xhsth5_4D(F^P#8@vu^M>_g1P71aN~uFe(GF?+bws*hmm+&*@?+$nv&q41-$t$QeSk)rKtRcgB3?Tr^tK=%caLtM1~3qePEh)>Z5Dfjf&Y!p>gaGT#CAdDnlh_pz%UVcrPz>pN`59z1j12L)Jga(008=aJN*MAdb2`6qEljU)7iX*M1~~@^-)s&bGF)_+q^BZ2w#%x>frM#T?qwaczf#sY>F#+uSX-N&;?#F;f2%@o?f_&tNK7L7I06OR>b|RbMt%z3gnUipaCHD2|yY4l_PinZQ(+9qPie^>96u1|C(mW?+K3w9++|I4;7{|NR>E&gJU&(m}b&EM8kNQ@3CF>CaGl#>~lLo%P|O&@M?M|vZvl<m&tM-P3w(I3xZr!XGcb-&obM|+KM<De3IvfP2zKu2XhR2E=lKP95DukN4^6ITA~ye%5h}<{WZaJ&6TuY6HVer2J$TRAvCcqn?O+<wGrlqc%b|a^A>>W13j3Lck&NL=Z%z_qcL`9W{<A#!PoJK<U+U6<w)jHmHgUCER;hkA;vo!0Fu(f`piZ2?gk8Sc4SZpA{v@N@dt0>@lB-@Y=;?`u$U)y;1dOG%%NoDzJEm);CO<l&)tsQykm!N@bJK`TNw)2fQ2@S>?32qF42m$Fj85o;hILw{V=OP;<Qa8ZiYQj8PcbW80|b?1EXN>0v7rgD&^f)#%C1v#Uw8KXDwMSu9!NbK_(l{*x(6Sv239+MzF9W_XX0^BxXICST_+=zzF~6?cq8GBf?rEEYDT=?@P>-|5|q69(5^<fLjJ>PldX1O9m=3>lS6*s7Xh6+NV^S{M%wEZcoS12?qxOg0W+<O92FjwJIKvq?$af-3T1<h74H7O<IYi{(?@T$xy@^yh?+j>@%1J63r_2fP$^nk;|32s*2N|+0ej`DYO<Pz?mC8b1gn$m4)omeDVn>vlymarE!r+Jd&<qD0V<A%^iGr$6T+g3Km&oqmDr*8@DnbyhZ<y+4bQke2s0NjupGWL`icVDO*t?P<!}SNI?|`Y$&D62%&n9AhN|!fJ9aSWO)R`Q5rK_G>?(tzl|uZ4NFQO_`jq<Yn)ZEdD%ze89q@?9d)5>(w@f-(eqAGBj5(I@MyZ#6<H?6n*rVN-R4?vu9iH1cKtoKrl22lGd+Z9Q=+S_{VY+ffTwI_CiGp+V)SI^gfa*`LSy<C)<rYOP`XM<IYnxfd9Ut-stNWZ6$;?NFMjXe{(~KF5Fi5%jZ8LGwyn&YS(K9E=p4I3qmHLR#NUaHbG!*@e28!ar1%EYrrGl>4mDV%_hkxBrf!;zR;E?)i)|PC7L5{Du%d~57NjpQk-8KT5vkRvwQdT>Q0ouN7|wI&Zeha>vIN}A?b_Tch+q$Egp`AqCZL4+5h6BJ8YyzB#-T0D+K<`(ut*hTi;Nhrbe@~I)1+M-?m*iV8N*Q>MR{Fa;L{W}?LViw39~xl!54G%yc-qNCo=JabdNq|V5B!4)OFL@TsNCpYu&t=-Vey~AS57!Y}U40gnTrb$^Kjf@(ug8IuLHgsIKBoT7qi-NftJF%$I`=>IHN={MERp%1}=aNAZVOR#^e3Mm@53LDco>tQo!lS{}A96<zw*CU7Re0>?yHb60!86*E5RmG`&sWLW2uL&}euVNr;c5N*1#-LIV?HvwWgax^VK%G#y*-A7B<tFet&S8J+%ZFTL<UbbVC_BPgc#|p?Nb5vZdtr_Fr4`$oE22_rv*G`bvj=%(<Tl^01+uY7Kt6Q7R<YOcl$iD%%1;1$~TSD~q;3}hqqI*=l7};H{`HJvOl5BL|b;{i8y9fpIl)cnpH6N-?ZCzopHQHP`CPdB>Le5Q9r;USuHnZbv?2k0#{SDKDaVyXO<<mnec%c;s0GgF&<hvz{m94QyC8td$1lt0$A>Og+JL^MVfB(iJJNQLAC(5Zq7Mh!#oF6cw`67@FMKwB|I;L4dDrWC0W^frHJ{V^d57~3b7B$%PEkEuU@ZaatsM9Z25XyG!=SvbE`h&+z=D3XFoybZtje<Fv;i_zfVp_=}q)Q&BBgf+NMV(j8NL7;pKdD79YwgjNwoSZ{8*xDhh=1iT`#kR8N6o5pC&2fvfGmtCF1CIwW%+Rp$`Rsk^f=5FFuk*e0(xi%`7KBX-5=)(f>RxDhoPQN4%ln`FA~EhEz?+vK?01|m%Ev{y8($KQYqW&MS!{ckW7&X%Ahl!Q-)ncjAWg8om-SOTwN3&5h<Dk%VC3#nZi?%q0Oc-fm@ygr27O*O@NwS+E9Qr+hSPlGp9OQl`wn8)B=u2#31@xzTWMw`5IsHn33Z~O7*a&p&KVKC1-EE%a0}fOc%Sr32L-s%2p4CF&0V1VGdlhFLVgaD~C@+g#o?~A0^w3Uj{ucet7Rd>^e@C*6#0l7G%QJLO&^Axd{giyIus=nLJC(Q<%4NpjT7QQ_O2FrXySj#se6Qlpo$Y*{6eG>p5=uqD@Isw8ujQl$eY6zP`hFE11|sLrzaXl8#P<oc|mh=tshP#zE+EXAiZE-J8Fts3_qL7m*;<Kgx~uPV0Hwug2cG<jAm*gXrUg8dVg%Vf9ETgS{FK3Dyi+3bWsuM#jK}gaEXblWM;keaKQ&DUpb}^CN^f2!hA?P?OvO6Y;N=F|!k(R)iQ8ELWhH2u{YQ5j^P>8aK~gFa^nqw7<HGLL58cHOlw{AW~z@>ewJbiV}CsXc?}IzX$%s3t@1N1wi$6jxY~jYHj=Iy5zLlWe{gBBy~M5xiN8Yh=VoLYN<4Fs<NVr6zNU!{xXuA^f`kws^tK_{fD~oG9ix;LXg0B5C>o2*usZ=_ISb&Y`r^X9+egaqJM}sO8YcLbVRaBv@;s_f;M5s6y(zr?~l^i@0Q$K2FtRb{sO{j2NBLxWf9FiFn~D5{!|^u3S;vO3&H$kI}qmJra{b*v@^DrCCl7UnBzc+j*SD1`Q~37!J34Ok-Ql~K@@UOtwjrYkvY)y8J%thGkukW0m3<(9c?9%W<WlAC910$PAIU_<@GnlzGiiR#y&?R%<N?e770s*78`{HuuDRw5zh&RSszpc!ys{QY?f1Q{07_I!XNIHN~t^AX$Os|G^m3l+E;x@jtz6|Q?1gRfI77Xs;vJgbvhnMw~nCuoq^>~Lz$YBzFA$^p-z=`K2Xcu>B)(Mzz!6A2kV%EaaJ%XVl6`hk)J4mo0UY$aI(sbfCKqAj0aJ$xOpe=1WImn%mJ#g^dBt13QZfp;m=d|yKDb6!XWe7cTIX}pCIA45iKoAN@R=FQA2|!*HsiS6a^su0oDQi0g9O!Cjgv@V)Ou)I!3I_VUuEItP%j4poMG!RTL&$$a<G_<_yJd*0iX0V3>B~1OdRI8pdr_H_OHn%82R!u$aSmP6q?9XUmAWnoJ$0&IL$IZsfoy1VPeq?;ow<<70N3b5WOqgQqp2(CIWO7%&SDr;ac3Yq%_*e394f!uR*CAAHcoelGWS7j`rJ_u%V?Z9VS38#%f64Y%FlZfq%+rG)<6lQJ^2bSuAUbTUHBGr0Jx;1B!B=-BZ-DCK{A>^?r%@?ne#-Y?V8N%-I=I2YZ$l<o`8J#4Q4<CE@AdVCihl<yyg$L0B$7#*G*wt=Baku<8Sx^PR`0uc}qiVy|qG+PryyAm=0T40_|YZ4QVWWz#4Q8BiXP744Wx2?fCejo<Q6tWO`Kv$)5HDk&Y<bs2lQWSM<*^6mRzNUu92fNtE^P!(huTO_wtV<p&B}JQ_%4eh{YJy;uDYuMSni;GTQIv|R34k-_M#l8*!q%K_d3NujeCBoWTqr&id*4-v=!1$txkV{zQkqjkf<x6ZRT?xXO^n%@AFA^K@F8&|4y-5lDHl^>aXgUn*<zu9mIhX9pd5VIt5wYi@ii!Ko0bb(ZkM)HAOQlVno8>-945#Vi_Z&4QkmwA;2_lp5eY~hld0s58dVr0vq3?5MHmYY32wq6vH@PlEXRZm1B0V9>--CGK{FJfVq@4FD3VWfP9`+8O&}&s!BoLK0#tfpCJxGJvw2|HFwBf<BZ!U|NPwzBV~(nmj1K$VTiNfTlh5wO2O&Rxe*PN9C?k~a_W9kxekk9sWS21h!{rwxKa|hiYwrC{p?7o4``qmRKKeg?yuR%>EZAdnet#GD-}Cb)nIG@#$F49!hfc!x4!_%SzjLrf+5FE*h7rCNy+L;_LiX6-)}hpf``sJYeV1e8=NXZ^LFJ7MSJ}O7MJ4>W{Jg#PpopIOeVZY1oylR-;Gnr6Srp5gmwE9>cH62h8?hT!^8urn>2^ukQqDz3N9Y3p$0D2c+h#vgB8Btw;&v1*A8lbC67gV2P!?+GaM;oaFe&z2H7->}V`FDqk5Wmg1KlpSzaMn}+#|Drh>8OU77jF2^o#NNd3^8R5_Ug_QoWyxEBm3k_*y!CFT%)RK^_<%A9b*)1FI{h>Iq;l0CSWlrSz_7w8eCnfk>7&hK(uvW+v_H7dYt41Ag$-+qnw!i{d*qqL1e5|D_)(BMLWFrtdw+l)-(E?wB3Uh+;A7y!V4QpPi(8@0~yB|2{hSNQ@%6GErb>1}2EpL#X0=P}n5sNh6^^U}Q2RNQkO#9039KAko;!WKf=n3ylL~I@zV(WwY?`aCEfj4IC00iOsm!7;w%p%3K%g%g3^?T&u-In-@zcRv9QE2*p?69>Wt8a6{`H^FO!;0__XAkaK_DA7k@6gzRSb3*k3w{@uT3*qnjz`3K~Y>^KzNdVF`6yq<e+=nENdW`5T$Gcoc0VKuz5-C;1G>yj70h%f#yXy1Nx?0%VF#(O)ihKTI?6+Foj6n*2%e}FGD4-XlNo@X-s@VRDw3m<pRu-PXtleZ#KOV{h(S>yh%e~w*7I%hJjx1*wCNV2D)=-=DP|IGW4Yx(dWV7~=S+)M`KE^p@O8+~G8Vqs!ox7!~gB+mV#XFVbL_Vq$UhmFBdo6SbEk?`>T14R*Z7}@b-$jl($Ufv1=ng<33lIIf<5_Sb{(-16I6Cru)5FvTDu$c&rMnZwW1_I(ilY!7UWHt&QG?@nkl68<+P@rK1!Z#vl9NzZFV+48b$73U*Zm~;)M>!}1nQAhb+iglhAr5G#0{!WrJ0&Jmqi<kl78VFZOe`>F4hj_y4GZ2>FsTyAG_{0)A_POkGcO<%Iz>DfqDz7!N7(NlO6LSJ5)u2}GIaY^#)cE_b=&`(gYYA!Vw0J$?3FG$>GJs|APAIi;Pk0Cy)KLOQgEruPK*vGHomUwdQJawu)1_O-dE+9%GDZ)^qy@D^r19}f@239aA0L7kyv3Tlj^30C?SZ8(Wf*$69Og=cL?o*O)xwprc*{}BqO9?GH~Om`k5miu84$yfO-QI5D`(4kPr<4X&|2o$^Bkf-=<`Hf1AaAe?4xa>d08@M%9&%A5@e|d%K8Or4Y1|yf^CP7ByL*LOcoc+MTPaAy$e=0Bv++Oq8`%{X5=9)qoMFWggJdNy9;5rR7&_=|-urSIyFBx^5iS9jke9vdv3H%{EQ3bz>Q-aLB&nGMQe?d9PFlo*$U^>|nF!<+eYTkh}e*N6C?cad;$Xs0O9NZ6QsI!`ZY-T2jUhc2tcTY0eK)ha*DJAL>P3s`aEiqSwaU*oZ7zj*Kw~QSUtSfK=i|eeTB2-;{Mnp1M;mLfxe%9sZQD$XsE|V*0EOPq&WE%xUv-yO_+aONGMXdF6|$Yl`(%2y=g3*J=x>G;1I)N<!J{x-JQ0PU*BNW3DTT0R1+BxV+<YPa{kxY$D+?$}kgkQl?tKluW9l%}&|^C~c-N{jes4k-4$**L8^|IznkUP_FSTQ5Z!ct&(O%9akzQ(}ZvVayvUf5mQy9fuhn#N=ceYnVKS40}9tD7&47SX(UsWw5W6zJ4zw~0tF-kVi+VI5r{+*fiMiCEUbRig3FOekK>d8DU^!AB*ZbAVa5Og1OqZ60|^2G@M^dYL7)HH(F2fylp}aduQR5FG4L2XPR1O99%w(Mkcbz(WI^bJqQK>L?Uv8|qpeKX$ZcARL@D9~B4Rxa_>(t9e=5Kxk8|yaVKj2Fqc}H&VQW<U>y|l4_FDh@o+G5OqHC}Objhzlfs9`AeL_-dC?t1w<#t`gQcAZ)f^CLWH|~$L-q{B)7zj*}z~MmN7A6d-9Zc)_TURgBl#PQxTS*y2u*)en2}4aQ+A=1EQu={|;v<J(Tq4_2+^u>`9$9IE1|l$iySzoM-r4-Ee1PgoLM`z#!#?a4(lT45@@v<>td_PLKC0^5bRjz$6{I1?s@dCB^?ss|P04c;UwM(PzeG8dAsl(xA}<SZmIS;quIl}I68Fg7>jb!ds;;K12=k3E>A8tVsw^zx!#aqrRVTYuQ!U0+GQ}QW208T(NHTFp7SgIH4979X=WO1zqb}K*`Cv=aG%!f^rk0(Vbg{qz7Fnl!>)bJgrm}4X1R=|G!fRm<jJEL#HIIUQqm8{WUyGJjAJnx?XEKnTNHaIPs^83K$P~$my4OB0`*fugE3*dA5MK;91fPePNRVk4k5K#^QFT$3xB>FziqKC#0P{*CutiD$V08{8{%$%&m0!KmBeP}MtbPBvZa$?q^#3si>c<={iM5A%A<><O^pkIJhf^su5LDEHIj33uGYjkx$XXCHC#ZKIHYL=Nnp>3oRhUu<DQ#aL6krfz-vk2apMIJ!)!Ju_+bo_vE2vg^CcFd|)itY9c;9$Jl8z+mh)_>?jz_CPrj__eL*?%yRSJ}hD-R5XQwXlKhWvO0MOHAc;QB>^n8=Pg|G~HQ{k2)SqOXT**vSh;DHy_{6L#>85=IhDWy&VmkXl$bW?t#a9vvv9rgH#V1_r9rX=TBzNzlaF-SP+Wcg*s@I=6H>u`Fod@Z|qHvQs%2Wk@HI`2T5FWhEvB!W)wEGTFNg0VKl{M(^kAD@ewAZUzweCW{Nu*>)u`vqL(F22ZxkP-2>QHB#PKt{SwJ7)S{?C)KWW;ds*>lYD8NsK9ou;5zq_)C^7zEe8X*gQD4H8(1mz2T!uNi0o{YSdP{FBsR>&Qty7IKPvlSnWcC%1#c~Rg%JHw{wG{cL>+QD0VwG<c%nM<veK<^QhW)2cC4I!I{#NRuMR~1znbVe$^du|F>RaIR;E;=Eu}$x?(olgU82YwpVqqkV|1Z8I$@yFG_8702y;o=lGOP%R-d_?FuqN^`AC_+a-yEF03$>6C4ncz7<<mugh=k<+Ui{QBhD2yt;~$$%nCKG1zx)yT@MS=feF+k7>G85<sktjGS~hzZSV8wGL&PGL)?^V5L)z?WyIUyP}jeoi8b3_i-@NN*D#%4ne1SXR|t1ma~y#*#bY9=<l`4h!=KymBqyhKcG=RIUtT!^fYBZmk|avUksnVQ9sCCPBkISxcg_cQj(k)oSXHl+z)Z>bd|u+X-*nGcplAb=brs3$nn^C0qXOO1(Zhb#DY&0dP}VlEt4VgwgU}g>Ia!kr4~n0aH%WY0r~rN@F~ZE{#gXZa8PUA%n(xBsU?|{rCU{O1bVVY?>glPDD?=0Q9t&waRW9)^O;fHNdU8&V9PI#}iZhh{kBRGQ&%=?7<yErge2sJwv${U|S2*MvxE;YvbL(q#VM-_7FE~cvk*&di>T`!2ig_1RlJCO@nT!um>SOvN{DyC(;BI&)ArN<A+DRI&rMpW^_5zN;W6qdXVe$C^NB<^1$fEw=PHK#;Y8G@Uv%hO5oLzl5no<A=FDGn|4yllkYy(cTmZpBn5~s69`D}RLQ05D&ZP^-y&7g_A4Hdv+K`Ld{TI|g>XBu^O)^vk7lDc7|LZg9-Q-{)FJLaWbJT?o(0~TtE2GW{t{y&KT+OE6oy4XOgM5->XQ%s^#AxL3oHGfzfM@Ol8%ra1}vXWHuL{g0G+_6I7Ibfz#Fi{jvols;tXb7{n6h<F7W3Pu$rArr9*8<(DveNBOlE4-1ET`SC<5_%lagApapy2w(Zlc+FIO+9EQJpr?f;e00kLb)doyz)R?S95!@uw((wAq&L0jW{KOnE@5nZzydQ!!MVLPCik0>o~;YGOK}%#gC%6yux<p2JY$mj96Eo!BYt=^XgG#iTF<V9;uMVYj3rwL`O8=2~oB&QOvwF%SH*VBx@{>yV`d8#<+d%lEx$axMX_DZaFv--5pxrr+-b16cyNd5PAWb4kAUaXOngRx}#4NBNM>kFrxzZT#?)L4LwLwG=Y7pL0D8mQ76KUzceXadyA7tlsic<zkdjb{U{L4*>?g@R%+RG&o8>_1VY+jCDf?Kv*x!yu{RlvcomxCqEbyrVp?-AC|zf<*QM6k_enpLYcg<6|Ne<^bR47ZCL=e6RU{kFaJ;?1P}{Qhv5+de7NQ7W!)=pXvK%96UI|)9+a+41OtxUeKrm!cke$-Eo&oIE>T^<HdJ58z8!k3M}zJ5<3xI9(xl~|R&G51>}@`sDR#F&X-?eI$lddbS#VzD)`mqUB55CiYu;5t{zC=oH$k>2C}*NX&F&&@j0<>vGh|wMh;IfYjlyj>=*5tkge;I%(s~-Lw}XVUkekt~<Lh0p);h(xyka_qZ^fsuQWR*Atvy2MCdxQkp_xCR=6?(dfoCg_H}ld(<bhvO&Bv;WLiv#a*eb1<oK;)L%04RFduQsUSVXP59F|~{>zZGNK53ypnJ=Bul+=8RIku{QZ+;p(cpKo-uFR0k0fVMZYA+5qHvm`gKBC~yCW(4`M$Z*I8Zc%(C9gV}y9{}vpn2PnXp=IykpZy63Cbpm$GBk*3lGUm^g}p-L!E&bv5@UWSX2umS3RAC0g;cMPX7i93}v_X5dR4!=t?pgg_+D+ks!7|%ePD&rr&C-CFR??{b~n6G8*?-)IaNvQL5UTD#ncb;v$qn_}Pnph-_t?!&<2A<^szK_UY}Wq}P9S)XEN+B+BSDw{15^U&>`UrV`}r8xGz^Mlc6!S0(@R`(*f=YvGh#!U2$yx_P7IxmC|3b9aH4ioqI1#DjW#h}nz}6{a?_fDpD5B?kwmDF{me9n}OT_{?h-$MoELwYk7BsEzc}Q6ceid0uRAtfDO$_UymUOz%%WOBd(FJ5=~CMPyUbkO>Mn-49lo%%*oC6WtYYS<Tu;UQA@B>QxE-YJ9(?uKuxL`%}&`^+P`dE6sf?GbtVNkoqZ=s!0T789lr%gwR@jhHK1~7zjua&b5(=4@1@AC(&wcUav}o;aQjWU2~j^5JTU?upf(-VL|UwMf>X`|9THchaou>954ScrR+DLG5J~nvGOJe8_UQ~*^@%6P9t{@CPz>lO(o^qdx-ZCKtQAQ9EAdw)w^|-6nK#CfyM$Q1E#)6SdY(<L+aH)gBrN3$3z?4h*n2)!}zg%DKlMAe{N5)g}29$O@uq3)HGv;Lm|ZFG~}c0Lat-~T0&-ZigFddfqBP(*hk|u^^UDU9oGY-IVoPesDQruuL28vOu!5_-H%*804xeG0COU}KTUwbT<-fPWXF_UUjP!o{2y8|wXh?aw7m=GiKsalL<D%EgW<d-IEw|A_J}_@%q*J0JT<AQXSG2fvc$Q=NKFoS)#XrHB)jnpO^7BIwkkjNdXU7GPD}AB5zMOfHy~A0BN)^zb?{I?r4*BD<{s_$Sa=%dtlmLy*d5`JCzJ%4i^r#4yCWQ*`s*j0PSTIvTcMilcALOGVG%qvY%C<Mx|<;_xNSV(=7BBG6BXy^Pad@L@yPhXk(&ro-%kexRh1pH%(IrhJCMoRJSiu((uyL9$h^=(xK}ZHKh9nXG50RW3OGRpCcd|(8tN)iohdG7u%r651JHf1m*p%xOIw9&^2VOS<bZ>!@Y9`r&3WNP+*Rs)sWL;WwyDe8N5;PDDqGdyJ?wAF@JsbF%=_NGF8|Q7%r6uHS+A5pmM??xwMXbbsNa_&M7`Xz<hkzLy}Y?2^Xe%uJP#*6=g4d@&=*5C_f{%<n5phm=RurSAXI_h74{xXdV~kjtq}RlMxoB|fF)G%fxPlSm`uLLttCv3HkFRESazD^|7NPB(v5p>hH7#SGBU5dh)dx@&`4cb<G0H?F6LENWRi5ruFcfa#L$)!!6AIfS#4!bqo}w7jG@i`Sn;W&bBiQ8708pXDUqbLFsoDrN1UezBPk^!^8ar+*-d(ewJO3Pz{v;l<JPNdoTjhFM=}#P8x|9PSTT~Ha*w+PVw(PX|HR=T+PBd1*LY$&=lV#|o{%UB94ptYA{D~?#Y}yAu=y6SH;$Q5vqXYQ=5;2c;#L?j-x*vvMb-FK?mJMTOsl_(rUnih)VMsPh2q;{Wo|BGW$Lp9NpoVJo4~Jx=4^&h3*ru3Oy18s2yP&2c%!0o@=v!h3>%plRCBQscEGHmU}^hFT(3xRK<M&XXB;~w*VC>+c;FjtUtQh1bB9JS0F*B(fDLs9w$L@0iz&@wyRo|#g4lJ|8~T(A2C)ZW62fg9HOa#5;L5PKv<N1d>IL791M(TEnp=?mc-3JI$WwjTbWA?kbVX6`o5<?vI1-@bv*yasc-!zKP`B-=8G-Wuz0<plB=Wl0Sp|3Xi7>W4!h+NWkJtVsJm!M?vqg|RwhU4{s$detS4CcVFydxJ#0>MNH*LPqaplWq^Abe$w~YD-HW5N4OKv)lgtdm*V?ug8zHyRrIlAuJwF8C48xBXoDlQaoG^FM;(to6nvH!~J>Ue;7FVabr`nbK#2t`6VgtJ^Y1K?a(RQnAiBOhsD$YYp<YcBQBE<M=I-Ok&I<T$2nSW8R?e{l1KQ83k#O$iAXL+c><UCas*WeE%V*CC$ep?Ov7G)SMp#Fx?-j;CJ~DI4&}skx*e1{$x6D*#j#;_b8D%BklC=YC=K`KTK0e$;(g05TOYnd8d7iVN;hqWHf!FJ+Z4lRteCaF3lTK(lv}IfKqU2vwpLj9g}@GKF5B!UN4-gQfwdFWTpMS6$I>Cd$-#rK1MS(a#<v{)QThmfRndmyWi5d^QFCGo&`3&C%9`XDVDHB^0kj1zC`2aI8S@mvClXuBf{%>Gj6SJ5;$7sXec`{93GH$9naLJ^m{wFlTz^XR%y`P=Kk!xAa7?73~q=o;t-(+AjdZG;z?9IQt1R4VJ3ROQOHR*(GS|{-)Q^?axi6gt!<6Ua}!7I`Yyg+VEJkTO~f7DCV&A!!2CQo9Q{{xjzYolZ+lxKEYt$2Ly8>1ms)dh;_a9==b2-<f*#Abvd63`}sU`2KQsIw7TiA+R!q%_l%_H%qY|WKw{FbSp`dG#q10pXjRgazG~>xg&XV})b)Brt+?!dkNB{dHd2FWjBnmvFY%yui}~1$0k~#9mNc<fw}YDMa%FUk$tV4xF9q~aQ#pWH0q#eiMm?t{UaZ`(TDhEc+CY94mlMba5>_r4P5v*Fji@=dj-v&1iEg}bPJ*E34gO9cB|i&Rq?Q@}I6aioZYY#1br)%UuHw6TRczRDI~Dx$?14@3ndP+d<mjcRH*_!mnAgY(N(`;7p8&HhYDQC>$?HwDg=mb_KTy;&G?GL}ft{LK9CFCWvxSER+bWVefMve0E33<zCl&xp{jqkT*!dNJf|61nbv=lA*Mi2Bxwvlc&!aU&r3_dPVQVHyg7pN2a>r=w@?$&_Py@f(h`iLMrCn$SsJ~1%&h8{bWT!2X9m4s)PyO(4#PW!2g(*aw_;ZahmFAY3N7>q!45#XpU={|+6!<wwf46QaDz(J2-sl3XlM@79OZ4@xZ*SoLd(-Hz9h>@8FSiwU9tZ1D-#BKf>xInmwaHkOm*qN4s|>@%{Yh^&(WI;Q(#<y#X9)7_)1eBcSkviMZ)8iVPm!5Du}%r0`)#g%3d){90$&&w9RG%Up6T*=E6zwvJP}R87%PGx8nnLGJ@UDzf8=LsSm3oBv|oI52Xm9AVt`F#pimIH8+46@dxhZAuE`zARH(~w<i}i%`9eFm@#@F;;^`Bs3eKm1jD9!lOvxHjM|1)Ghq^|G0Y{+D^^pB;&^L)aeQ*V~FzpK4jf8(eVnl%2A8#}>9?_;W7Hai~!V~j@G6=bk#Q^dQGWw-=q9`W|ilgDQk?s`9VG|GfJ$4qGa%$cgO+n0~YIVtlM?laD)~Ad3;o8LSZ<##~e1b{d2N&9x_A;A^Ds+<6+sB$UB?)u}_5I>C?fPJ+wH2US_Fm&Hg><UYf8ucyaz?~+(z+F4i`d-ZG3Z151ZJQKPXL$%q2pqB+^Cs%I&RfhBifK~1`}o!*Pp5#<%bw8a1F{8n=vg$KT)wtdg$jhR*aO>w-$8>gR>Xe%-8!RTZAwh(LQL*jCbZ#SotkOcI=jgC;arCpacwlP~ZBwuJ4UC-eLwGQQH(r*`|U==Ip<)vv1*>9M?s`jlgM9pk1u;UQd+lNi7KY%9*Ww<p|St<k;!m*&Iv_yH(Y#FnNu&5&0^;hYFJ3e6INo-#+ue%GDhXx%H8d>$xmR<qh__)WjED8qwC?3@7MeQ9wtgeM`n9TorT5h}%;f3iNyHtXMZLeJkESMLQ{;{UogeG9qY%yJOyoOs1^szwHti-}t<F1@3vVOwqdVn@Yaab-hk!jzlCt=L!6ZOJq8d{7PJ({6D<67{;kTZ5w$VO)+7eArtqW<01$j&mS|y^N44NoBjfzpTx?^&|RsR<PF0O1(d;D<{S>7X<IZ?0J!4+FYHkXLTMR#OTyO*F$S@3(#9zD12VY?$30QNcu)HhNrQRNRvx|+8+0#+TbsoJ^&D=cZOixYpL$^r!~&~+gAy3Q$Vo?&xa>S)j2G*#R;Y&fhF1s`j_yFhIr;Vtk-Xs_?>l1yB{pgXs}E&ds2dp-EDd+YBzcOilW1?N2aug!p5>&D5XlcJ$HCU=cq5$fNf)}=cCV$<{_<D?wBe1yziWg*uRQ2XJY`O*tyAe~ya_q@@QT%Fc`cu}#&FRjnhf)39-d3l!K(7n>FwBOkKhALL76`}WFFZbj$e5G9d&oHSQ#^IV@gfZFs0S0pa2mEs3lP&3j$8X+@>}b^Wr3`7p4yJ$}i1>k;V$`e@+$WHBhzc!G(JRr3uH68YtV99*`ZFeSU*4C4})ydDo2vuc(_1VZN`|91PFX_EyO#G$O4a`6w1vHiG8nYN7Ja6H;aYMn@VG0++B!_Tj<4FEl6#v-sihHE9=^&^ynN8rrZg7Dt|<Y%;UxA)-0R#q|uBAa&#_q71@YzF;+u?g#YnDFJTKqzf>sS#g{zdazD}>ctFPzIzV)RIBM1!gAO{HuJ`q$BdG=xTTK1ynGj{{OeY>SuveA@lrcsmyOz0#Uvv440=ZOZp=@q{MQ@_8(oBtHGIQuIvq#XYx}OP+jF$cW^b5T18Gmlew^!i!LKsliC@r&$U8m(s^@IFf733Jle(Qx$Vt^!j&QC3r5v5Y&Ui8xXmaVZLOv8M;T4efwWuQzRe(wkM2KLKD29fOXNnp0I^HCarPgJ8q|7^?w!s6M4S%z>l~X{0z#%!i%j2(A3y<_L4K(pD1A_822<R4uzl1FnW}sn$=~%;#$$q-`p5Vdkb7}$OgBA>Dh>6_&wG)m^#8$Pw*=645uyhj1Owm-9Mbk)Zwn_$zHHt{$v4z!hdkPlE8-IBfdLcn{NM=@`nBL+EBiUdQTrKhRGf5{VnXZp5m#9T}6d;T8yFuU{{h$e46?D-y;W<${!X`MdjN{tedios;aqLSnLpi4rZ=&B5aiF$8t!z^bYddY?R_BgreU;WIpD(@_?B1KW=gA>R(JUT1kSe>*=^b<cHu*7Vs(y3px1Cdb>sh5G+))U|lCH0-uE?P}Hise+TtABI%`@c!wHjb@`)@92ww=5UwQ9nnabSaFjM)284U_31Dnskq;2pP-B}6&5Ypo|afaBz}{e*loK7*%e=!)QQ;Uy{vEPw0o?FPtq7T~3M=eXi*jLpzjaO(!fdxgKLJ|h>B7cG-csgNJK(y?JWb^~m>y&BbA#Vw?wKt5!iu$U7j(P*Y#?np$hC(6(jP&XNAY7YzO!5$VOqjYK_eH@UNa!D{kQ()4C*8K@TN+lU08li%~uWHU9S=*S%30jH>jgY@cO<~U{G!imN43qPNQd<lNvU)xm%oX*OSr@fGTrpF(<b}>lv_-T)>qXU=Ja~`#8z~UN<q9ziwLHu?ndmaO#{!8VY2#X9IeE{lWY&ijz>=Bi{P7#nV?R}9UbvYxBhLLho#$j%gE#wfp?tsC*um%h{~E3H_5CnIobTcV2d)*GwJWv<slT_N!vtAk$^uS2u}-WG;A+5^gZ}k^$ABuatPpw-GXf$R{u`u@xCFsPPb8jmgtmYK!)T>PaWI5YSEj2T9GmKG_3P>TrgIV51z@Wo1?;ve=iqosm9>W%)R>0pCCRMFbD#al=P~E|1i%FH8DvblkK?;K#CM77V10&MrssG8xp)8&lL^FwO1mwo>Q_!72^x^)XPLx$xHUNZ6s*lQV7NY-CT%Wa!KcYA9|psWd`QX<m*q1&zfm?5KZ4L88)wo;9>^{kwPd7&FV=Ij^o(L(?tee-@kF>D(;ANY_XTBV&l?-$%%+)W9{hraf)>)AYBc^tX3rY}-TE7<M2bBi?GNCqOEr~Svw)ttO?AIeRz$r4>hkwJLQ*ZVcK}7`*ElH25;t!V{T3y!9%<88FWn`SOO3@<xGvz1z^%{*A3^E-cl$h<#^e1J#<jG+7<ibk1l_Pz&KOdkzsyVFKNfZG`#e^Jjxe($_xIM+HD+J;u0<D_CEJ_|u^Z|k2{!tB!@d<W>IKo)93BZrLoEZAk}Yua2jR|DsMvO;E(_<PQqMW+A}+@flMB(K)MT8apkmMUzXX#dkOLtR_CYnj>VulRbu9pzczw`Qq*g<CNwpzdibB;w(Tigs3cd9U*g2=xKb`XEHvk#NLEaXc&TbrRrfzMXtLxBO^6=&_d^&wEM5m%w&{)o%Q?SBFS5>BgA=s7iPB6kG%B1^z5z*~hfMlZ0hAvYv;Al8(4$&@__95_AKK#M*MjbE_n&SU*P#L%m%lOX3e_S{^&oz9551=At9PyAoahkKJvVYq|g+bO7Ys_;WPj5guPTuqkGhs(qn5+#O7SFv?%6neAOzCPIZNzg5%uQZv&Vd(eUYe?cT+w4J&GUbnH%C>Ay%vb6$T8I?yLy?(V!SvW(UU6KD)>z%8iYy#AHcHyh+OFaf>8X0v;Yea-7klQJ42uo^CbtMumUv6Y>K9d@i-Yz9H~3EtCJbNFy>lc><`T#;R;zXF0FHZl9p6=Lg^B?+hw<d2vm5s<?i*2mL9m2KF~q9OC)A`c*cKVq{}Eq8W^XC9>*Xk*c`_8)6^+K*-Kr5OCl^33C9|E?lZCIm~>eBDn#Do(Oq%m^!!xh0Q0^uY($iaSGd)dA=>QUg<ePO{(k9i<I{ibKr@u=W?s6H$1lcrUg{<GOas;T+*#*=1Bh<ws(lG>VzTQ~7$jVjg>K@MPzMGKy1aMRSwv-_qle|(_Y&q6ka@Sj;@N447z$>=c8to-ZRi^G;)JI~tAU32-E&vL!<gwXs@DSf902+F<RAjP6Q8Zf#Pa_H!(Hrcb&nMXuf(AY7^H(^dU9RtxU-uQTtGiRwJ&57*e7^Ts>+ZFo)SI4dpN1K3xTt=tiTmwoS~w}Si#W`&z6^zQ;i${G})6@?ZjB7O*jQ`sV%ku6G9G}{3$3mW3?#`;izY0S!ZrjrUNGqTHzn`_0x^T4nPAeE{-Ae&`Gsw3Ru8>oqsLUorOkjbbH9@<HhYeL=clC3N?lhEuxKUd(}IdUDxbo&Yat8KRu1Oi_J78OKPKvX?i_-sl_qb2Ju&$op7wqhCk=6O@JZKqG{wp1G2J6`2$6*c_4_d!>-n1xLn`RY_1NKs4eZ@tD$Bb5{^LBg#Q#cI%fC*Mhh>lwZ%x#mQGLc04eBJ`=G`JP&fxSu6`(BgVq?pn=*^3MggQ8+~yzn`OC=MHwPut=CfqV`^&5ix?!P32Lxae@*#+U+i@}rS~FdCP7L<xJ4$k%Vk(vEWGqJMsrwgyP$Vm2`_RZcm4oz+=;rdDjkCRg+AEjC80oY;a6I>t@#Hg)IzY=Gm|o5fyS?uT11j40{cAvC3FCnd7TkA`FcQzhVjmtCRFw}jdmmrnW*n$N{P<s&6M^~D8t}3=?%4P(ul?@9;<Yy6`=v2+k=W#_;vTck-03FP%XEnS(7fPb8OvNEV#W%0Fs)O^Zu@r=T1wwFVT?cXq<Ygrba%`R3x*{}Ke+X`hdE8ND7?BfQNHAFs8b&gp+58GQ2xZJk!|-#dQ%lUwk3W}3rhi!krOxAaO07iO~_FstVS<ka@ntBPlv2h)KZP`#U?->ht;E4f!0dH%u%!)awh`tr0nduYt(P~QhlOSxVZ5Hb2|cY`BrhO@vYN2Vc~R<P$>`S6h$v?mIfsJL;~jpy79=VFVFpkO6?Lc3c6}p{-F966i9KZJ~<%A$?OVQsfpW=7jEJ*IVqNCq6L71lRIu`n8@0LWn4mun?|qb?uxyHKUfL8jZBsf-97sj8pAaUa@4t*OsD0E7;E10wk+&(BbiOSBvHga(haW=kLNIJu5%M_+`k*M@#ozzEHIT+Py5tPhb+8MPoafCx}(s@Q&Y;$m%xU6gS91Lw;;ma5g?<;G2Nj8(~nFcJIr^O6oCvl^Hxe^=E{$_OEc^sCPn2Mj)R4s-tj;P(r4>D*YvDF3=upjy~Fd}q~B6rV&#{Z*8yrW;RS`n{Yp4~{>&tgg~gZm|2qzbROBB6u^`c2tKAfJaJ`IwtZLPz*J~dS%I!uWyN)VR&Z5nSpp5}L%Yof9W_W-3Q*c%Mqhui0vaSUHk8^1=HmOWjo>1F7c;@K(5xxKvL=VAmgv5{T@Mti~%nL<fU7$!Y#7CJ<cw4mT0DLxJMHCDvZ>uI~mQb}+Hx96HBQ~H2j%lg)FstaUM<jfH8tUAC=b7_7rfCou1^5=ibQ-5ou=p>ciU$}~ty}@l47j71DC6(bov@qXp9;!WbxAl6Q;f8|q^v57JsI>dBAM>ziPuKJd`X7>`|~aq+9JCGhN2`KfLIohKS`4vm<fr@z?3TA&0!l6q>3Z>ZF7Qy#|_su4o;jiUo@S!LJfxIYTFImMJ5KWlqJORpP@Y6w~mv6zJuy(3=Z#cUacrTI)Hp0WM4Fj+wpLrsNKZ(C>1HZhl=x8y)}e6qO_`S%&Di2#WkF7dDg<ht*7mfWkW$5q<=;O@?VG(<OaW!OPK1&ho<MQe!`3rfwbZb78v42g3DCEzxp4Gz=~)LP2d%FeP3eQmc@<%vGev!Eo<4nHxZ*^rxX`_Hn5T>4g+Fs%yGL-suioEWzDfi85BOc7KyU*UEn2z3vq(Z_9A|oXqJZ&I;a@%bDf<DG_1&Z;Pn+~X~ClcyE^%M4hw}Gj+cU(@0FcZcdwRSk6_wSZ>z*C1iu#3C4HF;&@FZvibA?8d0PC2n{gKIA|)(&O@}pi<Grd#Cgm%<@k4*etPu9&6Cpo>ve&2M5K}2*)sR3J2!}^TALhHz27zPYt78-<nk6AiN~T#C-ZMau+@*E<s!INFjcMBl7-U%`+X~IKYD%ATAT4ypihnX0p8VtT<8L*0WzPSwl5~u<s`asq4>|oO?EE$sI*%;>!V^+szHu!Puk_hx81jgGLRyRJ{@?h#+O&vF{tL!<jS+-Z&S{MsujA3m=M2JTf_emX-k2NQ;$f#=QL4iY?0c|ClHP`Og$<(N;M6yzDKbYSPBws@yz+JKp);)k#h$iF+Y=BFT#I`zd}KK-dvl>iBWP$RBn3MK^F{o<K^+mXZ#ZFxO*}F&{Q?U`uq6=irkUmqsox6~Nxh(7@o2;oFuQ@J=LHU&#eWe&kBN^$KIV4<fiV=B&-SV3kG~8v`*XqXJH@I}F&&XL8@{8C*3%tnC#<fc@Mb5OUXG&eW%KF;l@?I`Ijn;CGha5Q1v~DkgHhh0d;v5P_&4L=2f7|0f*0;s7Q55cqR$5q4!I(j0w)K-Qkhx`E`ZXIG|1)Uh`+8y=<5k>lDgtRqLG^#V|g-_^Nrai_TUUl;!}1gYZ6G+Wx)qVZcY^pQ0;bChh>%5TQ14=9<E|?CFyxFK~&lhYycBAXnS{NNvS!UCmXZ~)ayE8VcxUkz)>(yuy&7Jw6fVD67VTIv5OxTBD62y&Rsy*jX2Hc0?*h~Jrin#A}$C;fY|R#Zr@9OM37hltNvAB>e*Y+;9?u?a_j&3G{;fAi&h-HJr6C(5E>xWel$kQj>#j3!OW_IW$?^xG862=*azU00`;=Rht6)Vb^oF#!u<J&TY8te7?itc%gSM5H=fH@gmHwsEB24^Czr}QXc2Z9qj8*uu7ip<+FRS(jg;ePf+HQ?k=HEB>10QXy5*ls4uqhchsRT5D471fK`GeHh$sTb%s>$1SE9GgTwB$FIa$l{KQnp@sDx2}H%(j%K@m)TAcRbkE8rCaZ?;~;2d68R)4`*i^d2fUs{j{nkKUOjSNvHN{T8GE(mI4zPzq$~U4qz{u#TOUb=>I@pDuTLoT`S*)3ED(NN;PNc_}l+ijtJcpdu%%9<poHozWRwT%j@#TxA9JWc|<xP5wXw+gGE-SB$R=fdf5-XCyZ~vx?rGsrxYi?hsy<iudN4zzVFtE7w8wVajgl$v`gCbp;MzsOCmDDE;h!4Oj?VkFW)0@ey_$efKFExl9IK_5H;UOzT#BK{$hGstIh!7X=ack2-x|$?`L0B_38MN1p)Iv@)8eYL!LG=QR)_{WwSg6MwRv7xd9#m;u$KizBbC{-3Wcp?#l>*19q7b$M>w#JT`9odw{(A4E{^QEIHt9%OeRg$JHj>v+{uepg`t^6Jk7%I!9L(H(kWo%53YBfpaN!5Hlwdp=^o+kzc-%lVv`px_c>c92`sfkOZyu;oBrpnK;buCV|}gDuIGSn|0?GpRTsoVdK}=K>%Juj9@UaqJz6KD+BY`q0XwDx0F<BZF(&w(%d;yFfz1Ca*1)x{?E4rYtZJ=&=H{M=#(?F)=-(tKkN`P?$C^(<%d$6xI}SrHR!H+^*0o49DIw8f6^!Ikv+e#gYpbFwtJ;>Hrw*ftwNVTqkyj2we}q4XEgFixwz+jdgjg{v=iJP#@S{Kvh6n`r;cAAnH}wHI;i>ySa@E?mn48F+z2;R1~j8juF#=xOB)>JxC!QOw^KsI8Sn=NXykL*ExoucG4fHj9gI-OOq9Z_U}2lS`b+BvbivbIuzkuS)f8-*+I)CJ#=%*r4i8{gAUOoT>T+Hh|7S}X4+AL;IF8Nbk)`6*=3e?B3Ap^drk=0N$6W<>boD-s8dKYMSfvnHU!0<QXrPHZf*Fg*UVWvE=^=`6-2wV@#KP5kXSh;V_%G=cL47lu~&NwJ@fIp$GXdpX!4n3BP&amBnMDgTkr?|6!E$<cJ9?8=lgc(>HJD^8?D;F%i<ZtadBKm_>ca9I`?y>TQa?r+R8oeks%-*f-tb0$m|+ah$#*u;1cUbs+4F+VP~a+{MM|o9+;c$(jU72Gxi?sobnZ^x-(oy2*kI0FEr5@A|=T$cZbQeQD$p}*&U*iNo<2sEb&Z1Lb%h+`yRQ|pMD2`u{u=VpIquEe^B)=B(JMBPquR=7eum<!Qj0pC@42Z<FO6!8f<w*oc2Q7(<eoI5eq_m7V|k`<orKK=0$mWx+IL+m`HruNl<-alv{WOSoMt0pg6s4q##f?$I7+9cTo0<*nv2Iln$P4o8}Pq3{5hb3*Q>m($MQ$8gs=w3K;)zBAj7-f4pwB@xKb*jQX=lhi3E97!?D91l9AGPIr`T4S=(Aug>vsqnIB93{jW^Y&C{KzEampTQobOtmxqTzDteHGU+L(#;u8B0XkdqWDhTtcm;82bCt}RY8;o_C{rht0P|4CYL{K3en#khn|VsmF)fPPxc1bIvq3O9RX<J^n3o~8M6bg9YW`^Sr^79qH^Xd#eVCJOS{3L-j!Pj&-fS+h!6J)sp$!o#`jAiaTM0G%bDMRPLC7|*!TOK4j{21E#(}m60_QE=y~PeyrV@nl>Gc+mUHK9d<*^{9T9^7DvnRn`Z?evPU%_rAd8FIJwPTNGS>SUdOVANvE2arFcQH?dw>Lx?bLspjZVSTE1(DN{Z~oOVgvp9Agj+$1MYf6LMS}67UGwwiwksGy^w6@MEqQ{zR;0Qq<{w#%bF)7f`q@|vQILUpEA24r3OZo_!42y%iV<QP{?Hpmd1ADL_HH3C5a|$HpaKy)DoG*CFf@_0o{RH&D6=`2S+wnrWWfO0t0~KWO)}@se*a{ufm-Go7e@Yq&6%lKK=#_WP9day5`^cRF4(`D7`K3a964JVvo;I77&6+>w`^<74w$j)P6{H$2Q5g$H7sx|+T7({hnO+cX;(Ls!YVM2qVvfHVk)j^5Xs4R54bBlDvk(90)y2|W<&ESDpX*^iOsw_6NUiV?i8RY%QqOGw58{?5bs%C9<1aX(%`1M5@!iK8PqB;iGsG^`f}bi!<e}Zx!%44FgupN_LVsM;bx>Fd65|bK<~a79Whx2dsK`g7H36tCWGF{hOK6kLE)jxN6})&{6?{8_!AF**~~sEA-wz7yLq4Ujy9#)yT)4LIgjCJRfcy)qWe`03R6)4?03kAo|c%YYSVLM`37o2t#`PfOh4j>;k8Wl{Mpzf3r5e%U({eOg|)7FNval}TR(X0e%3fN=l~73ub}#^+T1KE)D<$pxWF5j;)FP4LedU3*N4+2vi>CIoZJqD^>e`7?4pxUa--zs*-EINFL@7zdu4{eoD!((WucK>;78LkmOe~*omb!0#fM5!Kf6q)kv=4T5f?m|Z=RWI0%!D@84V+_ns~#^2W#Wc({UbL*i)3gudlVGHm-U?Po*%M8r}LMti9FVQAH4qG|zLW0WkK=*`DPZPlk~Iev;B+*6j+?w6B1tdGcT<U6+8NLs#;I0n8b&iWDY_L1*z5a9fpzuqbnpzQ}5e{kD`aPfRb?Xk^xOw2pugDwIX&6ULVkJ%^s59UA5z{T|Y?AGIK}TCafd1-flhA_k`?<PDuC>hlh(t^AepJkqM)wY(X<F`}kGW>~=*b$xK>?^J0x5&82cap$$V*gy>`RP09XYRpA&Dyq6w3hYf*jySsu@ZCiVEt69f6b~^$KxLk*3Sp_kA;s%^Y6ZChg@s;Z&3#jIn{>e(qq`=nF?o)IV_~KKuRI!~GxJkl2ZO3_e*HVOm>uXEejeWBBwF44Jveothj=Bx_ECaI<f1;7hW<y<jr-10ON)XPRMvt>rEm-oHqBJ~PQ%DN0=^X7UZ+3fK=MGDGHS)LL4v}I@J`bHvKyMd6{}|PQpe^9t@3zd%nPZk_X$Ca=U}Emh7a?BT>T3khh;jM`Wf}Yg;ox4Mb~mVx-NrB*YL3G8IZykL#83V;|)h&36AQ*!7j3FF#sO74PQj_;B@}woq|+5A?V}D$#0^()*R|fk3}s)tbewt#-fbiJ+(Dk`r6{8-@)SjViNXDQl%1+>59gJW)kiGJRGF9>FQ3{TF1_zurdZ~pUT*yQQPC(BFx{6*i1CbCiDj&pw#gii9qYi`ch*4un|4Qq$b3gC^ETqSu%B51ZaxQcpk|U{#z0;{57JH0#OLo#dOLWM5xJ4gXSX*?8`%99l-$!UXRHOvVLTyOJ+NGarA%^JPf)~U`d^0J*I~cI*(35AJr|F&lCtNcNGdQD3iWOV{N_(My}Ea=lvL{@Bge&6)NE+nm>s&iZZluzL4!a194ov3GE}jG(~Bog>)cjK*R}*&c~ZHKwwCWH$MQuF8MKIhJ_Rg@S_8{Kutx_%`mFueIvX0wOqDtjs5i>Il1^RU~?w7k(@>6xw<D-8?}E6f1?U3Qo32*LDi;w`Gq$;dbd^!5=WbkJtBJlUTO5wC|9DB8_p>_sVL2t9R#F$b@?-_e|AzzRWqW`8Z+NKQS)Ew5}jd8bCT70d78b(+6fdhmUmh$9?3Ik5gl;EVM!sD_fOdyG#%jckCAAmJYuS5(ye3|?((f8LU%8jEN>G_RSq9dn5$%xK1u@xpuFO+BZ?*8j`=S$k|?Hf6JVr1oZ#k!p@xPa8q&=GV?-_UeF|g;Pt?6V%E`%cgj$0-oW|Uy_=oEN8d%yB%9iI%Vh+^lMc(*=B#6>Sm{TE(?)%C*SahO~&o@6l?4$3lpR=P4?6{|=IVs_Oae7wKHlXY|>q0{lJCsFoP-hQHxswnYK(%Z{TXBXfg#ajF%JvORMvM*8Hp0nPX0-Vc4l!$Ea<G3JntkS%{)#jpDQYP<+l3!J9chd_{EPtRe6J?Z)M*3euubjw1h(<O;;sSbu|#MJXh}#?5-n4<o;gZAj3V?H6|Dfm0F?kG3CR7c>uXUuk1jT^JB8MBJe|*x_U=s))P&J3w+B<H-R8}%rMuX8rIV=HtUut7Q30X))m4Zs)h-c~{{mTf+slt20zs%yGsV1BS`%F$)>>sVF{gFe5N9@$+o(23jzlp{bHl_`DVC<GNF>sPRV0(jWq8<TGcnO5Tt{QetgZpj24ff?F;9eNnmo)JvvXap>zbph!<|yCnJoVpta|O9tLUdi$L!h#rgmZn84PQdB{5;6%A3J$Pb9gRWQOE~O-f}sO-hmp$0y5)D;2=$bg9IoAe{h`S#edo=@4L)7hn`Pk?3GoAsBh=T##X*>IE4ip3ulsRW&P?5)d+d7^uw|;>^;BbJ8%8Hh4fZ(Wo*Z&H1T5CXfdJfW{aHs5EMwU@<_ql#SbHn1h%^B&-X0)<q_+(@w6_VF45Xm`mo8X%;4PX;ubvK}j4$#==;QW06QCQspQn1{W3{DF-2HQv}gwK|oKpA$0lNuQ`5i^JDjZ?;rI+{m9Ld<3??U?$G=FAB+uOcUgWos~bC+P;6h1dg8^F+Iwt)%pcvhJ*aYDFQ^K&8w2&=NBHss_KT63WsLs~U0ue^vg+KCCi!=yErb}9zg7rWuG5YS;eNkV_x>Y8_@a#LZXeu`i;gfghKZ$-IA@vKWKGhU{uOk;kg=wwcHj^t5D$}bdxR~uzdb(v_ErhKeWkza^Ga@yabJGJe)|%>e;;9Y`@TMWss7@>eh|L+x-h!zU0#(^O1U4Ugt{*KUn5kh5IV!%g>K_2%hi{z#rFCSS$cQma3tsRc_04xb2>6A)IeVTbUg2Qt_vD%Pv1Mf*R1bF8J&6ko0R__`FV5u^Ly^>y}llW{JitZitDz}8YXn=?_Y&4DT;RjA@<DAnKC<35v)W!L{(~<eoX*Yd5H+1!D?9XnYn`uBg1I{>@SRm*oxf-@#jb)!(2fq5Sb7ecg_CR(5lNb(nodigeP(b|Dh6rI<)9G_~H#NyVNi_SNfd(D19PE2Ku^`^v-#A2oiL$=>~l4C&onaWAj<e_r|9xpS9HT_x$L7uAmIU-g?c&&98hapzUBU?x&nLWCjd5U{pm1Q{ta|BcH-o@vg)Bq!^=&Er+`H47MNGR&(P>ADN)TL2QAyWU_IRvJQ%lMSA)MxKBIM`qc?!_d&4ZbvAZ!4UUI`J^{Ns5=4@8t|CI(L20C~ae9w-YDfdh)f~G9ctL_YZNVWz!3ICZ`sU2zwt(ok@k6gXW}Lz;T8AEB9bj1k=Rte^K50`@MD|iOb^-_KcC{kfiu)1tqPWT`-V_WdV0&l(-h48zafKEOc8j92f0SYj#B$OIa&&@y;gt0Ve1$y*e}810H($~xp%&rm=XIH~lu|nuhfVEm7VDA9DrLL<Kamr4jEK1JI2s7}|0q+8IF>+!Vib}<By<=3gptOMf<BM@7tzA0?7Ps+Evbt-l7gpdd01dJ#8f;rpa5io7gG!}OYg1AwWw@Dht-DbfF7HT{C-90;zQwwV2$^8L=j!QD^67R+-htZBs->1E30m;n}mrV4VFAxH^%tP7?Nko+_JLV_vq|*Ji1K^p;$8G-K0drTv72Ul0G7qJ4RK|QW>_5qS6_(IBcIp%)vj?;bS9_rU4rk0c@8+omV6-`tgb%9QSrz+3Y}}X@rr7`72M{P?(sc_Xx6m_asftA%d5BLhPGUk?A?c;@cjB{1{a+QchR>9NgVfOVzc@%4?3{(@70`sq&=PUIzH?QL$qMrf>F$E*`YQ{y7G0c1B+=Wv(8U^aqxVJLfw|s3qda+o9V3rO~G5gkv9CK<}RskfMKU%hIj9ws=V@zZ2vOy~Emqx_{j1_M?b5G1+a%3725SfqyGhQQ2-v$;L_3YMS_DCIr;jh5~qS12_6tGHE0*cqf!_iNhZXg92lcvF>hJQ9K%e!xUvW3CkVtaK4Ae#CXFV1nBi?eb~56(f0Gwcibe$grebtLTKXD*=YR!HD4O!tf2mD=bkJ9ejVC^UQv-gN>ZI<9*k@bF(|cJxK2TqCQ&qXE|(|jD?W?ycPS24aw!1RG5}lRP|Q9<9Ar01r0H|9ZZb*ll#uiok->1<V50>q*ZfSr8mZ*@`QO!ROc47C$6P(Z3D5(Jq3A=XG5IQ(QybNh5KePU5Xy$ht7d2n3ZeR$;SZ<5oVNO<*3txtZATd2Zs3Rpw+``MzEyhkbwCt00G@P{JpiF#>0eFD4lxAUK618_TnbdB=!#pNEr7`fR^I#|Uh$Z%dDIa1;m$C;O>;mdvbBlfOCEwR5FXG2`5yx^n8&UQ$U(N}c9vxf1$XoZsN9JB@dT52?kRqrx}U!}?As4dv5rp6r;6Y0<}!PJ$=7?Y=q)~^P3<k&Ze2J?H%Oo`G|)vD7e_<0h>%)vLxS1g7=@fB-B!9PrS9;TP}7y4wcJE}8v43u;1vnsKtpLGCEx|*$TRMgciLd6jlBQZT!#||8^WO+e^=BPFF=}zh#k6N+}DL{aBtaaFSh~px8>4TwoK8!6+P$!(5uZNrKP0%N3E943@W@;GuUmoU|9Ds_oGB;Wv|pMe2ZS4EcR{iPp_oyn?iP5Oc!d!r69?r7N#gMeAL$Ut(yopNP98)k0%|j3tW1Zj`Rz{OGc^_5lJsBGMg%4_b5QC8{yR9aE~Y#971ztr-cc>m$G)vP}LrhNDVCK`Rnd80-`hKZwT41?##G?1^jrPZnEzjZMF~^TYI}S&rzk;|FFsENkUx!OX&2U^Lsx;=_XjYnNHoAE;<V@)93aYuA!f!g`rQBW)!={!@CZwHibd>)gz#4gQggo-T0y=VFJ$tqdr5v^cNG51k6uDAT$!+F760O!N*)>a_$ADG>Kb`gl(k8$<~2U<9vnZM`s;KWP`xRohLEq+7Q4mPgO}Lg`u$)%PgX=y`hdQCjGg7Rd$3PMY(UFOx8a?dw-?$(k?fF`lip??Ye186a6Rgk*|Ju-rGszO+>m=M8CC*x;B)|iPH<pCrC)-vhw^b-M0MyF0_*igVU6`B)76H2y!uM8802eDMmnu!gt`@M5>;BjtCbDFu4)78W9Qu4eM3&)ShF#0XR8Tf&m-|;Bx}(M>qg?e+%(RM7h^5`DckM#CEkapfFJFg{L|f^N#dwX)aUkc;StdPl^gOnIHEoAcE&pl6{Wt-L%%+RdKnIDn6PkkW>4KE;$p;gN$bwks+ELJtv4SHz>ez<fMyI8u#nw_0tOyE*eKyA|i+?pvHVOsS<ItSlG_@s*jl0_q|nKa(+N}({~}kdMcu$VyLfmVeCEHjXUEg@+T9FCqYwwheYao$*||v*~KoGP4`B1*XNh}hF{%AiTXwiF9A3rhU}H9ox)IVMfWUO*c7~$O=uc_i0IA%6lc%fJY<4140R(gx`@_VHIz1x4AqDhl_9Me{`nlr%DhgtDDqTj?l?%-Mo1Mcse5EyboLQBKj9}F?xjlO15y=;bP4P@j@PQ<Z=n>*6FM8kie}90m)8}jO&ijQ`PrH-H3%b+42~);IKo{i@uQ{E5S6Vs2-?jp*B#E0B-SBY%(VGK421^PX&Zhn<Ip8#V*Vau5@XEtwk#RlwQjFgolO4jC^8QjI=E6HT`b0FBf*HCSVM{XxCDB=8^U`>VFc{ZuY8D)(iLFW0XLdh(O_PV&4Hkm*hx*{Pm9PK{Osci2iq?B`+1NxP&l#|f@j*&w3^z8?3)auFDB>iS?|^W%LLd&F5`_wcO1(?zINW+45%%Dh0<8s6s_wIgXKtrvKm{^P?o9D555o2ez9l|vJ!g$eF`*da~QlvO0l+T2Tl-$w5-ZHcd>eH1h$MS^7I#?+%9yLn~$jQ8|CWz-)^BTOkzV*Pvb&reo>Vb(cef3SeH^t#k|0eXR-9`D~pBxMLWI7R5}0_B(v1$?!|^J4Y+EK-}$=hpNf@AX?LwiT`}Vnq#jcWa7Z92t^ZeL;!zV|RBktnqzxfPc3ioxE^KAIwk5-c?yhxLRMW)B;~2e)g-Td6%1_e@*W}cMN_$TdKxOz5F0{S6aPg8~^UZ@8kqSf?x)ykt0(BpT`d3I7rh*#TYS`4+x^d2)G3<ItG@PsE!9hRHk7~1PpWNaEng1KK0E9?yzh_NqdD)0ovZ;2a08~6oiW|VAd>J*>V5pS7iU$;F3Z7Jg4UBuFo)a~|lQUs)x(x`V90|nAubE4|h7IBH^MvIh1$Fc*LkVz=aD%=LQBSQJx;x`jopo-$i@^-Wf!FsRz>QW3;e0ZtuTbaB)>G=6jlkbEz`_tqul9Rl>4|V((GX8mpIVutQV6$eNy8`$;eSsT+BVFJUCb<Q@7u)zG5J|eeFp#_UAAagUu~CV45Y&)j$WRsYPM|PvfD9Wpv+Dm<OC&8O)un$d`Ttr)1Mv_Ufaq5gE*NUb7GxKyA(?H$9obx&fhba)+hjkCS{f+Ul--I^`YAP+$PC12cmwBdD#kdt_=th8N+wGQ-7&58>BtTrIJ2_8THVp`U;tVd80*Dwk8Z5?ZX#aysYtLl14S}sd}Y04em<o$m5A1b1GM3o(G31d02E_ZHN3H#c^9_K9oG8;srVo8d5<qvP!+`L98C%sU~a#za^5%lD!dGU5&<!|7t>url-w?IJa*E3hI>};8>3+*(c`2{t2zIIoeNp`@Q2|nHK!b>7@LCBQwJI$*D<Fz*mw2>k_p(!2R~^?+;jlI35`E<b$E1<(foWybE}OE2x}=g4hcJ8tYV`j{vVL@A?)khFGsQs!70{yQmya6E$j+nV^a<eCr=w`c8U0A}{1cd6FjKuuk5^^U6{ax36U7l90&wpav-7x9~nPQD`zxvk#$hv`G}%jhwoSIa1k>5OA{?c9@VF1zW@ppRt5>x32nmjKKynC+p-+*Z7Phayw1*8M!~G3#2}q<BF<^C<T14h~WLM8o#}MVjV?@^Z*bj<){qDh9XP&0!(cZU%$Q^s#jEOmE+~4Oqz=Ma%!>JcGm^ZCX93v>;=vjyjFWz4!GH2w&-~|IVr2?yDP|w9o&4zNX#>x()qhRKJG<i_(y&j>$yCB_Ml=p935wuI1zbwaD8$Qf0Mbk&^`oAEhw_K6sC7w4tLchg@&I`gn9$|gy@iHimzVwVdHz4Xv`=#=H~N)rzMxtiwLS#+*YK4*f>HdPF}Az*xuDc0Y}pjd1UeI7CCi;9U8o;<EA4W>eQEtgC1`4RDXcGiXuqBoD(rfe*YR!52KQ0K$D!dHy|M}PdVfFzh4|^nQOd&RM17EZd8ulH4$OfD$XPVOrjOy1(v_{!Q<>veb-QZB@zf-baQDHeYaEIrNFH9nJM5;$qh(}wp=9Ihd4Ww_U%9&alIu-6g6__25Qu0wG9DOnKA;IwtO$xCW>wp2?L$8bive8#5pnYuLc#fi>aQLwxWB(XYdivc1ZW6xt21Tv@S5b=k%jeXY@(?<S;6X>q#j@pta0aBdixYDVVS7e+FmeFl!#JQ07giC`umpM;D=q1Au_2lA6c&X6vixqlKZt^5g3TU1T%;$|CFAbkvVi8Nx+GDUd??_YEv{W}a8nB!~zu#0SLbDWKrDq8tu|79xb!?Rdr$GLsWc3A5&>zj_dwST6~}Cp12rKjWUbmvXGHlT97iE9N|Q%u5kdNbiJq<?w}_fq^O{YYhqSb*Dt=A?D9pG~2lg))uHj6&$^uiipbT8k+NP?h8^Zn1r~#q5B~sS5wV40sa<aeZa=y)K)GN>)JWeDkj9b!S-Vb5C)77?C;STL4g?-dFFIHjSSuxo>>As0L~oB0J_n<7a4#pWH>+#UjS&hJIJL0q?9S8lt_t!Cg>o40d4_u0Y#Z=kd*>#2smKiQj%a~KpS)cWkQSzvY4V%;^iafLq3tYs;|rT^kYI0ZhwV6dneQJ>Ms-(eN5!7LLVk#s!?4$Os7K}Vp7xVL`5Y^^sR7F<$F%{$j@=G@CQi<4HHp93w^Ustz4pePwIYE*sd-+$qw>KNUuJP!bro%aPuh(J64L-pE1#9GvBMc(M|)kn`k={uHr1Q;lD7b_=(Ak+EaDLj4A0nq|S6nG2H4?u3bEf7aHM?xaGLK4qDQw`=gX?a3e8N8icWldBQR_S}J&uX>C#bte1+O)st}wp@qa3lN6=<bhDPDubLK>;w~s`hCgtSwba#yg!P=9kniM?r0&A>@eq|v#YpT5&iM#__6jRATG5DxQi|hS4Z|6eJJ*UavxCT>kQN?nnLmjt$gwC^hiGw=M%GNS^!p?G%JHN!c{)SBi9f110P3d9BgPOZ(Abekr;ozN^HU8UO+gRW$Q%>I2q{m8PYw_m8WIf&fgpf`Y;lvF=JL^4U(IueqqYqvBYH&VEsC)tRhP)>{-S2Wccx<2$o0~R6|1Y=X8keS4lAcwMmjoz#$qYU+A2d(r{uG!Q!wfhilt6M@sNz2Z-yMR=8RN3iJ`C<i?L>xpZv9-mDHs~h{6fQ&@@EqWf%$tg;D=Q#>A?VkR1|k`?-f8YtjixgHzfjTJJ}A;ChQlbMO)svvC$qYk!+M?odp5u}11Fj7k_Ac2jnUV)7M;Cfe3t{!!*BZE7k=qn9O?M3jZQyLrdK7>@+|;U<h@jhZqHkGZlholIJI>Z0}2W8*vpbnYZw$WC85OKj^R2{oi~hA?WP6h$AU+*}uFVcC=^N@+WiXAymoVlE{Vnw@K3iZ1hqUw-5fy_77i8+RI4=1(Vz^p?y?W7$;y7^0SHu4+E%matjrR`cP@e$2Cw3>;5oC`#6b6k3TYU%5AaTXeIb6GiAzQX!Xtn@?=ZY33^0jNP>VF;Uzi9Hl&lmKQx%v@E30#v!&Uj=6~M8P-ZtX7{<&8cE3i%LOSBGxsy1FqO)x7>PEd3PR*5DNs-q%|u2O&qgw3dz`75DA~N`Nn}D1v$53B$ck8bI%y-Fr(ZE%#x3EyL_Tgt_)|!2>1?>->#mnWx++@SC}VVz@T(E7KAFiJqsE&@<v~P~Bh<^tgv)wlW*YbU@syQQl$MGrOGaq3Ar&8U%9zA<9ELP3{$^gfL><%BAw6Wn@izsDs*M}s&X7cE2C5UwcUdw+s`J9XvoTwGMPVrFLeI$+Z{|cZ{aG?&W*U=ul$Z9Z;z>x@9&S@2K85_|qQfeM^0P1AU2RhFRA*|~x+YUGU7KVbS9PwU&!XlbStDd>rD-W7PU%L5)mM}oYTXod?U$0Nb%=&UWlKd5jnwPI2BDMe(P1>q3?n5cN@Nx9KGQ-h`IOY^l%LpPOCw4oBD&q8B8qV@MSmwaYEg+Lm49kSQ5A}av~76lj7&WCpou$=shMVlkQy2ht)zHs$do7R%499;Fh;5N#%ekR@#8{gOi7z+f`prjkzHnKOu1?$F)7x($0Eb18Ch`jOl*Spgt(J8x9}lG^cy0TC``?)Jifv`=yjrbl2H5>-wdYW62<cz@^VuX=<%+i#y_jmn$=b#HIbD}iR;aB(-p-o_?>7v^%9ORL^9HNL4qI3G|1Y^JS%g>jVYNes%ms7h7K8hRridQnwWOT+Uxtzw<SbF5jCDh?&jiRf>Rdl^;i9ho%BeU6f!4`RGZ#zo9$Q(X%l=JpEDh^n0n^86Un51`7;Z%w$ysEgGy`-i;tJYeAwuHlQv@XRC30usx&THWbSBYe|wRKb>fg^(P{f%GP70~`fTj+#cwg68H*fh?IH4mNPXEBPFM|2grtnpUov^oMa9|7BjuPntIxx1l^&kGPtk)YpHVEYiN~>WMIwSTBa5>YiczSvOU};TBm<@iFi0SX;sHsO#K`6VRD+IDN(#l(coYst0cA)cXaK+fKrk~iGz0>I00?L_;cnhLt+|jZm)M!=>~&YwF<_npZW8j`+q@K^%9uDtmw-8Dky(B$(1=+@_GV5N!Y>59^~85zdn@;*^MjH160zAx9*$AulK#a<=Y@#m06FeuqA&qZG#mkbSD3h3kr=9ZWa~o?>!1QK8Ee-#H0&6xd@PXNIez9Jk43T9J5AS8HTQBTJrCj`382}OI^H-4Z7^u>f1+V92Wl7R{cva6KW22L1cw!5C}C=2r)$3o+lres-E^304#UYHa#8O1yPRW)7g^63@s(_>X2UiIdL`BJS!x?M!2(3wVq9g9IL0J89MrYQ##()O`iBLVu>|oh$&1_3(6=5ebC&rE%n2Ytkjw4l{>t9z{A#KaXDkeNJm*qJLWZj&M?kB4z@9lBcy5S>Zm#GuCk6oGW(YF#pdmmB%`^uynv{AgB%E7{sV3RSP;_KrFSe5d4a|I3-xa4#fKvJy$#%Bg*uRj&thl9y2$o*p#Bgag0?U?G86LN2TNp{X?@3*UQFEttq`zFEMRt!MdB+-uUpQ4wrQlb8U0Jo)=vuT;Dq!waNz#J^o5go`n8C^p-I<3R-f&^LEw3aNOIeY}pz>z9dTzeBJpml8@jN`c>?^7vq;gTQb8QSjDwK1#P|gF8GW#G5qK4Np0p+xtn&hR|_Qsu^wp~5Glc9-rXK6`lxoKRcZGo=hywO<CMOt1*b&}p~lMXGP<=x`TX%Le^z~{3X{_i!l^G`z99RyLL>?^5Q*KPyW>Dry76?JtmE~=O`Y<`(}Rpw+#yb!-~Bu!M>GuBF=Z+M-wS^LwT9ff^8G9Ps^{hf>;KXR3kD(az3RF)G0&$f?#%0?9x-`$Y6-0A5G+w?E(SQP%9mglC!r%W{6vhuqORI)B9aKKK_5`rJYV&Krp1gP_}Y7xPLCjGmh&61OYqsKx~&c?rH$f6V0Ghteok*f-z<*WT^2rW#zk=ea;q^ere;>;QV_%?nG<P;YE+43EJashEn)_iGX$#68(W%)c-7<{r8E*BcQkkG1%%s>E55ZCtSzdUJ+Vsipxa8rk3zq@R8F_T%$3tq~^1VPfH4Q6JIqH8Dj?{%?p%Xi%Xci1=F$~vHL;jvtmoGkMPE?T$KIb&O~oalF7rDZI^MQBUw>BFee-H(HkuzhFVda1n{3_yQ3YkXSgiHrbb3KPmKQ}}92tAQ5W{$0pQaw2g%GiXJ7%^HVm{~8)IBecH;G|Fl#F!eYGz@~;^uC4(>*Q?ANIPXdH`xQR|L;@UebLyLE<TPe*;;loBSU%-kmu}yv>75x9U4Sba`=0m1WR4*YxWx2s0DXlwZ%P9o%;V`{URJ=J2IiwoB@VJxJp7&A?>$j&4;csvQ3YrKb|^Az-J4D#NZ{jkzYU|f9`MQqR{*N9Lq~##Gl}s93rx;IXYkHBsiT)M;&D3u`@UY9UOu`%E8oJ?-<$Qc9e4v%UqUg}(@iczY%vC!w{tY_HJ$@vn}I|6gv1rT&BjCX(SAvn#Kd9Jw=Kt!LLeVfus>fLt>=FJAzlH+z9M*D01a)xG!S?#07#HHdJeUP$}80PN({cV<SF{IiPP$%k@@Fu32!g;<#9+cqCIID|2){%RJL~d-!i0u-ll4oY!@v8DOi%N{+flz>T@e8TWT?Fua<dv$G(Ypn^?wA`$~Ox+U^XiW48ly@SArFzP))}5<v2Lh(*8Oc?n&PWC_!~%AhpP<o$kr<p;)C@<P<zvOOTrCmOi?R$|#BV83+qJ{J@w&|-ar$&G9SX$$PmLo|}%J>C|K)Gokp$6np_FV9l_UxKv>>rG-m8XqZ6@RL36xc5RQvW>!8>a}6Z>e?^7Mc)T1-GvC*zytfKP2|LmP%E?{ZX0NnhyGn#xnK5SFZ?Bz%?@#Us#tt_g$3XIX5weZ?&zXWSHIIj(LIMr$U;ZAIj80|ir=|Q#Uz^S4=WtCL*k1kJD>9)`CJi7{o@NoN0(;&R`cD119q11x35BLW=yTc+$#!K`Fy#Nr3w~ks1FdP+0&J0fdY^9hgkk0ttq&(^!T|))2BiKQw%_MCUoP2>0s>t@WFa|+CKQC+c788q#qz@Sd@41H6#(bZk;bG;@n~V@BV#)RAvrs*<|Il_qO9twvosEv{a`n$I;}0);m^{Xw~az1Tt8}`wok~Y{ND?e~pats#BdO2v<r9<`|x3Wgu3k)8AS8s}ZUSW>W?T%XYA2mevIo?sujDzzI*e5ot!cyG0=?iwH7VN*`KQN;b2Oe&pVv|NCCJLcn7R@bOz=>Kq9q2s-OnjbVMA#gtrc<>YxyUXehR{5LV!OgbtjZxrl}h~d!^A8zyVmRI>I6hK07ba?*;`r9nXZ|(mn{ub7<5d#Nj*Qjd`AjQh5m2f@#`DrCNDdURuO8VfsLm#33Hs>;HSs0&VDos_HoC74$1!7(2)YQ=m@Bo<8|M&nz?W+HR`7iLYZ8&~p!2Uc=t1C+b2F%d%JC-Q;WWfQbrFO9mc8R;8QNt`d1`ujGfTZrlP0s_o+iq!C327m87RTP;AQhbp#j^fVGL`ck{3uoDY_lu=YV#3xMx?2qPouPG3x+99buMU^h<YjFQf)^Oh$P^>*t0a|3DmxZ>)7gRz6sM4Ed^uDA7KVzHq43Kw;QqnHm~$qB^+abO!J$nC<x~LxoZcgBLEUBW&@$!ba0GUK0pr+8zAgyTy$+ULsbeoYtZ3Jy1+C~XN?Y7GR@cRNl3zer_VD5yet!{MiJBm?q3EsC#}b=b&{|(az_8zYE(acrLv#&Ti~H=T+H%y5c7X&t;r6k521VcKiwIebRlbT0&HH2Xa+c3huM*&PES-zvyLM@Dj;bc$M(iawbDep1%Dq<^(*q5_fBBJY|!0%Ch<a-*+GCytZ+z#dv8uYc>tYewuNL^%|j`l!?w?HE(sV9;~x{1N`OTT;jYr%vdYYyZyE}iUAySDCe94yA+RCjUu^|m9AgU)V>*tZ07jyBy;Qo#=6lT;wKaY87Fi~@A1-G^+*8r=24g`1kW!8S<+PSbxFiEjL%tiP!(`9)C{_YMZRVzf)s!-=i;MOBgBKORO8Ry#@d^0mNlbQVm1K|`HvP(yK-M})$t=qq!Vq^&c)qNk?cVbx-zPbamoj~|3<|tFGL(0cMMswLEVJp0Lb?gbjQ>~6B)4QuXfGO+;3?!qI2}0M&(T=Ply&%hZfCs=|7zuRlsR)Aj+=<OO}PR{zFp4^I}F*Y;^W(M1{}ENnom9mIm(%jptW6wCK>=@^AF7VI3sxsUr6yPf!rKowdTL7uy~&R-CB{oYW|F!lQi0p2`>dc^mrnV0p+;4AC;Wu@mCe|PROX(t*w|v1-Qt}wlZC-oempTdS(BrnFopYtD#wE`Gv&il0QskW})Lw7>|ut9qaxIKpRdks{a=`#Nn?IazM27XXhG60L0XgeOWNNBHlsN?%5F=>5g+TE5G7AiO5IdfV~#70mW)9>ez)nNAhN+$$YWb(=|NcVtUL>gtc?n9~ctUy*fN(gp9%hrVmo%AZoDZMIgDBIa3px|MyHV;*WJ1m(KV9C$DUfm&enycAX3s)w3sOE>Es7s}X>jb%34qiiJ#-AYq#72YU<9Il$`}%)#rGJoyvkpm+2>BAqTa)M$pRtp4MNFr@Ba9ZW=!n7H-SEZ;rqD;syk(fd1PdE?#_8(}xIVQV#%!Gp+U->){qTsO`sR+c|$)OX$$xUFFNHZ{tM;S#r~f2uGKdty&BOM?=fLHWb5Z~z_6p?qicJ*sm$ne5=gk!AjNT&nt%Phpm-%EfV^7Yw|8#hTR-%{Q0($1Q3?nxk3lIL{HzzYs;~Gqp|Qmf05PHdAH5R@&{nG3|&fUTwsF%<P?AU7IhM-m4heyhY#n%Tpxj7pV%36kw9Uz&WUVE?kb;Kf3Pk&Z}f2e)W%?hXA&VXW?=%R%aQYk8kL2X<0L|>;JIVb7+<`eAJ*snzsJJB@D1QcBWL`ON%IWx5t<con4rLFAg==JaQtQRM3E1{Tk)m({xi>adl<2Q-tr?iWDOqk761We~_EM5c@2PllXv_wQ14IGPiUdt;}bY_f%q8d;-fxC28XO0uFg@LNk}gv>Mx-kt`Y;o*k<HYZ6bwB|Vupcr1BK=c{zPK{M(~Ahk`5A>NPHYDbv=jfz+#Gcw9X9eH0M@K3OjRTE;4Uf5D5hdK^fBqc!KXbV)+M)WwbG@+jgU1FAs*9G#>Jjed@+dxy21HN68m*i<O_gE9A=nyuEGLzSGbMV;%<hHl{t)~~f2Ue{XeL1v@T<I|K5wl$6Vw8s9pLD9CE?nByAtGJ1i=6X32;R`M3G)4B5sXmtaceYu^VH^1YDdqWTw0-v>W_=`(;=nz1(qgsdnr*(b|3`ONlhBYTnFPVR<x5gpNyLds3>PJ)syI^Efi#PfHHV~^k;th!;HdFd*`L7F{)vj_|V@=T&Ik6KMWL!h4$t#wLs~Gq+4f~N@anW&X0}|(wLYPX=L*d+jOaTZ{%Kh5&|I&$$1I=^Bm7i@bE6x64Kv%>iOu4Bd5HG`lyyz>wC3(?Z2(qqmDIrced?6FITv>-iU^U_LV@o&U`<`8P_rKTf0fNU`;87qH;p&nXndrIeQq(bsOTKwgn$`3}nPIDkD)JET(e7D_;n7nZOQ$#)(vSIb=flZmDE@iM`Tn!i2a!>&QZjIHPxROtw%3XR+tKFDjdB!hQw8T?xqB<By=EGr-!K(fQp8J%t*87z*o`q(1nWT0jEXNSlFr&3a|m7qv3^9*5AXS^FEn2LOS}$B6<s63LDV))5gei8`lJSOh`fQO_+oPu<}zMv~daK2cs1(GbTFPzn!Q!GG7kNVy#V9xC4ojO9>x($OY`LA02yn0G)hpN}o!AZ}_NujvFd)9k_LQsxL$=f#mA3JUjL?^Y4}@1i6zj<fcxnyWy~LGWt+EyI7_%}C}i89J4;^zO-lDH={qqY1Eu#64QN*Yk8=GoeVAy^<SXi#P@lwCwVQaTOlJ7ajYfFiId%#K@Ka-P!&uWiK+h2^=@=Sf9hYY-{cU(8<t)0L3eUto?s%dI!?OotWLUv8}6MzDCFWpBrtQ{By?kadPNynMEm|$}6%3Wit=iO2m}!ZG(Gj0zLfQGszP7J8K{1G;4k!YEwj_yoqJkj190L`^LecmXvvogT*s`Ai7ZoO8<L+RW?}M$;Zf&qhuCWlT-K!);FCEoi+TTUHcpcBZTZDr&PJb7cSlbGK!Wp_G~)%`3=R`eLt$wr_^28PVQKod}8mnMOn!4sb0}X!1^dw!2sO9Dphnpavzuzn~fP#eXASMk2<-%Z)nmMPICBfZ%b<VYj34_CPjZr;SVK*XyRa%ueb=t<q-#a5_AxPOib|<pd5aMT3#{5;8Ljgko!;M=>G;f<JNN${d0z0z@_<lHty=X1C}$CyGn;`OTHj_O<{}(GC;?|0NAv^1S~`Gcbr>T9`i;2$Tu#J!cD;Ng+Vys1$cPz1VbA6Az{EZEe8Y!)IylE=UrTHoO5cjeRunJEqgaY8-Xz35{LU8vuJa&AO@;Jkh`H9o$k%hg$y@PFA1M$0O+1}W_Ca&`I+;%Qc*w0fLTuK{4YA0KTXpJG;g{%XQ|EbN#l>QAOW)k7)Zepg89JwUd~PdW14W2+yA>puS|uL-}2nWqg2$!Y6(<P+GW;N0PurbfRFRLw}4TS6bMJ>Nz0}@#r{7v@dlPIT5bHL=^`3t!c;kHutbj{wZflq5}H4N^ym9p)|10Q@P?8_ZvdHe<QQ)N?lg2?2nX4QbDc^HYw~YIE}#0o;S;M_#DCr$51VfVFB;MSyMO^KnCClCuBAL=diD1XXUhqomGw*;I7=5IWcgVb3MtA(bj6SQxPTp@WhfOGgVF&u`rp&O+!<CZ0pnI%2^uvb0UmzWCad*-p$C;$@!G|x0I*-Jqvhk|e>$GLiPlHmw7~!;_WvFHA??4j(NCcpuk@i6nHr?RB8mOOO<nzi45CSe`z$e4$1s?s4s!p)(qcw15$#O@nc~@N2D^}x{weS1Aa;6k%U8<D>wmYkZAw43!P%KMR}V_d=CW?urJ`A|4QJW_FY@}TlOK=&k|X|5P8ugbPH~j@vAccYedzUR-r9OEo_5wPy0xHQ(G*g(^Kw?ztS2YgKd5}oN{DU5gYD~kA#Hv<|Dpiu`y~sDKIz+d$?>1oqt&w2vA<PorY(F<q*SJaV-*Ng=erTT?|HnX24Hh$yCm+J1ulA{m?mI040lO`=Pezf>6lQX8eqJHaFwvP4$1V=k0Q}c<H|aED;DvpYhScY`G0^#tTt6TR|S-;f|LtVgfjpZH)j#BrH}*cG)W*kHzmm?8ZyixU;tkLVgToO{<c|u4qaNPgJVV*?I(PUiMj1F#s+bihPubtv?#~GB=!Z$OsmMM(V*hX4wS_jBwrtti~VM(coCIiCBe}lFRRiVB;PWaIsJv%4t2j9@n3KWO@-kQC4wBt1RI?xVnKM>-rURRh=;gnaeCu(+hABd{21I^Vt9r51&*1U+#ruA50M|(p~GZykG8w(7F-D>Ln>Sdu_nfUHN%94blC9D3B#i=jH8+RGQvnV{T@R`O2#EK&SV+`H)Slu)Pw^$7>^gX<~TI;7yRggK^y7$Fy9zJV3I)XxFK1J>O$Zxb<P=y1Y`2-=cEz(;e4U8%jH9+GW{VanKdDHZWN6ks7w$$T_#AFLgnH5OxK{XRoOGF3gTZ9q!9s=G=&2OC_$l+Adh<Xt+bF5Qkdc3?n6i|v&vK=W|Y_sK?y1<8=v4bv5|D_ZTniNBE$!bf%zZn3^a|PP>cv<!mdvly_W5x8OJKU5252bVbx@^0vAL=Bl^{37=zuwBp!m4sDc_lKXP*d1cHpANHIyNbi$}qieeZ-gdl>TQDj5{5eY?tBqaq&I)+kgIc`|ip4YQ5{tSI~lDMVa2}&Sc92A&A5~G(P>!Orb{utQ8H{U<ABCrC;3uvu2r{J)=8}3SB$g}lKF$dKPfs)cmj@q!~cdqRCwfu>y11^=n5Lc68RlqBmbq<Ytz&I^p?E}&Tf*;jVkx<&I)#R8_5!=wl^T|)gYvv+I@8TywRN{}<5)ic01@!7i+RYlr8&Lb2Ghv3c)|_)k$YA$nEc08Lvrh_^Q)P7{hK|#Ndq0|8fyD|+z72j<qW@MCagkQ_d<YD3;zAC$U*V!W2lD!wmH5jsewUFGZAez^jvTa`%?9rRn^lpkWe|{u2*T`l@+#CrbMW}Q572F@Jh5^@;%~tHsNomGxU<qAQKq^)wX7rntD}Gt@cHwyX=4t3ZFJAxc5_FxGw5Ao>;TZLhOH~2Di=ta0RjeI{K(UH^-a4a_G6hxZ|wNEz*PPDj{n`*j69B)js<=f3dQ|*(bI5;gcqYr)`#3*K069k$o>G0!<_uooPZ@+`2s8gw3;+Rd~1`?8;1juIB<SFyVvupu(9rRL0SMozH5<5QPp?fpUGCiDgYHDY6i8MPGZkq8}lLU+MII?tq2-Wq(}>G$)_QC!lsNReyW{deuZ3hE(f$dU6)#0h>y|tU>d8?*_|7=Z`Y)F*rGeyeU0GJd_n4bU!OrE&01FrcS6XlV0;%7iP9I@`*s$vW;`j$4|BK+23|FtV1){RE|>sNwiq|lK);*v0%Fz}0QEvSMgrMf^uwgf@tDU?Zvd-^58pk`8tXu4)C!3I1L1XC?MciOapb@&fSiqXmL~SA{E&5br<ruiVgcTV)@y)`<bO&LS4I$Txb>+3+dSkOflv15&qZJ#gLqP;R({(^0;3Gc6{bA(%z8ye8)+chapobW>;WBB9w12V+E56CmUhY)PemZgDCHXG3HyZKE(1MiZdGP<0IG`q0o2`Tl=INml#2wY%9oT6I_hQjYD;f7lF!Cg<v&sr6XQm&6+vSQG5eZPb2Sg(pCd*tQCP=H2;u!CKdwLU>4VsK=2h+2%q^|Vks*WElL*)49joaNIMZh@d3mhKo+J{Em9XF2y|aw^lYLsubOEbTXr1Lx$xx=nE_Phv<iQKEWGqMG$RA38Ebz;Nds00k(K!d6&Oa0h&P@!c_oElL44tuz@o!L=*i9z|$MjuL5<3>a2(KSQ2n-Xr{Z>3U8wb4(JngjV5w}Q41JBxtECRKd{K5wU=*PPi!0S~ntXwz73jm2G7}#3b@P=UW7@0Zj+uvP!-#RMK#5@RpD_i!(xzlqj-<z_@bYk>mE}PM%b7e;&_-UbleX+QJU?NG$F7;c#o}wc<Ik*-%CV}jv&q8g4I_)AUl|x$=>o|7Pnr9xUmV$vkb#Cq$R(@UBWl@03k<Us3pzLr3!s`+%SF*(XREdH(-5e}-^g;?hv7t3uTe&J(kW5!O6QzZo*@l*IwybZ?{6RvSkn=JbG2<H)BqMhQ=z=haZE>3^y+OvU_(s??Eb8Un-P)AZW77~aKWR~)S&<+>LDxSb1UCzeJpkrmUL^3+qz%{?x#0h6LdN`7ElnYE6$(sb_ofsZ%@U2Gh-@NkrZh$XPyk~9wkFPrZ<V!gd$*pt-d~)Ii_H7KmsjT-Re#hwUewgy@7m|KC0bvyFFUvOJeGT%F7L9=#f`lAY2mHz#hj~(Yh9Y|-Fl>l0?k1vW1ub)F4R)5FnpvGI-sItWK>?!;VE@m-`1r1`#nmHd)bJndxx!^H)j0iZ}+8|x4d}a`d3$fQ_juRT+O<6+e|%}x%;}lPBE&d6Ij@D@eo*ax&aBx21fFsF^Q140ANNoQw0X)l2Xa2PKji}tI4t6fuhTFHWO{$T;yxBwF@C^G9gWe(~!bMFrkd5QyTFE??rc9A|+xxl7_=szPg7PnnJEu97V`rBN#~lM<YOiSg1@?<w1EqB#RNoC`@&zgG`u1-155jhI=5zb=t|RjSKW?v&%lyWL8U6HOuCw?gzwdYi5l0qumFTzlFz#ySVT^1q}=eLsC*197%$esIuHzN>VBe2eKiA0Z|YmIZPphG{*;mfHVqY9E3s&62yohBqAarfk+SqNm7tP2XC?e<s}8e{_3M}AriL--VIlIBq-H8Y3cs4yQ9OQ1r^k<CncIR1;es{3{Bw2I!fGF()0RuBO&Q9n*&>GSkiZMwZ<(_UtN0-1_wM%UUhTvD1d{V(oK@u+5>D9ICH%qnPAdkTh>cs7|?OBep&Z<)0qH5H_t3s!8KU#M(meIj*RP!gSTSxw@ySd&L+XFOwoZ82ZlWSN+k7K-B{`3%Pdb`Q<VLf?F^bqaX0oq-Ggar(Inr2oJh&R$#Peud`*w?QSX!wFS^Hvz_R~`P|DSuXe6InXUEsYJD971y*`e`M$1YS!*r5e7QY0!Kz%XI=1FjZmju>pS(_pMQvM@znStqCCw*O+$TXBjs%I3Ey@~ShL)lOlh3Nn6tO$J9AawGCVEVFE>vzU6_S(F0=50dRyV&ay%6VS8mkFd{)V`kTFk}zd9benK4cTEHRPT0)*a~IX^|sFQP~Zp5xeayE-o~UIekxSgE3oz!D2>+xwBUU7|HY>!5tAXT=^^Z_X)F)mhOgf~BDT}bjXI?E${yX-q7}`<i7p;?$=WRGY-Mdr7C0rod=cgYzV7hisxB`^6q^#tZ7Oc`GzMgJ;H;oJ0%quX_V!_x5yCyEK~Q=A)GT#rsp@nw;Xt4lI4Hj7G%&z|&V*=qc)lo5GhAK9#r`iQel^&nAh;&wq^%P>%A+M4c2GKs6LGbRtgGO_PaWWL=`3q~IZL;SkTz(<M+cY=CUy|9H8-U*G=#%EYG;O&m}+1^awtb+0kWhQ3Z@){2l<7)>kIqkl5WCP(H1pdkphdH>fB59T3el+v)}?PBD#SQ>T0qD6jmVlM<b@-2-UKsV1}!{whdQHKR4DcsGT{iZVXynOrUMpJLJlc$6A!TfV0b4E`S==EztL;;d>(PZ3D8>{F;_ci48T;2-dYNus`O66w(A*XbJs@h;JH5CLb$+-v7CVe+O_dIyV-))*)NoiSG017|Of1h61U5jxc)FKbstfa;=?e`SxhKwP@}&KibUGo$X)KGa0JaQtUX2FqM19jxKr5fe^dAy@+`~$CJg}aYK!Y?jJC)3wzV7(S(6KmhaT*W%Ux^P?3`KX}%YPY!93S3D@ZH7t`*ea)(My#S=G88%L-lYEVY|s=~ntb&%12h@_j_z}8HL#5o;kS+)Z)z6L(u2mmA|`S!-(^AbKbMBo)N0R49Q=jjp!Ti|ze6eL|bz<Z<ycQBZ)<|AOBGj-<u5bBr^zrM={!$=@ejak<#9s4apj}C<!y8QnvJMbfO{DK70$0J~Z$ODkljbx(&s)mZwkiT|VUBPtLK{=VEM=AEUxfu6=#loNX{p18-bP|wmoa=o!4F=tcgyg%HGimrc+{bdR$4rB~PbePsj(art4j{QPk!RNO{zLntF>HYir1hrxuaw9a&!0*!4IvN}SK2S@uYWuyxcV8{s|x5nGh+m0&{lfMUxD6Sj!5-%zR4_t61dd`L|FOR^yUSZ+Rw$QPEtYi?t*A?cPJ1-4TvOL9)Rtd+<v9wQ3Cj3qw?L>zQAD(I<c*x1-ATF)qcg3?I#O9UKE>U&VJ;StqQIxb)iY6E$}rhkG}vP7eK!to$?^p!ai=?bCE4+n=S#Y@D%QUkQ01c51@4ZjA0Aknz$T<x}z0FziRt;UxC&UKDoXru)j~R6xMV7h8(9sdYse>1D2X7Tx}wo*~}O1Mw5#_7j=#&*GT}_&=Yi6(1K&ox|%8<P6K_~{d~|r&!4Is>Zb(!+EEr{eGdaxrHie2_F-ai>0mWnDC$v1AD76FBk0hf`KGlOtM$BbSL-LDveX`!|NNH7aCT@el(ym!(K=}M{BS?~vgr!eRsoB*30m|f6Xd-Tna*NAlQ}is`j{ty{sh=2CGE3b5pv-Vj3~e{ws(926n#@LvXyEx?}!=qcD<@9u)bl~QkRWY{>gL9=oX4<kIAaRJP@0+%e40uOO4oB1^Hb1B6SevBjgVe*Ey_(uN%v`q>u#cb^r#bekkCu>H*>aN2PQ>k7gL|l>26FeorR-iTHJGNhCsANVjx5j4=jl1RQn%cK~ky-iM1a2gAPW@;qkF=N!*DAMTMwPey_t%5gp%-?z!Axz1Wc1D!t%yRIzBNE*?xtTLma=o@#9d;XfFJtA}s3D6MDB>=#_w9y(Qxg0>3kgzIh%9|!<1PYL&-gd$F!X><vG;&OYfq2Lsa^9J5C`Ks4t`is?Tm3VOWU)YLsaW3QH&KzGq@PzM5AVNhf}`Y}@p!gQM}sh;Cnh5|8D^6d8Ag+w)KF&AzU`aK^EgHBNdD4$Fr4Cf7I<XQi4Kvi9iRiW_ukpT19l`{N%L?^%>8+D%P5ouuaJ-PxDU6*i21ne^E~@LFAwlPVLMqB_4q9TzZ^t*UjWyywR(!bAv&%e!pog1JF6PeT>W0^eR5o*=uYa^>8U}je%7A|6_|P&ttP6ner*(Mt^N?o2i-uy<T5*i&M^#z*kKnJ0VSxJ$bR|d7abIRy|!i*S#b=L@|7_gk1WcTH8oBX@i<j}QFlsvC$1vJ6pk5pqSgdXFxJSLespukoNCu~Q?>s3wbl`hxAJN=q;-`5AUvs#!_xdl*5;Ha6_#|kXJb3<Beqtmsl1#j#B)Z5*0Xw*AMD$AMXjZ%xi3X+wd!=OOW6;FDX2p$dp1d-Mr#u>5F8{E$b%AjC>lgyWYGshapI9=6cd9wkVPbG5OG9AghT=nQII4_h68=}2|l)(*#3u7tgvHKY0JZb;!I55B3N?~azBPl{q9ux-6TI?IK3CN4_17RBWpO#^F7)gbqx#9gp?q%pzI*WbT)<Q(SIt;>J@=5J6UA$!HI?Ya!d0}5t=aWj>yey9yBtC?UBIuVh+IL;n)~o5zQFz3O<){MRbKTRRWuV6=stfaG;E_l0rMrsP;tvsClrjYl}n!V*~TB6y`iE&^o%b4xTlFXT+IiZW-3@4~;HpK73WJL4l$5i`f}RC#c}mY|L?iNCh74owLBK3^DXD`spg)1h(*yktBtku!(H%xP(7+n!4MYt|hG+kOLy1*L<M3Q@zWmK8w2tSO_1VZx^m4V7_ca)ZcM30YuSGJP*jN{x8&T-a3RJFU$>$k-roz4+sQMB@-2>o)2$59)56{?G0{1DD7@QV`<lbiMv0A9s$w`8uu3~@+yZmk;VMU`$uoDcK1R#bOqWNS45lkv*4c$@CVmW0}Tw(_^g4F5H=8saswrKOCD(EM^5|c^#V=ZZWjnQjj(k@L*+YuSTpL0q!_?dJxxO_%osFVa7lhl8I)cQ3D>FZCw|5l{4Ow5RWPRtyu7ytOE_Y<I8WX(vlUFD^|>D^7DarYl;ui_;pQ4iuo;hX`Qid5KWUEMPpZfE$l57CA}dAbWvd{!_BLV?-m#l{+zY(FR^$<5Vbsi#p&x-XND&0x$^ZnJM~}Mw9@8SvLWE-yaL1VE+<An;2)~>w<{G0Q3$(U0U#i4=V-SE;Kuhz-<nY`&e690gL4#X$yYgv$r3dghF*<an$mY`mGC~`{R~YhKA!m$G*(z-{OM;0W&pmBYQ>nu2Czx*EBa%1B);-(~4Nz+pw|>fmi-AxA2gTl5+6-mjZxO|`ZOrOkR5s$<{%f+N_$x-@Z{GJ%8x3@WV2L&E?DvTW1^$)RgF;kac$qyNbV1pff+%A$Q8+&0N&!v>I5_#9A4Vw&(`07J*zGgcG#dh3S5~eV;ZK{=p{l#*2-jxn)JZyzofIz1m02I9U|e=X44Z1MXa=PK-&K=_XQ9|=u^ONMf#ETp)Qnl$<`q?<Q&ZdKA@U)ws8k+^Tpe=9-;**$0C%u`J%&Hi!NGqQ&naIa2dAig)2u@wB;A6AaM);wnro+M=zgX`Hi<NsQz6q7dmz-wp>V`e5}>6`W@nE#JsQ-8bm?X~o}1fVZWf;i`kS-s!JM^yI{K2~(vn)B^ixrGie{4%QQV`rg$|pvp28YV&|2OilE&ci3{j#DIw_*^P~K2&`g-k#77tcN$K0@!m|LNh!KRnvn8&So<Ok{{{D#596rqcTi5g8Y;Z1qVm;A}Z$8pE-m6R=4=C#1Z|3q8;SQTQJJ`oE;b5Z@rH$w29a9aR9!|`R+KbEKf=~f9;6rHoMj2oO|Lq1*o-^e&DS*U0%kPqPxf_gu3b~^oT$P~EQzTc^T)V0k&l{q|AZlKV0P8pOv_fHlfgk8|nO{j)NwqiP~iN7U%GO3b3GDJ49vv3v9XO7Jt1&O|v??rF%*Sqhp@1pHG=;N2vr+n#99&Y~3rK7F3?lBW<a$$&(R;5k!I_g)^aL9?d{AHoEl;#U2_W!K$B6Ru<tg$KId;V+qX2J?ac}3HxRZ^!Wr6lMV$8>ZIWjNT0DJ}RHLQIX=N(>7%{&WY0I;qTV0vA7fskgdHF^Rs?4s$YZY$tO@ID?7f)M5L3__H4%CDqV>6dKxs9Wke2+leJi{h!l$dJ3erHF?T$L{2skGuFj+=VP0LdM9&9+1>TTjHh-AU6Ct48B~~$LRZ&o**^yAx9$#$U#4!iTkz=F=6aD>vCt?$7r`I8ScHrzBU7=1jFaJq_ZUnt*|9e5yj@|8i+B$RYsuizSKJ}?<UpI*Ty%Y^#)!}Gdq_^KX}A84I>*cwZeXe-a}c)etP>_-IT<h~I~<q`i3(*^lxYAz?gMP{u7)dvke;&)i|<eCu@G?HmDOKD`0t-~v2%yP4#Js!oZK4jV`+sJ#T>EEpXz1Do{Ir+ITl_kJ-5DvJ}B{FCU?<%U-#ah^+`AqdNq|pj#~JwlFM{R12xC;#e+D_7S4TD@9Paw1tTNnNeYTvMR?*=4qs;;0wxr&z)LAXZ;y%f&i{(&f2!fwlbF(*ls&&1-d2s3<rQ-R*aRLNdG7L|VUZEe?D6O*Xu~mr2Bkd&YvJcmdx~|N&=A`{D_!xEf>-^$QHumFTZ!I~=vyNhY5uV*xzDA*N+-j0D`WB3An}kKn;W5(;(Ul%+41mxhG<8$4XGGU?CG_+wFrKFnS1di&3t~tz>mOaiOvIJI#9t;D+W@|;WIwO1gTaPDr7cw0Mie~8bIP}<k0P&t_FKYcJ`SRC4!7+5o;E?IRC_tmLZUKCyT5nf*8(R2<em7gfbSF4GmMja?dAWqf|0FckVl{eZ3&IzW`ni<`c|rtxdYV#v43LPzpqFh4jjXA;-rBoRNbU%yJh9&^n}!?7wWz!hiW(lXV`E$*xan>Y%4{3aCK#6NAiIb*!AYMLb?raH$cUQ7%RoX3NAH)@ePo_sIN!d>Yk>$VH#189mjs0~Pn}DK&SLT_WOytJT1%Xw`+&<S|Qp*3*gthCrewN~+CAT<^BI0CaP&wt;_kb{Wb9Xk{&n%DZe3oJ-^gOhd=I&)C53%Rf%t^bur!W6Y<IY{<U+c%oUFy8!3@F%j^ndN=O@<LIm@?|70HUrjoOM$V`rpbRJ{9`13&y=G?EMM!s^Z8fV<un^#=eGV=N+jKpAEW5ieH`mH!c(~9}vmA0)Jb<{*bbBaX`b;H$anyNxc2HjUBCwYAc|>gpoVfl=s0e29=KY{Bzxp2tW*q3QH&Q07F$%sd4%8d8LzVU1UH#7DG9qLyrYZea7uO4-H@0iE4~Mecu?Xyz6gHy?NeHiwQ5KHp-od2r+Gr0PeU`!L`qqvQD&H#%l<uA(%;uIM?Hy#OzyRVcCTiafH2`S1vT@_nQ?c9!^gRuDh1l%hLP6*YL`1E8&t++xeR1)<h2>A9j{wg+G=G4a2u!6U5%Tp%r?8{)6Q>29L>kHua;iIb{2G>7Ystd%Tps0?jv8`GVVs#nM!h!<lQW=RK1_?0L6s{_<FFjWQr5M_Z$D9H^v=7Dkn6*@@w=VZx)RJy7&=tg^~}4r0+Xj_fzWQbQO3l8L-bmv+DfMb62*CyQ7s<c!fTXp?qUm(RODY#QaHCVOqGm9MX9xwaN`v2SxgHuwK9mF04Nq!{eD&)^=_CO0Mjvy`}O%rR~~YV&4vKJOVg9r7Vf4m=n~POhvwGRVdQ|>M*@kAH=iHov0+;M=t10tFeze1J{9MHKcjX%st!6z;L3={Y;PsPU#u)E?H#4Gf!dJyAlzayC(*w~+6H#YcxPC1m(#nq3m?_D-~NcienbQ-X%cBBVi@6cMqn#E$jVk{*BpYXJ5gprY1;Tx6BPsv`lPs`a#|4Mo?CRcZmNxX{3rEk%|CM&QD-QT72Vzni#bIid7|G;@K3cj%#-4b7s^{47H`|s4+801OvxEergqf1ccAPu#iHue>S>5pL*LrdvLPmbS2^UGE@^&j={rZQhj`HllYlg8c0*#`I%0G`ic~IfyasMH4vCzhH+g8c*KO3IvO)04OQyKjT$%7t?&L)8Cx+OE5a68T97!rA`d)`e)wqc*1wT5#3JVXfJbX*u6j-~o<g*Ky;^u#6f|b2)z*-t-7+91^)SawgC?GG9-h<T@hj@9_^uY$WT>rD_J@>nu95Uc4j$0<0mL0&;f46*3C!J2!Yg9bFef?@bkHYG!&q`;A-MXdHadZ=WiA3UNgxMFblz2CC$LM$-l<k<cd=k~o0JRLy(>%)v^HnM*S>}Yng6lSk_%2#R0ICg*4k2c@dLn_{bp*TW_Z45f!)tq!zqBTTs~HO!NMVp&)rMX-U-n)Rn6yk!@SMOl<}d1_u@nU&x{J{d@bq>g`DNHPYlnHSb6kTMqXn-JHdx1(?SjXpi~n*&l;zkx-WOuE#3P07s&Ya`j=tj2);Z`lcf;JOYqWu+GbwpD$X0$B5TarUItC0rlpcP8zcs~p1WHr(Bmy8=Cc9UaiBx0bj7fS}H2^uUa5%-Jel6^j8a&Q6ke+Yg$k&RZ%UuWGB+ik2KnIBiY$t+z1kUM3oKhE0Db|)3Ngh-UaDw|v6)BQ35d-p!KVwS;o;Uzi3^W4N(gCWrj2<e`QY8l?+-mWZ^q|rfFruncTSYt*Fr`*RL`1sv5=qE<j{~moV({V#0tW)b0jdE`u_!boIO5|;)TT}z4dA8C)a0Fu9}Iojt5@{*ejfv2yXflLsHqgm{vG5xIoTnJY(B*e40c|qkC>R)N)_EoPhN+Nw(+@IowQX)2?GTxDzH(JIs2th)y@LQ7AqFR2wBNkxl2kA2ih)`8WlpRn2Bw&o7Kc5q?v?tbX>?CaIQ(~T7yY`sN3o~Xr%9oD_jve5DUv=ronI#5orO??&LOVs?9kH_DC(~>Khafmok_F4<KANGM1@hWQCAuHZmd$ITB@DGjhok#G)*ebDYWmg{tiV&e~`n^hwV`NL%C0E6luX8oW=Xzsk9B8C@AeC~^ouTr|zm=wLwAfOH(3lzuTb0x2o2Nhv8$N=reBNE<j*PMWqWQXb9;Cc28IH4G4v6rp6GhFJ<AC=O>uPIK8-5y+t$$B{r5DpcrzGCHD+b{*$nd1wvB#e&M{B1IOeLp7I@5&#$OFw}u|5-?nVFh(v2CU&W|OUt#a)m+@V)wIBadyq+Jp#j2!l@4=>&;`_K7-%cVxt0E#n|>|onanW{9$KbBNKLxP3kwJr7ActuN|dBBuRm3UK~q^gB~8m=8VLNwQWM#$CgSCS$-OiX7APIf$pKZDpv1tRbTP$skE`2#y*kx08jYd46Ulr~PP1siWP{Tb8l5D40AaUGA;jw^vM@Pi(ge+~zQ~@My_8q0I!CONDf~@j&N?s`*j|5p=1db6vt6;La_q*-!-{2Vr9xDvqK^mr6AR*Qa*a+~*R$26yIQANXxeRbIR_&Jf=22#qo$VVJV-P~T9*<+AI^R2mLMLyBX>5cb~Bx*kWdOjGZ$MwS9h{HTTM=k_ozylV&934s($+WsLys+_rmn9j8_{4X8I=GjjpUv)%D{iYbyM6U*X?_V6Ya%t<`14)~@g~>GS^|v$bwDZlSGo_LD4CN<Llr-Mm(1Zu&DzP+ls7BRupo%B;BVukJw3A<;|*ve+<A!^iXA3Sw`fk#;MXCGN7Ny$PQcmpv=Oaw04EEO1bwEApvLq@O9K)Lq94Jz6T4J6H~vuFB1}RytT#X{vI=P3(%J-iMr&jQeg~HsVE=V~Zm^GBH+%h?!RVH8m<oGd-)wX<AC!wHydY35N?MYXHlYTxu;rB$N|J9mi1sE;N)oX#f%lTc=vn(pplx+R_>k%&ml6<|sNIG%loA>+kDBbv++R7b?!YY^HDibmpmWSz{uF#6-eOw!d6gQJ>|;CFcIDN*>k?i3+WdpwNlUpO7%X>sdErWQuB4Lqaj=N@dRpOvD1+jPYY9RrRf+L)B*Z&)mM5j3IKbWZIv~>;2i;%gvmbVx_`zCVz=rDSX}Tv$pTP|9fUDGIm}0sjv9WiC6x~adP_h#hvYP$E1!5BmBdBXJGL1WBW4CUb%f=T=_uuto0eUPwaBGD{;A3re4pu%bI_tI%MjEqKfHE8A2EkYxO8}Ol68WVK@*&?0SKO<o5E?(+wD?X!c#rQX7?5muA$w8rIaT)`9u2#hmHFrJzg(1}61oJ})=Z_wH7v_-vEyYNxw9YByV`+^<ZTv(!xX@hBrcTYTh|w%PikFYj|^YIf$Wt1N*w*ydwmqP_jjl&NlCxrw_fIe8;I97uOPtt$~1Bl`OG(vd$=ZJW@@G%Fxu<&LZnfrk5$G!G2cYu7u5GOkpN>B=h7PUUQdlqYeeJRafU=YNudl1WCjOINObpnfLee<orcP2(=b#YM$S6a_SC#Am8Sm8u}mg&>hIQC6Q#$UFK)!o+rGs>|CSAKh$|ts*8{xZKB!>7jeeyYrG$*=jPbmAbvCeV&l9$9HBJAx(=?NKE)dhYceM+5pp_a9zNo;v{gdk*(I#d_?T9JhTji1w^x2&O?)&i3tMobUAZm521uPk7v*M6cIJaz;uL%M_V~&uZ>QI28wfn={yG$FJg=wB^lNGFBkyYP0R=Cd>}_u_N=%f`Ucnl9Wp>#fzo0=AoOsGW3x4fBBOEPKwLQOLnELIoCsY|8~`|4({j=-4qQx3aIk`@KzX2v8A_>hPBNZPSM+3_)XOwcl%OQQlF4W*WVo43LcDGd?Nzm^2B}<5#Z^>PQtGx4-K#WFQYuQNK`4C_V2S_%d~{lp;l<)buWS~#GTW^tg60NkABD!rhWFM+S{p&#bRda~DrBDusr^|!P<kBaX(=TS(ml|s+~|lUvmOZ~i~~iOOp*<!k#M-XwC2(-AWee)QbdxH7&W2*J!w~45fN#bb+@1#=(0`Y!N>?GaWsm<;qZ{q;ouo@ko1Y3b1)lhR}()MLg{j0(94tbWaK=|iq2|cK<IJ;ND>LQkp^u9A}<2M5DbdD^KeR&MvjI?$V7T}uI6T|Xav%Lpp24+>9~;*k`$4U43FqqL6??DE?v?cI8{t)A4qajm#sppE5gLi#FZ3T=ktPgG4;lLem{TJSG%jrmuCLryFc4Me^<JguIVW|`504%9nFZ+!JH{u0hFVt6qc%9+W<P_KmZ&Zl1T&-fkYyRLA>V!bOK9~%8kUt04*9-u{h%lHHIKiU|;|SB49uOA@D@Lu#WWa8CKXCFbWt;yexw9K-m6oAxJVrl<Vo?2QmB{v?Uo2uyi>?B@Ehw&Qyq@8zfboBYlNQ)WaS|(lb(_ITj~?FPe}b;ZIr7ggqMi5=~Sa91GDz20((n<D+KU0hfZ-7fJ=LEj={?-1QkA(PGOSB22)>TJ2u7Ovt$=RmXbx$UMY9=H~l`!kW{0T5n#h7b6ug$<nh~dU=(ZmsG-&6x?zJ5Gq8(hq?DH3>=~Fv>i{0Cqt5Ys%v4OF|FhC5nrL32&0CuF5n{e2mf?22wPENhUc4<9RZ8rn=K`veQjX?rNZKL*KU~Ar)`u2w!PCt+R7@+zgd*Az2O+!P3JJErg#G-1@)OS^sP+3Oe>NcD>1|vjtYgic-lY{$)Q~yhUZu(9AH$)MT_>w3GDOuJ?VsaIk8BIZ8|yWr2rFe+ryYCUO|SPB4AR%v;mTg%N|jnWR?#rD*{4R8+QSSzFu3=`nMv}s26FiG$y;K?-dgsh+JJY)%sDO>d1SuZ8ef!r(L37&028(v3V`eF(A2#YcQ_plqc+7p?i+aaP||a#Z>gZA-9{*%F<#oqq9gxH{>fHhnD{wGc8^@8+%ovpyL1pJBhqBiri;k|EOe)jj3Qt<@SU$N>Q$89p)6&ICdAByelNQ6YMrX4-Tbmus5@rX5WfpWXX$Kq41^M+Q7Aw0C(i?Gl*P%emrby_OvdUDEZt%W!P9N%v=#IW4)U`fY&`rTQKbsEaE}F#&C6KV&`-bUyj5gfvO-$8zJzWzj@FhG%s4~uS&h3rd}aoeOW<Vz@ghf1wVXA?WQmeY0@rz{nAJ=yZuVT(T0<lf%a_{Gk$GDzvG~2;RH7-RCek}4v!mw3it6LL9>$-<01vQ;)fii=ex^TY1^<|?1}w`sH*3CepeKVDc-HctT{NRvdKTyyc|%@jWSI=5SUrGq09w7+Ra<In$4&){(l)6+jI>3L26(95I<}xE96SRi3Ss}Bk18f1<_JU-h>!K2|&CgLT}WaLsxr9SU=a|T4c2N%~sLG8njoDvi0F`iqI`(9w)Rj=MlALXaECE7~_7qY7UKE2-#>60WQMz6^D@lD)!lRWI1qMB>{o{rW>{L8Ahx}&3eTx5XkzZZ76tw!9b>__Xn;7X|7^t)IFh$lTmcN$*oDMElz^P)rbm{GQXbs`}dm#z#5>5tWFh<h3~_M>LNe{K=g3>&^M1^;(Wlp%MLQ#frg=IsBkJ{$l@Mw%vH<6Zrf!~UJ6L<y-X01fQOBlrw$x`A>I{vQ&;JQi)r2m)d#*V)LHdwYB(AM0wn(t7IJ~3Pj8<cbiPUSRo1S>_dNY6OHQ;ybz<-@Spbk|uL|=9o0bf+)Y00OHaF=1^lSkfdJIB_{PmC`#oZDw{y)T3XqUOts~=a25CN8KyY6G8_!DbQj=Bit%U`d=^=T<&g~gRC&%}|e@q&b6oa~}mn@`K>>%{YYwc<w^7MHaFbWZ)tpokCX&DIFH14ciVI`x@@tfi$a64&X#u_pbIq@7h`YLv`!ueh>{zhHz5WOC3sJ{;|ZvZD1j6G((7qVllPar&8;h899I)Aw}GyJC)s`jU7~NG_cZCr3p7g%chb-OeR~Sab@k5=VqA55k~EC@GNchbV<7P??BJ=zGwi^AF6zZQxQ#KE4MZ?KCBGX6SKyC=cGulBCi(DZGesgQd5`(UxaHj3JHm*MP#di_ApI=voqP94}6H=~dCnKFV-1J6N|T7DlTKEq9*?Y=r=zQ%YK?*s*)d>lGV3nSz;wI_|%>ecW~1memS4x$Q7|z;34$;*OCxx{->9&_+o@B8)~T>Q6yJ9n}<3hHa}j_}I-yN3&fau;%}xLhQW>C~bAdjq+5KNg`nlIgS<7T0>EHF2e;QZWSSIOBt7g#9xBxT-p!%83ho`a`y)`o9!=M-6Ka}Zhv$T#pg$J(}>etY#klo<PHA2-aBu%1RYf)_Ss^YR|aSkeS-1VZke<b8b_ULFTK<1&1#<se`=m*JIDGgCKHlnWZ}_w;XaO=b!gG(XuisndZJjQ1on>V-evi*#Y^ii#DSq5dgR4AGXh=Kx_w%HgkzmKVnys}qp!=vcjzI_<Z_lKpa7y|bjMr;fF!57BZ7asX~BceNQXi;L*h>u>AXNc6)>H{VT94B9{IOOk5JvUwc~*r;j+%e^9fPfMN>%E=?4Lxf856?q(n@B2{sGIO6{2eu$>WU2D7d4SE91qkeQmq<0c1MLCU?FI9qi@*6?;D1{QytStf%88p&^aE3lO2&uLe0S_PRz|LqT8rI~9gq2k7)Use~XE;CYnmW~m~=o3Pre4*BdWH#^?e^%_b<zAgVWo`D8AfiM}qAf*8+(>GW)1u}6UFa_Y{stQTD`Hc`t=?5BC>&y;TJ2FeP4?JQOn*CV<9l;Nt4c8*axHG1D=k@y6{`GY1`X);sF8$2<{n%HSE7jTemWh5!&#(=TcSu#WfCVto<s9tgnm8K^GdeWSKe}jmEU6%5g{y(nwV}xkw^vL-a$qFD)*;?hzco7a*vP9OacAKP5FbV4EP--=@D#Rgp7`5o2h$<jM8rC`IVU~MARZj%R)35(DogjfB2F&-*Jr*MdWhce>2PUdB04FxM1b97Jz8x7TIKvTz{SCEIA}(#kFQ+sDFn0qnGSnN_mVf#3S)L5Z^@aiEE3UYg@qYg0mT(iyeQ+r~&+NAVVlBaPtFGgCQWavwX^x!vKFGxUrj)rDM4Ds42W+n&$biAKWII3gzIJ-?N{>jc7+iw=;fjM81ChsKaoHs^NtVK>XGQvIddF;$M>s<x1UxcMRV1h$zy#YAD!UoS%wb#b7dUnh2mn@??m%s@A`j;0V%{i?N&3uHWbMD2vW+QTkH_JvMhTpaY%uZ3D*|jiu|7vW3>;;31{d9_uD&-{NC*-&loMs7y50)6)UgTZODCC<})Sg}0`^@kfdf*wG<&I@dbX@|&$e{^#`^G$-Gsnft;1$^RCu3_y1t1q)q^NNxrYfw3tmJ=|*2YKGYrdI<_R7Z>`YAG)R6{IeU5PhYC<Z`u$Go`5l!#~`8?MT<Zsk>N~KK0pZGl0-Zth5n>JxL{Ua4nsEwG6|%TWQ!8pDBc%)+?v2l5mJl@mLDH_Ril1z9w$%g21)Iwi>=^1cc&B-S3vM&0N|bqC_k`|<&{8L9r(ZqlvwctTOC}$6{JaWM@{e)Bn}X^ZSR{yK!O5t1$++-k7T<6*$TDVyH%S>E=#na+ci>5sjb7-hQoVMsl(jv+%egyOj@mivym;aoL5hqmV)x2{$M)4aloc*Ai5S?X)_f)f40sm6tCleKG5>Tv<)=(0SmYtOTm7iQ{+WPm~cv?ODy5ZtDKVfKl}0#i9TUMRL?Y-Fc1w*u%EB7;l^<Ze(A_1jv<q~{IpIhvC`;%!zPXY`sXKwuN-rzRT7r=S4HC0odMyq2vIi52J`+{gVb#l?2qF8QzI=)Vn}Bg%!i1MEP1k#$(pp<w>EV1YE_uF3oMUA&ocI~7f3bXmi+Fj#)`!0$QlzXA4j`k(*J2(#VmpJO;CNo*WAI?5ZwU_DFsg8-HHNGy|czCLCMbb0r&z(nXw|zIH|C)QkVp2SSUo{akW=wvjY;E?UPPwp{lL*hdlB<I2Y<ba5G$~-R$ydHLFVzmP;Ej&qcwybfF7r(?;NL%HrE=3_Qv5^RzhgAWP+ZKz`Cg%QdNbP<e?isK^dOC|@iSpHECC+0gJB>d1N1U#S=PbN5_$(icTZ<F@NGh5vQHABR_uIWsZ2?NYTUL+H{Bp**2el)#+RqKAPROE`}m8rdX)Fbo!F`uRWj!q_FAo+hcbAf?fLMr<I+L<Xvns1BNoJAF1=UxA$6=4659Px&U+5tS$}>*KO%_@Ap??2t7Qmy->t=-NEw(0<l+{*ukpP55~8iz-71#7JQ&<5^#~>R%iX5UR(Bfh7}!pmUa}O?8}y4Z}p?_b*!(7ViM9uu&3eaVNyIrm%ckP0Dd^IYl%_d@n~Rtgl0RnsFet4h2p;e~^B{zaP{%M3oj9dfBuWX;wy{>1jB`j#k#p-KrqVXm$UYhv@rKd9C<RR0H*95^n7aKqb3y;1wmFVg#BC%uZH^e?|Y4P*ODY6_w~$I?aFmU(Z7PUUM*G?yT72{!G3JyhNNdD#rG?tkb`U=;6@R!COf4_Ny5Wqdzrh-<+Ri>BB_fx5keUl!62OvD#O24Nv-LzlU0n(>Us48LHK<RLKC;V{Tdy4br}{p%zF~sfCjvkl0jQaEkF;Q}tG1U!`upGpXo^J0)e1`sE;G?=iKNbTn_7+v?Bwe0Ac(wvV?hZ9@}~NcrWp-$FKu`+I=;ic4%nHoqT?Hh&qajV)@Oa11?pZTA6Cu#f-{6a3@##dHk#miDHO8e`ZBs;(>2B(^O@2%5_|`MW^f?OlNiXR~>bqScaYer(|nm~NdqwXo>6$jOX(1}B+bUiP|<cI==}T9@el8-`0O#g<U>10ND$!gjnduGoIZL@DTS&vNHO>pa%>iM_IX4y&d+19nX1S+jMaF7!%0p@ER#Gbg&4AGc3Mav{MB#SKHs82kMu{V|^&j@xt|mpmEA6~%TY3vr*$WYvh&u=U(VSr~-r=HMruO#&Q4P;6T0p;a;}n=F0fvtQkdS<QU$6h=O0@wcIyleaX;x@J&`j;J8+BZjV@wjxdyDp26T9UN$Kg6xGcY<eQ{JyG5U64o6|!{o?wA>K22Re+O)>x0z~N$80S_R)Lkx^yQ)bcH~eRwFmF*=(bXgT-C(xaZi=z=)x3;sKAQPcImxdooiU3o0D~QAYT0sMN+SLJO~~I|%%N&nzJ9eXEDCGeKAr0`gL{t?J-_1Vh|K9do`M^Gu{kb(KW#8Y(AM#xrGE72b`}OUj_TAnYAiAM!j@uh;jjEQ_~ijH?kTq=lZXXC|tJ=u?IOAkprjLle*Zq#9%X3ha)V$d1clDcJ!ZqBiKDE_@XQZx6E&z|izT8IK%%zbLNzE5$1cS>@aowpO+wxa?txcvSF`MW69vvY!(f(A#?pBsZeneQ{v*>boO%HC#$5_m+C81x*7#_sx91#&DEDjL`@wL-%^4@(jaIcFT9HkjHHIxtkmM+M7EorxuiJ<IO?r7D+vp<$*+0+j(kd&wS?a%^TrVAq@XK*uEJJSXyemVCTF#zdfT51T=`i86QmAlU?(F0AdThr}?~<Uf@(e3yB43T4rp4&5aGFr)jc{wUDr>&$!<Q^D0zX66fbUdBVf@eRCC+`tUlq_BouOj>?>vT&cXS+1dUFn~QK;!bJ@yZp;zR1LHzV@>fw%(+;5(Qil3=5X~C7E-c}2LV$I*3<zYY6^yVbs%=kWQ&x+7Z_OeO;)CHBIv2DH9cwB!bfr&qlOM{NFAwZ2`oQ7Ro15U(JlsYSDwazDdO4)xBraw#*9j|W+O2n{m8K9q+Ll~Gtl2jL%NJ7YFS6#NEg>#9zjP9Vt(b9ao~C?tA%Xmoc=rZe{!U_gGpm6o^D81<QD$952uAhYuERx046DMLO<L{0q1(N@C_d77Uj%G~&VG%14>5FD;Nqa{pGg{ft#X2=y0*OCyCDX1d>PktVa8+6+vOZuL>E!aAlXY0`*cl1a|$7=0xDk8IS<0cd?0MXmO%e5zQ=osk4{3Zk$PZ49=WF;80W7f|Lt)gfVhvFs&=|;q^c^^Z}9<>y@I~HkwP$clGipxY~Y3+3&M-KMBXwO3{9-U7})8|>kh~Ttth}>y8GPcY*A3P&-iB19}7p9RFn(%?We!BNdRt@_!>4=&*<fS@~DB1Mso0z?aR~Qu*nCWS=tGey<v%pS_D{tlmi0n=7>;5kZuSG)S`gzLA#3}i?L@~DcJKB_frIt;~XB1FKay-SQ1zPF{u^3rDK(JnZvt4JF6#x{^`8faUSZo7hoEhl@~?1^z~#~z7U4%8?yr=u{zw3vKBwZe7I^S=zPbcL$yM9Fr-uD=BsjfD=F+6<53Wutdc!W{P(ejbF6{JT1nRmDkUS9mMRa#_<4ZObHY>!>nN`5sPHJtt6WdCO1OZrs_syWRE07+I|o=yokj>3X0wIhgjXZqJ5*_)usNm!U+^s%#sy55xdJ(|mY+EPDVj{CRmZJ93vGmeTB_ivUDr(Ry7xSj49!q!?ECTeQcj*>*Dnvje&K7NZ7u$2?2-$mR{HL+5`|C5ql1FJV&QC7&%4g4tXzui(g2plYfN_auxq2<->3bBaK9lpBXJ)NAapUFb#5NyazH_!VGzPw$4ln*kHPcBsg|O3$TE*gpf?gtrU=|4a=kSy?8oc<?U@4;5>aX)Qs0&F^zMWtu-GG?-S*Eu#@Rh339i*jF0jDMWRV;=*k9|Q>{!AoKYxW4%woSrytTD-ow#8EXjy3!z1j|+bm4%)$G1u0GrInD9}oO4#LQ!4^+I2Esv=Pc70cE-oTfGU79|G;uavlgvAlqtsb33Mc$9iOj<S25DcNB#jHgU?W_qspt>+&<{G>}1)yE{Oj^w>4B7U$#{psVG-%A|9_|;p$vM7zC@U4MZY`|z2*dQ}qH1VIG9ii?HdVjZ;naT(G2CZ>A3ExMa3U+|)gWgOafHu{@SiInwH39eOxDaI*m!GB`R&MUXQxK0kO?%tWRmE1BoyiC~LzzGZgjX1F3Ff{0alDks7)$BFL-}JCV}~R78Z3ACzVZE-i^kjjp%5a|Fy&hBmsG3_S%i7x%Ba9gonG`TD-iz}28ZJPhYIb2{#W$1AG*ehqjefDe4UWj*5W&7s3)N&hf9DX@E0pRPDN<QxG&SQv-!d}A9r4%+PXhSv#^#)01?#AkxT%+V^FN%Y$gPxUHhB!pG_y%AWETY%s=AAg`aLc7kPcKo(lf@BD$yc^$?jF6SThDKpDgETXCkBciMX<A*q)hzo@1iPM1)zIonNFVqOHz!0$6qFK`(EIA~s_8P8huc1HiC-bfNcyCEwc8TE`OiVXl4VRdV{8<**?e0v0hgULj*Oy=Xjp%w-%Z0$G`(8ALmdCo$nY?i2X5e&xBPM6aaPH*QJh4^UTtCG(0wKbGNC)V+`pAULoCdh2n4)m>Yt^2&;DDejL7taT=nJ*F7A~9Nc%ExJtMF$IK(3bSs8<;+0AUx4?v52Z;P~#md?dsbv*}IGdTsgd{X{uJviia?I9g&!~Y?T7J2uepkHG66-URtsCzOq&_D!nhVnCl<X%Ej14k5Ody41(zz>oK38;k??+)geDBm`?2pUl4;vD_kg;in)$M^9rB0b!>!WTrVGY%I-Lz0OU8{)nTuH+_~)<tn#gaueEwy1K4g(M5WOAql8S~h+vK~z0jp2ObqT}Ieaje&<1B}tS25!uym{*bE&xHQ>$vI0+4D&LP(>oD*#O_Sv&*bLWzLCG8jXm{4GM?MViiv-|Z-|KVaf!R%Mb;cQ?0l!$R>Ou`9CTZNyNf(0kB+a`qZe<X0T&DD1M*;!oa`Je1kb38+nnCwb)6<=LaO$8&tEC{tCQi~i*GWJO%R-z3`aTHD%bKxvjDY-bh;HtUlV|AS7bm{eqOIK(4v7oo}v$MI#mp?NZHKbJ|;@laA5JBfPZ!KBQgq8gI4b(%K`z&}w!Z~>aCuP7%{r-b+YW*Vq|$y9z_WRU0s<avAD^oquO)k$3`Kg!b;j3$(Sal>W?4B_Y=PneM#e!FQ+4~o`(ObexYM4U|eMjV1~;WlvJq1Xi0=4TNZk$JbHgonl+yTW)(?5y@`fCWVhi_+Mwk$aZVlpv~cWmc`Z%_!8oyc%<QE&Yc~(O(LM4qK{Ev{H;JYp<7u*T0%6M0i^@vhi4pr|DuT{dBB{t?t6rU?_}UfpTWh5PU3RI7plK$kCO)X^2|k;wL!06z8uz=5bCf=8N{|w=$n9tsmeAP_OgFKmS5HASStY@@M<xLIp3K{!@2h9kfbD(p)eymJ?wXNe4<g9?o|GiqA%hxkhcs6oXMCF$<}2{v5z?ftL6IgKIP*(yCz1A(JEOPE9(RPrS?vTJTDF(O2C9Ojb%V26JjnTKg);<_DK_`aPu38`=}{b0SOn(S=(#8wu8v5XgvR3tBX<jYx-359dJ-jhcXNx$~Nwkw|EQ%Vtb6J7_JZkeo=U43O2V5bQUXHuEyNn1b9Z^toRnQr#`b>!w3Jsw~7%X~)j}&M^f^ctEJ_GBl?~I+m&YBG>WGK>oBb2rVz@`ERw#&Ev9Q9SFBPf-JOXcbYmwGUa(%3&>Q~j5i{4U>nUC**?(O*!w%1MvU$YL#<3Nt-A2D+v>;}qa>?wejGHtgMLIjr1-<iNg*7_4}H+who@{@Hc;{p(;kd8+HmM*`}Yk%8YqejDxUWYuU12bHO&@s-sLI)jNHtHpD&Mw(BG~Ux`O8<?Y-YLSAZOjV3bHl*AJywcDgE6sk&GllnQ#O2E+FESQ8O5-_S(5qHF8agQ@hJ(mq*QI9gFbUy)kg9SYWrT<=EBcld6bo5?_V%t8uCY&AB)D`m@>Wz|K=#0~_icHG%qMLOrb5kkv6$Ad<Kz06Vi;5glZH9vQGPL)MF3n-i1Lg=G4n^gf2e;2XY((8&nJkGJWf#Xcb{#>l80FKWaDKJWLbA6zw;&lLU0@~tJUPHyh%Z3#M{do*2^(=P;R@S8-Wqz!8kAJ?0N_Kcea!9kjatavUj+~FMol~3(x_5)7*<_>0uuP-bycxnbLq2<#YuN^F#~d!x`ygSlz0j3omYq_27=4(y-x=BKo5YeC<|i-p1!j=6RaB<gAPWwJ$tV!1Jpk037P@0Zo8V{0>o<G!T#$l;&dut1jkq`4uJTskR?+{$->v;t(4Cs#c;GAUAX@2(Cdde-2wyWE)pb!qu9e))y*MxpL)R*(tXS`}%}oY8i<n!1phpdVd^r!IhG;*8SQ_lNhksJz8{IQbr3I3|$Wr_m2p@!be>n_Eq;bnq0O=C5%cCGisEg%{qddfrvZZS|Zb+8oDX;*=Y{sds))%iZ+88!@@+5&P;|AX3VDwomj5#AA`oq|g%D>i@v|{(`GoX#D-f-BxXl&)OHEhw|EHdO%@GJ~aN7Xj&yf7_7Vyg!ZgiM@lT(o-P0EYyvov~<w5c!$nNt!^x$;S+xZ*hoOa(_n@x|{gFHe+>Q71Tx7?L(Y5F`l5?SB9`U>>0f|#PEUsepQQBXwWT_Ekd8U^)rz`Rz#<G=0r6mD(Kn{DDSMRgcq+Rq-3#c4TXD39Z1f(IBH#o@byGI-w{e+q;yGZaHfDSpP!-yCCmh!&cv;UiVk(zvv5IU_1HP-ZQd<_n#UY!#Pe^-=Mjsv8+LZ7lD#1>Fru7oe#o-i$cFri{!X(p87Wc11MT$6&xs<2%#$wRJH=Q}q%KJhUgy{{VG?d<C5)OUlhKVPD8GE6m|=sr)MaywCzyaxAwL&uWEGHt-wHm>crz5gDEQw=*n75P{P9s;oH&;N!qUhxlIAbnZncVywB5F>g%5rUtz@VAmW@>@kgZDiVNsQp!E)(sy1E|M@f;lDQa!T&!~+e)pJb<wI$mmv8VZ4DKK~?-=6ML6jmn|;!9^g8|4O~G)A3J{Gs8@|cws0seU(j;Te>8zL^kHqcjh#E<VOs{meTe?6*c((f>r+MT8c|PU4K|t{QVTVn254dEh3jfZOag4Qck}&$D1wUAH$42&$!Rig*xM>>w-vT>njA7FJ00?&oh?iIB{?b`NgRzjwn-*q~+7i1W;8W#}f?&TZ@ZAd>HXy>M-M!Ph~QO`)AeM>fde%;Z5tRB2e0c8c>=lPqBNav^dLA3{SS6J0Y2exebDjE1JxGc7vEn$akQT9QT^>DSTXWdG3;{k#}W)DO#X!#<DP3;PA5khMC|CEmqT86GIg7wF6q7cp2w&6LDvIBRB>Y>pJJNauYZuNk?}j>GkAjMMmp<!%Ckg?0jr_b2vd!dO62fcpF-fEYNq;sQTiDXetDhWh*V)w9k~zc0RVya*pgqqitqXk~rywlFd^ytoC7XV9AV5cag;3GaOX)vz|XqeYPL$(n1jaq}_RM4<V<?ZW!2wLhxle{bIi{9_*#|qJGJFN)*P;_Q8BPBz&`(3Kz|JR!Rg>9>SJpB%S1meQ6{qO;Z<$hm*O=5Fj+bUDO_+Vr>V);%-2`JPJ&{ehXxS#nsiTG832p&{f?$3&zdBoo@L@3J;L+WArfq2`mj15bZwtj5;X*K2^bvvNbAA$_(>kka`birC8GRjBX9n=t-ua!dATVdxujxGRq^bj+AVhbb0$GOsRf)vZD}AUxj1>O0;b84dVSh9Tc1siIdKgcpn{(Tgm8;&QUAFoj)YVcEa$=Ubt&sIFU<V#)59~Cv~p-u-6p|oO&0C-aEHfFe<k-dT|m)Voy?woc8N^wQ-AT-)#VwAW6CLUL3JYtMju^^mJ*%S}v^-R$b|TL%ACHwdYo80H9`N+fvx86GH#T`3VE&8BbkWq-sHj^zvOl{2F8{rwiuck&h@vY}$;fm$LRTnOS)$RM=?hbuSv<>p!}1aeOgifh$mBk&hukqD|LP?0BS2tn>^#AyICOtK*<+F2@v42D+Eg*W00)%LC<RU1xyM;Uq^CNM~k_omd*l6kDY;90RSLDc{9m(9~`I?4vm5Px#Via68;Tjm`zo0EEzb?HP4KxycP4lH!qHCeSArc<!8(Xvc5-=k*yhF;Z_OrtQX4rO|AMBM}W)aeXRo$lGK6E2gzl^Tf6kmjtT-#t!DRrYn7uLNcD1((wrw3l8ANYZ&POH~vqmZ3G&!jIh}MvZ291QSf>41hPp3DAx67N6+6Oyv5hSvi`^yv})N-h(uaUA~nq|ix!gujRGGIeTd}cZ*-KM09_u8N@8p3A@N&kk=sa$mdH_6Fcz1nd`Lmj;#+iQ!zF2HFbFvyjQoOeIB@$_1|mbz6S8gqoOL~6cL!Tf9ymLYPja+Ov5{3|Rx)i5o?BEiLQ;BX)sv);F5-33vwqPj_oDN3j}Swi9i)gE;l)>PHIB+DG}fLm#vr)DrO85mcOPq$2>4flNk!<n+!!2@08a!*F};4nA!Jf1EJto*DQ;pi#|$iK+R8e6QZQBcDKSImklu9ys{PxoPlBy7TQy8i9&+io@!%xa90C-{(rsdv%#;At(?NcyxPx>lXB*}lIU=rM(-Lk%*(o$*!I8v3KqHLU>x!IGzfP!dv~H=6z=r^EJHg9=!qIN6;)$S#35N<scOTC2pHTaddqJ}a|1_ly?dj;i^hc0Eu*0e;P?zv@qzSiv0OQS9kmVRSL<od}EZpQpe6lfMGL#5H(<3=BZshZ!R5gYtEFh9=On$_()rC9W9~GmK*{=V4vrOh7BNZd<<e)+^0w#`OpZcG^SK+NCf{rslURX9Uqda#5BnyN}jSOP#OTZEgQZT?-Y!|;koNf9aRa60zN!{&DbWh`z=5XK`_osY6?3o+Lp5UcQDrX2Jo4m-2bI1U@rMjSyJCeGK38Ip?6=OnpFUyu0AVA1(X90c`{rCPi2)aU18gkhC9AL`D05k_mHwU1sz|74?O#tvnCDdLK)7pwTwkZ<6d@5})R~cx9!d7=%0OD2`XjAfUI+OoW0uPHk^{AVc8XZ9UebS>aOoRgIc*`A}RApbv%MDW^NLjcgw2I83#9HL5J4J!qL^8ox9QJ=z8eLLRnh+{Hv)bAs<7pt4vWOxP*|oRf-`@ZQ5}{HZ948S-XoO(`))m{*Kd9vBNQ^`T|BVUXwLXnqN#e_>7-E>HhGAnIa>4)z@lx2p7IfGwsb4}wk#t;-+OLkfD#NgW3QcZperyw`L0S@<W~G<gOdK&tjV;#jm|Re2>!E#bieAS4r_@zuU;wF#d7)^XP>V2P3Myf+HGuMkUB^FXsG1mREpe&DNt{~HUPEtWk&s(}S_<{<^28z8MMX<#T@IFt-p=&e;wNrw6z(kGJF-zDh30OKQC_h?J?TmSYViu`<De~^%ynpOCY@_5<2ZTsEjeLAov(h<ObipH>y%kbM2!-%sH+*|1f30m6=aTurna52<O()k-XCDYeC*iMOk%ViuE*KqQzRfp!JiT)?@-8kPCa@DZ=EGLf=q9fpw_Gr22{1i1ul}8tx>)3>caHu-P9YvoYO5Z{6tSlIuYB2iA5Y}(Tdo_oCW1FiQ~~&@C!KN2I;-=DHAL-oeFTnBKiAj6g}?)Hfg{>Ko~@wFSLA~RviH?V@k!l-9_PJnkaGA@T~iatm#ie>JGy+qnTc!==c{km2JOW)U<DVW&6l(Pi>%AAL&Suw~P~@J?uYwB1l7=murTzX(blYRplyt96aYx6qZBP^R`nxJ)rHTZ$-!&lN6DH-3RM}c>{TamBO{RrmO7SbC~k0A)bQDl0D()P!*>ec_zcIt4g<UlktO{TAq(&j@-zMsmBTUF|vFs?muAPc~Hn+g~Vx-1IUGP6Q0~R^HRr7#BYKositHaxbJbG@f;_vf@hhZW||?mN4^}d2KVG*UHrqoJuKMBhk2}P1e5*sK_y?B+9RfwvfydGgC<=8$`VRp9<end<Pa2><4QJk%Km5Z*t`9Tq08g|gO$PK6c|7ifEj@SeX2YSy^BB`u?-(i<Inc}{@a)vO4UU=tPi}1R!iF%FL(c!P&1yG7G!2Du%v;RXwuJgx}ZAzYA?MY?~z_$=rjX|d73zaz=vJ0t+!`Vf>eP#4He@;{>>X8tSFdMA908sV4fcq+TECWy=;TO)=EqvcPI!8w^y1XD}feYPz#p{jS-gloXHBPPpOzrW!^c2t=66B6~s(k{utkegiar?!3gI97wk|>FYGE^3`Dc*&HyH6?Hh9QQZnn^|3`-;lz$OS+V2Uq<a4FWfKCq?{UDzj5&G2h^o7Js@)f;o)m<+;6*Z*sqs9}!?1ywq>ItOAr0fFQgd#jDc%KWb(6yf!#eB$+gbGFYhazrKJ}I|jofa9tZKbtkL^N6XEjQEZpbRE3;=A;ow6_%hh|B!G^5R%&3DM;{Bw{aTDYl_pCf8f#4q@qt<RT3o1bi+q$pn2?6^~A#-G|P^1}y+DBJL~K?ld1b_8Kr6v=68|Z>e}~bcS9o6*==s%rSRB?I(hM2HTQkZ1Q9ZK)1Ccpo~V|xOmK^;$b%w*uCG({H6t}?GbHTo^(?8Fg8*ltT8y6h=j*VPfa$UIhL}Z1cY?XPCo&7E$1F}(muz<vC7>`l_60xF++x+4y((zRAbN<iNpZ*V~L?66QQSOLUzj*&Ko{1w5qz%)n>1tNd_HF<>y0xD$3G#_6ovmU9?l#95w|~GeU1t6LymmKhCFJlYIWN)bMj+Z-s4o++~=a(PV=<rbU<qurRFYSxnR7Zp#yTJ`L5D;nq+W1ak6F_pw_R=DDKjWlqbzVldK)0>|v-#soc@p&j-8Upu2pVT9r{vs+PF0-zE?0LEWpCrntHqMM_*vFf@aii`OYMh%!pp7{As7+gcJkxeSk3<$AFMovR<+N<A7+9<DYgfZsdWtMdNFEzpW2zx*VB?jS;%VbuY&K%0QT@Xwu=Ei~kL}R3<Jpz)!hUkLj!kZ;Y*ti#NIq{;|0HR_!0eGI}4A5)g5YvhBhb%oP!oFwannv854v^zt;8rWy*Xg(ncs~58^&~7dgj;NoB=bQFI#UYeCP<wwdbpZSGPU4ea%RwzX*x1XxMv$8n)`vQ>j(}!!!~g6;}sU0K4!1<qs|c+K7EGds(Bh9jb_EtbR%wp%%sT5AThA-nDK507QE<aB6i2IO{mnbsC#wcmo@Q9T6ugBfS|<#O^1P%6)hROC4zJ2AR;lJq|O&?CcF1<k%TH&>K8^NXU-e~Gw1Tp#ItED0gaS-pvS5lRR^C(&c!edhH!3Ll=lw}*U*+@iq4pXWuPOX1T;Db>n3o2<bnS`*u&-_UWdiYx{%4dq(GrQ@3K{wjT7C)CUhhXdap?)q8$3W7H-mFN!vB!b~<lS=ekNxoz$%_0N0<K<~=&Ffq+@J+#bgirJx(fzxgn~q^0_b@WxO`l@#Vse_vy;zrAn)K<I1g4(3}h2bbo)MW@C;U}>se%L3zjiw4-Bec?{r)9UXnRAwJxzaU<(s3F?^c%qcXsenklTheSj2B6XcE%{+6-j{!Qid`GaZVIdS=1)zdK|j35D?kmQehXWUICLJN&=fFKRzOm+&=Ci_`ctB|26JEe=co}I(|46T>Cz`DJ2guxU|gTD+{y^4Okxy9fTr~i|2|3J-yQy%SGhh&dmyI=Pr}2bftZLS^a^v8SZ!#~744{;AJI+{6c<y(8?;`<Pu`LnEL2x&gH_;X^In|UI_$n=@@uI58pbUdHa5m>`81WI8s2XAc*Nd@eov02$mCbSDn%V~b#I_!oGe1UjKeu0u;f}1V1RZT^K53Y03v&l5ik|k0_2zeBtIXRahptLD{Hs=K~arkRNzwBg{cpJnBQ%P8iM<`(fhxjs=Cu;F!-Ro#$Cg^JG#X|Cp~62oQSL?W2fyNy>n*bR`j2$N-dUI7j5FW)e|HVs+&bGTy;8G^+QM+Qt^77n#9Q((WN)C_T+&a0BEoE8s3K>4y@8p(^1TrYJsbXbSPl{RZ_vvF5tK0dH=~6K=dpu&4o&aC@f1(zTrZV^h#c+t%yUakUR4vL{U|Dn(@wM+O&ie(>NReUa>BE8cBDE-s@Jh2lDqZR$RS)Q=psmr925>7`jtKjaMLnLUo17Fa}!flcFfx@+wPgO_Ksu*D#=o3cR?UeOZAH?hf`>sNsHkG}+753!cd-w!=L6u&B+}_$j%dn9PY3{|68RVseaBgBb*Pk@~x^S;uoyEQP|^<w?#Zx~yDy`LTT|L8pzhQW{yoG5aW$3a0d!xVD^7Hc3Fh&!!sAdLQWQ*^@sj$0m(XU17$;pjt2s2sjS=J!Vj<SZC2ilW{}E-rLJ)PbLgK7m$e0W8N;>ZmvR6HWj{n*a74cI1nZ3SJ_c|#-tvB>{rH%AA~05SsOeNS<T8^9Q(6DTE-1MwZ-`^Ydkgp*RmPjycuC2LzTu1HM?vuk5L*DZLF>9kkTv^rlIN03K^>16m;=Oam@A_B&@M+Ao5Nk(t%D&QH}`$*Ei(%18jc_UFtFmDp1p&Q(k2wr(FVt2a%i_qP&F?WiK!h6V77D1brlV548CNsy!1a0EQ{O{joB_diewe02C*SET1kD5c~a|O_X^!==G}4ohTp1`grOaB2UCO&Uhe8K>+UrA6t!tR=_;x7A-bF+5`$)Lig<D{noN-h)GH^Z~@&CfXjGgLea*UXUi<9u>LIb3OQ6lfmT#H<l!VYgb`i`-W6%&Bb$YZ1)5DdKcHYH)NP;r2ZL&EGkXM6Tg?#XEyJzT9?{fGa0Sgj30RtI66)fWOT@1?KgyGnW+s`i6;Pj}r$qH43Gn%e^K-c$YKg>V>i*Vg!4c>k_P47@B8b3WiYP?Q(1W1`-5WGKf)E}b0;$OEG>6F~tx%nZw|Evpx`iFgMV#)urY$a>uhrpMKZoZqMnh;}!{vmu-@i$NY6Z{s0hN^m=ryy$Kf8l~nB$yiJ3<HUpqw@Oa(a-HV3VSv2rs$(X{Txe7Wiaw;fHHm=KdvuJ>uvPVJ@%u551^01>nD2!PNH;SQeN2L5V4kwuyS5;p0=gB$|I5ZH3{&4P}=9l~2zMM1PVbP>urzbQVwz7uS(#<Aa@~5%OAY@G7-)@HewX91OB+#Hz2q>VT>7O(D9#m-yMbVkQBT!vNpsyXfFCZE-rdGgjI%Sr<8%mjwf~AY&+(66Gh45T0K4t_k}$rhP`~Xe?}vEF722L3%jd!Og+C6YHLc{~^n}K@wwBlQ;{xP=2^U?V+*mQjlW8rNsR28S2>l!2_Uxf_*#4x=tYPJxCJ&M%}f<>OPQs;GowsI&g8&qb2O7$ce6vP1ytP(<cE__L+`ndl#^dsQHcY2}wTdD`n0`1}el<C5>t{>X?2V8%+|Cvx7JViJYrrJMSbN^x5N2)!Kh~zbiVXn|P0zO(6Lx+hAT49lu_Y!7Jr}Ac=CE*10&{E)IzvUTFS8edW#Z7lB%F6H(5ln#5_dV92PsM1NsEUbx8c%gg;8rj!r3B<BEr@2v<yz>vcv_0HHLM#|5<L4+1UT?RCSUz@|9eemHE08hBxxE+IYUxh9*KxauR+HeWUXU!39iDX^VSwyjRI@4c`tfpCfKhr@Sd}*T*c=RlKL^lcjxo3qytU&@|Zoe4W2TXB9zt$veAyUZRFpI&@=Oqj#A`R04fd)3=+-0hf81pz}sA3P%kR<iIinu%7m%DcwAD1%FL((=Y*3B`{5`j$-E>LEEN$3)yC>N}raTJVJbg8&)t8N8P`+iOuJq?7OoNxQSC}TqwSoR6eJ0Sz?OVXHLM3o5m=qzYqonB()#d=Y3s<Kv182P5<wZgnAjJEgtPoV07c7kgq3c6Cbk&4#LU<PH%L!QI2|JCd2w_K`U4qz1ZR4n$tW(IQ(Q}oGk_UaABi{lT51jogTt7Juwlx*U-49k3Onp@V_LX2d06AIHWZ{?IEjk}21ixfD71<=N|J~qLR$XWiKjY|51Gc*O>)|2fUJkJ3U3IM#jafQ6<39B3a3R?moPEi*&(Hd*RB0w&Tq;h<qmMLHx%-c@pt|y@wgwk{*gg~rp0)^GI=x{xyC{UIpnID#6$&On{11A%nt^!v^z9_*+-W?=DQ8lHV_}r|%ZG1pb2KYAyOeg|6qHG;DAdRRE01U$-0DusS6{f9zyREoJt6KbzeDUz7H*yb8j{!IOg^AG0-WmD5X;by#C%^z8EEvuK%mKjx5f~Pl4Ge-#XH=<#MQb%NdrnBqi6~o2z*%P%C4pJ>bU7=H5fKp+Tp-G6)k+Ce0@ad`VmE0mIuc(nL^tXBYp;uiLc+8oiwCpL#ln?KqtQ@E;P`NOF6KBDybKvGWP&hXaOQ$VBC+sZFZG2D88n!MaG16mFH0{2F=2lJW0R!GB`QzzP_4?gGFtIfno7^fO6ikUR>%0-T2zKI)t_Xe6YwZ&wKjNT!Rp<n3|&-5MAA`cS!``|`*k*{P&!PKl#xcuJpMH%v&_3yp1nrKi8L?sG8bQbYQK&#>n~TaOwr^{^pYbv2}VhU%cHUTam7kDh`EN4(QGL2hHLq2A(~+tVfCD<tT&~c(t$7@sSOctpq19Em<FgKy@jYM@>S7z>u?-<u1gketR9UakGPN6Au7s9bx3Kwi;|SOG$`^_@kI(NtS#GiTQeL)ff%KscN;X=Q!uk)*5_PsX1y6wa1@y1!(qX&=fJp2<9wo1iD?i<msZzD$qLO-x@ekH?k`bm4Tf4&A(FbILWgv<4u&1iL&;<^%w<*I?C0@O+OIm#X-!#GRcgq5I$LpNRd2!<sbu*)K41B~dPmwAB*wtF!U+r|?JcK}cb6T7wDRg&t(A*47#J8n7&I5J!EOR;1>R;m6n7}MCjAO*^;Ssww%w_!Qq93;ZjEyPxoDbGu5mlYIFG>Izn4+0!WGDSl+A<qZKkCd?D`~da(xC1Uq8W`t#B%kg3^Pw0y%H<n@aDcyWe--jhY!ENh9V+5Kf?<D$NTT^~7^!WN<F9C6)_c4=-+uMZ%z<lfcpzczs(K^7qB?8g*YT+|A*K6iE4=V1v;F|Knk>4FxZ6BW>77g7AnT3nnZq2iWx=ixH3B<1^0$T++wCYx<mRb)8-3bBRS%;=}77`)n`~0;aqDk9Yl7C>f?tSv?1vx@=B_l2eyG-5vDnTD=$FsH!$T8#uzMt5Z1rsn@CkF^wG8Bp_oOM>FZuNFSW{6u^)qI6-MGIxCiSj_QoGf>Jhn*BEKFYMfr<Kg{l^A#LeSnc2hhYNghr(SUo5GfEgC0!YgcNN3_q91e$0l_(*E7L63b24bBBI>rc>aJL>rS}rSDC4{}AmNh{cRt7d8vmZcetu#U=ESwQ>!Y?cqVAvoljj#yt#I>>D%U+c0@(|C#ayD>iTo6JJ;{xF!fG{q=Mn}Ve(Gl;xg~**TwJn29(6&qx-znEfwn1o3MDM^-%T>Bn(PgdCEpM}BclAf5tJS32AL{;((1bEZo^V39WTln#j?x>t^!P7g{~>}_w?ss%?yh2-wWs86{QnWk<31VJJQ0z|fhD&#jlASTDK#I1D?QRqdVpq4KGU}<`M6J8**mF^gOUny#=Uw@{Y|KC>rog!TS86O6ifPvk##UKi~&|sn$}^bk5R3s=fSvmGFa^AKb18=#<J1Jn?4+ki)Na0+H{7E$}4vfEV+Q=d-_Nanxi>3ABi`c%?7>;jRIl-b1_*z>1ccyg9R_UG`l_W7=<b-yijP`2zg9<X{O9&A#ZQzSwqM251KnEt4GbqnrmA@_?}A=-Fw!DR)0jt+N9Z^?8U$CjZHMT=bAPT*WZ*cV>5U)F;;Le&xe_HsQLW4tX{`=Gz_`cV1<swd-YoK>HO4@MpM@3Jz0wWn%DdF7f7&RyPEKOTnvITbs&4Q#gt_?&&neSAOG>ePc4H$V1oYE?^d>oYP5f{zkM+&1LqA;ToIg(b+JppS|kvZpCWLWJs3_ZLC`qRe_eiBW(pJEVaU!ksr3vD9)rhTy`4U2)hh8|*XIt@GO|@RkYz@PnXy^6b774O!>~@&D?})l?UA4~LK5g$xxfUx$mmc^_Jgwbt*CIRwTv}iiP@#V(BFhj^VO|hu@!e#6fe1jKdE386}IER?r#$&k<v-|EQet(c|X3*b-oB@(pQ=Iml?(H3{bH)XSc+HtR)hDs`A^8b@)HvB!ZzgsUos((f-5q`KK8#oLE>k;R+{Bore7JXz=s&lii96=OXJENBBPy2bx$^JQTJ-P-f*aPFg+6!#K+vky3q4e0;7ult-Q((7W5c_c!_?D-ub|5vy~hmeq{s(`tqC0W!V<sr{ISC27>ima|3#tXOWSB)cp|4+ePn(1AZd05E`QfMvOz7>3<-t+i#6y=UYt*G~{|pF}t)z${UT`%kQ4R#freWOnnYBIMz@CjKSM#PfT6M8mTB&O|wn2mS*K(0@3fxO7aR<ARYO1D2L8Al`hg|5!Hvn-&s<wpv8kSa@?WMuMRHhVmNLJP69~dSi?-_!=txF&kMZT{7Q<#iq{V>T?g{ymZm)CRqyaLQK->bfimf76<Z*ztxpWYkG{{E@e{~<;R%GsAM?Vxsreg0RV$A030AF5{cvifjk^%Nha^~0m+ieP6UaA^>A1Wr6I^zf{XzK1V#Wx1{y>Ff%!-^T21;=2SuZmX?&vigKIh&GLWr@oJHR+)J~|=d^A8b?)fSrTz-nCoK{^wD*_X!^P0KO-gZ>xP%J>X36iq%?!syOl1P0$d>XQOb?z&^erQGd+mSv<A1-_(Lyi4iloeI0@+Hl=rE$-shKR?kq4J!2e!~gCQx@YKP@%B7_X@u>B2-X|XZQuyBzAr{t62v=)Ot56h2k)!>_l83w+qEN6zUz4u6NPG$eq7(6?K&fUoev|@G<etcDov?-GxQPjE`|_r%%V*i0JHOd~MyTguUH$2hEm}t5!c7i@tE1|K3k6`I-gO6|Kr<rUuae%2*Mu;UZuq_yH`bc&bn>EV*t>!7>WQYI54*wt4B{RltYXWcgaTh<AUeCLpCf+?F7+AaS#t`}T5<EFVWPkvD1%<aZgcD5}?KH3eNss0O%foU|zprr~*LC*)zcRBYqV+b$W~|Ly`ONX~r*kZ+%z34)Mrqe#a~Ve5Nj$YcT7lLx6#x!U|mTHq-z%Kq18qCPTMw^Koaa7`wTAkIF+Ee*{nGP`Vg6Ba%K_R|@)EiiZ#g-p}7DEW>-qG2$319GQ?^yGTB#T5%#K-`KpA&5Y-N?hOs2Q~_q1--Q)fr$OfRCut4yks}30pBID7~Jdy6O2!#3@*l96E2CVf=4=hnc4ajbfRG>>a1LC`75|MVQ^8SrFm*Tzt$keUW<I@^E;RW>Wfwv{05AsVNw#1h;+dfs#qTOd*_a8qZ|!Rlc^B0Dq~O&w>2<fC$yT!1~c0GfL;XUL~TQY(w*+lJgJtJlrPA|s;e*W{<4cOH=A&Ed^hTY12F0;ZD*R)*9d@;SD79#74NK1^{*polPmVNSAq7$yEBoBeC<k}@fCp)u^lZ7w6RBW^yt6_`R=4_MX`m8oScl=x9C`=)fF^3`m$`GF~qeVo18-T??`M#9%e8<9BTSdx;n@!h;M~8{@g73+kK7ERpi+2Re};}5n)2cGBR*9Qi=`+{!k2Jm3XDWr=k8m!zuwdwso!gJe+8p2QeH|VgP#MIkqDu@>*P_m7zN!xquSEWiczc2Qk6cCH6pSbjhSHUrP@?!qe_+TZAE=melmnp#rO@f*_Efca}wo(nbo4`qf5hFC5oPoREzL7s{-d8e=kY9a5MF0Cj5$bW=f2VCL7B>N&j2VhGqOG28y>M^HjcCKNV2-07eOnh>90eCw}z=$g&^aAJ~Qg@+qicxZ-eGgL|sy2IBmQc#GmVpEGrH*{Sn&=Z8odoqy2!}~;9i<OMeGB<aK5lc6W=8%bZu1GC_6e5)nuPV!CQ2~OUOB<qs;bj7U>-dr`sA>?P6x+B_tr}4ndcudaMUi)_7~y7AQWs0zK-fcivBOb4*LH#{LF-SR1P7M`tfQI{2AMW%ef;+!AWz0q)r!D@&=)=r&br^)u+I~6&SoqX#bRiF6y_YD0p(d|_xL)qsl^bPng8Q;jT;g+vl7W=YOrI9>}6C$EeTsC)hhucdIKHBmSVXbVol!#ns7+m4fDl5NlE`dN?P%0;gPJsX~V=E0*~x4dtrUT2~)C%IpS^vbCRs8`F&V*IyWzlj=6M;)-*?_af|9sFX3RG@m*7BOTcf9+Vee1`A@|62Pl1je2k}_KngMNqeKZmN9>HSkJ%wS@8;JC4ra%fDJWsmc`_Mn9E(vRy5gnSJrX>%>Ga9^lK-$!w2|<3<8{Rmw8BU){r(n|Kn*7upqn60`;OXY;9%>*02tAhjhBnGaP00V#rPIng6Sjs1XkUskJ!;g0bXPa;rRAA*S;Rq@?K&KAVn|b#~<-UJOjx^B;}VdIB&u+_n|cJpUExm3`O@E_6A@6_lIJCP^v>OT7@UEQ{Fh$atC$<fA|Fd)|QD7>*B}Rf!(@`<#>N0fLu9sPY8KMq&Q1krzi^FqgSE|k*Vur$2>o>$}E_|Fz3Wr6<~?wr(ISs-W<GTGbg!ZoZYA_LE2Sd=Pvk54bb+?8=E*Ee9lpj;u;pcHAuYqePqR=x2v%Rb|>v_hr9$JUCWNygCN$L6?HS(HMm&q&;3k>kh9Pw=zQW(`^Md<tZ>SKm;!pjs*MMWIO!s{b>?lv!`px@DWkL{U?-F6$AGlO+1fKggir6nk}L1=1uG*x*?!bFZLm8h9WcZ3{^5AmDM;N+ORAfdjkQM9qVEsv&vn#pJ91UWyoe5iUKkT)01S)jKcpK%KarSdhC82(NRMVFIMkZ9%X;X2ck%wKM##Bw+(0k8yS{i=2_jD8GQcqk;~kIZha9WQ$E-?L-s9%Xr-_T^Nv42|bz%C7+h`VW)Su;q6^EwnW&b6i1;)A_+2S7+Ih*7Vf_WV4T5T~$+JLWITVuyWFa<XZRBeOXhnSzxo2#t&c1@^clvr5PUHV6m;+#=U2RRAa*K44;vAwX`VPx;z)Y%Wm{sPR0orAb)S&%Z*F$Me|5Qv(Y`?~wj4Poa2F2!3@<(Q(h8EQBSzi>f=<fYEPBI$fBfigi{!jB%ne~Xm>iJ>`QtQt7_&ShrY`GD^S=5<`=#=X=i9*lt=_uwe9&V}q0tD-Vku@A47h^1!|v7h~!MhWEPgIPS4HpoUB2k$d+SyaK?@bOyEnHNM05J+TR+p)9DiDukFk<N-a&PI6@kGSnsX~h`7cy!~ab1)7VF$x(<Yh%Qw(#tT{&YyS>LaTbZ;~5MX-n%hRzUh-`BaEEWBrk|ytP|aLcS79`WK<v6gzBGlqd7813^pnbI*J09SSv0Hd=RPIJu`f5UsVb3Ju)1X4L|8C8#mkpbTU1$CYBOwnKF;9UrURisg=gXP{;a!?LRN$pz81nrmaY@9>lgI|0_n`{5X+evYgOQ3nUxD7altdkXT8fjdeCc7=Jv!v_OpW9XBri9ASjRYmIH?s{sWxr#x7MZ3%eW!rmg;66`-0D?AYT+zXH?!6!vD`Lq%#pXxQG){{BbRM!j3wN(NdbFdU!F3eTd$#F?QV_d8S^8uWjx+CV6-(vs}?R79^oPsU+N&}dC<5rhGkumPdjv^$w)f!|%Q@oLShM%FaqHIx#In4xc65(HZR?s*M)IR4^@fxCd9jE=wB$N5XSz1KPR70EAGb0_~wqY7A<g4EzF)?^4GQ~!%Avc;|;5}?UsPbLhZdSOG^_z?={}zzwp#mm*YAbt{yZ%=97vVE(Ct3ux<y+dA)|OK&L>Wm*a;F5{R9m!`#~c5rX!XLOPAFqbb}@P86f_-r-HQ8U-yl_WwiSe=Np;{wZZcRrcQ!G$>WcgaHkW~i?0*vn7c)RHh66`nA%*A5KqG2q3yQKV*j4@LbBTS3&`(Uv7=-iLDPOeYjEO;A1;|l*h&Ej$IWU#njm__&;<6B_ismfUy5PP;$kFW&sU#w~z7cMh2$wt&T`>W-3km1I0!1+$Z>BjJbZLZQ!_Olqe6n9BM~kyT7Dy;%rOrWu7ES~2o7hmn_`Bq<vOdq_u$mbq11V;FBDI2y>g+JCbN8PdzJI3ak8x5p#5P{(0QyVzOI$^{^$Quj3=ukimSH&7@lL1G?M2v1^9b1Db!PxrB+pvo5sFX|P*aEX4AayM9k;C2eWXNRBpl=^5a@t3f>%aLgwPHlbA+JWT_6<B<_wzX=}m?q<lMVghvo!47)OB4=8?ZQE~1e(3PYF54UOKC-C>%?rzdF=q$E_;bH{vDXV;Lv|K^JE@TLtHBc~FK=Idk&DAD6TZ5}bfB2_W72XpSIu7dW(f<#B-Ow3@$qdUBW&A=pIJ0p_Pu4x<}yr#NjI$F6YLr&U(k?Gd)8%3^q05Y}vWSF(i?jH{a>YsY(JOBXzpwLFxdqBL~#&QE@TDq$>jgrNnDc@)4zE;46Fq$w1pT$5sG5icFyG0?}a-3{$7K76Opm3a)g^Hm>&JZ)3e=-q1ZH(ygMbw~5FqbdgC5Pu5oXaLFjGN(EP=a+!d0<ZkI`PC)$kee>>fN;1m^%Dr?8S@bW?ks!FOK@7i{oJm^L|x+mxx4lG;Jv|f@(U7D1>MfS;Y@gbV{{o(Nb=(IZXgfao*^{4O|Dp$RkPh+B_bxy4dlH7^!M!o4#76m3>q2?mMs<6~3#glV-jq(r+`z&k^N;?X_gKAvBL!nki=E7?G%T@0pVvQmj`e&@^t?En-BRdd@hTeHTRi(A&n4w%Fdwm#rIj-$sQm47P3-^$8cpn9IDMw<*Y6;kV8DV#Nf9tJbA(jo_5BJWw0O^`C39Q?@%{nbDJLY$38jC9$<?w&hx|WoMIT)U!`_4HN+tqgi=uv5Ch}{a%cf!A65k^htzALT!ZiV(~IiNZ0>P0Mjc%T@kW|)6-l;K;fdWSHZ*OIFw^)z#!|C;sHCK_X`=pcKA2*ecp-bdA(dn`Sq0HJs=v%=a=A;<q*Q055ji3L=j&NWB7mh5<IV*K10z!PK6l}Ew3LGx{2Fw?gM7?=8B`|*<78G)(CLHxT1e3m-1It5V)1Ew%U4}+zDT(Eq&bWXXz{Y+n=S01~trOra6W?G!D-n{g)vgbxL?uP7cLSO4bKu#GwetilTq1eK$vu9|pWjNuKq`$m0eZkZgJtI#s#Ijntp~>)HmhUW6lH#RZ%{(H1ja_aDolYqxMM{`&z?JJex$Djx)$B4DsumA?udN-_@jwdR+*uzV8kj%85)0m$}5#IYp51!$qN;p)Icb=TsSA!WhfH_Su4J573m98(^6_x!!5s?m9<LZVW*GCnwTOnCc4ae~W4{DV8gbIC2gVQd-FV#cYqFAd(jS>WyT)T9mNMdNb4SG6$^CM4)3vdJ2#&3?sP?4D5^sZ0z$?ply7_r#XIJ|r=xazH5!cADp5%8LcO`J-M6AlP3RbpVH`Gfru7ig|M(b$O8iE6y%B^#AmTW9^9!5rsWZ+HpJc3>&qzxN30_x;TxNK%*eqcY?4({z8M_i{q~{MeOVTIh>(7-475RoKz!Dib2D-Wh|yrgMBZq@&Gz1r)lCyUBF09F(cOV%H5@N)*%xBb{IMcr{rS9P2YJZxTN7tFTv-JsDT{4Duga*QUR@lqs)=B%M(bs6n8?9x|yn_Te@@H=rF;V(8+plpQ&Q0tsvl+%^D!?yn-}_A~-|AQ$o6zJ)aPP<g>y=Zy_I$u$Z4UvTwyz9cPzZZQ-`i29UUEA>z7JHkxf<Hq)%oO}>zP$NU&dN0BLa)A5uYS5moIwlQ|OmY?`=(?BRD=9N1U+cyx@V>T*qI7mt3v8W8S@fs_obGpFSp4Zp94Ks#B+!wtjsPp$xK;h!Aoxfm0CbD-7EYfmI-4d4CTX^=|GZeVeq6l5(?9fZak(8M>%`C-Tp5QiZ*M)2r(m5E2pC4Pd+V`@g$k(4L@PhqG)Qdpoqdo1iy2|@(eJD6~+OZ;fgC?)7#Xt|>Q(4=FNO00jv&_(jqoXu@rMZ2vDzfUB?gWz0{5)+rw1Wq8H<<pga!?&B8|9p~L%MyGaw14qE1pBqQOq<m#`%JLN_6Lnk8D8)o@>qh>m#j<p@?=UUlG;|ZkA)kXFldDp)9BC{bL8@<Zvw5R=DuQe~%9~?h8^2q2xcW6TM_<2-`1#d{I5T$i}eNVa+|8WgSqGrdAub%%Gl=Gt`E3AwQ-k_bwX-wM%f~GZCi{e0Rs>Zs(|44q(v^76VyGCgqcdR!bWj(qUlRa(S*b6lg<z(^>;J%dr7>r8S)42n!;gjlS?S0?$P-@d}+fOvVbBqfOp?CwjrEi`5!l_CP5tq{@Om4yCV~fe$I+hty%nDMFlKX#giY{NQFaYZWo<r-q@Bysjd(&Nn#X45@$k;-ss!x5Bzq=z?|IKo08YnNaw5st};F3gP$z(>I35!ZSya<p8C()TR`9W;3hzuDb$Ec{sH0BFvHQ)Tx3sjvU$x>QgI7r;t^&aa_YgPYBN@nF@qiYW9EthecN_2otO0G)1`7E!0MKU4@pLM;$$Sf)lF}m?SSeOx1=moIqK3476TMEFq&s!ehw?gWMX6vvA)nbJgZllWUM!Xuk1)fk5MM#?g@NrOQBbv&~LEQ+o=<V{Ju#Wzqo3vD%=*_U=E45a&ZbH2on^bJ+oH)4D(8&>Tl~>ijlcvcKQb&4W0bt*8sxDG>mRx`rQRS@B^w`g{|-vUAzLnz0i)%<Ql%gmXP{TFAqOmyAvKu)!FZ#OQgo1H2BoEN+J&y(S@UQYg+PwD;1z04i+xjX5)EL`^_|XMCiM+BpK9w1n-#Ox`JStviX1uA*g;Y8Y-r=zcTasq}KIW_S)OB{eY6EB4i$X_j4bejYO*UdS;VA|I#*m<Rojn-8*YHcE%-8r|?QoNH=qgSLl|dMRe4X{=&wu%C(?h9I+`mDDVuMS@?1YOq>Gt#I!GbES*#(IQ=xf9oCG(J&}$Of4im42)zEq|f{imm#T*BN}JYfLS>7BzP^V-A0Arxl14&wH4K-N|<JZOH>VU`5k|bqNmr4bwcKJVj<;>%&X5HGMO`=NP2hduVEA{V8D!MUTEmbkb;Fu<J9=K{>=7(`nT&ChxZ*s#|?*IR#Cab0H4Q|S(l>Z1pSsP>Q4lph!;mdC@O^STunymQZ6x7<@;U4#k30yVeo=w3u=uPw<n}*g>tK<)c6fiON877val;Me%TULedZG8-c%B$pzzoFc}|&RrG8?t1X`zr|DmOLQ#4+t`0gv<>1zQ^#94X?hO=2>>O`e)sY$u|BEQy#pIMCmuuk9*Tc9uKW>xP8N5*|tMY+e#9#IIBB^e<h6TZOX25WM8O(Z-8ztN)2Vs)@_7dQEX6OW}a2;#a^KzIsV($IZJZ{c+I62g@z#zk!y5M*MZV2%n{Qi;{bd&EIugf#qIvA2F6h;SnmEcED=cc}Y8o9-!3aog&G(S~RJavaHGYvVg<JL**>=^1qq^JuWhaPgX8pf>p#utSOhf2KrtN8MMw87$cdRtC5HhUQ__z43l}Z}OCKHIky=9v3FBaoIjyD@UU|PLvz7W;@Ur+(kZy6kiE&mlt9AiwzMUJfkIMeREJ%i8}_1a~u3R?W>zBtdB#LtyQ%edYBf3{FV#1@28!u^n4_Rr#Xi7I-WCj34Vajn+b|VhL@}o=x7oyVC`6iMsd}ckhz}m%|!>))-lwoZvNU0s^n)t5fo#P-}yH+O=SGtY1mPtLvwjXJq@C=jAyFDBG$8|leRt4Xv1ALGEsn^_?_w)p;}5c;w3FeV8p{Ys(`L{<?;;Ww&uX&I4Hl0Hz^bY1K9%uvvm?3VDl{Rkz>u}`h1~7rS>ul!fYQaRDvB9O`fCRNTQdM$@NxXa^YTh4^Ns-S;^J=l!ee!pKl0uC)b)jn(0`W(!@JmEC%$XkFb%7ffgk9SK5y9^DS%9(1<E00Ou<Ll-@rQpEyD-JKWViOod_eMZLNNWmxea?rDlQ&V%&IL{zJPqv}S#HAnWKn7s*{9W{|g$x*MP%*3zxO>C!#Gp?mICrJjJlKLPNFVuA&eLF&>4t&?c+SX1KkzK~)S$<wH!Ek+AbIdo!5Vni}K&=-<KxQ23p~dgh14u5q1>@9WXzbJcRvBw_S+nYFZfSNB@h6O|Tc#Hztu+YD$gS*ATbqnKGiXq5lTH+BI(_2P01^ryc$7WCxh?jC;zLLo*z^>Ey=~S~qaW@IQb(3idY>!RDNC2<l#y#%21vprXrQa_!rBVYK~+En5D#b-J4Gwx3c&SQQ`5;tYkG#oI%ulZV2^q|meb5o$s(48n*h?{H1bGhd(KJBB6G%hyx~uOl-Gv-kx_$N1w0H!MwHsA6!Un|(uE_HASY#={^N+S%{A-ma-St6hYj3Ypi~5zE(|N`MQ6+ve1=fRB~!0}s8Xq)Hpc`*ICec^Q+{#CEA`4x(tJ1)KHo?<RSm{=f=O50N(^N>NV>TDCYW!}Ye9W>j2ysYMi37?mt{ojUN;dJ4Tewzdug6j9|*P#+T_wE`7-n`>p`;f;Dl-jBTobrSa;1iZdQ7MKm$lj+6_(f<}AVY!FN_TO%#be?byE7-6sH(C^xz_9v9D79?uiF4Z|eeKeQ^(5Nwcf6D@1zMosmj^w!a)jHE4WGP)JjhHoZWxMbyd)s?sqn)!ldyOt!7OI0n8CxwYnXo;c({Q$L+%Jwt7;?oVp(9k+CwV1;4>)bvQAOBo3c&-jRjTp@>lJ?6%`Fo_xHh`reR+uQul}jZVf|c?)xgP)RrC{|Exok3CSv<dgoD4;cWqt>XrjQ5uSVsI8uM?g);pqXesy+BVKT9Q^eed1J0j7C*U-}9QUR;wo2rLK9=h2B5Gf(>Kf?3fZ2qDW(0aq~}Y!70o6w=f1u?SvMk6rjK+=*0hWqE!@zSk~f1|OR)zCA;fi&t+@sPs4%OBHWo*l5321wIBbF;(~rYg~LC1^1%8t%c=jHY^y;P}_L7{A}yn+jifv*Z3=!6^#d#4F=f}1zV$4joW<DQXa}iv*e&O{$$H^h;zX3?mSQbf-8>xg%PuqcXtcO*s~=ZHO)#2LG~_mSWcRz@F+yP{0QRT9RK(efC9Jw`%^rO6e}3@V`#lF*2VCJVdTdce9^rwu2fXijgiH|E&v=((6G77Pc8%Q$^@;<<w6sLp6|YlKZTzPg%f;X^G$RY9;_qi?7=TM(CBG2l`L5%(<4*6TNfq4kp%*OgC>7aa2ry>y2YC|q=0a0=M!C^ANC4j3-M?+^c2Yx>4TzBFh?AAOm2g8=%Uy#;-Lminb=qT4C02G(;K?RdGknIyMfYAHb*$j+IkfAwUd%!4D@|u0CC7EY-~@AC3{+Lz^rP8hcb=+jS$*mO%9w|DOD?+Iv5>Fm+<cF9STqqlie$y^3Zlz@xUEV_x5iH*p41t4Sf%uw+F98%fAw6@I6jkkisj4T0n!erp;`Yv{{c_+ni+d3x|jg09XiO;y>cK<bR<s6?&qK$HN&B&#Xd{D9LE`C`?nXjC|9Yg~W9H=-dk2n#o7Ntw?NPir+asYN>Eu<%j0y{$MhkD6l+{&`U5NYKZ5Kiogv8W|9T+$%KFXeP1}ZHW+VGCQE&o2jIuos+MY>J`VYRGuWpCD@udS>4vn$#Jm&kBb>92`a;<cYOchoRTr;EXS7#O4xe4sC{he?j4B7`@2`Tn$7#2B!{+{rtcK8f_LJcG(jlp6<}lJEd_AH4W`H^CA^MLZ1k?wBF!;>+BAf;cq(<9maN=K)0!$n-)oc<3027*A&f=mQ#YIBV{3@tz+#kR*5r}SCz#Lm_Nx@G~2Qy<b`6~yBUDEilXF&8rIwqKPHx(#|gFP~YC+*+8Z;B$NK_0p!=E0|&6_w{R7+Q=)rdDsA;iw+2EGO>1Z)u_V;SLj_Z#<|JI@V_ETEd;{$TZ+u>y2KV`V*T&9+MPhAY#NAT#=DBOXU)j<4OJ9xqZo!er=b*mjQzduB!nZ-tRS)3zuT~H&h_BPq%>?9fIv)O3Qiilxsw@d6(i~+E=T?&;*cHGXaLRTQw7T$%YUFo&5JqL;CEIj0eba#?+rVQC=94BMF7eXXF_oNxU}#-1^E*Vm_ORR@+tBLess90Utr%Ko6meLS^V%5f><cE@tE(04|}&-?jUmSUzF8LOSg%4*!Z#ahr-8k<e-2G~?hV_2Is^p4Ck_$h>8I1pjvvL94ZglflXRQ{1Y?|0IiWGT*&xw&5~AG8ZdwHW&vo>(7W%{<!=~wT4m@e+jjqmWs60Y^_%_4o7%*F_L3T>;s!A(^B{&+eC`;>!Xt><u7%XC?m@JQW7so)Z<Kp;eDXbR!Hk`vxgnb*Y#QU58KxO1Ct_0(u=0T4mo*}1gIcHCjid@0}CWge3aDi(?;l`vk4z6R@HGA{}7yU@de&B)O-`)+Vr3zuGo<O^FVwO*-ViSP%sW>2DWj*HlK=LqVhAWB(_v>b0r^1AWHneE`QCN<`f7N(PT^&^v%}OoKQcW`VJt?{sQ~hLgIYJFAuWiL*=TCQ?(cmnM|9+kp72n*%Vt#_^kxne{h9@r9iQCejp?CAx}d(xnZVST>S{7Sc7$$Kpk?RhPgM+f(KcHw%{$eDCkQwef8?6ybEA@n~F%h>HffRdY2oVR_$bHGG@88i`%15&S0KXD$*h_WTj0KN%`7X3AJJ@8jki)LP&mU9S+?7+N#66zUmocX94D2A<~U<lLR8Gj?Lgu@PzkCJZwTp3vV>2s9+GX7>jY1w+WXpD7aZI((E|de)me{`v982Ynj?t?`Z2WH_AN#BBK*5Q2sv0d&!s#*Bvq^x*VH5T1YX5&mw3?z&Q><oj%ePX|dF*^4feS1-H{ECV*$>IruGs4C>v%^j3Tw@iE#;oXRloYD}6Sj%(qy+*HImEpZ?)WD*atjFfra)4`j>(go+{s2beA7dW0(k!*t0s>1H4={5HHGM^aKr1a~GjS|+iPFncLB&nj#L9+{kPAMggx&K~Z@bJ36sq@eqVy0KYLEanO=Kh;$><}gpETihzWy7&sNLSnD`AtEU!3y~8^DCQs#KJAd5&v2=gCKTJ6a-CUrhrh-VKJ2jk{&hf;&c&M{w~6k&tu&)HUC0AtQCpFSJ9!q!+PQdNQJ{IDnn#{9SBe~XGA6n4n-VhBvq^Zb|kh9PVbQ<$^~+4bG*PHpo=(DkYk9n$J4Di8rOnv>JTf2>)1~*D1aazj?G}Xbxg)s3R=2wLVf6SUvU?RDfT|oK=FZG<Z0jkB?LZ`qyG90e`mJ~dR=nYw3=|%rpYEFoT`r~OIR`8nOf~b2NSnq*oG$uEk{WV^1y4^6cnaoTi;f(1-%Sq4n!m3GVvhD7O#8Y`ILQTNzh)(3eD)K+O|k=Ir5Xh=d(bE7@x()NIYzym(;0UG(R1oKT_EA;>a?U^gd*n@r08f%S7QI6YN}0UK;6G30qaSiQ)$ZALc!GmK;VdqB%DJtJmU8q&24`Wq_>sP`9r%*uT^<e3X;(iU%d)<xg&IO3~yNR+el28TOoyxZ%@t?egHX9``}HSLMDW{0G2jU$gfL7Jn<%HYre0jzkD8&6#3;bSELY_w6T+3#Is^lc-94JZ0Qz?akcs1L)>J_~pWU|KA?&tUt0kxv56}5$r(J_a)TOTAI!ROQ@C*)Cy$4WmB3c0(h7q3zENbapVde%y1YrRQ7i!z8{D)(R^18c4Tw!M~}hvcgU=5NFxBnZU2S8R*Pa<2X*p!^wZx#^nPF)eq2*4iI43Iz%H!RL`o3`=&;`&Kr`rF{6<DKMOm1DLeGy9jrDlaN4VjfRpHe7O#C9vi6u*HwB<)lewUk577&*^WsezV`8G6Q*%EFg(hLS+ahNlVqon%SR_U2Zm95#JI4He<!%^!YRW>;xVa;3^8<N8)=e`5rCUw^Zh?C>-eB&sOBjm11+8)EMq%EpQv%#zgeV!8OJ+X?hXOH>fy1RB1qS@U_B9xFyA$%2*2bLn|%JLR734k^(kJ{tE<b+LjhjChc?_tcN9c`A?R6uIa(%Swi<s7PJu24&`Ss-JTl#DNyQ$qeF5Qm-@uogBHSWWWfKNQy#K)$#qA%&UA-rr(|4$eB&Q&}GGyhFcWuQap=8>U6Vi!140v*_Z46{kS<%mi%D=OzQC=9BwdBv^bbs{D~E-a)koj{-~Gn4ngHh@o!k8Zz%2A?UX{3rpD6VWFBL^#P3|Jx*NbjFy=aX8RQg(B{Z0>F0D8(|h{mbM+L=Y%wSd)VSlo$?@E=yBc?0v0>CsW`hy}%ME$6PT-CbHwDaO`6t2J?<sP%B~Ftz38x`E=JOS;f!5JiL66qjpg56hCqyJ{t}|eGhkL~KGRZdD=qhb-+KB(}j>@=Q8UGNUUUlu$uVnpy_)DRr{_JdWq)miYMo}+(2S+;7*0?sUODxC|gBW4<WKsq`H#41bZ66;LEG*MtRrh}jaJW$>6jhIN5!Z>_K$cwAmdiF_<6U5bA62>$+r?!_^tvfamU;G~#8E5L&W%1CW0KVzCR9cj!B|T#POC2RG$3yn0s}K<Re%u-rz?Q2>UZbtF693uG*QR>MA50;IO>621DIFLZ=sNfbiHxl!O-WxQivqEJVx#dmR*3Z)JefL>Ik7lh1{7F82Ll?ncjQ=3-nMu!PcVm#T3Hh?q8UM6BnvKjVzlNH^->TeF_SoP<qATdxi-M!Q?OKJs(8Hh>j#wkpr-}!dXbSmOK#+n0A3<i%8Y*0C)jHsExug!06GGlvJ#$_F}vjUH*06>B0lV;aBn)Yz_o;F5c&id<D*9KA4=ozd^yCN1PwpivWX&HnG0xpY%F3@6z97GX<2YzfV3k>Q&;e0xR_j+i>*s>pAF1=&!j%D?71$`A0|kS;UNO#X$8~42yLTmDxiQXYM_s-a)u*!9eG6rf{NOM=ybh7c&ll(h?<~w=vQ7tOiEM-aVHTqS&Q;hxOj8X%Fub2$4UhvlG(;H%M=Y^?Th6Fh<1Q2jCFn0nJG~nomqYQQt%T;$T>-?B!3bfYrHy*xgmu&;3O>#u<BZ3@!I6Q^%1_>1+X@vjx;=F(wJYo>~AgsMs6$tv_6M>V>6w^5^CXACc>7j6@_J{#)|uhkgj8`NQS1dvI6oSdGC^p>>TB&zQ|mS80k7U-!nWHN_~Em)x}#G675HRG}!ZS-u<1Yfc**znvf%qeBGuce(*{O^-yNT7=M`)+ipqVZ1)OmSf2AR7yplWB8o_Ms;<LwSeuU)!jlp7GDu^7Fv(WC%+=5SK#{aBBUj|5yFvZ?G|;4B87Wsxr9C3bbW;Jeo6~5a>hdJek(Otk1evPW%=3EnRK*UZBS1XkCruAyIjOnu*dblUQ7x+P?#6e+M^u)4aH9oHFWIO70?n@&EVkU>1;w(vJ!magU(XgQl4V}D1o<aq^8<rl<WdFiI*TYVWmjfBUg2Lq$4qlA{tbc$UOO-^Wpqh0ZOx@k|E*3Al$}it&xMNQ8Bk4+6-(S@!>g;H)`52ChszPiNA^Va9xI#s8;F4G~8z&4DKm<_3sVt>43EN1vrxkT>NG#a(kiD4P`FnJwTXLCWAp;<QYhQ`wLRc_8vt*PTOWTIObm11eb2s4>lO&UCz&~L^G$1oDOd&>K<9p3YLxTlqux(IEF9m9M^!}#Z(=}%L6my4KtCUbQCJJau~##>p<{U329YCUbN49<n^U1gfs_8@dUy!>Rnj7q*i>@WHxxSx(gI6ZRj-78O~$49LGHjY2#f$+?xL(;u=jtFbKjfawAadbrj&0B|6kg-)(!D2E1*NWlXcxrzhT&#Q(6DxcI+2*?U+*wgAj<v3{(vR6{tqD<;<wfHaZTasE$?HbPR&O-QR9;QAJu$^EjGaVIM9!U0IhQSG2&xmVcaUZg3;KT1!{lA-EP-5Sp$3*gvnIAWh>=f=*D+m#(E4vFcu)T-kPvEO5rz7H0==o${rFI9h(%h(I_`Sg6!9)omwHq$xR=TqcQnzuRp_~bNuU>;*CmcU!d3#-!BAHRq*C{+c9Gi8-Uij$n^RVQ!7UWaHih>azE-I||N73<fHY|sIEx&W(!AUy1{AU&iGr)A*aDuNgn@3TjS0q=ch5(jz9ax3C`Uz8<u$|;lBI8|WKW8$XwlD?WMGnHC6yBWlT!S+$njJ)~Hl~EP6uQJDG`-Gf*r@J%*q)AX)+YKd8>mzN<M1Gge_M~i+UwE7(sZcXNL7Uz%^wSQ+RCmh#3L!QV1&HLl;4Jwtr+J_NJ&y)n#!9e6b{#+tv3x^Zcn9JR_#A+mvvKLtze|P*De&J6E|m$}*Ht?t+=dCo?C20$c2HZl>0$7PD5LVBP*8nquN(!0h;6ohkI-vgwZcbQe4C|VtA9Bh*X!Q?50tdK#8uWydH}NZmvurM516_vjlzqQsnwuamfeUIung1u=Xz|K814o(dwE?Z5Qo2+u|_fxRzk(|(>qfQR|mlUmGzd*RaaIg%Tm=3f1<kQBC4~-h)}_yI-xy$RYuqXSA=6lE8k9C&N9k`b6eFa)WBAU!}@KZSOu)8F;KrpqJJi}{rkb0>KSM?2zM+zV@Vdbw{AR^<(t`(*W>cNH0WhVk{Ykbwex1(CXzW#*(~b@eBdGmyz$Z#*>E@B{A22LsP%cdnJz4B5$YPE{05Hfs(2E%8Yy?|0jZHuGDiM8r5al42)gg5YBqKzR^X097dDTtK(}p5tjXmw)>8rr>}`kOH*dl?RcHu<w8e7kS~14PokRI>UcmU+t!VJG^fCyFTN8Q~t-2?Hp>s5^f#xhUZ8`?pc7`*geh)TxFyYgYHYb?^D<6@dKYlF9bnO8sVRJr@62>G<z^ocBHCQi1bw3Sp-2RRPNj2DC60Vm5An1LPst-3e03cEaplddzhGYQCaFaXaB37OxdUr%R9PY(!GG;tt#nqwxb`IQH76t{}xZal1;2S~WEx01vqVndq+9KbF#Y>&U3(_ed=A8=SsEqNLmF1qW@5X1kweywgZe4C`uzwl^<$5M>G`ah81P1lP{Z0Rr^SP;)F8PR*m4zqxim9)HQ?O-PqNFz;uue^*O4l;%vkUG-cXE$!QWR=ib~+YWc7qj}vx%jBuZb*P8`Ngg`}VqED>y#MY}#kEVI+%4TYblp1x*imNi@O;?g17p4t;+m)mB4Cs&@DSP+X<(bkPc*)X9Djp*{rWH7B?n6=U$EK49p2*dX%3(s^QX2?PqmbiZ6;dQebXp=dpOYBp;6r94RSeL)C3A-mfTk~-LmPV1L1-LOyGw8UFEkGRSvvEl^i3jS<=PCX88?I$t|0LF^a8MQOoH7Pif`Paxqs9i7lx(4(%+&RC|vcqmUvRZuC4bPyC+-ZE$?2PD%E#uf<RH>z~T2&%7pPtroFMlLhGKG+FYDtVo9}mJ#%GlrzN#iARxZO0VUCf%DvZ-#qDA{j?auZS`bR!7zPY^*?+?3l^b))qFXF{p`C~!0b4Fyl?9uw~ps^DCQ9{xk(#zrQaD04hyhrODkX+8U-Prg7eeK13~`?)6=eE$u(DkHq!=FlLk--N0fPyJcli}Hfg{UR?<X>fQrXnsR4MeEDmJ+Bf)nB!MurP;-X?MHlcN``M;Ir+9r{ttaTlD!jBfZcMPaUlyNs3=23T4~kZNM*S-dlhBBM0*pVzrE|A{?|b}0I@a)-a|)vDErvT2YY@oRDN<m`=B4s10e$e(WXLfa%%^??JYuX{At}ggnBt@jU+$`<~UrS=kV6KzIW)pL<b&R4ftjLzd{6v@p}D)sY(EqkR0TVh5FDXF?05}c*z-!N@7MRDcPm@g4Ej^n=ZQ_AA3Gllapy(dY}|8K$hy;EA2%L`GfFBW+mywy7Rz?&9qrgC@Dy1&GZ7=RX~SmN^+s?`X)$G+HOpc^>#m}_IxRRt3}bB;T$Nltx+symTf^BDkjcbJa|NnsFzx@@9DEiX`I}Jt`&^9=_B5a3tqSsx@BlhSOYvqgSetxXQ@Ig0+K|rGn!116GGQLNl<T*No2(&jXvYcqM9}fcoJ;7KdMQI1L)x6bzv?hB3{4VFBf2Lt|mZlq^f)ecnutsl?E=|<OW^2#15(eaUlWs-8>g}x*h5$s>_STjVz)+u`Zd~Z6sKIt5!ZTFP+mC48`LPOhj`+Yq3k!%oiOvN+v9(_naT^l2O&vZV+T|pl-?+;4u|U_+?<gbUcxJftUWaSZr9D;S1pxyCn>1&eG@^V2oS!k{s|prM>(@av%}t(0@WgCmBtUAP*PF?b<Qmorf1*l^cOl0Oo|U9P)!tdI~MOe0{UnLsj(2bk;6Aj0pRNTVqT3K_1aIO@-!UvhR&yE8O|Qm80*TEYS4Jftjf3^6>9;TppzjznB^*K8E8DOjSVxj*H;0E=~YqXNt+EeS4&;7pqS3bC#>5-}B-u5f){KT!UR~7rnza$OHi^J2YXNx=uY5du~MH9J<g4vZv5LOw1Q-gYE!`K)e#xYEQ531|1oLipjF=ru0CJ<Ef#Ah8+Xc{S!81ZZE6nYPeZLk9Lb%^;*B!q7G1at$t=D@m8d63LwUIx&0E6|J}afM@K7=Z_xJ%3cp3S#kt?z7Cy?d&U(q&3d+^U)3L7a0&;%J0TF5~Fi%|fR4Js0P$D()nbuxS)%iEWU4i)|j&eW~EVha*x&bM{!(eVk#CQ?)R#Mj%tw0m+7*tRwr~+WJnfu+y^ZxMYomM#+(l^<Dti2`lbY<-MmIkwEqYLlH_`Nh7wt;o_+!l1957ra1qiGc_^O0qfZWy+vI?y5|l4`i=drapTDJc3|q2T{{jR~_y&2AHV_C`V$Z`dvKut989clk#}ZSOqlLgO|{ZLgYxJ+PY&*L?MYUUYQio!d1C)eMs-`ZHv#e0$QiNnG#;NA+i7VI<+Y)`?5<*s$JczAs{N_;Gn|WG5Q^;dQ-DAQ6&~1W%!O&}FjqTcUcIx}1e~tGhDTlmRYI;srCWj`G-<yS5H;FaL&CDkga^zcb;uUn7Q>(TFLbTq`@LwT-5uFQNGyNKy{PXg{rxSV}C$qSRDZ=F$f6i!%wWE^I6zmGFCG@KtrOMn{tsnTpqpqU!_F5jkJd@|`f-Dq9{MWZo1Hr#P9x5+-_~8yW<cCfM_|3(Gc%*>cRiyZL`ET)~_JEqQ(=x|c#Va_^cjK)t!>by_Ur#L*^R?GU9|qR|N;qYLTgS6<uu1Rcxsu>%PMfb+>MogIff_5K$0CQKvzDZCV9P^51A5nzq!d9d)#)-f>(p?yu^i81;v0Y~Fb0f&Q*Q%PkJOM!~Dr+u|{th#jCS3*agH5Ltrv+{T`XPlHOmY7Gsz>||KqD?GA1gM@tiEwOe7!Z8u<B~(%;|~av;~dl{A8OgFYfC3?r4$C6?dUR$kgrX_l`uq3dTgd%ChMi*0Se9);`CPUhKSG=R05NA+KiH;<5%KfvG3|e7Lmata;!@_&`v00ZYMeYqgyCY$8nRQu1X3RKDD*NVq~k`0B>h(Y3{gi!bpw{y>hfQfhEG@vmhEYPbNhG0#iEGMb%t#id!=nZ*Rn0%a?~5g|ROaDvB5N7*nD&Wc#Y3@8PZIlQp(3HZ3Nmyzsh2ao_I0BUl8>P~slamBax%;wB2N>%(Pf!M<5|p-BwmXT(j&Q!M&|Vytkv@G!)#eUgbU%jU!LQzmiEEuY*Zam`pKa|)*<PU5aGC&&z<(N~;%CM!=+-#m;usyZi`iU|zmK7>cZA$+90FjBgp+DRLS6s(k}8dKSW6R$FmkI(mdsD{?fi#BgL?TE2FJNXdG8-4PP2^JcFdNg6*w>`;cNssD?IRFppOdfTFC;<F;rFfJGM9PHq%55awXM-i3qYd{hcMOLhx)Ue^-syiM*oo*0i)bq)rZV76w|cwG>=!yHP&CP-p<!Qa6Z%LXd?m=D{?&!le(4oHJ8|6PAT{PR<DWdz0vHe5DN2zG<)rg$)%2Rph)z8N(PV$T@L}tm{w=3Rg_`DlT|74ujU7o^nFff(&zn!-9aFtyZ0JDdl(u)ddt3Z@R?;^NrNTQw`?;0?fr>;#vF%wZ{k0M7b*_zkC4X;X{Ui#!*|8RBT0Vf8^0nk5c=F&G+<7bu!9W6`H7!!ftJrRuSdw8_qn#-RQja`$n*A*z{;7=tq)(0Nu+O8UqhBb<U1ce7Q5_CCNp{ZhEq6>cB0NVK3GQoQ`*Ko@|CdivpJ%(kN9JM^9zzp>YeTJ0oAdvNRX)3^z;pOLk~dg;BrKi5y+6d#U=HYa@h^>BX-dB3@jyx`>ygYwDs3Z6#4erJnJ;7BefRKuo@BEmy&!T)%5t?O{|_vvD6F!7Xom7(P;mQi-03``0=WH+anV(DR$<(2&Z=YzTLo?KALUToCYCPc+(9`D&%Axg&|ersz0<LFe7}`q{l0s?o?=Wmb8;pJniuag{OU@>0vAf8vi;pRSvX)ab0Y;S&wFft!kOH)+x0SG1`Q0rG~5wwkZ6B(57rhd4oNnZ3}M{?3!HQ4pwr${umhdem1Ec=^gVC;jS9Lk%*@!|XaCVPVolJaZ@{d4^7Lf`j)-#mWBuk`mA;oj?k|WMUZ8~yY+pPB{$(5*=TL^Pkm!}EA+KIaBox!)<V`q9h>$YJ-ie@#9kUf%qzbA+|KJuYAeVJ|pdCBuMH=Hu@y)S?;W_uiId}a4dLad_-llNn;H53TE4>6@>=f=FsTjir0^#Ufl_pe!Hb_GAGcc%1K|8<`#4>LiZ|@d5N_CsbrxhT_M{<@Z0q5Cw14*m0^|7=u5fQ?L0^CadRcm6CZ;}c!R7Chp-pY*ru|O80(r!=DAYUKtI<q+*7~B*@BBRa+IG_^DYX(D0_(V)}860=7krof+TPnH6T`5>nQViqVXjbride0rq2j(NNvKA^@GJ#`Me1~f^0~)+H*@i-HFAtuN#kqgqK&-&^fCkdldMM$6D9wTXHWfvm9m1y*K{ll&VXe&}V{8jn%WTzhko@chmefol091k4U#yLIK8x3>5tJpmGn#((k2S80l*NnO#QN&oa42=XM66rWtPmrr1XnUuAZ0h=k!M5b)GkE))#w_5xPlF|?nMC$4QLXT*>N!)<8;e^7mn-u{cpGJNs~aQxkL9iS}|_^h6!PaV`J8`A7(srH+MQ-0|Z~wpq|E&$Bvd%-)GUwKeTURJ^3Kb2?i5SS#V(+XwiN$UDb#;=z!Yl7sj#0;;D-O;l6zqbHXKrsTk#IoV9R0vpD;Gk|?UQUEfFN#I0&A^%$-~w5yjswX4~?Vxet@@}}LPnJa|>c3~kF+F)UrmD3WNZE{oFKna>$K#Y>U)@pO<nTp3ikJSI3Rsv){Tm>I*ybNHG{NpDb56Bc^wb+zDMXeQ2Df7(Az$CmhaFndD7G`O3$nDC)$zy-Ujt4r#NR1$C@o!=cF=#C1X4KMAOJX&elolHPAYyLaE7eS#UI!1;NG!ZJ^UBc2y0A2ss#}VcR4i*>#mrq!@lYMIOPpmg=O8AgTy>@fepZ;?VchoS=l=`RJ|6x>dV!oi<wG~{PaGpztZC?eLApANMF2+tuh?yPX1Jf+L-1L$i4<&G5BC_Q!ENUu=aAHWphyVKUi$z6_i==d<O>&CP=VruGP2a;F&ltB_ux5b#E@5X#MqESy>Ka{yrpq9;$5HPaRgXHvS?%OIIp-T69`jGTLT)5VBM;nz~?fI(=KNs3Ixs~9VA(^k1#NcE6WZ?>m+=?9jAl+AY-`=7Ab`$(f9@A?Q!Zrb+Wr$62E5huoS1Vn2%znQqk~zC@P2Q8n`94CG?jxWyX>$L!Fa_hp2d3JkefGtrGd;4PprGK0*EJI+J#PpM1_M&y0LB&^DPCYk*pm0Ov6{N!ORRg}bP-E6Xeg0p0^J4+%BJmgt@p5Gzh(_y)}LtjvIbfE|KbdQxj<iUCJ>$~Y&HT&1`>EWO;lp%F0>DOY4;!(NXd1j2#<AEYoUML0S3iAfX~3)`B6u>k8+v3p0n7mF;LM~RDD`mSxzU;x${G)p~0)@k(>wP$0h69gIMw&4K8+WRhL;zH*d6!gB_c?V&35a(W%u(MFTB&rhRNf_stoa@RSf>`m?7i}-Vk&ql%xILhnEAO)AY10TZ9qw?>c?mlCAC|DlI13J2bb5c)yde0lC06|t+R~t4az%T;snR}SE$yH-l|~9TDAf$S!gnnLQFi}}E;j(ZBWUW3s*&CUfzLyKY-_CQnd#ZS!-zfVkwy|@-W(ELg(~!Bs@RH9ve&F+<9Gfa_u2r^sn@hDQp)MGH!-j+CHdfb7Yq8xGVql#a0r)TXYbKIothhzBoK7|e!Hpk4^n3$(MP|v!a8<v|B@(K`pKkrU6^6HAxp_eLjl&Qa`UfDI6ra#Gx~<Y;awGeO(J;S-M>Uw5~z98Xb>`}K(JL`Qkl-K5yt~t2Rs>TzC_+m7OXKOxm%yxcU~TFRTQ7jX)xS<<?rQbx3=T+id<p_`R$(8_*<;A#O_m#1<#J5jg!x^EUx>R*4cn;Q|43-j0#E5$Pc4hN?xMUH3I^;i;#i@mTLd!9q7-2;Z(7(%+cgHqRDW<qGYJaV~)Q3@~~05LhB>sA|0E$cn7DGiH>uf<J-dWF>=KQtU6{&XHvbi21#d4GeEN(&Zf?7h-^&as*Uj9Wm%imOfriE0E`VmzZ=gu#C7u%A7(x4m<BC4o4L0IaQSQRn(22p=`Ul`Jqsj}#H`Y)HQHq+-zpyahr<oi@Rv9oqs_9kO0q<_cEwWfIBU44Fe>ft1Y$(~V`-@C<3lqjcf8@%Mfi4i)v|YnHRDjU=&CAj)#4@;4m2qdtroUcHZy|bkRn&okIT_>A8i!91=<N2dI;y-AIwoDH2aL3jtNjD?OlE0Bc)?~JgxO|2=*NUuJa_gl1$@52rCO9Ay~GJYF!sW%oSG(ww;icAWv;d1iGEUoOU4<BzyuYCM_^PFpDT1z`#H|oWf)zFvLN}vaP6U(G$~kYRg{>g6`@MilD+MN}MB42qDkxPcKtSDWw$o<xYExt=<R*79dap^#b|=00Yc8Sz~3|?Ukv2Ub1}6XGY!Tt@VDYYp1s3qV~47{hFTrnuv(`xS!dnozJ+Pl{Ib0@Bx8_4iZVS`K!$wQF1Cmd3_g|dp1Ur5C}mMQ6!<U)CP^)Tslg@{m(dm8QJ<K0s;oaW8;8k<D!`ekVI{2m9^kD{V0;0@?gOM2-AjAS<9C5EEPhzu#pQb-5|2?t1+tZp)sI=1d9s`i&T*?tHOmua;#i17iQL2<31`}D4i&M#=4@yiWZ0}R4U6`eR{p482bc{bw&~j0hCC9O@siaB9h^=)??3bLIo7?TCfjIDp*8eA^8r9Ha67eG(jpLKok~Hltys?Q7mHX15+9rlC>gCB6bX9urNyWl?I|}wnTMqBpoh#T&dJLPhOxrl1B=~8h`;J1~$7Uw|SL;9&sX(BI5{wr~`>EP)05~<vb-~8;b+Uu+?wok&|f1i`BEUs<=v;*w%)fE*3tuGF_MUHdlvyxa>oOA6OYKXRe)&$u>VqfbpBh^P#CsAMFoZ&9vW>bG63m>8uSE=5OwCZ^crnWVc`2Y8B=L#K+q7{1#t+DW%DuyZPcwmD4{r>Q2&S7ox5uI}sx?Cx{?}W|HNB1Ic0%!Ksd(LfG2j>i6n!+S9s=9hJLO@yT&buEY6VT)dA7)s7Cz!`vptbhd3Z&C7d6Uy6tlJGQUHg}Ey=59=o`^~aw)Tzb&#P3&sQL}ujSH9OblYS|`B9w%QeedtQpD$R#EpQYv+3dS|Zt;RtGKxrtHeOz0yB(6(;*2qxZvw2va%7vb~VML|==dMWT>(ee{*s|_6RrX)P6Q<!LP5L25nx!l4EmMe%QvILDxwe<D-{SfvNo}&UZ%eD|a<|N;fea07PV*IPIGJ#ZxYcuQ%-id5ca4*x5%Fr>RmV(km8R&-$cxt(d*)MB+||C5{qz&!_g;vcnb%U;;$5E3t#_Ko%TW;*7YGj~CVFjG!d-38ZzU>f=doqgzT6v(sSu~{j@=^1b$wV<?>zcUn^G{QSfO!}<->YgVl%$8FLb+ac~nga``*K0js}W0Jbaf~uOrKI`^H%Ne3rP~w%(+vjf&~)RU>uxHtU9tM#3wTb7A`vf#~ya3W=PCNk$aWNQh=`h9993EZVH~KnF>Lfl;BZBZ4Y25bEf7q7Dj*&d7}DHk%8HVPvwI$$lwZ7_sGzgb9<VTn|(M5uu0-j7^w=6BUEwE}}UubE+eI^uU4C;3i;{GE{V!;}rBQL0<E;Co{t_lmY>j_jcG2Wsty#Hq0&2aVMRYHAThjxWn&HZG*l7nNM{uWGPYI?1>q@i;D{hi72QJ&PE4>ghUi39U{=#uWPdZ{*u^qen<#AsBJYrgsq2zvYOFyxD5kso27-mJXWkxj905);?ph>IWzb8>`JwKY&Qd)p9fXBc2QQfFZ-Tf{rXzDkfGwjT`iZ0!<iG$>%*(rB?g9G_;64@)#+&NvOd0!D*W0z-W=p$K{+G`N^XUPOr;zyIUI7h4Gj$qjg{;Nq`bVIUDr_!eYt9`cL&7t4J}l-4H^$^;A10-EJ#Q)761te9}a||D8(`1!C|aYYUcv^05UQyy7MefY)0_O$PgLbI1k+212K_YD6;`kPy|vO4~kHjh}xh$5C=<$qhcQl5y?hGeMAul4iF*;E@On_lmQYLl93Q9gd>}qf`kUqg^v#1h`~JApjiksm~1vGog>9S1dRL4WT4P!L?e+052x6+XX?Wek!gcIP!0qLO{Dpd>CKZ}bRYtOhJ$tVVJXVS!AL7QV?O8O`u{#IYU4~~x&Q21BhzHh-xT#flQB$h=$vf78#b;!GJj*feBYR?-};~FrfQ<@|2tdnY>3%h|5<8F?pI{YzOinN|DBBaQaN3Bx!dojYh&w;x#ns*!`yDo{CGK4{}a9G|2O_rZ*TP1Wxb8<uQ#sdXDcT2#+tb^+jDAWLq$~7UvFKe`}&xjiTRt|n~c2`JCdXrsI;ZM5d*rCN_kO<+b-T*d>R0y%yNR_(QG3wtgt&Dr`T67ohT3zuea1YeXFqLFD$90o5WK^nl7ySTQ*GdiZiKADpmR-bxW<Hi*bhG_B*xqE=iMz{!(c5;dm(5m~wyW`{L8A*EE--dGqDHU*-AC`Ec|)KBTR)A@r&L+u6>~ahYR_j8JR3*;Z!%!Y9OmG+cM8y`@dA93~JSG8(0M3@t(&(PFf5icCdwM}2dswMLfP@^<rg=gj>El?w~ZMMA~GfrSL=a)}@zLWGNiip7Ko5gI^fP>}!w0wxpbLcyXzC4yAIg9p<^ghc}h2S}I{aA7f#EGSGWP_UQ~L8?%Z8bFAEz@=g#StgtX7hFVKM0oIEGN3YXa9Iy3lK>*5iG_rTG`UQ;XrQ<#+jy<}`sV-Hy_ebBUAfljV6DBn9dl#ax3zL}G>Ctw{)_jG{L9`up;)(ah8FQjXu_Tyeb^`;VvfkCiSGWYp{KGosaY}`!i-w9nc?$_>zu0VPbFtaNObHgjqyUxal<BG{jPVPKAAUX*NK=;gEk|PwY=_6Kj2K1S`DjPo@Z;iYnb%=yFrNS@g*(m_pI!5HZrFp;%1188_3=>7n$>I<YM}7C7&)+TbvqyRr_onJ<M4rN+b$8b?f{gKiRtAutuax!4S|m%kY`pHFV87e<kXMWgjE%`YENntC{`k^?|Nw<DYOmSgC|E+Q8VL7mUTC5>YKuXt_zo+Pb!no3BGwUB0fRE_Tg78Kds4DP5*qbX^%9dl?&yk#-L%L}U+9F~l{7LF2+^n7vznq6K5g3jbOZUqv{WIMBdL6kFW1p1KviA6Gk`Y&=8&Iv&hZi4I}wP}}y_qjg^H9tgt+Ax*CEY)p~0#eJzVZ6zP%%e0oYU~^-tV|z_;obYfi;#(oInPct+Md_HwK<aEdT-QdSv(N2|^1ApGB?=q2U)spn&JF!CEow}x(v|e^$UTJ~9@{Q016_1c)0Z_*zaJSmKr)g7ssNEWkqHkUb(o-*moh7b1!u{;<uCtw<Ya#~P|{A#ht9Ws?e}lTbE<ZA@4;czPEO5fG1I6$HS@jWRIH87F(ME%J|Yx{b}{U3o7xsV4qGQKbq~tnJ$y~Q;gqSGWw&C>)GT{hpWG7jGH!D=rD9S&SIb>(*;7|_xoxlJJDCo)s4k~YUbh2k43F_wy+)^AE;6@fuQaCP^3R#!uSImmkm_(88`Z;EZ2360`_S=$y}g&O|F%lk_dOhB$NhF)#!Om^v+FNIuUPgnH~arIt);zb9yN;5w{dcFOupstrg$Bmp3Z*yZujdH5A@v3R7=6IzAzKR<E=t&89~rgYL6=w5hvQ^W8Pu7MPKD!T<2uwb=@aFSdzJizdZ!1@o{Njh;J{ub=h(*Z0eD^nTtFc_1ICDh6gtvS{jyybR-^(9+*H-0}V)^xBcs5sGQp+{YADcHaB0Sd~p{kqRb@Ha6o8Kc=2>W84FHhNRbnY9pb~7$JpO2gV?GX{rt<Sc&heM)x$Q}GiIpY=TAohBjRF$z~sSXf&rI_WkSSxbCj`*7$GQXZ`*1d`P|G+46aIgNla>|V=C)+O1b;M<uSh(Z9UKD6Bi>gfRGe2GoC{CYFZ!=-bWl#pofDJrOJuSvFMVc<B%X?U<L*N5F!ajwFjf<(v?>E?q_NDG0onc^-q{eWhFMf)co=(VZ({FV)WA4lIP?Sw`S5xf7uIjlfYoE6kGv<Wj+Z|OeFrzzjdT28`W~MNc!0DB7NnU<?VfYlsDDu<F|2oA@5pzX9HzNQk-rt#$0+#GxK<lnR5lltICN25xW{{I-#=Rgo>==?rZhgS~ljMTXAn>yOZ?O)z8$m`@F0vb{)>@C0mLOC#J93Xld=-&`sGhRCi*|-JFzpR`#+Lje1@&P90~JqO7A%K1!h|mD?G(a#fn*sDu@&x|kIZC<p-4KmZsRl*!~Fc{mtnd7K7+<Y7uy%Z?<pNGT0AB+oG8z!-vo0RaF300>|PMPJ?~@@f3MDkh$w|AF_1jx&Sg0*^~}`)?+p>>`Dfq>vNPdahEG>`_eW#YI9N`q;?Om0s(Q$?`e;abTWG`iY^}tNpo>gk73d3G#AKsW~%}HK#D}n)FMJhv-AvV9wCcy)NWv-5;Pe;MUXqK!xNGH8$!1F1$Y2uH<+HLa3D+1Jtp<DH*NK7}nfvVia2IfI<-GCg8k~ch<*^1BF?xko(CpTPlKSYjJ`zR-@5I4cl56in4z*=_ll*$c1m};Ahrj(GL#@lLMR}@}c^quVk$V%V_S{A(T$53-7Ky#Z*G6FfpEnVq~wx{k#FdqJ-RB(hvV<2O)*S5l&_0{AFLe&c#z64%)6;aCGQy$wYQTr)5%4@UIzQAc0j6awF8!nlia2S1_ehmU%hh02Yu#bzP|Ilj=v<35_+=KWNGyto1hGBkTcp$rlCbKqyrVrFaXBE``H<n|A>1NO$8#MXyH~t)S(jy%ity1r_$U&^yC%-@I84cwfTW+LZH(%BJ@kM{Nj52C`=%*K!YScCu1?VtWNql<)p)h(?U5j>LRIE*JYV0#=2_+FzS}v8)eLKfTWNSjXD6CxkO$_o=f^sNnEnm&#5#afVwZ+61ieO*mPc$XH;d!*;EIkIbgaz+Hu@ADbVDe&PQKvVNj=pQgy*MTI9OB<ZS}*f$Vjw78Rd*a+>yqFT2s&*Q?$D6MeaQQ=PX?i){bS(mW#LT~l__ij2QL?GOWWi${tPO!-mVM`5a{wv8&_2XGWFenD(lYB+?r7i%8hXt(v2yDZq=;u$4zae_N9I;Z=I&d35^8-Yf3*}!*p+q8qn2`p$+Up(nht?95s3k-CE;2tFheKhXo<Fdb>u1C(QYe)(NI8=Z(<?a~#y9*>74RHz`^a6`g{sUJ{rRG|Y0HqDbC@ssi*YMaDSo1kpdk%$#hn;&CnHg1jsOC?vy>xJwJImtvu5bL()Y1&UoFMiNV~Y4g+L50F8iIgX;nbbR*sx7hO|+|)49-G!;Kw&Y+6F`eGL-e(l}!M?K**|n<dbFe(A9a*GKN6khm!&kZsauq$YrbR~<x;rGD0MD|u#X@`=<yv8D<e7;8qrj8lopRGb2sSbzj?woMY1BFTX{={ij)KVYb^bAhN<Zg63S;=TuUB-GMB217m#8D87#esl^TYNkwB(2uN#X}f!xPz0zQa@EDLi;V79wNZHDOhpfHQ>oYCYxG%ao>?M+@L!{R7XMQU+izjV{_qQCh`jb5p?g(uCr%K3X|lZq+{XeEb$xl04Lj?N86(9>iiZ!Aq~?~q-9xfvAMgGrU9%hohehd$j_I)9WE<n5klC0>N;QhKM8SxC+G2b{R%ADBm^;-R3^XqQw3c4*^VSebwy~a*Y!XyH<16sslYS`(UaEH^QsoPBa+H!Pm#=F-V1>=UI%VM7@}R>HKzEQ^T@HhClM9mII@%eE+(rsg4cS&Bw+9CZNsK@$7cj<;7aFF2AnrseP~zNW5Qu;7Pj3fUM&_*FDOD2Zc9gZ$K_E#$sNIF5nM(ZJ`ZCfZ2kv#;Br+=!5#OS|2Gf+!=fe+<9Li$c6xx-MNb`OC_NYz!a+x%(&9=_HZ@zI4AD(?Ooh6es6W%C8QnaEqi>6CkrVp{OFgk{*2K}o_1#l0@-#*Z3vE9fo-tuwuWRCIkEPL$-8ND~W6~^t5v>d6qcv)H~DycC{Q*!$K)fiPA7%F_BH=sJFNcUDbSMyQl3o`&Hc?nJ15j>I$@P#Qz@B(1C6i-y&+!~|8N9^)a{LMRAUk;U~@>^CABcpko8b&FzuYyK#dDuVLLn4D+MvdxErFy+-*~s%W6>WT<sFK|rBjqg*67{=3C8DO5XDpwWuAXrR9x2wQd+@7{V&DU!u^6X4^)8((SX5|xy7*^$Q6CO$NZHgRhvd^5$(*OT_hBe_?zYNx&rL~<<bqw)<}9>&wT|8S$iiz>eT~?@3{S>~5*|VhcAsl6C31m%TixgP;brlcmU)OLak0$l`OFzp3x^;~ZoO3VOS&_am=P1OmcbzA=wm^yh>a?f(mEWf#l`scxLUQ%4xsGz$y1pmd%OV!4dFIehW0b5TqD`Z5>f|*-rg<az4ugZ=NKQcD&j?++?8cd2Q?*iFS>%L-wc(r9|iG@sn}IJygJLxrGF&Arxrb6`@!RvgR=Rf;>iK+;WrpMg6KV=ze?wQ4#}286Cz_VgcvuS6Kj{2iHo9|k*hMzmaDU&KJ_Sd?9Xn16s?GdE)nc}v+w|<MA}p3Eo(mfEObw_3dqI~&Y#Aw0e9LNR21xjnEt<3%JcK8Ld+}y$CB*>ttP5{$=xrx1q*FuvlQz6-VE3wym)7I@rC)iRr3X{B{(fcG}YmY0>Xb?cx{oDE$I!D?j2D_-Yxykz0(JiTeS$qr9&P3gPV@zxlpkpgZU$=Q=I~+f$S*=Nb8_8@=;lpxa55F2vD?nvZC`&1z2c>F{>%4)&0+!JBUix)Qfj@Ya<96OwV|WCg)O}e*@5why)0~x4$@>Fdj^1*xK}+Hg*X3#2VsISQxV|{cxAIQ4|I&?^PaNl}XnPJj^c8g7=`1Rgoql)y8d}SXAx&1cmA8+?W+KDf|Kh;%ZsZ+xdhlbZCNvj#+y{20a&5G{%yldvNVy5RU#E4eeVTm450xmOV?~Te<-M+6!mJKv@(tmp;?OQb4$4gx8ltg4)Z3xoq^W-YyLZ%wN>?>9XE_v~!M7xTd6X`=$cf1aKM(6=+(t>7y@=3G#Mk<+$R2O=aj09JToq9{H*4crFogH%%5o8GTHtjl`!4(LW(rL$a8p9cdqrR4rm{+Pwn5^rW_8>m6%IRljQ($RJXKs5vP>@-5?oxo${pFKl)oeK@-?*fGT;eq8_nNG+(Gl+U$o<*fw7uHm*{sEBaO<vV&7%;kk5$)alp7lcZlCInKmS22TPAwmAFBote_yRKnfyYtzp5LuGIm<~P;s?r4{FXt)o5fV>gVfMbjX3rB4Ji6aq95H;6_a{Diq8T<^49b$Q)UA3{s0NDisyzHJa&moN#~27IKnGY>&MK7tn=RE!A~kF*U2LhLwq2CtW(*7NEV=9*rgG7gL<gD6KK@idxTE9E$7#gF#`}o=TEBcUnI2f>DWN)=U0c(-j|$!xcMU%vyh!9)^#CA<g3_kgah~L2Noz>XSXLxHhp0S9EcRA7uFtoyiwOHE7hA+Q-}cN%6(97Z&&#FFk(fCM)F->{;TXfS33#tLx@eC{;kbcrd`uJG1NGE9nI`7V7D?`dJ*`;F*ET>s2h%gR{D>>19dIMLd321!c;ozb3$_Z^%S>#iwc5e|Nal0TUoOzab0@=Ox8}PdZE^`zAyb~Oa$@_wqN`>jI@M1VrgwR&knT7Y0Lq(ws)ANir_j=zZRJCMlEL!LiNRfZVg$k$$#{N%+b}k*3O@P?p`YI^R~J$qj8qj=0XIO~wb`d-M))z%0PBxVBT%!@%JslsDMVM@51;Fd#y7>Ox12L>dVabbKc&wvH)W2zM2XpNrHx;hVqF4qd=nu8%uHtA8ej{%v16Op^z8gr4pv9WLaX@$PQ5RiW$hRWwP_`U2q^bb%=SPS|6m#-LciAlMgogvhpyxMHQ?Vmm@WmvHhtO!=B+U3rE>OvrEuPSP@#*5T(Z7J-yJMr`3o_K;~3`TdEjaaKF4>HhF8lvS!NB`ytoZP2nyI-$4l7AMQKjvFg}e6!8-<GGG_5|3|ztJBo)E$CpE(y@o>-H$27qDLcSSWInm>m^LWOG_v!=^3OX79QJSkTCW0=rJ8h5vFpJ55pippo>vq4Bm}>X{`E%Kqe)SU>&%mt6wd%K*i$V~ws8l35U8i#A5^VcHF7!pcGvIo=QH+`Yt72l-KKeqn(Nzn)zc>8Ktt*Kt1&v(o*n(vvV<4)$EBo<sweW#atbA?XGGZqDH*azGGw&eU1PDHfT+k=l42m*NJ^Dvd>OH(k*N$SUjnLHC6w!UVnYYe4PFAk#%=mF%6^EbV%=5mmF32c%gL_}R>x>kK|B$lX!`Z9dS>jUV=>rfjP@(@{@H!nwaXzzxD;;848)T|Rm}Aj<UUIA@V2C`~`8_%0@hFa)zcb%P{BJeaRA6Z5>JYV0E;_Oe{%Z(d#7f6W18chbZpLF<By-BRlXpPnogm=!exttt4+&-^!W^0~p6Y@_M3sdHoX3}9svF60fg)NphVl{YE(o&ic|mB2>Cae5vACj?bjXb1#Vm8wM79jn0Hr4f2ZJb-AA^fGUxaLL0<J5jG{4VQoRYjmE|sWR^M<T*IY)|8h;a!~@-~E!hx7r7X{*GX)bg<1=N;SC2iM1}o*D{#YK-BcVmIy(3V*q@kMN))d3Zn}U|119<*YNMjv?fnPPKsQF#N~^qk{+Hs$#TP)%UD$c!Mb-T$;L_!BG+GxWIH<Fol~pM@=gBpGFbIlyLt!E@YtPhWgHBX`U>!sUBRynMs#+Lxp}-&h#1bbrD*Awy600Ah8;U>X)X#heLH|a+6vcEQih86#>Lq(Ze$aoGib)fC?ZN8@-Xk$t{=>M~$?eQ`iLh;%Is-_c$owBzMILU2K3swMqRkHOFe^I>eH^92@Gee^j7bVyq>v`BH4#u%O1NVZIB~fO3tR09ZyHO2ZqAG$RyFL!dP5#?qT|dqLU2x(^_fuGtUtZ{va)+Y@DMx>;0brAc13U<YV{XxXbaJ+?{K<y)vW;$RTU9wOh0Irsd|8Z^)hU!L_WG{k^mUZXX>b}qg~hke46zz^?k<}L=d8+XmQC=|TzF2ohKmE%nHAKEY&c|=NQ*M2|PIiO<%C(YlOHnWQRWOFV7HmIxI3I8Jy5;<>pbtwmyfyp+4WB{#*4&3d)O-o(e=-pJ#Ynbdez5m(EW^4q!5ePw*@wzfpvDgt@FG+);z2d`eitFc4#Q#%3yA#4LGilngTTm+Q*NB_-!z+FVtIr{en*K<`2cu$z58~4(r9;$S6z=Zs0E|!6l*PJp8;{uiq5&KF$k-t2@TGK)JdQQLd9yJ;{Mm|k5r;zeDn1$A!xdqD%nh}Z3+qSHjk*MVdD4kGCEiuB>WbTHEFdiQIl(fs{c!*Uk?>BOYWQ$`Y}lsKQv)`_E;T#Y!KSZQYTkWkXd&}|TyxznIV{Z~M&Nl}GLAZg{16opv7Xw%I8nf}sW#*TtHr$F?efV6l^$7OL2fRwA_Hvr#k#f*%!zF4K1k6agFHlS%Koc<<-u^T{ltB)^x6n2H%?KEjRf-M?-ui!s*BERgYbNJ>%^En{s(Wo=4p5aXvO%ldWE~)n-NgJq;YG<IG0Y2mHj11M%fiJ5Y~rG&atF?#Y^<6b>^yHBzgg}`SFIY0Rf!YG9Y!PaLC%-_nwii0@5B2t3^d9e=GnKC-rfFFuCDyz%i*lmVoag3CfJ?3v-J((HJCBZC+dhb+UdXX~~1ifMk$nCD&oyh3^Yx+>Z6urSBH&7URGy{rliL&LG~+CiZ`5EKg*LudRsAS|IvM>&GWCR(_CJ&(H-Bg3$3|n*OpcOA#rgQw?wUlDD6W_Ec&RLeE=?N=PnrG9kfkeJ8(ZXvCG7z^J!!F*c~Zh%G(osZ3b(52<}fGEfTf+!+M)!6|7S?A#o8Z;8!-?3Ua*XorDMa1K;_!NrXrYI>`TIlFq`sV$4!W0dD3#A0KByj_m_$>+x@dIygCE^R!+YBJI>Vn3McWNr><h8|cze_rEmJ?4?CB1W%5ps>u~<MTJ5W_m`ro&xo>BYjZLr42mb`B4--x|$@}+vwi<XznwNUhh;Bye5t#MJ_x8)EtOA4hI#=f=BfIiFn%BB)_Y;H}wKTRH%;UYomV5K?be(Irnj2DNI1PNT06G5JYqfFDK3XwE}KkX#cj|-xeJD^b2}Ic|qZ5M`j~fyIli)oMMMSJBdjXACV;+<z4xYBdT}wo9WzPl+yF`K#3prGu=8-6pZDPL^uHi9faf*TiFa4#cW9vf{8p^YKGj>PPbEmV(S<8<`1yIx)1URYH0pFT)$leQj%V7j2s}G4DK3Sic$pg^w2b_fF#953!~cu>~C6`3kpP7w_6i^vS}CO!x>gtPR@#&>jZ36a_SunQI`Z<^<UDej)%>IYeQZ;YY4a@&=`m*dW`DOu{6MyPZnvp$5@~HqG!@m=g%Gs=@@%J0oItb2AjAmY}lLz39e|fLIQ`f6tynpXN%jrG(f<_l4?cF)iDu25F2Ma0^J^r#GU?E1t)e=B#g5Yw|ys(XMex*Z>vOr`wA?4qc`J8MNY5Y%JsWK<Y2}=&XoX4$*#OTlZsfXbpRf-m`c5CDY#WLk$PiW<{b3ckma)9t!`40K2C&%B84~@<5C{Kj|%?hg5QxW!Qu2KF*WHSv=lo_xwTj&y8+x%JvZW(4tUM3ThmD1hVT^nWm6^=gZfFeK#KS>J>D}4<S)>f_o9!p<1!r0)6rxrrPC)ymoZL}FpYOJN)Xq2gbmJ>6S@<uRb4VQ84X1TfEB<4bnK1&sX2jL$<&Czgttgp4+CLVWg{j1hz{^|PkGvMn~(+FR6Ov<Mgf5}*y8=CaX5^tx}i_ll|0LLr{rQDf;hZe@NeBlGRmSlloE%Hf-|7p^(m{@1z?#WFHUgOZi5dV&E0_X+X-g8`8FlNaL<;b2H`wqP^u8^cd3g;B9138nNUX-PKV{XOF|YE{20QhK)p-GH9AQ-Bc8(9YWk<~<hStgO?jr80_><^`j#DOr3^Jkji9<xRd9iTsCDF|s*!)em8oCMYoJwS-GKC+a?5s2tY7TTa_;0&XR@Ns;4_ETGT2k|G7aboZIfDU<0!`PSYX1uD)$lwT^hMU+1l#fv^G08#Skh_YhuJ}m>I3ovzjtjBqDnCEKa{Q7OwbK&6qQWp^ZlPF#!BnO#7p--6n@*g{&^+rhUnlwNfs=zqhKjCQ}oht14hm)CvHs`kO44gq&CO;tZrucREthU&`Lku~>xm-?8M8xD25_0Mq^l$nytyf(|ol^O}ADxm8e-%c$<=1;Bt}HZY}@5xa@=7Oi<QG|=v^)JUk}taW@2yVEPG`KNF4!oAM2;FI>#L~3{pRf60u=UUPQzXS+5+}>ARM4l%xZVNVWpmE7#Bj5RS00=$cS04;om*Gdb(g=VbRfUR;@Al^0emO{5>o}B^1~7l~IHRXTx@Ei5R~4|Wk0i8(j$ytun3M~jX^B04b+@EK@SIlIn%v`J1Tnf~96&qB<R@c#PoFr*rC<Y3jS`k_HUibwG#r-;2c9=Yz_GRunUfW^ljbj^(PTN8zs|F3`#@jGsUrT~*I&?Ubm3fvf_kr;Z6tyX%nE1nna3vP<*mE5)0&P_0(lw*00ITYCy&RC<-&v-^P)`^&shbQMZu;O4R;&;%<816uceX^m|6e5XiBYU`Ac}qb1mSi>}Nw<6UwAy`rRO`V^z(Y$awkF>mfwbcYof1unSBW!Cb}ZJr-#Oq}{25USRn-*mDTTCP6`Hw53>Dvu4=mxq^*Mh&;=oU2?Ly@Cmm%<ssPU1KP4^$r;I1mHqZg`oPIqe3BCzjm4-OTo)UHD8W|GW(}?oR&UXE$8CxzMuwo+D?;Ts)7K$q$+0d2vYC?F4lsZm8sX%bF>J9hiALe%H%%j5P}HfS*;47E-C9G&O<WPV_K3wE1ld)DLYe>wUtA&SB8vJWmRFtBz86eX<MaVzOFVXSS9IHD1d`Q=rP>&gk+!U;Fo_xIGjdg3lIyo;llb=+i}3|mgoM!VA5kMknHOsStRGH=SLyb-tW$4=@E`|4pKIg+;_G7clqiG>e@1^>&=S=cgGwv{NiO11wFrihGRt7;hXbgeEp<_#jnTP@=*+SuidNgp&$~G+1~mpKntvD_6y{*lSFdA16_@X6!PB5>zh0ngDAq(+Zkc@B=qq8h4OE-DQ&?!o2B<bhP+uk9BxnLZqwS?(*QNL-C0+=S&=>F<`Me=+3skHFq{}0ypfUWEHc7k&J=^W$hmr%puvWJGU~9;sQ@8>YAff*OWR&;8JQ0Y_gScQ2p8k*Bby_$NTy;>U5Es5I32yVr&oP&nXc~$g;J4Bx*BMW@+U=&Z)d`?7zUFWP=2>7;S>zA^@K#GIvQVrHfd(?@D+Wv3McyyrwRk&}5>ul-G@^u?QxWfIG~`^_`Bhr7MT1U{i1aXj!S%VDe&w94X_nmjdne$`Qk%WOwH>xT2;iZbpnRA`^uYCiOM%Vt`wyGJ>iyXgg?jR}RC?LyVz3}r=L8c)Ngjw|f;INWD(-}ZsjPF17|Oz$2~hw_SfREth4z7TfAXBN1sVxn0>K(wBileqhd?fFDbHL4t~Qf=d>Fs0=H`4JDY<UV$R1=YYa^+z<&^7bykodRSn37k40@aI2;1sY4-$d)M?Ll$fcO<YfGx<wM+JbQgQdQ14>rK4_N)?1#Rk>)i(C`&*n)zaaR+^nGD+%Wp<4#KS@uGH+V^_wNbL%l-D|#3C(FMMt`NNNfa1ck%twT^38HPKf;ZH7v!cMPvUlrHKu;>>Zl3LQg~EmojLhJp8+^4Gk`~z}=14YD(b~95+KSZ_ZM4e+$c!H3F!ZBETyQDn;YQpOPvH%JJgY}qfkrboP0|OAa-@dD;|{9F)y?e?!Pg5s%0#5*x!ck6CTNGngxOQ#^?m7sC6o&&JPxJxR2?({3>KN7zT{MEl<<369l9GRwbOlHwQsGr%Bp_Sm8Ov6I?_`vKj@h3$W>xAY*A;xcUOk=RS6Brhz82A^Oek?I4d@&V)f;lOT}D=?bf%vf{5Tmn(}9v2r)TKGfy<Gu6u$_%@9`tAh3a>PkKu$nH)VMD#>O=BG4l{)&r2}0(j?nE-$qve)#e@%4p;S3~!ZF%{V>_WoNLk!IdClS-y$h{rN6a>#O)gGi#-wFc1^L$;1}Yb5D@u69@yy{fwubLcF9}H#q+H-=~`Zmu2rKk9#d7QvpU8!K=Zc-Y`eb+fDSw?VgZ7>t7WXcX*Jlw734P5<&ydZ=oeNBSP*wDH0n<I5{&F6ra#M-wsFer#VvR`)1${=G3snoD>C0FA)*(ks|?RoLWT7E=eGJ0WgbMJUGLHSB)bt^nLc=kw8ex(>8IZ`x-K)oR-d>*I-azrYYEkEza25ayX<Bvz77bDv#6j>$?tMppmRBf#m!m_-itj|I+D)JZy1Lz#(Jh4zdeVncCRs?Z}{<=29EUxYZVJRVUd*Lk>hPlC~hmA-SxQIVCV1b4sF{MuIOH9J=^#@?-MKLC0NOhS4@B;3&Zj*uI8^8c?_#M2Q{ZCyUj~ZWC-@V9_8uDOE--6|mP4wGKP9I(A;8h6~4cpp9hSvfj~1ImHC{yAq_{#Pxz~zi&t*U{`;$h{KXM=L!`nU?dt{#2_)dr_x0?b{og_=29#dD>Syb+OqW^NU<#`Ep9-HH=}14QIY)bdi41EU`cR56m$0WMzU;hF9*b_D{Q+&@e@XP>lpYWngVs_5Q`0wQG2!aZhs)8HwVyZVg$08Yg-F?Tbm(0N8g<74>GZgr9N+ELOx;SGd4qX{KFu&;xz_|i}ZUb5fQN_d%I|%u)`lBwT@+4>P#bUoN4t?8D@n2RRCc_4^k_#b(N-3snDY#s4o^(QD;q9U<<+MQbTgMe!{yqC?UmNSK!O3kE|X}9r77f7tnB1=qG6s$y%C+U@^nAb*hQjE~mVR;kH0v&6Zo6Us|g|0Uj6mzsEL4iT<-JE&qhmOh?^QM~!O>+`?9#7^a;dY4c1V`@>#!+61$>Pp>H($*IU?f5%vkHpLZ-SFC?Wpq(3ydUhkHmpd9!U{zb#=9viF^dAL8ctW%rAa7muG!f&S_W&~q4(uAUkBU>?&$!y@$qOj*e!CXY&Mna1eReuuBg#-c#PWI`sU}F5!IDfZ6zS$l7l<Gi2X{FS+I#+{;e6`|yMoX`Thfc@B)3S3WnBY_>Ft95{58X>3&o?v0bEm#M|4vgpikn8)O3#g-Y*C8N={uDmu5=Ocb)!|L%Xtm<f)whBb{Tp<{wT4lP!V2M}{#TwbHV_o?e`0ZtR-{xyaP;+S31{iOU21P4JnU80g;BoSTE4KfB3mK#~a<_$?YN1Sx^wU(5aAOgP_^367d!qoMAKa1~2wlo+reO`W+?q$R5&j(i8=Oja$h1u-<j53}q(311U9EHlBX*GDgXarOqK&)+ZS85CEOC>%(Vit+P^byJ+6WK=3l8$$<!R1!*2<l38X|MgP{<<+kt;@yugXcY<m3DAQubgQEX&aer5{o^%X0?qXsa;fCJ?T1<vNeUFC+O{aJ*YhmuB>Eh$S)h$|_M!r4Zad3sfN!iBw6rQX=H@!YN|<Ob%fp<G;kv$77N%0r%1a}SFL7OMfw%I~KCT&=Y2gv)t227-U33p@KcBDS2yPqMqz*8+b;L_%tGNfzPi)+DI3zVdz(L4_**aKJTX1bJvfImBb`e8W;ZZW!%G+RdB9a^q&uD+oC-!6zSBA<Y$!X1$!SEaK_>4f%iHN}()?c+!EToEn6dG6sBj4WmF0WkEby8IvzM4GOB4=!u!lEzAun=(HVwy_w*7U*J=pvq{apf)Qh+4ziAw|{;MIQeOpYA{>BqokXLCX{tg+ivaiwek1?=57Y;ur)G=r8(WdY{DG_j~~6EKzcGi=>1C+!h~DX>aE-nol5ZNdD0N>G|0O-#<%w#_da&SZlF61&6kQh_|-ROtM5uv{j0;(gN12VS7I&gr+gd23*U~U9jT&G~oWp*ohl*VS_D3Lf^>BsaVwLN*EHf7)gTOl{o{pLE0s*YRlj{1LU!@kmyot2vQrnxbiAsFp`sD1cCr}s8!@g2}Rrd!)a*OPEKaW@}AgQfuYSj8GM>eB&m%DrE(<Rd2}JY=*HX|4vZ&X&wk{{&vU9qFycH8p3IZ<2<cuQ2%w3CMbC{TG1dV4-V`zX&$ypc=-cZ*37$mfr=n>;WmJ1@Dh*8><s*`A*DFQv^U+y?6mo`8jsg&$QXNaOn?$nixp<1{km+`seztW)T6i;IIlE!u&;-_z`4kwKi|G$T52OU$HVd{ZwU2`(X65z*%2)0DCTdjSl!`bT)|Ry|foQegC8(2Tt476PrUdgd9<y604P3MgP*UsHnu+3*`jH!v<Bec5(GnHRPdt-`QBouqU{_w@R8^3o3Gei*`nG6NqQ$P^Sy~k$jT5I}-5b2k($8O$c8%ydLKrAVNQWp)`gD4+Mar3Y$eX}=rrJSKI!Ri?r<-a8lFUyD_=-zBYF=)p@HvM%XtL*bz>K;2ait#c`El4{SSZ>?$|{qjom>evaf(1A7YZ;qYPy|yQx&U&l9XO}b?ouq=7^KT=~T?}!tY;z>fyDPSzu#auKsS#6!?V<4<#AFPq#pyGg=Mj8esa=I<r!ci2J{*2cSiMqriV+%<{x(vBt->bSRZ%pV^9<;~07}TMvPdXB}Kxe4-!*#}bq<5KBx85FwKfwJq^@!H3$*!mT$LauBJwa(z0by3|L2-#^<U?)nVOl)(E0(=?ZdLL(2`?eEN39EL?+%qn<e$gQ8~5ICthm>?YIt!W3dZTXaohJN{{89Y+LsA)5#xvt1^a;sQ^gJ>d$7cR?2!?Kb)y5?)-iVEV1p-zHnFzfpY0M+5{;bh68Hm7Jj-u`x})RAPimq|O#>BP^U`%TvXw#o{X08G7n%;A<XcIl<;hzq1<J&%;i+y{zn{r;a^_z^MJ=0H5%JR)6bi!>foVJsq;ZgPr%vR6x2xE_7yP`kQX-Ah}MO#sgRiHkxD64MOyF*wZYak2Q<5URLR=q&DjgXN$28zicw^t1~0?2jac{}JXzHr!JL5%YBpHDYhJ%_B3xyw9yPlrEHI@?Ir8yUalKFcD3_{sz?9F(3i?n~fW46Wo@#VbmLk!$#t^kpgLc+MfY0iRE-|{bJ=a`m;kzH5z%3lJ88dQP(~Jbl41KWvMFT`^6PmA>LO^PIo-MxW@dow{AOz6ZVp4D{yDK$Ch1SHMsCU(KBV@ZD$62h8kHUU~;hwCe!lh+XyLvhgUFWG!1}w+#g7ZVaW-`_|E@Ra>IHcN|fsiRmkaIngmz8&|mxL)pU5xt@P2+t8VN@2;$^qf+6UPMh3~p7pLiT**A}^8Qaoh46e4jINh`f6VkN^-}u{POx$EsPJUD@i6iVL8Tdo((8fNR@5uXm-E;!6l;A<j_`~|iS)NPAA9m`=B8vPz&W;-Jy+(SuONn4g;hGgu)@qvdP$tAI2(FH*b<r4AVg)48*X03OY(tdx)5}d277#$)NvtKv(rpuOodhrw0HLa?)rQ66Yy=A;_8iPuI4X`HA*qFPuBtwsYagS_E=Z&MexXp7zh6$_NDq_+o<)I!LFW)?YWRZKuN|Vou_!XagvYjER6D_7bgii;^f2Yu>~X(hZTC@lp2Rb&FZIqEiXP4^C(XkJveHn&G9e^Va~Px+duF(5xjoF-LyQJh;=R`iKG;)vVn)*fvqILRz=}#H=vN>E!@%fw7AUVKVpG$T9C`Fq`)%<RbLf}e3Cg^13-%QV#<|iH`@9T5Q!*kEACL(34#5@7e`v!N+%)K4R9|Xj)A5J_WwuqpZo1U>Hqml5eJma(!hUU6{-S$z{lecF4g?irumHhPurXV52j#H6WosrWCDD<q6?wGq`Ed6`vzSy93)dZ3EX4N-zUqTV<390{Z0@mAx((q>hl;*{UF%oLiG9ObkrO6_Q;!L=g#a}<xep~%#aJWD`QxDG0)x@EL0e^!VNzM7xv(9v@uGQkgS$ymn3+7wYmf$pwrt*IoKE1FO*(@h<(GPn=i_L?o_zg9)@Upgar$fL(w486Yo4L^B8x3{=_PP1TOVvlf|}d5m`^-7!x%$SOMKxCNf8>0KPmPK(3HF^t*$Gst8ntXS!4VW8ViTL2_s7YO$n3yXp5dI8;H15n?RjlS4EYM!BshDWKUgNm%b~WFZg4A{S{z2OaD*WwTm7M@=yg&qbI!v$34e*tX@TMz!tDX{S#3B{GrjMM94hiSFZ)lb)=kIajou~GqA}ecG{AnMl*wHQJdSUR7%i+C`^<DTjR(FPFkfSPWRmSYIBzu%QE_wRASdXN+{9Flv&Udw70J3<|w|$I)~%p8+%e3n5b~Tx#Q8~F@mxER)N9kPe&=BUb7uld~7j-Si%Iec}d8>OB@uGiTt1)@$@cr2YjoQyOGWr&WVrZ3Ks;Qnqu5{X-h0^LT8A)*9fhWdv!g2fVr5L%UjK$E(;H8!6C7%qw7I)WE3%*%-y_O>N=U9-MNzKSah#%*9Z8k7@3kCtRCZ^%}wf(W#J1h*zR?0HD2ud|GQdo<ifu<0>z0Vkg_=fEoX)VB%>np6z&!7S~g>FeAb*wGV#-(rUAP@$axME&=O$Ui6Z^tkVq;JT|!<2R$!Jl2Zx7xG&!*{wk?n4liycP?gBE9l32KWU2s@^j#EY&vP9xX&N0YGwK9G+>YI*KID1eZ@FjroIthO&wM@EWq!M$x>!Vm!e0O-kz8C8*z^5Bx4cVysSBNoc>ZiXPQ7~)AZz(5GRj6S&(@D{lu4aQXvZ0&L3%1K14UKx4(#>TUi7~1777PtVpQso1D^?;<GVe#eIR2M)b<^vzqE>Bj0S3?<V@;p$>ug@soz|R=FAajaye;CtCdiIxN@iwr3&{{tHQd~Lyi^j%XhC&LxwOnApWHF%DMJYbdiLhb`ACflwiQV;)|apVl?728EK}#oVE-a)n{<`A*QMj{oAF%bXEyaQXtDLG4>N3V+OFR68s))n(^XP^?q-ZATG8ZFyHE-3;fcIOy(Bt~vg%5lkveWOI&KyDpgU3y%|c-jRbtw#J>O(BmXxkTj1vF_q3mUwa_tcSsFtQ(;RLvxM}RGDh2n%&vl6u18GnXM0&4$bj?M;r1(+05OAs~V86@hBu<g~4iV$i1k+)Gc*OkXwU2;=vTnN&{Js(D5MyK>QLwEB_tTStB{Uh<*Z}6dQ9GfQnnN7KAGn-=9xQLKrf-U8fi&nlzFxZ-FUO{Fp%#8K&+2-cgI0wjkaTZEsV3u>G)O=|2wtiJ)i9fy4ibFMNQRV_WL%_1^WID!gQV+U0;2Ln8AwRJ}Ta-{Qa`sR|8?JyA2}hwm>u*hMa9|S5%~gX%7Z~IpHlvup%1j{HEM<O8lMl$E0t|u^1Y#oV)7f-|);Wb?k1V6&8*i5l0e@f%9Q+(FRZ%S;pjA2U)=Qi_^lk|H5@!2544TVZfV?E4`Bk^SOIGOqc7H7<OE(fIq*se~wEaU_?t;%zUvH{E1~wWHSt_o9GS>>2zyNgmeRvZW8)*p0U|zkTuj~TeXb)4t^hTWC03e~s5G)D%=7kbMAg6{8iG+>Zusj<7vM_5^jx@fC(l(daPFZKid=Fg%mZDAk-P*sP1sC0g_)WSCVDfOuLClkF7XDO)PrJaaf(8<kDAYW^O0`%CO@C_s{mC99Ue=*cSJvH5F+YHW`anQYY)*HH{9%cY3RD8(cxa2mgUcCgTT??jp?kb}6dVbom@jw$bmdK`fEqwn3N}5L-z_y`)qvJ}=@GCk705Ux)8||e%hWWpT-5+eik3tGptkq}8ClULfl@4p8nSs+Y8NwNI9K#2w=RW-<=Fo~{GZE37Oo={@3CX}zNqY0d3P#4j&@pMCRhR6vLiy$tS<=va^tOP^ORWSzXK+3jk1htJ3(nu$4d8(ZUAchir^?x1F3w<O{w>36+=vL@EOx)^|#qFQD668=*HfeBW)qbxSN_?lo92MH9hk%b2ep_Y3FWu24?saAbV8V*~s1y4aPClXgNRrxQpH|Nh~WgwgJCzArdj=21MJRGq&)ABP!)ADyKSkC)lqwsE47ORC$d{ECF7D2C*Vv>{uy}7br`71Dm2zR<njsP}6ovVJ<X?-Qyt6*dxC4tm}aOafbd0T;EgV+?W|rZ%RaBnp-JgmG59~9H2=iz_#*Fe9X#~uT$Sb5dek`$GD9^Y43UypbtA4^<NU1H`4PxI(hi<4Ad{B`TVJ%Iy}ft68`cR9MyFX$jDp2GP7(F!4b5Y3cAe;`q>GVb_*t6#li(+k;s-kiVsOcok@Ao8UQx}*u>Afn=&Z~()V93@S@W0rEnUf>GB)`nr$>T+4ky7(Lhz*IsboA5T?yr!2T^LSn79B2zAYp2~iy-5Hv1-o1D=c{pb{@@@`d0fA@`s#X|k_mIhckADDi%5Qv7enNsg9L;L(%JupzsWXUm1d4_Nc$sTqJVhS&E;gQTmzpdST;72z`4y}nVU~gP@*mo$<b74gAIJT(VNyG!f?!X|E0amK68*$Y-beAxFyf)wuP98x8psv1dIDaZK^8ip(!08PckwGTt)BxyAaQ;e$xxS$j4<{vIz!|d?l1T)+P8AKXS&;}VZ6)9kmxc=(0&@@p9p!KqQevyb86A$nBTtieh~%78VQM36dBXL{N25q6oh0Gj9?M_P-BbNeCs@{k{;O0YW4}!vaB)ov=uqT+fYqmD$f`KD(cLa-U~D@$(*ETC5)lr(H*$X-q2ur3y(hR(Sw*x7wP4-SOvd@fnQfcJumc*7nuU;*vreHz4{CQ%*O-eju~ht5qdW9>M<mo7hBFm&$o-`0pbKY7?owT02sVxI%1AkGErIh(O-*gV*(`{W8Y?2@_n#F21NpH+od(XbwMq^^12SpSN2KmZdO^x9)ki}JagjCuY<vx5_u-*lXRMV#=z1OK($A4(t@pAuUmzDD5I>D=j(2+5@(YM_){Ldyek^q#yjX&;K+GM91NzE`wC>O&Z5*66J?!w&M_O8af;rLaeo01l!L7MBAh(9~d#ic$j_mxSOx(kGic|6+8AMD{H!+g-lmOa~Ab2XLZIR$9XKC}SyYO#ZLE8urQntYaH_^jF6p3NA2>}tT2Lwu+n+;>;4ksIYH6SVRv69B5CszaRV6Z<o0ghQ9IkCZ_9FTLtN|@CA&?a+ZmM=NE=Z13pvrh&wmu6TtS!iCYKhGo_doaWh+B>-9_~nqsy_ZLwU<|;gsx1L_Hp(uet8WG0@;6jUpfzlBZ_7zdzVs!C2ncn0F=ccGxj{SP7BPz98O>m`O6}CeOM0#9&BgsN!iEtJVs*=HvH3V`$h*jbhx&8fef-d%-?}wL4$G>Qkj)#o>Ejb&Kc_*!b>N=Ukz&h9|LQnUz!S19iK=0eHLRCB@&LR;2v{11F%}5g${z^U!Y%yV6+wkP&N{ohrphAig5+l$eSuAx3G8_kUU!zQ!)pw)<zf5KgF@@GhcQBNEZTl}WEn=nIAe>tia?E=0n!0tn?|K+!Nj%-3U;Oj!Y3I8f_OS}g2oxy*=SAe3~p-2mNC6JP3&kGD4pLJ-Pp>ecJL(z{sH^cU^4&r(JR;DA^O_E_0mgoQ1efG<~?(H*?yV<wXSWTce;}h_AXi>c=LhL!0_WdFaxV6wj5<C#x2U7`E+vpjd0yxqRP+a5EJ|&PrT!*LkpzpjN`WKJQ&%>y3N?~0-%*Tu=t`i#L0nJ5zRrIv@RZCAs=(jpX*4)Tn?z}BB0>q=;C&st4vm*%9)4<s!vlp$cR)YQlla2(p}%x5t&ForaoC(P+Nrsi`W5AdC-E9vOg~P^H;14;*YO5@C@gGo=D-5Us>-=E=m5r{wNpPl=1nQDzw=}Nmg@xP_E;AduzN4*Fk$*RZ`)7MWA++D#@s;hjN8%T<$4pxR+H(0SmAK{rWYZSOpB=ksR^sfN!@>bdnPTf%gKQiB!|0em<RRXv4pAjovV<TnzJQ3&pg8M*voukd)VA%ODfIqU++l&9r2<PjJANtCic#hV=4dyAv%lH?0>CVyJwL;y|}9vSR7#dqEw|!C=#_7h>nafb<JTzNXD=VR${YG%^}1MRqVuX0hV0#vsPesfs<IM<GxD*tel<@+<pdnKuPp_*#wbA{dE#g#;po(8l0}0*$d+4mQ#75HZlF+y^@c4XJ%)3Hvbp>1`}{cBs9>R%@MM7MMv_flyDqttdh<t2b0I(~Nx3$#OiFW<!P+3<_jYMK8@OlV{SPi*pwJ0Df-^c!O`So*et=2|9nIfTSa~{EEXg@*&3I_f%glhu8;Yj`dJSu~FC<bKIXwuAutCwKi^E`Cb2*zxMooHxN#f;%8fsg~#VZ3lB(@x37d!nPxAJ0aVhCcUp}bXjwRld9MQlfOCfg;*?fmGHUOMhjgp8Hy8;vS*3oZeCO&X^AHuT7$pxyOC2RbOy(eaqFH&@3JbV8g9E3Dv}syUVvf6A5n+5OMVeV`x7EWvOqJI#{!jpEA(9+(7NDc`e<_h3KwEE!<vf`y)pWbTiM(#2wI+!R7<NZVZ`ANL1A*lJ8{Omemcxqf^n2+4=+0JBgqr3rD>l*_W=FJE@3D^LJ@hb?AS6JRJC2+9I~N*&xdSQ~{@Mq<%z-uZLj|`*Y=LieEL)Zv@kwqU1re{h13l%WHEur-jFdxj9Cb_fcxRclr$emieI)tHoHj`%hx|Te;voSQ<Exhy2Yh*_%mo$gY#YsZ4nHY^Ss_)#IVwmsek1HcFG(0qLqXDd1&bK~MFQ>?f}w}T(#)i`%(}CTbh#|ZF?J1<xS0<`%Siggh|8a~@o8DK9<)gg4+)*zzLVvyc%@DJV>PV4eyddcDK9ig&9QNgqT^4QAUH3`QpAPdeW<fPShhNcuZ3XxPXZbJK~S`x|7o<+Cva(lwF4zZT#ggWFu?I&O)Ns{Yk&UwobOUP6SC^8dGm8}!v&D>C`(2RQB0y4v*`;v_l%_42h9e=^JCvTWZ;U8c*i4V(#Dm(Sp#V=oR9=uCQoy);K(_4|Df@12&!`hGiQQATzT<{zCGq4V<mzGg{1~f&H?&fbe0)Z5CvM=hUb8e0p#NZY3Oh`%wmt!T1B`en$v-C6?SQ=+S2>#7vrOy_5{d<tk@2?qa;4ss!I!qQIj`)m~Z?&S*{4}H=~4EQ*pnWpam5R*kRaRI80I1i^E7KX?Fkt=IbZY?gtLiD{o5*r1Wlb$wj@_ptG*Vj8x%~yAy4`=HM}ltCA;3GMa9<EhJspR-)75xiB_rz(@t=$$Rz1G^Q;8lHrgSJ4x$G-eNG#0AQGtO+cznUR^<zaVk_rDqX&*LI6VZ#cf(ejyE1;zo!lcEx5`k+d=NxIF8wy&f6QW>T4u9MK#kk8m1~TKO}kvM_z5!FR$yQRG&c#`YAwOa3QL!KP8?(6)6QwpHg=QdCH#_3dfKYFqd>XHoMj;a%vS@iGnMt+v-SqR-tm^+bCf(9_H#I3MS3K6}o!LGkHf4P7`$VhBwriIu0TK%kDFv7I1t0q*?Ruyj5w6RR}x(^U)jR7mnU`g_&_m)p7JHmtBnN&liAJ?*ES5HF6^cTID3#r+(0Z$Mw+BD|e~iW&*eyWUzDa(fW2aOoIS~a&bm+Hrfq|k{bcEcFz^v8A&7_7Hz<H$g&D@Z{R@C`gRH|Y1LX<AhZ`}&IFar5xMQocfmRt?VGgX!jAn7*r-dhEIYelH90HK03~Me;Exh;c|<Z2vLT`>6AOKA*c5Q5B`{1}D%^|S@GlT0#XOZESQ*ks8QOwh)MkNKH-zK7stVO+K{G8wS3ysiuCuTGp=pE%g6<Qr_-=H6>|AtHnzfLdY!l{PQRJ(-@1-byU(#T${89oT`Mkmzsfv^m83$5}vSUfWoVVQdX64&2Px`xSMqNVPqj<fR-qkwkq$>*oIe5N6Dmt@$t4~0k`5+{2j5oZngHZ&>(1ge!QOi&Xa!(BI#@RG$1ShNbI$;~JWjqrh!p%o&;$ng;ZFGXhp4!^FxI0n?@u#;Fi4kd{3;FT4f)`Ee;gfO+%%gAdd?-zQ3t@G=y)u$hqlB*DExnth5UfP4#)iT5z@TKn2QmPL`XC0J=4mhub#!;CUjU&01>fr~qxh{dKkrowmK3hpg^9=ZeENQ*grUl|va>+>--Gahp-V;2+P0~5Fy`U4gsk_h*1JHT=y1xLf8H3@O(stQIGr@vG>ZLGt9`rr3p`NU%?4U9nHE3Lb;|>ysL3*5`0W|*Wt@a}b3SX2^HK8)+`SdpyjF^-W|4}+^WZ$>LFbpAj=ih2Xi7#*mC9|oHP(^{YmhvrQW9J6?`(`Z9o@1$LtS6PCxpJY*pQw_-wsgm&4AIiNBp$}0UDG)EkKj@+8#GuL0F|fNmr*o8n#uIpENde<6teNu3p8kp`AyxD>z&JnIJq)i&*Y43EUk`TI%ho#Gjo(Ji7`<DuDOE3SIBHa#ohh{^==@i4}b8-r~9!x*fzhT0c+JDWhHLL=9U)e6Ss^JelvtZf*jWkt`yn;yv&)lLixMr*-xt;9J?PHRHwCmDZZN2$kLL5mHd$_nr;m))|H9PPYg$xPlE1%TrzTx4X$>)?T(JiwY;tO$w@JPqgO>-<{g=aqmrv>~*a-xJ=at&b!`m@Fl$qHWM5j1o^}!Kypoqe_5%IVF*ArXeBipg}gbzYZZZkh@^Q+iEeXjoqMj&sV2qEl}wnMdv<LbOYJux$YTBDgy}mPxzZl?8$~}dlkh7+pI_Kbk<%N0$;mGFO7_p~cpHT>7NRTaQoDu>WIYu|3`-fP6z=HU_0$JpT3K*2Ht%pQw+jtowF%i)^N`i25f)4xTat=_r_vpr5YMYtlA!tMNIB#<9y%7H=$+2ExdjkW>jdUp<VCT>GbjQ`7pdOdch2HWF7Q#n3p?1Cd|QhlrhkVCx5MlvO5Jl&*am#2I_mVNN3^_6fF$(SB3eI&?_U52;dKxtqrZ8BMp`tmYBxMSHnb|_{MeghaD%!LwnR+6l-rxrk=rI@N=TC%KG-SzY@J+(#5xB`_$_WUJ}a0WI=&Sp(P#~6k+<zly!OR<=jbc$LQC?-p6FN^IA(>=RZsy1N(kWuvf0M^>{%U*vq^3KY7MljB2jX{8fsvVwu~aof8fFiLJDFXITFUDK+E;~;O(?y!p?=Pl0^!k>d{*;W{`|&b{^V|hb=X1f?g2<6``hPVjc_#el|dn-oF+wp>5mep9zycg801^!ryQY8F6Q`K<W%#NnZo|vIiLqw02g80vaFa$P`FaN*4111FA-bO)MUC;#EOsqD8D57oG9&xwrOV)#!0&&IiyjBW1bm6<w$)(tTLYk1%2^gMRKSwx>nlaKl;@xM1T_oIDv)lg&2k#Y*}lQy2svrVuoNM01IxaWWkwq7Wz)sbaCU#sba7p?AuVP+CniVZGPS|I<$xQm{-r0824hunnkWJqi}WrC|`V1kd4~jy5+?+2ZbJK>3b(e8K!qkzt^wCTtK73NGa0u@!A&+$~#M_WcYU!Rivgji;s56IYC8KH}IJ35YOdeY9xJdAC{OkiXJAU|jXHTL~m^B@g6YOIu31l`$9QY(?Rd)l%iWO@GnYq2sg9yf-*x?zqkH8>n;tB#h+5bg!Gx)&B^LVjl%2fUlKzJaRQOAa&^c2+!G+CsNCR@lJjU!O_l$tTfg1?74}iN9)!?a8J&zfpY~w6eV~B$aogf&=9ZFs!fTn)`()V1s<1LM=TJr{Cd94&A2iz*Z!c*Gs<Yk%Q4KqQ5VBf+eu+r%n3;`$G+^UM(_Qfgglg=unPt6do|GY%Mh}G;2cI;5hx|Jnf9({o*d?6waT*#I$*oMfH84_=|{;Py;oE#4I>HfniAW)^+mN6f{`JD_wxjGw*4jg&%wt5EXvZPcoOp~0v6OZ?I=)%%BI=FT2-gvR~xLg7{6coS~zI=&kg;z_G`gnmFQupt86b~Tu0Bwi5NDnSVG!qvdzT6nSi(%FUwrGcgUJm1q2{CS8&XVYuUK3C*y^_Sme#GgHzDmhygVOmk_ln;tFTJnN^AtyQok?8nCS4BxnSEs0D*-W;lL=0^?@0BP{<`jiDe#=-jq}t1wo+K8sUOzZfq1kq*x|$DFh>9P!9*3P=IqOfD2jYjWDi6q{l{MC9EFDgf&wMzm>%_Go-XHVq%?HHh4~1|?Blm+APGuy^!Nt8v@2|8j9Hxuh+IgyOT+iz|d6W2B^ux|ZeOI1$%g9Dy1JA&t6xRy@kESJ;kUPX)@L7W=fo=ZZJP-G$sV_1!3d97RPa8U=?xZEGVK7SIhlM(y6Y{?F1F11|#ww3rf(f$IIaoBQ5?!~Oo>RA!Bu3L-$0OcsgQDByZ-XMKtVN-yy#hDY0<4z&bG+nGHA(x<9(J{ma&>0LEw8&sfJH8|JKgiQbG1n7{V9F6v$vIO?|dJz?(iIi}|tOefmIgSdBd+g;S9%5oK92S)G^@Tc(^$)EMmrfUmz-NT=F@&!t;S#a7{#bdePS#;fK;y1c6fXt*Jqi%T*00Og`2~jQD>=6SEKmTYwdY82?eOqj`cb7nfZUR#pY4l4oG937Bn44Xn2)+ZmM}mz>upTvK1~C-Snm>u+O$BgMG|eIEIwcRt@*10-4Q8s>>jo4T1`<(4)2p-p*0S#s1=9NW+nOW`&Ko$^9sQiW^<q}zHNk@#9kwY1Wl_rA#1Fx-{D~)RbLIj|B-a5f5>2qLmo`C`0gMa8owyXy9fb2zJQQfjfJu?GYBc7>#|##-2(j`;TmrKSs;OQ2o}3&FTU;iB@X*>@fJuJW%VUXP?E@`4$Bs*qVml9c^YpF3TgLKRA&X)lV=Z{N?3tH%uwDy-+WF6%n^?Ll3^8d(&o&BOm}-R=H$zkI@qR;B)TzEQin+wze5RI@E|Te{Wrq=!U>kirRz)MvR}|RnQb}8!D(rGDhP_$3|`JHkAp=m=2EOd&dWsw)M;C_XTrp@+Ki-Y3PT;X*Up+U!Lr}=oXq8id<~HC%n{lB0UB+Lbv6nxJ+Yqp!oulh9=w~bg(U|Vs^ucwdAvY__e4Vjn&bWTL<9dzKu+lEwSt)KFYwdQw!n<UN8)C?BMY`-XhzT1)A6zWx(Kl#;G!u7PCvgO+z|a|AYpNtuZ9fS+f#Dk_Mx7jSBe18w;$(J!n*M>M=vVSykAe47Ni=`FB|fh%e4f42P>vHl)OP8Bkje7J>I5`R0IXJAxV4;Xy{j!K@}Vu$21<xTlA-4H$;1{Mf!mV;670bw?I)$EI_u;s0sHOs26RLMO-4mB;ferjtcC<mcq&mBZrP<#!wzUy?Lm9iT_}t)Rt)wogRDNf1I56l--nVkSBlm8f0g#>da)yZ5Mc5<qZi<sY*8+#q~kM#rEfA49tzB($$`JOAqt0R--}JNwZX9+#w}tBSShs98((L>HPV)a9~5(g*KUx!B7ln3uO=2c&P|-x;Y+x`o{y7E@%>ToCHe5#Y;QzXoji{%)ray88|ZeeC;ecK4WD+&M8|2Av-u7z+L<TwQ$FZH{L)*?vzr>NN-6?24XrQvWb8uGz4=5rUZ)wE%AeC+r4w0ulaxb^(Ksa)|&9C|K?M-jqO@~X2+3jnN)Tw(<RJwKFCft%a1ut-P}xxA~SI#E68L@B-okupj%ZPb?N^Fovw3#np)j!5dKQ7_wkx8hO#DB2a26GD_~FklzyM|S~cP8eD3)jL)Mh`S;vrJKc{vmQSJyBkOQd81RElO(DQpag;7vlv|AQPAd=Vgxpw~T5-%d(E_Na|o-qBcK3>;OSJyRpwbOY%jaXMQh+ZpiWw01TB0QO>CPU}c^*8MInvNkvr2h$7A=tN_ox526xlKQp>l_3|RszA1?S1{`(l!0(WfpLN%mNrP3wR*200CqcFcB-7ft@z{w&wrq<kiJe1i{PpqNE)8^SaQmfYXEomgQcXC(D}a+T>O843h`pN1!vP@@{`tcJ10*PxfB|OvJ0=dhC}<%c*jURU0G%aV%dm`+sj&pT0Jvblj=li62a8>od6fR>%zzL4`=KDpUJ@v*fqBzMT6mPT>0!5v$T(_)%-_r0w^|;)HLchS+7Hf<OI2!}~UJ)zvmvaKF&4+sE&%wL179i2^7L3IP^afWauh0t+N?0EGww6p%0&18@KVlLI&aX@J3iNVGkq+qC-tW#TsfsrRG{AOHd|CT=B=0s7Ka?;7_q3FNtC-u&<Nn)6S07hNv!Eo7hDef#Yqe$noA3Y9ze_C5F!=ZT}I%)51ydVLkYv-W^iA5iYp#riAVH_czx7Xdy~p3ha&eRg)gWd~e=?h%SE%T@+^zsC?t1meG%E0KlqzF{Yri%A73&OryslnE30DutCwZlYebiPATqvh|>-m2SQ<@$P|k4BO$$ifZZ_dl@zc%*LwEPl2%HNxq>!<mIYz{y%-kD|!4nJK{JyIh{Uac6IMLNGp4beQFR&TB5%VFc821VGuweVJdvL+Anq9%Yvz&w@ak1-oAePb{~W&^XHa9?r|voGri{WyY=0fv*wK~{D!Q*e~7kiEaA%-2&29wlx@7+oYxsbWGwRizNh!kJr|F95uLnWAO!-Ek;H4w5Xofn%UUH3X$e2WX9&@M?+_HUj$u0lh48&MVY%-NkJmrl$V-+V<83TwN>_&4vD;nk*S@V|>L8PdViqNZoXo;dsEKSzPZ)0Ua!&EX*OK6roC2btNKAqbQK+dO^gt_q&OQBBw+xxxgE*zxfi4G_Ux_60&v2DKe;7@y_ZZLnHCb)Gt<~nG7`i0oP1QD1wtl?L+DJU0O}j*Dyq~y`fD8Gj*w<h_)*fNp^&^gH>*TbNud!}>?v7gUuugyfBQL@Zx_3^%^-a*>Q>aH(<KEW$kd>JqgiDuqr{sQhIIOPEDg4&2t*&KlyN~}Bv%02xK4i-+feZQOlyFn`6;ALfm0VTVz2pu}X1@F}xXAxIoJ26{ASg)6-4H^n!eo1^n;54OD!==-LMpXpM^34F+Yv?jgZWq|nuEM_`R}S5!|m79({+>YGNw{o30eV8VfK5<;X`*%bENz3aWkl4iH~>TA(50QYlPQ9Gnd<57;A|F0|teQ#Pd7}vRHVZhXoQMAd-Xy5i%}_uW8C;)<o0*Qkq9<09g(4i6}_S2t-1txd<R7#5T#B7Y7I4%|j7eqgY9^C{mLqSxFfoCon2HJXj`Hb3hNo=UGr_ENFHKz>_4zhyc{=kh&Wx5d#U8(q^;SSR7a!K-r*yGFVV#&`2FfVl58Yh&HmYSP+vpNOox@3I;_&T}ecAbx@&HFpGmjOs&%ax~OnOWNIx!A*C`t&*OPGcw=-t9Ip_|;`{Dy-Luf}tjItFQEE>eF+L(id;JY07$5Y+H&!etLCCNziSR}YgH;EEV1vK<cq}}fN{pMyV#&lvnc@S*s2oop$wH$RQ~)xjd~(7fAr~5AN(&=4cyc9Hmy1JHI+Y1ZrIa8^#?ru8XownA9*&Ma91Lv{GzgND3Rxnjlc~|k=hDCe5%IopLY%-V7+9bNG!7V`A~p2&Nw@XoZL5$^VSACt{_6f@pMAL{{Mu<+-UM5FTLGEq^Jm}G7s6#{r_T9323hXrew}i2cD<}GtO}tp$Bn<|erttkb`!U6VbcU1<-L_Ck;u~r+5I|x|57v4D9yTOP?akXad!V%TmM$(boFVLcp_KA?K!g6y2!s$3Z(Z;4fCy(FS(`UtU)c|)HDH5<gdUgkP#vQ86Ow_AW!n%c{d>_(u1z=z5|2N4}myjvf2%S6MyZIfA;-S*Yd|bq27dY2xaB?`5)4(&LbFj?i)mEM&ah->+ZvRsh{dH(@4Zg6gsnQBuIDZKHPJ^AaZvt3CAPxkoacnxhM#bKZw(3s7~VevFkr?``p{!_te#Gt8P1Ar?0wAR{`h#zwWc&D{ptJv%C7ge2F_dU0U;gB;^I}%Xs*9uR~q6QxUvo6+lFa<A5Jrwh7O{fG;;0ZT&@@BqHh8W`=<<8WkowVnn)aWH5=9LU|0yZ2dJL{+Mq%b=LkdZ*T7IZ(B8n?D6CAWshl-Sdbe{-J`or5iw$+fr+@4IkJvlSJ|zvuCA0gba(F74=$wHGhjny)e%<K+*lAvyaoH<wCy7irEs&Ae*HDowH)IGTul{bQOY**_7;MDIMl^vaXJyFQ(?W4)uAY1siaKAQ5^^hLIgoUmUfY@>E9+#;<g#T<CWB(DVO?QuWmE6?pwIu+7o{7&490RtEOsO=ZQlF81*m^k1#w4Y><g`uVL$gknD4N{n$Q<x`mu9@wyPV?yi7<T>VU{-mVV!=_YK}yG_%X!t0*>Yq#mG+b=78D>;r6)J1c@NK9^+OApsVnM_hBT2+ssQ*QQ7m&75?{uHvq?%tNG;LBH?qD*F1j9?ryO(!ywfk_kz?C1hviz1Lm>4{9rcvZpW=Xw)DTE87&IA<h4!5eRH{w7_<u<ucr6Vzg-;ptsS&piioHxs{n{`(xKx8wk2Z!fF^OZr9CPn~Vw>$k72wKd4JF&q!bRH^#A1S1XddcI!YqE7z7<o}&G1_&QMTZQ1leg2k0c2^o*)?;p_&8nH}8VsF26cH<13i@2Va-I1<KYVNz!fqPXXVt}U;C0xftjtzr0xDDA{p{QFuELcoLTY8+_SfAm!M>CaAiFbvXU;YD9^%s4MpOV0Kp0qIl)#YXJ2rseixZw05m11n01(Qv?PrQW0Ty_Z2yvaVK6UQo{Onagg!3+Z?%~t^EW8&LstpPX(V;akbVMmkStxN3{&w6gnfQbO($*RFQ^&3SwQu?;1muvVBB{7omTmXbhmA4h=KCJgch}gH5|`HqsKP{HUll(03;ADDg_r;XX0fPGc>cEK{I{=}q2_jSgSz-(KI8E>cV!TuE&cXw2nc{-!cbrVi36ardsPS5J!kNHyiYYD{N?S?d8<npBF*__<7N6R+pR;9?tAZ8QfIGCDE%~@_DXN}X9g+g(4~|h#y$VL^RGjk+xg3c*=BF7nW;VZUVm7*lmiD1!h8p*aciR@#^ivrC)`ia6K20$c1kzr?|+xqdsV*PY~GByKXe9FU@)@tB?Y9C!^R%p9ux`p9VDSh=!`3t=TwV>%;fk16n$%OHyApKep@(^I7wvRi1}BCL|*nQwVxWZMo2YlHPMB7%i^ZhDAiahaW$!$rn(Mi-OWgvwOG=<|AozsGqo-U+j%Qw?jP@|YRJ5xdk!^|YtxlDIS4ghJ*qt1_D(?&ZL8O7({q}x+6)v3xqbN=LY9HQIYn}Y*@-Y1)%+rmLeYc^J>lckQ29j@P(MjC7E2|1O%-ek8@EcmoBXQ9jJounphp~JW{hcVP9IX<YwE36VcP5HvQ3pK<YrB?RV9`in23WYKV8=(0kRNET!bSENw29${gP<++~am%?q2se*|lYD<{(qwtQ4(46|aPU{vz+Zn*lcLCt)&Ciu1n+q%lAw49_`y*WQQEkapRxISC4@4k$FRK*SqE{k4a!?77fgKIl}NSKH-2^W*i{-+Sle&!sztoXt~vV4$a_?LETqI!xrm@w>Y3hyJRZzNWeLxC+KWw9C0<(rPv@%q4n`Fkk?AS+7g(ptJvG!f-1;rn|fO5ygUS6S8JSq?{G`pdX^JndKtm`mrQrgorswPK5=7jTIG@O@l+Ocpm5LO#&GxjY4S(T=)+*M`T!wQg_Q0!FEzWO8#uMUuv`IPp^R-7tKR4O<d-WbSc_>@T6CH?zQ)vrff{vXVp95(6_4i05Lb=No%{zw5gjIP@>ciCCFT)(VyhUnjRseq~5=NQetKb;-w6|!AGh!Pztf^QK64C5jn+Bq%2m%icgOf;(-tj0Rb_oSogW#oSm<tqCz2}y%0v+GH8pEeY?I6vb^~ce@Y}fai+_ElAfxB_&`EZ0s$pWOiVzJT^P(IMtF#;ny#AOH<SO+EX|VoI8Z$3^Vrg1q5<coI<!X#l?avmUT@nTiykr<RZr?4?0EX>n;cAnVkRpVQX`o_N<cS(l`11o6ajM(EkhTLN&*>)mAJ~(m08+qvumuDio-WR5KRR_N)NKX_y-@PF7#<@u>lQQC0vijij9s=7Z8;QiRVdhp^W<JvNjY{knvA5?|#5lmC0JNJjUu7|La_Kj^xjgmg5B}hXj_D9&>F9Er=L3;9);bs7%<89v<TJOjjR?q4*$(MGIW5>Yam~J*ZhZGAX^QOk9w>j>PCNCY}T}l7kiTu!n`3U0Ee+Y<(~y7!gW=kjVzc=>4ElQLB#%)H14R9*hUvpp)uo07)2F_9Zq?B_ctz$#p$=5XH^+NRQ^KR7H(P6s<jVRHSB)l>caEVaZ}qP!u<+V|go=rSo8^u%x6Q^{gr~dU#k_5j`IsO~M2Aps8ePH1XllXf&FY9S9D@vnX*o5EBZcpt3aMxX{pS-P1CQ)jExnBD7M5#n_REI1bc;izj7D3)TgSUP2;jQCUElESAPcqtR%di_F#Chl2u9foIPw{$NCGJ2sD<q)7#$@<@15RVawfhFN+im{Ma|k^G$lVx?w{SM|D)k5jT`IOD-8?WqDw>2=gtC8Y6oq-W40PGA;>YW`<kk2S|>htp|xKxA6$7-#cQsXVmSTJy-Bqhn#QaYUJhpd~7UdT~@+x1tM+bl_CUvN9HpWxZv=ES3n(!&rsSAQT;YB&Jwg1}t-q4(0*D7>q|^0)x?ztsUu*l&J)pD%XYLlNE&k=u#bJI-uuynmKF7Af)t}gU;5MeYQix!@v`tIKiz2hZrIqc?g6IO3~+-0+%I2<5CqPNC+fOTc!jP(zh=<oCi$fqgO!<B!!2uxi~yHd+o45g&ul5h=41bYYjTqAuTj?x`I^}Q>K(nAw;g0h#>LeLsh+K`F3hRung#}Jf=~E#?z4y9k0<@alymkL`Vrob^4{>n20h><b@lZY^zbnaUO}eK6nsKfFwkSND9$`CpWoSsiO8;b%G#d+#9ch&rR%XqU$6FN)Vs5`|X26krdfFohU(yla0i%aIl93hFVzU!zD%q7MqF!hlPfVf}9R2(>3Rmp~j}}jwn4x3PuD*u_x4rkb#hCX`c%Niw(p`NgIP!d$9EomwL#DwTTal1ZCI+4h!7rbUMkLh%IV4(OQ&pBDF-#@@!{qr;}DC<*Z%B*?>*NX~C9U%hIQfiP(Ur4T55p;4m{3C3v&hFofhza#U?K2o6Z4Oe@ovh!$l0hRUTJ*aQm_VpgaHmrZim6hTqq=plR5?9k&PQhY38MAWz(EFv1TY`~acDNq#^ki%xCl8(r^kZ_UNAc9OA?Kg60Sf(s7)3qFrJs63jpcN|`tQaSFpg@JKRp}_GNJdJoeeXt8K+X5im>?gVH9_<+0i%;RVhz-?Xv>9$7%LGOmSHW%*j(#Eg`3Ibb*UL4nV~8*Oh$!5j0+8yq+kKjcw988Nl8AJl_^y$mddK~$e}kmoX6c${1SRsreu*EoFHbZc^Vetgw*77K+r=SX+_0o{(zzMXa+eTWA&oa>Ac1uSTrik(>UpY+P1nlsA!-I18IRW6Id)3XAemFxNx4#xSa@gl@nv^bULYxwVX?8`e=?gq4Og2ae*{~O@*Mv3jq>nuaaaS;vm!76Tu?X<qd>E7FUjKC3f;-ba%%b%VD7*8zca*!-Gvj0~8X94G2UDq#`2IDR{5_HU))7Q_)!DYD)O8b@L|oJEkr*6RM_G4Bm-$Kh?I7Nh?IRv)sNA23}`x=U@~&6$x2g2vl|Ml(NgPEzDj`@@^Kg%BYl<IZ~(!0DvF>voHW08WIlV;dnG0PxL(TK9qq7)=W-Cv^Xgkn<9Y*8fuJDfMh@f1P}lK0Bn^nr}o}(K|R()Xb0u;VVb!=q%b>`FOB8IVs>=^ZmmNvtD$$@&c%K)V`wp4KV>mvr#K!K@at7&>#TI?h8Ry+O4+6J2A3AE>0o-5g&$0b)FZ@T{zXF#aeQJUlxvNc#rhm`hqJzMLcF+0?cCJr4%+X?@2B${v=c4|50#Hff5SS(_72!DBymQAv-MEydFF$t7M{}R$=2Z}4TGBL-RX%hSKMF<CGOD@W7cwG^P^p*h#~rG_nA&)!!*U{tg#T%Po0;3oQM15+zv|S-Pgu`1<vv<ezoXb3oieH_c}Ja#F}R)14FN8?8P&v`RoH!_xaXx+&6eKr&}L#Rah@Ti{PjSX*dV@O<fWm#Z5s7G8hfV_w%3$9SE_fo<xB3>ZgpeKT-*>`V7D#5r)A2Dc1{8flLjL&urj>;bw7fn4dimP1~TqV;(Fy2F+kmDUr?C0HB;n6^V_u^-X_oSmh!rGL{0q)%?4~_SnG?j@&`bh&I4!P8R&A<zQHY1Dv0Qq=pI;_1rk0E8?%P)wFjh%}kM!dSI_}Fl}*h{EuubW`#McRQXP(*RRfAQ+`w+`aDZ>yD}@8ekDD0!ZxxhazSEkmZCo0O5@oKPp&a*0x)wbpB%lKdG!;r6Bu+onTTt0&C)^3{X6%riFU6V_;!BgpqGc<)VZPZU(k3=yD9B7$kX69a{H5kd@hy{$d_|#tH`P#+EElwhHEtyLY_(jsl8r1<`<3Vp${kbQC2AB<U2h7%+n_grny`u9KAJN4H@xTjN*c0t^XqkKCf!y0mXPp*c2OJ!p^W6{s9dDgzqRsRUf+Ip_ULzeNU3>IEj6;k?5u<DRoE+k~KGoO@|&pGRK#xh6%)`Az)#feSjNzEX{BdoR6@7JDp+yTiQdr;J27&%v1)^-N$^A%@l9i41QQQ5?YCpR(cGFb&)r#?UN1rxbx$vWkifVUR$Q1n9ffOk8L3@klg14rOeAlo6=<k!t+rtjZ&h`W4eyg9UjEKAe`Wpw5Lb=Ib%0=DtZbw{P_(l=yC0Xv;`BB;)iugqb+C4ATbBwYY{wraH(`A>TE~3>`Uma8(mTzI3JLERN8f*JG;d%mPJvEwFNsQ+i{(cvYhngi2DI`{87dB*d!v6&|2cc31oxrn7rFNBiSbPpN<Vhx}D|(>>DEQ+R4oR&xie=r!@n~L}0~48-jMPHXgE-4S}L$CjKNZhcvdA{(ZwBM@<%+)@C*4a}-E|D^X`r6LNS<{5X3)a`Dc%*0stu=!<k;uV*`&19W2XtD+JgO|N;r4^G5kp*(qFIP-ZZ9K9i2PiW&L3>zKOK|(aQ3ds>C3G>JxWU2bTRlR&lwwtKA!ij~+=7aVimMEJ49?XS~RIL@Ug_>7CnwuJp_rkZ6+>8mHeT}+_VNFEcMgGq2z7a6gr4fJcqLF%XmA6$LlfD!W5y+&&x`h&Sk(xr@<}M&9s8@@^-oGM#d{Po&Lp&mxD;<b68P7aV0zr&d8(byVagzau(@=p7XK2jRJyg`mU+DRR*XW4Y^?FipN0yFWE~ii4db_ZGH&67-`P-ZMF!}X<prL6{6Cin@46jgHU$`(k?(rD1(A11-rlI&Y!tBxv(v5~*3F4?`-*XkOPttH#c;|9F*)6=LC&EoZHHYEoO%zJtaNdCEi8FX1Q-ODpH4f&U6SryLAup%y5GflE#sI8#(8T0#Jzof2Y}JKM#8ZpB=u)k`dt7)rhXEBXfm(bVUzP8ewz>l_fPbJ5`qvIRG^oLabV5W6U^`$OHFc$ItHQyP01dli)WKudjIO+t1{;b-pg0sG*}(0oeT|>7%OHdC^UrJX;mMyshb%1>F^CymoRuYTuOu2l`9i2$qxL-nuDjNvKE^?Yfv*Jvoq^IZU9h^;LJ5B2t=rOVL?F8Z);6VM=rm^2vAaTOIjEmPZV5w31VN?NI3o0ZsczoKC~8Cyz7!>za|CiGBau7r6Hg$F<~0nDr%`w(q?C%-_ZJK>b6)N*L9$;+g}a=NinfP%#RDE*Hnn{>7yI=Z4%dT+OaHb-87>i25fSUiA|hJ*9}idfv`M;DS#`eEb-<a~<S&}riibEFz-R6@bNw>xdb753e5^OCDzP}<AlTa@{a7l?M9%dCm5nIw$vxS}$=X65PB=Z>3HqeTf&7>YuF~nDB;(F}(&wAVkJei9saLUQBzm686OWG^tt5v0LpEo^t16E!D`lkRL{r}1h`Xp*Yv=76z;>FQ)X3JnYX(gpcRpKv-A+xpw;MF43o(`xaV6^k(`n$gIX^)5KhmxZ(-JeAh9R!7UwV(Gr5qwXOQi$gCLcDoz*%33c6L6yQX3aM{>f@tfUeo0i%^qoGac$Rh@(^U(U8D`A?|JH)X1(>fNmTBq4$y4$K$muAJvl9wU7d0EYzVRWtXlxFi9n1VTGgBMvG`#FT;YJN*)Bx#~`qY3;49&GvK?yh~VHwuP%ofk0JRQLoqQe#nTOD>lfCpb^28HpR+@48t4?Hv!;*hmDV+5>d~+sRN-3EoYeH6V)ILtzuh1bF}&`PoV@-)(_#ny%;reiIl2HAc-}EsYvW(N_Z+yayHc_#I*b<NN*_i(J~bx!z#2h?qfw)>S5K87MXP`=c{EP$Vp%BZS-VQIl8$#l*~_$?VEax*sNaW@O~Xr{EAdZkXOdF&Tbw7-GYBl)OCV`zs-vzoIdU{#@&&|U9(Cm%Y*n&c`2cuV&W3^WTYeq*@m7Bm$C>6bZ6tnblgDwb@0Anw9-7K9UvwwZijuIa+nrUz5HgJGVsbXn7)QT)bQ<R1KmQE33YkhWZa?}^(+V~jveZ^|!eIIIe;^>1PPU9M>9fs&A6~T~h=BqS?5Dz~+b~RKGQ*1^vJZLrEzDrTx3h7F_wr{NL;b27_^%)cu<8n1QhoO2m1*-fq6iAK&ycp)+qH^E3@yJ4!`<ge0#XTF{Qoya`9VyLF<Naw3i$72E+=Vuk-+r=*B%fIt8-^Pg>;BzX%J^=Tl2i=N<y@hK&k!bp)O}iALL3fw3*R`Isfn48}N;{coDmrG>N&ZrS8(>t`*5Nv<<jU>B)o12ii@|F|*o#A=dQ}b+uX)xF!m*w&UtZKv~@mg2dA+;<MIeb2dX(Bj4BxYLNFS4bBr-<tV$bS=(K)ilD>F9kO%@h;wsikh7>aKXYrPPporPWleSt3fcE=@D=FnU33c<b>5q{i2a7O3|ElDO3>yty-bP6k6|s*i5Ob5id=3e6EwX+LZXAzBRa_+d`V~<(P37dP@$e&Q*tOeYadno64M)d=qj$Ge2$)L;$_^=dw$EG?Us~{ljrYeZD8kECn`e&O<JyX=_a?D-7(IocEKSBhy}6eW%;}a_TU)xyuj!O1*yIt`w)a<=E1x|vv>J23t&zj4PW*XW5p*%<SLP~6DV>fgCbX}_CG=dY%ALP*}Ib|d~_WoUXBro=LpFlhUe$LG96!oYSH^`E-S*qh`%oi34rL5RwWS@#Svj7qKAxSqW6}ng3S{o9IR#{ieEg~z~uOOy@o32!5a-9F!8#4jDlD~d$)3r{#Z@2IOQjYRX{YdNNNN*!(O~82B?GJo8TgpR>>XvfsjXZ>Ejx-Z<U=YLPId(&S!YSb^KP(W(eh?l_|o4&}mgKe~CZH$7GE-Q4tJ*h|7LOF{pY?N9Dqx;)VRNhxsdj^x()IL0Wtxxd;MgE(3fvI<3br;o$#2F<Rj(3g=Z20&v<^dT|g`!%@_fkDv$chvrB8#o3A@|0tYrfA5h5$zd%B&*smY>1+0<oM7=B_qm3YeQJ;2(VRRsmCQ7*2>{4J4I@6Yww{m*zR;ET*dAXR&yGF=GUpX?0C^xPvpebh@qjUMy*J?d+cq8VEgceYzy&p@!Tp(KdBYOKl58y_)o2iFMg!u-a{N8^SQQ>7mJ?x;1GdT$F+u9K+)9I{A1PL)4un??cC4fY#DDL}D@AQ~GiT#^2Zo4*I5zIib1tY!sVj3WP)SzAv^Qe?X?p>3l%>#x4$_jePDIT>lk+>dfq(U4b4|$GU;G4QaV@}j6a|qq2>3RATFK{rfgNdc=EXe$gALeQG#lR3V{|`R31${yzlt@+v9)Uq9I6(IyVN12sA3{9`est1SJEVKepoaMzgxJ7)4cS&oP@X$fToq=uH(>twfPKP*x)4jRBk6&3_`eKd(P>b3gv8>inAzYF!L@fNldA;<lop7!!Nr$zGgRH*xE!;9TI_>?KY8FS7EoL2)e|2KIZb7TU&myou%D=W^)-dtveO|jgh{C`v|I|0G4L~dYBUoW6M+9WuHYH$+i2w>SG1C6Xp)Q^7>Ql@NQ;|TR?*jJ39ZYAKS}Am;4c%HoUc`$@R*G^Hu(nZs(3(i=Dw-5v~7^W?Bnvz#T{m9^Z^I)f2=%a=&&OQk0<yA?oU`$9Lu5^G_oibT{NzlyF$Velw^GHWJbBqk)C)foTzvC2XNlA7Dg+bRxRUm5(S1yb!Z(fZbkEH6YrLCNz)NAu<WZGK0hGVgsIE;%DXR^Qheb-n0TF@YAbApDvyJi}?fqS+xMh!(DkBE6J&l^WWrX`1H0$e}~F^aW7VZF>in-Bl0c$S9~I-)=4#Y0|S6Q(Lu7f-K)RnLBt{7-#uLYU0cH0G+xQK(Rx$>%@#H4)c=4a7jfhc$5VkSaL}JqAN&EW0LYp_b~8~ymi=`UfdXL!5+b{z61Y@AAii6B5T;xReqS1h+T0-;6k2b_c<N%CL#V2~)r50o?Mpv+C!t-Ny~CU+E}>9+^95)HeepFzgQ6W~)X)TrE&+qpvd;D&jW1e3tyCq>(o}gZucV%rrzPwNQ&7NzuyrJWQZ^QGvCkQ{JLS9ZW^iwgntC8kCt22KrA$5-!6$I!XgV;7OOm0m7@_yA<J3XrMCLxY*)_<99B1VlJ-m3lLWPc(c<C&(4Iz_a#d_%PlqVs28#M)#=8s##CytyVE8XBJCaaaeLH~RnWU!^RsvQI3kzM3U#Ow%>jndtEJz;z-2N#g2<5?ehwx_rN4VvvCa96rEyJqm&%QY-e#}(1z=RyYFKXz|^f&Tt876)~8yy^U!W<1B#4A-n&tzJLoA>!#Qnp{aosu3*0%c>FzoWVa#*M-JwB2RzgN$CULqY%v)$YyV}A_n)Bq7t@%5<L)@FUKHSYS=ufyc`d;b?OX3QP3@`F|U$sq0Em{by&z#wMhRb#~`i$)P;HIzExhWA*N@LVB<g&jh5LdY$EEjG`T!Y^n%6{)H6YfsWn=vGS?@x8~ApdS>&NhQh@+l@bagtB}LaudUqrcg}%B@ukP;Zy}E})Q$C~Gt!en%YI25XpoJu<q(_o}fH`U+R>tvVL4qM*r93cT18RBiux7G_1LU*rOHF*Ijk8X0lIv2nLeB_hnz`v`(sYo3Ya@GiBsIhCbI#oUgeI3^&4kQ|D<;j+Td5sg!E4S$<#{54RQSV@`|gJ&nP@L3uJb~7CK_Uc536DP<cxq06tFq$u(LqX!*@H!(iHo@CoA!K(zJOHUttbV7O}<xsx13@H|<|gGR#y06@ERdZA?j-GO*918`f>o!$jS`{+&fJfxka(6@<F1yVLBsJRiqBv_}~$2N!GmI6gbXOX-m7_D`;L@|H2AF5bsnMGsr%s)uN*W$A8!ciy=zE`0r}@?Ngrd^;K2SAy$pKRGEvV0<uPoc)5BBF%3jGvd1vP()M@3o-COF9z~2Lt}cu_kF^8FUWQvZUjhgQw6B#!r(61X&{m?qq^HQR`Q(!!G|(u+t^+j*TM29IuF9*=Pq<_)8w;|nj(=ow+GxDqss1E8lgmFRl3*)aDN=F<;jWw3yhXMq0EXV$=LafX|RIB$O%#Oq7xP%Z0^8!6*AH~xqVowed%e!MalEA3qtVR@pHi7;QHXr_&86U`Dx-YF&3LRatt$&JcRaW`5&ShRNIOlh%*UA;iYOBP!EzQf#>Z4g`;1_r1q(}CnaRc0Ldjm29QA5mgqnv<!mj?dge;d<|8%64{n_>NI0Ib05$I-XzWj|QL(33bcjHl-J_8rE|$=qbM$DVHI@Emi*LX}X1%m$Zs9`Tu3&*g2v5htwrNn6Ml97pzm{Q7WzZ!_rS*}}K9O$k%Pv2_ULF%mxqYn=o1#w;7E3yJ03x!i9$;d33ss{13lFx)J4eYbUI_1xp|QOL=n)(iL-34gz?uS;dX@LqejS|NbZjo^VMsWXyQqE^4~d)oEq{z15=~H13q3_dAi1Wzvv?+6oz~IS<1a2VQ5idd`6`PqK3d~G@~bS$ACqVd9m_{kf@$%wDGagXFSPFX?$iahVRdO725tQu$W0CS)$I_(&>un{Qn{>v4;KrS$kI{`JHx>E&1dcN47~;+#MD%XTzgx8hOAgbEzkGc7g(2_2Bn|$SMNypogzmBE5xF4A1#I8+N@27xZ$qr37Zf!TjpUM;S_RncHZf8$-|tQA3l@CjY0d{1Dr}osUmXX%BR5No8F$EcfmSf?E{i)veW}@#1rrm7P(%OXwh#^=aQD(-A`%%1F`h}Mo+gDT*@wzk>^yuB80AGGt)aW385fm247dfFxONBp3kj0zDUr71UHN7HsyWPGQ=n&yZkUdH0a?2+D5l}WZ120yhPnWen%B;byh4Xz+Ofr%90@;kbG&WwjfrZR&gv4={veoRNQDGXi;<Va=7vkX7!5_moDDzFh50Ye2U(l%Z+#|Vx_?TM;--J$>SvYW(vZP_X7l5#^={ALs);d2MY!88*IyACp(i*&lKj-|7TNH-xM-zG$GI`fU@UEz-O%fA*ua7===Ufh{PIWRqPZf*&rnPUkTQDNbuD|z|iQWd2lOFsz>s`^^%2AoD*)!TO1J&GK$<o%6$U53WgDW;b{uWKaC_H^iSjN3y%1QfEUy(e6@ihO@RC4KoQOyzO!$WF|!~F=EjV~X;s|y8LiSvo^cv*Ih_E9JE3D{qEL^44g-75J}YVs54x8F(Ep;tir09}U5mhwk$%p!N5^Sfmi~i(eCib6P$jJN^@fxh7*=V3cgcTrH9f^gVi#&gcxF?tab20tT4CsEkPtB%v4UZ6e{D`krlvn#0=)RBu^;Hl;en9gIq(#oB(sQ+(pG{8yKF#nRu^)n2&0|E6kk&{&6Ciu%EA)AO&{2ifwhq7wrtO#z`@d-i^Tr;nP6?wt!)H?DLe)Z4tfE2a@=9#egwK%rnYsLJf*N)M*>vKKd<E?vn7YoGiGK{ES|8<=ZkGtETLqn9T1Zk_NB{_mA?El4qBT;gSMdnn+g^RIApB+seyVTPLHr}W6fO--*!#&**lhVO+-LIX*gkz3)D$m*8jI16LYQ3b18uKbM;H{l;&NJ!n+@cKg`#n;BBZu>cYJ_08!bSepFa0%e0tk;dxcbD4<TgX%^7pz(9-KmKK=ZWP2GM^RfWPnnDQ#D~Mc;Efegp=bh{C9&M5|83f7<Bup@#>+23!OgkJN>)`%I1qa0}aBn1e*V&nF0BKVpc;aFMnu)d0q9W;wxHCf83LWSIeAjX$T&HtEbC2~^FR6hKoibp5ZH@5G?yp^O(EcLu9bY0B3A8(soD~De2RE@n*R^J=McUbD($;=qPELA?aUz7LG#;8c?5EC*{pNh=3K>l2Y$4oXUF@YX8vc)Dv~$>4&}MMH29e=q{WRhuoQhS}HVMx>`8VS4b$Q=rAReB_lZu^iyCNsHl&c#Xa>0m7lc4ES!3wiHxYH3Xu09Jlb}^;{mS|RSie|@$Kxo#h_#2{GaX((&fNo9JPSg+^LQ`EHDy4yYu>NI48q>rsrD*?NC5JB#-9%{Bji=yW^8Z*w#Zb(Y@6qDGwtCPe>uANm)s}<@zLMkuClo)3b}5)UrP%8;!mUN7NoWdBHx#RC!^2eiBHT{X5wk6v+aHcJZn9ij4=c?H3v6CQtD(v}RzhKK=46KidFGTxa7FD@s}aPY6H;B-kc<ojn?IboYzJB|EHJvsjKHbOMF1g@dmX*ZpO?HnT}u5hGO5~|LUBsI!tiUHXV^P0PvgX|HA5FdC}(hd<jd8p5P&6F;_en2_7wt{|AQLKUT^r~^{Il8SSc$LP4E7Q)PmU31^=<07*TGQp5S(fB?tN!w4|lz=^1!VXzFBOJziRF2^vQ>6ambTM}O&TeAYJvyKnaq&A7EawRfrJI4j=h=ltYqVQQkgsjT0Ys;8Y5zbS$~zzumbZs4%1gkxs!0HL@l6&6HoYt(weG#o2gc5EL{M3nnPJ_Jdi!b{>^za*}w=(@$wC9_3gcNR#@5ZgYZNjrbL1h?uno8kxB6L~xM&}c$f!ddBr_Gm`$^s`lGs(#DM?%B2gZMh|GIai0(q)w_)?(xa`+nmfcsGKNcp_z5X2I2Ulz?l9fGZ2JKi>1{6N^0&NPWK8c*YN3!peFD>w+w?rY_hk&b517MOU~wCNb4vDpm$ghf`)urvSmqO(Ae2Xo!#;9fS|R?SwKY@z0ov>l={%RyDeGQ%z~?7s|+cwC%ADIM=p-^u0fAz2-cmR)jo9MF-0RjLtq9JI&#l!Sdug&L^J{x1NV&t2|4qb{ICJxI~-KVV;kT6<#4qE9mD}V7)3-#+#JEFBHL1YhMF$SC5p*JqA8D}e|24elB1=QEO;S)L4uccMoCt8V%O24Nn|0X*Jnm~K!tLlf(mBji8B-0QAk5z-$#kUHdHtTY50!e?Q{|d=#>6cjL|JpB&dfeyrIhWaMK=x#)s`HJ61w~cKXZ!&8`7?P(K4=N9vWtC#qi>eMRMd+6V*-yvuwWP{$CL9PQ)>MP2&Dsy|V0Ye!Hq{*syumZ4(p3{?Kct7ffO0*`o6H1xL(XiZaKv7PH7v?7&#A~xCqpq~zaKo8!NT9Pm+UUltcUNBHd;blRWG2AH#smQW32cuYL@nDi_GJ_ljshGfR)k~spdlv>_93misIM{mSso1B}F&)F&st*_kMWogYrHVwv$bPb_Yy=C%QTrN7>C`H(xA{7xl7CAR{Aj{AWBx1XetUCU_(psdHNoa~^s8aHmyS3N{;5*{$DxF@Un_Ce%c>h$fqEk9a_Bg9?&+xa;$>E;Kf_M?h+2m^A+8T2Z8z;B`?1|binGz(t=fO!7ihG|yXCZr+e%bpDbgZOnCP9vY=Ch&e6g@TJ~TjAU`SS}#EB|%!hw8>+95Qlp}d|Z7<w|_V#&0tVxxa%$aXn~M(<0&<UfdnfJZAc6<P5~nlOV0{S_+bO>@%3D;HrN)IL`Zj!g&Cl2s&Wlv_gsxE&f+snpRmp~aw?7$rwPs@gU8S^jtdM_AfKo^b+N>mc3YRjP*V$6-}d)sPgl>Lrk_SN=^IFX(>*S7o6qzzlwr<lA|+OVe|MApLskFbZZ|Qt^gR7A_0|AKs?UOxEgnt`;l|kp(Crq|}P08|T1KH|wL~7202Rh3sK0d4vKn(mKMajRtjjh4oL~Xw_g!<w%U(OStfyS_V_~*Aow$gpy{{rF+8R1noI3e?luBbOLeB5Mn7HLx(YVWVVYA`cu7YaqlG=NUbOs#o4S^TV`+T9=o+m_k0DQT>lyTI6ge10RwV%y1{#&bw9`4f=;x;m8}f{C4DeKpiTD`SBY`^`c)q;xKZ%$3HAu~<zj7CnM2nkteML;ub97<_LB<<jWpjkyE>ae7v4~I@(*prPkO)!5cE<KSy~4J=oPt%`!2b|O7Zi@>|b7x5<g$Ws~dEQlZoWPr+Hw+WrSvvlfC5DQth(CI5z<C=@butcb9#9v&1oXkEb|N6Xtp31oBv6Wk2R=jlVI44FR@gT$Uu5b*{N}92zl8IxcA<OaC!0tL;>R(q;lS$2D^ZP^A|mT-Qwt_tNPcf?S7X3`iiu<}NNds3GBAkeP)p4*V3jM{HP%m`2rcQs_4c?Jqg(RJD%3O;$vE<*h&xz1Ir&x%nF$P|^ixje8T4vga#dPH<ovunIHJ@JzsdL_H91%v1+;O(hA!>sMX7s3;|K&AUG+^9fQ08U>Z;FgRW8@dynD#-)Z<r8vDBo++84x(-Fr)s2!%qE(uka=ycN%*eOX>vfsLWb=$1g|-U&VNUd8_U)FJ-LJn2+CY71n%G{PAZa}!AOJx6dMLna6>>b*Ji)b!R5Av@1cLRYeXxmD2!i*=s=x~v=xkN~o%^1QNt`F4a?&k{e@=bWxy{fb2=}=>cQ4*Swy&c*e>yZ3CWB4#%puhD2L{n7!<{W|Zu$11anckvFw#_=J-eRPn(rh$X~g=ofwmoo3ub;88cyFJOjh?F4n0=|o?+0NH^(FGPIkuA1a$XL#mHWEm_HX+Czvh0Br+^4HgfSz4}OM^ydx*a`r6^cMk5tQWIjnC8i#g3>muDyD;Cw?=+o|g;l3+H4w3f!l+*(}f2{`d)4fQgC(IJKWypuZ_+J!&cH?+k`Y(9d@-=)-YtqeKBDXiaWgj1)rwRs-)AHd^4Pbe~3rBY>A%7v7w?a9Y5ejVyaJ~&^)FsTdLCK4<;&Tb`TCt)0y`N@2_I>a$r$|`1{lbZX2TL~t8J)#JH-)(6T(tlO$a?x1&P~Nit17hk$rRB@#}XAUt>0&g3Bz}se&(7svv5^p6;ZzcFvc$bGX_y<nFZ1F_bHW>0|z}inXm7G*~*c>H0e_HfMgKa*rDKcU)ribruW=wBBX}k>?2;*o{&zEI)1*%PPXY9Rr2q=u}drF>EbU8@dEpQ1>jjI_*gmlP2fre7?tZjGfa~x3htpqk;00wl5hf+^=UwIP7btVfb|8Fhb(idWLAR5dW|~MKsknM>W>Z=p<Wmd8+|2W*U-Oj%2R}c8QoLb$cuZ@zpE!m6S+!AaV|tL=V`Gme82&EU{uS%bT#Ed?+Gl~BTJhGJoV^jyxsZ1lS3(hPE~VvH?|p$&b*19gjNziG;I2td?Wn0KI>sG-lq6OPen%3zZ_vEEBb_E2WtUwk-!y~B4XU4xKO~nz!DURW?>o))fI7Za<7YbTnZVtG<=<d=)oLL<b$p!p@eYsWtfl)g@<$IbZh<3z`F@w&e8;3W$i|eMMq~?eZ0ji^{mTGMXm^=*SeGd2}^%cq{YXd2Zh)ZzPk#!IGJZ@3qXxmQILTEzt$8eEB|wMLXv+Qiu*Z|-iByY-~)t2wgAMRiyGx&%`cd(hUwRm#Ojh;`S_`d87l12jU0gB2gTn6-ln&rm5Sbsc`|$t9QrYrGzqkSwF&y0k!YkU0^hcOjC_b1SaDm+?UgDulqr09#Sw-;YSpn^ZLPT86mai&8~^bb!*u1BRv&GnkWGhwJgB&kGt&&T#2pR25CL9<1`tmW9cj(?QDONduy%4Lz(6SF-D-Qs=b`%1N|*aZ|INA1D^)B6&Zb=^XDRKM3Bb7#X2ci6?LnG<x0Zk5dhc~3J%WM$@)6b|r9ukfGmGMa;TIm5pz(nzGT%j8&c9Fb8Fdf>mEhgE>|}523Vx+Z{)jYoR{*+@y!vS|Z;J(B+SWI=lp(Bop0zm3DZ_Polx!y6D%rrkebgC}om*LqDnQM>Sa_kxWufq&N{iTiuAl(Gc5eW)MUyLZIfb<LU<Ve)XT*#-TgCRM4|#92;f%&2a%M2J016Pa6VQ38o!n<x@8Ll*Ih(3~?NSSdH)kO6hY;3oqJw%h_rycCBkReT=o{DCu^ggp@NTtzbt!}Xb4$mk-|pdCc~<>VB^a*)IH%YB4h7tG8~Ie@xJWv`u0J`$mVqEBAe<cq8UDX9@#WlW(f6nbWQkDVR4pbB^odayC4pBIm(5G@$8l1{pU}&{>vco&E|eAW-&{C|&c^iSf2hvQp`8*vuR4KZG43U8-t9-cRt{6nFOE{pA|;Hde`t|*?);>X`zXuDCz8QqPX{)i^5uSIY-gGOIKlwo_~X=d*=Z@PR1@fcL{R41QSXADOErV6j}5#4qo<ETx(H%*B>gj;3Me2(q2X#P8WUDOz-rs%a4X%m=e#YOmNuqtbGg9~8=5AZ5GwJ5F}^L?WIGi*TOE5jw{oAOtnG+rpo_A?pc%W<T9b%Mf?x;EJo)La{5V8`Yb<rL`^N%qog)TY3ryg!d6L_q%4qby1vzC8=de5zF><QNP?!pyYIiUJv7TCDX0_lFP+5OGOTcyjXA}iB`v*@mXM6aVY=jmde7+P!`<T?_Hc`<uC%}$^jvB;Djn%=4N>Dpmm!q2r8#pk_(n77)OAmi<Q+%f@)jZG*Np=*_2$v0+ZSFf=*Q?R<{;H}bM-p?k&_r>`dYTfsnYlYXMo#R}4O|vX9LE$Dn&LC5!H@RAE1MBGV3C{*PPixtKs=z#cmh89s0bP^kuN6XScph9i&s53)hG(zKPkE^MNx|h1c|k*O2AEDMetywPo!4W;A;sL26_We47!l8MR8_tv20t+VjV+F@^fkQC=0kDafYdwx-HU~T9-%DW(ME1W>>1VZe2=ZID4Q;DqN3D%|lEOLp>GG;NWO%k2RJqzLmfdX@f{s<wNKYf|hsCat5Q!p)l!DIcckbfDf3m$;s1kn`cZhjPNJRQWMD^>Yx5Yclm20Jf;41B`I;B_)~4XmtY`VX%<rSfP(?btZQ%Pl!}rF8)xEUb`~VWHk?E~7U__PUrw25_Jh@+?qSX~=Xtfx*Rr32BkGGCjL5=Z_1+OTAx=TDF~x0CFVhG?C$hfH{jo3Q7&=(8SM9~PIeEuZG~BnLbjgtK!C{T`P;EeV_s2RU;I8M-{8|7d@tN<x!^e9@xuO7<$8b{z>>}u)t2|;@MiJ1OmFvD?ows8$IQafzLqx9tn2L>g0w#&R2;fo)45_d^w#{Zz8{X2j2I6QXsp9*a%JC9A{LyiObVu{{YY4XJHlzdmU3?s}j^q3L4^w8K!0VLuZeXuDRF8AmpWxL<@+h3TTLHKlSmoj#8unkMk@b(T#w#T{a+cfc7eiD6<G@kNO_0>yrmjcmuuSFzYF!||hb5E?K^1G=_O$KA1;{&0x1}0*Us%<&g&RYJ%W|2gYjtb%9c~4JPiDeb{2KnzhbX6j5{%3(U7@2sTPg)T>oH{g&;+ovZO`(zK^Z4SBY0Kn2vEBPylPM{twBY%W1tR`HE_l|JNCf*sr;Zuh$YBpq7hG(&okAAFh5b%WzY#X`f_!_HiGaiV4?B;cM0ATaqscD1%J2NIhvACEl<KR`~_M~vnia*kqUOoK9S;k^JBStOFLlv=T<OGXGKs#z+!Jo4B7sU^h4L0)G%A?YF<_(Wt4>}Z*7$)bn+oYYWfg<xfuI1-IZl8|Cc~u(!C-cil*9a53)m`C*<Zi5Po*%=6=0p-Ja>Ii?=<^4Ute^-J|Vi4KW4=Vs2E1s=Ncpox)`u+({C&c<$8CQ2mT9p2I56itGY5r@(L5N*49m$@&7Hw~>{ML^SCi1&tfYT^E{_$YgfdhS_boEYVfVW#uL?V{>wC?wTX&g0gjJ<NtLBl#hUEFYOM7<5+gvhb>oEV9e#xKh8MhV-4I2&zqk~WCfaSp2C_$1eyAhLY=2a<yhw>GjcJdBvnn#PBdT1=o+=ZB2-+yXK(N!+alNJ0`nAn#{hb@Sk-`hl#AaQ)gK*EPBs(*MEi;=WY~0qgZ;#oFi>h`qodJM7SsOZurWBs-|VVE^hME_9shnvt_7H{p1r7GLt?t6)s_uCGNFwKFpuV&fiz|Y)z6ES(|GfW68kH`COahPJUq!NRDo8P9*|v#B)Lfw2$9-hMnwt@*d~cSR4uK*O%_J2@xdRz&q8qJ+r7;3Hnuh85f)3!<PhEtE02(0Y0^aclw$L5fBvk@DiG)FbQEi?@-+5hq(P4>A51xBT?RL%D(K*Y7{S0$ZL|`TK)`N!(L<ngj|vGI9KgYE14Oy$K+HBP{guT86OT8L&bdd+TvIJkcgQT>vdn<H#A*55dr4J0-?GGal-(GEMI&K1$7{U$O&+%ke~s^f0tnjf87GsZ7~!eLVbLI!M>_-@LK2CE4pb7vd(yTSv7bw9tAPNaQ&F;C&UEnQ>a_)JXb(NWy3$NM7=}tY8{TjG#hWhJ_s<31y_bNV6Z9WciI_;uCkwO$o87}eFkzbfnw>91ugqHcDDAIq47exIA4Y%L&z0<TTsKg3^2SvrY6W=qKVTzxO8|k|H0u*xME63rEU#rXb*Fg294n9%ot#ggf(_PTn$V{Gv;qJTaVP8Ze-kpW9K!NK*Xla^4i-dY5u(~0C=$P06S>SV4OJvsPAhgO;u)XL1m2KaEJQru<Vx)bni+p-QNIGIYj11~xiW?oV;PXboLV&ZPGj)yjDw6RxPH)EK<QE#8(r!|jP>)((~y(L?N^580{>$D&X_VZdLbr4l`5DcAU}t9mk&~GR&qLBx`Mg|^Uw-jBK<)vf|%!PRs5{n>aF>%e32HN@?t3@nZ2U+z3Ul>B7F-9(3ZYC+vs1(?k!jW;9?nHM0TeDb514j1hGr(6Dunw?bi$(#>JIVQ7v!Ho46=AAPU(v&paYSns$sq%_*?AxYGlJh>8=cM$`lUy6ZF;TacYq={*(R#{UJ?;328=xn0FH-rZ<A57@Z`nkZ?&&oT!lE?gy9mi50s9s(g5R`mdEJy+TFwL?HqOggJnrJMXt7**4+T5Zxjm0RPZEhXhLkAj3(!G%iujPp$)@sP`XdI5UT!KZ$A?-ozA4{c+HVMl-M2AkR2Yq8dJ9s3)QD_$s_OVo$_Ok6L3N^m{>oco8+Ogz7o;g%*)Lv)`QXZg0!>8*p^ArA!!=VMVdGFiBubh4~^Hr+o%)hwmmCZc1h!Y9$wV1#TS;wo9uDSFzHIg@5$3@V6IoXlZDdu6#p<iROMJXWVNTPzK9ZjZs;Q4)C0&ftc<08DSh@Cp<N%99sf0rh@^0Voj3xLKD81)>FS-BnP?wAkuoVSe3B2T(iA`@IQ%%{?0N0ZFp+i`{=j$APDaUE!c)q}i4S?BWv%P39u^J_)!S;=C2GrhnGHOuAM{yF3XC@(HurWQ<Gi0@28%CO4wd;Mf(7z5{Gb2%DZezod4Z3F3SpuTMNDCuhy|7^TJq`+v1W%=JrMMeHzSdHWRpPu4_St0M-PMPkit{x1d2U#|rW*!%_zV&$p$v-^}8wp0t;+lgf$XaQ>9imf)OMUM6NEF$0x&iFO>7{;wN9+Ii#@XJT{d2Mz)7&J5q<b0q8g|xF0^+tfe+7$HILcT}dFpaamTmNs?<qOP127_ug#h*H^Pitd>D7AFzi>`hChEOiC_OV<^<ZE@ULfKChgqDUwm^!IQ7&1m_-f;Itf*#;wD&P;=li-nMevU*#vN#iEDXYN4%t$=@Yz`lsX8eEQkH3tN4yg~&)7W5I<#Yap7qn(lm@uPODh8~^MFQpU_%!JM!%2RpU@!1lI<uc9yVWD+43H}6M$lIHQV40UBz<C4m|jV7A*o4t&+t71+E_w+kWZ_!iOWQW+kK>FScT8%Pf)@pdsxe_S~VMzu886;r`N(k*R44|8ztciu@;O?!v^I4%<2GLeUFm~D9ExXq&m2M>FDuX#LSlBP0r1s$%FlmRp#7U9=go=q9pkjY=ho`+Wob+7bF0f+nR%WCKe2V>Ki2CDX9`-^7A9m=T-m424M~fw}V8$lgX@#2u33awonM@1Qvp#ZCA9Iw&D4i5*VMbAGiX+4Oe9)(_BjFryyl&kgOuWB&uZ0K=JAiO3RLSut_d)Q-c1uOFP4FyMfcpMB1+ba--(=FIW)zMg#7q2puTN<V~sr=V3UDtT5`npcjZu@{lBd<2r18Y>l*m7J%bC2WwAMO+1Nhcoc)<E=x8(tp$uPH|XBZ?0g+=0ooyZv8N){_yD%?a#4VE8ABt@1~tOOl=1t|mCC{<4qcLU&|`y!MmnZ!zyFO6z@P=(aw}f9KhZQM^-13SPDWwLaAJ#ZMAkz$5z4GKrZBbu@QM2OA(8`V5Fylk+CVrK>yYbd*69^^Otgf>@0lP<{^yx+B>-ca)^q3E?z4TaK~$ePZwtp@*%~BQw==EVB<d?T6mXKOH2{bd`e0&}4E8eWba7NLH+Ur+!-XC&t2`+~^CDYYT{g;;&#zfccZPK{(l)cN#u}n8qT)H3u0jtWaLIez8&CPXY^=~zr&{u$sC(@w(UQzwQe9Bw`-^0qD?1>CHKbQCJ3c80a(-CMcZ%kMV{lM?_jC(ylb|J;k^A}X*_5`E52G@rhOH{tyLwcn$v{e<S6zIvhEqCOc0dTJKle1p@vuQU(HQLMpNZSzSnP(IqcF1L2~RQS9^)^Npz7Ru55ZHZAp(vuV$sz5+b?p;g1GORn02)dzGrPKVXSuVWJ^%kQU~}y2mXUVo{LvGO-R)GFP>*dGS*{BM=y)Oa)%TS7$7p86er;I_W&_Mc)`&Me5t;rff9jqvc++P-gWW9;tRb-NyyP6>i~nKo;jY)Jq-1Bs7EtJMb+colsU02KP)FFGE4}vqeL2#=R*2U-*aY6<QWdc4z!2@d4#N=5eq9Po<j~t*rFAQ044HOpb2{`u~T`=D%~YJ6eZCwnTU>8n8`KK&om|NCnv91XB#a~@VGq{RwUjuEZ7{17bR%8&^e%ewacZaVHEH~go$S-A{*m#7{)tgCCEn^*X=L|cD*$+!B<dNX#^>tidN|W)kwe_(;jJ4EVR{vb$Q+6oZ{eNaYF%+Nc^ti;HW!js#dO^`D}!ep^W<eUy^*iaB47Meexwq{VNgoiM)df3odkJ2>M+5L#B%gmdTAGiXxG@Z0>}K1E(_1lSM@F{)rbkc|kV5c%vWlz!1fsy&8x|)qsjYimhLDl5A%uqa{FUkgq3AQ7{)HD1u5bqF$+CvkZ|!%a9%nAmmb{dQ$VSz!LtqinG*}FLRH>`pNyvIfM7bZ|q5IE*DQDu#L|PO-1+bcrag31Ys_E-pMAAJ7$eOxFWMLCF_K}7jqEL+Usu&=EA~)xN9rV>(+vg_FbO=Rc@MMNYX<yzYBf90Y+Cs%qJNxN|#<w{r7>$WOR2JDizZp{h!U2pG88l(<6#AcIq^0lF*^Qa=v>DyD>$h045(cejkm?+scR)y?GH2efq_tE^r~5h|sMmH*98Hhz4}HRWH1;EYxH-lMK!{P;-QE?S!Lu+DLIiZZ?2AfVxR8k7V<wt%eb~pJlJW#h+@QMcq<)^=OX3A{zReUCj=+AAXj<6eJ|yNmG)~b78T(MQh@)G`pUg*nDcU&TVhIMT(HHM5sX8%^;JaQ!Q#qjUXJ?oknbco<%#gvmABFtQk~ml;ioRb?&Bc<KS^3x9e@5szQ6<fGKyZL|R1YLykDK2eT+}CwmA+@Sk|oJC0?@8>2emxq#7Gis5^ihK1NAiioD<MEou)JMe9p&Vm3CXKc|CS!!AJm=G2h$QCDc-QgSZnNv~05MRT?8tuqy?V6H_{~S|ulSqSJ$q2^Mssb{k)>~qJRBLL`cMv)8b5Qg|=Xro?;bePO9&S(}93gNPz$Lz5j#MF)`GSmqX!ROBOO73UI?u5n1{)HAeulZCKzG41`gDs?xYyoXPHfjcqs~g6_HYtxV3qADaZs=-mXpS-r;dSpt8!0t?+${<u~mgeZ81mDBADKHN%I_K?NT1x?Bf{h2-nP`k^tRZb-bZwhXt?V$}{Sh9psV+F7GJv4>4KI|4@mv0$LI`xnuf)Rv4azkD{_Am4@)O5?yZ1SywzhI7+TLG~Le_4Ue<THQSh*%UW#mm?dPg8-BSW&WM>Ye-+MCm8<}b%lJ#{5jYVRFf0hl3l1MpHA1YJIH`I#_y+?-?70oA1#%1&sINA5cHGg-{wL~*n!<=EE@8mI`e*5`S(?h<3PueTGfos4vmmReXd}#^zzY44r-@}G>d4_#ag0RmHU7?2IF`vF6sjM+M<5SN$4MmWS9AR$&Q-@=_u~zD1>GFT!I2?MgU$0=Tg_UTgotBptCN`<d`->T6KkHb5XI}PgYAOt<N%z8gQhR9xBGKn%FFoW(0W&i7Y1O66s0F|&K&Q!uXO>A_@9lJ;w&(Ov0fMu^1W&1LA_{{1%c8vSQi;yEMW1{g_$QbN>K$BV4S|uGty@;&ElW;GJ<40Djm((lc3g*-K!xemL7p+i1nL$dcuyWcZQNUP;Ofe$GDo>1#v#`j*1;?=%tTX)*Kd@q@XmLH}Jo;gNsNZ=x)f<{(vLu3mp@}Pp2a0uNU_Ab0-QzdsCiq_n&$Dt5%KHwaEAivA+$2>2Eie@BTWY7_rS<B))z3VYP1XB)t)rqyCG&_{l`vT`UdCh|$G-Usq2#6(k6QAp`L@70UXe?(7hH0R(WPjV`&|r5UjHn1eo#HA)iP{SZ|%nE?tvEocIxy=0vJf7%K*QvY_i5?ZobR>)0yh0uu}bQc_TnW>ZV8IOr{suXp`QeC9jzRoerH!?uTu+h7N!dWKy;nq;eTW@CmLrxItP$Q!b2a4eHPU#`KBQt8mfpeBd{Be{H$nC=cI&D8#T9oOW{dBRPT=#D`+FhB8Glc$i%ewJuak1Y|9h?0=(pi)J=se$K5L#eh=%r$%K&x_j$;QQ2C6)z@%BzS)7G>kZKooifN6l7t)~N9fAI-y-t?xcuY`fR)$Uc4Edu0!Wkj(ak%xqoLptwm-@`%;44^8BtP2b1V<XpkbWl@RN9!Ikjh31UC6)8RJ$G3Z@I9VwkIkJnpE(3y=YEtS_gGxpBYQK6G2k}QTysx^()(JB%CX<~dfY;9#35(mYFq5k-ppKsb767)-)JyXTQsD)8;AUlRkF<NPGd!$V^w1m#v-k7Cfm07XYi9@(`NW)BHj6?0%0jq1jd7>Uje7s`<9@}Z5r__YGf*GSO`fQ8u4+;7?-b5)!id>bDj<lLGBNU4ZL|ix$pyCt&tFP~2*BJ}aga(%?ZzPKa{$2dupa}(bpvo)!9Q$KFeLV%+~1+ROC*+e02)M7xke7~Wp-`%zi^*q8<<Q3>%FJ8(}EO^1y9yE=q{OlH3y!~v{n^#m93^jgQNEP#FZ*v1#3W(>y!@!`BltroIQ7KC1c2u0-KnkWEcg)f4D9^{mH^GE_-tmeJ*e&0>4NqmjbRBS-eP0JZQt7WqrAp3y@*Tgsl}N%;-53gIN4n3z`AfX;M8rkSO=d7?b!UH46+vtj}2TL4~I!<CkGr6#DJcjK)~Rx!0Roxz8UZQdsXVz(EF;@lrFO#%_R`m<vV74=SvgXgfvs>g?rWi<7n%154;)_6KQ`{TCY&Z@qEJzk$fHNRV=yq**wGuM?{0GoYsjuhWTThG8Qt7kYa|#9PhtnO+0ak(djH-Nd3J`31qSmZ~HOL@Kxc9fWG=J3Mdwk~v-ym!#4R=_40&VD`ZEl<9a>`CrUz;|Y?*W|a{#iYEcQ4{_CM>8knOMZ5$<bUX5##@FZPn07kLT%M8VpbgiIIAtRkAdCBu0Ms({v`Z1Lgyk)ruM;I6nR;CcmnCvDL_X%)Ty|aQUE<n*VrwXjWKyH(6_zQ38zT-AElyzHIx~E{yUzh0i2hSm4LtBF_RCXca(S-ezAxUulJWzwNa1Smk3%0}Q5z<etwE@+bCnC6YQtvZ0qP_+M0iSTJlR=ZR>KSoulh!~ig$y3)gO@FPt`GcW}M5*z8ZHT(#^PLvJATpNT>GcrGz8%J4BufRnFIRuK<SGs490wX<!(9it`V;#QhqI$Xv=zAW$Z>!lPUI+eL&-CpY6dZy}MkGXcl^Un_XkPPR4ReJ9LOk!Nvn<g0ZFNtlO<1u5sm6slvRr)utTTR<N1mD-6KyBIbAL$)gSuLogG_67iJLQ%zMvjnZiyWVKGOoTbr?)Fx_$0(7a#%k)PV0jUOhNBIDoCZAH1tWzJeY{J1!wqKPC?!00WUp8~qdhU090J<cAM-^5Okn^<rI0*!OgL6Cute?(^=~+r%O(zz_6@KVIz4J1Mm!KU*u%2)#mwOLTE`8A3?lCX)z!((F#x8!!7w-t=Fs%PFuo|Gjp}nwKVA3(lHhMVN!>)DO?^6H7y`y`J8oc#A}V$Qbi-{#>)~FKB6c6gT<1Ao9%%gz3Z18{Z#}EM6`m*o1^l)D)F@CpfaLK62aXn7_LxI)bt-e_#M-KIn8x2K{cfrr+ma7GW0Z@=nUxOQYaGF5elq7`DY8klK;Y3DvNbJUb*e(YhZMj2hc|_`w^bJ%dz08|e<)kq@&1N*Y3_%7fHD=$MhD0cMo}AZKun#pje!BwQ!FGI;mnzw^G%Ayfm&g}d-q4e^-g?f1iiwIQgGJug5#cR@af>=l&&)**oIY~<j(gY8rvwi#hsAUeN;1HWqP<QudPhEqjz4f-!cFw<@ekv)f1egzae1(FcnxVi#ShA<E`}wGQnt+sXfDmx{go(g^Bhh{G#uzsGuLJoHw^*iUi$F7e$B#t{Npy*lSm@t_N#5=Iuh3<^$ae3fJ>q+}(iPEVAUAw%q+Nvl?GbU#Y7RCELjYwb{K#22-pH1P9VlHDYtjN^BYZN+NsaXJrkd9vg00@Ky9l8i$$f&wfg=cr*NTGbtE1%H3=Uwp4~nCU0^Nc{8i(EeG!BaDS<~n&hYVs=~>loZDY{=J~FoPAR!~0D2(Zr30)4P0)xpsBHjwB|1)pbXDI!0qlI={r<Z>x>^I4oMuGmRit*gH!~q#FVxjrAT>kr=|o2&dJ<zqkfYkgv~3d3`QX`MrT_bq7!w9%vdKeEFw0d7g#3R<Z9HRoNP6Vg5=$&esWI%(OkB}|VQU~ay$x|mA!pE}rG1aX$$bgGCf1ddPZ3%7rq_Qmi&0?LDerKd5eVc#!b9Pb><7Ue+_;>OS0CR9M_HWqQp@q(>G0N!O9*@P8?POaLNY3t7BuMdH|&lu-8{m@`rNGO1*bm43-GgJMM|g75{Z`~+D*0t?L8W1U96)cYKR$@K3sm3(bO|<fe)f(Q}H^h9v4pVl;{)a2dtL(&#1FrO7Gm2sS@zd>9{t0$C(5P%~|uMn-8+leiWMRb{#{E2$G{iS$vz-uqC7+QbF-!73C3_C(NW}N=MUnfjJwJK3|mISbO7@?SO)yMmt<&&6e5O`2&c@u;4ngd>7+eK2(fdVHC!sA~9U2joUh%jUDOHqgduFgujexN;T13;ElO+oo24hFnI1jc)vc%ZS>JSa9|$~tg4Fi7!>YVnUj0u8RhR_(9s7FT_JYuOwGODdqS1^#cJA$b4F!DQ!FK{n5;dbWyM}x=&E=3KaxXIF-|qW)SOc84!fM8W-VYws~*Ga6`cnLzxVr|Kw7hE0mj>Oj5srA8E|5E^x#C7Xu$h#YU~Y=MtbJnO7Y4<e?GY8jFx0!V^>#D`)Pt<3K93<xVU$O7mcBdS_0@32A-9_6INP-)XJry?$KjfT$O_+@!ohk(r1^~-9CAF|8|?B(wKNNY<=euk<HJO=yHl#z3YNVQX_ku-Wx=rBR3KcnOc3|ybRPG-&r5vW-S+tm2iq8SdSyC^McHd=22jGw$ta+4NA{WqwjzfqkG?XymEX-PR9^c71`ivT&&4=o9E$)Od3QVlTj!~C|SC+#8z}d;FwLyTZENZFN0A)kIKvpbrv);l5HfUErI0baiZ)&ToUaJgbQQtRuY9&E@|Qd6`TSgLTTbzx_q6{-me|w&ixS-EGlpH)VRv>?eKafUvI@2s|axZhH07pt7Y?HR}+X0SHz5=H(wRZ`dN^g-(cJg064b%xi!9N>{x(^btCnr@R*KM*fpJ@FO>-*<RH#Q(0^fOrEfS9#m1$1_PlEY-@6w$E}A?4YOWrcaT0L5Q6O1G&dKfCrgk<q)o6cB>fJYVhg_mSUUv;hP`20@cgfnYLircBZDQpa(r>m-0E)Oku*Kxmd3l>g;+Vb)M>$!eYHZ6z!+pj%p-t1;wp9SqW8txrKllw;N!c`N9Nsp9Pja~b;aAxH9GT4-^7nC1CCoP5og*7^;*}u=YkHD?9=7_#Jlm`=r0&d8fB!gzS2VPhtwV6_5g?i>@*{3WhM#s5#FLZKq1v3Y$7k+xa%zHlmWYFDjQRLW8ax;LDZJ#qo>Kh3PuvAXLKB^j3e68@u@br2^?N7x%kunZ2VQeAJ?!sR9YmzbX89Z>%7m=3e=-`R_b$hq_vF@Af<|d0>>4#wY2?z*N;%Vdh~VKI`39T7o?RX9WG&_jfO2Hkh^~6Ym*Ld$%pC&jrHFI7?PtC}Wmw|1A28bDo2T7irqM1qvVc^SE+TUOE?GmlDwd$&w!A~i09YF{db&E}IZyE6aI@A&K11DPfY-r{#U#p!(h~sV*^+WR_GqM_&-L7Ycn%CMKs=3$8_gsU<=Vl}X1}^Di}9e>hvi7$pngzx3r5hBi3g`q-+lnr`XCHb9JLw8-f&gyJ=Hf+=;AaS54audP(ax|c|-gp=6BbtVzzG8vB~_fxp$bLes-N9ayA;_f@&}ly;aK`JVJ;E>+BA%HzL}3f1#$z&f(7@uHVI1jCK@e&RTFt`QIrt_&eXXT_u`^PvJ1qd75Q4+Zo49gI3OkHnuL?u2yWwKlRw$Mh-)I&!{k7GeR3_(nq<5#bybAN8oH?2!TuKA)+C#dyqMM_}HLxl0R#oGsfkiqXw8cHz(a3i79nRp#1lVSZ+F%#Dg(FoZ1hf_N@CHiae^jMX%Bf)(}aM;V%w!4h8D0E@36I3l@BJ7nB+X5j(vjW~mrkEAHawvbfCy=7==e7mF8sTyUc%6Yh1a5%Pai3rs^|Nv+F=-^+z>*m*o+zBDJGSIalp4*^<4Jl&y+3B8*9Xd>m;y~&d?JmrcV`P_8D(tOe6Ez3+7Tuz9o0^gV?cW9(Z)-9LvmT-K3tW`EiRInINf|91rfs=~{xC8jgn)KXKM~kSAX~<g#`^lV@rgdpNdsn#{IMbauVy@DJrfWlv1a9dT<2@!Sh0#XP>hKr-uNv{LK(OGp>(3DK!V%GV66*AeG5{eXWlEqZT(y&)^RQpYqEUre`-UJ?EpYJA=?g^XP<c|K%LcYpDY58Ni0jT|_F>VlsreRV-|5l}F`~pu$M?t^2(autlN-FV6juu!(=^L{zaGQaXq5#a*9cPJONPt+--|Z@Wl80_a&JP+kRj~Rk@FBG%`#X}7ftY>>RBy`pz_(>#~Vfj36NXD1YPiL`Cw=Cl>LgsMw7RUVK;B}a)^TmC}vnqk~ovWidd-^9g(&G!H4jq4W*2cQ|T|`O5lLM0|%^lvP3jih(%cmZ@IfN6MpQI;~0#uL>UOk6V03ZxZps-j~@j$u}w-@)VmG}G}(0sUvL4gr%denlr575%9myBHXZWQj>4$Mu8}jfUVx}<Tc1|*bbfQ1J4%=`%?&xrfP6MO^|z#?pKr4@oHjH;3D{%M7T*Vd9KZnF=Gez!5v-6MCN>26WRIghrrgRZOqHGX{g`**WSIv9!gy};V%P%J;YqF1B3G{+1smS0R}>{8k^n|kb>QiyKPg!cnfoWM8szZjfE;cYA6yd9v7L>;KUy8UZ;WfuKJk43dwk8H8FZ147@^-)sH}Lu=Q;BC*x#Uf7+;syPt7_&tI=qGI=*!#ZUap@z|Hz;_pb1c_iNNm;T^lpGnbwf;GIx^KdrPCNm&^E;L9tBv^&WFm3RtwJE|$^mA!LAq_59FQ(1GuQ=RX?wBo?6%R!U9gen4{rfh4)w-4<4$Eo9Y2@{!3op~cpAe{qO);m-P<69Dv8=?dTuLqUUVV{5a1okJ4h2kU2eGdhAr#u{EN*4k3#H2?r!ZTn?>U~LQ8<kwqWLoft22S6D8|#AOIm{p51Wjp+j$e6o1rthfrV>kmM(mc-&}FZ8URjx^x8P@464uA_bhK^?lVQpbxB^$q&LA?#B;azi-@D?+cXm^)$J}NdU<NX0<$C8}ga~-{%Ft7MlXBN^+}tNP^#T<Kigvx+kd36SQvDoz@GtgIEAj$B>laIp>^%(o(}0@D7+%K{%JlmTQ}lBWr^NiT0!roBE%n-f8xXAGQs$Ns99|XDMkZE(E5id^8xi$v3+>4WA!ExjYX6`x3Ux|In5!0l2!aRyfC6b^QEe_NEu{j+j{Jd~CSMkCNJ53LRP~pctvMIot^_h8sj0m%84T2fl1IWDvWcw6nl%dkId$z0I+$3855!_c$anFGOD?cV=TEQmKWTQmAcYOvofv#ddmzBxp$NH_N1E2cuv7fuagsu#PI*Tk3ZAus7$Q$p1nG{VWo_H%(Z`sAacWyuHeg5W(?8Ka>)?UxvL(EytIp0mKwpBMIjggYd)q!IwPa7Rouk{8Y(ROZiXnn0YZDB9j0jU{zRDUg)2>_{yV`lYaUha0%TnffVgbBk_Q+5<r(X_?!e{~FVb}pQbX;|aT5mMP!Y$54`itVlBMJ7xcH@yB=l8Va-mtpY?z+iQ;0SFxpuol_%4}Bm%J2g!S49u1C|VPoX;@x}z3LX}Vo~1plC~TJkhqO>OQgKHFZhP^M&?p>A8j>$q-jHBaq-S~<t!R-%CgwH08%`dQpzGw-_ZEUg(?Aji<8p4)hf(fpo<aew9Ik$DQoUGStB3_{1a|Fhwj~wq%>93SW)+SvSR|h50b+0%pK*|A<zF3vquk1c>awwr^Kkw#v5>qz|pg{{f~Z%{!4kRK7;&<iE%(skYuIFpC>XG*9)Im#LOm$d!gA-$|W|J6q$e(9Xpp{If2jxPF}JvQ^VOs(PIW~3QP79E9#{sK&MWOu{RJiHD8Bqj3SehktSz@XR#qwe8U-;b0_1z$7Fb}GIGvMm2xx>!VY%wGDlOfhkS`pnGF*~#=8LrUqR8F03D<4cp}mHL~rhhPCX<_W*w?h=UN1-b>$Te0XF{?3=GWHr^(%fG`ANJm?Z>N!Kp4PFQ{{cgW4ha3QXm(#xdTZJtBRc53&hh23E)qW87~rekHTRU7xZY*oLquefpGh164hvQ*enHbr~d4q3p$MVrNxY*J+5rxzZJ6&@6rDP3E9{d5zxbMC8rKo5v4ZYiZ^*Z0_lD^ypa{P9_RD-U#HPP)HzYxzww}!NIkZT1rT*-(QvsiYQu_A`-b|#Dt}#x`&=fg`&XOfbsl4PJ=OfB1xSKpxQVXJv#Bh&uXevRARrTSWdrlQ+MK7z`_G?22Y(BZgR@q^;$s>USz(laY}HYY6=Zq3<io>d{63CLLBW51Qn17u7n+^$V)>-#<>(Rek%M|0`h_v7jEa1wQ=+`F^fCCb{CL~WO;s&kkhMok?NY=Q0)Y4VTrZ9R2dDjRJe)Zz8Q4HPP>lWz?nYa)7%QNn!4NbH;%WfyGPm`)tJmeRf{&6nil0DoVsqRh%QICrUEmZBZZhD!%%D;G^B!S*Z<(+i|?+|XGdjLwRcb0h$OFHnFPkGrWSEfrkjuiJ-v_I<HSo9&W@48UTV$prC97sF|%KatBm@H!zq(-YXs0g_5^^A5A&tE5~64beSqfNrrYJ0!X?c+7kd4Gq->lQM85sXsO&wC!enFg-&K*q7TrCJQY;b}eB0L>{2m4keGLKKp9Z`zhVR}?RX|#)MrNVP=)mbSpa$Rx!*D$ao@?6v=-Nh=#48x`W6llSqL&<9yCPB}hdq?RKrGhLXOewSrKDQFV|H7K)0Y~!lkYn<8**8uKcus2dHu;~p?FAQ4nxx*i6#zCkucU7`n-~PYDZS`ehDa&aOVU-SU>OGlZCXi!C=V`xy>Bun7qFfDQ{X|yd_zcZ!;PFyjF(N$>4LtvP`Xsq^cK^&(g?fvEL^8Vv~ebMyI6nC+>V@!bl+s6&bs|W(vT_cnL^Vk#EDP3m)vISY#zx283qx9N+%WyLe&RSRmFU%0TG;#{}rX)6BbH)FS#RcCv3a<fLao81#}2c~0ajA<u=&r8{Ji%d0;WN6T@5F0IrGIqG3H{$7mGQWl6x3j4>wI5jdU&ZU1IF0u3`-RD&=cH<H&1@+?j7w%IzKGK(_+8SbMKfoll5~IrR-ohQC)3n|2arEY?0{~ioJ7W(&&YwlE@Mgmb#Hn{r^0lNp>r!}6EGKVi5g3QjKZ!d5W8Rl;gC%tz*1%L12db~DjzRCxt9Hw?c1wz|;g`ihwJ%V=mr?)S>2z!yUjVLGAR2CD#j-90&8l$#kJDD=t^47btbV;NRz?*T@%V?P(IU*CoTTrWz&?o=(e2`?kgny4RJZbySK$1<m?1Tp5^)Q%L7et9Te(FQ+MaXsmBNNSM}>_9!e8n_LCHLU$l(q07LIysx|o1A_gOl&LJX^(C=ac?^Z$zxs2ihtjrp$6w2;7>V7IgN7qdFNKNs#2fmKp}t}2YcN*jpT^-%y**PG)A4ObQIHC^hNlI#ul;1FS9(lX5yK4W1isGfNnXQ~DYbq-s3>@hyF&3+PHAIw$R#!rocgiRS9_D5w7UFlS%;{P8_A)(!LK=(AGMnA@m`}to{s~MPU?Asq^os%6}_s$<WU%yRXzioFaJ9siE|3`ZqcMuMNW`Z6zd12Y?YOFY2SGeG?L1YPu&lU<24Cj5v2?#h?BS7o;1=YmRMNVM$Gj>}xX$CR<rW12GG0Gob$}1kcX=ZJn!R`jl_T7-|j*@a0<=v#6QLFjr#)(Bn7IhK@rke29O@lU)9|EIBMBlT9VPS1fv1u?o4Vu7CJ*7v}stk?B3W<5x$4JqI{957S!d1$BkGc#Dg^s4DWk}=i^v9fG{<737y(Ks7xE+ugZveZ!-#G49z5mT-hp0nltVXHva_Emp89!EN{BZM<`Hn78#W>%vf-Op=;K4Gt<hiqZn_iTf8&O!&AZ2fRt~4EI^C&x>drc83nnMLM(Ixl=t4?w>TP~}{SBOtl5qCL@Mq#b7Wve!n;6zy4M$yu^f#5jn1~?W*yE&|nQpFI0<jVTG8C*W`Ed%u3;#4O!F)kj$)E#ZLWb~8P-10q;>0uUW1weFAF*^n2c(c^Czo%^lU@YWAjQ=qdTK@zx*TD}pk~8r>rxxgHo|#+x0&iGh$HkU1!GfJAJgkKwfZj<g6#5mHCPShspd(t>o-*i$eiDZjfj+mLLY+o5tjdoGno2#O_abN%9L+o&_&k?7K+1eeTPsI*ll@K@=n^5jPxirT4kFS?041khf!sq>b7jx`ORdSblb1FQWPT?<2Ki&~#GYuk;z=fU|LMvR+plg?`wk@mYA@Ejk1N2{Y6$*bgQ&^>V6+tN2Ts{;4e_NH#NX9@$LDh)mmIaAn>KnCA)`?<Ia>*gC*?a;u%I%J%jlF3Ma|R6gJj`~0@Ab8G{rYXK*psuq$R(_SiyZd=gpTRxboG$Ga4^CY0td@_;+nxqKM7M8S}w$fNXB_<7G2BLtGgg-rl>cM|7(ljEY!BJw`ppFH>o)V>J+qMY#EJI8Ap(+Emn<{m?!T|7);_K;h7g%hCj2FD}^fVhFW@bp(3_?VrVXz4eQdF1x}s5VFhPvLRn11sZ60Fi3uDPXg?8MNpQlpV`z`a%VonVOYR$b%X(rxl4y#gj-faQ|Q!0e!(|v$e>hsf%R0gh}@-a!4569nG*RE4otbg{%j78H6lra_b9S2m_4u%4vJ4wwQ-eGhx^h6?g_KZ?o~SBqxwwBwO4pAj!6F;KLX&W$bqgnD3m1X*3mQgi4PMZWGH9EfwC@vpuNNI+WEgslN}hC>PG4TN$8?NIzfi`R5Q8Tbzi&le=&g6Y$^7lt7+QkPEx}6EPYM|4cBFezf<q;?HG);TftpgP{gSL6m0O&>nJS~XtXoGWpYc`H#GAxnw&#2M<W=08FRcr1H9U_&9~%bw$~s;JTdC{L2WU=|CG=TGz{LpfCpj;kOMIhV$m5GSc3+ptL<K~+?QfVQPF)_xrALzI5jp(2YGI+<3}w@ACFyo*^lQriYWeWZq39xAE|Kz)3UTSVk2p27+&gPQ=kVs;j#^D^G7IA0x(9f$;n`b60=_|3@o{?SbaIVer*^b<g>_%*IGV6vO+!6lCMK4+EWqRA8V<@*n0qHC};+(l9L7Iwi@PXu1b=}=Vo`k4VNIGj%Q>JK8Q;Zc}Xf+rH|ufO;7)B{wFHM){`07ydmp(DDZ6lt@!}CAWT{w#9fDCrqU+J1zJf!+ZM$n!vr&~;fbmj;hDB*EwLm?brvCj&F+H>jjo`OcH*;=>H*+kXP&cxmO(6t!}wc89K(m+DTlS0w!C#3*a%knoxF-33@jMx`9##jA1Gm1t;wdFn1AR!k4?2MU1koCd{$$ua!j|^=g9?0voUD$K)7!+1>UK-yGugU%j=?%d@;_y>)y!4Oh%G>(YQMi*^%I7?TGOON-Lq7TOyv}ac{Wo)fDFYf*f+o-Pait8Sq=-uH(ZU<ELdUvDz6OJ$6Hm92dSVvC(kr&oL;!Vj{&`+zC+q{4nCw+oiW6RZUEqy?a@A6#erw6;ZE&{;V0#kGEsHZXJ<(ukYLm(ngNj=3xB0{&-btpnBWL5&F8!cpkVF$TwEfz8z^c)+%$%!5w%1L{RhkDjWL-%pjDgEdR4MoK47C&2;Mt3z$J%uq|H&GlynSpWwgfR+@h+y%$wk%H5a2x6U07<J)OA3;ID0-!Vk8T&qmtlmZe{FFi4F;MOk!{p=(+#d7>rCEqOBnn>XXoByva3l;u`fZ}4vAuj6JYa;+$l}Ei7&*xd1I+`;Hnlq0m)D?2^0BJ5-kg1p<szR<R<bN(;&7o)uLCu-+dATBz1f3a$&?koBFc?H)N-6IM#h*L}CXBp-odm+ktnm*+R1JAhijG?-ASN07SUwzQI_Pv7P(5u1Y6&3<7gQcg+GHZ9Uz}7Eq@IuO+_pLx^+#MpR*%AJ?Jv4jTR{SDRpw$k+!EVpPaoZHy2S=-aFvP--HO#&?0ux<JD_4qo1UX{$(Qlb0u4T{*jvka5;{B-2;;yhA*<bd@w=oWV#4U>r~DBO{v=3)cFsFnBIap8zw<a38rUktxj_+EgA<J-a{MenwsBCi57BnQe1s)!!=Q-Twfm6A4KrUw5I>J?kO3&@-W3A<88iA*Rj4Ov34d`HCI^(^G<uRG^Ab|^r#HS%nUP?&@JjdHAw}Q|+<80k9Y&XP=~gx^D0U$;ZPkb!8K=yP7aG#oR|TYy`70|?qP<f}-+enD$bC{12`q$j-YOX)qECj1qK!p*+dH}@a_1f@&Uc7=nIB^;&LEtsF$4HM-)7;8>KJ5_Nz;%n5=EbeA&Zt60Cl#`jtJ+L#xN{Q%CtT@_rI6Hm`Cw%aL87Mrs;=&tpnG}3AEZL>_N3FsK6M%Ei1?@T~)t#Z*ft=;!6*9Xg@Z!K=*i~8~aLV4^)jW=tv}NC?#Ns{_;6LNvYvPFKe(Qj`=ToyGDrHicXd}1X)1l^v02>tqJlt$;&|SoWD7ZRmVkzcJ8xAAX{0m81#L@atwkFMfN3N@oaVcqsv06=kP;nncU3jn<<)Cku=jmzn%F47(o|i8lZ@@?$C>I72FMyjV@dqW#7W+_v^AXI!jgcbJXoqG`Sp8Dl@pAo={=k<2`H~WxN-!fIfD;p#{KpFJ8V5h)Z9NhkOpOc6uH1qjO$<CtRVDlaza3GpI>@-u@1`JhAju!45%;u7KVnB#pWiH1;uYZs>nLr3O<H20{)E&VkXeG>EUYlTDEUoG^mxu96&aEiH1VpxypD@T9!Jpzp|YJCb~$_V?o{QTk-%qtb8Q@-x;%(TrmBadD|}Zl}GTEAVf^Sl^9l>mHz!^2;>-)dixQVt=VIx(U|}f2TK$dnpMt5o{hLWq#&Ft2?C+tWqdN)7Au>ro9k73Cl0?%e)anr9fv}@YK`(&}aa-F(!@Xk|hI?e1=I4oRAypf$tf(+LjLt;W;bfuSsC9DGTU-rxTL=ivbFq!p{JhN1(-Yp`r27y@B$xXfdb;Ih^%`FP9b@3#$-s`y_i8p-3P+WG@npRM3qAyHR!Fa1xB(jN@7creZ?JDt`apm-+#nw4;8op5-EKDufIq>c9BDtZ2>Wo@Bqjs9;Hjn^<<L2R7Z89PD(-lX`0PiKzY8G<pP;GE1u;Uft)UgGsCGRDUD4L<%?Q;NJvsWKLx)BaLODCMu~70y$OC8D-~GEs)uWgW2Vo5$f+OWutR1nKvY&$xhZ=Zah<-!QB?T;>;_GpKs_I;0lxGL574w$l~J+o_v<h;yETWmJ02a;T(#4Js9mHONQg6N<%bDoUv{PH@?07wD^#a`1G#46Bb5ox1Uri1rXj@B}SQC2=8h29}lsF;W`Ea_O=~miv1_>0C}+1*#E(au4V9}46h%4aeCTHz>kc|NIj$(cQ|Uq+s9>M@Sq?)p#4U;kkuD)#wmlsI*n}Y+t7SkY4S~-^kc<gkMiO~TRS1rA)Ur4ycX~@iC}PWJ$hr4NKijrD>K|bUnHs_d$nL$p|`D6ogVJtWu)&yC2mqpthap+uLg>Xef8uya|4&K1{&jXC1I{CiH9y=^mI(#-KS;wq>?oN0M5I(t<6&4<+=X09uY0+2D&N|r17x7gI~Qw$K7xD-p5r23=+7;cm1_AVUrmqo<ol)rt{wd%QV*YB`)n^y=N7Lv>X{4!L={cdkL{jmsx?JQ3#}(uZ{!&2j<_0%$5-2+}0>OA(bOA2c>`q+eNoMvTUtZ*3v2b)~a)5-p=$O%k9)uaa@RZFuZ=nH^NWRR*JZWE(Mlp!6ViSKHXn&o;l##h&Phu1}NnzEBOM3VpdOV(tE7pelzx;3N#%qEu28N`>l8%HPg{zwEKU}9WNGh;SRppW#n(|xy)(JRF&Q~iYU}<*=|^#KUfAqxW%j@YW7YXV;IDXLf?b`-awvn*iUg0%)z*=G}>1S(|SN-Nl<)cCMiD)q3aCWo#JY5LHWBJgKZ!vFUNbbm?+FK2|jN2m{sd2Q#=)gvfym!vlPvY!dk{VZhUswbh3BH{7!9-G}A78qix<oY<^s7!^{Ei-3)<=#-&#tQ{tde`@F0ta>NVz8D1ch7Try^4WQVmUT9B4=&$xtyyw;)$knsf@+R>&eu;9wP~=X=9NLMfodcWG3uIJm@_}>dxse5J6|+<)D+PV{DAu6FpC{XdKciiep##u0dh(tu?1dfd&BQXMptZ4f_ukCam<;u1oqq&`X^y+^;vA!wz7P=;KXf7d__(de9&D(J47h22X4bQrF=!c*ONvgN;&9N=KNbk~3xURX;=lA3k$=_|zJ)K!|C0<9MBNL$>?XofN9(17EY9qqJiQy^5Do5vJuz(J_~m8Q(tmb=#7tnM)QB_F6?<mFrR`v~0FgdzTL}IKw8Fl!EeDq}+i{9|#KBr#TjH!Vu|-(jCIZ9k-ps94gHbu!rgjpQzU}p9qu(*YM8$%XOYr2xnR?#B@MBjKGeMD9h7Kbe4dASGIrl-4O8Q<>#e`Jdj-23k?9sw>-3n+9@2xDl*f7^1?`T@&A86x41wm-Ic72wPiQZ<Qps%mHa~%qJjzx7B&5en47cD;vxysp4LP2U}819-yLEaq>ZArK%4&Q(iF34#|P*_&xmOV{y3czC3nXvpYlvDCX{26827@vc|xl}rJu_<Tl2~x0-S@uTho<~_O^x1zLQJxYMKEA*j{I`vjNJCnX?{TI&s9n)B*2HBmBuYC<{r8<ODw3J8DlxDM;^R9)`WK`d5xV3UdXG@so5GMIs#Bw)7<DOHUdSu}(jjHc@-$REd?rS|Y{`4NUU_lx01-lpW$G1i<WP*4pWukp7X`;+*yFHZB5sRB^g9I3K>Pt?%CH#i67yrEBOWrEOJshB82}Q<KnAIJx{Zgz1|)*4Gg#B-EiNclo{ix4=*Goch@^BB33G}Qatn?GiGLbL#2EiFo@G0JB~zYrD2~m^7e!wcsI!4+Yj#fxq#qgNCv~h$IuRDfZu9dikbch3%`5&;jVawYhZEUv;}fpM%S0UA@M=us=7<^uXcX_#7eFFmUo^QRT}MI}8kOdMZcEf%M*Ejhl)QafM5LDj2_F6%1Ig9p;&aczn;?m37he?7&%)zIL!>D#bn3;C_>f)4c8x@MlWqvU+<ddL$Ha|;r~D`{&a)~&J=w{CxJ%-*w$-Dzq#^8gWcYV@B#5v?yK}_ZKbU<yF6g0Dkmvrguqpt%*}W2Y{F^<Q9c<<D(FeTvp5qF7U7KF6AzXW!22e1H?+&hZC9RC56Zd@jlLJGCz#LvFJHwj1G-zIwjWz*0sBBexsbQB~cNZNXvRWB5`aVF5Kpkt8mX1+yi<A~T=&)IR{KMbzm^3-^uv{LdY{pUFoBk%ZxP{Hn)FP^0)1JS;wtkcyC#$}^vubzZ^-McM3q!&*1J7cS2GIRk5*i@XkL*5X|E-Eo@P7~7mztqpO;(HTg_I<6yOH{Flo{h^^wQt*QqJfGSCX`h-Guaef&zR8BbV%D;G!o`RVs2Aw+*kz8|ihx*+p~bJ3R-`Vs2Lw5M0wyM<tGOT8`WVmodbbm3<G(44&2(+rV>P?CiuQRd`wF3rKgHvY~V#`4|ymfmaK|u*ut?8dh<P2@pVvz{jT6tgmyxeK3-`xFwPEo2mDt6NbV5LPw%)`(Y*k3twkmxQFdn8(;a<8_tQcf~58qt7P93r2Pj#0gGdGfz(u<1CeWgLT*8@!Jr8mholklI}#<F&CF6mb#fJVkBi6`p7DI*1Y-9s$y*mL{607d@j7?WeJr^9QoZ5YlcvGk4rAL`=I(DHW?uR(6wUtt<x6tze1kw;jFEX9IHzfc82R|Cig1xK)RB%2pa^|;nes`lZq<#8K1&KVL7bE@->TE)GNZm$FMVlXxB^$Aiv!0Kibnh=l}bt{fTM&PYt_P_B0-7sc>Kc&IS);NUnB(KGiXZN43~~J*L{&?9|5ACP5iE3kyiG4v%xww4s$2t98DSNwRQ*}NedbxI|Uz0R>_s#XG%H6zEF*7iP;!ig<Y5pVlWrZO*_Qll|lCxSEk1dZ$3l_V)dyJpcgQXoU)KUv133cj4;wDh`#uSe%R+fXeX`aLIyge6duQ?+nz3Bjw8IJ;4U^=*bYU1KfNcf6pB(8jRaUq&prnNJQOt+DTLMe&aQ58N|1+iG27ZlnX3f*2zbcV{z+{^*kv;*<`kcxy#vz8qdTu`QrRH4zGpf9{7<leygE7>e5A{h9!}+4+js-6t-`=AEA@$fHez(4wA3*N9&c8HRd?I(eM-*!L(GEgob#mA9atv}^5tVG4Av~&@nWgPPvjT5gJFw=`D?0$x>pm!9oJ1bpL&i0q)iHfzvph9mmbDmCGuAVciO~?yMs4hkew~h(9fK{i<>_6;M<^%uiZN+7BE)`@{>!=p=GbkcY0GiW7sm|Z2(7got|yl79upfd|~jRIRB@uwO`_9iuCnII4DOsiE5tdU$Mb};$pQxVS7Q>7L*7Vt#T)nml&-<8GT<GXFK2S%7e{D(cvU~#8S<r^gP8&^@qBrZ;1|<>{_0}p%T8${@fwx_?ua3r2G=KM4h?iU~A;89414VU4pLpBS2*Q^)cIc3+~SpCRdHJ2M~gNFeKoNGGh(|6%s<JOzmM?EN6iP9)>?cGy2Ytc%(=oxMmr%^)OLzV|@n&dHIs5!Km}*5G%ChBJPz&;#Kp-EQ&%Wm1Y-O`H<e!i^}<%AtunERb!JCC^LvfSF)dNKtOKoqUXN0LGEwLLsVvGU(%N{PThg!ai$Rh$~06V6)^6nh$N*{Yh0O2tp<pcgP`g<NY@(RKtCz>G6DU9AZTuW14%WT2vby)nhW=-c>k=}zuJ{UkK)zEiOrHuz7zi&dv$R<AjNX4e-&F17S{k2?eP#%cVOP$>F(5jB6|xO)GpK7Bwgpz4TW2f-533s4L=}qWPOOTzG{V{->BMoE{>R`=Efqj(I&CDR;4TnFN_bj6YBDS8!G$CM{M>ze9^B{kYbg$wP79`U0=gl%{_57?n=@saEzsE6ye*t;pK`k2qz3pR>9cSHOe2@D(BG4o^5H0JF#e&pvhkAWjIQ}-CkFRh#4CD@YV?5f@bcwZ)Q#p<vCG9N^(A;sC}hGJLFEA22HW~c^}%)25)G~EiRtJ*KBZijWDKRJ&O#I2>_UQw8G_!vs~hcN?Gp(>M{&TV$RDFSrWF&lilaCImFQbuc5H$NHBDoUH~jqcPE#?ee9SciJ9&{3!J{}kbO326;}dwswlCVdvrx=7zyXvTk_ErrJ3-5C&@Lhy+>W3gVt54b~)Dhg-b>X(hWg&ekoHJ2jow6>DU|aF00mQW)-YXLZcYj-pF}(8H4<^=e+r*{_cUw4i$gsk_KJwgn4|=X9`j@I)0Iu8i6e3$CTrvD`VP)V&zd#l6A~9{^6HENZly0ccvs!Hhq}3Jg1)Mo}X<#anP`p7NdNN^yv}O_Q6j~{wGT9D_zxzfwg)AI!6fb%xk?!BPOfR7+4qr>bTuS5BSc{D`LXF<H(goj*NH&RfHsen{*NmWSG=8V=rs6*bIEqjp5U$5anhM=rQ?Ju6_c+g`SoUa8lZ9{~Mj+1Xr~u)?5ePZZA>HB&uPA@1RzU!3%{^lNfk@mf3H>_eUebm^&sw(6p_HFKQ!TMKBI+-kmZ33aNe^0YV9&47gUWtQ>x?dSv(EOnrY^9a|<WuK8c+mK@h!@NUJCl!ABK89S%hPtcaELPL$tI~I;#2&DyJ9Y!V6<3xH+tTzio3nkXNLv9qHwy=8bX*1l@;jCriQ}d)219_xGQ=WdB8kMu4VtO-i3k+LJrBR>GgQns*KlP_z8a+TMN2u~UC^_l6<>7EEJ?au;T9`LEX&w5}*?&y8!B*7XVZ3rPYrz3_){r8&kAEbH1{yXvXi@?SQ&SJhKa2N*(13<Z767E@^ZT>Xzv{N6?^hBg-NQe?#f@};>M;Obzg*xp&|sSzlo|Vsq`QKAfhA{84Rcq{WjMVc>14%2anr<}KY&FV`AX^#>cD&ip(;+Trd~OqFx?uYrGDyBBnkzIJAgX!WAPzy=H07dS2O2FkpW1UJNzwlk>f{Z-VQaN@@XuPjeM!qw+j)pujtICJt4soZ)t;Y2#l4O1wN{M7^fNj$)kqyZgCc59wA=d?&Aag6`f2<3XhK#+{Yp0sbiIy{;pLc<p2AyLJXDXO0r_deT>z@io2Hql7~1X){j({*l8aR6dVjzScV9u<4d+6QAL!`6OTs?zm#z+92kS;#|~WmG_es@Nw7A^o})UXIFrnU$P=Cd?w{s-V$PyO@BHooD{w3$xA80-pOxm+zAf@fB28vyjcckHG-vW7oUsnJjpqRBs1JDvIzt3)(4lIlsyvWS2%}OtSM*$`=&a4sr*+So{gqvNzm<8Wqc`D7x1xfn$D&B$y8x1LTu9kS@UEgaQRY?K6jroa9f{lYm)8YJL$}Q7Stp&)H`xHL{;3FWS~uxM($hgFCYBm*Ry9jD{vQEk6xL+z0{`(gS^&bA3OFuAMDf;+#)^s_i*1now;rs#V>kP7m53g32yjE^YMQ4S5<3H#5t%@o`?(cI*uQ#<u^psV6qbs-*|P2cC2O2<R<{U_0ORu^X6RS46V0-)f{sk9rz>SZJJA*ar2GD*aAAmBPlAzz==MX_v>Ug)9JRKnl8BT=XPSZ_QoQqUXux(BSx)F}2};`5hA3QRNdy0;!+vCp6u*fvR*E^OaIOV|jb|0TA_s7LEHyCZrRczR58ElAzC|52<I+$sR^uyc23OBE<GEW&IKkzw(cpBI)FC;^MsiA^Hz5;Hp<s*EFAzB=e_tdwA3C9MaDpC<#phgTn2KGD!A8^Zf@WMRY0#hkGQEZ__%eWI+OmKqs~u}br>aPAHNsdqdzeS8Eu^lEIThrqss>R5%d<5n==zDV-ODNW=U5N(DrcFjIK2z|0@v91I$Nh2X9(M)OrJrcON*RcT4Mcnc<(9Ks4nnt-{HJ|J;lT;m+YMbbmIVxKBt}OQ^dVRk6KGJYaUoYj{1S4huGAJc4~xoC{?o3WxA9@2d>SYcRx;O`pt7!bt)ofdAXFqeJWGp-XFl&VhV2tux#F^W!fZ@zy>NSBJJ+<Drd3HFpyLrZ*z20Gg#~cZ$X&r%LeWPD6Ct3dkl1L>7@rqj<E>|cTJA-nkq+$JGuAWTW1S+_TZ$|mzE^0uwTvcnk`4mGVp1lnLZ1?g^TPno{N3K8JhtFGDAawKtdS+40B59r#am9-wV#JJ86x|zLAa}mCjFmwkBdF8<n{T|3LAn?!~SOxrE6wFEFh}m0r*S=q4*H)jC+KfUVw1`XpxZ^-^%Ob468BzU@1&{57}x4?|B%mv~JYJeUh9@$SJ381R<_YaS8dhJ=0Sfsn%eYFqzAM}c1w>pS2z+td51><2Nc21?CDYIU4!3oQPrwB~mX57<1W!{mE&^^C5o*B3N+X-LGC)NW+-WC?KB6L?TD-Qvh%vfEm%ttLv(wXy68S}#6#RmOb^53!BjmQcj`Zo-pPK6Phl6AHPe)Gm7n0Ope%aB*03@G2p%W`};dZvZz@s%#Bm$QA^WSkd6^XlFE^QJOX5%N+=X40c$0C02;D%E7K`L_3F$I428$@me|6gH@`BKrkiS3$L!28c^9-lAZ)Ip8eO0yHW>IL&%6JF}RFSytQN@K2cf&aRp7~ve}dqe3TbR--h=$@kj?Wk~YYA74OgFhASGRv7RP|Ew-_Y7c_fv#WBfnC#*Nac(0aVo*f`Aa`#KcZ=%kNtyxoOpz5kjlTN@*<v<UCK~7s6u{|q`upr^riA8Cv8y`>iOVEj+Z3?%#R@&*f+otDaaCKML%W^crD7rJ0qDhs}o+Sp)wRrKYz72qSW^Abe&eG<oQA`N|+Pg923Be%F>JMAgS%<xQ5vhpL2h*en8U5z-@=imy=ZD4$lCxgT0%s#t^&r$H3ekmeL;{91n>}D0c%}bv@!1|txOf8~*|(ma_}PV|1R!n^=q}>HPq$AN@;&uQ{J|(7JC0Mn#)P_FO{ifcb8f@bl?Esl?O<RNHV3%0T_O2*bK&Vo+kjTzDm#HTFp%sXE@nUT{Q=bCYi{3Nb%f!}O010bxdjOLov#d>VMRD*)70PY7!oW|mzpl<h$)r@-5FMv0g)E_zlM0_pf61zUdm34BG_J90v+%odsk-E1!S^r3x1W5RRIkoI!Ebf<2KGjJ$ffEbT<(QkbZlFAVSzBn}(O6&fzUJz^9O2M?$%k2+*0lMzOh+@=6uXDxf_FB)B8A<gH;t1~}g$+zZIYVQL|+V*cE?T)aaOMI$+E;1=Z!gR@+F4pgum_*>bbRA6zL7k12#m!e95#ec4eLUC+Gn!A%z39z1J({h@90WtpwWt@|YG@*@2);-#%{Np;h#bjZm&EvS?9>LZ2%e0618TeoLYblUH9)D!|X?pMi_-107n02w?Z=7K~W+})x$)1U9{Ec;BGYO=LG&UsL%8dRf_{0Ot;N1ImE5Po8DqC^s7)hvU?3&@7d%S5Np`CmXmvguOG@1XL&ohuNefx?*yQ@Y+tUq?q2)!Qqr|>>D0;{OeO9pAfpJ+F#J|E#($-DUW`Fs3_8fE`Q@y5MDdm0+^c+3tj)<oX)P5+=DpvKhc48?YQQ7a9k>;_)N?)7jYeWt1QD`TYE(cP*vIYQYqbr?hRdK4x}Sc%uck(bwy2v@I=!^AG6M90j9plLoWQsSqfR^;<WMwz0uIXL(O`mC9V73Q+;kB_%rD|+$LaL?vSS3u?+MTGbulP=QI@bW8dR8e-tTE1B;GW2}1i~JT4l<b^T5nRNp+Sh~Vm7a<?K<BmOCj@;3Q=9S2nt8p$EJ+H9Ru&zyvw@a+dCBX=KsMVp<N~z4`Ro?aOdQt4gIfYJs8OdQ4=Fk<!|XNbiKeQSSlr_gv<d_Lcmr;0FR>rD`&0a(YuL+xS~qY26#M`G;iZte#zx+rfelQ}3j7xbPEI^S?B2oBg^{nt$iI8y3RZ@2h%pwl)PDiy>w*pc$kbS4anK}hExH-dV-rA_t(U?O5V;*5q*M$TqYaag?|DPv5Ja;DbpIJjNd_kcZscOZK(3Kg(R%ShDx@L^af8z!1lK68JNJrZZLOci0$*ZYUB5TmL;&F#xjJ9gk`fgR0?@W17^TUEjk_X*`u@vvqNVZV@#q4pXgf%cki79t0!G{$MF{WRH)sAOhM1KN{r%a}OlmqKpzs!DcjJ_-T~KvzFOrYoyhuf{YM~b#WvNfeB!%=hD(Y!>O_C@b@qb-QUv+>*6%MZzD*(h`qKs~VVqhzOI5V}=)`Fj#IDxXBtu&>mEVJWUu^=EppRb!$pTJGk(7UD8QvQC0RFdFuKdN`zUuN6eBBJhe&pmQ&1Y->s`~{4u>L+Qo6%lBYV>xa^X+KGm()I5I*^Cfd*Qq=d%^r(DS59m!++^AQBKB-w5Em~mn-Q3bZq;-fB#BV^P30Q2!L*w3^Nlie(+9wsm-tz4g}MZ>s7XP9eQ2vjPyx{zuazFJbp@n@46bEVGnd@*Tk%2sou0`#>Ed1keBwDe@e3`bTyVK@@~uJV2s6scVt>;i5LwKA4<u^pBZHs|p=$ZdM1Vhnnudw~pE&fqrip#c%zpTEQChfrEA_z<0!@>mE3feyNW4q8;4<bv2e8uTBB!C9$!d#L3qBVOl|2X)%(w|bYGL%TPT~u~LR@f3`c|%)Iu`Dnd^mKLPRj?hT$%uM^;r{ix+2TQw~%dHsQ)Mhst<5rU@7w3(QFM5PKVttn7{OZL{($m3>-A6rMB5HeuGSgp7$Go1c3E*F1<?+HV$sSOKXft>4f4m`d%tRKwy!33DbisF3`nR;%`X;b)q5`FY&tzX7Yqk3Hs>+d~on)DMHkv$cK9xErNtnu9H*{OP2#a61`a$q0}&Xy>V3Ju@C62k)7heSR<q2xL6V!zsGSPOme~0<Gr>{Hjr<d38)+fxCE4#P8oKyN}&mOLMSOWq3j8->|<+|6|e<$L9gmTl|3Nt(a{FK^|<s0iiUdkU+5@KR{VmI`cKv-Q&Vn48zkl;P3sZ)g<}JG>*BicO*PmCZ)6AuT$SA6!zM-?JOliq<|q}#u_ne)Hb-V;%UWbtBo26;5@|5WJBhzYQ=b-5j2YpsPvcs?_7jl~7$$D8$-P^?&XUvT2}6|L)@Z%;3_1=6WaBI=3@Ni!;ElQgt($Nq&4HxWVP_X!wk;672oWGQHeBq4<vN(UL2<9Du@}`Lo=|!IH2iXlS*ksbI_0!&T<Ws&H`t9)6n8|p%gYTi3`EP%L*$Xo9TlM8eKLZ-dL_&7aOOd<ffd^AcO2=m9G>CrqPZdjz6~h{Jy9_C^fnR37`F-<)B6_8<9!f~CFfJn?-<Rv#4bb)a8gLGHHqiO=9YGgBg-MTKw)eq`2LNCc-8i>dG4=jE69HdIF>sWR}Np8qU-S`LBpm__=Ag?0sblyc)Aa$%NNj_sDXSQJj6h3<|lp@uZ|-ho(&GaDW}e+sE=RVN@XC9rU>-q22i5soU;MS4Dz=*K}hN!p<rU@d^>OOK>wi2nANQJ`udR_0gR-ie^K<v*B~jK*vQD3EdnE>j?L7GbGAIi^xX+0Ss3ff`$Jq&6Nn8c$2mhe4wTN7hMKJ0U;IQLRYV|3Ns{mu20(z^R7VgoyT&P4YN}kT)2i=*u2lx(^C2zQwgq27Gc19!E>mwoo_Gxd@TGqEy?85UdZweNqzNUPgU7!S5TTQ6jH?ueu?r&=KzpKukRj>?sA4}ra2NTACPb0{=tW{vA$`s89fT?0JLS|ckKqkBZ=n1a?elKMxo0V7zou%`dyn#o{FT+$KmZj|fi6nEB9;yQd=gYp^or-ckVgVfH9eTk`L5A<N5b)Zu(NSX!0Ozcx#@a-s4%N7sZ3c*@g7$<*tcv%U;S9r()?@41eJ6hqevGYV5!WB3I(|DS-`%->3CTr(Bhoa%$7~o$C_OVI!Mq?e&?#58E^xWsh#a0E6MS2&SIWs5{~6G+;0fx_YSM)X-SJ}nhMSrVWt?g?0@p*-0s3OTr=w=&vl+_`|h9_f8`^O2&r^dosX9!kB*LDC@kdhYF_v(-YOJ?%07bWx7XX6>Ym}97~QJ=G#+i`GACMG*xw(@fX~^aW$ukHf4|VPyORXE2{aGo5tufobk)jzBViBOdydaCEknJD30ZAgaN>|tXY`3|4Wk#hbC9^JW^k9#7*=m)srFT(8y7Ha%c-hDu@Fg|R3~AwET)pGJzStMnD{eQC}y7+o`nzZ6_b(3HfnVZSXlDt<#>FmL~p$Mj_=v~L%3+m1#KY|^d~0H#5c-5@@s4aK+0^*m~2e3@XX2pVn!@=um_)mx{ai%#l=`OLU@rmnx?UpQ?=2Sn~?2*q5cH@(#o#tXgo)<vF@(deDWu-_e~!CP=M)T*IBkbjQ7!{WU%!x{bcxMK&Y&SI$WIx4fQ~wGdRI1Ij)>A17My5CgwwQE$@8ECaaUp%E8tyMA0k}Xu~ODWxwX;l7c0<?P+k*m)+sbfF<vb6VSN{de1`P{dkZLHBmz#w#vVW)9o3~ZpsQYTG0fj{Kb4S8>NchOcCvj2-B7gqpe^wHp0TVe7sgYtVf#(s!feOzCPJ$r=Bz)N_v$Vek>DBaVM&!ewh1_1bOZB%NrnFmv;3VS0rD?$UNQH8}bHN5Kg|GI=vTVGrU{RCC+;w8YDSW1iF!q4oIsYiIj#FUd^wbS68Ka?oaoG!M@piPJQkf#-Z(Yf($7a=g*dmGj5BL`66!w;)?Tp?KA>z3{W*r4)C8jI;S7E8MOIL<HSrfaI`c9Yt6)LPEde_;Q<jxgZ2J_AvUlwV)i@PZvt>*@JupNdsZA6NiKY@oOjd2cy=?lSO_f06X86pb~EusW#xaFjZ{HMkSj-+=1--OCJWQMS+-XC7ml})v`?XoBwufXox~*bf<t^Ng(fVb;$R%r2eQTSc?2U?Hkkg>L`pO;8<z-a>q$*v8Kcr`pB!$k0Q+67rPZnSP0YSLWbf6%utQZyyGia!y_d=cjK2i6eD`jP7euz?)^wtmrA3ECARE~~*n{B#uJqigA-&)vu3_^iKY>|v3^ssG#+p6N;}`**L&JnJJjTGnr<Qu9Wp{*upg=)?BpmwS#+#Vd!d5=f&&F)0u0*q<K4#)(U{Ag{R`g(km881lQWJ?scfQO5_mUwE431*cb)Tpc_iX%#f--(jO(7#3Jh=Ae#p}A!A4L&~yaQemei0cF{6_E60>kalF$5eY`IsuV8{`zRv{b1f$Mjq{+g|yAj=Fl$xV?LJ5?aKh)rwjEd)xpkd^O>Rq)sJ;DfjzCfm9cQeBe*`%{R0BpRP<UNC<t8?L-KHB158cfRo(VyurFlR~>9C8lj3j_dpTBn}C<1$h@yapy*r7978&z7{V%c2F&J$w^cbM+M~5>I^=`J<+V6iy+^`qhCI7?pVw^ZepR`!Pm_bg7q(3r1F(S;{A4x4wM4#gi2t%A@CWQ3qRD^d+u(i(y^F`S1z2qsSk-qp=H%DH_X#UD=JDb>7fN)&)F`g{r&ninTz5_nePCdtU}O3E_P{u50=!HufyiuGr_pxhY!Us*Rv}R_VK@SU9C?JNi7iXaKp(G#Y^S-%SpYvO78nxeLD@{BXaDFOMs#6a*@TR&5014e&&f>_={1azITk!nuz+W;W)4I?l3el*urjudjjwHjyp0-_8|RadRrI`LM5y?7edq{>5GVn}BpeX^U;=j1^K>|+&TqsKs>@Ri;be|T`Yy!$%RLh*)w@_P+%~_IB}c+&HD#FJWEHg75(`}5#A|cqBvsEB+{_FuGU_t@qdVVo{8*2b9I7k?vZwym)2o^Og32|oY4A|M^OLcK_Nt*-qQtq3&`QSB2=+m<WEsGw^}?he^42A~4f^2y?tRjp#nXSO8;{jxt-@M>bDz~rlJT&JDB?-dSXCO1#Rok;2P{M9UzBN#I%Len6X0805=91kCk6dSM3uA*#qwz&Bn$v>#+TgPOLNIT0**~o{g9A&gY^I<T}bnF>yp*%*AMwvTP}8xyXa;cGa#UF?`o%jdA1PuAD&qvS^~PWjgG_83Y7?t^VqfjHI$+xZ?NP!yb&v~_|A9uaG9L<#eG{ZP6*P@d8L`iqmxdvDbz-|vj!S=NkF0dHG8uY{zqcry}oByA3`+G_;psectKszKdCYX6K;|4Ak%yd2MOm+NDR>hoB!BsszRp$)bjkq5~WWgd3ZOCNqQ6k9VWcoK|=`l-x}1_*T9RL!d8(XwV6W5t^=6XJdwAY5zhvszzj<g2Y%Qo!Vcq{fJ$(wjEfag#0qVMnW8L)E7ER^iZraupF<KeF^)FsGB7z<U&dXnqdi6>%8~}(<MtIvB^q+5J^LO=sGCDin8!j0T745Se;HLz1pbHPy>F1jgd=mU=Alx#?rAtzeu&2A;ha47H%Vo1SJ$<!J1j$ME8QH1OLqR@H@`321pp~G*1CE%!Y&#0wZ`md@||3kzLag8D1y`Q>SHz=;kPG|+Y?3mu%Et71iw8nUs)Gq*_Ehfqxp<?m++${Zgb=6V9{uApDBSRq3kO*g>W0i>`vozx9WZdcwPgtjDr_|L3l~l3epj4l2Pd=TZR*KepoA~B$C-Iv=uwZGpP27P11QV@#b4+clAVSZUVM9XQiXv#JK($#eR+`UvR_0jBf-QVYxm=&`gS`4FK@b)o?U1gklJ8!WD&J0oBd;FaFz4egOR&#4Ac>BoO<zjqz_|{M)t&?z)5T?%uRhQcIGE2%lQ28RY6$>dn0ayaOl%@ABa`b%*h%|9p-;nWal-`J$vAi$+TKp3}()p@aV-Qz&8V$Sk4%Kb`U8PC6-kFSdMs|MvAqmj3K3CzS90Gs<>;+LEb1&({??;WlmBZa(@ZY!}@h_xJWoDd)D7k3;sMobtVX5lWvLPDu6n@9tlW{`!)R+dXJlhi@o)m>}fO<LrO^+=JAo>)Q1rl9-^+q0=|tAAK~EQNsA|IltMmdMsA0TPtZJDhP-pZKQ3aZNz~z5RHvbre2)a)<<YWFCt13#uHB4tX1Knz8Ye3u6}@YKp#1ou9p{N@#!#eg}p74xtjIapxD@51_JW=fIw8MJPj_Yf>1R|IG<aR=FVl0zPz=DaOs1+Cbb47ldg>UgVRkUFv;72E(!z!T~zb<r2Z|{Xudji)z$7=vZ?BsZi23-ci!BmPgPH{Y7JJFOtjjzvZI3%x6Ed$jrMu3OSMfN=cL-itbI(el3qV1)dVz|Qm;t-u_xDF@ye)-D~Ok2)ZOSOv7nP!M*R#1tVUe1A?6VT2oP4M`ET?r6jDK~RY5RQey`e2bP{F{mi5hYI~f_UBdiW<?YhZHlNfUeHzcY_btz46JFB%@Yd&i!KHoLvI|SOV8f90aqP?-fAon^oC%=yPcZsj6^|ml)gx)8QjSbL;<N=B}D9>_C6^N_te`2R%ORh_k(I#q|c&1|=s%4c$wX8+l^4pL_#5P+jK9(#&=(br@i~6zMmc(2^Ts<DmYE-M#r~1U0$z<k~$vAaQ70XJh)K+Y4ZF||JTrRw!%UTh;iZ}b5x9d%vGzL?NXc!B}1k)k8db##ydE=-B3E5BwNEJe%gfguCR2?h}RIR6qQiJYMr0Q-`qEA{Ce_}z=T<z+RsOFOP`E*=DE|(hO61qf}%Z0s5l8?}}3%a_tRym1~*4$Nt)4pCgh1%RVfr#405t2MmE31v1QE95{a=n?WQyF7X^N0v(dRaB9b#V1+79b2dmp&xm7WxJ8gtWFDT;w(?s4|ePAj=vEv>{c`#|LMbGj3_;*Sf4RTC<d4b5jg1q05DFB(l;Z)t0<&o2tR*s%;%OEXS@F2W!63#)YW0*Ux4@x5OumCzFl2pM*w9((Rn2s@Bt<K5>6nO;|M_`*%{(JhH^Q+I64KscsO`Nvur5gmOY7e$B$;w%<qBUP;&^RvXKy@ngx<Dru5EV@G}rCk|t~NycV$E-Sr~rs$|RC9q}HT7%2&8YNXfBc^IW8nL2LBua>n74WI_mf!K=#^>)pHWRy(-+v|jL=3>vC9swedHZi`KaJr3iLNHJ9NN!*5FmWL|6P3;oGm1wZ^PIBE|*fdUM+lo%dv8(h$M(GL>HnCQ501W*?#-c7kY<gBSl53$q1M3eEF`Ky_O8KvRgAq^Ra2oFq>TrCPTttF4h<`W??aG1UF$r1C9-v`*?Ok)nMTQgo%gp;e!f_iirsb68nMT$@x0ggbf}Dt0pm~{#wF3y(b#?V9$1vyN#_)iy?c8lSD}{_c{1nB@nuaq-|sKqjU$UyMJ^O^%~Z99wD8}a17Yhlc<OdcT|isQZ^w)v}!|&D2rsHHyj3oi#pkWQr&16URk8o5H&=IT1ix8w8@{Ilhf4@wL+&drjUrxm6AFY6FM03qSl^xqD<~2CQVi~LCL<SSuLf#t1T4b-chU%49GNHY*$H%!iZgAz~&QGr<TDD(@|Yc6FLgxIn}04)!0p?f=$ivcC{~0gUe7rb}oa-pj2X{8<gML&*`=^y?2yUJ62Rb9yktB&3w4X#f1zR85ztnz2~Topv$nt$hL<^hdn#KYyTYG2H#G%|JXbH!JobHLFx>;2K1)WbJTy3EQ<5-bF}qn8CW58(|goW|Im@PQ6n~$;(ux49D@rG9ZBs}4;xwxm)c~99(`<6Rwxwx$+s`1qi;TzO(WCip1Svo4XK+FMi-y+ejK5rli#;TD8J`~{?s{+qK3g>`?I?tj#v{tXK$wSUzAOkc|Jq<PNRIe{Vyk--P4ysD*64V1^=fzWqdNmZc1TcLr6k@3ZeJhNM*;!5OS3M`y`C~{7*_?pvXAL$Z!`P@Wmb>7>{8ErK{1$Q6d)SB8-boS06rL_Gh)z$%y+GY3gyd`%4;`X83BI1rRo(Ar!Jz(%Dw&Fu3Tr;2<Mo7ej^N5(*SF6DBqs7OJ&^sMM-qsSp7K#Dh!)^Z=wrw1^B_OQkH5u5~j~gY49NiCHq7S7tR38aD+GsFTnXg9Z#R+HBHkE+(AYP9^miL7tna#;#=aetxMuf8Gzm$svE${d5rSdp+mdYO;3(_wqCBR4BhGI}Q0cezbIi?;CoLQI9b6@Krw{gfA2yb?*9A3?<ZYx{X94Z($QIJQ!z;&(8cJcjS6|hUC-du{MP6{q**C-l2wYpPVzwhV*00_UCZQ?dP-^J`bm3Qn}FST=*i#_KzO@opL{%G17i7HpeNwJ58PU-{iUd`1x^U8KZ=B`hSG){T(gtF#K44NT}Jn?gj1MRmdH|Mz71eke#FxMG!^c5LIN5s9++pAkr`~YtxxG+%*blL=O*`ytf7dZ6db0&_uAQk5$5SYH(6$*hDf+G<O6hjWR*;6?95eG*9?T_^a^w(oH;5g$Y=*(2@_2J5~cNwz@8i2A!<Ybrx;vYmrAqx?BY3Vd-A~w|v!BKNiEm-~t4rsB?T(bgFe&hW{Tmo-&enI*jIk4ieFW39tl2zzHZI+JN^3C4tDtYQWrZHu&h#HA}4)44Zm(r!%L>LKv|c*g&KK;5~!ZcuuWqv63RH1`U{7gJK7$9}U~B5H${)zUYX~_}s?i%v$0$EY>o#ipQ?iG$wGx1qv7@J_Mj?(9!T?a106?Dr~3_5wVdB6F{ilRMn6?7zxb<vrZ-Ib4flQ%5!<HI_dC{s11&dh|fwA(nEJ{5cYd4X|w-)QN#Dn?5*viZ>3j|9yLnagWJ$6X#?e_PXcXsZt*FNt;yN3dX}aNSi1B$X)~?3Nhl>aKentbYw^k0%`syHh@`GNN39$nwKCR`B2ixDRGUDg*%(~x?(5l&qisa|M~(Sd6xu|K5TF2UL%Sa=6AK7H;|P|$e4s>|(NI<JsBl~znC+-&h_*wc5<yh)SWpB)@R7+t2sk8wld*6#OOMRQ1F|AtFd&x3C38)fFu{Tf=R@VAa#<KYG{*&)Or=ADi*<pMsXze*9V9f%-mtMg9gBLuX5%S{@TovT1Q0qnJQ&N;d_FK5J{krPSt=R{EO4+~n71w&3`L`1Aw#3Vq47F65nN}^jtU2Id^9?gZZP1ncrp||yZtA4m<vMzz6TB%9%LjeP{#6T2Z)E0*;KB|!c0)`usWEF#i=mi;(RpThmTCf#o~d<Y%ENukX`}91qcyEg@+0UC_Zk=mJTL^^6B7!tjh(L4v<ZT(qUyT6${qIxhxB2>VdgrHZ(XN4hx0K#&SWFnGJ@J!}6$HFdrPt#-gJFgvs#0P#}Odu3c7?V{yO>DDOSDR6v|7Dwj<pauEnTuns!F6ckbGFcDEuND;gDh*(I6S#j*#$3XXMb_V?0WhwGkF-F{htNY;qgy$}Yd`G~2ZojzP7{hps-#79fH@=oVUxfDqvb#YzIeMo!)yzVakn7`)lEI(`vz(o&_}d3}8bD6@-1}R;WqvE+dehi%<G1^ZbXJsO?|=L!u~2j))g3kM&NKSTNrC=|#~61ylXyM9(q@E(u1lvM4~4K!EZdZNmO9OMs(z?ww8&(~elJevGBg;`=Swf^XKOAHS%3lWxqP4P{osT1-$Dr|gE2<AThX$ex_^fRWW&e=<{9Plm)U5j_g>`tsrlr~0rF(`Hw50KP5B#6=u{Ln;CZtaiQQ1Xssghc0o?7oF-_8NGPn@@SQTsp5+NQ%t${#wLSwg!ZnLeiN!3uRR%v#_(PTJMCi57JmUlfmuJ#u0b5B;$Uv{s@sqy}^z(Ve|k@(mvMBQXtYtYGU(neaOaZ3>pgIf(tNQOo8;h12W;DDb(VH8TYH-q%Kj}N~7_T<i|?*H+A8F%G~Jm~w^bLTe<i$u7cT~n_*ky_UfHN;|8PVZdu#CDIJq<-E-Z>fUV#3zg1tW_s!UxYrzrq-Wppw`rkZt`hefjp9vxGHu75E^%H(n41~m^X};&oY=MUDOu0cRw)xDr&!CvnAN9O;T$SDyBx)m9!MPx3y~T-FA?YajIrfdDYf&IMJh|RUZZyl?CXt9><e&>1@UB)V7`T%YL8qua8Z>FMMq$v+IH`x`WaE<Zah(w*5%EMYwNnlpd|wP=)jHlX5mQlyVu2?;VG=Z5JnE(;d#HNCugGYCPEf%h)1)z!W^evZ|~H$?XoE?AP5IcJBueI&5$`oaI!YtsXA8Ai``Si`g^~ADR@~J=$tC&Edv&SrnA|DBIXY)Tte{&dTm|8uSj^x?8J6v5&5l3*!}PZ6Vb7lk!!tO;XB-Ok^7diGoFyVW@Q%!(M1Op=FWUtjg*_Z%vwPDzC=IatRN;os&v!dpNcBtx2u2U=31ga-gWC?IGo^QR~(L#<rOFaePygHcMy5B2g=eW8rg5q84Prk+xQniK-S*p1>$K8kwn9OPU}^;-G=CD6qS#RrS<~XIaLD@ijPU79M^WPGu;&O)3(}vzcqDI$6$ENtDt=S!-3(J;&ihBF=F%(I>7>9L3>qT)Uh!N!8@5MB;sLvV0?%?VdC>tEyp1n^@_O3X*A|rxL}aiE)Ui77HZ~lMW#guf&wWaO@>b)fKW=`%ofQ6<P)<cXct28P%@ThM3#@DoL7+G&Q7&xWp<FgOo3lN7cxXnIwuqiONVvah;@&fE`<7sxsBG%bKLITbqS7j=O9JYm3QXFwbu~U(4sGF!G$#TYjVzLi#>`HeC-h%IMt=U!3#7rZhHt?4F1m;lG6Q#=_A+evc?7BAn>i@<CI)?<eu^=W96e{1h<4_#nK*(@z9$Wu=6V+hw-W$SfsYxJ`AN&D2n)S@m+^+(+g@VlQKq(q+@>9a34S032`ttJ8lJ{&X$p)F4qohUhoWH)VVnB?tCBjV}F7meINFevf*L&bVW{gwgTys$p}!-)J3lWO+J|unmQ<7JAJt+n@e(*TEKU)8`!W+_C|v<k$E$n*jg-paGLm02m$<iUjg_G#m}HD9rQ&<Y7qD3(v*Ku~IZL1o8}Jq*0*2z<>x0Fh~LbkZXx)r6rf@%kJ0(#VHRu>`_k5CvB%lk2B{3a#zmsihHKp9>b#EHV_^+|1b);|9iKR0L@!XLgTu?2G?E~eBunw*y`3KOFL_2zXbKJNSWVVrehe@T_?f1uWmpXNduT?R+?+ElkwM2KaJp9s-n$LWDGNaB~HDTrS0}O;2{+FXau{+{)z?Usdf1{3ccYOa12d(Y6=sA&&8;cj)3=24o25aD&~{8r_onb^g>LsSSL08dqL1@1Wz_K0AyP@M9dvh&>p{2e5tI>?Dy8+gg%c)-(Eh?VTiBR78Ux-FRoG?m`zp7ftdN(zO*I?Pbz@PP0%wa;G@C4T1cM7iFp2^Tacf}Yw)$P>zBA4Dn@#Z0027*MHmgEgo9GXfX`vJw;4AQdL=iXjM<!Hh!kikxf&M)cEff;;|p)Z@3Y|17i9e_^jLAYe;PGs)wlh~x1%%dpaBp?s=#+iu>`{(oL<I+p+OXJu_U(kNSFni)$UEZeoJkL=Z>#Z${o%@b9(M`?*qpSv#$=PK!{y3HEJtYeP&<JIk(#{DZ0BdjG~(fp4OOD$=0L;){y(1Lb9?gtd~|wd`5S2)98lB&a6U&u(mPX1$Msum#J^&TxaN#sNu25q5rG;xzo*@eq6qFAA;AXk#}0=bdAW$Vj?<klr0SCv;Fy7g>0u4AB_(mEh~B))M#)#_x=)DQ&mpir%u76Lj?Q55!71GI=~)xpzq5AeQC=shCkwZ{gK+TMAUF_G3QmP_NHxOOt&vuP_;FsaX5(qdjXXx>crHmEnU@)yGy1q-ZqnLlmmTN(gh>m*|0$^62>!b_qborxzih)+;l$aITthp!nu%_nHVDSAkCwqw20ReIa*y&n!25C0B~y44GK=BLyz1Olyh8dT*?j$M;&XdVN5JD?7h}BfJ{RTb^>SbXC{=%J`e#)IKW^8N>n6dsg!#=pRl2Mh3^B-C&D+?P6sULbzjCAh>Hu!I=x6ruwa3<2q3p>VSznJP6iyncZXjA?eI|(I_+wsp`|8OvO>%GSQ+AjrEQ|CN3##RA|5wk+ouq-+N*wV@p(VWMQ~D)n+ujuqbBn(b%5|3vBY*_bX#Ao<Sj<Xu<@k6V1)3|^H8TzkoV86SVBOz%<PJJ=Yd&Jq`dX`rk96ITJljXX|sHvPZ0`Li6zP|ZKzh*05*`~l#`4TZ=Je@p48eqv{%F>M!93C`K@D$-)94FYvjTBJN#T8lLq#LUR%R#ib0A1z}7goYet^|biq|EGVz2axHzz~Lce<oZ1i}lbKA1wiQdf169gUkBGQ+Dc{5Gq{iJ+Tt?ed5d_ifVpAFd~SyX^S;s(u(0NjduZrKuRbN|#Lm#704u+Zv>ohHK;CDoZq^cu;!DG*7Opjm;HPTnJwT*~Iz6t$y~xJ#fJ&@pSIN+tD<+=HAd!wWW0jW%M+H={n&IWs0P+s3Q@QVKLV^Jb7`7?p0YXaKk-+al)7S^MB@&f1NewwTgLd{G(;(3RhkTG3RWCt&c2nPmo`?nD%3Ht$S*pq06h6bWw5hH-*C0K-u9?rnB{-%Fg!qgcRlkt?lv63q-D5oR5@48t<uzgpbltIh_KIqZWmnj1T0xQ==9LQ)#zZNBeDxA5TwrWuK?-Tv6?C1?}`OAv`j$J>q4`>f)PO6+y9bnA_pP2?NJpe$!J#mgDL$q0^u=}Ibp$`3<%o#8I*qTXMCxKUE&@C?mtLL!PBrMJmZ8=>tSlNuPXPUL4=o<pSCl=$eFOcBIzXzE?<L;i8jbIplafU%=D`Y9L<=sH1Afe#ebi2ARPStgDJ*X4f6(pF~sT@QWP^*yt^6mi8W^`3(!)2$N6OMz-X!==e-BkhCe{>?`xVyB=+=LC+b)Q;a!RC?v_#Cq30C;6XFaddJlzh&GY(UI-vw`BYfr$7Sha@b%OIS6bJGLK#4Lqy|3sl%f>kAnt&`j7t==M~%^#WtXFMbQa~6DpPmC3HYO+XrhzaE;tU#bbpfZZO?UgMAUAG)>wDIY@??l=l1g;ukU_VaH}2R~zma<u3@#of8*9y@ak)p{(x)w2i=J(74Hl%82rdl0&_sxl{sBPy^f3akOX=?&~FyEAJA)MI37|q2vXp&ySRM=O{<(ZpHD|M~cRE-c3{xNIs+z9Uh0dt%;}E5Rdwg5#8huOHZ4v#D_&h_{ENr^3KB4+{EKkC}$5qJ^VpMUTCs}pc@@g)GnM%6Yn;i_Lm!ub@aA*daM&JTkeajM;~s&1K(ACF@Aks=0_ROu6dYGtT6!UA8A|X--S_=`W-7yf~`Z6&eEq`mRfU#L<E5kML+>haxz;u@JW@Ly6}7-KIfo*diQ(*fw%keCX!~m-%i1<x9ST1{tMsH)`vdwOq@Cd5Lh;KVkDp2@Qx_&MtC7EvXwnIG5CBb;rdpwW%}%x-{P{J5-V9h1EN4Ae<7}PhKF;HXrC&>Qo1YPCmh<AN_Dna*~d4-<gP%((*)$6BQYSifv>{rbx6J7uvHq_w`5O4Rs7a^as`mtc>2br;<ke+Prk@zpYS!{@_u!jWwk)zC5-~1FlH^@&<ts4Z)3Y-IUvGq*t20vQ>cg4Rh=}Kh#Yyp>TB_-?>$$c)gSLtb)APd+Y@+*+y4TVI|oKgv5=>9ee3CcyC!7LvwY0D@HI>qqtI}9;eTcKC5k&&9k!?1?Cb`kkPvDP7Ld|ke0a14Toa0}4EcC<QLKCRmJRji{*kjt9L<ZT?b6i&-+V!4<QM`QntBqc%jTCgMo}1!sE#%Im%h)=H|hWEZIuF;_6rS#6{`<h13~Wdf9#rOIs|kgaA5N2Ox#Y<5+TvELKAZLDsEP5mxv&V2Gp@TxdG(N!9#i%C(=Kd>>)w}jJzJAzodhVSr3tN`IH^`ih~p~XNnzD#0vaD(-8r$j~<tU9<?TDS(RPE12jLQYf}Q+{>Jc;`X=eR#oI3~y)UEqVxK2n6yI}h#LWr&lR=?jia0M+XZ_DBBrtP98#6x&*(0vWv!^%bd81F1e$1d%tj>+;YbI2R4qHmA*}3VaS$W>n2nRLc+SQ8Ov29*j7-k=~UWgHv)HAJ2)Sg=+*$z%Fd3nkl4)>{pZlX3BSqR5YWOVB255gdyrnNc!!JgK;w1_z3VjpJ!&!4{q8I$#cTx)w2pB`>-tY9&=N$&}HPuNo_1p5YvzswRm*%d9ffJ1c;k1<K5C(Mq0>jwX#1>tsz&x6`$1z+kFiAl(mGV2!3oD>c}@w8TcS$4-}RhN63qU{h2LJ3P=7qg1s^A<?R^NX)7?HZwlRfA6fYSdc>AWJEd>rK~aU#pUpEaSbkLPDJt7=32%swvkjTMmGN?!yrjN0+01u7KT-nlK}T!<Tq8+TRmAlr9{Kbv+@w%pcH+p@>NPRdS=dDKm4_&5%P<YqV1_tB>b`27f{o<MK-;PG<3wvb7qvzN#4_fF>U)e`D6;szq^FntYPMr^Jb7^5czo{trDn7w7Loc?<*yW!qP$P5`?ciEN4O^cAFL3xKQkB)>0+^UjslFVDzFg4F?A>kO)T50IO~x^LnCTGq(*)3U?|1v5YSirBO8Vuv{`g!1W9Y_%xHy}e8qmw#(kOmoTwZIv&LBuW%H#s+G|f=WonrowQqJn3s<HQ`ewB(f-d0N{fiH7PiKKHzABBHObGgn}V_Z|&8LksA=F1czEOW-uC7svxlj%dc(HMXZf1pN2JtTU3ALO><WRi;mV#;87nEbQ~Wg{|KI~-ZCZP^Ub#qqUVFCIRgyOVQgPXB@PHI$2gl1wQ7euon@B-$PAJTaZ$(tDfo%TYJq`P4uL5ieN*m|CxyuNI?$C5ms{+Zi8i0QUBRB@Qjce+TqXx`qRmkPQa`Ix0DJYC26Z4vn=fF)BH~rq7}H4IN89(`bH!VvF{FBT>O}XM5_zv<;Ie1{Hk+Hk9WwyS1_~pZK1@hJcS5&2K|o?!bpPl2w$7R*PO#3at8cu_Z0)Qxc0^a>XDB<oquAcu1SEh!<4xUj%3~Jpmu(T;e6<-s8U@%rHiYW>U8FNu71E}K9r=TH=O-S`2wWuwB(QLbj3MhXa0~*pSQ8+d#Jl6@Y0`~wr`O^2vxmn7fL|yBD?aFS)fi2~KAMI{UG^5Rfi<gB+~}iTchuAWV7sWX5Ru1YUZVDxk*y2D0<a-C8o(uQueybj);j(Zd;<7s9WVivk^^t5-m#+9ki@NTfb1u);1QH#N_q))CK@pJFHq_&69dNlWF9gKKyI@AL9;Rp+58vP<i3a9B(v-$24#m_BP4}e_;5>Ji0$Q}`BVis4Xdp?uJV9X?{khtZ?!=;R>2T_S+iASgxSkwBTzHKCiOs}jBA83dln?8I}RoO{HK>ljIJzMaf5gwy9RSQ^Lo}Y4bq1gFO4SRAsP&0N6G=2xlhXbqPz&5Pbj*Z5TThJ<il?OhA?k@YHQ2DifZu;_@c09#6x;{)2g<07r}F+AZv3Sl9Qt)qN-jtaW9za!1_W2{CMrtzNeMuVy2jMyy%u!Hl39?tSmQT&SyzkZ;s!?Vb4v10rEqzM3n=A&iXR6Hu2*ns-8%+?~unbu~ru^{D2CPH%%s?O-`&}6Aa}l4s<R-R<f!}$H`o#k)7-pU8o8fV3<ABK7bWz7#{=7-vC-h0%V74r<3Fa8sp<#g8q(bBdq|~q6m1i#{dyaUJdsqm&8cZ!kjKw_{S}N8wgkN$=e12%CA7K;A)uyw3_(|3p(nXn4+woleJE=2cUWQ?Tk65b8T6lU)bm5q<jPSoRv2>fujR5mJi9qaIktG?K?|%xT=gEnVc<)RUSx%ejtP!WGIP>nFy>&nGjg}h%scyILz754U43gbd$?oOl@K-KeEj-{2I|MWA{uWwbKB(5vY2RybBU)6;=HT<i!{HHtutaJkJM0r!&G2?0!+u8yFAXmcE3K)s}zb0UFCg`Vo4e0`w58=!oN%h<qwP@@;#8l03TOEN04eRl;m?cpB(&=a80517MM_iPc%&%io>H`6uL@AUy6~{(sp@%o)5m_NN7|+{@b|@8!Fni><<z@VZdvCNcQF`UW}%ig=q@6@MtHY^21JElx#NmL;G`Ps9YGhYi~*X)^PFFrn@!JXp9VXTr~oO~GWh8jOl~*=<_oL^|Qi-bQrgLKI4b6~1$BN~np%wbC%(u#fxo1szcy;2T?4ljH9T`VQzXu#^0KwaVXDyI3v86hDnFN^YZDv$5OY>B<6e7OY%lwAuC~;Wpk}7H2C|$D!KpMSMYgi|v+5rU#exeF`1o8~Xt=+^`73Yc)*G1=+*C>j(=a><)EJ6K%!uz7aab>l($-948($YevxJv}TE`wV70#fK&@vy;zZmW=%--cPkSBeyTYxIkL_4(EEKrRyd%HJv;{JP}jmoJrU2S$)qD;iU)zn6ze};%Yh_xjk5ZzUiNNPkcfCmt)IY^e8@e)bc8k0TT{S9_fRWHY#}^Gac$tlCFmbSGT8Gaj8;L&V9Z9?>LFi$r?**j9Fva79?sD^i<1YvUsEkSG~H&vFu2IB<^RjzO_V$bcG*0;M!C%SQsX?4xNqzcdva`5o{od6FR66~HeK$$w?W5T(7;vH@sI%wz*z_Bp-=5%Mb?b7!Fq|or(cXOcG-Q4Cgts-H~k8-d0K3aeWy(g_&>CvmEcss>C?pLFE79}cRTcJ9EgaEus~7F;Y2{?S&eG(@hoMTTvkx%(AK>`QS5}@)!vY^jDUzh8wKc76{*DPUzhUH18R_9h?w_4Vy9*O@eW8is7$9x-jwp82MT$U%qeFIGTE?{O^}t2X%L9@JFPGu`jvYlzk98b-98UIZ&r{*;EJ_#K@J6A0x<$Fom1r>MTpn(d6_0waH)8x3j38bfapb=gJ2Y_7p-WEhH%%6ZbHIX_%M?kxVQ}>41pY@C7)q+kS-8>l%j@y#fVxVIRh!&hFTvhG!vJoy>{`bl}V6^Ma5?Dne)rom$e!8&3Xps6G=+*Bk9&A6cOJCmqFjVMc9e6x^DUBkQF^4nSp916?;>JJu(&>PN4#d>0dG&?4ZVBjrqJfq!BWV5XW5#A==fn9?xe5nxr?K7#=m+9`$-yhn(x@0`-|tm<6ov<!j>W*bfRW{2Mi>m-tj1b-85KnBmT}zrx~nhVBbn9eB{Id?%rWICOGkaz7!XMo)1dmi`e^TlW5-1+vu62eyO2#jqGE=@3$ErOCF(0|J#6V67Z$m6(hW+mc3BDI^zqTfs<+$b2|SyRN02@dM`5TygMf8*>2%uf7ld(wRdHg1S^D<F<pnXCq59yP!Y5r5rZDifkWzXdMj%c{#JwD*98xX1Qx*sD~>L|Ls+6rlX5_03%_*yi(A!zAB|^AWYP4mq@)T6Z4I&kJ4D80C0hGP>2VDX{z3T7o8kAtAd=fkF|=6=IthMfkG^$q2xp1_ZQKJHvzWlR?7P`*P!x8!1!1Wj4vcHWSI)9OH!$VJ4=32kQm@ufm=SqG^y35oTHi#1V-hyEALD$xX}enDG4IR^OWbV(d>>fV8%>lYS~_tnO{bkECj1eA{w{ON)>!$*s2~f+R_IrH@qTu?Z}6vFevh^O3pk&{i!V5(*Gv8c?N=B^tia^<^XxKSR>bLSEh83_EQ^dq*o&prDJ*}efC0F#l;5*^b&XBeDHZOf)OQ<kjxq)dUtvps&{!^Sl#cj_eI#a8OFdBnNvU}Bbex~ep#^s*@qrf0FzcI2~nEEzX^uL(mEZu3X!8uMt~qz2K>H{b$dhZxA8h$N(ZDo2i5olgtS|RU`9+hDPeZEUL_C`E$z0fX*;39dzD814`Doj+FAmsUxO48W7T88>nsB-rM1YU;M*-lZ&?yx#)|<+gF+Q6{{apR@l1S*@JaCDonT^Dp0u{g1f)P!AKvSIB$uALVqPJ&MGsvWp*flZA4EsH_QM5a+!(3wvFPPY3Lx<F1kdH+lJS+q7y7c6!&~Y}2%tmVcsYeM*dQ-A5wPtkw*ML=2S%NQss5`nRurzq{utD)+0uhqgZ=8Q`Rk*pI)ZF;1^#gbBIa!)3h{}k{^=nzfNmH_NlNMM&K-Q2%JBt`lH2RCmzY^oRH9k+V)=_H8q;W5Q2>JiTM5!O1gkBy#=+I^&Xpc0J(lr7p<97=tUHYwAAzYyR#x5K`A}1U9gy{$yPx%qoRoQZeG^bZbF1vJo}!wt@Y_Umem)J8BCg|82`%MTuu_;$!~}ZNA3=!`d0`OI^$`URYrZQ@SnSHX=<ex^O;V<7xxu)n#E$%jcTC7jGhpK>N-v;^C@?>=%0}?{Kqpe3<sC#_s+iPJIYY<#KxtB<H1nh+>BU-*D515@dK_iRIg;$MPCMoSW$VE%U=l(G+9UkInC$Fr)mdePB!=O&jq-fm0q&95-O&oC4ZQewb%3`4V+l7FW-^D<SUf=_Deh5xJ+XmTGP(Rd$NR45GUv9s<C}r<FPnS84|UxpB;)eZJH2wvC7Ie3De6BR*yukrtpd+<H`M2^RB20BfRMR^2e`qz%hFR(wHlNqIfD9?Tjx?Q{%Bx(dY$QRn@4ig$Oe|Tvy~+W&kApO?EPdvfWN5HSx{oOGeBBH7LC5|RJ*E;?T6X>4<($k)iuSFBsY_zJfO7~!_&iT-iSwG+LhQ9X*o3cKCDcc8&;2kW5ANFLmu&;f<SH4HgP1YlSLv^>1|<0jAE+4hI<m^Y#Md_=+G#j7m?cCDy>IWjc5QSXz}?chd^OzNB2?j<a!fL{+V~!_QEB$f}uyJBO(bT?`$yI$UFOV*{$ZA4gc}hDE)VCKxf0<j728gdc?Tf3M#RW8!(OhvRF?$QfSn;HVATld{C3W6&Lfv-OfeC@rMcU3OTEQ+>#B>Sx)JO3}s<0m3nZXDKMN7UXDtMV|E;#HHWkCOk*I3Xi>fJa`KMH$?q;(RM2rh>BPfQT-2FG86tjLZSh*$jp#)Wmx|A+1ol(n7avH^H`tFaD!9I1Uul-JA2<-!7+Mi>6$3|Cy{ezBWaZ2hIZ#haaL*1?_fGjijrDkro<w}_6f>#KguOK~&AVt%beRAThq+VAo5@%3aC5;Ny2g98YJj0vBFn2s)lVWL9g`Z}P-_rFsu}mh=LC4keUw99D>8x9(jOK+AH4|1bx4|C7zqT2QjF5vv^%X-OYL0<2M1EO9k4vp&iANmlh&|G!+<p?4i&3j{{<v`D=BxBuBjUX!eOXPb#RMMLG4x%2~?m5Tt7>Sq9sRGpp}x{tR|OeFYZQ}2I7`8gGXJ~_bp~!(oJLrbgqf;;tW9_aqlB8P)zNs!d=hq%)XdXk3ySgf~<~h{cEyyIcNN1ps|Wh(T7Xso`#avUYMmkUVn3z5YkiYOsLpKD^-b08fq^%;R_tH7*M6gu$;?)evvwbEYoiUt)A(Th=}(Cm+^c7Z;~HV1y<VlH*Tac#C~*}hxr1Ld}zk}5hYnJQq4xN{S+9!zThC_y77ihMhooyfi{xK=_qZ2JrMjx({mX=lJIxWfj7^r0k^7u?gDGBU%tnbtF*6B-8(Y&8u3Iqupw!CTdo247B#N6V2{Du1{qog#_@F-KF45n)bX1ottBY+$Y)dq`~vNGq(UeZu_a8s6%<9E+&h$mS`<_0h14ui&>GE4To;4LpGOp7OK)d#LASisNpFT~FOoHL);ap(lhR9gY8ob2AA)nE3!w_=P~dX+G3@_XwT0}qPh1sW-m?ZDvEP}%u35ux26VV@U2fFeGn+9y#eZc$@wAPvD%obJM|(GmK;Q!P4ABP_^|ypr_067Pn@)`7r18oY^%{r1K}kEh4(cKBMYZFDcUH{c!Q>vDNVoGfSftFyo<ML$!aX1S**szkPs+K&Y3;~^3k*A8H|f54M}T{URp!D3+45&Cydd&uDU_I7668}(hkbJ`-wE9cd{$>Z*kwf;z)Fv?%oc5QSNa>7i0yKjI6@Lcj1^e9lw*aPs_G1DpFq-j3OA7TF_?SkSE~J2(xH%xo!ALAKz0sI*X6mUq;037R(dB&<ns^OWn|gmHf)`e$t37=$#28%lVPReDo8ZViG2k@>xLJwvCPyE+7*EqAnw8uh?~y<aR#Eo_bhN`;J@8Ctrg79Iz&)2lOTg0*ec;BP29<GoH;I=BWg?!q%Z_X{<T`D<AobSX~x|GrrqddDPbYbL0)(4m`|>Xf#IEisGkI@RRvnrhkX)^f?t{pcS6g!6Sg^6bvErKStG@-jWT3i5Y00EuRu_wk-D+=QUG&HwgO*Sr{6931aHDwj&9P}&lhaz$Sg6%RMh8fj^$y2(F*whVI_}K{SmGVf?CNIthwrXS1m$JaM<{;MQmGo)}{Gs{(A~w^bi$QJ87@O%S58(ch3<VSui;OK-UB%FDPU)rC5AwKJz=^ga9&v=#;$se05Q5MTo2IV+7TIn}JM<wWpje!Jkla#qpq;%K$w!Li7>e)s&okW@>6@M`70}Jy+y3F!ka4Fivj`quuP5q|mlSY@IOL42Qd|#~pP?c${2Kl=Jf$T{7tOFd`<u<4#2@bU!It!<wcS^dPoI;mhqJdo<4CQFVd~LkN|-gFOq}B&;ozRj>s}u2M3FrGrjbIsTnUg!CR6iBmXh8w$$Qbus_EqX)$fV=`-w4i^O#*Apv;dq*3vP|*aLS|o~wIDfTk0YE827Poz|^#vlR$7@7tq325KZiSy~Y<I1_qcEuz5;8W+gv4W*)AhL#ieQr>{6LWH@x!*{`H_q}<SVkC%{W9mLjwh07$w7noO-SW0+Zu*a_|?MP+42>3s1kmotYk-E}b4o0SHtvSrO`)caR61K-C`8@v@wLew_UC1*#25#7i%N0wvYUSqk+{bTS`4@=ee56zWb(_qN`&9XzX~914x~T2J*}EYh$Clsun1w4uGI2zUD-u6+3`UqDO8j5tTfba3Qz0pMq#xK8<w{Pa2`zLWdE9b3~vQ%ib!ZKN`6c%S5CGDYzzcIP)Q4Q&L=$w{Iv2ofSQ&g;QHOly%WcH0L@_Q{f{0k8KNi6TGF3T3TIwc3u<xaS}f=Vg*tu7`4nr`@B$mGh2o$6BB+m#Sp93vq3IuS-xzsgM>8-?bC#=T`EmZ$Nty>@Ao$Lu?S%1_LmGfWp0&8-#_kb$dNu{WR|lDicK*#Y5<lirFgi!rul;0*;piu_l4qd|y$M{9lg16nGS1fRT}Gk!mqBO=wF<uxxB&-ik1o7CT}2pCNpD?N0*9ogFIz<!Q4=(1>)b5<*DO#b<t)?Km<I8gV;ea<DP)c!nemPp;EPID6zw`e@w3;FJ=WZE*E<mH*YOt6qHYWuk8hQA#d%Y(Ivmtk&f+TY)4=+c0eD0%{bDmI*--tfSu=EC49|vfCo1GO*_-ETE=grLvDiq7*WaQ&dkxxo1-=i#`Ne@)w(P$9}K49kKKrw8cBaGx=jTC@lKMSv|t}Q1%&+zie?p9`nfFpb}dkh2md+VIEreTEt81ZUugZ4&3lxZ+<QCPD@~b0Wh%{A{D}%Iv#-UQKIv!fuG|6>N?lU$u8mivub)0b+XnN-KkDp*j)P&Wm76lSxlgbWZXecURYo24cla?CrzMDSWC9V;lizDcIM7D7}X%gG&?s0Zg}-$`+gR%%wfWkDp|klX;*~6V$_J&|5+_u%&x!Rs)fI@AVR)5jjB=YN8Wv;5NRQ+c)75nY(dpzMw1+9I@LJJ6nP7~I%-L+wP<(>sJwB0e0WHiJ<7cA*!Hv}C%EM%l~n*;T1kcFDEHN6Tmy63k>ExdIrPR6%WUMA=P)>NnyE{%Y)c`Z6w46}Wl@w3K};e)l-u{qa+h(6{%S2p16k$;X}dP}wHZI8bH?mT(qGBSRV<=!-e1S7m{GJ(dOC65v8<l&^<HyiBfA|^HmfK1I}TC@5Mnxi6l46viU?ffnKM|>*g}@AD4}N0mfD&3{Sjy;jAGjKO~)p+D3w06>ey;tVfWWMmAL?P^|iY@l}^I68BOCYL}w*IGi66+NF{P}#p3|G<;^VuUzci4OH7y^N137aKL-)66Ol|XmzVo1zs@vdw6?^8`K5|z<jAo{2CixQ8a|X+E~yH2N1`6o`VTJpCql%wBWX?1$!=*{DZ4OrYHHCLL6LJ3{E*Lh0uU3>c>-_)8+;_`h-st|f|s$#P{Ka=Yn#YraW_W5JqTYXjT!BFRtd+%|5{dEB<$Yz(Ibuqr>LsSZgjAQY#CM{xZ>zt`*s+hn5=}cO}ejxvoAR1_>5?z2n{|b<VXJ8{CV+VX0Nz{FXU*^B*C&HTA*nJ>3fA{dVnOVnd9ZSYQc7;d996p74cJ_?%RPU2Z9$eGU8->^3m|*QQ#&qxiJL?X4A+rNk4ndu=*e20}*i9Yc}f<ivZImW>+L7M$)!J?|-H1MynL{zzX}*6~I7ex@$uwCc-`?;0oc65|~Y`AP^i03IhPfDRO{wqd!upt1AhurgSV{Pj(b~Ep)6rD=n7mgso9+Ia|i;`ho{?)zP=wv;$R-ri>wnCVmI@Ly(oIY}lhhtGbQPSLhI`pim`IKoV949PzZ<^4{3h`%x!ndqJ_lfrxADRr(DpOl`f|z4#CuzmAr>w3K-~8DzYmKVkB>8InQ(;vP4$>~aHvHL@Y!kQy0eIJbRRD&364|J1oM(_gCVkH{iXk{niYkxUBtSX?K$fF@2QitL7<b6CoaIUSR(<ABf2?Si?aX+>0^KsYvJJXY_4-V43AI<@Kx28MQ<KJ9VOfemBf5{;wcSl~hMuqZ?wCGSLnAfK6pDQ{EjJeW(CNomT2rUYRMX<=GM%jFZ-Uv*FnPl~#$X#<bJF1rGpMj0L;Yr9BJvO0IClxM>sEm&RHF%_)5Tiwg?+(+6)F?d!V$065Yd+tyBTwjN^xO$$G6)dxGH{{N5D*Dwe#@%295ed}2oxzo3tG|IsytnVpUNqO`q&v!vs1YAcAo5Zn-3()PpbT0ZMQ#Yox;{anff#Q=z%IT$$3a9X9_S2z%^9rY%}`&b6{LMN?lQfAaO{n>CVdp1$Ap@WRrRs$7etjK5*gIupm=i?v(4Lda>T+n#S8yAm$!)mP7RT0Whnqa-Eh<!PGK&m$$Ol$_9=W<a44pQE;S<PZ06@UPIR{;D;`>yh#>F2me0@3>N)^p{W{(mlZfJt$n2+^bCGXNeXt_Y%?OeWM71>@Z98T5a`J(z8uVx_2-~GO)kr0x3Q<;h>gYBSS|-wYohmQG>Mq)1%pldLQB>bHG-gXofN4V{vr`($PTAlLh`PVz6W<cxFg7+hEwhJN)>!|nI15(%$QE>L5XgY&K9W|FvZ$9+hwL(6ppD0T?+PgEjb4?dQ$-%ieFuYoI`8ToU!dIa-jOr1Fn)tN&P0}o3TUO5<&~O*;u=-p^N7@p!-F_yB?4)=Urf3#S|{fX!oTQoq;WDSy0_Far3#6W;~;+J&w-75f8IK0QfzXT?;L^h0{F7ReI|rfAgAfVMOSc8mMUa0B+08u@L5S1NPj<CcH^{oe54H_fiN!OBF<w7SLA`=S?QIi3o<r%>e-?N$4XS^#Q2+<ADIuvXZ|IFOHnnQg#*W+Na!h{D6Mrm4zk8$jT&?4jgz1N5T%#=$(N2@WBi=U_X+xRmjnC*of0`#ffSQu!sh92w%y^3lMH7qiP%KyLuNSQUy0J_fNVS$wh+&(iXjRgDeH0%XaqK?+~9xlkhA6v2<1=;?`<r6S<SfwkdUgnR==E0%EXTlkY>w-5xQES?1nG1w{Lv!XDFX#Bi;)9=*P@5ubW3DfPCE!j~A)vR1B#4o7cGO7XG^TS(tJ2&vCu|EmCq&TYA*a-bEdfGJdynqJo2PPr_Y;jQcShjtu%kG%B)D)Hfk|>@d5Q-BRC1EYA`<Ad=fzjgESX1rGQSG-5>jA?z=W#JE{`#Hx4*HsV1DQUk;19fLyV?#8Mk!dx}PTsA${ZoA(;q4@*GZm(H-v=PUpRDhp4nTNeu0;cw6JZ>BEFSt>Nj+POiR1!I)llB2adRVNC+UKd_5OP7$ta!@)clEOThFa<{L%xiNGQ4*wjrNm*Li&kocoL?RBFKuDr2I4=VD<*&&weBB8^DdGPzVJk0tL`G-YwwbZcdX8H`|cocfBy9{17=|pFu$zizlIoSC=V<tAG?-vFI3D@pkn~0TDvsk#3C%LNl<h2wu8bJMDd&atRDw01r;>-Q;y!GCD77pj;5wgoMqad|np$EsW{YT9q!H=9Hl-7pQ#s9F(NmzGhn#Q}dUO(X3IM`|AWlyWBU-@XHi~9v17jkOH=~c8_soK*c{{F!EpOr{Y%WxR*KiQ3kEhG=Hf7_=ImRG>!)(Hzu>@G|ssXOG#d)RM4Lcd%tXu6R4cWRbYj;Tpbc#%f3A4cF0Q;?QnJm&ee~dhl9TH(^R{AR8-#)x68PQh}k@*KKzoS88z5g@7!~y3|WE<(`hsbg_0nnjd}4m5Y}dYPU!df$t`vIY#Munc_*u;olZf#I0GX<l8O!U$i<HUHB6&*{DnHH@r=3j&<&F^i?T1-h;&Rwz$rJgQt^i}5dd2U(?I%aK9ZSm;=9$K-$cdE^d?}#@8Js-q=_r@%z|rS97;ZY(bf2IcG9M50d7YLekI-e)!;m8`OuzOfz*Y}edJMA-BaSlgTYF{VIp+GW1BuI(Wsf8;epp8X@+c}$`$)@3r<Tb7|nob2_WQYq?E&@6!3y2DW267R=d=^YKjy}Sc1dzCOms!K6mqW5`npY{ZFOw_y2T*4tUsJRjo=a@?)_Q6;Tt^IiB?mJT;!BnuFtPx@J*N*n@H(E>t}CFS4s;a!V?QMrvo)iqcsG8jkzOI3x=r{}Y*P%8APc-$}+f%qIxG>D!&d@`L+1&e7p(QXU8<T)&S=SY&J=4Q$}l#wg7HqO=toh*#36-Qz6ruzZ)cLnR<A0SEP=oI_09R{Um$U&khj^ZECHqR_K+Fk7=`6Nt<V5CwV8elKJYhwIy0GDWCr%slOhRs|bKP2`iwNGjd+s!vzF&RSFyf>BZU;G^v>IzGDP1TiEG27hvc_m2SoX)soo0SAtG`Xy^CS9rMtcyJ8d(Y4N;Ky%M+IKneQhK=|{=h(H~Qv*lQtt|Hw7+Lp6C`fgk_;=PH5OcrsX~+1kYi@F8GT%L~mjd_*!T70n=FC!d!h~m&R53QCCZ)gMt84TQ`nk9mCdw1x_H-QF0LtBwxPZf&^>3K?Q}jR))}89?pIfD-bl_%DfTB;-)a+=Oz?iJ2&4xa{xKF_2<DOOWJ!crEHG3#?Lua_sD?2~+kvR;o8-gt(Z-%~D_kPr^Y4W`xaNpjg;s;mH(IB{?a?IB;s@4tz=uvd`F4Kx*Ak0R1Pz>4%fX3J-|AF278ZFfpuxY)GX%j946K^Z>b@Z4!hLvFGpgGzmkXB-R7h(g>wY9p*)tA!H?Sxq8o2xIbJkNf(9xPU(U93QO<J2DGX5%IS#L*7IuqEqbZIZbAtOV`#<ZN6J6j$A{Fw0us?tXu@t$QR8-)EUb;X<AjZ7_MXpM5=<Mi{l6EqvY!$s}kS%CAwj&pzWdeBs+HKitex>+|7;{pmRX6raDmb%u$4p9^ybq~9?HC)S4Jp*nSEcZozLApW30cR}3{UH*#&Ry=UYtL3>%RzS3J5clzHKy#ItDg30yy1;Xg5D*7%KtNV;Zz!TkWDst&Gi|A3_pLja&S&)RQ%~N<#{mEUony&SnDAM~(}o!4(n6g15S~~ayGPCg5pA$|0Is;_{8<4Hfh-V`_^^*cyuHTjQm7X}{F!fWH>?<BjeKA(!~BW1<|?}e%Lb2J?5VxNl06(CY;R54<>zBB2jeV+NTu<;iyR@N$LHzKumpO42_I!W8pf{+RbvXNKeJCtrVTi3^4kibNb|XC3@pCzgLHM3;qmDEO{Q=ij)bLA|Is#fKhk(wRP6vAx{1P)mgbZ?xq#sNkbrhUAU+4~-vxbU&?&l$a1wPcmCV%Vc#yfDQpmc5&c;HlnRzVc8TdMC^fCBO*)%A)oB3^bB>?!OGi?8St+Gi7ZKB#<ug1<{%<dv|WB}9fRf$jvR7M9IYuDO$Xb0eaBk#*tphJYVqam>`RRow7QV1gKQmv-$gB8!BkM*8nXM*@_&>(sy{b1cfWw0=MHd%2<FE)%jV#}sE7i+NW5*ymgy_iaHDFWBl#<5<K*`igH*}F*6aE3y&eqIc|Xda&}tY)uH`@3S3z!?t?6%X~&qs#FIhtF=j=V1XHz^@DTg}3o6py*LF%UpsXTdXq_P+VR$H_m`YjR>4xvETWWfrn@AyP9(I6bZQbr^;}Esn%MMc$sdMv!-KazRj{ke!gCsu5N#Jb1Rd;wQ8M_Gv$ZVRLlf7kLB*5kq@umght5+(=(u~HQ*1r*kRN|HZycWz2MFIn*YF<)Z-k!$nm7V51tj<G-UnRc^Yv}3I)oML0*t{7xC=K)pV)MVm-gRb$0^Z76qrb;1cj0tHKaQSgEN@MW=xrI;x3QdPN25W8CGBKh~2mz7q!>j7(RJ4(6L2h7M|Y*^=)ELp45kI(3JfvRs7r3x8ip*DXi~@aL{Y37c&77Mt<QxW#*7XsjhYHfHWRzXu&7Q(bA}7=_RS3WO|*|ItB?4;8OONJ?Fwi0hSN0AoPmV?`Y`Z3DC$k;_Zl@gj@wd5ddAhoA`ExpW=#8{Y^xW$~D9hRz6ujygTZ%U|&URRW@UUIN5p_#kFr5i%4wb}a16BbmlxHGHrHrA5;qEw~`~>Gq-(C<9W-z^0f9cYtN?+>?@b*$&+i(!~BA4+8%C+uwGEpGL?2PDLr#ojE*aQ5)O&fa4<!*=%H3$0+|@`ga-}_I<Z&dS;0tG&y~gM#dn!JfD(^*+D|lF_3h|3HQJNRXWMu8T~u{Lf{~=YITS5H3L%v%8!PWqciE)uZhBCoSHh_T!P=9A^sfVpwlu*aphP$dIYBCa}R)1V<5t;$C%mOq}h=fiG@~%;H5M#pDMfcFggha0oV6b8~F~50HRzf<I`7lzhbQc09<)GV})gDLVDPHGj-$=mWPj$QeCdwUk$L@+`Dt1Lp+2)VTavt@FFpQKs_}MYjJXG4oW7Yo=fyx>gY6{=0=S~h)~tU*{c*J+4vaV2A{*6yia!pBP>NzPe%Kvz^Py~X>!oBN~U)rJV&JnQsn<!w|>bsmL%o<z4POpD2kY&Gz3RMV<0<hBXOMA&i5HSg6Oc#YrY8iY+k@<59`&_BCg4qKY>EVcE~1Qkk#VsS=;Hp51fiLa@|}?h6|al!TCJ7>;OK3-daw6&(G@P!l6#JN_&6}FnPZK(Nf{Z1Ns*`?qp9KJqV$3WKij-0sb@yU@*^SZA&AbX_qja%AQtbdC)PQ^J4R#3lVzx%q9S>fv&Z@G-0-QQA$XSRj}Q^a!?SMN00N!;?UP4JP72jWcHU~OquhgRiq;u^BnQMca=dNLl5G=hI+C@s|^=dX^%j__J7{GtxH=mUY*SvMP&|3qsAKwQN|-i?cNOUPd0DX6!TC9!vQ9QcfR`fswgu4pr%?PRyO%1Y}4bs(NrvEPrK-ocTnvaEG!<Nxmalm4=q2411ZnGfDgt92i#QMXUh#47#=DCtrw$L#4m;kACVe&FJ*EZ^8zPG+<iOlQ>1=xGKA`zu{>bPQKRBb#@Di?M<Jp@_p$-)n05PD`#@t4K##rz$a`vN1`0>t65(oNmS^+c=4nSKKC!%>BlI0ZiX}2F9J$yjj^@N<U<XXGkQvLliY8!T5}vrOh5Z6XnH{ijf%MWU*jmV%P+5eN3JS3n<lB%^(t@HgbOkrLauHwDgIwAa{itW_*gD(NL9YGkZcZ^mlYiNHF@NZF$y|_(!zG3LC6xxM$dM*;WtAUWP+7@m!&bQQNrUX0VuR7T*pf;n$U6PF<A1s+N=C{plV?~3)`A>g2d0I8GBR=8ZodUoE+D?J|37KVunDy_E7zqJj#!hP77OM*uUMdtjP;cGL6cx?DrA3;UWsO|CpIkq&_96Rfd*nL4(N<<ve3fMKcb0Q!GAe!2)1I4faw|0xPmZfc}qfBCKIEiq!%Fj9%X-SAX_L_stSP@pF@{F^0K_=_CnS`+$2-zx-CPpblZtYt~j4k8)GgP@hMtx5*8kNx_0Pn5DUMvAZ7S8xCx~O`Nf$yrt<{^wMHLoynX8|BDa+vVi#nUQKjbKzRutHZzNS41MRz9o|s0Xet<9yb>tQZmzQ(YhxK{5yhfv=^y=q~s6`NYn{J+>>T~QQGr}xnsMLD3Ug^>!HJKA9i?Y~@?#&rr2-*x7avm+I)TT=%&;C(2gPT8K-qe}89ZtS4YYQREO^+;Erdi=MG_%1gnGVKQqgYJFH`v(%FT+JL_lf_baVcoCm6t)NV07DpLr{#Y!6kqpOt^2|bgHZ9LbKAFn!dSxl`+h1#;;XZ+R2Si6UPlz#<fsOutgtay^lmLpf#EaD%Dc>TB#-3__+i}e^M8rTyq`?N>Q2F1X^mU{^W*W!en2T4hZZ>Zb>n57|3S|+O&&9l4Q3I`0$}gk%J_ffa*5#Y=s8#!`$+5tN&fe1L+}x!nUJxPLV;MN__M7UpBukJ39&`zB+SX*|CtE{y9eHt%<77wV{M)ycJc%B$lS>n~~7Eg1iKLC#Ku51G~<bUbu=@#XZxKL6s*Ja90oPp8LF!?zAd>0A`$-ASeUHp)H^ZAcfQzLi`&w1`Ht1SN%%_|JYKG2#I#?r)8spwNfU6J6EBr^Vd<didJfIB+XpShW2Db28#??s>vAv8XVyYB_n#2N=RSw6lK{5&mP2EP(n(EvnN0B{9n?uzOnj9!7ijZb3{M6#9?6%UjJd<tm*wZ{UBEzr3^O0ro<?ZT6b`h5jEr=wX9&O<;Bl<VE|(}oNfuKXcsc=r_9&^02;wqp)MaB^0jCb-)c8fq5M&K_#JafQ{?$d3z*xuOtJlVuE(6qk_+qhoh0<r=r!q^RATL~d2d@uR-lFZ&1#WMKF=??lOg<rHrUw<f<-lczd+BMuPiW~PyXd~#kNRyI3{stfq6z`#E^pe+vm4-d6kr?W@qfsd<Ux4gnr`Zb)pF{rQVRgOd|zi-2d6ji=ePmOtrH$72tPpEZm=Q=Xi0<b{z>@haMwiMdG1}aUE@gXc=7UUJdQRW_O}uD<T5Z?Sx^;OTr=l#(yoS95lUls8jFa!ok?uKS=7cbGlxKur4Vlw;1CN!YN0f<icB2QEkAh%EOml?J+<#9?{$Ok43V<Fygg>;`dhe4>(?%M++z%USSfAkg^A0Mg0?$P&fBF5pF#%1+|me;P@=uNh47BNL6F;TM9PSbF}P#B1C?2=rBAuEN0;uIwr8iFGK%Bu?cD%TuL4MN$af?EuVi}Zy*mlq&o2fna;1m*d(<m@>D=j3nG#Re|t`T8upN(w=sW2yA$yJ4Me;Cpm>k|>{Dw!O70!ro+|<1)LRV_5P)i^Jq|}nZ+p6LsQ)1isR(-}dCZqRz!8718C5eb_kztR1YTJWuRk@!P6r6oj+RY)HnexQ+`&}@ddq`Q0T{kNk|tET+SeeL=mGH$>)E`bXzs1>#Pucc)>F7qZFOI(WCLpEE5g+&6hk9h-*Z<2$*Jf?k2stNEN)zF&kJoGlqu}tvIRaL0H(rp0O=8{wUYdb!=wMnCTvTj8)s>Qth7U5d@R7b(jbs?wE`A<VOu7p{l>~7BB@K#b+menr86tXumyf-`zIHRQS}uRW-EOXqnL6-@*7Fw8h+si+qiD*m~gG0->`@pf|Z+{@AVv1?+CObJNO6cGm6b=r#_GiUNOHEzK}0&*+L{yn*R0w>4umIO_MQ-@zV%OqjSQn{4ddzmY{*eQ>Jn9B8wstc0;00a{>UWG$Z(>R~>wCGQuX95$fH1>(2jCq_s{iS_2tDG1$Cc-eF1azQCs8xi&Y5kG-W2nBQSs=NSFR_kW$=|7R);86+w7!Ev!^MVcH`r9-CE7vD~3{}py;;YFOtBcj&hF4vQ?KXUJj8S0p`j6JLLM$Tx(W+0Rem`!Q&7u)5f3%|t3UTFpA5$Na??hl6e&B`9cB$kz7|Kg>%%b(r@O_g!zRz{7SN!$if0}!ai%^wQ^+YRw?*-uW~Z|cj~vMaS%ame*XaN5$}Jn-1e+zp*fpYN;zwNITx;DsJ{=panI|4dY5p>Zv)osFx#v#xJc#2n&>RrEvwz<04iq38yT2`nk!QnSHVis(REnu%zS&X@AYldff9&0^gWHaCHCmgXN->{;3dQzYwnv0C1(U)he7lR<gxj!L2REue@}hTfJB^`Z!MBwhrW@8!hR1eY=TYHC}Qwgxc5b(cw^Qb_@^svQ$#K-)(5?~z@+B1`4UI||s79(4D4jpPyw8Yc`I^GfJ%6o<7-MK>XjMU~$>nr4HZ5-hhNCU<#*E%EBA2?)^;CoZ(ECqhEDppWiZXic;+n8(NNSs-e86x>BRPlt?#yjsCNuT8dr#ynu9j|Vo(;0VCOgPt&VAOop=yT<`kQsrBj_E~*5RW)Q}25ljI%yH3#djg$^B7rJq=FJFqVHvF_lu3$9zbX{qKzCK1br4sa0p=WaQcU9vzLi1f%`#{7yy?vY(Sk)GQmx9ZM|$_&q&J}^P=MFnfmaV#RtHBCQ(mMARSgzh6oe?9b{@S&sOO<yj$X^Ooy|)i-=oFcJd$pmdGXLYoEFA6Rg4bYD0;ojhOo84JvC$ZsFl{8p1#(fjOfcyugG}|1`41btTc4jgpMO73mhgl*6GPV&F`St3DHiTE__@?>^kgc>%#3`M8fC5TWOwTg(FAxdMp}vYX|(kPCQ+sWPQNNR%|-A-4xOtpMG|0QH5es1+dCgn6sL0cW;%gl2oRj`*tX9?O%c%^*lUt(S9N&N;$#(O)D=rY{Pbt2|j>x+Zr=A(m3R>4n_maR|q-OXElJV&g&|&`H4faPp3ENZ?*jsu-hyR>t`!_;^0^IgNZUXNloOjvF=BFQ&}T?%sr!~)iduDswT~94Wuc5jni_3IrNHh9lBAh-z6EN7zkt2xK%bF9`{7Bry(27yA#>4z|vLKrhV4o_6k)~EV8%|oZ8!)Aj8*(_v*V(k27PJR05FohVlqN-M8tHaB6=lNrUxT#-7ka5K}>(j&%2hVpH{?@IOAVa=inEx*mK>oe`+4=U;(8crPq41&as$ndb#p+Oi$1j;Kpys4;@GW@@S04nEA9T2`#MZpcuH5`<IlAv`gE5&qwRjQkyQH~Pi9#Pc`I$O9i$48e5^xhBKPH+<H0V*f4m>8|u*V6>7PX(#Z0;z2S0(;$GOG5U1RTI{ovXJ8=cc3|y)S$7c?Qm~V3#&K2mTyI&(`<LoQfy8SwVw->bL%qN|C2GJJ3tufHY@1A;d#lR~qszV>4@KXQzuoL)@?u&OR-|I;+@Wx902Mw3;!wS7YS@EzA;anPQ-80U@HH%7-^5(mIR{$o0Y5OuucU%1Ab6i^Iz3*ag<Nig1U0Yv5R79Koa+!?9<B|#fg7e6xUku<Km=}syBKf|W8t-r;}?`&0Yr;Yf#(ZdH>m*cxd*$F3EK;ZL44)0Eu1v{L-2(o&{{<O>A~=hT^^H54?wACA>-?;cLL>OMCioT=M8o*d@fijJjmhrjy&U`=$3>=u9*)4oC;hO&cGv#7eZ@i=JGL8*&~isV<U~OD!5!pB{K{>VD?Jn^?ehQi=Qt{H@|Y#J+UecRo53M5+SJ&Q{K1y_;PAY`0KMHrSDe@Ox>Q+{B+5fk;)j&)p{qhG^Ok6m#NxTBi)1}iDh!7D~cC`cOsV3s_I@t=T&Q+qi;khbJQ#}aC<tNwg@ll&9^xNe}aM;m3v;kEQsc0Yqiz!*k9GyPCIF#!Ox#*wKS)Ya8=Aoy&&|p_|&_YMBn<8$u9z=I_hX!A#sA!jQaO7tTDO}aXa6RJw-<U!cQ<^Xl%8=7@LN-D4e6f;;r4M*Y=OTif_VRNO3F20||0YTh5O00}$Wrz?5d<S`zxC`|Qh&LTYXKG!idsYY-<1@cxSsRG{srr@~XTf}K%gM)e?I=Hb|{Vlz$P<3$rl*PQbCRDLdtJ%s=sG=YrI=NgxP!E_O(AU9gaR+5Y!NQI<<y+C;Q|5*pmpXV;-D1CTXo;s@d7iPN=Xn|Hzp1+?YkYoZcnt?t*PSpZFfd(Gc@dY8LL2-&HF<o)CXuJ~Q>xs-qpiGxS7jqN^&VUc*8Bz1XMtq*E;l25rq``~P)4|FN_slhr5c30e)?JT>yd0$Z_B`)^$#tRntU;BC`s5J{Y7T*jK?6FwOwFPyL~Sb!w|A+k5<;|!^{Ynjffz2%8z{R2U_-VDxq5r~iy~XeYvIyuAw#TvD4MjwPl=C{3nEyVll)y9hPc&Zy&<70RIj8X++T)0Rw5_}?AR9uIG47`M5(mC9X6IaMGZmk5EZIaez|t3{-{yiJy4%&rB=o{eKolg0><M4O<R+AJSC>hF!|?igq12Vr=boh!g(;KTPjCL%BE7i?~|s*v+&cs9LM1lqxjQ(><%*kpJ|(yEx!a+^RNm<RqAc7VpVdzQg&S)fl&j8*!K#QK|EQNHqCx&GeDG4S&Zl48Hxl=#-!8Mc`eYin6=LSdAG_4B9vT<wTaX$LC5fteRz1s$}HM(Qt~-rWhMKgj#%FYZ+PjmaY@d4Ok!EdgSgyC7WS3!kI|6r$ryx06m6s!omd&vk<UNbBRBNt5up5{lGvfaSF2qb+TAI{_B2f<_)_>6vXK7m0AMXlJWV2#Z;I;fRvI0?Xd&UVDgT9pvZU0(p<55DHrTR`-i7Zbeqtb)9G7GL#JAXCFilQ!+FK-IS)sUqy$XsJg|ucz6R9P-!K)@AL|de?{GdmPzX;B8r8G710M5>wV^>=3v8IwQ9`4VAH#UITve4T(QwR6pZ&00(8-7A#MAPpQXl;=2a4KRlNd~cjK-5Z>l-SD#_kj9GLX@v)Hq7>OpKfTq1lg$C(+KH9K6NeyyuOX5b}1w3WX2&Cuw(GP$%E80XMzXj(=S_X2q)o%JGWzk1JE*5_8g4wU=uAbCaWeM(XxQUZwz%&k??gt7GYV@q-K->l*fP>6U{)CrPqKnr;#@Tj^?F(Eut&7oXB9KAhVr~NGXYYCBsc(Va47bEw^KXzf+DLsM;2MJSIYww<&m)5VTY(+pgo96of+5Nvzk>v<3_R2<&kWB}f}aZ|2A8Rs_#DssMuKVNE3k6@`u~EOdy97L|PN3%2}#y5_#tgLkn*QQc!hn%$9SBsBe7nl<ukVR%cr$GZ>;t19-TZM=y=1_sGW-TUBu{|D~?`-w>ES%!25bAIb7U7cmjZo!_9$BS#=M;qa&Amg&BeAtt<j>yP_8&6y`c1NADuhRIm^drHGT8U}#Z=8fmw;VCbMk1HzsmWus%L&`4f<tFR7x3P^ktjy)n)+7R5Jhs2bjo3DKugM4h4<HFa-FxqGc4r)DZloEHRj@_Hfj>%aJjo4=|MjjUjC<taorv<F8-DnrPDy9oYtD<I?5;+HdGj?ZRLwhSr_lmzxWHkPyj8J4)Nye8i*^YOgKsz09b_wZYDL@TetbSgOs_<3^9vN#MI`6W2L$fot`AkLqAEi`z@d(*~vYu5CNiGHs2ECUUdA%bDLmg-3xB1LdmV8P6*igljg`Ti)X0SM{YRE4Z%yLat_J&Du5TBZyx~&$WBoyH+qpDlwknAL(`VFqSQ95QEZSJef*;b8q0yf4Bc_5Umx{ZOx7mgZ4DoW1|*_e{HCM{c>=|_-g8sUiPmo?{NoHF?@Kc=hiKSna1g(K68439q-4huPkxj5r0nB_R-D<LBHfV_@^Fxa6a?c6dFJ9&BO-Z<u<Ru@E-!|pb|c_~4FY`FB@YMl*tjU>EO7zjQgp1@zN_6*{U&5kfLLc8k)S_^)Uqsha>A9tl0xhx$z<>E&K1<_x5eEL=G`muyc{a{V2YDtxcu@&w8iw}0)yk~n3d+mfG?uh#<PboRJWWlv3I?jISd~>h|WNw6cn@Wnr03yDwi^INJ%`9lR=4W;I+f9R3rxM7QM>eO+aIbl$WI-bdhvry<!Fs#?S>c&tk!~A!L{@3g_8C$hX%qu$rpDROv?`x9tC_5uH#gm|8y)$KW4Ny)m#!Q=}%jtmbX8S4?%ne6QZ&IC1~p%cL#m3z#tgGo?}_LAveJ%x*j7x$Sm1OIq*$O$&6_e*boa<|4f9hUQQ5I))t{2~WM6VZl*cvGVMNErEVE>6EQ;+s!u>9PIcjmifa?8L!X9@J6RnqVlHEx}gbHL(4JgV{02GuWoZpuko_nrUZ<;%Z*YIgqMIK*rU5Z!Yd6j5HR6zkfWz{{NgR9Hb0nhUxWO;|6A_FZf!c&L?`>Yj}fhW**rh+@}l?oYYIyZ+4>a(r5olPp)`RIO%Cq3Dlq>=KrZ9byMssHj5W)Z3M>Z$xhVN$yOp-de3~D}n(`K^Rt)D_&HHo5-2k_ox6HP}<B<?sXlce-(=Gqb3~H~PB9-_8P*|S|+5g>FHS<<~ptRV13Bbq;JX^<WxcEMsitwe|k>Cn?0^>*=$VMC}d}?JR;8KA=&OddSK>nP&4SXK4Cg>zG{i5H|k?n9riAyWJClfwOqcM4%QJX5;#b$CpJu6`bzU>^PUPFZ8;T{%3aT*Q8ZW_NhC4arWhZF(aPH^b9M4aRirSgLpH%ClEuO>Fp4Jj098++)a++?o(LqFN*zN&A`jfSBdoC%)&A>|SmYKroZK+0#E4-tY!M~444uB0dd36EQ7A83aq6QKlq)S87A<Zp^&ydf(_x>)$IEu8t8=t=NQ93=74Ed?Zh;-2<qjW>i4&Wrls;|~>o?JW^2D@OBlXNg3dM}wBjnLnjB31_?la}Cx%0El50Ik4S530<bk{`T_~`s09-hR0o$6#L{I@gbRpDJc{94beM+5+*XwXJL3xq(D*}3#;4kAAh;@QVnt38Lqiq0=B^ObcCpzRMJ3!y#Xc<Vu8|c{P`VF3kA|EoQMKna>GIkeZY%|8!cLA4~vY<i}%g!sjDl6QZ})inazypy`LTg9;Q5=)m9>F)nWt1T6XYRD2D<CKg@Xj$9xYbRuZH<SA~;mL*In~H64g=f%+Ca&$|6Ufppy<Dg|z#BfivC>ORh}2Y^X#L_Y*YK-q(0p7e#{B?!1X_omW*;QkNj0d2t7Eybb_^?z5`zB7xwmF5;RAjwHSgsdLxawV@}gwq1;AE>aXvscEabx9&4{m=cc%XF0Mdd_lUl&4c6caYZzq|<0D?RpuR;x1($G@yo3(K;DK79*fUBdG5llU;7R?8p%guzOLY(|_jPHs-|H489m-^9FA@(DuEO(emEJpQZHO$v@~j0|;rKmEEeC;ZL?TYJ6ut7)V*?EhVD?eA^&s;KK)}Kz#8O|M}ro1Mr8&Kj4SjWSEgKjwgn<Xb~X$!iU75y`P2yzFFCI#7|Ed`MdtD;LqTlU$v#d!*HHxM!sOqva(WWq6D7(s+@3O8n!XSJ{Q^uM-ZoHZy#j8JQ@?23IHwQI-Zc!L4Ajs$I9@2soy#ILEI&J0Mng`7V&)qXGGof%-3D}1pM~NM;)FpvATG!aLs94;uvR?dxGn|lOBDdhl{!soRE$~E)cX3`2QXNM|fJi)MZ1mRydnKyRYi+i@SoHp!Tu~v&a=5fURI=j#@9v>dl{K?;QwjPJtl!`9wH9^$L^tU@6+%WR>5Zzd>f0JC{vsgSDEvogC-1ijpsgo{zXX(tH_M?ubX^BgELEZXA!Ms{#!%x|Z%|ob!l{t%*>P-DvOmlyr?a9SV!rKQ0$x+6;<;ZbTeG=JeqNsP7Cfk@k3|MP34vJX?v|NX{Yqkea(XD{ek2D6iq96*zQt|7U&BDEHFU6iW^`*g_2f*Bz5l1^Zgnd*`-0uj!!<pt6~<?w;pi?)o3WG=%S~X-PvEWNz0y4b=<a1^S%y^LFlWLXDk7)CpL)skQoon~PI$cg7`xQwbfzd<VfCk+id8Gl(bCq60UA*)i6mU#G;uX5nmoI^Dcme~-%2A;)&96|bnA4w>qRn^1PHbb)!_WhJN*C{q4$goZ>oaXXtl_znsB%Y!iDXo)ESTKh@~xu(K>5we<qEAIpf+d0!J=x36ys>SA?vyG#fQN$Ln>rDo^wek3jMsCsWk0!@v1xYc^1Os#j#RNtqik;)1W-BWzJO=+GvYbbbtLZ_K)G$fnxz$jYChiVjktZf!(W(@k7NsnSfT<r{_jrKWpbo(F!``HV^Q^Y;^Fftft9{~4dxclk@(D?}pW8Zr+u0(3yQdy5jo##*VaQfQL>CB}vozxrU-|Lu(&{cQu}Cc;xw^2>KI-I_SD6M7(WM6q2@y*SR<{zw61EUtwO;LPsxz43ESNa0<hM{uq2@k7kl~zKK+hKIl>$RzwYt}xrwM_WbJ?-{yACOxD9$11nIKqnO*nNA>Q)k{#0`L`p6=kzI{XXVe>V{li9KmMK);aa4AUjG>+x}Jtr@m~r1(7Sf2>_~VW|e4i-o}5vJu;gdCrn2H){ey7p$b`%Vk0+yp<k||N3E^Fa!w)a)TfN-IwnixiwSk=h1N6RVh`p4q}Zl1s6wn=7*_~wK(=7*q~&PJd5Acx7Wziepl(3RR(OX!$ra6x-57SlN0apX2>}xVl>HIIBU#X$7oZo2xfeDl*Z!NQOa4`;w&MS*Lrnb<Sv5ZGf0Blx-&f_$WxMBbDGUqF-FAMR>Xl3L8Q|x3{;~+de%2nm6|9g^M`etD9=N|_d<l(6M@xcSc?mpZU<>c!-*gkf?*S7#ZHt_XAl$pW8}ccW+dRC9TDSu8Fq-Nc0fa8GvZY<C3{b7Ip2!8tE7-ZP>|WG%A8-7{o<2%9nUe^P;7}3cNsm4K)7WE6ChTzh?7YS>y1ReOgXJyk%oZK?>IK;p90Y;{t9-iqf-YEdXkE7S4jvbUOQ@m5WwEGQI_eOK^6VDx-<l(nMfUHD3~1?I}7VAt190S9-w+eW$=*Ze2k^I&ln0i`6ZLN%*ROV%NW#YiZ1=?N?X!OQvwF8Zc^|(bu(qde`ID@?MwteZ+J+KG{U8&LY>~^87Fe0!e4Q6m(lHMiJ>-rrK{A*KR%DLL{30Qo%wFe-~EqquTfDHCa9NM-YdJ{iC0v2CB*48R=DPZkb7}-(7c2ls0wn(!YnABurziQE)5T{kAgh#GP5tewA=3T2dG*+sGbC1tJ)Mp5bizNg$LYa0ZUg->;~&8AR^FAGT!^jst`)#8u#D<Vi^)DjZ%|6?VgN;@Pu)C$0!GTTJElLXWX^YWIH2;w}@b(%3pka2UHB|v!EnC_38DB@S@w1l;}X>+s^$Ym%oTtIW5Zoi`W4_#qx+<w$y!-!CM%Ml}6rguoEl(AY?6My+r;{t5ePJAIq20#`<l5Yz}>*p(lNM&4TkO8GzZ0qPmB30=svZ*@b3OKow$Ei2A0orbfOsE!I9JHmzze)7c@12hdM|idJ%jfC||u{h%ay4K;kGjqS()#2bUs6ca9T5N)`a1;6Srq<M~Jg*4$DV%dR*&^zOD%0R)h+alC+YrH%agw;_@;)R0+pkL&R<nXsGFySi+Tn2^=d;RL$UpYfC_dl;GK@>R}_SQ2GJ|TcFRH^&*>hd?aCW?{3L03S)lk4|zSfUj}tby=q$PbwC=$Ju+l4r*+*Zu7trTk#<gG2anSOMdiP)+z#x-nN0={Sp{bV}Zxq{2ql`d@Vy)W$g2bmN|%wSxQ%qDp!r_DV<{1V{bG&yV{P)ECn6jn{)=D3HKH!?llo^*BC(&$y_Iv|1G^xC9--oOP5e`_GPT^b9bqz2%zw%Ia)ntqprsEeh40vU=5q$$qJ9OX(>O@M_4ok6tnQxQubQ7j0VTYb_iwnuUP|l%^{4G`NDdx=WGhxh*kZZpketSz)pY3?G{wl1DeD2|I_v*2oad!@I1@y->p)J1WIT{vp)C*>8D-4bPNGnKyc`;$YNZM&L!Pp`#p6fX_^Zo`zp-_l&FCeAP1<OUw3HqNy~pk`>$dJOk3$lLdIy@y6^oFsR4P11Pj(-Y61gxuzUQEa!c|v`Rk!I)G1RXAiw*1Jc)Mthaoy_*|^(f_S%Z*=vyp&hO~^_igl%K7KHIh0yT3r(A^!5PTw_@~u4k^I7_7+XfLeh0V~^^w%_vOHn?74Ez3c@5z@hywLXwl8|Z}^1H*UsWVMeeo<`GP6WI-jO}-AWJqwMTS~wAwjXMSD|1)dNx;%^&=h(#h;zxbtSeg)0<z_Txy1i3lSr!}Sb)qnku0h!fTtYdsoSskWW|WTSmN)o+I?MdTtyQt@7`#U%a#;G)-YJ45~zE^ae{9O%O}3hi+?OqzExhTP0Vqm`+~L5oJ60gLe~T$2kDC;8@zU7Z&dVk5>(7qQ(>mC&Y>Kr;MT9Ub%`}iER_A@8kpquvB9>N-;%E}QA>uF7G=rDdnK^sJKkX{`Q!&=60}UavyzF^UBy_{yDl44QLH(sPK`Pa?)~%#D6mghIp3)_-%(oZ0g!346dWQUlR&yx`{|Gxwx+(~1_lN+2zN?11@tS?HQ7U15B{Im0HJE99IBsW>1rg<KIMO=q@%@bM4{vXyiq@QnV(%pCIhsf+e8KDEA_aI+GoJ>+bcz?Dimlc>7E3_thhnAc?qB?wnuIo&^~CSlK<f}T%ASQGt+br0;q-^u{&SMP$A+MJ-xKeG~*Cm5GR$!imQO8?KVY~_s9$Kj&mB(ifgfe34DwD&XM3)<WFNEdHQm?Ijb*W-tO~2Ai^k(VkAnq#8Q^{%LY|(tN#S%Ca|RPxw^#dI*?)}0<L%qj>OJGR5$$4(uZZ=7z_QAmaJx||MxCM0LP@GoOlW0WE*|zz%*kB(t0vNnzgrc-*iESfW$$;8y5l;Z`J8M!i}qq86oGw=Bg$@O!qCo;|&MxFb7+H(x*1ram#~2I>p>J1af+b4J2WnE1NCn7Fl21Z&u7FE@z?s^z{7&)Su4s|ATg+$97T#z{vOpk!HL@`KOLQt-fCKpg~9Cl`NLIhs;J1DiS8PXnrV5H4o4M)9tEEqqHjq#)JxSnp~BqKj7AVSZ*>d(oH1*x23)HW1oIXCzJ|ypwlp*uZMqlR6vGeu28DV5UJTrxs1-0W8~gw&3h95j7QBubb4J)k*L8@qEv^9s5Pa_oUgQPPca@iKJxXWgY@cUyCacX-LfdIJ&pq#{y_=)<eBY++RaZu(=nKTua0D%LhvwSyqW5r;sc(u3Uf;6+mrEqBnV5Fo{OKH+$<QrA@L<1`J)X-^RO*%j9*VNe7(eX7hp|`LF)}Oig`3<x{yXp`}2JD;N5{`kf9mqC@8K0Sn5B6h(GE#NNXWFg<y8nr5{DKj?!}Mef@wJ(o#(CfIiXw)2jttC;LLfsJzo0>&a_t{Ih{@5y9gf(gA`(-gO$I-!0cN#}bZJ$NNDa7_R_mYYvE?sp|J9;~;(zp6@Be+8R2alE4xUY<(}$KVzBA4%a<C!Q{rhNK2hrHORO&OwEPYPW3CPv^)HFNd!pNoW$f&kMoBrh-5h-l<SU`dAhdgAy)eoOd7eO2xt+A5rWJB3szqPIk=y9t!)D{9xl`gRV{K5?Fng!Pak328poLBTPS7~h5|upoQ3?%>f&Rh8m3OrDPMi8_#+)pa5I#wB|S4<N$fB?eBy`&8D<M8hk_)ivG}NVN5FAzXogYvR<F(HZW(tG7l=&9?0k4pYhTyn>H<#3bccnmOeLEFfUdQOBP8vtIX123`1Aheu0<*yo2duF<l1o(r>7*<!9*u@eW5(+8f7BbBUX95-&nD3MXxGp*$40(Vv7mo{*BgS(uk3kLjU1QDFs?<PAwVSoV!}<V|}5>a6Cb#dr&#?6q%t~E(ysUakR9r?f=Q|dnbG;e5MuXu#Ac2ms{v@jeoD4W-XGM$wUSJbixOlMRge3h*k6PsK*sCIkeNjTUr1+Qv(EgtF_B?s{&01;0}8jcjfCg-9PWaAs#^B7#-8O#ttQA#4%n)u46v-Ro;34z?MfaDP8R9W(m7WCS9o!13T9AON(p$HX_oFz2`QyNPcdOBQhk26rSrqAOQ#-KdK#*5fN)Cb4rim!OuA4FETh{dlYb&ydfl878IRD2L55cAM)#ISP1G1_yGm09i2CgMa-$Yu?~N%j-7~FC$9=u;I6!HFssWWz{_jNNTQk}x1|#`$3|c<$E~69Y&n>me9i}?{pYm<(WkG~U>nbS@ut|05Hsv?GTV4a&~V8_&`0GK`7NF1y`@y7Qxh7;4?$4<{EC+yo6{7Yw_;hM99HSHr8pXcMa90>?n+diL;hynJY{N$vh?=gk_7gu3YYKqmA<*ahILCXnhrxUv#xBlDvIwUmZ3bVZ&gAa9C~oGhUq<Ehe(GlKzjJWbfFehqNJ1X9k9v^nl>;yHz|_zyT5R|MvZ^RZ4+>g>&sFN4k}f#&Lhmk9c-RP+`E&650pYraqPgGqkQgFj3$Fw0ohET#}%@~JWd9jk|a244ATorMZ~GN`H_v;t1V&I?4+&*R0wwDzh#y%TH>a%m>HQhoXk1$Gb2H?lQ4leId1SB-7ZG@DZqTauFq~wfmJkm($NQ}4PvcZ;V6CY(e0NLfyI+yaKC%l7Lpgu?@&Z<Gs!9V0u!(*CdtM&Ny%6byen9@WLV4<HjjpuSH(+5b4IiQV@f3N>^J1clVL+GVgz>g(@k>BBIHJfWFTOKHdKr>?_tg+CT+AG@^TMXC|NIpPX*QfbZ-?HQn55Nx|}ZcJfyD;L=VqNG~(eB1g`z08+jc?Wu}_Z_<9SW?c#pfgue2U82ICh%?s{OcBB{+6=^&YTbYhDPd0y7Jd_fGs`ONng-sS~;2wDX4yx=97%$m1o*<BjLktGLLcXm~GHq%N?x96Z^;Co}*N`l_IJMYOfu`GrMM9+<L1fW&yO{omQy=iijx{HA4%sdO!e%pw`KfR!nki7h^0+20%m%qR$Z{Kc!3Kr0UP-$s90`5aJy!+D2C|G$(>Dq&2|CbJN?~A27;KEVT7&C7J6uNtA&R^7^2GZPhfetXg-&L}#A(AUu1dLX>^JLBdVTx_RqzQKT}>Pj47`F0Awuc(SK|av<^>pG>tkE8A(4Y{UuF3(@I+&aMK!R5EPC)bU;*Yp1j~-&7?u*Xcs?Uh($lMAIS03QX-u=2&GG;s(^w_|XUWC{<NTla;3T4XE3Hfb6|9t}_4>WxGEBEZpsHe;hWr&fc0tlF!4VxN0ONvf$ruLiD#W%rUk!Pbb?KC#&2R$c-7gK34u8rkeqoNYrsfV_ly=w@&!8eIm6@YUlNXrR^h&upkiz#bLk!rdW;qNS1|<+6?}y@)SOT(gm{(UZj5bPdSWAG)#I$Ra9JXpCKf$=+!A5ovq!#4ZWMG@K!pQMrA#roIaXvn+2y=2ws`zvdbZTp~6*F(a&}stAOSDgN81U4vZ;6H98d|eHNRId6JinETvoRbMEV2yYa)IeLtqQs48NNGPjFHskb3Epa<Cz4$a3nyAbY^$NrOq7RI)o~;!(i!5Q{4&6EWky^B^C?7S)!AM#`+%qOo8qI6)3xqePP;Jt>b%q-WjhK8la`|2<%3vQWcoQyl-i~Xa>}pDe&B`&B3hr)?PnL2Jgz$1gxKRtu+BP)RyX?Q%Pmt0ur6t$xedzIi0`E#S_(de;s2ox!FB*P<CuQ07RvJ1j5DGD0=FzS&SzZ2>*ZUm4OgRDX2}@WPbTR-PiIFb&i;+yz)Fx&>{EOy-T5t9DqoR400fL@qknw@&2&LTfmiV$=)1*4O?B6rUR+OPk#gh#rgeU$OCa5t7%>aqF+XanlhN9HHJ3Q>e%7_%AOc@)vx+7Tp1AuAE%MJ!Vyg~gqvA$xr4v81;v4h$e+>-Nb+FjT`Gq%wsZLVmp}y+%+tXkE~PfOs8yXwz>)v5FhgeO=-Cx0n&3m?gY_@0b|*eY0@cCdCa@<kH-i70viyiifdt|L(FrYSBzY?OL~Gp<@W!7^FMAC{M=dKqCK2HVX_1__o?RH3leu1>f^+s-vQ3L}IY;@wa`l7yU9<HqP$@(B24)$l<hw2P6spk7y0gH0+q(g{a?q`g;yXD|2Jc!HsM6#hIzxdv=P$PUz@3HR`K-Di=gZgq_RH;V^RgFpfhnNKO~R%Nq$EB`_Q6yyJ2WGsUcK6avd~aWU<DltdP@k`i`yKg&)Ik9WJgf^UKj|e!w;gYS&IOEK%}7HRMTyP6PgMx2a)Bu(=6kOkd^y_5(wu3fh3^C?2D@N;{Tw?v9+RToMiW8bRcEIT9C;y235nV_B*5WmRkF>PuCa?tQDolV74i%6gpRlmBt4BX|4w3aezta4iJ(0UmmAo7YO&ZIccNW8~o(GrP*~4|1EP;u!q3;*PynfwS!e5i@XB#{iH?G=mAB6Mn&rxrkX;`v$)ZttSrUF#0e?eD>$&HKpDbuT@ZyM<4PFw)!8VRL;wYW@oINI#@PPdUW6(Vz*9n=rA4Ct>VoAVcQ#{ueW^(Ju<>#x%L@Um8)g8tZw@aoKWKiE$(sIyT6f=&GR@e-0=R`p9a-g&fr=0mx!fx-=YZ%{oyJLs{AlB72uy+f!Bi^80{nj|8?RhpdD~Ls=zzVQ=57ufCkpft$tK{KxsgyU4v;iS1?=2GM&+E1Dr>+v%lX6Yx|3t8^`tU+vpuoMw*UGT(0_v=MUtZMd?`zR&{U0?q=Cn{?6117GKlFaV2aLWnpSep;2}~$(40p0*y0ReIM!c%2)}Oy(RatjjsT{D!K2l{I1#09n=#O#EcDe^Rr-0T8gZg8LK7w9B1Ge#oYJLPXZZ?S$GIf8OpC9k$m0nvJF~kuyXLWprX9yAGBvUWy4(rw3iA&CUU<KT@M_is+^syGct~eTu407+-Q}qNTR-X_Q-i-WS-Thr%W6FJUgEqU6PwzicJNf*crz^@J|#OT3pi3jgo~IYDRyf{HrGaQsYEJBBs4WW{-8ILX@-r_e^4$12<yv_0stCj5@qn~iBgWS&bSbd{Sp3&V7=0S;kb*0j{UA7d%p&lCG7&UA<+Uu!Oy{0zFa|Qn=H3YAJxE*cQnNW_<ND8BBb8?01y-M>FuVxJqeZ~l7}adcWH1kebAX|)}Yf*bhQ?tD?V!k_=L6eC`tV%uh2iSCG*x=qcT|?0L4f>UTm=J66IyUk3Tb^EC}EE$2@=M)wzp43VJufyva&vA^(hFBTBXRx*%P3P2yew;U+q=WV+om?usD$d4-8xMyjB0A=X2+(T+Vno?cfb(|0Hh$ezq+gN%Y>bh$Lk`EJEl+c7+gN2NO&59uy^Vl2#&5su*B9Mp3HJCJlF`Q*BAKXoQmH1PHygl!GgyvPwZt%KO>^yoJ&!uP8gY?+~49I%7Pgg{8hy}tM<-K0EAU8cp`f-~VRl*LRcR~8VW<aE4edSGE9eg@ynXnaU$L`$3vLL(?D)Qh~UDw*~80{8BRX^oI`WzY-z%^v|rr|A73qN-W*vHG|e`t6;w%OXD4BFr7D$l9YFx-4|8BiGP#Cw&ubrVO{ev%dm5edeegn}gsU)XVbgvSeNWZt_dn(=0|GfpKJn%w#4^X-$^_czw_Ru+9Z2E}*MpLd}!Ra;YJL@0H5EPffsG)tnBg5Hr3K)F{esV_V6!E#MLSYOi{XnC^qN>5?LzS26841X0HgwOW)?WNf@(hec}+u54{+LweC7Fz2B{ujaB08@RLh!R$xg@j5=<&+dr)6ohIi-b%W-jmM&Ft_Q^R;dUmmDzD;jZe6j4Dw=yx>);s{WhVQRsLUVF%|@P-4@Kapy573}Udc+2=T4`)2StWQm}=ZLHwt5=h3x9sD4q|4*46XW0`@W#c@hJYS@aI9*7){0q~TL4cY~**%cIECA72b*TK;+0|98Zqx%W))#z?n-Uqc4HK=OHdWiCh=vA*#&%}M3gcK2@KbAupJxyWw-b_Ni!vrsGjR$3S`K-!q%UV<k^;+afdgno2PA1dNe!Au2vmM6Hmb&4V>rRv{#P1PV;x22Vm2hna|OQn?1oNw-ilUI3!opjGv&vYaH%VbfEbE-e(q}2%RJ7LU~MFt|+AhtBpSZMtPSN?SN=RRytalrzEx*BFsDzFi2)!kG@>;5;%+z=UJt1k|TXL$&DfVr3qAkd>Fh=TJt<{`AzCpk5DybLIGcRr22F|C!%OdE3H6-m*WY@js`((cS&;(=vRs1bz9J_(y!VegH|i0^>~Z02;XfwQR`y2ea283tK<PW{NUb{WKHM%^!sFWzmB6!e-(X|B>&*aOzwSF)4>pOh!v!>|aUpxn_PFAwD|;fMWHq?971rt|ZK%m%vVQ8L%SZ0(HO4W$27pP!CW4o4qlIaDt}!fNdF_J4IKs2{R~u6ur-vU#{<^?v-VK|PWuL$)ku3pywHWDC6zE>EriyBAy^@Ig^>ahw!4S+u&JKK0YkGE6!k0CEPcu6=CdIg0#8L%h_hec)p)0QQ*MYnLQ6XcR!>aOBI`)zKKd96R8~ARHVVK|;Zc*utTU7=VdC@iKCp>~xOHU_wBLS^QD91zYpu@+&-mjJzjM4%0gGdK}Lkm|GR(;(DC7BXB}QVjJTxR1}nuB6l++s`z}r0w8T6X)3ueTPY97P!3!Zk(V_!n5vdB!ON`3o1B6u@N&dv5~gXOc1u`rfvx05*4Li5IT7}=sR*!~Ii;9L+4|+CtIT=JaS3AvFX8)(XHFx!+SigxD?VU8m0+yGFVi5+_U}kHVW<Sdv9!=koWjTd$J{_kC&3^LARyaJ=t^)AQOn+gmW>(#LM|{Yv6Ww{#W=|q22GqxFFWxD!bQP?$lS$tjJOxRv#PtPOU~$rE{JL@^?=<l?<MiLYoGj747Q|cmhUFG8>knSp*pP_b1UVNGu}3=Le9B)Fkb7IrWLtB?jr?4r{c;VltBkXf_oz4VaTwpVp_vdI}5A9$ebxEjXJiUY@u>#;_yj|uADx$ci3%s0P2p)kOGCSy^f-}#?zVl-R2b#JK*q{#R_C!|1DlqkA*`<w5^E>tUg}0BHEc88<p0LLN>9p6~Fu=Rg7Lsz9oa#hxxAV`kVir{ttoqtoO84vBPLW9(TH&IMkU%k2y7Y!rV8-e7O)5fgs{=jq3UU`%&YC=r0IV3s|c28KYU3HN`(L@4Tuo00X6CIm{Z3j`vX3HsLS~h!6Qa{`nWsAF&T`>;RO)ob0Os@!o)PV{`XaC@xCeft99vCZtqm&_VLnRtbD=zQ`zTg*9W?9vhr8uBc|q(>Fu7@*@ZXRLTL(`-ja-Kmnd-sNl;nXTo8{X{JEvHjsmT#>dSs;FA0Mg>8wFe!G*2PhjtVnNO#St-<hrkuWN+QH<7Q-t-#kSS|0`s*vp}<KX0AVwQL5cnMv#b-sH~S!jkvU$L><6p@*<3mdUaC#0XwTKQp^kCtygB%u66O2!l-S18nK<1|D$NY4sCTK-i033dlkhap?ya(rSA=cd*8NI2fz?=%vZ{EuQW1f&qBl{w3-aUoOJhl*rLn-s<(dN`7Jc^XbCW?&HjOx%OdL9f71G?pvi%YUp7YQ$Nk2J}@sNM`=Af^+m%u6zT(5-f88RTMMv9qeqt+qjBM@36S2HeRe$0ScC+Rowx`i`ZI$y4NAIw|)8_{RAc;KbZkickYB16oe5<4WJ*$_N6cYIMpSQmxG<&Mt8$#!C$Q*&%}uC)dNV5D|Wu0Jdp^3*VcOFF)IZr*KmsZ@HOsLF@>2}%<GJcX|e|#t#@sc0)LF1$9qC;9(e$aN_=>ILo~6w(wMu4AxkADmn|{@JnKGoI~XY&D(rQVG!M%J5q%7b0iykI>Al<b1@BDa^Ps;NKca<uMSo~;e|Kp&D<h~gn$%;#p8o8e1a-UdTTxoFmL2;N=`W{F`Ul^ehMN&8{e9j#2=<_4=_KG)CUEpdQ?N0GaizcJLTo(u1WUdsJ%5fEDZ@Vr{TJuC6p=Tzpat5(<qS}~nz+CA<aP#7O5pJ!b>c?CL$4*a)|gAPwP#%aLhpWgeEwK5{IeX4iv4Wj;oXR!9-$Uq!^#^Yd6TBl{0^C?ePqRDP)vOc6Yt-T@bil;s;cY;A6O%f0jJ;R-ymP*D;<;_o<mH|pK)jYVBuaa73o2UE%xeT89(pIQ(e&vnR6)nCB`9f#gYj?iQ|(GAlW~g03+k0@*n-frAlD742n(IXhnLd2)u(zsNanyD}DIgQaR)cZ9Oe=yQ?%uW9XB)(6WmmN$Is%pJVy$6erxQ6D9!WeL$yYqIDehB{uKRetIqS)}8b!P9zb=RUGc8AMdKm+FA@hr)528oN*O>SjAI3xu)=eG`-(E(?i`yVAzX0;`$b@!|T}xVe)7z;q=l6g?Rx3OF5+`rUN>2uhP`4<3rf8rp{)%S|dFeH;$7Ybq&$JnLR|LZAC2`JxYW^#S`rx@gZO$`EKU|=IJCDoGQ`S+pblb>^@-^w%`StK(wOSwty8r!rpO^Ec9B!db)^MNIxWE{~%>QJIn|f2Ef4W1Lo|a4w&ObD*bmZS?9I+#`x={I_<<>osiz$-i-)D^{R9V-GLHYFPMn)QS3;=4=2hLl0TfM9BA;`lmRY@yr@#n?9i78kmVmJZY0VbIv`84zKK(gw3}u-;ao$Fu-=j4vV>f``;ckvu)(AN>7}V!3*3WpB5GFP0*?iYiaPL`D_})G<ExLEC4N~4Pf`IYP+qm>or|A_Vi@wA0j8hEV`DsEVo_G&v97COIve}JsDoC~?GaMk-{7vAHQLa6S`HTd-5>l!oxLDTZ#Ww<qx3i<a~a;aD@iw~sLT4%nfCR#Wc8~j5iNmsi^PVe&aL7Le0SmRQHD$`)2HR94tJ)`ewVME5iwSzDll-XhHFrO{W#+^C-@eg_zrI8Y?S7%La(IieC28rcxYKqYLXh|bO$EqJm;^u#s`w%9<I80FH|`u`r5hY0wO({W-9dcIbu^;SO`irC;$TM<cbV8`4~W65F^Env&#_zy}vaCF$xg~ToMd)Hx0y~7cVz6;6L;>$tP6ZE_46f1xaiXan%=IB`d?7*m}ezlLDrZx5&(}CodyvOkyvr{?mX0U@6svR8T|1m5>oD3{F5t@kv5j3g59&EUr80iD$vTyHgUuqWru3p?3EY)BO=aUdg3QnK1Cc6wpaRPOosSjXxS)VM^M7QG@(^P%6V06a?BuKOy)lmc$2^$!v|5AeEYBmSEBvx<2K7jh-%4E__A~D;Nq!pJ0uw?PI1!_DfYM?kPDu5N}RfJ&K)`%5B#~qsi6(jh8Gr%%-(y@3gsOMcr3l?^sGTRufAo&kW=j<S3Wxx`K~IRjQ+ypxvS~waKo{jXO7!U+xl@dO9~fZGVc42}Ba>hLFud;2suD?iT32(#`jcPWJj9ae{&$Tav+S+WwY*l!34BSVaO+{{^1@kNkTm@?t<9OujOba{tE<YK1WGGL!{aEpUND5I7A(VUZn2CMv5V6*AOgSHQ_@G2cG=T;S|9SwXJZd!v(YpPs+SVO=L@7|w*mbFaO>U^L9CKgD^ta}cBs$;xH?7@fCY(rF0B3N}t+swkOGmBGMn6*7!OgPw9F3L%2nh=Ty;`D8pog2C~0PT;j}ALM}!C`K%Vk_n&L-YM)NF{GWj+cPIOCWkqJ0E}DHmkRyOT`U+y%gx6L+qUQX#mpX&)tLhCzR#La%UwV&$}}x;LkU+y_fiIvs<=38jbX7+q#>Zv%>G%MP=v<MtgB&3E>jtJwn!hUKjQSLEA37--+#5OXu#kRN9nbA!%#rv6WP#zB=*p0nHdo}o&6mQ^j&Q6f&y5Fj~fx$zqYXY1RpX-_lPvFxpas5z<<*R3*@qVa(b5|dttPT!{wCy_<34@FC{u<UMG@`n$Xp#8igX?LAByI6|Jk{eYDJ%jNMuBPH{OzD5Q|a>hPefSqyLP^nj{q&!nQUQP-BxiX8ag^bK)TgX*B~OTk9cj1D%{rlIIC;G1UGIL)6fPa&&VM$0{@Vvq0np$Ep-v-`Bd;pX`1-t69B?L6wNma`FDHZ}HXn0Z5>IBwq9|GgF-5co8p*wx$&aYq8w3M74kPdqPu+!b61>fX0S03UduMyx~GX)h;4r4*{|!l@vTdcX7?SU~D)JxSev)UtJOx<6@wx$D!+4L4k@^Zrosr=;#HaHDfLBiP6ZV1?9|ry}3N6<IUJhAu5_DibOJT8Gvif(a#WXT{<ep$y&wFuZ5R$1u@K9wSy+jt^ocKeIxSO{1m9D5TM;1aw}i%N(r`0w`#Zi=h$>oYRAY%-wP(Ucw>WFI;t9emzxVGRKHUYK|IjOt2$MST(bG%o7R<@*`L6;!4i2me@k(RUddrv80B^E(&5O6`L+r2V+<r1jkdjk5~xz=6F2KXcNk`l;Ok};lAPU!WN_`Ag5oe?|qoXXf>#^7@6feB(LCs^$z@gN@7PY6Hdx*LwJx7XR>^^0;Ed29Gez#e8W)_FA;O38{40uqb3kcOgcJ-$)$zS<RV@dN5T)Sbu&V=kRt`;tzj|X&w}9HFHH4K8wR66S4}h{o7CWtl)cu<w>oC05r~|?Rd7QVc{w(BAsGJwvJ;{8jDx&xromXMnxwavOxlF=MG61W1D=<t4h@tl1hY@Gps670&=*5jP}EtxnFt7F=^X=8QLRJnC`uY=S@*7}GF+-WPs}$8)WW)!#p1f)KczFL2OjlB1CegzWo9K%tTEG5Sj$_75_Vj~hV&CX2I2&q2j8q+L6${E_iZd2mV~XAH>`jwKoe6j4NIgX(uP6v^0GI!bMm(dhM=h!!dSzgH`}u`4c5JEp<?n|bbR>ecczefren5FUN~O0372`7wgnR=?wqHFJ%}MZk9Ofp+ZJHxELZVm+2+=!A!x$|u);OR;Vn-ZLRfG$2D%dz*&>4BWu!&#39N!mP9-!mDhYQ(8wK+&(<7lM(6B>`vNplHY8uYCIdJXvz;_DT6|#nEf=FdCru`W#WGgYwO?)p^Pgc*6=|W%|WQQ1uOkSraJ|{$n3s}h9C(R1E7-?v^ymWQe;|hso1NbvuiYsSxl^bYzglVJ^^MG3vu%I}d|G*X6WgzO+F20oO0CdkLdRBUAzT(a%mspI@9k|}cn6Y8Syop5e3IA~rXfWj%dbs*jZLC9XYJlU~4A8?;guVB!_lGCh7r)4YS(*{Z;f^Qk?SIzbn_&7IbLowMSu67BpJ`La?l0iiZ@93e#7KNrNMR(HT9nk(>{I^go|=O_-qO+=s{yNdW1YEb!R7Jz(mn!`MZe^W=13Lj>IQz@yK2&T(@ueMTF1HG8NQp;XOzsFEfc?C(vq+6V{Rn^Lz22BQ;tUe&Rt%Ssn_=FH5M|H{m}TY8Tim#Ldn0%1{-5Bp|JsMOke?x-c1iX>x|e4K<I{0o~`*);En7oM1juyc8TyClF4%L?7Y0QKw<`B*>;3Vf!l2ox3C0Utr+pe#8{ckyt-JbnC~rC9xXEVuw{cy<ZE#zJW}57nllkp!Ra$nM)nV!(4N@;=4#7>+&J4wc_c%6U83Tm&MRkRTm>T$3K^T9@#vmXz+@?xe!6_PKd9jHiE=0d^&JSL9ytpdGy0uCOfqiYRzF&!L>48e00GUDz@p=wp9|g)hkPIS46@US@R!MwlV|;O?N$yO(3-kB2q_w3d>w_lNGyaF1V~ZiP|<91NfaUZQY(nEdyNQw<0urn3>hJm`)+XZUJJnpF;rUeHBjfru>`{sV-Z~wo$pt1^m3LT0ugeXE6L#eCDvDR?lM)*6kmkF(SaR1=#3x=5lps2vK~CJ$-+Jm&JO5jru=Dc(w(&Aso9pbW}~t@7$b<n#0b9IyV8@2gtaM{?5ukJcT|{dRN=SI)r9q}`hAc=yfnB`0rv>h0;&l$2Uu8D>4RG<3KxBrei&s@R{%Xp;~hPlnGvl&M~U)8{aI=Dcsq<zIW;4Hwu|L<s@S%hve|HZ4P-^BH8Ajt+^4eENi?eKT^!pRBZ5tT>m?&IN<$Spk|ka4b-0irEqxa9Fl0@9?*697as>n~0XPFM0BVm4+qktp=ZP@hJ;uELwJQY{(uq>`1l`u>h2&T^>8?fm{-Xqko+eXefCP$H=*1byJu)!lTc?JX<Rl#1$e0r$r~>RcDrMgepeMYOg4-b=@?&<JQp>#^k_iErcekg_@!!H7Uqh1u!Lwil1Ja-+JUfDxDo818B%lCPovs4akIcfTy6~TPVx1xL+O*D8KOZMg%>S+KNh2>A+2R<HY|^7OCUngXY^m*%5Esz&&;8xWNys=$Zes+(Q}M7W?nTk9Dx3+p@~T{MQ>IphXytRP;~Ok_3<KJXhZ2*nbzrx)wQ&>FK`^W?P&8W*2Q>s4_q1WdwYpJBS*0|IqdtMyFfQT&mRBV;k}$}N1jLaSmmP{-jBk|wY#y|(UZ}9%72PWU2f8l7ie%<^X`wMTwQjKv7$gsQ!nXeA%hIT(drGGrwkA6}hm8j2u%$&#zT{>O@6DR`T(Lt=Nq}~^S=QBYyXjwy>STDvJ_<7WYq@GJD<9-Z5?I_>hG23xiDL!pH{t_z(igDT{YIa4`U;@F_w0QqUYWI+-$01ybjVE@lj(G@s)C#IEd0`p)KrE<^O;uYBjH-yC7AF>fb2dj+;zQ^&qZe}0IIzwimqm55=2k4dZTQ_I<$lCc*(+M7~m03jtrl)*J$cFWx;=Dt;Jypahp$qJq7^6$-9V}CA20jRu0F#3Cj9Y>?XL^(eg-0X=SnbqH|NK8`s{l{(nWoHVf6~E(4HO1Pb^i+B?x}vL~|3fp3eKsGc~{zCnP36CR-x?OQz4Z;Bs*iu{6sJK50SgvH+Sg#RT=zA0;G|7~5=4Im;(X8<$q6Ws3R2*I(O5uH()oL@(CmcA?YWGMV}oKn!Yr9co~580`xKU_>VBpg=4A+!GWX94ZU=706pBwv)`Vc5j4$)tr)ie91q`z}dFG)wVu!?+a+LMG-@@D{PbYo)GqOT)O5j@0!6WpzDP8OC(b;O3H6zpe()H3{nHq#l9K5H2SjsgO<HE6K!pBD6v8l8#2q<&tI~me{O63L29s0@$*HNgO}qH>^G`Z-)kegP>D=Y|I@+O=QYpXkwpi^(a-%u6c(N`UU`AjI=62ksew-_ty31^6d(YCdOPA!C(r=VBjG=yke_jf*qjt$TaYgCtFT~BOR;a%7%BG@tsr;TmaO1dZ2#<t>D&I&Y{g*>~zUqD12`2rnJ*<_b)by-Pg>57wXbiT<_CDsXwF?iEp{NWzw0{adDs?QZl_z9NHT_POWuq6YuwTX9s1%)Hg8v{6i(?RE(F*QMV7|-WrNjdm6dk)g$qp_$tqnI)F6{&ct7E%Ta6sv3=7ErWty?)$Mt_|NjkQj`vJB{Z<@K7g!%YZHbKt(~#2{dkEF`{@`r5%wZ#ejp6+OH0k~#?es`)MRcYicEX2dKU<B_lL4657ic+jcw1m*X65$IW{n5VacfO{DqP^?8Ni&<zm-;-bUz=ri}HS+KgY=CcLEbvEh~lBnk>&nWnStwhJaL1oKYt_vE!OW$?PczSJIdBE!TA)Kx+|jbq{`C_N|svR#-Cw;8K+l8C@CM4_<UD4)bM0Qj2aflJL`a?Q;Ro$E6C<(>%n;3|h|CL-Qg>nh);SrdH7ib6V|~?~q(=fA4!@N@6w+Ta-j+IzQ80Tk^uivS{f=4@e(s+^0=#N5pfCUE6_yTB^Ko!4!NW2dD4KTbn-0wxF3@<Bo(8gtHaE&9Zq)m1|2~Sz#uXW<_-6?q=FS-v(qy*`mQk&fn?fxd~aTT2QsxDrz@t3l3q6Opmuo^*U$u$ODtZ7OBR0nMIqW)vaoh?BdRr#`+N0=kXxo$O_~q%YxoiavX3A8*VVql8+iy7aJ0z5t3jB&}KPXP!t~Kc|PS@3+LWwDLn#H1n3eO^!eW4`U%JL2SXEt6HJxrSLG>`;V-OrfS8LK0A|KOwP0nH{@+AvMuZKaS2&SE*w0iqR{0A*DQLAasTCi4pp#UpfIzM$lfuanCzlJThKxZn`#a`gVeZGN6V<iAE5os<t@$uqRjTu5KW58|9-tHQl1>i)yHJnyIQ!5`JuqE}18CKaid`e3U+gBUaRZi9L{1LXNydk?Px3Z!mKkn26tou|^@co+o@HlDHul87spXR3IebxFKsQ}F2s2pgwj6lg3nQbHlVuOnI4}~}x>V5s!K^`}B?~FwjF8&=!Hml0!EULcZaLBNromR@JL;Lm_O9&Gt+3L4#sh_f<)k$rQfaW^5<z{HlCfQ2CL|AT+FAii%yvYJPeDw66xsUJQwdj_QyC`LaY(mGieYsksIT*CsS5dnpKRMY<Jppn4E#<s7$33t`QX`Pl0b-1^3k!4-X`^hX{Q)Mk5%AjFDD#|wJ3UrLwC|y=ebmAu&?`iirD_uTqEG0*f2BUsSx+4gEH)dq>eIugA9JPs0>|{CYW4IdV_DYL5g1^xIEsFi!}b8n~OO5pIXB0@(A0nlPSPUp^yC|*}pCj@iY3r5upHbdx?<HNJ0H2WM+d~J9wTU4c?ZCGn>z{uHuGw_#h5FRKry`U;DPYY-B|Zh~iGUhr`ghK~{C}aZk^jTK*`rZH!hJ<4hmccSDQ|Z%hdjyTpc$xUdT&82F(~V76<t|02YPFEoR!Cn#KLi3(G+UukvkDUlojut|zPoz0}bLsFa8xeyT?7U=a6exq0`K42uBW<Dd0cxCR@R3cI&q^bj|*_bFz(6Bgd0AHEl3NN_Ar{wk($REhO=Pb{(|DECky{p>|;u)2`Mv(tzus5_Q<`Cr>@%8>S{LzYf6&Bguy)&h^OhhCr1c91Cu70K73|9h`0%`(ICG@A1S_?fbu1ePzJEotX@V@7dtJ7zd?+$BMoRE9JE$umH^??FGaavyLjo(`9_GhW3te8r4jr-o}v@xxmiaTU&Xy={&7GH1d^_?~=tHTzq_{NX-JI;&F$Bq5Y=pGlX)0fS}k{uLtFqL?vv%<tg#L28Sl|J1Ic=n2wB9+ro)T!H=j6K^!NhsULMDA2K{N<GRRG);`Bmqe!Iey&J_w?}w$%PnNcc**xek!}#(n<&vL8-dAyrJ+j7()j#M>cRJ*j)T8h1>dRG8Mgh)a`P%8bv(|8~MEZZnnEoZVw2OSdHSuLV4SsvtPm<HzV>_T3UyXj=3T1ksD>L#K{(L(<$29)Kb%(P4DSVF-lW*`s7W9W;!10Hx>rU)=xXzeto9QA#w7){xEHOZN2WEwcr@5J7u8{KZ_s$B18uRMsPwnK46O@Mw)D+B-_}auW9Ved1p^Iv0pWkR~luX%Py0lmed?6XA$pM$2^C1wj+_T_>ejrwMJ3#L!5`R?pNyWQHq}qrM&Qk`Q@&BpYoPEZRMhTaKAU*U`r{TuX*^j@7*-lpw4sHA$BRWu4^?)JJ>fH3MYvx{y*$wDpfSCCsE5svCN3_IpXP?4c?68oV6~|vXYf8jvTX7%pGqI^S@|Sky{0(V#JL^>w3vxUasvstwY%vjVAo2;-^#cJsm&x_9me`c)<Y;rVbHJk|dJ#NSb;n_n$E<#YlW3pUahK^MV&<`BPSQ8g<qxt<h2}qm0+ic&ViF%72R^b-(RR-9673Ne&!PswpUAx{wU~3KUQj^h&;L5C~MSY)2`|O$eifJ*8u^gC@CAun!1v)rcykQ$V_{?0KChTUL^i(vpU=IM{a7$(grd0T~sOH762%HmtZ4NbBz0om=N_4>^HukX(SNQ7uw0Cu)OoBPdPfOypLc><WSyGE`Q{rDGz)UwJU4(&^;VlsjoN<i1LJX`^DE-mcObeMKh(*M}eke7}F2Zf8gLcm23l|MYQHakT%c_P?C7qlcQFMjZrdpd4q_VFJW?3(z4`i&`>^0Yn(VU?crtuujAptmXgubdYF{Tnx+f!RK09P>}zRr(^v7k4k$&<TYjs`!Fghk)tkoN|N$oN(Sh3?AX(G8~e(Niu0*jZ`14kDNdnZ!~G`}!_|0IQc2}w8I=>Ydxro}-PbJ?TD-iCC5tMluAJH^Rk#=H6R~=rD|Z6vfIx^2d%Y3?5kiCtfd0Ek1`Nnx0tASM@}5{U1zF$_gJqez1saZO4lQ~m1Z<Qc$kZWJ4HjIeT8aFYM>*?{2<y~n$45uJ7~B~Y$OcMi9Wd=+K!WMff(0x()DCNb2C?IVhKmhGz@UW*7r+3a0@KGw^!UImG^jNK4rFLBOz^=Bru?v{(oQ9_!DZb}ru_AKQc32zM|owOBat?oU|dQ{#(_RqwjqL{PB1Dk=TNTbnG-59E+m%|Et!`V*U~alal!gCSf5U8kg#-%_<6mzu9b&j8$=|rH)g%k=}&*Z*ROk@PS#`n{!BkinPv|Y91$TR9wIu%2{NU}{Aj-sVL8Uau2Y(uXjGf#x{rP`wRi4|BEM@YV#-C_-7!(|U(2FVyjHTfpA^fl@1QtAFx07<8URZr%oW}$tA$cjZG!~2gO*J%wX^DPOnt<+RO0)z<1~o~S>Qw|YXRv7$(~P##^_MnaVMV^Iu(Q^B6LhTllqoUsdZeZ<UE~!_f$7Ut>hJovVcR3K8fL|ldN*ph#B+WA~h+ewEHNH@(URzU^p~GgN77Z%T#Xvja5`yKll2D3}@F+Cn>J0D7`aXHHNXqIf!Ml++Yy*ZdofR%2^c*7n>JULJf*U!B6Lm_FsOiRK{349s0Cki9;S2s*yeqbI$3hafYg#wX3W5-wHRK-iM=iwBE6v^Q-(jzk)J3=NywiB|LNjms2kXbvWHZ%3<wmcVQP|j>^M%cu7yTOW8DYq~)lv{zq)K2vZCj)!CP$!@KwOrtv)%-A7wWmu;!5_dlNFI`ugxefmyP7%TRrj?4HkB6lqg>LDcuTMo-H-*Hg$IsYA=znf3q88TeVD?KfkcDQeCMv-&Q>cRQwpjSS=j^%aGJ8ZjajyWgnkA*Laq5F4T>F0LcD6Ch8RZ5s;jiacQ?D2|UzeifuafDSw*CBl#m~mHy7=5nYyQogiVXSkeEoP57x@Srb<y?>Nt~DZ&L}VvUT#mt4#EF5S2w$$BSWJO(y;pJdD`U;cm#HW*@<uEb?&G53T1~8!ZhmgsYZ4>+ndtX8`W>aGIgRjP+0H`UUysKe&I&b)i7P3wpi!Bu=1u3z*=10}k~vmionc-u>;JMWU{xCE%{fN0bf=>St?$#ron}Xr8^V%_rJJR>HfirKM(3#fOq5tjMnZka!$BCLYP@JMS2D!%IP)Gh34lNl>vukM`u&uiIM@xbQqF==VKbtTP~6O*U=!s;R?(G=%Y#^j?IB+Xrd?cILN<n;n}kY)I)*HfcBL0e;XQgDoj`{WX_0Hi6S-JIu)z=TLyeTf()ZY5a&&n72#63LI3c>DJwSw*9or%$^H;#YOqf^L-^iy4wMcIJP<jqQphA%>0vk26h-ahSJvJJZc*gPw#f1VzRh=q{X@b^oqSXA4yth2GFvsNRDzG-K)@47L6s1<7++Ev=V|Lvh6HkoD#PcMoO>$OwHD1?sl~4to!|ruSlFf-Hr)R9(pWM%Re0iTwJNjHU@A>p;l4)u}(MhCGt(OVd`LvAUSKoBz)L$$OlMp(GHxFjlX@w)RR<TYZkwiR`Jg&Yf&i3A4N}r_iFSTvo_ms8H3d`yh&l#W651bxR0DT_{X3dRSs;YD2hqi3|nyg>N&x7#EcPyUn{a3yR1p0ol(t7GY1cBrU$X3<ItG{&jYMM+B2v1n)L(l)4IJ_THlhBdclTKR5soR1sE>!dktyF_eNqu=G^X0YnqTz)GP<{{u%I);GB}fBubz<NmU$0t|%XPj6Yd#}2CFL}|Uv8)zLrrac^LcJ1Z&vcgWzsd=|K7`*mt99tuVicUriR3ocqYeyV(kr1a2_=wk2TML(LzR~@inE^lxs5AF1qd#%C*DtM&o{2xUh0c$84QG{mh;4`b0`I>Hg@MOrS2HVQDs;XRMU}X;QMonl({+CS#eJo18)d3=Y$yGx53Tl>Kk3-16RC?Z~{LB93{SQc^la<dsA|ym`n(?Qqj-&6tTgcW03)Qktoj0@vmIsu?#oe5`8n*&q?MMY&TcHWd<OH;dWT2B`<AG`Wf;34kC7lP~}r8juLY;dn3@jHYRts2`MJh*Qc>1j*vHaA1tX85WX+5l0Z90f8BeG)Mp-ue&3%x)w@!`0^1$si8n1PSBUTPt2{7zp!xH?I=@Tx4hJ7%fd;SWo|!Usor2An^q3x>P)hYj?L!6npZqU8C~#Smm2W6d~EA)A0Hu)dOy&WSl$nX{an~1;hs9fRbeu0WP!(Sr;GJDh&EuneA*Xdt8ro7e3=I_Ye!sOyZgbvMuJ}(hVTe=KpyyAW#E1<`Z7Zpd8TQ4|I9{Je5TvNFBAoB_5rU;rYHNAWZn@_^j}2;g1>BbL1IE1mCq=B1o!!=Y+!j0q*xp(^4uJ_0QeEPT2c#8n*u*Vc)Lg~kP9foc)Kn_;&c!)2I~)TlJ|c5BN*n#TN?>EtAtK;f)RCg!lSL?8tRPVk!S*;G7>xfAlM-}y_*@a>EYnNZK&jMM@FD*r<gspF>V@|LEaKg_>IcP8dqJ#;c%ZAzMJ>QITfosi~}=g8tyZW%{;UY$&dIEtr3<zzk1gXqJ*9H|Bfo)he}Zx9$t^r3?eqn%Hr05X5e>_;kVifs3|UH?)HsOhzUAwC7#R#Cg6gMh1`<7D@d9}&EE_!%tM%46c9~Js&GuVifx^s>xNMBx!iKTp9bC>aEPy|F|d*SF#y6<lW9F4!cE%;PpVA!JsJWzb0IqpDa>o~e;ZUC?_zar{7C5I9&w?DUQU!(oz0RPdl=hb{+)}XCc8J+BbZ$>KL2PS#4uu%4tBvjhRRGkogANc1fwmr5RPH|fGoY2BM{sb1na(m(j^nrO4Z1vsnnjCs^ZVnS0qd6BWyD9(+Q4`^upc-f?@G@`vG8-iAd5NcvT|mBz4K`A);rrYcfHjpx<n9*&mYO5sSc#cT0Mj#AC>UB(g1rAaO;0N1r<l8YsPoJ3%n%aVi$*IzVYrbx9~rkQg9$J3H^1dodu0XLaJq9a|?Uo)mym0;`6gIEwWnxTO4xrEFyz;2Q#Moqfs9<h$ho>(6VTRjU?E@#tnd0kd}v-tKpaK($Gyd+22G>XJRq6U<<i08(U2??z7OSvAJp#+0l7K{~kbt_Kh|%R(sOV1kAXJ-oT=CNA%=trV-u)~@h}d~Qc0+1IUW>O*8gIgy-D2qW-!pah#(>0)bDcZ}ta&3eO6E=Fnq$vRLvF|MeYaMaMQ`w_uG0<ZDn+>Kj@?Zl#;F8D-=Jetxsm#6xS94`D;+^f#NrzR~korvPrB{w_$l&3|{QJtY>i(**w{fp%ld^At2DVF%{s6G&?v9N=Ot+5o=@mJh!{f_aw5SNzjs&zl}g#_GF3&-r{ESc$(Of_;rkQqy5SGRQXiF+Y+OlOH4Rem0&5ZDmv7#RbI5p}*xOiJfaKDp639&Fy6+@UY*DhLS43x-Ibgpo!hEVMmKME3fpLQ8#AH%zOicF~tf4Lu$|n*LqFqhGUtR)fJcc_&+uC{|BrSP6e=SdUzL(&;*Ux|O0b5zD7_coUtzOzl)aw74dy(ctcSlA2YpD@_7^-&3x_@^a*=q|Q;6#Hm><vJ_1?4RgVwTTFZmVq=~<uexPzjvk-%qEV)DV5<m?P-zhAkBg|4%cNnEAb1d*Zh_9ipK(A>K{V$mbqU8Hl;V9RI)SPMdovJD+*Fl3XIPMs*|zVITL8mTK?@{nUEeK9;?g%Mf6hGjP#8}M|KF^i2yHrIK9MWDx2frA>Qo~ubZgYRNG+*zwD~qlB!;~0+7=Q)qnXD5C3Nm`{6?LSJLp`7{P<J4MnavZZ-yY;H=Xc^$*f%`1}_RS3qCXp${C!o1}bN{7>GP<BmX`in8W}i5Q-{~KW-6g77QnWW%y8CT&Uv+4uC{925UjR480Tw+EB|~=U+Hxi07n7sSc64bDyBkYt%LoFT0opx~8w8GNXNk<M4rrq4Y3nYlIN8*oz%qVeD}_KDGFpjehb#EQ8S!D6v{ptz+yK0?91G4H8)JvNilFjKw{a{$nx{a9pk$g+TZ0M4=i-bX3-mq5Yz814_$NB7k<Gh&@gTI|_C+;7tR3`Y<&YuMADcs&9U+1r;fj$ZRMei1Fn}t4h<{Cf9(DD$9^adtp>ne3%vs>yvFgyyKX98$M2YMMkpbj>yTh<ky?v=NIwED0Cs7zjg7E5L?{Xr-y#+E^Vw0(+5q$o08LdO-{MegQb>L@@i(4%5^>ZiGr>*6<c+ludt!b{U`*a#WRSkp!$;sMcQiHJ4vHuQE`n%Aq9-G7c-o%;^TlAfKJ=%?NgM6OxD}K%r(*1SO~`JH3QtLZC#5P*1^ALjB;UX2P?w)1NM+W94UdH<;^PR@vdX2Z7HU%KJ7sldZm&t<9NBL%I3v^S%>$!lf`ejH=uHpKX+#`)&1m8dk}k~EWQAtNi-&-?-nb#m&WrgA3C#Gl(?uzOpt7R^iLuQ(^|%^73>3zTQ(r24E>-SB`@%0$-z5DbisB5f1%Im)_m&Fkyr(z52MCSh|fD_DQ>_-4M$e2M(zq&Z(Rd~B3xs^lZhI1&LSd&&7#a3JSXEJzGQjiM%)OOR9SO6Z-jMZWH^)4{n)GkZgNX#6EHe)^a%AUf?7)o<Za_XHRc(N;ujQg%FO_tm647+<%U?#mteUvVVELHhWE(UeFZ1Q%5??;nBw&0Bq};YDGmD!mWy`nt5}W3`g|FDb7U^|pkZ44QsFFx&+)e2s43fOHY$SH#{=ks@H-FKrS4s=xLSTiuoc%~40&4o5oH7l9B(->fdY%OtM08TE*7g<*@%*+e5~=Apgt3(ngR<(^pB*{*X*j<ygxfJwi*y-F#)})9IklK`C%)G3*e!$Y_6Eio#HLv=Uo7UpNbX=KN2WFzr#z8hX+b*e!je>NU{}4H1+#*A7dGuCP4t>?E?y5sG^1#F44SDpiuwAUd-$#tXDK;g~CeDUh{oeGZXX;!d3xyYuSV@Qu_e#KM}uM_=Et<VRi>kFw=M2Mm{UgkNh6eKN}ZOPr*qBoL*|x;wiT;bP0yy?`7&5Bl1hL6DiXip`oKqn0CE&U0vNkbZwr+Uv9vYB2ZMdWSzbG_>CDajNG~h{KT*XkGbx!Q>9;MA);%V7<Mf#PFztAYs`maIF8nWs3BBnvwNh2jXtd)FQMHYhO)0@CCE~w(fj{vWhVZAZ6WB>M?$>tPV<t;h3Wl($JQ|*zo5KZSYBV~lG^xON$}VsmKbFH?d*v!;kXn_e~h_JY^G4>a2HKKT9ebgS-Qpg<=KLWl?p@v4dzEQ;SrbogqblsE1r?#($nU@sqXVf>a?(r^xMrN&?A*CZ8OHWnb1#`RLgLNs*}c=9Xl0pARn}NBEi1r^+?3Ii4$S!JEH7D(cVav>^N})iS_ltQ5xDkN(V3YQ}s)>5frCGOyZPx#uJj?_>wdOaC97KqFD-9Xq23=bv96r@H`AwEaiHuq4^N-Ke=TcSqj;2N|>_k02NCi2?KW<cP9BHuu76s6ci;=95kEpmq-u`tF5Y)RVoHV;H55Jm+{2#wk5!%IqCelaH|uh2Or{iHZ{!qggIB<THoRqR0-oHrG01Wy}920mlk)lein2y5Bj<UC1Bs>(iWDb%n=4002xZPO!;{5UF@rIdlAbepv*e57A4byynjKV6QTcsC=hQ!wmA#KMTsuW=Fi%8UHrnqGlI%3XgB2LKxdigP;5`#`}M-zeCc-Ndwv0GK|7v@ruN4R41<SX<TwNDLik@k+C06)3!YhiVbcL%c$#V3pbQsXlqkXuJs>gt&jsF{^(u?#cf)pw`VGm*$RaevMNBU<w<5Z|&+~!)IEo}Yh<x{y6t;fI3l#iq32o%OQ$Ul2i=FF|EfKn&FDMKc{m>;ZPT9X-l-J1|ZN<$(?U*>M;00UK^^3Wj*t7?abn&FjC8Few5!wy{tC<bUO}m0_eU-;1GmO})+2X3;EoP=Q0$?SOuT&Ab3>%BVgu}9nNNpoX213imLcXVGbON%eip<HcXaJ0H)UU7eiDFI2*(6igYe*duiz6@`Nv6INaL+{#9at*8%rDH4&fy!I_up#fUt7RFL$+%Q1c%|3mtV~<SCo}g_drC(O&}SYbfgZg-^{%DB5lvv;VO6JF(0P7{_vJNouiT@*1wjQ2?qV9-zzN_Z%$e0R`ziKX_5G=v}GW4@$;hk`qA<sRgk5?HA#&`NU$8Vfx9<g)d6joZm`f;A6RtS%HUEV#^qW8(C7j|RxjwydV2x)dnALkt;1ClAl2=LvB3cqWp)8|=>BZ?B*0bWG=QFU7~@xh?XfLpr{VFUD{qjzHF4q-t#tIm4c)WS9C&pSc!!QQ(nR<&clXVQNOE^2^-yoay|`-1fU|PfUDXt%aKZc&7-AuJgq*v-ML$x70r=1x)?S{A#BNz8(F8!P{%U_R1M^T@)>qwX^FoID_!3O-17b0{`o!+}E7Xv(FlXHL>T=<XZ`ttKT8{9^bj<;6b+Vm_=1ih4;0V+`&9zu|uV_*vtymeq1X69qk7}&5MQFKwb-S-QtQ)|)eI?m%fPFAK%?Z(_;7!%C;;{!G8UGn6T&NK}05KET+kDh-G+T2Ty$d9@z@otf0^jlSxz8`Q8#ImE?*m+p=4DR(-w}KHe)^xD#o<|h@z5HJZ-kUV=8}{kZ||RX^dEKE_?CxIC((%3>4;53`&KL|^9~1Rw6ToT+^;QWR@qkQV!4Yvjnq~P;{8+#qfrzO%b3Bc{*;L4O#)0(I3uB^S*m~l)qfG4Z%euh33(Q}|7BE2h++Ux{pFbr0{rl>AIZ--8AvteI}jYp(+~uGP^N%)=<R~8%C&?pk}#5epDzE@;`9>nlV=xt-$zxr-<j|pkOX{z*XKR!#;`mqIm$qfRbNW&GE~G7gC_bhjtWvhpW44f3zB-ZC7jjL;0cuudkVKD!@0vw25~Lg(i=sbKSrXY6ZrzuknC6;BkgQuJ~7_xFM!su&{||PxA?V=YE?VIgmY_<K0+R)<e+F{Mmhe*O>vZnQAWj@C|VQgAi;(Ne4QeDK@6?+L@pu&AvL1N+<E{e)7s8ss8SgoPGdmF1Y7}|t|@>Rv+fsI{0tG@kA9vRw&QYSAKgNvB<<D(Bimncf!a&_1s%q+J2g|EjxewE@@$O+jMwp4sYGwRMj$ui0nX;eSe*5S9I`>uN?v0ixzhJ+51*H{S1~G%7KsocF`tnGU!a7SZkmdJsEquo^0X7((t?|V{9o(j!}aWF*>##9@Nl@F>6Z2lBCdZsXfO}6<C2RfBck<CSkd=se#n7R-R&N12r6<DLN&~hPDXK+71^O2r$fF#G(E$tbQIJP6P$Lhn%(RF&^$OEsm*n`4QN*_X^&O`O{6gPPxQ+0x(%VJ=Ii^i{_MaUgiL!*@N#F6tGo*RX?DupzJfQ7@OlWvkWi18KN$Q{&PUJgJlX&^Hzx|iSs(~IAb_v~L%0MIXgi_7gyBR$^k@#F-{#V75NH(y31#TyOy|}T-@4*FYQC^&qZrVU0GYyaiX!hju{OcJW*8Vo%R*r)&Th%4n$+z8+qpb)l*H|n_WEgg^#sWk8>=hGNH8UXl-IVobg*7BArEX)OA;G$pY|mnXTzP?8A@SBmqj=rzLg`a3@ktzU?XPJXqc7VslkqyP-zXe!xLQ3+#aTR^GzUPXBhdXAWDvBxc*Mr`K7ob$AsS+P`m~!vtpII7zGgC7ZF|mCI=~roC+Dm>h(i)@@dtln6|@Jvx{8abnxlx&ot!QN;5@Me+$E?F=5mgTDaLt)uVEt62%eS#(b`mcKLQ3nLq@7U2^E(*?y%T%-fb|^nEi~Y7z+=UsZuV7s~i`frPaGcm*P>jtH|nE|+`jcUx=P@&qD22VV}N%0GnU7Jk5qV)kJl=C5w2VGf@xik;PB_lc&n>NO30N~xECOQIQ`O|34rKUNG82ofF%?D$J}0HyP}D~7JIr0SBa9<VC5*lsow0J6UmlqaS2qZFOuJ>3W7<Ujg0t|CZ2FEgkSJhHtx<d%%z$Bmmf5O<F4Rw8tq*~VEfDKOxeRLty1`K6pdpdN;fZgd{IVVbQ~1>f2R(A>>RP4bhdvKUJ^QUsjfa-fZ)T(e7L(jK4`JRwc&0!wu53Lhm#EMp~@Ws3s+(AZWmf=@aS{%qHO+lm+=0<u<3qCrNg%_T%y<snB@d-l)hO4PiftgH>H^At24e1(!g!Zx~adk1*{mm0?4l308}5L5Xc*ea3l1%*x0fx=XvINcl09V+hm^_y58E?>ba#72X+Uo->RwMskeTr9%Wh#I4U=Vq1bo}y`JTtg+)1Q@i6;PL%1{<>L|P!~mnQ!bTPw?)jd4{n$!=_n2(0Z>TwV}GUOQNYnFML$HvstIj&cpBC#X|mBn1Kz2PsH<p&iI{h;lKG!6GY8x|xx0W9@!c3#q;5Bx=lod2EP{UI?%OSS3qjoQun05kjp2}dg<q)4ztyRNAuW_05JxoGHsD=I<Kh|F=t&k0)kA*z-cm!s*$AZmM7(U(BRx=(S7h9NWfTIddX(YR0WaAtW%j8r8e)80oyhEzo8ZA1)rF+y*r9f<L?b-jB)YiojoScBB1MH(AV7v=1C~_ggBIt$41h$#(F4apSb~|<=*SD!fXN@iO2g0u1Pwqf$=!Fc8h`@vWhcc{UQBAadJ3zHTCao%%+28q8z=50Hi|<SwndyPr9tEDUN3hy@0tA$FQRGjFh!nO-4RWmV`dO`0DZ>Ws~y+y#T6doYN5djbQZ`MCe}d=D|Szhpfxr7$bfJE!s0h)wA1cr<qq0REn72Vo`OlfYa20K>wNZXqBc3%q3&|T>g!HaS9=(M9I4YGX>-{LA2%n_pgUc>Cb<NFDx>H(6d8Aqct5B0`4+hJU|~jm0n|@LR;4jtR&)r*)sE@}ic&y=z>H$5qSwW$R0-(!G$Flb)VUxEc8Zb}1CM9PG&Y@vOORI#yg<tfoKF0pDJhB#`N^J@f#K7a)6Tv?4ynHo{VMdJ*IyNpi~`b>08+~Lwc0ft|Gp;!(*VdNAAQ%Fpj9PRq*5qvKjGRHozE#bQ(<Tw`qOR1;k^{CO2q`gz_<B)4NGvDcn>5M*&9ytho=KAZAr+*lFYNs(SWIq5?ff83O58FIx3YkqA<I#kkv+jUJ_;}Dc57)eBYp!<zuF>(dPKXN)Zu*xVk=dZ`%j|u-n45;nC>$HUIzw1TNUZW2g7iI-bkZU3oL*Wrr95nGvMv%tSG$Y*$raNV{|ELo6&wf#|4--6Oy*aQSxn<53hjhcgMdJWqz#C=|NL!gw_$+th+fd%Gsu*8VXGnzR{Iu4jHsxV;1wAHtN@E&6t}Y|gw^6Ls$<;`&q4m>EFU(5L;?jpL!?Ma5>_m~9FPaix#4Abym)(kgqexYPbxLF(B#Z_Yb_k{bqIjeR~zdLHn*G$ugUbgTbi0TK*!FA&hn#S@b8{dmnHioPC)0Z@>}e0=%NhDKLtGp3>(Vtk^rdXgv@L#B?%R3r$7+n9=ex&Spo2WPOL{r#nw=^hOWIkZ58b!Z7%qIMR~OOZ>XKVcnY8g<o<S#%pPk37g)Cm`IOqt<344k|n>1Z0+VfV`QK0(3IY@PHcWXh}3c79o6Zt0r0w4F)b7lBFHd-?itR%C;Y&JcY(%P!@<ROs0{q*SNLkiYdQVer}|p=bE9clF55rmAPNJ;&N9LJVog2W)WnHo=>5}VdbgZqAFAnbm&vXYZ)sz7-3;N=qT%g$I%D<-I6jo>e8aSe+8Drv9b{)8fyk1{s`{(A5J7ExZ$M4*D4-_GfN%EDCet~MyKjK-Hfg_M0*{8!an{pW9PUgqJ3{;F?KJ|wvti$C1jC;jLDS;mWX@$e54@G=`~1*8*7<EMMh+||NHA$uhTgn5MpTKks<Mw*OaXunIuQbA@8P<$C#VIy`oF(xqt%AKPy`UW6fZ+6q8iUb&!dls3is-nI4rTwgiYr4=Ujydz>oqxo&gc&YrKG28rks^fHnWVxJOQ>aQQ?vsxMFtU9I@E3TpPT_#Yy0S!{pp@leUqh=}ul+YB{QW^MZO_bqkT=QmlEv~Cdcj%x02flgILikPX$4L!vL#p|Cj4cWI5H}w#hw(Jj5^u}VSvf~pTh4?ev?t!S67(*X`rOROr#vvcn|^ng=Ms@BbjT2g1IB(a^S(Ke**?Q$-Wqe|<eqJuE?CG;n5t5tc$LXBpDI$!Vws24%;PaRSwV(#jnUit3m<_%-X%qBEyD2yThOO-W;)uC)6+2)3udh7vJ=||T()x|eZ9lF-ERv^&g(vh<9SwKgnR)Qbd!Y)0aAy|9^WzKjx)5-GP<k_q7JUi)J>Nb;5JvwwEqyIV~%A&HJG$CdI^rR$vHy{wK$>%#oZ{|z*br(T^!&#e4+<jEmumqA5`}uOKs$EjBmeDSA;=&hR=heyi&wpeZ$@5r*PiC#;e)N+oMl+sNC5CnL8H<R1C!g`%|f03Pg>EY>}sW(Csr-51O=`bilqyNfb8Z(H;w6kq+wq7iV9mhQGbTSKt<Qc_w6}?0fQebpWlqGqYO~(v1o_9!e`0!u>4apiAf~0?jEhY)+29n3wY&{4pOTMm_+W+CjVuTyVqT7#)A?)57mTfq^qRx$*@xCh>kq6K;0E^S}Ucz$lEnP3tGtW@3urMK&&*j2v%o9j<m0mmXTXuU+7btJfz^>5X(a6CM1=Glb9lN6_|Mm;`o;T|J*5pY`$v<i$K_o5%A)nc-%n)nJAEshH`iSo+s6=BR%QzBS_!yF>yr0yb2NG?*002Gf8J!#PcPlU{7s9M_Wusc8mLyE}z8fcG>^?@X{5AfXJIca--0P|5L0bwaVvNpexgstP<+2V`i)t%viv_xzmVLW6rwkOY|<qH{*IgIc{eq6Gt>hy2hwkG;#=dNI1uUfG{+-lRvq5Kl)bCskv|@g{Y-r!JupcHmFr7END};<Xwis4lY&Fu5pM1^7=98#Pv#s|*r;L3_FGX7rvf^5osxlZspr<0M2$3L#$L4^a81dU0}&?Qo|+ZJgFaSm{~?rdn|>+eDLt&$ikm;TgiPeT8x!^$5xZZLrwQOURp!9DA@(p(msdYLgSk$Y5g!?s=o*$30~i17t<lz`>i?3XADRVv@(zVBgjv)WN%X*oX0~CD^{;5JT6AWS>QE73iTIiy&rr7SZ4~06z}DAdwe{RFwE-BFm}s6!BgBWMKRbKKp|S3sm*D`?cqS6x4#~?s|y#aHrWK&R<s6^KSEuL#46?8XJlB+}-*F3g+?y)y4tx02H`-JCFSuuw(4aB5_%9o~o6+PG*X|Ja5Im-}QyBM2=yU+6gbY#OrExZ3T}d9W;eqY8)1<<i3mLU1{hKCA-kPuh5dNylJdFF=^r_N<eTO!BmH0=D1U+agLXP_p*>W>K&sQQpH)JZ@y$yJ5c`^m<p;NAIyr%k9P;?y&3pHQ>m*j$jp!2sGsykhKHq{am2_SV7=z4Q9YAv!1?zz2sC)z2||Hi_$|!;@(3#+Vsod}V>ovIuRu``9YCb#&BcGWaN$jZK$~$WZ)%w}d-l{jvFs0+8X0>?My_eov~oL3E^+x6Mp(u;{%Kl91+>nB=buC`gf_bnW+?j8a~TWeX6LiV4lsr~dfCZlMoEdewL8onvEKB|F8pK@+J2$LPYV^ezo?S94gQcFfr(F&{GC8@+%NdKx>w#zsvYHHX0}dMkc;*Thigvg;9Mkb3o|pyBF9QoaF%WYP9YnUgX#`plohyX<0-1s3-{|BMN>%!)+v$bzKyUm=L`N&iFrTJ%d{bahL_oEnP&U%ojgE$u*_^M+@ZsYO%{HH!nT|7g>641Fu=L773145E|QJjtv(gbVyU@|&1C7F!{^#jINYGtIBVjX(_`Q&)l?8Zj$!(rw3S$*P$B^EaqOU)B!nZF=eN9>I*+U=Jfl-6wgi@g#orAOJ~u$vK~C{Xhu)6A8(w|t@D}5!CR=+?>3`6o8x3X&wxz+ff3|;8r}XSdF3U)$PLM0`^}vwRu(7fMOoDS-Wz5a|B+^AG6sM$aiI=sj`sW!l<LhhpKtcZKeAKI-)f%+i>CfqnytrjGD1nIrx@xCHQ;I>ieLNp0<ev0+{>4G6{C$H56aIbsV*mPI!z;pow}xee>%{hQD0Q?U0kXk0@Vo;rWJXfg+)0y+xyz%-Z=)Csu|o)hOrU^#1&#b;#J5?Cc@f9k2XL22p#^<~_J8|{%!w|mlt{@;UVc5<uL>;y;miO*Fj~9FymMOIiR{FDr#)U_mc2MunC^B73vOm*5z;b2o9Oh3Tq=T6&EPr~61|F8)G!WSrc4kG7YW8=Yx}%$dQljBINxF-_c;!LEJI(|16t6&Z!jWn={9OglOmqRi^Q;LHQtt|;qwICwpm_;V$swdetC^(!pplZf|{-@JJO%6|GA?ZwL`a@q8K^`6HD4VyGKB>YG&ktC_mTz|CLF3Sj;m~V~r%g8g3mXivp*H7K~XvH~Y6cfJ+%ytsT~eL>b09d`RLz2pja&h7>*10hZd@F`N^x-BVG;`S}o1!tyY{^yIsyoJ#XE`9U6~ez5wDtdyx0n^l;L!OLcr?_jp{OfA|rZiADojJGX9fRGWt7@EGhjPxawu_b)P{RsF?vAs7L`5=uM*|kwchVlDmBsWYGn?MPsAYau?86dhSWuIaj(F^Fw+kw)pDjn$NC5iSJM5J*hnVWsz*R^*m;nba|;XVm_>PdqHC$Qt4J`lS1gDC|dFkHKM3bPp-8ePc|MO>WpeH31U4*g-mCw1GTpCi9((NB*!%y=mIIR~Y+U;|J@o;H>rrW2jQ7a<jF3U_vCRlb6`Aj6|-_iK4k9d1@QUu%2#svJc9^@m6sDZch<cbZe_PZzrdt=M7Z-F2&j#{_*;bkbN4Gu_vAx}(YpHH>26npJ2fJTIOxP+Yx8pM^gcqRF`amu~2Ac>lXp_e!|xO!h|-<D3LCF)<@k*t5Uc?r4yjrh5qFHSm|I1WQ(a-r{R@@gwjv0G4-?ory3TfvemW$~CthD+jP^rd!#`c+_%u?oR5MTSFqmv}}J#r;bj{4L8sZq){+e>wWaK+`m>IQvy@vXrKTt$n}2=acS_9P)?sx@0eC|g3yF~LssHSf2G&%47?EMT`P0sWIfRH$j}J%v<*pCjX?KfDFu25@Rp6E3kgy6D9%7r5jj>8><KF}tjXVPwy|=0e~B~;^)k>bw5C9UY0TL+@h~75rD`h!ErP+J;2CeRc>7-Jb%tN_EiO$*gMPtgSh#BkyDaFf*)trE4jw@9w}B8X^_qou=h7@`&EZeZOHufz($~!&Xxlj0&R7oJn7d$hAry|Ny=7C1npzC09H!3yZJs?Tv?#QYO!>V9me6NZ4BM5=&06{}C&~k?9fL_5;{QjyW>^_>ergZ&FZgbAXeSZp>vEtO4{Y$|X>#7qt&Keehij_^p14>&kB8f<O=8E&704}WoN<C;AA=BqJJI>R4IS5Lk{IBz1bHA=#G3>ts!f<8(@n!sKY14?d!iV<9J%S&?^_0%_bi67sgYkZ@tLoLy5m*b<)Lf4Xb3`%zG@8W8Vdr#q4_ZDtl=UA3SAIHN2IdQc4ZT)2e|fl+lbhSLh3ig<<?6)pkGEX`PoiOCf$7RPGH^HJKG(LV^20+3!>q0g<G50|C?E^52!u#o@+o}fiWXqC)iV>oEMC~Psb;{H9n5Gyjw|2pKFQ1$_`ejs3mEU&G8lHA&-lkyk{g_Pa_IDXd*~v!6k7e-Z|fZOIK$?mwDw40kNWPgz@7V66r=u4FV(;Z`<8DUzqszx$P!!Xz{_tFPj@b%m^@wat`yfFS#hkjqN{)Tn%V|ElU-htAXbJk)o1UMOSip`1*?~fL-Ma;xSCgRwT~wXQBEux<-9j)z)@6+nZ8Y(iOLnf^$e;ob5sbr$=y{pHSAU0Ov1N^Q1$45!;KKaViN%DQ;_&c_sr(<e7<-Av5iV=MdEsfo0GNYi=Qf98R`sjO25EKiq_~#$K5;k5oy^&33G<mrg^W2-oTdAOOc;VC%`1D}Vqnr3O|^izI=F87-6vMHJF3GXLrZZ;(d$=sR6O&4LV{tv=Ez7Y@>=*7F8ofIr4qHdqpR7X!g4o*rFdUoL5Ag|!R4L6Qq9;~#&JF5yb5oNZD@)dIZLW&(0h*hFZK#;5&nKB?7BNAo)7K4gXI(`K{~1gfRvS=wo4y{n+kOWXJJi=mU-w(p0=P3GgDmg-*aHz%|+@IwZ(Irqg_>@?<p=AQty+BfXE=exEaR!gL2K64io6|bkm#1ltygWqlHzQ7M#bNEJm7dZUvF-Q8aL=In&sW>KBVzAP4!#3k!5O87BZH^f^<A&#h`URyNZ5X@+Be=y$#d`XD#skS)1!+-yk}Wq@<g2}@-$w%{oiI;k<FaEg%ODr@irPjc@1{S9>5_Y<`Gh3TW%m%H`8lq`UkHwGfDfMZ=IaHe{@fBl`wc9Z4J>L=iZwbrP!!IQ`M%A92Bo$Ab`*s}Xa<AGd2&1d--A(8ab;aEDab%QRfW&&n}DsC>pOJ1)V%ouqZzW~Sueemb=XbCzd(vWc@VGA$RSE}J;N}>r7|TgqDQhf^(p}k(<FNjy6Y@R0-eCYG||C3bnWYvf5Gys*S+RydHJ4HL}E;*5G<K9t(E3%h-){wNKT4Im^4M|5gtSD@UjxZJ%d<Om1ncHrd6cGr+^*SXs5A<#g{)Cp9dAR*79>UltQDj3~YNPkwkQ}!FpheA{b5NuLe!+|FXTer#notnuJ-ZnMG8&SP6$!2yOHy{1VGq{s^mC9%lIkM9AR;9kqW1q83Hp)sIORYbc6kX4&Bfj14Kc<B)a4ax7Oo=a_DVR(DZ_kgtiV!ZP$vHrw@T5w%CVt-eI4r4Htk0<4d|aZGR11&!qps$r5d{xi1v1%fpSV|oB#l=Sda`f3ud)na42OL==x4}(v^{B^rm8vRH5FXVih=k+H+PH5%OIPCbX&bBf@2YQIziz+~W>kJZ-a9PbLRLwjUXjHYXKlL2YKFX4jn+`PXwsWEMo{&}6)Yv%$9AGZjL(r=Hq;59?nhI07ot7jty3X8q`!D0_;-znSlBzM}z>H+ETuAeu*_@iL0Sc8QBTC|b4n`m(!5Xo}$K*`G3}b>ij4I0L<ghRkkn1^!dp6N}4N;&-ZSpX*2ViqBIa&%DJ9Y3desj_Shy_Un`~i=K9h`EL^CAvyK7#EH@cIf2@u%+=6+lPG|MZ??-Xkk7GsTWQV<V~1&w!MJh&;ef$!#HoLZ?A_5iM!CvVxEVB5k2NaNRSKmche)kJ?VmCD4B*Jgq+)u37L_&%i%`ZqdC!nuZE_bl4Hq3&>R9iPEcKEJVAg7^xaFqMImqH?EJ?)RRv1T#!15#{3Gg4pu)Bj#7$&LzF0YNJR57y@s=wxoL@j47dT%@rWb>NW2D5Q_^n;FY*9G5GaZmj6$)&KMw3s8#pS+vyMVO7jCj1bw9yw{n9Sn+HM4I>>iYxk<j{W`0~A;lA6E$mtI-ados;HXHdfMo7{7zW54h;+j+MYDeWQiHK$o!MDVWn28K{|`pxyo>@^la*N8p&v4@1pvEMOpLlxJ1B>?Llgc+rTv2st4t~XJDsiwhs8bL~BxIsc&a}06#9gVwCfp}vdV&KQ1XdpWB=oNzHrtF4JHKVjd5CR(Xv*zTui(vf-WY&0ztPXFe-Q-Xt*XNVBdihpq38_Jr6IAlNSa1RoR}jkl;4l5EG2ga8CdBcGPXL1v&}sM-R9ZCp@H@{L?U~A|7%1~ad=8(X-Al9gj9};y0P&6GF$^yc)MTUrl8dy#2O;OS8Wu@shFN~4_Z*IEOY`U-T8Pl(kN+q&URq)HAp-8fSrGEK(j>4%-~p@3bKP-4Qa;74!O!9o4iY6?iAW{LK&3F~?H#j*z|a17vReEJ+8rQ1c#Y}+7nv(uVR$+^YGTK)2M3Sbueg^#P@&<NeUjr@9>17#JvtEYsuaT|LmWd`d&d-eTZG;rWP$2j(>~X+glk)&VG6Hl3VC+`BR*dIvKVwirsjI6FJ1G=oHOGjYzJJ7$7KHwNk0*ik}tO$!2|+85tocN9Mbj}BtoOMMsCNJ87DiNbrJG2;>=Zlpe_vd5(}+l-?J=6%E8d?wIZlysFUwF(1=`r>mC2S#a}?cst3%13EHGvm^Vfq1B-Zw>QySbSjxJqgK`oN<EFf*Nc|_hw^j!Qc01Y^&ekDqDa9N?w_7|2DRBrziYO=&+3CX2G*w1fyFbVb>tOnJ7?TJAf~27lgC#T;FFs0H%p;UqJu3my^_cuu6g5VMN#4=CRt9qmCI(++BcbwI)JB~OU?&d3%rz2Jp+&*pVlYwAn^BtJvdT>+Rj`XE6b_{OD&{cT20t=qV74TK(Og(9B+=C_P;a%v2l_jLELTmBnabD)2<nJ+5q|>$3^7er@-o`hXhA^4!P6l(qnxnBV1kAColR3vBy>^LHW)$3Gw9;_>MVeq{aFQb*vexzsV1l+icP5%<|AWcu44awTTAh8*9Gpx`|PvksUc8+wlG}eAm+1Rb6HzB!0m#j`ZVp91ezH&%467>OE0cXM;)3~#VD-wjgJWAs5gLAk|r-P(-tx>iUuL}F)>^Obfdtw&z=9iCA)8SLFg!k$KT{3^=-?P5k-Sitv0>W!Zkx=W$v1h$5#0iiS6^f^^7d&ma|~=>H4qP?8I{lG+0Nuh4kqu0fv!Gz;AGLKgw#Sn&%UD0bT{5M2vbzuHf&vcTW5~Y>|a`F7Fpri_fp!r@!wd$lTCpkrMEh<cHM(uwaGX_jw%2nLyw&iinFF9WFOTDk_akuhXpWFM|TW_WU`h9%MjNlU>-YOygPyek^o{%%Mmf7;g%8$vj>`|5Ke#qI|`c_5+0<n{n<kV^02CDPP}Is5+fHdC0(Tr`PNgRQF@ebF@R@HR1ef8^E04HQ=71h{N8%g{5lbgWKd>6vJFq6Smj5%oO*k=y*ITp?~MS0Zk1?p@GRtA-i>KN2b?RcLY2Jix(%EN@Ty;$^$_t`2Jv+n<(>NH2@8QBEqS4TjZy9Uda~@vE9U;aV$s16SJ(&9(0ur=SQ`N<wdcv_i1&rEIrI^?&rn46WUiij&$>i)*=Np=M{=t{FLm&;{`sjrQ*fid|o0ImC?Sf8^}sbNak;hQ2A2woY&DH`{Da2YK5uvyL+O!+v$RCX0)rWoZd;lMRSrH#>C;?)=e+UA>eON*=<naAEt~MQkppQNRyFXtRNFUUT<QgvRJ4hnmPcE)v}mv;qzpcO445WWVSFyyDwCk4lgBK4AD;GGX2`4;XN_Bt6kcvsMp3ZP7I%3v1EpQt5_<5Riw!jRhP<58B+JAf@Z^`<^~6A#AE@0KrFASzMRo*2h%sjMch?ohrt(9fj`?bvvpa8`*$CcP(?xuRxY=}bA9m^Z&pW+|3z^c1Z}nvQ$tJ-OF4CC02eL=2@X8*w?OEC^MB_=PO2>dXz3(N4@Epo8F)hW-UJ(A=<Km|;x${^))wt=AW5Lk0Fe_XwaCbMhI>*J^%nAcZ3o6W(9UeerCO+}b%moi^JwotmPUJWrYE)mBd|G)J}^_!?acCZFYw{X$G0nyz)gaTMTj>a`_)k<lm*hgAFi;3iD%)>u~&cX>*IVEd&fBE(8lIdB89^5sQ@d1sA9XC2J_3pOv?E({Zge?LoToNKk$~cq_+GNxtgKdwGWQIqz>a_tTYbB4rH;fo6%hhrV|t+>}fg^k4avq=HVSuk?Vxa!PtxeL2t67?Gg)^5^2wOZ?r{K8t8#20d!Xom|fg-ob@qgf*O2UuGOP2GeeK;24%BHz=c@X@iNRX)5q8wvj}#1BIXlP#}{!$!r_iq$g8Ly2AGlU)qhc(cLuiGK5uec1<$KX?s2B$YCC5fcizH_CG^BOEebun0Ke-;g|0#IH9K?c)TXL(RfMBgAxn^|txE${iq^%hcy8$JFZj$F`nYp-95-ty3zYn2y7Mni{OOMvU;|sO7yq)Nssq+%axJG)u1(VLAm~Ca)v<DNA-iY`a-p@ra((%loG)>u!OS2zd-DZ&ez=PYb+<}+^psJ8GBa0)Vt#Mb3kbsA*m#2EKY`?q(|2ki|Jao$9BQiF^OUlu6e@Xm;lp2J>=l`Fe%|-Iuo?8HD%!Fl()UT3bCjq6Ge^qgA>SLo^!hDycIrf(cd^G2w)9{HYqQ!{J!`^VGiGcR+3EE6h?`b%8KUXSURz7mR_m1g$%~V+*6~fp;2|?5AT~xmRl=Bim7u%QOCRP6P!wKKR)O}(Piv;h`#_gr-Pd9OR$1e7W({L7dd!pOu`vcB1t@OA>J`icPxjEo+kYI(WhwUG`ojr?y|NT%J?IzdDaVcuTO2~<PP$)>%eyy<#xIXQ!pp@Qk`1~RfMgrTr`BVQAZ-alSUfO_nB`Ux*Q4!IeY~UHmlBf0F&N<wN^XM<KA#mUq_cy-FJzxTECTx72#kC|&<81f0AwtuUK40vA^kr7+2lhA9fk)|)n{5FP$fs$D&$d>a^lpb6ht2lq(TaFQ=r3A^5*!7q`3nvn!Eq{8<@|Fz=J(L>Tf)9b`#-?HIX(z`)mkaVR}k5JZdh|y4r-FvH%U9ie}Y&ii*8{n22uNl_@&9fY%WAUN;7Ysu~w()f98;%>%(S#nBhU%)*Kre8FN~A=8bRGxPZHZ;I#@^8{TM;$6_y{;H|poHt*o_m+1oFgUXbOQyZIC)a#!EQ$GXz8{%&>+b5~lblYXAHYs$)Hdg$t0)0ZpP;}z0`wx2wo;~=lOy{tnDWiIbQka&7UnZBYWK5o%PZyy5L)b5%iEw_sLE^d1GOjXUhMRO{@*nm^n@VXZfoywaS;VlaCR{FSxfhT_4DaJyG<+TC%c#NF5O9`)>?rG>*+Tt3i~fjZx<45^cL?iI~?PxAc1<VBbxD}qY+Lopr2N>+HifRIU(ufd|1_HD;#s#!}E)0Bwl9(0hdR7nf#?aZ|PdUh)75qc*1#c0B`w47WVPuGuiU$X$jTkeKALFNMvbu$kX^K0D|KJ6+xWQ*0XQ=P(2D%TvkWCNNSgqp=}?yB|j-*9Ka$%GgH2>&MK{>x(n7-G|ZFG&RE4YAP|F!0h4T@9IwFOBxk>T69jPhR1_S!Z-Q~~(8uE|v0kuDhveB>siN@&L3}FjQl$xl$tjHDWGL;~I%Mz&Cm+SF0g|K);^OBY8_}n>&Run)V=M2IPlYZS8(k%&@By$TfpH#aFG9V}vQ0u=a(aTHH=Y<m8l`^D!Pj_d<dmjD_cv~hiPw<UdP)<gnx52R!x#EdFBS+>+25c=q{NpxM;wB#TuX+mDxH>A-warGZ0)Hvnrf~&+)xbf^@7$z?-{*#t+d@7MRgTasx6`53B8tDtIS2;&=%vrey3rVK(6r2Dq|+{(`@v-Pf&nTJecYgDX$+1__6s9*mO?spb(JeA<DsZfC~J9(*0m?H^GM=53!y2DFi`Di90w+Q@97hb9Ti}p0o_tp+Cm1LOS-kbshB@RSek}tup1s>|otMM$JAsTKtTO>*GpbrgJkcJ`6P2Iby%VrxwuNcC!7JuAEQ#na_ts*J3P;VU_m}yE6n_ulg$ys7OmgdeHJzZ7F7=TV%s4be$V5=>Zcq$VKKd2cYu@P$qa;%*%;%b|saZO@f2a30#Q5gt`_eBO>dFhQ9mrBu6!&881vA;LLNn+t9d;sMpR40GzLs-aa|27$p`M0er!?*gZ6r#hSuzhyd@01m5@X^7fPGApz0LBxpwK<fdq4zN?g2I2O#s)fyRo{%l}+XfkMngM4rg+qF(k*+Nq4$nRI(`{pN}JdE9_PuRiG<aTHY-Q_!7gpq8nYHT--zf@n!7jfH@*T_iM(|)g<H$0brjGflx=(`t}wX0>2Cvk*&&gKGwzV;!7&u<!AGxG__rSM>z808-+Z#^ZsAc0nF#j{NmLeOG*u}WF@PuVFmkI(G77)vd9K2i?;VWa#G*BPua7XWKPiooIR*^J)`ZB2pE$^~BzYwDNLuuV^1GUi%dxL2%G#d29K#X!RKL#v;f(7e5%?faxdtmOmb_(#Q9LDdzNBQN{-E0lU1aoBckXF|Ac<J0Q-3O)eK6BZG==hi@-S~kf|O-YJ-FrwqoekBeJ15acqee9Q`0}vgp+Q9_GGaIs707%Qg{|oPis1pz7@X?}J+U#iA4^};^HRFk>2oP|0X*JGdaXO>vn4@RzgD(M8pnXMU7ZVj)SW#tbL<0N~vZ&3t&TSm#Af6C>K=@<ym!fW~o*%oI62*$+imrrWM=upIED&Pl2{Vx~6b|=pPgEbKjnq`z*}>6R7`wI>;Jttj-2>4$s}d`d(M`)fPR9=A|HPpN*?3eLCl`|vrrPb9cP`RVGn@}9>5!hn@)BaiWN$|I9Lj=vuIiVyeczB<Lj!N#i!sNHc^k$j7bDVK`->nsNlB9FtVE`v%K~nbVDRV(=<ZN1hjDK)qbG=6Cv<e&`GA>BX>rA4xxww3g0q!j2^*uk@80WpLAl#LyyaQdR8;v<H`^s9!T4F2)!`|}iJ{IQ<f(rUr4PQvNyfRi?dRTd>U$(*PDeafzG=;*+VuZP0J}~{4+kDZ)x63pa|_d@z=biFRd;ogJQwetWr6`PJjYpU7RNvVdi3N+ApsnH$iNf13f-UU3OL{E;CYO2^ucOr$#bF_)WA(aqW{`XL2v2DGA>|1%U-TF3l%K;i4aR47#Z+1Wrg?Jh1{oG`G8M)CuR6@Kaq=U(0HeGxp80%@&(uIOiQP`MT(>93P$+~EIekUft2iV9BR5bx8G?$i5tA9=$-SO8`g9b%VcGnU-sM(N<!01KTG#GX+t=+aRcX+g+lYJuS99ifQPCd+<8i^1Q0uvCn%S0Xt}~W)8qkz7RVD>T62&lbP5h6?*c*ET)@YJDr8?iA`2I!aK1q3>4yr*(4H)v_z=u(_d^_FWUP6^7nr)UlVrNd^gO{Fq%j2u$k&QJEup5ly@-9I8<Opeo!O5Tw04~zPe(jW?hicU^?8s`s)sRG!l50et>oD>ZJ?f>zxQUqzgX!wgf?wZEA!y77g0sdgR_FRg^%A%-Vg1U$pd+cnLKio%^hO!hpJl6-f|GfH6kH5MI+lnZ)I_a*5@c%zwR=h$N--5`%?Q@!0LxXCqY<Wav5~8UQqZSoun^>0dx!vI+nq|7IHyzKKo=AQf*rRz^a4r<b)EY*yTumPce%)NG8X`qZ6g!{$q{VNYRGXVvPENaFJ!h5D^>;?FAAJh|~w$#XC4Y8a2O~5WsanPH|OzgYX{|NTSoBsG8SAqmbJ3#-cJrqYUU|y?T7locK+fB`7=?(1D^wxd<81Id^eC>Px4yURvY(^fixxjBryDzSjK^hcA6%{-nDDKY$zp%rKf()BM!mPG}ICtvZ{6>gBJx2t$VIZ|+ih#|hLJAN}p0+yom$kDh}awnGs>C7@I^*02(rb*_MLk~(X~9?asqit6(zgfmxDks{@xN&{O|qmZXlC|&>=-e6-5c=%%3;BByXwPLCp@8d{PZNh(tVuy$2qr!!ZFr+VtWK>9(vZ=_{=E~4?4l~Ss%DYWBmxt`QWiPz1K9SM`t+Lxpw$(=%Ot#qf&eUNRDM{K8r;X)Cq+CyzDYt|b+s{~h8)!4yZFuE05uJN<bl|TpW}1P8wezt&JMMG<7Jbf}?*o02=*#Y9&cbqKlGfk`)GLpfLU&f)teEO$B`Oz=LCVZ|D(Fux$8l~jubuIfVHJ&`6LPJJZD=rdkrTMol8o23lKGqJAOIW~I{S#2@%#O+2d%X$LnT3|FK7mq{ZkzUPEgA-*7bdVMkAEdW9>F0Z92+ZP^n=jpD1?AeHi@-_?|6s_G;c3wR41Kgo2FbdGXu0P-#aiE1zq(ayJPHoU!`mgGR5e!Zv6e-Dy<B<Br}VhyhSQHq@p%)8k(g07~t>0X6i5cr9eXhQU7Xufr!1WL-L3AhGLS=CpYZE0%&T@U9C*8Y6oqAu+o=wyB);i(*Wn<p+Z}R++NZ2l`kA^_ATmbm#xM_q!#w-5r+FTv&rnKze1$6A6*Y|8HEs@ujGzB@EVf2(4~RKa%VaWwLYa^*fmg%D3a;@jO?_xtok3Pv=}XYa@~*%_4)5dnjY5Rma%0Pz0pd#>qr~19|m}IY{k+Pv2-TX65!aQ|<iJs*s6!?m<tXI54j~Gp~C;F*6x<&r#JfKPtc#wz<70CcHOQ<Gl+%$3tH*IC)RpPiQ`$)*_Pr+8=?(0k%KC47g}MJ;6M==L)zGsEqe|FY~O&FwZ+scwkx{>z$}=A}q6squ2$KNTIf^CE3Y;sQK%>+NS73g^w*VVd;A*!{%SP=X3bLO<>cbfipIP>XJexCMLvMkue^Y=S=LBnQ}#)>94{$2wBD65r0R}S^I0XgJDEOnfL5Ycj``J`G!_qcf>iFz!Tb~uES`6U1`tDYKtPGi3nEUd&w%2Q<=UqS?S9+#dsuzaza0x${#y#<2Ef0j5W67xF|_4)@TY>jsFKPp?#Pv1Vxo4Jl~8-RW+`7cVuL2x)3HoYLDoP;#N6oJAK`cXQ%yaiiW=OTKsHwv&XWzI-uZ$;;HNPLOtq&?h^KcVYQ8Y&265p^%lDj1ibri&q#yxy&$_>MTsSROV-lXV^i@ASvnAV?=dji9Qr(tyj-P7$!<=egxqqXk`h1p@w`KR`mG<8{%z*%kN!F&M+=f2gdqi9VVYUb0$iUUHj^1B<AI%e%grg#csiPd{{1^s?u(&kA;ntKQ%3b<cr;fg`3~1>5Ib79WwRcShrAuYk%bm^9H?@P^i~^eG+@dwP3a{EY(2eLp2W+d5Sb)cp?}#1Ol>iJW&>7V%8QW5@3{uN49xIbDrU>muN-k}f0u7HU}DN+;vz)$UW)(Q448Udne?&kO!|2_nC^UPGvMQU_;VY23?jqI^mE&ih62kUS+|(bdoHa0g&ExV$h-qm>L^0b7Hd#lJtWg1Rv8~E8AiWgNttrBSk=eQAiN)ej{K?@?-D6&j@l`j{bL!Dfu-&G?0&NdF9(C)qk8!JRGQrj%rr9b9vUI|&#0SY;{@d6BLM~7;IyFE;+}h&B$i&x@fG8q_9Btf4C)NT@RA!R`h`UGSN@Uof+RQp5_>H0LXPvCjiu_yjUDLMvBupxAhx(V`)3@5?oFT`*!(_vJK;Ari@k^KL>w5unPWD2kR%3>uEdCsr>i62j8KvqoB0?k-H6ok0o$=S&7wQ=N9rtiw4JY}=&=}}*|H@-d=CrR2r&!XBNzNcR24S4<NMPKpB}CS&LFyatvUj+*r~4|8J=~o-g{CZ_s`<QR@9k~KoZ0WlwYx~cCjFd@bE%WWki*#kjgT&ryBoFAf(BvhyDfzPtHOTrmW`}1*PMCq};aYRUld3^2D705b^~=wws=$o4EeN!*XbE!8Sg^1n3R}Xrw==vqmA~zl-F=|K&%B6jY;OQlU6PqgMp~aI}q;1Mh{RCl=mXxkoY;WO3d{=<(JJU}eut(tYn4`cSjUsma!~jl!^I#Tmx;!Vv*ds-EMpLuF}sjIXUMAs_>KgVXC!o>ES(A}X+LcR}p+Zh@Eu5LY7|X;ebwenbi0jb}>_gTzb&8s^P_w$aw)^jt+8$-M}?!>Uf6wIp<`K2;ssidahO;iDeQt=K=a9-Vu}9zVebkqy!m98-q#2#k`Ie5)vG`0CVt$MCSA<M3A-zE-mMR=E5ou!iaFSbbXxJXDHIZ8M0MP`Wq5^#n8)D$$qzUwRE~?=1Qz8s9Q1uGPYi{tY`x!XxR4Mj+KTP<R`hQ4z&~JFMk*tg@}*+vU4{x@1(z(MVXsJ#>jd^d<$4Bx%^xv>1}dEl8K52v`<^1>m`k%E=3*BNW=z8%md{MB%JY+pSjBL@mlq+tLKam<r+>uf?pR_GKU?3<berr&l^On8@JOjQ<McXkM3k)rtmOyVjg8`gG7yj{a265}~|$7?*HZKwE4Vd3o2TD(o8ZU{sa=vPHBG*aA0m;dOI}iipDRt(=`^BSMCBazWnnF#`BWbnO#+RUm2gn>tyK4-E9NTu~=%fj9=s6s~w$8jM#{htk`0feV3y>J4R8;ScOpaAzrzty^+x5)or$lfJ(2aK^XXf6b(BPxyRf%8C~!GV*hIj^UP(Xym~rH1Kwvhk(9J=zi{ICi@sGBS+OB*)*t?W%dgs@BkKN4pF$m+;YG>HQouXpn2jkC0Hv00xvWGtBGkos~OmzqOlE*4Hy*~@^>wW!!7$wF^z)d=izHy>PbE}{3#fPdr0siA#h+PI6<l(m2EOn{a8yT@PQcya1Yspa*1?DGmPBq3?0p7TA^s6hx!9odgQjGCB>yUEIkUmisw{{*d!LZ16KmQve=WksrG3_E>NE{&#w0iOIf)d+8ve-8)cCI3C2cKR11fn(%!LEmC+N&NZw_reTC_TfGgHT4L9^lM6R-$X<BNEsI1$$>a2u@sN;u8Rzx)3KtBDcP(5qljWc-pHj)LjTWmq;?SjwYf{%1{T&G=J3MZr;bQmKPUEH?sAiZ^j#V8UYdQOU^PXNx3<aNSCe_BFKW5{oM50a<9^$2ixg(&NKovjVF@AsQyMiU1XTE4W1@84nRT{ojee}pbJ*1aOKR$3N9wA~{Bzsxeh*Q>qtZC@PMELd0)mEv{p+5i(__uNM=`b$#-!aXo9&B=mYb6!8aoJkD|VIc4h^ej(RU${(pGk{#vn-33uQSez)I)ZwWmE`<hhp>dg+7`Eqj&_^pTmGXHP&bKVtuC^nSQ<37sn7~HP_KgI@sT_f+HkrpA$A3QZsUO`)*6K|bI#$--gv{{+yZAPob}ritHyvNrqnZ(2Sg*?G0l!EE=lg0T6l5`Hso2@mPaq0iO03*g#{>ebsy2S<9uyXrPOpZ3bKZ_CN}O~=Ru-u4pPaqH9Gi5cOOw@Fk~p_OjkpG1)a)3$w;MM^cA+{M{z0^0dnkR8t4+mesin{Va~DkfderfGtfy#p<V^#$v~;bbe|NMj4?+;%A7o6q=XK8<sN>em8%^IW)4Go2;pgk4qUe3xN^0SSwn}Fy1A^3W!HYlFNI#qY1K35Rz8NDg#ZQGZG`xVoD7So9H;_ok`8Nm?3_%OOLwQX4cV7#ra2@6Mat5a`9!H}jcX=f50}}9L!1`!;<KWH0<f>C<$xl;a+vQE&;bnx1Ag~`V?VCuwe`IcEHqNwEhTgzsWA?Sx1FZJ=ZE`jsqMlfv$o-Z9|c>6LU<n;HpJQ#6<>RtYl+CXS$St{EmVB^ao(nr%K}6|+`CI!Dr&#lOeK(pMGQtj>|d#uMNdjU8K5nJ<5Y(r;nB8mdvs&{h-7b--;F9Rb|7zT;378-Nc&U+s`LgV)pi{6M-b0~9l*mx0`QnD_cg>5BOOIS?7B1BJm!~|BKG*qDt><ggkC4-wId$yMm(z4alEk;sa1dgvYOi;m6%fMTRTqk38=fA3>L>}Pm!XJ`;iF+<v?vvrppu82gWdD+vpan>^MziRd_>g#6z622qrMlQqNAAd?Sj=#Ix^um~ZfHB#@YL=)pU&NkH2q(AaGOA>iQ)K0_`<e5t-OA+qB%)NB&lJRca2VO7lc|3Exnq(Upl73NpWMLETLB{YZZc*(StNj0+h?j;l19V*WJZyis@Jc5UTjc!=oE3c5R|M9|t7L%t_Ce}cB*Xip1$F#)dn%I0C6X{2Qp|X?2rZ(@JJ1C4his}~K?Ng0A>F*F=)hLG_S9nj~ym~#c13dAi_}q3s(FbiZQ;&Cmws7g)sjU%RY36Y_9f}c9hupp_IT}0>X>56=R66BhdD~&gKyYGFxr^%tsM3Dn$jnUz2#6?g<n}2}>dB{~EG#FS%V!-$34d;MsA0fVk3?~Du+&fH&>dg#7UpXi4t+)cQvm(yI*QSQxqX8GKRI)#hW3@l#rN^9pE9&I?B!u#P2f|k0RvppRqw}(#El>QVKja}K1cSXu_M{H`tiG5*(y}G81K8I55Hu^g0;pNg7KrRHatIX+B&Sh|G&dXTpV|ytrkpbN_Ats&SGJJX_Uo7W&f{^kIm|fb~7Y5I0mSjMhi+|hvwKy<FEeSa*{twju9_M9B@uGJ<;b5368BL<AP<sf@-$;e5e{<eh<*@VTRyxmiI8ZWIRuH=}N=BoV}U4R~qlNdH8em^cyEKHvm>K!y+3n&zj(L`CVYF{VX73sj}p%Fh<9iK7S0)n;=Q~XXEmV+W>0o$Kg#FWqLr759n3x$3@8{A+m_?fKiR3gDSAcg3EZ*W23)Sz!kxiJ%|RzUC-Sz`&-&=E$|%_o8uZ>d4j--@2qg-hl^Usz*8i@)x7kGmxRNvFKOq8Jr@haGFIW+=aA7I5>b!-DgF;r_=?>SIn(8Q_MquN{X_K!O$`bE9}1mfjMV-`johQS$L|*yGQ;uInmrWzIt)$Kc99%Rjx|++z`)#i2UGF_TtX}YIe<4@UJf$<ThV}qpB(6vpqx+d|Hw;v7BCW>!L6oJ1>a-y^XR+nD%+g5AfcmHxeH)pB-QvvnPOao<x+?p#>m*+Y*U?hm1QZxX=qBrORImMvgeAwC-B>51-$JBFip9BNC##yw)=5@VqQzD@a(3aroLmU%!MM-T<#5hNp7yEd4iRF*ik0Ij_c6H5-T&Hpqy}kXIW-~y`@k0eTr$t<zfljuc!_jEQ|gcf}6+kx$D{4m{%~^mwaWDi97Y_s0u6WQ-WqUvMrBi{0Yo4Lhv5?6#1l1x<<zzmrtC-kjRSCpv$n}-&xg}&LX_PhV2i;l7kNb_H~ReQdY2ktY><93#+bSxqY61=b*^8_);K^7?o@3hn3ftc>pdsJ%__BI@MwBe<At$uxH+i5s8R4*^;G^QvPz0vlmVZ?!i_70x!9wY2zPw=7JuXg{+0$6qA^06fg~~lcInCxCl6~8P&eZuq0wgdDf#|#+nPpPXX9arMaMr!&IZR(~7_YsQpns3e@UD$;ypfxBTM7Y~4yAMkg0qfBlrzRBVZ=BvBJW1@Q83o}0h}0^cht=MTh5SC)&Vu2?P=kf=MXP@g{6Or8^`8qper)|W2_{fLasX7|QyHcWIAz2fD%tyO@+p(|>Y-v9KP0<FH{z7U{&njN`-+58}YqVuojtuY7#mD%_hWu&(26;U+7TnJzN&Y*YwW+;6{TQ@__7L{|-@A;nufq)~N7lm%G*0L1|`j0{4C6%s?mw2btYO<<lJ}reQCg4O(R`uI%!V^kTp07EJz7!c<l57V6u$oB_VChxx$%Vj#>sxpSG?6?f8pPdH9gA7sIdOxp^@{Tf^y)dfw4mZ;t}ys|6$Y6x>_a;c>Uqbuh*f`zm8gSyPpQcI%D__A8)VHNI3Bt=&G_KdMV8%^VGm*++<A>6<BGD#A|V~O38GcnB9O^+-l&E06VBK%r#Fv+s&bV{am{)y=7keXEMveNZ3!rTAe@7y2TLxxxeAGdjb&M>{%}f^@+%5Nn3Fe{P7jaPmTqP=A<nQh7HmrgB`;v!1goFNA!huZ!hRjN%y!=-Wu;eXj-waNVOXmi*glHAu(=g1l_~Z0RH<nRp_BAS^r6Mn+crdNpOa?Z^ao4RijAJ6v>h^HNM!O9WjL-O%&g`s{Qhu(yV<2+ksf41>iQi|nRUX)g-5<ZNY5fNx8jT~xC=)BDIqIB!^3c;%FYQTqOc1>HA^BaEXO1e0@-7rryz`;#j=AP)}V3JlXtTy83L-Y;Ym851A3#c{Y@M_AqEX+&5Q7q2_jzqx1Ho6Tyy2{kTO?11(jV@u$5Aag#G6I=&{adx+q=Te|~%ZlRHcC|B2umbt|!kcXH@pbFiPX85=5RQZG&&t>a@euJI(O=oYnbj^fi}RsNNQ1?3yz6Sc*C8>F2U@GwNy)psOT^LXg4kOduE(d<cS)}Ef5(Ke(IIocS!DCVAs9QOG2grF+G?Ef@C%XGc<QoB3yoFl9KrScUS10dthTpIRMBrRU5Xw(|A!LTIR7zRuUurwCWr@*S6dO)eeb&P+ly9#U6PkEa4|JN6~qQM&9yPs&bY`#~V_j6Yx-d)X=JUTzEv4;-6@*+=hD8cqb|4=Vak?AuKQ<5j(UD9$((0(mr<KoQ6YNPoFStjPO$Dxv<fGK&Zc<)?xpEZM<<4rNx6qj&3UqNZ?xt9Il)xMY?+k6a$=K)UP?2TD!pVQkMHT-y~Dv%RFq*E<(%=c^>R>lP20P$1YYyBc6^mD8~tg+LV10ivY3@s4*14u-4ZKu#_`7STD47+~+653GL0Szi8a`qQH3X~!d?Ac!m&w%mXZZ9Q0OpK;|9UeEazW8utAkYC#B`dmDBfXn`J6cqh%x?u1al(DVA<nfCPL@{nn9t!^p-i*T3d;&50-;r#h2jzdngUlf(Tkyt&-qkXZ341R{hPD_pXG2a8X1;DedRlgsI@a8I<+pe34Cv(2Bg=AyeZ>{UirB{lMCohVj@(At_QAzRtB)KB#4j;OHdI+^j7EDiCQsGJGK_ZTD>)!AKFJAe^(b)Xz-epI%8GThZwFL5i_d*XkdWkM<S_Y6_?|x!dbvceunj=YJ4O7Kuo454~E51^F%+hG2)bZ$zF#>kOz74WSD&t9VQKv+D1b5DilA;2X6!oh&bWziUNkL2J<sX$4YU!2Ai^HZS#_%OP#}pk}5+0W}1+d0lDEFkTtvgLsz2~saAsX#*u(Rbg4gj_)JES9?XD8Qj3AURV~2={%pVK7g8mz1GaWbPpjGns8ccFubVttq%;ayQ+C|US99P;Zha;wAbx~aWW9l5sYAlBIgmWNV(>rZj>X59x*4vjcuoE{8v8F9m1><}>;O}{eYJ;L54ZuD*X~5mj(4LDH+)z#h6D6G4miB0KwoA61RnNJuvDK|fZe{~YFyx_3=yRxid#j%0O)BmY4n<1vL9$2K)nb&slnVPZZ%Dn)+7)EXb6Hkz~t2qn}7H>q_>)?vvH0z$Gp`xd4EQv_x<YPLj`G28cb%yEvP}Lh!v{=C$;|o`5(u{eC<x9Ql@x|C@c1>UA(5Mk!Qg?O0;Hb9a6D%6tNn?N+wBkt-yj`%@jO_e=sP0{bE<4&t{-RbjfQ&<n{wZ6xK|Ll{K90HStG_5bm{VB`AT+XfuOC{;-KF<k(w!0hICDoYr4D={ikGM1eJ{)r^?a{gx<RV=_=Erp>t^4d8b4HmOi!7DR!wGWBQwIp%HXac<(`ZJ-wU6#9C>?SwR_F<aht91mCR$-1!a6D&N8Mcg-ra66zo<fAA&v@kDL1OAI)74JNaTDET9QNn2Ge2+#<giej#NCA}V?PZunK6L!-uTHU_RBG6YqHEr-oDA@fB!QRA=*S)ZlzMw+J-AWo6Ft;7aRq+5ts{In0oernN%bN@7BM*4bs*!;`CrE52=tMcuA~q`ImsZgZGu5CyBCcRJgTh&W72i$<UCve?{&<ypRKn-J${mb#DzYqa=Jsa549Y;48Zwr4+k%4q>Rt{!Xr!7C$ZUIv3F#3#~mHn9odbb4=l1e=aFUH@w?$(%W&dJwin;*u|%N&Btd+}=m!YT=Zm~{S#4M&7Y5A+z*z)T0gw>j(=BDf_U%LXBqi(5)_+nR2IO6K4c{5&4zr4jp+#uGPfJZ!XlA-Z@}NBJxpifkN%jCVG7{aBE&=I5QF>Vv8Y++u8%809lR=aMLnIyNGrxhhSy-qVd@OgS6!u;h$dPRGhWoR8Ul7PEcBb`7pzzx7vheHeiYFj2cj~in&L0D`+^LNH><T1Lx^X&Xwck`IZH#U$JXN{`{EN&tPha>GaMPx>Q#vAb!UHZ@v;-xe?PrWZ#euQpn$pT&$-UdK0!<@dnIn>qh>;>+dS7xqOD+ZAlJ9^0i7>)GNC1hB5BHr-M2#cgo)M0G8%&j8j}}6OvqBXUP0A>MG;`Y-V#;upw-&ko;ym3U3_M5*5V+i-pe*qO^RQ65VmO+E3ZIF%G}=OY$GbVx1))V6Xf)vx!>t#N#8q>_dJB{C*l6+YBf)6!>4j$M?nvSTgfheJdS*JTjG5HP=F-yINOw}-S1N6Kkk4sa`E@mV-EjJG`%uhMRbsWlL0C4tsH^C+ELlf9u+H5`KPp)a$OUypw?5>t@-+m}9ce8^<7KC|Ra;gHKorU<Ud=(3>A8ASO>kzpP$Ob+=NDP|`IW^uI3Oyd<!z)f`By|B2unnoLQSO&%y=pgW#q`oVP`k5R>2y*IBO#o_&yl<hB|IF4oT+@Oih!dDoD9OA$_0>P;@#?Q|KDCM_l7TY4hL=*q!gr;N#<v2|o=9`crUqYY%?iX&rly4s9*&L9#_;FO}9)Lpa|JAhl!b%aEUIFcm6;dv<jAo|P!cQb?KTXG1Ya=naH_d=F$v@VD4WGB+o3#br^Hmy}fzm|~Ag+<XQ9C>oRg`MNAavZL4-d-$bh8$A2_tLj4@b6I6L(T$^yT18#13oZFa)pi1b73Tm^CXddGKpGdDT8{KHGv8!7_okWx)*uttIXbE(Y3JDEMBv=%R{EAF$K0+M^Ja4eGp;;<!za7CO<0Nj%La62@?KKmB><=pM9jwHp*k+5<Z5%Y#S2e)`?gxORf$^Vv4j<K63GLmDn0Ky!ENKYrM#C!@pa)IU4$6x{@R?))Rf|U8`5^MNc8o*66>4dIY}e{C=3niPNnxjw8+pJ-Yn>?erXJ6sSKwn>E4-Uj3Db&qa8Qx1~X<R6&rew5kZcEGbcY#TeQy)Fe}>%@C_Ix9RdJ0pc8z8>E_cwamWKKp$N=Y8+pm4Fltb<@vhH}0H?r#oY_#^dKqKzugtw<>2i8HQ63v)4_GUneNm%;roE|4j1um4u7Z(o=1y2Cm+bGo=W$#}#FB5%C$~%P*GF5=u;0usxl4~|RO$n7+3>JQC)J0JtNP;S9tW54=#tf{JZHA&g>(Mkg*#9Y_CP2u>o3y{-%ukY!Qb^cJ3cC81mDAeBDV-BtosEs0@BOl7MZCc-Ec#LI|O0C=g08xg!Q3lN^sdfSojl@(UeQS`RPtUq866zP(M&Gu_31*@_IIdVwOq~R?RoYXutH1ajr_U4H-Nn=9I@<9yq#@c?oNKn;U}lrnE8paIH$e3rk#XGriBa0DRI6C>v`uqmM@0YdABa4rOLPeV>#axJy0&Hk14_gsc=cxx6i~uj{~#R7orX4(z&cvMS3snLV|K*G){qx{rm6t>!1=YZi@?G=7M{QrtDsbYDmE_K<48K&h>(&WyLgcu><R94?c=O@(#~Uk5y9{!k*oz1csGnt3P6O6+*Dw<w#1rI(S-E;<Df+&UMtRHd25R>!Dw@0$0lzD|LWP*|w%nR{*{TYXqphCP0_t-U>>?PH|Rt6ixN(A6I@1fWwE)7c1O(|zV5B*$M>ksoCgnqsAb>2s7@JG)8a@IUY#F$mus#I0$ghio(=#CyTy8lNQi7z3pV8Badg{&1JUTwyT=6817xMKbIaKyVOCPP?-|+NbaM4+x~@sMv~zXvu}@phKFB)H9NlSAYK(5i1#&Q+&}9c&3J<!WCkQx;^4L`_&97YkWX)Fs4^p<azYQuyXR(RtAPdwHvSM*;|4vWip}}2U+aF&8$v_)=SNcFvbhFI>r=Ve!g2Od%%<WBc2$uhF)wvlP7XK2GP9M`7KTb{tPVOv`0Qjyp09+&jGl014w7a9lWVG<0kP2Ip*>KpAv{t5=BdkZd4dm?VD&olQ~J&B(hiaU=^uK7#S#)0JyI~X2wbEA;wJ=*2wp~;<s^0vs2~b<%-~Ff%9@65Q-Gl^=y7kb?&`;1oJ%X%~2W6L#eJ#q2*(h4ka1l#;_G%Bn^0hevr#TBEG5iPZe@+Lr<F~42rgm8Gz%U(2^0Vl=^k^M>Uo6YYq~uk~I~EtZuI_7al?aQBN}0i&sYPK~yGWi_t@Q{(ripBmt9Q030V(AxB)ZB0xaLk&FLC!-fKr6`+WNmz%QN-2fM+IdIx~<JZz19*7dneLc;^VgGm4iSCYsJ64DUbTcqlt+bl3COUaXAW9nT4uyLv%CNG+NroEWA*ANX%Av4o{oE|blQ|P2chN2*iQs#Svt<xZ6_+)^LxG-bK2pqRTwIs*bmzlB6zC;e^gA-=e2lYDiLkon!S<RYFgjL^2b=#`r$h1HCH+U|Zo3l(L1aXW0;VrT#1wTo40xIi=t3^F{HC1M>2|q<u0$#Cr&0D<67aF2N(5*)-f(y-L|}9y#v9CF*mtby(pkpj8&<L7Uv8Pf<jwE1{lK5?Ttc5N`{>EKL$C3IV5l&I{ShWIEc<o~_l_lv6VbQ<^MzX0F}O6Q)xgV#9{_Za7nq^S1!lw;82w7G+vVT3ZPT{Y;bzic#Bi#|#X(>gljs{@&d~^Xu|ho$sh>nS7Pb?|e}t<=r@>u<FaD1B)z@LLzGmDO#hIaCkWOhYy^)1fUteGgQ8%iud3U-H1v>S$>?!ZWlJFVD@5`T)lxhJqrTFuXX^$X6XU2`}72BY|(U8=3g0wlj8nTqBVW7ZvGuCD8gxJBI_JWbn4cQU@K+;A{y#K`a@&5H?%*RplL}&4p%EG(&Y@}kfC6-E&qUlv8t{T+<;V=I0v+y+!rNG7gH!`BPIyN>dml=b|%FzI=r~j#TWWW|1syzOk@z@@L{N9stgAYz>p|k1S@;{$haYy4Ti2&erH*h(Th#$^2FDr&C7OG>YL?~Dya10jX8aYnqsYb8IO;K)aq_!N*f#*za*DU!LFn7dTzU!um(LG;+h{E`0ZN)-9SAm(rTPu04C2pT7vvJISzBGeRxy@5pEkqs5@h&Ca(aEH-^hJ+m@61BRY`Xkzk;`^<-jg&n#}6B-)ZBB9Mcid&^5^<0Z0+Nz8YfoJUk$qJ8Jf|g0@x_{y6*(^KlGuuHQLO^-BbE2U)dH60u9xW9{Eamp)KJW$Ejd>@fSooZ$Ra5$v&i$@}^mH<X+Q7S#(g6Y}FX;2qkH;DsZ?UJ9d&pYv3e2WW%?e`;vj86B-K8lo!x|rK?xu-S{FccVSFquD{};9)-Wrq6R+07H^D<BBNH*mj<z{EYaYN(2EEJm^oge)L8*Oq&eh1_PR6yp5D2>X@?Iq#$^zMzVN)UZjYba7Ojd0ghL2C#BMf}EeWXKh_J#sMC(e5#(=ua2u6;xyo=%9Tm}$Y>7xo8FE)Qtgd9nuy7@?l)NHJu5C%Eca;5JW#-JQO6PnC@&X$>#xbs&7|6aP66mK2WNxzi$0>Fs_g_t@o`1^(eeHt=su;qpem@hpOxI#4jD%%$@Gn4y|;9HNtg^?XLa%E_ShS6Rca&YbrS$tlYl(m+biT}O$(hb?Xuy6$9M8;u34cubg#17lemdOYYIoOyWe*C5e^3Z;vI4q!Xsk*si2RzqyH<Z8pDHoVXFgoEHi725EA4^0aE}Zhi(Fa%!t|B4(pG36{4X+y2<jV4GD0?8l@FVy)zuuzZ{&s@BpNg$wD?>I9k95$CLyDY5=jX;mrDRnG^fu<@1gci#0I>Yn<iH*tb<ng+Z8Z#R?SL|iw}ey&gl)}@AU2)g)hBQpW>l7P3TZC)*TaQ8*6(F?taQwa?Nc?m-pfu^jSxr>THg29L?ke+Ve9*(h;Z@xX$;lXm^`rk+*ywD(HVp1$0+#~i?N#P_NBlZ)WD1T*>tT{c;pzDbIGJ<vD5i^V_Xko;H=L)W}PflHd!?5PS#rzIainD7TJ)FHq~YxXk#<Q`^^`${`gEE8c;35lDc@LXET^7XxLJ2X?L30c=s~E2MO}IMZ(m`L3p6LfHKg7g9h>D`SRe#C{G0)$b(m;R^@cvxRgbprAK%v{n;fJX%v<If-f~zr7>?5zQx(K;a1#LT$ic)W@d0*W<x>+P^3aad^#|mhYEQj>}bOdwrb=AA+=^1TO(25459Dob@CoXL+5*M&P0Wq<(o8;Dn(?W7L1;ppKV9CF;qvNr9}W^;{+W~+A?aSrE)o`XjbSyh+$klQwR(Q9Ku_cas85i<p6*qnEhgkph-try#dCC6{il`R-lZn!J;WiuEjzFPSm@#+M@U?!%4Wlv&&Q4tfE2&c;OOK#~j}QH>BJ^3aS=pBwcMAF6PjR9^!$?P(f`vvPIg!54EIhh^PGr(XiGtT9I4FxT8wY%jNR~?sf$$@XNQsto&~_NUO1k^JeOF_#2_J(ahsAfoWv2eY!d`x(GQQ&H6meZ{7q1wt#%Y0P`v!qh(Jj;AH-C&n7)aFnIi~uq;$G%eytC9&j3lgSKI~er-$=Z)gb&T?yf-?|iA719jx6FCJEGB&I@IQr#E-{w1(X=`n~ZNH8hCIAQ`BO8Uh`C&JS=8T<HKXkPnKLaz&}>kR8Yt+b{Q_@-!-=2yePtR5C9!!#AS6!IwdJ$Jz=Nt*<7T|Je9<B`$O>I!G-k^}PYt&W?6yu#%i3|=LQe7h21f3b8u<G3R%c~~Z4`Ki8x)EMg&k$Uekl1?_UZhgN1d5~}m`N<>1m*Nrc%1*9lB`0b}J`U4kmSpm3ir8NBM|D-zh`(r!K9!q~nFe=+#nhjr6t<Hv85d&{=yY^O>23kg4S&1<PnfRNdKNp3Ec_r8T&|?0zW4mpguqVSB2f@k&#mLV0GgpiRVhF-9O`R!APs=cEwKV#_1Pd4AyZG-8u_5#75}jpPD2_sayqPEKFHSF!})q46Dbxk6;M6(mKOoeg7v`)qJ5u4@+sAb7881G#nm68);5AJeHo%S8X`4z*r7V#PxY^92VRDq8=P<Yi+dKUs_H~@r01lANyAvN$Od=R;CqC(s}*lXpa%Ia9cZd5y5SWBQJ})ugiTZhWN&r>T6Bbr$vr^~L?-|CZ$fIslPpzVxoquQ1|viqkO0xZkmLbbRdH3aq8I0Msv-4RdmZ*%rK;3n%^BT-z;$MVIP}aZfWbh~poKO*f9^R51Ws#?y$30dnJIn-QzL}lEhU0QB7421KEu|JozFIwpvwJy4{t}&&rscg!p%K$AjYATq;=RB&`xPw;7AeR9Q1O!S~$^TJt(p#I;^e0aW>k5!0jiBe*ILTn?CMpE!1+L@53P_6JEmY9fK&xel9P&PC$cn{?pG1!R2a%uv6!YUz%CM{7P(+8i`$nAMN7vm-<_T;M6#qfIG7k+xn;<c|!J}6-djTcuwTLM3G#e9d}b{7|`?oV7ZGTbrQ0s@N3uxtfE^(Q`rdk+@<*#)pjF8AJpl1#?~Vt@s28RLtcCWITOwHgMtAMNwYzVektSvE|$JjZ?_;%ZjBtmR$H#OEe<K*wb66!Bl<w;?9mzFG}mZGC04O)*6QU6Y9z5w*!4B0KB&nojwq7=o7EG`TtOFo!uhn11n}7@J|R9@KrF)<4eiObMpyEo-OPX0&SQwsfF_ICj2278A*`FW>tG_ev==_UoJA2^U%=8{9E}r5LI|;IhueuI6Xg`53V`moOx|2T5FET}aLlA#Ww^XN4huAf<afwr<5$)b?~~;KD-2e<&5ZoQODI;7z00HBG2bWui>G{_!JjSDok0F#+?^nf*V&~;@13HrELPibw7P#ZD!N4`skN=LYUz^6kdU+z^5>-t=Q})8y0b^YLod5jxpMEQ=6!F#gTt(5mp}$+rrU~I2)aG$`FPIF{g!_KrB^0*#1!ob6nR0xeS6zu0fZbc%$&$7>I=I0Ann=}kr0Bg8Kq7_PY3*`59|hLG$^-u>XIvR0r@=L5|`bS#9YF@)Bn|>DCd4c7Gt6oA!E!1C7*-BQg@q;al?xmL<)@Imy0gl0){<($mLBOQ#Mt*`Rb27>be~yUvzb=NDNDkO&9Zk+z*g+^(~Gxcf6Hr!LgY$7TyM0yJU4M$#76hr7n;aWnS;eXMxF>)_@trj|9?1bb<Y4NkeD)a5a$h+U|VJM0N0XMmpd>#L%3M6adU=s1ELA1iXBD914I?Rd^zpso7M95(A$MZ>4DtWU|Y{&3}zalViqAqLo6o1lSJ&h%w1(fCB()F5dukhXLkchop<25hz9#72c+^(c7FZbrDx4J%883s>~AUPg`E@g_eQ92A~T4G)LS_arU!|m4YWXzcc9!BH(sr`Z(pDaR?xg!}vz-9gY2F7tZwB0>Z$1|Lppw6^USqY!s8LlqD~nzO}Z#9jy7cd1`ST%^h6-$pZn(59Mk2l6m55dn=wlxaYxo46!68eN#BGgWtR`xj#Fhq;mwP!D{W`v=C}(vAQwDhTHY2AeBGLVR6cn_{q1j^2j3EfL0q?j}pP1yJ)~vz~~log&HHmaceieV}AHk`6cGwrz{wn7_Mc|kVG&Dg@-x6RUf>D0OvKL?RkZ=p<E%&5l+4~)HK|%Vl!LC@yysFljmiD;G0O-F@0Z!ka5^{NYcPbsacdkKD>minHeY^)CU2g5!vmzMG<3S0t3p&A*&cFP?5Ei1HdUV_-Y+-#=XoKqmko35Uc9alg53P8(XGT;=cyZkUEP_RaU{b5%VAVBxlrBEw-?xz_A%V9!$iv^<<$Cb|6!gww^k&hf?5V4ALcfGQ4gJ^Cv}}S(%oyuIts&g1*`M^=#aX0~x|9Un_XkR;_|x_p*^10F?*7!e0k+2+<fK{fFZ-LUsEdmskNv<AKJt&V>7!>P&jZSpH0T#o0+xBIe}vvJi6Ua);kfJV7swzOhrLmX1G#3B?gL^j*Y8at|7tr@z)$Mgp2EmL0fDOtNAhrcFMAUM{HMDS(#DyW87XzV9J5F_}#bcZQ}uJa}`6mYPJa{^G5~B>}(&;wMt`Z$0776*K?4g`wq;PXs@c!YYup#WV$tv<OcrN*Z;Ni|)CEXkXigWEDp7Vm}*_J#@eI21!ISgpgoFIKAC!M$Pz$0L~J!3&=isz|{Oy1a`S>-DMfzFinf76E52bg)U?qssAL<jS0xy!BKG;QqUt$jW8oDL4Q_%6Q3C$iw6rN0<wq|1j9Iv_NXIhZ%o@;nr+(e?(ZPbxho$67izt2-vdcnr20sH?_iSvl|r8H5~e~TC}ssXEDX|w#i#3@CV)inq>T>4(~50;-Gw_3EpA^yf_4oMdQp-<)x4o1#pDF1__o8-hV+CnPxOAX<eviOlKDyWn=>{xUSV!KJ(WQ8RqUkJu0rUxdTVc6Ym@Te@o%87-y0=9eWtI>Al|cu5TkFqly~4Zzy=)?)O3;GRA9e~h=}(Sc6z4PYMSluGl4%+%c>VGJ26v(GCs{sx;gHZV}T%T`!2Jv=mE1j6F=Ybu=)<;E(%8mr5n@~I_8^r3pffFY#tG**a)ILv_-cG&y840AIK&StUBd{^qr@i1Kplc-qdSRjDz&FT70!%`Ml7MWXt5+WP5TxD8UYkzb>ity@WW~gQYRFtumlf%a1@BP!NUzFaWvCEm)=>no8=jg`6R=kDIv07)TtH6xhnAr2$@g2j-IHM^XOFh=&3Q+eKkV0!y4cZ*GZYC|2LAH7bLMm`7~*p8h`q=~pW<N+Xwn#cVNU%HpU7JHwboRci!nm;jbJqbp!<Ixq~wFaW*dA{q>M9q~Mn_Pu#KNMMyI>r%>;Qc5X_l(~sX>uAX^2ay1q0GI&K0R#d;w0#$M)7R(X$Ef}9n4Ry_7?-szNGn6F4Qcz=97@~k{`7rc^gp*<zOHY{@X+cEO4LP7ch>0YR@HrD%<sIo5juVE=dS$wI*ZvvD_q-qtgz#I=V>0O!Ug{O>bOY$N6r`NKod1#(`F*(AdaMHj>+Q4;D9E9iMbFC^bxU%Cl_bHN&ou&ye+y2EpnX6aU>B{B}K(6kq})(xQKKR66X*(M9yJ7d>lVZV%wJrqSTwrZGvK>ps^N`zrjeOoBy-pZ3m0d@4TC+&O4jCO*zeDNekbdrV}qB36KCIi!FF@7fgTj7H9EGKJQ=Kb-xeT{aPGgt`Kk9ZL{;dU}UGP%_NyNGfsmVD9b3DN43Jc6>nQ<)&=`vV^23h10}}B7DgEQxf6x*p+T?jeYzf^G@Dt^%1~5hG;2arHLIv7L*-T|4XZS%j3X7AD!Ua7GZo!ZMnRUE;^y`b)pUY|I4PrnuHd1yRCPT#Sw&Gr`D(^&gqhH3dl7@CgHiHq;RS?PoGizL3^4}%KI>s@zoD7YOm~#IJP0kmFLh(NDotu02#Gp(bxplNEAy-Dn0VlS1*b^Y>Io$M+_m;LTemZ^7eoRl;D`D3{P(dg4*k2&9^2b44+;wlrU3KaSuB>;6*r)4HaX~8U8HiRi~&r+m>{>1+vxq&_3LNob{#rw=v&%dhm!Q#;ZcVaC5O%TKjL`4umlVGDXTNEaSMFv9+VB`xemaXKvg;l_$bFIQ#3ZXA{*fRGJtfNSuhtu^syeB14O8=FIEuf%Z9(K(^{LiNo&Jk5F{3oOr-*mM2u1-hl%_F+XtLrrZS-T&Gf?(I-I*Soco%=&eR^qJU@@fri=DTFw1ti`Sq<Jn;3HWp`>fGMiR|wCs$(07>$-HEb#`Dd=(mSD!LO&`YkqK5?<@G2K={hgPSkotqblM^F?4sb7W+L#=RQ%L2J2Yh&*FO1TE(`P&1~(uRr3qu}wwM%&M6Mw!x4jCg!~nF<+V56SbGSl62uFF3NNq)>Nq~i4{mJeDE8{?nDce0BJ(HqYqW}t(?5RKPNimcv4NBenqRTY`*-}@5r^F2ZqdmjAauFGFEMIX^$8Q)0a3+g&76~sJC`YwZ{HkMUeX%%xku(!M$(^!v9px0sczQ=upJ-!ZxA`U`Y9$fy9^u>xYk6VYF>Unj=;O+68Y1joH`p9|SqHWg6bkshfHc6Pm0=vVWl|VB9EbO7-$t*TpiVvrH!WyLr7;C!v_d-1MDd>*_Vfbck*8^^b@n0cY*%UAw}%J{yOLf~t<UaQ5fY{j2L54VOvh%>r&=3-pS)QS<)2+XU2lATr%Ni=rmEJGdXbS&B&YbA^XU?-b4#qK;$&#*?djf2v5|y@xuqg}%bqmb6<zaj1MjQ{m)9DaLdE`^4*>X>B*aYj#T(4nvYojhIoT?|C?KBk-<SQ>j?`d7G`_Td2T^td~L}@am$D0A?}9#=4T7kkEE)iNrhOX_L;U_^Oun2ldb)8gpX{>NMcv`hFOCvtf#VJkNR$j^*fnKx+{(lK;{C&aY5pGpL!4=dZUFpTh6cWiG~_@>fq7o}&Wg^kOVFmNxpsR@<pol&_-_yzkhwP62re4#65E_GzjzJDx^wu0A7a?k*`;VHh6P$;DNey(es{`Qkq@0ucqIDF)lP!w=c!!&bv*I;0J7)a)TN#a%xuSfRPHs5ij?#cNwGE2IrK=V0Pr2}8_LQ4jr;%S}=n;@_)K_;Ir9?dXYvW4c|})+c=h;k?`Z0NZ5XhZ00xcN%D`u8kn+`CB_zi?H;o#`(^n7QDr0pj9C{Ch%-)0JfS;>~;E1Rw@cy-siPhD23gY5#R0n`w0ESES258+b(-*E7U4ftu@{SrS1^kYq^?MT6&ipKX}Dv+pPv6BH;Wd?Y3@LilLvnrnar3_yfDwfQj%5*jv#1Hg;=d-47xvyj}O><DGpYEE2f9WyESawIKm95%~mV{;T76@*qT@po#0ZRgLa+h#R9El$pafw?%WudV?%Z^12UX`I{?f2^RCB8{UB|(s}9RG1>Q7Kc-8F`{b0b2QI>5gN|4;cY;L<T*<+KR!=9|oG`nwUb@@Hgf?zL)yAEkZf9R-?zc>D_cWzq8}!M)3R)=Z_|xojarzr0X*YrJ)8dZs^iz0-2hR=hSJQ4W^*WYC6BAl}Tb$Hn@5NY&jNW3Td}CZ3sVf%)d58hyr`jT<!XWS2kn;|0TC^0XYZ3ooUnO*5YGy2zZYH?5`|e8N&3&9`-v4+5aa*qCRb>P+3ADZeB}5Ga;u1YAJ>)7xZq<00Ji$;p2-hMS1d=wPK7r+7TF?GPdbmV$rPw6XTJrcs{6pi->J+LgX1r3Er)zSYP0k=T9M;Dx>6QxS4tQv4gTb0C$5(8}X8U=+T9GR32Lj_$%plyb{9f9kN@mD;Nq=MN_{{mw5G(o4uXT<B+clu+Q;L0Fs2zYHHv;>VqfZhb3%f{%OLOgLw%zui;+TX@>StZ1Xzx@%+=YaA6N#=_ovpJn1UdMBaPI?*mnTH>y-7Y03O@ewgBU7Zw&?`#4wsKtClZNdQ68N@e^#85OX@Y=B<aybA#O6FRy$02c23(CIvMDSH~Ll~&r*{MCBsYyzviq2d-%<FPg$x-WP2qN_9E8y6~kXLq>#Dbp+&_;?%-*yDOjr7dhW~EPSI2v1$=fn4nbQ`tWD3PfpgieHX@<WJd;}7BMCe%K6C6Y3;5vuwVVO2AvQ_1fgFT#k}i3o-zF-zhR%&f{HqP$J`6KTvB9S(;lrKW(PXE68ZGS_imc^Ly!H9ipB?4z5l0s=^J0?q`eT%+`IJ8)^B`z{xr<Pqht<vE!@84v|FKG3*rn}c;kDBQ!nPM+2i$^)*Y#1F0wM#5$Ph!br<S7!;m8{w@Jux6E=AO?Sd}`jp&^4%<rpb7DINhD16aT-9QPFfD0|aRwV@hxbO`HF6_SF*(PV)DTilKAm9n`vHO~REB`D!w9ZZ(Zin3+<o{P=ED~31VUSN%EP17aGR`@rDh=TsoMLyj#&4ItOKw{J&1X(v}CC*9{`Q$YHC%1#3@;M@#)C}MK?G4`Mfjzg`u&(BgI;SORZdW*zW6+Sykfd_G;QvhRfTX9B6dpcK+d34)h&fkZ0w6-3OVox2u3*lgUo;fa$Mo3igxxTw;|o{D7mHnU%mTs@h)F0#yc9<jQB`9MbarLxoof$I=q@;5)V5TtgPKcK)FBK-cNphWhuqRj{R{ErX;Tb(NtJ3LuAxt>9Q_IJUOMUwM37Y6f140|Bv>ttpq-{>qIXG_2Hh#6W-UZ-yX_$9C<naZ<<#mH5X0goROTf5I{=7#Q%m($*f?@(%sU<F+D~N*d<)4qTADOO3QU6<x6k`AL8ee36f(9t!!pNZW`oOWgEL6%yGIb?;I_;O9W=2CO*zcvlNR-qa~nxJh+O;tmNzWyK|Il9?UOG{r@`(Ib8uoE=&n#2o#c{HcUkj1E>~L$Tr|`~2@ff48g7C99okeaEgmGwQ*%4X1WW{iN+3(4zqK~7Iy?G4j|mDvn*u17KGSYpG5{5f)3G1TLpLQ+>#QJZ{^oL<>r<<g+u9L_#B#>0OHv_c_C^6d6_Lv*On8hI6HYc!E_RX<nI)Aj77a~E&4GTy<Ops}(o*ud*V}P0%;F^tIZ`B0k%p|X`*X~n6I8g6URT_h7rHGdjJ8<~5R$>st;C3V*=MafsHxN&O(abYum?NhAy=aZIrrXv)$GuKsI;d+@f9fGZfZPvK+Ofkq(e>LUb45(cMXJmPE&yg$VqwQDG*X(<8-ZoD$8V=S|*4+Q8#=ULX#mfbd{^Vx67C{59wT@p^?qKV%}`X>7D`qN=LrKXkWu_1w{68JF|dnw8B>vom)WwQS!joJ8IyRFsta1LRKl>>`o}Fsyu<c_$axO)G`K57)6W3&u9R8m~Hl_R_e#iA-G9yJ<|nY<}0%<++VHx;@sZn^u*gW3_NML;%%T)JKVg8z1PkXYO5o0dEHzcy(d?xM~V<N2iP<#S=qTB&_DZeM5n1+L;>U>xY4yCNQe^26D)oP2)=;MRo*3k9Zia*9u$!V9)xNpTc`l*$%^8ldjx2!Li4i)aoIsN0I&dbhWJ#921fT<Xi-dm1WhbjwgP6-wvf8KBj_2`Wcm&}u<%p>Cd1E51I9Hh1l-rhC#XJwPUM&8sf{!GrKXJYbOry-B<0~1rToTZ{MW&D76ZU3Y#Sd`eEai+iCen-JBk&7)M-45w4F;tr#(5JaVV|mz`sa^VwUz6+V`Kq+`^DS5$crIn7DsQx-_W`aN>z3f3ld|`BRCtjUYV5=Aw44B#I#d5yLKoVmnONupl}$qwV=OY*}_TLy%u!6IwY!2n!i}dPLY03E{oq-UouP1U6@bv|h*d?(N~5451F-sgJhE8ag{Q4L9R!c?gE4e(Tddj1AZKRx)ht%lb71+V+JS%{go3?ZB$A2~t_qW0*S^oX0I7&rz_fmJ~M?VYLxc?VfDmwp}G7#_N_uyp7A~c(debEv3~5TEje3>%LED1Dmf4h9O?0!Dm}t28G_2HxdVpku1ula>gh$eNup;j<>Cxsi5K^rz|I99|H`dvv|{nn3+#Ge{^AL!>dd)ufEYT)RE$1be7&A-=l+3yG!sYZ+z5bVP52Yg%+QFAwQ_CQA<Pn1AKPf6v${1hDkExRA*k6vT^0nx(3WNTgnNugaAxF<VcXsN*f@_+eQ5<YxuUa6#lK8cGmh36!L+-qieK@=HDCQun<>yx&n2p(>kazcF9Sqd!Pa440_<2`@(9>pJ6QAJCIXIu+{t%m`=;mjwFN@pe|>}zSl#6+Adgw?eGno#C>^U&tD+<+ay04g|wJy;qwg$?Y}iw4j!r2=IZFnAq0CViqZ>;pe;ziooN8WO$vxgbGrL`f#Jyd@!f>cImeXJyj_wPm?qOjGqU}mOXKKRWY5eH>HEl?`QoBoCqi@6t+71go!d98k0|;WDxMJTl21g_2GR9w@~c31m4!*bX{4A2WtOS%lN4(f5VL}_0G<oC0qvA&4|cJompgm`v4|6uxh9_c+Cw$~JvY{IVzwR$Ap(?o)x1$k<Y>(Tp{OiS1=LZrg8uu)Aa#}Z!D8z~7+(v*{BFj(SFP~hc0Hy<?y}9F(M+Y2*L<+z&6R^2J*8MXqF3P1t6?>6Zl<}+8Z<HRxVVL2=$i4PIh*UZzQ{o<p5RV)z767J`uI2azJqZEa%w>=-(rRR<oQLZcx{&pEH%;A&4M0>GRL>X?Ka#(Q4v4+*2Fi~fy3>`rkfjQX-{Fmh`hu&kjoga7untWvsQDj=wEY)v3Jjls~?<Ebu2TA|BnPW`NMBQ_#bpl2ZePa3c|=5tU2!T5Ici&0-9hGu%Kd0_{lUdeVkz5tgEnK;E~r8@El4UppyF3EQk-2E)(37x=9uk)r)(x)2}JJ@$<5t+u;>bDQed5ahEHuq0GmSP}bdNrliI+<!xDTI_v-n@Z16bMoQ@8#KD0lj;}2Ic(B#N9Ltw}*w_ZNx6xFcfMBQR?8?jvev8o=QT3M#?Ry7bX(qnb6#+d1(RQr}?uEq@`7}^nKuLI(%(o9%l;0r0zXh5=)A-+q$bW?ETVm1?Q-b8;&qrCcB;+v6_ENMIkfIFgOXB{sNrpVvcn#jlX<In1N^IE{4V}G39taK$k{K=YiHpQ*bE9ewM3NLB%;zh=OX;Cv;<pXUe@nL<SYbwi0Ods(1`*8gp2kJWa>zE#gL-2~rlOZapBXVEQW8kSuVW994QSb{;#i(tBz5AwigAHq;3_k0e3C*`#*XUikSkcK3Xpc-mS>m8M|qyx9?pT&S-3a)V$<0B-dVY^n7*Mk7^E?BQX1-2acX8NunqV>zX+U5?1bHATMprKCaX>E>I+Jj3{qL=dX;>iVDrmj>CH$;DO(3Gfe{w*Y>uHZj^P$VqJ-^o&YnKVa%!5=SU6)LVtmTr0a1PTBNPj5ensNBfYM(z{9W7pLfx#|xR}~JUQ#d{@N1W=X!rEReiRpS2Mvo;3qDV&Fc=Hp+lyc}Aa93Z9J)vRE-K^=zB?i9qD?(=bUi2W4H<z~r0VqkOW9CvolDVby1=Mj;vJ0xD$jxW6B3`<5;bAy^t&%MK_+XEYy^pCv8NSeCj}`HG$-L_OA0Go70cQ_Xq^KrDVH+NFW%aGHp#NWy3ES(4<A5d5Q`FJ0KM-@`#{0h_}7Kz%yB%K@i_r}paOdJ*eE(6i#Qzsn38glz!(6)CPah(-E6QQg41BJJ}&xadjU(FUQyk9_qzH8GRc%uN|9R1?B^9I5(Iz&z<vUE0)hgooJE*XJHo$>Wkk9Dr$ii4EStytLF&t!-kKdxgV{srm|s<LtwB>eGxVmL_0rh9o{b+#R#F8-HNJ>y?D<3cV;8ZqoEKKL35C*o_VKNw+gqGHRm(b4;*lYPYL5(Mj-^LN=G3J2so5eOsWMrIu%_ly<|1sTZ$L%S9&jL%9BtIeo-@@Rd~^E|*YuXJF-3tp1%MvuY)8i;zv&uV_O93CHD(VF&*V_o?u!bz&FrzJ%p6qUbRbT`q6t|mq;c}nE>i&iCg`_<6ZCGAZu-GJ*11eqK^S`{)n8VI(Vmun+~GPaP%gS8eY%5zl{Km$tw1((Uf@JEbf^pHanV$8-ezOdm~}F5xcO)H(w%v+gF|hW`q=U>Lq-g{{N}=qV<Djed9?~gY2}%!ZV}C_fIOuzLM|=~LtQRH8q{!UFfI-R7Z(R31Tijn0eQCii)Wg|QTi@rU8Y;==-$%Fb939aY(VpIgK1zjpcsu?JBq<?PBWiFl=n=#{AG~aJ<uLt{z~cQo)<4aY^JY61GV2=1J!)XMs-y%4yJifYAJ19z8rX?)MJLnz>Eynj0}E7cNps1!T7Myx_22XFS`hdZVewdot(|>ny4Zq+)I_q*(gWIv%Qs?;+{#hE{g?Lb>Oi;*a2DQfgMqH_m(X-JBhoZfs=NbI8Hjb0Vg^tjvHR+>ywk%DkRw~Ff3TLU9*~r{TXVYkt!CDKT{uTtLvlMAjsKU-%bD2kUHtzRUDdzd9XlmICz^EqZP~wT3A?EH8d1%s)rNNstbP4Cwa9ORO46aIkO7>TVWr5N@GlI?G+@-l@(iVCGY<aH)d+%3@zEJRaUJ`(#Pd-o2@N!6pCg_(Su%oGqU=KItvYAvoXBS9pjeU_~G(@cs%_?5kJdqMvo>RNuRoQCS#~0tbChNeiNTn#-D5ZL=HJkH6PAs=G3I{8faYO=-t^%`K6CBKkLm<F27~&ZPVq~{H%m~S(|%(lqE=Yt?$B+CLi;DB*)k1-8=qkulZZqlUuIK=Xn_xgaef6ly!ad!8TtJB9%tjD}JSId&rQ?xb<^wu2skE*I__Icq8&&Z+G*kVbku(@hj_QJ9TUurcRs<PgGt^w$^|t(=r1Lkb@&`)0v<LZ8x{`xOI~6)1FHmOLge{=a!nTPU*(%qHj&NyBQ^8zl;DOijWAQnrWj=1EDe#c7jSEg*u>cBCK;92qrN>0f~%h33wzZ!ab8V)hS&+r>QLE^e$0cdf0Q5o0R@QQUs6oB`H}m(}^>ws~hP@knZDjC54pN`FX|+H|doj$wdxwnfD%h^9_!ZPp(TlTaaXRX6cwh%JkzQCD^UX&n(^e^EigAY?0Yo*B%)zKAWv%>G7Cr#CiCgC_+Re!XqXkltb4YPQ)V)J5)o}I5H-a4h;_(8yv`iaV8uJFdjJ02P9FSo{^>w1nN^xh<s?0SH$B2IT~^}91tq2qN%J1K6EThqt=B21*O!%0EdU?<ur0AHb~rwP(p#uiq4%zUe&<d;4mqJ0m+6#FnA;AAUYtC#NKskdsmxFFSVI*YtXZI^P4K2Gnf0hQ^sZ8)ql1Q31FNNbm=epZ<afLjd+mmQk$Z2Wz0I#EE8RNhMi16x9fMHLqkI)u{rlHobOnqLD`$uaMw#7xs=ivcO}m3b6YoCH~q3EGaahdUsUJMqIJ1mdD&yA_%Yk>e4Mxv2Ll2V7LcaeF_XaT>tbcgvlaA8CLgX15@p;H&+_V!V`dF!?6_`z_GfCBL0s6qXFylx5Y(fxNV82yM0ulpy+;y7A?)G_y33R{NMGHlTUBk3Fvff{{gh-fY_E$8!+pB7+89(vGj*UciQD8wDQx7W(>o%JK)dWVaD&y8u`>No6J%E9{nq&i!C0REG8AB_CX<UrvN2KWqR;;jsgLdR;D}_J-PR~Dvzccz+on-uNOU<3A+W8Js>}Y&-nUD~(ylYknS}w5Ly$+V{WP^s_j-4y)zs$Z?k6E;PX1MWC=|${-|1Vgqv!-hEj^OEX?oNC@<Q%$b#F^qiMw^5e^7JipYqVJyVJ&$Q)<P1?`(i5t{(@zkHy7CMJ5+6T)3b#a6py{r9y&)3JFUSLO$r8D)@a&NSdapuqq@(utGw|0SP$h3?u^<Xjv?dvOHWYssU->U@=)N(85Dwi(^p}iv^3LJ{T|n12mz4KHIgr%cks`&V(c(@mREdxG+g1k^(+Cr{>4gpQkc@d_5fs4ym5`@VPe?RyGcnYbrP)l1U_y(E6m@1)@tQ*VfKo?{H3sD%(wd-0!1NuJoAlU-oL1N%UjQ1l3k$P32jo@+{ZYCW3G~hv2(3iY~osszgD}%$d>@XRlSlSx->Mc*BwK;K(?RGMm&kU8+m$p3knn597B)@yA_tr;i|?An5y*mH+8|+N5q9Gt!g!4Nrqacn}f0)#CQ<JB(&0QCy-$hU%s27lgy2Y6Hh2W160_-GI~ees@zKWvty#E(H+_3TP%1$ALg8bP%9bgNNgwa;V@16G$8g7tMnP5J)DdzzN`kgM!L96{W!AvEiXAj-xyr28d7@2SOrp;dor&#ze8oM@B=_A%G$x0%~oYi2@KHKmdyg3F&|Ul&$hJJ@lRHFOnom#Ls(vw6QK!b$%rGPaT|sV1qDwY|K_w)iv4qzSmsx$3g0pvuQim-(Gi?Y#(M#XS~uW?Y$f6qmDBhqcfFNC5rBIX+L9TmNKQ+*>tKaWY_HE*3>C#ZM&UyTds^6SHs_%Y8u%%VG=wMr7|1by=*Zc28VrIm;itR7&cWu(oGqaB^xpu91D&EW%FLRjJsR&cN+`vuTCTr#79AX?=dIk<m%}*ZBf0ua<Ya=vKjj`XZW7=w>JOFvG6Q$<ZLlhI5@~g(HmZ^88XX7g9b!|6f7f53W(-TnIso=OOmvY^sKg2Wtibk-Q<!sD8o~eV2vRCEoWyoySA=jrr(h3Pp)yJ%SuW4G^)o}m9=A=x?HPwU@)Ae(L_Zp!<G*<hg*`Ggw<ak=}Azukx$V^&=d2~t5qyrErHc^(<&O(wHnP#plJy>NL(f+HcnPxtH4aaN!4I5swuORN^!e@M9yU(exiw0ahAHA=xNBx?%CO$dF$ik^nBc^d-v?FwdZo2D>2H#Y6l514Q|FI=P~}kW~_~4k%?(87#0l^@<dRyj=dErsKm;g^QP{As`<~JbFMXAx_dii+IT(Z%yk#!_nSGlRBu<3P73PSyR&BRv0Tju6f!ubktVgZh{|=r(5E<MdY4T(nU^cBE?1nZ?cA}ING;JhrOiF`s;ZB@t4>wFtKRaTYC0bsohYpIm8^Wm5%dBRQ2-PW4^HIafIuJ;^(52y0mjF0$<l;Lry~tBq6&<@bRg-9a5rxKz=B1inCO|Rf%v;mkB=|JN>}(X%7w<j1zQ!^ijX|NIcS7`ZT+1k3zt}qFy4;0|NDIL`~5sQY(Vc%DF#RxPzoX;&}+CE2tu+3m&m8s#nOswFV5d}8dk9tLkFF=@j^!%YGR$)j}3L>p_2#Ns~vvmDutshnl+585!^cU+Ix&=fpFY|67dWhO19DHRHgD;^9U+_0WhI;c#lq(5*JXMZy}hL-4(V%IqU0E&&1%eQ-I{Kf3a_Y6CIQC1KaO-`B}04X$@@Y1(?73#=|?B48r}mGu$VDvOf7gMEqWnx7vXFA^y+<JZ%Qkb>#tTwyj0O+XN0fMjQVz?ko?tQf>?@i@hmX52RsKLe`1V6a?<X+ROl$KF(Tyu=pVEFo;VGCFEqSEYs9!t7}F5VN~hi#L(gfaR^&h1)#Wpi!F}@OF+bYCCPCX9d)TqZih`^kSlZu`RjQpS^;{mn9^X}Y>=uStqEF&1$T8c9tm+D30oxlt+%r|N|mU2QkzntT}kvK%fgGg+3+9F?e99|Y|_f%amr=;)rl2<7HO7Ac2`cocVPu%Xn)OekE<l~rptJ!*Z<=JBr?(&q6Uph)UCGgczgqeybJUuUD5d0l=6a8J>0FoifM5pLno`~HaBPs*8Engp0;6>BrZ_c8BP4o`>)GER92?eTmvTpE%c@^BzUn|<s$KLBqgGCOFE@u*una55v4F9fjS-(y0Yw++zW8<0(;Ehu~tj!kC#Idc?z`+_=)_9{uX_9OG@8uUTH<MCK9+Wyq2GZgn~pK5m2LaJ8<^#vVyyk;yk7IDn-Fa1@6GASSnUhAbP=!>20X`W--MVBf%+fDkcdsP}>-I`&!KNFfS%qVF|38-cAU^F6`!R{+bAYz4@ovHh!09`@uV9m~C_6OTvnn!-Ud~C!flN2-#$oEMs=Zy=wJq^6|P=hcaBj{<$bwITn$*J3z^XJqxjyix2^YQ3t8a6y8{yqv1z?&;NjI2EPW^3eF9=>d0CEcoe@hZeBPKl6$hYfDsk!bo&JL6$$Rg-nL#NA>kH?^=BAK)tX#HkuU4^&f8i(49Dujb1|=!;ACG~#C<dZ1F`>{%-52e{{ER(>bmjHNAU)0I|s?XFZ#29AET-)AY)e{=fGOgfpY(~7HGBDOjunp)a5r6d#ZZAFDb|C>xY{h#2G)Ao1Dd`o6kt@<&#;|q(TlGw<lDE>L!!VA)@9!R-f0aAZNvZBI{y?3`Cl8MXt43X?FrdM1Fu=jWa<e5<xU+%Ut%%-xj~98dTK1a}Hd7#BJL9JUNomENDtmb}2YC*LV?o5bi4nFe;gd;zWXGATsJ67@K3Pn)3#-Gx7*wvnlQlhGoi0+QxB2tnz<ueBUi*Ogrj&JQ<++$6>J9^*xw^SuI!`(I};nrr@gT^3}|zT*S<{u$`;t?Oo6Hz7DI`H(#!%^6`|J$#ko?aP@apzxVzDauiUeAqHgjU`M?EF8RdaBYG!!WP;?IOCE&cYFFwq_R^H9#blzJVyv@me&{R7By38km<A!FBimtsoB^cY$8rzPB+snpuou&jNvVy!7%Um8HzUu%yAELx6{eHBEeZ67)W*$;x3PV@PQXK0T~XuC2|ZSu2p!IMzA-x>`WALZ7ZkMzs^X?!xC-jyKG)MG!=>v+p8hCDGCG8`QVf&K1RgV_#89jJo)sZTP$(&q_qJmk83W`L^s1us`)_w0xR}Yt4;0UB=u<~kytLClLBBU=v%6uhc;He1-U>T)xJ@r{3Cic9P6*u#E&D2}<lduUsJcZmThUZF*;WvAT28Sb(B44K;k_^@mp7~NX=Glxys3nZ3uxag({g5_8jNh}7z8J+P@;65RT%`@wfyHn25CEE5OmCHkg_OJniYefU#8VwhX%oE+OvlwS-V-*qYN(m3@b}|r_lDev`$Y8RugwA_4IZ9X1$-8jBY}**>xl^N<kWMG;bNtMya#g`94C9*ZftoYm~9oHA?hv(J?!gn}{F~xBCMdIT2Xm7dX4hde12FiQ+TLCVM1kILbwK8aSHXzZJ<KOoE_mjU_?b)-rpPk;%T$S(R?TU5)#tjOUT4GIw=(thG2WnCTgP=M)c(O$Au(d5=A91?xRad=#ZaVcA+e&mh6)%Jts`v8~}Lq(RX1O!*0n_lCp<5LgG1Hc@RvRS0S{seOV6kqK&w*wRDGi~e;|cP=HiS6WN&^WqpXGInGxws!6okMYekMcUzTeWv1BZjJuW3&)XhgqpBZ7Zy{{D;h%t3!uV+l*2^5PFJmzR}IS4I<gyDpoDUcCP{HNsV(}!OqxNY0m~0TD-l<O@Q`{psgtef=}0UMMo1y)y#;|zn$V4?@hll!)ZX){T0r0KT}KV!EBL%<z_|ygNQhtNo&nWHB@zu+Rgsy8v0AX=(mpHU)MjkT#l8Xwo&h;7<$mjxg9UI~S;Jt$hcUSpJ*!Dw-sY#tXD-DfU$L;0nGFgr-&Y`Ao~#+^V47s?n7lbs7)*}}{3s>oz5+V!;uk=!Cpm?MDBe5{ih(T*O_eIvhW=Nk$|=u|KZ2yt>JJd}e*~%ai}jV-uv7#>qpqxEV27^4HdI!I7_-hn)`I0Lc{5A=9~>@BEz}o=_zreVQSs~{_SCzRC-eY~c(fq-4<f%ey#&1@&rXma&>f&j5YU^7lnCQeYzibtb+2i4199i5<?MOTCmoi~B7(u|vACqhtn5g5;+li;lBZ$ngpVt%bpVtze^xG`e`v*%w8wmYPGL-L;XtJp?;(JG7|UEt<}?&AVe<bNJ)5t+n2g!&jI0yB5KrTqZDeC^Ri(-S-g9L{0cT78sKhzv3!Dz^c4->U*Hkm(w`Zz57i!N(t%fV9B<MFmsGL&Qnz)~JZb#0w{GlZ{v2L({lT@5T5U+GfPW?1mse{^R2gas|#C)YjA8_4N44)M~%qUF}*$iP2?QQxIJlovmZ5eE(8E8!l`}!kvrM2Mh8Qf$T7GPcSpQDYY@i`v^$`ug%9|$lm@P&8gJ)#i`HlhajFb{g}o}yLo_Z$vyioUw74Ep!?*UHh_{W|l!C{=^w-ns`Hphsf`DAMyZfw}Y4{Ww%%7T3u}6qpc~_dfpB*3JtJZPVs{ejJe!mR>UAyh<6=ZU^1l{cGTt5Fz7UiSy7hFM>Ajfhh7^AMV29rV^S=<naMThenhe+5_T+X96(Sps~^k9IyohUtm$O@ixEz&P$vZ#3q`<8`Vz$DrAc)t2`jcE;2bwKje}MbCx&d%VhH9x8s&R17+eQ9=1@=*&P5IQ_G<fNg;?#VPS;?7~@Lp9eXVA!T=YE|7r(0k)20yVPs(~)@rNYe9D*k`Uo`9Rt0@&S<9;{R&;2aJD-b;2(F7rT=LC>a{+*Rk5z*J#Enwm#^-HgpcpR0!i=wH8zlo3xD<CeY3h}Vmi<}6W>H9D5;gh)E}5DC26V5ahyCYpu@6I|*ZEClHgmW;#ic-MH|Y`)cYH*<aBATl86h6e#`<ZpkmWWNZd!K1%6p}^pO8W`clvl`Ysf1qYTd*jn*1=Q&OhdEJa+ckZr{V!UJq2`%K?DO0%HzSqWhnHGzsD6bj??_B?Gg0UB-egS}XZ2P}QeDgKoHa%J^r;dHv9tmS~_?t-nhpus;of`n*q9{BIX1;nH{TNWkL+J%wXb{zK0(vaJv-M$W%V^^@aO%{8(>cas2~fzuZ<j2Ly@zb@*pt=Ikje#|=qEh=h?pK}-*ZT+Cmxar)^K<8mlVGIAt;lQyg{bZ1cKanPlFAg5q#G|2?yak_wS8HY@8vu40RP~cf4-_1Kjm}pRE*xD;_GYjlFxUS81JpO?5bQc&Pjo%epFN%_=8yKuKLZiD8hBjpRANeuS~S@;jYza(R^&)Je3Zq=s5}I43^2@e^3J#g5&@zYs@lVU&<_a%{US<iFl2A2lwSLvO_I$c(06>j1^QmJrb&X&rzJTPM9?mfp!CtQeEXUFO_%%v1~NK}_@6y(ZVHw9tZ+mChuh#ZDG%NE8!)}i{U9ihF_@|h1C&U1Y8>|+zRM|slrdiBO^{eT@KL7z3dW9IahJz;%x=Xk#_iK>-+wk9Y+SQrqi2s7fB_JKR)lsZ1zeoFydn*8e?;Zb2Yg<Bzs_nT(7+MteDIvxjOjyZkrTPWiqU6r5w00YV`&Kt^!dmL{*?jHL444i_yeu{T{q-^<cY!6v<Ct)N*&5@*;?1(5b>|PZqG+VNZ%}HeE9$AP!-<6^$~0)%=#_<3)xcsrT}~<|NU=xKzea5v>eLmLKyb3XZmOV&-RB0sKHn^(ep1GU@3jqOj{sMP?FMeC<GLUe|-+FXt)7vroH_81>Ix$8b;?CEm7{EjofATWh7C3TY*P$xywOL>2-E2l>V)7Hb(aVQ-b5(b-s^~O$ad+WVtIk7NB9f`$nx5v$K8dxEG#XM{W-uKz~DfH;MaoNDK6Zjwkq#n)0E-#9`qE6;Iqg$ckV?)Sb0O{_kWEQtCdYGdrabL>Szs^Li}yWmF1#WME$%AunR(tIEN?p12{O?FPz5BR)CT{wmNk=dfZ4Q5*{BOf4<BhrmCW*lcv(L|I_3PT11FK;TY=$b*^~K2Z94l))Nj=XWP>t#|XD<xDS~=A6S1+mP2CoOqfcRORGtwc+Y;{YbQ2ardszX<ZBiMO7jG>0LW|k~TQdX5f)vuJ6?TQ;%*u5P<WTr&A~NmQ27M3x36ZcC2cefCx2f5d*UELaldf8h-*N{5Ur5H_LlOZ%Twik<Dod-f=GDd9jpynGs<jB9wtZ(S7VeI+4gaZedMbG1-`L>n{Dj3JNnhIvrE)q3J~+Dp&U66!=7Ak7$rbiAKpI_X#aHk(lBj;~dtfoW%B#!Ki73z8Z4q8eEkV$6(?+5NbcLTfcH1vv-7l$Q8Tmq#QPtDAJA_MB+Mk+#ghXW9U0Pk4om$JR?^!1`&{Wbj!ukoT*OK;)%dZwiFX*a{S|m=dwJ*SZeqRzsL7`?{gHMtm@0#@7QM8UFN+|98Pf14{v3_cxgy!S#$5<Y%(5G(bGyz!B@<9<FpZRhX>N}nyYp9`ktuogqp#!<bPpe+rVPzadf?BF_)r_3L?>0WW}foB{*xL#M+!UwiXOAK0dSVO?o2eD@VYuy8p2bI1OQHIPOZhxO1as(d=G$48E6~rU`9ucI4h-Vy@W}VE)#Q?-%Su62NSALeV~wv=RRbxHSoN|E!goQTYdR?E7h+(`mY+n4O~DWF)iVvAQX6MJW-+?h<<nY<K7Ttpmf;Z#!oKLZrJe@{E(QaZS8TB{rJbeCwV*!1+Y#xFsgW^I<0gl-~Bb@l1QuK?b4+O-wgz_?T!w$@99A`;bR;nyI%FkvonC!_s*Rcp|90Hm)iq)n*fWL6yC&uqLG4C?}0_;DMPTG*odb!bTP=j^`Gmez;Mi9GlliWx699r~6y%W;zlay!sX)0C%2G=o+9V4f69!u2KDT-zw)y-+Mg-Yr{qL;n<l6uz0#G`^1^6*l?LP!78lki_6Qe9Q(G%L1ZY!r&iOYaQOJ9&=*Snq194Q<;3>6a1vU>Z42pI@6#Xz1cLppXyM#&ua{_&L$hI~|M;(_E--H<zG2_Tn8?b0ucC;SXzVoMis$Qcd&ah>RbPp+AEj?9(Eo@wOkXqwu+_0%rb^w@`$$`TFH|9wi}+`~-7}x2%iLJ>kK5k$%l&L<NNp6gMM~;o;ZxZ0hK})Dd}B94L^tQqodsV2g5e6Wkn}R}b@)Syl_jED4!HSyN+>0bG3nGc$N`CISTUzC!GThVOCsJ&3XkNPutIkTv&A0_rc43CAN)7K-tqhKAu>jlqLABOO<;k>sKx*vzX4w{Dz1$4x7hrio6VA?5(Tz}2`^HgY3<yzj7#gl0*ftCyV!QIo%BOQ))T$##fPeC8<ID5P8V2@i#`jF`fibgzlwj^-6$7M@2u*Df0!Xm1OvecNf``qnl~17^7uG>$y_BhiA0DVM}nRd=kd~sWRF1r24v<S?K888)yd65y5UW2J7x83k6+wCBKY`3mQbGqng3x2Fn|k#wDJ2SjojXpVvzG)!wBFq1W``I3m^U|Nl5J*rI0`(h<Y}hgdGP@aoW<Rmm3_3xPLpnng}E;N)apM{K4M_=ePJ;O^U^vY(DB%J^!B7tQOwi$NXlBFwU+vl4nU!LEv{37?pt(4nf-@72jI?(|*&;Ym;Bi^-mD3qNQk|1a5hzvwTksSVXDB|2)A0#`!Oww@?BRK%5O5TOi)R#DG4UXLS~szC4D%I`RrmN;~ucG4K57;r2{ZF+3zkvc?IOx?Wx(p$-Rcn|X%UJUu`_egt*HfcTwi8Q-&BD;-W|x5LQ%8lFdE2`Wl0=)W)++Kzgu7c1`jcHs5&(z}*kIGtV}2g06Sf+m#v-wRB)>2%HhV7YHe3E@Y-_DsXQ7MGW@-g+EBQ6yFS5-_acw<0bVNnWZim*iGuK**#aE0N}Fd^CePTsw=flOI*S#y0U5MP6!qu@-#@vl_IzUcNQ}%B<kU$nnu+h0=S0%OmlOmL9Pf?mH4PAzp?wfG5TBycXv2^eZmpBh8M|5n?Quv@2M2P*MokE_j(;#0p7^=Q)`ly{B_e(Y9H-!@9-g?55@iRzpbi3p{k~_UB0+)(h0LW7sS-VUp4(=Kf<|DnL$9G3d6r#F!;r1#*HnrG~DA!Onu{PyMQ^8V@I#PcN+&mVo{6K?&gG-bSzNKv?`Nz}0;Um>7!~)6#MY;86HF+cG-1D<|qx6*7KOE3w?e^i4e1B39<&Sm>Fopq0M5279cNNE0HZkC8_#QrUm4eX1qDo}#mTlLrh?wvFdv5W?<O?**}LV?6h*sTz}a^T7)lLD6DJ@|3KQ@c`wOltd#yG|_I-<%+F)bw~=xHQvKfT3&Dz&A8R8|0wu8d(STm7hH5JU$rX4izvAb*CtHoL;UTbTNrslU3s3%omhP2Hjb)W-2H(;G3qCq_}$VKVw}&^m79zbtG~jvwj*4FJCW5e%N_oxoRf0q$do>m?<$cntw2B`Xs1kFm8#>NR%p4b@{vUw^Jzz}YF}-bk$1%zC{{daAJ;ZVPdyu4eEz1jyk~A6`6W_SYj1m%2LA@a0DxnkBnC_OQ6Pn1mhL_$VLFC#r;~|J@&|Jt??#rtBPnT1DW7Kc*(jprWA0AL#!V%Z?yeJAU!Z>%{E+Al1r9X?C7wnF&YHEvtM~6TfkX~)O4^2v;#B1S9H~NWRY~PI)KEI_1!eTfdEv$L9=Om8BM;oMcq|Y!W2%fHJDoPQIy1K=(g)(r2k4~f8FEx`Bv842)W<5>AGrPZwMolgbrBEcHj$^&hWpRLFVLRs)kFdXq`dMM5)4z7v}6d)7!rm|KDkrm4o+;Et6OUHyh^}aYaN0I<_$t^^XDQ3{qt;XWem1_;}()&d$2tqU4iFA5WH6rmad0NpXFnwK9`>2qjM4dKkN*DsX<ymIW#`D)2P30a+3iF5K~-ZS^nZ8#<hm=cjHQx>z_)WWFKPznEO2A`p_t)0=d3FC;(qgPSA>8-6z;MaIv2m7u}OF(j4<s@Zy6xlGv~LLyrr#1<rp;g-q?1a!5={K$Bqz;gAz)-nNNwBtnk{RJ5FQ#)NsB9U0MejaEBy0ry?X4$KHasG>y&EeMbX3MOvE*@#%dYb2pmG{XJ2#Se@Y1qNe*7tOW*h>S1~b|0uZxG(PeGT7ow))z{Out;(2dbk%sYN6yk!S(ch8ea>%IEm6vL<P!A@S&ILjKfa+R)0yJ^-Py$gzy*K_u#(8&m~@vGFmh(%Z)%@QNv_#n*;erkh(}H(B^%I7zVCnOjBjE$VZsk05Dt`h9D_4G81P;nYY>uO)P<|o5ARBq*?`ja!HX~JUn93!6xU|Ls~0U@ny4N#})5B^3|m`4QTdA(<`jS#Vm|xqQA<aFo)A)mDK`)W0Ox5w@H7JSsevAY>Ipp@_$Ls;ZCIE-CR*9ChSPDUU6Fb>2^?O2l@}G*={rGChnAXfD@^_fYBXXQW4Yo0cHI=)uwBdibeGbNk%tCc(|UKXT-J5B9iJDTWp7*;;?W1|Mi`k+%8PK<3o?kC|exxuee&|_G466>1bE1%y@@WZXc)XGmoX5(KC^V^+z1Cp2&3~Aw%es9>FP?rJQJx)LO@GQ#LDV3K)Uq^5D84tPY!iKiQfeU)Pi&%+<Qp+EK`=Db<Op3`&fO#c%Hp$bazo<~bEO5tB)=Ydb49G<p*gXEW#EhSJ@zjtSXZ?MCT^->{vih)o?EhoHp3;S?1jEfwhh2;Rm8yKrJKVu8S((J?#({zS0BK!-B*iL5JNap4h_q^Y1K>8gi;&ArT)cNbVB%>}o>V!5KGCF|<yP*e{CmxJ>hmYq1FEmy$2UpFUdvJp&Z+nkE*Il$A4sZyP(>flq`lZ1iQAaIjECG5KHJ#<l@I`r@Tnq&E8fuR8l@ad4&`c}7_b>+K_ro(qdIB@rZ2&NI7WT&<SV05HFF@4#zEOo~RWP|Z1G?T#m7Ri9{sWj8ttU$sPb*59n@}ubl^jI&m1_73=&Sxz*^Q^O>&7F)dfsXL_xUcbNq`H3R0{m)Ne{yBp>IBjoM~H!}PJ9xz69MY?64DOa>`63b(9!@dRhF)0*Nv&!jEh^k0lwzBS6AsTYjz_+PA$|dgnOQCyzYQSD3@g(jOfqhP)}cjmU2jSpC2RC78Zq-5C=o?Orue!cZ{U}D>bw9<B!@3vDyy~nyp5_C}!a>o!=1MQ3==eaP|d{W#DB*y~9W(1TVXKzw)A~l(eEq)7MC)RbF&UsV`VZg&7?&lMiJ=190qQl7$)jFM_BmZIZu(dy7ZY{QxE8&aX@w-S$-EWi4>@+!~qf0K`2g7igxMdO`w44hr!L$s&v^ut=`pt*3nYHKM|%As*`j-W?{T!rh|0UIRkWP!38sw%n-lh~82VkYQ48g{*{e^J0&Z;vU8_0@D~a3#2a{$l}ZAQlJ7@z_DM{_6$8w2S|JoHfLb1FM&$}JSm0q2xJ=nsM;;Si1t(W40fyQ>D=(Rcn@)8J;GC<;nq}>T)t-GgJBDjYQ0=D51-@7H4m$J<(g;z@FhlLB{d~QhM?`A2StVa>#ezbCcz9{X9my9+nKV^29I)Ds|svQ%|uuhbM<pDL|8_UxxY*Ug$fPCoI<0a=F?KRYoluk|3SH$67)2PiiUCW4hao8$@DwUr2H8S!vQ`dpxVGjkX$zC7``5+kZ_QfVUq)X7HH&MC=V?Eq4O_biTDIXu0mHIxt{GIuP^TbR5y^e&VuD1c{-1_XOz)HUbTXv7+@=daxXNFi>0oL0_y5n9nsMhP*r2lXmb3SpL8MQ1PLBxdZnH`Ml=74xH68cCDPzjUXfwJf*L(ja%vW8<)lJ|Ja87%WgdutNkz@Q05sx!F-n$;vWBu#k=fEV=~%AzmHhxTiXo23%sC&FbI1FMsSH4^k*G!i58^_pVg%gu+JB{G6zxpXYlKgO6I$|Tvnd;=-q*=fhK2JscuukT9U!1o4HFseSqpJMQ1kpr)p#7c5WF%TAe3TsPf{Z#@>we*sj*4&$65CqXpE<hHBd%@goF4%fMnBQ<9526_0*YS&>h?gJLC<={Jq5ic^5K<-g>lC)YjZ;S~}=YWtY=ASEWb~@lT^_J#6%3tn#(qrH4!8kbhshPND!(7@^!RNJL)1O{II;&~+8`#y8!8RIS|?&D!@+z6L9Gbh^=1jKxSv1xa5jG*+4Cme)0;Bgd|{LzFJ`$bRu9gqV9rK(9yE8S%!de8U^6#~cP^j@n<6fufuAtUOp<dBO-IYeR#YXHR2Bl79lmjFlB2673+;fSnMM6?lMOTK;vk1x;?LL3=U{;TLUGSEPXW3hVk~RGFjBMovV&mUQ5#Arg*MPdS+^eyIz-aV|Y88CRMnA_?&ex*KCC@ysG2jC?aIGn2gcxk~S~(HU+~Jr)ICjFX8a$PotQ-B8TSA+2g?nX!h@jFngzpn)w4Bmp&w<Wu_*8PWIlbmR@Gru=z-aW_{eWrFJkCZEr4XHPclN~_`SYq&$n45Tg8I3Xfl$(pbg$Dx8AhR;ce94ff>adVMQZaG8W#6@gwafs~1*2y!tAyV{s1HPK_-za7punR<&Z%??=P<6uC*d~szxW7w<=?pI-|5bD>z|rX)JT-M-G}cZ^%;AW2ZpUy0wdw{_ID#l395GhelL7QsbxU&1lGMhtD3NM1B#vnpjh~VgC=c=BTON5#ASVYbu7#;?a?mC`p?=i48C>^+qD6~w45swy-aH9jU%<{SmUaKJYTjn%fgnl0ZPLrBrI9IYQy`inpBsPIVhZ7wCM{zt=^X4z`49n}C@6`;C7?;XaX?%Ia%Axv=H>VeixN@hXcrFDGO7rLEsIZnO&^jB^At|p1RW?SYwFGQcK&%I{k=JxqMKj=PYo|zP@9dm^qRQ?ZfdqedG$Ws)U_q|1>J~+Al;v^V36l@M&p~)hA%~cxA={s<Se*@&LX5Jh%V6;;w-7-{`RXU@*9$m@8TPxkPkC+@(cm?PAl7%Goo&M^CC=PKr!O1P6JzAt-6Lz!*_B-3I>cG67dZ!{lJFsQTBH2cb$EjNM+XIrP=|MVLL3QB-imDZ!@Z@uRlApkPx`GOI`tOEw#ickNO|Y!Ym0;;=8wNW;b6_u+a>!$AaFfRMQ|pDr&K+4@O7G)LLY#EFMR2Eloy^wQ6poRd$ibD#^vZvlZnw_qM89$vJz#CaA#p%cxMx6(-v~<tgJ~K~|d38O*e=0ops~w{X&~uS|cem3fyZ5H{ci&P^yt^{f*`-Eyk|CiH7Gm5~*0k1dyB@*cNkGDp{wiw6i&F!&0~@kc_HhBZs<o1zY1!>ze&<qo!s=;XQ5!a|86%0CYMm2;Xo*t3Bmd8ZMi3ZMM}4?&Yc1Ig4XbF$sua*Wa+1;Q%JK2pTkURYt`#nd_bTPL`)wY86hpmS@7zuVg?gNJpsINk~*Xh{TcPAw)G<w(K-YvRqNS!Azvu&Lb|zJs^b)wcIEC|7$C$wRcXaFfq0d2&b3V>NQhP1Oumlizbj+HdK~&luj+GPjxn)49)9a#IzV8X5y5tqUjednz(%fiAs_%;d#}_+m+k^*j$$L&;T8fj$C@?(niOE_Fg$u|P~s0&R#|;-8H~$cioQr|Y>HSgjOj#-F#+K}v7nN8cR6CP%z^5DWd=JQHFFnS-g6GyOAUbjdz9X`m+4iht7<2kL==M>w1+y{^Xmf`~%*T^HnL6CeT=d`Ey@>smRL4IOYZW8JOr!GJWHm*F%+*bRM+Yq|pTMajrNO1h}tdB)fjo2`s(mCCuu9~2WC8z4*7F&ntU%y_kw*wfB-C@j^woV|<I+C;AtbW$Xpy-Ex5H09>ZODON_k7%EHA)W16G!n1l!S%%7I!dIHWWtyd8$8meE_OXIW&n1yloGrQC4@n$Ia5(l##%Wg+51B*9@*pem9$R>ZNqQzEWYcK?I7}uL{+&Mfo9}=t;jfB!Dx|CU(@#Mc?^8<c)%*Q(|@k3Esb(6H7-PlQS7vL1AmM;{!r=%ljgHMV|r9sVeon#VAIRJojgffO!adjIp&N`HZ=<1Til!XR1`HA;d?{zx3Ls`<W$3v{7$WypJT#FRUnsksco)SBSknuMH9wI_P-<(8AjtuEsrP(;GEa)ug0F4!>B->_t5WVfGic5N1H-pJ9xG~_A=P9;RP;3oUayv(+~JrVuTO=oJc|U%*g(1zht>}ae1HX^raA%Gk-JKv(rrHv-Ng_p&X*pEYsD{F`$#qO?><gF1#wYj5<u1uTd>YtK9lV86~um*ep3AsqQGuzU&nxF|!;~Zrvl~2dfItS4@vP*umwN5N*p?eeGvS=1e^gB{wtO2u6vOZg|s%bcQfNzf?(Vo_Y$OmLP`17NBwCv_(we&Xn`$(s%P)Kj2MxX~w1qpPTMyTdizmMb;TpJ1(HBSoqb_xS4Ny#?MyScgXUG-|(LHb|^xfr(PL`YJL$tV<z$U9cMlBRnKEq@cf;+x%VBQQx)^OqiODAuL`1D*K~Oek%#8;^5iudv}h=JdWqVbbt7R94B+6C%Q~%1&;S6nM*PJS#ENANXo4H8=WIBak%WWeg)9tznVF=xeghBZXZ(PZz?+twV;tuYQmRNk+NifU#LzP-@8<EnTWlbv>RAgP7q+(-hh;U7M5Cksy423V9?W(uB>aNirK4s+4$}czuWZ@n^h-E^RN)21p>l>kO1M<B{-)J;-bI|#fN6`Xc+DaPouJTi?mHaSB6@-lRbFSDsS;sZC$z;X(KmmU&05miEnfP@c37YSLWt@$63PUM%2V_$cK)h}7qpUs|L+Fe3DwBL#v6@YIY7~*N5Zf*K>aV*>~}T33Ps=n6HWMtPyX0vBf~}z0miZ7e}nnY;M&|XbUPGlx2sbw+J5|0!>}6zO!9$eu;`Up<Qx290J_v~%CaL<{a-Ru?~2G-q^x|)Sr0h6WnTnEQ5^+q&+OMF^F8b1vyEV9W(Z*2&I)<<9uN1CDkBVXRqwY^f}d>$1Jf*_rszTye58b@jG^XxFvN4`CK1ufw^KyxQmN^r?tPp6wQZ8i>QqEKbctefFU{*PyiJYTfWfYN1{GRFUAZU6=Gmt-<mVTCZpXRR?{ytNy>^ZUfFP&vr64k1GYzn+pkQb615%(Jw>k^MR@W@jPE0^6G6LF1YZkXgy;BZ8FUjV?`)e6lX$Uctv|3T*0wRWPmXYoyVQm!O6);!-M#vo1VTQXtPi~THL`!?@1ZPEktXh-Hloesahs{m{`(gD_d5b1`PShWPV~hr_%LM)fsSqszAQ)!4avwugnt<!7%(j~Yw<h$Af&6Vo0R=s{>zkc7(4A<By!jgFkcvw&=}*du62!f&gKqve{S)h@K1-?d9{)kX=KlqHQF4vFuk&-`0ZRZ~ibs5C_(hL}zqk`8Iu&`wNCgVV5^ACbe5*n3Q5mWBbe<wA97udP)0g_q6h}dqicb3GBKacGSTsZ^Tu4*6z}QsyAC!%g9Lkq461q`H8+@C9Z62^P>TnPnNE(OSuW6TFf+l(0S$%;54XfWUX-}m1Gu>OPfM80UdPP>jf-@mT0Zdl;35?a6oQTIl9dlJvjH2d=PKec6$WQ~ET@TG-kT`b@DunIi9W31PAl`Wgtfo37gR8~SYFgmA7(}2L#<g?0Vl)cKa*?|-3upLZm~*qL(es>%3vl>pf8cF2|4D`waz5=_*{i|_4rW1RZH=Gp)ssJF`B(Rr>1wX^jeCDvpP7#!CaH|++t*2y#LVwmV4}XchE3R##zCb|Na6^0I?=$zrN_3Kq|`!41HRDcRum)Ek<wTjHbVybgmXHGwtd!L95Jr?Dk?M%)J}i-<bumdy|pA6(9As}^I7}svU%hiRr#O*mBf~DBL1W{+CXgt3~^QseB?jKwS!^O5qJ`!=R_iL5H<v3R>R@A_5`znV%(kyJ^GfVbs@55TY<^3&a_75mQp|Tt$5qbkixQu%PIn+l){tg=;?P(!uK(Let`Golg02|=VdLl+vNC4C)!NbA8ZaPm-h^Jc-S{=Yg{zYOn2J%(6))WQud>AT)M)PRyc!}A4;dsM50>70V6d9sK4cKQv(YOWcFS5sfi!})d9i$n=eJv@E`|L{&F_N^`uzR@+rgEc6EWce;I=)OYO97r_Ot}rdpW_qvhHpjx8K~Z2xZrP<ZHKykW%pYNyi^RvbA+c-GYkw8Y^;7E_=Gfq)^CCIN^a`mMFDhdEx97*bBT!j9`NZ+6@VF=4X=mo9AvWnC*%lcvHRl=3y#(K->a(<%!f6a>(YMz+TSf_eI3J&s|6HKbF~K%K*FL9zshh6~0T#9Z!z$^B}AYxn)Pa6;tn@P%hs{t@u6&xUTSBP!UcPbQeXN!FK-0l8rH%Q^_pLB;RT!$)$SnS@ichrS~OgCq0EtPrF~u4Ew2NY6M6>|1N7TpRg#U`J>?3<N-2VGT?LDS;^7-7{zP4?$&X@BwRHkD8U?=esf*HF@|?<#+jC^rRm&0eVSak8Qm=1JZlt;sr?T6u=3BHoFr02hIG1TW18EMFw-Qk6AAgtjq4R#r`dyiJ$aB{8Z=Bsr|XDR(LCO(1zdZRN_8#!+3q+NX)_t@I}`{sddaYNcwl9^Agn0w|h3r>uS;_%f7pXYGtU|&;&Z@RuA~65V8IdkT&dd5T6MC>>=p;w@R%aL%a|i+WBy>W5``_ccMt`)7FBmQ407J%8DljRZJ3<Ryr(NuLXRR6n!vn0Mze{^7M2yjW9jR@_gQ`vo*WM*AvvI*N;*%sh+4O2spmHY2jm_l&kch58<gR70>qRDya2th*e7^j2>-&L=E;e5{pb>(H=6KJ+NyFnUo8hNpvxKw3*nIN>1aJ>p?8;Ja_Vt{w7!gnKA%yWlgR$y8_4lpbJP+PvomozH!`BE5Q;HVG&AGdVXNndYB@8l=a57^{JalT}-<AS#+<#SiH7MXQzCQkbWoqNA}`+)IL4jbVfAf$ssma10gwiS&&35P7`gUT%NYz8o0kg)xv>ES}iR7X&aYP2YXc_LJo;sjUT~==n&8ExuU!_L`ROWcd7DXe5KE)g1>wKc_R;D5KaN1)%eKXdvp6PK#Jlz+ek;WBdRSfy)U?KYY6h2dq#mPTQGbC?tm8vPLUS^n_k-gCLH3`&!#Jlq%HqshVttyt&AAVV89%Nuy~+}PS{wWC;2(S)%`{afy&?Z3H#E_IBXl&00zK%Zu=t>+AJT+Uz-iq*=!t26p6e>-l661ofT2dur@Taq1!a~4(hop_})|VF!H*f)j0?`OiK}mF}&MGO4;^U%~)47`f_JyuULP9lR8EyPIj}WiKd#<4D6xqJ`XdUrh{Tg&d#H{kcB7X4@B!8QolZWQX){W3nT;7pV&TfPP)oALxorP_a55mLN}&o?jZfu#wOuqzmCME7%bb-33^*ycyT=l)2pXFboo2sQ2l7*RRIea=mvhAblYc!)PMj^rteb^Yx|>#kG<{~?zFlMnJrrU<+!EaQ2Y-gn7=Y_k}5MSy~J7?m{?#yl0Rj?u5hUgSP=q>ACabjk7v08aoNQ`bD5PgmvF7DohWV=5rJb{UM}QcUIR%S+5nCUE}?i9LUU(0t)p6f_Y-6?niWfHxeZJZv`Z=v1|nV(yx1*mw;N)&0jgx#5W~H&1wKNSnivUfoUMR0;u(m7RSljz9VB<fA?KMWI>13`P-%73oCY!zK6P9pRJXzcf_d(7&tKBibM+)(G@>VapXZ-qq`cQ@)n@u7b8HDr5%6RTC5XAF8iuoc;DgSW|CjNEcE#rPoQiVSYm&#bYkTEdZ)>KOz3V}e^_N%TssyT05S$a%Hav<UMB&($O*>tc^e@8XF@tO&kK+AdPfp9=$qM764erW8RByfDG$J_}LFXtk+_?LX3Xu$!bzVPNJ&;+0rq(y}uXfwvdd<t_(#R9dH=l&0{9<@kmPs8As+{uVn^L<ToP|IsHCJ#M>s?R2VWj-U25GLX*F;e;CqbkCx=p$b%NZ0tGZ7s7k+MAw#}5I-J>VMjByKNCTE=83YfnR?;~<xpn_n(&hvZqbyyjXPi>WnfiLGG_1U4u;bgmE9PQLebcj^wZUjZm1i;M*k$#jv)KnC~3m~jH~2#;SwQO4#2ht5AkjcT+BBMTkrKk}FUq};}*en;V|4;l#m8BDhN`h}DY+>jwq*G&a%wU+x3UQf3qxwsd7cj5bSsa7BEg&FAQIASuA<c|DO86ZH#vNk#8TL6SDI;&;QHv#a+I<jMXEm=#_j`F2Y355zm`GGA=xi*vSDf!GSV@u9chc%JMr#eUV+p(JMoFQ~Lf<-bd$>&*#?5uZeDyG@$VI2q*-alLIQB#msd5bfRyy}=dzy@Y!C+;WXnsT848Jsdx#R7Km28;VaQtZ);hgogC*jHbU=L(0Ko(O?IvjO~P{a7?F07NL%n(ww!X0s3Zwj?f6WlM-*x8V_tIEBY`Ony4t)&Pw-;p$24O5~|+00t5S#1tC>j1r~pVF={*o1o2y*HSKz?{<>Bj)YdqYpfpGt1YCH2vn$Rwk6<wWtSVnZm-wM?kJFM$w2P_U}e)419+7O3e7y-NxSVDUX|eX6+{`9bnD;SgP6dqhi+`QaV9%xGAPVdkn2Q?`;VYaBn*%)gp6&ew@C6OO2vmW_YHO)AP%}nUK$q)s6Zs0B*7QPA`r?Ij)Ss65s*YKD6&=WHi5y}GVfCfOGuSUdd}Ek)bE1dLST)Q=dwf3o>0r2-~{W-0_%#C7TB9$2vv>;34DqX5G75d$(|%{Y<dK9bq<4^VWYjaKac$O%o(6CLEGUm^d{4vGJCdU4Mk(XPX-#UQd1?paPJJ$K^Bbt@%IiY-BSdEsZ-7Nl*+&V<oQ1)=(K6<S{uW!Dc$HH)qng}%=o;~B|~eNM|?JiV5Pl&Rm30@=wE(SY3VKP>ByM@%AKDVcd}m;K(8M8mI{_h#8$*Cm_p?yMs}6hdZ*Re7+BxBG8#}_^HaRwjj|&n@&2}xu=`;1pGxi9z^J*Ro8a@fdgx2JUFXn2DEO1$-J^LhVp`D4-Rn^rrK*&m!fKq@NW8=Dngn5Uu$;eq1I1IZBTtq9(vN?pE_oTNdI`rXanQ`&K_sy^%l)!%fTE($dL2k~qZJNGC$so_%VK>@z$@;ZR3L9#L=`^PCc@j)ybhZqEMP}BX@hGT#fe%A)wmXZPB`wgBskZg3=5wc+dh5Anb&2}3^*yF_5?gKCK%TTsvQ9tcpxSA77e%{BSnL`^jzlwRg@VP+mY63z6nxyjHL<rZ7QI)=OjQ0O{2W>WhKrsu1xoIr_=vwtQMf(EoI}{QNsR)*twjm-%o5<`9H~-kx_v)Ag^FKG0|ZLpb94+hAT;oq~QfkF>o)ac{6fK2P1xC>_;0A>3%ljg2!UY4X<ro#hmg><Qh<MnT&dr*CS3Bm{8oIn?tE94(+!AC7Uk`53`?A&k&z#X7RVmP%p=pBX7jR0pUBJtMj!QMfs8>j$~K6M2YD^PERde!EO{+s>=gGhZ8V~GKwd1RPkh;`Kl8tBE^h>*b+4Sd&})_T${!h0AUxUd2>@`d5BKi<H>7iX;@GjBHaoqTF*^Ul^@G&wRN+Bw2kriERH)#Ju*fWMSLRefny>P6)-lg9iu2G3d-uI1_gcuf!w?6qs@qMdKa>Yrm@?ZD6IgxSTzRfoll4S<LkiiA(Skd#zwkxf#{CQsB7tMGz9#d)AZ#dDPU6`Se|6+(-ag@ys{>N_;aW&tj|_uTXp7qxP)Z|Yn$)~3^>wPLVp0j_7gVkm@TMQVvzPiQjD;P(w*n!5US1p=)(4Wjhb2Fd)7hC7??+267&)*W;iMZ+@LXBl2*i|i=peiv~f8@+%@U>XfwQw_gZf!t^6V9KcZ$tZTywEKp;07P^J!`J<`-17E{cGUz_)Z<(vomdJ+@y75U}~+nu-%M&<uU5vFHc2UmctUs*#As*aLLW<_T*D1hU+CvS0V)F{=*u0tPV`jIgMx^4$hwz{yW9X-vHQp4R#Hz0DGqp4-S?B3(x@5zF!iNx(2CAceDv0^T2WwO)+s%lHelxlD`2gtac8H^s(@N<2U?624)!GJ&nwUH&ZJY^5sZJ0rto$)4Bg09O(xkt=b9a4CE!WA{eVdOtR;|6sy_w$Iw1;p-r?70+kSp;y0$5MNzS%WU3!)^vC{GU_;0tJ42mI~@CAVD+z@~XQdDk@{K^-)L~Szo@)#>+uUWOgZk%i$4uQX`@b?^-3?-grmyCo(2>)O~2cbYhPQypKyV|B}a&#l4S9UEfE?eWD|O<_iS;xWW(oXrQ@muBfOHwFW&T=KrHUU9mByaVF_*T8|t*gx+z~X7oI!RTRG!mO{Pi;ddvm1e4ESbRj6(gYm$u47<bleGko_zMGv%{9D>a>@cY)-=7p$QUd)43aInEnX<DeGELD#?14)J+&hZuzDH9>{d$J@PeC`y<*K_snW;SU=7Bqivf8*IqK0;K^XwQc1vDzXI~Sfau7aT0E7tS9863jj(HDx5>~h<SAAGzCGPKH+5V`n_Zb!|0ayPR+xd9ii&A_VZMQGEuYKP2_2=<36fsQy7ntOgT>M7L_{%mfUjPEm8G~KZmy*gsB<>_L=7ALp>?Y=hFIS!}ym4zE}J%epjdFn=Ch!=8i%*!L_`=_8h37tik_4P~T9^C2oS}Bf5Uls6d-qVVS7wiToGlpVA#e7ZNG%1e};V3ptd`5s5!;U^!hKDw1Bxq!rflJJ~)**EBBL=O#*sfT<%`^}2`;f)xf)f+-MBg*md+43ICw72`x|!XBg{9xllQ+k{HFx)@Q$U#3B!2FaXQ6}yv9y9npLY(nTs>9RQDq)9Nb0w2wnW*V>%zmJ&76!sNd_>-*$5HMrGXh6qhJ~bGngXIX}NEK1g!*eB9QiIKY@obB5IYBw<MH)Hh5%F>oyLBVMEB9a!WN_eMlms)y|yMMp34AImhWPPVCqx6kv1;@s|9jI>%#c^>wXO@?;0Bi(zpqnB*rh*HTfm-hP0QwU0<u%c{IMPP-x#>yYj;rZ`7C%Qlfwaga-R_e&-kz+snb%`c?6?|g=~y^;^afVO+^v|WR0HxT~?|JMh-<!ZOIT09p1Ae@no>);jy;ASF<4sif9m_LcjtL0enjtSm@1L&WZl`hbdS)?L?nf6dwiI%|tzAOX*JJ~p@Rmc%QBRxv~sULO!gw9Wfq-V8teUFOMOIbeWlZgwO?D~Ah$|kxQTk&2N`v|eI>l|gj8|wy=36(Xv?f;JEZDTzn*`YC{g{Z$lAas&mFy#OQemAG$Cm)RTUf;TqRKct+Ft|hu<Tf&9<;r`vD2{!6e`Rw~mE}~sya`?@-kucOgy3?<&7}AGc0?!3g&iGXA#LXs77+h{T}8fC4xXZok`u7rF_QEkGMl7h@iV2rt&;JIvVISGe3fCR=s&I4JiH*>Kyle%aW>DUiE^Zr<;$Q3UGBDp0XVJ7;67e)cAsEH^+2jw(*Rq(=}nj<rC%P%tOfW}=|!tzAvQ;}lJG1pheQ)FW^vYu6i+RPX)dLKH1;|Z5V!z7t$~krs=^Fa)Em9vW2hWE8pT;R;@0|<K#l5OfeQr^RD&(17wbkT@O?~7VT-P5cv+VsqyyAx?ua^cuBg2<(6wB*3}iivs2r^dKsS-^o;%c$rHfu)GS<Pw2~#JVUtl4c8Xa#X-^~w_S_k~2FzNCTPmv}M2lWyh`oeoxYC$Qy9TKwokV}@3N_1xCD#Ma`q3ZM`40}lBJntSVrfN*JJ=~*b)$(z5;kiafsiMKV9`?P|_;1~!@@=@_EP0MMU<0}P8`WJ#rlhk(eP>ln2|0YHj~R?7Hm_sv<_J-d28Jtf8?V)G{>;lpM>op%u;gTq6z851|GyI;jin*r9`6rSuQV=gi0lzjF7)(xxkF22P5Vom+VPA++71h6`?{_$kOMUY&zEcHg1$)6assoias)lFrwwFwhBvGJ?f#waz3}JeJpwNa)n%)s)hMg_*;@av;llPluGhj37@^Z=+oJP&M5vBGRaEjnU;d2OY>j3Cadr0##ZuBS5Sm0u(hjfi5$Un7fLk%Sq6(ojP6!=P8{IL4awME|ZT|4T|73<v0YvFY<C6^L)fw3sk_nhKr1FmGqHaYV5$w%mJKQWNK$aa~1Q_MKuKLuJfEW#z9P$d>W~GpP8u(g}Vd^s1o|Chnpch**Z|lhPO?<#Qi6&?{0f}x|!L~p5W$hz6%bO4(YIKy=<aH?qJx`J0`;P5tvh0v9+bnYnVnj3I^|^P7JD49x2seN+G^{YHE$N`LZVI?))s<Tl0d!&)z`2)wCG3U;H#VYDZQL49Llw2qQk@kWh8D;npakDi{{8<r)v^c|>BwFY1UL(7aUgLRY6P@IoMrk}tQ`ZUg~(Szt~faGD*X7;_u^RGs$~hON>NZPZ5Psm0N3K29p+Xv8#6lurBzvcW6s6kFA>u({CNUMuDe3&9mTQaPSdcUM$Khz<V$1ZbH_T^@VRZh8x)&Sp-#%?=ot_n_Mkkhh#)I@Qi(jKyss#f*lIpsxQ`1N?Vue{NZ2>NkiUF~b7%+(dt_C7I@yV%2CKVHiNOXj1MQ7a*>)b|j|<qTE>k_SRW7Bd=dy`Yud<TZ+%Gee#;yy%@DYrqYVe)!X4V=)&ZF2es8kfb68Zoo62h1}vJERK<ttn=_m_mg3C`gvs^%tO_=jeQE?yVL8mq@tT)c!E9%<`nyrVwuYa*XN0J_Ls%Up)C3PKh!Kx%a;0A)uOA{oBr1sj|pa>}JwrU6FbeH_i7j@q(K*VHlWgKZuk(Xw+IpnItkXBuA|M+lG0$SQvxsCO7Sjx*eVQ25^kjS;TmYqmW5AOzJ1{1r(y{>$`LwzLH1-LyC*+@ua-Y0`R(sF4sH9RC)Hr)TA`80;l8gb$RV3#Mu6BM7&q?tg$5iVMQ%cAyvnu5CFm`8o3s02SHoD)1|}+wRr`iK_ww81FHIdZ!ywrFCI`j_apsx;wnh-rSqhnzIFrroK&AJJG&1Z-W;7@d8cPZAtV-4J3ihxwaWQPclDQ>+1oa`;uw-NKLDxkOvJzt^MCpFhPWNyh>f+y-bYyDfs?<=bgbXc$qBIOkyfrIHdt_TK1Jh#@D|1A73PFZdeWMSA@iDC+eq$SU{h)O|~yWSTkPuL4l1aWIO@kX3?@Gh{MPvbJ5Wz>F^%nG)!G5CJ6lpbXd{T2h3pmccKYU${r3;1xsVeV=){4_m`umo(zhbnN^V6j>QfOS37qXnjGAIsY!8&?>1(Ht%^CbKy0$tbJ-PhKL3^$5hs_B0<jT(mjKD*Bu)(+b$qY+PEB!g@nX?ZN_ANzp6?)zdA(UWlpZ=AT`S$I9gY1CPmTa0%Eix8EefalXuwth#(@sm|1zV?FyMt0#crE)rm>M{iLu{ALh5YTe^H*b?eE_oMMr@`4gt7=&46Yo9@b5yO4g<Q55v&xjUX7|2ZpTZjpuB-r&uJtxb~?8bm3<)w30ZbHCZr*aF1Q-=%_)Wv(rCc1tawqR2~i@A*|JYlI{6ag`)B!J?Vk}%+YhJfd2`7bjbtytONv#Z}6<0bJ{<I)$5AIL*W)KEeInN6ni{H-<_hY0#9>8t(4wZ*JBo@OM|(jX3Wr3y>U%eF{X3TIu-OloJSrOp-fs=2%@^ly^L}Zn#kPj-{qRR>yLwaM)fL})GW7l3H;hG4O=fHz@=sy6X%Z%ln(l+O6UwQqBKGToz}D^+dQdzEN*}i6e8eNSGQ_5LCPdhx;Fs=BwYu5fuWI{lqn>@wRCZ6S;`iZgP<xsIfM};>#M_tF=uh4$%Ck$7OsgGagAgD<P~?%3}clAeIJi8Mu8J+ba+O(YDdk?1a>)v#hTFpbY?JQ3d;NXgE%c$Ft|&P^F*l=DUj>X8#&KBj;@Og5}k)?1vN^Yw~0@;zk~k5oj_Mhg`~Tq47&LdR*Z}Kv$PP!s)~yu|G_-5I?PjXcv9ELwEouxG@t*hqCXMQ`39)N#A=an*a_l%dEjUUldhs#Nf>RhXv)C+Q3~=gjn|N|`ymqAQ>j!iQBX)=F>s~w)pIW=)eS)cyED~ar%E}Z<qt7gpCjEAiBrV_R%n;0Z0XE<yvCQ{+qKcgS84~ZM&0kTn%hc%Dn!^|g*F4W=2jrBqBk%72*N`b25?uI?34pW4szYw`^{noRPadbLIk&|7;R!n(u|az2E`5KKA0_$-}Ze7IA40LK)+UnY{1HFW|)@KzlwXX!{rgqy|%x0rcEJBr3_~+ME#e7bs(LRJ`2M5B@Xtl4|}l^hSegVJ0$4@K^(HEG#Q>NicjbT&H!m#c(@jT+16Yx*xllE-I|>hf83M)=G4h0Fj^wpieu-nJ<G{XHI40OZ51eVceISO$Z^a71~HgCr*l4dqahFz$E#eSM78`p8(G0eg}r1y&!tf4C36m8q=ZGXq?Cd>x_JmPj1-Qh)Si#j`yvssXpMB#D}f)(1u1T3p#L=SdF9Sl)K^hA%<Fs#6QxuZZfEABN82<+V?W6zHUe1U@PK*~QwnapFGHclz_ElZ6b7R}P0NMh1}u=GjSF7-elh%G4hoso^M%haDE}h>6e(w?f5RVS)?IxWEj-r;DyZLmHN`L?JJGJ+8jTbbk6<vtaHS9-vlzagf0%KM;mz0<HN2C*4FCKhN4gL5M54)w3$WIM6D_ShHC>-qR}p)O@ZF9a<+z@2s3@_R>sUtQzO+&UkEiy-(`<cB2wC(SC@&ueB(8(~M<x)<uRoZr88%Vm#dSG9ToJ&9#$K<LGlyBUIsLLJvJeSL&!EcBSy^)#rWpRQ(DQG{-Z7mXLnNzS{iMXI>%Bzk#f@J|;V~%Dc=8GfU$6m;0TEzQ+TQSfT(^EZs;6z_)(%*FXH{3{v3)4L6!>40<xr!AX$Lql3kUx{tHsV$jO0k9#;v$=H2h(;0>dm9RN!R)OJTdc9l$pY7NQIfhI9lYH67--#(BC;^+aQ5+%NLIG*)8LuWc%V1~_`@;3$i8Wkq&ROw7wmd*ux1bq)ompKs~M9FMTIgoCsIUJFd7wG-jyul!{drNc*0eg<?aMX47S+IqkUjJHYbjgU1|_d`v#n;eNP1Z~aP5n#+RKd`)(_2tA)BJQ#VH?@M;cvEK-)*BgP-}{x+NJ%NcNn(-(JjgDMw>cdP>bB1N<oq{bjKNAe`~S^-R;eaxwsS<Lbm0Pt^sAQ-Lt<xH%_SJb;em{%=~j$)>G+54T<6-pPq^MAN<Q}PaQ&{pd0_7d+MHe^{aWsD?zo4^a)&wW##3BH!uCKCBH5sy@<PwPRn4moe+L^Du4Kh$V@A#EV(1!JfRw9)lh?-)Z<N6IF<yTlp`8IPnBcjF;~{?NH_NYKFWkWc+ME!xe7=X%gmlRJi}gJtO8#6%wnxm9t>ix3@ae%6?o1`E3pcTd$R70%hr<QqcK6^wL+8hj&nR;cd_l(}n1|j|T7NGM$e48fa#+|fOfJy107asdE&t*uLa~q2uauZ2FDMk~!7&Hk$R2V%qu{P{<{zudY*D^oPpZ5T?lrxA3lZ^cl8+VM6+UVy8IKNF-`Z&9F{^*7weDl12OR)s7#Wy!!<eB9Y3~F_c1dc6z>I-=`I~|LOYAd*(gmBbi7wnf$WB<06t8e_VZc(E)J1yYv^A2sRxHO)HY|piSnwKU3ez8B7z}Z?y$0JKw)f~!>@zf3*GwTP-6Na-fbt}!P<V~o0aw1-GOfO3y!jH_TRitP3|~0ll>^Pc9?(@dJ^=@;H(OsPpPWg2H0%N{*L~WmtPIVlSk!No_C0<BWmNgx!=vb)O{0=$31U!Y<6(&tWK~a8gKh87NhCImzAc>pVdsL=iwCq?E~5EojGwf;BD-N)qE8)CAcW+YubmNRh8+5n|KA$EZ$$wAbOmw4Tl{B<rWHDgp9}9!QsJ%0HhInx0?RU<p=bsZ3E~fUg|v_&=H>!&I7f=&6byP;3Eu@$D?OcmQwRJyB47u*3<`!yI)mp?&+iK0-{A8X%HN?GKj)%KB}O-c?P{;bO3s0RGRX`4_B1gg>E-!JA@ae9CSZ<R#(r`Eys8+CGPA-K;YDbJl{K6|B~iFXE$x4~<wg0?jx2yXuffe;Iv6ko+_<!OMc`WjlC})Di2?vErNQh*#=<koD8lv&%$Y^89a|&jyW@Noj+gMS+?$)hH{V~;4)r#gSZ0fv)SgG8O_}PA+1ioW1J+u8ue!oB5~!MxGv_4U?Mso@&+#RJd>UCsC}F!sxWqRQp{|Nh5Lkzb$;C@CkWS+ji2Y&wvBBC%EInXqup=*wuitQ4SwXDHVW5MM+m>BKj1cAbsz+_YrLHdD7xJu@et}=PZ{^{DJ;G>KL)UsRuxSezI2lRc*x@XUM(R%jx__}sghrcW*cZ(IY|5$9BPDAz<ydAM6)eGh+E=NeaHZvZSEm6<Wc`JUKI@0@^w82k`SN8J6yZL3jXzq%wf(E`V5!|SHp~Ux35_iFti&$<54V(o!;&a+*_%kdaK$n{EMg*SHw{Wm3%OXXtybUZ>`^qn8a5yelnrU_mj*~JC5C$?fug)nz*8y4`O#1;nu#=*nknzV&6Hl>$Si0VPGJqjOjK6_$;hrWufW1D$>)jZva&rV!Rga90tX#t;8Eb-MZQ^$VnLddAOeME0vakIKqbGLGQfs{&Aao^Lrm$k_Vr)g)~Ino*wR-@_2b>eVfPnwEOZldDWlp^c;p<eT0@KT*5QXUhtWCk7tNmuTy~=n2%@HnI|2e<?q8%l4r3Hg6&)kCoGDc>b~G&Wr^kF(zG!%9zdZwXuGs@ZCC41p0W3-ZmaUL8Fp+b>fGtCWWUfS?%0UtFQq5>IQ@34uTGOQM$zd(kjznKGYb$$;TV;QdQOZ6TkVC<M0E7U901$p@9g=;{MHi(EXHS$~0m4p@N^)ZKKRD`*nxVkljOYExe;lR!WE&yKPZL;6e}8}J1ql%c2Y$-8W52Fnofm)S|GTR0<}>$a?JH`qT_@EV*<r0Q@R<BCxw01xz3K1o{wLX8J4)X(7-2MmY|N{Nm}}d3`TX~xa6Uk%2bqK7OpAU0UHoFdqt_5m7=}@9+qjk4b(^wBkn6Oh4NSUzZuTboyK~V`FM7wB{K2z{_d1zzQq!^v2}+9ysms{@lYHPLu~BjmR*=z=wu9D{J(`X4@8Z3zL8RCfzMjpM?RlM~G~=y`QYge@{uI8a4wx$oe&>6?5(jiWx03-110Yy{u@0h}s;Qc$HJRi>$m_bz)0*S*Awf8VCCXw?#Zd0hWC^)KHJj6B^K$`(uD_Gis*J4s?Cd>R<)XVYw9{@%yW0F+4Kx}nR~&pZ_189*l`X9`oDMD2k+Iwu0jEWkWf9zbFAHOQ59a(IGh9A&l}n!i>M3=RqTCt0MCnsl1|G%}{`Dp}kQv#YA00cDyK8Ou0;$R~IG{(LuZ&K9r7nzCM=XRdzqZZ`4qFwj_7X#zQ7us8i>fL_qIFpSYch$}+k99!clpRJH9^i+^bKmIh^aekhvIndYKBsjjUAL4&X#KoPP#Xh$SaXYYo0oq*p#COLD5~hxBZNv2afQll$(APb1(oLG&~%TNd)p}IF@Ajnte3E#?1&31j&L1!T1~y5F!$k0U4M<Kq3MN1Yk28Wg)5H88HzYdc%$YmNL4k%hcMaEN0P8K91TeQG?J@HiI`he-4q1aNblxrQMAI#JmW#SKNT)S5`K6QIi~KI;F|H3H5q<NIeFzI^7QhKX~1L8r06{uwPt$Y!Z+z`06Je+e80=PhX4agQR6dpb!(+BAX^@l&-3`eu)pxhZ%^(NC7zA=AJ5CQK?UQfApB+whfj?$-lO+!qPiju-ciB9&xbvFQf1jurtO9!i!X<kEB^!y_xVUxM^V2_b{9=`dR@6J8a+2!1hoWk~_!Yc8m~?3iyioo?zE9WJnyUBY)1M_yO}HL}h<Vx*fApz`8^<2!wSdoXf{O_@?s+`uG8P11*R5a8jVF^EXe(H&$@POXSz_=7Dab%m@7IO?8NTh^Po^I7vQ~6ZOeJH52j=-<%fabz?A>Ds*8S90#B^h+Z=uGih1Gsa4+(E0K-l!rx|!eTD@lHR+9SV0JY@^jujuc6(9qWZKu3Dv?Le{E~i{Q<g?D=OP?5ctrd1tf@|HRO$kDh1sA!)X+PpV?(-ZOZv`fh>QIfTN6mtaV14+QiVZgoKze|qQ|;6D6enT-M}XRA8r&PAZp&cj5=Ugk1LG?+VTTEDs$VXFn~gqR>b_`hEXc2%i?a?fV^Vb9j-LulOioPKod$lAB_`TmO30!l=712ONha3HC*jMj*^hwb%FX*sCq2<C5euaOBm>^CNdVI+AIx5OT~mbZ;S^6_|6&y_Hrv-5fr&Q&7ird3se}T2S|71iZ{5UM#2H?50I*Q?vsvkvc{{}&lqu}52p_>N-G<Jb*+_{1<Uh6jA;~T=@7&>mVmYW1}JGmx)lQOW1cqp^awKv3-IF$R|UEU5mmLjFV#r;z3@OaOWR1dl<`ctUuYv$@Mf{FJ6P^*lr%uIP(BWD%33sJ8;|pJNlM@y+*t`5?7&nB+tdQk9a3(2v=dmBes#?rtHjdL<<3}>;1(7amam=mWcuvGV~R%*--SDikuVExUV}B=m!nraQE=niww5BpgF&-<01iocACM96b#~!FUhYf7us!l_8Ku_S&{VA0n<Et4=mKWZ8DuSO>j1~G&>a+1aOc7eX@}k0tl8J;Xxe2|%DjQ3^xR&<4kO)Aqu2B*13BcY5@4PImZI44Ks#!>_0-22M+T?!Em5pk54?^lO;*)Gb!iY;;j?m%5LKZ&SY*#fFl<G#{{(-LwK+xSssY%|ASC(*eIryGJG&Ol9k;<eoQ}JXH#>f*#OLaMAKzp9>@2|B$T7m#us-~yCqD{XMNVDV16@ApQk;(bmEw}KBc!q&07}7<r5h%>u>}BJoV|jc)G1!MS=^Li_7l<@Tz&`KuToW<o2CyiV(X*S^8-2v{%J$kG;=Ee$r4iW7s@I(SxSb>b1t6)fSUNll9*NS9({ab{$>F(jsygySG7TKZK3%UXNNQ8I(^KaL1de7>p~?Hb$W=8o@NzZZxWnnz$PQbNIaI~?GU8Q5bgmVjWex3Nr8wIBs-}zKu~+1_;tIH=|IRjC43m{hrMuxbG2+K@+oP9<m1+r{?S0M7tasJHFYx)l(JG?QACVTWv`Fl8}JH5(u~m{@(J$=*D4NgEFsA*=@X%g1!RJSP-(()f(`ieCd8Ks0^zuP32#-fQICu(M$bSOCAml)MjOF?Qg!h2q!%(w1^h6@vJDx4h+J6!6W|3W7u<l>^0r200hl(*`JBL-)?VEV6h<~_#txj3F;L^0>Z&ap@nXefUFuIY3w+xN`0{PI{j&tIFg&5Ja<*^*fl!?N20Z5i`nRn<h*gjlq?Tw=yvF_FJY&tUYM0jAw6yVhhnJq2wyz;%o|*G9$_$uh?t^<^)`8_(s;|LD1})eN9ngd?e)@DMURzptXyzs5dQ@?1wn8>?G8$vLqZMzL9>odz(TFtmIYHr=FtAm>%mu-efHBbvNZ4?lS1<L3))Ag(cIoJ6n{nyI8|X26t~c<D7*tCJm()v9=|ev~m2b;`sad)O1pk4B9(P`Q{F&%+o-775p;aQ<bU}u>{h*yEwK}O3zNl7@Q2_PJQxuZ3=qj;Hd9zeJ3t=i2qZ$FBC(uTdKkWf>wVhh|4<w;+@68gd=TX}56X?WKC~*tDS0-mMBM(wbVYIi*zpLy}i!dI8DvUaeGlWL?Qnob;)Z&3D9p(Rk_Dxp=%_&VO>M?_;SoKN8bryNZ8tCGs2nIvh6}QzBlzkCR?=nIM?COvm6cNNss6yE0LV@F2=f3gtP#WpY7=7zPBQ41t`}TV%e@$86t7Lsv?oM|^vMuT$NG5RERMj`;IsTi6PXb`s>mFN7_@Ag+vIZ)e#>6V^dQj}|A8=<pP!Y41HvIE>;vm^<AnQA;8_aS;h-)bb5SW%ZEj`MaQ|UYo<^_@~U1XecPL_bE23rh|WZSg%1JVrzF;2`F%cF;DMy#XQADPdc`2VhkCWyCh{eV&gxZ$-+KyK*TntlxU=`zp-=6Wr^0h>uTY(q|R#EwEQapD4PvQ4pA;F{RZ2OV=x$ghIw^A6lW^eydHMxS=A57x3Hf{Xnp;vUo*Gq(LA+ct$XMh|$69xrr?<ffB~d(<-r#U+437Cnxum-NYyj|Dv^t*u4g)PyYj6z<x=jeWC7c6}#zsQII|Wz68#1<FuAMR@_epORhMNc%-;L`x1`!XuNc_?<YfN`iZ7LmzRQ!8JO48B;Q+#A|&6U&EZ9XNap6Wb?7>%k}>qlju<1xudJU7vvuuD9aQM($!Ec_kGqkwy#$x{ia1AWZk~EY`rySi{Df6!0%$3@Oy<$4rUy2jauTENIhXE`sg`<?GQK2gPw#hU+KX#*6UA&;{U{vDvBdtJZPEX+NT7xE(bdP#7v>*y+NyJgENWXKr{#)vsdNm$eH;RXAmjxltT-Ft!;tQz<4@(xJWY&L$Q~EyD|vmn!<zjpC9;YXVIZL$ZtEuS;gp01W~yTQBWLMhq&x1KFf(m8$dsCxihuqCDouu&ScZ@%4F*JMq%G3o+8*6i3o>t6Fm|jlpiD-F035vA?i{`1_c38-Tk4o(2X=v+3y>cPW-XrU)&vWMUNCw5lgWO_!b)s6cN<<l|tQUBkG}9nNnD{F&^E!CCWsEpxOB9ajJ(-v^KUm$6-b&<ol1<G8r#UnISlLnz5eV1M_#X+%k1E4@)pfb6H@e*&tgCoqUgrR8`RwF(6hg$F>MlQfJ9M8hrp*Td3U>eRj!oQ>MBS6B8Wg+IOfc0l9yTQf3;EaY+o~fI7pN1K>c79~618uJri@`8Fgs=(MwdpST~okz(2i*E<;o5*Cqvt^$7m{3IyenLC%)OG%&23g?Lc%UXn6&8rG(`9^zP+9sZ`&A8+y&oET&1C2cs&mP^3iqp;F*-Yfo$Rx|zp00*;viR^Q0r5S$UyDKKgT@(iGgvh2Q0>qj4`MspSc(m4_I&WmaZOofp3yNfm=t2k)}VSZW_FqJkaH;%Rt*Wo`lDq6k@33*3U6mYT_1>ar@uWggZ5v<C%^BUdWG{vGlZ!=%>&tS#2sr9P0bAy8WjMRV+&@2f<zUJQCVkCR4waI>hy7|<_A_p{wnIeN)a-E`{{d#gpz;kj6g4j>B{Yd;l9(+V=3j=Ph=sIPDq$l71<E6+cUdoT$W3O)=wavc8vOiQauuP7R(ldHC`|szQqA#1;LlXvLs=$q51LX!6%WAmkSQFjEv_{h3o5EgNKXJH+bBds<hXs*s(5svdv{`qKKYl#F`1OpkL9!a<d3bp$8|pHz^H6Ij~1tTjYh4D}L<tGQ#5lL$)R`u8Q_VYHr@saL?IkA-@=pjp5*420O*)5=??PYtUHHp3ULVK$n638?*1s+A{8pvyS1s2;%|A##~9Fm}Nv;Kw3Gnfo=A;bm9-YtXtE=Uh}Q~N<yGCd)+2;3UZ0BD9*4sg7`z}So!#ofttGE^z$Ur%W#4@f!74ZFB36T0XS>{ZlBb{O}Shha`qU*g*q6_E5+R!LykeXV1RV)ugB=QTkhc!RtEdy=XIU(hw&#OM0y?xl@MsBD1%{%aoW8Yk>4hDMQ2$^fFUFGIwVo^pSCX6kez=PjWwl;BhMo-EhpDrqwOD(SzfC<X%#rhutoX6jJcrHXPCksW^~4<_5zNZBMu`ug)+RqmciuY4$M?w(1j1j<190#NmN;@5TdG^{cPna)@48wre6f=xj_>t$*CE3v6^fv&y?R;*zJH_eKV(0g~1p!V-}*Xnc~-wIHA8NAhicnRl2+sGK&b!vL`-T{;(JyshG7y17x<M@ss?7)2_@%Sw9F&r+wf0^He#cXR%5G0*h7frOb7;f{hrUJ3XVw)9-9Z+2h#u*k(_f+bg|k$GGE72>y2Y>fv6y$8ap{lvH2mX&4JAT}9;NtU+BNmQp&fb>K^=AQFMXMkuCKLpLWD<J^o?`ODgrhA9W-hmxAifF2j9i(8Xy2!6|!;{36UPy}K+O^!9Iho8Zv*nObfw7lkAI@ypQ-rxw$iKQf1FJ+T7cmRQO?dTk%0j1exFT$(-;NO}yTV%(!Xvel;ZFq_7DC!pm5l&{LLE5OFD7|s7ME$ClDBl$_8pZKr1)$`!cz-e@4t)VoiO2?s8=UGG{5LER&KY^=7_kr934%<@F<!HBejiO0jPRNaRs23l;6B#X1jzx3+@$F)M#h8uVIi(Z0kVUH?Eaq3G7_GU1mypALVDDXArtuoci;^Hc<^cE!UBZDyn1;l%}&sE^qGj5C+lri3^njgvvM&!9WgnUoPJpm$iU(@+@F7(DkgaMI74js?U!Lciw9RPMdY?d#y$mMH6LXn7jcQAOb1U64*B4(*ov#j(tHcw9fg-uTDf734rK<2i%`BW39(%&@F58RT<yg(_bb=*9yShgFGKR<3e}+4RFoqESG<SqH^>eVea9zD02N<vIK|ak5Y7n@5J;2HrpY0O#cy8=d=I9p9Yk!9kci4i&U!_FLWJs?l5Sqt{-hVSg&;VwEW}Co?I^qu@LFMvLUGdq|G{!`6YCgqvMzGw-XGd<`>7uQ@wwq}x8_^6af5<V>&V52ciPQ!L;et8*GSYf+ZfuJXEFj4&$XwloWcsp5UpygRTUclNzrdN=5qFVmu5puT%jPj3g;q`N#6R!4tAv&Ct_5Io2ZYF4@`~5aQlVG@F0Isn_w$_LY6L;lYIXf(i_hTC>rgdP;(GHq%)#F4WyjdLuW6{{9SZTAYl?5@{P;luXm42k^e<T*L*C-bKa6FI_^8j1L9C+?T_GsMIna82&Rpn#%e8&pUFNU5p9lO9<p>nT`rZl0P0(KeUl)ND(R9wiMp`gpC|lhdHI`lj&%b5=C-OWc^2AMv8he{QZE*G%)6jX*uAlHQ#!9!oQ6k;>KIkg?&jVIKqYSOuldr|B87AC8ihm?i|-bEX~jn*0;F43^W0xrEDYDBzg$tob?GwOmkCr={0(SH${?yOLsQ=1!0Ed3nLv4XpAw}_Vk1R2^ycQT=S52Gk*dpio|6w&>sWh#=c8PW=*c3#ZoUF#u$4$$fSPHt;x7jTuw<`s^KXnTL9}ZSqHm;oXD{RndILjxME&5~z5HV9*6G82kmO$%6l!P4f{4dW3x;mV=HeV95rt+UHd5rR^PW-E;7x?m{h~C#1JKLvfG#kQ=VCe+>M-iq1V9v}c7%Atr-8nC=t*n5t*bxt+<W0aZ@?Xdz9{Vj(gGPAG8#dA!3`#)B>!TFI*J9)qb4&1bh$~LucHk#vGK=3M*7jswOUXU?Fca(w4Q-EsCn!PkBeN)JPnbBm=S>ba~bv%t|>Zk{~K}=Cz54=AQ?A9AfModdr{2H>A@H3pU(#QZl1c(^+v&xph-LnhvMB~3B0!l(7*^-W*fl@n<XoKrVCU*GBe#tO2=W-<10+-c!&m(HzV?Zl38{T6TKml9g($c_@o7w+5~t0)3io|%yFETh88UXv`4B@w&W6_z@A0FrU%<Vj`&wifSZod;#xQX<_|VUprftdoRCAyIY=j)RG9$Rq{=~H$B%vlA)N{Tk9ioK-w!98<4ZJC>Ne^w`@~e>VQ#3YF3JtGYs+r~x>-`4WFxWie(9!0E5qtp+#Ih4`t{frG^tqqgqihA*Lj?Je7HziU*^q%Q0Jz63Vk2X*LyF)?5;nJZE!bYlXXwmTVFgjk6@Pvw{Oe?w&UR<W)Iz!*Tvc_YF@VlR)lpW{I7w-!1J!c_Fn@cwrw9Y1xkzduY45gfQu%8;Shun`1pu7fEMRLca$VsW#ES<jcvrcEq0&dsyT_DsVV*ugnN-#Hb36R`&TOyVa*?MMD*I;zz=Zgr$3wCv+d$A`cX4c7aTu#ZnjGfKOkZi0219L@3=9LnQM}<$|ZSQ*(Z5=q4=Bk8sG9q&H!zGsNv)Ycm2LZPo5N4jz>uhcLPPU-z0&C)-6AV<u)x|TBXJmi01UcA+S=Xn4!BGlJJ#daSy}>gI%Y5AvS*^u5bGnnnEoQs&Tn=GRt6k(%c>nD6tqr`hTc=V-&K!2e0~isKP|!@*yQCD;e<a%u!s#*rAmvrVa{!PJCBR6l&KBMhfxv@f?VIV`MtTIJ$izipO#K2Lx=frr+o`DD4GxtJ(T9^g56GJ7d$~=3^wlTzvJos;w2)EB)i5Y&@kt>^nc=qG01HusX+Rds3+aTWp~{`k<0h%mC-1m?+YP%g<D#H9m(yb1*>PbO@OjE&?_oH^%+aTw~m{r@~PGAy_uVmEaC``^Q7h1#HhiSnruwwr$5fB}4VCR=7+>ydX!xP%SA<k=zQw*>Tx2!c*U&2yu6s7z9I+Il;4hOM>BhR0IEq0rRNVx6(3s1vQ2ALTu=Hh-)UmvT1lvjD9k>lL=Da^{%zJA!!rc+}LehfAd!5<r$GKfDbD{FP%>lx;6XAGaF+y7oy3Y59Qt*B`Y=rQ`twUR9w$;%7%%KBvDQ5r3ZcUG1h)y7%GTN;yqb$C2?e{7>pgGG$*RkWBMBDF*Y3}B#N{F8Byt&^Zan~tkTra-JA%+G0Psopun4^0k}>k=oA$j2mUTn<h2%6n&J&LMq?GdeQ`tc;E|7J?F|Gd%?S3s9@Qm*`y9a!bXUwQIeLV<AUD_VQb13loyllk3vfUjzN3>lHzJ-%nnY(Ly0c>dk9o|!H4r$yS;x9zqy|MaI446cMHiE2aK@iVbP-L0u@0$o=&I|KJ3(baV@dTW1&@kAx^B&^?gD7IO?JwLg~~CdZqi9z)fqzw-Dt}#jQDCm4`&x?HiCr6&Fi0K+aBLRgTrNy-q0hiV0Q>@Qc||LXtTluwb;&6yJUc*4iO-(VbHWZGG)Q5UsTcZ^*?Ob{OZ<O=8DAmDwK<+BG8v`EJf}J{U>yRfNQDaaKy^fQ_P^;R0`1lMmUiHp$nIq@zldoYWm@pJ1o&nw;j48mW~UzB=v`B0d9-l)6Y7tE=aq8I%1nvlNN~YwGSRAIda(#mlTsEdPU8)k6q$6J`3eg^CngLQ5cK+L_jL6EM3~mTWS*`7Zf?;mU<icQq;1wbgy@PCSUn1i8Az}R}e(XZ`e5En29LJTz&eYSJSU*my_-jw0O*lAfO6hSS|rZqaS;b5NAO%M52JXHtx5!z?wngNox}rd#)7Mx`u8~DWhr}zEu#|^7WWo&dgSX-IEaT;RLz5mdnreCT2MroZb!JroAcy<HXR@y_KnXN+XzjxF$s*K~Ak;8B9eFO__O0t~lC0fyLSiD&$CkPIGbk7AJ=VA9Cw{$_IzS-iA--R5G&v4>rps*4;PiTi6WA*>N5OX118IaDeN=NGTCOnm4CJ#Ub2nEE+y9s2@KZr(|Kc(Q4x7OGjfmTKk=^7Hl|}5a<u$|DY7SBNPG*kiOhD8IMvtBEqSZQgFaf8kCn6snAh9FwQWcDC`pVEoOiAekxToPU|zN)#Jk8eN-Q&RU9^Qpzs>SH))wRY;S<fIfJg72(c|edR{&kn9g5T*gk#VZr=os)V1EgRh=iuD?ngiag3u*iX+H_Z)f4us7Ue&o*#|geCPbW(%Oyl$0$^xp*1bqlwqwVC$`-iic3SHo5S6{9{T0x7&*tZq2csZ=r_@>s4&<}XI&Qu{3?w>aYj6@F)ofCMK7=8e2)$*aKxa%afJo2^@;@oD_U%RdR>;keGJW#ywYAWv0gwDo%-X2!S~50Ny9pxO>?+lgV2JbMq^$-OHC`*^S=Su^?_8EyVZg`!1N+pu7ahg14tOm?!UkXMgqVg|Hzqy_F%qg6(9~E>;%%}k@*K+3f)gU^HB4ej*}-ER||mKQ66J5g+J#M8d~#C_imMX>xl<U8sn3=O4_%x*DG;HI`h8fd1d${P6VNnuL}bLMTm&Sks>l48RAAO1Rwj9l(*Hm{J^8sH03DloCA4Se88}`i@&<I$u3Fxr%zHCh0b{9Gp+w`f;z}c@<?}DnNXzsT3f{>^nAZ+b<zL6%2D`^{x>C;+D5C1Yw%N0ULBcieM^hnV_6^={8CpYCv26?m=yQ{$pA|U-{uh={e0prD1rYl(_X~8HkCqFHt{FWWJ5m04x~pBH5a>ZpS7my%@+eTqeS)a0Kh}@4P$a}ypSQ`97K3>LXk!P?pNt$9a0|*zVJjLS`ZhNBm_u4b8l;}=Xb|*Efk!Am-tIM#lnDOIUXQ&@;`dM7-C8Z;Ert3M%6O!G#~C9Y=wLh5t=esA=-0$p(_gTT{1>=dRFg8f>0~2K3pGMIcWt5#M1y71>+!tJ0yxu`_S{6Bb%p+7hqhC0VzWPqOSskc16g<z%7l!!c#I+B*#3m@YiOI^}kGF+mJ7K%7-9;(|CkvF+gL}W#M{p1lZVlO|UGIep#Y{tzPL4rE&u&W<qdGwP=XeOA4wdQ0V7jP$^ME4ui`Q6dC`aQh5m4v8$$>qiROuI5r^Z7Sh3qi7#j!L+<M_rRA*?4@6y^zK@ZByBCw?sy;9hluk}Ab|h^&Lw|FUm5<*|!8(ie+bAZU^4T{45Nu)slyVTI39<fJ0r<}bbJ_xLzhxNCT;lV}yfkK@15K$a6ei9rFTdcT1GW*~%GsVEjDS$b8XW{*L*VNvF^wH@Muw%rjqSFgl^x(HHJah-0nE&YIUedFkLd<*hO+x^3V}d`PRwV|9>FlJTQ4jU*=bwkxy3cZZ@tgIxf6fPbOsjwVvK+%@?UUP3xgGDtp>gn@q{MPbx&-PJ0}hPq4)mCL6$@DGzrc|eX}J^hw(GYCDxgwFli813qV1Il6qrLjA3S&Yz)hWO+zVc_l#hc27^~i5dew+6P1U4y(Qb^M=;n47gHwZZm5OPJ0q(+O;2Ynq431up_N*#>|AUgytjzx2dR>8{^g5E_gajvxFMql#XsuVq?=gb0fxA19kZn0-Ly&(qn=#=O!yj=RHI2&BwLS0Q8{wDC66|kzPJj`wLqZnp5KcP5gK7&-$Y3;>dapnf2KfQ>Y$T~x$v@~W!=POSloA~w|vxDzU~N=Rv-r34m&$EDO8&*MpX9v|6%q}|Ij?R)Bi+Hc|UqM%Yl(6(D=%L#SAhdphCX&+18I_LH_RCvLi-ud46~=PDXlsvr~vDcOxuSUuCyKSTY>n)F&7Q3jFqGz&pyl&IIxar$>*BcBxL~jL?wGX!@ZJ2``u^pyc}R7R`oayGVtpKtCcFU$dKij_C|&azmB8l%1E`W7(_mzXCS9J^c#4JfwEO#;Al}3dCt%l87#Np<8nAaCB3~b}?z?X-a`@u8PaN2-QGnmaqV<`h!z8v}(Xy*gmyT?Be*qtxy3SeX2U#w5XdtS+Qu()u=gZWR<go3{dQl=o!f%IIOSYxCBnHEJznbXfBj*j|rs0Lp1A*h-?{7kvY1`1}jwm4Vm=+#I5beaiMDk{&@h`(_U`2zca}8ZJh@<rNA*dEd?iuChB9o3k01z5Wl~<1b%RUR~(CCX9iFZ`U*hMibaqO#{e;S@t7ZKvGukTvsNm+B2LEho$v#5rZz1?Gzg-XE}nD@f(R@(K3#uC5?Gkr_v3sv0E1ULXaUPX9A=P5MIKbCW-?HfUJ;$tir*HF6iAchan(VJFjI@3Vhk(g3CnvSJ)8O+N(cY&sY#F?d&svQhtv)B5qj^5_xuum_Yn^roP>R%_2e&w^xtD1W?~eFQ*ri<S|FYs$q)6AB&Im{9zG~Ctq|$ggCB&{a^x9g&0}yOOU5c|aAVn)zkMZ)-H*ZlQ*RLrNe{`gDDR7x8|s0KQJ!1WeaSo++tJ)ULlXH*K!6NF5HgkL0cy$qx!%33(M(6iI(=B_Pbt6KVmH1kbEO07A&L4?pyOMvtuiT7gB-na&@&w<G9T>hH^Ii;!#z5Nkh$|67e5tnF~yzhppVLA9Tb{l`xtI>BQBA7EYozh(<nKzEvMo9$LjEsOCH&<7LHrhAxPWlVwy<S_%BTg%s<%HM9K0DN}YXlJd0W{6z-1lb<y*fl65O@H3hE9Eo#1cq^ERIH^8RLlK50KBF5IV?;~{GcWb*?siwtFd|Mf_J^yTELcaH<0G1~HIN=CCvAgQ_vqeyZ0`ZgT=#RN%>RtFAxO~r2Po=0YtkJ(@=3DIMt_zljfLK0Kt)pU=+PS+1i!Tt=*>WCUPQ)YYvm0s|y~qXV0bfaAD>}f=#CmOHi9DligSSe8Wmr{#qKiy!+2K%pt~--enLCag-#u*;5`F3TkQcjRbLr?b3CfZ@N)I@?D6=Y!?8`G+d-wYneP20inHzJq3a=je?h)4@@Y``lDnay7+K<6dLth_Td``BHFJpi_H(ebkKF=K!Vj*E$PI&$$kbH7$DLy&<6|HB_F%<PI0yl{#pt=MQvzPxp!?2Xo!5lWWgk6F;8dYD!|Gha<{l<>b;7t>Z3%Fg`G8+&BLuDs){fEs$=j<PWz$MIr5KNr4dD|lOwa*+Hy$%a)UMH~PVtPB~glUaUyf9|`6u<{S6Y_w+4V~@=Bl7yM)ONK3G;f%qJ%oC_d-`0Y-!qfWf!Bx<w1a@YFzDV^GCf@rEa?Z5#zuekAI!NXSF0;NGp&Qb&PAw@2bm>3tpBScXna9)epGpYy%cb=3jZJu`<VtSRCJMqW|^F)vFm|A9dJYCB<HbMn(89AVKkopq(Boph{MxtQ&{U7r!e*J_6O7+M*Ta<Rd~whTc^!=V7Azi`%7ji5g5g4GtzCgxAA_@VwUo)2(e7Dh^mpmledQY@*HdRP(dKLr3Z(tGkZ4O4p`w9M_V_#Q<x9m8H4Dmf^xA-)T5zfg6%SCzR`I;6LW%>O5`)h{QH&J0Fy{{G`hnl&0~q%$iuK>=^j8MS0LoEL}8X2RZ$ie)nSNL&kLU1QH9o<RP8>|WSSjFI<g_;`+kXoCU*hgQVoX-u8kZx7&jKg%=q5uU&LzyXWDA_SS|tii3{{IIsoil=h55CbUT{MRisqQ*!jeLEkw=`4KmPlyLuQp#DJhbQeA*$jVRJ^PFm4}`37*Edc2g`+lMwv^&O2facmYpxnR&GmM*W@vby^5FF_E)!{d8P!JGS9_L2`2E_@pf=sOTImDH_wYXcL^4AQ2<L$NrgqZ~n=G~5v<gtu=Vf-j#pv5%Mw`kKkbq`-Lp4gpS@ZzH@`#xo3I6FQIu6k?_A6WoxXhOeluN0x#h0Ql8^7*XKvo)8aJSOGxL(0Q3DJLq_*3XO^ooO(3PE~%4MwiKflXtyXb;MN>1h3TDu0<@H!y`YhT>%f=-L10|^*X#5$lanH>s$fr@rmH@{tYHP1iWR2;?=5jFIbO$5@=;%R`)=}ykni48J|(bJLD+%^D9+3<6kodM6aP}OVtL{(RhYBhEWu?ZSUe-H8mg`zK%?gK)#{6lL;DPZ-+K(wF7fV*L_3jnq{Xri-_*}4@+2*a=*3bfh!DVP&VF0(a>N?Z5tBC0<a5J+08yRtR$4KAUM`5KN>Ck#ElhhQY`Qv^OT}_39-`|XcHmhAT3PFTo?`7F0K#K6$eM^o8|C{}-*%dyrX;<x+_7UYrGJV+Nfhfb7-%g;ewT<G2)6|6q<tPj`JAwGpxbExe~7vYhk4(}5!;f$)q^v?>ReIR`|?ijD~gn;{L7EKkMLHL3pN#gztWaRpB3G?->X?u*r=1#k``^{SxK_nz3|*ZHXkx&wYSxN626d!H)PUg0DC&V#L6E$`eklr$(5Wz5Gs^WB5FR0jZA<dw65D3W3Lo_Q>#R==AUmUotiu6k09@88;c^;JI($o=CTo6PT)-NQY=r*NA+10lOerkB*Gh^U`3Mw?Hkx*vTVE5wTrn{O1s}Q3poE-gP-;=rf<^zp)-kWeSTvevHF19Omwm=_|ea|GOm3<M7@eHq_;kX^lHUCfnMXCFoSl*<-YZIX-vuqxYJR4=2YkNA4$|!G{Jjc0-w!vS~<QH|HM>6?|sGa-Ud$O1`b!bp{@eb;k~&xCM&#uY1gxR{(H+>6e_~^do}j=^>hM5;GLzO*h-Ji?<cMy3%Zpaw0Vj{UCNa!3^+sm$-0<}zt~}?3Z(SagEvDkb<6GY%kc*oLQbg=oe_FL9yb#q=k^Y~XBBNn<w=<l-o`$ke3W(;5gd>vG-X38N(dn8v(5RZ2=a`}BS8~{EGSWn{3=l};aefED)4~>WLHF#vuhz5@c;iD-2w3e(r-xJfI$YnVo-&Cl@4-Y3eh#Yj_eJOUkjR{bd<CU-vV^KK%L(LV&f4ai3;$Nj)hOuSAn0Piixwf1Ih)U@L7Z8ND>LS7;lyCqxDh1oSW1@AwJ(@jfU(Vo>On>NM|hbHLx)HCrtvb8MgwQoS-OofYf#389U!faEr}Y^|BQgoWY>o=-KB1mY#C5f#m;2a7Bs&V#0#=yGoG_06XXNzSYaSXS+;}k75-;eH3UO1^k2rYFrsVNubaaQ5yh?|AP$%GV|R9<=f{tFC(`LU#qoB{4d`MD)Fj6inX^OnCA!;Wf5FQD7u$xV0Z6KG9!PJL_`Fe2{2xcm!l2iK?Ros1O(ax&$*{Z=##$r?=eFfX=L~v<3B^6^5s8$>HH$oo-E_DQ|@=z-QRFN`Ry@&^bbtZ?q{ZS(tqv}HkB~G2j7d$l)YPaeD53f6zRtqpEG1B`E_K6vnjWClstEOwAr6S8o!;+e}5X?AA_LZA&t}u78Mv4>hmaa^w0OBQi?Y1{Q4g=b^1I+A^m9VZ|M(vew@zV^qt*dzc-w6Qn`^*c7_;zZ_e0~DTI)lyTfDYi_a}(#~D5L2ez|g>~G4FGL?}3N&a@)kY8exsW*Q&WtY<1U;cy6iPUNI|9;%f@7}Qk#9K1I)9yE?q_mkSvwKg!<n!DAk0=BL<Kn^uXQ4U_+Gk|JZmrw_qe2BEL*ifqE>XTB_$Ap4bXAjZHHS-t>TavGjE2KtWn-XED6uT})(<@pAB_HA`TD>D9^B^cwpxd3yYS~6uaIO)fA(3Wl{Ej0!|Q3Ok4wP`_BjJwAVC8Lh6alb6)GA5XawLwAc1|q-tMy58jL!%iV2jIIcM3v2^4}&elT+P1>ycvP1Wj>WPxWvtF@DD$608+qY(g9Syn;T<9u;4ak!GZ8Cp1PX*s4>l3$N<$61(25CIM>fL&a4#f4k2)?ou>r3p?S7{He!cWXN<-M-Z#Wm)zWuk4eE)UbI-{G{FH(W8rpr%`oki3N$|Lro)f^d4XBSrQnG+QouJ0P)z!Avgktk-#t*04xs#tbW*N{OM5k;}*PIaF!5BMsbOB)^$NPwdn%~1ds~io~6@)RRhX}2M?4CL{RSe@EgV%pOjL<NndvKjtt*hQuyACG{TS1sW(T8X%Qz}To@HbF#m+_$(B*l>2#UBo${OQlPgs4{20#IKV3$;E+6#%rXGF%gH*~F<&5kNpM0l8r+8>#Lq>%~bAiy?UxbsFB}*COq|)D{93iE1K8+Akru$UBf2T0c|As%kY4@a58U!E2g^xam@mKnc-w)1}-?RBOeJtN0WVw~5&`SXrFeF?UCP?6TWZIoNQyJy=d+gjEUwjCqe9tNWKe-e7oc!jS&E4%ZN+=`brStvYqaCL|=VwuIrzpS(EHt2Sz{t>Gkum+fo0<JhpOi-CN#}&z><--_Z~SKZWTbF*lnb3g7%7D@Hif+Xv8PMQ59QCL_=9gnkbr4K;yf%W<yOa)-7`w4!LS9&Z`{t?4U#5X?~}KpY#dXiGO+INDqaB;O1jhgyZifbQ^-qYZ0;%ld-~6h5<dDM{0Vt9LH-Dv_T(8k;yaA|AZ?fN@&BBtJI~3`<3HI!QmHhFS`z2FNT8>AjB0Hqs7j?LG8z}>HG6E3)VIqkT`E$=fv6=WuD!lq7DciDZecaPST#C4bS-(?T6~al3a&@uG>W<_b6FMz+q+t2*m$_Q0r9~`At6!?ku=BynZ1u@*g#QX-UUn=X{Z0BTF&PYu1LK=SbJ~1=uxU5{=fv;vLH~kgasfr@Yq%(?8wCB+tzvAqRv)xYf{&w^<#_LXjyqpPRFeL60vyPS_eoJKU@*cRv7;RaYQ6<5C|kW2=qW4yWMl+HuX^6QC^_yrS=NSyt(&HzMzF&g)KUp>8v-02Lo(xWja*+D^8DIGqvLZb*YsDD~1Ar`Oqi~o)UaU6_3VtCpbFTR67{9F#->&=Q9%0xFIlsZ|B%_?xeUv>v>I&lR1(}(<Fs$l6evn84Znn4yV<S46Ra`z*MP8s+EbuQ(ff(0>es1aMFPH*VOcq>fk+oJ-K-DqJ%tQe$LNL8?+~RGVz26^$ueYw>4976)O|cxHLwD+O`$BOlU`hrb>x6ffxYg@#)wQl7x|>qcW=GFz`}jle0ay7iq6FqO~bsrSNXB9gP+K?QXb`oh3U{^usq*Dom8342cyX@lS~t(l2PGR%(T#AprwEnB`-dCK60j3N8#FA2y_=b~!pBARHVbEW?2+NRTjjC`=FYywTfC`ifl?Mg@aym@1>PrgWICY`Bem>%mc%1Oszb;+9QyM;dHH)b@>8W6^h&rJ;OFpA*)Me(4roT0}|)4HQ+a91d2ilPJs07)PpwhQ-F!FJ{0nT}8TuZc262G9+9pw&Af(1Vy0^d3abx6v}7m@Qr@Hv$*i_vAf{w_guSwl!^ufq<&PNZc^1s<RiWlk*tVhx?qFBz*J0Q4hKVJXUELT(oJW<Ap^+(cl5DNx+85zyCGwW6J@guhEf?#(=<(!h6xwbNZpXJ9Sl;Zvq9kvy)O)Ods9pfMMdQ~Iv$qEl(vW>=m;xQLz%HMA>||Y#RhM;6exj)t~D?@0AaTlu}xrs9VsR)fk@MNulV>RVDw2r<NJT#=>Qj?xR@|_3OE^9NP%qn1q8TkI3AYwR8WBq43+OK2@rUOx5s7xNJxiz2kicU$>E{P*T&-@e~<70X(+|`x}$%v0Sr1e(Gig02%!PP;sBY)fe)rTT#O70f0<r}g$$_!()k(N0}dYW@wr6#o@Ov}!u^1Q4D!Y25C#Uw(0xv4fXBj#vMFPr!u!<C>D~uBQAUiWNy7s;kS4Ghy>1xi;|L{73S$SL3W+GxVSxpey%2@AiY}H3`q@C&+dd0HB_e=8m4eu_Di*)-Ho8~UtP7KTCj3AcA6snXj;Eb=1gnQb<q=ho$TM}4xu|ID+yjFFfj|xPq(oBNM~J?z>MXWuCW2Mh*~YW+cqC4?joL`E2&+haJJFzi;EXU!-B_rb@KBEV!?KE^w)ZTP+NQZR+pr7MG*O7ktn9z5jIyrQ39%sQUAygd-b3e^XsA~Pl8EZU1uNvjg%Ih|pgLR^njN-_@Gx^#O-8!5gK<Honov(-rI4(i=9x&5>S><X%-ZT|o1jWaA`!>693l>lbg8h0Ep{yya$!|#8Dvl`5|<35t7?>0vk$RCELP-L4G9O<8ioxZ)qEiuA{L1&bakv-9G5kb2M-z=RMnw=KA%?AO9Z>x#1e&^Wx^h6hiWZ}6T;yv(<P+uEb0H7o!73;Kc`jpDyWH;<62Q@NmLsSt5LNYy@wtsRFMXSssn}R8s>6qLtTwZ7cUg|zOEi9tOkYcKtXD{sVv*5n5lRhRdu{?YcqA1(kDMIc0c#A+jMkbuwkiKyLbCN=X#V}#&7;$m|DVHWx-rv+KLv<JI#a};hbkBn$Y%YMl`;>3l(y?Nc=7z{*vB1!m0^fJNg)b`^=kV?Gm9~8R=@1OR5-G_hS3;%BylDAEw-JmRzvx)A64-jm-Ni-@5CCQ?s{A_ox4!MWsSXgV5Vzm(CW)s%q*ipEPF2)EW^Y1Xi`hU??gJ{N`b|gQUv$q?>%Mk#yhocxGjCWk%oG9EKx=Hzi@G`>ttRr=YNZzc@Jq7ys(l-qvTUgdwz_FI~f~N@c|959SX#ec%4dTl|x8`za@j-`hMwQR%xSHS$ypQb39+J^Rd!f-4x)<idu5oc8AP)=V9>`(QJ>56yxN*BEkp5b}!-y2<QdbpD_<TdqU;?;FwwUG`Mc+BG{5r62qnQq_l%*EW$ov0rqQRkuavgVZ{VELrr!$ZkPN^9E;xFmiYr?+6c!bC!|Cvhf;1rLi;`DPAs;192duzhX;1l=Z6ljA-AQQb92nlVZrFRVXSiBkbp-mN9zYB2#|C*mHZj=4p^W?#BkDl(Z`?!#iFneS>dX)3(#av?Jd39ORdfMoIqf`+kjhx->!a;$gXPlxL%XGjgH5BP5f~y7p>MBl-Wq)))fA>q(yV;T|7UPgKxFXucQ%WhyIo?#~53R!_1j%c|?sAB#VePsjDCIK1wv{#3}H+ET}a6H;|$T0OR6U#QUtLP{maj?YuRNIi0t&OG-cKmYkA44WNQN!2-<Gumu%LAH5>fT1pr5Jongx@nuusQK0l_NhIYxawLgU=-UPgfne6(uj^s0BO~2HX6u;m$aEC$zI^ti<D(q-HS)_c$l!2Wt6oo;~hyKbwuJ3l9>HQlyz}0Vm9bb9Zm3akhS2U`Lqoeb|no&M`X?k%ZnG+p+a0N|BXqU%`mJ@QwOrm9-Js4`N*($Ni&gMHPe82@Svd~)k*?nNl+XvJQ<Zaxh1eysjX=|Hk)W0nRk{s3zZ|wvMd{Au;8oKgtV#G=4w($kQ!yR&t+0S8n$RYG{;fZKvm7WfMG%f4GkD9SY&Wm4HYVqlP1~b-F#b<-`$$jM4{jIpe1@<<P8+^KsBVt{m35cu-V#36)x>2lA&)6)LGb+8$yqm<;bE+V@bAxVj*F|wI3hVq?$<hA8X_Z8+pUC{;|aEetMuJNgs|7Ns@kAqKA+q$>Kun2cbsAHdhZ490ygY2oi6JX9SNYt4CSTYB#U<O`ofgC+E3bVH@w3XxgT`;0DcY+g{eAED9y*Xw)YF6$`1B$gpUhj)rM1bk$HrMF>?P4UN_!&$<eU;!v;x4?K|X(I1@6vh{a#%4*KAulCUo*<TW8drsqbxQ-{egXr6kKVDr&2Tr;)c##_+JGP=%R5SG6xQ^Iqx0Ofny2H+qDZEigfi%wMy_8N#o6_ABJl_-P$X37hZBF*s6t8$mE8DR`=Y%WyK@0feI_x;#o3H&-TA3E}@dyx$ims3p(69C)M+$m$JkKY4EQ<Dvhf=Q3D0}|4+=mnv8+`-@S#oikP3w@jj?LgK9vUoD5-<r8M52{6DDk|GX33<iai=3tke>EOXfO6PU7lAbXq~v;BUme`+M^X*HfdM8+N<zj{3)-BNl#=w@59D}uRFqb(J@z#dxnvkshv!wawJk~nh>jf*r4LW_K;;{)JcLZk-E0`T1DJOKGI;F7)`j?RwwMm))A79ym46!EU)rh>$$3@YF2BO$U`-QY0JrK29nimwBa;~1yhyS4=b6FBqICSR%@o&j5yOy6IO)Ij?n1PLTom2n`|Q!vDk27!UzXPYaL?Hwgy9@QOt-$*+(dpaYSrLM02hWS;pC@s9W)2i9(tMU8)FF5xQzf#8D-XNu9u&tlgjL8-5yB*L#t^fBx+XiB!<4E*DS5E^#Z%tKs>ABG@7%5Eju@2Uekdb&+&f8O31&qGDC8P)Ai+p-k0LVVCG4sX(>k3Kerz?GjbMv}S7?tTYvh*cP!YBG!;dKkv}x9&{2yRrf}yqlQ8v9LQZa>eQrzl0+J|Su7S%M+MTb7bcCmI83PO@g(E|QKE_sRcx`-sHC^aEt&xU004l10>eN67#tDE1mbWs7)p{LP$WN8LQ2vK&}7swB@~K4l3^KVl!3$m5)dH30D=GjzcgfpDWD$#awMF&<L$_-s(XfFSGd0Dk1!N4eh6a*j;TQBgB(F}G0ZLbI1X)Xpc|n4q<9pY|F!?ofrlKWeEUA6NWOZ@E33E&J|TVnNqeq<x61fgd^a(gK0Oj(;~Or`2iIei(49#1!qLn2l3f_pNTw;4&dlO+KNW#Gg0jRW85XgJmM<>eqKc}9jL>B31nDW*1pTjvD})jwC?u&S+Qn^Jap3Gz{eITk>r8x_WbeisS}}JpCV>tfEcuznbIOUz5ZxM^o<g`jK?vt;8I>Y(XIk>I#eu^o$Xgv)|6PTP!=+RxKOilzgvxAH?NxNo7k<UjW+hmQ_|!#_=D?E7xdxg`A843HTkPx1Ki3*;+$^N1%QGw7SvM5}GsBKNxwl<`t{3PEp~`1Bl4`fI2C1D+D8nFydIU(hkvk7fN83#6i^pC3DmOIxiHb&y&bwt!<=L7Vo?PQD*+aS06ul;Z0YC{7*I^ukp$bf{8u1sDXF3n1BJ&^BMUOWR2;Sw*+R@nejb-E%zA_<Df9E4(r~X_H5Xa?Y)Hx;IR)j7im-iCo*JEm_SS1KALon6exXDc`#UP3FT0YWfaUKdh46zDFYC*6q)}*e@$7kx~!6S<key(0(yY#qap^n3``Mt4tEjM<)4P7EAFxOTj7HQ56jVFU(vLudl9)3XkbUXdS3uaB4upr|Wd#jG$sKa&?02@|07Oif|OB_}e=0k{D%uhd;^|@076swn<q0&YD$QS5XKOX^tDHZT!|5&WdvDh2{7<Jkd`>|utq6(*cB^;+mH3U$KGw8hT3pW<F97E^EM;%M#W|Yk?y)T;<pi<sJy=d92!9251Y1d0as&9i3l0-NOy^**#h8A&&a{^+*V5JcEW6-eh;8nT2NEAr^<fh87Il0VecBRdD%FUGG;tlbwPE8ZQ2kkU%5fzA-DME{9A$s_|Bnwjzxn?{+*e7-WXGb6?K~H}g<f8!(66U6ogZQq@-H7qk?+-_&z;B0{=}H03IWh)Ny+`*jC~^fGx4n%ygBVVl@MDoVIvAke?SWEcVOMKg<C#i^1r4m<CqXYf22zZ%9X7QA8#EU2q@xv%tFJ1pu=!qtkGG$-$e-lbz=hS-LK`if=W$zEcd+P3`!2>y93A({oF`g4NZr#1!Wi?yW8%Q#Lh_HLV_tVFjcXvzr;KNjsd$piS4-$LN6#}%!W{a7CJb&yg%c(}QudCvbtnYHkdt_)1w^<XHQ{XBcII}4YZ&y)-Y?hr4QA%TdspG9K)J#3?-ugn5H4$Ws&>jhp#RymQ~<OpFY!|tPc2z09VuLT(6k%59(uQJ8==d#Aw^as)k$c;^Agg}ui3q>*1xk<EOeliRX?y2aFzrfm?eR$ga1oNh=pNaB!sGb9P_hDEG3tZyIp}Ots2?Lb|%2Bdy%zxYXhznXhAo95-cnuA%%t5U5z6}d_B_vM)qT8uY0~Og>=R$uu8=^KG^|MQNRl+tN=`y1#cI+_<zRxX2N^tyQcFLMlt$#IljQM*>{fuLp>S@(G{dU3j%V5gzcNfHFZb~F65ErJNX2Vha|8UIZ1@zhy6C}zGj+1N2P~D2D=w!g^>g;(FIISiC~Wkpk*5r5HsOK2+)8Zhl*9>BXSpBlXde+1aFpxWNs&?eY~uX=H)*kh@!s5M2ks@Y6jf_iuXL90UnioiCL?>9AL>M96?-qv>RPDav1iM{0WEdx!MMfVE0R@&^0E&ze)WW97LSll^@tC)H*mIBRa<NYF0pjTkXwi_oMDBew8482h7;b(l)n~1h0L7d*JbhARlY-H%^2@5^ui(LWLf9pme}8)Xo&k#}@`L7FJuNO0}YAm}>$}ED8gv{pJ8A5(?y7_>gEgZLA>$FrpCY5_k1~)Kg;zGx5{jRs9%a=k1utYqXrvbS|^YH<c>KBe7PP5P$7Fv1QR=cQlES_5QK7<sa+Qa)PtT7J?jgRY)ih`s;Fmyz<xag{wShe+HadRS|}FJWY%-gTTG|dD?7GwdNv1@~el4xRXsdt;?u~oeM2F3uDwiP3H#V2-{l?*(Q_rMuQT|pGR!RD6cDl?wxb(&4c-!*AN-wz>tsot-Tt`zRa1Bv-A=aDF*(gSck`oa&c{%pCx;>&z#%_KJJg8U0oB9oMt)$QBC<7k^dO%sYr|#Gd)4^(KArlD^!7wznOuaxE5+bhRU7DAbSW9^PvMi1}YRdhDD@Z<n;PhvAd6SUWdTf8h%Dy6YQjkz7v%5wW@9-qO+rLg|z_}UI~gMpkZs6V&DvbECD66zpp5$1;7)Yd|=v}&0o?bkCMQ38xjf6$v5ouCoqrm${FMN=L9%rVKbM4!mveG!YaEsAp9S9LzZzlB?jl8mj3|@8$35b()Ns7{WZ6{^<!|%AHh_E2ZGZA#9Z&ZqvfQaPLrPb#H%a>0pi&WW6O?^X4Q^AoQ4zDWuLAZ-bL1Ut&s|G2SefbDgtF~Y?KQoO|1M5F^IYB%y$mU!F4dkS2nJ701G$hho8m2YRHmyLvu)dTZ(Q(KJe}%8v(!91ht+}sP;X`TP$jv;3t0tiQEi+q~ow^tbs0Bt;z#;yb_E-uZ8|ij^ENIKXKQ}hWs6!>_sW{(~*@qg|`XN_Jb7HY+7BURujhl!${~qXU1xI55icmZ=J`;b%J#`lnK4PTlA#{N2B0)(`@*}64X9<TCciQ;TWR|M}z!tP%w*qa2f6A_i;e$&&WDoY+Uw$Z$oMm{$4oX28STtwdgYevFwF1Me=wMqi_kP3|%MPkh1}mhvV*iunBy3J!a%tw{zu*yyj+XZj{QS)7GVy+#e9n(A&CP4(APlubNhoH1KHp&F9K|;Dko+&z%y*G?NzL=ly~$?!o$~B6ooVZeI6Rt=EF|!X}%jFqWeXOfF^MOOPOu(pf3Ir>3+Y*+Lk{b2~r^R&wq-6|rK8lC6n2ylfCYg(9Z<I59E$G)0Ks@1zN>F@Ize4#Lio0RSE~C(_X|>lg+Jd~(PJc`cO*WExCTl}YC(!WzihV4P{VfaMh`!NeSrGW1Gkv}cO1Eai=7LBhDyVS|PbRvI4ax>HD5+6e+&uy4DK=!TT6j10km7R<Lov$c6SAtrjHIi|M?>`;&c&#i@pqU|CpcK$8|v2^+kkVY#9O3SGo-MXuEtLQCbnGnBK|5+xkWNhJ_*2I$C#}@5PT5Tl5F~5!A`<M__5)yU{Y2yL)$dz|V6ASx<@U11*S4YTc1R;myki-0RxKCCRIqSlW;TaM&AGkJ<g;JL*X)>ph%+RBrqT~l89$K2oqUKddyd=aMP^kNG?UCk<lY>=)g;Xhk{NbZY$6}9oS`GbzFbuemYdGQRF%hmXP&-9_u{QRsdOij(iNbCx{)`9VjzqM>cGxb|2`xa9On!ybe*=~ibMcac=Y6X*9%XlUB;<#aRH#cw|1J49+t!XxCO24*@7RA`a4+m8<&Soh%Cgq?8A1%1=rEfN6ne#TX*(SUeH40Z?NDt(XR2ls+iS(`FP5S_p^zASh#WQ$ihS|O;9_%<G*ZBiTzQ1(kOHVK!K@Q`XjYZ!?+gYSK4aDrtllJL4{#t+7*+$0l#_4zp-@*K-04z`iITbELfbLzU>xlDST~4z!fLlsD-0xL)K75PWauj#Ah+>beIjw$eGb@ozEhNpH>B?(EQj4k0Ft(F9<^MNuDUcC5hne&achGK6t!ME3=*p7zwkHM@{U6Sfi>(GJVSC`wN(jN&j`l~w+AC;(U=!c1rkqKX(fKwCfD_s5kn3b=mC%r0jx0IwF<j)oT6=mTY-V^UY2%r2rxT%4Jgv>dA=|DP4js8b)G%!hee>gD5&Oq1wTGNDVh&=2%0g5fEcSQ2DjiJwRTDiZPa=U*DMXL+@b6vyS9?DU)1t{V)^b<9*e+TRhNX|>JW%1JW?L1gMC}d1f^$Dp0m4h$ys%l7D?@xtQDXr6lWoLAA!FH+zz3w$Ig1-#@!2&*soMgL8mVE3*m4Q%FX>`VnHc9@p@t-0P%MRM7%Ugv-Wy}4G4bWB4nTMO*d&95*zP#r8MmsJgz}VhEF>2li1z(z?skE<P`pSZ6xia!&Xf|^}JFpsB4wQouy5Oa&n_H$#qCgKR$K(g1VsGp1<7}eFx`GCLa7VMik(fK?X@F7dIR#MMqh08EujWGO0d60-!+-dqNXhS7ad?Y=t0MrsXpTNH*pQP+dKUp1oxQ*$Z+8*qC}Pl;e^T5(QLL2hVv_&f2R(BAI2H#BltRq9nw#p7Nje*UF$=OSW6Z3R$R5(xqEL8ifyGECZlb116naH#^=?zx2cji^fdtK6W!*{Rw3N!$I&$2HF{iSO-0!W;nF(w5ocqgkClx5e#?SDEP9F6<&?q?EV5HXd<Hw=D7hhnO}u~dr%vr6lN1;P+71nc9-tOSAAWv<ENx%_{!fAAZ4L)u>H*wU@N-6+C8N?*#;!!a0oEmVRTdsY`*n&)iPdSDw|jiI$SWIq{a;A9CE8>Fdi$&!_`zAEqOXVU7{mr*_$C)B><@Mgjrf&vx?S<ypN{f??70Qcz)azgYB`X0{X~95yzALPfQmimTj@Uq0tKl$r#VXDN&m|r%`P(e6-T>nvdRN*ljgON}DU5O>olU;a?m^%#yc({4`SVefLld5L@g4-(1LX<Fq2Xl2;L;$LE9b@0@gU6`6|{K2YF?+`{Ss|EMa8h+hw++>!1?DkaFya=cat5#A~6-aVtJ>bH)a#F|!M7Z)H8v=n_jMAV-S;wq-NZjB-{meJRLJ3ffgKfx%nPrTX>^bKP1VR8@WDjz))HP#?w;BJC=vIw2G;5VsE=+0M{K+@NTX9F*D%UKZG0!{6O&UklXG`Tfcwb4Yg@IK2kB~-6fMiBj+L+Q&U3?_s8O)~@gjJL0RLCKCobACA0N(<bEa;5!7z#2<I3dGo;6_m)<_M753{4F9^4a(k}k$`={W$|%jWApW~Z*F$*CR3N}iZ~tegZSlA4XTV^)JLrpBFJh){7MpI1>%InjAF&>-pm=b=2oc$5_9O|-)p2+go+&ChrFupR&fMco1gOsm%^`1j-UnrhmvTrKB^~cut<#Yd{jk7@CqZE^)O->WJlV~MeN}1BKB{z`oBy4?ndQbD^0%+tlZ60Z@T5#G%NW%Wy)FI0~B?K$)H~?vG<rgXi*Yc^00wSMuj71Wl9Rc5ld5fy!lU)pQpmYF6qFE+uZ08yhFt<t-~=8G_k3`*yY&c!^Uqr#v2);I|#+!WG`nWkQ2&9BPKjw*vJVXG(rbVZ#zpM-{^%c9S57JRS)2`M?eoWH73qL(ui~@rZ$?7KRU0mPygc30dtWAsJJBot_g#y_`ag69inSavk=(iF*rTmL&knnp>g0q@=nAH7Z}OwZ`w1l+FJy5?c^BzlTa_*2%2(s-|fwOO^_gJKcKymqxjmRv(chKXA>K_2E3I>1@odcdJWRG&4t@^@Xj()Ib-+~;0e~lq^P}PpaIZrNSiBKl6yd-NaiY45?oMUJTA1awni)EXdlwE2W(M9JPc<yh-W!nN8JF@G<l*(Uskk16bZCrd7pLNr&fx51-0`9B`k3dfb1t+@|0>)i`zI5WaE}(knPdOx7K>p(==O57{OxNafzbuBc-U+1?@{n?*o9RPL)hvVcBw7vvY?bcp$;Au;DDA_IM*{U&DoawdtW`Ry+=-+=`8ZG>2yG%mMjAY2=7-gC>QT2h(<4x|}d;-5kRDYa~qJ{gn5zez%3wD{2$}wnCV_FCBhYqTDaQateU*<Pu$$^D8>Ehn>&{@VjSy!@a8g47VYA1aVu;JR)}zVJVB+OExY(mS^tHtycyakGP74>RC1)fqsB7^{_Vg#Z{6LqbkS>D=nj@PqA!%-&YSjC41NYG^J%<xFp1$@$vU{2SCNRumTp+Y?e*VXKVy)u=Hwz<~WsN!0Eeb@UNak<9{y;hsN-5GXtCs{Z~EaH6HW~{4%XNN^W(qI^jSQUL;rG)Y46RQP(}-R1|w)z$vn@=zWMAC2Q`WER31L%bOCR9cjB}SXm&4EN?c%<`jni1`MMUz#1?W^_}C^@CUmx+PGI~h!v{!qVy@<<iwtpMmk*Z4mP~}I3S?+bCu{9^@I644`LNlI33Dt+UrS?dI5cADrF0>`>WA7qv<i5cSSPrp|x-z{nWo3aK&w8m_|EL@dn}GPVsqD5#3DEDnZwIlhPl}I`JN04DQv0m?8@l*8A8C(g9@sFnD=9PS@)%2C4vBy!9kLG!-$X@?HSwG5nIrn=U>s09yjk+1Qh0HN1Z-RwH_;-DEQ`EJ)JX@>|jpUZ0UyjE&~VY!N@x=<8{vh5tK^7zk93p(@BPH8@!i(>ldbd8$2S^nhAZxk$+!t)~0Y!ID<PT+XVw{Sg~Dbn+h&e{}VUJhu3rThvy*7gn(_{ee;`t5ciop_K+E$~Cf*lP#zcN=G{Q@0?~DJ30nz;7P4t>Y<dLRZe$SD@IKD2l(VD3m3)zQ!m&oCD+iy$x!ER{oSN6v<l(_n#`=Vlx=!yZPGR)gy1?(;vEU~)8r2J81zKSI$*K&e1odLd63Z1UTmIAfCcmKyAh4BLBqbxs<sRJpt>0pJxfE4LHw#cvzzEelqT-hK;v^c{wEt(?xkSF1(X0J?8xArYLt;O(J=>JR&;?J>)M|$8oi%Th*Mw+r2hF<VZ(di^KE-HwV4$E%Uf`o>gu&fKu@R@BX^q!E@+HjWal8|1RrAwiISuI?11N&05C2-16*ivoNNLsf)W1Na0~!>p~0^V_WlW!>e{*%mX|D9Nvg;*%ZrAkl@}AW^1{!Y;7EHmFF06Uu1&rtk(V{ZRpc-PXk4be)F4yJNeMNh;X`yc{}h++K&;*v85L@QjZZvv0C`IHtz|WALgM{T+L%hCUVq?<0{iDaPd;8*(S_Bc$_EPZfaDkt*R??0v&(cu#fWCpB52`&=;-ba0;v}9@|aUiFX0=j0l_#MqNYmj%jun23l%SJVRvHi*CPt4tML+S6SMMN-1K?C|7ngvI70sap?S>t-~?{^(Qkul@ioL_&F-ORuW-d#IhsTQiH$*dmRw%&dJta>Ob{eWnE^Agx*z73IHHZqNyPoMXY5fdQGt?)TvAJczYNOU5NjDu3&GBvc#_UTmDflEH)u7$2q!q|hh+K8w{%}F16@v0`E}JgU$!Si`Z6ba;E2cN0^?;?QU(IvTDyCu71Y_tQ5+7wZZ~=*YaUQz^MJMl-en@%z|%3pLotI=(R|>)_(3o92}}laqfsavdQ<@ot3kpcgc%+mD+VC*n+Kp5MPFYbAWNCiVhky>PjM$WG^2D?eyoC@`Vq|4tAaB7(nWw?V`i@AwXcpxzcYFVL(u0(iq|36p=2kUt+aVi+EC;eLeR4mv}#xqR19>lISPI}W*ueJ(>LC#pcMSOh)WMmg=yJDP8#T8Pmg6c`tdAYZ9sbW?^}}^ZDE!};Y|&Q+PR6rX%^7D_f)ZrAb3cCS8l5@(HL9^g3sZ%kp?NRTPx0}|JgtYm9SJFH^3uDhxoZ|myR~i0eKSPoT^5|zcPWGkrH`_W_gyE-10BnN#uWg_A{ue&fp^<13C73?m|-c<jEfx%;C>Dk><F^BR6z;N>lEEtmzhE-crqK^VW||MnNHbm4-7I%Oi!&R`ykPbt*YU3~VM5Xyo|g>@gg(Ly7!BX?um5Yo*bMMN{|&TlbQ>rdv~blxM(|>JdTdyA0pY|2?Rgp16$Mr%waazdGR(8yfXd8qNcSVGH@Tyt7AwkpCEsBZ)b2Yo0rs8u8yx&SHu(g`QB2h(y8SZXq%<<~kT|F2E2CKJ$eXG{3OlBx<U{L65jaM04ayibnLdCpq^4yuKrYrrQFz$8dRwz1<l%-5PjV=b#BVOygcI9C=h{M)2a|9+_N;O#GISi4=E71WOYJy+vj_GxDPf#BJ{#V$IC#R34yl3ftXMR^RLyf(hh=g-a?t*hUrx7PCDz=L2QjTVEn{hYm7Pkdir@=qVVe1f{!Kn29P93GHVB6V192?$n_EE-Yu`Jj!!^%OQJ(UIH{er109ZEs|THNL(5AzKIS_tsW7(nQUV=L}{1`bgAYm^Q~pRjKIs!v0uT<rU?4zk0xJ9PW<c9`O_+xFI@Z3XCrt{WpVrXpcfWp<McO%hMhE;J{ve-A=XI0oWv4PvF4|X+!iMRs<sries&!u!Gkh;z`vI};%GFB*wG3Jq^)tdt)OHX!I-K*Gor@^B@s;whN>W15C)G=3I<QhP&hjbVRu04(<@L9J)nUuDK6%pVFe1Nv*+-ZQ6(_V$rnBR!0AWo$!zvVF#lE7GbNB)J2QVxAJQMj9ZsmMJ^)v$fBDJvn)2xU|2uQ);JfwUqZh)Gr^FaU+UzT!do0+6w9!!`g|xByg5nRjCn{}3{FmkBKmWHxW|m_gjTqYa8d#369~OtNdT#NRcJVcU*8)H$qh>`2fNOrIluBj7<iv_Qu#=L6l~~bPcM@Kpf<O;_*D7G^I>h^wVJ+kTD>(E()ouwgE|5ETh8`?rB;L~Z%6KMmkT5KO+E<g5ez)*^m~0!-o3m}~x{lf>dVV1LAwh#&KLky!EH@!&vKMwbP<HFLA71akdaOe$lZH%z>ma~uz=YX2+(?JZm4hScA&ajL!wtpd(;0|_l5<zM`YD9`+l$oofGSJGC+*mVp}kTeaEd^$%m`$G0W6sDc*-j@)CYLJ`+ID5n3|3P`i53%7}ru=9X}yx2x5M`xP(zcl#ze%CiP;#wkE~zgAC40R*0o|Efh5vu{Hs^^_7M~zCVszE31X6hA^p&M$BuZ#wOX2-};`++OS|rIBq&?hJTd$05s?9=dMyY3ykc0FBWxjr3~$en4S^?Cr41kGclPN5Sj0<=2NBCf6oNoRN#NZN9~DU0m8`@fW0c*xD69)dq%oNMpZOfB)t)pogfr1mZ3y}$zm;iYS*mq-y4%{sJoX9S(aV#*Ut2Y(}DTnm=7NrXx>P!FGLbDfE+{Hu-4Tw6J_)8LLP6-UCCjNvq{`!;W1etkh!^f$9TUy(70%YUc?;B$%EozGAKi_mCM0JT^p+{d$2Kv%D)3>b8F8to3I@0h@mHtqcjvY4g@{7mJ4@0=3C8F#NV_9S_OB={;Ev)uUx?TKy4TfO3Kla4;v)kYFv*u+VDiG$}&!i$;P#!71fP&|3sIdFf>ZR;<fx=<uO2FM6wp@ilA8(JFKQArdXAbMLl)8kjG_3@L0Q{`M(s!)t`V+VR$%HLHdhV1D^!XVW|r<8KObGIrd4MPh2R!x?59Cq?Yg52t+HeS~s~=at5B=^^jz*Bxy8Id}*(PNp&!=(uYXB-OX{P{wE+Wa9)@4@5`Z*eYJA?lys^t0-93yCW?Uk_nsT@F&H9a<|ao9Ko7{9;s2#~0F|n{M1TF31DAiP9D~OX>YuO19%AS%AyK@5vz%$NKWc*tQ_rU@x%Z~$r9iW&YQvc$y4|g=G-al<&F|QDf^Qu-CUrlc?JrDt+>w!R4@G@u3$3KAEzrFb&3o+^I#y_Mx@q4K0^UfF_h&*&dj#B#OY|UjnCNGqGktItw9dw$H59>+Km6)rJ`VhG#XQyCIn8efc=ZBsi8~RIR3D~D=i@<}IM#3>KedjPX3X?1t9`2QXh)KmqR#%`_i}3C3KBfYEB1Z@kQE!BUm+WFJuHrcg5nnDoFa)M8yNXvPz#z($Z+*0D~wxE;`2v3wKy<I3S5x2z%hQoJb`@FG~68v`l!P;3*a@M;|vh}OW>0?A83MPKk)blLNN59)fQv_(2|UUHwTjCgMQtS5wQb+d{%No<ECcMQ(FV8qpdjj3v=dR0$!?Bsj*R-#fH1|RX3sxI9(kmAL--B2T?*R!CD);=r2?V?R$PLt_Y=~7uah7VcKM_Uc=<>Y>keCo4C+kfTen-LBtc?D%{*_r<LJ&D}44au}mGN`d8zzSa6sz|5~5uUyaj{4EpOoY+)Dt1mpCtcVp~dv)}#eqy%*czJKMev?ByKC<=cFv-HJpf;9nDFiEvo?)>BLDUo9d-6FF5;zY(MX>3Vd^J@dC&mtt`FY#wN*r%51X|?En?sai7=6Q5Zx;(&0i5hGvF?<EX#L87lOc;fl3qn1toX)5e*z+54;{_U%UDlp-KTgy68~W!K0m`tP#KccTA_?yR(LIjSioS%Z8CZ5eTv6~Mngt}8+{q&}mb<Tms={Uz1QJc@;?iSr_P=gt;7J7A0%DYfOCMcaLYdKpBPWWntvHP(5^o#<0(;Drwi*PsR!3k*l3r`x>b=$oXW1yFJ8VoD4i`N%+26*VEBwPa*0nAMmV4s3P}LP~B^av+sY@(yN=-}X1aDABUaEmVpD>QbUWGP1PnaB!3%7zG7#@Hu?mIyay^gx#(ALaZDM5=9LLvEP)VN9OsM?D~-`m{K?AQl<Yd>#H{-r(idieCe2&5*5Uin4THM>dc?e)@$m)(NaQKHw-;(egq^FW*r4UFEA<{7top+@IKL!@$G7N55ZXlQJxpSuqzq#Qe$3pg6JvOTZ3hmozS*K?!f68CwJBFSqLrf*v{0C{bWl`U9}mi@8yciJP7M3*-ChtYiHQG18peEv7#IDMo<77}k(k66|TSUz0{%lFbseNN}_PcX>@=PAn-W|C;^R`l-`CJa`pqP^mgVm6{d?h2sv!=c+E4;mr);X)ScQTyJa5%ZidA2ca#35Z8LVsv-{LnxUPW(3dDebv9J&EZ?gXC$t)Lr8AiOvW9ep~gK>Z-440RvoY4&Ob{PqrlTz&ac#HnRtWunmvwDW3!>bu?aZtbTT`#ip4dnWUB&9+z|DD@^_4xhkcRMw-fX5iXb0u$Mk!fr1{1Wkn83XCBrC%U|rX1@QI_0SN7^f20(JAJw(CwDYMtn!jaa<y{lr^Rh`7t7$`zVq#9t}|1lrG#-Q7!`!d;}8=&}7lhD}fKdM8{_ds{^zGY(lHYH3}hxr2Z{!9kuEzpuy68z+`0WvzAuLjAMLu|9wr)*yP(B0o=5>)|BR2^QQdZye4wjHX2QWqyV&yi6(#N{ali50OtZUcF)10c>k_YrS3V$am#Is8I9k*X_YV_HFC755xu6e(<PxF2Jnb~bo=ZMfVB_ad!If1`W4^3{H{lz{`gA*<u%0iGlV>~W7m3JKMZJQ2&E)Wc!?+H2$TP<=T}Vf=owCF(<cD+;rAhs>wfmY3bpN)3AUwfrK>nu*$~E|f7+?DR3nM-t=*0mb1^)iz`b58Vy55s!AEZ!>dshq>XgvuAc$*_|w%&aDBP@m_?Ty~aONs6^<WSP+`;Zm@+|?63Ve@dao<5S@Y)q$NV?a;HjTi8{Isder_VGUqb)9E#+8Kb9&JXOf7Qmc#=~q5UOZARPvU2tah`o?@4JLO6Tf@duZC<j*TIK;w{daQs9#uekU-dapEwIg8RBc(+5-E&IDO&By*n^sq2=9}R!suo)nO*QY!$X}E%BhCwPaiBa`I*pOgaY_7s06=T7-!;J|DPWZN~<FfnmQfk|({(jbbk(S~4TSo8!Hzyx%p$KD)kY}XNw4$vcD{A~=DkRU|X2kFgqNP((JQN9)L%#28zC3!Qb5&ez<_RE*e_Qijof*wWdp07DBz<V^euI9~=*hc3Se}EJUNT7ga?7un*_~)g6=+oOhaGXDl@*cz5?CgJxdsGDa=yl$il8w<U9jgl{E-$uW{-tXb*5-nvU`9Ajeq*X-SGQF6*YDfz|Z38n<|iV`mYeG(@6u7{G^)NkFdi$)_+>YQE#RNVz-0`S*Yf@)sQ5G;@`wvj#HQ!_JTsvvhuC(JPT_*A19{p_GYS;Ln((D`mI8zD-m9YFhs@9oDGh#nOff~R^EkD!-zvbIkz`G=E2spl>zha?bQ>r{zWv0S7mzwq2y&7j^2ebqj3{81o)jhddv4JDt=BP(n=iBU&cjA0O>?~rC?JT)AAgQuPRl8Ksp|&PLPT)!zo7T8wGwR9A#<~oo!nh!19np=EVI(A;Z5=QV4iPHIt{nA2k7|0k7wq!tGB5)6jQJU$~nE#i4c1|2FtIa@R$ZNzz|4+X6aPVx3b~o;<C$T1-eaGch?a&68h7K49Z|yv6C;bqz6)x}PV;w*~6q8-_@yat6{sz@>z?!gIg$H5YYg;zu8pB&;R;mG@70RJEcSNM~f+_m~#yd02a@D8*(A14^}>2WU<~OaTEpq~QB@Je?`(RT3Xw9)u@LK(Q@z8D(l8LY8x!2UBlIU{dhdCNoh%LzD^$^f->u-q#9zJwh*wO#~lc9;!maaM#s$Zl}4|R**KGUL;gXwa)o|%pZp%!ed{4ATmpDTEDaH;HZ@AvpvG)WTD!oy0-tA7-EXDl0w?QzFY=FFQgsSS1wKkPS&U=u}=PyB>CVrTeOeAi!G8MsL^}xihHbcY+^{aiXj{_c6s)OR5g}*KuwQWR#3{dV`9H@B^dJ)!*2cj&pRt^P{>9AMXAX<7!gF^L;wB0=I_gv8O+?vC%H9QNo+#??!DF;f%&2YoIba2TzY8`r)p4-q3cG`6r^2hk_4S1s(%yNT;`<FLGGaul3N5Mj%8}9>b_q(KDZ%)Nz;x7l+xupppVaS8fx(^E=;5$OLmmQae=?l{h}*+&In|hm`X)tQOOWmW!#q+L_@O~=DP+EwN^ID+H4&LsopuHv))n8Zv|ar&<W*t{?d7lq|be<eRe2c^rP{RP&nc-qSlGdU2bV5K3ltM0FTZoBFt{RpO`(9m-TDacG3_`^=1)BZ&n{r@K9eJ3ZFB39Z?PKhyvT55{h?+uHRrXGub~i4`kW_nAm0|l&*v&9pBFf3wx*5qCE=>KxQAi;b5Pv;HvZ^Z={+|g_eTf2mzop>C=hrE_AlDUW88mes(99N)Z}ZF*5QwF(*A1RRR3?fo~@~Uo=#${u3>yhfn_$?!ixIAm!YRU1*@HnvLV%DTXzVPMJSQ{_XWD+08Dr6Q)O;4hjEqzIjT871zAgL}naFy9s+^Na>KbC1m$pwYK?fg?4;bP9U>5$^}TL$1Q=2+lpum>|Ye?)}2~0R!rcVld<Ghb!O*q1*-MT&BANnpu^Vzsf*+AyUj$3fr5jPk=3viZz)uUXOMwD$p&Wa=!VjMDL*GI<(@Hq4o%y!(SJ8EunoM1@0(R`?hgy8JU}M3&1V0?1+a^){EK(Az6jIn()U&)&6WZhnDJHD!8=gdo>>p?C|3?>#dB<)$%ib{bv>sfw5a5ldw42H)!>_2{jpx?whY8mUgbSw5Szy5Xslfn$S}}AiQ)y(IP)NX1S*fkcSm<UVfd`i<6<~ZN&wqwH}w&(uM*;`C7!d|9T+cR^u%s)WvH@71ueyXIc3xY8K<RD8gm6XK!mdxxOCQK#-T!4k0!E8h+c^04NWlj?Z`8D3T4MgPem)rr|;t$G^;(o?j}JRxt*^nfi73<l{#H$jq<^K>10}1w4qd$I@TMJiBL#jF*e~XiGWOuB_z_z7(!5gNI?M|8l9!y3ZxFDR99@$$Md~s&@NoAKS1%uXWqSWiGLN&NS0*dk(xenvyr@ARZ9Mt0hC))%Gr#R5G|v@3&cm<lN67L%#Tlfn=V>y%WK#@nQkw!bot>w*M8^_y_L^HwCLB*Dp0fUGZlf^VC#@ACi*>#gfnr(S)wx1uOz5Y+Jje8CT8*2=)~%Pncd7oABYwinsn<E)S;G{MuH9{u(cpDZG`F`|Cw<;DTeJh(<pUM(JQXSRctaaiR7umx0dkUf`4E->l0aUYyLvx-u#va`seZvpd{c$-eRKx1Z6{NQT|_4J(vnQGv*nobaFSr`Vx<tbMx`pBH`bHbCDrAieb^=0v>)A07<YJoTr3L4#nCgD8{HjS(Gvx<oq3&xIwtFL%UA)0F&#vZ<Fuh6i6CE)+gz)bjT%bmjP62iNkj>ys%*+XHVraBMC#g*W>czL@HgNBk?B$HC`3U=JL1svw0$*Lg>EP=InD34qCCGP-8#wMFCU#@^HL20su0(6;z__O9xT6Hh$~Xcn<xYoBI}PP?C6Qv6%o1gS~{B$T}%h&nKf{Dp9M#B0x^GlFcbYZVa$B?sESoDITRsVpbo7pU9`aGgg_q$^3+f^EM;CWJcvgJ<(woPD9WJZy~FG1yEXhc>^FyQ_ad9aH7Zn#vWg&RcdsHV5P`-z~+HA#ohyPB)SmXzx}^|WnMH`Y~~w^9r#gH(x8(ZOAKEvQJl^(E<KgBI23KQH5NB=+j+uiCoOHR2ZJ22Ki`Rl7XwS9<%TYU`eW!Nr;WyVkxR1xwB7bJ`EUp<3lbWJGC>JP)@6x=BF(%A84nH380Xl!SSiD>gd)`sJr51_d_^@KHc$~s|AY$5Xe7#7@Po@PJqXiuNj@lj%40Y$^~}L?kybf~qU#d7Y7J@BZ5BHw8-vgznYfb;)^>dtXk36u>2s*q*Gmu@p)1D~+eO5tS@5P<LEp~{!BJQK_131N_A)lU@oht|He{g@Fm|LLPv7*?9ni@ale2SD7bbB%GN!m!)QM{MUzXQO()Wsy;t8hJL~Zau=qo_u)aLGx{Vf^<=gGn_ReW{LfK9#ZVq6i;r9m)UaJH7F@~o-Hc%$nwnZ`{LI$6i8RoS)+FQUfCYh{?rw&|z1SODlm?p~z)kASfN{eZB>*5?2r!g>oYRL`L<GJIkqO5k|){7?jR!B<nI0b!#7vArr)VU5fgkR9C)P9hhsU8;0Ah7S+>?FjFHo^T94>mj9xVu=f-01g8bbj4GOkgqE;Pio>teW@nY3ZIn<zg7Qxi?qj0Vl>?QrD3f-w<os)dnBXIH;j8imS&J|hsapgDzg*=2?w9of8K=#k(tT<V5_~z19=Puq|#WZzrDz32H75pM?tPp+n^XI#B=<uZ(jxRb0$WOf!N|{)meG@38qMtJ)#E{Gs9v~F8-=_b2{wR?rX}`wMGcD7-W}lawv>lZ2j@@20Cj#0nyq9S~knv#-!W^y$6tr{T<!G^1(x!e$IjuTF9l0(A3^}NIrQat$wg(V@{_dhdV^Z4k&T&$gjvCu!M=q6zMsJ@?XMLH8__?G<@YwGbS*oR~a;b^kd#@V6@=@b#YqMLv-6(^fj$FUfHN8)9CGn{E@t#;!gOg#!;PoKDcda=nZDx5FCLx9c<XSNrY${v=e-m#}fNcIhY_g8IVB|Gz-7LK_suGkbfIV+Fi={J(m&7yQv#sHiXMPY}tq&d`#rqyNPVP>LR3p0=Xf+37<L`x0qNlD*+)3l#~U`eIGX*Sl@z?uj9F#6V%|N%MWN#x{n&ZT-Ik2;8+DYGQ?e@c3=J^?wvsGE6_Lkg~;k;w}f%Zx9fQTIA69ViLyW*5`oQo34wb2%<8@seqHy~T}ycn2fk7;qP!gD&L%CbsDiKB&zgj7fyyXY10eJPUzdoRabcU(IPA$~&`Iml8wQ!e2@|ld+9CgxG)feR94?4fz?&P(giW0xMZo<mBM5!$y9ywml&%85sN|$RZUGJYDxhV70#0iu81Cj`k6|CLi{Q`*>J7V1c9S~=i`Zw>qJeo(npVQfK(rJ8hqnfUgq908$S?*pO4s>_bx|A~sCbom-eEOZCJD70y3`MfWH;>oIbVIg5iU7T(3$1boX^1*7-JP;Hb~`p7E<=w8B~Iz0*m4u7*u72&ysEPw9#mHk+gtpHMfxjEME~xZmOnCl-W?hjDq5<kHWm<6UM4=W(fiMi-J|UpmnAJjTHc9bv0mqRQAJ%-_x1piMhWu93hQd+kKOkd|{@?{w~dv+|1c&BAGLjw(*PHP|J5~jDdEvP=2wI3|J8${RZf+0!jj6UV{O6da|q{ZM}{7I*^bI$n*`JDSW4#97R1nUH(pA0=&GFTvK51>ywS&O~IVJoR*37SmyG@qgIknY~To?k=u5a+Ew<BybkD{jOQy0_1lfV!Zb5h_bHUPeC-kaUM@&-MTEHIR3yM&l3X{r_J9NCX3)m$7$!lUCsnEo93Y(@ONz}P{y&BeByEkB@2AelUMlH|)uF3<ns7-<#UYCai6x$%889x*#XdyeH=U0G;b#UTYWziUGzB#A{b?8(H5<<<gf&vYsbjMmAT?VO)r?PIC3dKAxO?}Wzw-M{7JbpvzR_j#Erf*<67>NfeIba+tr)2MIBhzL@MWDg!Fkx!igkFfN-&%Jy@#pc3T{gQX3H5A$Dy;dxBT8-AmF}#xG_!Iw@$K_kxXxUn1qGv4KVlKXt*zL7%q~7=q5$5LjD05lQRdx0jF2Fx2i?w5xL8T%q-Ffxio)Udq>j^5XNd`9wVaGs^~xB-0FbKZ!J`1Y&2~AnTjmU(VBYR1LZ-=RH4TGHeaTb;_SL6K>e_w+WFCBG<Lwl0H$NWlXUZf!fqD@iOMOW7{2B|q0&exa2QDWkT$p=)G|UwH_$v~7$0N#YCTwG7l_D_$q~9LmqOB-pn@0s5I}jQV+ve%-jYWzgVx?}Pd$ym^zdt?7pzAs4L`DVM2%#Mk7FjVTTbx4<q{ca>8voAF4a>vSj>LJ`ukTy;>hs9VYjy)y!KcBkF`taNd~Qf?&IE`HrGAAD|K9ia$XH?)c*#y*Flg4^LWcZk^F`N<e`MygAq=}z&|}b>I&N#9wFUy5-QwD^Cg0t3Ffw^MA9hzVG&vdJa4;rRR)g;ATFNcQp<bp4DbmkkLN*UqJOA83Y>7s+m&doJztQRTt8Z?i;Sl(LT8~!K6SP};?c3XrXW3ZcJAHacdrk^incdE@DLXT&wLF{QC^qs%&Bg1{V|$KdP#Zf%DK*)aAOKZ#<nD~X-HfK;AuR^rBb`~Vm;xDWOGv8m;Qx)(5n*6G0xQV6$rC(`S-Y(1R8xi=9sJ?9FUTeQ$9vqDJ@}f5eTjyC*v?&w$|;Z=hY(uZK3RNOQ=cJGgli4N{7ut8pC<)g^yIcE`feRMr#-spkDj2g%G|CTx_8t-zv-$oj|;>W#OvdwpIoLC+RmGvS3VteT4vWz@h&?AQd}UOd>jAUo3k6hlLH|TTC%L#QHD|82u1%Nvc!U!~0VzMunQ9znf^~^v3YWrrnCb<L02a`Iiu}u2jKn-znd^PF#@2H@<{N8t?o+0!VLo@qnjy5_$un*YQfaR0oKAM)q`?riS>hr_L!pezhEvQB<^{dR9IAm3?+vz31VLWyg_Ozd@NoT~3YUKxl!ampG5i4CMXx!O?H0>4lkQ8@ihwt;1z0qzXXC?iBQg77xI1L@$V4ud7ckXo<~YwnHBlu@(qu;uF@n;c?80@7$e@Xz4VaHGz1T{1?21uWjaZRL);my-{a%_OelF#tBA!V^IkxFCjxGp>I!*h&&^E5wV<k+%%PieFhJGCTFYz%76A-?wvR|DD)sG<#;iI7$%cHlpEdl-KO-?5Gx<P0!n%a4plliBz}e`a1&PD_kaVTbO9`8iH|`6RV0Gxu>1&zj#0R|!vhDL<TuQ%)w?9(c(aa{!{YF9tf#OT0`(QJ={XKkuaR&3s02Qs=go>T<+Ifd70E8vLos3^!UnxSh;4<go-6jb;DE=Lk+V~20&uN#1Xp4o%<tmpgC1zu_1NPSQPMc{OsPyvJfn~VzL#HA%-8c%1G+j`C?~)??_}7D=JHg`eh9Yn1sw40b1i68KnbX4!Z_l_Kz+!_?P0&N>To#drO@86>)UV<xfnt)WKZD|&)BJSMv`E9*52>JDO1iw_#qj5px@j@!+=O)0_Lt@Hs@pQmcK#uLW&`sqB&MNs<rRi9oPJ<Sm089Tko*gjm@nFw8jRyV)92$cTaj9HwMIw!==Aw!iIo`i5-^bP_!|`e#8JseWr^r04%o-<U9svUl5v@nLqa4wRwBU>dz1sJb%ZTE7h`aeK5w3+{LeOR@bf0RsL6LQPM<5>7KUcG=5k9l<|)o5t#H^ASEZo)&!Fb`&*A{qL|g#GLI)L=p>;413qBxVM_<AOSIaX&{i#CRmwh`<kDD1Lp;}S2IYFpI5Gjd9lr0b84VU4*!X9K9ztK9IgGYL!gZ3c1>JI`0ZY|~JVZeUSh>4I0U(x$+_%t@B{|JGS9(G2hR>78J-b1GQ#FIt!q#j#IFtf<H_6eb36qjl^Wb#PSPbTbvmUvp{_eg_6!=m&e>Ra?ZCa?9@J!>SCtlB<*<uFurX4iSn7mg!_?^KeNb*gn`lf6kl)&D?LC~dcx!Pe)pqC01WcfTYo5~zCRD1w^|M{j*a`ciXnbi<+tLoIy7$<ZnQp#r}1EbawW?dCHzhPw#%4zjPa)41C2O5vYMLq>EEE#&jjZphP%8^%k0f(evvPU&&pN!O1^|BDV5O~uKrl4%8;^3@fLJIt6L@m>{vg6{hh>;m9Tq|l3S531fA#8%k!W*5tGbuR70AL5cG7t|BFyxelHs!eg4l<KKA-Ojc?4INg8dR1>!t?r%mznrp$`3};V~;uoDMUQF4#%E^2tZ19lW>K-S6R=H&K$uUE=0sGEO>RMg7q)BK&2-o<<bIN0PA1(#03O^{|+g6Rl1|hQ3OxifP*f|WAr*9a4G1SAV)jp&j72P0x`cSU1!5>X=BnXMmz--4|`G+mZ{Dz%OaTuP!FtREh~t_q|=1s#Lm#Rre8l*GvQl!B8H#(I^o|k7tQD0GF}uaDQkF>-YA_|zH*NXVgbu>zBFNAW|2cP1TjqEOUCS$a_S}?{=DfZhNc%Ae`yH1VhI_4b9vx^H_^b~uysE4zh6hckOXglS_mgn$uU6LstIpk!py<OLw#ZUJ<%eM3$A<882!faSA1XK#TV+=yvLp**|m!B-dTY*Uy->5;&I$HTujFB4F;3*Fvs-TU)fy(k|Nkz;%a03GM(Fd%pmQpQfGVT%hK{??+s6?y>$xik^qM~?KOq_8B6m(F+6+2zpwUwgXlfU=8gcnMrBO;$GdWGqM9uyZ<ty{p-{%RSJiPaJN>_InoE;6yqNPLS;y5Hg6ES;usiO0$<ah3v34>K$V-tlbPchi6n=~VvI(+NAQfhr_vZc|jc7fL{KXJ*K&FLJZ1L>t=~37HFd+$ZL1C>5l`Ey^*d-y&RdYRE43$B!CfvQJg*$*^V1eTK+V!SY?R?8qIE>S)$48#)%qHC2P}w+i*rAXhmgfXWJ*1`#joMP{BUM6&G+l8(i?*b&1EauqITz0k9s5*@uDR?5bhX%ic5PAz1&C@X8-IK~ybUHwzsW(Rwxr4>8XwkwToFHD2^kg^(0O4|p&PTFT8hW`C8rOSHZ;IJxqXLO5}&{j7<GXJ`9<%|;+8cuvN=IgEWt6OYn*(@NwG277I=b`--gpM&c>TxZE&JtxViB@;6>Oz^#IHiXoqY!jSE*2cBx6+A@`-9pZJDzORf*57(cJMS7rmZ7T6mP;sLOEER%f^(}YS*#k)m!y@?*94B?fB34NdIF2~gr;Ib)HJjN2@3oehSj8z2{->hw8Rfyg?C>V@}UVbO^z<m-|My6F?m}k>HiKS^Ag?Dm{EBL!sReyOm771t9uVm#Vsjh>2)VP*nwc(<XZK=cur6!dKw|f?tyr&54#`7h(O7kJ^rG$M7-|VK=e1mlNa;pvNlFyg(38qjE0Be>B3!1||7-`=sH)~yVc0#cyBv}+uNr_beYb=uLJ)^uHftd5wdu&bFzNqq8iFm$dD%)f0*&TGQzwvknC;5@CQ3;X0j3k!#B{>OI=`2Cam%=~Q3mGpf@q_x#{*bd<)}%=u(5MgYQ*`&lL}_VR9LE;napsOjZxcWa-fI+E_!c8iTo4G*ZU0{cOgwMM5oIE1YwUDW0U+4Bwkb37RSicoynPgu>L)AB>m6?VqTCF|17N*|hm0CKgHb5prAw_x8TeP07oL<Sm0Jy1??4ClM1;~}Kq1c;tA4vb+ex*`H-H-c?G$4m<f#oHz;TejqGX)mGGt<aoNNL?gSv2Q_eE<^e~(AXic-J`i^DO_l`n-$In{t^Khx<lPnI>pg}5qbGCf$sy)7iF^wusDz{9%ECLQ{1sCtUdCAA7BE5RxT7<TW{0ew9NolC?qr266Cp7hpW>OvjoE76XiTH{Cq%aahV(52uWN!IAB<3sQv&4cBQGjNsXaL!k=ix<3H7HKVQ+qK;7z9N^2W`%I~G#50`{iB(O0`%~951__49psCOq9cN=jMGNc*%QU;-1l34(q3+Voy`h(XYr!4Br*w;3w2%M#*YUAS`>id)VzTxqmgG1crJ+Dd7yO@NM5+KNr5a(#Q)U`I&FKw^Vml7bN=gSN;Jul6FyA^WnU}MmkX+xpqY0C@~;F<HClp)5OS6jTlMHY%mKQSs`#XX(Aeruk}WFtsGq494;k(^e$!F4HhEGNPVnVkJU0%=Z}w^@MP%f3GITUh9gFz_6l|^D_40{HBV%hiqlBSJj&fs4&KUMV8=msuP;U`u*^1U1`ORGu=!Ze=MAD!)H$kC{;ZlJl<I+G}P+kBE?L)3fha1k9C4{ItCdrby0K%rT#ewEZ1hj8(6iDh1V5=_ylWf<*Y(?|N%&UsygAFKA>G5(HuT_O6L8b2?$k6gu?|p4NHwpJH<+kzEY3w$h)eWH%nQlDY<BoU5CAB{CnKEmrw4dFxj2wY5aQ6F@-V9z%ADQIa))~3mwRjRmZ@4Qa4ylY*&gCgKp^4VL)&j$%!Y^GC0M~O=qT_52i3yxQ?<elfAV1lNw&N&15&q5LO-2j(<)a)%vF&@(pO;y9c&+@KqdOKGrGQ5^xJLrHu*IQ!R@1t~UMFSZL*7<6yrFa5Ah^<XZQvkpV|!Tb%Wr3BfVI;i_TWxCN3y2fjkV@G2dZ(F&Aya^#qcZBs`Z|yA>cU=3OQ<Mc00+eXM~h8WqG8HFz^SJn33rY2#(33H$sS>TqXN*CLW_VYO1r35xO!Cd93bU%(utl#fn=vd(@d6d-3Uz^5bcV?MTwZ$X(9|7R?8f`VI7Yw3|<gg%xHW=|-@L99WlM(pmK(;#*?np@8uK5Ch$PCw)SAg=n_YCD9B_4f?#{rxT+rE;vK-1Oe(fjgMu)4F0)fYRVWdGtiyno)%mKQ~!{Fk^Ep@+v<16F=Z3YtU7@biBLt$3Kq-TMRQALmIZ^y&l8EF%{yi4YOtOOKmz;6`M2;aQ-8=DDor8{Bt=l^XgZVY1ElXQAj_9rA{%5Rxw4m=G3Q`PhbyLe#H8**KE*PL4S%k2zqm+NRkV|CLu&1)#^7CCV<-ovzCWIMdae9nLh6~y-A?{RHHS`^E$v=KVtNk6<J{bjV*MDT3NYLMzX%<%0QGka>YE+n6x_7_pMl3n>r=`!mp;n-f92eSZt?m{dwYnOX+AiUAJVu2+Tl(Non`P2B+|AHJqMi$;Gx&1ow26=N(FuwCKZXP5vxs!4lUUNz!56X2EqpSuP`kfXWMK6jk!4}A0x6}4i*df^=9+z)}((`q5T)|%L@sM!T~L3pqX*<KE2iPgkZjE01DbftI$0l<N`?cjDiRoXy8ausdUsycu%IJN8{%(H&y_CvWnsZLEH8_I~t{#030q9{55KD&gMcNt^^|#{2V+ry+Y^TcYJYoDP93?stO2XR8mI8hDXuP1|4`V5d6c!g{W`l+ZqHBouR@j;)(EAuE{J4mQfS*s93pF%06TN)f&SX4RzGZt^Q8gf?^ty?wVrS3&KWfn_aCb^`k%3gAv|38QKqfC^DeZ3R&3V9cu9L1=YQowMNkZ_@=W3FWkP8ILET$%Yoj*MBDQKrD!f2b^zd#!kgwQA#!jmSKnVD0$8=HhSzk24D0O-$MTZFo!?fg+`(rmuWI9`(<i%dvT-Q~_lROn=(7Wkf7KtAWdZs1`8ebmclOr=2X{O_YWAHTg?)rRd$&VCV|{*@@GFJ+|3mzx4UbB3rnHPq0dOYS4gSnQh_UVvAx`@AI{uBG=y6m6Pj1Q~4Qpt~lZy{)1jzEW(`K*Q0{P>@$V{lWPm<akl^cbMwWv2ALp|3?y{=GqXUIr%H`JEs)!RcGR9<(!A9aj0u5%eWp$g+Nh=mKD5bGa2p{D^;g`-x+5P-6;^TYQ(8eK16U%x96WDN_AdL&<vfso_FGmGJ*rVvx3@8E2fi^1Nh)=FmBqD%IVQ)0c*^v74t6O|uXi6#9QOs};u`R!8^$5iG(MO!9<xFu?*wnAkD`F1IjqDdi($UD}czMyKRB050O@L`*HCyKuhmg?zvB*mzHu`t<A@uDNH>JDNnGv(<9pFfkiFNz550}oWDzGen%ql@6wm$v+QJI22Bxslx#O7!;7_u!o)kVZ3${>W%F8Oa9OA73!Ii7K*Mvwj5>8gKbGrWEP{!_ySoA5}Wvc|xZq`_dhS15%|qsjhw_n?Zp~2J9ojKE(u}d;$?fiR1mjj@E#AT^4jg9!Tr2``<raO;{vey8*xFRo<C;PI$zCyw`FDI)$M-_=?)uRXo@<fbC`I*mC)K9rD0pxCx)eX&6gy0MB&He8>)I&9es&`sLd0*3%M2{dDI}w8c1$lk&*1`NE*BAaMvgC<Rwu9QS{gQxc3pco~3W+FWVxLJT>VQg;MndVTtqYW{+|caoW|2NpU#jJ%2<Hg5(Zi+qt4nK5CQ|1rYtYPYTm))JFwVdlAT!6B1BuLXa1?|~@cfr<Q~mkwvb3L}UJE+CB<D=7RC0M;6y=`O^9ZrguYC7WCl>@djR3jkLQUM`>*j?Ytyu=J#P91U0yla1Y=eQ4}oy6{YtBwm*IZUQQ*N#fw@e?s{o52KY|A^*~tQSwZea&l1;1RA-UV>;M3WMw6VG(vBLn$2w3lJGem6f{mATsU;$2Iw-K=aQ)qnEp-T5Uz0q(WhzEg6ecx%T<b;y>um*>m-ca2?^PXnNETtp)~f!!a?8>UB7~?=I7XCAQgD;DR-QsaRkIH%#72Ai)X-i+2cflq8qW!0p(@5Xs;kYnxZWH5n|f@KVcB*y+APglx-JjD_fGJ#Y0^utL9j-eSO=v?<?hUl`ltITmj0|LyYTy&i6A@7vu0ix%pgVEDB0U_>#7%@Q3}0uSp$~H=69=m<?GnOYub<CsQZftcuw(>q9ZRsLOOI^7g2RhrrV}PrL{?*F4)pku&@Mi6SS?Z}h<E#uaJ(CgL7amjWkmk*;Q_;hR>C6sRO<^;J+99K@sml;o%^lpirxD3o{K-dI)a{)N9pU=!@Il=$QWh#tO3h%9wsF8bc;xtCDt`ZaP%&3W5*q6{u3KT`@)=CeRwk+1Man4@kH6UDq`t7vHAvq>t;?QzmfRHEP~9_J#(8>t_f4^Bg1TpD4}u!8D*IFLcE2q}=zT#QoZp(p?>h8bagkehy_R3$?Sa@kTB6VR3u$Xk$ExWvK@M=v@6<~wi$>>G?1^74u16NCMLeB@s(&%26%4ECG$Kda?8>|F|{2^xaey0CjZ!^C1SdIORfr4FD0E3@2=B;N9vOBPS9N3x}={HRQtY%0l0VrZt9G^ov$njf2oaUK4whEwPZBtf-?_-7wt;Fn|Vz^9S0ISt<JuO@6-4w*t(!J*o<u%^nOGTpT#){=>)*y$ff?BUd{^zgU?!)e}?;IzvO|80R-YEa)}sBH#E_MaJh!LrZ4&CtCQ(7jX2NLmxX_a!B8BK9pg{-)PlXdrWbbn?W3qh9<|B`H30)c7Be7Jm0Nc^c}TVrx=(HX%ky3DqFc)6JkVYmul~2nYCB8N}OaGWbJj$p^9=V$BK1MTBJbEk#{RglhA3y+7X+b90G|m0OMvXxz^e*WHR*T08An{nG|eRpdN6i^bl&8lv~1Nd=b^!jOVO_19xQ*Oz=rFc7NSeGLUBJs1ZA<-+Pzf4>B&IM*KRQ-6RDbE_v;51s0A>hzjYoR-J$+#crevjyx~EneVlM3@7MxKP?J2;2znHeEhhZDH`c?Cz=ho{V`vZJ~*jC`<Y`rzAn*HAfdwa`iCdpS7`)uhz*Mn}QQFyjw-;=yXqfYMq>@h7lj0Al3v6#LgW#0l^*8GE))6o#M*vyD~GV?`6ZoL7MAqaX~5NgoFzZpQr>hATB*wRJj&(y)^Nem4U`;7ACV6?zaJ(wO9C*p_WM{GW+8W%g<sPhHyySzK8M~7-*}(BSK@B64lgx$iX<Lc1HhF3B_;V%awqt+zZ?3>aA%l|6_D{UjW1RSX))Y8OTY+3&L3nTj?E7u8Ql4-w0k7??oC<*m3p*iY9}EdZUe6eS|)D43ICy;OSJAx>tbtT7;Zo;$t^OGk}aSRQ9lwipOZ~(4Mvv6Nt@B2-ljMaahG!<7cPNvT<YMG`r?U%4ABIK^!{X-M%tXC8Qd<gwu}SCq#4a6Sxr9W4eDSFc`?InzKbm8Buh!W=%i-ngTu<M%HF&5hYkye3FX5SeiXOg1P4>td&9dVm=o~0}F0$eIJauYQS)o(I9tVJ?9l&>#SXt(?@Pe11AscXu8n|{_o5}yTp_lQl5+wQU7p9+;zwT19=)HX}!dvl}vyH8cJ5am+VlYK`cwi1{=_`M9Ey9lA@DOH|045W3bY9@wMjm2wjMR|Fudn*E9s+(~mSK->M!et@Ku$aWloaAVr6A)R}V9zg|Vw7{tU7;J`lL7(~n57{t0hd<Nm+_?uj=O%v_tr;rScEy$N7uD@hD2C1UN8z_nS9lF<>cM_?ADZV0uh$Gi#LE1YA09f>|qi_-~K*Vtkk?_r51U_3w%koHPKW={Zb0QLB7#g7vt#hM}#Yc8?*f&q+=04GtvD^bGS+>zHAxRsBcsvg#An+4jsHk9dB#fUKrshnoH;4e5Z8T_WI#ehYIH{TPeD#1XFlBZ(bAd#NiA6I`m}8zs@TE=ib0qOMAv@Cc3w|0xGcq(?lHwV_)E>Q6gq<i{p|98yEv=J}yn^3si}JG7%b09oL0Oa`P}XBfirAdsu~zIYt4&)u^Y=LJfn}m{qQK#>2tY!c6KumXi3|T~Am6qFW8-38j`#QIY2^AvC~r&~?k6}QELajWS-I8l2#jeg)IXk+{K+6pN{ma?gs{*iB=lq~l;~vqk!I9h_pg!(xe{RqGI(%#Dgz)?NRXlrf$LE5#jeC^M+=E{F+}GshAlk<XEa8Te?!P~^oov=%%uBnwhadqMoH<(!mwySoPy47QN&jRwxC91%%HUf=W%alc2t6d1D`{O`1T2|S4&AUn<*e+y$|y28q}<V>Wf|0Zk3kb3a~Wxp4lWJpRY<R%3mFznTqwb)&!qU)#v)Z7MW$RRTvsRi!pd9aoJPFZNzux9$h-p&r7D_r}+y%lropOE*OeId>PZ>hDsFb1?UbQpib~?lHc(wT5o1sXkWe`b07L9^xV<^?s$E!E02s185L^7B^dOKmqNI(6C^7D_lDq7Ek`aCT5K@A$@ENDbw@FM7s?AX9qr;@3Zp4<1$Q72DzL&JJg3L-8+Wu6Gy$05nm&Fi;Zpv|hmEkoaOsm<dj&1DtWFofEiH^8`&om|f!&dYykG#droNG9iv28s05T_gR*q}Oefu4NtjV5BURE5Lv-`F^!?rrsHWiPZ6y83EKtxIHB+{DysHmaW%(fhg4B4U>9H@6?XC!q~<WW;MQIujUhN9MigO`R<Tf7Z7eNo@La@@5Sl_&@$RV2ZNB9;oT%in8Rd!9ENzvncz9XYX`h6E3s9%g#XkC+y4-q5=74|G($zy7~^^HtY%GC}chhZlPbVT_qj-Lhg-FyQ`=Sn9C1{_Z=cgJfhg4-F&2X9z+g$Ej#58ikxbPLJL@-wu$^G8T+M$__zk17x7_%LII691J<!W*5(wh*MBQ>0Vta4l4nM^e;*_#@cwEOqE33K#>tWw5PO=MqmhWNNXF-+r^TyEF~;POOoyT=p6`RYNc~PqSR;GID){y0yMv5p`fE~bcCsy3=sK8E5xn@>ShgM>!?Ixal@)5&YYM{0Tn3_1swhykGrsZ{zIglxy@Jx1`#IN!xYi+TjutJPto6x!L)rG%&8BHwQY42q@NQ)q_YP|cK(dTw%!y$sY@Vq8SYv!Es62PEgs_*meww);=-zFB5Ey_HxT;r3^`ZfASppW_HGh0FpVjYyJc@l8HF<i`vIMhI;gQprb?YUP9>M;TIHvaRTjAAnr#dR&kAEiiuGYT=`nKBDU{5HWie!w3jDTOqmBGhPc|(8VJxfqt>bgX@{yaR?27~lV#kpOM3CQR=$QIXEksFSM5Xvi3mz8~u%X2p|5&8fB+1s2d>Ly~dfMTZsA}?5pm%{r#xdo9B!OuYtPnN=VjPinm`^qdVYbW2VL*(SRx+58GO6i_iUXO&PesTGnubdef>KfX8CJAVqn}g3=#H=f-t>U9K*4Q}$ak(9KCxU{TNOUu?ZE_Uy{4t{0^lR^N#VzOro~EH@$6MSg|uQRMSFKLc=c~1;G;drp@A|5_S+a@=nsF>0hu|6`CBt{704#2)JeJ7J;J6Fn*@5LV4cHFf~cXpnX!w!;rXuPV+0O0t->q(069+}nKH@7IArZpQJsdkSK}oH{8n={*B1_08*9Pnn64f%*`kK&9iMh>oO6Rz_GS<wi!ozyVGEvgKt*HT6|OKq|8BF~TQ5AomJM<W90uONma$vAMn06M<zwjJy<#1Q@hj65@snK{No!ScZJ#1?J&VXpWSVK1&Sd>`&P1)ts#RoLrlW;g;_qwHE!C?_bHvj><qWu*9wPDVYTz14;{Oa_5wyg2uW1)sUSfXG&g((!2u_`EV7l#hU5JH-wx;SH&<Zv%<{>-&Oz3WEic*In0_fwVf=y-HKO8<a9NtPOr8LZ^pD93F33f#s{G7;hc$+!`S!({I8)yvk6-$~>diPB$C4F9<Q7v{Ee;U|c#Hy~QIyeMr`gK%rLIxEB;XbNDSaa~&=Vx6?4N>y-E6R$O9FLh3NQUlLHhUl*IilzSGtGRZ^OT93jyQ{4L70}jnMJSB9ZKZ7AP)wzWO^`Slg)zuG402JpK(j8&>dak6o5q#4Bh(jB74@km*5VHOc`0fkk_<{*(Rgpr%Q;NxpBRbGo_-8&O(jxMnZ;q^zB-NCio~Y*2=k2-xtB9eq{+=usWy*vpf1SbV7bcZjk_|Q(}u6a@?M^>v5&!*aJ&0yM>*OWl}-V0HoKshb9pwVLYE>K|lwua4iKaeq)u1J;z~t3lV9z6Vwb)pOXB=lTazZhw+&7x-m)~U<l4x47zjS7BYgeE0`4F87-o42z~UkHfO*~W&{Lm4mD}FVGP$xm*N5zFd@l2&T%m*CXpf<-6LK|B`4PTO+zdWpQ=2K9+#r&GJkr387AD9OhPZ$9|9QHFu1WXC9mF3*mW18FtN$S5XhfjeTV@Ebd)V4bOop>rh#T<!O`KAhzRB~_X%Ui2<;Svb3)-S5T6$V02GlV;=VAYL2E0yk2+ba+o4e#B%l+{&R&JdcQ$TryrH7}Ikz3(Pk@NC2D4htPkbq)MWFVc^C$>_q!&(D_&PPl^9<_%oFQFhgUj{hC2^L)acsn*$$Pf@#0O_1E9=O+L6OS<LAt{f<(7cjyGY(0#Cu{U0WNntH$+aEBG)ji8N4zBBxTVUm=b9!5j~0OtAT-z6Wm~G-LxiyDp`{*hxd^<8}?IS+CVWFUN*H82m()PGRnr@f2De~dyI5hia=+SX0Tms#{|lhrv4T9SnTO7)#^9JF@IMZmX%<F(_zZ4MH4x}&?o>+TJY9cYoQ3Xl?OyV!&cE(p*rP;yT0uaoA4f6PGf39W%wXEqsGSx+)(&#0c_Yb4JZs-DS-lEHnKp0rHB;VI`-Sv+B&cY_#+59p2PWo1q^pISTIXeVG2#A8weqy=PZ5Hp*O}vE@PSn@Hc@6$@+yo^X%Y)F0?#(SyNY@gt)iy)}RnFNdr6k=AQ`EHENU6fUo9nJrowhl~`RU#}@pIzyAxvwbZM$$}S#r+zKC0Lt5APF6Lv{Swn){d#V)=FXBC5%c;^MQEE5fQV+*`v=h+8vP@AvWesFGImGkiNL^lwpztd21dzW>Q<~p64wos&a16#t3vg92aGZ`1_pf!wp6K*3R}|fEmi#7!6ejHl7kI>HcwN^9ZlZ0W+5IT$yO_B&%5EL_oM}K7k23mZkXyu*p9k7#@325p^P9a;zwJCkO3MH|-PK0(<?;U+!C-^8M3C98VNu*Do%y%VnR@~wN%cd{we{Rsp*oyHNNmbYSSYM;-bBO16aCr?Y!NF3A6~PGQ)D{zxHp~z*PUVz*ci~aZ^c-TKxWGDgdNXlW?~M(F?yPuW3t+&gXF8ASYfS$qjP;5y9V4qmZ_-A!mrRFuHBwE7HQ@L37OH$e6ON=i-qWO8ARz^9|`o%iZ1GOt|6(UW6l(_$Zv59&K+O}^$L`1YC!h-WHU%zgrelfCELJT*+f==vI=4*>}N5pBD)WVTm?gSjFf{Rfbu~^5Sv0y94Ehnd8z%MC!Ai9)+2p!`m>g1Cw#g{E+N1>W|g8!%AG|zU&&!eOE}auuUfQHZ(9+11dLYzP(~+$tS58DJ=Lgpec=fK5-{Be)g{QBRotObFgYkBGuMeg|Ll6$1Fqu^P)eSMkHqk5zxkU{otHfL<YF49<!fLnn62IKt%pJjvR4kkjw^EM9RkK(ek)0Qo6XH{h5>!FlWv{l@6>g-SVSuLVvp$YOH#<dRI^|V3Xor56z$#@5C-e9`T~_#sM9=uJECb=*Gk(2=#4A&FL@0@CiW2W8_=U|7{y5bzG2qkE`L+E;}H}!joN%f;D{MBAJw$Sp~?dpVwjYQH0cTFP`FFU-*lIQr=;dYU<DZeUYG&IPL8bl)ehA{t<Ylyj3-G0LJ`YBM+^-&EdadqH~EGOYlw`}8)scM9H{9p`g2-Tto838wn#h$`N-_VL(LgkN8i_M3$Qkj=b#!LHfLF%d`gCBn7$AnmOUW?;70ta-y$b)S&}~6h*|M%kLOqPSF>c_s~;(%@!p}oJPrmgHF+0SbA$lE8)qz|i}1xxsBk9%12DMFg&2X(gE6$9waG*Uu!iTs#!1oDKIJJkJtq@?VepsLq#W8cbsl9e?QI^%o%N3Rj=K?^vV&v>$6cfFI>AsB)+njFyyq&UW$2Nk#6CKTn-Q!)rmQ%6AN~?cA5ckn{kx*BE#eKKy8Ux5aXi^PLopuXeOL`drW7(1X@?AxW67QYeeCfBUPapaw{{Gh;LtFmkADR;X%V0+(dA<Pieb%I=2aQpUG=#krj=+@<CYC@uD9x@Ep%29;%zGu{?@s-^fBg5gT7IWhv(?p&5l=eDr6x84!pV(H~M%8(-DADxFe5{1_keGrK7HLHDc7Qn*ITv=pHr&<F2z-yp1q)jTP?{Rw=_~|BaZ5jxme2O|>PB#w_b>G{M~+k9Yz*YL88eWJNWXi$%-(+4q!bNDw5*1^oUg>cBLJvl)at*N{UHLwG}ka7Mt&r-tBkgrNsO9XrCHqec#uV{Dp2&_La5>ilYltZ*wSg_L4hEM!*nCFODZK+yrGIYY}8%0oqvrq2eooosU`8$R+Q^M_U+phyz^0s8&!b8L9O_fhQ+0!Zb(=VCIZh(uPugYYSpJr%lkuNryY7udx<v$-kG5*~<BGyUPL?28d?3ZmcdxJZc$)j_Mnv}<Of>J{i;lXDxqT@?!DWQ5;L!x(qL2c_<@6tk<F0UuG`$J2u*vh*4QM4(CB!ys}@X*n4@6$h@foe22vA(OB)CQgYpc1Vl8J=`tHP!qk<{M$yYpPjGM8p*QoCQ3+go!(;rmyLy~nQ-LvYxJ{q!i*c=^L?wN6z)*$!_q>x5==2OSH*FAB@fUV&GycqJ52w5(BB}ilD6D}GbD+hwxY0FQbHLA)McEy;P67;D}#46K5qH<m@^0Gim)1M{~2AjknTP>-B^3=v!peSL5|gc&vLDIb^V)RT{K-07C9~lZ?x*KDmsZTN~(z(=Jq5MqwGxp3O{4nZXx@LEHgD8zRNsq!Ij(WjFNpIJ@JE9x1A4u_O^EpgsyFB{sw{;Ni7pL7<_!AT_xIzaV^cB_cB6ZF-d^Qml$+bRsD<9BfmDvUS<;S0k=YZ8ZEE@Y6bwI?q%*H10lFi1YNmlYW|}{tZe_+zS(QRiOJU|hY<_o2}Q>zwgH1jUYy1Z{cms~`2<_p+RKZZofZk6!K+HAK?0L1pI{T#i&*ZQl`c6iX`{<u`YCQ&bNCWBf(zog!He2AF!ReF2@e@aUS&X{G&;_~DCbuvS;M<n#3HYp=s1Pa|1gCOQ4`;Y<6@j$s3A<48%OlTnvih)GPFh8N=l-Sx`IJ3n=wbwSa5yNA?iX5oGKvaRXW&BIs#&gT;c4P{uQcNxmq-V6q+O#4#hmLa;F+NJ)y(!od&{mwS}k)RT}>#D`cnZ0VUJ;&mueTf=$xud~2Z`e)7%QU16Dt^JD~3W)IT*9d`)`yyfEsq-0m78|mmrYKJWOv+s@@;L$}|r(06Gm}SX98GDsfanF)+v(8qw1hD$}SPZJ43E^(V2>MBCd9I*e&w?XH<(C#1LMXpD4iss$sv9X%9r9|hhYvvRSO>!pXaz$`WOEa5fO|y9tMhn}qD>y!p_aTx5IGi?EtWcbN;#;5#>ZcldQart#?3ct>b*3)Yvbk+mDZ?Mfp&R~ft`f<GA52`nmh7T;dl)p4QZd={jsv_o|6PkIk+U;+00ETM~zCf=Ym8=6^KFA)iDu8_GwS6eQelXd^csl!l{0ktZQPY*;ae@A91U;A+eH~3h()+v@H|sWyc}6(7K?gz+OF81<-afvxlpSHJwmghwPmwl-dAZ*!4!tHb$bQHxQzx9XKq<yJ_I%fPUf&o}M*elGi0`V_!;nTM`patqC~OQ;;iphONC($t+u{_C_Tr1IOQ^{!ux?XTt&E^`FHP6{{4G%J4EHV;I9jM<h{gv4B8$nPGp@AfGBP7}`V!(~|IJ*ETZg84T5B<{3psbQ){Q808C=2H}<lc-cu|qdwi1foCt~;tbkR&jhchN>~|18vTe;#0~{C9U%;Dg2-XdhquA~S&a%s(~1wK7AGWJKvSI8rimMi;VAy&IooTy{bCe8L2(Ktkrquy;zE7ZQRBv!qcq(4+5n<08m6`bjkkQ^AxyF>dd_Ps2FP#nN7I9@;s0{iqPSUanJsdeRZXwyKw#u>8;khUtKVmZjjJ1j91_|+0=>$SqLuZ0K8Ld?#&|w%J02+)WLS*3&{u^P61Wwb1oN?3L^#3XCp#XGn`nKrH0a59x-^u20+2wf_wkVPx+TuF{c(7^L@KdRWp*(+;2%cW6?l>xn(3=7!r@Blfw<%7F0Z?2>mV2^;w8-bXyfgWk)U?jj}?^{8Irbam?e^KmN|fKdYC|%35m?ijcW;g;-$-;QdGp&+B{0~;tcQqqaHY|*@TecYE)1u?$C5Jcrojszc&E2zQ4zRLk05UYFk6{pSMjqIjd+XCR|92YRYBdlbWhjGD>1+U??vrU8A7p76lR~AdD$6w6m6BwfFD0_mxNR8M>OP0IBV;pa+5`VU9c9-vjpd+8hjp-Rqh}Gt3f~gAok-i9}0WRX5YPqpjrRFj@?~mESOWl(6hf@3BYNzy)#;kI(SyHqIoqn!;Opb2YX-tG+JTc?LZSrV2sQr$KwG8y;Y=IqKn1JT<#0YI%xDt+pzsX4Xk;N#{X^#f)YDMLgOS5waMTpSNRjb2&$=TCqS5W%}!i=QjArJ$kMAABS!kcx)T3_lusTkG>fnolO}R6I9@mL2Q+~=QFlU0Qxc$1Z}b|Ti*meRl^TGe=l<0Ah<k8eJ65QjMe*8b*cRYUv5N7U)NTNL3I&81mIy~&O7uX3u&`*1154lWf)m?L?6B_4w3X^H3Z{Qhv?^v(nugPFN2)*h6KuXaQ90~38G)bzmfCZH-^@A<(=*2`Y%lzPylG!dB2?s-hb6JbJc%uX*HWu$>{*F*S*kFRx}U*<RMITr1@@A;r%B_u2dx~0^BI}rAC<;cUBQba8@iCRN%MvZk)$R8faQiTX;UMB&N4or>S{RI}F<j$la|&0EN{q$V~H<9qG&Xbhc2aoF=?aNIJfPO$-RT%za0A{&Zv4XRyC=IdrqdZn3{yDU`6X_9O}(gb)NsupBU9@d;@!K5{51iXy^22DwH`B6n)S4p1tQu*Vg=pkNW1!&*3LLlHOwd=k|O8_eo6SZ2Wg+UL94@p7)#rVL-=!f*xdnh}z9J)R{hxFP`GaplFG%~rr}5aJWY#P4obDrXD|WtTO6#G0s>Xl5KIjPkyrHDPhD(z0U~efP`Kgi|RobtBwp2&xqs8R_^Ry($yg=++)F%K`$v#A4XQWOfEI6{5`Y?R}G>(f*G`vjEM7PcQ(|zCp|hvW1>GU|4wQ;o+)OVSg*`!LsYCvNJI$1Y>I^DHs(^=Q9G?ZdtWt*@(H;Xwqn8Z(BZwOJ(;Y23HZ11p|2Wu?U<1Vb8a2*j+tdx)SB?ug3tI%M5=E#K#WqiSN+X1O_UbP;T>NXDd0}XyNsM$l%XfL}I(RzVK>JDvE0~`S_iNu_u``vw~aAkN`T^eP)ZsW@1W(MZbLe9y5jFaLc1jOU^BG)Ji31;CJD_bpt`{yC+-r1!9iQ*c12awPF@p9)-V7ob0q|Jc7~BuH%ixptQV3VnR=faO%s<Y8BQqb7&_lHh;!AVC|?2I-uj6>doD^?&>sp3%S6x#xjRRxwK_o#J3vL&)e(h6~CF-fm1-%yQ@JTq1h5ShfHjs7<Y0EA8Z)-T7zluuTYfjVJEH)KQ<1uB;IX+3tap&T=y@V1`-mErueyHKmc>44C1Ed0ikA86}2_NWyZynoxh<%-ejsPVviDUM}r)UfDA}^GbA(cl0t0o5VS#O#1|&Sm0XErnou}=8yhcDY}n53OKor#d=u7d-aY{Bobdt2jK_r}(iI4y5v>CfxJn_X@=nTjR!sTOzA6URh~v+;98G3jEz@1`bg`{VzJPH)Ak@tQX<hGS0<prlqpLJb=0#$GrwiJMZOL?d-HjZY)%E{51(=ZA`8L&h$$sKM{#>){L4i)%RFT@Up*CefzR}|D#Z?%Z)eIHh7x}~~VFA5XTAvn^V8tEl<w{8~P)=9Bp&|YgbU`HU!f;V+YQS7a3;u)YdlS<{O<klaDLEF-y`j<9=}0(NT_qiQ3c=fLDR2O`DVxdpL@<}+t@ZxG8vtA=xB<)I;$l{xo!FPBuj@lK&~-Frz_td~jOJYuQedtiJFV%iVhI=hawku6q_D2hwWdFoO0oxryiC8YoYfH}S4jV8im#WkoN$x-0AfAxfY2es;A#Je(zW%Zm(st?UY8tUuFe)P*Ml$j{%}J~cu+V&?i7SoeHVpE;tAWS17cenN{gL2;IpM4zfY=S9meI){oFy7lqYim_d|_g0XtE%1fV;ak8iufNQRkY3JZ&tk3^3a6D}jbO`b62f+hj8b~QG=x;y_bL6QKt5omh3Vt~ve>S@a);(Na`^XQr=|ISi-OO7*QQYRLD83WLz&!HG{Cj@*2GK)TAn*kf3J~17@Z~=DUY)M%1!*)#|^+}$R2(G~qE+DLoSCO(M)v55lqB<@_GlLeP*BWATGSZ-%t*M4Z$R*I!MqNQ0LicGOg#JQZ{qDq#hp=;BWhV%=&uS`<RgqS1je?{x;u_LFX!r-y#nsGEco1{*D!mO3YUQ89-!NG#jix%nD`Sr`>GB@sf$7feImE12BcZS29>84ao;+4PV1X?v0&qcKtzQp4j7b;XX74@Pc^WL^qP-`Ex^nVxt&a-*yofZ|3x^C?()2z~6G#X)n2+SkYefNsG$29Q&NKbcTksgJ^}?5`F;KhEeU^ESwE?!cG0D@oPToOP$AB!S*YjZcqclzO+Vz!P_ha{ffMSHkdY9)7U_2B!Ah-a`yF`^gLzT5;5}|XhY)}!Y(t1UILcn#7F(0a)xyK(~&@$l2)hhuXs=NIOGsonL?i_wsVxS=a&u($0BJS_G&E(ZNMYs4X3xxKM$pHEfNIM_?A;UUK&2k^KfvLj5uw<}{U8TN`Vx!!t0;PCZK;+m19Gmr@@0pr*6apKdJKLgn_@Tyyd9j6*D`i2}vd%WhN?JW}tiAGcrO&KkFk`MwtAVBXkCy*e>E+WZd}*inN90tb>X-q7P^hTh1*ROZk_gCDY1Y3tmzbIeeGNGwIaxb+4Vo`%*?Nd!R`_`Cudw|yM-0((PjqesjX1I1)VUGtU|C~2b3rIe;1eA4dXq8<O3N#Vwo8&-GuK!@QM=WkP~;<~u9DkS)LCf99vmYvR$0PV`EfTI-6!srwMK5#B3jSCXA{!rKkt<INcFmggo#Q5D#9M-{!W0eecrQ)Ah6`@DxTsMb4zX4`@G1Af2r@=(`|nx914KR-$A_l(!oyxps{NyILOcYSIU5;Lt(6~65CK{$&r#xr36+1oV|5QQLoi{Ggap1j`$_Zn-DFT+dT4xpB{SXEV-HFV(&55C&jy#;j?674gL=bAp`bbxG)i}ejMnpAu;OkMH=7_4b&(@R#BpY$P3opCJC>MxFC2S1TSsasslI+MFtKIW)0&5oWp}Ed|FtB0I3WAp`v~wszcw~Qw}NyJ{xbx61;L8;-`vi(r6G!#``O?BSCNBQCmzNCdS~<WQ<Zi2*+00SwF=<i1TlCdwK*SpZyU+nY5Lg+<dq9pT;=0Km3pUy+vI(0q(sz#+{sAmT7v}#X1(Vj5^>Vqj3v6AtQUQw1C?V)ZzhOCud%Cxb2xN+1P|NU9E(4JIZyN5x=iE@CCxw3FKKE5t*<;`LgsB;6~*4c{syWH&FKOK9!`WwY2OJ{1<_qV~rE8Uc=h3M3Ebd3!HWgAvOgLG#n(nmtm_;0uSMq{%`Wh;8?XSf0*&#WFf`s-*xN(X%t34vknA;$d6~6r1MY;cunS*$6-}b=#Y1P0z`6B=}r2_F()9h5nYC5XnGU)^rBroqRsG0ik3eoK_pv{HEd%dh&Tt_^_O*z@ZXMKX5VTp%ycgcR%0-Y8^HIP#QVNi#L=1xOnEqS2#OyE%cDn`Jgfqr5s>X5UwqVA!)P`lN+*N|R{1x0+evamu`PXn7Y-d=DIZWck<7A)=mTx`0c3u?QfTqH-GaSmtdDaiK@Nkptu-tMaR{CV-W&yM-OWI0j_4BStx!zN4;H?i(6ms>gx5eC7Zfv=zpPTP(+w>)5y^^tlXJzW0P!fP(QAU45#p;{REohAGaF1$!oOx=t3e*QP3uYs-Xg1hnbRt_I^q@Fqv3w0!)gf4ftcBh&7Zv}MSww?u|wklN(GFUif7UFlQZ**53#6_so#rGnQ(#iff<48Gz_XCT>`{%A0APFr96BbeB7%aLRST2LT`&eN1!Rqi=eIeCUX+3j^B@|>_=*Mlw63Hj`N?Ij5EW!lp?#du^u@S2XWilPFeR+8J;I7vIG_WhYGhnF&R|@>@!%^5RBbtl6{*QraMYU{*V(NZ)4csOh!=hggakJ1OE&JzQ{@8UURpblQ1O9>_EzgS9R{9wqnvSr^iC8nt|oy!vr%lezTiU*jTH<I6w%N5#6E2FC%FJj>iALvMrsWhDq9AiQPBeZI?P7NIFRQB~hK_G$Ptug0Om#PSQ*zt<a5<GyB8kqE~=CK2}9ZjTGm0Ms6nj=0}Ia--{__M8E1pO?1NM068$=6s2D7K?Af0d<EW4inO<RQAkH|2bLFnCsawsP&~?N3N9&le$C5OOHH!7FaMzf2QuU}fcBP&Dl(1lMAA6}j?_7hK67UX*s0xiBnhy`^iEu|K3pv2i#qy8^Ylz-OmmvKX*Xv=zHmr7_9jdB&y0Ns8^~j$0f%CUv+^2No{4sCy+p)TPwbu{76)90q|B|-L86O$(wgQ?{Dr{ulUf7Liql_Onn@IX)L~<H@IhLIvjUI^L)<0HGQJ45XB@9xf0=0kQGN;{Z@ZEU>J*_H_$_iXN!8EYy<OT^99r`k=t*uQahRIV>NxWLZ!n$JXm4d#52~qpWA%j&OKR$<fnQ8Dl;V9gO=d#4kSpt~<Q^c9j8eBX<7Pn+RN=%IS{Um-OQFY|wk|0{XgkDCzjI099J>rdrVL{7wh3m}p=;&2@{8wLoT9<y`n7TiM0wQPP{Ps(0|KFTk6df<Bc*6s;UYo(LSF9C^=15s_G2)*I-_>Egj!z|5LGShS~+LFr|#d|Cm2F91`hrbZwSjS4YIg^>qibWgtl#Pol%ts`RJNz>;-Al+Ty4F<f97X%-&pFhP?{w8fi%URhgB=!M>P6k~~OY4-9SRycb8nx<kB+V_SM}691)Ycv-pr2pTNe+`V6<PuaG+A^oxL;(>@h=87>(`9dE=&iJz+KYA^QVON;-u0l+Kpmycbb3-}jdj;wv&=hy<Zd3RXt?vYNkwu)X$_GTH?hBxp6R0-73_uOm&2%w@QDq$9wFh@@41=T+Wst!cW?g}m1NT<2db?)dWTgdWUpFj1kw+PHU|+rfZSD{+bF{U`Fhpg=GVNa9<u$0mCXHeis;OP<@<Ohj$BuxiT%C46BCe<Om5oeRL$o!#?&qyB3g!t0q-Z@Q=0Xk$&~ZR#reO<7moB0eVuc)x(yrP8SP9^n02RSyVPSiH01;TA7^v~_>FG}O;qU%;T!Ifb^qP5HiBO}68d_j&(6$ips{9Q+S!q#zHymeMRZu^)R|_fhX~~%rSAh)L_atj&SWOptU?mMPMI<Ds9SO&iIjct$Ti!TW@AipOt6XK^joW8LNky{^^1yY!V5@1|Hoe>Lo3j6BN1na4iTMWx;I}hSH*qj%M}+(83>Uh0j4@aInCuW`g3#jlVG-XX>R`vC(}n38k?ABbz?L(K5VL^+Z1AWPaS?h{=&|ZM>!z|kvP&Gz@q3x8t{1OS(Vqo2l71gbN8KgRkjq8Rcf9z?T6BYITmPk6TO`t|giXLk0;p`Xys3rPb*pe37*jZmlt~4xcaay#Yd&<}%2PQ>1E6DqKYmJKRn2k1)8z9FbTD+Bgc6clpxW~#@r6<s4?Yw^I&L3>VhFsQ78+{C7}PC<wDDS=epCtzNAEe_vMgL{ic#q)fjs-&30Ka`QeBU{WJEgKIXW0PmtMPFh&71_`A7JR2Z1cYzYp{NVd*D5>-guZ=ZR5?aL(!1ieG;-VI^>@ym){tuE|lU22Mz_@#5D*E-Qpa9lw<7FB~!oaQe}e4^a{~J*aQhBQVDyLt8o3c{NbPRKakSP~8mg_;A*|c37`PZaG>j)JTvP2xdU66ZZ;;w?qS%r8A9{q4fVl&<KTvSA-c_q~Tu&$^SVbfe4;Xh@!R-?=GU?N0x7~B#pO@?DN3?o=S$j6vEjFY%(j?6b?5ujDxO8a$4Q?vt-^VlJV#bU+#T8JP_BNS5dO}_dvg5_K!L_hy1Y{wh*k?u?3x}Uo10Ds2~lUh%Brw5`z^a)pQwHDYH8jp8~ZT))id5PDKru5(nat_Uzn^aGfq1#tymICaVJ3S$63~E{nH`us@_<JD`!i3EPuN_)PzyYSd!2s#X<|KZ;e!C~&<;Zl51YLOVc!1lq`olS^KQZW3Bi7z%&n<Q#8+p<GX}qvq9RlcK#dH<7)L)pf5`a}Nw{QMsajwm%mdwk4YO=~rCq3LjAJY7GOMFwzW&X#2=2yH#6*@`iPnme+;nlE~~ql`e7q?f1rMdmJ#g`(uj)<%t^zDJDQe?TG+djCA}6b{Uv($?`c^n91a(upPZJjpG5AYqe7wqFFSJq{#5Fj$JHb`w5S9!#%vG=lPH4TV$=*dydnQ3{@=YK1-jec73_E4LX8GaULL9H)WGAjSfKL$9XRzY+MmWOjn+BClpkyqGyQh_(uZ0EU~1U&Rq~)jf5tJp>%#10Qoe9!QY&4l!o`bExeSh&BO$gzBiB^7lvtsp%1UKRg7IB0!tS+$1+Vwv!jrRzQrTO@Z_E<$m@fz1dtToQ8oezb(>=r)YxSLe$Ustkxp$RB}3{Hnbs$0t`n(_zC^oehRC0q;oJ?qZ+F-AQxI(9^WVf-;M;R|8V4|Z0r>H5Ly2821-MgGiq;FSZ=8W(N;(z{cL8mQ$qR9A445Q!Ds&L@HC(z#z82ktp2l>`G-ME*6Nk0zBLC?VD)nDCfUM#MHud0jlCtSHXy}bYkDc=Me_xo`lTErm8!09tK^4AG+5DjiLvYWKECUtM2op^`M^hp-qn5k(K?uMk*T6%{Ohwp8h{xrFk7TXC|3kaN^z%Sm;*yUNKfBwvLCFp>u!ctd0no8SMw%ym^mAtDx&m3$92>)8)vDpSdpWcSbri<BdiElVEGL*vU<95<iG;?0JKR~qHgv}EZ^Gp2rz9}YdBj>n$U?06DTr|^sG3&_5aumYo8I=zqoIC}8zEc|ht<k|HdW8(Q-tBj(M#qAWBA~XO~6G(_~{Nu5>>j#Y^iYTg4K*?^KE~O<zbIiaOiKSaxc*(brY|V%Q`;Dl(-MHGpt&XKw%bcTp@8H0*VR{FHIC)T^5NMN8S|6I4C|ygce+KfrBU=hWK7#XCEk(y8$>0K5QunH*qN>KeM0hF?-JzwQEyN8R=HkzJ|mW=?{)efCCC>cRyLBLsU_Bd1Xwc8b3!=zOS*msft;<k-D=XTfOXBAj|(Di~-B=ZG2lI8m}Wc0wMj{t}L%E<7K_61gc$Q>w$AwBn;qRiaInbej|Z2*eao_!-`rBNMt9$TS@h4mwSNr8Xl%+N*|&FC=@}tQ~|w$i)K~L7vf?#f}8xACZM|U=Vqn}Ir6MADX?&-sy{IN*y>XXwuFFaODs*{5X(YM9z%9Fnzbw3a`Y`=zz<0MiGR($A4u92rfMhJ#)AeqqVhj5fOd&V#MhlHr5LOS$JRhS!OtdIB^pG!f`dJo+OKesniki|a(SIumO|2}IXZ5}?V-j`WKjD}^ph+EF{I#-2V2EN|0ds^x++^c^bt7#5)wg0@x)8c9AtrwfsWDW)*r0MC5_$2O>~o-0N+xFYO?!FgT^7=!57*78EV?SKWB>Nmn8^*3feBb?B4GC`ZWkqe2)x_5>B6m1UCfP@9_FB*nMh~iq$W_>dR1HZbQ_Tdw9fso$5h2qs1g(r?kTX`x<BPQ;$MPu@xdzP2Vzf24O7Ut5c&u$Yqk<KQ|)>6U*#?NjUpd`N}XfjexZ&Xs+LtWD|6>{cB8ltG8VXnCuEZyOJS2y603UB9zHSE*CJ8BN*09a(ddn6pUAJEtlnsUs-^qKW521SR9K<$45C%JxBC`mneP`0u~Lx;QTmr(UtN~ZB~sHg9YLRRQw<9x2BIW+Uw|d6O^Rn@+Xkc(0=evcw+TyeN`4ZRb<lnCD(HHa**Mkv4BhXXdT<c8Ghb&grJIiK_41YluJ8rXw>OMv&*)UUV~!M-nBr~+CRmC$!&vZP)P*<!h<N3t)bLiKq(Xlo390P3%Uz@o^b1_LHQbfthyyx*EuzJp=un&uoXTjFrrGH8H~&4T!FOo-^f%TSHt$VhT!sBu?y7RMp0vs{9b}WbDxhODd^I)8lj2>XfrKcCCpEjEQ|>k35Kxoy00+mmx{eO$$$zK89<p>dPiQ2#3-OpTiW@~kGM{aZt9&R%snI(l;vn$(uk|jcvzQfYGy~}=~^21c%X2@`V6?MSf|s%M{6-O<}Kj#lXWZ3iM9Cb-t2n=pNRT{3ijHF$Cx!_WBCS-y_m2SMoh-RQ}zvf8ta_-Nc*=$U|CuAWzPVse58Nscux%8ff(h~3!-R&HCVxX#D7Pv2Mj_2DNa?WrsNbkCo4`NJiB|p)IfXo2s#kw>XASJL4bvayy8qFZ)ZpxYkO9eb}g)wxH)W^ziu_rTs)lgG{ah1l}?^t*-MXrK{?IA1+yrO`vDU3s)Xdl7wUWm%)b{XxEnpR!pG~-ZiPy^FgJW63Q=0vsCf6SD6K`-hlI5S(<6az6z(JQyN9c#E$I5f9jMAd{2?ZD4byO6ysFx`L%f6LyoTOdZn!XQTC7C|F2!ku8%)SrFPtrs{>ii=_Lyk{7c3Kw*zsqDqu<BDjA_rmtmEJIotoD2Thmq=mrc7aNdc&}KNWB`gO+WINXN=Yjz`Ab`@#gZasK;gf<JK|s6krOUN0Ep%CCIYm$+^0k3MqbX+-3-y!;iR-yn@Nc5{qFFB4dFHws?$+RdJ#l+OKxAL;q21)#g5<n>$<Ss(X>?w?~N07+&*9--+u(saf@2b^_nFS9K9L+hi8aQa{u!iwt!26G#I!dgazA3H1mc_**wetFq5m~rB|DrQ$Rwa#Q`z|@cc=tJatk|p5Fk+IjeA$41nu`6N5A|#rHz{*3VY+xS+GiF<Bj<LF_JAF!Afbj0&U(Li!g>oFNo8ul9ptjM*U;m6GR}%WLmzETwIXM7hOX@~fO)7dK`w1MzHI<FjHl2)0xC@;(fvLuSO*z(+!S`A<{cDAZf>DZHWS0V+s5`}(2_2yZqSkP(IEns^Cs(i1bh+Nm#M9lTmMWW~gy9LFRA@AH?{HNYk~7PxO9sonws}zSqdJXqFN@E^-Hm50n`M=GYV_2NQ<3R_e|@^|h<3NQ{ntvfIdQv=ZlNF#mktFPxp|^>?99I8bcvE`&O9PCup2`%9eLyH$i>IdSuA(4THJ6B$-Xpkh!Y$dbs;G0X~}VL<#P&mr=8{$XIT@J(~1qSAo$+zX(*Rhs2+AU(3JtWP<^>sJbDEN73*E8wXa%ynMjN~d#O-^W)Z4#I^VRd3Q^3eKs}K2$U&0n+>fb|k4#T`OyNqVkSv+V-A#3Y@pZstAVceG+wS~}dIw=XqW3()7dLn$b~3^PL-ZFe6qD=`Ladqku6!qY&zn!6GPugsZY^aiDJzsV!*f&^9v5}GEyPZ$M6A>0cyONaOBXKmXD4u*63$iUhCNQ;>(!@P%)6dF$`3F~E-yPK;Ss*fg3p>P*d&0UCYDAm_{A3$4uVro7K@UO)-Yh+Qn6$#Gp>rL4$sB6i8eG);0nf_AEy~NHIjy(jgTrR*!l|_qR@w%Kt393T4eG<8s~KL9W=E85)47#F0g_u6&D&&CWO0?M>BbvGg@0u1Q~jcKJP%#V`~@H0&mrKf@@vM+-2C8pUiclzq7@14#8lr!|3mz{_2D%S#g!nFUT=jJM+yh>7ZH*K^P}=Ej52Qai4r9DT<T*DtH-W2D^n2uk<hePVu0kho;lau(IsSN$kN|LvEE&bv9zMM5lBJ#&#b9hJPg~uTMOpT`PRioPI(r3Eub*xZt@A4Wo(8;guXe;CWew=D6Zj_)h$H!)8&u`pe9ivGJGilmHS#f`hwc$M9ZHI%j>Lfhq8^SJR~RGozkT4>UMj@6Z8Kf0`+^BmAOvnqa_!{lTBG`$Y&~-M(Kz@2jO=$8#vL?D|$tMc{j%fubApVAA0!W8|2!B$q8ko<zsIb?Xg*dM2>$@3&)7<ZlJPWG|?n;4St;3^KBm5$MmJnU2L5#!Lu=|NoQl{iD|J99v-DG}shC{h<MeS4%>K&0S&Ni@`Nxh`h<Wc$%^b;?nmKpkLS+b5@r-bT&(o^KPlW{t^uyem@O985(e0=ImCclkABjrGAFSTE`IiP?<Nf87iO(Tu3-Q8Si`bM3#ntmNBVw%$FEG$~Cimo4+pX;lDOG(-ZnA^%^S_nbfDr#$t$j9bSFWa3p=AjHQ#HiM5U8nxXVu+xMmoD2_{<fj*tjO^Dx(fOJ0(@bS0$PjTW{lvH^mr|Uq=4DGg}p7C%iR0&W;V`#8fKK6w=*a$mU)n4NpbC?^Uo^klBH=~_TaebNSQ=0ZO*u2z+dgX$&1tR>d0M@Lsk2+3yKz4w(^Xy-So^1x^Ca~M+NEcTGYWT72FxMC6wP`2q7_JciH9GR)_(j!HOaC6(TobiaQN*}RTf6zN^L)A-?^|U9pa0#ramL)Um4+-!KKnP?GTFa`;4XL&sGw642*qU4ig?AkEMsDh@`+y@QYFH-v^Pi&;oCQvVxPb9mCk?wssmvK_ehE%C15Tak9@hN6-)G&<v5HzsX3b|A?d7Dfy}>YGe;G7P<%HjboA>?rvr2=1sT}X_F5g&G|PTU0Eyld8PW6@hmgURT-u<i*iq%f&S;S8ZFa6N!Pp|>J8Ge`A3XZRI(d&vUyujy-1<<<-1O>>s)AD*G~ErR;=ZBN^CpxGj|1F3qp78<)T!pED8@QD*7=l~AkPY;d<8~ncgBf4vyeWzOa1ve9yq+c_#fM_AK7feETQ49{WbB7L|>0uMWQ08b@4rcG$>?Bs+;rIVEPB{BSn#vPcKTS)9V=#Iz(trGJ?|{gSYMu8wvbhHw&sUC~=leG{WU#2VO0XoWT_e@>ZCRX)6Ou-v0N{H8=n<a}|3t8nZcU2A))NkrWUdS7jV8L#a5|6nCFK@T1>-g$p-ilY%FY#y~_#OhQzH-CP$}Q6mc<p}bbP^~G-79$U2!Dwpdo+f?Ag(j4H+jFGkT_a{WfY_+s(fZlJx9hzv^HA^fssrdA)`u9Cev%`Arr$G+v>}{en)H{@*rO7dhCFK`;sq_n%a!yB6>H(r0RBLK0&Wqdm2ZrvvrxH{=>9YX+((tSR{9y$+M9k|sn;Mjjha&C7@GLD5#q52N26j%(=p~nIQMbE)DXc)ZihgLGJM`6n5Gx(PFXC!n?@`7H0@MNY90XeT^ejctOr|;qi12!+U~610!&-AeY)~;0kLhM!keaSJ)eq7%jb-Mdys!M+RynwR{h#3+;7BQDk}^elQxfXe*7Yz-{S^K{$O60qtOAv)A^xWNCa4;_0fS2*l|v}@aD*!S;m>-AIJA_C7lEq{qfy99t`LERtsxx(vMR*{g~4W4rE1kGwYwSxQZ4HtglSMQQNbG_6SaOY76yZ<mD90MEII~oaUls!FxZN7nW3(i=)6DPT{P>zA08SG)lvn~KGZ&R*<RLKl?zC%6x9UAh89w>@Bo5kA)+p7bAdpW02&0cplK8n^#Ozjo>VMIDAWmvKc_tlv%$<EwK8T}2vwypsg+@)QX2-xKq-M#iX=Yy5(+Wk4;`RSnmz*X+bGguA_3=;_ji=Q?;o5%&sTvHpaBT@?hI^@QWTK$02cU5t|U<JV**$K7ifPLY~UX#Kxk8WZwoZ=O~8PRA*cw5pFqt5RN$Ob6;~Vu$|v-Lne+h;6v`LC=ZY~EDD{stVM`lS0}HS?<O?87<_<hSU6@cB;HsLc$_y>u$E$wG0GRmjV29Wh-(aOOiIiuqAS<sTi4%$hN-C5|9VVO+DnzvWiG#xgQr=|ySb7_!>{N0{oJ4LB${DG9=v+J1q<>cj6C{WpQjhOw&kntYPQvc!+<WgycoAh>a7q57RJvw=KYf1tKX(=v7?VnO-LT`N&&78~<D*VnO1U|pyo2#SdUu4cr;E|a`es8Y;iJ{3{ORsvl}#ai=%$PB@x87u9X5=Q_N)-b_aJ;v&h96rqwe)|>fXiq?%bQ*m%jL;->^N#r#@Z3=nbbsm+cxx=UjYw!Tsl?|Gedt^B>1aXZ+|+PU&XnLjNM?#+2RCIsKpSCxuVj;e1Npx%)|BoUSS5>hfa88RgtaHr@=xt0u@$fPvLiY}f+-=~Wv?>O8Zq`6z>nd{MD|*}~1NEwO7}Lp04q?Y<30^tz8x6oh9};qk0xRfb8MGS@&+4x?Omc3RBgs1q|&EMqQkOrH%7$--1%EQs5LBOW417=nWc2qG}pAWHE$=}Pc937>liea5EpaY{0}f0FjU7$=mE&X?a!r}XG8rR;w<AtL-wr!r3IdOGcoGdi8l=X+8*{D0BoJAZM$r_ZH>|FP+V?~}U2DWAFs-AyW?q|zUZ(9wo5%J$bUCxty*J`sk(@K!^XLeybOv$$JZr9`67YMZBKP)ul_ilKe9$yE#urZ|A$h>F9*G|4H0QmRQ9)ey^r(dI}N4UZ1b0X~#GtE-<)du%d98zrPwTpE)>Lv)Qsj-B-=WSV~-<66FX6TaDSNxpXJem-S?v7N&AZfgEmc6=I0#lqf_*h<TK`!!;1y=o^T!_0F6;b4o9zz`sqzz-g_3bAsm{0wV{o&UKzkN`5FK}3m}tE#HF0;$^M6Q;mV(y>0wb?ay=JXA>S=7doDxqzaA8d6Oq%5|!>GFxnObWK}Jv@KVbeaEVX0w??i*Nw@I4R)?QGEG?MJRf#K|7>FM)8VN4TWd0LMiCfljsNY8PuCxO5E^U2rl6{z(~K9>EDEEaa(A_Y++P~(_JQhy&5^aDhO=Yd0Ln_i*X}}XQf5BHNYn@;jU<OeA}w2(L+dV~?VdY;C#^O*gzWY5-5ei`up$~%JW;Vi$AyIv+*@TjS4Bm|#OaWbU1ECHf$zELo{X?_?k{bt4D(hM2Ml15Z15?RKFL=oPvetYMKYmKrh{{!P^b8NupL4viJNp#0ypnR+nt5F=*O}6c#=4I8-;FPdCzYW+j%YiU?Qr$rUZM4B0OcE^~hQi4|STW)%qZLd{|apkP1>EB1A-#C?-H^i7zgwiM{X;??lyF3IVy8*ouh?49mrZ#h^~mLMBaUFP=J(IIuXNu)C9m!KLXbgC%m2KT`x?HIbC*!&_+@GlzNNk|+emhK`D<E*p~F9RzV?t#v%#rC|tF#3_+9-m&J)TKnnnWw#4^So7~GtQM<=_EGx~<0mx?BYik9e$6|to$WpxzK|)_t#wRc=Uu0g@ZsQzH)A_vZm?W@+2L!{5^W`-_K7f_&)UbThT~5+n`%6TG+R6x*cPgq#kGogqsBLB+s4J=!2zN&i1Ls$ss=OhaM-ZTM705G7(^S1BvBbOQ7NRv7#P>^nl9FmT?R(yapW5N8s$z?{e1F;P4$#x2br%(%|u<Xsa>%d8ZQ4`cE&p1O*LehMwG)`#by?^KO@vH*AlJ*n<9|l2tFi89FT@aqpCm@NW{y}qD9rHGwaRKjwVDFDf39?p-GT!Hkn#893ICMby;U&Z%CnxlW{b48D<p3rfDO@Tzr!=!LJ?CpDu~lJENUNe?Bp9+Aemjp^8umYFuOg9+Zw!a<P&i^nmSgE5~$8aHzwbPDrTMk51j#C1Ih<$~YXlvJMR=<nqlJ8#ufk)kbZ#>WgZ*K>K`gA?3V)0U;srnuRICq1Q$52%oa?r#rWvZG70Ypl8}vnL)H|ax!AyqaS?(Q~8eV+sbvXtn=&WDsGeR>>fLmEaCS)oYTYS|FR3j84WU|(BsKu-nF;v`LTjHvyp+2-Gs?{d_Qsbv(}7jG%n%n_tYQH-=;i$KBThQ!P?vzZ~MBX+)Fp#FL|?}y@8OW^CcV2cB*$Yg`5j@-sACW|1l5Sf7RjfI;9wyb@mGi_}Zc8#7U1*Yv?R4mc!w2sLgsEnhYNeg+k6<SZ(O`M0jkLL;H1uvDRYi(spuOH>yWNMdz0q#boV<hvIOerahR~P>#XOov@C00-g7TlKZ?vbdc;e-CLAsq`dW@*Qw%B@!skt3KJt3fLa=jJQO;1*bl-VsU@9@-sxpLY8Ww$M!d_8Kb(t(<Nx!~df}ykxyWW34H*732B`(0t^}%5Q!{L56Ewg|Z3N3}Rc@<exG^wN6jKl#M+YmYg1DO5J^+CVM6`@&EYMwP;0ikfW%_wDTvZj|4@YJ(k+!+W77#)jkZk9)FpsZg3?>^*lcOF}o^npg|0d)aYt^WgkilGe_2H<v`sq<~2@qUYohS(?2{enERSZ`NKp>u4;tWfIl25G}ES=g@$dwC`YSZMpc&*DleNaxdqhmSWPJdiZ<LlS^Wjm+Em~Fxrygo5(7J)rkRApX@ih-LXIMj(&buc34U0BmTB3C;Y@w2aDn2g%6GR~5*A{Plmwf;!$(@{&cV?mkB*y`m2K}YM_)Q)<hVBt}cN%qhZ%EE*Phd?9I9<1f1X!#Kate(pAj)(^n*iw}E+#8~UR$^u3nvg-XKQ)lYV}YpagV7L`*1FU>Wms0HQ*kN-Nn)cTAyGY{iH|sYXqJ}&>(ne`5>;1|U<)hKwg_$0G>k{1YRI=%#>lx>T6Y<a4QnRk;WAb0s!XUViUXc5nOic}(u~2fOkMik_i%zn%9PeQ=DEnM*AP+qM=}Rv^p0yK+(-#q(AC*PgK6VFwAj78xT*P=(+61~(9{23_hxi*V_QfWmJH6(nglU)K0EX4e?GU1nVh?#d~4$jTjr5#tv}X(TGQsoTux%rCBm%g!5JZ=2|MDK<>Kmy+cQ=sBa=}_8QzR5lhJR3$y`0m_ILXz*XGa3HR^aOF^`_>rP8C_*dn})b<wvQK%C_6pw4NNJNK0S=D&>ns9UOT?4@1gqMWGX#yn3w1GS8K7rNZyLjL#wz{E!hgh%XX<ljY#@z;t09a3|%vDM8rWK0b1Mz<`-D4uh2>Af+2$lwlY*aZ34KqC8@W`?L~9mFoKSf~`4TBQ*H0001kKmZsVB$-IW(Qq&pW^p7a9|R(akO|Jj2?LgBU<gGan&B8mC_#W37%0F%lK_0>>c^(ayyuK7IvZbuN2UB8W0*So4CuGSNOF~tHrNC1^JX(fje%sTj-N&zb68~C?Hpo*Ip?O)Ptun&l7A{hl+ihM_e^J71vNh^EvNuPq+p>68|WQ&pwR#&%B%nUz)v9^b`2XsO%-k(LQ#<9mZK2`4jn+N=>Dey0Urw@oj)BB7gR9em+n=x?3oXQ!?B<48X<)@@Sg(2f&~OZ{>8E-cV8Rmy+P03%BT+jT?QyhgdhGg)ujuamq`4MtgdQU*0B3ihlngeXEP=b#a&f!=Gkudg-7D0UfzmS^BWjL^PL0Vs8;=Yqhc$#TF;Kw@r?HO6drIJyGRa%)ryDvz>mwKWlLVz_D?1OPpATgjmV=H3Lwm@%*4sRmevDr9eATA!d9_?LHfZo31{7ViWAnDlwKbBhwwIp3?i8(j~SmkP8-J))lZ8_6Txd*^G(`R9Np1?%c=z96mhsjJLRlJb_O5&NtM=y4Go7uR+>Y%YXr|;u6a)z8`=qF&IHVWNupjZSmS6GS6nOIC;@@RW-X~Dqu%WxvQU-;J+8!ADK1T~9<IV`n!tVU71W%+G-0y!y}&!+eFdnsZKI`B&Uuh`;vb>s71UCEO86EE_y|`ILuWoea8N!xue0xe)TH<i@iR-y8hSZqekZKxCUi_?bK$q7*h{s1buUHw1T+0P&~Z#m2|alMRVgemXo6?@A<yq%9db6m2wmgi<*WJ6?;N=vz0m<8bnqzgK&|Bgc3IT&zPWIF+>5en(E;NX-=r6KjeyeokkPm1)v6tPHyY?f8-h#hDcrWzHK|RtT-*%aLwM`2iKPj{6_g<Id@v<K8d5k^ixUjIjUo#MMg7U&R;hJ@C#G~@R1)lKnP`cpbe)t_sG$gj4W2mz?7-3}F)hN4Gj&=&T`7V?;*Yd2$5z$Pv`!>f!aTm6<=_q7S|TA6!3L4vt3(RR;03bv6aqY!3CrJO<8(58gCM%%P^cEP2Hm@pi8?g&<fM!uo0=PN7oX{u-atB6kTzvX+2L4MjTO7nRPh4-)IDTW);pQkRgHHh8c=4yf7U5*4P0+NCk?b^H90a3G-Tz-)POW~0$ADfceqzBvOYliLW~5OmgLv`d;ca0sW*3PF~tO(>=8w0Xcu_2E2syYIaa95639>MP9LqP1=-&B+j6jOl4Z#eP^e8o9S5_Z@eS=2k{WyEXsM{1bP;OFN&E?6sVkG~k6O!*C+T%|)JYT=YRRmirE4n+Q01|vOE?yAF5g5g$Q7`I3VWr?h9!@M0l~<YT&^9(Qvx`NbwXN?Fq}$D@K~3nIl}I;EjvremVfr8|3Gval)^!Rsv1>fs}Qx4OB@qCgJT{B8tuHD;+eSwSb{%~BK}w^2&P-w`sZOpF}$_sn!Vcd;>S?GR(SmNoa<ZN1~A;@=|<cbbk>?*L}w(h0+xNR7tU)`xhlf_Sy2UpPok|L0ITGk3dPuCb{|Ee2I6yAS0d*~!<F6WT?2`2?9Ey!;4N-jYg_CsC?LV;CClOfN`#j$V~NC!(h69d)=$-Hy1W!&5n%$1%b$nAd#Lt+*jXO6%^szH7s!zJHI_5yr|{)<Q^s>__JEZDjzElbs!fe75|5&ZFdaNy9A*q{^j?Y2Mq4AG+3tFts8{`T(e%~Z{XtS8UTdZ3JgBhO|9EVI7l_OkjN=Mo2<W`bcsX_ag0*a19zaYIS-P^zHs@+Ke?X=KHz!Y>%Qa*K&(3tmtf^e<KyXAnoGYaM;mt7Si7u(+_7cAHWOn*Hz_L)HZ8Ts}5aqpcE+5W(mL0`ftQ4c*cr$#2FX%yeCJM!a8ZLNVYWyIVJ&?V*xZ*_OkF<Bs(Sb4ZU5x*mU%TsxI;31C>EC9pWB+zO0*LC|TiHopG?Bz{uB+Ev69@xYT0Oi9H7?&>wUqK)^oL=XLo8l%w#Dq$0aL-w_X_fJS!)<+Ky;Hvb%$bgqC*vJpf5Qa=u<~r>}9iaDZbme%n!8x&;;vZU?e|}dMh{PzS%xIPLeX*xprgl*I@;91@npmi|p#S9U+RQ#t_Phz4LUQLOmH*)9St)G>2&bfK+|JaeBE-D@0WC`gklAP|JO|z*!UT+({ix?8RjUIp(#&W2_Q<5Ph3bJ^XY$bo%cA=8W8qeTBkIRfp)^v5fFDPKuZhs+E(A;|iDb6Mn_LFerH|Q)lHf$y<p}+ZH><(|DnL4|^)caaDD{KKtdYU?@f>7?%ql^iV^yL7@LKSOwM6=VeghJ(to188f7*nF&FCUOBQ`FP)F>7k+)!_=p~4{YJvXhF(ALcn~yF<@YbqJpq#|!=jQBV@RmBwwdrjtiV5i_G)JzG(y79Cqn1&O&NQ%0nalZ%TsZ2*C1?=xRfk&o+%Vb)RJ-;^79{ZM~PomvH!2cCCGFzcc}!MRWgplgh;s3&O=Mu31N!^!Xv`W0(drkL0y;mz*Zh0BGTR^$Hn3+NcOG<t>jw|PhFE3{S>zg78_?WLts?#Y+}LWSFCSLLtF%jbxi$82^&3%D+HaP(Z$UbS;ONiJlKr+5N5DkX1nwIg_JxMvY6JbEJ9#xow4$0vEl<tU%_?v!+0a(8$Q4@O)lt`WJazMS4Oak!vT0>D70dyyrH3;y>i#&lx7=(E`~(Sb5H3;f2(3V2R1%g<T=w3faw;=|JOe+(-Ew}Qlai~+JbQdZLH%=$#_Jm7o$Wi7d~-;lTD%|#Y`QloXLIQZ@4K6<+j6JtP%2o^s0zH)>#FG<pd^i1)E({`8lTqT;NE4M3#&mp**}b(g>Zzu7<XeUeHFnyee)Dh483Q32C76o1UM+W}o3f`_R*DI+mI2tDl?sRd=xMuiR$IX_?1-Kfr>0<{$Y{+9-V)u9g$apg{zZA0vrmUyQRK`H2$yySG6kKmLE^fSVW`GoQQN6;=pHNH=p9!9Eu^juYwtPw__hNf!-nCX_=z`xBGqcAV?tk|dK+<oC&a<iN~|fK)k55POl<MT(kRmnw(UiW+j)#ITij)>Cx(ZoY_6`8&~QJb)b5USt(^e3c=di<S1JmA%Ny<d&&rxkHPdqgi$`tz+Juc9s*xEcMkYr8H;oVQyZX9mK70cYGyVK}ZoQ0zU$giUiW)s~Pu3sp46~&ZeQK%3m7Md=kY23?H?z5?n9J*`nXDs<;<rUQV}JPD?OPLNzH8A8->6&ljNN1dO}Ut)k!VivV&bG!f!=^$eknrAay?QgAS~ChtmEw&z@&!QnCNU?+xR<XOixoZl>Y6#A?l_=J!#Qr+vl2PRt2q?1uq%{{!bwJ-RfIds8XmhHZ7_*`+aJF37K1UEDErA^1^1`e!H2>=E2lZaU1vzLb%l8_YJr&&e@^rV+6w8@{TVOi!xC<M51Q8)CwainqSQewkB`!)RV8$TcHG4<W1*0dvK?ZJx}K7&ADUix*jsu8pfsm%h~x{Ly_S=oP%Y`lgUY_1+7`*17|*jtQBbpH}50GV`8!YFHAo%>ck1EQ<z4F#u{dc-LD|1r!?BD<wp(?I-8e*7kl=jh%wEX0~x8GHBfTawdB!Yqq8x5>aqtx2!=s(Q}tU_Ik}8aNhaNpg~mZbW^H29qWf@8rbcU|wq!9?}BuT;~Qd=W4lfj}Hv>L6JKxN}GkZoIjncrEYsGIQ(6kad*YWSXHz3?9E;EzxK5n*@Zp%Kk@8^hOnNpDas`Fa8?&D&N^UgyHmGbs5a}dZ7nRMf=r$qWk}o}d&vEc-}sMmGDB;A_irrQQGlJ@kj$ezK_9icbWj63O3#&Q|NbIw>w$u;(lAFOCRbEW^`@~Ra#tn{(+b{SdF2i>F;Im4hegC=NiXHWQ76r??pzCn+WW<X3xKDg9iQQ=brYhR>MJf3vwyB`kJ97AmhqW$v~*dQ3L9%hJ8(f)z}x~8K<g7(Sp#XqJ=a<yo|_$QUaJp{nb<8pbcZ;_M5&?IOfA3k9o3zlqtj@V7TPQ-gN|VJF}0Qy9GE^T&IVbqX1?ghr&R#0R57KD<fCI#A-4}sbrgG7_2EZG0(cbrU1xy{y(UeT7JvfjWwsH(-KnE?WiQ*q4e|>?xzd0fu<?{dN$f(9?mjErz}-<H8chNFHR{$ZieuCerZh;l4eewHyB{&Fn#<@pWRMcFE1&MLg)Ni2>=g2|ZbQ#A#5l-;bWA7S<!p`aG~{{ix-E(V-V|q;gKVI8ye3<Ob1ae8cjor-t9@qPCzA8ryGg5hDg_TM7>x!nYv+I4ZR1Y^%JhsOG=FS^JR-h;MKI8<3bsW5?(}KX*2M%nIf6uy1oQBKkHh+M&Gc)`Dra*Ix;zzcgh+D*9#M2tdy@}feAn<^c!vFS6Kbn4f)0TNMdlSj=kB-@HXkrl+x%&1SVF`l3U>_v<`h);`AIABMZ?@^mj|?l+9rMaypGzP2vQzQ6uxV?q37oAAydF7G33NeTcJ4(`b$J|r{H2igB@Xw6Lrtfy6yn7K=Wu_J>%4;<Ob{SEj#WC;B+)YaFdK*c&K6cAJV_DGIf?*Aq_#VXjf0gJ-2C9)zcTw47F2}6>V!8c4(PqZ(v^T<Lzs(wVTTT%2?6@EtG@&%lWWC`XVIPiZy1Vfq^nSLJN8D$Gc~10~Suwnd5A!2o#=KwEp5Gfe|lv9DwhEN@VSBHn7tX2p0<t_n`)i{ia(d-Zxu~xo)b{)Ko<!dJxhtd5tujU(@#X^(%lY)zAdpr2J?D@kJAmj|Vr2MH4Ohk{Z1AXtqT2_@u{eu0H9=ks$rJ5SZKK*J(g#HYm#>u`T;M7-<n<Abglv;PO53(}B+*GgA*61n>uV^UJ7!GUS+y6-TS!GLW#%zw^nL{>D_{Qf*9E9$8XX3@V=xXo{;jUU!+5v6b7x(Plm3NMR~VKD&FEwuCzA$eQ(|n?gC;3<NyUv;Fd7yV>Ctb$ufi?oz&j=t`QaEAGQzfAsz9q<YHTUABG<ecZDJebXP$gm+@aztDFgJsAvbOHlxCOvJRb?idhVxxY7kLV@M>S$nBS_Fd`n=|+CQm6Ik0dFaon2wX&L$I!vDU361m6DWV8L{L{xxN9alimt5?zAK1ahiWP6ELpYqh$PaXAdVFr7&C73Wo}t?sLXRCMyD5=t;F6T3>QKAW}iXF`!{8z=y0B`2Bc>wKVAH#l{S7yHt*Am^NFK~z$#0nXA?8lmo9njU6)OEV}GF?(cZqUh_l1(Arhu@6jsazKWqB6Rd)J5>$P6(&2&z}K150$Pumq`#{fGe<V$UGIJ^~Q6(99BBc{`#k=_q(g&OSQC}jhE{0j58ZNlh_^j9SAA__f_(mzsVOyZ*_V;^On_lW09Aj3dsl%a^MoUEP|t!1@qlF88+h9F?mHK(Z~8Lui^)jwi2I0xeRfb4Jq%zWivlAs?G3}Wl9I~+FjJoBC2_|?;m*Fg^t`-2~)D{6@+I$VzW0Afw;A|H}9A1<|L<n*tqDzE(uME)8u2U)%otC?sdV>UMFCax?k57;lmIGACw@i6v0=if~;#f$jY9?IGuIT}m>GqGIB%n#%AT}*Bl%L;~RtXRsha+QN-bp?WOoBH4(=Hq+(KI#wzK%<ckv>5P-XJM~;8r=y$ehh%Issr$ioOd98;Zm>?mESvM<ZywgN3UQzm*1QakQj8dd8w~&0MRY)0lt3!3%I3B{b>{J!7S)Y!f?Kj#udPXuO0;u%oP82rCc;2jJ3(e8R0udlldj0`g8dfA2<M%$Ny#TzpMvU3!9mW^fQkE1f_DTXKu9VN=l=&drWQ;FLiMk2{Ku_<m&7dDMYWLJ-Yc>2DFKW(MRZEBE5XBwVmo;wunwUM79-{<XlUA;G-&w&8xP#<35d8?E!5LjBa|26wRv-od%8C%#M|bnOA9#y3|PlS?Y7G;~jFG=yNiZEAd@y(@%y!dQ(P2-&WQbG+Q#@Kjk^Lquacs9ZMc38;)7#LE|}{{fE6F8*bv(n{wCA*LxkSmlBsCS)MN0nUcX-*i3ZbyE~=u()?ArfW3``Tl9#2%JzPyJDK}b5>MJ!X(_7WfSp+FRv8>E5>bigcv|0+AnzZLfbsFd_~XP{V5r&14dkQHQEtuH`Tq9<c})O-m?C1IBeA><$IjIO#zFp7t90Q+4&uNGPJL4*er(>)G<75b#tN>IPuUjYsOw+i3!d%~6$!cfab30U=#*eHwt5K%G_y(nzppZgEno9m=cnS*m{;g5`PSlTn&xR00n0Sh^?Xt(W4gyX0_wunwq4b|;m*_2Bg}?k_ZMpG^Y0h?7O6bY#A;uWO}VjH87wG7Nh+#xFPgq>xi!IZCd3D<{W2dK_&)0Kep{GxS#sohj>J@M|Ed?w29K!7efkpdj)V>Slq*3Wz~-D8qL(uI(Yke2oJ5}bH!wGo7ls3NaLnoAC|OVlzzH1LLO7;5??_C(QlGD8B9s0&Eb5^gK3D7~jY6`x@L*i#vXxB`a|{4+DEN)2LQz1ZDkikaqd?gLSdT1seKJ(EZX7?R`;GYWGxD3>|4Y!bOR%>b<QUNEVHyVzU_^N<PozlgHW&`6e?19LG(5%q&%7<fOxH(k13<uFP4pngqS)TU+eHSi44~k`fuahFzEpVoBMD1V2z}kS0YWuSRWa3d!9bD7TJD2o;Vvl1$O<XG$Kb?YCOuwLA2|Hh0fbfMaUq(a4=ezgkK&&5|98OvHYqWO2PkHdDEeyzSqp({d8AZ^Kr`;coUxyV-f;}rY~fs8#4?)->maWn?5zWa1tYw||LY*|71*LU>v^Qgz0b&NaL8S0>eMtl>!n&b8YNH{H%S*Od74*Ha-+h*Obh?igE5Ww@a%H7Vl$Xf8w1jJDIcF?vfvC&Cow2nq8s#i$KC{votMkX?+yU7B;ah&3E1@FU<Qhx_ZHm{iBbQDXhP+}1f3u&Gb7(AlhMjIlJ9UCOd+X0t-V5dk4``@Y?r}cd&IVq<tQ3AK&N|6$Zy2t%qS;LVMeaPRPqegfUE=()r_;~+RDWeYYs4M1+!-|?``Ja%qR^UNET|n;f9h4`f|jp29l?^%-~moON5qTlLa_HjWS<{92j*VSRYx!-#82Tkn(V=0HTTQPzAK!cEo0JWXWBmw@dz^!~*9=iMNVNt3+|smO5o(2|&C6XZ4@=dPq>V{(~lS%Iqw261ytz1B>>{YmerQue^U`M$=UhE=DZ}IaF#gs0!atG77PbvQGW|34#n8cIw8UISABGPBm_mZD|;hh!Uq5AXsq>-Dp}V!em)UmM+?8`x?St-o?E@(CGKl;>e7QXs=&!po~<mIol{|58e*J=`JOGCM9hnQO&oYRQt&ijHcpU-of8eZo+&1ks79<e}LS<$5b>;9p}XajMEcXSerlwUhk~Y%7PJtCCJzcm*?gJ@6*;lw(KKJ-sPszHLafx#o1lIuoQO<&{B2Al>wcZ1&NzYkL-#;qS>)BJez;?Hj{Z+|2;+g>o^vhG6dt}L}1tBUT(VnXmeh?!{>3Z?~a;H)wuW<bC%8sDe^q3GvM&U;l5)GEW}QoNk$&=n5z9)-0d&55qgdAf}2WLP0lVY46?eUH23Bz3GwdA0+JncQkkAL=Tr(zX$=V=$Js-!xx}$Pj~se*Elfs`Yp(u(Rr}o;HJSS2_2lVw<~hZ(1xY9OXTQ1emD|_+3*$X1s2Bh}m0WoQ5Du$l=@Gw)Wk^;tU_gCLr|(J-WHN2fE*ruQT?}&s2&Wg)vpSx7l1I{V+8QxK-x1O96LMKokP1tN);}0f?_O_7-dJ72boFhdKJ)o9<Kcl|503{MsW>W2KHrdSdO`CyeCqg?m6hTqbCPF;{(~<QygRMUIP_n;Z*7REFS=eRl7&VM1(0i>B8fa%pdbPW+%nW#>vYHDgS~e#6KiKKr9ma!%S$@0z{h3lM8IOEAJB*$l5O{t*D1j#uu4mULi>i8*BJI4FqeQOy0R=u*h1>@B?J@h)tnyqg}1F6J+xN8-39`dYI(ELS)2YcLsa@AW#L*Zc-z#QvBOiUvu!WPJ_asa-xlURU;7_a3nc2J1y@33kHb_%2uoTLJ0;mj^!EoF)1bD+*{+JQvvV+}vMT^aErocG@xn?E&e?dAa<+a1X^S^ADM2t%8LWv-MyLncR34c}sNiJd!?d@dEteX%Vp4(s3ala{*QSw*Pa&wTg`JMg!%UH3w>b@bw@0ZS*^)Rj2L4E$>`J}x2a5q@#tC6zS%E0`+~sty%wV6cDF+0Ezd2#PGS(FGWehV7xI7J!dZJ@Bw=HW9917!R1gJdjdf+o%E@?s}1g-?1u5;Bwkl<g+1GhESppEx_VUzes2gFv}@ghX(*rxO?D?Irr6zB?MgFx6f+9*4Kr#%TJBiXB9KR8Foo*`zWh#)LT^4kG148}ajg{y7oyZSdbYJ`I`WaDyUhQ)e&kIBj{WUdG^`-Z_qK5MyE<5P_~Y&r&3Kx+cwYX9^hxh(-{a6nBVUM~=-N{NIdp&&Y9shG$=?He_()YyY4o{T>&2mp&IUo5h2`P_7J+B(Zqt0P~Hsc3g*^toTELQs%dTLzBbXfm<{sz<WFj|6Vf{elY7r}A6(3K1V?uezI3O4>FEZsy;7^jONlHfkC`Mxd}XBJ3)`D!P|sH~BpS&&6-Xu(wV1^@{nUp3wnckav57%peRQsQ24pt+q%KDYD@H_snM@CJ6A@^2^%Jyio)j^;r_&<w4k65+oe&gt-AlQP=&^?I4#=(R)lQu(ih16l=jFf0~A{v*&^JmpygivZ)z7w|3LXku$G@In$FTb0*M_zLRZW6oXW6tfmJo(&#DqT9s@1HECB1dfCxThTBJ773vu+iO5mN%`V+UR1E8y428zaYZbB{s3-Py37k4y7HGu>(L{?4pwCWxTcvi`KF(QdWQC3srV>0S(g|(sAPXFESLH@bG7$^hfElm9M)3yEq>~Gwqv#MPk<!;y-~wHE-x9`$7aP33b36*zTsF|c%fl-DmJ};h&fs53kuB;gX(C*2l#tb@pRW28Z_U~f&LBi}G~VKUa$X7mAfG&r769z^8{}dy$9|iKsqZ|V4-lNOiv7;uCyZyd?3?iKBI^(Li2;qKE<<ZyMI9;Sa?7CLJ*u1*T}-SZ4#iZXlKjTKmH}uD6`P%Rk6?vJ34%6d<O8+-Pm3|u^S~aaxgItPr7^3+&W8Si9pPE^Fy$#d{?L}rZuux(eAQLL5;YaUe<|fO4%T2$(Bu_{oGX=VGX&(H?nulE(i>7ihJzJD(G&X(B+pAn03);92vbhg&3N5z3*w4X{cB03n1*;<aH(QVly1w$pZ_nptU5Jum&hh{3hT(l{q0QaH8<qbNz|{_*=<|sAI~QoYG10QD65cvf|PHwVJBXuYDCPC5U-DW3l?G$<nO6zL;0t`{7{@maER(1u9`(A+`t~AfGUv#yVpbxzvM{bg3AVlIC7$+%;D^L3Px;c1dnMH?H$PVA|>?`NXW}#GHQ(#J%S991<9f|kP~E``yoCKrbT9VXezZZLFO9;Mc%VPvhaiYPZ`xpA$_D~$iYdB15{Un6Vj__Kcob6_yEm^4~)?$6;RO7p}L!=09xH``fSP?L?{dr(Zif@qo=WY>-KOK)xk7Q5a+ig{z@c)I~Equ1!Kk4-90*<ziMWG*-5%w-*$YvH`1Z*@kD#rB^LupmnbQ+(19f?lsULbVp}NZzoYU5axhKxlp2_)>viTKnd3o<$;QMi1|djW*VDMFL6wc`4m8qp6HrD%r65r9btA;Q)*@v&gOlq~GdgM1@<!)1-@~0KMVr=Yk^x>*E<Ps-hts2F)#PYo))ip{2<7;GPzxRJ6&>Sl2gOYX`-oJ$sG7AX74@^>QS>5H1(NMN<0^sGs9>xr_yEUU=H9Y|Ov3GruxMZ$U~9)tJ+$pH%MB+7FaKri+%14)J2>=&UDr(q=&qz`>LAX@gvo6aW;Mx4xcuLUr_31QgZmloQrH5mgdB)Tlb1%<reknppvbiH9i0|mFGqrg_ryh?#c1-<i*Z<FJn86Spt5!3#X%cdUr5ftWNW5cg;38=HGU)T86lX=!Xi15m@M9Tm4{b}UzrCn?BT18Z7F??P77ai3TzSz;F|))Gn&aEG^B;s5@lbFWic4cP6fw~HI|Jz%oZk~M9~-Ind^1vSUrW5k=I1W(!lL@hk?LIZ+d9ltQr9zSvi4X`r_XyMj-a>a~xYg=6{Vtakw99637L65GLZnBtM~332W-U%P*->Om{rb>ZNegwY!*S54cxkE(LEa5(DVKE;VCjn{BO%Y1j?M7*kq96UlxZrDQmiXj5pv1@ybCLzI>Qzb_l)Yo}nShMchHJIQ6id6hunOw8TApe18ho;oxqTY0B0{zK^0x~~rd<h0M?+m$q(%}rQkLi6I}upki>9j~fi*k{gP4ue-NtxB>ZS4@@<I%PU0(vPQSIiEz({d|4O)x{oj>LCbiyHrEYs-EJzUoxlQF8Stxgr4t&npLgzb**n+o)JRpAd@nni7XxlOtP{n(@oQsguCbiKRYfKcqhMJ`Pb_xs?4zlp!+2m9BkQ@A>+{+3fR5kO;WY%o(3gXU<DE`>({R3|FZIOYWOs;>x+D0aCH0xDTf6<MWoa}vZ^IynHPEz{4ZhTrI7Ul8)I!Qe<w*n3mr7S!D3FBL<6f%_7j$w=6>mW!*#IiXiGG`v7*<?D<^dhjPM@>6IDK87RmKZHWxDJrJyPcIgPzrdvffUcEw>N8cpS}!<Xg$+DXDA>9Z@lQdLA7h7%?TE5CrwqUfnJRB-ml5IZLz#GY=4h_@xa8~MUxZnxAq@ypGHPy)#kW|OJAjo4MN!EV@jd;vJuePTs-EJq<{AI(RrFNNjvPd%^wWz2gR`D>!SNnyWCmHT=I%lg44N3?X1zV(|eJ$heeswLaj%2NXNqzugsR4rVZYjF0~y><zkId*0&^QB1%)04!VvvY|Xj<Yjua<GR;c^1G0Y>mtQ#5EWNP?78;OM6x*ifv?y^Uhe~r-~r(H**Eq)6IMfp@vKbF|`J0ts0u*T2l#8J%zDg{C5y40;o1t%cXy4cf3E*mSgMfzy;igs7eu6LV;6GB=nphD9>jgRF0r(TQeU5(<{(KWGuB`Fw+yxi3J-xB^+y<uanTzIl~Q`=nxM9dLe(*$!w@Xv8!qR0!i7yh7)l+O6o=ipJ#7iS;749o^v%hl6Nq(FKFPSU7r)N49Vnk>z7N{B$RUo9so>jn_ziA=Hk?!?_0Mr_$Va%>VZ!}W8qa&)?_)4XRbl0a+K^}VV*dTTA6`Tql4?HbcR?)LgPOm{KO<0R~-xQTVMusOB>TavdU`B_A6NC)e6k9Cp^<87(G=t8VSZ8;%)4v0Hp`G2&fkinIH91X%U`PbBOH5ctRWw8dEkU&EmwXq_IRIE{3kPjM-T1Lh|IIn3tfUerwgj`$M!UxF}cHtVknnd8lQ?`AD}@;63wutihu@)2!){!}85{dnLR47=v*)K4fK%!Jz6uZF^VqfB&kYBBTb|<q0W5uL}-!LIgXrBw)8$v0Y8?#10&GOV_8l3MEXF3j9eeKw@js_e^u+RA~vsV`Clun#x!sv1tLU6x2&#2Yl}K+V_coBfuJtI)hDI>C6w+A5Y^7Hz0eXi65W1#RHd0iCO0tr;+tzAXHQ(&iH5_0c3;)Qar*=Np%If$M3Gn(|hJyaEntEnKSZuXXjIX1q-{2%by(#(@tUDFq&~WLG}FUqKjzGpA?5}QrTnfotP_zkuP>~lH$*wqBq`oQz}&lluPqBHpEy7f>@mxi3<Nm%AxZ-MY%5V1R#G)f{Tic?_q+yN7f4Y_4{zNS<1C>yC*X4f*^!rf}CQM9$mm!(RummSbG`ycLgwOPfr)_BDof8Ln9sQNUzvo6tYoKJWH_V7T3h^yjw{cxjE?!mzZ^u;H;pihIN(uA2^zYC^)!PgtDWLjp>S%!&CH-`FH*JhTx4HS$2r-6bfI{n5et|@58on;SbXiCh;M118QTIt7uiDtDM-#gu4}?WLp@IX=y7T6m`51RnVqv)tdMVz*BtT{O7Dg_r*cV+uB;`Zmj-=F9|d&oy*7bc*_u?&}uHw`ysxkJIaz(f>7?dmyCJ=)rT(NMg>UGm=Gt31vi-rZgVKRqJ?*sbX{Fr`Uo<USiwWUlU@g|F$4WLL|7td*qBtCu>z`%?^UzQtS<dkYLn|6sZ}?einPh+pkiEdkRA2pQc-91gR_0lL!=Y4YDbx}rSf#NjxU$A5+bc|m>xSwrI+Z_hp975Z63cuKhN{5hV#iQ*oij|o8n>HtR|{)Fi*cb!M{>R)xHX_1aE`9=pbDG|2+Ai(=4F&7?mxXC`En%?fb<mY2AonHzsC;nu8p~IGvm_;^#YhcD*^VT1TzvyxrpTwc$nW2*`AEWvJSp{K%6G>j&_Fvy}mEYLkOU5-XuGZ9hn=+=zQ>WyxTSt*Iw^jH^gKMph6pE7SbFXls#^#iX|R+Pkv1B`}!y+v509&cnWE+TC0gdMf`w&P~v&A>;+<XZvCTnLY%QL!4+KZ_)BqXeZx?>_}Lbbg3K28G@*3&^U8$UI;%Jd4M2=2rqmOFcCfb=*GvxmAjp2DzW@9TfQVUj%%UV)Xz9BE$$MU4|>FXSE?F*d!;$z6<RslUz1R_U*$Pe7451HUtwAslQ1FLYDGG(;D5b9G*n=tB2|042zE@Pj{;+gtaVOdErW|irVu^+!%`bo|At}Z%a=Wv(Shz=q0sG`H4dp19Yq!cJZGTNLF+2j@SZ}m<)k4S3F|h8c>v@SMYK`RpfU9+sosX1Un{>X8wdsJOmZuVXp5kmYd>uozMz{g&Wz*}g`6*oK7GBDE@JeX=ONfLBOb1-<@n0bCy*39r5n3T+#Z+JXc;F;XY2I93U!7o@U0$ByVit%>4Ta4Ai)3g08TaeJV2B8fQ2=p6H0#|!v=V^)MyJ)xk(@huwi)z<}{k^+`_nA9I5TK4vr&o=$pOPMOwN4nNF{X#Cp0vNgSowpN>pZ<sY=*dA<uU2iENs5Jxf~4tyc-lLDdMUUNKp`b0UaVVOp2n2JB3U7Gz}Y|MqeR;Gh!MEw7W8Ws%gkVM>mwkL@q-v)GxGZn-vZI5dzr8Ivh6rNy#bb!#@{e)>nd*<}XQbipO&nT2FFXc^f2KS(t=P6?Zg_`;n8;hTZj5{DWAb$RwZpCzhc}LpFe;wu4&cVMU2@fX=NJ~7Q*%#(BWr!cVkS+F`S{AU~y|lzcK!?Fp3e#~;wf~h`Tdb+79AD=!|D8i-xY|$emBas9|Bu3Oh9)DeF!Wfx|LUZUBas3PcxADiOeQ;pDU)E<Kj?3_D&~Rl02(&OH}FMeGZX)7f`g$A(S<f>pQ-sc-<6h$gmJK8xvDCk%lO1~38y&sNCsbjoiO#1<b{*!3^ddi&Z6i$-14q;WvaJYqC7f=r7+R2e`&V4WoaJ5=Ol=)D5suU%rXLPy0D!*3c_t;iQ$4=D1wQGhCM}TCbh_u_K3!L;7A&1+6Q{*lq?|-U!%n2lu?17ANRD0E)?aolv7MgpMN$E3D@9q$b_V$r(mb6=^8Wm^KVmbseXF=pK!zm4pC;2PnJlE0fO3?KNgHqHZxiWAso#&;YD1!O6W|<YaY!Jv_@76zJFqzCqp9~XjEd6zV;Ff15#juHLah(EXI+-a>I=leR&W;x{33tPP_xeZEu|fNM8zLT3zb9&7i+glw7Y!i!id5rF(a8R~pMtfpP?5Rg;oxBQT1CD_aAP<w_V70`NF$hQA2tEU1cVfEVtp2ZaSvUQYBQ@vS(-3hMLL6dBVT;mOZLnDcgs>W48nLe>x}q_Z-XuSUSwJUM4O5>w+AzS~xIVwQE9>ywuVbh~)QaAAhw_9TVtM{m|n9yttJ=cQ@EJMsGIUB~H>X-qc?b`s?=B0OGa#YWizsR%f0ng;JZ)0lin;I-ZkeF4^zo0!*tGoRKQ6x2L8fV%#<asXx=d@91^bBBdR+*vdQ?1a1UeSR0-b1eDy9((7ZOkS@a+rnZnTgD35Xd2;*TAj!bwfWwBUD`6#ldgVL_a<<ey(OXCqh#r<SH6AoBXmp4AW?n2#Vh+aVeXgG7BGFKMef>Q5~Ij51?DjZ=K*Ponmt_#QeS|~N67zVgy8Kt;{02tKmkAiUnS=IJ_d{as~K(=!I8WtddO_{t`>&v?k#DmM5t&E=Tpe5@=E940DI`>wjSIYeJ$waI(1(|VA;>a$d`%4@lZlOf*5A|o{P}C0|q`r%@_NZfM<emY<Nh`v!*Akil{G7FE?tl48d9;4l@CO+&Gd5Guhp9fbRw6w{lTwP-2&IY8~Wg@(49*p{Km(krabFjw7p|T^0NaRFr@4|F}nYi_Y%H(()VPKtWpBV?HU(v=p0A_I?i@PnvrVkYNO?JK|x&g_$t7T=KUgJ+Ks*OS?WKSV|WTj?T8uwl$wlr-^h0REGWuog_Ntq8Nl>!htqSKt1KG85r<#@P?i=)M>W{*_->Z<er%~X%0ZhJa#c9BG>~@swian(G&4Fhv0~=rtSX3A*VLP3Xm+~RWd12XJY0%i@~l8k9?z4Ito=7ROI!S29S)F|Cj~<g-g^8Kuvyp>L+VeV`I*TuEMK-b`2c(b*x=(G<~`&cxf=VZw4q6z~vSAi!NdZEUaOIju+Y|JUjfssgwhpc~msrMq*&pf<K5??0<-VT)Cc$$H;&y(He+i{a}|Ngagm0a&f0y3?PSo)E*6YuzZaID5ZL%L^)@WhtAt16seGxTC~`hVmS+p6RXP+kjUm}wP2%j?_rZj2vBRf7txE8l#c8Y-F{J$(vD|IaILm-4+mRON29TX@uxAw=GSNZ{ps1MsS?zQe)A}al?0AGN@a-xOn?SZ%ckoQ57o4iTFxSN=T$NIp~)0eUy$C2YqZMrOl=iblCH4K_}y2`D3MlJ{`GP*iWIM0bfAUVcKhp??wH;ndfhHk8MVg1x7fdD&v?N86kZ7uvWF1e(gktVbMVE{s^5$AAZ&f7x{n(BH+>W*8w_r4G|PpV<4_S8(hX=y@tF5r%nc9j@0a`lJo35gQ#W7y+d1$i+gj->J!wd(fUp2n=jt52sU>!B%Pq&7VMBilFu7&WqtK&gipsD?HYv)DP&F2eHZKoVTcNrymxc%Ce#7`F$|YY6>OU66cH!o{ETRt1Y)z~FR?EI#cnd=oqD3ACHYg9%fjZ_StfwdP&SC<$3-+I4lc+H$5Yl<3+(dEIgmqw4oZ9qSfhR%2LP`MSXh9cDx_O0_v@Azf=h5w~@E6V7i0bkK8$>WW;`!5G0tiq;KjhJ01`q593pZU3FLv(X3iI<6REbTx1(~j`3xfVijDOL|IBVAExChSDSl6*_D)~TSWK0K32=KvDZg#y0_<Si9$@#ihu+s$vED%EL$&B-fVN+Ed8^CuRV;Ee$c(|ud5i>?KOAl(uRueGx>#hi#s|FLu8E5pfMP1b~T6_!9Y&Y=G@)qKuI)+$@`{Q2|1KnR8k~1?1tcWqRP;?HJLJ+k{#)T)rqfa0d6uLEi=5?Y$AZrE7-~A`}2Sg3DB!P06l(IOyLVQS4fi!b9iO`p2oFnoY$yXet(&{@WGs&r<BJ-&KyIOpQWQ{Jy@+0r-<xUUY{p4P5{Q8(T-Va6Ufg$E@!fl8!Si2w(@XwZG$Kd66j=_tSOiJva*(|Xoh=U4Mb8ZSyyu^YOyl2A(UqiwpOHXF9yCo}y2?kxN=?eySp^u2e<BK(s$spJXy{P7%12nbr325+%Lkby~L$UP_0rk7rZgRk_w&E|cT((~0S~Nny2XSjE4l5l4HGqT$xbk4#zy+4`c={X3C^}`HN|oyFizNv$Ho2cjJ)`h28k|j`3-FRf3pG22E<c^tIP(<&5z}i&=!nkqz0lbkOjvt};6htBLzTIPMIr{20ySmsH~ce70M7U345b0jYbjEBkIkXs&ODIK5Sk&}HA`!dh2!?|H5t-VaJc=66Xpq5VxTn2xn~cXoZ+A3YbX^nKHC{AD#h7QuNlWk1buN7PY&Zc2qc87kuF}jPpiEZb|CE}A+a=6wy-^O7*{o~cU-!sa48)j?9F_J!){eMO^$0~EJ2-<`GL4v5_ibWE_+K@r=Sk-(IaE>S6wdkK<Xfu;FZBOYlcVCQ%3skDeA+}7KJsiApnOl-IynX0A5JXG0s9ZdjWb7bbf#_2J*wj!KWX9P=e6h1LrZoGYm-1fbEnI3ri==frq{ftS~VASp{g+o~=1bQS_-3ouxGd6<1Yp2cEr3<gagp1|7b$s|-=dUYLy`$1th`{h5;eRJ(yDe_9jjL`6$PVaVz7K$z~&xKp&BR0wRn-%`K4_c^UH4^b5lP1v;@dOe8j&r}#0*U>Rg9_qVf1ZlYsk3J)d=+RI(jX-ksXjXX^jSIFg<pQX-LecsO8fLM5MY*R8SuI4H3HVbgHvcA*Xy-2fAot~7PwsAT0F2$7Sy63U$>6#q8HMHm1YzRa?-5UP=eQ1!#zGoS$tnZJa2UH$A?`ukI|Pf!Fjd0G?#WmU>EtXQ;t@!mu3~EAZUJWfSh@JJU5rpGp8Bgvs~XcWN`My^jR$r%a=bnGG_pZLzm1%;0W{Ce4K%Oze38|}XwL*`$4xa)$Uv9B@Q8SMN1o3*zZ3h>8KP$V&Xq^6d9H^YUYx2gN!`=vj^0Z0KLZzjAzu2QI-W$->S3%L5AVl0xr&fFPulTFoAI0r!R*ofp-mZWL3_WFCQowRdGCTgWQ}{KUa#^AkAnk15hjRx<)G-=J%_U|$Fxmm10)n=M1}E**@0<*yfe^oRyqM?LN8Du;EicQwGw@pbe0r(!z_z2eZc|o;iwDVWw0SnSFmLiZ4a6EGMrjdI`bNE9DZa<I3D^Ng5m<s>RN2OQ~$)-KGI+RqqmSf^E=Q(PE!|C@k_8rfc8>`9ApsuF7jp>Z_?S)Q!>bUfJZokX}CdaOl0nS6kav%nO34!@P8)i`*_1ACj@M@Of?~4W1Y^gWjYg=3%U_Y`4SV92(-g|EoL*A(vD_6EOAz8#CR{meRNRQ`Maf_e{0&Jk^wLQEQd!LUsN8~pBoRb;xc+9A36RoiK#pH9zGJ0U1qJN1nFr<*X*?FQOyRN9|j+o!p6xw&)dZ+b;6Y@O`E?q=X~|(53p=D|J|v%T!o8A{E^^&pM_rR6)_A+s;TzvkU`|9V12=mm6lvCfC0^Q(`}>%xK(snW*)(V&$1jRwjnF+2=Ax6N7o1uUUxKBClZ3yN(Eu2xke$wOe_CnUiL6F?a55}Gu7@kLu10&WO40c<Ppn2QRLuCzW-aHbv*29#Lxh=qQ}H-(A=nOV(g}!(8ar*0f_cuBTgo(3~!H*W4`5^zb_)Jg=3dxQ(l%_l4U35VCl1EYFwdW+5Q-5mI`2gZ5wT)i0_E={UYHzPgKBTP6+jeVO@zyZW#H1H5W=Bo-I3sb-U>wRS{MR<nwiq>#xj@mrDyEXv$fl9^<(QHT5s=p;6qq-lcHT<}e;(+Sy0Ax&U`hvADN9|J{CXr{^K=)QNY_lMdcMIvIM{?H`p<hgqC#YRI)xKLG^4d7M`QQ&ik3tvEQ=WcvJRUp-QQY{~<8R5DEO;kGE&Cn^a9K-Sb!vKOhPC}doZBYU1~{5ff@H@_Yc)z89~emiJkgk(+BkU^4MKiQJfy4e~Gma#iFKRPxVb0<i1`BAOEnd>mHrfJ`wfA%-G6OnrL*()}tc1EL1dk=D1ZOXzj-h!1J-^pNOxj7u&fuf=sAi7U27kF@5D>uChaEoGDVn>dLavxV`5iFT?TX{e#Fb>;2wJKB4Y&kO(7#5R^E)=O28}^_+fkDU|U}!T_j<X`$xy@z(IU0jO7-JUz*;Cj$WR1ef={qSdjX8lZaOSwNmrdwq^G(TvMq4Xre4vC`2$t--7vR~awwokR{wPS)yiVC4aDGG{7<U)!?RHa>ECA||T&7SUZI4#73{c@DQFiFcY5wa8(YoOAb;jB+bO7_2Gs#E{)A$8QC6M7`LU+onE>cQ;Vx!tI^hIzycLtNni6!P$OI`Bo=i!o%;2{0fuOL?)7N;5Rs$3t*fkH!?{uw=i4Ea9zyzn+QuzcKgJvy9#FkA=iU~_Wh!fpj&Lk|of-X~<eZ13)zVvNGVl_*$04zaVWX<U*fQSd?@Soc{8X9gF;F+whBvy_z4n2Ic7Kxa<VlR1;jX7#yp$P}IUM!xl;9*tJ$_^A=Q$$hZ1P7E5FJfsUQT%$I(LaeQMI~a&tzSuy|&FiW&Kw7;nMDoX2=YPNM7Na`Y`U&&*;U^1%zJp%y*#^e8NCI+u{%_l*0x@Z#QAxODrV#+79HG?hM|ag7DDVK?`TM7XmUkE>0|=vj&NLoSRWATrb|PQGb~4L=GHO#^0v+LtqC+j9ZpTc#i4v&Qz{od?+R5ab><)Zz+9zF-6=cpoc9za5G$g)OhEgII$#u3*mdSJ^zmXU{hTW{NPl*(VW_3$_rKp_tl2`_zIgr?XzqO?jH@L)P+y_7{X-yGO9dXbu+^hvh`RxXO`zDz86-M`90MS=G0t?;GxeOd4_W$1R9QoMAdyx^u@;g{X2f(tb4G;3GyK}efvEwgsHA4qkb0L!^(_n=MT$Eq`#UUOP5*wxMOk>vPl;0UY2N;~jZ<d#x$&`A-g#a;Nt&Mtxj0p;eI~<wLjT7v@GeA53ooh(o2VF8t#^FcHi*<?Wb|9iy>#R(m&TT;>0Rx*f9g<z!yN(8;>Zq>=%<bl7f6vaD$+`*lbwVpGlav6wU@3qtsS8w^vE(0ETTd+rJV>m>TY!-R86Z7Dk{mi>^-U+R!EoSh=BVl~Ru&6)ILhJH5{0fpP_X!jaN$Ns$i@_5kpT2CYcx-)uK3@AS936OfHnd7CqVcxY8}UKBZ$SdXXkL9WBbjsk?k$6gMw`wgS0aiF>o8lzMIbJK>XjCQ;cy}$`|+A-Z}xGEqGTai5ol*VO>XScz4MaTGXdKb^ie>$n+A6LcUr@^6$x$pao#L^~3%I+m&3}zR!8;2t(|xhj&z8=&C2e_IgC>D$rb2CUU6`Kr)qz)A<(CTV}YO*kb}c#WZtB=;%{C81d0)MA*<DhmmTwm<hrkUYW(*hw%xE&pK<|GU_yLm2uU4r6tz?=pYd*0-j{qm2N)Bnh_tre4_ttb+}sDSU}XH`&KI%vH_Ak5|B8tU~UT(C|T~(S*$_4PAI@YGt?KFN797K8ZaUzNOZspj!L=<VH8TM^wSF7gt)C>A_f8o(c_e2WJ)F*Nv=j%2*W{MyUem&p5Lt#oq0bgS)NB$v@D%)Hv(8douSuSk^C%f`Ku0KmMC@_8_WJdN)H)`@Txs2yWX8=4`Zub!sFwJ10BLxhQVgsD=H~rTOfgosOVTq84Z3Kxz#4cfE#g=nN^B0tcDEPs?47LUE|G1SJJ&3dv@UVE8;oB;ft~|lwK$i)#NQ5hYOPGe&6c!(yEJfiL}*>Vu08u@g>Ups(mUP2+6Z2bII4XY1?`{B&wj&oLc+4`FYqpmJe}=Yo&$HNlyYYBf@JJ{xXX#LJmE_In8#~Uf$Zn-{LI{=h0%rM3i8VIy(?U|B%O4=y8JsPQ5_&JXleRv=|5Pl37Gi!li*^;vYi1|C_B%Y?W!Z$O<Cj-6DyULeY9i3;EC8M8CkC#qr}55PdwFH`?K#=}{$rD(E)2w=&Ol=Bi)ktx!8rv(=*)>YnGe^nGY^#cKs{67+{mzeC|FGa)O$y}WYHSxZU3LQ@HYV#Suu9v{63dvN`c!_V`3w|iaP_=;UI&SV*j)57C47~&+wawPq(aZm3R{4+Mc2y$^b2kb3laKl!4aL9mmn;k<?+Z%tPfivAG1j17ylIi90pY{c`+G3<pq9CSkM7iZ#_cPUTTzH(PCp9p2Mod#H=?8iGKpP_l-d}Gve=(oOs(=}udb4oL1R+)kYMgo)oLp9f8<!=5IsT*4Af>E*9UV-Ovx^4v&AN9w8435^2dx0#`u+fh3!Fea4`edKfZUt|w@KD5ttb_Ze1w%PD6=zgl}7#tBx5L|%#})YyH%zv1!6us6fY4O9%H=9&2UvDTmMG?!Xr}aa%`vF<jb;|@TVYi&TK5iWM+s+b_Yga2si1*;#do^B|_q0#`_|&8=YY<iJu%J)Nko5=&bxFN6c=TV8pt;8oiC%3F&d>9i<@<Igw@Y$l;OMXc2rqKF6y<x*p*mie5##!%6~Y0;=y>RVmGJ;v4_{!_@vS(<hwO#h9rZ*#9v4OKf`uMxu*i7A^l!uaFxnAOyvLJ)|MJ)%2+yPBejm|16fLez?Iloq2-Os{kqeeq<j@=|=DN+D3-Ga`?pqUt<Tt$Pba=7ng$tEZga(?pa|NyVJ4m8hYHnug}@=Vzj~b0K<t={RDPB3;+<@jiOvu)KjuQ+{sj~0|e@sNXL3m)wy-B2&;$@=Qq5Zge%OtZ7~(K2pv52<gBXdq#X%9Dies1iERv*Vv0R?SspEG^b~wRxLevrKBDw9qWy^PcL^b*{kWhXR8i~Sw{giEknyo@U5pkLLmRR(aNAW8;MKb=Q0>e~`0H=1SF>@Bh0Vq#&*77V0vBgqzF4ZADHpLtO@XA`$AmClILd4mZ&xG_`1VjTLsaZBM_wp0*htIaxbV1q7cy{{MluY~;y0lgj#J74{;JEAa1W_$aKckd=sxkj_`0z$<AJZh&zrm~h(+~~?xo&pJE||hV{4{p+RfQ^h1jZc2<m?4xjj>bD{ecJ;+t=cla8D}0)ehDFsJjF?*8}L?|++jM7rMkIKiC8MWXF1Xdt@-o{8!k$#@pbsj(MCs=R>9UkbRG%>$<D9KF{FrvRfDt#+j7yr~C^JP4++frai+uI_jReT;YY)!v8v#sdl!?~azGqiuFyS<68H32_>jPa!ve;4Qf#TCa?oqofbh3s4;&S@i!ZJC++~=S0$J>FIRl`rhyD?6l=CGjGyFp4Yjvto$P!ufdZ>QqfB*$vgcwR}SFMI8f1C%VRefv~Wf@P6Wmc&uW?kX1ACJB+FWDJ~c1Ee``2#i=D^Wwr+_{{sO}oTwUQAM{9VWB8sT9frA7kV3P~8++#>MAE6#Aw2lQNKP1SBYBW!PU=E2Kr(KTzidL3)8VGc`!5G<zWr7=ewae$_@%WI4*98L&g-)T%I>SHR(0IQ>HsKusd#K%Wd(y%VT|3P`2RbV4#r8L`7VoFA3E*~moicifu_U$?3-YO9<mEEIU!A*dxBo~0F-^`#3irqal)jPux(FQe=wg!xrp{Y^K^*ga*I}?GF<E$q#P={uZoZE!CKR1(VnaOx`_!v-jH7)fOX1$!r`v|y?{{29Z`rlth>tcr=N7azC=hmp>a2GMkUa2mWoWz%l>?Q-g(hjuUI~VV3tqrc#fc9UK|r^2j&Z8K$~yv6wLkcn!}7ar6PAi#Pq`KfnVeovlzzc19mIrd#eT%-Uhpt>P?U&f_`JaGB8U4;ctI@y>8Pj-#7RA6ApK8eAc2-#jEr>BRa_G~7-vPCo7w{cB^qD&Hb-}S&SbPyggaRpM&V7M;7ti#Eu4TDnVC3~6fp0v8bBjKBoTb0iY>^k<5qVRFjM8z3bPYt!Fa69{Y^>{2XpX?CgHN~0~JR{c6F2gp9H3Ik!pM!Gqp5ok(l;Nf4KWBlR!;MK&JVD+J9&0@1+BJ8%aG4FC^%4wj-KCnvB^b6v%O_KlRPPNNbgnb)Fd5Ws+iVpMyuZ?9{81Q-*d@K$0;#fqBL@{d}!)7baY*xx;atxu9QhUQ-1Yw+T#<BfsN_xkxUjRo6PV)77?<7#x}Wj0XJs@yqm{b)SJw5Upg&b`MlAX-IQ=PjBi%`;dfS-O>x@BHr?`O_qO$rOvboC=+-knWuQ^yN`Uv&f_Oe4Q|WPF7U8pTDzOV#EiG?0-xhs#<2a2nOSC0P(2jU+a=je2WX9Pu-7n8+;|gc?vrM!cWGG3n}a7xq&EMW@2eKqADkkXaWS_vDg6PPvg+E(v@OJ^If&tDBZs~6yDDlds0yh7u^Pz*|0ei&IOc1wBFW-^Bg0aI<zU5;3Ekud!Dz!QDz`%yMXn+a7j$QtuIdvM<SrjkOC7b1ajgw@i`f*VDoEk*cOx?KAFI(41;8WJ+dnA~WMPS+Y3rVjadsB#M_Dy(r&3*pwm&e3v1{dM*m}#hTy&;E8VfOhTL|rt`eOV9(53EXxyjL3bmpry?vRI5jI{+=_JM%1U_Zw24Xp4yMgVGJs9S=8g2?;?2-7DI#pN2ax91cHq_zAWV1Ei2(Q_oH;|*f&G38#}?U2#;V$NH8hYKP4buZ9cO(P`Rm;T!2j*c!G&_nWv-B@3r@g$)Do~qW8BC!2^xzIF|{*1lkX$QnWenoIg#`y?AZHRlGuWd-gJMZktX~gudZ$$<aE~@}vtdmwNbwbvz#0|Go;*k%MWOytj6yP1+it2?WL(fVd&P1xd+>JrF$A*p>Jw*hlHyl95vGSDwz*z;!#wi`&l|SxZ)S$+|9;B^RxcHv}j4j63RTBsk4Pjk!jPkLAj@<GvOgQX?24B#}K^fS}7Ls6&7mOP~x#b>gK~CK2tFnXbaYGaiJ24C677Xa4=r_fT6_464mt^I_KhNF!%VSKDUC{ePq=9UIHhwq1or%C5irQXnDB~jXuI@xphZK1cwd0k1GDyl3FH(7cFP|*slc9HEatPfehcE&~5$k<A)dxYCNZAgW=z4SQ5|$djOTLdwXbs1FU?z@%`>p#tAojX{2!lQW=`1RG5uk=*2(k|8mPNEe_QPT1gBDv6%*s}yuQx-ac9Qz)B5(;IF-uUW+mOS^xkYYRR1P=n{0Vjn{?bwaThX?WCwv-2bhNlI=Yly<n8Mx2uM{})eh?oH)#Vz3*gQnSs8A>Ew>k`rNu!Otjtt+4-5hagoU{jd1q_CseCj0UwN(=Q(@7F|m>fPSiL?lQp;_HA2>xaJieDA{OdKjLr8f9i9XknrUXhAkY!6j_wCsBDfkiM?+GhJXJ6iQ>lj2Q&yy=oONMB-nm4)KzPOuc&8jCeSM@(^O(AEJ6HC?7-?jqM57hF&#sc($^cZ(Gw+X!8E+zMW<Ya{0oW-*#yvMaOgu={EV;{d&An!24P+XS1~Co+KY;Jp0V;jlV9C*$UCx6&D4Y(<KDYvq{~i=N5g%R3Pa4<ucqeLN!CGWz1C;))j{Xi#6=V;DKjJsDK@0Dtinm}}8zkl}Z<P^0(?KX?Uk)xe3*=HDv=tuq)w5WC=u|L3=;g61vI*abfL2D-Q6=EriU0Sy^_^Fu<XF<{DH0^D}3LXv^~mTn=(q~Ytkf?Cye?&b)f;av|pI)q9I)c3<@6nTrz1ERrUv((9RZPS$X!Uij9BZm@xFhD{9mxY{x5osSL)`TUVqab4Crxn9?$(t;h^_ul&%v_CRG=zrbltN?=TC_IU;QycTlANE%B!xCUdw#f<uxEG&Y(aWS=9ly%Y}dv9bH5ni>t*4x{_}HGC7_VC7H0oIOGwIRrDXixC_+r#WJ^Lmtqtf#@6wUo9V?Vig;Q>t3<d8)UhP)8UXX@i;F6))k0wz=USe{a`y!`cJgF1lVOphiXOq;e#~oiH`Iow6PCE{`z;(>Gb-C!pdZf3Bpw=G^yI8jUav|NAiQTG8M`IP`_gAXM9F5#Ok*VGw6=oxAAYDxF<0V#9>3tg=NE1fE%QyFIP&-e--5(oaoYj^wQ83FlZhp;3kQ;JF?>%Nj<?u?Nd<XRw$CAMxw#H>Y9Ejyoz{^bc!0~ZuRi|(H1dlbe2+KLYKeVxTF2<2j)pwIzPr6dvGOj%c#X%^sPjFmYM7iWwjaWwhSDhCTMMlCqR=nw;X8249$Q7<Mx(I5n07Zes1R&*sBNrzG{v)j@nU;R}o86$uzr?)^t0Bt(z$@nm_M-5K%Bw&&N!H?uK;S|Hw}v;vZYY;L0he$otmU|fX__nPLr9%az1>F`UI5***Nu{Qs#-HOIFg)Fe2k3Kd=m}zSn9yPV-}vvQvrB|Sf+^B$5Od&ePl_SGsb4>@@LdejC)AbH3(FT0kkRT4==NfA>cay)2e|yLO~b%9of%m-9K=A3EXucZx9%Ck*yF^C;rMiPW~^P_eNZO?7rYTGw2tWwi6O84;mOWHHLvWh*1)4sUdMCobZqIz`a?FU;n`SwEg&15F;f0K$ibJ__>YI_J4p}0Q6kw2iwI6FotkW42MO4N@xLcTSEAPD5PVFc)9>5{>qCEl5V%2w2{QeU(P}N{7~zu`$N7h2#C27`2}V5C?I{z4Y50F;4mf^+)k=8ahShs+ydyGFtx)Wn#5biEwgyQFk0pI!TFH5VX{ZzzmL1T{S?D~4LvX*t+G*`<A{tTBi(7#j$pMa5<Sg|N<cGVBG;zlwn8OTO;G6uUOumgc|CK$(h{nBt6N*>IYW>?yu6c^trR2M=LZ>=kh!ZdM<W2NCV9g-vcP2Nsv$r`*-3Ra5}axpD}~9gz+_qe6$A2C7^mKS%{7Pbb9^h5p|QrRQ*s=CQm3M7GFHUAaLTzjbj*t*UHvU%NsXo|bbbT<jh`*fB24K+rvLLcx-T3>^(xj|Q+v_HqK>#!Pm?j#d4=q)_O!QGn#|`Y>L_?bUyP!?5vZO!m8{u_|M>2yQZ^IsY9uNyVeu}e-^x?OY}>5f!iLaBOf9xagN2gQqM(xJLXu*#Hm9<lCZMEJc+B0Rj^BSktQ-wmbz%>>x`TX31mRe>lItYcb04*T%s+c)jOL%kEV@}o)eIBpH^e(b6LpmtsE=Kc9J5;^lc;?+_bWKW@iuy&ny4RzCqfJ=XBT_i21`!j72RRk%33NhH4{8B>4EVSZmJSOp^#;XnQ%j`BTnZKWF+l-02w&7=L;c*LzV(lpF<et?@jX83dG7@M%9nAM;M%@=7tcB72WX8Vx%8=pa!SD%WztDJO<ctR{DN9#1)}p^+=HE&hrRBCs2qPtM#}|a(lYC%%<8Y1CWJw__*T}MhR?DM>~<9!?>IxA5c1Gtsg|D^t^GimI6w6`mAMgA-RK|wK?A(A1-3|sh=tj$Vzdf@Dc4ZHHZ-S(D6p|<?6?HvJ9nC^uu)cXgXElfC?v;M4r2Xx<)WiEnd0Lx-YgHYS&tYS-@v2+Uf_A$Y~XqTXm#FlLg%nL{fNceJJjPSyN3i<#qCm4fZ%)?P@w%OG9zuExKqxYS-|qii&?m<J_<7!X`nA1;jrK^2TvF9>g9P+k=x!gX@uU+5p-fxf4zTcn2gV>r{O$Tij>=Rh-aJ8Ip1ZP23HPdOhP@YoL?3ywEv=6}KPB%kao_EJ^7p%)c|59vb!Pfn=QB&&A<Sbi+iW$0mBp+gWBF4VqR(nkBR^SP-swxK<qy-oTO^H@q5MvOS+K=W&_u4V;F`BflEkBN_v<3-Xt{jRCf%xtGArWEi~g*mePMvCd~#pK(40aI(pgUy?2$5UmLa3zGH4{N|w8pd6=4Ta;BmHgX=v`UjPVrg*w`u~HI2q{7>T&?bG4v`$xd$<Zo8$3tUqsCVa;8dw_-RPu6caco?#8s3@)2zxUF9cLOm%V9|_5?AKDYKG|B&IU%{Xt3f6;z6JX>03$eTiHEjFE_^e)jzDff6M+;U>mVv#r4xM5!SajBkErI0eNcZ!oY~6!AI;vipdag^Sk2}rxDRcL?bH7FXp49{?p0JdVLlP?xr!_?iPzzLu_=SK?zxf0Qp#p;DlTh+B)i#@tOG2TXmrfGBC|9_7#~_3ylH`h>uk-V=5x5*A7yiJ@^vHj4P>TP|L0xPHD}KF}o|xxa2tCzPg@z_7Vv5S(i?r)lfL4uR*JESQU)EnCQWph(<4|=2D!7-~u>WxO}ZTVAW#;V$?}wU6dNXgfe%3s+tx-9DfdYLhG{g;Sg>7b7qVE3kpx`{*hf6!xh`2_oHQY5@XU!yS!#tuPZRy<O6UpW4}q+EB_@5o3gdkYk?VFLb?`qSbVQ6SO#)?%)F6%+il9O<tuF~((qpr8^Ha1OdZt2R}EX%6=SKvm#LGdB#_MJQG=q3S9Z0Q$B_AvN+a4{*z7Hp;%xu!di9Yc`+%~trkdQ1Kx;i5ufJ*)3?6D{p}h1V%8!00B>M(J*-FCSs6gA_`=_YuNn#XKyavY|qO0M~*-)QAEL7Y5Z{x1>$ht&3+m83rX8Kva1%DpsQx4mSJg*<QSHFkZYbTxLXM!hD2OYJY8ap1d&tuh?of?jNf;&*^**R8D%}K{U0C=MLk>r62JD_XbkO>a}$}we*?Mo^Do<8$2$JOk9*QZ$5nrDdV4^O(_kLt?=be3~Q4n)HDhxHTK`IunJ=S0AD;700iU;X@!N5GAN+d{Z>e6m@E;4?~$4c<l?t)t95hs5u|!I?XWH^irvd7lxrOd0{rJ3B)nD8I~=2XTwuV)JfFW3M*SKn%k73@zft&ZGa;OBNOZVdyrnz5N$7uY8YXl+tO^Qw~23Qc&KOpjrHuDwEzpCN!5RaWR)kC-FokLhRf!KtTtQDXspQ?HmSt?mOK8{b)|dG;ik{a26;d!@Cp9KT|ed5MC8i^wF6N*@;kYVC?^y<cc8w%2*BtE>0c)H}^l|+p|pC1A0brpL|f@!T|r*g0*ATr&d`Cw19sym`R0Sc?w>KJ;WgBbrVJtGyPGUJ<DPL6R^77;AEu1)ZBL&8|)(fkvH`{_gX@_9cIq%Xlg|7fa+_=-R?e1zr{UccbzZndrp~`ILC4B;gD+g@xLd%k!q_BSweE|Q}TtaNY==K+o@+gF<J)26xsyPh2}E^@i##&Uh<_kdxMfE_Qi%F*&8Ol`q!S;-7C_77|>p%a^sD*c50$Etz6}AxrXYz1+POh2v&a5=2HCj3~!feMx?^8W)Tu(#7|L>{ZlTehlv(^9q9xb7?*N5&n~I^LaZGrFz}*B25h!+U_830R60Sxo~-^6CfDKiSO#VKg=mKXPLU2D?C!jsIs>0cHT;;6O)-yZ8r+qhZkO2RznFlcdZtojJ+ZFZ=mWJ6zU(eMnAPsP-%h%~^N~!D*`bp_2EL|z`)i=8`FI|le5ZrodLJZmFZ$Ty&5ZM)uo}H=yrqrUJDRcaP7ZkvW(NPlMd#CeBqEl$!}xu;1cx$3dzcqzO&+CEa7BmARK*rnFW8wZC?|>aYIX6vR}}Qvd$g7QL{ooy@J{@4ddhy4GzBzJ`w4|smzIo~;(dtPH;1BcK<{gcQbj%o?e%7H|LFuq25q51U*r>ZEib4*+&jd%_>3IMz%pL}G0-M#v}6ia7SjIw3MPZ-$R26oKG*rtI5Ge!XvUhRd!kzVwzzB+B3boLu&7&^6{2U?Xrjnfdhd|a^~$u`_mSuRQhd&b?$iptB%9q5r4NDvgS=AE&OS2c<CO-L_%&9j%RFu{xw8EAYzb7GD3Cug&?|jn+<IyJP~S~6zZd9fD=$r%+FXm~$#-e=?l3#w(S7W)*$E?<@4G~utvRuKlY%uT$^VL`!!V96jkC(#%pOqP*y%4OU>)J25);_TiJgS_wYNE;H<Dgl18o&UM>)0K$Nq~`g||+j1l7F+=UP$oe@l=CdT>~5PO`DW2_qGJ5U^Vnxt~G6*?Z7)mgsru8<d1C(OWJyR+XN%<v1^vBBf=wjNq<$KmgdwB{+O|;+juuMwah=3Z8N#dFx>@vI$-jq!O{hImsm}#7Kv|e3#A^${H>Si0*igp_cdZ*lb$O(iScv1od^Cql6x7!1@B_0Na5xPs>B0C05imv%ERE1LGxQxR4;IZjw9OM|x~bUx(rNXx0#1m+zgr(pn606|QK_m#OQng1vw4y@rfR@*XzxgH|X2{$-&he)=qB{}WvK#G(A5u^bZFjSvJB{@5;xCQzqV5{nk1xXEgmW2H~4iGqLD&_Px;5Ep_lb5l)WI*)q+qDwwermV`L&LB{Ic@XcwrkC`Gp9ESuDy>XTkh&Q7;Z39qoyntSTEXgzXN=_3-k?f*+i=fB1idZu;T#oU#RNLI1sdolJ_5T9@mhxl^WH+LqK4fwPiV-Vz3he9OXYD;*w#C=(@|AJ<-2m4ok+CE+)Ie|eCI-DM3hS-61-G_6YtMZI)a=TP#ImTIU`@*Q~?C1^^3swfYx#<`@v%OaR70F0<}6|{gNwVK|&z1a4sVnVvb;qV9k;Z2qjEdC7gmB{@e0Wp-zCd-<aCt@Eyqr?>uvX6t+1YMuLoF>{bNfRi!!aD~`vk3dh5+V(~i;+P{^8tW)GFM8#TF-=BQmf)5(bTS46MWT;kSV4~L`2;gX}d(JeOG57?l`C6hJH-;$rxyH`rc#67ZVEeiFt4)YY1#qCphRIQHrRv70gJg07fue)L#PqV0c3m|;kZVVLWd=1gQo0~ksa))jkZ&T6!h5RHIDFfvpzuB_p1cTUH{7uJmoI>@?8RvQd1{v>+4jNe=Q~k3<lYe_(vGM|fM@DdGe-!LB)V+u#8$7}$}t<H^*OYlq-2_6!KgGr)tRKaFhDzEM`DF|Istw6R@f1#7Xa-$*O4w7TLJI!i{A=q1uc8mvN_`wbFv=64GY5fi3FDq&r#GXXFusJ3e06#<myUHi7f`uo+H0wTUaAt95b=xgZF<kR3)jU?9_I(pTPn?h*E-dRsQj7eTv)w$h-wqUQ{jCS-{m?U=8ohu2vR($kL)(7^#!6K73yU%QFM3hXedo0p1K6Qf?~=bxBIPW%mz>xegLS)Gd3+MkNTC0TcYh>tPo!a+Npy4pL*qN2+;BvCj1!k|BfDJuJo0@OdzlJmSN3`Hshjs+lgSYmANheOyV&g6s;uAJ8Q3KkO*<a5&6(ai&6{bcQ4MtDvyl%0?^w-@o%ir-I6aa>v8L&u;|%^p6|$G8uEx9*Z+=KLn9+5@l4J0jBZ9<>}0n;WwhY?9q$OJ?>c1Ub)~)*x?b(orKJpjXUw5Ut=`l;~7H?&7a^<TCnt#TN=j#1U2W}qWPCbp3Fb@%uefZxZtOhYr(&%h-s1Yb<3Gzz@7t{5$gSOUs*zqY|YO?V!<@~5s~xx0Yz7Y4`K5OHcLwVo-LOi&D7&oyEA#Y|9NXG=}I3g`5u*JIWt)i&uPy*QN|m8`x79H)YOZ#G%#*1J`K&EJ5K{;xbT7S{EG<$^MU;xEmdKE|KU~Ei1k7xb~-h(vSt!?6bBCE&AZ}t%VT!x{5RSdHvqc&_*ZP6wRJ(GzZ1WIw+qGtl})$m>gYIgPd?ldINZp5Q#?`Qw#_jj?pNYrn2P*Ym3<ai#A$*x_5c@ze%xm+E=!Y7cMR*ON95!s2h5BVBiO>eRFEGQu(%DohL^7h!G#Ks6KR9--qe$-2oN2GEr@*Nr^!!jp!V!Ka^ol<9#kOn{#g@S2A^5DRhZ|SOSKp1Ags!u2MjCpte|F8zQ---=U+8SiZXu%sfsO_3CYp90`mO#ETJ0J3cS1m0&awrH{c@4%lqk?;9D9lWeu~JMj6fl#VCDIGB+Y}h1`jrGmUuSl$A<z0KbsGsJACycm;$+@|CYIsmTsU(9=V_PEhjkGCoVip5yZzj-=dpw>zus?7_c&9cJ-R;Pz2Qo1saY&sy|DKX{4Qq5%k12PjrPMmI&jj+&W%ThQM?;%(-5q8l|Q?zVuoim`LS=xhBQ>eig`(%O8U3Z6g8Ta8AQ29AjA>lg;f4_lo%2Nw#GVA+G4kbd(e)?&h`2bna4Bl!5&emg^C<J}6t7bt1pAW8PztaMC2Le3^bqTXM8r|CKgoZORvFF}h>GfpZYm$7-Mn#lJ;wQr8I*+N-nxewI%#z}uI&;WMYWqm{1(|Mfz#P^@QyT*n$n}Gh`Ey1(Pv=n#N?^{Z|rn;t$-fAXHE9oPDOepzlPS}EW&bB6S%PfH?UfzpZ(iYrAHKVQmSMWk2?Cwd!)rlO^<wHQniWoJ1kj{k&Td`OSVMgjfri?-ByM#-LN3UAM;92~xxp<(!uwdJ~nok+=DOuoJC!>SX;}txsR9GF^-Zz8s{N9ML5ywJmns_Y^Bz@IWX6)PGB(Mn!LHJ>^q*3gHg=C|{e2m_F5qCLChhjD;R&jePNVKy-qPExhIydl}UVCyGDabo}Oah~lUpX5Yd(J$GHy6ckfR#}+1|U*bA=yX{=aP_GmG+FQI7m`-pSDVo+?rVoVT%anA;cfN#+V7MJ6iub@0b;o%pNzKb!p$A|M?;r981j($!lbKh<WD((9=Uozmj^$(shu@@FgBNSaC$e=^=i)fOvR-XEm}C<ft11dx+>Lq{@yyM1^k;u_PBn`X@rdawwPpYU0RZ1F2iUOS+j<82_OH5jxC2*F!2c2t_tBK%%C_i}<q~+wB6@T=3F%mn<W+zN;F<OD+!~S!fPEpS7jwSD!P81SQZ(*9s^Li|Hd-9XPSg#^~t9n12XwIsol;6*&4sZ1W%Lc*-9lDlZh%lj<hq4-u)Ru9YB*8ZB+)Re`K5JR153iX<ZXQpq!j%ZfyVr5OFhaNm-O)c<eSI4B*mzUNG&D+HkbOKYq2H}kzAn4?d1Z-|HdTn}lK6D6JeK&*beAI(;mC<qZM0AG^p`rAY3`rS0E4Lbk3Ice$Jni0VqLxIdSCdj~R3w?tH@2YI6V7%+{O|DVD^ucm*P6v1^Fa)sdL`!kEz9*q24<##*1qN?IZV9F-0J`{C)ayf#@8BmSQ+`FG3av$2vSyu>9E5R-rj`c+5`2pKAO}<3k*d0h>P%EyaAP%?-ZbU+3F=N}ENkkQTi`3>-(XD&bHjY*@BvXzkX!XFnwnwTSSG+28JR_v<_95!F7r)7Ewa&4)4~2^?gR5A;oerY0g4Utv%46qwDvQ+g6IVk?C>+m)+sa1@1N17L1@0hQv?ANfeEtv<zft3i8w<*OOl|y$Jn)|#$)^SBeAp)IfVOxiW5iBNQVIIxPAWhpM5#G1>Ys24wXU})967(7u^V^a+Dm?^-!pNgdfq|&xrMuq+zgN8dLE+HWDn%miJetj!fyoP%WY2P!$?ghE&yU9@Kna5#t=-*B0YhTe`Jnzi8!w;m!nU7J;D`ANxC&VJMmy7q`avjMKT;u#Hzk&$h3{?v<nbFh8tQfZf=pu0icU{wjFzLi-F_V0;#~ow_-_Vkjj5R{~h`CKTJRRK78;ptlw+Se_I|S3{gY(Ouz+YhzGx{&X<gY#q$0lAS@D5kBfGE*0qK2nH1(@4H8-{}|eq;YKKkGd__=2n0dBOs^*&CiUkgGRGZqm_t}r_E|LlJ=r*x4|zi7!{Z{;k*2zuE6AhU5rhM?=leG>>%+eu;^yNckcd6O6C31mZwv{~=3VSAVT{=g5WaU^IAFT4Jew`7T)T403wZH|9;RVeKU2%)R?9Gt(=~|+rCjmTDKTBm#Vb}%B@8l5e6*(Rs{2VaOnim&8&;eS!na`r)8bGd6z?ZaJqB!hq)+4@Me9?V&ZFYPdCteop*tBeSOLaMR%Yo++ZcUv<C6+}?tKYy<~>%-l|WwUg1%xgo>z<5L-^zp=u?KhMGyFawHsn{W8n_30iJCS+!&mkDHP>@V2N#6no(pzhc4sGo4T~s$a#$hBFvVz%9I_SPN7%mJmzwS08Y4EJAPhM81(ce@!wX4?v7+o{;tpqOU+=rQDJ#P0OAg+^_MN+qflb_40#J&gqCnplRhy*7l7@hQ}LjAuzgfQNk~$M9Jhj(43<dr!!37j4C+rPi|Fe__Zy(>hkg#b#dmO!Ta2w_N%-UYtgjUeWo<R>qsO#~fagoB0$NaYk>iufm|r`2E&kIN>^!X9p@TO4&<s(~3)2@vJ)GV&fPYSI9O`B}e@-e-jqK7BB7xmTM)%kj)p!hNE=pa22-1^OI^Zx_h^8L8bPrxxIY`Eic>OX+p_#gOj~&E@m}hQ!PP!KmxZ*MeVC|;4v8a}eARFNq-@E{Zb*aO#``&~YrOa?GZwOyp@6y3w_W-BHjsn_8g1!=V`=*En>jHsTeWn!HJ7{azHlqKpP}mTBilv^(8f}@ghA!{<1BRLo+MVD0A(kX6RTj~#w})>o&1?H7TI;`=`BZA;g1XZLvI&u>!#7@`H{ij7fV#xtgRJiqk5MtrL1r^1S6*-M#W*X_aUX^eJF>OKkvxotdXraHnTX8$uoIqi5e*Rg;YMY#kQ}}ifzMFHUzV|wf=8t3_U!`C8}576*kYK{2;G?FKpNnPQ~`ou<?AHa?nz~|;Eg^1K_>pmW{EEy;r8&Ki9IOnq+l$P)4vVDNE0lUKCNAU7?dKDr+4qCLop|&R{t}65ZG{}TVOPwNUuy@rQn0@`W;n+fKM-JlF@<?1W*y)X^ytUkGF`}V*jNf?%U@x?VA>F@PiEhCIAG!IKSKTZx=#B>tbG>PDOOB?2jh+C3ujh5qUvz<v6({Wwnw8+`-Uq-?UFLXn`OC_a2H~072yZ-jIN>=7<(Gb)-g(a+cI)4}~cpsR>AU7f6a40WPz*WK{hL$8w2K83h^*=pPBUR+Pda5Uj?EhQ!cGFY(Q|GkckeQgZ&l<Mz~SP_F(RGJ#Ze%`Fxh$gxmLk8%rlfi}72D^Nn!PT<vJxRG!2!K~bT+_uVymxbh&xaIkL%k1tbkFn<;a<{yEAdo|5C^UGrDn7Sb@efBe_{G8^^1V+mj81-1Z;dR@wilcX93S#pgMFpq`6wPcRiS2llS@I79qZv_9Opz`NVc_cnE7cKx=7}ze1km9g8vmsxQBG_f%ukr&=d3)YsgyGQ1^zxhNV_vizGJlXzIm%B*rXI(bJzoE<y{Q{<0n=>V~0EL`vN2S)y%qGJBR=2C@QqlXL_y8+N1Xma@qRzbAQ_L#cQYu4(<?B>G+m(eYIKn2j$4SFKmSec4+O-dZlH>$GnR@Y1E}zT|ERFdu6qGsf}GhgT0%G_xLk*+oK!QXtg|#+F41XBcoL9rw$`(9NWTJxX+6khxh87ZZa-gF}zq#~Tqi^5D&!L{nH&({#wb>JBY(@eU5<N?y;040@u?iQ*Pabxg%0LlI_Dq)w^jx<D`@wWFWU8)h(orAV^}45;v@keJ=$Mv%|o4b2%f2>r|z=_pEu+4#a=nM9!^CoOqHf`IbvFe(>j+@1!ho<`NVUOTM#5x5bPT&{6D3=eX=ce=sUFzF(QM6M`W6R4Ld+rxbVqT^y57U1UNLbxq>j{Hsumgu)biRBAL03(qPMS<`7b4%2!X=Dpr#oeVkWLg2>X#GfmTiCI8$yXPCF3k|D(#>5sMpu{bZ1YW5dzG!GiQns+K`$o_AKIkfz4x&ZB?B<(W}&`ePp0|>nwrc;4&rIjY(zk9xj!Yq(ZH^CK(6`2m*9BU{;eiQh<V<3)`nX@be9m;qPTN#x6?QFSN?Hb%O>F<-IRQtS-U}9QOBJVhb@8l|I6j|6k+s=MX4<-VxF$$U5+N%10F39x^(A4MPM^v7Vio@%ERSgH(#bKp2(4E^=P|YaeEj)`k+hRXmqegN{@((O8a~iE*K&(RKLZoY9?Mg5d;LxGejrNi8sZt&_Dt+6b|7jTAlUOS<$<hZqM+bX2<sX$G*el9Ujr!j3W4GakrW#8^Y_$Hw<h53vW+m>=k3zUq10oMzBhqxEwT5kzNvV;dV?*-Fe8<#i%mtL%Y#drFm(yIVLS330v)~_6X#w^15J?3gKUE`b)(kLaolp+%e^~GdtGaIf95oWDhq+)i%BVngr5;baia3%W$~Xf=VMdyS_2bJc0=qo4l~Bct3jfpi*()5@8oAsOfYB8k0XC!pwNT4sm5~cId>Rrn`Us37%iW@d6Uxz+em%-@JMq3H@?mFatv+b4c><mJ%vy<*PZvjM3$CH)KD|Nfut)=9R%kqZZ^qfK&G{EITDjXN*Jf@g47`7BZVKYNT72UFSv!6dGcdtuS2w0C+V!P=@>)8r(Q%V8pl&lJhiFAz0YXOK%fwVNJCXaR}5x80IZAT2_1&pCK`*I3Y#Y(BZ*c-t*L4FWHl!U<GBzYbT7gF>;`LE3gMs*6#E@UxNYDSZl7q1l12kVg!IC%K^eIjii2_ay928q>=8Y)`iIcog5nEr^+Ny&u_W*MDP`MmP?4@noFp8u9)O`449}Y2t<J6c~b&H==-+Oq;;5ZT^+!UcRmxARS+$C;+%A_D@7_n2iD}-3Gcx~;cCEK2*fEzLl%_K=<BE-1+p)0M6=0qmnE!3Bs8WjEA}s^gFVdi=1OJFfT&(4nx0O?@5qSU7`P#aB1*$><}<>a48Cs{-d4Dld)@sGLpiV^hOLUigJ!f~!kyzkQ}PB&2|B*534csch^&&h?57}ee`{7}6<^OcEmNIk+JS&<GEFsD*id{Q=AnIVb?{-;YZIT_(aMre5mt2WQJ*R*C>W6@f4Es)6LG5t2%Ah5vzyQd$L-ctohGoMpQeW;MP&u3E=%E9Qk<b}S?re%8mObimfSXmj%J(Utd!az+A4Yw4KfTtOukzaGTi}^GVeKaGrX(}ldBYkZe<w!Q<Ss_Gx6diF;sueIme*SD4$viE_Js}4-dl&*DISnA^h8Nt|uCX<lbL3JM@oWEPK+hrD`<8iD?yrU<IP-%cXSHMeH_ajztbNQ5o#^`Vk7R#2uDszf6fB9doS2@TcIEi<T*y1WhLQMu~i46*0;hSm8pAZ4ZNkV&LB~K4$6Cl5m)=^8}Ai`r~kF%<;w+8*3G&4!|ZyNlVX-f(K5aQGl%Li(fcm0K`6^#hd>}2bpEY)6{tRM2Ct$IgbT;he{w<9*u%PM$6*q{r1Ey5eNS2KMr-<P;9F)y`Lk{tjzH)A}OE6GJ~e0X=TskvM_ufu&J!EmECl>D$v?NM!}z|Rp*~Kue?skFZNzg?cR2%OUEo99rb91kt`y$dI9fT;r<AeK%NiYQF61BFBZSR0%r~wutLis1{rt^2!~Gmbnp>0zOoke@@2uqaCW<5kWqZAcc@gfNB$-IbN^CIftEB8FZMK~Vc^z)h)+G2Nm=WR%)w8L#`wMyWxOXJR2PNwo9htR`6a?QG6_DzGUN;8N-_$)8P1?s6TD75lw&d<Vua>;xnIxTLYUmU)(s=~eId3y+$E;F7u05vO$}lt{7xaa9P<pHRE|eB5<h%+*gAu^Nb?L69<o~38CyEyVO0*L&bpsPyxXN&%OC(Lht`VK$pQe7XS1wl4K!LPNRbc*tW~p}Vsm{HUe4YqQ!H@S#q>FSmslAG31Z4|7iPu<tYm{3K{#nQR9xr|`of8!?}o;TFg0fmbzQM#(i{kYHd_Bx!0hLt?+Ys*)gNL8{KE33)mRqyhIPeUyTYLumn5<W4RaagFmo`pmoIMrZiLf*g3LvK+40mkM$M!Hud0(|;N!$$wf_uww|*JHhM|KVWI|~A8)l}34cnJHwC{Pg1oQ}FEhO-kU=U&POdK#1sq2iSVC5~e;zE#ylNdq<WeZ(tYKOq4V#?_7UDI%oUPE05$kBux7Ozyz>qylcQ;s`KL2{`&9m_m!LeO;(#bj8bG$23rhb~0tlDcQ%aD1@Ph9W$uv=2yIRlM?y=mgU&)(EcHgUP6I<3L~05CkR{R5-Au(#S2xz|iq<m{NY-)>x*+T7T9itIUHuadE>gU~_qMR6sgbPyMHN|J>DjO)r6^=ANSgZQ}ZYD~VlRceBX(7PPhusk|zT+5!i%ajdU~iDVu#&Fj*U%a9PT7$`t%x|Am#DTfRu5h$l$)#uT@JX;&J{$p?gGW^U6y|hFn)smC9&2C7Q`{BfCXF;7GV*LAS?ByK138C>&Uk6!;5xJ^>RF{<ZDB$q{+XJ0=rbWMo_Hqftul!t0?9(L7VaBmTwgz0g4=O}Tq>-rzAtf!ZgL&~vbZ(=+tq23A`gD0whGxZ{i2U6(=BIu2xdo5LS`PWT-M+90#F&9;r@QHuHBTJA7LBq5z0^Pz=ss0g+>g@%MX$IMcdpzV-i#2KG-Co{0JxhMUEO+<VBXe#hxXpUNvQEVcu*-J%s;7o=<q7aW3P6;eys-)`1;&B%{Ar8#ACu;I>r+|zP#9=#2+IMDbnPvyKDYjo7jLVxbZQx$ej{e#j@R~*V8y3f;T;54~iwgu4qV8G~clx%$*lTN_QI&3)mVELLP$~UmZijcM~ckiFDjSiZP=d=jV&IlqfSkZ1L6)7_7h19*$9)H{m+5cFcc58?6b%_$cEApxA#fEnMR+ASQhpLek7-LDI*hZqg6D-1;oq*cJPbuqEcW+!rs>fy2!@L4!MK6@=_Uw{Xj}VVaPL7Z|#T%Dl;cE&<90rz0tum113^kRIy+?yv*?EFi-82ZP+;fr0p!<}Uy;GxCrQgz)hSoWyeNPsv+@XkbKqA5gJI8RqP4V;Ts7&Db<lJ;-ABoN1E$pFlk<=g%dU$$jl1`fXLc!X#15xQl%9$Jp5DxdRUMzf#Gr*S>DEiPr5vUU5D-Q4d>&I>z@gy%?6waaSH$MJiNzm4hj9MG;0kd94&-n(O39y=q8n-u^}G%m9|5@9H&-vX$)MY&?;9#yTXW#s07kWX|j$PHFY;1EQbFw_bzz%HQfZ@vSre7?oGI4?!;CIuZ#;9+4{pC%N$2xA~X8g-2<0)OJhBzdyxfd`<1ev^fAm9p~Go47<sS2@nh)S-DcfC)KcH@JzD}@Kbs{ACSe0Lm4MFBRRMxDtAHADvCW!BRdH+MBd>h(!=FLRaR7lhi!;fgBa&L$qO4B-2U(oiCFO_Joch13WXUzq(I>iX?wCmiSZTv0m&~Ge|<*5?a(7YbP_LZ;}ygP(<^_MP@nL5+-R!pwJ@RSb1l4MXyM!SI{dIbzuRY?v`}0zsZ;9t1zVn%R$s*)20b4$1H+gE91C6VO455!P!gbG384L2IFtBc+S92$AqMDkI+XfZ{#iQ@rjjG#@PP~N&o?DJ)m9V(C>jhdh=1RL1C_&$F;S}RJ+op7Y|Jm9Od`Y3+rA0RdRFv7b)==k$)&GHOF^bxsnKnTugVI;*nza9Us2GaR#~ZYEdlH8^)^v)@5__09y~&!SLwSL5{d$k*0f&-cqN(}r{2I#_ead7r2ezn2Cur!@#bx1KSGpQr1_}*{xBD-kqdE|Y~;<N=jR5YD~%k-Ho{(eHPQ|DT9YnIU+Eh1fI57>jhIaQWvg!QvK*(>K9@ogKae<(&_k^9g_sHr?`yOK1vqfb)f|6?Ci=AML(BY?>`=M`)0v&lZO4`$$=bBn?@jhq&cT(S1wp_GQ01%I8$rKKo591(9zdcyVRc8l4ergc%DUzf2Z>w+#|7*Q9Q4+F@&M4iSpBrbK+o@Cey-({u<BUcLOR58*IMXAY-_1Xr}i;Kcr&h~14uJI-vPdBT$YU)^b{g3cC<Ob1kZ{0o(dI#X1DR*1^rzEY+~)__I}#aUi_h1QxeE}4mRsRp;rV$+yY!Lh@3EsC|pQXa#DX{#ha#!!`MgfKWfpO#J1zT_Oy|pwHTYTwbj?2{8(Z@E)4s2-ox2KC>H$9!7NV@=O6WOg>mplWNt;evgx5mHsEARTnaK%b2N%2{j?&iiYNVd*CVWITeLQwF{(ciy%r5`0ZyJ<$%n^-87$gkZr+UY$b@y=D2WII3@e3#`!9DA>mN3&SI&`tMpYTuXQaVnq-QYcG#@_C>3uR&$gqQ5WFVWPtLvLva(Ou9tJmUTQwXUw6PC+x{HeCiZ0|PI`Hti1diM-1?o?I18Rthjc=6>$^I?A00?Qe7Pk`O+20R9!-j>0#N@5ui)a?jc`k;t2eAfHZ17U^Sfx+nC-phr%rsyx8B9F8VPbzj3(+xjBGA(gn7SXq%fZY1_a_b*6|LWfukod7sH>|tucR_l$>X8#)-^}{cbeE#)ev8dv9nIxJu03t%hMj=)V>|=PpIk0UBQtVLd~pLdGO>O8FS<)-?Sxn1xxj>g96JHXjg^1|INgUcKFlOVZFUoVQD8SOT9ei&&`A;x#SuCyR`?#B-d;{3o=yplTVek&&UmMj4>^PUWk+ApN_fQ$Yt$+x`SwInu}$9mo@s;Z2#7k}OD8p07Q2k{@q>}-=l-$%z*>qgoRPB6zWxb6R#n;k+QV4G*2G2{30}62bGe5%&4V;@7u7<=uBA9UIMD+N;a3<LCG62LU^KyG6IvQ}U4{HfiBKS5=5VY4V&utmoMWRI6)XRs1`Hk4ILrhGZksM-8=Q)Ko_FnHex#O%<Xou+<-W-|mET9d(OQAzINc`1OKeEvHr97X)Ug&*Hi*@m3*47eJP*D?J#$K-Fc2?Zr}&Bw*U9Ps17y@JhB!J5fd3XJ&iH${$=$0Q60Pay&xXc<HZ(v1e#{f0!pu$YYhb;0cTu-YYnGy9z_cdcFk}_gPkxnBR!|Bjgq=vhTn~9n98%DZ2a%__+<bFe6;&bspZ2YR@Qntw=%XXsgSNnucq{OX=BP+7JkP!d4x~L4s6ZzmpnScv!Yss>=)9tOgjwg3laV1SU!O7=o?6&f!3%K?Wg(Lf)};^*ps1j%bYbF?iCn`iS6rt!b9E$R=*SU}%4@ty8c0WOeH+dPljICMW3MPP%?L27DdSaA$B=4q0dr!&j|Vd}F;`YNW^1_=y)lR_B8=D*VdBpvx)X<@dmcIrB=xQ1tB=dT(I0Apx;mA0yd0LuJfpO;MvlLlS#7|-0p2#b71V=QOhTi$S7ff^mbF4o^x4{PsVL|luz}HAfY8PCPn<c4;qoskW2prI7_0+6>>?<w1&|v?<-WW2j{9F_xAdrKgz6%|k^_b{n;MbHi5-p%*pfT>b2-2XKADklgHk~gkJZ|NS8s_4Ud)fI8ZuR~-=t?u+R6inm?_ASgRo1k31YSbyFd+vQ?Q2$OWc5zLOS&E|H){uJ9!0#_FF?M=?}M&zIn?!HF*+W&7-gjhd8o5ivsb-gCcf;DU}XQylRa3Q(%~pmd30wOAclD*bwI*B5+l4ss`T_aLJ!vZ2tJn-+n}@+nKMiD#@R=)79_90kNLH=y;y$1gUmUN^G$Rr0ZML$>T#5VS^jZ4kwq+JjD9`%XDjEUFyPZ2=DBcdg+7fI|!a`Rv_6O=(mA=8>R7CYILdbobUwguH`D}90k)VPg%QD<G93>C^zK#yowx6Xf`Rk&b?_Q@`hec*BAVt^1GsdGCBK>y>9DsiIZ(Zhje}H>tw(%lq4pcgr!-?6_|)f7jjp(k%gEXXIs3YdY3(4jttBC;>1=vSJU+=8=qRdtW6{q5wJfknZ8u{8*#js3c`b+ad@G}+utG3y<Aj1I)b;v)aMjysj)mj6kVrC<DY;^8cmQ&T^M6;-|}cAqgZ@0jeDqY%+DKSxDu)bh6B<`pyC7R>p){W(I_M5jL*`A+wh!{)v&>@j@32aR|6kM=&<1As~;7Bv_uxQFT+j|7CCt;_6~C~R>6!@;milF?B~=rxnWK1VK$j^CEv-r`|iWY?LydQtyOp~N__H%60@dW5kzqk504hDjA^5QUTmfOWJc%0SHa#Z$>M>wNEjdNX`NA*Vxf4_YSYA2BG7}Be@|R5>4HC~ONrz9^kh5z7VS!a+!q!BPJX%?D1Grq$yvZV?}CY+)bq5~{*mE$^RD*Vf=z*RZ%Hdy4_jT~mc0NyD1IVLNT~Y%rI&4j((|XCZ)cSZ<Sk`dWp+gHm3jT1jVB*rQdMvZ(mUsfS?@4NS$^KURa2p1C(3|DH_U-HJgU}EPS~u-jI@?+&ujJ<dppt9zG;b;WF<Vj2UCNO0!wQpludZ&Fr?+Hx>u29l+hP!8NMyG0N15M3P%GI;4;i3G)#yLX*|ACAoL=npp_}AJYKT#VNtE*t~qa22qU0BhJ#M6l#xEMY?!>cvQ;8a%7L=go|r^sBwYh4^-wEA;7o|94e$_Rm|SS_G=>R}76wd@mW35s?JKH<N^PZT+^ToM1z4UomKjv5|6NzC$W5DeMs)8)NR#6RV2m*)nD+vv0;B@90xL$12)^i5)pLs3sJcllh?qrJCux^0l__~cFsF*hWNEE6e~xKvW@*+^b5P%c07xxrY+=zm%*Miz9k>RkXH!9%G!8VHX-4f|Vih6^NP=0~2DY|yP6`?qlm*OfHVrNwFbKdNU>Im5mCCGWUI5Trg#k#<+f!jtgmLiT0)s_DnXGOuOpXPuv?)oy>RYpzr7)O?U39t1Kr##_gNWH<NM@4Q>T=;VBdeUO*j+c2J~^YIKKgk)LXV0Wa?;<wgD^I?Z~e_dcP>T@4BO2$Dc!q&kC`jp-#W?|E785Ni##O~X_JTj;PFwSbIs&Lx@?r_t+~B!FDoxTC~;nC6^T#!Q6w%U6d3uAk|KHU7~996$mSJFd!%7}k;fclP%?4d`q?E-!Wem&G;9yt{~uq!haK5BihIp1N+PlnnLO<O2t_vj#@?$;-2IcWzcGBL#CH|R`@|!X_6;__xA$UucS|}FC1nzMXo`QUM4q>#Db6J?GLe<{@F>!;`0kmTd;VU>$mAn&(kk!0r@R<tbTQIoeEs;FJtYz&@u78N&AY+oocy0W$wc~plSCpVzUPukd@%y$d#~L^cjg<4OpO>b-Q46&HsToDNu*z!nGBK0WU+E!Hef^2e5m%LEtVRB)wjEmLSUpO?UXt+z6PbHs?)rf>MpjZ#cgs;l`c3<&yCWl?PqLA0;92CJnid-%q?ed+DUE$NMC2>PK*U3LTb>32Knm(n-9DG`y=sK#6?Ae3DQidbD9;eY0ZkI5*U;-iiwI(ijX!@(`ss1tQr#qjmZWefJnDFheK7`JSWJaO);c-wK)X~>*AAw1^vnrb;Ej_nhO?jYF>-{cvu!Q?OLo_U@nh`P7ekFi0Z{-cN?=(m<toFm<Jzwi<u^!Z(tlYW`;p*B*9IyeJFr=><2#a0T~QJ!Gz1w&u98%toB7+pLER^HlY&($+B@ZGo>IxdrX_NW7>T2_V!(qzWe>TejXib>&JWsVW@7tG9J}46{-n}%wcNiCYQoAb<`V!$bep8Hk*w`W8t#dxW|>h@v(*0+5&q&wt$Nj&lxvl-wkp|+eKhQ5@_E%Hs*tI=lrqRWuR`NBvUY9T?Ky8!}5T-Fk&W{O;%0Qy?aXB73*73eZ<1Tf?AHfP*YW~yc{NkD^{X{b2LZg0Ffl^K1QNr9uHG6fj!Zq8tKMOvfAyO$K&xxmq~^?YIZ2~S&DVH#wzAUNuK4j%3@KHF$)Y9daSd{lSSlQWLmiQ#=lr9KFFr^&H7oWXrabbl+PL%uZg{26VE$7^q#c2L#A5Ek~@^H3e-=O>hyNwiFCD!C{Cr*#-emppx=P>L@lO1&Ad`gRjEhzSTl5{(*!Fj(}|R#dNp(IS;}S^C`~m1HC54D&WtPfzM;vbG$^LgrL$TbFRW?qeEs)Ja-cABX~RlGbHOd>DfQ28HD0T#B4qhgb*nvfL4qvxrSBImKvX#@Rd!)opQ-U|AZTc`x~d@oN0ZWL2I0&|LDPP=L(=ZRsHzFH*{}u>5)vvfJXBzKV9m|XS$|)E4>IOw%oDnqF`yJ+qwOh%Ksy^~)|$PUX%QcR>HA~Wv85Pa6tz10L^X}Bopq-3G{XJ&r!?YQVq$8JOvVs9_U4TeI<-*Wx}=ZH^3fm@r4%TnM@!h^bFZ6wEiQQUe|J+N=yVp$Haq&+=}+%5gJdLi$pYV=k|aGhU6wSGB1!UiqD;r^kYGY*n$nak*h-}mUq|gxsw11!GRW<zW6hF!aJ2>$ha)M|jA=u%uN?9!&`gNtG&|HW2!~5(&Wtrda25k2^uPcE_OXEk>_Y(yc)$P$%#}nQGa}(JB`gG|asWWagflZj%-@eMuM=bZs2VTo&zo<{4+v9&?H?9S);YrjE}+f*K_cSi65WD?GHh?J*b_A9>T1<uS#ZN%3EVI8+o4ma-cS1Ch^!J-1PIlKAB^oa`gSx{`x6syA)#>8hQVV}b~AqsxfrPmNtt8y!d}Ro$#}f6`Opq0qF8I8sn#}Sv9ZCVjJOqdID<c1O@JmA#l(WvSGB5mt-EPcfC-LuN}~F;fq*zBBql%;xRRKd*!BkX)#<GCYE|Aao#N#U8g76FO1Z}%yObOvc`;|%ZcRLzw+4m_#F5(5;An7u$=3QIt*sh!i_aVZ6?lHhmIHj&(a4dVIjIfw?Zu}G^1AQjL~Yxt&91s7$qo<sG}t_|7Yf?-C~(FRb%~;L&dyNC=OylUI-O^(IY{S!YGmKonAoF4-j@O);$Y4wsvMM=gVl=F_#TowsnKXW+FXM4w=sm>(7og9$IP!ebM=j~|1rz>o`deW2j87@FT#EunI*TV6lZFfm|(>0+pNkg$vPAwwK1!Y_WHi{@$-oqw_UOX3C?j_W{!|*JAdPc{&N4hi~48~9gsZmfd;5kL=h(K#7Y|Jf(?XDq!G>a)dx7>@c;k?OGM%Em?9v3D29w>c69c+l&Fp<tvW2!#7s(8_1K5HkfoXq9tn>v2WfU#bec#ntp+Tx3js0lK$;*b%kAk}i-Qi<6{Cn*CeLQWvzd{lEtX}`bqCtk>phH}7^|AB11kxMdAUear(<FZ7;5o!DC<!R6q7SU8RooLnQmB~*`}6mw`yf{dwEJQp=#e#bL48H)9d3q3E#{1f48Fd<_28@Fg6Vg9row1-)sKOJ><vz%>U#&e(kcKlh6PB@}qln5BhuGzF)fJ#&7%Kuw83Zi2S01F@Ai_j{Du0U+j;t^~>kh?w#K~_H)^?eT?4GLHG|o$^E!FmfcQD?)JF3#{>E^_mD2KbFbU`ear6m4n7ItJBJds=N9|HD4W9<B|pcJ**R{=jNx-9-E&aJZ|%v}(i?J=GP18fD719&;qyKy{G;^uGB)#0$fNtX5IV{2{iBo)-vbBbzf0J@y?l_D%l4pS(A?wbpvSljo0)m#JF~aO+RSXk2Yuwfd)?v#$4_1`xHoG~X{g7OL;{g8Sr8yNa2{|TKpHf{WHFd_>IK_Cq_YDELOvCdZ)|Kvh~t3K6ExiKfE(daFoAh6Qv(GUztDifJ>q&%DaCXW1%<k}F}{zGiHXwBg4kTZilgB*W**gOKQme%y(~&%>1r&JUN4R4ZtO;NnJ$Y$GbEiNu!sl^)?Gi=bqy!)!3*6pY<>IQnB%|JA?NIQhDcWw^NigSwO-0%B-cD83t>4AVq7Pugvmyj#MOsLlaVR{?b(TdYIX1Z`?))=e3Rg-^>4_;xJq+?h{>_-09C_hlH}vZ@x9(i<k+B#@xS?lbUuMCkrR&<cbBdz40ZpJH*w9q>yXsFs?w%BxOUM!dMGyzZ4rwj7Dt#qG7Pmi-I~mKNlzDVo9bO{i&=}C*`{jW*VVgfg4!&9)ayeh<B+V9;IlfPhP6H!lcxf$36eOL0NW6;L7j5`-@Pb2v%_uL7quwbY}T^bY+3~78<qukk_C+n5+S983>}DPi#>}W7tw{r0^<4O1q|ZB1{t-M1d}i{j*+%;^G<iC)8PcAl&lmuX*QAo1fT%ZPyietl1ZfDXe<)R!Z1(NJwjrO0Vf0N13I+cg-wHrI$w`If~fuvc2qoLuktD#4w#Mh2KSXQ6~Z*4#*MS}3flDAY-k4f@&l+#vb4VHy165`knPI53=v~!_{}TTYF&c6hpPl?EF<MGZKW~Vl!gw_s{sHBREY$kX{w-XWjHD31f|i5cTZa>mm^tiz6aHokO{T)GRHccleY2KlOV4pGOQ<IqivtkF%0*3+VUJJB@EGm)@3zgFkj(fOFonb@APw#g~wg+vp%IT!#alPI}_pZC+l_&7rl+iFyOIA;l1}n4Jp{_p6V?9H=^gMzbOE93qHDFX@LQ{m8OO8p#RDUlVX%b0XVL)3uOPA7t=lhHgn}%l;`D`$xmlmP6t&*9?ltGM~FrFdvNCj7>n24R`IvD9Zup#FH2Gl1x=g#WWTXZByeY0+dIMRfsTSiiC@idnJye4kD%vVqUY#`g|vk+m#Kn2&6IrhM_dI9Rm)g~Cls)Kts-WAGZ$dd+2YThlH$htz7!N*C<fRxLkxKQP^Wmir#{Kt(FCy{+}?FmN7du*GB~c{CzXCrgd$SYs1o|0*Ow8nO_IyRAh1oP7SO2OsoK`msq%GEEn@157gSOYlFulkiST_Ap?*|SIFd)2;5~_;uF6Jx9&<WtQml+w(k{^Ecv2xTh@@XBKS6@{wM4ipKRNFwmh9!5X+KMtWDbUkzx48Zzo|lOZ&hQPs>i79$sT7YTY^-Cd!tuXzryho;kTiL!IIh`#KWhTj5&k!uRNxRf&xunXJEDFr61`B+o`qK=s#3x65&Z>qPK*S9q*<6?=xmYCKzV{_jZ+c^ZOzp*ZE2E;Y*SoTQccZKaY%yy%ORxbiA@8QlX%8@u!NMYQv-SMV5Li(JBvSLq|5uMqUO9>68q!*m~vF<=#>WnBh0ZH$X_Y5$W^4YU|v3_X-YLKfy|c7swI2H{5}rQMzqlpe6y`tQIpTgzmtO3wGPiJT@dT$4@0jCA=tj^{2}mtG<cN&W8wU^sL_X?;AvFH<QhE`J&(l&>XYHpfXu4FRUX(3{e4V9YtN~<5l4yQ%oo+w5j1v5ts&I-9l<CWo=)XdSU#C01_Nx5(0!?6*8juIO1PDAhN&+{Lw99UB7mdqc25)U3nM%J1j84)WSuKW4?(M>QgG2snIAqBHm9E&63ZR*M*2uI?QtHWUf3SM29CdOHA9=Nma*Y0kKGY{FPbICVo^v-aY1X$Ph2o)>%D3!|H&a*FmU*I)qp@1k8qATEP;TVxY>*R5)m5<3*#-Y97m>2Ur`YO*Y!MwoTLRtC+yykas#FNdXbp;hD;dDplNO&?lKBNubLkj+n)748j65_N@WD{B0y%#XJE`WmyEc3rOTODwn32mRCnpGnbG*%$Ce%@2&{5y>f%sO-)f+UiR!znl@4w?Sk+vrZJln!Q;ECF|y7Py+frtq*NRq5(mmNmY+grJ<&Ui1ZWf0=AAY%HC^aLx(fDml_vEC`5pnIg$2&eCAMsiWf#AEAsQG>1#Z_FypNDu9C*75Gl5-}cn!)tecXsJ*t0q@C@1kO@L$xE5_Yt5za-?jU}O?+0yHA_M-QW}v%(BA3hep1CbMUr-=DS6K@1k<z6C_DG4fW_93wJKxvbaRXHtBAHp&1!ohloaz>R1u``_uxkd)W@QxM&1ikzU?J=Xt@L?vJT0aNT-3CW~gOsnO|5ZC|tm=Xg`ss|)MEg5IfK&5djWYZf2_|l0&LB1_h{1d&n)`tKtha`IFaj4XbojO^8>PH(K2>KffQ;}!gioH$eizB!GtFk5X-+%VAe!EUD@83t@Vh2aviH<*AKGjj|fNnS)n~Z1k*>ZhGvBAex?wPoNHALaaFDzo79KZr0;B`<LDXiyS(XA1EOjl3u{Gp+z$r0Y4qfC2Ry^61+GO}~jEOU%#`%=!a)R^Eb61(k>dNDac%i;pf7~kQcy)@a}N;1c2N+%YG47u#SRvcyB1w_kK>=Wp*%GXCkO)vI2!OYv1P_8qC@7Ut`_w#`u$7KOMx^F0AWo2F08O8SNc{@IT{~E={lxqJH-|w`y;h~?4!{NUkxFf>L<@FAx5P5~cl>6y|d|uQ#@kGvB4b*@{2H{E{l{Of#p=`0I8kxeA0UtjpP?|L0-RTS-ixUldpe1bLzJ;>SYV?dS?G8x&;GHUPP-WCk^I{L#LDPeGJGP#5ch7OFqqv0U!|N!Ix>v$~brees83Vwo`>lb#cF?*34+*0}W);bWszLmCH>3{Dek8?6cUcf!GbcG>K-S%rBdjoBofzmTA*}v4o4T2TOB0AB{z+lKYIRsBk}kHT8jPA}?93&Djl`Pe-$pgPbm$myF>sCoNAt)5mGN3nU|h&(8nY+8U8?nto6J&i&BDF+<#3lFV(8A$f@+t$=E1L2nT5mO69e0rjwb$hlh`I{PKe<o#7z}!uAF)41pyc`{XBmG5L|Y(J7c%bZ)0*drnzdPsoS`gke7zK@yPzxhIsJlCW4)BZrX;ItY^e5!^K)tS72N|L$_s_gG}^wD2ML?n|qxyD#&}n6%;3SlS0G}wnZBQcFV9Pk6&>O-9srID-@)Nxsx7rS7I|COiT2r0@wT@Dy`alUL3hdP{$aU7bQ_@VV<^2`+`uGxLgyYtTXVkb8ZK^Eef(aT5`pcJAf=e<s>{&f5DOmgQ7r<HL|BX#`~np5MdH{)8RV>cF4#OADn5q1fWo;AOsNMZm$?*peX-Ue#8%fQH6-TnO%edi5wLbkhpl#dMFhlCr2NXLiKI9NZFY@NbA?T+B+$BZSGX++!D`p4(lf>&T9laDoIw3l12|59YcCkykH`ydU;DyTQzx*ZB9=EG$8{3FL_GetJH1a@Tk$oejb&oa|^pg%|aPl*#8Yt-;FpHD{tv?M<^`#_Xx-1V$Gj%pgg#;UH6Ht+`u7#PU;$GntW@79e`NO#ghE?M~|Q|7VA_w0!g~$;S7m3S&Wv$f>#u3<}37Fw0+m;$vn*u3!YzPyxuuC!#OxA<08-=el<%M+|H7f5xDJP?DrMH=x*#-nI0|Y)yP1)Jhp_<NY@D<!u$|cHdaCIP4rSUg&5XdrZT|oBsp2>Wi1q>L>2US{!Tf3Bh*~#!*W7Vc!Q}bvpQ?z`6=DS#Vt`iI283BgP0Zx^zu?^smAaWo0oTs@C!*^h_Wh^FzW=iUJdM5hDhPmdNzsSS4QC{^?<Xfpoa@=K6-(@J)oINTr_ymi3GUeji~;CO<H(^C2MoiX1kiL1T?1NHhI#ONlDB1#ppOKs>XOVtqU-d&msd6p_8T%fOXCLXRC8L&QpuhQdN@&V&~hT%dsK#^Q|?HV&_a+JoaYjD?q^-RrItStG_@U!=;|t@!mTt=ZMe5CRy-%?SMyrM5_wQDmnV#j@CT@SGNv%wDKub4q~x1G^A6ITB#=_8tj|&)xA`9<(8{<EF={qry=Ns%p?!T7a>r2l#AO_8O;es-y4C0STL{n4PXjDa>*}weewC6l$~J|@{Z(DCAQ_<?mENv`)oV^IskW4|ESz&s<hWl<S29_!N+)M*XOl;xcVOAuW7EGA%$u%W<Vy;qkANYyMCQQ5WIMcoppJhm56O_kmz;!%NB@r^5#zNi^d<WIx(h;2}275Nd0IZ)1ByUK>ISj@uHH}ogndiV2Hf=@7kw@V#-1OFAN!{*{R{uMZ-^Yp$aNEB89buM9LHB+$}28bC<HK<l?cw?zn7)zx@uQ49M)01<HJ48j|rV)1PP3=h-aU;78{_YWB>%FK;*aAwB%I!7q;N;AhG^_!aH=pV~K7If&~_>qN9SlCw~x9H~$Hg?=3`6F;guy@w?d<?Us45su${fW~WlZA?-X?36R*UZE=*3R#vyvJYH#eS8Yfl+)&E?uY%z3<cK=_SiY^3!eu=)vffzK!V^5(Ux;?Wzv{7U+XyQB!7AzobL9Tf6;!Mxhr?W0a6p0ELy10PwJqC3)E}Qq}mI5QNtQ&D!iagF2DJ7Fri>b&K?+y=!ew!Cs>`aYqXnZtr)2>nde^^sch?@te=mPhUg+qn_;L;a!Wqih$5TR#Z-o<NlzXtBIpsg`9uP=>Ody@HK;mKylm~(f=ET*SqCcrklEr5>npP<Y3lRg9cg42lKP`j6lklcKm`#rb^L-gSS)<`^l`L^VR$|sU{oT3q6GnRoIUEHLt*N}B%L(!2rWj~!S=qeMNZiqy=Z}vd1u99w38%f<sYW{atuO+AshQ;0q5){eXbsQ83cr38%Cg2IHM2FcynO&4gVOb;8Kf5FplF#?LIZw&+FZTowv*{()On4$U=A>^0>ZWC(vUPXuSnn(s1~eBvuqxhPAI&X|yToLCg6V6Q}XO2AUZkd<;Z|Bt*#pui@}?$X5|YCm}>40i<@WA=H@QM%cYaTjV!BrD?~ZWB5Sefm<EW7y%G)hz)@(rLj=uLqrJ*8;O!oM&Tqh!u03q#<KP#A*h`6Ozw=WP+)kSylaFK$E;M@19OJNLzT$4l)$QgOpFK}({1o@$?@(f&rL4$;~vn8G0|C9pSA><5!{G07Eg`acmXpHn?!8Y*Tpdux)FRYrfv?^0)!2LOXy{zoinSK=|PuJzVZr~1kTuG(ZT%C^S5Plh)U4G-(tS-Qi`gWRn{NQ7*0)2X02WN8(~Zm_>{{J%*sY`6t3dGf1*9YDlTWx!27b6SAc}tP6~I?6lA#Ol9Ek0{lygQ-jxu(Lh8%3bry<ojWDM#ZWRK^7W#{za5|Ux!Rlf!ur?8x!zl&PU~84G`wGzFVK_e;)BRKtS4<K`Qg=~xGLHbMDkbAM9XBviMjR6gu*48o(StB|ZJ2yzJ&qi(7s3_y&213Yu_@KKq%ijsh&Q|H7!$y4g?s`lppWm!7tK=L9a=>|7a8F7?io5!j_kx)Vj32K?lF463EG@iq*|~{=25dl+8}yxFp}O65S?;x5;V+AOIiwNY&m0%jO=x;ZloZV0@2MiiC!iME4^OD-gY+MMIB{?O6GOVXg&`Lkja9XCI%rwa+wZ;Qc2oOndX)l9s<~JtY3bx&kM}Jq?QJHoYwP|HFzZNlJ&>RyOJwsTxq?r3tr4>*B}y}A$2{Nx7V7BcC_xQ4rUn6I6Sm;Y!cDo)!l`n__=I$z@}ioj0tL-8E43XkFa6Ug7?=B_Y<0i#K1fY>@PMa*N>E;C`c~?_WMAT06}YN$&YC6n@Z@;Cx!0nU%|Ib<1tZ#h04+UO((pkw^OBAP^~jtl}(ftK?v={KBQvt;k0TiSG$H=(WCoLkzqZMmW?)PMI%;j77W5>XkIj?HBPXkRa8?w)J*mxUn|)kkY+c+Fn{2pRNA9Hkzq6YTeV^67A75(N8N2qA)=YuRs>LbMP#cMwrR1TTKj^<7cZ(4c89O3kXn>o3T(>@M&3A^IBM)Rr`BD^M0U3>t$tK?KhHhv<F{d|wHDf(&Ms#&B%hSb-~9?gTg5{NacjF{7aK^vaJv@|lrmUzf-Vjc4Qvmy-#NJQn~vl^U~6zOE-&5R<TQu6$+Cx-)aArv$OHAE+YoOm)`k1W#N=N|c9#efM=X_ZB~C4VW`dJ~igrOvN&savM;w<HB#g$=QyUT*b$hSS-KU$~5>#l&x?I9AE<krqkI-{v>z7!AMtSi<#6N#p899h<W;5kaUq~d*#GprXua~r24cSZd3s{y=8gH~g7(Zqu(^5Z!s9`M4((Hjb{W#93?`#8PNuil{k*#`73UV@fG^(q+gCW${^cq_X(<s%~ni&D#g}-SDq)ekc_YAOp+uLaG^+eC`EhGx#>{Gx$nV7>iD<m0E-^~a`9r(dS-u4o9)xIb7V{sYHt%&+930X5?Vm?s5LvK4i!U@iMd+1k|FIUL0nKujce*`O4GigVDP7ui4ydvj889;ePlBe+0@;zid25eOCFZ6ffA+FV#POSQj^iNyJcTRbw^t+sMU)xW8#`tbitzrD)++!BF0O|XCL~jgTgKWTO7z#i*=S2MSWf13+KsxVQ)^K$EX%R3kCC;wni{K#8hgRv87pe5`uI-Z=+hscKuHX|X6(ya}gE><Yi2^u_Q}B8kYF+EUbz1n1nM9ztwBc;Sw_tiTzD2a6Dr*Iwbz_rv*aN~9ah{)F&F}XnV5}~0!d*l$df<}H(TPX*(JBFn+Zi;50Ip9+v)2gP0CL;&(S(IDTi3o@m)NQm*FHFR7xnw!kUr-aKjubj5<fQ$`RJJfa`>#+0SGQB4Wy=)#76if?Xd$Yi^Lk~;TDM6y6iQ;-?IX*IH@MxZ<o@xIQ*CqF*Sx!jM=7RX5Jorf4tr@?USz&ch4#73B<_Yc0i2nd{xqB(jOy?gL3J;N+AK%pfd&)+|<2NrihM5h&_BSG>YD#=^$6H5?oyY<t-2~JIL5oHL?<O<*!0B7oms1h*$vZ_)-c@b&0}9VFM9kVnf<AeSF>$jhm6}$~+N$HqcHtgz?{8kr_9Boocc60INTL+HUY#L0A|wPHO>h&&t1PbQA*Ydf>T=TF~cR<@o#9OSwe@wqq6srSN_%^*zJVSGunOL<&gI)lkUUiGH6;8H@$;|Bn%x@j{;7OvN~A;N`t_GG#OK14sb^Ii-*TtPb8Ty8hWNs(e(DNEqCa#R&qih<vXESV;nFI2OA0G~m>S_0A>EOw9yJBmik9qNh45z%bpmDeWK2Mh^iO8N63)GSe~vS|iM%FfLu(%&zn}n+0<W=G#(N4oR69TR0an2q{kEs_Q7|=MlboPIIHH2`F6GQ~E?KL7MdckwU)mN5L$VXTAC4fAOzs(^~AZvgk&MmJRnusvQ=<Pc?xGLV0ILgNFu9NO6*Ml`LznKot_Zu5E=2!$*QJ#ufj?1ja4bEG(op9Vg?cXvAYy%tGp0a9U=Q>Wg!8Yt^Rmer8K!&;yq*_bC+uCvmTP3{mO~6%*{IzGd0<HZNc=U4*axM(2{kHZY)GQtU74zFVb>DP<O_&P7i=QxG%r?ibx?B9T#-sG4Sn+-<*K+Vd8GPPc@#fK4(VgTwif<@U*+uzp^qVDRkK3z08VAxSVGS`Ldp4!8RX*OXHsAcMca4P2~$hu;Jmtp~x7l>HyQU%L}}7LuljVJvI*&4BZ&sHQkZRAVqDfN#w924DZ4{Y?ps!fa_C_M@SAVdAV*qSRznX98i~Z~@Muu2m~N)LqWW>>WHzv9h(+T6ydKV{3#*Z7kA-m;g|~9>7dZiXtIZP(Tc=ZrU2%$ZTd|B|h~1F!mt$lsX@QQ9;Isjc!<|fa0q%AXxg#-aGL-aH0VK#JEK<R1q6f8-%Y4Ex8;PHYDtpjnSApm*@}oIX)wAo^)w6E8}W+(n*VlC4?3yo0c+R-5PkzhJrtg6h2ENHup)$nJ%604g?ve=u-2zy-Q8f{UmLXs*<(|R*3U8FGx(+@mRj+9dm}&w9-KA>?=vDg%zm`3L5PZyvro?M46|rs_>9-$1ChnE$>q@7Pr|<kGI^@twrP~edsRF7O_DtA}h&8>s(+XUrJ2BUwMVB60~A~lwKc>L4d1Z{mL<T>RpmSNQ8v9VIj2SSdlCblzS#r;B{9%uR<UW{H2AP%3{(T6$lX#sF=t5D;d^Qi<<Y<fP2;4X_J&I!Li`|%Bh%w2UJv)W29(2lp<Kqldc$z)3u_0JmAOyT&1-3iv6O2*)!?_f4;piHzb0vwp^u{R*x{{Xm?r`z2c?P%4>0-2oeeKun}Z6tIqHY9J5in_YX~W+FP-`v>H5jiei>;%EwAStbmRd0z^~&GhMcU0BV6Q0hD&E4HWHF7`mLPQj+3TfJL83JBbtd2&lf_(Hb~C7Oi~&&0Cu0DHo)V)}{GGBMrbTrg2XEg;9zohK2M(P*sbX)p1!3K@+XMFdrpw<mXKcNe9PjW9rn0f8VOt{%P12)xwNglQAtc#U0yZcTLLMQvy<{u4Eg+U!W)zi3-{YHN&tAjf3=@=iUUT67&__l)P<dgBOefW!07g_HU!5aD!eLOO=LoBQb(>SBWkX1iOcot6YBa_gDsaA%wgS@86-2MN{f>boZ`fitV$g*zT^DVpF)FU;Fbj-f%@YK{1hO+O-I)s7BEGi`HBhJ>xJ^mOH+v&lD$xapsiJ?u^+Mi6`jhW*Ko_Vl+1!{A)J?(=`E|nJ%1<Zp3;;268)q^Oq^cnib<N1t{r@iqd!mq;GLR`mj_fTozg$iK69AYAigo#-1{#crM21y|64ta?pq{auUizsAJ17XVmF_R>`563_)5c*>F$Z=Nv1u0nzhg5M=}d^67;pD6#(E&a5p6c}0h_kr?5BxN4~o+(jTIXApYdw#`Bt5LPi~38IV`RqQ4x`$Hl$qx&}>&<4;n5K1baT~bSPdmCv-Iq;05;VxyOU-%;y!p4>-1O*7B3iNukNnnQs_y&i%%}LDW>^*>0w9Bex{X#!}0>HS5{d#-&PKgs`<lGieRe_z8MG22w*!*E&iZb*xmLL(E84<$l;Px0A%|3!#4JK_2My>gs&MYORGRQS6m2oJq5Mypxo-;vD6~>uJ>OJX{z{MGoxWFG3F9m@tVe=1pdM1mU7976XdY$n;h%?t=_y^YzOOsc-Tu=^iuZ}sRugyn2pC>H5Xa%4sdjfYDQ+H%~DBGc0r|L^!6MZMle1LoCLgQYbI_x&dI1JkkV0e2SMLxr}gh=7fz7FU?7Q!ckm33L|BpE(gaUGjnY`pZD?bb9C-GKtC!NEXAT5}gZG(cR(iN}w4j(x><<F0qyOgO5q9-`zeT%%)f-%ZuwPzlEV$!p31NhJ?m{5@+xVs&n`5y|L1N8It^y^53uSV%lw!!3>B66k_Z-g&T%HAU)uQqoP^qi9=2#V7~J`*NLW5jVadG%$XTn~PqFFaVB%D2wIdv|WrcJbs~(^=Gvp@~V4kt4A&k%+tgfa!#ey{B+vIrjNgdOY5czzyw4kDIwt=_f??nY6`O8v`O&e+zeox9sz)s-g}Bzo!0(hQ*hreW*=lOlKKRZ^NEJ&$9MvD!=GchJ0*FmO<rA`KZQ-6$f*tOaf%Hv;pGICy}>0F;3Q4A4(@^^9gS!02$dpQH8iha0Y?`zZ)H=|-+U0c>dMFxT+*9)D_cfMhzzXor4y;Mj2q?o(FH#h&})|YxcM#m7ijF$u)%v?ZYRL}ngpkshRjl0BdB2Iw-o%-r?R}dHQ|;%(l(#7&x;jx<f=WzX+t11GdxsHY=HF-up+-28itn=_QjZMiZR(S5ry~jt<B6OhV7dRvaVmqn=||a>6l)EFAkxSV{HV2B>E%kzwyh#QaQ;`F*DI+DE|)25qV9)DGirK01}J%ql#MV2c`q#m?wT#8qN3%h~17q((JlK9eoysmnzFPc>G;u*(bZW2j{zcj}6ce$kq|q5S|zvbxj<y!)_B)3sz)dGbF*}Q>XW-U=agE`Qz@HTp7Brqv9Nk@wqmn@ypcE*%ToIadK%KIw-9bKPr3iVlv0!hUZ<QDVsVXJbxH-QGymCtX6Ig7~S9v2!)ECAUih#s=(0LNO&KFZwHS$W%5FzU>*YTV`kkSaD&D}?=xb@;}tMAAP0~$u|kdvuKEI`K}^sgfgqN9IB^Xp{1hcwgY>BmzcqKUcI?+({3an&cvF+AjmBs(dH?`d%@KU9LjiblYZ>5)y8;^&S*$)|HNd%9LQoAa&X6AY#01qN<}~z#yuD8?yw_y_>0KHa;gpSug>+YVdQ(LqDC$Z%!?w2`A>L-zj9ysieTqjZ|H$p`B9I$1?+G`XE4V*TE_>3`YC<W{ikdJ?TiQ=1?AE9^AE$|1E28J9J8$dFiS5HH2&C|z9ToKyyUwcB8_Mbfi)FjNuTm!yXHusqFO$Pgt<VC7gPBV3LfBQI3uCdKU}9xEvQ2;x63;63EHVMm=O)hs*DlKU$HxcH&kY`iu+d}>Z%8eLG%s!DRCnNyR_dWJ3IiF+s=0X!sPC20>e|U^1OXANRxah99hv|KI-W4nQ$bUPH3xFkUzM<;MgOoPnTE}9_LaPGoxTDme+7<Ro!AvD*|L#`pA1-YYKUKQ!^KCxCA3|<Ae#lm1h|p}+z16`sVc~~k%vrzmwt*6kbTaLXAWVNSr5dtW%H|<d$&#H$Berkt%EhdNxpg<r7%*;Di6nm$3EvSWSA94pMb@EJOdXo#E)WBddv0E5RzLu$zKfpZhVRph#h2jPxdzRu-;AHe#o+Gy!D~r2>`2Giq)hLStW7<+^YW>+bb%~HFKhak%;najlf&H7?Dag_TmlT0EN)!cJaYEwblGElKE-T0ieH8^GLTR(UglsH4fBA^2o?QdiF#~7z7o|4WiDwdXe8I$!U-e2>`i~##efy0oY@gYXGkA>#bkp+02^S#$3dIDVHIW%=AvtLLz5r$y5qhrN`9nPS~~~+Lzkq1gqzIcMT_a$NxpXvmC^6#w4_B{U=f_K1r!72V3Br4IL_X3KEo>)349eT9!f;cfj9~#S&;G-=d>Z3+INY2FPzzO@p`7h=}E{uT1uRNskqxvG`0MI*`zv0Tc9fl7#rt^`Wxsfzb+};MQ^cg0W#h7&NiWDiIR3JxLsJGl~Y!w_X&ZNV24BKYhFgriLYC)rhDw!uqmtx-2x%!$xL)zKdW>n2IC<{-L}`U*Ybo5PFm#q(mkNnW8`pUd-d79<}3;ph+7J909Yank0b9SBB_&<8JS~1b#*NEY3vmBPD<B>hOnTN#Q*IT9DrKbw?Cl8i#n^%1XG2Xy5P5L!0Nq#_3m(Z~n8y`$7Gy+wW3ejZx>{IUP4pKwH0`l;F#0S%Y|<Q&-Kl!yf|LFhGUkkFHxT>G6!T8^DL8ETHVHCO=ao1Qj*jFf(wUJr3L*IrIithmM}~L}l+Iu=zMU9f<cgEs_?Cjy)oPx==G^@Ki;UC>KpVFdF<17~~-vlQ${0h2B(<@Eh>`^Tv)Yfx-@2XEPIMVr7=v)5beFK>N;u7U1C>Net3^k2{BKYWPp)CC@3avSsk?Dd+_pUTHIXqmu=rdxt!MESDqExC6m)#*z5a;g+}^b(!f*c7&5y5HbhN{!XL$hiA)bQa7oB1OsWh$BcAXUqzZ7w0I|m>U-smp^Ai8vT3Ljvs_eTpxI}I8$%w}OUAPbqh4U}Dl*~k3~#4i!wWrjkx3lQ4iyrM!^c>8C#g2pHU7JnXM{W%0ZPFAG=zg%fJ70xV(Mg7tLL1Hg(OR&^4^pFP>r+5EdAO?%ieoqd?53rHu(bWic7!Sz({JQ$72dQAe#>N@-$OPqfWS`Qy#_+NRnZpF4QSc?JT_3mJFyS?0W<=970*e@%;xxE`X)^*GcN(r}EI9dmV_-{o%@TM@);wgGNfLx3B~_=oyqEt03nBZA1j4CZ`y+tF6r^wRxs;7D9>W+4I0UoGN`6>;*ZssB@RwL?N0eR2d;B?-|5y6!o{mgjIz#TazBSP}G?dCySu(<;MZ*<K`o3DzA#p!hxaZG#uKOnoWKzc-wZd(WJCIOQdS+>*^)F>zFl}*Rxd-I|o9=i9*&G>7kp7qD4xDiPiST5a2}zXfk4;uyyH%@ESTfR_=a+FmIf*?;SpFsyK{&l}$4kEEZQ>eQRbMQ=`BtS__1k=wwR-a7)>e3cl#FB@%3GMF+ZHs3(sHZE4QY(kuVkECsI&{Y-o*$jx!UGc`w&N~9(My>dgdBO)#Ubj`5921Kv40ky6c^H0#s`-ykWBm!#}l>jYg`ZbCqU&1(XP{W^C9d8Kr^fl(bp#FzJD(W*F<^=LPsM;^=mW+JO*jbrxn(kn%nwa<}i>?<6vEMHm?#<+Jk)Df}GI#Y}KI`a;zMjFo^%blV7aHLi#AHbB=$#mPdcH8h{R6weeCI0dr$m#R^1`nKddi?)(omVpi-(6Wy%V9Bx7|^pMF#fB?nc~6EK^G9b(i?CENfY4d7UG}BcW?rtq*Kg1Way-X3J=|ImzM|WKS*?`jhSxHo=2Nd63E{>E0(?C#-gUm2mJ^m&C-uh~`%~y)j4k7c!JU!-Xd_YJNElSm(qW2S|@Fr&;&>33TJf%vlp>!fHxWo}KMNl*}8QjZ&5KuB)C6>j$eut-W>EnYwmIm!+@oc!d#<n}kDet@8D!u*J<<=kkohwKwMn2EWC{94XC|M`Uc4Cyf9UQE<=;(ifTog;PJ6^6hfySKyMVyg@;TC{jwl!%@oL+}Y6kueEosfUSHtFK9`@A}CSH3UeuGWS;Cg{KH#Qm^*NW>>$@@AS*bt;w{1^%By);WE{2)ck_!M9Rf$ASOS};9}aKubLg)9#?qijN*`)WP1&I9BP$6kXkU!lwChtcOMJ__-)=YJWgTP1c2PXuZ7y%y??*ArF2s_s)b{PtG@#S3`7m;^$%Z&SV;8`=o_XlnrU*JAO~t$oI6CA~vm)v;1K}K^x^8M`;vhYFqqH`3S|;5W26V%7W6c~3ZKG`6BcPEx<({%4NKDK=9AJJ;jYGm2PZTmv7{Xl^yw2Gd7ghs!7^ks>zXBW7r$q~#^g$NII|C~NKu>1dgb25}F@{V?Yvo7Me4gX?;l7-O-kwKR3*$)PM_MoHJRrR%jNB>X3;`o}y7>u8p+Ji5q(&kp7C3bNTH{%FE&{#z-BL&=@2MMz!UqHT*DSAMd4NT}VQkTPkFKnOkvh?oA_*1<$wNQlU?b7aK^jkPo-4NQc3Vec@Pk2AL?<&)VnNaG$Vc-Eteka<DAS4|L6g#(6MF{eyj6+4$clpu93j(*Ylme`k>G%6_*4A?6=W`@b-pMA$e6!|D0Q35!iXBPjoyBy7<zq%H+TsQ1@L$URxT~hdW&SzeREnGn({t*q2(V%7>?C!ibR9>&5deL*JIdI|Jo|Tt{P*<^!aW40#a;DH>zEj?WC`gzjX~KOvPFca$sOh8|+{w#b#RKLiyk(%hPs8qBGQ~V#u%$CTuNH6qc&gU|<*JG#g=jKYpy_lv&VAOdpjd^nWNRA(IRtk!{_8n6X1sq|QF(r2$sww!~=ob$V!#9`3uXpfWLU$L30<Z_hle<1P|#(1xCEo~-U2;4)A-UrM7}wJMDwescbv6mGbUOD1t^!1;6pf?vGDYD`_^7gnA-Mj<ji=BpZQ!{LTdWlR0wzfg-#FHj#~dDh!OveQA@0O6n6m=klml=+J(Ij`E`ke^P4>$b@{hS94eK>J`Iz?0=G)H0`76EZr;^FT!9s~5X{4d_uvy~y~660;DV$4UnN0ruL+<}QXWOh{m<v&9|l`t9v3i$KvXZMl-deYiw-<(Pn45~mQjEh~RF(5N$&wck#Qq`GV@v$1<}O~ZBK8FLuwoIJOBaI&_btYcn$Xw6yUc4saFM{7+O8T8pBAuuM)alYahflj^fAVJcN2oZrEzt|?Bhhg}UW?sgJncz+CBMB<E7}Axi#7fv=42o!JUQ9b>lj73Oeux(=-LEmUHJ59ch)Y(R>vKtVI+={ljvB$aHQlvaFl)O)5CB<au~rO2fYHC6DK>QGq}-_FS;0p*9W(@QXGJD_2Hy$z|Iq>>Yk;5q6?F<?KGCF<51LXU+G@q{nJ10?NQ-`T@_h9{I-pPtEsDSXb;N7vq!hjQlG%C&Hp~>c8W5#gJy@go1pZ1%K6`^t3VUK!TlW7j@n>tj7w=-5T6wpYQ``Sa66jGaSVvc^-4(MKI!#GKmddm*UkwcYAe%=sKt(Jp6$rN}*pq6aRSByJNA{o)U)5m2s#8B(UzgCkYQUYXPw7aksh18Tdy*u{UE4f+X3u4_4!B8@rp~|l7CH|(5z5e`5N*^>q6)Q1@uM6FBV#dBBasL7-Hh-X^R|wy8L<JLAUtL8#=_VCoe_lS3rLxQtBd0Y^_psG8l!Fe!7I=%te<48*+y>|T*hvK;t+m2$Qz0pH|YPNiCss?nS;yRXp9n=-moPVc;-W^33OYF1uRko-zpf4Oq`e*D^MKltf<J9+MR`;w&E8r*7I(|%wF8<<t?iSHszQP0E}7PKz~DR+zFI9G%aUPtamknofCL0a5uKu$>O?5fV5s4>l{k%>X-?KkiV1v-EQG)&y`hS&n4fE%lJ@3n^)sx$-(7ia>B9U7ZrT7`PGaoJaokPCzFT$-kyWt$x^=J0sN38R6kFoG5JbdJ#RhsRscwxZy<>iz@5~t8?Qpp^ga1YlE<iVOJW@@vaX{7bg>ykcRiy3UyGg089_1-1;}V!q=<Rk_*uA4QHxqtnf}lLMakk$`UTJObPrlA`gs}$CsQSoo;GCw;le%WQ@-YYZ(zCf98F?U=zMtCa;eOM@^5G2h}-<u9QRL@H`oBiope<}Og5sk<x{x2F(Q{L7CEnS8Pu1i$d^C>&e=REj;k3q7Y{5pMtq5)-PiiJ>dQb?XC%8l+HxoFEiQu7V0{CNLuU$rlM1Q;=K}q!8jFi7WL2Mp5`Z2rcQa@`^8uixhs6%N=L$!(J+>%36G%|y^7v}SnbHL2sH>L3gt+_NMZYE_?uJ(awIbfUZ$3J>ee#i6ohjts5QQvtknwDqIv`P|T~fEZ>;o*+`5i4im#sc$<eAEE?$(%Z^(2inaK5B?0j=hBhwE3#vukWt3bSX%1!1~ua*@4sxow5(GIMWEn;!hyN`236W<(E?YF-#QCE9P2o`i(~WX6S2xRGbWJ{Op;M9_eWZG<=%SFWi7uxjXJ4sU<ROd@{o!j?$u3M9v5e<za;b(1=(1+-!Tvo_jwqgcZmfm!oPbxa|jmJcr}eLxCN+JUUy3tc_l<;0!)9JEr(1c&mR2NTjD8ehqjj~ixprUOvXzp0`@*0&|NTU-5uskeFfmLkXO%-qeg$4tVt$Wmy1B4$}xOVINB4h=&=QnE@Fy$a?^d_Q#DoNW}UEp$A+DA0Sa;743SZUy5jcz2!Wr%xR?E8F>Sc8@|67z{S+*ObLQm_V8Mfuyy~BEj=zikUGo*Ss?<EuWjL0qv!K<0PDf9=GC1k~IaeGW`7%S6;&k%7}$*J+KPx!S);uR;;FY4l9D*ODC&!6@RLuoG>D59ZEUow>9RW0sl-%T^r(DHU%XUcXm{&R>a|mn<-47bOQPt10IJQfBadQDZlAtH?XQ)W>$<lSrnGDaHWi$W0G&@-0lh|gD(SAv-)nEWpNAR>hM>46-`1g`!1HjCQ0p~IEuf=dgQcg(+W5)ivc5MspFZ(eoGCGtrwAP2N?z_RAZEIR2RH3SfD&QxD$KBFdLU0SWd`achE~M4*19W&1_am@_z8(e70#*EV^vS@Gv0G_dB^PQbs_|)K*lfFb*H!{Sh;a={(jFgEfG1uRNlpWznt!1%+Lq8gxMeqGH`AH6!JvSzB<|fW<+QM`;Qshv_7jz+MpwsP3Yi!jF=8kpH)`5XGWu(dq_nhqbNRL;`N$4QQX|bh<>o+(KjwanvW1C*zdqvO;8^6<#v+3+Gkx7_pPGZ$yG09VX@jN#Z57PuCsP=`80PK}+uig*&z9aXfi0v}b!S4y!f{Np&C}6X_OWdFTPl5^JezrX-*;>`hk09g`cIS=2z(rZV^HuHH#`_CTWi;Z$#H`lHLcJJgQq=<k}>pj>8!rnp<gA{SZGf7BzSfaw31eu{Xx0o$w(fjlIw$(B~uZ7G8&62k!<CTM{oQ`7Ac>VH5=7BW3o*}Uk@7%KAp9Af(rPZqsIV|vWWt3~b%5m7}F!~jk0#^jQd|0Y7B7eviH6=8x$1Bk;PYHDNA^l4%o2#pb#6E}Sh)5X6LE_CK^#V2P*Q#Kv<@RufmvLU{f#*9=DudDWgwhFE_jCQh#^kYF5V*^R+Z4{?klAFEej)R=OpiV6;1HH4sa|>lC+%~o+EpJM7NCm%V-0Y(>&uE~oI4Ka8K)U%lE?iPQQo-#03yp2N1Vw?LMT)8!!#fb|>`PC>(jyZh&q%8zU!pMi<*USAE$GxqEXN3lV=gXt)=JR)&w-FE4N*p!yTPoA4Vf?Vl>q1}LJCD879?U4RdH1kAm|o_86Ooo#!s$z*s*&eG;Zw_@Cnowiu|_fQj(zLp&kxu!JB!Kc2D!dYKw{LizHrj9kP-HTpE~JeZm<L&rv_yR^i@(e&7n5#bsj#o+m>$i8GUN)jPKr3RdKr+QWj`Yk4s?1(ZK&!zLamjdCvJt)#Mpuw%VyOgG88hIfu=Ae3jC>=7*_lz6pXU_4p`7Qhao3quyYXvHtvLYDNP22Wzj3nu5tFOr@IHyHTJ=M)D%tJYPQnXG@;4D7CT5#h}@tN{b?7<%X<p-%x=Mw*Bz)U&Hh9$&6u3SCXxuiUMJSyLGLF{ENLJ3YiXNI*oA%y@Nm3_D;L#tpHUl?@*q2*SwByWuPMIKZFGW^$`^&IWKgd0D)CNHTE;s<6}sz?TO%MB`X?HtQ;L$$_z<2H&f7LMl7^8u9=G4NcPC3xic#^uhL3O{x1j$Uy!hQ^+TOSQUL!5kxht1xSY~i}guP9XGg5GtoA@f5*gfSepFIM7iuHiiG52t&5PLJOu|}={Ey+8ugV$IdmI(Fx1G{qNRkoy4tBT5beeb9me*r>?le!BLtyGXr<rJh6ID=_naib_kB_;_%L);dq5EDkdhbPY%125J6tp1$M++(Iwv`NX|u{W6e^9ejuCZvgs<7p@U;bAH=_YPL5)rqiXr+sT9Abt0Yqc{oQ^JXAf^0{^B^9-wd@IN-ikv`V)AyNcn_HsMG{Wz<CL(QYP!5H9Fg0!H?|BS`$o0^M%Li4y@W5LZDd3p#!?$F2x5Z90Au-u@54m8Iu|r>`zSHDUnhn#z!D2m!rH3C_XuJOX_4DQC#`j9lMl$V%+J}TDQs?%p22Tayee(8A_M|(-$oe!QY9vBR9^EIuRnP^El|8}so39Vt6s4U^_vP8ah&G|P>VojDWe(}p2PcBik|&CO?IJB7)pGb?4w#3kU+q33aud)dK1|xV7;;=o5&LCg~Y>voWqGtpJA|ip4Z}F$&QTr__fg92oAN%G~Wspi?}7cLaD{Q0<=SFm+Ob+LgkvSUc^%i!>vSbz^-t)L{3w=3S&DFK<f9NvVc4a>UD&f2Bw)Zg-Boen9mkgxIiNcKk}MsQlH+dq9D;tR~J*G4^2It-wqQ+JEgmc<l%FR45q4%CuRW3ebrwp8`p~>5N)Qm%P6YnvD>HV5`(q@fP1891U<6~YfW~iGWXwjEW@aD+tRtEa+Q-zJmusSb;Q2;U%(~d(;F8%6H=QxK%|kCFAB2>F~wO7ZE9ROF|S2eu8jZwNKbU#CGO}(Za7il*^aCe6z+dRI-e$5%%zbXO;C^OwaMtzGf0|XNQCw*+Bb(RkLqSf6T&U$4k}lR#E5560UQas$cT4DL;amR5BbDYFNyYTww%gn%New3;%YRByvd}Lej7RQ5ON=MEgLQJ&>+4_4~TTC4V7*#Ea(QabuoP*>%^QB>2->%uUeSIC(kw~c?p3>(Ird;D(3-*;7M$&Q0QbIBt+JJdO0ln0g~?NZU6mKB19IRSFuC_BD)%B3dsj^@D&bf1z&kB7dl8{tDjk7P6)Gx9V<?>?-sA@FWSxaKs^G+KneBIPz4OytrQop=ywt0<sc~4Q6z!(OIZ=5A;5*j)RgelS#73`cbp!0JZG4a6@b=z3c48z?pH}{Xt@&g>EA}pF=19IyaX>|TvS;_e97ut?Ll!IoFPX-a~eJa4kyuhFRs!zL7(nVXvB+gI=)A>UtR;pC)ochv0)wPRLUSFo(sdii5i0IV3M!$>K|^(T)rWS{!|%duFN7n6z|)-jGgc9o>-UfhAWoh=q#~J7&5k(h=s<ORH(y~w<0m02}2-P97u|-E6Kjkcj`;#mK~C{hr-K?+CLZZ+NgXfLgD~o4`>gTj#xhWu>(1|pDJvE%Rv=uygHM3fRx4p7ADtMPj{|6tqsnV2$3>Okr4;F57E<gq|AD!h=njnlDYb0_#%(N<1!q7@3gD?|A_6F!WAB+hK)zMa{fe3VP^WMHsXyaM1QKEaYt^YqpxICfpC1X9kJ_<VAV2W!yBQG!_aE3L(Js(AI@vD6Flb$OTWkeEnf+1NXcGCNi3s+4B&&63nrBZFg+`;e%^rVb@LvTe>leVzJwaUcLo0l_Bs*h0bWD)*TA&XyljXLzujfsa&~iZ&;Lb_9)3K-V^^E$cAO?5ahBCRSGLlIEj${AHq)mpc|U&Jd|)$;Yjqd{Pb3r6QFDoM%$|}sCB85F9kEHAVM0hP_L=ao`42Ysw93|e#34o8eii;cC^t&-#b*7X#?Gxm1*v7YOF```BDfWUpvxyX<zES;@s@-o7F@fgFYneY=BAozc1?1P;j9If-)tO4c6ewnmVZ%x&d%~`$>84vzW!x1wr%S|u2g>*_qIOAud>2hE1a+XA%f|vjIZG_K05wPX8X6ekF~_}6waFv4Q|8k)Cd3afJ^}Owa|{q+Wh_ug1jRP`~$p*m+v9rVj(_1U#J4f$~+q6_exxyal_NPCAmGM&mXGjSB}t0RHxYj4BEHsj<wVdX3NnYUN8Fw)~b5KikD;f=s=XG5DCL(YCb&i#XdU<7KO0wAcWuVpq*w(!VB=5g08YrI;`v=AsI)8ocog}hYYwm+O!63-HW%P1~3kcDjQlIZZOsw$=TxxCz&>10~qzFqP9djnEpvU-oV*-4V)Fzk7@|alB-HdI;?P<BP71K3GiAM<WFD`W|LwPq-xba2G>jvg>qb#taVsb?!t(VsZB+;pHLkF1J#Qu%Y4b&a~C`p=KyCW0x6`003e0S@R9_XM9I>rQbA-%k2*p`@tUU@;4LgL`2(Aiun;`~CImchE~>|~yCp%Zr^?uVt+u`=h?K;USAT}c!Np^O;8ttPVR({V)A1eino~e}=HRjS9Y-G>CDP-$)3Si~am)_8M7XYODvUP^Vwx_z3<J$Hu4>gR1+1Sz{M5Swv8}^yaLg=wcl4FHv+z`+3%u*_OyV7?t`y<)EDha)&hym;?!W}@tPZQQ(Bq~g^BmxEUW*tDXKyxz_5NTuoOPHlJYCLk0q`0*@<#@AN;}W_-}va)vdgW>zodcNAKvzOYb>vQdgY)!jzXk?{7S?qh%~&sI<?dS$1^h}_c{IESO?k9QA=YGgpI~^RK>wowB&q}0pfqm=lH`lc>-sZNwZrHhH#oH`^ejkc1Xa*V~SA79sqD7^R2stZw`17PU_UW@rqPsd7=KMR6(b5zeLH^HxK>F72s^>Swd^MALl#gHu>olEK<$RJXXUeB;DZ$Z5*`XJOMrz^HCJ=Pg6k;{dR3fQ1Y5(bM&6@e{QHxN+9ZJ{YxPKD{KrBqPBiek`_($Q;cwBaZRcM6IP%YI2#O)IOs3Y*8vid4YL0RpQ1zTf<@6-qN@bjb4TG7+k1`yq&>wE`&$JS?>jP=>{>W)j;bgNkAWP0NT}qqq{@7e0$%qexs{9<zDfqn%!4gx|ISP$Fg2${#Oo=6D=QGQC`}bYLD(S2V4iO5>~-NwRGC1<Z^mk>EJL1N8;&tBEY#X5{$Jdg#7A3Bjx4zLg{xhyTZFo@!j*62y6AFaMpa008Ab~Yv0qm2Vl-&!dbCZhZ66^YH~|>1`(H7=so*dlDMrwwDbHFAazV`HORelAe?ikV+=Y~zwRt@%Hog1?>~!Rbj^*Z(2<uLP%fG8}m|UyJDL%Swbkhs)4n!JR6Ge<VH0vS#Q5TUqykfK}otk9FW==h<RcrhA58sJlp;(q45*nC8Re>msq@~u8Rgv*h+#0R<S_L}(8Cq=LJ#WU{J4EB|slqX5PxuRFTtL(<dGrMk>6cBg+ljGN(~ws^9DpJrROKmdw%e_28K6Meh9MzoiYMirE(d&Yi1N>4dT4w95>$2gDx^!Cl((!naCo1{7&lRnacFFCE^i{rzXHQXr*&{(Em`<|lhQB|45387yQvPMKqaZ-A_F;}xlPn=T-K0X)`BZBx&%HAbK4@K81LFv7mFpxCvD~ig9dbzj%2Ss720ny!cKgU8SS0Lab>Otrh?9#X=u6(P>=1?S1~G(iee{uAtcV?u{OHRUC-1{ZU<*I6TY1E3Yx=v+cv9gd6$g(jO&N=9A>seL7#eCbXnEH-zcvNFcxlQgtkkRN~=bg>c@}~X=n-w!80C|OBd&FEQSb}(%9F>HqO%-7q%@RO{pRAUJvA?RAE?Sf@57J>s=d5y>4iz<`u?KV_an+NZlaOfx!(^$2PuFBMrnPm9bYFr_)Y}O|&0_%37TiEc{xJh9co+uXEnR!`thvMycsjXev6fx09oSpP82Cn-^=k=AZg7Bl?;82B{X0)%b38pa;DQ!~|!gY#TK{&#<Wvha|*dASCALLG7VX!X>_sz`)Y~4HhwejH5-4M*tusGOXKf7AOtZoq}r&r9P?OPj@`O+EZEleLM`0AEu4PK1J+kON+t&2TgNJ;zqiTDDiRHqtijCqjouz16`SqfsbK&Vo8FX+E0t?nX>h`p;snmJHzh8_A@?%RpKYue&5TZ34ne^Rc0NWIBr6mY=ax!WtU2Kj_JC)j_qv^F|Vc$*%Hv{hwxl(NE`_~@q)K-3_LSLHhe`%o$lu7AcR(gP5vOyfg;$!;A5q?O*E)Sd7ueEDra2jb)oKp(Y>rq!MNup_|>0=rFZC!0J(U8ltSl^*2Z8lZPZ+Wxy*{|<(Z;klTrX6=#6B6v8{kI1<nt97M;=(RFk*g0U60Qvy1|Gz^58w)?@K|A0K_<CKfvB>B+SwgZ*A`*dree+ef>@iZJHviEiDnG2g_$yyMe5k|f*-+tKpfj3hBFn_oZl-0J+2>Kj#{ygz``SqBNBj?`;q-8VTIj#jnxRaJ8iX^mx>#|KL$!qQ&>G&)3NVgDLK7IQaA9&=sN)dk>3LSlVDW{i&j3C0TA3UMMb=jv9UL58Q)1nr*;crw3rGfX_U8e?nGa1vp3=2RH!ET-36IQ~DLSS}6S4>)J;&PEKK&h#w2thrB;p?pqX&mYoO!-4@4C97gGU$H4L)->@i{qOopztpxdGb;@X$r>jQ<1r@b=Bq)%SB?cC#C+WzDIqY0KX;5%3kB<kv_E82`H+XxhmN^_$uNVymIJG(+d61aUMM`xjx|%|kOPf$@3Y}&udGixlLtcJ27IGF2Oz0oQiaYHYEe&3mEQN}lIQgig`J)58U%h>B(^1$SZ?02Kzi}X=RJ|wOsk>r_I-eev?W9zitmaLO235T@$|I(fq-gV6bkgV*PmKPI$MiOpO9P<d%uTUmxNi{PKYo+f%o=J5_|Uf>jz3}VI%hdgo?mvG_U6H8ob8OUe7{=!V+7=5m1UT272VLBHDUnlQ6+LxjaN-nr2{{MTVtE3cvRJ6}2su2%GEzJ!xMC8<q3vJ5!kBN1nYIP36;4-Qa5L)sixo@`B*qph1eI_AZFl7}zW;&|pJ^`CT*#zslVL8jlSZT>^6s%baz>Vn~Z6ay0K`a`b3L(QB#1QrXust<DQ(`(qK#5^}_fs4*2B=tKP_qd|#edP<qO#l6P@xfK+{Q59~;Tzjgl#47d+rK_w=g?fqQiHOo_tF7KOY=><W7a!2O`d}fJ*uU)eN?Rc&y-Bsmx2jhibNq;|6HOti`@{a&&GUBf<@-3%caFU&Z#^ksw*oQu#O}VmssEWBgVao)b@UKLRoM&)jX~gQ^iqxM5dCGimak;u;rsY_Z8a*@^WQ8`b=wG$9BrO&)mKvOuQW@w9lfKmw$bdQgedRyc2a)7MsNn$ClO<DU^W}E=b)X4pW*&{gB~SaGMx*TzHCPzub@Lv!JpDN(QdzC*JEyLXF|@|TY_?M(QEOtZzV%2L#2{L^c!MvE8T&HhBU~`Xka3-RE?Aq(7UiT@xwyY5y$QKOtxKTqfBT#j(0c!h=Wxt{Cq|XoR4muX!TZnHyqvtMJ|GR9f$x2(K3G{t}9Y_cZEch)L!Xex{KgG3Ktgw&_n`~=;*RR?hF5V0|53Jr+G8~*JSn?qGcHsyaox!1&{Tw*JofnV`~8`D`UQd;4OIJ`Cb5f|JMc67oIhBW9|c%CoBwtp^IU(p$ng|)^mU2VHF362w`#D8N?zurcXiMiZ~xh?Yd+(HEFu=M`&_c0HH&q8Tldpox5Xr$t^|wC9{DwetdoK`Z-06U7rQzh75SLFs<BR7F(m{(tm#!-pg}7%2h`k0=hE-bz%PepVC2XhQG@ewc821;uT0Hs$S&|EEQSRI=_>9FNypZ`{w$1qQtbnQfGPlqORo8i!cW%)SDWEuiyYuV2o*btv@AL(*{Bq(a2BVYepg^K!9AJ{~}R4<J0ackG##q4<&3b>sd65oMxr)NKF3z+QY>~0E6f~G3AJ{9Zwvq_2${ly3VDQncs5DDI3AgKw?uZynzOF@UTT@Bp+E11&vbAW&G7lHRG5O`?h7=!Ni$K{$2=EpjmJ4Y>d|Klc7xG!OusZ+$gX(IPQ-Mnd^qx;aUAWS3?5yEoK)K_gFc}Miq_6g(U&9{>Ef9hPdk*Z4a#{g1tPZLTNn<_`In8T;M}b-_XUfT(uJI@o5hTPz~kiXJ7;x8Nb77UsIJ3l$?(Z`zuvvEzkNvKp>6t!^}KH6)bs-mBe8|2SqI<x#Xug!21|BW!5V)z@>uxP7x4$;TNwPSxIgB{eHg{j`R5_Bc;7eAMbK^8LvNq%aWS8xr`2QqTdsb@7)5Yt(j~vhx6D=9E5joMRM(_-2H(G85r~6l@<!2*HnrxDhO5Wq9mI&XUeJt3U>_ySWMKKg%x&H*JUs>j^Hf7`%EeQd94kaJmbB6T2{&EKD1*JDH5TV4O+&$4f)?FOp?jx-F%TNtqK-S0pqHq)L`y6tFwUadDFq4^-c?C577ifLP-8Q810{SrI5N7%DdS@FWd{AR;e0`213*gx3lhXB2JK#KO%Bc>yeYS*Ew-Fu*`M?WV!rzBKVFA0w9b-6qRh0usJgCcgaWKT*%duioA`gtj&Ph0L%qu#ph><I%QZwPgJ<mNDz1DAT3HGc)`Am)nnCQi}_uH%^x*U^YV#tP1M?4h_7vIjw@C*KE~=e>aCVUBeea}Hfb|EZssW}_3}8w8ysh;`QK7oEpY$O=2OCbi#_K3yBbK|*{npKG(v)JaX57pDpXXJyBO2hCppcwXEfJN*FJFN%<`*Y5Po1P0|$i1;Rd~$e9_Kre}Tc?yhgCGJ&UH+(LN!K?zOYzRGbI_{=WX;tKm`5RBLyPcRoEYxek0{&nxC)zt)bgl=IrA{O#*8(|<~A2sSF18o1YuX|KSd<}aYW4F><aVic$b-D2KC0F&8$k)js>KLo7+=BL>q>#J!PzwMBej)8~<pGd>dVOnQ$M{z<4BITdpSi=5=7q{R&?;#kaX+IEbXa~-NHo(v03@BD07vS-@3TRR&E%{yv3~mM?ka^)vUr<PwotdXHpvH4vV!ZNBb>+tci$Ny_+s!i|hciDlZHg)Jp(uR-1w67<4Gaq5!CMX?(db0DO?03#d14adpnW4$=OV@H+D^2(13|Jqjm|PnWQ((FitbB-NA*@;RwT|Z3|`}m?Fnrlgh&5d)Kk6J#Qg>N9LFf16I%Jqr0W917hyAMc(;Gwa)d@*{41is_-i-q3T(XwezIGdKldE*nRTh8pc8IaN1`@0oPlcN&Nd^ANLwsA(#$9qRf`EbucOWhp7`>%T-JCkpBWsgl4ZEtO1-?qojL=2jAS5V^OPQ^!r_Tp0iFqG;qE_Li?nxPI2Mi9g{2pC`@nRI7)q*A{^{Fx%bOF8vJWx#-~ENVYJ~uCvtc<@Xj7Z2R;!s>M;;-@>FC%x5_+JDVh5WDE9{Oqn8Q4Kz$c$bsZk$U8@!ctd?g|HAU)vzKpP&D>Cq!#p?CD&?9-SzRSd?Ur^AA(L=PTb$kajShAZIBX7`eEAOwaJeZy>;*@i$04TG;Dvhsm;@Ca4JNX#B{CVxPLW$J;@0o$|m{#qI}m$Ad~-zGVF+cXDL=ZQ)5=(KQlCF<&s26!EJ7UYU%D3n$V<SBwgXtXl|$UX7VSD2G)13OZdB(qy)VjCuR0Uk{W3ux6mAqQ%EX~BQhGn*SnN|b|{?~BXAF?56#k3qM*&O%DYJxxmfDx)AeV$-YB+e;LY%aVrS;&g;>P%p^B<vkqZr+$+;%n#kQNiL@4WwV&>G+e%PyQET!*9qAmBcSGD<_|~0*9#Ps@{8zxVx|@vfW4u`ZK<uX(n*L;G-v~Y#Vno97Wqd<T25rTJ!VIl6NG5riQfh5-+^()4HfQoIh6&urhL7kpmh9+XqJz+{1Mz<)rEs^ZaAifi~J{tEgbK_E+vKD&%_T&h^NX$02V7I7Q|bW3R}e3OrKnVk0uAvogD86XGkKVJlW&z|8Gg;5nFEVMLt(NvZK{2af=-sBta?GFqf|=#_y}*i)qEY$Z`*Lpt0?rpne0Ne6Q2|OYHC{W&O&3{WBj6aDAGv1dx5*tUOgz9bPVTrp?hUfnr<x=~tB9osbcrQXniJzA{_V1W5vvb&Y58=I)JU{N~7wy8Py>1<cS3MzoYvJThO7p#?=VXCqB0N(YNL4u-`nh`Ql@#wCusi7noV^{idRijozdMSq$3!bSu=@si2JOI$24G2Wjx>N2tSZ6|kuy$2^*Dh$W*=4i4qWFaC4kkRBQT<_oiAZ%4+_~qr!rv9DTUIx+56rUCIi6~!pL;J#`>;nBK=V$NiWL^5ifu7)&);72tcy><YLT(Et*jvEzU{NA-nH6wlQ_-^pzq?+dL}V{91OY!}ZDd5-X)06>fxD0g;dny;T03&1Z<o}qQpr;NXe$AYhX_{BAO|>fRtw_;0MGFow85a>S71VFpm$yad}FwZxx!}U-@(OY(?kd~HpuY81zYm`WJ6Y~Pv`I;Pg8Doe+b<_e_~%eN6b&LDw@+{>=;*6!?I6u5-I>47VHN8d}6_{Rknqs)49wt>CXLsTr$Gqxg7wF&x#fEm0<KCn&L^i0_Rk70X#JfbhvkpZ_d>I<ubM$#P^cQ+|<f))*XE`FkSAo)fzl)ZD(_}Mq&u#ACmse`(#>0NF(G+|Nf@c_Y96Ei0w2$to(2rs6q|Ja7U8SYC)1=WS=;M7GV08mr`qSbc6A<G$@iEHfobTD!q<IbEo0LJi#FG+^8fDw0mw#K=fZr2V5}V@Y878#EeoD-HAVp<r~v<WCagn7)g#w4&2Y5!@AyGD;{~0R6)gP2%03@S!Z12dmOe;iGO}Lo0O5SkXO(e8r4l(bXooSeyh{WrTI0QYKcx_MB#m=XutVRy0)J6N9gup|3O9yHW8FW9@oD$mY8~A17t<8C%&cV5*j0kXsDqvj2l2kKf=qG!NjOPbz=zaL5P2K!xpfgS)ds&PM>fSmuWMn2f27RHfDu7<<(s%#DSNyPU1WCXb=@OBE75yh*y|_r433ay9@t5qtgS@uz>u?oIkmU>~-518?yFJx-4tsr4_WO`kU0_g>>_zpp`|jTG)G=TW{Uv-xS|D$Y#J%Zy2x(pP9HpqUGbX-^y|QSUv=GV3x6V!75KvOZA3A-CBKen;LZ_U+rR0!n+&DYyI;H9!~}EV$i(Lt)u}w57;Fz8+Xcz&O&q|Jg*i+6v`b@jv^<BWrg{3voiMDw2FvX$FW^7dlVB1KcGKf-_#4p>Y`9TtnzO5ZLG@yiE^AUC7CK^Kh*>0<Pg+s>`l3A3nASu)|FyQj`d6<efgugW+2vTPtzImkJB`g+zm#Kx1OGY*|(h_k$k>`3*lxv2aN+0%e)u^sdKrdxpTfw00}JXglR5UDaiehC$B)=YjbSrvPnO(5Q_MAij;!{@Igg7f{q|K{yE@QT(Xp9=$WBOj!_k7Usn;fLsb7oG#el^kB>c$paw)?$;f|54Nx>-(SoSJc1j@~BY`kP3QZDYNAHq?Zf!&y(U3nPk*A(~5WKQtBlGLm`*}lF{U@Zp^2*vxCdaUktP+M#rSjK`L}zl%fbyZ53>wvvXe*!j`Q1@b@6NG0WoOacMWcO`F?Sy9bD+IfAw35Co-8z4EC+j5r_?i@GR$*MRg>C~T-}DlyoC-G`u5od&1G)LlzPV{20LXHC{T{#Ai$r>D;oT#-(IgSLAQWb%bo42gjU)o(?=w(xz5+XrfPp7n*Z}u3I2bEH$-V5JHhi@<#8C|f*O)sfKX+q8%Kf30$fbA;KBP7we&LZX_Y)9=`X^!C{xukJs?}<mC2DvZ~zW!>QBo&>%BtMq}Yv{C+N+VDBr{ME*D)9CxlX4*KG8)9l{R#hMP0?#V{|CU#CUOJ5=Z9aSSC^o6fd^Y)w#h+L8MI+X~#@)v23=SBzV^mD1^Tc1EcvTUiMjEs1*_w<8;B@LG2&{Mw!b<xMC%5C+q}J6m8~A1Ml&ixuI+FcLpHTNqmzY)}qVX7TFddHq;B<2Xy+?<Cz(UHS04@rq_EK^Nz6b&e!3)U<H(jS$%_879C%Sz^yH4U)!Hr?|Buqt9mb-)uvSfO$&?Q$f;%Xu;=F7~^U}z8@(p>SBqcfOVW9y~n_6i;!gkl-qrMbxeZ<4_N};P(~zvBCJXl7!<a2(^)f3{9kqo_}~^vzJf!TayFLHJab<GArtn)y~VP=<Hd`)>DZn5KpHItd=z<w@yrbsq~Tna$Hb1oqbgJ=3!$fe3tpO5+!mwb32#ZY)YG|~1k13buQ~@DjDzZhWitd~5_vF_<z&hb1rMN0Sps^6*sn;LyhDW`+YzkH(m>{MWO%y<MtwpJl5q7a!uyc{#}M_9<4Fb4o%od5N@vmvyOnmCU}Z$t3Y@J4J!E+No$nyha6-YW9-LN^zd=vLl7Q{+6>w36e$^2j^<!m#vCs_KGAhaO<9HKT2|HCw^<<-E@^cevAh*_$QbmRQ8I<%cP1xKFN+}C}{5bBx*K?WnvH&@()An$^^G(Xp;_+sBuss(@#EVjuRXe(mH_I3)-7&5jdOpn(xZs!+DFIhaBwp+xxI016Z4=rg{GRG@V=%-SIA=WOC?H7J9i(!T-ts3OE4GoTPAUPfIl+a%U_wdODc6%!-7|ao63NgoHo-A`*|Bf$46*JRsDr;}ha$0_@+WL0ioh4tjfWhsxoR9-uBG~Z`kfH;GjJ<VQT^FqUPYP$k6v7|FIhEXDOvl!q3__4a4{og?fp98^H7M7uIl*Z23SQpSOLa7blQT0Ig8tozQ))z{^#YyM;?VWY#id(R%~?q7s+xsnW$eUy+XvK8Ai*G+ZC+KIb{&SZ&rRKRt<^UfIbR#pQz6?e+y$MuM8$IrZ_cfL%iAe0FJ<ujD_h22JQ^)_6T8sLC}<fUEkQM0swJfU7(h2>)*(2H^zrQ&jvp1Glb!}jgEgAtk=8-e1&4m_v5I=^R-tF!aAl{sM(YuXy@5p3Z#qa$DGOEg}?WMbTKjj;gr-2K|%&KdFhHokjENMzoB?l2}8SVFgU6q4t@meU^K5lLFFIzZ}q>Fn*GA#QxwmK)ibU2XpIYY<na4yFG$r$#D7tbuu5?Sr~Bj5j1_iseSEt>33^wCGo6x+9Y0iua<5(^iqK-pNU4DWGV=_*jOt~oecOv%%{*f3H{tYt*9U?ZI3g51LA*b|YitbyVJ?T3$HZ%3HFNN-JI2S<D~kO~^%@Y^uA_+vA^h`a*X?&SLUIoJQyOS61qpwFyB|v#TGt4JX1`<UzzbUC3e-vIT<7Th%L2WOck@E)mr(GD%O|@%oy_G`a-H$wuaH{sOmYUAr06zoB^zD3o~GF`I@B^5J7&oRv=c!Ov2mVgd4qNjqhJ9StY)$|=UTH+01iR$arrwVi13IErwJK(@w;%t@WBcHAhmsdeRu6d+J%_aP2pySLi-%$Bb^m0KyWc2aZ081s^*eqvbHu6CCv4y*<R?u*kMY_D7qH~&_jrX`BV(#7u?la#r;gsrZ&7;G5S^tX2PK=0~3BbRoCpuvr;X5=5Le3yov2rOvf!%FIG)|h$+@6N@>lBnZkTnMn#^$5ugVH@Lb>YlpN?How{t3nkwS?*+toPBBKMX6t8WRy&a!hie6hWngT!9l2U66h}yDxf;H>)7eNz)#e1vf`XnASp$gRG&h%gi_;7nR!ILj>3;4i(GE)Pi7mtM9IaR4((_j1Ik3$L@h_)p-JDFivh{v$`R`%L?>Rnf3kkA(oKAECMC3FF)cdpwH7-n*pwOf?yMv7Kcb%5c+$2RvsI@?IL%H+DF*H4sO3gaS_tEMCY=Q8i9KHt+eoTC3U71D;>%`_w^aYst0PU@dX$YX9zLeM`S29LQ3nQ>?+9>KIn$rmLDad|n()6Gcrq=9O|iey&Xt>}0KXK2>02+6F4SJbHT&k)KDH!N1Qk18CSqyc|ZUX|@q?l_KA0}&9!!pBPv3n0pK0gUIF+$N1$<5l*`?1G1)WGUs<?ka)kL6Y428E+TKG@da+uKeoE!Ot3Cf1+clQP-)pqD?mF$Cn2Ic@I8Q5K|PGKV^+|sU&`nLspzvR1yN?$^z-;!a(j~=vaNSbiHe2)4K2u{4#gCgCgd>j0#*F8HF?B(gQr-J}l`D;>YsV#Sqwo=rMv<`wuywp@XbVco1TJ1quYGEWA5lA$>_{;Na$nKSy0)*S&$ExS`4d4<OO|%D?Ws?}|nSw;Fda`z`#<GFtu?ZyxFT&&g<75I%yxH}ABaI`1{OH=7W2Zp}~8e0NZqm7or3HzvAVlJA&)D^&u2SHVJwA5Odr6OMA<qoV^sV)Ac8nBp<mk+?>jPu}QAlOxApGMUlu;J(sxP#=M(aOo=;SYE_!pmAu^=P{Sy7aL&arU|x1r3?^n0>NLG@~I8BtRA-fxiCh)4ZH|%;8-|V1t!&cDKp4!Gx!$P*octxGPVl4pbdE5VF(ROY5t*yZLbxpWeW?Nj;R$w-~H+vt;Hw<^SsBX)1iqa%Na~BM_|e6HFN)oXyD+tfm4JNV5(`QN{N(DJmu6<p_G?AlJFGQXA0ZZV_#c5vDzYc3TMG`B)33@V_+vccIKOQe1{(5u`Vbzx3mPy92+Gr+e{%8X>uF!GZwN*r?n1N)Bmd%yNq(BQ@=L4iLERbsI;=fa3OQ_UxY6GQ-_J{ENkEq6>Oa1G;4N{#i?iwm5;;ot}n2oa4^Cffv~N)zglc6t^1RIlT<8ng*px)=J!Ryyq24&+P-Btt?>%B%%tX0nwHVB`eRY~05#Gj0d*#+#rc@?9mX9A*nAeL8<z{ks!*rJ$iw>!Nj^15;iYu#fh$4J8B8$7$Bujg2Tw|ZP}u3bVSMeFI_(VvClT)BIB=A0!SFjGS@f9J3?KeTrw^pvOxWekJT@A~736zED1Ap8)d)G<MIu#+TJJ~y8b9P!1~R)Ffz};4+&q{_Tp1+%Zj_WttOs_ZZKz1xKkWq=A(*z|!zBT+MhfKgZ(cbev{3e7%mWnUJ)@BCTXd63IQA(o0b#7cFZ+#DY7|;(#gPBP>bR`p&-9#pseFh`u3eRoWYU<%W}OLYn$V1H-`)E_*Dy?BqJW-D7ft&MrrqoI<EzeG^985DqQiWn8lCrUi9NGY``doBUsldJ*Hny84F%pJ&?*VO$(j)Aa#N@&mKub+_)$V6&V=P<1PJlHyiadWF`fCejp@=}wfd;Hjo0pIglOBJEIKOVim{L3h9_v&1S0qr*%kFy`=tpQHPi=3^qFs6?G?*m7nq!p79fVq(GT~p7&u1q6ahRbvL~ul*hjO`y80ge(A6}k#m6B?@2O^vM(<!*Ebb~UShATX+FBI!WJSRXXboGYw5!u@4u!|px<n~r0u?T33+#Nv0~(Fl(?f(b7N5n`=jIiRd<6XA>>mq8@7ZaS7KGYD7QL2!2!s#6Sb#paHDpTCsC2nzoqtV>3=;v{l5{!Td)Rzaa1p8|F%k-ssE)I!O0QJBPHoB;-*UaTx;<hBzEz%lFz$e%X&aW4X=hf06i{#wb0&eJeV$5^9x#D<!&1N9hd-qmyN(;%4HXpQ^@}+&acvHD$~L!HfWiOOkO&5N2^A)v!TL<)$?E_P4vx;G44|A^y$^vvLyO?Ww*cx)INElN-lri!?9U)!bu46V=yNestOatK-_4JV)<mI?poOg0BO(bi3TNlhebz0H`eUk{!m=ZU5`%|^d*N+xtB$kTGtBcXI|1&sWhtA|23~)C-!x2_!A3(A<0-jf&N5q4NkfhFV!*^KsXSVjua`m&VFD6iTYb9LY{%h)7;k_V-pI-eSdZqr{|4DE^>)J_UG;vV7razM%$qhXs^b;o)myb`cVf}PeE1AnCgV~vQ?~^_h$`d0m~aN10*tE7Pr<7lf0nBSH(T+tsRg96(8LiGq+vZ`8zK0>(nkNnO6<y(^T5$pX01OpHQiJ_g2qPIpTN=NmpFRkQvPk!tuIs-9(SYX%@be_ofzL4<^+c;Y<X6;4j~aEG}ow$EGnY#N8bv-yNNDq7srbj5+A9@)PvXu+F?$AE92+`UN1JbVUq%p2O}=T&1BPQW75ZBH-*PAutvDcA3_SbqqDsIx2X)3(Q>L>HE`_zXnMcsmURkc`x6-yi<I1^vze3{^iMW7szD}KHG{3d?J0QQaWgiizzmPVcd4v!ps(AiYb`ky*~_|mdtFUIf{icGcZXA*!dIi47M+$G*%Ngxey*)xY5>A**A>Ms9F29o*r$%fF0NC`wOH!8i8w{erg$fc1HiT?1LmQE&j&#MSHhkDss<UxtP=^-G-)<Rd!=G369WXI+6pBu<szMy&w}WOnN^hA(=DljNKX4#p>3#MZ2w9`R)KCKKDY>Xwb9zs(JBr9u`nH_6L<m%tA;{!+>yNH%pxbY?mDTTXJDS&u?Ylxu?$>IE0io(6k%{(akr~SINLPz&&cuAuSGCM96n<|btkMRC*%vSKb@B}(GhSN&j!})R(Bm|y0V*_Qe=A^?D-O&>q}5xn_|yPm>;Ra;$KzQzEC53Yj9Y5cP|O8;Yqc>Wu<2-aA(hq0>d@V*3CvKFAs!Z32LK~$)L}$&GIt*1(4jVz#M`V@3@;s>iP_iCXS=etOOjH#0K(reVeByb3`F750#LvuQp?#XOq?u`D<2tkbL_K`pTuL-&}Sls%$g2u^j&@SSED%;Y5nr$16dTw11e&ISP9pQ})K63{2eG!S&pm*aLlZapA3;vg%oX9cg`&bmfPnvfDY}?XBhhvmB7wDKC-aJaLg5XTLn-Eo~E<lV8Xynmh_6VH!Sb1yK?4D*<1}?;yM|8t*QjkQLW8L1?d?dxe17vvCe;FB^(H4(DU7RDnOjw8A0s6^X{KWr^mXYd7<6LG0!g=uuq^Z<Thh3?PyIn!k2bT<xQ_c+rLqjcUPiAR|XHxzL`883p+N<EgwR!q<}BMpx__E#yZ?kAR?AF|}aj=KnNghS>}VO|dD&DVhB8w6aO8Bzj6~Vd{`gCImcA1W=2EMUtvFo%>vCz@#6jtj5?r;BTq9KcY@Zz8`N9vHg7ilysRmY1-<<%%H^}thC3ZrnstLQhKxYoSGNSPJl|xM6}zYS$)bHd49I4`k}qH>q~s$2xz`K37g(Pas-TZ=}DN2Zp}-3V{{VJ+4@Wq)c(<8jnX};e^Gt{ZO7l=f6>?A6##u@MpyeR+tB{#qo&<J6;{KEJmH?!M9*`B=omk3ER-%Pe4NI;viSf7WVx$^Zbny$__Lh{DSRZ9V!nU3+@EXy^8kpw^~0U)%1kJ_nqse{k*RKX&;tXGBf1Q{jt`FFIBc$1$5$A~KRz*R_2Z!!*P#`%dGl+j4Zx*f?Y&`wsiWJ=ORUJ=D|)cc2v|r<Fqs6nX7gMYG;aV8`kKwC)QS2stccL$af<Pfw<b;taVM2Rcld@-(g<%HbDpV<Q@A!D>nD4`A{B@?oXW^kRJsiEhC8@aEQ}!6+SO7iSLt8^<dCTP1H#;@e=q@J#e)c<E+)t#a*zfH$kq6C3Jh#aZzq%HC$KOw$sEN!?ozS_#Y~q#s(a=yHuGd_IAQ7r3x7^`EowH)i9m4ozL-Xg=uc)Z-vv1{NWiUu$!2X0(mynS5b;q?!D{E@3;o8_yOEtD`6=LFqV(r>>q38mFmT70{Rn|$`{1W^T#G17m;fq;Fb^4ksi2Sp7<-YiXLv73sP?Xih(r;ALI!pf@c`-o>;MY_5YX(0apkkWvF^YLjj?J)`>-$)$w(U7cYqaf_>6Ss+%~WnHWNNDsQ>|?hzPa{9z^UxWIVpeib^q1^+3_{2{XYDyCI7<$iyofhcSeL2CP=Ad+$)M(JeC7X9}?kA4?M+jilm(3<LrUFy{AJa3@nUczw}-D3e-5>ShwcNA(&kF`|-ic+tyE0t6sXTm%g~*o^@uJ08V%2(OaLEX@pk;o=w`wsnz5IuV6<;0PMjwa{Sik5DEYVff#iNh9>dn>oeoXNnNzJ*3up7?TOh$$6E^6YXWwIgMBr%&8+ikPWeXkVVCXrY#}20Kh45M*hW<Aevsk#g~-xAf2m8#6!+eYZqfpoN)SC?1-s5WJ4n=9}f<w6mGxh5g&gvmX6X;7xMxK@FTC2y{arKhQ!*7+z=>YdKT_Nwycz~YVEzfCV??<P)Lko6BjTEB8P<%ht3aOB-NKK6%+H2OY7H8)1<WY)bJcga0_bK7ubQ|VFeu#tLDL(82xR*c6Z&0|JG+D4$~)|5Da2)@Phpv9~@y%R#`5+gkf|jGdRMU<(rNKN`qIA)6M9YCJfCBi`RGtJs|ZM!fJ^kJfd!(2^&UZ&2$sU&FL^zhX}sK4IGKTV*8emh_Sc@Lxi(DcM0?Nijp9hr!tNOzald2=pnMk4;>WQ4EwN#imda*$ged6!xMB4ok_YaF0_Khb3ZH$4p2t1CDIsfIrt&iU1h=$v{s*)H@nmlF6q2+hmjk|w4T6e9DZQpCa4oCpV)$x2xEL9f`P$2q5RIX2n)@ZTl|@NP#z}#W&41diX#)GMN|>Kfpf&icLE(Eg$m{gqsAgF45PE)L+W^bzT-(N4%)PY%`vBkHDbse;ItNFE=OmkhOG&OkbDPyCXff-b%dU!d3LH7k~(4>iwH;PhRMV+5GwQ&Cfmf*f5!LBAs-VF09<_}_6biW5;v&u-bxK>Z^j)yLAsE;@HwR)r3B!zFxafdp0jaS@3WG0F$UvAdEpZgNg+xgN`!7Lp0u6mA66ZCV#<7q7uhONab_dI9VG!NcRNl4dyS`Gni;2v*jrJs=Sf3)jENFZ7p3U#)0pYbnAq`uL6#_FA(e@WDr-cn2n@StIkP7LWf7b`A}A9V9PPqasbbdlbCL1$)En3F5W{ObB%&7tV-l3;>oAu}nI}+n2&*&7rHe;sPFY1P3|xde7G~!CTok6!2qd*Sv4`mHh#QATs3SLv$!!dC#0el!6etHn=dmPcA|mvoAc6wgARxyw6wfe>VMGyyAQ2%Ek&&RZX&bJe{?x=P<U_J(E=Zn%g5+DV=;^}+@-)kkh_BdRbtJ8}Fcx8^(f8L(t9wM0(X^PRnW|I)V8?H+Umd+N9RGhaP*tO0ncK<}H~eg4uU}X_mf~=%fv1O1X|v^5gT8moqV^*N)JjrF5_gErfZNxT1;(CcC8XN;R34_HvWJ|3>)Z2n6Qb%GAj_q<AaIEuy@O1W@Qb1#F;~G0t<8aNwW^KGXoMSE6Su8|pKeW^U_@e-@O!gFfU3n}lv#Vsl`8HC?caXxb;HF~Y4eL4d*T`fnGYuA{{}XCwm~FCh{5Y%&%p}8`2IfpQt-;A9H{n$<Qlp$heBJJse^|QViw%rj#W$YU`e-45qIngi;3VOH;rbtQWP|jLr!uyX~eizFB7Hgn=YA=r$Q(ttM2I8evm+$L=1&v)D&3~%8N9S@W9!_pJNl%Lxp}9^!HZ|1x6wN&~XJEUSJ$XCZf8-QBL&$-uFeic5--*G;K?tM)l?<vFV4#qo$2_)Q&ATGx3W{7ERQ_sPs0Z2vF3Kb6=e8-;xX^{6XSTiC^^Bnp495pk+7-rAc7>JyEzs(Naa~zK-X3ggpY&Rk)2+k1zTVm$zEHZ}g`oHs!CA{Q?x;t-0E(4kS28uK}dibs#x90l!iQiBq~$80vXosWqYQAO*WrxirN(V9o-|qQ$AQF!&J<4kWt=w!V7y*$wsTqV9fNaeu@H5jy0el72i;C8sKp2pVY?rHDSO#Z=vcHRT>0s-hY+?mo8aq2Wk&;^s)fS+1M1ZyA2z&9~4%IN4?P>wA3in;0iv^rDod1Qr;5H177ItA<ty{?6=&ULt8mTyppuMb3l-i>f|d@h9lQZ{tNDaeU$&GpY{7_YGe~x1OO$VC6D71K<Z(0snPVo&vPLZ>a;ADiS#ogV>h}>E92hwWJEO5K@P3H_Zd<<xI5~+Ec;^v@#L$*&3u*D^XUOnH_DEkLl`bg=<4J7>+rJ{8nA%ufY*sxqQM^p8Nrl1ih8Y*$zo{K7M<x0tld+)r{Vf?|jXsl>ceuzC)k+mzo(Sy|jicV2Gi-`foz6eP4iQuaZ#>Hv6Q9Z<<I<B|K|RbbUtfS*w*-qH#9|1pWXJ1qMfHEeUK<7yttpv7+eMvkJH5ZzPa0s$DJ=XUz`(?CBm$@?R)$oD&DAmnf8JLyT;*T0ZSmrfCy(U#pf=3GAZW3rN)f?gzAL;yqU;4jwfWg)U;)acL+J<ra`tjLp(iCG@DGbhgc%dY%w05vbI{Efra<{o{{&r)R7<l0KskhLKqG?yyjhcA%G)>{kFo6c_|9!2BS_;ilCN%~j*rw!y{n`2_KwW)}GPQ|yy1*~||fQ_IQG$%dG{QJSpT_1G!IhAv{*r}m62kmPV(xY)sBox}lZw{)z8Pt;0n=SirPMP!M((X4iJz}f4SIahO^AIB?roeZc*xe(1KZn$Q+c4(kuMMpYSq3G4qa0WtjFP7^=0_+8oYy9Q=#wvxSdmHoLTr1jO9NbKb9|+@TI3h~nrvmWt9TF|L1QIPyZ#;gI(fy~`?NDU`W3&nq0Ha3sU$;fu{wN=_AD~dsTnWvbNB3M3@&6`QXus6pEnO`4*b3;)fXkA}c_Z=pUF?cC;QfW>0P;Eta>oE=R-rd$6D5NTSU@!W0KK+}Jc4Tv7wM3r(W@4Kkp2d!bSXJlm)yBP2}&kESnLC^FbEOF#_2{M_JGeKQE>=n>rpfk00db-vl{7=munHml-3`TKTt{3t)jDw+;qb{kL7J8&HE}Rctt)TvmRucND0f8Gi<D6qLT})Aca3oP+DvmpQo=l>fR#-t<*)t1Hey+`EzpI6BV^>S0#V4BNZP2SwOeAol8R5D1QrUF6@ynI*tiO>e%p#Jyv+e#c|pK%)6Tkisdr`yw@hY_mz~WdV&9S5rf=K87!$_7Qhyq%x^N!b6U~@_@_;+I1I)=WF&8?P~1rnLKS)bk@z_LIhRBLtU@E1+|fa%QjaQGh<T?U{xmv9>kWHcEL-9bX2!en$v;tCc;l$YXuZc!-(1i8p=ASg2*v6|-WEe?Yh|>3(_;Y@a^S!e#+><hpd@99bGv7RxA@Zon43e)6LJT%giQ=YnJ*lo^d5E<3`Kk}8>l<E9^<UIa3bk+Ps3sKOKDEVZ+GuZx8|x2FabP*f;<A{Q8tKuvlN*Nvcf&2^vlL!do~(db)6XF0`)f9qAT~!7v!DAzYK0JjliuJ$yRChxb^=QO^){Cludu{5!p`=z&P_7P8H`Rpf08B-O`@qHj6%Q`2%scXO&nRdc&MJ*WLc+aESw%ujr8#Kl}I-n*$XzjQAgKG~a~DSM-hQ$dl3X)*~Lh9#tqFQO{6iG8F-Mt=erHQ5pCT={7wDdgPc|I~i%~yc-3@q?xVShI-%ErMgNEIQJ{-()MtC#n8sA0~N2ThbUgzaojYpDjE~u51_r22n_)$T#wDqp_+NWd=6Dd`AVn6@|`FkXHt+uC>cSkg#tX@hN}kaO^@Gjhkh}Kgx+y~6%QSjcf26mio600{&xoOcx)?e<`r)Ln!k-bU0xvWngEQb0hawddC42xS%dS|DPWVyy^|?DZgnFL^T|GAI;?Hvp-jj*a$+7A#r=%3fe^^-m!4&NqIpR11s|?$_R6%)DDVUP`b`|oBMwMq)N|Ex4)+g@_DmYO`^z4HY0cqe4EU=$6dg>V+-{}$?jGmS2lRGgCCy*yz53*LsXg)}fsjg~<m)dA=xL}^IL(9mZsD-RG^kPhzvO0*ev0@S^~jji)Sc+n2epf1%futvxSirupiGoPY_-!kf$kmG8*X+Bj*ay$;U4;C$X#vWChy>rwys`{q66kw>VHd92o!r4{Vc1(#;P1^a)i<5S&B|3>@cyx_&6d*mfB&1(dr#GuD|+zC1^>6!$r4(FF<BLXTzjJ@mG<`v<Fx1L-xK72nQF27%C^bTc$~bBRl@`1oDU{D9ewRA9yX&VvoT`@a#8y+IBbv>z4y0RClH#U0ubJ6Fw=pi#6~FAxILKisBLElZt|3bJ11E9!S`fGF96^pd$4y*A?^kH+s&l(BsPs9`<{bOUhW!n`?0ca-XrEJh()4i0%;<u!(^G56<6Mk{3xytMQy4mYmS#js@tuxKzG-DkJlHOJ>nLMZ%qlDCAu8Z$R?o>jr*Kz?d+iD?itNO2ZLsAj(9<S7)8X#Vfd3`m>CPc-vH2jVcrPlJMPr@a*G$fy{!bPmSsGh-sR_YHjfi9@p*e?8D1J$3((VVmg?OmrxPsx5&z54KB9kD=n@!W6uOi6)>JO+mA$gWiWVfS9O5Ipw%X7Fm5J<d_k$miPy=rFEs2fb=onU*`WoIUsd>hi$JoHBN*iiKUrZ|HdZJhdl&HfT)fM;0X8(}9>_2EznD5@4D~&XoyijCMiCuzn=y&{AjPwD;qGYio?xuMUsDNgv*Hnmnz)^BGF@<I78KJo$|-4mKh=@(F~l`fST}^6Y~)$CWpf-j!z$$rY}9IT^>(sz>3QjEK*bRud^Xsz3RjUZltG}UfGFE9Hvtg(5OWL>`nGtHT5h3J!pXT>V{f9_6L+@QDiPf8fGPY9mF_AtT|*xIqJUXS%oK>TdTGInByco41SW)zYri4tByY-qK8Ioq*(YT^9caG04coKQ>1M|E5DS6_lwpJ-6}kqGtNF`R0iAwdU7R84czD~(Ee3Xo1=t*8{l}&|P3kj0?mKjfM=I3RxEzk8$<+42qn=T<ur~IRdI?T$q)F>n3r+NThd36aCja0*3*qZSsQ!zCrHJoBxj6!1*dTK{Bc*?=&NTaGU@)j_(HM4RF#kR)F1B4kU2X_4H%IDytypd14$<!#ydQp;Ez2#jBF7Zx_W{~pIPm$I&hF`S6xm}<@U88GxUx{3X^-%D)WLL>l*Ls;G23F|w5G?TkVwgXm$1T5P*U3h``j(AoUy72sP3vIZfht7=tYfWEVJb{bZk|15@7MPM_McB<+6w3l(3-7qfn``cx1UM-*N0~+}2qR<qnpVu@s=+gC`sY@*x@S<p<wIw^mDW&!XZDNx8gm`vQRB@MP*^af>2(h1R2fs80Pv?I#@SOUO0v&s0^NM0Zr>EcpsuX`z%xG4svE-F$QRTVV3=U^=@~{uU%jj2Z`sld>sfZ{6a^Xw#$PLi?hi<-Yl%kSKQXidzc)ehf}`0WsMS0mh1R8ECOD_a0jfgHQDfi~{;PvnkDaBk}Pn8G<J2Zb#VKE}_3AtV0T(QAMw(i^yjKxH0RU9~Y&JT<jQ)NbuXD*{1wYke;D!2cJHY>|da-9Ox49FCE+@u+|=@0>=KdC;TicfJBD>Qc*Y1KO@Vs9VL_)lnO42oC%bz@kbNNlvsvRe5napX$-;cfMK>O2%^e|0k1wWyEG|xZzOk~yPf=6JznCoWfj25pe5S%gp_Y2CQij@Yg&^JS>?dc7q+9?xKu3W&Okjnc)d_rO#&$(x}l6ZMIz^w;bKQ)U+U=4Pm2YA7KOIr;pqX-HgsxS&)_0}lqCc$hkkb&KI?7=_DI01y%y?6{NzD{79qK}(qg#zS}HAD16;*zLoyA^)>e11hXk$KsD()tnqh4oUI~7Sn~DyxB4UbVL6)5ML*kCxYQ8P-8S&rHS77WmqBT91&_vvG?H4xO&P{ZT7Uz0v3^6)xBVXMuROo$$maf4-xR8qBf(nvsuAa=PVm}`wm&l2@NMUrwWz;%>SjxmKXuBdqs$zmLM;QU`gLR7)(?}j5`2AOl3w$8a@jHqeL>wNI*5hCdtJ%2DgaH+2=9t<44YFu`iw%xR%KH3-u_RwQ<A+EZ9iYqDm!0t+JTT%&LE7}>y(;-<q9FZ-<4ZJlJ(Q|;?=`8(;6f*1W#Rt{theh2)+vCJwQ=pT=Vj>>mqh<$_V~V=J%n$0TKZH(srimqv`K!LL-bK+?wA0QtUEghENIv%i$b(Z5rt+Qs%dLTYwy8<)wEt&rw9T}!2pV)<P#oHS7ABWJ&2ptU4+~Uuh8mJrj(MDCHsd~#+b3f9w7l70UZI~=FW&ckCN54xrF8#F%KyZ^O88U&{?&-cwO$?tt<2iv7$sumLif3SH!6zp_wACTG7U)X58{$RQ^U(TH4lV6&(6EC6ghSOhTYiXr}j5y|RcZtuB5L8KQ6dOV&{<G_uLi#Dvtm4l=2NM9HElL}tJD(~CKBLQ6;FBA&db6r@8fPg^ObB$9Kxh=$|}QFIiOWt%GT^u<|pCbYtcSpaF~=X;fv5ju^Sr3e}!Kg;Fx$Cd2~8gjYXqRziCt@d<>a>9nTaP#F8OaIGiN!l`%REbvXX_k5MG&S!fBz8Ur8QwB~U<na}RSI=#IEzWU7t84)CU-U@wZ)wxS~{M(7U4(YvzbCU{~JXnhRu?jD;bv6enw9|WK2zm=jc93BX56>>mJ9%|Fjo2?x4|RT*vrxvXP-yLP{%>EM9qnEn8mY6>~ZhA}VhBPgOhOO0kR2NjG+x>Qz(QPsv2eAK9PmEobB(Ew!x`UMMW{iX*L-2SuS_d3;9d<}R$m^&x4kYGlT}IMPBD&my{%m)%OqFrGE5-Y}LN!>C5hbe36pQYeYyXcBP{Yn3_uBr-GOqLt%sg#Jbp;)1;9lMp$xnT&V36kpXz-;q}TILU@4Ir@gjvkxZXm(3+XG(*p;BQ%Rio_$&(GgT5Jbnc@mT2<OgQWyIgZ$>dmC2n4lCqygK$Y`R*XM|DY%4@ud9$A;TG}U{R)zQ4D!mkM#Zt{_RG;@$0mewk!=A3&tIZ-#PVbAz;N9FoLdXyZ;R#ZAN`hS5tjmdfWH8U(KjXhNy(~MVf8DpkstVZqikrGb0>M(^3b%d;oNvO6>nNg5dnQ9{YTD&IhG?%-4o@hlAGJdA&7~Eg?YuJ+NCoU!mO)uJ!U{95J*;FLOEm7`>%B+_!QS9&%8k%rbc$J8VFs47z(ve7CEV?`{o2J;wNhTVbrV+g@eO-`d+_NOX$)doPCau!OwbJPoqSsUL#afnmTFF)P&r89X&8yKCsZ25TA(sgY*P^iGI5tBQEm$fwxKnCQa$nXz)G2y=6H}U{I9a?!sz@}ch)5ztT}P!Ekzuu*1XXo&ck_|XMe4H=;(ek_Ni}DYoaZ#1ol#Zxg<n`R^A1jt)+0ay2LnjZfFwZx5P|{&;vhlFJPbf~AVK7CK}hI?z=K3*u#|)~<}d;#7%J#?*Z>rP0E1x~7ziL?!axZFOeo-k2>={Am@vQuh@gN)1m*z~I><nP0iq57lq49#43!8D9kdi9RfB7w#T*R^7&b^?gAF#YV1^kcNEjdhumFG$3;~2`zyk|(Zjv<MKmY}bSKUyUvFAgr5g8f)U<3;)pkM+C7(jq!!Ks3x;1gJaMg$m4sDoi4NTFaD4@6*r{5W{vfdvH!5-^;tPPrj>)KpZ2Qu`Oy#gw9JMg~n~6jWh+Mpai$)^26dRPPE3OCRSoSD-g4+Hc9Nj1?Da;#%7>t(>@|e_y29U8Qu+M4n0OB{B~SFH&%+W-|*9%^>q<ok8?Q603;XaTpDS8hXaBC)HnqOe>D~bhN@R&7GZ4ki?ljW-{Fbs@}yqMpU%fRcRH8W1>pT((y#%rKv0?A0;R?tbc;sROPP;i&qx0*>f6*eW;|(Z42B9dH|zT0SpudiQzy&7-ou+sj>$Y!AFxFn23r827xFM3=CsZ5JW>bV}K<<00<xe2!m$$lDabsdG1O`Lb`bmZ$IyBKuPxyo<fo5cF}T#PClhtXyus0#H1XI`_L_Vg10pY45QSN58AI3Iajxvushd~i258eL3Q%3lr-T?D^Z<}IJ*nD4%dX&QAU5`0`Oc_ZkzL6i&(N9T3(MPS{s^iC;Kq_ci^yg%_<adJ|BKogBMPOXC>|S_p&#XqvP$$fsK5E@yGI;!q=3n6T&$YfaZKa;N*Xh%3(CEfR>0?;zzPNKP0zqj9bNAV20n$Xc$TGSmYeS2I)uduvQNaVt2I%j|lFMX_C7yoe2rDk81mF==_fvFL=)Kis+{DnA7{G?GNN--1q1L+Hg)$4Lz<5h*t2h8s31O$Er?dRe1E*9WNBfen==)qTI1SVnnN7$l=VSlDmSQ#Utmx)Z)&zLs`*(J=gebp@4@IbhSn2Ej1vnwgXAg6<quRo}Nq!DRN??Ky2D$7Lw~NIQ}p-1X10Nzp5159sM`M+ElW{^~QZm1ENnKaWF64A?;X@osjxjSCZe!HYAqx^4Y@p1EB8Afu^GsW3N9ihCrPWk6C^vo`slR;T)@Az1q&#ra4yKjFZ*3k=pZ5b#LQ_6}!RWs`D&EF^NIahqO?iI?P#16k8;GHwg7K;R=EWAF~>CYStczhrWkEHH$UJlGs7V#-ISmGh*U#wiMEpu_sok57BCI!!=)4Qk$X$fY>a9%yy0%%eLLDfwlko!x{G-Rj2TyyIO5ZMFYYszQ5SL7F4=;WT)&VyCQI(y!b(>E|x2lbG_8JC943OfoOVw(>@Zzu7RL^&11OkE_QrLY>^eE+e6I+v*)sDo!&s5eXZE@jPNQa5swTvk@Rf{7_Jm5U0VlBI8mY)8nj(H9zs})vOwfNAn)_B8Cu7V9v&-UBAe{dvk`JN=U91<-V4YBM`=5zK8UWo=|P4=o`!TRn=0cnl)t~-V5XOaXZinYGUo}jW+g4}1y?DW)w6AQ<CSqAXb>IGD#hZgv~e6JKPi<#k~KQs$+4)bTHVT9W-vN>JVb1^Q8b4iwY1K-klaUm*zKmHCn<^UGuUpEijWFbjl-{D`O~Fc$_{K6^-B%-rVc!)iL&_nby`s_T9Yuqntj=wUg68+u2+jWU_VG;>wPbsLHQlev%FeGV4{QM&s+`yECXLwm}mt@xk?%v&@f{T?3A?;Xc1i?lapz?@DlZT1M4tF*n|LT<xnN?xx%bi$u<kb$Gm5FqVqg=SfFCs-?MmsiKRPA7#{~*!aQwRnjM_QjS$A7`vuT&g*BB=<_vAjxG4Ey_rHNYVh#kpRSC>+p+%NtG$(~Vp6DHQn6^oM%GSwl`WF3%K58Hbqi(U*RE<)5(S!y4W+Iq1YP2emoFqbpBj%Py00G(dvwyVkXWvJ8i+Nfs30T4x+$Qkw4;h24RqYVz0S69CY(*NUn;#ccoR1#^7+!;r3u7Da7L(^iSJGxd%f6mv)R9;iowc6>M>D>=0<9Gc)=izBvx)nd+0x~u7`f-7su{d56mCZZt%b<FEulPKdgKq0g@poKks!>5^vt@Ogl%;o*S{q(0>i3FaqK%1)n=9XzazARBIKocxur<9u5Q+H{3%ryzQNXW9fmz<5f0QObDX2S2c|FjNk9~1ygg|)?v9iG*$~H_H9Lg+4@>YY?`4S0UR)x7;Ra$N8*B-L`~B#8e#t}1`^h2oC6*<F+$;kBViLD?xG_h;6nKZY_TTDZN5$MYrejwOKN0#rZWd+eGsXlhVQvPpaMCGzT86hUgQF}um2+1%0#P_EBtpufB?8ik+#W>yXNr{vn#Ahx2AP92{kWeO*w=rBq(i`8kzi;mvkoo)wnz;$$0u*QF+UIXHGz-?Mu6GFKNc`vFK8T6)YuQq9n=}&IT~)o2NIy&@1yUp$oMofTtHG{;SDN9a4TpYmRJUr!&_~mVAQx(<W^ZIpSiK-tsyK^qhkAn_T&kS#vWmHw8z=HRd3XGmrAZ98rnwORXCNH3(zg!HQuS%P?uT<e;(VQ6h;~AaWH`5VAhzymmKh7!eOWy3eBwkfH9TJv1)YuD+`{i;t++g%!9-qn6S15#=?$;&e)p*a9jDhMZX%Q%B4t7I-X30Is_wnj8a|lPKSe{*v7Q>BFL_bv5~&Lj|>=Ej$S)y!|O$8XB|yp{cBUN&&2SkZ_!FUQ$Q%FwOO;roj-EXO5ov{OHxrL7$ZrjA*}F!C4gw5p%WuSIC*NkEQ$$ocO!EX;>+W5O~i7Y(<_DPs14^NW3YkHWZR?EQ3Khbw$q4G;7ybnlfO3~>n?XA&XS!1;ZYHk6)2&TvufM&OK#oqf7<^_9H7OZ<=|{^2&Ip~Z&eV5%B{Gv2g<6<W|p{RMbu~{!XGV~kWrc%so+aNkPME7>X)=GNM!C&0j;w1WX>>J!qK|yeSp*`Hf_=2yN6W;AlYX(I$=7tWN@IvGIn#jr5_QF7QZGLOvmpth+f{;dXA!T)2`*axnhV1d%V(1_coM^K($&1z=BqlCZZZv<m9(0%7#yd`0LW^f}NRBdT9?69cNzRlP28=u5$0@*L77B)u}~B`tnxY3ZwXkf9`L61DwbTl00?X*!}zjBT(E!D<BM3I4+o`n`0HZEq?eFiJ?aM?;tmJ%6$YsQd94bXqf&!fJs`3IRC6OPBln-EGX4Q`59Sg=n`j~lzn(rAQX|W6ee-3aNaz=6!NdC#$@B@rfH~5poIM+GIS`6D}=YX(tlO~uXWV$Qe+@wZnoTNkYGdGRGOJhZhFbp*Px4-y$x0)cH|}K*Oj4_<PwB=Sv9PP#Ca>{Wv)ghrbFXQRyVID6KbS5{XBxuXi&nr1c|5)6{Ml~c)7V+3_5CbgU+d?3jm=cP(gS9!T}gEXdq2kOk%{6yxkfF@R_2CeSitbHwpMz<+rj7I|+c!k=b3D6hg!8_yltE0Xeb5LDdrm8hRBc3CRr*jT{;loOV|e^`Cv~=FN@LpC1E5JPUOYJCbn#iN@pU>L+rudOUjS?(D%bp&0iTU`$>Z<5Pa09Ldj>mS-(3RNVr=03skzAeRxrxaxOEX?FWie}mhqh~CwF5z4}10Ii^VMua|FYulcYkkw9Cps~RkVZjPsjzv<GA&rh0(qJqFc10lpwm-E#9@M`mtK6*aKMPirRbiN+zLF6nrw3Ip$fjm*5ju{=>U&QUu)H+qa7kk1mmEYOcuc5d8Uw}Yl;j~uG)^~wd=N*v3^ahBJMoGtA2fvLBDWhwma#Mk`Gdf%kx7Km@Qob7u!f$e@2Gh0(CZ$_0Nf}=<gzn+utfKnPp;m}<n=6GEIa_m3c#7x5CCj~oo6rt)bl5r?^aolx!Uo?gI;l&_jVLmKR1#po_{otgC{~FhQr6z3T=uZRtRtaOY``=iQ?w33_3Y^yUk~KK_i*<W9dx{!~_Z&YN+S)Y+q3S)rHMDb#stqGE0^~%VCBeP(R!KKtP+n=xEcr{}e-ULMjU{k4e^p+tS2;QdV-F=;#V-v}(fG@pYbm9-;5iB~)eFOpLA8xZl=5L*K0d)y`llPGZQq^;SX=@MGJ!^9`X%T&w?CIza@z5Cn#-Aea%9{|<u)3WHlq(7HMxY1KfmaG=6CFQH!H%JXhL7G_oDQp12PwUt0U%8fW7k;DS24umv$I)}kRg*ka`uX^Iqg!dv1er`o190e=Gz!{l@77k5}FJMpzB-(y)KPjqDbR-gw94t^W_D$rUMRe|SO_X9@--2xVS-$mvKa%H@md@4cOdO{+_5UNMhenRP7r4ya*{Sr{G9(-%TjL#QI?M`<YWAe}+#;h9SPqSXI2%Z+u8Sa=7u9%ca>z$x;i&3iu&O+fQ7V~f#vxEV-UXNK%tD{^f!>S=G==BNmn#X-E*);rkkk$!XVlpIs$3WF19d6j1r0P7a(=)xXP)XQr9Yg-AJAU&odW?xF?y=d`VfNPh+P~z@zlD=(Tim!L#S8N(}8;CPTL_O(?o!*&6<R{t;cPZZG?yE#Y4BafaWpdhNr0D+_tZQ%{zhK(u@tHl)V-GkhZDu8h?Uo%Dyeg9&7D<;Pp4U%gMcr#JkQ1H^l3CQQ$TVg-b>E10J%Raqg|7Z{*@Vpx?fFk-gvzJOR-Ns8J<S)u2a>ZgMvRGz5E9yMrDw2CnTgd<!7ikr^(l9bjVyx<+&LsR9LgCO@hOz9H_9a{ivZq&})uLWGRvuc``~%>6;~Wt@nGdI4q!5dr^*c$&_)-ZK15`C{#=9Bk+te}g0*+&vshO`D4hg-Oh&38oPBPWe9e$|%eOq+LcU5M5oy?o{5nHhW$G#KF|rR#ZRU{FtD*lxFA#S%^2L)98n-wdm654?kToEPRSI#w=aGw&Utt6rnDDgo8l4Un)np#6TEXXP1szM&bK*MC$>siVgwtMHyH4r;q|BLu%;1Vc)$|oDW}38S=7%Zd2p28=lhFTfe!!{|(JrgY{=0`u~anmP#4yl+RzN*I-^u{hEe3HkuLEh)6gK9BE_$R|8t2Ha5<IJP_NB9S3TBJ%-1_KWNFQDP%W19>e2|x6RODZMaIu2M)r>3QK9Wc$>LOlos6w5;v!>zHGH%Np=sx{T;_j#kxesU8laarsVZd@ho#;Ae#D2k1tHKlVrO(YN|pb9y&Q3w7QHb#ynIn3jj#9ZG;T6Di82HM@jxGI$(BUX1#L@F6S$$bZ`f>zEFYa=Sg4hY~{<*4uAS#t8Kh#)H7aT7~G7VX*^Y~cIwLd#gf3@%xOG7`exk$+&(Kn`^;5~(C3H(wMD9J(Jz(w;C!&5pvNWD7Mj)HN9W;2Rrd6o{nG{_A24+W<p@iQj<M+@V@n~GyOi_+xn-7?SEx4`@OAzq&ejk-)nn?)90AD#Flr6cIE7d5u|8YEizN6Z2NGoD*+oy(jOi2`2>P9mF`U9doO!-)kA1B~NX0;{&c9{vl+6dL%SNqAibX=ZMi6m}?0zrMjmN;j_|vKrN#2RJWT2S&%+&uitnFzT%3!dXvIT3z)s74VDSmm?cEQ#Nt18+!y4EAe!i0#&?9J&xM8?$~tP)A01hM_`%vMT8@oxkSx;AidlwAEL0(*B9&5sprBFhowS2v*;g_6D2<ei<Hoo5!%R7~xfHXFei1GdTC_5)NIf_ptBk=w@#3>Z=D(9eAr{G3jPs2ag{kID}B0sCPDhf6u52~5|Ax<|9b_tF&x+SA6j)Z3toGrWRD4J&af|KcEH9BWN3g^*23yI-hZJW6B^HvP6r(pV^h^8jwJn8SN<drK4yX6t@e#QNcHbe3&q_I9KZT#R9PewI-gT;YT}x4oL9BtfBb+e%Dd_l0|^0L?c;NuHZb;;JEboWtf&zArG2qBP}^YS?~XfPKZdEa~Iz#wum(+cJ8(U76a~m3l!(FM-&)p7~+Gs9h6*3zDqd!|QCQ)BQRbaQ1dcbQ<?70;cRp&o#NCM%!bO&6T%aUjBm0X3c;oQbI<MU_H%OhSctURp^-)9qTof!T*4b^>MP2)!O}fw~o%sUBT3f3Xo;tW<5Ck2n-RGAP}(lFNh-ZdQg`dh{8Q&?``39?=T2HsIULMVKpk*t)yGcem!D>qD84!=MJ~|%mQHE#PxHUfIu&zO`meA)hyqzb3d&re=;-6zz%jW#$TE}QTN#0=l2-_^a6D*U*qj;-2C%)P=<>#YO`b=NDldU$l|#{Ve7z}ko=d|zD!1~#@c$~NLBPK_TgKXHA46l8nz^uO6^!A2BCfSu|~zWVufU{j*SwjYP4I``x2Y^a0P3>{pZ81!Bv3C+cYq7gL}?VaJHaRorfiL$%sfDm`Wf%O6uN+hA=<!8V>L6qpK~QmFt|~r^0}a7d?igeVDw!a+DcSdU<T#vrdh&#G2hY7F}{{i*Z7$vC&n=B)KFuu>L<Ridt(aj2C?uejE9#1zi>VIs_^qVsGC3>+iaVyk)@!3_9feW61|zGxY}<<}?-X7-V9G8MbtqOpYSK5*HddTs*V@ajvjs!Cii|K$R>AfC_=gb;U1e`ftk8|EObuTHaSxmg-)<ieFgdCPEF8i6AbB4*VE}jj+<TMiXIdv+8E~c2wx*i{as&Np#dJ@6zS2ebLWWNLu9|6Pdu}%NnAtS)`)@ten4imf^}#Xc#cLgo5>)rWN46pF=JT8=(h(Ak>G%@nIt8uX1t3E7;g|T>`kFm6rM3q1H4+DK&qp2pn~#Ap|u#OeW$|G#lFvmv>(h2tR7Xzv3`J=>mrmS(f?PB-V#agMJ8zCkYf1hvM%WiPu#-8We&u4W~rmdH3iB{}`5VV>cPhRRbCV!7W1oO@`C~+-c_*@vr~~7R{t20;i&|C+fB(#k6X`{{;sE{&37b8YLW`W<Bt0u`-2QN-2{}Nmk0V_u7yWlK#W%LkOP&-vY}54Iog@r8~Ei>{RRrsb=RWW*H;w2PFlm_wv6Tu=mH?-Gi}F5JpGA{c!rDbB=QUKmrKlJ&#iIqo8bXKv@WDEq@uieJYK@+xy4Z`rxIVj$W5VV;hr>)M*(V?bcPxh`bi13<~)EE!}He_zeB>-VMpf2HHre8T4_EpYOuBkXm+!5xzTBw%^^UI-Ey`)0CrY9OxCsAz2F&s&6?Ae@iJ245k<n$Gdx^FsZkKXgj(?=WQ`Cb|Xz-+M8u3Sz@b3s;b@Y?EV`1lfGFBzRkoP#*^jbrxNsj&rmIr<mc`0@xMFxni<PU9mA!2=o~tKXmF4Ynag!f&0}}e$L^<~3S8>#zdvS<E=r0c$41!S!S7u{_woP1=-T=+1>JX_#!~XRcF~~*CW4!a;9_uqfWe``1eFMf2auo9WKK81Zwi=-$k?XxKiB|?;LVInT_LI~ZH02~%&YGDeZ%euK2k3-KMF$V68@77^8Hs_a4J;!rAbC8TZPwHeDEc|ONY*`4<U@rLCa&6UN-aI49Nc-nLoNqe<wL|?2qjDqDStg8a8|j8NTIbUsmYc_1%8<*W-j>U|E)BJ*opW<KHpP&@6-&X~96i;F3lm4Vkb!C$Vvf4TBJYG&TEZ6{aZ)Hpx%Q`0>GJ$S&pcocNn89FI4D=@v;+%6>^R7X;fq)$k+qhh#4K9ASKScFh*Lhl<-dceM~o=Q6rJz}OD9n+*a(8^nSH1f<X2?d(B@@wI%&*T!=34pIQfhi&ZRN%N7uJm-Y(k$tFT<Gs!9$8;W%$I;8GW`$`fHK)}O+1)Af?CqUvl>J&Z$Bxgn`={7(_d9p!9v}dKK=)iFqnMq#w@9}C^X&(OUhH*Yf!Iqg(Pbi;Oy&K&WFpmyheGiV^He$&iFuZFT(h0n3N4v77ZsMZ6;>t#RVWq7gwCrnp{RIxDj0L0_*!RIg)UW5ZK`PMD~RTX^hug3jS7vmXh<~nVk-|yyO?vziWsru*o)8VMxq)_V>2_O!JBD%JZj0lu8H2T3p1e^g=_8<5y3Q)h=q=AhLebhh|A;RYb!e`yFGbJ+GS%cX1Y9{y)xEhZB{Lb#U`7KB*P>u!+BYIWilI4jqPOE!kj%(Bvdj>k?5tlRwME0>7n`X?uR?3&sIo4pK9lV#B%%jKuw4R5b`ykcET(>)uhUp$be1qunu&I1@mCMZagcr=Njb4Kr(R13%KFgFM44So>V<S4+!Q$qtQeGP>mkXg+ML=On6W;nlw}Ut1(KgF&CdpFPiYNXWpJuNs>k)j40bfA*7t#I>!)mCV|9~btHjgVlF6CH0OlGN9D$QkOm8BfJjhTI-Sb0Gd32zCavo}Hh9uaB>BYjHOaT#MB1!5IXt0Fth4^9*~y`x-X@TGNnB4#7(fpYA;6&k3pRp|1&ilaB~J#sfI`s-6SNL@I*(2Vnhy-xU@F|ME~Zwkl8B&-3k-}^RegI|jj~Fq=ENrfnpuo((7YBgG)P1=7{CLA#a1hTxp}<tz+u5NJWv($dwW300Z<B4SvC=cy2m-Zqf+viHWVa)K_bdLxb>`{?G~cDoaK+jT#2de>#p1T24SEPe9uL0%6aSSeXrxY>*yk~khr*LkL*!;WE^B}7gSmBT=0&Eqcc6uq0NG~b;8XlfH?=?IIWU!pz~k+mQtyH7Zu~}E&m_Bx0GD@kK%pqD<MY*o$GfGM(FNkx0KH*f0S&e*io^eOQ&9R4?4(^{pFJoKICSTDb#!J3*R}reteHFpQXD8H{bnSQxHTV2++L@9X@v_9p(KHcm23M=i5(4jaQ@@FZwfN=g8ghIjWsw^bRtjA5jd2dMXq%e<f1J!Qnu!RJ1auglbF_Ng9R2k3x5qBU86c-#bYZO`e))#F{;*Cy6lF?9(A*-;<SXCG{(^Y&N><sHJ*>FM%zaJbGJ24`ynWTjHF81p`uysx=H|!iiQ7_H<1y$u%vQtzuUcm9Me2sATP{x=&fi)hXpilsJcQ!p|aUqChXv|Hn_AL{0H~R%O_eD3eXT*8LW`#7Qf?xsTk8r0RIIf1{XVPqj4Z^GKrCFT3UVdZm+aPt7U`A!Gk$7X_TyQU6LcLkUwC`<EPIrkGQ=+@Z_1$}mO5-aLUWHX*~V%mfSteG7Y8Z_A#fm2jE6RPI*Zrsb2>Z#~K^;k3}lv&>PN5ScbKT$&o!P9)dZyde8IUCeJQ+~uaoUT<C+8ne1wW(5fn*ex`zM2&KZG7t;`LNm5^PS(A=Zfd?(13mM^mcWVU@~zQCY&{$b#!iEOss(+RIZh^1J(pp}<Zvh^ha+n5FSawo_n94tVi(4;08%PU0dWvLI5`%I2~oDLQ>lchR!N1)=3=uORc2q0hi%v=ZeLALy<ncbrq1+Sw&TCBX(WwmCWREi;bdlLSXM1OnWCnJ0V*mUp37&ha%5+c_}HY7n>O#hImt)7L8g_29di?j#WoEyRSgq~I1R%vm2d8tWYTxck|LJLny8A-P`dx>Wei8fRuIpRWm&VTDofd4^pGmbocd}I<$Y&0Kc8zhoGejx&NO1PiY_o0JEv)SMC@V~+PoImPLXFPED+PO(X_hGR&_OU(F&!q(kF*#kEb^icUq-Wfq<r^k<106J<~HMcXoC>&<788b&~#oQCw_dmIQ-#D2%D6Qkis421|qp5Fj{^Xl3D@Wo@j+zk?VSBp5nPdji8QSCaz>B0%6>2MfVxKOK^Z_l9{YHmp+-Sr$uPIYrUrx;z!V1kk-R{KI1qGr&>7xGWqz{$s!ou)*O1s<JpZ7a^1m3mgM3Fafr7aEBYn(5N_kJ1RCn$v{201>jN?#ULYthk>lkhFKuICogd90QniPV*o!$m(0K%0Vo%|4huA(0vHZ-0KyV@yzS3GbPo+cmU2kD1|AsL_&ovnAkY#&pP1ifIt)|INv0#|W*L$6;>54{K@ZB*E@d(MZA#Y$r&$lnx^yEE1=4PkbBXMZD6{j%U?hdp*pEmxiitF*_GEjEV*17?SVW_J5fix@MY}C!y|L?Iul8`gZ}WL|Y7o%2&4lX0J~&K2*Vt37+ocdl$J8Jo_`*m`R{&>XF2V?@2Z49l{_YFi13nOl00kN}Kb1<QRj%b&Ty~dZ!!sRdoL2Xxtv=NyniZnWWab5;Kuxkxn(FLc)B%u)bq>OAu@XFd)N_8{&`RE&3%6k-pw7pC$nTiSyRnI{S+(kV$Z=%&15*BUKyFc5=zK;E8X)uKWC92jzBy7C^;0fitNT;HAWcMI3nU&ezyk+(;GqkFM9y(I-<-#0b7maAbF1>ZO7dq~JZ9b@mZ;xz3*Q~Hzp46e96=Kj6=#r}{6~X6@3K);gR%Yj-~D^<$)kL=TSrb3@%nvI*&nM`fiLNN=6p!j#vJ!8-1x4aYdRhDxVwUvXyXeGd+u&WfRJHmM#~y0M-uNbHxz{w6`-DPK3C8vGNJ{%W0lYHixf(Ngc#ALO#Go#cAET}>kYR5&|=D>CKhZKq+V;N9N9&3;?;{Tmy0#sGtFZy5*mtrt=WX8NG4Ev*-efuV@dSRiqyjaZKYCqpA)9caaK5%%x9yiztG1sIhJEiYkP9JTquwSi!d39O|*(I&jrfh{Kdtj^WtjQxv7af4fAjt9uJ2>%J!Na3e$9#TqsB$3Q}iAukhGq=@U3nkHjRMjHwGrlK12vP0J!mlIkW+2m=Gcm>Q*BsFXLFwh~YT<3Io)9*~Ix0(m$bO+p-v^L@nON0d#C#fikESZs;|DVR}&5oin)fWQC{Gys2HvGlm!a+i7*>C#XXC@y6a0t%!bf1=va089#EO}S!M=JoatBXHOz?j;4_^VJ&23W{@bGZxo~@x0%d112Jhf~^j3ZUn~G&PJ!m3?s=%_O=gJ<GSi7nMt$gkdE7KDRhpli3g_JKFuqXoF2cw!7bhrD_!EgluUEIV5l#Mb>uUnj+jwuUUos9XE2Ap^z_^c;Tk=Vs<BybZIs8YwD2RYil|$6;?WMCf`a5neTb^G-p7ex=QJILp->e27%o-r72u8D+IQtA6D+z}N;~(KQdJ!55VNzYu5!{@^sRl~yR)xafW~)MXMy=7pep;ihbLcq9y52Yf#l#S^nKRz0<~<o3(GB|@3-%cnl+CydeYZ{_2YgU?@REleI-5X#u+pZGC7qchfJFB${|T@C-YDjtuBlY$W`0@9ZnI}D|D`A6C8yY-{9nnkFog7U&^gyv<<Hz^dA&q-c^V%+*J|APU{SWw)KPr>WZ*XZ*8ArPnd#}q5%Q#%oq*%{1pmXSZZ-6(+YQ}ltAaq+JU<Q92R*TX?#E@GqR(swjcVW#DSPIk5?A?d7+SHoNnNsWv+#BIkzwap!yM~@CZ|NiC1s?GGix->npSe>j9@~2f*m`uz!Wuxom50r!^-W^i&KmoY?Zv$>b>)>8-t1b54n!*J49?LkMsh@w?HGsR?FBjZYwX)d)I^v(2}1#5dy<E0Wd1#4=@N4`5WDknM`iBEk<|opo*KGajO-@V=1qwLQ*hosopv3a)o~rG{=6Y=zq24V8gDU6RL=tVV=S`DOlz)fj5K>Z%I>LAM_(r;@tVQOU+(6}`dcM!0Y?5&>iE?FN|hk0IAr7M`eLWZX2LYlJt*<qh#P2$49Qn7D;B#&1~Sx-$Jr=NuHCHilzDdwT0DDL$0aq<3}5S-zZ}3*7Np8>}?x+NL(~)}+35pD!5jj<I=?&ayZbC^n&@1#MJ>pft<Caba>}M_6|xXIAfQ2KKuAHHw09qZb6?!LYQ`6XlM5yu^{D>ayEP%1hZLY%pm@62?MhP(LXWh(J?SepLhu+F*kphHZdVhu$Iq5y4S`qPUwFFMBRl-18MQ|6~}rv!!;TM41VFbXme=OwF|e=rjv(jc}=2T#C-5d4fg)wwAfZzyfRzIa?^~VJ!MR#*g^ab7FL}J^})_o<cTXXDDkh@<RxT#uk1mp{0Z9)AFvnSCp^`f+bj}1ycOHXpKNYI7nxQTV+I1*qS%X;F<^?YcSF9yWj_L6_aX!CBD?F{$}?}07a?@CCkch5$i55fSqrFUVWlqCxcwlblAzSHiCkBV*OVQrr@W>D$Esu;J3D7<ST+I=;>2cngR4L#x1d%W>Z{Rr$zw4NzL!MtckZLC$Zz=o#p|i0qx4W8<?!)`Hk1cN%~!Y3K}-C15Y;L>b1z5bbW8l3jwR@PJ2(9wjlh+@P0?lq*B08wWne@2Qc!-T&AcLR8&SMG~wnbLcLK8CdVQWh`*RuqiQ%ZLU1S~e=H+i0QpSE?X2kGKZ_m4C<qe3A5(}tO|9N_SPu#E!Qx3f3fk6o2}3wqIQ1gYu_3CH(YRg#mdHiSOozyzNb8T@f(+P@NDNDcLrcCcnV=}oG+Pz_L)#(UKaE4}iR}iuO0*GgVdQwh7V&hyZnNp=?Xa}Z+bE?2WtUZBcY3%!|Er{Jqz{_}DyuH=%=&6xG~EOc0^{3oc8PT<zv8Kwq+Ds9Kqy=thlM0qriF!f;Iwfm)DAGRlcm%BI@K)P5fYw5p=)|zoyb<q+%aZPSXq$`0-ZelZ!o+Yr+ANsw;-RKgE%R}>cj@zMe5Epj%TOJ3p8W1tDbECrF%I%On)<b!{1B|4S5Qk;JA>WUUY~|G7*OQ{(X(OMsa%$2ociewX#grPQzU-fa?7~HKu|HvPgFvK=;>L*0GxSdY<A@Bx#YB+{=_qTJ1aNLLKaZ{SK5hg-&?O_1%9}<3T0CLV|kI<=;S@aaS%<HLV<|+^Fm2q0PSqRBrZr%Jf>gkGK#LS(m)S|LLkdUM(W(()glEVh$1&*C<18{rq9E5mrBT0eosiG%Nw2)xg;gT5#t!WZaW%D#f1x*W#KB6#R!~L+Ct3OYQ6iY7z~dfRHIW%Swg(q0cc))hV8nib&xuoN>1k)^|z_My6LUIWBm{jz06o=YhVUwy~o*;H=V0unxW4W{j(jr%5%X6)=YFc{&8vsmh}NKU|Df6FH~g>!T@GTXy7cPA+f_+W%|g;5nkw-K;ry9^!2O(_X^VRS8cbp>IMKX2ea>pY<X>Ld-}ohw*2+4$*aGULR?cLq=h4s%P)oq+xXE^zoTCE7y@@OT1kC+bg0=&-miySD8@4`bVzgfjB@@5S?m^CT1!W<$5?#iR`o-tIji;JxY~ZgK7=R^4j;|7ZNAj21BA{Pj9#5E(LQXR?A&>ga7r+?(lzrUq8s;6@8a39}F68M#(XuuXO^Dg$_G`Z)Cn!rQR*Ew9w52;E@zKW_2Bn?mpVYnNFIK+6BkXZ_tg%CfV9ItWd>#H=-ojrtZ1x#?XTsb~07R_vaVe=FR)g7~E_l!etmrLJR^aCm<L6elHhQJ0B}>58p{O0!N#GKSG@I@Q2Q6B+t?Mkx9_24wxV{S_`)}i6D)^!$}ong)L-+S>L}9+7!;1fdZG@x<>HHX!S}m2m_G(y%TXl`PtX0{@k5C9jN@qMWj|N0h#I*dn{LKmq`7kT$zKw&z2R<V%5qAXkVr`-XoqB@X3#dR)~28U4K?-zqaMmjnl`&N($Ig`z~(+FKDF?t+DyIg|Bhhub?0?xif6UpZV0$1wYhgM(<-YPhugH7@_JkO@B4Z53X(Nex}R9%Iws1mb}dal4CD4+-}L;6%=-XW8|JJy>xO*^vQInZgeMk*YdX2b9rjFTw5a>OEg`k!>n87uUy%_x|kNI4S^THt0kS>t|>NbU%<>WTM~I$^4~8y6=>7-DW+?rVTAz@u!qd3@f?JQ+F72P<+gGMCEW+JTY}|uUaMFxj-J9FD@?{M!jQp4j3)}FF0NIaZ2V~Z2VuM}Ed4Or@1*f+vA_1oSH6v;5m!<DK>r~|tp{B5i@2R*#N%r!eZ^!V@yHCC8VF~7h*h|%nV=W<xhBDjhno}&wQOD-e`=U<9PryJ<9LPz9T~^zpv()hG)kh9qjpM`##^pj4abBX_<^Pqcvg>7A+xZ(31BQdX%PvVLZ8*ioRlx<?bWpGaBw}GhoW82fP|j8$%n|Zc+|vZQt~jFN_#$x6mdIesb=1SfK1GqK`*d#<;Ye_kqaZXae!@SU0_gK7Sw3rnqeavSTz53k&cZO^MR*?N^R;@gMP>C3x&2`A*wM^5o~Qs5l5%m^5YrOrMtZ>=)0WZhZgER_gYAns0WXiLvSKmcnirTWvqV7Vp5*kl86oe7Mb*uj=0_&Ek81T)*7GHKB^KGGOT$=8Rhy>vktc{c7<#bw!PDBfZ+t^k|wR+9-?ReEYHIW0^Ssycs8do);`{Py%OcDS8`+BIt2jHe{7hs|8n5#Fa_ic3FsL^_o)IjU4nEKm-nT~BR;}Hq|BPBKv1v}Jo!P>HU*s~3!7JVn8o4HP-1nrK`xdw0-LE&;E`VhZ!;Xvml@H!F00!E45Ti>TEQv*eXTdvKS~Ax<DIM{q@Zm^LFX?T&pXi5o9?B#3riL?%=Hj#cWA)|(!~<gpyK1C_hT?M6C{P$I^d0mbc*(2Z9mWl0j!9{26<=Ze<mO^=}r*r<v7lFsnABiEGfqm0zE6Ql@ztgw+o4!aOUaG3(t<a-6+BnfKpmPS;h0&ah9PTfmZ6OdH#aqRt*E2$W?fIDF5sm172`43z>^Z7HeT-izzW0WQ)!P7JHQV1EjcG?=#V%KeRMW?Bb(?|AztxPQrYX*UjV3#7gy4Jn}nE@2aw2mCo7;Ck6~X)&A*lWg&#5TY8JzMcK|(269s3*mZcYtAF-=yq5dA7u|!*Tqn^oqKeyvi02^x`|BH~)*z;S73MBRcxn$|*kh<#eo0N|iP+M%`4>Q)hDf$eq9?I^X<W>CohVP;OI~YjYw`=n(+(k~n*B}!gpf_RUQuYw8c+)S)9<UNROj9ipc{wMe)js}hrjB0W?0nNI0)qjLzUq#pnd-^a8AmDV_W^u17Y<u#`A{wYLo>8s2+dLFoRV03Hspzp=db{DMUDje$wH*eX!5n3Y)puD`8}Nrz)T{HY9|boOYiE%O?6My}o&xSK2a=HW?K_pV^oG8w03f9Qx{}AnLpAibcO4Q}<{jpfeDSe<+TnnZ6f^4Dh%Lt0B>F`9-L`kF55cZ=R#7wE0P)epa~Vt;$QXPL4GVdC-m3xoEfZC5&I)^*DyUPgK)FqrwOv=E8R-d;>G#44z4rK+#ip@WP#HGQ>6u19n%3FfxS5gS0PGEUd1S`r<T)%#qVD@~#qRcXADHm&IEfoZ{HhXsTV53tkw%>we1|Er-*T?tK{twuYQ4klfa7{E_>ri`$4&5m3VbK7Ur1iN&XtOUF!QmWE0*A1pJ~4~haeeT3h?D~##UGw6uy+nIVEwWx~{ku6!N?f3$?8Zzn%sqj8p9$`KQ4QDVOvf`02sgq-lI!Cq=Io@63_~mOcw+#)pR>jRgF1!xL+l2acT4ykzTf)2CysO_Ku+9<Y;(GOrN}?q8)%c4#&$3Vg7bq+1%gDp>*#}>NXobwuQ{dY$S{D}Vz%CpMp-!59rcwc#M@!t6HTVr*JIA54pS2XZ-e8R=C}43lXZ*Bt6@Likx)5!uM?-`>TWk?S<tpK+eL9{_uz_$5R)~AizMuuzi8~o&5gO;JZm$kx@UgV(?qP#%NDUgH9&$-XJ2{8n)R!a81Q}X8xOA@II6=eaTZiK(Sz*1qcJJNu9>f=%SSpgjcQ0T0z{jpe^?yv#O-m6_wi_1+brtTiUG3~fQwNc~D30A2-6uU1zYa__CI#77(~UPL7Y2OLJP^`Ad6XxZe2R*ik1d+2kQ;mHo11JPIi?46WyKGIWBn^fzd3d2Gk{NoHEy6wRx*D(>t3?YOeX@TFLGe*t^mr5r&*7gO3lS^pIQC`8bv}V7g1R5jK5?Y#Lw_2M&n3jY0Bsy6Tet}G0RuhzSs=jD`e0lA@W?>s_X0*n%6AuR0>AM2qk6h=1Oe@ovtzIG5i^k9hsgSov{m+z1?8neL{~=p^1MsBu#?Ncg4^S-!7ex43n~XFz!o1PC`dDfo8Yt04ar)579al(G+Y>7h(q48=RjUf08q2I+TT)kOuuV`S}+n1m{5&_OYntWCk<5d5qc*2tDX~cE<MFe@v#>tH%YKlS#AA5Q+*shx)`YIcnP!GZ}e;=EAex@K!m7lPZ#+wm~i(GRx5GwXB|j|28tKncueH+m$CU5O_(ihg#M(TbCLF2uZ<n$8Ge9DvaLW11E(*OnSrX?%ff2^?(Mjms2IkB3r%#*Hf6#6uq9tKZ9iNj;2O@X}G|*PMmWa7EgZ;*WRY!Zt2$oQp#fTEq8`JW>nDCyl7G2T-{cw@Wf(fxD0;ZD7QpHG5n!0wo8XH{I1^XTDIo@KtI(JkMhV58I=V*e3T;y?$(@P&tO+n*dDKNf~2u0e8hl7a<7dTo8Mo;iu|ZgzD)GCC}`6tW=Lq-Y#Sg-8u$plW0PX4omLeNqp_8>z_I0krGFN=It=%|25e~zYb_K-l<TCjwy^`B<k#(F3yYRyX}`Y#G-bCpqLb86JLe}w4Ne*sg)WqgA>m@fu9ca@==!>w;Ro9R)hjvSr-YNk)){xOAP6rbAVC6Y@Lx2H()UQ?yz9`{NRr(=*uKdfnh(vig<dc}y4plkuoCT8V9s32%?xw|@PPG7a=)wv&8}&{c7II^965>^SD<|F(KP8t0*x_(FPh`(h1lD|f0sBX?-VFrWYHDKl4WL7R5)r4WZy*SVNf$+&@<-;Ki~4#bm|dCI%G$|ARhX1d1+)UB9L-LWWo(xYz#%NWyO8i2`b8$To|R0JbcaNDEUs+u;Pcr$#nNOlc6PU85W!ov*WEe_h~xl)hB}`%g$*LEi{`f>S8P4@^CDX{i|@OYqb&!QzxBN@41+--H?1=ZO-3sNte(#e0gQ+FicImdjaqz>0T!AE;;;2d#MO132{)4?otQwfHc&>H(rZ0_EZz)N%KwO$K3vRCbYr!*Ty(l5b(szU0?$z@U!F8$d_xTplKf9L>tCIp{3^AM)`-R`wFy3gj6Kb`0eJ2MJ-N($f9GVyb*CdOTw>mk0EGF80~XYrRE6IxOcELC;Vp9=xZ;3<@2q+)Z3~B6@|@j8wky`3`^JneR|5W7R^IJVmN6@QiUx1n~SgtHaRbH|8WNTcxU9u662EyHruopxkJi^=dce)+2m$yy@+^4XjM_2Y~Q{KubfNLQB`E=<xg>>YFuh0)@-4(WPWQ9Pv+v%^4tEc_3$`>@frEiy`GNvtRDozc!`|I=a^ZCEgxh@s;oNLU&Q~R|L2st31*YP3}~?~Q#P+*QJ;|YWB_l=HJk(PVO;x@U~GzAfp*`D^5eO3&aEMB#X6=O*Y!7)TP=|sC`#mlBWdiyF_Enaz-}!F)PKBM0!~6<9h7u>Uj@r4*hx0Wp8N(vD^g^U1ZU?EIF8c$=s>L>5%#kj?aKR0CEE8isklj=0NoSs6yz|gvFC0a(QZ@FBn?t_DWli+MyBs>XUh-51nn{$`)lBv3X30cQ{-k}*&wP2khZ~6JRW=?8}o6dMp``S3sLmKus&Z#isSynW*e*@+H67e@W=XRwoS@=A`C-?D+(LvcX)Vgvn_DvL->}CY2*E<Q*2lr#%^Uv>5hB-!l!B@8IfY*ygfF{1N+vc#BHUa5sf^%t!eK?^&ES-B7|Gik261*hE&c0bTe0@ls!q_s~$84%{Ahug!($b8%>IVW#_W9IR}5J8!%Mj(&=)c-~rQ+480G6KCu7H$ZM!P7<MD}DHW~NRGTwAxaMi!eDo|jDd8_z<~SZu{^k4QXz!xs3B}U0v)vGtknBo!!9__N*+TaBB_(mFg_!P$g$cpY6AL4;Y(2{i6MM&>@*9fH<A6UT;l2F?)m@~ZEm;Rj0^N5d^n3P|3#X)<pb#1(KZ5AG7QbGCm-)6^e%0-kSI_hXlqViBaHdJ`b+{Hro5~YVC#6(P>!>y0GPp^i=#rb2YV1;d2W!;TCygBMxuw`Js_)4PY^kJv<T)>`9_DbUCJhvh?2aOzA7%^b=6PeQAcS$USU+<&Dr*fQnZ{&Cm7$73Qc!*^6Pr#RwZGPRTf(&x4;aeS1Zbeq39LR_u#=Fr31p`?-@A`(;xLFQZlzd5nuhK0F1QfW@(6eM?`-ulF-uY4dY#Rw%JU}9XNt3GHrIyK=3KJ<Q+qxOA^=Z*ts=Mqc5RUlO{_sONGNKyh1r-Xx*<z@(yPy1)A{z%=0iMK%(S>Pn_Dpxw2aL2g0NJ~)U?P3aKFsdT7!I<iHuufx+`A23B{^%;bsv3cUwpftb42BuFOo0pU{-`l%Gij4v9XBL+g}dK?L!4Qn<`VR(1SnWHV~HpfDTuet~CAEWbw^Mo<ODcdOzl+Cl5NZ>?Pfb}{i1Q4Yiz-ijB~2vyt+qsXm$WpB#Dlfyn<B1q_UMFlcK4IPO?<i$$nqSdXh3`(Nyk4o=Q8E6_iun=^DJq}eJ|7#}%eRhf&eTU1TKO9uHqm`i^QV}+dcxRg8z3Es89Hr<OGd%${$cx|dwM8Al<mEI0+IDG$g2U<xuI^$2-6NFK{c>me+JO|5kC?d?ZrP(nCYy)?tTsgw;!v{DQRK<eX^_8lx{kU{&X}`$f=Olg;&`H_E{`6LaVE4^1B5?eH=Jvx;9MVYK+FBUNdv5ada5Lf$o@us7;qxOkQh`{1P6u<t-IS*irZk;s9cCN&{&#O*-}vRYQ;`J^C}u|^()R4+Rn<S3T=5BHz*+T{ZeCmfrhS`IILSq>X~?|v#v+8UVVP<VMAt~v9$8ETc3(oET<^`bltrOV5t<jQCzp`D0KaBmLd{9*}A!O&Ci{vfvp;%0PaLY*#FTE5D4iUXo{HWn;blj>&Gs`DS!Axm1?a<{ls1lx|)~<S+rF}0oCl*wsCi>FscBHDNP4?r+gkPD5G0wQ|FxK7}Q}llG^AF+9r=W<HdMQGJG+FVHcCL+>o7aH&*cTV_Q!~7T7zd)a5urCWW^^q`+({s5LIq4pFCDD2;tIO6qP`XbRlOonxY~G1!V;NDq)J*gVE!!%=)tZC)}HF;v?X<1vYjvl?vw0SZFVd!mZ|h{({wyO$BtNwoFV+s`(n$yIlkpmUN>q+MM;?(p~+o%-1gibdw1ESwY0+H38Yw~ZsxPQ@W}^z{bmZkI^<^?8JHiBipvLZN5ST-<#T^X@BM89DL=f-1O!KY@5;_TSyz7qLNkdWD<d#_O9#yXm`I(T?MjuDXwa(g_R|44x}`6E2zi^#)Y<U?=6wpbI|MAu^EA#+sTou5?h%g9xjv9c$3heZL^DMswOnP}B-E9g0ich|hOf^D=VGqN%O2$=@f5W$(qY5`HVLLx{$Qwmo*JNk~vrVw;`eFPChX7zzxI*eRz9U30UQ-Y|>EN`??~Z7ep2E(^#u_an?2UL>^<2nRZnKTxGDikzb_Wo=8Y<IJ2j%)AJIUQzuU#8VAiS0@!_z94`;80(=UNWs3Gu4v?XeS;43JZ&D-W7CWd`%o~|;S8n{$`K(O^u09L!XxaqwxZ`#FAB_8;owL!p>^Kdv=D=yQC%6n&ZwHSP~eQJfjDAaIpRixdb0`{P9XKRp%5@ewXOh4qY4P`(Wtf-dlAfDRG|f>Q~Yt;GpcQmMwN~Pr0-9R_V*U%WA04x?|VqqBP6EdzMgb@1*x)~I;yk~NR?npQSDJ7lf0>M^dw}2?nsNqHFA(uMd@!0py+$1P1TYjZsdQc`zrikS)kh0u*7)mfOIbL)}3mW$gXLm{vhE>AknmqIwirk!y_G%wwU4eGzAqPQG|zz%I$4ckph&(7Pd-38Y*36`ZC<8;E2*roiDR)(+G?S9E8ne+DYtW`$Q9kPIgL%W|9ag$_0IafN-xh+@u}f!Or)$@9SV%$RglI)LSXJL2u+rS8>Heiu#twkkLq*tSbyqg8rkQGk&WgP1nGw1-i5(xCYR&Y=j<S+h2wOfE~L=&P4}w!x32O#Cxvm%9-bW@sEdRymh-JJ%g<lp1?eKWhY>F@jFf+Y}n>5JE$xj0}5d7Lo7SrK%SSSa3MMpXrop&85t;%+w%fR+VlGfB*hKVi6Bz^f=VZ~{=9yLTdelk{FYOk=<TR`5?AC(iCCYRI=QFBm)KGk<okybjo68ru4KFt&3$jKAo*``bJA+)v;`9G<Mau}VOb2&I++>pkE3yebi=>W#aYmla(a+0Bq_(Gs;a_ORd%lTJ#q8;+>@+Uj+X=d3(Wi-9(|{QfhTMK1njgjPA@>KS0_0wOfrQ&<Ar&;h?cw!{NO0YYI`~Q9MXX#Hc2wE41x_TOtAr$g%Sp;!3?B^oS?gU5NI+~HLp0mtn|?i4eT)~Ki^MBxq!Hnr*fbwRPv7qcV)?F6iZS&W}Ho`G2E{lkN+j+YO_pdEJc3UlB(rn<3bwhC<1!QdBgfF?VOHDMg)8AY$0NObDKy*5ZgXwk?mlTiUnn{Ggm%JJ^-ZVkd{O=2T2!z@dr|n19)RJuDt!4H_<(y%lkhKa-LtvCQ`7>Rk(1x$DaVxdd55a&w$cjS+yC6>ATJ-QPXs3!w9uVe}sKW!i2f}NsSSy62<@B|K8Wq28y*`B!gj=>yN$~yc^Se_TL}|C=i~wAh$MwuKIZ>OLlo{82Gp3Qk9B0X5~wAnsk7jB-tsxfBb|bFUxf50_Rc`j-|t<-CA2`C_1$>wFrG#$WMSrit7}Q&Qb0lfQ>!4KNj5%B9v$Uw80t!TUi0~fm+)^zz%D2S3#EeNwv_sW41^|Pb|#47D->BB%yg(;uC8gMDZ?fO6fLlxF)vrB7L1OLW;&z9C;%{>{t9Bk#4DVKmTJYq6jgVkTzpEA2J7G90-JAh}uN}YFcbW74aVVb`J;wXkKa=Ui>HF*y|K!^TE^W$DO$PMGsoRx6`8|-HTr8enRG0fP$(Qw(B!?!el(sh8Xc*yC4AxyXkRB&HoXswF!InSCZY;TnKhTD%KFT22`W9oScJM9cRmh5xLhExp7SsIOuWIR?(nr2wgJsaLA%g-Ek*7&{1Kz+?f=vTwSJ@pOKW*FB!Ev(#J`Zz*mWoxQ$_oly~hT&IGtKAdu@r696bZfhg}ggRcCz+_up6>MwyF4LT|kW?Y5g>e^{AI_NfxK34%Ep_K3lOFFub`=5=)?=*tZbpDW50~#buPpG4BmC-iK89@%65jSa!7Y6kyFwKer@l*&3F49hVFAz}F4raoch`Vg-i|ZXcCkmxVO}*PQXB1uHP8=+4E}Jg79Omjrzn^7h<~tISNLHgAT3Z(e?yh((mnx8JHQF3A`lvy0Ssus_3OB+M*N=>aau*yuT`|g>9a~CWzyHfD)(1C?=7ceQkn{?}o@n#~!G`%=g%zA#WTWWjZzSI<2-VdW9eggx-kZQ0DBlnM0jZ#IA*nv=z)@swuH<J4WIgCBbpeexxR8LcN|2{Pd@CUX%%o8cyv8<6bS87wh^ZjZCeEgUHywzy7$%Z#P<<N()31x;bAv%A&u5QbT^fGa&<Ho^z};_hPXzN?NqQmSTWlnd=EMY~3`)lm#J;18zL2o>#b-PeJQRt>pqF<u9PJX!vp2hNGo~|fOKv`G(etb)J0JjtP{@%;6uFDaQ7k9((GKM!n)fu18We@M)ZUHy&3`XN(qYBOxHhL4wPsQ+fwz<t)7lu_hdTEh=5u`S8eAZfsm)%q1O+WwjHSHHHe%{;`0nO|V71S~(~Lrk1T8?|W1(O|gR(p?e$TU`c^vy7)<vrb3*u514v42$r1K9(*X}Y$F5+4;1x61dbiz9Zu_O)itig+lvc+#`LcP`_p{t->G+3R0^{J{YHOZkwO0349<JSe?WI}O<3$*L11hCT*1EUHBtB^Zj_Qn;+q59nw?%x`_iNS7;rdhK_vSqF+aKW#{_{jj+43rsXGwD$qRKbyghA@H_JECI_17aD=r1iX3ZYFild4sf!&Pyq+FQcgU>A%XLDNktjn-R8rY#Ft9T$eFouw?S6kfUw~zoO}fMBi_{f@h?#QUwxQZo9KugQVc;y#_#~OHS-W7kFU+Jj;~TtX3VoZ^R-BTR7enF&J?rRNylpgJ!bCE=l7ZxeNG4o@Ld73+zaU-583ie{EFN>Y2V0iOz<0feWCWCUmclYgB%0+6~;9+moyy$wYLm45<s5v_4$+U@aH@xSb(JK2oTp4+ecOsQTigPRuFEZ1o91w#J?zagcoJImGqY*SKkq=yRp$q0wgtZ%G4<l4xYS?#GbjwNUR&@o1!hEhE{>X8^L5&}v)siuA-+SWvn*j9>1v(6SzMU-F&kiElF%3m=K^n<XF5QR;)2?1vo1=X~1VgVL(tLk$?Yjl#Q5XLTDX@;XfugS+|J^42+bbp=2FOV)6$#zfpP`G6RhiVb(5smpK(h1_4tedQ4Gc>^SsFY08+>{bxGCMyq`&n87jj)I`0iWh5QQdaBB=OlnLoB(P{;OeGA<lN$9q>6Is(?TOGt4?kOWYdMpF5;t4D#|uQE-RgKOF&*bXXh>zFrYvKN=iw2>dcWq_V*_5t~nlAPL`jI>j4pXHXh7*xN8=>BBX)A>chu{mo}MeH(J(9w(KMG{&1Ly6u69~9x55va7}vI+O)3Y;GC6+Q^ong{tGRC`RI{Isw8l1&pNW6_1>z6Zr>oKs^Q8Ddop9l1t-DCd=l$>Tple?kWotL$kD~Jd_xkdXDUk$D?2gB#y=f}HV|5nak7+*0Z{jXpki=b3UJ$2GjUvFUHjU=`RcKpb%&%HcJG<~HRcR&N?={bekEH+`;lEUC=az)q$AE)@yDHet$z~l^%U=|CX1#C`Ji33#=ZG>zKD8XcdH}yXBw)7OMR3Sm&DMl7!d1*KeuXoAr^^&vdGMX&qcSsk$?1>FryRVVT~cwspZ>c&5dncfYw!FtZ*Cwf@R~dp@F9$AJkQ>2^69kZ~Pr22f(@LdZ~rBBhsE+8V`eo>s<~Hp(@~MkOG~F6P-q8G}Nn(mbGL@Q5I)k9>q|ly2dY;H_>%?@KPZW!rnA_vpJ2a%k=gOy??l3%DzQw_FB^0F}LMkRv7oejLJ;#MgAChWpmiI(n6?5CE(y^zXs}^QvlbC*M$M}u4XbLyfxMrW@uOtp<j8Sbzih#kTlfS;4ZsyoSw$&rP~j%`k4x0_{!*T15k8M5pt?c=xES7=OpitlzG(4o0<A#+rche)HotqYVe*CbdP>8!=;f@##VgRwpbA-++=z)oM?(eHmaue6tE<dsfaYN@d=Y9mnlMrIQ}{6U*B{ACw2F0*`T!1QxnULN@ZJfQWrI$!_(#ym-6ub05j+vRz`$m(wSn_pdpvKG@W2=H6o|-te&W8&wT~9&e=^`P$7s(u}5$YxWq7V_@@EMrzbg-k*COdq5NoxG__w7FyD62izxuCr++!2Fi-?dX_c_6+;ax`)kkXMXyw&d>GRKhY=Q0Z?!ARjif8qdGDPm!(^&i)v;JKc-zb6+l2f?X&g98vMP5=ooNlOex4l*p*&=Of8h(Y2hV2t-=!!aKhKuOf(@~pdsS>dfBvI2L?8eEV9A31yP=K#vw_SQN2w6bEcxt=}-4Wehhq$F>1k`Z!M+Kb0qZP5oazf67@BTm#r|m&?TmLaq63w_V2lb(_n5!Sf#R~*FK^aw?Zi=F%;XFD*TK4&8>5l7}zUPA@!5Ak1R%FEByG4e?W-yg{A&z&i#7~OXG;Ita!sU(QBmp+K&>HrSXsNN|8-LisUBTdr_&Z*ZsYgljpmS_)N7u&4V_@T%-{UGXGA0(3@vTz-5vhf&1Mb~s_9SA`=$aAZ6NG9kY}%!u)>)>1bOz>A4=JA!#Am!|&Vgt9fTsFf5+WH3{rnH9TC<6{uqsvd8a;hFW;pDy$U3%<j+3-0zB>SdVfZ9`-QLiJ%@uklsZUG_?gR`J(st7BO*AwqaXTJw))Mx(frd2Vjhq1k>TVSjDZSA^!9l2hwa6b&=GaiTb1~V2Vftf3_$I$2%@Zav9t{ixj{iDlO>lNN7OI7*u^)(=qbj{h<L`gX!Xr0xZ{VcRFLtnIr*S;I+#?j~^Zu#tkE4TTb*N?EPZ0zOq#coiIK)_$-&nfQhLQJxNdb{ZKesXZKyaS$u^nkz6O5Q)ESs?-26b9K5^NiKj3g#1Gy-C6|B!vx3}^rf<HPhA>5U_RGgNGa>!n>^6w-G^PR_Sgxf*4L!FC?8?j<aG_d>wJ4$){3`>^^k1AtbPYSr(f;!3o9Lq#_B*ZNoB1jj4RqW0HQ=BYy<qvWS8tvvuln?qoOEU^nC;gb~o*)(>N{l{!%!tY%P)`*7`2YBjeSt}6_+E?(H7SK4hU|DP2g+c&pWnF+4ZNaFS3}uKwOTjT>F^G0c>8ul%dS90gjx_8a&06JL(rqaNdwHf09^mGkzW@6E$elADMppLAMH%is-|?o~3eafC=_`Oub2ayq<kZT2{&aP<^GkGxEO*4s#z<I2aQlzQnGfKFO}M4h7G?eytWtP1i=ukNKinPU;!odc#kj?rFVM@__h4+9E+<~Uv|@VY@1xy|a}Q4o2M0#_4%a9_(#6XMv<gq5u-1VTJsA)&<AcRKV0vr_ZwS~eALsq6ldcCjw}$ki6&b0Q^+?$V0%?B6`U9N%%1O@Pl(2Poz=K~#M(tZg!W9246~7JLE#K0Rt<uR*{pQ@VQK><o4a6-~eed|?OCudxsPq+#>%TLSe7H0;g`Bcs7W4%mVxDE@AKd9@m6kZ4t+&nxjfD6nX)&7$wf3j3=xHme#=db$nc19=sNfcPg6m_7or@3QPK%D`QwAzBJ|CJ&KS;#FG+#sp5G3@!gvm;L4TX621*ubw_B0QKHKzRt4O*VI>|%+tSlQjLjp$Tx%NTwCo>d+wKQr#bG3+iU@u4?R;HJeZw%1h~x!{u5yk>g2i=_4i%u7O|pbn>z=9ETQ7_@bq5P^+%sB!iNF?mfUdjRs>iNwvg4ShXoIzu)LmWLEE?n0I@niE>P*`m?d2znI|k~fPZp?DsWUU4<QA)hXEw3efg{qO9iq^6GF`pjY5x%E|}3u+zc<3~^ql3ctsNG5hCx#s1Ahh7*RugJ)QjvfNq>|389*+bk~nrMpbf`|F1KAe8uqM!Eq!-7~+b{J_#;Cr33O{myJk2FisFk*^^sCgQ@-l<yZ6m}kU+KEXZpmU*;3TMq4)A{FLl61&t$x6(lp`f^cxCfecL`R+X5lj)-4+6Js=WgklUoK1r4~{{VYdZ#eRpf}CNHohWtv9c33IvBf)MBOyO|ZfS^8AHzd{$vb+am}21~~`8HbDL5scDbqd5-MLtIo8t4ycigbDl|(`=ywkF5S9NlyY`vDvNJ#@(ly_<RNIdAY$RFONcVQ+S6Z*?R?TDL=_ds**RMpuq-GQYL)u^0aYV$U5jy?A;I1Pzif9d%EX6SR7lwj*+pKA0ai=bgb2!LBT0%!_gosxwVb4T9?D$1?VyL)lvC3B3C2V*6??<dfKTVp7TF-Q8+Hsc;a%xwtLa=rzhW~&^vV=1O#1Ws7&$twDx2hqIpJiVY6Z{lbV~AxH|f^&QKFbdnwu02klJvesf;a@4$jg_y;iN&tBB@+shle<{9jJ>kOnA?*f$ocLG)2&V4^7jsF}CG`ZfyLU{ry6jAZ-w%T;;onpK+2c9GgGlkG*{EZd7}>-PpVh&|sMB4k3!iQ2XU<s&p~oqvVpw%J%Uozxb{cu^-@q2xG^eAlh)qQVpWRh(BS4I%xt)?lsyU~~ywcVDzq10bY>Uq3JEO!$>VCRdQTo9Yuuv}SsrofNxs7|*HmE3V=|zV`Z3O9IgX4LOpSA^IIxavj$Ps%~5mez0<7p^Wxd>;+wSFbFPK%{kc=w?%f$JasB?%dad=4V*hqPGu1b)4qQL+LLegSfc7cjE^$|67$7U`-cFS+!0bdD>)(Y%0>fPf|QF4>~^37=+9O>X96|!hy&#k8IV@3=fZkC_6)HGlp-W$V6u1ex!FtIF|&R0!@aGcU9+Emb-!MynB89_8*hYeg~Y#KO*JU(|0o;vXw3n(XSuCz?c9Odo%;K{eqDHVhE@JtDp{j!N}q~DRHhat*DjT&R{?6Jjoal9Z9AgGKRhyltr{FE@TGZ$4UpgX8EEY1zST&;*%EiIjzg{D1;Fm=I-h@v58SxIG6n1eseKf-!oCCOWSq;;TyDINY(!k$Slnj8&s0?v`w#If2z)|88B2Tt{YF7n6;elFD-Ju4Hn5|M*-K+z3nmnU+YJw90N35#o&~|W<%+pD#-*T0J3<nawu7+c({$Hy`KWT@HmyqrWY(zKt;Z0H+E$JF5ShsKu9G$g&9<YCU7kFef7FKT1JWQG`If!LIqFPXk66W}X_~77l_C6#Y!B)z@gd4eA*nejUvy+VH^jtmwD{>%(fb7l_Qk;<HTDSM3L(j;<+2SoTDHQWaD(}TB}D%uiTo!WO1M9ZNnbk243(d#)5Z#Px2TzzOu`o8u+2`*Ucr$Z-vac<liqw@m<-Ls5DJk+*H;Ebm|MQlPR~ijbsgiRfROC!XWlq^e!d!INyN`Y!%Y7aP#`h<P}=rpyB7|iYFbS=;37pa1Y928WfP^I0C{}ujm{jdN;@U`GKEhn=z*fD>c{Jn8MvOgInOz11=OiPicrJ&8n%r%vGim8;^!dI%Ah0#3)-TNC0KgA3&Qy#o{)g`P^c2F>oYHbV|^&Dm?YiGNrBBy_C56ZPRoTfEIN5<`7h;0P1wLcT{GlU+w6V6SNP_2FQbSveIaFN3YYDiS~y${;&7MnI>JBva7PH#mKW7ujW$BCRmx#nuoh?==8J*>gg=29>-$kuEECxNU_Zzs8XM;sik8^WLLvQ#r!~f7J&3C+BXXuOUwR-W^>Y0tY-gVu9<g<(4=QukgeKRHiU-vkc<7S8Lo28zPCb^1>Z&3#Hoiz&l~Axtitb2pCPaThjODYklfWF<B8DW+&Koluhgh8)@e0@D4ovd5ZW_PUAEx7+ONJs=lmg^%B8(+PPCN5<I}W<kRY7ZlWE4IHf$&zmKe@w+%`t%<DJO9%xdvX3OUnWi<p|?03FS`vom3njA3^B+XDS}Mf)AzY8<;6OnWME39irPqL;#>wK)A5vHykcS7v(n?h1g5gSP~4;;PV6=MuYdd9o}^uc5xa1*jKo!Bxq>7({BZ8=Qs??@dq4HMGz}n5t+9u<1&HZh`|VDaUXX5Rq-FjR4F*Di#=_ugIpuIlq~n&OobQyLJH_j#toPJ<|)pDcyhX^LZK+$_ms}7$IhqNje>my2LODc4{L$F{6V28^hc@@?Dt&xEdyaTB=$azP865<#Qph7QV}I%F>p%M?h~O!z>PRGEXi9FM1)lBEpg;@_YrHe^jrf-koMK|IZoM`MVLUE_iQfs*Lx!Uts(22uZ9bPByWUN$JXmr%6AGmo3QTv<FvU`dwS@w<E%f^os~-ztr96z`q|MF9Sg`tjD4b0BpA~Y8R#r39>Tk`n?Rt}Slxb6@o!GyT*nb(a}R0V0i%0Loa;u;p}~*-_=8^7&#7@Zia7)7-kW_hUSJ@x10-A%emQFFBslVv!!T53-(|e(y)8bSs5ugvl|hR4dzqseCFHm#AiJKw<jBG$ne%txbe$Dtjz414(-tEj93R9K3S>krwUi;pXfOpEf@uM*H>6_fFCKn@1a_F!*=r)giO!_?f2}T;nob1Ga&>cV$@(07Pfs~)209Q`*l^jOr1{RBttok!eX|Yv5NeGm6DAfj@!!XftM{MU?VWZ-;8G?>NCGb-i&kIyg8B!mcHlrI8Pl<YHt5U;<dRV8M;^#B<b(s2oMSe7^w^s51-zIgwRiEeJud+AcYK#u(On<}+|>4@JFC8Z<PGJ6Cv256$UW6ct$%Kw@SVC6VtHxPNg!9Auy`imAQ%Y|rYctMri|YF+Wy)Z$tKlUHz(9p(&0WCSUcVicNkY~&!h6jN@|*&Fd8Oj^!1OvG_dEC29{vE8D7fI9P*1r#BoG^0@NA^*geh**F7+R&Y3$gWTWX3Z+=X);M%~iVdG(S{B}MJcndiYqHuNg!H2zYK_>F%JF!94gZlGb9SqIy{_7KRBN0+!g27i*qluKZ^<-7brala>Kgj<T6e2|unt__S3BL!YtG13+t+4#URjZQ_GQ%(-@WYSvDF`{2rq<M(ktn9_p|P{htab4%p%b?J0{SJ9-@7?xV%Vno8=1%~)YUzR*Wp3fo8Iz{2-Q(wh@SttRvY}X;<x}%w;;Jk&C-XK3z1Vyqi8%_?Ls1d{~kicf|7i$Og&x$i4bWK&shyJ9GInLXy?dGAfx;4Hzlh^id{LlC$WjAj@y4qrn(Nq6^Q?SasY$wwMy3>ajS9Nr;h8!>ds?MM9Am-8vO_@P&h#cF@6#e;zuzJ4TU-Ymxy>2KglQvwG|KBY+Xxs5&h~X@0d7Hm~_ZSl}KJ#T>vWu*(H*+d#f$?GT?z9T33MZ8_(=cYg~&2s$O@rR5zVV2T>V<_bLf9yC)a%IkfJpP~zRWS=ZEHLAdZNMg$XrRTh3udcYMjrFSxzo`&@KomHN$@9Eqe{idblS`}t>qmy+8>$usq;DO^K!Sa%<z_iVFejk<{CpD1;)85$~BqO!iXv04E{0Twm(J<>jvd+^e^8nTZGJkdGTJCtDLP{iau7yR%5J#{wmmn^?v0{WJ!mTO;4LM7W33a+|#n=`ufiW@?H5`mVHMrXst}Yy%M;bf?K^j0o#D|pHv|C3Y{51cy4ORwU5WrV!;TkX-O*meao`O!At3Dw%cAJyWm5OQ(PH~T@da9^$Lq0@ryR4$>Mm!cJ55!RN(!MG11)vHF=F_dP!RYFzB1a|_DyiDh9$chGJA=ikgGs%JFMoq%Qzc8DM!oQnGo`Av+&im}ff-BB5G}Q``348~b%_C%XK6@2ywH};2_Q7z(t<f4!%%};Iv70U3@u`em6BQqI31f*OY$rkf@^YMT)GqDrqN1>LvZGltIFaEV5^q>rfAiK+XOeRLjd4)s6K7Ia&rxY;YCvj+|zHdaI|RObJU{w&d*-%2T}5rK;w3joe~L?{!Z3Ez4>x_*U^=VpsrNx)a;LM8iWMFk6&-Z94>QiU>w%a+Y7+ki6Z6_10c-c)1q|e&&9i+X}C>IC2`}aFfxNTGn2L56hI#@$&s{(NBpN^jO?-mFAWxsf@`D2w6TA=mzzodpLl{C7`j<dO)g<MFKG>T);nG1;H)wbYISXX4v-45sl!+rKO*hKfLtIX2hIRu{9?JhKH1<bb(zN0-$rZY#NI7JSIEFqj*l5L5{{as!LYUNL>^YU&T>>}CC`)EQlN9~Xr2wIF)nOR$>Y4BPkQ=|M9^9teg@@vmsMDjT!r5O!7SpZl~}2n2L^{tNR@XVD5{9B8YQ|~%a_t;wPQnD6%e}36D&}gS>K^ti&YE}4`nv(jBHFAAeB{W$_7TugQd!iQPcf)mfw!*J!Q9(Iz9KzvZh2%x?HV%GjYm_!Y(4d!qTwX#^G}(J&<orgS5?F;$)_d0Z`cBObR{_I^+AQ$|$7b=mPk-6$GT;4bfhgFt`9p5-kn6f2=;U25V*PFt;zxJeawt3YghqsWsEy97uQP#Z=eqm69_xfHksKPB3OGY>g>rd-QBeafvJ)d^X9uh(Sn%MROBJrv(nreA@92@?-ZXY5x`E{5Lkn`PGeGL8F$dZq^$}2g;#PXCdQY>ECN@oJkX*Cvj9A8wn84+ZcIruuh`QOzts~&2t(={ewdtS;Z!mpi=)gO9R!<w6!BlYNVd0^yXI1Cr@$-fc-+_D7JlY6!rK`aPpmiv2@m&8)GYiJV3*@TSJovb7Tw!>(tRh`5L8r8iGGpP%INeX#&z?DJ#P}JgLbSPD_kR7$NeTFPZjvaoP-z*s^OG4{PDs3tJ(VA8Wdm*nQAZbexqo72-xsD-UYe5Jj^CNB1yTD~<v^G;X9}oZFF=i#d#v8Rf3gC3xI;pHKCDTNj81CuPJHK|(>5fy49jNL8LEPPJZjKB2Foq;x@qbN*-3M;G=NdNEUD8Q8b10}vG`1_k9T_97t##&zi9%$(0wYX#C+Q&Q`|F9`nmH0{3&<|7ia<z(gEbdNOP(tY;R*iokzBa6t7-JJ~$uS|JdT|ZS@=uVapGVeq~A|BaJT8&M-*MdMtY!nWNEd_Zg0`x&P74X;u&i1V8Sd_d$Ssv15$7ifN|Lo{^4G6J94tSNT$;!}7s^BF);Lf`T8H5vVN|Fk2-+l!^?cuk5Mm4byDbN_@VDM)_>GMR#3!155yQ5a42P{y8oK$L=mlfpeA16*_*m<WcCQw3{o??`N{2DI`!87X4t?OHoddKJv@lS%e)F7=I0}>Gg`ik#>&o|+zNL+->+Z4ErdpEpYI#%AUAOJ#C^JaASPn(H-ifx3rTxns(&#^L<I$>?R!gk`Qf<};BbYdyom22ihNJeL0k9A>=H?#F_%(#?6_;)FpeWNrH2(7=cI!M<!J`t3!F1U|1aK&}G)Dd9htNiI*Y9~h%;uB4Ak#N;*pzFb3T_q{Pn_Ze}E%92)t$#OjN(#hkoa;%v83h?{#`A`(2Eq_Yq0&@^za1*K7|2%~axv#qo5|e7dqSo3O~oYPLbX{f`JXxU+a|=GLsaW9Xw4>MJFX$Nx&fMLFAc$_R#wNrKEx$I*vG0u)md8JiF%cn^(4kzPNO`h4^UCtM?WEBq>ut6<aZJ}PLl3*e(f+ohE||R0i>b4*R&T<bgu!MKxs5)=@pfhN}W0@=I`dGjORN|h9jK-H|vDs#D8WYaAw@_18oZkj6}M%%A0$;8ignw>8F)~wsx5m19hb9U9X`1FOvkaB{ppndAP`9Li3pit<0>TCeH5EipMI_VI>_Q1iAw0L(pzH5xpb6P*x+;lJQi=r|TLUwu+*zOj26*e5a#JjX}=Q1rbv)0&58??wQoEW$$Co#s3YTNf`3Ax)zLE4DX!u0U1*FsBbvLi(^+fH}laQ#aK3^8h{FSf^ijesXVcF%72icFXe6(Q-rt!z>Zll+BebwNIkog&1XQf^Qss$YtbVpO@ok)RL>KUJO4h*FAKC9xTu70&%lRg!;QdfS$q(%Sr-<(fBV9Q`{g6CDIu`(mpQo9poq5ruuodorh4^IVmAO9FQMF=a{g)L>BDpkcg#nNInk{c89DplDEYqOE#LTucKsbR*!>*EA%*Yj)NF>`cUxGp{StDu14}Gn09M}CI?O&&Y~|OZEmO0s7;`Ei-8yY90q*9^dd6?Si;*>}*h98Vb{h8_1mTt#D~N|WZo9lNxCH}JZ{(Q};S63}`e))q&7pPQ&xCJ|GfI9Y8WWLnahgvKOHfm;YFu`9iEbe3a1zeSQ-qvdECwLQ3;QjKRU%NDiD}uiW4wF9d@J+U2HpVT50RoFNSI`EhkbjRw?y}_Q){!0fUZWXI+Nu3#S)6a|3ch7g3s-`Kb<qpNKkl@6<ObEw<2-i`KwUH^gZe+5Wj>eSON;mBNSP+&qbX$KzCfYZ#(9qLUzIuM7B#IMYMnRcNO#8ZQ}0ujx_P#c!OKgHm7F=#$e{Pr^f0HB_v3aWLSO8X0lkq3sH@2M=u1HtX1n#!LEmkddstwVKt)G*8$la(L4z67jm6N?a-`l*4!4w{IIUMq-x6Q#D-D>w}CaaU&<aU8PH3VCW+#b-D$vF@oGYH#C&XD1Baxb6yan?7I{fXlot6rq^Fw`#&X|ys7%urN3deWH0?WDYLAp88bAWf#PS;IpCy_9H_jKu+PpXoa-3Q7jLf7LkvCB&@juX9K>^WS^!m)B5yr@-O4y~@T6}t%YM-?U_I*c@e!QRlw16u$7+&ViZ+aggc-UFZpUE?G-^Ys4bf`o3$!Ce~Q8165OFm6{G_I?xiA6}uqRqCCOZW}h+dc;-*Xp-6!i92TOp+%|r}x;hZW_h{T<JoMK4r1WQepFxd}T6p1{|Zm6)X1a_{zs?m5dejuoY4}0PKolawj1$rNUhRjcbkLnk}8>nl`$W`{&BX?u(7*(}DgDqFj?$BiQn&VhHY7n?Vxn=1C%JCL&mq`sn<^PI`gswGM?^5S4#7&lp1Qz}c{L5ZhXe%ss9!HQb7k#IFk31;GF)DfMU)b0YaXN#bV}u>sr1v;iu+ENdFb#2W**;Z{oK-k8;39hWaajwQMG8@EnmzDXQ<CLJO#*z6%k0IuhVp~8jdQX5fDu1i9@#Wd#w;Ac2!{6~<knWp>^qr8&;v5L_JD<87Bu5X28a%_Xl4nX#(04({C4+5E1{X~ZpJL}{Ef9Z>9!hodCM&zfy^9YfOo_cyb_0)PpuCS#JF{uB#Zb7E16Gu2ewUQJInSZH}fM%s0`Vy60^7&s$q$R?s<bZmaC*VVT3)9;9W$_fZZV!GaiPEunCOn2EH=C$?#Eeft+P3ft5(K&lx7T{+W2!Szo*}`+3GVj~;ToN!;p%Y;mb>Di%MdywkZH2|U(>C2V5SK#?J?FG5b=LzXj<I?rL_1U)D9aiTtqM?)c#~{g}XGn4u9TBx6B%xg6e8JP4a~?&*r)RYPZXuY;aidOsS*YY3cBdVhy`&8*Hu79J9YzR?XJ1ILm@IW2qm@Q(C@1N3l!z15N+oVB;pHr7V^u#XWjlM{(ikYM`VrI{cjhKSeRRtbS0d<iEc2n&3*O);I17@#cqjl+otZpK|t)sUrekTdg4L7zU^rSy=TzLlm{9%Oj-v6mrrycl|9s9G+Ks+_c<62J#gpk{j#qqypPSv01tdwMONyyR7>f$a1@g5Ob_EMBUoY6?9P?hl9-X2xW{Y<J|LeAPxEsu0b<BHey`GEP~^(D&Y?ip*rx8of~*i%9t04I%ya;JQFk~>NBk+udAGnW_UMJN{585!11-t!JN*zTv@CQ<{5P^-yx9td`u;<l5)WmZvUn7CDF__(@KfrXxu9JKFSl$Xp>g=OgexEH?oa{-`r<~!MTBgyIY1DKdNy+_ug<)R?tac1nan9fbL)?cVny>>{}4ua2oTeU$Eq%H;^SL{$5g5@IMs0j+90j6j2Mc-6MUr^s^p{HfdD+`C|vbX>Dng!KLbf4~e($liib0(ePlZdBC6;ZPBye*j>X{Z=S0jLvETfeqbF65SJG)uA2eF_ZXTA6x_;9kx*r8FP(UVM7?IU$L!}jY-4`(-4TK)BwiEeWM0`!0oMb>W=G-xL2c#~T6fImtaSCO!*AB3ck@c`=>gf5fEF>@S7YdYN=A3d2_4DT-<*TQ9_$du!eeNDGiln>N5TLl<w8W{*)#qVTEY4dMhv9!x0bb}<6-Sw|LX%>;IF}ZcFLAGc_KH1tSr7To{j08M9i^nsZzJFpb?`jL3qz4XlX`QHx+#UV!Q|3WVH2qqm2#6uP6eGT#(S442gUei+UR3$7*0fBCFagq6y$W@Tp-*B?hIJHhfIza2%Q7$$>X(o4?XtZ_sxuZS-Z1@wj)gK?zt4M<9fhP+`@e+k2%)y{<h?*!aPmP;sMuD5yk>^CxQHEpj~fK0?Awz|jk|?oRU4Fyob%X0<<@08l9G9zrhD4d-CN>6@u#$3^5c8WzsQ;59a2LuE~^><PqQ;8qE4_)t-WcfpDG7&+Bm*1er%qdh;C!aG0L<{Mb5mlbht3tU<4oYWj#{~MtHS`O~FqEOyPzpbkAQU#}><V7LEy5A-ll8r^e6=s#0xocp9gei66hLT`-FtQwX=L}+@zfcJuc|$+$*IKTLX_gIjOpCuz2M<nwu~3H|{DP=lxw{&`haE$mO$#-M|5d&$F;?z}6iI)s+n;hA9bNhD;(?e!&j$_XL9;<vWzsO|MbP!?=(y!_hoS@Jr6Z1Xs>`)l+R@~QL6$e6s2oJY^d`{PAxcURO$rHO#HxYyP5VmT)2G=tgFV}AGUDnJhxxAt|Eh3n)e51)`4J3J_m}?s)WFcG(zsv|#ldpEiXBE)<Zu`QjFU-)!gFWZt*Y*<fIN~Tv{S+N0yzfQz-|_jV1WZkl)2~F8D)ZEgb)-{38@p}rN(3<To7V<Uw}qKg+{%Y#h~NKx;f{og4R&7X>Hz9c4rCqw5Awq5rUYpINe{7y_V<@x0^gPpWW3z9^9-g-;M*R-;VQXrP{naDU*`NejyznGo1K4o4GYyMg}UI=-vx<%p*%~5r&1vLdDN1h6ya8#IZ7{=}AnZ(Vt6{2TU{H?++99UJmnu+Nd$>$#1mZ67e8Bi9g`C9V+={tu2hDIgZJLP`|&Cuw=Z1%FyG<A7&t4sXXZ^Ok$A8;Vg*2XZWzd#ZLUrinW+IhU>&gyAZxDgp4W~fOj<}^boQgYXw_jjy`TgLnMm0dB;q&NT*Z^D*{Hluw2}aW=sv16Y7;tttr+dPs+(}3nBU7?}a?+2Vuz`4F-rPL)J_I1oKn|WOI~u<^19F>f8JKt;}QbN5V`UzphGIrA-#&gD+f&UoH*>`Q>MPu+M_IcFh2OnopI|(&;;hwi$eXKkBh|E(Y~b46rry-7+Aw$d@`4O)M@wPzm7(8nFSxB0tXJQ$-v0N{(UFnuK7!G}06%g=TV2g)uJz>Hq+ZAM;=Q2?i&`8T-s#)Msj%>kDFkknnNR$K7qET{LF7dH_vIhZONqH{?*Z>ei8d=vB2TG7<M5-df$n`*W<=pvbllIO<2=R5*IvP=ae_DZx6t>^Op7OFxp{_w_?Hem(YeHUI-@)|*x;3&D+74t5S&oEJs!_esK`zx=L*HPbu?l0ZxQSbEKi5nR%Lsbohb<435wss(OVM(t#x!5t4amYR3}a6Z%-R_7#M7|u6HoNG`fJH@r7c>N1aEWU2}H4Iv$#R>_t1aCOh8zeHIHd?@u4!R9nT9_Y`km(5E`@buVl$Vo!0#PqeV0(U#$~oBe8Im=mG9+*ur9296)sv<IcBTxx3vqt9($fHv+SITGSx}SLKl+O=>E0P89K(gBDBfL-;eG6+hEdjj5kFDLv{*eBP?u`5i`dRsFxR{CU!37yjdHjC3EYUwhr-zK^rAHQX-sZjeiE+&mlsWbW`r=3A?(-4xUF+#N&jqMDUjONYD~vT)g|!cIKWYux6L}kaj$PyWJ4Sxo|40f<7Q(U&9Kk59-1)%;fuBakX^8*H^cVh%9zj<G8z*?^#3G3w>17VF!)i{T-!rfyzkbu7k4{|J0G(E2*_2Xi)l#fm=ZGrmABWnVlq`56(FOHNXJ<YC7E9Y-s1k#FJNFd{hOJXn;D8@-EOh6OFC-vw|cq;RM7fgIq9h24m(NR2FPaoC&asi&jxUzzEG2P0wN54SlG5{8MkP6s;u!JaPCzlf=ffq<$<g=&dF3TWw5CB`xhX9qIeJJe@JbJE9!aRW50gk7LY=zl)@m5>?WYrWOn+NR%c)#3>HY$*FYYwZNPeNP%+Q1m^}`Zpp~Q(<q_!}jFh~bwH1{H(L!zjK~|Zb2g1b#wD+*jcnh|pzX$hV`kxA9U#<eJ2P!iGLfP|Yj8Mn_LGky>N#opN!if}XodRc3FH_^g2D&iErxoUo(2QWq8R9U_4%YG=g|CtwamU64-WWlr3<|HVSWLM%H42V}`XPW!MK24xFwf>LC019Ff-M)X>mAZ@T@SgOL&+MlQq)|4wjwA}*<bvS-%*Yq(eb_jq#x)tEN0MGK2}F*O_ZoqEu;?q89}GWiI1N~`njbAWkB7-KmxI4vNzU2N5*`lrXgW4MO%I|87ftXv~gurNW@lV28p9$VToB`G5C`Tj0~c@i+m4iMXBgO(EzM6umnc5z6}4FF!_pU1h8QcJwq7|Vm3jbQv)~%-9AC74l3eH6fQ~<KQ|e9rO~zNJKc}KIsm#jzS7_BuwG=G$W(O~K|OoYtvv{VHGTZB`)%tmcaPZbBO4^LV;6V3GP10A)YEG0c%>KioQ|!SopLziDcFezjh&1;!r2&dI|V}t^JqF+l99%Ot^(|W9bi*eWL|tT_I*hB$Xu{!<Ib0N%^Xt=y!7v?!r_*!^jG#s^|WhbIYQnGqc>AFT6&lV^JED{bFj7hp$nA|a{+eV0nj{g_;Zt{pF77IL6D2he~_YVML!V2kn~|QfmCIkvC+*+t*!Wpl0FBD-uwAWdbOP?8{iHX@crSLQE-91smSvS|FSj?&U_(QSW~A_XGFTYCPS7#pzn6TVjiqDi=GssOwO1db@YcRj$Lo*9V3c>QOlHvW)7Jw0r<D8m=hu`!3<<1dxKQs_svM~^u)<gp;mb4&z|;}nt%XQ<IOA_?*=2V5||8U<0Bs(ofYU$FlUg0sxu-QriiE(D8Y0XArOiSSSu}Hra{U!%QQ;p!G<k3B+8(<QAVRH0>;r|Ax78jQ7VjFnfO!@hXSMC_$hMDj)Trd-dcwV$Zc@Vt@V5#4kLJ|Fb{X#E`-l5D|yG^2N5&AgajZBxaFN<pcwH}Cu^WQk2T~5e%CA}UCTsyeIQX<HulgogNkNvGyde0g<33~`s7*aa>rhypNC~{*FbSgKz!_Hex2MerRn<%%ZZ)4A~)GnX_D-H^Y6jL$;4pZW!J8AI9_q{2!%E9h4Msl)toY`h-vZ~Y0Y=XkUArD<6460C~W`Q*ox(SGxxwcgmEaFS21BN?87L5P#nw%+fI!Mt@Z@9IHr9ACO|+LQTRb)*b%CYExDcMFNlO9vLX)i=l@@xln9hUp1ULbBy5aAATQbHIPD;eC>e1OQ>CR76WEotsna@P5K!LRkU{9?L+#>5Wnwrv$F)u1=toLfcsltgw<ZP@)f_EA%$I%Q-al777m0Y%dn2iEwZ62{g+cV<&XPl0g@|9_psA|y&u!}UA2rVPaw{nb=lI%k-u1TB8Dy`O!ZG=u#i_}hswkCT8VE~fVFOkq08e&E7&j`e*I&QM7-kkmG|s%5tC`$2;j-F3Kkc0P;1yRJ?rU@flv#f7YClU50VgSZg08~2(6*MMW|5FBetMnyVuV@fY*CyLD^aWLXvdS0FIiJ#p25d>0YU8tAv+(xH^%1kVlokoMgV#y7m!0yZ#qH~Bzkm^PSV86he07lU(}L}PTgXRD6l+u=<X{L=*q)REpOH}4XejUFFF}1>(xLW=N96jb>dlr%LBk=C=*({5s=kDAP^o8PQ3@RRq}ItEn*|aWMVmam{%5a8v)so+o5Iw$*dQ6kf`H8JCAgQiwnt?tYuRLsl!ELbB3MkDk&yP#LN_8>fBiaEo^d9VnKLIkTmly04w|@_$*Ei_>y@QwviI;O7Io&a|<ga#>8tF;jD4G(X|-=jWf&&a}?y`=Uup20tphXgVm0odH^lpal%F5QB*<2qC&cZ8P1AQt^<2z(P3LJhf;Q^y~`rvx0M0PgRyE@Vb*{YB>jDawv@sYVjW(5LX0-|J6F&wT@gky`kDDc5EwP5W96p~IWFM3vhE-lHEhsgwpPDuXLdQdW24dpCJnBiGsD9@u&ph%McaO#s9C|aKZ)_=Dqlv%t_|T3z<i7o*XHK=zgq;SWm%3Q{fQEw1AAMF+=mtWA09!=u9FTSj~7%q0^+`4!b?Unf}&Bi8NPjDm;*)+dC<d*kSBLjw<z5Q5~@Oy38M9|b3WUb9+;c@Z6Gl4aLqva^xougDgYT~Z>e7c+IE<#2Nd_^TF$P7DvOG!cn@O_DxYmke2v4Cmts;8tS&Rc^V5E&8BqV}#Dakm-KJqJaV4c=qU<weZeXO^<WxoHSef4Skyff(ZgqX7N8_mSya4DdMGq4?8Se{@rhXbpwSsp=1H_n#APo%sA$D`pl)J#g0;UQ4b=%nQGl(zY>`1-5o?QDhtTK*n=4+aBfYJq?TkfENrbs3{%&8)8>Xp!|4NelM+-af%e-PlWa*ef>b{yD5Xy^#Hru<&W7*RDGtUznBk>r64m+?}YaN8&o_-f(C9geGlzozM%O(ALTkL8a_-y~LPc7>~%PrB4<3k#y~aV}H}A!CiCW~nDJzTQGbwppCDU4#9g4sva})9(J<=RoXIMQZDQ*m)lKC&nPebVX&BwinA}L&m(!DsRKhS`zC`yKNM@*=vZp==1e208WL{wVSC1%!$20=rT&llk!S&0k|hp5hW50UT-oMyVmj=!>09sY*nP~G!8wM>}fvq$G;^6lf@gN>T&=*m{B(%S^&_FKqUoE6#6MCRqu}Y^qkZmh<KhCx@F&cRn;wg25~exK+~gz^h}smSM@E}xQ7=XNbvV-v5TPRHcWZv88h%bb0d-7?hA-U4KM*1%4H5D6)wTZ4Y9FiT^|t)Od~CKx$KE?>jL-yfTjtlKYm=_k@SvhH}@koeSweZpzldOFQJ6vT}^O<oGz{kJwxQmGZAL70LFx6x3lby6;9hArTO{As-`*sD!`Ekt#}(lz={rmKZA;brR_V{SE7G=Ybk&_E7*p!yw;=w_&QSj+KR;cUT68kl*RyG4ym>0*7I;dKQwF($y{uzz+%MkpuG;&rT&QRKAtzy<gbHUmVnAcPfcYf4Vg6j{L92!SKw$<*6;tJ11ix*osI@_;sAgr@LJj|nYxhvdP8BJLYR<<qsjvBn)6P)o8B!)n+quqIE~pmF*k+tz1?U16(0de@N2uj>)clN3lQ8D?ZzpNvNkBpx3|zO`j2*+;ub*6k)FJd#p}mQWKaQQTxf-mDEUn7Oja+!ze)d+nFcxr=FJus2GmIAJV#~=lf5d@JPVY9o9Z0)9;*ZQrG{D?BIt31w`^$XWHH!cx9{&Etn1@67SvF8{}QQWn7bAWadz{2YKj;`1(sVGCScP~8Qe6@w0EN@5U7wia-e1tuJa<!>W^&#vUv}$(a^D|B28@_y!+cuWAJ#TaAfPXoI$<G-UE~-H^dinIOcuD0hJaW=!wI;#Bn)38;ka)hTFLR`G#t~xm4f&IRHT`!QAErXUBook;O*F2$dEh!711x2qv_cs-@4qo~@nPBo<rTlC`p3*g3WTzlYOfMc%HG<yV6#?tceD30yL0%+T5FlSUW<g+K->?%G}Gl-bCVXYcjj#GVcOBDOE(4o_Pbt8ADn_lPT~Kpd8LdWsOMwB0fUh|zXiA`)$BDsk=Rk1B+L@GA8JA7}%Gg%GIj!0|jQ&8HP&c|XKb)98Q`u0wyw?6&2zTy#Ny8!LgjrocJca9`rUsl=oOyvR8<d;FvZO+GGaR~cYP%IYc}DPL4$AtucDX<3<<3dSWMXcH^wzuWLWEIToFflcA&*^M(0#84*mQW;hXu|Nh;c-?iO$EaHD+cUOuZTX(?YEiVd7?Of!wflxg*#;kv4HKLt;4dU}D!Dn+9pkWW+SIDg^QH#F8VCJM7ZRL=E>J&y-J?hII-y}+M@sWm!t3z($2n?ku4<77F@aE;b*;_mQaqfm0pM!%=mFMq5<`j`o)Jk>Ex7oQz%jKjJN|zOr4Ck!YBi|7_={?<AMo^Yri=Q+Ba>F6mI2KFO=@>Rv`T_|1>L64X9DSa#X48}JF8<;G+^C(J8a&h+h8M>=*51w?q@Sq7%&7NTc8tS^y2+8*ge~wQ7Cl1NUwn^9JM=K-{i+LhmY*<2wFpF-N-#|!Lko1uXf9EjZZ%++n)hLQVd5K*$Ch^h)rQhJdm0tsWSi_0qbG@X{?cocYDE|QyNN7ZU*eU=p7U(<k0KL2d=++hGWKzLksZzGmg*8XkJ^lgTtT1+om9L@a+}k1#C>0w#VQ^A@c``;<{ky#ti7-MB`^*WaVH{HRxE`upgiB2wgB`b?aRbNA%N@BQ=bjIM<a`J`!F?;H?K}epF3@)DNAg*eg}utG`bh1_eh{&C)!Z>SINxmOa`a)2k~64@wB5aFa%}<zo;*Oq4=m#XFyxEJx)@CD8^1jf}WyXGPHrs1y~^;R1+V-4q32FzNPoE=^xF%1=?vu&ws&2fw{IdGg*!8vG$%B4WbtMx^I-h|G(MVrT{<)2qYSU<ocGq)H}X;t}Ge;!~|}+U(2<Dk0r2f0E6g;sb-iKUXa9qQW3!jgUad+YCjzne2WnLOhw;sIXRsx2RaCp}RKNyH2bv9`#?p%tN94Lk)05#{kl8%|_sOMx=e{`B88KZd%>IOh}+M@aJ(98Bpch@H2+|4Sk1c?SOn`HUz^@3CZY+LD^iklO97%hq+XDnGkk-0q$?8rz115S>tpkTw;s_d2wHY@Co@Qh~WW2iwCV3tXPL%u`L8@by0?}*khvEDSW)-xEnvHJ}#jSO0Vz&6v|06feH3?=2S$j*BFK=q5?#))$aJkzVF-?An)B@XHcOh&$M)T2^^^Agg|@$@dY5-E0J8d>@8uo%vgzfz6p0yP_|DF`G*<CD^8WnDa}j^yQF$W+x>u_!qUI*1}*C!y~|XG_c~@HAs;O#q9My`UNLBy3x=urA*mpXt^p>ai<;#g$Wl`U^4zg`G8!S`7DqSMHSN@rba5-g2r@3QQ9fAxVr=?bZ}1RsaTMO0cnG#)LYCBgN&yBylhk~jj_Nz-Mr8Zi1E&d+!{BwL90-x!PPIJ|t#=}sg2G-=O{qy((0*6IO^2q=fb7q$u;)4h5kUMwkfY3vGnof^VbqtH=b%|W98?D@#H`<#N8Z-04*Q4g{$Zbx-~apkq@j0*=9}%45jTwkeD-n7*;hB|>Db)n@lZ4FL7ytXMvqu6t9sT#YyLAmjJEHWiT=yZ!p%8`?5=6-j7baVWj_OuSR&zmO3zq!U$BLFDa12GoQLYT;0@d{_aXr!S6N06Q0@L4u}6{<poj8+-|#&lWE<lB_BLA=C*rA}B?h_sqkm(;-{%$_Hv4`KfKcQhynDo{DbUIq<doQJ#t-Ii`d4Ui8OaU~@u;W|uOuF1-%cuADw(d?i|XiE5Hcg*;#P+3vl$a9o*g!kPc$$Va!8fY+f+XkT8A5b-%qo0QfAbNOt9#KzEZUF5{1mH<_v|x{i*a29#I&H>j_6LNQ5q<nMcoL3R#_DH*HQdZzObD)P~S57R&?m<!_d(zNxg?K#!FN>Qs@tu%#kS8mPZRnY;RF!3SMkr<In};XN1+@=+js65|V$&#y>sbZDw|_63R7*I>5_7gnJU#(}}2xK8+nUAgMxwNkpPqGVY3YgG$-u+KgB>0Mz3Db&$3AQnxDybkWKS~2<Aor+F{Xar1ibydb8h=Jf<SU5vdmiMD-(_#Zy2@`MA9;?zS>4=j(h2Ky%s9|#mH+v}}?$S1*42KJ>y<e71?1<A;i2rUe^whR(x0u1~wf{D^-VIxN`I<vphUXULREwJ>{F|N)={$>87q2vOM!d={?@)AatqhQ6Zco}?nAD`9@(X4K+x$(IUpg!DPA9Wpley~l6O1zAGrk=TQ@br#y$?D#`3M=LLr3&YC|c_Swh6X80btNqIQ)}Z^RX;c;FL0&5Ou=FL=`hsEL<Q+nZr<Bq<f?LhRNS=P8?ts%yIw@$Eq1=zu92I^QzcHAvjd&GaBLqxGJX+o8Z`77;J|BNog`H^U^kYhLb}D;l8$sh5861Vte5LB9qa{5zCgEb0jdq-KQHaM=dvCpyFvQCwVtBjXK2&OM`8(E3GRqzgZ(M8(RE|9QgoYGJtjdVbe)mt@&2YJm`lh!rESL#G6X}LKv0+@6WA4S%x~Ao)p*jbSqa62=eWZ%SWc`kbq<Q&u+hHlRg2=K=!D0sXzgV2SV$kel?6mlu1T?%pW1~cNa8IW|1Te5?kOJdx%lKqi9P9tcg!rpudiEoSU(Rh<Px~3_;X22D##f9$)}XFZeTeDL><dJhu%i0=3PPEMZ^Fx{UM9LE{Y&F!SL#k--9~?ziQU*9@}<`8JtZZH2io!A)K_DP5YkIH=<MxjMFsd44tJc}cK<2aF30`6O%`-sKP?{jlZE_!Yo|5a9CF827DUfg_p9pAF^*4gbkDpR8%DQ6rWwlctLKTMwzgDSe{@%pf#WmAL3m4VnD-<Q1>f|EY?G?reNz%&Z49ROy29p(+-d8jfjIj)t3}mFiv4W(Afu;_G|r5GTwgpnzSU&_nMAt@VNj=OgWk!3{7}E6iJCC~pD2&96_5!66g~a4bK1{YgGuC>^cZ7HH<pMFE)yEuEd7*7Ja&?i+3=`sKO|wS4J=#{dG%ZT7)P)vmMA*6tnfAq&!+pya8ONF=3(O22O+AW;|y1t%1c75XPBVkl?|b_oP@CqNF*-YY0y!ar$<$U7PBV@c39tM$N%3WRixUEb9aQlwJD0B#r*JSDFd3Fmzk!4Led38a~J>Lyn`P|VPiz?<y*U&@r$RwS_>L7s^Rof8W_3^%#D*hd7%4EwN&23{=3xt)oA5UDb5TAKpYK>>Cznlk{~bo{?_1Z`J22>UeEt}#U+DJ05Pr%}rgO%lgd9fbxcdrK*$l&MtmM8FAM`oFuv1C9Wb0EqxU>HBo7J6g`1G+tYeW<)o4&i6W{cFE9AY^PFlipAB=jkN|}pw|(*TOx5|>;ATn#_|-i-mc8Ot2#=QOeyJ@TIT&b^~pMgB5Ih7FE-sxvy-P!rOVSN?kF3)7ROv&qEYI!w4P}~3T13qjGd$cNj?5-(35EZHdh17A>@P#&OQL{TkfEM0wPm42rL1S$a;qs%Zq5SK7ys{QY~e1HT20M8FrzpB=kKt(=$x9i1J=*TA2Ns>9T`?7Ns*(lbzB~uh4kF7@}0&sVLH&tvy98i>q#;Sihg4N-gEs2$HCs?lubN*BgrsNnE5Lt!gl+73{;mbHda#t+bS_Tx4IDNRbJBeK8n9FR(jsR<jAefs8t&=#M>S>+;Vx7vr8zH#%s3X_x=jVy)u4U2J58%=#%yG!xg*{B-tG{4iT}nO-?-XRdBhG0Q<-?DN;)g!Epet`apgd~M;<@o@#al3Bm&ncLR-ePlR2p172A$3e>YxtF!$wAxyC&(78UoKI3I(BgWx%~snW7O~^Rmov(>IqD(BIyrC4^}7ZL93DOb0xeHP6yunBAL)6=xKLogxbW@%f0dtob9ra_RfFYu%>jX7L$GskUV#Q_VGCx1cnbh=TKce%;DvMIo9Wjd`TqXGdD{6*R{m9i^uxv3J7c4XZ|*FnH8$xhR{gu4{T<u8)&J_hy;y3J^7EtZuOPkCor1N#u$G<cq%t9ptz3skEsrj!q+511f&z0O01ONV#f0*~Tr!se1bN~I#9#`QOO#}mxD`q^$^i)m1_%HF2uJ_|i(c3;W_+U*A_^M5^USOaOTF>cOKQnDw~I2CztWJ@vVJy!N{gz>_%j}o)``+-Q^@hui59Ln^d8t-Y<WY+#7I~TgSY-l#STYMqzbqo4|567a{^9o8El~hvRD9{EJ=0cGR1m%MJNz!*{&4^KdXv$Fqq>oivv<I+{oN2oh%A$G5X+Dik^Q6(->vF(=!Vtu)d+I1vWNHu7`OHlU4Sx6$lI=T9Wcn?bU~}dME`|!9_y&+7_YA6yGr$VyJjgg&2p+3FJvDWTrO&Z8!G&Oy+hJ*w1hYRS90EMp?Fm1X>(5z-CNep@yXlr!x%>F6?cI2StY@i<`q`l;@Ba{d35Yl4`De`JRhTTN%{^21lgB4n1m{B{p$r4;jB$g;9mOOZ_S+me|L81vBC#H`-iVzC!WCM{heCBEHU3t<;)jvR7sv;6moASoRf;{;HQaq@<+o=w;;u8WQA)Whpd8CdnkmBpH&dRG$Ozn*cB>Kqc|zJ{jL{QDVSZrM^s>3tj?DJ^Xy6p-gtc8_q64_I2`Fv=%PTQkbYO+3~k_1Pb%5O#fG4hu5lJxxR$$FR*(Ne$;I4vtd|?Sk2L%GkAtrmA;+dlE;dsEHOQ;o=%^!(c}ba;dN69_7UMg+0H5jy3NK4<}qSjT-9I_LC>+0rmFouf*9{-X-buY&xvvDM82*W!B7DF!QQ#3r~{S*%;q`2U|W_ZB)k6YGm_=n5#Ofi_OERPxs@0sWg#(Kvay{wv<yx5ymaG}14p7tY7pXkhan!0`JL=R5s-i#fM~1KnUHK%FbtN`F})3L{))>HI*xrk&yepgicw)CToSvMQ|{0$*t?5N<4h5{zYa#BdZ|F1eyGnY(VlBo#^vd;Syb@eXU29*Aw)97U*?5Qts#J149>a%%2e6}ULBq6eZi0KL6MQi;4{Xqi0hVJ6y~Ycaq&M(S|^fln$BW#41e&x_y?=Z?rRc^0}x5)v=N@<9vfjqdrRs~bsYuom+lNX2Z4KbenH<^!!*>a12Gpv;eDxp_GcxbvFvIFl}fJ*-lh%pRE~@7besjRCvhQ#r)1*v_ybuN!n=u9YwZ;z`}*47nl=XX;4C`6OvPCBlMPK+W-*r|4<uSI=#ShzEau!70F8f+?hM;=Vg_e<`n_{vtj~*?1Ej2`g!=n^DZl8&oo1&C6izGzf??wcWTTbQLU>Wg)=T$eS160G<`liAHm$xo=h0AF{3+M<Qv&4AA~oZLynD4rd`8~GyB<TL-mHwt<WOuqw{*i2fo&#!wIDb&7rxg9yUM1lxR1bGTWn?>@7ngpb^s9ooojGrciFvbhNeiL5hf))9Ci4<)}e`5QN6^`2UDW!Mo;a#j_chO;7>VbAhoirehQ~$o|WXxyAgB(cN(fFAeX=<iVas}+fpW13RjpS*?Z~@UOxsIR$9MpH&5j{(lI7z>arA%cIDxkR(7sd$DKz=!p+P}0r0X8p{YpC3S^|%3G|U^%c;KUZNwiwg@I>3aZ+Wt)t>HIu(++sX$2W~<7PbiRF%lM-~_~8TI?mI=o%2CF{%P6if02=3ksMMn+>kZ^)n!i=iTZ^uGOG@-Nel${B9ubNAdZ}i+ZaMiIuot0|ICeNP}}}qNk@G4Bg<Ut_Ln?6Lq5+^Q>n0M!^3M9Kn~{t{yHt+QF_KPj+C`{T-@&h$lhPsVS-A&C2e~4_WHUB#CQdL`7njpG`di2UGe_h#~&}hyW44wzNp1rSATP;`p;_QLF0UliZNxUUTE(tjBm>0~U9X)U?)SbHxJuylae)V1Q&QFeliq8oLjuy(%v=8{DrJ-<oMK2H{>lo?ZY@Tl<QDEa3{_Ygz;YEY$b}g8r9bptVQL&EnG<xX-BWlIHGV8VY9={d`@R@#+eT6=`yKW^fPtTlI6g2ZzahowT$l@5cbJC{18;pOVZR<#A5&u|XzbJsc0MUzn{kN%FYM&<v$#sk=7=Yt+)*Wl|9(nDsYI2F@2p$dQ%g#rd%Z<(`4C1tD8fchs-hyr^Pa1^z+dhoEmlZzvRD-7@}{xR8(me-h0Tij-F+C6~QR>XL>jy)k@m5pEu2>lu4dS6l9AK~?h+e3IY?`)>bXVo+2aliw_5s_H|P;PfhHk>aAi`#c7U3|$aQ8`2i&(&g3sR+UgvPPJuZ(jb*2dGFJL|2tYUZlY5VB_zJs19UW@2^@{FPVm|bj8;ZEbrpT{$S8IQPsYw)=mBcl_h6ri`s4yvm=;PkuX`)u!^I@4sz+^tJiVsRB&??}BA{iW42UOgFH3Zsv(xQH$V1xN`TyK^lp5?q@!lFn!Wj|rEv?#A&h6}ru;F6cJod*#H!r70faAY0F4qM~;ip>x#$tu`e1H7z=r5H+8)dz>6)(g-*-zk&;WMRV412G&AWY{vW)Lb7c;#p0Y2ej$a<;2jZk0n_#~(0tcms|IXiKEeJCnaz1*1)_hy?_n3#wuSPD~RtQU_Tr8-<xC$n^-MMF(Lma;mwQfeSM@2_LUZGpO|KWM?3HCyDQ3;CYX6T((3Y#aZ{t5e)`t;k|RciU_v%SStV)%C?xI2j2o7IqVe9@wGG%1mMr#%O{An=aX=h9gyvmPXxPvL)x-1ujt(8SE{`0YL6rL<=jkc`WM(Pid${)Rv9LyC(+G?I%k|uWEhap1c(SG+33tV^I`WXx<2fnQ&P*Y)a@VB0=FAWr`umhNm7m5=3`QYN^bO}%wkjR`$qxsCISQ|!TSc|ci+V+kBK`)Jo?xVL;_Hm_oSs&akd{YKxxm2_rV475zC^`5ophnaq{70o|o$iEd8aca~zNiGeVIxiR_x0Xp^5_XDrv$xbie3d|>6?EB(d;(3AECRlA+KiN%qVZzEj9v5^6`8n=8GZ0~ueqjQ8)!g+S=C(%o}O}H{xluUx5#!dzktQ_ib?X29#mAM0kUzlZ#LDm-R`CV&!a#0HuHD=_R1XA3Ky#1|iF${AiejVc6$e8BB_<lM(nhfE6Y9pIWGte^q?>S7YA+JoQE3%N<dsA_OMglvtU?UJ=HrNBCzOnqDCyAB9LKkec<HD?43WCBeQX>-B00kOJ4Y*8Zy3xfz#=zKQQT;sK(2FpHf*vcdT_Efv4pw_dp9?HIFh%Fv<Py`h<6YgfMS`0?OiUVm+$N~c?Sk;8V*^dSis{LC9ULPv)`N((DmM90WlG-`jWlWfLmY&r*>)|FXzT*35>+3(qMq>bHlE|-<H)-f{OO2NUl*ESDcv|D{H`6oN^O!X4e&-<0jY<U6|bmv^L*3X*)xq?nD^hQeA%p#ttfYjT~M88!X^E3%TGFhyv}~|TvaGt0~Fsxz>W{j@wOcp&5zJl?6}|6KZI#CL>w!?w(sq<bG+b8uVryfzcs<65=TZ03wqm`UyvPeLK#1r@5qC;sm6JmQXZ@7e)_qP>|5HpxE5*K!Bs?AJp%UvnD02wT(p$fzfWAiicw0NOYv5E1C6Hv(*nOdv{oz^d-wcWBC-HgjR5uMl%+1_$4JR?;g<=(dLm&TJo!9i*Clt}lD0Bb|1`ry^%&|f8zFl&VwIy-?5;Z$Ig~DT+7f{|HTugb_&aCdB8ftNXkKGorB#~Dk%tX&MdS>!9k;BMFft?;-2}9&nii)Z%GAuY&7)l6&Y{^U%Ipj4DJk#~&o(-S$6uO`N+yteC%(agh8*v(X!BWDEE9CN<?iT3I$z&Vw}AlpSn<S_xxnY)WsjQZ&yw59P6b>HkUEP#NNkKG70?if@R$^3+5`LPLUBr2$@7{JR#{!b0t4P=;V`!oRCJt`55Q8WFs^<KfJ(#?JDV-m*TcES)eh_!$b%l>_j(<hZBKod|9P`U1H#<se&GqmZsS$OzI_%oYoF-EDk?UaN^-?8k;~yh(urEZ{FEckU+apB0KcUCVq5-Mz_%Dc?nto#EszY%29NrWby(UCxtes1B@<UeopF2+bN(Quc*voP8Lk>TcAqu!<ZJ@gEH!U*>X5J;A0eFF4R*gQze2TJzL#)dQF?b`2-eBKNWcw)Dry9qRrbS`=l<e-Zt&6{{K~D~L(Xlk#S9Vh)DM7h)LP$z(gfyHBXD5jY3YH4544$X;8YE<O|vHj961oBDK$whlpOP#GJ?5uCYul+?x=eHk+XW?;MlG&@nG6+*wAg)q*krq@Xc>pb4Kyt9=J-SR^=$?<edTWTV1qJ_M_S^TD0PQYJ)t73`t~#A02KwuKjQE<f?NGB;x`R>zCCs0JcZY2L@2Jp4RvWtvA!<Y`06y-G^eve+iTwj73!+<3Q9Ds4xflSS|o!ZL?PLl@i5UoXbfDB(bcGsg8c7B&ENIDCjnN9qP~yk4Cx+l1*P5xUQc^MjT6ku5zmhYO&w<Vn|lNaLAXB8lCzd-8hLP;mb79q)S=PkHVvg`jcoom6F(R`cK_34m6L1Sb5C@Xuc&js4i6(`4p{dbP|Kg8O6LgbKy5qL*SxHJ#Ww=4FfWXNObgIF<IMqx09mVb@macW^Q~g8-uw}fjg(dWgIgFq@k|oQqLx@-W*;|AoW;`<#~Kjna&7B|DrN2dmp{#eAwcViTtxHE{#>qk(`Y-J>nc*M+HQ7D)!o>GJ_=cH-p*6Oh}Z(B`hMrr|r`S%Ic<cE=BkSw?tZ*GIxSJQ}Jt8@>4rI0xY#Fk1U?FUeE74a9pZY+(1quwgk!{7pfgUmu9nhwLlcGoq{1#(S9!ICNxN+sn4Zz36Gup%&tqdO6g+Yj=FEmaD<G=nqnllf}~Ik<0xdCM{dRV?Y){@f_l>n9xq*TpU&%WPxr>S?i{nVI@J3pWUkdLV6839zb=)A;b^W>(a>W=OM6YaiAsP8BCTxS&{y4E2Dh8exc>z=Oz(0UnGO=II6Dp$`t5uhCphF*tXn~l(i&@ZqtYcPuzFI@{ugGmmv3)d+FhH;1->=!%3t65;fgGUwvGJ;riMHi^%$eAQ?RnSYlMcE`G)@KmHuxK%ENAlE7${yMQ*(9dYBO*xh=T02fm{)fM@Q-8JUm?^}1pSTiwhQ5a`r=(zkcbk7U#8O^G@&QqdFE#5U}mRJ8J4P8BrK$pM<9s+>A15V<EST)UoPX-;guHzlF8d{j_kJH52BESOIPv*#^gL4ol<zwA_n6xs}~=ANv$0`jt^Ljb38-w-JK^b$umcN}cKssS-V-_R^hvZ<i)T38t1ZCKO=9P5)y8&f;wG=dDoKwt|nOk20Xl`%6v7%yv>c(gaH^8dGtEAqECyxNGZ@klCZ@aIZR3Y9qAYz<mN+y#Orzm>rc8Z*Wz4=>@ytdJ(fsdb&6Gw3iTt@$Aq0@a@W3uH8}CgoQ1*iX?kA8y0VGf8~Y;h?()sIMqZ8J#_QyRhzHIspDJ#3d4*1~Hs$56-kj+Asb^bnJ-VqGItFY$EPtIUq7@pv3jb$q<H3iQgsdN}$nksAYdkn0J|Wp&V5<?mEL-Qt3#yO@`vR7?IV!w86xa<!5;&8C>CS^CyPK&5r^&SXBpzICJ8iYk(-Rz9COZ;^d>|d$zRqff?3D?B?)u7*0BQ2`u#ZOI#fAX7>FPVk@3ajPh~wH<1$y{R*jFAPqAT74hM@bu5Y>aw`XG`Q)aFwcHQ~E+0N(D1Jg?STt@G5OMjn@GFBP(x~8`)N@etDXdZU32otf<cZyWQIzLv5RijhhxvS>$=V^4Z@J_EbXQF2#)pvu%`0rBQ$}IoNAQ*q!l#yTH?cnNKZ$@3HcoIT#-faiMnOjm0^8t!J6tTACAj_2h-mlD16=gz&EOM{LaD+aw;~#anMTmTwgzQhr>HuDTJ>$kMK+6)#wCc_Hzrt7!cq@?XNolwf79Xaw=giLM5q$BVmGAZ+@HGD+*QNJt0Af<cF{zzO_H^DF2s?1ivlOBl0qo-HOyO7P~`pqgv1f_-0HK}46lbdT`?gE5b@!+A<C37a!6G(_>)HYG9e3_70`Hhs3@k)qjJlS6456Pt}8A5dADxJVwA_7L9;YezbR7dudg<bT63{b5zoe3NOT`xnqZ$fC`FT_HefnMd~84VF87!QssikwO(HIwATh~HJjFTM87j>9`{;&g6^1s#_D>2hE{D!846tce-ksiQc{Wv1llJ~0?A0TAFQE8oLw`$9X>($6a+n7GJ8p>?d4ze1-oZgmEqUVewhJ!`Iy$vuRAm-jsk_K@)^Z11+aDc5tJ`t+uGyFx<-*M>g(ZRRuBj3>GvEk#)YM9ZETY~i(0dU=LQ+cfZA5Ka^Iz%d!_gB#;p(XHAEGOi1|_tDl}s;!WWve@SF~!bNffB_pNYFYLzA44^xbD><nV7o2$n8v3QggnLtr%3k<qy?0b3EMmqWCIbT86EB4YneXZPN;!Bwc&XPVO}lM7JzPW#ZLn~$KSlYmqmd{w;}0&eq8b2RZcG3PpYtKd*-_WyKMc&jVv=5-OT<;!cJ0~Ba|Ae++pI8@>%u4+bkdwxhM=KLp0MT-mwhjHirJJ|pAWZ=bS=kyNHb9-5|u~&;Td~ih09}M2OeE=iD2xMrfEwGBTeLHSDgaaacKPvdJ;NV@AmA@`!clrQ=AE-)`pVXhLOBqP@)Ja#|3>h`<200b>N=zRto|(d>lXi76@PfGY2vG>KLEPSBh02V^DI4Jitig~Cm3oH>Ru1#Yn}H3CL(ChL?EEw}cd&~(a8$RC3J30S6~i!x<2mlx&(=To$xptocX6}!Nu5nwgb-77NlnyZw*BI|N4t%ut9f%{3@+|Z%pb6JBb-_cqn9!Nh?9ug`<Nh}%rK<_WWi~r3R@)h{ROj;iaV5AJ(QLbBIs4~?r)t{Fca1I^<nFnf#<wc>DVTeaRC7Ki?AQzFK=eOCPBYR0=qMdx@lJAOEm~`4|;K1Yk-PnNB3qv$vz7zMznq^Gw{meAl){1?2=^EYlRWc$>l-Anuf@_Qz4Kb$EKF)UdQ7U=(@ttS5Lb%@Tv9Mqd*48SM_<LK-!7Wf{q`S6SE_oSk~C6_vfg5h=heEmUwlKRW@Jrd_K51*fQmnVA^o6@jB;|G5ueh#DqMsK`=+DVFFP=%0(ZR1dmG-#Hfj|amAhmouF>ykj5rJ0ftd#>t9&&MA~`{1!yV6IKh*it1TtvzfzUb&*0hoC-3@`FnLL3g*Kvq_Y1U`<u^GQ=c66<4uJyYocA<Ggc}Yy9UfevJ8)9J^BUfGnGuin@*bdF8(yH5z{#ULT1MhL66?t>zrqMC#h5u(!r_aPT;qr=AM2T#U14%5qc-Do%?5<IVy`AZRQ}-xoLoMt!(CX&&5*rek-=uqDjD)Y>%Mj6n7wGgS=pvlFy6##o9bs6n!)?1Iz)K^@5pmATTY$X)gs~$FmIjET?df|2ytUUI`4WkuHfbe1noZ+iCLcuBv_i<1)>RFv<o;9Ww_*%Q~jOf2f|Ai^pitATyG7}Mzh0!lrjG_rg}?{-)}mprC0G06<@+mjRlsOT7u$t(+pnxz!$F{D;`@DSH<U!h5p!1Oq_(Bq61~e^8-)mbt7P6wTctN<M18?OIm_3j+R~#bSlV7Q2jP6%Z+(8omGNRcjGJ~f-wQ8lxail8xFpC=c-R@?8Kbu^n@t83LvT5x4r(G1FmB7P#RDC;mnSPBfz$pXO0Ko_1Q3IC}bi@qt4@omN=+k(Hf}n$;u2K`$ted6-r#h&9x=S#51wu6wFdFKUJ?;jM<`olMbov(V;KbT%y1c7vxL52R<(#RculAjEjX;p|M^brJ>-eB9&T?*B&JDXJCrmJ{F}IGy1ZGTL(8!NDx~x;)_GQWghPDqt+PoieF#=Vhet=)Lk^s!8aL5xTWk9*T-o)<L9#!Z!2<FxOD6EcmQq8#o69lj8+;mB!-Yn$N+C(xLfTzGm}9@V;5MCI52MM+b)gmJE5mcJ70SvX68Np6;;eGle|mSPd{8@tVGiq+lGbkb}VVO*r38-JO^^{cD=mA?}g#}j1JY`K1+0F(^}6lsMCogq_kR%dc_cmc5^z+U;SoG(p966m{b;1{XAIUhd^)IIapa~3=-htLy$n>b2ZYW=cCv}q5k64H7p2<|KeUv_vHXc0Kt!v_U<1=j4(|is5iM~ysLW!As^(mN<-z%^-@+q64*NP?;wOwa8?P?_KnBb$X<9>yC?m5-~E5;%;`^pl1Egdg&KI-w@1o=fhCT4tDs`kNH_FMv{^5=5}IRIr8WHlDa!y7gJF9FXC?@ig!;0ji|_tSd8}*}?O*?_nYs%I;|G59=XnM_1tQP@r;fn{PR-h?lFGZDZdx-Os8zu3Niop~7rfeBs*Ya3%8*vImW|X91+$u96AonE!>KO803#Z3q|GkhZa7{`SIeYrTZ$&N<bif)q|JkJg~LyK*!VGIqj?zh>0UU3VAte_o|=xfQaGMaVD5vhv#KQt;*V4XBWQH>*0H1#gO?bQi_Tb4a?aFTLHD~-&AXXf=CH;ULMdnG=(vOdT$>PrXR9{NK3K6)0G&tQ)oxDPgtl!$8r_t|IzGG!zQmRBFmHUdBf-xLl9OR~m^IGb{M4maQQNXsQeF|E*sp?K5W_9@M0;aVsFUpaT2F3IeLZepc|?r#FC^->b~d#<lW5b5qc*9R+?&s$I2wVB?RQQh^ACbg=SX)ueT^aX;*A2gJkYPClw#T7kXTz!8M#;}j!T_b^@pcE?t_9z=Uz{L(MmR=2u=0sQLWGV$o88AcUSxOj2x^QP#j71wh-|Fx!f3PLQgu(bp|u#cHW)VO&PWY6o~tx5Qe{qliuP2m=lLlB2+Vq%zA*VIgl{}|Bt=80s-V496Kv!76L#%_j*N6(W6_t0mFs*OL>jCj}{e0&`<p2$t!kh7scTyN}A`H`Q!<-!gKHA(3WN0%7S2;0-ixL6#gU-@C;PQOmcT4{@9*Ok|#_7wc><EfTQ|vbgrPza3>#{*@l;qA`*ub{h<v!^?I}<x^w9Fg&;f3r=iySfh6_VFUAT}3H7|M5?2I`eR}&!g<QZNt7|}%Bs%FZlo)Ndb7)z|r0>);#jnx@uH#j!w4S@<xSkke-e_K~dMYuCK%@^?4c4LW0yqwP{mJjoN$jCrwEf4ph~uB7wt|}B(M7d~dOio)+R=8?S;Aa)I%V(jR;?A!0)5*)Uh=nv?!VTx`Lm>C+iiPcd7>4DYh-dQ@I|zNIT<6gFro}}=vm<UZ?wkARQK}6rtm<Xn}svwM_(ldVa6Jc<1cD}y8=u#F&hMDJ@&`xqBn{9j8b~>ZR2&kQJ#evA#=38n>_E?c<b~sAWhgxVX}2id)^o;0Vq8G?Wk2d4PL(qxlJuL6J1ST8&9@2fX;vl`+{5gEwM%n?hmtJp&Jn;v0EXU+Y6ev;Wrt=7~Qy)TC{f0w(!~1)_Vjifi5VRSj4`NZrr!X0q*Ay16imYR~KC1O@OFB1$^$|rR9n!9`Z&vc;J}*sJKAsCG<D0$Z0Im!SSkKuupuH$POSLAVe9g8cxs-i-Fxj4DV{M$H{kF!~78TUY%5tVOu$9M2cq+xtAc-p%%Aqx+!_6)+5~#&g~-v{v@#U4NXtp(u;N~DcU>oCI$8mq_V|ZdNq|FB-rd6jbt<z)y;R#c%@w(D31g3gSweK+tKSpJdkAIB(Z47&lt5P!LbiGE;RrGcB-Bu`X2hRw<8LKk-QaR_!Cb@8T-~S!KP5w$J+Y}%w>GShDpI|QU+KGmM9UO?mhK+gCA*g4d@SliO`V!dOu|AY70bJ)9s=7v205l7&DV?9bt`Th<oiI4to7}#fU#fawvX084{!}mU|TXO0CGRTp6p~vY;>q5kJRoYqchbo(yg^syD#DLTKPl7=8tCk!UBrg`~_8E<z?@3eSk3yb6``%-@`MgQw{YDd?jsd4*>kPyvp+$j$byRcU458P5<5SH*f|g-3_jz{oS61`=uj=OD8~4)fXMD3{)z(ULQQL+>zta>xxBMVX@4T=G`@;{~a43>1?_NzLAgz)<e4zuasYWG2w(Y})H@-<5R_klCAna0e1avB~GABjH2L&R5i=_WuY9Jnm8c`aJQkBJ%t$q9D&BqlyDLnM9V*X{pIOEX1|#sP>86U1zABWY<P0yaKPuzrF}7gko~u5K|Qr45cFROnk*zUhNV^X>p7@0VE^1)rP558NxuhjvBg6JJq%x==iKC6<{hpq-H5r5c(hLTCx?kExaa+z%|^eHU>qP`42A=w2oV|8m)s!l*v6RAT<;;QDZeuDHGxp4DbqwQVls4xAUIBL2b@y^okvX&>%ak7_44%EF-FfjH-V{&b-b1;a048GqFC;2)<g~E(}?#ma!G-kg+nWNAsX)B2me^&E7fOaaO40@&d<45s;1#3jReXv)&sq<FDIG(dpvUA`KOGm)FcP-jw@3`A;cYf*G2g?8cV(5g&{_1_#)M-X+GKaxc2Nnv~5182pzx69Hvd_fp%KnJ?Rhi)nRX_jlK3i9`>}WQ(`MWYT2CF+idZ(2^Df<kf3swvc{=mT)$dB!&}PPI`!kej0ZxYd%Sp>Q~V~Sm`Tyxes`w0Fffh?mz{8yA?k=tq==aQMCv09jRS(BfABh;n_>Q1Kkpp8eoYNu>Lh6(}R=-z=p{fw0W9W;+MF)!IIQX<K`qClF%ObN~{jA5ewx{U@=Nu;0r*+@SQ}qDhJ}Xxb92_<U3&^371*|8630pwqCRIr#JN(iuGx;gB8Vi%duZCLw_^r=WM_I)6+f#lM3dnz7xAT*Af*_vm@kFoh-^k`?b?p%B+2bRg)CL)3F;&C6ZLpi(KKZL8&L7^NS|I{;v@LLT^yNZm)jT>$@}91&^;LczBSEe9G`}e4NS7-)52DdSVrAPA~xZ3^d#<2XWhGLM60Gh!>(VJz4N^t%%g1(c`C*U7$u;yru{-GUvf8s~y|>pipenN9jkNHcdGg0Z;ZRe_9XouE?k`S-Ts#lh%{*=L8OC<yA5$o2boy<Db3kT5(|7{h<t&;roX6tc*BG$J%MAt@G5?SIc9Vx$zguGejzDeHgZ=#h3YKAHQ1hNPKK+aD6ZRp*T<0szDmV;*(0966EgqILNV1_B@^Vc?w7oT1+~-K`=_3{n~^JLwEi}jB%s?`_*0zFfq<9cVT6fx6)SUI!4O7rR|_Cx1IAu*IP0lkXQD3X#Pts#7f2rww4WF4u1g=*8)=C(RTz$fx)swYOYQswJ4=PLeP}S_W-D_2<V*`wJ9?sk7sShzK+?17|5cxjUMDe3{T?PBzi0xk(?-OOIwC7;%hT;d(gfTHL7^EXdAn4iv=yIN;gB^Ju@={(Se6n8}LE%!&HS0Z~-`s%T7j?Q~R@Q<@BgB)V-R(-aR9SksF0W^l9f`H+(}{?U;=6F|(~hKqKw65!Yqe=p|Lc*Z=d7JRpG{-|rTW!<=Yzdv|MsdOI(aQ8s54US&@+x!TjYlJX4CUkWx?rI3FtXFD?qV8Mc)ctf#v|Fq&LSj#GHeZYTR_W0@arL3l2SVb=CIFZq5kRF}2dNwu1Na?y!rOoxB1XA^Qp>_u)<?)?{nKxz<DjMpK0hP9|?1w;%PXpz;)~~=^it0eGFeuj4)y;HKZE8xjs1xChamrKULOo9n5sT8}@YB(D_4#rKEmF<XxjH^vO>2}mtMvC1-sB)-D4r;TC&|xR$)Qv9%9}knQPkYEs7NfKdl5cypZ(P|8%ms1qVVot&T2RdSSA@>(5|JR`sE1z(<7&*R%0yPn&s$W>kqQ^T1(y1&gPJ^kT$gWoSkkN6AE4qC|pqUV1Y)LbHhgldI|oqXg1>LEN$|Qdp>*7o9NGAsAjSvne1w_<91{eA?bg!kpW?BYfy5M=fSC=z*ZwU3*GbU=_J{_d#>cwI=_j)eu8yY1;W<$7{oK<@$B3k+fsb|MCSdcJBkVzDxZQnY@b0-4yy3~ZZSkfu7Q>iT7qdEGn`o%=o5Nx(~gPM;@AS)XFEZdE!^=Lu~d`ayS;4EbwDy)t`YktVHD0D8LBQ$l#+aA)=3Km^^Z>i{+(^A*X8kUPono~K~umiz_O_n(*9ObLX1fFCYd!%jNdPDO*NZ^=`T?RWY-S~B?<&+WQmrCWPhv8*O&MAIo2hdvmGyqQ-Ic`M>IpLT4be!bOS!5CG8R=IVC^MoDsqaUaqZwNPgs4{mIW5&Py-ol?uxv15>9Uy$DoQq=~2z{>hvMk&Z?$7nLVe-anflkpht}X3doII@sE3MQSQ~?ab_IO!xRf|C4Ldpg{9{b_A41`7DY2w3qUTX+s&dE+ky@$^IljI*y*Xcerg5jU$Qn040rD401BL2P%g?phHvpQ0PiI`1iUr-w}9shtpCowd*lpiaSH@qD*N=oFfNd1Dng)BNXuhij0E(D7|^NcS!yr&u@s_BfoHlg>iGsIJDkA*CfzP-U_Er)Hz(T$lnPBQDq5_pFy7svwU9dd6>=2C%$UWi!xi*cp0ffb*xJKGa@^El-=~aWP&cKo&J`?Y$KonOaTL`kaQYF5OJFh00000DaALI3$}+B0M;jZy`=T#zZcs5ZlkBcMxpI@s0~V3fc#{Gg80~L5@k(pDU(c@$lkfh7O|35RZRsr4ygf|0et~If&7>RCgv%hAC?C&9w5;^sGS}Y)fBE}q~<lR87U2zW}?|ZK$#oDTpujfvSu_Vw47{uJj&Sv95z82b9WWEeE6ba*;O5cnoLF_JxT?syr*uKso2<X+o|m8a!<@0O^wWyHZU9S=cGL;5r-ob!Ay$7oQ`Os_X%Aab+5b3sS*5L3!;|Gv}xFBMGL8m5w4n)Z4$<F38OQ;*17FTk)W(uAf+(H`b>+CPB4AB+MI0ksq=%%z(g37%W#!#9F9lT^Pw$e=6W*gri3X)T^gL3S**3WbAo}XWnCx=BbH_+yjW{(Z#<TC*?2Y{4S>V-%v=dfqit+ZA5gPpE)?^cs!^obof8EI#6HhAdhj=GYSp@AV6(A_VHK=>FcKE*!FV<q?U~!>LcbU>C6w;WaQT}f^btL$7F||C%m4*Fn@y52H|E^kOy^0P9~odS-E`1K&|rfWf`inv9+bsmtz~tRadAMJmCeH!QF@ZmIx-ZEV}4wim4E}7O$Q4DIyPXMy`Hnmd@s(7&xk-OvmygV1@owMY~Y6bY2F|}DJy^-3rT?lM?p{!fr9Ob93MVF{AVV3<zn~a{z~Jo>`aM>+n{JO^XS?PBXXmBPNmf8NX{)*?YGP9wpcitoMK5N&|-Qhby%=0zyJf)LI4wM$wfNul0&497uMBL8pvwBB@ezReUd;NIHcuz8NJia0oJjkj-`pHoGjRTd{#>*x(;w1PFxqvv@Rf=o0kYoqea+U=cdP6D0Vw603()Nv?F3$iy)e+P|HNSo|a`<mhI<d>)CcTJ+k9_@7bJaD9|<hKCW_m#Zp2LC9Cg6&(-sf=ysIwu24R|5-ILW9;IaJgn+~<x+iO{-jW1~NlI=)(vDkP*&|6lNJ$}7^ZnZ4l>DVgqmI}uV?+XHM+gYR4Fq1~U0~naD;VYW#sLVY{&juny>L53g#Xf8!u7004HVXi%U0RD<m=g^OR3(O<*4L4+=w`^p+~<574qxOYdh7cA`=}Fm+eR-7*)~EDo1xB?5zX6KJk`ik%%IViZvSDP+bqq<zWNFgmfd+!IevjHb)Fw4TWZOP0Tg<jfXNV2Tz?_XGN5G;bvo3+0y+vD6gOjE<nNGxrALI!i@`iowuAuw2$vK*&N$Hj&yg25^|IfBK>`n)}(Pb`(g!oP(XAZp_aXKqDg=3za4Nt|Aw4njBXvql`%r1Z#%`IEd8^vaxn{4f9WA4@<%B7xx~H_xGsULwwr|aoX6sB@9o_kK6B39^_Y_h7(bu*4EyE#zdX?$H9^e3#=!(J_|x~!E?9sOA!JvN|12Gv*j5eQ`N6iX4J{`IQ#YX+xnE<b2ndaWa+1|_4x;_m{b4k&2@Hhazn>4s?S<pfox_p(yKY}%0SjOGYltSKXyyMqd>yTS?~-&0>%?k;X67-)!@w~=l$k;UFiU<ZArV}%8s$d`r!G>De(8=}M*b>(MGE)c3%_!e9i0Q$7xU-GR%8FMo2t=79iT6DhWH{Xx1|6Y6|GPF;`0pCl)Bd=3uR~gdL?^@@>G>k7l%HHZ=5<hTHm4d=s;L#^(O!JiUTsCvSU5NM}^RYpkEM)GkYc37PtGVb(tb)BDo}aq}PCErid~#Q8FQou8D`sg?&<~Pm)kpJ#AFIBTAi5?4Gb+iU<Mi$DAnK376>7Hh>lAf^qp^tjnyZDDOT<trl%O{1i<^Mbkbg0UCc`SeEsfP=lJ)sLj?j_<Eg#n&YbDMf*_g)!XpiX96k>@+F6Miw%0>a>uA}LsVm~OAw-=baLg<1OqYVIYz2_zJW9Va8pAAg5T+EpoDr7ZZ;Ig+x=u0Dl)}Mneaz2HuFQ)MG%tUpxH7Iq^H{vNYfNbA#qihkk;}OgaMXMPe?x;SgLk3Y8M7DD(nnZN>(KyzTba@+#Kg9jPa>hO%B9y{U@DYzW#OS%dIY>$=8b3bjibohzoxb4-r5A#frFa9{ggrH^+|BdM)XS<7<3(Yx0?t_vcc+&pHd{VR7+)em?3G%hmUuT*MEuvm~1I@(lSn%#C_YA1dYtkB|=)-P$PjNQ|#KP0ITRC{;d`P=La0<u1B%DpyG_$B9#UD>?g+qep~%q4lUldWUZW1amL|6c!>7h~wdSI3CWT98miK<bcPI2@!<L0te9m6^c_d0~rS>F{A(t5C{gE0GQgZ@>zNDfpxszHd<Ziy+*29)6SibA*qzg=vJ4Lv-P<S#}YF-7&I=6j%icRsoJOz=uH?A*0}fG4u&Eo$_GbhE!hcqQ1t@9%WJftC7MeJ64I=Ak_Y!qK&FT9Kf!)u)s{$!;3A;Gg5zM>=jtB8hqy^h;6EtrhG*_+zV_j2ILP%%2r^$|<ELk_NnUZa^&JwnzRPg`!M4h6NIO3Ue!eH|=|qzqozjyN8BX|0!U*Lv`ooi?=nSBezK4$uNf?|dg^FXKt!YjG6bH{NLc-}PoW4y%zwt?oOl@$jbHkhD`)5-PSMm!y!{n*e@BKRs;~q|cN!W_k5o$=gN{UuE3cqd>R^!+|W{L@^pQP_z$5g4(@qHeU;S?x<y4{^@T(AhDh3iQMSgz33D||7cju-OIO{;7_<z#ho0(`Cq%Vxy?gmMuS;fK>s6ab@TR1#7nUspH@0Ycsk6_*0}rS$!Rg|=nmN;N6<R<Y0J62w^=pMNyrF7rf)RyjUg3*N;-?p~(?OMiit8G?v14h}n)nvGn;f3==}E7;6%JzIV^%j`uhqjA&?E@=tWMlu%Bgc3M8Dg^X~PGk>L+a-2(cEU|vSc>QsE}-OKe{quY8nR1Sv@BZR?BQRt<R!XH1ZhTM{5*%E{Ur?40Xbzq20%s^K(wQ%(yI}GuSQZ05X6l}x=>^_N`4t(h9Oo0k|g<w0<VL+$7D-TCRE?2r&Gl#qUy>I@J|nH<1PvrU-Eb}&gR7+PpAL3HWT9HNtdnGm4&eQrOKuD?U3eP#CYi3sC8x}>Ywo#3CM7-3Z3s)L9{+oYgQmHlZ8NAsI6Mskrcu8PUdJ<R<|bQMmc)=3Zsz}I1eaRuwR+aBm)MgvtO4T1g?;}da<m3W~o0(fq~kD3S;>Me({ViJLU6@n522Z-=%9-sb@blZ`8B+(pwr{-~)+%Azq@Pm!p3+3lb)`PD4OBve?g)NE5<mMrciB6wHz9*R?M<KN=9^<3S)QsnRhd9mhjC%4uBT)b+AFK*J(h!bJ1>iDvj;*KT}xNmIJbvjHv01HYR@w!iP1*x@3~4|{zVE0iTMzYGEk3nkbw9ybY9jT}wv5e-lzPKx*$QGsnTA)0DZW|U`(qvQS#v2&RXR1cNn+O--x${docGI&>`h?PBqS579#HDFDvmXnLe2(~LY7f?>!A(tjf1#t(DDk_;!HcmOUiNZOFc1w#!!#wRhmZl$WAKUva7|D<-UQ{*t44w%V!JbXXzcf0=L=d||xdW@W3zjwcmO;TP)q?4m*3o@@Xs5f7RZ0C^`q607?6?m#th2-Wk(bF2=HNF0RMNu5ge)=oZD~%3?dFJGg3FzbSiQW&k11_9Yt4j1W7S9+7X_eI$j(A;VUSX?9Y24HAqn3u4#nKB{5l<sWUcRmc0I`Yv6s@mvU1%9A(AM_@2VR)w!Ih4%8*u3ntm>ncig^}n6~w3-xQLTh(QL6J;_1=Yc7Mu#0$25D04KLZAx&rGd3fpth65I3O(EY5r>JF6ZRhJP2=RD$t+!v{>=+5orr0<|EthTj%ndlwHD^D&{#<WNHR4t$%@#jO?WOc{;}bP*R|bC0qLP&9C9V(K`@=3rVN8&+OuK4%DaD9%U(C`6I!69?Lg}pzFY^326{B`fhh#XZAyl0{A|5ZyCWe>0vU8}8WZTaZrg+8OANuJYy~s~Wkorj-ZK=?VJl>Xoo(X>R+BACb;F7+y!!u-CM&{G3BSTN?Dz+yH=6ONV&flRC&wpJLAW(|dG~b&H9h$UAP`;cb?#n<KSA~C^~mD}4G?s<;zgPu{8d2xBGvD0Dl>hYblPt$_c8#y4+bpYTz*b?QbAV<NVDbDUB?YTvlzBeON=tm?bE<A{5hFb@xvp}8*vmiG;A&&M=)2Q2XwY~B<mGF7Dj?Nuor~gbvm)x^Om)HbzcC1{$L{97l972X(YNFur{DewfD=Jt{|H=hxL&B)cOq($t)jCc6*bsvM9iBrP&h@W}B;@tzBH|PcvP`h8;D|$4dOiU&@towTdcNQ2OjR-+EQ7svrVRB3gjz;h?VB+js1ik96t!Z)|?h-Ms%YB64N71lzp)3Fc+ocxNmCA6K_4eRJDU%Y376{3=fcQo>T;g-Dd$QfS-Y&AAdmz|6!VGtJKzCF(JF8aaH;m2ErRB9u#)_O}Rn5VbL}oF_x3+xGi}Nh4-%GVFZ0Nes6pma}>(j05X%4IL94d`h?Sp=@s2o0WTYL^(cyYf|6eA`(SRV{yKXP+P%|P^$Vzp~H>3oI$JBepcLZocZbr3;J+)6{Y~vBB!N2r}0a_B~gOrYsSWZfOCeS&9wA)M{ON8F1Ud<4n9j^tc!#qLS7kQ%G&u-OxrAT_$Of>XB5`tYv1uzpn{|MB3PMULHcD%R(G&%g>0386lB&t&^css+QN8b;X@Tb=!sJ6MCZ1%-KHF}%2bg7wlKS8S?CNRiu<u#li7a)@ui}gJt+K~H`cbnu188Ia4P$kdeWrR%%Z2YZu-w5K+%0R*=mdr5tFG|>P=3*6;cwJm?PKmd>~RH9+I0@fB6*8JfA9)3Yi{M-Nw->T2NpM<H~2F7tW?(T?&XOff;%jjpz-O)54sroGe_<g~DvitX+qy6gKa3n-P^^*G>1D&Dy@2ks{L!WqH9*m8FjJ$b#9Gv3_<V?0_%phdX;Tl;)j^utgIMWW9CeC&G<80JOD-hC4!dic0B$cFNv<Y|2mY-v3YNCSl|%hQ3L%t$JuKK2ny_QMO0W!!w$lp7#bF`i28^F+-sl5Sf<)h6<B7(|Jbg>TNU1xBffJsYqi*f^N~1{{pY5U`3>*eYDW7B!B3p&}*cPA)i)F7n@c&rkW96f*&7LA<*jvpKNT9;`)Kj8+IQBCkd+roZ*94)G2}c{CuyB4zlZ7xdv{M#_wmv8hxi9=7R<qVs|FAi`~iTG)mDcoCND4hw|f=ZtdzZ0KL8@J_rFbfsh*iljcu}SeR$+v3W;aS{ECF+8913sm5w(JmETln;OO9I~W@4bRm<>n&PFp9+Yd>04Qo67xHHHIHm)6mnIyvtog@2gzOGwrA3sgZrs8Qcsc0gqzL}2rd=m#ZB*s-F#{1ZYiYHMd*!AGB6_1iU#Y`v)%>yh;DE9XFk@PjCO)D6z&>8p#M5#OGL>eAMKU!AOjgo@gX-EL?F9Bx24PfDcvE02w!x6gRBd@I(R14SLp$Uf13HUJqA^ur|JN8cDcTV1hw<{yXXn&`&zQW{T1kmt-zjPMytG^m;Kjo`TkCbwv^agy$nJ22$|~6}RO@*J#_s<R$}56?>H9>uGZZaT0>mmVcd}XZd9JA~i+-u{5TZ$TbnNJ>c{7R5wt?%;ooln<J^&*i33oC?{KSP(V;J){QBm9#P_>f^B4VZdd@@DTNAKxZ#S4T?2sZVB8<RTGdU2i=*(_!0lnE4?bCS!L0cn50OL5UvVA9}%)B5{_39tmyx=0eI=V}kFb%f$QC6K7wug?6sc2}9#E#xk;9zmTzG%n^}@9<rcevly4%C~H{^Vj(KFi4KHqzH;keQc0}qV`G@N&sS*<1^uw)k8D-@DUfKFA%dZYpAD8&@9OzlXq6Va9UqVw|J0XCavL?&6^gY=W^qCu&oS(w~$!_mNw%FfI?;>8hEF&0b#Um20XB<Kqd_IaE!v2Su=V){bGt9Y6W7#W$`+<kuwoc#JaAQL@(nLNI>nfw2So5!`0(fQX>5EqWie#iwPm9B9`?AD_OZ%85l;Gn3y6dH((UD#QTrOT$P|D34INp&RRV%`G7+zULl|xh_Hu^`z7fdm7_PAsiB#QiAD)EQ>9Nznk&p4+KI1KnJI~DqF0jGIjNp&s*)iR7(cX}^=s@R3em3o16|9O2eu4hhYAT$F6+}P7}8a$k)5lgebe=w+^>&DgiWicJg_WUSIe3He9;rVz|i5-3s8fB-_IYVlk%Wc=$AFODL-ET>640tnz(~U5{Ys!V)X~A=bJzwaE^KWJM3tQ2&w?cZ)PoBsb*A59@{V7!KT%@=8dOmMldRDIw8C)mvg@ko)>G4$kXDCb^N&At{3&83CEuM4QMfoy)kIK?~053OLlAPv8RvlJXFS<eZcxZVB+moFC`4RQWB};IH!X#NQftcJ}LA_x4#M(nAJHdqe_nNV^Fz*L>LS9PWlv&e{n#Jz2>DpFsEV=BoGL-Z?qp4v?WYJ0(PhS0D1tsqzIj@3p#BzqVKRRVh%>h=~goWY5xz_%DhTci9p3;wcXi<^Ug52e3a?O<64hpVaW%;dCh7OmzvriI)#ZlH|ngf1C8HhnzMUpjvMdue{Ij23)?h#8S|?Sls<EyC6gT2s3Lg`P;5VWVgU|8#(PRM_aVHxHV`0TOk_FmPn&pio}9QzRl^0~!woojI=dI@&WCui>bv|%4$MyS9*l;5G=+S~OVdp`-s3ly4ZLnjf9b#giwMO+^pAN!5oqo3U-TCAzCEdlc=C9vB-jg`(_E4%p;KKF7nm<BX7--Y&`sifu84Lr+s4S|N#;-8pEFw)Ll#o-FAwg53F;!*;Z(MappIb)9QRg-qv=ucyIxwB7k}I#`)0MJ0@w!nI8o*uKy%@!W>Csok*=Dc88#;DarRCz4?EmYs>NVduk3|l6UOjB+@eMhA?dP*+GjxM2E^2*MlWm~@VxHh(?IO>?4Ei5;eC*afj@Fkg^;Y0t2QJ@Taxn=1O=a467l`8+?*}hu(iNKL{X|1+!BI?+3Z*!c7|T$P0<8>y5Q+jO8xYBoGzJ*FW2~wKzqCyjGzcu?R*rGPEC;SU!zBFd&=$zf_fM@5_F`(LhP*A$}^n<B&-7oCns3SE*mR3HyrD93n&BPa!|tX5b#KQ<)_ij^fCY=S1WObpAi?@CHdoh+{853#4bnx%$F<!OUZWhxKNa96nTO}p+h+@a6P@tGGG9$!~{-g!eCP>A)li0d*0~B2g*RNB?#zbl5f~Ul-o<;N`hGmAp~Za=y^Uhgp9CSW_vV)!&kybg0KuRVxqXvvZM^bM5&2~W~dvA+@$K1Q>PXW#xF&QeU0Z9km)g=C7B}ghwAdss5O?U%OmHArQ^|(x>We9Gojj)l(_xM2sebYiVMXFku)JfCbkeBQlIWy@iio`lcMkzi)m2d34T7#t1r<~Qo9!pFmkg>m_ut4rK+^=SoG>INUtvxP4Ux#gR0*7BdL^&@pl4aA3PiEEP!ZnfQ4_eRSA_<au(z?b(5O(t{dM*dS{-9WSp~YY)-l)az#9cDRjcyx-cr%ccB&>qLzs~A%F!o!81N|%7(LXMySxLKfLS}om5+Xc9vdTmLH2_{X@lcDUw$UOUED(QBi3ZELv71A3hY<UJ=r`y1Q^|yDizEtE~?{VYhkhn0RP3VdNYvN_COIJ!l%lxCRop+EqH@fwvYb3|=^}LC>~_VFqI=7(VrF8ID193>f9Sxk;p7ZAKC8h*#G7B-h^oju{xb*a2Gw`3Ve_lo`CFP9WuRJSjE6P~chrh8cO?eE4F$5;RZ>0o;uW+i-F(h@;vE0S89xkQNZ7*Wz1Lp2?=5UmAf{BY=cV9IVsfNcd2{7%*0Q2?+#2?Aq}VrIN$<Dyi5rC}^3ad?XVLFP26m$-=iv)F1JsB_o?P;{IlGg>n)~;j1ghHJNB}dd_PErnWm|ya<9yoOc2<kL8*CMdGlQpC%5)wP#0XyXGwXbb)O}xD7&uL2e4B0&opEjrwoXHZwyw4EwU9wfpwOi4~{wcBJ0`V6~b}2`>y5DY3&}vc7*}jDi=;kvs?sy-#LEJLjk?M5k`@Cj@iiEkkE$at!%N8gHZ=w<;-+S2^^Og^CkpHS&DJgIMEyLJoTMrnR};0DEm>fU5R{s$Ww$+3U`1Ua(SwR_Ko`bKnB^4CtfQ*t{LDH+Se(O$RX)z_|N{xs_vegM!LSULN$ekOZ$vSLuJ^*y{f84t^yb81ImUGxK1Zo8k-uk&|>BYF$nM)y>Qe5Avi1t)DM_%ETn${@D-x4$!BGJ!9zM1Sb9KFmX^3h5*C)_>q+pgwr;i>%!vE8)~EGoI!6uf6heqOhB!Jw=wcw`&7J40UiJTzpEl)3jk8lTyNYLPJCx2&yRx;B1pHE<V-Y*#*8aXIr+}bt^7@E8KP)e5<tGRoSb#Mmyjt<+;PC5WK0K{5`^Y=T=~O};J^F`SQ|%<>6O%Z_NrR2mt9_!OLM=uTQ&q;7w!0(&;5EN5%``V*?yx*ltz-sGZ`WX0J|+?16+^nDPCwQ;8fR?3>7ZdBNF*;psHOBT?}4Wg<Yi{?T?v^7X@acEiBeKVttF^jNzn6-oe5FX9*DBue$iw3hsGSx*;Rw?Rvx-#TDh@^_T$J6#;3i9zy{ty>eS)c*vdlE3Ma<@<3VFe#Q2HYowWuQ&yREm>u4$DRaKD96khnO_8{MYTe&l^*Z57a%H&Gm5-orpz_u=xT|1956UW>(Io8o7`ZM8;vXgd1MSnRj-7$oIb}PK@DqZ|CbmBG+vwO3r(L&q8y#E)_nfC3M7}kwm)0pn_w{^C`A=fa{cgwC#*NUEka)&khTAeNwy|@`g5rafhlJT^VbzzAwGU7Cc=iYt5yk<*HJ3<6Zf;yq`Ia082)2ao#P7oPO0b!DG6l(UW5Q5)#_Xt2KJH|=S<%cJ*Ztwq1MNpvo9x>LKV+B;%UP(vY=*0etOgyF?4THf?subG{)le)TA4Qk<RU)XLnE632mZcUL$jJf<FVT(<dQv5t4Kn8YnfpE(q5<R<xV{Ve?V)GuHC=OK!W$}XK$=kwOI2ShYwFUM9v=7A2#PwrYuJ;yaQ%Oz<dbW@xnmf{nlYt1S&l%;L&zQc-~Vz7nvN7Zp$0c1(*bi*7Pw!*tL?~HW3)Q8j(zgNUA%zSuAJ2mCanxWJsoWXENOipisvf+JSxFcxSTMw1Z+W{+S=RiNJfST3vS}^}`E+u<AADrctDl7X=(<giqq9k+LT*oAp82bpqZtoNNR+-uQQ!+JYRK0c%APCI$Rj!rvBEDO`JnIv1e5nV`F9uzIKvwbcx@)SyX!ml*~16EjbX!<=6;(B+fB6@Z;=842O?Tf&Xj+arqV22GSEHf^oJzDHlVeKa#7>xVKrI>5sUW43k=FFHt!Tg=;^!10-Sacg}C*3WaDV-rNLla>+$0vI5c|JL%()A;74Th|6)ny_rjYn~1M?mS72sqJTfV9EzN6wi|I?|g|LRb+v<H0F0dTRh{0j)`VlLii}Ai8Gmx3!-8zUE!WZRJoXEjAOy%WezGhd&I8HR}BcJ5DxWWHDOo%7s6qO-|eJ&bKtB_B&3BX&~s{n?bYVq`)xh&lZIfb3LW51G)r#}EQg-TRj#mFLxL{6Dm`8~tTZ=5#(#*8PwA5Xs1TR%4G9eCB{@!sg>p)KRFOKR@KzWSe&BSZQ#&nEqU8h8Xn{jcxn3_g%Nk+MZX}g^M_!Zf>Z>{p0Ao~FQzO-~6wg5l<igUCQ0m@llOAE!z&ymrRz+}Vh2*|-k?Q?+r|EM(VYK?Js6~yGI^vxQv6?^?l@%Wly=B;(>fa>L&)In0X%CO*;Xplc^8p#BIYLl)8W%!D`SUUy*H8o>a(jW*y#Z(~UmKJ*Ok&gYtJ_*k3Q_{+PEeo*Y<Vk`M==ZYwS}GXJ^f780if$j)bURO`nP18vIn>RO7fn)HYKlR?YR_2v=9A3Qt96=n<KW}1SHjgC*#vDzpF&gEfgKu`PU0Xiq78ukzYm>%F!1TFC6kC{+`a%cCTn^bznb=)<M3@>_AmXUqutT0hKv2@C%Q?s3(|IUTEoJ`bkrmirIRB$In9O(17xchp+HDn5VRdlhX0Uf+&UD8V?%B89Ei5pm7&=FOf3i_YQ|mCo5fPkrQM>@<SpM&Md_<h>T}g3wD%Sz@9@ifNNb1tQ0}CxVLX2QYfN56r225hwv(}p>|tO*(<{VrRyWb)oENY+H@6|gqW!?CSebl1E4l29b=p}%Ho@pOPx|zgv~IC2ey5<35PgI6@uMhPX`+-n8vt2G+G&5-lJH|c1u@Cw~b;>Vm~&o|8WZ1g${1TpuP$-1xHs>DSnh_%|gO_bMG2;w?RF<4XE5EKq{7DS5Ix*bJ<J=XpK$r2{2$#*6tD-3hI}E^jdT1WB0643>!<xUnH<|V2X-w(4I4IR%<@udf*G$&CGwDdP}{tYu;{&;06?t<)E^^`R0uOL=evrQ5F-nig4&;ekacputz+nHG@mzxecRPyQfpDN9Qqe)VvkL^E&)CDO3o5{~Yz2eBK~~TMbKQEEIO_7JIy9((o)O9)4`bmMX{lZnK3k%V`P5d&jp}V#j&AZ+KXjz!Fd~z+<VgmHR;G5|+^TA6Ma;U=~AGQX?se)}Gnp>YJwa0)QrF|D5Ypx|5fl<ve71*R#`f$uP+_6ow}XD9n~^!|?O%r%~lPy&VeQw#<;}ilSwyMBkPQ8_nLjUd9ea%TJ~o{wGbE9g6hW;ANRP<vpYJ3VD`xHQd}UchcS>NT>hIH>>?8ZJc?lXUCJ2D1>uL2O(USgm(%8Y<MVbJ>=sZpTO;g6i>|NXwo>eF-1KBez3i>;L)LTs~q>4_oEA)=5q&O{V?m?g}{00XvwTVsozQmj2oHIi_!r;AZg+j3+<cWW=755k79s1BeJO5<#N<j%e|B~m5rdNrF;0bI-y_$`LHBaqLML+-;R>+1ga^EB9D+A3Ry_x(jHB5N3lP~{XLXEClPC<H_nsjviQlec@S3&3-)j|4h=@#^Gp)k51E@;dzQnCl<#ht5d3>)>76ez`r5=eux-eYa20F-E2=0=PK|)Vf6-2?5dyDMB&6eVuN>*5<8+o{l(~eS`4uGr$pXy6O5Zs?=>&f3H_XOIbM%WNTI6EGW~ysPV}npCBR)K{rT`#kT>=QE7u384o54jC71#_B8UrN;I6qFVvdA1K9XcA;nS+)DOO)J2l<l<}JexDMhUP`*mCkLtnGQc5wi(piXik9@if_xn3sZlXWOnJ-Vvd;&7j4%leLr=w&6&UEl$N^RBGY1EnoP2_@Z(aQ)@BY<@&tns6;9YEe`2^cIW!vU9z?j#5eUb0X)@c}hxCVVH5bAzc8GDnIUGyL;qe`CrW@ei$c~ed_(&1VMd>tr*r+33)nzzWZ=HCQ0|%hesUFWR4*tJ!@>NA)zJ7d1^p0VJhI&^}rb6NH!hr+%BIYxFcpRLR1yMBb>nKV}5M2HMFFCkaqMUPZ_rdMkdWq`cc4a21%p^NBy-tP`XCg$Q<NBNWQ^z@?Doi2z{*GkCgBfD+J~9sC_#cOf(7Ku0H?X0{`K!{riO}xm=SkmBnG$<SXkcB8(rNq^IwH4X?OBVwubGosxFX7L8}f&<x;iEaFPMWAd|W?46Yst`_fApVAP^*ho{DZ1ps%qSWuy__A4qychD;(#-&Fy_1SpGEYQ3F}Ib8L#MS&nDl3cQ&$b+pQ%NBGJUIA0n3(zNzwda@;MxqcCF*+@9r@yV1bT0eTeDf9>XX5xCwnr!0Lf+=V>f=auP-54%?xA{RwudQD>&B->yviJ`<;GIMOLLoDf+{Xx3?s)q*r~gssYz^zEFOZBNtrmTmATXu5!$TQ3F3@n$NpR43~`F13-Y%{_nKAj8p~5gTBURmP^sj|j0c;nK$=@(M46VCuU;d}%$=rx8&C*^d*)*{q%nPW>Bla>&<m+F=@MU^y$-o}B2!F_r)DCGoMWrH1yZmA+#=zt-FRfShXGdRnNUB=_!Kq<IB;?88kk62oqN^^d1VeLvcap4AMt}yaH5sl0>MXE+4z1u>WUYQ=c2DzOFRwSYzXz4Xk0Uk@5!nil>V{961JnS%ezQ|L!S{tW8v<sO7ZK#Ps1eOOMS`uh+M=EGYixr7w@!=1E3rYI@tRQm$9-OEjx4mFkpWlr6V4i#}DS=19IpHXvqu*Ak){|`U6_E2Gos<ekt=I)X!}zPHp(=!r4Gt%#$$Vq*iUFK55?)V)XdIe(%v+hgQP|ns$wk<V3u4AeBC`rJL<Y5HInG3tf7iNc!fV1Q1^*(7=~+Jvl?aI4cFvCnO~RO_1`!Z)%*{dWraul%rm2GC5c_<q+eupBINyUMNTszWze<E>OrSNHf?dj0e}_)hCxO5+)yaJ1U%*^KetLMoktrg63MW;n;QCI6nK3F;E%1HW9r569W2*p?s#ZfbQF`<k7<Hx)~k9eyv5O;ZDMm4SM6avOUE>G`vug(W&uG(OcbR7_LzZGHA)M-BqAmaX50X%?spF=i*jC5R+4jnB%0KPu+puX4x&uV~LS;s<H<%`FJ~2L)<TK>S2YOk{sFccLA<tHa3I6vTbR`8mON-5|=U+o=h`f)v}u<_<H)VexdcR%GT*Rt*1<Vdlxrg%jhXN1-d+mluFEf=4THwX%R$0o-VCl&HzU2v#4iTD@WaLc=lcr8a2}59;E5WIy^nNWT|_19UA3LDy_10_ZbSs5mBLckm)mqBhm`6EV0c#(>Os$7Mwcr4UM?j@B~-d)U|<8iHu&jcOSXczGa6w)Xe|N2%RLlafpf=RkRUdj!T<=^}tK?$upiHh4VW05=eSwk`Y_j+5#l8QOO|&ApflDI`i~nqN5ihdvoY5W}X#c%RRBoH&P2iZI>iuWMQl-+!d~Cvl$+;2<*B%<@=bk9c}<>Z&bTwU-wNG*d)AbU%JtiygG!I;B-JfNF48AI0N%9JR?<2ggl*NV$A$4-jb;IZMeTj>!X^2Ls#d$@5$))AYU&n5^<q^ddf;39e<>kj&Kx7osd?^V}*!R|L{@%Igwft78Vo%VEaVJ6X(!TV{22ju$JZoSO^{;EtRbi?Lnec6fsvZd1fMOP#PDq;8AlYN^=#jVhxfQXqDHTJZD81n=!;(c4JtC1a!XVmq7R4Av^U%1H(CO<K-C11%Yk9FvEXfMK|K71R<O>e!nYxj;n?v0Gq=Rh2PZiVXx$n+yp7k;2l(8L-Qk&@OTOClsPdmsKu_J*=N)7+<i9I&?LzGcD`Af>=p)U#se8Oo#$h8F9}>zj*D%>k+v)xL8?)}qZqymRB64-Lg?5iU#xOo@~!fKFX_bzDFqJ9>uOSWrZRZ}ow`!jt>Fu8>4~Y@DuP^ad~-J^=L)O~=EwnrO)2H<zP5A7rXbx|&!ISF63oPiyqF-Y<RraDoEyWU-U3u&`~)i#u%Sa-!$DJ?6#egJDznIo0YN}x>zHt4(O-(~3BX>SGg==Lsd<Vu4az)<4()oVU^Gfje|fYov~AZS?3o_xz4*ID(mk7#k!y0!BbB-AAmp?h$YyR!ZzplhgMg_=a$5y>nSlAvR)hgJ4$km)-ApKqRT4Va*%zJG3S2JqIvOO#bHLL_2J-E`<`<KP*rZ@AktwxIoAqb|S>a}&gs#4AP7Ua@aW}$^x)AMdXn-dYrH(A$vMBohJV|Zw9h@JdPRJ}BRL^Wv3{LzL#IiWVz#&6Q8BoBv_xUBIe{fGon;gV|8qCh<hkoDA&XR?vDt7N=VXo{^rQm-ofpCg4%iu;!`1TwmHZem}*gF^9HpEi;)wcQTJvNXxYMT?}vRj@Teiyz%toRaK-EtIx$y0~7@od<xpMa~(g*Fz;mbFCvc-A|~frh+N5pDQBJ=Sz3PtyeA6Vs`6k3hB|eaYYY*s$u|yRp=`(YJjfGDmd>ps<OJ7O;mGf&c>~iv3-$gl_%qz@?Y2)QHJ$sT5D}@hM@*jP&l{EZU1{q~0?8E9==c4_Kvd96>>m7_1^o2ClE-6(b|##is_~0LFKiD%ki0!7qwZ4x;3+@dVAZ?Kx}VWZ>P3s2@-~3Y{o^0fJI0Ck8%sNQo^tjM5N?J7IJe*eGyr_|hEW2yg&3y&YX$0I=YIG@mZrMOg)e3aKr2N4<n!kA@*Xu1g3MG1G36M<GMKkMXfeo)jp`(j1^+2~K>Fw{Z1+z+jD<Ro9yXXV0?`D7MuL9vR(c365&scDkB?`X8-&mf#x+Kkm-C?X@zL{eUq-Lf5y1(%iHD9>LdSX`HLm9`e187Aqwb5n{`s!Xlj@c<N(yv+_vjfNu@_#<E{OvyDD~-&MW$kP@7+yETYB-I-r{6RdQE)uMB1$&$xjI%UdeYgkb<y}8fmmWc$_oR;S@TCXq8%7JhI5<)ZYRu571kfcS#k}n=%hnY7X?i3e${%<i__j*+lRAiTQ60L7&SP+CX#@IJgbzpds?4IGcWkJoBbQ}(KA4u|90DK_K^@YS~f{CHwgk(64bqhiw7Rx9jXLWIl2wM~uurmZ>BYunlaqAF#b(v5ZZz2mB&Cg#bOi^I0b=Yif#`8xx!MCQFMBc7>sBIU0q#69kTE&Y4rOpX~M;i@tPkR0g2P{a$UHwM{NR*kFYCSBRL`!f8xGkiZg$fNw6$hc?J6?)}8Rgg@R-Opzt{@zFG_cjwGD~p@hZT)k8Ge+!A{9+h0-1nl!90}&Caq#|Z8j%{)Wnhyy#foLv5#@nLvO~_4vuSR%q;XLD52^XCXQfm(yO@g2`fwKXP{y}bbvtLEu?olxUc!m(=-+U%eo>N%7oj>U6Pe;&`FUYFVJ_OdEh*84Y)hM>4Md;Vi>Ur{reYPW<k&KBHS=&q77V)XufN|jRS6$<9%Sh6P<;C-^~Ic_hizFa>_a`RWE*(Lru=n1qffP){Ha*3SCP6D6=qCV!P$a8n<RPgX+{EY7+0v@}e{lvT+zIuy*uTB_o<*TbYp;=6A$mB(mkA?JDif-O5QaB<Oe@2;2c;ElB%S(@-BGcN4{ue6WqRz7a9K5(FOZ_vWRCzT|1FpaqbnX`f#pI6_*}pwtWoN*U*_6+36lm`TLmMf3hEy%IVEi?_h!Z7c&;2srDgTWO;9{oKkQ10^*AN=TS!9b)f-mqvrF?^6G0#?48Z=pmX63x00xS<jT`m;^Hz1^+b!eeDKC_0$Wg{k*Z`^f1s1YZLG=(4}{#KL<xS;V%YNs(a?2XUf=H?2T)hf_Ox;ft&umBZuiLf&vhc>17l#!QlAFoKf#Uk8)+Q_yd8sxw-}lu4QlmgIxZRLi(tRjK|)x$3ZaX-LUkKP`ERgkV-8qTSEn&Bwv9NGoTX-fg;dD<#F@f1LBK8tu|NZQ3sbop_U95qQiLrx<y%U5S!wB0n<d+MafvWy~d|q(f@`qRS1wGMNv<UNJOu9kCqPE64Qkcvbo$AW!8OrlD~U|KMeZSgfa#^XKy*(Y-Tjp2(u)hbU5X~wYT3S2+$b=vY7G<s-Tx+0WA67ot9ZcUQxqI&9Hd|x-t^gh^ZfTEIguLEheAs1?J=O^WXlmyN+JVX9PWpi}jgAtGq=r7G5SF5|;p&AK8qTaSK4>%@ovKfRwKH?EBw`sI*h!vTV3?=|Wj(L8kTV*qXRnLN?Sts7YJ=p7MrNw|)eNUf4?9a4XC8HlTPU<AOO8k2}1O@fwHaWr29KDzz_m)wrKSqHsyqyDD8@3`N(pkrx7yRNg3OY$1KT8jLczvVlPmSN2Hm#+aTXm6D1XH+EiY)a@;6m~4(0SES1TPHV`uFx+M+IClhfsgN%ILP05E*Oj@4QJF<%4$hB-RrE2c-|9zH-><`7#hHQCfM#q21Hui9;`NOit)fVNglS2US$I)VWr?We5cHKl=97|FrA3hovxVgbo0cKBo~BcYyGF*gKk)&5Hc%c#J}Wde>udWvB5K2lcQjYgCU}JGz0Lq{Al=*pM?AA0b#^MYC^D|3CfUpDJ;Jrodv<}gq*k_JU$%4J+V(8m7afHA1<(1xOsu=)@}+I)Ax)9usDjZ6JVrjzNJhr1%pc2N#d(nmMOrY3zc_enDXbPXbn|O*z#Z{T6tn{xXv~VTjChgU%7qybDU^^#IG=vuK_Vf<>9lg3ho~MO8p9^0N%X2r>_kB|obl#_ft)C<1<thNi5c}shmlgw=|WN;?df_s*_BDYz?5>l5RC}w{EBQeia|a)8M~w=OS^dWx~Z`){}Egm;iwd(5PD(;IbeTu1lZ?HruLjuS4W~<V<0;3YUD-(1y2FfEfOHc6;{&pRjA8|G!YSGJ<g_&PMcwnHV>|8Uo{4U34F0=XO)wDV)77>Wgz6sVi!%4$_elD!J>~AdCRA5Tx>YWqJkGkIRJ<!TKXa|9}!ssaa&3tSt7O{f2W5qd$i@!C%SqM&xxCevv`8i$0h3B$=e4iEp3DoDIx-|>;HrlbC*L;k0>#nD7hTKZUW7SV2>{IT>%u5V(HnO-Gy)vDMK36M@3g%_L0hdlE+OCBdV0tT}RmKnS_@ftu&#@N<SkBdrGuxCG{W;8-~x_unIFu<tNED&Rip+`(&D9VOPobpCV`#h;=*b3O*oZtcQ>7IOA7kawyD_e;^OktqIuxs#QaSF=-slq8y6_l1HW>3`<H@aZ{};xyo^j#!#};wk1FHq=@qMipn!luL8SAG~pM47H_Bm8TrL+iC!|2Aze<{LOFLyhGuHqT>?poP@a2iQE)iTEDuu!ciHMTWjCnl6#{;4jP%!fdz$p%oL<tKrPKy-`eob=mkvLw+{zacoGz?6hy=n$f>rJ7B$MRynH8x?S<48`d2EQC<nWVtz1<+qLR2}w@swD*oas*$+opTH0SS?c2F;mAg$uYZr0kVQs^_(KpOoNevVNmfa({wcBk!BOlAQ;5%_rLiVsVr-bh5tAVP@N3d?Ox9?}o#~h8}iA47({t6^OCSIPb|b>_QfhDwk*rOX4n0;Z82_yr3p1@z>j97PHAuC`jt^7e&X<T^CY!zu6z$1gd~w6Tq{;*^CHGp@9M;u{0ftoYJ|1=j0IVeOh7efiNSTkCV}v2c;l#aswu6_3)m~Zx&MkfKC&&CPV7+y#+C)HNm2}boeVtL3aW%=?&c0K<Ju?%`rffCKLt;g|BDaYOk2FOD7u>Ym?kBt;q-FGN%5CPPy`nrwb`B8p~|)amR^*BPUpxU-+Au^Xh7WMj{Fr<9|iO%Iv=!8S$~VIkO2Rdsz<SPyiU1G*Yv97R^Aagv02Ejx}{o_?anV<Q3||GCdlFUcIxhQI27yR-*tfG3H%vpej}^FZlatE<kLdE0%a-e8C?5U}`ES?0;uaxWsq-kvYj1Sg!J~mxku#kfP9NC`ve)9}Eq{xGQAZ)WZVXeMaq0Gg7ZZ(!g^P2_8b1cp48M&?6{>FIiMPSzz8CWY9#<I+=KYWS5hmLzwD@J{H+x>qPUvBEr;*P=bP@3<Rdhm6>}GuAn4Z3D1)C`naBu3ZLW+gW#{)Cvmt9g0O^>@s5WIa3ZR53RL10r0|%-VRmkhx)?Z_5TF6i4kTAc01vP^ctp|^jmv|>LXjy%?8F)WQ5zy&Ueo6F?`6NF-q`rNtD{ijOVd~);k8#z-~>d;F_rZ8e;y-2yVuEe+(%-Ktn3@K=#akj4EXdXEy!E&5Vclh((^VVQOt==e)7EJFkJ?5N~P9?P*ePUuV@JxTj8eJ1%8%$$g2vlQ1MWvr@i!t89C7AX`&fRQ0`y2ltec?F>}D%h08M{4gwOCjKf%qdT2iT##qRYzE|a6K!jEjmRmpV=m6-#VGe8{Foid*7Yiw~GDddL+e^PjC|v#%do0&O8;UCQL^L*S+sjcctd(Av)It|PJKFuFtw~Y<3i0XS^#z{CPqDLQ)$nlyX;Q)u+4JF5(h`XCkSHbHhSKv$BLMs9HMr}Ij+j`p@c8VFCnr6Kb{iyZmX17P&FMhP0Q@eQqVE<$4XyF4P10`gzbA|_NVBo{gkD3C2J&kHzptbE6{lAmnWnfw#4Xfo|9Nd4WMhDo*#jvP*7v^Z=lGoxiK8SBk0R#BW})HI5@oWTenwUHVu?D7*kACKIt32D(Sh}G!5K_a76aTbU11=!<xcmLqW>yckwThhPE}uQ7ec=>pB?1IXQBr6kYVs<{k*6OfciF*aW#*N6?|_Pw3x(Vrb$1qI%pIL`=9y!PSu*5fk(ZwpvBgXtY}RrEK6wga^MLVi?3})x_idR?gFsv62Yfe@}g%Fx7V<?fC8%jY<K8n#>;pBs)VM9dmTuK!f3-ufiwn!JbYQmm0J8~<?Ef+Z&J8`^%V=5!1{%N>A^ANeHJh9%&(OR5o=J{l&;&{N^KX}xNAXIC*<OEN$}wfj<-0k=Q?T(IRp2R9V~;eRw4lnV*1!9i6*oOzAn@;*I-uO8EM--lAXIV1%$#ChKA@;niD4P<6G|9gQ_cT2}>8YJA<4{lcnIUy+6AobX`gxbc&f)lBlT7vbg%N2;~dY;qaT1ubCtQb-*c)<RM`aNpNmiC5#GWQUEFwj0VPwgTU}1n!zUmCx@KX?N!1uLyrEzpwhC+QMkJ#lZzS&;;6ODz;*cb$SWH^F^H3m_+WLqTB)X7U3fVBkkvL#S>a?iX!OA=jqjc<b9_?gFznhNmnn%plZ>(adhCl;3Wwbn;Y0#9-)BRCKyW9hl-!iVIxl%)J*HAt2Ifp7-eo(J-`j1221mumYL9Tgmkwk)zLibd+<y{L29kZlKzq29m~Mi!{XWLc1L?tMO+>%Zjx1kO)BuxznO{TAX<d{8^j6jmWl|76feP)~%XH}rya>yAG0hcJalwM(Zxk11))IZv><^4w9+|8gkMu7}Q9zF{(=BV0WJ)ua6ZSNu(CBD5a|?)cFyfXW8D%Hgj<30e!E17Ev3}}XU9spw8{iO^TZ)bz!_EX~w_duq_a%5)C!X=?T}llz=2Q|SKjbKbE3s0`;6f)Ex%5LyMVE`y8L_1t=;A!7^k>BXSG+C_NpLlf&0BHY=KkL`mN)WY*dp_HCEJQ9MuxxZyRqye2T#{y<PIZ_bsR~CbHoVo5#(Z9iIZtF5V^9n1Mjxq+7_Z5CM@M4)y2p6SDl`*A+Eu#IDb0s#-~ZtvW+;Qj18(h+nd+_-hya5MfI#JX6?o7q9aN|#hu@#f`6EBJ;Am}G)aG5(Mj)!m%zUI?Rcf$6|bov-C+^5tcCi<JZBH*sVAeVy8__OtPQU)jZfy#uv7P-h%p*hC7tgSpV{;B55Js|OXF$wzcn&JE7APC7SC<shHBLp6WdeksgF*4sF+hdAZSuoFRm_{xg+wbEkQ-dBKsan@ZC4Y8;xFKvwl^ZZ*o2hdZjYT;E%FP9+zy`LOK>3X|OGF4^4g|9!Ty&?*UZ%B^E4aY%M<RI6(inc&FM>|Gl9RNN4$gXZfCl&ME>WsVK!&o5O<h@&7Ii8h-;^ik(Hpx|T18zxfc>hEfxn?QK1koh8QNR9>boHstZzR1h7+-L?{`=ugqISFN4|LB{142kEM68^*V3RrOBDmF0FZQ!90Z!hr&P8m7irbE$vMK;N+VmLhh+5)g+~C{-dyrtn<+v#er{qYaLQD$6P9cnSJ`yns)}OEy4k)X7X!Gl-(;D(G#&A<N)`gAxFwmzA@%biVbR$|x<ey-GXzYZ8(_>|>mY6StFh0p^ikw#k)Y1hP>bDC~Rr{rnab2@w6{tiF6G+T<w4Rd>Nno2sL%mo5gB#`Oa-t_4>XS5Y~$0}|It&qrKq45Sxa5e2UGp(g>??MDQW!?GI9Y~=x=%YyK8Z9RhGfX5@^SC7dfn<%KDJ-_=*E^7rU_cCFYJm_!W#Uz6%kKhzf(P<>r;?INA=#-+3d}kO#Uc+4G;e^EF>~|a13;qS4ng!h_OGrt|?C^}(eRMdFCMIC-7Q+9ykkZ>c<V*BZ0HjwFZ}=6alSsstq8X0;KTvlqigCPKoVJSxrr6fi8$97DL0S143|au?T`4A+o8N1dMtXL_;lBl-k-KUTP>M}4HIr-vf=Un3N&a_J3z5#ly{HD6FA<9ok3PWA{k)nB_R(os5=hwk)kmRSqG;7le{`F(VZB6?uZm{=6qEpEfgyDMF|$1_&XYg{kcckk?MiNB_PY#VQs78+onk?L-%T4TVtz@0w(1!c;lH&-!2N`}P?3yosC=O!b_6~ZV<Ge5##>0-R7Xo-W7Gnrd#tYCnLxXs+VdcfVseS%k+8sO$RSqGGV`PX-x*?kO(i$|Xc~V2awNgHTUrYl;8mcJQzw>Mk*8Nz3e3^QUHoZ=n3|lN?{uCMw#nf|k{lZPb`^Cyo#A|%c4Ss+0+4rjAHJQ=HK5Qt<r?&GP1PnB{U7iOOq$S6-}WK8Y4%gdPffndiUJl7H>MGnwCb>)1cu*;u=(u8mZ~!)JHCsAW)4Vxckt>raRLF02;tK40=k|gEP6a1O=<JHgQ4gWZ<RhBqQ`}LuVJGIu@^rbTrA$5C1Uty<`6DpeqjRi`-BxQ>@6!9sLE|EBHqXNqiT{T@xIb$`%t7}+M{cPS=|29ya;C2mBg)iBzFXkxKI~Q{8PyT9;%CBnl}7-oTK>j%|ABKyUUMLh$ih2W&U_?`+t1T1eWElLTXlI32Ys8xo<}c5f}ht0cr#RVKq`1qsu`RiL5V1ZU1boQ*fVTk<e-8X0eOY?<6NvL90#!H8h&#HBy9m<`IxHU{;5af^NkQf*3q5iX<Oovh5Ro|Dj1C5Rb6x8_I&MFDVlO2(zH&18WhD+&Voj!T5cH8GtdwZ_Dyn@xX&D+J>*hIeJ$cE9G9kFEK)_M6f7J!zIav)|)+Ckm*<bWbD`RL+{X@nNe(uF3k)DU~940P@!v#PS6lCX@VR1!`L1LYTxin*C~~nc$ocDKa9ZAO$<dn(4E4%kJoNr2bUSlr<G5fbg<qCSPnZx-0FA+Hvh*u+-gBlRU#_PM#XKgB$0Y>`O|`uKlabUkO`-<0|0M?qBc+=Ye~ZWeS;Dz?=wr-Ud)#NS_8VbHnto7_Q^4T67}$ppbc-paYPcltW~tm^{U?pkF_FmRszKq35ztbM{wnouTWof8y8K4`10=297C+6g(wk^Ukj-zYq?o3muT)*2X7B5l3TJ;cVRMeJaZ~E_u6Ow1}oENoup(3NbNhAvX%@}_d_T5e`K}YuHF$|QwN3N`iYOQm3=1``TPA=j%l}J7f(A7z!d5i>?|;1Ku3?LP6DS3bBN{!uVBGt$Uo&YO4*IoL2bF}L;7iy+jbuY+|2{G>}K>ZUx=uU=6`Z{EWRPc>saVi<Uk85LersgMDeh6>y$&<F4GkjmO2$%=x5k7zAvNUIvgfBQ+30|A34VEHXX?0=tq{;G_)*+`YpA9d-Cf+-UUwN?CTlOzmnUVRsdPkTr@Mj+vaPJBNJi+Tcp%NL*XE`JHI$Pez&?XY+@;{et|WSv;A=Ws9Wwe5Kncsg1>^G&%-hlg)=?{t5>iEy}bLlCvJ5MbBfy~T@&aG;Dvt)8=^2hdg$RU_5uvCYwu#Gkr#6=1wNQI>$_-~UL>?-xD_okQ<$?Ph}tr!=gyKRe27-lMe!Z<^w5NxxU!|gg%B+KQcsI<ZJ`wcI1KFk9Mq`zR}EVeTrD$#!E~k6AVEZwG5Bhg+er-X;P~8ZC`ZE5!lVKGZFjhCIn1bVr7TkTSAYWiF=Pn?@w%W}I3bgy_D6?5`D=4Wtl?AAz<EIXhfGcRoS@%p+S#<-Z()=WytfOd(AaAjKcwUFv)#nHI%B|K5Ku55MbRcCmy9{|r!{mK+77-RJd0Tkmy*-HCJDO%Vkp&Vqi)WB%y?nS4Gpnzc^k3lCVypt(S1)EmrPgKj<nYs-kgk9qTkHFINgEA%-$)Y0CNWCp?@0!O)r^y*|dn6TV}mr@H{3N`~LLuRcsD0?VUpFg!j&Ia4sT-Hc<l}9ZTxw8;JBPBF2lt2>CW}=C~2A?BF18U}(%x!}G&Zr4MDR-u%@+cp3nuJ8{xj{NVV6epx^Z2#57T8R7LyJR8uD4JF{8>0>g9f9Q6-0Jyt0fb4%|PvZ8*N=)Go0ZQz?Mkq15g%TmN7Qqp>zCSOOj@YA19kF_A8kFezga(c~4EFUikJwO~9)Fmt>963YL4*V!e~f+&W|pgYaw^HMJ3BY?;Xr3O>~S^43Og=L;_rWnq5rNTa`$y04UC1+OJi4#)|TJCc6N9;`HHnsY8secFkfg?aAvw-qZb;b1~L3Z27c+A@TzuoBOA0*_ZG3Wc!$R@sI4p>uSFO&-A|(X5nBkkGkfsEoZIxlw<`mZh0uVr=hA{ls3$ujluDXvHl>1$5j9`wNNlFc7Gw)OlSQd#1lY+@B2p3qhi#E>mA~K1n276-E}}-xZk0!6SOw$z<xg^=tgO%=;EAfrV;^!&6pV@om>H~dl%RVm38h0h4WW`&!+lypm1z_S`$$1M?LP;s;<G7mY2PZ(v{W5XE=bKv0=VdE_q4q`<4D{&m3xpAxNj66`SXOi^yDaCDx(ktZ9=~-J%!Us&zm+PJA$QT_Zunlpmmph_Y+wBsGW8fjc0I=EMxsyLtRs9zpn+~ZOn04TcHENCd#6`aa7OccP}WFlmA}D0ZpVz=`SX<=W~>jBoIi18tkU%&}G`*9Kx;g{KN3c2_EE^J*-``LM5@xfFh(K4h<Emk#710hisG5MhIk>7{81<&ViL~OQEgg{Zt5C<MT#oN|qRUqe~lP9|_af=K7Z4YhVtUO=I+XUw0-Vs@nC21|V9QDy4qNO2Mh<<=S<=R~08~)7N$u`hb|2K{lAuNVne~2OzN!2jt3DhTtkf!YlhnEhmFJsm~;HHnmmWT_cHvGG)?;E1%FigB4CIxv1-iGzL``n2>)sYB)K?9a0+~JIlFW)LFbq6vB!BhPiT2hLM4q5JHEi%-W*;fPm+!?J56{^V%#^6^hGcgk<>hnG3}yeX-VnzE8zKeuGYPL{WC+u1FuVKnu!O3G<7!dX2dfa*JfvDkkBGQ8BFl`i0XXW3#dDsDrQd{>#3{O)`b9y9y(>I0sh%;}8I>a$^Ff=MjvDYuYE}*Ns4fI|tu@(lepXiERM~FY$El3NFVaGOTiJjIs+Ia4B`n{K!$?ui)f@#)8NaZVy4;Dc=069k~sa2gZXD_xjSmAHc)J{VI1C!S5&q4i-g%wq1vmCuL=b(b+l0c*7=s_(-AM9qOc)aH$_OPUDX;l!!Nw6exx6V(=hrd=41ts==y(@G3nOD506cz+r|Vx|^slYqqChQw_7A8=~hk%q!h|gG8F822gQe?Jg&%SM%8rQL6t!9j~HliU)v@F+QmXGSVaa+*vG(>yB_VMn|0Uw@U?_>#ISbw8}nEA>%`6URA9)W^8g!TrBY0Q*sJTt<C1OIf{~$h9ARdT#7vWWB@a9M@BrtrriFmd?A}NsGKjwWSwpVgMZWn$Uitj9vBy`0ldzq%Lx1D@|%U6PQOrV#k0OWEfZaB^n?Pon3d9|;rz=MMd#%L%)lRBg(pU+OYe&+IW@UYc^3CS07-M^o1-!qx3kj%U3Zf(#(B(XWhr8}W`)@tFw7Q?Tu~X`y=nvYizJA$SAqTz72i=S2x-Jf@qLu0xH@?{4F4?%7?=!8hnJoM+xwa!h+|C#R4EMxZ=A6=`m2X1`GD?DX>tDHIll%_QDR#j0fX>Pe@2WLqctq`GJCNaM0NeUX=vwVg4q3X50kVL-zM{|2!hbmx#dTOdA5ES<VY&`pGqfp3j>>_jaae8Riqk%$|eJWxY}V9P6`viCc&Qs=$86wI=tj_B2+e)e^PgqB`#Vo#TxKbgWFR3FEHQ42hz*7gKPP>o9X{VgNuqbo?d)NRZ1_qm-&pO8TZQpa@pg}m}Vr7tpv><(7Wrm!bI?3eNm~Wy4SJ5%(n-li4W(PAatNE;<8re7znlj*wv_nMeUnv%m76oF*6_>c(Vt+Gt@7>XMNt^8Lg$A(1Bts(u_qMQleT|a7M-?wp6vCdD|O8-2b0_B^U|m<6t7hx8J#{rA4GjUH$XjW4VJ9Ndhorqc`^Q>+?r7U3yh(3**RR=p0~xgpYpCQ9-?GEPXuQ|LfBy&hBI8hf7TSoo+>%r3<V8$ozUV3eg4D)7x~0rRTGWW9<e>ku%}AOU43<1yE;C5h7^M+vWzeYi{CS4aCLj!H@2ub-u&W9liD~+jYJ1@#518C5nAyues`ms7o|eI@zbuxmVzD8{C?7ZU2<8YvgBuFVxa$p1X*kgm6Nc#RtqzH6x`cSSK_^ol)hfWtUAtj&wnx+)dGVANhgCvjf-u8FiNAdr;~Urlg4~i_i%&ZgX4c;!C?it!;G!*b7a$lFmhDGHg(=Pl@Z__SxZugK1Tg?zR2>jAKdgnVgFTX%@)CN@v3Ec%w8KO;F-5J(wC9C3-?({)WvzI9w$qSXA?WurMV^WZ}U+h~ajEu^`lfhzT1ThxF>~(gqtooam}9cGfbXza?Y^3Ev-e3Z@T0V-a}}3lIPzjJ6zvsT}2HSQBFjTBgS$n<}j6jfq~oo(=&9QGyO;p2jeFU#H=uN;qtr&NpcbPaw4QK8qy_sK7_+A|!g_C>DECh+5thv%6Tw!dn6ZF)>Hn7>hq4-9@7mb{p)}%V|=C(HbOsHgZW?G^Ue@`1g~}t0kZ*ni1ck*C^^?PWN9%dz$I||Ado7rcEH<e&$8IWQ#&rm&uGj2)K`4vQ&D(8p~5qsY-qUt)Kac3&S*?oK3YP12!XA{R*RiT=D2@5x^po_pFz0>wg2pzk8yHe39B;&m*PWO<;y}KLpS2#pk^A30QKV@&U$tAqQ^$U+5MgGiSUrL5zN$RWfn;zHfWK65!1O?$ebYbNmKS<MA8P0B~03*4uq=wbDAMW-(e<0_ReQxM$j*Lsb5sUAEKtxCP5yq;?`Rm++_S_f!zQ+krB@6%;2pH2vPZYscQXLxGD)q&U5rjP}9YO_#;;p~tISk*MI9Mj8Q-o1C?F2Sz}ayi(oEG!4#BFTp+b-&;{>^JF)xj<Fy#P<ZrZo7$54&Ju&BXsxc!ifjGJ8ckbQ#WJD_u@LL_4?9kRdSMl*IKA4|h?4&pQV51yNMkd|XMoUEN~SwyQH@zo8p7(Dq;lB=$Mo@+)?lR15z0*RXkasD;f~>f?6iUh0)D6Jc;7CLpzq!?5+nN;y7dj;<FS^*A1sl&b&yF^Vl)NC<S^Q_Q$Tj(_3tw?)}r77wP6;elrm4LPc=$;Ul8}*l#sl;OWF!!E1MIAmi$=>)R@Ocz|*`Vi~?tDWBX-ZqNv5PRt=}ZhDBupKjMj1HNl3iE>)=dCBV*hF`>EjR<9URgOsyVXWtw{*anK|=(ZmGkzW(*_U}c+fXe)$aB_@p9c<(rB2<DqQ5UZV%>(_rwzYk-<ff<O7$jxE?)EJ$mc~GrggtJHO=gAxB<9<Y(IH^!h|r=z3G}++|D~8!wF=BspAhB_YZ&EDaV50;*ktvR&Qq9XjP>SvuPYjPp>cEW;9pP7`M9}6T^GKQbi5An`9sL+z5zJ>l?+4L_^_pY`|;nW>MF8U;VgYz0X?HI=~qCz^UgI5)bN-l2EzRQyok<U!4DFnqd)kcG?lW?vLxx3EX=e;L?1`g_rNOJ*SjJ2veQc?dkMBh6t|b&X-@+<j%3M8T*o>l_>ltnM~G0d>J)UJ5*SzF1jgRbs95!yeJ1q7S>&&OpY@pmf&qbI+@32zVi$kPL?fK&7h0Z9#=<6Nl%oV1aavy?DA8|qcZT3MZUUy`&grIy-WltY$<xC2b>+eH9t|;PN2nd4Eihc{Ap3&2^dlSt<VfDI?7c@?W)*Xh%3Ru)##nn3u{c{hXbv3cQb|qA)<RZEYOwhfQ@~?jrXh0dum;z|l#5z3S69Q@E8P;mrU5@e77dVwk3HC9q$vvLchz=n(h$>XavMqrmFvY7`HV$t&m-KiFAuu)V@&vT*)_{Ejo66pSY!g?rs)eU!g^3h#()nm4+Qh}v^T{*<GE9I8I2f0_ZxccBw-WLaikILH_O4#WzXjPkylM_xHfZlMNM4RT&|9Dq7V7AnLyX6MAp)VlR?ljmuwF#;xeg!`rj0|rniZ=5Kk4H@FZ;*_h;*}T6TS`W&t%Lp6CE&kcDhJ-^O6I+AA%tsjU2PA`}W1kd!|)L3&Zu;-}1EvruZ!gX|5ID8T9(e4)KMuSy%<@c3}dCfK}7SnCYXC6gb@uWyCHrlcTKK`rP1aw=Bl8|9Ry1w0Z;TcXedz`GFTiUFI0--)6wM$j~pn%~!<tWctLGbq<wGZ-p#DX@UiDb9KW?{T@z?gAxNa^Tk^$OU5*5Jz4-kCoo<-tMElcNSpr9eAGIKz+<!$!a)#GTs#Y7N))zMhrBCZ_LIj4O&|Kk<Qayq!PUEI<XPM|LXLv+CaxhcA3@s&=48MD>503$Lmwz`UQY4>r4W3U?&$l79cfZtj4<bF+NlB2!2;%I;GBunU25TL%q}*ldWOqI^;~6qi|xt8%Xd0uoyQkZf;fe^wF9PSz$m30VNG)6fMYDAvG0NbsLQq9?cbcdG7sjY+yEsf|=DE76p2d&9OIZ`8A*$sO+BVtfqyQX?~u?YGf(yqZcPl?p41a7oursM@)DWf2JsnIaN*d@Ym}35!69<QVKW5m%DoG*&GJtwKfS`8I=~UNJ+XLOaSw0IAU1Yq24}vAnZvR@F6-&!FCX5w{Prb(5?bLSBrkCS2>wi{Nh!rfkWz;WA%cS?QAO}x!N+@8cmiiF2dC5VvW7FOFxE*Sa*Fm20<Sz;~*}DI1WTHpxrdE7n3;fyPz~WF5({>jNpt&A6z}Qp?7hk|G)re-C<e{>8t6YU?&KXd9Fv$fL0t!_%);UplyM|QEW_aK!Ne#*PRHM1?6gv62VA~DJd;#yrH|?;=i!Z3SFF*X_9*@Kcua)TYkKcFEAQ4qTEkWzRceGA=CikkrK1`)y#5lTUlp!srP35kPB4Nj4h$&2do)BduL2&&(PEYY()6zJ~OZjK4vX$mnJNsJn4qZ-Uu8Fxx0SxoueTE^-y$=C6g?_JuZOy3Ix0fu^A3)VPv;e^o?p27pH6}VsNRwa6#|iz)#;?W|=uQV>Lso-2j3al}6i>;}=^pKFZCUa8Wex`><6sIET8C<&=DomOvR$8~WqDa`&7h@feOVB_nZ*((wXv<`NnlSG>`~%`#ywoW{r+`n4@AtTpF}LmFMGO^)S|af`wbwebBUOzR!HMQ))$Zg<M*31IrcI{C+0CtW~u+pNkjZNr8L@;AXX&#$T<Lc%fDWT&x3cOH-k*2{bF%Wvw!-*4?txz#-Y1~@tcd?}Miwn&&6k*C+&GLSA_Wl>5ic96LzX`j>mIQ3_afO3&f_DAFe8823zwl+nF(yZmkcl-cdo_2|1YI-hZFBmlSHOR&f?&On98{>T0bU1WrjEEa^5e19P08(&Gr(}DHViKLYts=S8IP$7%)OnH&i>N{Z%&Rvs85uJxgq2^o5a*LPIGZsjy_s(Dzp4BwzIpr$q?UBD@{wRTV*K740qq{I+f<QTQ_O)15f^b__|tSYHRO`--6_BWUG5i-ro#y#4=RN7hN7?C*?!|*4A#R0Qyv7Cq)imlAI`y38^^9>w$XLK#`;%`!uWu#8Sjvtmf;7B=`e$R$Nx2ro+>1h-^{96aEPM|23d9bZ?u`=#Dx*JYjq7o`T#1Jy@EdXX&c@PGtCNsz<(j*xE(7mP(6s-EheZJw9CVj6VC##rP6v#<pwwB*Qe@h3cLW<2B67~IEaX$v`MZ0A7^*AhFMWI7#nGQ0cjhXRPrSgY)pzg$l~DLaV=n|d$?1U84cFKqnwd*#5u;+y6~FMTbBtY$9>9m8EqkAc12YSif>yCxCZl8kukKag6k0=n*rILokY$e$#+Bo8rEYPH6Y75!U3h?%qj8EVHSYMkA%uqiY-8YC3qzxfIg1a*dt!cQ1lPJ9(vIl$(PCma}tDwMa_WDBq2GoK6D&LC186atF7KUt3KAB)__X=i_iOE9cGzVR$S~z6h$bX0RiZ5*mz;@;wKiJN63JCE$U$#epOn*y-2)x&PFfJWBWU?zARzBHQxqh4pD-76+E?8aB%p*G3~21jwEDzXji>@xm3(0$>MAd76ZjqY>?Z^eFgzxaE^}S7e}J+MjMDnJ!RX4bQuGgX`doB%JXEF2U*bMlWlp)Kmo1MPVYjxL+Gkg$e+DlBv2(BOEm&<2IH9=aX)lOyh9jg8dcUT63-b3$sMaMJW2L6Bwh=V>)J_uMTJ`>tUUddBZgk?Buj;yv1f-1X-TZLXeBBI1(6AG>5*MRhfc$Y({RGO)M!ZA<&H-c&~^o;ft^r;Fg-H>*Jti%XU{s)<!fO`LczxH%)rJJw?hKb2ES4woQ#fZN|%bVe?tE9o#KgY<QV$7nAM(t908IM@&PpuIw!+mVnGyRX>d=XD3yT9OQP9LKAUE)felY@Aiwr}py|{?i?2dVNh0M>O5lAtwGi_vxm|2pXa`!EEg4=Q?7+Q6J)aHI885%F9@6@bQ_(toT^AT57egn-2Gn9nHfR)q?3|&u04;IwO%5f(F>ZvftO&=kFO0vDW*F~yMY8!b4mUd4sQc3@a7HCwD5C&b+gUsDsn`LqVQ*~05FwF}^5Q_i7D+|+ZN4o^(OQ*rV0OF|-*YEzeHWHtUt*?f-&VeX3;AGfW?dyQ;i7L2<M_9`(mfn#4UIRF)+J2stm5sGjy??wIVL*^A=PGYMEX&w3$LE4*cX#A71S+I8OC}T$j4q}-Mdj8@e_2rJYzW`ajG#dDNIyzcWjE13n(ISy2Z5-0S4bU_T<iTto9x0V9AAeClo8~Nmngoz5Hm>5*6T2JKG@lCx5mB4d*rBw&j<~=A=$2v<SH#F!mn{wV;+))UseE1PW-3m*!+skeGlPg(ebkO&%pkwpxx7QB;lb>@aCvo5|kYv5*{BZ6;Z=<gagbIORC$5DP))Dg7YxRABK<B4gTH)*%-Y16~CM)m124JD;&HbzW|_3J#Sid)>5y1;t~D`cW!utvrb!`+J46a-=jjee4L?hR_|I7ObpBo1~R{{IIn`5Jn+W+L^)K$I(^RAs0_GhlHu6nAD+_SDhKv4}BhB1(Bz?TZ4(59bEas6A!2yT+t~_tu~}J5=c5l(`vxs$}0)gg5_`p_h}BiN2>u%c9G>$8-UHhEX9F07>L9&39c2xZpt|O2rR0g&>+hKNWT!QoQz13_Ph&P=$Mu>49aT0!IZ}oew6L9PGrG!@Sk7oyd2eGmWTcAPlv5`=G4xPl(9eun`MDHFl`AKGuc<8Eh=Gx1LBoZ>gwe<FkAiX(&hc_Y=WPP5y!OiX(USlX{&K0EhVqIOg{-ey^D_rY9v%+n$ke3mca<VW6VzRxIdWOPqnQkmOTTsjbX0zJx(kHQ9;E{a<v<-T)7ZLT|qd^txyt#WiM=)lM^*pwwfAc@v=Hm7BrO2>1O5|%s`J>aA3}7n1e?!w6}L?jP52m2+9pQ+@yDNa}?LLXYAb9Xc6&(_3M^MbYF8-RvtgC=cC>;q>!$dD$W~X){Y53u_q@=USol#AjA(Zxj0P3xG{f^fWpK-feG0p@gJ~@c7VO@KU(@uCZF9hQXel{NRdRj(|2J!>R^LZ-qt5Z%by=1anR&fTyf4So6K$c<&=Ow|4n-4)W*0pqdxgw=mAm%sNc_+p*EVqB}jp$<C=k05AglrZ;ZPgJ84#{fYnmeD>eR_u<%r@81h=?(ITHU0t@q7lqr<744O(CDL0($V{=<qO$VOD3x@U!kDvsu&NvYnINiZz0)uefVUkPvJK`z|bjTx-ZU7QbW#m47Fy`}Ql(n<lzbk#`k|5+iM1>%cobVf$8`Q*pPSOkqR4z;X592!F+wTd{Ql@l5b-vJ}(R`GG&-vLzYFab5`BD@yd4m^K%Y@-^_*dt!chzLI`Wk<WSiI8Kt-4TSyIZT--l`dQS;+!#slj<jC%Q%RJDVY}BO(#)H%*)O>?hACFPBELpDKkq0KSt^2<|r!=`n64u8gt|)M1P~mIYJA?Yl)tot3dX-Y{-?>Hdw(suCeME>OHQb}ip8R?$ocvxz`y_p(y^y~2^XlzBquWv?!h<=2IxvRi!|#o+~I`u?fGnGYH(s!mbs>I&ZIgX*eeEIfpBhk8J12!)byL5m2<vkZEPmcd*AA5oB+nAu->uIJ367!~;n0z=f$qWi!d7s>2ukFvQ7u_|3xI$%P~C36Ngvfhl*HZoDJ4jxt`i~t&>qIZFFmgi`sX$UFAiIzS`|3|2{BGG3LQT{Bjs9Aw5fFme@=+7IA=L$M1z;94B>KKzRqpTDn$D-i&Ba+#yD!74h7F{?g5axCjfcDUV0<M;93K)75%7*>Kz$!apum(NgJr3%=uP?{U@=~vM-`&y2u=@N`m7@cDOa{L4K%ToeZ0(V}0%J+kRn{*z&iEK3()w+s0jM?f%u0=p!VsYvgjUUA0LiUMKevqF7ow5eKSD+%_(&mzTRA4NVss!x*W9MyXe3|t4DW*Hh}jg0qbu){R9xc?*YQ?ds{JX2$C`as2;6kfkk)ZVMs!#hPVC$@dpO7IN!v~(Q+bT12)GNJL#Yi19j<=cSjAkutmGX!p;bOh_u6`wquis*pmHlSu<@;*a2k|UcWP%VMLWMFA11GkMi(iJ9n<o~xVC!!NM!niV3Lo4#NAYmzwp~98yq8Wjt$5PDB&Y>Kg0hxD<B-8FbE4upDM@@Ey>`}ZK+GqIm>(MGg%f)Vv1kw{vNOoRrc7oiyC|Zmc<X8lHdf1Gkc{9%4t=YLggPZ3J04PkP=9)oDve1+5T$@VsBwf0>9K?11!EckXS`aE_a+SLnQZX9$*)fRAkwScnHhI*W9B-Kuv1LW^x9QJdigOF=6%WA4+%F11&bHJ@V6;M+i#Oam;BWz$9rpS~|ctH|M4e6H6WVZHB@Rwo#aHWmvcy%^HNyX>PK*xU!1*uh5mqWUZf80y~J>_W8e0`a<z^BXdJ7g0RMrbF@V7GpDkGi(-g5HW3GO9@Dr=1qi^*zK7wyZn^=_g#YH-7s)hCo*x*Hv!XLK;LAD@$w8-3CwcRfjR&&Oj)sC#A<Kmb18nzZlg4yk>v|UcR>nOb((0WiegTSHjB?{>BSIk(3Nt7_PgNY3GpIm33r|=s<DkJg&z<@>RRJF8`6ywl&&oZT1Jx|l$$3mOICHYOGqC4x7TQ7d?CitZVb_2qT_H=eFh;l+#yGx5mm#lDBkfHtf%B(x@5sZUB81ovA0&03nKgF=XbsG#D{81;x@%<9T*x4Z-YSwI1;evVY}4X^A(0zZR)Mhgze5l~!KnA+AK5-|2Jg_i-waKFee}l)dYB<od2@!4{I-KJQzzPpG)IgHh;IA;fai~Wwd{5PF&KS(uzNE!pO6<{w$Y4Ci|juiYM5JfxK*6FrT4s!^2s@Z0UjXe1H;LGhyqGdl2;2OZu4#<QI<JNz0v0E?YG1~oD;UzcOvg+6-+znsnZbky5a2U`@v0DF6D}Z*#SOf4xa-0zLf?~RL=*YiG+3+coj1rNQk}A`f#<odwnzLYOEf539c>-Tb-2JBiv3J@E|$`n}@P3aDXtub;By&<l)+0gn}r@(Pzq;wHaIBPU)mTkQ{lckkovWOZUpAhVC^Ya1Ey9%l?Bd76kyl1bnfgJvve~wwW{icIhqq{9!R3Wo*CwHxX9FeqZTe`amyrg3A?rkh&=a4CiOmt?s@fn=h7B`jXA>m;%=sq=^9vN>mOy0I{e89JEy|Wq(y{Z1GRPSd3Bo?eG78cr>QCBO!Zefe8NpewRpsNGWAXDKaEeTflA=s;Zz+5dzf!)d1Q6PlICQ<nnSuC6&CHbTeDJKaCD4lyt$z1v+m!8XF!R1-2y+J7XenaUcNpSCjxufR;VL&^#4~hjJQ#%+}4Lbk^#q;cE=*$1n_gN;x)U(MvfwIUzvWPAF9c!U0)Po{sUKrHo6R9sYC1SPdmFUrZR+)=aALWi(Pg)?hBOthLLlDGyG(=Q(*SD<nSX8ENs|X_QOntD>!yoXjgT*JM{)RATNk5Z1AYVHZ}h3lh1p)&zR9bJ_Kt>DS22Cd*7U72=c==|IhPceA=uomJz76(!P!1U;ljPvz5nes&l;cBx4}Kbok?OS1GFxipF+(ngl##S$s;oKmTppu|zRx4WeUbvPFE@#%0Gqeo9|TNHUP0R695@9th^Ho-T+xzVzQMP^I2NA?m&wku%?X`v5;jD$YewZgycu8&Ekkyu8Smu2fGKIEowH>sb^KfRYz^|SdJP$4@=4In6#7%mdxcZL~JC?q^y;1wHsf`B{1M2ILOoltHltb`9CSjyKN!P*Kk1#FfVsQ(74i7}q&z2M<{J}zOQA5xdSmxhqC^#PS@E4s5-Q=v(<xs<+;kXV>?5^AYTP*#g(ou%?rR4|y9m0DZ23=U97hN;$S-8Raqt+m$PYomX5g#8&97)Rf=vW_~CFv@;MVf%p(C!t3uYtgC_1RG7B2?oZ-#^v!soK`i=6A}3k`PUdz9UdB-hy2@e6X9(5a!(=cw3_@64Fs{J%cuKGJ^ga&lsws`#ObIDbxjCozc_1FPu^V(pY(U3Nx@vCT=M7BHa=d^Rza>wF1~;zEumDsh(sFI2guW5;G;m)AcMms(rCh`qaQuPQF|#QoMBmE0a*#HbW9x`j>l0cd1NB6K289q8Spq=K_Jo6+DV}C!GPnTpaUV-4<{pbI8s%Fa~S$6M;ev3t<|n&I%SnJnW{6Xn@J|i7SpkPsxa>I-W%WxxgCZ%DqG;33JQwKS|J>!!#g_Bm<z_Orq!yd9vMbwmK_(cbl=TPO=gelblp?1pWio-_zuz=w{P#?asTD?)V6_mOWypk>0H!gmi=^L*6iI)+Hk{3xy5upagHl5q?RJQRU09>4V3+LRMq#D)j|1MX&qFdkzuS<x+hNp2nYb9FaQ)75(p*2cr+A=k}OP<{g|i+TH0=;g^#ZkjTLl@znBnq7z-$jB%pi^W&prPYgRMMPf93z={3VvJD}pCH^(IGOIN`L8~CUeoIFGLfCEj`5PU@bSN9TUTeSqFWTBWT`YG;D@_z3lI`;~1#hsHn%8*C$71zc5*aeVtJ2;sPOGf}HwCYz1l1_VzCkIO{C)5WHm`^t{90Xod6IHkH24Tf<y|un3ln8{N(@MinMjHwjk1=FFJ^AYPCezrPg8%a{>UP?H2>;G=eBDAK3AJ(L!h<3e5NF2t4Qa075yGflHFybS)xFBX2bX1fF#z3Ho2fQ>HIPHoY87>ubyxULQZ@)+2&!)Tl&)G+0DEAI|9PC*AOs91vxKwwresg1`HiK(wJWrXhMR{mna9s$%8lA~F(89UZ_Gy+IWIa&k}@-I1PgRa#Ys+ADp_#kv5%6xgT$xx9Q%`<GJ|!D<z>X2m#)lYEUW1Y+cLv}6DKs7&(B4c#TZ$$uLE~ZItTI9W(kXcn|G0)*8i-JCj34!UxIJ^x?@ZWjl*h03hT^&ZOi}OpTW{((mCZAmFonC!TY~0Tqn5mHQ=(_b3K8f^AHy&m7;meG~Qnj!IBy}dlt`0ORF@09}GeI>8El3PUKeyO-oy6TW(0|wrH;>=X?%WFC#%|=#9@npU?q4jXX$mXfS6cRe&3->eoAqc&M~e{HjPO66L&rP!pEN^`I=_85Rx&mgEpDae#CsEdjX=n~eU6<0#mj?$O%du)&oGz&OV%O0yl)-6a^`*@mgUWTI^VdU92fzxu%}jp~>~H(GhO#$*F0zTe0brT4W_;Vy(0Q1VH?&J%!xkj)TrEWi-%m|R%mBRPB{FYjBfu*~DQ7A7W}p0woiqunvaqJ~CI^58=4+a5y#i!U-$q=sUyaUeTG*8_}xs!u^{jb7?FJ8`Bz4cIx5DgEK1#N?D}XosmDnZKdk$sIuSJK^?xJMT>Sg@aP`hl)AS$M*Cw&q4S8KVsAex<CmJ8WOQuk2GqFZU1yVThT-<9Bwr>RndtP9<;H^%PaWUV2jx`=HVbsU07-rVm=de3C(dX(i_C7)Rrq4I+4q-*qX=EV3;SOzDq`jIP%)DEY5d525Y79un*FtQ-Hh!RIP9^<U!%{UyU;J-|z{au$%NU=)SFw30(BhyYHJ_De%cnlZNOc_G>6~k1qF0_(kCtpYNY8Dy*e*--MQx`@uKO&r90Z_Y|7@)$t5q3jObfURpRqP(rw1WJ}TZGXeuDu0^I=3YhH6MEuMmiMQth4i1D>1a#fNu!%y(C8mBen0(>kVPb-GuycP1g{1+VazZJvHG_R+2-xqVVrK|UJ~SXYv0x8WB1uAOH}F+0@Y_dMxTCiT|94QWT{ew*XoDafmRt<(`UOY3dTeTgS#%{uE(K1yqHGI;uHhzU1Rp%cy#M4OaRG+fzt=l1D+)9T5)<&a69;Mk+zYo8-lvCmKSci7cs3Bk@-qsLX(}E)t3_VtiF7|Mthsg>BwwnP;#_CY>0UGQyW?+kRIvp_NJtjy*A`MiKJ6nfOLA7%rR<S|zxv%HDr0J<0q|cc&=P@Z@~6954p`LlL}v(#I&XHFp1z_^Qb1q&m8nyGrkH8bRcR(zEL#<4wYz{SUNI1%^=DkA=$YwC=CsKr{vHn~iea%0zl0eqVn7DbdkZ_Io{?kg5@tXz=g{`xkAX2?ax;^4QN}T04GugvvA+s8F)HP$HtkT*0G|(=10XANa=8byS;Dg|B&p1EsdwQzi=Ar)IKRHZgAC{@oQ?<;=IYMafx>3i@qsyCI(-3f;)tgdxN7tCy!(DWR_(zy8kXtTL~Ua<0-`Yl2KzjiDZxJHen_9M*o@3qYcS{VkIY*ow#5Vj(Id~T(zHlKc#Qx6Qp07phgl8X1BS%teg)FWw07KpS!pN}X^23I9XUX7(^#K;p^h^ru72s1D5iLiBZo=P8LlwAXuO-CNt?jUc*lO?f#&lwT;o*E1AN0f##+$P!88c6VK55y@g;Mgi?ieCP=VYJbZjZKl~9jTI5s$<;39E&ZvEBcO#1lM1`W}j+!^X*i}+0+1wL1zrNSROLWXNX<AHtethGG%;4#2bjLRxoAe|j{{}5~tLS|Pep=`R0AQZqC;LGAnIy5?!#45SojZI&PI0R{iPK!-~7qlt^5GRpe%#xBXK!CE^KB{z3hOoUxe&x*#2b2GA9R6K?yrwG$ek&Thv%yJ&e$B3;!##2?FhJgV($1w6n2MuMndd);4u(RjXiwfI_f;^rE<R<oQV{1p*{{qF<*&wL_5t?8+0<p5_HBJ?aOzLlI#E$6bI2}rDfK@30)T#y$!~!0ui<LrYPSgTcs>GM#hfb}RApl)piH3Z1<ArGB<~l%#o%-za0X|oap7~C#t#)t4UkwRY5{!f>@V3hvt0K2W$HkoW!8~fbDzG$1<F|O`3C6USdLmU={Gl;E0g}Xth-={5Wv5`j~{!Tk6B0O*jF*-WfQ?&*tcj@X{PELO+0`Y-Bz-ryw1*pTPN`U&QR^f+X_Bu(PG?JXY&elnc0_uum$$%E78p+VQV7-3R&D9nm1@Dq-ufY%K}Ck;zxx5*k2O)SFOt*A2HGHRQ0d)=%-scA2$Jr=|oZ1BJ;abWtf@3`o-+tO3z(;+sdV>lpy!5xgd?H7TQOD6qhv-@WDKWw*55Ep6m%Y&tFS^0N27Jfrf|1WCD;9Ck`AOl~K_dj<;8(s{-Gw!my=x4!^*TF{`UP23&=*zh)ZrBf*ezIu!0fX-ARW`U@LMOy5SQj)KFJYoPTx4k|%31?E3N`)H?v-Gp8qfnA3p30jfszKP<*x@b~Y{u+3(*V#HnJFrU;$u0fAD=fwn>BOpu9ZYrTgsGSiv){%|#0^B&4CC;B2K=Zu6>X*me3=L&5MQ`pNIgSD@TW(Tv_B)x9bh886~dM$W_xeDZ!{j%>>P)M`b~mPPSk*ts9OLM7>nQRFTqK`z}d0ayv}^nc^$j+>8+8`&dn;~xbJTtfxBFXInf44-1t(BK-r?Zt;xycg~CXC(~9~&(VB#qCsB8q?0s%0JM}wn;VU+{j}i%sqYLS{=hnge^rv!Muciw{onz$9cJ$2CN_b_uwLwEtcds(zReXbR8&Slot_+2<;->ZLfXSPq@nW?6{&};)P_6=k812CU)>Vp=h39yLRgr1287PGGX7_U?kj^g~;H&*+K2kf0KD3LCWybC4%kk+qYX%h{!ZB!S@fwyns;D|*S({ouTc63dz`-O$R&^k$^;eYB#zn?iL+zbH;FgtG?85`8{8aU2*1TByF}*>5F%4A*lv|@~PZc19jpznlg-$mr#qN*^>{u7QyWFOTEmy5Sf3I;a4|XoLE)e^zK2PV5)o^*yoww*r9uI*;Ol0kSVpwl3Hh+L8*#%z)H{{F%v($A1@hxd{p{DVYo3EEd%jh8iTU&uL3>*iq=*(|&Xwhx!26&~2m559-01ymlph_<&J&Qj7cQXN*i=t6LeF;G%(7cX7_V*?AdTzpK)hr!vhB0xSr*5oZ%>twctU-9!-Q<E^_bg<3BQ0>?>I04sgE>9YK%!hU_w+Bsf3cx_LqHCZ-m@dSdjj%2RODLLHZMliVP^+N%DjC~N__*6<$O8aVhLoyNPLh_JVn#?Z2cKSiB&}TsjFCp-zB<mitzFv!t)A!Ky(pU!bF=s2w$yjm`iRDMaN*`PfBVQ=e{JcvXpUPcLQFoOIJGru87>FUKt%o1;%X|u^KvO;2bVHHmRUAjaHBYNJYol*PFR&N)|vF5IG_P6|KML%0#l|=mNQ()6xb&&x)*E6PW$gob}W)KhO}MY(EM1T@mKdnqX2hb#GOirbAOJfY}=spsG8EbW2ci=!biBjc|pXIVfGIZ{Qasevb~Tv<7@U1JEFjmzE24jpSOM-;s1h`EM`#+k|7(^}~_c9DS41f#HA0J^^`VlKl#|)R86y27JH6^SbHPifiW<Bu&cTQbn(2s&xFYB_=F40!J8BTG*qs)Cqc)cgqR&3~@daGl2OLa+8dtZQ^1Bc0`^;?tr*6{a4!R?K0FOCl>H{->a&Tp^2d_R^|r$Dg^|w%*$p<R5(Ehbo2HgJCDy|^=ptA@2(c{407;ZlJ`u{Gj18F=b5PMv7V<TAI<x4I948M3t?MpAtuKGG+Q0i8Lm?3a$B+RHz-@f^I4{T$MYg_ZtIG8c-%rkDLo~niPBs9kP>U;GWx?IxXdmyhL`sl!aMoLgfMWOn=((aas*s73>Kuk`o!?Wl7+=8Y{*2iuk@3kk#m<42hP(Pz4kXtza=8vdT_2ZvAu+CF=3X%l`hv{>(oMBS$2Pm%CIY$^DbIWL{!fmC|0d=rT^VNKw#)hMs0xX1n)y|YQol3N)0eK0#g`;k3jLkO%aM}Ok*4B$y1v^J(=!W8e3ktRS@{*Uj)r%l4QPer$R$X@{rs~xPD_|-8s2t1?OthD~r~<judG|DbpG-2DF~K&$T*b{F!OP8KLAb3FORrGl^Lt0QNhN8%;=dcN~w|?<Re;@3DL#+9^-O!EAu_nVwGAy&^{%qPxw><Rs{2E&2(`AO}PpG07mUBA4p@<}i%)>6vQ!z+9q)*;nADu&*zD{?*QU5k8QhZ?(99^f)F6H;spEgg=dJLSg1d4q(VzOFQmAwi_!E*D4oBOQ->TuM?<lBCZuazKXQc(j(_XJoejA&4^O?>a)dNnWWR9%;|tAy2%R+clia~kJz&6&{~yK6HUQ`OrJeGNTAs{T$ezQ{8F2j55zCGMm=l{ye@HOzi3K|%@1c|NqLxT+rlb<tt=kXU_^L`O?7%0^7Iv9!cLt9wykbz`KxYd1lzWMQQ0m^Dq~gWjVZa}W^Lvj5Pq_pv5|(NVF??I^p7cIDi_jF_+^^0Nt9EDUaLLIi}JIFXj!59q_YnZy~V;lm2AgJRgnsSjWHd6A~mYJ;4>p74$Ny5H7_3}bt8aKi*i2(%y{C%PS!GQCd?lPd%xZaICIi195a)fF~qU;<8M#?hG@Q+owQ?TveK}Fz*~WLIp?6{0;MFg2^kp`GcyEq&GBstO+g_V(heAwBO=Mk9bSM51WoGDRBU3)yv#*J{eAp~JeeXuF8)_Hw@uG+Ev%MioX1#+1KBbxvi8{dz-OQyorL)q>w5s#p0%{+V|6+i$}bljguq){P)izYZrZb&(#)eixktmqbjnx$TH{W&bQj~b!dGulGRIKk&|)lgU&4n1s*Kuv>P={5cnB@IDK8$48lQn=&Ud&#y<gD8&WQPX;(!9e_wHlKJK#%1cyze`+_E6LZ#U`JFdGiHbv#M*@Z_iQ<oK(I%m2=LbzW5lNya~IhmJiBi5SzJLR!dW`VfzYz0L^eE83z&&#mGz7La!GqTGFXtu+k<&w6uwS6}?AM)uB9gW@c%h1lKG$Hu5T)Mn-NXENeu^*jO~AFNi??EnVIy>;-R`ZDI<;AFkLvs0VTtZHaf?&U;n!v+i=pTgt7c{TLte5J8xDD7m?*aC$&FqUF@X@#KXp=(#mL_7oFLfU_p==>`n&ZwM6U%Kkl5Mn(g|LxNhIs^MnF$V@<L~SCS(a!r23T4!vi;pIq@G|v}h=`;*be)GF8Ah4l#Iar2az$`~IwHiDt^#qQX->Khh#VwfOY)kPbHNJFaWdUrXGIf_f@e0FdB+!RFl2)-PENJjiORYko3YR^`rToLRUAchc~Zz+9P&?Gz|e+)VB%jqSe4lyzf>7Ko|1TV_X<X>so2VOO7Rpc<9kY-i49<<{3t-D7#y_Z%G%oc-AyW5#TW4tY1VqtT-3(!&!Ph)hda6(vc`zvNqCR_nzV$w)>7l*gjkFbl~B#x>2HOCa9FVPqy}Bp9KruW@YSgfJ=rWU8wkFpuG3bPBN*~n*0Eu@0^+C=4(P9F%avOrH-jzTv7Qr7J&drR29jKqjEO8+8ZkNdCUAiAM|AG8aZgH4#YCAOM#@G}gme#&Fs?vVJb?h%sf?r&2Hy<t0?{=Uyc+GwTjGc!7Sr|LPyHP#;*0<U7cx5NiZ0qzK}^iJu8SlU-JEQ6LCl1#H1%~0O@U>#ZU=|%F=}3Ms)+^xWp{&mQH#vYHl1tM@zrB3g3YiY4GLa_J4HHgmrOV`4C4u4fxhR{)d!#<a@#uisz>v`)@+J67jtKaL|eJ~b}NXG>jHakY)I~)44VW?cHqQ;X_#);um!J9&)713l1XPj$(0)5i2?At<YnO6O%>jC#<O0Pt2vZcd~WKV2B;yFpE{g^sLd{{oLL`xfo#I){!#+i{eKetXVA%Xeim;!M;%nCzA0$I+?7e#hJYxbmAadpP-0>>7bYm98R&`|;A*6Yfwezi_EpBta&Iv?iEj&CSAdI__F$Aswu5(bFph2nk$p{YU2gp%P9<BbL}@9bq+8No^!ZOEs%1yD34|q;8%pCw92L2KEd-8L`vzL1%T&t+6uV!(v$xQti;oYi68GZIoR@-KHSJ>CqG+Y**l7*9N=2+2guj?T8B34@t16=XODSg(azHFFvZXn^TTXYtH?RGA6nx_Vlv*k}w|mw`dUn;@7ed2xHs){j0R9E<4DFlyQgHX3gRKh$iA{HCh;cM&)Gs1M{@{2r+;h(M3O}`XWrTI)Hk#-E)@6MUX59KBNerX?K$A!~!1Kr30ke(cT3>5sR-dfrtt=<R-YxC9$7plbb$O1za{G?h)`XHbMkjq?prs`4Y<*YeK2@c)T=8;%gSR~}ERiSH#o<9DSE(VU&{w|+&p+VOZZ~oghfqUI=u6iD7u5kaXbEqaySjAlx-lMP(_g%w>R8O^Rha}(=G<D4bP)<icAfaut?jnJK1)juAit^9nu^HU43GDUI6}M|@xEF?Q;}Y?w;tJwuhR_G4Sr*{>~~_iYsYS;IzJG&oeE%_);~EgnEFt24aC3<A_7u<oQ+q-=(q%~kuB?IBF0jj=v385<<X-;)1C-=$rOFUjbnU`e}tShqAf{kN|i9~QJ!ct44&~Xr4&<p&kP*hH3D`w<CS)s65Aed|4IWm<jlACHNO*xssbY6obH27GZbeb>#sKt_aP<KW$)0ny8(I_0J_=;llX*`y2eE;7>G5VV$k?ZK+T?K36nxpo@9%;f}w%w^@hM2W*5OsqcHIqe+H%2pTLh{o_EovCDpYT>9U*dx$U%3x!}L#(>6$Kd&50UzsPyWHp-Aj$@WC2!;0PXZQE(QWZAClB$~RXZ;J)KF9-$QC$}%l^WNQSO$yH-zBKD|J@dG~Gm>jUw@Qv68bh!)63^Y$&!}0&Gw7@<U#p@um6!4Di%rLohZ#}C`;iD4!w|ZtDWw5s8mXtE6k<7Eo&j#T2!qn%NWzTRrycI402;Yf($}x<xp6mAil`ex2yiTg#&X3p^eQ4vJq}C2(dIiH^nSsgsm1ZVp0KncAc!u@Uh{iP^t~CE<O`SOd6L6M_v!&*moPXtYne8`xm77@LleXU;f(2>47uUaA-1%xXP9epg;N-W<dN^TEM@?1^K=hi#KSzy6wMLg{hozs|DhXA2p!QRU^6MKGq`w-6Ya)+w554+qKM?;jAC#{9Uhw<*DLCr$52K}{XG~&!RKLNEhCtnCI%;~DZ(z!-?Au>0ETwN?ZWqy(6s-Mf>96ANlc4Np(1eF>_ej3<7^8B^NR=5_s!_w0dh+}MPJX08{-jlhlP;(0Q71gSZmX}(73&4EF=OD=`Dn}+_Jx;uA_^F3DZRmKvr?PuD{$DY=cme+-94K85x_pTjrJdMA@V2uB<YW(b+1|P3=}{c9Sgtfe+WkZ7$v2<ez>ljH0&{H!~r|h<_Nx)a%Dq$7@Me|2+CVeFsL5%=msWY9Lh?0RV>!WBQ%k>{tumhchuRy+VJjG@f;6-7}IY)qN0Xhh~y8OmX4;OZK1#r=%NjAm?bQl>>S~vZnjN|7+?E_7lfP;qK~vf<}7bjxX+#Y9+$ih&X%2djsPleX)e;v&k)fB9h9lwy?Y`BUHSH6b!dmG`wh*dM`2G+YBVoaS|{2JNANRrsrqtTCyYMDw>p<z;>p<@P>^kWmA+Eo4;nWm0O%()lP}XOV(i&aA2te>p5BE%F@U&q7)Z)%c|4k;`h&;%oU7&RAcHV{#^y~SLWjFI^2FM683Mk6-3c9G_5yRP<xM$lny+<qX?PDMO`0EkV2BB0DCCQQcH7_lvcmD(n@AE-UYRe{FGu}J5*_Bo9u61J+b09kYH$@-ZpBt#(+nJj#^`3iULV%hZ;z!7cc6WAO?!r7ddOabWWZB@S-`Ot?P!urkp?>Y=kdB;SPo1tE|yUz#D(^^(z~3IOr5mmg)I+X>dhnV;e%164tYLWO?h0kN!GP4`ei(6qS9vd{daTtq*HKf2g|eumZNGWtWtOWH;0`9cjhkWHxfnJEqgFaHTouYnV@fg1B}`O7-0yP1iu@Flw(SAlZb#+83z!Ebuv-UwnDplC4fV%KR!UOjElx`UgK{Sf1o73GA*)T3C&AP4G)j&to2It3Rn3R@-ywpV}O`4jc`_1ZQm<dTbPAl*&YU(0LAec0L3@wFFbAAckFRh|E#ut63d8GxD^$d;(L3dA&yvqereVpb<P1EP!UP!MO<SM*x?cy#s&|zc;2mC$<MmB?YLV(EknHc?E|+Afrgzf?V8-3^`(<&!3EO^Gl(sk35gk>|HTOI|yBcAqpmwFtemsw0>_Kn)o9o35m8d6oOc2BO$km=UJmVp4w~kDuOLqpQI_u(Ay;Ry)&tghdcQ%tans4{*`M7vG6^)hBLf(&EPri<zlSkr{}LRxqVNDIpO6`zji4+Da=0y=q#oe7y`!#b|vuj{}ek<_Y6UY*YQ6RYS=MSEys>Bu~Bzc`Y0fQT00Z{Bis<4*@=*TE$T0b_}(joy7a_$L&6%G=VBh-tR*48OE2;NxOUztX}%fkhi$Wf@;?@Fj)>W=g(JElg@M^p<s8$9#>Qx#IPR;9#=vhf6w?cpf!YpEe~m?%JCntV-kMg@p74|{)w&-@jz&2g)c__%g6&jrj;{-<7O?&E+6E9rHgiU$%r7hHgFcCtEo|8@!`xcS$&(0w%wBre!S;C#(_bqL?qeHpPj!#2S+mLauLf@N)$Wo<(@Bt+o7i&kcY6#>Y^*?>3Sjn&S@&$%{PF!UM!<24S4C#;H|va{XB9&yh*v`c7l3^!`eKdR4F=&0a2d;qYw8-r>AtbF)sVE8nOGJhHcliZwot@L=e+pByhUaR#LVt)^^ofE<N_aqhDm5!?c+h52)39Lc)gMccn!83M4h#dH%oi=jzE!+c?ic?KLE=|F1DYLlGsA{S46b8LYk@V@EZ?LN0zYql0t}?`5#5Z;p^0{u&5l_*yNl-BW;y==<KDV2<*wig%d;l=CB27O~u~!af_Gss11@8$OZbw0Z3rxK;L@S9&h`aaTAT|rxX673)6c-N3Qc?y>BU(sDfZ|!D5xeYHz|dAvQQ6=!Ta+UMh57QA-zi%C|owrm)dVid%FuXO)!X#tS4{9Fl(aYM_w7W4l^MY_TbKuEhC*`j0#;dvllKtXY&L@E{OGa}H1{TQ#d;N2P}CS;D||03&Zm>r9PS_<^G3OW0`>S&hw;PZG7DL=p2X@Zgrb$7$7%d7u2Md28@!IH>*s0@{txUakvL0Z@a+OC!<mqpzb7kAC%LFjl@U`D9ff*K*Zfrf;`OnolGSy<Yaf#68)Zs!X0Ca&Qi<xaUwL_31S9))1H-?ONoGk=s40&~@)`nA&4#_boA|;Y!B$Ee-#^h3tfk5TC{L>Ue|Gytr+4sxtx<)H6MUj*<Jca4!bgXgW#@PMYsVTWJLUzt5-Ow><!&R730S5##063((i&>a(+nTEa(KMu_6ra~65CC0eOl25JqgvM5>D7gr)>#m{BVycAkntQcYkr(}TmMk+CD%!uIym-ggX^iv}Z!|b$5STg~S$yC%jP3o5{wuSH65xwoq9>_<uRbe>ZQpx+)H%re~TYnnPt)2ct7i(zohHHN_9xDfwrzS^faEwr%ml{Cd-ytOki;Fv+i<bGZGy%?TBNW&5GFm{?S(OOYZstM2w73+DK(}$34F;h#VsWs!B*{Ixe*eBs_hR3CIHn4HSbWa=w69*l{?eMgY_6c9nLQ!6Uhpo~^CES`2ew7R{m6=uHZzD@!szcpoe#KeT8iWl-EcvNAIZt=FvD&Tm&z|t)mg3NpNFOf>h%3pVJP}STilOKnHeeT;|pZAbzNc^4s|~dUA@h0Mbt*EQ7Hini*A#io9AhsMrMN-y*EQ}oN>+`BEUc0uzf0myN0LA#y+?=vl@T(N{-+#*EZ|N;|8JGwS`%jskMczX)DQnp4kK4LYzTzqp@RTL4jF5YT8)oT;*ib>kuGT(hXzb8ki-x5`6KhP^P>_hl}xdEcuj<k@7G`ZQjkU{IJc;q*wk%a8i?e%x2#oHTf>$5jC`zy>~-TQgC5efO}pD0TL+FLBO3|R4#4n&r>`**K_mCoSG1JO)dttxToh?Q&lvW6^_RM&79+MH~_Hkw-FCA?t_SDb1B^9Kp*4xwQ7J;yzn0dD50N^3U|Y}B96T_lA`U!_y&&=U^?%-VE~O6xFgpQyM+h8PT2Loc9@awE&ob5PwEYzQBa)2Dk2Adt*){8S?gfmEuq0kCeNhx00-ET?Y|ys(SN1=7QL^dP35##OJ0MdINFv%;9mfrh&ii3M4SwIMfV!RD1Y6O)*^g1!$|a4tQN>ly*3F2tx%CDeh-HDF^UK-JkYlR^^n4HcgCH0!+qLeorBY3tkajy^tk#98d?Vj%Dg9$*s9u2uUFgNh>#s{w?72y;#Ku&)sDdp3+0=v&~~(M#2l*3Qws3j1@V(I?GXDC(M&G|!VRCU!sIq%vCR`Fh)x~v@5PU{s~Pq2Lp70EI&T0Z@9c!WSl)W)4|HQINvf0{>Y{SW_~t&*)-a`Z|F+-lK~*l0zRWHSq+2J3P(^<@c`y|2Mnf|UhIX^EvH}(QT6kK^pOphQ>7+sI#Iq)Eg6_F8YP`<@y^FxaOTJy+v4X8=z;Y=X0SLyUnPFuSSw)7an`EHD=6*Bf+&kcGTqyu__@{SD`}lU@HN}Vkl4Jtd_8YABW!f2T=aSzBT7I=8imMSS3UgpxVbtM$0XjZkr0;S1T`YE5ns(s&0^TU5V)P)sGf3AX{|=bI2UNgii{1&!8A`~H#t=aBNg8_RmXL9Q@!&G#!~*pVXMThS8g~y@R+{*iKzRf5WBn4lp$^K80d&=@)OWmi4em>o=GFqb0>N24%9K!~Lhy1|c(S&__3->hy1D>3<AupazktFzbqh0q-M3Q8F-{4kx9>ZngvUG9N4!3hgld49j5piiYm+>hZXpP1)=~_&I6Jk^Zf1YudADVbnsyHYQk!>U#q(pr11B<-?g^Unu%H42yK^w`#Iqd`9$ed4cErB63?aKXDF2tjhWY+}d{EDZHtlwUHGH2a)a`ahBYH;`vvA>w8I~#|5hBA+sO(_S<S0PH54N4ve+Ex)5jk~7rjeV>D0Td^vP{#iJiP7cP|8#R0b1T!cOGBA;m<+NUM5-q&8iae{@*AGr9be4Cb`m~KcE%CLm}TAzMNqM-va^BqM|`S>UB4XrSG8Cab3yBKDF(~doEy&`#v@v@C_NDGnT&2U}S3gCc?>%mEipY3TPu!_E>6S0D4d?aC0B<53yTwq(c~It_r>@P~PweBS@^Bw;Lw^*6s!1Nc8sdRvb29a{RG;?6K&0J$8{eW<q8m?s%}J6wC&g&0vyWZUao3O9fk#E^P5d`Qy90;_t6E@O7a+T&e;33676ng{GH#3%ckNKC4!EkE1G)&YiY8Su7vza~hclma9^V(dmyuGQW9%x`Xm?3CC0G?txS=xkAb=J=XuXt~b5sO=+HKRwY6TO%Hry0_QG9y0{Mp+`@2gK&fV0!z}JgwVn5`Uq*aWSi#l(<c>4Dr4XQ1d^CEF3J{9swrC*1N+x@CiZS~&#4&?5HX*N<=EsrXNTe3jR|q=mQ%ReKjz$$g>)KHHUc`41`Y%!TM(!Cb7XHw%eQBcbcAXsaD=MhqZ;6A#YWmWeJU5Q-QzK-ZK@&Icc$;;2xrN5}gKZW(dreU@(#XudE!J-XyjVOK<{5~oZ0k5W!%(pU*>Z@gvu{NmJfs+l#Zw8XVI_8c^C^Wu1K2TpQQ+{xL|O&oJjm%;3H%zt>CdI=*~m~w`{Z9gOXmE3%{FJ}rx)ki3j9QdmX9OoRu*mp)gehZVd3h*zn?ikvMQXKLr@ttKKWaX-AhVomjCckoNt&8qdJ-z;j}S905Qs0Mc^#<sFc4uJA+pBE-dKnZH6i1oL(?7xJaC7AVn2#C3grn#VlK3xe#Jiq|^|g-(98lYeO;ra9|~%Mo-Ky56i=u5i}O1o7m=vg4u#7N3kF-#H$CW++zG$dZxyPsdOuD@7wPN=(o{%5l^Bgvn!*w^Z*{nM;knWvuwigt^4CCEl^l+;~m4KhhvN1kQstdO0$-Sc}h0xRv}LI1DVAm0Qa0~geN>1j=uEDvf`;^lNkay^>*_eA0i!A+4p?HT@FKDQj=WG1fn9AgkwlN@<dVIj~IcNLtj-YsxikbKu-cKV4V-wqEDr^mdo)NRIT1oT^t&rG@qE%)GH9d4l4P8O57dF;`5w*c6zZe@((9LFW(&TiHX&6mL}Z^yJdCA{Pu^37QNCZ>Q*tUNr*S`w9A|@kfo&;tXx=uH6Y~H{lQ%GiR=@bHvtUh`$gtx6bODes8x;??DQ$LQ+*WbBIaqIJI(@Pm&bOpfgpe<N*SMG;$6WL^F*euNxQHq99-sAY!^p%4L76ou(>Dy<`s*&oXvXDyWI3115XZq3aO|N6-|qE&MV;f=r+i5=*>em+^3ok@5>g#L%*T<3ealSwxU6I7zPuU%ZPcqTj*;`qc&d`;7O$ZEYass0Xl9Xd_s1+S$+vnn@&V-eeKPlGb@2+VHT2GP+f&PL6H75y2{HhR~j~V;O6uejHvEV+VEr}{{#6RflUo2zyL-G?!@IPNRVQ8!|!L*=27p$=kkwa)kA9o?4zkkhuZyv%U8NMT9W|k9CAxcf|;XG!NlyNb?M72m!J_bY5u|3tHU}J-~Ft)e-S6On2Ze!S37XUp{%^*g-s>{ZRG6%U2pg$02R~2UiP)P70ER5BIJf;|08#a>TUJL^(0R2Nz*M<?SbX|BdNz$h(XvJ)h6?VSKviFyN4)%qWthOI$yO~MFPS@x}4x(mBC)eq)T6}W1o6UL@pTK`XH^_lr18HG$g0i>I}W`<c0=9iaPSvF6v>Sa6;fE0Hc@1ebTZ9S>3J$0|M-zeR_b4vj;9WdQ~)rLFQnEG|)3$9RQvur2LNbB3N6FSv!`Wk;r)StBDCf1YqSztkPnmjmHpKLGS=0|AKEntfw76)5)uOsUzqvC~iera6k!k{+}6BplMC4beZ%pPEM)p=g29m00_DFBu_T<$CahN;tg)h2+37QJ>R(xVe>_V1q1S_N08an#|7bP|MpFZp)y<|Xy`Y7(J*-GC?WiyS?T0)c*k?x7k%Qb9k!qVf<}tyYRBrf^3a+6(SudKrus*8;jbSriHaPw6LYCuy3%8V^pU!?ZSmI|o0p~<9lkYBZNQq9WPGIl+*zyzFOSZtL+550vYd%^XK?wPdNU#vhnWX!q);URQ@2ZAygp))$8aY1N{yoQ53c(y-sTy^&`%`TUC(6dotmRXSz3;!w1!=Q;?=K(DvERs6x)C%LIoqjY#P2`mqVYIQn#?wxnNI<tcUfQG6mr~_8dwP+_F)M;v+*K)3O&ZQHnZ{u1Zli4q7SBzQU$R=9J`Clly(&lq^D%*FMMvq^zkp9ib5WWAoZEYzp_WF($m6frdgyGUi6_?~#lR09Kv<kuj#4pX(!|^e`l&h>bmnT7g+pA;1xF>=ytqa8tJ-!bwJ}qN2@ckp+hWGVR4vbn=7gE#vs+Eo0~52s-^EyeqobEophnh%7&p24cEp3_iDv3z&zDOiPT&*wOqcA#}?l_N1`N7Zc18JJc5C;ZF(~84J`Y<jHw4iqN^NmpmqQU!qSTW#8zRV%t*Lb;KlN^XnsHrJmI16OohW9M*6jDC22x$<|XYnV21xa2k#dN!%u*K?U2VZ!$(P_%|{6m)G!&usZ^o{)J^^X03!Yq_q66CU~A5>WW~~OnL6TK9En%>Z-hEURqGjAptF@&HkN$pv9k)>h^&*m5mS_x3r1<*+%8j8R>cx8t!#+T9{|7g!az#=*ca2qwgNl87A0v7^31*H(>TEnkvqc1D8xi?37h;9;Zb5F|dZu6<(x44;U23q4ulzlb<=KmrATG_OMF0HYQ==#qyQJ5a9{pEil(<C3mE9rG@S~rV_)GrBKUGEp9+^N?#dg5C=|G;s#|<)m9*bB!6Xt4Zq7+R<qa$KU>&(Io3)@V?|)dFmQd>CUBV|0J8_};SD*I`J;ZaEm8)Sh#k{>>*Zf8n~wTM!(!pC)l&pX8uO77K9@kfcmm^K<J7)wYBO}mlm1DgEG9~HKAF#DbbaNYiB|7Pkt>s{??62co09&8@_ZJaO64I@i*B4n^6<sjIo8SQAb1$au8`{!Wq*SyONw<uNXzJElWG8z8tc>qYi6QtYorM;Fy_x$*(LwjIMF@Ezr^1M_+~hHf!U<Suf$Pm#F*8I2Dh<Kxs>rWTU<$8R&QHS#I7dD6PGMX0#$FL?`5iv*x+5}iT5Zkeju+FaB+ncWH(^Y32#&l1KI=C!EJrg)3nfRQ<9YR<Rv=l`_fLpk{Y5*YSO7HZT=eg6xj%lN@mn~z+7^WA1d!DD(a>%qMT-Z#@-n$lNzAy4BWk;;|)1rN9^t@r=wH??W)?%mg7#Li4yLSzIo$EFUn@s^ucCniQcpLI%sL0MtS;5H2*s0%FKNv-ZyM;Uy5<d|F3LI>3|8^uj=P_iaVG23{EaLRRtPp*PrTU%%fW4U)$v<KQ6JZC3-EeLU=*hRkgh2?`La+m}O9EzNg_DJ};1m<pE#MFMp+p0(!<ZfYW?@=DQeFy#RKoaw$M_a+ehx6k&>fJcp33aYS27o@!I5&4ry0XXmD*q@;)}#dg=xRb38y0B8VP0O@&gvEYThufg4F@0O^i=?2stg~qi=U349dyG&#ho(8oR6(FQ8DwjzybUx8^i8vNW9SYPG$*EJSm6&8a64W{y3ffwWc-j*sEMPcJZ4fLfPWrfng$<CVaR!j$R5TV4%2@?U0=1cF0+U5**Fr*0fFT3pPGu+r%xqawse655|I1_4Jnd}O-*?T#>@2kCLNGvD<vLIl1w7G2<{{{KNJ)v*<iQb9CnJ?-&h351&t%_K%~SmDX1kv8M*JP=9zMED@a*@#>K^kuK&KN~C<TWDh6Zd6;}R*TWj;C#Y?mwNvt*8nVT^2*d6zAA%>K2n-G`f-lJfuI=404C|K>NY@x@JicmK_Uc$lzdls-n&i?w#^_FBH!?yhsT=CrzLP#0siBz5aA?`1@`bZKh(E!EA-mEQr}zR#PgjA0C0_$*PoRpOD||DJPd=lDjG+2y>rQfhBrU3%D`+Ns<sq3gG#ne2S2n3+~PQ^x)i_j2rH%S_^1d)Kt4ZC-v>_1vYXL1v9}etKt)#6~y&oUH+fu&gBd8*?Hl2$N6%6c(4ugd&+R4RRdIk;D&Pg$o1~R7NG9jd2@*fv5(aEyZKibj8$A1e&(NTZG!u1IV6(hO=wjtO31;-Wx$*(hU~6Ri+~!!tMN6Qq*^)l0iWgnjiMTs6F&R$_-C0f9BBv`MU@-*sq!U&~$=<$t77y&{Gr+t)=&dNnheRnkgGkhgJOs{l`XzHd`EwYY_^L(@()~?g|3{$Z#AIQW7ys%)4jw>~75z%M16ZMz+O;hu{IRY*Ad0QHLHjD-@mKz<_Q{-<^b{N9*Sv;hfCoFZzrjU;m(+Zyv2%rNC}M+cEOTHJ?L9v-Js(I@lnNzZYxxoPA@{D+l@cyLM4w35t*@3ib|A<!f@SwG*0&Wv}u_qS){yMLRu+a3RTTO?B~GmtfNYy@5{$pKgZsLO7_B4w>Q>-~grh>M8wPTl(8c;|N=~79*)`#B+Sz(h);DpI#i6q!j7WQ*Xj*FvVI!G-eA+JkU`DIQGgA9bNu>;P(%<0hT3=6V6Q$uu-!5U1g}>6f<?=$UXW|uW<KKk_ge7qEvKWz5Uzd2lq;+$c)9q=1}rL(4!OFz<q<Ei}aGYkoY~_i7g{WWtyazc^hGj{-okqi={MszcW})I_w7$)X6Wgdi;9jX%S;j;GFG*ZL*V)0+PBi!f8%pVm3^`b`<&5H6PT~)ha|xXF>&vu)KMR-O;bM9b{qk$$Q0U{zr$c`Ch(*c(4W@>Z%jA@^hpB!SzrfimWyyD3^jDxJ<6ZsDUE_oeT_!lJ0CxMTAT?`%MLRS1to%xG~NuN8op3FZ?Bi?k+un31nq=6=HBy7(ILdk*$l=g&;*8jUlb$L@qQYM8|T%Wve=QvGL}5>Jz!+!1#@rmmonh@}Wq>@ff*><TQ^b`QBC;3=A}ju)%~GqQ<_67G}!dWhpUj*C;nM+DSxI19slqh4m;VKJsZsHun?Fi{`c$(s}SQ(EzYxBhcL^Sp0QO-rw`V4^W^8=9cazH&~{i+ShSsq?HoqTKF$F7v@6GxuzTuheMHD^5AopgbA2pJmL_wrz(%wt4Es}7cRaxt4_v78YfVJ0X=KUVw%g8Q5smE&waBVEBP`m_`=#E9I@d96Hb7)B4O-9pK>`6wtyxB3fRhvI}_<Ql`*BoHCW?2(xU=U`Xksq)twd>7!ACpn~CiHa<l)L%Z+EW7&_(9kJ#ZXVJIK6S_-c@&mrsdVTx@i;s2ORfT9?P?i7aBcbi^s99HZN0d&PDNM6$l<Hjm-%l)SKl}8Qx>n%Z*TRx13f?y-GefrQP2uV95=Vt~jY;$@M(q?63jthMzr;bcLOH?2i5CO!?7kinhosbt>yGeEp+L;+X<XxSMZe%MJL*?P6tu@N}Cn-+q>2ghdAWla&SO}G!5udJtxp=7z%#bg9!5V7QshSmtasEN{izeSrlZ71yY)av4ZuYxRYxCogxe-zBs)sr5?*8&no3Cso@0Z)^*&VKy;?HNSCqhDNzI{H8W(eoLoTW_6wuDMurM1F^xaxj9UTT;JMde!4(HjokMp^UGA)e7HOdPmS!GzSA4VqaXI0B5?lh<k`tc7Tsyy9?6Rmln-WZpB0ktdTOl<z+*&l>SL`r(nekd*Z_{-bf&Y>)ASBg0ahsQzr=dN6JFU(#R<h_aDxfZ8x*Bts6NL!D5zEkE%~u(1Iw6Jc_XLR@4k(oQ}6wcsD{SLycgq~RDv6#X%emxiunoqT=G@5F{4qh%&b%qRrc69ZM2rJtzs$%&k$!RFFDx$4MT=6&C;P$df#b#U1dDQA2I&Gcrgcm)1J-Vkaf%1~gjR&itjAdbQMpvO40RF3F?fheH2hmy+jn2kR+RQsjE(C*4esq@y9Ca7uF%`gF4o+73(sP}KXgsN6oFYUv0w++n$9V-GmF7J<yc>+lw(zU9kUZsO<Mk)rfvf&?*3meXrs}<QE8$rA0!53$X2BIz<_o%6n>HKIMEyh?kkDH6oX-IDL8Tsc=YeZiL_K7i~STyp#drQfm)!Sf}^9A5amVRhadXxDk0U8qj*_<s#JUdIzB~9=}xkBk9sYX--i@_Ct6+wF)%*K$Fz`{zj>5(^jn`W9LBE*GnT)u7D&r>|y(-giq+bgaSeyXV7HxfW1O}jZe(X8`7=;pau=;bwk)<RHI=&tAfR#_f3rMHw!yG;YzTXcaNO2#3EsqT0s$py2gL-&0E8)t(IgQAq<CPVFn!1S3(_g5Ac;YHjDJ}*R>IXWN;C~d_0!_!b&aL|h!A_}KJL{2HZaaZZG`rmqk6K6sw1}T+|DcwrVZ-=F3Nl1ot4HZ|bmEXjgP`Z=zy~&1|4vnmwFSy5o6nl~T*WnPu&v`v@VXWe(Af-PGI^D8Z3KmWOY;}*#ZEV&jAh=>Tb#1&6ClBG2_M=3-5bF$(Lv$B?MR}f}?-!TG!BXzWo!*ayeP<eG-?D6LTOg{JxMq!XmC-x!wsFy}CvUzK)tm#U5DmKJQ_I(mAH*m$aC6>PfFhCn^WwH$?3K4Qb{f+d)pW7ULAfwyqP7bH7>NcZ2%ob@dncnsEkoVvZ!Z+9oX34UzK0uT)z^D~7{?gP_A_%(CA}6^&}z$G%!-668wb0!iYB|TEw;b@S@o6=xFSqAh|&m{Dj?_nrzzWTNPj4Cx8Z6B!Bey$S?j2!E;%q1S>`DL!#|TydhyC)2Z_G!#0RZ=&)Bv~4cRwl<+YTb4pwd(<KCkD7DF1wiM{<LtkP_Re<X^LNVXu)#q4p08pS^7zPXazHZ1$bHN6@ExlplJ1t9dV*K+|e^m1}a%cWcAEKbW>xXlY}p?Ea4H5Iys%@O8%h(ktA$7pLVOv{C`86Hq$u{K7&YbuKqdWz}4mJ|s(yv_2OY}*rP8T04~`m#hjjglC|pOop~a)_Y4r*ZqVvb-K?uW~3tu9-&M@O+{&zD(CkdCIAYsLH8Rj*NnU+f|kWtb|nS;+Ldxf;ilHO^+DFc8Y94ufbN-r$Y@}M!_-OzWNdEn+mQjv*DKt0Pp|^fV<kD|DAC<cBj`CJKomMVlNBpq+J57XGwhn?@i_y8=btjM2kj@(bLapcOVB>i&sJ`EZ^3DiS>^u=aQCeJhhCW7i+bAD<lFcH|CUTMX7$DldWGQEbf1Yh30-eh`J1+`(j!Z>xXUITY(gCI0q+>xgCU;L7q+7tz2>(#Qr%646oaZn&D|g0IZLN?EiMvrIQ#T1~^^TcKz`txZ1*^ahGCKUq|Kz%hqz00kT`-BriEoJz(bGcKMyO@L&n_DQD7`ZLX<{d()^f4h#QP${e{VL&@G+ZIlWCM`?J|%?#`TL&u@Z5<ucU;IEP3S7Ip_gbO1iG``R<gHQWR#l|VyehBYIDgF+1&vRal@;$jFPH;Z2(o=Z5uwL5v+JL7lOdedAEU$WaC>~69y?$kr<W2o}L<z@&VB?Jyktz~7fR^x4!7o_N>c+0*{%~er*W1lydCz`L&gsn=znmPx)L3^C$g*R07XL4iT(^k>%_ewW5A(^!DiC$0^K=G}xxG*Z+)h3woT{u4|DOl=#zx@0oda%(mYrD(voU>((98|(W3nMyh?e8pUg^5&>B47_KEPQ6>$l}5PiyNGVWP2S@p~Q!&p@ozwVqtFrxe$EcM->n*Otx;;tXUncHrLG&E)CZl(}Lxx88g)s_?|NDKPWP^-mL5w`csl7oHHB)5L~GW{?=>-iHO3Oxh;s#+azCB`G31{(AHfO7D-ycnT|AyRp0|ak8HQQm=Q<Qdt#KE@VO9WlaNvi*s5PlPPP846D;7x+l_?1x~Rw<E(}FFo|V~cB2j4Q3{S_!$(WRmTkXpJfCdL*Fa4ZBA^`WP8Y}jbBOIILPOEK^_wDqGPkB*$n8aGJbFJ*?wD1#8xh7oKV>7&0)@u302CT~0eYrD`k*P$^gF*n-{)Rv0u;>1ZVG~YRiej&V2o9qf?S}RG9JBC^yty{)ZD;z)<0peRX2rMQ_Xcj*lkGfA{&)5Mp}D=;|^D}_{LDHAKf&JFe*e(qk^vBtHs-geP=GijDu+_1(Z#nnb~1z1<hou3(0%GxLI3G+g{!|kM3P&N!0YGR7QtN3y7UqKf+#8kFGAvP8gR*<Bm|6MEHtI;TWGr+XMZLg5&5Eye@qxb77&e`;%DT(Pe4UVD=<F?jkj!zW<*Oguh1tGAp{7I-j82;_LOG9+6h0KBTxy%hvdDTFjKMoL*w$Q9Xx4!o!zhRwYg3)}u7UKpEOtO`W)=y9?Z`fiMl}V@PJ+<#rL?V^JwKE@{0PX{K@EOe+g}uvZ5TPUs>ELCjh<B3Lp}3cu!nmPHCyx)nGYZacMa(BLEkf+?f7+(m8pp?0~GAx1Brj1w3nt<b3Nso_J3N#RZ0Sgp~=tZ0BNbMH#NY9^YLM;G1jlXvQ0=7)(adUwW?O$E`Y2laa`k%AC0>)F}r33&>;0ERT>+kUJ1Y;=`+2n71-Wfqyq%J|xPc_D#h!zwP1s&;wM1it2>J(G18KLx6|1H16dSuzkGHcb<gr~i<y(psyKDJlgu+Z-C&82NhSB65p}i8%Su2_GL&O88e?d@P0j@xE`$Gw;rY#$~A{gi)1P9|!HjgfCE7*aq1_-$8a?@C3&z&)c$z`E&cQXCfEsDro+~I%1wp3v;`sXj~Y;Zs!LwN6Oj?#8bW9kartF#LPZ1ctZ5GMu)EAE+SuM08yh@z8`|QaL0hHHr)oo!p#X(PlzD~(Wi<4=36Re1lJwXSVc0akSC<T6E0fx04#J81PbSrB!CAbiY?u!Nk^g2c(Pnc)X-P-=E1#Mb0qx9o@)(2X`tg6DCBXNM;NZ#vVN0kA3f!u7YQwwSKd@z5~SA%TJ!}3NO7#AfJp~#Q`4XA7G0yT-jzw75ED5=moBEH^gEpjP?eu;Y7)q;n@*(KELj*U8V3z;38E4NaTCML)P(T|s<!LvNcg_YO-4t?o`1-;>ug)MH$#o6tWil1^%*EwiZKxD?(#Yq0AVyc=-(;wVuG6WZe)BFklI$EZLS;<dalPlV-@2%4-y9`uc_C-@RVUQ_sZHTl?+VDGtQYX8%4pqk9S2>P9iH1n8WC%k;&;7+qK17t4Q+Zp{9fvg#=rZ)?WxjGHixf;-;{6>R{kifow*tldQt5=98;I6u&`Ve0<1-d+@EhQzO%$93GZhm;eThtgwL265~#K5hA@43HGfE>4YbTCA9pDE8EN;P(%dCpw_HQB$D#H@g9h$SMg0phe3M>yj^a-Q{g2NAU3fz{}ey(Q!$!T<Hjxs46dDV<1yuMwXeuqfo0S7uF&506?lFsUUJXu`4Q|gn3Mlk7ARhXlRYFoWeuEMBtre&Mx`guI*5a*UQo=GCG-u#HMHyz9RGdCnXuIy&o7aug-Fmlch-jB?e3=&s;xJ+DVSAPz{^R&D4H$~o<0Fa$d0D_@m9ra;)?_vz-QOuE8~iAQwH-1ma(6X)M^DEFeux3Hhrg^(n`L$$PC(sbazP9`A$RaJvN_kBwfbU&+11zI0;5Hz>lJUUc%&I<+OF~DXsnS<E<9xoqdDg-G%$@2wiPZEPt}VHj;MPD+~S3qqtn#;zYbz!Wt4|?xh6-hwij}-=YU!w1+CLWyG+N%L=X4Q`>&vNmIRb;@HQ}x&ks#?GS~40W7`XXE?fLOuKjkix`4^pL6oGUi7iJ=mW}H#<tjc!A9wIROMVlO6f2ZJ5qP5wADpBC6~zmy1&cn%Ab~F`jKoEF<5ukRuN%XT}$crzcOlMZDS&xL>XBiY7<sW$8x1k*w{={XYtNe-veMlP3qH^idCi~R*q%-x<w46MLe6X@ZZNzOI2dzTC53eoTcgeOi!3N_Zy4DfZq7O7B1P?j||{dIf7d|6M~~|VyRG>S-6qPfzm^(rUzLxI@J-lDGZPJUKS#}P~jP*rL?lyCCK=~vts>@1Bp%*<jjk2IG@i@mecAeeg>(f&w*%Dp22EnjI1Y^Sd{;YF}mo5;Q7+l%94aZ=i9jQ2dt6-+2o48W`8{wz%(z`D$bz#BhAIC%)BmhjoG5(L26{G$%g^zNXEaP&P2GrUaGE^`;I?Bqvi)$GWOi)An^TmWpTC-9|zQ<mD4!A1cyYI+5?8h9JlN!Qz=Pxz8RZ0oGYx=L2S&Q8FPf)SPf7%_;EL2wr6aoU1BCpQEc`~+p#umO7F|7r#+H~qilXbtj0#R{!AA3PNpBI)DcAnjldkH!0vBS!DNB!)4|HJHqF+lZMOJF))MCRNt*^#grQ#AjhA@{|8!la3!yBEX`~B#rcloF{R9oP#*!1=-6i6(O|Z77qUXc#Lx6-!=3s~1@g{=cO%9dMNL9DD(<?UU8x1;;GL2|ImUBU@BQ{jRE&Ifuwr!t5Ws)u3D~DGer9}O{8`bV;+6$5rpO1Mj2ljLj<Q8u9_aP<`E>hUIDOqL{5O+AKWrYh1ct&~l`UlBnc;6_76mnCJ4kEqB!1h$8%?n`=4;>1Hg(kMbKIV>W{5~U#jP}|js@uV0g+>j^q_8tsZm^h83!OoLu3G_e>VL58t1#!s=MZ3Vc~R4lsMIj$SxLXT;Q+>vlNaM@(}qBBMKT8A0dH=#GH3>k;~k7US~?nNVd$Ru0Sd%~uo_>2JO*F8B6#ZB1a@xzqnOhQR*SDB-~^YD7LQMxkL*ppL@2wpYPeB2rdL*`*^B68kt1F{xqyh3%wN9mWuArogDq(|RpCzK0d`TO<6+O_KpZZ`1Wn8kpcTDIh{~7A<sOZ-$-z98m;ozmHo`m_YZcCTEvC)V8d?DT8@;dWRO}mIORP+Fy-s1;mC7ma`Mk00>orw;ECx-gf~e*dQWU1lp%H|G2hZgE!V>}VW3gKLh&~DhWNeWQ*FK^rzzfb_C>wxiKaZ{L=G19+jQ^%U2idG%yEhytq((AfKEz9?5Np`imtPI;5HF4p0Q2nBZAs3xjj>IkVriZfv=%=sXOZJ#7Lld)PLFC!Z`ET@-pG@RqY{qf@$yZu*2g*uK!F?>y#ga9g89)>nTnHP2KwP4I~>VAKHL}H-_9Tt)T!P$E<()%J=P{aFfX*=|6F8QsF~sr?Q5|oSfyZ#{fD1y&004RC*_U+6EX-w1>U-qI%@v8Lml(DqVJvI^!?7w!Ou@H3_JkEPyH(@lpvThX2AG9{`AsBLaP&=-=<H(-gIh#ZF0XC<WBX_8LJZ11f9!zt~!%laAy5i?@Go|Y)`BD5>@`pwK9qUlHoZ6J+%O4zla@BO_DZH37|9of0sZ;ry*LGT)Amy30hZT#VlKEe*ky@bN~zH8yGM&P)1Cny2@3V`|gV9Dyk%GV&)W7DQ<;ZurT|);$rI*{|hU+>G~7P#Bfo?v<j1H?DzV}m10G2K*X4#4p%rV_{Qqs@r=z;?R4+V8I4?<9W1(ae!n7;sc8|!5tX+k#g+PcZXGn&8xt{XtUBtW#}c)9>S_I31;!pRK8_t4db#Wk&Yiu6W`E-s<+@u(anLfh3w@4E&rDD#+Z21g;X@g$b~ya-OHV#^Sr#-mGSnN^Fp_+2^#;wN9UX%%ydq1-?o6~I&vZC4<zL}V35PswS?S%T(xxdXyjxje^7MYoA8$pT&H@26OJP;@0d%3(MHDlqb|3Q;r`tDU;^~g|siU5sY0qbIyq0zScDKqXi457RSlU}88Kn|7@?L*4R%Ek0*?L|lEAn(iSoaD~#`@FBDQ8HPFdplMiAPk1I1THK67fai&&bs}vtnL^D1MGsos@0Uiaqk(Iz-P@0uLfMP#6*<FgO$f1}O0GXt5CC!NNiS0U!gyNI*ayJXmnIB99VaSik`a777?ZVBkO@Y|%NKAc&c&qtpCm6>$t0jG@7!XBnRcm8h>8MZ37~t4dhh^g<M&K)noos^_R0yqZpA3X|T&E|V7F)MzqA9~PuRjDF&xq^~Mg4Iwr8Syt1Il~ScehVDilvr||Ph_R?-_HEMv2?PLR!T<~k9}1(fpkx@d1{ur)#9)e1$4kP-L8Wlm6c7jjLofgk00;mK50Mx`0uVwm(A^;b8JL&<e3$wI7Al?#X(4cI0dHHMgj|G=BapsHEn~Vm_9YO*oh)ZpeLLdYcd&cu!nEZfU5@>@v`$GQ-2>gN5``M}xe*|$Ljrv82_Jx}ntiXRX}^t~0l?-lS8M<MLp`2nhXKD5Pvyz<+d{f8@7y>Z-4~ZDI!yP~4l7+g&1tkyg_D?ailD}NstoffvX<lh2^kn9Zu@6kD@0kVw^%XcPfV>?$k)m!R(P~^Pw*Jf!Ev$lB9+$ahvobj5C?F2jGV(O39B5@ye#tCot4%-q>u}9dygvXnW^2~qlqBkQO-%w@)9V|LduF;-oCfo7QzI3WV2Pb(T{pb?{TBDotcuH*{e+9D3+Qyzx-Jj!vXWwwx?l6#t*p#Ez%Fn>v?^u4GJty>=>YiiY53I!fxqZ#3n#(wr_41)?vGn$;#inzQF{-BJ^F82?Oh);&R$ygaqxB7@v$0ojjfz`VM2|WisxtTh797em_8`<+a5qv!*yL_E1_u%x9Yfh|PemRA!wG{@X=^-Z%p&O+<eC3`WT1Yyn;P<OhZo?d;_P<K33)EGL!hA|q`lZT72?zcsa23@ltlg2F;jY`Z)Yn^!+B#JdXSn>sT59|!%?!F)`ihC`$!RshO@*N21Fc)@6Qb2^zS&$nUwy2ruEW^mcU<!Qf+Et{f~v8mhAW0bT_v>_v^5V|b~VTye)XSCveNfR4razgQC!@Q!n&ekfz(-kyS%ig~uJ>_@r%rZjFe3Pr6<p<fB*wnqOitw)e`<%ijnZ-A&%In=KQ5yV6IBL28&79s!{*Z1&s+E6czHFr2pc@GCgFYY4BYtD|aHZJ9<Zb~Gsb%~_eL}t2HBWwY1Qm}%`(Cw+!B!->Xo4gW>{tJCAXzK02^-Tn@eeCFJOSf%SJ{&^H6*nRv#~E6Hn{w7W}h84S}LW?>PgBXo{`UL5`$H?SUKjA25?L{ehZ+Ha?~J~pr-UHfGk0IC9@sxzGtcQecbGiD#Xh&B+H-9!dSCuL-^2|#|^qo+S*trZK>LIXvAsK50msU6Nn@QLoutZYl_?7p)t)y8}AtYFupgx#=a%;jR;Hh647`%uvTSO6eLWu)IgVXSQJFTdfLGjO190{J{U}Hi)D;9*@s)Ug1uHQutc`f(#^TaKI0t3ZK7LDT;uaJdxJBp(K7W=CMFAq_^=h(W&l^-IM|QpOnNhd!-QsgrXBvnl?jyINN#pg%vu$8%2iEYA%#HT8E1UR8V?8yhf}17qp*{Ix-@kq0QGtFtv83$zPk+OfcbjdMy6*Dtpotv;4+B{yJU=KV7fa=Na-T+%ia-#fItvn;mgsw!eB@RRsl|I*p1GDRhwzU{j~_F$C+7C$}6L>>wSygV^P*J<-Xz77IHc%2z4Yol$}Bg3%4U{WGobo!kk598Y_dWY2qunixM>LB#Td1IJL^-vu-SbR21Ctet7gYz=KUbzpH%kqoYD-OsPSJu?DZ~Ft3cbDY1v9MSEC~;uWRLk#xS`qrYsgc*1s;WQ`lQJaG?53{g5j0fJ^gp~X$GA91w7DI~WZ9bo98Z1kJQ2-#uGf<zok>1XKkKZO&P@y=NZ4xx{)I`VhxD<T#XfS!erg#Wk}0e6UDUnfiv5yk|P2ws>6!F=OIeewfmW*kz}M6k6mqTrISpZsCRUg(3tS2xL(&6oO*&_z`*@ZP0h<G;-6W4+MgL<SHEUM{&t1NN3}TzvmQc?4-fLTzwo5uP!^2guKmKQ-@qGTdkc3yd^G%T?lhFPHV%>B0v65k`>=k1eFG3su69X2zPSj%OuN?5~Itl2u5I8%S`uaZKJ}Bc-l9ko=Kl2S;FwD_#pkz4?`qUr%uyJdn6^<@hRGAy$o!$35pM?TUhyQI5VoAR}bJue6WdIJPW=(THeQ71fgBVEP9_o39Yx`3O4tjL<35xpCoyY$7}i=$Fj~(-1y0)2!yD3EZ79=Hunx_Z}TMq~S4*hwo66?O|WH4zjm<nLS*9;VjBrk}1Q4JKd*mo``kx%s2D_+(V`9jyO$L-^#<~>}!3+2r+J0&1@BTag%>#@41gno>hoZsct9^-z}(??O;Mc2((f74TXLRZtOG4bKdq9wcj7{m{#{VNjKQWljr;Dc;8YDReh%jWZ@=AQIO`0@uWqTyK{Im{a)BhPxoXM{;j-_0s5?)S|d3_20~H#EO8zR_#@0s`<~VA(=BAl85fs$0ZX+=srUkk<k>L>?i77{9Isy`os=I(7F8@ZR&#H&XbHsp#i74V6O>E1sooT34A@pA3UBr>r!_tSVOE=DL2uU@XB9@Rq7926x`*>Rx9NsUK0r3)p4;72a982SK|XiWCd4yDhcD6|)ws>GN>2w?$q>$x{+<oUWUrq@b9iwja?cV-WH-U~y6;ytgPi(iv<8*~X+)-PHjpQuTZkNxEm&&eYA)aa@#)-`X2ZbEwXSWV^scQrYzEp_XIM;htW}?8Mt*&0OQ6=h0^OELdY=zKdQ~{eD8V?el7^Y?v?+9_ogc-C{)!_+i|(KVurqp#LSg+e8wDfFx<$Liq0L-U8DqF0CggqnvTcXh{fBp&uVwa1M!IBfFfn}fGnx*ZKBbgzP<f8{9e2}MuewdttLy1lC|CZ$Dhx`UdPD!sb-;Ii5f%($!`b5%`LPM6XF|plBzva|8RLCIyP|{tHURr|5;T-`9D@G9Ynya7Z@V5~`U=@E%$Nh}=g=NLXMPnj8Kkp=88uXC1aGx$seNYbEV?o{!}3g|e%UxxE68T{fVU7_Au}WK?eb5123-DD2o!>ZqdrKgL?H;O7z+EJz7ohc0U8k_qwB~@byUnbIxG)4RyqrF1kt>pFG7lu<o$ewb0m$2ZW@h$+Z(K+_7=Q}`XrC`DkM(lJ-^L*NGMR<q{41NbsIf^LX_9tuK80xjB2Vmp;3;`{6nkslmaCqNJ^GvSry5L(-hpfkQB3u+Funknx(MucBBb#${x+}f07i8wCJ6`(hRirNPjV^(}hJovw3{gxgoL1en9iqo{}~bXnQYrT@luku;#eBc?}A^5<ms36kij#mZ!~g@Hviax#dY8p1E=*dF|SukmEHQN0h8b&wsA9H{S)!xwxAFyG4l*9UIl0SPX`x^N1H@&FaU(s$5r^(=@*2^^rH9il(TfQ0c^yj!gq5mr3sCacfE&x)(Yw7Ipc74+g~e&)&-6fH)`kH(gZ<u0O)(0`6wB=JB%MSlqg=u42$=jBj@<w-9QN1=@>sITO5NILs9oq0_^CPD=GCd7PP5=o*ZO?H}cg`1?sNG3FI{_KHkROEerqfBQ?orZh3AQT3|$>*_U-8rc#(dlMMif#O(rzaKcBt^ypdO0Novm1k5#9laXwQh5p39LJl94<T-H3qgj;w9Y^z%|cypbYAFOkX*_ZTRJUOQg2`_6LNgW*jpggE%nm4G~W$<SqQOIb9-KUw#RFV$$-#U$A@`5iWq?%078pO!Fj~wpX#`G5RcfREAN(HEE5E^AlHQt>jNh<ClaZIzR=1T6e9ovUGhun_$==b0S=&_7(#M&BtY_>hUEPW#a<jKLz+G|5A6|_S68|&!Nv#DBK;zp{PB&n<WxR?X<GuRQY_^2MO{%hB?0^^=MF*zF%>dM@htcAc%3xtpG~d=KEghaumf%LT+n9NH($-dJ76}AV-}cebAoEGWSzAVN7#*nMT%;u;DomkybF%tRs~!jUZB~ucrMCx*49L{|8H)lj6VCm%X`7kGsm8Dt{9cLw%0EQi?Ut?FK;7{Y{hlRZ)^}8;)HC6vv2Nw6_(8Roto>{iDzEJ1TZ}{_J{WmIFJDcpb}SLiV1$``9N?kH?dl0PR`98;nyR?z|BTg$=Oxm_9dweY&8h{iC9vtgf0s{v^uaH7RmWS^^~53-o7~+CTM0Oa4;;B4g~JQtwnV?6sO}8s!H)v?DO<J5r3xT(AT|8*Rqs%z<s)2rg6zm2d(JEie~KVYfcI7I41ra?gQ2SgyeaTW@*h<$bfEP<dMoT?pS=VL%>sN7*)#OZByr|fGJs&5Ybed;1FhY8NC#YX_{#q3SkdbX(07i0cUz3TuU;_1hog(ZWvSlyK3Y1=t!hiYV;41NP+jAN^*vwPDm(uEkM6J@@Qa5<WNBv-&Cnr;;CbM>X?XhX0#BOlo)c{5AqHZnjirS*#y3vfLVl8tN45j;{aNjG&kZDk|B0wNLhh%gS&$vi!bBxQeb(|!=tYaSAvq8$APCn$9oE1!o>~k9XDlR-VtL55I+Hen>+KR^|0@w22#PdRhPF9($L)uCV@Y53#`9T{?7lVw*5b!>Bh;a-RmaD&yOn`pR%F`4jOTLdd3fz2R7&#3%mtOvlgRVZM~iH58u*Il9|{hWArCS+>AT=D2$LTDzj!Bl%HckNwz=X@@n@Dte+}AkdBR<YkkQBhLIWa1~2_Q$(Dqnv<tbcqdp2^B9Z(tV>7hr1NS>yUvgJq=-*`$(pIg`<uCXf4rhH*cfRu`%si*uE~30`iiFga;kuJ)**9>b<P;Biy<gWznIBa^$Li&cmR|77xIjrQKzZ4;6XUZ?yB+C<5%oqEbT=NPvO{C^yt#NsT{EiActV~MLn5$w7Fa1%fbFnRK~v&ne-$CL*L2&S-1SJYNDVMg6QpfHk1g3k?KaMmA{}};N-m<+sFo2Z{3WurXp4$Jq@aPC#Qm}qC*i;cIoR>WXZ1AxanD!YNV38&%dXpqdg{)N(}7ko7Gg?nu^etQ&-)^YYh|Hn&>APK3B`=t5*8)qwLGa%R#W>>ZpGklR7{%|w2Zl5OmQE{2LoDsLR_vnAi~dD>UDqxa4;@tA}|rUR$v|O=neco${7x7?Lx^=cy!Yx$cXv5gf}U}i5+@K?NFjRE?dq1tb?~Xwc2`*K-bCck}Wfejbsb8tLu(jV%N?S$O5^f<fIhIE)^o63mcT5RN($KA_<K`A-Sq^QaYUS%X}P-y{9aft_^DqxOb`;Pkw7b62=g{*t)sZn@1_GI-RO}c_`4||8Bg%J5>0W$bZ+ON=|^Op#J<UoI=xcTW4aa+0Oz6vh<AP1eU~P*HFT`>XNSJCX<y-0Z|vGcvyaC@K|C*3M|hd0?@^@51$^G#T-V0%~`A*MY$0N9f1unOUfXzuxtcK?f%pRe=ga<F7ujSRu}9`-U}M`2QfS=7B?D(*^#K^64tHr!7yO$_hqL~h}_bYr)|*vsB`y)FFF9;EPTd=LJ1;95S+seCuR6UkZ;TJxW<rnN3;A{_Mrt#bpnX(We^N&8bzx<u@xw(#H%b{>)0!$fJ(<%CNmgv%O0S7cUfW3hLjS3;r}GYfM#B=El$@8@H1c=fIdlnGKrw&##mWjCZm~PX~7_=lq+MbgveNkrnhj0Y0d((g<4K&of`pi1hM(~dlxpg)is>?Xi?1`1l;LLcK}|&lZ@o!jiYWiA#wg)RL?7WZUUiqq&Mi_`_0}+fX~IJ<fY09!I)Tc2KpWye$<i|-CyZ;ewSK4EIciZRv@y4)KUUR1`7K=iBoJhM2ISw@Yqc_#K|zKcU`7zD1Y&q=4en6LoD!5GadS#G3WZ7ZW{!>f};Be6EVWJY09}n`Kj#8WN!9!cL3`%54c(tG`d29{h6bXBTGS;jh_G@;t$t_5LdZe=_~;2AUo*s>G!a&E1kxLGn^&jD2XLCh2T!?_C>0@N5rR---{phjelKF6LoC#YWlmic1G-glevLtT*I~}7?idTfFM!=No#CS8VlbeBv_mry2Q}t9{}YJx-f6q1v$dJy8pShEo3(E%9mSMwjG=Ek_U6?S}Z@@X5q1L@0aPCP@P414JhI}@iAD6N||bGxo2$L!g@T?2_&ussu`gIW2^LRys+WI3+{@l|IM~rslqZ`8jgy4xUn2*N!k)wr?{ShXBJd3T=0VG6-Zu6lQsBD>m=z(Fk$u?)dSs9X~*CnEK3J;4D^@d4Xrl;N`?}ioSBpExA>0}Z+RhNqwktux|UH%B(5*og>?=Qv|DQd30-pS{WJ<D=U<V}SnI13k)4-Fr9rM;7k^~~Wql<G(&0nnT=4j|tW6{ph!@1HWYaU-Zve}iXQ3MG3X%Snl)w&V+|^i<>vdN43cgm~JqqPw*(1bAaGivK#`StaWUS`PDR<8IeB>B^^JL+mJsij@9cX_3&<hF*;lxZHOwvV>$KnsyW#A+>D$E9?ew6y{ZPSmvbt2uo)JP*kTT~%pRd+eTLK*qg-3Of@z?O_yKSrr@R}X-6S?df@h1Gn&HCvICuY(Pt?;qk}d(5k#Qqr+jDn_@@YYlwSRstIvr32Yn-kEjwdW3WHq6*Nlq<{-{X5q##qGgagFV`p>N=;*D%*G^!aLeeYi|fE7rj@}lA&2%ptD83}F>UG=0D#k=V^iwHaY20CK{~1*-i-XGLCyP9BT9A*>cye*X0+3YGZaKQQJ?H{+oVrov1cRPvWQjJ^ww*=Rg_%!LxN`=Ph35(Q#He;@m1&C4I$w-PxlXk>%Nz~Kx16{Y3+l;C<596&IyVlXq@cGD~Mdi(vroHC2-&>$fb*Wuwy6}rlU7j%u2PC@-2Ue%0Ul$|Jq(PWfwboMRTfkQ6S0##gfRGP^(BQ6}y#LgcRlLYKF2DOTj&u(|pu`%<VG3hENwxuV8NB-J0gLvHonW)~WP|Ef}R4st^sE3lwEf9yL-(XftByB)S&E|6y5+B6O)_q9p(T",564034),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
for _,q in ipairs({{"Airport",20230},{"Copter",47618},{"Guards",16821},{"Convoy",11461},{"Atlas",25206},{"Heist",44655},{"Showroom",20155},{"Yard",14136},{"Market",33938},{"Gang",35085},{"Perks",14578},{"Aurora",9288},{"Winter",15044},{"Armour",7314},{"Liberty",24394},{"Story",19570},{"Motors",24388},{"Region",57655},{"Dynamics",27658},{"Geometry",153754},{"Coachwork",28461},{"CoachMesh",16032},{"Peds",52607},{"Venues",15809},{"Midtown",100057},{"Shell",10074},{"Wreck",5982},{"Scenery",12130},{"Traffic",89424},{"Mix",24144},{"Display",29414},{"Force",31563},{"Cops",25333},{"Teller",19676},{"Life",49895},{"Hustle",20460},{"Shine",7097},{"Villa",38090},{"Estate",114361},{"Radio",14955},{"Guns",39183},{"Boom",14919},{"Lamps",6068},{"Roll",6068},{"Posts",3230},{"Dents",13927},{"Lock",13270},{"Ride",23753},{"Boutique",45994},{"Arms",92446},{"Skies",16482},{"Motion",13684},{"Photo",22362},{"Opening",3838},{"Moments",5081},{"Water",5644},{"Prompts",10854},{"Radar",10349},{"CabinData",56663},{"Cabin",46513},{"Chase",50296},{"Rivals",3109},{"Career",67473},{"Phone",67502},{"Rise",10341},{"Works",39145},{"Auction",20758},{"RoomsData",44402},{"Rooms",3190}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=all:sub(at,at+q[2]-1) at+=q[2] m.Parent=box MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
do local e=G.eye or{n=0}local q=camera.CFrame e.x,e.z,e.lx,e.lz,e.n=q.X,q.Z,q.LookVector.X,q.LookVector.Z,(e.n+1)%600 G.eye=e end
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
guard("profile96",function() 
wait_(1)player:SetAttribute("InParking","studio")player:SetAttribute("InApartment","studio")G.estateNet:FireServer("drive","r91_fortress")wait_(9)
local q0,a0=G.quality,G.automatic G.automatic=false G.quality=4 flow.quality=4 cameraMode=1 setMode()
place({x=R.origin+4.6,y=0,z=1700,yaw=0})v.speed=0 wait_(3)
local b=rig.body local f=b.PrimaryPart and b.PrimaryPart.CFrame or b:GetPivot()report("PROFILE96 car",b.Name,rig.skin and rig.skin.asset)
for _,p in ipairs(b:GetDescendants())do if p:IsA("BasePart")and p.Transparency<1 then local r=f:ToObjectSpace(p.CFrame)local s=p.Size local x=math.abs(r.RightVector.X)*s.X+math.abs(r.UpVector.X)*s.Y+math.abs(r.LookVector.X)*s.Z local h=math.abs(r.X)+x/2 if h>4.5 and r.Y>-20 then report("PROFILE96 sticks out",p.Name,string.format("%.1f",h),tostring(r.Position),tostring(s),p.Transparency,p.Material.Name)end end end
local safe0,cost,most,calls=G.safe,{},{},{}G.safe=function(name,fn,...)local t=os.clock()local r=table.pack(safe0(name,fn,...))local d=os.clock()-t cost[name]=(cost[name]or 0)+d most[name]=math.max(most[name]or 0,d)calls[name]=(calls[name]or 0)+1 return table.unpack(r,1,r.n)end
if flow.profile then flow:profile(function(name,fn)return function(...)local t=os.clock()local r=table.pack(fn(...))local d=os.clock()-t cost[name]=(cost[name]or 0)+d most[name]=math.max(most[name]or 0,d)calls[name]=(calls[name]or 0)+1 return table.unpack(r,1,r.n)end end)end
local all,n,worst_,g0=0,0,{},gcinfo()
for lap=1,2 do place({x=R.origin+(lap==1 and 4.6 or -640+4.6),y=0,z=3300,yaw=0})for i=1,420 do v.speed=95 local t=os.clock()render(1/60)local d=os.clock()-t all+=d n+=1 worst_[#worst_+1]=d if i%4==0 then task.wait()end end end
table.sort(worst_,function(a,c)return a>c end)report("PROFILE96 frame ms",string.format("%.2f",all/n*1000),"worst 1%",string.format("%.2f",worst_[math.max(1,n//100)]*1000),"worst",string.format("%.2f",worst_[1]*1000),"garbage kb per frame",string.format("%.1f",(gcinfo()-g0)/n))
local l={}for k,d in pairs(cost)do l[#l+1]={k,d/n*1000,most[k]*1000,calls[k]/n}end table.sort(l,function(a,c)return a[2]>c[2]end)for i=1,math.min(26,#l)do report("PROFILE96 cost",l[i][1],string.format("%.3f ms, most %.2f, %.2f a frame",l[i][2],l[i][3],l[i][4]))end
local kinds={}local shade,parts,mesh,lights,lit,emit,moving,un,decal,tall=0,0,0,0,0,0,0,0,0,0 for _,p in ipairs(workspace:GetDescendants())do if p:IsA("BasePart")then parts+=1 if p.Transparency<1 then if p.CastShadow then shade+=1 end if p:IsA("MeshPart")then mesh+=1 end end if not p.Anchored then un+=1 end elseif p:IsA("Light")then lights+=1 if p.Enabled then lit+=1 if p.Shadows then tall+=1 end end elseif p:IsA("ParticleEmitter")then emit+=1 elseif p:IsA("Decal")then decal+=1 end end
report("PROFILE96 world parts",parts,"seen mesh",mesh,"with a shadow",shade,"loose",un,"lights",lights,"lit",lit,"with shadows",tall,"emitters",emit,"decals",decal)
for _,m in ipairs(workspace:GetChildren())do kinds[#kinds+1]={m.Name,#m:GetDescendants()}end table.sort(kinds,function(a,c)return a[2]>c[2]end)for i=1,14 do report("PROFILE96 tree",kinds[i][1],kinds[i][2])end
local function deep(root,label,top)local t={}for _,m in ipairs(root:GetChildren())do local e=t[m.Name]or{0,0,0,0,0}t[m.Name]=e e[1]+=1 local first=m:IsA("BasePart")and m or m:FindFirstChildWhichIsA("BasePart",true)for _,p in ipairs(m:GetDescendants())do if p:IsA("BasePart")then e[2]+=1 if p.CastShadow and p.Transparency<1 then e[3]+=1 end if p.Position.Y<-20 then e[4]+=1 end if p.Transparency>=1 then e[5]+=1 end end end end
local l={}for k,e in pairs(t)do l[#l+1]={k,e}end table.sort(l,function(x,y)return x[2][2]>y[2][2]end)for i=1,math.min(top,#l)do local e=l[i][2]report("PROFILE96 "..label,l[i][1],"models",e[1],"parts",e[2],"shadow",e[3],"under the road",e[4],"unseen",e[5])end end
local by={}for _,p in ipairs(workspace:GetDescendants())do if p:IsA("Light")and p.Enabled and p.Brightness>0 then local path=p:GetFullName():gsub("%d+","#"):sub(-60)by[path]=(by[path]or 0)+1 end end local l_={}for k,c in pairs(by)do l_[#l_+1]={k,c}end table.sort(l_,function(x,y)return x[2]>y[2]end)for i=1,math.min(16,#l_)do report("PROFILE96 light",l_[i][2],l_[i][1])end
local mats={}for _,p in ipairs(workspace.ApexWorld:GetDescendants())do if p:IsA("BasePart")and p.Transparency<1 then local a_={p.Size.X,p.Size.Y,p.Size.Z}table.sort(a_)local k=(p:IsA("MeshPart")and "mesh"or p.Shape and p.Shape.Name or p.ClassName).." "..p.Material.Name.." "..(a_[2]<1.2 and "stick"or a_[1]<1.2 and "plate"or "body")..(a_[3]>40 and " long"or a_[3]>12 and " mid"or " small")mats[k]=(mats[k]or 0)+1 end end l_={}for k,c in pairs(mats)do l_[#l_+1]={k,c}end table.sort(l_,function(x,y)return x[2]>y[2]end)for i=1,math.min(34,#l_)do report("PROFILE96 shape",l_[i][2],l_[i][1])end
deep(workspace.Cars,"cars",22)deep(workspace.ApexWorld,"world",26)
local small={0,0,0,0,0}for _,p in ipairs(workspace.ApexWorld:GetDescendants())do if p:IsA("BasePart")and p.CastShadow and p.Transparency<1 then local m=math.max(p.Size.X,p.Size.Y,p.Size.Z)local k=m<2 and 1 or m<5 and 2 or m<12 and 3 or m<40 and 4 or 5 small[k]+=1 end end report("PROFILE96 shadow by size <2",small[1],"<5",small[2],"<12",small[3],"<40",small[4],"more",small[5])
G.safe=safe0 G.automatic,G.quality=a0,q0 flow.quality=q0 report("PROFILE96 PASS")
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
