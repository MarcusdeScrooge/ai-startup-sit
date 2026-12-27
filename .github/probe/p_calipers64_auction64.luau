local PART={calipers64=true,auction64=true}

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
local all=buffer.tostring(E:DecompressBuffer(b85("D77#Bpiami0MxYts?$|kRIrYQxDEWEe-*n^`bPcCCL}gHtW*SD+Rlr~;Rp2O!p$c)#RIC?B%>wJv#+>BNwj(qRrMvLxVV%;0spz&!iI=Mc6WC+h2C0h!t|%~r`nwk2WbVJ1)~KZY{DRm!7$pSIg^wU;<D9VOlulywhYF#Z|i5+TbW@MMcg7gq9lO}<Z7{OF@AmLycSoC-{#M<>u(694tU@K6A2}d_&`YmB$Or)N+Tu<lsYJ(L@kxUgqbu<854%7W4bVHP_^34t60S|gC!c@3D0AUmf5s*R?T9oYt^^bjLp=HzFM^z4I}T&w#(z|wQ$Du(wCaCmh_NWJMp!cM73*^vdXPgv`Z&_tj%h#*BE0-mWTC0f*${&>a@q1r940Z%OGIjgAogOLCyAxFaimUwbyxCdoScA$~0qb=U@H$vNWSuRHJkjwYct)9@2Yp{;Xj%YmBvAHA{9gO*Ndg)~Lo=+j~FDwqm=HHV>p)g!RoRre$oki)CLiI<bncee20zY1JBA{gd3h?yJ+<S*zGLcfQ=JuM;h{Z1wCd+xd8dbKN2eg%L_5NEpBa4lGb2QNlnegpvoPsf3aRN)<4nM17``vb0th_@GomX+$Xl115tBqag!B$At|l%PMwXq_z1n+bcw6(F++uPmS+=Z01@ml14Ey_76Y4uUQrEE!rcG_?U*#S+C8u+I+L76lN)nQWoNaog(Hev*6D%CB(H_oAT$Y)~xf@Hq#bUt8u2&R*N;JGv~ipV;a`5tm5o*RxQpK)1>86YAwy2$2$(zne^6DEL%&_f!9+VEZ_yxG+i)YGBQ&KhXw{C0|WKgW0>C2Bl&8nU}pXdYgX#{_czrh<Rz-;-k82M*S#evXFBt}EJX;{h5SBtFYUgqQrBx#Rhwy;PTD13G8k80FXAkb^i-mTg0E~lOfrq)*`h7t{=L4=HQcLn{(I|RTp!c2cI_r*itW{(Wmu+_@XgmPqqlWHu`-1gxTguX$@5GGYph+YEf~(1i{+wSM6~34&-Ogt5lN;_$j3RZ%fPd_kK*E{q4o}q-4`M?*H&qy#@ecCtav&j*Nwd9w~BwASF$(BZ@N+3JPw_)_s_=6VDH@gDB|N6(n)U{d4`#xn#k=#w(&Qjt_gjeG_r*p-+014GLcW;^3pTmyq*css6s9ha&fZ3sqWE6{I-yTi{8fBolU57d|N0SH^;-?*?bkwX77y&&PjpDV4${!364~?5x<Nr!RI8d^Ewr7A>ZrFQu`u`X~v?Ek8}=7`|RSY@toMi>HS*l;#svyuV%5mRl}<1Z5d?q^W*usVofc6s$FU`rqzyg57gJU^=Zxab*(vPTBfzGH`5y5i=`%g))Z0aOw%-1lFWD3$8RUS6nx)$-6l&aNhOBe26ofeO`Pk*2l4UFI8n`F3(+=Ftl51bnmApZmK<@EYSkEmL|R!WoXt~=xa!-+jXte7C^ApVh_gnYtF<|s(Ix4%IFa>rAzj#~Mm26i+}4RqjXk3GX?F3`oY^gs6t{H^>M8d2Ev?#qy)rv}_8+2B`}q2fLg}p*%^D6db#AIpcUN_IX?cqKLOrxVO<|v^iR8Y{^W1lS<VinzQKi{DQI6e*zeeTRaBfy6+{b0-b+!{y-<&l?rwV)bI2DEkjZY6bUbo0jr3neA4xF8F`|J+9m|~d<u4L_2Fih8+xnM3DzF=fB+Rf~(BKj4K1*0({y1Cv*UKBSk<UP*EP4}PeJ$&psBi`19eB3h3Pw2z!3?lbJzRC^zxZxdsgnu*4ST@IZc#D)2RdHU|v4lM{cAJNa@#EpfVOD!IhFsHOC?VOE$=f#Fn@nUiNs)WH$k#o_!X-lk<1ZRAFy2Cj2FGK-P{C+qWWIyO##;dKoX)|~_&n@FARhh*cHu^R{@FsRuXp3-3vs3|42?VtEoeXq2$XoQcTl|aQ(JSTI@gN9V0b#sQ@w9Q5LM%vk!NErWMGu6ph5~FD5)^L2vRVqkirV{03|pWfz4BA8Bc4qOlJ(k7Sqsx!?Hm`NT=bO{;gmIBv@etDOiC4O0=NF0uD+{kAji|O0b}Wf)togwd-}oHq$1}uFbU8JZY$8U@~ys=i55|`4TFH1E`?X0tJ+CfB{OVP;x<Oia-e!Oe|1ANdzSoN+p=)0ZJI4L<c2OC`~JrCKQxbD5ao8f>H-1DlmC0_007e@y=Ms*INvA+!l6W$bO5r=JR&r;&&nVl$|_m(9o!G;NIAc9tewl*pW;=^Z)bzyYiOr0CtP4<fQVcAoc?UxgQpg`T=&}#imT8)GT@{%0*XYe03GowBm}x$B?EA$FcGxPkFp;g!*dkty;UQ78sB+J+IUnc4_S*o0QOn>55^OMQD>`hCjpC%g~i!Yq2{m#@1Sz(&bELXrc24Rut3P|G%X4hTT?6Y0Y2R4J@opFU=S9;_HcBwsT)(%wC8_Zcj*4<Ud@ZDI!PiMK+pg(!;T$6FZTwrjS)F#g?JU^1+!%EN5LY3#B^IHdactjBl1*n`x#!R&D--IvLjbKa4(>YcVK>>W#%N%@>SJgUK+MmM;&ntu;TP{(akPN^{n#R<*_U2F}mdr#9rCje`@;={#@ycxN+;9h|`ZA$~@lvq3phaojei#ul+T-X7U-zR>0#*g5ER<I`{RA{)v6Y?0#}I&V`cb_1F5tn~4vH%r+<*WNUmX{}hj_P)ldy+W1FSZ4ZKotHK#R)`X!;E64X>lJ!hiM9_HskI2vYA41W;)t>uRfv;+LSFBH*-81j35T;m1H<g*q$nsVxNZ|^!i*U{*t_>!_Z=77B-gR<`JID{^b8&^gi*0Ux(^=84Hv&|ZsRs~jY*Lnio80pSCwUZ8;}oiGkGW*&r$*IEduO_JOfo##Ec41%4*w)`~rRn=Q*7I;>M(~Q$Cf!XlxD-L1;SMn~)MmE{c^)hlVkesgT<S2XY?rjgecZ*c=|B<YKj@)`Gal4)kog<?W?nv1~EqI|jJ##CaX#vsswq*E6zyt@wuhbQcYt!oa~b6zknxL|X=mit<+6L_C`fgJW_T-u4N*2C(nU44HHx3w*P2!q7&Dh>Kazx<!$HA;#V`rZ;&Kd<sLC|5XQ4$i0zea&Qo<+}q5n=iE9Qqlj5}bWlFb4O%9nkcSAs!D<Y*i6iT__TpT1j<Jh$94bIC@Kih8HX8(k36E7jwntuVk*i6&SWCrd3<D!yo2iz|1>=&9Ul-ZJ?jy2!I%BtmBbyM8X<i3I9`f;x#+-WUjvzLjNVlO#ws<|x^$eSi!`U9ov*s*w@6A@~YGSp`S?kPVjb&P`OUV<RrLCS?Xx*B3sA+d%)mE(KOLf**(^hMmVV!+n>x9H8Uu9uSIhC9iutx7i%CLn630n&(ni!6Xg->?IFQeMkSku?qS~Ur0YOlSzezqE4iK~gXmy9+^SgzZeVD~E+S(D<E=oZ1x=4JI>TCw%M)pXWhwbeAMT5DFbREjM|ueIpC7sXf0cKrB<i)<XUO2xn!*kX5I$kEt&TL?5QRJ$WNukjYDkMl5O=B#4(>WlAdJ29=8rd2M~6hbKjBa|qcbG;Lr*24DEI$N79t{29a)*G^cRO?QJ_>d(SHghpZs=uG-4Y5a$Ye*~^%NC4X*;jil_`!%02P&nodVL3K8n%|^6Dm+AP!geoTr0E@CS2gs5f~UjaYaVI0-#W$2mys#|7vebs=oTZhA&M?I={}D%#!7-V!>ESb=5LEk>x8-TI+?Z8o*U!STGigMMSGsGdsC(>zZs`Fw4alI%6lYf2r-PlyvhJV_<Z2bXZ+SN)Hc@PT0LX-_!Y!`mXaOeDfz6IhXvI;~cD?ZsZ)vWr?iwD>g|q@cOxC5Z~aU$SINI<_81^q!33QhB$_Mn+{`=g3?kW9{|Ne=xV9Pd3UhR>q@atHe$!U#tUiawBPDUnI8(}d7%!-*n8M14&i3mHq#7Enoiix$<~cIT;qb+4en_|{nB^eVDEi~!l(P|K=D7JkA+Z)*KL_rYF4qXq3yMw?_j_cY~1+9q*m&eTz-C5am7%QePP1}3>zLD|A8YiWuDd8Z6kGaTxEmPfuV}UI^Rk0T(x>EJS)axHRhhiUIcT4NkCUc00AZPV=d(C$jAsqfecV1(}?6DkMm_vyhF}G)P+nEtGCkn_4P|k+xB9yXgjmN^I}Y9Q+rzTi+YE0bzWPFrgLqYty<UXYgK>A?2?c1m01s}I@q^1o4UTOS!UU8P@|Z|Gf!DY%X_y;Up{`e?sCyrYdO=)T2+<Sx>Ri`E))=jD;Hm~`E?^o(+Qi0gmhA4K81i1C1`*Os1zQsLJKg3fmUe7>ib!q7quBimg~eAn^`=$5JWd*Xt2TAAZpYqV&@J+mkhdP#4l{9%y1Gzmg$Ygjmcpo>LG~M5%+uuP5<pdj9@m$eGx}oM`Y(e8wY_vAke3eW5?JX5C{YU^$ur4Wx(Z#+8gBmece(ay-^HlC?0~4pE;AKJ{>fPTS$TlApl`2@%S+7<X#<f$`hk-*6zZumBM{R*YQ*oY{@O$&^apJRvrgMu2Hh-Ox{L>nIjIb%S<qo;%6JhZ8O?5HW*4z38k^YJ^!hE8I)&|qd0w@_nOzdvI8l$nwT7VJ4lbq&|rcOdeY@_eV8FAl=P}#YcsyA7ilD#oTnzb_eI^-$i3z{9DQLyqM7yK0$(32MA=#wqwKO6m5{cGWNR>;7L#*Hi+LrDDo*$v_#Zj3lu*sfO6+_5(cT{tDRO|H1{E7ngbh@{10qZhcrXGA7@+fWAvbL=NZ1<9{vx(TXY@9nLGPii`RW_-h@%JbgAxcKknmtby*NJ>BM+IQPshxSq$WUt4yG9b5+x9nLZE@kgc1czC`}@ayl(?Ip(c9*@*y?tM<LDFLr&ry!i|3&hLNZFd}iFljazislFED=I2(EoEu#dHbz+==Kp+l+=yx1Ro$!I5PM9P>acaWg1H>qH9=MH&TjI%87Rcr{zRpxp6qNz^!9Tq-H#|CigJAG6c{J36^kH7TgLVhE2#~Bm-w1NpbHn=Z{}jICID$O&+vX{8qXL|CaZ(l3oLq;&M+wJ~>}p{#w)Mi<y_c>JVy~pzHh*)!bw>JEa?bf+e?IMwt5&r|z_BxDXMZETvpai+-~<AGaC!)aU`4VwsF9ZmKMgk2$Tdhx1oPn<BmX#vAqQV$ZuW=Q*jP!el`Z6GgsU}j6kBJde6|INB$}G7+T-SNG{5~PgnN=idN~@s6p6l%`$GW$WKM7s9|E|zi7Ein+9s+Es28iwW>aFtZ9II6b1kRNi2!gD0T3ssYL09puG<#VxAzy?5*&@)kKNaCI_{f38|3rx;W9=Vt?CWb`6bn|x{Wf^4qGFm!U3b9^}b-iT&DY36ymO}_I0*nA9-r_R%aQ>_I#WRw~*H;uDM>4jcc?@Z5?r@zhYqre)yM^Xie{Zdp&U!b~ay<F(ujdVvoi!O>uVZ*F`SW`4XJj49hewhI$9g*p8g;alU4?{-yRYi!YKrij?NMEo5LUm1-*$4O=oyGng!cFB!!YS1$MU4Hq$0)7nJ>SXQwX4w!H&_`<;iECvCCWvoTWGNnjlp!5M&YY80C%!Q&r355_!GOOL3X&AG&YK*JZ8fIy&H(#w{*kannYSr~#tg);!5~>8HQv@Xjs8BLN2>~TOF!}#{R;ePoxwKhd*XL=sdv~_i=HKT1t#x1CTDv{G=ARlXTSEb$0;KtkvOs==4>5$};+zx!sNaD4Iw84<imEgrF{DCPJggYI+#se3oM2xqu8ABsh^ot}&TVmVdz$9nB1TY|ofMg;B~FlF0tZSIBupHI;z>+&aKZ^AI2RPn5<{Dwk@PL-9XD%-9hY+lJnvOi9d>S^Wlla9wzJyO;%P5JC}H{wDW8g#95r22Cx>E>5W)z0^AL_-$k*m`QwLtM123#r*JXFUz--3u6erTdcfPYPNijwJ-MQc+oQ0jh7uVQ(bs5EQ+mMjDr0+oq`GSNCgunyS2_EcmazY>fOi3}`WkM(sPACBd4wR<XfCmx)p-)0Wz8ymK4u_}2Px#49%P1GdHp?)kfuaAnd)3ERTPp8FZMGQ04o+ERs7wnW_Q=PHUByY8$z&A&Nh1*v5C{bNzB|d5q|t+n6}(;+AMxD5LXk4$9L~urI~#BNN=Sacl%H<z5UfD#f(T$hi4%k!1cDT}K`N{FwjMIOv;g|uOFp0PT~5#z!F3?e$ZmkIXiAU>aPx0okYKg>Mq+683hW`rFVojM-Z-VKLU4Pd7g+?rT-&>BfEsuhbyO}1a+#j0vMO;CYD^y6vlu#Fa(mR_z;%8lbcfzkDss`ZH}_#m_KzFMmR43=WaD0Db3c*Qnlz<zUlVRypWe-$VcdHH+8}+pHps_)d<}hoUemi>GtAz7TL{O<=y;kbq3`N=TPMfudLb>YDC8wODoeq~kk>^`MQZcu9xEce>+qiMQxTf%yp<)zYP5;-g4azZ@)PPfp5bK$gKg#n7&JI63P|AqB`#Ct1S}}Q#^ix|X{{AU(sC^cTy3snXa)3s^gfk>1YSUWmOZAnUUlF3S`*4RyVqkGc1wpTv&4@z?OJ_``uucr8jaRy`WUL%snKXO7+)X9aT>>Q{5l7Jo*Fash24@tcjr{{w+`rywij&=zSMGN!Cqdf9zP7#;f9g(uzw*L8{dYJQ=2a2VPDuDINuTf-$Drdy1yVPZJpD8mM<@kh0#g5?7TMK*?3wqR|?%0`>E9U(k`lPVTBv~gft#gzLaf=tiJfFYs-;EHHD;H=qrD|EUw)#>aaCRhRupHY0Wmp4YD{7qHy+4KvL$J$?BhDDIyZ*dJ=~s;!rl|rMO9)7j68KBD?cLnIcIfGT9%Esy%v<I4Kn<;<cj4tFrp0+iKGSoE~2MPX+SPgLd&A9v+xwAwgSe3)c{q#|Mz}zQGW-BF3%r^^oU0-gz)Ifj}M|uxSxeG_W4rpm0w)50b|m`Hn5E(5fiahKJ5k@lEv-d8B^fLHh6#FDddislVtsn-?vtiw=_aq8~@j*~I@UrSl43qc0E-;^~hSk!z*}YFk`*;=C+8OyNsQ^kC_mYL69Xdhh^t9`W;`KHP?eNm)1>UW4oUw|zeQH|0KLb<r6@-f=ol6vOdC#s(KR4DQ2qHeqFMaev;^w@&xEiEG$AXnIwP&3iE!k93WPsae$~$=;xL^6$d+C7EP{T?QH?n<HZ*B&Gbiyfdp8lb+gwV@eJ9R&#2qJ$Bwi*J)ujIxXz16SW#guG$_7%@)NK17`@Fvz?c|AxqS3l&o4(f2D9+MWJMRTJ}y^DWt9Q@>F$BCKV_`BC<o>6JhDR@K8&smg3nHDY1G<J1Iuay4X_{(y_9Hl-+fey*V3jleq#zj-g^3VQea(t$rKyZINoL@zt_=v8UMQt5IDsYHdcfTQ~nk5z0djF7jne5fKrQjq@OW({&L|-^bTdUQ_ClJ2djc+#2Ug(y!aMa$dA*OKMNm$$dF)0i439lv3=KJ?qQ>000001mi#$Bp{Uv#ZviT*xU!yWsK4Y&ZLuA5`-a^G6p$g$iTn=00e*l06;f{oDP-I3Q*lTbVVw|wtB3g)L2m|{yUBL5C3F|ovt5YJnj>^&wX7)(O)uJ1merWunGmVv~&{v0JqDQJ4jpBvB%x@6{k*>W8JT+YwnO~4P*3HBHg~<<4d%5KF?V!8!nnH+YT`HZGlVSxaUv}A0tlq5gu2*i%RfAGxaU%3e4dv0^{Ke@qC0^{EWr%d@)x>s~(E}G#F|5uzVtbL@|@pegt#)%hzPRk~z%$s%**fy?|A{mX}f;__xN$+*M)Rn95Q@X?Z}B7N@-qF2si3lLMjwM66=f9cWS$0iYNT{5DQPlb-)rE?V0Ur+z;_nHjIs5M{3i;`4h;8y(a~p`VWKt+xRwo7?dmy!GFN@H-J7<PJ!;DhTuXGVYe6hb%^@13lhxub+&>e0i3vT`TP%eOhglS-?xejm$4Z47?36<;ogz2}zE_4Yvu)J)v}G6_Qlh(d|w`3+%}<2s+wu1K|ye)w})2w%j`y`6fu&hfYtsEcstsQt4s#acl>3vaYUr+zc7=3lOOv7MaJkoHjqB<HDQaP<P$Aeb=MZRILL;5Kz$85d#u7a_+N7eHuf50CWY^@=?s)ZMZ0+i&uZ|Gd<Z2y!>FSz<RKNp_eD9&+ylU6+a%n;h@y37fGh~`<PjLZw|ySL-k*W*!RsaPu0#NjrTz%>dkdE`#g^JYUVv{a%I%+CpcHz%G4VAxL`Mz8gO$9(U(hqn9c#31+<MP8+fw_YA3wZj#d=pS_UQ4Ip+bDwLSIpucajW%-(MH8}UAq%e<M;I1eyx?}dS*E{vh`xb=Z-aOcZ&sq5UPuy3E62(m4<D6f#e`4EX*HS}|Q<gY}X7=bbK-xBOMSo3gRYw~(iNqQkauIarGr1-g8M2>UKI!G&Ip(dQ3ZUsPEl`c%+R3OgxFLb3m8|TtUCgar(DAt%up%j6NVZSi%7%w9*+7#Te>gCGOJV$C81ZUHKgZ9HBIf3nfh?t`1wB7|nP1Q+wc$A>z^wy3KYD~D|+;l$;Ro%Oi{e|Asamy*>$C^VArzrh7+MhTf5s_gsJcgP?_#S_SNDN(T$RK02ica}XS3IR5ELCZNI&7YInRqM<1EI}#!6PD};84g;i?)^)H9A|d5j{8Z!buZ~QbyLWP<grV(ikP>rn7V5u7T62S74Qq6@)l{#q~<ANKU8hp-C>4K8?^=%F_{rGF8GAY{SbX{GJpua?IAKqJx(g0O+|;K0smZ@^ov%YnjUz=izy=ncjVWF}aCD9>{aEwlM-Ri$0Q$_EW29{hr&Bc3s6Rxrl+*sBdYtg!-EJA^4{c!C>I7`1A7Xm7GK6PN`|p+sPXVOqP*k%aZrQMI;+Wlmpckj%`}>+)GGiCJN9ejJh*iiAg>bIgSwf!BqmDI+$~9>7%G6x=OQ?eZw+yA2MmeUMtWX_~#?q+vs6;TFDi6OZyy(4ZU+f*s(|S&}4ZoCYNhpvpmLT9|O@x)x>y;SZO5>NdZ`qmnqbp-VDC!V~NX_Q{#T#odcOZx?XdWU^nkQFUUi1k7`q;l=qyKFk6&PU}lbQ+NW}B(M%o50&#kT{Z$tHqW}*z8P1{|(517el>VE;>a8i9+FWU<B~>qxfXEC;0}fh!wEST6paZ`QJ7G0!lmbf{%!kQ@gOG28lByx_rw~@fGs*FRFUqYdWpe8N9f-i=XcMKKF5W`kJfdJi>EC~#sX<Lss1KkeoYS5Q*FS@T-7p0`7r^~T;^1`t_hg}!ZN^VsO$5!ge{FLp$C6XyJPZ>9XS}KeKTzvqad*7m=+Pg1ViPc(&(3;nxk&AK<Q$L&{hY^Pl3a_JM@*qD5x~MCB@3>EDovF<J-8zPMAC^VL&;wf0WNZEkb#s}*G60_^{N`{A4)ByuK|U#xwjoKPpS$q_f4{=Zp^WpK@T_VmkqyW&etW8#TO9M!}HzE^{Y6nE!YBa$T!}EY@v(vv5gj%4D--X23elswhL@QP^8XY2Y^k+Xz(WgC~v}XK7JTGEHFy+TDQZP38;%&4Gy!~bwP>1)#m_G5g`GDHU}A;fIsaRNNt&>vaw^7Dym(Y6}xCK{mC_i=n39}3y#6y^q>4XDyW*R(t8zsNPQCkT?pEZ{f)cN-7Wz(FX~QN2%m>YoMzN;4H5=a1kmwvaSoz7P3mS~r(%GKlv0BixjEBv9~mmDUC}_{elxz@U1gNBe&KWkyNbat-TV6p8iaDXl`^I{9I9E3J-|3O+O}sF)+i<{fX^20qH>c(W{+bOSPvNC`u$6nDL|_E7F*md?AsF(Ng65Wz|#TN)dEoaOziq>;=0~^3*yN_HTLeFv|m#buXG-{J-Y{hlw#Y+Eo|yFfL3Byp;Yl5fXaJpw;|!!e5ktiU{#f1@_?(X9|ax7OnXmusYyb1>r6}A*EVakNnF=<Vc!l+`fL?>1F>Qt{EaG*A~uZZB&k^-RuxLosijiBMlC8WC3fsla&a~$fcZl*KsA`a`LG%a1Edd&D)FYMdG`SA0he5S28qc9mR@&auWgr924B*>jWX7W9~2HisMN^zPlR;qPdNNft+4Q$o4(B~GMUTA%O5=aBx;6z+$QCrEaSx!6FRQmAz&tzeEscDvp=h1<O{1dRt1O^osUDy74;pEIt0*~Kl3yoC%9s<z0Bl{CyB!XN0-NE#>#e9@mTXwd`Lv|@!AcW`KF7hVdqoyISzw*6naN3Xz1TlQ79V;L_Zug%~Pa;gf2;mlFTt~|GhB2{JjX@YkV$(@ZRa0mguqxJg)vs<S|2Y;Mn?6EINzFt#<U(#nQ4lMB|+)NYt16>qH=Gsn&Vah}hy$7mXNPOGPnz%;OB$OKidf%YMngx!sDNk;M4xow3X5Wct(D;~V+lfSj$R@ppL%(t(heW!LGbqAM!1p|`$cot;eII-p(GSLnXu`T=4c)EWwC*r~VR{d$mtIC>ChZM`SW;kw>1#7Bt&Hq(N6N|z^RH768~DUXz6Plw6fuBumW<tZWWvoW@}KdsKaDsLBA^^mgKhsBe2ub@Qnq%jSV!3QP3?6in-yF`VC=Ho{LUwUwu3BT3S=!Ghp*5Es_cJE9v6duJb`DhNNyM$4b`74;P@Wr&SIbCQY^Wz^2XQ3pAl5F>>ttqd)7RCQ%#T1zXBUsM21i1(duRX$PGk3eI;--Ifyz5j`Ln5Oz0X6!CT2w#LUl9A1m|4S7NHiH9siXqmW_aTL->&Ib+PGV-U*)~9E{C;qSyr|A_+B$-KjS+92|#|qpD1Sy^Pa|<*PYR#b1b1<ebR|FZX{kuyM#{XHHxHrMT;bCOD|F(I^m42z@{n`xNd8@E;<f)4R3v0q|U-@sfp|GjiVlvTKvjc>XGQH;d#W~U5>Y<c5myY#}ix!i9)zlB9<pD4_y)q#gCL6#2$|T39QWcDgpk1W$%i}+){<CQ>1kIY`rX^3Rq$SR9}<0ce4E_(6|#=MZ!vHl5Nl&0LDmq_W7_jv&uYDW)VfS=E*H^0IpoF_6XX`WIT$IZDuUbp}z%amipZ>f&~JhRiIi{7NP75@NcJ0z%9Jls4ELk=H9!Kt`f$9_33mvo7pQIu<UvhD&g(BnT#ebkd&fs>t+rMr&al(Hl*yT-4R}`@VLS>uPZT-1wGYGZxZG(Ty_(o*hWg;_|2v^#PeF+s=z8?ZXjsAb0&Ekj8KSYbo?_?5%tq0;#&f~KV1=kW8XN(TdsLfy(yc)bdHj*!4`3pAhj9)la9lX1HEbl<$l<o7sWXmzMi$EO$e$|d-djbWPq^l(3rGT{{}haSf^X9)VS}pslGwnoR3q~9c4ycPebi((4#`}t3d_a=gN33^)Gs7vW;dh9Y&P)t*Gv`-@ciw#Y-sOlFS9+bgcLk(@A`K6lBY&dw2k_!*G%J%*#OqYV2PB{;vWh_#Kw}Tv%Y2RN*oij%gjtKU7S6x!~?6$w!E@I%Z2}6u9FXjDckT@#`bg0#Z{<#Zqm~wE`&gve9+%N+ncW`K;*FH1vUYu)x`F`4u!+mfvO;rOXAq3B3@F<*bhNU8Cs+1Mi%Bc*qH^F6R<Vs4+gMpgo`uhLfdk`mUU6_5n?R9y$hdV;czH5c4VuT_-6mBMX<*Cx(}GN*Z}KHP2&D+l#2lt0T*DC-KsNPzpmmVO1%!=_;sPeB)KhnBQK<3?KnQ{lmJQUCY&Z2u<w44Q$hosFl<B1(UUZnp7d0!@#bKgUEf|Vy@w<ufn3A8dwG+mR5PGPKr&W2KxS}$R<iO`XfTATw9HdRYoI;S)}1zhml|G_z&nF+i$OublE4oFZ4lO9*&m;5aQwEr7EpBM;wjMf`-(w-W2fB24+!$GtLKwmP9@&XC1}$bpnw%sJxs6Ihh}OLDQ<V?MCRo2T2n}uvl!NS8K_O%Uj`CmNOl-N6P^9^EUP&bbJnceeq*yq46AJIsGw((Bz-{nin?z|NKYS%NGlP1gVg(+8TeCtDJ}yBpaZ?TIBpRi+;*Y8|*)+EpH?^?EsrXbpdfhZzSgIEQ6-rt^a#`*TH+;i<K^A@Y}DDQI6+LO?%;kIRI^qU*5V)MBuF+rRrTG5ZgC-CsrWs0Wx*@LED1eFLyxOUXnk`?ubE*U^f+woD4OIG-@Umb~L?Wf(RD8r5&RpB(zb`w8^GB@yKRVAIG02Hl1V#fn9Ku{A+9k0Tf#5QpE^Jj>eY=o%8pC1PFL=b2P17Xe0=swapb2y>J4W)J9V<;W_k1Dvy@n?L+>23OgMgLk5w1NDUVxqCF)PCS}#X|7M38CqHz+6cj)FHy>qD_ww0v_bo)lON5o!tt8qZ8wBp70J1XYiG&#_|LF~z$_Y=m+Od>6kXLxhWgr9eiqF|%AIoE!s<w_dAW+q@k^ZA$kSeb)8-45M;Ik5b?m6%}W~EaSc0!}VCkbHUG<<LY3#%!?y<`*58`ga5-U_PaPnz_GQ!UW$!AizIs2oyr)9J#q>q*JC!677$BwV`fWS4sjPgbD-==fa5Q@32H1(MX<Cg(L;n-F58ACZiT_<1i$TgZHUv78)CvZ%~vBLLJ`u1G*~CrKe#<Qxdn1)bm<M9J|ArNS?vG;vyKD<z$gwlzvS0DQ%y+j$J;IHOZ|Xqhr*Koqr#zMQE@D!$jLjr@YCLKH_<o58hb+}U19gIINc?i8U^2^+a1&_PFV;&fq&Q48{eU`hUs$~jITqlMfCGB9NAOj|%m#%E1P(y2>&2Z|V{C7MGMOTfY$wo~Sy&AxZvIdTZ=jwD_MN26PjU9<7HG~N4lEu=fW16+umBuzxMjt*xpqFgBWhO)#Re+bR4?t$Kj-P(-s0fDAQer1yfyxjQ|L;`DDNi9V8oARY;rmlE0_lGK0j^>U-C|Q;M3$Z*@b}xI9pB|N`75uo=t~DSyJIEn$UkJ)WBs3vCW%E|d$blUJJ=jPGdy&>IC;e-_QgW^cygB>DP(%#TQ<fu7`7Yt#-bH|pP(r89iu5I$lmNa$;R|S{`r5xK&gh<!3{g)8oWJBfgEUWYxn?|gIli^nstjvhvxJ6AOXGw1QMFN;Q~)oDJC|?A<9y&+{5kcg)J67=aLvX8`M^0JAT#htCK3Rw;&T-iJ?fLnJ$YOtN=G5+b>^);$KZEc3WPZYW_a=eVt{>q11Ym{`x#UVnu(!^>h-qL(OM<UJTgvlk@v+h$X`hEf?;G3Z*6X<&J|zl)e!9el-d64%#>*1^)d))wE%6~W+D>Am7?qzc3VSjw2V*lt5^*jR(^#~`I(Vx%kfy60yE`U_0epFSp+znLtrcwFe*~u1dHm@Tz4YtyoiQcV2e0xH|D-PwD?N9s%FN8BmUj%23&zafI7+V$~=O-{)@DoxnT~c10*(3d|PNrV`Ik_vD>?C99c0c>gKdGi3n3H^;=SLdxmzhcpidKwR$vp0U<rRiQ=<cF=u1H$N*xUJMRg*(i+yn-*8|ZS}o!^bY#Ecnotkot}yd#Dq%&NT|K;kF*Xu8`U61Zjs4x5Py7{7sAbTNSon~JG^ejwrC#GWixOY8B;4p-yqR?&y+$){T8AZh?Cjb=6d#zat#FuJN_TLtKqv5#QFjiEpo5G`I;^V6(|?ICrDzjUR{a&Fj^l#d#eF)d^_1!<r8jUVQpQ;}IXGnr?vvCcr^ERE*5dbM>{GGP)n!Nt)zHHWLKC0y!5gEr1l5gG1`k?NGTzU(U=gqxMpG}cl=@|_72?RWBc@8J%?t()PLD0z@r2=*ZT4AV`IH7uhu)uF7(`p)l6bsLgOHXEk(THUF?_8fi5D}(aDZoOE`150F99LBfNFgKbV^c{z?CFOV8wZ}tA$3JzFh9ni0orDE|e32L@NY^q?>bof9!lB2jv5BeHrIlL$IjV-sfFCnx@3IZ6R3!f-%MyG%U>NVB||<`R!I~ALSMcoWF^GLu1G~xjY{t)urzrw090gJz4MtCkvBGPZQssn-(_~!Q>~ZxL*)%AUJ<kB#|-C{J8yO<?ZGSTipu*^RC3sB)7b0=lCl6vWg5;lXN09b)s2SG$t1iw9Ic1)I|tvvj(aVuDbY3iOmZ+%xj_^&kX6LK%{9juPE;%jU$JqIFC-d>6v_ZDQ1}?i$|COvdI*`ll652bjw6KouZ8OP#Ffl%3)TtK3I$vVOS#ENyBfVjq}Psjz}PO??k6lK{Q1(lL|AkAk-aYd}m3iT@Fc5{V^Vag~e#gbVM|1?5wl{4Kn<3(WCG*#R9gn^T?L;<lbc(0jNF?Tis0=XJO^xUyhrY!mKP*$*(G*(PJ9H#0V1TorDKym~8ss;$VPs=+*khlYNsk$IDFyxKMb2G>CuKB{;&c5xm68317Cgd<;?VO5dSF3w+{3{^v-Z1A_;4l!1jh0^230iCm+`f8Aj_t*jRBJ;Mh!-cuqPy$_lxnHxQ|ckg#jo_{k8?FH_!KE}1Z?-GcQcM?0rBB)e_7kHfTU&84T{;UcU98kCj61I8N3K67)gUSj{Iall70-=e`2q34;WU|)`!)UOtnCo;dL;q%wHojP2f18-iX^jSnWs4b3#@+e!$j59?@nC)Nl)KUdB8yNe8iwjH!`r=#3@CyT<q&BmwK9|n;M#<py;?MjL83zp69^I)Ji+(@#duIeZzGmBA#<h^n8gjOR8o7fw1A=#I>kKaa*ayl(IGGhEHaAzGbgsRxG=bdQ_b|c&xUb5mk8V>KLf770KMDV`D%n`=-yzOEfoF=S}PE+nga-#I4<&|2rMSTZAZN&ih1cSn6B90u5GWZoC%D%uA>KyW<|c1<|f3NpZtyC#^4C1Ss$zQcLAjoFu%sDffuLUf>J6zx2*LZyFDwWi;*xyJ7v=WL?<nHou*OdbXEu}b&a^%t{w=V&!2FPS$D(a0J+Dsn!@?Zq3cexXnN0ryz{zjHoMJ`yV(3V+@FVd7GI3kRSK1&Q{4p(H(QbI?#gLX{o^)hc;JHEg;4iOx6wmhP6Fkq4njThC>A}0jHjSRIHit@XZqHBgN=u0QN$lxVLV5mMJoDADMlyxeB1y)vUw>OfrwV^20rk>g!FexG7}X)l76%@XHe`ik7I6&rbbyIxdn5bXnDCn7!6?IVUKiwJEA_8yH~>Dd68eISk4<E@J9n>g}MTIzi$vM$UqQy?1@-r4^h-F<3b`s#HAZ_6T5fsZn2fG0mXY+T?(T?6(6{x`$$=DjvEm{ne56c5!1lXQ~zF~Qumr2h`E)Ver`8EpP<eHmFoR6g<w>!uk%JoGY7r!MC5OMpxI0ZGLo<Uf|b#dA$l*@X;*6vw$=3hI5*-Shx-*)zl%B0j$Z>Q5rqBSkMTtjr1ukNN79yJ3NZLoR#1?WoH@gohkwI3UOq6233D$>=Ap~w74#&QR*8>tnDY-9(_MO{Y^)foo<YRQE--{<XfZvHCv%n^RgZ`&;1y$@B(oyU2O7mrxrO=H5%Nr<q~{te{~$G<^MvaZP7U83=2-$vz-J}+&KxDM+fR~XX?C?`IWq)vpH$}y&8wC`_%IoVE(7v#01f-(7=7=~AQj;_LO0@W+;N4@*bS+U#pV@t)V?c2ifIiT)Q3%5_iptdTUT1Wm%*=E*x1;MMZf=Q;%uDR8l%}W#Ww5J9@)9a$D9CgB>VV;d@p4VfzL@^8w4Z{u(2Q6o^dWG85vXxk___gN>Gynz1{4RfU5uu&gvTX`milIpmdp=<532{C^MzjM?>gwezlPb@`4WVLS|o+dP?pkh|ZhO)5cIXQv1NYMcmya=9#9WQw5?#9aT&H&F5VPPZSHDeT>-n1k}x3IK|QwD6o0gu*_~X2s@2lQ!mR!VU8J<x#L^wcY%_wg`B1ny>p<aqI_cwe5+K`G6)oQ=j(vDCI9Cvs*aCZAExEqHj32^;OZRqx4z3!hKKIl^%ojyIEEvN`3N{LYYT^2$TtklsPIgO%b$QLtMn&!%*INhB(<{1=nIY19Q#SF3k1JfEI#h3W_a=DQPu9NuHnVr(A7TM(j(p{Bt6$O8>F*}DDhXlwO}zrmm3R#fG20>9cFmkumufG&kyc2Fk%Yz#z>e8LidCKoEvLWs-(-bn+wn~&<mhH&5=uL=)$T3Q3Vm=R4O71&6_ZiFtNAN?w_Lx!k_Wl`lSi#wk(km$yVeW)Eh!X2n=A@QU4zkzGgp*nb9D=wxm#}Rc;`x1uQV-H2<0gZ-y9r$POwXMr690PFn6PEXizW;NAhMU}=K7JaL?qTiG8|%rJfWe-B8I?=Z;Aq>PDm8p%Q8FX2m0V}{RKw=*onXQCaLD?0%R2V+Acgye-(!;+rBrb)%N!2+cu<xsER4kFc=k~oNF+X(P!)R8%ZDIAuPD6-)v!cV-KmU?OfP)!dB*i=ESGY4pn!a1bMXQjD)VJBewOIEDLMjeF4DC7d~TuUm;^r~FI&Cf@lU}Kb_Cchu>p{PDzVT(!Wq?7iASoR+&o6vgIz6l45NIBOx`&ht(gmk(11RNvt`Quy6g;qfww`lFESkC|fNR8ndP2yOR-%680ta=q<>0v;g+df8W&CVuq0BG;ODe7f_5VKUB(vo$GQx9rG7ZJK#vYBaJ9v&bU&Bdg;ZxW84NTrg!-q%->s-VY1=0=ynCgtv7sf}fuFb%Mab5Vj+O*$rsXA~5E-2Y}kth=1*ak&BpQ2+w0tfN5}7x<<4RK>AY>k`B%T6~v>C8G1bUMgi=CsPCO%rtbImpKsZ)gBGcZhlxhvSh(k5NR-gXEP@_9*Ph3?Jd={1^ZTLh#O5lQTs%Zbp4|{4W&O=dqk|(%IE2Pms|+)nV@v6|DNQ)Nr{(Hn0W7RB8l26)e;{R6lWoSBopr&R;`>$!X7MnQgGI3sMhG3aA$4M!QYw*vZKeMwH9Su0O=}oC1oG|X&_%+ByIT#jJo>;Dr;@<@TZhE__Ks;rW;~vTmkt6*Ueb8+WKm|a4iC`Rv<FIL1YrNJwE?h09lYY<6_Kl-Wm0)p&yhdv~+?*!q@p>Df@-7M+em6Er_#^7zU04iB`M?(y-X|1#!c0e5svFnDFfD=hW}`mcX#3)T-_Z&iXCkc}Br#T#ury@E|1-VU!pyCeYR(dP$^b1=upCb|sEc$D5xvGIy=eksq7o=3&7qE$+mXcph2ovl6LUc<x5B7HzHW7rWLnsz8uV072<QtaF^uy$|~MwL4q7GdRqP6J*@&pcCkn<OI4mCs2tJCL2f7>471#I-fN|?|9$=fl<5^i4Dc|PCH<bTmybYhh*J1AalGHI?W8C(|WNJs|cTwlH+OK=D;(1N|)GSz>8Q@F)+KwH`aQw{#d=_p({mRDL8SNdb4iUY4*O55>l8ZTpH0ls%(Dd0eSVpj1jKt$hrWa->%ZQ@AQE;m?o|QwUdN4(;`4jBSIladT3hk-%GdX8k8FY<;vOV*zTb;jd)N7K4sdS5*Fp5v$@yyb}cRn{(6M7HN5d+pLE&*RC7DE<dG)_DLD)BiDH0Q$d6!Q(&SHn0r;Tx^S7MHBJ=a>a*KNhZK!n4e7jz6jnRh#jZ-eX%yOyLxsX)ydkH_Av@A&|E><<;Vj1{_f=HovmIDz(X1rq-*dKu9)_G7Uy~<oDC2zsb4t7WE;7B4nv+PI{-)2pv`hA6nE=?dQ7#QV-jmRRldnjfS)b-^vcf5ckj;3-kYXfp_RJaBghgLMOXlyq^lLNQY;7hfI`e(rVv=Nbug?8n;DFb9#y)5By4L<z6Kruh&d`)uw(Qty{1`X)GCGO^Og^bucH-nrIL+DFWy{EBQKTAz)KS`;h0&qh~$@Y)J1N(}lW+Z=N-w6fF;YrP4O55u*LUM4eS86V2nw?wP>9YkAXnb0*<rIpvXL3q%z<~M|DdIG!PS4P;RlebCV_(cXUd&is)6xz8l}2MSY~YedW@Hu-+!Lc8cpMNqezI-~;a?>bMes#n5D>nSYmxXVQGq4M4iOPKh%H`nD%}$M<e!Xg<itqv2ouDr$8JXrnj<;vvO;)c0Sijgok=ldxk5CfbR%XI+JcsxvPRk!-I|M+DRlRjj{)(LG?7?ECp)~I&ISO&*sb*l7=toIGcZ`?JWo0tLA|}Wj}o~xFJKuDk;-a?u=*3+AMV>Uf<)X;#Nc6f)v@7xHuqA;<k5ySu~?tH*kDQV$meKt0|C^S0ik}f*4UBtA1=<UD4JZ3?j`%)yGoZBzC^K+xTYZxNckF-y?n9K<*bWYRRh*SP0F-l%07m&rpcsXv^g0^#{B(H9%3MD6vDI?g`JLj0WkD%SQm5T{WXgBPl3)80%W4r7<HgPk(zE{UZARJSZfU0HOGsWA#7|t$Uo#26_X4ZA7tjSViDG&b4R?r&n;>>dT&umAeqJjerKtUA36Z>SQmZ%@6G>bX&zP1n?4T9{AxxtEC7)Wh&xysfM`xo$OIDPl;vm+PwJKdI%FWDGoxYu!vCXD_9s3p78u)aFWYAO)F)rkB(5FRz);#|=BBH_?Cj(z{?`7{IqB9tY6e4qv(bu#P%wqQ%$>nq90yvryy_~Sbp{jCPx{ui)PX%@zbD7hKzGZ+@4j4cD`unJpy}h>ZFBjfwKli19!H8&POwETFSmTsbwAy>HWE7j$01Nhd@m_XR`9Eh*4Yh|9-JGREJSFkmzhj_5f6Yptgh3`&n!$I{CI`0?I4k$xDr~XW{IZ;>oSOfEFjBZ&~*2a_p}-V>zsDVP_!}pz?%W1=KZUA0p40}k92zbu}LN5I8*r)V#g4YV+M9KTjHO@e{SJ%1j(x-@;zmNij^nvRyF6KqDT4!f(W1yjhT6dpl=eJ<<S_d1}He-I&k;m$GrqR8BnsmS3pp(j^|W;1N#!e>CUq&V4NAoM$7<&7$rNZugjY~#u05^s+rc9YxbNDnc`bGS0-cQc-}K{W^)$BGa9bY)Z>J2pqoSl9^e5{F&m;mM(p{+V#N*?5vDztcbHF}P{Rh%JhZ-)HZQQLz<JP13Ev}NT`Eu2@^tlN4+FQ`kTB~cSwGOwzQBRx%;6f8vo>2z1cur$A{!~IZokh+1xNs2O;<*BZpAk_2xhV^pU{kO;xa%R&?>9_cY|7>#cfME=P%l%>e&2wpeJ106W_PfjO4C8T9>U6xO{y5Obg+!8{7L2@nC-#`ql}fV&KreOI~GJ_5ja-$Rr*kZRPHMapj(b&tQ=DN1I6#U`>tlGei*r)7g%&v1MG*@o2u+<1?95Dqc^-;P1`Z?{tYzInA#0-vktfwoq7r)Q_k;RmiGw^bB+ahBC9u1)Zni^g%-zjAmlz*>L-Vsnq?xuDOH;of<S!NW&;W1ma|t7MR$|<`R_S9$;-srPDuD-Ig%<VR8gPef{oJ)im=~5&Wsbewdb^LWS7-*=Uw>zKEtr%%r{L?Tv~o)3=->DQG{Yov0CA^4#P^DiYtsENZaCP;Gx}5n8C;2|d3GmF~lK4A)OTzq=j-WC!3WvQR<!{RdF50f=ROrb5DBUNNOj_uW{<=o*}PSfi#6#AlA<7Tcm`Co}cB$D0(G%0roSs;ar~Pi}%GkO~e`4N0Ut-)4|e-1Us62kX_Pjps1s2F|{|8(H7537&8b1jcHU%$DcTCnai|EKrDpdw-(wMgot)u^Qa<nqeu6=a|EUZaq@e3M*15;DX*PGK8F??P`T4f~w{?DB^I0a0fUQKJMacmR9<14vji~YBXSqLW*lKQfAV`@;48Adjv2U?UE&9asgd+6BWc$c$xxOemYKTr4H=%XYA5=+Nm8=w+rtNtOEtL&XzspX;0+c2D>yy7KPqrSim;hvA4=)5|#(Vy-WERgv^{S5lmspg~ad8rTl^c<yf0sMvy0G&h7`H>Sz<Vk`H)MRbwVp>330XJAYkPXy(+r7%?l%d!YcO=`=PD2Tz~LcBQE!Cc^NWz*|)_Dii>~WuS8rs46jQ0&gc3qu0_IRDT5*8m@mHDbl#n59uB%vFH0wSs@<S4VJhRg5k;!wQ7L3+w-M1xp+jM<%^4c)j{fx?vTvB2<L*DDR`pdf%wHtzXXh$gRVmABeUkhL(t?1Be|=ajJG6!SVSJj6q28D&U2SGuCs6!Q$7rEW<`vGq?kNi7&J8>>cL=rGh2H`+jy24!H?;Ug-fJh?U2kvlPDCKNJnk&4u#R<gh<iA%y6raWP<VlZF2cj23`g2W=_{sF;);I7H?NWsqyC+wrtDBY459?w*+}@m!DAuCX$+6+FVqv67!(pJXTa|_Ci`X5KJNlG0q3X0{zldk-^2@P-mW-eA}CUk5xbv=?h=PepB(EXT)hnzyhfG5**q0Y`!_d=4$&wvllg*!c8@NHgnv3wD(x^?J!j0e>^N3l_(cfn*7eC)~RiW1?+%(j<Sx0>}oV<sM+;hW7PK+ZzZyqZjl94f5&gb9-7I&p!Mtd>Wwlp<7Sq^KZsB?NM=yvMRwBYzB0{g>Q~ja>gvBK9Uo9Egt1U-8=wV?o{n-_F7{jaLFAro+bqV5doqZrwvSkEV2|Lnzje#r8i|B|_1E%3gO-v^7^9hvWN#euCmNkC7_XE&0+Mp+RD2rT)kpi20EM0?6o8zrWw`&gs;S{Sgrg(OVDv{FVvJRI|8t7WCt<0KYS6HO$Rw~)DlCnv)$)BcoAagUf*k5AvRIhQ2}z|XwA<vMqF(riWHo@7RiT$afh?p+oqlY)fM*<j>~wxAxkP9Kpai+2e6{hmd(IjfAD6s!IWU5{-(|r2elujd9JA#ZkvK}tJUjDr53@zZrBDOFXx?r(;fbsT&mxk_Rk%XLv~G3_nnvqA1h0|;^i%BLwJC$J#|GD=@xv__b_gu7a1!JG@wcJ_*u;d`iZ6n-2`Rm(If}EX8nV)l)VSujfpt@|0Pv-_rnCyTN@MJygD&wiTdA9o*PR!{P0jlQ8@Ava&7OgH3_>uV`Y?EuShEIW3_?d&Y;LJJk?k#-bHN3zc4NtcNf5Pk&BrZJq<27UFNricb~+cdAT*j1f%AN5I-}!;m%iays<)kw7#({0IW!Qp2I2QdB=aj1RxZkLynquF;bhc3`ITIXgslk7$HNb44I<@`*mBAKoo+aSMj437Ng8xn2LqlD4A+RLjcc8*oSK}ma`AGWFS1R$B}Xq_QWQ2AsiqLl1XxLlBUU}rScaYDIs_v&^#Ulas3sPHxX@4v6N<{Rk500X@xsc^;_<g!bYL&GhX#x9Rgw>XccYiYub~gxce=6eh^T3cqV%CeVk4DXy7xLBx3cM!rcgTxSfKZ&r}l<@x&89B{z4VD;QD=E%ps!<F~t~05k+I{1w)SzoH6SZCQETxUOS=Q@u%b_G%G3bfK75wf2MltXyySmFdH-~`pKBO<Y_<4LTGHPyRg|o?5|G3@z*yetI-`}O<4L%_A#l((aR-(-?R=eG)D25VMX(SulV(^Uq#P(JK%|)Ad5cSH>r*>5w2s?+X^Eb^fudp{c}Z`x2KS3tqvn}Oh@DYzcG__&RL6A(SRF3L#K^)nxJ;rv1^^f0y~E#w;)_}AMk2cLebS<ZIXX@-h6<2M$lAI?4NThX3nT5fCN_wQ41vza~h(lA%YlsXT>ljedj_@y3UpAoiWN5I{NNNtas3l-V3h}M4?-qEzLAuh7iFJz;Y#~uHGDc{a{Cwqa_C=lt^3T>Cc7@1sejxu-rmkgaHx6xOy1#OPkAXeG3WM=!1dvLk%v<@&Qc^IYR`_aKe}OK*6<LFu$`-d&H#&jcFRfJi!CPAT;h7HjMd>H1xy1?xR9n@Jk6{CWI2c%;S)06m7FsF+p}cs)4QKO;NU?@>v0`kUpc>r)__DZ`h}CfjnBuvWPrz0SEe&f%$JXQNYPLfV6_DG5GkN(uJYE$QwJPbc6j$Z6sWB^*HsLOl?~?zCa52462YCIvn@H5sB^hgrcCoGqftc^~D34UF?bYh6U_*065Wx4rh0XXv}jmp)|!n6YWt;u9vXRlnZeSSb_`gT-BM_ug>6()){+ZKoWofk%IbRX`P$T3k7)^7E8AtN82LK3WWGKs+w(z7<XbT$wxbf4jDTkcX;49McWW2JcUJPcPIn|$U3Ra+A?6_h(T${P_RaXF^hl|A33MHNbWhdh&p;}DzvMrQ@3r8oM<LFBS=BJF!{Fy_5X$`m2VK$q3*V4%(Y5>0YcIlXai*0_l`oG2l&njDgfer_WPu&H_-$}3J%4%8l8H@&LUIPN|4-!ouriDBc?hGbpMhu1-1q`mc{~XVfmdf7j4|d9F`M=pvHNnyR7KR5-)}4MU@ETMy4hCV#$_9lG8m0FFT8f`*##Kyub=|2c+V(-fH08ODAI*bVT)Ds(50=gZ;LrhPm3~Wb@4oi?@_gn>w#%7iOO$E=WaDxo8T2J$+R%P#2w3GY)Y)-%MaQ62{xau|~4H_aUbw2P}rpBTJrz{x#Ba^c}$K^ha|P(@Da$ON5!U4~u}-{CXEk>QEyEgo{B;*q{}lNt95JOdKBXit`2_$UI8a#&3*Eq4macAMy6;PhL{I*oHBfOJw_($4(pE`G7&hg)(F9NTrC<DB!h&jOaK&;nQ1zi~#s{sGMG)%+E#EFcUJ|bKvwxvUqba6RS8a&2qFyW3VpLaLQqnl&Hj(JKt0#T)#2LtzU-or|rfK7M2oc#{g(CPk^F~!*3p?&b5ip_)>cLOi&jW3Lc2>vJZ!nu@RXdk3IZE`0}P5BhEQBaln&;-|a?s!Nz#3evZ#31yF;3t_A+?#N+1xZ1C1tppB&~&D@k+zE-MyeP`{xVfsUaOF>u*Ih{1e1zMdi5NdBmRQYOx8lKC^Lj=vdgz;Q%H$zKwv6(hF5xK$BykTK3epu;Q?`W6fQ+MNF+8rmennYCI#jr&vrjV#=k-+R8Lte=-A%4Z7CJLk4BBtwc{*(z#jDkP3k)9g*#wa#lBj=JvcFR$K-E<b64NN(mw3Bu3cYzRrhQgWJPB?_Ys*qME7pUKh5l*cu(;4r~CE79Yin$|8DK4}z^^$3?xDF!ZJo+vfZcM_*p)lke^m#oMZvHFNc26CbXS;L9#E1c;gOJ>uSb~KE1@=%StlD@Y4F1%B1{=@@dKe4MJ(C`tWhQxm4>Sk}!i@%IM;&n{QuBG5u%=TsCF=N1l*?dJI+%y&I6yw~{I3?x_-lIt_KqKInEtWYz(C&4!x|V%kcpKkfhFbkSz)UmNajXvl=Yds_&*z8lcpRTJ;Tj?yVHEKH|4-#T*gOdX;lC5H7GimhprzLuIkd-+L}j`{d#IfdtD?!xo4Fc^4}GJRH6@;X%^j_F%j>n*``{AyV-@y)R@-Gz#Kj}c6KTXtA&1fOq%g-j>dGJ|G<j989j@;l?u3np?h8wA9p9hgu_aBVCuq<Lk7pDBV)(grJoXy0ouEAE*=Y+LRda2k~#!w9F#XG9)&X*uWp3aDQc3v&Xy=rAD@|B|JDX~Wv~J~D}#(=e4-6h1jJ^yS3Hd|e?_~x%-Nm7b|=m3L6(rsCG%f9U5mJ9&IdmW8J*_RSkof-MGZdnue4!OIVz-JL_ZtX%a6Re#^xpba?b**qZ%~oKUV8=14a|Xiq#E^w9A#;Wrf+Q^s3CD7kR5YiDA)2*Xp^=e`#l9Xl`<4XjDY>08QNy&ip~<21VcQ-!9U|zhmKCccmbyFTFX(-~nB`dl9%aWMLcVFOSla^+8bIs4?24*oOwv_LmC{7#w2S@|hqUakk?f;G5cUC_biQ<7u@45V4;x;eiv1^F#**m|!RzRlxjJTL^mv)LIN@Pp7hjYB-H$dAuNGh*50PIftWHO~$IP=Kq>?FBxB^kQP?XHJHLtUo~oGi{U9Bo{1D6P%=|EK0}%Lj$S%{xN<!?_zGH}*HW5X6U}Dy4<?s+xYDY{oA3r|;_R8EvH+;2c)UZ7H}jVyfNHj(u^*dXJEX>NQOw2^_~itkBhk#~*o#}}2Wg={hII8fUdPbAZ)=22mo@(Rn{DlKZAJP}z+bUJ5Ixy(Q4;2Ch7hh2+<tLJSD<H7w$|%o63$O;MH!xp_rIxbU>=Z`)9hd)y(XN9`4?8^dW!w_8_^6`Gn^fKK*(=;GKyyKv^Bx>aonJqr>qGB(`j8RdUuSN;<L>7)nF`x-IX$p7Qcq>WfOW})0=+;TxAU=iTm{fUaHTv8s@|lCph)z(w>*zR21kC`jKb_)?)FHE0JsKfB|KafO@gi*gS{N(aIZbjEH}IiZ^3m(kcnX0j|d6%o@Y`=3c62_G`%sby#2G$#&1<N|gG#oY@>6(ya$rzIU$oqQ5s;v3n;)fdD1{$j5AU^Y|uVk6Psl1>7w)c#Z@HrH<dZR*TF3<cWdthPZUglxf@D$(GQK2liXvEneHfUKWY>))EYxm62YLn`dBd$96m4S`BXvQv4P+Zq-wDN)qif!pAerd@0rNoyg;DBxNvB#b5Q)rVRk)_sJb2>udOhwlJBeOBDiJ;!wQcT?Rr4mt*?h_kFm`oC8Vem`Ap0YVwDaG~$v(=T%UCTw<uIl|v<<hB6!JDMelZ_-0aEOKNrl_}Gx#x{iJs-9!clW#xwelaSp-BZ586s#tGaGK8fudTBD=-(-^7MKB4(ihrwPAA-L$8lY6d%ff?&<Ii-$>~|m+;~Q1KW|F?v^YeMVp`BEY=n{~sI7p}tev*Zxme!~zHKv_y+V*<=<sNU7nP-XpgYU%sZyGlBqN>^^dX}Ul8s^+c&yaH-ibAv_Q3E$r^60l$rQ!nF@SCa!!E1giZrgHCIVpFE08gKB7lb`Za+pnykBE3h&r#uYos&=M3mc1Y&~$`6y#f+aJ4tkfRu<Na28CPDI&nJGBd^yPs>^eja$hJ?!=ddK1~pEDz=w~+K)m+dsMA5!6a<>sE(6*GEWEWXi}hRfvc2bL+?1=4uG+icjfa2NyIY#|x$&*GPQx1-zbk=JgK3Zf9;*~6`J3B{&GYpeh8h*}_81zi5#NgjZfC$CCpbQ~AmZbPOx)c>^Y#vJwQxn+(c9IdjAW8(-ni}!oxeJtEmwdo?Dj)bf$<p`VwTQiJVz2b)C$9Lx}@S!H3~LINxHz2)F-<`Q5Do6e{6G$EBo?J0C$Ri)+!m|A@sp}rzC7CpBgj7zjcW=gGb2PIdD#*`O(yKxD|QiX=0@<H3!klSXK~*3mjFY;dMCU0R8$DHocK!+Q5%5r+DAHL{XxdOtgK*?dPP9K`$oyQ7^%Bm-kF_cVj<3sq7B70Z5hv3GHc>OKkbomD(BmgGk_4564ddC<*_Q?-*}JWHNU#6_Tbt3GI^@q}2{9TAg#@JFEmY!)ZU*_+z#RE#v!|=PjMidw3<ALlKb%$|;2ksK`l>!bLN#+gq2Rmn+1a-9IBMAE9~%@$x;sP7s<2D2jNy6%uNw7%2XVsS{*R8t=p1l2sPIVrJ$Q(X$TU%yUw3CypnEwE`2MJ3REk@zhKUL{g;{um*X2I1Wa+$6;!$piXV<^u}v(7@12SZS7hKne2yzM46=rLr&<KME!t_{4f#CCjEWIJlL?B!AC$8cxj|n`rDa|(#ifx7Z(A{22!R!ij5nOwj>L9@0l?D)d*J|J~3%E1wh`KFi_di^T|4MPr3i;(ZfY{G_6g9vB&z6fB{rIWWaNUfAoJ-n}B7l@m75Rb(*>4w~z%ihS^vHQY(DYn^tDJC5YKuFC-A*#wvo06NymEEz<$ss0C<(u?LI&iUgWH+4CT!P0<c)0?2qLRlwqy0ca5&Fj_fEl*xLxu)~O15`oW3#~}s7dDj#b40V6RMoQ7kf-6Lj!S58F8)UX9nA)EyAJKv<S-X4?-lxP6Y%RHqF3ppa0nT$ptkFQbcoW7gN$RdKM?xn-7N1$2K=HR~VsuC&%$BBv3g1(Im53G022_TBBaT@U39lKEE>InEJCm=6zSnsk_xM%JbrBE}*|fzK7Ve4s2%{JZ{%-xAXMuRi5MWD&VcPyG!!AyG@y*o#x2PpL@0A|T|8BZT%MyTI;oSV~30u;aZ0ZR8>%L^j3$wZT0Ac>t1SW_FOt3E=ow4KEMCRMCFH9Suv!{2ks1Z%8)O32&ContLUQx}$go1y*HbcTGemOC_(S1QFt)a}H6H^`mXjD%G7gS?Z6h^_$<3B7Rz@5tI=}+K8v*Xjz#t8Skuk@vN5~fp#E~s{06ynZiNU-Wi;9pBTb<YFwNxZ1U=Q!M&)_lA|kRjS)DHciK<#qg&b4xKc$nvtUnOHje#EdHCg}Lfw2xW}VTV(rlJQs19V~^j{A3IUyfl+R7ud&0cU?IxBU&M2a$e$ZkbGXz&{{~%7O%nro?8a5qiMRy%=nbe%p`zs%B{kG=rAP&kk#S%BbXceBIRbFe0e}IUv7QPx2kFVzZh%+hjxe%i?PK=u>NW$Vd1O_&3C@i990W42)((U+_jzm5Rgm!WS&wBI3oQc?nJl~Kw}y`h9FF9PKPSdK5G0`7$-+9v?KR!asER;TIz0oSYT6Xz6sN7TiI79fp*G1sk69CQUI~3%sd(Po#fIh~&DVgfcXM2!tefi|1ITXKTy$UswmA(Vf2|ZN{5a6L=g4`!on{-Shv5QXovP1p+GpCuvEtck9`k|09vvH*G*Y9@@3A_-D%ZcyqqQc|7gePVonk9|KacbsjN_{6l2Dt(PloDQil{p}8lcxX2c|+^(Th0mUwKcl1*{i}KLdyZtVxl|++pbZ9AQP2W=d53G{VRFif#fTU#4m_?cWmh*vZRaiN-OCU+EYGq!@?Tye0dxi=-7QBm}m4<_h!!HoEn+jpc!0fs>{(f$sMKvQFM#=vR@2un;rugs8hO9upVZZ_%GAg~Q^SkqE4}?(V!KQ9j}sJ^Nrp#0LH1gLQg7Bh0hRnA=M7{fHvH(=~?cd2t$7`oGxjbgrCtJrL~@Bef3If%7HV9_bjf?oe5l@;+TE;LuPdiG?tmT+&)0yON#olJB<^onh^<1Pxf)+A&$C+fnLQ)rC(^L3@I@)&ERtjm+vE!2z@0eU0wfal0lyVPOpBU8kLwIl^@w57@@Wdb6H+EW2ohp+{c6M<<hjG!CV{0w1rB?f7fjjf(4N$`OhvFy?S8V-jwPZUO}k&w!A5A$N{bOe><r)Cw7alTnTdO1CUw(JK@42VyTan`vj=uMu&-mi+KF?Y3?KPx`8g$o|KZsEwT$a83nU!31v-2%xqNM)SQ@Z!8KnjkQY6dXs#eFeIh`o!mNi+T>F21kb%h4hfERA-#qaMC&+17UZA0$&zE<h1LvwMVfjSNz@u2KA<dNg(GrS)RdV3tzo?rECgkOm*{)Ta5cHI_5aT0rv<+g*y_uRGH9dAmrC@W*BB6W&T;P5ND`ez-Em!{UPWklC4O^(1BiqwOa_wUC#1&iq)>@^EpNLG!$-p*|2CC1UWVCDpe)L<hvC|Evy!G|3GcB?*5T;+eKwD^nWzxRrYyU)w!^g<xB$c^PH^g4>Hs&izY_NVJju9bmaM2lLtPxXpe!+PqNa=#1p-*J)v8q*!6-4uDsAn2*?Yw_LMERrJSjFb;4dV}4D|~)xa!#f25wrkOoWGt98mhhgH;?pQm0jh5Bd)PN5ntT=y=BHv^AX;(d0C8SSjk)eaA<fGknS?KYMr}!3;Vwg?7PzhRYu|{X`@!wd*u+weKgei*Dtke!4Dlh;o8koad0Sw9#j{SzTx^8H0@Oq;z7=G3}o^2GE($Dz`@?9)roa2rzCR$#x9HSNj`Dzm#fnjwb<R=t6t4Y!oa#`N@<t-N_S*D+UaGRm-Ts&~VvX=nec@YKR9kU24`g=0pO9xjf+JJA`yH8P-NhiHm=L9@DXBh9`I9h<4^+YgJNo%D*HXPC?H1Tm~^ffa=y1T(E0f%6hYD5_=WMV4Krkij;1Uvh;=<LRN%xelgrvuUQ1c6H`Zd>X5TT>SWB|24Tt1g7S4LqWIR(Jy_SAXWoo))5!Ky@?I9}Ul?t<x)V*^tm9t>EF{`7&}RABTp+?jRi4QuRpDp-8J?`k?<5X6{|{^LSjP+^LE(cFkMO%wbKoRlYEgKBQR|JX_M*ve-<Hz7`h#UCfs=xsEChootQ)mrh!G|kdk7q}+>c%Gb_=?es)XZ}O-=O2tK(3HJh!Ggj(@8DA|}&AR0MeG%&Ww;&p*0~Kq>(lOuBz^TWn@Y8raTVHEErbnPJGrmU?T@<lvTdnIVo@CqPZ?_52+D?4l|<O&6NUC1IyE2kI@{i#yclk?w!f+`FO`$9s4XLM)j;ou-+E=2F9LrrP~@`8K>mmv`6G5|_tagt{BU_BqU`mfk!sbm_Jw1zuK>#NHyZZ&6siQ|zD7jZfO~=t2^;4q-9~(EqG;#r*KDC->|-A;;Adw@7w`q`kVdZEbsq?c6EULw4vc-HZ`Zm?sJ-F!@T^(CiNTr+TXG2QLV`!J~J2gqkKD1xsq1LPi%VJR79}R4I{-pBy*D=iXC?i#?d5i31Z0jiTVnc~U;#rB~YOBhzgZ$GYGn^vRwU3i-va3g3SqR&sm)Lo5>jeRI-=jld)Cy8XuW_s>ax0VF@q(xe-t3+X9MO0R?me4#3JtlnNiFQIpK$9DJ=;rxxgeHR1^ANtXn_<r))<%+^MzK4tXTE<a0gbOZk0P)DUg~y&i<$aAn)||em>-+3FXd<FgO;O}^vwKVH<g&=-^kd>Ut^PK#1df08*m35tCJDY>+WT(zA^Ul{t$;}W^S50-5Z>fPmv1rK;9llgH{~SPGv8oUAbzBV0$LC~HA~=f#yK#|P&2HDkXvddD`vu~Dz2)kD*ERF=|OzQG?9#J?YZCO+YR&s;{-6|!NErc2Z6t0_@ld5_Lfp)OUAzIM(G)5n1vXA0WSkM14jeZgrQU_%~FTcQ9-5nVQ5%)u1iyg?cBngh>mE+^}enfc5S^wGKr`i4~3vdje7)+CqTGjTtStto~vunMhPyv<))5QskhZF`?{BZalD}A$2AoSci;8pXO)+YX6(BaDk6dzz}*aEx(_g}rJHdv*e3uQkig>BQt4CnNp4d5a$h7w;pie+RUcVpp6>+>(HUkd61YFRZXPxAFucNWJYjX-xeFG8Mteay_mRmju73Z)OGEhz6)90IzyPPXmfas%ELatQAYPk`&X;nVVH2^U^F!A<@4jo@y1kzA)SOOD#DA;vhhRQ7qx<NnPerQZl<LtGBii-tnp~re@eu+<=|%1mCO&<7EY25Nsv9hO#<WE*tn}<C6Nkf9%9Sg&8J_d6C%1d)e*HM|R;K-?`ZCO>>Si@xnoLC`yIOW}T@;$-i(>tTqvl>+FW~j4eY?6J^A}cjwaj{Pe<UZ|@4qg);~}~YV~Plb@feDTY@Z_#b2SX*sc5notJ`-$Ne~5j=~NuC>Jfg3E|MR|l$a5yD}`R8aI9>RB%OrKPG?W|5tXEFE~E`oKa^Trx~<B~Th#(Z`vZP1iKOAr-m)90ekx0TA70)yf&@qJ!>GKn#K;-k8P#pOCpnzim$$cnoD||qx0ieDjQ#<~N{S(;5_1Jb;za~iAS=V43Xmj)`nx}dAE#ZF`)&OyouXata<i?bj&+a5?e<9rAM|&xDtvqpiKJt!n~^nE7^DtzfJ_Bd58{9zkn;CO`I&Wem7u4JAD`lA{)p4$2)ci+(8Rnd5J>zuAkLFWB+_-#wm*@PK_WHn#+9QdnLee@i^)9T=ySW4C@e`(Eb%eo<7;JYL{8Fq`a}#lUgSu2#%&ToqI|bFvs_qdDJlb+wsln2f#%c7Km!d@Yye!iV3N9K-*mf2Wb$Z89kr71uPB!3D+-QGe}e57M-WK_c#%FaeD_Iy2qXbM1wC|)VOWN)R4QlnTI{tfo~uCuSX*cUmd93~EOgl7fDe`&e0!D8IxC&p<*IcYIkn(h@wiAx70Ye%wVJ{5tk6NorvMB15JNF&G|bjQ1gvE=+Y1^R7&C9MQV@9)1I(6zLk}%Hg*y#K1|}5=kTkLhK>|}I88h^tM5Bri#1WCU3M)i<qtGLntk5Wir6@9mNYaG*tPezC5FA611D-ZGG9fVT&K^IHC89o%_<cU3=?i(*{yNsouKi|HqC=C~I*YYTXE@7Q>vYDQ*4w7DhB<4wjKdgPooQU|ww!fYrn#)^HZEIjIon};HLPuRvzfj*XE$pZr*T))R$uMfF1wf8?#+19?A6<~H{&dKGtQaQId4{LT-IUdxQn~3+jNJs4c|{O@0}whaHloA+1zP*v-d5=8h4q^_-0!78xtLx5m>|I_sICbWSzCW8T$<o5w|F+&kpD!@Z-2+1H6DODlu017udb%%99GHcILAMD?|k@<cs~u-j!CN#=5ONqF0D-L_J0*(&V{Q4_K@iAp{mGaFD?T?lVLSA2<sq-Q&RW1^AY7HA)p-RV2c`^8Lw0$@eG6?-Y(k+}kv+>onO1rrd<fHmz-3z1pqWJB)$XdvD?tXAmQmq#4^;&Th8znGwN6N<0L0QsLi75{4X->}t-xN0UE!occ9A7&^MFu!;z&gQm)nnk?k66G8v>=pKv1DW=+Xae>jTmOn%Dy6WG@uuQwOt7HXwl&4*glZ4~=BrQSGNlH$io#_|((MpD5DTbiUM;e*Pi*nye<+v^-^z<kCyO+{`NxV47@&L~C>sNNEBn|Tz{)tHa|Ep=W>lSA?>$XbBxurUDeQB;!n90ywL5(GcVP1Mb5E+&`tWu?qKWPj-r!>3xCS8@y0Ko;*1_~0;p~Fs$lI3}GG=(Xx9pgOn&h@s*lX^Hl%W8DgC(aFNJxR%u^r@*Fm7}Y8_4~_3`8s?2)USf7yM7*_$VHzDx1XtF@*JEh<zXAU6e}#TQb~lfN6N8h%s1>~(~(M1ZL!C**42d-o}!%2IIio1=Eg*a#|VwA|HDMeV(d0w%|B3NnE2RS{|yl%HXNj*L`6|6gq31sUY?KRN40Bl_i|YsrqRW^e?CcAc0i8J0smI`q4)_u_<~3!dR^a(lygG1C_<~7Ed?NahibLbv2?7xf6;MI$NXA1IboonffhG}DhCAxLMm`bPDPSG!w*S@AM)P|2Qcy9sa}Wx=^B^2**)Eg+Z!^1Pz>X6#bT|3F;>ZUPS+LJ7dw?$=cn=mBr7cyj7bjVILYBM2F>I4@YI~3+A-YO4QefxF_D6?&U-?f#kd$8qJDk8PL;XUo-3%!@9C;MvkWmjR_5{0t|MtBrD9JWk%ba^%l&*Gzo??Hi@K*L-O5Gz6)g&cU$PWIPLo9X6B3D3(JF;~f9WU`#^k2jGu52a9CeZGMP=EuxJd#-kFeuaU{_{%x>q^><dg2+dnO!`qdn5A+(jz+WaVJGN^4uE-N8S3>*R#2rI%vlr?^M8#HSbmKcr%lzLt2<r$Qg{P#&Ue4Bt@5qM^_ACmyY<mr`g7QM#h29#80k{<7TX08c2$g{qL2Q;2zq@|B}N7#;Ztvrv-1ko+mEY(^0g`Bo{;VM>BxwW}{n#u{f6wL$1bg+ifH%UItsm()27C1KB`%W4_xoM(r#&kaUcQGyBCau|2O<qR+`%P{6FOz6Pc4Vx<}K!G&=<>`G+7?y14B}GuAnFd%G2C~6vm9nuxL9oU)TObdjO>uLGlwjEDI@Oz9+diO|Wf?75?7c9qPh#T&@?}MVH8!Ks;IvF<u*KZHSMwuK6n&&EZh(}0!$C@vARTnit1w74SK~JCLDE8rL=mG^(1&(4Y{rrwO0(<QKc7*==bO_bKj4W!0V|j1S|LI4%XckH_64ZKyOit;l3G?y-sM!w(xTed>j}wv;<|W|^!(&`33&qal(F(96i(%Tn_$O&F&e@-8<q!^PBKfpp0KPDB72u$my<YQSIXp1l(;?lN5K)`1%eo)6v|P!07&(n!}r1-^eYICsOreqkdM?*$RbOy^Zk?8obPkK&-wHJPjqZ-Iyz@$x{S7-@|1>#&Uh+oU}S6=8cxg5p2B2U^C**zkB*EH1rQLDNr9oK&?C}QXr4j;kx)pc$}})&n}LDB$R?n{1dM^!WDE@)CML5tn1FQ#$7Qr`!2yS{7@KB;3?Pi*)@5WI@Zkj-x-G*<fP{_&K4f5EXkfC<1Q@8`Z5NrgiUX#1cI8+^n3Pl*nMjcZ7MGLO7OfULh~R>iS0qsS3a;3_^j1!EwN5jwZk3}$J9KKelGUv;C-t(+Dmlg6Ex9hX<hl^q?ge8PAz3c>m#%nC&qxH4D7`2kzN{oIaW3{LJq9Z*2uVt<wp=p-4Oo<}53G{iuo5-l@1+7-8+acQjbM6|de^Qz(!P`4{>!6ah{6|R*IBEWU&?92wK~<<I=0nb8mA&Sq?UNT^_E-)R3#+$ZAk(`QsUrvIFyp-1ATIc7bSN`G<i%&9*;ULkqA^yNj;S3g(4N31W|?^(BoFqC}hdWAHQ1iQYHTHl*yAk*4*^JrcBCRZtFn~;)sM)6{70#ozD|`iIJ$~Ee^l+l+Ro7uUsnm7g|16{aRbGzqq(1|HWl#xN5HPb6^I*_~;nnfsqU7@Sq1Q%N+RDWz1s1=}zm6U7%go7n^Ks-A4uq4-ChHBQQ)r0Sldj1vJc{VXFqaEr7vjBhVrOA7Zeq)o=zaP8b2-989o*0Ui8?9BKe<I5Iv)d~7m2vg;4=@W5z%BLb7LQu=zwiCX;zwW!v8ltY3ip$a#Jp9+y;=cLt<oG6MT9Q5K)k?$K#np%QXdrC;zp`dWr6^ufiP85oTD&3#>#^r+I0!0<StQRB{BcbHK9fc?xL}j$=#t-n2m-~d{Pvj-y_5-x6Uj8H`q*FmrtJ1}HYU%z#oDlr4s>(q>{G-IUfA(0VF41#%q0;a`104J?IpD#vG_X{#tVo4~MZDZ{fTd+JZiaTj2rM?p7>Qcy8yKz&(E-&Oc=|?*vlMj7U6s+2)jLfd#i5)yA&UFSw}&oNhT0R1>PnW07#Jhd;LPXzKI=ned~UNIWoz}v>av0w8RreZE=xL{t6++~A*=wbwpOf=S*&?T+8LX1iz}IeLkgmDw6CC2lpq{e_)+C}@h+az{iBPX?~;}x5heun(a1a3T6{4lA-Q88HAaH54)!E5Tv{XPSUMGaN0MaJa0bh+qnz}}9%Mvg%V>-hQmt&<8Ir>=d|hi?8N-i;qC68ERJ(2kXEtQ{aTja6#GKCM3JIL+>l9a<eJACv(+fk1u#Mkvi=y-joWrOT7AwMJ1OOBi0D~|9BtS?el1PMd@lX|hRAft%$xr2@*eFR;G^Y?^MwtPD0T37n0t5i2qfKaqC}N?4Tu{Z`7&?$X?F_J2TP~}tUvlT=Vc<@#G>Z%EmOz@=pw@U^%{8lhDozc=hlQ0I|I^2J^6za1wRrJ{(ob1bzG&(wF#5>!%w8hacxPH;cjRUtg*@Ev(1bQ9irX?WY(ktaN4}7TXvC1%-dh$o*SnK!zD9DJ!Jf0=X$y>EM9A7a&?l$oIw2~=3Wx*Q2_r}{Ot1BAh_&j#e)KTVU5bz58Hm^-aLGF?YX^p%Jj4?gllAcG#@fEhLHIl76yZn$!UdWbcS}MJR2Cp<lO!w;Y$Lpl@_q9zCdLLepvzb24S)@oa&@IIGhvJZQLFh|93?^^lr)q@VS@RN0@<h2=AW%}K8Px{?j1R5uB~$!(<TdM=BY_}g;mfMm9R!gviw_f(CgCW#D`)$UGa}1!TXm>fOag`N(wF9DilowGfEs5xo(GZ0dXj+ARiM*;kfyPbw}o>L6x2HlD)Ob=|seQNtNrF0x?!IO<TzB0M-})u@dw;YbJ==FBVs^JPycf%J5XEGv?(HQ`r0J*~Ui2m-b}!jT8?DZna{m`y*wsInAWXlC8sE&f!^|<~er@V>?^3ZQrZ}Ill%_FK19CK0OtJpOdl;VYwbgt_h-akoK{Ha8}AvlNma6jg17BI?7DycojWL-eTFl0H*J_`C}&^pzxN6{Y`U#st#IhGm4kNukVyR(gheOIvFLm7`SK)J*flV*$Bkz7)W>WQYsrWJEq$c?qVOZ4MU;G9Zg90vb?bB3~JqHcVuUy!~LCD!#WbNxQpbbv08|~!uzQtbK%P8ivX!U@vfc@x_pN~h2#tK<dImyWQ=yoY=qAvIjxcom@Hv>@pkCsKhy-P!ytzA125G|ccLN~(LO<0aOa5JTZfkbR76v57Rcc0n(J?IJFBqdB#iHClBgWJkeSg0h3i5{KxRbe6-*hix#dspo<1XRXcv8GZIqfokZ4Q>YBH1wpNP9m@^Yj<B#9NV7{VFiRlFE-HUfA2QNZ{hp;Sw{xIn^O!t@jHV{N+Bc>&xyC1_<T&x;DBrg#)rC4rhcTaCWZ^=bv8mtU~F8EFQ@b6t1C>x}ZaEr!$8+PZOsh9ryUtOaS2JkLDeoZ_#DZxUMh{~TuD#s7zuUq55zNAu>)yWu`y`C_zgIdH52mIBNFfN<t%Y(w0(Uf}_ga<m$3tLHl^_({0I&KVAo3EdU|F@RX?MilIVvrL|6OIUOP`GXzphf;<|a}?6&6G%lE3$ujV5Y{qSnxoarMx@>gS}!-d;IS)cljkJrL-vVJ$EYN#;LO@IOs;&DPVy;uW|{L3G1EYjYEbxdt4c}_$B}fR&6|VlKQ9QWdPBTwqRGMlWN6U$-t}!>v}iW%d|XSXg+U%2TDw>m3h4R81vCw3&hM^8kAi-faBIG%B49>omOixDVK2kyI7P^W*=1kpiw%H$!zE4WsxFBe19aUaz<8;`+7&Iv_K$RlwMWFw6F-eatTJJ6W~C@i9S@uV>1Nb!e2_p9SO((^$uJJGT@E8sAsXw<U^d~Z9(Guyk<}p#eaCh@=9fCj)I-1yo>U+cvw*TyV1ft+qpF0$x(<{&;WMRY1OmdBK*&6p)=_a*o~y)Yn#Fj@8l6z&>H}qyQ3g`}M#8<R>NPi+tj+l|CouuY`@ID3^^U}&A9Q4>@gcw%dNW=6F#L-dRXJf+p%R2Eb|{MK=B7q-i5k-1qny+~PeW?haIa2LMR7lU`z)HcirT=9Ff==u5Q+eSq4Fk;GtFZ6#0=K$AQ}iFeu$b~(A1``<RaPCYN2&`i}p#9)_}2){#|o%p=bakdD>}46zzAyr;_^l_Ft<NUV-}KlpFZ68f=oyM^{F#y~8+J$*F16**{1NMBQfp3Z8v@i0+I7KA1+TeQK;AMA$K+ieC=!5}?t!+yQAPQjw165uu9xL!W>KcdN8GN~+Nejacx8{h4D+YKVx!r41=yx&W@V{R55*oHj-h+=W!7P8WoT8v1mU`A|~ZZ12E%5ir_IFT>TY6)cCWbG@L(1Xz<Pdu9%g6|ztb*`88K;g{yFEb=pkY0V3&kBeVaq2>DY?BKzNegE_1f)<+@0YccEXb{*9DBPJam_fK<?~}6Cp?o+{$exb@JtQRSfiJKTP6a_|*i?gB)pX!}gf?wQq?;tx`WTKWSJu!eaj}|lG7+F`&K;u{C*d$;gUXAb8V=ePcLM~Y1sg-``!ZqTZG#x}Uy-E4V6$?!L0uc=m$Yz2ynG4F+b;`5MGps!dTfLMb?8pMmEc;W&;_mxap*H?5+OA(c1E39O7Ej=5=0sV=>|qDUkW}$JXG>f)exP}x5K8~%*MF0fq}A=phL-rP4rh7{ILB1jfbSD`<(3lu)YAbf>`m##e8TjmdRc|dVurP*eyn02~+*+!!|xp$x4^kQUXwHqqM@V^P3wSOUV+Ei_7cOeW}#6wSMAi*&h8X&6?Lpzq}L%7;46>v}1j8cTcHz8Xw9G@y;nzcD{HBx|4dQ$KPWrl0wL7<|HZF!%{3<F@~-e+q8#lt=$PX(O4xw$9pNOO%R`!ac4EUlP+F4(llw{6AgX*rjxjdD6#r#B`mQ5KZUFp=X=LTHeVi5F-9pB%9GorDWM-w(-NU-Gx#|fdR_N7jCg@H4%f=%8kdwOD1<cFEV-Cb8>4CLas`nTfLMv2u^WabQj1r#kAF2_<S`p91~@Upt74!gfNV*KF90msX#+ci-(B$~2c!{#1T=-I1jOKx2OqV(b7`e&wkXbWf=0yhjYv{ZtvvTfQG_mldjOy&i;bu5fyK&<55gW6O-yFoE3?V4F-v=ESoGWU`qcy7CtTQw00dBRNfIR&;u9`yjc7t0ESiYk%0Vl@MKx-tP0wUAHe04Mz8AElB_WUox94^x{MvO1m{Oea0usE1=4Psdj+DjNtP9E*KGKBI(d`awiHegQ)ZL|MR>H6aDP%ZAcVlmP69L_?DfY{z7uJXxQok*JIBN?~w|HlL2YnIp&9;s4<91vpyL1vaBUg4!M2*~Wp*@}cExzn#lRw2K0^>4@@LsTL+NP&;MaiGTGLS8Tgy9e3kTM8Vs+I*hPtWfq95>qg`K*G<88}9ka({l34=D3Hr*q}#l*5-PKQIbJTtvat%8B5bNl$`}a=)6?@FZ_Q4?t|TLlD_qJYw%^s_ECUbY#huSSKha{~}FPE{Uxt5&~cjmP9K3-vYj#SJRsAvQTwPp(yD<Xsn6C>+L@>Iydi@noU#>BC&*=pxD@<PCIP-`4Jux-E=nW*oG>QCNeVE=iM?-t70=QEhpxQKfu{{d_7MqSW2QP)v#heR_2LXBdj8kgW~#b#li}C=(#Z+M&o&+%)_r!Pn;;VZ#q(cJj5&=4b*2x&zXOi$du)8@lSXeq~fdTI+oTRfIk-lTf8Gg+mB?}I*Bn^4;t;QdcWqd-*~l$=?npGq`HPM0CYR8Z@1sgl*$zlsaQ6S@fpe0*3>z$V=nykNvdkA#a0C_-r51eOwlij3@;fQ#S}cr&|!@f`==M%cc}y30K{ubOqpkc6Q~9HL+YuRK%wnvZg@0Ya*2o0kPPf0X!24&=&~Y@gJ4dek7yi<wDWdK_WS4>#P&p$<wKu*`U**OW<QM&+%tt}Z2*<lLcuE|T^G2+IWQiu_5$~H*xj;1NlBNUd0fSyl?cz+;V3=bBq^`6EJ+r_HA4#mO16c}GXIXj$Z|5MgbIY5jNk<dSzejV<+^f(&u(6rVC9ANE2Q$0QoA{By#3#}`xl3(9_J?{$>i$tHF7bWEb_Bfw*Jp@N5pc>oEQsp{IaEZse{g?eLYe68s&E2`??iVw1={Xt6|Q1-pnNAp>Ta5UvG|gD&A8{xm97kvV;JvA<7F=LdjOV<c^<e2{+x3phieX&=k4K5vx0<N^%mExpJA4DnUZS@D#PU8`i6waBVzY9x~z}Op;!k$_{bO#}J87#BOX?244(+5GKT$r3i?ehihU8MNq=)6>uRg?_@q!7VTE}5K3g(&xs43x2FTo-h~dK(;XB6%sCPBY>fLM&Ebxw`ct^xJVT5T(3Uf4YF4sC1_HXNOcA-jnpAObo05f`p1b|`S9z`ABZLk9tB^FDwq_trhs1P)I}Vw5la!8un6BtyO%)Bim|^Dtm&81lb~2^j4|tjAADdS4fLTveD^k!6QYj}XE``RSjENDY4=b3RS29V_zAQYDVa+Z%3A@Rfk@|!)$Y0F9+H8TPD}-kk_M$@Em8d~OU^L0rRIbIweT|wdW_}0$il%pbnj7ROLO@3{1FqP9=+$iln#MdiVEvYn2vVZK)nB^F89t%^oLsi<2r<~)&na!)<XVt(0ADMg3X5MKpt2ESe!g`e-SR*T30wl{C5JX0ZYyTKXdHBjrheI75YK#UMeQM#sccuDwEv-rr+Abf9YHP?FTohjB5*WF3Xlw?uK28ikf0nKNeX@-rhF~s!osGE_LYnQ9HdjLxaEm;5=r*>IA4!H%6ydLmlprz-FWCOLbx_`9Yr+~(tlmUPs2m!O7m%{hv8bc@ZPLO3<&1P=bz8$BiG1g133Pa808=!g;3{2AMEZNCs%MTKzABynti#ES{kra)BkzrWa6N8zssSzGx8K+4BYuLTb!a*GFtZtRocUKoW@t;wC5&82}prbV?E;Gdb<!T8sEep=o!U7tiH<XmHuW#T0J31mavDYwXb>9(S-Hhc7b6k_ftKt_ArGk^%3T-EBdk6B<e~I<!XIb0(J)<uIfpuoKH?m2dh;VH7oifrBl<8iYKX-tsNvSl<BAUw?tO@E|>`Zmgw%oIGh%-&EWVTeNkheNB_O!nWw8GQ@{)yD@9F8ybztVC>isW?Xy790yI1Y0GWpKH8CK(Zh9!aKc6nCG+WK$_XRWB<XNA3GK|jq?^nblU2+)votYF&>m6<Aw9l5a)4EZ)-pB9*wm!hURDevE1rB6IL*RQ{QSb4Mjr|3O=qDm?e2PFnDDvKVV19Qww>qI(ZSM5Y29=UWcv`{$AOFRo(^(^YnISI#S5n?=5D!x*M@vRH)MBIZF>hn%Dw9P4MFo`jjm#zkM}|mypzbfj_+p&26x~a0sG9$B%>_N6vQY!oPMj#Vg9v;J8o_PAe|)})*8*bF$wbm><Yo1iIILlGrnE$t0zH)Y>V?08Abj>qeh{9h$9R?8dOe%MwT`^&BNKNt!1dk4pL-f{?>WW|49-DM(~II{4Sh+xr@RGm`U0WAGC=7|<ay2V7lBqoAOMB}z<s&@^%OSL6ErshvtTQPR`<c-$MRn!Dwupweu*Y1xf;64KSovTWH6&&?VBK)1W=Ine00k(G$^z{VcbrS>ix%l=8br=<)Y}Dlnb3$lVtrH!w*O2GCC>}4H;OGO|$+O$L_Gl;IkmZAF31LZ6O{S;L-6Zx}-{(NWS5sSQ{}L{Es^wj7OOsRdoU@8Jv8p_gAMFo_X0>(X+^|#jGyhV`bwZ=d!Vy-fnnT5aI9rj~EO#-CjE5KkrTL9XI1f&yaiHH_^Sl^u`sXg^vO*GDuBWw@pKq-GPf-&{(HcovAGiMRmH&k)pBBqi46?o?eSjZ7qw-AYLO=8UGqnA|*^vUj|zX6%TqpD)&zxkmM<WQ}lQ(Bf59hI{Xq2VUORV9MMCz4_4s&sKJAm59-0IEFt)?Q}1n-{vPEYpM^!}S49X0#5SwCBD!K=f!M1=Cx=G+8#K57#B=}`!OCUK0Xv66nJdh1IjLycc`q)@l&)I+9a-6eg_u>s6f|Fjys11dViZwnPo<{wF(tt%h44RN<vCzog-ly+2`dv*#p$e-0>eW-p#bli>+4W8Z9Ra2+EE?X2h_9x2p#uQgSl~gWF_!?bUkjF-n>GVf`Q`O@yCH0j$WDX2PRrgq`xbrFiVjZLi^Mc@tSiSnLW<^$E(43d38y*Q>KY^*@Gl&XV2fZ^z?bzu6@78PgZq}X3bne04(T|d1yIpk0>-;sW`#$c95_ARzl73%6`oP?d+IUPI(;6H+YF#{Owg?xEN6S)Uf&W&G?DlJ;Wdlhm#^q8d?dwm`=P*@~z`0p^E3)QH1D`l7p_PugD}yC;AbH5;n!(nOX*k!qx+EBgsa#gpr^wl6PE{`!vH*#*sD_=E`iRMlYC#&OxvXBGA)OW43EiK%DUvusE&WYAn~mV_U8jAbiYS86<BoEb_7P>bvMbH-+#lp)(h|m<4<4h24iKD?_t-vT5L&%}uyPKdH&o?g&T61@Ud0!17srkrCYS3@KD7O$qC)yxg1Pzs6=RGnH^V?L8m8m_@z;9)YaEydbI4ouYmNv%nc<*S6x^8gkeH|6vmYG`W)LR7b<DqC|GUy&Nv&>nZp6r%Qy8{9UytC0Ht~O?hJ1ip4LL99XGkkt!vgYy0+|i7!eqZ4eQ1HQ0>c7kACB@XW%~Ic)f-)w_#snKW^!NZi((5KRt~>tqlebz>ak+f2VsH}}-+Zk!$U<(dA3r8*RyjR@E4!c63ivW{y^V<9>f>w*f!z>p5dam@K@2U$i{Jvx_Wn(_hl5uaG}<8&dFM!Wdi`}=Rlu)VG43|eJOcjX}^TB5k@Ivon)9hSogW*JyE2?#5s7!(7458EUYp_x<|xX8f{v4EiJfC_hoEA5xH)at=p1Bs@hY=PJ6J@X6K&M!>NqPSg<v>k|9bxOuUp|rT$Y<Q-<)cN~MlPb=3a0F=*XfmtxPz&x0U|!xfA6auqOB};wx9Aq3e8A(Kw&n}JGDdrmEVo(Xqd=2_<1&1ykl}R3^G<cihg*RO_cE!xBy@efY8*f}0W*rw%XN__``dfiK+|DJzd#uOP^kr8Y-rR^I_SC1lCm;C^p*R1#N<K^V+UULCU`X})Adisu+fj5+Qknz*GMp-7!{x@%z9_pM6q&VY|j4cA1{+8o_~%_^mgU0a~AggFli-N*7tr8BA^ctn}IL(0RuHGbRliHz1;IHSkFpW@bQaooXrvJs3I7c(>@weYSVS|<!zz5bVgS<QWvDSC6Pkb09T&C+ZdMxh%+N38_+--S^tzbBlS~f4a>qaH;M0A?-3x*z#8i?*Y;{#wg`ZlTw<0&sbygv_dAKJ0HJEIIq83msv{XS60c)nGLE%3f%mZD+f7nU4LyJ1A%&_%Wcpfm#V#a;Fvq6H7Xwf;YNh!)&x8<z?P-%U+9>j&{nB<J*EUxwGeWMiAXWuwO%XI$D%6X~F!<YyIyCbv9Rkhoj{F%PfEN#8s)W#)7>o53_Qj)=VM#l`z`eko>`7?yGzRmGk#Xu%BiR;!HOPh@YX(odBG#O3h)E&E)0=nOtS}Qk;*HkaFG%Wxwg72pYaOk5>CFP0sknN35V;Q{FzkDOOIR)G5Xy;{r-A=q9G)~4C(N1<Cc+F2&XE4gNbIlP#n<J>%N3I))?#9=<ge4=){s+1wQ_Y<XVH8qsYI1KnQvpujkOE1z%*S~rK3sO{ZqS*)2k@ac#85Wg0`tH?x-Go0a<F*!xueYcK*L=|30X)<5C>qql_M);-&4>JO*}4k{Vm`>a}}2`rbi1#DRbx40VF^$AzyADb{#-0tQ!|iRh;opdBp8$ZdL1N_@XfQyj$j&m!+g1fNk?gsqg5-Z>s^js3EHZMGM3%0y<#J((YS6&3K1Ta(&rL^xi(y4S@Z@Ei1zaXssDs?$9o9pLr0>Z)a|Qn13t+Xa*uM$?PNszl^G7mXSWa?1p^3o!!p+7eCV;i?JcFLL37V7i{YIJ#Fag}#T<H!&emk}&;fYL9$hsWjQwQSdwqy!IVZeIA`YqD6(+E+3k5D@~Jo0ZH=tND#7E^0Ih(a1})!_}u7@Zo@kKCM>L#$1L~^*SKL=!1h_d<iYG}t=GXQB9(3iX!*7CS9Fx_+0t1#ScjRMd4(`78-PbgJ>`g9RRVlO*o2c=3y#I={LYcJTsF0kPC$%NIPWb=Q?QswhNDs(3K%(RC~in7F<gJ5lxPnu-~u1^{S(s(|D)BrsmPiwLx(TszB$%48<y`jyepz00Ea~Q!WPj5eFX{9YMl6kRt~2Th+~DoEFf-?A+zFNau%_^P8+}07Ay<a($}Zux1LHv;R5-1r4g6PIsXSgv^%PW2lTn+`SX)(NClU8{M<$}fhtP45Ibg>4~|Xwxn)X*2VfbRgz;Y}FQG2@zXGelvsFpYap<9$2_8!zA+Tm1eI}(>qVo~xEd*Q}>Il=A;Q089f#RaexGNQrKC?8%;CzQ~ZqIXg;T3%Pv97FPaQkQ2>zSay*%Q}0Lv=AK>C$GW<%l7*BG!mX0LfgL9m{4FNU;N6K@|@`U#X;#O2!pFM6;OXYQt;x1|AX!D&bX--@hNw=4!PfFW<J3|LMy&xkN5uL+>o|nF!F{qnT|_A-~$c{49tG_77)y91<!G1zuxS({=Jb=@^1|vjL3*_H{I^TsaE;J$WZhtP)$<Pz#OXb<aoehpu?^v*;zPl^lWp@M)&%3eNFJ&)>`QaKJj#rcHG1-Y(fT8Y8aI^5BeM<LG$w;j3VnRID)cfZ_i)TZe0OfU!8(t9ECzli3xQcX#b;0z`tYA1~7pV%OvP1B@_rL>rcU9gyHUfiEAFXo&-DU5;a!YvZEYH24R6$!~=4zAsVP>kd!~11~Zi7+n5Z-9VU3xJexi$V3NX^Y~3*i|H5yW4#M}7@3nf56I3J(Rav@0`QNgeC8ZRGLIAji5D^;iilsCzV=)t-Qyo<PEL9bo2VmaNKI2!oXS*?M+~X3J*#))E8C`E%&b;yi>Nf|js_u9cDnqRtWO7j!#JNXz{p2Gy6gmOP*CWMlgElObMogWBQ^F2qST2r&vnrpM~}T%9yn7V@hd4glQlu<BlmxObyFN9WcPlS!0@GpFB3;v6ZU*(^57wM?0du?YW}#C_YM?e;w|Fo$9K4+R{ofdlP$iOA1e?iGgLByhAf_hQD#U}MwQFaQ)WM4<i6r&wf)?BxW6=sn_33@X)UoNNX?48Zj7r}*3Lf&A6%Psi#sQH1+;lj36mX-B~Fi0iqLJ%)khUsD8Ly2<v99)JBZWMHj@LfNit}(+BR1mRGF$t9e`axNyqc@&c`YDlw(Si9NP)fk%$mxu3e0YF7*L1vd|$(_jcL&<p^V^`fLz$Pa8#V(m!4=(+(Lyr0T(W45oB$`AqCDmmz2rI$8GFHZr2$7@`3QUfajQ<wT0kq}JZOWKy(O33-PFanHW@-*8e0BYm?|K=oBpK6C|01Sm*UF%tf8jQYe6b~8MkY#?gQ*baSHX<gI<cbVeA*Mrz;MVVo@HD-hoA+&8$;sRx|aZLQTlQ7^5iaH?j(LwzL^QCCnXV2lQ2Bsf~e_snUd?^UEbzBhSZJC)iG$61nP6DNgt}7YaZhl}BzU&)C=*yPKYTJ}0G~^*E<A48x2e#zBhR-&nyz?i3j&K`nsb(l4*`mIYA4R<yGs+B!3I$wBucrsF57$bhPa-mgae^=?+FI5Jl2pM=R_sO|MzRYch31pdiKb9#%}IIQ_M^m?vtv1<P2qM13%;3S!xW$E<v$2gApyfqX;0-rOH!h;?7O4Xhe~ANzy8UfJhT?dqLhTtcMx;vvB?#CW+I7w$_T*AE)I^+;PiTj0-C;|0W2>A^DT$MTab$Sk~|hw@%t^AX8&*1?5{beyofOB1sio^(7CEFlzetZ|C7Zo<J5HtnK5i~{leHT;NI~ZSWlV~jj1T1sF<&yLn)E`UFC+<d<KNIBR1rA3}f=3oxSp>CV?4yeidigP=Wn>W1LY`A1(5xaf^)@>Q?|>4}wKDN#V`xZ%)<0Ms;4K8l4KC(UAzCgJs^?%AiH5st&FeLv|FefQ<$t!sFnQRnU6DZx7v{49N9!g3<qL>}$vvDEbjxt9ZUjn<dFgGz}(FcW?_4Ypycmfw3n<<X^DJF6_^f^RRrf!BlEt#UJi7(<vl&1S5V-c_%VUVHb#n7u3<1b!qCL!pF#tG1m1v)H_%Lw>kL?6JGcu6kRr?4!B&V#Wu))O#A}w<T`D+ok-?w3=mh91T$gj1vOQ@DiJy(fnksFhv)--W$&0Z9sS4+M-to>_wsV#1Mg!g>i^3rL@gq&6Up2~5l*8xUm!<3;y)IVtZhD<|Gyo%nUlyzFA-&^{Kz0Sj5$iAq35-lHw=LbI0>Mw^9T3&2$4N>8?LBAQS@t@2`scVvAEBDywu)B9*_>*&u^g2FGRRwIAQHQ^k;gBtGG{FFFV>6co3eL=zMefIT}oEigDqPw2Dxc_~4`BUn6+&eue?aKB%^#nWg>~bz|t^2tx~xu@VHZdj?l$XKkSO)hJIyP`POV#F)((W4WGbU8o;!w31$NxoVx0ZUBTD+~JNy*LF2s!qQ&SmvE56<cXDBiK=5)0IYS&k-XJL06<D;13>q3;Q2(g>~0GD0T37u6Zn%^+vueOj42ZKtIRKO3(jB>BzP8>T1#y~xnAwamkO1(U0`Z_qk2I_2r9TPns}NzqJ~SOH*q6nR=djse>yWP{n^LmQ^WVq0SoV7woPS{-wKD(&<d;cCt#q3C%(LaI2mF+ID0T;R97amz;Pb$Ao7BKP?lCqX2O8KJhci+<6Mz6ksy%R1~WVFg+5Fsf(;exf})-oTe3^_y!;1n4_Ww$yQE}W_7oh-KT1kB7EAm6!F$BF(IKU^Z$tJ$wfjE)N4j6|w6l$p<U!S({Bm)rV;u&Bm=x5^;VPL{OVko!{PI;pt_>V-?k2^e73JE+3GFq2aLp9Vkm!%{TfN+D0c^ttPNPLOUU)}GF|`ZdaoZBt1>Hb^?IHdNkj?o&{Ade2Y;*Q}`6)vAq)i|V2`ud_0wI+k`?xIHIU9M{gpVUUSV?0UMq4-*1@N=XGx;9@4<dHtN5VG2PsqKcYT$&#00k5dKgZ{#KbH3zZM$<EY7f-daO2r9D8X0<U1ewERa0DHu__m37|BzuAlw>}AQ6nb-VC7zVV|Nz;>qrjan)3AV#}Iace|Iszbr<9V&9aNK0aX9^O?AYaP}c^(%S=wYMm3FyyK!16A3v*gR5l14U?C(^e2t4p|nP!uzk$(AFyMq4y#K#_w1o%Fck9rGbtu>!>D$uXo#PPe_BA9YE%-Dq=2ni8GwMou6O+SVCGK%Y_eF0UbS3t9@f}~tCJ85iERNAMi<%w)!8IbQrgM^<q@VpUK(&<427deg$kigLOkpvkId_Z3<#<b94Pg1t~}%X{PEs9WM$COGgmyeGnxtdgT2}h5Ck0Fxya39k`_ku=4Xc4fGUXX#(CYLR}#<nKhUx`i>1|QR>vR+5!k<aX|A48tdRDYUvM1Hvofz#00bdpe2PFf9j%#OXs@$BrdPvmxCdS-%esf=|EOMVIg?3VDDn>M7yh`r`h>^rG2;g8Z4F<210h&5O>vXXX2+bJ0vJcP=m_esJRtdpf!K)%nD@{0PV<PhAyr(?Hx8h-p`L4~t+qmCeQ=Exm(;U1ogyK@ldal<44(3NfCqLiedAwWCL6IgX${3l2{QjpKNki;<q!d<1~vj<ky1~O740rq!njRTH_jDaf{Zv8x>#yBO`8x<lz~{=d9$0hBu}pN_!>O}dVQkXcPw#U(-NF~4RLHNL|Z6lT=n(hel7_{T>r)ipqq|M)^3y<aIF!9!~1C1X9li??~0ZuwRzc>^G-3w8Nd}5n1hfxRXz0NEw>j0eQ#fC3xk5CNCFPP48!8wXc|V=jwhuFIbKQaNPl@!Jajf(%r;L>65>A&k8Yoa5<)Bkro$lQ_u`Znk6!q;4#)uejh$0e!BbLC4^yA((hf7FAkH~=Rd4SB$Da<B*3-{QvCDz}yOIis?<Z9fjmHv0O4v&hv!j^3gP4_0+*ECI3=t_3oG+BtHh7h{jZu&PWuJORS)R@FDT_gvotun!ROL_s?|mXm{8XSI_WfH`MVj^j<^f2IChO*>Ub&I98+VRV+ER!O>z7q%+!kzbRO?%h@(>C=ckA8|1K4=I{>Sp7U-wY(!;#5hEcl+w5+$Fj`h%^`+5RqI&B5b0j>7SR3aPJ`(|ql@`x>~5iq6)7-MQGfY}oE;Ut~qC1Iy`JB(2-?aLD;vLJY-Y5$7CkRV5;fwjmCM>i-<y9Oy^xfQ%LS+?mCZ*^bD0f+l62bEeTQFTqq)UwNpUCVie8{{Py{_l(%taj&N{+}=V@q<n_b6M#3*w!Vvvm5K4P`LAsR4n!r}cuU5H9@VuyQeqa2Ae^j={W#Zd<WzyPFnd~2noof_XmN5i2Xt=5tMc>I2&piTc<fR=w2!j-y89!6$$?1m_-&Wm%Ii+OJ)-=eRHOqmY-;L_q>$mBpa|#ou?<74{L0v-ZE`lKs^H(3!Y;~m_f$B4F&mEOJ8GEDwI8d*K52L;Y@-HF5FjT~q90l$3UUsCXnF2gqpVo`n7iiB0=NbGtHM3=Q$xv$AX6a>$AY$XO9U+0>-cSM)>lvj@w>>F<*TX|B46-fd^L5<^3oKQzLQud(cDx<@5JnkUqm1p8=T~Mt*UmH?6s!;9peo#J0uM+ImK5{>%6G)GWF&Z2++WumDIX);akJo3s96`ZGVP0!~`$E@EAzBnSf|Yfi1g-8VOofLL+y1SJWoD^)NpbzpIoE7jq{>AYd&CH}2JB?d?-{4(J(yBC_7AbRa_+g;mfayyctoziP6-NUPZ(HNo-!9+Qb6_@`4EPCWmxDa$B&R3u`tnn1Dl#-BQ!Ks;P|5fYNn%Z^0HY|;z>Gak*b2LwZlO=x~D3Y6O=gW$Jg`J}<dSjnQIt8L^<0YJISEML7z>9iYckm>WlWiEY$d%G6Dr4$e~@NnNt*W|-_wNiE$?r_nT9tz;K-^a)636t!!Da4})2La%EXkx5nh4!wHl9zI9r{^nTHCqnGQMw!<EP*!}AHu8lLJY+g-t6+gPY~dfBT1`(f(eh48!MVGV2^|q$Oxs`jrcW2`NnpJ{>2!&4i$wO6l+l?I(d7b1#05O9D*g4^6tnVH|JJsj*>L!QSy#~F0xEla}_mO{PvxHfqty3a5gmiH`@t5YTie)WshO+=)#8VMlA+n9-uIL>dc!=+QMh1(I(G~<gN{EE^f&aH4(OTb1h*fG&X_Lgd`NQ0$*@U%L<XUw*1!=OQ{c*mjIjS4@ecP##zy`F7DJje0YZBO0o;JSW0s)_H-}mN@1jMp<&#eZuKp~UVU(Z_IpR>j#<xWsOY*YB*%Yna`iQCaG1<cX%DtGkuhVFGa^20g7c_1(p!6u8-~7phFwm;G70vwLbYlqdK!U`^^U}?T7(TEVjn>|c=1ZocrH34yvzl4^M)cmm8LAt`@T*Y+{?(#L2X-0C?^6mX-7c{L%}^kc-?iIcKTopKEycZuORnRG_m<`ThBh|rCf;|3$25i?7H+T*@m?=!T1U(?$8xCXqbMFon*+A?$w?ue4guQpUxEmz>v!RX7XHNXx~XzN%_=8I4<4jHfa>ozePJw?AN4%QUsZnh+YfelW%wXa!up>4)NaL&u){X$6XRb^$Og~nw#b^jXclQf(f<xQoEw4UV6lAIn`a#u#04R1BV}i2*^sVweU9tSyygTA?6ON!)FlVSpSsFOjNBtIF`GAvxlKAJm21FFjhpOajfBGFxcSnzcJwlSi{#!%1>>e^SKX!is8(C%8h5`76R7Qt_{gD{)mg$I_(NoTA%;T>_W=~=&CuY^Wsen;ggD@q(igpMbWQ$CA&0Zj}aVW+amC+r%(2PC}Lf{7NwK4U|5u$WN2J79c7AjLS@lnRD#KnuG$h2sc?S7Xz1G+y0x;pH(x(VkjtnMcGLCyd<(VCAh}_R-)DNu>N`0Wt7vq8_;ZsOT_DB{k?F6wF+lk`OIIE~R9ZsKmFwC;f#9<UW3o_&yfkZ_3%KhO=&Z{eCiosaJ_Fi`9x|M4;mXVL+>@q27!z2F@`8w6@x>A8pqTCV`>pa4JXr?lz)uzCQV=@_NIcT{6Vy@bZ+%!ZKjSHTqm7Obyc+P_eum=5X}qhyRD7UxTGnJadtN1wXH9cpn7BE4)?TLe?0c&NXKoXaD{p970LxUrfDtMMJ>-%|1*Bb;g{lP9^<{4>KLxW%p9uwwE^+(?o>2yKc2o<wlpCqtfrzZcH8^82PP$ck3+8%(nr}*P5MmKCLsXI?BEi~2Yj)iTIuNuq-_{hyIL%BM>P#VN^t$Qc#%C-VP~=APH%Yu2pV5{!V2RUn5mK&{1rb;BkKOI=3Edv0C{ZFTpS3LIpQDSwugmYp@p5==S(?Q8K27m^&uZ8xNh#O|_#=*Op67M^XJJ{l#zq^R6)U57{NCQ^K1dBHy20uYPm~9BEF8(!>;CFP&svrEcISl0QBzB$(RS^QPM%NYZp%%7u7|u9(2=HV4@rwuP<IylPedW1{~+d#aehhw1Pluh%y+UdRZy%>Sni)VG{GG~A>i1x0I0?J+=0&^cejGoGTX$|u{BmX4tFKBi0P7)y6*xIe-_nOpnNF)LJVliRHJUvHUwC}dI3io#)3466GZ6Qq+5<<p#azSQ1zi<gp`oAwn(mpEttZ~@BqTGEF9>bV#B3Iv3kE*VV|`lRJ*18Ms&ztZ7OmAD7Jv;Y?94IsN{&SkrgEbGx6z(K^XW)0#i8B$~!O#bkWBogw)E55|(4hN!M!~XVSTA0#G9rW@#1Df9c<D>cXq4yd<GKddzTCW7xLnI^v1Hp+3esPl_I(i&H*B6mFCF8x%(qj9egsUWw9A4nL%M{{`5dWrItEj@o1ozJqS|KQ@W5Ao%ua!*eFL3TfynEybcDaT)VB7!A@Sd-KtDM`5q#8Y~fbJB6y+6sb9HN?$B0B+s169Z+a)z+6|*QYIplvjM6Wxte;{XMG0p^7&GS1lTc$wKdq3=k5I!rs&Hyh8gE{Fr`ytFsK*yOvxw_ATqBL*Xc-;-nxB;Vnat&8C=L<ArUmTI!#|{*feb(8gVoqPbNz>mnYLdUWvxy<+upYzI?^T<v@SycF!K&A&b=knJMQuReWAS{Xe%%v0=!|=WQ#+n9CT=Z!<qy&Fa>AaJ-cr&v6)go+TqOZhFKpJ`zRj-KPgT0l;90i-iGc*xFR9P@)<dB=nYo0cmC4SKgh!S}AqfO=Pur5#ZeO9E8l5LH)x>O3sp%BL4#k!<g7huE)Bh8k75fCkqd+rYO$L5yBi%xLyjkmf)$o#!!#4LXoZ7-~x=-T}MHw9)#(d^-alKugmC~+FUtwwcJOUy}4GcD<b4Fz&<VxvMk{3O}&&JLlQl}O3=iQc>7S`BYT9GM-a1Ift*Q<|G(IS*<{O*`ea)qttQ(%KH=y<J>Gc$yLG{3KOMe!v|~jV048!TB{19xt$eTWZ4WDl-dqVEVi;u7e_*nyPf>(yCK49`$Q;eR;R@tL633;2V4IQiX(m<$*K4<q@x`X9T&}Qwko;@EM>p$cuC8&LNB$RxlNy<|Dx@GCG_1##i{*}4Pk0dGqR;5ueM#o2(hS74#D>{o>G-(CuzMU{4g#2vg65OmvZH6MKQx_Ap--k3SCB}E1r9?f7`5dvu*M4ZW)F3RGIS{8>Wk)Q<01-wguxE>hVcTIK?la;3gpZf!s!_NCYNsJYo@JUztVtis{Q_xu-dV&YVgS68*tzA#`;DELT;*5ldRTlQnG9Yk_E2JBT<EG;5rOg?5l6Ua}D9X{2YRk&4+{?Dw|pnblQ=q{L!)qxNvUttwPj&5@#CYAbn*+#u^t`Uc??5AT-h$<RibOWEJlqSnr(JMskO`lemuLl>eg&gD_WGlj1FBZy;CiybTbQ^v1Yvj600q*{78^cnGwl>L8KV-J@qqbBpOJo4edtnjN}8NOgDaloYa;k`bMcK9c5t>oBQ|IgQ>`@xi!WW>HVy&5m1bN%XDUwD+K!Dqx>t-DhojE6wk}&)%Z`_N8eGl~|!-jbmge(tYw<q9|M#$+OqK0w~-74)osA6yg7)({!wL|B4Hk4dqpPuzV0VO-RqoR79m~sm!sko_+r&xAl$Pz}P}1+i*p!EP;)pygZm`#IuWJ)TO5u{V*bM7vW!+J)qshuH!&N%6;#3yrtpBefX1DI&Bk?_6njEe*V=Ma7fuQoF1o78Hr1+Gxl(3bIMrUd{ZiBG)QY|zzay`g29qh3<NTeSWhnC>BP?h0`DcGl!7NHI&WB@4gw&MqC7xiPXGbpRx8I6w-Mx=N{fBw`?j6uGou{+G_5b74r)v;Sr`!j_i$bFi~!qDpjiuAylhI#;zG$t-r%aa3Ify|XRN4=J~jE);%)V=l|zgPtNVaiaihW^!@i4g?$Kde{GmF4{4}2G!;U(7TwkhrR(&wAMHcCgv|vUI>Q9iba&;CHa4`NtwEPX%9%{#603qAFO@8c7+NOjdG9KoW1)PR>N6KtFMvejGFY)2CZcMEB2yp(nk9>5=diB<rF5v(i1=n12PV`*Xj+hdh6-QM|n=%Vb$k#g2taS}c<G9PbbYMzKeF?I=T&Qe-uop^DM`M@r?}|hSy<-$@K1C{F8tt`8cK#YR#OJXAtN&U_eadZPgjYp#lE&BjTCW!58!MvG=){Pg*W08CJIG2Gb#hC3kF8MbkQkY?Q%7yzM%B{^*SRW7DAS5)t*;!K#@#UD0#XR<%{Z86o$0`XG6tjfu!1=cb71jc9k^~c#;hZK`Jl(li#mA{xvLO+zq=DS2kODug41X4^psLmC8AMfm^^P^7kw%UfU2)NVsnH~Q<}>AX1Z@um8c@(f^HVkmKDPUom?M&KPv_m^>w1u1jWaC+%C(>AvC^>PBJ4`_H%e-$m@W`jJloO(kLlu_lMd{cjdZ6c^3lo=`HJR2d&x>x=GxeYFT``Ev<NT$MXGIP)>Hq0CD<3_sMS5OFsX^#^*2siUOw>{UIe+n6WP#^t2X^HR#f8j5B3Tz+iBrGzOE=Xty#)|D#X~2Eja>sr?&ZWb*1Ipc|sG9CUU?C8c{DLxhQ<%rOZ%O)s6?f0b$M)(?qN&HcoDcBWdKb{fQr-3~Zp@cvaZRPOfmh2lk7GhKTpp=?WR{CBK0nR5wLbwn+iY(rz^mYNNEY3I&MZQ?e8@~?X`EO+LkH9%djoXnOw*lDZcs&s;l@r42YlF|lmoQN`C!NdzN-dp*R%M}faoA$<Fs$-aNcER2zO4Dq?RRrR?o3*r)H_DZ79B^<joXfz8CD!a3ycCfA1)EE@dt(z!B~4cH)W#t#l4Gw$+}g+U3g8~#&7fP*`m?+%BU5(G2i2+y+Tr3OS(mM*M;8s@enfr>a1m}C$J_w{y^yAe+Vuvxb3KX<K#E3*2wVUL|KA5g$5_9!VIPz;X;PMt_5*o!qsa7E!vxyw=crNbt=8^@pZ;+xyOxvT4N?BKIHQG$lM9Nezsv|`_CXM4C<P2mMfo|3szTHH!eB>aalvq;spX3TsGY%!?IRBRT9;o0fnQK}R_jjROGZZqII<YGULRU9BLWpq`(Z$uVOsePFZ%(BA^wJ=TVvLD0UWjAkh0W2=}vJiYPHBIO%sngG$l#6EpdVEf{{Rc_@8GU4o^nR3P+|UB|>2@X?4(3g|#5e8%!|HmZTdL$(j&0CSE|%|Du2^J$4o@%bn~gL?z}$^bZUfs{m-CI9d$7%n_FDCODJQE<wkVrzh}WR0@})``OfwMg6c9U69J5SG2bt_e3XU!;EbwXMSXeC_S6jFfanO#%=7b9M!FUyQ>8y#43o4>L*-~ZpPRq5k2=~&4ww1_2<{HA^`%%L5^Li!;Bv)<e#EE-S8>ks#VfjK=>7(kA%%DK`lt(#)?=3Kyd?(pmeYl`s8Me41fIAJ0XY}m$fp{fN;2hs*43zL!9~F4K#<3a{~JbsM_gh1yZjYP}Me(ekh_1Qp<hH32FjNY9Z|0M5YSD4Id>s$oyh&ikO6Q8)0kur$Sae$e{;dD~m98oKmj!Z#<FJBFnS&DQSUAxFVe)I@%->W<SJ`9OQa+l=-_#Q)=uYAq;@QvTGRLY#lO{z(Ac~jg@-va<2b~@<*}}55AS$!I=S^=loy{(fLQD*lw}uinZ*6AXf~N=V3lc?3O@#W+H!rD`(HwB01)tVvXwTJ-}4Z3z?>s;uz#6YOw+eFwM(h%~8_>#+f!w9HZ%Ko;)nd1!cz57-i)K8y_7srrcN`lPH#=z5NNY;SYL81}UJ%zv$aQY;jeP;a_?Nomp(uJRObqi4$!v$zcp{<v0(Ds|%mr&+@A70}1K<!c#FbkX$;@TX7SMaz0wj&cIkaOS)_&Cwf@ne|;u9<YhX(&*SOCW@@&=lIwLLn`HkDH4C%jYP=vNs>%;fRFN1>@r@Q%jO0Wl1UsOY^;O8CDMATcH`GS#P|i*4Ka+EryO%$SM8pt;{T{%#yh}E~FqTEXLxI5Jz0L~X!y8!QCumOgW9%7ZLdGi*u_-K0-=GNeF?qZ=OZO0770G@6mOtqL0bBtDg=MxcPqNqs9Q%&wG1?6c6+@GNUU&6mZbmEzxL|pap?0o%J84DRE9%X$dmk%x48m#c^0xdu#JM>X!`Ezgl9Xu)9)4R?`!v9oyo{6IWp?1P&b!2P7B`S@)ELNfT^3DcfyAOHu5`#wKtx1o?nfjEsZ?|q@D)|V98YnA%@05fhEX~buItB>{Guc&LBy1w;&CWlPmPv@;9{FqhYsH#w->Ouz!bpC)nTtgu2p8k<shTsvmKxec^w0sN_!uU9vbfwt4xvLY%0cFV6;ZyQvFlW=`2h&J?11X(%h*dZKN)~8OyrQ%O0zO!uQ-N<5fR~GAj;yOFiT(eiS|9JdSVEGSn4x_m#2EF^JOhoXAcA80$*_la-$ym(bIxS&kP=;&xiN+-sb&j?IR*#w(4rcJigKj+c=rY6P>%gv&v>6fQJQ1};H!y_?hYZ@Y3hP!Dv939uqbOA_$D^2+VnH?EP+W?>OX6sD8IY+gl@<oTC=>_%K3-mJCfHzCOQm?jBq!`y2SJ|x?~(70uy#q*`?tnxg)qQwT|3Ia?`0#64=Ahph=^XHp&Rh0^rFm-hMYwdx;6+8BQ-#UX72g8^$Jk#tk64%a%@3U7(@1?*dg>)PS3wwUWiEtv*zz2W7+Nft13QCjJjNA>J`<OKtHMVy`n7QIB@^b9Cmg&ZXvs{1drvyzK8#8@qoZ#Tq2jn)Q=y}L=&}m9VmSr!?nyi;r3_hJF=fP1^*a`Lp%>)#RQ*DHA)Kh_)?ARO3kq&ooiXUrijR1+;jQU?Qgp=M+o0_oOg9}$48Iwo6qzi~$z?iQyK&ts;$pC=wvLBPMwOFE(^#21K?0RBBfmUD{oh}sD!}natB;j*pT?|aY95juUqa@PaLYNh2=1~Q2oc1KN!Cp)_#04);R7gf|a7vxHCU7F<W@_bH1}<lsff)&2!)HOZqfih|JRehXCr|Dqd_aW>#4l=vMhNwuRvIN8eJ8CUSxG2bl=|J*iYXA<$PW%1a&X_D4@wlO6Xi6cSZl-TTQ&L0*m9m-tnjg#aogp~CnNk-D>s!UcFj%*aH?Obe$F`)1LL(9AW+d<2xM=&ozoeO;~A@A>CB~9W~hzMBa3*+Nf{aT14@Qqapijxev<t4(*aiGx1#79=;!QA@Uw3&L&|4rJKdlK!a?OZG#JOkhEz+)Z}Dkm2L+1V1fM(2^G|f^aBNLpE!ssU-qv=e68n_)gH5iYuHCLZ?lol-Tg<0Tq`%kTmul^SNFfKklahdg37dput}7^~D*kGzORs0rJ|@%TFy7}0R*Pqc$80ek#i6N+Bb}HgU^+BLrZea|Nv;IBjiW(Vo=y<dRe#Cc=B-epXBe*kwu*Tu?~G!&E9R_N#b%=R;P4Eg9w>{IU)MiU9JlsPKv9UN9VPpynVXCeTxc*Q`j@LiEW-WKMRoHrkkd3f7grvixaI<X5nN_V|Bf)aIucJ&NqeYMelXh2AZ+(#5iAxo{pwH&*Yw34OI&CNFyGEYf6>rm;Ffc<@Yev=Luj44?JkZe!=Tyu>nCRj-X^MEAjrCS1WhsHNY*mO97q{BXvlnWcx-9J7b7qNV^z3m(S8dx0(`SXsE*ZkdrM$Ssiyr&3}zt*<iLtv`6<>W;4Z!Ofs|<Osz8|U@{uW_<X(k`B;@1X75PX{{YUwHV7rY+?G2GKbvHWJBD<|iV{Q066i}8btwkbbOb}X3VB(kvawivMMO)?g)>iKaUb)uziX!Re><r+_<VwyRTq=`#HR0&7v(?zOL<i6#bvCdALQ!Bk3@1O!8S8`8SM7)y@Gx-{>lHklDfL27i16@zkbxde$r4t0T^OywP1A~lUF?Rc>p>P(lx2@Tt@1j}{3IrAK69;QPbV>Ns{Blwgt@1LbZ@~gnhJGrQqe*b`>&ycl|B1sIG3Sya*53~pLJr#&wzBJ-#OKW1qhyQS@jFwE5%pmw_UiOp(B<U+E{h3@KDCJqU1Ip+=l?wcy<U(5)qORvc3HjFsPE_v2IN&Q19fAvoo5HGny<*Q4am^DHN(?i*LD2p_riOQ9n9di!ii~=gZHC{k<&;gVvz)hgyZHVpaqp!Q(-=VOS)mM^VnqT6kDzxlMmYt(Pn#arZ;gls!Rb62iwes#-^(ve-{~R(<pI8Eq(J&@xSZDkQ}~_;X*jsFg2MNA^mh98t2K%njC;e>yWQib23({Zv*xpVt)ovR+%nP}a373EXxg7=eKt^+i3TE;GOqC5Tr2ZD#HJmhC3B@=C)WAXeHgA&R=7Nt7I5UVx>biV8VnTp^pNLT11j)bOXnAsYk1ps#RNtH2uwa5|vmd(L$$gxBtKI&0eFMPM(Yd|7NFC&(Gczou~&?O(7bu(_^-Co^{Q6y7BHV*Mt3`%Td9b0X4PwHYUth<`;;R>~16tSNKwJI<Tw3NQMjiYB0iL^Mc?c&p!T*x$N+j8)%nr{NF<lc9YyEXW5cN(W9`wjZ+qo563dyPv0G#xHKDsj=JnTI4o7u@djA={hSvPW_~0`7gudTqV+%FG<#)osCWVP6ntQVZEibISp-*<^UO!k;d253^VDJxoA9l6=W)?)dlICP%CV7rp!edKz1(BG}}-AYXGig|9_nZQ`VS#5|my?TmJYb^L@Ah9)FD>`rDzKW*pZ_7`YRty5V;WPDU#$un!e3wBxmAg=8ksTXc6+6&UQrlJSi2<8Vmn$c=|m2RFz_`@BH6xe`nV<m^a-ypFnkZY^if7~Hi<M~3&Z1%U1JP?y>rlOXWW<cIV&T8OFW&^J3etOO*I)-*in1_pN^KMcS%v9oX<Cq7|uOHxzV-B$~>dm)7kFs{S1u{}&|3Jy1A(L&XEVmuy$h`P$-WCJY?#V=I+N@d1GXiO+m;0i-`1?RtP|JvDBo51UzW$s+mz|wcd5T%r#CM9fZD0U-#CavWu&PGZG5-9w2>yMAl-YuVSU&_A;-8gC7>)UriQb)nk?@geVpdcFMxV(pOt}qMWU&l7=xBbqFVFW9UB!;qFHZh9LyW$wM5iboJ(4`rc1yfG>Iwni8i^pJ_?tGR!QBZ?_6V+a4f{%h3{ApB50bqTwg7pPiML5}8Q8;R3Ck(R-<zr;6rPmIBkIQ5SszXzOqyi^t1ZvaO`>$W{319$422RIF?_2-#<+lCNah>hK5u@BR?>JUqUS+!PCqNztJ1hX<m!pe^fCb7!5}TH||E%pqh=tujxj1c8w-gv4s9bM8xDML_7>xAEPr>^-z1q620hZ^c%pioC!EcTqcD~s{Q-BxYH?F$nK~L;y<;$_AO9~#_a9AKq&6<`86w)5!F)-sLUew<bHD+lGfcJOpIiWjsFL%N7o?4ku#DHSZLaML@my`W#Weo({7kd$7geuKRjj7!M6acTJQ`W@X5GIcPu)@sCLk6DEE=uKp&=(xQB^kQU<U2e_<Ih1Gq!;uTg;I+~=j*<RAxQYqy=W&FhF~}G(FZKzcy-z;fa3)oa8-cU>q9t*7smx(sYd{Gm^0P=&|&^=Xm3D(U~s!W%^dLaCs$?msubDi!=o0>{>@=pU08RX#mB1(&`_l+>h$k=FYqo+>JyOBNsCZ2t|7KSANn>Qb{mvkS63-e6}eso)g`${E<Re!Yf9EGLi40DluH>q*qkZ4x+Gs~sj2y)!}2&qcy-w2D#4@{VAEPQD6sEikQbw7Bvz{}ND)u>@<pTwykw5*v9K3aU}V7V?H4i6_&@Ryk?3*Pr2Uy1gChYp9s==T$^dc9+7;4l&2WeOjFOI=@>RccUyPHHq+esrC=9z*?NfmitJa>do{EAfLl)2+Z4qdA2WuPLyOY6w$^`Y3F^nx=qv7>9429rpZg4<~y_{_Xig0B|OQ065bHMBH3cMEZR(yk@Aq6uzM}>73;fQ0tM*aV)yW8*o?|9$$H3hwRi&QI~x?%nA1Lf-=Nu-oAiB!4St;f*5@p8NzodvH{Wdu(IUj!nfQU-%(q)o~nz;KC4%us@cona`@kTIZ;7YNkqV4V!(zz7V6=Y^i0JF=t6ER)`}IM8{?5BsEBIbMG1%b1P6$4&J@O==|3l0-=oe}5lVVt-1VPKpQ!VyEv*LHcMdRXDZR>xLI9EYB-M4NJb6^SG+#rsuWWON!_J%EnV?06gw=&Trj%#q>9i^XB`@H!#7z<i6W;ZaMsOUPLM@F$eB0O_#@*>+0rSf`SgioMP<X-HW~JT!sWjNbp(X`_}Wk{(Aku!wxcL1T{3kb7jT4{LH!M_wLMpW=z(TODRq6F-etA<bU#d(&jcHV!+4Fcw;lhncHQ&ARg$Dft8SPJ1~clZA-;aw-US58qJI3zsuUm%t=wx_GWo3Lo$A)jQ#dbefe|M`Z{TjY(-@-UgV$AZdZ|4>hb@rdaLC#FxO!S9<mp>d(n(TB*pRre{>uV&+dI9?mg0CtK8-~_GlS(YL-WGjyTyNHJz8uq)AK@H%;1?jZ&Z(cY7>-vUI`pqMuIgr>Se9tv(ui1s&WcElj``vNPaBiG2!vRyyl(KYqIwz2QqM)Es5CQkT_dQ<*=bO)tG19{tg_ynH*od9#|QyNs`W7Aq7`kpKcIPM8o0IRK=956(v80g_^cNCCN(;;}m<)lgqOm9>Y>d|32G3P)c@bE^f}3u@rdfeJxje!;z<u2$|l&U@~==g>A2RrtS?LSK!%HFDM{l$k^73+8lQwYKdyYt*u2$@)&7Z)AoW<R^ND<P$$^g})aA8Z;*M!1e33Fq4?cOpu@lhJWRp?pDiY@<m=;yJ?cF)sW#kI939~<^~yau5aa99H~XggOHhLS>|0v+nj5MdcO5FIs>}3`suScuW320+QxPu0Y>qCtOV6H*Y8|o&cECE<-5#TXQUSH@A+=!uqCy~9_K1apCz-4S$@50t7ktDF=K-nh^X40fZgmWNpHw&1!sNlR#`eV*Br!2D@%r2usv0nYOA!B){<oww9UlO3fa}W()@N82nt*XryS78?^koH@3eJo|4S+<1LVqb?`mIe^f7z*=Iqkr=}25ZTaVZ8@7?MdS|6)ECC^kurw@mi!b3C$h-j{hHOo#o5_vEe`N-p$y+<Mn1VIo4O{Q()p!sr`M2rRVgkLG-q45j>QH^5&t<23}cM~HhJ=Jkg=Mxz{{8F;qbrerjDRn|gDZg@dqEbLq$3xB!hK>}p!v@3y5F*?_(lS&4A$=oxvyc-Rj}jc-Gv^zHQb-TGL5CXhPR}#CP1161r{`%4?SNw#ev$<Vx=M<nmV;sn1UpcvoZbxzNpNqhC5nKFDXO~dQRyRNxKKI);qSgf+qnY-L=h%TF+}CJP^Ya>ntav=3SwYmDrIL*<r-FJ)!Q<%FdO@7*LZ{Z-mJ!qnaOcaF$1E9Ec29<ozkIkqlRyX*0GP_I$?^luCiEm1I4vtw5Y`D0>y&SuN_$VU1F;rQ+xGX>5c6=Z|1I!GSl8J|HpgS&RJfyv#UQjj6bf&#r3<~eH4F~rWO#jm9E~je?Mow;`g{Z@iunkTcp=&@1)(-)^fhquN!;xayXn??fvW%n)&IOC7sRO)tegwd(nXhE<2Yc7H>YD_%|C3$9qgcVfb<BS37O3-PHHx%P0M6t>vfpm(p|EEjH&YHLaKP)3>_XvhLcbOIH_5lk&R^mA9LFg?eZ*IdiJNuSefbuk)rjO4K7eoJYfc-aEg$;N>SLZeE@)v$p6?v&r~+oO>3Nc@MAZ>K@J)u-=W$So_tbw%SYdt&Fo|mblb*iQHfy7u|it!!uUvF4JlLHy+1+RQ<1E(H(Na01?g#FL4tZ-*B|nG<$@jIgzpC>oxBUwe-$g_itFJP=IzD34^I}2UfWc^N)L$X(3T3G%`_K(x=2pwlWzp3_}V((6&tyq)82va=RFfJmn?2X`8T3BDtw<6Z~mGw_x8EKk*}tFf96b6NK}w&dYX@G|#%n&?xLY#(0x5&%dm2dAV?4dD=~Z?V?@&I|;%;-zA4saiQLH6&gtNdw0iGe#NJS!VT@icUg+c-S@1A29Cg<@y4mN(_CK`xEC5Y!i4#yuwUg{uH^xDhehL*l24Mxa~$W&wd}Ul$Z_eo?4$$>FL*whw2r$v{@+?_2J_Wf{<m7^+hy6DpSJTut3UR*tLi>l=0ND*|6pyqo+V-5S=0P575hVxlwwaZX4vIPwwy?kxVNZT+|yP}dO49Uumwe$%%AVz7FC=E5`E6DW1Bo6NehuA38V7Fp<RBfzA+~d?bz5LO@k|qbB@KveLCB6;zfFNl&?^Qyx?m|WpKwmw%}?tY3-eIbwN4mVna{nJ?o)I>u4F73O(*9f6mjf9=b^G8)=&*nqXVhFk%K@552LP-&9RV%-UW4GJjw?U3(KdeU25+!M!$2Fw$6}Lg0gaSB{v-CkO&{Qixt8x>cmW{M3AJzD~Ozi7q;(vd~JJAS+R+RMW%Grju0KoAk;?GS;KDn_pKyZT&iNhb^6z^S>(=EDK3Mm?V*O@L`2X%3L@pO{u58tdQ%c6N0uG$3-MDQ5s4Np}MKv&iC%Jji5jw@}ZUXG*P_s-5al+iWT#t!X?N@CP@3n1i3gr8fO&eh(~^p&WZrg03w1NwqvtKD^yL)Qey@Q8W^zwjZAb7f*wrRK!XRc5;#y`ApiqnLNFtn7yvU?_6Q0U9*f7bVs<<MJUgnVgIQr53vX6!>`>}byJ((r6PGOs#{>!xJb!aeWJIto&s;Z1Nea%!Q*cPO3zbD~@J=bW=wj@sNU~HX0Tjxy&n#S;l_}140dDOR+MGZ^azKf_U939(KR<<upJzA441dO!dfrp4t*usTr(LBP<ENqU13Sjr|GSrIC#$KO82f97A%bWDd%+MXU<a9f3R7zJ(kAn(HTpTP@!)ueKUPTctw-h{+-AC{;INgoZm5%F7V5dAkKMH8#g;>In%}D}he~B!p;9Rc5lf(#IDMxs$8pT8%FFTYtoF)Rwq?$(UuGPhTBFgLtMQ;RpCws}EcBBQ`;>g6I;QEtm^>4-K|5rAVOS!>lk#{l>{c-(63r4;Dm9io;pZbt1IhapQ#+MKomLX5ly>TbsZvWNb1X;GVGqrDO?SJG?D^|&swQtXo7A^4hi;W`zFWyaBEA?mW_*M0l-?&MA1+0eYLZA8Fl5j$mc`QYY*KopS1x3rYFzcOTH4;*<*F0RP*6G>fJp-SHwwehBDoVVVR%6WC?Gk(4J!HQ0~V{*@@L5`%lzdlm<)wmg(|(WY{l!`rqTVSrM&jXGRl1-hao~6St5NW9CEOrqXtR?0tsNuPqtlzHYR#f=BG|ieJk1LN_9-x2?VjN+B<~uar}II96=D=Fu_z*_MD?snLd{#KY6%MzOqAbgP{C~o{2jJ<b^`{C*_{PDrS;nxJg{2G~2KH!<|SvFWcv-T}qzqZ^OTKd>fyCugug*>5y2VQg~M<8zvcp*<5G}cQ{ElG!!sYqXZH%XrV?A9mLS#haxgCB6EUOQVNOt)$)W=%lg?Lr{m}%+)wS4r=+;bNgdw_Be$b=XuC*Jg&3%`PfSisq-cIB2~TaA;`zdq4hj`I?UU%(sWVBulDN!jD>QLBb?D9dvQsF)c})zX8}w17TzWcYC&XpSQB<~yYbnu2@s!9B2+dFy@Y*W7qXL>FD_Mpr%`hBKOkBiX-rg(EPVM#RF3DsNOn^D1;Lgw#<Dt&ou`|BdqjzphsF6NW%8Mpiu*y-c8daaGa8V<Tm%J^Q&duR`P`gQ1*sXwNUu$1Jog~pV{`Pj-($;09cH;R7ts>9voV3`is9`B?Ew;OH-jppaKesxoCek)cx4<iV0k;!f_ZDAt)yA}Hll0QnE${7aKRb)Zp-SKa8ZWZ57wJtE#(QeD4o<@)ixZtF8wIo)Lmv5ZDZ7;|=az@*yN9JZCPJQ+5{r~K`>iLH2;8mL7VDKDU>?+2uh#c=*LEk?a(A|>$78EAZ~yPTr4DENZoS)KZYyoLk|=2$N=x36q#HUP<2&^~M_+pubE-=M#bn}f6-G+cW|1QYO6P8rKe_j2w~xK9(2era8Jlxn*`DQcwR6jwi=X2$K7BXjyyl!ga0Z7oYrSEz^Z&#y?`-*{9oONfG=Q91K&0ozwYSJ^rEja#6qP=<VFb~Np82X=F?{6tceqyX0&W?*!5{B(Icsh*DO|M3F15gl5(6|7g$Yi~JZhKg{jcM#+}O!pKUaK*5*TC3@y+(JG)ekSy=<|Vhlg97tt8lnLsI8^#+H-st&{>r5zZ!~FoAJIG$#<qvvxUWC;8l2jwE}2dFj9PK7V&+T(hos+IlH*8Q-5Z3tC8K65`n@5sR`|EY{!0ELK<lW(z81ZmWZyeIyl<zUv8|To}r!`%^ugQd$^V<bOtcPN_BFYegcO`MgxV!QLq;jC#I9cg6rARl=CN=+gGi{5qD+y<M7~@4*Vg!DBLcN7F!b+$ERsNu|DfNuSclOP%dFf>%@uu^q3@hKU>p=-|Md2+)BsNp)lc%sD`Y89);i$dtqeD@5{mq$%sTm>$zNdP(av*WGc)7>P<P1j^LvjYe6AXS7{tT#{zUm}y?TV4Ym(pasjcA@dlSr?$(b;mLs1HYju!E|vozOQAMr44U}a`<s|$x}+-vOYy2ZCArbFkEvqr?Ru%)<zB(m8#Vn*N<G@$m%dU*+qkm1t{wCrBTr0H+QrUoo2JfJ7j}c*>OM7>$z;J|uCx{AzF~4vC=cdyF&opePn)#zal^rljaCc{Eo={kDbKR`!7jQ-qZHCe_0#OM-i!0Rn#=y;_67-)O}l6#uC6?{6o;(t<G07pwJE+xiaEB4#Tv~}o=P5%tEOvzE2UM(<XH+T^BPJ4sf0Y6)SP6a^f3_B_Qs~^l0upvaNIl8A~^^ubwm#p3}68un2iAXXK%5JV5Ej&Uc#xxN?45aJT3%+CJl@jVuKx|Z17Vu(HDYxo3<-(Q6mL{3S!8S2jI@&L`L}0z??=1SqRiYjrPk#BL|ad#^_NBrIb|T=%{fdV+xBabd6jt60GB8+5j;oaGSu=2-2|w1b52xO-GT78{_CCN3QbtXi_JnXP78{9?xhrNjw;Av^VIgk^3YGg+@fBlxd`?S6`gLdkkSV^F%UNL}r>yV>3E;yq{GF5<)1ISeG?(9n!YC;8kaXAoo|(`V-fm8?4;b{6=p^@W>iwBX73+sr-nZx;9T0_UY{M2#5XUqF?{3<D!sQ>V&f+K^B)Nl$nUaT-LhobBsos%S0S;*$wi6@!TaN2!On<0hDgvoRCb(NVXlMe4<xtCILn#M7^8x7k7V$uwsE}Hi<|^gF@tb{C70-LA_1wsK#FFp~;%hXl%VZg5q_<3O2wP;RYIFU?GGPv}=WtoRrQ=;Kaj7IWM7y7pZM`F(i&v=ptY9bhP_zqBaDgg&|RtrcX6W`tegHKMoQ@2_nbO(veyWxjQyp^R{g!IQpTBJhuupj1_+N%5GMuQbBF2sJuEmKX2xX<usLsSuD4-tQ@nrxL+N`UvMvKKtW*`O;@*FeW@CiJnnzpzB)<e+O^c2<~mir*v0aOMAAvV-#jA-4KU|ioLX?bpUD*mS7!#Jf+I2w9LQ{?xpFI)|1u;)2kAH46WC2j(VFa@4|&F^%s=7|E%+mTL~6O!iPmj(+E}MtJA2Zc)Ho2*X9KaWx4NBl^3}<AxTUtem09-HKQ>v{kIM06-d3zpX3lbG*weYLMsJP&LZL*+JT!>FQX5V;D&?N~mismn$^3S>+UogcADGZ_stL-&6^;+Zg-&62KmKXvR5;E+0kWy6bT|4fqX8g*0Fyuf7#fgBMDmbKB9i6d2Q&i<(T5PEqzEOFiD-_(Fw!8Si~<8AFat2a004R%Z%=9bxIUU>pmgbV9Mj@pc-S&gi;TA-IS;wAKJ;9evsXytL*wK>e*rOdU!GKa)4Qdt2SxOyV5Ox+dz>W=L51Wa#^E2sgY#K<FAx)NP<?kHAZx^<MFKmoecvFG(x<gR4KM99m}fw@G(vmgn48`5-{>U8?nnxfS1V3Z3ngc;BijiDjti~1s3DmyoLhX$RzRmLKO7;_A#veIHnamAsM{SAy@rzsWpn@9`!TN$ULc9-WZq)P{3cWAJEh53zd4Da)ShPcF#MMmH`cX)@;KXFg`Y^mpNu>(@c!<p27^o`k68k<n&e?s7*SS~<L%X3f*V4l@K3(v{e*ViAP9NOM;vbrTK26%V>87qT3ae(7~5xoXvwk=?vq9YPm9aq^HQ?=QLyD3DT4DuEz}eunm`_+4GJKD43{+gITH9_A1hw8=GC3!V8J8c%GZf^^F9S@(?%k||JU&`hJUuB(k}5$@0pA}AV%(hU@SI)WkYowTNU`Ka|b8($PH#<0JFXsW0%FZtbk(l-5igQHAt){(&Z|ix1grYSEG<^0pJg^!4qT!6dR9ue9P_jBlohJUp8v@U;c4Uq8%G(E2bo-6&`$?63V=p=k+o3_k;3G9SKdv^Eg(MB;1M=rjYneMq@OEsAfMVBIa?4hq=W*X)lkDxV$Xg4_G!#b_Qn8B`p9h2$O?c{%6ejE!c9PvN<G$A)3i)@>$hqn#<r~TOv{DBe9B@NmA(=*C)Fadot2P^FbVHwZH+up@m(1m0Y;%VIav?lo!c27egC7dwVSokYRrO#*e$ajuqur+`8|Td-$LY>y7rgKWymCrm0riUSF)M%E$eg5S{snl93l5uq*(yN#O4>5pQ{C3u!9M9!bA;Bisw2T7FP?H-`3P(fIgw=2H}Zs+;W6mt=2k$SDH6I#$1FNw+lWHB^uZV7_YI(>hNWW%!aeq=_;b)?C$g=hFT-v??vw`F}i5JOgcA`eK(UQ4qVECdH|ZC|yJC8#i*CzwtgCm34PD_$lhwf&?aag)o@lBK|9KPl0+rrr+A#?+4B}qD=dj5dvkQ-V((94VW?;L?``3BXr$(#l}NRLx;hmm691Oom}JQ?X<iO?1l~?F2@NegN7{WgbfB}8#&{%p&u?FyXd@7uSAO+fiV~>I8riWNmsXpP#o*+ct24bmcxMaN$R(IR>YbYK(YWPgU)HS97M)Sv$FmQry=~GM&S()24VW&uqzTwS+&A+Z$=Llu|Y^2fjx2|DJBjq-~dzN-&3Frd0B(XkZ<L&3^`1s3-#|Y3roit^69qN!y=>vghLyETx2fh*JYX-iis~%olpP9XdT%UMyCEuuc{9ieV0|XNY_Q0OC{Y0_kv;Zk%*JcE0lB4g4&7^N3r8Z0pJjXWH3hcyZylAf5^MLFmO&hPgO@h)QUxV<&P}9@gYQh*Furs7T%v`ee)od#QEYWdbgbt1sUKbeyfUtHY^MQIY11^{Xy<O11hzu7xnzze_f4?hO;?9xa(Mh6~6Ofu=c$X_SC%aJ26!>Zva(voUXb)?CQhTPlwA9yVDBPSMAxNMtdn|g9;FJLQFbndM#J3_d?_9HOak=W~Nb8v4l>%{7D`VHACKK)Ebd<G{Svtb1bs4HEoaDEiw(unXy*#neRqroZeVcO}Lvl2!mY5S3jlzx;Ew>$roAiFtJ>(<&zwhu#><9DU(3}%Tb*SYosf*>~Oi{*r_Agp&z_FF#~1(((a^5k1tmIKuov+!ec-k^?hdkwhES^^?bWuv5+Y^tXO1%Z)$~psVZt80mu5pnlKmjt~y?aVE1y-VzKdr1#<mz@7i=LT&s)RJ~0k_Mjd}4J{W|3NXrO}F$P%P8+h_6QNu?-I~rYuj_GwiSu-|(n^x_@gX0IahnKzFc694(yrr|tHs`dg0aXVQ1|W_;6Y3oEE(L3ZLc^9(^b=fqrHd~}-f*8CN0yeh{9n6H)k}C6edZrlAlI!IEq8_-xTJ|PFu~t#kA1G&&x@x9>YBaTq91(DSio*f-sYm8ks%m`gwJRb{JYzp7)ECs%``gaE!NlOCi=&)<|O_8`UDo*j2b{Sh$+VBdb}3XaOzr*R3+6KY<IL089k4jLu|(&atF)()|VMgW|9?iCm~0-jf-?BdfR-v00q4!q8q?cg%*#5S&SR5horC08?3kR7`vd~`+MvM`g<5R1wSO9@x_X`%ksw!ma45w6~=08uGQu8fB%EEts%@<>sT1(x_y>B0KdP(I4})O(D0Q<AV6FjSLIexeLn0h?dv9|&tV>pxtNzNS;C84N4*DXaZepp`5k~!v@+-bW<@_GAp#ZQ%m-l?_FC5c!!?Q80y~M!L2N9(m)#H5aZki*<vw2BMU5{SmxO=0cvGVwjMy*k{oQud{tkTU@$!l5TW$5+CUZKg+l9>F#k0dIffrnXK?yHN>Tlo@P@JhX0VLCd5^6ehJ5_XxzZ0c>pnrwjQQ?~1S2c3R6+(U|Fht|yO+jG2>5(`B`+wqC;zDMW=1H6~gKs>I$dzT>`Y)qagYBLyNxwYCNofdsD7T+;v#D4qu~;@)EGEfgNK|D;jmMpr2bB{iMgM&*K(&7=BQQU6ry7zHq4same#NfTY+nF@HIOgxz*Z^gEgBBylo{?=>E^{dJkjxq6i(8h<NsAOPJz!a1Q!$0RBAcF3xrXdb374rA5htxIC7>qX`OonhiFT5o5>jcZ<BypbCQ2)^?ng6Kldr(hgOb!s&fZ2I7GQ!jcI-`8L$(-N%pGQ!&%Dn<yQBH!!nXv+hsn%yG5+enHWW&!=eI-)@>fIuib`h&=MI*+zw)iGra4;f-wguCYQ(Fr$GLs%w7UrU|#O}zbJgHj2-KAR_clphFJ9rFzDLh4o6CCe8y^-^o++35Ar50$f>GU_Kd`!sYk?NY;RnFSp{en^YMUui6GZ*l-vR)K064vy^4aW)6=!7R)1bI!6a%_zSSqdK}^`&JOUD`ART>a^}n)eo=2C-;m%*c&*S<=n-&uos-E85=`w=<etL0GsY?lTAU7C3S&?y_4--FfPmDas#HO=QO#JWX>&w?slm|}VwCZvCZ4P{R*s<;+F4r?*gvLep!_|3rPqtVIhB}5YM8b5>?<wNNzLc}LH=*OZ&`N#f`@75!;cybkZZDc+jCP{pWM<_F2v_y}Bn-2U@zl)cYHMk~pX%BwS31$-h3XV5p#|=rW8w5V4MASl@x%?$6=n_w#!B2nq_+e!TIwx8VC_SV?(7q_EZcyT+llfxl#b58m@}SE4>b0IADN^>mE+|zO4hrkWP<s2lWqrbm~a=*hM;vA9qbV9sYZ;D*yl{KDz(3S2pkU0HuWctH+@yK;-Zne<sV=cI+Cc&@FFtKtS(#ywHs(0RyU|t8~Ynq?LS>&(5g=XaMl3aLa>||4Hc&;obYVi6xU%+2<7NaxYNsaa^vBU-blu2HJua3Ey0yX!|^_7JBPGH*=oHY*K6Lmf0|)k&WIwhTpf*39?+;O)y2TZ#YY(Q9}2ueHlqXTL`Lw+DN}t(fs<?shi6v>iZS{I`?IZBkC%=jdc2MK3!(!wG>ba&ig~yk1)nrrdwS7B>;!ilAY<olT3<O>j)VIZ)T)mQcmUcUr_XJb2oo-FDRSyf-n7?y^H;2^-#d_X)F9ivWp6WlL~1%D&+XONm<)B)DLehlfULm{{8C!YXGz!{voqEx*4eNpFUd)1vi92{FG+#1;{qO6LAE1mb_OPL3$`qj2=8GfU6E`7t)Ber*0qV9*v)VyaIFfs8l(<OS2U3AOBuy=HhKbQvglrrrAJ5ACd}MuB61KO;6^sh-H$O!qCW&dL~S!yj*Xj>9Gh9dn8p#HAFvw;xEw^Wf%ou}aNGa6le2~TNH=JWTiHOllg-y<H?3`>km~v@f|v?b0-=Ie_`}pujrgRUo=@bU0Tn;KQJ2;!4W+|xB__@gS&^*&gUAP*gV`3U%yacXP{E`b=AXn>53TV4#IHmS6*0H)XzOe7W8Xx^6q-Ak&iSS!yQi|bO{)7*y~IX5tCP;M%Fp15onBIjT)>X!VnAsi5h&fd94+leZ)1*547~xROLM%zTP=I#tL8+2x?}TraKq@mbnWe(n66_|N4c8jN4=$^UQ(1%`zK1B-d;OX4hipl1yATzxKY|wb9?_2|4@d5t?NNqobSx?_cmo6^&C0ohou#!O&X28cBmh0shxhQ<Y+<aRbys*kYBz_m1p)P`OBDZciu6VDF|XM1Aoh4GUx4QrmjP@`6ndRn=EZ@e!!)}0v)1$eBR7);-!b|rP{)>lX@lEfVZ|C#6XCScS+UfP)hQnN!#c@C@09Jd)dT8#m(H7MC7<i3sRoNM+wM}(1}Wc{J69~PJM6>@5LWOZ8}-u?j$0y)I1&A-1`U*JB31qHNrZkG2Nz=Gu$gVHOnh`q>4kwsLLihM5p=fgaa0If_Tuugkr`Q%UPn!wW<%+GwWCy6;KlLhK^?SZCW4aj<Vu9e%*cCB{#o(MD`SWF1g}qi&#1y$;Adsz%Cc0D*=2t7wH-|_n}96?}}-$?@=4o9wSBNhj|phM$N;7@Bga@KCCnJ7JHW;z#5$QOEAg++PwqXCpwuOI)PUdL~<tOJT<Le*GbbaL6zMK*J<~kiZ+0G+Epl%u*fa^c0zNgy3TZY3NBVjHa@RAj!g}V6x(N}>(<=k1!k0(R?MHeSDTnYb2N{UqV7sr02h)d`p1Cl1h{qeBQpCO%o@pU=xFwSH{-VH;h=zZa-!pKGP_bB-*&tl^3DAmpJe*uojo+M6DsM&!g&hrM_26tJf@Q7TxftQ3UC!oDdboMi+Aj=2OmCzZ6W<+PvMM5;Ck#-E3zh<D>4{nU<O-TAJ?(nq#w2Kq?}$F9DG*U#m4j<?CXg|Ojm$$BAC0^LbVJgQ^JKTgFn{8%S`I+q6*IbOgz-lKdiqGf3@34-&+e^>&0tFqc4Zr{!}y0B>MHME~Wf}{OQnjwj*6BXHt+fm^JF4vAy<3y1J|YTB~oJSP5uzJFt==8yfD)=};H`L=BmcP)Oe406@v26uA}>y3JQWr~r<siUU1`UmCS0)e~7qK`4+nzRKxEJJI8}1_zjbsSqGfrrI?1WVuqp#2b6VF@4*F0Zk-Xb}kSH2gn<^!|Z7wJe-&*MJPcSNmznmq9uBFu}DNoCLJG1s{<D!+Dz$7K;A=X1zH^BuC;bB{Z=>C?Je>;+=(j2=}Ucl;+F~kWe@?<gube(43FRH=4`o94HlJ25UEgg9QCk5i3ZSyHk%$~`O0lvtyHw<^Q<i<E9WcV%0<N922klvb}w?UM&_ec^`F4qVQlt{INpRq^UF-kcxAEEh!A`0LC?dQR>x%kW4Hbc5kPTZc<HY9PFD0&Gapu7n^Gs4WRgi!-<uxMn<Pl_-0w_D^5^D>v|{0C5gwwAp2Qw<t^6UU$~a=zKJuUPPR2_=*-mJ9Fu}UdekfnhAWz0tOM?3)J@(7jDzA|pNSCmUOge2>@4k%iz}UqYviNUMXc@w`_;w{v7tX>a_(X(ZeDoF`n9tQku|G+eShV|@oW@niZ&9juO{4x>V6(`!?Kqt6E&i1lCZgLcF>lCRIK$i1XrrZ7{c>0#0M86ExKPNFR?G$5=!@*nx)7y*{r07)LM#R8N+CNnl0fq+(s+PafNb74DF@&-!Fk+oQL_9p%oWOTsqTN6%q{Il+T34XsxV%6R-%-{((O;6r2?|d?z0(8)j*dCKWK~=IetgrYgoy0z>0mZFM|Dix1CWIj6VFPpc5WFD?%(nk}SD|&9W@~8m71BvN=3ywL?EMUBY+w9XDVHO8$~~H#0t5uAEfM)y(OOyWCLsUUHBp>_+O2dgVtNs_xMM(;Ns1w?w7(nHu%gc16v?&cLFNS#768rxO$}X_{8beMik-2U75}EX1~Fo&~)l9?n7hQS$ocK_4_b=n}-&VmWD_h&<wYkx4&c7I3YkgHm^7!n9Qmf~{TdGf{g_uuDh*o=}VVq|95}ndZ~Siq@~5-SnP7h-^T$k5>MPf&4*-43*#fbdO=doPn?C&3f8AiMtCE5T4uqoCE#Ec^!!c_g#><eXW9ehbjP?(cCFZPN#8X(=!<Zw(TMzM_P%0_X*+7-0%B&Z<O?dSw3f<vD)A0XutLoRc9-KG9X3p4I>q^lpEuQH#mMMy{^-Rn?i7wlO^^8&6g4RL{w;fF)?oynRevn=jl^9(-P$~<B17e=`pThH{*3LOMw@5fv)Cm!yJ)L?VGbE?9K3cRU33O<2fEn@*0g-<SCZS<Iwt9LojZzvV;_bZ^N#=5htL(W+2UE9f`-HhDUMkw#oG68gFn=hE!d=N)fI)Enl22E}Vc8l>-lo^y`iwP_s7RA$O3`1cf@3&zlRN*m%7lPj4w$t%EppNl#rs8Z!63O_qOPx;2b=ca)ltZy;mPQy*f2vp^F@QgP9wU9fs?h?k7w2bqgF>VCI-3<|Sr9s~TlCP3*Sy|klTR(j(NCzz$k@}yG$#AaDM_RMp;dW*MpGqcyeRNy(|&xm%|LX9qCu2z%xJ77;*7?iW4N^5eBkTgTs{Xe;sCk#|g<qcfTYZ51k@&Yv3X%g<bmBmcOUlktRb&9w-%AuV;PB3|>D8e;c;J571EaA`7)QVi~%;jvejaUX0fCrj-#&;`KFvogaN$d5_Hri>9(7q9}%wbkj5ZJ0U*IV9d@iI-<e**lYC1!OktDqd~o!|D=FzM85-d6<liFMEq>N7SB^$+u;d4t79k|mV706q^#&|<`1t5}4`m-krnS!X<~unBNUSBucBwzfeMsj3Js`{q21#F;G;>-mfFth)k2^8ljvT78^O>`{`~JtK0{szsCKNVo#EBjVbA6Wfj-Bcj9KY>8RBvWDQPA`pVcJyuM^-AkCn&M5z>E>6cOUh-T`Q}{*wcPX?+u>oFBkW5{xy}q}!<tug|x(S|4x~2Ib!}SxuhTC^-TFlU#mtOr5cBF+6|1cVWl-S4&J^XUg{rJ-vTxZj65)tE-uCkZBE9jT}Yp>E$nc8>6_lu&H|A?6NC!+EE#AG=rv3{yOLDoi$&X!#Fu$O0nHYplhL#ep$inFTMf@>Ios}BrzdWl`axk`Bn{IKVg@_EC9IpgOwDX76+>3w$gl-HAD6&sOS4*wdzH$Ww>3<ng+yqM}|5{zus1<RO!391ehDkF;akTUl_lXz3^VyUqtz&k^^pUe=#XpR9*pW<Uct4CeKFi0Wo)kQVsi0`sS0bUPyCaL5M86B<=m0pfvuo4W`?J%e!K*_2u%Ly^p6-#Ny)Ht<pLSpsJPLP>tJHeE7g5;>YGwcHtS6%6$jh~+2k8y{{k4b$ECyc)ntTF}JkWm2jLTBDI;ZL3PKE&TkX`kq%yIvien?V!@Z4>&?5J(vDU$5QFaX~@|TB)Ig*x+guJRhkykIwlysaTC3_OdwU=z4)OxCJH2^kHSZv@If&DxJh<aEWz!PXncQ;t~|SfC!%QH`$;8TbNV~aE~SD3_R0xj0E--OdEoe!`Z)%bMgC9(&OrA5RZMofM#ot07F8SXQ^6G&u&)5ra?O>$Dj9scL;|30W^*l8+Q<(H%ryz&=MWj2_PwHzP4#B{vR1h<Ur$L_ai;n^2xE>HHkC@F8Qok{5|}?St{X0T3KwbLBLcW%!n>Lq-VT`jin_hOTU5+`?;?=Sz#IHl_O1zp?SoakbDx4s+S!zvc!76MX7)t?hD-l+%uYL=_k+k&5Cj|X3G$#d)_PKg<UjdkeOd+_2bhO_tfEg*fUJN@#J~`iSso#G>;||(0QeSJY~T<vyOYv=m2oFm;O3IgSKq=U(jhg_1mkli^`skR%PIxkOKRalp`3$ZiD;`6-^lyTgp7g%zVUQPhJOnL~}`V9N<X8jbS<Gn316w=L3+wV3u>_OpMJd8fYMZ!x}E<@m63Cu#ilkV|6!}NYy(5SahjD)2P>L^yGsFzzq8V3N>e^JEw+!-vze)$GfJ>E~!v40LWI7yZDlKa4;52q+QADC%Lc@ALxn~et<d8w;kCP;WaOipP3bxt${kDA2Gm-a5mPa0>n0TR@7C2Lw=@1&Lj9#zYmT2^poJljvsqCNf}HEg+NDMw(&_LP%3=!F;n|HX7(P10q2VfMpDoVxR};zg;f*$KS!k|o?Z6sU|}~*2bRYmZkx-G%+e{DX(CJP;m-;^9(geXE7YWs_UOB3og#0~sG9*z%S*#7bR$2Ef_7>j*<U|Up*{#qNh9A;F$`1G%APpbSle*t<)CA#&v3a8PNuUaH3?i$E2dh&Yv;sD%i!!Bwp$4P1EaFhm8Z8ObSWfc5w6oIPtu8crD>(;FJfr{aiw_S5*_SVt5(*6D<~a3V9iVa%Weow1Q<)Ibj^*AveCtMZiDm64j5w+AuYp6PCW9w$qT&gMyO?wNSc;c$0z!1xp?~lB|MrXMU;S376+5yGJW!JPZAzwwEyVmiM&qKu)K?}q(~jJ;yAzLY)?BfyGA}{DmY}_A%{?}OHXdOL(EB&-=y8lU;~6%e2j<6OYyhh(MeaObY!x1SE`|s{nVpS@$$KRoN;w$i#~&_`e~tSeOqY=XL3443Uoqg*CEE$yGymrd<O05X}S<jwqdTrnJ0uFfUjaY`)JT|z3q;FE6A$;v3Jyu<qnH#Ds!Rtb_O_S4CAQtbQ&8J53tx`1-a%f0z56U`sb3}EZm~yC(e-+c-PcqTQrD~l57Kr$JUunM!Ibx=2KeM6CD}KW|Z}F-JP0RKD)*)d{R8&Y2Z3)7(E5{7y`2@+l#yiffcU+w>tKJKpH=_4kKtnG^Hhag_NO_MCA~B>WGlM{qZg`1DY`HH{XQa8wcEh69~%%YDCUv^LSNMb3PddZ`6CjEQ9Z!`?fLnuz31zPwK)2KeN^Ba!M0oPcz+RfmstIR&`NiBG=u_#F`~^G(SpyWJAyxMOEXUlLm&`;fhWP!x;G+8)RzPON-Vo?I&+^m?{!ISJ`wgftcgADVR~pv1SKQe#2bKtj|=?#@Cbgw#}iy61lF>et2kJ=uF6r{rLynK`d_+BVy}H;JX432#Ld1T95)vo-$u>h&lD23JvDU9Ygw{<3VFBd#r0icj#y-$K9EbgG?vi6dUeVqv&|f&2w(2fGP;PY<+=WGvqYNVnu7mInI#ZtiN;GT>hNF$IK(f#*bq4u-QYXyz~c(n%p0<Ny~1XWTY^#D&-N6HCOJ1C;G!$$(o<5>1z94;H_#3P7tT5)?MX$Cg*RaxBe0v<lWY6zf}*8-fLHsJjflc=D#1LyfE{QSXvNa*m`jnYeCmwC=@x$<l0Dgz*nP2yc^d8FOEK*M%F`lP)hQ>DXhJ?fKhb%hqXSg93%icg501faFOi<JzZ`=IOZClAU8Lk>lcLXznCX6et4C0@CIJSdsn{FvF?|a$vxmCq3To?fVz@^@JF{KvpEWfoqS6;mW_$<%{S(0P)aAHWR42Zot;+(%)blKbc<o3DUW@oXAXQ5)aLCoGZgj(2Y!!c=nm|nsg$Zb?IfQ1{2~MbJL9t>FEC|^|NPyuA+8gzjne~A2KG9bT0}#|9#N{>1bQvNmle)V>)UQZT%mTmF_EW&v3J(%Wsh!c{M<6m>Rv~S9H)90AA@0OAn?i8&_GNWJC6V|6qQ#?7UletD7m9$CH=v)jyEWO`iFx$r^+v#nY!9=i|Jw!|DFWeOA>)VFi0Vg6ib!?@?JS0%OXS-g||~%)bcy0+EjhW@*wz#(H8yOi*hC1^*vgJOj`HT;XMcXjBAH!dRV(4CtQ0uAsdu#I|BrWjxNl4-U>X5yF(f(SuF7G=k8@)Mc|M}@Q&4xkK!ZKT9xbB75*{Ny44_(8h1NKA2fOLL&Sni9@q#>2hvgE)ZhwFm`+4cpCfmmjo>^xMr#DAYq2Il=z540mk?s;Y6f!%5Zhl6U|NNj3pM1mSSN69T0%j(1o=`pqP}T)0K-;5CWAFc%V7EG-GbF2D-qRtvrJy92VJ{OdHOVV*jK5jht<X?LSW{6x}WcEoQrt{&GRLXl;M^!c;9I)Mu6kFuq!A&6vcTg?$LxutWFcNe7u@&h8w1-ft6=ISTbxK3N%1jV4~WF`vo5FBhLZRK+rj|tDXqEW8*nw|3*lsDl5rtxg=zP$e<A%*s?(ow-*TiW{^<vnq(90@#E%DKJ6E4?dB<$ke~*vI6QMT0G*ICLAb{}x8a;p7W?ulr!<|G>?&Pv^6);|{q*H0ErV2H@=O-;hI(kP3Ee?5BtPRZ49wVt2e4GwznPgoV8C#&G33brFgOtK-LBy^NUG<iB`dsCg~qt(_UWb+4VYKbFMS$Mnt0tlGuRjRivu9Rhe-}NwM(WUo<znAxS8BPW^BS;|Cur}nKoGd!3#d1`0PlUVGB6}cL({M%$oE-!eb}Q9~71`it?fb4)*r}Z^5MwaS^GG4f8x2W{k*_(Jk5Vt1-1@lY*WH-#f78%CA4<W7}=Q0;MsfttoE{xK1s(H#SCp8$CYS;tl1fp?H-_NC)*`DiO4=um$Qgr0qGY+SrMW_dUEW7{aF&H_u`(>FEO~V%8HnVUx5Ql(A{fC?$v^<!NO)lIig6nEm)V>L(=pzi1N9(0vTfhKm6%&XiMQK^l$&nEas?i&vr3HV-Uu@|)RNm$?W>uz3q<XDi}{{rHgjeKY;c*#KCiV*{H28WMw+H}Be9&Nr=3JI!%?i^sI|)d@2ET(8tF%eiWWrC~^^)XKq$uuphA3!VWQR5T6<y!Y2D#l?`z37ajny<WPPHKtn0dQr}Ff6S2%$)Iz4>?L<aWTZf`i0KZ^mbOI0J*IRDY(TSQzNS@LDV>062$kE3cCMIaWNe9^+IqB~8g8l27#m4JRYwNu_}<0dVHfc>r&A6Wg(rr{fKyzZQTX7z#hWvx8q^G%X5^dO-nyq!1<`XdidI=NuB4<=J#`Wuv=?fY4e9&z+h+TBIHfqydTs<L@GT}7iCY(MB~;FIzivcG*4cs&Fy4Vrx+_-s*b1%VNSL&**3_2CVVhlUphxu+7P>1ItXz|O@`Z?!xweGE5J?5nz2UTj4<AQg<G>G~tMIqZwVQ5ut5#JLr{y@rrFy5R2?u*uSvaM8v_9FE59>9aK<(;{=R*iPH-|*;8uMNPyBZ*iO-Qs$d~UA~+^6~rpW|%K;+$qfCU#|h?AttDGq&V+V*3z+pf10MhFfdVVqc4O>&l)~>O_TDfG940HUuG`-hg_jTM<<lqd{$kDS2`bc;oVi*VJgG7bn!)%JWXQWVoCq1)6-*%wHbMtj;rMMr9^BB2CTM;_DKghJ}Y(X1y-hc$5Sk)FbawemAsoUOY{T#YKfk4YS>~^*jV{09K;qE8Xb6+-UsT18}5?I4TybJ+<LxrZ;~_a63~iX*70h&abw+nlW!^XCTd({5AonHl@3^Fv}mXONn~_=^Cukvog<1x#kg#41o}dwZ#F4+7yY`>yiv`m1?HvjB8*N=ht-tvYtUCwkmXQn7|lU%PTR|4pGpkGynbdyM=rB7Fby=DCkQxI0WD_-r<wL#gtAL7BN`41$`3|+$+wDor=A$cOG2|kIk@2u+(zdKc~i7!X~<`-9SoF))h3zXf3-hg-i{0mu2Nrzl(2+4_mbx=dhHow9kkj0q9T-%X!R6RzyaC18sy}Qn^K?l%<JxRNpS3zz=%`E%Gav__U8v2EVwzqEt>AAJWDUsBlgK#7r=G>mJHpHt8wU45WoO5MSW}`s5X=QwPNSi0dL(oln9%t(3mE4DoU@u!TrKmySGA8tH)TV#_~k-yPJ)2%-m4wLa1kZ0B>7FpRt17wdtL_qh)ERmll_@n(5yIl0r&PE*FJX;iv|7`vOUu_d^<sIO?EprDUYb^seWv0}+SfuGiNE0F8ruk?Dui$6-P^(0p{xF1n`+o9vDtguA0M4kwUkw2=q+nWen8#M06I_uT9lkb&lBW27u=%C&%1?|<4Dg~YH$6Pc4XY*l}HFr#WZWXDjgJP@N#bkRPvi2gUeHdv5DWE8V5`o4>IWKo?YDbPw0M_&?@74j_)!llACp+~dq6CqJJ>^7>z0Nt=w72r|qTy`4GIbG`&V%0XIQDm$SF**F;Gy0yhbX5dJbK($!$?P8H1TSXC4L~>%i5ersOGz(Y_iibR(f(BtGgj;%#QK%=xrxFgdq8Fa~j?*t^>GSAM?gf+G;nKvJ7ClF9@cyv4~Q)fp$bddUE<5F#+GnqqQ{ESl`~g$=$p>(vEzS2$qG%<1vki|G#Sg&i(|j61%e3q1C1PMR6@bFe_~hiXqb5YDfsdfQcbYsr|1{xEtIaUb|R_rt@@WPXBtWAm4VJ3qL3LS$k9}r!vvDay%dVHQE3T^laJ&D0dL(t)5NVO6mG=5%ux_FwOaF)%iZiO%I}uI_If#bY{Cg*va6wR~}oiv4i{^+Blr+0jZ9RlwyYd>o->4XuqHB%ExduG1H==^h$(siW+*lH3~IwAh|e<fm74rHTq@_nKNDOaHP;-cLD`ka`Gb#OwT0aN^#$9Bod*`CV&U=p+%?0g9CcbR^I7hkg3KPqW{KG@G#7f&E^1|OTH5twGI9zZ-QLc(zx6MR=6Os*Q{*yeRcE-yAN8YfJjcnKJGlWnZ|m1K}?eTs*|Q*;`Mr&`4skLsnv`Bkwl{m&KHenEYLFn=oVo`vAoMnl1BUP+Cb(ljF}de4oI+iN=Wg14S*$n#((?ZSDA&)%TnmW%NCRQ4;3slyTr$bwsdDGb5`JVhwm{Yxfrq<lb0pk^A=|qH1RnD=RdziK98BS%*44=Rf_K2StvD9K+~Fuv+H{rW(<nC^wyk<#o*B3FXe2M#^s-UA`x}_V9yqz_<GMq23v?GbGR1Wg*;=tEd}T9w~CfsXIW#XqJFdrNtDgIBUShsc4Zt9lwq~(A>R)UZsl0OPl_H4GUV~`AmlM-N9shNB5HRGMb1)#b>gQZnUy%-#sHY#(dPFaAx9jvM$xRu_i2$G6AG#e)j?=f^?mvBNGnI<;0v8E|3$kMEt`O~Qv~M?AR@EUl|bMNDz6<-fmEuZXbndMB)H~z>MRp6rZCi^n?V$qYn1mExzB0AbWhU5A;(4G2kG%=u2~UGrvI8QYAJtxyJ_Hy+ICTsaEL0)kCWlC7>7FkBt+H8p&9LC_d30jB}unuD0p%Yi_=$dIxVoP2yswFmnBkManWTx&2bl9;7}0-?bAt@HAEin)ot8Ehr4yA^+fvc*2tVZQGSJ@k6=s(P*CITWY@ksCKIJu?WdBkIY^{L{R4@QP|T9{%-hQU$GVJg26iZtfV%q(HbAms@9EAWSEH{UXuRw(X$@m{c`kys!6I3nQ~)T6{F1QYfsSrx4FZ4ie%4M>$*1TQihnadMPBbi5wZeFHI?UP{<I1$Su@r%)ewIDwG*HUpa_azNqET3p1(SFUig=Rs~OGbc8N~`0$0@2GmOFil|)47KkWJU8GXUQiW!wj?X>Q+Xj!+x^+ZgHoYKJPSWD?k^7Ww;r2#T<EKA(`*fm1Y{$@{N2g-TK(FlY*EFWjshb?ltZ_0<pLB1roj^D!zY&ec8^S;G9c*oFD&>Zm`XF0$c{ySELI#0b2p#k=v6doyiYSdc2DiY^o9@QyaoGaA)G>UkYN_Qu<j-~kE@F^H)%{eHt4nm`Xm%<LuWaidd61T^S3sl(?O&*6tL7Mx>uCp<Tf+3ZwPwDuotje(J@~Vevn?}VRD5j_#!#}@;soA@~ss#pD{Xl1ri_8zzuT)NO3vyMej0x4rF<1?;TaAkdqB1JWZ*tcFqGNxoz}x0zn|~Nom_?H2x?f7&I8)TR`0tYFVW@w8bh~h{G7o6f1DjCiEAN+3f0BWCbz<%Yf<}03kQ;{P7y`4rO1XN3whXa*qwQXsR1Mt`0XxC-_K+fi$HrHxAHr*{F`aaR)3)QWx~;Cs$Hz`prfn4I@a+CaFP|co6h~pAsx7lLp{;hZHA4NU#*c}0?ywfaEqbX9mx!&}&Dd!>dl}2D*UfDvKhbmYq7Fde_*QiigmR#^+KXvv?=N;PETihh^(<!$>|x7$?qqm6^+GkW2j)s<Z!%EKGGG+U=3rf5t-{u{^U>8&WXe2QQG5vAO28cQPl=i1762G5>J0Dv@zX0_O3L@RSAllZgMu>dZ~N|`2?v2<{{`3-a2eV{aCkyx1Hl$O#k_sLbzMM5H0D_U1K6DHBTCeTJ#z}NinL?marlZ?*t7~3a=I%vSQ$t`udqP&bhW}ED-q@)sKM`#Lm>tAa4^CC$eLn8d}KSioa?2~TU4@N<6F;+vu9>QnUrmrp?OVJD?7-JT*Ea#6&%L$KTSSo?i-IgDwPb0Fg9trr<9C0;dw^N#!zSJ&!Z5;;lMx_`{X|78V9kHPn;(X9yXI@)<DE06X0JDqa(91CFLJ|k;lMKs&)kG9{CGHm>tefg0Bp15E@+JH)B$5U`%dN!`}n$i+s~%#TVF)z0Fl9$FX~Gk(G-(4$B1=Mnny=jcn0trmI<8_!4-`Fgh0*RE7%bW?ON%1kwssJ#XMDk&?Yh{HZEexQZ6vZ45?2iT=zMY9Vux_n<Z)P~qV&&@dCsw{%vo*TZ0dt{|1Cx-}Q`&cyt-W4M|)*BsywM@;3)<m|Yc#yVkKE>dxgex1EMfTqB2A2D>Pv&uMFpmLqJLsGAq#B7bj{Qzvxw2B^I&uvB^7qRhF9E;F~;Q5+YFpY<tA*CfTu@86mllBgNk+ubwSfFilAgBEYL2L{wkF0(Jy3>N?Rsz66D0AGqAvJ_gVJ+&!W17Ehnx<sN<r>~DgNh`Jxg5J~&Q9Qsk(xSPhq{GOs*kPv<`=4=v%%uQ(c(sUgr4RLS{+CZYbxcQTa!~(NFIq{P1ul1=<1A8ANyuZA<Wp*&J52M!<sA9GEzIqUb$5Q_J2du2&*M|Cz~tziQRmE@^^v3H;g1CZJ{*sco=k_Qp837_7-B^JIG*!$v3p_->IiOyC53@s^4&Z(>t#J0AN~7=}LH+po0pj%uzYCWbRT^L82aX%<dPO;~_egfUM$7ENO*UoZ~X9d}#yZDE5vi`D<1qLttFzfwY^_*}${gkbaT+Wl`K<xWS!l8mEz}Jaa13bhm?QE2s7mwFS*a#>rGbW?xiZ5O^4C1%?*AV~nKyMSmGIthGK509KA-O!y$}gD{Lb1SM0SC1}fpC^U34$5Ub+0T#07ypQZQ+SdB$(0A)*K!pza`FbkhSy>|7;e0fv{$d=iHp2k^M~gX@hDTPbAKyDww(#3ZH49%QA~>+-Gfu}V4r>GmfOYHvReLs^c{b#yC*Vbv)%kzXw(<9gk%9y-v(5VtRMnQ@KE)+tZPP{PbN}&Zd_u$l=kLt^XfiJD^mUGLN$Tpp{5;(T7L%<(Gq0ZCB1yIS);O|<;d6w9*^%kywzh?5Huu^MkJ)Vr(_o3Cpqw5R?s-*zB-c}U=+(K*uKPteW)IIxb1;j)o3>?guZ6mn`4cc8x4kJ`V0AQ_wtK8*+ElD=Vh~8k%aO#1z={9PnIcnC48?-zKdnu;j>hvg8M_87?;D}jg@UWr779MO^$KvYEp94~7XxWby-vP|l6X1COaT;dfxq*GFHnp${>O&tAc&MLyTzctYfQ9_Xr0-9eH%8R3owfAAueXj`0#j46qxH0oNcP4&$`G-hEnN-6@)*#$>kJGPML&HNq?;lrye|L23nhB08kG2zy@?mAC*gmCrADCSly$_#T^PxU<;_cgO!$(RH{371pRS_pcM15d_KekH7IA-540Mtcz6uoWeaxyjJMelweY5Iw^^e0CyES^OB1{j_47PuWJWIE)1NC9j|48KiM^zH3s-5#?)=r`K4+w|e|=V>+0wdwk&L=X^wYp4-I{(wo5Hvd$=8zhJcRnqu|w;9)!}YqQ_Cqr=>Yrbfr{G}YodD>H7~#_LMBz}k;*<{a2+Ttw~9oNMg>QUo^Kx~3mpqMw59A8Q8UGB)?o~=)-sH8jjD=ndVDL2A*ARAFmK7Cu}G4G>emg)^tTTAWy8SKw5Kg>VEsJ+0)OP}vyrX#Tc_4mfrjSJp<B{&yv!wIOu3P;5C0her5R12P;WSAQ={8e5_8lI5_m<wfl`vAQ~(>ap8~4y_b-Dr^n9{0>U{$KqjVYCS4EalX2W|f!lZ!qY#H^L4e#HW1=_jTGB1G%0leTN9L!(ULjS3T1Kh7)rrzp&^XdBxmsTgUAmUcqg(q);ytlt<I;*HpZdnhqB(%5{dCfX(AP0J!cC`l661>Fe>c%~in~*DgV8DikhfAsVx0)cJYOLnOE4Ewmyg^=rSN(9nQxY%SHt^sVw}DsG=Wbb3OX>wBtu9QCl%gOc&Ix0q_`B_OoVo446gMPXFk0(!5ZXPkIC8LJGh^M}61n9CUqBxs{-Dyf3Kjyv102leYQ#MqqF5Hh1EAk1SP^U;ffSvLPp|+Ved2I{Mu7%0ia*dC3@1u_es53LCkSRFDV3xL?;yVW9trRtE2=Q0!22H{-IsHhaEega*(@&Q-q<r#k~$V*cNHi8rw{^44e?i2T)W?lL?k>*_Hs=76YdO-;)?Yv)VA~@sp8DdNk>GjafQdS6HP1^QtYFyJF$DVx4VS~Og-H>AYqRm7-f_qKs7czMN}iziEeNPZgk0>i)%<$UAA+&RemLeGIOQ2xBpM)Fm#k+7)+nd+#LfKM&gCg)1o`7h@mD>Nv_(=8kgU2dD>dzd=V$_0wiA8f}78(SqNOVDGL+8N~9??`^vmS-UcW+YmsxQgXlpZ0Evj}=K>(wM#6d0x;=n&HWN_8Ie_4uOt7=Xj9<)HW}ubWil3sqZT*8Llh>N~0KjNf)3*hFKHv?5B_Ieat#`0_ZZZ-wN*Bj*z#kde+6*mdvYPdEpg)LOAj<L?^Fnq5*<YR^8j0gGKjW6KqSku+in$nOO%Ho6P+DxbIUa$?=Ou?zXmAvPo2R3?_B_3iZuw^DhLb|!VHOZDK|<kmL2gt|8qcO&6&1@}0Eg8bcxzwQ(jj{B$?{M<(Mf_>hK^sQU*8ezfk{y{kT=Jc5_Y8f8yr!a3ZR0Cchj6E$Wud(rqk3Dh&lECw?Bk>)3I^+Y?ce#y~b<@$;Scz*?gdA#rg3BCqH5NB(g|pLl}_&#BbSAi<JB<$fBmxsu4L-ph2bS&Mksu2`x=HVaqwd@oPfBuqHj*5hQv!I=jvuU8S5b`?Lt{+Ov_fV9^`@LTs}ZKFIqIB7o*mInZb6M0B9Mq<qVydbG>J07`X81w#!+coVjm3UGVUQ1tOLKxbIK`P-?~0R@OjlGjXA!F-^<by+<8qhb$JW!`~NGpu_!&<Y`ELNN`GHg>5~%SGP;4E(+u7*NAP!;d2{(nw5WIHYrWEK$ZUL+k-&PCF7slsHj4Kom${6#f4~DH18VoKW@ag|v2xZxm1yBb1=A3ii1mF=;qeu@~Vm1!JtKC_#@E<UR=uRCo4)9&v_{u}Gk~V0!6f?jn5tLM+}Gr;Wb1!kfd`1RP}pG)keP5TU{+PKkdU0VCxP1@Jw1o4MtA;~oXiLPBN<2o*F0%<29`FXSQ7?vhjW;Z|8lb=O2x(pay~`ao!c2^)Unj?K$fFNO!sqN*#5hf%8>OJcDP!PQb>MoM5^w1$@WE1$=JA2>X^eG(mE6RkB`$wIOQ5Bx$NB=2C!5sj@3s4dpJP_>XN5{mAgfLrALpj2?B5ucMR4wyTEc4y3YYp06LTGPJP8EC2ucGM6oO)RD)Y(zAz5ZMj^A;$^N<2(gNJAVw<o?$%O2r?zWT&!X~x+tv>;VgJ$BL$}4Ei^4WKNZ2#s>&1NRkclMylxJAU!@YQ8pkt%f?m$V><<L1dVaCL0)JE`7Zp%n1=mI?GjNuxtOlq~VR6T@Yq>{onN&rCK!rTvkY;(n<pqd~@J~8WBV#op0#7joXEU?q>jCcF#~sieElfkiKUoUvqn2npJ`m(LqJS^6X~<wqf|I$1tjkK=&y=vmd|NuaM)Fg<rb-j7cqe5I%TOY+;B<2?#ki#0NeSPNKr@erQ5<K)+Q9hyV*Gbnix&__9oPq|J*gxUmXWP=wuh|C=W`chcBte?93H9WrHlNI01$dODg%K6pQxaqxD3U$ycQi_<UB7-Wu)pn#I6pEEqw4{H9DumvyuaQAlLaQ?k8c#(xK!uyQUP&a54v7cEg37g<ZU|3l8PI|1bfKD*a*|4xiNzM2oo%<9|Lff?gX39qnwicN;kpdt{}ontW9?SC#WH<00i<ny2(RAnFxESfjQUIEj{WaGxR2BE35^UAvS+RuI1HL?cC_e6GNFTz_^vAU$;Fz`W>Zd+`N42sE;v5>kcRIq%#$-3@B9c7F6ys_yjU2cIMr`A$ix)K?Ii%J~BFGotNvKIK?wLnINc16{@55xBtnB*4g4%q(3T#QM+3_B+_P`g<!X0#_4lpbwI4mT+X;xtxQlTqjXU(r-|N+B#f@{n_Pok4YIh4Py9IA-R~15(jtZ<m=tb(gF#e$llupEeoa*6O#6E+h{9V0XRQ{XoAbB3_(CkzK8LRhpVDl0Co3BPhnK$MruoWz`?WKAjc2Z4+#NfbDGyHjNoEQV3k`nBlh$Y)McrN*ikACZB0*QhnF7?i;{n0?(>fuA2f2!`6}RG*Y@A*Ck0%_#T+Uvw>!btySL<=@6xe#<4WTdl|+W<0C?V{DKRdgg{@hZ^VuIxfD%7=PXymA45a@7mkwJvUQOu*W;VH;Aspwy83p$EB@+yx{!rZQAZv^+<1T5Fs(NA0EA^(?n$-CL&W&#i{PZtmP`!zocUW@%0Hwols1`!1;`bvI2VHJrPS+whb7nbmj{d!i3TVY>1NPsb@9l?HL^-cILZLZI47lJCaFv`DwqSE@7QWq#1hnoK9`;7-##Y?uKl$;I_k967#yuWtD=(l27{Li-&C))3+dK-3R{$AX<Z`=sIL2SeJCz^Ep{PFN0alaV0uqw>i{`~-H!9<-=f*U?>;`~J2!&Ijds^N?iK=_nBiAKntDVHhp(KiqYs-Xf!2n2PQX~G8lLkO%HHnw#W5Y^6ABp6ELIbw)ThvI<u0_c0`yc0o@Ivb#PYFCZ5gLlve!)MfWv9%xS7(j)pP%?Z^_6Q7gZ4#drnunF{ma%;UqU0<C%A0@XkAuakbheyVeY_t!H_g!9(wMAlQVals~7oquGbS#CXO6Z)PP0y;k;p|xPE=C8a+492wVI%#pVtZ8&eL|63-`>u0G)_5OCYM(PCqA+7;cJ(gL`AGJLdW^ldpPcK^o-1PgqOxO-a6XRBPrz~e5fzakRyfBqr}AyUKSz|9*CPp#q@-USMsOc)ML)J57>h_L1*fi@05D*VZNTHI?|z&LV+Mm7el2^%BNkpSgHm1VYvY)Mo#a%lIe_KKh&vVoRVN6TI3d5tR+Xg!z0JgL0*V)%>78O?6+_6zaM>xQ0%xl+}iWTDe-9SEM>>@{C6SO=88DM}!VHc1P@ERUG0dtFF%bKt;<)FpO1`sr+L>O60gJzl_?;aD-ScQ6uDkd4KwU`W2<#~^G>?+<i$x4i#{2?gKGY;`!A#?Qt=EOC3$4-}zvkGwKAS~qnn=YxkwV^tA;A7Ezf9>D%r3l`>M`o#ND`?cpI4ohk*#j=P_-SWa(F@#Tv$nkuHW_+PE2d8pPYA|s9jTY&B1mKJf1joLyB`{*K?^XP7pczs+zVr^X$DroBv&?%i0>CKo4%o90x|Akz7b*}mzw(-i#0RG3?W^yv(zcI649&0LB7|8fWOd!hhRN()cqfqxM`NXOuF1jgMV0qpJv3oi?ZPV^MIAvGnt{!_%5q3Bv>k$Fc^Abzo}nCos}EJ6tHA~wCWGd8seU$HBXzz)u<ItE&57tnnMHg~G_MS45c8AyqGt^NS^MhL`hoi6@2kkgju>j(39sraYED7blq8Sat~IxuZ!)>A0<Vt}1t%Y9WGILAYtsotr0f3~V+DK*eL5_-Th`{&`A_LmtK2uRNzM{TX8mdh35|^MVf!+Qy2_NbxGCL5S~}p-lToFQEpc?dx=vSc-#EU-)HW|tB{$=TI=&a5;qOKiR<o*_961`YMm-yt`qWYBhovA76bZkJ!5UzzklVvVR<8bheql8=Hyfoatf#+0BPlL%pqW)e)x}WhI?iSgGEcBEe;qCnw1Pzr7g#kBoD(aWjC)-O`&I~Pv8|?Fvl-Ei<4F#+qhP{kl#9H5-{sZ^uJ7HT;Crwfr6=C48G`~-%1^_#&ToqPp4d`7B=d1hNVi03%qW2S*HU&Qhi5a@2uAN#A%53cod$*pf8wIXmXp3P)X|4japaQ0(lGQ^2*|mh62-RIhmX7E)Q@AH;6-FGXd`!s0czVg9v%QEuje-%##!;X5@96XyUf?I#OG=`II5gz^8if@{-i%yI#CIdu<C8#Cn;x)E7;9S;kpu#@1T?YNWH?Mbf*>mBonmeKlMV}T%*hklVS?fn68}_nl|#PlWt;tijK8fV&Nn<qJ0u-*CWouu#)Mg@cp}aqaIu<^D@UHJ#uY;4Q@9_c;l`uSBOqER;ve{k-tIsb;*=MP(pQ4R44@{OgCx5Q58U~pUi)BE53{iDiP3%C^O~|GQ+HcXx}#SF9pL^t1lJ&?=)#(#_Khnl~8$eVBlV}s`VWM)Y_{6dBU9mBWJKdQes`om39$zX*bRK;fb*xDjZ17WR26dX4&~4a{HEvYLF@$Ow-zYg^G(Jl&|D%QOd*7Qczk0ZhkRiqj7@Jf!Tn%M6D^cvq5hI8jIW8+5(X3I+Qpzi9qx^Iwx&Yoy7cc(uK`i+m3Lx#iL6h1H%=+m#M%#e1CPk;lMPE3XPNaR(R(LvOc8H>Yf8YlWCjCLsc8K(;mk{NExQ5JBme^;6B&GAYZ*!Fn$ew;zaz}6Vl`=LTgfq0<Ug>Y0MsYuCDPxLTQDa8*gd-M;Zd?H^s$&X}g!~)bbPo_C?TG2EPh7$#%n3z5GF_jG&WPxp)ygm~-Oji2>osfU>ywuHlKnD9Zm&urr(tT}79I1sw)_4XXs_3u{B{m>3iLZ4-QH>qg=8)?9Op?U<~&k|r-nL1ek%==}o)z`-!mf!JcpXk4r;ay(L=seBT!nrf2;bec~PJYr<*C-gwnl9)_S<KSC^(`M&rtmCxO#z%<G;H*;US8#=K>CUvNkNp%WIu;wxg!YiR;@xRX#V?-ZLM0MQNM*{pJe(~|5zLV-2Am|i|NJ8ayk`-#2N6b{sKCJ*@*bpDObk4&c)4Cer8lRxG88YTkQ^1^mk_ysh4I$z=|=@ewPYhz5~k+Hg^a-FFxMz&c%XR+hlNKv(H#%dAG~{5SCSoU+J*#=JC1iH6W{3N|I`u`Ay+=x4pL-efy|^nXNKcGw>#jIj!a)-P#NqN%ZzY>b6oDEI(N~lLpTnai8?L>aPyvb8fQ4>J-sQNR0Ol#uCq?*cAN4IefHqr9Cw@QWkufv6XYMaNospurpm-5WO<n8n6b03Fiy#9okzpgfAuZt^DmsZuAqm?a^r6p1<3bSrYegCI%?#PM66YUF8M4pbD6RtGXAI6j60nMj+_Y0(<ggoq3B#3qn2^(jhQiuoH>~Imo-i!SE(#PH0Oo8zLyrdCCdL+m-dL8*I%9HxPL)WyOl4XRhDf4pExhg0hdoU;?y&O&w5O%ojZNHU2vfKjMYmOroCsiYC(GiGN_e%0pbn>jRPHN9R`TAVphT_7)BwK;_6JMM))R0Mmh|}@?YDvG|?t&ToJ8N#gX~eW;_&-5aG*mB+gb?ocJk3^f$I!PRPC_GG-`m3ERF#lXFyMDe^PEhPda`{~}>zTfe#F^R(c8$ZFH_=&pcF<FP*thELle<~nY>sc{Eajun2!?R<8(C6-t56yUz)a*Cr;4;qy#trbo)rr+%ZaKQypJBd1O@O-aFw&PB-fN{b8UlZvQswIxess_O0P7tdFOZT!w5;-IYlZ9Kemf^JulGo&OQ*$Ey{p*)wI7NA+R<XqITM8j+rSI2PMTjYvHBoQ0xg=J0PBBKy7Qv@Zb7$NkTTUw`_a6n-)~_>z_tQ_?uRV~H_@n5mfB|1C3h4AWwCNDyJ{j>fnfW#qw9&0JohB_Uj&MK|qE1!sXqgFrp~sUff&Dp5Kb1Xb^l_e8HI%w|a&BD+3i%tzqVYA-H2;ZEB6DMTffL%wVordfM(?`SaTVS?-(6bd2n24d*2`W8qoVXFJ8yYD|LnIv%7IJo)!u>AJ!Tw!hhhrJ6|8Tr=;gDUatd-&h(ROI(tCl|D!&58#w2kg;14knlik6<BdYQhvhyS3`YL0ssJz|yJw;KGcY^eMU5T%ay15kB@l{s;*+$2<Y+`I5^Nz5HB?w0qJJicrXf!nz{uMv;4rUmK38S;WOBprEl{D1^6cO}Dc%Krv1+MdBk{U1MGRN!kj=Wk_%6ubHh$;Rr?~DJyJs}qv4|mn}A14@t4ktpfR%9CI<Vd9V?rEn0Cy<i-_DjEz3G>x!GfAg6954!}k{L+2WmMSRF9BH$3VsD9-0tT1nke)_!N=Wv*R7&U6d-WHJI}xIWT4l2o9MVOR(F{mQ@;~|Or5QjcTpuD^gQi`;K1%osGC8V-UQv+GE5bZmA+~c#ONeFk11M^LUhaI`*M!49`|b&$c^&JS`JzhC`Z>>wN~-0>Q+xOJ~S97qVoAvO~|0WAXuc6F^WGBPX%<x;>B6Ic=2)31i#=M8NZ;eYy5F`wTAjP!$<X^V~F`DafDOqkN%LmO2Y(`08i_!V$gF_6aH45@$~Z1mrqj$+eLPwJsdn_?iOOXv9LniF6Ml(tI366{vhW;YS(du<5G0cKyry3^mc|pxc!vZasjn5gOksJu3Nw~s<eVA!-&jV%(D1`SgdR};*-CVZ!Rbh6LS7Hn&*c}-dOq&=HK~b+F}$qSPUYQpHEf9+A{@Z9R5zC3RCO|P(;OtDAphG(0Ux|<rkL5v=ehp&s``6s`MN2jp<V{O1Ey#y@rlcM!53}kKuZ~>(u!=O9(Rim4$e1Jmw8}_@iq8y@TF$t~SUQ=ReLDDSILsmy?p0Gn{cwIj@m-6jS=;Jmr{f2jD)I0W!-l+x7JOji9HmTF+zSKat4E=Rr^ly^YBTaBIJt5+O_(ElaMnG=#KhuJ@L{`6z3FFf&xdH=fUVX)wq>?zjsbs=s=A59n>jVQs$GzZUi$`){`8mUN)#Wabt}yLrt(gWuHfLC@pHV9eH(#8Qu>T$ViuUuJU3zE;1nekm;;xOY(O7?^9Km10O_$;ku*X_lxd+DVpUflD-n(W+BQr7M80@dj?f5P)3U&FbxnV;`1-=}2{Y$$gFL8f=R^L1nt#A*8I;3%$Z2BN^UG!JMpuYrLMH>US6X4HRJ3jywJNS}l}l9=KYa_wGWz0fv5Z3rn(5S{bnc!l!ntdKFw;wPY6RMssW>X<S+iDyyTsu8jCinWYw}qw?2((I%GY8sQfrZYj_O6!4cSzo|B#7VP-6|MGJ+pCq&^L@9V{%ZW@4K!^sYmwKqD(u~%IzaQ&}wtx9y=~M!V02)*)OElm1QTdZTH#f%%dU-m^7uXr?_>Lyk8x=&K=c0y1OStA?^D&sZ8ZaFb@%^h}`gqEABZ}IErs)sd0K<@*_$G?@Q=B|lOQSi28R&##dT#wPNytiQQ<wxOCK^vaNPdnl`ge?L|3~Or$K*QsDT!Zku_{)N;fByX?>PrK>syzlW+5JXW?tG6^s;{#wAl?BuEie84m8M(DGN0^mT+wqErWbTB+!jhs>7I#9o(p$>@>R|-Dj5)HGum%UrQ$V>nJ=`3m~d{lLFzu6Y8tw%Do9N0$cZ6nnw@5CbEo}sjimQ@Uz=yHM%G6dmF9yp$9p|F&F{5A(q&~g;FxJ{h>ojLGDPPKbxMuSrLEgTV`Ly2|@fQpd-2e_sYa8FEMkv1uPjixV0kTPV$H%3Y(@-?Bnk@YJ?!PhuwjRrl!&{B$6hq)}!oM%mFwCcaGh}gT%5@L4dkC65cC%*6hb#MSeHITjl1#;N1NjJpQz<OqC3k^WQjz!~_9FyPQ-_fFNQH21nL5e!<IE(vv`;#qoo+eV6D?nYdqJeXwQ>I@17zged?Ig|mf4j&-OQu)XgEW@H?SAK<Olxs$B%2&{uF(`$v*FT!(`6c2d6S~9L6^&01k!++~0Sw@lsAm^!pW>rvgv8ZOBT*8PDN6WTdViUC7-lWk?6T+ug?JPA<ds)zm>469R&MLIrCy%7E2+}3;&6Wt1@j^%mlJ4lKf}O6igdp(nEF+s0OK}-VYwkssC;c~CkA|}k^0~IVsp`kTxkAuek|e@7^r`eMIbrr#>ji6cn-n>;^{?zVQ%M@5jY=Dy<KVwaDB4uQU>rn-U^2}n9NoX8=!WmO$2<H?uppa)9mIjfLX>wx#JP3q3__d<fXnh<fq>-2g8A;#@S5)p=8Ila$Y5jw_+H87=O?g|8z1-JVkak>AGwyCN4;$|A`F7LX$nQd2k>+$u-2q4ZuNHuxWP1ch8Z!-)O@p?bO0zf*ZxsEuWU_y@^UV4ug5SMC-Fc|Ze)9H<;Xh6awot4uK5}cJcr<<V$nq=2fiLzRSzqdAy!{Yt2!YokD}~Njll;xv$uNPBy(`uz4EWA7W3++Nslc(xxq?M##puPsle0LETUqLlr1x8cIi^&$On1<>Ja()_CDVu(fvz*)Z<8OdgcU9qlfbgFH?^~eNd=+a>rVwr^3Fip9v+je=*|`pXY{gz$LAz^WU4HpDd7-np%D0L94pfuiWH%R(CAcTv$Fju)qNg*TFDfmIs@&!LlB^j|`=p0&kAk|7~`5E@U51TM8KhZP`BWs7NnC4kU)+oXGD}y<HpMzRCZQn`$YU64jG1*Se^&EiVi;H_GhDQ2{NdUm~j791@zny+vapOz5Kgk=f{YUsxiE3&)H-f29yI{5CwZXuunAhrL>CYbgURl`#V&I1<u9H%cZ>;Sg-yj3X%kUbn=zyK_nf3p8_ro5@rJ0gPVE@d?6@s4Wt0@Qm_?S}yCU?VPSZwt&!fZc5k~*3*ue1z|zH{h<M!RDV)^;Z1355uI9c?Bwbg4CM^zsONb;iV{ah)4ZrN34lW1Rs_lk?>Qy!)xKn%#d>m&h@`UOpQDHphunD1^<rEkO#*L54NmcT64!G@J;MhfMKwCfxNs_ryQmn+f+Z`-JwY_UO@CcQ;*T1qk*R8vtGcey@vrOrrqV~jp@>~5d&*j{bJhf;!33w=5O(qYf?``ARG@8YM=Lk+NZ>0)z1%rvlG#D@H-H?=gWD<pYey$FvwssC^0gm_LMZ5|f%scZbelr@-bP8Y!=scKK<#t&rP*Tv_)U+LfD%~66FMGVzfH$K5<X0Ts_cazlBR873c;@0!DLMCq$qknfKH!6-oFt=Mk^-MWy?^1<lQimG<yS;vW&O3;NGe)JqSCT298Mko(cRh$U|$vMcN><aHr4fNW%;Qg9BW4>+oj!uP-j9l$SgdC9n_53yB|jq^nzGE3H5~LE__BhasWU3T@9?k_>%&T`B$7RS2IN3^ZX2iF>f8#d^(Jpi4$)sM5L5Tkd-X5w^jGCi~dCx%b03z3$iIkaW_e732MdWTp?ZV%oj|xoT$LBuscAB$|0VaZir5R$6HMe9I!Sg}ep?I#D+f5^V-&)6f&iGhJX{JQSO2W%0t8VC#Q^Ape3<N?boIc7cr)vA$-XoL6G|ka1C4B6k?~Jd}G9ngNR}@*2$OURX(w0n<SE?bQLc;0%GpYbZ%L`TxwXbrTmP8pHdY;6%seUA|;<Y6#m{m~jpc-usZW5n|`=HJsOon_eKKU@8l!rG}FP3@GXos$KnXSK&|9$kiU(K_d61+;!5nSBYG6J=sW;d3qgro9Ce;#vq>1ftJDubY$8~i48s-3UJ|h5;l-~gI(_eK^vvEsbyxnAQk)`K@4RsrtwFhi!b#NypG~EhGTjDJ|#(Qyr`aOS~CUr(FtB`;Hyhq5D=&<U_*SvB-Avt5mdD$p;!=pPA)=ANDAcW2c<X(Ai!6nX%SNKW9R3i2$FUf3JByPK%N>5Y5YzHS^llf4$_+tZex+8y%pgxcWErt2<?n&Th7*iMJNerfmFg=QoUjWXyD8Z4m2q%0W3sH+eF==UaNHeFY~sXYklZ`+Xr&5#B0BUU>{h2Q#wss1Qt7}ma!oHhqM-x|04o=d!R4Qd_Mgk@CJph;hyQm)rEb2!CH)tcs`~ZfZbWG8B5?diLbZ@+B9m$hJ%`475p?4o$h?1Vzj*~(dWBa2XV^^%-Y*JY*=bL=MYuWLAlGCYR^n~a|nN~_^y;iBqo0z7cXo$`DKCMOGkBN4$%^fJ7R`F{h$j=fyfMd6YzdQV6^@QMeulmGGSqX<!LLFfH69#o6KW&>wPP}#4U0loFuCMY)697Y*}o4#96^Qh(Yb<z?VXz*q2{3VYS1PAJBs?be#!xA3ad6u@Uk;DKO->Bg*bH2rjU=^WVdBl8Z=xH2O|#FC!`I3>;OT+Y&DfD0RNgx|roEK<U@%S(tJ<uM6a;IEM*r-%*oNVtXS*bd2Ch5rY`F{EDUZBZ7xUpXK0z1>_Wss=TsKAxA|#Qcm8>WKr!KM&P*+6u|eDL{36SA3E6Ok47FOTT@#;=r+}9C(;4JuX_Z>ww2HXJ;&okuirYo*5R+EF#{Mt+fYdjbF7Amhp(8+c3Aj)nRE+R^RLMSOJJ1(8Vb3b92!TgNb-F9zv!4NIX1X+G~k*75nLRw!`^`>OxBUR6A7#tJeC~^_0uo77`qnw&)`j=rFXP4!sURX$7u*Q-1DMU!a$iCbfCSmB?VJjS!VHS!Y!7{1sjuyk&VH~aOb)DSm$64ZrLMuI74I}oz|a-E)A(eBw*Utv`_P67d<>Hra2UhF6cTzTN6QW4S2IIJ9{tubc_?z&$J{j-CX`0r^&w(aEh+&t^`Y~J_F9H6!nPfGH98lTwdAU*F4H}s{MekHo?XK1R!fK=i;u$kyoA~wBQH02_dYU3Dua}mz&b#LDT%08!Xk8_pjg}yY#OVIaHiDfHcsL$Y_~~x)rF|+TN*ddSbV@0Auqu{M;yOx*}_}q6}_OM=u|5=B7to#pq+ZynWZlMq<OQPI*AIjMTqMa$rrdxzbrba`sKOW@Hm9ah(nZTk}vJs?aLw*|NK*txEsPaMd%JPUBjDitOO>^XX@D32X}s&lS+}fIF#``?7bdTkXTOk>bv6=^8vr#*if@T%B$D<mu6-!VJFRotc(&Lmwxn^bh8rQlB4$P_<-7CF!Hh{;U!n_4A_HkKcn6AfWaNfHXR2?0IB=Yy(>Dd?WX6!~^0Vf0^{H=2f)oYDt7=%m|cAtd3ka012mw{!o$^G@hT3-2sf}%}=6hYXD@n7{R!Z2CLnc5iAyFiZRn!{R;z*)duY;J(V^OyZ(JTyUoL`l(h#+k(j*O9JFsp8&1#ZWddt^Q?b}`)?|-@#C7R4P}NzQ`;x-6q~&1#yxZbcdMZ)0q%ff{dHF;zAj{VSMFhXYI)ex%z$y{9U0AANpxM<*3B3Fv>ywEq{IywRKc+qew7Yji3MNJ=M->G%{Hq^7Vpj@nDYTuE3*vyQF%vNg(kgD$?+N%0PdQZ6g_;5LK09Grko+;<3r{S@TJ@CQ#Vc(K9tbjB`i&HWFPn#-zm9=#{sL4U&6t5Wz5j8+66kV8*hz9>A2sUJ@CY9ml6r`h0@}NaGI+-baqpHW?;hlVFE`Q_v+-I>%T3YAgPP?cJ%XA^i<P)A6u@;G;iE+8o$0Je#-~>y4?y2Fr?7`JC^kM3Lf%vji8Pq{galv(G~&b@eE1)=CT7NUB9_wOl}=k3e*sq=9ssnDV9~**8D69#-6RJEmRa7`I~oJ)=)i6&V21X60|=pn3X+T32bQ(~8<?73V*_UbeJ6=qHTxw*&x83X5uRdM@pK|WovzjdtJ#_SGdXKf8|MV<o1y7v22t$*7%Uh*w*`ah?{Vr-=rXc!M|>#wC{LPoF;wpge6>apcsVMtA&Kcvh9}6D#p)}0ecO6Ge;b+=@HR#`^;9{~j*AnS$3*-4^wMqF{m0D_nT-Af4%HYB@swjMGzG#b<to_B!-v<zXbOy&_kHr!^uPB;MBxl=U4H!>!R$o{rAYdQxNup}HP>(Qpe24S^B`_8dxG{&CU0=4z(K7&+%Jin`gK8fez8~H$@PT-MifG5F4}1s`rViMAkDVjeJkD0qtZZIk#LwmntBK0tU(UYudMyQX_#QlFNM9H@yCR6J-r<atOCtRqr3_qd_^qwQ}05T>*)El1vak3(FmKEeU4@fh)Bq+3q7N%6^zssEM}iVTQTwxNjL781>3LI+D+)@YbcjjRx7^1g&~36bzGEGaBG|&z)N;tfK2BDx4{I4KH=#0p{`b5?#*=a&(^#7OB_a&-&Gl{!>YOOd6Ow=u7wpTam8_*1o098e4b+^kR!lMdu@X~+myHsXcO$UZ<&rj0AOa9M+XM_j)Ovj48lnBFwHm=;>!VwnGH@JD)WwPEqg#^B?D^fx%bfJFhost!`K83NT8|8imQGzoGtfah}j02hptj5;+*I*nqWFl<g&g=A}Bp;`=mq2${`v%gu@|ZG&(5l{hqp?MejL|DDg5ORt=KFOwFyS0%o=*R?oF}(-opQF+r_ldwWHvqCW$rwB*Ftf}zzm8#cC`eR7^M(;;KOb}dEIYY+e?{L#Ylzss;>rjyJ>8qH9me%Cx<4-i(EeMeZtH-egOlci^Sv{Gj#dXkEtb0N`!-0kwnvcP7nTz$A+p|S9C2+}Lv=~w1#t==~KpFKcnDhT;=SnwYV#33JG*=>Me8?3()CWd9V7o5d<)HF(v`mqnN#<fJTfXXwJ_lyqiL_h$L?N=VsQK!r1#ucCOM~lT0*#W!Dx?_6Fum@Uem{B0W4+^=Vz2(#4a2veU{|#>)Z<jKqY$*%(Qtd4vZdoA`dU5ra*rJg!FngdwP#ye_Jq9h$5qc812}k`4Nv{c_?Re~prWga_u=)F@(PEO6*$BF7_p@JB`V7|I4{HPy>kK*r(JU%5*3<UXIyk;)D1n9miDhr8Ro=NdneVgql5rp#{rop#ZJwwvQP9_C(pZ>)>}>#bAB?T(M5fJiX1GXkzKLHvUG#l1Z!R@}hd<0;VedqzDLAigXRFQ_jP`x5@MZ9c0U(K}Y8`5VWs<xveS+ZR<<e53fGxB^WOQK8kcYd_<|?Lk2hjON^e-oeeMd-jsnnT=89l#dI2~)itmDNRNW?S8^0SmpzVjQ{U^K1Jr;<qxS+`%9u+C$0V196a)AmwrP~cr-_(IWeVlAF6!2MI^xsb%1uDT&fz&6+6uOxvr>+%ygA^ntV?~0N9ltrMD`0*lJmsK@+H}Z-m7pokghNzW9(kRWNqSoRvn4hK;+Ns5v4tZv*aBB8@hSZQIKjOBq;TQXJ6Tzn|N3BQ|ZxZU^k5kw6eS>ur)|(;f^`q^j13B=y#%JM)W7xVwec>;({S%?l|H~R)h4I*wimpTr+Hzpl8hGZp#!G8Ah}f%q$Q<FYB<k0t3|o|oZ5k~#tvS3+;QaW|v~2QmsR>3$T&CixH|mivg|OgH^6EStAjX^f_*}jYt5xYcaUAH|!c6a7<lL(vY|7}I(Ad$Zk+7FuTFjxnOQl!04(8$Do@U>f`v}9?AywBCR$3kyVdPKa%I~t7p`oKd9@Fi0BG<vL_0{iXw2|P~x-geqElNRq9U`nef9~rt4rV}TOKPDDnchjF>7{}{5EHWwJ#jc%@G(6Rm_(Eop*JMPyR->4+{yE^4cE5{fUg~l`8J8=Xqu>tKU~hWrE@U$r)O83_fzQ)ZhDsv!aC;U6FBD{UBUn*gK!A6R$^}Wb9M}4JbZE{cA<vftM!~VK#2cQ<w%1H!G|@yEPt^p9+BwA4(Y}NOG6j<v2<JhFRMVydVP@q*UwQpHY@AgCFWbUS!WE_rJ$i&RO;N+EKgGwoav}2$aF+d45>S4Nd*~E_8zHus6M_qw4uY|(hfMI;{tqo^rl|zSEll1Y;gfVqnZI6d4k?d#N&Tp@$zf@bPCzQQA#F$3ZTlk<qUa;9#Cq_MAe^8iP<R=arWHjdSCwvb*hZNM1o)pn6n(=ej=&MZQ~e^_QCW-ia^@`WwJ{Bv^8Rq=CGo`UiV>-W>-##CpB5dhHSsR;BGKwriz%lTIy8Xf^(Ee)or=|^Bj8Gq>jZnJ)@+5Ihj}Jh78$%m_E>8yDr1fG+>_vsQ|OjV(g;q%Q7GF$aTt8M8AJS8aK8^bvZRm*`QnL?`D+AY$rvd79)?bVI{8$x517mQUoY1__F!HMo?zYrjg+~*1yVf9Sea;^wg_m{24A!BDqN%hOV8g7I7et-)<)uQ(G215~H$at!`D@QJ)InirO@NP`TcxC2+geQ}{@Sl4yyVb7Uqir>A*67~}RS9_yzf>TvccB=!XsZ4M(!^<%zJ@F9mcM-UhlJE%Ur23N|Y*4M%`7e^e$$k@|t?*<WYrcJlJ$zpftZ(bn-#;voScC4nY2J!e9Tp&7NZ;I|@xr-Zn`m+NaFmcn8`dSc5!}tfqe^zexi0h6qmo*X4I4@!(d$7HfeF>@%R@pyA1q~NBx_m}4wolc!iQLAl(N=kqC7(I2PM%{bTVQokN{1S%x-sJ<8=*wt@OU`A@_12Q9uF;q&EpE=Xy`;8EG=15WstE|mqy8x74M{a^-prSF-se{Gah3UUt$(7Cim{352-u+3{AzXd2M3ZN!lX$QfnH?$xZ8NC$rNjUf95Hj>n@MzBu`3bHw8{r-e;E@Z>kL)}%oLmD-aG^jPJVA43!cdGT}Cg0K^GbUMUg^vAnPKMP*Wy_5mkBzw&8p2T1)X1LLFTt}NW>(lo)Cw~nzUq6~7$1sufVwn~jmg=YIWP-eSO7quK`yoK$0MeG5y;|8S%-M@HYgEl%HXj$`n{LeB_E^(fuyqQSTeU<i?}-!Fj^QISM(U&K3Vcfc%@+`88MDj>xi3x_9GCxBkdQvEosb;fu9@#IB<Kg5@wy<EQ}YPHOD%Rmc&q()``;(pk*=!7@?qPB6K2&;T07TWuo>9Z1Cw+sR&an;w@t&ljRO)^U7W8-U+6l68#682qQMm(D}q5_hEZ)Y<X`OvT7DUtHWhQ5mKVS8xg&sHbqOr&|C^y<P^$oVEEuUGV=mm#g4ck-TWPjz1t8j}vr(O9Jjp~TE&#^&#;(0JwYxUw?7sb0E|`?`Bz@6RA_M4jw}RF<gI&lg8o{&e<Tq!)g28+HCbo7fTru=5wKBMEIWblWPCdX(MjZI}#x;!st^cWu`L1U%sTdhY2dy|`>`dno=>R}O&3Ql~{%?x<Hz6@qJ?<Ie-GC+c0+mTR&jO|}y6uUXrC2Q`Svc<FgkZr0`lYCn{?ZO(J+B48o;`yXZ02il&O4Vb!QCsbsbG@D2;A4zg^DdC${>mq$mA8{RR{vTEri(CCYJ&k=u*lqE6kOUB|lR%FSm0UMTc3C58kKOL7LBT3)Y4{?o{qBKY71!eYPs4;g%d?XetD=QnuP8SuOO*nP)7(0SjQXHL|<vQ&b31{(<dQDZ+lh626j|X8PHT0bTv<Y`nL$nMmj5PyKs93s&}iWQ<Pls*RXl?^*G-cZn4?GJb#`qK6X~@L=Vt<sZi6^36MY6$VRrZ~3ERpa)Q%Kw8Ay1`SK1NmO95_ws|uMz3p)F)vYuDSk7fTSbh^KOp3KBGQl>QEcSpZNQoqvDYiFgEK#Y2o_>ufOSjrnxdUp)C$~{WpJXoN8ybybRt@>H|d#3lLMFAR6?6|YZU>vti%DGk-9QPl1~Uq2<3Si;T-5dEca5ye2cjk7y<m!&&ttca#t1)=UW-lCF7P;byI#qd02pS@PibFawhu4;0b#)So-{?$I!4fCA^eI$6{b0IJunSq&6U%q#I0HP=k|E7VDctYg@*(_m`_eYS?PsTf$cdwWW>+-yE-mQl*gj6I*}dYr(K7{vB&#Me{dD-@x;DNlL^Ji$C6Ojmxf{WOorYXjRbl!^5*udINp!y$}L#BakDlo&6FZo3*KfXMIA6Rm0O3hHk3bqp1)Q{E~CI+PWE<P0)bc`<RZ{0||d7;bn^zGY)$EZHa;a#ezU~?^fz^KYW)?y!6v@o7hP39jUlV4z!d29Qa9RhQ%H~@8SJ>O|wSH{1~L9U3#e`nu!gm66)(Jv3MzaDyqWqRrb9o@p~8gy=ikfGX7dckqMN{ViveZ#t9nSIZ~^xJAFQgW^mODkN2m0N0wO%Poa9HIQ~Ht`)UY9HmPz7D}tV$n5fCLmWy1-H>2g_K&Rc*syQ9^x_%M-1}a<0cI>7a-_HPNF*U`iNQ-Q>V{kA;3Jld;4NzW@^h$F%&gSG}Fp`JwQ_qF)TVTbqihE7#6(!^2Bp|_2MUwzLScY!It3l_UpU`u5bY7jV!kzn3p>Mg2Lb*4r)xGugY)@-<@FI@DGZ|h(bXMJtN=<@rW1|gyg{q9<)+@F<+)CN8B1*NpE9hp#CK8S3**73T%J#+l%B@`BxsJ4flTf{$>7G=XX6Cor8qJ;n0B<3n^al3u!8mBkjBPk5{S;+1M%>X;-hp{K_d#fpKV?*>2d;b=s*yp*4typW^z(*9$CO?}`Vi;a2!bpnAt?mV*O3PqcuW;R21*XXFUsV37=c5kNUG|_tYsfs7NHs0UEx*yJhWj1){AQ>&se$0iKD2T4NtmRfjA!f^@aDG8;SIy*9y7!s@d>QM9CeA2}MWl=bONFgsU6CfLtw=9w<A~A~L$czyT~GdfF$V2r?@UK8#%Rn_=$nCtwcuw<7MLt*JyokosPYgasw{3Km!_7)<eZTSU24?U15%#}2Vy#MYov4et<*1Bv7x3ctey$`^6mnkOfZ5MA12sO5qMCCDc5;=PNsrT3M3(e-W6=E%3!1DU@NQk1iFm!EazM!*ALsE9vKmMSU_Lws5FXTYQ|hFCI+?!epe3NgG8TNUjpU{|oSf?FUWxYG}718iKwk01`*y3jakoEcQiO#|TA?)<AR#D8Op<pbg538+Q9Z!neu_&giDhSa6vFgLdGzhl<ZP$o%;4BlAOv?_DqbcT?t=^p^>r>0JOeQ*CgKN>^17pbgZ3x}9Ixs~n**hI1EQ6<+(W~$|~DqD+bsuc7p%|-FWgQ~zI0$|P$W{NoYL}D?6>3bPQ?feQyJ%d{><~SCQPB~J6XgiQcz2Fgxc_F3r@+JHG->xRmVzsT-QWV=0&87=|S-HlBy?940qU{QJL7v-J5X*-Ei>Bp73^DK2pfz|;(O6`3>68{{bYnO*C`ZNS(E^T%3cVp;zfvG$4ca7FExb)3X~Y0b{U6i#7!u1v?HQxYMjEmaaZew!q7v}-D;Ssx!%r$_W`2x3&;`Kwi*J=3$%qpf^W(Ag%!Xh=K&%5&R6bcBC-JUBZhah?&ElIBH<wjLZ!fj{vI9LQ4K;s`erw0phB<JFVlyjPqw9;tKS~GCw=ELC<u~ysZD~mA5pD5@rrpZFH_v)(?&(J%ff$yTa<nK0YcN&z7O-&8jEm%=VdREn63x&PQo3F;`#21|$PS~`>#7P{0%}syOrafs`W`hLvq7g9qbaiOPE-rDWm+VrfRq~u&VcN^A|b96V6M^_S^3{MC$=V7C2TR=azH3ZnVo)-P02!usVxUtnQIIRYWBN#NXIxNP!KI|1lVj7R-VJB7SVZDCia@44}yM_bMjTTv>kCR)}A{7hy&eeSb9KdEE7N7MbVeVz1|UZm>ecxau6!&IT(`>evEQ)xYK6>cyKbMTdUo!zpD{AgKIqbcBpv3>%0@PC0M-8e++#96KBLDR9DNwwtw@g?p{*-w<NEA8+Rszf7kznZWr_OvTN3Jsyz9?@K;*CP)B|0xnMZQ+1&hSHMzQuz88v~5qlwASdHat|A*s8{%}IaVL*(dJR-Oj0<X{)L@@p-%(JrF$1+Kl?KgDJyo&F(Gb`}nA^wR6I4eZ0Wc?7|*a)fU5D4u9s{=!btY_{B;)FId61BUb^87Mn979AAbWTV<D-^L9U91+tf(s^`vBvz3aF0(fhkhfagNzyIf@dHtDwNkto;as4`YDOni__92N40@jw%n#Nl5R-z94130>5-KyA#EfegWD!4Q)}0zV=o&T@q2BGDTQaH5|nV9A`bGQN%I}hzT}le-$T@X<s7ABKpihlD;2spKUXrB=fA4Y+|Gq6Je~pbE2TX9tED`SL({w#kUUOIo_Lroc5ISqE_2-3ZpC@QYc2lyq@8u$zg8a!*HnT#JFo?*?bs;l6jy!^fv)QirCeg{%i$yAl)6_%kU~Y~PEpR585gKSm$kSwz_0MSWJPdgOnR1wkepFsqps&6F20eL;Y%;c6h#bTTEqN`kCIN~_xWuVzJ7U<irJV>cD$)wKD_KBq*@HX>$IuyyJUufp9&>Lr!sATXDl_8JliF|@lZsPwH|gU(<=iHY&>NHf<8>!18FQ`U@5*8cM09r#TZ^rv3To?MSX+^{=kG+7+sg(2v}&qZC^`APiAg+i`8Vx^C5Uh_AZOJqTP18qs+R}^5OFc%7U#rp7^`l1xwzsgrqyj{%&6HDXh~wxzcrl0j`oUMMPc$_A+x~F(WeTOTn1dq&<5m1}bNJ@E;>+wviITp1`azL{gWY_&B<V-6G}cS%k=5xyR|I-Qo_U40}wBI)dFz^={qVkSa4^i$ofdfV=k55sPOSK&WOA)6a+^zP;0$-09B6T^_1J`K_&8-4quwRHN6NACpUzU%<d@X=j)5h)g(<Gg_!SE(@9m{x;cL6j_F6Y{iSPxgnYF{L6<NbX<K1M575rkmrVmPqfKRA?j}sJk@H|%_=DUVS`(kRXNhaO72A4A%wO{+SrIK@^aPvpXQj=4idF<^!qiIO-FtC{0i-jKJu&5XA6%>KxP|{m#Os3e*^amWauD%Fsd6vXr;DCGT2^;iN<gf>gTBBB!GFhN4}*P#uZ#3CL-vPryv%!p1*Sp0!5PnQf-Z7phK*Q+0#Vsq5zPJVJ?e%BXCwDN~-*a=j31+grMuoP*sW~I~<y6xFaU<>U$LG8%iCij?gR+KF32bwf32<4DOM5t{$A*IAzj~CZJL%S!ZCZS%QtBmHUg2t2PFxcxAU*a~PU}l2Z=_8PlBDLg)IXdkjaG%nyuE$_O*SGZ*}eb^*P_@887_aN?(aghp1~IWReXsFF=9*mT9DVL}SP2#0hr1d#bZ9#?b8!mH|iN8`JnN)HT7cd7VGoR^^-N#({fGRh~odc%s&u7#Kji1B66@TK87#RJKXiKqf0fh)q^T%}4ovjZdt+JO;y>Vc4D%q=pBYwS=nuLH!1K~Lic8F_r&OiO+Keuz33oL@VZjDJp75QL>>H<4`%U<2Vye_%PrCZYWaU53wh)&K$hih^CWlzcw12eK7U<7s6`$9xVF^>dwEr7Bot!Mk};)N9@=uirv($2icN?Z|-<c?(m8`LP?0|E-AQeX&7&LA(A!II#W{q1jS}>u=$nfZ`t9OW$9DIfYSae!$U%Vm3(1bBXfl7J--*UCX=O=^oZ5IzC@*=twMv${!$H7{dOGf)%e1NP!PUpZ?JHVkxQyl1%vIQ+2!Iq$||n&G}ZCIs)65k@h{*;V9NBZeF|-#v7<BNmvphW>>+X{Sd$)SUKtHimNd*c+jAssf$<~=Z{rqdvfbe(ea?vpy!DBp>bwBUyI-i^uG>v$^iv^y?>-gjSFcBX@j5H<DRl#yz$sfOwY#5l|3!IYScoBl30(tk5qopP;_c}4QP&!vWYc)hJu<7g-BE+^NF(x-?YInAyPFC(6zteS(6rfizVwEMDTEl`U^^&+M(898yx5eu$^%HdqxpyRrV&|uKLGW)1oW<6r+XBw#__an;tQ$ID9GwwF5*kd^kxqU@h%?bx^T0zC(_tLCA}oOVcLjB4E;<ERT=2%%JMg4|G^)OhSOV&`k(g_nl(o$`H8QL3c;Nac8>t;HgkwH6vy2En_qmi{fX!XGmwlRF#EHC>>HO(0fCx#}|Vm<SOYsL;00>s2$iiA@N6%qKNYrzxF;AK_7!g?~kw)o5gxuHI?f-4OR%gG*1JWI^VeZRq^Cv^JbnQibIHID{W8C-9Fi1Lh;Srx*e}PJSnZno?fOTrgh2J9=<G@3#k^{&%PMvGJGuf8cG0?>+~X(NO@odQ+ya=8p+PQz_BP8&GgZOpZg1a9k%m6i8*K;d(kUg%o8)_o{9BH>q3?EpO<1vS6|nqn8}0iJ6VG<<OGb>2+;p!tq_~HLXK!id)*K-Uo}y*FrW&OSrAs6|GF7S&YQiLs!io4NrFXE^*Yu;))l+vQ!on#DT92hhuW{MfiCU)=sI^2rWlurpC*bbG3WFy&fpBZooLo5#rv@)f<r2#oR&#00b98piZ}10H?o839xyd@81c}XqSkK)R{_UiU4UwZ-UAkTNWCi4h|n351%`>dlszoXzU_Pm^PJh@3B}(%uE);}3AITU+#UBlcoTe>g(BnGC^8~LjJ8CYu*aN_R4_rA8Letgmozt!k$p9|X5Kmd?N}hy>u}vMFpTNlPN{5w#)i&6=}SwJg>-Jiw4^eQM1#<2NN%Gb4S@L>E@e@xw_Du`yjlFWm;sp0eLt{fG=ePNwLV0IREr08L}h<0_CgAUsUh6j0q6D=Gt2piI?l123A4&i**@=!u*B_VdM&+Hc+7$zbx;hm0;?H-Zka<Mjco&+yB$5I^-#t5e=l%`vy^M;{i9Vdu%VDA00a*J^ZpGsOEx*8MhRT!w{UiUnCW5+&+p>t_<W^DdR$ZOjFak`1%dcjuei)%7@jT*Md1l%(tWAKRMll3dTg}T&lk#l0(@^|%m;&X;4LI%V>)@RTuDw5?tvGNx7x?(2QTI~#!4!t3;_w(?h?UsC8vl=%{0CBUp$K*$I!w7s&Gzplf?=4SgBR<s?<WeyL{%LY2{iBlgRwC6%-fa&%Y8+LW?}pvkw_nPxe7m+eaMr9tcVLfQ4o-GZUs(g^R0_vqr*m83Dw+Uh%;=cm9pR^h)Pp=VXoX{2zcAfvfvy!poWYz(iD`=DI=wyfS@B3S9snhf2I#N5i+qM_hGtcjg3B`5VITrHvzF-=@I8mzTB%u}IMX7gJG>04*M2JT6O_ZmM`DSLVDZ5h+BMBZ47|b&v95wT$#A?WQ{f>Bz|TXVel(`q?ZKWoK6KWnxoD#ckr@XruV$Hw`5^apKp(wcVDL>k&E0qntzU&T?Z+I@`!(&ANT@q|jkZsz&hQO2xYAL55&ZvI~vIgwPNUgke0a@!Mf6*WrvsJ$&V$F)H3&s;_<8z45?&$oL1P#B>u)X6R%)YZncRgWL1>xXe7eMTJsn5amh*x_diFtHo}Ou>++`oR&kEfqAb&&B1w3WajP>;zB|+RKtwF`gw3Gh>in2SUQgbp&xsk4Wz)3ESWweje*2IJg1Z30xx-z_}Ixm_@=_2!E;Im$};ewDrsYjnMOE-lhF=wE>;a!rUb+};=gCIBpPQhu;GS2-tnXur}!R@CVuQ`OwShZvNyI+Jp>MG-u2K1&P@_)RtWg=@n;ZsUdrH;du9^NElxKomKCbyxok%cYvAEuSz3_kWODXc<73vQz@tpZ2kAg`1eJg_o^P1%1;JuQ*O#3`jdmQ!N{p|U<-Y5#VH}0wROJdR+cRNu>?%@^o2e}mc*|<*DiqO%l^t`rSOK|V`|-2iGO6_mc$6gzo;8vUfPqFTh!4hjVD{3uMpXN1v1^kLzT|(j@bG-bb`tp>R<=VElRMx9hOhos&ucT6xgJv0TvieSJ@uC}Fl2$x4w!YH)nJ9>0*GG|zdI)&^Z-rZ!j}-75+(rPeaFcQH<fAFV$BPod2OgZ>Teo1)?lk)PREsg7}&V}oQ!I;Vb2At>`)GwL#A1VE<Q#>m`VqQ>NeG_X=`S|KsI$S2dQJZJTaP0_?F@LslrxM;3?gq&s?9I$O1tIxf2=bTZGsqFGRmFjBq5_BP`MqiLe2x53sUlph6A)@!%nVn0*sIXsos`49b<kAPj@jTZ26UQ4@KyY>AGo<ZCRW{ymfH_S&?-q+D24chKpcQQ_JMCz_P}EUQmH&DcI1I!mt{W)Z8;b6V=MiqRbyEVxc>Csk~-D+b*_>xzkdj?Z$%06KAC0mZCuOGktQ=&b8BivUe4fCnIP&u66r0S{N%VAbH<gG>}<m5+C4!v&pWVFy$jVWZDrF<Vun!Lu3me~-@310q1W)PH-~K+Jh&=)fe1xuNTfKFRw(`RE;*<Rx<ZA<*JRe)+g1=pgQrqoxy6o%V?x?u5gdxANJy-t9YzrL7HES0ac!KQjbmY1n~S%^-SF8$@ou(2mbBhhHR6)}s&S8T4fH_`(;<Dz)wr5tn~9l0;8~cSOR7I9E!TYerm6i9(Gic7f9q^+(e(|82bY%<fZBV(S1q8qkA&&tn{dO3<Rc5iNNf=6sVkwr(ZdI9cY<*_a(MW+Fbfxjp<NIC7;A>i!5YfepCtMBO);Fy5bwih#?ccelqepE89?MFpHTJ~$15M}M&E(xhqnCe1ibplW+Kq8__6+@Kf2eO)OWH9g{c4f!j6?6KS&zKNeX<VD2KLppfRfkCKNaitUiFZibC;3G>4WCg)izS+587nQW^=EDrc-Si)<AdC>#2QbHpwUj8rWrhQK`Vd^wKM@J0j8w6kF6_5hnj8itw41k!xq5}adlmouG0GmeLqEHrIj9vuO7(LCu46U99A#d1%-->v4#cL2uL91?8~`Z8tOo!ggr*Ka4i9YA=H3SV7KkT|THvEYA=V`TF)eL~#f?9@$y8;(shLg{tDxydA*7P_r%kYwPax-p-A1}ygAzj;Z3@tQ^#qM(sVuwpBT=VMwJaw0T#$7)l>}vjs3T@-RUOcv3(XK(fx8SY9Yn0vA!cXV#WO~5FhW5-52r8p9fwIyLtRZWn-0U0ch@S^Gw6xekRVF5I0jj*g<S>mgxzLXB8e#S@vnlN{F^Vktxu|L@XBMJAA`ULN9em?y*i=8&c5b_GAi2wtCb-^%oNFrAm)R`cI>VFy3M`T4lgGRRK%$rx?*aYbR^^}ox58%ck1GzJ$3FJZx~juhN|2vpr~~d@w58()I>2h5&!XlmIqCWak)@@nyhwBvkYy!e-<KQz=r=^hyHVc7!wi3WX8A1`h5wUj3c!P5{M-5MzOpm<b0@zi!dkU6t;zy3o>C~Rv?N7h#645hznvG{J!s2(c0NUP!(2aW`Y|fM4i<Xsb-7)BwKQOaSP3$QNjxeu&N+%Nf~_pn%r*?heXnrQ&?dGLavZBRM%NO?z8HH#g75#A}TeR)D$%SG<Q6v<VF|Dp^V$N5yK;>wkEQiOEMbVBUI>FG$AH*YBNhgM9u<MzVi_6TGtqGgP=#@TIkE<m1yJ}uqdO4rc}tmz{m_xu+?ch62~|dmE!=ZZ=fS-?uOA1#tS#f3jH)1P}YF$Liv`7fge~#L?v^Xj*+N5tdiok{F(32F*unvoOpFW46K1*xTQjj(sMrWExPauupZ=x$qFEh1{hz_WHL)z$^jq>r!V^n?XH@nQ?3MKyb?hz5aqkgSMQd}os;n-i-WsNS))p~a@e*$AdV&_DX43IP%VMys#y4_E8WBAD4=i#zu~~pFM_QFtbKs{rZGW$;`-~*-_Vq<Svm=fqb%s=eDVtxzB;%f$4e4j(c5HzP?gnF2NY#e+7T7g#2m2S(+j8+hmNXq*Egk7HN-VCRRCPe%4WK#?8;eZfLc7@E83XX&^PD!ciTxv_UY>0Ls-2)b_nAN{#O0E*u5w>F^ZEkL>vNmBG~1e;dK~^oUi^nb4IStL`3R=GM)bprQ#N4d$2KMkPVY6TrJ$xroiW3*w0a5gz5w!A3HAvu`9bnVC@=|K6%y(-GW)5T5!YcK%r%mQ)=4(@N0U|KO6STw~V3dxU;Ew$;^Q~);b}C#SHlJ6aO-N<8<%w{d&Dz&hIDPq5`M0S8b&zQw9iRjaqZdPSp$`ZTXGho_o-;_Izoeu{oq;o;NKRfGJ$GEF}-PV(Wq#`M?N+V;V>kumaQe#cnsTFYUE8n3W7G|8#Q$2nfQ`Wy`6ej6BhT1moAhATWS>z2)+^+;CFVN$oB6#j4ylt|a}Ngf<=F<HY=7mkBJmLe@0fLQ)OJw5;T6$-GdeAE`g8#-BO%&uDcd!Ne<R^S`3V+Md)sd|1Kn#M#C&og7bjPcxo&KXC?Gu!GGm@@&0uHJnxAfB?O~DPRwOub8|SLBPgOW63kosXLd`jvQF<pHs#uJJ?OtKa~(qWXxu)knaG)>K>p*GBLYNAI}gkBP*1(3G1gGJ)&4oF_S)Nrr9_V^u#8`op)l70B=F2<MQ-$baFqI)iDS0f3fMdi41};_n$Rt6n+)|HGTg?PaHAdY>_P8xgF-O((YW<sPePCHdW)`lmnxDGz`v$&uoM9um*Z3hnfx{Gpf4AKf`j*zq`M<oJcqtdmI|!u3(Y)b-L42j;=?RRJC>Hky9$p<o3wAHoAp^gO--<HVGtg#5XsQV25kA>Kx9Kv*VLqYMw>@3=A&8!+5(yIgsmg4c@}jlXztxMog{k6s7HWAMTcXM~T9KsL4107nZ-Vjmw-y59l`o^8Bs$NHHttfz%Rfe<vsdG3Za7a9u@UK~@cI`tWcz2NEQzAkT0>(h&~2v5K~LEwd=$!U;W4oDH>@>pt=WmRTmmjhKy5V*JniZ^SG%(bbP9n(^{yR4tqvuLMR2PnQ&4|I18!pP$*WfU%%6px%xsz4#pfGXhJcczS@%G-+;FPztozK0k^FQ?M1_Z*?cjBgXg?A)+vWGw2X>*8#hoKpoxz-~q$|AP|aLdLP3+5%rn8NF1we+Sv5ucIV3)Q3)k_edp!etl@ZQkH0qa4~`@Ut=R2LubVHi&0G(BozuMj``G?`dPT{x6nD3Zo^8GyR(N5BF40?=29pytLy7WC6KD0+|MyA%WQulO>JutrAE8f}k^+-^RuWJUKb^fN$%!a-Qi!3}#^m-BaFm_TYxRMCg9tCQhxIfarC%|ZfE(e2XbcF^*5l|MK!8C~GJ@g**NZKtxx=-~PCcm0_+fnE0Z54fCn(h(_@javPQ!x{YP^uc4?17Zssh-^3Xl{W7B5P}(dp+Qv7}I?xU)k`cDtLrTWRHj2PIY>Zspl44|Y9{6f$SZ+iag|r{3r9R^N+D`PeJ{@O`&4#pT)GJt-6=DIzP^%H^Sy55s%)dABf+z62Y(QoA=0rgP_Fijw(qq_5bTG|%^C%9EYX4}W-T{mkbWJN+isKn*WJvtJ~|PU)?`%A>|nT54Q79$7MVuy=|3oLz1rhZHZVeC6e|tv=khZd0(jNpP#21VJhCJ?^V_Mke0YkK7=kZFTR@!3}PhfcDnH*=Y2Yc;>po(7}gn-;y#@a9{%oApF-?D%onaGNuHYDg0J0#Y_=>rfiE$8ExRe2?3r0#mHuJ7nSMpfTWmdmY1X=8xCiyxJjOM+Zu;w?ZDV}VF^p1kVI$3VN#Zs#RDw$Zn4+_83jmiOShhrs{jg*TcykGvb&sHOtBo%>V>vaL>IdQv_YPY7XUI%G;xd?Xazrt6eOO1w>cyRlu-K{M1y4$Uh-i;0n<`a?UG7`+%B+3>0Ih*CEk)Jx2aXq&S|GBrBYLoR@z3*6$4x=!8Q`5U6Ps0)j7cOvu-Zs>ErQCPXwMH#jK?I%uOP5_jx8mf)e?v6$Bs!v|tzk*|_0e=LC{*<ARMCtuLg^p5s6=3+3uNu_uWpY79f+u7=Y{C*@FkS@%{vyA|`y2#OH|Hd(gAEBdG${E6ug1Vx{nVcF7azk*IOHUYs-ch{?T*=Y*M!wHhF4mLqqXM#YX?CESP{_I`r*Q51Xe0B9o>8;qK|5sz`)r@I%jc<4Ft=QI;tucTE0TY~$5zdJd25e@Sk^umM;H2CAq_&rfl`yG!GS|cYcG{!WJ6QlDHpmXX`iIB$@G`gJ{IzNdb||j9le5&^Z!7Jxp(!9axn}(C8Oxai!S6bMr>(929+_6F0|$RY=1#xfjM*(qtU&h<M0nsB?10VPnW&ALABtjeUr^Fxg915Iox9G%f9ZFAz3h3NS3U35byi=SE3Vbko?A<+y_#ZbbN98n#-Cqn?7DW3ul-E_YsDIO_^Ykm|E1pb?mxC!`>T3gho@J^`gWAg5Sz6W7Gi=2A8;MWTJ7E-IFfb>W4}Y299v1dw7$h;5*yP(LMya~u;(y8F(piA<(MG2L6Jx#!amxqXedr{xuU&*k$_<UV0**l<!Z^6xVI>lSeY^P)jh$HjD_mC(Mzs){>2!(@1EF^#QB+3p{5E&M3LP^^{;KU;8{^2ktifeQI)WUL*(Q4dmU>Ol+Yuu*4J83cE5vSp;#|0(Tv_)4c1&b?mUowoep{dcjAj2z0PJkd%Ifo4e_RTrS_ODJgLpt`hP!Ld@rI!|0TJ_6k|KL_vA?@L9X@cZc0H5dZbIw@ngSPj?fa4nJQIAwL9X;VtpfBNEb_H0$sIX;;=9v#Iu|i&1jrCoNM1|Ji8hBOaJ_+x1w0Yke9wV({bLT8P9Gir>plpD(7-Cdegb~_<y^(j<JTLnHGOs$5zAXIF^&?wOsaB249WMbe_GV7TtZVdkj+w&`KbeyB%PjA!oXPG?_sXv;n7w`^GYOp6Au*dVf;R#;d&-&(`sNc2j$=XV*=7D~vjylNiQfHeeeAR$v}k&hL5C-p*ym;#s3N7T1d5`BRHO|2J;ET;Jj@QsVNbB(-KqN&PM7zZm{Zf2(z~mhE;n<1K%^wq9!Q>|}jTTRgvYmS=ZkQR~rKt$)@oqSmxtY%_;9yKNfht~qjSx#w8T5yzUN?P;bqd);+yrM@Rit9I8D|Gb)JTrGYEFvsQVc4xM%FPtLvPO7oyG71zPufKcs^fA`mD`L^Swpe6m(|5CHy+UO1m6Z5Q@FKNJozwOfqV4T2T*W*7B861E)v@y(+c#5=YL|=Lq{~^;gE?I~CQq(Y!^lmo?KqjROK0p>NEVo@&<<@h5`8R||Lc`R!!S9bXb&lcDLZs*5k*cNjj~he^EkSBm`eGK7O8C$^Op{s8Z*9KbY9Y>ylfY*AgA=w>7Z2fdSHiLTV%a7^Pqo2>m_ft*({lvsbcQ2vl3VKW+a2cgS*q)91#{Q?g<nIoH&6%35o;^NI@UJ#@caOKZcck0)Yai<uy%2l<bvZBDGZO?ozBfUAtZBt)4H{p6B82b+xv79(|23wzl)CyBw4$taP{8HKPFl06<UxlRy9*7LW(T;b1@>kqFcD1MD8Cvk=bh5?hihI$(4oPlbZWB9Z7<1kq1L6ixF+e}u~7jVL}pb#){H<@x}rs8tbpPLc(lNpsbqlIOU=KXpnwzQT`9Yfzxl68RjjPSWDqxxFHjWyq2A3x&Nm+!ytiL;HxYfoqcBqNnJc(<cnIX2r=Z4PZIzgmsuXUueqIxyDhTPTUIVXz2T6<~hNvD3Syn`N+o~9n=MD*;ZPVY&U6Q1v2o4r2?e0@5c;^r5pWPsHrEM{5G&G0!7@;0^#1|T4MVvXXbFQmuuILKuJ40F<$fa5|5cP(5{VIn9cnFED1;zayQk2neGnpl0!QJ|1;3nbuic^qRc(8V~1(x@^_+@lV<+O?0o+?S0ZB6kQot-DYJEmnypR;^Ma?JgTqemzmHXhX_u>x38$aN^}so<1xbIkQB6YxCA29B$F%IZQ|y$4kt86AMMiEWs52Vr3@%?7;&KK3c9_F_haoe1;XqHTraKk;3e+;Ud{%NuoK#&000KADaoNcoMhuG^#X>mmoq9rRFKI`0BgH?O;+<F!UTv~%wsa1Z+l&hkh5kYc@IRnuOQ%kEaRyG(kYahDxufPBf+p@!Mbe^b>6Rw+I*xgmP+U>5{W#xxHqevdN@VVL(9q=Y8Q!W&)I<K`0|;^Bo;ATNAq(HvE)Jx0u~M2B%M!CaIbxI21+P%*^39J{9gWRPbn{F>6YB&-&$`8`Fm9HIKv`ZB$^QjplWjh2xxeHf%o%t<2o74s=tQ#73oDTPAo}sRE`wA%M8l(Ta6EGMI@Jmt3ZVwm23}C!?C=bEuwx}XIY<g`{p{-7m~Sd!`+@U*erq%?B$MU2*F6^X!Q230q0kY_PcsxD@5d4yuABqN<7Kh{s$H$HLOmsJ(LKZ0#H`{F0<J<OfuEdE^eSq0<UKQFM$*p1G)Pe8rMWokXJc0f{doHxqlp~S1yk1~($I=Zj`5g3*K2tMd-G~GI37?wXL&>;Vnp$%K5<+kA2N0UIueNgUq{C?y{rNe$2(@5MsxTX_$S{X8u-zK-d}yQCc2ww_43)lp%G${Q*9s?ePG4{RM@3O<|{(RFJlDDL0_JaATPVIZp@C`x>N6aJE1Ml;MHd%(MVIHE=a%DVUUDdNx0Qvc|+!v-WQu1M=eIf)7D!=*q!y=;aD;x76hWI0j*4kIl63IrJK1{4|s{@%DwJ9(cIH-Mrm=%{A0sGc%0wt&M)--9R0at$hgl%8Lrwer|-3ZlRmxUyIP&B1;>uB+A$sVj#I=2!r1e&FNq~1om=~gZK6e7D4N%MyIY~+eMpIN2`%3U@-)W>L|!q*eBhfc@IB@&N}p6T8l_*KAuY2J7UGL`CcI%eL};qsQvoYqu#*s))ARX9YJZB7|Mq(&V^Kp8y5nCUj(Mj%cAj~sDnwePx6&iApc#Hu$!MDhqkgL=nrUDebXM-!AYkzTsBcZ;K-lREhqYuRRx#4`sBp@rwOe9Ac<DXASw`KIt_fVzmI8WoQ=WtXNcj5fwxf<Uh$2LQ`HxfC-GgZfFCSk=uZwwP)NXx@Q3s>RJE#*z`?B3La<}q5RA$93=;@NgN|qkoAQArn8Up!lp@EFkI?blK4+1o*ZNt1<SifYmkA2t1hy)Nqs2BKAqR6wRjdmtrU|%S?%{ZHbzODf65M!Vl)?9X?tEO36vDw#D$`pr{RlA{1Z1a}<FbR`3c7)<(hl5juGxkFBT46`B;>JH)Ub_CHjQ0{`jQULV9hh=I&?MApPs8Z-J<2*l%uB>LH_Ae8B4m&!em_M(tZV!k*7u40*`z8WFp^TmA&m|Zrxbt_9p3UG>$JXib$=<;$uok%L6M%xt)~D53GM7Ybzbkgf^px-?`uiT0xgF)6~KICW{f_vTo_t{CCtqsUc`9sPXBbQFKK~7cw)?KF4C+uBG(e=&cQWwbHPBsiW#mbOlWAeWhw_sh>#F73qDH1ZEp^$v96*EUu3<^L_HF*31JH(l@S)2>G&Se_QHonY3`Oj`B03v|I`Fm95#V6UfXSZ*C!s6&#}Vx@fy~#DTT5PTy7KCuQXL`DO;|@>a0$SkgTJkKWIYEypPCm#07gS)n|XAQCSpfQmWV*#rDaBQa8=wC-O<M>dMiTi$vk^GXPrcUn6#}NITEXrJ)?LC|y&+H{zor$f!<`jqhOJn>_kk@F(4^Pe;r1D#4^7yBqZXx?w4S?&d5TZ;FVhM=V--F76qx-@J#UB~Ph4q!<z(8F|pwVQC*p_4RR7Dv);>-Q<uLS=OD5jJttlQGn;ISi%H?V3Vq12KY=DBpPaJAgqwaX7KMn+=p_PTN9jMVIK9<e)^2^^BP7oR5*sl*NS`zg}e{h#!!Ebi$c)XCx2{$$r=m{+P`V%a42Wc?IbdE5Lczq$9_s{AYPL*d(TOGBN@qd%}r+LygSWs3DBd)Os_C3GGR0OnU4Imj6l%B6T@0$h8~kIU^WPa<#SYK54{;~Sk3gVk%ORkhpf0R5mEha3x5O#B_#A0_ET;wlV&ohdiU3{RC19MH}+V9lyg|z@y0qE0C-q6&9*QKh2-Dlh5U@k>FsCLvj(sxgt|qfpBN8i()y46nH{|=PPG{vRJW{|Nv}GC${P)3!InaVT?zjpo;(iIyGQ&1D3ArE8mA~uEW-qELBZ<Z-$OWr5D!0;)D?(}ZWc`jDxxk{;~oKnW(e|F5zt|wK4@WYQ;5jg#4a#g+!~QXr_+llG|+sQRwNUfj8N=ODupyyLm8mrzFQ|kzQLp&^K+p?)v@6HFOei5!ubF=4~tKuh8A)Sz}aoO*vsXVi;=BsS(R!dr^OVsGe*~JXlFZ>&^uL*G=D|JSu~N-pp@l*Ist|c*6?aC2iV|J`=Xr1{znp3{Z&dx)~)Id{;bL$Uey#F!w@2@v`$o36KoZH7dL?W^ycWAjLh=lB<OzC$Z}+1s5=RuffT%Qu{X8>8r<JN32TayF(F}c5s2yJsbkH^SEnm@nF4|z3KdN`uL~+KkbP<?U7E*bkJ~$~Vtc2ehbEf;WrG7v=-IJNrwr_NO6H5LI=WtNz?k>n*tmYZTG7)eZ=;n$6`^dh5;ap_Mx1169l7M-k;@_P#{*p*`D2c^MC2TLm7)J3XGGXGa6Nl^zeI3`P6~oroiy`F*xZn)DCqBj?gRao&<3q<&DdqQrTY_6Tj<pK`yJII>mF)RS+T$%2u<ezVeKhoY9OU-(LxvDQX`75nrda#qG->f?G1pa2KQ<Ws8kP|G_Hf;3my=`-=8eE8ibz8VPB829Rt@$IDfF~L@&=DXgj{1&#|pJ!v&Et@(KuzzZ;H-0|n3Bhhd$qgvUN&L#oJ0@2-~Sku$Skz{@``fx%DF9zSX9Cl{D(R+y{jGnBy6hOd7GOX^6zGj-qD!29Bt{)Mx)@`%VFc&(`rWNg_K1Pm)Xb@fbqZ7?E?$-=TDOdVnfr=RMF1MA|<D*-tq&`!?<gZnk5ywN~C6Dupln40799D?dr+A22YFrrrnuWeTNx{zDH(~5aFs}%#pra`Vld{oEX4fI4S!{jgc_+-?UzvaC9mo6ZMHfwyJp`aY^y+tr{q|lH^O1wFut~bq{hv7N322e56dLeMuU1<m|nQznCRo_#92^}^i#Wa*o0JeDdFVqt&Ktq|b3LkL(wQS!x!RV3rV=#aV`u$*A;aG|}y7g8U9d2P%z<o$@N{bk1C_@2$bZaab;Eiphjtl_egzUdKCadd$10yUZQ$=S<Xx=hEx&PsU?B}N0kZ}Zpc>{)GF^7rc>==!Q5c<LUCPF%Imw)J~pFfk90X3pxd?B0!hk-Nt&Ux$JqptL6m{5u{)XUyS_f~#EYfY?A7K4nrappylgDCWex@wpIXMCGB@mtP}zyWm<EavnmnlYw61OBNbMkXY!0V!v(b4v=Ko8vPE;V-Y#8BrMMClOM>$VH@*OT=lZNyPIHeS)Q2TXS*{&Ke*K(wA~fT`VcZwdgtN;@5XY<=ZX(>23kgPNbGEK|OII0-0|3HT7{08Kby*3tNfTv*at@a-U?{uP^yKSiuvCWqImXEap>Mc8#|Od2*6VBC;jk^cQ`yj-~0iUlKcRn8?ZDoLszL-w_UBbfPgb#Inl(Q%O@6LxKESuyxoM5cw-PlDbYmE^4#xyCtEkyrx}vjSMRkU|#{4R0@Ta4NVPVX2j(VEpD*gQRo>ATY1V$5kz~KX!eZ81YVcE<dU=s-LXfwBL-WL^geru1i9Rnh~4#z{TrA_S`|83z^j;l(d-vjF_Fo=OOhlUHqB)>9+j@;!!<3dk=GQN#-e*)d%}ytDW%{GlR={1`$jPj5#3rqdHrR8%tHBuz{>U8F9htV`2VJ4w_KfZsi6-57ecsN`T3&{!2kRkUf%|oIPt&eut`>D9l*|z#Sb+l>`<9P++`OP8)U1At49-X?x3w*bAOqBnFjxsji177zrH+%J_-0=8%z(-w1pa0dCRZP^!+1;e+1~Q+EKRua&#I`4nzs~31CiGWW3;xf>}{2BYwN+abiePBfLC_buyjAbptqP+P_@+@k3l$*x8(1`(0xa6S}I2P&`f1^qV!AETTwix2sRw=0i_92`NDxUsJLzP)6jtbQUT|KI|EB{=T0eHnq{TWrN$K9yHr$F7`18`^8S*`}C|{f%Xx>y?=Xd+>PgeZBKmi9D@O9MZEk42D)@OR1`ckC*mCL`L4YQBX|p2_Db#_jlUujS%^wYQVTVfGo47sr}Pe&SdQ`eXvGrF4EM3cGOt3?=lWp-kib6WD)=|5%z}$NFI}m|2P+SZWVj&Ct-}w`v8MoZbm7hfb%>0DRb<Gb-S(-DF<LUZ+DvgWDs|u|Um<Wg#7<1NdZ`IhyxVsy#K3A*e^CHhD&8WrEM5HD46u|~O9b>zDs%&oS)#HT4H{Dn3@>{`#W|}0`Z=A7B!6A7D|q@#x@c2zV0rOf=;BYj21;!H%ZFN!vC3$1$EoBt#WNW8mBS-vLPGzAPpf70=9wzd!vQmgVM-z-nq$KJ5t}A5jhXBGcF&gBg`<xy2vXrrA33V5{(qnZzp8)AN`I`Nv9AL;!jFhSQy9g8u_lt%w&iKnPg?1}b&NZNgfwo-Y=s7oA&~%yI8iY<uw9q0FpjpyunQaT>(S)|Y-3vK@7YC6Dpwu&yZfG2N*A}xwNN7AwB_<tBsRh~$ma25QGs8aS;3b=nL|Tfr^w<Qabk03yxq#!;kjfGpkoz$a-iox@ip%2vd6&UkJiOByb+VZDFNixSbi4{OaPH$AJ8kn&HpW51R$zn?nKW5*M*0&;N*leS&M6D8-@W66VH`u&+AhaSa4ra8ql_0y4$IZx>uMeWF1?vSx5&)T}N{lgjg0mK=XS8(TE&Goo;gTfYxg-ocZZE!dKj=FROK;+$=G<J8RDp6uibJz*67Jdq|+fKpmj9>Ves+FdUOec|KA$0abeL5FOVv6f#cZ>417?aoKbt&-2*GvVe2A|HnhO@xm<@Z)e(SRe(19CLVbL7q>z&@i5^*-_V*)-s42N%Vi=Vj$xsAO}X{U-Ob3TPzSVRHF6^r#0z2t|NGS#<kmL}4~rN#t5AiKzm@gGk-jyhU7u&f?3s*<F4qLC)}ncy{5zR8zH&g>7O=U?@PPz2y<N;WBx8>pm|8L49FDBdEpMbIGB;~%M-Cg6P4JYU1dj($Qay(VWpNP#5kg+*j@gk3_x(xmy(F{CrW;5vhiZuc0Fta*cpt+euA|GGt<GFB7*p`K$7ju=6eEuAgHqIBs(tK<I0dy5=!hukYXhL&&)BhsYgmf3ZVzJBqVM*5Mk<gsJ0OWDY=ED((jCYV0a4gsyaw17NQOU;0*#!k(f4a^I+An`i2)D;4cbMwd7hfVrlR~CH6r0l95TW+vZh|bSFG)UPSZDr%S&TzxJqxM-Z4}&VXN_L%iMI;w3?z4Uvm-}_GhwE(dj%0c-AD=Wgp~2{X@<lC`w}*PQd>$v&2vheINH2&sq3#=RCgN6A%T>V14$IF%(~4ny@rl+H~ogdnlC*<R*?n2;QC;`2**<LlFMLG`Ml({dW6TW7#Z48fERA{RRuBy(Lj4%%2#@v;a<L>~tec4#S>;C`O)C0qECSY+C@N!zwSn;P1&fR`g|C{Is|SThR!C@onPEqMUGZ1wzIig=mWfSi;V;^%Ui-?kf%Sn%<93L~ngh3I~9F4c8Dtp6P%bWG|laDT@hb^;D+BecO6ZuFPEW4QG)}i4Z^4M_21yM5No(^9&wAOH@B?phP;e<9BWOIuyS`O<69Xs(7f!xevc>F)!~^H)2Ea`bNt9ESbk6y14vc(E?NuGYO&xd_vETgp0MgjL}zj*qRa=5L8{W7k4ZUX!1X18`G~lKT5w5g_uOqwrLhG($rD5g=_cA9Ob<8Se&Z*DR7DJFhTFg#IihF!)r1;;B`-^zxVA#N1Ruftn|pRZ-kZ@f4@u|b2=3LCwPz9-nm*?^rjqcbZGAQTY-Lt|03IwvhG-9-`u_HNtlcICEP4$J=r%<scA_6=MrznFq4S^sV%Q2V7}HN74i=in8X2|+UX}HloA#GhZ$hbI|F6a{ab>0R-~DYO;CAQ4tJ3KMiL%9C2rsF)Evp<w_g9bPHbo~fhPnGE{!nUW6*uN{9>vr3)`_BS7jtW<VdC2noKY7cHn=>NfPY!tueq_{hHtD*)`a7tqNgGQ7_6GbeHc`PzMzQn5Bp1^<jv6Y8b+p@!)I$Pb?}5G-B?D2tGR;+AJ)?-;kN$wjpj$3+Id2dT4zTp$XfLZRV&UsjFV%RDmR|hVazU|F6mN+=RVr2iM2J{4~jtA2YSf9B<yNG*cv1Fq`J>G>`}`FYzvIJqYdDVq=^QW+ZO$(j}IX#y(b+8VWyHlN$D*un|1dxiQo|fIEvL)oS?Kh#UJOsvI#4w={<*m7qSjdZlQxZF8k&iefB@-Y_Mt>rA5x-@dmY$ST>}a!i#6sA9;2onyyB$*Sf1-b5sVi#t7ANw?J$QtT(Z!?Y61Xkr|nLqip-eh}zrj{HRi%OM4-u|+`VoFvgA=%<ZpllD)OqKJMmC@?!2h>vM@$_>`}&L&hHR)e1%)L}d-#*7N=Z+d=xpt@2HHD13l|0+ouIYbwUubAH99k<@??!cU!fk2h!$G1;in2B{TVZVduyJnHVBT!}cL}Tr+G_u4$+L5Iq5;Qn6&x#8+G9@#Itfk}z@<pp;{EqMIGISF8h`B6cL8Gs@N$>@AT{7=*BaFIi4iN*nVcpR+fF}i@rncrb0tFg?<ojlw^9urhLp^<nu@(;^B|#tq<QotdpVEd1<oZ8?mGC(^KeFCN^7w|QPbp(N**7~fh+fOgFQY+D9%6^y*jyWVu*T6$T?MLa(3_dUaN0w_o27{!MZ$ZTKGp5Zp7&hU3KsepqgNDBy{hhz&e#)WXg?p=bs%s4THY2zGe*XvXIR>9)mAq{1Go80BQsOW6mXU4iP9jot7NpIw$q|MvoX9;N^g{(MeaDbsHT?Vi$Ka$A)CJA8ctDY3FST%4h)@%B}dGJr#CvFVdYE%2I|=I5u^=gbvG3*&=U2_q~_$Jg!5u(#$>!{CIS}o>W|uUHXbk4GB0t>7TFE@R81>bOwjQumXzNxSK^x%UnN1?chp1x?Hh!W65#-tQDr^!o&k2z;|*T8`((X8k|(3RYp2XS!SbQrPxl7JwbtQdmU>)N;}2TO_r@?~NgfEq02HblF`t<rQ?CqTVG4K0ESSe(0aLk!QseRj$HDQ73HPxbeY0I5Q66kmD#b-1pqnL#;c83i;dRxtK|!NEnE{=3ZxV5&|8UCvlEV3|=DsSrfZq4)7{RWMpiKN&h9(1QIzQqr9#i}7z5$S^@eHHHP%hOEya71ebdZO19ZR@cH?we;fevis4TS1)jTJc(3={9Vku{zwoqA-Wi5(Tj83}g#$}mL)i%Xq=YAJ+it?JC)+i}!ernKutBL>FPNQGk@>|x9mNkaO{gLHuDDO895UEBNCCI;)V4pZy|<uBsV)SN{KyN(D@$QaL-X^62B9^ax(s<%=-9gw6>Dz1=>k-OraRu;I1LiUDo(3%yIG3#L}Um{#TU`>exeo8apXs5QwpMywR90Ts36>dZd<VM0(wDFCyMvjn>f%k~74veP5h^dJJqL9;X5t5|TV3haoA8GwzHY{s(q)D&nR(h6}X2n}q?03}|kB&qh6+!w@+XO8SO4@KPePsRc35MV@u@1o5V4d-UXC!@G`s`=vKw;wy0V?e-g^8cu5psX(>qWYWpTmk?ZOtanFz%p534X%Ed(ZG&)0zj#k?vc9%>_zPAx2vCOqMbdF|w-6@8NGN_h??*t(+$A$A7GgpLKVDVrF{#=^^dk_Rl>P9&?tvw_zid#EYUkgzwV!Kq#(uLC4!Ok^!%t*!a7BSuqXwDY39aKMieu{MWHJCSq&dek&<)vHhm%6`XlxnEQ9-+3Z6Q*cn%D;XMkP&_H($6!<G55=7LYGePk_`BwrB1Q5LmO*dgWLc>dd00fs&zj=r!aDJ?Vv5TR}dX!=%0y1kRFUs39m&{Zxgi6b>MPP`hn;w)!^F5RA<bRbU=WtybIb_>(?1PfE{qfC(gq-xD7}GVdwF>lj^jUm$9IB)sIz_Sxj+5X*!}7LWyw;+{n!?4)GfAx6-y9oMAB2^haH|rJ@Xim+#ZSBfdzIztY#ri(2&)8k&Rq4V(gqG#C7k%JK^*5Pox({!)qYT8d(i;UkUL#sObe15utPbtB+P}BYdeobm}z7bIl>V%+Y1p#-DacgkB{Y1=kG(ahB<BBI{SfU@^RW|B$+tBu4oxT;~~={=Xa%9CAELHN``-Mm5kLE;Bth8C5<Y8egs}u!W9@?S>n5u%{%xK{1>PdspvM&LUHV1-9ar01Mu>^F3T@pi!6!kc|TxFo<Oe4L-02-8gI5^g^`&(&DkMb92?J6Z+j;c1V2~squJ_JCt?d8Q`}69fgp#+!a^Wc$zR2hRTptU@{wTOJ$5(OsB$?nah1>&t3BV4LI%CsKQmOPZ?M36?njN7W_>9A7`E3VE`dI>545tMLTkh6Sid5U%lSz*oz<Z9b)vvtZON8Q6dWd@lWPm1oP4E@#%CBPG+U9~cY9fq9gv$diSVHPPC;l+%dEN*(+w}EGc#*Iaw+#hA*ck|B=+ijp%iZk0OMT0X*JOPs1`|o+dV_}cbg-?PoJ3gqB6RFPXCXq4Lu+dbk;e7nCzJ6oh&DkA`|BOw(tvzT6<OwMFi5cR#Izzh}2TrAQBgZxD{VQ$#IM(JuwYvTz90Q#O?Z0MT{nqD(eKA0dsdmb@-!cfE@M-WkdnS9cWB9S|FQd(}k*ZA32`>l*(&ddImSzsuRMZv=@xg0kYkQ+xrOd9Z>7+9E0nM0>(n*>Yanp0El^40u_U)w}8iHQ1bXNz_}LtL2#K8r!4JBZ@?=#8A%{E(=3*71w#)crK0y2$Fv1kpgrvn!}bnc>HGs2T0hn<LI730Mx>j4O<(t-?Nd$#bm%1KDp&r&VErL!{U#!{y7h(lr`qD~5$tj$z@J#zig*ME<7+r1f2YUE8IkZRlGMdke12qMj8O%!1tELOInHBr<tEGj;UzTdDd`zA+eoujPRGn70EEmOWHc9mBS3EOl2iI-pUoxy@4b-zX~6@lj6qjcft~Nr;Ygi|6)_7}j|fj5Zx2o!Lu6RFq$rLLN7jMJerKKS#87|Ow`}Zid$rh2$g}%6!g=VZ%FYiiyVR_6So`elV=Yq`#6JxQiFbS9g2tRgCQxQ7KzASDx2iV1)(@}X8!Z?62BDS8!ljI-ur<mipjS@x>=YEt`V@}KEX~94F1G{3H)lUl=JX0eFrtbJ`&?#pPBR>|Y|1a3hu%-+H$75_seArf%FoKzzRu}=D5Y*f!<3=E1sxOkbbPdpW=h-8__(c$w|PDfAy-<io41foISI5!f#nYg&Na2kl~t&)lDyu=xAB07Fh$c|3R8g`R-;oy!=jiEa^Gm|@>p&!%}#>S^{=xq7^)cN4w9abkOJiQh=(*L3hylUjT#+a2z}lA(YTF1^JZ}oJ9K0Qu#Lwgx~4@>!l8A>CFC>n6e>`r$BLb*{3NQHUIfvWC--e>P98IOch;Tqy(@5eR;c!`Yrf0ALPr0F3HpP)A(DgqJ44uh)n^V`-fPhe&`C?}iXnu{VhFQsC&L}2*Ds0H|1E?2yXgLF6Y6J7K=j-*4Pld>;i)LniqYBJJ>(&dJ;)Z6KPS_*vzXeM7wi{j-tW&|2V)_*dURst(~;0`LLKTX9ddK(5E|G`naPMcT}vP~>Mp*G#V~-a^|ocwi6=(}&ah}&#9zG7=3we};fLybvF$EGHur`jIlvO%Fh`95ZA6k*!TG_`OdCs4pjqN1yv)vNS^O(8)>Fxr*V$EKv=R;GU}_99z`!sd*j&O6rikLX{|@aWRU2!-KIT<18^4Rg3q2f5_GaBC|K&cU@1&3ETnf#mCYD{woP08!_2H(Wr+=Vun&`c&=ir)UY?D*>BU4s%@tD~p<6@uUTvc9aIH<6GDV4lMSK&yn9`Zvh&<4pw2C9XEZ<G;K6mQC5UiMWdTkMrVH(_*^Zd64EPnQ<Db<GT8!`<DkJRvKC209U^AB3&mZ29zq|DJe^n)sD3Ao)o8;lOG4&1RU9E#d#+I<0MG`IP&)N(Wn5Fg8A`<x{E_jwo(s@-(8kH0B8y{9Q^TJz1Gu>Nj|D5p)P=9<`bb;?=I5*jP)PD#%&#Y|RIH;?u}<j7}N1EGZ4oG9uM-?JU=7Ay|CzZ4lGlVE2Zhwc4P4(cEC*gLt2^8M3^y3k2^2=vt&~{RaCd0(8}!52BRWj{BnJZOyD`(o@YK;bx@t79A99G3*z5lG1Za$TuZQOqid)Po86H&XG-K5To++F8w8y*U4ZebWq*|$u$;mZMWX}!lG_jiYmK+!h$J9XuLykeaaIPyYJ8?Ckt;xYZb@irfVexX0ngjagm*_VukX(dO<V7WPYz!jm%+ZB5i06fT#BW&ya@V4AEAGP0FCLTj9NFIS13qopaUjh{BGa5Ju8IGdP;}!@J2ieZmiI6Y3`Z47Q)5SXx~jRn3M4wH)7D$D)y!zcDq}k9mksAx~bsZqL2Vdssv6!I05PxH#;ajuIA9^n16?j$fp)?mITk<dJ5&s_hHdrv*vZA>jrJ13Q?lA3D^)rLNInsJoRf$<AU>f7omChi8W~^fZl_3nO`+^d3l-cs%*MzR9Y^?Yh`e+!!uuU2+_*r3kflxknKLAFaur@8A?D_vj-fKcRK^`Vc0fdEA6mb&c|&*)x6Q;@9A{!%Dk=H2Sd@3m2GjNlTjBm;BbRj4kKV38shvN#(%yoLC2JaH&|b7{>uQNS;HK0$y%9&2)aM;aHPimzHkNtd0H{Zk4`MfuoapMecMi&4tL4V&nZWbUmHZzvKBQ7Kj}w%$wbad1L6~fpJ<WA@JfmaGk3-L6Pignw@kDjq1<phSzTz{<s=0j1X>tgd0$rtuVWwaNg%!BR%d~S80>JpG}>y@RG12uj?*pI2O>XU3U7MYXib!C5O;tx)KE_StN&XSE43G3$sMyLvt3(qNkv1#Lzw;=b+Ov1`<0i94d+|V~$4nSO)q)Y@JvaTqfu1cN~xCL1qS#Kah80sBaQK)sBi*E2Eidftp~WowplKQVKw*DAf;eF)GW&sC+^0^a{y(Pt4wMfc9SA4%_ddy{aq6=gN3R_LBeYjR!lje!i(H6y?26yOnlb>HT>x;GB^+^xmZe;t=n8%)r$QzR*2c)q2{(oV=WMx|TgFI$+iGmU6;>sR=pnKRfqZK#4D46PUrioCVVLg_;#)?N(aY<>Yv9V4jAp_mjlPvgv?FrK$+vq}Jbx71>f0=sKC?N>uW(-H{3VvF6Iv+<sFMtt<S^72lBWgi}~0wbw{I)$}JSW}PGllM~@5a}4RvPOxVL;tgF)>hcvtjj~q)_aJU`+A_%Yc{}GL+_*|1e_W_Mu0Z6$xw_>XWKG8ZyOgYQ%v$qD>XUE}A#r{eZ5wkN>DcJF$8|ckR6VT&0DTRo?4oWNWf2UFWyq*4RI?I(YhxIVMs^?y)iHUwyzZCqr^ju_H$N0qv+n}gmreheSA<<cvUNdzx4sI-lPzjlg!06wHy>8!xe$DZ#dlk-P%=lRP?;9UO_DM0tNW^6;PI%uJ{#&AV+Uxi3mYWJ<Y2qZY7F<`VvHy)QoN9oc$m?bgv<Sm%cnH&AC())J0c!<&CgN`8QcFlhxQVXNNVw6<w=S&t`64grxg~#rPTU}8mHamK(AUNYb;ZAjws<7ad%M&1V&%sy!Jf`2W2MLf7R`?B=(Wm=7VXqy%VUOnw3;rM8{PX(=^lgfV_o%vLL4lK#|cdLPge=IUCDJvoyL1v)vq-e&L6g0f(KetB)r`!V6x3WEe7WL(mohNK+k^p`MP-wo)4Ra5~^3C7gkhg6#)9MEq8JrRdnK$v#D!#A-*t%UwH--N2RO5Zv!V{y46XnH$@n`8GPIx&}JKYgf#fp2PLv@h2J%+B`FlU>52aKQy|#gL*sz$(^2E;5;We8~<{D9%noZRKpgg>N@PHLirt{Fe&+7&!r1M!LLeADyOWKl;!l+O3S%85UX^rbyXN;u0-@N=+uWC`-L4at0;3eT^Jo%0VId)b9ha_;3>W;l_Uv_>>gTS8BjYu>!Mh*$>2lZC;PnLtaC5=cG2YU4_)9kHVF@f;0?6?4*gqJzG&;X9LY!1s<1#$53&lmSC{5nUuO?GRZ#8iT#*}y^k5iN_yiJhixx9vV1C1xM5-)Vc)4F^#LVnMQ`V;1ropig2gnM(dMm(}<hWp_S97D^!qhDF$YdC-9O}9kW92Us2fJid$a;Z9xT)a05wJ+$6Y%SjV7X#hy{&qqC0KKZ6__^U9(sg<4+}p?1BxJu4=K9gBe1eh5t@azbSPP2yDu5#;B1naOrfAJXkpHqo3Qr^Rc%Kxw7-8}ZP0<>q5LC!6~r=Xo~f039N2oSkYkljVSS@0UCF2aR|f_GtGffXgX#jS|AVe?2?MM3?RmkTKC=c(R8q<pIeh*ZREm+3HM3{m{3vUBrpgpQvJ4h02ylX?v9Yh4TeD_wpPjVyzF_WyYM~_6_R>4*My)+E@>I1p^IQ@~XgcxIc>&)?Y{-0$2@8lyYaA9I58iLljxcU&HlQLRB+D#GG6;d5XB)^ix`Sn#0wbAjZ}O#uW%Ea+*(~k<7Z=p(^Y(&5V12%u)~zsFwTO%`x^##sT3tR?yA&GQ_x!3KT9g)dV^yYfMa=Gg&QIGVE^k~6mpposK)z;+%`CSEJ46{$yz-i2%lK&`w;jfgj}r13uybXcOkE#2iI&fH!Q`mJL!&Icukd`Hf(LgC8kZU9bNMa0TW*2Rq9JRVC0u>kJLbsM#vvimH;TRXhVA^Tr3*p=hU=75^?VUW(zC((#bkw5FF>?9834vlMXk=_^_eKh#so>T*R4bTu;>6*UIZ*I;_;<q#=rSRF&J2bjYuN?+*~Muj6?81#(`gR0q(jDjZ<3|gZeu+!49*JJrA1`Y4>zI5BaNKmrH3|HUHpR=_}TS;26ayfax}|qvLvo_pG#c;i7L710R&6xu+j$)WhiMH1Z=kw8~94>9afR^d20_6r63I<b>5mGhEIg3+v$JtiLSqb6>>&gb-y75iF@6tqLg6?y!>T3wKC<9|e*it}|%fIDejRQb~Q~JAkkF7JkKZ#y@M6Y$hs{x$*))%vGSKky!`@gx4k##acNNj1&HZ^WoGg23~^nkrT@VfG)X^hAVOrp^j^A*?nP`53)df=V_Qoa-B}=qaX<IL#^;*Yfr85MpZ>%OZ-_k(ehpf8}c$6@Q-pddlPa-9~dwl7Qp_~Xpq)|AfEyA?sZu?CRLivQvLAWa^B{!OS<DM>?DJzXP&^~dKuE|zBzEr{VBD0erX2{Op_dB9xve-v_0J{LS;(u{9?NbE}Y=2Ll1;^LzQ62Nkcfx5c*O}+#9}J%~iM0RVm|ga0aPsruHsZdAq9Pro=#8hOeY?HNy=p_81Pj0a+aGBZVeSQWZI6P(`&8J%GS4uYn*LH`|z|q%K>dNtUjC8;Bo**sKZsdAw4Wwyg!nJ)AAm+<dU`0?_EYnPp8CipT1wEe?j5@Es+gFc{*yt0<H@OG^&!8zU2~7_t2CHxL{1pxcGLT=;ys6_=N=z+&4~2wKpCN+?r`Ae{;W;(wCWBwXM=mv~gRG)31mD{aqEQ)7mS$WxcYMdqOSv4!(j4TnU^sHi^X^D)1wabJm=IM{DtzXZH-i<p!MvlhTr6%A!wNm}LLZO7W~`Z6irm;66}R8X5=omcVBahO4r%4v1T6n4^ocY`vN0vvl=@1~q6=JG-R@T^7VPp*e&oEH9lx(SpOI;zm_95|O&Ra$Njl2(NOF&!|aCIqHLu<t_uXTfKD6k9p}Mw@N&q_88eEpkTuvX&0KlX>Be#qL68=`pj3;Ju(y?nv&cQXx)@Z6d#yfAe?Zr&JXxH3>hc#2DF9kvCNp;CLFckgt!}-4M4Dg^X_g*N~uIVpx0dJA5^ulrOYUu}X>Gdn$p5s?;6Ps9fAv0+Txg`)X?!h=wa`L5N&JuSqEmm?XtD6bS&SwF`N#0trcQTXAj7f_Ci+)&tVDV2X=>&EDBi`)z1LPLIp`#vu~X+kR^~S*7UXi>qJwmLWl@izTaJhJY;ZvfgQIYeB<07PAo;+Q@m*{0Rw9AAQ+1x2oKmHM4wH*BXwJSAK1|{sp~khCn+n+-zXiKdH*}ogp3ec+wSDUx&-f!~_Fbstx2BVDJQhyjhjifI^yniuU2O2Hgi<+EHkBN17TX(RUf5M><-3^2H=K6nWZ>43X)&ORaNsaZ2f1<uGum4;7L#0xTHyDT8l3AP7<B_rNWgtf4eKujI=h+&%?lHHjt#PbJGgI<XOG)#<2k?EdN$nMBSwSbKe>K|n@+;0)`Dup!KWP2L^}ORPS&%7nlrn@_yCt+#H^9UIVrU-D3svqvnRyjJ=Ob+!yIi%)m4S3hchDD9nP`!<B!d86Nj6Z@)rJ?xd!X#zlmuZxZ8CPmdn!uw6!kxiv2@Bs?`*ueGj0<6~QkgINNGaQ_E!%F82fqK+4I3UnmRxO*({0kA2(76Lji~(JLR)&Jx7(N3_St-Hqqp-<n)sGQ&?4%kUp^7#dE*+oleF-VQ8Uk>32?xXI*Vuwx&FMO3WoIQefuFzm?=pI1PDTUT*eoOpf)4Exkz+?#zJdi3U=W&OALXH<r<l8^)8vMz_io0<?Rxa((AgLK4Aa*`0(D9Fl~U(%UJp8m<Y@#Q%fryUO+G~|GQe4YdSbM167wlI3Z-`V$>p(cqKzFd{geJm84zlYuIfD!CSW)#ABoHcnh2_(K48rkTCRy#NN1qJAS1u&Gn`06kKNz?$BwS?n)~{%GT5siALwT1Ve|ptDJBox_`Y5X?U|A$$Fri~2=r7$zC8;Tm;S3^(ecP_B7+`IH&Doyevpv2TkxK>#*Xdrk>Gec4%J$c4#wIEi_VhSALx16$LQ-`?mr1{WwAs$mJdAx$bi*{D^mo_k<7NZ-TpeC6i?syoM0hZmL$XvaJ$utA$%{s*2urg$gF-GR<M!7p#xnt<=hA$L=cR24YPPSgmpQ3vS4bg<lH{=oLhepz-5~{OlQrrLB8k?4W8U;qH19D|5c|G*9Ow_ZH1@|;(uuIvxtZa<te`(EOirrGRifbCux`y(h4k|Ax7F=e#KjjJ+2@j4eCMUag^yDtzJ<~onjy;5%x5h0o-<2XiL`uiAmbqRk{7YTNMK2R#hfMEEv)=RY+=OuJ!jwPzvG%+5$>a-#q&ah0ei2dmwLf?Pu`J)KV6@wRaRT)_HSx+)y}Web^x;T;86r+VR3<W=#w}$j3dvW`n4Y{7PX53^5(#N8o(|XQx;<PdVW~Q}T~4`U5U~bXH8lz;s3_&4Q^rH($IUD}vy{DRLabmZ0MFu~QrvEX17eQhYM3o!N2}XV9+Eg&1dB13PX4&S^3^rM0CQAVXAU6=D<<pd*CtyM!u}RGry@b(&>T*2pEph-p6XqInOrHz{Tua4Sg>XIjcPIX#<4M8^msQ*4I$u5jIF?nw5du^ni5FCq$!#$PYH;wN4PzmP@TYu`e{&B&9FD=6>)nc_*cNX)3cO6FyRyAvT61+<Bg_;_U$oGNE$rV-z38vz1obRTjIXn;`Zad+rNz0KiXIyk{*8Bo_reh>;9U|cVjNz|5qF+yUG+mHPaG`luBo3(fI5`k^0k@QYM-TJ)9*eq-qeZ?UvxrL5mE$OtUnWVxN5(teV4StifvocbltGGqwS43Jg1HF$V3czhpc<3S@k~%FS904sHce$Xrc5*8xKRqxtGfnfKdGiq``Bv>I!%z023@<gnO(ZhdQSCKtbueDl#g+<ZU9yZUMjd>Ju(Q#T$p1tI@Utx1D01jWP$rDaen!P2Nl`sY_)2q`5$O$OcMcykOhX}<DB-suOe@$GPfA_U&4#VZ%PPtD?W#i3kHhWlT$1rxV$In|ex@L4X(O8{gs09x`AOlC1gyWigGJq-IFi0)s)!`2I2<09V+_g?_zp;fHINsnS1}g_FSkOB1Tj*Wc^~$~D&8s@<L!8&)cPlBY!L$D2511cN^Ug~>#P5~eW*Y=^8~(RRREQBn2l0?9nqyK1!vX=Dco2^w%Fyy7T0ROAYVx@Un`PzO@}}HxD9BH-<1t$oJ+;s*WDw$W~_Rt@JA(q!uC)qk2Lf&pQR?YXZ6FjOTm(oJ<xIkFBB^G*sK?i7gx6hqn%P7ZVihSq7c4hknyO%07L;cMpXdCAEQgWbe&4i5O~q1lSVouu+T##t3Ui!&OtKg3v~98P?}<D7Fy^txk5m?Ti6mou)G`2L|)kCO{66>g0i>+hbc=JS|plRbshmY2L|U#tP%V0#Z6V}{u(8vKqb}eAtfnHSw`JRv!JU_N%C6@=QyPyNfqTnmcFROGpec_rR81-zDJ^;j$OM8d|Cned&CtvAaT?I0F0hGR)>TmLJEWMK!fO`fo5R6(&O`{i+w0QBQqPRtZ%QEQl^wrinMYQ*}g$m2S9ZNCO!c(0c8PBS+f}47!M;_oX^8j=An3a^TxG%Ig5GASZ-|G&})P7eulFy9c7{FR2dA!ul?p7+`TT>8$jeeKUC<u98U7;ZZmca#)X>fRUYdzF6@Qwo~U^mW)pPLR~uuRqrAPb`#Gamb9$I<3nx(8t-A||qIf9gFh7QKAZIZkhT|ITh23#;p?hb)E{sXO*3OLC&F-&L&dsn6@C_>zDh~zgK@JDzYgU8dC}e8DWD)W{1F7L#cTd@a0+n*BaJOA!e6`q1rmER&w_^)CzHw}YgR(qXe6z2L+xj_&Gye{wW=L)ox7ReSLWhuj@*wM`sv<CoL?=0~>N}_m#^>f|Oe4QD*uV!fj~j~_cG!%)RyrEJqxQFb`PTVnlW9?%Gv5(nHURV3MtS@8usk>!O$Nf4v9Iku@8t$P1{wemkS>*lDxX@IE>s|FkXtil?AyK;;@AYlShh~<bT~nN-L?#6fJ_sKE8spuGFn0=?~5Jlr9<)zR<D&#dHZok%~ScGzPsnpeHprS->1=iXN(%X8+@KDI>@?GZ)Da>^(Ubb^QR1%*>A2ghuIyYU4}QB{Q8NQ^uBvzb*!r(>8aY|$7z?nDRkBp<Ive%7#!=P)Z=SfVplgU$KZTsJ-+92eeP7>yw)5|26FGjYIQtrHsTt#!uH5!X6y4c8;s2}%={*Mzx=8$_GY8E2VLVde=P?XiJT)jz2?G%dX2>7&NhE{<i0qy@9V#13|sdEy>aV4l8IBux*7Jz@QGq3`M(O^DsM*H2$PRr>%Us=>=<g>#x~mT8am_Hymfl<G5lxSZb9#i8~+#>-|Rug)oT@^xGH4r;{+7T5$WP83!nz7D5z8$a(NU~JfBbk03A+vC?Ubm{q9b?traO+g*UkWtaSUWq$E9bE<0_@HH`b+k0MoA9A2;pF}Wb|Z~xYGx2_OWB7lR5$MC^`q2r@9#^}7cZgn4XqqABiuswB;UGuxpkpjdt07Z)rB}&4U`^^a7#~W|Ec8Ipk-<NgbTEM&L?$bHrgoL^FeXDOXm;wl<{q|Ra1(c{-izyFPz&Qrt0Z5er0(-!&2bArrGc=gM)UzMIj1a;La}R8l<*JJ`J%25>WYlOh5?v5JDA6La%)&+>4s-;PBFz_%^iC~|%Fw+Wb7)<nMG_HN(!^?ER2333VrptxMxy>6i7XKjqnx`c(KY&*L@9Df?&)RZB40!%??MH4r372PWR2NMeWOGo^`>;Dj}F^zT3MaO)~Y<M(*aGOMgU}a^%#j_dL87hklfhV2o^$mQC#~lr+bl**QH~ca>{GMCLoDK!!=#f<US;qe%d5Wqz$J*wO8FJ|1FuN3ldBR3`_zDBslP3YOpaNO-cZWaBXM+BO;Q-G$aSjJ*$UN>K~J#Yp)Xm98bjbo5$A9ImhkyTG-$w`?efMI%Y9auTfIOA>x1*=glvak8hkHAfZsEG`YH`7_e=y-C;N~gmLJsojS;tsMKIAWKq(B95s0|*kWO@TpVO*Oo*QLl&7q0YBY+kSuWWoY;&j-$Of0xC4m^#CI({J!9EnjFb<D}ktn{+dnxU@G$_gCXF~%-`fPM`LuzD5Bikq2XZqM+OcH^JE>Q=A{<yF1QYSrmyX^nk?j+MMe_FlJ@xc;oEPk%@C4rvXK+XK^qP7*AE_YLo6}CQYYj$tYTYqZ9u2><8VcQ5J<x>eIi>}X`zdPmAAJ*?&tWZsH>j9xc_YM04k8-TEcKbam1_TM?KmZ^b5s4!*iA<h`aUlBv-OI(+BG&`x!yt(e-Oe>Jkp{P+%Ysv!qlQDj$}Dnc?}s~T%F-u>RZ#H)8fCbLMy7~pt3n=F<WNr<e=J$l0Oc}@Fxm;f`Km-4r>-WMljx@<PR~sd4TS6}6zy1g3c4t=71yDLy`C3oRWXyuMu}vBY)Z9E2B#9&G`L`4G(rp8rhZHI+gVV4j#3IqLN9z^xHUB%t0FylGsyY3XH7}QcO{C+NS9u>nnJRIbgEtC4C}petbj)4zmi)a(nxw@>`x5><h`Ip<a|tZ4ZRVCRJSd}BL>9>uy$evT&9jE;?8?d@^P}8KTH%Mv*;Rjvs1K|*J0U~Cu1&^G%@5rlo5jjV1*1@$n3|$FFNCzwffDq$zVvi`(juA3IUtfD|Y4gtKe$Y`%xQGhBib?A0p6)D)4Y&)EneJ%{tI%hBTFaEIMKoR^+|-idPOOR@x?ON(@B{{5F@+r5tgRi+56|tgTWZQv<k`_kIlf_`^*Gjewj6Fku_ILg^5Cl|N_YBOn5!A^=EZ0slEG^Cno0SU^dArRRhJqf<1lOQ(zjCPD+{p$HP>++|SYq8H8DVVybAn~MIPn)#gJVXT_(J%4{r4@ZuSlh7Oj2}^4uRbUNvI)oJ>yM6%D%OeUUaG%4}Y&mJLtn}V<pFBF$N-uS#`}tWswVF)ameoy%@&lKzhQp6wc%GwwqU*Rmi|YKp58xscO~>Iu<X!gfkp;iElIY(s`0<Y-KLnE8dsj<#7nIB}N)Hn}?s`_SIymgQDP~%9v$7OHHsUBAyP9tIwcN4`1Nc8fqoVv&8bE|7g|hmNl-r%PzE30=k$t{Jb$+M_1D~LXb$T<=Z20X!)AIIL8c7QOmiCeYVK{$1#Oo&2SmOcxGPO1FfFN;*m>EIjA0pIc<hR>HJ+0^D^_akA)%t9BSD=*a=_+IHNm#kkhh`}PCrxWodl8;yixFv0kKv=-PBr*6Z=O+Z{=p4VRi8ZwDRJTfav?`dtG5RxYcG2(WMI<aU(D?~uQqGRnm_r<A?4$Z<rX|ap$AKT`=zG)$k#pTLU*ixG)T|-0$JgY1Nn|xM=PCW53IRqCqxhiC!k16ynMl0S&rVZiiMf`RM^iTTa`OY!fwDV7a=O1!~j^xGv`nakJ9b2@_*_3Q3BKIv6RCPlb0jP(yKgydBt67<e1iyhK|+PWeIf~+Idh9h{Z*$4?ErvkcHe8mzH(`KmcaEF}Rqf7l@nWq$+H{x6??es6n0|KX1DX!9qhT7yn+fQ@`>6s_l!P$_@2&)^~KrRnl__dYC!rydKq|F;k3-qy<Y=YU&43%W?eo&x)eK__xE!?wF6+gsXb_0qwBiyYqpl_G((*`9ON>eYC*4p10qh=X<p>pjW!`lXFr-N6I=-F_fBLG?xO%H@2&NRv*iU?ugY^_c~aEKlRB7X?p?Thrpeoj6oYjHop$~Q$P;##fT!kGiNwte`GzT7KHw)4a>KfkRm})YN8Xe8M=$#a`7oUIC{{l{K{~&h$L-%JgfY&USkpTrJ{&FeAD=-mO9eGK(>&T-oG!scVyr$oAv4hC!+pU4cWVH`D-QD6#`1UNMJ>amKXa_B7^bLh`0jeNcsI@rRPnl(>q)xC(@yUF?yi=VI=Jav+|a-VH=AskQj}RO|U0(JdV}r&sTBZ(x7Bef*?;vq0k!C1p<r?Gljq+dx*-d@6^hr<jw-`Wcm@MD2MWGbg|=AqR?1eD{(E4!iT%-VSZ6hadgwAZ|F5Ug<I@%r8`uqij2R9eFJi+LN4k(S2zcAA^0^NHKA`6QPzS2vzj$E1Mn0n(<+hr?SD$W>pllBST*xUiUmZCt=mj-djS7K8?$nnT*RKT%ODf=r@jL$rU79W9Ce(5-4l8_Q5ujn`#AsQVhb>cqDw`|7%1Ni{ykAK>AHO50JfyTfeVd9Z1rsRvg~>ldHGAhT$&W$Axt&b;BkLCU=zpX1(K85tldfEcql}$CosI8+lF6|_#ge{Ek)KmlRH0b1+~byMf>vK(t`*xtPQmOr?Gm3p7!X=YwODYNr*8gF4G``mXdB<466)=WnOq%?@?DQ+g&L3>|Bf5@0h6n&4Hp3>BCpDn3@x#mI_AR5V;LTb=lZ56|Z9Bm|<Zia|LOf3^KzgGRQ@8NSS+J7}M|eb{Kcq^Fgx|{0r2|5tIeq{e*OtBwWaz_&D*STjEK=u}r$o+Rgf7Mo$$xjwW&Lz>7T~`-;NQ`G)xWb@p4Vc^xDhy7jgdlAC)lP%}w2*fk3OQ9$u$zwboe>9b{&Rzr~NTFR44Lh>o)P1woEP48Hb6b`_J@gsoG)QJ-FDQM4u4B^JBr*tc5fe2WZY<WC=Ly;7tOM=HTzp<w&F?hvKa+WxX=zOXZ^Z1)Gte$|l+Sy5BhQjV*QRJ~AYPnfEa0(YwH|E!{i$=3&6nCH!2H*04D;9iW_{zxj3W-nvPKzahe)fWgIF>aEy8x*v^c;KQ`ALG04w6+U#^x@@(ZXd{@htWh4)Leqovcuizz4WH>fyvTW?wLy?6koki?foZU)w44{T9$lu}-jwgBV(@fdCs<at`;kZ+*a@M1_CA<`x`pDsagke_8ck<xh$&#hKWxwgUZmBMIugY0|#KgpgQK$QzRKXOF$!jRn++zq?Bu%{$!OICRL>*1XwZypGRJXDa?j2=UQ;R1&>A8ek{E5guRF{t)9rr=Y3-P>Cn>RweYR9OE7TMI<2uSN_V-3=!flf-<{BGv6bt%goiOJ{NlK0fJ`@pipr`3yob~Rz5Z~Qh42!Ors{Ax&s9@5V0AQv?}R+C)2W)N&UF+X#o=fxIP=RN}3gqfkYL}tj0|QO{D3Aku3hGvKmS{x-uOX*&WYu#5zEQI+7h~I!z_pRmoR^v8z%HZPrz(Rj4Ihl?qjMbX5`ot9Y|m#l8(mu}V}dj1Q}ZH?gWqfKj!${=@-}1=U{TDze%yXXp{ku+R6CWu-P?r#ZDMN<LpG+7M3Hv$+|vcw~Rah@JLQ9v8fqhD*79F<QS@nf|ww6w7NV!_i?BKni_3foN1#L@t+fF2&{cuRx;|$@7@z%XF4J{3d1h<W6cFTBJ+&7LnKsSSrjwU05~Im`A!wS|rJpiJE3E(VB_5Yz&1BD=$~&LeXJxMx)(4u%QYHpb3nmRgdt{xD4TpZtrkxudJEalEQmR<{BAaoZYI$ZolW%rtAdy!8&~K350^m9S!9M@;YlyIUvia=%C<Ftl<t3O4G?B`#L(RMBzm!(a-h94!4^c%MtnS=GJrC%W0XL5WKO3o3w@}b#KZOhE@kZDO|541LB0Mo_K5CKh%Wd?`;$hz?7)rq1go$C0}xVH!84e{Rze&UK{+N-QTO#XuCMR^6ulL-QPW6L%|4Dn<?M~s82DL(ALE|o?gi^Gy!MB9_pq_SXDc7*pk>F>Xo4j>N4ic=$w|pWmMzqNS@7sa^<}-?ApcF*HM94fFsG)7kx15K_LL|Ie1?}5S5bCz`HIXT#L92gP!7pE)di0X(Co~u}-zD8we&&n<JC*(a{oz-SZKeH9~@DeGdY-wfJu$arbByh?WocTr7YWprcCCn@~XcLhP}FeHcqnU>nSy3#bQ5`3Q1_-W%!fw$862f>K<Tc3%iQeJW|n)mn|i1~AzP%r1`Tu+-1{w<aH(rZ0BK<V#L*CXAmo6rkWDl{Dy^56$mOstS=5MKX_n>$=CC%wsC8->c8eS}L29{vhtV#5=YO?K>t$E%4|RCXNRzQ}RH>P)<X}BPluk4SFZS4LP&K_BGOQI#Zm|ZkLP}B(ItwJU;!tH@XrhPhOdA3I94nFH+`7{`7C0nePNe!D=U%TDL=4_DK`^+kPs5iYjb$tBw%7WY;5HMe#YaZWO5&LrcP0OJ<-_?K_WVfk%X&d;Eu##C`7cJl2}{=)>6KE`&dT;f2duTqVnViPyKpm`m3^7aO?~hV(MC?z<+D#jAuZ_-6GSG=2EwSv022%Xa!woqJ>&(VYt51#${mE}z(k4V<*7;=^0;oE%pem}L={1wLYBG$1Dwk30h8=5PvBfnCc;iRC^*DWms}g$4FNDSU9=@Yy6$&^4Z+Y*-gTIiLuJ6P`j@>HfCl?ZZ&0_5_GDQ%cEf;)Gk+0T~BvI{p58r%blDD3k`U_+t71dhs03Yq<4+z_}FoM|o+(a{n;kJ=lRT+gjHYYqI>SD0q+E7lKlo6&m<SAn!Z+;n`G_BuIaB>BaCN$-EO^zRk)63fF5h@k$UN)q5GW6x#?*#0b5R<)*XD`jE(Iuk%1ATSpR@5u~4hl^(|c_B;sEpJ>0;NCV~X@}kuT&~u1A?imt9mDL4ze=Kr8<s)n<9$g@P<{wK2u>FX_5_6QEPO8`~q;d8<ruqqe&27wEy@Vu4*mL3smyN|fcIrq?xe<BZyFcP>YQ~to{y(Nq1U}-}h(e-kP^Qzq*S?%!7Cbd`{s7Qp43tEcL>Q|Jf}%&1ASzd|^CD?*Mm<9!ErCokZ@BYT+RH%2MpHPN8kEyygg}FZ)m_mHQ_`TUYv3zNB}k8Z_->ZnbgI8ZtRi&L=A=v#bTRVTM@t0Bxu&rCk$E;gaW-8uaKro_#GJYq^QGgjTP7_9>QR7#4*fk43ZmBsLWXf8tNmD&1gHXk6IME3C<tK$vK_!wmQ5<<2Z=&T*a7~RY*NPu!76G`cX>E_tqOJ2Dkbw+oa9z4)W$OuW5guUXaERoC_|Ur#QnSFSA-UFWMr|^F^XPj*f!ma2^^1;%BY%GbYko_5uSP_T;G6$Rn5a7+@2-W1*jGD`e*?Z#r*%0$*RMn?I<|l1A(a|yI{G-1F|A~y6Bt^-fK>%;6hSp&KS&kj-M_2O#B&Sn2CZ6gqiZVRs@mmDHnM&vEo(KIN@Nmp^8s}xD4qaHc&+QY%;iqtrOty^%=jM-ui)SRK|#WL9%{*1>~nuI}LOS;7xbtWX8%Q$YBoGFTKUNl<?kR>{$tgUX>-2*ah$+?-{vfFzWw?Eav=1S^Qw{UFwWdwPNO24;%zB?_4Wc2R%HZshWte&Al*WNxp?LgyzsClSbi6^pGw*LMi3I`wvHiT5yqXGWG|x6s*tcfp|h2`ar9`?GZ^Z4r}F`R6`acb8=9IQPw%6v@S-an-ZlFmFlnOK;0xT57(RZFgPRzal5R>gfKuQ2G?(0C|z<uEo($p0>T|&0K#oY^F2tWbJAg(Fb72>HQS4`X!Zh?s0tT#D0b{Z1z9^y;A=aaA$=K+B2V?>h&jLnQD8gCULM}yN*r|7H;F9JRabr63Knl=Q^?{^$=4B)o#ibBc!HWJi*li!ssVU~WRs;rrCtTRoU}D(r)2f+DQX2{np^ao2##)i<Vld*W*~gnG0tmqBveQaWeQ^d<S>5~r{Ng^*uQEb)!)SR9X<~KS-sz*xUYW~3YGN)Mu2`67pq@;U@`6r;$~JNioyoWustk(YU8M=e6G#`vxS&V*lGl~Qi@2~G2VZ2ZZzIe*pM#A#gI*0V;H!E;*_GsO#)0^>4HU8Iw!eKbcv=jC>ezW0I)$K7=7+cJ8aNOeF%w@<#Z+k8z~RPM<5;b<Z>GHI&imy&q1l$2mSvIh(h5{vm;;Gb1J7bc}jVcWEJ3LA)o<~xZ23(!v8j-Q$K47sl`4Spe+f)N)mt&d_4Ba0igrxBElWL6CNiEM<)_Z4Gt+UpcT8>HoV0fe$9|WKR=+2<v(J9Wt#DQN>P~@i{OB6!)y5z8whjX{(J)BO)`XPI#<X=(5K}Hv`CeMf?tUi7+mbk*CBar#7V1SaH=g0{aMwh^ULDsFsH0u=tPLcgqTjqqvX(fM>3hl<er0i2SRKow&b(?m78Sn_cFehfUQ@e5#V9vwo|oXQT@5XrW(Titvk}xOg>#lIB{7ZIb<<``_)(A>OhMORaPPh(VrR<euAN(FeD;E4hRZnmcgL88!W_dbUL^2E@Y+892#p?9a2H|Bf&vIzdw4)z5Mu^BoB&CQYmBWrZ@A!?4<DKNhDHl-2rRx&ozXeg9}ua5tDMXb|!B}k3$2Tr^{xjw`K<n{`(bpzK&BMh-!Qvf?xRo8xY~EJPiWmejHf8xEY9aP$X=13t9nd3IrFgUe@H;`F3D0gg+(V<kw|@3IP#v7tK)RhSD2ndVUk#60_6%fD|U`*K32%``ISHX)GoKZVKXsi@Y-q3Fwb$$Q8KV_ULrTa*q0Xv3Qg2by!@$5%mneui6)4kPe#j6@$+|JU^*ADzL5zNfOLXxvmu+91z$`apeX~6f&&hW`f`BpgUF<B<DCZSHP+3fx>{U2~)99x>=?yeyKFb=OTpZjXFwQ!)>*JLkO}i53GU@M7}vLm^sfrFg$9*c)IoQU6&O%a1#0UlJm3-NW18Zc5@n{(-fellfTshqAG%cPOaTv)!Jv`>+Z1xQdmF)aj1q+EXx4OxjepOMS(g!-#qs4USPz3FC0*MfIo-xqgb0_1{sMGU>{A@+l!a=8XO(937eD8<1{tQHOS#GJKSZYeq)Cd>4F>DF4wN=ik-+BjQ6ks|5-YRw4MN8(P9k|gS2GCW;Ad(MWk@3G-<H!0Q+4_B<?7xD(x&c{Apdu3S9sVC@f@zm+llyzHwV-KU}N~E+Ku$+x&x}FB+P{=%M=TdpNy2s8_8{yA?Y}^5YE>!hKBc-AlUO%kr7VyZu|H=<VyI!5jTpoLcZHb~B1o35cU1uu#J=RY<GseO;+7DYJfkP7Q2a<7~q~gT@etbA`N(_R{LG;|=s|;^XJt)FL0Er}Dzcf~EC67^lP-1&B^&ImO3bOK>OrW>7S&xT#l>fw1Sa@HL~mri<uA`X`A=AV`z%(E3=%1~}9V8e9G}1-bHA_u2{DkN*!HlJ!Hk2dbF73-TvUoG>=g21&tsGe;aEC|vo{m#Bh<@tTuIe}f(=+@G!sdI${|{?Hp=mvmqZ2(v>yv#YTCx&)rUbSnzPUtTN=^B=qc;n0-}1I7q1E>4X^&i#(Tx-!SBj6mI7J$-1P*RX3{pWHt=zxZALLb2@KB%KMeH76cI9g7b+NEmgMkAB+HLU2<_^z8T3q%3nX>wk&1Y68G5m;{Ri?FucQ$=LHSHg3n2*2fOd<3tgwRU^gb$c5J1Sx&&mN#6MZ^*Rx4*s>2Yc>SG2W}QXP`lXD6>aNaAfKbP56UzB|CGR7n3RvJ{cEz|r4)DCqH9jhj5CHUja8XTDA!H;)3T~{0s~S8sY2zKOeTw1;6lUCXTWIJg$OMhob1I-v1kU^BCLOi|SA`fi#w5cKTGbMalDf(Q>T#S%b|{)=OG(6Q2E(cO?1+S}Qw|tZ);9|tUodcTh0!zvg<qTpz7b1vQl-PmuXY`S$$TB{p~f2<loUI5?&^tmb{{f#u;9S=ts~vu=*!>f4<g}yu);@)V;!4i*)PGC`g=Xwncn1{y40SHzm9xmLdS`y*PiKaZX3ta9~C5Q@L<G)^nJV>1UDsL+Z^>nJ9u@{8MhhmPNXyLkbtY^DxBN4!!4kxLKXoM%p>mlSgOiwr2X=>F8TfEjLG{;FS1`dk=$QRm`S#o)cc*22+Zw%O<Ykj(rfpYvL@@?0aTIXWz<$#0``Nji>@3^e$bq@>8WfUN^4@N%tV|QL6e4bGSD`5AAAvzn6L1^f^84qXnuTf)=BD3ZvpsFRd30+_3V9ERQo1LlFh#PbMidX1Tj5eGgu(GAwvX<Cq6|J`pwbR_Oj|#c2{RwBv*5Pnzo|fB$U|S7B&c;Q^|`owkUhAp_vBpr(X{D6?Y2C;ngO9d<zD1IP9E`4!IWWE_dh;R@k~%y6FM|r&EKfu5r(9BY%EJzblgtLdtZyRiM)?=QqMc=a`cUw9(vj$b5|-5^y%Z<_&u>P7u`5%^8jDIa`>N30~($>On8u()eH}h^~4-UQj4EeQem!gR)<SN^i8AxAPcWzrZ&gY}xTgMH8gUGO24q6So^%iLs!<1+xP;CG|O66l;gnm9S{g>^l$d#<_fRyzL6*>A#vn;3Ir&vg2v<Nj&gJLjV^E+B*JX{$721gTZuvZO2~2H(a0kmdjXW=eW;knCjs|Q=?R$+I%uOr)2x^@z6p8b|}aPh7N8uD&((AD1{aa{3Y^~vESzx;Dx`b^Nb{zNDq`Tp_~~x_4oJ93f6iv&Im}f?662g#!{A#c7y(P+*MP^Gq`Ruj<pIYnW;7*SrCy7y$CfX&_2YYrBUBpW3r_!bR2}vdej8Qv3D5kg~v;^I_h19rLN=$0>;Q(;bd17NgusSt5*_3<3b8*me;<V4c^jURL%M;zf}1;#Qhvck!p0QfL~dv(g41DHCQ)OH7)Sh`Pf{CU4`cJ+=<WS>T=Bb>qqeJ+GO@`+4rR%U#oqN<yXYjWN#aXRifD&AJf~kI~ZtHwwLE^v_z@caI#b#;L|Wj{XoC8T=6$dHcBAhO>~1>Q3_PBvAnFvtUVDb_ylPfQN9zL1AX_lV%z=jE(_7xNnP`I(R^k&0be!uh@INvN<~^wm?(oZT)1c2=FDQemn1PDi3Qc^8HZ&LUXBDjhPI37jnBlS{D{q*KGKCa%M6Ap3jdOA`*jWjus@F&t>3H^S2Pc63sNeCBtW|u)%1Ay@JiKO^i!(Nq+7@3W${FZ<->;k1XOXiL$|{z!=F?l;AQ&edrIiu{yK(ug-rtL!HDGO-H4deOyae`cIf#My8d$fbg#vwoTl@tZO->$J{MdtV1VtAV+B~8L&4hMOhkPM#)Oh$vZ`hJ0erpX>9qJ9=rj*q^D={=(|HuKC)(^x&}j{skQ^;FfXibVVd<f#y0033OacRGbYmn21$R+Yy9t>oxj~!2Q~bJNETOE^&-1!^8OJUvhoR}yk*ksnqtj5#@ST`sh(S74&?xY<3{{ISHugE<ry8SiYvfUHclTdLJ$S$ab<7o->@Fgian=8-k=XT;2~F7J*N5g`k&93jqryu+2Z5KVZ`0J`M(LXnW$D?4`AgN!Ov?>XIytZ&q9BSnFt@{^<dpwf;k+$qff+|{E(lU@vn(J90fw1i4dN-KvTWuMQK2i}R4-owri2ItD<$KLJ{<`%%mD?5jLZ?`pQ`j%HG=Qu96$Tm`X>>O$2ZlN#o7Y+HOhO;jxS~aS~1upWnD8D3UN)PL!z32kHu#ROjS1Q`~vFZ)=HHXa$)By=;}N;hCu^?Y|{MD1HC^*f$r*d*sziO={6^DSApRuGD9O7@3*$?KX-Teowo1%w-HCg-(khw>~+uo%_i$=&Y|H>VsUwnv`51})#b`K#H<u}b;%X{r4q@?n+9<nXr7py18RdZ&sf^Ebi!llxc+t~jsA%o=*YGVC7fC5(x8VBEBZKsk4Mg@adR?p%WgSTsbAtQf{*A2%aT?Tt}QhAJ3bAxpWVUGc#TyR%eNCoHfs@?AAxX_n=ZnkQs?liL2&+@O?2}Ik$15xT3tWoE&2=+Vly6#7_D%sp%^5CD2P4lbjTn=H2ow;&aL4jAD!(yOnePA=>Q>~F#}YAD#Cj$#0N8F)wwndxeR1R+X!X{DW!(1#da*0d$9}a0M*g7<Xnq4w8zk%Aj_c5d01d+P{XFGP>Y{>VOJ~4It)(lWH*766cKAem?rLRkvh<_wMQ+bJViCZ9YJarCZl4M#g0q9lf$hso|QzL>^y`45RuoCuv2xQpHQ>1^CiJ^-GdBbR<+9|JB42HPQ-7pHXQ4%=7c8uvdrH~V-UmL^Azv(V*ihWSygZpEIaU~ZLs(Rq5QG{ZGtmAGz|E(RoRpscZ$R;B#kPaY<8xyquq$0V*3wg<{&U3iaee@ml*uBR`T=G_w2fY({md1IXxp>c(C_bP2a12VK~XOCB)#ww^`d6_a3vHIl>LVF?{R{J6bk#QW@jL8I(CHmT&7)-5qMNrkz`$rWw4GV9SxVXSLcY0f_~n4#`ZK6}PUhEMfJ@%FquO@aGjAy|p>-fxBYo<fZOC9AN3!A!tv^oo3X2yl}pwY<ent^0o^f)qOb#k@9X<3b2`aBBdb?tLC@o*eirT$Wim+=0}Q&#&E@hB?<VjjRSt=l2P7c4X~a))a|nPh-j{ZLr6>Ed&A${_><CpvauSM*<)Ovh?z7orYwM{>YmvWuy_{CfRUp69&!uWo3Q#i!4m2^^f_9E7u5N%liT%XY|FwK=3*JTIfX=It}dzYGSZYn1M<TKAu^`-KxG7`6}6AQ>j7E-V_B(wsdvUIU_in6Dt4A*drJ0UyBScu1|PLU;SA&@qr#}QPl0J7z~fj<2F0F{&+3Oc<^V4#ljO?-Uy%eUWu#a(F-rGHzA}sxYrEex#}}zCF3}HZJ&+ji+L5g;p{kV4^+X{cXz}9{BPOgNI3tb)$ubSaU*y@Z!Cuh+{k$w|QfE|b3w1iZ%U`iWGbt$B@%xX>{XJn+4dP#eVHUKPGNhtNkgeTQ^tfsvRT%Pa@FRaQCu+`i5?l5$Q|&An2y2Rd2Y^o{*(NQSecA(x7gIl9N>Ua!YnfOc{}*Sjv<(*OWh-`1KdC${R$32!D|emq>JeB)6EsRUav5Ov{yliIGyGU$7eTzJ=HY+#ux^Y?fyy2PgZP0>12~dPnE+08X=P>9*kx|EF~uB!xu~iN7hGB2Qb_(%dCYJ5-x=5rdBdRfYc~%X3@ga+kUv1BkR?%6Q^+k(l!A}6_YbDZ(c<<580S$LS8Mu~zdiPD^LPm*`#YZ5%wLZf4~cC!Pr36kpa=)F$Z*O|(9@$kI}{5$ierBUE(bPQtxk8OOmsrid7civMd7es46op@geeYvE4VEp$Wz|rOTK%jZ9q8W11U1(SI!0!rsOA>cQ_z2J8sqfWB)y1-{)-V+SuoxsOQ11bWS?iIE+}~QptXfT(COTy->*7qK<q0h{qT$7Sdc%gCd7*SYuWRA4Kc$Ah(Uh(zW?ComdCUI+Q(OCJ!(XiY{UT>)(cExJ_Fme?-|9dL2CSkikoxeu4mGiJa4j-;nB$H;ib06F9JLN^QYNxGqM=T8UV1$gSAJyz?~1r0Cn)JQHltz%*KGLi+-9Hk>CiXnXVDN8ASxRZ|mTR5d79vU&|tgDx<M6($CmhhOsPGbD9&wmV#~Vx7E9--1kobGf{QytboUC$uAVldcnmMg#_<_O}_j?zgemv+U}vfJCrwNMvdt*-hC0esut+w9ub1GHj4q=d`0FvV4fIhsX(sW49kS5lm@6<T8jQP$8Uln=-!@<6|Wu3V+RF3-SbKn~R(jU%e0(vX-BoH0#pi=q-ld3?>zGMY#XT^dV-Xz`jaTg%(nxXUl=|3FH(XS=dRuAak?|KvY)-z}kA_;0HUicTQ(JCQLY$1pS;I(;Kj(UR?oI=dgTLxqJRK52dn?{co;zTVSBpx?S%EH$~urv@bQbHihM0<+Sa6b3?7gH9pv<hlzl@iB(}q%5O<-SQ+dh^!0F6q5+V*`qN`5K5+UWQix{M!i`wX`SU4m=0Qgb$sBa}esg;!r`(+DmMR)TB*z8TK6@PmMsGPWOkQX-w)l@C+4xgQIk`D1UiPbv73a!`?M=z3pL#F#NX~l|WhpO1YWpaOMArU@8g?OHH&KkLULfB@IBU+R6ay822w+swgLx?IpnezkUHISBu5iT-Ki`as0IO=GOjCpvC>S`|1klWR9F?I>gawJD-9Tb49Lp+Azy<_sxIbgEc~AW<t9sxM%%iO`JttMNxda8opju9<fuL6rVhh?^?;&yjV1=$Ph1|=z46=q;%Fl=X4E13=I;o{p_F_T!?puA0GQ#RE5l~rfPnNoidzNvKQiAf?9EnhpbVnjY=rtla=r0>dKcVSjfk5^(I`hJvXM8q)7BM$S^g1P_4$h;I=}FS-lH{PIu5Yt&dgCL;w>$;%HX_f{o1Hexj~@uX4ps(P88yU=f-+p$gW$G6v3uQPttIE@0c;+Upfe_bE{Nb;0GPuv0ge~hpbg+~9%%+R{Q#Jieoz7Scs}YkaJPG}^aMP*64}2*JMhmo$DAfCEm6CQ<pAnqJ3v?$^csM?fpJ-&-sS9`W4I|(4bw|~UVs9|f^->vR&85;iq~Z-e*~3e_OM_t{X6ezZ2d+75BhGUkt!vQCzJw*dFr33w3_z`tS30mLU<mL%QT`qC`sW>&uf2_QwuXNzjgz2PeiWty0Rt&Q69NR#iEkVGuP6HXy~3j*B~00zd(cx(m+`;Up|qUfTao;bDrEup`{7z#Wg!hsa`|h82mfq1!?ZD4C99?XCJi3H!SA0Isd?u_0n~g$zn(21RbCE|9ZUT8k*id%u$<f#jPG2XAGp>EB!$#hxG#06(@C|&B^tlsg^xhA&3E8Ul<npnGq05KSC&7Zt4=ywnh$CW~C7Cd|xmNzhAG^B}{8hv4XQ<*{Rnv0p4-KH++s{W@$~9rL;~&m=!oGE!$>KZIx16gakw~rd((ODwKcL{wSg*4t!3IfcXLFfmu5~uG2}qf9(qZDqy!5Oqu?eZlNNzyt?_vY99(^UrN=v7y2Pgz%_g4c4uu?2?gX_0lL^+B|i{rY&rly5dh!{z0AhPx?tf%mC4jYH39@sV7LMtgUA?)jW#B}4C41vQ}UdHOev+5QWES6qu$X50064s1|9-C0!IS>&8|MNN*JAMG0&Ra|Evv>KO22BKT1A8G@0p4T-WBoWzuThzN*apx6kfAQ-5<;WHb^n>26YGeK=J|f`rbeF)j1lzVEu-ySL^|sgaN}p3TQo<!W#<-JY3D9T_UJ_AJ?-H#^f=#2pEVc{>sn73L-Rl%;1k<|($%XS~i0j*ZZEb=)GTF4bz~&F}2q`0MStI<>xj=z8mh7N@$v<nmj*x!2$Q%^P!{HvS9gU!_myqPjK}79C7lR`bK-*4iuE?&jlcsUjgyyr?8R5@+MVWOOo?iy~rUUDid%Q>mn6CWCoQv(_}7do`aK|K2jNgFps&tF$EsFt9jQ1XDIKQ4=QYBZVR5uoY3iHyIOEv6*^5wtuQS;%9E_XaC9HxwU1c|Fh$D=IzM{v4t9wk-T%cETq;*r_!e)b9E@%Uhb=({=IkKA2)x+&Th@)cHdfO9{;zktj@4=cGFeO?(?ZtnNPQp9^=WWvn@24P9_3H2B%wUH}1^-X54jOY;8YV+ao_~H{$oBMKh1re^VPL>%Lwrbbfcnn!Zm#q{4y{g5{C=`U~l%{X|T3uIi$?d^VS>Lyd$eZp4XKH8~sS=S{l!+1ULZ&%5m>UTf;_s^3<<r{&I_x)0SS)#>$eJW(7BE81Y&Q?kR9#%$~vlooEEf&EPwVy+Z>#-9v^=5ui&?WR$xJ{wE}C4r(NQC%PFB9_FpsWczXE}mCdn9KT5Y&f0kQ&qgSU(D|l_6;8kj1|G!OjHpa=DkfDsH^6eol?rkd@`JlM1;;I*Lh-w&Dg+G#KphjxAw-R;U|<RtO*NFLq=J1?3FM&7v>T&h3+>gcFArVQtVnHg_Hsy4HT<TN{N){Qb?gp6DdkDr9znMF`JA{_mCrGB(M|lAGfi7$p-VL!XsVsEZ2wEnco^SYdhx@jtU|m6O#}ECoF}+1OJQbe#6rT0JTSJ7m%zWJF;Ut3c%xNE)W_jczs(_&i`ZHRGHh+5h_6Ykg=r>27`$?+}38r?_S2`-~N%4n^dYYstN0=ut>#ZF71NNk2}3L`w<_6DIQpRo&BxhwiNd5^|D))6Lq7)rjmI7s%3Vv^m^WH`yFSflAxu_`bsm+;>qIM_Sg3~Z(V(l`5k2=MB+q98BT?fQB5?<W;SfR?(4+u%aOweHdlq=s%bE@HB*)Stz!F6^w(zLgTe-;DK?twvff+!^|SYz4FHw2{!myE)&(!97fju3d`;|J_9}B-z2`P(WxL(_+Z(1w@>pD*iHgHs7u#*)M7`#Xnty15z=o951Q|@1&657Zu`VvF;{LYTw7a)cb+biG5I>#^E8^;WD5{IkTwb%CeC*wPd_SE(fBrUrfkaVVo2tsxzxZkM*7RmgGgtcz_^2>)PYWV85)yDTns>xb-d|K_`n}BBuZ!Or%CbunosY*NgQCJDR_$=w_D}t`y?dP-4j2Sb9Ss|#AQ&hxWFZ<8Dj^|;l#r{$0;_a<lvqrj4u_ADP-SCeqk@t~wNq|uzT5AO+5N4$s>V_~_g1%(4k3`9rJ&~Bvct`N^<2%ijTq8RZ&6v7N`=JY)AwGRIwx$+@j2zXQvrt7rqfJM<aqqVR>pjU-;|gnmANo@Z!ihTl6bR~t?!-JcKwp23+q(m0%$MYi|x1lyC-gz9#|kC?>|J{@11ZHcU41Sp?Ut_*G+G>tTn$^(r7G}n8y57%sQ2AFYDGzl{g;1mxj6J{{Ll`xvi%uO-xiF74wwR`HgXP%Jo!CK`d-+t30LnH%&vu15O7=DkLN%AtWRd$wcy+eA$eU2H${H*5_`lS^2X4nO^wdcu)|1Je&w1>+_ik*pQA3hz+PVp@wU;#`9@hhsGZ6vYu+|D>5`>_lp#}cBB|Pex#6M6jQ)KLpwSsJdEsjAJEakt?|>_hSRBNjLg_gIv(=?BS{?1JjLW!m&N&K?=7c>kdxq8TqY8=5vy#eYPp?^ogpJGSrZkN#47V|kcEmZ<XjEa=F^F=D7e#kbxl4n?P67WmW#jE+H{#8m^|gnH>cWgHspKOum+cX+dUgfg%QmrNmN`G6RDR?IrJg&@s(R0fwSpwHlNJe-t0Xe&*xe(e?>NO^YUHdbSiG=*V>t6FDq48R5VyXpy;%RfN?*Tt@$}HdYb&wM%au@=knpdw04Z!kGUy7n+fn%tJ#+*IuR8HM*kk(n;_7@GAp$BUaA7BpS}5>>c8vl_sw_uz0KKjGgYy3^H=pT9n)Ep^L4+U6{p1A*4l}wiKoBU+uE=Hrz5BDa_eo>Yx$h*UbFT7d$-Y16Te>{@y<7K6W5!ke9mr~KY8AJVz#^QyG=el&F<w*Z;7A#-guvnIV7b(C<hHl9PYh=hXZ4`kff`H1cFZ)NyWp$Qp6CV0tfVZE1nh93L{f>t_$dsJ^%VsRZLi`S7iagv*AjDrn3~4xi%7?zuaW1iI3304k^z~;G~iOJ88ghwU8uEJyOMm`OLtO@JJtzg`vsN@bO5wpUh^WGt!mOAWEBxqH{@=G+j|E2?EkV@iJ$|4Uvollu;uJL7`aC)pt(hb;P!PyiL!u;oUBBCw^<n4VBv&67d^qr>2EfQ8WF&DMPy-GGk^oHuIv~ZL?4*6ss^1#Ax)u9!4IP2Z+(ggrj02K*d5)4MNjL1&EId4Jt5-3b7Ex$4JG3XlZqzs1XxUaIi2cG@*<rN;Ek*l+g#JD6Enr2MUy^VsUs-kB5C=%R_EhOdfcG5a58zq#Ar=a#*ND2v$K0<-t0bl%jcZ!IBRr763k!0ttCk81o1ji9C!%AVeY$qR|CrVmYaRE=-_@lhFjSh(L@W99du@3+#XqglL0RL=GSTCQKIyl|TgrWkiiUm;fS5<N<mZL5LniqtV0>GGGL8*C>F<!Z=DqLL3!Uf)EYD08T3B;JO@25ZJJ=0CO0zxI!Vsh8rNEloSdgnBW47i2~GBp&W3oiz8i{sh4sP5|vn>7%D0>F3yC`34{_62#)|x0`N>I;3R;G2IrcfacL$5k8`M$vCgNhGXVes)3N|0Bn?SpLWv|uA+_=WL?n!oNRTB4*^nX`$BZ%xhztk}07eJ^00M1d3|f0u<0Z%_ZI+2u^EU)QodYas;QFSC0n&}m*h(M3&=Qh~nzpiULY46<4TqBg6s*4ZfpXyD3C{{lOta{*5+gme`sa-iyw%K7hiBd^LD0~ZZON>CngC#H)zS0x2RQIaraG;o(O~_tp1)SXlf>n&ehq+S#6Cr}X&Q!XFP?gWm$_AUA-iieAplDISc4S;kTEsb-pozxgY_tUipn`2@Xal>2vMAAm-P1da19n5&4)bK{@5LezOMxagDPER^is_jV;21V;+Q%A&fT*Kf}@7Fk49LM8AHGIkOi+jVfzK43V9Arqgj*DQG%QVt|DTm@SZ1W7%~Ft%Ew4dZw0ENHG~Z3E?H=oyMn490slMQJir5_d^~+x>1M+U+{>I&6W>CSKnHMMX6D>djULNpncovLS@YFemhOlkwCpn=Xrv8I2w1bqj6PdByq{&zZkLLq%d%STdov{>4<x)Tj9_r_xHHV3TW)z_Ejnz-qC8UNE3qIZ?;+OMk*sHb=c&yB;JhL|v3Uf}Zz~&pVZMb&-4viZtp7i$<Tw=@)+{>j9C)%BLM^+4046O5stH-}CHUcLFZIW;eV<?ST&_J}YwrM0`X-NK%+`$rv{*ws*6EE))D<}l^R=sy(P4UJE5h*<Ki`+m;rQ5hvh1rKlZ0>)T?*2~U)4VXXxPcf$1QkpP%QGM;M<s4hQb8=$!(Bnm$WmM{z6Vcl_L{~qW>4u-Ob~9=Kr#ZD!&UFLLim<aUz@q#}~O8yY~vvQncu1%KPZ>htiwFa6fdWGzKP>*HmF!i;a4QU`kICR3t$@?(MYDYHVDyr+#-Jbq)P1fXS<du~e?xq+X#ZzHl4q4;oc8HJa967<idU2`55>6P!$PSTtZ6a+;wGH<rz@fHucCq-9OCRiB+I;vkzl>QC1@DZ43%F}?6ozEM8Z9(YR(l{4F)2SHzii<^>q%;1N7qLA;JZqkC6Dx~Xn<A-A+tI*$sOGzjT>}**~A;oMqEa(%|apE$^bI@9RI>ma-)Giln$i(?H*moXV!(XA7fdmlCr2RGlkGH#rScDs(qX0Oj?6Po>)#Rw=LA+BM&9m*kvB|YdMzq}0RT)}8!^{U>9465)#i+k`x*0a<2W)$;1sP94rbFa$@PO~q_AajUQIfYKHL(Dq7}6h&MdFeLI#<a$fwaTS4_&j2?Cf#xG0#1fUxEO(kp=jqZjoP?T~+DZi)aUVv_6AI4dfd!No@b+PzqKH8lEW@yT`2*gVvFLTvWv>{Tm6ag40u*#E|kag5Q*T!j9M+xLrDX1VDz-{wh}OTdB|V43A1gHkP%q<1NnL4d5swVK4&^Dv%105f^ppwsRV-{~2Uh<#bp{PZsfnyZ0Iq4+iDt?qOKEXCY&l;MLj@8K&0k?d6^AgS!<%4|HF5Ndbt)J<xc>pJ)vgc2iYl5Vc^vXC1wvpYw`@VJG(9;xT-WZWHkJw9Y-Azt0Nx3^VP35ErWaUzRX@xN9^Z(*SE)fYTO+6G^OpI0lO14k;;US^F~!JhwQU+M<WUk}I|0f?}W-c7<X_hMZN2$i*tTL+LyP^BI&4h;vBSwbZenw74Tc<4N!m!~%~YHb%teG7ZdQ0Ch{;<+SKlRAJ;H)duuBc^S4#B~%Q;wu%o<L5UqsW{GS8*UxqET7Ha*dfc=&27DkkuyTUSe$$t@4-G0`T%REkJXW#gFR;kZ_jb_KSfkonT<(U29MeLZ%E>kNfIN<R8K#%(K;l?TYUCpWqLqC_jF*}`I{@g=pFfVBF^?u6tgrwj&7Y60{d|S8_dTMd*dv$hn_Qi3N)K}gKCKQ<nRq7!*#CfkH0aRyx)n`iCaBi1pz@q;{SzNxm#43Qc1Qb^=4o!?zQ>Z>#6@G-2*n6T2p&Tn>HBsC@?t407>gUpnx5d$_siJbd7PP3P0c{3n&g4g=;&DAvPO@|d9rq;wJS<YA;g6PUXcI2=r08G!yE7b@ep9n`kZ=&A>0o#`SCs(P1D;Cb_`R9YN$nEHrKWOuY0|zkrrkH&uiUj|M{U<8!!O)ucg4u0`D2wWccH}jX@=|w*5*a3~YO2=#S~wuj7)Cj{gkQQgnkfm^lSUtMAr&D~-siDcStA*q^Bms!w{9S9gDyf!75~{|Y71ceBwLj)g#vqf10?6)*bS=5=~t=`kb}x5*d?kc_I)7G*BxvGt6eF>P-vDg~J+a0gECa}u<Kkg0Oi>4w=cYIHL-!$>vy$u2o?cVKofqX`a!XbMRsVws~%-Gb9)rn?o=0SaL;)K1W~DS%<CknVE02Oc4vF{)_fdh4g`{9YC;|LacKrMhK?$J?zssY#rjnyJEESn)RegyhHUox#2~Mxn|$g01;s0@FfJYaeirDx;nImP-t1<jaiH!~oI`7LJ~DaVE(S{Gz=zTH88M%Yl*;l*8CYR<XikxPG}rrCE+&&&`RCzHEcx622ZHRfJ4S`kH9!QvvMfvK7>ujNnU{t1g8uzzjr8;wu{SxdtH1@wOeK@h9LNm7&OCNGSJF%OaTE4UDqj>co9$hKmYVTn1b0+2}}W28YCHoA79^N0v-SYK_qNZ=m7Cy=R586t!`Wiuh$_XcSR{$gixqvjVFjvibq)LTr|fb`kxG1?E76r622zCdg<00of9Jv2{GF999{*-G^JyV3i`G_L3@MGPx(ok%Jt9<EuxIvD*q<mlB6<49+(V00tf%fO>r2h|vj7;@Y#Zp_^ibOcJ4NWa*V}p|$7$-!eCptd)z*3-%3hg%w(xUMBPaU=qoyD53%k^NiK?YoVxVQp$X9nUcXgRw8w`i%)NwX((pnOer)Q@R%rV9tZ#m(b?CiLWE`v<|FCZ7GC{`v|1k=3*UD2ar!6aJY0N*!cOdX?`n}n4{)z>T|Xxo_7~rU$>F_y1^+2px16ylGB#%Qm|p7^>@X%g1-Dq{4eTnKmHJdcEq;q{Y+VLW?0o(;uZ_iwWl&YAOBhKtB}KF&Hv}H}V2RTaCyCQEG3h=)E2QxL;{)KSZSjx!NenaEOyl%xdMJF@vRDGkq9_fLDh?zZf>swz2*4TUS7itEu~cf6)YbKC>971Icq`B#LO^mYjx;S0PS;C0Le``6K7gJ#Rd1xF;*tU%_&bI1yoGDc)W&REr@%YZ1zN9bw!)~?X9&l%#<Y?-sh50&hAN^dyVh&JC0ayiBFUammwSGMxzO4F_X<c(3;+Ov?Ji9;5fwuA70hk19N5~K^r<0KDQT#yn6?d2ipvHiOKh+%3sCm@*M=aO#Y%_iV3k4Zj%2nUn`Na*#F32B#-!Ejzg#0$+9ly=%+ERv{g~C~!@7XEBo3Iy2>~NOjvPg<BS1u6B5UWOe#SPNUmxWcpDOv$N8`<q82&`wWl&MysEo`C;FG;sF@k_XoK@J19OqYa%lU?3QiE`hm-C`3(ahvCRs3JylrT(Vab&YZIeOx#azY-&*7=3=GAkRYYS6FB6J$HZK|V~03DU+&t|UAsu2btwoM#kh9}>Wz7Ha-$-jC6gG|DwGIOD-yc1*?$KJG3+B7ncj?uEHm<)eaTi-dm5I#QzH3+O|yFZ6#gTDQGIH4Y&Fj_26<@~%r4dKSW^I>U7~MvHrGkv&;PTKR2;Fayn{E$FZ2^KQKCgsdz8&eo->cLWCjFz#P+35*vFxyoml+#mHXlXUF408OPe;2xZb^n~)F3SqXWtB%W)((Pu)<-b;4U|Q%;?h`B<60-1)APH^vj2y~2uIV6LCWxr@ZfMOoDNR%uAN{%w!g3Ezx#F9X%)kYg2jM-+0d~&V8+bK!I%DFWa_K|}x|vhJB&rG>4L7$4;GVM^$s+XcY!j<#0YAWqV;lKaqj4OR7nCGqpMj}6S+Sqahn?TPt{L&&>sTlm?wNK_s0Mdfc;VA=0xu)rszo}WLk?;5l>F@_B7RF0eFRLH5~y7>B^b<|M!ocatNs9>MO{E(ddJoRFgy>YRvX~XnW}s;vRXbXtZnbHouv5`<4OdNgiJ;PqZh>6PeR8vf|m)b?fZc?2O@d4%)kw;Ot9$T2iYdV*)jD*6|?)To1IFH%8_{Kbyw3;L#MxjY0;OTE)EobZtS3am4t!D&ly{=F>hI9`viFf4fzaJ)ynM{_3Igm21CraQ?su)Uj%_qCw^s~+n@f*33>Jt)uC_5Ttj4F1f=?GDYA?E|JfKh1t(4PeC3J`z<N!-jY?t~<rz8=L`!~+LW2UP>7#XuQfkeA{$`f~Wa3C2=r^w<%}r0n9=RvpN>gLuPY?#hK6`W@Pme>w!4y@Gl{T2L-0+zt9skp?$Sx<M{_{7#0f3?xTilqXp3Pyjb&Hj{%3~JA@-K4fhS=KOAzKtb7}5^wk#VstaX{kVvLN&}1$D@ZcbkG@sjjaZp%$?1^lIQ2!Hq-y<guI}0f91impgcK`Z+-p^vi2aBbm!W(S{)lCl>6T6cmmUe8`B5P4lvvCe%`;xEgKQR>g&}6ei$JAgxM$E&4VT!Pb?neyg_c*%P?im)3Mad}@%8jxkyT*za95P&ehgRzW>&bpT?Hs^s|ty0lkAE_oZ9GnqGkS`w5<b{r=ogw~Z`BmWf)`A#6hk&d6p=VX*58d!0*G!*J>co&q7h^Q42l~=@EB^(<u2s1|@<n3@<uYN}tBca7Z4sbO=J4T>j+!pV7{ttmlxgb`vP78w5rNFL$E0=<XS%4uWBE*b>VG<Vlaha6w#AOZ0JPvPZD3xsyG|X^>0OJ|i`m)q|v|CyF`Wr9tCL(LyBnyd59_tMc1*b3FptcZHGB@syZkgKX37)-YHBqe*{@@^21E_TdeGI5&xGtRX#j0gPB%8~9C!Dm3T`FVLW(`|b??_E<8T0S45{<)%o<WW9anfcYS3o4|6wrW?_zR(l){lO3U`dt@g_=VhEF*}s_&agL7adi9->moAkXdtFhtSV=!G^lAinPSfLw+B-5Hd?n<Kbz<|AJf@3$~)S#oqfFu2MD&_@BoyT7s%V=%>Lsa_Te%KTbN8^q0G(`f`6A`bP!42-*l^Kl!?fd1T-XU;4VFb*RsFK%pezy}L_?s3#5HyxR5?2dd9LBX+_uUluGrFCPjFaPF==8~fKS9rNacLz11(IH0*(Zcw!e@7CIJ9}Krz9{s`}ltfPjrsvU2#=s-@8IanLcah}N{`F4ZMSn5!^A;%5BttIoQ0T-d{b_$s>*}cufhJNu?j4CfdQCE{!kb(!zCBw6XZR1b#-t-|UKTc;(o9kMoqB=Jrb@(<3}8e^q{{{L<?+L6`ve3QTE`29?5KgK#Ma<A)Ul**rsk6k|4Uv21{uBdXP7<jt0UNXf&sR{#!?Fi6eMWiV3^mcSyqU39N`w4B#h^QP_2>X!AfQp6ZQejZx?%8HEj;<VJ*)6DmE5b^ohXd@c=dmZx0%-%LtX;5*fducClctd_Es>S^YuC;Mi$HdBg&2>ntIVTd&QC468xALV@rvZEn^D`(dPgU`P;7x>j^fnrCXzjRAYXUgz;V4<z^E_KDe8iXOvs_x8mjC;o6)4DJywX_sA|WD2$@5s~R3lGmlBoT?52w!@!P^=+0_s2Fy8(zzd<^z3}QZF^!_Y>oV3S`@3d<OChAACBuoj1I+JwdG(6!>Z!@M1wtgTEBT9Eeo;Hax6Aiu`ueGu;56%@W5i^M|>qeqfSc5gKw|1ei0_$g*-WHuEOB_WI}yL7{Z7?41W5b-hepHmOLCx=}ag&G2Tv)xXBsH7L-C(wkA#~gKvG5+C|&Y!q5WcR0#KP*ErPq%n1Ux3u?mvF)4~F20(e8-VpxaY^ylh7A?GePqL$Q3DCXh!ZJGV9Y`w7JKPgS{9&i9Rf=J?4)C_)8Q^-{M@m4y&dx$FP@@oBKi((f<xiW>R5@0g(vkH93Uv)Zp>e&@bW|R)@D3-mkS{d95=ui@dgr=Ej7;5Mssf*isdW6SsjyQRxOc8^_RR!TC&k~qo>;iSawEL4S#X(f=qZ}RxOc)KL<VSS+M=1n?747{6ODYeJH^%TO{K`58ueP924K;v6@qGb%;B1uYqyT7bcd;OxvA-1`l4R!Ke^X|{!5ge+0wx*P11wPrl<*Jsd;yTuiavHyaikXsLTwp?jg2jAG^D^)b11v6!CD+cQEC8gcT=%YwL*Rh($30xsxk?fS{b11ID3`{(}jU_>i8|#;WYBNc{e=s}=YP8D~vD+Ekho(jgAEDrqgVO2&+T=eU|oa+L-2_oKLwuX+wd(o<|)`rIs(-=v42=+ZMlO=xjahU(|0lT3hT)ARbZ4~Nlu1l1}_Mb(p@+{DfFOF``q-WM-Bz-a7E!$UbOwPKMXqzbMGLcOSb3Ry6o;i2S3!<|8YihqMGP?>J`U)I^7bM2UJLRvm`=dQ6KL+6a}+Ycyrf0(kb#9x|HnH;Lc5XPZabg&17tvfXBfo^XXF|Uvcu^?Z0i51ZtMkC{#z={<REwu|+f-)qi_!(m2Nu5wgknUw5MsaIC_LGTlKhqNaO>4(b0~QT>|I{5j*UhW;sxfpuEX;6U`vxq34G-(FhG+3;(9yl#rrR3cjQ07WJvt7~mF-7SCW%(mqt8iP0zlcOt?X3D2%*-$akQ1qt4che7+hb}!OEYCY*VCO^GdK#RBPY0Z^bdk4kD^WgQ`VQ&!!R=2@0T_rbQt!rsp`7SB>qZjuc$cadjB95RBflY$mAEde|X)YJuiM`t0%$;l=U*6|@E>19gRrX06AbS+Rd6*?{DWcgYNJxf<F=RaGuO=D2Zo6}CyvWlPtN@|Q?wH+PzrqJZFs<H^}4<=sg&W~G0Vj-(h5x!p61M84eKVv~wMTX893e?LluJDpD5wkO1CqHZ#nW2bd*l2le4;b_2bw8zvfWdtU}X2uPF{w1QvMOQK^-vIHDpFQ9cTZ_?l6L!Zes+nxyZD|pO|MKA9#Gp|m!QkY0#-G=hfq%Ti*~v&0HoB8xVtYX5`%`~fa&UEfh5ZYVPBe-smu!U-knV^{<6$QRv%-YZ$zv;i`eISZS&V_(OpV#ZWlFe%Xu?{&Y|Pd3ue->KZ3sjlOddxyRgXBF%#TbXO)0)JXwQ&aS&TqXc84*MeWoUfKQSszg0M89I((bsBZGt7##VO}lgQi;t>b{Pv{g&js&EmIo;77iowq-?a@+FD=3`2j0AiBklca+FOqr2XER41uO%o1Kkg~JF-jDtCVh<jTOaqwT1M2wyiwgkIfQcwkd-zIkkdDX;m2Y1NG`g@C1{7M{gA$s5w?))1Z+UiR-4}1eF+#|`Ut%IZblb|98i{wp)(cYlY*LOwa%Nz?m&hmnXjp@T14<qE7m<62Z%oNH&^cUZwIVfeJJ*k3<x#^1sy?Vpk)t%H>J~*9XO~NNq_R&`fyl{5n`^KZ#|dU4#wcfz_E2E$4~_0&jsHS;c9G>w;S1Q@0GCTcSvGB2H4`iw{?TyBK=^JTz8?x_JkV~myUa=o<wOVUpyD4{cCYA~P=rDuq$mq5@42YBbn7_@VKuQ6iadMg#x4ec6+&MN2J9HaTAAO~6a|hDWqj^AhcCTjMVc!0jKn^y+#6dqB@QKSMX4{Xdiv?Hh2Q&+z7Y}H4HOA$J$hlu5$066!&pSl;h59q+1yvero5C7!Na{s$-RvG!Gr(IhwX#W9DkyzQl$kzQ<y;VK<EVI*BZXs`zQVYS{0;}@fhEs06af}B%QoYle-(k&@JF;Np?sFw7`fzGrOP*5~3i;e>0&yQ^A!2ql>q>f{bH(9c4rGwUjBsv&ze{j7QMksAS%4SrLQIE*m#sm(qNnqk-&(!9Jq~B&%uBB&ctwLZU2j$D&hvmCY-iRlPXuCsw+dPsTLU78Y!<0q<UGHd!{9jZq}n`_fPL{ZpCq&jEVU6=E=k4BZ;aJY@~Bo`dlC<-JU(E{U8tXb5yU&5O3`0!c`;tbTOTI2)zWFNQ2j&a#N3E0Cch+5YFdQ`jn&1HFegglO(WCwD<%jLH|coOwsAAWD{(VAB+lq%;mC<rIY@D7`eZ3*sEPl@H*{f5&_uqHj|cJ^R;{8~4l#$b)4sR<ZId(%+@ILN=?kMhDH%cZki`cDg$P$^~B2?Fohe`QuPmf1AoQy^aS8p`iiVl)q&SA%fq$FVj<n%!mWGmA3<)#}!-c?|`o^8CU50qj6p+oQ4d;ig&qECZsC@vbI_J4pWrv8Sw=(18-ZDHKUuCcet;61x|PaFLsj0lg7{#Y8oShI@;URM0w`5Rs6(W&ue%D;~2OG7LDh9n$R<=GTW=ghSnA8)pdw>gx2U8g5q9{p$vDOaW6f6alHEIT~r&R!G!t>h@+sZ{$N3%&9L)$uY$rs>7n`Ywo+>576D}n4fF<Hzw|IyL^n3lP9w&dO1X?A^=vCcc~rhh%#%aTi;v~Lpx1D#+Ld9DCqw4O8*ECoH`(<p)=1cn(WsHSvFrQ4^ngt2%FSDH=Cj6&Bdv;ejfHHZp7iBaAi2E07N(~?EPs)Cse={oj;Os2J6mplx}*MO{xZm_rfG%aY~WV?2i6N7`tRc%zJTba+6-7&IfZ};m(a@sl?B~><-yr|1|D--_*vaYJ~=Ij>IUz(=xl?kzM9+iM|FV1J#?#A+t7{&y>5-VE2<iXhQAZTXiNSSKdt@yraYb;re|_Eek)^-u4S<QaML3CvBl@{4GU{S9pSUhGzofDW}`m$aa)g!E4b4iKjAv3I+J}HplnN&G=ECme3CLOWp1h#%P;n6WEPun@LeRb!k$_I3a(mh0--F?>k@1cGLAFcN2;swO_s@uml>Du<}^-3Zv8hcmR>jVf^OWbmzmmxI73>tOkpb~*BSLvuPfY${Q|fiJ6OnaZ@faO0U&$82#Z2@%|)4bu?zHfh3oPSk@8Plw#1{na4$35z^qNJq}_X?K+*onDnMr#Zd~It9SQ{B!)~L~f^KKkk5`Ls-KWx$>KItaKwtelVymKPk4@bc`;2RqrNmk+m4enIun)lciX=h9*3=d2g|8%`Q>KR~OGyr(!P+nBfEk;=H;;jlQ^vscf#m$<<%(@n-;GUY;jY{W*#DNPpvG*MQ1TUaDo)M^gi?S+<?@E~)G8q9<%b!jD99@Ss|b94DTU@B5BrREcDh#T+Pc7qPF1qGTa8wpR8&jKLl3bA_`!aXi9#C&7dAC8No8Nv()TkV)^2h!rL&nR{;zz^3LPte0|8(yL~4;Y<clJq*`zCSz8;T2fZcJNkb!d$d!$<{A>Bm36A1RaU#?iz7m^a}_`(&esR)D*f8epMo;yGQ!W&~M00hK^epR<Aoc1^?vjM~cKGLeTI*eR3*2_z59$mq(a(P=q-I`)+s};3H)h%zKChJ6g3aJ+)Y4dF3ii~U;F)!9L0B&>r++uuvUoLItGO37!b^%z22$FJ*T|h%GBGv#z$RbMUJ_?nNBhKohUs7DAA*6-yY0q^xRKo;b?Eq~<RSy>IiUdC}X{g%8rO9by9Ju%v37yRohZoCv;#8H5z$v2YhEDOk&^|Sm7VMR`4|duL={?$6HeVb1IP8eb#fbWA`iN2{p9xcvL)B~BUp|kV!7zU(>OZ0$xF^3!v<A)aJ0&HgL0f^&mp)<-&A93ah&Cig%yK;z;`~F5A+f>vRb6xE6_&9KIl!_YQd;F)c(AZ1mcZ78*Z%3()@>IL@3)-afk;LS^^2MGdxV8H7HT^cW0C-K%TAmOykvmA5(nu3NstTgg1vU(0P<rVyfBzzr3(XU87mn<=e>zvpp-H`<+H&92RhX{Abo&s_h&E4vP?QDMLr)us#bArCPr1g-q*v8OWa8?U_{HUz%AL*P~w@zYb#BH=RQ{XdD5&!Rb9nSTF?Av4Q@Uk@G9Lh`{=|sneEPx*ZaQfAB`O8v$M=jt78NstKDVB0%c&+;!FtTiR&d{D*Newxus8*Ic!(<+JOI_^-X_1had~fOd-Qrb?>rpf&8jUEcp2z04Xl5SS4gq9eIaE&ZUveft%=-X-!eXR1qwS`V+w$5-PgpFriFJ+HIwPxCmebCuhkH+dd-)A2eK`{HzB{T;d9nBKuiMK@7j9T|^gd?bLb=(Yz@P^%2xp<@w(?gzcYEnz<6KxCE^hFum))MPhGK@g<I;$707dS<yQ|PAo%8>b=F-#TGxUFc>?;z$si6nu0SA3;~RjQR~cioWsL{En)ts+%tN%b<=}VUJo98p??(HQ~bI+Tyh-lPC>qHW4FoBOtH_K>p1-v)aqSs-@!6?cM$CrT7Z?~5|kl#Gz-2P<4&a?sLa=D;QTh~%^%cQ``F9u(V}wILH~FyLwp_~?n%9X`lP3m#|cSOe^k6G=<wI`n&!p(n#Z|I6p*36X5h`2@|-0qhyLQgGkAWgalM7NYxL@r8GJVH&*u0SJD8^A?m*tW<21wPXeI8hDgspJ{FPuT#K-KJkAU{Z1;6+Z;S#}>iT9m&l+mkqr3`X3k38-$^^mK4&(#GT>y!cCdEVC9GMyD9y0>QE=v`&12uW~qm^wPTPDG|!AUK=5{UGM<nCyG0xn^CJarcwwAH8?DoE;F&_0D~+AvvKxx_N}se7%Ksw}R3k?DVNcZ*0>E#v!joaGAkYD0Vo#@;A`F%?-m9ufXNk`Ce#D`6J!?vy)<QhnL4n0)Dc3=0-R+R{-zZ&H8G%ynaqjhONE8!_BP45?!x2`zD5hOPsq?5Q{-Bjs!^b2Fvr%#oVizi>obx_B=+2F}H84vca>N@4`n^7y~24s_S8*tjAeQitYZ1zGPD2B}fc%{&C;KVS)5n{LNxTuG_dnpEhC9ap_bXu8D8JXP(+f#ZpSS2QHc0O`uCM@)l=qQ=bYi(GLkVGil<NNWWunZ5L}zirKHXyW~Sw_!PO#JKwfUHOSg4VB8DT<j@MgV<p9cG47i2k_M}LS||-;)gM($Jg`A@?({p@pj(4c7E8TRI<j<aPS_wm+zVDWV(!}nRh;6m9|HBujO&4v7L|derCt-{T5Ac+c4Uep7;cPYlr3WF6xZ0@<@vVW0`5?EjkH^mpd3MuQ;aziJBs(lqHJu==dh36Nub?=R`z67pr))ijgZjtgA3vI3>P@7{Q_C|<BfWp>!w2AiV0!{@bx8a)+i^?74mG&3&a(cvmuRji#PAw!zzg~F_WWToKF1pbGDWqZq_~|Y5k|Ml0FsE<)@<*Z9Gbs2%DJb#QQBq>Uxm|lDKhD8GCN+Qd*}fI&;{Dc~#aiCmOgGz+zERf@t|WMpNjqI0O4@8;H_^>^R0Xwu&MW<?&DK#B0uGf(~op8Ek<7ic%m644@_HX-mSDfE@rhCy4-w0FeOI)#3I@>jv%1H1t*JOO#Ra4W7*DH}!5s-Vq|dkX&MLEkWsJ>Wal}dxdaNxQzE<=ye#rE13?Gk3&_otZvAZR}S+FC-aM5M4hRIuybPFXU)8D>r~Fnl;mHy#|Jjd(8kg9gi%iobrUfDnCJvb+lbpTpwd>4(75Ob$|V{O^4i!48A<!X3I(;%xJky%mzM1XUTPga>!C%Kf^#pbC<VEv#TALly?bGh_Z=0aMHcxhm8#M(uhg|gVwVzPn3$62+mMnr`Ct%5ejL#qH4R&`V9?#;Cf|8$H;k^YY5U;$_f@<k!|S9fUcdi>KMpV;PBl$>7(f1fyo#?sq2YTpP8qFX`<cdK2z{X30dA<(I9UyWIu;JaCO9?!j6<oov(1D=xx<76ZvRCcP(sm9W+IE=;~@|}{t)P4b<p8#CN>+2*MiuiRztmsAR>Y=V+bw|W(W4?9r<9U4iPaxe1xC47YAyqEB8`t<tT8c>k1?4@(Ll1uNd!mr(G<(1;aGLE$@|iqC?~G@bXVm_@D>Z!M_BHl(#Ekc-evW8WDojtWr_UCZ1(RHkoiQL4=G%*0M`9h^yHTw5$t0Q<@BNDN4Pygb?2Gg}?@&Kj#VmCP73QFAVOGR+gt19un^>5rIRc!LC;VWbsfqpk*Z=g)*7of)Q)+{N*8tEy4(i)d3;~L9&5@K6M1*89tENWh+NwrkV_rHY~#O#|Wf!d*#)5+MI3-7#buThq|b9YHFPagVG3KkYPBJ1VxJ4qyxhcQ)2KCl0;@mWJKh`q%e#De;f-`4XB1^kivZlNk6;VT*RVrE=sZ|So2MQU3Ow9j%<4&9mughFY%S;VaTw$nxs?WM(z-3aDu>Sev<}C$wkU#TNAdglH9y){QN5m$I{!}SOTILb#k$+$}lPLh}j1M1!@T^J+D!~@Ve<`;Ig?jaQ_W85k7$438uJJ)jqN!12^<7j}VB1vqV=ABwRnKOdo)d5gi4>=;<^-r78dZrj<hS{J(#8MkjKJgTJcEDGdtCl6ln!e`PNE8z@<nvez;XIpXVI-N&=;*NfL04~hs)#ZHw1udJk4+>`$(NyJL%GVaB#ZzAW(KUb&^Ba2i%27e%hXbxmvdw-NhiLjICl4b(d{ev7G16QOi1T}SiISUWGH2wE!?RcMV<9A9HIT?-Hzpzukj}IOFbQ2mrrL!r$HdmtKm>J_^u7C2314hgl!;!9qTI!2u&ai=N#~N$-0>7i2FZqq+;M&oK!1dS`y$oD8DR_az7QWhEsUyE>@jttIY3zKqQaQ67?Vws~tKFr|;Tc%w8~Oe&lF<ski@QLs9RhO(_8Z{P@?sbA_|xfR|49xTPyB_e5{)_~glyEe{Os^+DkBft`;t?oUY@)XAYpSz<%_qK8D+#JtoR=IXUFHCu<Kn#z|oMKAjr8S(MUs8z<OT6ZFx8dAww!`1PNac;%Wu2gLoc3|6jmB49s41@cK~vjG!ufX%u2vB2*z96DFShv&s)tKP{mftl7~U;Ijm>j#d6h=$!STDx^)wfFyvLiflv#=%^*|W~;^H+YAh+&%2GbAS~d6<g~9VM9p9Iz6J2xl_kQ`GJ<CPT6StrBxb*F4UHJ0{OO*w5nI9nrPStYutgtwjE;j(ItY}W+wOI5r$fACGwl~Nt%$PX7tV(|=sT3-%otnI86nA|Dm#Bt#lH^+B$Ny^19JmlBPSnYLCjnD7T;wUCL)F;ZcM1{$78CsHKUU0<L<HE33ym|fIBoBXneevl41rHOD^YMNe#%sS7S`5xn)M=^q<=Uh?sdGL4KN|=)?|1FBe|2!n&!$UG9IXEyz=|ZmkB@WGkUl$;TY0v4b-yybbfms0E#VLj@_tH8og3=Z*4@xeaS!ecTs=OW7O#D&Nlf{X?#XIwj!Bxydcm$Pzpe7%oW0@R^1->vQqD{gnhjilI{AW3${jP}ZC}4-v{SD5VGosZ7q(sef90z`Wy6Au0Qqyh?N$g5b89w1}*PKoH_57|pmCCWtXMrgoB+q*|QDgoN8C+ZRo5pJy2gIJn{2uE&rDtCuK$kI;w00TL2RVj8x{?|n9}Q)WsRB}te7fM^Y&8Ks0;FDaliiA7XdHeWV*X!7vK%+H1+K^6<l6f}e~hW14KrTqohk<$Fah&|Mz%8om9`2n0qWR--~5GHdI)R9vBHI<I)CpCMJ+lb1WA{OpeH~<(NoSfz2rZ-5Z+baxBR)PLYd%M=7g%}mk57SZ54x8ly8)mx38UeEl;?}Fjpy1GXC)OqmwgE|8hUoN<SQQTqzYGC=ANm#%^aT`gh$j&PrG$t*<(h{$^!ozW*gv0L{)1-hKk+v4KiT#7f3sPiK$T>;DjXdly_k!Fs%6A@BZH^e)!7Le!0Oi^y8jf9v+EJhc%K(RRM10y6ne@dqQ@ouiYVhU&JNMDTmuPW+oF}&Z%w)ITSvLxx7RB4&Hqd0+hhtU4D*cepB)Dd>M5ujoLw*4pk3I(()g+@seL~ItfvgO9`K8~-URjVdhPzNbi{q=joT-nf3?p)l{MMtwjP$Y2pggz(;Z6|oir;W72fs>`FQVL2!~URJmt04-jvoz66&n;nN3+YEtk^_PH`jO24&LjmTwORyn?oZ(o2}F9di!-2rgYpPe>mwy~|JdSU-<Mmi3GlcD7$TpW%31oc#K9tK52QCM3KK*)Kw#D}*7o2p0(w!1m%86PRd&J=5qyyGD(Lpsd}8zMW|}ta=k~!39jOcm)XZ_nExP^MC(kZ(5ie!k>X%dfP!Ni$@F<UvSsfdJT-aOaFn3!rhO~Uc=aJmVt9a8ml%Dut@Qcb9Wlr)7r!*C?lZ<Ja#9XmlA-$B4x1ujQZ84Pj7;OpE~tO1k3X9mzkrxJ9Nv+SOwryDRvxlip_~Q_tt?xRW!pkZunc*6Drw?1b|SvydhdLyqN&fDO5%L_pXs4!d_jK(Z<>@o;btGtDO5z8H7U?h5jTAH$YJIiEXNS4YqeI99^>j#UoV3E7w_?@T~;Zq!W@%d70jM*RXPLGFh}ob<WcAlZOK+KWt(3IQe8Hh_e4ZpmI3eqkn%_73h}FVI)n}<vPOfRzT?stg3NB2u0`((7q#UdNRmvqx2BBKulnW>G!)xc=rChc1&O41lG3W9f~h0+oOhO0Uwpb*)Gaq-iNSQ2C5+Y_8_=D6P=SsqtVL3m&tW<Z4%4PwW0hrNdo&Kf_(_G;TH3g#F=l^homkc(uIcn6v8(Fpq6`LUHIFIKJ|U4l;+n(P54g=k|6saMm}dnQotcxBTJrr9TbXcr4^MqAh6jW#$7+eA^ND-3{qfEn>DBJ04BKtP-p%;j`R|*AjPM-X}bYDo#!0K@C@4cyCFMh=j;pHK9+lU>lK}Vt({#r=ZBoty9ceW4ZvEQU(W=3t=p8bZn5@GuTYq|;;eb|FqX5QeiFhq2D}^%?4&~C*=vy4QFSG+yJZG<4QC=b?I;`R1Y2v?O)mY~2u%$+L0`L%5ueiKS;rbXT2?ayy^&A!1@4ln={s>lK$j9H$uHLZGZRAS^i8)=t7`C7<^KeDc*F-sOM8Mm6AA*!+-g#W(c54O$*Re><seBUqgDKNYZsxEk;iFZXB#N<cy$tU_o@%+Q4D1Y^KP-E;oEqubW24uW3X8<%#YGyD7AvYjHzpEdyE7r1Gi6w70z>qqa3`)?Y_tCmK`m5%59fMae8p4H6k3xNOw?<1!+US1m&@PnzGT+Kwe0_^309HzvFB4czt>2dPZ8a;bql++yQjqU|9~(F6A}_LQQd`b5vezK2SA`1##|+IyT+jMZ?Q41p!jIiazDb5vKjM=TT+hr%q<n;sFPBCC=*iCcDwPJEd%8u3tVH#I!t_cgt#TyAVv&Usf%(KSJNoI5%mJy`l9|gG<90@|P&?-s(PO-Jh=2s`nyWtA%T;)E5#65xzR_B74ub@+dGLPBE@`h*NnkAkRv$Z%D$DqG*@4aUIDIb%cT8wh{%y4a5`G{48OWbEAp%^FW`MMjz|=ohUqp8#Ve8zb9b?eCQm1Iy4zdegTC0Jy>?n+pKl>%5Im})G;iwc||J$OGsLe!+VHEj?;A@o-sYLlg@Nrm9$#fnE+??1`+%gH*6O!B{Op^&+3}rA`<l8hNB(K^l)?N2zRRJ8<XhTwO|l9h5Azq<ZAJgt*?O?B4i$FR3l2wR|TFP7{(t><0G`@6{mzEX(mnRg->e7&Uuc}m6N7D9Fd?$)1Eqpju}YnF2NK|18Nm_)wT?kt0?hr2{9+6@5aRHW9bY!N?T6ky~{Zc`ipA}xYvKs;8Spi0+NgeH=NTlLF>co<xRGGk|XB9Xf_b)loMwCeai9osLci<5V<UkrUWqn@{EaA!NC_b5i?fd{QJ@@Ox=1Y(;T`;GzyCKPYOd$Y(%-X>76j^jGYaWvhCJ|r|-CP(j>`jTAIpJiI@ThWJ;AL(P%xwvRzZ{ETcsWLK=OVY1_dSEP5`!>l;aym<dTzMnHCcER5X{qepWpB-i*pTutm1VLlVg2TvC0?E(n|z|5jrek*X&S=#5KZV5XqvX~8sJ57qhe(sCT=cY^6{O$}o>C#oLmSTjpMb%g{NYmzS$8w|~1_n~2n=5l<b^B$}8gfE;V>Ni!@=C$m1Qy@U4M!!W<)Zq~URF>vQAbEgU70?%*!+lugX&E9%&G5<E6?Ue8HL2J;YLHp%3k~Y9v;zJH{yusjI1Vw*JL9Ezj}!T|IWb&(6zyGJeT)g3M-IMI)v*Ao3DI7ICW-?5dv<t=jq4xjnln?hQxWLL0~U(0IIT;Qzm_xHI@vQwy-VCs*&K`tMSsqmJ6*QxHdJGGudTQS<ijV16a7RCYU%b3Yo-wBuUIKKm>irt7So?FIH8E6^Z02wJ{_PiN81Fi_p|CCPLTENS+%{2%5%yUYSnMw;HV|7e8MdA-p*BA8ZP&^q<6l%HS?Bkjb&l{$=vFji|pIj}-RIX_i7<x7h#L#@y%<)Hp6`p&KcW2tl(k$uNvsOZx@tZmL`WlMbMVr}}!-MbQ)H-@|HsVh%HqjoGeo%z-tTMrx$|mI|#;=kVBaCJaK?E2*e<KAJ18tC#QC(i9V4fR<aJOOTDnt{qCQH=EMOzp3UcZuTYxJ`iB(BWviSvB231G-RZ<5xZPqxx6T}=v_24uoo+Hr50us5zf0n7<Z)*EqnI`(xW-IpZ?(30H=qB^B`Vf;WY>cjI}&<Dp2u4T;cD_mG=<rRRD0B+&6TdxhD<PdV~(v!iE1q2#5^`JlAF_C@Fo_)HjhOyeX_+B<v2%YtMsp_U8Dr^sampVE|66K~<}vmrFybHk3;MXEa}50AB!H098y})Hl}l4Q~WP09g717w(46Mn#yvK|&j)aG`#lF~|l``imG5m0Zv;!$9((wbw580hA)^V(id0I4q22%jB~#i3p|}$OD&(;Q6sxLlAq=GD@9$m<C25@ma+WBA$g{6WvgR6Q8ak9$}Or5QoObg%v`O5<OTWK`B1b5X#^{91*Bd7jG&HZjeC&-LFL^EFmspYg+@MDheMV#aRvp*+vm;Mu!O}rPqEo5#osnUwz65zLqfod*KCKWeH1gG1lRnVH2u61cUIy_X_Ur%C{_pIu1!Q%!fZzj@xJM8K_1CwhxR-hGoKg7lDeH#1~f4$q@S;$g!Vl6vh#|=PxO_O@_2Aa3Kf@llw9a4GcO=*kS?PtidF`xIFgx<5ma;2gbQMCkkhd3DS+G0wv>i({TELxw6?_G<aeIBmT_Ch1r4OVF;S~o$v{ix#EM!gDo)<4FV7+PK@XCQD!?tuwULn@QOD=ke6f_JJuV6-KY{ADQ^NP0tDqql%|qgQfpGkU<pRpI5Q?yl61_#xUHq?%!?t_ix=QvuDhvl3A?2xPW51lVDlLP_=$_HC}2W8X{v6ye#LWs?iokx?)6I>>*%UKOQ*~N1T*RtVD;Y3Z~`D%)GbeGoKRMQaAqMUi*f^>{LJNWkI=Y}^hu|qe|qEst6wGx59=ZRqUgOmkU>}70IPNTeZlv@hun#}=8$Ormc@<TO>%4Dc`Ol29osLQ#217Wo(p$shfY9a7dp*TR(&ND`u$e(nwNzF0fGK<Laony&ydM<31m@Vr~tA@tCsEwfZBkqrXMOy<)1SnJI$I0!(G!Wqy(@hq_!eXRnu22;APKOgO!?XY{qRuQ}0+nh<#($?SHI<Hd!fU7Y+($SdG+ABbZ*SC>V!NE7i-zfoo6dU`x+q1S2t4+eh63w1%G>L@AH7c(<lE7jx2($65c0xN@<+Fq5lI7{k%r66;f$eRHB!-}iwP?VB4GbL^Q**ekJS^Eg{%=ptFtf8%7kJf7O+<Wj+QPLNW-8`gbq=l_D{6y~>xXwS7m()d04zkVk$Cf#(B+l<_zcukGH<++TdR9nnWe-HaTD^I&@d&H~@J*6>Y_~TubOZ39@5O-l5IwHOk{REmD_%#DyiRkFnXVK}nK;pYrb?7=ZSSda~jcx7J-;v-bt<QkuVmD<lC(jrI(Mw7K%b8@H!le0X(e5lIFtYSsuq1kvu`$)4h8CY$oWo^Bd5JEh&>A42bd^q_B<@UrW)wuSLBi4b;%&IS;xkv`jKyMn&Z<c7|Nmiz5_>f>7o2Rf+fp7kz+Ui?JkJk#<WaU<^ve6E=g#pcVOwxx-;yodOi91l<h=42(BmLNYYUO(Hl>EO*4`Ajgx}(NI2U;{gYYGnZD-+7OvI3iK&OeD+`8aE7+5;&d~5B<ETY-&%D1+lQB>0wfh4c%RpXEwuorp&)~(R2SjeoT?4kU#JdR5yD1h%6<RB?H_E4==y?28DR8iT3TuArlhyDwM(33jPkqXAu#-(~*Vti&FxNJ<U&4~<vB@I-T@;pYo&SJ)$5v=80BI_95YkUu=DajI#4qVh&y=x9-8d*%nx*$<<^i7YA52JoKgZ|ibA2_kI8eqbqz6H}8O4y?r=(lk>eom?JyQuj&#-7XDn-bao1}(&I^y}*gB07c611%nIf{EccaU;ww(P>bn0&@R*EOn^epH`YUY2$_A=r;0}hE*7WZ*AaB#rdKc?#cp7*=uNJb!1JDUs=TBp6S9AggLxw9R(Yl-PZdwXn0}f&hg$dX&mdt$?{eoa&<rG6O>oHYSK~#7?#>;Llz6EVo!lTP}{tt%^;zW<Dbi^?zrO9x&F!wkSLNyGz>Hzk2Fp5i+om-&+|vJn1kOO&A3QktGHGtEK}1Uy_W!(X7)Rrf0+)!=Hzi@3mlboqX~Qk=CfL?bI~-4jN5g7qtks^-7#8!C+ti|Y4-*)OyJ8bkbWWrz)uKA@KB!jY6?k}^%0WTl71W<Qo(>JT-}DUN_{2ax$Cea)wHWfDt1x5mbjt(t#5xRSw|%)LJ%Zl8O4SEvBL3QQFnCU4T)iI%HqK?LC|<4jRF|37|<YmgrCZuak4PwS_5Wdr>hxA(J+WMMNl_MQ;j^Trev!cBjUBJ#~^@GnTg}#;BDoHDi~caG2Vgg0Up*SrbHO-ETqwV;;_zCwL6UIS=!l%8Q+0EenCBwnvpeZK)kDnA%8zPh=AAS3~?>rxX1&z(k9I9`RoSG1)KN7-C7flhW)=}N^(~{x1>f8wgt4rV8L`tR%oetnw>AZ|Mv<&3bku+)i=3%Jy}Zn_l!`lDaw|5hh7#yT%78^PZ$;`F4$o@qreJYV8&3ndNoeUJuv`q88Nm<LlICH_2B@~R)T^kshQ`q#$Q`xMI(A$?ZWZsK-`>(orVKpJL7D*)WRGv+e!1GS+8qHLAVA1<N$(2D-S6f_;5YE=B)ZkIXl?_@Jk4^v=tAFlY6cl)^MZ$B|U~PIxWHhG2ca+GVH*K49YDw+SB@iKI=TrK6@lF`BU88HV79D(&iXA-D6|x@gD~}Aut%1$yFYg?!>rnA|C2*ex+0FJrdGlhWlqfRE%!mFC4*%b@cHAYo@*uyl*Wncj%{b*|Z~^4~?G+s!T)~+aRBuO}nYr{5J=;0H5_E`35-_E{j=Q!lO-y->AbQa5pbwcQ*iJjIBwDLO(5Gu7Nc{f86<Dc3c(?c^dE~GNR(~gr{##caG}G6yc~0Bi_3m>jV%zMq^~F-#o^C*Y_x`_pF$Ji%~Mw-Z0{bq1dkWSxg1OTL+hQo0lsl^poYeI4BpL#QMXHg*fC+G0rMzdnzaK*}V|US<PbPI}K7X85L31xYL~hQ=u-FaLss0yXo2#oBKnh^Q_fD+B~%=#uXpvYZFl8&8=P|0F9?|`!HE56e%_ku>+xrWw3(^I+L}P3Fn~J#&5q2k$BbTlkZmu?#Z7?H=*K&*?A1~jDL?`^696JUVw2rbkh|*?d@g=Rh!0qooCekU!1pdW)8usLzG<L8*Y7zb+|FXO0`>#LQ(76brn(LUiJkT+fMp?P3=zAVZl8I?zq;#LFx?k%?ENZsE5Mf`VzU-(c;Si?*1uulx1EaYYR*$0OsXK55N_2|L%xvSrNH;<9`4GLI6boK>+FqFu8}(GXa~1H!n<FXOCs%Y8c@=Vn<EM0SW+8tQm!j>nb4+4);ZU&vBGzL};Rp8NvlQg~%zp#G|K|kI!-s0k8@nOj$524IRK!qIV0===%^Y+f6UDa}i*v!eJCKE)0E*Cc~*1YI-*6JWgZ^s2mW?3nCbC<lxW+^4(#ghN55*OpS5erag>Ya|_z0#XSl4hM5JirKjW$Yw&PHCY0tOJ_r9+<M1ss6x2jlJcqD`YLsW{ZZU~!fpf8NzNuTlG*=(Qr;Ui5gjj=qw@2Lu#>MhX_s`5xcrFj3rjU%Z`mmOkh+kdc9^0o1-XG!cMc_4?L!h!G4`C*nL#|Nirj&$%?ySKv#xn+?jDSF+7=)~9(*a;zDruyx5_VOq`1D7OZ@RMIztof@hCOXj8#mJ=5|2l)XdzO}6TpzzU4Kww@4)itSM1;cL+fET^{x)21;{lr62<`5ISx*sH$x(R3`{vi9u0!;LtDfVSc<>tn_+>}p<vT+03_i^%5PUzB1w>khFSZWQfR|eYRCq8&&`p;Kld<|G>VqlzLJSTrvblYs)&7?*e>(gW8H?>V_}uhJ$uavo}f2Io)PJ66kgb=(C)lFa0^SDz5uJ=F1a1?oT0M{iRnkWoAzgFr3CP{$|PuhOVMQ5raou9yjR{d_mUGkt%~lq(8Cve+^n#`zI+YOB1WaNV~(eiq(2{VjtcO>;=AM8Y3flnloDU&ANFTI+{)O?hM$BRS}VB-W56Q++P!zuq=~TWzKX>U$h#_@%-Cu}JN$!!BU61BSOahv3~+(28iK#N|MjVfd3-#1HKE`f@jhQNzvS<(l<f&SCF-yVJ6)xoT<iegRHpQm8%vAaw!ihc30>v4^>cG(1EZm;3y!HG=Exwp@3$*}57d|DHmoA$QLU`TfpRDQG{GE)eD7=)#?qYw7fE6sNo;Tmud8&{>{%cpfq=qj$0`Z|z`(Bj0(uahAXo-=+9Z#dDg*&KwNs+l6XVVA^<!wv-qekXAPgF%ITpmBy+Qq)%vzbrtCN{a?Imtl{TKVuu@9a0gA6H>kJ5etF;UYiebCol<gnyrjY-r)jz?gk;efie0C?Y<by@i+lUP_h)GDVY8wb<g)1lJ!WC8CgYok^CuVYr83P$x9xl8TwI!0;XU~=J+M$ojQ4;{mXAmGf0cwFLqSsneZ4$U3nWY>2qBQnUbhUebZ-4G2&&l}0XUt5}sy(}PTcwi*>2d-bMnWD>EskzCV1Yxr80?C=`MOO|_c&VQzFro3rA&NS6uJQ#>m{@BR%JL)`QZvAaEnI>r#z{zIXaC3;or1{F&XhekM_ohw=>7O_MamaLT8Fgu^_AE?=(857Lvf%2O1};Ypsv{)VO_jMO|C+Z)fjKG*-syr@@H^m`at$=Gi^j4mp%|7=ih*&VIzbJ1l8DJ3WQ|?2kct=ZfSsLL`sf+s@=uHRY6x@ae%GRFYr~v{0}5{n0gQ(=f@Kw^K34$uK)pUasb#&HsI*<V9>ey^ap6LTppr4;o_;yAt|HrMAUlZQGq*xRmz(Y5%MH`S*B&CxHi(vmn|UVD>xN%b&d1Ek3nSO2ka(Ygy7upFp@9e<~y6@@BzFTaqWX}3W&6aH~x?MHVCjIbJ?B8)^2n#0Cti>C@^&!!qk7A+>l}!5fK6OD}Afc@cXKmA@nLWiR{gUn}ni4Xkd_mFgO4-05<?vmANR6B;uThu-FUsEw8_x>7b<((wZE+M4t1_k*I0I!9Y)Qf&ahGYLoL(en{dl9<*ezNLd3PHXLcHkUaja``1sNX96lJ&{QWNr~}MvvU_}-Ntk1G4#~}b<NTYC_btvh)7h?LH~E4)EfbgCFNnbeD2>j`VCb2i3SduP#hO3gZ_$?UDfQE*3S902rdXTnoXMA*22D~*bi`r)eFGp*V3F!<=KR~NI=MM1B{JYg!`N99Bj;SEa??5R*R*<y<bN;`;$H))qfp;u8}!;Lq>3!}i2;G{sIfAeENejs0bwZ2A%hSh#7TPM&}_&=(lA3LGE$ftg<%eJAunqe$Z*oJnFlMRJ`4#_pnr2jLqx&{7O-&l1U2auE24o$*IQ(>rIXuQ3xW>Wpa<^4W2}SUps^h>_Q$iF#nk?Imo|nZmr<B~dVkSN44;+-?TS)!IOQFgETy6REw*Y9lTPqI89Mbzv)M6P3t^3L9(1Pz5z=V-rD#zvunmGM-dUh{VwP60!eKqtA511pQGW+YJ8rldX!l4$Cb3H{xc~*Dvopr`A;`sH6Z{|`@GQ!-jukeN5RsKEtzJcs&BUU2Nde&pJsyB6@<LX;2ck7#f54pv&y<i>b0!%{ki&qP-uf{k^*JI8x2;4#N|NjFL;t`)ejC;K;LC<Y(2r6hPmbu#IYr$x7qJx#1QKUbU9QEL8%C{J1c)t6YGhbM4+~7IiBnpa<&?arVB4y=On9*{xc9gS5+@ZUQJFmaZ?=P!(E~5GS`YqW8A75*r(bNKA?+-AID#q7&$47xgDjCvslWw!jFhYWsoFZ~`*Apdi8n(sNJIO7KjPLG5+=XU^eZnfK?y>{d^&Ms5*rrI^jI_!!i<`ck|mUFlj&B_?#VDQT=<@S$)=Z^s+%J3=$z`s`ePtO*|6+OkB>g@NVs`J(qRhlZ*XVr71-d_ks&wAX=k2_O-Wbtf-RrDm)cpkE8eK31Ut&SAd~rw$RG_!NA}_G3=s?Q+F?Ub2%H%Rlka8aNH2{^dgO244D0jlv7tCW6jqQ*=tdWh?89pvr#<@gW(o|IV8uDMCurn69*|Mt&#C+-OTtG#W@YkG<#o$d_Jf$bLFD74(p=Rsf)eHFI$!yBKd%PBgJ)@fe=c_JL8NSy*K->};X$km;13Nwc#l(=)60SNQPG}H>Js%EqK*s9adOLis%)HM6)O&SK?@pV$g0)D;RYoP|JlTX^cL41jPsQ#9D3hi<2f991udN!E&{j}z^J(LQfG#l4Gasura<G&VQ@SPovG4O@`{#9aSBm;|JY~J_I5|0oCN@#(x6KD@!)_Rk9HnSh=r7D_f`n%2Q(26-xCHG%nOoWxth^<oj#{L5i&4Nu+x$N+#)nI#8n=+&{@hzAO5&WtRN6f449!3{6LaG1`(skgyC*7O<l-+AeVTxRrIy{iuoh}<RqjfL6={MW$Onn`TUKMYHvSq$Ez3-^<O1&*J8sfM9N7D;dP;Gh1X)7Rfm&Aqm^lFF^JC!#yiN-pBGhZ_GnNj0vMD7)ciw$EKSkr<;%lM2&@|^80dsD#1_mOD-wpN3-m4mHC*%4APSH)jlj_{UgtqK!3^YdXx8&HMcey}r0il&&A6DLB5I~($RC$mKBq0nML*Bhu`nNAy*?08*}{0MV3g1cAa(~3ySbME*}RhnH(L-`U0Vmz<02++B|NG*V3v7U<sF!J<x%k?>ydKhc=IE3ufq+sC54POr+86LxZ{HBx9uB}niXOqKW!F8{67@&rUb$-#x1;jF<%$85d?KoI`;JmfTo_F#q0&|;ymeW%^9ZVb<J`Wr1Ggy5uZ>PaPOX`1Yh5Xh3;TVJ2<p<-_|iiv|yq{<CtR;JU%u8r5zRm;)R&#n)6O{Nj|wNYo301`!avshtI{W7@~3ot{QnhaOYqfew7Wa%Al#f8Fm3=%K;kD;3Yc%Ylzzz09deK?GM0W4;vYQZygwprke%uzfC%uV3E15&9s=E^Sl6=vX@qNZ!T@gEhobdr2ilNhZ1rELIOGhm*xnN1SUiZRh8NJFpV%n<cOY>W-1=HOqSahu3^iTr>Yv94Kze$?O_z%s_N0vQXXP(<5%`JF^d?8Ii^8Wkmy*LR>5E}7>sK;M&ikNWAU=*8xa|WXErcn6pvqd;}QP<D%aPeT<3@ik>0qG_~s#}>|t1jffy#j@j&;T|Cp%Eq%%gCC;O2jB`Hzp_z4vKt*R4){HbTmQ_h^6AtHQ2Wej5q4}}7eYy$@o2@;7&0Z3N@>Gdc2x`TrVavNB1o58`gk^=`w<fQ{khrr<(xD$ZEM5R+>LMcsYMwdQ@chE@Yj9W6D3q@w~-t!4`j>G4hyjOXT^DxN-b|4305}!O1;#3h?tN<X<7M`^aR*13W7~$8_UWuhEA6xtHct8PzA-hg10TQ7+-I$mb;6p)%JN>UzS_|>Bd7s|<(B(sf1tN~8(qB9$1O*^K9DuC_h8i!$j{wA>!7)HI{iT#Dj*@lB%IhGZY4q|+(?)U5DnY`71~>j!NhwTID@`h8y%JA{gvbI9CUj0Zr?ej-x{{m@AUsqFgGMx6GC(jOvcNkw^3UpV_fF0^=Pd8#bTHoWN!4kHrfXb}@SR}mPf!PGB^;x#@*gBPNEqtlsLJU7ZR82b>aMd_DtwZyjRO@LhKU^)#EE}zFdHbuPKYGyP#f3=Qvm}a4iXwTL=K4{6*8fK1PovRB2{bgga!u!vcmb8Vv8Xl5&T-|4yIHi2Q>KihATzUOHcta;W53EOEXew!-K;D4jd5v6H9(Cu212lR9Z=j00O>|#598HWO$$eApyU$B2U=)E|75Koc{sfG@23@bhbw4@_Gh_jwG}fzTY}k;HzGFa>i$`d=pbhDX!5oE^bEIMebE(%$za5b|@&##&=EoP}9G0syvlUBj(W<+Gyia!I2tkLqjuhnf;=C%oj2h=5gtncPcQ|(@&k(Z+EFAWqcn+`&7pK`r=ibbfYV#_XV)1ipr(OiY&=7(&@}c#V}bP@5bme&ql0e?IYrZebw2AOCm0!Pg|hQH0a#~9d6Q~3)I}^;pO!=_hL0QbZL3xFcT;4c$rLuD0Q<V8s*%e441*7DsH72TVq#om}KLlD-u8S`Jq%C%Z^yJp3q0pN$q8vKXhA$d+wvV)+wT8OlZQc7ZAfSEdI5fDqK<--8iYe-WiSO-^H|gzck})&Q|0(Sv;P&UWnUzqblcjCiLbDzc@uw!3hhG5(}@mST2z;kYmJIIwFBWuJn6SSKGshIzc6FC-g}jw3WJU?KztEg<_LlXA~=rus$p<cjmvlIu-0p=_7=BdQWG<&I1;#Ia{)0Y0zEHuAv)0lTU^in`UrtS806r#&-_a2$BjDuVy7FKAyKjht+e}W<Dw^Q;cz7#<3(h<2;9PUVa+tYa=L&B84!_d)6oUyndl#MhmlNNgTcaNg7>e98QK^JlBnZ;n(}+$}>uSU=)~99J3g=$QO(jYzYoD8wrfiapf#u{&mH8Sr(^U7fgmt+2yj!b*F-Sx<DJJ%fw+-RaNfLskdoRV@WWq=HA8LD#h1v$#IP1mc%DuU?PRiP#6y?mIc6rBE#pY*U_Fgw)U(Psp~o~9Yy)=&|Rt#zJ-C6ip9P5@bl^1O4e%5Nd@eG?)p*m=CJ(ep7#4Z_tI@H<fhl@d);2lo;_={yn&7@&f@oJrH^cEE;gP}d(vkz@1CYIK3q1*u%~Okk+WFY(VsQ-ZV?a_HVzmC2<Vm;WRBubwH*%@#|MW)<D{Ya;yCq3F55F39ea;}G{#Ef)c0X?%dnBLKnEMvpWcJ*3`BC%NFl}nKq6`|QH)$(=v&rA%m`gWSa>q{vitxhyC*~iyR+<dSAJb&4(5-ywo-&Fuj1msaZ*%`E%%nZ&X0aQ&$dA8a#U<!TtrkE%NgcRmQ`b_>&l)y!CccRZ^o(dEMu2OgVQ6DVY56=$W&-LgHI(>D{Gt)J~;VV9F9_kZMm^tP?@@zIF$<<&6KSCYtnvAE*OjGClUz@v^-0z>ZD)&C-)46BdR%qqel6$gv}rwqz}n=*j#PIZ_21tVUCDMOoNG<F&L4*izWP0V52^jegX#n#|#zt#-wx3OV$(1x2`jB!zQmf8yjY9x=!ZsH>o8X-^A_Qo$*opZ1%6QFh}vcWNd^NXU$E}%j8PYIx8O;r(%~X`upbmC{F022gmB(bX{qya@J?(Kb2;ltmGI+8%bO;)wVZ&%enEKpQraUK3stn=_7^0B~KgkM0*mGh|7yx4IBM<_DarKVt+=-{)^Urw78{+MybY0gG$mxGd|!KMTe#6D)otLdm^uE^qa{tk*gDGH(mGR*fNp{1EWEmtEwBMks(i;94)uK(#w;L4Y>Aqr)N3m$jLC>T#=$t%Baq%TSIJ<8>}aB3FgYuZ=4c{*wW<+=fuiGQEe-YZXVE_UuaZ?R}HVBq2Xz)!pSNStHA7@Rh~t=g|l2`S#Y!2Y%Hg&jEqX-D$T2)G>+0VK>sd82=vYM`<5*#DpzwtGrpT27!SjM81}M^g1pLcuGo;X1{fi*!6B{k2-h_9@BqSq<aAxvGqcQ_*n61d(GqCAM@GiXV1`Gy1DRI=!`(6E$Hp}eot#Y4{RGMh)N%q{`-znBCt2pduIsuk$~)_Kr^yomE5M0ml(Q(wb>VW>%zR?*6m{Wpr~L9fO(vaP9(H-Us;Wu?tqb+qqFlCl63Ss52%Go>$|kU?6_rrXt!Ys?+c>tFTwvBR3Q`cODynj;atY-YrK%{@qfpMtPeq}smVv1_$;-UbFjpjQ&4>Eo!E_WJw3g=q6|}F?JfbE}O<>M&x9w3*Mfu@@Q+Pn5rI~@p<888R!*LeGG82?#9#H1`VXY5G+8kwF3Uc7aHyjS-cDgj)1ZYYvk9zs}Sut#xitnZrUEkZLRNu4T<cv~EH2$OiQ^w}+J^2pa$hBiB%8=eWh_P$f)!y531YMKCMwv2?loh(LTtNQu){EyHHfj3rB5EOz{Bf{dbC&#G+F9w-`W%hYi~jYcEu;Cb^-Ik~t=2qAGfOlQhM(Qj$w?AgQM2_e8a;gc^zTkkNCcFYs6>@(rO76M0>eN6EFzLhWishNPm?6q9>gPyRm)K1q}VLVQj!@(7#IK$5C8xG2m}B<*c7Nr-29kHL%3@ghTgd0_1GSx3^s3s)l1U3Sj<bhG3nXxlAdHudcxLJ6G+YLOMXHaL>!sH>!mi*Z~Fo1sae$XQwx9Eh5doWW8ioZm@;SdEEA~u6YgD<OZu4CF2slp!45v<-37{2)d?N;KxI-T+3>DB1Kx`@5i*v|Oow~p&9xt%mrB_Pg#3+#xf>t@{EQ#7&y+yu0qwOO(}C7D-pC1EMXCvM$ptOAFvgQv&9<`rk=MuFa_yCb<L4RbQl;bor;rgRMp(hrn_hsq&MOR6^?M3<?62XDaw<T3pMXel1>#?Dfi{27B?N^)Be8c)&h}B*p?l{7HCQvc+44SYi!W0YpkDHx>?Y$Jpoo<w8H%R61^`;SyG~_m<(A5+a$&?x_60`UVN53)hY(u=Mk`xU3egs8_c;v7M9P!TOG66?{qU+BD+V{)&7!0YuKR8TDgx>;?)=qWp^6yu@jQ80AuTGt=bwBFl8zML0q-KuQ4zwy3P0Hx^du|w;LAPXzE#FOyud$MOdV&J+0mbO99N(QX@;hDy1i%UbTPK-rA2f-OhL0*UeRf~Fk?QFSw4bLw`5z|k&`XjzO!E^Whu&mVn^P+X#~a?&WJn)-o&_aokWmrUw^}6k#pjxAuG(&lN3AwOd;wI4YLuS@6=?X13H;S>`$0#N|S@fNT5W9iDjozp_YQLMl{{yF{yA>!z0qJp;j995)}T+@}R*Jgi|*Xcs&I}hLh;^g7BWu;;Hxq;@Bz==6^Z=hQ8HtAd%6E&ki1ts&@6i%POBl;mmkJJDbq3-eh4kby@&V>fy7ULENX9xtqUqVqi%NLfdb&kiMZIrvq~!Y7bn(8xS1U0~T&I<>WsjcO}$h6i3!Edb92(?c1mcQpfS(;}bl8V9~?u|8$ed6VNzFyk#Z?|5~oTvNAAh!M2lwF7WwHb8iUe-wS2bTtB6%HHJ|x2|R=suu3{UlNdVWhfQTv4gs4%7bL;PP&WtS1QytYVa9Ade||RsNN6I##FLE~i@>P`!}g_@&*^D(zZvtmsxvpKlnB@Q`vy7_{%(6mN4t4a%b%D%Q~C8_@PkbL?k6eQdsu0@LFO6FKZo`26UP<29^2KGLIi1|m27#ooeF^mQ+4=DM{)RN*an!;a;!pba>Io)lx0)MYF;1E5c0hI+%%0K;|T+TJ)Y&F7Y-!wI|H#<zH>#bvXNIlLY65WQ)O3$L4o3%W<ku1c)#`|<Y4du^I%%6F@|=RhMv{=AyM7jTB;$qW&&XcCsd1!S#VcWt&?2hnTA&^&7tq&R&K<;d`Q3{3+7)%)Ux`RH*yHI|1j32GZ}D@*II94eO;a?hA#b_<f{x3Y*z}hvXrgh-HYHGj1|+tlyCnZ4Q095#8}_{`h$f+aU&;AYlgf;J`pgN9#W`Cu^A(J3g_OWNJl}HJKHIZ0BJ`OVMeHx;l%h{+>TlBl9umSUWOl%0FqnF-U358o2lyTp?|$1yCoAdZa}aLZw6ALa`x+TSZxDk(n+VAyS;vp3Jw5%VUuDcMglrJktOrgi|7T3?N^1ye9P8d-Q$+AQ+i`;MXxjEtV5<efd24<j#!KDeT!Xw-#>u7y?!k-Y?oN;xtrB{g<qN((3L!#N_Iy-jDuhUnZnc5roS=x6Jsm$OAv$|_0(q8CcR?_nG2BdU5fFXexB@F`~)es>;-no34}5;F4$ueySfxA){0aWVT`djC`uL&FGf?2s=wE09%#rI(@6<Uskr1Um&+eyxFARBf_$$Jc+Olvo|8Z(d6<&<6j1dcft)1<06p2oT{4FNQAx2Jl>#(@Rr#8Ug02LHd)H!75o3LN2-_p%JI-O4vts_y5IomIJ&Z1Y!XWzulMTB1n5sWnT1jG?ikU*@UDJD@zEKdg65=0^6)&cYj3pWIqjqB97^RclVEM#BNbfEn?Nc@&j&<^{3qcI9i*0y=kZ8;cPA=MFTSBG&hF_KXWq{{JU*oUT7l++KN~FG`9YiCH5AO2_oEu9#vUxVlJTrnFauCB#Fwm%hV-o*us(xquh9&RpmUkDIb81CqsEb#~Y_B_q>DT8%c&W2@+Ox`e8i4cokIlH0p|vcMMm4bt3^FbqY5(MM3@?X2O88*Lp#8mOnIFP13EDcvcoqvD{vpBdUt!Q|rnp~C&hPZktwSK4D^{GY;jsUCXotC!R>#6gyaMOa&{#V08TW$K_Y*IIFQ2J%OwbiOjuc51V%I|B$|}UN3iPyCUKR!&UBe}k7WPStKxLV`wSUS!+BB>l?~KA5xCblmxnEn_u3>9PT-U;!GwBb7V12j+;dEAfla4yG$Hpi`8EO`I5jmwA(=hV(b~$i$<}mMs`MkKOdC1e*J*LU+g=rCNdKt7(>0mKtXC=-T3p=${BpZ189Oc$^IX57PeoTrVB4Vgkm(+DQU0ext&?^?is(C%eYsi5G*!>mB3~xr+scF$eeqL{|KJM0U;_jktfbDtu=S*M=L1BMpAT(92`X^?$qmqM;zMPkEIpsWIY*}rh_!<$Og4TX<R5U`5z{qEuBP7a5!de*wM0qQn`kkZ1pIAniW}jDGiAhAjH5I&p(3>L9e?=q^UDsm~4(*G~91O0DA4NU14Q%mw;_=v+Ns$+$H$1)GV|bzQMHy9q7TU#aa$8{Gy(`TnRc=TgG-NRYs7@9VU~l%>1W0amgR_gowVo=y*l^b$m@_0OebMJrJ>5@Gj!|#roK(pMm*U{;uoroRm1tO*2L{Y>|8n{RS{*i6g>)XXBg^NC>V}J!rb6tvlZrrVS<7bDoigf&i2qIMvFJVdcx|KyYmWZavt|S|5)tN=u_*b(yw)lk!ejFHS4l&K=soyj3(v^v6a)aw4L?&(Rkakmky0K)F)2VdeWEs5&=gahWAV9Drz%OcB*MoIW?>nS^r-8ZkDiu>_N2*~=_5||CQw$X;f7Bt8aI=D%atSYF~a=9949vfAvs(m!$Go<k_pt&-f+e-XNnY=zni=B{<2WSlFIH|rSzX#jw2y-H{ElQF)nn~`rwxG8vi0+t~eN23nP*`@+_2m8-BpgJIaf4_$B5q2SF4=$8|#|K4X28gCjK-y2;ft*l<?}<1k<3r?~!5;cS<xC5=`x3_7}uEj;b&ijNhRToNTJ>q29)%AE?n3Y%1tyPLF2J3BgL^-vf>PCRg9?9kHl^)-Hp3|-kcZv(qj%63<@5at>y42Df&?B!@EjzK8=t?<f59H9nvs;r&TFZQ~43>f@4$voDdl{#uq;>Np5fBBTkdc;C9MWGBZW@KC?sr$v+JHG{Pg74tf2E{>B^ZmV53|MXoSY>JETI`NSHi4SgI~f<38CF(r<R)EjGR-W*fkhgDTogl%DkZ$0S$-_^#S|>yO!<*zP?LIB-w0`hN6>rS6Kg$pXQW2AQAu*c%9J?H=4iT~+84?f#j-bPqIp0!rbpYv>Ur4x`PdSd(yX<~Ho)WJ46FwP;QF8t$2z7|hEZR&hf4ggJ;zn)1pLQ=)x$Eh03#SMTQ{6xTl7*YKp;RRIz!wR>ln{Eogqh%Kkw~Q7z@$_%p)r`Tm!!W-%0~Z5G;)lf|yjs<Lc?o_@$mE7#>Yfqzw=iCATr;$R9Suq1l!_o_U!tdGfrA1xOodcj(;N9)gM%nOz;n9ippaG1_dfK<LMwfMOCnYU7h9Am2`O7#B>DbP&MaD2#<Vd8l|1v~?&E_Pb5)3_pwS5DgT1@-p2GqSeo%sM4V^B3TfTcBO9wMZk7-33`!WvEnZayHTuQy2ns6_`Y0x_jH*J<lh!Ks3a050qj8C&l%}?Er1Lv4^?MDn-JIwI*d+{U}|H|)h{(LAwWv^k3cXbP~4vZBuAj9@QN)zPjS2zU;LEw-;ey#|9GGiL6WNwsjWsG1IKc~g5!;p%Tu}jYQxDLkzK4s6tJA(uA6~?(*Pc*l&w#s_x?c*{ucQpe;wt41B!68Y@*KC%y3#@;wl0;PSamkTK11fh6T3Z$wf$pYI$Hqk78ltj#IDWEdLQGIzcnRC7+i#l8Zk-Uud2Pwxs4i34?zl+yMd0z$K42>BD=|E75TGbZWE4s|YXJ5LDwJxT^)UGLpIIab)OF=na6g$0H0!)l$hAZo{*-4h1DKZ1kRF(Q*rh;51?NI0L_Qujrd*Kv7=hpJPa#MNorU(OS&Xy*B6g^iLE<z11HGp)1mgZv0|vpGAy8#8DgS4mu15NDc=0688-rufLqY>N&7zB#oU;1DlJQ0bOmHzaVVvna#{TP`#RVra)3!rXCpB4**ocL5Vd_U-9-^WWl6_4r8RtXXPRwFht#Ytiq5#gbygqMr6K5@$NCJLSZ5K;|=`vb~D>rB;YPg7}_U#7H7x8IDzVb^+X+WsMP90ud$$gi>|=gFgZGp7IT6U%UIreR->tmV0vbBDkrpuxFkie<B4SQ#b3y#I1NuZ>3o<pGc5w_+Z6#PJvmR0MqbX_h@Pw`x0|L<01)<Oa#P$2wOInR!6(uV!$&z2ZeT;GJk=zw<_D!EG|l$+xC}CUG@M-`?Ij>(SrxlsxALm3z6@w}eBH9pD{nO>@&d8ZZO28@6+D&jx@SNoB}{K+`H+~hwkj&qIly0>um#e2dzsQT!o?GDE)5styltgW@(hBqgIcNEmVfEJa_ykEi);B<V;gOo(w$uQmC7l4y^#^?vNZ1|!BXfWr;%0nq{R#igw;I)7@H;cmo>4L3I0CtzTXfRr)I`K2u0dqs79)5tWD*A0xZ;fxf*45ch91rxp%v<+oV9n1}n3NU_U_dPSZ{)Wgd5q1YydaZov!2k19*^on{RC>Xw<_3wZ5RpTSJ3an!DWrsr(^jqK1s7!b?PzZC-*8r#U55o-Iy5oP2^U8-%X#Ol%Ezn<(c-<nvyxd>kX&6EiDq+6Wu!7yS9NBWAkauBEu21?_l2pucRE|Ur@8Q0<d=eA9Kbt24(xU9BVp|uA!`eCbBnx~v9;aSpAIz!0OQzY9b)RNb_L?_~{LYezA1e*b0Oj^ar8V6I=R$}5#9^*yXd4ec8>3~^0bByO(QoG!kyY5o8y0#)az@kuiU<lZCG~hU{uT+s>9Srfq6VeYCt$!0EnxM5~;xNz=zUADmM9U<2)M)t!2ah=zu+Yr(SWxrfgu#}zvU#$DlOZtR;n3~F2jv#sThnQ}3Xrsk!0S(Sg8;Ayti24VbAw%hH27clq<e?1lRRbybLl7q+I1vq9oP13PcYMn*8=!r0e2SjuK^4k)W+m2W~BKHvA5iY(dd&;)%4DFytm?owJK^PZd)g%(-K<a^wYt~KRc~@*8{#Spo++^k!b3fck80NB}n4Jac3^?t$tj0cqUII$z4i$=wq8)!hfm-PkofAO)T$Dz?6Xe$Y2wfr&emPW2MN7(7`y;a3U#8QB~^aBW_D{T#t1~33!r1dM2c_1nWZ!aj$!?6%o2vqrH(3{Y6*+r%}(^t}zCdsb4z}HG#qkK3|3E3SQ;{K{a5Y=;?*GH>k4PKBMF+5_{@&|BdM@m0gTkwmVXq87D$;GObv5HTgjcDS*0@9%__Gq@N!`V@Hoky>Z(C$dSxWZE9`?8ZYt*;ZQCGJ7^WfrdTHwAj@NFN=G?@K?OiK-|oi>P#2dPohJbF9}e)zI2s@H8hvJf2^n9iq0YFoOgf!D_Qy&|{XC873xw@}!UjCF>jBknxtN6#CP(PZ7<r9m_Xj)NFlTsM{NfaG5E=|yQQfv5KEa{(wO+}qZTIT-MQD+$F}#D8Rl7de97g<4cDQ0?Uh(W^?54Xv5&gsK1n;BZ7~9XFQ}pZKa1?!HlpWA0uncuRZ&<R=tVdGz!vO}G#b%sZ-${F6m7o$;Er*a0k{XJLlZKnzdmF@bfXQVP8gIq01JakL=Tfug?_o8#DVdP55{slaOvHN4uz=HRjM<rQPnLZU(!JN9Ch<S3+awym;a5`YtvsO-$j@$H%C!H^&#$}I_xB-ja+%Zex<H$e2+`;4HHgc3<?npm33(-hEIFi;tNUKO$>m53hAAn9Shl-5UQ*<4Y|vj;&>d_A+#RB4cG#6~&T8J2*}Ou}-ck@7L&LyIN`SSiI5+&*$NltMHVgyaBLr%Glvg&8#!ksjEa@q@eF7sGUIlE4CN=XQ<6^h16+|v3*G=o{4=60@S9-TSVa^tT5fi&;C*sur`ko+I89?BY8z)@njSi=Bkvw^*vIzOrwc^C;?}pyD$r);0k&>%1OD2$vximZWo2H6`D_315t0dt-j6VkeItVH0{Vv(jbCOdtG}=Gy8|H;#Z5k7{NH=7X^qbQ|piy3-fjvvDBfeO;DsgAO4nBddzePY|$C=}yH@67}-9{ALhmnKv8feXwxss1H$<Ap<vDk1ZlQ#ewBK5??aSOCGzH~EG<}FbNE}!42OcFdDF%Ze1Y-hejWy+HafmCx!bCAaHSq4_ybPe>Dr9=(VLfCW#yyrNGI2_ZBOn40Xqp*J)vc_k{g8c4YSnjZDfj4A<%-3j!R0}N!@~OA=1UCuWl-D9zCVMqh8@34ka?j`GF`gdn3HeVMlmTD>MO?szgAE#b3`0j5c>NQw<X{3U-pck-EXrp;M|rngcr^Va7(=Y5$EAib#jjhVU>cwYVeD=+XsJ-<kje-`h+%W*tR<qX4(2|hdahRSV+G<mfwqmhYCK(?(Qsuc;|V%m^n`Z8X&b8#xYe*HV4(O!YT0wNB5X^gknmEp7vb3|vrId8lxq~GAApj5W!&E7=x8%ag07UIcn@2@Od<kwvF#C6I9PKKJY5y*kMbrgGnOT)Nr40URmcRFfbYx1aeB7R2<h<P2F!j1**SXcrrt8hGO}q9k(FajK4dvQR+8Fm=gt9?w?K?hIB-^*oNdvFVdlj6JoaG&JcHVzRk?;?9hbNBxSK3Zo#Sh}&wj)Y?zdF62VW+)*-k^Kd<Z%ZiHS@PY~@f~%+F5J1!)Deq|yuYH|oUYMN9B}Vd!g6JKBqh>!Sf3gU^lgLNh~m8RZ?}GM453gA^JJjgt;aMIVZexx0Ft$||ai6DD5n)l=*ktRh=8L9N?1{04mtm&cF1OU(`ooS^8-*>j9AFb*L{*C*V>iJuP!u*B?65;?)COwzZvqZ9VLlsT7(1N1L~a~y{@u7m*lY)NXF<IbQ<4Pd-2RK=i~NDQUs1ZKRBYzjsgV#T;1&jn<I;}dSA*I`*%jdk%VUHuzcFxD>}pudaKTS5diQa)xFR^t?Cx{;_bMdib8kviD)Fbb!eO5TKSh$0RXOvh85*a<J~{`D2T1{-jkab7YBT+~E{-QQoQ0sFs8r#!3IlMLu;!ZsLt+7oV&RzV~bqrKmLFn_q6ZNujVri(n4#8W}LT4bvTKQ|Fns?S8%epESK_oGcuMDm+O;q=Ei%&-7W*wYVifP`Ivtm^FM3HIrJyEuf1tVh)%eqIkHIhCWmfWj%?DldEw1LGM~?uRus7jH}r5V75zJ-u3*$m7@a$BxZSFq>L;zeO@Wirk9<=CUTpW#DZ80|R9Ouu(8I@w9w8BlW66JatKqdDdee8AlKt3-v&T5@L-kJdc5stkYfSy`ecF4e-`lO9ev4FGnxoqp+(s`b7;RHCC4zJ6Mi>kg?I4dFwp@jr`dA`B~k<U>G5AL<o<<Gjz`!wSFKYa5>0Ik^QI+wWbhJZ(~Zlk_&YzCsv=FT@}KnP^Iv$6xn1~v(GfoWCoRlPPq3o-7Dyp_YKC<s<+vs3;D1x-*_hSdMm+em-Oa~QtVTn3TSCo#aZ6E5Tev9!5^1h_J&EpK@_+ag~aw8hwr&H!wz;^IF{0AdQU`~^*b~HLdRojlf9ogt%1x}KB31MlHfO9NGgXE9;iGgd!EJS$PXMk_X^E3ABb-1?Mq^$Cy1=IIluObnMm$A!tldE-SWi`ou*#|#<B304jc#wefu)Q>IsTl1uiwYB|{@GyCdQP$nhe)xn(U?`m)pFsNf8MN5G=mIL9CwX1pK8=jYV`A%YW_Pj|ru6)8Eadj6BA?mBTX7z1L3@(2wr%W_6x+_<@pGIzEl3W@Sa%)E;sA>J@c5abG5_vyV6DA(^uu_$>iB|Prw%}6xeAU8qu1t1$4mk(fGY9xKC?^W&lm_`fTF`rjLH*2ArQ^a5lWWj4pf2K9F$_80fa0P}w71c4tQrEO4dSA*pqqaLuzcjGw%I3?bk82mDpXecdNpC6UH<V0Jj(L<=dh4H!gDoWy0`3lgYPxO?VF50~NhnhrYHr7*Pbr7A5H)fc^B}BApM)CdsdG*}-V2gZH#xI0Z@*vr>2O8V*rm?Wcj|UlrsJ}DlK}*f1+UhORTlkWy?}fSjolAwHpJrnqtz7smMH#Mrj)g8sZbg8q4v)Z97XMMeQ)DldGkPh{%|Fi$LfxobVK)DCnQU;HU|x#Yk7<EL!g<9(*!RdV|fc)`7Y4&P6SI~!6x&yEiJkG$WYF>ZJ+ix1u3R%^PVa*r+C2I&LKSn6G*8M14UtS1%%kP;2+M|&he_mrEWr<cP>86a^1C0+;(sCe*y7FFt9zMDxt^h(5N!SY&*rD##J~2j96p>JVYAdJ&3bo1)Q*I;Ngj0<LCUbG?VCs|5~Qs7|S^-n?VOhbb72S7F<>_8x)~=S!@iuhBu8?`r2?Gs1r@u5Xu==qdN!{K}E4Lhi6B<mn;Pu>4@gO)b<lzqBeK|*dp^p2JLx>i`LFxqyaifG6!_^mZ9}`cE&tCZuQ`{p%$<WU?gj)^t{DzO1Yzh0&QcgvumE|ZlG!&<)SsR$j7{TQ`g*+UPRf6F5sU%-2OZMnci24*cFWD>_ANKh7Wp{iQbsk&V8mPoQp#Nr3~p~-jQ)5B~JyNSY(lKjDX{o`<fQLSjc-W#T!`$2?qosAF0sU(%s;B$Uel9HdW+c064zz8MX@6EiTo0p-{Al#~qIYHIaHacq`yTW9oM!W2B5~Z>kE1A|adH@}{#oM0W|Vl9<lcSdV$`yJ8PNz3u6c;k#~kf6o1@pnJy`$G&qN*I#7^>rgv|%z)_$Z2TVZV(4HatTcEgsKd&liY)JAofMf4$It+F@H*CpEG%$cQNd?35PDH>ffgTmhGVjsjVplOLQpv^1rCH(;H#TNEuN;@;iO?KxhRGoy+NuMK#Xg$jR|pnT2B?YCdEKXnWZlYxV4!Z;Rqg3X!vD}LZOQLUMb_oNu;5;+vj8|si8xn?n*#FNc3pOfd9$ZKZ%qy&1^1GV1b51dh{UYQ}p@4IwXG8dV0}|er92WH_gli8f(xE*J;gZqU26Bg;44ik<i;6h(|n9XCs$<iRIO}=8P~oi$Y#4bhs1gkNt5GSl6L%w$cN2NbW~qQhx~ei1vf?*i@yJ(xK;OAur@CSi;SzejUSM&11F;Q<5#twxjzg@rt@7!>SqJ3#Esy5ERY1(}{uJ5S$EcBmAf?{aT+rqXkOy_6=L}IHSv2wPXA*20>wRfBnvwnBGdsLoBP?<ZMtOCrEa6$BG_~Kd?CVIJu%^kkE=zBq<bb9O(U&yzN3CYjgVPBOlrxH|piV(E#7D$De!MRaFQRSiyvWpq#MT+SJtrH(Vy@!4zxGc{XlVw#%p36ej=-5bO_3KuNuNJPDW{yzYI>8sn9Kd||bScT#MV?D6vbb|+g+pgMEY0_3fK_`gU6@&panBxRV!XF+`qp1JZ?z+eC+dA8Qk1Da8a0}+j&bp@%Ssku=)-6+Wk6jC8y-{Cl5-Mg(^Gu2c-1@$NdpishJw^z&LDD&}K#FZq8AAPPEJFq>V(;;c;ERNW`u$pmP?-oHl`ia0epN{*#u$bTtkkeNzC`51`MH7rf;*HuAM>iV5C^}jRl^IKKl#n)ngPNBD*VwVB+OBh-di(D39j;&-Z3&S`>F~RqO1<upBiH*Pj*n5B!5LI#V^NneZ+M>5X7D&oGpdWe>KgWl6I!FFcyrj9<IgA)IZLgRsik9QtaGI9h16i;#Fz@M6W)RVc3426Q&AFwJY;s<sd$?z?<7gKWTcc>+Q&CMPk1Z|WMTzSsX0IDX(3|zB%gS*;BTY`EKqJKL%)aAg84RN%7hD_?WaRJVr)yXT-`hZnr-?NarLlXj~B#|orG4C-sMVI;F~7b8V{>K;RR6!0zvp89J?UjE_64jnB}WLQ0)$?CWu&p%rm@+^4Fk=TLXKlOMM6@ViKo|(v^$Qsl$>!Y*;KHLtuPkQ`rc_cS;y7{3cVdmmU(a?4XrP*HkL-vtdq7-Euo|Twka&xRip7qz+Hr)Ylj_IO!oC1^=rv_lM!tg^3$Geu}J7jLk6h)Hn#e{HOXL0a7p_h8f3hz3I8OqHQa<^lcG92#Cbb5uwU%PLDUxwH+F;ITNM0{1Ee_j8^A?nojfe%if6RR2-SE64zMLBltoKQ_47DfnoEV#|`cDU<=)zV9VJDM!bQ&yL8(Hv<8BL7y@-XXIRHhp;Ljm0^>1|JcI=<zH-=>?bNvZJ;H^#DCaBj6X2l}d-vs9c0E9@$K4(epbBrw7(hTF?}~$hq(QOkS&<S&m{8^!SC<HM<rJ`x@<F!=UHi)*0eV{Xr2p}D(MCcw#p5-MaR@2hxYe7*5lT{hO470X^?G+8Xcq{ZlV6TR+!2*&UKEYzh?Kr=3r4mM?|1NC0*Y8ANGVN870#GtWfEq}Ivk~euk+(2kMR{6*JjRYmQQ;#V3l4epk+^|nCiaFR~@VY)AN&B0}Z^UDT75YYrx$1w<U`2y+9?dRyGY$JoERZK8CA2IMtt2b<E_(FcL%Jm?_c#H|w>E%prr<l48X<M%pSO&VX8u33FoXh}r<legNL7fOPC17i}@AbW+)3HWoo;64BQY)&u_=I60TgZSTRfD4rLoJC%66(v#yr4cdAIhyYq#07ohH-BPi}4QT>Gc`hv4o}x6NK5Ll*y_0KeAf8Z6!0l3=e6!I2ou=i@67t0hhb1bPIf{t2N3W7yT;dNG&cPUn%ug^+DA@zhAGQkac@`-|QZ|mzSKOUdHdY#`Wo`-1C_kvXD@RtrfnqmkaHHGJc`;HvU4=+=!G>U`ilJQ{QO-I!s$ZNewDJe84H9F@FH83vY^gjvXv+E8p>YwfHX;|DA&jPa47uYi0&q+aYjXSEc;VNiC8HEXiVSEF@(`Dm!H6A4%nTfam|m8I29f_Y)<6I8?&bX_*i@w#$-v;VEsdSZqW{Z!w@-wqhQ!pfSXpYu9Ay-Xx`w~Sqt2WdDE?5fV&uahGEYVFrqejZK#MB=qNq7y1?64CLSiV6x`0880s%*uc~^v>bX|q6kyH+F0VT`Q=9CLVTTLAybhNcTYSf6dd>QmcFhF3`?0A+-MvZMyOllbiURi!M3&XDcs{4EbVpFmy-ujrtZlZHyZaGt>JT&C0)b^$|$-TyondRi)Vgz(vHN~*zTH6{|X>IoDmk}`v_7(S<qJm)G5YsITjdMzRZO|x~3h?DIdp!9{mD*Xi`1o!6Z;c&r#AkXW&V^g{%gLX-ad&V=zcIu#i65^hy??_;%P5L1km`s{1`|t;CI&X)QS@~}@WPo1Nl`org$9BjUcHMwwj#Y;ABN#t7QkovvXEW4?7~a9wh}(qZmNf_w*zTd*75eI9J637&##Vgr$_v>GK|&PuD{Ig1tZ2<Au9|2oK22)<wf&dgZ9?<t4#slKL~xN4(~{tm^U-<qZf)AU1A>9*rL{g5dD5f!-<5^4s|b49~*XA)u0CqRz5&wI*40lP`ZL@y9}P_F&B+F<bk?^Nv~yJ7X)GMxN&bVg^*T;(MOD_T>t*tl2Ao5L}5HAD6EvZJj&L^#A=Mg`Woc;;5hp#r1|y5pIfcMiG=b3c>NItA<ngJK|5zKDBZCBV0Jy=4qZJC2(WjSD>vXY!f6FnPC?}NltH2b82F`%A5{=8aqX<^itjzV&pDCYo)w^?9vSsO6{e)_CtBo`MIy5VLN#<JEvzzf+P_HoWxV7iX5N427G$1;$GPfWhc~c6u!6rJ_s--`3{^5P%3SDFb1j)r=-$d^^#q1{n*Zu0;~PP6YPLx6kdfD4m=o9%Jn*7Ts7_OfUsKx_Z1pP4ro|mZj|fvn5QU1ag+-{oc1FVbKG;XC76ry{tNVpr@oo+Yj?SvQWjnI24^X%`y^b%+wGJ>EXq0oG0G9aI&)SSax)<1lRjaT8uqkGz!#Y&DOi=hDiPtvN@+o&y6$kB3#c<5rLaO9b-tK?1?HYOzD-JY*y+CF)VsQ#OIPIC;VA<}w56WguYYdI*Ya+sL90SxbccZrC^GrJ`;3}n+xQ<tLEkPQ*8-}0zlZw3@6#3DijIk!JSFb$=N@JR~ag6G0IpiuT4O{So>nRR)#0vgpnTd21CQ(BQEC$8oUfWWYNANGanf>;_l0Ls%+%6kbN4fI_+U^}~CO%#H!-6o58z@|`QB+_#uJv=pMg#bHAXId;x8Pu;#T4GHl`(8;BiX>e$nGlRu1OenyCE~x5JZ4<&;8_qj~g&e`Tw8Hg~*8o?~=ZiO5}uB@F{ZZZdKO<JR)bO;wJi1e$v<NK<q~uk0NE;33_Mxg|hl)ED2Sc)d$aIB|4mtTgC4}^GaoV`W?Imb8$Bt7FbE*v9*&-(7hWKYb$watoK9M!+KakxJM5`ksw0@|LEe=M7rVSB6}kFF~ZSF$-Z&lMxhXWipJH#Kk14hCc7Bt))&xrC)`K`6$qD3ko|l%+kPXRQy5wL<Pag^M4@0&8NcNgm`IpX<jMHqeuO1*;|MMqNjw&S17Uw}z5{W2p$C9`USf08v++R^gfS9|D1H5YHr(Uek1a9<U-D|z<5MqPyox`(5!NL(#X0(1uL4cn30@e(6RC5ZUby#H-HTkzV1jN|ls%pE?!W=5Q%e9e09FA7U>Ew8B_x2o@TI$|JRmEIC?^2_{I}y*KZl1)m~pEQmG1eY&bq+Cs2o0cL}ebMFkU`-w?8A4)N%s*+=HOyzKW<+HN8W3Qt!SCwmC1R^_B<bKv*oZQ=>C)nYqK7CLE0=@$kdO3>hWYImT?4<T?rI8GFL><G{a`_{A;x__TIEKwP@IC2cfCGx4JW9ZTvEMl76~K)sH#g}Kok=(@w`CP4jx9?avV`XlD!Mpe!6mL1xyE!TRnbx1^v*KCv@seDu=%b6q$$|2Z@!PW$zNa<k({~p?K0~RtnCMbl@4o!&o<1rWbKGNB=Ljxwv<T(`ha0L-_z%ydsPmmFEJQdWZYsYZouyYuQc?{NFgsRzqQ5!`TBZFbr*ouoVvkct)Pa_%qaHKzf>Y|Zo2tDvR(&tAEG0$57V>hP(O9dBN`O8)YG8!IRl8gAWwpK2zm_4Jy1{>~t+wY29gvQQ-5Qy-)KtCa3imrvV3BekSi~fAY+mRVF7TLn%G8c&d4&qFY*D}eysf%6&Tx)20y31uP8AzAAZgJ~(kaU#MI7X$@KUR#*dpgHXNa7%<G<N(O9)Q-c<_iM((j>;(3POr+NTbZRS(8}rU*Jww8H$;qyD(@@e8^c~uGxtmz_4{dYq<hhU2#@3s~Pxlh1O7TbmpX2uElq3SSTKvF`NR5m0fD)F%A(aE6F9?LNREix`WMkOdPsqf~~TY)H~4G<Ms)H7yb91U6%O2uP<g)vDyj9m9+6AT`L}lwTG7#QmaCeC8g{c)>Q9#BhKsukj*K;+&3_KO4G9C{_+_9Pm21qVId1BflF>+jq@EgHUCE};q&V(bQelYn(&w(mEU%1M|K|TkEYvPk;P)O1+W?)XRh7lYT@(O)L-7(6D(j!)3TVBF1p#8nI+Z=FqOrgkU=(FeUdxY5%NOg2#I>Na4a-qMcGHn-4qC}oOw|vzD#J5R0Iwlv~xfIb`#ibK}yo{=rWn9!rIEJ%zmsEROeXfG|Hb1B4<i8I5(NN;k$w(PK$3xY#Ig6_Nea(y(^|zXR4*yhBM9j-Lt<~lW4HI0+}ZK!@*$z1^K5ui+EBaqU)w-gj)VzkKvj-<{mcHkVV1YY*+nWn*@_%A!H8#p@7ohhmgLx)<<!@8fR8FEI%Ur!x~kPD<Cmm?tyHgq)7(iz#rhIk_|z1tjo)Oe@|O!mj9gvPM|6u4t`68=M)T~EXXtu%5HR~@gkiMP^VPR)|%Nyt&b*gdO1lJxsdh{p3=JLCga1?VsC$Lk?_O#{QWUH5ZH|Ip5nc&ZuP_@i#d6_mrsLg1iEzzwz#dL*b9b>`Gaw*6oI>-NVdHI#aiGjo-b(G2fr`HS^B{za7t@|Gb<RmkiFAoj~{x%dtKmUSo2{h<!2stC`9v+INWIViwu#U0IeJ~nh_voZPxt$qlwxtv5mK@MXG+Ax@KfA6Jyd_8{5011tgfcDv;LJlJSoRvu$64DaX=lC&+6jzyi=Meuwj2Zq}QXugzxiF%kgt-;mp)+FjGTA-X?s6}Sc9J*v1EVO^|2N7!BpHhR)^ac=Zogq*q0Ued5O7uKehsj$$R)Liisp0i0ICvRP)P2Pe{*0MFeApzq3@$12<U1^}g)<bKq&{_jP&b=AgvTz*E)tFt0$0ipcY5{42?<D&E`HQb_{KkSB`~scR<<yA^P1c<pG?>x+BiwcdHM&k+rWqt%X792y`~;Po7BN;22|VOQ4fyn3G47bmGj(aC3<*mBT{+HAGZNnKgQq2P%!}enNWzfDh?q9bs%#4}t&|}ICXds*ckqGogjY>URkMK~<3%uto1<MhO{A3@5s?hAd8I2AiW{Y%2G3)s`nyCxDVHX$dN-Er{B@7XIgvN|9p(VYx~MY&IqC*k>>xtBKdc=HRoy3&6F46fM3nRwDVHWA11@DoVvg6dyP1x=013lV`CI5k0NH*>CXfV0q;siLh8sjqGL^j7E#xI!q7>gDC0Z97unTXQNK=E*&Zn8>l|Ky7O#oP^KjD|Ic_B?e*sS)+>3&vA%%1Uc{iZHrzW!LRcPrPl$6rJVJ@I0UQr}%SOymUi%Irh!@>r#%!^OrW&5BlA*-HN?Mg^%A<|9P=2oIs(a`<;tWaIm+qa-Q(or7cJkK0zuu7_j=@BV&g`72y4<R|5on@oosb_!FY$FsY73bQ+hc{Qaxg}CO@bc8El^nbHR-Q}H3*473#mgkl)ZP+A*Og>c1hdFa+XfFtDJ&a8N`1Bwk$);dPsGV1Vo+GR@4n{5qd8o<W$?_M|7A0zMbqj*qW7b&SX_<HX#n9JUiVTezh)zywB#MeM3_GGbm^O1r6vLoKy#9b`lnyRb5l4%fQuVu0iEKiZ(ufGMJ|a(KAb6e6hU8+H2!vXfguMW2Fr=$sxdgpLaPm2g;3cL&ym{n;DgRcaebi?ZD%**tLB`<!v>IG1M1y)!lw@E=GjL_;DR?hl^n*&*|1{P)#=LzgwBe)6qR*<4L7bw1+V$9XW2)s457zjr_0a^TN*7g}NpG^^%ZS9J`wZ@}mKPZBAIb*GWI6&vF#^{?4Sc~(3t!IJBMsAL>#dmCRop2Q{6n}wx6c<zU16(4uQ<JzZew6ftT8>Z{@5Ml?wdTz$}9^yE+Ard5J{veTWM|&vyOA<Pu3Y&7rV`93FcF^J7dn98pHxggR%WsvK7z6o(9_KsGnbyZJzW5_H0y)+?(kNq9zA5R<y8-a0g+YQRrqc^H)g^5SFt!(^m3l2IQkxqPiyGgc_?=UVUQZYgPwn>ytpj&|sEmkucM2u`yBra1v^o-JD)P>%-O%4Cpt3&2r+6-{8$HoZ()no4KQ$hR`nx2W3lwc#(%Ru+>@nNK`rrh)ipK72uD7PU-Q0=LpZoG0@{Q{Z?}7$V!1}zzJJt2(_@Bo~$4Prf<2ot&ZmyXF`*r<Yf?LmJIyJ0lKe<A1uHMO&h@B&r{!d_xWjrLFTm&RcQ4-2S9BjT3V8n$QG%ih6YWpt0-V73PAAz%>e)cks_jSQ)T)dW6I#ZM|Vul=0Zf_yf@~-o6k<tz4y)^^nV{6d?SkF%0z*jshFv80<f9zT)wEuB)xTq2~y%VtD9w`h$s#RfW;feb2=D+JzGRf!g22(t>NQia(Z)7mx4p5H6YMQWSSKWn1zQ^#~1lET$WG1$m@3Ddq4P~i~U^g?=I|S`0v5j58Ha&eK&G)?;CEr!`;|YE=vjhxhG|0Xz5md)97S`m}hYDSHU0llhLu`eNf8(_}G1XuI0lR6TDxhp_A~zPjD`}dnw%)oO{?_0mdiYo%HxFIw;@243DexF*7(kH*6zAl^T(%tHN+gr&P8;1Vp4FL_s*s)&$Y6fDC*VSclWv#AGAcxCl{HjIE^e0>H*?Yp{;rhk-JIE<&BpRjFLfm@);y;9#Z{MO|C=Vx-B}BzZvS=r!5JJe?2qTzYvr^kQA|;Mu8oL|URI2v(VL)0m~H!Kx5NX{ee2Hgj%dOy4eSahnu--!mliK}De4q7*eL%}JWzP_;~z1`SFxV{)d4;&=dfMjMF(>&blz#*|nb52SpySSp~Ufz=u)2OjonRWm|-4a(c5<-(TRr7hJ*fPkr{(s~Go2{Ogv^YW2Yra2?{NA-b3f>Fn0DtV(sRmR9{P*7eG#=JkFaS`_WhtfHL%!I_gw+!9Bm9gQ3d)@Xw=OFxuv53e_SoTU6opkwp6A(NkI0}cz26!E_91|iK7#yWp=U<2mnxOy{8^hi}jeMdLz=VRNZ2~cA3MLEY5unl&GjUK(5fKjz5e!qK+6bZ|1`?pMs7^9E?00Wvzl%;jyB8mX{P_9#YZ#-9P`caacL)2Se7}-i!uSuDUzGe%K6kIV_dA8&%`xwDv;X_(|M>Cxw%@p5kIni0UEF`q&!1#|yssa-!U!EY3Ew;XZp;17!4_rnKPMSR_*(P^-MI+aV}DzRQXB4fZ(R3Xj**{hMD7NaH!@sh_qG+4@Z<9H_S%CYdg}LWhQxIyhlmCTO#@pL%bS;Z=}30lsxBL`8&>lHqnPP-N!il5!RY7!eOP3(e%tJ4N~COlUff2@M_ZVKL^>H0)P-6&8@5ORCdHmB=~7il8#~*2luD(FI?(NM`};xn&pk35kgzy_VBtW6MZXxIpU3z9En)X_DAoJ9xUwIri?5~Q_acl8_VeLjQwLU8K-Ck#U;ySQPfF=sA+^PHmwiT-H-?QV6J2~WllJus9Q5S@KX~fxT!s1dD87>vT{K_+Fa4v{(X6QBO2uTF5HLP&XU9iks){sJRN6=>Ni!)^Q&sYiU=3WWV92x)rHxD`h|@!;;(JgyX(kj1j7)|E%u*qSZX5vt^&lZ_WHhLb1ct_eF`evE@3LKZbT~R%^ahRz&BSV8L>O?+A<A4A>x;*_uw3f}MVl8(C{`ILA&9TQJ%%A71qEEtI_7_H@AKIQav<mayg$a~bqLwb?ia#u*8IDF&9FHG;d9TYBiS)1y7l<(E_pro-q05^-pu^2U50|<{ljW_W4ps(KG!8L{t#d6d2T;CcE8Lo<GmeMLqvA{3Z7*7iN4Wa{sVlOd3eY$^gNU4htD<hTkyDZhRsfanY;~!TDo5M&KmcB{d4Rx(m9iHy&V=EL6SQSL;v1R{%78UT+4_50Q)Uq;$|`*cX=~M-{=$+6blp!yWRdEA#v^>JKF)tx33o>I&2Jviin8NL`-ye|9xTzI*jc2F=XbCZ!fQf0nGyg1Icp=2?@Ib7ts(bS0f>L>mVU{x3C!rjb=iDKm-KDgC+x^amYj{fY4+f5J=WxVnKn15eVOipmBKH9uE=ZxgL**33ZEI8am2B8OT(V$=q&J0s?J7I~C|p2i-YAp&ESyGqbQjK!Rd{F>_F`cxYJgrh-Y8KBlQ91Qj6}BAs~wsn99X$p~E&962OO=xQSh1Bo<Cq*41gshR}5H!nsxZ?07~q_K53r+fpaPrd1NS*(|WOI>zma5k~=bzRqM`j>;%g|qR#D!){&)<z@uoo(#nq4cMMV+R~?U}YweSYaoVYD5E3KoHbvF+`ry>`VxlJlr8P3^vK|keE&ypb-s_g2}**r>bX;c(@`G0`ln%P(VaPMM6R}1f+p@CK4m}i(!46lI{I%7W@6}xQ(qkGS<3Lb>(|dQ7Y~25@MA?&`R>&sFPdNWPu9lB+P4fuBw7qNh0C1(V;O>)>ifJcpFtiMx2&;Kuafum6l(zWuo0E751uG5>3}_!@6TNFHW|3si@heDYkAbK^6|#cU&gZi#hL=>cH~@^PU}S?!0V&EFpLMOOKKx2jlQaASsDb;kJyX#o=sPB`qoA1}myWZ8Yb{h_eYHXb<%wFV%Wd9?@%KZfr;*hn6GjFbGlSJnMXP;zfP##?IfAbw{4MQ!YZ?r6wKzl(EQMVasCrtd35%reZU5+PvH_CUfgjsjzfj`J(EYVtp0D+{f#>R$D-&Sp#`d63SNBbx9a=RmNOb6ao5e0&!i=@wulFikVK>WWqy~VJ7ONOtpY1nG{ExowNl|+Du{kVND1lb7SSN>k3VDgd#amuJJ5U7&Qu%mZ)_0I!+=20tF<~VHhMH5r{-0fiw-HERBBTLW|MIP=k~JDHc%?DZ??EVFm#L1OqZ60|^5HiZmx?|7t)n3z&k_L@K9{c&;{%xGRSYC-*eI>D0RPVTOATz@GUhp@zbI{FXEkzy@h#wo67IY3gUbxc~f>5zTDOxq|GiB1Nf+*9B0d5QlC7fp2OmJ+_u$*+fM`^(e<r3VP3GGRk@F$D+0$=fN1t5?COK`2vlc{>CV-a6w8RicS#_=R?x!Y?X2x7hbdw64>#)xManAGqG&`y<Cr$RP+)i{6OPF?=$9!hLmH6PR{HsTruxaH2%7bLfT`;?UB4{5(a9)Ea;qanPN&l2r(ybrQMDxG+PjvDj0h`^_vLNr8maV$(KeJDi*oEi+*^Kp<>5PGNUlzG+;h+AV!x-X0_3zN(?crWm~HRJOYb9k#FGKK*8REyXCe#OIhifXZ8wwG+c(N%o}zvOiet(5o`f&n6yevJqC}HpobtYElR>AazZaa?KcdVfpV++$(8-l+)pW{i6_pXG<CukvN;VJQEWWl64)kk`7&8Amb;iyoV19kDk_e2%SohJt&i#F2x_c6HrN1MGS%2*wwGeRrId_cc}-G2T&1x){OTf#m^anyd+V(a^T9#~0%s&JIf%VoDFoIsQ_<XUrps@t;vmRN!pwD2kti_2(BvO#fw*GmqX1Et8$8u6&1~uKR(&sztTaIbQ7XUPV)f8_*$h!WKxZYPOZ3k8mAwie%@%KdE0PMA6hp(U%GowGKt-c6kS#Gi6LNLpPn4VZk<@rmo`!32QTF95M^OK1OF5k-La!t%+3y79=BszBK;xe}9%z&xWR21zE1rk`OyI*BGXkLAf}iazj#C!Pj|gltshIZo?<1kms@{g9qwc)2yb(VEaloD+0n<cgkl;@?dnydSkQj@gQ+9E#@<LDfp~Mf<WH#Zo8XG|8{|X<XKm$08>!PglOY4DZSbe%IYjV3_p7AfbWhUu}_C^V{vR6Fud9A9fsrgz*Qw1vIfw5HM&+GJypCR@aiWY}Q;;Z`ES5m)n(g*>OOaO3XRMfG>o<iwomLA4*1!pneX<Y|T)*ZSK7z6TiA1zev$-ZQC$L{zG7nJp>R18EHYO^s?nLf<H!0}It$;=5c9X3qKLZlXml0S{nUP7Qi<`x1BPJ?cs2QAYNK<vClT(JVx+8GMnRSx8a%A%}hMFrhAI!R)alskmf6VYqb)sXx}Hqxkahe%_gzzCInhJx&ZD@P#&kFdWL6cV`3B`h4l*}*?xZdaW;+t=JPaEW*FuA3<bVG+EYv{%BAMJtywYi!#V*63z#kg}&DP=2d(KvmNUKIl<d=xh?ZMO^#|V{5Y6Wr)ndD4@YfBLDC4LM`YhL!Ln9|EJv<KPx4wKS=1`UaxTD9}N$odjFp^AN<#IXws<X71yS-V02xnwB4q=Vtx`qiP3YYz}|Mk6mTpth&YQO4X|pyd3^$FdiAjAsbO3}1o$B1WrYN_{Ko`_r`To~P!T-}Xl79=z3hirs?~e|H>}4}n)>%AYW$&r_;MZ<aHul{TmFMmQ=}xw19A}q06(svW7Q=mr%}zjs5;7wn2Iz;|Eiv`7Zfzc{zbfqe}^(KOah%)-IIK(kOsly@Rjwtbi+lwVVe?aba9P+!$3u+uf{h(>$s>VK|ED}2&3M>_@EZX30gmT13$guLR3wb0ZrR0_8irQeJ*`%^@#iR;>vDPOr_)ec!{V-eq+Q@mksHts$QNMn1apZ0>LFn6r^-oA!j45NDna7_?V7yB=Hy72%|DNN1P;xU3OKc7*BDoY#MfDBFvt6uSfY8U}dxET^F)l`iVg~;)Wy%pF@G-w1J6#k-`&Dqv8aKB>Eg~4@vqk0|LD0en$Q~>7zEw93{X~m3NH5WF!YZ8NbK-*ZEot_QP62A#p!0k|#)hGdl8v<a2)u4o1n^jpUbGo%4{KfiRr9_t0nYvvQMEL$Fkx{4gGSa#1*NP-E7jTwI(k7@hl`)<=a*2!O7F>w_9Ds`LHOWb4P`GwEfEkz;aY%YnAc$yX-g;AuG<G4e4AU+sxJlJdL?)tv9LE_~~$NB9a8NCN|_+Gt~?fwoL(E&GK*1S)D2ACT~ONWPeZStWs0iLrEiluU=vaAtb@SPFMzrG&_{3#F5!$8`gkvrNGefvo$}GAy8h-`J<%LoA&BV@c7n6-<QAC~>&P(@*N7#4A%ub?Hxljh@c&8Yyt%F46lMOV~~?!?_9gJ0YWd`J^wtn&A<d4mIQDRw~8SS^~f}a|U(BZn~5{lFwjKp)pPI&^KwYlzI0Ksm+4$0BS|YMd(d8^sEo7Z1G(-0KJH1J@t({6}_c*W1fPt+7VXPfsw3UX&J2krq->Q_Ff`w?y3;@I5^EJuqk$@PAV~79)y9ZRHCWHu4h-GQas)&N`@|1ImKn1q{tP`P0HO}$8-F)qBFLqZ^2BA(?qi#Ev-<N5GSQm#kckfKERCGG!pg2HvNpj$LCZ^#%o)@A5x=NQ9c2MFeh8UL3JH&3c)3Us2#iLRdYZHW$%>ztr&W$@C?Mame0rX?Zit#Pbb51048e)aKVexi=#CktsR~m9@m2Ia!!-%iSgkV5(5ClQRkEvJV-AMs}I<nlXH1&74W6~{ua!d;r{)=8J?w^HZM{4-j)cyopopHW3{9~`yn5+SDY0*)iDZwfA%MOQ!ALK(sM*6Vc9aX=XJPc@z-u!U}@EspB+Pq2tD>CwnG5h7e#EElzlHG(K|SKaIkLJ0eI_0fZ!^OQDoqHJdg)to<4*%^PvQ@jjv(h5uzDJ3BodHRx^}+4`qRRwPnKaPApz@zAyqM4vZDxJp30S`{4?*DTAi^Kx+h1I#5QDd@xWO<O~$9?wLAb=ys$wvhHqCxr7>@-LA(V(NfT3C=E`DkMmO+$2zS>M6sZ{dxO|hIiFJu-%4hp7*~<&-COYjD4SSs)_X)%`zzNF3JL9x3W0ui?M|JH4U1Z_i#Rbd!1!l?@pwRf6eh^n3Uc4xN&KgR>a9Pj_4X-p?xPvKa_rs(L>;>r+G)&69RacS)`#-RsT;;;ZKAqaD@`)_zkIdfCq!zhMzy@SA+zu!QERM<Q`kQl3E-pYNh-BJuZ&-|Vr(QY@ns%}gl9?PT;}*?^f?py%Y5CLyh$<U_p$Z+kr1Ur2i+8ra_4lD0Xk*+8usF(Xag)r^(V;x7D=Q$X3wYK0s&Gh%Xp@h>B)E!_02L3AZ@Ad?QTI4PEb$DFg|7G(B|2h5!eW4V(SbD*li4P92lLY#m~@5n1DlQ=rodQuN=Dlf(TD&99Nrm9VD>7Dno63BwwM%fId?7ft2IywizAdPiA+YK)qciL8-bZKGiXn6_>#Zw?(o5A|CP-BFrmo=LGIJU8YMkB};$3s#W`7(lpU??zS!6r__xHOF)q19u5#2<zNn0t*HKwc75beVZ2i|9`{1##LY{{^X_Jl+xY)V6+?U!Ef1pk5aBRBLZ4^X0oT?ADI0c7oV6AFcl2%8f%6mGaM8`iYGrdAgM9$v4IPP$(7b?WrXI8T*4_U;r<<R)ZTxE!FRV1S>X10eY7i9dk3dCVzGM?yYU*pT#C^f8(!5f;ssB@@U(JNyUe!MZJ3ezP6FIaqh0<uDGH=l#&u27ITQx*LR<XjCM#w?5V$Q}wiSg-4^;Xw{+2K_5fCwAFJ?gnc82z~XDS!qge0!5xFUu@ROOnlze6`EF$rnG(xRA%6;P`R|lx}Y|63BiGh$WgNzAe=dokp=L)g8H;aXEwRWzHfWQ-=F@DD}+WbDRS_c68NO(nyTi1>FKM8b$>&p^e#&Q{F31n=|!Nyymg4wBST}<|x{J=Z#aS-rE#vOJ@)In`k?r1UK!1LtO0Hq~;@p;+M4FQN|)~MOEA1z@x`t>ojIIwIv~7FF=4HIdv`GTvKNAR<S$d<w^}@Dd{Z{0K{iOeMqhMR|(9r7H9eibFQ<<v+peahE%~$SdK>8-i9$@Hb>a%_%Y}}bS?{GZ1)l#!9ot8MHiTKr@Q}DXatr{9HSVw<Upx<6wisoFrTOi&!?}d-S_hO5`Qzz)K$XpO`rrn%9u@xO~ljzTY-zD=+(>v0FwLg6he=!1L8q;g!)HCuCod<nKCzH!(`g2Uy>w7Kbp5HcUCTF0QW?SU<IsV_QK~ZhE(CU(G9mJS_ls+($Mc7*y-c`_*$AL3jBWG0t&V@?vlW9D!X^|;+@%y^CPBJiz}JDu?4u7Zy(3=1CqfYZ^I;qDy#ZJj;EUJDsPQVyRNG2w0`%{E!K-+7G8I@3iHy&g+U=^Haqy~o4%&T$|ZpPGz>kN??c?w<?S0$mKv2vJJ5YaAa(ksGY38Sj)GwS@sE~rF#%;Smq3y~L*#WD;y<bfjA}yNmrj1(+ieWxyd7uh$p<_SCqDSd>_3oqJ0<sDDutE%?^M7bB7Qoj$?po_V<3&g>t!q)2tvcrFcZi;r_F3Yf5<>GU&!2MAW1kI$4V^iFUsSARHjG|RSJ_bZ=-cGVS?Q5_-bgFTvmM^<u(`F&=vW=FDh^|bulsImjzG=-*Q$P6f9750efw<*#Ijb6-90U=`KZhY;np_l15>bc;N&0^Z+FF10wPN&32<n$*}AfNLnz$fg31fH5wmutK~?BqWeK6P7l)v^AqgjF8gzK_Q~f&`*7=9boOh!kIuO<mTMOiC3(mCx>d}Ln5Q^e8Sa9}PK}vi8oiK$P}F&y;i0(Z$LYIhDJLEpE3;E#`(Cp<chNKtOVf>YLxL%0Dc1B2d91NMr|oIZ^wSi(=Q=hs;B+Z-znW>znV^wvRu^n~da3`2KL($X(WZKJ>whF{?a7GhCxtw5!2yQKOPkq7bhvf9_DQR3BmCAtd~VxUf^?wJRRD_AnIWKS4=)xdi|wi26>tt7m|_t~p<<prh)yox-_hO`lq{lqcx%&Pio|-5_5dImC7m0Dx_JYGoZcf~U31wgUUTA5W7>1!JmqOkvSIR^bd;NUa;e+)dqzU}bKdD*W;{+|8y3-p20^_1@4#MkfUVNL2Aul>R^37s9zG3eN%}t?@tH|pCm638vEw;;KgBak=olfVA!EsjkJ_O=LF@3K06HsM>48SU>>mr!7`M2r1N=XB4XOig@tTsuUEMrWQ?{p?q(4dNY;u~Yzj7wJ0wA1<1SOWg?=C2!B3;@c<PqvIyP>C-=eNB^fd>g#gNs?}@mP9XBT3;Gd=sHMK)^{15211?3sS%&a@!0jl0yp`fC-DD^^vm5`&#;$!-lDv2tbY#op`{s;rR56Oxa}-Imb!Ljusjnp#cD=5IYgu^LFBvc2?46(>~NVbd0Xf?t`i7=DQUADoA`U4`lzElPLq_GD(YE;1|DS3>|7GX&QPQL--k5LCrG@T&D2)6z*x3N;FwvqI{XZ_C1wWyP?dOk3Cv92bK09-8XnzH1+<}vvlmqCubC(AOrXKoJOuDyQt_i5>%Qb(#Qf(JD?T%zm#+B>P882Kre!I?uHIb%<k`O$@IjkMAq9LDI#r9oH>J=4VB_WLQw@LyYD-E84w&%_5^oldVXyjrZlV}@!4lKax+P1p3!}C>@K^fu9}`IU1f@oX!6Cy;H7k5oF^{bZUa3^^eeZh6#os<@V6l2v(ST&XArplKh{h*qyu2z4+a<)#L7oN?)!SPuOCoXnp1WY!GoS;L-C^@0-V8}``(6UMwA=CXb-u2Hr*;+G|8oS{bwvOW1O3MKpjN#9ZKsXf!1CIm5y>>%pc0wFD_61%|YHLmWTd!bqNQxTTEqU4D2emv5bzr9z<%Y$X3d2Nixvn!@_b)L`AE5{|^>@H_baM&{C;EZ)G;?(~J2uZXF>TGc2SUD*ndJ4@v4=F2@FB6#c$XBMI834EvoS<9>!$oE9_7I3_4<y%4nO6KoiXRzbUZRcz2!IZmf-Hp8Y$weoxA=*VHFpSn-YwCm`fNZZz;SHUeTzU2;g#6)pfLA0(DU3*G6_{$)rC{JK47C2P$Q(>~;kIGN|%_273lPNRC6WPI1c&tPyr2XcoprnOj9g(Ente`L@I4+O(=zIqeQI^CZfCM=_-kbT*bgR?)^4ne#06<U`LNo}ZatmtyP=Bynp&as={8EJS3!B;Y6K(k8MY{!-n-mgv@VTqDlQv7WqZR2(*u=NV^n=Y~7EOlKybH9H;91@ob=){nQ$?fhMYQ`LZY%Ko`whj{8jBKrm#C0>9>=gKZXCn(cfr<;SpZhWt_K`l>V&h|_vM^jXj0dEY4eSXb51;ybT$S7)~M{uF@h%xqsZ=e*;P8zc_z1<a%JwH%P!#yj&Hls&RB6qV$zW4R!s0lyg$h-842&z#DDvF=6)WSxk{U)y#T+gQo~cRfRwtv)Df6%9yZ4{h2Y9*asmV>PQYp9F)3a0ppG(dJwg!+-W%2Wb7U2Z+nPqOVc}9oy36%sI#-9WN1$oo5L}MZw~^&}+6qr_)t}j->wFJ!@d~n6>BxOGqN9B#nC=nT^!*2Yivmwb6wH7wf~6s0DuAz<!cj|A)cC$8n<uN`VMA4%>*$uEaoJ(kSJga!=x}OzK!O+^`x|VQ4Y`vQ_!CxjfRr78vfF6x&oS|G%;-5rLW@ip)nZWG|J%HEnI&3QCv-RcfECVJI>9KX@vK7vFUn5&z>4<bgTdE$B6x{VF*Kjj5GJ;;m}{5<+UuRZjL2&bHqg$XVMh7-DY1k05Th%cQMg`sOpEF#%2Y`&`gxs^kRtW1)NnkkEQT=i^*+ds6GlRX2aV7+UZ@G%y5$&n6}sqxzpislKm=mbQ$I5Yw`SQb*3l8Q)REO}_IG5K?H(@Z;Pwi~tWYo+;5%pHf~so86M@j2iWi?srZuA<;jNDRc2ag0uBiyOWxCaO0<7OTUytWdiHZA|vlf=O4&sk<b%#c7{eM(^p6Ddm9oH@6ir989wkt!1fqEFa$%9JXg~|YiYK$^k`s9Hgg^oHKrR%vaH@~Z*G%B7*l6(M_5%kR6vCTv#4Quy<wP?k=KgUW@bzjbzv@VRklPHC}*I77661CoW+?T`?FN;YlhG=Iy4&^PbH1*eRBa)#hk-IbS=I$_D=MZ?sfGZ5;A6HntFB6kyxXD|wo?nu&F+kBJBF$y-V}lAUS5MTGoc(ErM<+YV{o-B{xa}8X@O*(b23ebId}ndo%ZAo_psz_9%!pj)FiH&N<q+;SJ1IIM+)7&-GT}${KiSW!74w6VpDiH7ye8qwd0-eO*Ot8+!SM}|bWTEbhyNGP+lL@|{TT0I$A(M1EL^Kb!?@&?WK`e~hLNi?d@j(Z0m*t>)&TnH@(coX)R_FEa=aVq%w@s}nYeIlfWCezjY*y%wTVYOcGuK)uk?nQSk@=?Q>S>#%MHl*6z-!DS^4o*|M{XbGabe;yasXzhtOz&+?bC!8bJ(9g?GoOfZ3g1L*H-=P)GGutk}Q|v@r!mXmDwD8Yw^*{GKKjbG58rvCdPIoOuBZs2BJ{CXJTv!brTr?0oJaehyS<{opD+pll4=mr!M^5(Zq|&EDN0Wywlb3-6d?E<bW}(##v>8u-D(X)hI_F@#8@l1zvdFgxvB9pApagGCyqg|U@m(sne~%RZ+X^};BbFbZk^uOVGLD${vNYN#09W0>-g&6dxC*aXe7E73F9fK(VhM2rh>f(ENw9Y3I=t^{~Mi&}sUX9YUBLWRYze6JqZ>4rq8&&~$FQ;+8*v#F?V9w*s1=a%Pw?K^I_^2xDscVY%==%s?u&o$~jE2gj9tKy8Qm%2YyufIVd9LihW3lLL4a~jG5F{Ymkv#9`5m>j{_x<k#4%d%a^HWQSgIsDOolXr#$`0Lql_w7<dc9?=YxFA&%F&?-A<a4C{IUB)T*vX~o=greC$`c?_wCGcSs6c;m0T4+IqTHbE9?vr<H}+h|l2ByZln+TiZJSZI4b8J<c_)@(`ynY0YA*+?wh{Wvv<LGqQ3Q8wAYHesy%c*YK+pi1>7XyiX8+y0jKW}SIc55%ppEgf#hSY`j@w>|ZL2VF`h~YLE(qe-WIY_F(HsZwHO>`rS|Iyk_sq%tt1bgS4L{!-bNE$QFNVA!)k-0ryfqU>;K~G|D6Z){V<+OvFCUUic$)AyFdHemg>b2TzJw<gw`dFErI!u>lOZf0Hq{c7eis8Ad*ZL5m=?s-*l$JL_tuvwTX|tE!-cpD3F)FQ%r?sR;u8(s%kDmT(hgDu#W!N9l0@g-!2-}Tf{yxaFbB4E;rp>wN<fK1J$9#jZC3S`)A%R~gW|duS7>Jn5ye#o^VNT)GJ*Ek0&4{Y&-g%K$(*r2Lp4~ZXHf<<YCC0Xejs6G?qM0c=zwA;uh{N0EKCN}U8p&N(`G=FTvUF%?}1j{-V1{{!mqgy@CL-dFJfx~<K9I{Q#2$0hX7hM=#=pvdP)>tI|d7^zYQs>)-kI{zoz-^coeZ23@@XxJBN}KF|&5?zEGh$QYHd5K=eK6QlplK5c&Y(m$Hz6tWuEG-PePuKLuD6fhcsm0gEcpXFUU&uL&3%_!(iG#bm)YK+;LdBvhE`uPXwuEhy{rv}}g*n9RK2eeM-hx<@WF9|K$S2eiO^2F`PGED=n(5bve{ThwGlxi5}g(s#f!Ar{EiG%V`Dv-ZqLV}rMxIMqCUD|zgv%FGK@vS!PvZ>Id5u-5?OzN}=!F9^Hay!(YQ>wmhwY9>x$+k#h@Gz+K}!;RBBTB~3ZF7XinKQiIZX$YXe0Nx?vd+=e9D)CcvdO$M*BN^r!xg!>VIMZt;->ihVz#4~crF+?W$NVenPMO_nJ!lxC=a=zw=GfiNgb4I{sj8yrcr@DDL#k@@l1n6+x#D-9<B=LMZTfkg>DC##hRBY?2p|-R6^9pnG6I`(cxV@K3~o#^DM{9UTTs1TiH3xy)2E-08GF|)_;5x7HN%nZT11+;@dCWx2(k#+*{Ag%4{Q&+Qk+8Tq%8geV7`QHMa<;L=p`S<26dX!GkVDz3cV-zuYo&UY%Vy|mgC`{ePDHjt1X%ug({*4EGYw{iyY+hA3xcXodvqKm1OOffgO|7;Tcn&1pQ7}K(*XHDpc<*_2j6?(R@7qpcQgo0CDCGksS#cx8#U)TkkC&T_P%yr;E>JuXpLU%UzCu)==AtXs4sgCr<YF>+0DMqyt@fKM;Y0-7r3?1kzt$Do!@w=2prb&r}3uu(c2VyV_|*=TjZ1Vo3($J*(O)u=m_DGyF%x!-{i}dU#aUBO|9#nw8k{yXQh%+mwH(d;^}5Tf}{5jIqO_7jekq@;L5uN{q;tvCBmY1niQ`;Xv&2eQhcKK3!~m3;?bF_xaW4$y=y9Zx96bO1aQHaZrgaZXcM=`_4k9Q%ms=1y18Qyfwvt0zT`Jn}dCFMX?qoUQN6*mt973Y11DuuGvGrWyp|J;khpVveNmqj4(Jd_$8?X+cPvEG>1IR`LbeiBnW#$ER>}*pu83D&j@p8WM-TEOS<`$As=DpuQQF*ERN=(D~*LqNJaV-%pH9SIuc#6`))R8@GOBKn1VxghycrJJfayW2i%qf?+iG-!^fkP^sb{^bv0DUh&=^nGl*z{mNV6^G%G<?sK?F@_O}gh&gmNaZ4gzlX!>`&3UpWrE_W!G6Mt?Mp@3?p7{Uc0fNWhVx=05Nq2$l^|8ZCvv}j=0uo)q=N0~pg|NqH;%BP7tn!H3zmZ#VX@}<V0&gG1e&&wc-y{7Ve+AN5VzMx>d*(FEa(ZWH5NqDm17@LeL@&4qnGX+Kx%`))?TxwVGGToN!>Q?N=g%67NUN1-<Tf3D{RD!TjuD=!QRcp=;xxf6ly@D}y?BLFi$~wf7Yn4tJ?;pZCm^4@kR$JHAhIN7NqqOc1O#fXT^J`h^E1Z>c{!AEY4nJ^twz3CaJU^~Vy9q?0=hIz97l|{x{XN=25+rTnPNDdzN)U-_DN@rgYC=yOK;bHunEh#7IhHK44eG(ZU>)(rChSbiB(QnSsM|)HHpcxN?oPkO+!&y`odusdaDWdu$L|F3%@u-*7t9U@#CWSnwl(f>_nLx4zc$F@(*kYK`6}_N=;!?RwlD!t1o)C>873?fVFu;LDJ^>KJ*Kr__>Yrw7cs%g%uRT*A3mHizT|U}d+%!5+fKr9StU!vgf913%1fH0sgfsWv3U^ZzRzIUV_eDc2Pbw|$v%3>Q$QALhlaPr4+u!@Py$eixR&*m{4U+#s*bB6r~vin9mhBfqaR5b+8icb#Xze^DCgVhfl2R!a>++*>`8Zen@cI0)JjxK`S{tbHceht8N)Dt51TTY`Vd=G1}~pR6Uv=9ZA!rmpSj+n{?g!jx`IEqeXjAr932#aU8!e({m$ZcG<usd^;4?p(;}%?nde=WEKkwpV_NG04a49T;cE`~$-cI2{p5hH34DKnPJZ-&0vyiHMh$#wuuUSCvo|^U{w5=(Cz%|v*U%{QW8#Bw13PUy?iK>7tji$SsSfwHo3{g^?{PmFS3Ea0{KXLzn(_?VvNP?qVE#sN2IfyP#s&jH!oZW{u#tIa`FjVdlEgiKI#g|1hQMTa?&7{x7&5xi0QR>Bz7nn;V6(`lBiNHn2wV2hTtO;Kp}}UIaA`(UO^M^ZxDW{ZQY(B#L|!MBkcEJGp8Et%BsA;-PtFA!gA?+Mgr5~R_j(W<mk>?UL6>>Jg<wvNhR#7?5dl@PZZeDF0E!!9gZ}#)M-(&U+`u&ia=2Qt;PSlECzrOZdlJi(i~(eFBuml3Zz#$Wpgsb2()TgBvJ*`k&G~7=0TV7hXV81x<K~i^5%j9n74%TQW7(5I8oK}KRO(e0C{|JT2=!O%m8QlNtwXJOM0yc>**q3f0z50-<Y+BMxd-E2gSs)?xP-x}r8)lmLP4?=I7k-~-=Mz(cL+#|NHy^+fCDa9n{wqlC$u`@YJ>kM?td4w;*3c?ki{vd)TZz!J|^S3*>Msvkfw=m1#^{ZAVlS{hVj?UA<6wvx6p$M)ff^CaR!ZI=k{Dw5(;dL7s`02WtrUdzZbbX?tn|H`#M3h&Qf~saVL&@ZZ13~)|azf2OA-86Pce(hbN@?GA34YPC_FM=b~&WjRbNPN=F{-<y#I{ZT!JtWD;rx3yWbUkD>^l0>zj|un57;=02StSU`Q2ndD*WeDAwxVn<jPsbzG!{IlwgmxtCiJDOsq4^4%y!0^)-?AO-u^>R^vx!PXmiIl|t6$bZf;BfhmjXb?SycnMDUJD%IY^x!dMf>F!(~mQCiBYUrs+?ZhdOQ%eTZJ@jP(lrm+Q}mcmS&c$HVVrsNYCKvr+kc>JBJ7Z0A!4lq*a^uxITDu+o<3f%=ORx0tyWs*Dmse5kl)IGCHBh!oSW%q`dJ}E4+FRZ4v>046sb99MYR~s4{L)PkNJY*}=Yk9=>WU<>p{1G#?h|Gp>VrQ{O(ZnbR~@1ZYA*OwSsaMwyoa(w#@0f0e&qAqUcb2}}l;H`_li9lsE$r~Uw%n?FoDABPHAmUt@+fkDfR(7}jmRAOo<pwB<aN<rO(pr9>V2@OCO4f#vZWV#qDj$3EhNq1KpIr1gAuO5NVHZ>ajI4Ik=BeHjKZGB!eD!yIRx1oh@TQYNnIssrQ3Vik4|APkV1eInn=Dmm2wk<Ps(D=O5zIY$ICN>*tLGiIh#ngi!z5kV)ZoKwV0#kqDGatt;meg?CYOjTdI(>ly&7pb@jAhE=C2N;VX3m2-=hXxi&QMxtMI>}8iNq_qU?0A?W3|3WovZK(4;Lbt01T4FOD`nozp-@Ph$I6jZQc#G_k4g?ItW~B5ygQ9zqKLmV@bAGd!axEa?})yGb`bfZn?w#7SdX>@3p3=kko<L^v_Z-npgg!Ka1em%F{?06DUu-G`%o4fD}`lm#<-aiEWYf+=wYcHTrWwWN_04`T|Wt(2V3w4Zxwse!C0NMhMoq-H;WZT}ju>u40EN-8#VNz>e!H<S_p@PR<F^Pf6gvCzW56RjjRSI#756ppiTjz#|&A2@_ltaZb6&(s0iRt4HKc{`4E~F(e*)$v=Eom6g`W+~FHcQ*4_p1`vL_W9f1iGJJ+!R6=rM=zrmkd1J?OPSCyfBadrkzm>lZ8RGs=#{4!;!3Q}fx65u@`{$aHP9eOf&^~f}ALgQiwt$n~L^7Zo#PRr79z?KVvP$z?2_np;B>TcSMZly_1sG84#%RE8DCf{SoCdVKI`rF><3-l}Hz0;{+T83-2X70^Kv|$po@Cu3d`5eKu=*!}^$^_%nv~fuC{S<qhq<po5^PivlD|S?@*-tlfb7`phZCysBTA;mFR()G2HXSRv^S$bG<X=l^H%07DERjT-0gz9s5X4PtF&H}Po_KNJ6CSKT1;%hsY9}`d_b$Sg55jCs^_mQU|$&CNI2TlH&Ud#H@@*_Npis4%i|@SC}Wl4Q!YE6W%diNRIFHEq^i?U=ctT>IpgzCp?s?1X=j4o+Gfn&PgYt!H_H;0oE8pGhsF_+rhQ6*?j%%@15V8~;IVNnzf)6$(=x?nlgN1HN@Xo~u*uvA!$x>yoYfi#k%?0<Xf-6LyLfNoE((LI^qz$-*hg}!n)9`nLkEdy_p)b(v{QTQYt?8z4c@N$4#;;P`Qiqair>Z5=SGPAJ{F5q0x<xMrW24joq^P3RT*fZD0b(G>yxIcSrGm1ahr%5VJe>4z#imqWjBD$r&J{ak~gpvz*J2X_DYfm+bZfM*N`4x3=w4%#)sLY*`?eqJELhLlz|&1lO6&nc*MKp&n?47q0$TW8(4|mNkX1c`N=I4`q?=zYEa5ouMNIB0v*{K$T)Yk%QtiMd|L7?I5Lb!5a&y8<j7!6%?7^j(FCKjHE3`o3me(sJV>tIr4UI>S@<rI2M8ddM+!*~wMpLP1uT)M%zdW_Le}d_((wy7!lQy0B0~~~ArfCEiZ+^0<V;{_*_I;Olv?!od0s<JI2lN!qOSe&hK956NnP%W?fv50($s^zEtjiTjq0l1L7PLvn>_T%sK6fWa=g~P9sTZ!L@$m<w~58!W~jFEqcl@UwPs~-zc+=w*&9#ZXC!;EpGc?uO6;59kE!N$-~gbz`5S_C@tI=h3LRbMR;Pl*eGY?x8bxIF^iot4D2==EV#Ia!>Yu|L%=1(uYl_}aw5JQMzx(Snw#e4e#2x;NoPpN#aOqK1y+|<_%=}aKFnQ!hx0DzCTs?{xAChV#62{4`LJAT?jAG`ZvOXZj7vw5I;CjJuuy~<+RU&_u%;>RumUPhLP8!-Ky!%Jg^(}r}*b+y7&Ad`dGC0?nuarlc)k4hzn7IoHCjr=UAH<#tDV<lmrR--%!>v>~E>{WV)@E9a_vo1rs~-(i16J?Fm<;!dv})--HW{q6L8_|(@1RtbE%ez>dl^fw#`MTZj0hksK$83wWL#vP`=7vD5qL}1wj8QE$(&Oum%4px@zRM-i#p_x0MR|E1?q-FDm`RMlEKS)d%2lS8V|e_T_TI4)49Sa-hZ=2XQ{$=rS0D-F<x3_WP47rEZ5DijGtLU1YW?^k;*fe%Z)(0`#v<V8k@vtV9ecF>a>wb`T=r>J4q4t0g9D)si3;BnP~<^;`EhoEVURMvQ840=H))PPz!w>Q@!ho^VA-STad}&O@Kvk$DHw86W~wSlw~#zlI_b*TfCS7LZDwkpsvV7J&1Kc`NSPbz-yBT=-MC<{-p0_p-*6wFg~jo<X03^MQs|*hZjMx_Wpd}AQjw!(N+)~@cginh~s+i>rAQ22QQm(%)$eM-{bb1$X<WZi(0JT+XRc^A)@;X%(0!XT8e+ia$cZzs%>R}PIH<0x1;+tqu|}VpjZDW=VgH$trRnoo{9||^9yah+<BdV7`!nNeo2!hc%Se`(M2b=-&VW7s77{e8#1jzDG~kT$!i%mGKYCy|3asn4yFN78%-C%aE-IMQHAt`h+XuEmKuzSKl2n#`GiYgdo$EbA)iO`a-70c<dQpZ<m_hC@2fgu6uLA)^`Y~mP7oCpe`_ws1?x43QcW)@%&`=f+ya-&K*}E70kxQ#Vk&^ZF>QkI;80zLH#gpyRHKp=!XGi{s|<ISTU*E~|0B<ytc7|E3EKT4mBP@2{XDf@-F>kKueyXX+oeWM+}T}<W}ic~+58;3g9$pjgL@`ZiENdf3rS&xyQVqKB{w02G@c!TIQ9hZt)P*~QxsA)rzYWGx2Zktp%Md9ee8Nx4BBdlgSR#oihmeMp+mVS2oupOw26gMJ2aNq;Il*RLmy@6OwfS%cmihNVeK|e0CD_<hXp|Rr$!KeTsygW_7ng7#(+$jiacgZh$Lz;^K5bsbI!`(i9)CMuZO!E6o<B+)tSMLIUfrW4CC8y<y!=-9gTs}gy)dv73<r8qdHu9`^dsIxe5csU`sPT42028J18r_m5N{l1Q+?NfXV2g3W$(MXxQluGVBJY+^N)_%1rRHF_iynvz3&Rexo5fdwP)xViL>i;abiiO>$o<8cdy7L4E_VC}4xtAm<q}a4pu9K7bVjvUBVePt%<r>DK-cOhWyDb;n%2sPH274!^h9-?@Dxr-5LjVWik#TTnTfiL%lGP+7&ml_iuhiMC={4Xajb{VpWut`BJlDnQ+vv6+v>oInJxLk^Q6-!_Q(*#3zo>!g>Uztqcv{N^ckT$9o~$|JwX%@pN<v6Y2A3pi$5eP6QRya||&P^Sy;CUqvot_J<6=nsc@96-<h78?z0Q%6(AvRL%xovkAE;4l86X(;~j8LF+b^<|tM;i{ZapHe7X{Gzv4^*{}&Qp=U}GCy-fp58;pob1ybP{h+1&~+E7Ti&rzT$vK;CRdyeNusl_?4=Q38IB287+83oh9B$R)|t2lrvXj!1r-8M<GlMjCwS8fzq69b#%6Eyk6>^g1wo2X&jYRNd)*C{6-~16=BcWe9tm0oCNb~XA^4`V%%a?NiAa!E>p8mRgqbM?i~Z+dI6qQyFbs6>D-NDFCpmyErY1aIyEeerT+k#h=NWJE9(vZ5Mm;K{EIevz(gwPWQF#@24z)@{>ytn4iaR6r(MbB0!f-S4JYz0ir{YswrG{^^R>bkR_3kbw&;qBbU`&XZy`Oh(&J~s-6C$MIQ!C4rHc;G5)QmATUt+MAJA>9_h)D(<J{49D|HHF1dNcC0{aWxz8sy)t#de^p@bmbRlc;#{7wX_HdI$gk{(&}IA{VikI{F`JH*R1{EkX)bpt2TbT859G=xV0giWY|05xAz{h@Ae+bPPY+kWn(0eI69<);me{m)&UfZDuu#Lq9b~rOJaFK`fQ!AR=gUJa)1SnL*6w=6fb2GAy&?%+Cq%TQubm7hOC0=vvB?uB~s^PZ)*2g-mCF$K#d0q66*<%l?GXVmdtjDZXfiMAP}pJLOWA3_M*YmT#hpT~F%EbbDG5+Wu6Z8jCE6^>kpi#FLBDvG)qEo|Ldhp+esyL-#mMolkE!M<E-0xmI@ybAWaZR8=_`H0_Q(wA&u^*+Kr`YBM=oHVFX$f!e;K#|(^T)b|YYCy(A!Od=r`!@y(#a>djdJ*%H=#t%83yxuZ}S=)z(9wj4Khq>>pB0`BZ?XZWm&@T_rcXVw?zIx0P^zRYgE}icH?$NbNa5H|RAU^7xMKNnabv^QMMIT_L&r%M{dch2?Vi4{~OKLu8My^W+qx~3Y?k}uhD|YK8UOb64nyj?pd@<SS1k!O^6Ps6X3#yP<fOL$}B*zJnj`SmG0R0ddZ^i(+V)E0B4GSp(;O_@==n9Ik&9o>s`-F9=cehMOOT<^t$amtOfbCpi6FzImb2Fa)Z7Tnz<86biNGWDFhN%Vm<wx&iHy>L|G>bN6d$#nh)#=?LR;~<_Le8o3sl|~mD+Q!7`O-eDf5N2n%gvP98Q;E7ne$ig3Y-&6v%wWkdHS)&1_u;*##2z!9`R=Qi+FcL$b6D$_Yc^OpAPalz{nfshvaJRH7hXz?q=+WTy`&&t{w`dVuOoruwF0;i=}~r(J*mXp~X_vjrmNnB2-Pk3DAH()G&v-Q0E9ilIdnhWJE3VMFX<OqNjUD$jR1nWV1gViiX}({4=Zo8qy2`Wy|YKVhHLKOu4;iu1V6_b1H~K_swM;ENs!oM~@$WBJ`b3uWe`pd-v&4CiR9dLct!q{{+9YE)l88AzSnh9pIqnomjMiE@dOqiu282cw~!q?s`BYVkAi0TxY7>ugxzGViAp<!2Wm9EakHF|4jp;yroL9cKqq7p2o2_x*fvtfxge%jY3`r>60kvj<Uj3v|G$b08@W(GEPAS9szZ1@M&XF8hPsCYE?O8Oh*8AR!SiN*A6ZKNdPNh<v<l^1!5>3Rh#VAWFt++oKgD!p)L;uKL9@fK>#i2K5e&Pr2JdpH8bDYJ=K#vS3Z4DYHgMU1|6w6XUqyNtonwu<4B?O#6gV*U(rJ8v5rEvq=fvG#JKYsGz5!t{J#CEJLlendV=Q{H%GXBZ*LlQ?c3aId_VtC-&Tjfo#!nQwY%9}c-xoAaEFo@+|@4b5+^B9QJ=C~it8qMHxuTXF1bcy0hOu&hG5uMBLv$D8zAa(F|@3lbFN;&4wy?Q<>J|Yiv0$_=qkPIvMuA<`+W1<)9~Fq3$-etSDKaCSJzw6YKpd0t#7#jfSGb^+5cwdN1{wAV$VlN>{BGb@;|3?QWB)9+S*S!61AqV90b3C(Z`5&5t9Ui61>vIM`<@&(FV&)Qp-G(av>*EJE!0S=$jTjs8t2l)+r&LcJ=`JKv~LNH3Plspl+>&#d>u36FYrxd+YTVIEGL0=6)uq)0A*pBj=MaWEZUl#Yb4=7~gV7Q{hrfDD2Ry5M`X3n>KPcRMjTaWEX&4=2TC3>GOg4@=g#7f`geQ&JuTtQ2;@}z%Db3cSz>8VXS~}P?_FOg!M}w_>Tw>P@utAnH&#t4hRI?b?g2p>c2I+rC!Zd456`HdC|L<Qh=e4M(=Jb^IjOeqa0TpK->#fd*BVmJ=hNaY!9PM`~T@>Nv=D8Tc^r|IlfzBl5~u<CipLi9V&RU65P+RlbZ%!`pc~~sgkc5L^u@y{EVC4JR~`T$YmgM2DuW<#m#b{+p_!3s5a<{5gTbH334oSYyPPgMYl#h!l?QzdMT2e?_owvd4&30B74u6wAK(-d|9rJhKXRSmD22Wgo|TpIEQ%D0lbe!`n#G0lcmw(tMVGnH6<=PspP82mo*MQ#6StcjTjsP@CBUQk*eLn5CnhjmON?-AQen#+B-zHb0LaTb~mcnwdqVv8%AjPTacF27)ZuF0#=orHFrEKS5x)tM6<_Exy&6z>53~!QBrk}*+usr5y;Ix;Wa2ajn7Q^LeyDRBZ4HW%8UzjQj#LV*u-ciw_o;?CVGcSCzxj|S?W5A*f4lwvET?nNiB{DW3Q;r**oxOZUIzrPG#ASAhw{}R0C-ANSij|T+WEDUWs{gT<(i8KW(wKU2mL1SuuN>yWWs_Fg*+vhkRlgoHowd(Lrgbpj>1iHXX@wx;i6(SikajJWN*rzD|VD^l^hZEH=jnnc;MWZci;l4)e3MLpW7^;*0B9#NbPjz7TxT(u^AwS!6n7@XQ(cA@XBO*}Fvrb59vDi+1DOSK_KRbF)rcz>3bUYE!f>9$e3nVxQVIG~}!05f}j;v`}5C#8_3Z2L+y8Xe6?ZW=c$c8iZ_49?`B!K~Pu1iTr$Hh~fQPIo>z=2KPj;A?(P{HnfSm1zXq{;b|_A8e~;nAN{QmCTb<6RLl$f5b0XXzNlDO8?z=U86r@rdNVmgw}ohKX?p9O_`t5akF!-dmv%s!{1v*PJ4T$pz@BUk6?#Vr5Kol=NZs~<lGe8Uq1g4Hy5N-2on0AnaBlyjf{e-pbSBd#I8cdY#`kJftTQ=DRaJXP!XE)izqPj42N!R&+7o%;oa?B-WWGhaQ#`;2%^m)@-O@#WL5;VX*wj*PoU>;Px?U2U#tZLT^dsLW6ua=rE!dD@ZqQZ$b8h;3)?v%bAMu_}wR4D};sNxa0kJIVOA%8n&GRvN0Gun|X7zvpT8A&=QsbT63-;+|D`@7xpOrq(Tq*@NgobrzEEmjZkdu<j=|8_`4F_9FTIHg98v!)bIlwNdxhj^uhIjxKS{V=HU`@|S9dBEcRt6e@foT9Xp*~#gz{D6qhSs`q_XeO<m#2FCrhn<8Q6Rtho+3*?NR9m$19<Fhh@&t$ab#sa4;YI725dmu&XJ6vvPB34lhSE622jA;@lDMFw~s^xUeci#c_NWi;_W<BdcvixMv1krKetYdbE%p_2_~mc^PY*K5Z|`i+fc{;-w?Hk;u`*;-uk?Tsx;3La&-z;t@^K51a{AmcTd_Swf<nt0L7!^MYhm7<f6LhEuRuuRCq%W4S(L4Bc@?xC~(V2yEaij)_qO}yiMg64`D2Hs@<4Pi^Ft1iaKxLhwKX8xMedR*x*pnfeu6(QBaJWq+Yek)a!TZb>+R!uvju=8$?#apfTfVHQ|QG)8HcZ+SgDLHOf(MOd|^Qi8=6ph%mTpvOStK^W(Y7zcTdpT1+v9*t=nbA(=boxOyW-2iC>qM7@dbVBYNm|2RA_G=Q)0&{YH!ZIMmz#Ej-->k3MdQb(Hd>sT0g-Feqrw8A1}T1IUEGulO^ISr^yG@o<^7y7L&HoRrh_lU|MFX--$M9X#ZZy76TN|d{jBuktu#35NhNXJ3!LO9+UFMm1QF9e}?<?G1q>2&&@(f$=;lC82x04BN!jTZ_2Y@MmWR{;u*iPhbl6pwp`hy%TCjnc#oBsK$RkeS(x7nQn2sSZv>^z!!r`OR;5(<s}`1V|hyM`cUENhMJO5TZ~f{`!uinBcWlj;w=ZcPqvXr-kY5F28sd-4Y^R2wYY0%J;H(=4LQ#ndjvQQdUuSSJa9v+;GNv@-xNg+#PVl@XL_ll>B;jROH(3!Exm<c>g%}$+j9kj{Ef6*tMN5YlZq~(f+0IX4l2HtI!Mp)CwZJ8qgIq%@Qhl$4isUbZdjZS;)tBJ})I&Zk1jzVya?xh!h$d4k(4>zO-y_sOCe+=n10Dt0ZeCKN^gR>5m#T{W#Vl<<^)-;%!#@6dY$1l>laZ5_$5Ls)#x+n=AvFAO{Em3IcP};eRjwicr*CV+HJtD>`)ZGWf2E6tkW<vl)=`M8pd$A401O>_MiN?;Q3Q3%V%4(<)x>={u?dY3mccIGB<*U?W=EOX3JpyD9CD<J7czW#S?Dz(c25lRK-%2(S{o1)ya4tHQP)k&y=sd{=`76eR%Sjw~H8aobQoTFsp1V!W&AVt3Fh+fAh1O8kC07_?9@o4>wD<N0<RB+c3(32DYJ=$r~z6~pl8INvuZoXN@9W8-+6_hFd1ZdHBVyNp}5*N1CnbPYb;Yw*m3O<Rn2ESdkllJ%LtY+o+7+sf?vwYK$i{0xI7BrHG<;#td)FjDw9qP75DdsYfl!hu1;NevDJg^r_ulm*b3;-i~9mkLEak>o)t3IGHXba@s_C&8ovfr-4qDw||DDDzi?RaU5mn*&EcP{-HKCSXRN)<A{g&k6M5V!tRPbY5h3x;vqyQ-w<ZRRACI5;`B`xY*^D4G8g+neG`_nWlyK4i`<^3`~UV6NQn?gbreNaqnD>(ikryWGPjc!*Cp430LmXij#=g#EJa4%~TFmS2nr}!PI{|w6>@%n30r%p{0b%a>JqT($V==NQCZsg?E`Bnxt;7k77SRV-3bK^iGPyrcqSd=pi1$MbN0=E~&U&5M*d5g5~Q|%0pp65HI-^q;`!<hXg@vSH?)FF1Ou>L);+n#G+GRqh_)!dhwA@wTmxhU#e%A4Jmm%OJo<6SDSZ?p1}$yvf8eS+ByO?CFL2RWR-NM#3U@E<OUK(b10)Hl}MeKyI6ml$+wWv;OKwE*MAf_s~-`x1RWHE@!2n|F-_)-$A&^RnWyrr!q@P~bCEBh2v0<V_JczgYpSBUtSTuRK(`4@f^6u{@(-7R5f!AUbTu?I%>CBNmLn<?LT+<I0U)@UH&SGFWh5|0W72}I`<~I7m2F4(N->ljm;`Si8f7O5=F}l<zM}C#>TqSE(=Kh!(9d#s*X_v}!PE`^O74Rwq2=H@BZoI>BS2+XJ>{eYJ}J&h0&xqC;=@V|p(!VGVB{CX%j&OyRbi^=<4~|h;jiMl4bEV6>0RozqhD+3H4zIbA~Qj`A~N}>VY686TJX*n7k30b+YHloH(<?IpBbu#F}dlc4ZMbiVmbjKf9HP!yuip$dc@MieOVQ4&2=z{2$yLqGBS|n++uX#iQMtWh79LMQ8Qe98>|zvzBjDuP1l&B3qG~1DkhRu!$R}h9xm7bG{U({^BS$OE1)wXLF%g=YgKe%LiE#nKdeDA))555S#TcY3zubX3cC>aaHcD(<5107o0k<qk;q>lZy+q>6@Sm`u_NEfD>lWZn|nU>HkSY*IQ$`*DiN%MJZxY+GK~`pg~LLWiWclfb<5vGoawU8KS8JEdp-?SOSWO5VX=gB{Z|q3=#JuorC5NBB229#<bWOiLVY|i-i4O<`DGzkhTB|<hHwQY3{@RJQv9rWuCrs2k}wdzwTqG`*mb}*Tc)WPIc~4&#NVVg5sDO6%e|y;Zr)2*${GZPbIyoxRc!*umxVzrz(H1vKG1XcUlFy24N%cCH^6nH2L=(;TzAR~jBFL}{3_$8lV@(0^l>9nJ6lXPoA=G^R1`05fM6FTDdpx;U$9xd@Sfp(SLwn+?AEBoVZn0I%4XYPKp|sMRR^SppKypq<v9m3alI8XMIJO3H*23=6bG)d&nI-k0lXssMj}TPuxU9*45B*^rkzSDlT0Zk-*1?zLI6PkK>!Jozy#mmplDMt3?>{P96>yRf*E9YNu-<z6`2g*Q1zcEF6&dorW=mvjO(nF^hPPPEB9$KJFzTM(8{sLy)Q$Z<2uUs&M4MI@p`8cuaV1X+B&|^YZkgxW`w>Nay5dns;Y`p)ht~7N3+_DIT103pcpImIvB|C{ljug1_ou25HFRqr+0DA{#A7V>e85R>>>`tniS#jclgNsRED!cqfcsrvKe)YqL_>gXAle+yqKr3f&hehc-Azn^)<;}cNGf@of;`bYMu96KfI%kA+d-=({Mv}vJBH1Au**`-B4uIjut+AbxHpc)kwxw%R|InN^FbL*7VCKc)DzXiLBAFmDL*25Ftnz!ze^SMDl35WTAnxYX?+h038^XB49geQ=(vBmvMe)0ho1fATa>M^Y1i9z;(m0towBO#DL|0G!IM(?7x&&A^eZwbBwk4l3FBa550K+$Lo2hQSKzvmQU-vx9QySm}qJeWTA4>eTcv(8$*Glc)X+dpwF1ti4uxT;jkalfII%rwtqWEB1E7CiG_=lJX-<8Yvrzq|0{WjE~@ntqsB?Jc9Pan<o|EElt=)R5*-Fp1pcM<FKR#7nnCre4^}BP8k5eQcp{OvZ-TgRYm{kKqo0MnUQ(tO!<~jRH2;63RRzcd7H?{D>5p4cmm=x-Pp$32#_0mfddmIjUo%&e#AEOqbY~W>F_lKl{pg`ZduG`T+1l{5UZ->r@kE!L5s{U28C<1=k|*w79)4XfYkukVySZg!6O>sbw<0&G>Amz@FkdMd?n(1yQbLgt6T-gIRiw!=eqC&Xy82|QXovb{oW%E2^JrGK74~+u)7w4}5HxL@&{VHa6TUC?cE}q_VF6DQYt6zby5lsgOUy8@4WcdCX@UXbL;!;tLJ$GPwv=4UbEAlu21!<nA}y}ds=b2b-7_*QJ*tdQAu@mh(*(V&zf(o#83^DrDUNt~fg*4OkwpAzdPa>Hi06sG0zz%<pD;W~GBOkfkokOo)ZFec|4t=hiAhJExP7wYCiZikvn*)a2fV^P2jdP7fJPP_KvWzk{D#DV8V+&8&R>dQM|EUzpP@qUy1SD}`r^S390?_^B|fmv(!LM3=K7TAi;vF<tjm%dq~99Og`vqfCDVvtzCDiTIZ8<Js{<+}X|%cIEuXS=@u1<!EPY4}b9GYBVDP~_n+GTC#6TCMsNuJiw(OugC`d?S`?R^g9C^yRu73p}JMY5S8!l`^H9H}LS$QH!6X_o!6c*>mzy?XxUyGLF)>SF?M)(GS`|P3FMEuB(d9cXxtyAwdjx7w?-bpV&5%$gaMV1c_s`5VGlu|yl8`+6Y=u$k$Q`}pzWNL2DTl^jbxR1wuqT5OzLuge5m=A6(h`oJki$uyi`Z{&cbgpN{N3oyzeFc+^!G!!)7OuCT#uKiU%~Nr3O#9K=Ie$+{iINfA$N*Z@=oc7pD@t;ZU>FDmG(V)IC+uAj5s9?^|9{?m0d)a%0aUrU9?F8X7)vPCb`cWJYbfCwQ8YW(zDBP2gI_-M5PFrYtQ&U;S9^q^yrVcJti|*XA<|0C&CI9V3O1{56Aymuhk2GLz;INPpf)II^$AS*>K?x>bg_^NC3zT4&=ug~lWkpMo{>e^9V(`QtOURY01#jR*QfxY05kzT05u6i1hFikQQ`H_`JhkQOka=f=)-J)xcw9C*gHkTo6E?<BHk)_u*_s+v`3>M@hS9kkr9Qy6&GfF$Hfl)3<m~(5CusfLKxAKFZP&?D|GK^?oY*bbL|v6h%X|&c{Bv01QiNFJ$!1x4y%OKkFdyM5#MLL$t57|BD4(!&u~^);J+AT_y|)>+RHS;3^D2)>^!=Z5ZvZ5o?VXcpdq*+cR~<{>s3HUjk!OnYy%exp~?edScEx(H8!*oIH2fkVfa|D2|cGLWrj--tq3At77f)sx>(1dpNWo?ns65+*bIJv0j*K#W+7r7CnM;)cofxLusj?hqYDjADe7lGyt~;{Ii?X4Y&}y{rfZAV@J#0!c`VEvqBR7?tP-sRg;QN9IQ@ijA(bbgp8XnXR!mq!$cXZo1WAgNt&HiA(C8CbKyuL@8khtk0-=%-M%sjTpJ@q4k5W2~@{=8GHG~R9L~eIvL_)aN$lnN@bYx_)!%e%y^~pHj%y9>Y*%q88@(>#DNEjQMdZf+$g^7u8L}kv%^=gC-r<>ho{a`j4tS%NCB&@Qt1%fn2kA=AehI&L<BN62gjg2pY46|m0rkz4i9EOE)V%IPJ+Q&xo5hWBS2|-H;rB@&*2^7Qp4+;xsE)qK^xb5R6136PCQ3Ip2EwbKs00TVl2xShuLS;6b!Da1lOT!Jy)Q1zAGnkAR7VM%t8zN!)0-;5=_18aYj>=+U0%h{D!chogad#JQI531Gpuj%32gEq6p{9btVXo{e7n2q*UFiJsuyLLN<XoU!?5nfFwjPS4K@DdR!$hcrkuMqv>m8)RPH_0}QHTc{df${y7<w6<VKY++S1iq)#O!Y$ad0jSvK+Z=|3@=tLC9laj~{*u@rZHAkk(!R0u&;C5b4LZIB^;{NmPc)Kbk)D$S@Xjs0@cV4E#!X_8ub-LOn)VpUL5{aitI%!b4z0XyNS0{)Y&|Ed+;B4?*igj}tl;<*_k@oys9D`HtYMqA|PAmCh&<|1TFvg%EQe6A6||ITJ#m4VpkAj!_^%W+Wy}D#s>Lh|$6xV?tQeyhxm6LWsps6Ebo_Sa~^Rq0Z577+!{3!S_fX7a{%<R9lS&H~if5aZooy%ME3aQ^apV+<cnF9K(bc57mPRO@^dbD1ys66cG*g`f!xhC6v~LDMuk$EGWZ=I2ER_9fLs)mcNLXu1Lf5G$;>RF#JWJFtc!j+z5&$IP#eb$9Fl3pv?IQMEn~Ivz1Q>Lc&~hTwHk(7m4W4iWwrJVVXz1v^SNfpkO<=#Ynyc{bn9(!oUs#-GvF05;?n=a63^9JB;yyTN(<Nirf``szhS&!#5M1Efa*@Y~;UmtV2AECsQ_muj*?6W0W&=Vi*{-MuDp!F8V`*ql0vj1TIIBH&~SjxvCZ6^R%MN5+9_?Bbbq182EoOMea>R0us|Wx=)R*4PsVTf7A{m6O0IDTkvXxB0TItCN~~pW{Cws6EYE5NqK8fjHh*Dvep_HLuK}cO*8`e;gT~%Nn0j@h>HoKU9%cuJhM@lhBfc76buug1&)pgi@<vl?&8f29tacq4N?_?n23$XSKNbqE;LV(gx~UwfT&!dJkLQd7xMslcsF6fKc~@&%{HN#v{8&)Z`Msu7<Pf*MWQhuF?@+A)bK!o4=NhS*~dJqxpG5P%#O@7G$aIrCg02*V>J<?4RZGR{`2ifBtn>pyLlLaA;Maaeg3IGVJ965rUb<)qtp%o<?XiF4huoq1AGZDIMX2(qMkYKBAWV-9}7Y|icF}4E3VGoBvY0NFi0SX!f~LAa#cE1!wr%N3#H?56by@k10f1QLjW)UAQ+M<A_N2g065xIaRT^wWJ&vUA;k${FM=9&ydtU|W?q@(nlWF2`5~%wP$b^Z|2i@bCg3bx@VVW4ncVzD!g8_Ad-pp}UQfFp1au1^)Iys+n85gYyYxRs%*$Pa7bY56B@#D}P%_-wTrRfjOTcsvc*)yVNT-MbYW!d|wG4ePV#mLxFhvwW3N4DcphSV##Fw*f=$Z^8D&p<NBZL55rYz<@p@Y@}4R+wUMk14eTB_vm8vudnof7cb*YDT|nZE)eOuZUSn6klXU=mv%tpR|T@Vis**5Pk?Chs3x#=`p%=C^!BE?MVX?PNxt(G9#ZuKg~gh1~k!q8A8J&JZ;5t6oqUFlBN?N%dpGT?gQ^AQLc7e@vpvp==ZDaPFq<Gn4q~;Q2l^<r)0bIiOd|<pNh^oR!sxEV!!m`k~52lUSoHy@-=7#bRC;=(sZ>3}TQ7SF&lFu7)H^6+IUiTDEn|YRga!lJ|rJJ~_Dt)L3mZGAuv`4+ix>-%J8&kR`L<2#F1wV!5&uw3L;=KW@1?tyLFFB^IHegGW4-7C<xa=l#QrkqPoLF$3UQcgmdoHaMWQu+P2FOL<t>COsN?v5s7Z@Q-Cm>~Ca$>4id=M9{fqeTU#_;|DrdYvd7A>QC}~1|qlJn~Poy5zoWd{hcL*gonKLUA`+Q9aRNPym<)hlNM`=0z4RNldyfG*R*~tT<>8%gBp(|pA))6=uov;_e41l^C2tbX(;uy`dhVZ{oZX`<zbIvF8;-FXKbM6PJ94|feWJ+ViTonh#lXm$@XJSfU0?clV$aRx3j-&PE|6=cgyIMtWmRz>j8aB)e3zB8xOAqWNJ!WNje;3G&&r27^7pY&r<zi95EJL-epy&7I(nC#T7&^U%?0(au%fiolNp7bWTD}RoTY>)2L#WFxG^lKso{}-qrA#!^pFT_ipD3`L=}t>~1DxWFAfekmO2pBv4AJ-x|`nt(XedK4P!S9D7;bSzut`d_v|oHvvQG^9Ogfd9r^s##s?g4V+25Kz$D<p9R+YRhbMn(O+Vg<sK4s?Z_Rcg;@ng(_+Za1KgCsY#W?f;1Fg*Z?5d!ak%mYWY2B-1n_V$rQ*SlZD25fbsFcP_HE5~<lvQ_prp7wP9SM^R;49iUos|ApP0vo%Q|76s8@EC0@vdOq?3qeycgVw3ufGcp;v)gHg9Hf(*U{jkW0rO&B7S<D2%F0G_rlkV7uvl5#iLJnmz72B1a@VM@2a1wsnUFXv-&rdm}2DoEe`XPsA9v*IgokxX+H*jCK%T&!)!Dlhp4N7*g4+nN40(wakUeDd@^UO^X+}KaMOIPMlv_iN(%DM5xy88wVn1KY)BIoh+kDcH`D<V-fp$d@m}_{UOOnr$P`}a<`?zL+Po*Z7QX8io#dZqTqB`0*G>#ivYU53>8U%Bz6GQKrT3}Aa&f10Hq<Tqp%9V{l90_9Q5RmVyqhFthz<em`1`bI9>`f3VUX<*gX0rZ+oHd^ecPGu@gnjBJqK*xH)SV_pWtI2u6>crL~u`=AWDhYKxgK1J+|@fF-M&^=IfhMXNn&TmxFIT)WDD(P3wV?IF(|rjDh^ZbFUP#Pf0mFUG|LYvS`DEpw&md!bt$zWde7t}SHi&;@QQ@NP%8EKei@naP2PR_FW9SRXAfFVcu?jZkk-Z)rW#8r@-o*B-{nI!{P1v!pWuP?+>6lGX)2J%EHyLYdR1>4x0p;dkaL$*F|#%zB9STXo|&I1ELzqm}lELPxE(m-#v&$=~H8&9{4tI@OlU4fCGN_XGWiObHOcET=wRkrSqL690VJHTV<=dRP-$dGFjsu>kmb$PPp04s;R|^fqCfD35;zWAd>q`R0L)0A)vH=Xr9zOes$TOIr%RgQUVTJi_jq7O&fL9fXwM0k(kAPpW9gn^q!%HDJ15HF2X90MKQ(^aT&)`SD#@KfL55coRtKdcqIlku$&vp<+Z$o-S*WygQ{I>GeRy=vK3B428CwPAt8&VvL*HAr~DTPl2<|_$pySlBB|BUx@pNA=V{c-JjiU+Qwkn{s^+(KTI|P<bGRC$Aks@v+Q}FGPGh-b>P)kIzi0la`_M{!%&lF8xl~+6JMDz1=SaIW9Q$bw<*>)nUm3r_cX@*2!*dHDlzUK<B&kVP0B-=+9~d_NeT88>eBtK-j$L<2V%OrZ|U7T$X|$8KeYSzxzyJzGzcYk>_qsCy4rWd^FcCX0|+@)VXEIJ^@A?8QZb9&j>XJJW8-BDrb1?*BgYsp484>i*6NYZhpdmA9;J>6<e5II;ld1tv@w)2k`!hKuZvnj>J;(AVJ~3%JIP}C?}D{i>jkr4uc+h#{BW^%ygSebXHfN*dNboNAZzR)UH6Mhx4oT13e<9Hw@Dm>+Qju`BU+5|&at~Y`v^EV{;gxREa`Vma2h`8OM<ESBgCf+)1${gx?h<^Sogkn(77G`<&Bz47Jt^}iW%v-Kg&2mi18<iD?XM&!W_}v7s(Vw>z4L7XY%%4je41#zwioe5YDw0Y_Ecqy~z%ZEE%xiO?^04m!>Q91`3wykBt4}f`PkplJSF1)Bl90DOMr-XVUf2#7+2raj-r<ZDIHX-mwk`(GNLcEOaRFMJYk3(xeLHL>-R(kM4ca_Z+WAM`fk_cWc3);zs`ZVFWx^E{oKKba&<^asLIo!bk1n`?MA<QOY)BzmCGaYOI~NjQNwo#~&QS0gcsM=>M4hdxWZ2L9PJ=%~LHu00Rt|fF90=XNSSg{=0=6RJIl5R!VF|4J8XjaJOzR^Z)-dTurod3hdi@j|n^r8p(L#VLh(!tQy|xOt>aem)0n?G~rSd#^`A3C_s$V!Q&F2zvkzJS3Tzopv+1FTK{%NzA{Mj)jt*ScUudm4cwP-8>txp!B@N7(DvR>L<4%3G6vNvgB#aX+Og{I*Be#KQd@}oH&u!_H^D?#eO(vZg+&jrJTRyKcxH%-d#eEVzlT3>$ofdIFdm`RYfAGIW`yJti+`pA>jMZ-jlT`ciJl=_LlA)mXeTwmU%;svZ3lo!w=@C?X=jEkM!vy>)YJ=wuKriv^c)J{RaXarz@W%#m)brfKWe|TqJ|=o@?1ddAIn2j0s2GoF3BHOEg<xr%s+6REbMDR(>i)un=rZ%SO_p58=G@%_!vZ~V?i1a>0%bBFkGwX%Uc2yd-qG+&#Q6OjuXq?E&$RIZ+N{y#j5-VR{OP97)}?&=jqs^BT+;6?=;Oe*wdl@Ni@rnbv4?rCT;%3(3~z{`q@p%K5NhD4X@rOr0*E_Qym2!Fy^z8*H_G2_=t&jdmKWZI-lCLOQRXq76|ZKCnup6QiSOup$;Ibg>b5l)KGxUy29JtlZ=VEehz+ifcjo*XkH%C^!+OF-YtovxlBt2NMePXgx-6lAt?_pSKAh1i)g$YNt2D?#kmn&Jj6guJl?lt4Po!njpBAQo9J#4)^{ylFO80|phMs*l9<|}8;#r+s>1+2Z3VzZZ>nzViR;ikW9<0+_SjLx-}`tuU+A8<An(~l3k2Zgm?@{XOfGrfIq`b;iH5md`XQkPAVCow)@3X&TBmh9VxyC<Z2A>SE_tHL@@Jk5d6m=}Fl<w0iGjp*D2P~A6&?^5MR>x)&$gKI_$4yA9sC-AYJvg{k1%~Fvu0!&&%sU89-~uG3MWr36_Xw%nFYyRt-~P$Z})j;%?n^7w{SY;ZMY~qgEKA-^qhu2FKnrobTCzmCNV4YaDEdJ&zvjKikoW~(N0BAeD;m6bG)du5nkq_%LhJl5L)4t0VIDzXs*XRE@xi+tcMf?BM?f2RGGQh{);QYuV}587361#ory*(S=3@!N{$C-49XEVKUB#P7HxK!_oE4$`x%j01UFh_mg#gM=K-|v<eKbgH6t?dK8lz@P+stsmHtDGFqvKW@nAWmMJxYbayiXr{x9;5U|zIvKro{}O4nFc%Yew}V^~Ikx@<xDj6WO6${B<!56X;NmXBEtE30@LA=Ve_AfD)%lQD&!c_+9Y?eV}FGcl(ND>6rTV0hgi+2M+|8--3xA6j!Z^PUSs$b!;&6Q*xmIk?E*G3y<jX`p8~*r0cbC$#s<3>LQY2xlmBgfcf{hniN|vajHTOoj$+n$8AW4{)MGjeO?&*9gaB$;glAwp9r^jVROv-=|#N@mUx$B2%|>P7n$F^#CpF8-*>KO*mf2PJhL4>PhIsZd`a3$;05mSdO&$*%(GSTub>UPa9YZ`qXZnO)UkG?Y(F1rN0xH*LixTW>IIkbx__tK(IkmY~H>TWv8i2x#>R8<-{_gc&8F4<s(~W0OgV(bnA3!eV=iDM62a;xwvE7k8-pIjX;QVa-xXg4^gA(MX1GNGhxiAmGE~aWP@3jiEi$?b2urnFFBqHQL+E&Ev57KnIg3>k|-Jp<Rm}FnN+JUT*9)CrtW(|u8KkYLLa*ef#?fU;X-4q5XYczjcwjK#bIL9?{N<|91Ku=944tXZKlB`r(tnBiJKm#McqDbkm91cY_)@SIbyQJ=B7lv-$6rlbyiCER?u!rF7Rl%n}hJhtx2&*%zEvN;|E#m-y>jIY|1HknY|ai4C_bUvX#kWJm0*tkT8K|ZAl{S=ZxVzzX6>qLRu3sIyV=+aRXi9_Z|;g2(m2*Rc>Y{2F<xcI$ddo&uIr~nHVAxXe~<9tlS9SA_?^2<0uvT1q%#_92?~$YIMbxF1NuSmc_jU(%*_I6?lqvU916G4Cr%j!IT$bqWi+7Hdmc!5XGF~Z`V@rdb#EnL!T)H2>Z!3k)mA6e*#Rk?PdAJ#|u8_?Ij_zA(r`9LLwN6c__I!OG9L<;nYbSZp0P|1c|$4c%3{T8QQa&`Oe)=7?0Sh&ETli)YnLA&pMV|P$6{^j;qQU$4dCc?b?(qUq7*v*OfpTc!_?RF@5*K`$+1FPwY-Lc9bKO@8n64b5VIH@n*mW&sgY>Z+gX3f>IIRrMzO4&R*>R{mb>1bS!42M2S;;rN=NtDLaxH#paa~z%iXyI)Ya_sfl#5d7RaBlX%~7FV3YvAuV?G_I?4Hy5-5*_D&sAmwcMt(TXQP=_dN5Q({x!)n0f1T*WRswvF1^w!l0R%eO%%kcwOXuvT<tEl*@31j~jgOt=MSd!zxC2LVrtwRpu$z6z~l5tvLR_y)%i9`3Xn07E}<DSv=+-$K_U>>#4|TV2eP;gvgcDa|Err@4&j<RDDWIzG?>%V=yl4qs>+?bQ<AXW}{(j(rJ%m=LfeCkH`YGk}(;on?~>{lzo@nhT4ar?&mfR$Kz97ny<0Nck{VpLiIB*BnJqncWSLy>w^*3X~@zh3%B|VihbR0u4?1P8BHzf*wN~C0wrAp(hNqvxOrpr|Hgh>lnLZG%SP9hDr$tpKf;})PpU(gF~SrS88$wA%)^?CI9p|Kp(%>t=a=_+E3Nw#TV1U7h)QA^Hp82TH+Kw_g)TLA<XX%3Kec=<*q^vR@#rKo`q`We|&P2`9_9PN*WFIWL6Y&xu)*~xa>(Q+U)CLaG5hPAaf%C58#ft2)$<1@&)Q39)X`G`r~jRkl3)}`$@yV{;<k)$*TmEHj``$4%Uo}xMpFi`pcl;4Wr-wLbi5~7?ReWIG4oEGpD8h;2n5s4EHiFz<0>oo|HhakWKF;l!b-DJC9ovZFMsTMEtFFlIHCfad^i?-TA53Hp|yBHlDjC#DKutXTc+Npe?I#LKTD`GEU8d{uu#QcG-K)1$Hb)A)<_?DB<V7-Lxhbl<`}-ws{zL2n~&pR;3%Cuz24A!Aw?QnM(L+4@D={{Z*I#kh_?2ti;7|L4V&Leq0#|SA=xU`eRoi1$Vb9r@NoX&s+11#q&!2i!Z2;7&6~}-J~Np-Oj%fDDlqUTlLL$6dlc%e>VX_2*>Mb1!UMmvK1kTLknU%L-b+_P>1i*6jMigxYsJ)`K)9{{k{&O`%g<20eQ=H#J;PQ%UGr?cj?O_fRBB>K#UoCX8=0m0pMp1Ea=sXc1~LO-R$NhLp|irCJ0n+WArO~0X4jc2Xm18Ltp?JQY`|04eGb3cT7;P%YXGl`)%Ch+EpkLAb8afA^4M7?MjY}0W%^-Z=xElmsHsd_=WsSv_AHwP|R)|Ng9OvG6d8Q8}Qx@&W?gS^I_BI3IfceB_P2vJYak})FLp80O1u-hTv2%pUc_c6);Vbz!Sm@xNtho5gY&5q6-4ad~1EAX#kK0!w3O8H);XCofH$4>{3q;T{5PuNIAa@*b#R`(@a+f<{Ot)_#yCDC^R$xRy1Z5z-Kx4!hovYn<|q`DJ3a+C)6L@TmW4FU;q`uPEHjRlPEndw}Gm<hK#M0J!6$1|3X2XX-#Gp#Eb3CJ&m4u%!L+C-uc{i7^{mPhpW>RFHwKNGjkI+#3iH;i63myF&f<^+ue2JQ1CEh8UNKWhAMV;ju;)^id9AvOK?FHo#|JTF%G-KXkN~SOsR2@hVpoFYnDff{=%Pb7_y?CkNV062oottJFZBULg^xSi?q%vAsWuawV$I-^u_w3w2R9RRcZ3aP-vEl*}0Kq^q~|dMwPEQbq0>Gihs!-QW_=^ZX)A>6f!at^r>s#N)t&V5>+(ZeGJu9D^+QxMj^W~ltM{rc3#6t%}S_aZ`+qeWnymN9P0n9WsvHGj7(91YV7)?lGn7oq{_33ypISgC=_O33IGQO0W&}#NT^0FXs{>SA)$t(H8UoWDOVT&jJk!4c7@J!xRJ?Q_@$D|x=B<KKK!qmIf_s6T?-Q7YOcojL-W(NqO-ahdmD?K#&yw%v{FSUN}wgJQdti4qL>1Llen@fyY8~kM2ljSQN|$RkSQ6FKmrLxf`TL|NTCB&V=<?TdFF7z6}pL<tGx@UiFw=%iW*Iq7x&kFS1hZ6<NNj8MLVb-RGB{Ax1iY~Xrt9y&d-I;9&F+w-(4j)or5mILWAyzq|XI_jk_GRL_EF!R3mtRT-##FKpD5?Ye9r=Rlrx^wq?+ty_noAGsGje?mb*J|1HdQ9kfpf1OlYUBR>RMQE{%J78C&qhU?^I0xOc?o}JXl$QpNE)e&Ad?lIeCjE>fIezkt{1GH1&lSP{XHu@V0(ftfLDjw)@-}@c#Xbi%YMQo&)FIj*be=cNxJmuNYvPIs{U55LSF1XQ?b+wR}6UJt!Cg*qF5B@#XYT|y1O`xM%%tAw@(wS8p<sT?-xC#evO#me1C&9{xW~+rE9AO)G4$q=`oHD;2JH^g$$e~H7wCpuZ$B>WuQRtOTKdki~7B5YU@HN5At3+f-xt2NG{DUxO%ls+Jrpell{E8^i9|%xLj_rCu?CW|DSa!GC{Cdo|maf<S&HCwK*M>ABRsWSbuZx^(FBc`|QN3+ndo@b!&%x<)^CJz{A>=nMuA8Nnpc~s00=~56GUr!v3S#~(esnmJ2Sq_L+Cl#ykS<FHW&on=W#2k$<%Nz7Rq?s_n{MS-V6X(Vj?0N5>}p$gg*7C6JzLJU?@B@m#gapThV`hbS-m)lMAiY1<{hfRMyn27Nl<g3*#oMPxWYa_F%W{9N_|mUTC1X$Nk?oQ8=sdy5}}!kLi8?-rVSDyDoapqr)7j*twyWNwI*2qnlHu<Wj^3`?${5MUX21LlONugVA<uYZk%$Q=HlMtV*hNh_>|uhpDE8jaU;%|RmH$1LsqcRI*G54Lp%p0NM=@6>X?toTTHZ>Sfj($Nr!9}$LE^0AXjTZC=XSRcL7cwLp>6M*RA)VsHw~|tOZw$AbFxD&&IgmJTXyh?>)68DDv@)(hC4L&da4e^LgBe|8un6FCle?{aeQZz-=|SLq$v+1(L4>T>^^#RZ5V^@D7XpRmI>n>f2o4srvIg{#}!E1u_&c7R<93z4zx3Qo~VIJq9mXZ$n=`1r@GBo)Ea|cqATGO|8;9O4Mort#+#nq)CG&I}b(jz!~-IPTYH)ZND?hEr6Q6>y%0UR?lyrcHMU^fJ8=gxxY)N9#cT%njxLKK@`JZkc}}!N(<ThY22xq_i*ByP)=}GMV6rPMd3d$ghMb)*uV3!dzp`_xZJp(M@GdlnC`cI?Y+_5W@32+jAWc=vyOH+ewNuezAG3(^e-~+wYNr>aSD_Ip3pj!z-zD->~7ai#}I%^^tcJl{NK#Sm;tC8i8|K5%>uyyAVm?aw$uCZ;#&qk0Em8-ZvCD&&1*3VmyhSWL@XMo;!6u4yVp*ozWnZfh(UL^zVz5(4c}X-_gQ+(uY(P)2&vF;0?RJ9d30#XpUeb*E*U?j+5<6K@*_4`j<UqM!agdtNxqR$pG<lPCA`x2HU<J6Q22>yMMwaHVvWpKk)pN8sE7O5Ie%#FPVjTkyh>&S3Yy@ZVbxvBraz&L++z;rOFlL9nSb&Cq3BCy1iiN6fV>)?-rl5qb}p|*h9##SDKe}*Fv>>^<fpT&+~&k9CgFk8x*c>p0A>|NAn+JHbX{A37p&{Am|kKb)eYj2BBYe7qW&0L92R|((>(w{05t%w-LZeTcx)l(W$RPps~v8f$I4_(##DSdt0=`hf8@FjXDXkje0sxHx_M2Q5RDQ9rwF%%^e{ZKN}53ec-HwJA_9@0%afq)lDa?-TCNZ(2kjQ#V9`YTGKDaTg%H@SM`5!+fVY5blOAj2WPI(YQqmNE^B&mM8CyJabVA*})|mRl58he-YMb%Zvx1*?f2-fG&H1{$_qto1slE6Eb9U_Rc{-)j{{t=kIzRu!0kYH48Q(2#_LuOo#ONxqv$Y!^uW61+5Cg-@ci9_5eG+vI2G<}fnf4{<xB+0|$S|2nWaS$<ne7^vlAa1Xf|IDi#WhJvh2g>wgdtfH1VN6Y2=Q1wa)2}lV<>|{3KEA15fTv*kw8R5K?;(j&;fQbW*SaAQY=fIN1g`z)u3waY2t!kc$L-z6JyP>Ej3`&JQYuD!oN@>Ejxh_QynBaaFQ$cJ(4dR_s~H(LvP8}ZhUPsd&4oqv|zv&tSOznAK~P*J*S?qFFMM+bB^Tl4mzU4a5HWK5=!0;yM^ix#mc@ZV|=iOX@F-lOtIpB<Ac>hM8}HZP`I+F6(ZgB6S<e5?!nc@K|%7W5Bmckt^b+wJ?Cc!sAuo%O!pd^23Eake%Gs>b~yca<WT5z#wGQvtim#;9@XPD(R9jkqQOR7N8(~LX5SY{iYtiR(Y9=Y6rCX|pZhh}K`l4?t7m=PeEeRMtlKnD)RUT;Fuza^5VfHhQOMc7Bs9S8-9ul#7k%r#`n<hlzw_v1s{sokJq-kYZAdka%fc)8?v_kqJ6cQ}GfRctCT)b+>|q!j)c^iUNfFjsiX*pv*7t~CZera*Zw?M(HTxfRx)bX~@xB+wOMIz7EK3rfYq)0Q$gg<Py<E8oyDhizn%uxl(~-8H!B(=E(WtruObpQSBF&2kDHza$t7vXb5(1K#H1Zlgk(}AUHTj2Q!?z1uE)z-WJkCzJD#xe~WRUtPCT7Kf<v`Ro<#Q1}!YTx^t_dc;HNv@QPSkNH>cVB5lGD{T1m;^&yW&vSG9Zh9?fUs_ngR>-)9-HqBtGo*IMyO`bbFTF?8@6Kl`qmeT=w1OaK}@D4I)wk(m*5R<%}8gh;^jWSez{Q?1%#Cu*`tk8iw|DT?Jf<_1Ne4U~Z|@rzd41d1ZiuS<l)?z3_nr<u}=0HxrCKY<HjNGb%UH80GWxwG#n|n`azGNcX+nu=!Z?h2=V9dt}Tu#G%e{VujwaG{+8{3<3R0F!Z``ENSvGD=3K-B|M<c2C399tW(!}F;fvB*(@&MC6^~dL<Q|df%c{++WU9okq~&^|6B`g5fV-C*%T9dC}&-%rieZchRuY2G|;e+{TAzkylw6ajX7CPSV;<BJ85S2FBK*yQ<V{?KWU5V@}(v%YJUr9Z}NOtqioQA9@wAn7Xg6q&}|W9>@Q0o+ClXLCe<5f@=U`?kTx%FDDvR<_QHC@?wEOPpl{yLz3-HrxhyBU9w!YTK0_ukkJ@(+h1=j|K`5{hDo6wVR4~^LvF4&k+V%lhIL7-US5A4w%sLSA7CLJN@{k>19cV{{C*6kdZ2C#tgEuYin+GEQ;;^f!%@WR5mNQv|bRNnr%=h8gLRzRQ<{8nQj&Q_Qp+d9*0dvFVofrvbY9a0QY|7w^ry2w$>`(bJi7Fk=c^_&3y@EkFM$_;Zf5HrE2tqE)v2tY7OQ6^Xc1B&b7Mg{uH7xNOVq_&}Ul{NvtYj_Hb?7QwfQS=x@M|@<>Z^sCixTo9Z|bP&nj^@{v!jHRT`(8Hc3}G!WSD9I3g@68+<ljY38rZz!8Se%V96zwMKd=-<)5gsah;!ulU9y@)Ij^VhVh{=94>c9Slr%l0fUMoKMeltN^mRpk1g2qKH6|qq+Dn9of09g5rF6FAHZhV1N1C-4WYy#aCS5m4UEA(1@^ueM5U=l6p;F+#I(qiKXgl60<_UE1YUvf0_vq8DT8ARrzMc=&zaxXe-7baLVEkx#v6~o%bn5J7+FDi{>z}iYA+)M%I+rs2T2^%$5p%@*sXQ8-j{-3-lW6+%$><lwjI?Hv0otPYIl^X+%l~@x#M|;uyghfrPmFWu9n}!PtF}qqPV_=K_ITV<nwg~&#%{%;u1?<iWpfb#(q)g&f*CcQm<peoVZCDbIZoc^Vo|QC%(%;1%UxFf@p|jnKs8@OorrS_(Kz0WEx)s|Bay16O+7ig~9inpO{f`P#y!Q?SrpYAL0TQSbIpM|Gq3h-Z@J12zadFxudb?5x{KZ1!83)x9TTt3?uocx;L7D#KoK}La2s;h6LjD0dS)mx1zJe0zt(>VGuOf0AV*0L9$MQRGhT>Yq$DQ%4U8jr~Bj~IZus;^90xzXQSJzh|~>P{g29zv>5-HJdvikk`08@Nqeq}L4=VuQh$hkN}NkH=pXE@V3ubN3;&eOGtaG5&@(*~oh|C)MYNp4fms0i_?2W#cmSp;f+66TZHTBgGFH=U=2j#B7+`*714-nzWRq+Fl)(&R7%v2T0DJ&+0OzJ;l<PdtQ&XI94r<;qpPd_frl`G;iA1DkSCE>hsWLCMT2hltQ76+BMO7xIP2-q~BI;F}Qa7P)Qkem=rZ8Kk;!KmOWTojvtEF$fcedC%9Y;~r1<Y2e-f36E?0r@DxMv*oaw`Kh^DQ83K?Xtq;NLvEyb2IT7M?Ly@4f!n#W*1p28ca1PCkw#qSw<Xnwo6OG92xqi!M4{*x!sV>ChZLj+++sh({=V{mIAncx2kc@p!K($FXG^m!h{2KtClpW<sBsRO*64m032})`HPIq~)S@NK2WxFqbkt-6NtY?`YKKzkO=t3D;KPSO`@qgC|y)`IRoMrww3NXn6{s${*l+xs2mA?+RR#NPFAsS5tL<`U!Fvf1f?`$Ke}ZFNgWV|A2q5!(Iq}-+g#+2%~cO58eHH!RNZ4RPVsgGD!A7Y{83h`g+dayXW1-ux!74z2_Dee0$$EJ{^aa9O!)@4wp%hvGuB5O9xiWh4?uKpYy!$<3Q_H?~D%Lx`TGhdanFqNtAgN@4r!Pc|y-2*8bfaYz()hD?nm846T_Nc=bRRzic&}Z3kAa`?^ZX9v2!iL)Vq`<{rzsWxabkoxF?v_wT(iu4d3L-q+rD16-Z`0);22BO8lGl0uEf6EP4VAQQ)95^*RR$&lcl4?|({iEt1RBRUR6c#bIJh#?{+5{QV1CP^|J)i?RA`9&Fhu~m5RFb)W^qa4?r%RL7KPMyh8^AZkahRkc9J;Q`5XZuoO>6I>a%4G64FCVRCWVnKt4;)@*A4p`Jr{MPoFKQLL{uim0+2a`gcy0+{U_^6rAclB7hWF>eza-wnvI)EWA0WH}8X5bu5fz(X1m%L`5KX^VZs;_vSbI9_{PrrS+x8_HOVC8qRABWv)roB4<TnWj-=yJrzQDfd+a(K5L=W0p<P+{kDq-5IKVL*P*ad0yjn9*++qB12Zy1|g7}d0e^huK7Jh`2_axpN@h<SLikl^cwSSiQgDgttfphGgvMWjoH#pQ>UJdS%TyXDY<s$!vVSnB%|3PnQF5ncdQ3CoPCLYX$Y=2KQpg7lWxDO7*2Lkqm#!X@iUrHau$RpromGt8<gwEm5L-cO1^=LhJtswx3=gfRIP=>}f7((jrj5$ooVPKVE8xg0>kIH^MRIm!&+8a@$Z&D`pp1M=@bLnh)*?rKI+AWHXAh+r{>%Vdk?(jZ0}y30x=kYN2wl7Y_+$BQ#KhFKrgN^g|B3&N?TU2zRt2Gc9nF56iX`tXP#;p?<37oXmF;Xg;?wYX#qLxBpj(1!0`RZs_GLyrH~GP?<a=!uxG>X7m_;Q)X5W}Zf%giA|54AK|@l*Fp4R%PXlyddA4C5})Ufkv#3l9^<$L0Kpwpzy1_-E8DG&~7Kf`s@Yp@j>$Hna0x2jw4JP=3EmJ1eWSRZgrp<NaN8LSmk%X^12*m(Rm2gbB;aUGUe?GbOUu87hta?h>4UPjE7`%GCe4yLVT?d=Dvej1{g|+xHB(W*@RGlaTk*Mi=Vk4ENPD{ddGGE=E&xZlU~Rrf`%M&daf{zW@j!)44Tr~;DkV~XYBBI4g#u&FgxlD));M3QlZK;)c@ob)&#1KZ`b3qUAU5bYKGznEjcMz;q*g@BbwO^Eiz^|SDN?;K6UcV1Vo(q_fAVuvPQ?Q!pNtwWy$Qz(uG1ZaRN?cyRog&@OtV6*lekns(}w&jD+S2f*Z#Rh38paJpgkwcTqdFC4uuf#wzliA(IG-MvCWxoXUTCXakvs9VnvCcxmLvx0VY&KQ@V>G^*Wr)FYbnA`7G6Ov3)`2xv^$1YjtZ&*vwB>T(+g2nu=3fx0AXe4O=(WvHE_QfO6F8^MZP4SdG^a|Rwog}5KXAqvynkHD$>u_*6{CLbPu%>QEG<Ez$>;QFzC9B7=Zy&4MY`5K|f^+*fEh{|PHLsMdi&MHRoLIO`C#_1a~@SHqtBls8*q3UlCB~<pbXy-YwbE})0K$+YQ#_G8qq{^dPPO5Q*&JeSHA^aJS55BnQa8Fuu_LGy+I<gPr9$+-eNyi@m*<N87mF?8(JJ;ed*Gg){$eR2aB;+FK1Lg=XZp8pL^Jqvn-i;mqXGf|@?%N&Nk&}veOpclY#ijx^xd1RVgWsolj5!8lOIw=#PX_0vfUjK@@oDg_osi6`!S>+O%^AleLDz1#fQXP%ER<FjD2u!#RL;vKw_?adzb;rt{$x^AD;F40h`Hs(rrA34c9w=(N5Gtu(9Nd@2mV%^W~OE)l1@NGe^)b50|vy18em-_p!hzIINH?QMUxF>d<>D6w(T#0JUW^nt>a^_5c6snIUB;+8Hp$ZJz@M19UI8o#XxXM<*M4zo@%U|I-%74Ueh&d@NMaJMFvk#k6s7az!6)a)E7gXcjBmC_meBUqqT4M46~bw>1C2C#(w)|rp`jCP$eCoTlc|3Psf-_I&=R?m{VI&p@Zb^?x<4i-92Nkx_4n>QWyfTfe2%274E;DzD}Dc>3{Rz(!5#BN{@Q4AQ~nUuExw|GW5bwQ0lyv15r>j2>|o?#qsL=ov=NmqO)UUnhW~HMv9Q;s2xq3X*5|*1dkK2dasc!4teR4b+IHbs4Z0Xog(l^$q@Y`DM!amy24ul31~!l5lJanx1k-XX|zQY4hl=EO?6)0pz(NXw8>3|*Ej&J25p)h4yxQ<B0Cl@VRsetQ)DcPtEhO2Ntcv3eMzz@K8wnQ2dV6TjU1eo{O3Yj8IvqdnNKY<*O<~e`Ah^$4mVe*+>%-9dXK^=5DAyS`H$R0i_2h`HgK=2N=EjDJ%#_l0)AipZjhx<XHJLe4bTZUIlv`_Rm|A@qndM5c?ApCRhYr-xc|8rLdHc;L_#6ms*TI3Ilh7EW5AL66Fe#xJNsBEbtc+LC1Ch`HWYtca7}BEg<Y7g1J{2s2G0xh^SJ&qiXMh)>)n{hvz>(aYCLV=UeU-Z6`P$*7XH)IlhVDAV^1$Ij!&nbfi*7Wcg)`me=~$)P@Y&;vy0Tpb7=?iD`0kb%s*6Tdz2ILi$ydJv6TZ(-Pm`3eflPD)E8$uyQ;ThN-~Lq(LOpEf^5%XR3M6}4XF+H%HWTG=Lu1voF{kNqDNvbc4`SFPXRud`g(G&)PQ;Y%O{40z>AR`+xdLdyj6Ijm6Yt-Lo7>XOz4^X?cu2;dlW9ae*S}TRF_qE7{DAQE!b*^T-Q29A?wY`iBWq8ElPweOGYkd2iYMbK;C0+Xe5agTANBmMHkUGAUY<4y{{mJAmV}tvsM5HHQE8r>7Rt4ub7?wqr4kGYvTrH;e3<YMbn>PrWwhxMv~gVppqac%ce|p;;m=>k?h)$gp+^Vu|_P|{$E1C?OoZAw}a*Llb3;gIfm6PS}TT|Xom!c9T~@0zV?a{16Oxy%@poffg5_eKByhRn!5mp_1XMS(Cm;|?9fzx1zPWSVj}5~y{ZPAE*>H@_h9Fu3oqdWYZ&R4Cma;7ETLahsZ(d}s!=#}u_nbcvOT_=L=HY0{0WC+cVg-cQFGH(Jst1YvW}QlYZS`l2x0c7q}KevD|?(hRu)q7<T?X~<1MBH%0oAR>;A}md*Zti(v=5aVYD1T&uWq|QrpOUAnRU?m5lk_-`vT5xs^HlwOhwWBI`C<+_*1fwzn>%k4xGB@g8@?GZ_n7r^bz6)a<!55ypN#1qj4b(xY>H%xmEG47(h8S2PP{c}=R-Vgz}OUo5R*91oBtjvT16pViaeDQDLUHIi9Riz-|e=UcukI@#rTQRoux^~3iCnL<NA`bn?a>`$RpW1G@MMm50F-k7*PUQ9DjMaaUh7EMO-d(69?Mv{6Xj5b(N+LhqHbS~k7z~w=Yz2ykZcr}M_o23q6_-O{i6T!Kjb{-~{>>h4Y10LkkbE4=2e;RF*5rJ{7;*q2wO@@!7T#GC`zlqyRWPyIKtN1~%!4y)nIxkt%FjP|>TH$lQgLBW>!GuUIRRQZ1riv@T3&=js0D+8<cy!W3lj`&B!fmM$7&iHp452aev<T&lSd%eAbe$1I;6zQadEvDTvsB>o@?nQEeH@g(-OL{$Hm<Jzpwa9ZY#Co>uo%D!VJz3d!Gdg0-aSpTUE_!a;SWUpEDrEShM&h4zGk~H_#xf9T~$N{GT6t~j0ab%mNYC`&fZzToB66%w7w8IIso}62G#C^VY9I<zmDH~JL>-0n+7jr(I6IfW~+@lN##LK8#}HECeX$={)c0$3f0%UQG#cZg^$bw3oYl6WbSXD=FS!wqMs{vc=`DX<~6|^AMzp&=b-#lG=8i0rRg=MA-91+0UUO}yC<ukaSJ&1FGKP5C3kF3`HExEUQpQ)s3h5AnIhvo0BE*|f_yos@j(jEfX$yul*N3j?@NG*VT19@yA}UVglc8=obDz2HJ0Gr5_C#Gn*KyUy!6aW$x=!xvSr>)5FJVX^n<`bHS-&%jHykT!0gf*Sa@ER5n+WSN)S!((2)wW_t%H5c+U45ru_kuLMm$_e-6$PVTt7{o)gLovxG*d<j`EjTj{mP9qA{myeiynvmG{pQD|g2P-iY#cFMkN{YR#@rSl^J-!1KEEId8IyAOEoad(3!Y#T#7G<P-3^-Oes`oTZwV+z9s+3d11vOHrf78PeiTO4#nF986Yv2*upi)Zc=a)GgXAk5C9E;B>yZoZ&?l7u(XqpeqhgvK@mD8hV3zv6rfhiaY|s02Yv%`P+5Ny*lii|))i_?7_l6Bj)J|4_4H(vo-6$;)%3Z<`NG7bbJc`*(@pxTC5pJZnCZ_%2uJM72A6^N>jMu+gfTn>UD2nsE9Y*fbWheyfu<cH8HnD03DxZOEzX4U+_&fQV0nmb!6|%lczWY9k-vk$g(Sn}>Dy3239-x0iGgRI?FE=pO)HQzZ=Z^!OJS;jPMxS7@{c!PhOa%K9Z8R0jhr(gDi2=pHZ7igI#;H0Cpj{yB=*w#f~Clp4ZH)kG{#E@q(>5fPDYy+jhSRvCd8Tw%I+00IaC!vU%R7)ci@&b&Aclg;$apUylLE^ADDXmCiF$@Z7)D(bVWxWwF_Rma0x(Ey<k4G-$D`3?;Wcs*;z$PfOo9w-`^0pm&3ram4Q;HAyf<eiHc41L+FL-hB4AIo67=<3?2sSnBiJ>xn#*`bDPKE;X&c3!BDn3&i~72Qfto=Bxte6Cg>ZPl@1K?DQ@HYze_zYnU~8G&pOVzCL0OeJ%ZlolAYT`Dyygi<LE+hjMZhlfV<(73objbq?klh(C{lKfD&)rnA~Z^jj_2pwo-<k8Ylm~3p6Bxv_>8#UGD+yn1Ft1v-GE?FoM4<Jk`Dyq<z=0ZbLQHdlZM^w3n<B}<8L^V*(aV~gJwJm_NDp~~kq-P<d&6`)4dD-B7D*aW?jmzlD7($VwU_qj34u!}9RRW}gz)9&BV^a_k(wY<!@`SVy5Qg-CMTL*1?TXaJ`JhAxLGjVFHj#lz5r_q9lvMx(W#O#IX(ro>0WDOsI1D5qLWB#bauHS9U7Ux5Mbesyi3F9AM2Z@y3)M_I7CI74xSLQ6+9^O`0yM!f8NgweYMYc?$y$xXty@ha9^3;<!UhgNc(Bq@CJA(eI?Vyv3UY3x|K_G&iMqvdjD)0F8idp&iIivnL83uOrh*bAsm$w76;aSs4W5ps<R}aHi=`&AS53spgpxaH78+av3i8|qOoNBA`fN1b(IpZlwmVZ@-p0V_W}9pkG1<c9K3>er-tz9e<WzQyYo%^4YM&=$?D3r$Hoy8JdusMlUajgJu}-G&H<>dL=7{a}$7jwoQ8C*Udn(6nygY<hwpJ=cbt=Mmus@9;?k3j=SJ$)EBvb3I)@c%MqsciFArL51w;45+L`Txl6KP#a2w^z)ty@}n@Q&QssM^ic0ir>v1<hP+{aoG2>TESRG2WvpWr}?#HmdsR@1s83UEK@QyE0yF3^3F8=x%gng{rO}KUq`ZpL>RXZ{dKo7H+LBE4FrppGkS~{~xo(8kf*Ao&6+Bm6A_aemAdGnVbI13MemCVTOyoMVS@X{nfS0I0vJdEMu`voC6roe=CT+2SwV2V3xScmi8umR$TV%#>j1C@G-zahwjFwwvB$Km{NBgEA(ioT)r4NT)HYZ+sa&wtkP8FhMU+GN4*a@DH-?Onry_2BgYmqTrx3MhlrV0`!zKxNHaaF$Z1MC+Lc^JMh65POMsE<xYp7_0{L*%aU7LkLIb&vmLOr+I@Owz))I)?)soh1P%fi!mV3B((75nnt-mh})%66YN=YpOOm6D3RcLiZnAn-Pk|OJTUeGS4-k8tt=db!|cXj#F%wK%>XZz>xN*B{LJ!K~!W6JQN89^?XGi6JyQZy(9U8(HpfQcB<%@{v+QdQq7I#g|j|IF>1$rvK{N~Zm(yxyOkz1+;1DOMFm&f_m}>w~Y`eb)Bf_kYi9MaHfxKlK&AIq}N>I8ILAp18AJ?wHh3VT6B_@5%%(KejLP?9A=^Vg>`*v({(a?y$?*u0&k!m8sV=?y}~eDUnQ_KvXfEDMM%iVyzy9j;TyBrwIpQh+QXOFt?YNo(|FMyPBmoDz7eWUJYw%Ruf_VYcXfKa4E=AnV_V;%;)81`rh5j6rXLfUF~#tN9|?{mHU+`bC#OPFdk*ZXN!-#(l%RP^yPidOwG=`b(I}Z1>2O5hllp|J5$!}D>rdhB_}V##esC!)4CFIk)f||FCF<4)wTs1nPvoJtlW_m4nX04n0A?9y>_8e#+8aOU0Frishn*f<Vjp1k275S{69iKEXk;L>B?0M)Xzlxw?ypHH11MdTvWXD5TQvKK2t5K)F6}%WuYn<zIrwS-fAirD4(cNMj!}UA~+&pq`^#tOhbV(w=xQ3LPbS|lk2Y-RsOB2Zd9Mg%y`{@J1RmxlAkkIyp;Cds#KL}Reqv2ZZww`Hk_k?QFjn|fP;Wuz$h5Fj<`Tv1MW4l)q0wbh$4%mSr(dAawJW192N*5PnR<}_7F;xyF7c&his@vh0+X{OUoRy*G8v80pfg6I?utxix?vZNk;Yl2?7A^CguZmK9D0Sdor$wz5px$A_+jsKxru$5R#m-*lf*tuuw=i3ldJlPzGoMCqfgHMFNY~lzcP^1`-YnILJ^SKptpfMX3o&o%2z7K3&mcc~Z~PL{WlL!HC78t&rhbED7<tN!qJwRSl{zxe8vPLQ35dqWcO>lvD*(p+P8pD_}~20(^8zlA*++M6YZOZe_Mx%>kMlq<s$*9}m2@#?cxF>ZZ#`TvQtSL`dz=>VeYZI8O`dc<`iqpjBDX(THU|Do7LuiYS?w3J1bW8U}*9Noyu;lF=mSFGZM;#HbMi(35tx%*IButh)r|K$C40&qOjn$)Zsfj>ScR3kMH}gQQRNoI|N#yPEj95K5Pef?j^4CnM)!R&-XA0z#7u0FyA-I1pIKV}KAfCLZpN<di0j9102zhxF`R&COO32Sfoum5xTaI1Ua>$c9Gc5?w1ufC!V8Cg~Uil$xjnmYQO>0dxT4Pyiepl1&5>c|;`0K`7S;bRvt=ijCyN_$(T!pbmmY8UzLq49I{$1`rScN)q6@4=nBjsNmUkxkZ*@4u}OmS<Nkaq#-(g;_d;C1mSleDrMzWIgXvvzY!&g1@g3A|J)r8EtV9bVGQd-a`TD;F7|TZh`tTM;R6+TZ6SD>yR#BuRN&)HcAdcj2k))=NR>%OFL6Az6=MwUERk5x$r5UemOOjJ_6@`Xe(}IRpima>uzJwTk4<gRc}43~CBvPyH1{pubK$DIyJkC6d<Qb87n8f6;<jwck`a~|_yY+toMxYVNj6cbHKURT#14T7OSSy#4uF~i_tjQWtKVaE_Z~9_R#d4ez^-uliF2TID&r#PBLx<^Xg#2l*?@C>^(|`oaQN^9hC2E<oki}pGbE&G21c&@vf1jkA&zN~E81DRHW|3&!x?C>RrWi#NU|$4FZY?}tg{*$o^1bb3!?M5+G{4_zrhw6n-dZwbyKKH<RI#dCU=P$1IJ+(_WLE;y2Q;cs*>u4YgZ|CHCV$XN-@IjTZ$0@SyJ_B|Al69PQBs15gv5ys%U3~T{%X(bXB`lEe2OHRw8I!Eo!W6Bm~FN;8t7Wa{McgHWj}>6ZAt5;;Q(S{Y|dB6YP6npenao)sl>!_d@kC*2*1N*GO4wQiO=GC$M%PF9fvRt#w@iPh6O#VrGIx3i9GpqC)_vt+D6?+!Toz^+f(6m$H$CEbR>Pl0Y0U4uQM>HH>u#GDbmj`@Hr41=|O7Ykx;VMVzS;cGsLc6|HmR1Ds<oNr34*^fi*68-SCmaYmrH2vEY$RYB|FBDl~n09*w8!MS{knB_w-OgdCg8*ufuz83SSW|T`~&8{MOL<|ddh-xw(YuolcnGj=@n!4#|k`p0~niJS3g(a*WX4ee1LMo<OqB_q<X*RJ}_ELP2B2dYdu~c{oS932=7+kRauNCbIJ|iLS0n*`e%KF7vNjTs)5r$=UU;MAj=l-cJlUkNUWc6!&4h|pV(t#9dXuwhem1>|<<HeNDRa**PXst&RIWVit6(4QH#s=5XnR!`H_t*@W6^x2u^ldMxO)E$`sYJzEct^uy9o7cJpoWLk7S0Vo;OMYIE|<jS4{}t*WA`5*jO0VQwjrXrmL(*nuB`ww1S^9<;6P5r6xokIU3Q?tma%(fFCvU&wGeWCH0w1xjeaXhk7x&Y<@;ol{a!y!r+Cy=p7s<<;vf0AY<pQ^?z}+L>&3;SKiJDp95|$8v|8f8OdG=P<i493Fbpw~r6^e1rGL9|NoygJS!0p6;;=6thZf^G@=`nwnkNT{po_Q+h!J@V6p^AE@bx$3y1ar3j0?YI<WDXOCf<o2@~<2;E6wJ>oSltWG}~JneA#SkB)bbbj1nqThJq7q4Fe03?A)>5ha?pELHVf3Z0gP>q6DebDb0<dF!_pYnf#md3tq=@(q1n4sL*e8jQ2D&rUU+m3FgeG5%dX)*hv7+yrjMV!Tknl{eED|9)Joe7Lb+hGQZ^uNc7<Yt<AzXl#+tz2rq5L0N70$_H6zI83@__OrEuEzK+MDrKPwnbo#}VoEq*FW%uCYOd}>~W629bt=f%1&!@~-^V^W8*eP;_P;Jcn$XCi0_Xd;_3pfBwF9ZBP-pXJ3vQpMM0<m5wC?y2;d-ED@iZj{)Zl#mxUh>8!Sg|Rb0B=cU%5n)NpRWKs(CAIL7@6jZa}3*iX2vTmp$|isudVG!1Wja#?Kb9A^(aoUwruWkVhtNk%esb`*9dK3dBht`A3(N=X%v@DUAf-{tr^WVfM1BLj+hsyz{Ex%%h%NJstz4Corm?Tkh31QC|4;U8rC;rT6xt^PX?!V9m@f7NX_rsg`$cjDwe#auE~@wx&#~4K84Au@BIG#piTD2|5;?UFyVN*564!l05(eWDEjzYv0(`<Z?a_vTX(L&P`L^<)i-SM7yf&SAfVg#vS}g(;Z0jdh}q!j#S;RCKk&#VRF4!u#VRbYJ$m*&z<#0Rh%su*YBQKB%1=Ycwx>0Ne6}aFkMs_l-C;WN+EWs&XopV3pq#O;7*VeZ^D;6ma|^7aT48Ci&`;>X0h*3u<T6pz1A!E}CCd8U5X+(c6Y^6buHzvf^j+K9N7Fd*69I*P*^vJ#B)RcRDVUGhRw(Zm2So5zKtw#+#aEJ$7N*bfk9t9bZ)WT_a!u-9I$xGMKBAj#Aml6<%ns*}VS0CVL)iyVowvtIus=d>HI0VBWtO&{ur5R~Avp?-!M*WEbRWu`sM^d25uPEl!H(mU)>gVK2xlhYc{uapwfX&>qp}Z615ja8wDZveyoTux2Z3^Q3hO9G<d#RJ5CW9wprb|<;t9)EYHRR4E~fK?io$({QVBA?UlW&_VD}f~zxB$4*ON$C>3n&c2vjo36UEb)!$OR*Mw%&HVbh>jijhz`*7V}V2s1okRe{ycG#)E;Sj7S+wpIQ-W=9yr3!xdpLW;hs!}s>bKRkGX3vJ2l_yF8?Otfj+R;ys5wlL`dA#Bhn4U-2DWEBsO*^;ax)P&Hap9l#fVimzz%dR-Mu$zL8Vw)nWo9@$0?DZ^_mZlCxS1LxA)lefpF5O`rlBmFCgordZZQpE-d0%@J-hhddWqeBa0D!Wf{WZ-d{Z}nkj^ALOKX;;d6ddRamYa(rLAm^($A9geeimo%KTBf&w<x{K0ERF(82-SmpMI<H{COK`Gc8nBQ=9Uq);YgVx=wa7K`e$b4@DN%aIAtNOKeAQs-!3!#p*a<U(`LFM~@0Gg>N4oDE;&e%*|W~6jBuB(zFxYp~=M_U^^duE;a31=0_Qi%~+x@5WB_)GZ_FfF|9iueB4cBm*%Q;H^@eaONCL91r-gWWY3%s)_{V@*#b3McTJneBV6GUwuIPfo@~W3L4tP;f(?J1FjYu?mIM(Y9>=2Xj|1S&(b5c{twAcdF-VgUlTeUj4G}@fJ&ibN=o%B$ES|d&4k{we?x)!VX45_1!Z6>Wb$-*DANBOMw-)H)8^zm(N{?9?$LPDv3>33`tRkaC0SF1F(%W+xW3%{PkvA(#o7a?pCr?6)x{P|R`BfMy-GXxqaRB0)PZ;p;v{ll>{+L*;t6Ep6!osEEMkJxqb5xM|qAw^m59ujo-onQWwas&-XUU*qDU)*0LI;m1(uPN_gGBg{uY{0CrwkZAMQUx<lU)TqZvOup+8GzH&@)|<@7iwVJq@gQ*J9NQ_L7Pg1c?9>H?-)x1o$aXQsJuP{`f3SouMB_iNjzzZ+Ckq{RlRxkin}xtu0L`P@1crpEoguz&YTcy<7<c$G(I6k9lN~JJw>Pqg+{6I*U4Y?iWBJCR!`e!YYzv6HDZ=Q5ng}PM!!^7Ob)N+{e$|UKN`Jo;#H0>^PY_2;Vf+iA%c~YpuYhvv3Teiv;MwNCtjJkO9wuU+@Ff1!*93xbm4RN7lPUG-J0X%a3rCxh1=bH_h|G8k{B?JNba%!?AkXjol)Qw=-2Yk-qY^izC>?j^VinX8b<EkRd#=?yu}cxlTyH&KWmAp5aSLH5RI_AW-Sm9SR0TL#CW2n*m|FYoS__hf*#fI@YMb?WLO@Pt<dkwm<E*0c&J?b+4(~;rIV&1PVQ(7dp-C4ht~$rEbb6ga48HkPERWVxj{>D-;Ac6lYC7uWmE+1tj~4ImpAjH-mdRpL!^awo|MB&vKqNM+=h3E`WWSw>c>cM>~&$NY~hF7Q>0bj8vBKX>DE<gOc#vwCZae6VE~YSeAmskj*&&Izj!Dvw_%02FRm%1d~)K>I7;D3~*A80sQgCi47ow?Eik><v!@W7n3>gAwb>SJ><CEa6cHG);SzOI3ggBe0*=JGXEhmQa<k+*TB#3TqTV5P8%jJSlD?C$UQ(GQR`l*3IWMFL;;h`VZQ-3au0ncJ|D3w!G5uzTpr1urxT6^5Gv{-`J!M4NEZ9by2?whu**v7TdWJm)RLKtWCxozpya`I9qy5_bH$GJ$=i|77ZJmAc~Kf%*C28A-(SM!1KVx@#K0{+xI*a6C2L(F@H)Rd$083X|8vQN3cBp{=J|`AHG)3axUh_CVZ!GQEGfi_?DQkx^#KLSde-?c(14UjkT2`9je3E-=n(ct!4QQqkPf6E%eY$6CC&V~&`bDSU5!D_<h)fQRqlN|RKjNxAMD?@{=R+3nc1Y+*x;^LgL<M~_|4f~2SlrvJfhL<O<KcSTi?8e*ht<AEQmuS7>ltD`<6Kc?9EWk9Ep?08Y9BT3m!t+-z_dOGs1j>*O$9`Be)9a4p9MUz)8AWbpR?@)~1vu;ph4<?cykI+}H!zlz#pZpulxvfhKtD9>oR;i8&S7L8deSK{DH=sNJdcu>Y!q?0~s?SZtQpkao)wmPwkjmO#NebeZI2+Z>TY%G%r88u$|P|Fl5-XvX1u9Dij9ZxK{s#6xNyD#E8n=ip0`;vI8t+Q79hMR|n2@&o)Oz{l@BFFKZnK-V$F0dzoNQnw_hGFg`3lD;Sg!J{cE3kg(|?o_ryoPlm7mgCX$m&gjC3jWWG@_+csvjY=ZQGFHnp_DT7X{>w5N(1PT$PUfQb&NN&Ry)olIoY|1Q#umo<bc4+wqnq<FPv%>Tk=|h7_-@BTiY;c0t4cf&*S8Av!DrkT&4RoV?^2IVq({>`d=J^L-hzW)c^rD4RE4<fVw&v2r`u4q^jyG)6-605wjG<ozU{0uU%SN$^o~W`kEuHjsfPYu``pLqo*`!LM2?k6OU=@9cWy&N=s*KHQhy=q!u$8-hQ}If@j^dDoey@q*wGHjlMjr75xh8kDguvy#@k2t||<iZKPCS+~gColl8t(p?`smYAx!D6S6C{gm;x3&sOMMO_;Iasn{U>ncW62wX%yQIQ9kCPq|dfY!J`U*GF%(tBMGtrxZXGvk;S^FS)|^G7b=b3dGjK(tx@<JP${EL<<n7so`NabaCIj5+T$Jb4(HIE&EH-Okv{C6f`a2NV_^YHl);aou_KpzpeL=B05NV;rUnnkbMQzandooNnEKL#$Sgg%sjM+_U&V62T~$GM*Y^`K&<DnbyZwo&saZx?hxy{szNoJ^!C-WbREd*cnd(yY5-VFKv6v(tYiEO(tC_QaZ;=3Fmj0c+9o)1)hA!{izRgzGv~>_&4!Yq%Y|Z7o_#(X=q`F{0orY~l=$TzoCMEAnV1T8+#FA;aj;!ZqGgtfWiR{652@?NUJrv1=S|E@5e)a_cV4W{1IcQb)~TK$QS@f8wo@5HsV>@uK&k%(|6_2)gtLN-wNpXK3#5f^gIg+AcyCGHyq+~2$Ic^{+#ScAvvl@CTu5i;e|S`l3uL1n2BE0E@`<UWs)isyDJ?tEmyA}6tXaEqsE)v_e*RPnGn})WVhD8-j~`j*GL`W5igNoZ>xvrb;~)$Lrt^Tq15P|>C=|k0CiuRHGI(5A*Bp&Rkmu{z=%n-bCJT)Z)*XVVXA74e_n^X3BMs3p1jen7Ze}dA%`k>pyV8ZHuvWqFZQGOwJb*s^W>B-xOoe_>`2-vuLAjwVn=yp`U#Vu;%>%(KFuV7b`bK3|u?BzhQgB3SF`#NgJgJTedX6nEq%~}nDDOQgomb{5Wz%-=CeTaG|8~}KIKV36nNhu~uf|!{PjVz4rAR#%TH((O${d8Lj7)$S$I6D5Y4U{{N&KC$eKIOLh=%2&129AkkY!y8EDB~T%wmIqfJYgbnfSOU&8Z|YD$1^2d<!qLr{Pxi0nBz(lw^_I2o&rWe+&rV1qh@O(ZToPAocR8pSr0^xwpM7AYq}&MH~Cxn6DW;Wo%@SLU^HD$Cye6`xn2}>t@JffqlB=MzZ$amz5I>`rG)L5E}|u9@lXn`6f9cUym~fb9m+rOsaq)2@iYUUIUt!TDTY{Pu*{i>VvZeEbxXelSYtB{SVG;JMYQc_st77{c~57B~8DzEjlSiGt88gY}X5^GBrW&r*7UbTvkU4`<^W4;YYrSS&RO(4h~NYPDw{WChrRxuj}q?*umy2OiFdJ;q-m~5HS!cRQ&t`1(INf3<7ul*HokPBR6MDxS0%T-Sz4Z*g*w17FDF}N@Lo-$Q7?yadSRc;YcncJ50wX#0F3LN^PD+IX>l4faMgpWqQLjiJ1pACc*VGnt%X8LRtYXT%b!>zNQg+Cs4^2qR(szImfba2y{{*UVh=!e7&0DO5SioZD2GrF63zqQWvVohsOIDaG{VU=6G6-%9+m*eTq`26%QG8;I{NB!hv^6+XZFy{taOFvQRhz;`MN_9w_#8+*^!6luHEw<Q^pA^@@fGChOY!c4S8m0>k5WS4(EjeIAoDc?rUzutc&xcQ5pghh{a2?5tHxP3Km_rt&RpOkY#~U6mfQCSn;02aV(;Wpaq03)os;Vd7$=<$$mcd#Y6FvOZO*s7L!CKYLrfXp#bZ`X|;~tk?)pJNCjSeTlq(FzQQmgAt6=X0Nx&MRp2bf0y{&r`c&6iYul57i!@oKq2751F7QK*d$D>CBAn4YMEaaO}d&$Vk8+H%C`O#9<&+bhpL^NvPYE&Q~NvAAAmqu?t}=qY@&!GL8vIeJt$8Q<aGB4lLCQ!wEBs#W}L%-;!D6D`Igk9fWm9VRpD5YSw_|t$l9vRpv5{*ah$2@+W-_r=Ba`zR|0BGnhP=Tx?0g*{Oo4-+o)E5HXrVk>$zeZ&dsdQk!<V~+4GgB-^#*vkI2mrfo#dHW&ZqFLpj!-#@eN829*+sofD=ZwU_(!h3c9M1YII*QTo_X|4~=3`aWruz5s7km7zSTa%8kLhde*EKp+H~4S~fG6To*ls#FNx0Mpes_>K%)04HSb#E+~AmhI=N(M=|7#pdSELi|WcExzH1j%Vgfvi6)whQ*oD<nf8$mN+Ycp?)P^hzsX}wmI@gU6-tJEzsY=lN9(O&su-*MZmLLJ&v7PS+y0rT5DM5u5rRs!d?UQR5<ObBLFvjz;3%7fYB9`(;2(ituhMg1Z@(19Ro7|=6O6z<lVK&AxALsdEMMI4P1bZ_^!E-OSTB-mrMt<gQ3iZE__$C;Y|)XV$oVY<NoKs#u;czVy=}-u3v#yUmt2<R{t`Evg?D9{5lj?SDSwg<ksrY9XL5cO3PE*WYre-Ne~B+Ip`jQM(9DOef;yN05Xpq?6<TGROKoH6uZ#6lcohKmy)Y!PWl7MSmS|R+}GACBugD5N6GoJBiThTtX3^IGe1|HsCOPeMbc4$YN3*AY)W4gSv;6>{#x-&zGb;!RPWFivf*zl`CmY6Ibf{<ekC(r0r80yy`(=A|G}ElR5IuqXr0qZ{yqW~k3&o!_-0OjscQf@Ue3=Jwfkt3n&STQ^P|$pyZvJo3S@Yv{fmVzeOzTEJ0m29GXa?i@v|&ABBT5S_gKJWEUSaGvZtHB!k$oB7|`KET>8-?8nN;7fe1zbN(B;hQl~Oq$nx%#QHPh4{`b@t2xl?Ohf>iG^)`Z_J^CIA-2jZcnj1^4^UbyOhw@+aiFieZB&CaB@jH&4DGfK9%dB*5kRt|sfPWc-9N$MHSt~|>5Vb*t=|B|@8ssml=73n&d2;t3*C5}M>yRcRW~}Yj9$cm@Zfi^Q_gnCa2%g#i7d5pzNOQN}EbQQK#r&0b62c6+q;uMaqgu~@Dp_Vz&7@Oays*V=JJ0^T(Xtez5I>~_p2atPX4fdaQYDPMp}^wtsQo_^BiKt76sul}k7;n<o~Uq9hd>iZ-3Af_Sc(huJTQTJNZ>0^wvbg|GbcbKJ{s-3pRSnyc40sdkLwMNmT7s{fKs-JMX+{~LAOzYv{|(=*&0LKDteCYr)7_FJ`bBtQU@-w7E6~9Ef`r8OFF~Gqz{jA`T_z?o}Sh!ia7+T?7*O163J5dF2hX0CO<XjM6fyFA#jcZ$@7-eQV=;oCDk5tMvVn$D|R!l43Xe)BScY_3?YZP*s*LlMRp*(FXw`ER1>t!#*=X)q<2Bn@$-}##LRew^H5V+*E!IP6{c#Phmdg9N#m~GUEwGIncnZ}vLn2E9J@LsLaTzj7GKveKsS0(`NsG$MRIP0$5HtgP3cUCVPRN`=d}`?U>(L%+=KNo*n&QnewT^bB4`vPCKUmZ2E1+_G@UT@j2HC<fnz7bs!Uleg&r3P34QRbJ|!#y4%B>5g!s-c)Xi#1UOY+r94qo5J~G882Q6~}0Qd*&eLCTaB!m!Yr%#IN0G8<I;8a*-kvPceiz^tU$3%R4mT6}m?f#K^Ed8!4-Xx-S?e1=>B$A$Sg|iI>i~1xq?}0@rBPzH!q@WRQ_bZBL#_>xgLSIR2KeI@ldI+h`JJ)(2q%VwIy)a~0i{EdsF`g)#x6w_euP7TqQv>1qYB5k$yj*zT#UN#j<l`3@&MgiLX~#Ole}$(h^a5o9vw9VCFUYY6d~$-^n%hlidIhx3=R%W+Bl6BfG=iV!mV1Gl8H)91ZL>{{C(pY_Wh1P8$o0fyqPK3;q;CK%w3kMQMs~489fC-92B>MxWJN>p21>6&WH}G{uD|#XWo&sJ(MOS}EWR)6yl&>DC*d8{h~l{tm)^xgbkAG*5Od`*fWc3C>B*TgL6B(?fIvnrJqo^(a2h5KtDMgZKE>pf!dSehMRCzu`o*MEy_F7rYS&l1ShFn=E>T*%)A{y|OA{}xYeSGSVGU6sJkbC!GROICyp_QLkHZKRcw)4XJ@2HAXI=&&4NYtO*?{SUmO8j)qsfSL<H)&qfmFWPPD`Z7sD@j;B1hUN(2y#XKm@rCX2B4xnju`D*=TY}vtpwXE}-p5)k;RB&$)WWV)sD85qc#cH5Eb(=SCP4DqV|0N}~wSO+enIr-C$$#0+V6JqNjS(!z<&oFQNB@%VZ(Vnak`kLO3)g0cIxBi-GDyni~|!_p9@H^WEUrstk86CN=<{QvAAf@5L2CFR=JndEN<93cL(&i_{1jOr>5)}c_d=##|{5kOOI_MSqf<xi#}s7OV`Yb?Sv`0xf69Q(+#Z;26Uf!fLlxmBaec8lwcDevI4Uh_Zyb`Thz=Z_yuIj6!gb8v_eKXS_=wShi=y!Id&(Hw#v>d(0WZh68t!Hj>;?9ghmT2tE~r!}gA;7H```+j*8Kpz;T%ygWd6kzqG?*c^rL@Oa1g$9%|%&4m-UsW9Ga5r0vVPN>|vzrLC@rFayi8geny{5u_3iqi?;q8h$)IsL==}@9(R2zjg=XdQYzvF;hCqeWJWHm~`6>a;O`PLtEf-chS9dAIYGM)R<j8HS4i#V1_U8b0QKxTnI&ABd_Q(tMv(a$~uW8QkRIZLkTZxLZHy{Om&sE&slL1xs{vQnT(;CNohfw95;ifMuNr3N|)SPVa<i(a)id?Y9gBZ`ds+_A7ik!~h)8{fWt`c_F7Q{Z74mB~8drdxN9WDG!i&*EGo=ZczUl#LSJT!#AMUP*<8I$2lJ%an)<tDGV?UVKI2A{M4BG0MQ`nD`-F?q#p32zvIHpP$tI0fSguMU7@ti7AMe3|>g70-({!mAhrIfqX`(2iZe%<qRnHUDn~3#zC=ZHCRz^Rb(%0Y0b2PO4P*TEeMAO`<0&8zXZTUG@4LURYmn6rgS#v#kFo2qBMj0&U!D~Dj9%D#H<9w1T|oWTZ~=TLZ{OjOh9x~`@_;<^rJY}Ezti;OKo9*G3coMB}J8;kAqKPT9?#W9&0%EE?F~9)8k6|yoib}<QCv#vGEayUTK_CpHboK5z)M=lh}&=;MZ|~(X&wyacmb+1Ra$?`I;Tll2miggI27H>S0R+p!G&;-U6n%bVzODxfh_es-fLcJYiHSS62+AElxOG26|!vhls6NWx;_=^YiMtN*KXiL<SJK`N)jD{}T1k4c%WN0|eM9>XbF5A*!2l55@9z`*Yg%Y$IhYq)k5(s<Bt7l`TjX0i(MiN+kTLtCKI>Q~N}xy2b?c7IsSg#k2%_SiMulX|I|A8J&wPuWLnoj!1zWzk3Oag0y05M)YMLQz+?m9`<xSn))*!O$|Mf=WTOC&WBy<I6|oG$%#dr_5tjN@Fl3N((@bPFY=vE30~5}7E4l?8&tGC;gv%BK!h%xsX%-%NDwxctVX6c#W{I#pY)tOx9q9qOFIo=n2ls&X>=R*gKtc;1i08M8{%Z*6eO+8z0v4VVi0^+fHW17p+y<heeY83iH%V@3pI-3Fay9wgOouy|KN5rRczPRwWWR>NN2SAXwq8tqe`{iBIAKOb-}vfl0whdsB@!k2s)QCBltfKC=>EGJ1S>*y=Zh8R6lbaCQ01sCh9wtWAPKDCJX#ccr{FilZu=O@#W&q_{{38GN;<o^e5%lP%g)b(Tfi|QW!Q1rpMjX0N)EsN@!~-QFQcCKe{;UC;NhkP$yuKmZ+2TyIhv$HW{xs;B5ie6b@KF)@Ax!%_{o2Y|!j%dxZdQ=kg`Y2XXiU7Y{Q(Rcxff^aH+arj^s}1jwyQ$Kea-TgxAIe28%2&ID`PuYwtB+_K_m^;tET;3jrxqLAzX&TCB-Zr-lbT0Ao@hP};{jS0rTZJwYbt08l*ut0bu<N(n49D`<PedLC_EL_m+)FyfLr1bX;xSmXp<UGgE3SM><OEDSbC&)BxZ&2KbO#O`P4b3!#1LDBku2X(KHX&Ei=@C-Gbdj)BMBWB(SVI$u)By1g|4((vr??BuK5|xO`ti9Adi*L8P2c#$1;G^dQ!7dnthk1@Y$@faxecvCRcBu)uRZZ12_F6q{7&L&;7P=`hCwIR>eh#3cRe8b?9;zF8zwFA<#2Hd2)j_@NbC^RS5u5T)~DPDQR27b3Fn6EV8S;hzA#q`ghp}}6_}?uGw%&YOL!K$lq2<5j|<k{>T8b}1`S|zYUZb{Tnzz*%ZDwaa-GEA;`M&)bYq##1~comj@vA`VDhR%rqYr2^)D_Gd^|uti-8QH?MI(jCFPCFOs}Z@i+YnZJ(P=1@5RI-<`-fSQa-di!2&Z71&`R?%tbg(;}0vClGC|=%&-ZYRlk{R34EHXLg)!4_Re*JUw@kiJ?VtEr`V~#n<qy^j2Ou4$irx%rif>IIJ~9*(Xkksn4k~NY_((M6ngsD)OF@tJn>2A9SbWqQkkg~DRrPiH0>?$LZvMb`(6O)g8Xy?OB%DMq|&j_7W=`#l#9PmJYB=TQZ7vX_;nkN4=}V2Ux8}XhlF49z6QXa=NCv=RQ*y&5AQ9;PeB4W9rrYjGDPjiLLNHJ(<U_%E(DN5hLz+dQk3Dn<Dm@I#xXM|_<}VS8yON34_%94r+!NRp!Bqs<SRv{`?KI$Q(KC!v)|v%=V57jqV}Y-XE9iG=#_2-V)K+owI2-l@>RL`twnp!RM%igZN}{>>n`b$C0!KWENAOy*Qo(i0y0#)AI}zqobvMMiXRR>fr4_v<9#nFy8z?2*XtlDB1}shLron9Y}Ov9NNlbY{AYCy7yX<A<JVxTCmahu`kFd6*73Y7jn}wIJYyb|Qml@Pa#;F6voodLh#Se#H9CAbVb_~wks;FwPisnC0zpv<>#L;GR{zyE%-G;lzg>4d$ui}L2tAQVz0F0VAec`h?Dai6=y@q%bYX}6EqL@Hnwm^VoQ|5|Mo3G%aTzNMcEcAQ6wc>YlH63!{kOoFru)|(i!R>_X}<+Yv|`|Cf(5|v8&69Oa>kP+92lpkHCm))!3KdtSD05<%Bpn|vEW+h@#rOww7M|lTj)$)saQn^iQx|pzCiroRB<PX>$|;)<2ma+CYw5lM>*l59jyNY5UT?9h|pKHGvT;^&U{m1;pq7Ys8}`QP0`RpioKqM7?kF4cePed465Z-y_#y<A1DH-dAq9YgUK`dP{@-!w#w~!kR|t+!5>7@mmx{tO8v%40SgJf0GZ%k@yvG|`&gMwq}`M!L-46Rk&5qm2BeVp6}XlZ)xX&|y=WY&L_@z`VcK4^af~>&qoM!IhAKvMZ^_j&0euE~WtM~jn)I4W98E9|e#TVn;lz|-S8f`gW^RB>qkE>4%rQ;C2ScSUESpz6t+l{0YUxAgN2p*>mD?qyjmqvDfO5!Ojv=1&27de=iljy=UGe5*LHa@SX;J5LHk1}g9Ff<i{-p1<SOgOFBLx(T0u#Ya%9bsM0#~WE1|2#CtmA?X1FpsAwuSDo6lX6srJRHZnZQKz6D?^r<PQ7Lkmt)0W}K{J^r%M4VFJb+E-0}FaXhL_t0HnuQmws!pai#nOt3naQdkY=_xyL%--B~Md9N`5Pk>Gkgq+_2S197|23#V=uU5dyiN77cA?^e8o4~C#tB+QK1Ulb48QmHIZXA47+)RFVg9pA-QaCcnHz5F+<v<-c8EY~A8&Q(v4u-bA0L*4V@{U|p*Wg<L8IhT?*0*7CfrpZ5k?HRcg4HCNNg?rI|BdCd#5Czais(zpTZI%7g;?N_AQ7#tEnby=)a!=`B*k)R5sd<j7i}$$;R*a9T`oqXMC9;0is)J4%GVlF^eZXU2_&j|V~R037CfMP_!y$$EbMr3Yk@!nZMM;@lVR^v7~)5H)6ry!RWM~;^cWLcQLO!mGzd8weaU;rpEUa{d{dZ^L6=W^MQXthNLok_G|EIzv;v~!0tBN5AU>$racHJQ6ML=xiiW6QMx%#gs3<bV^(?nh*>YE`qaoKsRZhwZ4K`bRJJ)M!AFh{;j-CZdn?u(pp}ox_aZ{kxrq(5(k^==hbP(*5v~-QypfcIEHIyjdlqflc66Y>Kb%SVv_1sG9zSzW_wMtIsG~JiWB8Z@Z9j4uq-gykT_1n+%#<y59ixo?rj@$IbPy7%aXFn;{(#x*WmK@EV&F>!CKtg|XAkr7(2rw~*3m2J}jN!fbWO4fH4GmS`CwG;+CYtdMG%DLO9~F47axFrVv<jwcKmK&79K#wC;r2YFp$w?NI_+ACO60fA9QG^+FlyAiUjt8Wi$i}7qYYG-@o0J77<@Q%B9NYDkW@Dd&Y<ZS;jk_^Obq%+VAF?Ch-M-W;c-P+buUI<k6CW6kObiE4p$pqJ=u5lERhydTAE3qawIBbpr+QBRCW=cLMRi79_A6zQ~$5rfW53TRyx0buLz7QzNUeAh2h}57j{Kv*f;F^11Pq*QnBvma|hJ;XgGtJp(BXITRF&K+LE6_lwUACjCFc&5r$#9?f<l&v%pgQ?s8hG1#pxM73fNmz{*>J{iyT<ilNpH8Tz)7k{vj9KZR=<2Fv`~{*I)wz~A4Qb}krp@^`AV9TP@ER~ioVTL(hC)U{L?DrD&K&0S6k0UWX|As)_2q|hM9FCQZ$n92K>#ouS)6XCA0cL)ZiW8jCt?U-ji1n4v6kc}Pf;iU$J2esGTX$qFC$j(;=;^Q8i=vn=}e7gwX$Z}3I^Nk8a5Rrk&u_#USfj}Dm_^X7Vh@ylbm$}Nu^)#V_fGl6(E)ODgJXx|b(J2N_UaYqWLEiT!F5*ZmIqi<D?lX{HLnACqbeG@A5enyl?1!dkqnsfX#KC1!01QGN(`04kQ;Nj@E}0Z60oEPB6|`nu*e_$8Cl&{Z*C2r*f%|lKrq^$E3x<uq|2two*q3&8Wo`5>x_{vrk`RB4a4@HXvtgZ*@&hD2q`A2|2_nd9&AAE*XpukVWl?U}*g>`-?Z4BY1b8D|Exjk7v=X8O%;+c!s^C5F?+Qb`sE~K*@(8H7gs<w9V(jPangiPeEPjXEbCo4OR?Dn3Njjr(OBt$|c#^<8Svf1i0h8*={dSqk2`bc~i~U1ox3QILa%~`Yhz{IzEHo3bIl%yiFP}b0i5jO+XX(F;C@rK75l@tBBQziMXccG(+9;ui*DE4q1Ey0jkN|^COw@J|0Ow^+3fso)G17D@jJ7o*z*>yHwRp@$#nWz3V7tyxCW#KAwpOI4+zsCAO*%SdqsH{#910tfc>Qz(GH{hcCE)Wp>-q`HYdtu(eyo#pu`YR0AumrgJ2bS0&OLOwQ}dT95{fhd4wkrIWY>9WLFw7pjuA%4g%GTp9Br0bG(<#QhyND5Z(@=4&OSpF%Z^S~a`;EVwgAgd*aYAN_v5hco<!?YHw>fiuaOY{j^jDJ=1Df#X6XaRr&UPIYev>|3}U!Mo6n;!Oi(A_OI#&5s1Li%g-@0Xde&)IUGa=`qK9Mjav{M3oQZ+@-d;<hO5%j%C$L*`8J?i>li-_Qf+q|)D*cB;y|Hq95yjQ}+bA-K9(l(;al%M2go`v&c?LstO#(a(`oMK9OOj}LStG=Zf3sM+cS=zPzej@I3OWUrLqjvq+RO9$&_;)__YfG{_)}t}b^VBY0yae#EP1?HUP5KPV9!a7Ko1aA0STbVATn{UO9zG%Mb#T#P|7|?+cgcn(~H3q|Dr3khJDEnJLP7isbi&hbXtp9WM$A0XC9%Nrci(j53ch4f-2BoQ!`*RO>9C9>THI?Wnd#v*Le>mfz`;MJS!{%`fR+CaU6~~d@|E9qgtggDLyM!L^p~VpT*?81Q&qTY4C3KSd4Bk;_wb7MC7}Eh42`PNOB0hG_2UkK`rX;HKmTQRc(^NArY))?1*Rc0gHgVoXojD4B0>0y8b|j$vq}QU^|X~wmsXdP?ow&6FolEMIG|_W-e+p8100?qDy<CwUll-9dzc2%>W81Mu5pgBDEm*BQyL+gHbli@wL_=dZKYNr=Ym%3$#lGHg#VNyCI<#9K9y!QeE_?51umW3bt!i<{a{)PBvM8%4=I6z0jZRI(wq%4YZV`h3~jGc64Ur*foD@jE<#xMVjtoh`1E&FRw$8o~}dW0j~%4ola!2n1OC+gvG54W$xP5wRv4{u($;d8XVk-*tGUmKltoD_pij0L=C&#--SC8f;BRn++{XfCkybf&r1I=rSs*YJhW?%JRt?^JuqLB9*z#Z*a=X3Noomz<}~P8vA=W5A~~>%PH?u~uMt%Sm`lJvlSOQHdhX;&$397fsYO`8=w`PnKt{l2^4oAVG@+l1%P9hXb3$TX(%UwQ-_11o>^w{i!~`LsSePXQY(pJfVV%k`NLp%#;&w%hpVr&`j4b6|veYI{TNU^)Ruzvdj=8U6eg(T<U~Wr*@~+XUycD%w4T<a?`mwi&-^1B2GVqSA0O5>WofZMI8(Kp>G^Q<Etw3vKIc?Z&JU`8DWUnvMqyiPme$tTS;lY5msb)ZB;dVbHst>@_czUw1^s5i&N9Utn{fVt;{{hsf9LQNNd+%S7*B@bt(qXR^PuU6Qkp(}~VRw(ro_V;D{okrti{+||G-285fhAG^&9XII$zG?*g5WVSMe(`~i3+4aC;rGf$^hNK(f)$hARbI4r8+`p4w6aMviypIMuqiX9|l2PKw<~uuaTpHh*|j0RlQ79SON$6MoA*rEA6h$GJU6HIkR&uc53v~{4}4`?=pF&k>JQ-#kmNvC6A%Pp12<#<A1-~Rq98E_cU1r%0&RG?UmGOOr@-fr2vr(DuG^KE)?bB#L2H&&{96?8jiLh6!MVgx~!;zVF&pYT5|s!P1@z^jc1Y=TN>YdJZdvsJtdS-j5Lvg|Ih$&OjeLz)Bu55q~sSi7$c`vp}}zWI?17_k2MPKl?#h6bSz0LFp!mw8E2s=a5p_Brn4bolgu#iqo{^(U*nVQCnB4b<0cw$tT6N3SXeNT8m9U-N5^>hBXLnC+>p2TDj9j42?GEHB<6!L!0o34PQRZX7Togtvygwt%Hk(-CC}*@^gb43uMFt?A-K!g+M+USH9NTYoO1+eWdv_35_Y?-G1>qIve{tc&7fe}6D{qjJidSVK=BHgk*luL3PL@VRhPiSDtm$+-g!DAI7oUSQjV}zOPVHI;b`!VNQo%|*XJ*#1CRafxYw&5@GU~??P-pi9M}X(QIV<>qJTn)($fP?5za}-#A+l72M}%l$@@&~1Yn)?Cd0}oYa_dpt*AoiW7m0^&+Io?Hi7nzPw?w3zoUGu5^t00`E6R1arPVNNlY{lYS?O>H_GKLmRdCe(%?|o5`9Bi+HWnZjC0~egBQ?s4{VJN6IyMo90{0NYCZ@sC$}}I3htsJCJ&P{Aj}5?@Kzj|r=u+F7A!XX{UCP{l29vFJ{Ze$8_U3!`f6quvU1%(?BPiH0-<Pr-hdRpCNUF6t}Og||3`Te++g;7v?A+y^pr4tMG~{hu327sgo5{)X_8;|vET@7itC)KsE=F#>`qQXm@o&bM*B2SoPa(&(fK*XU(+12nqw{NJoK$81mrx}aUibAke7PMGN;wj<&0l0=j`)qG_fH&Ap?xw&=8S$vb}*>iXpUt+51(`$5w(<&K3`G3U{6izgy;}w`AC=Q0VxP#1o^WCWHl=JX`(sPOJ3JBH<e4Tnl}6N%$Ljpf-iKJS0Ku-8z=l{C=PuJV)9@foI6MxIPl*A8@;e;R2lwW$x<I#nH!q4}>=EppVW1(QtVknP@QV1P~@Cb7nr5)(n1U_KkyacrCyXdPs+ivQhoxQ}HE~_l%g8Q8aCDC*~u%cuZ@24&H=yz~?JOlgMSus9DKflANgcXIDsr-WJ!S_*bG`1!f${K6~j9=zE_yiD+>3!b%w{KZWBU!YhHjxXLF^vzVshZX$X}z8>ze%YSq}zdVN=t5-$<dMfaDG4|CGDEGns>NRjkSeL9;|AbiHV{P`@4GwzfEYT=qBG1RDeC_r2ZKPjU3qWjOwxl}&snJDZ!-YI=Y1n;1C1k1sq}&;y%%e-)nE{IfS&Bb2V4b0{kgmFp5@qV<D!MwIc16H-lMyjffl6F_!vbpH{3k#lYesDV3;+yZ0wEGrI0Ar>o3Eh0@!hdaOrU=h@iBF#ff~=xe7Y{_d|`e0@A1m+O*<ohQ<4;Xh7SQkfIwk@0(b&v0;{T?i4cdXMy04rfGXOkt%43=)1I&=Y#uF%<yBYJwmce)L;&d2){R!xYKhPQ9lmUo>*(K`=OT~(4c#Mj>nU4%EhOcIX9GVcdwO)xYxF7QhvUPjBmpXxZ89*nOti77od*n2<Rlj@jZpGW7@F`!>HeF&=X-I|$Irp}pwCwuW;fI>_Pa-B*66f3BW>|HaDNZJch8|gv<?SH+H5vavb=ZB(fFc+9lQx2`aOwH+-Y+>^_M^2!7d}El*p9nq=O3wYzdAzXM7F@)<Mam_=SlBGHm!6CA7knN;AO{TSZh7)uBb$%?1pMY67TXkeE;>d@xjl3r+?D0|XKb6PXLl1cij701hWK<Ala3DX<}B0x9qNCk{?1-&de)=nrRn5{ZPu5APwJGgfA0(n<81MLWTX_yRjLi>g{}C2^s!fV82D1}~09;=-0HlgUt60K<dPsTQ??;AO{d9g>6j0#i6}fj}<2RgKz#4H`0-bxa^_Gv?)}Q8+|az2F{;BFQJR!#We2&-NdEO=c_&Bm3_#O4{!=wlqG7VtRw@^NPQplU}ffy6Mf}gQ}??8Baw=DbtH)b$vxF5fw;LL=lB{Y1Gyjie28!Qdgy*GBS;#QB*A9601wCMQcS_E-*uKDx>};q9XSo7OLHi>dEiVqIv>F=E4APx6~U0MGB73$>x)!4gSNYJ{W(~hKIAyK5cSYd@Sz_G|9)6CF2YNieJO^=Zt-_#Ru{SwecD>y?+w~|Fl)p$EmW2_$FU_(ODMTwN34;@Xz#FF@h?!!D3BBU?2pXb#s9!)|*`gssdwpFfN!?F))+_+jySG$1vxfe>9TO2-rw1&E)f+^Eq_}`@5&N_|%jzZdXuu-2g%N?=f`HIsF;sd%yQ~{{CvsSal=A(QZgal-(`ggR|jtGp@BhrVizypjhXTkr9FZ&W?`?@x(a6w%ooyntE@*Xv8B`HX$C$!}fdO<e}V8Af|Aa&7-%-v`yQD!C^xtNcF@YJ@2uUd+c6={VBsT8xDJHYho?64hD&i2D&P&HU4Z+v1_AAo{fb>20}^G8ZM+urxc)n07h-e6HRE0#?W{o)@U>u*Bp4}aDcfW(Hh}ccsRoZ@2WDp9nuJaAS^TxNV))NNLytj3W;^Ry`0JqTrO1tbLwBV3BJWBw$i!UsUXk2;jE7K#-kRKGFu~Cab0(|BHpPaO?B%Heyi9D-pqRt7^~yq#hGC9<}X`25XG3YFi~B$hIlwt;zS|%vw1^~p10=pZe1T99I!1TRij!C5faC-H&c%M-3%v$&;lEEV}t9o%i(Yjy0Wg+K9duRT_an!s}*V3R0k9)$%aF#RSB>ch(kn`6xc9pu!Aw0U_n6FN@AHSP%4L_Si~B#gRn|HI^JETqKnce#pbkBoWX!0gC|4gLbYIufyEx0W;qjcCZ{k~3ru?<J~j#5?vtDoqg*pH=6Is2M<T;~q8K;D7|In`)obsXmW3^j)*>|Z!%ZXYwAS@(5ErScbm6K}IJ1_G#Z4}%pS8G6(^QS6SE9RH<y0!v%#J7u@g{Ok`c%o%yq{1<I#or*X2Lb(BEeO475C*5WiWvA;L;aY)xNOf+7-Jh)GZ;w-5ahh!bQ}U9E6bM>PEw`G?SBPnn<%kk%L3*piEo{2$Y{Qf)fX{Cz8pV8X;PV6gn#t4bE<y(;0gE*yKz8Zj(wRbW))+R^pTIVWb#NhKURu&P+<vc1%be{QY7(KYN&&LSL5(Ta54j$#$2NLSIV=8#ef|xd|b^_xc;1(V<VL;FPg-Lw9HD&owAr!uXh<Gi=j3AUs4!;4%G|^f&q}xp}{S(b+xRC?CdWpWYsuqjOH0>)D+8^gnh!`&{6oFz~U<awOQI!myiCbPJEkzdMr{C12?``GMjtRB$Lnb|bFp3o+eBx@$4t$Lv;M=Pj}%*yc``Oy5FDp+?lY8i808rfX{BI<g@D)PJKCX8H4ae48h14-AaWB5_?_6zakTaxn<IA=IsgK)6npx=k$(*9{kuuyYncJho1->fzYj(~H+d8rT(K2r7~|O*!^-EV!~%BfAg~6!lnY@q?=eLVY3=mQDm;93r6fe=y26L7F$PS;lyA>IrqeMm1;h$56w0cT?57ve+J*kr6G%o6d9EH7PnCHZ2jgK}EGVX18TQqwo2cI$KDb<afwl)kH|b02W+O0bk$%fB}#Opp;r^W!PPcF}Ca38$Rl#s+5X*L=xeFIf@YXDlLZD42b3;u$w~=AdOB%sWrM#Dp!sA$neX`ktV8>q2sEAiBH{#5aCa81qdWCkwbu^<;#aPo~n8-np!mslmXf~p@8PXnu;-zLqyd?)C^~uLqy$mwpLuOX5xFr>|@<K1h&X}9jOjAn|Icx{<mh3txze@f^azR@9aW-+~Sq?j8CDz=k5O;-TV4ls}mXSi>GB3ixSx`$g4hi2C~e#QTF$XPwB_`TzZ_(ySv@rlk}&1^cQ_P7$tm;z9=OwHY_}mBzm9!qLbYbuj9d&|Lvso*fr8<igKvc;nH?<VGjHBATZA9pwEZxUUCd@L~zil;AqHDJY*&WM3qh`<tzR4%~~Vg4}^vY6V9T%YZGgWu__90U5N!$h}mLS3z+I6gFpcj9zb|dkx(QKngs}vL^kEY!2^Vj!V6zmfUr;6H=T<S3#~d(BkS+6*ygm(%?dSIH2{ty0A7c?o-RIi)3pK=z{lVxB}H6?KsaQkDh0)I_<1K1fm*Jv&2-jP*FbJBQEL*aR2^TKsKAci+)MX+9;1!Ui9B3qH{bn<d9~PV$hz1-fO>)RO=8Ym3^ltS-Vlszs>7XHtq@n<X|Ad|&I9gX+`kzi46y@k*x*hm;Zo$2Ja5`IKY6G?-sUb}d-17UZpi%(R2u}J>n5Fi(Pg`PpS1$)*L?a(E7-;J=N^0UqFZz?PU+AarSM62hmZEQ&-Z5-pHiVvJkr@d?r-~pg6!yI!da0Ir^F=_Ibo!-LHG5^oG|wLok$+Ob-%B8^lpc{1QBEqourb$0g?xj!{7AyQB5iLzZsimqAb2|Q1(hGp~#8sCb4Fk|NYGukM}g1#UP}U*Dl@DMxV3uge}|aZV8kfW%F+B-#o+Mo8Ilo*>mz?|74yY-{N|>*U$6l?Y&W_lZrER`0x<9<-Yd&oI#&ZLS<$}aKyl$nff)@%vwLYJ*DE^*yVJwT`w~ZbI$9nrN2$+N#dL^QY0;3PX3_-_bx^{37=J{<o6gln*k934TCTM92_VTi6jz%I1R%rlK1o>Nt23Cq|`V)9#b(P1c@Zd7(he-24FD20096}-?_XbK>pzU?+?=gfIe=yxGT0t$xX22U}V`n{|B*Dx|(i7OE}8Pr&(jbI-IcvSd-NO@6-S|_I={8U*5!@8xItKw%seS0bX!W->x7z>F+@(F2H~>Mys@m7lP@yg`~T>sE|Z`XLD<ED;)MC1@F9tY?7JC&!ZE&vtB#kV!&G-(gJ$$RS#kqW1LAMPN{$_BV&|is8LJ>YA_ri-3GR4ND1x5tyK^`nHpF=$q)-N(T)?Bj=6B?YJD2?v==J_TQqqF(ZNBVSL|f9e5oDmr;C5H&r6t0z<rr=Nc^BLTew!dOae7!jStlGN|){J8A{i64Jyx_#3SCt5Q2BF4jLFg&ekW;0dUJv>Wpkvp1!G$^*0)$eu<2i%>nK*MxM}*3%{NkukDQ6j>(`skL+!><pnT5b#S|XW5ZW3k<{9Txc6N=1j54iVxQ}FYc6Ltb@3>;B)UkkvC7d_;bnH~K;_xV7C)l;<Sv@v*us@kwT*@LIn*cX3K%SXziuYriSbHcTS$SsbHcTZK}^3Mex2b_peJV@`IYOPZ<6FA{5%{+o5GxPBsk4E$`@qyf&v-m+pj3w<~j)5s=*cB+6k0vOvy@LJ<Jz|`sMx%SQ4zF#>i7SK9*SXWiRUP!Sw5(ZapW>)QJHc_X46sqS14&Hg1~!@O4_lPotFrN9=ipVOn7r0OKivL(r1NVJ3gdzKhqG3E#?};7%`Bi?smS`SO6f6GSq^t#21%DAT~nZI&*M#M1S_kU879Upquz=*J{1rT6E^XN}^OW3PyYK#j&Ckln_NSzYXvE<@<`6)}q+C+q1ySEh-5ejR2k^T2?4B#W?{2UitIpfjQcS~n9-XlZrQu;B*hbYq}xyZPJUV`!ag1gxs`qs&%-qC@E%UE9eFv)#>;3efn}MGQpH<@$Z(GGa^>bV6evPuK{T10%xv0^-S|nY8Xw=Yk%B25Rg3=zv%q?nc3r5dM*pUmelJSJWmk9_mMYsPyHmiF4S<so2ZNGYacsjti=i>jF3&(Z)4=eis<#m1KTjX>ejbZo>3barOIn5~EU8>#Ie(OcNQ`0E!?U-7mq7^;w7lIPIYbz*!@K=#W-2#u{?Rhk`4q3`UZT2|~YP?~MFO|3ut^LWPWCy0MngS5HS!Y+V!)uu&rnYQ+Q&43)I$Ka?PMJ9Z+Zvn6TmEZ#>CeO((am?}Mlkw>6~B1UTBERdsC|D_R{gtn>@k@JX-rcLxUW+Md2Yb0vQzy~buOc@$#1kE6X<cCJfdF_)hxjXqiWIfuWl@zb01~cJAmVC}gp9VZ46abIA_Bvp{s-nXYL{@V#c9uH;^$cs?8!>aB21T!)UZF+c+mF0mKoM{9bpb5zc_WZZ&h6t;_y+m<qrW*WZO2Qdqdg!(L+-=Q2j`!JX*z`JsS}Y90Kp*j@6*9Q@6WtoX_wf;$J_r&DX2ou2PeHCqhTYfMOBi1oil<I^y>O#;3EP@S_tx{#%nHDn{nNBjXj7IP?}vcO5C&nqE+{|OuJNO^=aBioJBhn7Wa22EO81>MGWfd*(CpFe5msc1?me?kTkRnV?#wVpN=5N75|+Oq2R_)TN*&NVlthgKmCjmLcah=2hT4vVx={2N!{3?bsmoF1XCAae1j2&kP_J8zY<I6aw(eecsgqG;dnMZj8&<Fp_eEI8^qNRf~08!xY~!KjPT}Pck(~)AV1tt%oOS5O6shE(F5okK@lv_(O|R4#hUlC@NSgVF$1&uK%b@b@KxUvdHt>APeI}Qam_j0)=S_r^A|)zORcpA5HWywoU}YI+m}i4m|82bL(m2%h^zccfz?*^t5M8TJFf{GtD>NsMJGs{-mRhs&``nK_mLuHi&@r4#ZWXtvZg|mH+6_qZ1+CYT@d<7-Gjq3CsFkPa{t%Q<?aa_R9W8EJ(o^W9t*vCkBiPagiBO1mybsqzh>d6;;P69GHkROM+*^an-ycUc-|R*ZHs+>#PZ&5Q5rJ^fEx}W+t{=Q;w>(S@8^%88vAYK<TDEB#i2q)dTEmKCVC?@i?m4txt;JP{atgkj;^U3+K%VmM`-M5T9V7~c3)S>Nj=lDlf3z`mDtT-5-Yh;Yu?KXHYw`ou!4R%9|-P<Hkn9~)kqCWdn%+B&Y;BoH0$34xes&6Ne9(6FDw>Mc}@#B%Az*jlJ1n1%eklUCe!XbS4HnIL&awGt}_R;)y)zt)>a?Zrw;Pk|6b=8;OS=G(>yXcENj)Gii)pR;;C=^UxD6kS0szh6q&>usbnZLwZ6dp<b8$YF8-qZJHiv9q`IaLF4RN5&#_Xw%mjHykii9q(R7Nseq%X=Ae2*4!B5lTNIk*sGCL<%G(VE)<*a3ZBi^lQ;||1uxbW?iThc+tpnYf^Rh+nwfHU`w{w{c?&AthvT*I~AMAcS_%Wsw&R84;H3`V0J_W3AV$`gGfJ$8tApicsW%S^HL+5Zd)561oPTlA%M@>_z1&x%6-i_zNjwseqP7=Xil)gA`F5)O8RVnIcO(_6~G!;XRn;vbe+krmz!Q~jF`eS+aG2O^{AphsTgI!o8vuXI_D081Y4Q>WUHK|fMzpEytl$^si6<Su5>U4JYW<YQ&mWGI5g4Me&NStE^D2LW%)sloT>XHaDW+hhgQfeuVEdAr7N2X29LKcjClvMm$5B;oCvD`hL`BREL$Wx)2;?d{BryPcHO4DbxRv<HGF`6O!-W+74;;>omC0AZu|A>@-k)pBLR0{?i{pV*QL{6_*zDh#RXEtL_#MhUA42&k}0ays@zsm3NGLpuXJEgdBVhGY|so7idU2F%z$)w2OC{vOKd&P5#%GjZ<q3N9wq^n}r3flhzbzu;)dtOOPSSv_12ywREvP=PcR2q7L^2v*hKY8AJj!yT?h^G}|``W}<LJGQAR8|WmrX6fIh8~#6$ZVLQ@>9lh|7lFlu-l8tx*e&yW!8=_@fju|*ugCLy>?#URUaS06OQW(b*?lL1XXn??EzDIKV@k%MTI9C#8mn}KeWxBUMXHwY@5~IjjMTrw3%bwl3ry?xRu54o`lbr$-X7eNIl`gc5@?7DY1K{I^F59}1$iwYBriIEXjoRKev)VAfrI5wUENAwL(4(bt^ia1xykll);G__VQ_ciqm?Q##XWXL@jt0AT)O=ww2bHKTP1g+(~}=22DfhA#dYt>)TRlTCZ~uM#9S)g47L_dOE>%ha^qHUZc@}p_CZW-Jn;Xhg+A6!HTI*M<FJ)Ri5I7o)~7BPl-+O$>HI@e$_xB;#sQ$Eg~94z#YC*->4Hk=ZuXxyqoA`y3yxACEka{4KPQXZAfkHcU?6pThBal&F$kc}t_)mxO5MWR1Xm0SeqyXi#w%-G_Ng8%Bq1NJB%F-^ZBC}Pib|`Yd7gqq+Z@}Ho@-$$x&rG;=2PZwTx}b=!hi=N)&0i_NIf)R?i{o-ikFDu!ncP$8N;q_&SxK&13RQ$@;%pQ+gO$Hr_DAW*p(pQ`czd7OKV^zuAuAv)W^)w%FBIfBf|0WE>eB2Ccw2qfviJDz#!|`64VYb9o=dC;%R7Q0SbrX6s?>;vy5l~(@wsSM1>EdPy`_DRM+j2U7%=8;8<mIYn<IAxv-^P2u9o&HslfUo&F~#Tz0X05p{6Y)J7ONJ8J4jiD;iJGn0m^Wo18Z_rELj>~(@MnKp>&%+7{pAA4FscK*uEWqShyfvpF)pp@DkV<XE}SScatw>Mad|12!IR*8BIG-)6FxCvA+QanD?OC*02+9f|2H{mhk>f$ZYD_&L0SqjiYY*pd?twL90!E#<5sX0&PWX|_A2Ey6|S~9iD+EtXI<k}4_;fl6eL}dKHD+j_~!oYH>j7tG3*ORBW6C({yE|e~*EL4n--ZHWoM3`ophIT{4EI~X$EDr%h2&|dZ9>z&O(t>ErZv=RvZ8OcM34h;${WS;G9oz#vuAV}Vox>b-D+;&l!E6Rv6hRGw792=z3WThzin+G(iA>H4Zo?p?Uu{f+_9XeX&K?gEytSID3^nfIyfY*)LhjY7(IxJYR>zV^gt^ON_w)2(dpKJPhpedvR~B5d$P)>WY(`m6JJ2V&xItKAYC;nXv6jp`jA<fKk$|O<EQ?X-J+E97Zxla5VQa<--@T^xr**lH!ZYm|EMV@!fX9a{1oscEBd9CEeYmF=XE)H^;f{WJ;*WaZz^qPW0y^0tY$Xrq7m~(f+}qAkS+=&S_h;yE)g?3#Db}3zv?A}-kyEn}NJLOpgphQab5z-oZm<$Q;2IWYMiVIZ$^go}HhutUM`n0<ek)3mxF}KJHi3%(h#I_n*1l1H9FGfM?kDaXQJRpO(fO|tx`G_}hS-<QWndEG4m@}=;X!)x+!5;8AQO?vSGprRh5Be`OV)kW^m}f>@@Q#a2)jt<HHlnl2+Xn%!2r){Xy}yVwA58<UC&T4y?)^q=|=NKP5n~emaNg6m#{yW>lsbA3sEs5+^AClfZG4C?9&M|&AEF`Q*C7RhbEk!G|N60*tgYzg0F}p8-RIXyb|%yy73uCd*(-6B^*|{3ecI@wbI)|4JNlpk?8!WY1=IcL*pHe=oX4GD>R-o0XB`Yr-kf~pf4u)YJdw_YT$rWG#`!y05p>+0i}IM*wtGldEi=`S86%w7kFX=PyZQS|0MldK7=EuCf31hC5-Wbp7?VK^tK2?ipyj>+o7Dmh8Cb~n%;76+YnbkDuZ(`j@b?^%I7s6URTQ^?0XS7ku7DSMD5g1_7n!<|AM?4D)koOsGwACu~zUDV1)Ic7SO0F!66nD7;?{!1!%DH7|Q-a=aw7h3TWjwzBmQ-i!*-L=<tXlohy}f7>|mk(-k03lW9f5T~1w@PAI^KGrgN<9<I7)Bv3m#jZ$yUrf5Sw4I+82!ESVM%PRKO@*Sbk3Uo+<qezXlbhfrP3={z~`u&6emXSi0lC{8sJ0W&^(N$^~wlvP<v&`7Dy&^Px8><Kx>anB6cjDAEG$;T!-VBY#&jqvM?uUWru4U`tlLX|$4$(HwT=6&>F@vKY^t@130>st3YU}$IfaCUE-}G)>6#AjOxJ?Enu|UGPx<%_3bR(Tmsu;IA@Xt{*tkd?4M}XLyI?mSxDUh(M*n)z>6{}3=+PyyJJ4}G1D$LQG{`2k?V5tE`N+9{DgBoU^pn09#qk=LIyw3MSDV5{hR7LQovFaRjS5^@%Ra_vdoOy_kAz!cGC3w1Zw*s`<91GxN;iQ}qUMlc+Xn^>Laouv~*Dp-y<V0q%x`Bwac2tUMQu}j-LY033?nH8Tb}xd+31BCf6aWftJ_*7mF#}niw|Sv>!vA#Dr&7N*#G%)Qm^O@Sd@1!?7Yh8lL{V<Zf~%tq+7yM#p%n99XidVS)QX4EW>S3QeTy7;Cw|mFX&j&}m>Yd;He<9O2&NRWkF1q2b9e+u@pl|VRy;7~kHc)!-0<aEJSHZM#?Kjm;IDq<7LY^_yHJLPLG&YfFS}wQnc&(;-N*5;;Q2#Zu&@^Gfp1sN?y!$)tg{M6SbfE=n&gL^PGtU7dw?~s|LjjLGKkx!vZBu_%<OTl=TtJ3pN)jD4X|^lFi-_>lr5oF(V3<v5#qtyHX%+RZ#kuH3L?=BafNz!`F#shX#uv0d-&gQ`l1sABr{#b#XtdD3=v~<&UhMUpCp1cHa{O&$0NB}`I1<y0pjI(=+-eylLr)5wWeM=W@C_}(^xW77L3(9WRqK7XRZOh{yEUyZBT#>xz2?GEKf~UH$^xp%wEfFWbx}jlzO))cTPM|`W^zB|CZ+cg`<JAVZVX!btr*2{U6|`c^GFoqtE?Klp~zmz36V5uZz?%$GQh%4?sPZlo8J*NGgeV&cMPVmMjj{FK18Et7Ds<BEKHYUlDa+P%%nIeGk|1UWJz@=!wbNzXqjy!Y(Ikt)@1<C{oTM8G~DqMin1BB+G_=f}=WIQv3|+_t%$U8Qva81CMkfCeq{ziJ^y&Ub4w=1Qq|NTc7~*C_wgSzT5XG)QeJHv$QdI(tj-FW@g=Ek`mS#xktUqq~T$Fj^km(B|h{COm(C|L=Z<>a*cSP8}Q09f*D9Fe^@4IQLZbN0p7SDa5O4L=uCAgV|L0NkA|bOD%T*88i|cp?e48Pt`0I9^Rk~<mrAVCDH#GRWCi?VN+SuB?~L~jY?0-2s28k1R07(nvWGun7?B%6JX$o}$2`a@kso*CQYqqU14Zi{sVoo@K{=ibr5@suv;9s8pHsxYUa%3M8|~VVB1uu3$<8Z{s;de$zGiM)w;h-oGQ=^?>Qc6lRXFEMVuqRC4wzoov)|$K@gu6D9l1zRZ&gMaDuolV9<f~gGMPT}%=Apkv3N`Z>e<}GGx`9w8W(OK3-(iPJAzA#4ht%5lKs6tg6|J+H4DIbt*}RLC=M=#Fode9x2%{$;n?AlHH#LO()k}6p~pw*g&_Iz^_?Dj)0Jk_xk-$b@d0o5CG%mMz0Qu)))q?5%G>nr!iP)NY4guM)t4#6fAy!XzQPyN+p7@exdB9KWju_>aFIqS4+EAaTz$+eY&!o;>5PJ%^r<p2)x4LW$G|l#!2DXdRHHB038a$h1WTucj?OH{{ac;mn-8S8+TXA;aM&_n2&$8`I<Btdoef;hRBS5_Ch9!Y9(y>I3U&Saw(G{)zkB8cpViG)B(Yu21T&-oD5Av`*~%4pj%-c#fJ`dxMQu9TL}Zf-%AT!>SiR!0A}0kSIG32wfH({1+dnkc$bf7EG%Q^NX#N@cEeL7s$<3yPQL@5djBbhJ2H7`dtswG5j^!3IEaVd>QxF?vW$#9_?}rjDd-c|ahLQW1ec{2Zpo>jc4frlVzG0hJ6TtYLS|=_(&-zJBV|d$Pgz4*3Xb`oA`myp?%M8~<ny!h#+Hs{e`S}iWuYKJz2Q3q)fiFf}(kw6<zj%^IBH{&Cz{G~JzXJD&K6%LDU#y&vsYY*=mum_NyT;1tW0y1ULvx==M2?X^ldW-oeWY0sDS7qXUq!xK_h;vGxy1ws$9<>|A%Gz$v7NJ%nnoblTo&j-sUL^u+x{Aof?Sbpc-0+WWN-u7`d6`=784wpT<nZv!LU8n3_A_sAfY=ca}@S)kw2%={T9V0+9`T&-?Yb<>%pZV@_1|;h3+XMF~vNzl=$I3_93FxDFI@>MSJ5_vsk`Y-BC`SW8q#UDAkI*6Ee97PaIW}ABQ+wVdG=*T7wrwJr#ykaCB@1+NeAXL2@29aLj>M@V`FQ9#+O{l~6dw>x5{++Um<vta6WRLXJ!8jr{16OLcK1J*<WIpoMJFZSkq8S)sF9R=EWOl5i}RMI%ZN3QI86Mn<m@?p~e1?HDb$+c9<3WJG;P={g{rkoKpma-G0(6j&Z`vM5_dw5ZyZ?xU2^ppuNiW7uD&0|?MM9&Y}Yy+;hpZSTpA)tVR%J&@r*YcU5#DNS|9Qol%p(g9WBxR`dKORT_25OMC*pfh+#7b!BVW<K?sb5{(UZs;|K@7Z}fwQEQrluTT=EbBguhZrtds0#5fQ~9^{H+Miqig2yi`bPC@%-c}vsZl3I4z2pkXi>{kw06a?hl+JaZ?!SbIaGpTKaHsf?o#+yYKCLsW%Bj$*IYnM$J6dbXcpENTm}cB54{nlFL2yu4x(Z)<vt370obDQ5N$uXddlR%5Sy6?@R*H@5^iE8!W96pvr)1aY!P)iY>`whM@OUu9T>9|MeQ&p`Yxv#DRGz7m!vu+@c&VA*kBfqL=Gw$Cd_X=qRLzi>kB875*fysdnK52QK|Iz8KJXqK74F*X$o-C7kx#R_&dM=g9qbtP4!xWjg}t?-zZi3M2{bI)d%cnDK)f-aKkhEL6|K9XEZ(q4oUF~f0^NwBz4gaBdzC&(I8+4h1weLz1r4A9H{m@KDkt`iwY$Z3Fp`fSDcL2gHYM;JNoOx_w^CK34pba+a5j~2(I3Nac+n4@^1@_yMQ4W|I;O8ebuM7t6R#5Kz0g1jSMAh%N_^rmJI5`d(nc0qTBh|M*Mo89JzzU{NfKDBaU5SlxE^HDV#gw=st42LBZb~p;f=0>aU7cvq{KPhm+Ip{6)i$RKt(-GG+IOdZeVOJLqDG!S~eQTuw!jC%efG?)I!Co`c`JNz_qfK1Ii_x_@MCbNQBG%n5?)#}fLVP4hemA$UJObD9!b&5pAKSgnF0cabx-Ze?Kh8_cu&=a5<lCr0#E5@IUcN1qVAu^9Abcf#)W>jf^-Ejb=72okKHctC<($BNZ+)^7sXjTBB7gsh2tmu|FuIAvK<1Nz9S4Z<Nf{V2D!m$xskW<YzvK54Ch9apOT4Y-N3sb@BaA-oGOtwbFc>=t`;`|)pD$qo+bL_8c_hcm1jG5F;I4!^8TtUXX|n?JHY-ceWT2#9j>!Y(xSBuq>OjBZtNNVg@qW42Hd(zV=>1DaTHh$d~v^pN#V!H5?tym8Up>hGd<v+1=BB2+_xhB4}$t`G7_jw9uRkV-+``{wM^7Hsb)?1T(*ZTjlkX3|~M=c9xuhqx_eKPA@%J6(^WPDFl4H|Yw3ft-(8tqVsx1756dU<X663O*YMOAb3bV#ZO3GAz68f~X=ZF;mlZ@`rJ8zB|1CxPzkC1E9Htt$CX%l6K0}c?V~q>laG(9}8?*0CwdlxicL2L`~)U%zK?pDd!O`MO#xPF~yV_;_!)In!7;`Bzjyn(#tx)G&1`W;?kXr2ubnK0wjJpka#vWXi3$~U~a&t3C=q1*T!9XArEF@5BlURvZZnwDfXYjS+RSiEm5}`0opxW91$gakPp1Y-9C~~2TkX=xJuxLAJT#>yr66V!F}-Ba-T^y)r@p&<(?hKX(*4LBmQ2MNc-yhLhm?rPWl0ZvV`$raq7ubyiV(s9iq;XDNpyXu75}MZoW=ZI!m($6w5vgfm(!gDBX;{+a(5eFiiCmPN@DY6xx+J<hJnKJBomMF##^#Vwb2(Jwrlm&r}HByD#hrY{>kT;WwNGIsu%*ESB!Itabu4vbK<*>qEcyp({cFSUfMOQL*s~H?7#c9^AddmkJkM?_uaQvaH@uqbH|mJ~0*mZ`e13v=(b5Fn)1>3~r0%JC5U!R`<A%*E+`3tGNr90xl4YZ6CU})xJft7p^~-h9()5%?n>HfjUKWt7|4o5<m?(>q*0Fs>p<9Yo*_}^zQPNbaT5snJ?()4=;^7Kmgse?cm(JdpVMq_I6I06DgE~(m><jaI4FYR8Vtei3o9Ng$7L+-5a^j5O2sk6eBA1=2|!a4UPs!1C4Y+MJORP)Ce@x0XV@_I+@Mfoki?eHQuzA-~R8L$24-ySF}ay0GWtbV;dh0jd*^sd=TjifX+-UpTc`tzXtIBqK017w1mPyRdVfE(4S5J1P6vqL`A%`6ipeX+;d8Hvm$ZBu@t#0rj4~c!}0%Xt2gt}3B|p{f`X^`f%QM+BKRqR4MvEhMJj?5z=t$MIp9+7%wnHxr5YujGLH_zuystFD25(l46Kd}L*+qR!G$PQJwcfilB-9$NPKdq`r$M&<A?Jw*H<v)j8kp4ir5im)~u_~v3+Xn`jy@DgbNKR7A;Y~Rf3a-K@MwcqWcKjv>%X;s6ct5*b3tnGZ36{xhIjRqYQCE(6y6<lny{x`%KkMDnex=9FY)}^+5#!4V(tk*CuCz^?N2!<#>KaFH5r82QS#TQR<2A;@FX_6R09Nbz+v`XQ>loSaqc9K&DIfTh58*EiB@j{V-S|izlZl-m}fp;uW*iU`edkLd()H#$%OI-u1wb6;t-QEQ&N4c5zkI_h-aifHat@95nxZK%0yd@|8X_^at+zUUcN8zykXB#E@YuoST!+hn~Igh30K$aHQ4;Zp|^1`wErHk4Eps?(R!!qvv`FiXLjv+%ezQ*=?mSzqxunyrr=#&U!PVc~{x8HG2G+?LtgYr0RbP#2kr48}Kw)NTR!+2{)KIiVj$`Aq`2`&dQ|p>j(!1A5^EA5LTdQDHC>33b%XwhQ$jG09NfpHOvf0`;W;7%BSAwJm=5_pbY7ut3fVqqpSm$_}pk~O^wLlC6B<czC6I!7-ul%o~eQFVu}TH<w&9ba{1X(6pK!GhLU|Ei!D&9&d`5kKTZ+8DsIr&MSxnBxSlWm9S*Ny@M|`LKJALGp%Oq|%FFg#&>LqwZ)RcBly}q7W3a-<!}>!bF&!<NKYFTvF^*>#nCDZ~xL8coB56k#2#WBdC?RB{xK%h1RjO3W1zNMt7uN`&I|oTzIDrcQF8B$oPMaP8WEVUCo{?(oEZbKLY?UVy-h79kLj{hids32Tghy@WPdQ>q*o-8z@(j&BOQ@1IjsY2LA^>L+F2$<(1Ty&zPa{U8SKy4Z?E^;CBYHc?mWr$%`m#K6MKx&p;&S(yMJJ)-h<(xES78c@Yy8$?pVWlXa5vp5Tv;6d%aaPD489teOy|~3Sn_(B!M;US%w&tUO54MNEgrVwxE-?up#eECVCHK{ERlE_u|~pHFi2=%iy9JPNPt+x%U6<^8Jg<l5rBGy6IVbW5k0?)XehkpZPk33gSVT8W(>lo#2@YX&%gK)XeN9%UfJDE&x_|mzI;#Ft@)6EeSQosg9urK+|aK(NQm>*MZ>R!FLC$E^fNep$aT$#75;KS#U{SJ*#$81n*%X|m`&uI?#(cFzg_Ex8!2;_2mx5#>Zn`9Sf<)L-qNEQ7g$<FqcX7g#UKPaGxc%r4fi4Na1|g=BclkPm6Id*$uk{K6JnEY0oiq_1+@=#zy~lW#d7SVxw8XIBH4%<*r`4VG?HXIuInG*zc7g66^uc~iR5?jDt|1WuFJxe8-G8)+W8L4X!%%J0+9v}SoJmGP}?b4TZ>xmYUC5c9c#6IB0$C=lGTz5EQp87s;edT;;MD143!1@y+I7|JE6`G36ds-NY7t=DoU_}d?G0YK;WOD+XQfbP(^ST7ys1SSCxqK8~iP!FlHpxYo)n&G0(kj9!uI#y(oE3`EZ(#nUHfWkzTBUBJ(SK#qO=*8kLFdW8E+|GhebCcaV%dd0eCF=X4YtrrZkAojdB`04)B3Q-@hZjRusqQ-+U{DF2HrpyB|8Lo=&KD6D-o3arUjOH$kO<S)aBigShk@QD+B3Oo)%2-z{x^A9wrc|p+6rTBl9Jck2LOQ!{q-L)CfbVv-mHDlpS4Pv~Q(gW%wo2J<*PXHr0#*kRTE7h(EUK|2oa8>;HM;eb2q%q4uz@@{7@mOs_&2hwAsbW}2h7sU7IBrKdyFcJ4mx&~Vw42`$X1jK7_78@giRU)p73?+)`Bvb&l{qrT{iPrc41%-YCPP3e(wzvYlawhi^b%@;CouSl=KH8L*C$Po>t-CR6a<!=xA(AC3#HkHaI@~yx!<dqkL{07(-m{dmLXmp9ant0NEu^Ru1E8GzBDk6W+VCD$_^3;x;F$BuDwcTdh(TVY=ppcG+!Oy_s%oZT{jw?8n?0@0=j!Q(i>W2v;5yrezWe@!9EaceO<Pam4)pSZRXR%vm-fH`7@$R(PVw5RpCQ5+c>yQ+a=GFB|8TN@gvN3o_)RTKJnP6I=*1vChGIZ6vRLmQC;OcOC8FNm77sf-W;e;+rE*D;zQOZix!V%@UzT*gOO($Dhh+xqGDLZKh*^!6R`ShFt&TBxE)MBYE@9&K$=)N4M*G_C*}MHIm^l65>Wm&g-7s${?vGPRX4V22PbO{^}Fb_Qm0s|jMD&}kGmZY#RWg+<^wDZ*uc=<-s2c2m@-@p!oM0ZobS<b3ze%?u7X~s9>PW~;jxSy{=ml2!eLcAn?)Va={c)LY?%|6gR{wovMTMK1(qMl{q`97X=(`(zz|TnqgZRVsO)jDKmZmwUPy_ug8hsoTyoA0K<FdRefA7K+Thj2o+16oXmT5R205OCZ?dG(n*n`-=bAjGgrqu5`<9C~8}98*^!}>5)-yErkb4pb<ap@dO_ZBa_i=<90AQoi2KRBxxK#!)Ihm@#wW04%6x}{(SVbbKq`<?;S^uyZOE<7*5)x8bR0iV4nABl^LSZdeJ6OK41IG`nC+`3YN^%fb1vK7LJ5gjan;q{ZbmcLLa;U3|{c!I0QUy@J9MBikvPyi85}>FueVhiZ7|q5_U4%hnmTthdppe>`h=g?EAOrvw+Q#4_h0VNC8#b`q3KI#edn>%Gz(g{3aCuRMScW1HOSFO-;J`gQ&nk0L1Z)?=3(8G%G^j&peRzQ3Q1ftXQK(&O%VN3NW=Cby5D3LXZIk@fmjK4GDo}yQZGwpqe?zA-{nAmS*#TzLu0M3498Yy{hBMtjz6VmqATrGsM1<&+)C53X!!on@_b`0=G#>wjquF21MF}7V6^hH3b8T|kk=X@i$EI|#jSaAC{9Y6pUI#Z=Y+8_>h7j5*P;m*30?-yf3g<OO#-{xL1;q5m2bs~H8^}m+zPXF(TO(J!kSNZX&BElS`kygC;?4NDRy^&3k1}lDrAdNrx_9R{7?ZB?g_8lnDyJkxK9CB)9^_2LI`&sE6oo=AT8SJUr_mT)Z4U|S4a`UjPeNC9swlxQV9Wwn;#e9M31YvZscscVVr<{amGc&$_pnfY0UbW6VdVZiw4+WGVEGZYEACiu5S!eP9pPal3mkfp=M)9sXd*uD0*$Wv_BfeHOmpZas=8hNBX>jj>Ayjl!K47O@HlB=l&6EVxhGG@zuo#@vztLKN$szeU^)m$;V`8!kGhY4)i$M;YC4)4_<o?{j{r=m+}z>h=LLb(Ha2N>aLd{JiS#?-Sr`zi62jkC0*a!>AX3{?N(&6>&w}B`v=okiZZnzMIm)yt5-QOeztyx+B~K7f1S3x~1EHPWTOv7?N}>i7hg!eisehTTrU;n8LuCFw&Vy&_x>6JpzUn?VD5j#=%PfH?dZke((tA@hhXq(<UoF=ewg?{9!5>1a9|Uz)74!gU?8mC2`_p75N&#BZ1yWogbUaq9)$Vos@jUm9eYAO&3XK+X6CIr3SdDU^d7VT;0N_Myt~HuCrz>XR+eF_lihzM4goWqk?T4jStWv*&2L%zn@-fBPwM+j&_EE5o|5_fr>IIFsr*}&2s!PBpp9hW26<6Eqok`%Rmn%sRz9Z&Aw@4x4)rje{`2j#%vibP~@y+f2{(V##tVS>yl=;KySZj9K8|bNqG0N3KMeepZO&sR3yo#)MjBeyM4iYh?K=E*w&KLrcC%}(hgcB`BW13w%B$$n$g329t;z3OsxXHAOB~F-tz-~5W)I{o`Sy17}#VEmVUp9+7k^^|aF)Y>TXN)`f0dnvAmNZNHA7}JfS`XMPt0E}v8WZ``Gfs1Zf%*mqz^cw)6AfvgED(6n1S0a`7D$6tRy*80YPMn?CTUNb%(%QV$zUb1PRZB)PjrF}XBu~fq0V@09UhAHdy<mVD5kbI0@3wE(s_*gTSMYmoa$Hc#t!j-G3&v`?wkYwEWhsi=?L@dpY?R^CDKK?)@m}<cNau?g1|YYfUWyv%B+lF!l@PB$y-dP(YZE1Rb*R}GgE#yg2;+Ii9l8MNjU!;WsLlXkFW#94@Cp>C#~K0+gjEd7Cix{G|oqkFX^}?K6w1tCtJc)xNz4j)FmFnN`Y|iBGchiq}Oalwf_FU?b7WQy{DepbKy+tqtRp*+ntV){hHTen$|y-)Hl}i*NHxp)Qv%uLbLMegi|O-@SPS)TW1nZ>=GWI<sSuJW77lUzYH-o!ej)1m<A&PswPwGu#tRvxuT-@t|lo)fj$>+m6_2E^{dVYOQSRqABIVNgX|4tOB;e2J_K&GRFg5qLBrLt|7xI6lj0{n55PvyfyW+a#x;9C)INlq!IhjM{BN^B6eg%!^mY`9lH#|gk}QROQ${ZHB0w2}(11*3?`}Ud1{nk@ZXOVg*lDeh4*=k4mzo#aT+102wQ$uc^o*#*VytG8mMk+YFZ!o!@5U!vxOY)jC#HX=Ys1fJ?(VuDwE}BE1bBoq0#)*8ZptKxW?eW37xG8Z(Laued<EFa6Z=@<PS^mpsA3lR;lePDTy&Cj1w{zeR1NjIL`jvJZF5Lx2rtrmYzjRbQK_$g9EsK78~9FDjA7V)w1KC@*fQ24N<W10gyHiy+7m_H$MA$_gqDMFSx&U(x*0#zF@&Hp1hc>O0SKxfCQnk6FK+*GIb>WOoTdhQ+>C0bd)Lr$xl4ICG+cV2yCa%cjg|PC_|6HZRXMT89or(y0S<tPd!`(P$9&c$D(8tCQP}40XSXVA4Mth=!+sZi(M=svdv%!C8(9iVfNr(5v6yKIE^T;@ait=J29fJn<C0{&QmEzK#=M0bvZ_dd)|;*5*?x8~V(tbKYb?BoE;eR;FAm1W$Ms6Ud5XhQAA55PV}9vze6R2tnF`SmTSyeCDbicAVBh#`Tu)v1(xdcpnk*k(sYCm(n+%LvXRgyl12hjfSgZU;NkL1H@^lm!CGjoZ&%PSZerMfbpkq$I*II?e{n8}<FO+GKGV}w*%ro0v%vbKF5Sp;*<SKTV^*}-uh3suT1_jU6V=bP1bt2mgx18Dt-GheA7{LZr4vF%_#oRf1p?Sr;NlY7^Vc4_4zi0nTk81Bi*PXWVH14e<+2wPs4GWJsR4v{)E!nE?OcLxAklKr!jl;Ex3@p(R<pquQEpDepOZgFC&5{}l^*vsuqd8yAyA%KV7wb9t?TpwNc|S-%1~F5p)I_l<1Yz$&_eyV?Qe7ti%QzrTrufTh0z%;W+yB&I^vYo1AD!w&S{EZ4#)5BH;EOVGxl>V6H&>SHxd2dIhhfv{&tTTGE7MYe3xy^>J)?bzUdTQV3eETucu52{JWB82?Sou!!0LLyCTp<7(&JEe7bh{tkplvKGbdk~a2vb88h(Ce*(~2p`Xv)$w>;=OS=6INAr_5cis~d^7#wi`_03MDvc<!Oy!ZkNGL2*P3*#(m?&WN0{^l>Zc7$aY8#g&NY=@Ncv|%Oh2T<n>uqEV}@R!GB$&T2&;n-Q;LfM6TgU6v(L(Ha1X`MwtK#fjVM^XYd6AD6%$$pjx_KfRv@l4uAi+RWpm^k`X-Q3(eOnz25$Zes|l-xjf;Y0iudQ$go&8g8VealpwW*<pB`&+yRfOrwan12-il7j=nbZ&{3kB2WJnAwH|DXM7IC@dCCne)P$!$f+nGE35%SnnMf?v{3iOZ>#)tDUiT<vFxA*M*7sq}TEU`*4Cmp@w*7RP^#tKoDU8+cJTxZuJW#r28i0T(Yjuc&8;*iKC~9P|af<(&1iK-XTW=X6<)_uis(b2$o&<T;0IjuI2JL;-FOz!6#v?t)A9RR&i(Gg*vrQ1pjY^jd?oKt;7(&Z_vgcwt~GYcu&Qn8bTZ*TEavZtz)KgN}d$|OCW#;4hTcgtiQK%z*uaJy?X=v#lS_0dL~_yU`dz&$^0=dI$m5I3cFWv(FS_g8PRra+nGq4fMlHz*3*M!@)E$cy>cg67WVA={Q|0EnOt>K5hEX|heA-)0=rO5QH+D~T1et1_}p&Q{d^8VO@}Zm#GvD;dc6sm`tEz7dVA=kmu-CGZ=}%LbX%8m?%Y_Wp?_I#r_&PBeuopgOLQV#(wD$f8C<4NY^cj60OTHf0&@F-35eP;&&wby7aSQMIJ)VzR3R2nB4#K-Xj8U9f_LFu{4j^#ym;Um6;`YZ+@SDh#l!IX&MHm8XFxlEcl8N@_8*(OJ(FI2Xbac_WH)1Eoe4Htsbo&Q81J#wmrzCC6#{&){!BWa4MJ-|R_fk#0)v1b%xxf!ko~C>!rC-ODS+*AnV17Cez<39k{<1RF#SSG>(zvRF*4*!MHM}9K!!=V_NAbU%Rd(cFzp%g3Od-;0+ZBNYe#{@H2G63u14+&^Dy;cJ0~mW5{S&nicl2J;AB~31c*{<eK@UE7e!VH9oABOTAm5yU5quuI$(<rUfIOV+m|Mm*&lJbX^6l+bR4CuW0o`?QQj_;e8~qAJPjfq4Ek}szkZoH87=sP&MNpok`FNa72S}oq{7tG;(3)&;G0h1ZVCprKMhcnLjP&$n6fhpJ{rF6xMBV|&p6-vbsEil69}1j$$+oetbe5*4mg@YsD6RmdIaq3Aw!ByO_137De#gv)wECPN;!^FATZP~{$?=+9Yp{c*#$UetK1W)pH6*cAdU6~aIme$7mWWA;FAw=1s$h6;*n%pn#72?X%ESCn3fx~5+r@_ri+E3NMU{e5qcg&33+mZ588S^>L=D<Z<()-6wHKB7=w$4SR+?Z2w!aQrA7SD>cbiRAI!{*Nc?|)2<`OU4UJ#zP-s$nxy-|TP!mpcepo63BMfAPSP`ik+lGYwZ-<1LigQ~3m~w@y_bQ3g1-?}EoY`5a^jF!sAvV1b8Ti1;p<o{bP2%z<49dwy14IRrXt+qCl6PmcMh0b>MIeoibK-Z;Yx};g@n{{^KBVq;J!YA5zfZ)%q#4Tm=h!Z}%2?q{4C3XJ>O<A2#IPc^?R@uf@T=1?y6)}4)>N>T@3M4DiYf;1>^+CyT0LXE2{4^!U*|M7=;TB}qd#4Y38K>$OgIxIN7E920}D;!uz*Dkl{Sshq>L;$s*S3i_<4cwydy~_NSrF`X1+dXZ<R8OPnW{KZcF4sJ^D%ij)WLJ*lBPUZg7!g5=#4HWd{#L7e#dst>kGsjvxGIgWI3qU5#~NH{E00`MOOoy9LbDb``uS(!rtft$nU%^Q5TTUb(K7#ZMsU;Y2Bf8s_dD>B|pN`JJxuSzTOMkUOP?kbES=nu%eTq!WG@^zel<jPGU|-853Ux)g*Vvc3+46itbdA%jB!hoOL~)Jk2KCAtYelG<`%47L$jkPEb@?iS=>B-=^I6!GSMJ&pbd=F&FhM-K`}l@A%FzVwCh;&%<!eK@%q`WVh>0}`;L8RQWkn3cSq+P_a>RV#`)1#gR=j&7H}PI`A!P2SdiW>fT3g#e)g?VhDmzpCRturctfjcqT&(y>YcOded#HK1X-?Xzuvw#CZ==GdT3Tq^JF(MZC<A3U<Nmn^imsF06ss$@rEtC61@KPR+tz?=+o(Bxr5R<d9nNELKg`sc!?WBrn85eE2@IiDlaO9mUtF+tGo@xYNzUf3rp6(~N_@N3_v&gwH-X-IRMxA8Jv7>jxmQXnbsWVkkr-u)FgwvKXqULin<gzstOrnsBM!%A(<a>t$XCpXOX>{}jn(_=PJZg#nE@%#Xw!CrQM#$srNYnuQR6#wUut!1Xj9J=F<u3-By$MHPAI%aL5QkCN4WC>($ihy2zNLaa?f1=-tbk@byoGiph{><Zm_W5G%mYz$Chb2UW4QlTi@KTfxMc~WMkOky#%H6HQf(#C09F_eYfbU0^xtnpJ&xiD7xsCFyh9#{GaRNvV@IUuQtp<f=@Jg~XGrbDX`xk-g*GMW!1eP@Qe_^E{q*NJ!E`N&>H2mJhEi$1b%EAz6^!zo^$c{BWJ|4~&m4d7fd0nJn7)^;yo_vc_a5+3>7t!B^?6G=SUG)N%j>4_y&0y**j(<4erCpzSl@^#3Y7M}SgJK07C_3I!VaP!~tN{(HP8`MMICTKSS9d<Z=r~5@T!$r&wRc6)AS%Kop`wbO4a;z5AYdbu8Avhsd(ItKjB9*RX~|~?LVy^~gfl~?!?K<$#&0oEL2)1SnDX(3uvYwZ$c3xGy^H*eM*(C73&hi6zrTFBh-%o?twm{u$h<Br^0Rh8+Fps^VD|#nJn#f#EcW&v9yLYCr|d~;VJOIU(|BaHU&Fea4UH>0laG+%dG;U7{}5Hg)zJ3!vN*wt10cU;Bim!TNk*Oi$vuh#EF#FP`e-HorTQ3;^)+IdAd9Yt`EKGEV&Dzo^HVs6Mv&FvkUB3N2HMBoaLtb2Fw5@YH7F1u%#l@sm$MF{hve%b%VyZ<ivc{PYK~i_=+9;Rnagz#f~7K921>{xw;Ii{!2M6$LXc5>pLy1VN2ArQahk|OPUGnV<P%!M(`k%z&ehVOFd_F2Km<!UGGNH!d2(#tBq&<lb+&l5(ZKJ37B!pp{$Z-N>g`ijNk1*|8}y2L>=1B7Wj^F{)4@DcBJ!D>JJc481rag!e!VsifWO`(OV!80$EU%fc^IbE@^2(~j&T#IqQ`l}b(Xt+uom9!NtkUs1petAx;BLEay>NVwH}qQ<np5Wj$oNru?}Q0`8Nj?kzqrCm%S<EIawq#AUYX+WLFeYzyOQOw~wy+);Mn$Yrh2=SI13a>V!9}=~(Z;kTLNX9BZK<F9y6P<UXLy2MLq&<dcFS;megIY2+mx%CsoDJKbMmf{;ySEZ?PIuzyY1wOU|#vJn2c7uoT00rV#<?(_W2G0;M#poF-cogGx^Fl8Y~NCaahkf_j4w}>jb?hyy}3XN!qEaH@<o%n81xf)Oa_jMj=VmJ&iUNq%66|3reF`C5=e6985A^=`thGyQI#pV+)@9#&#W#cha*uB2HpfJuOrN8~f74<^NqxU4v7?qnJ>HpY_U!^kNXGxBFiTJ{XrB-As<(lI$3l0!EQB`PD$L24WMpsTYF>_im^&bBil(xN~K<N3^-XjXO2Mrb?Qg1J1<N`W65=s1;@dQdsF~!)%R&&0xT!L%bxll@!oATXD?~S`X7OH?G{5eUmfnIO}d&%5<z|H`3@!K;&D?|XJIo2HwpQgz5_sD9Yl-X2U@<S_N;D|yb+f^R#eK9G<3N#s%Ez6f#tYow5Dr4zL`_W}-CGcV0?Ufkbwik$=AHF-4vNxVCa#=+Hj5RBaG_vLX625kieqd;>Y(T6S+}!S1ba1rZI^u{HX30-i>F|c<?G1Mui+v~0cGpd>0AHO^<&U@~Kf)H*1o;aeJOn1q2CHLaxZ$V?7r7E3WUyP*2x^Ssx#qf-FUWCl8g)U(_dD@Mb*P-P04k)_zeNlz42RIQZrqh`aHXafpXPCofJk=xV-(@_CwYMidO48Mv0j!`^iVco&ORBr2j6w6N^RBm70uVOgtVzIFxkyF>2bE}ku`B0?%Gw>pn483wsH@R=5cA}lmpOEnTiL^5!-Hsr9_(&8<aiino!S{lb-k{vy^Bnr?EXsIvW&y^cG{3WWmG4OTJ8A$*us%VSCxq9huIQ|0Rr~A<y2aTD%|Nt=WLuf^cC1Zd+(&f`NGxp4(?m(hCZFA&&DISZNy5H@x28Z-V3_f}x|RRaP?%&)M*U!xJ6yJ1qBLF#mn7oF07folYupy@++=VH5K3Axt$QBS)=2Gmw`0CsvHh$BZEX!?LqKx++Ar(@^;(56bx6^QV|&&rNgB0g*?YDGS=cGU;9!rd|NX-UzpHY1jiy?PmNwFhh4RgB<0f(4i6zn5?;V1g1*7tYX!R#&M5SSW>3Y9H8<hu+|IMMTgILVu~aHZ<KLe{Ewxv(B#Z8fZ=N0jL@di>O#AFz352O*a<u!*!7<xjS)Xn3Rm*bp$VOBwS3024eKzB@aj{}RLZ4KxJz7r&mCAfSi)NXW|(3-X%6MtTJ9Wz>!v`OQ1|H3CrBG3DG2Ae)u!kAHoeK6Y9$$oxp?QmMqsEiq1eY2p1Rj-uG?Hvsae*D!3l3K=s_LeAQ2ex$mrHa-bdZaxWY?f?ptbcpML0MbqeKz1>PD0AK_Q$56PwUOW5@!I@mYcKgPFoo}=<uM!#eaJ_5JxG#*f?VwbT1trMszNvkd1`1psjqBJZ~%jO+-j)>|bpJCxh-S~&*AN`YcJUVr#!HxW&LsnS<Rv5u+xOts^RvqPJ%b|gO7%tYcNem}me8;Blb4%}*z-w0{PC$l3DUrp5K%wUv)7oM8RiXZ<1no}E438%&A3`%S<7Y2Mz#o!g<hJYORqVCha}E%K)^#8}h;VeNb8P%>1+KTNNoFy>{GcRBwq|~Y_JSGdr(7&m-5I$RbjcUeF5>pqS@O)BZo%N>ynQwqsJDeOAOILn_KmXe9qT*bm4!5ClDmt4cZ6~Y{$C9)i4*$jvP}{;mI?lBv5+#+Blx`hN3npSA1a>cW-QkpWA(uU+Z4UW>ou{(+T*<VmV`nw|MDEa*PZ{*e$wuDjnd2dR%DP%>4LN!aAn{bx+hmtD<rd=pyw68P@<(o#n>bgE^*>b@5}-fYW{X<jaXuTEvfTc;!JtI1=0S>BG%?Et*ijbQf)8%vSpzJitidbs4zpRg_eNPMTW&A!nQ;!^&XL`WWGCpEzBz5pi*bkI;TQ$a3j%RAgPZupkk@M&c+bu*)3}YZZ$lP0$$vdggXj5&+NwQ(c`H!5X;O7;EuwziDWfMBw1S9EYBE#!o`tKxFabn$b>t5k7zeg$-X3m>?=<Q&4vhG|MOtV@dQz&TZ&o%QW38WkE?eYF_hRi{Pw4gZG0nE0Ck5DXc&K#Zd;UC^d@HhJ~8swTi=8M-X=J;&aj0v?QPG|Ge-X1SmiNO2bkTg=x*QgOsI@od3ag`w{d_;bToc5<m~*d6p<P63>sWv-&J=|?YG}fUYJ6_H{y*SEG0#nomY^MaXt&vgk?;SO5GGNt{3+20*yXpWjm5v>tI63(%!IupwVQv-_w9#jY$X5#S5jDb63Z*F&*rh8BMCVLqBog{ibe$kvi%c(wJU)1YD#nB%?rBM<{RL8>Q$yxWXiE+#btP3-4RcOMR%8agb;4<g;m{$Ji<><3ABqQ;*ZNGoR{`5zRD4KPLik`qOJE?m_1rfv$g#F#o{$6s{K~C@RX-a10z!)yLv2S|R_M4t-#Jo^lXLEYoUs+#rf3_gO3zS(zmtFOj>erC6S2E$4R6$hmbndo?R-&jmPyv6x(q1;e&FU6pGy^}w>AV~N*-MkwMvfD=JqBUZ(=RUVM4Sj_Lq_-mSKD!>!IkpkM)hrT&)vJX|!+D7UXc^U3VLxWFSC(K1$@Gz{xi$C52<+&9ItglSXJ_LACf)o^AkU=MTckr!bGb_vK;!@Xr_NE&^ZYiH9DzhQ10)Z>8J?!sLPoE0(*=K=Au;SZ$QCvE849bFajnZeP`vOq+G;K3I=O6po1uYWf5_P%}2i4KBd{2d)`A@M4I5r*C2nvg5mFV%Oi3#Vi6d^yPu;x7$UG!*&;h`%v^DWHG)b)lQGgP(PH$Jls)omq(lJcM>A(cWe`~a(ybI2x|aHO%$DE9Z2(1$Pz5zV+r!NR)7p&LR&A&kz>X46|rY}X|!1>fk<o;_t6%KqY#|IJHR$&ku@nF}0A{w8jz5d?3;jLI7*!Jr1NURfPYdAZXi$bo{=w)i$^dZS;8@|U4QUZp9RV@||M<E;kgJ(u{COxSu!&Fu&z>_4keq2;xsD>OJ!h{ruz{AxR+!i5nARb#&-UK44!J-UOM#5Hx`Wj&F4&xJ%$cCeP;#eCLN+46v1-hA50dwe)jLWLmEt7V$rJ%k*0MBY0M_3j{Wq-F_maYVi^)9L=c2kqit2Rp6@%tijAtO(M6W!R7~CJDAxB&T=jOxwLAYOaMXR-Msym$-nk0$eK7h2HmUP?!A@m!y=q)WBhPYnn~$5&+y};}x(Fvi8vWBXgPP%<OE$!)Bwy68aW2utsVC4KT~brDpBWx~odGU0V5=C`)${rk497<*Th#gNBXV*`O+xG0QfB4YLJhFScn+x<Z!{xNPr}R2nC9qAT1-+>mBy(_Ifv0Nv6tn_$_M?~x<=Q0O-Gb8T?u*_Wa{liVgv!rr_`lG!97eBHN%YQBikDYHb6N0X#&k(<LSazL0(JayfT3Vji|nhv^>ssjIdnhsg91Sqb%lzA(koDE#l3Q+frJ>OQKIb{D#$D*VSc14=eRhpvNFp=inES)MY5rw#yzq&cbh=!7)t&fM|7Kc_Jj19EzCtrdkGpiX?M-Zfg&<-v6cBx?Dj}u0xd)C<Ny;P7zp~TX}EA&@vGU2yo#9%^>Fs{?fz2Kpi;t~+au}14de-Lzz%}7J4ye&A;V_^a9#UIRQ^YaOCmtDvkoKKLnDv<i|J<TG6$I*wcvtE1F5H$+*J0_9xH0p0!`ACct?*&5ba92SNSLL1z8b*n$rH0z#YqM0BT9TMv>!q|x!7@ik-C^YnH*6bsFaYWLwa111dJdyo{iU=$%Lwl6W*R96(MK0N?=3)vqJtj@0fCo2E@7Kkl{u7oR*VGgUFa~3v;H5;_Z0@=ZGbU>dX>~_^RJhVTp5E?z-zx!nmfi?Fv8j&fQjh_3R^TskJV$qn}}h=b_Z-$TR*I)#VE*-f_-hsNi;O27h^2k4pPhikk;?%ObYPXb8Q6$%c9TV=Fe?=fYKai1)M4cz|_b<8|1%IGauVP1Sbp371za?lyKb1a82|lxL4@9Pnr=_U=|WzIhh)YHHjH_`ADRvcy7iu*FsDLOT+Y?Kw)PsRBjIU0ARv1EwRK?D>}kYS~(%>n~J_0gQcdIGB(>G#@%ehId0-lx(J-|vEwY<HiOO%c1y?%S!8S5|8*nCVC0&r!O4^u(ZmcMB8{W7ptj0`TK&)Wq9pcAcAPSok<Z0mXFf2i(DGmqwas!=iMqs)(%yQ8Jy^G8(~~!!Uc?=tDxPkPY8vH<^2iX&3_+UhS~UsXbN#Q?Lq|H=l^{$W(Q6rM#TN-9Q?&*g`4vL{hING@MOznCel_S7bCOW-8@+Z+ouDw>ic1+3pK#o!>VlcCh?8>abVP&L%P*%Y(<5QOS6z_kYsB{D=ExF)PB4dDW7S0Zf^x!PE6SaY*6|hlQ(~=HMoe{OE@^)eJ|PxzP{tAx3a4)XIv|HSCM8+xq=I1-)tF5j=ip0E--(l34S9*<!lwS=Jm3|WS+Ew7{$$|F1U;ViW!Z*fwt%^{mi}W%#!qmJ#ow<S>!qfB+G|c2zMjMBl@`l05?r$@3Q?+<XiNb_-$L^Is%ASeL6t+d(LhK6kn!V|t{sP(yg#Sa5i*6{6x=s5$Wgat2e2r79tJ$-I_eFDFuvaL#L()HIIVI2r^CS_GEP}7MS(DDkN>LM26EACD+B`bXXM56MrempINMfg){PzanlR-tm#zZXkV_?rS%_pQ$be=gox+>c^7_OXv6R7j`Ct!$+Ft3zDjmY8*^Y>_5He*`R6jnutxcP$9R$2!`Aea)LbTq>yHF#5gPLO^A<goBWa|&~a?>vqW&JRWjfA?S$#&vuglYO3B8CoLof|?wt7A$V;N+vTm{l-sGTRvs+Z^$WF8Z@Mte&>s!je~S#zD)SCtD+cJdjQmiW=LTnrepJn-?($+RGC`%IwQ#MFB!RznQ45Y)_f>1x2Pj*NiO#Q^x!=FZfx$jidYg*yF&m8*w{vk8p?`i}%ka`Jn|9%;a05P(}<rAGh%{P`~<uuG*?{p}-KQ^n)S3ZyVvvpQzi&m452dZKRDs=JHPFRksaiPSY%BNP`>fqf+8nvH36>srn|F>@<d=KOFL?VKSup7}-G3yh<C+o2vX&Ee+YLQiT{Qm{b0eRYNaY#cAI%tfa3z8ac(2H%#yi72+`9dbr%ax;;QXi+bpYXFv{eFL{&+eRHKZBE@5yI_Q9dCbyVz&kUCDb7{yu%(2CS{U?r{;V#aNpc1j<FG9SOggJRT*P7eKUcWd&q0S@)4Z^g=dsmFe?kkB?{=bpfk^S_lE?XS8i|Cpum%(>00s|P#v<Ri+GjGiKQpShPmNGtlo*rdXyRgVJPQ5J0iHfRc*EzP{iSkBLqXGa@t9^~T;k|ObVM5y=#9?PQDq$=9`GVq`o(jYz<vwt71<?@^SXz6uG`!kQIVjauec3(lNG8Z>c(hPk&7?gb0o`hI;gvks4DO~`3P_Oo(3)7Or0IrhDV8fStZi`m!p4J}JN@OBML)H2r0P>U-0VlaosqD!{7wRN<LNi2OKLplo{a~lS`1vH0KpxI-Ol$5*4fKvqtA0(a2xuto=3-F<A%SZn+gfnLoA=gyA9rd{V4-Cj|9B}INXOV4C#P2Ui`s^l}yREWt>&1o{*!>lahR7saU`Bsy1cJ9!&$Bin@0xrT1wrljXA7LjD6w6Orl{A4s5lGZoy_O&*=c<p6HxW4wMUQa~67ptCBM$yOid=|>k7hmxf?aZV6ug^*gGWoYlAV4k#ZI{uuM!Y6MZK2Llmj9qd%N6pLjGX%a%Lk<_}W@S6GZ_-ykBh%OdBRc2b`buX)y4xksgfhQeN>6a22Ou85;yv(L4Og@*{|tHOfTB`x5TFPCy-*JXrt8FTf$e*$q!h8lxp3Uo!M>n}(@2{vM@0a$u1SC|Q#-22wH+(>ckZV3h3J1F^Wo)^mtOv01vmmXXkLd8-(xkeU2n?yEIyw&gUJWze;?LkZ?zId>mSVKv=k_7g<jTeyMT1Z=`e9TX7^;gF1<Fx9ERWDkCormA+L)VFyxeSm5771KpE~*`E)a;f8b#Z4G088=h{5&4cf5_gUrDAMwQuQ#}&(rY`nNzEWvMUm#=w)93#n5P#~KBy<<o@)$3#F$NNBJ9}48FOr%=#Pd=$sV28rPCtg-_z{lce5EYesib?X-({72)fkRi#u}I|LdA4CgjdO%05Fz{!qp=M4i)duQyV5Qdn-MFWl{8u0Z*J*VZQk8$J<L0J53IvN>j9Z~u^$I<)Q$!;KS63dDk=Pgn>oP>lHXN?73_d(0d6G;loBOhwoE?&qomLJ_|i=fD(UrD6FJ)aG9lXxbNVfV<EYZoj7e4j@n;hkYd&nt#S7{O%8Txdpr6^new!xc?+FBPn7UpWW~h`A*)k?0PBtno8#z2DSr78ahXcdK6$XEmutpTSwvFDj9BUy{HK~Bv<CzwvO6ot~;`7aIu-khQF`>V>VKW$;jN9JKJ6Nc&G1TpcX+7VIm5l|#Q?2m^H3RM{sU`GEvN(exBpNF`#dC43v<ry`Y5fM4(0+`)DzG=`KrQVr+}R>EAJ<xhPf-^01Q$qqjFKP2#?q!9R2J~eS5&)Q-_6Cft<zdc;PQk|pO`{gtXaNuJ9in^O&dd|tJ#8GJBnJu0<4t6Kvc-bYjEYJtlSVRVgd0*dbZWJvuC;;jLVMCG@(|=?6{^Yy?EKqMIw)nI`Dh?VQbs;_=Hs}UMXgom5(5M>EbB(j4SZc7|Sc}ASTdNiI5(6iFxV~)AGq}%^EB&(`HoJp*dn@L@9ss@GuN+m6gg!oY)5y``i{BH9L=?hq&$Zxk`EwEB!1hzh&kKM)BO8+e^u1$><XiQ~G|UKL4yNy{>V#ww3=2lKl((6?=zNh4e|c?%xweKd+_%;)O1CmPQ<mcW*M=xM#gSD~CW>UREiJ`yB2KOM?fJ2h&5+55QaqTAxk<4C{j>oX%gQ*@7a(d1Rrp;~6%9HlvoD*@~f8=h4^@K~=(KNXeuTUBqHvw{@&qL)6iR^&@k!2DT4JQGy1Y8rii~6#?P`5-0hb0UQXJ`!?iZY99*n_E(-Aj;2ERe*NTzsyS~}ZK%AIMWR76h|1#tchpH`$$En|$hlHL%9%S#?G%9FTluIQ({3Q57(?b>u*&LCu!4Il5~i`@u}q?UI<>mXhc+BTNcaSyRpv~L05$oX1_~2tSa4h-%LwzO3gwgKo|5EO-O};8-Ht>YHlW-d;5<;8ur*2dlEE@@Vn0&ASI>$R1oZcil%yxcFjG3(;Csh8TaBxP&tVyHw=FbM+H*2aRuuLIcRNTL1V|1bBBAX^2cIZ1?3bdgtr!aso{9yp?p;2z<lkq}fC53|3^MFICc{lr((Gmic`Z|SaqVclA0}r|fIK(#<Zu_uoJ2vHJ@zU?82#C}V^7!>S1<Fe63&msw+FE$%i4hB8}YsA1^R&%3l>WkpyA2~Sw(FG!i2+PxSXE^3je8g)^}XzLC#M2zG|fd&&GmPD^r%zFkrGgdM7{rJVjA-%r*sjfdMGh0rg0)Eq$DZA3w_t^%@7hS%prJdocr)Vyv4r@X=zJ;2WCFEj33Yl`%($MAJhRM{`v`k1HQEAKn;<;16(Z0!+~BS{5Pg^aDUo0aW1uTIOseIWUPRIglg_3=9mwfV>yBSzW`&@WCF`-hK8)7u6TdX|aE>)>;F=0LjeE%#{6?NJ4h-pc@SGQaMWkM*?619gzYqH78UGL57cKf#<UOczsKwjB<Tm+GV@Z=9biXHAcs8*Alb3g%F8(8_$yFz=3siFgGDV!02N@N5?Y(0zt&}a_z)zS62{e!G+N~I+nS7P4teXnv94hKB~bk47~C}3btuA(ptsYhS$8|-J-?(8daEdZK+xuYvYg!m8ytlvLTzVCu7%E3e~O4Q>W@tc`%D8(Renic%elFR@Z3AMJ7>ov90k#(e}>tGpB(<YCsJUR0;}+DK!{su+v}`5(5JRLmxs<F*v!p%C}RQ^w+90QF${S8vmn!fMv)AFj#mV3JV}E6o3U0FgWlbl2V2Q2WD+Tn2c&ehYcT*UNeoJ#O33f3;bZo3-f@PHO}%tbu1Q~$ay#^qdAYr@<<jUjgzs^$)M0?!UN*skuW@u1`P!~5!l5?h9v?PSU`MyNF5o-%N!;|VDKn_0RrZ$R32o|PzNx8TrLTFpTqzJ3v;wAFrk6*d}KTvI9OWBjhM~CyOr;Bh?oZt8jnT?#O8&lUIUK^G%^-H9aM^38hmhG@1ZaHX}hbRUj8E9LUmvEd@FJJ`scYLu65Xdy}0y`Pt$MLf3>bTA8z`y`%1-3yi|AZrOo(v_?_+x^Ksep)-M0W{(SC?Yu7LrJ5`t8)v@!J_ODLV#9oKW&#P^9G1DEdKi&P;F`JvOJ$14EQrG6wL`TlU)xUU`5#JXR@h|T(`SH@VojG--dio(F9=am4;@ajs)?JJ1H&^m|u54fEiN1TO-~X(R*~u8rS#pxR>l)9~Ud&X!*wOLWa>?&mhxKK+peI-5-I3$!?`4d4$h@QYcqm=%ZukKPl9FCfj*XnyeIZI`=Xb8@gmketO4Jwm7PIjzuRA>px4iLIuUSB?u$w|1QKHw2_*~OFem~9X#dr{oCDYyx=(v;u%wl9ttOGQdYanLq7%xUwczIdKws)#+DdnneBC;pX#<9;|XE-(`bRG*9mLVyX$t2-j(wp#j!L`Y$lx@G2-Dav*_Lyqfx8qi_n-d{QgnFIof<x`%V)4PvA$54z-Q|6-UllMEP|I%fv*S%F6O^p$B+pYs1Be3+oI|9gcX^JO^P2q>VxvJmy8~dOIkbe=&izKxS53w7jD{PU3!PZ!BrZkcue|ko>X0N-2{yNsNGCcuUOr5=)Hu>7!NJ<2mBK?Uw#&+Suq$41lDTYjs!KXXeYsV{Q?2FQ@4HG>e0$vc*OW*PBU%!cAO{DkrQ_hxr@Y0Xq+Vj{`o^}k(g#cLKK`dqJDc^%nI?VZ=fqlh6dDXJY!>U|@t*g#I;QFqzf6RV%{iFGXgH4rj#k}G<7eXg{%gIXFSKvUX;EVG<zX*R4TzbQ7ymID5UUUu)p0kE2R06tj)z@<Bn-3QGx2<U;9Xwl5gD;AN<9Dp#A9JWk!<5}C@#*~*l3=OiHQrmc<gdf04sbz6cLxFQ}-<0O9aS*NT?bIfxB}e7FY|i6N{G?8D<gRr@NSa+s}gr5CfA?Nx3eM*$hjLKW=c1<{QL|w#Xi!bh~?&j(LjI2ItHp>>^H+5qU77gvHilxQ}H(+*#mVSO8GKv*39sEP07D`$DQ-;pN?nJ*r3~3a!YYZ;B&yf6?NsB!!Wo#;BovUXVggQOfQwuvncFOW|SR1O%e}+n=8lxunNv0;S&{1#*e)LR0f^aut(j({^E4-Kx@a=HlQ6PFO0dJye;9XsfoXmm<S6AtZr_Pl<$o66vwa%*KxY_^TUL(#^M2A=s9hj+jc-SJ$Uy8;qvmQh9&TO3&n*a584#&+Us$jdoELqg;&=rKm*1)54NrG^L0#$zYR_NJ8a{Q>Y1o5(AP~$@(ym3MGV;g!WafqF%!Qq}+uP6OD%QojS=jgTd0aVwI5O0a|T_SR;SQPMoq(PWYjXBv3?I%>MY5Z%Hrcql6?(ftaC}q*i)W_FbcYZwQJw(p5T|O-2*3U%Bj<-g*sh+9ztp_qVQ^YijgeY%*B;+{tJBa~#uM8M)Up%wkJ#&-qWqSBUKDnh&<&Pg#1OeAKBS^3cJekrHhkee|A7Pgp2^IcFrLK6GDK`P;h}QJsOrK}CfUK~mA6A_7FAK!^YV0wsc^LIMN`3<_W%k)Q$rAP|T$p@M+~0yMyb2a$t_3I-7jhyWSDK?MY=m;gawLWKkf5CRg2K>-jBphzm9i3FQ~0tXQeAUt>w5g>sypr{8DNB|KKq#^<Yf>0#ruhMSi-|on)W>HgBsFc}QoUHh5mn+=*ocoN%o!e!*p7X8iHmgKh%&FJWy9OP|HuBR!A9QE+-CE*xx2M0x+<fRKh#Y*+k=Qh8?+)A3PMoD$XPwd!Gw)BLjcX48(xvKq=rtR*91m@y8~aP%MZHLq^h}v<u5nc60b76bJdV|nTO0E>X^$%()ol;cA}ZCS$4L=q0i19sJXp*_f`dO0NJzRWcXNV5FI@fTx~}{dx0{8MG0`1s<yPwK`sj;^JDGD}_L6ZiG19Z}B}cqk%@)%p-?z79D<017H6D?6RIOviSN)3ldK`Aocq*GCVrR|TXa7Zri5D`bokTxTigH|rc6Cp`SA<!?Y*de`UbitdQ}>lsl_ol4+1N>@E+)iNH=JLmX?w28F&NYELA~AQZ3$O44BdLyxzf8{>!b~)k1shGy~pO>I&5^<=4RE({WYbwItO#xr_P<ac0oGn?Q~to(?Zr=-gb{7op8T~pGMki{l)!0T+@vHJlkk&?B$X3ySa9R;~EtalSV3Nt3#~dXPRywp9nso_fwd6C-H`Us2sBj#(J%}tf#%WyV|J@Vps@^`FjM3&u^VIHDpd*x~T4x15+*baPXyVU#bhuDY~OBs0+v}Xzp>G1{zp!{p#ydFE^B~w-Y^HUVBpOsoun6c`z6c7?IVpRE~uL^Xn#1A}zaX_R#j&d0Fl_6N7zSH}fo$`ekaCh2?t}$<^19Szr<20CE820Ym};6v#wEgf;JTp?Ve{B1uhO@qIWdqGIJVp`>61ld%tT(-|RDeSqQ>S4whPW8-*w5eo#AU#KLNDwVY>5F`QPKmZsTlgZ=(c{Cmn^Dyl@1VYM`3y>qUNGZ@XP>2|Epvb_$00aOK01yDN74Bv{J7GYSo7fdaF@v%NJNz&UxsXz{vu*U_a1|x~c$~vN{I7x(jd{h_&hdy?fryPg-l01A&li`HUYvsHlCqWjkyDy<ww^*Eg_|qTP>TfhZN8obJ34<Zp}g;Uh4&#qc}81i>BCD-3lx(o`kwF$3D-;`!>~s<7Zfo_Q?SFaFRN5L*HVj4E9RE|$K=(!rJAG%(C8|7xezpT>%Y}TSE>ds+?lOXNGf3qt*<^1g**{&vk}j<k;({`=nnk!DTW_#KQV*gawC_=AvUW?5lmw_TZo$hU{uARH6LL}qJV+5afpH8;7sVO0*&^JZ-^$1rN<>Fi6I(Uq4tO{kZAd#r<H3VBvO6zn15nb&lUd{yUnH}AK^&Die^=|-$;b>#X>}EKBJT0dlQ!(ySk6dJeUd<SH?MXP73|t-+ZWSXAObbitU~-)Qs_3(>juOC&#z1xHhMXa20#?osk-eZ>5uqCyG4u)2kY+swUZi-?BO*=U3jkjdlR+u8Kzkxx|O6vtgqJJX3<31e32M3TF*~*-(wokQIAc;ej)ti4IHwYyo((Hu{O%(L)FSL}!Qs_lHPxJ^`-Hi#e>0q(C-MY%tHpVy%4j%v4Y0%?`~Z=Ts*0XC;kr=C)s$DsFBcm!V4JZAM_BKCjzUA?WJk{eg03cwOKH(r*9bX(GF-M@ecb0hQ-f0$V-Gh2F@k=)=>D42JX?dzDniki+3-DoIR+o@Vf#y2rW@woK&3Xr;!)NRdxrqG-|*)OdiYb#5ssZ9_X^OY3BCg#njJ_XF|Ckznje0m$&;z^=r~3V@ka9tNl(r%jo)uwdA7FWwSJo5Guc;hvk;yrAj>j1dQFJzb&br^K~Xil(iQ;4nmu(nZbvT09o1_MW9D<d%`kxvBHZEW1TNj|jsEINismdPraQUeP;{cYI2)G4f-Qr6U=cqvB;eRpuDE5)XQ+azoj+iOzrBmoP%AhU1*#OZb0%4WEn04h{-Lw}5--K7fhr7Cy^_o}5ZEfG~m8+5bc|fHi^2m8jtVrfiZqQ3QY^N3_RNSMt)Yz2lQL_dgh(@`bK@M)<JD?t(AcSO=m}C6ZbY7<mznliREUG}2nwjf&+S;fJD#kJchS@D?iUvXJKt#C^oG?(@Fk+FD(>I|gL;97k;k#AFZ{Cup0KovCacAsDxO2cn^dal+!Lj}mgh+@GFZO&Wl)r1H^YeZYKvohu+BYquT%=gTKC2>eg2pOu{=p4p-j@d-HVrkU(lU{P{?vYqSiC2WI6;G={!4Vy#XdX@f(Yu~Y6P4j#3%EFTrnPpWe!VT1P9tL?2v9Wi_1<2)s?`CP*hZdf2RK*az(Z&WWE1IobsW<5Vex}cXh%tA{h(;R6*{dw^Z_uDlzP^9>YMjvo16bg#j+ba(;s*#;*lq4(WP!<hzJ8MY4Y9Y&&=^I{hFAHS6M$%DN&QPyN+hm`x%R+^O{r@B+~YmrAQ)0uBFSUKa7gacpIj(@^fbNVgu**hl?E9DdS$D__=Xp%EDiu}*xbeCq3Vl8Gru@0ZHbd}xc4vKF?>o?fS#y9F=Rn>x<mVYvm^SP*Md`4mc@&>Yv{9_rT@gDN85cMsFINua|s{>y+`rHJ5Q+tgz#ZFa)=l-N;T%rHFgbWcKA(O`ONn{B>bg$iS^D}{fXi%A+q^}^;O_IayW$qr<Ad60x%=>4<wwhydDd0sOQ#=na|`C8HD0X6$UlF@B*e+&a}b<80!E7FOy9YTl~`lQ@RuQ@;P91Zs$5vtzqL~CguBnAB^XPIgn344Hw^EmNpF`(xLoW0EiR=+m3gd*aoPxUv>ZOi3~jf+30uTGjJF<mFRV7F&f62S1?PU``5^u#jlaV>b0;-f3|`dg0Q^{{#{VsY368OquR~#+hc)!T`}Hdo1OK4#z=vR@WHDjOJT{cw`Xjjf_JV$+bu`mJ%(!ccTA$azc)BT&0b@=S1K53$)6EhtQL!fOqSj9WA0#fRHOOu&D#1xpO+;BuGD#C*(BWU8MVM*y@^dhh^yYKkw#qLog;cWD_@7vjB1g8b<qHe<?;V2qdN^z5mJHL*@b88y8JN2cLDlSTcWMh+5Q>`W|&r{TmU2tEHu^sfZNIQ%fis|2}Bb2zifv9KIVH;DR`3M_h7BW8b}V@w$8(mq%8cze;F5&!97KKjAcav=36wEc$y-7`0($@p(}u!VgoS}`G88?9=~bdB$Gk4dDr<4tzXt7&NJyuXCBF(_ynHJMJu*hw2`y`_>gUe(I>FO>o3?;0CYfr?8CG5+91E{91=%AJ4Q-pxnDoX&EAlRC++b0I-~|W$&#n2jE%{iOxby@jS3R%7e3@Apw8PQ&?-;uKB~N71^^{nv6&}=H&ubtg82m37K5hPL+Q<JaTTp#SAU2<iBFcCq0+Nl1O>4>G;cJ+DBJse(I~DDa3Aa;(_rjTqxF+ruQn|_+&mShjq@L>{F`G0;$#I;Vs}=FXk>YYIeCTEE_C3@#5CP*x@IPfesBhh{P)yJ&>ewA6WjTUuW~AB8dBhHlDqkok1~f!hWXj7==9%{9G?;$$(3!g;w-<EYHePtagQ#_e2sL!O#h=V--YxBJ6~uor8seHrbhYI^fKBr$x#uHT+FWYd{`J$#x4k>hi9wv@qA~JG9xW8xnz*Ekj#PtN(l`Q2N*DBD97w&1GFo6Y_DU=SWh0j#xjpLNYGH+$j;CTlgb&AO$mK{LY_cqeYZMeZ%`?nV<d+f5S4p!Rmb}QbX(fA$hM+pGeqQ+P@rv0jjh_8?Otv!?-6@^BIxni{~SL*B7Q$AhaA)%HU`5H1id%(XUDvaSF*KIDP*j+O%bIN)Y=O&z(r9J$st9vYSdX!h7U%({)7gIxx9I`iO9b-TRMOgL;LVrvO2-f8p1@IpPAm_AZd&W_a<$F=)*Rs3H}s|JoB$Q#q1K$FWEPchM?M)-2MeyNocDjm!{q?!+?Q=7XesZg)(njHC!OWWr<}qVH_Hwfd7pJaxHQ`3A<5Js*y+2-O~KL8`Lb7UW-CpI_AVbrgo&_3l#+U&L10(rZ0eoy}3Zbt|tt@$z)YhCb!XRBX<5(Ta7~J^BQ1viIJ?|u%fPxHK!hFk}#LJ!K*D66k>XgS1_DII)B$dM-5Y0_?>KVVqrYO&G6djyKd}|^N9n*0pBFd8U4eBDWeu|tnyLOeh87f_v`R9)GIigsdrgaqKTSn&2J_a4>)b1FdR8I)`2FSSzy?U!X<hepAHHgc$HA+D<G$l=QI?}vSihUab4uXF<dU;R*RF_PyLK!W+^U9_wQd5<E-ed2d(7NLMbZc0$gy9?s1m}t<UXR>}zp%xP}CEuUCD#hbt)RyNytIeNvIIDJ_YGa+(8gH0?Fv(Vxf#c}J$_xJ<w{Q}zyY_WBDS#^{~`U$Uso)DrKw8hs442k;pnUY<bGlWuy%BdG(Y3~rcD1uzVsSgBX%`i?=(s&7abG&fS?Opz2|`hAJTxrn5y?(FP<cnC;ia<s_f9~=Pit25vUrMQCX@|FbzG%8yiDnevoE<aC)(ZoU#Y5tl11>um(m_X9n>k>gplhAo9iCWa|E^FA9?p(1{20}V7E(fn3)nNfR67$S`B)EaF%DtbYxyS@m4UPq_AdD5s``4e`(~RPsL75bmnmQT^7lDFDm8Z>lB}nvjb^$>cdI4|SSrwuGMN8!&(rQh;i!B9e+of{6Ys12wC7`l{o!y$s{oULBN0y?kJJzE4I3XUpy^p=_?90amdLYFMh3c4H8@aardcHB^`f)&5A(4xv1ArU_WrSkCcrvw;{zQ@(vRdYIz4BhgVqu@SY~8}IO4yTMZ0*PSe36g>{!ju0FaCg%7%;HIcksGLI1ZB%&PoF3v>)#Z;s(as?<Cdw(bE#(NzfaVIpXN;>0y>roB`?<ruT3GMx0AKd_-yvqaQEM8b|FGCKRqq(nN~ZE{Cp>%r>9D3ZPHtvWwAdadkx+UzAfjr=RiVocA50EA7}E6}Vt_aUV7Oy(opnY1k}F+E%KgZ0Xl+<(WU#XY>6GgTpgX1;W&1*ArlejSbI%sebUl=dR^?g~WxC^sA_>BJM|<4O&LXkAYEGKfp8y#)HybCt5stuBWo4M}x9+@ZUF<pyQ^q1(Zvq{Qt`hkRvY%#i*||(1khGC9Ijc6%oF~WSZ3g4cYOI?XRZS@q1uQ9wjubk_Vi6Up6aNP!?|`Cxog{R8mauf$;pBOd>+EF9QrHizVxh#r)#nA9=tp1<_jhv<N6VguzGYe!r2z3A$Z_+?$q?l}mkZ^@OE&h)MYv5Xd6~SA)WH{Ae_(mQ|G*8?aslJ;VnTu+=^qvyqcblXwo3Yn=ql7)XFI3k1b**ITB+5Dz~HE9R)>p4UDmW9ti+Gq#dN?<ePRF+RLoCy<EfXkHSf358K1_%Zuqv-p6l2J$0>Qdw%ZnR}wC_5di%W!vkIQ_@irnDyB^@kF{AF0)CcBBj>#FIX<ZZU6s5_pEms2e_LRzw=)cCS^{}0sjqcTG0L$;8!-<cGO*H%GJ#l3{_+d2gtkTNqMV@kE_GV_ZGn;w#5l~OHZHq9wH~dt}En-fN8Tq@L~$+AK6&%IVYXupQwy&QOS6svukH%ox^xulIzTh2k5H3Jk|BQRn#XFqizQK7q`xcY%D_9+C6Bm=-LyP{+P2E12YQ!ArItq#xBkcOS}>?^N@iOnn|-YersCvh9x-$47`U2k-n4ZbY$IezwgXR%Hc}~HD!F|;GSLVrcOtd7<?t*OTE%@lJH6Qfm_&Hi^PwlXdD{&<D3Ni<iF84z=Jun5^=+1Lr+EG(80{YZRha}G1X@>-0M86At$(z!w4d%Y4}?c2-G&BVJ*yxW?TIv9hNo}7Gw44+%1DDfzpP-F(wN49D@hV7w6NPxN^lt{P%&6rbNEVrHq+%=3F~>!$@y~?3U08%!Uv!A@wEk@G8wIbRITSdX?=RgNupP#SEoWja942s9ha_;j1l;ojsT&p9h2u7_raKI%~6HMwmKDQf|I-n4+J7?|=hB)ydwgiaBedykSLzExw`-t17~J1g7>1CJ697Qv(Vi(8zbiZ0<ip2aa2A$?owA1!pr0M;^^qLuQtxh*9AvRdG71B)Rg<&p;QSJtTyqX#J8BK3ul0HaD|mz^vi)uyT<&VD%oOE+;ehM@VCO*EGDyPckXY2%C}G%qd3!R$OX57783LI4O8>LOeEkp<1IRZq2DSxi+*U{~ZN&ARSHcFYndXYUT#1ZMep%%+bGcz6<_<EJp3lSVnwKlM`DsBP2^h@H2R0={INa!c&0Nk$_N9G!FE(ak)H7n0SPmZrEr}X|z|_+VRbuKv-&QqX3fG`IdWjZ&WL=hvtnjhn4EFk_|NKmreH-N=7hHs_AiP=jhSs&~JG1{^Zlm+G9XU<E}ZENkQVBGu#SyH~g#n@zwp}Hj>NiTAjc&4pWSJlJkwxo;91V3BCZZA-Spx`JI6<+-Acy7mZ*UP;4VO4WPy7xVaseVY)>r&dp|d-3Z(DKHdwxvGM;#41`nSVPz7@G9eJI$p({T;;+3aCjOv0|EKPD=fv(A(<mgb;8<M65#QZ~*X#~D=TL!qDH42!zE>Y1GQ1$VLzEZc<2)Bl#wV@HlDI4KBVZ@DfG&N+8o=l9>^Y6Rd1-!;v!#CC3=@%i!~gOMo=nZd=d0pobrQw}<Kxr~H86XO>O{j5saY{W#fiTxAR5aFE|it1N_U8jbnzZc75C7%MDVfFxd2;=7md3H!y2Wuns0n(oRE28Tywe&GC0Uth!NJWi%}1UmXEu&h~Bjg<QA1Vn<7mf8@0#_UMinAXze4zDb)KV)*-;w3ltfT!#)vX)<Jf4$iIcC<O%$Qt~@aJNgbdc{arPxy1*&^d67UI<D4f{{H)DUH;9(IoA`6F6LqkAu6askfFO*oI<Gybn-&47#WUpg;@;8;ara*$H)U632Vrp0$+<lx4xi*aKu%Y^iDUpM1y^fy8xZiomM>9<@CcUO2W;tT8jz+dtng9<`-%1<xTneiw!;mF^1>wVScZInBoIxiFE*p8#37JK?s*}+%mn#Y%aW%e15*5z-Q8G}goDpW8tdy?{(K3-T6F?u8Q^10HHIQK>DZmBv3#3;dYb`de;rmIM{hlJ3lG8lEi21VAfva$G~{JD0qF5;!5QAbOWp|V(Nj_r3O$J%)gZYjZ9*iv^S5x*{BKC+rcv4J<!s1Vh%I>3llh<NAPLKrgzpjJd+ft~E>Ox@gFENn+rR@L516fl>p;y<=7g*-*i!^7ZLby?1EU8bY{zf4k&zGY4aWk!fpgM7zEHGk{Oz3ku<;=Kj`T&`<EX8RzL~O7`|1LOyoQ+dR)<207<399m?h(q&xQ!KU^0Tk6duqf2ZO>bZ72Zrc@ga+%q0D~V=lOl2Em32^-e7WuLVC+nQ|vx?eERFnasE>s73a@w-afTQde;z)r;m(p@zJWjWRL^S#!lNwvRgn==0!a`c_ql>?gVsR!T$PwSv5^wttiP-<Dqi%zAzhwFs)e(Rq`N-EI&)MQs!4?qU+jkI3Y^{x`{ELW4Mj4cm4YRrfJ_kjf8pnQq1?3TARC7)~5O2UT#2L3&c5Vwblj1cN*q;)i-mJC&0=g#buD$q#U$eGi}D!mU!1=BGjZM!e4=&~mWn;=WZ7+2FFLedA%FX;dCbCM069qhMX@wxosT0*B7G?dtNEG%zGy1jCx;1h1&Mnt*#HCm%0?$&K2^cw679<5%;*sUc5`u>n04V-3XVj8WrsEV^~&14frzv8$|I@tO1p^IJf88{=j#z}k~G!6wFr4PlNTp%HBskiaJvYV0I`*%EP5yy|DEsjv}qv6A}_sKtRI9NS7reCg`2VTvm&bB%O7x83x$!0-3{tw98I#XsK0@c0K;!Hv|nr+yEL*uxlBB1xz!*^Td|oQ8#XVeiAU*<yDsXj|PU);Bg&$bmvN8Y=q(m><!Az!hp{qngacT1%)AC{6!dxMs;x94B7qyQS{7CGkWWr;XL)Vt%5%=k(Ne0!Ap+TIR!TPV-0@C#|GqzMruCE7i$_gafQm^x66gD46#mf`$unMvTE|9s`?fEjoQ-3Nji;0_204RpsP0HWo8iD0Dx<mPASSWi&c50J{e~NPWRr^vx-6<sFR(!Bs=bFRqtao$g8=6zCYKeDIjH*n~jnrmD&+G%6>+3ldK~jaLDS>c*L3mk6`GbxJ1poSwsZ<==^ooFoeiN(mLyg7ZUZ;weU5$nS20ct*V6*)8<oP2_G6_(TGNH$A3|9`1=bDj?iKj<gEVSC{%?AH?km#1iU&!0B*aH%Wo=z>nxVDiAXz-i%LDq75iLwrjr{jqEK{eCa>JQ6RG#rbeVDRFvP8p^d7m&<I>;6tzx%sVcMjyPLp^2@q(tSm#FCQM?a499#97JC2$>ilmLu;rN+@D1)82(3Oa~qP3(x;T!K56s^fbAG%xu2(3j(mAQ5?h1nzA>!^6j(3(K^8k>yscm@%YRc}Pc&EhDw^5V+Js<}Dir!zvB9|P!)&9wgt>%uZH;bdjG8|jd(uYe%UTfx8A+O^7HCIoa<fI`y>sIn@RBytJ4u(HS9Abkucx*<(`NT29x5?--m$wKs*27Lem@DK1De*odcOIMrS`vHi$g2G&;vSco(0A+e$dNtkae9oIq^R&zW$_HqJpsEP#SvlN&sLstF+}sOI3tzz$($9Yd)4{3|M7x|P;1*&fczb;1N6~3}o`|_E`oIdtCFewb%;^9STj*CS3|c4ZM}bZVe2^GLtWCSUecS#D0@Zb_%F0pbZ+^n)DYtIfHTpmWG*N>LYoR;LhaHp7htCAI_cwr>UI^rSDi%!c_tqlJOR^IX7<A7)VuRCT21pjzD5{nkmW+)f<xLiDk4u*4_u9v(AHB`V8^?w%C=^aT98J~DV%k2m2H}VzBJN8Ol~0l8MS)#`^d_5qCXd>6%&<gD#}27hTNrE8FdZEOc{BoKih{z)<C(~E5g72tMe~H<tSymGq={|DhfP~%<udjEEBQ+^2$IJcO~Jf$+1G3H(z&o&`q{1DBvRS24p$ZyR-IcXs#*S<j1X7&ZUAn;eSry}nYBK>7a`4{x?a@+)Gw!I1POtdB%phZwim4!xmjSi^IX3MnaFt_1(!r_bBV%@m9kJxF#v6Y+Q%8$RORj4as7zqEGEg-qj7!&eA8(gKv%Gp$t>h3gtcyMr+=HH%jnKS^obQQ&Wth+9yta#U^i8#eiRJ+t`W`}UY8?6z=ekKs!3Ct#(3ec5m3@5po`X~=80ptV%ypyANyD_ZAPy+N-|!j_~;`#^AYQ;xYfQFA;5(@4Vjd9M2B6`!exXmRwYYUFd|m;iAdI27*!d%s&0tuC$)wA_YcMR!b>`VK-@oohm>e9<^Whf+}7IAL~XXJ3y4A;=YLM0ll=p!R54z{CotSQ8-IDGCD}EUYG+_Nrtx5}2ezDgox%112f#R62B<)cqJxmYnS%KYQD-lQbaRRf@<1vqqy80i4Hrj^qh330RZqKT1MiKh=w85Qgov=h;_^_lc`L5e%&5k!Q>Zp%(^Vrxqh5kHNhhV9R(t7(>5_MoB@Y0c^#%D&J#YBfVu+<WSE;KC+N_@#SrW;lXTf~@fPesMp!Y35U>Q=<k);4!2>1s<qplC?6Y<G;&J`epC(A>=&L88^ksP#92qarc`nAmD$IK;~X<)?;d{1zaSGc9c7<Dz%>T3TH3v*I|k68pg<l|BSidTDQ#4ewV4hJ&Uo$Pkmw%#A&wPib2VyfIJCEVf*i!d;CG-BxgTRv2I$vz1*d!#;wQ3<a4Zt#<HjvQDL>F+C7zLKPkaV*vj>)ix-C}dDRvhFR=FyO?&SikpRPk(BlEq(g#t(}pVjW|Xn!gZX^07`ub(H^m;Fv#GDN-zb}l;*{au*R_Dgi<MV8dF`)K)<SwLy16`$ifd;8CR<f-szCe;+97lHsq?IB_By0>{@ekC64T`yJTd~C`PrByzj>Jcp9tstqBhG!f-|njdtW^Dxd<XTl@Q;;ms^QQD$*Vo!|ih{VQPkD)&H}G^(9(65G@;r29qbkrpHM4ddI5dX+3za#bkEH*WO3P&dqb+a#SfLZ*|NE7S?_mkU=IRd_;ixvcU$f@gwSbyE2a?ffh&G^bRJIK0tQc)OctJ6T1zfdeBmaOeiBDuxVRf)WNKcPbSHuaCB}eAyU!=PhK84^9k>J{(RtO8L#^6Az<u!=I6>=ShJkawcZQy`nT$Lt=P`vyZD|?GVV3rXi7)1X)bxXoqw)k}3nU2Y|Hbr3WlwB+PfTSz3?iWS74mz(75jQ@K%s_0y>6Zk48;9$nQgmT9V1ql_-1#TxF~TffSkV=|N?i4oaWIw!w)NTaukZb*j4hl1U&B+m{A%IGatk3cR>aUFK@-ckyZVNM+XUuPnQoL;phoUZacAx+J}mk4P2&?mi-)-ky%BTD}GMOs~tQiui#(A)_S;n+_eJJV)3-VtR`JYhVVda7oejs-nuaK3RRCt^WvKnFf#m+|1M$X7EjDJbwECW1u7Leg{A3a9TW?g;MJF<trK9d0Fp<KX{pzX{na`-wcRvLu)a2*e1!!a}_eZ{*fU@t49AZoNK_u)qYk=?do7KLbffciW8LE=x2b(zfpwB$m9x$h<{9FMbV28b};X=Dt~E?V4RI@%<vFv`eIj`@<3W{iSKL>^=<gD-C1k$ci&Oz!h^O4BjUPPYHxRpKB9m<%6`HvZCDXc};>EpfYhZY=P{pQVmBMh*woBO?aHAetk@A0~$zM2|S)(n7k$%<v&(`%!kcSG7EWLE+V@~2i{tvUO<MZf9}>K&Ec9#1}sS>#GNd1fwtXn)mX_Sn2%tH%u{<onw(xT4s@>H)Q8B+Tm7@p4zpD!SgC%w*;@UjV4kKqH1it*JQh_SzI9@KV9}mo(ox1#Dm*_wsvFj;#dVs7?d8SB&oE_vuXhZl947(JG?Y=?@%Vz{-#2g~U_XDe$iR{ZfE4~zP)ju25)?7JzS2`RZjRIQ<`OLzV>Gt=&a%BA2xH1h`junUU`A*n_8R%m@`U@ER70qNC>DFCiEMUoPYB{!*Sxhv*%QZl>jaC1O?-7{9gB~WnM$>`c!$ok8{=B3NP&D__^N~5mj@P20&mXu1BaMp<z&7xVQ~zkjLkzFq+<|w=QU5_^pvnI5n*6$RYoXRsrN^Yg;pe4HlmIlqwy(7k1NALm=|`Slu%!VQHPhzK`OKZf}G2!iV{-h3%C$;TIv=*?kAw`4dyV-)tk0dsHfCv>iCdRrQLUHhkpDgkw~R^xr^=J)+u!pZ3X4U7^DyZiMC@6Q^hS(dFW_A82Z?-4*TYL$o`Y$neGP9W2Kfw-okorVwg4_!`3N*Y~PU7szGOQdtRYzoKcax+ILnt+7z`N?ho+gMLXYi)Mb5GK;9ft;3?v+>oNfd>3<V2^2B<Qx45-t8ZljVmH_Js4eYS9kJ?Fj9bE0p$r~%m+%9g|o)?1cexfj`Mu@5&&UiI^ng&{zwv>_bO^n8sPJvKf4kkDcs`VtK;V^WB^+A%rLC~@2#8)JmQd=`YHtS#^zUJ3TH;N|%)AA(8Beh)yu!OjJGM!^~_x(U>s8T*fL737{hE9eChfBR(+_N|zM_k8pko11a1}0*<M}YC(%2DwkJViJi@Ud^2^FtH@a7(@bnwSFG*ejpEiGixS$~hF+>5mMt7)UajfzPA4@QCgSKF;44&RqM7N4aG+G&<_u2-mrksv0c{J?PA9A|kvh;!<~@eX`Q!4Ks$mbvUgr^;f#!=*@c+y_&q%i!&))efZ>BpW&O91Ytb}>C#k=&fmi+ROY0{+YB`TT!pBLa%itC>#xm1m{6|+rgyJ@LFd>E*1(St;hLF8uwi3g-oL9X0tBWv!qDT$&HeOH{pbb<m#s-$*F1SBcz^SKvk!}P1$or#+V0P5of&Ipu(Y>v%=0?gN|<Ja;>TFW_%I7AU8Y<=vaV2?x@Gxk7c^N{dv<0V8OZR7^UHVP5=%dpU*iZ4B#}v-pzd|cuVbsh5AYfrNxFwBKTbotf989ws83UE>$F=Awu~+fUBjR>v!!nnvWYplN4(H}Fc04o{9kcV`M=UFCl=2(%+_ZCk4^_8;2Xd1iZIjEajnoGIoRFp{aA70npQk5LE^P?wh3+~Tgve|9vDh7qb#PGduvhi$BP`u*!S7GRYx8*tm&k(dLggWU*Ye)=mc&OLkjqYO;M<2y1A%;j`ZF-28KAK5P=G!k6rJRtid%O49gO|93YVt1fXu)0|)!;2cTym5U0;G?P|SfrbUlWBA#8m?355qNL-omX`6qzZL&<zZCgZIm4L}ss9tTinUOCv3sBRs!wZ)etN`C~H%y2#@kcJ}LBjyuHzY?CQ8c=u3{8uX59ytVGgLcBi-Rj9w9lbOk9HCg-DnJaYW8=kTq-<<<cJSJ5Z)cSfKV=>P?L*#?%7(wWL~nmfqg5N)R`muNe;l|+qf<joWvwB9wcb_%c9d^n9}uZ?icuZt%eXIPTCmDq(2~GKDPr4VtK46ZKGRRg{C*9pED&3Ue1`$sqF3P9|R8r`KealPsyujZ7K&%9A9IUZs##&h|h-)fCh@fK%99XK0Y1qvYSWv_%`?{Z1{dVtv}m3C}?-~u-p}y-RNH2F!CuL^nBqCPYa~v%Qj2RAGy`RlI%jZ2u0vAE)#QT`jkqM4Qp$)uhnR^`x3N<W?Q4;RXV|_j|b<CPQw!|!x||^qGZzYNsYkP&;b-nCIyI+bmx`HL#REi6oOP<#WAKY&7|G*G_<B>0-{B&3BI&SBS%ftVBK3KZt38k{34tf!8#HVq(;1=&`df&da)u^nRtwkP@Zb-AZ(qrIkcaYmbxo8qI|oeX4TaFh{e$DJpoO={SL4NWj-ef@Wg&nOc+*7+d(5`k{E?6rP4IrZlHw%${)21{JXyqVxxe|WV|lyjcotOsN=t-w7htno`oLl>IDDIms<dJSX%)JVeg?NWcGA!umg+w5Uv4Sk6IV?DM%a3yA5wN<(n2#)xMlDar&-VTua$&CAXiZqRLp_nU*mofskhhS6V;15rZa+guRd`m=+KqCLge6nADO5+G~kh|1{*&RE%$ZT8+RYk0hV}Y^N06)9X_B920)N(Ud`n1lZ!dGvy5{5PMNEOxu>%ji*Csq~=~)V_Xu`uK%|EW-i)-VMx=E-w5WV&224r1S{4}qn(>{Z!%1{EK3^_m8|U=u94iK!rcu2^DYKaA8P>635y?2Z7!BL_2coMe@vwg#ph!ADa4#E{8zYJL>XXi4+`|7V-Tc@F)2ODj&mc*yYpZ^?bzWOwsm&+(e+$|P8{9*39ocS+Qt_u78Xo55sHBFRh)P%8og|}x(>}tv$^(^1{2i$6M>(p1ZajSF?eU!N3!_MAY}nHNM(HOhU8D%4K5W_dL+jg*&C$s|46n0*D$19M9daB)C@Lh3nB&t^F~l;s9prg<aVJ$wo?P4L~>1F>jreIVgLh{0hc!PB)ITs!&EQ_EE=AfMw(1f*ixr7ihPWK&-f&Z4Et@VTqFl~=eyPdMSHIZI+;ysEMH`XU;HM!;(a>h^tQqmSDwFS*F|Ia;LajhLfCAV$THfaM#lUHKGPNamSeyt*#o!8l#FQ6cLt)v!=*uwP_Y33$CnGa7|=Sw51;=_BsbRkLJ10-2MRgKP^Es2d-&S<xkA)yeorAvQ_-z&OcIpb-u*$_sLvqf^fVeNm#zNDk+ElcxX-42xTB)Y7kF9U<u^7bqf*DF$5cZ(BM*UqWVqn4!=QaM=yTiOJ3ciJZkiohw#e~KbmTc1e|S<fi|9e_<4afiqJY)QNGYuthB{|X$UV(*O31ckgJ76ZSXV|-WeY$$y;R<WMW3s*RlD5M@CF39o|F`2?7zMA*1upbmqVXhqsK7+j7Io@B+sET1waKRPNfKzRfh+-_UU)3I2Mzne=S$2^mD?TAN;YbDkp%PO#0j73kqL5poL=<+Jy;QZ}QabghDhw-j0Te@{REsw}P6BKqi-*nT;rQ2@S<BXEv9TBebl{k${R2yvQ|FQHvupC?M9hJN7V;T~S!?zKD;SRGw!(SfDJVJqko0$pm4b<3J$dzjMF50)(bWI*I(dh2q}JSDA)>R;)o5c`DEtI*@CWPI{ugfOG>CqIifpQm<6Fg8qj#Y}HK*sEewX8r^hpF;H=A9bz}(>U(?PeA=a~XGGX&)f{Mwwdf_+5BeMIKtf^+))9EEJkmzYKMvMbT%R;o{*68Ljz^oC58p6Uy`=n1_^Map<@k=lSF$)??;K*W`H7XFH{wTn_>ck&Sa({O^zHr>9%KSbK`z(ToM9qT1k@uP6QXRbkJF0_>ac90wxCAte5;7>I%7or3;fm1*7PK8Gv|q*DJ=}~ZnHrAe8v%y?7t(bN7S<CV}^))@<lhYKwl_`SATuZ+VUlr^cYU>)?y2hUgDgU?K2MvBZ*o?#y=?Si{_jmZdFqhJF@soib^16<fx!=#c|=+9uJr?77F=T_zlaZ<_OZ1^b*Bi)<Gd5a-~e_=9Ir`<sF7qIjfU><7^W5GI)x#g#HIA;@VmIyBN?aFfEWn)iaIIATl)edV|L*6Rd1hkR_y20`ZR@hYclGreHsOGia_J%egDpY60DM4FfYr(-TROA()0i4YgI>wp;^II93Qcj3Y}pBPdOr&g4OzCA^H3JMLjti4uB5zfQK5xhqRhTKdN<i&5y#V?BerWg44ztOsovB<zxrRZb8Lpz;K8+5U7y0ricylfc6oqf0x>XErZ`Trq1;kT2k;VUFj9xa-Xq<=hbkbvMxlIzPBL@hFRN6lGq<(qKD7e7=Tl<wrQvLx@3%T%>_5pR85fX7ZE>ebQO)PmNLJ)MW1MR2a9G=3t$=L8)Nw>Vv<&(Mzfr*tqDxH@zHZ6?)+$Z`PdFtRb{t4b_MtmmRebnClk;Xp12*e2EC4kBUq?I3<*x$QY^z*%7sPUeiB<E7)%NsgxxtHFulVid5dC52BIa>jU$M)$QQ0A&e#+t#l#HV@dS0tqD;;##9n(nW=)B8p!E_kLK7&<dbte`KX~yZjG|i5fzRHm6ELlQM}Ibk3}uBZq$_79!853RK8NkC;<v}Q)a`B1S4V8?H<G!FhxXuf&WEXQm<(i|4XPb3eGXbjImn=V^<`wG4bp;+ht}A_q<HW-({HInB)iwhKRDS>xEU7BoPyt-;pyT@$!$X>b0A&cJ_K40Vq7GuFv;nHg9^SHFw8J?0}c}YXg5%W&@EHBbF5k$s|<rzRX@%fd^C5f`U#}*~QeJ-(t`M&4cw)f#${s<emgNi1f!jjyHfi1!;Hjr_Ie^w?*JGX;9;yD6N0*%x5n@3u~o7iB;eD$-@S_k!nqOSkC_qqbje@p^fuJvc-DOLMTu-JP{Af3!1|&th&-E((-NAIjoc~78UJXGcjDF+R$d<=i8r+rQ~%o%mC~VN;bABVPXQ%rWI)+oB(ex0f1Xua~D$ORGaJ<Ip^rfbo<|*KWT_;Bvas6%B49%!|t*Xrk;9z0FgA0j5bPhUFg?NQ8mL;SD2o{IX4qaI%(CIAvarM9ZYq?sz?T{+7XJ@m2~SSX<ASjQ%~&5X$09N%xX?evI1@Bg&W80yNoK#9PG;{9Z*6;F#v1D6@{KTD(8ApBi>|V{mvrGFTGeR^kj07IK;a~8X&ugLS1~j9`pvU&mb~GzQu-Nai!kUFhHp^T%kU6HZ)l!KVqsO2i;@lwEjK#0tG*u8O54w#Kii}66)7<&w#9>tOEvuo{20|IvafGsXrd}*f&aQ<A-brW6R6Gz|Zm0D5_%N8jx{$y|mk*mvGRRFxsEs-&|+|<RuY2sPg??I{5QD|7$t<<&Pqvm0j7j`9C8IBqqx3c~!k(KuH7QV5BvhBeMGF2jKVLCT=!jn-2t}RC6slReAw0T79VC@upyM{=-2RI4_-lM|<cX`=^H24qaoFZam&!IHOr2XPGb0Y_J8GQ}*iE?+#_)qyZDZcoU0QItw?A-#|(KPd8kcaB$Ae!UANZ$5-H1p@CjslTvwpXCS&73w5cEKjb2YbqEu4)Saf7m)(L6^&IrI{I1`A!xCZz+DtDzOu`XQVutMVG#nDT!N&>}K_UckOADA$c|#CTQ;QmfUC*7hrFdL5!%SP^2evQl6i0+A$pvYxru)eOz*oulB!Vn-fVCQ`sy6ENqqU)i#265bmwk?MMUP%rR%l46_@Cqbvs+|ybc8-Oc1({K71b(tOvMRkCmTM&T3qKYHxLNBWmm%)%d0k56ss(8z`&|eey{EHDj;R0G<I~mQe!klp;|T2`4dP>z0XZFU|vFYypYvD*)p*`=x@<YUOgl2;mGKj<~S&0vkR~r(Unb^!$hujkGcO{0`_|L>Fr<xsz(hk2X@WT4Y24Pl;k7`Lml|dz#<Wp`VYq~$DqU$G*O8j%KX#~8Z@)VAex@urAmm9yMEXM4M5D>Liy?msqiT9HRKeHznUchS4_U8*Xv|~XAXyt#~#s^z-rU|9wz$7*wq@9&5Z?>`lcMf%Xm+yRKCUN#xYJZ3D`>Z_)zDaykxcovH%<z4rTj5#q3(}!2ot<(x(u0Z&2k=BI{h@x#2!g^FLB#%ydAS)cqq1?*BEq$yhaxYkux#fwQ!l>UxY9GujD;bjvT^pK&B(>tu&eCl6^d(tdks<pqs!_KY7Y$1r3F{@ULP5GSYItLsumLA>t<G_l9nOYTu8;TnO>`a9{rxE`k3TM+kFK0x;aPzd~HM-XB`iWB-Me{Z1Cg8d2wr{^Jt8$+jLq>F{eGjAhVIkUh#wL%jY%CWhNyeAl4tk)vJY>k$siQx6wj$5O8WDF47yz|0UoYj3*c9U&CPKL@26Vt$b<11hhK=M5UM+C^Rt#TD5zBxi3B(emcT-D9Rg<ysN621x{2ZZ6|FU>&Z)lb>_`rgcRfEHCqy<sOZ$^>iFfxHAC@~*<$H><IINwtVI=0ZHl=zxLKa28mKh^tHSVj@JXLB|ZS8SJ4C9Rh`<aVC*Vhb!Rqr$HTldOcq+jGE&~u1^jERikB+O8oYX{#R;U6=Fufh8L7p5g7gYZ}NVNKT^>8A`yvz{wr&+0LTCecZI<??Z}LP*Z+%JoWkBPi+O)utBZD<!3BN!Tug}a>OMYcmYZ@mAc~O|5E_N4E-EVwg(sS+o$g<QOfO(b;A4-L=s%9w;`21l_@~YdZWEra*pkkA^&ltM8^X>s%$+s3`7QGH8V8O{5Od#XWC{Y#tTa~jbqS>xaE$CJ>H!RhdtV;yQX)yr+_wte386A_EYz~dnnn)6tKPHYhX#WFtR<JKALl#MmdkMkxoGb6Y~0qCUJJ;tBfhK4R+{9(f_>CQV-3s2yzmY@#vViliH_27KCPG7K~<Np)5;0Jhd!b^nCHcO9R&j(Yy01!&(rb^=MYM#$P4T{C2NB@#Uy1D0`v}jz`7BH{%$q}^}NoxY~JYJe=Qp+ptptlf=kdaCk3h>ru+Bx3#e!Zvta~{?F7R!1W3vbtdOzl<j=x2kep8sV{!!T8QTO^ubnI$$q#je+K9baMnjHBR#Pzi*r$h?L$4~IXJ2IA{IO7zfoVZ-b8s0SM~gMz0U3p17a-_eYKF-%DBFh5Wgbkbo-M!(9R;jrVeux=lm9~n0j!gd>DB646op%~XC(BJK(0pyV*wX4t^$;o1j@X<N;UvbL~Z>4x=SCz1#K;csKc^hY9Sv&ryIy%gAFz;?!f={7y0g;Qc4;5y=h5}1<n8e(0?caUIe8CZUp@D`R{X_-Vy|qz0I%?Oz9U@KXtZ!uiw79*47}?=72<0{o$lRUeDL-Thz)wnEbyL*8t(eXR8ogxX<5G$nHuXb2DvL&0N=(_`$U8zWIOq^`?w_)|&9C|K?M-jqO@~X2+9lnpAcx(<Rh&KFCfpmLGGPy1ALsMQY+k4nUJhkzi}ugKkxI6sG?dbh^&{X=-(^LHH~39LkzlBPe#-%%1uw{XXfnYQop~-19qztoy8E$grPNJESOg1rEsr>N3HWP$2aDUQT5cR2%J=2NVhAwbO0q-!O4w^6g@0BEu7=-_^(K+O^efzS`+LpGFKJdab+_!h$fFaHXP}44qTg->~01h7ytfCuEgi-*$EmbNS~o`ng=^Byh4637%~4>o=FK=|4|n!2=o#8Z;I}ps}C;jRh4E!@Gf<Hv6{b|Lf${m7)n=wihMk$e&k+hX<T0GPo@F+FV)IT-PeEly9g!2!8^-q1&I8UAy+ymHp2k6Y;9J9{Z)za;n^7)h3xp9Lv|t{@>fxr>_qw9e1jCVhI)6`VH>B6>>{NP$kl<%GAE!EcvajFXz6C8u)%i#HzFxe$<*fY5V=LSm7V3A%<bV;7`x+@V<{+b+yeG+%I(N_VIgbtqwkj;(&kx3OF1ID4+lV4=hX|IDq1C7~lW|l?NP<G~jSZDB2>L+q4^jL&a_WQ}0SAPyhmsidzb7fWCCqyT-kYB6%*EH~)LR=KRy$MHmcxE7|9E-+sG^W3+pnLgmiAeGmS`dE)3P^KQ*Zy}pXyS&Klc5h!=+V*Qowo8~X;+W<aOp3ha&eRg)g<p^wn?h^-Hb+Gq)EOD4f{8zIjx;Wl9>;!W&si1>%&`C0-uTp5SWJc7hGNSYksBAqbYNZ+fsCXAad&744vZ<!7v6o?Uz-+Ag{0<VPJjyrpm*lE){y%-kOL_b{d*V1dIh{Uac6IMLNo#5lQktT_4LBfZkT?)nNSF%Wt@cZu7qejM=M597tGBNozugBV%KW)ykb9hq|4h&2ck8<|XU#iV_$^s~{}OH6n8KGcP)2=I9JcXtb6#gCq0z|q`<~uE_iQ|BLY(j>T6xDn2Z=;R6t6W)D3!`DYo)ZLDf|qdp#-M>d!L}7bqw1lD1`653d?<Oc)b4UPM)&-81G{_Q@S+Vj@|C6Lg?4Ntz+sWm5E{&C50T#%3P?5Y)V%cZt`+Yam3f6;FSCVy12+pf-X_0sUH+UD}K&B{Z_XOxh?Nv_ayGn96?uv%rAv9`DeIFpFfN$)_acU+pozg<J($oUWy@1Qr=YUBW3Hz%UBr{5h$abB0b($Y*4_J{9o*AFdu7=GVb~l$Fy~F`pDN<w>@`9J&0JRzyFgrVF%rtlNE5)H$jJgp&nI@dt2{AR%U(>E?wT8lKa(hRS1XG^*M##`nA=ytZn!4zhYL`^yZj7AF}19z?FP6C*0Hx8HJ)IF&I)ONkAe%mw=TjCr?xXix4eC8xIQsIf<6I%G8xz+G?|FtQQN!KR}X=WkO01vfuazAEY+)X=@P!i&hEOqY+~xq~jE3zo#5NboVqzy6+x0gC3Xoco|+YfenwMtP@@c&0KEVlm!S43mA%go+m+<3-1&0fWm}CqVQmYj1S^#nlzeK5m`WL6G;}5rFkYw5_2Mv5N<F9q=Z;T@+JlXf;Z!NE@EpJOE>ExH>r}AlpAD4Mn#B-ONC}#AW#JHc^E2Kcsyu^5#UJ_VjKW!hDhBHmIwlcN+}~FBSS9{ptP`12n&i39;pLS>;)np(MB2?4`OnQWS3UDa9kwRrA$QE2o?tnc7cG1sdYj?8yJv@Os!2Qq*TV|i98VqZ;X%#<W*u_eBa%zdl(*`6&I)=O6@5m#z?$qufKr=qlB*bMvMg|2phI36W*ACunJ)cf(`y^WW@->)3L<3nJ$-1j+7}rP>c%lG?Fwnia`mGG3ApN3d!&gQ(hd=;>nd*VK5M7=~yZ#)qzq<5Jhu&a4<YX7M2L4qY;QhTLo=`<fKBE$mwKybn?MiTqGvmH&%!h7zTt3)WF681~5`XU$1mqU*5J0`4qM{ne4CbSN7SLo5HW1rjIhqn_z2iTT;>I&%UWIgv-uOo%4H4vfR!6I_2h%T`y}4t4bW0-*dmU$~3d9xP1$oCg>dATghQEdHNu`U&rrXYGxa?S@#U8@&h8y?!#y8Tba|<r&;2PTne}6$y)0s|4JQ@-ZM4Kw^F|3mXfmuHHA}C382XTfIT3igajEQ8~-Ga^4@tjB`#8guJ1mC!_hC1xTLb$ErAt(?UR4@{ZiNR$6cXbh4NkrW##z!U(&43Cl+|_n?!2nz|F<i-G}*7Kh<TXlL<SDLT9#*1nDl_$aByAlE~e)C?HR_Mkv17dN67NGy%e&#OX6sM{)ev^`EzW?rraT>gu*tx1F!kSKX$2fOG%<?Dxvs-RkVF{x4tR&Q6%tydz2Zf%`flzTFE^SM5{<zu5pJBE^Zo5iVPW2XQb=l9!u~w*DrLGNJTqGs{33jVco%aU$J5G?~N>uOXSOzlX#h^G&DD+CS#)&E5TNtHzK$jy%5XF>MqJ@`Ft@b&u{gO~eU?M<(J{=E*vKU1hhvy1J6$(A~LPKe&=+?|==JRZm!1^W#B8@g8i1)3%>X)Pb9=^y{ywuH_gv;A*n4i&D0cx3?2)1fn)F7N-+&Iu_O&SsjWL7faGa9MzeiCPWhybZHyu-ztyd_#LmL{!F>lr`rv!`xfrEc7@-2FW{@(s=3<Mx#BQ@jCz@sG)R2X@FcKFD$>1%txJNk&+YYN`zY!bax%s1O5D2p0tC7G-mVV!=_YK}yG_&Cf!96z*KX5Ww_jHHR&pFGsEy{nk(tb3ZXt~(DHN@$$IvM^d#8)y5@&x3*<p8Y%T@5@t4@(7H7iaqj+&+wnd!(R2MX*617V9MlIPGBnUwLWg3HhKCX}>(JK%8ckYK?ZZ*Tr4UDmMgIWSwu32L$P@bogI=bnSP0SW)LZr<d6$JFI!Le-THrdAH#igrKMwvtM#M7OitzLExRUT1ITU=%wTDOp_!RCVsuVV7ZBn7y0i-Hf5r=OSWdOF^HjSFSVv=ZBB2LfCDi`mDMf5WEnZl$F`CR6u3wyPthq-c`7AZID`-xBYduXRt4&1jz2p-<flby_dkWwi7L20!afaq`=VSJ6bRVU##%NH~<Bd1SAg6wx8($2`KO?8^m?W`qa6T^Rt(N3FqI1&pmwF--UMrL-k={Awsl=hMuScJ1nF)34c58rc}JrAZhCi`>EsB{@OQvR04A7VxeGQF3Yz2>BGhta`SzU>AP#}NeayC0d%3Vu&)ZA`-S|k=|Us`0=rz)D?ESOa{k+Nea)=7o!p=<ewgog{LNh*2(+c&zHNX48Y+$h6rgYbmEEg4xbC@w-{XDy%iE#zR;M&fn)5P!mhIM|NcX*WEUB~CDh~ZLo%Tv^_h$wv=+LE<V8%WFyYsJ0oZI=!l-Xu)teL4j_g;@!xm1J*4Z{2gsd4KABgW)_vnSk7&=Y3ATy}?U&fotoulK5az1h53GxvwypbHL1cD}rTRC3r@<Xhw-;l6_?7YUuQ<?@_*iIABbOMs$p5AFv;=b+yfRw#}V**9kX)g_ac{Yvep#;g(2&Du@0q298%X*WtY7fakt>ZYkK#94Pc(q=E0bnky*bK^{{%XtSf_mTHhX&N#w=$=E(<l1y4P7XrNSC1?Yx4mCnMBD0ZdQQ_-yTJiMZeM<el5OB`evzDEMwyIieiP{6pa~ax!pEzj@{1~<ev)b~7fbY-D%cb@Zk2jB`BjS=b?HArpE$_OIMdpkK6H4mskdI0X|E&9HdUrjvsEdUADM}hC_i1-L_x9;Qrv_mDoL-YNd2N{_uS)lU+!M_IN7yjZRQ|T->erMfGS=J|NKqfd3OVB*pEV`q7KggCX&`5p)@?_@LhW!K1<qVzvd_`tU9pJfC3Y54)xa_wzB6!cln@GZC-7c`^=BmV}I|RlRua4*i(ySpr@woJ<9MxRAj~RySnd({;J$Jw;pH7M2L1d7)@Hu=9R%j&l3m`ATMi|+(Bpm&6MF*eoS|F^P`Ie+a_d9j7T{#QbNB(VYADI#&u*-$S4uBf}sInBL;>g<G~?gJdgABMu80u&B37^;KF~fc|yZll)7843bqpkDfzS2eyNO%{`4CNg4skA+r&t^6zxiQ(z87G+Ivn@Hg?!&)m!1vx2hNcvDS8(X;U{raEMYrlpu4F#`h=rv8Hd3QBv<;KPfRY1@TgbZt;<77D^?SMKCmyDk7&Cij>7qk5%G<5-uSjQNdXEx!;_f4+8^ZVWPbdPTV$Vi<Eu4zD}~d`4WFpC|hx+%YU+vmGo38#0XN7lnESCMMVV^*_Fv);sz0MRnt||`)cwd+9maYxQNi_u_Z)>1?Q$hv_}e-4J`S+-nKm!MQAdrp43MevhnoQH#q?f5~T%2PT%V{ZXQ{GWs!}@2niMGc0tiI^$+6eR!YgUDN71k{T|WEj>K1>ONHl25Xz{ZF6%=<1s(r1^X>>-Rhg`%%VVsb@xRVx2TA@QX*phyf@E-6=`q))(2|G|1`+$Qf~CTK6cG`hXSy0m48;dQEMDMhRqr6|>_N>6qDkppY2t(Ag+wGr$5HVl=#e6<iHAij)a=SEQDbYwG2xg{hY6Z&P>kLZEEcsIu|Q3u+9pzA!XbezI;ju~hyvlVPm%FhCK*KAKyqCYBt&uZMN*`>Dphgg(M4-dAsDGyB;`k%U0AwY6coh_)w#Tt>(Yt1U|cdK1*vC+kx@j%N{rZvNDR-2NTVQuMQkjYn@x;(Hk-|6Wk-S|@hnOdE}V`;g~}+XF3mVHJTzPPv`k~Qj^d;Ut%T9A7&{TvgN-L;N)HwWik^akqD7?vWztw0pUq~oc{VavcOwu7!~>o^yLiMgu?@+HY^qo!EDwdJBr-CXrFViUHI^93-$5i+YW8?luOIn1C0mC(BFxgBF0hndM~ziN8*fN@21Q~8mKTR={%2i}HOFa((`klCWLoPOXR}4L)>`w(9;Bn8kpYP`4MAm4FOF*KR<xm!5S%Jqmgcg#tarIgY#zrdd<LQDSR^sU;xY&6WFivG;dm%2I2;ezx-}#rk}{QGQ{}o)eA2QYfG*WhCIot(r&&7&A*Ih8bhf_ivmqXy1)lgs4Jx?B;84S)Coh4pK^^otc7V&$p>egUSV2xeaoRF7NZ;P*a3nB|kzNHgkQN?C1_lB~IC~AbK!qNPNSJ^tn`;e179ue`#7+-jmBo}PWm71Tt0^|1crl`?UbK8WJto)-dM%G>w87))P>7KC=&bnQ;czxc3P<(Qe^f-7DiXtwPPWyk<2aGTTqQ_|DnJxAh$hlPbl}O1%vh<S_F8p<CTQFnZ-mc`*vW{llN^{qeAe!_5za+kWb1Sy4x~8wNDd7Mi(qi5hDJtUVhlhd!x8`l!vjV^P6(ChnsdrfV^eoXl%C^-<H;!Yg!&US6ErRDgMpxt0Xb6A#-P<AY(>PSB61>PWyFX^f;3D62nOzSI-O)r#22-kXfH}RkzS&9dA75*(@Cq6a@MZm#2_Q$)Zk0*W$DvLMa1A~o1mB}ILr)13eL#L;0ei{<fz(e6CjXEnU>~J5k1KG50y(nFbx<e#Kce!Fc}GAQv^kcqlfHKvqO(d@zIDAQR9Npn6R*DY2nad1)wl6Ac#$kB`psmayBSzWLiX!>7)Hd5D&|gX=0|k7UZ#rBXJb8B8J6^Q3DAFSXi>GW$6Tfk&cvH``(?vfSNDjp+QDCOM@sv14k!u#4OahXiJ8N7%dYTreQ6{*j(#Eg{#Trb*Z^QvO`sBm=27E7#SWgX+cBc5y5P7lazcgo0Tb9E*HzH@(7|gIh@DcQ~VTqSEi(qAe<m(x_KTLVujq~V^QP*1cD+8Nh>Nxa|sNkNHYim9jhCbPUkf?;i6Gxp2kTJ)V38Sf@K3?7RU>v(cp5qbdWHdCo^uRf?egr7(1QR$8u6RnA9}VAhAN{O=tuIX$6})L5mm!2xzaATwoGG)7mq^BGhFiVbH~uV{7>s-Q6+Bf?#+^3ji2GLdF9I3kk)C0U||$F_Gy4c<-VwE;bv>Mk7~KvbU(T)+tU@1OO-kvoHW091;%X;dnG0PxLtPKD6OT6b#S=#6T$?R8bit8EO<kV1xh$AP@im081-nsr>jGwI9>dn$oFNhvAZ-X{BVdWxQ!A7I$Mi%@V0PqB)l~xJQp#kFWiLHEETdxl4z(Hc1i32||TFuT!cJYy1Qh>5OB`q}UIbi0W<_9MF8!XtE6;Bvrt4xS!q<^~>E;_{4gZjir}UAyO@M7tk0dy#YKI1cUvlzFuMb+sPWiS-AnumWo1sIUQbLC!n=2G$@YgwNa_LC^2A?nNSfH(fld?K@jH=UM|vzyVQtyz&}O*dzQ%BLPem)mqIo9M>ySf0+gRo;*1CZASX=;32RmQGlWbZq_+bkLu~RkQO><E%T5?KdhtOZJ*d8}Fu&g0WUv7mwec!Cl?o0Mn*dpE%i5lvz_A=pWlJ5c(7l<#sQ-r;1KvX>On$^hx47`36BztZIhY*<?f-A$Lk!K}vI(9;N>q2I{jfsoyFI0T$2;F7Ax!5P>36scOY3wi1>dv#J~G^>=@tJc0_XH=A}e08P}AhmnPE%yCGx!*z`x3#BXqse^b?W4{*Vl^v$o7r&Mjsm0A)WOj<7Vn(>WIjITEwP@a!GM>|(|qW`U-y%AaqgWpX=sDiURj&bvWcyy9YdeK0?Q68TMNSpBcenmK_aP0ZICzQvMfx%pX#P3-gs+2STJ?f_>xveJE`L9fE4>!FxZnPFHb{_YsN2x1&da3nosKJ^q8Rjd;i1u!}sqJd8Ty~e8Ka;rCrgo_0&0giC(hBlX56*RQJ-YL_)H#}2}#>p5*Dz7Uvk2ByhdB8!LQU$f1C4zIEvP}!%wSaF;cV2y(DYxcH7<lFNianCd0bkRCVr{-u9Oev;&&l40T$itx=i=qvs|>Ft+twu=rMO=R0b-P4NWC~{h6922)G-BkLw?G)`6HD8tB)91q+kf!UAPX53gp=EvCRf%4adQahSJdkPrP~k9qEAnF*pwv4T!A3h6Ckfs<v&etzsQDVWkV!My~AgEm#huw8wHu$W;oCf@tHD=1kzvERV;c4>*A?L^xEk=;r3~xgx!Vt)@FmY4#K;nFscegQ*7>uk0hO{zt%BRiOg1V189HHDx~o(dI49yvnL1?v+FXOR}k45w(f&EG7GaRGRfBl3a6HgO3^iJL*+6Bch+6z0jcZ#Y9%q7|T;F*CY1|^Q!zJ@OAvm*~{;5$i8KMW!HEl;ZPcyRNuX=yZyO=ESHBg;LA%ZII{8~+F=DxcC?xbN5_<T+(WOeSfY`d{&0j&Yz@8QeOWGx@pt0EH1C&5rEjJ?B4bult7w}k{DOzz%PKt{fS4|6NwHy|(uU2g{qg`n?}KJkb%dscb_yBS_tbBWQ`DPnJ#PYnQp{42)D$mlx>m0oOT0{Fm;{@K0sQTb103~O;$E-b(1QJI)I<y0)V?5w--dT$CNp5`KG`N&a(cMUECA~^pzSef<#5QcdoHNjW;E>k!H@F`Hnlz;Y1wu$nx8;FWkdc8s~c4)B~do2mM&uxp1O5uR43*h(@-eYLn9^#!hL~~Hgs!054*9*w5L=9%x?%Vj|*(19W=>DMyGUp`Su4%0)+o9;Ngg{N;`Z&JL1?Er58WrL5+ZP0$<d!o`vpWiErV$a4S3;?CWhOA9Ppt^yO0efk&!Nq3mTEh(uDg1gR4xJ??-VwRiT$CgnLDd5bg>nG>yTh@{iF;r?f4|68Vo`7#kOVXcN>BwTF@vX#AqqKZu1NnQpZw$JW;vy&q%78|W+HTB6INlcoEH`Ih7UWw;s&!t>^z^*S>*(-XHM$_wgr#Xt}B0o%O`z7$2H~!$58x{&LPvmCSPK@-r=3=4;C;8YiFijAmzEy}5O@+`pk>ReY%l-1QASACu&ApoMOg2`u_Zf*=(eJ?n=tvW-NX6BB+M{>KX!J6CyWEMH;QrUBHi)RD>W;?W_u)6<PE8Z>mvS^BBv&>YPItoA@F{^T^sr7!f(~9&=549M%LPelQGomj#gC&T5xj|q<+-wuSkv_2<Q<jOc#Q)^95)6Xy>N<6AhRACk-8Q|S^W!pKkzF$1G^rb6!?U+v4u<j$=i@FtY+tl8l>|tAl)$WupbD;bi)CRJ2>JM*zR*I%tZHKhj=uaQJrb1x{V@TV}o?j(4s*c>#XYGV4IVa?&i*FjmK``89fneW>qr}H*OO}<~f`fr6*q1Sez={7g_VD>VaUJPA}pm>kiRC<9Q6AYX@aa{;lUL5W1Kk-mBwQ4Z)#t+=VA|7*MAnP#=QhtMHF$Q+5D$@@w=#1JXffLA3^?84>M;vA{UhvI?SUgo00kC+r@ho|j#FvT4mMU(g7EMj4{xV)j(~qW<Qz3^Ko;f8LAFqWsx9WHF=Zw#P{BtdxLz2LS}-3kGiO;qqYjx&w%M+Mg&4+&K+E4H}(L!n#r+CD}{YnU>BEiE#(Fwkfiq%gyO$chy$QL8p{dOBjp=(fOlKh|pV9-O3#!&=H`ZQj{dt5kQEH<et2*CV^nUYj7S<X8XRj1O_eY=L_*@0lsKum?4$%l8cHco|t82A6`gq`$o?B>wTN<gUf9UZJilTld%G^mH`XIqQ*Ze&U`3IDi=UCzZ=#;#=ONBZOWR4+-U%ZR551vg~YvPi*v+4FSb|Ga3@2s)kpdtR+d4Ys~MH;r8t9nG6N?ooy+PKJluKzN%IN$@dvKJ_)wxUWBIi8nkZgvEdg4u<};ESPpJ}@j+_c4G5SOPX2LI*c(0c-hH0Xy@!u#|l$6%qFYsSIW@j3<CdI^{oAwg2*2C@8_IINOhIAoq<+7|~bHH?(xNS@iaQKgA-_10=44p8Dl-}F7Gr5#p_Q%>g0P^_8;VcvDtL2j9vjf4zWt3IeO(n6b0O?MO-!{KfPY`i*OvV`!_-2Uvp+1S8m2S`tH!P9<g?*gf?&Uu%X*3F!AgzHC=vsEFs*8|RHWpeKTJ5(qS-uP`w^IowSezf`pSX($X?KEetc(bPQfPIZ&e)YDzZWY!o8oXXv7~~866h=#vcIw8NE+Ct&#~fwJ3;MojZ`wjPNaHiNndZge!JyYm+#t;7Z_f*drq+Lz+q|Ll;ut-pH5~E3%tOitMyV?J!I)QC@@H7(NQ-nYW|BP5Z$}MQ8)@We|lA^1gW<Q=p1iiK*hsWN_R3;GM8|^3;Dfl!U-JjBuM?Pmf6z0U|1zCf$e)!%KR3$#PnbV75Dl{)~o7twT8nSwVQm|7n;AlJPBKEuC1JRqxG3#+m0|FI@ts3DB^oe(@7g?h1$qiM*GFe^`j5X&YdsdiL`cJ*wMQ4L&Me#qf0Sq1_<wXp&qHjoTWbr!_$P!ZdTjhcfqu31${MUEB-N9{(@EmlFif`m|dyJ(t&qfbu!ok1w$-rl_c7*prkd!1_g-^5y)HE-h@(NV;JvIM`^tKs$-A;Ms~B+6=+dCtnZcCxHhB+3$!ngw#7Cniy0Q0x|0*v+>=DSGDrLa-1PXtFyx3<4F@S??j(GiB#^M^j(gy5`XAu+6ot+!-yw@-tIhM!GzpJVf*HD>$6YQMirAaE@>D^G$T7XE!(f$#g<c42uE&Vhi5j&%v`QrDBWu7F!;{Bu4^lRT$IPnuLd^6b+SbAnea$Y!g2#`3@2VmX?u(}{iqD42PHRSi(R~OMR6E|M2ptz#bwYDjiM+(u)t0H!3|U<QqOyrIND#N1d2{Q*6YIUzutvL=Gv#|3g9^0tE~4}v>btiU75nv~6|Nl)D_O1A^fD#pKZdbHCuC@iFtod&LRfuFJ|sFLbmF~W{gO@@(P5=JAzFc4wRI>uTesT2kom+Ox*Fe?mupA|5HxP&J>O-|c8khJ$@Ay4?ZGPemLj_fMr0MGSVWr_<6QcO(Q+`gE{k>t_lqDtuoal6M?Y|2gZl#y33be{m{%tQdVa1zN{Qj|enN|~h7BEjVp^^dIdedfj|D~cZNC3@5U_=8^RstvrZ~}cF!(-36wMisNI0J_zgjPR4f<uv;<>Dag>iqMEhHeLOCp^_*z!k&y{H(}$V5M{1qYjlZDX*~L^PM;fw_-kmGv5`(1RruJKW9dCKv^{2zB1r{`aq#9Q~B<46D#;3Q1~sAeg-fDTbPZtT#k{jV7h3`)M(Dx%8bMns1>y|3bqDP5BHYK`DMqjbaGJ3u#wsL5QsCIsg0z&2DfCJOG|UAP8i?gBXNd(}Bie5K77NSY73uzYA~x9ziZ2+F1m#nu`^_0(uj2Fk1M(ABa}viUQG9_*)zulNbL(r-><=^kvYa|3moWtvK6jktIb0tSa$HcY3o{MJV&fPnypDkP<8#U!|;}V7A(0>zb3TmNPTuGy#A#&~%HB)z*`&z!#A59_R6;ay97tLB>UeyhR?Yxl$y({&>KsT>s;O{?4YyaZ5!@F&(+4Xsa$?>Eh|KSe{p9<OCWdr_qT210BDfJ#6N}#A^hT<j~@Bpfo{}wqK3V)N6=bscZ)_R}D>9(h2e3Oy<=}Z+0NeX7~dG2pc)t+w+_m)ST*yx)xCuC}J9oSmU%kfE<NT=t84K;#0Y%EI<uUi}O4Az`y$8OD5#)U#tbPSPL)|MM30&lKpU>R>s^f^hx^WytuGzu!+1yyPvUnb>yeOU`QhDe6dC>8+mQ-@C}8=N()koxh5ge_l8R3AWgvM2kAhVR>MUQ_l4TaNi~l6Xp-a5nv<ay!ad!Er7x3Dd0SvbF8&oY&uP1<fS_f%CyOHEnKyF1nx#UKe>Ycvcp2;<&6RvN+$KWl>lV}m(zs?_eS1s#>JomTD%VF2ZLVSlmiAQfvO?XIdn&sz2By8w6;vDosAs`<p3@5d<SCW1#~^-kO=w@cQUPvbxeu*;<mDWmJulWR;LiO;=SI{I_3}R?IbsvW5ABO`-KF4sUjK;~zoXk{XLMCW^Lf-v^FkYV0?~cMH-L<KLg-ibuO&>1RB1vGP`dNzu3UaTjOmBM4EenXE6&+B;Ojz7`VT+kv(Q2^fex|+MiA5on3n%WB$s)K!<PgNC9@4kx2sqU2)U64%}+W+)c^oyaBVLJK;HZRtQh({LWqFpO+||NN0r{wz=<+MW&wbfT7cDIP<b1aWT}vIZE`gy{g2TfmdboOpIF&4Z=uPE&c1(bD<}r1Wi$Pi(Z4<cHM02l>F;?MameEB9;E(Gle27^5XtvwJ&IqNU7}QgXGwAwNAAQr73hHrUB0Tp(~%N`d}njyOl%iuf5sqCW)a-!e`J$jp=t*ri?s)-$$b;|IsaPIZqcnnD<K$9X|@c6no(OkIQMDag~N*t?UC6V&xx8h6e{P}7go@JS<~h{`J`%th@v*k75&-}BFkz1asG>P*Gi3UKJ+%P0hQEG^psXHW(f(v1EJ^&Ko=>BXzX+5;++y*xHIB6>x&-jq}!KEtE3w~dEpaUJoC<YahY={{Ec9JYo>xeiy~7U+%63g*Q2xY5Cbn{44UeAiFx~>wlQ>{szQhUGV`RQ4o)+`G1kBJbuR8HGK{;HasycjU>e@%LEj!dNwu!y-HnS}x&WUL88vt7;0Y_T90Y+xWY)W|cAkxhE`So6fr`E$?(|P3e9%A)wz<<q4E`mM0nW!7`4>q4KV#k4g2joSU%Qy+*hS&mDObMr!#2ce&LXoawMetUa$i;fq3sO*!*mTAuL<{*&BMkYFm;7NVqi`7hD~{puB3T8g-GkAjlqo8qhZ3GCL!fQn5|QG1X)A3@};e+VUmqYJ*YZ88Fgn0SHb_2zmOJrqGklBP?bN4Y2H`}kaqx$zRT=XhlsK;nuMArv_j+Y>zP=4Y7K2InKu&J9ehQc+44;;QmFx3!1U=bQ{9V_egzVU-CtcnP<Qv8R}YqG(vg+??K1e=&gu;D`a+VfBy^I$N`%%#62`I0g0u+OHuyH!fDp{yVfcmXA(Lf+;Uz4!cAYjGsZJh;q-qG55pvPYMW0Exp^uO#wl7G+;;oN!L_IZ{{M(wTnUQlimZR>ac5#K*oaU6LdJ0mA_aYbi4_or)U2Yw@LXV!^VN(yQdHleSfCjL}95UIMK*?deJ15c<`=6+lw4Utc%)A?z11_tku>vZ~KHW{*7d*i_Bv3sQGc}1QDM|)hX>^mgD?Q+=5)USQP`jMb@3?{}rFC?Al$YmNtHdu-8H4N<JGz$7@z%xUTK*}wPHtHZsZ02nN%5s!I2IrZfgIg#fIIKZ78hoJRk@cdI^Xg}Jd^~S(w#gMT`(}(kiNU1r%2mvWS01@h4KN_W`!77-WLNoC_~eps{8POc`qeb4(S89x2X+ebs^y{iBJv+Go#w=T31|$hTucz*|xymE!WBEPrMq0m!I3vy+@NDAYhTm3~dh}*M*ATx76SXQFwIW4#1Nfoy(KegBKY6enQE)nxMoUWlU`ZhyL-BxP)j}z{A`DyDFqMb+Y<Atlo*9IbBJfbUUksCz{Uz<BX~YZv=5DIn%<FVPb4qqQUqd$kh34w3r<t4k9+u59Tuo2C*nRuh*llD8ka;0_EYC8q%MsC{77FWx#w9AOjK*wp8fgBjvy>z=TASmibK?gD`F}Iw~A&7D&{)({0x>YjF0^DTxwfc4lFuVxc6I<{W9XXieq5*<u&40H9u)G;R?-W-hNlBFeU7Ax9c5O2aH_%)j)<Q|a9#UC2I?sZXTE__B~6V7p=p&x_+|(^)@-nM5r1bnXBYq=0_P#P$~J4f_|S+aixoNi|-$fIsHD;gacJaEOrPndsnZvJSS74#b`7*c;O^xTMDd;Rtb2?OA#x?#W+mjJXp{u+RgFkL*DLNO^bhlzcv|qbs*xyfSME`=-!F7K5{}Mpj=NSzJCxX#6^QMpI(ZH1JEPumoRd<{Gf23+`d)#vDd>)GV;Ln(`jsAqee1q#9CL_fm%@$73;E4g1ExXgpx;^Du1!LI{1SP$7Gq{EUX;tQc~>e_xEcY_JI3x$-KDgqxx27}{|yB<!Pig0qKhdXA#GkWJW@pc%U>dmZyb%y8#@p4&dmt+vxyRowX4q21+Few8YoiFQ8a@o#z}{Jdw8z6fz7m)u+rEFhjh4LWfvQDUv%UM{yUxgj{EZ9lQ}%#FQ63mGVSBuJh!`ilK_EqSK5Pb6GIN=x{_#<0~G0i@NrEnZQpi2`nxWb%|17v~PIV0KN+l4_KJL)+AtLJym(8l9-~jSHtxp^hm;1=ymX@=-Db7?W4hK-_~WsHK7h!b>~4HLVyJ2--Olf_}L26SLyH0+%kgc9^C0+TKFX^>Q8F+P7k||1c;1#0l-%pT2p4F!258f-Q^l>()`MKf~5S#ry`}a@fPp=+toGA^P89c;i<i;zpAR<wsnG9qGc%@53jx&V!y_e-WZmV=Ra5B{CbVK$w+aBtZh39s-9*UYd+sdB^~gAAV8}ti^e&DXK*&@r0pRKBU|yplx6n59B`+g5n*J1i*T$U}5$svmsyt6(1>W;8^?f961mS=k|!)!pN9GM9jG{<7=&opMAzcb;L81!Y}kEfMX|Q%uHfT6-3EbZ=Z)mt<8ro<N$a7+&AJHt-NayXGo+mbLr6v8f57JK=(fNj7?Lrp1z<%Ujt{Tbnab$KiW;X7;5H(<X{e;R1?>qrL$icrjF?Yp~0?r8tPv!EhO{Xql+EQbiDk)?713*)F%gy=t<Hj3{#rl@L-Fo%{eS2{}F~wVv4|_ng&&9sK~<XU!6X%XPvVU&~4qGJAsSaoGYpEH7&u~)`@Bq4O5sC8eIMYaIm;jkrN0##h*s0E_o9fP>yY?mQSzcG-uAk966TPq8R0S^I3bFmGellJbM_Ey5!RBh_z7uAs4NU+Vb1bu%?pC2@X9*{y2ns*wLf)Z)0ySG`C&UJS8!f&emYY2T?xOqk$+8ms3w-$EpJ95EG2gxPranKPBn)=<Mzv@YDI4I=qcdNnOY{2Vg9F`<IgC+)axT;N{&TUIsPM^p^sfF@kx>($cuv-FUC7VqT6otjQIDuuFE%IBpIxJ|E#O@IbDIc|X+<AUwf@RbQ{b0j|PPvW~@$CagSHg1tqPg3fLz36R#v+!4_?p3b!VR2E5P5qC9I576i=z$XQxz5KZ*6!W;bYPT9T{6se8=eB{g+1-vF&h&=_$4n%yqDZ?Vm$PC+J~C<-beBU~jie1rd8MUDoRf3XVvGTml;$cgN1fD}v|qpvSs{Zkbhv{KEO{GYjPUo7jB7b73fk#}y1)TmLN6#jd~2@CN-E*?Cx3qY83^fZhL^+hC#e!}6&*rh9<jNhA{T0@<N-8&8CYRbiqJknF4@kCgk3*61|Vi*A;fI!2&B$>)$jN)6RzVuHt06S+KDIt+GoAXL$Nmkjj4YbiRPJ>00!;ft7Q1aA#?kzobeRkOa32=sK{@b@_SSbSP1pmlp%fyxVo06fd^!|{0T)2qE-rKJAUfa<7~STDGB5q(glkZ#a=O$EC_S8aD+f{%*}=)37VuUtwr(ItOqtMmxZVf94pme<!fR?jp}Q@N92e)C065W%x3FduR@9nG~PatU0Duj6YXu1kr_SI<yAOi<lX|k^XK_sFD|7PqpyeVgL9*VeZDsHYb-SEJ%p$60IZrNtq@fjcR9*&JgW#;WR_TvLWA!L73?QQA!e^3zj*D*SEko0D-%!|-Uv+0E7S!S5hzAT+NI^FbY2yKC<=Dyuynl)ys*;*$ZX|9n$Z$;j%)?_%0NVaJ(dzXc*X@&qz1}A#`V_!@}8OjP35CjlT!=^nlRdTldYtuU6@}-2J)c+Zh;^8vnOQ7yi8zhIH4+xuHM#IeO}iwHar3Bo()9MbpbvEg~p0T#aZxDrJf>zEr#o5i%xeIdxi7LJ(0OGf7=Q>ksF)B7uuupcKFbU(C-^|2Wm+(f_ay%9;WJDUP{ll0kma3Dz~5=RugqnBXPNJ+TSJsn~ciIV(?#fXlxL0UoMR48A$_;G~);s_p8z=sl#S}FqSov$`RBA+j9$Suw|1;36$n!LN3c$y91j(WiWWS1tHXslLuE;x%(MyYQ^cMhX*xTtK3(pD2!+4vL&{RqTOw|YZm-l3oDK(u#dJBGc~!ud1@_XqCut0JgaY^Q==)$l^GPhJcA+k%;c6yHL^m7h_QqpQIILaPwfvo3_iRi4w<rX@-GXnR``<|gvn@z_}i8vRi-F)DKt-?mv-q;K#-*6QHZU&wyMa`(vg3>n7-1%on|-5bP&U(a?xa%kkhzXNMe5YSP-BC8H?iU6q^*%;y%{V6B_<$K|$J%!~WJy0#_2~p9ei*e?-ji(Ck%GZ6B`QqjS79yY91^2h`Gs1|V?_yg~XNh@D5T#5^H?X#f?E`)St@Ca^?uGoa3eRC4O5*!8sgTy0xVw{=G(rNc6m6D(TAiY*BGmhGB#wPaZFde+EzZ9ti+a=mq~1<+<Pbh`+x2Jn3o6WtndN2w(5TRtfm$y_{85@~iI^%#yE>{+;2nS%{lFY!oCHQ67`g2+qowo(GZw>y&s;Q}JSpg1_N@^sA9X?UDqbfOQCh$1qn8Olr&Xk@=gRVJHd#8LAaN>OS})|=Hjq|Sd!5d1vh%VLf<Xft~gSolVI7PZ6#b%l{(wV#f7fx)R;0LP=iwyTw32GpwiL@|3J;c{3wb=c{s{4C|KRB47+|40Id?jbG}BmH#Zkxkw1O^UM)xm#62+)&`x%Yo-<*@Jsj<6oqO#y`=3h$;XhE%;(#eH=MJf5EU)rQ%b$!U+$#yBL7bRzrDbnh<*Eycs0ZZ^ec`%usAO#;Be{VDfK8LY%czdumtlSv6tCH2N#j^9IZH1?l)Jd0^{v94s~+j5DfeLf7u_Ij*q8F84|u{}NhwH&Y=wI=-qUaNp;T`#8dI67q~?GHV^v7q8GtVkR6`c&3I@L1QS9q4mnxl$#2yZy+lReFm62;CSnHNJG^0BoX~yPhF2s#7Fku5GD~7gV-Rz)EU8A9j#!3ZBVcP#dAufXnKn|D0c*ZRD7YGmtDag#x0M$5+f~3IJIg}>sPY=2^2jFrd``=(VOyxbAmUhpuZk%*ffe%f-YUW52t9)iPb06^q|1i><cTFLIpkk!3kv_b6}F{uNZe@$%s{IU=*(uw%Q^RwSL$tyR`RI0M7c)#K$q=DF(D4_omx#@3Zka#+9J+p>P3RLjcqzPoHh_UUBt`+mEG6f1#Fwjh;x4;3yYibLbowBtZRMiuTIZn{_|sP^FQpzCo?CZoBXnXUBJxmS5iy;UTbDnZiu!An(8tcXV<;_`)Bhxt_cjA?kebO>O8B8xko35A%wUXAqjbNjAOPNh8BGYEA;;LoL4i?#`L+KODz=fv2pbngp6h?n;k}jr`G*Yc`B2)CR<`jLwqD>s&YGIJd=#v~kh|C;E@XS-}OuC}v#kJvL(vAk7~`FxFx#DAl2J$Y6cR*!@ev<}PkB&_Tkz;98W*53FyfgB-Mgb~i=sfay2IwZC$<6OvBKjk$>S%2|PA+u9SZIznM^+esJrHSShO%FJs+nC3Y&)+%S70i=N5h<fN&T<L-pnLG)?277w0O*tfgpZ5bObCOX8jmRyv0btr#1tSy(<7o~v(rdYrpV<XPRvil8>5WpE1a3`c4wNi!!^ju%_4-$0k~~w1LR#h0XnlOS{judGwe{Qujk`Xv1}H-%!e5W#3J#Gz#T2lrl-v<(o{(DwNyfG?p<z_%J}R<WV*i_OD(u18Pg?HZ&%Ly;!K7uT4uni1ii?lrZ!;7H;bxa->;>jt2|A18Ux6$!D}f|LHKdyUz!ch{)LExkEiXS4CryC@Bao`Iv+Hqd%{EC+n!5fZfZDEM48t2AE$$npNW4yvfu6gw{5$AvF!4~hlL_Dn9lCqPVq`iv45^Dn6Wl1hL=+B}Gr9OKhaYjB_q9qr{@41jG*LYe88!0Y#sS({T^vP9P>YMeeRMPH9^$^}JPv~PeksWT{Jz!$ZqSC7#zUAAXxo+#g89GHa=VrAwv;J&ne?@g-qgtaa<Ab9Mtgy?nF6!NeEexg1C2HzFUK|3#oq>+aq>%M=ki<vk2icXiV<!hLCvBV=~^PLR%`&V=g;21f8X!TxejEvUxRBzU~zB2MXx%@nh>`fQ+~hzX=au7yDBi0tB4kBxkOax$VA0!Tfe0S9UGslmS+}lSh4WeS2a4S!*5NXh__b}|M1PCNf&}cXD9Os{l;1i<Q^vfrU;Tj@K=T6l>0KQS}{#f6tiAx2%iWS$_fxNx~a>^H#roWE>f^AS^3Y8Ikk8jdvrPdZ~j3R3hh)*cDsbqG5_p7$uZ4e1!to~Z6Tjwg>@cVme#Ov+8<~)0Zj{&1-9y2$&A)EYem)2K*bOa>%Rla0lcthF(6CChM^N3C>Mz6y}8u!L~iw@VcMMhyRRxz#kq#Sl+tdsa770Yz^GIaW~eC_OHUwXkCEE6(y88`aSo?2pPV-VbObf`lrd_{bVjJ?NvtKYtd-N>Kpvs%&rHK!(7OS8S|7z;mM}_oeS)0_O~5SUQN>q80Jmrs3aILm1SQcd{6<4{*$__KMR=c=I^zrtw;cN(%zGj$*gtzpHjYn%3GtZ$TyjpunRq7djkt2QC+LL8C~`G)w4mGLFU(RQb7i`4MHsRKO9>7Pu9I577P2%b-%t2Dt3XAzysj+(d%PML2LixV3!(h{&)+c>8f+Tw=kN<6qAh?2xQcAS7=AA`zR{UKGlc=u*E>}1`g<m>@{O_L7=VjRLGU})ZK9}!sM5NuEi<p)T>)MFn1h-cw0~j4+{;I_V{xFy*I6S4`gI#zq44gCPz`0j&Q{q+84xbbU3j+E-ChdSJ3fU!P#(;jyi1Ek+v?ZSp;V6uT-cjAQ@NZ*%r8VRme7E+$8SXt_&%DlTm<r)oH;O%CsU~XZs+s-EUiM<eo@rsRGoNQC{1!RFOxI!w#Wo9X{-QIA3t*tAv#f({~o>fj!PLGGGBZIFm$JSAbd8VfaUP7MRoA(;9^&|=`82(r})J_2wF<;-nWtL&5Q(p4U)f}#!lN?7t&B)3G+4y3xTg{8!pLV)f=sKP)?~{r>i?p@4AywXz)j6BH7!}V&n!j3xB1XCzojm|1Go#&T|Dm05&WinDHi8aQQUfHME`7Fvf^Ecebj-z!$=_(UvXhh#Q$?JO~^>FcL7}sX=bcdfLO2&4g{Lh5*-CGW7X4X(fEs&OkKRT}9mH%ms<ior%+NO+ND?Dp2>X9k7>j=|4AN_%us}`sT@wK1zbADqzO+-0yq=7q`*AG>+60q1Ojb&M-4<2nvX^qacR=6((LecM^RM6@d*j15VUprkXyTWKlwRMYY+yD7tYRMfj8c^6&a?NM2@Rh5VZf45BlfUi}x<DR^i~o|_j{D2~9rx6Hd0ht?`}Q$h{0?6F8SB8q#=+-_4jDR&>JeB45^81{79d`grC?W6&Nj1qATkc&Uty)SkYiYzrw9+2cR4D!q^^l(wN)>5&70}&zpKT?DsQ%6!S5>=#;=5UDFv<i7(nXcEgh8*Ce+Zvy@t!ZhM>NXiSSUyA3=pjTUen-u>t(a^T;?6c=mvamDIm()fXfL`b>#N1D64tJX0F=!&;VeXUOk3ZL@SW6Ar@DU(;MOYXueFsL4QnU4+f|oY+Wp)q{hY(knRp|oI)=iU;AzysRGt>7c4k(KD***c^RWwS2Vkv5K|}xGB=T&}J|-<d3*elV1~$A`&|BUT7Ol%KXJ7-;FtT$uIMEi=u3Bq!Wg_AR#=F2r%X;bl->Zu6+={RVx`!km1we$WhFop#oKDsvn$KUIwq(In729M{+_#=4D>wVy<;KVfcyt@*0wx}rs)k1V3@+eDtY8-s2pmZzCj*Q%C=dh>DmQq7xP5X221}+_&2SRNlbRQ*K1onih3^Uw9ffM6#l&>S`ch37^h+XmFy@mYR5h#BvI#SD0}l&HPS~+pLs)EQBehuP##BC+_Q84pTO{N4ib=R#x>xJ68C8*CH<E{r+WA|T)|lEJfUEbbf~ii3S;yR`0t_@9jX_xB%{f>Tv=h~bWF`4<orIuK+_0RnOxlEutB*{ro;|CcliR#yijjst&@Ayt{GonWICPZFslh{WQ?7#($AUjp`@GTwd?3vNLeD}lOq2Dz)>x@T5Mk3KieYDULTuI@?&KpKDe=pxCz>Ia8vNTpiA-g@%KmyzPl*flRc}XRYTISLg_}^Xf{HT5S;e?%(1WaGeIq`w&*oSFOvZ1m_5g75_M*VM(4lnEkS~CK8tJcEk?d}-2_)=pXWSXJKuY3sZ<+&+_e8l80Do`eP7Ca!Y@rl{WavbYE1A`+gjgguFN7laez75R?=Z}*jd21ti4F!#A_UC{7#LveBG+uI5bs35DJ7}iv3{!Z5jzNqR3gZ9^5khkr+rO?1NLqs1JSMKPy0U!$Z&v{Bkgfu@3OJSjIo!%|CHo0CP}dZAQ{-=Lf04$vPwJgAL%>q<dO$2=hrV5UEIf^zm^+KlDC_FM{K~dgcIoE0>U2Ryjn=WadpR2ql-r;?{IFbYT&hyP)F0^n+K73UJBji+M%G!3jThN3E%SR{G-X<;ObM^M6~Rpqlnpx+Wc8u2=My^%*m#I7P|&z+KJELb=DD}J4ElQpk6crif)5}Iv}aQF*fX?eq%r5EvimLx%BDTX^wr9sdx#?j(d%yy|8H}w*gzX2$=!1A<weQ_j<$goZ7eGSBZ|}m4v5xXnNo8nj^%1q}+#ay3hN+l<1wF_S-V;y2AfOfT3&tvPx7~_|BwZh2PQ5vO-Y9tb|=nfr><mvI=nwt?cTmdwODsPs!Wfuc<+Eb)g9VN)gx~BTmPvv9aw1WDK%Fw|QzJMx47OjVq6gE(2XcxK&3>K+_Qk#I4#W(r5Xm33neG+|VR2fIX*>#=Udmhg^P6O^`4B-0QNi%2^7!fQ_U0?Xr>u>x?)O<?E7O4fI`%aB7^-Y>k_ASCwWZG0AQld45~&I%U;zuMm?5Vso&*am|ssp!+(s|9`66M~Hx}OM@N*Bv@a?hlW?5h#26~hxk|4)ef)~9h;SrW0lYLEMRR%l$d%)n)yxPS~axu2pI%1rG%myekWOm6SmyCf1!fQE@p>+_^wFTYF{)3JQ+YEEubDKjUp+mL-+?e3PlEmz_<L3>UyV3bYy$cBpE10c>rj%l!R%2vTO{FVKH4b&rTF&+v)Fz!di&=f?Jph_Al-_S~l7JBUsvqxbkEIn+{CS!0dUk0*yD{U2Gi6L1l+TGKVDdLKR7s7Xj%WA_+XF03q_*WmH<!e09?8m&<tx+{!RgIcogzQw#)Gin^C6x-NtfD`sw#B!_NXsq%;XO1(@(&7Dv%$DC<PRwdaDoX+0lQN~SnaAjQJod>hdtSkM-bPK7FK~A42?Bld_NjhM+g{nFjG^0U+jtp?{+W-r@2#A?wb-$%vz~)mcNG<NsmeEvk1gvm0-ZJKPS}JC-ty}7=oo$xb9oRNrz@j~7&G9l*{p^q18($dp*dsw4A0H<(Q}pGj22C+i6-4O)hlmBe&{ryn<pyn=Y}q`CZPz7$9eR-L3$q0t_j)aWqV!e+>#t_kgJDpUvk~@2F5dWno!cL9y6e_e27os~rvfD)CZgzHD=op~J2nu^UvnX_^99-n1dn3f2M2m0<zWPXY1WM1#ln$^J6WsRNv((_Z2&wCWW@onq2@->MbKWzfS^-OQOff!P}Is%qm%OlaBr}#r>VwSp;ZUaOzvc;e-jl4^M)AO&Kl3f;gyvRWD)i)J})FnxAM<8Oo)`b=C%(cA-0XrIvDPf<@lj3aB>>)2%5IfZV|eOsW)Y{Oo_H(zb*p;aYk$E-U+Kt%&?L%lk3NB3&<cXW8;KQgmL}koFU{Sbi0`4p1dF3?@~<-#u#Fv5PKWui1FvJ%jE+@`A9;iOEINxVfLYmFA>C`7Oae5T6H;AZvBg5mo(Bsk49`?YL@*m8FtaYZRuN}1yvxbJ`Me~$=br`04{LxMa=a$Fy~<gPY_rv3NhwR&R#8Wn1WV{mf3MzYvPjA0ZEcw18XZXB(!5FW==uNY0jP)M0=eOYD6jW?@mdBO9S*-r`}U!ZIoP45Pm3iX69AQv^_%8nPsOh5KeIteo761=0abRg{e>d%Zk_n(${y()(d5Qr%jNdxY%)0b?hhWq@=3W)$1nhxw7Z2(ju47y(5vVRk2WMNp~I?Lb*aNKcdq(`0mCn-gh7RHPV8CUakh4?%CFKtqB|d(TDeLHH8xCAU`{AF9Aimo*B&j6WZ&&v()XDs3|+to}6y^_Tcm`eJA5(u7q2#s1CV3oUuDuct4x&zG+?^(#s}7S{B(!h|*waI}ib0S<yH>t!~Un3ln2l;5eCC(YCV#wy6O@Mm(^uSX_h;4%Z!1#6uid*}m^4h0r-|gm(qN8WcVcn}F(xW1ka<v@6$T*Mn$TUuz2r0WP*0vopWurbC4U5RLoQue=ZA`2cl+o^^OMq9g0E^eY@iGLmo0Lv*nV-;y?vd%Ohhhs@pzSmsYzT_$m>^g54(hkU|tZ8GCRbO02~q=h#?HaPB!Moj=4bAi#!onL~x=4l(D-)oaD^9f%=K4uJY!KYuj5_7!VuAeIPBKxAiAm6$**Xkjc+1xZW_>*#Q{z6;8<kU5Q8LLKl&%~V^fT1?{+^_Zx0SQojD|S^)Epo5V`^W}FkeXlbY-_yM*vw3b!>^OKXQ)}%@s6(~c=rJw6jk+l^o^KfZKrse_3=mvh-sbm`SgEsmrqU}GBk=f2Jb|<K8+m{B-heky=3q6heg#2wQn=!<r~sPg|a&rgm#x4!vCaMK{}BVeBYjr?49kWQGk29Cc)n&aQujdzBm)H<f|a#zz{zlYYyF<hS%^yiqje)9aZy{r*YOS(&tzUFT~BH+%u#8a12;kB7xlF@fSb*VNBjG&OUWrI$`pI;MJpD0tlg0tzhEwQivc_NxHgf^FE<q(A>W6URa!kS6m=gkWUYK#Xlp1;(esATDuGS#~@%cr>*&Xtva5ht53O0cC~OA?TXy5jq<EQ;RIu6GP~5zmK?N8eWZX1C}UZawff(F=@_MQ!<P1TlT$`0e{TP0lsS{E$y?@3Bgt{W9_Sr4yFV+Dz+jo5TQca+#2WIuzJUl&$t%G@J>OyLy!UTx!n2eC5J-%0GEt}~F=(`}S%(08V4*O%XVo6dHa!1W0=FjU2d-|qQP59Tk)V`b5u^wU0#o!SQN_g-DBh1pX|eDQ>g*B+8FLT17hoW^$#I&&B!_EIIck>01q+34G}t#q+=G&oZ&KRNJeg-v2OI9I{tK)sPfW5tu3fWF%2+gJfz`?8W_y<L1nk&KLth+2XO`g8;=%ZuK%%tHiP!0r-Vow{@pB^8If1qDlA{34Glrt@?JZH%lqoCc3Jc{X501~eBFCQl2wkmge;%WwG7E!`j>UV@pL)j)KIvcCiB4EDFtO>ZCoAhF=5ZBaAdvkaG!Zd+NH|;qvjBB3rU$>pI@~)6YPtsB9becW8U#e<srU6g4ZucdJqO=*FPomEfI68&W<d>>@oOFoM3fY2#1%*-P>>rmPeuwgYn&D1`ww-hc2sSyeI+yCLPIg@Pp=@2xmt4FAqocjt+qQA!n!$cA~Fsn400_3ja8TWp$Ds9^3Ldua(rG2RzlUOHk&ExPS7gAlFTtA^5-u4rEsMyYm~xT$}1RetoyNxf7<Gukm<lNXwS|)$YNl6wA+#5iVfOmiscP~sBm+XP8I!jF$!lo&YjPyK0X=4hm0&_Xxq@A_RMkg%piPd%=ggGbeZCq>p#s=5A`~#;Zj!52L{j2{<!i5B}jXSk;F=7alHEG7kA1`&hF}%b+`E5O86>qtoFx2OP;cY5rF#i2B83~%a?MkaH3ak9W#$GGGj^0CJW7Shgc36A~2maC*bY!z)tvD!QYBV0K54>iBRLKMbx|6HGk34?6^i($Z2uyAVk}JIdJAbo>@D1qpB2}=`l5p%_74OoRbJe(SdlZ^aXxnA()fgJS!zK2LX!oSH!gX68kPAuer#Z%;7*<#}x*i#BB8){JlzgD$6p-T(X3!QK21^d4xznR1*VDA3}9;(rpr!#qh+F7>QVsVx}G}i=p&Gss?6fU{l8?1~&}zl+}qq9Gr-uF=pAXrU{jJ{$!lDMb7xFHH89w9#TbvZ}UlPWdZX1<o(;OK%2PGR#4vF4J558wx-1myI(b;QWcX&-Jv(TTL?zZMi@VovEu$E!Rdt~0|V9qVv?lka-BZGcTjyiG`HwZp7(K7>9K+()lo#TPZW=4yV_!^DQ;0#K`q`-XozljWi%@Rqc1jqy5bL64U}hVKq*s-?W{V9va`Tw2_|*PSFfh1YnLJ@RY@@NuhigX84{uTlpdN9(bKPbk|40a68>+)S<198^NwTv)V?A%bN9s$#FNmkFDPhl36Td$LTBY)P_Li}f;^(NlO2F-1Q|HAh&#uzw1o~`%!N#@A79J+L9a7(u5vxqO$bX`CG7jTlUyp9q{r2%6_f%8D6fPplFYd%EqXmK?*q%psNgWvex^aa|ClZBZIWXvZYVh4sk3UE@Lb#0919COa*IYK1s^s}ezbDg%FroEvlJfM9~MWTZhoK}p%Ykcl#9*}Yw7UfU-(*CnBH!tw#+yHbA&+U1fqA^gK)MTD1b_Uy0t6?V_Q#~1ylZBz+JJxA1L3tZt0x0*GFK(7(Txp`{=^^o&`oMkeXIwK3L70Qdw&vZOPlu!Oz!E&E?$fwtu7uF-L?7irjn?DVo)ymeg&+afZ{#pXphU@OB=o4nl2zu8neAnAGLW#2X)vGu2&hgQzNO=>|;o5*x4+x(IR{(;lc(!4vF}6EXdykXGSXLev<VAj{?a&Jz2>WkD|lBvHgUr6k85nf9I8WU>qb>>vG4CeU;`OUPE;BM6Hzvc*)X*Zy?3`!N*^V8rlxV(U+>;*`ui&jH<(q0<uB;7o=gEv-GEc+`5g=caY32ImWrV<HWTK6M^VsYy@p!OBAj6{rzHt3Zpyx6P4lWT!8VrB@A_Iq?Bdg=Z@rdw<ZDc<*O;9iwp<E00eGO?vzI<`Qo^_+kuE$-5m+G6$=YX&MiT8_#l*snt`~zy(!#F1n8x1k_=*b^Th*k*Nez-E|I*j<R-`2kuFnRujVcQB+b+cLyDB0QkU$nJ{^V%;mf-d4tQlR{jA~s)5&5i8eP&;uLl)0<09nv+Yq-N=W}3zLwYf(>c3|$InK|Ef}r)2|=Udu-saWxn``zib=7=PMDW#UX&a2h|gbX|5SGns$*i^;CVzR!VH)O1kDAxnyhLZteK=#Juvl$=ZGLCG1V$^3@A_^Hg<H}ubJKD>4}@dEGZ89fEwnXg{Edng?KB#4iykiRq~hx+Nh{EOq(ss{jZnym@$SU1Hg)C<fX4+nyGM7CU+@Jats;~8x|u+Np#ERJ|)ftgFTmyH+Bj-CXfS=A+Uv6MOqZdqDT*Mn6(W$fn)e8m~|-Dmdlcicl8I`e%q2C&>shyhOReQ=RVyRua-j-T2*icU~d;?aK$-`%rQizD~nQzY!KvwR&mw~ri(mo`qNS`X3BzgRUN1c!i%-6@#;d{Ct4|DQUw^M|CK~KGngj$hk8WNj7Q0$S$ixhEwOuzNyYBKS%%ohu%{P=PTw<B#Ex=@ayT?<#x4j8g?F??V-1Nu%Cg3J0mBDDZ@z{9B^cBpWnFi}9rsr#$t^3H5Pv!qv3y8jUB4O;1lnTciFBu%w{vUxYt2-nl>7TzBLM1vIe1^KlQQI9h9U7ob@2-21|`uOQH*-!=$ijl#GS+X#6>h1qwjSU>jx5XF&Ih~sjW~x=ge+}Tn20rx98|W@>H?{8+oJA=i!b?f**SpRjLh8NZEoW7X2pU_5TN}dF$BkV=J*r@YTBJq_+v3XjXRtT9^Gg@saU}PNxc@&KQV%6g%`dX7xtKsTsBkbkID@R4ii}dUxxMjQ=o%t`9LY+HIg5PMVb7MRycNjRteh2}CVN>0RAE@It4_hk>~=gSJ5DT$8)x%0_sVc5#Nph<sRNp)D@Z{Zx$>-bbR1wF8~!F#(~O1?F)oRwYSQt|-~K9)TaI!T7os596Y2Vx^JmD=eYe>Sc|^7VRNEY}-Yw1Q&~Ob35|u|1y%SE!vRTLd47lY_!46tw|npU7p@I4x0WxGLrOXSAOH7XR$n*d9OgsI6p{Vhy6ylwfW?x@wjA{T)GV8mehz+H?D`J99PX-x;TJzBp-eCZrG=1<C+?<Q^HIAxKLOak40XtUI0)w>6e{`gG{~SCpa4y10inK;5nk-Ul{{2eOfx_(4Y$5_VY6U=KwuDHbaP8awiy@VJ?1!CEVrrxYOniy?;r1zv_<aLzmqdD2t9d*I~z8=)2ol%N^dh_H+y^+=NUN9d2kGf<B>$Lx$vMrb=W5m!!<5l4`$k!Su=K>Ugo|S>nd~xDE0@3|X)}a8R!3q5LEg**<`c2%B6Z0q`%o7M5SQLu4D?r;PPWQ2{DMcC+MCSZF-;xPbme15dQHR!!SVYSZD2XZj<erMjGA1CWFam%|bH)lGxp(EDp8pVX1Ao0$1y7@frb!Cd;a-$A&z+!UMs!tMc-?0(QxPK0}6WPOnze4vRv%hu%@5Fmq2CQK&^GNZ>Y25InPdnN;JTS)`c%OS)sBZ%TtZ5Fi0dY^T21};49%U{E=@!^T58DPiaK)v3wa$ht`w7cG4&Vv%DjGAVD{oMd{Js0|#8C2NDShXqERNKoxE>5af$Sh%8$3n@G{nv0Lo;-8Osf$Q>NRam1gtBlTbtk81%(=KcVBU#KMy`$EQRqz*^tW>VZJz2(L5v8jdE=s^zXib{U&w^O0;${>9fSm-_nTb%N=$o6(vV7%Ro_`u6eO9~Q^@R5B|tIrk0;od%_;}()nox-Kg87%OIJ<uF3ysfmfH~sjqk<JdEMz%b0J2a8Dy?;!zm|Yq!#x_vu#`ST&x{jO%wbSUneqsWVSDbvqa?P6xhWbi>$`)T8=-ZjC@cSaqLjhYf4iFxAYWdU!1B*buwu7t_BD282ZP`LfY6<O_$f&<gzu2`+Uv?OWG`^Wj|a^RRZ);o~mLJvT#6k<5%f&YWbfUH6%N+oZ%^W<D|1`vZ8ZFRPIipRTMbtq(S@&vQy!ynxl`66C2A&&0|V*vrvmzR$K(qNyjv|groC2zhMjI&ewFWIt(*cl?$cd9t=Lk`D<O`ejB)CE<`9eEt6Hjo>~g-qK!r;7qU8UIVC+q0#5S3zJJxLwsqruBhAURXUTCiu5~$+d<G{AQjm#Ks`Exq)u?exi#%dWYSkKhs%@Nx=BoS&N`jTxn*c0;qQqz3;;rU&J&I^Dy*bU_aaX<Zkqe3%6SV`uk}Ohtjy9sk9uROBIx8~r@jl@i4xZ2dN;K>k6J>427{$mr1cXKZ@I?riYAlLkpCsNfS=OS*h_Ng9GC+~bCIS-DH^7JgT!4MJcpw<?BeL|x%;4l&#~K6~G~naZ)p5y<z#F@_7@Y8O2ui^)gOjsHO`OxWE&St2aF`zLKEY|z!<`j|fRWo?H~6548dd;Zu{WZtp)X0<bYHV@@f^ovag~5_%<J)OgVhel6J?wNF6lo3yrdoA?FfITjfqY0F-388bmok2t?fI^;xUkZ_iT@CF;>s2geU{aN+&y9qrd}xvP7|zeN9n;z!Y_B7|lB{jiTQ}%HI2c@;>diRe<HWJKAc`nXR=bzoD{=^OZA@&YfkWmbVaws11BTp69e6p>euYQIcBR-cE)pjLOWBUM*ny{>TvhRX)Z7TR}Z2VAVrmPtHyQ@zr;8!e{PNyQ5Ypp6@9(<|r89PGB$BQY_&}V7M%Uov)~TL-2@`<0c2V<4N>BOCKk}S<?v#EC4}(Wijv9Nf}RLPv8|~M@i}}ZsyR~>sKb))nSeP)Ph39{^6v#<xnK_&9-+CD&TlCaiFgij&<b+<WSfygA*TE%zHN~_u_sO?AGQ>zTxNYi<s3Z)%2CGCR!Pvn}2iUjx-p!6`>yJ4_nA1YTRrIifp_FBm4Tpvj#Jd)*KcL%lf1t!_4|;Kh?2#13%r=Ra7?0-DwH7D?_o9H^2{hx>b}d2i?k{2#mIx<;nM|aGGwW+g{m$yK%Tp4!PKTdj`780Yr{4YQ#Iawj6EaIz|oY;@V$@2r+iOzjn4)i^$}koaW#wCwA9Yk})y6ASB2wFwIbWgWHi9Gl_XgZzOiXqP5)fj6I_~bbnS7qZ<RA%m{cV7)I4X3cogkHY)KOQXX}+Bok{;>hMl9Q!(1(TW#x2Z;D-t=nk;74Bz{3(w^ei!Mf7(DU8$6^!i=aAPW3B<(;lG!ayEm_`v*u{h;H4`$Y^gi{Pqo6d|R(lsf(p-QODdh%Apjz1NPWNJj9JvIKq78BG%A{KJN@KG6}a=+tM!ar6uupq|rbWFb<Bb|rS8+eU=>mvwZlsxZTrKQ4c)(VT#{KuXc_sdy*B#Dx<%CHe=OVCxe9Xq3!%rT4)ws$);&kZN+$nnmL`Ig_?@@j^CQ;gV%hU1Vq*L2}O!r*E%LbqPs`so=HGmmNLLjh(E49jV)<osT*7_(dj7l#A_MRJL~qnf*JsAOKrtWak6UapA`6%vLVOm8?D{(89>cq(ZuJo%-z7DaRPx9>vTuXE$qJR8lGv&7ra}XThPFn;M4s9cX?VRFfb<yaSg2&Ffbuksfs0d)9eFA9;rPJ79G56-33vt|e1b?eD#!qJA-ywqmMLSwJaP5>^b?p6asVATIPDTRQ>CA=eS78qjG@;b?~)l%duKv7uF-@IuqeKcf%ty_b+?ty)ez(iVn8;4H%)bypaiutXaZ{H7aHfO-hh)LZFWz4Bg;$((UO>q?_W1F8L90Wb>jY|UJ_btFfPp-z{WwJ8Ne<!?gPUjdUTNgwXf87<VxK@a5KV1zL5&ePHNTe<s&PuyY?k+zq6%OY}+pS!Ns<TBamyl@4G6^QcdbP-LjCgMtsec(vV;g0XEFSuE2=Uhs-MQzrj%x2z?t0Qwj^{UgMTxkZS12QE$*v4qKU*YF)^G8ng--`-KaBvOQ?9o4>!>JP*)&1CGtiZ>3DoZCH14ZZB6SGNqi){4vbBF!II+fW-DSBmImyHC5C#tzQo@m59mdJgA7&YeZH!nH0UK6LQf}IhpDI$JsRHt*P|Aj8@#Eg`|r}7Z}vx9(Pcj#oL(OYrSD(5|W!%V2(wQM`P3j{>O716}RO%eKKKqVN#DT{~!4}vW^ue;R{w^fe=bcPNow%~zjoWf2c=WhwM|3MVi*>I^al$r9vBRa7(G@CB_NZ@;~0#g-@#J`%#Bh#1!Tt<OG#+0K&ySDcYjq1qd3y^xB3*E_(C@`*}#x5w^a?Gq`ZPKEA3Jz@2;>qGS8wdbp)IjKBa$<IQ+kkOwM`3_YRt;%v3$x*H@Hzh#)7mzQ1JYaNkxC-?4w!%0Gy)E9yTK><-CyvnXMYUw;0($30j(0Q817E%$Qtn~Cc5YU^rk1V=c!g?%(KlZDRt*d{h!CVydom4ZXJ$mC;)m?!|SnCAb#3y5KoTp43%<kJ-)fiiBn6~GoY-eF$Uo;`OTQ%G4Yba)|BFeKCu84$(rbRRLI_7_J@$0J-@4Pzf8}6e&97%t%qGXoP$D|*DRNVM3Je=(4HGS_b#_GtK_Z^m_^}3*qzs`X(Oc!?meclA+}mM(;CAUJyKP(lhy1B0?LtzoLs$?M_5M3*BxZmOF4Jwwtq{$i}CQ+{sarcX;1sNxkbB)<V7%2`boq7;It-vrE)8vb<)C%0M-n3B`(}1$K!Blm`SI1k9#*6bSf=N_dVmv(h!01T=y|Dax}86D)jI#cn)+6df(5*J)c4(dhGygv+lYqrFg{X!}POn_&w-o%W%-+trDk^pn7Q3VqX{(jvA<EZ-}rXo_IFV(L9>4A3z@LKvFigydizv$VVEZVV>SJ$3yeOBfL`5Yj(r{;cP?)3eRVM@a!#fV-!M+3Sakf)kfsl`wN6B8=XI^1-C@K0PXb898VdEc|VmW-L?8?I}xB3#$sAXqBYA-I^&lCgsT_ikGPP<Kv%`66<g{>JvOT$+nJOwnj6E5&~BRLPwtS#7A}5WEf}$HA-K{*u2EKDkPt2TtEIA}jjX-h78HkG88LJ2T)O#gQ@C6>IctKcbW9zo-o>{xT_0cV+5PAXIg9SrW%(Jb?K*M6b}{X9DAub*1h>mBxHO;-%#L-~a^g8en%GEdxD~<SaBGKKV=EaDix>V4MlY!d`*p0>`G2bIiY9OT*OnjIR*OI%><DsH(a7LQwOC?5s3uZ7jxs?J{PFl2?c+PU$rBoUM^>FZ#dN^}=c36Q%S`*znvkplm_JT#(nym$ESIt_;b?tvaWqM)pc*d(B~8kKG3O|_BlToW`njbNP2gr_i1dRKY0i@9>W)2ochJzAGdU8)Ty+U}t#PM__|hG`0!%Ezg^j1x87w4VHR3%CVCikw#}M+^BcjtusNcURGfXlxs8#LcLM}Wf(${9B?7aCB92P?O8hyc+a{yCPV!RcvkW%9HTZk(ux$I;usWE&D8<^=*v=~ulrQ<&fhE6QUoXH)Vk`!0B$~1QDeZL;!BX1Rga5aJy_)_Dc|G!2K@Ry{bjAxtmnjzcS(XaE6M`kvqpsuhmwCeLMmiYPvqK{oh#0!umzy!(Tn}I^Y@<4sXVYQRDn8pU)V>v|!Iw<C21(GHvD<;;si?{+lAkv5Y(1cRP#8}y$anXCg{ecK8R#^ZtPLxF%h1cCXvCHB2^UAGQq6`mE0IE&&$hRBAulo*urA$hh(083|nlR?X7Th7%QzrF&%JzwR`Lf7xTSRV;(=TaEdBm@FMj<MD>(lnNzpq+zv4kn}Z*pxJo@axpOiM}_@$EMs)rK~PfPD;E@qOWs1AB#S9Q!y70mt9M1VW(6>~X|n%59dyRJpU^9|{ULo_Pq6k7qHj`dc6zUfbe}+;FX;+Q6<pQv?8!#5h%hv7hei`N-7G++F*Jle3Y7$?LiJC`mwX*_lZHM=STf0l9!%6yGH5S<~9)ZUOX&d%hf%5Yt(_gY%*}D7G_r0j1YT>I$+Bz#jCDmKhnkqyvMdq~vCSw9Qm_+4XhkrWD6+b!l_U2J=#=-#)E8ilqIV{ovIVDA>Jj7(t(Mf!@_L^vc}1y)E)v$UACI_0-fm(5+|)*5xM4UI<vUpr+t!+3zK+;_=mSr2L9Xrp~<)S(wi4mE{xSIar>A<Ob0jgYH3Kbl5+iGJ)L*A42gF&d|dGW-7-*P0~dYJ(25Sgz${?GJ0kb+R(}|B^2%ADY}Vou!g#OJBNwDH?i-Co9CBMxXKLL?CuW$3ahR(blN+eS7gS=Ey(aJhx+g`9llLrMxHV>uHY4F8AQNIQoT(0_o1Y4_q&m5826e1=J})+Z7+W?LRByG(&3YGlQ!E3+?*f?)>#n?i~d%*A*51QUHu$S@GnkKE1+7mg)&PY<6R4T+ZdY28n0s!ob^K;zIvXAQ+vN-LGcyEEqJYu8*p4Dq|DC+C#wr4^d36@l_5*lM*2Nrg$}laI?}T2wm*9qLr%HC=c*Olmf)`U+TW}I)aEvomVCSF!1p2Y<Uuhw#BAZPRauPrKAelwyDV~^gr+?)86*mbp5podVS?z%$a;zXImmYhAf~9p2RE`}pR~BF$UlKa=LjeEKMCG049A>yDHt3`qd}1GOaZ!b43JizeNr063)D3tsbz!yDtOKXF|eMPg;zLkm9=PJrMEeS{4{5YK)@zeoz7DK)q)4zLp->Et|}{|0)5G7=IqW!&)Wu{)Y=}3?c{9f6ahjz)mkl{>|ZckW1N)AsmkJxDJ)Prz>4qVjciDE1X-9-5*wDRE3a~4IR_EXYLVv<4@n2m!6Dd1)S{;;mSf2-CL)R#sREPN+Kt6`((k{G-Y}V0-E|WzFA8e)41v~%$!vD_%Fuy5GrZ+RggDcgX*B1iZhDJ!yD0BAC41zU3osEWhmrD>UoaBMhRphG4(<AWqiMq}t?7<%#W9-AY_iC7L7kvCr9?}{eM4!J%lSm`MNUxjf>l(x_8cR0dI`skK-O%~#3Ps%I6@eB&b_<1IO)$SWLlRg$?onCJ&*{)3*}kAi#*#UG>_h#NBQyBs3b=45pSk3LX$$)ns>A*+AY|y`b6;CNQ}RLg0h{@{yaq~!V4en#ZjzA^Z|gS<Vqe;R?pCuI`&i}enPzq^jth&rm)$?5s#V7)BxtS9jKSq0G*QX!rov%)_g(J82J%S*fP#CJd1%;@dal@r#l%r9g|`CDkC#D6_=ygdv@sR%N$h19;zln)i+EiZPo7prv*hZAw(E$?}=>5C;HG4_UMpk7wZ@*b!QQ|%3)qn%wF<yH!w(BpJt>tAx(Ju3PI&?udCDx>SkF%wKvnCIVX$}%yW2e)1DuKYy#iF3J@1@FFwDS&ZWjg;-03u2euhx#fNmj+VJY;(J86Kj3OQ)M4_xOo42zn&UG4U;9RK=GH8}M^QLrA4vC5$a+c^#srCP`l_ObsDw_&jB0UvLf5M8gdV@^}3bB?7ln8Z*0l1cOmU4&n<IWP{5ykFO8{&EyaXU>>y7Ly$g%L9uFj^K?YcTo>25Ef(G$#(mjZX5JvYO(GDqj3+N^eTrP)=$TAJ`P`AWat}Ca2t~eyi)j5p|n1PK`dWT7_oHSwOMH*EyvUrlV>=Q2kc$;p{-wqckEOe`|rUVx`#<z!bzW`}VeBBd4c1v1s>NgMeJ_DrIn@*sg~EjGOHOv}fJUidXHWSTux^D^Lt)&7gPeoOP@U&O8IG$pnLypcgNHV7y%{v!LD8u-TVbs=YSZXxfBBu2;-d@luZP%>4~HM`~z8T2ZVN>Z5|Ia{S;j^SUl9PmFp~74vFr^a48HOd7@Y{SwJhew$D&`U4-O!HSoPn@~}oy%cQmrQq3@f^)wVLh<dlhJ!eRqVSUc?-2m4|K>~e;=i7u;{lrKv2GU+g`<1|ZUyoiNr7=*5&5=KqmuU+1CvduU#ue4aK8vFka#yR_|n%KsUB9pVohY-pI~@lK(Fg(xPOTLjm)yZ=YZp9^nA?Id*K;DVAnKe`J-~h!#rbZpZRUvi(Yc*?;Z;14gOb*1HoU1e@?QKmKCceW;b9s1*>y7`FpK)IE9p{6w+C_uRmpB6xB)8VhF@^2&aQnl_Q2`3ORb8=Z+54y#x}Gdw1gM%RX`1lQm?=V4T4Zxe7-*a~Hm#l{a0X;gYPex0wdByjJrTWE$OYmq9Jul;$1q5$Puy#J35&*n}{YL6mg3!99A+Qc}bY9249Om;*4nAkI|}YxwP0gpZ^=m=p(=QLSf~%C~RwfLuJG8Vk%lQ>+oTxGkMR2A*a-@}jn*Js8J5h=>!B1)b1K!O3$mUkNl9PE8j@NurPby&Qm}4lY<_EBgroYx-#!p~1D@RZ#rn2jiTbDL9vq<ok#fy)f}Ui1Q2lHt;`@u!wP?8?V$mu-e*|YX3JOuSkrF^;Cu3q^Yqa+avVN6BGb6a0ZDzI68k8xx(3o6?jg)bMiIV?yM6~1F<P@iEXOUqPx;N1;%{0l;MOF5cU^S4+vC$O5qE=^I=(Q)Ux(eh7DzlgR<Kxe($5mcPAa#IM{<wuK-{;mK7_w5cKN^535<9v~*_x@WL~b;il;~rW{7fgQv~B7s4o2rav2jg_84I?W0q-u7x!KYfV4#?@V2{A+<9Can2-3P8-q|&i+8y^WoUFc*C}Or$z$RE_Jz(15e<N@F;nU!ycPKC7{v&EJ;OiX4TW({|rwL|D%7ItxS21Wi7~O`uhgE9S?1hg~9t1H1qizCG{st5B>3=FOg9l1sJS-Rg7A>3f5k0L_LF$y|DpSBaY2V#(_c_RzofI?Aj?)C@5ed(F$T`_(iPqgyWrG!7(3y8Ucwk#WL&<S@`-&2a_VdHu_XT%5=lMKh=|tv3bn-g4Lr9%&l9LpIhe$2kl;$98##iPal5U<B}Z>4%%a|$2ktd+0jhS!v-8q8_5|uPL&Et4x9U|N+yL>;bQ3C8&0l(;knwGnlGqQMQdPsVLy}G_Lyb>@i(0g!&d|T_+jq@^QKAEJY%{WaN2hhZL6T<qL+8GBtC8LM>kO{G9O+i&cM`MuPzU?5%!QKYV`8fGz`Gn?uxCA;StaT6PiOk+7~i3U62tw!T$1!E;nu+7m2Qt_`MU$*eppjQT8K^H`6P8ba`uvt56n1+~FlaW<Pjrf?d?8)As%km>nR8%>IH>!&js~iambp^6{!wJLZ8=jw)gPn4B(3)tX=dV_C7Y54YNpdi_u$!(33_30}rDfTlI+J@*+RQcP+lWR6PT1#4*HkuBHqsMk11RqTefXw;(Xh*^o+1tJmFZ4_N;M+VfhZYoF3=rrx>B*HS$k=-o4ZidT8e2aYgZpEuiO^oY+Xpm=?7#aN`np+tU1mDmgCJPWbu9)$ma)g$;_WEf%Oc?9+tOMH^ieaAxnH#Xl`N%k%&p8CTwlh;aet`*ASn^^;CbY5>g@?sp2!K<;!a={{R;Gcd%*PS!Yflk$!xA50<$yjnr%;#B{}r)^{7WVN<-L#^1xG6nC!6OYD@d7b(q`u%Z?e~gaVRWo)|2%$2sXr24s^=2Yv7BlsI_LVmebb-wp+@J2Tp!K9|Qkfcw*PB6Y(SryT3?njrCeL3A(Q&U~7xH(8s0PY6nCj|E`+mA68Q|O5wD#wP{}lBR*Rm7$1R!A#(HwquWTLs6(UoCub{WJSl3o1{P@M@%m1AY}A12Ufc`QD;kUjxzul70*a7=ep>QS%8L0(b>7l?WKs~ULZdxSM}@gJFdsSFO613UmGCG89Uy~ye*8O=vx6%c!^@+~`a^+chpn(Ms^X}pWSNF({a6oN2#kRVgK4_O+et;%9EbLeXp{h72$YT{hAj8-6Y=Jj%@BeN>!|D3p?{VeC9l>fsiqXBauW9ZJq3z2(pY?ExIHO$>XY-P#kC$bG|Q$Qjr;H!4Wk8aLSY(&$K71mMMAOa&bQOy<(JE_$$?Ud1&fVlX?B+yj~-f}VhZO^Wbk7F0B(+t8j*^D!&Q7x<b1FpT@>Y{>TW8hy!Vic?+M{d<Q5zmqw<hmvRAlV9MSo6R0Uv3<bP<<LA7?z!8*a@r)v`;&Qs3KS#w<)M0-u%wVP9nM*T%E_T$b6@aUo_b%K)WQ*GdGce-|~x<w$K*)nEFS4A{dERPz|^G-i1p|~!S{$Kjn$4?khuZ-W)%7{}VQ?T)&msG(e&}hiCN`OjEkGA!95Jy?DOCuO2tTONhZT&K7o9>m%M5IB;Uy!I!1GNRjJ~K_H)8KpiLM{+UfE=TQ^+l&=U`;z@J85@k|1YIUxPj~vTP3&%A0+aU4$`2pE{0l^7mp3PRXConD5AjKTrwusBS@h?F!>AgMr_zXuHdB$HU+Mjf+lO2Hp4>nL=mfxF^vpnL}GTA!T|I7%fpwWG-^X9NK+PBlDeD+NC*@kDLFNypkRLUpJnRsNj!ja12h9r$)ST$nKrVTD>xDFb2n0N(^U}Queo3je&D6(TVgAq(g(d2MBG)t&n;p1kQqp<A@X@B!)%GI`Sd!8Q7li!-JsaG^4TJ{4YXx?KTmlHW>&*=sNPdCZPAV}lC?Tz5x~~e?}f&fP)I-VSu5`WP(CsS#z1%hCB}o<v&tF6hYP2yYP+Sp)hBEOuk)$^)xsM1G}LpF>YhK)Y*@{kP1(plOs&UXwZFV%g~wi{L78(f?=^GEAa!g&CJ(yY15@GUHFv#9h`e&0RHP#o_}ADQeK3<D;0~p;js!bHUW|{~JcH6BH@UIJ)9bh#_w=rXQM}m_x2*c=VWOhdClEV6L@?G6YY70Y*{EihcIxTEeR4H4bUhz~g_j$oREVVoN-y6RoU|!DWQmT)<gj<7If6o|NCPH<FmRr=Wc+wd%)ssR58XC7PLOd#8-g7Sofn*KN*}9B8aXC!m#I@fS314n2imtXwZdBExc}4P_J;^{7B(_y-*7%eAt;M_R=Bf?YzK?xal!&k5EnX@v;`x;j+sv*L;EVkzmc3xRTj4H`>9&z4zf}IG#gNN<c7vE#Pk=AeCiY=5`HNiG2-@t{|fv#XV6y4@oOpxkS~i9COsN_T-GYq^GLa;RbAe++6KA(A@nM~_MQU1+ifz9x(Kq#8UZ05UC28D(uZk*pvW+#ny(uv=PqCg`m;uGy*T%b`~{K(&KVh`ABN2^7?|}A3Z1`#7d!|2M_ysyw|wWXK`{(Q4f&#!GA1@3v4o#vc`D9;*yl8$bl42iv=ELi2Odj`$wbCq9I%$4z702(nW|XSUr9t(m%@td=IIu*g48y8dZCxi63+ZgA1x=Hl>%$3R1%;$t6XQ1|H#XCK-ZQw6{Faylkq`<27iUv+iQ6eVh<fBW^ZQ5I%X31U8o2SG5Wu#&gJ*+PtqWqbJCUw00^kVJR6P%hK*!%P{eed*fL^@pGCwrZ)$dm+K$v`PEya<jFoNtm&R|seEorI54R5lfr8$x5TMPNv4&Nh-8jPg+l8@<o81#!^B|e=r?+GN$i$d)cysRDks*ix48KeG4tv?T+E*6HFS#5kOUCG3GEVWv>j+s1E^ws0`Kzo0(cbCgPIe>Js=dDHQ>4H-E2Z3_<1BaRU5!N$@9lsl@_8NxzBq)p%)V-)%kbl-Ru!(Fp!s4&*$gtVqIpRdjiFDa$l6Qv0S;Sd;DqzfX)*Li9j(t^_osbK*oy`?@q;-gL(|WrT8Ht=2`n`y9Doh`2%jdGogKzJS_j^{3AUQT^d&Mov>&%vpgX$J?RzEU?p4Phx)KSyof5z=d-;=}F4b^B3oTfhvm741U4J>VLM_W2K^Bm7esd(+)&yBh^6Jn$w`QC+gK81Mc5d%ljIAtKy!Bt^x}_Aug?*{oXIa_%qnkt3aFZsr0&PR|&8Fs6q!a47-;Uw}7}9}f8k#QBW@v;#g|S9}nT{-QaBoS_?~}4Mw56)Hb8*!xkGHS~9wuK;O;vDTEf2dUWr~X}puai#rya4~(=T5N;78gT5BT0??eu6*k50ULPEUn`Cn=C3nnBgn752}N%Z5{3G3+M9-vr5fgy2zshtJ_ZO@iz1Q)&Sva6-sva3&ZH+XwN(w%V2%fDuM8?Jn8Hx;q8T?bPQdg?9|%MxM5jFhL>T|E7e*Gm;^dsP>jWuZb3oVyt$unl|+ff!1^H$zhMM8#T3?1H4h@GL18MK-8qzXOK59#dU+PgmS`7B%Mh!HitwB5{aVKL+m@Ngs*72vw(UhF9=M+_(lHyHv*{?U@vo?T1|Xt;(+JIgc5V9U;UWVX;On9I=(z`e?0EI<OAIBoEu$+TO`v1p!&^5N%EBzC=`+(BsY(`#k76rE=PB`@^b|Tp-Oc)aSvZ!65Cc*k<q57%3TB?fd%5TGLkk`O}UC*9EhqhXC7c}vv+wIRD5T?f=K+o|N8;m;@9W9@HR4_0+xXU*Ng9YOluzQN%H+gMV3@ejgzMuYs@a@V24JY5~j`!e9NDV(c`65+qchMYGh7&gS1+oY9VsVxp3<a{_Ti^dnyY?Y%Bv2Q90Bf$ftuAD?49nfxJK*sw~gyw7yO$Bb{%_yged%c9QOLW0>+>MvKAsVk%7hNJv+JD?LF+jB`?u0^qEkeC&JB^IO^PR1+)HIh0{=FfuLAnMkU9hAi<k@j5`~t=iwy_I!-p3cf%9G6Gkx=$9+u9x0n;^Ry1bezL%SSj3Xu>liLD(HhWV?57M5;0DRYz5^!!R0br<IQA0@-L6dyK%{{(q=&S@9gc>0J6OiK4_u}5*l&Wtm_8v2IOR}SOe0_W#04K->b^xR{gxfPRbH~vrY*#DN7EoJyv1@C=|mh9M{n>D3GLIhMhy2wKj~G78?s=3ptn@2Zo>@l1k$HKEjOvW*L$Uh2LZ*nR(bMr=6qqVfrg_Tkg$a*({TbYg&e~c`*e>_f?^Fe<Gde+HA(7v`EA}-Z=$)~aAACdG;Z%ZP;f7CarZmC^`Vpjf`r$+u4z`y*tB{~a;PFho$^~?FYa8)Vu3D}TV0}XRyjf^uqGG$y@Xhbnyg>|DU8%3%twMc2XZAXyRr_qdMm#)h-A7ivnfn{SW&kt^l+*tEzbjLoN97p-ssgq*7y`uaSRzxo9BEmZiM3=an#j@E`)YRLF10@J^gtO0iFiEfBx9y$g`}JK_C}GGOeC?s5eN3eP`+?73irUS~`I~?YBY+YfNXu*Y^KHI9~C1mUif79j<;~&1J4?rkeD|%37gB%63C|zH}LK5L-;1Ma^cLb7u2?iL>{hg&U}O4)Iga4(3dkXQTazV_JP_EZ&N*x{|Vq6S{&9+YSC%Jh;nYz75pj<;a+{q{18o?Z;Idvt=Dh>awEz*Kh?L#YQu;c}wdoT;ua}ijuoysHm+sk#T`Rv<Vi%%17Teb~u=I_bV__D82HfC61?Q`<Epvo1EAE@PZ=oY9_j^1+cJKF#?(m>)71*o*VZ7)ShiGZxCO3+pg@Q$h(9&l(mR@9axxN;HqMS1<F8=_$+7@e^SXu3YycSSojcsc0~z)=JoQ<3_xT17kIKr3t^8aLuX`!zOWx|qKw9f3F-|o^F(gb%+$WSrLSIEc@G#8=mN#Z)3zeVV?(tKc#ecwh+{JkKpjXff*mCa9znx#U;&HY0;m^>{|KQ7<j;!mLi?iMf1bff)jj`ZXC=G<trtzm;^K!w%Dd5o5ZVT8w_#3>U&5;vptB2JpTO{_5&L{x>|_rv#gW>cHa~4|j{kw(LZ{f4#F{d*SB1_@V6B}k(NUnsqJFm-!=YQ=%vV+o@_Effa1zCP+p%M#RnmMR(0G*Gd2%05J)DK%H$kUdibPQ85Zq{Zo-vbiiCU>-(WOA>B?9b76ljj!E40_GZE+OWrFij)1uA}r9wN`Ojdu_mVc^=uJ~}4yKLcr{z799nAy{(kXuD`>OgMW>Y1u(kPWTiGk|o2`pjl*r-C@Z{7or9~xFC9+lCU_6TMj;gQ^FSOOTrz2O*utB#7A1&#^M}I7YjR62AiVWJwZKL00)DyVE<8;7EO3-jQbOnu#J*fchmTyNV)bxNAj2q7G|!v@b#hb#V7n33tzw`6pJ#w5qP+-&~PM;Gk+{aI2=so%hJYK3kP?{x;%rdLKH6X1iIshB?F%oS5FpL7tX+7DVx?bre&X46!^9c(I@Jd@Kk7t5m&?5-M98A(fFw#*F)PP*r*oLWhkc^#nNye5j|XC>MO@%iA=jw3#$MUb~%=jc=kqZg!6!Ngha3mDoq5x?SMtldHsu!w}b-B2oD4Bv167AfH~|ol5A9L8FiYVah0rt$_i_^$FhaEsiJ+23`foLk;+kqjPaluhbB3D#W>v@-j$<_bH*NtQdW5QFBbViU48MBd;Y|RgPSSoS`<9u5|+gQ%efdwmD>mf(O9md5I2j<X5capr7qL8t|%eq$$=YcX(?_k6gJ)9ap6QFDv$CUUurMP*>FB3iK8@pJ)9^2MfWPf=AP)HDr!RW3%;1%tO{!<;82vGlrO%Dqcxvw_CM)M+F4u7OjuGb?MJ7<8$J@tuwdQsbM_D4e$j?4Fi8c~R*j-j6{uUZ1H$kaJ9{!b*vjRj4>h<fmj(0!oL=Szi+h^KHW=}x@m+Q$?F&n@*7>wK2ka1mId1ErgwedTaa5EU*aTcy*_zVTFujbEFFF)twFPLfJ>VpRx)0HqHl?sh(jcJZurWSZ;xFnYaB}3s^50Un5vb$F(nBqdSM#T=pM+vG+Aqmpzih{8LSJUAf<kHsrPbttA<4@xvshFIbQ_$7259snvmUc8SH<!2?_uInQ;}Cwu*Ej)C5h%eQvaJW<3=34ZV6X{_%l%8DlOxwkbc{P$arP(eO4Q|_!X$1VmVCvhOttv=tbacG*d%0y#usRrYm_LqUmT4Dsl6sF-B765<aprU1FKI(R%HF0{0V(4SzUt=NF{0Ou3ORu)8#3(Sg@=hX3UKL5*?vTPHx&#sME|U_E@EgQUR(w~KS4zlVO!534T^wuCwoC+>$?9~QZW`H<ebV{K|dMW;CDk0y|)H?UG|$C9!!yaX(U%msR&B9AAzDj2d2g8fe?=rxmth<YTRa2A?@$+n3O+}&$EzPmf%3nUO5ryT)TxG>hpt%|UX(S)S6MK019vElxgSi;;VV_RD0_TLG4yX!8T=KqEAB|6i7LyYc=)jv*P(zNO^Dg4FnI}!7AM<>hyLg-zl_axVB)lCu1l3lmzSW0q!)yc~lqP{S&OnuXF1!3MBO>p3hM({MBN;1!1Q35Aw)ehhkK?&Tr?5hv?opzxLBt*Bq%miS=uE27x>l{)(GDJN(;i@0KTDdgIb?a1o;7&y2ZoHuR?GPp<Ev|QV%Dt8B5-PnElo~Gfg&S2Q+Ay{>>_Tl2U@m+&?P7=Di{f7-F$xRt=7S@!)~C{gUKn#kcOfm%j=`ZYI4Mz#_`=if%ZuM!xI8bRbC3ef_$=w^qOIdNo)pQYAi2}E)69W%ew0_$Goz8z0p?WVKp>r{<sx0TI*iy=piv1}BR#mS!jKt|kgWmFMeTQqH%hK0^FOC39klJ)e{5yv<w)Q?z4Z&~@sH~X*4#U;M}xF<MbQ95&MA&J7U&&@7t10&F;10Ojg%ITn1kqM{aer4w#=tzn6nT|8Jl~~sxIDjVtKyelqzG*h7KUIt^QJeksS<MkucMyTBLDV=h$)HgmY5wC_u_dBKSK+#(C+(*waA%s=%2PR&(!Ao7`oGs_*PC>vuTk?T!2m>PXJL=wgBC4nfk`QajYbDl?znu4gQCnZ*sbNL=@`O>^uL8Zy2x2u2)KX=`m-;*?}Ms*}*D`<w)YJku|+v4CQ2wLs6ipm)OzhXv8OlQ%#N!Jx<{Tp63IZkPDM<}p#dz`bIL=jnQ#IilJ_ozm+>2jIGv72!~bZ?j77pfBIeAT|>G673$!;Be42awZP*q0IiQYyJoj$^TCno3n$9mQu=fO!k2O;4=&f*rm)^fU-h@9(`1MFzjWVK*G4)A7Sq9@FVIatVFI^fUP(s3L@I%gMz+aGA51NjHrofYPkq>rIB~loG9}p7-6&w=~iB*H-%Mx{%(=6G-wCd<Wb5D6yH<!vkeExE&0+C*LIutH}(*<tg|2CER0u~ckeisqzk5P8Hrj%-pMhbQGGeCY?I*vP0T?Ubsgkt4QODWl$&gU&PY6F&e{z^&F)Y?DL)dyhjKMMaqHi?a%iosx^rT)ws&yie`8NRjt5P#-0FXAMOeg*8PalcY!MMs)`-pN2KFB#dpk3zolI-9bX~eI6qX>nQu#3(en8nM^&utc?yUV#L{Hu>f!j1@dC@K-wb3NbuJfNsJ_F-}U7-%Wpi$XDIwGUKFF*Pf36Z$+ZX236y6|(|WNyKG0(4F)trhtg%UV=LZ!6#BieV5=1kt;qfvbybe}LOym6ZLP+>1NQ$1c0cC0C8XX~3OMS7!)#G-l$h5V{3zsV-e+E&-Ki1cnqW7o?~gV2EAhK7zt7aVzuw^M02%1La#T-UwFzOLqwv)7ze<3drOC2ppnN`r?2uv3<RO_l|p+g(T7Svg`_!TK&lG*R8WT$6f{<2^Nf|7Xb?(xRW+;pE>hfI??X4fbcF`pwCCGV!L38#l-4*rz=wJs7hq-lYBQY%7i~VNUnI`J<5YRD7#9<vSSe&E*U9E9|qZZbxdK5kU!U@V`spVtdgRcRZ^XYMlqLNNAm6(gM4GpdGbyD-2<Z?2=CA(4QSN~?C~AAo1-{%{90ma4{FQ*PL3B{8Jb|Uv&aLYpiG3CY24Zg8Id|wV$YV8L{;-Jt)e^i|2r<*^ywf>SK5Z~7Vf7#1cHN)VDrB#wF8x^PB5%M0qFE1pq|(6(D_VOjWnRo5Jqtem>&FoeO@8$Lmfw6P~=EMBNQwoAJQa|HX*|Rwt04}$u(zSMK`uKKeb-Yl|hfxr!w}?T=meC>;UJuy!LgY)3xTRg3p>maeYW5vXFJvm3;TEcMzW#Lye+wNoYEMmhd(}W1$gl%$-O;Y}i(k6}8>9B6I_7&fu_rHC8{p05Nx=3^<Of?ALy;8s*dBnYv<HoisEn-uZ9o8Wi6~@Se&Vu!M6O)H~DcX8@XvU?W?zcOJ)|M5Tp(hf&_?aXLLGZ2N?vqY}05{Efm^TbNpVx&iKKz<ZVWlqjh+Ess1i<@M6kygbW-m^)6ly7OykJM}4U&{X^L)1hhZq6aS35vs>-OOD05am=YTJL-ZmEqs8SI1T-@?GH=$U@OXBFrIaTHPHYTx>E4f$Bzz!0#8X=Iw_Gw`>6+sKH+UqJb=(81^~<R9Q|4AAG%F9_k|1-qwp{D;>tKc3mCv@-zsoSYp|YN_KYnoT^*WfFiI3ojaOGLcBi$tTPI7L;%0(XBY?#iF_qMnR_pm_`cz~MIyQiUa=SHfMEwAs;(4^3v%o&`lj1|HtatyxuCUJ!IRnrl8~j@bP~A^z_6?12%8#?ag?#BsW*0JOAGpeF*2y<^UI5~ks5r~^(F$UmZ1`kcdO~n}Un)K_cyHauGym&oGFcZM$0xXNZ^+Z(D)W*ZM`Qp0O}T|hS<;mx=Z^cUxrNna-V8WBL`bn-N(WohhR~CSs_cvkgqKH2W0}d=*5`Q=5oQiPpeWoK3dUf|y#t4HnmFT~gb)d`qoM*Kxg;)p@N}nunoqN#n1U-gI%n{Jb$G1bB;ctJc}jDw-WJ^L0PIrm9Woa;;$PAi&b+<7R#Xpl#)mw+o*}z7=)$#AS02bHgjp{=SJXqNs0!>yq!S$xiPGe&z7^F>|4_meDx!jE*`nyy;Q%C{_+Ps0piwb4jo?*L4->0ep2Q9Hmx#c%p@Zn@C?~zwH~E-E<>?Y{dPU#FZe%6gOrkOIXt*)?f9MWWiH8^Brij2>CSS`+5hm-U+TlX@Q*yQ=M~0#Y+%^dPs+E;D>1Q82#s7~uHBM)9wa-xFU}td6z$jquP!8YTk*{n=w&Si9h-KSN#jNWuiHXzR>cY#>!8kk}k{+8Zinea7Ak@?9>aYxmJ8}lnfp?`b<x9V)o3?y{aT)0L<?&P&x44}&wy2SaghdaUf*476=S9$vc}%~Y$=f=dw12YM4f2vE^YRLhkWQx<O-xuwzqY|iu?(!9o$NK10qRYGF>brxSY8*zc5-(L<=?UgHj{9uajSvKDw?yCZ6>#Cl5n`5zDD&lqEx&xKsKt}f!<0!(AI!0Op`#gN;Uf;()iGokAo|HGzl>0S_a$LLku<~j>Bka;Yov(E&?&|EZmpGAzBuPn5=GQEj4s&zm>_d71-MzF}RSrQ+2AvtBT^3M#Hl*Dk!aQuw7PD?y0FB=51%0h~xCG_5}=>h;_E+8t0DhQTW5-M&FB^-2$<`dw=io<fxAQ8@<B;{}IJRFt0+9131S4+&`xtOH#xV1+Lm-%B(V2ksJk!qpPf`S?AO&?NF*a<!<Cs&JSEWJnv4JK+tTSKh&w@?&0MFkDtJn%DsO4qD#fz47kE{-!#++CV?2JP(=E()2nQ;O+=8cK$^6hnox}cL~#I4SbYl`hm{QsRTP#|czg2BIaabNkY8gHXzrT6=QX(^N}SZaPupUxWCemPR=;wRK+JyOk=HgmTEfNCglyFm-ThlWk^M(nt&d`MC|HMN8cvAekpY-Bf%Kc!1C18`QBN(O1*5V*%JH*Pc;bW6L`;>T4^eRWE<UZi7|xk0Rr~1z6B5+|MGGVw<X|RVr@IP3?<8`bpTv!tUd+e>TtNg{Z*%8Wzc%XS!+5{Yg<g{e59SFaK4$O&68xo{nn(0-Lu4PC-i2^kxUJvOQJ5)-MG5%a_Vn~B@Pp8*L81gBwK5Lo3#^$@$^YZW@z*#LVe)yodL~_`>kFv9G}Pis%*F^kJp{P>nOaqhRdFn(?DjHitCgM&d?XsnOlWTLIjsE9M}zhdgY}-vY{Dl6Vs=N#5ekJ$sZ0M5up3U2a89f0vRA?MG^_dP`5T@kG_t6|@G|iB#4mz(Zo;McWSh0hFFbe@+P^FGN>CMXq8Tv4cPbT9aL)d6UfT9*R`=n0`{W_nb!exX8pN{MCp`^htit7y7ffA=hQQ-TNXaz)%w&-)%c&Mxjc_2Q0Nw1#1wN{2T%_UaOgye{Nldy$4fasQhh}oe9U7zyR1*VTH<l^Iz_wfsFEaWH>;5p_DNAr?7psd5{8FViQQ`Az4HO#jwS{cmxya)tV`xDfM^9UW*pihk7ij%DMB!(v<B!MiOJE_4p+&M#SBgZclc%RXaP3mFWqWjlQ4nXSl}QziJxkD?yYb=)d2PUg%$HOHOE}FFAFsH81&hXzn}fj$t4}Ymx(;9Oolp_W2Ls6vXY}jy@+g*nX$OoYl@mnGYPgZg`yiNq6e8SbM9N2+aeu&&?+$FJh=5`=Ir4_`WcqsgA*Tch-ZgDIqPrka0@Xh0b-wgTX$iW3tp3pK8o$ydc_N09zH@@95o>^3u|Y$`*c_D7c4g1+X3<YaA_98fD&+}a8Wg{>?gW`{A!IG2=7L-p2RF`4`7$ccEf&S^yvjfnW-4Gde*L}<M1ps^ChGz#8D&|yXNLOg=OMB<z&DTzNqu%4@kC0(i-34>5cq``Az7IThgfr3qWIM(`3E%6Yz`}<&B{0x^=O{F;N3)!oa=2OK>^vz98EbxX2V-N#HU!kj#ju`D4-;Hvq5tMMN0o?m2!LfCb%?OWga|J2e`Qe<OOKWVZcIM6Q<Abig*WtMf)1I>+a+X#=&xx+lk;-@S(IrNwFxE7jE8<Eu#Nm(VtusJ6vp~v*9Nv3rL>v>FYLofn@##%4nF3fV3?T>wal__o3?Ow#dTJ3c$JG{tT<_i+tCgm>ux&Yt2r>yy=mtb9!(I;0-;H!@#u0(1jJdl~ZkT3n$?zA{&ijy)v^8YVsEwLcq(6g@`?jS!a#x{m}}dy8!U4*2{=|*K~O`dFLW;x-7KftW9gI?LUZ=I5U3+GSd34=x%qHS;VGe7me0yge(;H#p!Jo^|xebJN$v^cHZYZZcn_c(LU?TKNN8GUjpACYnYUVe!D%=*<-E7o9_1yat~_q$joGxaIep#foN|iQtYxNPB_VwS-)Z$)rRM-3g=YHCYb?aoTJA;l0;GC#d6^K8j^DTOLDw114ZwcbqJcdUgI?+HIx<kgppBfX{`;Pd<YoU+|)|hZu8^gOz*p1o*M3@S1@bVX`;_deAK6lY(;p7l{P3VyC;)xu8Pb%pM*jFQV0rylNth#=~eXg9(tv=B2I&O{gEexbir)n`-c9!9&MJi0Eyh9!|9;WQUkl>31J{-+cuy8Ewfp5i^xhGu-k(#<J$~Vr-KkFfX9AuHR%;#5G`?M1#`}BwDKK)ZChLZAGf+sw-ZmZmrk{O;D8wWzxwe~IJ#!56FN-}Oj8H^X9rJCXba~5f{lcouPn&F;o=H;h8V{f1in<il;`U_!@ngpbF36Ju${VX#&&ECXlE@gyn^^`?b=B&fX-%&MH0^(g#*=1&7l9y<0ToQEzryF69y6xsRBTei*`tbAP{c~08zchT6asVfM`4WX$|;NX9$pcvkl@Ap3HIbWuyd3*wsH;C4{DgO&VuM2(@jCovRk-lgCsSprYA9T2gUyXc7)_@0U6gbf-9(FEK2y)b;Q0Ua3#f83V$5R^L%Lz;)|Ye0nQhz<K@mU@Dha2`H65DjS?;7o{u!yQ?n&>xn;DO+d`aFZ>L=mPP^ad8IIXFAD^=!g-cC-nN!Na}yc#<=Ltz1uo|}uJr-}viJEStT+kWfp$pqOtJi3QR}W~;T-OzzuT)0UD)k%`e+jQkv+{X8i!}n+=9aEmNp>JvP&9lnWyErWdZL*)08fi-l`Tfu{9;wLD%RJ=P77nGl82FYj{rw$;;g1CF?-KC<<V}oCOJSlztw&26-?oI6l5lLpMDD*mUtW>+@8XVvCyo2H2Ul>Z}5*S+dJfbz1im>8!!E?$oSbZVa;c7=A|>a!w5)LIFPDBAqn5mV9+ElyMSTtLF$?3dv&g=rxFZ{eRCF5t&B@M>(Mv`!yl_e}ubXj`>gT;(1*v`wC_M`^%>6RkUsMgd>xhhD5AT<8GjgjP<~E%>N!BvObrrMLSEq6jpWb^BFkVgTTOyTfUsuv*hY*eHa$G6_+G0A<fin;m)NGhu)=wX2&cq3A>1UmINK6$g=ud$ZZSNbd-YkIWREji~Nn!>`f$(!)_tWUqXSzXsjEE08Q$GFPr06+l1qJPlrkXYQM~7xAdUKU(R=3J6zN{D9-fnr7I;279u+_1+$`oZnswaEzPTwqGCao-y+~cPlyqyS3bb2tV@<66#GVgC!x{aOft$pNrmIox&h_Av2+C~{<1e?j7%Qw0ZlTJQyiEzP*fZ@Ww3F397o3B7m{9{*@R;2`IZu>%2CEwN_oi;dr@R4y8tT|N~(Fv-u;zr-I9_9Y;P>|RlTX|1HwHzvY<JXD$PLQP%k_eI);;#WWh+9$yyQ8l$+ZI>CcE`*EL@3v4J#Z;_BE$C83cU8UL|9I_|}=3ETtlpij~~pCUI_#i-pRj%(TSe54iD1G1v5fSCjd#4m;`q-BaR!w?tJh{9KVB2oi}&<Qs9-Yws=(o#OckW6nwu&&Ass=@?q97GF4G;9?Ba&ADAOt=zLfsoeWv01vOU5MUD1Zb#m2m;S9mAQk7K83!jUb>_U@njA8Q~b*fX1V0JsbkKzxzugC-&k)0QA|aotVV2rkw02I0CARVW><ji+$R(M>hZDsGepO(MkKVG?l>}u9G=J9g*8P8V3So2TDzb>(`{m$b*^W1Oy96zzW2cjmS&LxeaBtn5>#q{`z9?qsgu_U#B;c~1saQEk|9Tej5iZ-wf<ba>PfN5+ZnklXt`i&A{yf>hc5u=dQAP9p<iRoLCwp+KoyD0OaQ#*e{&O+MLxqGqAsW(K=PotpuRrj4^G*;sgus+<I`?kFc51~1m3wCr5&+wpa9l0$RB5dkQ`r+VyvOlPPXoV^g)|r@>y@xvm-SjMj+C$QMAt2$X_~30auYa=B;A;o~i3OJ3~sw-Rbjru}XF5N4co^lnf{Xa+cXN$VJ>5XmTs}xu2-qb5tNHF#)_)1`t}N{0QRCuF=gkr#RQ@uVz1>Z-&7Ue@NBZ{$B!HW+hbYbm$i3i`PM}SLzElh{md%^7;EI7kscV`}jLD0A+HNag|{hn<Byn+Jh^E`7EAP{m}+Op~#EGAZmxV%9TyM)z^INAgFy0Ku*oVF_huv2Ic=W=4Dqx!C4E3^=aK}N{&|Vk)D>nTJ@v|phGGkUTlgoE`?vrK?M!4;@}G_NM4Pmm!a{$+n{;nkcJOLY0SM~EoBX5x)wMD(baa@hpZ)k59<vkST^E1eymzS_3IpEO65AnNEaSpN9Ozv1-S1?h&7`<94-<la?Wlx^CnC2nO*97kdR=0L>oPO;Re2`opYJ1WbtqgW}fyFPRwc2Z-C72?W(5%B}tt$6`e@IyfWy~Rrtc(?#!@T^G#Bsv%OE0M>=iAck=knA}ZTeC*>unv?F>kANF~?(oOJLTUQ9;4t<1L+uF4asyvC+4!VE#(~#QA4^6bcwGFQ*;65iv%PKa$NpzvRcXJWl1cwjhB@k_vB5~#NlrScH*v6~6nV}}lguXN_NIE3O8NWrg&*%mDI7sn=8Qd|?7=9{d*)Ub2ZWl1ba;n~;SaDKKkdiRI7Spb(eZiqIX!cAsi`k{iuwoH-#Vn9_Exk@2SipI-ju@YS6@@!xXSmsWR6A{f2JIdc_!INV#E*3!HF*=uG@G+AA@eht2AB-pbruI)2Xq@RQ;U1CD6xK#ax~*uyHmAm%T3^}woYG~{fff~)X`0jWL(|-YCd#KU^SXN#!CUo9ING+_AtT^mXf{o!t~$pOJk^94K?|i4H_zOB5iQOQgXbU#0&s92LnTU!76wyD9>bUCLB)dLe#mLfDWAk;OMKED_KDLH9s8ZzSQnM4A{Ltjza+^=$3`%@5hBYPZBjWW2-WoNxIW;4nz&K(b^EC)Wwrd-crJ^n<>wo5jkzy;fMp<!$u%P^1*9Gz<Lxa54EY?;4l${b}E@>WJwFL=K7Q|f|w?2(GGhZ7vQ@)64e>apM<~^Nmz-IU0LIk^9FPkn(S0{zZVS?S9gj_So2^>!Wpvfms3ZFzE#k%wDU^)^U){N)mJ_DWcP%fbi90`zUUctY;eE99Vt)rhfBp7Pf^JXMBYf~-P!#0GzxwAkv&f2%Rd78OF!^55%Zg^iJ5=mXoz53Jww$>P=GzhLsX7Njs9u@8`(z?{BCKWzcNN`nhfC{$_GX{E(5mCyJ}(#W#$SVksC6*a1su#sUxB```=nbrlBp!^)bvAQ`Kpv>GW0>tQEWoCtQ*?Q7B`Vuh%<0utN0QG>J;VAQLWsFZZZEjwK!C(qOvFzEVE+o_HtI8aZmoa=R?;8p*lQ6<V_6Sw}kIpTO+Hhpc*a5II(btSh;`MZAm>V4OCr<$rfWR0P@5xTa&(Sz5$O%=0o^v-a;iK=xH0RqYGvH~Y&(`ERFCu3&@Glz4%Qi#GxQYyRTNLktpTkm~f3$es=Z;SfPrB>?t8D;vUF3qELqpY1I)tzpdy^k$C>V9f6xRsAr*i;G?|+7h{;>yWdoE6Fec`=dAp-SpPi9;W;dK}LV80sOr89z1pAC8zG0N73e_P5_q}zeeMC_7PFIz{GZF&j34@K#W$h>+igHX-QS798)y7YyrvFIjWP3Cj9P=mT&|nA}coKPvHi6@HvDZA_^5M%(3s&yfh6T<X8Cw*|C|T_tO>Ef^@#`shwmMQ1T`G32>4_j0srx+*JpsL<3f3&Hbv7qb52@vEafLcqmqinNzaPC^Q_$27%Q&;;t{J^g6T_lMZQb5yTb;LjFiFo1tGV?xQS&WGE;Qz=7Rh@eA8KjR9}qggjXl;aUwd9GZSv68WF#9^&L<@?GqH2=8QbZ6T~07p(Lg&RVjj@D17(gLu69%;gNa>^2IA|EZ>bvcVmkRv&n46b!mwUmwU%O^oA@BCBy_>ogl&c_C5?*@^)bzdRs-&XM2UcVVZ51>ABdW;-<<IV=9d!tRk+FgTy-vGgBlf)M~Ml5rr0alwJfT4$nZZd43ogcKHRBv@d#SJeQKPe3ktf~<_NrMK5$LEc6h1-<i0AT8#+V|=KB?fNc+L$7cnbS{#6FzIm87IiqdS2%GLo;Z~3*%u<xW@25HID8_dv^$*_team-ikD!tb{l3xxe5x|lCmyfio$Q>rhELgvCs@H9U`3zOW)#V*hfV!*#cDXr=t3p)2oyIa+VudvjX9v5U6EpWbBu)nPgr{UK(XVX_mZ_JfmEp3li)<5w|4{y#KaODqb7zXVK&F99eT&3qaf_nMtx*SVXh{zC46u^*sR}oXgPpEy^@z9dftg39KbgqD<}FIi?1VsE5S>cIp5^LI(hb{tmcnB$w+)z^99<3kg}mAO+AQN5y<{E?L2L{mLBcHxBRA{s0<6&<iIJuebpKRj!X02SRMvKp31pWWhYNxEEqeD|a&FhS&yv0RSkfU<R)Mw*ayL@4BF~<-&YxvN;<Y4fjmxEwm5#*FrKag3(b9oZf75MuV}-59q+jW8X6T8E%VV6ZaYl<$_ym?JleHpPMtd1v@(Ob|}EgEUPsD0K3P%PrjG8k%W);k<irtif9|znIJg3(r2qa+owpiu1(r*my?51n48=ooD{0*@EWNYCwx?URkk^yG;O3kMSsjORv01QC~{Ern?a2v%HgzJhz7FDNukF#b#&TqODzKckXv#FY1y0&_O2S0Ewzgx$P0PMQ`jA%a@~*hYbdr_Xdl|V4W$-~r9Ku*gs$hc^xQ*SFyUXem?M_eoLLT6PQ%w1mM}W>%Tr!KJv6pLB7&-zm@emjzi?k5#2F0ECNd8r63Ha*QB~Mu&7%^OT*Q5ZH9{k`k4_2_vAFh{aL~qSH=79y!?HfZ$}GpStQOrw$u4H>x^^ENz*uj88$B$Yr6=3Uvf}I&k+}wlrN^`-&mvD#+u@kFp46#}FM3J7^*0P_ZVb;8ms1r%*CanB8_?eA0?t~bl}e?;Y@F=OmSKE_tFLrBTFS>53Ma0*8>(u0ON^07B5zdFCrn$1z7n+*Qm(ZqMHAPcb<dE6v%_i~a^+N6aU|9WJu*GRc)pD=4?KrYCM{~`2-Vus8*|2i`5s4?=$2$NJ`_KIQCy_JoCrw65zouO-#OjW5u!d_mxW{>=%F+fZhJg#5AwKe8_Qo8(yQ5UaAbqJsWo-67p@jwe#QggJ|%;}HWD_Ks0y8%G05ie^heHXv0PhiCIk~^ZkfzxgJIA<jlczc2CAM)QJwA1Rj%BTMsEJkh?FMR?M4$dwH9SmA!X29bckILhG7@9nphoix_hU}fBgAl=1OwtH5EP)^k>4jG1mAzf26k?eNT?Z%aT(Vxn2uf9y=_fb9BE?q_tA|7}}@XQXcxG_!R0<7)6V3sMI*hsR00^KmZ^f5QxO_a5N^-<Rx_<R3Qfs%1=azWTsJ(7#U<}iUb^B#u!7uU;qf401joA)Jslbzut0Os3(PzH~WoDni5_SiCN!3NI_0<eLh8&cF+h(=FPwZE<vVxlAMdl2vmNjGfgY>8N5qvJ(}a5KI}5jFuW@Cnsx88V(2$x5e{xlL*QZ2L@x0*%QoZPP?r4Fw@exTP<3;nk6L3<Zp#IYXL1gwX5~xTS;s#~R*^<-jl*L%U5gB$ID6}n6is#IPn>IH?PIwS+;xpndyjd)YIyH!0wPf!z4%UN`Z!|#f*c+7SJtopf2nnqCQlE@TYTe%dm_hK$(UDLMmM%HL*AZ^?J1H-*#<|>xP^_1mWmxvBb#!9_;ag7dP^j1pWX#<ZpKiC4XS@o2sTJim!BN~4KN}SaHmRB4sx1QDapLy?w$?TD+MqdXVyXENqD|rN38rK1k|r&5f}<AU!<$9r^Xs_)`tG0y5#XLO)-I@E&^8c({djG03r8y|ChJ#UQ#jg<Yk~MfCHmXn=EGmI$8<OS_H4Sum(1?X0;bIoGdyL<(9gvH5me7X#qe<>XEXK12Cuk=APM)1)*^eWTxOG*NE#rg1<L~d7ltkVxF;0i<0uaUO-Q*iOMSuZX%;48`C|5z&Y7_)g)s4NR=nY%L-v_gkmqlSJnr}wAqUtdkd6EL{Y(Wx?I|FzFe_c?a|I>R6?!^A|-{JjgcIgaRgw^K_1npi%CbKsICiBYN}MZbui9B*eX<0AQ?D}I^s`;bT^g=zr<!xGMsUf!wzbNK<<^WzBpC72}G2-*2Q1I2*N!MOP16w3s$4>b-Y)00(~OBnm0qz5B(z<;zS-Afmu@z^<6Dz)?W+MyWjOiI9rGN6#eFJbJ<gHv2dn}tod-7ueu+db#|GU&*g+^)k;`<P|;;EWF7eym7Vm*=rZlvsytgZC+1y7?SS#1+<~`jYrRYMic6-#lDIbu=p*nI)XjIoMT%LM;&wb_{+B$LWpP<R(L^YxWPX*-5IiUW_P%i%+_24os?b6FO5m#~$Bu0Q*Pet&Ffp%6Q;hpTG`e(OB%!>lXZx~_+tr#&DP|ilB*J2ugX^*lE2bC913wSHzM2CmV4X$2*-yLUMRtfjTgFWj@6b}8hTg@S|A?}So)GBgc1ts(B*vkDbz=?H`S$>A!0Ro_S8{Ds0(1DVktZRL5;(o~8_(+%y;8)r(>9Kvb;|pa6nD)zGFCjvuJ%A3J}_!MP+E&clc88EiO*w^^R`-9SQJacc2w?4(0D?T#5U0%cR-nT^Sq0q1F`JyJ!|^LDC~e=u^}cP?mc&9E&@g@pTDLoD?jGb;2t|~3w<h=A4f`OfN^#fGDVF_3pqw;WBPbmKA{lTGC7OtamU?Id5?-L6{?pfCgcGX1wkp(f2o?P_b%E+m6Cr#`%X(GD<M12&J71&<q=8p*jEqVjToO&EijbNGG-d9amqLU_<k1IE7(}KH1;gidcno%|2pQw))<!<Jcz1c+Ezghv8~>yIIS~2cgcpbV0}Fh65shDA|EekeK*jflSIK;#5{yQ{UBfAG-N;}=gvpuyJD>#Gx|yHu5O6dT8-9NMZ34xdT*pf(FlT=PlE4OL{uXZ-5y2)o8jvkR2-E9wlR}ZhQSFF(|$k2mw}HNeS2wq^-7PFVNE6DY-k{RAYJauu2Mj$Jc+qRD=WgRE&JnT5bLipb>tcdO3`!E^L+K$V5hlu=9-{cJ5;;jX};>?{iqZP`lG<%?2@$By3>35E52Y>$Pm!p>URouxTNKN{2#1Ga>zN$;@`q=Q%)vt7sBnyNnjTQb_Yx-eisKDZZZ@WjX%t5*bkF010cuJ>K4YJ=jg_dhAODA_94Sc4EA{HwTlE4Hws%0$MT+CZN{z3p#akeAviehdVvkH7E_uTpzA-=1vz?lkH?`i@uFiK|DoCf|M^!}3Adk&JTsI-_8Oqa!EguunS$JE$9ZRj5+d4e%qvvPDWrJeFh>=E78qpd#*;;*h`FsixS%UtQ<RquYBtw0M&g-@jGj|q3EpdL^kEvwh+BfTXWN<%U0*%dW?i_NDk4DsbIQ1Y+FEck0_McOaS34wFCqUIXTc;n4t-9%!T?;R64a`|)ij91{pm6$G%5iVOKZ)P)BhOztZW>$lYmAB5KtdJT?tf0lu3KgC^e!l<ZfY!N6Bn0vdP!8nYi{Z`^E+We!&`@yBL&l+8o~5y>99p68lisQGKb$hX%fvM7nE9|A!A-5++O0%mm!(g$GqVp^UZiYJcM$+-k{;+f(8Ne`zx!Xp8#jhR~x~?-I(IkymiZBh<nMZ0kU4%&8r0HMn8U4wFWmici*_a*F%WX@tDf2YW}q&4S=NDqGjUPOpyaT;oMe{Wy~h2n67?XB*}7>u(p8)T8xI5f#ux0)ysdYcSa7W6z^?M#w!oTca0C+KEwoNo#TZfy30`J@_Uf(=RCKILG@=*4Ctvj>mmao)oGVHIJN^JpI#4kjBM@pa2DtI)|_82J}UZrEnxdXbq1dlIKn{?t_SbAn$o)9Bv1E$8!1{jsEoErM2B*7>Q}(xmYz@@E^oJYOu3uqB)jV1CV;Nxv`P(DxiuI2zsRvJcrv*63js|*Y<?Z#VyL6t?)d?!Pu}g<ElQcys~D<%g>(}AOyNboCwBbHaL|J3;iR<KxR8MPB&qrk%D~s83Ry$(aWB{k`zN!{cS%JUwW1PTf?XB`9FDBl-FRi?v$jfyRlj@+wGC<(C1<}m^ktkIwm1%ZQZ+T7q7E4`i70(rVM0K!$vIpg!D{VE8aWbXbXBS0f#42+bKlgqtN^&HAHm~tQEdM0Zx}B*quflcD}^z^hcsnPNl|2NXNTCSCu%0|0uvkK!!SPUReg+9WwR$aI^_)ld>1laWvtmsN#BgzXi%=j<~n~XOHF3R`+!Li5{AI1oZ9f6J|dA933q+d3#hdDwF^XBA2&kZ|TJvdiLWYQyi=zs@*$QdT?V&hNv)Lv_zpRe7z3m>-6c1Ve9T0WnkE(@!Tm8RB?=zJg*;!@g*bxNYJIn%ORC!qf1e=)>jMHbAAx^iqfSU)a<oS-p&ZJtu+_rbuBoud%`J7{x|ii48qtf`QBMJ(=G>`srOf;z!&%Sc&icfNIPIeg-_HCvFNMrp1a_XqY}Hz=955!sZ{kEBc+ClE9&x$5iJohybciN!_rF6o&_&K65@mMVs4uj?rQi$TmE;K@fTZ>i?#1j2ZDX2>|NiwUHbl$V$;hWzD(7Z)k!!0y(!z|sC0|xt>V~2x}}qd7azh&98AGzQ}!!~=8_rD%?FLJNIrjZAZ0X3=&v}3rHGL&d@h1kvvjUt%J+#o&>m4UaF@V8Aa%7S;kj#x*|p2kSnZkMAJe%n)SvOJh<^sdsIB%*YI`UVq!7@B7g%|1$$K|r_?=u&TcIJ#pz*yfC7<7qGV_a|oh`f32G(d(6qGA3$*T;cD_Kl(NQk-qe&)YHxZ9<&zpSw3tbP{L=e?ZjhGfY6Is3)eLomXUMWFP2ax#*=cb_!6c*k6LPDrZMYRllrgbl6qQgay(;=6wLEgAaYcN^o7OKp8c$nAchqk%b@^Xe|<N{-TEJ^Jzsl~~=ZsZ9ZMwa{q@TF1`5CbvIJ>8VqFo^+ZMDR^9ExSzVZs}6+(!Yt;rOaK~(M-?rGWQwnv!VQViyW5%MR`l51q^K=zuemu$o|O^wMq8I-fE7`cDL+n?X=;N=(e3wIUvnKe43ag;?Cxr{d5qdZoLJE1bbZanRw3;QpV;X2K^Cwr(e)!<dSgg3?S8G?$$}LRP5<_mrX9n#Phu31xAv_-`KsBzz!%OnGOFR+>Xn8G$s*!=LLm_&AZ3kqm<~S}D1+PQ&)Kc*g*S`Ty_B3}>a{W0_y<|1L!(qDi|_VBMDtWH%P918No-Lt5yvZb?DR~V`cqkJ+FU)*FuN&3fJEx5XdJ%1Eh#DmAE*uzg@w;P3YpzVNx2BSF>%63Jw3wVAk9<5T-tqDS>G0?Aw6qYm4JJgIQ5AYIFnf5PSlaSD~5}GM*7D*&c6VoC#g3T7+Y=sedVW-+9IBFrTsJlHiodoLh=kdx;}#G;`d{c4rb)FXG!rrQ)yM1J=&;WjJyB$L}Gg(uQ!GqkxA)sYA&N=Bq!+}ikdZyj<>H*%j;kL7}4@aZ%J$jbuKCM@m=ii1s%oOHhsfSKJHB2>$f7D(UTRuD=_dI!!>lklfLnU6C8&Jb{L=XMtR+;wPPi#HhD<{CoF@tDAyI3oAbZ9<~n~T!Bsh{MOk4lnn?1U3mJ&~XPOz&89QQiS=vB)C@cWzJ9)2g6T!5Irx7Ei*)1&2eXOMuqbLW#O!5bk--5`0e7Tt`-}~DnTT>^y%!G3nNfEx{DimI|QVv_(dc-7?-Wquk**1I9Cu$V27v%gj<Ss3xQcML^H(UjbxG=aSj-q%%3Ku@?C}yoY?uomC;ntJ{c3s}NT%q=(s_Xu0+AHbHlwF1orm&6&a@>n-#qnzB%3h_-X2<OGL2G>y2&fmud%<7WUT3h(e*GRGeH~8V4?=~!Pi<+VpbGUR`^NMU<7MME;P|9Z5Ww*<6$o*w(eUiPb+lp<irH1(u8Dh-VgA_x@|Z78^Lhz>&to0BKhCtcnCh=)TA`c_#JNg_+}(BLfkjnR15MC1(OFZn+upc4p3iZYyr0tv(o6d(5)pVG>qh4`iv>EYskvLYn`$@zG@5wjJ#aM&hHXy=^JpDg^>YoRzBdFD82c~qlz$|AsHA;kJV?$yI%MSd5v@v3GBVU(onEkDoghFo_`_}7hDueU4sb3|Pb;q<w}j<8mASyv6W0~w5*O(|CK#effoqNnATJ;sg)IkDdzlB@jhwEFTi`BD=p8bZ%jL17Y(M4S{bms1aHl?!!PFIptTC~UVLPzDQWBdR0XN7{ROb17c*Kmsk9DR(XKi}G1@cl>wGf;JWoENT*!5b5v}GbwxJx;VBLZXGx-Atpr@QnR_bgT)rw*CTLdVQDA#*1j-jhiC<(9i5xyaBo&kdPSLobXl7;fSC5N!<0q)0<&rJ0|Anz)8$)2#FG87>nFJj3Ec72Y^a1!#Aw`5yPSlAOWQ9q3gX!{CF+6`1B;$Wn9kS(YkubRnYra&(6m6!UeiX``-1YfJ5&U{2=TIO20_xVW=A@c&{K0=ZJ3c)m-?dx>htA9Bj-Y(KheFQrE?ufyX($-)$?XuQae;-okpab4A;^wH8B#p-&Gg+hulvU*4%Ye3;WPiIh-d?t0+=yWf~+P7>q+DIJrgAvekOTl(MqvM8UbP1K8r_rn9Mi(6g9FSGSG>(9(@t-!sAGCZ|8q(2@Rdq=7%<i_*&bYJMoQ-_4)?Y~1?#-ymZI5D_do9p<L7JM_dAU1xM_D$)1}%ioc)o7cc>z4q8L`C_WU3=wafdSTUJMr<HZ)R?n<`YW<ZKJ8beVcsT&vRUN`<Mzq-BjlzH>6>){5ufU*A9dMcjbP^`TL)ff>MdS17k6--0PZHpU*6mI9Uu?GCeQ8X6;4$}N<YV2Ngo+W{@TXH>jRyz5{YDvR(z{2j(Jujrt0Qq1OsG5Q3z^JSNzwwMKIH%N}5au0BQ^R>_2#3vH4L0ncLS0(v1A;3iztTJurDfMZ>*Ruq>W_Cgzdf{Gv1S#G+S)AIGb?!~Au;2mlc4$;?QE;JDmM+2uV;ndL1WzHOqkK{N4R>fpNublxJ`*R!*KlxP3krtEiLLjdiH#>(VW%u>!72`ED?9@4VCbKM?#N};+e`QC)#BKh)UjL30mLpxK@i6+JIzEnF-M}Y4GbM$0K(CvgY3gvR#l6&EOcS%d}t$fg=ker3Se8aXFQdKaNqB)?Yi8Cx4mo$jcjLnA*qa3{|8Nmkr8N!;VPUViIg0>vk>rq9JT{dd(Knf-98PzscLNBUQ;vy1Px&*j^;PNqtZI*)uDmjg#dk;Lrn$Am>$iQ4kD4o8-c8prG)pFU}&9eqX>xu(z-YL?}C$V^TZfO0-&(>iDL1-;D5=?Iq^EbBN<{7dHLEYk?7daVfCl^gL*T-gdGa8P(RU5xJ|Po)HmIsAhMzeS15)J;e^H24cqXxP0++<vSiVQ0rRr87K2wP{o~x|g<@Ac3Dz(I&-O~G!6F=4NLqd?#%X#e?F-Ck(N?EUULUVSu*<ySm;nk*!knk_co2a+@8RfAdS5{HED6KQCPK&_Z=4MSSh2w4aLe-pq5*JK1gaVmVslc%yN-6;%CW4Q{12~~#93a#vn~jAMT&&Zfi4S;Y;D?LR@3<H&ck)rOE=yuprBbVCWTbOGl*RG+M&&w@`<m@4koL6GF@EU2CqV_k;xJ1{O7djToMa8*aWvif=$<QvAHWrkt^ghTZz|rc|y#lSdPr{6xK+q^T2Kta8Ot}KhFxCWFQon7G=zJfaKY<mC6ClTH(&lBQ})e4sH@KcGz4nZ!(qigwk>lMC=8Ip3Cl39_x^gVK&Z&<IGQr@IYJWeL2a0@k=zer5TYj6g*ip|M>~NvD0r%z6k+yC3#er)mz8h7tW#@OnS_JD_j{~;2KOVmDSWVCVwfNK9e-=N`MrXLv)YgRwTC<YmdkE_E|+1jpK`&PzBj_v-5jbft{yx3XE%=$Lk&1-K6#|$yBvWjPOEBQlO5x>jJZqx^I+&^52=<9>Mh4e&MmGGYPJ^|EUc(&812Hx!GX5iU}qgjbrj4Xv+5v`6PhEwgRCu34v|+Qz|5~!4MUD?4hHPGn+@U8<bZxmrAj~0B$R>wN!ztZkzedLO|AveZRe6Wwh2@MXX{zPpn)7dh3a01DoW#lD{6cx4X{tg39M`M<_e~LDr>g?PFJ41;7p5?(id-$65=et&+TQh6R;iBuCF%$27jyQ}3QH<pN(OA3gP8mwc8&8P?tzhm@KHe_mQ_XUHa`C@rHOjcBSCJKluQuMg;Sx^>j9GEW>5Iq*qmCj%jVXp~}I(hq{nvit+LrdJ2M>=0w_F!On>+yn@qqQ;>v2KOYPa^ef)#ll2$LsWL-BZ{?cMr1R-8_;>gLJWWyngw|(pz^a<z-XmCqGlvYgIDo)IT}3#UAc{_WUzjD!7CT-5;x;D2N9~H1N^X|9}!eUXsR8q*TaHMQ0xQI>BQl9<&VHN?2?uQY{k5>K#xFgF@pFYF~Zetd3vIpVC4OFJ9`^<9q`6>s_;Y1Wd-_{B|OM{7X8~P;5ovhfbt9A;~cuF{TQkX3g>S27e?8)z_=yd^eB(a`?he#Bb8`{Gtw+|I}CDp1V1=$$#Uza<iU{*=l0r@G_O{K!|%$<$iqw`1+KRi+naO2rfCtylx&BFGHld9y4*WYkow9n3vCZcN-UtiVPKO00vZWUonItNk2BgjHLmhHDxS}0-iq3lAR~FgUF<fxt=S8|F(J}jEB;<?D2$%HOcf^y6o;ahw5aOw7Grceqg7E!ID?UKI2u&}m|Z~{8*nYW;v(S?I`WI{Hl+Xx?COO8mUhD@-m$0EV_#5{nJ>*GYyhKFOw-JZE>^%#0Z8B#I{>CePE9h)G1bj~Qh^0?nYIFFZt}xF$zh)E>W~{bH@z#I1KGCn8cn{R%e?e?cBuweiSZkTQ7wM2zsc7Y69|vcVb$tcE?87J^LBaFOJbxW+l**s4(n*V<k9K!@+=BZ&|Cbfep|DfAcJ5iwg9ATXAWoxGG$Y+jfd)BB?WL;iolly;x#U{b%8fZlqFwAwhpky+~j0K(eGEDQB0kab$LLA+!Y;f0S7v?eg(;Zc!{XS7`1M}P6lZMG^BRbu`WA}v5-v_h*}4arc)99zLHy70m&zBCRA@$`&=QQPD#oiq**r7{WpDNqx#r0j-fzx>y*P@R`S}DM6hsS8Ai#O6jv|SKj*WS^tG((Ua<i>O@7XDDD9=Et1T+#w-q9K%yJWIR66~~D){DSVGxjoF_^0VOb54-@Gx%^COi`$kv~vc2YH`J(OGi<C=MZ^JZ5PC(UvhhS|cC<R?zB87A!FIArNpp_$23x(&8x#@R@arLkk2qj{&MT0HKqoNX=rUCasZ&gVzI9-W0ny?&WKFWLsLBHs1hlN&~pGx9I*~scjp~3zY8wX2zz&elrG6{MMTiIX&<lfGu<xrrNjYWMPz#q|Uw-AKw&h2PUz@hS^C$gFD>bf`b3~KiVfZXJ<4vs9Uf_I%i(XI4!u1<e1K}ln}+tOwLS3b7p#1%pnvGCQhmPHZ%~_-BUQ5A_H8LH=JQ5G-T0lKWB$~6#Uh>o48S6hk@f?Q(P-RDZNlX`(2WQG)qST$GGOlux<vQnkZt1N-Oon?SdmAEmH3VilFMT+B~?;W|>R6>2)=r7<8k4W;6o7>KJc26`V1LUP)%rjIw5Tmo!)8U@mD3ED=QIDCm4s#J^=rNgN{*cn*5p-kAUrZnF?Uj}f^;hdeQRFm$S4H6l(rHj1(aB|-)OdXIE-UB@2UjeG0U!Tq+C(KG}XK#;h@h;im2u~%%28i0!jc+3#SV+^hw9i5Jqr)(gGvp`GriUAPZ)BAoRtl&;oPERryiY{475}liUQ(|~kaz#pF;LXq)A)3A#_4b5PhLBRP%>M1mwoK~5xS<Xy!e00Z*84wBy<ufU`>nWBxlNdup2EcvmC97H>oM27o$=p#ekuhTQQjGsc%pojGo^fsH794HKX4n1?-PS>`azoIW5s#{2fHLcA;9mMoc@CWR3C14iV{B4Fw+dDg^I@h1Trr3?+<Kj&<`x6`#0^RmE3acEKuwM3avkTDMq0I7<JED8RYOHfSJq6(SMCt1kU+uwLF#YIQc7>Bl=&7+vEk!2eJh3f4%4!slracSdRz}ZMBB}!8P3rbYpl%1*e8ON{Qan8biVJ30A_Fr!80Z8K-aIds)&lv}{_nzFFX#nenre(N9<S`oZFK%K#{|?lT_-fzJ*akDm+RKjyiRl;@pxW-w@AJ(NA7(D%G!+q>#OnA@~-$wG1=VAZd;kQ!m*G)GBt)4?+CTFMI%Ws%WE4@?g==(Gukh{SH}C<zR{RC)f#HTg0V-1C*8X!@Qcx0$rpo!1x4vsLb<Yo1akY-v~`Gb7P_)w*&g^_J_~07#VWo=K#6yDtYO&~~-J?P^nEvaBT!VRjfAev@hsw0g`52B<~ieqJM@?YMZVK*&Z|X6dhw#Qn7ugefcV|15uc<5F-C2>YWTc=Dy9>a39%La+`73O&u);-bKL9^R?dTFCCc2h|anut0-Lf%0nu!-TWW89s(^RH;&hR(X<1{?hLN^AfcKM%zHOV&z;tXQBlxVqEBziAcFOXFwY){qs*IH7ZP=iY0r1N(2CePSwOAT8xOs6;RQPL6H5(9Ttdv1emC13#AOKMb`YoC{ZKN+xIw^7ym&gVwO&J-d!lhIGpwFrHVG8_57#Q1&WAAM6=jUTe|@@6cHR9A%gKCp(e8$TxSMj4o~*N9c<`y^rSSK(7<N=n=zD3&2^#a0!nu2QY6v3X`ChZ!qrHL$-7rd9rzoyZfG>1zn0E>NhJuJ8>07L!JFBPJWH+p{E6nDey8#cl|U&cgyeS$M05ix9rZFt@Jxu*0W6LlR|oi%MwN@Vn!-y*@;3(TK`V{40A9%mGBWXip|z3vS8a?{Md=oSor#A@DP>A2MSi){-bR+lVFsRe*op?)0x$zl15dKh8S@yMhN`Z-S(RyiJZKrF+4*Q2l8Xu!GBPqGO|{dv49%11dhp}lxX&ANsq9;0Q*Xx|-0yMq^-GqXFV9ss%Qv7jz1Yq(Og&iV=gU@g%O-haB^ndrGcD&%QCeeg@gX#sq1i!4ioq0%8OP67Wi)!+u+<@KvST~A@;TYfCG+;%mo377?RDdA_rA&K+Lzx$XOCx>t+|O|FwhmL>c~ybGc`M22c3)V{+;E64t3pOlyNt*%9qeNd!)ebQX_l~-`kZF6flh7v&(<ps87Ou&;7dx*|p(6=gu2OSWH|pGFpWPj^jK=Fxvg~u+2%-ED}v?6UN17uZ@k3db}jfTe6a0TxN&zIcdQ!Z52RJ$%WB~s#@kGqzn^caM4l0K}LqE#f8BW2@*UN5+9H>nsa`@%z4pFhye28K?fu90AxZih>oP1X=x@qr*<gzj;-jFbFgwBIUV&tpx}XQ)LIN0Fu-7u!REQxD}K~v2_?VjUHnY*J?3rZz%(~+|3^3Cp3P(X*Y1t6_2PwatIpkrFw%8|p?&A>`P1xsXB~A*lHZT~`||kz-Li4po*T<(Uu-IoNL(XTROo;4J$LL}Ketm`-8h0So8R33)*gA;8}DfUwPB18?n{3QmzzIA-DbJ&I|S4bCDdmb-97z&?k)S{$IjB<$M@uRzjZG{-q1>Jr{2*;-FEKUJqO=|FC)9ZcV6G8VSZ=muPd4Vd1R07-o_}MgACb08KUt($h_~rz4vqS;lF*(!Dn}u@%hszqx|l-&|Q0LuRjOb9V?6vo!R4q%g*IOC)r)>#mM-&a^<$zvg2=i%<a}!*CB*a7s7TU>JKCA-hK}`dO#zSqdPb6_qdk>n_KSSkvdpMufqf*ZhmpSw_CsD*mmyxm?9)(^Rw*e+_L2aAN=Rt>^d%-A)3mZIxk8gCWr`#QVCNDQ%M71AQz1m2+@ReCOGc0PtY6AM#6iC3>FVM5fzb+rez062&nVHaIVTmLV`ynwBe|LCRA`hqDyalbSOA99-GdGLInlnN{2JSq5_0zf}#T^Bl6m<behm6!y@VciBvc|aCCrtI+l(~hXX^Q!U1tA9GsIL8;*{~1tiL7Bw#)o4-a-U+<&Ixf#KMEfHWTt9TXy)43CWkg2<;W!%KoHnfGAnZq{Hx*im3OK9Z?T9^imF*npdunAir1X<~w!Tyu{}8rcx9j7D_}?DjflfVZlnp7ZNHcF?ANH~>*~Bfbz|j=KHSF-gK`$vLaU{pst48(ZSE18|r9M>jcJ*jguzEF&C|g_|Wq`b*pnhFkkJM%c{j3wu|-ZGFDX{banPd#mm*s`o@=NqyGt^DMKAj}=A<M3?Y;Pa{h#qBlB*MF@>lhAc%P@_$k^y3%URtfI3uH!v6WB)D(8Uu?|+`$;yd<WxMarveiN7|_koIWBL1fArReAEkfqK~;){%aYkUBJh$5=i-CS-T8PVFKn+ESF9P3hP%EG=qOjN^Zod2O;ZD!S7MU4`>?MG#9aiqT~>YX67oXd=dZ81{o^B{8lAH%lp=`%9ApS2mLX~N*10YroO>nJGtvxf8^V9Dy6+{DKC%&f*8N_0hAJggzVw}2-J2OGCJ82sslv2jnkEer-By3B&mA6pmh~(K->cN<(Azqx7fKt2%hri_K0a)v%|~^!$)GkHj>IG<NfgvVBeV((4cu$Mnj{KQ4D$ko3J@gxq5lJl2?_}b2obt5(J*$XQh_1l|6-KnB==67i@X$1>)*JI;--(WN-^M8uc9moqIP?CbMoIP6Q)dx{vfxP%<QjKR_{-53;|oqV2t0ZA7w#kaI@ZvPf8LL1iLh-$<j<TR-<7sxR?};r>4e~By3tREwEr-lr<&EpjX{sY}0}{L2?rj5q4Tsh@v8d0Wap<%2k$%8zoUy<*FV^z8_W#^ETONq`5gQm5&Wb72CdT7o;qVw-?4UuB=(H496zJDt@ytnk`m^=0!gk4WF68+valgh1QvP*IH+jVZj6vqb{nGX(R?}9NHl<-E=UVi@q}ULU%6zxfmrc^e5%NbdDZZYKQpX<6pVU-!I1gmGZ6Qw=417d-n)-9}UR!&Uu=UcrUSW;e(xM-;VJ1*!vRheB$4~hTst{MUq#HLip{rb@aM))S@ohXSR=a=BUFeljEYbkIn@pIed-ZgOK6M$U8EnQ2{jI;3rFO`5xQC7%xO<urRs4*bzSe2Q{GW@-gI&4!*{4w_EaiEV+Hl@LzMy(<8;$&e2I7tfa9-($R?YVWVEhaM`6dw+=~PS9arfQC&OeBcpY^9=3U#?=}K`JS#A0K<ZR~5{h7okYSoAEJSFKm@1eqR8C@%ozvjPByf3ChYKjqjERVRCh2qGnSL#QbK+#hK2BWtNGwRKTL@5?MPkA!WQ?F#C&3=UO~KJ&ql8owCXg6~ooux0P|tJFi^JJmWR#dxmZr~S9vF(#A~X-p?<#w9CYv9+$uPM1AX$>#>+7+_HmG}dpO}kqqFihk%mEuBrU%mn(gg{C_z05%RFVPS3o8N=QKf-%`>}yPevN77)NG_`<Ay@9lITB#Vju$&27q=3jJa5`i@l42xEeHYZZDQ}0BMRmlInzsW%%sHPBOl38WlTfCrv|Q78u4uwZbkHj-rAD3yBFn1mI~9@;J9(3<($}V3+^_p%M!dK$yGMyig&V2oJ|bSyGmWGZBfb5KahZQbIO}C`%)w0U=T<g7Rl}?0>r*l<U}IPy6lc95bdZTOm(?JTWO*zwYxzVUW&cLm-#gvFB1g#$eocxuYr#4l?8y<vMve1|LGet|gV2O6)a!yP5bPKqga}GjnD@=9Hv;7Ru7f7OOz0$QWFxYHwVYVHyzb4^F!gRU|M8CLurpn2uC8G!hF40CN#E%CTXYv~%H_;DO0-IyTyYxiD$R1rx!f6%Q4Gzz04$7x+L1P)Czl2R%BX5RuAr92=0zg`>l%sHms_1KPlRU^o?vjm>!Iz;G}f5^z*1fI1T>pkM<8>)>MeR79bQ2VVDRI0X?z8X$-OLWhS3C=;@&R6L@O%>~hg0cbED2`FUHa5i4y=xi*W3xy2NC3EQxP=pqWu>%A8jOY@Q@)MKwhY!^CVe;a{n5RW;IJk?$rD7FGUbV`imM6+H;;2V@{~UbTu3d!gw&VAAY-T9k??zqyW!FyYVuCER(Tge?G=hkcohHUaL?&g1$hX^G`%sufnHT28E{}ddo(_oWbXt-ob*dg6oYvQt;Pooz)Vl%>P&uCnNjW2_>>E@@sf0<`QV?&^^r9Kb(0D|d391SQ&i^fv#j?vQz3k?%zt>qq$?P90xt*EGL$>!ujm|cbL^8Q$$DYZV6pHP%U|OIXg_Sp^Lf*EXOp&+8OHC1p!WD=8Xr;2W-*ffWQtmbp5n*e^*C-;kmq-ZJChdCL;Dd*m8KvK*hr|qHp-Y_&qb}xTPgnJ0!+lxmm&9IN>Q`bF#aM*7nXm0dsm@C`Kq!H(i!Y`P1bX}?>=I$D#o*%NAR^L`<|2qAq!g+Z({1b=u5*;m@yB2@jZWfxd))ptk50F3i%k8=W$(44KIpL?9er%q5XN=xA=H2E4J0vT9MBY*KduEz?;J;uhotWCJ*f}egp+Xa!e|HRmiZgp-raW0`{19Sy@Egrx<qt#@Ze$Ed?d;~Y%uCAdocBQ7{5MFWx_JsqD;D&LUSh;Qn;ZIdk#rDRp+E8w539*|2QMpX8P~ph8mPXY1!yVlvz*{(ljNDIaMw6!oxtIkxG)uDpQ*J%os)aOsAJmg(G;>8Y$CK=3g=9j8W|3AhDNL%wSn6nZI;9C$?<EzvWQ5cCRZ&eN@JdCSqPxM!%axSqee{Q97?lWz7ntqx^%POQ)K%LUpPap)y=H70d5}u6fOnNeNL0pZ;t16viRM^#(*u_iz~nGoeDX!%=He6r^+VAXQlvtz5Bn1A!!x)<B-elr|~N0)aq{aT--o7scm<a@t>2SS20Zwc<4|70N?RJ`b}W6QtvkvLvdKGC)iY`cwwSK`9&D2<7yOs5+aBa;WO!j3|eRERxDKQt74Jiz8*?G<RA$a*jox6s41Ajyw{kBn&0JbQ~X#i-k@_S<+Kh2R6&iin`dhh4_7Ysjkk{ropJh_Xs+h0RR91lTZK{ASe_`#Nl8x7zJ6H=?5f&NE8fECFDRUpofSIvWznf6ag6k0sue|0N0G9`LN8?X4%%h43HUncisuC7+t%CJV&Z?5}<1WQfp^a07HU(^JyDS%_Ru_|8BBu#wXyc@j`n+#4dBz)Pg(CtIuuQHZM&}dr0V~3>m)fA(f%F!}cwZ#6;qa<PtmBD<CV$d|ZF2S%QM>D(4tCn(%q@yJ_-vf#=9`Up%{l!_R8r_Q2wP7Jo3vH-J*eV<;XQN?WAgrBnlIc-oP^qs$X95L)v80b2z>d7j{m*~Y6?qNCecOMb=byxIkZ=1OlV!PfRfo=5-2HTvFI9jDL0of#CLE$aGuZTa%%k`G|%6q5~I%rr&Ceto@!UlDesr25G;-`i(r{ungCT_;nBnLjEi&|H&?ReR;yR7qQm{R;9oV6=APPi39~s>6_+=E&Ip1vUM-C%R!lO=AJlw{!`7tF2p0=(%~KOo41!VErj4vK7vgHCwd{D8JZi!KlIFxmuLl?|CB9k(O}yHg}_&4|>>H%<HoGxR-noZD#*Psp>UaWcfiz0~=w+1cMWbxdFxW6G?R*;K&UUKfL2I##)j=c`2<NRT^}qcQ7jl_9)ih3h`P11-QI(45!4b=W$zt58c~)C6nhsL?RIzVkT5SLJHT)i8MkOSf`fZrW74Zu%nAfZA~o*e2MBhCWq*QuC5CTNd;xsql7u1ye1nxPWX?ES~-hL3N720h6%rIDZJ^*!&u4se+KgaYMqya;M9dJqVU3SNFX?Kq+6qO?94O$lGwXKW`5~D%+3A&R(1kLngxa;X)ai;(hwV>nZB>|(**uW3>q&Yb(=}0IF7UsRlZ{>)K8#z2lk(RqlN0j)1`D&QQ;ZQ1x0@tg)Rc!TBIVVrj#6XsXm&NCt<VE3)i9rG1E_ZG@UO%&?f;;>T069W)4IQH?)Z!e@&^ShGnMW)*k@$r51f%<2)0?a5b{X?vEMvb78-M(^Y*2d@Ckxx?ex|N?@7Xo=$iItmok0)tjBD|E~!o<L!72dmHu=iTkSRr`Pf{Tvzae(a>*jlsqv2E+qU+4nRT&;mPSZo7+%G;T|%s28Q^rp{>}T5Wl21!^OQIZ+?Y5lsG=psBOdiHE+vyG{zln08*t1_;@CkNuhi*>6lnAh(aY+KVN&KGd#>{c1^o`UmGoO#{@BUjOPG?0Jn_q<4}gfT8HOah<};5msV!^ftZVa`}4CQ+|VyDgnJ^A*2o~q&XBjg{rwIJ!qJw~rImo=gnM|NaC7ZtR+EJgV;^q09qRkbP9nfoNxG!n?y&BZ|Lgok;<o2Q+}S!=zUv>z8!>Z1MkJz`s4Q=kbPP5Oe;yg`WZzH~WtxSf<=4cN=~FM^aIPvWkzvzUU#I$^TdwVaU)0J#Xu$GS&Y`z*j=G)d--&#<Ga)9Cnpy%&xR}a>#H8xdLNIN6X}bMtAp+KC@Wc0l{V!7Z^i9m+*V4~(+zay+quDxVqjAyqcTXSr4kz$Q_l|zh?4F+M38AiE!)?w7G35k}h;aVM^!1Tjr$+NoD*cb>M2}6^*`w~&8$h4hcpHVky1*kF3%qh%G#B=Pg`tkYSi^-Yv&FjBHX75M11o{Ai*+VCTs;tE5?*aEyb_-z#Iuw@yInOjQ=f2vfh>Uj`E5DQx^KpTkMR<CX<p1H&LDb|A)VT_8M!VZCy@uFxWkP<JA-J#_b;63{Lu0vg@e!%S_BFbm1V1Z;6rzZ{b=iD8F?{VO1-%BTI1e7;tG3GaShAL+tSD2b{wG2nQpOtcej<A;I(15Si-PTU%u-^xhd)4QlpUE(`wz$)M`zJD<&_F<)Nu>E#^1<dI(sNkFHIKC879~%TP61rP-yPp-Pvag1~>OIT<VQPx2lp30Zqdo2M)>yd9331sYRsX&R(iajfER{Doso(&Gu6w<cF81{44PeC6C`6@4Z}7o2e-GsR|tGXub1@b9Y_#WRVz$%cPpvt~xSD_{;^IUNJc52Hlxzjh+(GlL9C4oXu%*%10zhnCAB@x{y*1BUY~Yd+pNrsK0Fe^&<-TA|$#%k;ulVd~5qwI*W8CfY%dpb-SJnv5&zwv@9s&1vV{x67cZ&{WoFOPS;y`3E^MJovTpadXriS&Xp8Ih!E?QMjwlEY>JFb5^HHxhneAzT)l0R$xNr3=i})XOPB?ZKbr@k0`BWlgIx{t$3v8Nk771W>cVTnz@HzbJvy$w6>v<v*1d66RuzbunLOyyv_eMST>71$~vQp8B*j?&)V?xTIsMWG~7=A6|9P{HiyvyyylIt*4RByAeD<3B$YP3#P`s<2hLh0l#y=u=Z{5w_>9_POr$Vod~Ouy*7CYhq;+&pqi7{iVcw`4o16i6rks(p%-^VhH^t_Ua3n9*8F)(<1^Z2L8>P^JXAISpqEU{cga$ckHG!RDtpNn<MbB=_BNv-pm5+|QgCOrvwIgQ>g%<M>YE-;QQJrGr1A-aAu2GJPoIvr92$~96ablp_x>!+W*>KbB^pj6aTbVnb&^K76#&ZA@I4eNTCnon8x-_BtA#IT8hUTLaTBcf~Gk_xwmF;Jdmon@7V!c_<N!Jq=jxHWc5c`%kbtupLHX$EkgA{?46mspNW&{~z%1%wOkPk1K)I=SoA9<V*`~*EBuQ>m}c@%en8WlzELY&Tc4X%3u8NQ#S5$Cd}9)rgYj|sze#Y9&^qz$E&q^;kB{uHFN+<z&4#rLXf78Z=NOV0@21wjQ=Z=EBleyb^z5;354Fjx%QpKNG2hTbR%@m932xEzaJN4v<DMU(SguR3yNwFukRSjz=U-g3+jOL><Q{WCyYafN^vMf;U^n>YwW2y(g(kHt8T#Iwo~kLh<11CT$iyT<|%A4o>{xsEFZbLOeZ5Ra95%$)l4Om>PKa0i1Zy*8q-UpRO21=u+w?>Oq{BLdKiA*sBQ(34*8-53?js=R+(_9INPz$V?nTAk)&eyATDwvN{e!i+NSSRRr`hg26!cW|>y(G?i-Km!z`3LfImTIioi)v3qt><=5|Ak>F@SOZC&`=Tk5B0K5e!Az}8gnqz_*~``pKFXOmFE|l$wQsU$JGblxQr-~8Li~8EkejOQd~x>GO|WP*(lLL<B_$<xfj&cTfiTU5_<;;B{2pC>>cdhdPRJcUBU`G+apS%JtQmH%g3);rgN-<{<4}W}%I|Mdy`W^P5lKL@pA=PuEf#Wx&{R)_hiVRzqx>gt%fxwJVG3};`5?|5YJt&U8I&r7XJ^n)d;Fu`CZxu48HZ2VE0C5(M9<R{ozi89%t)u|OLtSBRIajre-usQG8*2@G~n@H|Mg)z&q@*kG?>yI+C29F<S{4FK6Y;5lc_Fkl6H0BU&;K7;&$?ayZ3A~y1T)$B-@*hh5G4_aUN~RY~W~~ArmCw#43ZQReF5hJt<zI5qHZ;GB>_yjw6vv2sr5P(WWkwyzCSO=sJ7_Ys5qyg`KHq|AlFlf=~YDM|O$?fvrdom@^-{fh8N@kQg9F9vv;_WcDG1g(qkNc&}<OwMI)2q`4}Nb0jw)$=uCBPmmA#2E%|5fI-^;Av7t{VMqW%%D6aXTc+qBr5jqXr+!$u|Ddko@y?^_F7%@|h_@;bD|od==aDS9hwP{~d^AVYIYZ-|U%cMGDR>Vbj4lOF5m#lk7c5_fgPs&mzfhj=c3ypf1H$&0(xdL+!+JlP-&USb`$VB*K0UFzZcJ;LOd>iuD7b8ao7$Q6c$2H3sUZl$Rf~mf<Dyk?>SN1-nE8@6W0(nE+Y(*aK`kUDPu0P9pLV-Vq>BqyE!b(Po*L)zG=yxJm{SFyK<n+1Ge=_VO9L?c^9UdhYh?=8;vcxK7QhyTMPQp0o-p^kJ*FZ0HelnED52PMbLHLzFK+6?o|GNQc~()q_h00FuB!53uI8|Uxa}2_lZ1cuT3yaRG!NJKmsVd{){zaV(J)Qn`Nj+yj}=pG*;DZC3l!yf@81iCsShj|KJ}w+?|L*Wn~~gYiqXCkP$*e|d-DMaDOT_@w7Zw7T&>!25MPN8$EomD9JO8r`hIkP88JEh^{~)!PfbE85nij#60*ewKtl~hkbRL-L}zr&Ox=nUhn&_Hor+7-ap(-gek!`1ASq{NkzC3)YuK_PGeo5>9(4ZJ0*E_{0)ck%VuR1Xsgp#9H&R7=G;xQWz)$Bf&?60Pr_TQYY`YG!rM%NOklHL<<@F>zz92`PE3w<k$R`3;ZMHTt&g;FvaU8sK3*xM04i*zI$~NX_R}Oo82<ZU7S3$mf=S!``xECkJi#xpS5i7TFJ6ml<BdsNFg0T_V-l909AEv^b-<=d`u$s%MBxG20dhmB&M+|CYd_IJ=HOaPW<nt1wzpZT{T4ab6SiL(-J_cijQoI!plKf64S;THna%#*6yy_Uq=jTMdEIO_?4S)Vo(CK|hhY~z1drLxWPs(pC_RI$(W|uF)heXU4<p6OcM|iEBYb!%@4#;K!WX{u(Z&7Ff7vhQLX%VR-UnwcxgMD+IrpRW`C4uBC%Pn?@TPH8&;ji()Qez>J4<~{+bMpluqbFbUQv3MooSMdlJ&>SZSc*mE)l?;>d2i&Q6{%$ZO_;ldVLer5QU}mKQ*(AYjNJz}zP@y;aNfq(WFUG(!`a|p87G8wEs4Yyzmfv~ciT3+mnGP<?kcPA{9rz9t2DMo*Y@`$f5QrKF2aOKfZ+8eA&$s@tDa>W*~#T>eu_qNyQl}DynmPF41a_cw6IJ5$nK=XgC?t~KxzbrN^M|}g_sb7g#BuAWM1p;EP}Lh3+=!jUW@i~m=p^#u))(;1Db|~plKZCvdiTMSkr!r3<3Z`hSYvRpoMN0E(?as`wwv$r;0#WfGvU}G&^{pIbRY~VSj%vPJnYieHC0O`K>+P-}SQ^qQTb|EXV09mj2{Kbgrb0SJIbCsVlwwG5Q*%G7neu$CF@x@TYeHp8c1!Q1-CC%*;D1L77QT56iqQZnt!O#rBpcJXI3jOBLsds627$eTrl4SzXeN@SxKd<g5rTV1`m_#IFn3Dh3L|`WG<p4;a!!!J+U!`RPwBv(<U}p|G?nJXPThIj&iRwR|Q@AWBF?djkUK@OLa9kaau_d3leM`gcN^&S)U+A3?tT!z2jX+Nah!f~RNzp21brxl25t7sFQZPIobVjvQo*mP6tamjt}(rD)s>wmNWgX~jKB`)I$XndJf%9xHC{Tk1k>zB#cH^@>?~O3HVm+_!msdb|kGl`#?>t~@sDb){9Ln}$g=6zG(F{Xb|0%>-WP8SJgrd>?5kB{fRM`YGCXY#s|o$tpb<Rmn2VHLqV3p-#yFU-s-v^5v-gly3Z6zW%4hQ9HdN%x#PnHV1uvRGUdJzC1^On7ulV@A&2@Zw4jCBQ1p7a+`mg^Xozgxqv)l=0Jrya}->(|NpGI$(22W{IXIM^xUd$h4p|?2*3H(96QBRHuejdo(wTdkv#|P%Q4Yc^kyT@kSxg^tMMrPV%RtUsp=k(d@YMgcz8q>>f#h+K^+%!0imEw;9pBet{jaiR$$OR)1(LH=9ewWpu`4ViZ(kkABesy-4g?>eF?|~(Ah<JT#)a@@99_aYuLui5L2}A1|L%$QLufWltMu@z({*rG01yNUjAwz(D0+^2j|NXkO0vDmg0Tp_~auww|z+HI4fj4Y{+#$Ld@iR%t*jZ9qnF&Wg?%5^-uidNRh{JCFGqTl!Bk!G54gJGx#$E(}K+Q$)AMy$&-F=$;U_EO+lSg;E41(dg&N0@n%*GUSdh5q9YbYan|!=Su;y|ev_LXw0T>-OmL?FOU|(GN=j?WZu(w&y!*xQUouI=n{KPh8d80id5fT<s?;7ux$gt#rn;0!2$BZZ!a=xShwBJYnPphry~4ZeTO2b#6TR{7l#_R_)MB+MJN)EyQ4%|hCVRTUn9iH2l#PD<JnP%581B^OvTU}VVjS8F2|=0QTdN!1G&;DfZ}<s<|KJZWAs>k#_*R4Txi)p!WkMLo)$UCuucG~Qyc%gKu4SWx%W<X0V9l<(9H*B6>@}Zip`%*oD+~&?|7=wyMZ8v)3UsgDUAjn`*`fEbz&C*a`ypVUSGsu9>7w|eI88cUsjmcqsH!{YwWxLws1b5C`XX;}1sR<dy8MLvj}Jo=+jk=7XVDeT%igxivdqFTN`C|SPM`Zhm3=+aRJ0oE{^A2+V~Do;In>&rbTf2BIyFZOHmx4;6HO)hp<T=%F)M_1t<;YrHxb7iXy~hxsUeWfw|DdK5#LzmO46|yzng-Qe<a)-=DJ*se1eDEs%AGdG?ap?!fZi$A3s%p!=YTjX%>QB!u@F+BjhiPZqWq0U5X|sK_(F`ovahjr^EUmYGN^TDgcEvtL@9{)Xl^1`+6`h;bJau=VM5+ntV~CYdqs<toKWa6w<rZgHd>&&+f)I1j7-TBJxIY)F~%W!tzfRdDT`k;4^fBI*^lL8OwDCJVaFHL?dtC`LqWL{*u(mNs4F*@X4krO<a=nntqqOFuM5_H;do-+Nj>Xk=Sll9ZAGh0OrmN1snw;s6YA}RUh5B)biJBCdSdHc;8#URLe89V`+0B0tK%^E95&MoU5Z(Fc`x+j1-O*_d&ct&|tLWX;=<W1B9QbXhEmg)Rd)VRIzR2Ople+#23__aSW@KsAPKm#Ab?@`QU(MTHMTqrYZ3*67gg(y5+KR;rkSmUh!^OGBFiew+>K>6@em2L3L*z{W%gn!iWvw01hI5>aj)gKPRNd)V#*n4Tj{0V>)Gpj-1!V;i__`=uMx~bvGOFkw^a(&$Z5wd?t3T0PAo0;-4HA0HuLM-!%2bFU)VcC>v^o6iNC(>A9WwePKe^Bi~h68qY$xk4Z$WPe@Nt`v-{C4npd?y?^!svS#gp&2V9%<!6f<LI`|6FXcus@-qRpm77*6b-G$R49F^HGQDmqgD<noeP3hzS~_M>ICCc@4m81B?)aP4y$63Ea$7K>2Vx?%-0TgB<j9l--TWa$$qYkeioo0DX!MZP95}6zA4f8`R<l4oY>g6b4b_I#bP)sSegS3u^{hEnDKEPW*>{V`4Oiu=hA{FWGD|d%MRJbLI#3p*DgX+htC8g@5H0&~njbXix|!J%qSD%iyzTwQB6@|9CEvI?U~}U_r*h*UuCNf|eeCUcvWx3Bv{4YiT0QdAl5a9_!RJ{=Y8^jhq$U7?(HXOov+EYqqJu>rLC_e|<jrU_09FjLQ=pi~n@+!+9CpGANNZ8zAGf56{~4Pahg`YzG0WZT<9s#pPi)bNx3M0WYx?t#TOYHiM9}RvqT!gwEuGw)F1uOsq%~Iul#T&a(*~gRTo{?<Sp7qv9~IhY+5LcE<SsxHyqXokw284mE)9VUogT1LR<2|N)2~B^%vaKzufUZ*Q-DoIPzYZ=$5Mf8KRxg-BPS#Ybq;2qWz%8}mJW<j!I8>AN<fqWC?|*o9suh%^d0`H0~*#rVP*pI*DWoU5htgeXSdmvY{ibHeJSf&C;0GQ(edA*;(_^2CkV<K6h%bSJBHI>`CuVm3+67qT`PKFB`{`i?SG_GXtDm@ZD7DW6Lg8V+7u{+LUsxDrX^TFih5P$!M#^mX8Nl2FM2pf1wwm*182gaw(<j*#`u?1j9>IN6PH0Ccw(mILFO5jL@9mQrqj37Dh1r0ZhbjE4ceEN`w_JCo^1Ecvku%r!V~|!Hmb7EqWv+3Rnp1|X4^y5Tl%k$MC+)n(M@=sLx=!s!(5XT+?>%bJ40cGfhm=i#LeZPYAO#Fa7E4#FRVmGnzGh8YWIe`Qnb5VSviD3Q(IAza{#0WO`ii)@9#=TAbL#1UqaVL+*p4!V))2aPq>Y7JM)20frWr9zTyq*8wuIv>iXtM4$T?fV|NN%VGM^KTK@TNNQyX3!lPu*Dcd?={(%W#O2G&$BZdisSg)a~7z%xW;A|c?F}no%g7Gt^tHoyAOumlX6)nc$rMhW6Ch3K85rxcuR|yCf94L!)W>15NNwt+aC3o7f0;rONnr0+YI+9q0CC*(NCXdsQoJkC0pxK$vz?-Pp#Y&Pg5Qv3U#^k=|t4dVUki-mL2T*>q`w4S}`7T=7#DUlS3iR(%z)-<O!Yo=)FqTE+pTgibK!(x%4AVcqoaH;63uA3XulE$?M{WLw9~<#DsTh}=-Z4PebSKjS5vl%J<Bk5OL#u^??lz&zO7*nt>_jfN$8&{jcM<s1g<GxNM-D{4&d#}l6uAs+%)Nk&#LTx(jf=qJ>g*e~(Rsry;ND3F0B}dDXco*|?SFy$h$iPVoQhYpv3oI>f3bwFwZv0qeYhF7-vNDz>pS<3VrEy1wSuJ2NQ*?2chA0*$y|EWo+}>roTi2ULdL_Jwuzf;8|iuM`Pm7(;|No+5!57zxLM%p2Sh)D9@B!>x_U=mj`;*kkmRo>HGl%LjwJE$Bz3`>W@g@j+Cz9_1qI0yhjH@u-~4B2`fuL(vDWl9h5vMGj~SfTp>ucl-XcNL`gxrj5_MpoG?1QsS@$RPDFokG69fr7UbT&PiVJ_>Zg3HSmxoDrg%qlo*%BSp!M4!f4rTpX3V3jg95D15yli9^C%EIdR}qEdX~Jd@F{kwK((fJ9lQ&)-sUUP;(UFctx^R>q74lSDFYy)Zp29Mfk&2U7!rP}rRX<QHzJXkPA>}TxCZO5pE)EAW#*m6YSH)0V9;;bw3@cWqmjLxaf`z&;CF&Hl)ZpOB{mkMAH6O`)v-%dIX#{0^Lc|35T-8gdU{g^+Dd+?Jjr^|In%2I;F_G{eig~&lT{db&;*UYk=<ew!zTM#k=bJUOw6YJR&f|v*_@s)y4!xwb!Wf~3l*N=@tKAqS+*I&WIK;J$9Rv5uHm66xO`2di2Lq0vaA8%w7B7V1+ov2=IyyII3kRk$zU;Q31o_(^lHGv=;VMSb7?m02lq#j@&bVCXzVI5w2$+tU89C>&23w4Cp`A#2(7|eipiBt<1vwvi3PpMEC)_p7opp*C@W`!sTlweMoWCZxe!1364zemaDJr!jUoaFeThc7Q;Ptx05^Q>^?FkRtXz&=E$b;II9fJRc8U`>DA1ntBK=gT)qE7xdg0yFYa}TwYDIOE*Cb41)ONC~?;ghCldX@z{f(q#JF`UdJ`n+6Q!5L}u6n(x-c7x<+<HZt&75IoCfMg=RI?|B6zA!^Ca~U&4=(;CzmKzeZk~Cm~U#FV^#cW?rE6x|@Ocjl3xez3Rwr)#CSC2=Dd+x5smZnd}Er9VK(7?4ZP!83EW64^k;2k-D3WjH3jYph*LfjT%es(()?Gf+L4S!IFK`*0b0aw<jvgCA?)#3SR2sgDY(*jxzTOA9{koqD+ot!0WlzY-w22bmIaBq>I8g!Yf939xP=dOVT9IGD9F1Ly6Q^`7OS|WCpwRhRM>oar?x1{TNdL`M%!6PXvgQ=dL!*{jcTN5zU*crSzc!oHcih4EkinbZJZPOP6J*j+Wqn?E!)Sz7RtAlDGu%a6K57H4UN-)VcnrJ9|4Ghxy*vz0%M>w#92Nloi?2)2ex~rWY!5y@Nw<Fzo?@l(b@WEV)*jkFF!fTSBE+we>${YFMlC3|Z<?Tva!8COSfL%6uswr#SJ(gUf%i6b)bF~{1#1Tut8&=TbLc|J4Y5y1InLz5J3D-5NYRvuj_buBvE5k|lJFyFWtJqnJF0|*&<l0VAt-!u65#^t0S65}VeJVQjCnqS_B@4dXA49VuNnkWalYRv?i2;>BV#(8usVjbn)HshLglInW;T)-w@14S30JSY5?Osrt=|!Z;6D|f@W|d}^Ol-kPnHiK#BXpQvq_FLp??t<SgoRtFq!~b3eRi75vcsA?N3&?NV;Z<_3@8H-#CXnCpDLK!1HSxV9Q;oA4HA4gNT}z4CTtp+1do(w7-eY{CIe!6?1B-Ihl(n-*AnLM>?!E5Xw!}MX_$nw9J=P?pKlzjGIub=gVpD<QKhJ1G>SejrsU#O$Ci}|oA8)!q*nFz=S45GvrilPsP;<Fj@v<v_MTE`E>uv8OWHu=g%E-Kz;*`?F`0}5mBxIMaV6bMLI^%*^!)BH@qkP|`kd`Pj<hIc5l+^2XMgHxGsvWd_*HWW#f18(wGN8shUv)=f`ag@BIRf@tE-)fgiE6?@)MeYW0LQ9YkCD)c3ZzB(%6>pa>8#jO!k%%dK6W{Bhg!&oTb9(+Nn+|qjypPxf7~F`RQ$C;GJ~j4;C=0SGirHkL<pO3NHxPP|R|d*|)<@dF{BbGDCnf(;eF{-RXpt{NE9TkiIn|VFYJ|o1kn)7c*^l{HypeVq14{xD2nD3b7)2&}1?eN+n#<B8D^s=M%VZfNl|Dy5FT%PS8SSvPRSdJ=jq9YtvbIdm7q(YM8806P&DEB+iwST!)L$9h(SF4g{meK5R=>f@DM$zCzq=t_<3#8L0FM>l`kv)wRPQP&76c2W_+|lPt|2b{e^Ro7+-y)zoxRk7Ei9-j~RJP<sJE9)1TZ(U^`n%eTh^<qs6=7EB_1dJ%KTRQCJ!pl{mD$=o>WNqp1tl3#BEJFqmVoLYVrUQhR43~6*Cl(ef|Xgj}nNOyZKZtN{6LkXTkU2zUs`|qm*g4^fCJgf3c|4<$7b|=WZ9ZrkT3||GEH_~7FAXspoCCC*2Pq8V#(KMqNp)5+$+5{mauEi-nNN?MfyK4vTAoqVO`EBj`H#kt&8d;&8Ry!828#8W#AmiY;$19wh9B$ez;qA!@VlY=Nkd`k}vh1R)jn`|~M3gFu6~OoQtA1HV0`CowB5b@Xn)oV)Ul1eVs@&9UgIsA_5<+TM+9`ulOc5T%OOBGNcgtsZzrp1jDwjmlCW&nRu{Z|$q6DV6?}0fNBM|_pwmD4V@<77cPzq!TvN2=q#Dv=nL)^8qJs=;ytBA>yy5pR!c8mr>MuDc!Y&g5DV;-p3YJ}v(Fz>jALJzLEVvde`fRpsrvxNaE1wGro>!Vukf>}sXd?485qh2CzE~{-_2vOZ}*JFNQBT2B~Jm`Yz6|G$?f<{}89yb_g<adp>C^!#bhw&@e_fiGf1!zMl`2bT~Ekk)%i}hSSsI^rsiNpM&D@~gyu_0pdaRHMp7Y5pnqPPlpnuBFiH3rLErPG*|?B<imJ7T?r<;iv^aceE~QJq!xU4h?Y&!Tyjj&=i60cN6>%vA~?IjLp<rsJQ^^;~`anATQO0LCKVQU`4!cm!jKz;b7Pmt;Of5apZBE!l~miOEGeK2wmoQiJNnuCCXgWgc~~slf}E&Tht?qM%fRxYBO+3;%T$y^%;Ss5&JnpQ>cE7ofd(0+Yc;G&Hb+Wij(2p*2bP%A|zA&#_gFY8E`>BSWMk5BSdqDLL*f^30RW+Ai6PlIu$RIzMXQtWh*%K84LFKAv#=T%~09glkwDo+7x-|3IpMmb+#FG)ji5OCi0$(=HjJWEnzlB+O+a^PGd&sMJDph%%YP85^Q({TL<Vm0AZecV$Vg&acZZW6;5B@)-?cG7rv?yu4z=$&ii|vrmZrgaBDF2rluvZrp?bq5Z0#hVxttb%0(~?MA|fcSv10JUQOrAkTvkNBa@E#81A84CsHk<$}g6G*P023Okw8U(O9DRv<cmkdFk1RRvK>tYXzGYlbA<2WeI90^roK?v7qog&THF+>=3d$+>gMmRx0&2#DfY0kh?!8;S!+wS0D2mv0xDse>B_;jdGX{3@5I{%)|kkelzON|nRDY>65dITjLxwIjr;5i^q{Rh@L?*<&^Su|pRuh!DFG)-;psbP%gy7oQXC*&Ka}wA+9m<QcFNVxnD7aBaRh=yQ(QM;bRYsPC~t27<e7Ic&W#6*VPCu*C06#qP#lIQIHSvT8!E_r*tYII2cb`84+Tfc3F0gQdWg(G2ZR$DmosPAzScr@B6*AmfZrrIC%%)QuW%8TgsZ@NKOCM2%L|CC(CvmUEsSr>*dnUczgN2y8jxV6b7{3-#+MNv(59eH3X2@*POjs*e*Zum&@~@+buR$ggG-2+T{7RS_M*XZV3eqy{S-`x)DCP72}&Bbo`F)4@>NqBnotOQ2Os-@wW?=}OYiS?g<6lRIJOf8S~_N130OMk(8k#8d$gNQWGD>e&P-wDU^eAt)V~cZV8<c7HN1k5<2O(GQxamZxPLC|>|T6FO2Qn}$+hr<6hb(1g8&-5hb`g{`|nXqDbh_zFaQ_88UO3e5a4#Sw3@ZGFs6y%TjZeEf(^t<9@s8}@~o^_v9Z%y10R5K}Ov?8i!M{R3Y|h1_PE+ji7_XHzml3`A`d3*W%R$Yz-Ll~gLajD&q^d@z%Ly0xQ7PF|7w=AlTgs7XxjtvG^a1Qyxlz+Y6CIV-23Nh=-Dt+`>qNUv2s#h{Kx^$2G7GVEp0%d#v)U5HWD4$09wxNy`AKU`8OY<L+Y@Et~+5d85D$vWdptu7(pu|_&uNtV=G?aV|3rpTx)Wu<Q>aUoRa5ok#&ubQO6Guh=+Ag@t|;<6T%rAAhFbV{r?a`OpRsn?JnRSK>Rg~#njyMP_f>U+OqDjU$PWdp$1K_5lTbMS#v{q4rPlZ{Gvm20@m*W+QV$F?0@y|(o?orz7`+K5PVLpje4uyY+GqfQE5dYM(EX^oKA()Hs;;#t;7KpI$J3u&&!H*_3QfNBCA6xW<%b!&!7s}!lvSL<Q)!uw$wIfU9n%Q+?zI-aJuR-DyTD4xfNVoA-Jt4zH4krQStw8HWCzt(aXKfvW^)$E-*1Qb5Qfo|@qsk%>=*AO=xL}<-hT>&4cVdg78j&}R=R*q9#k06eEol{m!igjR1{r;viribETo87m7(-eEAxmjU2SmcHV;xW<++gk{{G(;NpAmC{QO7pg0S)>FIgoh6HlsI5?`|>?G)#kuq#V$-+WIlBT24hn+#M?3yV0wAMbbLlK7Hl~NM9m-aX|{AX6&pI6j_lL`X>9#0)Pa@0vUNS%ZL*uFY`_I>8N%fhcXq|C*2Cj4U-AB-C_OBSMpWo9bm;#vJHW>4Xt_Dt1cpIezyb!~24taXMk_%XR-N_)*Q%1AN77gZmv%{3dP2*^#U#ewJDK31{L4chp(m4|?ro_|snL|fjkYTtH`da30P#0NW0P&*;Hb;XJ(_{jld!t;oK1%V1HoA>&9Gp&4eOKYC5$jH{aM2K#cT0uB;p~VH=Kn84tz(e*1@)EO{=LRbYcU!gI0*E>up2>shQd)f9r#@&sDP-LaK!5WP?bK$%Ck~buzD%<~h*}lsD!)&0)R&s`S$RdFcu@n8UdUPt$32Bh2?eHbONO2ogOeXkxkvy@6xyYJ~AbG(vquk`ez?lm-MU@*E|E_%5CW(P~7fw*}BB{@A#r^5WkQc@Pj*xis_GSd0gm`w+nRDq*b<iHyYWSPQ5o4ZE;a0~@a4L!^B};fCSi3~nhUgQ;KC)w0aqiHQ<GF1y2{iYeL(_o+mlT+9^;AKLrPuD5x-m$zpwQdFHSfdMz~(kh2639~&Doj79J)dq*GAXFNSo@{XRP175Di`^Kp)b7M;@Ns<2JXvn@8&<{z+auuVeTaeNhkw6&E%A1+L{;If^278HW=#;!Ia3fae;ez72*Ye6=0(!R=eFky3GhiS5cXQOrv!0aSIMPxvYm5QnF(a&ZASODRqcbDuwX5;ONlon8t@6wI3uZ@nN3?2bs^V(vmyi=-hwYnA}C57O66;TDD(6#1%o~LDJ0);Oiuz!a9CBvNDM!X0^Zqx*6b5876!PaKL?@mDkFi1<3ju`q}FL5b(uCVKhq0S$R7wMGy@d4VKodC;VzlV##I;!B3lLwNbv&Ar62;Kib&eQ1sZC8e0a(Hb(&La;WB|fm6grT?(4c0znRC<$QR7klrPQVe71|MDFo@0rwlD|jesrw1N@O~4#=ohuVxJ~spaXZDA|bL{jF-DdA=J)a_|Wr51&f=N3qmqyQk0-Q2m1$FdjGeOJu9uqL&H#tUhbUG)<`Qe8R9%XdD2tBA86tY0klr(MW%$oE2pl_G8)b6+oZIOt4)5FB%fE7gl)|7^_Pf+R^rcX0OK<goB>Z#Z>uvR2Q;)v?m7}oo2Jddts|7%vIXZLfl+SnS?)?v%5BfHc7ZdZ&~~|w$|p<IYH=_$SuY6`KjwMdndF&I~^oz9J4Fb`+~K9z_1wTHH^P?{LODtwChK7(Z+8w3x+Sbh}6tPfFpOCQt4MvLx5W)W?1Oe2LLk%#7F4^9t(YB^oDJN3<!(}yoDp1=TEq<$f3s*ifHy1*Els**}NW&U^eMYzf$GVaPI7}E6^;#IAP>TdEFzy#j|K7g_B9>gp6%66z*a%JxHOEMbk4>gc?Nb=RchOp<vnvnG(RlQ(H-bOX16lBlmc|rl4CU<Q~yV&^IJFKATLEV>!^xW^cuE5HFl6$KNy5EqC;>9cs0@TgT79RERV+p$hS=5VQaAtR0Tm!=^CH0TK`dUrM1O|07ttdbiR?WudN`JU|4KxkE_qBNJA#LPk8T<|QMHY!Klm9C-Nz<(pn2epqf=KSvun2u(_ZO9UVHAw+JTN(7JwPF14>_P4XP+EsWpwzQkUBtDxDneA8-5dPwzA(WpZrhF?8YT;|6Y54X$Y@n#}m5-5~_pwPJU<MxHiX*mnAIyc^*3c1=Hl;G@t7i?c)uxHbGWAInzTVDqF;|qCLE+F03R8Ks(nXg+_Y${4Lb2UXXM_6@La`a#zo>2mfms)k6P5U6)v2AfwA4ZO_NKbo^G~iSnIOP$dWL4~BDHG3Q6i3Vc+w#&!GxDnq9!U#Mfnr{*H}_vywcxkYGHDS;gFY(f(RD)dBN@!SC$?V#U@Tsb4o(8b-z$ISi7X*;t8K9x5UkpG2q5Ixx379OV{MTVG^yN14XcRD#3p)<BrnN_CNtzu_aSe=`cYz$&-!_`m<&789P*X7PRl#aWIbTEx--E;A%*0{wZtBFt~15W*IwKwavQc%1DjL2ZU;Ud*b5g_U))NSZk=*TyDI0wZloIaB%kAr;0;g$wp?RKW{<k7(@wjVYjWO&6}+qP4jI8LyiT}@Fpxa5k}!Yt3B<and5E(DJ90UB^qn4&5Q+KX=dTRPAF-<X8KI!v2qVrXW>of#G*=Vzcgii2;8KG46_>;U}dh<rjNS<kD!O}DW~UvY88+$WS!~l8t|)SZ;ym}2o|1<!g(y6pv5JZ`Z~|SEIMJf__!`4M$q0Yf^c>K`;e32>wVMbaBE4d&j%c;`{TS&ocyI<hlv2hM0#LuLiJw80N0!GfUi!y>{lYOU&H?^(A|?8A{_0-4V(>Jz=EO=^G+xh6-3W?<}kS?#t9}{*t=O3#ME1KHxn?c>J1z&iKr89bXj|G#`{*YA6Lad@lBKWSqA_~KsY|KI*)Yb;1nE&31kh-oZSspQ{M;|TSBSUIbb8MmOt~@<E9}b6dxwZ4sW;Sb))1(q(5@vwzd5B$Sfb?&M^0jt?>(V!I^zW{CH|CV2LNv2wSIy7~47am!mlFA$)jw@30lfST{VaHZ1{JzQpw~J>u}|-c@5bQg>&c6HQxHwfd55P~`A=H0CK^xV(PEhQTlzf78-j*CG6+(fueN@mv`XjH>iNpKkhP$%;AuQyd*QVI#2b5)kpB*|*)2FZ7Cf#hc{d4rM|036eoiPbr@+p@4yfR3A4UjF!YBX$FJE>(Z#f-IcwLqHJ)C&R7mwUFASLH51KWbLEP7p}6azqmE1i^Gc*dpqUM@LAcgs4uk+!Z*o6GpmB)cI%Ev?`NX!Y5KJ(-bh-h?NX{Zr0nbp*9HKVFOwYWLV4YYSEsQi4VR5hvL>d~=WRt~33{!S@9QYYgku1R~LcEQE%g5hrkzdp(U8JW#WdW%~-y6&)@iAjzU*p`rD;yFI@#zp?$SRSmNNv#g?C9yYj+P9S|4(7m$PXxFDW)fvUH~oD3WXLfsHQc`NTWt1TdwEwB+ulIn)}#+wcUx-ulWy5I1pEhAV?HU9LmAzSXWYKl|<f{^i1xxgYUKJ$z)ah&4?!XA@wL`Bj{n-cF@r`=wGT)a)t4AAk!V#0lNHQG$?L{)}USveRxrS;MgeOEJWnC?U2gm)YY^W`;sWiU9J)fWtu^0sG*C%Rpe?arp$w$DEPRO0`nFfO+aw5@|H|hCPr2|uuQEs#vRfZ5=wfVD)+f_<d0v|6Ur}plPrvEK1B!9P2iRelDwQ|ndX2JpCvlgEJkE!Li+_$k4Dxlb{@cnU5g-?@$4;F`<GFk_ufX6cK29w<GF}i$B~Ixh;WRs(Bq8EmFxe&;Cn;GLMMcl)+Yx_N5KNHI^pP}jvGM%lZVJ}ne8x7Sl$E5HG+DeB)W5s!4j^;2q=U8m+lV2D1AmboFnXaj7^lwm|{wR>JmQE1{SA4X=IL7eu+({5m}8*EP>Bxt*PTy5R%_M(rREpyfXlIGl8vSSufY|)F3;$?vB#Nh8hq2{QIA`xZ1dzOJg-ryX##oJaiF;J-^=ZJ40Gzq+J&|;g0$@4eI(z?>eJp37MU*KF$%89lKQ6&qNY))ss^YIrCPtLGUWQb<r5|G1+lp(5qUv;_T|dZb2)fq2QxkIxZ8Na2luBWUY{3;?Iyj2auqv2EJDn>lyurDQB|>*l%N;gxMQro+oG-H;jb;Q-*XBC;xn^tg1$11_6n#Q|<9_WCWCqQyC|=s!5CWEdUT8uMCnPr6D`K)|;_FF3~)EGnDq{ddX_Q$fjlE?}_8Vql8^LhJ%280lde>SeX{*+q$M?s3>p&iKPzc!K2-gV38zb$#E7e1?763`fmfY!|>Oqrh+M<oX01#`VZiUJsPPw09nbT_a^LLGZEBVG`2#$Ghr;{zWbZ!*D+DZVul(Cj<f23LD<%Q!!RQWW`a1)!35Amgu$$<m^%RbF{VXd#X2L@b=>KY0&zi1+i6%<>0%!oLDGnqxl9BXat&>S@Z>=UpAh`kGV=R>#xL%MG-^5516`2GE0Co`nRqzSQ%617LnDJlXlyf7YB0b*34$HW(_h=A(K5Xy%1*1q8Yd4Lj8D6m{^LTs0w9w)pmp!pQfDTt6m}9N1Zx;+_uYOa-tyLP09kREd%z9x1@BmMy^D%D@sf(Pu*SqA-Vs-2;F9Xug4cCimBi`Y*1wi?-V6Sq_NBFCyv(T@l`0rU_CY2|Imr=&rMIB=r^q&|QS)dYaBu_#`PY}LL3u0(H7BT`DpMChfCc9*`>Bvg+9iSQAbyXUo_MI>VgV@>y!t^dkix!ltPK%*wIO|%Emx=`xZ{Y~qo!OFLkyeTi!G+Nlu>zPvp2!!McPU}jrJRmAr^ct<N?zh2^ATWVJ=&S<Kal?G8zuY#I-N44~&5PpU_JHR;Na;mNz;p5w3J#p3M;BKs$PfhOK!H<eQ-=RyJ37mwufR-9%JK{vV=}%i%~Vnp_2wf(*H?&@Zh1{69$xq)WB}b0Ks>WosN%z@6PEp@vkxX)9_GSKj12*QV^?Vu>tbq@HcYI2a8Hc?2w6%$PHHG01j6+lMkp{HY5Q02fPAE>Iy2Wg<scfd$+X<?xwgQMlQOyr4~s!st3CNzf7S-hI4!S1tmOz2qxfH!Sx(L7rW@w6b!N78NDaH!{h^125kHr^7wjgb%vTM3>->nCx*W3OF~PVVaIa(J84yCb660$$UL3mza^cP*d(>{Q&3!f)PF(0C)tX3Qq=rA)DBl!OC-npz&)2ohc=BpePJz-OkX3&NQml?gC`Q;}tm<kza{-RSH3!dspQ(Jr>@hUC2ISlGJhI*M<j5XJ;Z>UgTD)V(df_7Yc%tcA<<2X9&R$jp3(8>j9rqKZVvH1X(7QO_l^%($FOcZ?n51^KC^Dwn14PRU95}OZ-XxQ&cq_z@f{9juCE@_yVqBC|ttS^5WO`Fph+bGMWcNSD8<R7J^XR)Qy|eK{rs$0K-Czr8d|TK$iq@wVq;1Ba4;Gz0>Q33}t}feQ4=3+a!|Y2^zX&l=ElU&z&ik!^`)9wg9pe=uw#km=%0O%AvcJ$;{X^dYfeA@;k#(GXzL{J`IH578v)6Sqy|GhPJIV>smY`E*cs_wCvW>Xk3|ql5M{&>zf2rT*EH2(qUv4e@^lHO9Y_`>5(*sPV@;X49L0*vW9Dd(qBsPDHUEev{&H$PM!!QNg<Emc!ZZ0ik1*Re;`5<7zCGv0K$d3+D1%#0~@&~Hm!R|gzSM>cw}h8$#EtmRMi@JAcZ*ip>^=MdLO!kJL&PDi0J5UrqCknif9w)|680M0h@+$Yz-w27;T{(_&Gx@l!?gC#W6o<{1PW(g8Zf_D<k>0dh(J+qp{ln6Bf>wLwOlnRd-ICk@{XL>PrulICj43)3j&$^r&&NAXj)Jej%WMQ07YvDN^<lqZP2rQvY~?eQ$*@A_ted=q#(IVOcHa@Bv()tGee>gb=OX;>aLoH9ywq6$abQjix21`<Y2%xU)Va^eJhO)mf_SzRoTgTM+YA7x<hy)cLbZXI*0I!z^4#49<~OatWfg9za9WGF!h~+T?;_I7&y`iA~XL9yOK8O`_ckS#fzGf>(CNvH;wp;nhl3JUb_2Kb<HL0K=G$6{PovnUO4(r5OjWB79&}68>sVsRCJF{n1`<iznNQwDqiTnWa>j-q8qsAH8AuX5Ui#QQwUCbG5(B$jw$rW|!<g)rm-#pl#ReZDmovfe~=!wpSLW9%OJ?0+UVa9>mxr9pK)G)I6k=9f^c3SG<u}RV0j^gT6DOYGO~Q5KC+TYbnESFXtpkOnE;0lp`p-7dbn_NCjiF5sQQ;)^W!a>#YVN9pQO0Rs;!61gOHsiebaW+-fMW7uz3|qf8(eF-xc<?=T!T+2HF$)z9>5K%ET}7ZJz#{-NT|KI3|u#yX?YxP^A@aQz!Wuo=L%3VLG!NFJf|hO7WJ!MHb^e=N$<Gcu~6;&IBp635H@5ETl?Q8>=6qnSWT9OjV(WvUm^n~0R3SNC_e*#Myoj!#D*`bcAU#jF0;oXo-X{&XteWKUs_v9L(g8QO|$GH0QWM$uFn&pT4b?bFUG<D5@@Tu+;a8L1x4fk%Q@fjtQ)iXtnhFkG<)C{TK2hPq_9Y;3>ig>4R=K9cJXQrjc{guXpmW)4%5>-29TR1Gd1fOf4tJ-e!-_UIeB`U98jDGFFWK!$$zH%~K&eQ|IVf?8dNKcAX=2dU{3P22b`OBjPt@CqrqGVesD@dZf?5G>bdjckJLKyMR-jLWJV)$7{|EcbH%Zf3)sKh<%yN;(iXT@m4w0=*qs=Di;t(4(Sfd%VC2GjS7WuK;Pwh?vqHc3U7e05Hd^<D8yYvz62+&h^~MYl1vOhb&9y$Q}-Xs<9@Y9+7|-s|il*2W<w#?1!_9AjRxPmjLSVLC-Wo!j_YiZNA(V=i)2CnML;r&nF6<Pw%1RS{&iiokF0o&k(iG+^`jE1U2-V*NZtg?Fit+I<P_Nm$b~cOaYOLc*UHLc$vRAqg5QDq<hw%w(BPd&Gs?E>Zj35pmV~^#4jN&E&Bj$IHoB`5vH*SZ%=}Ivjd<m%<xI+wa0Eap<NRUo@saJa%YesXoVNes5O-N<P5c<=CZ&tC-oHE0AXcN9}t48{mqg15AOdO+W&Pt80aV^>Vs>t`HVD5RHaXr<)_O|=*<;=Zh=I+#xT3*w=OUEGC{ca8#BDkKVB}YdB&nwVpC9*^^C)B^0(V-%!Tz<Wcf(J+yXlJveARVU9%bvG4ab~*x#%v7{#Y0OVer`sEAR6d_|{$L@UI2TJsylEA1wC+;tukf{vFiTD_#!&NE%y2yS1gm<Mmo%+turbkz~RYW&o50p7x?9F@U2{Yzeu^6;}Xc01e%xO1JTm;HwjR>ETzqx@l&yXMr)6j-rrO}$9s3BVw~NfKLEQYqzw^J+OT<g#y>HSV=;a{2N^^xXLkDV5!t###IyRPq?R*(g`{t4_&kl%dzjuCe70j3^?Yq@G#_uYa&fz!^d0qQ*D`jINBa$(dC9lw2-VEf7Ioux*}lk04ru9A_)vn}c4)FfZBFH7%_8A}~brl-LO;6cmtZ10l~^Di45NCWEsPE!q$}e|glb({)i3<)Q{oN2sjl%s{q*jP7#;ps2_m#|G$G{L^t{YL5*-r-=w&cR`o+CbYUQg_Tn2D#nU)1YdYiG)#2M!0^NK7&Mh+`8H-cR=}qC4KSI(I!PD8O+<1}m(QBWdQ+y^+|A1DruBxXRifvwKEgau_vvHp>Z{i(af}?ScANXR+jeV;;P|*TX?>V0I73(}tC{jh-JfT%5^A2p;oKcnzr&W^XuL3m6fdG`^dMQ0g?_H{0IffI9r|*zwe0LXgly&edBn_P-qx|J_^O1{68WawXf7KC&lA}YLMyl*85?K|vc+w1>G6X}Cif++B>XHGy8vjxdfV+<nl>*h!eO{V>P{ZVe5XM=L3PO!^p;l$S+wwMqjo!fbJ8QcDvhqWZ@Q!UjxCLC9S$;7k|!-t14YZRbSs+6?L2>U%$CjWNN!N<X7p7#<K;}X+vQtj6iljB9J^7An{XnavT+Nud9>f9q)8w+aL3Av5!=X|>I6do=XQ?Sf>AtjUdIFgW-Ck?YPcFe5ao3i>-^P)LZIt4Xd%}Axw@9j*5-pQFmbRbdxeQobPkPa*BC!TwW*DIHnt5Y-U`SbHW^44Y7N^e#~Sr?#BTG7LLI%a|IoF*gm?rKp4h_e4<+}+np#gDO^7tHE?^NI)s8{e@rVj(rP#k@A#fv~Te>KbuS2TuGCIzUOVj&F3k&6;xAKt*kZ^8);eCG<1;d`qSPun3(2jKWSLeqBK)JsSlhpObR{whZhp--}D*wNNAH2UB@Xojmda37gSGe<xBaS4qxKkklG|pBMI|p}8&sNq~+)Ht%z1y-`d$NjJ5&q6Vinx5tobv0tqs<%6r+@EEfZz{>oF&7(H$0P%uZPd{87ROZk(zoM*52W#C<Sr&X%L#YFqB+n7twar3<d`)B5GeqpV!op+B@BF)M<C1b{DY3Ge26CyaKtX^TcMn!NaD2eJX1}z!iQUOW=)T9!u-;^QLfKjQ7|a$NufgGI`;xdFop+W$qBTH>REWe=4d0^|QVT4V@nkz*AxT9pX%&u(YWcld?@cA)q>Ajsr%5N}B*5{B+n|<Ar=QLV7%}_8E<5&d(+kfUQvIa=4hI4N{wEOo`^rWXbL!ZVcXHV89G^uN012km(986h=dvZ_%2(0x+6A9E(i6UT_;!eu(|bq<Q$zyl}5PaI!#qFkhxGk1@~#wy3ah;Cl;pqVpk9pGj{IJlM7ETqtT-#8LB(?8TdnTjKAKru*?BMhdrzm&PffthGY<$Wf_|_@?%nMO|Soxtd}bR>2Ybgalr7C04pUU%|+U@~wN~L7KMME%p<2;e?>LucF$rGTzzOztbeW?+EpJ`Ud~$PGcq`hM3>sK22Se*41}Y5nIi0lW+wNaG4zTMF{-#MB1d)IK8@Is}`P5-)_=?LP;s4drfmZCO^D?nb-L}D01xN2GTfTv$<rUW+5IMP|2L>aa5>`@Mmvb%~KRy)w(JZgj^>+Z(K|w()?KRD*?Gc9ro8Lcy690{|<uXz=g0x@=kkd+48UB1Y<#;hw;TaH{z7w9CMaojdLPce{|fPAZ%6ATXI|qjr0FzcG4X~@@9@qsb_nVPyroh-yH|3jFm6G<g)jHIBX;IBOwy%Y`<z6JMP#kOY>?K%FgieSejBAO+frbqR!S0GWS%VIFLQL00J~sjL%mT7p+%1A44ZM>T7wG;2CNm(g2iUy!!v~L3V2A&*l`k?(mR$XF*c9zgB22x})>yof_qY4KFT%4j@A$!Gyq0QtE19o~NK76=ck8oPJrVi1IxngCTIHmoOhQkpJe#2V)*l^1_BoldN6dT%IJv<?e~L=I?W!`B2GxjISNgqap7CnIK{(ok4cbTmdx72T|m+V;h^3AR_Tt&Mr<9sooON3TXDmsy%Vi8FARGCO;m-#dmA6>j~!Mh}p}I7gTAWthDoMDan|GK@WkLR?J-S1##JcN?MZFg53`F;kR2Y<&5h69l`u7NL5K;LD-XhhMI8~C)t(^_RwLwQbQ;WaGK~*MCGv#NHv%mweDe+QwvmfoNcI3;~5}*OpGbtBsie{wlPyEsUdt~g|sxNmC6|&Bud`O50d+@?DTzTS)pOBh4|;r<m4B(%Eaw@gBw7{Wah<-UwQ~LdkUE}>+f2HxSX>mb1WWlCWDpiGenaCoKS$a7?|tkVwAr!ZfwA~Y$PQ69kFS=)-#oCJx6O1SWStDQEt(688y7@=q<9Z$vUjQ1y3d@myxLFMAMSZN2D0T*>Ne4as!-In&h*dYq-$JVfM@FkG-J6$$ACJTzWtl`L?3ck!z^Yb2fn42r$OXkXS2&XR=*VBJWiDH%(6n<`n!EGQan5F>E6!PQ(zWo7_76l@<$sS!4xl7|oAiDyarIs@5|#HY{t$9~@8O5bI*-(Vd}*hRiQWK^{4pD$+)4C!qin<`dC{?PdoOqf7Pcsd_!+EpmkXz*;%F!rn3Tdm17uH+G(bvi6r)ZwN9C#bReS2f=Lp$!!6sW4g~9w3g*XIiX95es&2nXag=_Jqk{c3=)BaC<`q$tGq_=0n=k5N=sfDMBa1jYp}|z>Pn5$Xi$fzN0uPR*G^2AT^yK<4P--hc-X(KjP~%Q!ms|A*L1}>3Bo&#>=Il8lA$l=43w{v$bQX%YBCb768Ljtz*~yss8fRZy4)AF?av>xDMFX%8&zC_26bl|2OuDeYuWVbzlv78EVI`mq0<N-65k6RR<1!Rg8d1&cx!M8#L;=KQ^IGn6SQ%!H&9vPEhX4)FRsaft|-p#yB0jWR}7uMTYpkN6lHdg@pzUYNNcA8jXqEEv?xj`IavRbA+!TcQhR2ToCMIGZq1xZ0Yc0zRim1>B6Xw#T`roX{cBlyi#@x$cm=^^?9!mGYY+zG%?g~os;}>Z%mDWUzEe_8a854&;)YAt1|eFok>K$c9=J|-7*%hYtR4>g7uMl8GRHN88>)8{ba9oq%+;SAPfe9ji+_63hh)<v(dqJ8URzBOBQ`&YSmXW=;Z1qXdTqw^iySrePqHBr?Pqe*vUuk$s)vL(3z11BK0zN7^0t(D?N^#I@jO`i2v}bN=p8A1y$i1kQd$hFsTO-jti^e0AgrZT8*-fwMKXv|7;I-{tCw<^SHXS}!Tvy3hAzi($m}#PEQyv2J4pcZgX?3aP{3RB``JO7x$O+GT~1!9WlD_7<qe&0x#rd1*lgt%Gm_THP**swHI{K{iRB9&bJN@QnL_tI|ESQerL!|pt*7U0<g-h6+C7n*Z4@Gj{*-gH+>ii#<IMMAL0W6g^yGDazp@4cj2xl;^Qv}hVvU-CQ#|K@KCxJi0L}FJ%4L1H=`5MW5Z?~kkTQ@fIq_Lu5}6OgsC(nqX>N)NcHZB9jV03A^s-|E6oW(m3gj>dDh!eX)<0>U1Po<kC;UTZM~;}$;gH}DS!5I#8_b#0Qz5=Yb%ZI`p^0f>NL7lg2)hnohD%-m#<W>c1X_X&#*A>3CWni+>5YE`lA2bP29aPrSD1tyN97Qe0TK$WamQ3xk_jsG<+q1)2k+2U%i=MF9(#zfD_joZqG;6k@gf6$VKqY|XK=hrY~k6<1J%uDTG%6-K!(Bxa)>k7UJ}G-HyV&3QJqRahJzUcc_k={1E@7@T0&y}?YCC)+62;9BApouA}vJC!B%yEPVTv&Wtvz3B=+$>MM11+9pvw&td7RjcMVPp$XoMtGy)pb3Myfb8I1h#svidC>nQT&i`6tNh{Q4>OwpPjXd3R%i5%TBPqZ-%Ab9`}<;QKmh32*g54ZhqH;eYgP!}aT$;pD8Du%XxVQWmLF|6@$9KTlcR~E$;Xm7rF0gY$VLem;e#C*ThU^iY_>nv?K_TDIl8B<0iN@+&R{xq<<i(?W6t1+hh`R6Z(@Y2+bM25RYP@$HBO90aE&RrhDt1S{qCE?)ey`{B&1UKEQfml;TJ6_*^<2utXn=b4_#uDq7EGvuho*z~j<9#L`g?@%FdIbvFhB-&zec+9d^Ef6;<rfvkmC@!s!~<@|F5vbaY`K8|=#}>^=U*zH7>xsz@=aA6!1=MF_c?8s)h&cu1F;gpBLG^QXl|fslfPD%tJzMGoS0)!6`y|cf4*NeMpg^2v=lx?0^}8v)!{WHJae0h$fbNDfj2$*Mz)k=(B(qd&Wa|yr9(PS4Ru%z`O9?y)$>s5&&hVW$H_+TUc)`<i>LHXCKQ#%dU61xe5zc$%^uqHmLwUtvU7{P#ux^CzV?(NGBjYfX@<iovh1}3QebsE%Q0^m<wR8)m63XxbC5L}YxRg8WQj=pIo1y?$msV^dRU^Huf8mIPz*(o`ReSCm8M)Uxkv+%vwX(dAu_}08u>R0;(!uZ@P2Rh=-y#&B1KbA&YH^v?jFTqagaT5UHlIBEu5nwyZPOD$CE^_I~L-96uZne>$4#hG%sSi2WyaMwAUimni<s_oh2PPJqNA3BiBls5-t-320O5N05U>0(pI}<Bm`tAmny*ru8-W2Mh81m^6AN81eV^gDI9CX8^QxqB5XEzJ`=#<F@Yo*7I&TDNB)^3rJ9rAPP6`U$?96>Nj=0t@>>`Lsx3Djgd_xh19x^n2^4s*P(>6PAU_M`gaf`6+>r2-z9EuLPRMW0X}XpXN|q|+41h9BuNZoe_mJ+9@LI_ys~j6>^JE8%Mb%IYlVL{mPv$)gu_SK&Bppc74TpsxlabRcfZ4*bvl<OhQ1mvVF$F;d4j0lYH8{T5!{#Kn1s(zs(38P}C!M2+4TR{<Yf>qpkct3w&J7s5W#t{P__Hf5f6Ow}`qN?`kcjog4=CTi>>9|RJU}}IwCwI|4r5$h8p&w!^Yv@Ly4Jd8vLI04DRbcteHs~a+JV)(zM5(Hv%13tR8bXwDuT%F0t%pj%IUEVmw}gEI`##2L`7pAVO#HpIp%7jDYWgB#^W>0`JT<#Id2AE-SIu*Ld19HaNyLQ-zxcp7`DwY6>A<0vQ!JsB#mkB7}Wpm5#w}-ulGXOIo$4weWCIPu0)$vVk8{mX*MlVA2s^mLzf527Fesjb*B-TaRTR;6`6KDp>UeP<NnmL?1bSdk^4q4g_*K)lvkpkO;VP0fQ3&u3ZIL893k1Ok{7A5A0KT8rWmU%@_L(4>ip87W@P0HS!%r;dqDKzJd;y`qrF0J)UreEuQky1HRM<9!?AOCB)-vc-sm-(q8!Ia6S-$Z?*R00x;wnhvEpQU{qlia)tt&0fQs<Iq|`kdIga2AN_JEAVgI?}fCO#$LhIQs^cpUFdG%4tR5oFL09Lp_2n8uHf*-*G$0WUac`mX1nLFB~)$<XO8K|4%r<sjSPU&!R$>~RZD)^eub#>J7g<*L_kB%O}p{U0OZO>y)>_FLuZhrS2&dI<=#Y8&DXLO!?%3$Sw9)|zxuLl?U)Xd5F6B#KW1AG2dnQtnWsB3X1cP{x#dR0;uqB_WW$Wi*wS`n@Yxl5>Lg)vUi-;l@H$<?#=ex(v(vY0`@X~AT;lD=`@-o`4ASGzI-n6724T7Eo~xV|j-tQMFvnK(fB3A9@aPg0MA7n`~0$J4o`5->ZNrOtYx)1UEqH<zKHc8mK4jyQD2uN`JMkCdT~Xb>r;CE~yJVsNX6i|$*Xn-ST}qt%Rpe?vFy5XfBW#XnT4h0Ivs#x*-DoF}{=wG#6LB5dW@(~u7}aUf+-dneST|0Rkd*g5roY8OptGez;t{ALc8ypt+?=$X1ZzkxKbmWBQ^*gy?>x&vL*Sepj%rZ^rKG&t>DA-WHnRVPK`3?JYcoF*`XpxQ?NL@Ak`@CjZRk!Bu&q8fY2wuUK*1y-qtn09uoE*@muL77r6J5eg3|I&iGbs`@4Qd%0hP1rxUO#caw04VhFXeqHNtT3ijK0E+-Ms0C#y*9mW_rAa-ns3~z8WN6(#8Cs;O^9&=x`OK(*4<#lOIkv9b;bgHG}JA%65Ai5C8evYhb0FXc%?*AcgXg#Sd9v*eVD8%m>71GSg0qSW*^`SHqKH&?h0#fbRqg`vE?qHIXA(%k@3lQC7mMv%|ZH1;JD}(nYy@CtM-(JXxL@_Lzi`*I#<>y(2%>y)I#jP+Pi+up@#cPJi_A!xn*LQPYf|7>?gH+f?xsmxrPaW77HVmfH_B=BzHQ^oEB`#+sl)|%d1M42D8RAoNx?+&~Zp5aiTBPgWMfWYg&oIkrF30QVu`{V}(&1vdK>-MYd1YMJ8yHZeteA!EFIRN&92f4WaVlwhoB{*QZ!8YbEd6<D!s7pTk5xlcCjgw+82$QWD|!Jt%DZw%e2|t_A1Ft9s}KIA{h3N*N#{x4CAT8kkKa$!0;oI2}5~32sD|gaZ*`GGWvN!ssDx?pR`I;p8(GBJpoS;ql3>vZ(;GGR&?8nU2tCC+I}51);eTW%m-L1TxSU|0sSSzUf0ZXotf%Gz&W(PTQzq{JDB(vah;bIgi*Hyz5I#gF=vD({+wtmGuif(0!hhX<KJ``0ftJ7Dt(uDJL+-!6L#)Otv>tf0aa9MTHq+?mtV{r1Cz7q_TpMY<t4fI7IO!iMUPbc}Ap-s21EovHi@-nztEZ(H~#;givgz)*E5$M!q?Vd@L)$zNs)kmxz8Snv=T?HPV%`U}m)9<b|2LGF5hBN4%Df)aW{uZmZH=ZOSgdqs=~`L<c|9-*fX`s0AU0vjQ>TNK-9MFI0`KP7&%5C;0jno$j%xwZCXvns?VZnd^BJOh*FJl!9AhI)Z$Rsv6szFxmLzVV9DpoxmHFDj@^%jC~9)?D)A2b{YWK30c9KEKF+RBP?A(q1@qNB@|2&UUI~jflsx2iV@)zKPJxxaFH?!UIq8*Q{q6}62=0TLuCh>SBKsT1*vjj>26YA0}bLTY#oB@Q0g_$CXI2-cD9Un#Gqa;@Y)4;WGE{==rS&iMa1wa5x>_eIwhG_3s!|wj4_}{6CIwDawZaY(z%54_C+w4(|Gi+SQ)_8O&%#WOS3m7atjEh(!}&)i=y)GK=$F#+lDx!j?vtHMRZBv8GUw&Rl`4UD9wpGY10D>W>2tyD>I_&-opiYi=VlfS0u4jtS%u|o2XZo`nIQSdgHK(e|kmGBRE_@zxPvC<U^B#@LTo=HRClpVHa(PBh&h$2qs62RWcZ&wTm&qt4_(q@0cj0EHo#l8n6h_%(bX84yUiJxejwY4pFAcfx6aYC^V{ogf*~8?9AKNlYCUe9b)FTzFC6?xd9q1k#n;W#6&K`AbiG26S?9-72OZilm0XyQ7RVhSPyasxIYVrCA8wk79u1=kf|r+I|ZatlJ7vGI^=fP6to${mI#pz8gSy7s;QqcdfvL54sZT_&$=3aB%dacv(CT1SCoYDTjRz{9BTCh8Elo1BCSP8H4r%S=@)*qmSDa3mNy!>3&VxP9u%&Kw$kJA1Z3meE7D+9Qb`qb3FD0@S(6Vt(#tb^o%UA0)9Ws4k+~i0qFAtNTOQ|K8vZUjvfI-0005W$;{1+c{O7s@r(WCil7de-7Bp=F3^?sS%hMMNAkeNjF_~Jqq{JZ`)OdpJ6rMcy-H-$b*-fZBra&XpClAr=8F!(_tA;2)97#f0PW-+H0-H%Ald{+7TSZ3H2@{Qxvxi1`Ovs;1&h4e|LOeB!DUxT;UUybYRSw=TuKNvRkUX<y%tAR_Rdl2#4Ls}_<bl@Oo;3QxK{uNgU{qop;4gm?upQ&QY>wYw0|}#pKdf|~qse8FK=R#vS=O_d0p~kI_p>mXJs17CV}<NtoJw3ph64T=!0=Wbd-?3)4I3c{Z^Ujh-S$^ZH84>oKx4fiX|LJmY;{q2D^xGpD!uhV>U5a4nL|;lBd-8{gu(clRTC1j>44m~-`>L^)H+nu)>2&^5On`r;p1yEBzBcWk8;*>C&I9|7C{u*a40;74JCl>TD?>6_$>CT8aEi-ChbiNHg$fkLsroVl~?S{X=G~ydRld>sMmArk_(9(_0`3k`tMKV*X@2v=m^B38ZI+z<~*5u%D8<H#EumAsE5>U)Jq|!(?TMPAVZz-4EH((J3q7SNW45dXh&W)!t&2xL)YG(mW=9|ELl8d`%0$m9JP{bSjMVkhaZMXn;qX@ZH3#n)=>dFq_z35fZV9gfyen4T1A}bRWaDA2^E{IDh$!DAAe>k1nQiBTwGUgL+#HRTNos6)u@+6VRi9RI<0>x=bFklS-+PbM*yN%cRpahv)mpB$duw#M9F-cY&b?fvj|DQx%`~0Ayc=n;Ia}f=Qs4{yzC>Tz>}4tLrr~=%JtKLge@}-Zq)`@is{8|DcL5Ce9S-G!!bt`ELEChARe=|5jm>W1q~2`(;1-I%s>Yyz;OQB6oLwXGjb_5R}$&qjusQM57&yeCD^l1`1->8W$C@bCcKv`xvX5ml9=aB7lhGH#8@bBU#OA@e{BU*E6!dlOpMDwvNdy*nDkW4BX9_H-YdFU3=U4?4)hp1F_)GQ&|vQOE<>P40bEY1hj>vbd|SY;Y=m7;Mu^VZIo!v)5NRMMP;J76s1t83I^W{bYNi~`(aI*R4BDrg9$?0XLpnSVTi)iW73yI32a8H^rCtI#y@2SkY@Q89TC-H7FNAMa7e=l5*kw-Wzkq7ySsvn*+xx^#@&YiDu63oEX(<1VeMZ^!L8G)o?d$b}33R6VGUPHt$o!d5(f=5Tmhw?zwoieru&dENQr6gDhcd*fa}}0WsT=oUxiYC0yfPKv7Qy;4K|IMafz>M5ot}n4-w$52QDGT+1=9o^V@4G)g|+J|$9k&^EAs&SXAGH^(9x2bB3lh+h`J1w8l*8@hJU4PVvCb%1LVL)L6S<B?Oh`D>SUapLc|X2!|!lV1;G4D%5EMEO=rVYw`nBnadR&PwdNIjO84uVrR7sX<~`Y(bAVX7^la`)d@~R6Wv2i3$p4O3w2osTWBhr5a#`!0G{Bl(44>XGVpM;TX+j#|=ugZm2;M#DWXz1AgN5=Cz;f|Ch?t}XgC`3S(*;LEo32~ppIvi-^OJ>1NK1U)squ*xvR8{ecCteoMktiVTTj8(gw@T&MaCRI$!q~c-mcRUK5|^kMxSul@qsiTh0sUf6>#2K0OB{L>KBu7h93pQ_oO~-JI|-oNQ6O3-%IqFFtZ88b$=(gQF2zWLx)S98Ta>7qoK<wUP|iE9cEn;p+#U5NO_FkhoNUFxP@|gwC8Hoh?v5rrcj4Q4nRfx+CW^WFKEs3;>@@C^C-Hld4``09(k%oSM)!j7vdvF3~UW#W(pUon1`WBP}63i{B^zjkg0~KgH_5Gl??smOd_}x>S_V(%vG0m0>`X4;%i#B1xnE}35wSEn%%X=@rsaPBuXoEf$wyglOlc)?J=|c;e%R#T@%<vTXBhJldalIHpPIh7kC_@S+nK{Y%PIb_&1L%nD`mO4q$;PhWBB3if1~Q9JzZRidxqwD}z1iK^_-B&eC$}Rm~-mflLRznG{^r5q-omsGxmp)t=}jP_*WxVn}liw&kDP7e=P7CMdhd#N~)0GmFJ7A+;mA7Wvx_KlzJx!g9f9nnZ^spAfzrTaP92g_Wgh>8MFaM)6O*`ZU7&hkF}^Y(8%AxXdOUH#Bc)AG9lF0703xc6qv0o00(t!6@UdXs+n`&r2yZUqE0Ux@BEs?R&<Ele_}IV?NL-Z+}S6mYIf>u0W*=j!j`#Rv~H025u;vOtsD$@uMAE$9Ax|d~UT_FeFkG9$8GWdIZ}N5hhat$q}hlMM7ubOLOi44Fs|M40IQ^aYuzk5X>Uu=#Ag^iBh{^g8F{*6kv5!^QNBy^L{rp@?-VJK$IqVm1s%tvib%Coe>hhREo1}c#T@^9`G7_5u&HIQU|r=;NJ2%#gg_fYp3W>Uy-3YPJ8jDvi-R^7p3k)!~jWKJi|kxZa{v^OY{B>)p=bgF!l-Y>C3qV?=qW{J)Xa%7>*>Fp7n_N3<|}^ZVS6B0T$=@H^4?-*h<S%;<1zjJFR3I-@z-<bb;~fRs+HeLrAkO6XqCH;Ut!AdH&m~BwHMM#Jz^8Y`_kW!`2f$++e~`>m^Z+A$<1?=b=PT#?I}7WW~mqZr5DbZ#ffU!<lEPy$4mkSi~Zjy8+hTqshCILI#S0r#Ph91lcZF@>ypzS+wcLh6P&huu<j_`U{hE3`f&&NKVQxa)Yn0UGo*js<~@6*pUTPxLf;g`GH3J*;H0wMydv)<s97R5<~_G6LbTq#^F)m=+aN6kgr#LpbHiVl(8e7E1+#?sr3p6!tXs)er{2_c;fQ&Rl`O~qUaSJHqi@vb#m-twooRU36m$Yc%U`GY9*tbTm<uI*u1PxI@&AZ1TKR_q@3N!{3Z=M%SI(|Q9r^b0~UciP$X}H{z`+g(fnTg<f<<XCqtOz;WCo0MX*u<%%9p<J>=3RU^0rI51WU!L!gK=^SoD`4El7Hjms0Y<mFUUR#w^Cuk{dk6vqRdP@XUEn1H?nzFmj1RbiQ_i2vT$>U6L3WM8}fFock)D!!5r*knk5lmBZysA6#Hyksf9x`7lAT^RhD{a{1MzNC$CV;7O^nF>B&L$cS})TXBs6QKr1!i9}s5Y)P`SpVgF9{}X4n-f+KnZQ1<l^ewJIW*Nz6l=xI0`?GPiQOp55}gCKu%lcqQ;uO#(KLHHRgQukfh;Ykxe0|9B)SEaJMORHGB%yR($2zM9s0BZatZ~HwX*q;Q%C=KO`XYYkYPhoTsTQ@*=#maG5VM@YE=`OcW^j*8K+?isYHovSL5!S>kF{G>*}CnBN2q~-vRlrbRt?sZ8Zo=X6eC`X02jC<jRiLdo8`Sc<X^JiTAx}f1}I$GtyX6Q*8j$GAa`=Y7&0fJ-;U=+!CmyDJw-ti7Oeiy?*agS>jbl$O=RJq23CO-IN>vG$OqT#Yn5o6laQ8gh*CPS3Hk~hgu2E7#^lZR+pjd@IGEa88$trY3AUSYlj@M1rOtUu^l^_ypUcKRg-E3Y4HCHrJ=t_-k3)iv(*3=f4fr`@)F*dS^c1yl9AbAE$Aw~Y1cOS{6bHDqD{VoVDb<ACZpKy7T+clyE3g{*g<X{^qh|cwNKfNFaw|cAV5uxa$$rm9*r_U(3ENFMi<Y2R})ZJTO&L9G2Or)&SRSUxEK>w!9wX9mrJZYSYyZ0&-~rf_abkWi?i^A8>UlL;Yf@I3K`iES0?X!^9faIhh5*9rb8#Jv+F|+%WVab>!Opq#`GR&c*8vaoyro}zPRmBMe1D%?+o#U*1B}~e4R6@1Oz4-^gc4H4}fyE{<*euZjc+_icY@gHj<t+TF7IaTTMU*63;q3s)0PQj8aQFiB|Cb<oU~#cs{M6-##G*w_1k|$`!?|fT%EmU_Ib~V(R`pnEHnTGyUUU8F-bHLimKQSa8gl81t}?**TfCmcWGEW5E5T;si^KS}ZUNf(MQXgxLw}Xy&l21g#C28C+D^J5Wpfgf=cP2)~zx>a<{f+{eqX0c2#UsTy>w$Iv=j4KABEBx)q8I@ON>kP(5k%#EG_N3@0#;}(ozly?E;6KIWxSb@v{9}fa4VP}V~bh75n78@u6I8;C~KL#o#Noz2x{3K|QdAHyp%j8OdE1;U-$mE0gFY+uhK1SYRV0IIvC#W0g|4p}CeurQ%YN6zW^Y}y_4}H2DjRU{&2iH3!!_rY3%kL2Unqgh6->ip*B6E7^^(naB9z(W6Q7(z-Ap#AM0=NMZxFAYCgzqcXnM!=mu1uK<4ar*t`r6)=g)7I0&=Ly>i!%6mSs+<F1`G%V5|8cJ>bpA&W3vlae5|30^>Zb+`z1P8EG4W`G0gEz7X@S|lj)JEm*o*-;s%Gd1$S*W@#c~kZ2EliXSHpR+2?G#D(NpM-j^{z_-RMzw9fvG9}sDXi)za%!yr-TAPLc!LT4GBgtW5?R2iJ(2a-ru{wRCq#a~B}^%e?f49vF36hI<VEtAQz;#EOb?N3I5miqo@C#$hMU@7*F0d&(ui8YrP@ksbwWv&MHad=4R20!uUeb$Mh_Xz#g4w9h38<XT6RkIxre<+xfFg=7rSAyE|()Lw_E*Vki`$3BUM-TG>G^#?+;3^5x&l(&#S7r5!fl)cOSFgaz49W`O`co9H!j;sEuZe;J3Btz{7_Yzc@yGVR_Nr8om+&m|gtJHyowe8K8_OzLt@nxfuY9}=V_E<qw~8A;&6$J3Vm#&tR9VwM===8V2-6HbWx#FQt0QB``=^?`NzLw+?KvPaxlZFNG8)<;3ji|^FPPKnQGoyZWmCtY2Q^!2mNsDVo_m`^_lZV*^r0z-OfD8Gz5$w%<gT5YU{s`Vs1Sk1WQYRPtpjS>$S6$UkT`8H%pryuW|#r}L0*DC&{F#xlw51Hu86x`+-)eJZ-&-?i!g(!p;7Vw{&6kPc-$j^7S*e$?B3imQ+mrpMDoEP0W!?s2s1BO0-*wI0<H;V_vOlJ|6eL3npCDXhkY_}^W~c2dgBV(szJ-lF;&nVbweUpsf;Sk<=g1f`vc|2r8-R$13*8%J71k~(icPjaZ={^==b>A|DV#=S!pviuD0!aT)yjRQ?{JZyWeagYXefNGkum)S_f1jstw2bzM+&hb(bZMab_s6v8}V8?a$4$9FrfFRkl-Gn{7|;r)ZqbUUu3F9ad*3v6pVyc9pO@4bpy(RLONkj<*~8(WY=#l$3-vq>D`@53>V(duAp0QMT&4suUF=OAbK-y417K)M$?~+S7FLVN!uNBDv7h{GGpBjgk87qpiyB+3X*A(ozb@3o)^nYFG2mG1k8JAw@oDrAIaBSf$uyu2-;`Ma=Eqi>fMjWg^wTN$$p$=yK=tMlMcq;xchcxkkNYJ9^3r1;T^j<@Z?BL?o&zZAcEZiB^94rYiaC$xRSO6Y1o+8q8xjoy#>>_PLi!Dw+Cprn^z#)Lh%yXIkm3-A!7t5YFybd4GOG5)d&0gaIWsAR8W!f+a*5k_HJ$LxW5Fjvq3qHIw``kewxRQ>co%b{husbVRk$y(BL0j9*;8DY+?dGwAR8i72Y7po2EfUJbJ=F|+6am;GYIES5FaYV?+|QYqEMW7(VXYb^bL=^1}MxmFFuAJ=TZtp2;OdQtxz+ZxS33Elm1?nf2;^AzIfDisM$Nce?Twnk$$B9~$YC{pRV*T#jU6TF<J+D{diRb(nenh3nG7LrR#rCcTL7dawP1w9-RXW7<mbMr_g0u2&$FmaIJQBj3C3_E^$%Z_%EoY3X>N+uO%6{>Lw<?SGB?W1F0%t#}ZgF4!KplXH}6uedhskp^>2+aZ|ocBSyN`L*%{(t&FJ-}JD3&wmPe8tr(LAr<#_zM_R)oUwy<j?0bYvlG-)g-)ZpYY3VujEo4)nf!enpMI&;gb*M>vkN+MT$gna#C@{!HjloEajMTBP+iGNEOvWA&-X?4g&4;K{4}Xz7#WuxC=0U+yYEgMZv1&RB2QqCR|-osHM2b76mbIu&xpd$3zoxD))Jcb19WhCl;>S2}**R&-nGJ3SQaV=1<rwI3RZV`yjyC+bP*pGVJ!oZl~q`ZY^tra<?YCM=2S0DoK5RKGf$zX>pkNXw3pJ$i$(Q%VGc*P7t|dBJ5l;4z!tU#l5!dPe_W?EW7WXYbz@)M7P#@yZcB>C_+7hY(ZW2A(AL!6918t7cxTdvTbMn+!S(+Rt2S3b5{P^+~1zO&(Q6%iqU3pGk*N&wgjt%xOqPSD(2c(3oSfWwvok*mDNvSbfMM^1+*q$tDQbTBrt-5*0w@Kj0mX$c=rzJ00JCLh!Ei~))Nb^o((X3xZ%1?9K(!O@rM?iVnQamqW3W|NHqftGFTKzbn1#Oi9IB)=kVZwm4hk+gBXDd6bSnq5Lh5PV$gsEh{-`U@Bngn%y97m3LLapVFMT>WMJ~}fE^x|g$Hw100ItF4Ht}%gXy}=p>RXNcxWW1PNwS<^AQQAcEgBaS{sc#oLt(;38sBK8A&7LQk`5>WUZNCurVl9U|2>hC{{2nD{W;(gu;@sV=_LW&=^r+CgBoueqkvt%RGceAZy53W53JxuC;47pH8&lboTpxOL&;>-wqQS5+ETRBp5>ZA!CR1paLntaPdJlY$iO|%gFB3x+~7Rl{oQgzO#<g$qAo?xKfBmQz1wpwi@%#OF~kJFY^tV;6G+w4PaPnY+{=9;JIdrM`I+!SJh4>Sb@OE%tG>{H3W|Q^{KSj*;XFV=|@}r8A=lg5C>3{NGl)AAGhPNI3I)al+#XlV&GWsk(|IO;mFG03a3PI8mH7c9QWo`#avY>H${UFG5AD`R-GVO%_<>7x?dw6-4kveCDDCR!U~xM$>=~)x4M)&TND(EU2{wW$==RXCr%n$Ft)}Rwm7pk)7r~0H)`xh^S-VXRn;yFh6~M$k1t~qO{~9^kh({Q^CN_l!+C$oMhohA15NlYgp^W337Sz(o^4ilE1K-D&cbGRd1ox8&*)Y9{9x|A_vLyR2*C@~&8!<=pKSVmgHp#0%j&ZmR%hd{j$Gu9k^gQY-I#B>!%T9>ewK-*<hlXEySX+$bZ$dm-E)i`nSPtqJ$$3~x0Lezy~TfUW?tfSgzelV)ateI9Wib!-Jl!N+eRgQ;|{{LH|b)PQGyFuV`s%ai0YJHlPG7$#)IQ)bX(iT%I!4=<!-zorF`tUEcW&__r~-6a$^d+Z^rmYH`A&r<u=5iPiGN|#86~WLbcz!Q0HM9HedG6U062bd!K^0;f39iar2wn&|AGkqY()biWBX=*c#frJP>>>n9B@4V1hX}?QHC3REv(Jf&mdHa;az@78R9d;QZIP)KJcrU}u6m%{%R#VeC--@Hrc~Rla%caBFR}3&biVjikh4hGn{_=9li?MtT{QySW(S>(Y{4?p4Ks%j)p;-k0>$qPyDj{V0uHrJdhAe4@=E8i9^F=eN_FcupI6nogOB<#HnLTnDoem&no8Mksici83MwSF~iM>o^p*77g6Y*;CHw?|vjS8JRSRG0CI}3eu-wSlr9z<BsS+F3iHh0xF>p<hlgJ0Ei*z3gK3Apa+^ou7elg5g{Cct#Bcj3g}VqfOo)zzd_#{f{+^=9WEkb!~vTT%)uQZMo13j5EAJtTwLV4E2wLt%YZoKGW8exf+R3s$PIZ^C2vSagS&Yq5|Q-Ht|$eTB1MW3mUWs6n5cKT2F8qE7x7;4N8f$9uu<ORpBF|wm<LLXQgt_`7T(6(De1g~N;*EOxa3|GHz9^$7|A!#T2?VEj%ZN0C>wKK_FQ(YVT<#4xV>Z1c;AzUM<$s8!5)o3b7CeQ$Fm}WK3l`2X79=|6)KDGwPrQ$k+4(BCXyJ1_6YVJb=q_ml$3K`|6Tm(^(j;5EaRNgvT^pbQbPZCy5SN9yz^9#L^aWhWpOI>JV&;UigUUJJ^ryLoI|bbX0OpZpO15kheq0&?(g%7CqC4&JU!cEcU!VVc0N|V`TneqyO;E<a74w|MwE|EP$10LV_~UaV}8B|8j{)KNMwtnsFn^dI()8spU<UEUO9d;pEe~2E-vOKHMKjX&3HuS$;nAJd(>3-<xNbxdKonymvS{JSJOzbQI_2~cQfubh96G3m&VD=NF!-X=Du8&51jk~3$0-W)DGvB0iy+c=$R75RcA<z8*I!ZRpXXjO{TlDaB<xehL`sHJEqEqdEoyYRfo};+6vVMGp>wA>zkFXyUfY$H*W^U#@y^yQgcrNsX3@L*_tH<6bX|s02~^S2;|{-Fc^%6X&R{?q(KN&%1^`y<CUO522>CXIpP2_29$w;8H_YZ02LjQCOYa2an;P8vQV~7;oyNd?cDGxBH8KV!61j10Jjt#`@t!D<d`!DW|1~2y%lc73ee>o;rk@BW$)YR$WHxnLY-g5Y?&oR>#7=P6Q!L81c$=TSKa3;CCCjo*?eTt!^RNxE%OAL@Y5TDCw&vktEP`Bxw$Y#MOjxW?7|+lD@e;9DXn3~5$HdQoRCK-*Pz5s+oW(M>i@E6r}dWbfKs`{$mnW+zes%EHtL>0L@R`-^Jz`*Qpikt`1&OI-pMUCE6;2rK)xcxF(ypmVyQKpa)@Va2esIcNt~DO^)O%_zub?QOh%81t<wTaMO~h4mb%u6!yaH5Ud!k-t|wzuqMW*QNHJK&3XBHhcKvP>+lJ@W*5|Z5r4X*vH#kiw(#ulL1Jft1LE6TMJEbYC-cAaqGKQe}=c~X<_APW1u_Y5KXENIq8T+B=Qf^lkAAgcREHr-^9Jd**j<Ve^>F;Kd(%l#o;|5kSlt~!8fb~^<EDLEq1&A4eNb9GBpNdfJj)*KYOb>~ofbw6p_Lg>(Hf|<^9>*r)0uM8>Uvga~OHanTM|UB+4i?wX!aQV9yb2$`3z#*}+X2haE&W|&lwtO6t!S4+siC54oNB#`j35@c5Zix|kFYQ2(ql<pU{EXK{o#O}b3pzCXoj)GBn%y=?yPo;$vR4nKz3yj$_fBULBa_d8Qrr+VPzn(%$<V*&ZUxaHOBzO<pjuXaPVt^G%?JAf1{bXMJXXb^t&>tMmhER>m+kV<q~UN#4h!kX8i48&pr(Lp)7wl(06n{oWo}RpYF3@B&Lj(mKqYPd&@K#O||(*`qye?2*_zt!Ax3>4g|+tF%?glAIWa6OHe#6`BweC&W;$U-Y;aOrRoQGeJ(F!ww*2Dsv{ZpTGg=w>BV~vQjc_cPW$D?YJ7}0Q1C#S&Jja>-Cgt7pyFt^{%Ix{SVh_y+k=@~@(!a%zs!SHY|M(+y|%DD=mcZO;@!z;WWRId#RK7|P9#D^0At@Jthz>(K+9HepAMCcdxC)!^sGI$#sU|)PqBO3@Bm#a#wE|%lvGK4fSOEeTSQ1p4xnN%LJ%j}>9_yw!i<}>QTVe;wiBH{D-IM2Kh+@Of6-5KFAxG(Xvc4)I%FoHnNB!89LC$($!L2rfhMs}Sri)w%ZeFPFLAwWRBorZ>O!$-doQrE<Sgb1Sd}*p)D#ce-UIVxJL?c4h@V@GumbU`7xEz5J}tmsfB-+`oWJlU^qOXxyH?7JP63UF+(F=PwQ25WK*?O2-cN|kbv%p#*)AqS1AYUzI(V6pMmSBvXivz5Ft;oq+V-YGAzer4Izet#w2JBio%ufPCvpG?z7{jYukMGY=@u`${(Ptaw@;|T*D9C~2;}1jvUjC0LsD?s09<$%Kk{N!5ykEK3pKPjQ9NqMFm4>i*fu%+DGo;L(OfToy5v##M+uw4#vdKaU*ZW!W>O$IcKPU+XQ_o7!?5&TQZKGLwnY_{dIJTxCTI?<kxNiw8z)u8XQ8h=EG0(mV?w9<8-LOZr;h~_)8CzAfVp=QsdAv&hFB+jk=f=*y3yu%0<L0svkM~sz=p>*0wYnCbZjS%(FF;~wp5VBWBMI*92%rSdVlIFsH8uxxJK9E)}p^|P{e{{7q~;%;mY0fh9Da&!cd~SPA+&NeWkc#hS1Pa=m$wb#HDP?HUJv}g^_)k&JAIb2N<8JfK~e~-0orWIRT{nE=s(4DYGgI3sj=9rG#ytC%~pw0;W!=EEfBDMvCEOW2(sh935PA*D8gZ#SlskCRq6~BIu91Sz^X<*e0)Av^W2d=iSF7%X858nj!KqCvXu8A#%Dq@O=;~y|@)c`jr^t>)AfJ5UByGa-bBsxFXcRQNz1#OT^gu>)IuA7xp)7^%gyK!6!20VJacHJT+(Ja5`IYcyj*JK&OnIAnLG7?As~YJS}*Rh7_4A$6@_UQ5H?dM-*apXP)1VM`H~&Zau{K8u?)z-^Jbc4-d8r)2DQotou}4ND@8O$i6o@levUsx@iRk2Ug!*71zmC_d=e9nXM1HIzN;cVq>~y>>DB?Dt(<j3eI_Da>F)wFgP>0X}qw*2nfsz(juTRNKGOv3qA2d_QIh;e=jOG>=aBzremk31&@y$xmyC8y#MCFbb!Gayu(CDR2b74mDQgWwj|dB>0~^gex;>Mvhzs`-Y}+TrFMEJc&*7PG}d0)zGRcml?KV8_Z5R6sT>53%zXrH+B_DEG(}TP+=i|aza<g|?rWHSG;P^aM2};<Xr5O&Q+0{PQ~?B>xJbS71vCuS)D9xP3#MbcVtml3MAJ=CEZ~5vA%5CNr%5fC5C%f?O@+>LqI(g-RQuk(a8-CpQ-L(3^<Bs#ZV5ExZss|Dg7M(sKP3BvP9Hd2#akia&8z1HqcfVhD|X%m#YxPkt?f~{HMFpRTA(<6%De+qp>q$!Z_)_yK{qVq$17piBy=QwBMZVI(>f16!uve&t>n5Y;h~3;GXYlKQ|@ml5FW4%rCC6%#5^`2xL5w?xJB<Q7_NI|KvI1PsN-k|fb<)~YTUWPlf_{+ZD!X|TR6r_Lz%wmkf=3d`hLc#w$Dh}Mb4lbbET;T?cNcGe*lc|3sYM{gviBTOtScT#&>!&#dsF+!v=_DxGIqnyG7X?#%>|h%p%-02@H#&(DK39e4#*y3!@@OxnUHyjAw@((m3iwa*dbmS5!5?E>Cd*Iv=E1NlN}A7{LMe0N6|q^QxFqSM=D}_scDaO1b1K;}j7YU&yrTL!)(o;Qwds1EIZWttxO!i-mQ`h8}KllvfQubiHCfrnyJ5WP14ZW+3xRcmE@|5NBy!tP*JbZ5-9hUc2{lqYbNoCTGoXJ6-_is1$3aW%qbBJ3=jLJW-RNZ%u8hPU0(RXp<j>z-e&}LKTeu#MIHYUcD1hw9xQdBZx-<W`q}0#;oFHgfp$uNqCefDxS&0?O%4D*Dn^Ph4PvMuT=)1RRg8)?=zUVumxijVgG=WNsxe)9N6;2s)F&3XYaNY+q4kgK^J<Z$```8+<c|ym3~>JthbY8Z@CK?xyjevX^eEg?b9Ci9Lug3;AA4Zbus#4g~v<d-pPlstBOo6>en=>jSuiiB(zw|{AdwAu(l<ncZESulp}xR{CTawv1sjr0xb#O*R<-;skDMo$sFKV(dOD&N<EAUSS~oL5kLe6gLm+ey3JbfH2-xDugC<_Tl6*uIbV2`7YTE>X@6Hqc50&^h_LQPx|W=dWX+08CAT{v9Sgpno0s1ZP;5y(-ZrDDW|~1C_kkh~#52C*L+FfCaT4o)6O~)nhADk7yrY!5FDockSmz*6IGitg&OnFX(lDT~To%^88m}3k|0#nnjrd{@dZmpl6&?|M9@`dh8k=2AK%&aN-w+%M?eJl@;~u_ZuUrX&&0h&5<k2r66+sRGHC)pM6xilnb&u4xGL6aNjX06w*&9{_r9>@R4M`B7e}HxJv#Sw!f9#q?QLPi0g%SS8O(uS_<l_9C6u#2$Fjs8XUE5Bv1MuU`hry4eK?*;P6ky^9XvV{|CN@7(TT?vHFGuM5`zen^8Jq%OvA9YAh1L9?c1lX3=tn>y&WFhl;U{cf-;5FpJ-xkV@L|nF(8&Q?1>B9wCge=*^C132dv0RN0ULp_)jM&zcf%rlz%W0m_(<#|wYYfdPqNT#>818h{rN(7RVc<w_}gG2;VwJX8B{>79^RQ~<E{AWE(iPd@frOD1D&J;r>agC*i*;vz&OK*u6w|q7^dKb=Quez{fbs|t9G|;*4TxngmPG7)<%X>Y%NF~<d&CZL^?b4sRwfjm3cTx1JEZWKO1#pim!f4k>bl3f+jUC;)TW9UAp_n`^_lI#vuEH@_$}=Za`<$2J_<KfoLs+hx(n>iQ<e)DVbgv+njjWM1A7@no6K|OiyOPkL~o?LjA%EJVgido+UhBB|iXW?8b@*<hrgY+TT?7{5msz$VbF<b4v6`USr#gC~n3wlO-~O#-O&B7)#@s+BkRw%>`xG_naPYac<&7Sbay<s-5UJu1|K#m7m1A;GkO(8YzlsE*?{Lecu@Q(jl1Uob!4odcQhPXa;2FhM!A{<Vc9*1Tz<fazx120aTf!cNUtzEZnbX)xZNGd)<#IR}V~53Z*1!%y1bX9|yKeIztGmhZG^2&B{s##6pLw%CkzvKuo^Wmqw`X^~3QmDJqG0Bku9Z$YBf>ZZ`EX1flrJHwtO{AymR^NlBG6^{cKoEvUsE;XihwnMXS9f)ZHa3Tn#?RWe6zI51%iwZHOtV_K2D&6bF>50&tbWyzRU-a`;!9E4TU%7GnPm_KJ>d{LrEv-yX%T?<(_!0|Ep3cU(>i7sp)I?&Ba&|P{5zFt<})4dIdX&fAb$Wfoh3(NwaPT9Bv?1K0$b7{g};)Sv*zkulhFp!{j+H3U|Jz^+A5D!T98E2Vy+rF<u=)7V3jQ0&Edv%DO;v#tJE8-Bk-ih0QwmOP<UyDpoFDdvP@-m0^TRd&7^L;**3;O-*lC(v(t}g8K5JrEGWc!x=@#|WhakJJZ`_q1(Lv36}tlTu1wHKRiSgPFAP+Yuda2i6(=0X*xAz$eyXh7fb*kn@?drQNv3ch2eT0sC-0{OEIq0g}K6-=1sE*iXzY&Q_;Y}~Rv9gt4&j7q^d-Ye?a#weAnuVaaUosjc1aDi)dIuMQ{un175`P)H?6Ac;gDSbM8BhAiH858iIeYUU0V3H-cVhW$a*uyZp#xM7rs#5WRhz}cjvi{^0oh-92=am<U+{_MBwj-r{INSBdrm-{-k|b?;p;{mdWCVBTx4Z+AK;^Q_<KW#QVX(ACyZUh7QT_606-o8cQc!e~3XZsAJ~=cryg|4d+6cWNMPt!e<f@hNqv#zMp~BPXLi?*;IGRHC0^Q3HBL{FDI5mKdLT_V(Wc<491Eh5S(C$Oks#+YlmTwr(Zh~pCjmA#5@Z!Gu@@d=Li~kY0{Gp8Qk(mQII%#?0qD5^YwB+u-^<hbFLQ>1>ZTlC`k20VD>AG7@fl@AU|7b&OFpeN{8FuoWtY84&ys^;RchT6DWfFk^_|dP1R2Z0Z)qZ`on&!9^l*O0q^L7*as#m+sJ<l@pD3=1^Zlf+2QTdj+K3m=hAI{@)->;6#^sSsp?u9+5Yk*uNlMzKIS7h^?eIEIThE(VBqdal*5PfdH&hEg>^cnE;eVzB)F!14A^HZix9!)huamwRI7@vp~wA6^N0D7RXzn|D|Nwz?Z4g*VS>r8`>0^f?|bMY;jHo9RP+<`}i;JHabgf)AT{^s8mz%`vdb!eT)$AFZRb6H7{Nqt&7SRZwZeab@wCvjKnbU0#7gBTuVaP~7PNTGeu(#w>+;#~Z-$VWx(G!O@UqA*6q>a14Q5!j_%J?|MY8JsHXp`@3pFaY<z2>5$2-L-i<bL%6SC*T2<aVPikEe*o`u(O{cCi7&FYGZe7XDt6HX#K250nf)<j|*Z00bLkjk@Y@D{z=neC*sdVFZ7rnjPT)R5;<TQFb-aaDeKC!JlJ}a5s!f4m4js{S!REt;xP^ik`$lXqeKB@eDx>5YJCMad=86XY{|{+u(fx%qHGx(#g11*sOm&g#GoMzqAE66)?A+$2mhPT)3K5IE}FCY6@ieeRltOMX7V1bM=5<$JPq9(hiQ|8C8C+}tEQXQcx)9&`o7nB;tB}R+MdXr9pI@(hN#{8<7Ct>xI)#>aP~BkI|jq|*>ryjP&41YDn*eI(W*S;3AZwq_4ZL5<R@u2>GH}aJy6*;{^BKda;|1>(bMCV^uDu^3C9ht$F%im3n!##QNY=Z7y@TiAt&1)Eb>ki(1i3)Y}MH9QvHp#7D7}*K3xgCG^I~j-xT7Zl3Z7nx_uwZ2*f|^f3GDUZnI-$*RlM7x8Z)OTN*crvmVqzt9h7$Uqx-i;O7Q~Ug}NrXPcG|829iks2ZFQmmo&EFp8_VaR(LG4Y?MgfEf+4w4mw&!C3_^HjN<&c;$Es+Fb7uKpUo{C0qp{AyrR=3s4rMZAeX#SdTC34;;(^S@s;-Q<_1h{Koo+dTqbn3!Xee@C}N=LVfZ5p!TgfA6~}sXscvy{wG_r0HGZahhPUyxP%KT${{QX4=_yBupGV)%%xHgNMr~ScqPcW<yNZQy6Mts-k|N*6wvlMYj@9`^#!X^YLiE=83kLk%%d#g6<e}iiS0<Y(V{!bJa*#$`g0L??s5gBH4$WPF(ulZTnl&U#$Ph+hF_#sA@&Tydu_{OgZ$eWq+kZrqA4J6l_MyZD*~EvM$GSN+<xAvk(iefwuX6R6R?LG<R#g>IUa+E57G!`1X0V6;g;aS)}|QCVEP_1usYsrWW@@|A}SUR0w<K(n_%_xSm~G$7x6=N@=5PwuC?P;g?v2Rbnzj;pCCvlb*x2?b_)-w@x;Oyy6|R*Lqq4dEQ-&^#$2eo7Wq~hnb-&ZRGQGg(thh7tgC})^pnN}Z_pMRTBZUc3z_}8rU~6}yk?LwMh;UR2Z(zI_xhS-(t(K2!8iw@@()6~glBM~ID1$R7u5SS%)ygIx56bxLbUK6uPN-O%y^0OBG_}7+amITV+kDsyJ9iKjwkO9=-U=|?a)OzHXWU>0#@%E+vrBtQtYn{eWtXXQVCA6ce)F6a#dq5RvILtr5mIw01&o=aSK~|VwXL4!+rLiC@GEe(>UK(3XElwYMUJ-zw`%?lZWBR8=Ya^@Ox|Z$hVFIt`EAPw)Q0WEaAl|QiRP(YtUi}xv5JR&>#S)fN(f=0Vt}G?A|N>C}Vvvdy4|;(0p4Vf)6GTIS#8o-AW7)QA4OEA-IgNjJwL&j3Kw+H~Xh_wQ8RAH}(!?9tyhqf5jL;)Hdw#pM$&vsSM}(L@d5+h-rKeYn9LUfI@Uq)-YvI0L`1ugo-@;ifLFrBrnS<u13SRU$ueosY-)(QWv4vh?=5;=Z>6a&mDCtTz?hn0t25Scwk?PgRvK7*2UT2lwIZ3ZV|JLeH$jkIt+)AK7?BR09h$v{I%$nM;<z~<Fhu$p9YIHII7v9jdyBnt*XYtMD*_FXFl@ET!MQ??yk5+d~?S2ssGIiIL8w4rO+pR&~|a(Qi^LGCc+{dGaRl}(qD0@Tb(5sq5x(0bVLWy28j!Ujw?pSp5(g`IFz5ZBe@ii8-YCB;bl=jGBlKGirm{TbwWU<M`cdwddXmk%;f(92IC{76WN;bFjWbo#*+lYjv{I$&B8-6M2kypTv-4|q&Q^-0%JHY;4@=h>f&(9Ye*V<HgNZcMKlvgM>eqX7gZrVIq*P05Co93+<h@t5EO_XJ1LIxcTq9a&v|Oo36+orqTFjVf;Q)Lqjp5UEgrd18sy0C)%B^pN1${TEJ}-YD*_Daj%e~66GN~A=(E;d?Qd)Nx$T!d_<hw`Wd=cQnuCWGiBE6ZH4B%H0go@j;@27NYQ-ft`DPYvDH&5g$oE}-5yPmR9WN%zJtswVuZdW&?u2>DhK`T}89O9PE<0J{2okk{(=j!fgaGhvw$eY@a68ZYd$rDNfpCumW)z4B^^b6)q~y!41L4X9P{lw|E7|~<QB0fREXLVNNdLKJr@y1Z2z0@RW2_kSxRXpg>2x58c*Ot<Z+QW6OAjg=PkE4EOJijihD>D2f8U@(voF-^9zCT0*CDc~Kzk+lN(mjU_K)T7-+W*ipm6`te_3N~Rcu9d70Ll7Tn5hIIhan4nhu&4Z3l+;w`ng_?f{HM8&TIVGdGNP^Qp*kn6!=YTwA|ce7o@HdFJgJ+#XvXBs8c3-tgp6j4F+AvWufE)GMAT@xln@{`M^!Ql=?<-1-uIF9yvsn;YPr+THdFPR1Vs7On;!Aa-vv024sqmlxVQIh{66xI6@K&EA(C?f{xFg6`8+DS{la$_+z2&QBgXuw*l%BN=uNKkNeW+d&=DP+~IS%?Ea!xE@7a+;zN)&GJ-m^>H(tLE1kXWNU6vD%V9d6K)zo#eZ?Gx<x9FmOb!V6aDsXZCu|)W;mOlH6)hP^hF(XU!ZQ*nc1djSsFUp7KB=PFM(svN(<39A9+3f<w*_ocWloJ)%?XzKu<Y-7X?%bo6h||Y)XTz2onJ`a`7B95p=CNW1=q(RRF}4;Nw@^fb2g*xnn8_A%rA4ZI=v!F=Xn9up&V)xQ(mm=LKvdL^Xpq`ipRKiQ)FZw-|p2L?Ex0;3sP6crIvgX}nKZ&!zHK4_lUngU-1J{&j+rzz$$-LW+?5u!i7gFC8F)DJerIL$n>xq<l;I1_&h432cASa*o09WdqK&qhMt3<Q%L^5XzI*Sc7f>Yhf}yQc#*(D|*HBww0ew8|gf1lT~uLpR3ZuD_8!Z6+sk{AKk3(nJWFMU^q2;N<dUD3IaF&RB0_k2Y*J$h6f#FW%S7Opub;CMtfbf=<ugec`_(&1nFm;0Ej=5`u#^Cxo_O84+Lu!9U;TNjIXH#pi*$B>gsMrc^IO&9ROZDzE(jpMlI2S+i?B+1oT+RMZY+*NdNla1_Mi+b^0-+Aja?-(EFOS%fk|b-K1#n?|<a<o(~OUf$`X^V3((JNzbSxsj`xH^h?2*?{F95&h8vZ0mVnkcFow4KubrHitP)T2q?nC3r42Uzr(=&@ca@Mylz)V*E-krI<aiws{n?fJ~vtk{WN75_1Em+$YaHeHFZn{^_su=?g&)Z!P!&j{79V8(M-Vsp*+M|l>xudc{5xEYhKK+0d!T^K>x~r;GU;w6~2Eam6Q%{_%J_@c3K_pbMwLUFm8uh68~~2&9Nv?%b5=$d*ZEvLL(Z@r^8I)l;_2roA=OE-YZnm#D*Tp7+`;I-cLm;vM-aE+c(f^fwPoM7qrh#C`qW8xyp1opBh$7u^xxj5a2O^?P7=Xm*`E;g%3}acOCBRhH$)wEqEI_vz>0pjnl0b3puLT*a_qYXfkpk7ClGZt}qZKp>?$#v3Z6vLds?^8q`AO1+oWbkNhzt(+sU(GD58j1P=nuPNI{7!3VCEYyTl=m<_vuY7lQj#sh3xy*ZzXb#xRB;!sf{C6JUC&9|^Vy!m$A8K^r7&Mt0AmKw<77&*tNi~k@ThQEzt@YnDSz2O}5aT)fH_=b1d*1|*CHqNMM$(^bMT1GL@{V5Zd+^xndwFquIbZ_8ohbApkGcXiVLhKdtj)MgVrI`Ev(%J7_!>=&C61dM@o?#hc`~Kj&+DyuG)|8LL{B%2Ap|UxrOQSLyy4l7(&|Hy$@pSZvd7C6hf8e9-$QP~_JDeE%PTOz*M&~3OB1-U}#UL&*P77`<)`wK1co(<t{7rxqFp9+8gm|vi9byVxg<B0A?>&C|b-1TZ+&Hv$kp9LU*GEnq=R4(aX1O@TGidopNWC<}HB1O2!7jZ|kjeG3?+UmMElt%7EX<BA(rV<8e~B($3|9IY#vj|i1zpWpYL^Jgj6fbnK`2c6If7}P2j!e*x9wxH{~XsXL24uiQ6Ahv8|Ln5ymw~07<n)m!uw(E`%oDzp|UGPe<8{B#frs~$_MOrH93cay7%>*(n5oNPEgm0d(eTTg8{U<8-)c6wT5RX4PU*@Y`x9zqy5?Ezt5CTCJHu3<0Y~IBR*4hp{6bY7IuJ(sMe-m!lw(Bm{Xi)doy8_>=W>N5qXmSkV6dBP=BVlS@Zs$aw4y8Z8AT%1mjwwL>VD|n$J7=ClPV7jQ_q<uxmbxLwM<0m8M!DKW5^SgTV*Pv@aRL8GVJDWdu9P5oy%u&2!{WN18o2;-Dv>h(E~-#K?T34&3?C!_<B=&xdalsik1b*9wOzY)i+LYd|%ug-XXe#=t&|WG%t;9fzF0PComrycN(x^H@Zi;X<lm+W;Im{Jt+QkW@HvL5pkwXH6AoM`7Fq&-4dE6V%dgx3=d$6i9*Sz4P#lhP&^EmcQu2%$p!)oGFzJAj;^oXZY6lPXUf!w>E2$2ROhn-Yo3bD0z&tEK=OsrmtE_ZZah7g#c34#9dz^CNhyx(nu4M3$OdX&lb8X!=WAQg6goQC7LKUs)9iws(cj90|*i5LYl?~M@%t(IvWJH#Z4UhR!-l9x<>6XBwiM`qn;BQr(kgw>l<>xX4BH|pct6y_X%bJ<?h`9ExZ}7qNxz-af0$5Te3gtu7=ZpH;*vmeX?F(C6r2CHthY~YY-H@?qs{Zq54+Lw*;#yp!T?v-DJ4r(4augLmnVfeRKNnTDZy&I-qGBreU)%J|8>jod)dhpPKYNfU9`fdo_T^BOTl)7w|4)q^Z(G%zc`(fZUTRCZEGDlpKoIo69`;=IkEr0{{jGjvhJLRQM>dA?-fw5z#a~nF_y}<hBz{ve8<KRQsnAaoc+9jy3TaOjx89I!<c!xrSHXK(a0JM47F!cIRS}!l5sRIDAKm+x(fCbp5RgJuuFP@>c9$x}n=G8D){)wB1E@iiZ2i-d9u@gmpr+zL#g%+5Cbh{ZRY{^kv%0rj>QZBpZF;`%)aw7)+ZPuxr<_qK?Ur_{0F4TwyK`3D*!Kw&nZVPzr;g$5v~kRN`X%vi!1C<M8P^7zQ`6FwUpa@;b1dQY&?jN}7m0vvO>awGoHxI3{C_!B=q1^EOUq-(%zm$LJG_DuG><?fW1Ed)SX-K`Mx)`-O^MXfTvDvhQTEMB8zYQu3hvYczS{OD(t>T>E4D^2;=hj>JJmLg~b^x=l~MWON%Z8vyBfPIHa91Sg?d*g^eE`sry&k6Jm;t1-R;caI(U)8!)q{fyC|X-$6~ZWQ7VswxB~{86J_B5D+aQTy}woX9;S)j2qOqH>@OwwTcS_OF509t^LTsGXI>i0s(fQz+D~3<;cNTg1yoyAa!>4sIun8RljVihKaXx`;l5Fd&1{E?>}KU5s9P-C~YHt$kPS62Y=yI<#N>pUAX#Stt-GJo0jamOWqL4UnsheMq>4&P-xXi>Hx&g3x&%ud=x-(jJDoU9yDNN?9DXtalR)AOzRJf3F$nnKPoh5nCI^n^%;HR^iaW9JaO>Hx3kq{KN1ThX&>n(xP0dWTa|~HTeQYuq-{GrhHPwc(Ev$pQVm#dA?x&!EG1vZZs{Lyy2J1N7JV9uD-3M#bw8iX6pgFqa3GuNZi*8t--63B+YL1Bw3a-Qi;NU=l=i8q!(7ZnK-b<#INSJf{jI?qoFDF@1BjF?GFA@YEf&?9YaeK##|Ya;1+%j1`i{k=bZq{XYEtxtkL2mgP?SNW1}Hq4{D76eAkpaG(VRg<c-wN&u>gd88@(@z_?h2->bYkX6v)5)wi)RI9cd;+XzF83H(54imo!!D<*>&;7ar(@|o23ZZOJs8}qztcZ!tlbS;ite<NQ6ZG3yajrls@<~mpQ@qq~K%1(+MXtWsVS~qBEqdSQjEh123?Cid-mpe0@@<m1KlgCayzaVJ>+pyE7glb?gtULw=^%PxU7hOZ+DRRW+#ch_4qRgPvK8)0)4mta|s=HRS>5<DBamjCfP+|%;5{Sri`M)rKrc+vCSOuhEXSY)&7}N_ghHbW!mLJvGb%o;~`ykUetx@Ht`f~%a8j&Knt8FxQ9B`VfTad*LatW=s&u}7WT+zX6TzH**P4$k#sZgUyk$_ct&1d<ZoLA!NSm0S$f5A;A*7tP7JvZfluZ>=5vyP@>t~i&COdOEm7Pj_NW_LVDsdO_*^Iraap2237lP!L77as#w(_q<mG6e`D5+H)xGOzAtC?7b`nHs&*$fGhtt2<egxpie4Ms!nJnSR3<3-Cd_8pbJbwcgg(GXGlLFeOiw3j+m=Tdd=;gS2~3Lpjt)wVJhZ6XX{9yp$4D`m0>KQ)BLs>`HNTbLxR!EkgrzwYI-a@dMhAr6kE500R5HE&z1uaX6u=$Q&z)+6lWE==3-++fv(dzgRSjed*6^Ia8RzG`?Y*NDLCDR9*2H5y6Zq_|PgAcSuCN&2S~(qN2%VkS&;Q7LGXB74F{_Jp%#*-#rlDO@nBKYZhs4KFu<F{+)bYD#SmNzizF8Hl0B>#3xYT+@;!uAm#{(l~rldRJjeQY)M5Nti(f$KnvWIuU#;+ekKKQ`sI8yOWzWr+?lm^n6x|h^9XE)4PnlI`apj|-|bU&axZ*c8JZEt2KQ7Ov_!InTBqQ-Ot!#Z+_Up|9uv7q0<v=Itwot_oN&{}pdYw@E#IHhaeGw~!zh;c2;|ColLCr508<6=M-lY{-YH^FxQ~R%niu*_g3abVH*f^)@mo)PzLaa~@ci~_$hS)`1R?XO8n)>gjRD!iOqey{aS^{l7c|ZhwJi1hX+rJ6kiBsm<?TcX|EA#Fdi)2pQRwP@Hnu*dHSe<cpst;Uy?fzUdNW;6W^f_|piLait(n^a>S5hu4PsSb0Ooa4Y)WLpf^qX1Jn3*FE{IE-)lliviF;WYRW*oO(*0~sD`9>@T*Ny)qs)35q1i$E#K?*_i7TG!=zRN~^9k4fScPB+NPCq6j31&T(xLpN<I(@VZQYqFn0Uo;+cUr+qy-o3eLg!$4lsD-+~PIBTR}!vwa5^DbmVHMC-4$?3+VkHX^Fflkvf)6>Mywmo3t+kdYFP%NSvQ1`Bew<)TrB-CGK!06iPwR73W3@&d^_+iHrs|j^Q|SLfK&f&YV=u;CuQOJue<}Dk)Z_n9wMbPev!EX7PM=&WIA@Gpa*&mVv9^Z-I~oG6B^Xe{1vmF95TRJphV1Qwb{fze#&OI&cbGxU~$`sA{X{{T`P;>W`|Hs#b9|B#w2^^JIbmN-2uW-?+gmqfy2zPS+$)khNPsVap@f&p0qo=QVdEe_qgJn+i(+Mh4<vJW#s0JeDNSYe6o}Mnn*3n}7VtUFla+&(u-5PTS}1mI=5EA+&<|qMiF+o`zOjD$Eiv_uUlUWSYrB2)~w+XX&Pyk*R_@UfRA>e@Plt`&|4`-DGC`(`Vh|9p#jEMnA?75wIO7XPtg<(ERF4t@b~9?&qoPKiv|EYryOcCCTe41@Q!c{0WVkQZMk8Y7YOSlM08g8TCmYn8@MJV3gB?CCI9`+fK78LpjAZ-RHQKLvKkw$WH)DRs+N<V!<s=jH@S<Gaha{SBORNBH3{BBHt*H`aNX(=t)CHHI>(~N12I&-VtFaue|BMOuD?8X$t!a)1Z6sX&!~^vloId0vu$98jyOyVBvy9Q1Xp_T`@!<N@1R}(~H6!G9PWT9;^`j+y6TpBC6SdT#(x*{55ctiX*-C5`m1@sapEX#RxRKLwE;PmzuyARFnZAp0%*1VB@-p>kC8#?1T6<jhx^pYYv8?Zz`kE5;{_wsYm0_Fq}#U(ESP|65$07{D}@RfUf&jE>@P8e%%X7lb1V4#p%Xej9|Yx)AyQ_wPJI#4oO%v!U$6g8-Y*yg$-3gt1#$ARehLQYdaSK-2mRg8cG`G+V-yazQ<L8G(7z9jib<1k}=w?B-}1g7OjVFqexr|`9L*O^XokK$lrI<2$A7S#f~D*F1oZDCWM*{2>-C0B0o|%+lN_iRSl9kIfJqvohVtN@9g8eYG|m)l2Xqw1dPpDpD~1GV|mglo-3MeU8}mNLhsi!Rgz`0pM9P+Scuw<i&~yOsLl4}BO6F4{Z_2qJ`08=jWWh0Xa6(S`UQd=g>iZSca(H^D*9>?T5Gql4GT29;5Wcuz-+udp1vJ&?l%)5&GjUbdKWq}G?Y4CsR~;8SPY)t^&$hs-};Bd5-#sC3RRuB2sEl%*`IpO+dle|k?EZ;O4&{`Jvs$z&fLCptT_Njt`DJA;*r#DD0B}@Wd~o9&?TLj$nbv8AP_HU$diJ{l!Hf~#A77Qf3}x*ng|Y5l6)(-RB{Xg0X?k|YiK0JT90rgP-~$gTTae-p*&u@gQRBroOIzuMXo0EcY8LDgE?&}iLg_@hw)DhE#Os<6yR@cv^n^z!8j^$Pv#M{y}>mGV2BSqTUg^A1OAQgq4RgRn_=9fLOgp^_%uSxhYJq?v%2jNq1rTPKub+pn^YO(&PUsb1Drz{H5%kxXG+_2ds+Bk1isd1Z>nAJUS{AwjBfELAT6H?Ji5Aw3J+u&^hEo1FjlgORdlPyC(ccpwi{Q<o7Bon^h@9?D9)@eu_SA^BOLr(;AkcA?I;eNnBHjxGs~ASqXA@bFCKYHU5ZCwZ;Cn7V6HsC@dF$V11T#K`vX;|Xam*`kS9Z^7=@d#NBO6xw3-l!G64vZFHqnkg!bO9nQu<1{ruSJ@&Z!5Yny@3*%cf{(zj(gkA<ntn<rcOG7p)oGtIUIuXp2bNC*|(SFWeSwgm-#9ri%39uiLe+LC!0iu&o5F09vGm=Q>rmXLvfw}~D!HT`AN2-LJf%aWSZsSwQ9dE9U>hDq?T4blh(6`~`LCqP(k&d%sm(JYGsq0t~=XioRQ2-b5FSG||ub!bJ+PY!WipQm!G2GU3ok{Y-?*{{xlC2r&JMWHM={?f1=^X&x4gvcX4L4Df*owI;~y2YWde21B_ZmH}5jKqH8RIohl{++#ZnxPE<PB%_2VR$xBu#u`0FO=RpQ;^#Vl0`arx;&8HHn)-)en)>>Lbupgk6)D90$QT@I{(7JU&#3zp(L=x?|`4>xnMX(XFbQQ>1Qel2dZnXxljpg@k1z`_D-D$;P#&VWI0d<3IrWK9)%SDL=Xwf)D9e-s-e37WbiorD$MeuzZuTZUpS>k^?}3R(K&cmL5->paaL;6bN-pPHF@Xc0j8{`^@T7CCf0p+|GTD9<kR;TaX{2ZOd$N2k{CmMaZO6*mZ+^@MA<1$GxGNr`iTxdzTD>sCJ^94+zN8T@xqPi35^=H{JLzeaQLlRJ19?W$XuQFba}PMglOd<vJ%N%11GwG20@>pXpq!EcjSs&WB50p`~sF&{N<t~XfV2k2Sa!$xb}{cUZpt2QUzTd7QT1v`p=+=>K~1t6&s-MaA#j6{b&?LsKxPs!|&*J#Gw&=qo7J;Cr(3?>C?&D_@G=^XZox$zD)syD?lTjN;pjibqr!Lk92rC{{@Kf8RNfjh{hO8swU;N8Q7BC1Q7oR2xVl2Fp7Br?C~qiEDb^FA__8G$%vxl8R-Nh`*(7!LQ^CPaNS*Xn8RinX=K9y)+IHaxttoyLzjMnrfRQ-0`CZ1u6$fd39?b4!7p+k?IJ423P_k@6ebp5*I1D;6vflK7Be<s1wh0sM3{?9fn(?z)HXB3iO-<g^;K~IIhI-6^I2?;8UEQo-I!Rd7J`o;8*?q+J9Jvg0lY5oCEnjYYaSfO0D8i3Q4XTG1smAfLJn>hA=Rg;*Fm5;YSfajb6&liGW#1!mOZ1;VC?q_Adad4km@wSQ?&{q6E-mj708I8c|b=jjC1a?>RaRVX2%`9#4tSU&WSHPnII>cUN!xux8K&>2NOou?67Oq>I*DNzO5HAr(5<Sv`3MA&A}6Ib*kxgl-bfANeOZp$ry5jBmSe@Wz@V}+y%ZW08s|&U1SA6wzS++k70|NXt@r*U~QSbcA*Qtn<LXle>|A57?7Ww0sw$t_^xgtJ;`0AE0Hp{(b{ZH(QIiw@+|oB{Xb~@)o6f&+mi-VJQ)hxq-I<p;2H%WkU0SAK)sJTN;_Joi5=Mzyu(j<YSmq<QTWiIasXZA=Duz0^-bcpiO<Q?2uuwHP18XI@LT?(9pbND=2w6b<`A!8!VEic&<orzHMSp|oXy3d%+(=wdh1JIc8oz2?XVGgGA|5hdV;ht-6oZ+DrL9oy(c;mQAaE>Se`Y>_Hyh$YaWQ?_4A`uZbqbkumPM9*b%PQZ6H4*=M`SujHzqbyJJDC*-MQ?#<{C#Z+^@kmIq43-hY?O3h5!Y**q_PH)&tL8QDCpXP6UIc3vQA@vCGU9`C>=>lQDuw(~MWR2KNvy2GZ#$c(?0)Vt@c;bsvHO7-4fq>!4{KSn3<bWWG~UQvj2WlJRe=r%&m2QGXNS~uli(f>6-WrHJxZ}a=|*6hM}Wz;M^MyC$GEjdU>W#^#^M+5+O*|PX0{k#Z^KGfd!GQ+jdI(WoNvsY4!c-Lt|rf&0R@1AeEYnQf$^0f_(6T>sCD$z2~T0cr4D>WI2CCg+#ZRqf<R8~G}4mVhHMizhwl;>5&<%~{tFnd#6k-O?^7{oFaYH!a!UU#5yJGq$rBa(rda=8c3<%?%F%_@4l#fg)SXmh)m8W5^i%Gn*Enh<bDF#1HGa^H-Xe>TUjRICEf8BJ0jic3rxXF`r90`6nz9c-PlFI)O+%iv?pNT77U>P+_99LYNsFL{r8uX0YGOKh#RcboaCHhMIax<AW2UT*Hvs94TKU~x<Yc7@T0#Z+{AQocS5e4l%?v;bt>zGN)9+)N&I&fh~>0PfvzJtgdQ7SIlL`peTjVz^ibB^BRvDL$p-DMq>}KpF9=SfpPWzg(DMm|dnTsmmsjtFaz7^N~TOhYv*mE94lN!I7uTFg^wxjgWzQe8qLMu%m*(2C2ZFh%*Tr$pi78><?;onESbwnRI~uCd0H{$N*E2PCnO0TRG*FzHtd)3km}8tWB@*!+kn_&((Zd?mLPv^P*>a!?Jm&stMDe;ALSk)3=5+W+8WZA?6RMyDx$=ebcp8h(o9!0#Lx)t3OhlcMs%l`~2b_1<%VaImVe@*LF@FcV2}TOO0!jDhmC)0K?IbwxCF2gfMfg|Cy@6swzjXLY82YT9;0#G`|~Pn~3I3To9Etgnj4oI&RigLQX;ar9Kk>=I$^6Qny6L{Uy4m1A2wYRk268{LZolT7+B#Cbr3idGRWc3m@ysmGx_s%flrG)&u^mhVHMxhZzynjo<uOeo=!mFL8uopr5Fh52C-nd4h7#^N27^o2iBKV^{Jm)bt0!Qv%RYsPy)PCgwFJ<j5Qz0lqFja!tAxwX9t9|0m|0O*g+VNSRvdcmqQ3ZviG!Co~}t6I6a3#H)u?8?9GN*c)Ls9-6s~zdv@<s=y+e^6#~Yr)@P&rauia%v#6n%n>{f29{376Q)XgeXsg3uCxQTTn!sV43|};FX3<8guM6ZY}jz^{$UkIj@PV-3r365IP);3d3`)RSXhb2tbsgwgLpfTHv`=gjootN1iM}niX$I{iu5GXj)Hj{f_o>ke)ao#9sF^aA15Z+;!(&ZT^l1=xx=&`ql{pe1VFqW_>JHtSHahz&8ct+XHovy;;0#F*dKMF!6XdN2vk4pAYT`9&j*Wz9##a#ydV?@*FL5g%RRm3zb~|Y-;CL$=P!o=38^A7E#3dc!MzG;rOJ9RdyjLPw}BLA!d#<wSkynN_&(Wnu@+62vi|nY=ltHmV_EuJXmU0Yd5U$)hOP41m^{TaM_i(4E(yNcP)_i{K|58nstF~Vl`~8{HD)JMFb3*q2<gc-i><20ZL(@=oicOFFRp;-OSL_)o()3K@;AY7VvVp^RS20PlZXk0Zh`a{G-`jX>o=#4uXK~kI};de*@R7|owEn!*=8&)_ze*ec{b|&>VJ})szk3zowRQE<f2O`0j5t7k>letk0xy^R?WR5+%Ew2%~)s`h{Lwah-uU=vr#!$3<N+a&R&b=fl!c@*TzS#C-bD(agF8rI5_BlV5(tjx96$}3T*czS?;qd_a^nJxPK0SD)Y;nH!oc}Y|qr90dwkO0WLT5U!txH-EH*x>zEA)<4PcbJ}o+enVh>GPQR(76(QVkM#YiPgq+v9XS4T?99ew$#o*Dm^AaJENAj6`{8d{xt<}mM_zb+Fw?+WZ=R}gH`W%}dGIDQ0Y2}?cN90IkW_PBg>3IZ#+jWYx%m}HZuk@69#Fgjv8WoV-MapVvpFAW#MKN5!qMYd@y)dPfeIl!Z^)G72fYr{_*9AEt2G=0sv`}QDw7ru=_DVNF)I&Ha;Nu-3#({QUjIZJ~%rYIJ!l_c7;t2@(RIHgwD@0gRq@D~sNK#20GL*mx$q?HTlVqItaH7k$@tN9&uIk*5E8gcXMZL(F>nNda4ghQjOw3sI2z8OQHVO6a^kg|bFxeDnl(I93uQlF{2O9a%-;5bkDx0*HkS1`|B&2SIkLS-JS0Kme_C<SEiRI}mq5KTKmOQnp_gc!|%z)Vkx2I}5o2j>bA(f)XLRzoiGb-Q}u&w<8hc8qWVhK^1c0ZQ`ik;}owitt4QbxOIW~?)XGcgtawNWwl$pXaLV5qKAc0LlI8JiceDO7r=NI>84AXif5)94Q@_p{<U0UtFU;)KM{6PS|{^GO}u_>SAZ*$_LA(#l_lc8wbNvAVD3Mp2jiDZFDeWhn%(gQElcDf>7K({nAWj~}kUaj#o^crmDB6mUnW7MLYEGJ!ad+*<=Pzk@|rKoiCoEARikvyxS>2G*@cOBJkgputm`DRFnmBD|~>+g?o%17QQT$Z+5Q08R5_jHg6yg@J|BiL*7t$#goA=O0WcXo0e=TqWMn_dk!OP^X&G!UU2^aihZyjSECQKGv-$Lgn<xx(N&HaDfP5d%jB_K~wqAmwy`y@bXCgzK7YtFzJGXArHwSvt@6lg3G+Vlz8QMJZCs-<OT<`%PCIDU<L=7R>W&+o%Dmepe!T*z`FNELt7GGySNXDgP0|^dE0d@3Fv4>G6Pk^**J(u-LhuHO{5a;K4MDy4dA?$Ts{o*XGJgH#Z|8AFGDvu51l^^3hw>2=PCI0rmN@51+gYgD`xVIpelL!Q{qP8(Y>ah?PQ237tmcsO5J)YdNT9PX4ie@(0cL_5%5nK<)L$P2#@S(q(w{WyID!o(^sfM3amaZxY&+qk&GtX!UIWj>NeqCBRKog<!H$O5*8j>pQs6P^@0f`kal4$J;<>fJFtT6R}|m8Y(l8=qsL`yuPY%FX6ZJDUC+os^GAd*M>#g1EcesMYx*=BDXw*bj#vAYM3`ru$Z-1Qm!knFH(K+-o$=hmn7D-LqPG7F+=jPv7UsawqKMq=2+stoIK93omJkaN{=vgK%N7@L)-v#ZmU}}HzIdQg?G%+AX)0trMitE90Bh&5SjwcBHjYd|Ja&9m?(X_ysGgIg(oHdW!iwIS)dxk8QHowzafrbs49wWN4tGIYRm0Qnt0|$=uF<%RiMAf$;1L)M=+MZPN<vJo&@3At96Of(!{{31(`dIRbu(b3&TW`?L8K`&!VhBVp0A=j*kNk2lc#G~WI;Ta#&4LvkNOtmz#AUK7)nNC0pmki5h+OYMNoyLLWm_6=?*g(iX~!1v<#?r_Jg(Yo*2zjwo|7F9jSeYCE>OBequTL^)7?ElxYZ~qPx0Y5_n;?V|{p2S*m2p^0R$5Je*GV*+Bc@S^vbXo$2QFaVVlEht*C}x_79fXgL;Bk&8}Eo-4v>;g8xh{3P~Qrz383$Mw|^;R$C8JCttW;Y*vNoFt&;l4lte^%sKUbTY+JfoLAx-|?Y2cOS~%6IqBpcSUxg0dj;6Mi|ttT0Q5%Xm&MF4Ij~9?k?9`vSt}}Zg2)K7ZGU_BmYFGjSn0IJU_8Qa10ywX{~(dM(>C*e7T;;1r9XcJG$IC@I}6WIGt&=()kPVOxY?SXIBc38EK#(t1=GNXwEfj+85*U_Y~#ism;xaRERsQ%#oMnY~V?Kdc&S&z+ZF(#shEQyjh{hJlmBLmovyj<%-(2X99?Q6sXB1Ey-I*Eg&q#f;QwBS$cAiCOV#QL}mkmZ!VC-`SU4rao~!DEDKa*Kio@_=E=;22!UJO3gYk)3&ulyU`ow~cpf8n@WgXS#}qwaq!sU8QHydrh<)=L?9dr&?Kvwn?^;ZiaYSfxYLdj$Gd0gk)yG^h2X&ZO;bYTiwstE0-b2Gfu~OD~(nJ%UEaR~U*Te#Vqd*yh_`d-ZxSR?{WRKhAE_)n@jV7t+Z>txxTrx9S)cTeX(nMpmH*d9E@y_S-&i8ql*;Q@g?*F9yJb3EMLMfumF3CT1!dbHV0Zz!rfpy-kVNNr!God-41sNg-GajZnRT7?_P~zvSd=j(iAng>CTexsYjVw6(SR)!!G`S*|p+1~k<nl4l1jj(DK!R61^Pyo!0S8A})!FQ^{jJwI)lt=9wE3Vz(gqzm)KyJ95vfTRC8|ZvopG)vorlNFiT^Zif<h$YTp}%n+ce|c7Z>OBK>F7TNK60zvgYYQM#$&btGOM*_|k{XpQk(U2as2Q8RBL&MQOiNpSVNw(%JlpUdpSrFx;tBELQ6CC`0{P%6IwUPq4l8cpS|6yLVxz{-vWa;)?wor#ryNky)yCJZqANsQyo(xW<_ulr)c2+SuMhp@vS8O#x)6fsHgk!<otkZ-CX6T$+Bok0VXBk^dc*IXpZc6&eC516@TV_X0h%r=s+l>#e4v5%hL!e&Of%_9361>}5WgXWaC_mynq`wn8(O%9gQxmf)p7N|c1!{1|M6RPoV)<SWZ&`<oWu6M{u?i#nnYCC?u10{zu=37NF8u057VP&yr0anET&KB#Un`D9<_%fY5p3j{Z~vJMK#6mE`nFEee~;30AugXJmtP|#nv90$6=ymsAMhGi~>&d5boOhfxf7b(IuX;loOl_=j-Qvl$8-PyNg_1E8gJ^R({Lj{~rA9#Kj`xkJOgAm2aIKtO-M$6K3Mok_@UcFa$q!hqTzHhAgedziGESHvP-q0|y?aL8F{Dt^==EAx0*5{21Rw|$VHTQoch{fvV51O)8g>4o&#y+E>YZ@h;AU1~Bn0IN?m>zd(f|1l-CTL=0hXu$2kOup%C<iY`@EYLY^LK|FEvNT!oI?s)V4h9{oj&FjB%HK9=k(*vq2+gjoK<Gbs}KKJeEN#eF>}=a>H66tww+Ox(s-K&ts*Tmg(4Dy$?Z2Tf776-rxNzob_Ojrrk_f-m0_~D_UfHl3aV>IgySF=u(^Y;;?X-F&MGAmcDl&G!^V^`{MIpcgouF0>TNFM<w%mhSme$g_)1Zf?pAITqHi6ZR2BX(&x!0Q8lmM?=EQVA0YE1Odkj?x{-af}YUcKcSHgS18Shd1XCE{IpqRY(2T$ko$*G76l=pw|horopodMFA9Vdt;*M<TLkdg5o|K*L<*3I)im6=AXZGB_{B-RBoan4JKg0NrPO5CLJH=nnWS38#;lHh<u^k8|r<#Fwmvzfy+Mg83$4MZ_?qAndj<tW944Jq+(HfKVj%=<UtNH;~ANl?jH1F<y%roz70aRmdTt)VmHy7L5y<sQ0W-N)xd0#DX1)hMAwb)_XQtD}gBU~aB1^^z4xNabXm$?93Yc_&v?N9p}&YW~<48JAZZQ0aD^bfRRG%Z1*!YTJK@vKfcTnp5nI$1|mkqB;#`o=(O9n{Kl4q>Dw|OKpmZW<xXXQaV#Go8m#gM)`Z@m?^a~s*X1}rQ!J!Yn4jApz9KoePJQvWwbH#43&wo5RklkOV5}FoxHuf%tnbFcth34?OmyRY1mhwgx(8bq?uziHgdTUk$pD@=jxcaX!{D!Gz_~rp3B#;RXX;$ZVLJD-&`$h_LPK_NL_Bmht4ly?rkPA=#Ip8mKK`Brt$83Bl}hEOd(7^--Z<5<4)ORS$F7{LR%JIFVJ#mTghf6b3C{ma_P0i<zDf)jY9gNcKW*C2QZzO?(Y|Rj!9nVWr@?-K31n6RqxkmC%@<YMhle-UnF;n_uCZM(%TfXjp1l=Bzyaw?{~iys)WhzfK0u_{{P&sdP}+Jx*=Wk>UJ>2{Pc6b$Jc?fZDRpM7J8g)>lzKvF@I!+OP|5AGJbzBxS5uDCno-(K%7bApRd6SCRMBgC{(f~eZjpdIBGGwxeO9%FFUV)RcYR|c|jE&5;9w6x<p2kwt3lYY{$I3JAO;y;Z;y+W)zsXY^Gaw>fk@t5gDghxrc`YbhyE<wp(=c+*inwwDKHdnDR8-$UsRj6%cE%w%|woSQcgdxYP`<whD<o-HCpbY0kzWiK}fD(4VEooy!ohxPbi+9HsXrbPQ~g=5o8@cP5+ObM8bC*mjd;9(WL`z&OH`(==HG91}{i%qu6qk~Sh~9<UaRO^$E}ex%ld%T{&0qUZ7ejhBT0u|6#LMhGmhj$8~UD!$Nc9N!ldeCop>aK`THP<2ejhNq{3EDh*hCgMrO?-#_0m8fTKek2&BQ66L6?H>O~=n2tf;0!B4rA4;*JXN8+LUkkCIQUs$^~70Z!k6{TMNs;LI?9$Xz054*w|sFY5QY3rOqRQo1SGBl@<3PYEm|)Nm;q;Dz*6)FLnunQ{;4B5&Av2+$jC}tB^4M)2xLXTdB^5;IT*cAq+j@<h<gl@AnV}n5_+u9z$ANqChXKbJ0+S;gp_P4>?o+4H47MD0*(lylT939ODRi#VtjTr3Bgw77B@NQ2puZPM`UKU9dLZDHEvqQKwPDBNF<3M2O~-VH@;h_8l)i&sEgbRw2fpYm*=WeB-0=89cnOe)_|fz^d!2_)<-x}59#z+xMDYJ^=N*~*s=K?h}`u|p=M+_ue~U(aj-gahR^5g_W%$5I}StC@cGCx_X|r(B73;r$0VsGxraQ+2y;up&0a$N8|dkY%jACbJr81@N<*>W4pj>K%!_5$YRaRR)!vuzFM7gXj_P}kLX-)ThfxlbV;~lCR`Ey!*NL$%ij86Hkmw%LiGjK4*^&GVx^yar{&7j9BURMMqHF;)uA`(3L1kKlHtr3fGOMI;22Z1Uw<V(%&7-XX0zF0rCCS#}s7Za9T0R(ZV=<mzAsQSpivLXiEauE>R!!A}9StjM9!A^#`zT&?k?TZQP(7+8^cLv{@I-^|Dp$o)Z<v^}oe|qTIf^YrX4JgG3Uv^*oWbfNEjChQm?q04k&jWG!9-s?VOIrfxZbao_0YfowB;mq!Wf9-WDGET$CbgjH3cxzOu4cUSns0{trGm9x&fmsC0e+JrN7HsWNzDaiXIkv$^8!`mH7$bsY*+DIYVY+ZtpE^K^KiY*@R?a7bp$TlnD**-C$-PGi42#4hqwfo+4(YhJi<G5v4c9AZ8&3T$<v!Y6YeGj#*h=5zK5w10FP?;90Gk{Yhn@AZCC@pdsIDqnI}P*`^dl5IpatalB_koN!P<H155@i}JyN`Lzi`ek|E0yXwbsaiovqFc|eH$95}Ncl2cB#`Dm*%(d!~7G2O3xX2)Vl2&F&!?9@tcvC*ZQp7~IOdYrwIfo^l*H$^&D%^oou3>t;i2#PR`VsE1)p`pnCP=UxVo>WiJSOUn9r{GiA{6rOqq7Nh7sAF;7tz+xjSzWat<$tL7Aa@lermd@fT-v>Bvm7#0pNA|gFE%i#TzH$2W<#YE4Q!(-P^UDBNrU$5?!Zpfq{UK2BT8EE;`*kzr*|18;$unMDXH?B~Ae1I+9_>#B=F@s*KCkbQ~m-f9n^(MFK>b@b$2_&Azg4j{IUeSgpR&sK5XCrGOEMhUXDN2UxdVWupi@DA*Q@#Q(aGp`aIA720$-w$M3vs~h4zspKLM@x`w=e)~%!0K$PWE|G0nFs^EF{MMPtObBMB&_H)Q)qQ0v1;&j>LcRIKX((EJ)(99uFIRLtiX!O!Mf+8#jj3;M^N8v2C<dxXqEyw1R9%uf4==5%O51jR9GCOU!VNeIoZ61OKB2pA+;ziRnoKVT@6J5NyGhNho0Gu;0|9Y;%OmnMeg?q<G<xpCoNyhW;}59`Pp(6Pd`{T%USrq0+eII?lT-4uque=8!UQATCzs70%LqPkirpI@#0geV(*rQH!9P1o4z;%(BRV%Jg~l~|rU;j?RO(S*4_h9<nQ|K-*j^TDE^)dy=T}eV9JG%G2#A%IO*`3kVNa3_AZo;YGAwb$oH{0RyortyP*FOLEtS@>b0nnv1M?8cCkIv3z`w2K${{0gt1)(WD++sL`ysiiyw*>tXSkM7lbc-te%jt6<kuz<fddtVTG860#>JBTa>gHHyER`K{$7P-ptvk;<z%!6nz(t!a>8W^b(1rQ!1$pkS!Ogn!-qe>uAIf24~akE)_>@y-uRCzer^77fT<XJ%T7sM*k&~Rxo@{L_~>w%l8!Dx_G+_-vRtxdNGsZrYNPBD(MX_+BTG#8oA!5y*1{dq9k*>dp)BACT6<|pZ}jymODfYDOhjwiH2;ce!S#r-JNh{>IIA52q6M0kLC2rg9U&pAx+QL6OJ_s4mcw=Ze!TJTrzgUn*~8+3X@EKx3;`Z063Jk)KnxA@jdZy9F@=G$zW^-vj@a|njJQ3|4-Q3~S4ccjjCh!Ob^l_szEl_X$9fAtD%qiAUUuB!69QLhdoaa)p4<<uD3%w5jsvx|tdb{gF|dUpBv7Ybr4W7Sa^VeWBRzh}0ZIasBg#_6OE-m7#-x2iF#`jby$EDhkVZodShOwOrVj2WVdi)t337>xFNz(H?QR4~Ujxg}<FoGWpJJ+~0NTYiDpPWtd4ytAl+#?cAX;(8Ys}nPsag9$zGNcIp5mZKbEBw{BXmO6NLj{hZT7yxk1d{PvPqmBt_Ehg5+a75!zC{F3G;CrB!~!x%1#o?+S=dDQW#Gp{QOn7;%U^_T;L1!Nriq~ojQH7)ax9JIm8$Db0>bH;^D|lMyCS=)auE%@FJonfZ%ZbB(Q<NQ#=3UNN`77h>dI9GkE7CY)l)$3j|XnvHkEV0JZH|h|ECOM1dkGj6Ye!MPU-WXx6iHgYwzWAj4o?uQv?5E!-%w5-iop9Cm3r+(mq~48vN{-%g;Yu0?rz@NH{Q>}iCPyrG>8J{<U$^T{LghSd?C&x9mpA266Au8%%H)V1OVYUeZQQ}#^GLXwu@Yd+a-Hd`eD67fwV<%_CWQM1+(D?)rav=hZgqv2n7><`X;@8QKA2rVI*DHQ$17Knv+w{#s|Wc?=u^4OAjvhSAMxEjoB8a0u9y*I}`7_534%SnceMvOv699Xw4747d%SdNM2Z9xsVO44j(e6$*{7*%M7FjAN~mLDH<GE_-+L!|j$2;L&!E2?unSp6LE-X?~O2e_=%;j0C{v-D8%`>q$qT8qbmsM<LecF0i}iyvQea!FF|Y4`Xg8-PIIxY|kLGRWcKvv`I2@jP-JMP}zad%VU4s#?RO#|s{6tn#lN<%!5?9t4OPo|N5D{=U>jEig&R&eR94^aFvlUshP>HH+Fx>rxcfY9A5l-2hIpR<G$$dM+8nH<U^jKDX<2NV<pfTk{K3_z>I>F4LL$NkP-TI*arNlhhujKkWIn5q9ClG)755&fnfzGKIgXZ$7m9e7by!%N99^$of>D!&}>US{D6+CnAFOIDjHtHg_ryxyb;nnH*#(X}L}Bt-VXy7bm@$QA7>#1RuQev&!4;D%+a3AfclK*$ZIP303*B43%QO&UJ+y+%%JW(`L7ODt%Fck)ZK3Jgj4;W@le~g<y2M4tQ;4h{C1fApw}t+V01qi-|4mOg@{{nqtSPQZ$O-`=Og)^J=pbZwNV;L?^%u9sk)BG|UR}$u@bSfMwdKAeCp`AnO!R3;RE6i^V|jp}b68m_QHf&(*W5@uFbxRiw%vd&&xvrV5KjLkS{pG~O7@6j;j9MgTnY{kTD$%wMN_ici$$9+6h0;g?~lf0?SYpTz;DhPW3hq&*G*q{$Uu|Bb!YSv8+&7uHuRe*1ZG)j<)<?<I>S;U`yV?3GvMyb41&e1~Id|CAC>vLLymuxA8{Mg|eh-uUez1^tGpuot=&-1Am|>zJ`5Z8KJN=4!sW<$BB6)ay&NC@_J9KR^v(Y75?BBX^++ib>!@%5M|(%4>>_QSAtZY7{}W4kJVTJuGU0xA@C;6e!0NrF8o7^Mgecvo&d+8HEdLeN!o+rlJy6B~eZLDo~L>bkqcB9=v1fn?I{2U77z%U8~<xfr`3Ag_8D}Y3j6M)9Ro>aBd@UqDEwnpWjW*kipiK=>0A$uvYa_hpyQ7c^{&_Yg?uM6Z;hZEx4m{5bz`GN2ruCu79cy_?VDPuUqF(G{RhOcm2+M!~SMEiP^AjhKVgq=19oxKN*4WPS6+Kq-<(uiG-vh3SdcvXyc`@lhZR<<YXR5;X4!Pq9*hD4{l=JlC;TnfRYY|6J2JuV*p{zB<;C0sseHpTEeeng$BAv@)H%yZhC{wEN_=MKY`|YxdIIJQn$3K!5LQ<{CEqIOceI<4G2|xVLQgs3dKrAL9J6rWPN#{fvoqt=7}6Hn>iysk?SH$ZhYT^AP+8Pqeyc_39`s(=YoN$bXhQ}WjZfwA!&It{^PWfmY{+xy(o4br;L2zR7b%WGPJ`3bO*X~!0upeNBdqOS?pn1VD*Q5-HGHwfgqfOfU)tsp|#nbjBay=A<@`AJ18pw6QD7c2M)6r@2LRofR?t4Q)E`2ly*#q(1*oW<rE=NC@h;>N2$!A&Y((tNC-VVe}oQg#@)6NE%~Z6^QJ#IjVp9{lGN+AiGd@@6N-7hK<Gp?FZz#Q=*>o#!uAB)(A3m-pvkO<;mnQpO8g~@I6NrMB;byL^ihKM(hM)(l`5T+zKG%^P?eRKNSQO#g%nn$0-XxNCM=dt>9BgfD1AMgu+9)l8ykE1?}?!|Jc_@GqZ49`i>!HBp0a|#>+`l#co<8r#K$U3GIFIda4OnT5s@Ol%<mclCp70k7Z0B0Jq7BNRp5Ub_+DQNdt+A_u2?nplTwY<@BHxHs*aYNY$9tX1N61UPw}Cky=xUeGUp!r8u&!Y<Nk!SGXT0w9vga-i`5iq-3_&%$gNBd8tp*k+y-nLVn&Vz?=FhIJ0gcWet1Gt6;RH9Ab_8MyoEyBKk_ogj{UWIMVo^2nU2XA$5Yy}cq?eY8B&YIB!3u&1rp+OqMT209uj?!luCAMek~<WVVRuMEcxHd&*d~2mIQvZ5xd-@a`wqx@v*zA-SbGRwRR32KK&wtkf9XliMdd*JjL>pfoW`>2)ndE9|!$fqmSL2-^NyBc&bFqW6x?Og^=0tz46vwc4K7*TklO(S`kZ}nAjOKHpi9?wyT{mkNt=d4DanXm8u(Kq(M<3IBJvef{9h~@l~g$;H0bBbW6tsrjNu=x3_-X&g_e6CaketmjexOybLX9vJZgy0LD&jY2PaZ_4~U1ju8@3SBLX;set_fj)K%kgnf3Gjx%6dz^J!I&x+B^$-za>HZR+c{0ln2n?$Vc)jU|!Z(VcBf}*7r6ya!2L)%K+&;!m}UbnM~_XeSr78PwnK`XVqv#K)%CTrR*&KW+7QmJjqL<Q3|Y}7BBb%JyZ3qT3@h9V%(nSgYyO+k=*<*l)}_2HD2@usQ#4ByTII#QUTWudDSYs5486<-&KUBQxyf<j?+yZ}xs5?;qHQE{%PWc#3fJA%@Rgv!uMOPO}1qE>|=A|qb1iurd2#AYNCNDjp}t~lHToPbwAFKt-LE$s0Y_E3i%jFzDkl76LQgi(qmWgQwSpqk7w?lmV75h?jL!ey`G;8FkJZ4!Wp9ZFYpnB-R2uS6PGYKj_&%bK}GnTam!88%$1jQoIU(kk`Mh6iz6*7tE;!deWg6tIn>4~uOq{yE~CbRfM9cwlx5VBd>xHEK3IKNmgqRJiJZ`*lkHdxRjTq6L4m@;H#wqVPf!v@Ks*pE+`o(*!F*7qrUowiXL^NHFMUfZ0`|&pkV~FyG+jy;7Q*OinaezhnS=bwa2ChJrjW4>28Z`sZBh+LxXK@3}g5`0r&5cF}R1$MF8``62-lcw1(IrDyU2AVL_%^e=q)pWro7+=Qk}F;rcd6oL$#;0`E<U%kkWA0R9feQ%~J<0Rz)feyJjcqwWJAs>txGDD=~Y#f({D{tM8=l8Yf-GaJ;O+moO0#lo>1+@xom|{KAiQRW+|FJ^+Ou%V+c@A$Sm||b9@4r;#eEQ{G#0937rW0Gk5qlTZ3X+6&4_J)8Od$jKhdfe>5?z3P?rIWoH;!yRsvnpzFwI2sap6_3N!M9K4lThq!DujA8l4@$3rt)nU2pdUJ`6=*u=eUy^RR|AO4TgVIU>yKw?^^WUV#EC-roXq)Yr|sNkyh)LC^>NL%%oAG5My)9Qf0E0YN!ZAV;mQGij)?UA-;aI$Tp_U99YjT6n}GS8oje#^5UP#0wA9`PykzzZhWQous8@(Vol-Eu_h#!IYsh>W!4?YTX4BW`$VC4-;jub)>4oPAeMtzU1Uu$I9y43{no_)lYeWXBPjyhTeEXy#!n2(>;7-mowBRxENM1BigOtl+Xc6kJi5!CK7XiY}`tK1-?lPi){^p1QRGsMt)1MVqnzBFP-l$2`swq{q{3pu6QG#q&#tP&%Q!;xbhLEk*-+a%#bnCB@UeNt>^w@)a#S14X%*?xZ}9PrSBgv5bFbsMCOp%GWh%sgsWv}M#AZ<%pUMjh&m;RQZY({u;EaIOe%O9%e<Wh&E9{r0H{(UnX|;L;t5-g520z4R`zU_NNonl>uGJngDldriHlK+&>delAS=jcI_8vGo&t63BAH1D0FVtxG@dT!(vyrbxhMosmV|9afrP79O5ufFIWc5@x13q9w_o<QPIL;ZS!0Y7+q|CLv&cjh<E5RM;9BcDHvstEZ`;h(XoX9j4*b-|P*bislQz5dDafEkr>Xr$B8=veh2JZ%CFq`GerK28IRiV}G-#0uB+UoB2Md6t?mhe&t5frVIk=>B9ddAUH<+*z-P7b_x~GHt+{4X-%cRJq24UT6cb`bx(gy*dCGPdb*;Gp!-ID}nbdPPS1h3J5Q#c3qTPS%J1=I+Wo&SBm-SQy)`9JaqKQIWEqzr>A2+A@io{hI5lsbZ`22@B0B7!?x_(-jLeRDw`k%s*ZF73bd;mE9-%dNLCmB*fncMl0h1BE`CsklQEA3&6uZ`X^`p*r@pk?}~2W+UxOecEJ}Nj5#F9lfus*=rTsSJj6u6fDuzt_(s9sB2XncdTU1<iL{l#$Tdj=^*D;S6O{1#mZ+2MAx9Tn9Mdi)mD99B}${vk90Bzt&5b^44-~m_T`L74r5=b8RRdr;^0q&c$SMZW5TcX27(HTG%G?wQ+}qY2xTyk)($%jyACf3=tY?lv9OfE2rvb=(uC_50=58s(GpV!!Y){*YnY6oU%Y634n`}5vm6K@0C+>Y^X?g_dmQ^}Nb6dEtXyLcfM?LE;jUK!Eun~y!xGrTW{J}PXUF|V&D}Bu`7yApLPd_YkPf@E5+PYADTDgiEC%Vnfv}J7f3qZCi=8NQ;BI<hmJ@j?XH~x`ctwd{O7OQ(@8zEv%e3@53WYJl|1<-Gr|`b2a74|@D&>=57Inx}`vX~M*}XJ2R|#r3XNEGV`&<OkxNxeaT+K4GJ0V>+RSrlEGC>`1G;Je0&0Z%0*Gz}fw>3G&z8aZMZ77%@MU@sl*?-%F3DUoepnERwsS1YyfU~f~9(vr=fx6RTSGX2Gjq*m>Y86&>cnz;*SW%LYU|%ZGGs+1PWRfk=rAOxaHT5`-5XJ64=WOqADPFcANft|5T#uQuZWCT1iDZCX)zI2iNj(_57+U|01WnH`NjyuJe-g=RovC01vQ9PIaY;AWVtUfw(B&8va@fus`&pQxeSUz62C7JIfR1!9RjHwS;S;8t&kqz04?w60Ra@a0B0pkOrNqdspMwIKLKjH`puk;ZjNZI5p_A&%Z|L|tHX=WuP6TKc8ZulSH8(3tlG+ibA|H+&9_=4;>v2Qksm%C}d(DSHh|J$)_Sv}fa1gmv52sba1s~PkVfVKR5m3A7NIv&yQ8pNe%vQ_KT+Wg-2ZI;#f{Mxmgbo4y&}?`BG+L~JT|t4xg+gfL0}Z<B7Ab{!8o{hjns(gUGo8|nA83#&K>%~e7?_<<J?a$+ZdnBjs8KTdcj*&;`V}M(VOewa)de%5!~?>kYBL<NlnUi)&ML#&OHmm2YT6H8@c3;`gTLiv(Vf3bsJ7#pA;dQgcq^YK-|!oRBjd_#F77k9v`g~Tu6dZvAk%1of^*H($(Swm?;nMQGs%b1R-J!?kg@JXK4=T1*L89udlDA`0J~0|tX9jA%%0XmA0-CDGLD6at?y^aYZjX$X#@~~ZGP6J>3)vn^C6X>fzqHH9ZGN0c+j^~SV)nDOoifGSkW1YKX?zc-29A3X0`}rM>`(oD`cc$X-scOcdH;Grm7+)zG0TN)e&{RU2UG#=oGLdlotvwa}V9fmLGr3u)pud<-J8{`&irOwOy&-=qiW40eJQmW_ILFx^_>*e(+Zh@+qe4rlhT4ni3_yz1PHW8$ZxT{EKT0;={CIfNYd~NN2&^6Q5hsg`qtuh9?eEKHNbuSCDmq^s<coBAL7b9n4u7Q~K$TMDF_m1+d*UUSXfn8skDO(jf~Yr8ZKquMF}pl9XuZ6vbMCoJrSFH47x7D2`Yv%P_-XjbY^*2<duP@RZr;Q96F}iob!VM)C+e4@QuI{0Ze{+=qd<x$kt(eJPJv$2humhD=cx0o_l^2h>#!@hT;2IMmj;b0Xb1hn#EuS&ItV=aauF!igsg_W$iQqhuk*@W@}}1zvcXab3Kj9L=?TKA{#Gi6%&kxEAew=RN-rnbXEKt)f&9f>mnDkK7ai=?30$Cmn_iafh&aeh-_E)1Q`+D)h_mgQI_hjKhggj-0JG{hg$9Nwr5z(rIr-<qr;}x;kZ-lvQF!GPZSLJ9@Du00#Yn0DdI=&(uGCSZ^CYZQ>9VHXAdC;GmKtBletYT~jw>3g=O-A)vXH(jGHzqITRJ4x|&weEG%Oqd5?j+_J?zg_`fjePkSf=^_pe->Q`(h8ZG2$x%b<<cU_-2gyzpeS=?|vPBko(_N=GaRt`3blOScq()v%h;YN_U8U3A=g1xF-$O3)!?hLR67Y#m(MX?2Bi*4!ryUv2JUF>60{lsM9{D$l)^q)ckQ0@7Wd8|~zlaw|qSR%+u`~!Q#R-^Tq|_r{od`3MEiODg$$6g+1%@&YjfsBDH#V@qQt-O)!55jHOc{UT2b&jG)uGwWl17!e{O<Ha5LKl`?W7G4F)a4fH7<{^W&=y@43v{v<Xh-+D?y3<6v?bi#Uxh51VI{S8zW9m3NU@-XyY5C`|h<A)@rn-!NQOFi7Y^tyz9KSAMV<Ypor70IXgQ$^fO*SFw~mG{^%F^T7CH=1djA~;sb+Xc~(_)Om*R9(d^}u830OC*C-oPSfea@`I9WG%iq@1u5_uhdQzU;-6$TH@Q;y!XomEd-}~<(>^!dsJc&N!YvYi0MD;``?UfK#{ETtycsCp`<JNWyLg5%9?C4ZKrva2BaqDCr2ow=<Yq{gl5LOVkrpArC1(%$4>7Dmul2SdOQxwCY@o|_#%nWhJ-dorSegH{XPULID3v!myFu0V?>Wie-&Z;Wg+dLRa(32fG9Y}<#S><0zKRn1+c77l<kLb+HQcb)EpN%Y5OH!#MDoVG?=-coa`~StO&w@CMPXt^fywSW8*0B{=`Zvb7vBtJq52{k($yyfwP1Km+eq&1mRJ?O#3eWapG0FxE@}HAi#bx_b-T|PhZU&vZA{LWv3Mm0pEJ!AznxkM%>Y!VUdrnt0Prd!BKC!tQdD_yE5x!z_Mza(tz#JEES+0vEMvGMOcGq*_#e9p!;Q;mAZcX*jmUKQPYwLgi{AC1Z@^ioVS_ZWY2a;sEfy)N)0A`DJ@9dVwjun0%mCM==@9E=R<2@*;tM-76cJH!|%4AJC$VcN;=_W=t^$eDGhAUlCpJ~i;-w6ZsJ{+RVH2h4)-Ba>IM%ktx0)k%<=Vm2@dX|tD;#8bi{LT4p8<6=dqkqP)?p@y;LDF<FEgh6}TQw0nLcv<BCLAu`kFO^+4U~iji4wI*vt+~~q1gkCB>oH|=qjPS`>&Nn!5I_&^#g5%dQOzWXV@~v$T%5qwYxMdFUUm0DdIe8&cE#bvb?tnU?7QdJN(uqo3ZMh70`9KLC;)<2Wx5OMwa%tCVD8UA0N!{^C3#vuxd%@sS(lk)FEz_9`ymz&tfcc(C{uGH|Fvpv`UVK*LX4h7gHRm=jUeo4_UjhUch*Atj^WlG0eb5K9jPZJ~u94D^lmLxBR{6OA5jcw32>>4TxVk77FpXEqL2OfpNO^w5H{f2chX&7aLs|zlx{}7}pHukMx@&aIuFSX1o$~K*Rkn4gTQ73|XodvC=E<%vhnHIO5tqPng;WrXu5upl0D>Jz$5`WJ~Q59(s>4arypDu#zqNmc<l-_FdKO7fa!}HgZF0|DRH@4GAI?t_{rB$zE6@C~)Bs4@a4PHJC-(+5Z#O*cDvEsD>%aRiSe>1egtgH~FP38lmqF?5Rj>fp5e3Ja~QwlW_#(EJ`#t8Y*Ro0-)S6-z`vLk;{Pj<2RRl@RBRkF6GZQ|1<5_=@>=c0ipSP1)|UizNY}u;*0|+hmvO3`+BsIe*Ml~mmVEk*>YQxySjXzYGi`G)AAKRK9TSUy}W)TwYMv9Pa`y}g2Kb*L(l3XA8Z*_KLq6C*_|~}@h?Tspg><4%O;jqLC9cSt0j|(Wtm>dd;Q{pfg?22>1N_TZ2s4*iCgCy<V-2SC{ixD{w4T3<i{eC`>nFFel#<ExFj)BfjaG_XG54NG>l$uDVJsz@UES=gXGA$<q<W$6nr~5K6L`X`zYSN0RXrfg;|kq{=dhP4zlUu2!^%QYNqkB{Ol4j(jbvKl`j)iWwf9I4<Bdia4V^+?#tBCYZg>prb;dckb4Tx$fq0eJe6-0uxBXj%&M-L+(WI|v^5IVhaoi5T_>1P#Nd2@=9H$ezkKXQtM*$K&@0NL{cJsW8>e#gx<CXtG~QB+LYs(2qP<*hE7~D5=`aLbP#8*0!vRtzD-h+js5C7?u-uXfw@JiWy_HA9s-$jza!_8{0Hi4>*Q%jyPM*2Anpg3cU(`2ZV8^L#Y(?z@C|iUS?kV0D9Z+b6f+8M<23QFi?)lKlPVzuusK_<l+2Uj1XIVlp#MAsw*RtxLTXd`wz-A=Z<8qV&gpLKI@GJab@_n@G%?>i?^JW@4{EkpbCQ0hDplJlNeK4FEG6<O#&GbFXZ`y@pY*2Q?uJiU1H>;oMK+*lhia>e<W$>q5+0&><X=qzRE%luQKmC*7$h0vg4gFjuKSN7Fcou{%dt;-WoUq0F%5O1UYRNZ(xW-S)Bu&q6R2$mF3F3hZ@+VRdADsvf-X!kh?VowAMhR8jNUr0m8@^;{Q@S@Lq?rDS1#`<<ASb5(>Qegwrtet;r?hV}mg^o>4t_#Xg%%r}X+ma^*RMLc9HJ90CuDH`M3F|7i1wH(UCbYMnHdj*BvPBoBnWQBdQe>PoiC)5c&s>HJXIY~aOycd(zhrc>%G|t^{jl5S~VZ^^m7X-<xLR|>!(p$Kvcg|Z~~>6AG-o{gc0iNUJA2GZ_~ss20CDUy7ZU;n83eSKpdvQDVQP+V`3d~3b-X{ot9Osm=M9IZc&FsEx)CF&@N`kLn>tiZP@xuJJ=DQU`woMRu4W1)xy+lTZ1aUcO}TS<uo3n249Eci=C9MJ%cSTgifnPOn=q?((<}cX2E|s3@r71wwKSTMub4<Qx*Gvh}*9b#9uPR=V%Dtn7KncXr<|YI{5voQ2$1irEm{sRoHN%nQ2ztU=lY{zR2##@b4gjw;C1iCeSW<;0qK(4N>9Me*r&*$b^ej56RwK0<>2M8De{!F{u3U-n}LSLpWpUtK?FJ-*Qo0!V3b#t%jlxC`lEELAD!LPWLyYIB9>1J@@|QhVwboU+}QbBr3#WIRy^}8yd84^YG{PfhUt%-Lv<g!!h&bX9xF27~fJql}Ot2Ti7vgy_Di?Vo`70i|!9ri|!AVODCKLBZmf3io_?X*50l^dp}J3b^?WS*30SG#k9w7DUFi~wz#l#rfem^pJb4JkFI)^KCWt=qjI2&hl8RBuEG=@;o!zXFHhV`z$kQX-Qa*=qBH`GqxJ<)n%UR<WAnF!#I$~jHeL67{Vl%W)R#>hJL6T*^8=6kBKzACNaIg@e{$cWm|LKQyQwq`diZ}B?xISibk@*(4F`Z#Xlsb6Z2X+NgdE$oemCfY+8oc=`bJ26BKD2w3!jj)_1TVaJ>S}sH59vF!gjvL%$LgTmg~vwkwco*HuLt=#pZiTbm@IWA1D<)dLo?WI%!d<Vl2D<d71qh8tfA&`kDYA)MGD>Ym)%^RTGN_fi4bg^Jy~{-`7xloIavSSfCjV^2v3fCHd^V%a7p^G4Rl;^9IZIR<St~kQP3Gi%9D=2QFt%9we?At(QiD2uXJ4&ANCyt=dHC$f>}=9jlY?vkwFUuL3)xY*&puFZUvt4AJ}xIoz=P+v)vH!*Ml*#cnGjfA}S09I1Hu+wQQ=C$Hi01X+R4{p+1H2Doi?N*p7za~JPDpszr$wk22Hd0kW>i3KUH^-R@XAvvH5sjcM7D;UlsJZ-9F5BxhXg%k|s%&5fCXh5M4Gr2CkR&LI=m6{N<J!&gdV9ME+)j*(EW^!Z{Z3acm!(`jSaXMm@iWgzH<tnAGALq-Q;#I_Z_QBB<AP{<f;YVhGFVOHZ+dRdAMFs}21>`-hCAuC{5~`$oEt_YD($D!q76U##OU9VpI_?LSq;5B(ZwxO4AbMjAn_QfyEMTm659wWO!+B@lnO%RBE7O-j`Ds>%N(e9k?sKyX$o&9mS4-hYg2s*c92^a~f8h|onoAz7WSxR@D|Px=72-Wlz6#F7rj|<(&kM8zf&@M$^AS38hV+}F>7euJdhfselXSp%kfCNeQUEaL-}`UK5;*cH1m^$Gs-lHpg2eI|$_IRcxQU@TkPCN+HNP<?33eG<DOUQ{5=fW`z>=UlqY?n*^W~32JIrX7bIAQn7Cqzzq7@@J_ONy0!f|nBJo0yGxhhj5*V49;dqGbJ><08%ndW$zlQ{bsoU-4LyWg22^KZDFQGaN+84v>KCriAg_in^~%fcC)wwN*CeSgg*$WE!%i%|60*!HWCOZIH~z5^poqUJx1oCS5XVc-%Q58PRXmUsHn_r$fPOF4g1I1iFAm`axV`tazEZ01G!gmyws&QTzOzuJ+%5K29l176XEjgw4SmIst0Xv$mi`?qrUqLH(KtE<Q!?E%`lDBXmA=N4yRR2HTKGGutb{HTnAIC`6wmNhhux|WT&pFkw=4(oWUyyP{2xcm{G`6>X76ARK@74pSQnL(zD&2b-&&t?m^Jmm=lO(I=-=)Prw26}BjR2X=sxUH1<l$J?rW_SG#a*F`V#FJaHilQ?I0wdz%@KRkQP<dvy1CT~!Aly2H%|_;VQ^j{-Aj#@d;*E=k8?;HQ8j-dweRr6AYNskq!W(hk$(iJcbhTm&1jH?yVJ5+$W?54f3c?Pwm@F%2C41-yjKd&J0zvPN3Sn_lM4Of9qO7;h8&I|5@u^2!W*9nHSI4z;;IifqL|=Ms%Di5A;4B)7K#ow1A-TUmeMWA#&p7Xm=43(7q98-Z&-7r@d&cHx+SqKJq#J!&UbPAd23`L79mP)n(g=i|yITA5r@<zUrE~B4%ouvmxjRqlx)Sz~X|>ksTk<3<7VU%Gi}vC}1$Qg5NF}s|ZM;|7sEN&Ns&pn4>BHkWb2zEVMCKP*^mfL<3y^P+n$*@4bR5k7dq^!=MLf9rOz5isvKCXr(VWc$(NLVIlWXMVxDoZWo5w2gmWx%lA*qtww_%Xv$p8?N^a#&Es2bLcjtIaaAryb?z@MH0%#{H4I;Sg8k2)|jGc&zn{{m7_P>}SXUPnFQ2gz(9`+i+YnNmtA(#oA}>sM6$1Wk|tp8%r(uDbM3Z*dl{5_<pIuKR7k?$?5W$w0hmw@r~}1|v6S9f6dzS^BhyVY1Ss1F2GYm*Q<H&B|auY!cK>z%YriNed&445APCq3z4Ko4!65KSu3;$LxHc#<;9)KUz6z?MU0d=8)Q6_owf>(*N9c`T9*_3k|I<L5aGk>CPHmRoyqne32J7y3_Z5?#jObnb2u_(?U8JB`+<cfRPjhmLo@!6#YW%VQjCVsZmY$q^TZ+7T>43Ny#owav%qZI(KzVy+thZujI%;@c)9INf~R;N1NQo<Kjvt>&nf=3xP0EJh+E+4ibl%Fq6ZuhmhlENo?$?N~C&|xn(w;gbb#T{0&YS-Ta>&Z!=hne&_8(buO~G+w{{q7<0AM!gt3JiB(7fB)|xh7_0){)b2W@sORvBgNl^H=KDWwJXcJ?O8<n340PNApL)lnGkLB9ECeEqi!0p*Li%ya6J=2v`20!$=_IOQFxkQ6u^yWPM5y|r1cAQX0s)Qk3z~iJQ^q2Tvl<35jb){V!!n$!rOTQ$RxZWjNEatF9F;awBM)Vla$&ZjV=7sYskXSeJ!Cb_NFa{Va9rgh##D7XK6y>kWjSlUY=jjUNCWAS!;4q;Rq)?NAad74Vqnr}_U3Chshf<5km$X*V9H`*EX*<uU!w#vwqUN|R`I)4JmiXXOf@8Mox0AyLc)HVHI*Jq;6q5Yr|P=ae(qX(o2}a!*(;I23HV)pJ^y*I3e&&)?6JKq>)1?KE|trBXR%mXS=5NKC69xy7e(sFlQDoN7M{p$<TiRgb^ZDox?P73I|_!2tfOk9xJhf%U=Sn}5)6eBkw~1zKnw!)13h#r89Yyx7lpeo5%OK;E)wlLGR>65+!$*|QV;OfDv#>k7A~ObLUzs<e9+5+*H2?fK_WU$?vyBajnL78B7`1Pgd5>)sBTug5QlU>`#`Mp;tvPbMPkYHQiBrtRJeY-Yo!sf8-w!dAb@R|Fv<uof2$rvB3u%BIo^{eZuQH<mE%`B_Sd701`>LH!MSJ)%ddeG&IAM6LSQ7*JxO#wC(8O_w6!x|P^=sx-=v4QtTL2=nJF}332mW$joO53*UWcv24u+UZyxkDdK{#O4iChZZx%s=cRsK2@<k5UQ=|?S*QUXOxqiyN(YZ%TY(joGgc!K#L<D<pGksAjHf>m>qSnujQ{qc<>ln3K+iCJq#KL*pnR-guPK~$?SNhzGO`!Wlrgkc2hi420{mi4yc2-LZxJ;2sZpqX^@E8BC<;rs<sEb_7^ZHeIDESQcTs+(JRX8nt8u6;bi25kNyXcw!Vu2hdR|Jn{=+O+8d@_FV8QU5P`gS*m2g{yVRV*EmM$x$ZZn00@qVTuq?EWTQO5H^4$sWd8;dtL7VbI|@68td98+EhYh2Cd^Al<MK2uMxW9ZVKqmOpYiwlMemhEkDV&R7uyb+m=}TO{8_nP@nr^qsez5BIRuh_P!omCc&EUGdB8hrj4>es4I}BZHl)9XRGG5F4j+_tj?H*@zbEw?Ytr7}rOP*AkA&-JdmIx{|Sqr>Za<*ppFDXrL}W2~&CjZ9q<5>a+g-PwK|7JmLj8+!Me=ph0u}Wdkw28r{JBbIqd4jCDrxCSFhzOGllV!aZ3=9d9OfGazhxNH`DXy(lr0mx75Ble>=7vk93e-^(;rp?f~81~z^0|GQiwx+6e{bh_xnaD7!Jr$1$h6z$lKpw9J^Ylh;MpY9pChWeZ=e<agkLg$)#EnCzh&XDwFQ>w7~odEx#-LkIM|E`Fs{!f!6^l2L}+?*Odw@~@s(PRgTtWdCxr2_aozn4hNR<Ibs5sRa1TT^Dl+M>Pqb3WqyN0$`MyS_}Lp*eL#?_iS28ny5X9T;4nG^UhYR=h9P3Z0KIG3@3Qpjw1aEDtAiuG)X=WYT%;54%sJv?xTb`}pNc6|rrxOjNCEzj}d~v;0>KPC{)DntcevqSeT=aKl?Nc;5un)qxbCc^2y?8Q-^`kXecV>gS>y3V{p!8<A8pMp=@j(0kIQZ|lj-;`r;g`bA0W1zu-#F4_hhwJfyp#C{|3T5nowG_X6s(po}2rE`}vo{n99g#sGhc*Imr)b%{U*3hT0Z|uKIA*%4|PL}|)L<X+j%cv-EIJR)(%|WJ_i}y*K=KT>S=&*}6W#4rg@Hu_QkzTN2z9`Q#`-3|>x@KYoh-kn63%v7{ywTiIrUUQRq;jnA9;uZV@>3h%6Q1R$FDZMGj*TVL`>+9b;+2!{^$6ZiW78OqamGhtpQg%eN*cZMdM#2x*=4W_)8c`HF5<#0JXcMXA^xylAW9%j@vx0qd`LV#bXs7hD>oqFWskxLcl}$z`mOjTB8VOf3=l`#qEyI8UAlv*;7XO*KP^7=b1ub@T3!FWqWi_2t+!53r5v}{x<;AwH4W#*`%&6vHXoXny6zC5t(_Y|hK5oNaZiNxulmGyBAd0=`9{Y3px|T(pw5*OLG0b%MWtLl#k<>TvohSPJw(gev*;1?d0^^X$F5i=B}mv;=wWNzrV`kpPq{2M>0sgA2fj6l#p$62p%{Q~aiz-%y9oBF)t%ZlZ^i2E3IWN%YnZp-Cv5ytqj28<QABnV#)q(cBWOeB*3e?4B-w2t37@L--8BA-<i~iBe<<K`>1_?tO+J)x)Jo*aPYs=@=cwMm<4MN#;UqujW-Hyyyy)!j9u}O>%DXKe*W0R5U82M%nS6=62v-L>Rvpgi4=L#J2FIBCd66S{*`4u{o|+Ka4Ea=hYx`V1zRY~Q2aB|G8h)`;`m(YL%9gbK>4IS~g&dd3ngRG}ylF@M6ouizMniOFw_A+b|Ky?}fo9+q&vLT#F;*c%FCP+^G4?H{D~W+TufXFgVo_IvLG}fvUwmy^R0_Sd%=BQ%A|<S~@oYpI5Zt4AcSqs<K2G*87`zcFZ`pdWGIC6}PTx?jpaO-sXm2$ivJIUajpzGsBuuR=!3t9oi3wzeX>Id;?7@F1SDFAaE#h@wG;KAWrDLE8KI6fjB(31)RI^dZ-moUSq}!pOQ|dv@Hxsr}aeM`KMz&Y?8;)|szVI+HhZ&qk#qaB_m=uJB68bmxfzNzoh8UJ_KOm<eu+Cv3oKoUSO6`1{oKBewN9XQP!p4w*OC#ASRlEN|M>HuuzMhY>py}*`@BzldyD{#XmCZVvrNn;^?)GkEINj11-&^F;j9^&!(a+yLZrK7RzE`r)UsXuJSc~#JA^%w<3ZW~ODoO4-x_DZQoZ4z(O`dIUB|-<*cZIk6@3gZ}%t9$|yMl|im5?R;=D1M8)}+!<IRI>T(uO2P7z4TqFL?eyO}^Yg$yNTcJ&ZI;DO^bunAxQ`ylp{W+kBIz&t<FHKtTceOwx5>7<kZp29>+4=-@ewhB&}o#3rgXgojWv&{yQEcP?@(=G;camD!NfL%X>29uSr$c%sO*OLkh{h|I23k&m24vi4qm{U?Rs$#$`s*9g|vABCfJs{iXV>jFIjSIxyMe?v&KI7{7?@5fjz5=QWLSLm%YQ4o8<cR<_`(e!wfYC*&a5g9Qo*VM9(5svu%0Iai*Zu=zKRb8pcJ@ju7vK&HF+shG<bl?woJrzwbh1@k|qYX(+hq@(=D*vtbMxS8;*g|Xcl+?=!M{^m2gj55b%fTjCvoiRY4>GaIr{M8E-y@l**2Eu@SBo5Oh#1jFTI8n`rujhcERcwjmkg{<s_0qibDo?c=94=~s1Qn=Cl%`lzI`&A^J3yQ4+Yg+RE@Oc&+Uc`@JSf2efVkNE%-^(8;CZPlN3r7@3z^5QllKzmuwKgBqZ`cMN+hMh=eL8IOALPs%jI{Qw{CPY(`B%1ajdVfkL7bO-VOY5yd%-!FI09j&SXpG9!QcLv24XBkVq@LQ7z%mj-^HIyzf=!F%a!)Pr6{&k}W_VrwX7;@V8$S>;99^Zk*6QEwA)9tnm@BMh>s84aE0>;$(+s9g&AZRb76J0gWQ;&N(<w}55aL(5Kids~AzJ8)EM3L9gm#>Y=5Y5PHCA)%0fJ4+i9kr)W-*ZcU6xw#1iUZ^wC8G#`#a}(!W!doM;^1=6D%J%Ab=L`)tVVuLPpR`z_EY3(;d*t#4ZZNK}hve}pYY7MvopifDrvZ=aKw+=YmWy1rxXb<kxQ4bg`CHH;N?41vU~tP-by#Msba5cnpN`u~1PqPtmEe@&{wi(Yui4SSJSLznnu7V1J_l7@G8d&2OUE$H^PBfxAj(?QEE{hh)~A^4_GJ)<n{sm3B`U^Aw(bD_${d%8hw!K@mX}<zL3|=nGF_Ff+y-GJWI*dMi6K6dwUqp|>og%4HXX7%<`YSc*c~5@nz=W@`6UMW?n)=mQ15~Pl*=j%Ar$_?O5-svg{_GOWlDL|Mv~56_F%>y(nmbVc-}bpltX8T?zsmAPk{oADXGb$APR~c4vqKre~0}=yEW=~xH%cpc;P~(Hcs;zdSuzExpqQlBI=gFLg;94o2>&#eQ%-Wm;oxRXCan|uJQM1jJO4zuk>B+Fv8-~Xa%IO+$#J<Y$eN^qARQ*K$Q=(+#NQUNZBd0q=1=CH>R_gwGB^Tzc|WkiN1_Q6Nus&;=eY?C=y$yQ!9>f!(xBPZM$^AqPg&?3nK)QAcT5%usrbt4QoysU3wc=+YUFs=x!3Sgm`sgpdojHkKU6}g&K1@iUstVy{zhU7biWta#H0`D_Wc7PYlixBM6?-(pW6g0cm_8o(t}hhPqVBQqL0+G#)AL(?)Or#bhBic|C%FRiU%B8gP+=#sMG)G);V(Uj_#JS}IoXY6MMtSGFqDO4~_YQu^26W{xF?opE?XfS0krOFz3cq!Q@s<CFS;KqvX7VQPmd{Zb0XdD+ZA2T2)t)h|CHGGLEFJNW>7vFx^ECR)G+!ld+`LylraAc-1FktzT~(fKDEKMXw-JJ@YxMWI~#N_*1hey#*$`!RKXbrW5GyevDbH4Qbcd3ZvzaJ9##Le_AC;1OGyid<<>#Bva0Cxjq&*x5KDx_u7W12Jq#bL`IGm*5)o76hb)jP!iTucuYAWRZFYg2oAqBn;?d9ZTNRmp8e%4WN@g?kKe9Mrx{q<ChMnm8mcJsSYz25WM+^jmBpE_<Oe1pj+j0G?8}Z*L?z2u{Gwo;=1&YcRK&k7_si?E~8(yBUSCl)!9y0MMA;R0(<FZ%V;ZOgE2lN=3{N@^>2s!4yg^B8xzb%oO^>{Su0ISY+n#0x*6lY=uh3nw=y*%CPjH{TTYXQ1sGXbCt4q^Yp1K``G$C%FE-C~A?1dS#AF^}l#%F2_j0;^HZc451CYBb@E}HQ*KYwybbaX#XZ|NAs!h0FK-+^vhSih+r~POb$=Qu9T3H&X%IWnm1ZjMfN3$(~O+MsxFUy7rAYk63?sn7OhP!0f+uZDI!b6&~@G{Zm`ibp-hgh&sL3wn6KHh1L5g6+p9t%yN0SAl}upYip33DFkoUR9$9iHFX`st^0C88ar0xcMq6T9APe5=?LuaV!03pOcx=3<W%NwjT}0gVE?=YaPe13J$Clq*q3nbw{<R_BoXUT@35V!c^fx@`wj0No=6n5U82>UoQxW?k7HeXNj!N~mmIG8Rmg<f3BM{)C`MXe{%<82ae_fV()ksN=8Q+wN=J3O=X#O<suTj{(Yt#8C%{3bc_SJwN*jCR}At@_1U`NW(fyECNY9nyF?AewNH7;WnlnDQ*8QmiLl6>kBf{zUh8lYX#7P{YQ_>woTXu3n3Jc29+8Hf{6qXLLkJ)W>kuE6j7j0zd=0!<>O-~84%{kc`%0?vhFt}{M)Zbox!+`=V#pZ!+AU(ZXs-a$D*CAc!5~HcyEcW1}ry}UL3d<kuxrmM7-DJ2-9O-Q0o@HHi)$r-)i%;fv?PiM~TOIbXXx=Z3fGE)+Mh#H!IbJc8WrqO;()(VEs^X@Ud*i%WV>sf|JA`m||$$@xIx<oVAvaqyl<#FedpfXi!FEmwjbzIlR(5ogsp&jJKw2V_?gJoG;-=7B=BxMnR|z;(G@9cJ2j&>KaBkX4(*&1p?lgkRlo)_3%Z&D=_)7b-s7Es9^IQtLMx)xHyj_b!G=05+n^Gs10><FK8VXr_Z1d@~J$=1)ST!D%4Tb*!aPe3ye)L+6uM<e3}A^?2soqAZ?Wn08j#*3J(n+3=u)bEPmB*jV}K)5_ai1+dp;{pLXoMw{fF;Ws)hSlu|~yBkPMv5MThRE)!=0WCCLXnak}?8JBfe|JgbufN?VD(qHty8h88}0U_O`HpOyf%$jMIi7q|EP9~t+^*_*YK|>|6IrlF4jzt=jeYJ)w`6_1&Gio#Z+gLKn^*<$IMzLIv`GeG#H@!7G-UVh4rDJ|o$+ZSe?aa_uH|wRbc|ALsWF=KVRO4e*W6vMjAG?T^<+QM>O(>M!vyX2b-QMEtsmhdiWXPb}BSV>E>5-8+HK~1SHl`z0ChHK^)O-@Q(>I`^Xb?QWBu5){vZoq^Z*HG)O>g-cQxv#U0O*W%wxeUrZ@R{oz3cUOjoHJ)Gda|?`{IEHaGTkK1~?svldxDJO%t-5yi5W7o1otcPSCqedi8^QtaF*JV(+B-%gQj?)AElyTxSK!MVF*ccQCNBr68?9HgsO#L^X6M3+QpN8gSm`Hm=63llkKH&+Mf;bHfe}wOQ(8%fAd6McC!93oplFLIrZuDk4fN&s23|vI6py!U(yzG#Kh~5wcLjWno;L2re!TMhIeD@B;E|^_P(*ag@GG*+w1RYjpD5+_o(p(0sf^9B3R+jK-}U6~S*#GoM40_e|UPLv9B_gMj%frJH+hc==&7eH|RA{pK8~^(~ibQxS1Q)`L=w(pD7_ZM=ElOR2{UkAWE(t{EBpitaGfw}bIfp?jCH^0JGN=+^M@>f{%B&Fz|~A|%{PmCL!5BjnlMN=<Rkq*@z`gGL2bec%DY4#+YOY)09aEjBxeyK(_1?J{wkbaDeubW|KKZqU~!C$UvXvRPnQusUdHyVb0T{TXs#RVpBVrasnI*GIKMQ1byBo(7TdAR>0F#qHg97|l+ixI~K#)s3oeARHD|9XJ*l)AW>W2b`|=duolQK+0Ha{^U|iwrZ7CE0gqbd0byMTU+EP6wQ>P2fh4eWc7@?3JqejMR=cM+;ST~T>cM_ryq?XewN$3i5@E-NuRoQCS#}>-c`Q(`;cQb;?K2p$Z4wia7Htyrp9w%x#j5H*-QCGA7g&jo1t8O%icC!e$CHH(7BhjxmSIZCDmqq8w^?bnD-+&zCQ2X@n3t*-^!lca$P>p%g{hLK$%Wi*GD02^F{(wS;}7VD{Wgc<JQk+vsrb_ejNrhgg2P?db^vqj9S#NY4_y#m36b7I<^f{C(ec^DlaB$)_`fG<pvrchc{;2rZYhg+HP*=aqA@Cr#%~WEY+d&pIx2OjoC%tnr?S9O2&REAwnb}5kfW7rE5W`5eiE|C6GcNP&g9SIS@>Of&vm5(-QDVP=tFXZK_kceok4+>0P3@^swh9H!1yrBnckvOH#6CrW22(u5P3sLAsCAl@wB5=jSyU;|MqDl_AMR4ss*!J@)1s94DV_E=&_7S)ExrrjRoIcu0wQpj(xnS$g^NIEIVNnsx1w;o`GdlPo<Rb7dSSk`Tc}c*I16a_G9lVVrT;p&F{jkujNcXn4rj;6M%$XTq@n1A^mxKoa%o$uxB!P@i%_<ikpC7>^6&XvpDkM5r_stI{y|(9wu2)m$_*lu`!+93Gw<r;$UkLE=t?5(-vy?lki11<VZ&lSV{9a&ZU-FM|%E1HvTsu2b8)+FW|6&CIPq&)(}dRXPXEjVrD;t~giQxnnDlTB37Gn|tV0o#CSDWACa{)$gk3zsyD-<F3TFvFv8+reC%))1hkpMRooxT9?i1vd2)ddd+OV^Re5+l{gp>n8?Ng(o{QU5+eKBu(IXZ3VLNEA2u5#%D5$-<<%j_%om)o<GT6TpQ&92abfqK0bQ9#P>;%(wJU^CzLYobkwno5+b{*)Wl9^QudZ%YwVh!s@~w{#Hzk=2+cWOdHLHz5bu`llY9w)2UNkSA-Vq@K?Xugz4OUOa%Jf4`kXe=YTjwJLqw)Ngp#Ym)ERv0hQWt&xhe&;Fp9cpsvUXdez|3Zz&1_er$dG8`G=#vmPO2{ZGkf1I9ZS0&an39ZcpQQ}a_y(7b-LHPJFTWRH+Me?F>~^->O-MG4*gEwdL2b4C~E1E+)dM)_LmoOkE?rI%1Yd=`}~8NL;sYAe%)P4t+?-<4G_ga?_+V7VkQ<WSg@cpa6py{rDDQ_iV2NogoMyNRq*?mkgT;DXeuT!STUg^0dxkE0SnYvERM1~Tr6sVIB>9-EEW|W8e1HTnpi4W)CU6wV1OnR&}X|=ciEJE)0vPYBp!>l4;ChgL{h*f=hXao`twxAkFTer;gIT?51;#Lpvm>1ajO9*L^6pa6I!2?o7(8)-P-x<9d1?GZt~;w_t7X<dQAB*d$r0W`msepwN=@wJgZcm<+|EL5N_uXe3zx@(yOLQ6x7U|DNS+qS|yw{1$B%!90?B&$5CdJ+NMi&iQV(r)%RiimMH$XtM2p><P!vaPyA2s(<XJ>I3hhf@&O?q8Zc1805B>Mpa%d7I2|1sSn!!hkinpUHJLb01nNSeg8;1>JRAp=Lj^OaK;lHWSP&dUAgSO23Y-8wI5gCVQ&9>$9vdF2;yB8~VSoq+g1K-!E^uR_Smk5nf~G?NMMMPD+By>jAV7cs784TE0RbpmRDPz1zH|LWl0=F4dC!kF)+SNa`H|c|b#TkDL6|)@W~-{|$<FurYcBcYAa%;ww4Lj3uRBY&53{B-Zqh03y&LJHjx(EKbf&VZMA3aV+RvDorKr7Ta&@XJWY_HEDQa!IopoC_88z+&e{ZT?$i@kq;9-;++2HPFivck>?85>D02IKmsrpPeWmJ}I7}?-da2zO`ce9MUTl04t3-IqmGC_P4<o6zPQckX(?rMwb-IbFqCdp>(4a75N_@4E*uK%XOv&50JhMB@4m!dCjS~Fypi-rpj5mK;>FexCKJ7tnw)GbMm^sKg2Wtibk-Q<!sXyn;%FM0`937Dq8<?PI6*VZj&`VG1M<QgwsR!YjJQ9Zt@tR36b#<hBf2!_*WG*MB@u;oL|;g+N(VfEKXdJ+_E<WsZ^dWw8>(<&NmS^~}L)hd>1(=5$QV6_As7>Uco#N}iKwhGJyoK#ChL^Wl0QYmg1kjS|ah@WVpsW?k*oakxD%I?|Ooq6ly<n(;ps(bhBu3LLHj<ZP-RiSAI2}Ks}h)d36{DI9_mt&DBvMv}FO(Z0GA}CtN-ijJ3u`=hpsXL%*{<G(tYfYE#-cFe|Zk}`Ix(o9A&751Rw<}4fhC24{tl4`kR}+Fp2FH|HsjV?8n+t|M#VOOfY|0s(1FS?=%yh*O^a2x602B}pjl}VQKp+zJq|^8T85_58xYESB5*3H{Pd%Qa!h59m1=#8S-lDGlS`zQ~miG6y&;%y>&O#nrsgLvfPiIfAIA*0s2x#!~S+)TKIW!EluKn>Bi?Y*_Gvd`-Y6j|cD}@H-6l;jbDUTaT5RL(qJ2pY#?WK7(SG0|^CuJn~YbTV+leAEX;DmJ6DX-eTrg&$Y_HPt;((-H2(1>h+RSUIMZs3Ghh5vlugaqWyEjDa5R1W;#){O2f@d7B{FjWHvpFX|A@AFdXAU~#9s%F$tx832>oo19ftV4bu1vGwvTC@ek`iPZ@8o`oIX`hH!ks_frCMev{_$eUZqaY-elSINP##ZUByZS<4&Smvc(dKJeqo1&gq@3}-6o{FIFQWpZ5w--}d#!NJoHC-^ZM(XVdB%PX&Ru+nU64(&V2=jc&41QD4DwG~K}B-kM)3F)ImikuT;G)?vU)Ik4)CdT_j^`@$-N0yQ9XP3;g&53R3DGPX2cSR=KnxO-)w8X^?V9iL4kNKX#+8inATP=Xeq70-jR>Pz=5g4Lq!Cr>>KWne?8UC(wa*YD~xO6?PoY&JoNoZBA9C6pC*Qm3}6h1CEz(UB7%^vL8|iU_VQbiUzzjQJ6&A)78`?|yY6DV4c=FsnZbt4IlE5c+mnQ=bCm)O%zV|_NEO!aM(q&Bb9o&1*oau54LqB8lzXKz!Wusx?OR8Hz}+Enj^dXsNa(MP)@p{ct1fdV3X+`yNEQ1BzXjOqbd+E5eqAoFFo#2H;DateuvHNr-r39`pvN78I{~!A$sZ1E=w0~l1l$RcLpY7uJa+QR!z0-{77b!1SjaJYI*;WuEW}T_<*#gmO(}TVAyEl(TOSPycoUa1i-rjp);e_YfeZ|TSz<U4PG7aukz%%s6}8YX(GJR&hleUAc!@2$;(kN03}KYug(=r09kPf$)@%ej!csEcCPT=g=cOE}$vps+C=++Xjeh<nRK56H*q44}#eJ;pUaD_BoV{D>ROM}|h0wn{LPe_w9@I^$Kk9h|$U%-^l>;MFuB`vQW$?x65=^oP1$ifu6<pQ+YOCkP9dWTk;?||Yk4_s^L=oi4q_4f$@b~}<B@yUh^3XWrL*skW$J@5)h@0HV#FACy%niDLH9wE4CqHNCh!YfdCX8Q!Pwd7b{!eP1YoK9)8hV$q>fL4bzL*XzNu1HTLEVGGoxT0HouDw7fjXBds-!GViU^?N1-6)hf2}0+kDNnN@>F*FwiBIQKNgf%j5OM9UUfy)CK75d-qnFcQw0bf8K6c{7I4jR62V;^aSE3^T!CSvM><_q+{B^_M1RT@d#76?vP|(!TX617u84aX+%|?9z827Ym`BB|uqt)K0|;I)y1V&+e$5U5YX9jQ+(-2Fp6*UrZJ%5cn6M%$H1al*45;WqBUPOyreSu+>O#LJf1#UBC~RjNMX`2KvRW-7lXig80{bl>P%**<^sDZGu%ikX6*fYnoxc5Ef%_TZ5HQRF3elz1wMakgeRv%3nL>|)$ua~ZYDoy{hwr6E*aN%;eMf|ZPx942b0pQqurQG?%bA_GH+pGM)yMN<ZX>}-v1k$ByZ}aJ|2Z!<CHMXPqq|a<F<BnMvsl}4a2&^C2n+ZLR22d;Rts<rOck9+{HHE~R*S`ezKSzA?on(=)wg`fE?zI8zr(D|JeQlg#ix+ZS?=}AOd_PhY-OY;w)w^^#pe*-a-SsJB1J)-z<_rBeA)Oun!@Ceb)~d80pwNAalDK(u?NyA9uw(J%lu7hifT(mt9$wYmkF+N*ynkBlqP~s0A*L;hh|66*h4nHa{$94L?lln`Vc}(ciFr-PSTt=1kVUNgbhk@!!xWsqR#5a5t-+IbBASC{Wyr^)pg4mpz?>qVAJ)TLRqgiSiquDM8qz^k=5nH%%`~M&A1YF9)dX^%#*J}<z>egPE)l#B`z}E`z=lVUD0pi$P*|)mi@i{BuuMmM|tg)X5;We`sg?j1PL8V9!zKT))-|ejgHHM%I~HaI0Ks>lF~EMro;#17eZPmiw3C7cl&)v>Y3Lv<g4`Ub!<ex>Ba2(N;a%FyUw9mcT4dC(@oVn2sAy^;@ZTMY~LzPfExBd)B`yolY0ol>GIus%nr<AXWe@Q0qp^)jPVyHO?|4&q-m4LbY1AP9KlZpjL>Bm!}L6X?=tjaNGt#HB7}bw>f4;ZYCeuYfiQxezIXmJ=dObsGcgWM@Ms)L<0^|cGAT@G_a<j{|DP2P7YpD`ai0!1%Jv>X*O^~B2KPeCzKSBd2b5vx-tfWwRD2b24qSJO%Q?`!>zcy{VZ4^Na0jKxw6ZW)!T=bw8!b~JFj31G2kvvAg;r8Nx+?U~f%9w0XOQ9Dwmt_mvKp9J6b0IR4qTOabhm;IsHP{xkfb^`|LbJ%|7V@7qz?@Zj!o9t^lSB}ElWn<)oxb$%;aJ{kf~fpildZrfwFmkdNwL*c1UQ<bM|bZzjux1NnN8U@s<JEv5*o40uucJCPqof3w(jjt{dzbNi<77qpYb?1WgOa^6m-6L;pGos~>Yf_m@RDFIn>>o0ZAF_!+ymzb=jY{KuY=sE|*)JT|mAFw68LxC0h*Vv`kC$#{?Tw1VMQ2R=&Rp&+4Fk7bbHaOLgqBIo1p^wJ>M`mO#1#+Tu0L<B}c)QVJ%o)z}eOqwR}AQ<3=zU3q~*VFP8e;xasg2Xlv*6zi7K@2GqyXvd0t#yk}8COQI9j?D0M%+GIBj5<ad$Wg76FAX@O%?PiPKZze^h=N;IE$BRtCjMqL77-b_Ju~4x}2jkY1$@@Uq22rGl=8_(?igF#FZHy=H5;0WYc?^21^4EQs}TiGT?$H6iRA5lm-{Lc)s=&Q2D(z^yTmsSzk0r^`H_789Q?~$lItyK~3P)8uLz2S5~JmTFPnOJVH?gu0ZT(=!NUML3rh0U@%isGMMm}cB}=>T2ha<xnA;rMe&$r_?y&gL6h?F9i+C&%aE2#NydPY2SW<Jn2JD6{c^5I;M5j;0ssAEBrHTX&*PvB4#E%_n09vXcbROGKDI;ziH4>)K$QQhq}nj7K5G3tsSmZf2fcvBd4FgxwlZX>bsw@85M7dYeaHVnSA5b!w=g<(P-`60mJRr(UY3cW2XW!ij)WzMe8D6U)Q%*r$j5+dAMs;A*YzVJ%(P!qR&!K5ArNRVjY$0~7OFw9{4}A__TEru2$iSGj)xQ1{}?YHhS4T`<Z`V8>z4VOTXFtlDuC0N^+l0Fmw^}to?7?~0oZ$5=VG!4P(X>v6CCuMV0+vd6R$JAC;TpUC{v}(#;#QX6asidrKbXpfjq2)H|MK6rR{b}S<TmkX2vfMk2@EBcR-bhK&V^woBUN{sFKy}o^_dXRcZOdBzUlHu$?lg*oYWZ{*(IpVYS8z9j6_rm|_llY+o<n)>I4uE8OG=mY&@VxFEWg`tdT22kI5Fj3LnMy3m6i_0hNvwa{Y*uO0@&co*f9-9~eM?hQg^07UzL1UON9;eqoG(IEsQSO7k3wt9kwqPc$0Iek+`pc`k<zhA9ZP7Ln1W6X;#(<j%zdk=t~8Y|#%oURS;&L!;!P=z_TP6p9HzaC<>{Nn1?{z7A|DR_k+XGD?skBnHYk{W6!JNKIZHAM*#rl*(I9z*jK*LDN|#1HGk0~Yrkp$|8S50KKJ5if~7fJx!$0br&RD~W@H{eVDBSJWyFiSHls67K~O>vH(Y>ZebI`>2wL1q8T=`m=OJE~)?rd9g1OjE~Tcv-?b`%ud2-3$(~y9Kbf!8J!@9Xk`jqD>Td)8$a~hW633q{76iz9hyN_9KZ$7U@g7X)}zU=Z(>v&aHZ`CM4@dguRyKnoHX}8iVXIyi$-0t+{3H_7P`l(OTg=m!fe0tO=N%vm%%pOk+UnwnhN}oT~2iBenlg}SevjY$}#q~#tOJhs|*Huq@+jA<8VptL8Bx2ZQjgufH1}7Z)ca?w;}Eb^LA-!@%2c%8*40*iR@eZxWZZlcGxRc{goDCTTJ#PA7KGeQS%xcaq_`#x;z%Qaqle1ZlBChn;OawqfiZi%7`%s^u+x)bEF61o&&*G6${I3hFr!V6vvgE2)HB}KOeSbVmAKNITt?kJ6aa#QtNM1G3>t}T+;w0@+khnf&^arr6uC1gGx^U(<=X`a=>kf30AuEmmgZ)c#V4pqu?T8q_9Bij<dy;x~^ac^>4xJ{=to0!U88M4u+pY4ApM^V`m%_L0I78Fga=qgUBJ{>y^H2u;wSxlE#1y0Fd$<!@_yXYX*PT%osKW?5fh_G6L8>8G}W^QAih_lW5`KT8poP4I%Y-1{k1zdxKzwVT__%68)KSWZpV1?^(`3>9Pi%upTHT=xvL}tg*X=HfTlK42Mqx85x^j@=KtCL7luT(AEg<>BX1WLoRmx(AyH5N7>sWWqmDTlQ`xP{5Ij77sD>vdy*jcX-T^YVp$3#$bDKC9zT=(>5}|3Oh!)%EaGX~3mn$&hKka)7hEUBK7GcpPs)S(L2r*Sn5zs!m7H8?95WMs&r^h?lef$gAh<K|!KwaA#*XQ8m&td|Vnr&(E%t5ya5NrPuBw}*F&)q9HWdWr0_{%1x;RUDml@(0M5WvZd{TZtJ<}Y}g){AZcozl0^x<g{C2z2f(C2#up&1ENTEffve6fR{e*ik7QYFWope}!@gu#ytYqT{V!;Kj6g_6IvhD=C^xSrQdTq44sn}r1*o;4jzVjj441kedJ-fqocNy>kQ`-s|p$ZvQ>y;xpo9_6$=JmKz>ekcD=_J>QaL5(u$@)r#7NW&WT3&c;Aox}u^0s?UrJ_mdq$bsS7YkYoXyzw3q)_KlMl*56M+kAauC9+Q|@E9(49pqG?&W@btzNMWzhM;mv%ush-WrSD>;VD6sUB6=BH*8DXC`&N`*vIU9S+eV}a#)_hH%uEdfc!elglwU^4U(m%+p1u3SQA0TT+;{bMP@`!XF%lUos3QPyZz}5L}}y|i~Gu4kF-xwl>)CC_`f4?A#VA~IXL%<n{AJ7pnPb=2XpP81)8=KRxA}glmR-cr6uJ7@DDhfhRz#}1*WJoTlMe=+)*R)uvozdHoUIiV2#H4|MI`qd%5SR>D{V1`}i?GnCY$;Ps<8b$*{Is@9L24k<3)_SFFz~%?lKUssdTlt~=c|o5?LRSRr7J=MP1uZb=I4z#3y(&SKOo7XuNjK#DQ5{!!B}7u1we8N~4IwcfonJ_YOoaqRAI4X=HAQ<W)-Y(bZYAQ(?QKgl<R2+Mwi5(|pl#@>kuh^&8m-t>^krkT<jz+Y3LFk?p-0dGF9$c+W%VqF{zoM_fr4(ya@NIep3=+#M|DXuz>(nz4wuzyYNn{mQ>G(%VMs=Tim6u$$Zb_4tKSI#thhwzVDv0s>!^HPbE?YJ#Obmvw*gK7~&?~>>HWa9g01b<_+NeS*-5ZB+B>h3IFeO}_G_#u;Hh#v|%;@P~^a8LZUy5FA9fo-$Ol(#qYlCbzTC#Afw<Ejsj+<|e7k!s5-U<eGF@q)_O5brIcau?`lIz|d)*pBxcTf0YDh`w(s49m3t8<Xa9%0pkRmp4nB6cIvw6g`8A^(^q=Y!f9G=Da|(#3gXd`FxXx8}_Xu;5l`FL<gLDn0oNL(iL}a)NIUdu->Ha<<d+?o01(3Z)}+BKqu2+583>Lolyob8J&{)BS|yI?*X?eL)D+PG|i~eV2<s3nkRLtA3CN<k>Yyd-0FVAWL{A|NW)zMqZitAr@jq~;Q_RBpn|t_XMsEqWbA4auULuAVr>54O&_SAeeGXjj0ryM<A5tqh1V?G*+H-2pF*n|ZrIY)vOvT0dWQS(`?}Yr8I~+5j0P1FiVOI%QhD{SD%%of6BTp24lk^UVs6BZMn!p6e`APnE59eRQOENIM!~rKS&og*qhjyKXT<$2?3qZ31(A~U^uOi#jJpAXV2~^SxJJY$vQ=cH^gZcuh8iw*hohK0V8Q8f`-!u%Vgt+C6db12Mpv!5a@5+0zmU<y-@C+)#OHxDh2wtm=dYzerhDwOY!qm;w=LlMozozG3k2hKMaxcx+gw5vtYyQ4{XteWwP4=T^Dz59Kp?A_c@<(?0;<!F?|Z()?HPeR(D;==J}5n0>GE-&wf2e~Kmm>Q!|G5^?+|STvQV{B?oFQcUeSDrU*^89f0XT=Ozt5<<7#(Pn?|XNf6v1%Np+0vVk9mgIKH`+?#%iEc!euGAX%@(*Dnt#Y)V88IM~kLyn^niLWa|lmaK_>VZ{^#oC8&Fm&7$*N<ETaVuh9=n2SI5UtHJZXO+f#_PR_zsFCrqQk0<W=LAM%i~};js2j8^#&2bu=@xzOxgxV<#899~nZgd+L&VNH%V?|i6j)e?8g>gG+uaysu@KP<QCvw)n{#|CaJtfZTn%U8Veb~%OyKla{*A=M={2NY_-rzSX>f){NFFdCfY_J=r-T>Ni~1@olTL)_bO}<WoP(F1NPo<{VZdMx(vagtyptZj$|Y@5+5xF&0Dflzi5cWeSwiv)i1=XA{LfC6HgOrp(Q6+k&&c6RV+5Q#g9y#wn-8j*B-C&i(oUsFwVvuHck5t_xYyDW$Z;KsK5S>iOoYP(rKkuw^X_j$EHAzqlM?YJbsrs5JKM8A&%*ETW2Q9)J!eWANk~aD75H7$qGEFn4pmZ-(z13^HuyBE+2q!9IwnL*XelbL%Pp^!EZ-*6C7Dz<f1WTg#$h3!)KHoPKm-iyYC*i{#1{$8qjwgRfB7@M`Uxy7uU@>2JA?eE!}^&bF%l$P3EhOcULzuwP-lW)$UNz_3MA_wuR3+}vT1g=cFSwE1GC@l=u74=6smBV8*bs)U})6;rCu!Vd)krI(@V2kdSN@g-kj5WdgXvnj=xuZoo%N_)&qOr!Vz}{{W>>=8y8((UcJRT=8EE$+7f|b_}NOla3*<GJ?4-_AO}KLC0K#UuiPX5)N0yUP=|mZ@A2X=dyD+MX~ASI^$4>tXuV!OE&zpFP{lFoaSJ8;_eM8XyXZn9b<1KH??`AI;-N_cYl_7%V@uE@#!kOF7sW_;;0wt)0!q6a3z<nhv0V)Bu9uGd+5$d(lKCNcI!zR9pT!+^S+gb`YJPYP+0`%5-?`bJCwW#cP|uESUPwLV0gj3MF>8+*QNeVA0z;k6w8kulE0DX@lsf2bX!-t6ZL90-XH6EL9`vGDz<yE6^50}dqwhVy6H5pX^*$jcS`a{5Je0^Xij(^TnGSaaLyap##!u-amV21JndDk@ivAo60h2V#>1Ef$j(QSFMWhrmf{8`C$6t$mrQ}!2dCfO<U~r>ta2Eq$cawSth;bFyWbz%q#$0GKd`bHg{X~*HLgpfFv%IX5XnxOWmoco%#Z))ra3~noSh|AJlI$od;8q(yr(PxV?6BaKYv}ToNQ&Em5xv~Ec}R$VG-L^FTBxhk%fAz2jwg?!G#1x9P~xJ#t%(C!x{B|7YP$%|D5?6ZJ=aFUYj6jJA7%lnN4exRXHH;Z4*r5W(@F$XH9PhBP^x(7v=Vw*3BxSfF-bf0R~>D`;fH^zTRcs_j+4$t;eA|e+f8df&)hKbi#k<nqa~;YzZ1#82R8l`A4}(TK#E?Lj?dzU>9+KpE{UC_Nu~OI8YX`?TS9RtA26h|F$>E_#+}kpO{JE1SE8)1@;_pDNDM=PP#c0^F{FXB0I3Y)`a`XvBL^@-+IdDdsR=yds4Fv)4y6q`LzybeBvF!6AB*SW;7SQQCAcGo5eOP!6#vi#I;}vRnGq%8CE`^FfRsiNa`eR{P=$W#W1rYx-u)*+Ov``kA_0`u7EPe8`p?R~0IoP!uLx3wzVg>C#@Z(7t|1f+Bn;(zOXuYUPBxm)TKx3<#bDkEQME0gg3!_Y>5<~3dA9G2Z7kp9`s7N7WFIV2;OsI8+E;`<>7mCnTN<_x8o5`UOPl}94%S}^um#kh@v$CF%j=HBWPnUxioYyNk+^Wb)+zbBN~P`vR%xI2P+H)YK8v`%6H2L#T$d0OVBVASXVHrR364uh^pVF!Q!xfJ$6TB(K8V9U^k?{?Oyc(c=1ZlgrgjG%(wqsPkc?(P`6f+IG+{4^aGV2Z$w`ik6K|1(5e3!cYbPogIHl~|4_6gbl<1kD08&B0&&`dEmMDykM6}8wTxJ9Rf&OCSff3-*Z2hMLhcmYOa3lw}T7Cbq#m+pxFc5zWuVb~|Ua(T*Ht)&&r`OkFw1tc4i$0tXC{4jYw^zCjC+&Cdg~!AhrZfnl>EON>;thf`@nWaKqUkON0(nV|zrju5<R2k*Xd3LzD}oqC>152-WV2%uVIl*(z*cBrC^U*qhy}Fw%?v%16s)koY$>9xHaxkwA1=NRF*$9M+iM`L>s8Tz{$j_!@7tQrU7H3w*dsi~w=OR5l#vE~kRnuZ*g96h+XEaM)r9T|+HVurQFPO$NaThzUJ_lnW%fuh7bJ?=d7i8ja^?Gpe?<R*{>y02*-Sdc-RU8qk#OUUqBWqSvg7mv1phldg=<vGYEkeup*dV@&oeOEw1`|a#?EsHG6?(D@t?j^m&1j@3)5LxM#+j(lKQqaw|}l0m5y}8N*C`8%k3Eb$@9#U0~IEcX5xs0B_WO{5*fmJkGxo)K-FBIP;)UK9oB+OCsora;2HMZbLVndee6+t>TZ5OuV+FSqqTA?*g}@1r4kbuLNw|LYTkX|?%?sxb1M7rtkb#Fb|P-H_2z2L=GEZ#&|hO6GqbsdiqgxzVH;l&OE)&gLW$jpQ^Zc%YU)3GJm_URV`4B7fWW>es~!T8#JRytF`e=^YFEJc!W)$&$&#8lX~V!?UYN_c3-pm^gj=9-xgyb$v5U=6q?~{Y+Bq!l_0T$+EEcYS|JTirE7=q+G$l@~_#B|?%~Yw*R8j4z%?ZN5f*^1+f69G*-uqBdpTFpDeE|`w4h};@2WaHi@%*LL&HDA-4-dTGMYx`OfnThAZIZ>(5}43YrS$yBrub5KsL;3L&nnaRev4#4_*66Vy;*??Q&dc+3doPf2`sUmkXm|JLJOSL*UYmZ+cMiQo(Y6EkHNm?jf~WX@8H4jew7MWQ(K*%UP}it(sberqjs}!?Xo^Xn$12erVJttXot%3HFiNk&92yB(~UD<b0T$v*vp#VP>|ymYCggp78|Efz+shpnFj&$=W<umm#ZaVq~7NzTww-61(}C~f%ws=)9LR;(xZ_eS^CjOjf6z)84hNP5wH>S3n1`@x*C-vNDrqRylY>rEci}h<YKKH8ZeS4TBTGxie#}y!dR`iTk86P9R`>Y_AU944m2RK-7$G=vH#9e2-4>Io9JjeRQ3<JK<?y<Nu$H1BG0LUqmL9_rVkEQ429VS1~UNE6N4*q<9uJJJ91KirOVk@^;F_nBZ^uY`U@@K@`Iw(>=vQxwI1q!xo%NB<s8W);!Qym$_zO<S_!Mo<HJe{p)mIdBrrvvyi-09j2E9HfB^W4bJ{@n8M>Q}kXo0?obSrF1`Y@KEE4X?5pcM#YA-D#y8V5Wu>oE099F?-dWf%hgk^!|yQTtz@^wOzLL$(e5s1v$dBHqnhLk)$WX|!2FJq0Bm~`$j9LIki6m{>fx8d^n3K(?FXFM;4oGCo9tdRGtDka63qt#eUQqI8x!V*Z(`O6RlsNxW~N~sp$bxWPExy>T%9+au^0#<|EFc=5r2i(v}Cd4r`UC%I_it8bTYJ=B;<Qs9-@S!S&<Rf+&s(hJS*e=^bd2rGXJ+=i!#7U64$6Xc3^*krRFaHIoB0$vhf_2#Z!5eKKlAS|d2$-38v}Ir93bb<taaKjqj`gaVpz%tns*!BUzx`ZBcL<q+1SB<6sV8H9c6Sljz>$}-4^CxN94J4iQPV87d!W`q0#wKu_c2|sKm;pGHzy3x@y$2mUO7dUb}r@2khV!iirQC>0J<oKRiy0D`5-5|y@{#LW^aw`ar<!(8I-Ee*aCtr`(FE(T1IA_Nrr}>3{ryj{A^r9<FxuZYsz4B-cHOZ&cCBulq$cGVIpfaJqYUOpVWxAw+neU<KY8QjIBvZf@#$%qii&iGUVreLB6gC8cUtZGiC2WIG6$fs`U=z?DUPTH*$&~+Tm6?$~GM6k1dYny0oG8mXn=O8*u8=TmU|mouAG@HAp9LUPrB(jSY1&-h3@?sdo83<Yx9(eNiq|=96Ou@rxI5sVrSyw<{TXgKu}BrPgjvvtk}j0lSLT$89xBU}gk7NKTN7dzG5woVO<WaummQ^Z`N-+FJxTArjs}*GsWFgCH^NH@tqtn1i^+QL|GSz`>-Y^y}!zUL0)b3aVbqe8*=<{_`12maKp(=r73`IqO1JYy^Ip^<U_XHc_DlijZk|2yTQLr&Dx=?eQ^U%27u|4vnt`2RI0bJ0sOoMkb4M$pv2^E@dk{sZ|s4-|$P?O<0k5>N^c)s@bO*pWgde(EB>k8OTr_Y636DmRN$i!hp=S6<aDueHvO4))2>7iCUu;5Z3=lCP(ptTmDH#^y)pG%7&DgKR>v*TPb&$(|X5AH?q6gq=sENwe3CIIF#gww1tL~Rm3Z&iOHijRK^}ZB$KwG@(&+3KeEy($L$-`#OB4FW2fy-mEeY7!v78UL}LGjITHc9eqH&7#5Dy~kA{0~qI^m5-EJ6A7<m>{k={Z;2d)zX>*j{Q=YWTWBeXJ!gd-?ZC!K>M$Wd^_tbVhZs6V7`DOIutlB)y}AbAZQdnE*&?v*$X@#nWUayn4KXL8_UEfgar2e7~s7K~Ik2Yww?VTSNP6d2!*dy_DfeF>afEKdEq)VzJ<fjE^I!OJVAO)t)7Q#fOEKQH`V#T4b1c38bU$p_da?jcgQp`aP3fm&bU&Ar9^p_syN1VQ}9iW1SbmkOtleyIouEQ>XK$37%YSP3WGfezSaYH9{5(*C^N{wE-tA|ha?poXW5dYaXH;5DSGGewMSdGs3H6o)1E^=`zpp)aT$ivigaZArbBZ1~a#Sc~7d%1y!ME{m{M{#<Cshci<hGve1G5^*D+Uf~<UKwnUkoD%}9y3-}g*(tU`GY#)1CJo|b;|6p=t-2E3%6D|G5$%W`5`1$P{lHA<SN5|u>YYBlqe7%yLPf{JBb~!ynB;IN<LyDK>U&i)i)ew%W8D?3jhH3QG>m@GEF4C<IqvP}&p%+gYxJ}5SSW3&)iel@Dp{<y2BUW}6$^u_G5007qRFVrT6MP37P!bJN-~h|tfAaaysc%eq^UjN4i(_uGHR^l%Af5%95>>{AS<&i4Meur4EB!ZTX?eT1lFH~KJSVS#0Yqyb^EG{-tI)&EgQ6yett2uGU&?o2<9@l_c#wG^JqPJ^jK#KW~i|2BoeACsk6im0_s>c^+N?z?ohiiP70N)SP)f2xyqpzchu$>d%mK<cT0*?C9`+nA;_fAT}QM!oLksip3%>vj__$&UOyOa5Z1H`?|YJ-0n9U7zxA<nKDW02yP;PZ4wp?!=T1}vEk^*?Q!zR7jpQq^mMbo;{Pt>$wA!s1Ake(7Cb?Bpu2xMX&$bJ)7Y}Az-A+u7)pnH|h%s0#y{G1A&n0J{F|JbfZnXf+Za!OhO+^(oXgavDF8|`~6J*lWy7U?H+>1@|#bPDaNgZbmepiJD8U<{pGs@zmRKBz_Dly$GM1oetyBkT(ip3vE7t?0cMWsM0)7rM!8QlOsjOM^L9P!yqti{vjS+60K9_$2X?gX>cCEMq_!2nJ3^QKJ_&;$dI<S15}y88GPs)P=dE_h}$T?7jIw7^g+wBndGbW@wz2XNuT9Fc2YR)q{n@xDfc72m~}=u1-nBR)d4k7uMw*z8c(R!=$?MT55vt^*`im5>dXV?47gnR;8c!%ioy%fok3MVoj&!Apds7pSyCH&g!p+>s@yKdF7jOd9(p8quOt-g@u5jw)V~{}NM<96T~hV4Q1D?-~f$e<@*>sfn<MYG>*f3Z@3<b4L1L${>5PeKqY9McaT}Jl)=1Z9D1kN@<~?Y0bD;iO3KRkC1p?Upw?`5E&qW@qiw-o08Gh+DA!HYF45HXzX}*12v2}cv<Qlj^?mE!+F%N0B60nt*OS|UOtIKOm!2Hw01_%G#bV3&(KYDenpL1``#q@omnb|aw?BVn^Oat=NQM-TgYXyWPGmXqlI4CWi+%awiN1oMTXG$L|-BX`<o-^eu_~tbI%m&!5Um|iI7DBitH2G(xJ|#c3$RdJi0K$5WlI#6aT;vEV0*jI>#x%n2pQtwDVe!ptxLH{m4?#JDESEfVt1p`3BgIBw9y(n&s6Qg4pN8WD_5cgKJgg(qQhr^EDnt(weqD2t&J6_L?O(MD{tlBwIa660?|PO0Ih+e#r3Pc?r`a2K$w{Euw8qKl^gTKOj@TP019TZgjQ8dKmt+nZqDVcweeyo2RPnPfLp7uyIA)_}>&$qci1fuJql(`;UDSzBGeSB<IAMyjCGw*{XHMBpq$gRc!pWH114GoiDUjSq8GBiQmjmdpkO|&68J#aW%i_=36E-`;J}D{MIuC3ZAP@{qFnD(&g&;9n&-?s@LiTswa1OE0$-CmzVJNYbu+YGoGGRc(X1KfI_JTzHYLRZqsfEUS(Q-><qDDdDV*GIQBA|vdehkpoL!}#UnG5y44NP#QEJCDDQwwOODudbqF&mlEt{=WK~0hC~xHHd-u0ROu$(3Oa~Y8B4L@)tkJg(t)YHhY7B_Me2h;*-q~Ho0KmxMO`v5$n{1<aufw2E(n9x+r>7DwU0L7S>br<V9Q~?iBdT~U6odMpP@em7IpQJCmWHyeGk#Tx_yZt}ewFAIf0e~5>A|k&eZ!}zuYiP6>>J6dN?+sEeXD_U74hVtq~IQezwKd(j&8hBH!BDDCKOM3&;(q+<(gPmlXmyEKU*WC$YIJK`wU{(Kp=1&E2`dLyBb{6;yh{RAKI;Y%H%dnwUzfpV?a-6?)nskFpF$sCk)uQ{HD&G&D+l*i~L=YNQIOYx6Hi(hfC%nD{5j<K-8IwRl4M6eevC(bY@?Gujw2XclUvHAIa-r5avhUEvR6Yt{52n5-J-PN<>E~Je>tK_X8`PJ4D@tMzWpyw61T?r0xng`zhO`BCFFVc1taaK~<Vd0!EDR?6~LZ_U+^O%3WnP4_~D=SHyk7#XWj0n(M5VorMFdmQ#Ew7Za!uHCdJUaN78}De!<>ox`y8c^2t~c&`<qA?*V{8@EP{s2^+yIP>5%Kt{$Sg!U?Fa#vbns6Zl}g@n6CaTs^5gLIGy(jf^KO(mJ_=t!5^N4Rq+a2TM(W%`M*_bzv*Q~lWdw7x|HeNI?LpxdN@<S;?JATOd(4+vbxKpd5^m?mh7DigUTV_O?Ob0Txh$VUMi?)rV_&4FiGA{XBqbWq~9m=s7kLIQD*v!c5UME}$Xu|8YYd3h)y3Yg3*z+EQSm@9SqHy&3Iprts1H)vn<d;M#<Z=%9;Fg8FS`z-M$s?mrG<i5%#v}X$Se!(c>!<9aLZl(wdI-uyJIWCf2Bql`zF5yC@!bQ}k)c!!$IP_4F#E{T27%78qGTsIvE8`G2V9AYf=r6Yj=|#yTPxz}Z+<sUsSqs3PXi`=7#Y#0`>eQ2>+AEz2MK<bU4IwZl)e0OQ^OZ1HXlT4>o+^ZGW+6ar1<lZw4-z@9K_{^($@sc^9%MRik=0}kNp}u#sm2EQx<MVu!?+}zC`P}8EMCu6MtHg}20b^c7Cq;I7=XQ>_C_>7(}?t}aJ+3l341tv$XXCoF3$M3`MTK~h}kdhIn%~BZutv8dp&}Z>I0#j`8p}#XogR(-p*Y%nh?XryKzwZgglYCV=WDAGk@5S)1+DuH{i7%HMC+2ibIN`p)e$pPq_OA@pT{Zi<IM<xr(aA@k3tUIb3k)`e!AD4D^97@G_a_hc3hBQ5WcQ1_i=YY}q5upM2N`>Y0G?y9mIISHxR8UnY=%Lqc?15Xq>r@rTW7cpcYU;JGM9)3c=Ew(NnfKf9wUu(z$7roY_M&qF(kmzIq7EGTl}2{0C%J#t$~fWz&=hb;bD>j?7lV)%CQau!?KvvH*J7L&p4np2s}F~j;8_91O^7xxR%-8H2sb=p=X{fNAku4YQx&tTn$a`>~CsA4d{V0_v0cRb~4;{p$#^U{5Y>?_`NzC#)1Nv0|N$fD5_yEKZXpP{5iQiCw>>N;`$lIE41cv|mE-9205s?43ybXp3>=p6iH|2GB@BXr3a_F=FZ)#=SDj$sPf);umyi32@<OVAOPe<hM;V~8KjmOs{GnRsDyVu<da>#u7&e%_a`LBORlZ3eflrKPv2f)A8bn*(p1VnDG{29S>bvy~$+uhLCzVSUC7o5avk(ZHF*g#zXVh#m<h4ht3Na0HXQ)dUFlO-*q^9&xx6&*1oI#cv#jZaF2|!7}z3*ttpWREYa=YCUArhybI^cX;3<OiyjXiN1$!cnAiRvnWat1Sdc3AgGg)xCpIp$*7zzB61|Nsd!+53OK(tfHaX(rg$qnob@;aovqpfmWm!VqW8;_WVAx?&~hprj(^jbNI<yg-8(?6yNvEfqm&P?BJrjGpeEWZDlx$M2%fikG<J+4Lu3DBy-BcU?Nlg6Z@CCJNiRUpYmdG>pD$qox9SEJ*S$6$^Fz1y>(S?bmRLZ1aed0xan(V(vm07<(0;t#bF-wbCW5j++%344q2Pulpsw5bz$@znLXVI=V4tNuk<-^h4DO#mTHl3u3ph0A!)<PmyPWPsk<_Pcby}k~#3Pi|MotyeSVvZ7SWw?`c>oqg%NwK`2iLoS0)L8n{V+YYN-uBevXxk4&=aZCI~ZBAQ9ard)CXUJXaR_Uj#nWR6T;J?RQmQ=P*7_$h*jLmf*uX|h#U4bnTyPI-5xSPJg~ThjDQ6}Jao}H+Ua=FB)at0^+Jn#gv}R7uSK*1nMVL{2|=#>T!A(IfCorYpXjPmdvQ^xR&XvPlE<>lUZ`Gsd)OShUH2xm3aKSYAxOGHE&4$l?z?E%-J_i&gzuz(&|PyqX{R1;IwKnP<ggUdfv}(al_C)xqX`><9@7>v1Wtgdy7fg;l>$>aS>s3wvlp6GBrp-mNM&s3orn*3E=^whxsk)yE30e^Uz;A1#E%d_Kk{!iK-2<}Ey~8r6$mMMbY?AU(#{U=fCfd5bTUJ%Z`N`N+}<Z78l?teC#V?-5WrH>mNQ{%S207Ul$DnGC#QS4m~2&J%)($B<iUd7B%M648lG681ou@pk`q*}w@vIvY{uQ&{0q-;t!IiK5s=xe$Kimo)}77!prs(atKltKfZmxe<piUqgmL&ye~X}fyO!>4|KSs#1+Bh|z(cT<tc2m+yr-1SH>erwibfy0?BpElFE*)ThvNJ$d-Tx+cEEr`)Co_G(|I~5_vC<wsviq@JboYr_K+_0p_X!k0<9)>5-ql~QSp0Db_x|1Fcf&u?iM<KJaf_Xv>SfH%dR{6xliCVafh(_|KJfu5<DBz@=y~RgTwTrO;QCc!8kVIYtoGuGPMB&_;5lWr?Iy4CHQ;qUr=&&yPp}@;tEHre#_tXFsk4G-v2wqj1sFZFj2#3R(~pbT?t+;uY?53KjI~Ut7kb1;sOXgbE#69%l4L2-4UCMi2m`@yj(b6?gxn$ZGhbh?q$3w1f4S<+fiA^{nVhn%nE>Z(1u~q(p55S!w}w>M6g@Zad*+&1_aL^5GP7uYa3B7HD?l<1ue^h>I^_=Rb5}++cbBvsrVN~H|L<x<GAq)PJ^zM&Xh?SqEQ&OV0S!n`3u2}a4Qsy1N5}+dV#52IlAWaY$lU2$B=<3xE>cOL4(^=b9GiOiO<#iUsp+JuQo}}>0|49Sz$~Ir);e&wpwbSyPmSbeR+$nnplnE`<$z`QKpz63U{_FDt9+YheTwuLt=|^6ziWbSngeUV13kuG1mr_a!{(bwc*s-I9XYL6kB5*I>tkh%wwG;A6Cz_StCVLHVCiNx#D_Zoy%p%vr1RL52t*U@hnr*l?Ig+*~w=h0lkh3ff$|jmSwEC?ptBx7u>EW#ZGFX3fPcg^tJAg(xPPo3S*fljup^f9=-TU0Wt$z!^%`pCAE~{U!?~VjS-kag~iRwh&!yLF0_neK{vMEH95-Ga2^87QXM)XQau<Scio6r2brJ&$RjMWAEYzsA_EQ?T1h?Qx=4LIo~(Ra#zw=3&IO`I!O(1wmq_|=g-Cw@KjTxjQSjmi>wx17wp)D-Kmvnk(a_UyQvuu-iGB!=)=f~kii$3~Af>U?u#e`#D(Q3FzdMpUfBaIJ5pcyrolH%A;8wrxJ1+V3O(^aM)v=?n1xoG8j%cKyeHvdvgn&Pvf`bVTZAh}L6iYLa9M;mtrzDT+pEhoX3Ls=>1pDhMQ=eyu&RFk(QA}6hu`>|(+dnlLJrf~?W0Wi$?NwFs%oeSfg8bLRO#=!9WT0#;Tn^axn;Q4SC)cAr4=%Ojl~;X#0w7LSfFkKWa0~utanwcV6@|(=G^;*0TS>mH$GGf?M+|Ep9@(u^YXV>*-~+eaaci>(paDO+)$Gv^U?LzyRzoN%(JuuI#NK`|wBdU#AMyAiC%NtvX$9?#Wo7m&RytWvg<8ffp*}0S!OcqTmt46yDyCR6v^Q;7`Dn#R0LOtInYTM>Zr7zw4^shf5lFXWv#gZj9wd0FPj4)8>`eM+VyZy<k1G<|AE97kBurm52vgfq6Cf#<lnT%=_sGNJBT6skyEGd3Q@|uI<PaBBA}mUwjDrHO6d78C&0}LW!Sb_#JVtqz{*uawk@sV~SwTu7K!M5&-ce`E+fpYuX?rHWx=DpPtW5BsLg6N<83h3#k(PgCCCM8%J#Ox-!(qhMXc_JghrK-o1C%0gKD-idQpZ!K-<G_f3<eBj5Q!r-#d8by(lDi7!O#qUSRh@MLm)<u?Yoy<D3vqulRM>b(`l6~vI@fwd04^+zyBD0F(WA$*R<9)8S#0)WR*jDtBBA{qkn;}Zs-kJQ)L+$${i=3cKTlw%u0`ZmrA}##OO^~oI>TZ%ymUrd8d`#7??5aF`A@Y@2B{;jk1eI;+VFRn2f<@gi7tVU=(mgx8&ovdOS<H73WA46#Oi~+v|A{GA(HF-Q&R!#Si(ck7S&vUpzo(n<Te6SpR{~{g5l-sTGl@4pGu0{yW^)GG}!;FdlZ$D0iojv)-)VOKZbHDweJ8{fK6!dXV%TThO+Y>j`I2aqq+ec?)&>9<9yv+gj5ZuAR00dfns=uE`XEuMuhtwEMhq+|f&LqS#^CJrUSGU&sE}<q=PCQbtMkOF1T1%LnQ<0$vD!l&a^x-!dcB?{n!biU*W9GneJj*%_SiNAqgMP0c@30foJjfMMD+N~x~{+K!=1x+ij-=92z-ft>!Y8ogl&`)RTNGmO~$#D|jq0iUH46;K4e29_%$jm-dz$T`8%gAzva;vuFOV--~VjGQvHh~GE+*#RP-&sto-H`cD<byh2Detmg00PtlW@uglHHC<pbafhW39H=-rZ5l1rej)tzl9Zf>K!s)~zg>rVRamvi8+X{EnCf{|zOJGOm@A3%;To5~BaO+~QtJV`fn6(69uOqE&&Y{uih{IJJQ-MDb@vKKF?kSMLNtGGNX;9!Ho6yJS&LGJxppONA$Kh@2etN0$=*XlbQL^ujdu`V$Cz`gS=^~<+gP4w@jBQ4R~c2*&Jzs>6H^ne^X<1#jiPK(P|(aZ6y)L%TN7FnedD7G)Q}3F#%yPzoCVN@)ff;yZaVa&u4C_q!pNfGhIF6op*upOGRw2kQSIgg(3hciaXoQh{3%nPrBFoEl{Gou&ym`AZB{B<9+nTqO;}bC-c&!BBS_z_^Z>x>T-Q-ywpg7~z(wnbrmp9aQ=6AVk2n8=+S>OaYGxHIsY59n!n}OR-<KF;Zd56-yGF>8v}y2N=wI){j?Aa{SyP^m7AKmxlZWkO&mU6yW8g;A#eX6le`wYvWiFOrBW=N9G1g2NwDO`@-k)IK8)BkDk#F8(yR$YJHR^waoZiVrqHh`E8n$Jr#8t|BR#y`nflZIp>?MvBP)vQ)dgWtMuLsP42<;n;Eny4Nu`cqE`rZ9q10tHBnp#;m=w2gjPl$tBBlO+%!d-C|Yh_VuYP3brQTyT2-hpHhW6WV@u%H@-pJ<j~f92p2OeI9nF#%gMBx}|NxD7NhqiIsHyDt3~9b&#1k%IMvJFXSjB3}R*#0<!_?-ffF+}TO($*9gHF_7hsrLd>LfG$p9bcZq#pNRzUiCOt9s@U;Ef&li-j&?^zRu;GQk+U>Xl6=|R<sel!>{5Qq1sS<iqr#hZ=qANQ?Q9dl{8a32-S=qbbmFj8e~&XS{}P!c6apXD27-_7`!+=W%o%a;aScTH=()L7Q&Eu?wT4#YPW)G0QK`i&rXuNXTF?GHg!1v%*5W*7wcp)>90r~L5TYlqyw683a|lEI!g?m1pxbx8$D!oI<*pOxeU_|MB1|f>@59NJ6jcuq1ll}rrd%qDa9dQd;DKW)P8~(z?@?fiTtCAhkCr#d8Pt7IW>lYTec(>{$2D%Y>1LfmDLF=S4=?H36_H;V7b-%W66>YK4DK2I=Mf+PcA?$N4rJB@0b9jP2%mkXq@%2S(#u(;xzP}>;lQdwMu_7!WJ9i-2>*nV1%*BY&Hbkt3n_I>{AxC40^i(V(c`CHe>KKn#M!9{TbSSiwEMbP=WaMP&(SvIA4F<%*{NeM5}&+-G|vR|k?Ehj3Eghp9d*u<%3e*6)Jo0xk5$iR^Gz$VcmX3onK={_>gj8`ZIJS~30^Tx;<W;R8TRy9Q+R|q!-Jv<Em+2^tq$oozA<p^H+KcqZKm>EypJx%3^?&OzxzJN2a2BgJaGwd(aq3ZQ&?*4)O9l){&S}w)djkDL&bmGC$B;&0A)r6hQ8%&Z8>pO`IpLPXhNxj8Fxu5Z`palaFn@^KZ%F%#o1G$I7@5(X}iL-5$1wN7pEcFf;ifF<P1RClYRn^GqThw1Gl6oZ9X{Yq*fRX9l9gr2+%1kT=|qFMymojU5(<yw)YrQfOx90f4G{@yTseTPldr_Q|R}V>GI?WSf_`=Et}-$W3II$rQUdeO|?&cs)<!OTAYru#OhVuQTvp`d?q)Mv^mHayqkbYRd8Emwfm*|+}S@v(q2-^HU#Xxc%W-T;ex~8%>S#wmAd4o7C#<~dQC8z{Cb#*030Twj6ni`oOwZUS+^Wn@5rDdaX``Yf#d>GGKq8`z&EGpC0YpvfMn(D*y-F+rB&nsLg-Q3pUkQ6CqVw>BRvgUbA8KCpUwa{uPyG-tkvyj<T@?PIEnYk*C!enU2X{by-7E=jLz0*vVZHew8Zp`%S?7m@DSY<G8&wu2*`FIop%?k8p8-ij@Or7h_0kodnzpHgIr^c>2u}HT$GPK#;R=3P-S_lo!JDa6z@%njUiUdxQcDPe%g(s&xt92wnFOEt8MxI0QDESlRS8k8YRf{dPhw%0TF(Z-e<D36}L(jPn7pP=vz?+B8vVC1<}I?*$vc$t%+Oo1ez%S-YgG}y0W#K01P;=Mt{Qbs?&WUC>RIA#Ciwpz)dP)UMMZrK$gwN8A~5BmW2i!(RqX?CpqLnK)~W3O=LXvcc(dj1F+a1r$gXD=vfWi-l-9Lr};PYLDWz=$5DZ^ZkStJW-*PvyaIOxTcrlEIv49oQvf<<lEN6S39YQlH>7sc>3u}OD_5M}wcJ`}Tm~W#7BR}L>JK(isUAP-h^1>UCo0y#AxfzS&o3Jxn#3JmEB}Ze1+4@3QGB}cP=YSY4hPo|9C@jGS6o2{yx|{0Zf{GrjY<?sSJj#&<$yAxCz^RkhIvAH2pTo9vV?JuQfA9bv<tB{I(|h%?0Ts0rR%>HUF5fcat0gqGCN=+x$7DEx=iPij-PsPrAbMhe8-<I7^K)DioF04D#A}RSBf}Zw%_bBFSw$6vahp3WZP6hd8YioWPrM*oxnXD4*|UrU^YbkBcc=Z2>o&aO5}m|Cw8g^Gpa@x7D9eqBvl}<G+vwwz~s{V7SQrBX6klCWMqN1s4>zmG5@#SJ0tfo=VmupTE?wQt;VX+nd+B={uzf0Pj_5@7anDN8J{ho^Lk`cxj#9nWaKP+#v`ysYXIS<_X~L`dJKeXM2Yc+S5Tw$a9222+FijwU>~QE4lsptKDb;^PO>zA*q=%=L%{%O9ht)<TU_oV8~ieLW|f?wadlKj<Q;+~NfyQ>LUl8f0VBjC!q)9eP34Jcvy!8Xz~8AwQz>>Wu1^((Da%~AC+Giz?pj8Eu_Lo)@!<({GdXnv5`(gWXaDKTpho0mZ<12f*dMJ4$A@B!i4_@2KR=%4{RTRc&7u*A!72mj^Kqv*=lHQh^#Lq-!}3*)fgB`rxrgyikevA!8z;)|pZkLA(Ka-f+X9tp7u5vfl&D25rA)E8!$Rc&O4^U|Pj(tp`bP*P9a)PYfHM#!K5^It#-XO61@qbUw`uMew>m{WzT~)Yps&IYo4$9^Vy;?2NYxdkYU#6(z6d8R_t{}yMf)%lLr~t7$hS$ae1GXJzp%{%urQB>B;;_%dd{id1Qrz_b9+!~>QAR}lzMt@Gwwc&&3Z&9Ek^V#g%4X;9(pFo8k)Qk-YLHvg%`G!+ZP@uN&{P{9Z-zew-6zOe3t_>1OxUsshoAPBgY9=eVxLAEwNwP<5GE<1Ne@m4XWU#9=od`NP!RTiB6%8B=Fp?Y9>867KULvGD_7@GR4gdvI-W@1<Hs%DA5Yy&a}!Cf=BD&Y|CJkB@=&>5GcVJAV<}F1c!gv6}H7v<nZIm;1{VXFd+aoZ6YvH-}Ix>M=}6FCax`6hK2;|rVjaPbz;Mv!3vRB-%<>l)ruTc={1H!R!AI2N2epKe(xaTseKSGk2jG(nd0kS#fqoKw}fNa;~MKK^8i9SjApZLHy{>=5QWBQKp~2^+^h^x=?&pekd5>*u9Qu7M0r>&rh((GLwz;L7o*FR(4G?Xi%Hv@nqbq#4Do^T>4Ggy9SEYG)aMUS9dV(*ZXSxUuNF<b6#tN%bsK<i*j0Z-$9gT1h9%hq(MBZ_3_Qn-_D*0(mH%b@T-h(zytZW9tpPU|O|lCZzrM{bXKMS_+ZJu`$4^7&y(RTc<xK*$v*2cRFv&ba>mv*x*OKY@NUf_VWd{w9%KKkBaDZ4tVJ!WepT~^)DcJu7=Z?uQ6PYX<CMOkMIJE&VdiIqVL(abN-$g<NNbnNi7J)m=F%_VGI&u{dciY_lMVK_pE`JqRXL^SxE@$^yodhu*Q^TBfw7C?X;G*Hsb+RR)G>K|ZG?N47r1?A11RS!5hhV_cCi2Lc4PTh9u~bj)p=P2gWVRz=hhx{8ySYpb2T^J>9O9hK194i#Yy}XT{DleYisL>nL5rdxm!N|<h~F;&@o^ic2A&b$yL_h_oV4+xF&|R2S%S=WYsIV?@|=x_j&2-AJ9*M-hl@~aNCkjnx$Z1o^I^IV2D&A{FsBo%F9R+asPRJkv0K~DMcK&zz-Xr7fyy)YCv@_$X_4O*MTbBkZvjsN?EuZ2haE{Iq3Z%i8Y(m<j}x%N18=YB)0fb68(5?`qV%aix&~P>wImazNEU<<n!Ev;E;LBxB=k?!!8NkA-UB6(6w|65$x8Xqg_8fMIeKeyhLLisYNG4B&*atm4*~))vfvTBeYc+$T<ZXf2j49_TEtm!hkNX}G^dDE!E|%4i<DZb<HoE*nZX25b2T(2Yg`LF#(;}v963*dIFrM$h#fw4#f?}XH&E1w(6`LZAkVoJvL104XH=<V^s*eDTChTk((nvH0<>wS#^U@eLg^S}RSD?=MvP1Z=pvN1AkR~9kC^~4DiHx$y}J6g3GAB$W?&Pbo}^{L7dRu-K^b4tTuTRxTAVC&a6qI=TN37gAZgmB#~kn@txJfaTIS6+nij{(kXIj{36E9q?mmXd7{wp4=EaN@K|4n>CUAPnfi>DwpR=Oj4p`o`Mz&ju#o%?1hZBWeqyU7I6UN;3NgWgnv@{PX+<xrz6B8eds|P0uw;wQf3Q3g78bIhr>@$w8&zeV9)fJzm{MYrG)nZR2<k3^Fto27J37`M;rN4pb1ys}H#Cni`upU}}6(C$pBP~g_+8Lv+qS=CCM=ii-1YSaxe1{0qQ)$y=P0;H?F@B{o)vK3`)^UOahH#a0r+GQiVrc-0?IGPPjHzP1D3fFg&FLs`0>j7UlQo2%uMjK}Wa{o2vvqy|wVBgqT@nLk!mU)OqF$x0k9bagSf9Isa;J6@IrQzyE@7|-g!6;I0QcUe%(O|6BnYM;TgD@$w72`jL4IlW0cm^box=JYOk{&wCeu<{j#gEife%;xIrlnv?Myapib@#_YhhHrM6JVgN}gO97AvvLKRxUwDPfGb;v9)fC-CNwwKkLTT%mkIKQPcpHNu*;N6eL`Xu%E|r|a5qGx(FA1kI*SE`i|^*;XRE-U`mlWm7%V_ETB~)1?HeH=3|G9s`4=fSN~szJj4+kGQkj0stqj;=Z|g!V`<QRID8Kb4C;jQV!>Y%9QQyN_V0`2cc+u4Vwh;DF)BS%J+qrSjm<v8j(ONOl;}nXUP4aX}rS0RvezF!{{Y|6^2hLd1z-stVann`pjP6CISF>VtDktiTO7-c9)?X@@m*NEEKDuK%n7DW_Bsi0JwM}xxX;}u@!}Eg84!a1`z!bRz(^WrwD^TYKOZZcRxROgR1dw8Jogcs3^*;pGX4}6e0{X!QhXGu(rH{&qSFN#_7#y9j-~&U&eiY*#+&xWs%@E@hw`rA<<R@R-77{@aoLO9wSV*5kNWSoPIu($eVQxG#W{i?9Jjw{*aSdUt&XM7$L}Y&H=&e;1eTV!eZ->d^STsl<em!<|j&olCs&OYvq0z5}VVOO%WNUk7NK<{y8h_%P<S5#{)fnJ8m4)QZPh<>bWOvue$P5chN=q#RZR(CXHudNO+3P-3f@P9wps|_sMmuwxd>Y17u~uVh>g=JAc{-R#U+le;f`i8lrYUt2yvU^|K0W*e`RuUuuNRkG#Pjq6#$Na{<Ag?9Uq86~qB7V^}we{LrqB&|%YIv1J|7Z6q5SufY8x&btC7=IGiMFG0VSDu$y=NE*#9siU?^4j9lmj?GWs@6s<m9wA@}2i*Y{;Fr8^CqnqIR^2B`i;kX4yRyw0rJ7pkOzaVmN|Tp9gsfDcA6jbl@g`d^AzpJ4IG@!F=lC7#%898X?!1N#wSpx+c87!Jjr~#IgHpPQq!3Uz638Mq$R6Wu_tCt&?c04a^L9_BMUvvizah{1_C#^viwG+vxd1_APCGHsIm;+kg0U7JbA+ff!3bt=I7C$IWDZKgl{5nI@$;+kd$XJeOh@q6^u&K&@~G&J?~d0Ust^O(n0eWU?a?7bx`KYL7ApH#YvVc`qOaja`wcJb7<I$n(7E=-sQ=+U-huN^VY~jv@q$9?wt8*BX3aId4Ut2MEKh(vU>!Wy<|MjK=X(SbR6^|U$7;qi(tj8+ESRUj$r~VsPi}H>2b7#6Y-QmoBi9cC4oWpDy9ei*m*HO=N{z4JmzW*_gy@}W6ZcY%v8C(F#2QqX#6>qtutm+Z{3nh2FH-Yl`=AG*e^2Gf8?@K0XR&1KkOjs>0wK!(@jZz*_`T*(*&`LYO^vz=U&F6gO5Ow)rm^CuJa+z{`T+8*@9FVVBs@VZI54LDg>-#_<4w|$ArFmFq5*9f_7Ran5w?|-b7AfvkD4H9Tj83j52n%x3O+r^LTeyhE6(gEpo-!8EO4tb^z>(r82F*nMm^gZ-utd9S(tWNU&@dy@4@|Sf^4G+=gqR|4orWw+fMZuS(swx?d&Tr#h2j<3wSXhV<z<p6OKB;!Qst?>vBS668{o*aplSkwn~|y8GK**tt#B(`XNTu*n0R?{l96J_6k9a%4{Ai(SVFRgGyo>9Xf%;2G+Ml{6F+#uy}EdR?AH_p20jxOH`SJOp8oVhc<YStoEH55pKwJKe_x{+qB67cuH4|G2Vg)6xXNFvCMNZ*+~opMK+M8Fk)EBW)@WRU?P<KVG2l_D~L&OlpL~3x<C&$*DV3IReCo+s1EMJM-UF|UPv%l+8Hbo^~`DkX$(GoLi8OT<JB&FwF7iB?#P~VH0C*Qnd!K*<DI6CNL!en^hLh0Xu``8Nn_9cs#diEqZCl+3a=J*P>55*Wx!+#DXDG$Z@s*505HG|;NEI*!%G1MM*(*?7Ox=r)<M!X!>v$=0&NnY>^{XhgS&Vl_eXOkKb9OurBN&!_seHC_7cqp=LFPB0T!>6Gcb{Jz<@17gk-KnpUR=Qxw~+jSuO8(fA?;Kw=mqcvQuGGSvQhIid$v-F;hwo3b3NUgaC&Chyb{L-`QGIi3748+t~nt5`J-7hg6^Q(69SpjG*jK=@}&Ihg6DEqyN8AchF1)#%4V4NB*f)j2Br42y)a1>*(+AAN^oqA|b(1*_xV~q`lwy|HjyEK4V|fwxWmHAS$cY#13nYf{!Ll#`Ws933~GV{oNlG`_r_W^F4%-Mk~a|oO%V-&*@=RxjT4i&bRWt)s5Ms;>e1b-UQ(Gx*a`7h{7;za@)qW$flc&of5G=PZ|NGd#+_~vA;VH9rdAi+{q(6`@9!3E^1l^V50IuLh9l_$qP^v9VG{0+(9-|v;DKK?Ad5G&P^HbWi1lJ#@Bj!V`F<>=fyem-Kc0~N<8LYU5n~`IT{^F8Atzpp?h?%7b(!c?*LOFLO;<HJ;{1H#fFgAb(^QP2fzhM0s<^m75gxhJ0x93t`N<nteG@90Ylf{#aUTOT3&Yco(#htLw9#*pWSmdt@)cGXf#&FoNM!({@TW}vZdjCXj<qaW7#k4jTvw>T7)$$%fM!PS@&L>Amx8*!(&9_9CBl^g~`@H#$1}-=F^Dm-h2hF48{Y#^)^U|nb@9B`Sq$hYi;-XD(sm%(4)`SMi-w}7e=EgEOalomC6k6TKLj>g<##F7O3wfs<4G9w5}R(3ahsX!Eg@XB6g__a;~9w%o@X6SxGw;$5EdfOE8A9uYXay*>Vj+O7{knZWTEefpm`LsD!)r3IKC3030+x9FGa);cz^dBmtX!L;=Q5h!KPc!^SXaATosk3Cyqz${=D5V4w`x%r+dv4{($f7Ye5U>t!^Bt5OGr-$eF0IS+TdUeYH!w}UD$O680bp^hMZG$1AVIurOt_u|9Tu)lUf9;mI-UlW|6%z8vB7fn$6gufz?F3FT~7s>A_=pS&8>`2ODN+j`G!ys!CAx@Gnr#<~1*Bz!1M*F(ycHG48Ec;8Y$&EWiwYX3Yt`O#}5J{u0G?%;`<)Q0m0OFD^_I6Rp=3E+h63Rt_B{(iAO@&Ap&NTslS_dBL_mv}ndQA!<c|@C+Bu)vz1e;w?qCjV{O(@*9XkK=r+jEfisoTnZ7fqE7OVfeTG=8k@YC)15=IqkS4SKhqJ941mYnBe2Q@iMy-S?QzoLKKN8)VbYUg%3h7Er<)CdUSDs24O$){BmE-nQjEK)_b5d98TH5au6F-FZZ}GWbHXZofo5%QJsyJN=>d>Ca7(S>q9_yw31|7VMZksI(!sU^2GmlJ(Q=Zr_E9o~yM%^ZZje1%zvHrw{DaK9YGGf`xR>2MSYlt{8T-Dm7S20jNEqpd6G9d%V&sO#<y#HbWSlACtJDEH2Ja-P?_UVqPM(7hpiL0xQqoxXcDMol<1%geqHlNHRfe?Pe_rKWe^zVrV#{+r66nm?KD6RrP0s?f*aEyGLXCL^8|BQqUOJM5amVr3C6&zqSLZVP1;Fg#w(MxmOe}f9h}DAN|eWwh7uU`)f0-y7a*1@piVtS2|eMm(c+oe8$#6v?3JLh!SqAm;8PO9%<mmdl*JA`dwU_9sYBSw|6K^<?nI$d?SS53b;k8t3qllG9(h!5lrXXC?)w3B(l6E-3ZY%z`8;-A=ZIPIMzc)_=c!>GyH%Kt0fQoG$~N#{7oE6=Igk`OUU?m6Aj&_I>o-}sqQErawS?0=i)>1QlG4)vX3a>acN;PJO-0dg}NUH69Z`U;I5hKOfL{|-n{o?E5}AE^uHN1zRm(8`B)B{V*X8MJ&qT~e0%Z#O8&o=ihw-wi$T0u$=Z`<N9Gs?g|07mn<~Zz5Et;KUodmHhSs<UZHU7*lXuQR2EZ*g6ey_UYEWt?3k|@yYdFfI#~m>!f4OztpwIGN%BYI~B-^|MJRrSl6lo6F{EQx}IX;LKK$*o_^uF3;lrGohbGHm=ub2jhEBt5#k(L?I1R0r+W~naAlaF|q@)GjJ#KFD3;@EA6l4y5bPE8W3K`Z=}#J}NM7~M{@Bo>1=Ss02I_JkNOH69Gzi!}=9T~NAuTz)%Cnz^Y6RL1WCraQ338-URv;Q^}$2z8eGjH8@};9c%lMjUBN_@IPRHHRSQv=YXEG9P3-%_^1-QTVtBK5V}M$B!b(3L(DD(=3@DDM`Yj<?(5%BK&r4Q_s6E^F;dWJRG*tHjI1)<L&Afn3A}d;b7gtwYM3T0yGWfBQZK&QQ_Tq;H68#vv*WrC7!WkDJ5*;2tbskTtT9p_!CK}=l@WMWtrt-OfkXDFC@)D+w#2h*^P_<j}*S2I|&M5))@zO#_KkZNF)j-R?GQy;v%qm1T|2G<o5^u)3OO%c*2+M(l8)L9<qi~uPlBQ=JMtc1@PzHX>|rq6tM*W#}Vy*1_kj9a6K2VXMipH)Il_D*GHNEkdP?1nq;?mk7|kP!XyLfZB>ZVA)aw@Y+%%me(hUIYmGxd=zPQ!OLznKmy{-yIw(vvbylLVa;kGx5gb@hoR1IOimLxiK(VelCFH7sTbnTneG`2PR2yw~Et@;pU>-!byH8c$^wPzrcJGbr;1=x6j<+!e(P{XI_y8vhuUSPF0bvio`J_KNk@%;@MM95|ygNXn)*-vN2wCJU0Bl{KwYI-vzH*j$T!%AHOm1-611>_ksjHht0C?3Bl^2LzbW8j%QbS<oA$nvLQ86aUsuP(8Zb>?q1;Y$A<;9b{RqzUZz{Ff;fn{I;Q24%v3>s-8RyH`roH@PeWAcC}vun{T{A8j=4srf8CCc?C--!lZQdh3y`F^3DGm%N`PW<ce(%M7PHzEZ*6I=tx`s*eHx!q_mP@_(n+6M2%F89HSE!&WMYSJKCA?wP2G|>CSbAR7q@<SpC*#l8z!%t;s<lQ4^{~<a3DN_*)?}-SA-I_a)<X2J*Q3VUg6Iepi39bpM@F|-RuOPsCXvfP%s{(}j!95Q80$r5qB4%7`q%=v@g}F)h$*2(EhbhQ5%vBpQAqZgdUXZ@f5L$!V$RrDZv^|?y1i(~#O=zHCV@Ve}7ztwlf$NBB8%0iWZsm&Pw(CP0M^fz;`0~)Q`m?lBWjML4oHe*Gfe?dztV317skeV06#qv{zm^a#UTZ;dUcb~>l})X;57EZ^RrI`l@4W+Ko@u|3lYL1u|AsqN)-!u8h1XyY4O$KZ9V`{T*zp0Tc=>7J-N8#rWmNHkX@%s=$uQCBj@7;0W-Ct0MI+MEZwU%pYPn`KG8aWD0YRb{z+l7Sr(U{>vW{Y&+5hHeuOy-uWT00dSv{Ln1WNTf*a=<=r7<ScbN$vMOU>I&#QYz)biHHU)0l~LF1)jg34NV~HaA4t?f<-2NUfVHPZzbiF=C>+#S{gk$&z#`2W=nFy0TAm2dOg&J;7|W^V1$7tpe0ib0A5xes31SdX6vCM4<aLp(JnCy>|I=cRYwe3ggc*&%2U^T5P<Ut1xn693(W8owYSbsKvn2jFkV#+Bc)LU`|<Q@5l6}SPeuftFtI=7T3iyS};q0Rgj!KK@1_9p(`V9!7kR5nuwU}og{><w+mXkbZi<whXcdBnZxf9FwzFqVaI;gu+>z^_il{ND(7^^Vr+{81Wu;3eT?(Q3`HvD?dBoNUh=WUY}*r;P*!<GQ<D6Ly?u&3xC1U^DN^)n3Fp2L;wj08b6}Jj)pA2hYjG7Im=>9|3sfhErt>T2J&-H?#w3MK*7m3dcMgws*)&88(ruJu9P$`(*TeFRSm9@XZl`Z@2D=(LK~MYEWl(*9NM8E}<VIJmX{NzX1Or_VTCc$>U{mj5O=^<c+Z3b=Cyr?o|I{6ey^2ja63ltn`zn((ci<sJw|TdC^xJNI#KAhEX8TXR9n=QE*tY)Iwwcfv9ej<BBF}w}S0|*aNza^J3QaDsMDjl`>3{)NF!B`ewH61fEwJb*+%*nvTAM|}OP7=thH{#4e1L7u(}(&gb~Vd>iXz);(JvaKR&q#@9GR-a??j8U=1R1UtuOk5xa?GAOhY&&i{cxkFKsQ(5TGl_IBM75<Npy)qC>EAp<Rcbsg9n^Q#kypVMu3p{;yWWc%KwCErJQQF}qhJ+Fhb?JXpI6i`VX?n;c$-rJ60@m^Aa`k@V4%h3%aAJr1q{U;gaCG<tiueRA{@2Z$&Rkc6Tm#o13uJgPOIe#%EmZF_^WqYaozL;<3~@6V_TM-D<uQ&yZozr2$pTIid43L*!l@#q;qia89)s7CF|pz*}Oi=7!h)%?!c!9^XEv^qpeViY5Sf<=c&Uxv^jcK2Np3l+BGOFxdV2~YFF-Js^n9BR1JrPN7`p1+MfiGXuNBpAX?TqFTUxja$7GS;9LQK{ZsP<tP$y8%oqu|*RD`jKPJ313*fF0)Boq%Vrd&+@1W`4;E)L`1{<YNT$j5tYz1Ny^HNo7eR2NSRUyS_WU{rFtl#6|v3b8#7Ww-gsmK{&cxzhT$C696t0Oq1!36%A_MjtSCvXez}!23Qi0SagSE1<V7Q6fT7x_?OOCfwaz^%WB^;u5#|)q*~QpRXm@?s3xJ2e_5pPzANuK*>QMvw7DYk4QRkxOF&?S$LnlkF>zQBBZ_DH~opv7bgZZIby$^<PYp26TG7|8_8%*cJoq}SPW5z5LQvcAjaGn5I?HWMU)T+)4bNrhn3h~6-j4L-V{Wz685Ejokvd4!&#dWa2o{3B}(#|+;ryC(nDLzP30{uO@k&E%|KI3?EL$|c+Q1w7eJP5q8$5NPMclnlU6nt&l`}t#GFx6novIak3OzSes7H56&teTLEp`^_Ys74w93Ioh&U1a>x$-O<$O&hd`r<eoaJq605fdSbbhiBGt7CHVBaeR#l^<<pmw1c@&kc7WuFs<_gRg>zIy87L!UcZWrvx-uGQbc391ietvtC9Z*BT#V&0IVH+xEByT{-PrKiNubi>kG3iIX0wnd**ORWVvr?KsBUj$5xr3R4?M4mD%#MA0tK4x467Cb^>$!c@Rw2X&(=~b)fRGa>2RI$SyyG()vzn@Emz@gNGzjNKK)`j%i0In;ugWIom;_Xp}pJ|1t*_Td6NJ4=JH|QW~UkU<=wvk)<XV;@JJga1ZB=7|*;oQM3mEF|tm>*yK73>Fg65L&d4F>lE5cFnGjS<HFj-Y>vLt=W15k@w`fvu(&hj^s~nKWISB9XceAVvW!Rv4o9#%Wt-hBov6buo7VJhZAZ&}`VV^NJk;vA|HU?$JXU`Gz{a6GTKPJWK{0g$)bk{pWZXWSKq7)Pk_j!U_&9#jUcY-Xuw2O<9afRy0(fA8CM)eOglxKSDg!vea807WzuY4)>_+U5zprApAI6`Eki_#ygOCJE2@+-|M$=F;px-8Y&yzBffXWQ;>rgo6KW;A#L&X0q3TVnON2((+8aKK2g0_DkGV4lCCsoWzdKTrQZ_K$<>M#W`W^_89J^_VGH|wWD1P8poa)UeI4nS9dNf$mK>%3vim^hABp<GoU`w^3atjiQmm=px6yx57OBrFZPo=mppnJ@3`_vt{hJ`}A~AtekHoP_{uCJyxwCvMjiq_k723SdhiG7+KmqQpl$9Vp|YBx5bVfLz6$b|Ri|YT10WtRJLhv~M&$SE>l;+gZg*Aa50H#=PEsQNsmX)WeE-3_2Tf%@NohFyFw<ZJ};DCmv}NvO*iAI^5Hm7>?@G>h;A;Yg|C%I!#Uw2ECq`N-5h|=aGc?LlRlo!1)wQ1<HxWl$en^f0;R@qbY}S|45l^BEp3paVND6VLRucXz*A>DC&VuoQ*}O$M#_U@_Uq>EU!(IPBJ7|KR8mISQ3KuhS(;O07G!{9G#;s;6!#wi|~jX{B7m27x~&29UnGyf|n3G^7_q0;F?VVl0v<Mk`wm=-K##FEvvY$H-0krKj)|O{zPrl{5dNnVjm#Ro$A;_6s_nVp}E7A(LL@H2=W2P*iuz_vuIHe%WJZs_>nqt)UT(SaM2_3h1zw|Z#+mKEI4}<a2+J%N8{OTBQ<dnkWthLS)zUknV1Q8FxFdN6MgGh3U4>BbwPy9pzR1U5z9g8*(nA(BBcj&F-nd!W66a_Rzx$f>lv=#AD4~Ec8`M`8({TiU}y1+Zoi0}<&jHHfheB^*J{y!Na{vS2>BR$*a}Ieq|b&G9X$|{w2}anj$(!k1)-8=SFl~W{{a->oSy`k`@7P)XOvUi%f|c?K_Lq@igF#WA@r#Zj_eRLcVwgg9$#^Dk|=9I+D?EB5F(#JEXvyzdVQ@U$3zcfA~v=pl5QmTUNxXFuDZ&go7Z4R>4nK5P)IC{anfWv`WGUom7Jwe8EH{*u;d|%diI=ZC&L`lgEMYF$p?VEFy!rEeAX&Y8vsy_qCD-UowFNqAOO2rlJPnJ(hi-;NS6?=edJ^}D<p!*Qey?IkoOmgem9ZJ5z4z7+di=z3x`#Ri-$}s>ld4|8)Y22o{AqteMEa;Y66z)7b5TwozWL;QXVTy*KIP>e<t|GgBKL0J(TDTh<?)<nWsOJ(|73p?L48&qKHd0f<vjXA$-0Cm>d<ZtRt&yzQm2q3`#wL#*E)_fVuNW<d#K^hSQ7siH`}@TGl_4a>5F7P+*=L<AUmrFeUEF%Sg8Jky=TgP@=Gp1OWVJuo2C2k4Z;FGry`WJBxBl=S|(A7mIU*yILH~y@As>$r<B=M+jON#YahG{|byVME2Nx>78RrGfTUZQpVzI4$WKf5fUxwJezVHn3nMOaiJ}TLj1UNo9$}?H5K;;v>OUUGnQFGGp6QrIp8z@I^0Kzo-_$bl4$7tD@#9$l-ef+nVX-Jr&c#2v-iC|S$@)!N9n5hii?p&M4|<0(B#4e1w_~CP2>KIF*ZuvPY}}ORrVr>k&k)vK=Q@EL9V*|TIJTsdVfRm{{n?l*jUh$-DqL9TC$Pn@Qc42=~{%MV9t3?PUCMPQu^20{0^5pzX4TX;GT;yUZ@o4)(PMxN~RHt333d0&*#B~qqt7z@(4QMpX<+^c3*PsZPG?0h-P>p;K3#)LgHkLH68zgXM$_?1MT=p&O6Y0HSs)H$kZQcxx3ah0Y*ZhgDBUxRV~xLWW@c&%y%HNIxqs5y`{0=qSn+^{aTQsT{N{IgaP_9ZqR|8htu|==*TP_zK~=-8;IR}Uw6}UhY$Xp+@u^^cVJ3@-d+G2BNt`1Ve8M7tV>y-Q`sjo^G-q>r*46(l;X}%Gzf|9j0aS4*>PX=_DP*aR&EYg3NErWcMhy+jke5jHZLt^m`KeYdyTS1mI$F|7LA@B)&@C_{u2bX>hLV)jbu{nz;Y}dZ373%4ep#QolHlSiAdS3oWYFSF)>wunHc;r&))O$BMB#%56a~bV3vScuE9d+PJP!6bb=MZ0z9(*I?0S{DXwG!Ox_SxSaEaO21(1EEoiHv_pX-(#mPKQEIv?7xR-gEaC7ITrYgLT$Kj2YV17#ctUO2(vFX_*4>m8JyBx5~Q|ve90o&t;v+NGV*w@7@7d6jVLUu&=2mV+5cHfUGr2SVOk-pmpLSdQFez_lY9B_I9m}+2frm2pZpm&i2_$UdtD&vDDjgWHBO*BX={uU=un9ABet#GdyWb;Vbc&4~o7S;<PCsleRfcgcL|6!L+McEc}V*jXtwcUQt1~v1x!C%1X8USi_$*a|n$ZXLhBZEuw?A9lF%%%9F<TVQ9H^D$Lej38a33vOxM43E0u6$YVg`9zl*^eX{q5*(k!~zE`eh^b*+=&Kc6%FW8d5OVO4N2rQO8kJ>;2yKrtlR*9C9bml3x+~99%%Hr^mWUqe$wD497eIYL;5RJUSt&Jy@!<gIyqsYP5Dq|C@Us-*c?O5e(WlfX`>Dbc}|Y5G$53QmW^;XPLSuYO9(fnli;6M8d1DKPXCmEEgCTWxiLlfWiCD^cyj*95n7$fbodO6G%$}}$yW%sqQ%Dkp(;#I>%)Q}Bki@9P#I)5#|(Nlkpg>R!5JZe$|XO@NDU=gvhDIyC2EbMVU{=xK%WUSrWT3=9~!3O{nK0;ZrZBCP-`Pt#KU#s2b=rx<8z_CXTVGEG1YBP?>8lL@{OpFL&e=eE*cf4<a&zmulQz1R4xLZ!VVoPcSmdxcy8tdie+sjSS6-AnTG*pN4eiB)#Oz&h5U)ww)32B)@K>R_rw~P40SS_>OJ1|sl6k`_LrZc@t!buS{ZLm(D}m~31`!9RzmnZ2RK`2aJig*W&Vg5%z3t|5e%r0a;`$=EN3x%atKBBD=)p?&ByD06og9c8ACrIa0NbcwiwJ3nOe@PIttS>N{<idAfdXeG+YA}L^vM~cZ^l~_Hz;tfi-672pBAS?P!Ra$x2Ka3$(Fsi&AuJKcs1MvxPxeMc-m>hVkH$k!H060-#2Z$0Co4nt+!hn1rqr^CBBPL2{4_?z{8W3)Rk~9<OalK)BygxkfhXcO5-vbR&f97`<Z|EW9<0pBMJ9Zt&C-M0z+U|AoSf^oO^gTqP9|T_j`OX2kP+bxLWVGTE?XiX5_|STInx8>^cE(rJ@nWlOGdPe!xvq=w%aqj%lV&aJ%2VHh8d5ozkVg!$(68r|BS?5^(#Rx6)bTt^o~Su4rfdeJ@x6I96d=#NVfpE|^acEOakaGHgslZ0q3<txW+*hxWKr?@M!##N}j4;$cChEOSzQ2I{@KnT~9#-S0d(KDDqpH%+Foi|Pv0}={7HshraRtg*8mO(60tS*n!9S@<LXGwZAOpm`0d2gF_Bv_Cq80r`{CYscB4qf|LEy+<qe{4yyXh*NWkoK{m+(v#V-8^q%>4&=@?pq%Yw_c94o*Jpwcq%|}i(AGv@)?j|YZ<)W-AKOLvLqt*MQ;@wX|z#7#K;rrFLSN*MN8AcYnNO*F0x$83cNrS)L3q&8|V4N3!TUZ&3qW88Eu>@%_}s6UZwRNVC-h4xcd6jp1h4xJA7L~`19*A-f(74Anb0g;y#noRgzr7uc`T7ncZXosxbCW^9mXFuycK<C2Af>AecnEK6F8tds8qT_OC}J%sj@ZP1*b)U0cBoITHWJT=Zs37!C_@@)vSmrX46F6!xA|iIV+Y->kh|w^rym&t`bCdibSC_Izrjfr6e$ZOO=h1FZy{5bi@vBug&PA0DSyvXEADcw+5K=fDWGW^=v;SkHwRfMpr_gJO6`DAv(|gw(d_H%iKj2nmz~1^5i*gYs&nLaSQ?+YA#&VVCIKvi}SM=g-?|yS2~Ks{+{HEUf;_uQ<#%Ti-{;yQn#BnBPF=T*Kgc2-)ilbQV6Nr1Lji*z#N7R>UUJ-lflXN$d%da6>p)oM6;};|Q|IccgHJBPyK*&)@y5gR{w2jeRsq422aNf+bAb6Bz8I3(vhlVQDa6bBt`pLuI@jqyO+2N{pBaUk{)wDy(Pgtb^hVzfl+z+i=I_!s3XQY5X$N_u!(Uj_?W`pm+saFJnNdl<`xp%R+E}Qn?%-?4=^>1qG<ZbyXPrKlx135XQ5)3$Cz<tZ=ST$#*xYsoN0#`|YZEs8W8nLm&?VdJ#S^S<adXiL<l&;P4?y0Pv<Lvi$@lq=jb$90k}v!F~3YKjEb?_{o_cYM`g%K#78D0X#V*F=k$Prku`qHHXrnt^RGFdBADLsD=NSeY;J*R^E{=<ZCv-ez#WqK}C{k7dj<4#}Z9tNEQ$`ft285<0j=KHEbyGm@^HvV3P1a-cfw;!P~{sx|SXlk}7W}DKw!o97U$}o|_aKq%e8lPV3!Te!kpJDWSs`7nbSmZ(fcxzPEpFa>;l!1g-%>K~L+*DC)PI%DwU>8AvZjW%7cpdeJ2XBS4N+Dd9053Du5I_yi>oDa`aoQ&)*goUNX)3G}9H5hDOnN7NK_;S4La{xeesYQl@^t-#x06dQ7Kz+UK$_BB`vd_rrXzpK^iVI2YzhIHX+4d*F1Dq&mYxRt#hlgs<^<yvBJ23Uv>q*LTZFRN96F5~~vnPLo5N<at5M&YPn@{UyC&S^606G|aJ1I9#UH+;rPFu7#(E2n2>-zccOq7(P}V6v0egD@No5P~)b8JzTpR5Uz?wvPP?;{|9a#zbe50P9r%zMa)(EkH=wurL~Ds^yqRGyapE#`u>@Y^&m%p7J3DxXDL|Q;fT?sie7H)Bv0JxJFG@-@Pn$V0%`=qf}pjQ^O<pCM^%56`_~ubre9)k|}pJ<RHT`07>xwMk=$QspP7ub1P+ZjAH|mZXuhWw0wc>7*ZpQX-%FZ9&E2V<-U;saxZ2cR|kU;buc-t*pa|a=QcN|-ugIe3da&Ay+tvh&r06_sbJtFKt0nLZEF1!1Hj1GV0kU@54QYiXXc%@8^%nb(jm=HU@Bz!@);N%xJ`dobbA6+1U!nh381`&AYM<|8@u<xyi0|rd{4!h?7*gS&E(9UC^OiJ?@+l&(FJpcZ^z!i1R|5S#5d0>jdA-iy^tgl-gYcAE>arW#xIZMPAtT1U|^{iW8^cDf4#Hf9;`IlYCtc|2veS}d%z^ymo(gXwGUSgE1Wij5TF9}xq1T!6N^#yr7Dv6q(LYx0MIIweCeJTrI?|27?vO{4U~e~8OQ}wMqw#i0BC{`m07)BDR!M7Yrq8;Q~G83Nf%htSyy>}cY5SqfzJdF04Y;th+<QC7$OEXq{`3O|GmI;uLXP|Bctyg|Ax;5BM>W?4RJ1VY`JB3NtFtxo>V|Dd>fT=qt#Y(|8PcQIne11J2)_XQnBD1U`j%_5EmbLw4VXhg;~9z@J5;%hJ(CDL0_J^-mj@;eeA^@i0)2j|EMc{H7DM+0tdDoL?`fSq&8V(Q1Jl&aP6Ums5!<@|C3JnM+A75t3-Tt-}A)cys(jOVcPYn0U60^`0i}Z|DuXK{FE=Kj5KgZPa%5ehKnZk6_KQ*m&NW~3!FiLGxr%tQ{rBU00P_e@Q~4-(iudyYRH#C{C+3xQ>GnoyWIMrWE$B>s4xcT$2i~5?*C85_5sBXi<0KsDYzM`wA%iQ%eL6kFN|d&b+c-W>EM^zneRk~jHbf`#47tyMt(8dC6nyHwpAr`o<KE_K5MAxt@P_BVNB@DGAv>$3|w3$xWz<(4n0*8GA-8AMprUkaW!(!8nv@oVlF8DwEA!{=$Q&sab3DWu>74a=wr@J36q2O=8XvDOa|EqoIG;$A`Dj5|00-k-?OdB$8nLc09^_}^%R<;*6$qCnopgj36|iP<yiuh2@@64;tK>>Fc2n4Km<r&mN$-tXlF*hU>b8c5XK@PKz)EXKeRDl<KNUvQVg@oT{YsHmPcMVaEICmWkClTCtU>eeGYV4Zp6zHCXy84An&{HUn$RXIcR{TTAad;N4*}DUsVUFVo}j$)V6GwL<-bqDH7IUSuk^D&(DOFQUVJQAwNKV2e2#u@FWTA-`EgydK}vg_H26ZqaMvmSlc@sIxzEgN3FR#Rw{{l%qN1V;Z-Vs|JS_YeTg&F3nDhfA@AXXn`wpm&kwLDXcH~cs`?yX3r$v5nM?P+Z8`Ame=KthzEvd@sgPc%1V#D87ri|=o?(;^3$ZV;dGOlNls-c+_)GXaS#kL&-SdF)S^p%xy{t&4Cu5y>Sg%jHwA+#!A1u441EYuJF{40Nx0I+dX{Od>^nN3!3BU(@u&UPt`}M<pDKdmCmG7RUr-~j^^Z<443MT72%af4@Lx+Q5wf14PO_RG@af+3nhNBm(j*g&=ihWvUeX0%|*G^aLtk_ppUCQKw;^V|DwjGojJ32=387<Umj#hWkC7{LTtfiXTugby8JoKL@V^Kev>2d|}=}gSg>$8ecEdH{!!I!Ad&cX&;MrnKg+Ln;9y`_MqyFZ+8j!!(VYI#}{)<+{;fgFA6MW$kXM1HsISprq?eBni3kRRVlGIvo~UcA$-do2OktJHS7tDyMeOPwv!!(xdTWo<Y^EzcjhAU<FkL9dFgKV)KYfh=KQ6f4||8dwIns-1DM=l*v%n3(s@^ssHmo#9<io99GX9b?<YKDxPWb-E2@36F{ZelN<m@<`Ub86DUCev2+P>blIY`7?IQ-srm=iy!#!oavRY?^v`Wz~D!rKej%rG?*{rU!K!k(TQ)$T@Ye6LJyoE@Sc!7bL+@IKl|I(mk+tKc{XLE#1k}M1dw|>;hkex^y^@*Ew<D}f{8}Gb#dao@%HO&NYMUdXo_AGW80NN^O7$xXm^79erPXLUjL+kJ7EgKg2q9MHw>u*JF|~bp<z|cYoaMGOt<ZwFqN|viy7mK0zN>@gd_4du5=-rmgneIbHfZ!vtgF^5U%y^>BmS~Gn1|^WiUxrjoA9au)H0~)CPZVrXPTg4MW*~;&6?YuCD0JctF6EE|Mg&SFiM}|ND_3U(|JeM(oW4*Los-;4qj)9F1!Dxk=oYPdwqZo^aGLD}_(i7o}<Li`)p}I{lghO+2d)Pb+eP-8F9B>ApP~Q2$-J?_9Ea+$P^T7S4m7#kP4%GRuPaSFF|}9pT=_D`$#X`eXwLk@`erLgHl+XsFH49jga4f+DSJa3~|QC;0Z76;3o=>vnM<`P|QdMq@3A!7h=G?b;5uytnX1!F+z@1PUwJ&mcqgD_Yc&NIhtCqaT_F_hIC5uwx~^oJP(R<S|9zE;phgsVu6csuc+f9ssTi%`&NgJJE!iHjuO>gYdcis0U5%lIBuDfQzipatSbQCr`{=1RH;RLV%&ImV$Dv$<I>2S4J?^-KmG0y+pL5xn3=$T5Ft7T&TsQGvGh~nnqU-EkF#|^dmI|EJuSPP48R)dc-#Xyr$Hp{NBEmqjZ6e#*?FyMUamVTF25|8@8aXe(;y@+TdZ(?NBgtoXdfe4|)qP!jXIjYOGi3X}h<e6EoAM?cYONzS9um948v?_B({PPdUG5#v56@=GV#^X7N8T-e5KXpqg)AUT)*H`XOC9*a!4kX{!WfPf&eDRv+Ze?=KhveoY+)2d>iz(xQqG{!ct)ElDH@UDGNjjfx!yD4NbKIcHTC60@|l%oP=QYf&hL=@YPd%+k*OX;SVw4-;GojC22mb*i!CB!<-{fv0ZGRsRFlZULiW!y867jetmwNj6XYQO^TI_fmPp-@qC_7+BuG-%<rFGlwvwEam2-7?Z4F-qV*Q47@i>vaAH2XT%%cRF?{%5qmyVeWl~*K7-5h9#fi2h+~n^Rm6(bvcCt&H;uVH1w2Y3=sTggm;MTzgxN%pBkm}jmZW)@G&lS+5Y?Bq(%vN*%3B;4B3rK7i~Odm`&z0e-f%|OKm3_nybxZc2QU=Y4iTU!!3E+V0=h<d`wncUA>$OJE8FFr?2+!@k|eP7xD#5R$Dm88fZ{Dl&9}aEp?ps49O&*afWH;Bf<wRWlK}*iAk%{Zyy^+}xtsQ`+(VI7C@ajQy7c8%yNfK9{4S??8GW9A?)RZgVlA#<h<di>S)wEZ{;9-gCTGebX;b(~T=5HUc}TmFM(POIh(Gur$lN^nRh8WkT3AL&{(ThBoIoMTt%|M~`%d)D-YnPw{+ejEFK*M|WL&mwe2P$YYn(ahEr>XK0xs2=PbE2rE6V~f8B(*$34V=QV`l`Q(6Bzx$A(4M?%-O9!I4k10459Xy@O%QXC(BGzPG#D^~OA&^a1y#q%x~;<L6@>7fwKguSQJHOKWnT@C1N>oAJ(%2JIi^zRz;;EcpQ_>Zq}Dsx$vbifhYxggZBu&d)lnDqm`p<7MV<!<DO^Bd!9JlK^J?ur3gJI?dXD6sY~ETD@8cKV7Ua#nLcli4YxP_T?GMB&AF#O@6QK3bic&08{{|l>m?cy8se;_sVx-)6`@hRtnm~f&z)_gWad^lu<%fU0?R75q3+d>T@Af`M&*s_4Rp~*=Lk3WAB>}9jZ=_@9L|lll#Go4{E|hv4V&|LA*m}-d)%CpEK_M{O{#;Z};98A@5WfXFo^z+Gls1vt#7h`xr)kmvdoD_|N3p`g&qUEuzhZ;z(ZN_$2d3*&`m?Y6-Jt-^Uy(rIh^>N{-HP8#>F`svl=;7}clq#)C)2g_O2x2-$_-s*+`t^L@TuXP>Lj{);dKSGPYhe3x-Pm)g#dr$>LNJ*CtrKdy7Dgl>v{09z#ifzTS^=yrCE{rgs~lrjF4u0J>Sod0mf?z!{9DHTGW9Unq&_|B90O()(7im!F5cZ5&+N66a$B;@B+p1J`58OOc4_u5q1K9`n&fv)33p2ycnK;Zr4GH;`NGWIs!2Qb%k?rT$xerRlNSg8~vq`bw-DkMw~8}%p%#^1)}EPH=q_Q$obuIu2*x%E*B#+|vaRqSOhcHwZ9WF&6HB9%yFLK?MjE~=|>$wNtS$v9dp0}<DY+pz{L77ELQ6;LV>U~w!Fr-6~J$;<Ri900m%Yn_NXQ>HGGTS+VEM%hSXLqLQR*|ha~H8){OU0j$LK<4tpj{%#`$-8sco!>PHS098XEGHtXl*7WN;<kj$#0B6zj@yb=!)XP9+2HtG&A>I$`{->TQ_%P^K}MmakeIoYWgiw>!jtUL{w*q%+%txq6Sbp5$gQR`qy2c9xs>q=m!({NqqZV?>2Uoy?1?gm%A-dz*@S?eZZHK35vx@MN}}O3k};C8@zgwp&)K)`xf@w=qYPnzgmu1M_jIIk!ur)_*18{rBqnj3W7v%bh0naBD>_3nB9fFODYOQxdMk6I-b{mJ{k-KdZ@bh&F>Y7{lqz6;<|8a-?x1cM#Ff`->{CyQ^-kk+JTfzJEXEL%p3*tPb$1JE!evR&io9~^IUA}U3>=ys^HGQe4YDtfa2)<cQ-qUvq23P*D(M+4{>AS+F+fDPzWB=Fb-$S){y4O}Yy|1Y<Q7zmB`od8{~JqcQwR-l{Du>_K$}sH4jo;Jp)YRJ8-1(Rz>Wf!Y#6A;SL28n@P_N7>ZWm*31{`U!?i28hPO7<NU5#*fdX-uG5uhAD$&^D71Pjx(y0#_MkpJ+Qe?7`>@oh!@FS2w6iX*>R#k|16jAt<<#RAz;shi6-kG?!+OU_<!P%WnW~!zjyrGW{dSjE58WSN)@kUw4v(|e#?9p=|-f@6bQnFurWMA$6%1wqLE$xPK1S=u7oR@wv87I`v8}=g0UM><V0pg=67+5LOb}C%$X&2Ugzm!wK?WW^s7*byQI7aDoQRwZ~)0c@tAUl@Ea-q%QaTLadv}p&Rq@U6DfC`_@JyaS(QmaN(Mdy#tCP_bB(|&&nenNZNNuXt_;zTL0Z%IO{9%J=KMdC;es9FT3;i&(Qlu6w_-n0?&^`ovUSk1j`Xb$Cydv=~kGAzWIHU*`)7KQ<k_oy{cjBhaSo1ko-*BWFsw7qoa!!Rz1t}CeO08eUuZ%n_(fpgb7*djunXey+b<Q;0y4PYDT$RXfnhTNAnpC^Pl5jTD7Xd-DGhqx?TiEW7NhCw7nQ5V)h$V6;<!?eK0lNRWC;m0#GRO=m|gExLR6?1lBPT#Y3eJ5>~c7%+g9U!?dW#ed#j^0N6&U+DMTro4UuL^H0L0xfZdS;+A6D-in#AQtE^xx<PPUs;R%IB^MkpC)-hN?0L%kZB24(4sp9(O(d<bNPL%iJl=&?f9mPuy7{QZi0}JT^ZefQ&*{^qo`b22U_nA@8-!mV?L@ULiJ0FAC3bEoykj1a!~WtJj_P-IB4<6Pb^Swcm;Ej=m~^7Q=dQi=p*~-q&`w>=P&L#o%vZ!UNsq?o<Qt{Q|&{yG@R`(h$JCRfBK6XgR1cRGIS9f>ez|TV?V>KpMk5NgWkBQ~4UOE|M`s$F`@jvrOd$0(s)%VYl!-eM|LU=UDD8^a%HW^@GY(%BI+rKeHKn{H#Tz*#&L;dz0&PC`vqypt2G#o0FNV3imOSSpnxwIPv}G;K~y+s@%QFqzy}!1|EAex4?!Z9#<WPW?Nq@4(){LYo$_2r<|13+1*2%gfh#(DiP#(fQ~gX(tPqk&9My?Bp{0sV-rcNZaX~pUqo7DjykciD8V8NPnKdz0{&vYQNZU#z(tXiAP+5x?=2g?>c5W*E&L*nKd2+t{UnIrN`RVL0m36KL`{G8<x&679!FSlhr-p$SevRp@+m5H<d`AzvNh>oi%s&2iUjG-GKosO$6T%O^@7#)$oMkI7z?EyUxC!$DCPccO3I3Ov|*NyAQN&o<7Tk^%K`0PxCsF%OGGGCSiKav@S3&mm<f4P;*Cb)gK&7TlFLC$E(+qi7M(kwP}zm+AW>{7r~`2+xC3H#>Az<)+qDZ#8A-7w`WiyA81NwSgm}P;PEfKwLsXk~Dae?rjDJd06l+*-s#31qXub0}TR-huzbOAFYBtBHZ}9ekI$o>h2n68Q`{jOh<C0aclB=(=_0hQ=2?O4j;T<|PmW~8&py>%!lVWxcyosqg!M~^JE#Pzkmuon{&y+iP6`-YvWu;>E3PQ}PEEnPm9KpBtOp|6F+^@?_6aFa0mrkJLj&U=+Sg`-0l-x-Oc(cy8DQt9E@bMUGlF=wx;TF>O`+)mS>fiiD_Pvo!J^?4*#8s3Z<fF~Mnd!4jG>fl$pJXpM9UOKT^mUv~+QiTxX$1_HR9}9WL25MC*>(As|91i{r+hkYKK4)<NiZNm8%ICkAf|1|2JJBIm?+=z_Rv*%<3qb8=W|aXE-9YQh3Fa_un}p)&G6G7!{mt?yVEwYL2{1X(lfd*JzECk^3Fk9$NXE-v}<?I6dM)GLBOnN&3Fk+?AzQL6cxWY1M}hZY10TBIu4$V{8-#RN0bV}uQT-}r7stDYD=sz(EEM(4dB5lCWbrw9ZrIVTLwRXQ7B@yLKUhh9EQ$U+5Goz^)(M}m_+*LRvM?oDt26~N#AFAgbblczyJyedhgbL5uDoj*U0kbTi+$H7g6wOth(?xdfO&wsDTZZyuwIM&d_9%%WChXd%cF;5>CFzA~&)q$CPVw7hy5!TsUb`e>?OsRK-sZpoIaLCO>pvCNuee1nVaiahCoI2>C}<kJ<-T+JDyXrZ!3F+ya69Vd?jJ!a((F%PzO`PGr)7B-dh%R7WBcrvs2KL~vgwbm2VPzdUB1E?me-l=Bj$8;u}NlpME}R2-D>)U!@wFD+4V(&Y9*I>;oX`h$0!0s@pIXd#ZG?7-y;ac=@G%sk=xeT70S?W@%-tz0wr04-2-gV^l~(+Z5V*(!!D*pRPgVE*H#5~~{g@hu>@WLxZBv$r{FjO4$U2+$_yBPa>F+&zsz*#ffLCABY%NS2hx^fkc{U$6T*4SZFx7bKZLnUWD9lctBnbCZB{+0!!Xcm5EaYut<+N%yukRfsQ}txLkYT91bWIk{%wsEE)KTB}|pHB?U6UlmIqTKLcrL*sosr?0tNO(jm<X1AUlHt>boA41w|c8_6Rh#TWJZfO^rd%TEYoadDNf`1}7XEtd6GO#+9CFfR2z$PE5r8?g7y}ZB0xu*PKvDU_*hxzdT9j(IV4}_3xs<=KSnx=DDIR*BzVfITQ&>p>@-4T=ZsGA}{faL>@#7iS@u}Ji5E4M%FNw88|&ADOzTCRznF|sJR#<EsurW5T~Ht-RwDACifVAkG9&!L`pb$|}U4XC;OOlP*>%+>YKdLBqWwG~zrecULK#t@|?U)t{Ui_#j&riXG_5Ofo`qi}4Qz8fMf%c9>GMopE=`9lPUh5+tM5M`S!h%%AeYPzXq1jDpxYg=UU#c5|8OvtiFsVr>eWLo$HGcB%Q6o3g-zv6jWO+_=N{R8Sx{nk4*EyT8_g)3y!q9~F=5o>=C5X;;^w&`-RDvgIpF?4&46V!6?ZRZ#Mg!S-_w5GN6GQ@n!ccY05*8b=gK%R!KJmO7>uJ1Rvq$buG<II`?SoHT@ZYy@P0aN_5Y2Ov?ztm3jc%4sgmsI;yUvE9#p(rF#42VZ)V@ScX>ysLpTziaB5PxVfGz`BJ>>5#<{(&L5{fGp*DPnj#Yy4apUPHa)?oBYm;aVOpyR>Z`Ba;JFhCsI`%nFib0g;Zfd$qk$H!Wp<BpiK&`OPxehR~-syHh0<Up8uOj<HJDo$eDC&>;{$)y#NRD8$jajC*KbZG(Z2{%0f#C7}b4rQ{IJ2?1SNT5ELGeML{JpTNI_d}WI@sgO}`y7-E%FGc1*aijF+L86wO&S@PGm7|nAGPD%AqV9;4KyqlRq1K{YM~SYl^N`-qbQ$HFU#ECYElHQ6fQ1u2Avl^QF2afzk^_{xm<$f~GWNWJH*Ifo-;1{mbUU6^V3d{ENsaEm@kD~aghHSDj_3%C+ZJtUBBs0R$Sa63f@Ptd$PMwWV;qw$PWzOVXXXJ%0=tnZ(}AUX9b<hAwHIsZG8R6ZBiWY<L)_V+LZ8LBJS~!q8Tp*L*;7w*3TEyS5T`{wzyjnw7cJ4#d_{lsOxqRN1}yrlX}@$o2wLi0ZM848_$EkLB)?0t0W^DVsY)+pTa|mqtV+cw&f^r4%(5SUf{#2hJ+``%<2p-jvHSVyW7rJPxd@gzYuiDDcoH*?BBsqtc5wrSVJEUWu(ajErF^pI5MqJUcXjzB=y?aROfFQe7IHbIq~uYk!p~7ra$J<Iw-8lSB5L7FRh(z1(w>X2J@$=J!lODjNg4Z|@q8+hd)EV_{NT9c+CikG#DURf!GGb%f<LV^N(nD_QOiM`abmA1X|{%GHcJKVv5<C^z&re`Z4;N!$iWp%H!G(Z7c{&ECVSn=pkQQP2oi<nZZfB}%cNP8mnh>LZ@y2a(jfB!`i^A<?J90%QHC>aFn3L!wgj*7P!<h6Hhs}R!$)m&ZH3KG-zl*bQXZ0FKc<suT>ehrFybK?LhJYPch=#mePOB?iY@{{I$4{W#tvpcUkfW`+@mb&569|%JRgCwt%8a*4Dw+E9p=2E?ceXr4Js*3r@L&*GM$s)=A2ilsvBd1M8p%ILm+<9X)^qkM0wrgh;gmWRmSuqSY|wmzxeu^xfDjD*$l4~$pMdy4E@;^*Wf!1&n93|oaW0E7TEZ^EbV~K^0C2zWXEx@C$P!-U`-0VAZjpZQGFbt@&ygXX1zm8Y<-$<?+CwyZd(-4UH)pGu-YO7Hr>9}K~Ln1dZo{yyxM`PoC+JnVu8xS<=|;-r>yaqvR<w_2~T3Od8_vg!GprI*&A=`6s>+*q>DX7{qPf%--ya6^81eYCSkVU0#q?s!x!2Fea~~!wrB`+JJli-ri@NO*k4e~@9Hy%umTmfHU`%sE8;ru8Bd1;Ax?ck8~uzM;|O3`amz$gz|enE|GorPPu)+0D24{$%~iJj(#i8lok{&j4JsW&ma1jeBZ+@7s5Bu#U}nVhE3IOwo?4ikDluPbKFY;st=jx$NUq_vJYk}%h!PNE%`B77G*mA}^xRR577gbIowx)YMp{i<n_Qzs&$R;5w6Vo04bFgFw}qRcvP%M4Iq#$Yk7J$-TVtkFOwM7hY@cfaDM?gFeBS!CL`}v2YTWxa_60ad^6Xso&((4<2h9j|&3oldv#;{uqgYmGp3iFTG_MoWIC~Oct4*QpG90iv`sS$6eR;RkcAlG&p=Zm$#DU#1JLy6rsHPc1zsQ;vpJ4VeeE_g0y6!(dqr0f|g!nUNVC%MU7!?23%RW3Gc33_gf%k2ymd>)fZ!Hf*=hfL*)=9#uXbUQT3Blc<A^@OMGM-|x0X6vQqfE@iLHW$67+hr^^wEr<O@wdRq}M9;ldjtQ96$v|E4UC+3?U42+5ORkYhpsne%p=%t4R;pOyMuh44{<Bbo#0Cr4EFKL@4wL!DDa$5%nOu+rI32ikI0!nNk4BrjCr_nED2}*eIw&XF3p7<2$2trCj%1uBfp^^0KIfuCc7}A=aUX^Sn=8?m->dTjKm_qY4JoL1(DPRL~5a`eYsmr1JyHC6P5pz;1}B4QPAjOXJ+FZVp}Y%TFFmk_Wvn*cYX3&)Nf8=>KXbeVzh)kyVYXn)4okuIwdJcK4>8k>5KJQRa~BuPBNFT*bLM12O|r1FsvL)_K}!ty1{jqCY!X(vsaha_n!~-xHV7LP}y?CKY8ou!jf!L`WGiDd<yJ$(39QN8<qnd@xD^D2nm`MUB8&;MjmMam8HebZ}HEBCO(pBs_RPRd^y$5c9wh<Vjx4RTXZNP{8eCRajT0@4^y{hry69Uge|;*t=7=mr<8T8jLyICR?}WvhrD1e3m9cI{jMXt#C<yf}|5O;sS<=buWj5eeQizb-g<0$DOd4z;F)d1q<~_=;Qe6bT_R+>U%Ma41S&45k*nRLm3&Ak&RR~{Rl_0$~QqlPT0>y=n%es{v?c$XfDUqxL+T{x|WB=l+QzA4~YW6=2GEuFReKo3%9>tcXQKM--HDj$A!ovId8T6(RjoeDyT_CaF)45NJbPzQ51y%0tH2V+zb`mu`qQy7?bz-?kM2?KB=6EghW<48I;-)J~27qGfJu^qE1PT5puRuWO#oZ5g*|3xdmzl9IzixOn>U#AfQB_lWIR8(sblY$SFO<`E_C^lu|xZ1(?8ug0k=<;8cKP1hV=7Ab@4V$)G?;0tsL)mO{uLHt-eSKV1PF9Uc2ngZ^(ooj}E7x!uO|VoTr1;P5!j3Ek(1-~tq2Hq!u^3I_}oCJK;&7zjcAk6fW*g0xWZ02LD|rVd9(*6AB$&;X5(Wl|_@=2C0q5M*$H!YMmc!9wi#U+XKtL*Y#7wkaTKmiE>9U<jCs*cee1h6ZFXL0~h2?r~PwGt#CuPKV!Ke@6J#!YU!`j&|DFQTm)xcKk{umD0*ezu|1_wds`owq1U7kJCn%K4XPc`p+rnYhcv6%Wi9{mGGZNx3!^vwU)*SVT5pc+kSWIc0wpUIyJ4Fb;9r1ls0q;d-libw*7t5u1rDe{qUom(%)7oU)uQ(8v`pb)5n!CAyHw%mEFPKX!iV%bZ99RZT!0*x`f^KEzA&gIJDEH)0fe!ob_9}mEZr-<$J8OTFTSf{*IW1u-56cZJaU2_I6ALTR3Gqr9SKY=^7YUpVOt=rnW7OEg@~`Z#}l8j@7pBE!}NDrSC7Pgz-7kzMU_n!**}^?-RrEPP^q>cUWtcoupe%t5M~-Se(R3r5={uZPF5bX_RBTL{5Vhe)G1kVusPX--b2;#%mqB!5ACP7hmmualVJ~s!sW%l~8)LFuqJ$srmDM9%~zVtgH<mux)00ro;KF>#}=P7%Tobdzx?=Xa5zy#X4i06;Es4$hf>m8Br)0&>dKsOQV^l#WFpP$1!r#rB4L^)qFOZY#t#osf<mt!_p)ZiKH_+d{e6!LD^<U$Qq|t_WGKq#g>!hY>`rGUD7Vd*GwnbBIM?_F-1Y~sJX!hy``g7(@Xg*-*x?|f~qBhLh&lk1_S4Vf<LAsbL<+_(3TR$*4jZw2PJrEe1=Bl5i33jZ`TfNTWbBce_Z@r4#})6v)so&SAQTMjQd!e=6{xdZk+L1{kcA2Ae;`%Z(9rYHQiE;Mlo7Td-{|;;Wt+br~TQJes^U#8@{ZtMjNT+`YzpFI&4d)w^u5q*OygJ8li<T${Kq_#g;R=_1bk-ru;Y?M(a-}Y$+>c|GU<XKP99ZB#ER=_L?}(B1KQj7~R`GR1%3tG8WKrpm#<F=~^nt+&oz%(!=0>h&XocswOPuU)Y^+UJDH}K9|oW$Zf({eFY<XCQhqd#$8txn|#;0u*rCLgTV(Ib#zR(LvjwtQJtZ^kYOU}W&}{0iR;T+Ij!(#WRL4WScCF{^MYCfRP5_=P~8s`U~oYOw+q1^5%=8qoBy)kSNp404$>U<#goF+RSu?F?>s1;znB42)iSaNhi{zHfjA!1I|u}t9t4szG6Yqa-78Oa>#5!+bs#4v{|n0A+Zon&k<w4n6CKWU_`Tw>5SzR*ooY%q>(9TL+u5M9+{?*`_flbS+0ZHro)3IRk_^X~Bb5$zI~a!1feo(b^U=}T9RLC8-|eQ`%C%|<&8w?FYjY$@)2NLNl93)F84C-R98S9(7n(!@0qR!NbR|^9bDzY5fd!UE5wZaJ&?`#PN&^TRI>a>uP8u5m>4x9%Q5Q5w8$xx&qmmEn>%sB(W+YE?WkMFtVk6YJwF?$yLc9^8Bp(`u0S}=1V3@-+U8eb}iaR|E%@Ncm^VLRc4Q@l0aWEt<OK4o8kcL5)D*{P`+zp8;cjAEDNTb*NV@Z#n)|Lx32&aV-zHBb!Va3a`SS*tz+>AlCi=yZqCXVjl76y~hq-BvXS5{d70aeqwR|sQSS14m)EX;{4l7z}%OSl(jH7AmAY2FvNXlZWjz}|to!@MC6hwmZxV0;fkmODlWb3>sHpnvY~D+s2VL>RbHC=?LJ0%2eZkXAVhAe99h(&0drNP<HW43dyUA<P65NSHzt;w!RHBKEV1&$)d#f<8ciK)1R#V(_}yl&!g0c2>I_CVguB#5kqJ*!xVQe@!vPqj)_QSRT;@iTc9uGZ&JfkZAor<8lFkKn(<`B;BUL!JWJB>gzg0=7HVkE!%iD9?!(dxK$e|oAG*F$PfYC4V)21xf_aon2UI-#~xytHMvcGmQ8Kr?HX>F!!)5PyD}-=y0YqWt;1o0j=8}Ol<|2W7_O^e>R?fzaCK0iaET^oQE6}#yg&MbkTK(~CNnkIjyn|qkg*_@^uSZo>uDYc^^S0M@qM>Nst=P$RB>DpRWy^u!WzbyW30nr*7dYjK?V2nV5wkoR;#X#tAldQTVV^Sg0*HL1BX>%N5{wG^58-a!+&vJ)<hQ<78aGI;eI}!W?kojxdypJp+|xA#nq6p_?kE!l}D*hqm|#(N(pNRHrJ8xt(CzGY9g*U%Y#KB_F!!)SF5hI89^B@B3zM01WQ8%_}az&wW(aQ^i50E&d~2g1h$C48X`<?Hx`9kH8WOot1JwZesSh9TMMa%>nAJ2ej5yiDZrpy%%6NLy+-y|`6tIWJ)P3~gI(^2Zx-c3aq(+XH1cU8Z{s}=OPUZnYc^V2prz`tSf+-S4bn~Wea60;kmHfYM`YQ}S=KBN&1ELH!L32ubT98+rr_2@*i7B!NE<4}_?9eK_VFp<yPe%EnL_?}pL3+V-=F?VD<Pba+$gme->?4akbYl1Ez9k@9@4sB+iQaZ2dnYrGO;L8whLwr(xnj62l==W^?!Dcr%Gx|>U^&4T`C;jE2-bId~PTIB%)tBoVDwl(m4zI`}N@~wSy+Br0=3(P9hm`{DVoHhw-g^b}5k)64J>oEhn4O+500KhON<R#hH#PF;8fWZFESSP9{`g6|9=Tqf4t>t9M1KZ88V9pYGsNxt|U`Hl4d^o6V>_Ukmn;u0ta3GGzib;U+oMW;2cK2Lz6G-v*;`)aa%SMM+Gd!j>t^vdfl?=DC3Mm1Wh%Eo&Z48uvr`8J`CTN7ZF{a9*$rymLp9hR?w~Aw%<N87MGIEz|L+H9~1{T3)B(V4+Cq*u=rG3}l?a82KP+WSIO(6Up4oG#nQf78cXJ9yr)TWdVgJtFlM=0|q6xHBAO*k%p1IXK%u-WLcJFqYGDr_liuL>o%@U4l%XrY99;ael$(dZ1A3=i=n!jO2GmI2^JVEOqi&!fH6p{h(emg?Y%v>Mx}deQxk<GHyAHvdZg$ZD0E>h=ueijGx($TwV7^Y>rF&MvNceLqucfve_ps}i!9A0u|&kg0|<^aG%Sb(p;5|tXG7rG8Q>*hPwh`uPn@RdQ|XwdNmj~y4%0MEP?!#5w2)x$d-32^s#`%w?^EBK(JDkngVci66)%6)LFpF0JDd8h+^v~ExNY^hc!780#_odE6;Vl;R(&D_Kr%7i4-?IUX_wYQ?uM)iB4mXuESifv{3ND`CxQ}eumP1nAI9oUn@gWxUF|!%YZ@+Nzm#U367w*$HJHyH`}0?WH(6S=P@b`0U-PZXJHBroW_J9s1WurL`g``|n~f3C&f4BqYCXc;Cv7W)9zOeW*kr4<|LOFImypy-*r&u+Nv)A-!#EM)<c~fpgcUX^t(DY?3VVZNLc%5JB))4gqvL^J+jC9)DP*LSzfS5^vQw6EGQsmVu-KC2Z8i-fJq%xXlneoIR}ZiU4@4rCT9iClqhwQe93sLbtxJdor#s4d;EmWDaZNtN#gf&amGCl1bImm<0mdmSbr+kU2YcWK3>cyNjPlLbeLepdK5piAGMUSfrq(naSKEM5O&R?ntEjltBywr;+hk;esN3j2;*E?TP;k2tn1b(y<g+m>OaTR29>*ScJyyF~yF?$lnM-3%#*y7@wBa;~a<M+}29_d|<iQ_q_hy>Sh(j?Ixgc(bH=c!t#(}fZ+hiD-$3zAS5I#ngO7l>IxV0D(&5THtaWq1qjMITb9h?)a5UAwW$t{`z008s>(?9?m91_SR@^Ca53X&v`<UMp^iPQ?vB-A(|kU~I2p^PKSIATBn3<zK#0RR9{@yTF_u<b+<Z7jGrni6`#<0Pvs8)RiwH}>fa4Y6y(Nhe>ew*X4x$ijSO*v(-vm#2dJFc+j#s&OiI@PR-5Fxw_1tf|8=o1|PN@8tP#qhyhGWvv#p3L!0u<VBI{Q?slHU2zh>j~4%oX`@iz=&8<CCfmYSb9}F)iz~E6N_{Y_b+-2u3$;tD?G_W8Mh{X}_lT^d%YOiMc}wpnAMJES+68*tchC>uHaqUk<ZqBuz;AYeCckAo?Nt7eAll~L&TESp#cRAJOT(=X0GBni+ggAtK7N`_;8^wl3!Zxk+M7S!vz^u4kM|hUU+n15U%BfW!}!(_GN}p;L3Zy}#H?bbrCokwUS9b#qaeDeMmMmfwy#iY$!~79utticLqD4R%xx#~?ei`Tl57Eg{gK4rcc83t1nm+oA0{UY<b5jMj9L3)2jL4+3$Q>ADXcj#0WZVkD8pnuNaM&?3Wi>U<Y{FRG`;1FJBrFo?i%i`Vi<Kl$PWHsrS0MqJO1R|l&w;CC<pr0Zlg58FvZm%zy*ghf4rSgRaMQHi_g~=r4xn_#?xY~V*&=~h>;`ET-3Rx9|vk#8+b=2KesyBM!oiTb(|q5A(y_e6lh(+A4gS#HIn}1pInhEFs~-{Ajg{+(NBwDJA4gC^MU9wD(G+$&Nk=Ww`3QLq9iMdB{WMJ?u=rZ$Mh0g+@o<e+h)b(5(lVi0EGGsnINx$>(zTF;R@9lCnS<uMH0M<RvgM`)BSzHY5kUGaM-&+Ky4-z>=Mnv_jq~#a!!G(lnBjIHX+>4L<q;9Gb+t+uUcy<WlY1=$U6fT{t61OfJ>-J^>8V07*%;i)T^lJ7j#7_vJwi5w53In!$3&pfCj2XA1E>nSWND8pX=otaS|3(Cn~nqS%*jiGqXURLbu(f0u;#EwaSg#vC5hI$tbrv#91<m5Iv02fZPI_BHU)0S5&(IfNX5!6OI`%(yC=nV`ppD=E)TI#~xmY)(~p~0|0H2L=WRg49f=i8a`BMj?Yle(f_5o5q$*^06cC;G+G7t3UxP%!)pPE>+`X;=7d~MapQ7k&N&r$E5ea4E-#7l7csTjt4dgw0j(+9kmkM@E+dllT0T;42_FhKHp3nqIYPE=ph<C?gwM0d10oYAY^ZwNc8PS$0xH8Xz<VS8#5aR^P`U^xx0ZG!=b)Thmv4t2`_mijnR7tTcFXs}YeFDRsE+eRh;MBgnW#hJ5&)mAQn*;%`j>#D>ivfhg_gC?YSv?-)&%R2oB_V;mLOm3x&9sm7{pY-CYZ)z_m2gW`oHMXrr5n414dQomf1v~N}`^EoL7L(C4Au;VFnC3-vZrV@$668%%@k$Z-Jps79>zD53tKK5|^AzI*2|t2nmu12k15uKBFoZE-^}Y_bOP~6z?&Z)-YgIj^;suXgRrAJbg~fj6UmwjHl=xjktKBx9ZdlsdP|E#S&^$h}kGwIt!xL?~R!-W#=_R`PuKJ+kbX^0VO{Dr3oLMF-QvL4~`aa#d%A{*Ev7mH3iBY=2$DPlyhVnpnCuRBdN@DJubbCF#{p-jBwW?8F}!epAQdIkcF8@+uA#o{0ADR+~-86IL0itwH?MFMhyXj_5k=3F7IEjKjAI?Cm3&6)*`RSuUW0Ct6Lit?w!XsW|vukK&#qiTJm+C5p&)E4?a3gA4qO(7hYD36c?oTDjlWXt+d{OIOS@<BAVk#Azv-I0mcZP2!u&DSw>i6lL{xW9!S~sYU?l#6xEV=)e4B19yKA0x@~B?XE#Xt`RSKy^c%9^!mF>s`$D-p`*-_d@gMGtohvo}S1(0&2`Z2e<u&XS#*=uq;*Jy&z259bw1nPWTg8Vi<sk`HBqd84AkHOhnO`n@U68-C2qAPJ?NI&DjiOi*8pD$CYjpn?Ac%o9x)E{x59i?AB=?f1M0r<_sJ!RVW%~=@7QM(Sd+P-$Nn|PXK1mJBh;3o{>~8qTb6=@D!1Ddr!LB>MF6AI&6<np}j88TVs3;&!g%u_gW&!R(SK-fi2`2pAe0g=A+AA)UBgao$_VRvVE!33)db)ykY=VG4y-Rv?pm+9&!RKV%q73=O1Va+?5;+kM!RP!m)qM@kFjl1(FQeP5%o94I)(ZEPLy2X%2xznoYQO+~Hv?`yABSS9nGlr%o&mafvA`Q0;fUKw+rAB!qy6<?5k%47Vq(gSd%|#-WmWRj0r-qwk^F!Hk%C?It3cV89>t@pmh{37lQ-ee?Vb<4LF;~rNkEOs_BXJ81_se+=*sIm6SEG6Wc-s@KFkUzbgO;Zb`R5i4R{iSZ>x+=YQVYu(BSn60IeNA5BXRsf5bsJ3{dqe6e{)5sicEbLqk=ue4I3Z9kkl|t5jZ|0i_8v?N=C}k!oyEqQyhLwK5OGqK!3CptWX54RQbehbJ}upNT$=|EVA3(bEq#IpT~;%w=7^WvMj!(f|rG%db78<rQojDU-lc*^k|}d<cD7sPLK;$Ene#Lc%&S#a!%|2V@;jyHbJnhf%0?mVBPv)AJY!r1dR5PqTZfbvYtbQ9UZf9nRo1(1&^$s@MocC|>QGa*jQYFvcC*E}16p5r`^hHIl(U3a}EG?^kGV!k^zg51~^W82b7CwO6N;dYO}qi19THiw()9m>$2OBB3@-d%X_8XQ;T%MBLA;H3ZZ@9I12yqT135B0v1t)3srxW_s@KqbH%ZSHKZE{v5NmxE3`XhWh`sgY1?O^DPCe2P$m-3X7h)$Ql2>W6z-@Yt6-Uwfq^C0@z98{Z2GTgZ*D)S6iGAX>EYgxiw`HP{SG~12}U-jzhse3RX~SCF$RHKQPT^A1!IBM?G-fPg`~8`ZYSU1Qx|#IRj4rtpE#KxN{RzIJ-(EJjBu+!e8oc$ar5)=-}GZ@jqaFLHh}0+n&hYUtHT<KNi^dqakV_@EVO;SX6c1K;%Tnr$Nnp68A;|nP!$-%T^hAGi;BEn{H06OChd0wTskv4b}>AQ$b<+RfLmzcqkVwOw9WZ(?NWVs5G;@T1SR^Wzbp&dwo-RDBDHgnvta4ggK;bTS_)6A8+@+%mgo8f;_Sl`gRTVCJ^daI6Hp@ncUQQB<1id*7_@11&e|Ed*xzAsfE<DsBalRzm;UmhWrq~?nOzybmZUD@OKk<fAJCWS-pCZn!_MYn?HvMdd&<}efKzp1uI}E6=_Ov4rlq3-riNkC07~+-;Pq$B2U1?Dy3h-bH21yL3E5N1ZpsOyTdHjBo{Rl3O?#pe@4{#Oyh0l<rCue_<FgtlQ^02qC%g6$FfGsMAKg<7&@Ck%Rp-bh15?Mp4EH%;hgUs?rValyHLX;Zp|ev*(l!%r`4sFKpqg2qGh;DBhFc26PQ*Jz<4yx=PhDB>_U6ZWM|7?n&B2<_!7r<@EE}t5khnUORw8kYonl_*JKM)Sn3eN<o^(O;d>l%8QW%H&BXkN_YwFztB)XMmJ%DgNv*O5W~;B%UN(+j%NJ(boR|<gO#yOmZ);lhr9O0ogVeTU0Dwo$L3MPP2gATTpLsF`F7pEcA_%*xGSqq^3_{2a#&jK$S5}}ho!}-ZW1w}0a3=psQQmyXt>D09YS6w-x#1xzK82)ZJ0XAz4z{1%C{c1VGK38R&$p^~Yg7G%sP2($`N>KKLubw<Hwp_S*F{!L@LdR2>GU=LrdHJyyQcuU^_P3A$b4X#e0%HvTflK8tC6LwiDl;$7r8g7Zqo~g<!xl!W7<$jt^fvPXAfxJD`tf>u@@(Vj85pjAEDETW=@xjfC)3}9=+sww(J{29=RM1HayU$QYTQ-#10<xM8*iP0#E0ilP0H|wyM$`E65VW1ii4@BRKoT=~a<es=h(~1R)Bw*uxC1hBitVh8g4<`g`>V$Q4FSK2rA9zBcW8KHiCO0P}?Nco5N%$affq?E>FnIYgexp%BL205M`N;8=$=VwFa!><*|xevCJTx&-8Jm4DM!?f3|}QF@Mxp}K|N%PBGY(c@BC!KR#H#b}H9+9A)?N)Ev5SRC{L=;2{dZI;HSntc$F6|$^q7V9wTDQ57IGT1=o=f#(*h|T5FNCB6eB(b$3@>p%AZYFXeAa!`(8CV8w=2lB`Z<F+dwEwshSPh6$PGEH3naAwvmLKTZh<*4{Xgj8Zh{^_%A0X-xfVqWMx17YF;%?bMP$L{5JK>SW$1R%kX<*|qzHBmH;IR|gvz$-VXm(+EMEpEkRl8(FTKaG2P7x+hM0<U=N4BB=g3yre9f1PLYD~9$o8uMrr=ncXI8RzJ4~t5inJAw6Axd1>NU_x>cb2QcXq;W)BR~QVBx77GMnvs6yKMuW0z=GgUfPiqU@Y)TT%_~PeE0cHEW{(O^K5v2{sK8g=`<%P_~D>QtbK?^FoHeeiREP4-@~TZHGNtFSnbbneN_CAJ1i?wcq=JIKrON-My?y>u^`yhE|Z``4uSEeO}|VX?t@W%l%5swoO8<Q%__(X9BRj=R=|cp11poK5&X6PHVZ-G>}+NN+`V<Fg%ZY8V(KRUA{<YYve`{0R%2mWujd{Eh))7Q#FxRPwO5cfVEPLeQTTjMyGdg)Y)qyXlWC>uaos0%XVPhAvAZ;ZGtwMqA^pQMNJ@|n>uyVX)ru3Ku0Bh5mRF;ULy1o9tV5RnfUVPR+_bzci?&?!U4lD(|EcpV3xIJC5hP_%a{*M!xbiwOTDb>Oy1$eJwZZH6HWS`gJRz)YyO7k@QXmMa8b9J!-%s=&3bKKF1i1wFoV*tJ&Y}d5W0>mT2L8-hYuO<>v&@UcF#n{Q6Y{HXlRjE|WpLXPrdD?$mR=|H?pBg1{t&P|0M4MHm9xfW-%hB1+;GC~VW#wDei<44gdh$xG~kH_LLQf3olQdO`gh;a@OrNkyL=#Q8g<wl_>y839-7^p@&Y4Zldc67-VlQvph7?f7?Yz=XA@zm3`G_qO7}u2wT5yV>SU=4WEV!tW(9lG%Tu`!y4Y&8fu?M49Hj9OAlNYlsTeT%Ch4jLzmUQ-DjRfEVc@N%UM{#QS50F)S8v0us~lDYbo^cFMxe1tmj?uQ`qpESG+MKYw~I{S=F<N}Oq&4n{S{I**I14cBa?0^PMG{ARFL?ng?A(C+zU#>*dkQ6f5}sfYPY~gPagCC=w61AuQ^(^zZtWMJ6b%<RZb*knP>nX(Fr2oo#qBWKKpX8#G%KYL=3Lva6)*Vd@!D<#D5&nERTf`Uhq8{Aw6ILxkgy{(N;>eSxl5GA$}&uyW)EA2g1SKlUS-AF4#$;X$3%o0^fm8%g38g|4%^(Fq(sPq{`%rz838GP?CNMMx{9MG695tfCZ7T_OQ5n^i(ug<71#D7^E+G61(YTQm;XGM$H70pT2;aq|B|;5`--hfq^38-GQVj$BcR?lNN<{V9#2i`k#FSg%E8!e@VjdPI3>}yxeDO`^qtq>^#ushx2!|-e)M2l5ec1v1Fk@Y_QfhLbfs^6~5_j5nt7i>&+o0AR{P?^FcNi^NxMm%nq7Ab;+cK)3FD{4-nNr=J*8)s1;0t6q&>Ki7{4I8zlBDR(!Q)&fJ<COEodfAw0U?AXVN!a#(%Hvo4<kFHq0?R?My<tujZ+mw%ubG}#Bzlh3nA%#!$MPDX_iMtE-+;Rv#W=E_C15V4DpZFKs4m-=;#%DGmWkS=MtD_C#($Fu1#of&0Dv%1H^%kD#NJw$si$AiWsq2f~;$TZX}a`sGKAg*I+0(dt6sr2&{chV&tOYjff4<VX*$>n%BAVCv>E16uhWqgQuZO3~fL-c|W{l4#|pk(KSkGNh5nlDDkp1>%g0;Y#L3z=`Uzk$2K&XLtC@h*^G0Ge3D8ECaN9ZDqo<Lg1kF6<o^r^^=JvHC+cTUdYZCRgnYJ@Paez$U*SCp<l5)VJ^&#$K0z)2DD@=3alQJrfIci{Nihif187o*m-uR7BA^Di&Zx5OF-9ugNaH{?^$+dC*O`Mh*vdOeE%f4STC0#)2($E)L$=0=k;R=O#R<RyB$mMh^vmqYZg;#W8Zv6p8?@@JfQ4^(VxIme3Y0P!8-vn)rY%)5Ld5K!Nj6+<)L*5v^z^1*`=@gOx>~XA6<6>v`%e80*l^_u;Ta@c<-e)FtLr#I@VTp($HnNseKU#=Eu3Qcs@SqJ!5it+PXjx*K^#r9uoWAsGsAu%5`63SY!_p*1_PhTv`H986zj#-NxCsl+wB8mqd8(x>8+2y)9}+|D>O>$jZM7jiuLILcv&n1`s<Eb*SOnr;ra{u<a#;VolbnaZ|Z)hmJ#{}hJ^z26jmcSqS?0D5Yg@~j$NR-PW#xJc$~CsYM|{H$+ItJ*o|E=1;oxJ7C>gp))Vj^X=~Ey2f2%;~tNVUU5kxMw&u%Pun*2P{*MqvgKHWBD+uLai8kWmIbOT@y1yHSH<gI9RPIIsU>$Bt94ge_vt&5ktwkTS)ON8+4~z<F{b&FNPZ6R2symAXDE*aS~PYy{u^(bNHJX$Ykie>anx&Aa(e`^hK0Bxik5MOD1?K4vbCJ%GAXlO|i*9jLO8O{lZv&XnmCIP>>I{nG%;lJH#SnR+C{=fehom*`Ulj8IFw+MsEd+dn$Tfjw`=Uz8Z#cuQm~@O6x_^Q%Yz}EWCxo!PsJD4X5If?&oiekH&|dcb?&OJ~*9k-gM|?LrQwom66GoclWosIOF_dW9$Ny!FsKs0{yL29O5W!qneH#(E5nO!L2B_rY>|dt5v4;wkD-F0(As>llSh`-Kk$T)QRW13jzdW^}<|-;ikfCM+VveqNVk;C$tCAh<Pud`xscs#6bsIt_g0bsg5%=BI`7y|0tbC-%D7Nv4LeFtxez0R7?24Oje8&%`~&o!i=F`PY>GlhcyUBpo&Au%`aV?=xdfvwxi<M{$(VfPFAkz?e|V2ciiE9r_my3eBA#2n+qBJ^}j!oN)EBrwkKKCR<Z@F5LW&`S;}hbXY|md0UD+?B5}gT@eE4W9Q@b6nTEd`1GXM%9bW3f_On+)^sKh<m;g9<5;Y5p;r|H=Zi*?5C~d0hIH$jhD27&c?11)GRxM;ZWV%ek%?Po-;HJBK(1SFd11$#KUs=anwO+Kr|2J<04NWuVxg?xmvgR*B6_gpu1$beyu<t+8Rg=el5QD|9COW%m#-h;JZ4D%ME<gQbd*oi~GcF+YK*CP@_7tp)luwO$*Tw7dB-Wi7;2P&Vx*-T)pr-!GrLaLfi}DqCTx{l7|Fgh2JJn^UNI>Bm2S%nk@)mFyUSKsdW##Gph##fw^6_9*m%w`6<Bopu-~cp%HC0CX;qW{_oEoE`aPIw6=Ih$PTUi$l*S%2JtV`P>B{}a{7mYmD#k|~l!|K^=uFASZnN+?}UFwCaNOTDN#scf|(3q0gl<*;79+tZKXLMyWJEw9p-H02Kw<o6@fX~o<y~JL&lQ5%(&6X6^yAPfTJ$0b-<SVTe-CPmnZa^~+$e`*l_ZDD2d%!MK?4UI*rW78Cj?BPd74em2;^mjQU@ygX&I158yQD!N-IvqXJjhKKae#>!yaCG~2-JA#+H+*(DBO^<QvZ)*Fq@EnWHdZ9pQ!;iYWi(lTkP^{Ma^?~2ydk#${e7PK+VRio`tcbyd4x@v=cmvQr5wlNL`Nk<%?*ua?<90mNxbVR#G@<BI4B0vmhfsx0AJm)8es%eZ0lxp{Qb{aSpWFgMJf?ixXPj^?UBuEdv8n6gFM8311Ege|#D9p4Ap^sla#{td#wQcV;h{=`bT3ITrW4rh1z=bzDvn#^&%_KHWJ%w?Pw(@bF=|5|BAiGC%M`pKzaiZc++$(TTQh*lH6@Y0UTW=b1J#zwrRQt~%k0m$H<B7cQueJ$rX3K`h+8<#-e-R6jvHFOrp`uat{<S2J@&uWIUOWC#3B8^m{rCDvVk9qPu!*org{iXO#)@dZ7faz>-G$SR>b%~3AKCDai`Juu$<z*fN`aO=RA9vZ{6G(!Lv==C5UWjp!>M_g@=H0h~vNE#IZnnTfz5s2Qosljp<(!AePd4Wc-;PI}@Ml->*TZl=C!yW^p&+yvZjPku2gB-~|`Y8Z_TpLvNZA5tlYYx-1<V)+-MD>$pNQ;yJ2;{(1e3LI<!x>6`;@6)gRdx6`wk(iis^>{iU2L5kVeh@*9R6$8JbAdOmp7Vnk3CAa2<9ynZabCAMsX!1Pip4?8zP0>!0fBAY*cbijbtW0H#qfI_gQ{Nim^=iOU*TvVOd36{svn~NnN#?ee_7DeJeHal~SY(pWFRCD5;)kM&$Dz((uPl0vZ?^t!O0Xfts+2eNWU`Oo)*GyvC7)NZis-ibRbk?w8M=Mp<4<#YQrsV7O=@QnPRu+$0xZS%zjCf&nr`*j?J(xxf4ndr;C~gK*&><ONMxWo7<0bb5VH22EL@-=5v`z`fmdC%QFGw9WxXFqp<F+*5f}CZEudVm&fpOJurSMkZU_orSDXJiu0a*_p9G6$q@w&xO=DhY?i+Zcbqjvy>H!C6J*>zCyU9R;av)Z4f=)W1o1S>@Mp|CWk&qr3z94C^oMg0~JI%%)$|>$W-)wWK6>dhp!{a{HIoajoUN;`7H<DhhFw{$)zx|W!pdZB0f$D_T!2U&d3h}yN1N4*P!=W6F79u*W(*yzFR<*=h)XIuj%5xnJJT35=8%cZU0gz<_oDln7c@rGkM)Ue)h^=*Vx`0!@KhPOy33$unlXZU)^JAM_9APnQEJpiiuY`)#tMoNwBe*UFX8(6TJ7CG9H72Y|z#SXR9e~q7SAj)%D<E@@093vqDwI!|l0~t?RjCHHdYwACw*3kgkGtLl1y;2!#dzH7pT&dTt!68K(rBoP1S>!8-kTo%m3Hgji2wJrj%F+J*XS=A8b(=MXev^+{+y3)xQkT~n%z{}&9W-bv;TM7<C+dxlu$g^fK{bPETg3!A+T&4o>*Pw?Ks-LD%qeE)Lw>@UNX9+w{ldfA+b9s92we?An4_r2WW{a|0a_}yEaS+2AtpvCV*pi;T0qNu=wozzIwCn`>LCkY8EE<>R2b_R@=cRrPsT*V54KPb3JL0w@9%rg+YK0^;JVU5;eb}4vFTyUmh+30UfYRp=qeBdveyI){7OuBCW$SC>n`bAEHy2px4Vky8XG8G6r8Jyjs4Nn~2L4)cm0Z2nmf$lKjHLztincX;qwUvWkn1(p62ih$qW~VoBhdSd{PxVs^@?W0b)dMP&h)*cTH4M#4Z9y>tYvmCb1O}*J=p*W0b8$GpGuUsk8OM}8$}%^wCBqo0%07O=u`R}e@$nM$ga|R8;5*vXfLTrW`32pd<+j(QXe|u-Jh27@%Jp>>MYJ}@t<lmzRO8KPy=AM>gH3mCe(T|y0~4~usjjEgsJ|OkR+;l1Pr*v%8!gzRE}Xp8iZN7(m@DP1lOv<vF(EK(Mp?vHb5G65e~%E}Y_PPk+wI9%0U5|^z+QkhZfnLKHgnw~LvjjhK}V$Uv2J#j5hzi8yx2mY+QjRLdt+i7@$O|ZmSx)bYf*iZbzJyxOyVCInAu30BSaE)e;hEnVQnZ%CJO%Hg^1l)p^^hrp;$Qn!dI+7ph9!?<#9%M<*|>wE1PoYdClWuB`8DT8rMLAE*-0_1$Y|a=HKB!b1T;~IoNIKh}9vGN*b9P2d18@%XJvf^R4nIZh)7?1tcA^5($f~4lmw#02_vNlY6veH6xolE%XB%ZFmt*lnl>ea?M(?vUMZPh|eVs7#gKY@ml&<dB7w()Y*Z$qOQ26POh1dDV7{$(S(j!Fmc%nJQlj7{NKPf=W9Z!)X%=TkKyxbeI#JLmHO<}b4|+I?3%<u<%;r8J6atjwT#b3oU{Uqb`P0Kn(!#056QbH$*chV6U!Z3e!;-@Z%8nVj6+ZT!xUcN{w`p>U!pKWrM0M#XwHKeNCLW3E&?IHXE$QP081Ig8<8kLpOD9~|EBl2A5~|dyvtP%)csPqiPazS->(Kg%%a%>L2>*?{rnvTyb2IfpTL&97Vzc8EwfB-1I*c#LAOIs%1Sqz-}Y9LymgS6R0Wr8sW1WR4#o)M6?Iftv$}t6l<6g_b892zSkd|^h3|$DaA+H#Frkrl#1D;2&T!pJH2c$;l@j5zP#d2`i)@S!zx^K{AOAYBX?31~=5YbPkpNsDpS4K#V<`sl@mo!}HAf>KWj97LhI`N3fIA#o!X%E7vp@S@4*$0Tu_x<dk)9yBqU>{Go5tLNEskDmxM6cnJ#%F1w?FJ#p?PyPx-(-Pvjy|{%GaP4FBwwc>r)GS;I9TxAZ0rZKnn#vdU$3*9-Hqj0|e$Jup+_-pn&`zl)jA+EF3enaqMkcpx}VxL&o`FzwU6FcCepEvN$0j6W?QZxj@PxEjZvsvvVMrE!B83ZRF2_uw3b@drJmXtbSJ+>7QASP?3~ik{Z|a(=CK7p5Gc*gu>B_{e^;SZDQNm4n7zwF!gp2ABPv<?n)XobkRA56L|w{GQ`-*Q1weB*4<DCxL3Fa2hjGuvT@&6DH{wd`#MZiy7+v$g}<+hy@6k&hwv-z#yZmpzph!@f4UoVPa8si{W>vVcLBCcPz;(g(ChMAQP5I=$mS&+4)>(-pGxZI0#f8fZ;oB!dRaW34u@8Y2a9H+zf{9KIv-s=@lRry6H0_Wz>s?41|<rN!mkBt53B!WR46bPglR*k8I$C!<>r1ooBZMO58D{Zrk^C|TQ4H1;s6n1dXHrJ5{uZPtZa_0-oA*^K$2O59-$R6eDz0FL_}dH(G;I96&1m#ayw!s5fFa}V^;ILKH?H0L@oq$Vv%h@a6t5D|5Ei=30L*B_1Df8%#gwJTGdu>ON?;VhRNKaYf5uCEy<JZw!vB9TX<M~I$~h!C(fOwugq%}WFib{v39Hs3lv3UeCenTGVpQo#1X(%um<Ra5k`5XRssapOJwoM6UfjDz`cJqia8r&h&T}sN#D+mo2ZVUy;$LUyAAh_eU9&C3D$~V`Ez)kO8+ZXl8eKug8Ot0F0<Zl^5n#-+ut`z%ottAKLFf3u-)e`M(?2J)SEBV_BqjVsA{s}^Y{h!6dMZ7z>guM9IDKroLd2D<5b)v$X1Q%#@4w+eBP%>avuv*I8+1P*QT+uea>jjpL4w9&=N^}Y12Op%~!&rcQDGCTN6&XM=D*A;7#>bv7CV6)<xlbC0jwu#T<SMlT3rMa&<+F5*p_Z{R6~=!CelrT~S&E8_~#<0@y`3s4tZMjKq;}<%IQU^rOvKylBn`5)`ep$q+M14~E4M>U0X*$FnqR^}huD@Hz4svC8)pBv&YtacoJaQ4+-JK6UEysbP)IzgJpO;QyLP4{Gch-v$@W#;2$8oX(*4ZdKfELJ!s#!Zu^eSwdsnq~cfh9XC9W{*2T{66Q;uM-RMH2aDbJL@}(%b;Af{VIGKVMEdJ`^Mp7mzH;rlEP0Y6JrD&K+A_QBC>#N&aqq%-UDX^6NPpr09#o;sZy)n@Wel>z=f2G$=*IK%Qu8zRst-e&`Cj9;%zT)t%$<aS>omNGd4DFucni0rm6Uk$P(c+A$F)I$$A<mN`mAt34|(`|@|0>VDpl!&csPq&!GxYVSC=@Q^Aj0Y!|YG-@2p5Ri52{F7y<X>xsJW65r1|khvi4ALTaIC8q<P<RrqI+LEBK>!TnT#+JXD&J3%=#mn-ejOAW2zRH^nOQU)+sQXYYqH}xcW0GWG~B=RY$cm&J*fF7>LYkxgB9uARXe{tWiEwRbw8&6?qFI~Jw?d7sztpI<f?*}+pXqCCvFhp!a#ZC=@d_o54gZ(!gvf7*r-(h$|Ex@B)Y1^Q-?oh^fZz62FOLoVD4t^KsW?qW0Y?twGd6hr%)d0o(cs`gKoAI@88hk3+A0ix(0(r?xUGBALf>5Me`MucmMc&-B&Y}32;$ulNE)WtMrKNMgh-ZJ41*8-8hk)!6dkXfj6Q1t1Qh&fXM*h$u1HePd>tG|okHsYf&h~cW;w+Nv=`TA}cCtT=Xg-FAas|slKdH+1O@ZYXC(?^5l7<0Pp8}yOi;|N!r8b|}39LFv-2me)GhhN=XuNH%15v%aP|!C2e!n)pNW1a;TO;^vCMT=VlC)Jk=Gnhzs&N{!mlVI#sn39=85g@jRKQY|hu)xaTA281n5TjCZMD;6Jn@(KS9so4d!yOJnaGGEA0L`w)1ZeM8QJbn>ogm?fk;|VuzdXh?nLIM0=*voa89_8srII-1UC4Os9IB<obQ3WAxb0k2Q~|L3#>2ls}K?`{0uXF&$~fGr)2mrEU|;SjotL>XA%CU3hx^kVUY6cO}gahhg?%?59Z@w#nO76+CE(lyNe!VF+3lqCN3$^za-{-44T=smXblKp!4mp^9iisJWgE2+bcLLOZp8nwgY}nUf>O@YM~y7s*<eDblEayIg&T^LP2N(8vFj9@PG6AQd72jzYjC7zx3s3qm%@y6pZZP=+z`M(r!N1@$P&_ZwRl-#Pvy(>cbI+%eeFgTx6lH6x6jID$fD;RmpG=&}$s(x10!LP{hax<K%Y&NTjyK*+xT1`Ew=qCsY)LOMiNa4XFXy%oPFiHRMkN+T%&W?P8^7=p7jx;ZW9wLu-0eYOo7lUF9W{6jL+1I)SSKi<nHs^0cYz1)=&kc;widjC~n*U_SH^76-Mv60xUrFB~DN9!_PLo66e2Is}X(92QQ$r7!lPuJ+1X#FJ7i?9cK4`k<;+rJ)>8;x1uQS5Jbpgir}M7a20x=6s_0tC$4{Bt8Y-ahYwFs~=1Jcxejv4z#&YDc_+x{*2rq<aUm&E%S{A=CvQYY$i%*r&9SqOTjU++RXu&4_s-%pzwk6F@!Y6cSrl38;JDUYsu1mBh7zOZJjUo6XLLa@LZNZh+OrI&O4(;QYZ;UwnyfjSmd>!uI(Qa!%Rz717rP*%Unq4MY*G{u*K<P${JEitWLWmX)(PGyH?5Xq9zHeIC`I}xCieYo8a|UL1=(g9Spu9)wfI!sCFZkO0;pEme}vi5-{w>5Ux-Di^sN&0jc(&C}nfcQAZ2>(0>mV=eyhL0_MGZ&2~X70h-6(amm^V%nQzR)3=8;B`=$0s>ZuT!Z{M>hrhZN+?YB^UHxn%SecWX4wXZrb)J71I0>|^az0t9zuktcB)NAqD3y+vmfh!O>UpTUcX%U7S&}ac$MybCH$VXCiHRUT*5FjQ78Md9=W)M`*vV@Rt2<mEue!1Vtb>5Jnd%)f4elL{eU&F6W}onN8b{8vNFwX8R;o}QnUCE=`NGkYh#D?*7~Hg@@#uHgz&@6nh%mGDondxlB0$&r*zq7R=w^CIZ|EBB;i1GF3ekdW-B%6jBMKajLKK>cfp0uCGMNZ9pXRhzm@cyzo35pjj#KOdYJ2YpvptI(U<e<(si2pvV5;;XZ@ZdKWxS&w3JIVz@!iB`T!FT8+Jyd23O~koNpY>-FcQ-^5yCtcngZhZYqk>;E*jpszM3be^O^pi`^+b%f^yE7RT7<g-ox>`#jvIgF7bywL3q8$yUCWeZcay>?)Oi-YbP35^*EZEwl8|LGl7hli97~&HrYMZDl>~vea6`p42l(JPLTWbRVuKWMW)ag4gg>scQ>Vq1nZojlH;f|Q<@a0fzLcTUa^F}7#$Eo9)~aKOgn{4(C8SsUY6qZf+}_}7nG9B+^i-#v@D1J$I(&^vg!QK!yU8wHv^+|;EV8IR@JNh0g|c)Bug7o77;E$zt|6dDZu<?oUX%sZvv@9idSH5tiMBgVDmkrF?vV$cYZA*V)JZ2WWjFrF^AA{YrfouA5E$T_ta|aq@Sf#$2*$;xE~D)cYN+1?V^w2rGb)+2*l!<2RS2Xc`Uw8?zOq$L!8E?;ovCZwsUmoBZBHbEUuOi&)s+3Ucvxq4CGSUT$lDNVNWqMYCs*e(w#Ksy7(U&g&4Ts>aqzG>c~<a(92nt9|z38t6&B%@r;b{RJ4M9`aXNZdYkycuNipC?E+Q_w0i5V7<+!El#j!g0SkXc+dx(6#UDio2!+NgV-xO@=)5m@aAMJkAq3__7Zfm}=v!)Wfsjg(+AA<xJBM`6J;G%eT1@Vo;N6E7b*9p+0{B=Lsp$#aY`g}d<vUjuOy+EW$^*Kl^^1;!?NI~++Vaz!*`{NapfUjLo`fcsXq^0TTo(;E0=<<E33RAHX2n6X^RvUcY#8d0T`!aleB?s1a<c^1*jqV)h_pvgNg0O3qsfWkhD`=v2gDv)%7U(&Nl@1{I?S4FJ78r&Vin4*p8ro5YcZQc2JtalJ>6BT<*3*rFnQKWg-t5qDV%-`>7pmBAX5IK8*e@;w)zou2g}BKQM=ft1A;P_8X*5yswY@sJ;q#KeohYWvwq|8!<aww7Kz-(?R>n`QOu<Fx>@-FH9k$+RA9ko4n_$Fa)b4YKyV8MYbfP#Fv2@<1_lvlSLULz+l#GdC7ZR22biR3TMwXf>0rgQy##V1OZ@x9;MIqTV*Sdg1tfhvZdY$P#RcqDPzn;q(~`<u=1@$_Jato;+c&##b|vrzjWQ_y*z5dkKu*76N5)1@QHmTovb8TCqTpxz0=3$y^LH@!4F|g-b<uJ)0UiYl63WUtDU6=aqhTRYtZExTo@fQ7+Xy)i@`1I>|Cd2Lrg_8+HMD=CQvLOyGN&{733txhNL$HF&WU;~ZXs-k&<>t5tNIo}iM{0w=&3?a96I2tl>t|Kf|^27Nq5}UD`Pq~S+sd$Pjf*SLXiFf|FJ3aHd?Xy-cVNdN2iizoIqH<e6@g++hg3ERMY}i)D&K<=E!ZZ2`AdLv_YOWBBl0yCnGP|ac(K|vj0>P<8)4M8n;I-Wd^`u+tUuhGO#2JG<?oNVt?#$6A863feW!aG<zk^k?umQV+I>VfIgHE8qDw&A=!jMrAUDjd00k!FIvIgX@GPj3<Ku&p!1>`VPB{ZOIYr|Y7NSQo<z%0{M57FjRlz>2)&UBKN-N<4qkzVRx`6)4$XT731|^2ptj;+;A@&kY>I96{Y0R`X>)qLUnfp?j)fxJLqjjF#CaGfKb~jPOF38tEKJaTd0m)@1~MkyU(vT}H`J8Z#H5~zkpL5J)qL&nCbB6&^9yiyeE1erg5L;;@Vw}I%>Yh4?V=z6t^9*eT&!$~Pvt06k4XU4WkK3MNtla{F-yv}Hh7Uekk>jq%QoquxX1vaMef7}`{!!}l75_K&En_crC`4n9=pzc7eW7EBW|kk%1kIiy1-Y9N`s(ifgHLjRk_B386XG?1}Cu!t=;XMi{W#Be-Pm%p%YG>&+24S1SxTbDS$J9g4XsXMJ(ltG$1umweQn}Iv)0@Fp=ti4UzUUlNhkupER7P{Pib6V2@`}r^4c1kEI#r(G@bbwECWcI{`7|%GbJFjm&I=4-vIXJ9Cero>v-4JbRbOkdZ2FV(r|r{G9M&B|{;$wr^c63gW+;iyCON@&beGuBQX0_(L^<AKrqQC?uKs{q-W_u(PCBsjseO5TgZ|UE2Q8c6Rao2lF>@s}Wlm*xqRWX2VxZD&VMw0a@%Lx*cp0{L;+fEK|^817w7_+slFEE=4kG4%U9=IdLRohv*;zN?vySs`mj)OH^iAFJP4a+pMa7ad~9dpp1wy@g$v07M<ouYkaoXn4RGPW1Oz>fm3a*nv~Y-c>|~AlYDYRWthAk_)NHd<M>6kPK})!dSj1+sc-<@LG^ZSGB|nznuaN5r-|KF4i;gJ98-|Sy62;r6S>DKq=AjwcBdZpo_n{-tL6r38p1CR%V<OZKIXOVEFv4FMJ;JqAUAv(E>j17wTGSYBOvz0SF$E^?;8p`(^udH!<}%HEf0wKNmp6#Gr<=g_2B`arJ$ri?(*I4#V7q=n9{!2zR?SatYVHOAS3F#-Xj19F<|B-59A>cw_V#Wu*F|4-S<}jbzkyt$-Wl&k_epSsxSv^690-7cNO1uBJ>wnHwC2vus+G_5<s(^$4rm&obZD-c^^S<ptmr1Q+-wb@lOd>qTtBOg6Izxxyeh|-<bgdK5Us3p-10s0RJg-b@hWO7Y6wiE}*Z1SOSEnwB*46ZmRy+;qf|$lWHSqB+$sz1d9j_AxVlHWT(vzxds7ZURY}|GSR|igIUtVjQlzu^{yzcc@-}ioOh^EEHPw}8`7H(`W!cGE;(N+UkzL)Pk?{Ru{mEdK#0j%;%tz^^H2t?fLsBk>)k+>eyHohlMo1~X;<tt?a@VIuVbrnNFv9Bjf<>^y!Gr_CPKHnV8#fX_0{Q!?42pSU@QSve^H=G7c`QIC1VAQYh4ZD9Hspb;Rkd!xp`2whO;Ec)b2MC!Z+$@_BYH?$PYQ&K9V0ZX%D|efLiWZ!y0I%-{cntNx}-B^q1&~1YjP-PqWbzxP1WHj!Z_JKbVl<&YgzliZ*R76h-MfgZ+=_0=U1Dye7QmpCl`yo3@`0XeeXXn7xZROr~fph_E;kWPMV57#HN#Ltb7y*I3qmM)bptfq6=whQ)nq=i_h80wNa)50@Gz0eu~0q{+2x2X?2(&WLMFe4|m|Jbj|N5F7yqsNvo$Uw?S$0BN{l`J(EK46l-==nvi5tO;x=6)&cE;J+T^9GWFg*vIT8rEkGtc~{^9dBGwV{Y&TGZ#kDSvj4mf2$iy_fog;U07Ip0O$sEc7`6?Tfp>p>M}Et_qQ`rxG`jS<lCa=A**+3>AS64vnF3uOXRwPR{9322#uxUOf`$DYg$)YAo(kvTO!tk#a;AiD=$o{y{N6DQaK$s+81vU#M^4N7t?V%jdIIeR=-pccVw1OiE(q;&layFHh5#5da1O*PrGGeYMH&Mj>iveS6j_p7XuPeB{)tQx#!Acjm+H0ZrB*&CIp9EB3k}UO^*eGVBTFl!(421q0Z5s4&taF9FQcS5leg)5AJ$+sKaxk+4tVNCH3mGJn-{2TWj{fpbc);`t-POHnkxlHwv-RE2^WO?p5hP(wUrE+B$glDS9x9Rk;{x6A*4zQmHHUn0`z3cU5F`gpYudbd>JZCeXp0m5nxZIR*qyn+D#&mFGM6rrZnN01?`r@%eUMku~v#F1f>|!sp|uLKjIYphu;u!>!@T0Td$t>gi;)@)yPQ(je!O1I#HX9!|zJQ7r~law=KQEdE6QVF+dRAf*_J%XgXdnaeVm1NeCcPL<SbsUi`z1rjvZcOz?qE=mZJQeNqUPa;6c@RrdRhi(6#+VgSUqIWEV%=P*DnAt)&hFVKDu=0Sl|-b1^RR?9B}3Ci-L#kkaaY9!bci6mHeyYn60wCgnVcs}N?4L<Y-5azbMk%5N_QSe-0Xo~uE>81k%WR&qsA1ZHkJlEuf8yjCJ+a`dJhUEAFJXsc9!zrIG)*>GWHlOkw?>A^vUX}42*DzUDf%sO=`M~%R#YXxxe@PpJQ<FDxe8-3sN(3U!IX^ctTnLvPUi(ROdPG)Rs6yP5Z9w(nnjtajunFizxL$f;85M7xMNY`T*~T><+a9$L@3X!`Ed<TCicitWC>J*4SgUMXrBUEt{Tj!W5OZc<0Y?tF@}D%4=z|c%2oLNlyjzN4Js_ToHxo4s1j>M?qX3s$P|A98e@ehiGSmJY1O7%Qx&T?WR_uA+91%CGx*DEKo+9v_<Xg8O7o?nhipi((GXF=3&>K7#;HfS=Z}>NMyb>nW<+Pp=shxhhq5p@63GY2~wcIzOsQ;i;<-_P#(>l-JBjr}{8C_n>pp4TMr{?~F3<r87&Lbg(biYU_^uv$oWk7RBcWANJ;h+>|0H7mr74cys>`;#g31atA_1zP6GP79g&{0tQ15VBT{7N8ZjQ2D(S4fyFT1_`j;JP5}QpNFg_$?j9;4d_6)PdMt8Hbti0;9evsRTqgshLkgC-87c?~H7N%5v@$O;fM+87u*3@|GPWe?H&Fo=<-b$_IjQj^sv=%8B`d;?QjoeM&C{0l~vpr94uEA)7-f;)lnw4zD^s0Y;#7!xuB2eL)|Wb)vzZ{P+$5>;-cXoA)`9->{U`sz}CpBdwRS7_K-{Q-=&ueFZ%Ad<Lm%rV&3X!aHEcW<_Uz*y?Z!mo66Zkm^Lz2DMH2X!Tt^GtYXj0Xggj$0ap+vQ9b##lAk6qQBAqO`zfaEk_NbC}{ZP=uICjLvLnVtiPy)8x!lQxw<QqYhr#}vQu7i`Mzd<MW228XLR!tQ0Rogj2n~aV<Xwa^mf(ZX}_hA*ALgXEg88`elSFK;d0L$NIE0x5*>Tq@2ZxdnMw6SGCBso&Wlz7xvm6kJm)owW4+FPga1Q{Igs?Dt8}#5_k(d<qpxDN>-<*Iup}D$kPK)J66n;)lbw!W(Vj3-^fxFht%(Wi4IiU)SoNc<aU%<eagn-~UBUp<V-!f`!Q`O8Gw~QN5%+mWi9?}2x)y=+JKS7Z%g_aoG46Beew$NWzc_jFUu&bJ$sNj&Yt2^p?fz4i#0qw9(ng~Txxlq1&15RwdR>U}aAOl<p0Hde*`mV12VB#a7g))ng+fAGiTJ86_I73^eL;kn+&377>oJ9A0)`FWmsKzth#eH{XVq2Jue@-0WXIp@jPMxUN>+nX4Te0>hi<HL#6(FE-yxl!SnEo1>P{=YnsI~b$>%N|s(9n@;Df^42M*kQ0lm-V=$p?ZB2)A5sAp_uZNiaCeKtR%<4v@_6p25Z=2n|4b?`!_BtawgPtPoB)*dVe(OFRI6?-rgb_GVh$wP~Y5x>EvG_35Fx`=Ie4S`-bc<0C`pxFjz(9q}ufNRQcewu@yQOKi4$!T7vePe?Yp@=pYkrEiS6wC*tz?m>0E~2O5iQ@pXdZIKQu}3}yikmTXOB*2|c$84rnr;+AfH4gf(LVLm$2)cqPD%Zyo1#IHQxn5kgoI)I2No@pAJ%cnq0I7%2V5)6#8tPf*@aCI)`=QDDrZs-N0tFQn9v6@+f$aI9LMb!L1qR}0{4c6U1Q*bhSt(DJf&3K4FSrF{b5KJd-SjD(Nm)iN4EzNl1g^j+X{QA^2(5a-Vq!wD8VkAUY#|T;aPCmp(j<;(t<63)mrPsg$QH63t322a#xm8k)UbQRQedBHxvT*fbI*Y+bL5Ctbz_Y@k{A~GTe5Br?3^!ou+uiCq>1X>Ta_vrs*0Az|a=Bgj_J44;*JE1Aj;QbyC#{C$<wY{?wNa{;hV=eB`J8q5N7i4R{GzEic$s?BWVs;AEVySU{LhIW#vNkm~7@+&9Jt$h$djS{~+B<P6^vbcLZAf6Zawuq|fbuPAi_{=eT#?~p_}wG}j!Gh_%*HXeXi@Y>G7MxnkS@t#1*<3jtMLPo#o{1uKa@cM@OZT6aGi|jrb;k_M8ZN4G{9q%~bHS9<R6FYyQJ#0aGO}L;j!c7rOfw)>Tzqsc1(gM<6{o&bOR9S+0*{iE2)m}6Op(N_yPJ2bh{iIFvm=n+5cH^tP;z0DGF5`|~Pa%OIl*GGo=t9ljt#?Z;qELtN?a+J+m@WOUyEn}8GB~~_BouM=D0n{c3PU={mDunV5=&?HNneVjMAr}pz}jv|kxjJ21yVWAym#&YXt4G1@>i7@QZX$<VT)HoJw298?kVh~kRf5k%Q)I|R8t<!J>T_wHdK}g7`OsO4?{FDfKu^%b@is0+WDd;K^Uj~9v>N@XZB-r(PQHx(2frTnp`HtMUdLwCTjn!kDN9gVoHTs7VQ!;n?jQK`Qu>6PNgyVleeO%7F)KiE$M)fsDfz(H>ltFIMIx6!ewe7L%H+{5kqb$;^%iEV~=G$?_CfSi5wsy;;DWyvOpz84DiEGI?zj^9vB*`E|!|T=;<tOHiPgqC)fiL9HMmn@N>g`=NX&9)5H4VxQubOhj|qOryI_vo3|M+lJcpCZq^_NTe|S45T(8$d~9IFvrqW<wQN3dTXMky0nD*KU2`dB25t`6>kHzDI{64DO%PMrmzoNILU&(^o(q8RGQosaf$P?>YKm3a6riKD^nOWl14?B~$K~}V99D?vodd1IKtp<;M(>VxINZn-1_<-aeRf!_jq7SC2eJydFI2Ub&tj1vOTQ){%m3-$Jtt#!idA}x_ECElis)oN5USN#K!9WrlpD`0Mk&oC&`Xu;({9-fLHP#XR=jQvt|Xt$=hGyloe2xz6h9>IS~1ctq1=p3(b<K#o=~)?Jn|&=1}p(dYBW81JpyjdTdFY6Wa^@x#NUktHB+y~ezoo(y1$Y_72NP6Jf^RZems&`iVI5#MMtw_{jY;Rs28%-vM@6Q)U&Vb1_K*n21)9Z`vh#C7*LuJi*MN?fQ7k3_M#$)IrUP87Ma3e6PFsg(DwHy0o&&#ab!OtZH@Ui1$6{7WLRa!uWfZS6OUlHsQz<lUY=RZU$U0LbOu;9dB`ZPW^jZ9p1I`qIDlGZE%T&Z>h@?PGY)iTorpdyPCw*bu_o31x#y@B9}K6#ukvC%ji06i0umbXyOoS^F4G}SIAOy<&>NS$bpOo*sblbBtSBcKfjAu1C*(`vD5u^X*snW1<+23p<Jom`R@0*nwNe2;rnkRLV8s4%HmO~|nyT;1xx~xB^coTsBiQw0_(0!}Pp23_%u`+dw}(Lu&g`7$E7ho=d{=ICJg{IAoE19K?vYIb&N?&%kIFpQ>baU(o`W;KdM;k@d07-%g4(sX+kZtW6U`3+{%NksAhLHjk9w>A;tV?iJG;9+UZ8jZfT!DPU=v&STz0ekBzw92^l4Veo5hRRNO;JO1;rXbDb{%Wb0GkQJa16<MWe%qH7;OodZ49bRlMTU{6ZwG{{KC}a7xmGk#3`^Gv({Z6_j;kei1&U@Suv*%LO$_f<_76N6=tVOK|FaKIn<9f}(Yphu90QVbV1kTg{Lp?R7dzXNPw;QHuaeqPETGC0$PiKK*~^#=HEN`CC%A+fBVQG7Kz3UOqJfTXBfJe8Q$Gi?_}|Gid54+_0RS7g1rMaX`}u$`P`a74jQe6Mv@>-HBX(@Q0va#nMNCSi$8hE=&ONq<I?^*5TkFLdJy9Iwo<+Wf=%r*}{zGV!dnMNLOL<2Y`2%0Eju)0_}<>)|gj98D>zP807J}5wDcTrv#OZ7TkfiHW|?G6fWFzH=^Ikv(o5y>>H9CN9uRb9d}gKASq%aA5OD4O8Xr>^Kt}++}Zp}dIaL#bEfwv{vzMQ#IhshW=T_xjXFu?7-wdau`u0h%^W5K{8Co}pr@gd(`IFq5ZMQA5TITi?mpRu+VQ#mAN$+*NCqSMxlOs{VpV$j&nvy~F#P#9kajE=nSe(kxJNEr81K*_tMZ<(7ntJl!Pqug-w?H!4s<<PTPM!jwgIdCy>9OW7+YGLKB&o#vCgz9##)%ofl_(OW&%nfFQAC&@AaOW{oj2XZH@Yhxt(NI8zCjBSssZZEdN2Jdzo?qBC<C3iV$;LQ^~NLVdav-O_d;Kgg53Rzt`P6TleUA+rTYMRqSl_YkSI*gl4nEIZJnq<k0iO<<W!5MSy-P+Ly^HufoEA&k#(I6VZ*iDy!By?}-oCPzew5W1IuNIGze`_B2a(35kJeQ=hkEb;A6L3&Buff?)dm^aCmwJU^F2n#SM-1=J<EZ3WlX>K{&Q#Usq?b$+)GrdmxCsm?zZB9wHp0xU#Q(cD~SQPrUJv&T@h!k;ol42C*kufP^0$!*?q%?H&CmF^KTlG;<LR-KaT1I_G_rsRv4vw>+zM(wq0%ohdG;VN7nQ3><_L$On$t-oR1KNnI}rS2@X!8#mIH6ZI*0+a(lcs(Ayy>L~*5;8EAipTm}HDiD<is0-HWx6S(a&Xm;M)H%9vW3|{--u;l0sFfO3Xy@}6cn=lkIZ9GR6`w_gB@@7Kat!px#GQ+XM2c6%6z8FkDXkhaQ7w|%rdB63DWHjfd)F0+C$i&b{M37)Cz2=ebfkdN~~4_9kba2%&{b_x|g{m>aVaR99w@+LAu@Cm5(j5Ua~CK`Zd$$ne$2ivX=M1_&hEUmU0h7Im3S2$X8Bo<e3HYrPEK)0<FTEBbN*Kk0T|Zrj`X%mWtA|PSSYdDqU_r*Tz`k`^hTtSWb=H@6d8aZi1w6Y4<PI;A|eZba)v?sPV}C>GRv;U!?IzcNSi<`CtmXWK?>Y6T@|CSq25TfZ^1Kg%F`Pnc4ILMs$*@4VOoCR;~qV0sF5l^7xa|w_iT_{|gk8I~uIn3p4X~N*6?B=$M=Av=`!!)YiLNgXKs6P?P7rQ&qtpTp{WKRVxIt-#XNogEFeSver^L15jwrmcDSi5h9F{id3eahqAUA0ZNfu7I^@YO9~@uA%n=u<v)2~{w(qPs>eAzrmJLF2hMQBN(RDtkVxgQAEe;O#@~lNIpu7Um)ZtAN^3)JIS2cz>9H#N9$#DabNIM3RHGj}vwW26ogM}|GJS$$hY)G~vS7nM3g!19{*u~{NpYTG&A)(JK^ggG=3rRZ+bs|$2zuRrjGh`e;K7r{=BUTINuY7QUyrEamg}Iim$E?q`Y$q{&fD9ivO(p><6{|ZHD72wYm&DssQei+2k3_S3tBzHW0=Wxo$p63BcIc`@SN0Unv6yml4tt*mq|=&z;rEC%UA-C<u!gB@71Ae>ecOcB@f;<f>5vaDP-Vqd<c3m6{tzU)EYZDr}Jf}cgd}M8Mf$F!ei2ZnnCpA%iSj`*x15_ObUEhYh&x})7Tu7@j!7lM)gGZT1PYmO8onF>7t^kRfj+!=stZd{464ZfNTS5o8c#l1sp69)A5L8i(a-cnZDu$;;!mW!%kVs(-c1c^|*ii37iGqs7!qYk1?aaaO&&a`Mig*ua5&{e*g|WqtN$&;}?*o1&cngXf&O|23d_aRmRsuI@PRC0fokE{f#_@?ZucJzxJDz&euI5Uz6R}N10OL?3y@BzaeZ;;7SH=CIK~90<b&*9?Hk@p5BfFVP1CwoxUri^~c@pAEkj<3AGjjWX~JjnR1!%*iv44t1NU9LniPI^+{p8nHymEa?IGc{Dco=`hpe^K20PTuWjUq>sUvqgQU+h8ISDcgzwgWF`Ev*vmn}QI1R{#BD6vI9vYBF$*x>MTPex@-=s7QgDA#gFdbnR+b*BpQyn!+AYQNA+%oYc$-Q$X3-SRKr-#u;Ed;4eY|Oz>#0QgqVDAq?Xu9gsRY9$>4&9u2Ca#umn&fq`@8~@c<=!um5B&Ww749+CM2m&A5$Ru%gh+WBteWlwA9}F;%M?Z25Q0j~)WZRwUu$LBD7o<^m{OCTv>(U2Ajr=`Ht3N!>>pm>ZVi&{F{p0>isoegG4RhlF3uy<s{G?$0Hz^_=~AFeTp%cY?&cu}`!HIfPazGZH-gy=Rkmat0(VgSk_Vu02C@O_0j^v!D+Cttj=0Vb|A5b_d1_Og-VK{dk+YYt1al(^BWF6HuQ2j0*d^o<;jwU>BOS=EAiDWETnvntz4yKy=aP<qzJ;0Hez^F(5-*D{u}CB%Kz7G04A;k8c}L}=ge8+DQ8736ChF5kSg)V?up)P5%dfQf&$Y8^ZYm}VZu|Frr9i3j<p)+dK;h5~D;&^E^^T~`a1l^$X%$)b1w~mzQUW>rQ6x)bqN|5S0Xn8`-<Ql%eGyj>qJ(p;5;n{Fgcn^D;ejYR8dSus!qe;%FB&2;Kj5M0u|496B8&4gdSt6{MM?iAM~_k0h>^Fbvu4=&P5bE-sAN-pkLl4IctidmXH-^ccZ?PI=<eHctSZ>Q_&HI>`+93ix^@6@&}Jm`OLJo`8o7F~qD@@~i=32p9`>DN0~fFKC+)18B%pa{IvDbnqfQeOy}q?oG?@78r^<5UxOLs(J7@r0muDc6;%bS9rXdF^EiO$qrdUCZUN*+~P=s_u?kz@B@=yes-(iw4zx<}iC{@vig1W2-$7EUq>3FMQ7GS(^!}^Fc05Aecz|o_?HFrtTd|<KPh(CGn%k%0SAY1%f{_Ya;9g#WV#L+MK;V$e?&vmd^^l3oSQK{3TfE8kAAc>EYcG-rk^;o);l^>;)9Y-aZ^8xXBcmv9=)SPrYitAysTH&DYED6h6?iFMZKYlrgE^$V}kL1yA7cN`Vy2TWdqK0Zw3~Q>}DU&rqUo9K_NBAFf-AcF79oSIwE)1t#J^zOjh-Fav9$0NNe-HfmDPqB*u)j;io`B*yrHtw|0XkVyrV?V^lEcq=i3iDL&b~O395^Ht|FBXWW{wokp|rHS@1bLV_cSh-gjYDCA$(Acr=D&mmsv}uW+5ElOJxu@t;t{yg@s?VISp@2I5uZUW~Zf?aEXgxW~UG9n`LM&kqP7$X)=D#(4Uv`!5zR(Yj*$S56bbJM^$C<TBZi{KHgHjaycSjPjdcxEa&=CJ9`A=bgQo+%B0vTB%r*pI_ghY{1p<d2ir(5{a|wH%#p3rTu%L@DOIMWmbmMKad@|YL#rhStR4|Qu!!u7{RP@YpwOm^5=$`*zQgXmukV`y`{|)3su5+0NOOuhNN4kHWg$}!7XB$3YiG4O+SnX-Vz}?>RUO9xa_zCTx5&Y`3-8Bmf|O$Z@J6tb9r8no04Yy#CHv0*Gt)THI5ZI3dU~UvIpq|=LQ}={Z@^=pEOoXP++WW1nH96fDqfITW$3q|5^GQT%-kkrJH++P#f}%pHn4&rapVr=H~;BY1AiQvMJ1|qCM5?$nc9WmdX`Y93?jKDtFpR)9bG{+t#1C~1!H=)oC@S>)eOYz;$X;v>+#>I*Nb|BF2T3ry`1BTb%{MeuVhe1ZQ7{I9zkv$17%SR{*$T%-WBk!)z2B)eH{2`hQSzHXAV0g{xNh*3MbuU3u$l@vfDUyJ07DP26gaS88&X{+|xBbkfxev2Jy>yclXL?i$^uvBAg|@Px#6`oWNyAJ*LMh0(Lm^299pgu_B5JS}TaAUyuOVsgV`2G`12n7JsEuAEyxLM`Y<Uf>{)ZnwZS)Mxer*2YyyY3>h#w3l>OiJ<mLajhD55aP3hzX`p9d#~w0O?#G&v*W9U%@gJHTg;N&)4$jb(`2qtsGzw|Gh@vc+cml<ER{p<p+$)f{C8VK^_97@WmoutuO>sjdhX9;5bjng}fO?7-$3gH~rHjoq0T%S1nv*pxgUU|Ji(@il3kZbPp&B|9)&1)+Cy1Irj)Q_=6G-7)6UcU<umXu=)RzcOwWLYx<WWclC_8rLKG(;nn?N!xbW4>4`w?zr+noebVER8#Ao+dp*047q#AA`ZSHVeY3!&z+RZ2DR2mJhwZpeel9-Do(AomlaxEY}jNaw6fbH1L}&4Rd8GR75zR>n#PS+WbG6+}%NRcJsw7%ol^xIkRNNF{1dIgAjQTGAi_uxx~-tw{l)sDD!1?fJ?UEoRD8R^|d_Af}Nfm@vm7NATO5<VSGhPJ$zK*o&hXLbC}OIynLwUx*KuRYV0T9D=V<h``h@dR`&u+hTR@>EEnuu~`;nGgSA`5=Gm64!l-07gDEZo%u_WYjT~ajHa+YazZ7#a)Na>leo%X&CCJqYn-gmt9XAe@ff)T2)d%Q4fCib%?p+^B`ZT29&rPXg{GA9(62b$Wtg}`lNDlY!i1iig%WW&e`Fci>jPJEZYmL`LI%(7(-MV!E<j3u2=zn7w@M}2A5B^-2t!zeFs$qun9=xx94#T&p;zRL^^#_CXYHIpVcMnF3quV}r4-V3t5tAD+rqiV&<8EouGycR8Hy5i8TcGJ-0c&}yI~;-ZH@txdLOp2ixI5@<cM81X!*w6mR%ZiFBlI-@ihhO_^UBISMjPdFu}J}6}tYRwJ9>#)Q5(LXAF9jr(aD`Gs4YWRhJ6-*^8+b!~C5)loIWyS>UdC)0k)tMKqBY;7x^p?tvH4<&NLlcQY}g{p}~09nd!w%^i*Aju-Bz^5pW6f&UsVkU@$s#nHMGmb+wS&K&@7akU)TpxCoPAXD6vtgCy#>E$Hvu66E(N@;~=%c^EZSV>@2N7bJmAKHju31%{g;fX%=O5sNTbn=b*V7T~~Hut(Cw0s#CLDUw;{{5_d=U~-HeRv@Qw1$_F<sy5Q27tUT`>ToTx_<i|z*)0;ZVA0Ov9H-pn{aHzsBP$vod<7UB!S3}T5Uw)@i|q~%VJd>ONP~=VFc<mWKBt6YCO{411dsngCQMnY`D=-3K?&M1uQ!MXd8EV=PU!!ZADUlp@?PTb=ht$Tha4oOY58l+`>+e7jXDt9l#9B{D>(S$3h1a{@<Sb@1Oc-*?f^?o!DR6-eGl%CyYrZ)U@1;3I<^Rh)Et6*0H~HdQ3(L^Kdomc?KOcy3=SQk^zykBRwx4{6;RXpE+$5DI@`<%|8H$Tqd~DWiX_5L%x_V5o<vYrE7JhxUU3=*Bh5?OlZx#Srxb3K<N<O##3UCMywD*LQ^*aq>JTESvOj|O&*9gLxuq2VqG6VqReOC34-Xu0=#+YpkTMI+$cnc01&x%R{mxb)MQC%xDkC~asR5N2A!ak0_vDS1$I&y_qnifzwFb_>@|}L49!dU`6AIP1k|`aW$XIrAR6TI_syJoFsVJGoU+7nLO3*g2(ym<STxr#M(|&1Ntdjx6=z9GJZ5Pz#KY1O25nJT1x?&mOSBjWg_+TEeS46JaEU#TURJ|K1P-w5JSk&sra)~#e5ERCZ0=QwRI8>^wYe7N(XCj8Yq=&ogU+*MJV~+E*{1b4Tj`XeJ>gKS5T$~@6%Uq?rPRpN0$7P<8TmT=Z!Ar@8P2N_u|a$xBtT5|ZBHE27v6y=DvYQVKe^y>NtF$+d*Y8l-Ph1tC&`zw`k1HX8Ofw3^8~6EY;qv=?+2|*8&Cyp#F}wLtYH@FCIpX&2KP*uAgyF6u{&bkG%4))(_#t%5j6QN1^?M{`)N36p$k3dyU{Ub<3=9-$PdNzre1FW>GY?EQ+U}e4hE>bn<gMHK!9ush3D2YZ&uO@u$Pr7azn6CQ20(YL=Z7{b=vNn67Zn#c*c-vKKO6Ck(qOM-kJxfKwemNtOT1KE2vG%nq5P&!yJYOqTfR^^A~xG@w?z3Z5(P#m4xgcavrpVrX(BBp+nEia~dLQ1)lIzZ~fIwUbuJ3t@T02G-1RfM>7m>e96^D&kd2TGKPqfK4mTvw!o4a`180<!3+Zg)JMym^`Zo5;}SoCz+hI`GE&#Bq=zoG01qAbt5xF+yf=%&qEjm)$Ezv`yQfHXpGE3I@OK&}c3ZFK%wwpmn#^n~23lNr{zMAha=p40M~wdCWx%C*n28sY1`bE1|K9{SL_>UjZKYyU%f|<;ydJHthSc*0{@8xgK+I)m`>BqDR`?LO4iw<eG<&KkN;PE^KqovDte0&E;qdE0*qfj`C3Qa3DKJ_Iws8(eo}4Rq+i+$qIrgO7G=_Z=OS&SxN1j%O0I1GbEq2VGCW~7I6)dO@4?>zobswCNt+FQEk0ccQ2&*XhS+!Dw@pt{|Q1S9HIQk0;(N{JXNV^;$u)y?V($jf*<fc1faU_UAOVV56jpPC(vOctek$y5@Mg(bt)>`fJ5v9-2rB%p^#)VT1+?ql+)_9TQI`>s@*G#4~*Dw4uZPJQ)DyegiadXn9-dvUvwM>yh4Lc)&Lp?y=T7(mvE3jJSY@)Vz!KHqd69Q><;0p$K^fkr_d7!zah|o&uBWkGN_6()R75rn5DRSA!*y$TdWswGewkbR`-6aXravh6%!<|A^iambntK`Bt&e1Krp?%||FDRStLJ5Bkq#z3i&!it=Byxc1<&|3I#R(zfM7zQ(4xZ6QRBX^kGil2ia1<E<0nDK!>$bn)$kHW6a48d!{NZ7j24?{%qOm<vbTTILAj~$iusCb4@+3Vj`=%oO>6Lq!6ao}U=Uks3sHtI;21Saf@tZL0wtT`gkwYj5e!~CRC>#*nS0V6TPgC4673bJa!zr^7Ol#aHBxBUEQzV}gdb|L99&8#;*d~#7Vc`aiEV+M_M^+Jsjat82CGee93KJEF+BEP!MaXk*2N99Lv6Bv7XuYfjQfL&R;yvf+AV8Ax8}!H5iN^ChszaBC^p6|F(#JT0QHMs^h`~)fY`2YX%uZIenj|_A^+!Rvl4<qr7}VZ$n#x<6sgRVr5B(#jj+bkA*X%Gd1LDe}wJ{|kRXTc-<g0<Tn-W|YwQeKRSCy<aIER0d7#sRiZQA6rA^h>Le;^2csd14Iga1l6(eC%+GUb8J5YJ%e*D4bHC`~Xc@HMf~ZKZXb^fCYV*@l%s%;_*dE9&D;#Dx2Ql0dqv?q?@>Y|a7sBrIxMt3X$|_{DsBknmZLo6}Htf`9hd#-J;wgcZ;RLI78+>jR3zZi_&%Ki?K8Hj0Smn}VQrp0+;s0scjq;W_vpuvq9a3`}Mzf0z=;6ck}(^e{*vap+BLBIibP0Ctn`bU?qbAf6pn*o77#_d@E@>uNg;WuX%qp2NTbzWG>Dx`v2+7_4iJ7J#xb`ag7!^)VlQ#uNXARafdI>y!4!t`ldEuOaFhdls`jC2L4r_xWlikyyl!9$r@Q<smiv7mJ7WeAFCh;;>BL9%QX&IXT05a-==41#*QHdIjht(+17&V4=%YJ~$@vNe#Hl8Sv1GAUn|PXb_!BjozM{fF<7!Ar+p9Oa-p-9<OaF{7p3PY`Y(OzDt%%&jcxF&s~GMc%<1k{QOx*-yG9*uEQZa-4cI6Rk3p`R4fLs=&rJYFB|CZ5eyc*lY-834Xf>q(w2h8MZo%BQz-qA3I1W5PE-e*gv7<%v=Iu6&YS4vc%o*#z+1(u!AFoy+`o2<2Z{YhXe8|g6C3JE1S|FR2n17}2jqALF&@MNw$GT<!HI~ldfaq^{t9b08J!E?=p^6<JEEdiIwW!q(eP~IcGApg(XWl(%A0`hvmixyUZA&g{W(Yic@<G7Ax@%-j@2Z+!lA|Kd+vbJsn=$*9nS3a6`etT2o*_MSh6_YiVw2_{#FnjfIq9TX7hWTa#dd4F%b?1<&+QN(r5~S8g%k4Op979JYg<H8e3K3>CZf#PIzW9R|3*p%y<g-lsh##UrXWXTJ+MJ{k3Qn-82Q@1?+YJMaDUTJT4P^_taDK`~nCBNSgWya!(*M)|P`>zU0ie%%mCuMYnUFUP2W+;mKS6JfdQ&J=<?q_+P}~lk{wy78ItbRGfD2qSvM@++Hq#9YKf$b_hsq*2)0Et4+AS!{6&q3V)Ixy{_wL*C*j+i|BEk4x51yGrky{I$vOIF1i~P4DRXo0<8msjy*2eVWwd<mc}B`D6Z6l<o-OBU_?o}fsuj@m&VHP8*y%^<v)q;gVPvRaNw;qj+jjIk*<&j6%p7J!zBMf^TTis9bC#qRd>03B{dKNmPK*tRRF-WlVePivO^8g3MZ_9k=*wmj$}FYEy>W+LiZ)vCP)28+K>^;ILm6o0fzo!b*4pFX-ymMCK77^@^LB88T3!zXX6QsHlA}#8QnHVOrQ98hU8CM8UAR25RCaCehRU01T+DNk8MKMMVq<2B68QL=ok4%O0szGzb?nX;AKsW!lYh>z$TWVfv~G4)TlFu0UT@guV&^1+At0&Vw&t&1I~C9f;CB3+9#<L8|Y+nU+UGe+Ww&>qD~0gYjT?~yz}T0L*ziCbKWGGQLt;cUMHNH!WvHRE)T7Tw9ZZBa5tj^*^Cf#Hf6<W_Te`H)n!ni=-(T4jS=6TG+Q#jC60{EGhpLE_`^&l0aKz_gmZ=kWQm#)eC+WvUPbZvhjt80aHw-RkAG)0Y4zya=tN`w+_8p+c~w{5E&sVep~V?ejmrkqzwrjZ0%ZBSGdOU03IAIsVd-<5QGq@WCZnNreND&vJQX4qMg!UIzpMj1_Cer(((EITu0coaY67Ef9x`HlubL@?ArWOi`^DH<yV*wITVt_g*+t5*m47Q{BDl;VqEl_V$(d!n8&7a|%Mnl1V9TRpldN1V)RLw0{$J02N(+L#9{{rlT%XJWDMf>D>zT=lFoI`DmURHE3~9QS3K&i>FRB724>hv#8)I84gazu}+t06dW`$exDvF9_bjU~w9lOKX2Z|j||Hdyj*BwTJ#664Ab}}wX+3;w8WOf9@;71<ws#o^2&#~dl-bXd)CqOE{y~{Ti2iqG>v!|-f;&0^H#?92T%4{}_vjl{v)TTdpF9b0;b+^&S9T%F^LVRa+o&DWR)O8y9s5!U1x2wbg+bZJ3q%nYY!N=XbcE9X$`GAk8&c#B5_Fj68H6rjQ?&0{794%*(r{ci1H(Er)dt@XmylGKljTeMKZ;viZvTCB&m4D-?mtg11O^oD1aA)5~tFPW8fXl|fl+ZYGc1Mo<->++KW#EDNP$eY-hhkbUErgVKSDCp$>$aB^05;KVHw4|W=~09J=nMd@`sE0cgt_5c!BJ8I63$Np?yG=(A+I0cUFSbG;rE!CL(zmkjgtS2oJ72ft@v)Jr|?<Y5RV|ocEQOxcEei#&2SY>*9yX%%gny4daHsIf^wKn#FpDrIy9?S1gK=jvfvtXC+=(q9=<@}Pr*XBIps<A5jVvzxq(O?@R=4hO)zfn-SSr@Xc5&iK?cFcc33X4JjS(R3%s7T>xvKZ4PPRSvuf{OWV7|!*nS!7O1h;zT44b=1AqzbW!{m2PSQ;vxpG5j{(Fg7(dO4a&Ub<n+218sIW^%s<fu)!2MoSloQ8w_Z$@KnLfmZa<HgMyEfO5VtDfoxf|jpM2ybr}^X#0`N6z2X7UXZ>(rS8p$`Us=1tHVm@oWv4z;Iep&IR|^Jdh}Sj`IhUbK@lIxrSyH#40B`cqRQUd7;6MC5qrjj4MZKp9oar2)&4@5qmF#Z`m;`B#TjZDe|Bxy8#W_uO1q|E=J{<0dl{d15-#!K<w1jkB;eGq3UsE(#i}<u&Nx|A_uwi2son9L7Q+d2$OPO_*`h#)-Ks7I~6V{S;c?S*pUmiRI5{53#IVOH|_39&djV#$V8dFNE0#c6bZa_&D4>Sy_jw^p&tqkS-Q2T9vHH&i!G*G;wRlmav+wyN>I5cWpcBoRJMdKoJA=HPM;ajt(dic5@z`m^w!sQ#BBD`dc6?hGUx${M*o8<k*;Sl$@lPV<lJ;H63O`>h7#F$@dmJt2){ahJSE!7L%V7bv&WDlaiy}<0a?m(ogh8{S+adJi8jx_X{h&d`kmLK!9BsAasncV8ex-!`T$KF)6}lX35DBjwtx57fa;HVD)-<d$Wbhvw1b!nI*w@Eb9*j>gqwh4t*$nY)YvUM2=;OA_Ts2P4;D_?!yH)?JI}55WIy`f$j+Z%W-91&x6=fY>Sf0q**eBZq+@R`Gy{^$E3=iW>Y2_b4np?M5ef-#B|LVswv8bT=?zTL(2l(2cyk)~9I!k&Xs4GH*x~h}+Spx#yp0S12U%)UJ|^%wd62EWIm|4tReN)PP(+Ep|Nc?o{#{9g@WQsgBl4?!paK}m9K>*Lq#T#zJ&OhEg)&e41(!FiU+A@Ir3a6okX@UCq-W|-*F?!EqNYycPAo<_f+az?bD|O3S!_|EizVRMShYJlf-x=htVUMWiE@wESV%1ZP3vu;ZM}tero1IxS8CcVnpTKpu{f=8!%aD`Hf@ya?NNM{0&3HC8&0!(U2uXXVMa~I(nU+vQNPBQOE;<WJpeh0Mo^!D##=t|pla9^LB-3)E7;}a+@_~n<M!n)0GKo1GBV^cf;O*NGdv3nHV!MNS8C7B16LP}9MTGX10uwcD)X<s=X42Yagpccw_^*rfZt*!3sF@9A<K)={O)v3wZa&dO?GJhV9IaJLZBxvx}~9b6M*i2&qsrkD~vN&<ws205A_4f8uZ!U!C4sPl)xZtc<F1hh>Zo(gTF(<m%IiU*1@+;WagRUvzpiXGA7Ki&4t^6SSK4QhosxRIe>m{n1Hhdh0n}QED-ws^t|3uFJfmKF$H*WCdR)W57gIL!iTU*=2t0<(K%YYk#*2}8vp{o`=))f7MWVLO_7Yx+lFx4DV!-Ld|lf#F&REaMWhfJ<r1F2P*p)`oF+{X0ESFJE_c9CZ4t|AFPo40m2dD2VJKD6nA%}$2m;DM8Mn=^0`{YC4tx}$D@<ZEOtqGS4jV>^M6>0oZl<tboa7`F?R902cV_HTUpE`uXK2{K4cDm8yGPwCOj6xMyrnm7VgsAH^<ST7)=?6z5D;i`npxeLK_cxuFP4m_W?4m%OmTO$p>b*!i^SIOJP29Ln2^61prMe*Vm;i3j!I_Zocd_RNI8_0UnkB@NJn1j^^^Y$a0}w`y0czZ`7BHJf;4t~k8xO&T8zKDKLA@MpnRDL+Pb(-j=pK{o`&lj{@x{cgRpdv24Cc`1}W+x)Md&qn6(i#wyr@!36Mp=7XX<WnaB1T1!=>206OGOVmMxPgaFV+9J1ZXY6wG8huY5>(nx#<90xhW4G$>gf__TyPlt9^4I}3oVuk+g%H!<ik}pjQR;*g;n)vNVqueWV)Js2U)pcW|@$`Al-n*0)sl;-;^AwcK8#gJgrwYmSCxb<z6ve(gDH8|JDmV(9bt}vSNY*CNK^RFJu4}G^I|QsSD64fcwEk*`5wC!2X~hFB)^ye9G+)2CscuAPOWDck+WRB`<7;AKK(V#o>kHQ>Y`TU9Q>dUvpE-7M`roRA1hsWXQBXgG5K)4~C}E)!r=j>*YhT1bgvJFqJ|z*~sa*$z9+7a1D}+#R0U7sND2_xC_5<n?u>s`F_?Te&0Q_s{ch^Wm=vwO^j>v_~1@5+K$gSxWOLw>;p20Em#9d9R6K1sd<PJ7;FNZB>%$l;JX@5jnRJfWMx(P%7-OvYplM6QZA`6*IV=3tDBnC2wIa(R8B2&d5f3TNlA{*t}1Jt5`oOf63R@sp)fk=Xg(R!)hXXx4Ai18#qb5jJT!P+gvv?T}h3?5Vu5C1$|Emas}#RXh){Hk0uCWU3BOtoTCBS|+|LRKo17PAe`wW5nom`&R<F?>{ksTI%-;U^5I)CJBN`ho-BuweJ@Ap#|kci&ZFGyNHU%o88kefGXZw`l;eKjt7z(6xsa{tk$={8@`9wnNt!z2>B@xF*RTzeh>jBv&viK&e>>Fkre5$<bVxm||G;B)5^Vh)^6b^N2pl`CyK;Npj|Xmx!$!sM^2VXlAbk6H<3i+u28iIcd5mOnPv|^=|Q!%sz{bi7bw##W<P+dUB-{TxL+KaGn`MJ8@e1Gw%7;zF1>}Uizypu)eW;wL{3OW(dn=5QU+ZZ4jqwOc8Hyu~#7d#Qu~58t<M4Mu%og<Xkeb$zt4E7+zRAN04qv4}GPsY!5_nNvLCEoJ!*5=2>9IpV6j&uQW=^;gH0KiBtl<8)y&@9S;aTqm8Hy6csWaw`BgdBOe&G?j~}iw{rzTP7r`Y9McTZAK0~G-7&CiP#<Z>v?B;tqBs%wPeikE{tFb^nf)Sx^Tm79Rx=jo)(V8*KTLB>A#fc@=*@UR6UF5!Ih9bFw-ZMCN1m$~#5)|X-STJ5b(N$=#iPKsu1o=2!hk5A1+vp-Rs<-7Q5`>Fm_Ua_nn#zl(FP=w{B`%iXce!&e-zL|K*Xf3?NaO~`sK@-{0<7Vq*mxKi}7mc3-^s?z!a^+d{#MrcKdPz$M6e&SzR=3lVHC0?Si3|W1t?d&_hF{SoMLr?E8ICBGiacN6UEse{a&(qM0tzGL#%eD%Hu-HRwpkJ@q7=WC|gb+qS>~P8Vzz@rfWsk`qY%1)nrnASx$H2O#IHo;kOcr-y5y>VWHL6aeNLSX%?{(rSZE1-9s>#uVv*^^%J`$ygz}u6KPNO9HtbIx;u(>r1PS2ytbyM^hKQj7tbNF$!3yDLNRTxC`8i7AWFdPo^nLW%lNh%5!y@uyrkaI`97*(u7&U2?nGfupPTxCTW|1uLcML3wl~ybFdG{f9&%_kGM@B|NhVODlDDJ<<$on)AQ^IWobn>fIhPJlpPr!B~y|Z!t*hFC`q_9f%{})kPF%gvrb}c3Ql((zXXv4;Mk#Q;))6h8i67MkYMzFHNd0QqWob?ZMvKkh)KO;(HFpYZhH>c7&{^4D-bLi0o$x$fWmIV!0m#@LECItfC<}8fQclok^)!rP!?FN)T&4&yMA4~b4;}g^$gr1s9ZWWMaE<5Wb1KQka0<$HW~%rkefc`0OT+C)#nb}@f_?tsn-NA?USH#OchDzx=>u+Hm(nSV#7bLUEF$xs$(@bpWod!sH}fJa>KLCH=3Mm<cy^>>EIh(fN5TB!Hu_G{Uv>s+aP^0l;ra1Ckbpy5`Yf`Yhe1y!7dHoAA198xAPzY7xcaObVJDVwa!$U^AXZ!FI?NYWVU;gN%0Uv%;%^tpAw}^`W8o-^L&%bltqkgU-l&)j7wJ{pLL!m4T5z)=6dqTq!I|980d)8V+13A#4#gJz3#H>YTfe?U`EKihH}~fphGl{c^CP4Z&GEuEg8N{jsd6BYgZ_%s9ya~7M-3|;yl(AdHi`nQh}SVe$4(*$L&uK2G&$s`|$H*5wuhQ=@wg7B*8t`@w}#AbdA5V_|PttQqtdGqw@zJ9M&;w)`p<HV=_1h06UheM0Dh80H^-Zw1;K)mL1?KSpU&m)aXRHp#i%4EqaSr?zT8zjF58G3gWKZJcF!rl`Y3oEx&2{%oy1t=3=-Sxy4_!+<bmd)>h%-4~l;b5M5Lr4}S>4hw90~3<3);K<1NXy@d0+hYz{e9Vfmum&4j1?PAJyza7zylX1rq#wK(1AzpiC=cdsJ<>yVcHCY@igQR2e4p{=Li+)va1w(iV^O7a^qabWqc8&Xq;<P4;A|Kc4B6+%^>5_Idf*cZ)ElYR>KY^n${#m!IPq0QU((CyjnoWA~V_^xl@Ltz&n`lTt&D#Ue?}_2i=lwYdfk|suF$r6m57$=J&vguemnz~1a?eT=I=HeAGW>MG9=n#pmHg&MY5^D>vPO(M0gP;vR1n$JL14A9%dNwv_PW;csSt1O8^0tPkZZ||%2tW?Awe&0lL~Z;xmvMaI9;*~u_cpN1wU$=1Rv<xVs5qi#mdZuSW$-?XduEXpnDlI&@2-yESMFWB=d_n(%S=hzI0lvK6Vz=qP{*@`)nJ~9Ui2&sMVWsAT|F#iYyqt<~Vw<${~m0JaBhZVo=Uue7#cY8I2%hyhqL)mH<|b)1L|4h%sfFh|qZl;cK097QUE*qT!p|Je`EdM<W7A9<{0`TkQ7s`<Np8L)6G$gJ>To%zEojI6Kn^I(itp1{aGdP#rMFXc*zi$o^gtTAVgYwX}k7lCu^a?)KD9_BUZgR4XM-mNNh6zuw;rfPfiwv}_hBM4YQ|oh;Q)p9tc;1<vr!jnrP}PfgQ<mc~9J;UX~SD0sp(&oDHWxai8_gWH55=1(VphI0udRVdF+=pmf*e_fw^j#ZEOk92%-ay(Pdq*on~Ud#w6T|g>`r6tGdcZ32=FJaxqJ*p^($fh0yg&3)<{Psc3Nug{Zmrxnfv=2_YC@dWj&%{Xtl0R2LB+8J{*Ty`)O$I9J9&khy((W&_%idZxBoM3dlhgvxy6}1b?kycHSwSoB*<4By=YSABP?tGWKs5rMipa;ul?*<5B36V6Zs11!o?AIdJ{0@R_qV~JQy}sQlM-57rj-8Xzzl%(FDiwQAJoC5Ju9F$J7MH3Slb>28%SDk_kiYTdh2d#l=eiIIIjwYHmy|ecC`o@p~MXN08AIMD|equrC!Jlc3P2s6}Bc#WR#Y81g_DmfjQLTV<K!6Ln_7^tfLbCwV-W-rEr^0^E`Bsnti$1s%&z^v$K`)Tg%}Y`pAJMZN?UW;P+3k6Bc&5!|~({M#S$}gnnetMdHJtDrEBaR8(9qXnoRYa;ps(=#pvWdjx3!$>lq=(L=2YS2~#;D{T=28G)n^Km>;3o4QDd2#5ZLGCgOyJ?1rd>C*qyXSp#pRZ8)4^m@>lJB91Fwr1V1$^xFi(-NTZ|E$+@BBXu`n9ca|<d?mVm(4cIO?Q+>zQc(R|HhoZMJ8GDgfCwmpp*q@TQE!Eu5-7$lu*mc?tth6Ox69OR&7!(2VQGPR6ij3Ho*fO)aQ{b4lCsK`y;wc<_@(m>cv6OWK91j%7P`zPtqPPu^ahr`&Or@<bKL8yW#Jo`Obko&cKn`#K+XT3f<LQWt6uwll@WtBMwSxaX8u(=rm!oqUplhP>la0{MA&H$WGYNg##l^8S2o-EZ~WYFP`jV5__AGwP6%@{=MKki9|Bu;Zasra2de!tNxJssY!Okg_`(qz}@Hqh2Am+#=-bbN=7WulhNOhp6?n0WbL*MB>{^b;3O0DVX;y&3Zj45&&PDuXxa=;Q#(5;&jyC0G+Em5%%E>wKuARkxM@KY-D}i)hMJ1?60M1A;_%sKF)A`7NViI_i|+K3)@C;0DhLd<lnd}X!~EQ`sYJn59d^&z4+MemumKXy#51xiwiRR(GIQ<P%a|4r`2j$%H+FJC0BbjcZIRnv9(wMc?XttM&>H7~p45?q%G5Rob>!_TXIiJRy_LBHR72{G#1}e`)YSfgoS5V&#aPm`unD0#x7CHnu?7GLrO)cl29%)E5VbCp9BXy9J&yZooh(CZ%bK^u3pUOY#jrf(j1+IyH%<?xR&o_HdNQV{qqsh)%m(ltk%EE74I<h-bdBnFZ>G5y37ps5Ejo%U#uK#n0rOWcz+j^~X%Cx^e0lBu-F?9!JT?$`&K4^tjr_dW`{xWagxxmq_kibY`H;RM)p}a<8T~}SiR8?FE-p`01uz<ExSyt&s>IAbmqO$`NCX9jTIik>M*yB7v4x^7Gmf&nvLXXp8<yOx%U@KctWw<Iee9uF7f(;PLLR0(Lk^<;O45VyVr<ygv&>lZ0*EWG>~p0p&KItr^zDWnxbBuNBq63Vr4#$6xm15a1k|q-iV7li@!J6wWb>wrd5!8WfMgVWNihjGAW}lP=lt~{)<Czn1J(W7=aa>@&3&D<_!Fwv&c>wW0H=TLUH-Kd-LRSv%o1zw-{sY<aRSd`0kx2P+VV)F`m->d30=H)j7k1p^o2y8I72oXxqf7;E(H!Bwv#fIGE5<O1X}pd`7CTq#nO3yy}xn_qmlwc!&$=#;CYfa7Qnhs5rSP5%CrC<&!|#gOzvOCWpp^OpHo*##L`E+&;r;F7DU&rtQh_8Nz4DcZ+>J&#(tnxhbRKHu;?4BKn!hwQHmuClL`q~ZRnhG74lTN!N#j){eYs(8;7)PpP#h?syuXY8=8Xtf-E0FVBY4~h@Klbm!`vC#HRt-Q5X;7FA4y8XCS`_VcCq3)KeF-aHlcATs$vlJIatii^FG6y_veh-cqNBtCMAhz(|SCWe_80b|y^>fgmDIc~re)#wqJ~%1p3JK$qjY_f#EauPdTC1qMkej!8#&Nub>2tjC`jc%1cqgC+YTrP}(aXE6n<aNBy*tg3ue3$Np?ps|~#$Pmd|iq$t3@0NjlIK5TI@?#AQ<ph5)OKxh+OYOu2)om)67S66Zl4c3i9R%w4BrQhpPKMM0@QSbT#A?2l5VBKLx!%LKEig9htS}?SAmfp1V0|SR4I5((oksB)&VuCT!10k%$|Pk<vU_LS%jJIJu=vg}(8>b90;>W_Vc0IluCyc2$3w@wP!^rj{O~5tRx!=j4;ef1n2UW(%gOMmY-c;F0kj{bSTqZGK7>La54QpfD(L*^4^K5MR8X{mUe%oD#O9=`*yJ&*>cQtCfyHusRLt4ARF});GAG7Hf^wmQ02ddMPelWzFf8%Y)AHDR!?Pu${<=X!B(tA6njToEGwD0NAeE$5#o{ri1*#&01N*2{m;gd`0W?7-4aDQ22GAZ)1q`!LF(-iVU?-Id5(+*WW39Sy?C!^$d(lV=ftnO1b2@O$N#no{l#$1zNM3_4k!}P2ZE+CJCoP)+wq+CuF`<C($ou<A*!Im;pkup$hrj?2P{4O*PEHnpF##F)!=)rl?cV~H0UBs;8F=6YaDb1d^4=jBK?WJu3gCciBc_Rn20vkn2e<&UPt;bJ!sHX#xkTB42tZKeiopF+d#ON9-$WC1#34D*013(6iU2~~1%Uu23@}V44lG4U)ZBF!TF0q=w*aWvpkX0iS3Gl-%H&agw*pvc70H`WBu-MHL<tdHj8MTu!=FGvOdO?6vVWtNNx3dz1_?`G_8g2)@;m01{O;P581(PyV1fkDJL&IPcI;1U$Ix{@=GIz+&H~c7*b)3DCFEXjA3c8iH|Gl%8Bs##Zr3l$#_yfwYtm)rfb#6#|MTwWT1S45;cT&;gRaTx5q@<3H(^UB-*My@<!i0yLwD`?$&S;x*P3&!!Pwm(WXY|gOMZUwow>zsOIy6jZ`c0bOOM>`dAsP&VRO63%<mxv_m5G2^M(<|Z~LN*@1HY_kmJT8-vT2?gx!!`{>S!Fx|i)PzLd|-AEkSdTgs&@?e&WfMvWv}#YD6WRR9bI8_<k}W;5`Y8kOyn>{kVeO*-(y_F`JvE_HfUI$Fnkeqb4CQf-=y=TqOBrU(v)qg6E>Buu*aVVc<D2vS8u#aky!6e>b40CN-yairsQ*YC0aq(nB^i3brR3&Ftz1rZu#5u?`_^2jxYuJJqP@wJ2vV+0@M$lsvsZ|_A1n~V>?TSn;58$#Is93vw9N0;zL$Q@nwzxZ56_ShPP?*7~J_w4P(_Odx-_y1Zp_a3FYi|{2s=Nu(;P(p9+IhO6-gYB&!M(H{>Y@o|@*=&BO1(0SZOv1g&<^%$D6w5eM!$JktnHg9IlXzxqEX6^@PE;TsND`DZq?DM1(EN~?Ae6C4V#6OqgK+QQ#wmekN7EWK8la5w!7Lyf(P4uZ1PO(BxoQ-y%r}2eE7!CN*JySGTRY^BFW1{^m##fWtS#)<Fpo-QeFZIrRn_!oq|ynQ8x73v#z};OY(m09pkTsI@F1(;&3$u!-Q2A2H+KgTJSIpmG1^^<qNt@jCMNl0DQuH$s?P4z8Bz<*$Lz+Kv?Brw7nmQEG?F`|Ip^*LZRd_*T7fcMN<!bQnW4Do{(-wK$icD9?Gb5$I^Xy}qw~KeAKis!(`q7Ngd*<K*nZRaUaB|OA~v*gjR8eDm)EL=RZ~X)<j!+?_#qq1+B~zl-iTIj!`CgBpnF?0hS?%ad}oQKkR=L143S8rE3x~jP<M%JZVrKsls<QEeOkUJUUL)Ggap(|)2pBZgSv@rr7#<ag@uKL(E;5$Mf7XqTI0wKMwXc$g6%3reE<OxlFU6t$|m^=<>hNIt4JmkhM-8Ncx$fRIVgD<WG8W%ca!ZbF<o@SxUiu~-lSy|nSG`Gw#jSPYCD$+N+BYO)c}gDbak|va3o_qXSG43VMA3-^_U(rBErPP$U=q39PPzLg<kk)Rhs4;eRy0{s6~ZEhQ!51)nHD*J|vIKM=xGFkT{TVKmn7es#Im{$U}PRP=WYuN1A}6CXga^HWtr0ZH#e8?``cjXNOtwAM=RlUzzxsBz4a+T=xt+&qlOT-q;|Sogj>nXye`L#b~9S&8lTNoB8(AO;9yI+9rKxZG)I)i8>jqZM_<sI~iQvT2QZ~+dOY537rfpt!ijryAKi;-F5d^1yTw$X#-JU*2Y%pTQjroBgdB5N*}!voDD1cOiaQtYL{caCSe(e1>ylj#9YtB5pB%OWs+HXf#!qDxJ)FXm<||d^fB6u3qQ1$YPDO&xX1oNzM+rF-SpJW<7zb2PrU4QA(453A_jTw@Bs0TsIITo@hr`cgcO?CVhg=0OFu@WL%1o}!jdeYSPM2#h%h_~U1o!#JfPKW7diwA^;NYP(ohAc5?vm-G+-B88VzPnOa>0`B>CE?YtiSzxH>R0Q`cRSvm{BMv-q`$A-SI&&|j)()%%itJ#QW@Z`u4h_WW3UMlQo`eQORfWyEiaoYUaipHhD5rr6JJHXolkH*6+{s>u34staR3kgFqu@p0JVdk+|^8mMf_CYANYlz@2j_u>M=h#@0_g5t3X(gZ{+NATx(pQ7)hGpk?vniVVO7naRk4=j@yPH1cLpL1L)->*Gm=Ui0OxAo%+XV85aE_C1eE=up3f4d-_#b9oobQ}%_^W5IB<G<-y3<t)!<p~q@*M8#saZZe9G7eqr_R`zN*OnVSzLT(*-R$jaBN^JRta4kW=KC3w;A%9oHO?*cwOpatKDCCV5A$d99F9Zu|I#e|HX&N8OPPUDU%#;6T0?Z4F!Tqpc6{MNF)%PNrmSlHiR+sDd_K$&Yd&;yCNyYtKl)R1skGV(@*ak%#5*}AXL`O5F$+?q9GnRQ<7Jw2$$Vz=%Oz@bGqe-O-WW#Qd58xg(Jb;`7|BQZsyUwlpT)3>L4%<vttc!452_o~?sB(U=B2r4mD;tThmb=kw5rS7v1Bs*cRE<BgKStF(QD%&!yD!Ru>ee!FwIHQz6$W*=A;%>ZMC9Ur(d=&?oHET@OW81cGELGOT{QdmkK}v7>HmP$7G;eBjI7E>&t`bU&Sm%VP*#d+sS}Y3xs9-_5y@Y#^cf$t4mvm?&WfYB#EcCawCjU?ziYRzB#c;C1~tYPIWR+OMUc*IRrAL>4ND3?83a}W#<JR9-KK^jp~AtN30vDjMz&_-BvI>iAfU(WK}m6gkLrXrP;Bm*mctzAdD^K)w^99W0g(zV$~%Fy&|rqYMQGSs0J)afS41E+GM<DSqua5++@6twrO21jtavPm?~0T4G~==)*Xm-I_7A0sON$l*|c;h*kC<-(ojnjDzr&5xgNA+sxaY!Q;?Bh6KLh5C-I>SH#wE&9TO8&SUOQ&bANd5Q3{0-NOTUCe#AT+PK9wi6Qpz57-?mhQ_`ra&4$954k8MU4d<GiPsK-kHDq+v!P?C0TG2EWqu2@x!m<f0!>|iyV{SlzO)HHMa~r8MW?#FB`FLQFW(BECpeTw1%&ug)Tmn<6yc{YCslT<kdp7|SVMfYsaW1Z^b;N`Ik&E4X-T_hQG%~W(1L^C51d={|S1mt;Y)|nmm+z@Oo|pfv+~Q-XuO&p7g$`IGl%X-`S;rpxa>##dta_1{ArF3)?Pck1h#TvV?tQ~r_WlLpq7^|vRy8%O#z!c+jyOcZ!ZWn(m<pqT(U>93>a~?g=v9KaOFf9~&uUGM#gCF>l2;n-hJL4|(jn!@A~X$3`MLIk$99KgcHfTBTl|Nwn`E6Phg#Z4AbwDiTy0yNmyU7RwX5nJW>4L2*Z_cv4I_^YEz8J1KWXjHnW63`4M)~Mni)T6M9Zl@uPP6&ai|1&YNZhX0001kKmZsVBpV6D(Qq&pW^tq^9~9!p(g}_P3d4n{G(=St%YX<Y(jejh5D;LXNdWqYK`jHj>h^W}{QB0vaGYtrs)+>NKo$~=mFXntdADXFdt-DMrZeW5CJO#>xF+QuI)441=G*b3@0aMEzk*g@nX$<}3qBTcC{ojcLq*{5xhLGz9>aNF79F2R<Ddje+~qWW$=i__$V9FZ4vem?c=Mg-3m?m+0N$4__ow7DiEwgagVKrDW(Y;s0lkurpt{&YwH%lbjbiW^<!E%}u%coXUt!?p_+-1K<8eq_hZO?1<=3nkfLLMeabaOoybDn;v7&mf=$L+GRB{$8fiqa$W;vE)Z;*KU8fdWcM17R3h-`VB<~Zc(5S520NTqlf-Yyh=h3CNpvn$~Q>-5a3US6=EfKrMRjif>q`$3)v$4o`%2-08sm2<mFM>xPjkE$b3=~ivU^oZS0=LgO+LH6g^C_tb~gQ`>Dw=und9Pgh%=m^vh?jE0)rs*kzOAzcmvl(;g;uwY?;z@-+g)W;;vl<8l2Jef3Vnim{gO)##OMU`weLE}GRu1~P0dSGp$tl6>d=#MHK58vw=MR30Jeer7yWR3C6_D&E*Rrc+2+btzg<A46ueNQ{$a{`IfLi0rf(>A=1;f-12LoM849!-VQ{g?>C~ua?s4+<vobeN|V-QPjo8N&Ym~HNaeu}i5vHklZ2_0QvQ*}B!UZDGtjDreL%9IrhVFNM3TD9LO3}5|Q3kZeuIhWlK1nPb55EjB2Ze<Y-!=WAmkG(wu5bzuj=?JAGVoL?%kkb7@${t8SIBzTJuCZr$1G+0ffGi-&<zGx#<nE6Iy*Kdet#F*;&wYS`MCjo!Q(Yv{okikzq(_}8NKKjVD`ZK+HqDZFE_J!9nTMF&7i@`_p1l>ZnNBRoX#hpeW&>LF%?%e?QEpxHs2qm}Hsx@k*VxtgA*?4J?hAgLkXW`z%eD`QB;ZjhP)Z76yik&0-r<N7TwPl8ed_>{zRS0Y4+gmnGfB8p@41_>@{aTp??1$<He&={ntZ9I>|E$qov1=yjF<>QY0bAarZMP_G(1P;Ly;nem%v+oS(u)|zaMOA&D6kf*u+Y$>2^7=-;0>{w6jk-p@K8O40Z(XX{%)%RcMCmfE(pEu$ZFd2AEOrl!@%fbrX-PQY$-UC)L9Z8yFM%-+SRSr!`HOZT%|3H*f2QX?@Gl%~8(r$vfc>q386)QanV=Fba5pcZPvwK7Z+;lzCpK)_)LEMuf1Pr5hRN9QhVcR$dX-rgE~4wMkh^wJdm*QhtI)`cBZ)CRV6Bc|oPL7jQNa*WOSbcd&Mx7+-`==>qX;;PXo-!)8ZED)lUinlIyl=E4KauqcQ6<^rv8FNW9h1sJb%6A))-0_Rvf=CQTYtt#jpYM>LC5gbuxaVxH_NdnbEh0Gv62yfOm`8$$o1?9!ad%KXM7=g}M_`$$C9NosC$)Aw6N{=2-e)RO>PR_k}qD}gXD`kUFV<4o_;28u^Hl?|VX<}Dg>d5`bQv~VBY|p|xS#<;>G?82p^7uEa-ZFI64+&KSdqAvQB|<EN7pB%zAooiqgb`1H=Bc&sGQGu1tqQC))b37>?2zY4keWo4*Hm7VUQDJwUh7;Xw2`Uj4#&4FtoZ7abr<m2?jhA;ZK-)}0Ew&ifMNkZ@y_T-8NZ2NgPt`sFzrFlP%Fov1^}rOpqEW~__=b4^#W4Y$0(3#Oy14E9dAjHdJC+5ZKiVBU5ewOUEOF`Bv0$+NIiZIpdKxI`e>~cgnL)mmMeb;O9V$i>Cpdm3=&11h;^>~2j{BaVrJLMMNUg@@h8NhF4<jww(dW0NcZdr;GsZ#Pp=i|T{lKSOdhMP#bNbMSi>0nXaR@F-Mc|`LM#yRMxNwSx(JODybx?Bq<n<&sI-B>x@46jh%VdLSy*m)dtWL8QTd`2-V;>CQN>w>D9?uAc!c{~e;DYy^TZv`5GCLg{uGMXW2xAfZt3Ztg%N@9qn>L;)t+}r3UFP~@ar*FPIa3vaD(P_;-;vx7RtJwk$e}hV|Bc6{;N@L<MtL<Gwj!F09H~u6+&YV%Y76<4WwdV&54}jhpTp@lMm9_SjW<&#TFN-wQapED62~Ja>C*|3<odyvqZWSO6w||RyU1k>byK*5orO&2b_n4Jygpgz7+@`W{(=&#l#S>HQt4DI{316Q)UjfrhpYRe=sAR-^>>*s7p~om_~;poPLJ3POS_x+uZ}iZO1;Z=eT`t(FEvyV~}(bVYO0}Ieg%M3Ow=P1q_}D?0P2}5<3TByi81sz`QmtS1Kln833BgD#6w4+Q6r0u3BC_^BO|I<1pQk)1<;WEDrqP*UF>!y-kX7q0K6BA=7(Rwr+SFSI81kM*|jhqP!&M^6RF~a-vuZ8^tKP-V9gs1#?i|olx9S;|0%K85-oW4Ww)?jw!KhByO(1isW!7If|PL8@ubfWJpL}+pNVHx}9MGQC}A-%m0@aEh)}5Hel6s03gdD2UKy!WqMaFAfAiwF^qQwi^mIWF=;zcD6oCc<a{of43nJ>Zu#icP^@JXAhr#3QDXxgl_M^qoatQtKGnIr9qoTdGH*FBs6XwoyG{GPaXmX8OBud;tVI9o96;Ucc}3X}*;R8#2#Ti0IVF&3Je@C4*2V=|-RA-=dK$o{>JD^ly(+XM5#78#8iER_>;64(*7qGdQAZPRxy&ucer;$mLI)q@!DUpKzmbPd%sYTxlw)RJA&E|467G?f5q>&E5z|&xV{&osFgq^%JA9FKJS!I!%Px&)m2b8!tQb$z3+04`Z7*u&N(LjJJ`^MH#}`zNJf&!Az0`jhP{kp$c^Q0h&uPddV>Zrw%!JeAQ;v*OqRmH#IRie0?q3*L*OV}sq1Od)Jm46qe*a4p&6Cwizo=xtF(j52X4ahvc!@1V;;qVuo9yuOA)s>(lo2Ftn0e-$a4NEF84D{XFC<&OlLW4bP(!&)|M?%eb1kZ>C}Kb2GGy?LgpQzjm5k_=b%>GDPE<_ViHpU7W)V%#f+CxVOkG<(MJ*zLE~LHF#KmGha%$&#)<$n(o;uVR{S=M_G@EZy5nz-rt%um;ui0WuqnOEvpf&x-i!^%bRsd{<2KJjP63^o+FgvIBIA*jcvt{|&LVVr<vPkJ3EkX`<N3-&NZ1Mr6gKN6`Hr~jNj=yA>CL3u6G9%1Cm)D2lP!9YU3a!~8Z}@Mw2i$;hj%-5}n<fGJ5mxHQ-+GVdri>30c`kiuzzmP%Uzg7deFTd{sgRd7ZDE=~8|%2;F|I)B#i*i|4^CWQ$|h0Qw^CP>Gj$*MQa7chJV&@o6@*&Az4p<^y{n+VoWRsBU_*FVpYuxqPGHqXB#HS5rOiJQjZog0YUm%?a&5G))u1(W;zxzHOZjX3+?-){KEn^#ht{|0Slwjb*J|bpyMuiHew*c@%RDdr01NjCpsG*qM(I1_YB^E{#cQhi*pNuhLOxK{C#KlnG*7Gg@NdLvkQh8SFSXsBRR~B)XR`pMo2xLydv%J(czOGzYXCPJI-sAuib>Ns&h>UlQmj$r>oD@jA>fKaR5=_Xwk)j+Rx~$&Du)(DJ<c`R-;{dPb7c8fU&Q<!nJQ@n1#(zfWGfy)M}|!yR@z4^Ymt@7TV}@vU%qxV#;HVU9qb6>E%>Wh>ZDaJ8DjjxZeE$+X&c7w_|4f0nkiHt{0Kb!0?5Jlx>_1aE>AT(8^}FXNHpS_B#N&l9;}Tuzq}|jUVINO{9aF}y4+xCFTq?=awXw>Bi<ZcEP$y6?0M)`k8jfka0>S5B19{YXX#(V7CT9rMF8QPZB34`kZjMHo<V^}&IMO2#go^8YgFmY0z`dx{6gynV~lXuV+u@6I1{dis+y6O%2rL_gW%Bd<t|%s-LR-!lU)f+v6XCQ!ksXjV>h_5!Xj9=%TIM<1;Jj%WZ)nv1x~Zz4d@{URR|Y9Qx5+!uJ^O<%hpAOesQEx^scet*7|s$(i_JII~L%(%^&Mk%G!Cy*KUTMVBW)Wvr=BM4hh`(*$Np2;91$f#A&?3GT5+JM)qkf4|rDu7a8FaDtOJ0PQn0aUj3p;e)3rA!b=pKapBRg0P{pBxkN*dYHbbT$LS>JH}R3#HSAfYR)j!&1zS3fNQ#z{3%5x<9JO{t@s+5YTO&Q=pAR^;rzE+Hj9k>c^=3&!X*;?4a4<6b1&_M`Uzp2hamnfO_}Ee37<tHoRkIAqIrzyY)=jo@&EKywZmp~{Xwt0hytyv;*PeNeM1y?`T;Vw>4eOo~RRKiyaOsQZ;X0tqcBjHG$T}-7+gkCYAI?0Pyl~l;pU4f3-@%VMnMu{e_y4*)Ux35iw4ImsBnGu?(m^fkmi|_1{$*#>t_KA>lwpoX463L$?j-eL*M0`q3LbQM<*bZ^6R9e~CE|!k@0j2y&1Trq;(@C4U1-8@qW@?n&u|}Ug1?UH`!W=><X0D4ndQTr*vomTblC@m)fs^fjG!xKY=Ldi`tYvA4QWGcYHfqhh8=B<^%#|d*e$WS!w|(rso3ktmS4Rcl}68T)+m|gHIkJnzd-z$cSQ=WdBlceoh-oi=;zndmx0z;@pO&LBg(ukw-0@|(0jMn;YT_Gq>}yiu)x<|lgKeG*usP5tOelm)rWS4HSOUVG7f|rCkmUZX)0D?7fj&c5jW|A*si6gmFp=$QloB}1#pZ2VVW+IUC>UZlHW&It7aKZZ-&K)boCP;%wfxPEayU@T(^@G6_O4XOUzCuJ2_iBm>BpjcYj4uQ2)RCGT<3d$D^`~IL8z8Kxb|NUoFebYa&c81Sn}$C$!knMA2v(v$y>(p&LIQKvByW9)-q0UbV4(0S3o#qzcYL|LXLfrrqrXjvbLxJnqb!9OZTTa?^Cbl~pRj8cRKeVWg#9flyI&#QwwwFTSg~D?AILx(S9-7-31pf|7ZkptW1xDVTo^{q_F%H%ugwPetGcaeE!q_W8-N_%_4DwN7WOAwj0gJg*~3e#Tjct(w}k>Cp4hduWfa7Z`HdCQ|{N#_e8~(Z0pvM1wssyosL95K(sph(Ytwx_tK1r{wVUpZ+V(5WwYVE`TN(Er6+^`XADpE5p=Pa)lCt-odV(ao2LD)d){lR1MU=tqF&sE9MiFX@Uatf*fH|gY5;kOPF_}3dX<)f>Dktfi#szu9s*yum%RexPMy6c6q#;x?-D#0{~%;v$sXy+Wc)@%}G)SUM@_5#Gpa4FgLs8G*<|>Uc-H!VIe%^)(<X^t=_L&iD`lznh`ym^-J7AN33kp&VA4bz(uGufwz<kx1=Mws`K&rkys{|1%Z_HZ5C$MlgBgnc)8UFjvQ(4PldG=>=C%bfDqttpVJ7t?C+zPMI=lhs%L@a-o$?aUYX3ZmIVmvA3)YG83G!}F@Y;eJi!H@1U0|&=a;^uq;Mf@{3vTCsapuj5QRV&S96ednL%SK-GxKBHOP@tTqH{lzl5^Vk%jC>F#+Xl9uV*xoPd|ty|Ev=)%EI_txFSv=qjD7YemCfSM2-mGwLZUx@;jb^c6)d?501y4xWh>$D!}d^kgz9nxX*1G7%Gvx?_HI<<{Nw0)Z9o&GS<Abehs-7)Fk8<xCU9JT&!G3@;*h#?TzwZk<HF36Vbm5)|?$+%gj_$7e&I?<$hJJ?IcRC95hQV~Mm1j$@UfW7gGtNnI8NR^~Z0qthYH7C!fihl?;<^D^jE@SAceI*fO#aZrpcMj^hWEA2NSn-^|8pcrnkHXmr(!zXc@m!k68tuC9a#D1ZTrM<PTBF@b1p&_SpL|Du=mNo6#D*M9^daZMvje1VPH6oQ%PrHn=jRAI8$ahKDsIOL(MLg<4MogDOBOS!V3bn??AtM{;saBXvz>~%<(hs7wi!^#5lnYIjsm90uk9|ZEy~q832}l^|^fDBo&6zE;V&Yfr&a!)&4MUKu>3+7}m5hCs4djpIgY$9x1jOqLnHj|YS_%3SW1yVeb*q|$UMSxy#IH^`c^%KV#vi;ZZLF5~{P26IuTa+1!#tvF=5W&4l4q~#8&Ab=9r>4Hj$b}ntHG)JIyZiXo5ivKZ(!yOS25by@H&8r^G;8bzzg|b8+L6EIU3J`eQ7z7vEPKNUAm2P_cHuUH1(U=$oqr-?f?Yg%bJxCbRIl@DSM~^bfA%%v=~5+60%odNgV<cKL*0}RanKayk8avy;SNH)$>kaYq)^w!*R2Lk1?{Ph(XyfC+lkrAg<+H$=9cR0k=h@KkfOw$t6xn>YcBk;|k!zSGWLCp8~&~H;IU1te-YA5xy(ICdxx9n%mCe10V2hycl-iWj&A^<C&@GJM(anpxz<l-e%ailA2}s+y{L+N?nASJ!eaopsgY(1$}jVg`41HKyzpqtp@>4Ud!i)>{R#j>gW)mnXRxa+GAP=AA{lYUA@g6>C@!Y9zgC8>83|G?_G`Q7&K04hGlNqyH0z+Ni~VpQna*=+z_QiRsW6Lv+p{ao*4cR8Xy|}w{m09oEHNK4bQQSZu1ZABzv4}Bxac^8nf^0Kh%v4ZDY4KA$Khuz4@>Tkhl~hOUx3BDJi3p%-V*wYbFb1TBss0*xM9kNRPOuaKE30<9g+F;^g2eGfLIE`Ha=QRhCOFS5&$aJkj@b=4C7rYCMh}{w89j8R{Cj(R>y<@~#<M;{R2j;%NToE+W9kg5{lZ?2I@t4&5I|r9w{R7(AR9*Y^Z*o51^b6FUgt^ubk>qiho`!C~RP%+uAOn2<ZaE9Oy0doP<YhnrwP1N!yw`zniR`DJ9mKB$iT0;GIvrEeO8_~(EZH2pPYQmG7zaK)<Paxt`pjDv(jBBV!$0o!}VwAJ|c!+BdTPgTc4sYqIGOi&qS3hgV8s@xw=Ye>1Z@^U7C19s~&{}T8g^*FvQ&2c0_Krlp7u9*L-URn>2zsUWCO8yR)4e9MwLbwO!od3&9;pdUvx*aBw)B6`Tq>~edp6Ha!>4l>>X#hY694$gPqmg$6J-$**|F6UmCvdRpp>#f1i}S2Zitk^DBwpHW<*>IosIrhE?v1FTC_tnt9a!iUD5s;_BiCA=>?&F<I}h(u5f3&-QKrv)X?J!p1f+rl16u8y@oC&IV!<*eT2e0!&LK7UOu~zXhu{CK(h2JB`Y2ZdAU?3>_K<i`eDC2&k#Uv+5V>$9sG_1pD!jLm#5*aJyl!kULUlynl;T~mRU}%={jw&U1jTBFLi+R=Tr`@_+o|<|q2D?Wcvqexq9^*m0+IP4>N!ukuLP7+VsZ{pkVYcGuMvn_2tehLI}CxR)`!W?U^4V~N0{xyjdQV=u}Z!Z{E)CmO5K$p(E<LhgMjXZ7M)!$B8Be>Bd?DhcVR{q)9iNQYUOm4K&bX2xv1ocTtT_T#Z&dlG{)6Qx?CwqSF;r!@PxWHkbaNytt7I-lhAaML1~F@s85!?nXl`-MOOZE1(-tuPP$G&@rMQ_6hAgubkZco@gE|+D#s9X!bGl%T%b&(6|#{Chf4v3MDyv-N#8ws6MCsQNsrb63nj~7(Ix>H^qMTZ3nphdI5mYKMHOaHGgybZ>Ldwgg&Wc4Vl45}0jA<Edxpo}rt0PxrO^Y)R>C&?crw9Lj`(UI`isj<{sMK)Xc@>@fCDsE=If9H;{b#@N0#u2H4D|02<zY7qlu-g0=Ay*_;Yb&=I*7p+u%_0Pv%A<rIV#q!UxrsjKahch{OUM6ufQ#JU^NIA2g9uW@|k)x|OR5EFw%^yESiI^!_5{Ojq@}7=;<>P|5nBGP9qAbBHOIb<+C@TQYIjaf?Ay0HCTIzq(Bivtfi1C5~fAVMRt>y_2J?G>YaaRrGHA+Mpe3ife%cjb>Jcjf`k#6W>63H`e^sC?X2JnBa^eCB0*n1R_zww?I!Vmz6N4;9brc<E7mC+~Xq{Or!e&A_w0@MbnYZQDtC-Okl0p1hwP!IE_{&)j}&lQdD@wn-$)t2>z?MkGQ>^mPWg4{ZtI+LVcV7I7t9SB?7LD)5}3eDA@G;T;;W{PLbgW<44br<zYGPDalXvvDm^FL}(I$eINHp0Py$Bc~Os#H>SQjYBN*=;#|zxn-NmT^QgqY$DcX(omW`MKb?s*dBhY-(y>U!Un0iUn&8ECm99lLyDS*QbxFzgrci>z-PHu9JL-s;zG}{?6qw2y7C=sC552j>aXkz<v|zWO7(rqB_5b5Nf3sLJb>HjBKu>TEihT=`aojum=EiSsUFIJ~dTgL#3_IVC=W!Jd@s&byohDXFn`poQ`2lv{m9&M)1e;xRbQ!uBdJzs+feOuaF!dxquLWr9oVMyf_&i+JYox*mX8MC0>~^nz!y98ypsvmh*fGBvW;{I-?Im*SA|*#9ZOI${HY@mZNvDpRhqB1Wc}+S;KmvT33+|C@##jEeX4!_L`eK9;r7SdFy#PZp7o>KR?FAPMLiFLxxA^Ifd>@0}Wk=jg=F;7io-ZG8ya11ty$In&Ge5u|JCJX;7vC#!LLdw6AVnMle1i9tVf;WZy3&SJ(n2Z-24bZ8)pP#j50xefJr=e9MFE1JYN=*@XKlb`Kvd$w%0gds?X7k<gP6x^%-Y_CeI$3;FbIaykH=-85=ivq5Z#E%ahT#Tge7MIke4%Zdh<iy6r;^~+m$eO<{W5f=@I~!N+<8>CaiS)6&tIjTxH=Qec{dcB?ysJFlyY_2m_!^<3>gb70hsXm?mww%B6-dO;+;%fhA+)*t9=sQ(D!v)TU2jm@zf%07Lmb?4Z4kK?x``VtaIsY_%@dllj<hBVkagENRsB{Otst%!@wZQ}YrK9!msDm9l`#_aZC{a3LD5c@8_PIcT|X;4Ca{##F>0O9rs?YDkH7CboxOZk>B56x{tK@p7v`3>sbUp_s&1I1roCJ{K`l$0k*8sW|s*!B1Br4Fa*h(?;z80_{l<iD9qu<H0!~_J$3{ga~3tdhQOK3ij}TH{2Y5-@AW-s1fNpqY*AQG_3q>dbF(E^mj!Zu>TwvS*~RTjZewAVN)CY0VD}BuMDRbaytY>hXbubZ`;IEbwz-uxiN4!Tx^D<;Ppz4Y$9_e5w{@BFq86P5q6f7(Xwgn%#B)gJ{U}ec4ssnM!M%gL1-Bk?ERjp62eu-aeo(?YKu|}D*TzsXWV;4eE7a<3Q8#$<Qf<}5Afj;sU<e9Q3n~>53>`sN(rXXy#&@IWehyLe=`}rZNfwY=8rp!F!I8$+k0=u357vP`z~hlMkLC}0(Vf)E(EVP0At&X)pq_zA?T=IlRR7=7rk>qnd~l~8^B}fx`llPxxA&`!_wBRHF};RIaKqfBZT=qGOXR~slG1vn88D2H+?jD@;dNPz0jL$U}f~3*ak)kq<V#G8qiClr_a~wT+>sA>uRA^@D8`{LDhlILgW+VXxVdqS?pzDUGqoD!}6MtEFzQy`)4A6j<UUO#ph+B(FS0e-4^0bLzF%Ct2M$4jV$a&s6n|B7I{SWM#Npi5t(-43Y35uxx9gDVZlVN7zalY15SdOtgB=UgxY=E5g%TJd41<a)M0bQ0lt@GR%s(CN=k~+UP;-usPDds65e=3YN!1~?6VuYt{q{B5F?Dnnc<T&G^`Nv$v?D!&t5yWlzIT4w|Nl7ok#sY=NSv=9vJ-MF|%E}ho>i^`*6k>&`|0!i0V~zp_IpOSrHIzqS6W%Vil~xrJBCv&-bd{RH^aE=05HbvJsggs78UGR4v65JZkl&*u$3B!$@a+v^or_!CYjQd9NN8b*1GWR-?1qRnQ%;`ps6NP7wSQ^@I$Dody6KCWRqtB_1|I=Ks@|XBMUO)>E-+uu}PXVnkEr8RmRuYRgSEFQ}q~L3aCA_;ITLf2q{kaK{BVCf0P<ZDrsY|4SsPPF=c7L`a?LIC9ZyJ5#orgZ$JH^s6Boy;ctpdD6(WL9`Tc`{ZcB^80T{8ZY%4Q92}K=p)a9O-#Z%BGY(NKF2S=3`|QL?Yt({P@sexm}H<pE9AgbHQOPU9GO-Q*}I4%o#|cX@Wh&eQBbb?@kSx;Sm#-mNL&>@k|dI>)*GTnkRq~xTU59$Lu2RmD44?`$ZU8TfWac@$v|dNb2bRKAJTtvkF-)9LSlyMoy4f4?khMULm^sHN-)g_$Pzw~6b&o^1r-UZr)dgc=G}J428}_43?LElnVUCy=BhU*Q_3nMrnQBue&*pfMG|;mVaZ7_wzcj~<KTH+GrLYs(vjtDCxv(;-RK@qH=JF<4<PACCBiK9L0N^84mWwTg-XkJRDr+=Qd2#d0Oski4!TK(e?<YZG2LPia<p}k3|APa#Q*O=y_%^2${18BxKX|iflQ#aFhLJ#(tFf&RgGF~hyu-zdM7Hzps1R(jn@=n5=r7YJ<e85?i*&U1w(*P8owV@;^SS$cf8vXbkh+Tk%BEMHZ4jx{cM;Y!^>0$2b_oeDj98*FILs)0C#!jUVv3-*^S(2;tz<#V>de}_Bg>ECdbTwsIl`bxM%wddcxdgsw%o$*Ew~{&8UZYwF&8V`AO)SzmZKahRg)R3{?wT00`+nV%o&pq<nclxG>l>tsV}879p2oMu#173eRH2dHr`A)?Yj!dNGu23^ljG7_IL_&cJX>R;><EZ>lvOEbtL^<7Qz6ABho`?Rk}<V!ACb1hEMk^k?oyQ~C`~OMY_->k<lVHU*G}7gQmu(t?qyU`KLP84S`=IAX`7rOXUw0zg1{m@p=1z0SE`x}w&SHwv*dVY^-SK;Y1uLK!Ew8Ubn=IS@BB#P3vcfvnr-5UJGV<r{~(x*w_&$j#`PwY;?>7gJNo!_|F3D5()V?Reypo}i{{_f9EM{+V)L3QH`~35vijwwMXQ7O%KzgR+2+$e3~(np)KBXoWb`u}vZN78t;>2co46sJ?74tek>@Rm+6AcarhPdFvsWGXW17f%d0rcou0^9OH`OOE^!a%z1q{N0L?n-$F@7a-2jYbIu?xtA$jALgdwsd!3R0LIYU$vnqcbMH!h8V33n)A{sn}{^yf%@F(2NI9G4x)V~&9yOel7tGdc}(Oyo$xAM(^gs#LDAyuvOHC^BOo^dwon1?bfE5RqlCv*@Gl*X5Y`_~74Gq_kN;Nkk&uh*!kQpXx__XEk`xXMmPMnKCdVfWxoWlFnFD=Mh44<cXTPpjp>W~IW{@Ks>c7sX(3IQy|v)&_nXq;!6{s<EkFmsSXVT-oa4<P`@xBl=wmOIAS(VA%Xd0E1N=SQY9gLd^{HOW!Y~JDNjVr0LBRS!=Ky9drDH|L>TnVgqIkb>ATNLbY59B4%LIfUva($_~v!$VQ@zDFr*yS?<3zN%;Iyc2!fV47_1D)E}(Bh3nu%HO}y!qaH(Kn1J*4^fn^hme@65?Kd&isN+Q8%!NjiAt%ghQ>VOmn4IE{1Fe4nZWam0iso95tQ?3YFROvC<R3kSDfTCs0VML*q>7WmzA{zr`8d$^gDppVI>^iQn~|RnU&{1rHrthN0XsnqT@O@+lV$~N_8whXiKjg{Gnf;)`JON*%$&2s!<me;Q#CmV3M4!Wylbw8&Ob#GMj=5YJ2Lh4B@`VR*_xYXtoc&8BUq8SviEdjV+&z|Bnx%5@MEpooZ?{plBfi8eP8jfFQFpM2W4qo?uT~1>_5KcxLG@JnEMdfQp6o0Rm#bPp4$az<4lGM22?%W%nu*J${B$f6YUoq^n^QS!3IxB!5XLQBv5}2bNeOw4~D>41RT{X8@W)#>zYl3q||$XzqlP`b%TRXvp2G_g8A?=Q;RtQgfWwhXwafvAFE^_%4Bi#^P+2NkaNbW;JH>#u>1!Db?VPoTenicC?tMQgHNWt10vD&=mm30))r9ZaOqzm6NHsoOar9=23JZ<prpgM$Oj;7%;bryrigddFawvR4c9+@Wdob-u`P3{49tBcJfmY6J(Dn+?_=Ngwyg<9x4ix@pk9<WyNlUq-0rDWA|aYD;f`1u6Cmee;V3ppW5q^XM6TiHt4XXQdF-OVmLRNuYmI<;4;~d<m+Qj`lH|wMq~asGWAr=17bd<((x#c`k$c5AXMbhp`mzLuK-~Mv9N~egBWvefZBqJIi5?*}BDXc^Enb(Y)X^(;v66uOv|?ME-WeR`*)49G<^q&3<`nqDMnMw(1bZ{h8?{PHLmV4Jczrf^`UB2tvtEX`l;{6bd-(*!Hn7`NI82UpofobC1{zmB1^n2N_(Ku5HQG{Pu^;*B8_88hT*WEzu!8oXAR}!2<q?*eRM({S`s=DFz2}+*s5-?<3nR~SbH3rbwy=G?{Mo?pTI%Krqj@hI`Z-@#bkT76pK)(2mB`FD67%dZd>HHzD-NZH@en}@k(=gJm7mL2HasCWN)V*$#K?mCM%<)Z`{E$WElvjju~>pVelLC(%kBA`z~eRS!;S1H*QV^AjMD`P2*)5f#b6U%23OHhv%iye_Q$gp02rBmB=JO$T&zt*y5+RM(!oN==AkPFWUbS#DT3{8B$9G-(z#0>;C3p8gCYy-YT!Rm!-Y^hxa9<8*LQ4iROAt!!W*65^%ph-v9QRpr|Cc_&Shhw>H9toT5!vLm==c;AIJ?P+F35Dp~Wz2I7JiZR)vyneyCFQsyfi;GeXo)oBc^^vKjuT_;LOpS_jD&2k~yL<8|FI`*>amG|My>eQ(W{X``l{CJ_E1zT|33n^l5<?*=THdI43DT>!lb@ZK~bPKgP(QWOMnxVrKMjVwsl;gxT?DQCqe!f<*Wn#N4>BOGDlgY1n5+?)znYra3rj#7=*@D-cVbLv{o!7C~tp99=+@r<0^6I#V)wgOJsy=+;Ytg6jx$`jXgw2GJiv^bF#5={5v;8vID3lPU=5^3JrLLO%4Sqq$p<X<Or2yBYB4a}M-yumy-cLMrSM+F=mZ5g-?GG7GYmi&3@M~|@p;uuvXm?*764>X<^CvtTolb{~fgldBH!YH5mGTO&y^wPaKk=Th@b8^YzlD%O>+8vNtxRp({cQT^RGOU|`2i#T$*pvif8bPUuiV4wicZuMJqldbbTHx3kDEnc!pt3QN!o;jg0d}gbqg-&us(`OIWwb5hz)HO>43Bb6`(`HM=c>@C^apzWDb;Jp3-F#Td<;yo2qvd-qSddWWnw~G=#NK{5HHPA{725Ns0nxD%>DU7_-o_=UM(xUL}xn@<@3=T!tj=RJ0T>o<YcxSoDRCDh3uwYa$Isb!q7J`E$-7%L-5<1=7<;j$l1P8I%oT>Ey`4vS9O;H(;B|X1JM>{B;pkOvJ0CYDv(-{3QrPXBBr7{fx(hBn5UVB$6}!=u2aIWOB;~iq)ge&FBv>OsF_XK-AcP|jY9}OM+wJEo-?D2thLJoyr&?|aw4aV)Gy3pTmaS2C)!WEfQAaFPk{~{MNnD!eHTC|88gX&8PT?eZdUtg>mUufjlox>>F9Z`0Nwt2L%X1)Z{Aw6d__dOvi7o)K`J0AwvuifIB}~9EN5CUO9On!pvj6(=nDh&c&WpX?Jp^U$uA)MKMvquGv!;G=_eOrh)xt*fMGNJ*<7P7NXsUH5hjM^6p&~%^N2;`au-tD{yMlx<dDZro-2b2`!i|Y21)6um?Tk>Bq1HRExUiv$j@6Z!0=cXD<I+#1L9kS09O|XpL)&j#nUI8wdS(M+JGwlmAXv(yW}tzAcm$60-X5YYjhz%+94IX{WcCU(R~}ZEcYmgdB-Q&RBDX;Ze@tVDth|C-CztR814Ddz@?KqtX$)Dv%G*WB{VpdVjlGvJAVAs`P{$(GoBX@#P_N)`1#gx2Tdn9z@&{P3Z1v?IruC*A5L~lT24-8A3e`By!gRr1}G7m<;HD@q9qan9U+q-XUCal|HI$fGOVgTxYs#wJ#8)c)imDWAFe3)AGc;`e5&lsn~NTj^k4n!IC7*wvnU6vEtxFJAPo}Cje|JYtzsN_2|zQkL4yt|8<hAwW}7$@RTh$m)MVo0oL5>V9*jGH<rvirSJ}jMdZak_FoU%Ea&77*^umSM8Q`rid|Ko^-2SdIz*KLPqgHl|OJM@Yf5mQdgQt18pCkxxQCd8;Fv$q46k$90YY<x-xrPgpGev3|0?Si00cphYq*L6K2ZpAB?D#+r>5?V<_B97aPB||K`*DR$vqC#g%eZ%00@7z=HkoS%O*W7!+RfPMLas3l{rtv7nG%>Dj}ngH@?DY%#mN$<xTK)=<&VX+6jZCVGYCZV9lMBtR}ndN@({l{Y-l7v!Ldt>Dw%9lhDQ4=>S(WHNSR~}xoLe==B$o%o*Q0o(Z|0CVVF3_>clu8Ztks<_~=VVhTKwLeFyz@ha@)<X_1ct#FDW){>H}gnV=kPSVc<#vyqI#;byDqb+3dK9sr8e42L4qznJjApMYE3S<e*~DC}|?Mnbb9nYB!nsV0JH960<lHRikvq6A?q&yqDncJAzs<qrekz>^{#lviRBve<5$+7q*U(|w=1=z$w`&)5@o5!{1Rx_(TY-4nChr8=*=7F0T|pRSsm9{I27=D~@dNHQplIIQUNw$K@Y0~OT(z1JU;?<Sto+Yv3GtmLA44aDbD@`Hkg$i^q0p34>h^s_R6P(BwWERvB$2EgvzdF=Ch<vpjBpYCaQo&n|M!#}nGhshOe^cDCb&mQClWxfw!m+=nu)W07qdY`W7+xYnAaacOLm5-bLk+NwsNSu;U@yZ@gs3A*p3oISgvg_JlGEn5&0`t%fcQ$2;yM03nroTc45I#Q{8oxcq%#W9;jR?TzS4mvoXMfQbYKE&L6_WR@o^*D^DtWMddrRtr2(^T9E*xU3NLhTh%pU8y%}4e|dJFowPUX-Noc&BEGG&%HCQ8V`5OQqaZzlwHz(CEhzO<JWFh7Wi4U?&P7CqFesL$nTbfO5BA({noAzU&8vV;9olm9(uvlnXc25qFFPHQDj?vjkf+BCP8ddeq`^dMO2II=R_goEFMiu@0L2KT7lqPu=9TkeESPi)El(*vZLc8^I&@Ap9MSKWKACXC>}j24DjJ}a_LOXj#p4?)j-w4H|pyLF+)(V6|(D$}RaOFO_g)zCk@bJr>NOI0B(+i1fZP)|8E1G_KB?2shwK$}?MC+5B`$(p&jnxzPt87`*C1Pcz5Dz=p$eLbFY2=d3JXz5=l#CaRy3;4Wf#W@8@XBxqs#p0Fu=6s_njY2pKigW!14G5YQIwl!FUz5gBTssJVx)WQ~c!!gTS7FCLdj)6wy440Wnx0rHc=zU>H+o8<>hencM+w>9#;QkxjsZC+PdohedZw8t095yGqbnFu!@us)#>y26{>Rncws;&2xJsabi!b$cyg)cmSn8dJxcva~yQB7e_eGX3gET3XFG`e-2YFb3n;4V|F;k0jiYZEFfgM@hd_sn7p6kz5+;tydhgh*%)AOQT6m$~X&eW|j{hVaT`2-c_x>)8gXzG$RkYKzrjK=)>H-CTXcWSBzb=qLVNtu$o2XRuVL=h5zilb#dcs$C<?t#@`QQu7|-h2WvWk~;|*Yg@FWP0qj+Vsa2RuX>ai`gmAXpdjpff8cINKgkIXoI#L=d}epYHYAxZWm5Q1tH)Y2fk;2<kA5bf(kl9P(|6=!?fx-`o+<@-<k15nklCDM~(Ntd=z;Z4EED#CJ<(hr9|*dS7%AF#NICycOE$3@9Y8a>T}ns?vBD>=lUkw#PU~qmXlHev;eHm&^flGmeB7yw)$^|{rsH)a?3hKp`WxAb=VpvQbaRCI$1Cgy*z|xLSa{KnBbYq0=t7K*H~g`Q?4l66@c?riSuy%eHytpUix~u!Ps1ZFvz3p2IX+Q(Wyj&ta>8FECx9Hu>WK-iL?eKMY>nYF#$)79EWxM)W*glcjPUMa|D2r7Iwj;6I@s+KpMr`Jg#TO!lZforg|1TgZMHpo<H1|umCkAfjqRASpxeOAye1q#ZEdLQT{wSRU;(bf>QU_1>vv~<8yTTIO}V4vj@&4tn1V_Re#`MWQ@U<3h;T=iQNDKKK7Kfb-uw0Q0lUR0wFw|{$rcOF!rfx3mY(I9g`GX`4%lniag0@mVVR_t|l<-M`A@duo}z)&p5Ns7I9UFNb#$@Vso-XCsat2>c&N0+@IhYKy-i8NS>ZSwIN^>BIY<^Ws#^2JPtmIjfy}9P|=O=GhYJ@lUXV1|4co>#}k96r2lpss{g4oItU4A5HWRRBGp7iU*3Q~<o&O&IN_(&9B2;~?OYo%zn2yrNH!u~hRRFcm-(F@-1C#WjuF)RA-q2wsRvQa7>ENP;^B2c9$m&-jva$2W;uo~Ruak7L2H&+l^8fE6verz@OX(4Qt-is(Y%I)iY&dG$##~kv?iET^1iMaNQFK`hc$^EO(yfU6QZsfAqOb$%E!<gQ%sadkOBpms|J)t{>~&nZso~ehjQuKFl#XY5eW#ysa!jB3>E>5Fzks3D+AkAoY-NcAS)Qpd1Ys+`xq=qGkwYZ4Cy`YVKl*&LKh%QfEKdv7=of!8gt86CPb)#j?lL{{qKct-e3e62?Q4yx^q9w!!7JFpjLT@`3dmEL}~z^Fk>YZ$iG*S&nuRIt~>K^HbZuXaLz29L53f<M~;;tJ!OR3ySYqHIO79_)|@+JV9!}J1JvAn&G^k>4Nhm44J9#-5zCLhIJzZw4D`{Zl>0Osg3^$!nEWG4wzujwY^4L^3i$PouX_r&uOUQaKIb5qg1c2wnk3i8ScEz!a|UrW<?G~>efE~HPD2GS)AjcKAC*+4o@~jfvGHZr#Fq364aUmj6m5s0i5+6t5PXAn-<TCafNCUgj4zlqd#5}Im^8rn_Tq3c4Ac*tq=fX`<INf5EewcY<g%2H&oWt5V)DNXRM;Z?EWr>TQP!M4(fF(jouyEMikoU~2g+87-1U`4={!kcm0?}k3lPbW`&mtZ{&r-)kamNDKY8+;NM&6s3~9YQdZ_z{)+x@*Dg>b1@3#Nh_?)Zxssa)WO$f9cY<dvW&*U^RBBNts103p-(P_E=j%G8mNJT@$X#`PF0L|huEHTf*)Vl_1TSV(pX_$re7v)u9t!5Ezb-|D8%ls=QZ_WkAK}&VI?peCQ*)w)Cb48(cC6DW_$UqGxs1C#*SkJxYf^qG5G!~7V(ozPDqRdiaxI%R8&O0kNzHv6uvion5-ATg47$-(v@hPR47Tok>EaW?hSA@Ei$B%?Wx-uR50A2)VJf3Ic<n8gNkqr>~?Z`O@pt;{K&~!Cy?S&>r`%GFp?kX-ohIRhJYGRqI*nDL94d_S35;bQ!SJq|C^Ivv&m#We()p?_9!<Arv=IQ-HRXRU*OhT_E!0?Xg`H$ClDWLi%jhw#Aq@IQ#@+5w6cP6Z$T{R?}Np9xf@3>D)LoSoid3@n}aDXXl0;Jc*R6{#38IA8Kw8`Z};zZnT7_1WGot4<;>-Zl!0o?>eAYmXh`a;nP@(6NrIGF;mS@h{I4eW<ZCV2N?hFna+mbzklnBEh2>RIZ{b--~fBU6)jDBpOCQ_-vQ*mg(#V^8~_zy8~Pp;hJ)(d#WuU7F&T1RR0)3ovrfcJN-5%`#F<VM`Kb%<F+5VGHK$M$j1EcjrTUJ-uh0M7hMTOq77Rjs9FiIIB#xKi6ZOZeL3cZ1WbnK`dpd5tI&phbdb(Gnif)O`cw&qiH10FGc*QO<kvWPhI~UDilfv^nzRt9!Z9%JaNA_++g)EecZ%x*5NxQ8t%PCiD<cix}^k5X=k??ih6Xx127F04@@(6vh#J1)AuL+;Y#gDoBtN~T=eMwSa$XEyHhYOc8i7hBRIcz3v1XbAqkRlsrG3>260Wn>OX~=ztnPy3PiS>{+t?QuIppPdW;=>kmfiUhpbv9yub8;utpHPyQQ%@5)Z7}9cX@#wTetttly#b7QoN|oSBH_aCkUQ7OP{ES**o)Ml3g0QNthj{@=;g@xZ7NgW%DMJ`=a0f8E&x#!W$?vzqM;cG`;oVKuBWE<Qe@vr*st1teiDSi3CY^Rg!;M>Zt~OM+HZa~ct4eqp@fO-B0Nkltg6?}+64)WUaudw@r}5ULx(^|Twg!T<klE`)usD0WEVc5_e!LmCpug4aQod1ZbxmzJOaN6r#mjORvb>VM7)NO9-CFX5!s!gzG_g|GB%1KfGY;_v18H{QLS=7qRp9^SbccJO7-$t29K|7eanT;b%}kZa}ls|T=L_Ua0XrJd4N6ppQ}OMaxNM?NB(Vgg#13?o3q8He?;QWEu##e6B*NRa3<GA>c%e9tXU4q+hX<3n-k*&MCk0aP2+S;HDKpq2xsErFDqt@e{P24Hg-#;lR<1cjED;Pf}x4*jeH+xOSVVRJh>Buox_g?H4>lIc3^J1)zbvZss(uo9x_WY$=YFxc+^=jca>=1|M6!hKf6O&=a!ffO7G$?+iU<Ij`A6olv>@}dIs-xhP0aThc$IaiOtF?G_hLa0TrjzSS+Fr~&KTE$d%R-~Mh8PFt0yO0%Th*ydImYsyG$1pE_b7hM$Cv660j1PO}goaBWP?8{NWd)raC}9gzS@-S*ii@whNs<&81<h&<lfVa@GZ6#hjnYSUo8O8HKxN#^6xKc4bAVX})DS;qBd(laiJp*zS6A$3th_@X>b|o~9f`qW)6-}fJ|;F2ne`$qsXu5`D+Vb7--C~s)Fei0UbWOEPb?3Y{TU9%PW|fKQMm|RI1OdMXw?ag*YuG*F2<DiD264k5p?<1rR#UWbp_DtpusCQM{3v|oHqKPkKzR)a?5u1&M6isNMDHp&BP(jmNk7OX#yW(>VdUjR;t~*#h7%+C66p6pKebnMhu9@!+HxxDzh1o_X?TPG`<lEFY5Ksiq$@~+OF?@TkUAm&?L_23b6BTbITALLgm50vdb40H2u7!x&b8E>p>)c&3gUs-_fGcvGHOs%?JHkFoYibidSK<mxUyNpey{DT{u`LT^ePC&u<z5XDBf#j{WFLe3}9e@B#d2IF_=o5Qcmx(tlCo0TT3rfaOSJ)Cfh!8W=`HikC*lT~Wi-tipmLvp)w>YHb?%rl=-NzP$~?z=^z!NtQSzOHI|VQ>a0VEA!Q)(vtIhAX%vyO+F({w4B`lu}?YS|1wS*SgI?KN{|O2uNyQrY7|UBWxc^=#}1^#t(^nC5NB|fnzcBTKQgF7-+;lo@pSJ|K;##XfLZ4~mw}Eb1or#QkdIveyNyyTD17C7fJCd>VIlXrJ7>-;I~Eg%B2*w{F)(E@4Q2?fi>rH}4gp4mC^c!6_tt3)`<xP;@vDH4lUU8-Gh0llceoHBSJSnzR>=5*f>MVA;Ltn4{s;rq;HPs94ZNTW#Fd`>M&}{A%zishE0#MG0jO1dStMS;CJn)aW&0J;K;k><e~fwe?A_gyF{83y!9KTOrQakyfOl02hb1L}N~4wxgOqxc1ra0?6Y;J$a$punVV5Qs2w8o_#8?<sd7EXcPK&OwuoFkQNLy6kaFEn34<=l=1roNwL5LCnJ>DA?&8Tbtv+$xE%ow0;EmuAeKF+P<T5t4XaZ%Vg9D~>jguDpd7T0fJIvj&EG2awm?AX__bJ8IGBLERGvK9YDV-c@1K?p5KUnje}JC9|r<K`u_bOmx0Pk1`Nh6=K?OsYFwamRc=u}RQ^v<&)zzrfZZms0I>{yVoJwqMN-S_@rU$W?poJ#-aNs^3FesslhxS;FZY8fh?dxZUwFbedW>-x8WGDIP4(XdxqPz?#DdjxDwk;Wg~+Fd2PeePz@-t4uNgH1e16X*skdHvFj)iQhI!$do1BgcsI~NS^b=qQ2F0S=#`CsF(G{R6k?`Xc!eS+)q2V1!YR3u2fYp5N)S*Fpw7ag*I{2U!@X^2p19^L4l*H>q4l9rd2Anf^$^d;+u#83bgjl9WF94vx{D<afxQ(8m~p?JC}#!FpbV6yZ<Z?H4`XH$5xGkDd1%2wVsrp1(2Sr3z;RrpGL>BkEqW><|DjDFQ~0o&a?MOze&{jDDFUq&X-}&nZJrkNpu!zASQC1QAv6O1g~aACU}2C;fN51)zd<vmF=c^wUqhj9=dlY&PCjM8EM<G`7%rCX2d(0nnFtK@E$49?;Ez>tGX=2M_VYWFA)3CU(&m;LQZ!eBzsAv*!bFjZCk${i7JpZCs%){e;#L#<uyEhtRxU6>B*ZjB9Phz8s=<^P_G_JwAhO6y{-M%TV}%$94)q1gdz<l^$kSQJNm~~7=_jTiI+q5V%u2of)#LP5j!R5%1KT?%C-L|zcx{Amb+D45W%)Z91?s%>!B;;oI7ju3#v3^X^2)sV9{mJsJKgyQWR43w87mWgQzpf{<{37rxV3bkDm5=o}{DyM_aL9D{$6eUo!m=3dbJ^Spn*`m2<`|EBXUEH86M-Te7qxmxv(8a6USjJiqU+*9ACVxSO7nEPHVy>v3`jI+A*H5WQ;*<Ms+K8Jm~{-MF2Bhqf~Sl`0>AFlcQpM=2`x#{Y$L<{L%f`G>d%db!rmZ7HlS*N{dm5CcF&(GRHmx%4qwSTqk^o+#BKqEk7^2KhNa8;dfCa=jVw#r%+~Z?@Zdv&)u7gt%c8bk1UsZe0l3u6qh%`A>+0nocF?=#T~4PAkkw>+jfRq}+QKQwbq`34$0uScSSgkZs0<uz~}ArseCfs#Y`-G_1^3?wx@PFZmx6{Yai7DwTFEuwq$hNaGqPUPEeltf^3LhPEP}crtnv9yeQ;b35%eDT7lBKYbZ<-LIq}k26NH_P_{A;UM`d{Bj_{MMw|Kcx^=XA;NYgq^THk{pQi~$vUxe#1y8fDRa@Q5!skcNGCnYC=Hue6fDlk93ELni*WF<KNb=B+LMwYdUb4ul@!hd4%m09QpoSb^!)qBMf+c-PdF><@l$`meinU4XvGSQLKnr74Lv!pP;x6AMEqeM(#oRL^l1tgXo876JI_;}ehQdA_hPzCXbHTZd+oIzz8gPnqrpNL#3Gch(eR=214>|Ov4NTD()4DhtYkW<>CCPHFW}$T;cR$?d8P!wZBeRE!AKbcu(9V+WT?8<RQcgs%z7QTuYk!@pc7Rc{056wMGP;$o#!NcX5Q^95}_6A8q{JNp-MgNg!!ldArelEVdO+wOmCN&X$jF&Fb)FWl3Vy7rJRqpB)%U)2xFIVK@8MItw(?3qG~|aVqKGq79Ig@*p_+Q6)M2jyuBpj3>^7Or(d6D0gi?IQFfhI5Dx;3M{Hg!Tb-7Q*e9SslKC;Afi4_lnzP###{j<VjLZ;=Cc}{zS{rOcfOlNFZSGyn`pzF{;<p}|R1;<k{@U1-aHFYIa8iGkr+wlJ@pZevj7J24pE4m*z)p2j?(05tJF4CR?bg3&^7&W@OJG$Q5L$c{5wR5C6%L$9eb2Y%rIYQCK+Y=+{AoRoyZ_nj^W3=}k<MftO)&4eNPL=2Qc9$wz%$WA3NmKFyrcGloGLh>`AeFovw2Ws9pGY(a1LPfqt#Z5PMCVskq1*W8JN<K${i0_ppUuMW6xvw-B3ZHvfLRj9sk=23Lg#vdJwC?e9Ybe3EuLI$Ul2=2PJ(-*o6a_fJJAlzFpk7RvksxEXa#YalGFNC;csd#qe_z7hLD&yr9O@_%fa}4~X(aN#5q(@Ejm);y}Q$CZXNnT)Y`2a3T<G=2r_aC%dE$NXDRAd1}o7|CV9-7M&euB)BD3`4<>saOEET9Ierv=_R7dh8QF`6PtV|%ROtt`2mGsH~X;w`5`4HPFeFL0dwN5@$EU~kI70Jmj)_^Z7?n9ztE%yVwca|y@ZvBhlha%nP1Qi$4Ng%(m-AzoiPs~*N=8#eUcMW=oT609H>>=1Kr<B|GS?&%fAiy$;Pn!y(AV%c=9P=Dyg!)U)`7t<NlNYx-Y>;3aJswlfLnOT|CY_x<)4tyvtkdoMYns5MY9lR9F;9@;gTucf&^(8inaMu@Qd))9Tf<i332>dZAwT=|Tnj{Y$T+9d>^*;*%3BhrZ}l-GiNabk>IiU|hj`vJ!i9rGd)Ft>e*}ni7MC3xoxux5*2oMnDH?jzJ*9;~jx5CqDQJhULGfBP`CrzUW%0r~$p^fqnsJ-D-*F!+vPey&zfx#E2Jb@Oc5>I1YEA@PZ})X<Shmj2UyvK>DA`K%y);q%ew2S5cdg1)LQNx~aXrN{+u;wK@7q3(Lq}5%9^98KN|Sm^3B8Z{ajLGBXsD6nwM4$|f4wB8eacbs56=9Ok;CpgSrbvX~uMi_T*uF7FzOI7r)GG%<^EAG|m^YD+gYa(-MQcRt2d%dd8hS`=Qt^nov*od|HUQrI;AmHq#1_7`*@z2lmv85D#r=RHA_Vv&(B*Fg1F|D-nqI;mAkfAPe?Jd?E5`5ZtDWY1n5orSb5ERqtP0Oy#t_iwafUC=_F#+Ao)#<hNhc}*2S+$J0aSpI${<|(;UQeA7+PEZR@VsPa7E)00~W25U_>tzFd6Rl+S)jfdZCk@${3KAVFf<=e)LNi3kc5Ev=-(f8=Z5j`RyCieaFKKr(WC-Se2C2bWykrH2sz_sNQ@EL#wq0;?e9IWy?U;FWR)nhu0li&{-*kY`7(s0fvxyjQ7UnH!{&90*m1};xNTyodE1$2bQD3`?+N>6CX}bBJJY~hyRwhj$J`=%<rj1ne%J-^3#)6Edri)dzE*P5Nlg?q(z3MoNUv&&i2Nr`B-<i;jn-GkhW>K~sx(;*I(72%c73!)AK|xmYh*qFcTTN==V)xRfxFn1e5YH%r4*zwGa0~!2M7<D0flU@R4NYOe(_v*dV*NT%KlUn+R>=DYU=n4mB<-GCRLdP`3DQ!CdD^4^2Jsgo{{Y(HKjoi+CP1^kLgUW;TwAOy@MKvND68@&8NQ<xLd1AUMGRQ^4&H>!Pdvl)2|#h#$L#+!1%hoYKV0Z<55s5<v1z<P%{><VRf!JOa0hd+-xIh{%vW>~$!b$|*@phtZbx*897LX$ztF~dVa7g%f>El5B}HxRG37!DX09{#qNWJ2arqUIu8~3mqVz*tphUDG5$*hLPYxrdHxpLmd%|TQm|30FTdA{Jy9YPSNm*TINRmOZkX3+pSlp@?E{C20dN{L3^|3UD+lH_mA3Z?@)C=Wa=~%f+03a^6U=zq{@4k=wop&T+yhMX(Ex7o?1!I8ry7a?wI727`n|<m^H8MjUh7XR*b;1j}<DiXbWn&VI@de`${lW4swgA*7^)2<m_FZ2T4jv*OtDga_-kLkdC&r^5JWaBa=AY+>|3o5!$nGwEBI7~UtVO;bIA@}9ha%F8)ylYtzN<S?)h$I{1nqdGj*O|r#EVcK;H!BCw&mB$FgaxIl0(EoQM``1Oo^v8OKklIO`Kj?yJVTi@6w!O!nFDTJ}?unft%6(JRo{~B1F5K0Lv^YsR)3MVo2AAbdEu^{`UK8z=Mr-1ekTQMn6D@D1VYN>Yj1Q8xc!TXnDxd!j;jVFk9d!jQa`J3hSlu09(a3a8LLN{&a+QVX6mnxVQM-NL^EI#C^~h4pnV17}t4-(WnTPw9}sqjQNi?N)Q{q6VW*00=sDsUJn(9o?X;Qxq7Q4bElI;dYD|Fl*GOW{vKIfB?$iF_Em8e{M9&A+DdIOt~!7u__swWhOs>)&APIyLlRg-o)R5+bF?<`B_#z#^rj1HkRDNPD+@(N9>FrQHNR<8&OgQRqpi=9v|VQG+%YQSF1RdIQlG8+ug|Pr!3kY=-3(T)<X7Wa4>8(bvV->8W%~+x#(}?pnQP6E3(-sXqa)b!W;}R{H)uLMcfrjpw9>6$Z1s!R*UB?LHhN}ORFa6&9!NTy`wNL^lltOfiwlQB&_=tsUomr<d%q@m0SE^CVXjrjAOp_PVv+C_r(h0<Te*JCzpn`~-=K*=cfnUdpWoUE^lE{I0{DaXb4$URA1U_=Xvn}%J|r290m`Hv(ABF|Od2p7WccGp?0c=MoL*gLNtZku-bEd1$44oF;NEXWWw+?`X=t!SD|NbfZ5mmRSFi%p8k5An_Zsv3+tf=iB5mN&nbssM6x7yv+I5I7;gcobT{CUQ{Dq|v61QqjDX={UW3j=6iGO96w*9;!QfR-j=k;j`d4_+$EJ)L(TuDE|=em%<)WZh8UK$kZe?5<?1Ws9NL0<^863Kn0ltcp@ML?~aY=w|de*-enyWEU~#xmto4La9umJD73i|1C7DM<6cK}z}TN3*n{T4Iur8(POVp42(;7@9Y`vk@p3${k;V?UyQOPWuD6v4zezy0qxUuB5h!Sim0*DH){wP9WWwiN;k-N5c@a@mFf7IhuKTPeZ+s3MnILjuIi+$IGXv;yv>lNCR4{<yv}fi=C(DK97y!&Q2;cRKxNU6Tfm2<lJ8A(S;ciIlOY7@1Q`jAsH3T77xJO1|om>cZumfd&4e8>hztS(6RN3at_q{L(6mLVmujDMK@}A(zW8=;@TrnoRuf~d+H@fpIol4Ml4VNE6o%U)$Fu;8*kcm^EaPEafP9cF1$Ba)=`f$9ngQ^k-!Oq_FzkaOlwj8E(s`tCtxqbddM=+@ydD2y_$TY8Yz&yr?t4+6S%-Nyzp_-S1)i%gBYw7);umkC5@%@A!Jf9^e1PAmmT8SqPKdTDy#$alIjK>GAA=WuTIY~uVZ!+9so~*kxmypEO0>Wo2xkMIAbZy8N&-`5u{-rO!Pw3!`nn_G}<8OmDjM0*>j!GYi1zNP7uL<hxb#|fe$9%3wNERo9ctE)I|;1B)anMhU;nPz3Z!Hc3)^66Z*xj7lU{Tg9g-{8WSxCvAw)2g(a@A6aKML_ueeQuYW>5ZDVm21RhC0-^+h;er|sw`#-lA009>Id1D~~jM<wLLs$`@PAx#zu~m4n5$V{Go^`~DFSO7>;YH$3_DJH-vN>olRfId~_nUVM!W0B5KE!49;ub#;h476U=r&DW{h=dk94?g&Z~)CtXzg&hB=Pof%Um8X4y)WGI3E<ZNE<Gd7u#iGJH<ezAq)=4t8CP|0$}zsVl|D_QLQqGM9Zw04QO>uqy~Ljs|QH92`Z(*t9jEHk7w>K;Gw#Dy0wwz4B7tE=ACrAQZ%`>KFG3#;IZmB`Ub#iqBiPC3rq&RYUojvox#E&f<7NqWy$1kVxp*jMPlBH3c|aur_AB??$64J8f&<6$&TYK_3~6+#!#CVbp?bY2F26JS|?|*Buy&!-bLTjJ$y=?nqj36MefhF>W(vtYM|DOS9_6uqR!RSw8<F9@(Su(&-6^Mw1b=@;wW&HzObQvU7*_5>1|;np5nTvs^Cm~2qS^05EhTIegi*EVOt^UtwMxO%c;c<(_qqYTIOOzTu6(U%y&%J(b^cP7?1fQ6m;aDCErBZv#U;`AeSA;2aX_|=wiLjqTf{!_OtxiTE@`+tViu;&97#gO1~jshPL!7`%)idBRTeTjf@<`-CQ{05NB-k{z6e7JWoOm3h!adxDC9WL?rUd%9XXu)zl1FViE&mIowc72*DuBl5oNe!Xu7~b;LN?T>zP#Z_iJ@3_~>qm6r_J*qAoC`6&?hdl^7K$`ZFX0-75v^ouAOJIPKzB0vj(`tC5#>NFJo{i=v_>kV!MXjb7M-_8^AAYq{pJzKSLoBsBgaooPzc>=(N5cTxn6E+Cg0)ckoh{JL{MbqFNObK`pDa^xSAzuo3@>#rPa<FnE^{genKS;TVB~OK^{2(h+k;1vo&D0`70fLTvdlINWILI<I%Eb@U>Z7Szg~K|W*o}Fv1hqe*gS2?%pLG|z-RN~~&6Wiy-ON@QkVJk(MZA?SC2sz)jhB%WM%M?_Zba7HkaXfro>BuGrwd&uCo9u9czBB*4M_1C7OUC;-DgU6`?@I8cd=moGa=zTF4;l!x3N9Oy7;&riKI=s?a|Q?Ho%QQf?aD5<Z*$%*|VTe8fqd&s-T*?A$7cF%+i|7B(4J#z|h6fj%+Y^q@a!@!8FG|yyD>*anz~AV)n?3!`0}F)3qLJ_>?`f49}o5akY)HQeRL=xF*AeBp`_)OY&`aov~h?&kyG@%=hpoLCVhkYIt%P1N;*7TFe=1x3r~~_A~tnu{&<Nxwu#_xwsj>3A8m@slqQw7Z8rt1coIh`l|WlAZ!wjNfj!}qIp}vz_C8GGdxqg*jucZG8U%r_J(Pbjw7fg(Z%Da5#ix*Fu2WAd8KSvTLXGwd7~&APa=i~tFg!4j9JH7^E?~i4;RV8b6yz&Mc8f)<Kt*BKm~n+KsV|4NCZ{coo1IWM)9jUti0ts{U^B%oiUd6(-RREGB^*^O-BPvRN=zAmBh<No<hFK5CZeNQ`JwSK#N`@{mL(*Q9}EZ<uTbh67_depl%~BVO9fgblIRzSv>}^UF&{VEsEJEvdAP&Lf2b$#ta*tW@q*l)v5(j0t=pxRgW=6D=O*_L7qE&i4wFsDuk$eu4_r@x}&SQC^O=5z#ZU$KA2PdABfkrPL{gUv^eDscBi?X+6!he(I2)vgDxrdrOpi@5*$IDr&k^Ss%$)M)N!>gk`{A>0(XC)8k8VT`dc`;z3gny5Y76W$!wy6BD!@F!t9J8W&ibl7Mg8|QOD9wlrz^W=}<^5Tp!HXds6mee+dpvnM6LaFc_mSkwr}`z84(?thl{2-^i!iP^6CX6{j`o@ShW_;eMMGD(c}@n5$b?U!?{It5MLX*2_d3%}QN7&aQ&89TGQE=~LSaicOM=s_nlCJ!CL<(mZk3RB7!-tgMIA*;cL0;DPQI$cqBX+~5K1&%U=(cCGNkED-nWeSy|>g%~9YuR%)3?P_@IWV|PERka<fx1mNFS+}^(w)DM(LO)BO;By9g$!u@Z%)3Xe>bRAfy@`E)KEp|4fv_J;LysZdc`OSKrit;yvJO<6_c#Bg5$3pXDx7pS5+|U-64A+nb4eM1vY0Z*HbE)<!Ob+9K`^`5>%`WzhGYoXgKJ%|qMG)IIfOYQzboOpVExo};+SALV@BvYa7F4bRzLs32)HqHaljTG&untW*-S#Qb8YNxFq`R;f;QNCMtI*1C1|BbV3c1bEZ7g}%&ZxdfBcG+*dtunykXMV>uOpcEbu*F7V#S9?0@wvue*Q<yWMebG6arSzJRhlDVsET&%yvHNNh`x>^|>zNylLm+Tj#+>b#^bJ&}zQJJ&&Yai=lmJ~*>GhecoePLoCfjrEb@ksOoFUS;&hE`SDSuHi+NU6`WJk=>S^XmGDuGn{dr2%fKu72$F*-SMvm!x?;V#K1M6XFT^4hx!$U-~C$2bT#utl7$X<@Ncb`RQMH5!E4z=7vyu@0GgJl)+P+kat1#E1-Kg-A`PDA-e$U<cO+<Jpzh^bbEsP`%<7%;Nc65%Jr2>^E%HUe#bzk2LoNFrqRc7hc(Hr<!{>Y`=}GUZgz6B1NcKv-(Q?Mb8Xv)}<q;F3q*PPt(tx|rJVJ<n6Hx9oed*0KaCl;4XILR-T4HWv?<oj(l?L2^mYRxVZ?uI|Q}Oh(YPD3W$9)mVpat&|&@4!sZx+R7T>4WpG?juVi?GtK^dxXqm|}o>*udoL2vMMcu2fxl_DUTWVo4&UG)y__!)Aj3_|Zi+rV|A2$?8wIF&)>(s9vU@8#@e>7U^&jZX>XhB=8xwPP`H_KK~Sok+@Wt@3LL~OAA8P(?EpQLv}z$ry#%yx^dwN0{-Op+w}(U)L;^1X$&LG@+sf#wLaKz;tWqor#rCT$Eq?fdIRArQ$8qFqZecBu+b8nWi0xar&+j_QG&Z@#x&Xz&m|x*ez7jW;iqW-?Afe14`WKQ8>&p<o8V}1dB2xIuaelcf{VvJR6&p0qiy9Ul=;(BcY@6puk1gid7uHZELg5G@qWsD`D53<i4c7gy)TE}E%^f4%Tk2kQ#QiL&~NWt#31b2A*kTcJN$QPGe?r)Wxf$H70aE$V>T-bIsW{zD#q-{4r<}H<M~mzGXQ-q#+tHQx?byPT();zvSgU}qhXj8pw7NS6D4PIeurzVSMqA#r=5F{+L#aBq*ibwnP5v)kQLk5X@xts_K~!lR=QDQgRw%9%oJwHk>#)amOxgC0#z&neVh*je~6}!`VKAgd%TurhG@uULteD`PKd^L=PdX4=0jKUCR$m`ugka*unFxUfdDqK{BtxNK*B&Y+bVZZkB90SJAE+$>d3Y}F@gGH?<9nUV6aJ?k&MYT5L(t%lz?Pyc&Ce~SiA*_Ik}erQ!8?YZwa`89x_>Alg?JSNf?3;cs024dcFrtc?qP%x?-4hQ_Skpg5{!8{m?-NJI*5&^Xba%XsK%+6a>wx1kn#qP2$s<6ma_{fu~3<M>H(vHQn0;2_Vu_d8$N*8R@W>6S&zT(3?sOp*ucm_RGEeA)72<Y4a2j@p56RsJMr0u)gdZXTX`K*)r7sheEfbm?N`%A({iKonyFU5@OvXE4S%%Y;=81(SD*?@DyFXmby-9aqUH*qLnXB9rr2#|7X3|2rJ2tYBN8Z3I)uw7FuGG&wlNH+Lceoo<A@whXETHLBOIvww_i9)C`ow2Zbm>XEg?_R0g3$!5anxVO0&nLJ*>Ls$ngifBUz{0iGy}FUg_WMMYm8uArvZ3&>R_f&Pf<CzEq29g0GMA)GxEsjKr`)XZ(z0`V0i`C&h@B~;sRNq(rjEn@6P1#psUI9OE2sFZ!2cKc$44vl!xLMmp%9y*`Uu#&wD5V7gq<G|6@9oaleb))iK;<P^=w8(7G4egcXLS9&oU?LE_R6$$#ogFxWd>K&rimNSbM$J?~6Q{Mcz~^jhnMw%3?syzHmUFv&Vx9GiIL69&AXfgyi+YI-VJU)&R~k^1k}ys93n2X7@<J&(0cgK5&FSI$nGwE(d4d%39KVr)IPq_fUU=1xGw(0wGtmc!CS0*Z9EUv=N6D{~q!glbrm8RIa%&0J45wcZcXS!5jWO^PH3+~sNYuUdPvs9j6q;{TQ4Y!wC2S()a79niJp#60l)suST;_mPJS&?>VlL$b1o+Fw<<y{qLRXpdc-Y(5i-23Fe`Ta<XdH0)SE)Mo7m<VFM&TmWd>p<2QBXYBO{WWGS7{iXHY|S37ZjDfNJebP*l8ovJ6K(`6V*w*BMRkqL`?uZbM?#|(&QjnfUy%>y)0Ia+DQc&xCPacS)U3<owS_ZM)HKg*%3P?RtT7b_uX64j)?jLu-^I9?wPUm1}wh#ppX_W&2<Ta=ysVP>kJ7~0cCO^Lj}Wg5PIc0X}m>O-Jylc$ighM#f*Cn^iYrsJ6?6hOdosj7B@qoCtKPuwcT-ZcEJ;U669=$AHUL{lg9wLwhiS)o&CB#-1rMDiG6l0P0=SKV>n@?f5Lk5eE}@b7_441;4cMuXS76dTQ1aPt}qtI9^7#qBot8}VGe1+K%@Tb3yWM2<3x~SxeIpaH6>P@%3O*SUvn1>*?8_@Q}#`sM?yJt_)sneZF~rCl9GzR*ciPZSN2(ug2H2<d<4<Mju#Hc${B5)1r*90;S|p*D4SciE^LZ^e?Fj5cqVal`aBf<M#$AaxlvsczNSqMWek!kwi=0(2&3X$U>d7k8qOLpyj*lwQ42QDX5wsHB?}(WIy^G@Nyv^t_$HV0`$VIAJZ^}A;0Z2m(|n#%t|1m6(BPaCHvcZt&HQuE?5xI+)IKGh1s`ZdOlvsbTDnsNtg{*!0U17|=OyH}YOXCLA{hHWA}X4Xpwx=+k;x~vvRkPWd7<f{fjn;M?Mw;of2z0QSm}5wc2SL%8zMJ$N`X>Nlz;f6eqw+TNA)h&52o719?-!WW7E?Jmvso8FD3-Q7x#C>u8I%+>xnYA^%RI08mal+%Dug!>`a?CuOY98jalyA@eDEUEI?Y1f2(<R=*lq)pTItl_izTJpzh{ZXTxcpysqVr;?l^s;=~tMcE_N&uNptWX1B1)+9%u>PBW=N3r;~Wcb{=_*{-}_My$FXA`5>UFb^q4rxrq~ASds^V$JtcUZ_I|o-6#WNLQr0DFIbgI&?hl$e8i%CO^jj!g6%vjWNe~AHwE)sFipbl+Ds#VV+}LJR{JtRh0qnGpzhs0SPLfid*o*zlxC*S&s^`k1&`$-4VG8!t?A|l7^Q8cF!wVLpQ>xlX^+$!uwHkF0i!R%3{)DHfo*&#VGZn+qn_1B&0Oz>ooWcrzCKlqxi-B!IFL4pMk{%5?P-7lbSc2v_}Z>szM9oWqdBjdyWqj@FXR{yB%St<c<4v0QNj^iP7+zp&>WDT7aQX^AbCw8VF$rb}MbUCDAXw3Y~r%=x-p>E%JDFglSH4&jW46)wvLbYyC3n*2d&TZ3CRto<De@M$?d5is<we4}*HgTCHj$E%-68Y`_7Mt|Jm_i*dF=^(9k;zWmE!l_s*eu>#1jhI9}lX+CG0j;a2Uvpk&8ql@oUyp9|^_7q~5Ai1acBb5l0C>$!3R_){ASeB!#P23}F{Ax0|hVq6w1XJHo@pO!5pT_s@-i<NkO;(_8H0R*CV3z6`F4rn0TvNT%CVVyF(#rbCAtqb4HYWo?TQ$Z6Wf@DLihtFiw#S0QsAkl1{}tUSLYI5ekOm^hcKBF6i&BdUKWO|x);lp4hnUeis4L@8^j%`dq-aiyIDZ!3naD+H9b(&j@hQZ8O7>ps<af|@<CO<071AS{mCZn&uL%*(4R;VRKwK*aN})i$%vdmo-x{xjX#8QawkQYJLG~MZPXr3a=&u|#P|Wfft7zdCBs#vZK{(cV`xy9b+Iq4zTFW~NskKd6h>(hm1<yRm6c@z+z)A+16+YtOAZC)2sw8WhN?*rSq#>!GpBBZD+>RF4Vndd2A;%Af-e{+-JF36V+Z7p<Y>yj`S=u+E|GZ)hX5=9Y@l8S(($3k!Ke~{tzfBindL5(`__78cRvcs(U5FOC;3*Fr89-VIa>R|(E@b;YrHV}-1`P2+;&MS){fV&c!xP4i5FGAob*fl*Nh*@9#eX<g%+37sLzI;bm}H}TPXw?)5`Vs8yA6Xi*DlHK0viq58B#;)t>8kg3(djIT3ZJF)#oe%K`D091_5PNF`*@^gTnpu7Ws{$M-1tuqoKX_UwRmVBL7e+&K!oc<%K#AQo6-qh_BiawNf$OXlXaArbuI}XaX@YUPBIrnU{<=x@(ArT=auf1WWf_|G!1!KpxEu!Y0BuO|Be4SjP-e6C#Clj+!#05IX&07or&VN)Y++vHBUGPFZ!-HACc}`6So-w@293ebXxX$NbN4rM33)MTBz%nmG4>AS1*Uf`hH<q32`>j{b}guCcknA@_oxKJ-?=j9}UImIB549$8C5oLnLc4c-J6C74JLl<=`=tXo39BbKOx`4v?aT1mBJ)%3HwLI8$fv>JJAk-%FNf+R_Gr}OG2bR~J%QncQH=|z)%LjvF`gIpednF!t($&7TRu)WP?js%D*SIDhYmw;xtH?Ru5#|N{`68S+aq2qZop?Ws=pmiKh&N_X#B;svV@IkRPK6^BS$gTa9Eed)z!H$(oR2|8nh02dvHE7LO7Kv>Dbr43#UPuOXmAyuywPX;qzKdNxsX?~?;vA<Mkwcd6x#CKGk7P6;hD&4Lg4&nUFL>s5=0Gn9GmQ)!aM4FBrmQ*-ww@-{8Gb~XeulcoCJpa`X?B5=Iw;s6vxmO`)uSkj?Z6!>j&`|JWynGE&V%s(711Vld~MmqT6k}5!4#&v3fviJnnmNT?b!q;nYaw1QDS|JKI3!+o1i#pXrl17$h}(458I1%O4EANRMn_`$X{hBUTFQm3(RK)+pXKvE2dHh;3a^=^+8enN~If73cIcQ`-E_#iz!B;=xTArr87`1KWxx9w*L01PCJA41ATP)9){-U00zZ#@9Xxb{{q^Uu{$UjDn6}7x`v?dOhMcqCWnZdh^RZHm_xV$(r;^Cbh1&%4tb%nsK*gY$6FE+t|0feBS;#XJ>TA7)(`)Bh{w-Ipj&x@XExB|-Wm^{t+_DH!Wg?7M~GfsxXg6nUYjj9#j_F(6T7ZJ51cVl5Jb!LR*N*xWHpKDmU4yDDJZ%)7GJC$YFP8(2hkeaRTpQXf%CQCi>T0p5DMqRz_j2aTUc?adHij=_Gz{d1!+?nj-p!0apmI)<xXB2r+9kFD89E+j)O}c|D>SLc~w5oEOW&;1LUPH=wmFRT3W;fgb!Z=6w0u5^ne~2Z<E#BI3@sVfUQ{_k5xNocJb^7mL|$!+RkR?=;rlNsikN&`W!RR%}n}Md5+ARQ%D+BV@uAkjsh;%gHLJ-n{M7DWo->=_mx38Ve`B&Xb@G53f0pLA9qmFw`@^93May6yqVx46v9bO^Akf~0oYgF_D&Q5>yyfqgxqx4Un}I2!B9><X65cyME&WnZ}Rc2`>jNlCLe}w`yJd6EynAlB>c4dtjixQlu3r(L$9`p*vc1X1uWBBMcos7%zYqv?VZz?Gd!&OiVoWT4-j^sm)}whRb#wqeXayK<;cw@XHJHhcC}bfh`-%-J37F2fz|{ZSW&7Eq!&-<x&fz~#VYkUrbjSW<)BWM=k+l{)Xdbzy<>+P5W9e*=d5}G;g$a>0G)0TjiGPJ9hus*_{IrOESb6+-Df7UgvJa#u_2<1>*S7&Tgy{RIn0znSZFJt*=UNEu<i-ODrQQdb>~{cCi$!S3K0dulA`CChM+B#s)UNh*+j3WZ@csJ_zgBf<&s4-C+*=YNT#v<Q!4szA%2QPxd7;-3C#%xYJDG!7y_jf2TxOR_@wZily|+D{z&#=ugdi|_+-rrT;{Ma5{*w;972b|-t)YA5=3PFH?3(;_o>!#ccYegr^DAG^qJ!E$1?USaOj*O-qP`cV9{&D`h+P>)mvT;w1tl9D^n1(yq!$jJ*%t}ymjU)2*r1Ame_nmxRw29-i8RBbUU+U>~jr9wxD7;wq@&sNne#bpnH6#2~Elj^uGfKf%}g_vl-3*(JLaN6es~jzhh*OSk9a@P+Dw)s89sa%~1)$xLeS+^!`c{_c>W`dns!}{AI#_HUQCZv+wcD`-PCodXML(6F7QU_Cpi=7R2{4iiD;3e4N~qvRui8?_#L8Z(6Dt^??L|3k*#!Sde*s@5ZjO<}nvFT~J9zp-0p(XKw<UR0yP_3*=3i0pi))FjcLMV=P2Sq2Rp(D*6fYe=*~b9IUR0hFs`!wgqNr%w8Tu`NjN!8|{fVrjh;~QioCi&4Ep5;I&Z4igL^3!l>MGJt!dp52otfx#{#odT^Ntw>yr%l`$G$#m{leRPimd?<kMnp1<^FdGs+Whu%<#y_;3FR$2zaw7W2LIIxK0-lq~qF`QIG+XYwmf|CS?4|!;?h;=1=q~WD15-h&Uq*r9u`fxI$IZ0R~SK2td{Aq$N(;Q8QA<xL*fBj?JQ`&o=-7=5t337`SQ_C6{r(tklAyL@k!Zq_4c<(Y2!x^Z6>_@+g5Sl+dw87j8!%!$d93kBf(N6g2o|TtbZh<@}y#~x)zfs%Pub=poPx6pQqPQkvDXZWVI3$QT3~%|IqeX(?Fxr8xB&^iRBB|rFZ%ge`r0M!DXcdHx)_M_%i;d454^=a-9bL7Hqza|{s1<3J#b7QPb|q1DTEsAB7Xm9Ky5GwLSRa!n2Wf#vWB0L+4(xgGG)|%?ENN*TWL<T~hFr`BhcX$jSHKJU5dlN3HB5CQ;;*HBIY;W0!^%z|5|gjj&u0P49iU^<Q~`#n@TW?Q;$aLTpPGSFBPyZ0xuW<*37U<M@hh|uN{Z8x=^+Sc4;+;0`J1;-SzYL{YOdD_wLV&2gt$z#p$^(Z9`E}aS~SYI2%g0!3e~OZ<<x%7PjD$7$Kh=*xu6Z}gXjF;M}s}|dtGADP7%Ht^5I$Fl~G>_t?EeG0uXWkryQ~_0dQ(R^3U^d?5Sn)g(aLML~PF=3NBpLwdw}QO_zI>t)_y%*HECBk=FEV($C)KxUiBTjJmu~pMRsD`VNgUJtLR1bI{B$AdtA9o&k==rs+_-n*@cwo38z<n?#6tDpS=)G=1pbAuM{)EZ}<6x6}VCM;e#P@B!VF{5f+s26dti%n*kWfwlh2Nfjyz^fE=MHLDh$uC=%vrP>4DT>y0H&V{Oi%{Xbiqj;DPm&3w*8RBw+jdbYITDwuDF#b$}E(xPi!on*(B3y*+At_vvh(O`{EzY2snC=NF5HNEV9a$mXB!i`BX1T6!IFh#N!4rio-c7uEhC`YC=iEQ-cbKe65RuI&Fdq$Y3m4gtPhUO|kgF>^Wtk~=`J}&m7iTguYU;#)uzf|aOEPp=+2zj7o-VkQDZ>h3S%q?|wd9zH2}!Zq$y1MTGyqV6O+tkiKGPo^5|LkZPADZQujbi-?#^N&4%2%)F?86v{=Y~d#h@dw`Cc61v;vj(Np_B6%r%k&UoLsUz^EQ&KIl-0-%{Tu3WT~YL1(Jvh|P)b*R5vXT#R%=Xvy3^GXmx(4qj7_Z{QLGMJ2CZZ^Bo)Fib(E(lI1ico7Pf0OhMBGq*@e?uMs^epc1CIh=uu5;nX60?g^Lr0nc1osm1mqIbL!EyXr3xk#5zZJkRIOliy+afRW)0qvTNKpE$6Byr>D0pk|Oap1T&R1p-mtE{&eHmIqeAr8+`A?!q!nK~<00H4vp*w2{}_H=kq$a^Z;xJ!m*XkHa7cdZROovj8gVg*K{<u+dDFhH0VwPg$ss8ClJ1_H2T9q_U=lJ4`An>len8d;E9RUZgY+|VFhSMXWWb1uiu{$3HwLfWNc=MOT^7l%C80Vbvl5~y#y(@H>7e6Y=C(mHfoSB2Wf>t#CQNP?E+oD(c|WaUP{z$TrYBQH!8Bo8oG07u_wU{)kF<Q)yFKv>01noaI}aj_D$ps_ibvVQ^{>?_Zk5|k|sqOs0%dNzIE@icN{vOo@9q*(CzWrTSR*5@s}#c+MHhWir_g<zu#TP@%Zn$gEAmV<Uiw9_lSd3?JU9vz_&>mvcqmyOYSq^!=0+xEq@EIi9J0K#oDjn`m3qWHq*e|~N?^<h=oCO);%iZ69ftb|?(K2_B27+sP-d{zNNL@n5ZO%UbRO~TA^liD5KXVjp*$BB}pvH~v3QkX6&W@uYUaMlI~)X}CT_Y*S)^P9NrrH&D8b<WrY8m56J-)#Ud-BBS8_n*0md6pJtREmO?WE%EHv_CbPAR+P0GO-0Fl5=K)_b5eMD=tajw&CHkE7W&2j}89uxo;*Ka6;#=oFMd%;kKDHqA4Mj;Y4bcUr>N3oN~>%+E%O<W{OPno~SB!d;1WWtR!w&qRLqwoGvoX1aME*sgNyG#soNv`9@5{iPbV2?0?}xkJY{nQpLc8#`sv%r5$kiPUnevlJtjBTUJ5@VXqJp97vi>kYb+@7allMQ2@}YkN*C40eF5udpG~K9Uvk^PN(tOYYmmDaUMMAF;N0pIPwK)87;F`muoNG263>hK{zzH4Mkm!>5V@E&5I3O2#5070AkR*LP_=jTtvcm1Do!6OS1P4n?c@m5GZ^jX4S;=#>|(8+kbcqs8TN->Q2W@O&wlD(MTGjecG08S^56RUm#CXfGD}ylM83CzydQI3s^$S28JAs3uuQ<JjUQ7X}+>g)XS4a#c=BOb1*HZZgr?I6}T^wCb_?ROv&Myh@d@jG>mLEl<>)k%LHP4MyBCQj0V5&#0&qNPum67{5Bm*=^Sx{xo4tu1`6bTN?dX@dUMjCnG^h>cyOX-AIe5EdhV~Jx3rl&#o7&R_w5i{D!NNJ_AET4XjuitN^hqKET-ler1jwrMhm`wSnE17HPhyi2=7>}&5tb|`EXS~sh{qrY44UcYZnAS^$=RIfMfvy^=x|SSwkVCl}2b-D_C(_hY~cq%zGp0vB1yh!{^N2C4%s;X&o(LV4lrGX_iU|8i6T>I);v*udNvR7-<X{Up+ISt`N2-noI*|hiF8Vz(+h3XJP%r^dX!68<5Yp>a=37Sl7<AF&v6PNydI~%qrNk701$ZzG*uUVK#{|kTK~8ji=6I^hUaRmANEClM{QZN@u{K@5_)HhF*j~wuq;(;qF-26u#V3eetq2M2}Eo<u<R=91&J~CYok+Mrv4jEix^HK*&~@`-8F%uQaS7E)%C^)O^>LXrz9qE;9&zK@N+vRQGx-cjOqi=iqRe<Wff)>jPIP=vpJiXso@I$#)`TUDktA_q;wFA695XBMwTMoNiZ*w|kL(g1^FwKr;47l48tX-BwNk%A`bvtFW{?atjIYCLRu`l-=#x-ZZS1_u3+r@pqnP+>jfvnb;gvM~<;lJLuGZ?!s8pi({!-&k>R~j)3hHS2s&{Gs-azG%VMzd<zS2J;MHs(zjufn#WAzb?HcCNXS_X)S)$H$|DSP!!ncXB_~M#<-=Z{HH_na&v6o9{H%(hlt(3*l9SMWH|UWY;N*ViWt~i7eDIa(#T>*4;U5S|2ia1J)KCH0mBewBk@$d^2Re(T1xyWb=F*a1fx0-_Yb4BO#<8(%xVUyJr*J9(q7e}4N?Jw_zUyUl?u~l04kMuY)b^rm#ft6j@}_IdmiB$6gFM=h+^w~C?!q|`GzO-f@208NJfrwqG|J@kQbQ`xrc`0EKcfRCy<YD`a5I8bq#4^10|ecq)A`o*1Ru8jcWB2Ab%bJygG7}w3&4}ghvh#hJojqnvnzKHfUnQ5T%s194ZIcIrGq-*<Es}fPIeCo)FiLF>U<uX*lsFtuwQ7AyJcHNXS=Ce$$A|sPtQLC#uBQ26w(y3@3m0n&Pzzza|;j)WC6hoj}7Cidr4T`1P4hXRJTCItZ2LaP)A#;m@XdNc<Y@BZc+0Nx>1{va1dBK_Bm}dsO=>2C_^|vk$lV^E<na%>wI%VP61-!(8ny8^y8j0eVw7`Vl>2J$v%eg#Vb6Zbh8eu!JUKzAsg+MkILTMO^AR?GhF;KZ?gTDR=ft%!5Wz;v2Lc2p6lt|E5no)M8seL1Ec<mfwLb2tJMS#+sP0<uEE(ZZ~gT5HX!ar1obhR^~_;d&fJIr5@9n&3<U|Y*rT(ll5tmU2Lczk=rV%-Jw&%I)@w`>p;@!wD4!Dc$|!;W0;irGM4wQCZ3EGOBMC50D)07CF(}8_ex~2bvU%|8BdbD%QC_@9N}?#j1Wxs-MM$#`Ia1gf(&M*(?LAb0WjMGh6h>Jhd))j^)I4K!Nl9fr+-aE;Ik+n=418AOC-SXC5MTOR9Z!5K*H0kteVPPFU|dIx0*OT=m4TB{qU&3xo+r$s06KQ}x<uZeVnIHd_F}*s0KSg%+NTWLX88yJ{Zv(Y&D^Dm9rLq^Cy%DYcv3W{N_HA2)?YcegkE#$(P&~1Gc`b}8X{x36zSo0<TlnJ!ozWBt3iAvPcX#Brqup$?p~@i2#-7HiYo8{9z9U#ji5bQ(Z%?3=UL1z)~J0(t#WjeN}a^WMrgU*g~;C})F*r+Zgh8hO+#opRSS6<Eq`4s#}we@J=qzS7$UCNIy7CL)Pc*(!B?@%mCM72NfQQHxZGX0w-SsR7z3zyMfkTC4qWin^>kuSh#laZ4nlqwkEkqPsBA=hdrJkU^UZ{(-c`f^VFj29Y%i&RNoCtH7EaN;XBJdejrsJHNrTn%wqoK~&kE!+h_o&^xsdc|N6EC?9Nku-r>x8~0Epi7s|Z@uCRRRc3HF*?Z#Yl(zR(ho+Cx%$IaZ1x(JC;urqDXNE74?e{|wG_5Ct7f>L?3lo+_lrG~ZU021Lci&u8v$EOW6Mxe%Ahjr^27GB-GCXrwu2BBN_dAnexHsC20MnAa#7)G7J)buyUhrh3UNiw%@owo-^f1yTYzO2hhGkyL2ZTt6qtqJcY_e)L!IqnFx#D4D-fLTYwExd^FqTghTTvUc=czRByNIk-w_L8Np7RE?_rdbFdo8NA)>(VBB7iSFnTF}+#RRM#fwa1)Aji2!>60?^V<{Q>9}sV|)vHvHBa<k~;Iu<Gz#@X?8K*5W%o5yd3%W{4XD6f+Kk0~go0PBSxTFGT8eXmgSa*G=rbK~w|-ZsQpiyax~HpG8P`{RFQ4Vu6Y$Nu>gZJh*Y8FCEk58fgzn&N7?suH%&H)F0UMKGFSV%cHA5*&*@5=HmT#+9=bSwavNo=WD-XTuDHF4c~U&sl>u3mio;Bd!As-<Llv??J%au#(B2V?xCk&fRin{q^EiCY4V^^Y|GCv!K#?@@ooA@!`jbQl`>5A=cd;p(7o=&yEUxv2)bczBsSnpE{sg@n;5+kfr1V!PxbzJY*IkK@&3nBFJ`a2+t;C?ZaD_P$Z47QoYnhe){-U%yH4OvNle%L>)<*d<g4A{VX6?SHS_QK1766l&P^Am)2W~FDZRTB6?dS8?HT_f9qjp#Li4RyYiG+D2~U9i>h2!{_P1&nS^alL1gq@`rMlsOGbGR}u-9{k+!Vm*l1Id~U8fi*o}x^537#<QZiyS7fMf{e03D)l3jVmi%F7ErW_F6dF(C14MNpV@+wY7D-Kr;#=!%*3MGIVN)%~5C!}`tTK&}a`NCW<K_A$=Df+v(q^23ZA6KC8&jZ7>e#EX{cSv%-4c+Q&;l4FZVf)FbJ9Ph(YhuK9@=5D$l1=j2rO{HZDH<A!Q@j<gTxuD098tUBm&ymS7D3TxWDg1MKV<bpmw%!#D20jP5HEIb-5PPENX<KZ532B3{1e-eTNSnS5%R)vgWp-Wb=f?Q`z?vjqI0M;dqdq)8Rv_8E$ip<EVlsv_60&UNa@L1;x)f;6mm8pBiWN3^a2YrT5j2b}mLSgIE1F<8(>o}xs|bbckQLNs4izhak8wSx78?!PB#S?&A?~1NNKEjHp6SBfKvU$y@zpMFky@H0=V5M;_aP%wM;`rN)(V8|bQ_A7z=JeyGJWG#9Xn1BeT}(kpLtBldhliDK&JeVb$CH~T5p)eO-TPg;Nxa7z|3Lbm$!IC#-xLGS64-2XpJ794UzV<;aL&j2}6Xc6mGiI0B_dr!rL;<z(2{rZ;hxmWO09=yeOq)P=ZqkLYIfR+88gqlJ8ww!c0?^`DUIficUJ8*1v(ML^Hbbqd)I?v-pzcR^T7aUU5x$o+H<l$O=ji0-bBXp}I4?EPN!<RYr*jb3RGpkRjXem^Oo$T4=D~C3{X~@sST6DTFzosQfBj81$1_{o0R0f8xyh+)tqlA|S0r<BiY=>%3bVN?n)23_K&Opg9W>23FJEt5U~sWAOrW5P{!(SZE?x;c?6kx9+)k5K<zHkVj#7Agt$GY<oV^$@rW@Q3YRx&xfIG;t{gR@2unGXd?4~OFL>*{MF3L222ccXL94F2k%sS62)7YUgwsq6)T}nf8TAT8ePB!0B`r8eeRz!!vcnXr%|~Pwc|0sIwrD<(ATOtxM7s(-L<lCA1}K_j_?GOH_G)K&{Z>CBQnKeZ>2$|qa=?DjuSv(M#2qB&PIH!)?{A25@UHWWAv}kUCLmfJYy08Tq?vYh>jdIUJ@;c<-7|ILveP{Br2?Z15&8qP_zGY%wRW81+^w`4ZP4Fo{(I@ShfqCBtGGz$cGy;vYp8P@OOhEdN_WQPHlF^K_)2U=S5MbJvS?W%>mCil;Hf%3S3B>a>BO<EBQ?;*ZkY_7dj-=P3r4r9pmT1>ECPBfY`|Y*0op*k7!6h%4Pu$pVzlw$rDS|y1{3eot4YQJj9~o%i78m{d8ds!lQRHeIvmo3WEJ>R>Pbd=(It7>#1>*p0aez{7!-j*3uKw83WVmsXTNCwTI3KfJMv*t?-G+fsbYuvFpN3^CsKS%auLz2R^^K1(X5UcbK~kj?dk>4ZW?~Kwjqq!;Fxa=pig!F}=WTh;%W#IySlE<UX^-P4&LviT4Pw^cN=|*vXWdCt`%(60#1NSoF@mU*g1<_Cv&BxM~m{T#OF{y-@$QoHmV5q38&jqnP^tSi2z0bBlhSKuK?vfJ%`2kcqnGjFWr|U8jy>fnXX_jj@;?2$JCnrxpm0pf=zjq!k0|)EFj1;7o|94e$_Rm|SS|xEM6M2$|si=fNJRFI0<Cr;k>le)-Y|eCPmG`FmOMR}ZLtclV~9k}7v1q{(puFvb`Y%zFVr0!so>0uv8UunKD+^UgUba9~Upu%^*8z<|gY0Gr^#AQPcbCMEL%0G}-gAad^<3WK1Fg9$J&R3a0}s^-Gns8CAXA+ssst|6Niu*_a|x?CV;(QOLzfMGBhK+Rk~V5EtqES6p~GO9_czqv#CvoV>eqa6t31F@K&Cf~i+AdKGp*dI6et;LvuVVxUG*<O3jbvNbxu}4becCOz^T5S9=;u2?4B46?(K6|r^?$RHnijt==B@$mgfB!DBeD9H6I*E+2qD&q;t|XD+r25G_)*yosNpqI)zlxDxQo12JLY7396@2KPLyzq7q&aUcQb|fBc~CNu&|SvI{g^pNk$ihjMt?2+{Uko_Mv1(vAmro6(EGiM-rl)A;#HIrNd@7PXG+EHT|$p8DGtI-WMlEQ*UgQYnLEc~C3#hpFvZC?aSj=_mlGIa<=i>v`Z;@(DpnDKo!=QY`JTi@BvMx0klk~nij&ALA673q|4C!k-(37>zn^My#Ms}BTeTH8CW&BRScz+u<B7>oRg%@pf!TolL=&Rw5MCWQ1gma$A&t019PNxgG&+V6tEx0HrhbbIaa@*5qI5w?dd-tcyia346B*3jYH6K2WNkfz(n@k0D0PmRJ1><CiO4+{8su9S*o4^iyffjL1cpU}>B&r~Q<_vSX-$iz6B*O93epr^BoS#KR!VAE%^^|Xm`nfxfOPpcHYQ5F=k!$6r+)BW<)=`wEI%n!=%Xt8JTn(A;><XX4S`hlB5jjo3M6c^&<=uBAW#>^3q`ZZC~5w?&&VzI*MfT0#l^+68gn03Rj|Dr=0jWTgoXET56a;oig<gmij8qNOo4>vM2>3Z+#FeTZ;iv@L>7sLwrPIo)Y*x-Gc&52r^(q3rY_bb8N0|}AICPkEnPsZRrBKCH$IG=qJvCY&zZXl3;u9VQ8M>q4XhW%VlWE#9v^&{l-~hEt!&wwNtcD`Nt3GNR>OgGm4c=XN~Ml9>7qQZ<H4nA_0)mw>?zGqlzwE6dBbNaNsyW_8%U?gm$TMhOX)1bl%WhTNfhMPH*2c7*T8Tmj)`S->7-W23rm_ipFa0i<S<?2Qil{r=0c;^<8*qj+u~k}qT<8)soI#|bRl|J`b*zmxbUFrL8-C}((23%NArL~q19E62@TCj*~7+!)FW+YBlV9Aijq7U4QmiF5y1ijgarl&=I!mC`ST0VLDv0Pw*>cQ3?>B7D8H#8(9H%Ix0@K2ka!T7zIPw*=uwOgf?U5}npk7=XO7u8jd0)l_k4mv@{UZ#&-;6Cl&+QOxk@W~v0Fm;L7J38g$Uvja&*l(H^*@S#NTuGi3FR?g4y%KAA8+Ya?&-6^dk#?eMXUPM+!wy6md8Z=3{<Lkg$<vG$RX^LZL+GkaKkM$mX=lV6)T4yyfKJa$PZUK+r*sqFmF9Mzzgp0mLf0Dn+|pq0HzVf+<;4QiUCBW`5V0MrRdg9&v-}762e(h`Yj|*Djh$$9B*dPL9SxBxM|AGSY<jy@*+W0*eB|&kYTiXCq?AvB9zNR&;hqw3gy-j*mS8D8R3uWXl0E_}E5c$9~qNHc+>gm#BxQ`<j%d<&}6k<sQj)cn=+h{Fud1&n`#7vxX)M6x(m?{Cs{|;=avh^H}5duzCKb#{P~DiMdJjo}~Ov9#jtIgdoa6+rg^EYIKn3o6KY~9OaiDeaj7@JN)<P+;z9(XRp6e`g7efI@e%x&B6DrH5Z{fhb^0<P8(7Kg#@AQUuP6%Nw%R7r;bT=)c4n|7dxG(as4AiXsvm>JwB@b{kR|eC-=E;Q6U`Bfye_NXn=kNsAADlY^0Db&^*{c9MIffeSiZXkO(MLAPNwORCyGl7%-Ljv03*rnjD&x`lw9vGACUWWFgu<6>2(gBCzE!KPoCoq6YyBM5}=c>_$XTOb|&Clx=ppw&LKU*`zB%5UWTWO$SFap^8^3tD@gL%f6h;*qO1Y$u^Lhn3xtzByB#VuE?lxHk0LOMTNOBKN;r4U=a)B4eK%M)6#XO7Dm^%RW>#!NTB$+<Q<#p*!X(!HRzs%{NHN}dhgBf)%D__>*t7J*}miA&@nMAVxb64n%tSd1+pLL#0O}w2n7->OFJE@qp|81eRZ;VTNs5(45G@$<=vA42<(_vfWI5lkIUYcXSc6$^xWUO=I&!_Wrxhyp3CI?3-eJQV}Y8U$Q+~wXDpY3ByIGWMPxuRE*gy{lc}(1H2-ns+vvK2*(>_JU00w*3-_!YvgZu@quyQy2<#^U{P?3^I+t(lA(~wV+N7L~1&9bJj|RuhII7TuR!1#snpnD+L6P&Nm2Ss&P!`FuDyT-J5(Fjzp}~H0*SgK2#6fytdktOPzUS`v9Q&s|bDyDdie4V;=RoW`*-O;CXJjAj#so2LlQV*3AxPpXM8&eABv79l2`1O(-amK$ttpQuJZk^>!@M*qa{!6yv3vkZqM;*2(zWa8oNpC7GHfxv#}6UfOQ1)j<Rj&q#VIO7+k2IhG;XhbMA{rhsZSu9xA+f1wAn*hVztC-2-1rUKOARUvo~JEB@DMd`L6O_)@pC2q5Ri5^%_MnY1X^xDMTmpkc^tpS({G7S{)4u0?M<dC-T?<tVhJD{d?}K0%vZTrF9TPkVdl=jfN#IuVGbuiz+m-2MH-7WY|PJwwkjV1H#B$M7U?|cma!WkRhAa(oC=@Ba_KQe~Ffxf8)N{Y&NEijYyelNF9<r>S3>fj09*(^Fv#NgXJ@)#*!j7HY4K$!2kmmvVjCFL;(w!fB_De8>t|(iU64rHe!Qvh(JTKF*QEj&s|&GCdT-pYP9IT);!*ZJeU#W2eDAH-x(xu0p)-9AQ3H4Z0q5ZVSRl?H$a0fr&cf4MLYDJ@NbdNA2x;h?&L3zNI`f&b=twmPvh@KBejo$;$1{4v`NFjF)7{IKmD{ACyPkiWBEc~*p9()p4o&z71my4sI@*_bab#tBQDjO*67Ys6dsCIfnq)Tt4dM5_M4<30ENf?G(o+kdGL5pOi*|vG&Mm%vHlJEYqMGT)S|v&{?zLmIKBW4bZU;lmeD`RUhG?X3!-|cRCwtvk^lst0K-rK93T@3q~TyN63MbOPxL($Vn|cU&IQSWg_tl#R1gX|!hkafFdza1FfyA40L|^5XqmM61d6Eg__0tc22Zs>U1q^m?-_bKmR}0}TA`1_n1IfOAJwt4<cqE|)AH-J+Ji-ZImHm)V*gIvuQa!zk3Vj_q`xW6j>xj{^f)qwz7>LGfyS-*fah6l6A#9@I6w`i;0jjyi?6}#jDiUb(#VpVFzBP4Lc5Zt-kr&SyU<a^4772U@-0G@)gXoCzJvhL4&G%F$jZv_{zmNmCTJF+Bga-dgZ8>$b-YRYD!g2&r+XFmSH~hTV2!t7xW)jw?VuI3I|O48UaBPrs%F{o-l)z9_9HftZUFnaIy-VC2^n`PNA(%7=@_n+)&Tx@LJdt3Z7zuD_DO55S~s}zkt^DgVnt0NcG|UIj}8w0x3iL7YU^2Bh{RE7X$!6~1$EUELM|jX4YQ`+dNg{6@`^(d;g8kz-Flb16n!)IyO#?~sqCX$=7R7iyfijbNf7$G9XSVNPJ-dYSdl6;zrb0gmj?DV{UrSY@LaR(&XHxE?|qsgropwj&}|tcWQ4)m5XGjnVK~%p6Se2pZ%T|k>A5k_Z?SDO0GqKr`L_J?8WXJvI77d1bAPFF!fCI*f*b}=QqJreTLkJPl;ynXRV(hTRZwcF3V~2G>@Eb|RYm55F^Hb5A%Q=R6%d+F`SFvq&&8Nic{@^T_e?diuWoIXvup`U?gXxPID4bpijg3Rmb7#T24HBQT8J&K{#N|sWfji1+*g=ETA%-79453P9Zsu&0ig`p*_mFPfeD2qLcoo7`>=y1?j(QNd(P34SP*eL7e*`){!wB<pSzPrMCppKNuU!rs_*@a0Ace8rbn@9@7BXi8KP1x=`@2)R6hwge-(7dc&?I8;^EMNDFm3}SqnK$&u5UDn<*V->~t2Op<72Q$x|S{lmY|C6*XG<-&M&^ZiOsr9h9*u{x^qqMZ~eNPEPeP!j4Vf;|UduC2Pik@)$eS)u%Ob!|?r_ls3+Uy48p<0HMo|CE54Kj-dW5*12*6l6LZ#&k${BF**Uu11VJKDJ+6$O3mm;+V6b_@DG)rX6F<M=kzbebw+zs-7J;3v453;y5Uyrml1WNV~As=l}gTQQGt|tkYv#)q!PfDc=8nmD?)M-^KzELe5}7y5pnG_u;I?5FBGh+D){&L%e(m@lu@h?bD=Qx2Dea;>P*G*(@zr@3!pi^IaEI`<Y*B{uPl{uD#2@lb$7Q=OGt7{4;yCElSW{tih+G^2o0RhS)DViwYvLE4~4%{8K}T!uoc+Ldr3ATMWa=SNQf%jrSv~@q2=~0X%{Dj-PVJZ%yTOKES|)X6jIr~Sa+tyaAAazbD3U9DVp#Qdhde(YtOuwOr5hKvRTeywSQhyM28%Q4QRi&mN<%QGHIV%+>F@5`@^V0rty($fe8ecc5pUN-nm@or#V}u4b%%aJUSUiRiLa&<_s)x)uXjl^DtveLUH8;6-z)vFkOk2+C!e<a*?m>gt9A7sg7eIiTJ4mLAO+DJRE6+lH?T^z?8};z#aNR3KW`S_`D7IG6z~r{K#tqzvrwhT(y{fa2#2&Pjfrs82KAV+c}Nk+ll;ESjd#(tefUc=(_hz>WQz<MfY%7GsNf8mc|VEK!X?WIG}4$7bI@=BMMRVm@Gcq@(fU%Y(!uN>XMQv5OM0}KIDo<uCCgCB*&D)a093P6rFVq_ing%;dtXD#ke~)|MTez-MkOz)81oBJ^B|t#A#BgQHTPxPxGN>_Z*SsokAia6o7RvmuWj(ilSoU!6NQ>yA>e&rKSvM|I^thH#M@s?YpKwH`3=GEIHZd>ahs-imuNmPxi6B)pW9NI!oCngj4oKL;HW(H~nysP)ch<wYS2bP&BHkufrGoEQnb9ij*CPMVIp0tL*d5vH5^?Yn(3(Q5Ad<Gi7<9YZ{t?lR~o0Tz0kmhOrc{xYJm{`O!KBCoo8-a}E{*4^pa4k}QKQIT_+OX{?o<=WOoRyw)VA{T^KD_OfzadYjK}>4w?hKg4RUP)7$wgOs1Fw=hU`Ip`~bbrC8Ys5UYz<8xO|z&MJ@X<rAwPD7yJ17oLyZr%<t(lIm2f3u|G)_PSxWhHgNBIUY0qQWI&!k?y$%Bd@2QF076ZjE%HKjDI41lT@-%#qiaeWCaP$E`<WlMl5MsFp+KFSM}!$wntFEp|PMCTwB0D;j-7wrUCVYe7@f7wCYW01@A1M_U`|&-Vc)j31z|T;OS?9yQg`N0m=<5tSbKun5!3-iNc?8Jm-4c_}jNh_)H6`pG%)r><=}9*t7S?QR9&d~iu0m50*00fKOD>1TDaZi6{*e&O;B6}Jy1$q8F>?mcRyQ-iC#UWwKD7GAQJ!HEt81ox1G_gg<{$7uq}iy0-&ozEJv%6|o{?~F?8YEds|;$s{+DFrsrxcKm5APSP$L=GwqXTK_1MOaS4*HZXLwcZd4E#*c?H+wBIH~ypP%F!`j=HTJA4p75@1vuhDZh57#cI5*I1O<^q<rIa{n*$dlAyK^O#-yyzUQluM%-rFxP@+^inAK1a2e4Ej1apc6p-P-vW`iktn3$lB>2L7>!ttgrPXQO`xd)_Az~(5Em<^|v5lHGY*0e@1F0jm7`5|U-CnA^RZG`m2V0aE;07*e$jX$yR*kQ8Q^`Fb|0&fLm_-51>(LsFxc7RcHQ2*zEL~Oo9l|m(EHQ}Gf*r7&>vgVQguDxa{I^|>o4Q-@*<*K6UpVUBDB8&qXJY22i<qe@WkQ!W&FdCY#q|*~j+%V<bn<4{RA;~e#4GVSKb<EBUx5l$$TT+Q2oK7<oUkPI`s!oLNzDYrFwY18@_&#|@65U6UxF4=WOH&<;K#RU~bOekC4jJ?cn7tz|K48KamNG&oiqzx|P~BF_J#sQ7`5;^#S;>Mhd2mvhNZV1If@!m>Mwpe^Ru&zwJ4Q$=zM6vSa_AKT3KW1BzccF3Aninm5-<n?x`(NM)7rL1kz~O#-%w`n^q9}UBqdjOe`we_ksxi?JOnQM=<EFdl`YnrxDf>_1x3d)(XHhu^de?rjm7<7GnC1QugvRqvT@!4Ad`lNL~~g~Pzg@+q)PZOWr(&Cct~fyF}C@E4=><@T`Ubqm)6-dYmgw`b@<sA@0wLMc1Y`xuE?Mex&~|J3@=H+JdV}~n-J!%RM_3bp5Y;}V^cLYyc7h+(}%j5do~4@MS37lGefE@$cGJHGVm@`*H6M^NCfABx4-*2(?7ijMTxnP#P5?O4g)EHB@amgn}mx&ni#q-^v%6)jn}~e3rT<rn*{$oU7cEEsbJ2$Ro1XoWIWUv`xryS2dqwBs&=tSmZQY}K!$ZAErpC?6wQ0wls5><&@^U@#W_LWa8XTpF*8}bd955jpv-PaVE$kosTh{mRT%+}BqOlN@6uN~{Ep~kV~})anxqDxjp@L~#$wazq1rRvqAl9EKG^NOs)DU1yAZc6v;UaVg&4c0U}KlCW8J4O2fd)|E*vr(b8kbHSqojP$}Zs`lJA7d-;9E6UgF`)x3Jw`+#_DMX1fOz5abRS3hEvA4J?ujs?BgEhYlfcTw_RL99q-gU^+#5$Fc`7HkT6<BM&e}x(%(?*cU60$v&Sk+5H0ij@;hf%65eMEw+mi?RNNE8qFxHz*ur=G-hb3+5CD@mj<AFOXZkcP+=+Ra<ySh&)Ye?p6A%D-=zeN65@rb7k}y>vVQ0w$e$R1M9RL#H$hS?%u_wHQeUf7x_RU5WBlIaSfBcAVwJ4EN=6UN0Tk5?+Y}pMGb(7N=CIWvQcy^W9F2US6EJ%EBE2|^f&ZKO;xZ%f6!CYxfrM#fyq=L$FM8YQsh$|;-dguy^m=5}lPM<H2BR+w6(R^#6dVnv<V}z;H_1I|9ZN|9vSp~>Zjm(!6Zc<BA5~J+k()h?>_@K*OrDpqA#Vb${>Ra(kx6^4Tmg{fj*4{iWDwaiQ?8dildR#h2w;OLe^HN#w{oqNcw$Af>p#6gUVSztrH|#%Hplhu=XvZ_{u(tO&V^y22LsjLOM83%8Z_=S!{7|UK_i5cFC`_PNZg4YV~w}SVRnF#l{dRD7LkQA7g}vrOU&%wW2)(swF_cee(|1MLL^<+2d63$DK)skf8fPq$WgieY_z(AnTbljv7v&)FN*JK0n4*HRn!7Lhq5LQu|DC726@?gHGt<NptVlg2~b2i_JEq*w)T&%o|OS9<P0ht_ghd%^DYCe*zC5{N85(6f9-W&gV+)j(mpKiE~ECpUp*&Seh^luNxo`n=r1;-B?g~4Z-7=rZsC-veXu3mo2`aBZ<a)y$>A1iwJr+~;0LvUSDL9B!S9f+Cve!|a$f2K+pD=*r@?&p?fr4RHKkKpBTh&1;0XjIgNHyUwsWl#a!Fr`UK|EZn4IMTHcID9CAeODYNmK$9#J!V?=*@I_0mDqx=KJ{1(aGKW_Hk4W7OECkSjy$%zTAD3L;`gz(~?V$l?AG{+0+tIM69BO?F?^R$;iAYn9i@?^D%cy7_kgjh5uN4uFmp2xnDq1FMe2RJVw@!f0|@duouUZE~j|z|qgARdk1#_L5`veVf8Q8o(PM7_<Tdeo~DDlPRG4Z@{=ef+#K_^QiM{eUz5&FK6#Xs4oj?hhh<<pa#CQTc>M_nQuu70J5i3R1(g}3yGrsfGpNOcFbS$cC?}o0MbZ<Vtx$?M8mOG+MNL!B{Fx@iAu^$2#pjXGZFu%vodDJP5EVCSvH3Cw-oa}icRKQ2(Z6l8ijEnb<OP7BZDjeGbm@2`X0hvqPxJkt2Ct8{|>IBAvTYA)^mU!V{>S4UA3tvIx=Yp^+&4v>P&(eE~@n6kpIF;)qpo**W_72AZo}MKN7rH0P_wBR8F4!0}VbbD?&S9u&PR<kpdOj({+P8E<6rD!nD_gF9!!&Vq(OPu5;`k3Zjv(rP}zB<F{!$R>&8C?oR7gC8UufP(e3r1+-5ez?O%-*`f5PGeAtRlls+U*Xpdq4pspTP<K9;`@As+4N0+fsJjkTh$5+|p*y?0zcceOla4OZ?IGzH<t3_9Cop%<(=Vs_6JFG^L<`^&urW9+B$;VDe*M<x!2#I%tX^d0GL?}8i6Z4N`vbWBYlur3GXgU5<J$;L_wOkBpAlaWupKD;*$<YC9m+x&$`i)evu_ePhXlZ-MWI}NDe*Wl+s^oU@IPxx_z`9!25}w@o4+cjn&LXGuYM5-d%PC#f$ExRorfxAH<_j*h=D&_+q9Fn6;x~m@u)*Ey1)uh@j3$to1-Y0rV8qYq11yBS<HMd&Z?d=>kf&7qLdr|kYIw$w+d}@5(E_0nE*kO>}zi*?~oN``wu^@I;i6Iq&920Dk|D??Cp<1pQ>{t0$k=Fu5R^^J6zJN%&c5dyFjO$^_Ad&l5AwUgr#Pqv672FOh{TFNc7`LfHqwgs15`HcrMI&%>PpF*=>K$Mm3Yt_1lN5nun@Omv<~r`5n)|;8$rz;jb$s3VwA{enrN@2)JeH^}L#=mZ~6PZ~GHwiI!)c46I`|8}=yo{0kK#sSe%j2_!bcACax}kxW--8DGLDzh8OvC=zr=JcnMz4=uaZO#Mj=j$HbyAtb`IH7sW#!9eJjN4GsAm~P!coeBvk26Aa3rLdTBm$4wq87f*Y@hfrFR6k4i6=Az-bIp>}5YMdO=jT)sTve%vVn-Rs@MzTVq9^Tu2AcKyJDzUjx`U&%5;VZk7~M0FY<}LFF!af!@EXEV5{Dk4YyN9iFJh~m+RKZOJ`pVPV@x9ma8?~*QFl6{bkTnx<!B4ym8EzF>U4qWZ2pc<8thw*mJ|h1J;_tHVWU={`S7IOZvz2#GKP9zk(8tcWL(i7X}=;X_0py)=FmyBrFpe4I(JKxV{@Uhd|Yfp)L&0xk--JKF3b@~VyNf~DX7|FRL7+?yjRG5gMkB=2Cyi@lNd$^$7wS%bPtzK!9V#~pe?G8A+aWty=Mv}+jehFdb9^6q?n{+zj;-l&=d)odcVCe#ISnMJhxwJ;!^1_)M!awX&-18GlEogKOc}+Dy~R!J<vcZEpQ_-f#|OMUBoG?hvh4m;Q5;@u)N?V?~~Ww<!*bXWHNM@^1T#?g`wgYv{j0OxORSR<p12TY&etnJQL8pZB_w^f7U2ku6?14!*N06_>L4)JPS<S=R@BqW~0=dU^kiN%?!<u?mn1sk`XZU1XeO31Ro{D+K)`Vb^!cc;<lQdz!eRsFlXX|_5eu3OMo;2q*5HoEYB!4%j48=L2A(+JEvzJS@d3TKt{4{ATl&b$q{a1OHViSlD#6w(2NYPS!rw6lNlzCmA8@Y`R5O1o<TMAA`wqw;cvs!R)V^sMYBje=)d=iR912kK(!ex^EWKB00Xu<d07I^@uHzW=6I8`QQTa~d8;OX&H<qU`6iM=m)q4oJHFY@_ypgiCR&C+Js~`{ki`-p&exw8k9`9Ij1M>5ssFBGhTi@is-jIyEpIKjx+lzx!{XQP`8x~!C!-f_nV>?|M%EHudtr&6fAOHuGc8#nw%o)xu7lm9)`;<uZj6#>V>F_@cd8XpC$T^dR^W`iQkWKVqImi=M5wx*vSg9RO(|cXLGc~<n%<@0%<?L4K&MCL<s>BWimiuE_Q9dK1g<|qq9`p}?DDw=Q(CNw9v)sV#3rs<--I3PtT20}e%1~P>h`D(B`i|w9})vbVeSN<k0{SMOf7jTzVT-L;hyb)uoGJZvM{^0P6O%ZQpe=rgWi*Imt1akGHssBsBTOJ3ordAJR-<MJE2)M=-|gk>pj9!4TtMC;=K{yV}q#Y?Q)A7$?j#RK9oFgYxD>TIH@{(fMEP8dDVGDy-S~q)3X$YSRR8m4)eUz!F?xQ-;UCvYJu1KZMn}ufT$kI!ma+XMsnS!OBz&rvYJ*AVu6Cq+JeP1uZtO6bQd2>=3){Nadjq$uAN-;&ILpLk1`i>`?--r-j-)?<<I5D<WBH>IYqm1k4_V9gz!teMTfnBJsc`QVhDG`Uxk3@8YnCFn8X3jWrT4~VE@^AoTpeovi4Ip3GNw-`B2Nn7@s(C#iF5$sb_H?(ydvR4M~2psjh49)5S@EztoO5j-7|)yIhoCy`M@21nHwYTe|=kM&n#M!cjz6hUO=@&C!+Qtt<-r)o<byU3WnUmh@P=l}sK9i34$H>2%B|<Dz+fXaj>J)S3lg09K1~@EMCK)8M#|sJ6g#PU2DhAY)c=&>*hSEgktH23h_}E8+Y!(!QOUH_VB;Q&s$K+69A`8Msup3|svs1Dp2|dYVf~8d%JWf{82{Lt$Uj)~4)aq3g{-tP3jy&Ka7T&+#IHUmSvm8^QyE6#Y?ay>YjGrT%_U@p+=lVEGR|5DA+CILIvx3m=wMlZtX<6_|pJGX{Q!KfNFoMX?>vqWN!0&wLbx(Iv~^5gcG;A<Y1}=Lx2J4-L@ne66EA5Z)3s>T9I;3Nr*xEu=_iq#=@!kJr7AzeP=Pmd8DiNalzN&G_!eBA-_qyyXHoZ#F^6tlBTdMh<G|j~BvT{7k|oxM8`6XiD&pNJa_MT%MqXKocv|Vy6qk03roUI^ozg0!I)sG7~an2vPwKb>jA*M=*>)WGPU6CvfZYz;JxA!`Iaq1IzIvW%40s7TWWICWG+kFqa@zdw68M(BKsDqCqlU=Z*B-3+Px5yErxSQ>3nu3pQ;Nqu3U-1kF(w?9JovWC3V@Cz=%;D5_ytjCBV=TnT9?@-9P4kQ3vq2h1tZ3wiHpP8AR1a?)FK5pd^yiKT6&eR|`bl2pJbCHl5^9YR`UR;l*4Q2qtR#_z~Aor_?IV;%^(*`UkJPrUb9Pn?AAqV-uq+`-b?o3M&9y>YfKoVJ6WL*02}-}r0)lBSO-`BxNDlGtNbjbct#PH588<$<zD{#N@vCo6Jn)(TLdz!13?&HRU!yd}MEiR<V8l<YwipH-N#$m{@P2e=iiT_41c@5PIs3)u{zQeqD|hFT&uEp08&;oXmxLjo8*L$;c!dFKFB<i=>5u#<eE6_umbGeu2t=sOOIJYk^~1&T~%0&>7ZVZn?*|0X1vI-B{%E6c4syaEt<1wc7E@eeFQk3ptS99ZKq#7j8B#gpHH$S(XB%K}*eD##6QWIR))3Q}n_D+Y%bV+ziWeYK6$_rZb)2SR{gq0nr-+m2qrjPDiH!9M`^U45}q2&S~lW0#2}m2+z{_IIN>A<@-=;SF(MN3m$Q<pt{ul3P-vUkrKgOXAFkFY~%5J<M-d5d-plm@HAZ^?v}gzv?9gLDnG)9{Ejc8P$w+jIw?WMRPC*NuE_vzs0vB63Av6^E9Yp51Q7VeJrB3!ki&VKCPJj93J_L1SSz}_d`@rHhoM-I%T7mOO!N1P)WF{bKYH1<hLX#4ib3oKkz2<HXk(DbL4Wl@cO<2f0w)%FjI#xB4oc*4lv1xc&7rPkh5b9*aaWZWAeJQLNr7vk+vc4)Ds(BO$&C%Kbt>U4#tWs358pKx>O4}Bz5hq7EZI#Lgl!A1RZ)M$;UR7r4!~3NTRP;yseb-x)U1RZ3uvbfkD*(e0hv0y#0ESq0g60uP}DvbFI&T9o<8YpxZ<e{6v$F2U!oiy#NJAj^k?>y9tC50FyvY5WW3P??9wXG$gqpjILuO3xMBj4?Qb293xiEGjK)>9~&cjLIdW1W6;ufvFeRh%NhJBxj-jScjhOgq9cf}>IlLMK&&i$QAIwn;~LSHA{+oY3RLaF-@%u2ZhI)E_II6JdB9mcp9Y!B_#M`ny~)18;s3cqe(CMVP{`^G@f9X3H7rEi*_p3hp7X209z{~y+YuXsO3}7oOXb_5j$(2;&;~#|9G_H1!D(5r@Ek{1%}5bHG@)UDoWvhpI7zcwGScOC59Qo^bu(7?o+%#GFr!{PdpNE;qU4NMBu+8uam3!FV3Xl&I_USeFOC+y_Ikv(=^`y<ut-INwJw^mfzfpGu#$HkOx{@Oh2DVr;Kw8U^9GQ5Lr)X5Ix9?|l1egEKeKp8MCdz3BfvK?l3=8Mk?lN;>EWN3mmE>R`uMloOX($_yE5wYM$;AysBL%xu3Nr&ac5x089LmhvnCHYIy2#z?DtQ1L4e3J`y>rg63v#pNui&Lmj0uADP}a15-Cn>1?C+|I$6pcL=UrGD(6(F3lm%vJE!c^`T~My=n?&-a8bwFIwaDHkJ?G{a;$`&{4$kKvP0;^g5+bkc9Os)vxe-hrG*d)^OX@un;JtwZ7)%hu2?iVp%q@vC5I$}I^`W7{t%s5L>YcSqaE$N;c_6mE1N*;bp`U@4nQbs7NMB(*Udhsw>(U#guU}pOAJph=k1d=E{!IJhw2wT93=xD==Gh28ScARYu)|H)D}P=%deC8V9)R{KIwJP-u_Bu`H+|<<_C=;25(_$H|RaMmsRp|L1GVrNhQZV>XL1H!{ynjJWJxq=d+A~YPgN02QNqjb<xk|PNRh|sL+D~&t!SfTPS+lZV#3lmb6Y=l|s>aNu2OT-pi%KBwX`hQ>u*W#zJtQsbGLFRl$KQp~bM@<)xW5@~o|B>n^t;G{qa%7hcaMA^S6EqT_-(V^Do={)6Tf!ilTffg!q!D?XFi8mLkY)eyd+FJfgjR|M;loNaL7_@BPvt*eYO3|}#N!_}XdI{P%r2+(@UWa1=iez{Fz-A1nnEjA<!Z@Wyu^MV~gK4(in9(%ZQ@K*QNUFauK%^NorL63>$6sg42XyBDN%{bD01c280U0FapXd1B3vNz`n3b+^6*32@nq%H(#MLk@jiscfHOh9q|<ZoIUREJ&+JqW7%AjX|OhhdS8-!q{7j*VobLc-2S`=(h5tzu&KeU`vjDEz-)LP~D}aT|ba$Z;y>?rE1#HFHH2o?7pB09FMTF76p%%kX3L;A=chz7V1H54pfiaFv>UM3Z!Qfy5CrWsrW#DRbQz?~oR!9+cKiF)D^+gb>Bu$W{KzoDbi1jXW&$+!n)}*vMC8)tc`1#WpMYF4c@>%T%|SC>aY|N0&-3)AWS4c0L0Yq|((A>IvoaKhA$C(D~}dW#Y7j{ECb%<^X;rY$Q;CgeS*R@8yW1bHEt~&Us*tOm6oR+Rd}f$tRZfYAU*rUFp53unoG63R&{5i;xXE335tWd*Lp7bqqEuzZ~9iGY%d%7{+0>%HK~x4w<#3wllo9g`1z_{MZ%qPgojni7~Of2m~reIX{om^E5xgr?xQMyK%;^3M3QH1{m=|O&Pnx?b+X|7_#?2*si_;oOd_X{X&98i-?Q~bMI?}IEg&$z<Z<`o__}V0VOox6<k*E7GVbEl?mGzz3uJXl*FfWfrZ#D!I#nx`I7ay)dqVrXa!3ChrPC@jp$;`dSYqzNoAS_F-5TCt*FuM78Q0`A*|qA6o9`b-EH^%D39I+C<#j&c`QwGYWm0?jLhY|5U2F83rw!(_dEMj08GfCVt)fN4i%=XBdUvm7hb3yoGN&55KP`Ri#AN(Fx|@sOv4>xjl~7}SXp<8fS3{GuDbFQ2lE~BD8KV?=$-IH2#f=(6o8Gl<?QQ)owpCu$SL8qR)dRaMS;`2$D)$0IAtIPgV{zB;dywB2iBu??veRD4^=!|gnO3Q6US*`?JWGv^()E)FY^RsJF8|88qunouTsl|)VYotA}~SDq4m;QY16qhn9XyWf_uoOLJSIT7tlb(aYaD^7E}&nWv8m9vg!#Mdraw1uslE>-WMJlU^NcHapJOEF=vn4vQT*+mZm}{nep}%l&A>#Ag!><ZHW>xqA(-{(xzEN+yA^#mFPlNKDEGUGg_o}JQuMGjxmHk@06!t;8LI$f;K^R?Jz__Y_3&|yi(h={J|9C+-E|9`K?fpz^wq>t;8AVX!z~hSG}KYYjsyX|0)Ksc2!qI$ii<{2k&GJh@Mi{b_k*hJv%hbUszp`BF3~B?1I!j)0FJ68k1lO+9{w`cQwVpB#;z-r}r!P4Q>sYwm)9DtDQbWBbv7H(lVg1$V(mkK2$$!1T69KA4($3o>q2xyEK9K2bRQ><b_<UbqUDD4kaRW=>;y$be%vY9wx8T?uc~m9xVwnFUaiJgi?~Ntj}`X1p^1+<=Ggh>h9cHMnvc1W;DfBMSh3>so%fD4F%&8%e4mDG#xqZPnuWBp*uUgst#u{L}r$as@~jiq^GGssfW9*XVLI=?dKKqYCERv9LNG3{Ud2{0;5aGKOiM%RSxv?GpQ<KO=4qkkDmXgatnm&1R#XE@5E?BmL24_5b<bxVlk}&CsdXdKYVB6<ji`plC3|(Iy$oFieZ1IAFz<4xZkmUlAJ{#ezZ#@Z+~zf_2;e{uWKoZ)6#6q0^5C%r!(~;;HO2ZE?ecXv10*4b96$;a){`RJeN>#;<KQb7B4J%wSjQkac;pUYrRDVKaV4E=m^6-UuBBGFumAFV7w82MG)y1f=Qq>j2fhwb$l2Vynj5B0iZ3$wBk3c*crx1g_UO7WGA8z7pTv`T0#2#)Tq|9yaqom-`WT`SJ7#(;jHVZ5$Ri$O}q6sd6$y_xGEL96}kwpd#BrsG~kXC@u;*y-*>MV&mj;g)au_emY;w(pSH}hMs=3G$|=D0gjSc_#jF5VR$h$OJOb?>Ewofu)zl-@fT;1WDByZy5HHQi$mlgJWzk!-Au9;hz)?!qYTeH#)>`q(y4y_x(N1!|EyF&Xr>?cA6gSyIM|pqbWYzkWs_9Yivko|6O$T3MG&K$xk)AEwbJ)P9ZfsO@0Xm9ps1|mE0Uek`Q6Q{p?ssoo_o}}LRv+uLJ-YBOS50hceIDx(%PlBw(@NJ?6lb<wIj)E_NmyL-KhX-E%yb9^Rso2<C?}CwZF1C6d0`4|u~<kXMdfWqPU8Yw08(xkzY}HsF}NS$YwCy*2x9KX)dW{G$2!!tYOFd&!SPt3Ko3A%WUOPT<>q#Bt%)iE*LEnH?LpiK`SAsrIA|<^OO|L%#b0iO1r=!i{X+uXU(Es*@qq7a3_;$k%WNbBYDN^5Kr0tw;RBuHON%qiG8hRG`?|bw1(3qU@qzo8wMxq$j2m#62Y;ru^2FLHMsW3a$AEFGzKJZ_It1v?8d&G<byw9#I5<+B?C-Yar#&C98a$VNaa;<A1KYeRCZq~3KoSXI!+BKj|E*SYeAs5AT0cD*_7K_N2p%i*m9Xw18EL0Ck!-&!9ebCY?v|@SBDA}PO>p|8vTqy{g4Ek{afm$q5V!p5%p&W8itLL=V9?DoWRq)wr#<j50wn<<(*^jjD5X3L|5UMvP|NgwB_Oo|chWC&mRrw*-aHxD$%Iyt!;vx!c%cuLsnF)YuV~q95KUxBX@X?f_*%|JS#Jk+^wh4cS-KMCD<4e#)?T?Gwnl`syo9T6jKCpcN$9mMWBHPdzO>xmT+7emNNtR>1A`@a!j~he`v$62hvrk&_OXkkZB1`)n+Rl``NnvL4kiGX9c=3I0moN`6K|%FJvj*FfF1|;+1a{G1CT)qi>TclI!B})8|2LeOyyGCdsU<?bpfw+A5vIgb`!V7t;d+ku(5zk{BC`FJsiGy@{zDQCgWeph0HmRarsI*U|!fGsU_Y&0<0zE9Ru<>$$icuDV2M5YZ+T*V<W9NUkv;~OQ^cTK$qkdD>fhM*aO=IdsDVHd0ygwIs<n<bFX2Wu3v4%A7=+&MB|i{EKEQC>{UrOO<`QQxS#~DsMhep1vZHglvS~(66b5kwKD$e51lNwx129iD*#>zBvM>x`(kqSWU^OoiU_m-A|df<qi<6byBi9a!>^LP6yDSEVO0VIq(@0}JlOrHT8juL=l9SYDBNUnhqCa036np@=RL|NRA#@o`%}OlsiF>UZp)xiTZ)Q@p7E)$fx4^X@Nl+oG0Dmz!@~4em}p%sol@R6)-bD2$f{hXMlcus{E$g=nwO!fSNrEl`|aIKLeCNsr(S&Mci4Hj&Z$E+vK=~};Wowuiotg6k}~WA5$MV3OL0|FBnB;0OpKBF+?}aeXl@w{=p_Auj_@7y7z;-p*3`vQ((g@h<!WFAWdb2?fj6Nl)}F6}0bw7WtqZ~3$YhmS;_sB6T;GqiBcPmlv^Jp6z&q1ytqmenga{5aS9tKNbUegJThW^~>EQj1DIP}=e_XOC`rdTl9;>R{XI2ApvZ(T9;p!@uWBYFBpwksj-d+Z8&FX7y_9Y{XE2XvCCr1gv!nPQ~B1ziA!x46v)c<B&o93Evc~}_1qOL&addZY9mI_3swWu&yDUI=>Q5}7&vOy9raHSUzUp7(%to}g1?!*c#E^>eOBiQ_p;Qhj^`Ld2#u&%Zt$!<Wh$Lg>#q@)Qs2wSakueeZvcizkgrhJ-8?7;t|fGi5ilXZ9;sLi{Kn&-lA1ZSOJz>E<4vZl?{fc2iM9mN37hsa3<wR+hnnCOC|!si=tV?4bQ8M3FS;%YME(O2!tj)}fpr;YxcXEvQ%zC8M2j0(yp#<PS`*8c?&8#3XoX)ge;dQakxU;`l<`fRNI%pwWSpM8$jNJqLH@dH}7>?d5{na6aSX`v$Hy<i^D^&^see82{%P`)`2cv)9VM){Edd&AqrDz-%kt|>zeCcr79s_?0t6pAuOiVCMCztVpR-Cb(SaH2oPuffGfh2}+U5hRZ4jsE_mN1^}!@oS2RZ&I>3djUzFjHOYxoo`G1;=35Ga&CJC+EqdFI7ssWJpjklq1c+2`y|}&CN>}PYc+0YM9t7&OMqm+Ak`p?Z)e(C%#(cjo8%Hb5dLn?0~4V6AF}IETaAyUax1NYfC#``UC-wTU9UX2WV6Xx8GV`}_0&}*fN9H6zv7G1n2-u0b=7XPCF@$t=mHFp`UkRj9vf+vB2}zuv7uuw8x8ga#`NDZSei{|KDnHLm#Mh9)J+A26lQrw`R#CIGm_B6Cw(|f2?TH@wFm{XWL;?V=n@hL)D)>@%^2AM?a96*tMnZiLG6qMC9e^M;g>cAn<{rsU10f_fY`VcGg%wT>Ae7m_|6bn%A^pFDjjgWP;d!hTG>-7P%LnZ0jkP1ynvt=^@jr$2uIL1JV^AOh$y$x-h1NP7D3~PXDX7omZT4NegWDwbt>|N6LvyOWLm7rqWd5#vF1@l)*?Ld#4qX}Ej4j%(0{5RSNL^2!Rfis#ebG$EI*t>af1DW9<{HaD_eF<U4@dGw2sL-K%;pB@}p9T%GI%HjX6|`Uc>StnrYu$rXi$pNs`$uUKk>X;BMDJ$zDhm?_a#=SV(am%=VmjrH%PH<r>kmb)k2!TKjOob46QmpXtEwYN)$<j6S}Z<~5*z?aW_3(lSBa7HP2b*oOYwVf6LUzC>!e?xmO=q?(@4kJ*-v)ag&ALBbY|WacZ{b?pE$oEzfd{cc$9CQuGDL4&Wi;{ePt$c-Rr?Fitw<z>*`Awk0(tKdx=0A9zrp;f}NpR619l5xg{$lIqz*QadAYp4Q7`zlF?_zR=$=mQ<7no$K|kT&v1NWLdiq5}Fp><tyW3eaBa5_^iB8e4E13eh$ff5({BP%8P^jd5A(5ebq1)QL=+@@o!&OgDr0rF9iYxdO$dU`WT<vZbW6x~|F@aNH)hIS9|6y(fymWER3F)KcGo4UH!t?-?zz<$Fx@=y5bvyVVK%L&;eE7bRBJ9S{n;50$51okuZzosbHc6Y3o|-Xco6!PkDS@P!Iqm&t)zpT<xU%7otQ+<b+s#SYE8VH+*rKn&#_K?aYcLD_SHyoJ*yC6RXE)ej;ImxL4fe4hA6wCQp#T=Uy>uBHo!EQm}d2-U!fJvtwZwmcu|>Z}TEL3{;!0*uzL?86e@YUa(rFHqu=eqRPJ0IxQwn%cG%PzfSu(h?{R9R%jm#tKN#kDv5*^wr$=l))eCy98~d7z9d5-*$|THLoQuAg{ZNIDSH!de~I|DbBqgXkKwcb)kNHalCvFz(xRw4>S#Tuiz9a1(9Bzrn^wagc1)1|Mh_`B)r0rgcjJkyfxSqP-3y96j}){!n*W5?s~F-NfMZS%4_m>o+B?Ezx@7egcz1>Mq2@qk#SsC__0eXU@+*WT=T7WCD%0d4@E8byb--}c9G>4G7IHy6q^8kr1Ef+1>|`CUY~a9o5prgV0$bwEja08#vE|uz-&@4<<*H`CD2uuuIS^uPfu>#MZ(S_HyNH}Pf&r8s&`HXjMw4=?r4QTbTT<#3I;tNcAu9UG4N1axl#cd`NgUiuepR&f_HF7S`(GbBea+lS~(tx?VRjYj<BHX1$47)jJP<07quZDFdCUWo5?1GD!#I@X(!DYWGxmhWc*`BdS(MHvCxga-9$^wR<};#rT;G|b(+e7l*S%_Xeg>cqoq@v!Apa65464Jz+C@p)HeffAhtwJ;}c5GsQN2vH(?;&Aihv+?dPF9+!NDz67|8g9Kc@7>AR{*YJzmUx1iL7F*3m8cE9w>A1(jTaA#2kB;TnGNjFykcw*Vw=zAdz!4eZmJO#Jc3XF$IWwf-Zq{&fm3EW4?x#MARBGxKcI_)$F1-U=J_$hDAN7v6g_5K$Teg;oWF#7+YP2ZS;;>#oNwGDuHuYu;u8>C))&n*$?!Hlqli4%OeMZ^48b<@kIhvXQraa|gm4xj~>BKlq6F60J80?{lwBoJ`PE`kvPegvilgiRr;o&NeRA_w&04ERTR(OxghHbp_o)gD{PbuD=M9Vk+ai`9g;@*)~ZrKy+{-+Zl}A;dv&5cy~B8lR!#XmFmwhUIgj-||nwx{J{<`#gGG)NaPd=l}SEP6wniR3M1r!f2m2CBLC(-jv_!!VhI`aq~cb4Cl$*fp_@u-?tNgI$vyHqDH=tIARXfS^6^3G9o)f>=7?%q(*nV^+Rw%7y(>k5B3_HTI+j!5{tRMYqIswkUV1h`Yaw2C0|sEzJE-I6@M+qEFaYu1NpO`3NVd0`T!07cqG33o3R3fd7P-)PIE+Sm(kFJ9E3^nmk0F)(f@Q-KD`rxLerynLgr&nG7P`t0ww+)(3S6d^O~m$%e<3;%_P*y?GT8`$Ml^n;>C?aZ@WIjn0cywt|a_3a6CXF#C{rrMN7bjNukEu%j!v!c^=^w!f|g7Z__;e>1U#PO9!D1;c<(iBs^1)5%}J7!926fInPo&&l}phZuX<{497xGt*2qOQRa`3Tfb>MfN1aaRX|FC@`jZmOla0Xhy5HU&tFkz^tOHQD6HkdcD&UijxuG#bXI8wgGW)!GHs^_&yPTn4~Ua-Y0LGIi3ImGY6YU)3@Z}HS9Fx$9g)Ootm#qjI_n+6#=%lMtNdGzI6{P;FUi^m1Llz&(+Rk>So>Q1qC<qch?RXI3obE;eS1Pr{!KlgZaOWP#09QrJCxPQYN)<iV@Qr*&QU<TO_n%h2WV|??Mw9He^y~j27IO9yC$0krmZ^<sWzJ;wY4R`I?3ExDZYAuc%iSdzYSx08IYM0>)*dWTN=2ixfkM1WEhvg09($MaXo7a#c_5`hM%GkZ-gm2#({V>s!3GHq|Ng+Q!lXmO+$aLF4Y-T7@}MJtV5Fj<A>k91Kj{P&1dGYHNozg<xm%^rR)F?Z+)%GAp0>u^rA=$0<V;nIWgsPwg|TQ8aoI|^*cT1K%TSi`;O983rT&IvE~>xipX(;d2(7{FGmgAxVL+ht0*PMFO$lq<Qoi3T3&LpdX`8g*9QXz5mhV~vQD0#U~(IHJJrBD%l%j#0c3I&NTbuu#(6_-Vw*6hb)<Cy&^4YE^JS{J_~Vti^q>ij6ZEvsWI2XI{DIX}Dzy`;R$ze4Vk)3~sn5wu-o-aSPVGM`Y$4#1iYUD9U^6Odsgw$geIL{j2!Y><W)N=)N90e8I0;p01n>#K3%IEGzWiDe)_#V}?JM2rdxSU+oN0|S2qn0{9|N}%V>xCToHdH8W7g{I2d^AFyp_dKMK`v0JgYy}$9!C|LxTaXJ9%o{BhO$e6@CoEmd(_WW|qWkIzVljU3sCc6E<*va!ZaLL+*rcD={*6efUXGLshxrp7VHyX(%0EEpz9m-;UZ5mkPZHN|M2Wxuk1t)o`RfQ<&`!1V|nZ>x9REH?#m8B5S$1|JZ@f^ZlngI=<?1CJj|+xS)nNgwz$wrT?zHIC}*)XqXMbfprZU{JNS5tH9rdnRsYUO*cfY*3Z8S^C0hm#^cneF+j593B>?W{#e)eOC)*1v&tB*TaH4=LDg^MZC7JDzWvnXM7R_Ha4ZvFy7ngr`1vNF%Dge`Qyr;Lzf)QTRdV-uh^y}#`ZX1V2ICn}Ysd@dcjTr)(JKa^8t?qohUb&8$<MtpWL-fC;1A}bs=sumDm?@vOB#XLXO=$^ZmRvsP(zqNCFrY^SV4c*tW6Kqkb{Q}AW=IO;jmQ(DLgh<**Wm&Fw`?pL>*q`Oaqi!_B+B;-jE8A0h-Ns1<y3RQ5N?w&aoD<r-5I8*n!k<DA){sVGzZ;1607{e}@fF6*HBTqHh?#YaNn%E+K}Czkm(+5(T}_%!HV-b)AUNZQO@r`Q;d;*&)=V%{>r%)BT9Oemf>rdsNW(_*TmDR`kkyjEzoV)^76u;+2W|*s|%a=yWf9tZ7|2)g`S|zWH#`M`4Cu$$c517@Bxq)|tgnYiV8R3%SC5Vn|@Y?OxYbF>6qHF&z>kVyqWGQ-qenW#db7>{x?>W`=K<R5#1|x>Q+uSpzJ5qk1mMy^}}|Gy=rh)rKIsa*9)u@i98koc`}m3i3|`XF42eGW$_EYdWY+J}R~&&x*}XJ$8j>^ZX9qK3}0pB0c1AA&0+!C?0Zp>ChFBad6ifArzoOw14L;THUiwaW_y_aW^)=G4Uqa*A4_ALN^-o_=jFm6Btfn#8k4TRd4qtNNju(DvN9btlPvt7@%%!8iF9{{j-*pE{i*Ji0}VrdU&^gQBnO|HAt79D9^GRc-5W=6KSHcaj4g37VC-t4OM|(7SqaYV4Y9+rlv_KAs9}Cei>VZqr^p0#U<}JpS_!?C2&~-yR5%RiBa?S)FMQSY|_mKr43gUBA>Y_H>{24Xt*TPdXvzO6JtbtEd}j;cX8!4@}+jnoGiw4z($WG=xYYmBEw?`JmDQj=&_<SuU+1xpUYkGnkoD8Zmi9D{Am@H0Lw0Ue!lES5gY)v?y)-C&ET?!Ro{}mW?&YD%6M&;ER`Njh|-UbO3*YFmV&rF$W0gEMl3o(%ls5n4sG1>4;SJFkVY9HF;$z>4Br<LIP<Z%e)Yh1Xk9mF0Bi-ksuL&W1yT|CbN2HtA+-$!s4)vIN!kBuuHUqmY7=Y4ps$7?1(twE6^1vN+1tpr!;@^j)pBO~;2w%%;x=+r=4YmRG}y%-cJ;#(SI#~(l#fa^v9`{ggQ)6r#r<zKB(@Qs95sdUi6<eRwLub=9<E;5ZE&6YXpdR5zCkdS>2P$Kdkp~KG={B?%>o_Yy3;~Qpp2+9=!Y=wwb~99|MqUgBL<<30rw$B%=E!X{ud^<r8gqIMVxrd<Iz7M)QU(Bd4nwGd5BLl^H>6Gin_$$dT$#&_V9|?KvUTDO7I=;z)?INzTCguW&l8*qUsd~$1-k$JK0ux)n(D5J2`LD9hKd7jONvZ!#Wf%Tt0&{nj?<oZ@fTQ#F<VW1j)TZR@c+ooMP9C-LH?pd?<obX?pws8|UO5*97jA<FCUt3U)zCURJbtCgtYo)h36{f15mjmKr1*q2E30To6qgLBLinwXpT0+1ap@4}k4>BW}RJS)bXr&1q%I&prY*>4#-wOgAF4SOYVdr|Kov1@8T)OMJJb3MazTt57oE{Qle3BS1^cr-;{yc1zYo_djG_KFA;4k*xGc`W-ntvVNKo?@yKmZ6;4W89~xCfvCmz31L=}<8|pM5kl5koqyrjQ`>^o$~hbL)h>_w_Dh7iaRq5_h|#_NCpi`bm|#B!NYdx~-)B;SE&y$ep@ESj6LRBlQZwf2O5blneb0f4o(%Gh-D)FDX}30CYr}C#1Y!nJGw9S!<E=&ce??4@R$s6<SLhNl1_4ugX1vv8G?KwQ?}hVE$hZo00Yc~dhT)ZBvvbTe9eVuN`=q{PDtBe*8Zi<bGyZVZm?F#x1_@)1VMd63-M+0LFnXOk`l>};*N0$!ShV`F;h{k%(hbUFf*4iwO5qB?Ko)r5a7q?7Ocj&RXcPgIc0r08vvVTt5Aq1LjgB+`WefxKIp-Und7jEreHpal)s6|<1y0u`K!`{zMJfXfxsxq=VN`zmQ<{8YK@!%32_pO>aX;EvgPhHF3AV?Bsn~-iRHqdm&`)2mS^;&I9=LqWQb~;Cer%`4Ok_I&Fi$P-QB4wi`FT+Kll`zYt^($Y_|RyrenK@kIfuM@Cj_2_SVUDz3N{KAl(|Io)yOt7{GB`!Au$|I?w3W=phw`JTm01!+kVK<1(a$oH)z)QuAF_*u^Ue`nI~B{sLp!zR)ZzIHhG~sHwamZQnL%LXk0ZblVvajg(b0Q>R?r7v8v+?uU#T*ZpNB*VC^`UCO9JA32pLd0zl9r$&BxyC8Vns*C~O;`O|@esnZz5GLQ`Px244iC3(u$c}93y13?QEL-!JH_+0y^>`oB-a-i$H%&nS+<=PR_-fOYcHC5|u6n!JhyIw;=Y!H3H?-jj5WqXrv5pQ`y9aHNevGYSAVjFns*fH!GL}&g0(|7LGSGT?uV4wXk`(by{-qg!6J9KIyJiFKs|H8rk)UX2N+r&$t%^@ab*i^3MxW0Gu?AmtJSkeDkV0G;fIQiJThQU`-a9wGrC_B32VC}0iBl0MZ=k<{WT_XcV>yxyx_%&4~x0!5{u}?22-MCW)i<!%X@HI~d7w_~PsA5kU9&1Fkp>t!Vr7<Aq{JL8?@Z+^ms5;e;d{MC~QQ=k?ZsBy0&w!!tF`6-4UsO4{;*17%^Fc2lm@#e#TG@mr8y&qtW7*+NH#jJP^6AeKtdr%cD8|mc*IUB-EAB+_sDYYbc`QrS2t>sw@4`rgf}mHTL3b;QMxo1l0KDZ~(p8sI%<RIUd2y>w=UxJ$@*md>fH*|=U3d@o1lyFu-UASR)=t1M+k5^Q?-p@+xH&-l``-gr6{Fj*F^mMR5KaXIgA&6|%@*!J3+9f=qbn{Dal!`LiJc-SKUY25VLzb&b!{>)HbGq#EIhwjW6>bZ?DAZyoD;fCa7(g2{TmO>Rld*jmU%Qp-8uz1^NenkFb(*16<VWz(wv4aE|mp72%(OEhfS{tMCkYv=%mBm0)L8W?_3l6A`{KVV?D@@T7WFPJKQwCmuMb6E524KS1H*aHnF_ZP$IPDqM1Mn2&4w3_YE5OVo{9O5=lk1^S}@DBkA<9RwUw!qn?isPb9)*97L|N*R-M5Q1-@U{WxYzKvudo%FbJ`y^=VCSvbn`){A)Ict~8Q9EjbL*FjCZFg>@X!H#u0(wfRb8EA;sAtqVCG-KU=&`{ftvDPxxMTwbfd5^(kC9d3;bYZ0W%r-mO_{bDb23G$9g@rybL0}YcjQMmbm&asR)$;QQ4Vi?t7$%;$nU^F3fM|r+dPf9b{Us8kt$|!eHa)a{6!lV)!VT(KJk5*h<z5kbmYWU$3z<o@7@rS7fzpuWhk+X4S@s=X@0BV`Aa*^r$O@_2)-nPQs*0J*4~<JDlsU-bX+&HSUH%3o+2u^XwdRixF`UdKy8v8xgb{_GOVMw}X(WrXS)zLh1UO=+(HJMt%iystGAM&zC9qZ2vqvri-J1CQRK#|-WUAJDJPh(U_K1J*NLPqm(<}Q|V3PS_#yrkSfbyaWDFquv6uT(E7GkDc0XpHY5q3q~l4GwTRPtVWTt-{mkcLl#?RWq3fy{Hv&KD{z#@;hXpkPHEwAnYyZf%gU7KJhGPaZAqxW<=YK@T=krK|?4qQ$Vaf<4RMZ-MPZU!h?-p!h?z<zQ&V(3Q@9Sg68@g?dC>C<{Q<_=q8*Onn<@$B9t-I6>$jCnrTt%JqKJ!Su(-jR?z@+KI#(c+evufFjyoM^g>Rcphe-<MM_pE#b*+vScl$I$AWZj1|R?@F?>$7%5e`PGESrg9sHz8X1xEWk|WG1|jad`4&5AB2n^*g_Wq*uMpqc*nU>XuOLQdHfmj=p^<X&rKC>t+-e^ADAjF@rj6dNR8`AT{onWSr{B2<eTh8?<BbDlgR>1$<i^U@TTo8jBZV5?UKfK;8=<7xzlY{sLLYkXuzks$uMh^v@u@Oie~tw==0WmBPo?!knfDDgNT#CgC)y7_bN>odjmjD+#{bb3t~4<MP5RoS*nm|9@-+7_>sGOoVaLDyJR4a){qvaIYf9W9c2imnAkvL_tfWY<vw*dIVtSv$Tn2ez4kaRt00V7bc+f+fAABbOfFnnbOF|m<Xw$o*V;_R2=Fo5rba3Y6Q8-Wz0{BmWQ-V;!3Jmb>1R?C?qz^vrMF(5;HdxBB41V^i3-)k`3Lf(Yl>DazB0M+{l*&ZSd0`BXo&8YRxF(k^1YJwoz4Pb0ifbpf?Nw<2))^}??Uao8u%>TT4oqTI-v>l^56~e#=(UI#N%YwcAb^FT(t;kbAB!@^ZHGr)^CSBDMJGHBue;fSLh2yFg#`~UEffb6j<Rv;c8r<@;o<jt*{OGw=nFwU#=$s{gjT#VX_El497IMH*DVS?xyz^}d$&Dc?V+2x1hxc$mzXWB`gOylA#324#;7@0+Qbe4S!#@IYNJ_R3pi&jJ?YUrGl+JM1dk?$PG_0;dmAw`9@nQE{7{K2T#!-~k4>A}fF9$NxMDn`<uhh@*;m41!q24KGcb|#xfkAnc7|}$%YNWtH;Z^}jgNlm+g_H+wC=kVQPzrfxTy<QYUyTdv)vtpj;W=;R7v|;2S&bz-{|y?9z9lg*tOFve|5(IRu!4O!&6y-QVZ&^HaK%$_DaC_ZuHd5?ra}zGNadnKx6bm{0K3lD@q9@kDXQCh8`8X8>u&Qj|IRa8`RYxT!_#<+<5j~r@lJA=j=7`t_Aa=AhJFYJl(mOO_53%d(fPFh<VgN5S{8kQWy_7VXGKU-Mx{SZWeMdqMoCnM?!syD{)Q^sCHNB%&r`Z3xzfnb0>wSxQzBBd}vPudJ=AO)?g?vl7u$FOc=D@u9TiB(!kS|Cv4CmF0ICedfG;Fix{1k5kes>aC05NcjRy7wF;j^@-%B-S6}teIrCi|&n|s!Z48f8#sSg15xzjOiMtX;`0uL9eK(g@lf)T=mmTEX3A5Zh?GgYC5B6f?tb3Ygryn+by>0?1bry_ueyka-cD?nAucfNvJ$Yc2Bfth+I#~i*eW_2p-N}=#c{$A+@1nMxK}=jF4+0zTgE-<;!ETq5I;Xlxz802OjPoCwg@l$b0%@r_q?tFtvg$)*`I8oaW*S^aO5V2@=n4G8<#W=D5uHeo3Mo%)=)961*2(xLV^H64f@inkhse#7gKXDmOIWHXamB~(hPxx<80^c4vAgS5ZJBZLUC~0BOkFoUDSkl#bs|myy#Elyox9fzJ2M<Fr^*w$N@iToZH!5|ohmuPyxEbI9;Uk5lT;Z)k&}$eem%_@uzu<w3mWNyYR)NXxDfaqDPW44`;pW2m;0O3;+GTW2=X$Dteph(L@u-OiA70eh^Pmn=mW%H_)41+2W(=~=)?}JOIXFo3Y|r~%xthCCMNN=S|T7^NWw6>Kpd?aVQ1R;)_t9cl*9{pqwaDvWE~>-kRy)Kag18Qv~eRsP?2fCjqJ|&9nel6MY{r_6+Q{vy`GNA3mW{w#U@Yh=GiT+<w+qu+D%Y9idg^a)TIk)3H<J#dgaT8iNHFn-<?g$Oc!Lj!6{0Qcv)gH`Z)1UMpw*1hI-R)TjEJAa|k<Yb=9ceC1X=+YOX)CLWZ5>4Dg)f_lBOzoITL~R(_N<NYQ=An_^0O?7FEp!1<A@;3?PL2d+;h>z_d_!**`^P496Uu&nU7hht2hvhe^>c>#UOhw<bqzheF9t6avuBI$-jj)X3R29&c9v)Jh?SXpH^$Ss|Q5f$&s-_vrREc)4<R>ZJaAzKNaLu6A7K38&6HH+wiNv4)tqIj)lG%=U3cM!jf6iCy2i?a5UV|l43uf=~Hu}$l(uSLlr%=nTNVa{dK>Y);$-~{QnMU7gJFA>~O{RNhXk727*SSaZzk}Hci4D<3VBOw4ID%^{@i!#;#&DtssB(W_zGU@cHPyB_)_VO6t!}Lc^g6bx$?0oO5&Y;Z>EI19lC3mHw=rZ!*P9QgJA#39(hSBJ#PfPw>I;83pyW*wiQx#-IgIsuyXSM#3SIpTy(z1OJgH&G6L~eF#Y)B}ri(0L_5?9A5_w0kpOiNCZAI0UFm?GwzK-_vfmC$WyPupY&E*z9RrnZ0jtSbgVtVuyosJ_kFGA2hyxD$AWt9HPF{W<?9gEp!^uEl)#L0*2r4@S_xTOd+hzF*BIB13sikN2`0?=OqG&BL`Y!~~aoDRE!@XfrA~T4dIC#CObi)dqc)y($mS$oc{4EudCsUL5ivJHu_XhmiM@TuyG769%oE{~JZ(>Nia*wHnu0#TehO7+jC{&-6S;Rw8gnt6y@tW2SqH%X`$tA2~Fh<UPM;q-WIR8}=Uip%z<se~OWfI_te1dzA2U<>cXwYRJSx1FeMSoxUBjfOn3&M3!;4A&LiLITPOF37Lb(pD2yw$m>~gLvALGMVlJV%&c@=AgDc<MKB)ncVOQ;b;2fUA0VrO%9K3oA{I)B<5@~3T;Ttl-@L(snzlJIc<oV(=F(85Z1Qaf57Ls`uj|1?1o$-BKfhuc4(HZ5dh%A{X|8=MA|-lnJjjrj_;Vo2U}6`GjUe4nQd<3<w<fTIOXp{rzwZ<zVtMj^)Rhy*P&fO(AC*Zi7DZ3=U=IF?_l$5Tgo6MOaLc7F#jP|h@}%-rm5#uxZ~!4HvJt%x5M$x<Opo*>qIggC2iOC&46SfOWUZaVP{#~IC`t24n(U-*QczqQ9}czTac?N<t3DO5OmJoLhkJPe5eh+y$yZXqwb^v*<TJw>!%3|CY$6#|{bpeB7~?8Eflahe@jMzAy192Vbane@Maqlk5oR!cP)7+WK@D+dfbW4N=VUqiqn)On_}dV+b;^-yLkr$0qj4=4TG6+@4X!K2kgez~rW!EYD$o~?h)aU0mM1&#x^g>y_4D6iG?(l8tHg)aPeL@3fw{ZY`&02CLtvkst~3Lv;g?0-X1nwAgz^k2;tAE)T#zcuh-QHT$_cLYJ>g;J)7kd&d|xWQE9u?o!x36vb=s3{75dE)065NmXv&|Z#C1#|YE!I@SC9JcB){;(x2_2t0@so9SocZ-z8&Y^zYpC?_9ZaoBFo7|xc{h*%<Ul!IGbx&!8u5%bvpR||5}Ug-_VIt!_&}Dxr^`WWof)0jC5FnT}%0YeGbVEYw+1SHFPJ-n|%}h7lnZ@2XU=FR-v?lM(k!-01W9Pou6x~kTjm4-cQ~K_Pi*pCc{{T9K^}Lp-Xc~ym3S`YDMW);!2Vw$WV&J`gVkD8@w^VAt*J8jR~6JviZlf#LPn5{ek;_N}w^egDF8ihG^OQk{rvLMs!GzEIP9+qL7WCK{nOFs#RziHFe`(-}c2k0)M&;Z^+StUtF-t_!J6)9=*;k>Aw(=D92YhL!K_4Y`B2@oc2SBk7dY%@gj_c?CN-^9?dGIO&$S+=!U;(IA=mGF=A*@Wh!ta!w?76HP|aI^wsg%Sy4&%v~5oUo!G%E$;{X^PXB}~YY6I+n1HaQS!ZbA$6;1k`qM&O#!Q){vO-WJ7A%@wUgvRmyz~r25f<n>;yx*943lxJAkt9T8!54>5vHjt1XJDY*38W3^}{-XF-;BDB75VF3Xiu6<{Z4*<!cp7Hzs`309;;N29(0^)v@Rj-&GeF!->#|5pLQSjgeqg-&Iv#Z@pqBgPafr_@8i8016(|V7z$g85L#ZQCg@?kUcQIlHByh91vu6!H2^%4_$hiBX8~<-1A~2o?RW`wL>I%v!RpHl<V60^=S##1xM&i>76~1uU1TO?vr5g8ye^yKvnYgVgM@5((tLHVAQUEBn?l1Hz@Cz7Ww%kR8FxZf%eQZR_rWBzLie9SPc4Fncna;%42#-<Y#`Fc@<IAodRgTsTf+o77M<W&|1_19y%VpGjbfKNW=aDo|^PCN<5Gtyba;nP0nRdYtG%*TpPVs+M))Nn?TCL5d?z4{b|3VcO+qzGtYUzi0ipf7}H>|R=;`G0=GRG%MH(hsjWo7U$cQ%(;Oo6^W5Av?cJY_Di?UF0e*ax9_f)D96;2x-4#;vpq2-Lu$BzvK3^=_?qK-znC%^J4Du(H@fd}@cL8@|sy8Tg$B}wW-K$~<cS%H@yeJMg0szwnk{&q;=xtYuJgro_FDuS+Q&4&J2caISa-K{L>D{DM7+v2YEcO^5@_YO*#9S$(X75!v(%x_}TfXxcfwo2<T+1g8a!q?tacv-vUCN8i;?LMn-_cNBBL<9pLHL^I!+T$p{5`z{Ia$*BD?K_VVILN>zTrXwnDh-)5cxDJnZ0-_;axw<7-CbP_F}aUX)wy7ey~ucwZHpWcdoFxe=W@Lo0*_Tv#N)zg82ar>h=M8RTK=X27*{k>ZTBE2O$a568kE(XXJAwbA;z_U%zSk$bLCA4|6hO5USk(MZOzL7?9vlu@_jY2ecBC_p<-M?!t&9$84E>_8P5`?Mw4DpttRJA_=U|#U{l!2jSO7^gm9=)%(+d@G$`ft>$A=INmDiRzGWodj0!>f88rI8l*JuM?1pOq3LVn^*SN-IRa%2H1~8H1YS0Z0Y1$&UX$gCIpl}Qbp-KDvy07G-bn9Zth<@Jy%v5u)S49v5)gcZD4fy=kLGN)&xRzWMYIi%Ez;DGMgaqWS`umCHp~j#oEGX!AYL!vVhaxW_y7UtinS(nDa4LIQkn8fWRO1w#3%|b3NW6q2=n+Ei2c*mS|MJ}V8byyhXVOl>aY`LRR$pZj#OPIkw1fKVSv9)2evKQQB=nrssdMS>cT44a6@TLxS4{5u*^Z8kVl|L9pKr=<dOVQi#>Dchc(IMsSp>qbr-I)r<9<f6sx^eTi(2WF>QgL<4CCu4~ROZ^)#Q~cD79Og8nk6DLsiVIALRI5@&j_1k`JLa=??X76od#MiSV;?u7^;C!VTEF!qnW;)#$#P-aMJLQZCW3-ORKkCwd_gL>DbaT|T{NcdCKU<zF>UdQG10Yk35V(sh8VUVJ4)oW;`_O$+<iq3Yo+QQ_zi;F$ZbqeFc<ea8Z0!}mU8J+K`YdD#H8h@k>ImQe&CUGlCCk*wkD7dh<CVBrq9}Y0p#9$nn(X`RZUHPIsVoa}`!~(ieD`|jPnBtyAf6EgdtTUW-U_KhN;1{*f^gp9x2{7gc>7z=%O_G&aDNp`j8Fw5c24EBfp}_G{!2*cET!3YH=6I6QEePr@Wp*tOL2|IpYA4E{=)t4hlU*Q$#Q)FClJoyw%|Wgl;GNmABB*P=TFh{u>JtY+koz7&DXb|90wZNTk5_WL#^I5jSX_h_oXUdwurQc7ALv1PvV^@$QVgMX2c#Hfy5k*>DWh=iKt>^-aTfqiLJw=}4*sz$>jnyJ5Isir)&7vxJ#>&^6aIv_UxBfTQ!eigSV&*sG;o-3WK*KfpX)A&OWep6g_~jYeTAv+a0ZG-AaFI?QSB|XLCYlZTZ4J@>o@whX&rs!mET;`mdD=<WZLX3bnbsYMLu@W+m@gj(ij?DaFWe1{YEnae}Uls=!g4$VSIV-d!lp`q;7|69L7oY*tu4t$)9xUNVB7}&+wq=<4{_qS46_-DO`00H<OojmeDxT>BHnD$cT+Ia{vSz#R#dGi+woWrTkDUrQ*Vhei9rQZ|yX~8_X;$-vN{QH_8l>wHd01waH1yc`r#}7tBDB9zOEGl${cK81`C;FI!mu_Du1iP}Nv{{l(ec0G|hbb;3Nc1fTJea=0&1aLqr6h(I{_y*0&N0-`sqe3xGT33AD|6xQ;nC!j}(^vSZVf1J?Rll!-rFCZve_UGzly^JoCX)}+u<D+^|Jwh7Ua<@ug!AD#vkucLXk#cP#q{2d0eR{ux)rir?tHK$tQ;#)JBQ`-7n$SvsVSCNd|H9n&pE_J)XPG^xt6&q3(^a!W3#U444tjT9_<aEug@XZa{8hF!=U4Zp;&XrUF-b*0uB_t_V)wp4$ZL7;SE_FrX17&v6{*x5R>m?qNFQY?A7Cck9iYyV7?6*-3Lf812=iHZY?!(TRG~7Ak>~Mkn@<gT@lvvR;C{(-Q4oyv*pcOc?~URh6iA9}7#IwyvUwxPNrY=T4g_vn81NlwD6B+lCJudu&<A2_BkX$1(Ae?DRbFO;zVI?Od?F;a8{;vO2JgoYG(O=~%IyF*v#h&fIjUAlm3xHy)Jh5ptViG;HB|N7Kd%O2VW(}#pGyLK^eK?@$-H($XwhVVu^@m7fJO~7v~aw$B@85136*0FX4_Y+Qj5@1E1JuPVQWWKYL>&~OE{P^xl}rk&KV<kPjuF$=}VLKY43hrP_v~VqJUm&VnyQ@O!d0m;H&<x`QCWYrlSs^8XbJMH1avv{q1VnW-BK;{}RTB0@b`lkSkuk*)N2Oe^cln+6Lj`aFkGo52ikuHbQ(V?^98y81;PWX64exx%%j08}F9!N3{L5EWng;EwztH!f-U}0ue1lc8xj6MrmTL8e08&b;g9Q!;-y6_q(Z(G9Zj|^tbRY=lF%>squbU))TE(n4{TP1Hc}x&=oaEi*N8pFQjG;=R0^M-ewgsEZK=C+CByJWQl?gXz!s+X;G(59Eyt9n!K`b0_7n*4Qw)q2NeDspm&1QTznRR_hL6t^27PV-hWs|@8szq6<^WqBc|7`o0x7ij|KF~w~$kkzRRxb=bF)?xLgjf?c^VaiH8l+92cP~HX>PH5)nCzcIuUl*V&<b;dZ<B4%;IMf)D$Q2jkjpXsZ19IgQC`1ONqZVMq}u3(S)}^?*{CH%=DqKHyUvu<O{{Zq`6C<u4|n6Hj-Luw+RY8?aHIH%X#Jm!|yo879yDoV;Rv5a}wb`GA{2swx733=QCmhXBwRJGaN*&qqml*am=WiYpM^xX;Cmu=eXTTbUnq*DIip66KrMqmzdo1tRBh`zXt!i7;p<`Ld&PiD6g6J;yijukPLiGR!7hOaks%G%4Fy1JA2I{xr<hpi@Jf@sv!&Tp(KtWtT?TF<|1C%s5*2te260k!e)e=8mp}xAlFnkaswRH{<v*@6qJzzk!jRddp%)S9Ls58D678%ugdNJk+bgt4Fs@`@y0Wjo~Axn2h-)T;0xi5a;@R5l9102u2k=POz&TvsV74ZML*zQ){LQrilwyV8T=+420krP8&rDD@2q{|G-h76t|vjYDQF*D2$CEHi4shzr;~2*QVb_-+ZB~mT^yS-nD?o(B1JtVYqO(B9&)B)PX-h0(Fg+JB#`Qe`M4GuwbFfHQ~5~AwhKNv5rA3M7w(Q4l%a*yzYTw8)hRAmB@&J_%yQV9_{eypquhE3``gJ_kkgqD1^EHg>9t<si?D8E-^Xw05nZubW@o^s*qiRZ44*3nQcL&1~DcZ9aV#kRhbQ2iT8BMcl;cuP+*Fq#=2C<L!htvh2Z|23hreczIq)7K~9w~(0NBfo#?31fr(CaZe$<(x!_n^0g$1<ZKEsDTexS|^|k*HUb5)cDV6P_cWx$66tgM*7O?}c&gqAFDADHw82_uy)qkZeK=H<T5dt)2l_2ys%+!bhf|9nChc4A+@+~n%^bDI-r0VS~%RwYz{Hq{cC>KWQ-LPdqN98;CsAqY!c0}ko6Uv!UM+OVLLxQZKuqy7zNjYPm6Z^VO(kda*;6~U46vr<k*Vii6mWvLtTvuYZtIM3t82YE;0oShu7$X)sqZxHa=1*>p7oJBttZ9}bM48bC)@=249eG{JsyD@p^f(3cC4{>#!4NmqJud-{tqP+^RcUacCc(blv3A{F60Zi$X@4P0&xFIBr4S0NVsW+`&r@E~6oOS!8@-DRdKs4;uptEL#|q38R{Z^7D52QR9Ox&rxtU7P`Xn}je;4;`@|!<2y;M;N9e%YzLC?$$|B#j;(%RKbe1TUkNA}I-dV-hTb~oerpMefRmkuwY*gsyHHL>2SoV!tOFHZs*e^Sl&YS~B6U8e_h(FHAUC0MFH?CZ#hE7dAL^cq=!!-n2k9^kWpjCeUjz|wQ%#^*P-J(p)JKHF5&$y4bS1$DfUF#Vd{_9!~yS2IWUdskhUICpn)XceyOMF`o>eP=*zsyGvDFY6;(98P<!R1Y6vw!&!-iiFXwWs-B?wVNHZAo`XSq^KwiPL<ZA46K&^+DjV~S7TFK_Vl$+qt3M){K--0E~hgwoCI9)@kL%!`_(|V(Hy%*LjMtYBj9~2rV3curkz^NFqrY7LH8Kh(~OnO(>AF+i7ww-QVA7ljA(=-19VD5!=*w~EkD;vob;m!))}@BqFHJvkLVC28iKb->pg2dC5db&jWRpOV9-PmcI2_`sj4bH&)&$->t;l=$F77!VfGds2KIK8+W_jflolQUolFN+uhdQc(}2{d8M-T_Oex7!M*c)?RaJfWc%cDO0ZIXPjM-6%-e{Sf@d+h9ws)F~N}|O)q#Qc3kI|9dFA}QpM9F_|^-w19$*j7Nr7vz`DpGdu5*b^fONLZGjY(*hI@h!(GGrI7$i%R4t?ePwnN%M0gpAEeEH=eZm=_mXSYfq@YueF=eCF}nU6+}rY|&ERzt^cH@zj2tuWGdx^8+0^6uR&M%_Ku~GAHBP*TYOaP4M*v<=tDNTdX)yNiuVfYxF`^q*RUJg@eQN8^oc6CStPmS)?!Hnz?jp;tQgODmtc`WweQmvke<pN-R_K2v@Mm8CB8xP=^gzGN13k!GoTvei1ix1sY0ndYF+~yr-&;Cy=SXHSu_Pc0emU@<513G9`N0aN8d0-5RkW6bRu3dJHhsFJ{mLG8YFewA>IaV1xp^0UBsvfeRcspn?h#P+<ZUCRhLg0xWRgfCmP6P=EjvHk>dUV1eoqh+!6hK?DH$!V3>6&>({f37|j?I1jI39xz}*fDAUU0Kxze2mnG$fWU*6ff8VX0R$)@0eIj60YVQ%J}uC}00j^L!vP9NaDoXF#0pWm*5=!f6fzI>acpR6Ly|ur1+8O}k)!lya+!#%ue4Oz)YON*v1dCRN2<7H>SZOD2O1$`4W1!=aQJv5o*8!ak*cBiBu84_b!+~6uNpbHlUy+oBQXh&+<|{756{>n*3_9!Jw?g1WR~!ZN7Gp?3ZaHsQ>v`mH<HX~POX)%Tn{~fYDxs_(Pmt<@?j)t)XJ+WLuBgWv8=6Q!Z*2`4n!EK;;<j((rKUN-60j7@@j^wXwyCzH5%2ZGoA-Xi5#z@R$WH&!INNBJS;*&2b|7kW~5#CVTKQ)a``lGy3ND7hfG|rs0x4V4sqI`8j_$X%Rz}*>_Ix#E8lz8uXYnv_u^(!#>-pHDO{^jCl7jXkbr`+oG02K#c)Yg%gA?5{}LkAL|a*;h}UX1yvfur-AGDKd*wC3Nf3d<=Hx)bN6G@h9g4I}AqO-xQ=X6`F>$F}cnbP_C!=tnt5hC_Um~iu_Mv%{mw1GTRni9=C1U9sip<E*))F$NL+L0x;!1K(;)Tg|KNt@O2vNu$ZIrm@@E2j1C6Yvp?OsK*c&aHr6C;jW@7zHVK2Wu;5Uw0QfD=}%6{Xjd<Vb0PGH1-p@IbF5lKEwkGqZZ$<kPZ`(1Y}!$Un%clcE|C6RkviL+F`P-U{*17NsjFwP7pM#weLqITZ5QTCQK-GN~nx*kT%6%ECR^nG)dvQmrRbpQlw^$6n21wmbGt(SaWFiE=&BOT}_2S93=745ds&QY3DWSQF%VAX)Skb<+mnLaOGUObS}{`%V6+QV%NKk!C)0p^Po3JWfbbJx%sZ)h&@mXG*Wm0jrRd{Ar(g`L!~YLY<XE#}I<NW|qWvB~B+p!}c^cLWnFbj?0-HRS)fysSZi)n_{V!*@GU&_0EPCi5iu1NtTlCeEWNN4h?y_WkU4NTZ(#GF1}B8gfTJ^2UljsQFLnjEzY~5)Gd2t{W#Kw_(YOi{i}S_mlFAqh&H%;(eSk4H71cp?ntR-zA@i!jkULF?sx^2Gk5B`&>w^<B{NId-6_+P%sQ5%_odtR$vjXvnHeV$ZQD%dFd31!HJQ}5xWA-p%_Ixam&u7EOVddei^8RB4kC2gEv14T_kRm|nJC=M@GULq(cDVJl-UR?r!sN*>Qt4NA=&evF^@LHp;Aq0omWKOgpA!wrD$^wLNiiBGb6+a!_zX(Qa8o6uM<&DSIu%gpGmy7hh}<*ks*!H^mWv?3egp^I>u{J=v2;URu^K4OcK&_!o#3e)%!XvxLP@k>a}KK{Lt<exl%NL$@U$J6R4yvjBC6BGn4@g7={YskZ~l(nK7vD0aQVV7ay9)$6+Bf8pWkB8lnJ+Sz-VLARqt`z?8}W<OP(sDO=1MgZ08tCcr7d5*rFtUBGSxVvEAm2=}`KkX14%EL1ijG%vr`!=x!&5~Q_fYLQ&9Sz4a&D*9pLYyD~Xas;7IbVscy+$~F}piBfu(yEHh7v(||Z5jT;fx%*ZrJ}w3%RssvO(w0d{US1Zuw#eF+&Sr<0@~=;Of+n$gDq;rn6Rn{1;sJ!XWt|m1~|~Dh8v;gNykxKua&DPS@c>(sIA@K-!K^s|NN(BrcvrP_ep_}>zY9NG_)q07r$uwi+2c~zo(G>e1s3l($>!|s7hJ$?{DL^QY0NzBQj5(2niUs|LQk*oJ$=<C&~G@(mVAYcN`R(WrpLkq&H7Uu4Xfu2}}guB5l63s4h5fZ=(T6u&5F1s+{1$SQ4he<X3xc_rRQ^(e9*~Ag^`@AU~7@))_4y1o*d5A{_0(AVCJY!H{-e)HmuKe&b=**{OscF05VA@6>7i+X=8Ye>D?aQxs%beHCLu;Qh~c^B2%7t3gb3{@$crAC4*Vd^HZ7{iz8EH|F#*ROC1d(JW~Resv=2eRBk8n(){(<FOLDqqXg|qd=%*m7|O-k%M|LM42a#$5<41eEZ+#;D(XJby@RkroCJXYP*cXUHN|HUDI<&+I(MxvAq3H<@wB%FB>rcx%eR0K1s)T+LE0*xKM~b0{iVaTatH=bOlJ_j`{CML<M<ZbTG6ij}i(m$t|Z5a9h=jL>cL7u`q=XOZBKbB4ZUKZY*M4bIhg4EunzC5D5lnrvBtpq8hr;+k$fcfmniGe`P4?ajxD(;_85?k^{=|Q%v~Jjr~8lfMQxXpoUS!;j+&|#R$>{S8GyBd`yzU<+4eXQ-@Mrh%{5Q=y~Ni-;0w#i8_<?D0PcIWiKUq2$~G;uu?@;pE9=J(n;;UMV@2uKF4CJm?mM-x$*e@Oyu(L=k=)>$&0{%{F~5LhY1|g(}Yx79hi>}ZmZPsAC$TRL)X1L3SksN>kffWz8hg3t|5$5R1YChB5vU)3pl{$Ghl1pGwaw;485oe&u(0(JW_~dS+vs6y-ju6{k%Zqh*%ohTLJDX2HBb)z^}<A0F8DYdw!_*WDvPI+Zuz3wiHx@A9$;{s>Vr%G}iU~VHBO%WnL8i6DeVZ(WJ&vEJ_SNmC*0>eCU{yW`cW3M6M4CmWDEp5jAb5%g71BQ^7Q>`Q;^6M~wa$>xWfeWlMU78EJ__aRzV+V9)K>%*D)Vf26JrVEVz&NT|DCs->V1WvP;RUsfF+MmHgXb+wzSK{r!kXRKtREVhD2!AfK(HKQGELmrdC|Aobyj2|EiB5RwKV!xBWg|gxbq-FkU##{B)VtNnhptM@{RskTvH+hRCZ{MuCmFL^>9fHX}KW4}S(jLk(5?_k0|AoS}AE$n{a<bE)uPMgi8!&}X38&2ogeQN`5`wo9-(BV%7-Znz7@Q%s8L-_x7z|)QzbG1feQ|--DS=>?YR(p9hprwJ4*vctuRXNH0fr@FWO@>t9nbO^XHDNg)YVj-cHt>ws#YQOGCh^Usv7V4Lwb`)RQpDVnLeZ;Kgu7(ax`o*R4U<3HI3OC>C_hSU5U2ROna%UFjGA=c-F7*4>9}2{=NvYxNgI;3$z2!!BrOlY$<{rTqu~Pv{@ct?QlaHhqRbkEFM&dzkVvfhg)3ZWa&1EXEE(eACm`bcACTdV<#4;`QJ?u!|~K(!XfM^Buz6o3F%O4SXPNmqPEc<>`)tL!xCkq$();kRj=y@)crwRIt)<c(s8T20u0|jSFauDR!p={6=14*>9D^;_jLLCa=<P%IbgrZz6~dgthZ6oO6}JV=7pQRZ3jX`EG?u$;Zsq3{8NUImH`Qt(-(rDKY#!0>voo#07$gf0{}xy?Qd<1F@#5X+4BL)3DQa^?YxP((&FDPRcLf;@G_Lw?Xg*f=@YXVJYI7QVJ)3?19n0o3xYh)0TU0<g*-_kGe4ifq8AV~{}b_R4y1$dP;UzWJn$RPHA~5=U4r2S0xlWvLGW_`t^$6dfJx=;VGk(Ub(x4D@T`jV9snruGb?Kd^>PtPOlgRaX@g2~%$qanA!-iF`k9r)&TNd}9b-UdInH!3q|@X~D6Ql)O))?v`1%H=_mfTa6lSBYWF!SEsZBo{X{R)6uF^c#3sia6oNc+W@E03{&%MsipEY9i$ihpf_b>n0NT{vbJ>$D`UUmTQo;3iN4+Y07HsSWJWZ%mGezV!g=H4xYv`5DRsF9Nq%*DK|BQ3x(X>*Pcmwz;rythr!ksusZB=IBB4Dcr^u?Sdqsbo?w2UX52s$LL&(+^C0p1~^Lz(Up~uqF2XD^KIE@ypi(fdb+^?)B#Sp2^lqD$0g`=aJ0F6iNS!vEY?CK&uqS8#6prB`vXZI5xuP{c%Kx8HT_rgkNw;YIu(_3Z+JAo7fSI_WA%oiMrFs1)b#xN2{lM5Kfl3jy+QXD);WSwg0+ky`VcKtyn`bo}faqUdLQ+C-(?@$mq-FKJv!qK>o$(LOnih(E*LkhthkBe+=ng&SU{WG+V~2|8#_5X)wx`%zM&p3JjP#cn$1T{9i!5LcY57{e=n&1P0`@5biT<WgAd}SNAocGsJ=L8}^KdpN8@Mo8u!iPVxS3G@+&BqyI)H(#dF9*P|ZY04jgr>t@_-@($th+MFHVh>O72OShyX&?ATD+QVF1q1}iN(}8R)Gv)msx9UQ7z=J?#-HF)tpDfy@bf6XqdnJld&NjG-WI{B8$6dfaPlX0!D$Aeds|u5OnLji0uX5;=GJId=!Z3M&CQ4=#)j|pB_&cOg`h@U%(xEq_71KMLp4Fiz;T>s_ZH`EQ_x=tSJXVL5P~;W%4416Rw!vQ@j5Gm=?gAX<Y0v!tw`Sg|bsE*=sCKfd4tvE&n)ze_7-j3B{ZN+RY{$e@T(ZA3%0#1&8Pl3&SJ4APeBmR$HV0!`k_=vxew`;rDLxKl$Y{i?oYf(eqTQ!PKjX63Df<jQ1Qvdv4%Tp{pg}%LQ&LET+Hb(y%9%8gN6#(x{e{{ECK*(gR3X}gW`v$&Pa#TPgYOQU(m@_IaWYGKd4v*SgCUM0H8qAzv^oH_6UmlsA<cGM4kJ)*zM`pWKXL*|9Zzo9s<)tr(mi};K&V=Bsog=ZX)Sgc#e&SS;{BU~LQb*Hx3g^JW2;ko%@P0WS%`{FSaV~8`x(UJCT;Oecr`L4;6Hmm?=mF=VCSv)uGI%cE&pOmk^5yJ**i0snQ)-fZsNOzY-M}fj+2l%<q_J!<qTfqi!Qa`qtfh0r}VIKiX0~wkf@vr6&Y<6tMi8L+eHs}93x14^@#$c`<^IrYR(!ebjr9rDeJQ>%PJC+a<no3o)Y=&x_y7j!HAA7;?ff<;FvR7GN?%v0eOy5X9~I_$!QZ6{V-B0s8yOwSyYTCrb6TtF9*)XcllfSl~lIt74Vv|m_$Mh6Vafs=81#crLV5=`wG5hM3FY7s~@k8Of<fxziPNBhq_WjFk&*cs4^ARQu`(4cZrVWV@3Hgi@~QK)CdV3(<I=U^K9_uo~(T7J0^N)qTj)uE`o|U|0gRzX>gRapT4-W1Y-V7cmZ#j*?#=pBP4^bcQsuR#|RlN#Gr%8g)jI3VNCnPec|4_yCl%QDtd;*?D>6Y+go(7e}-U4ml!80YzV6tB0C;{<6MAcY)6FV3RwK|w=$+u6#7(jJJ5s$eau<Ldv#$FuiZ-bB&t_O^HXce?rotw{(sut=VQ_X-I>`E*h0&%wO*23WR)3EjV9KKA*XWW1sNrc0}jjfvSmAu*6JcLS>W;9dYfc%G**|)6l~(h-$m|a;P7`$XyxT~0E|_GIocFJr7$qbFD1B~Q}lHcO{wnHVvR)*p98LW7f_l}X3XA&enpWGTgn4EyyDU&9!bD_kh~;Bndtr(s@~Ymc})7`Zm)<Y8*MWXzO>AlK{ZyPo&a+*LcNHNDfh4S?&0ZWq*J{Bm0PszfY1T<4C^sXk$tKEO0#zeD;^e`IlMd_i4F4hhNHezHIg>&X=?M(;aKwFswNS=!s#!Ig@uZ{&tCXWAykibty1Vtp*omB7B=9WwwdgYRZZvL>}rG3-_#(aW5yS>;-Tu=bBRm<!xE`NLd8nGWzgW=zG$s3ZqK(|-kAL2Mf_8MQ~xP|9n+3VA#xu55&H|QEbbE7r@@W`FzpUy;TMJ(+fH+)?%ggVQry0K9M>n@+P0U8-fct9`qTNuV>K1GKom3dT0<hrvITLd`Ks8;V5un(pjK4)%id31gT>)JDx}JF@l+b!r)L~9YMuQ-$?b9V`*OlBK<Xr)KEpW1WY#hfw-X9)xt2@zj4uFq134IsH|{}6M%1+TUnE3QCZy*Pf0CO<A5t|&P2pR@Ns9XEQV^9RnwM`bQj2fVjS>ZuO_%cYMb3m#mVgKhB|^Nbn*~8UJ?wZ$S`_{j3oQzIZrAL%w2ttje!Bf6rXA=nR+yWL))8`7b2ZiPR}TY>ik1Dj=(IS-0=@3Eju6&%Tc0qngO+AU6;cFT?WGD3#mrKCEHW%obuj`^cDiulTAQDAd5!IsfZ_p?M8KDb_;gT~99;XmmDlWdtwd?@9!M_CSNTAnjqI%rhEmZcKQmDjjVE%(Oo{#yTQ^NOm(C<?M;_dy0!<n^;@#vVdFcS$NzitlupR$3^j_j+WfiVt1MN*Je~6>6r=)FLO%bpv$grR0j{ay<EYhk1J(7(64BKu(4&ZEZj+&NEZ`V;gF&JMu%J<VrT0R>>%kuCCi)YbviiRYT2+p_`j<#Dr`aC{sYKK@5GozKp>ua-#ECX6Z<akRcnfVGp+CKJHk!$GnS=pv;-<lyoM6DGYQ3cP|%Jv%ZNO5x#<O?EJESuWaY0<<n#|`A)#{6siob`p)E^JiLC@gV3adW#T#&9W+eq6LkGE``OHSRSwhI#YdnwsvZK=X!61v%W2C^^j)hLS2y@Ig4P<{~bb0>$Qx+I1`}od-@5pzQF7+J<{f*<xEY>H`RT?5m{{6_9X+9U*s)7HJI%#W2Z`t0;eRqlPfd!m`KW063cnFDMK0)Bz;?JK=irqh&57hRgQZp8>dWyo8a|ii;{$5;Myff8U12HaSZF-C@laSGN87rtIo}-7L803`?A=$TqyYtY=yHb0y(|m~EE7MGzq@D8MR|IBMd7-<n&G#YZSKJ@QN@c$SI*G^kwGJh7$NYqL$&UFp-_Vs2o~)T<zhg_PI8er`Q9V}qMAKM)6wRNb6}mc0A`hsUDzN^gy1g+0UD>U}l64q*q7ynkTYRaM}2m(icbig@|nykToSpJ2NMS8a-j5$#QDfi~}G{(5nH1S%^K+D+F*JEz2WF{KC57RH5_RL>s@Z9`_VO+T4l9J|rh@vf5)e{BU?C$XAsLzZ3{cM7x(p*>2_(WX$BqZuofPh(HK_I+BUoKjBLyIux|DNL(8V}65n`@Qv_!i~4s2z)UR|4so}>-WjpAwAt9$#er=q+3HuFn_6rjJVdAEVy-SWxqo9*O8dEAO7VW;(3>3n$bB}PTyB?=u|TkAw=ZY+RowQzHYLGuh-gvIT-~WNLaZ$93I)<ZFbN#PuvMn-HpQZRt?QS7l?aDMB~oz3Gss%ZEYiuDi}bslsx<hJFrQqbyeYCMd_`rDA?9!9#+w)MVvn6ykeD{g7N*MvKpNl=e1Kt@RYt{KSB6*-TtWhoVE<H<{{PR;hX|RRsMtE-^%(Vypb77s#XMf+$plwf>fo!DCs!rGA~3sh6bww7XK&00a1C>lOu%#Z!PHQx@jc$2(nh7L`G>BBP;+y0&HURNtW7DC=vC_<8ty7j#-|URhGD5&KMg0I{No8=7i{~RdvNh)$ezFVi&eh?+7y0(i@Q#^$V^)k<Qx@69$v3<u4eP_}9>z|MeGWQl|4pnv$(J$ufNwI~)phv~^TtA`o+DqJ*k)3U>Rw0}@yRfV5TB?O!*6>cE;1rjyGbt)^{LW?_wm-k!}f^s;P+mnknLtW+VS*5K$@RD_(-o)rn$1s=;La06WG2=<qm<<+aOF1w{RvCG%_77#3K=+cb4J%M|+n~OIHr+P_+9n_)e4IMJ*jH?91N04lahL}0Y?U3Lsm>jl&&kScA#-b91d|lK+Dr1+ag?Vf7Fdr<J$!at!PT!y@m7Ce-=IBMS2c_e{%oGJ<ywC>xFz8voT5F<WosS#;G=|>bB(;Sy+$&gV(EYWAm7Y?TM@lAkSNu?q4>(-#4?qZTF#=65rVX|S$o;_x$t^A7^6P7?Ptlh`-*v4M%G&`aCon~{hZy006I2*|YMPmzjlwkk_Y)4YtaW7ph2(+~3t196Dp#r@I((rI%d%}sLQ%);93oJ$$3Gc>ohP#+?@p#2mekv^6|R05;5MV@w~N&QSWv92B40L(1+73Na}|I*W@;p~k&VGW`itg~75c`lk*bWw#kD3qnXa6`2X^wuJ2VDK0Wf$Ae5NKF5ovJ?A)mx0iI!R(Td=Zy`UPnI5`BUJz7mhL9L0R_rOD7neD*ZU>zz!IW)|QpW`umhwtaoym1jHd$qmeIXo~IH-~S8uwIS_dm_YbOO><_N2*lW3H6gNILiFdB?hsPZv=?z`#l!N18D~8Q(gXr%Tvgg!A=|*pbkRw=3alkUX=0fgqeU|=x2IMpv90vvbMb3Nh)zGIf)csT3cTbN2HuiFdBEO$kP9x#zQ<LJxiRauLe}JN3w%QKB;y^Z`MNTJ7ZjK@*7|4v`a=byPA&?wVx+~OO<gk)j`92&YZ*L<wFtMr@z_~oKx_|e_I4CWb)a<+hY3INQ6xMD2nADR$SIyiE8a_ZC-8GmZAocSkm5pqNzj};N_fZ5E4~aZe6&4E$jY=!#l7u(nDu{bKac=TERi2UCQ0xaG^qvVF33h9H-IZ)Cn_QCZ7m!35_$pdqqki-q@W(UnFIBry=LqzSGOOMfq}l&ofJ8N!Ch}Rl#63w{V#*;c956-2{3DZ*P+atUG;zy3ZAiv=v15DPN+d0Y&d#P#v|xjF7lo;c!?|LdTaq#ib9?8!m?UQ4syW<VHt5@)KSOk6y5GV2B<xCVJkG;gyV>9?o6h)UFV(~q%zKXQB(272qN1iXPm$DcMWma{UI8Y(km@<psBL`cRC(4`B3wC!$m0R><$nzR9q8TS-8j%RDuBOeH0Gi0N?=J05X@3L*z+ow%sE9Wumy+wio-(5i-Fk#s)iBR<19`uUqE!O`4HfQ6!@2EFw<2qDmE!M2fm{g&mU;x$84U_1TEr({_zkQK6YhaTI!Se1TljUbJETX2_pgM5fCNs*z~hOmQCBB;m|aNJ7k#sq$D3jQwr(CDH5Ic*MhZ?by>o4*79Br2{QwcW5((xYSnWFCr=3Bnq!Qotsqg;;G8QGSVD`?*ZLAGMjQuAq@#%Qv?ay**Tnk*42Lr5_-MtBFk)uS)BG)#@paZ{K0mZcj`km&5T<%(XLamOtkXXsiu6gJyIO`z|j;pc16gUp0&+phZN_&>PquDLE+#yCq{%suX#7DAFmOjYgIy7H&vlSRfp4}-sRM9)AX=TOIDtT)%1`?IZDJkW%bd4QC;T~`JmQJ8JZzdMC3(t<uhSF8&U8MoZ5#-t;l4QZ)jMZDvuruU7m><anhF_9>?V}79?VZ+lxUY(#w>EwDYCQMqH#w6+=kV&3Xz~nKl#ss;A_Wm2b(^$++~9XjKxfCkl>ZMA#_0IknEIU+Wj|p8QR@<&jKL#it}p8%MYq$sY8_=~{)9OapE|Lp?nrJ=N;#^7=`t9;b97`Fk4C*ru5mC6Rk-Vsu<M)TYs8n!IKj8k1;zshGv=);l!Qt7t~X6cw3FIqWLc%abQKlsG$AS-0|-NKdq=$>iv!ESb_hZp{e!QWUZnabHtRTb<94Ri$3OQW2F%BF`g}(y}`SRe3V^WQ3L>Yh*&|e5e$cN~YCzLt+`lG^$*W!wg$AC41*lsnR^BIc=RP3CEtPyyo&4KO^?Aj(N~%l>4#HbevGgX3(^H>HO*vwd?xK5%U$xNJQ0%XQav=b*9+x(=9iZOk{EC8}!b!ra}Eij8%mH*swl0l=LDWe=N^1=(MWv(}ycQ?z^c+ik2$k2^qyxfvRTaRX;{lwEg9(QbjB$GGnLZBV$ZrF2-3IWl3vBqMejEQxfM_=U-37@r!(RkLv!gG~sq#U18xmGuNT}%w_5&Qe=`}swyY>Du!#wSfpqzM{R1PScz9{5Qhm_*w!#kq}nF+h67!7@~QRIV*JvEWH@hqIz=H`kp$P-sk}xvQ}ZdQi{+6Rp31&o*utoX%$WMAT8cS8BC5B>oiR~t!xTwq?8;%PNRkZ+h6AiKhMTz`b9D(IKnx^>f|59pH8n{O)2@8yL{$G>D{A96AM<K~yqQ$td^rZqGTt)rn6gy2oC0PehSezxB&V!h9+f(eTY^a1Od0&KbRzG)8Q>uJLhcrdp}{c_a|ke^6HJ3<VIB7U?WP83qgii*=l6N#*SyCr7@fNwjt@(TP0#@UYs39ScalSyuFSX<2w*^U#(%q!Me3)S?c(&6g$D;baZBZS*oO=ng7<#~!l(%Xy@tF|a&SMuw#KqdDTw$9t?XAY%F{K~A>qmA*7Q+ZXsPbD^L1s!j~4FTiiks8XH_!EE(HYxh)F0(4WO!@aTPaWjoBKZ01t*U6=|{F5;b9BE*(={4$ryrA2@jF4~HlgrM^o40sCt^Wh|76FVk)cBy+u=Bjz`4Cvw36>EQqE=|GjzBuaTw?Q|kCikXnsy+BeIac)%Kw2X8|%XceKnlXA|*$;=LH|yTOHHmTryuP*X{;g`%Sk@+5zdV=tq78Tj<}wVF@g>8}g}1^@BLP-d8#+nbz)5W8@*X8Ij`rIJ;^>w`9#hqXE1q>%IyQlMnhDKlqCORM1c97&I%+gy=1sh0%<GLJfC`56&$AQgIh`_s(qm(VNrbJc*?lv&*!t`G62(E&dzFLGdEt0z;N7|kzM#1Ump!_gzo+l_qZ;v?#h-?l3_Y?M-TBf>1m%y0TTa?*C8XJ-uv)bAgjA8*38U7E6hKv@|MQ3r)O#qa08KutH@ec%E2C5(7TbI8*4LGAK=@VF&ve*+{!prWLhvYjKJBW&&ESRj8fI^LsoaM4py!h>FA9EF-a$1a$%z#cc_E*0DeUU6gG~(I^!n3q=s?;!pZL#))9>wFMO|GXMRgF%NT)AwTVXX^wvPC(xgI4eki1iO|Mh9+*hQiqmc7!jLdM)k<rYJYHfmw0q0~FzB;e{kc_6&={*1wh_qmv)<>C3KW<*p&VPPVamB>$;3Jt_Kp9dX+SDA%E{27H>#|lDr>$pNyf~sMk9sSFMkcnR}E+jHF^v=qqYU1&iSHP=|YQ+@U4nq|`QtwhaQ8F)dL2PSQ75GyeqF|`yu#ng`^4L_)TBi6?c)be(Kv&)%xf<h37#gi*b)F!Zpi7F#pOegsMl+mUBMa1_*<n8;=u;Ck$mqr;31S!EL9VKTT>fGQSn{CFq_9?kMIt_SOg5i9V6hLB0XY5*KWqH9fnj_BXeqK`5J{<mxIrbj{`x5uvlkRVBtV0)MRNzaK?`}I(FkYNs)?|(Z^N>=(evkqp%9N2&9{#v3IEjmcp15K<4OD6r*3W+tZ>WjS^zKJDD6|Fe`YQI!B5BaMGk%g7(hR>1kwSKAD+%zr3-Xy3qx6jvE&W;;+H~>0pcXnGl>3d7dU%{{H)H602-&)sPPoM5C=(yU=~0jX<Q2Ojzv94qYVmtJmqC5tFdSP(BTzb!_h@X!M$6pr_6PKFv}9!Z((s9TT4pGlVg5qp1mY>4jduE$1o(X-&S@|Nk4()o^H)PA4b?4y&OWkU{)10Se=pEqpFs%u!7tw@T6qY?Af?F6b3mbdQVZQc!AJshh#vad)~F|t|%<)9?vJDHm<5Jvc}>mfPQl<V~~G$K-D4PEil56kX2r}RbQK2O;uT<mqGK|kqNA=sQrq^&pw;+I7^A)a7Pgo6>FHk78Cgoyd#RCVB23kHRNPw&pqQdG_tIps+MBlf+*1FK#j~1$`=-Rb+OW3hPS!oBh5Jk=noR0UEs%~>@S>(V6w@m0r1j{JgT))ye-~l9&IqQc<l;kPx8Xpnbn@(*C4#og^fG#Qld46;{Hwe8iMxl+v*I;7>*z-=bRFH<B!d@A92Wtj%ywK0VPPu3lnO{_T}6r{+2dF5H$dt1jWk-NH%4->47La<AHi&%_>JbcFS7jaAD{O&H#aWJ<xJRVq^+ZY$Ht^5MqQQ1rxQlg-U%i(W|Y&Cz^UmjDpGbZpJ$XWT1%<t1sw{iZ&6yAC$dVq9n>oJka99g=OqCRDRQ#oUNcJ3y9uMHUq+sHolClTeTF}T8$5J>Jf<FQtP2A*zdGKrirJg+gJS`%MS=J2RW4U4j1nG)cF>{y0D$muam#03M#Cfa4QU1P8a>%LYL%|3xV0&h_<S~g;4`_p&6b)ugeRF+ZkIv2NAd#D`?ISl`kN4pcM43gYro`FLP64_f-nQ0e*G{(Lh;29|+Lp%xkLAy^r+#fXHicnC(C$Ye9w5eF#F<x^yhtQ?GNHUPP>2TD|<7juXut-98bWKcXgR)?>^~fNoa>9{8pQyQPaun-nuB1<mRV=JvIg@@`NJnt_beko=SSNlU|mxv5E24^KvZ*bX9WpR2p<aCrmok_U0)j^k7A+rU&Vec1<hYM*oW7Q<bte-AR;SC5cY@P__tHv*D^uT<IlsL_zzOn_qTQ&sj<&lQu$<1(%cKvs~|ZdRF*h#3SL?Z=&}0pwemDu@uqh$AX80gjB1=5LK=y7{gm9}v+_kW65l^V6WZ?ckIHegp+=?YBM-Ulbkg=PJCWdXGZ7B;Ma1nqU_T0TKpr&t4nlgt(q^t<K6Y%_fj|rggs%E@Sc3LF8JvWB}%asi%Wc(fQd!RB4vYPy=!xZ`|q4KDI(k%N<=srHjhsfzCMNOQ&UZ!VfC!sf!6TtXkgE8C?M#V8(B7=cl^DsocwJ-Dz7oq$~twEO>#+Fko5`L|;Aod``dOg0?9>c=fSp$vAfO6cLu>E1&Ur8_fp93fjEI{{p~&^}kUWblrF+*u(4BOy@XwMpjWoS|VUS+6cIrZ^(_fad2d=$7<U#MaZY>RUUdKP%;nzS=~I2(8mr>ZHB0G!=*dMy@b(dma2sD0=bGZ4O0rzn%ZgKL$~1Qb}!EQqf}AqF75lSbKDJ0pL(*qAX4NJjXx`gCsVUvbHyH&eyp3_oh-z5yOb7lOR5nI@T_ecsUbG~0l--gNiH`!1oJ$bl?zOY{L+Dc8GV69MiEY*Z)_#{QK$GR8mrTI4pA4nrRYo=6TGVCjuob=_@~u@t)Ouak$ygW08kzT_{?10A${DGp`syIZGdT6t8fNukZUDan(JmV=-2s*k<Fe9=bz$S<jGT?BS-LEc}xk2r~rdiegLH>{VnTtUf8|)e&NpN*VG!dGOwv%<A?|c07Dqhv<bkg@79l%q><phP2|KWoA8-N)!sWrEiM`K@sCqLNQltqHjFR7goNK}T@Wr55CRES!70GGinT$#MkL)rt)G6>!ZD*kRMN^YQU8yfY}PWHDK9T_mKke9EF;A%tcE*Y4R_iR1R&-2SGPXX8vCk)#nFs2K~hd=AEv!Ayp8B=wI4bROcZ;wk%i`F*Qld_j?o=^OYRf=<>cQxZ!AACgr+ew?>Nymp~=G2MCUu-HZ+%6Yo_+woBDFeK<Q)`{xCo+K)HcpWN#^fO%i3_{ruj+&dEY@RHKJ_Pr%_4^?pD~YDhUB5~j%pyqD^=^@p$27yrgg7+9Q(3-#U=21#t`gQ0BWi-1&771^ag5r}Qki3~(M>$$4JB*a?x9gX;Do_D^*H7x-**cAUxC`<}hnaV2nX^;BTus8hN@XB?x<euW8IkYukI*$_o!Ne~D)e0c99!i|C*%#E>CaC;E_OF<rdEpANIIO6d0$BXxczqV~@9Uf}Ax9VMD;=osl_{X(RhD~}hK-SNNq7{bci)3@4Xe9>TNu>d%+;I5ueiaa(CiuOFVyIKyk8ym^T96&9o7W|ekx?rfz?QPWv2e#ugg$8wa;EyL-<+JSl^MAde}ZqP8;b9>A|hmwSc5SsojHM3c^qVf^ge5wjdHBU+>i3imYoR+hk=OGmk+Sb^-SL`Km_CNd0tk7})nG3N3K(ss%td4_yG(#Nyg9FCmZ;&?QdhtEO{s7>s`@m$YrOs{moKLjNTfEp^^aK)2`jo&}mKW5<IcSDr4!xD2s|){s<npnM9v()A)91rVm=oYC-e_YI4{YG4wd9HPpq+eeSqSVPgLNM=$Kl#;hdlS2#9^Apf%rMzV8XyAV$Z#vo!_5CqX6{`%^qw7s#wlubYz1*~m-JleWk875Goq9N`ixWa_Aye%zyCkO-G^gM%uNX46*IBL1SqxO#irmVp!{QHx$pUkH%s`d<kL8oY)G$fx{Vn*=6#}<{F|Qh^T-7XBmjncC$A>4b8G0!k5rCInyNIj>Bdq?yHo7ql?$Dp<T_MlgrDniNL>?4NGubO7f8LkTGNhdYnj>*DMBq+_s15M;Z=bm!fi#n(KH_-CXcJ!x)#Y1Thqi_yPz_J2nxTXrH%0SP1*qb@KTc%tOfn^3?nH#Hkov$3^C67z0_*}K13d$5=f=6eq}TkuZ&{?c-`xM}-tIjw+c@<_N9WJ=a}D9}5FavCuQ@lr?W99ymr&)Ye0A^NUFhJns6@H2L*Z-J*fH#T$LAcn|AVe+>&n-y`Wh<ZJ9e<21_r{iyr61$u%O`~f&wZK9wtD1Mw2<+^t@59G7@2%YyF=C<bt0W)#?RVOC_yH*S)K&9l!HqzQCb;xcl<G*KXtUj}GzODJ(W9)>@aQ2w!X&zA^aE<9f$_y}kUs2b+7A-z9lu)~p$C-5KsW?2hd&E?mf;$nasqWtRN-y}o^~>)X2PxpvE)e$=($jCi2YXf#o!9$$7MGTa^8jE%l$i583n4J~aJgdr6y?<6=a!C@3Gkmg1ojl!^$uf_csp~H`D-^S=WC;gM9<Co(XZjlsYWS3T^f*w1U{2ab^NT!Ou@Imih$4sAtpq5=PQ~F+X9bqqs2iZM#vqfC27STW=0$RS!-0a^z_#FLh#j#kpgA@SrVI2B9Z9cJe=bX<wqK{?a@NSdYF`Y-`H&&&gW`?O*a!!pyL{+DVZ#Q?nVC3h>3mLv+=PuVRv%Bu+ARqvMJomjKle=zpw<vP^xAG%mS!iWpiO_0Yq6<$eLs}P)E7DkMZd)y%H_08dy4%IBcO2e&pY^p|{OcM|8>M*W#*%kTs_xekEw}3HZ5U?*HOxlhh{AX&&nFv<g-BZ2ppOlc!TL>UnE$x0<?DO(*U#Ct0>yy9z`&?rW!)@kCr|~%(Z@cY6fSrNpU0MffCnTll+V4CP$AB}=b(!(IYtR80s2%>P!p914K6ESq>vPxc$KGEHnJ&mGz6lq>TpPWa9dSXKokI>&|kij@3-Mw>EwR5_xppeUBZ6e(w}tfzR`Vi-1zM)TSCWC{*#iM|C!%qbn@Yo>+K&QyMzCnA^w=7^!MO@eE-eTzn^r;{Urate39R|pX`V5q4fCgJ%4|M&M(I2xL-oq4(@A*-4IGVHA~usqfyLMc|2NWG?Rv-OC!;+2`3}TFbleGRvN7`8I3Fr?POSkIeDU3sAQBPS=FY}jl_qihdasUv#OuPFnyFl0{T!o8%XFjpAd3JIEaWJLF!~TcBl!JQ6b|s$-_FYB^Atb@!YnW8QQz{_8-It{no)c`1WO8SY#&@PtXH`vDj=jQ2^G8ey2hpRRtIiIim@y>-yH1gWu9e^F4Fc%{QnO5#!|4xrG?RK-$PS!ay=H7L+NPvx3BDMUM552nun4U_e<q9m=8^8WT1aeUr48J~(z-oJi`4t#1-<%86Ff%(<}`t%5dhbZ%T&-4qa4B~g8pFu*zhBzhp=p#YTwy#Palig&u=&Ijs%LRlFopmjQ(&ZE<TCPc%EFxOM2EasvbB@saukBbXkYpvJn(k_jni$cu`p9JWII&8j04Gt0!1_04ep_EoIIlmke9vpZBgrs)8+vB}m5<^)y(Zp&`cXVe($z$T6AOQ^$QRcCYXNJX2Axm{X6;mZ<hFjZldvA~jD|-J9E=$+Ep7o!hx8ukns*teYhTBkzI**KdyRCw#ik%I*<LT&3Pj{?VvC6B0Yt)<-%sBwJ(I^QCYx+ay7?)&saABI8qr1O<l~JR=T>Wm1Z=rk6vAcipwe!dv<G1XWkz1~lkYC4^58Xfa7H)g|_@2LIHkTs*yY;#2?d8xLdh~7gkK@emSXvN)Kmf?B`}%#ii%vE>1jeTA__w`l<&SW|Dq0y8JZ#^$y>MCI*-7q&usH$+`5n8LUEG$CpIuvilGi!88zFrBFUlw1qdQC3=1+6Gf3V5-pp#EO8|=_ICtXj#00Q}M7<V`B%NHFaP&A@FLT;Z*o9O245c2w0txjiERYhYQlaADB8J)$Asg@D>2BnON=j|MwFR0J=^~IYRiV+UPi4rsD<J^9$KB!OXc0c&M-C9hYxkGg}9-WQ07P_|ay23gnO#_LwT;nd<HA{9}uyql2cz44K(`u$5Qik2nb<>Lr<wzKeqw6FK<h5X9DOzhS=I-r&e*LjID&KRa?F8>m5=9f2lNB*$5BZV^d%QjSG3Gqc*i`B&vT!&{)k&2+J-5J=O&z^b(PLNYTGtmW7tp$(TEk%Gn=I-dPt~N7RMUb{3Nl4m@f%aiii}&=Ql}`?tL54Ul(>Fxvd$uDf?TrPA3oP4V!7{(%CMI#7F+zr{Q6qrB#qtNCu&AQWggt#By-FqOVj#}B&%{=rwgAoI?3|HjEe8EZD&?ZylI_uUy}DpR#wbiYG_w7x1279rA(>JPDE>)cLG%mBg3i;2Ij(geXNX?BTtgXr_5C=s#4virlU#2ub#CV-=xsTqq|VTh)f(BElrI|Cz5MyR*(6ds@+!#SGg%t{j4-JCUv>Y3>GY`YtU9DYLrWqiC_^CD??f5WX!tiCf-Un(CT;=vgA!Xmy7de6EV-m1Y4)EK9>gi>@J+ll{|GHhPkmZF*iD*=KYX+_x)#fAjv9>#lfRgb^;<H`q$=$Wn#|7)ODyOS;<S1VZyQCC}*wJZS{B<XM0+1-6&;QFppMKXL>H$Y1h}HjkH;tIU!}xZ!$A9EV?W^SISvo08R!4#lv&?OkE4NnFKzY7UU+5J8w?nk#3JIO0tf*iA2LV4Kqm@i8dOBVJvuS$0XBo$23yJGHE7B!5Ip(SIoMY4hp59ou92Vnn_WVW^I4;kSNNWxM~o^Tj%FfO@4D-vlTrysmP*XEObuO^oUr+Di*I+R60c-tze0m7L6ud+DzBd6}hYmrJ}K?j$n_6In#DprBjK3re;Mlmk9Pu?##Izofsyp2@_P;6ng@jsMy3b5)CV2%u}gMYc^Oi$bbR`36fQ5;7+6APz`qnH8hZD=(NQc4XR5`5-iAo!m3J83qJb6AaOTo<}eQhhjl0-jb`I&oT6w_Ri4VaWHOcad0DICp-{TRJe5vGVjg83$4o0|29``53kr=!DKwc3RH0NP71pdOlL?B4hk~*0X)A43Q7n}d6o-oDatfl!5qpv*N`pc}LoFH-4Ykn9gVHSKoRI=X>pIlpql+V18cahoGo!JbX?i?M6S=A?Fo#tbj0@G&2?B(T1VRH0%KIh|AV9c0s;#u5lcE~>XgY%T@DZIU)B(Ov0*ycjO3)sPfyYBdFguWj9Uo*Mk^uUJ(I32gh!8%44RAoOUp6>cP@-c84iBF5Zg7Zy06Wl8xu_~08u~w2i09DHfut-C&cXNMg9Fz94PZQu58V$085)%b=Z1!G5<0xtAR#&fPo<O%5k7bfq~UOwC8Bw*1Gf)v{lU5hEJW<M4Z9S0(ZOTzKnNay0gMSw0NDyWUfH30d;p@dA>1E$a6qB61>#SDrTw0EUo#zsq2?shkubB2NP0N!^F9QzR;p4Iqu!=eacnfrL!+sdMj{HdxJj-hkvXz<T{8v~C)|SkfU-?Yq&c;Z?b*cSjZLt~iu55SQZ>r*rWEbQss^D|gQ(uy^j%YnfV6Qctkpmv9ERUD=CX0C76gJ}Y7r4zVI*cRU}ItqKKSHMz&mn#w>~F<4+SpJp!um(Dy>rKM#V){J2*U3!h(}7bxElYb%|z%NHdvvfhbUuEEE}`qk35ofIv{^Alns+fxnmE`_7QYRh|0OK_NgLhwg8^F;sJ7(^iveROOKC$mj>O_JiSVgOWbiGm78<nI0z!pa5NP-e|dqU3Pq4-A_S-R3QWAKtccp5WoQh@K_3gMAL0-cykSz_48g{Yu!<CKQjYmydjo||D8T>x7$BaK5Yb5kf=0!+oC@j^zn{O%Jv|)ue<Y~9qP@Km#vE%M@|BPw@uI9(~9hHLbb|sN#`@?BkpRuP@=C-p*w!p)^yM>GxaVJryKO+sjAErG7HT}cSUO>iGNHEWxa_E5YM0A6tszqhym_c<)izMa*-A+z{q0Cv>!@Er@7x8b1-#(nw1(k(Y&U4-}tSC>!LVm>Z8l$qM6RwLoFFB5}OJB#tefg5)2CKy2&wRD~a4i%hLgArBd;p6Sj8Y+^}Rm8qMVjeLS;6J1%o-lqZ+Vg<|nw5d?`%78PNh3zV_p78aAvL*1-%a}zbp!*O^#8w^@ZtJ%3Q&2Gu%g5<d%btdc#57mu5d6VUtOw!4iOCd>Wp4y|Ssen?H+@uLzTtF9d#mMr=!b~hrMeeRwqQyEkURNrQRhd&F852d4M%mb(SgLCwTTa^ws7I(IH(I(A06`D{^H2aF9*~Ix0(m$ZOhO>e!+q4D2b7JC#YrTkkT?ZI6wD~13?v2^0Dyr&zyJV!=JKAUsOz4pQ#6QeQGTrAd_Pl6LN|s{O*!7neH-nd8=@M2_YlJfnk#k^u^FX^013CU|EcCaC8|_iVdP&q<>8KN9vP#0j-?v)vo-wXOH9q^M_BF&yHQVDv&#;~hB{oGeS#G3BKtiD>`=nA;BG;*1;Ni1Ea~#zG)Bhhl4boATRiV7E%%M(`SjVH#8Viq>m}2c$9|aRTc=3`_dh{nC{b)|2ssl(=Vmj3s>T8u=-R-XF0@_cYvoG#eFq7sCK8;rM_g@KOp1bdV(^Sjl7ahrlVqYfwr{k$Cy-8epMh=;ski%^Fa{z;REBUV-P@xbl&KW(iMdbHQj-J2*wns{&4CoSZl_^{{?C1W0%AK9#F25h3eomP7tggu#st$uv1C!Hfdb_iq>~tqO`8d3`R{Q~a`c)=Pe4`5upJp;|723ck4L|e6MU7JYrVu=#cVamULplnGismU5=7Yri)=OBN#?rPOa$Zp%`7f)bQH3ZC|R*B-A{(0>avv90VeJZVUtTRb9$gjCXIk|g8a21$8w)bQ~Q}4*v(TLF}tX|qQE3mV4m|7>aau@5H85v3nDFdy>P-M1iOF01R}NNIG87<NUq~|V62Fn@<JS$)NH-QU%mh7oHUMrdA^QdxJ~}5L80{`jbO4GTx0yDNiVx~aP%%cjCZ<RB=Y`*w)6)Lvjt8ODSvW6A8@Cq9dII@9G*Q8nt=;U@NAmf7}`k~^eFBN;%J`HkVivq&@zB21TM?KM84Wrs5eg}as1L>h8#}2)j(&0K59-Z?n&>7YihLj+~6E`I7goi`2$Imh^00V)8?Xxubg6U(peLauGn~*%wYCio^_3tRXLbJ_xX?;fInoE)WtSPXNlxrx=?znedYAM%dn+c6d+wn5P{ByAMJ^)ZUI~O!;VGcR&I~*8)nKc7VcpL2#%{`2tAa71%)*_BbM{dWA0KwloqxS@SGKHEys<{{vs&IlsMBAh{L+J@iCq5+8sTb-CpE8P?HblV>~qvsJhemoq#gDZE=7G$mSVK-EAnH`r>%|=a`ncFuSrn#ZoTEdA@gTAt99-$bdH*Z$-o6sT%lwD>Zb$0P&F>$%BIY(uA8#Ttdzn?YdAnhdvaZ`_5IdyZg1@=Y{51h+49rdh6thIEqVNcfL&J{8!1F>8tn6zFGL|Wj1Rc#Al5w?C(N4Iq8Y0vGW^}13laI?ayNrugP2bw&;JKe{c2wjMm(bo(dx#CnpZV-qY|(xT9XSrQ*NpQsz}!wCRN+NBw7sAY8QVVLc#vOnWsrt!l1wk-AHO9bP=FlD3c0{?w~W4t2CJUcK?3-h#X(iR5KdEsmU)6i04r;^gW6uo{;YAIDZPMFa&-gWd6r$`~ao1XS3^uoFYp?T{$po`ZS^09+V0{8;940i|W;j<$+^sPO|1_z(W>Y4XUzj8<_HfCkI&%i@A=-3H(vD4bT3rJ@O4(&;<LXpra2VXyZ<dPh__n@&f5ET40Bt$#^rf;b}5v;pCCE+Nt)hNs}>Z-HC*FA!it&qW6qHrd^AqEe4&MJ;_0`2$!+gEJXSxq0~FVyksl!nA3~ipOr$=g|Cu%~yFF9MHLj`77Se5#gsR<0~NFG_Vne8ns*}dZoDCTtpA#)Con?{oLfIk{hJK5BtYF<ir@74cp2b09w?qw^1bZTtj6ecU76ez7j#)!AP25p|=61X1;~zUtfOuiFt6dp2!h>h|5{x2@o>EN@!vf@lb=pR5f(ihJVuU2jZLB!iEQXZhcgW5+xFacXPxnv!ct@z<iAfDb3dIQsaDSGH}^vN{4sv*jSa!Qa}zUyj?vD((WTMX^{Zt!esf$S9geYi+7Pjk4^q1iU7jF3+8PsOux?)dFMXx-iag`+3oRkmo^hHLDD?M3WcjvKMPW3fs*~~%2#YIc#;qXK0x6?17A2q?dbECcCZq;BrNr>2R)>NDh&6tl83-xEN|4r7(z&yR@e-HQ~Pg3)=qT*IcQ4*R)PTZE|VLN1@IL8wV+wUh}w7z&-0(=#OLO~gJn3LD%HHk(70gCL<eys3;8R)s|35cv^9KJg4jHaA(&J9P+WUax$#UiNQB1-WqZ<l4a>`58B*;vIAnOtu#LE$$Qzg?i*!LxziT6~km^dgXGN=sd>&rNoIj_iR=#8;lUuZPh^b$-fD++q{g+QyU;lbjxG)0Qb!i2PuWnVw(_hkh)9F9C5V5qqDfS7Vrj**EcIaQ`;f<3+vu$yi=1J3ls>{1o4c2kp2-gN;`dxq*7FMzY-}B%ive&<K``*w~1B=pzJ|{J+6nqQ!d^cy@asd9i&_v9+6zYR3Q*;v*-Kd2ooQ_FQYXE`CX$h#ECuTxbjk=5gTLuv>!fY&n9?)^yR@iyk+7e;(H~eqjsS%#Spm!Cm6bZnI>Es&)BD7ONf{Ye%b|PWW=IsQ$Jg<OB<U(fELyk}~vq!Ik6Kw7%W-dc?lxUAkRGe>`Z949ujc@Le#^h*;<%6sW)`+S$IljEm&UvdDE*%XW$_<*0j_EnG?5g)lkIWw#6to=m;leIi;fiCH80WFnw*c2M9>&?RFq5)4KSk(v#RK{SN$SAcrNF|z18=0$0^YR67IBA)hkHa+GpExUZ3?Yxs)2>RRg5&elvSFt#Wo1s_?q96qvVI^of^L7T+z<q7EaH&4!7GVHB+1|7FeL&6}yUe^Dl8$++TK?(T#H?YWU@GAbMj?h4f-W<Q<7H>ig&0oH2^lYw&&ld-9BLrBd8%cSphW4nyfZKSaSu;}hpZV@m0$q->p`5ZKsc1TS{bl>AQB9YjF&`Sbc9m9vyhgvj+d&{0Dx$$?5jMjy*xrJZs8F7kV+9?0DUVl<=wzX__U@`JtC+Pg=*7?KC(?mH-LwT?(jklE54F$*yRMrE-m!@1pjm)MA|AKow`HF|(Ua4}lo2(PUrXY3T;Xm($54`5`C&$X%q&<fBkPd_oVotSz<<CqdLm3>hua~|}ohPgJy3r}THxDz|rEt&OQEpw4vmPyV@PI9ARykX`@BdEn=(HwIIw{~F!FUyW_-I%ke%H9STAzq#v;B%5>9q=D)BUhHbi4NOng6frJo_y1hbAl!SY3z9wt8*ta@1KVd?PobJVdp7D#fdKsekqW)NqcoUS_afdf-UiQSa*j;v&svZsyOzB<fbF)T<trnL#N4bm01lQIa1=~irM}oRr+SwE;q=orP6QY06*8nGcS@;;Rs;Mgmc;7^OR%{%SCHEE4FH>qMW0X>jq2m8t}hwobK=fBUanaa4e)QJ#r-zF?ERw{VNXgdnuBAEh-LITy6_|VBDIFE@E#v%NQUOI;<hzGhMA@`h{eJL-%TwLK0`s>JDUdjdc&_##)gEA#!KzDD08Qv5nenP^<hd&52`6?&;Ze{((DwF7^8JGXoa6nRm!Bezg(AWEcwwi3D_^fS|ZxTT&E7K60Qs?8j<Uoi?}tg!t#-xy~Vt=Un_zt-q^8Y4(KHu(z{BHji;<nB|?owh3cd6D|rvt8^%IK-i2(LwF*zRw6R!H{5qKg3?e>m*kX|sY50f)b(8)0f}9L!$@M`>P}`Q_HQFs3Q}B`vOX;lt-Mn6XxQE!@mz6F&iS+cGOt+U&zknzZ?0>4fI3VMmMnEn3Sp}Wb3S?zn_EIKiHpd31VtLzu8E|4&uE|VQDtUykjw<Bb<B#v=-9dDhzmbh4zEF$0V}Rmr{)aztpjAkUN~^O^%w~%<U)63;mGqwc8mLD605r4{<~hv3oEGd;O@M>#vqqudKzX~_sbtOOZF*a-aQ#YE>Ov)bD(#{jmW-_nSYri@^a!|Bs%pTsp?zN?xcasU8f7l#Zk*0Jr6YwLq*Gj<s_MKpWw>_jI(&H5xF>U3U^mn7n=yT4-Uge)CEPj$a1pl2O}zl@q07Sj%a5pi|5^d>}!7&Gi0`!RG)Fbu21ez^#D#v1GpjC@XlzGzm}Q8Ju;_Fjr5Z~>~yKbOkm}HniSy8fSeSI4qNO%N9GqH_`)I_%V9hX;n+mc<<l%nAW*V*@ky@m76qs6F`)|lm+1uZiN{6cGuTEAUaT-_w}kywpZUokmBDrP^1m!OIO_ID&>WNj3_TGP5ACyP)a1-$?jxT_Yp?hyctc+)8GS&ZSj?t_xIpJjTac7oz9p<7;o6~khoHZVc}&7JVh=j5s0Qj{ej7DS+o!Sx+|+Fiy7jpiIJMSFP@}Qd;bG_!4wTRClfbbhiNq+VYC6Kl7Dzw$7U&{~2BT6A@kO+}suW9y$a0HH)1AU)v<5~ie)`p;EA<=UkcyAI#*YCXssx8XRCcuS7U`(<hTBY=LO@WqUF2PW=(4S4E3IET4l{mV-ctr)u}e>H0q7KCPhq`|^-wD~y;!z7IzaSvx662gHBjcL0seK({1xkUY65V%K)S2!`?3i}kGKVrwWcs2=p7PPe$a56^2@2hi1jsoa5yN~QDM6v^eq}xXBr)J<Tydz3|;dhxoCBa)J^DelucR5%#we9Yc|^-zCqM+shIF?;}e8?XfKLh9rk2Rx7XT*IfI()dRLY^++j}YKZI$Jjc`40mLN5s)keH61Zl(67kOa~VbK2qCIiJb|H=$UJV4GVk|5&N$kGC-F4uTBp_3)V<yl<=3$z-J_YpC9k|zW&>fH#>D9~>bX|zsRx%1hHWvIV^Ds{sp0Kr452Axf0F@B{>KNrY<$Ch}W#6>O(xKOynKun_rp)(DKJ!Zflrek&q3A$wuEe9K{7-jJPqrfqlEFY8W#>>uPlw`i){1y|Qs!qD4vwFTsF+;S<bGj2*zm{}z!*RPuZO4*9DEk1pE)aG;pU!XBl)vtwdvP<@?Xy2@afc8wAI$&abZRqe{u8VchX*6fatAO(E_5y*Ml)MBEZ(+!hEIFO#ojL!z}vl4E-rW%O3gwR&#<<xw8G_Sa}-a`-Xbvp(M$wh!D-B-90H@_clYUI7&v-)V<_zBn!WJ+ubaaQA`LPQX?|yj5YhvraefB`qr6#cOy@Wd)_tVWn-Kd+RbVPE+t1<8AYy3w|8)KQh74{o4w2QPc|qWL8kAM;^{ikdb!P#bv_)B^B&Xepx(-|LC>_mK468JMP(=w9<DbUI1vG}TVjnH+TK@zg?@FY{kEtWqi0M%nN`|3s+c5RkvJ66Tm8%BU(CY>9D>#DRH}?ZY)gANGjgK#I&sbAF89D)tCGOy3z*@B5c{I+e4pbcbzPk=hYh@b*>Wu6=hW-Y~<0PN4kiabpJgUOIYNDsi!Zy6Bi$&%jBA^JC00!0d?ti!?0&`3-MIy4m8Q)8IXDvA6;7_5=eWV(TM&UK_yONogi(}e}(wcu`FWHZekC%Ji#=quIonq%4sNxv|xGy?gD5k@$v?N~2MH(uBd<c1IUr<m^`hNToX%D82)|lg-tS>z@x1#(@fYf9aw-*L)CC8{3g28?0Ig<SidQP->XT?!sQ762nbFe_M6o&}$EELCM{`PWXdZ=~eUhC4>b+9Dk(XVrQgMnVVy=9qQg$@B)BVBG*uQaH4lmtw~RUo@bmSlVZ#j|P$cX*w<;2sbo=_(DyHcRMRTZoTvl89<<o_UgajwQ1zQM6<WK;bQ{GL+V2g(9yvuMuH|&)MXRn37yW82Ya*1Yy-YiGb(sHBW}_2%Vb5pHAI2^|x{r%1iXM1%sSmyD=73d{7GXZX$pKYh83gt<3>71rzB(1c`K>^X_)T6e&(&XI;<`uXlK8-6yZk!cNEs?A=9+w@0gsUeM)UBKi7OzF7Iss-`I5F-e=YOUh(d78pJ1+f@PO!=<Ui<-#UzZjtOWe7X$H-zX-~g<XM@H5V_8SI~T(N@nJPZcqY8Z&w{dASl5&0&Xie_b(wkj&&S_r$EG|bfdc>7KEQ?7^9DD5GMW4-rmnEne*C&Ux~<zlwo&q&)zYEX}Rj-iX|gJ!{JBMQWwLWluJgHZ-!Rk&6p{B(MSJ4{9++2CVOS_8|Eoog?>O1Zox=ehw{F*^qEzrMnN|Dph9`8c~()*ogI@&!-~lfN9JqMLw3PF){W2|b@XT-n#kCO<Yc;cSKz_y?IV1IyeYK@7GJjHYBF>SbY7QTki~{gLak;I>4Ww20@#qfd(BVGk>t;r5z6Y}kRJZe^ZXi&;P|k<{+&lIWH5sTaW2?^2!kY^o!p-Bk8>(|A>e{=vLd2!0L2BphDyXRnReSin+$h?o`fgK@V@XEnF>I`(gtjQIAoO-B^YXBfSP66Ho5)(X;=&`P4tjeE63K33IXOyL84nbe2~(d_rC&QB~Yc_fP2Z|FnW4G1ni}$3TF}KoPpy5i=8=IR#Nd3cb=yH;Mj1zXPvg_H0(`H9m%;(_PPzN1@}-Ekwv#-jUyN2T<x892%M{<DwRnr-5D;4t4O(VXL;c_^jfPJD8uTg)um-yej(@gd?Mz(@e}5*V1W;J1e0~m#TZwxL?CRdTQ<?ewkJ$Nz`${TM-17#pAKvMh!?~%ahOrilf{}DtlW{`tV-JQQB=n&#Z)^K8XSgV%WH*W#7Ig1|Cc&2RK5m0(h@A<QS=M0lS^$;Ms|{4ZYEoQ6p}OjeiEKZvb`srbVHpuKMz3h(U2a(w&Y=nUl?{zjU<x3uLB)^@Ep*n94q{6<K!)B)(Y34EdfoCh<q83+(uyvkZ+zP_F96&Y<AlBy${(;GkI1oaBya6A~u+fhb!QEuI0>(4+MUL)k8|Zj6BVPG-A6jr3E%NiV0UtzW4HJ(qDp@7$FAD+4Mr?x4N`Pj3e!oDn3;#wyER?+H5r#l_bfxsr0bb%wP08fSnJ`^7kk5CuRs?31AuzRW-6wD=gx7xf-Hi0}eK6A~(wDI@|*U)rJm?Lx>+=`+4>pr^K*&gaptu=eKcUC2|7_9tE>QTAc4c9o+JhVd|oD924zam@Kxl6oAV*mDv7DG}OA45=p63owD;B&)05neqZ71r?rl*&RdR2<&xE<_HgB5y2jDfsctCCgGiZB=xA(vOiuAl9F#0D!y4B(2uV{Wnk6&LH={kA`(F(jX4{{+aX>+2mYIXVCXpn^U?@4cTq7AvrACzKNZ2bhvwz!k|A`S_>8yi}dO=#Q-3z*;rKcFOf{>NBJY4t$e0^9~2)ZHB`UtC90*7eA9Xgxlzd0iGJ)OVtvq1WiTXm?Dgy=mw0ceg0OOOGz1dU}O`9X<x28ra*gw_9=n_GpZIrngLaVh$>r=w(u@#6_#E$xN9AqC%az=xw?b~A8XM0g^~s<b@$$oM8shFGLnYJ<l1KRKYeaXOx`?n9@}Jn6(TnER2IZOCga`SCS|+4iF&G&*Xv{vwF~#+=-k)3EkSK30yQtu(WLoA<-b&%tx{u1#k0T#KPwhk4ZymBboP%FIj72O8jb`+}IHXVZ2EbbhO)-^^7fwkAI-?li$&d|aTMYk}lOQ6l#pNn;m&k8HHy=+;`o#9ygVcZw^>pk#>mwXwMbyKnmS^lt#ING@;?oNduJa?p252~m7R@Uz@+^8HGcH0o!T!bM)l+?&oE5Ia^@8N0z;TTz0heyH6^fd-~G`m@_QTMIW!q=Vry1N6NDIYLO=B;b7^bA&2_2-~O$9(cKr4f@z8R~BIYAc`0^E9VP9ap;8C{Dt%r#g<LaX4d_nqA6`pMp*7%ar02V;~~f9WPywyN-oIVGO9$e<H9lzax1Hs?zq)2e5y9n8dAQLY)^H5K+?KgaJvB-C1qsIVc9FDzOmU0LORIpBk=*;5O9V-Lvl6NvnSPd{DMYeaE*IXTIS1?B4v8nX|S^!2!2Qc7%Fh-E4dI36kJP&-UmT%*nE!vHS`@uIEVUJj@B-+iZg<u-YL?2Bq5EIou4Z>Srkv6?$m1Jm$C9lF$XlW*GDBmx)R)wjgs6{LMC!ECNZl6vFrc?y26nvR3pEPf0h*zm&3n=8Vb>)>Z(S<ynXm;yY`?hcNmofqn$!%HtH(X$3!_n_(ervfapFJ|8NBNQC+v=gx76kBi0u<TQOpwaV9-!aQW;fl|evtPN%BUQELbDw*e#QDym?pWtNH?Ec~m_4LP23%kqsVRjb|u8KF$HH=I{N&sQ9R!sZF7Hb-U8@6AFg!FfX}^T9BptY0}B2)6~9PooG&^-!fR0BE6>p`A<~TE5!hO@wPDK4AFq=Hxu<0w9M|;>8iQ)q1B_)Mp=X<S!U7W+hoe0*mc%P`FUi^2m1Ssj+oKVlrA@dX*+&=6R*&vtUj%%Yc4VaW2_2YimBv5rm5RT3Wc=(=~QJwDBf<AmM#BZ>S_DN(Ya5^{&2vM&(-$BZmnF64SIJTlhyz`3>X81si?Dq-~Kkflf@v96LXr6O$n!V)y$|qYfcHG%l>z-W5$a_Xr_io|q1o_&eii1dgf@dOeES44)h>Dd77_Rn6yG6_26B2B=X%t7c^Qkq6Z)v!e$uIh9IzstPK)9_P8eW_R>;dg1jMhw)s$-i4qEsl3dP8fR<bkBiRH@Gy~AYovEg{xfGlTt?=|CT3+>c1zxsp&?OMVbWWC^DKqu6}wTdCred9<3JM<kWPiIZwIx@gM(}_qorrhOOdMOz0;W_|4al3M`RuEnjSYh#%uq4eNgYq<Q_+d4<hZitXaG8>ZS;Q7r^M<|Jj*XGe;G<TQf7j8$BLnA|^?IdrM@$$I3cQf;>8Yd<TtI+&W4YYo-;e335;dg|jUs_1c)ii<x*I4dj3SyVtH+56A2*0c}3Mo9M@iVuB}$oeDHMjR8^-=7m8}1=c1!2JS*#MXe3yL+?(c$!TTszRlK`R^@#{F0Gb%2d^wtXCpiqtFvj<fS`Z`?-%j*!UkO>ZrX7piGX+(YhC+dJ@i=a!9!-YrL?kaeVz(gjG3|en%q6sF;qHLqb9d%Ke|pYjv~`MvSGP~lb`9a1$>JFdlZP$Z%3VS&(VUy!zj~0^87fcA1U~s{827V>IpS!-(5M#(?lq;SV&Qe#zvva#u}l*?f@NjqVTan*>Vt;GA2S>@FdJ>MV@6J<^0Nf*7zT6md`ig@j{V>>CIv!Xm(1su@aCUT|FrwFceOygX4H6_qUlyvrj4lwRTMoA)_lW_63N=M@F0#W^;vHY;p`4vqjelIR;!~j7J7GTp%#brn|XcO|wy9JXfhWRe6RF9Mg!#BC3o>l$~4neT<MfiI#6GVQiyBu_~6nm6H^IbQJ(`hwx<_7LVOM8Du7I;qK!sramTfM&pP)8F68qd__SV-6fW*kVlWXP&6qF3i<|JAKC}v(LNIpkgi@LsiHmigKQ>di>uMT3>!4^bZ}XuVBVDO26*NaXE?s!s!OsTPBdV-;G{xAa2e;Tm#M@Clf{^j1}WxqAQA)PV(g<Q>Mk-_o<vxwEP05HApA!2sxVKRt-!2M_)q|;8(}{1Yrq_1{7J1cTbus_SnA$+Q9@+pIfO-cXvrZDHTgbG0hF)|3z%df<0lX&qfYq(%NnCKdM{2v1u{g<HE*%E!ze({+(()V`yeSmq};HP5PwR0A~L!!tXcqGXEW0}%uf}-p>pmUOVkX+4rgASc}oE2u;+>nesLGUgr<?x^+CJK1HE~)!={-I0{ggBDaxg0%E2iYl;ERU<k4Nz*Nay5?+H60GSLVUp@?2<br3HZQ9TM)jHvS28@h<9WF2u_`I1KCeX~r`Tp;_=C=U*z`j!wtqPh?nkEp&8Ll==fRMmhMvMeyXjHnv)h$^GONqe{i;?!HzMepN@KP5A&1V}s`1@-Wd3!@7AQ&c<j7geF;p0%9{xv!>zSB#Li_C`7yx2I#&5T)0|KvUmwO{y^Un33#n-7AM5{6b_`F%z>@<PmAfXm6^QNy@8`qz37v1Sl#HPc#zic46EfmDUrlCxmIuNgIP!lxhz)DpHX$4~nD2@1edT?XKLJHUm*ay2vui3Ymb#z(IkTe31lBZl^7w!f{i?sIfH2P#1p71cW}VL7#T0&{V$XX}-SRK9*5#-QLPMp>{@*x=O&9peb+J3@Jg9p^h7bNpm;yIn7%YcXfN7SrAW2BH$SQHW^XE!u4edfW_KlBv8wMxa0?mPhwbyx%TG{ApDo|iw75MNXfQUD^Gwm*n|`CQ2dT05SGDjr!`rXl%PUB^Ff9k1(9d27h1^5rS1}yPDV~7h%V7Q8v7v7@@TR_dJ$w3zrdwQu|GFJ;l`+a!oThm2YXFw-Eoz=`&z$Nqo54TgPPT6*IJN^<#VV5&YE?l$)&vW{TN2?&!VW9R!v`_zmF50sK$o{K?^NsAbf<HdlZm?N+N|-Pok=SEJmc{8B>*LovP{PGQ<<2xIUE2Dv|;VhF_qiw?m_M4mWVN>Ys+4RK}SLlMu@!m4vaY&d0?)Jguf9pGnu;Xp*_TE-i2N^Jqv(9%3E@L|8nv|3#L#<!PQ7U<x@0y9_AP1g2`HhPblYM>(|oh@_m|p9yjSdnX%cpQ@?kp&`7WB}-9`6m&eFOHu{rT`@i=9@c%cT%WCP_a4)U+C>HyI-^4!=+g%bi|&+jEM{axR=HydVPtbgr(p!!#1_T?vK8fuauIqfl1o-psc}heVjIHIm0(O4Ql<b5?-&dggQjw#n^wvjDGhg?KakBuz`_+42)tZR>8AB4J1n#S-~U)OUcs$PN=gFk+`)#Swpfx7$s$3ALVVfZ0jY%I@ofR;^P$Uf*DuAuEGv?a<QROs6JhozAqps{nGA<oJEF_{yp$yzZ<zxbk=(kH7l&s)!j_SqZnq>9#T(y}K3YmAT15b}|A=H+(2}oK+7~MO?F=b|1r`w`cq>I=#dCp-J2zkpqil}~IvI$A^D?ceRG<Qzt~*bOc)(?CO`f|L%Q1;wXs;dziQZ4lvf&^_WtpU4Ue5D~b%7Xnm(+{VjU3KWR^&yRHDOeY#XNlESwLl9kvh8GmDcCPpJF_bcQAEY+d@)qIrMRWq=OLIi!hpL;m*8~(nsFo@mm0?*n(lY14}r6ox-O+h*!_D6X~+(Z!PStkSRs0%ICV9`6w2ern+al5|3S)f{?JG&Ec$3NWh=nh;O6$Z)~%c(A)l%9=JO7pH6&gxn)&=!b(e&9D~g`O200Geyzfd$eQp#kNGi*7SM(u^(B{`5*6uEmkorDil5akO8eySGf5?d)I{0I2;PytqC|<+NsOIs4FB@$tq%hxK*4~nzdlR_K;8+Yj=tmN@-rrF3z?q&Qq=39Ymk7J+Ze7xI}M<NriM|^8y@nK3L-D08~0THv$5>XNwgY@pQqJ0M;_D9O7QJb<YcKqkVePEeTNAggDaKBVDq3hdCD?H@?j^P8%`9-wq629L_oH^Np>CbPmLf*9lYCt6D3`uNYt}Z9;hby6z1x|!RLGGCNPq&?)_-OI&)wKKCk$3m!gttg`+u%>8MUHS$N2=W*5T9-;cLt-rk`WNdsI*6<a}_Ve4b|_xE)a4Jng6$ea~DoM<S8CkFGbSQQJqLn43{+8AU|&@on@!+zS#-r#|y-Pg}2_otv>zkQeG%2A9pZSfP#g?i99Z~=R0j3oa8m%yw&yglgx%p?*H&gd0*Xxn0A<WmsoiTkF4De-sIH%vsNKb2Mmqswi>7Y2h2Z^IsuwlaKrN*`RI8EyZu`%h2KjpQ!CS4|`Ur^NKS5(<pPQ=htno|ftA(=(21XcCD=pjYR59!+1kWpBQ45r;8hO)frdhUM9zQ6IR3V2DZ};XxLGPOaRbFgcVXG*hwp2<Q-=PkJ4SH~(cSa?B<$<K3?1sdbWi0Cgs$=&r(Orc}-6*JrYOi9rS;a+~Z0Lr{Swfx6^nUq+1n#?hSvL{?ijNX*Eo7}E*@QZ@|CLUiTc#g{z?H;z-kSVaaAB6g`12iWX&`llbpC&uMb?$BE30`D6ltgsz1YZBsl(x5$H=i+;s&!6iR%C)CU3s$$Y#&Y;in(t6AHTGlB|L+1mOzD;(wyL_a2G%KbU{T8rr*N(@#<At``|fx}3AIM{1W?k?Y*y<PKF_E=6ig+8Rt7&}@66U4ah}+$6uJ`_5gTaBNf6?&QAn{zr0vMcy-)T$h&amxo^#as-o1KH1F52Bz(5xl-;4^OjV-Pg{qAK3CYG#9OWd)0R7={_CG!Tf@}4neE4}U165E}9%q|7&Pb~oS$v9zVDzJYAP%Tqa90%)Q`bNB{wEgN)1fvMTLZ1%`IWQLfcG;V}qjUj3#j|WJykHzTvP;8(`qz${TV3vJBSCJE=||PHaZUH~wFcgzX0tV&@%E9mCshQVKR=Qr|KMXzx6*P27iuSa$UB)yip8F<Dp;^R{$`wti3FeC$QD>LH3pK&zJ`b<_gX35Lw#-&Jxn`8<&vz_CMg=iD?-_^Hel?IeiuC%2*e2P&^}>U2)S%?ukfPzp8bjYO?ce=EMC?lu6BG`_roVa#RBn!FWnQ5hm|(LBO{U;T{M^U{;|sy@R<*Kw=I6N&b>NM5qYk8D@$mG)$&+6S3erQCP|I|uEoT*BP%!z9E!BN>rt0{Xo0(boGZu)IPm6HT?{%YwHYCBjFY!Q<at5?%u%@Ofbrs241v{&w|fK_4jE9L@?YJ+4W?T>8mYJJ*ppP)S4z|hsHQ4~-N;8V6|F>wocJT<5kb5jbH?4*z<{fSNrEXIB(0IG)PIrujOcfqMav7d>pv5QHX8(ZbT)&sB3r|d-h+?Gmp(AJHoDdp7K4vO{RvY8X%89eJJE@(Zjpl38k$|l_QflaRFFBG`2%Wwozx=<;RJA$<2JI)=wnR{1z*UTsi8!&o+%#k<|h|PL1Mv)%XDZ21*RH}9F{E0-AzD+s$ylZ`XoNtk?G*c2F3>%XNuw&RO(*1R1Ee@3*075B@TY9w7xbeU(J>?dOo4XMLyG~#+){rGI`fQU&;E>WVCArl!p)o>3}m%22$s?fKRl2Jl(zJmPN@7>d>v`EoeS{zLZ<IIw@uQ83@%<g&IniOXBYrvEijewnX-l5XlPV<gEM7og?41JAO4`MUC(fenVKg<=@L<2~srxU8{ujrZ^*Zyhdu9Croiaz|_u!Sh0*d?cI<7VJ_)f+!E7oX*wMmTb<>^F0zMu3hbOt=}qhTlYUI>)N5<|U9$UC);7PqQ%j>Bu`M@cQq|%6C9W<2%O`nX@{{TI^iC5x{&3$c`HpV(m3p;PzTt1KaP&dImACfAkuieD<_nh6{80@`kSw29*HQ0w@mr|5F14s#QIgEet!Z8uw^;##exb_LeW`*(a$TVY>ukF5^)#}TZXv)fWGa{8+oPk6H$<l;<YtMXlSkb-O}wKJ^Zb#w`TAtY*{M?Tdemx!;62;!o{vHd3rDKSSN*Lm07YDLi`-e@;PaZX_nM|JI!l^Tk%*MXhXHe4Rtq@d($A{_`sM+g;2FQh24(9{{nj_6WvI<b{?&}YQ^!wSb$I^*GPosYOQLYfnSyGta8|nL7+_tw15V>)pRcm#F$H#uGbJ<HTUksH)c^+!E}4w|{<k4{K}jwwaSG!kl;<vyrtoWKa$*j`RRU1y>1SvtOogC<Ry!=5yRb2Si4fj+TzOtpe*S46TR_jg32aHqds!Ex{O67ujn#e|>PNINwxU^KU<#gg*t|it=)&|4-#a%!7`-J+wrrc4o8JXV!UE->$cm7ejko9^aa5zJs@U0dC~ACwZB+6s;nh->=APHTY}aK4g%D5}D;ZzfzmXuXqu7#j<jdUrDNtKMpBY<Y#v#<8>0TvxZfXQ2r_Hb)Ix^0T!>mYH{mT5&;x%d`Y*|${?TM0mP#%r2ANx*Ox)(v1{^x^-Kr>D^hx9k}dzM8+1+kQ}7glr~#J|sH+U)>{P<7*MmQdgwROt54J?N3+itl8>wIJpT_$zLRsiY?PO*!mrNY*CFL(b!szPCUoRvTEC;?qujAgT{C1~~UNJ10q<6l?yCPf%2cuxXESwa$LNqjQPR9Y{fo1U_<3a~(XlE_#pXkPzxv@bmwmYW*fwht;n+nBmerW8TdKFpQ&U#5ifE_#~qUV8>_0U+ztC*np6BviroOz@6{_0BtGl9)yNlOxxn)O}>N>KB*xZ^65F+LdC7}>A^SZ7M%L~S4So46bFD6hbHESSw?>?h;NGbDC)punFr^i>7J}m2lIy@JFEgoWIeF9ryTEgz82<>>)vj4P`H5|U?V||3jwctBCbB3E(j1VIuYzgT9|))LeM7v5p;;t!LIp@qZ?@^@(w5p5E!qXFu^{+miV5sk)kxAR%W1LqkF_)o0g8jcBW&v*8~dPBlhth0=8ykW>y$vR*iXK`2n!}S0{8V?Z;BI>5A+!U&-od)CeP+^Nico!=kwt?HqE*u?esb^~YG?@}E;1-Pe>Ub=w*ms<H3+U*rUzPh4m1iPC^ugMf*W&pY(?U>Ip`*$FaYYQd8uDK@f|>{R=b$dJL|x`MV14>H&s)5*2&6OV&m#6vEaVkpAVwsduuz}vdNfVQ~-qm0aQkZP8jIbM-$RZF=!COY&!S6wn~At0JB$_9DMvJ(1u1~LuMyiI-kcKrqK7nP5Z)=L<2dz-)LMLTGqTgXXW%$i0ko+`)5gNyW%_0x`*?hXj+h`5N6s0twS-<C6<&j*|Cr6OA}`8imE;Aj3t9cO=}d&XdITtk(MmK?slOWy4%lbC33x*O7d^pPKe7A-<4-)IZESO^R<he#T}Iwo1*(Ig)od}_c@i7dVqw*$C`M}Y$t-8aUjPgbAlmC5liLq6El$^Jp7rO~|jwfXq=jq=98m~eriz5`l@2%ER=(v<hs9wC4mloxNM+1;2L0(&!VS)o$n`RJivMLpGiH%O8POL#gd7oFKXNCdc4S!J9CO%ya9p#DP1Y#Z+1v!YnYG+Mv%fw&L&lDuG+;IMXFx6P9kRTXjrf5<E)3aHQ$IR^V;Gg^EIaFZBa!6}!pXas(15?~~fl!*yE1`|D!Y+*7FiN-OWgF>ojqxGPGw7Q-Bfj(EB6SfNCTrb%@*=&SUHr)35?diCEGPlD=7+hWI*B*2R3c1X0<#_F(v3iEQ#y!)gA;qJ^e#uNsJQtise33GOs?gSTk}Df;S>tN^#pLymi~-Pd=T0}`HnjF%bbLY->^mu2xl6E_QVnGpD?S!m9L(uVA6IdrROd<3`#CcJ<bokbnfQQW&a;OF;p`YVK0B1-+e%&Y53zn>Gax8MQWxp>i5YXqt>WmwgDi}-R~+=7Gt@!06RjtZF(D2rCv;%Z--iXJZ$|~0&%b)(0KgQK3pH*CunS|h6)f2EXSom!P=;s<IZs*lP4zR;U}H1WmNAKOV=fL<QPixK)Hk1sI!7{dUScAe<OVLBgJo%F=-J~w2I)iiLLhAATtcqq+m$nemm{`<Uz~!Ks@X`WI5gcQEjrhkx&jCFraM0923R2jc_)G#%T;)-Y0AM_>tzo1BbdJWl!=EtB_6r1wZ|^3L+c|4Jr9$Fry-`;p<5p)UH%-tV)3m_H{!p(IG^;S-QLVlf6v(h2xIW1yGo#yEO2(PEzMyLlwa~j2VOuqE{T(CahhdN&&)6Da-_5Hsge&+>Wk=NQMLe_tgX2S%3LDJWO?S<#IChgKJ%RHwYGvJ4-6>3Q{?4>i6&ODqtd)dC!-zN=GX3F3_pb9l0Bzxxg77E%cSg$I+CC4@`f>qFs*9Ubjr@d`9{%t%imN-^T|ZcZL$915F(xTfd<gsZebJnT9~F>rDb@}E$1}?T8+V<Au#$^X!PWU>rL1I&Z5EMk>@AT#SYL6C4u^mnR8KQw)s?#64C+w%^TjGv6{=Q)ycZdY*XN7%N?j@NzS15wCBqMglw5|?s7M9rZ?n*$~Lz!7cuDis7IXfxyag}C^$cS*LU1P6ZCsH-0V<lPsVA5VlM7JbSt<{P?V?zh~({mJyn27(N_Z_8{kto)JIRUChTZ*5-*QokOJS=1PUD>X$Y5WorlUd<6y!$((X{kS#d6txjFFglb8DoJ=zCjKaskV@-z?ridj>P2_ejU*s0Z)HzZAY_Bm@r<ytJXLH{=0!)GSD?5G2df7T38ly6qY9qQrW1d{QL>I5dmvBpRe#1xqfnSqwjFImye2{e$}!5ZEN@IXs!%|3qfSlrK2w5M`I%pFU*;!w8?ZBGDkpUhBc_7z{^dOdfZ-FN0rx5vvqI#b~T1<243v_*Q^o1N{YysHj2CxynQ7OJ@<FuR6^X@0GMS!OoHi{0ZZ+l(n+OF_j^fEZ~H2Ka`IkSCGcL-_`{uBtzq*p%jNI6v0)PiL}q)u-W_tEJyu5C~eexOd&MbxQu!kDRy&GYw2niG8DIevSg^An9~LkD-#?yZ&lK7~i<Un>BdnRn_S~&$E(Ifuet`@xkd=2*jz<5jh}(+nWuXb+MmI<8kPc@*t0+gTg)Qrh;do5#5eL(2WbuqwF9csCYQKW~=8e;^lM4DGk|{0mx>N)V+HjmS;0P0w7|L+Z~Qgj++IdF1}nn3g}O}8V}Clb!4^nQs)ve?Iw}`<zlT>(3S075t$51QevIT-E*cmTVIfCeC$Lbms%D&!qWR9RBbUZ81F7Z?m|Ga9hhvTWRfj%C@9AW!(vBZQdIt%XA$m?mCzq%(+V9Q&guIKq}dyRm=v3B(XjbW!m!_H%Qp(?uW_XOXPB@JbpS;nL_HP*D5n$O?VdcCB1rFYG9grx<+Ev=-yL6-S-khtwK4Ga6a`4&0Ts4&WRnyQ)QVOI978dpfPhgCn3V~HpM%>TJ9ZWaRHa5qCNkk571F?n74>?k&rGSO$pq4ZfC12`5N}z7Yu$cR6D+;7zx~1^niU#^f^Fzf2SXCy?xf(<5PwO)KrCzlH};&CfU=6}Rb-MrqII!mTlyk;g{K8T8jhMQ0^IKaH%(O1KWfw1qV0p`zH<2T1oi4%Fc8TYa;PW5K>;va-N10ecyq$;+HmC!t9A~<A4R!snW{vu8!+w232Q|01)-@?hIV|^Gz&g9`}VJj9!8i;6hTWdEFchI#Af}PUp*}~%GZ);jF+AxlNpP>$<NsZ+bLl=PKU^hH&GLJBkDne18tJDfPxi-$)_I7U%JBKf{b4c5-RbJF6W*FIVJR4!Wei~o#0Q+Eq=$F<h&$WIK<JR*Nt$EcR+r<m7d&IP%zA=kQuN;UFzR{6R0l<N!pRv>G8V{6kaV5CQ)b@0L!H~f8d57vBngO<e2JI$_#>;mM(92D8W%(EGgc1J3&3(otxn*@l>0R#qDYcNYyVeWpj+5P*vfG_)5ZUAyrttt|SZ3Ch=W*zW;p;J0l-Sf<rXqEyts1*dDOMvQAqnRfvv}Wvj%%hF<FQR+iiS;;KM^bR#<pVTD5?Q|`$~->e(yMlxCCA=(3~n1%u56dYFJ9c@YpsF5QiOT%t^2xI=-5%?<MK82d*aq(L5NW|Vk<6TXq64BO^kWa})S^bCt41B^5<iMT{L6Kg&Bb9jWd#Ze?0zn)IcOUmEhO3f^bAP3VbCIbJxL@k73C>0AO){+Vj$3;~L?E}8m~xT}4r@_y&P%9*nAM<!G}yT#%*Kq!CzmtUyGZs{!aU~tbwBX!2%*Vb)Ora=5TORHtB?0Mtlk|+p8<B9=AT|!9VUv+Ujmgv-aJLY!n6^#pX5GQxKWR4Y2`q*-xdVYSp#O9ME!Uh8fWbewvszVYanFq-EdwTnTZCo^M`E6WfxDG4JgyHB70-+2YImp#y&=ZB)hDW*fHMCQx;=r)4rpaxAV3r@GJz8P|^t~7WQI~5<H>deFkkHJP$`csmNS+=dIi<*yd0HHZ5xr1;URYdZRzK)KgQ2Hb!$e*MQ9m%soc_uSa;i#X9T&lxJ~@D9;g-{ytY}Q)yaa6w7n!+HwRm?6X2sSPtkYp|BM82HUG^bMPo@!r?1lk%JP6wCa*=5sSe%apK1g;<E+k&PZZ#U)toOe$2;qxtko@1Hn>?U!WvS>B6NQo^Hapw3HZv2OcK;zd-$+<0uwywmuVdt@!OIt(a?XvjO~(X%)cOF2?!o{B7ioRRlosp25N6Yn9@#J<)2C{=<v{mO6iTxk=NwP*$E?v=itchJ?*h8J_+}4!jxCeugt5CSS9<4s#Via2NTd0A3I~l(ZbpV?f4Y5PIDn3o&>8*AP7*U>|@BEnev+$dsR3<X?#B;^=@Aygx{vd-H_~JYe{fGl4Q=yL1}AA}05P(v`1)^~~wGAfGR|C2An8!RjJ{hjoLag-DvZG!D%k>d(M37-C0z0aVLI98yS0^`5Aj36(Yy@)F9f8w{9#$$v*4Akk(pi3_@k>?%&9Z9Q8Bx%K5WRyL8Z2VruhiXEx62nSY`8m1ZJt$6)HueZ#6FSWPVr{ai<^2H6mHgmjdsQT|UN{~geM)&0`4FDOkyhVyhr}_gcem0g<J@ji4$N2lXRlYo$eSM0#d~#81CXEwY7uf4p)`R?5m{eWLcwsV;2*Tzj$C@oe@x+mF%D<Ng)O3P_OES-rVW$S+Pb?nm_%SfayjBhIv6yOp9MtJk0M8XhT*4Uc*2R?{pvy23_kFM#88lZZOjJw^7>VMpqo9UpLLHDI%3h^UtqLT!^mm%Gza;@FQT@OqSrj=Io!A^bidStHRFqM6fFwPNW1GAA?*x#n9qius{#*`iu!ocyP}f!|O+6iXr#!%y`NlFERVpIQmhOio@GcWe_l4m=+%*>8JtiAv6%aajz!{n7@06q`yL8K^O&&XVwH}Rn)4qXg#BBHYW0%1agl6qfe0(yvYRm$bR?GEtlibci9ah8A%Cd;az^+g9*srhNgqHPqniC&65q3YqI;8z#{x<YjZdD;d0xvPwzJ<pSP_Vj@9xl7F@_-~tNYwxh;UI?>Q98sBWouVpU>^{*T0_vgxY>nHh*6OUH;?cN>nMu&LxL^M>Su^O*MB`mk-;g1nyTf68tf}QIOH0AiU8xLgJp*S#mOl;=6b3H4t}_V=Ig1mh=*5fAlOr#h>q1ub9hRAxov8c0sI6V^ZDU-D7r9GL6@&Yt6SAPi%YX;YqMc04N^}Pm4D*cRHref(HnkuVWm<r^G?^N%fh7GL`=H<h=YB1SP2VOaMYB7yyO?k*$L@+XQ6gLhcg3k?GVg&hNB{kC6TNHmcE;Cq#>3K!7qK;rIYUo+Z=^Kg1N|MuBMEuFyYjai<DFuc9~$fbJl<UMC$Weom|dwFi~ha#XC)2YzQk_*kD#Pc7B-29eh*QXf^uSG*hffo$Ylk|BEk$Hz{JM-ie_)N=+BHO~5?de{B3l`{OaE0~y>5mB9<zt_~T3n0~?{-%>hvUM>oLO!YF+ls|6rV#L5eO-uy82}qi73I4abK0-Wrr#fgsUivPa3)4oAw8h?ZFM6gI&sPXp_|IcbsbBKsJOX6~RBJC*=1f$kiBD-hv=;4*T@^+S{6xLr!*a(Ee4H`V3$}97`eemd$`2K$Gz6<PFMAz}_D2RmQCobN@e(xaV6+xU6OqOeLC29(&m2!0A93!|HuF57-g97sOZ3SFQeyRABwVeaTxVeMu<Tpsc5j#oXtU8iy%;-fS|B)Ba#l@yi$%|i#i$6IwP`*cYiIk}e&Hj2XZ`{a4J)3>jfO<H*=1rI!mN)-^NCRJlWf2^9xPsJjOE?8<>YoGa}_92DivnZ)X+hfv~Fu=nLVNqE7v*b;HE8lNI1JYbn9iLYU34FG;_?8aBDY-co3D0@l~347@5S|t5oX`sNX9cz1DW13d9|X8X5YmJ)6DGD&}2oIssfkeNVO8Ri;wkyuJU)3K2=E?roKd>}mo7WL1=4YbdZ~ewb~<T9yj)TqzRDqzHO}lR-tlxhCgm{muontGP(W0K?JnRpis(I1Dg%W=aJ{r?N7yHlSw8Ni(zJ<7i3jby=>Y2h);Z>>4&2$hqGZIpNgD7tNsDx5znH>0`hLfI2#iOmaXq{&AINqc8K+ZkVePey-x&dp9m=%oBjy3#Vag)G-9nG5E8Q-}~GG<C2@g)(uKOLC%hmkq4b*Nd;Tzb}L>(hA@GPf-5X6N#{<o4LQn)S=v!)Du)VeloC#PeB^7r;oe{j!Lzt;t@&X8xCcVNh2^8qukJNn=vIznr8#&kzVqR88pW9*4}sA%803+kKwHHYKf~6NhLJlvHp!@a4t7-<<vD6^q_LIKm<%CS+&y|k>nhI|(9T0tY%iRg>^1|eQ^mCkAcQsi!ltjT-d~>KrG|TxQRyByv@}5s)GG}ldAs=5Brj%S(LHSv!(x?K=Rm%|qwL8JpbH*x{3*+~VoJR(GvFs}_T20QPz#j($}csXF$nnz{fNfON&S$J_{hbDgiccUK1j^w+I-jK)|PFo4^&-(y@Wi~4v;`^_=INu)XG@MFp<o=zKT@;R?ZJPHw=KHc!vOd7OP7XbGf|^B1I--M`?2tP)dXqcYh$D4|MY?erA{G%=BmQr@7E)WS;OrIsJ@Rz}3-vUex-toeZI9o@MxS`j1!n<fa6tUnXqPrTef2A%5hoBq{@KryQFRx}2AdUG<j)t#m+hHU$*gAGF?ZfZ@4r;0W@<-pMQ=#=#B!tR(L)v|@aaR<+|Q>dV^no}xDQC{P-QSm)GF^++rpfAJuF!H4l1m#bsdK*tqLj{+I99DwypSLDcc|77t<=8dxwpVo~NV&I!qf^|Y~<z$DE41l@)vZ@Vtni7HyAD`!sZ7Q8SHj}<38jXU>vg2G*{)Baq^m$2&M`}u$t$^bnIhb?_5&l5{J7>m|(3v^?9SuS-Ai+{-4u$T93016lYey{IdejDlnK+3eQgY)$lIlhbc3tYR^!sHButyrz*XZmd2`wPia8Vhc`J&f}y`XBR6wniqw<MtD({`EJP2a>vRdq$=#anCfA+se=+?!D$@p6@TKp>t=h;vhrjv81&Fh#*qdjEdIDR*^h{fBlnQ1dBTjIuvPfMY1w7Cr9$Ba-kwzC>_Lt72wucbbUL5Ogp9D1JmK<bX~@SsZy3PFEAm=*+sb3T~T@E;9Kn*Hx}3sMwXU(95-C%W`;xR~D1#LuHLjLO_~O=(k#W2C?QH-H`#o1GbIwIZ5x=x>8Z>cG6_mu5^Zy1K&kiduOHXpFpE|w;h`bHkSfMDbVERKEcXmTGS@9;A2Bw{~mfFID_3>8ig6A_l%SvhVcFhXG26|AIsu^vJmdlkYNMOpxAImjWMCovV-h>`~w6O)9t7<Lx>!JJC+m?)#1c)aKvV^b<Q+bMKKU8WN*fj5>znS%#H}bN%G0t4A6Q(RX5pzgGGJ~YC;`L_k)cc5gwIVF!eQdB9Cq-GWLvGahM<jRdiCd{=rw79xbBXcmcTIf)Ag$Uzt()cj;)<Mjoa4VGzFu5ZypWsAt$)q63oM%Fc;9KR0wnaWES-Y-09dCX4rBJ`Nltaph)?rCN_J{abLgKu=ER(4c8fr#atp=AQ1&N=!K@?i{BgUlQ214pO4lnXs+{?=RvraeZ?1gxoVRwZpNxo{0#fm|W!I&l?hSzf<KD%evG%;I^1lx$+>9tjh|Jj5F<h3v(6eUS^`;Y>HTNPtCqHz!UV&pZUCdXsD_8r@8sWo=)4)?fzzxv?+G08BnLnvwkXs9>>4%bv}nSJDp8)3&#m2hwVhyG3}mI+MQ1Zt5Q9UinMK>1gtCq!qX#cRyDkfmV<w;fpD)oCRjptgr!ayr#p&({_NwrqulkF-N72G#}B~!amly4$@Pn4lOmnQCHN$K7>#5y!J0o>vCzn%8i=V~2P^Bf_4QNhAxYcveU&L^oAz;mY(QuNgGYp1d*V8@MWB`2!ny=JVAhG&SZ9_bJuYitmhAu7d+;ZC@#;skk!%SK-HJ0=NamZn{5ABX<(~+#!^nb7YBcE3{)>3#9O2;4#*2-aVwnfl>_1yS5>b<_k(dDzX6+iiihp&;43sjtD8UBBX_Ydsn$cb+m*javr(9zroN*d5%r0GcDFZVwGBalCaym_!j!|tL!vt}@2&7-e&uRW~twK{Rb3aAzga|%!R`U&q%zSrKCo}_f*y8gno*d!5(IfU>iO2ob+TpNBtP$G89=J%Tkj+<SU}jl<YcqIMRbUeo!+I@!&eytXD}||)QWhbt)ja+0D=$H3#^LbyY1#(j+~cvSB4ha60zb<9wXQto+X;V5^TsaFQdgs2WeYWL(nLbaEko_GBYvOabU4WA&<PFeWVeV)483p&GtvHaTXSGtPOV$AdpMDmldY@uO3pyr#E{+`6Y{MrsAvqtU?QuyvX?zH%1Pak*cU){)m#6)msdEzH~BtWl&gXwu66Y>#FEL*?Jf=Ea)R6&2jd~L3CarLjD@x&85cND7z2m9w@GAqhVRr}W6VQ7fC0!ckb`^A<u;>axUS^U7T7te<QUP8UR#0oRqK>0#m*{Y@v49&tba&~tFcYzjpJctTXkU%F%XkOt}8BCB?YwG-b^nSyi2dy67z{^HhMSJou{Lo=<T8>>PxL4tcn&qh-Ce*>lSNOfp8QNR4MSGu(*i=*kma&o7Wf75+VKqZ&_W6(!hFU7JzHvPjA+K*NNvxuG{`+2#w*yQ=>81xzR)fM{Gb6q$}lbW+2celEd!IJxI+&ZWV&@1#rCYY-=nH;Tq7{xy(rMJPefrpEVO%#ZsZ3semJ5Q@cY8G0fnpZYd=7{v1_ZG$IxK0!p(+7bXgq5o2RA_mUPgTRYF2u^R{krv`x4CgOSFT~EcV_$ZBQSHW+%Yf03xZiZ>}re6)$?3#zx-~>azc&wJAVN;q1tz#P>le@H2hmFGG?<c+eqrvZ@W;<D|#{c$stB&&P&_j?aq5sZ1yEhYg(WSdYQ!KNqa$txRE$yLl&uMM`sz4bNLVsSfCx8wR6|^Y=wZ|PaF-*CfqAaANWxD(~s_+j<<Iv8E;lo2+m7g1#6Ee_SQ524`M%pwJ(UJ{rbJkei*6HkKJhKTY2uSHLPT$}6GxMbthgSx(Gcs1tvsLan5&$z7!`<p*6xuzAX~ba`#6M%`7~s+J2=K5QV_KZdd0(yJU%Qz6Pga-OLOE4#+}$9N?h#+fM%R)d%{g1lWRX3Yp6i6SLm)EgG3TI9*pQ`}!*A8jB+QH%>Zm1-!Ucj4VkY6Nw#0N#u?ERhBX6`qYCec)F!~y}(_!fRof-iOddrxHg2KZD!Mp_z!5tIY5groR<Epx$*QC{6aLM!Az+v!xHM{C}ZYawdlZJ>8Ar|$jCuX*EE3t~+X|n5cM<>4_?b7~eOErpkV28brW4kvu*TIA{FN-nbW&gMVe$^qo8C88a+mz3cW5tztFD~==gW**-`bH>vMW785!DM<N8%G3?T~(d0eFL!Ex}*N71)^8F8h43#l`}o$7$D6&@{t38nAsh^@|%D)pYv^x|ElV(T>k|EN?92d79H>T3OYd-mw@C!4_Vh?PN}r>wa#H><Jref($r}<y#UDsAwJU0G5^f!ULgiX(1;PKv9!$7r{6qP)dw}(*Zy8M+en;#B%6WOg|E;@V;M^#IFZ{L)f8aBhPZ1U0u0fOa#j)1YV4mZL0f8V7d5zv07Ve$2@*}TkRUp-=+xdMtWIdfE;;~790{^5PqikLS4DbYw_}pP-ER6$n3N8mU&&gY)7@sTT)^@bM-aB!3e!O=x90CsUNW=&9E1@POst}oZD+xCVg7xZb}#d+n|&qB1yNQ5l-|I*w0pdC(+C6T>;M#QJF_E~Z9{1utQ^18y=PEx8jTm3G}Mi0i3ULEdyJi$zmQi0uA<If#d|Ty7#yRnwLg1fWTUkL;GcJaknttMuHH>hE5GlMwOgHe&=or)FswM@UXzjW!){vDv=}U=5qilGkvwlOrjLzC!tJw4iZRr{{^8XS-$n|s3^4K}cZ&ukp-{*RkNluL?rydF2>!Yhajfy+(}5Nz=DMfD5&okiS3+M65MVP(%}p06h~lbzQfk=S54t3F?n!vc`8e96wv*2=!(In%<ii$o81HvnQhLw;>a1hS<%i-?)=H<0wA0_ThG$d<mm|LH-NfX64-dtg7}uZTA*%*3Bq&x?4caI4m3t4{WZy)#PPfUFt8)zfzMAky;T~73s7hN#FzDdB75Hfa)2GVg%0#Tk$hi<Z<8qP1XagAMNd+x2mgziF-E#!GNcz>zl<(tl?Au|cSw@eAy(uxQ&@p?+1X1@vuwx`-&W`sQ$wq+6X{ln#8I2``=VI#U9KY^5I&#^v2E<J(#Cw5omLQ#>{!vTez>J~I{#xWIL|X>CNnf)xTK(zaCS|!DMV9Gy^r!V|<JF|>?VcEgbjQr>74K{ks^P}`r##^oEwd|2vam-Os_u&+-bEWGzk~vYm2GMm(NW{l0|^kX2DjgXBrC%lSPwad#*F%Mw0|h^aQVU?fXoghL$emjjiv8t@@&=b#S1KX_)Zym54LOCiJ;k3Uh@P$F$D5V3sQUrK`!3<#E(B<Q<KJU=}5&cm~Z!xk+}jeuZ{^R12M<i(<_W-kee)vgj8Sc^ofR<Db*7d!6iIPE`GLU%(jpd%qt<HDIZAWmA7n5QQ?CT3waVmVL>D{7!XnRF`4o=cB2e{;V2xGb1&&tKku_!$ry|Jg^|sAUGX$cn>6tTUwrZ5KDP5zFoax4c$M&bv#g)STa`7c)1k^{Gsyn%>EZYod()$P*vQZ)DSyzFzu0Jpd@<5NcL-mc!v^kS{8*HZNS3hY`Xr%V^??~Yk*4$p%^0y{#Jp-!7e*j{@PFG+92{oX=rduO&n(NF3!<C_!AJAPT}P$8)0mkr0U+%S(z0!C&NbQQNBH?+d}mWaMclPP=FW{5>>;s1rXlG3=m*`8a8&P_1n<nA1Wzg1afSW`{mA*V>W3<ReIVC?0M4|LH}wGr1h>r`$ULw((T>))k;Fs)-Wnu>*KT)0a_#*j;LQt-UsC(2g1HVB2w{!2pv_28=Ow~>r#aTA2@17;5RswYx6bK*;RbAwNGi`tcDmF0^6FnXSS)qR-Tt$<BP%@QI^NKvhX#@1&S*_V8sXO7YGi&4gro}t!+yFn7M{rF6ZoBf0=et3H|KO0D1)r=G#7B>(s<OIs|kz>@Q4gll)C)T$y2IIDyTOE<3lk4auX&!x|ijHW8typ#8=~?LXVxu1n_EK^gHgDwn>k%)vb|S5u-Agv3hrq7cd%EqnumE`!@RJHeoD02}>FzFeXjjtc6!e&x;;D{7@SSHw<IQ#;reP$+Xx2AyD7fNqM?SH9&xWH~_IQ4<~d6uUlMQk;!rhbKJs{!R$9Hjp{vHFr>tf!58z-KX!%FZVuZoyu~`FBHSi~NdA)wZdu=X!vLeKb8XK@@lL$r%T7K<oZ^~ANZ_kVm&_oo#+2{~)S`OrI!K>WR3M8s7LK_b;$(E*Ou#fKzi4DP5kNELZWbv9hTUl~mlWjY-Rc<>VxhG?<zz|4EX?6f*3A!>|J5cRCxs0lL*0d<j3pqF_<8)=CLapo4$fswa)1W9n^LB;e|qp%jxzPde?{Bfzaav2id+!>2cm}Tho0vt_5m+kTJn=B+%V^gw+R?dJBzTDHS{Uczk){fvAV-`88CzYDdx#5u^-HO!%D)I>ImEh1DY4@%1eQQkd#A0KURw87I4w<^d9;vGC}|6_h1H0_Y2S1SFPZ+N1-M-8hZw8A=LFBoxxnesD681l}OiLpxC+9%NNG5!4-zMwDQR!G#Pn0|0|}M`8tTPqaxX902`x<#)vF4P#8PJV*BEx_>Qr#_-M%25M(**@+=z8%uj+`i)HJ8pyPNCKbGUd8g;O1xdGj3C}7!^co5l9nw?sB!GUbQBGIt;rMvQkPO~+!>Vj{rEBmtz-JLi-hCymli5BW(wssgadhuZ8unsP=(pYNx3A}5v)%V3vv4!kLt&G1Qww{OH9Ti9#=|X(4{y<<Hd-Beh4(iirMT|`muo}mz8kJf-0%5{v4%4v41|IbA{BICN8G+{Kyg>|%MN%HLh%QkfB60j&$H<aKJe%*NeFRhkEXA=7{Z*uT(f-M)DkTvEv)gUqKp`-@#Sg?}+nS!M682el4e}S*#ml(boMiH7jcU{3N-!R&#8$DQatw3Qu~P#YRf;<{-x%DEIK#F%iD|<nqbtfz2{2`IfJ$AN_9|SX?}z;_bA+gkFBbvKa;y!!iQZMg7PTz?SB^pFX{o`oV!SuQ2&QbLdf4L3lOhxiI@eB|E@VS|0Bj}De`XHCqkEb|-hOL`U@k7tpkCQT03sCK(Fd{xk}I}uN~hvlvm{da-98zrv-=%OUVsEG8{)d2&sG_kBq?AIRPcPne_4gWsaOy!C1K*=7;lHQ&yZ+YMoY=C%pYq7!;_LJlV3DP>G@+pVb{=1&Cn!+j1cAV*&*cONqJF~JP>iQ%~%Xmc%}U84M>7=qc|-V3em%h_Z)<&mfDBrV`f3I(UL%pU=xXrKUR}sR=qhPo#706)rj**5y^?6gv&C*krfwqKw8)|4O(cHF`Uq>2U~b!lR<S%8N(m~P{oRc!CAL?yf8BB*ruug6bLB9jk-104&phIgmuh;eC0Japy#XV8NsK8)Yf%P5WW&FRG%o5go?^a4y^LuQr0n6Q2f4!AeO&L&7Q%}OqO+@G|JE+j?!}N#YHPtw5F{PCQm6q&(hzFX8@OlcxC-bHulCQ$WHivXsGXXx>hOGzjIB?Y06|yCt<QT6{{O2zAzEI%b<2O5qZVqBkZHm8|C3OSM@FvlbDI)NOR104BU^B8!rWF6xg_H6B#Vu-`q1y5r&g&48;WP*9Y(u$Pi#gBsevI8rmnQ?lGqrFr_JE#EKi72pysGc!Apk{ss9dB0l0seuRPYqzlUm<eVPie8Pb#g!hsliD*ZxH_uN+)s|LH&|Rmyj(Ec4Nx9iJ%%GcHr^Bcm(k3TlEqNvT$V_&b&Iy#&rvZI5OAEs1`<@uppQ};`BEDkpAy>FgSX#9e5Yw`AeUPdm!U-B8s;}&-{q+7v4Pw3AN-cjHo(@`_jrLk8sDS@jXqznV7Ugj;1Hqatyg@AC4pE2P;6A~5z56d3yZb`4#;g~^JVUn@S6$oZr=4>T7jCtse659LG8E8VEzFuU+a$$J(DhUjs-sfW8%g`c&)EqeMnbO6#>y3R0~K|LJO(x&G{6}18Z{OXNP-s#iG6awF?5@k+{pkmp_yl@1d$H)K2yj`(WCz3CS|TZ3`oh;qUh-%m3eoFB80;abH1WsrRBi@HBhhGV5DO`8LXgc;C*rnWq_SXHlwA+z@_-PB)gHYXCSaJHy)1OBgiT}F|LJp4r55ol00&y6r)R7?C7S=LgS@|16!}N4y)5b4j2g^^Q~hkN&2QTUJDn+kQsJ5t0WME5i_%fsr<8#^`c3q6GlNofiM$T1aLi;3fZb1(<NIeE+A!9l_2$tvpm~w#!%2h!eKc5nrlJ?9BpRhAt;FK<;q~i0}0#j2FndU=7xp7<A#F3L94*~it1Sh0*g~WxIXHYMO|%r8R)Wu16>wxzcLGy59a;E!5-(JAamd&6zb+s7{)O1<1Dn9w{y;9>2pt!(O~9VgTUZWLn{w0gkZmQMsy7^=-@5OY;!4I3jqai>!RWwM;i5<d&2`5U^|qxMc;sAs9|lrpH%(2$_!B&<Aw-8U|!?TwIzDq-%^0nffzaDWQ!7B=6a(F-^a1}Kfi(&M{Lrfs0CHi10s=OdL@$|9mA+v91>w-bPMD9I_OnKte4#cqS<{|sH&N<9?}M0uCs0FK~X?&XV3o*Ne%NT@QoOx0+51ymijedE4);_iQG4FIb08_bR*)I8^8uDX|~nWF7Dc03N>$Fb=D{woc5(EKs}-pe9Ag>0*2Myl(f2tGW?W5ZXwl$rYcR0m3G(De^MR1l>jO|v`Gbj0f@MiDNJ;ZAyP1n^;1|;D`cr?{LM@N=wbjiVmp%N&jqGPUz+c)#=iVMiNb`la};@c`^=|Nnqjq>r*57DVK1z0xv>oSMVhWKmq${;SE8Snog}EaQ{e-T;=o@Y8~eN3(YDFQ&_NVU?7greWCUQ<04=*ik{`7Ry_aN3+lW-}72;;w7*|W{%5R%_25FBUi^zN1JlttUg@&2L6dASKUDL75WnDu!BA9_KwX46^Nl=}C7OfU*@PkS+;EkNF)ONoDbl}#2kJ=tStmy|9ATfx3>ROqN_y{X*nFC&CleYlO=n~_$-Oh!qv^B&p`Wp5xKF_;!xtTiwriL93T^C5nyz+`y0oWSpA|(<%UT-lLORVJ^!%8b}wkenG`~){iR>+nQfeWi5VN;iZLyr#X&QyyQO)$`Q;6$PC38iw~F|1!S^V82$fkHR-y<}B=(Px;3)&}GBsCd?dtUnUI`}XX?WV#Lh^R`%4(6NarjCkf6c&QVS@PBtStxLN~0|pjMwG_@v@H|4ar>qOWf?=jex?M!@xVRq-d^j9w`Wrxgm^!YD@pwx;Vweu}v5M$B|7ZUx#I$P!oP_JPchIwt+|VaN=n6cKuxM4vu6E?)AyFFSvFOCqfluGS&T!PGu?H)F1}L*ZRM;KDxi(b(%WFA7)b+sxT+z$9Dq!l7(u-RO0q|82epp6B{Nqr<_1wx0E}$r_UEJ^z>lApK8zw}rSGr&ywcdwnPyh1z$=%BYoIH9MF1vroa==fo#BOvw3r<<E|Mw2SL>qQ$8pzQh!9b3Fd9j!}VSkAUNf(8#Ma0$05Zo<1Ph{QdECrjZEW#Rg<(-g33ZF{dr|fYk06=kTn_u4Cehn}H*%c+@WP+k;3QyQOpKP8T?Hc4QS?Nf^XQ^Up-6hgZlUygXnvkd#r#6VimhLaCzkOy89mD2kLhA$-DVm=nvjxx|mmr-5_ydFL++=I(cz<DZtqrU5c;s6@^g6O&wqWY*Q4tohn#K|})aAcbDk;TXdxkip@_P~=#sGjDOd0mKiIbY#l+hsFTrP?$P8?ZKQ;3v#0m0!Obpk5?o|QFpm63Ux8VPz6-7918=vAs?>zz6SvXlBgP=;)!7cb|q+KP|p79OCF4}&*Wa`?<**qiLJjq&m}l=jWlUG--?1}&Rx?(m_{wcE*z!4l+%X)-W~dN)-deRiL<cHmE9{q~h?hwYMKru`3xaC&es?dEc<I;L$>=|Cc(N`v0hfN?y&RS<Xr;;UEJPUBJ*tqneF&c9h#Dey;VUtJuWc3!M`6jv@&m(}bzjJ=+`#AJIn-e4kWOY%%2ter|iwE43%U?2oBy}$|D$zKR3(>idhrz7);<&yWLW6lxe98u8o2gtJRoRqD2^|wocu4^^UhlX2E44msfT9E(EPjmZEYHi`;y}IB)NxmCMF{_6~H6p=aMws4ZVvtxY$$`(UpcL-}lx6D#y{i!sZY1Bpb0CJ?Ja#oYrN}#Hpo#aqE&z<my^(q<@YWXg*{$}**f6h@9ag7Nc;v7c@JyLHn-P9lLb8~f0o{LxRmnQ7E+IFy1s0G>U}`NfA+(et_v<82_34a{J{<-P&wc(wK1k(|+^T9T4<t09#QOV_Q{y`vq=6-A^mav^#}EU49G+P&QVpp1*XS>4LO6ee2$Tj^IiuB(&Krwr?|MM!X+*cyA59jLM$HZ|dT3G;Dd?98ZZ6cPKC7Uh@9F6rzPLwc&2o8Fxpr8{lM@&l0oE7GpWQEzbumB=zP8}1h>_j<&C9dC!JkmY>Sb^Z8gMj8Uws=NBDzV)o<>|Mo^|WzamSe2w7k~M!qqx`D{YfZ03zkbWds_a)(|p99??K*5<{I4bU2`c`AY+gBD_^3pE=>5^aN)>BI@2@kwU)Lj)c%Psy7;D=#FKQk|g8(aB0n8>-re}+G^WiUJe9$MI*tEX<J@h;S|zekbSWWPyrdxk%Qf!YGr$(%B<t-=OMm76Y3*n0suH7j_6NIzLYRFv#+~-c_cn2f!7SE#HcC~WFT}ZzMog+tMgAwbw$ml8elv_?|#K$8{OL=t+y+tmr00ZKr5pjna7|(GL$M}WyG7BNF3=DBWMF9Lq-~G=j3PxG28i|_$Ko5Zc+nSO}Yi0Qxt<n_Afg#{LQ}pu&NjJcU~3272Y2YSux4%oI}j%0>a^q)5<f*(2IvQ9@}N)^{FHbB|@1~q0R%E#yc~g;7Rv0h(!FSF~6W*%@umQi2RjIMlv(xHQ|-6-|WsGLwsiDsEDKtKd^PuI9^+{Tt}5H9`RqF(?j9>Lrt)wW1%vFjiSJjx;7^u^<ao$b|Bum@g`6Y`sa*79o|yKk;V|UrmuM#{+4f*4b9e5Y8Wjs2hGc9($i<IAD6B!!+{+d#{Q<|>5LFf5~nHQQez~5;!YOAFKkGF)&oo>9&YroXu!2Xt_Y;+;`+4gN!P(tPFV8jjGqvBNhpnn3<3uzyhyDI(^Pck#)*u|7?v;UiHKke?+9)?XSpr=yeE{LVS9Zg(@NvReE>5P3r_IQTmW@&IT6U~Z+O-+8>RSDM7TRed73=+pQ13CI4Lr@m1SCMNqr!+iw8b|4gWqkErowHnW?wh>-eLD1n8QG(QHHWDjS0qyA4V*-UP|pE@V2Y)QsqXuWzRcC^Al@#1_(SM4hnZsZ|5;k}~3x&X2vRdl;*B3k*D5BTf_Iw+jJom@q$T&Oz3p<0U16ddB?EdLy#0md{Osbg^+=we*8nW~XbL2-7S}rUDSC$V%JhS-k!$$Z9mR6dx{}sfSIOK}kqg5+uZYyG<sKUWocq#2K2b58`T~hB!JUrogkUUIY6I+m`~0L4f}gd{T<F!`cbplf_|-1Ks<||7<2V-gIoWd3-E0D$G*_wjrUarB|0)Xx)F7oI=~BzTAJ&W4P%Vl0>@&Eo06o=Vh$?kFb<*H|I0%-LKz5h;(^|S5Bc|T=stLm~_$U5igeUgGhB7f!G_xIr5OQcm^H_`ne$*-Uiq+(W!Xzv$Q~Bf6${zu>5smkaOQ#0q{Z&d-@&$G(TF=TTWQ{EFYL|;vzdP@W{6V>seGm3%cXKhipAEFTK;Xv}gl*S61fSTRfyieT6Y8ahln5(lpAHkRwb+?xv=ppdD@qh<=(2=RKqJG{L<e`jA2jNT87QX--s4xXX?n;)MeveLdC9g^r!eRI0+$lttwjcACJ6#v6%J%WfL97r=b;$>4$_sz)kq+0jdwhtQ%(=+sgz=MT!?O_;HIrx0I%?o6xHOxJ6S2NfxRFo<C~l<!?6Qam(rA+uzU^{3m-mxcE9(L2B^BWLMt*fgUam#j?SiYJjFh+4zvHOPMBl{#0*j`XtV5y*yLA(;lMt8z{@y-y*k0uuuE-=nG{7z7V+PZZAVrY!zAw4rtbazfm;)sM9nRMH~UH-*P28#}{<0XNeiA|lhaRtpX%bG;wtCH9J>R7CymE{W8Zgts<f&Z+)Q`~bJLw6ugnTZRo5<zh?C(h@epa;QNbaxU%lF&6PLTKrLPt6JHWaxqWcG&#+bYY7z01^bUpu)5?f($P<DUz<g$BO?yw4`v7fI2^lyhrKUuG+_afsdmL0m{6JZF1Ef~h{c=GzuE}%o{Ej_2XF}gOo*^y1HQ8zEM6Ljwp4;Nn=)ks3Y_`p=81dAI#rIqZBi8x_M6;IT&@~P4T5|5_*o&25BGOYvI)PMiy<@i*ep%M<w3N~%J6JR7Myu@AJmTl)u-u?kt7*&jaaeO{9u6t_jlar@)+m=Gf7XIi^@A3LFvv}EDfU-LuoB$zPd(a%b)3^=(-PilkKrCOihQu)mn&P%OiiVf}icxhW*USFYbl}WH`4T<ucIGtVtn#&mgjTobb0l7Cr`n6oODLmfcVyLUsaJ320G2YxV_F9B9>#3hpn~Z6;-a%yU9AvWuXc%%pZ0-m-9}qlOh@M=_`a$;93*V!z(^%~<A|pUH;I{6YLT-cE6&DPc;iE%?^%XPEKepF49DHMPwLKf<oFx-2}#LBkDzaOGpc35=!vxZez8HKRBm---p?t?-f$+#Ymev<D8%!5P+_3s+u@G`J|U@&y(Uhj9@h9|cRmyAZ;y-#fWGpalRl1S+x`<=+ghsg@g@7szOM?=z?7)6mixtG4nLGmt8OGZO`Fh{rkvGfc-;=q-A5Arm|}ugDyAg;UXVy|WwI%*w+;H5pO9^~ORrK`X5$=#9ZUxH1X%N2rfGmOZtDIQBOI<KOzE5PF+Vt#_rH&t_K)OzBr`PY>NyBnmKUezSGz4nm<(ixlk5kdkyc&>>jhFf#A1U5spLeOkJ(4=Bc75aRLXui0hr@-c@ft0d<!*ceEVBg%+d?f2v$-$*6F>2phwjCV-N_&!FMPz)x8EhrQaA~ZG6RyHZvh(GG-ISxzHSFmu2!BS%Ii@ejviX~7MDT5OeND7$&c^6-!NSub@)yyqwP+m<DUY-rk4~Rn(h|&1eS<4-0kI-FuH<9eWv?)cNA`l)aY}y5M`#HD^_j7gKfC$F1`|b(!4gul}%LI^$D!W|N9a#v??h#R}^Hx54-W5<j1ilne<m+<f*>wDrZcwqu0E<-y!5n;`hn<lH;{$4)-1?PNE*&Op*EQ-$*PjXgjO3L}wVA%^Ovg!fzU5pKJ5WYA?n=0-W?}g*7c5B|t>yJkZAfm(eoKFcN`lvX;cp%}KkV1S33x`s?TI11p$G0D@YtSvFwXdC3Y~?@I%tm50HpB*gbzPRe+=AgV5#OBF;KGN-`{9qDvCkz@8^lPRI*d7qZqP^_m9aii4G2B0ky~M2ns7EEeE9Qvnzd+*yVK`M#ejL)|Y6qYs``V6OSJ+=r892ADniz`hwK}hY~El&d#PYS`|??@ieuL*Vi_x1w};^8v)UwX@=rrw(_}xzQpVMKbgpEN%;o<oMe2^1i&IF46pKh0|J7uG18#$8yN7I?6x5%^5YO&Nty)!(1PC&(+Y#d9ZywS#4d;#*5oCJ#x<f?VkuPXqldHIMg>{05>m+Bm4*P>X7iH}U<)I`<(xUVBpgt^epCK{8pflQSHkm+&J}L25!N$FUYn6<MPn)oywU9`sRi2fAhBCk*ZpM~bcx@NA#LBH!)$Rv?A+RSAIxd;70Cg=U3=FhS7kzkVKqz0afyv)H3lcZJ;elA_NVfL7gpqFY&8hErd3U96|MiW*%wAdrp6qeFocAd<Ml^A{f+@r`Y4ap#;6PkwF1FKZ_c1}zR_XLZVyB#_?;K?NZ7@qdCD0c{I=f_z^#?0)yV9l1nkm>eT`h=c3qJ#jD)PT&;n}4mMJdB$+D+{`L(QDcyX2KR9rcMJO$ZVMlcM6`rC7`*_%X3K0aOjn;`71K$$E31Dby0%jhLKdc-W@|4q>QY*<RSJ**s2?+ZC_LUzt8Ou4e%#Bi9YT*h|E8<&=AqPqb{G7G=d1=y@b3Y5Pjwta%qaYcUFHeu8x_zxXwN3k}RjgQNBQjRD2;U4dAMXt89m6!T&bU^&GC#20{<Kg!Tp_xMYwt3jL3KvPrUOxldOI)#3Aq`IZ8W2KWgKHL!P=<YS3ia2MrR*<a7A|^|@FQ1&8Yxd{sJ~=|<(*#-NWj5jFMWUo9W9-IuxQ>^ImXD?Kt|&K9<yZZ$q^fhbSs>d>F|PPGjXs^HarmjE>OfMf}vgLQ*VGNiZDdLV>854@VPeWtHg?h(8_zyNrXJBMuLhd{yq!zCEUPC*td|a<!K?(Hp8ctgD^l}8)%rMWEFWj!~azkCG-890exgnbIz5pgbVNX)-*?0eQKL=!*sWM%7DC04=o(};y~kdTP)npD4`7#7K$$s(CcfozqpOBM8nY_q7e|3Uq4?j?|yFIcniKpKLLQZ;7Ue_zaJCQNbSJqZ{U((inJaJu3P{yetoPPj?|DpS!j1e*Ap6kC9yiuQq4~yxIJ(?rc1Hm@&iY(DV{(MR@MQ<XB5&B3Tz@9N3*|lxzP2LJrEf9s;PuFO)a+r7t<Q8!!S^f7nm7Sm5wqjhnOpJ3^O2AnT=;6%~gjnCG~R$DV7X;y=qeLA2z6!TH?%OBAgv6kXP~Y%#pBgAE*l))fQM~8a9xVUx({Y#+|#SlF<uoZrY1N@)1cp0YON`U{97MND@RYn!k7PPyaB#x8X+dEv8`d9(H7)5Btvozq=+$fnJ7WRAeA1nfppX`o$PJHm|0Vjxj(V%aSdqCX2wC&b`q(`f84DQ(&TZZQrb5$GICk%yuLv>^=deu9-CO+UCr_j>0a>qrF33vB<S+Mgfvk(08)0k*=lScB;7qyl=9llv2v1$hNefR$vAm6Binf0E_^J039zTgwiI35PR}7r8YZFG2RU!%ygbzEu|I<6K_0{U^f4VN*?n4i1snf`nt}IUG;Z<YQM-w|875&+L`fPBAWGNN<aK+?!vjb;I9T#LX8t4DAQ)?Hkd6enU3SE)*Rv7MNYiQM2)z*YkOZ;KD$)+V)>qy9Ovu1N*r=kYUZ(S*6_F!xkQOD-=>x7UVT`OajkV%@A~iUqEgwgzM13j#g4);eNvr0+P?1DkZE4(RmYyci@<=Q;zR%(Xie}bSYUX;0{;SBeJbyUWMZe(kzYr4cg21kYdJKY^Hk244_Oq)@bA#teK8wO0m;hltI0g(HfLmN<tqR16;kq-`)pp(NOmo@BqK;&EfwVMG?M<!<0#7r7B=20=DO=wjWc)uZ+)%?+m_eUpV<G}Y^JqZTj@FGo$pI64ta#HS7K6Tt!cF*CAXUGw?CIlv%ETU9U~wq^#039hiV<84`-{NX2abXTCayO-M4aV5N)LK_wV?SHs{)RXA={mbIkaBeQh5Lz5hAgj_(yuK%ic0Wb4)H!?g8#KNPK17+yeRutFFX9#Ry-50AK%1YB90R~Q%Lpa5J22vC4w3rta<6<-^=YknQ^-Y~dYt*7d%iqKb&4hIR34)0bj|NrfNyQ**dR|E`0C$YdOx_Xo5fr$=)11C^N2_pa|#kL}%!BQKNl<K_gU!(5pSD4-u(|^L<=M{=qWWB3zO?BQM*7lAxj|-@@duBC)0%ITm3=9VaWs<pEK-vNZao`8UU`du3CW-BkE2d>QVki(9AOIKuKmrf|429av>u7K-PZY;S<3WAL`oG6j@PE(5Jwj;|N(Xp^)`R(a1~Mn~@$(7d?5LR_!<SV`3=dHuozPBBb{JgYewweejf1@qLBMtbo3!b^U1}DrmxPNENhjWE&caj$!zXExG(tZ_JS%~QQsNi)X95Km&7zHkWjtn3I~acY%Bq-npix16N2ZF(V3wK%>z>&(bJqtO;RBm!Xodjh&=0e~wZo!;{j@-m=1d~p-iUFSwcmwopJwzH=CQelQ*`7a5fMK13-hFzXEMSaft2I&Cah_AUhZk7sTGnA@4RnLV-q6J&DbXY1Ck=Q-nHsH$nTx(3X((BeoUe=2Ec?>qPw3NbPlH?H*YZyG0T!@E*p;Dt!`=ci^gix9QjNKyOke@19{kw(_9DgG#I%;VE6BMJ+WWKB_1`NOp8DHeDDLls^hO>{3q6VekHTXK`4VRK#+RYk^f`_iln5b4UF!1r%RM=&N?<)>(b^QPGM{F9rk`#Fxk>`T{C-Kd-j}u(6Yy+d?kz=;Pd!y3S@nYVwtE52jM_M76#r0tp`kDFP}d5+udxRGjs*i!&GobVF0O<`twLpCwvn!bX%K;gJ?@)1dYTS((tAOSLq-WjDq|>Q?6M!mhDc-Ns$j770h!|GsvYK_@+i9*8+lTE+p%EL-Z>Oi}9sEv7(BObd6VY-awbG|6YBFf@hEH_sm}ip&3hsp+k=ZURwm0EZC|7N-~DC88u>8IG@RvV^HtkkolcntrdEW8PhoE5!Sfxq6f4NO+Rwgi)*FE?N=F#S82J_GL%giyqfBE6pV-dnMIJ>w2^oUL3>veyhr9OmeWwX8SKO`qOQN*+2Je{>2Q}XVRr#ap@4HLm?=DF7K<s91@OFZ`D1;_5)@_7Tvy10-v_Hw2mdxpgj6~up0~<KfiR&MVtHjL*&4w#0<9hOWl??F8_>4DMxhq}FdJ)1W+$ycoeJ2RkdJIHN+`=rDX#)K5+dq$gu*HPhiojRsz?)}H?DTb)9{d)z5t+I#GfRWN(8te%BN7m3f6FLUbDnlffi2<2OY{?q#==6?~w-TYj|5hmYTyM&B>t}&2kvue>qIlN?o2S-xKF(hes6Xlq3DHfHG{eR8|<;>x{oFFv8GHsGl;mlCgWPfVR+aXEurGDO9$7M7Fah!)m6e4Q!KLYh^206(X=+S)4ZB>Yc2n&P8Fk(?*3oBqVg?mF)}Fn6N7^h9R_Or9cOh^#f3-UE=-FciB+qpv1b)su&|_tJ4EGsOd8#9Z;}KfHr@VAz#N>qLJ6UMnTBFWXI=a5eV4N?Cy`(2Cujz-g?RIezTqM0;h@SWy92B>lQ=&&3v;=Q(AMPH5N;o)Vxcvn$A07p_2z>V!@j>`<|o2vsAi>la1TV%f`9b_mN6+o?S(lPRkd6L^(=3Q!O_(w?>Q}$y_r6Q%ppw*2&GN0~`ms7-p$hOFB)EbOxMfL~<?9--~(q_l@;9#uX!Hz82n~vE5r>smqi^%jpSx-rOYDBjorF%RFR-ck)FM(*iaE&WcheY}%;s3)a$6qi$s!K6GH4aZ*C=t!MztBBzbowfArrD_db*yERUou#I#uThS96MAVNWc@5fwJiPc$d^S@ArG4&guPa2GAy#G1-&Ea#k71fxHlQ-;o1oK?Wc$5X#r8%3@}&7-WQ>10_%23xN$NQ5&+4ty7w-Nn#)@&WzE^wz<?+2tYay7q&zv$AlGEeyj41DN@urSr!~0rZA@Lw+&CVm(troq9y4FEECCT-@_@5mHQqVrTc8^MuX$@~vkh++0o$l1LK>8WEP|(Ae7(L!G*@Vz<qE&NkFV4Lf?JuZ}{eIw%j1NZPt9Ocqu54M%B!LHdsux6c?*1%h$`^c%e}e~Q*IbkYvvl;mSYl?LmzV>ju2u;Z{#`9&@5N<icLxd>7J`RiF9g!7U8OQOJV4cg?8mZD7T<|e+&0JHvFnT@w6us)w(B2UQNQ)nBon}1tEu=*_|D_=_!;%W8WZ-Rfb`t?4T}TYEq?bwA=ccO)k=27r_8>O^twj7%%!GdJBf(^N~Xx1!x`RXIM)oYAbm2-Ll61pec=0YZzl3Z^@B$rx`-2vezjLdo_7Ucc{z}gX0j|i#ndt)m1OYFAP|B(HC0ZKo4_8#Mo?j`r6^ZeFEDinxYU(Bew->;a!qD8E6SasV{B+jnTJN5xnNBfJJ+Zq@(5cvHuFCSyrdzdyNTI(`6vhn`GB-lg?ZQe#~*zxVW%u{5@NWgo?>)h)0W6-39=-{O!DE>T9FwG6ov^8k{7v>Ya)zFLG^;tJR7Q7m|$MpYXH9hqyN}H4_2#k&4u=A6LGtQz733iyzpOPQE%V&T8YOs%mM8I(x6_N_~{90iETi!=fMuz+}EZ`&&m$pkG#u)1N)NKr7++G&TXsL$qpv<%RztMVJ0Br)a<KRWMv_96?VF^dE(F*Rgt>o-%^jE!O@A9VR`*O`kf2Co}V{b8tX0;!T(e((y9)x<jRt?H#e;e+wqFx@Zxq$Ov7weRIIg0#|%EgWFEKzdzkJ0X7!<>PryTF26xlqr)KVqLARIR(|+LZ)?NrGA}l6+<s!KNe$+B~pg%SY!~qU-viNN6?x}1Sj0<*_>SH)X1Fkd5c!B~<MH&>IlP|&kpIS(FxnTlbr|~Vw(=C9cNfW@_Uo@>;dz@W-ARrTFJ-kAz0W;4`@))~im_v!VMB<mhAWCm;zY<Y;S^vsp?0eaSyik&F&KG=u1{Z=E5Vln6GER$aJ%wsj>5s062Bs$@qtF=E9piV4iwPOblW+sgG9K+Ih4QYxrHN_V804x5cLbT@j9k>!%-y7*h50g{L||pc-leEJ7gfRJ2T2iBRZ+<=ZS~wZaX{L85(rcc-HxR#(>CeSWh-1IRYF5C<rN^SgNRA0_I=v$Kh(C2TEq@#mC_42fUYJes>yiiJl9@uXriG~DbXK~46xICvYY&MA9T`wh5L-U=+m}BZedYz-GLG&FJQ6`J?126+iPehVS7pu0ZgW1Ky>1oS<-jRuF-Bh9<tERFEroPz8M&zdr>jsBYE&?>7ZK5uEqPJ(r^`<XF4%q^P=eykonk{@^wK__-rf0EY?kX@*fs<q%0LU8$r=qiI;jlnIJHwz)UGjhTX4~5GH;d6G%&tc=b8*WP@@27{e;oLX{KhIH^oxye$v{Zc7jkJI~-|45Jmfasd!*1yz8yte6JS$OAHg{0>ux@Ykc3RtpHWxK^__1NSmWB7ESLX0+1gXJ*jQ&L!T&Q1H&zYi!9w-m^lHBS&cL1&Q%^dEabFGFB8U)ORuU7QzBva3~b6<7?7jIIy1*mp>)u&TqhhcR<=HiwNre-PsypKFTba-&T3oti4I@`*Sla<xjtxD8Q$zRoeZ+>y+HQUniyf3=9<lO^CM;$tGv!CSFiDh&wFGRYk4K5_133Qeg*Ly377!Ch08h!Do?bS~AiXl*OjidN>qRuP`7`3pU<xh4bCezyHxw<<Yi&ma`uv$uk<SDAN0Z4wTYGd=a>X@3AaF9RbrUm6I<{=y}~&a^Nqe>LU~R)CdKtAhMPjn#cV#L6Tfv!{1vQVH_)duitM>nbPxywbST+85{?E8|5O$Mk>;3xYE01?43JZmm-`2PqSl}7rbz7!oU2O4hk@E?4)4^R?hPn4;wdd<#+)2FA*8zkmVNgT-2I3xj+X>8#BN)i9UH3uYHC$0*2`l4-PTe$X)Y#azBcCyd%+l)kYe%0=)`Cef`whO-TRe<?=10<9o;AsFCo_EFc7G%w`SosAG2j|0HoNe5-<`cEpTXlPgGQCpB0K>_RCgsXNOg1TS=H8z>N)HtNrVZYUv4yCB92peqNqtAlOV=*s|>FqoS2{kf!Y?RZy2+7jS~8Ya|6?*$V`<muvm(P3VfdHd7B2pl|cR4gkZ{M`2BBaVT5TYA!@_aQKs%#Zm=p78@#SX4N8Jv{;9O*;pVkCr#D_}~%ae_f_vS>tJD09LyNlIqAg8q<we#jg%7tFoxh@El9C%AQrbu=;PO5|?R4)??qPet~PxRKIlpExmv#)O9`7aqUqF0g3)51~xD_#kWnMd48d}VHfii|4BsFhM1xNZcpGwJI559`LxW|^jZ@nqoGJ|STJd4W<jig<6!(`ZblvuQ(3@KN?BWl^jqeF*jrq*>9q`I7puyt$q~?Ryu6*;m763bCi}!#SkWwJfr^YVE6CKF0wxsvHqgdn33l!IUx}CjL~F$3ms3ey&>V3kTjEy&!2d+9ePHLaX4mRFF9&KRsjks1K=pF!@HIl#)A)%vtq-3&R-{$B3A8B#^G4%aPV@IVg8)fT@_X{ybu|jLq94y_NEwkHWYcxa^ZzJn<oG6}T`Q+J9)hl)xITD%3eveN`*~?@;Ugtz`Iu@X9z*b#mX4PRzP@tb)I;CK%kc;5Od-Pr2(H39sz5r`H{~{PLC&eLL}Co|L|wK}Q@>eqQdy*6g8^1&0MHSuk;E4gf(4HgL>c`6H60y?QdUO4#@bcY8Iv%ewJ;i1hycZgQ~Nkn3ZupS#(-3bI$~F|1^xQYt!wSzfk6~(0$#UQVx#o%y!%Hs>j;SC8~F<(8B;c~66_DH5;L$M&8ysElU#Ba4wFC*R})U83TCbtasFCrRFwRZ28-Xa%mT_{csq;}`Dg*jz_2GM09co2KY^=DGccDZI@A}(SD2G#GKw*B#AEgnXy=5N#zn6$Wlc;SD3!WVHVljqEO#T^FUPN5m;5g*yf0er&I*F<EH1L^!T^j~V6)<Sbj9Icbk0pG{J~TipqE6-Z4||9Dc~tJfa%oe*@1@G)sr{Cfso^c2X-H@X1W`S8Wv1LndBTfMwAcHQ*ebj>NgDt&l8+%8eiX0z5Yj`deyPgE;})zwA}zGr)yfPrf~Sl-=;a&@GuSBV5UZMj3)1!If&j|Xkqx#_%172(fU*{w;@B~JxIugn}loQuQM))UIXba5YrN}v<!^uk)QhlL|P@b{TT$lbh>uirE+&nF*X8matgDoB4u<<O|b|IkWY;ZJXr5*&0Hz^d9HG$hcFWInk?0oT#2vryAuPumybjJ+WBD1c2P>E>knJU^2kQK5umLU)pT3z$6k<HYZwdig-6AvSTavsCE4oByl8f%{Q5_gC?)-+v~8uN!keM?ys!stM|riv^FYnF!Y1$5=pz5n?nl=cuyPhNZ*4BbBIOY%RB25SG+V=XO+p&o8Y~@a@#=OSbSq`wBh@n7<N9OJ0u?Y~6sCk@ru6)D-&`c^@!rj}<AkOjA(<Ud29?Cvq2R!XOnb8)1#>cNk#rjWEejFGG90ordD8=%!_27gW;<e^UV3+RU|-vJ?ZgCG+0A^#NS|ju8b?~Cw!Woe@V8~9<Iz%QkZ0k%+U<WTVMoBF{>p2~k=E+@j~j}Uw@L)arD9XhJL7UT_~WX<Fs%Z`0PCc1W)cRFE4>K?=}Y>!B$tq9r;yp*RijM0fB=;BjUgNzMwsR$>93$X6dpDS<C_Qcvwa9(O^QI};{}0BM0A}lVRB9f&fRvd*tSf}yHLoZ)f!mW<E7vBO2cr)t9oe2HnMjIb(};x;1XiD5Z(}2cUeQsO?Q2Qf=4HJ$&X7X>R_6o-vvEC_rys8xq9oi1}Uhqc048>OM$!`@znmpG<$n{D<`;XdoI|$IbHrQ`f-UYx3=oL4HO>mV9A-AT3^G4Xv_f`_0lzTpjYU>!7Gh;I-Fp=D3-YKvg>O`O&BjhQk(Pri4mW<Qk)T-Ol;KAOxS|W!~kKN$|voWXMS*2pf_pRhoLZjF!-!s-=U&!VC9^rhfWSq3RM-bCk4iPy2r)#G~=bj*|%I0faRwRNmQp7hMNTKR3Q4ix8M|*|K}H9RmgVefYo*0h65n)m`+en$tYt?bbZN^Az@b>hQ2ES(L>)z-qq36^Jpzz^w}O5bD^_rlcUB|4&^j<b2iAl0E2Do9zGei3Bk~0zeH>SEAH<>ACu}o1JBGnN+rCbOB(#N^cdxG3^$v)EfaQ;N|Qrt?1Lr)L2|=us1Zi8q^P~Bvz)~Wt5Lb1V*ne_X}3VNaW%CrHEj|anuVfmj69=(EgXK!!ohs)DKMW?zqiY{$I=a9|9a#|z@v&A6C~bCLo0ys+jx%DycWS2j*%Q~CkTPaRG~!e50xOyny$aa+WEnv%TP=1mPGE#+XXPHEbfMBSf7<oYeNoST#PKM&D{p$Q<A?ux9tj(KNtlaVXnrT_XNzaA`%~h;zSnLz@)_fP4grP(~Fwbqw-td`LJeSSBJlYaIVSSV5!I7;*x<xH1AItR6B<lRmRO%A{Gl34C{7L8p4sV#H+cbV-Vl!t(<Ck>8^>z7bKigK4QdJ{g6ggQQWFWMC~=_uQ;D*tinAB=P=?^p~l@OJj3_HL_A9cQQK?4$-ys7)A@1}=RhSJxtstpR~*YtF!KQIuLw=gj-ulSe9K$}PEF&OSNZpIkAAONjyV)5e25E;0{Hj?ZoyqNxCl;`;EKV<+3sxbZ;1b<0EtJfRFUM4H6CH=BIvNK8D*qX%Q~f6k!_`l+@+E}Wr*5sCb-ySrM&HAs?f~Sru);+!o-|NUnN$>(vbeSw^OUluNuc1Ll91EzlltkL};H}XhrrlMLC&-6vuGOt8P(7k(5CwnL*I*)tg_lBi~dmJ|SfgarkrUb7}RYkSb<~PI~8Simc~O{XE^FQWRyr)LZhD2wZ~8sBNFKb!wK?@`MbU*-*euHZ`p8MNVMPRZ2x5r*0vJeMry*bLQd{2^_6L7^>mp`$4<hGYtW#gT)aa3qc~u;rWT@XiBKk>HETku@-?g%Jv7U_*PBVU<PQntMAS_EtXBSY*Os`4sLpc=miQttD)Ue^jMq;4s@7~|K3^>NB(18I`7~rr`$ZFdBcS#7BV`v7<pqBVd~n*6ttYj)+CSOrP@}$8`^9~qmpnFLjfS5qcx=(wq+OsYPC-3M-~Z~f>swNB$THBXKm<0JM$|GJ{&O-Rj!i?|DnD@StzY3SR5b&lIfZEx5ZQ=odiHpf5*5RGmy#oQP=%vA|3qBWMFY&#AqTeC<H!wD$-HRJ>V~5^lFK!5!lO84~VpXa&~Jsa`6<l^_k|hyb}xxUmrfiNBQtOsSHrKyRSN%6XCkv3rADTRE)dcChWIB&48b`3aHwXbX*r)lrp{s7wY_J;!|^bK6!Qc52Tve)}C0BoZ0+@zUWyEz%h3&Rt_3xXAx*@W-7h=^zL7;HiYEcfv=26?t{e}cO{r>Mj*O{w!l-Q)7!T;2^_%k&9~fxD_Wh^mA_ue4)nPKQBWn22h^VumjaLmUAr&tM&vQ$N@y+YCu4fTVl<OmIx|d{8ZRgXhY(AUB^LUQRa7)ILRp3TXw9SCSLz58SULbx+Dva~fVh)HbRKIQ?jCOy82Fk;mIFDsZifNlc$}Tgr?G#Old8_wlg>%|Rh?xCd=M60>WS){EyQunpuOwq;GdCvK??3>#t+C{8mA@?3(FWi5+|ak_U9lVGfW8rdBv$#VM`T&ziakZaoI|V2Zaj>M{m*G7Tq~3nBg|w{_r|>&u<=0>f1zWTps}X0xBr@qRh%`%IHT);PPd$H~orySj|E1Q3Acz2oRy{8a|6p#OLK=1n9>~mR|mGu(z3PlO(UsEDV-DuFgD2a~4_Ys{_t**lAhxb>QtNt_y<7jdLi0V710SiedZqHqYY>Tydfb(BZ>!dv<)qIMx(|e<RxY4~vA7hLw16|3mA&^*OO0I6IroR86ol+_rd``SzUruO{I}9`Ml1t!l`TARz7{P^*9_%@s7sY-D3E&<W-vhign73?S%|Y5}O`iD8Qf3Js#bxDyz94&LHYzCo2|KjWOux0s|q@T5;FgRl{sdJ<O~Zh9*cI3I1)8wsQ+r*}`L2-l<B^ypyE<NG%HEv(^=7Z35MdfwZ1iSTM!0H-m^c^Qp!B=09ju@$g1Ud|n)DIVjJqk~-Qgqn{_rq*GIToO~8ab43BS+4bJvJsm9!a$J=pgK$!*1lN=CoDwR46XWyz_p$?hmNsc&Nregv8v!rZ*8mo>Om9!KB$gbo`iSv-0+sOGP_ko+y)F@=eiq4pn?yVqj9<$jmC`LyaGY9PsQTade>zvzrKsw1XryDClVNf`SeuV_Wi*10w(?3lMa_^Ln9-WLu9&`CAFm*ibvL)Vu;Ht{+NTWpwozjk9k{y_`4yC7gywqM#GANt&vsnMp8n<W+ehnmQJw-rS<%@n(}mO!{}`k*M`RoUR_IyhA=@Jtq55bL{BJk8?5D?znXQG{MC&F&rKhi#Hze(L9Htc-d6O~H#WBQ$a3yNG-Cm<+^wa(iyQ;S8*zvi?T1>EAwx&;2rygBHJv2yy3l|k6m>93x6ZRoM_j=$g6-2zWF>%y<%2bwiZm|T=3)s-#Iygy6v}-($?Cl;XthRP8N#qVdFabCmu?v1eEEJZ1s^7$J2xmxpan)%b$dOE(q*}-`c--YUb9T%FUOR;{THQNW}KEV>)_2BCFouWaSY%qnP>b>&Kje>!UD#P*oR*~Ig0@?cq4#>YAJ2vayd<7d~B9t{EF@_F0ZFYH$aM6lth}T)KKCSC_%guM8K=O&X)Mj+6_>_jSK7}bK^#Q+u3+=Cq$S1)YE=p#(q!eMQyVy&Rtr6;=v_ZAkA#av>`^gLP_&(QB<h!HIR3B>oq%MxG=yoN=CJ<Ylp5@60JW9bBb8vRjpJdsu)GlF3x53SI{zu^xL>a?3Afj{b;bXLySs0m(^UFE&`-|$m|!kT8&M5?i4>!=q}!`h6ScrUYynRZVrNkoBpPe-nl49y0r0@c7wN|cg!m#^0?Q2R#rFGm%@KZly4@37ec{Nm54Tc{$jk?wXA3#^r!nK{ZpTJo<v$6MvZ<ofM;LjOn?%SILIwR1<8SKR5r0@N^UFk!mcV;^sA(70FoZVQwUB?&@O3v*{>IW|D5t@H>(>^f2Fy0SHH0XKM}C=N<C#R>3?&NVLGSo+B!+4uD@>D172u71_O@bZ5DiZ$u7m9Yr)DOsv5~gc8!88FUTLxt9ulFJFs9x3OI_w+&7!Nx}B@!^0O_qSXxO+J4Q+K8o5ZrPkI>t_+z6OM*MW|I0FLz`=F;xe@-c|ClHnU9$&7ikc96e75ND8&UTYgB4+R?Bl5f}R^m*Vm=!#HclA0qf2*N5<G7A+ZaIo5VGpMz1pe$0TelDOY)An2<CAKa(}rkUd`Q7URlFOLZjDd5GJ5m2t?H-x{8Ks2+GAlo(3^LDX)|ikwJhcF2qpXF=nXSmVL!BY{t5-lsIOj<Tj%SS_>|wpkpG3V-&(?{Le8Nrc@BP3w%p&E#T{9MitUe_tb0g;*XAVfbs`bW9Zk0uam$GLC#8tX)<|ryRUjioZ`vrvi75b{xZ_e&KyRGr^-nHj4>>~X-lCQI@{iqqvH*3Z`whu~T?1T_Mnd~AoRLde1GUSf?_Oq5QZgOrXWc0SSAdJS9fjBhLfrK&7(lYQi!w8{LJ?u=M~@lID{$o_QCDR5&EPmTVk{*A((b)>v2Up)Hy*?1^preDvoa19EQzXpK<D){wbv+)6eYpynf8Pf+V{BvVrXu%>y#xk%?eMG8BSJjh)NmQlWB7INPJSSNU~U%Qz^xWMnFd;XY_GFcf+V`XuA!{mPtq=DQ*r8@Fwe-NDSYx6zo9OyTcH}^*l+OWT(mqbDu^2!}3-oT4gD1BnWlo*sO3%WIuFDGrR+>y2sF{j%45MG}rJK*FpM|jn;n^ze>=I0iwCA(o%aCgh)SF?P))}xoR5n`ZK^cXIXB$FzydJBF?oJ+G6`)q6@SKAyNL(g_z3?g@om?6VTdaaJ85}3*&9={Kqe=Uw>iOr_W@`PMr35^YRx4(8wbSe3_d?%ggl`!NN#wAfgYfS$~$sj4JM}8sp*Ne{Nvt$s@H&L&69e?%{u`;p`TeBE`H4)EdYiWI$~O^_frU{kNs+sP!z%FoNyTW`H<e4dgBHW!QxAhr$HwDwJ8{hy;Eb^;c7i3MF{0UU*HA*gCoeP+mO3Za0sB>iGnh{+5JB*zT{i_0ic7{n#N$+VFSc4SoAicn3FZOBt@*gJ1a6)aHE+tAAG^Sk+=ZkXCL-um{>d4+9oZPp=`k{F|_-cOHE13ZAuc^LSVs-7JCQ)Gcu@N)M91pMFhqtMR_O27~78E{T+Z@MuBwVpZq_7)=Ni0SKJV)_O`kx3P29xA)^oXGgT%WD`<BkjdQ!$q%)XorhcbLoL1NmZ7<y0^orHYYEYyCa_*0oRPxcksDI=?!YSR-V)cDe1-&L=a5TAkyhNK#TjX|)Pcn~vePD;LfT+nhvGRQ11XV3qjbj1nhK77Kys-K5JwdC@MzMZjO85>GxgRx#LOp-9Yyu6Ey0+kl}Ay(hrnE>5H_Kn!kjfARg6V>_Hd8OE^h=Wn^-`f;hzW`B-gu6w*Iz$l+tu>x{DQTX@rr$WP^_S&I<#*un?(yM_*C$kCB2DG@b+!;~YypHhncL!ONfwZ1Gq+F^)*0+qeI;21HLEwL<F6@MJ>Ba)+c}xm+OhKK$jR&JpfmS;`Q8h_pM|RrB=Uo_Fs}GfUd}5Gx^t%LAYQ%PxgzdS|M<GG@CkOv6=_!m*0sVI3HA2cE_hx(~@9`iO%G!`xU^Ywz2V7y)kY`5igPenr8YB7QFaHT-2k3Lk^jDWhm+?<O#K4&2YuZ4+d3)Hy*H?nm*3^&=nyH&MC6D~ponj!mru192hWL6F+>2vKi)J$~IRdsj2^f9#>?<f*IcgSQ-zRZv!{^c`B_0_~uE77lw(?jDj|jcmL=`-;EEB6|J6EN1~GBE)u78;3`H#ccV#OOsLuB;1L~vH+;fn$pQ|3E>)NQ*G^4o9zQ#vckK&OEDnTty+bZ{YKYfZm>@a8<_>}!!4x7LeV4i-Sw39wk_o-y@-TO4qX0bp+L<^Y|CkyP(|SduaXg}TgM;w-Qy0_#yNs-*c%HC-ouK<+B(PW5hV<%1Z&jHFqLQ<qR5#ku~wN8`U=+<vRmuH1!>`dr5zCF@zaF$4c4~ZdG21UOr`Sjm5(D3!4C^8f>6>aGGIQhYms99wW(HGwC%`mnJLE;?k)M(Qp^+lY<e$@EhI!7C?eqfFE7+B(Y`3$D?B9|0T}Nu|B0Z#=S|20nBQVeTfk}0!DiuE+w$aj5R;i_{pB%D!bJSf6$!JjFZo!+MrH!(;?QUvM3Qe%V)b7E^Dwz-H+hzlm{YwJ-TRfLlC#|J#3%|9ozWe+!n0k?&rE}0AzM_eBE1u}%RjDL=Z^4{QgeVlM1=vY(HE=%LvX2yO#-kOCjvzZ9an`9S2vBNbj!J!M{`eRKU~S=*|iH_)vugby%zZM6fuR)R<@1<(^k2=F9X}wB@xD@yUY{Z{90Qc1GJ~#YUP3K1~L>yA9-Tuy=VYt(rsLRQ)s8@5R4Ekp=>9ZYg~(=|ICLFo$C7%iDXz#6INs`8dUvV1dkJJFQ=BIh#my%b~WWka+lwU((9$R0TA`d_UdNl?-zF6&3M3rtVtDT&qTfeIGko?@Pay7;U9Qmxon;cP=AiSPL_{2Yc!wIFXY3G+?W<d@GmQhBM+gsNy$J|j`H`~i-|#=cd)E|*v>;LGEM&^{IaxZ=iEq3GE@GSdhomUqoQvcy0N6NJ`evOKsoD~CF{3iw%{8%_OqRe%W1Dagku>Z-?}-ek?tB+po`g<r}%xVMt+%zzn;8isj>19!uEyuzDeBUTWd7ZK@zFDy=VSXoF8q}Fcoa?!KniRa(8?KWJo8&yp*^-fluhHLz?Ugidt4c+scK&-If!B=Hy@as)GtIV`qnDR9PEb*|xa?A-ch`QEf}dW1ijgCW0^Pk)1j;Ez9{r!APc^Wl3Mczt$Fq3Z*aUy8<XKb7j}wT9rkmsE+_ba4nPi0K}L8xcMQoA!c|Db+&Z-f@~L}#qhSPjS9nf^lMc^l&!FgC`ikW8M<R@>xOlpYb8WbEhm%h=uT@3`borTR#vbvs|yfOcm%5*AFLm}(ARJ*K+-T-w_!LperBYcE~=-hS9f6M&l-kdlafU8sqGhI+7P>%F|y-hw5)@OLYi))rwi-x1An>)(;qVAVTt?s`A&LpbE1jciCb~%&3>PZ(Q8(AC3!}3wjSRrIZ*I)r2MN?!VtwmY3-)~Oe-*$FVs8kKgLsnF4fBB3%K*h9XXP^gfd?Xqq?X2Iv^#YgOnUi|2wu;9Uo;pMl0L(a3w-@IRouJQN;884%2QR_A)g16ZUg^J+fVZR5{%?&o#|5cEQvDh(S<&Q!lP`V4tD+{isdn&2~yqD|`E$k_pSCH|F@0t^byoMEe3tkzg7`0CC$K{Qv*In`#?cWquD25mR=`E5<P&o}uo(nc2%`QBnJC=J{SnIuZ<xGDFY|OYkPQlu4$P-jt*>l*>X@6{w05p8=QwfB_pc9Ujt^P{*@+Qk0+6wB1nXU&{WHO(NfTDAYclM87QX7q9w1ED&5kkdaaCdrVYIIG(cl?6Z$#l|jo)G8zT+J%%nB2a3h8m;RyUZ13?XXDc)c!uZ`?2CmP$GVE(r7h?v4kxY<cL9FK2-7pgxjoVITSNAdX-jjX<^ONSHf&P^8QzXulP~`Fz=W#faks#g=Wh*hSyZ$x$E(TG|ZJJ>plU5aOtSmrSPuXa?fIVICrrA2T{FDjWA`7IHN5LxX^AtL{@RdbBp=hk^*Z-(6F5S{a<uF`jBM!%->iJNfFuxwmx}P+ystm(<%xY2e`;!YzG3=sfj9@-q*ka2Y4>nyJ&&Hzya5(<WiO@D8w;GM60-^c{lacuBRi(`CKM9VgePFNj*q-m(NV!_YE)4D2(q7XlTJ+H}D4yrv<GFY?82%pjZ)^(?@A-_g`@Oi&`N`NI_^C*`c0$jADz>zJB*A#i|L*4dO``t@p}{3n4<Zsy;2;vgLF!qL%3{IRvO2*CF@0s@5lR%EU_>1oiHPGrvaH_FwsajR)Phtyx5WWz=<L`I;IqO)R4Bn!kP#}_4#~mcql5c)LR(HU!^du^^qsKT1B{4$5w{`1z_)DW7bA1!gihzw=}gY8X01opTP*t|swo|BOd^RG1?6$-xL{j=0fx#20bb+DMLOM6L#B>xb=3yb+GYuiP|l_#>l!$wCG#oUIppp@(+)OuuuMcJWzoE)KecqEtil;EBD*e+T^*eJ?1Q!uN!qV-@39z(T>~13Qrj-=eAp<GKzh{=%u2hSXxp}J+x7#u?QMB`&twUq_x6(vC3faPm#dH4dUHk~C94oh8su59J)+woqJk@wkFR8s>r>0sDWN(ZAkvb(dA6uEZJrq!)SOyl(oS1iUrW=39yH?&x#Lgml1d$tdCG_+euoFhiy8%>eA~c!b6Zi)<xPkfDfVsk*}QStgN*L88OH4`k{cwj5!YIq_k5YZmOZC7W0u33-cciQB1aE~Flu~|JFeVS$C5NU8P|3s60NFeXO)9Hk=IcNf;_@849k$D4eMnxs!`RfN6N8UCA?2koC@5@S&vV8NQgsqZXG63-okzKS|`tL=cw9(EWjXz_I@TT3o@=;*S*b?0ui}{Fq-^i<d8GFyW@;c&Ip+eJ(}1g;&2v9YXay41f=UowXZuPqS^4ZuLqA|J45}Xlx{o9ol-)$yDJWTlY0xjb2SRp_Q@keK9_Mm*wgEk#O(>Dwag_z=)oRG-rURveExrTJ)Y8t^7E1YBKw5ynMby(sCaQ0bwEK34HbI77cRJvF}~K8?r%2q+FBgDAB>D;1@QcfrmdkWA49%Wkr1LPPHI}~aeC(<%5b~kMdfN-Vs!TXd^m0|&bI94aHjgMTa7Ncpar+uGf0g|+Uf2cAxq4m_cVLbI?|$`-&&S{8Mya6&P^c#-kZ<oghpt|s+{^E!l{$AWnauvPx;)EK2gGX^G3H?C(Gt+aeKA)=i2Uj?o}nKs!*Re00|>HmnQ+DO4_C#l&}M!eq!E^Y@ED3$U9$mC|+4xm2oJP^h&CuBO#y*o+_MS6|e2?M%q_s#m9&gK@Y{wAQR_#`6<(6>~Z%hc2N>EnR=Q$6MR51ltg*VlM+a!Y_j3HUQ;?1PBTu6sf}uP$f@&@%pck32M^GG{F87fT+$VBP{j&#U0k0FcKt*}-!6m{!#<KWp3Fog6MbCO0MYxnz%cCdPy|I-RP9!=ZiBqeL6LhFON;1Jaa&N+y#5ZbGEAQuxG4(I5n1;|Md3c(o+2bu=|8Kb$pv~Be^OQ!Y-j@j_Zu5f^p4y_Nd;%zY^n>m``NB4La}_x<hc|jzvqy3Qj8@y=%X!!3F>kL5@`vgWMmT>(?*MbhXgDien>wW-c;@Aby0c!qE5-G#Dg<*m+>*DIU1$(N?On1v^t#qd_wl^*!x&}N>nc<vF~Yv#RrRqk`2=H=N9|H!g)L>nVX-K6N4;a>q%GX-4L66p5hIAPWV}8(L5|py8nMZ+SHq?-b^{^!T9<~BucZ!m{7y7)QsXV@f=!0I7~2WRK1Q!>8jLIyg9_F!a)QB)n%=AE14UisHjw0hi?P~b1(oD79tRc<KcKX9?r5DQTqY(;06*Co(Px4%^?FRFvZ~vWEil(00S^EAQ)%}0Ha#`Dh>KQ0%M-zXM@=kZyMxv{z<>g6vazEsljFRZpde%)wk$enT+)_d6RlfQ_{6i(IT_cQ51_>9O3}?4PQ(R$5h!265nC$b~-*;S~8Ztv`{B!BG!vd*a2#Fs8f&jXOcB-C5&r<)Bl_uT^7j1De)NNbAKPOy3u6Z7cn#XN@Qk6YgV`D*oi(RWwxhj%1_{OPEbMGJxxZ%B^xFLt=@(;lBe3(;OWW}r&C?5LjusiV)0Xup@%`I*>MC0#2W6wjXTfew`iD@kgS7GnVqH`N7qVv9bJO@XR6HnHOy0#BvK{QsCfXp<UU(LdGD#H8;23A&3eb)8CNDZO*%|}^&8S>NRxIfgFfZbD3$nKRUYlGaThb;;U25r3bxVn($LliQAbLA(cz0|DcDJP%AN?CZkTsK-bk{4cH+M9;?8{|+FsBB{<KX6@H<m?Nb><WITRTaXr|pcb+eT*vxceGc$80@Sm%je$XX!<AbG#I<eFzoK3LDl0$op+YE-;{i^Tz7`pjUGCaR8c4a9+b_=TxWMLx?OLagKXHs;k&U^V-yVeKpz8ImL_<65-}J6lVZXe^rfV0+^N>cR>&f~rA=khgY<2<O~4hbWW+qCy^>4bDz9t*aNNH?KFjD>T~|M`&s3Bq8?=GMTo}|JjC(>48Sc2NR$!K;zhs=axwC(WnC^EFRSP!!!O7o_5h{c+v5SC!N+~WB+u~B(FfVSq~B_A85M&XkMupTFsBaHYbu+6w&GKO&xLy?O{Jj6rsGMKah|Vm;s=qfB2XoX>7uo(&=h4CzvvVGp94}xtW}HPSEE#`3uu?&(#6-Ci(jr0C=mQ2+L41M_BhFe8;v289*qm;#Yx&FXE4(D?)WHOo`K2{x422kxv=uzize~)q6QX3kZ1%cYtp9k6QODXluDT1_O|<&}J0AQc=exc{iw0_G>9wV;KPunFUKj(toVw2I{nX+9k?=l4ab|QBPb~;9%e5GpP7L%`O||1B?AF=Rnas*SpQ(PM{!D8ehm&z`gKEHLcwbHyymoL9X>v^{%@B*_q<5jS|At8JehGox6a}=N4_@aDBUAKM}4)ZZ_jPoLgdO0;WU;(YXoykhKLLiA}_g3|u8jQ)4AeSFJjFh0#!^wHrD~5skp5jEhmpZ(WDVv2Tm><-MU|xp}Hb`pYp;hjD5a41m%FkhRei_)iV0gKE^N0iO0~q#Q-Ijgr+y7-~3SKk84OU*KE!?FrgCnhA~d=_9E!>QMD81H5>|+JGt$NLfnXOsw-_fDfH!xipjONfeQ-;wuZG@TKZ??O!3ybByu$%1LW3Bx(rav93_z01llGUp@3nOY8BFC(1$uO2pPW{V8R_h`%YC#)*(gdLx0}qQY<z743;*1w*d!%tB!BF6`I!Lwze(7n<UtkK`tjq#3B)Kw&KIfnN*bOPmqgh&+u40=q-4F!AiuuNzEHx%6_Hhu};mzYyO+Lode(YZej=n=uRl^~hpXPol#dKAUm9kQeH|uCLCN*!-wKkB^6aZlw4RA-Nz81@mWd<y%<GHe;BIm=X(31Q?pKe+_lx!xfqaZ|F^M5N!PJJ{|SG`!ENKBtPWpyEsEx5_8EQu&_{+C*N`SP|3*9${G<BMV6h&T@xxIK`KI%C}rv|t~dkkHyAsX*;oOgsY|i2*-`Gp6$^uRY82Vn(+4EELB|7DnOYOM$c$k3J8(Onx{tP&s3^Q$jTKaaqMR`0lrIYBx%hT18toaS_edIcxDBHB+c_jdQM`z7?zv<J1OyxKLjK{=nwSW+EA%6<rkx>NW3mhes%RHXH)<R`j1MiS3$c~d=j9%a=F^6IJYk)bxgW7iek??X({|TLxOmPI!@$<S39&6lw4jf7I)3$f$-t$=;aN-b4ZEmD>bNM3RvkMFIfsvwlHT}PilGVLS{#VE-+`RoBE?#HiRfy5k2NVwm6huggvggZeV3Qq*w9im>q6>9Y5!a;?KqsjZrb9}K2xkoA_fdrdXfnR?3oPM;1_KDP|VTzH7Of)JG+pSGHc!WD0<`jb4e3t&c}Nk4DTZkt+iAk-!&GFT8M!k|0^b!95>-r5DW7y&{%(CFPXymtcuuooAB_6|6?6p%<ICD9@>Gk&&hbeY{S)(VHY%e{mj?2^^cD1RgV2U1<KwILOtIg*Rj)(I~w#bg%As+R33&;g*Q)kgkVJ=<Ib&O0;@}_fcQK-WeEwUyOCWXSQq8+{GO44?yDFU24Wgdv6^gA3O81a;nl-`bXn1kiuWsQX2;>|US&%tHbMb*d-<fK&uvj&-nGt3O=rCWWS*`T0(_TcPtc_TQRMN>28iTV9DsU-KcG;56Xo?@mAN0+kaib~Ui)8yr2&gCmojB1v!c_%P0Qp>Z{xyBL72JFVvHEq?bFi?<(v$z_-US?&3=>;o%suntDP!(i!SW}$+P0;1_?qn?FGCGxf6EuJdc*2?s0&wKTw2wyl66;Mhh$l@Evn`Yauu*Dl7%puo;r^TEA(LY=^*PZ*L-276tqkkv$XEY&H7X+Qql}X=ba~Iojj;SegH6mU7jr)=}jelzxx<tyli45)tqo(Ez9(e$*R#yT=~=kuJ^t8ymiKH|JqRRIconXq%S;#=L;o?~J8;ado(*Z)-bhxi>0@5Ake6px8lpY7%8aieMkSF<psRv4U7+p7Z&ltR4bSvjkszx@{-#{J2!u{?^ZfD9ONb36eP7mfi<|G-B#TmYpv{iQ(Kua>7nwl&zD(bWGIXzB<T<iaBH0IOM7$eX;@YICYyWQcyQF7R`*yZUo<cvdDfElo$Nv3>K%Ggy1FPOlL<}0uR-$Y8F6X<Z)<h@_k8JY)dHmnbG!}xn|h8nf82l&_jnI9d39_iQ~{QbW0rZL>Yi<4UVMBTm|J2D_uXTL0HPyPVi+(1?L1NusBsg3XUn6<Y3P$WVa1ckPm#HQ;^B&4E3|U57j%NUrDXX&TVJAP4CDmt1|4b(d-s#pYsY)^QLi4=IK=)xG;lmqGG$l$2UMf(g~n0`F9AN$>GGJNm@6pa0t}?e>JIZ`A5O<+GtB7=K@6xfr`LIuG<+T1Bs4k)5KpMn`eG|<*bD~HC5pdM+=ODEP0-5(%)M*Eil_s31SasPRVGf;Xg?n;-o8+p3vJd+s2H?Iy5Fd-iPNh5X%sxn%C&HRlp+gdLxwJ!Xs5y^_<6#X4hi<jEAsIe2IWNhq~#^3{?a-P7ILslAWJ8^l%5F(jJ232SIO4O34&fcAv2+h=D13pK#|9+$yJib2YGdsImT0mO)2}vYwbTnwOsU0UbJr1GF(i*$jy1<p8Dnk`C(p<g4oAkc4lFXqHb)Vl`B^L_5zHIFtq3la~C^P?IP4Gj#>ITWzf1K57cBYD+QQ&*LTdD@jGnxD&kO*dS}|2PQ4+E}ae%5<2Ayf5e{7psw=|y{dC}Qnk_xQ<7pEo`pa9hC<4x5Xe89nLre))F{(f;S96M)frdJjjQX@)e-<nU(Ln)zRSi$)X1eSKOV$bpM}Nd33;@#-{Z9L_MD><kCyEO>vRRpD2DG~ZVVLoXd{dD&5u|p*Tch~;Cow`w)J01NBhk<-#{Yq&li!gyQwM-rBgL@36u6B2ggVk0IE4`v=4~2!s%_}5C;=UbxF>Zr6q@`+XH+Z61P)x)#if<bO`ncx+nK=C+ZJ+^-ayqE!QAW$r+Z<)PQS}gcd}a9eGmISS@9cq6%V7u`#U;txTrkDRV^bz~28lLK<w3*^?5D{0jAdiYrVt8yKJ9yQ+H6o-p`iVTx-JfS;tk4eGcG0e=s-?68ZHX6M{Qqou>q>QKjek2u>=-KVQ{PnYLx#O~1d$>>f1T9yFIr7?GqTl869gN@yO%<|4%jzunZY`&k&0JmR`Sgc%Bk&=dU?}>o$y2;SxhYR<{sN8O%JfJJ2#7=56!b(wSlhMmNd96GSUvGI3X!Y9-@12;tIKV1(cL}dX0|1b7V$YZXwS2&f0MOQ7>fnOYd;5$BK%vsQuN=;qYJZw_1oWN~qDH7++5Ecfewo)Pq+4YDf;y3CT%CU%!*^-=!AGXmYuRqYU*zVyJUJ3xk+HM%(LxOxq$|v53fv{xZwP{8GQ6ml`&b~IC`+rSv}u+M&&E2lym0O>rS8uW0CZcpIrG<?(y^R-9x^L~-WGZqSUCaD($I0FU4zuA95?dTJyiF#8^|yNJusQ?<;+!!f_9x3=SY`0TwNy2Q6_Q<BY{tsoHF$?%7(vvP1egIEql05x0Pgz1BvKfo%sg85LA&NcY}hST}%g<878+UB5*v6{Xl7-@z|Y&tVt<oSa2*fqs|8!eDR6`-#-)%o89jM=V(pJk-5MtRTLU&>Xj<a5z;(i?$NIOtcFcVNE2O{uEt60$)$oSfxs%|a#mETOAADM*S}~fuA&>m$I^!iMp7<?lvmK%wY-8Ieu?hk=sGW7HzSS^t7uiaEc&bCOecfQ6J}88{%QpP-u}MK6HX^v%&0(?^|Aekwg9mcoD1#oczz`Kj^D%X2Ws#~g=FBK(ctc|S0o}1f<T{{!01ZPR7-NUAJv0RQozlBR?>{vsYmIA5Wn2d{knW!%+3{0!!zdp-<oGD>dBxMdFmUu#SHb1ps~NPU3ZJ}U{^0JnSY^K95d>pVr&FPgLf>1K^*n6I*t<hI|9l6WDt;y9?2zISqn5cFJ)9w_d6bxU63Wm!qQ2yqOdQbiApS9z66d~3IeGB^!P?M$bPoYG%gVCbRM+FW0#l^adkn`*1Y;IwnfajS)5>1Ba`;;upgRMnd=d(c)zYY-DuzuCXnA`hI@GFX<k+m0XVv%TJ*mTw}%p9;^Icg>+A5#?NSX|y`+#AZ|Dud{@HzP9{B?EtL#v!b)d~jjw7xjM-5Qyk~}TL8`_BXNHpt^z_?a2Kw?Z~IqTC(@a6?MaY;?XMZlXk;Py<PU#Q_b?<DBY`%w~%Qrs3?jD7?XxhYrEQ90hn@4ijY_DPHB0JtdfO*?cE^MHn3wTHj(Eim+&)DQ9ac&aqmi>bq0?EH|^hr~sGj*2blC4~AWA-`5cJeaMKjm;|aCtA<RDoBtKQy|C4E_wo?5WvH!$&8?)O99+<tFBMeBQLu`SUM~|uaJFY@KM>`23p-?GXMa>!q+osEj*FfPS31fCVIfN&iccoRWDUkn-wdhnYaSRG(ab68;C%0{|MUSED}Ioiljy<U@?1Mso>MV-#OYnH+{%`PAU!X`4dF%LS3r?J=jv1Um<|}+L9RWhosGz$W3ccC>lixQEQeY;Tg^5eArRPQn#@J^g5NF%T49e?DDw`Q+&6_|C`&tm_i833zhQ)gN_<azQ0>Ni|wi3BS`jPKzZmGhlPY=2^F469AYqYNH{HfKDV4(rQC>Hwk<}50?R?dh=pK88dbkGH(=iYjMgZVGb|D=;5O@z-?_=GxkM%<0pLxtyj;k-li@-(*C;^<4!aImy|C`|uCy_R|B@<jdLZ(Rrpfql7hv=5?l#cwABdoR$s{}Bu;jd6zAg#oSt1AsY@VmGsi9bQvF!EepTkOokBZp<?Aa5<g%FYg2a`u8^bD078rw-$DNpADuMof7;=>xxF+Qfoc>Ajq3bwVSHlwC-wPif#Oi9P(p4zfC*VF>FFG-1Gl@WRa)hdn<ClI4UgztYLxO7rhHgSERSeT8d@Y!P9E~r2kH=l`xCeiZj7AgKOY^@SO&{{W7lioTOo%a{C*%mst@af?o^>+b5s#FO^{?jz7kM1MxE1;H%1&h#RLk;CDIaMV6nKMNStvzom>r4sD_@-l<#>s$0a2AhXilg$a;i434ssI=q6E6~Z7T^Ql!NVC+WwXIJCsf3$KVCkJPAV%uI7=@V%Xf=o`JrdJ8p$gJmX0<MQCF!h__a(VA0LYAdc`*MbZ6t%j#Dz?R$EJa!s-yT^Wy2yq@Vk-C|*Sp@Pa{_;Tr6^2dz>T0d8Y03@#_GfwOK7GepKz@;?4;8BR}ejEc{Bm(s|CYDJ;b5x80(SxNoB1MC_YI_!YqgZyk#m6aL1NS%<SaTM^>z_vJ_{0#~68Zh{pTs0c66at?{1t~bX7DQgPN5g@jcZdNHm1&V6AIsb$Xd)+p(A@$87YCtNI4>N?7ZOGuF&TkB5c}QKP*$S#UDd1gjH>|#DV?0C;ce518d<o}#BxV4lafgcJ}z@ku4(S26t?V!Hf$DJ>_Ox85L5G@>KBL7-g+hw@EB(%FPq!d$kPl2adov*-(I$be<r}TqPjuwM#QEb$o_Ld6j4$wbWLvO8!%Sc(fbMuabiX28L;aOZmv~xFW&{mdMq=1ebzUpye}#<bA$td)B7~9kjy!1j^tDnI^eE10qfA=OVA^K`r8eohOG({@<I>2st2P)laF3+D2p{Nyy!NrF1-M81CX8f@Ltu?p#pBoBYO><&6eEWrWHU&mKF$#dp7f^0c{@X_1O&FFxNlK4j99381WnnJSY&oB;_gcWD?nRe-$JW%$BGBIQU8Ma7+htoY|Ax+-#W`SDa)?r!q4FtZ!m&NTE)?ZXI?BS7b;+%rc~)eM|Cbax#zfwgpprIet2*ltKgH;=VV{3BofrHAG?Y=?!S3+U3t1qCa3FU?!l~!P^*pFMKMFrj(9<<A17XvjkvEG+Q$6YfA4h%JXrsL)3U_>EQH4G0nKIRFLm5yOpQ24kL+v1qmR0ASX{86Hmyt({|`)#DeW0qp{@lj=}w~AcrVF60K1o&mGPKm<789_FZ>tiV@PKh3uLl`tA7o%Kd;o@Z=5#=ysz#6h+bx%<SR^u)HkW8Bh<IU$~Im!PS?P$YrjwA`+qBs;gZmFCc-af&op9u8>TIqXf#H5G>9*vA#9j?2?@b0)oO(=V|Qum2hHTvuhsOY{&@0RS%a&sYNk+J;K6SMX-<6i?{fclI6BYddKbmm)6hNd7!Wd{R$s245^pS3U<qNHM@9z8Pk7<atsOj)*|s--MZ9r)yakH)Ri+5R~CX&fXb_D@KwQx5Xvfr(Io8T7*-dQ=O2Xu0Bw|4otY8eH)W$kI2#eOi4h)5q*2)ri=C-=o4Hm4d!45!e!i8_OT!+Xo2@*iRH(2P0BwgX;}-NJc|2o#8armKHg@V*q$QBD5MlC4Sgo35-C*85)<0q|!c0K$n@dz9zuDM3wm%Fu!U|dovBJhuYBQ1W0iw^1T0@cBn9-qp{OkWtoToP~VBzuDJOiR8vtOG05M&t^Qz7aC1viAO!T}{0pcpalYomqsh-~=k&6~-s6|Jxjjm!cE((w5J&Gib+%#J}B7wrS(dJ^MXFY5lKxlh@?oT>(X25Xrv!grT{hgatJZY&^b1?Dxv@1AhtoxL?WYHFrTS&v-!3|Jij`VYj%3(K+ht<0<xRQg-MgLX!Ryx4kjFzE_Ck>}L~IG}OV^Z}G)@yPBN1bVC>k`Y2A6`kCiWr0v-=PhV8l}wLjGCdW*UB{b?1Npvj&1AVm2f<+EGkoAi0`F0^yzWTU?=J*etJlI!BdaYhqA-}%B#F01+MT>C)UUGJd%rC?+1PWwG4U|<ksLaN)rKTY7Wn0PyDiwA5bFwcMNfM(DR%B}^+Ze5Cf;BvUy~tKh)}AZt=Wbubm5S=E?)w+Sm<OdBm|b<LP%P#jS*BwXtFf1+*->^J^CW;qj@>&C!6f(dWXwnaM%rBq!}1?G4B(il_%ihmWv3qn&&#wP2i{tllm1jDAc&GmExWE0L}K@ngGD0oMmdOdB)?rWs({lw_o<aXb-e29>w$TrimZ;ol(2Y$nS_lJWXzfNwf_id^gfWnc1WZ3b8g<;r2pQX`9D@WBFxe_AEFyV&~^8dh}6vA@yN5!X^Ee!eKt~c2Ya#z*(PUI1AFF=d=m7M_Vbl+l=A&4VRaydxSeDmfjCoZko!0xg!1zi6px!XWmX*^W2ET{^3ewQ(`qK(?qC*2KCAwrW95&C31>Solp7e3!Of2K+>rMGjwPNAc|Oh$m`}c7iXdx%(;!Oa)y!DgxdHLO9T29)$`PdUY3G2NSkw5s7Q!-6_}(GvuZXT3KLiXINVZlQ@N$W{&1(sIiEDGJ~e7lg`|#Pr%SA+sG^F^1H^3@HtqU1A^JIIuRAT~@q`xCbMR<BhB^lc^4Rc&5OIGbd1t(U&O+Q?5OsF|TJLM`t_jo0GzISV(&2&{m8laN)QT<d4y94d-n?(2QNE_1jXmOJr^GWJFrZKJm1(K$*72{`{h1f!w@j1ElqfLt0h6!&;<8bct<!;|9jNA?cFA>>&;f^`<8u9rg(gF%4&caQBWg|b<&_i8KM#HfF}06H4O@NYQ;QZVYcxB2QiSi()LmvX2PJ;tjEZ`$Cd5THFHxH`qfk*_EwF_S!jc1ucs$6311?X&gOfVvi*}+&atR)8<H($fb|;25FjgbwL>k*1f=pJAqLZAUhlJQ9685jho<V$PSoqnov|vBSRRHR`>ah|tY4IB0<Tg+tdnnEMu}<(RnucyR7t6jGPBL9%DYA~26~ohIZxWJ+B4iT6Kq>&sX6e}7v}Nm8QinRgVgf9W$pqMn!A(2F5md}}OUe0HA;C1e{c+yP@X332FxxS5Np!ta%enBesrVmD$yFG6E7nU?7)&Qu?p$)-M7P!v5}y0Jq22b>fNi>Rj{&K$3{(8KZF$S4H$aDoKQJ!>2IuWA$xx7f8A`5wE*^HV8*<nfGybB6ox`Z7ST^nXnxk4rMjT!EhITW<FZ<3?tL&QJEx~9&5pzzYY;e6v{+|f!InpVMX|{^cbZ>fRz!Qi^JolQxPUC?NBaYou-bkVIbRD%n#qfL`Vw;p&!ryj|dQCcS93xw8CIgIw0d|Xhw`I~g0tyH}7GtZ*v3R%J!qsvrV9eh!QcIjTPwg9SdmStVDTW+NWm?7$qzhq5ef|epxbB=cnU$EN715Al_Wt|d4%(!Kv@=ovJlm`8;Lm`b<?<C71WgyfB)d=;ijji=thEg%9us=nlG_oCR$PfI!)ebK4blRAdUI@q;nw9a24u98lhz(9X@IiBI6achmU*YWSJs}&WM~5i4Y#ug?IOd`8I<`FQhLxH=bfe<Kcc{eZcw^9T$gn86a-lEP})7@$2&iRw!g+4n8j1f#-ViT`62j0!kGov4yjue+-K@y9&{F;JA}2vtn^(NoTp4nc3MiowrOBwWwc&Y8(;)l!&_|FeiV=y=Y4)$1I#s%RlS{sMx9adq~tBLalcx|5WnJ*LzVbhEXiA|<W&*%pk&Q$XiBl_S#v{X4T)j{?FsHt>XC4ly-l7on5>eFF@-*8BvvN*-->?0cDY(76Pi<sNmBV-xf#w^Ihr`~-S-p1g3tWe<0TQO^Fbh=1t0PNshhN-JYh0z1cs;gY~NbD_M8+Fc6{xX-9G8aZ=*shDBKe-TOfIjSy}py3P~poH)Ubs5j3a1I6_4(Hrl7Ub{-ql=i|d$W~~Z5PWuv|F1>G41Y&|C6fI>|h|n$+W`uT}&9k%|n;kkwwwWuM0xLGLi;1n*hn_`Et(kpMQI$@iZbs}!vfE5OH()5h;>Wi^zc6#qk|-E{CH0t5;$rbNwD%JoXK~uwnsToDxiT$sp~;3?!y-m=o|`!YB`+8XQDc95@+8J=l9NtjnL(WRB?yRROPyv9<6(Z_R1*<`YlC=i+>nhKIcB|M&(t8OH=E;>niMH6Z%}H65gVo3hwxQ6$v95r%zzWr!l^T4Q3iFtu~VEPI$v|SqtGs9g8;o#Rb2z&L}I|ne-I;;-XjHPD-th)?@K32EC?R#Q8sc6mw3lHLk8W}D<IJHP`Wb96+F)l8LyUb(jyk)@l*OuYHH&!q-4_%3CE74o4O2G0g#I$d0?Q1k)-v1m2b|WN7VP;yy?(xAkUM%pFSnFl`xF;8>I89SLj0BignK#&UMXPrg23We%tsrWcBL+N!Z~H+VFAz2}0F<v-3`+QG-m7g8dYck3HQoE>Mi@g8T4}M{kflQaZ%?7fMfAM5dPR4D0YSK3nbtkx9T016o9E`P#LBO1M)=OvzPkl7}*&eqkh~W+29R4>wSnUpTI1f8n=jaj#6AX50KIY)i;3bgpWP$_pblU}a`ko|!e<aZ@0y8=sAMHFWm1fR@lycy$TL@lX(qlyAgNjTX(bn?eM52tq()_QYE2rH0bYWgDF)f){qwzZHTIr#`sQyfq%6arUlcJl&*nN*7LbN`_{1L{b*1GbyIVw6wl@B3Wk4riC=1P!{h@UAB2K-N&V$NkTvvQZ>QYRh^X%xo(jG5Q=LfMJB&=U4x)UGvF-Px7y`EId~YDG7mrMudJiMhJaIJuw0WDiE;U29W4xVK#mPwFg}(S6#I$h+7{~m!E(np$5mInZ#;LthFen8{AM%E=Zx=qq<9`#ghTd^dzPTkyDe*)t{W<n7FtDgX6+RBo#Pf0Mq~OUbrGWwKQ&o$i(JXGI?DfA#H@y;z1TNacC}?k!H0or<sfa~z#TuBhrf_R@L)p3H~^Ktp4K1Gs&#;F2>Z3455YLMK0LMKt82mrI+$k--$|_$F!gOKk`ROAhmw1bzTH`$1z=j(d?Y~LIdl6Ra|1x*QIDL&niy=UuZh#R{^Xq_8-apeE^NsO_2Re^K*LBX2L7)IZ<n2nQ^S^ih@<@BwJkYgr5MgX%6#e_NMMCBN?7z4YSX~*DqMN+XlnmW*{fd|E;1y4Vs)x<%+3R~$>BBG&v5y(Qn+LGvT<tmArILDl6wQfFLwwbqhhe1ZBoED^eUTOueyeS4ys{lF*>x9@M49$ab4M@TA(U?sEKxJd{gvTHyMUR(1LV2a<G_`pEC}5?zQs*IqqEi6%Z7vQ3!MV{NYi%nYGGiqP{I%)h<<bK%A_#L(K^2@}^)(Ar2Hr?Eky$6vxDt6xfSgCLL>VnL3D9k&1z)8SuTy&8WC~4q4x5wXeEzD!I!k8@_$S4O>cb$|U_-x=lu<exHWf1D&)e#(PGW*)L}+5~CjVf&yfyBmA8umW0<zy|~w$My}4IHr?yAy;dCB!P%5n&E0*HMdDmk=-FgC0>g2+0?MnP+1D5+rjUhR;e3JKcUdE$kv6TbT!eljQq&ksnU$~AU_LyCtMc0ZonIVA#qBDlh;YZ{cCdQXC5j;!evpNE9qkJwy>gOqEo|)plH8~SAcoUn{&1b$^rOq07uk7puv-jyR>Vd<vB39Hi#(-WCy*#cvB>MLRM%!59y$%|QhDwB*zy`~Kxu#XYnGYrCs-gxc&A9eM$>rpe^5HdfQV2y5}Tm{tlv0B=J*LsI>-2B?l_+%Qsmo8dym#jIR%fd&Kua1>Fq%t5-mYuMf?<KD|sxmNH2ZmCK5OiRVl_;A`;!<oBgw^wIoay6cxbsNyk&m(9spzq?*Dt$%(E&Bp%A@T5s(fqB|7XUopgBARj1A28r#c<`d<e+N5IjC#HSn1y}!B5sdST7;>>O6c+uAUhJ#vJ!xo}dZPh)#8?K<8J!Cx8>=v5^eBq%bzl-`KWSp#dVH>>1~HhKgDSNfhVTK?<gncCQ+@FGDq2AEOp<_e3GWp-ft64Td(b?+sRQhuFV^TJNLo|GQ5vpX7dVXDWi)*PV{}Bq3MF!A+EyOfX(4h#qX0uOm%9$0bIYLUD4$uX>RvKikpnlS*9lTq4DMLf6qYO{$Hge6RoAe?pSP{-fkjtrxu9|7?j-jOXcf#n7zn}lbhABr$n~e-^%&HdIN~IziV=E@JYvNOY>faSyJE!xWMN$VkO@S*05=z-DKDV^=uVX+^4P#?&>lV}G@s*_-@QERWy|*JW7sxMfoxFDNzmcnKLtclvTBk=>p<+fYGHrq5v01?jl13BI6=B5#}iTm%1C9Sg-AB1cbYm0Njq|&*GK~j+`R@cPi;kH#+B#{ud$a2ps_MW=i+@)ueG9)3%5jrl*b$(vX+Z}-4Fl6WYla@!0}v)SkuOvHYgQtb|z5tZL^YqUW~g9X4Gx8d!a#jqO#CcWQkskmZa18j%SZiTnO>*sX^LWZ;~Yl?_whc7OmQd)`k|g&nv3@Lw!Pe!m+Gq!OWxI>Guu&E?9`K;!+P5{^|}@NB^S=QeNCE!xg>r_9oPCVlt;;A5o0ikPP%oy0TXtY+yE+ZIo!Y)Hc82+x)e#;(zq&@S_}s)WKiIU(WXL1cb<360BB6Sj*-UbKW=~2$Y=yr{Vkku|_$0w+sL}G2OX)FUf{E%*597CQ9!<Z9I*RzU@zusgXATYBsSb0qcPy2xx$G?C*M&ck90czut<cp(DFBq)9RmPm@Ci=H206G_a--U&!#dtY^?XJe6+aXe1M1X%z`QaLE-9j^-I}Fkb*Lc(?OLu(1!XvhEAgNEI9#uf$B_&zbH{rt(&wy?_R!&q?4H6wrk7c;JmgTD^jADh)TOb8B}2!>|Rz7yKbkr2#yxvtx1v)CH%v;^~Gi6|12ACv7}CjZ41uND=Zg^TMzm|Jh_DLf))5MwHbfq`<YM`Kn>bF7W}paAo>{0UOn<tw)Tr-?IoP=IZT^jPYiv4{Bzdu11Xdf312);`4?dY6{JE$0C$ifd?Tu?OI~nuV+Y)oM5h`<Z3hc_Wtu0i#F6-#HOICB%Sp=^`DbQ<xS{E-Ws$+*)Kn{lRp24tAg$!@H%2=(;)J>v!0jO0xL&USY%EuQSx}{r%b80h9#oGn)^?)%rD1y$LKPx>0Z#J`{2vKCYP6bfklrQT3YtYXoM@koE`21E*bKF(P%x4RY^!mE{P{vx1k{ngrJVej;HFH@bsQu#0!?MnQeF&($EWXB<gYdfM~8?D@?N>hE#=Q5*+EatS~riZW%GuB|Xw}4K0}b3lRHVAqLKE53%CRWJ<gN#+A@I{C&gQ0yntBOlU8bGUZgI*R)Jz`I?7%y9h{`;g76kytpWJ1O*;%b?KTk4g@)1yTsk<0+CjujKyd5SUib9<!iaEM$JO%@uI4S;F=AW4K$+!8eHZ>W4aCq|BMD}I<pK)yzs)IG3^bXd%Ge;6I&P){w!#rl9!~FW7m%1IYUkC6v->F!pGAwUNOqen989DNJccPKS2vs$5=R8;*(wlyC?1prHg?I&GUv)-|ax})_z|>%(F5E8!V$E$;yJZm6FK_ZBR5SL$;yq>pbQ$Z9Tj>FI~aPTd@<dIsV-iUA~|PW(GHGx@dy|gZbaZ%tq79@+lwW{)yfm;CHq_Ac!hyRyk#PB~<Trl^c`zE(^qH8Q%%%APUVc_fLL3LnRYkU2wQHJi;@lz=%mgWL6rZp~2XPxq`Gq9@S>i6mapz>if(L9VYi$?uV{wqv$C#=V2@#iMg*AKr%tfiJC&q5cS+JtiT7k-?AqOlR2I9Z@+3>;^@n+v0+)9<nEc~c}B+RFs0_ARm$Lxtk^nZ!cZcfC8qZ;wMv*HSZpKvZi6haqTrIEZma}u_p=uEF^V!H7(ybQb<}#_9vUU%z9aqzZ0J8pvWJjLu!xh^9xE+*D#SKmbo>u5=!qd9YP}J0<p%{jHp4&?UK{QnEUCP6q5azz6#T-aQq9f3VZ$D}*&97+YOY754vhV~gREk>BI<#N7TcRh5`z<R=8Td9J<pX%<PU@xH`g2|$jabS5#;knEb5~AGM-c>kG;v4yAkz}-Qi9PLU6TfX$>oEXMAN!%m^j63bvqc=Bwg65Ku4$wQbJwqYe-Y#XJ#bh_2y)llEkl!8XNX!=)Vw?#Zrjdk~+t#q>ADWFbIoqR4+4k>W(-En0h$CFlYnlw=O=$v_s)Ny76UQEK$>3Jw5&_BN)QZg##J(~_Y6M^kEAdw-H3c*Gd+29!UlLPU@R@I-obPVO2ywHml+y5lO4mXUu#mj2uE@LX=S5_Yy1$frMjD7$^j?wSu)&q%B&F21=OTFP65wD5BBah?b82ae4s^KH-5cQcy03sC9$vwZ{j5a-=iE+-mJSHfc+QUV^YL-IncT5e{jHPMo?`u+HZlD2Lh4$-=m^n_N+wf-x39KwSa2_7%?u=%x#mcPzIq;FzWkx`=;8YGq@s@m0UT}TpLI-~N<Lm+vh;>FJB`>O#_Cbta?>$vh?a>B-xYfmUkH0`6fRjzN3zsBvY@koj!7Tgr0a2ztm3^j7+kCzH7B~2-V#i_0wN&=0UYv#aYvAXK3<1|HMMA!NyvKL-vz#I(5;&(q_%%Whn6y8=*lpjsDq<Dr+R8%(+6*h9dg^yoe;keSh$%P>TxDK`?n{J(a&N3$&Y5x|AXZ723J>-3$(6ofFP3?#x3?~ZF%8Rb!5Yqp3rhWmb7#>aMne2R{^D=HCf|8A7b5idJheqewecywcuuW!6Cj@JVvq-K;32PeGu8(SB7o|m|=EF%ziUHCTNGEVH=Y_u17_VWzJAP!Yi`h7b1sVMGueSn)rSMugzCQPF3SSUGb%61MSyao2E%U=+mN76@n$n2>^i}}KFhabY?8d8%=n=OA*i)K#KOKZlXjH>?W}NVydD2|qOgqt)P|tNZS<1PrpytE+v|RR=s-zb%_N5|3^@MbEM)!`yfFVx4{m_#2UHod@^i~(B2tF7DR0tVWJzInvcR)E}yXPdMI?jYQM=)C>BcxW;z@X6?PkpIZq_r4Vqo?Fmy~Bu%AqnL4Whsx{nNdg^de?Nb8q*~W{5QJ43QwMwJaj=B2r9BzK9iVp!c}>&Ks<r>gtQHk4Oux<1cp&w0YsK&U4)RNA>$`jmpYKl>WqlLQ)Sqw8bayYwtAY6iG!|De5!tA5=Gz0s|6848yQZ9Nc`8eH6bCn%dgY%VN5ri%YlD7$c#wM=v3lG^YRLLRo>Ms;el|hyO4Y8bD*mheQds)<n^YhfnP{&>quAjOo^8+Mzf&G6$FWZ4@k6KCiFlN8Ah$U;g)6G=O!5$n>pJEg30t|ArHxOISe%lL~#4!1$-oDtLOe^oY!0xdnha;|8NGBH}0*0o>eW|QnGigqM{2Ok~j@PsA@`f%b^y{auwr@7F!yjO-_Cuz6iqg9)@A8-aCtiXhw4fTE@`?rayyi>0mL^B3%R75}MwUN}Vt+q6CsDnY==5$>VT>FOTTz?HIcKXE&F13bA@F{qfh9e%jgK%r2?aN=XSZ`Z6jjmkh)-?)U?Vm5UwyLk_$_V}HwKQkSIY%rtUQ>G{^!9Q(he=pd1J;JqN3AV`d_u`1STkzh%gx9P&(027U>BmeU5b1}+wly_w#RYI-ZCyrVyS=dOGbO1rZ;I>UpA<F~X9VP~C93=>y=4yw8*(MfWSC6GC=bU+nmxQ6*LR2;x%a`by+~_Vm<pM#iz8A*5iCT6G3fR+>N|bzip~UPoWrDz6o>`2zxf@}c+BG|2C;<!*Y)ItxO09YbOih$qc$w)))JmEKe_}it*+6Fr7u3>7?}(EVng>?&VX{vKYD4j!;8%%R+%HapX-z(Sd`kr}#dH#)xwQK#S%&Tk0_hE$t%24xk@+vsl8;ds_!i!{VJj2mfM=m<e5MoSejKOwN^h7FO>}BcGS6qE6e=tyQ_vkd6s(!(!^FcOBi$^k6^#svM>Yo%QJ`1;QOXt`?TyoxP&gpUw}+sBz<kZKniB#nK$X4GJ|uye(~IV%hdVcDo_coF4tlF;U1JN@PTP!jJ;VT@w?Tce@_AwD#Vx3AfGakDSbJeC^`J!xZp?qqQ&`IH9t3kZFG9IuuUG5F<SzxU)86h%47ESF6~kgy$Utg`&CvZ{?XI&(6*?rE8f_zZNHOnJ7`4W(>Y!E*l{hKXY>!f;=4mFAO@?G!?2(y#Q$kZmx8`S=sLCsC6I4TGLsVH3-q7L-L!u3|NwTVs>j$ZDl)Pcd*Q;hF4o^W4j&M@+GpRsXqH0Tl+86~ZALDVDqu1k>44g$`AhxmtQLc{C1B8u3WQxl8yii!OS<q;m&k53~4XKvb{M>qMXTG#!Yy#|dDwK@5VJyJ#S~a)n07Q1XNW$emA0R=ywUg`KM`Dbua2>N4PG93Me8Q6!@GZzQI;#-rxzrp4(*-0xO+EbOIjs(<_`(P(GllPEC}9{|LDPDDA7TV`)io9<o@RPuANepN2iiPM#Eh#;{S)I+=*AQC9dx^Jc?U^@IK6^#aJ3)PCTL#_g>2?~;Q#`XU3kU4;K}JM2SDu{W-|i;CA=xkP)OD3A<}nmU+o&=;POxGu_O*{jH=)k@#C;<3}ITJP81kQ3kNFYc+gxbPLiS0qo;${7xg?o%g)wT!$&Ec$-AG-*TWQgA&}fSo)nK0N|7;#0KlET;MyClV#1UKC})R~oWkMhHY>CSDYYRvr^70@fbYr`eeDoB)fg`f<?NFGBrqoD`1U%2UF$yuWSR=&UsScE)1fR<3VA{BUWI%qAv^=w@sEA>mRY8kJg=z#1DcZZGZHa~BKo~$;mYmJsU&2DjH=s;ZT=);9BMaeFLHVVyHLOd<)uiO4%koLvOxKklkKPL#8r642?5&isZ@ns$o-1-G>{h)i5gl-hH;kl3#KX{_iZ{-;5r^F_^BDRj4rX5gEy0sR*#vjvMUQ8&56Qe3M44yWkn9d9+U+b89O@fMBIc|w~^kSF`~NwEW1QdG?ct9X%Lq+B$y$9f`7XmB4iXY_{j>P2EQ5;A_P4Qy3TSKi2d+EA=k<1Pe!CSjDDw34A!NWF(K=(0{dA0Kl>Q(?#a5gB&0z>A$WD2yp`UwU}NM0T$5#cQz^ZN#Q5C|Ru8@R7V<{xBCG6z#8={Y8YvOjn8f8&1mBLuM9*MZ<cQ>^A;`uFn1Y$Q6+%PkQVI|z568Fh*rVuH+!Bp0sym}E#sy6^yK;Z_GvK<;KG1O5j3jMQn{{!uVG&XpN{7QYC1Em|0!}qPdFhvtNt8fv<0=?ek!b^*OaKjx7Ka^vk5LAb2y7T~#@pSL%2XUhh;E9KZHC6?5<f35GQ(aglmY4j(_>bRf0iNYmAuCcoTqg)8V$oY@dGEe`?5k2dv>E~eox#y(U8TH0>f}>ueeN0<W4g7_3JV4Ra*>$E^Ma;*oBV`Z^5rWKLz{dMM+K)M(a_N!Z^B_>%1FgW*Dd2tqjg!j%6&_{u9AtI?k4j_S}bwXqTCNXP~{2NlejT^=_ZxP6P2{uZA&VXzP~WOYDV7hmqem=CtdR0*DUI4t7$&?|2H|&&NFLZC?ZnJigWn4{^bQnw-Q9#MM&2(%c^yT%N$J8;|TUNbyETO~Wnc#wDF{R*ZTGrbN&oh~AdUi6U)F{9J5z+Su%EN#K+DwuH~A+a6fD&<1+b-4>VQRJqMWqL*G$zx73fRp*vbp)O|(YV;{#yASg1!Id6_tm9gfFLF(CF>hUHpD4u0`ac)wNNq49%Reu5d2NEc2}Wnd9Y8S}t*Lp4zr%u>z6)_9qOCymT^f^PfATWAY;9K<HP&%di`5O|`<XC;x0Q6wnk5-U>EZrjyUi>_txl-P*r3~w*{9l^SVP{iE$#i3!ivw83_5f;S{d7HeQ$38|JwlgKh)IBUooyMvM(G_HY@IqHdTK$7;h8B^k*akbcM=-Bd!7$>o@aCzMtlNf{4RrsItJ{g&Chc+;vZut#idIeS|iwe>OddL$RstaTsIb6%O6Xsdlp`r4YT0a9BoHuGS?oNUOSesKFlkWbbLo7q{TdO50B+-bTh$OxO$H%FeYyGc}L8>Q0W)u_U+)<$jllF<W;p9q~P?kZ-b2XIC7xFUzDfG4zOuNp=aL@y0Y*i^!qLL&OXcyl_B%`mw~K${C9pot6#|09<8L*LL6IvU;*vgkXXX#R6ybG!-e<^3<|m!LIR(+!TdBN0<~HMa3$YFIC}t7|;DA`<gA7oyyWD#S+w6#)u68ye?P?)Zt4ilc{LEVA)Eoo^yiyR9cQyRHv{ohgHw^P+Zvqb&(p}4Ql%I>ltfmF~+9;Yae~XZk0k9=1QyFRi|o1mT<~r<ei1g94{NpLqu6utKlV9{O~fp5?)9KuQ4Dap=MBurfX5#=3uHn7d$2iLKc-J-O^F(ITz7t#M0I3<Z&gWTiA0ORUERDk0zJ{Ky33@h6E(7+Ca2?FRSMlrD#*ggA<LHkFL#LF)m~m+|xpJ9*5=P%r~wp!?>bNWpOR6GaE=;<NGJ#8p&{+;7Vo!*Z3H4^?gK;9F~RFX6qY?T&7w6)+8sVA^AJ*_Ud2qyo!Ok*i*Wn+hsaX=r238<B|B1T5T3f`2?o`)tqY76!#2HXcs5~L&ge#N;GgL9(GCg$bL&<8tR|=p<8eY!je=e&>>w$+!{L8n~5c`R{%kL%xT#^_0SHz<OAvb>j{6r=>!^~%~*y@h7VM^i{3p}7I*5sgUxn=sv({_lb|@_7ntIJU*0HwCc?gJR=ft930waHe#X3eSTKqgW9pM^420Sl0<P@u>=k16v%L=rmG2n~kM}x2B7a^;1d>S690^*Esow~Gd#Quc^V82cg)PCFuS_+5+AV;hz<`qfR17-pK1Sg63St*GY1naJhK-nfi9y0ioOnS#+)exGBDQL!w%Q!F%YVZZLBbQ7;Q|@?ulX8E=;(K1!y)6$#M=UK!5$?Lh-P7|`&-xVOekHP?QzYa_|e3~$kk{y!_W?s&uD3TJ40-xsbtyo<<Ims63E@sTEGBb2Cb%US(+lpUY#k>KpS=Orx`Xi)Nnr1d9G6?k6_7j$mts@>iHyu^J&`AtkeiV-gfv<x7`4Z+R4>Ohimn1#?VyCs_?1_jR&(&z#T-M;Yt$-vV0N4qK!e~l3E?-NnrTZhs=j4Z20+7qT`!M=*<D|b4OWr6IUj$&?Vd`_1_vRUlF_G;i@LTAPg@C@rL~Xj!p|DbzS5KVu^j+E(<>TDa1%;kwf5lzGVWC1AP@1=tU}7^JBK$U+%^rqSTNfF~G_vn4n-|a?z-VEJjk$TmduT9?~{<af|9XLR?>`3n>&T`GGqNdtuHt4xW6Y@afGcJmB5sA*LWn+BeDq;N9vEUIP<+6kmk&QXNh>Ix3ok<!`??J+1*3hZ#?wSVK9cTwYbAaeaAe`*3KT8j{7LqW(^l1=iC;a&k&FzC8@IVGPVIktOe$2M~rDEe_R-Zn-3Z2pWZkL_x&l90Yzd(xWgyjxp*Bshp~ZR2KPzME>y6Rrf|N6r@V1`o4YALJaY@Wx*3X@Yj)MjjN`Z+#$zSTu|Q~mX1{*B+6T$V|mlsg9qA#1f$=WFKqZFJ4oQXsDDP6EK=@m{q^@%?Hcn58gcGV5F`IC+WSHX{CyueKuIIMOo8a9!WgqBwliKnC$>h#_1nkdK!d{5HYW~)SPBTZhXo?GI-b6p|FOiYrd`xsJO!>@T-!@~Q5Tm#7bwZdt{;X*hbb2Zmkv-20C8RmBHr%@tL*kK!-u(LymE98A$!AV&FTN094sc`a{OcG?8dv|M8f6UM0?-s$~S@m3v#Pwerhq=LK1t#p*Qg5F^O#%p*fkaylYm)z?D*nI?s{T!exRkFV;uo<MvXA=;ss%u2>;yQ5dm<;uKi>0F-}WvQ=kn)3Kw~<{hL_D?)=1OV2s<xZ47;-C=KG1ajtTzK;Y$d=D&+`W>qrmE{>->@69<o~di7b|H(ge0M{e$?h)i5MruAIc$Ad{sW_}lIf+f4;mW5I|?ekZT4Ziygcy3ZmJ*VKt$eX`A3F4mTLg<0xonZVxR#PBks^SqIg}pcIrB9l<5u$Yn7^9=7$P6x=)_q-d!vyCSRP2yE3xPZRwb2>W{ex*TyUcB6nJ-J>4p$-}6qK?FXLgKlZzurai1_6g0EGEAu6Yk)5~k4kT)!P2r&1onD+5zgyNbY^5l!y}%rivsG<ftt;4TRPox(C$)j##0T>eJ?VFpR~ujp@N|#3Hn_QEdRpJYt_e&I0MEbD%uwh(Iy{_WFJwuq*|PvI<YK)^=@p*Mu-7cTj)FEy$C{;G%9B<EeR~CsE)99`H()i|7T;6v2~9A|Q!QdIhG2q+^z`i47JdSZ7Ye#LJo?_>fw-FDwY&(1`z2a`#EMaqxtBT9O`?AS33t_lRK}MUY>m+m*5P_0C!#`+qlm)?1g2q+!8I00pM%oU1aY#OhYrZ4Tbrc9h)*j;&I7K%V+y6?1hzeDXP<Uoicf;zz3D&QL{w$*Hys;;?WX&c1k8+pAhOW|hPGjHb<Ck0t*J+$p9!|$Um4X<B?<faNZ1C5;jZ2`>Yn?D#tTGlXrAwe_kb}xdzFY7a=4^}Y`S0hK>Mkqn`o3&qsAP+)7J3e*t;zTP)^_t?cGMEsU&k<HbH0QR@TqSoy$1J?3bRbig8?`E#AO7aei}@PWKQU*`!gbUrDU<NJtlZh|k4~sDW5@<#IFp^nlm7fLk7*J&qrX3EvW}Ud;(g!83s8D8fiP`@lgE`SMp21jqE2D#GB`ST@3s`6+-s6Fg)h9>MLmq~hN(7sv>CTN3#<mi*`XM=*)XuVfOXzf7W76$3c5)*6h}CL>zMR7R{`jbjoqKc#;|iiy7m^E5U9rPD)jG!0wsb3!tLQwGql5g_1bp1zHw@WxI9Jj|@KO3NF~n244KbG-mA(ed#`MAokdCL_i|@6u$d$1uxIUp+efCeO&)$iw~>I}IHf#bTF>)6S8xusMu?9Dxyk39AgRb6~@EN?#(Hyv}fIwn?j(;x#cw5qwFsdc=B@I~yK+p7VDT=$0DTSPUxP97nX#5#G#<n5CE!O=CGE(xGxNbhJ0KXbJLJ&w(J{F`{kc_$MRr#!(&USq0zkd-HG`nM52y+N@GkoxNCmOZcgqa4Jt@#XBNv^2|f-n6{|c8Y=_RTn%((N<xFsm_sP*@}j<BA;UBcMSbYZn|71~M#f*%-?rZS&a~Pppu~|HOaPeI)$3_n_sEer<W!VFC~)sacx2X;0gYY0pe+hj&`kcel@ty{?r(bh!wEdPrPs)iS-k4<ZYQvVAH&mLMso!B$g+JtYt%KZ^m{FM<HGztz!SO?Y@RGKEfokJ_Ysd{ZW9JMKgH@!quLyZM5xl^s5(JlokWemO{v%xc0IT9u6m#dgLY0;kiQGwRE(RH7QmtikX_v9UZh64@%07il%fOOQ@95I7~R!_&1*{O_4@hhfFFa}h>bD>M{P7{gKRRl@a+uFBp{o%OJY-8bd$ryLj=fXy>C%R)|GPFH^fmfsXSe4N6M<2ku__&o5emLCaWN&m=dUi$sZ|)$RIArl^)@+m85}J+YePtE_=Fu*R0thR>5>t4+$-0QvYRmf=&f1LVt20CKPAfSQ%o%gK)%fm3ZYOjjuZk<SPnL-b8!h<nG2tWjoHoz~zKk;;~Z@S{DF#t~oq~TK4VD5>ioLxwr@!UXEu%sZY1j*y#Jb3{+wO$s9qI9Vr^ABTk>Cok2?Z&Q`&8&ZS&GQne~h<S{=6Fu%U##M{`8>=X6yYfa;YY$Wzo=u``2xdnM})ngk9hE?Rvzkt1gp})#`61V;`8nklowJU82AxxYXaMOq<vn$g%hCN%A2}TpUM1jlg!}t4+IvVRO0%{?D3HOE&?-W1$Gv2sSm8;{yl<N9oSMZY9BJ-8|E{wC|1rBLNB1-MoPzxn{9XTpchUHM7_5n$Cb~4n7J#mG8P%`Pj#aI(>ATCEr<6^jtuu3`L)KlhaYXoKe<obXY3q?bHL)MzeA&;BW=v56vr5mF27H^0nawZtz;sC{UXm{73Y|RWq1oHmNF<z0V0U^*K<9&h%GR7nO+u2_h*GD)qMogUcr%MD}*H=xUq{=u@A)`xP30JLnC^lVB?kw=kPTCYp_IL9d5~V>(bA*u^uR{Mm8jzTHkTD)%pxmBTj*!g<D99IJqE0sh43zm+j1F{B4gQG=fnAT@F(T)`_h&=IGGDm6-WfWnl$9?wA_XPGK}t<(z+o>-hv-Z$DVWsGr%=dXw)9E{B8R8Jm}krXTgb?nOY9;8iCHTxXUhzb*RnV>l~;t=ZL%yI1vAU0f{v)UcT&m#ql)y1vdTbb<Az^M>yh-YY4~fEMpm7+IKdYW0y>gm$*dAOa9F(5kl4Xype3a)1}E0kTQ@I3NcbR_I53=LxPxDLswfmjG64n)4}V@5V_+FB%Jq4%&dj*RnrSfSp+Ic?k_?l#6X0AvewQ4yIJd~8HqW%r1G5RAW?iLI-NLuqHe&fu^M!G0WahuesZy3321*kl1XxM7lMFUbUvV8O`CJm}vC5aei@3cnbX)#wkXsEw82duVeB=)zmuS`%^KCaZ{`rCn%{Do`a57CAyP6qYHfg@?9RY>!5#^YMCQ@1nn;$S=uipz(IcI$*lH0l$z(Og$T@{UXIOl<p4(bk<HQ*eBh8KWvM3d0_Jk#k6Sg!|}i`IEJQDJwC`a*zV=bJ^FwV;#VY%fM+WDuu^5D42~BBivJFb*@bYD0(w;Ip_SBw;=dM}#=;y~$Qu@BW}mXUKUh8E_&&xG>Y$H+J>+nNAIqh>xtHHj0?~6oFgi-ExlO*Q(YyO~>EAzOBSX`q(asf^UDFTTHQ;fo*+NzPm=UG=V+ZE1Y3L`8;rpJjn=hw?yhv?0~oc_}GJmNVmLk{y>?So9-80x)_ce*)GjE--har<o?PAQ*NxfTv{~~#iZpm7r0T>)tD-fEY;`iRqnRVEhJsnLnFMC^o$ZCEqeXfZV{9KH_rv)V^p7Hq|oU3=^r#_cOHQ3f+~ARx_BzfP&9NdH_&YF5W@dV4NJxj0(=Q;Y@$jk=`?L_&)Y)Qd+*$98-0T7rKwv<;6<h~U?{juiL1B$IK22^Se1tR+-`ry5s^WYi=sgatL356S%KXVqcj*zaG}BsCNiTWr9hZZ#^yH;S6_lfYyM9cP=bmqIM{b(xJ}SI05u_G!4~F-JUDxq${H9>uByg&=uGR+Ph$l>-vvE|%meJ=lQ;+wBnlCJE$4M2$0jza$zE)hX(D9p2*}cf$&A;?#-QM6&<m~8Z1BF9KAcJz3R@HIOD^SX1Z`a?vFHZW%SWmZg1vD7I(CI(<_;>7ySQ3X5CK#XF|W>r^)5n&#YX9nAnW|iX_!Rx_9NdTH?Mlehy}F#qnOGI8qi0Zk&(e`jg!7J_TQiyG!yrLgqw>D>V)Y1%uS0@Aw|J+Y%(kkO6B0k$LhT3j3ok8I^Q5b?a%xoVQ>(?v-x0d<t>GeUu!7TD<1k<6kcM|C#$ZRelg&ByD5rj>u&v}Jo3p+1twqiyZz{%9vUy{;V%WY9|X#~QsCYH25w22ne@)eVv6$&k-@-teY5+OzHk*lCc2WgZr_??y?q-RV8O~Pdb`{EQ(4Vz6*G7vaCU}tc&6hHA%}t}$IkXd`xSE6;Dt=MgukNS6D7uR2BP^^^KOD8_IsPxj<|E@{%c8ya4eOILV~$#AdC3Wg{xeJsIZ$xngGZ!XYJ{t5LA-aCwdu=!CCS<a3KD_YF|o|#Z7vQ&C@^OFO`<s9JS68N2}4=T%EPA^_BGxwvLKz_FKpcvD@GCI0@<%UNqvg*S1Eh|Ks>Vu(o&%Cy>7Zp-Zb|)+r;^!uIqbZ>~v^%kF+mkH54JBMnDrSCaP_Hp7HFCkv!!1y3_SLiHSO>p>>FaT>`)`$XPugpc=F`?Fk@=)HBy8&o2c^u+qYXm2MlHjdYCXk;9tU<NfKEIJkVrv#A4k}^^d)7_Lb(^*Rjim?e2EXqLsp%6O0$A$@S+0k4v(%73;w0T7Vh2@qSN`(DWfm0viz^V$vhJBYR6}u&9Sa>fX)q2f04BH1u%TtHt6vKfHA*txR53-$KQ`_mE%43*jepKV+q}~Y{X$UD|qMXnWudycC{9C)&K3H<!hvXNMO0XaGEp19;p-WO9xFsf2ZvqktZIFP8Jhc$ia99GpuDJhFXw|#|GpJ7pb5}Kt0;aeUT7KL_VM(V`2tFXfpgzAYSSHpZ`gX#vZ*2*<?NDg_Yb2??4xN7%OxOn@C%5|IM+<ollfF?o`coZ`taWoHH&=wuqa3k!!S3*>rq^*C8^!RMM`lLrQJ>(N#BhVk_Z@90MW1Ev5K*!-10NB9*-*!2Ypkz!nAFQcFO}>SY|C9vFF|!C2K*a|6}*&kW7|iH@&MsjG2W>nSkM;>LG;DT1=FiOVKX~=9J8R;7o7z*1C3Ehm$rnIplKJ}649C{`Q<=ACpTf^)y!K^ORU#i(UY9q-2F@J8^8qQ;*RT9f<7!(#8ao$?Mv<#&S4so&Zd@i<XUW;AwecbM(HPZ2FOy@u<yNByv(|D5zDN!lEzqh6LoR6cFr6)+e_t8T6Tu3ihHp26ulUTz|bIa@~|FUpClKhX1=b5*(=>5KAi@<f;bu=4ZinaVNg$0D7k6Rw@Fvgl5?vH4QQed>b)y#Yri5KuP!g#nlT1HU4oj3Od~R)`|MeOsE_SMJuyBgAwz(VlSjT_dzuzvClhUy{h<*coc)H`OfoDHK|`_A#<CQ@#U#(h<;OWSIm;$<Yzr+D*ezZhr;IB49QkG4(CA5{g-snn;<-OIut?uY{c3+($Thu9e}!-=d%{0y!_nW<yJ{lFUv&i3#DDStEF=r1@^~9Ti`A61kW6Kr&qSmMmhY-Wk|1=b@YpHa<tUWN)A<W1k+&*PbxfYn#&C8_8Wur3EMgNZ<49L42k4f`6AG{Y!eA<Cm#LVRb7wi#EAtTL)Sv&bhosd;ikIQ-O+mwX=J`9><&7<5+ER!4+$#f5vW_$5nt192gPI4HY=rw+XyH9_MS8mc@JbHp^)&dn2K0(atn`4~KSjEG!od}#!SkjE>K*Q`ZD~`~n6lWn4fSm{f^ii-4s0xwpzX>-x<c+Ek)ZE72DLN;{|mg2w^f`>a@>6Ifgws7JIe}gJR+Zh=r;kK5hDqNz)PuETp*@V5E#}{n!~AvN1#~^3MrMc7>DuugAtIX(QE<p>hRLQ9EBMJ)&LJ5z=Ls3ZS#{<PY127A(se<3FzKnrqKd!>Zna&SGUH%@NBNAmujyh!$xw0KA2h2UvbzJ=Nx~-cc%gUM1^~*vl<p!_jz_})z&}Shbi7d?zvBL3vmo`XcLr$pV^ltF{!6|pl$UOd+MMUC55}=%UnH1a7lc?Ydt1g&6RtuSXQ#$z5r8ID5i*k=r(!+?4=uEBsxk0C85m*+t_rdtaW^jh<=%`Vi&KN+N%(wLnfQ!{KKjc8lSCaoBL<*YUo6C5dc%O7i-9HoHzL;gtO}b)8yk|SqE`7;<!JG3hBm*VVc8n?e(OgafSS2yAhlb*#}>bmC!5P<i9b%sqQdV!}L13BG`#SG@k1bw4)XB2YQYCAW*2o35LN4^vWj@C2OrpQKBenkXmV(<O{l-TR^;>x5(mznI?g0<!5b|b&Zc$^8mwD1333HOP75u6a+P3ysN;Bf1Bp+3Im>VQR=;$pT!~<n%UB7ZUHdE1I~=I+YceLz>EluyU&cw1t)FA0npnLibdUwFsE1?6MltH(IA961b0cMl0fLpuz#%s0a-}E&jC;vj%{T`KU$T;1P#S2SJDe?>q(pC^et(WF~y2(X1wS9A7-Q8b$c~)twq6ml9iJ@b@CnzTQ3gh;Fee}&j*>-D1+aSHQo!}<|LVqp|&g;nR<kdxSub#R^zvVjUK0%2xH?kW|YONb$wYaJ<1zmx>6r<6%O$-HAuPz-*ghTULd!a4+T2ht(+#H_k(5vzN5~kCg`rS$RB9486rq;f-Ad6)lVVeF=w(|)WRU|NM!5DJ@m^f1;p<n^TD~L4s-|{iUB6bBqA4CGOf$g^tLc0fI%&U(zbn&oG0y{QL8w0J4ftfM5*>)<b{V3>zj5-MX{->Wn?>a02L2TQqO7vF9}N-O)(A<8u)g=%B3Z9gqlJQ-2x;;jJY!ekSs7la4#s~ze7PnSHYD{Dsz2AsB1|1YZev#K>{f1HUTs;wkl+mFJ36blZjc)fScUxZP`Dp{O0^*d_9zwhpas5Fx(r|+nbVhk6~@9cx<c1iIpZlixUP~(OJ~E|2oDMkOK+O6b_hTgbWXAz0<amuP{x&vO$4e$OPqitUXDHr~n-fFEkrlTQ1vryI-5cHR%k$Uwh9xh?nIYFl|~y&~QA0Hsg&!0r_1ni3(0bbOnKCoevwuJDlEOZ+ES+fy^O4-6yXs(s?>~?j`F+1=zuqkcAAw%1%^E^!*mE>J98d;c1FdfLE!s-lKAp)AQ{r`ho&4;iUn1vc-ob@C%s<$rT`P9Tc_ot=hTaY@{g$qqT1EXCIjoSWe{fTMWh?rv;Px`c7|V^i)5Qah8?y(k)iUg}3f-T!x$+cU;G19EFIwij$`1zO5%9gJujvhUWqc?q+c8_XN)<iRa@J@0^p$u6i^`P!`{K1ytU7Szbwl*+!xv2PMq}TcQ5q3qwW*Jr`nM&t@&jC>(rHdr^SNr^bX^Qs{-%@xU{2kU(aQ{u|aPUMtO4`*1U?KL3=opcLxW&~b;SF_*r!jmWX_h-io2FZ=;x?lRUT=K?ZGuLWe*hGT`+6hsk=z7dhe5foqN=By#?c&yvFj(6w-JH0A)g7Y&Gjwc0`vB?qdxnHT(pP^!#l*9pWU<^uE5vEQn-G+(-BRb}gUJORxjk6scb;`DvbQv2mQ=KBcf_XB053+s2C-YK-0mxjUJ>L}F3GKS+??+#M!w$Z1j5mUkj^b6_BM8rVe7Z3FIH-&miBD$0o%`VqJmuAC+}{d0>sq&6MeBD;*pcchw=Ny*gqCW~*tf%lXnC!Pu}bzpL52i4^+-dVL)9?SsXXB`H5#Mr%E6(^AG8A9!Y|Zvf|fZS>r6vE4W;9K<_i5tG}-vdjL(2iy8-|+!B@YbWaxEyHK|0M*Yc-|uR!A1LXQ777lYdK?<0VEgfigogTcuFm{=!@!KBEOC`wmA<t5$hW)_dDDP~`<4SKZpyw%Cn7{$~AK(I#p695p2F*QnklPo0m`sh7El<5tB7m8r58~@Fob0!G)recaZ=3}CDeO<#CGZ#zONmYrOlp-ktotUA|0FCnRJ?RzT2s^-6UV!7?7slsEQ^Cf&pCAKFq9Z`1kw1ZRTyo4ZB#^fq*ohlO2fz<|;~`8F5(y~*hk*@}n(W)XEl>`!s^Edz6<&4Q9mD5~u?#1Y5nTJS^1NQCA0}qj?WPcnd}TiRzqg$Tfr1u4+DIo|Ps;5Y-ume5Q?QUT*-0Eut)@q$Kb4B`>Y0jt@f=ZM^}?57w!*k_?1gOJ)f0K2^6h3as-l!zj~tT1T1~qfDN2c>-S^M_&LM)5=NmusW+@nLN0R1mLe!S4g?2n@5@bDK@M%Q`_uHH;kdrtL(5gDGy=<4=i48}cfNl{iIbftG*6RXVzOTW7M?O$gFqU}Eg#zZ3r%UKE0T<vdf(oMNC-G0w7zQ1t>*6y#+}h=Yl2+STDw+F5ThFFU6GO%fgiz-<HAaQjy-CV%Ys(CB<<-DdQI)R(44><%629dFcB}M3xpr7h)4oAGT+9!}6P8MQ9<lERn3W9$Y15=G7?NqwrD%a*6O)n9d?5&CI|=RifxEp{DC-alPZLo^scE6w(EPf_47IS%RVW`M5r;Ixp+t7it<3Vnv$u0AlS<7o&S-@KoyAyMJh@v5DV<t=-K~Utn(%PZ_WopNwpxl>Ky&&Q0fZSVOX5y~Ypy|DGSWW+cT`X)$Ql5mUwoF5i5_Xm&$}#Kjaz<(E<Ttd1GyaK8EO+ThWLT27k=N3zP)f^5qw@@WpF7q=X+i((A;iSAjJ5k1ZWNRt+Ez%K)--cN@I0N8@VqdN9`);-R%ssPWpyRqaO8<X;h@ujub6ZR-GtL=8j&pH^elWRAZv>K-7-GKHp)$POG~<SiMixt|d0;z}cQQRhj@!fCSN#Vsu@u4R<eGSVor?9=a9dDUhsf>~m70=33UNLYWZIhw{=-MwD&_f`3^Q3pNMVK0`n}k)go$4*7XEUq?<((d&_3)5XzOue-5f^cGuQhSgtL;^B3TxytWmit^EM#&GG19!|a?^7J%87xsy%;I$V>wjAvvm@^G|S#JFAF`!@qMSV$SNghqcO%xz%On-R4^Y61w>__8O4Jh(c_cxbEt_<drMr~ijIDh=$FNe<m#N9&`B+rP_?=gY!{8#N6CAY=x8uU2{JC9r_K)*V}8O>-mn79Bmuxo5rW5QpJedBUFxJmn3maT3y>8LT<goUTFVt{LyM{7dXjtPM5qJW`j$sm^dC_B|`cg+=CHAOw2FW%5!GQz5>I+uwS08BgZ2n>kj9TG0f?>Gu5pideJfrjSv4kr<jA!BA9GFdw|`=_Sw3m-u)f(;15^_&QrL8U*iNwns;S>iHa7}hI#+nG+9E`>l;^$S^xBp<X6a$XJ*gla~{wbY*p-Z-FYG_2@o`_<2^UC&q5FZJt?#e8l*s_!(2G<KSazKVy1m$Cqt4xD#%QZAYYWLg6mMk6ABOEj!R-6W3&Y-!}k6opWKoiy2jK;MUu`f*~qBG*1x3uA;N%f)(IbQY>P2K^at7&k@4eSMj7AKTd$&~`z(M&Kt_(wRmykwyG~&kIKFfC@lkDgA4d%N4yx791D&%lyB-yd+i-yYKG=XXM)`8l3t!+nI8Da0J*Si}gHq{i!Aet>GyRbk$Bfb1ci9WEn#S?-69fiJ4ZG<~q&H?5JC>z_UEv9$En$fvuPw*rO=XLZ3=Hbq!P#ayh(cjeNJ-bdBsFR|XNPky!W)zGGeBndLwMY5GD6DPplNlK<J<QbhMzWfVjED{Cka4gds2AUd;Sk#3;%07Q++HXU^IW2D0&$T?K-{ej7BQ1#q~ahxVx3=g>%X7M=aP<^Z=dxdh`#7%aeE3*oWNc><(v5vE?uMpM_c6qs_{#l=Eez<kAKHZ3%JrP4JdaTXEA#BxAO93QG(`D-e`O)+^6EpgD2=El?R;N0z0PH}IkSOd}%TWu-EIl#x^|SZRh&~O-wibFsD}_mZkyrtaL44QT4stVcs<jL&ve$^vzi1=(UnN<6WgcqeRRN;?lu9fl3|VBS>F^`0vo9Grv@kERwFvCdch-{zx|HmtF|d-<70M52FdSrD*>7Tva`oVHcQ=Jrb?w|8jNFZ*Z!T9QrPRfiqz-ll*>7*E(N2o=K1r^cUX_h5ELd79`7S^^&b`Q@KAtq?Blg*Df^NSiauBqS(aT5%d?rZ3pnSy;jqn9f8qJEqL}?rrbQ#^OA-^p(Ds<SzJv|MU0V*#gsXToN;=@ZDzULwgg@o@Fa#Q*{KyuSssphw=3a3f4kD!QwEy%R|ku)6=Hq?Owv_x*$pe5VWSSuP<i2O%hk&+w|I$kCvfQtX`IJ5CcO9ea-$b~NAp=204vFl|-c$7MD`YK_f6=ZHG--$bL6UE9St6h0aR7>9tP#R&L<axAA0zX16H$w1Js-xduC?sK99t*BE`*tghK_*kR>4=MGsL`Jt0R&7I{+N=$DP(5{uK%KskV!QjZB$%cEu37fkIexTfdN`dTn;$^v8V$av{fu+e^qRJuqR+F#;E=F_y0efjVZ=R$ZlF7g8zT{E|MTpN|{oM49PSD>~4jsDkxNh)d1K4+W;<muZEDa^)G|sda0q3O4dxOnJwL)Mu!wix*&8xXHA3>PD*DdL!*PEz_tWpV@w3D2LfP!MG3$JXc+_y%~NrBD5n9yY~7|u>8#aJ!`B#w^<x-@J*6BQ^2a+VDJiiCoKD-xq@qMPAS=q#G5)iZajCPzf6f-Gp|o%=6UJq0Ce`>b87b@IjO8NBTDx97fpFqI&&gw1An`%ZNQ>`Iqg*&&{n%Q`$-FZ2Om=B1G544V>)6Dw3s$iU5vj431bVY`+2tM6pOF|%mYJ+AQ&Rz>XE<svfs{xZ5_FIrJ(W-Q`PpIY*rg`@{Ai*kFUit#<kBdPNE%s^mlZPNIi*rH0jIQ4xwpHe1$8zS6#8(ujM1Z~wk`Tc2LsUmdiCz^Wo8q66r39^XINmiRC{DEZDhL<6_F<Tu!jTD2fL*3Z#$98ha}TTDh`%cW$PzC<k}RjCiS!Vr}uKIel}kNDr5)QLIVg2C5CH4{LU~V%7lc+3%p`OPY`fNm<SPNq!UU_j62~&2$u3SOR%<rOaYta1?s<nW@3yd_JW7+`M89Ien<mb9h9$?_CY18TwBqd#hD68s?DABB_d*BR>?|5g0eE}ER=_WVzI2G)Qz(N;^3HSt=4U$tlC;@?Y(I9&yKL4gJE&>T~gN32NFiv?<j0P5ONZBh*q>}q-qEbYz%Q82?mCS#--zdIIU`y7ZMWs@UJnZI65*m5Baw>5zdA$_axFzt3}=qWgv(xT|V7k>gktDr{u}*Bu+<NP?rhe>=$P(d3R~}q`!;IiRI$tB7Z(@<KqQw738{#T=)WxtcX(e`uNDGLLd)^fscZZ2AmC(NTUg#jy@}k$*|ok^DsswMa3gUl+rPAbT-}wrPPsy!1^`;TxP)AbOnJvmex*!j1YrOhk_1-Tt6F5>};f}2<I&HRgN^;wpM#u(<!T*$yBS`x{+YAY%Ltyr^@24_uc?s$W7m2n4=arhhk!avQ`LZ>F|zDwB@q6)wEhw)g!~`%(5d(=he*AWcIjD*Zns(?C19oXY+{f9=&mDd;gC6FQ=!r4a8gW=8wIo$t?Tn!mQc5o221}lX8pcUg8{AUZj>Gyj62RavCW6>!_;l0g()>M7lRm0tg5Iqd))@7?TJk!gw?kiIOZ#bAHHHSbq_CN=t<%z8rQUkB59^WC-D`n{$7=Mkb<96`kV-b&?raBja~5gx2`|EqaA|P7TR;3;TL&2he>!WNq86y@)dV_T4ZrgE>^9jb^1&Em?Q0iHuxPf9i13t@q8D{E0#1<tPHn;rWZIMo^de%j8UsJ9+6;lB<F}qTLt-hUr8C*yO&0k0YwbHUvpfr0BeTwyGqZ0?K;IOe@jt)_$*g4t)HDD<u>InV2Z^Mzlqe3Ae5(_}|3a5yyn)kq{_+<?H|ZE(4@LU1lNcd>EjtOuP&y>>yQl(HtnD%&uCRmOw$Z0Hz889wbgdO$a06Q@2;?+8*4G2#1)aNTssgfJ^mA=?v`BI(AN;m_#0@sdS6=trY<0HnYSc{2a$gU4UPqN#f>Bp7g)7=ye`A!hGro`~XZvMyk@rJM!GZ)zN9lpeP*o9DD5j#?T_TF~-^ZY0hV_Fd0_g)CiB5QO|S1EAS*9=lafxs{_VqLD-4rK)f2`ThAAI1;K}Qt^cU+r)w`!Brzsav%xNKHFg!KS0NbcNUL#&dE&dDE3jq2{!9g#sQhbr0*J{cj>nTut0Nsv3XbH&`-1wwF&b-$E4Uz)hJ?r5eaEKz<QyV)d7BHP2a9;HOhR-fE~QZKh5xfGagXdsL=r!{<9ASu{?WbbUiEiM!O|WvUy+e_FuF7AqpZLSbBMKp7AN$Z{>}kvg(*xeePIlm1R9tgm!&8I3IY#)&i=DL`UG^g_@dO|i;w#jasaDAQdnaCt6Jpt77P}2=I4BCRFvhHvjC%Q`)R-l*80}eo})MyQfO72Xhm^2Yn;D6^GMk?lf`qrpH3S8*o7o~m1~T4clo`eY-$Z`%RA{;3$6Z1B`?UGmSa(>&c-j^O{lwv#tf5Y%U+p{3qI?q;`I&!%Q}m>jx*)1(@E*#W)jrmF~x+^&Ys)&SDpjn5_75jJ_0B#CwZ-_jicUf@X<EMVIQFdfOXziO2a&+b}x<g4tlLWlOf;0jLE7Y{`L)Kpq^uIryIItooqOTpd3$#epL&{?-*!FLY#cK-~ii%9NxxQnITe0E`i+QkM!D`eHjV4LNw##T478!n6yIYM<Fp5pmM0>@hU=s+#a6-e=Ux;2#sO^eIVnly#YL?qtD>lnz#F&-Me?6MvmLWq!a*AnwCc~ii8>K%5M|iX$9M%PDgt_r_4`I;c}G3Pyr)`uvJ~otwbX=c~&1+2E}}_M~$^-WB$E8d8!6muOKQr1Tr>1OT|uvtzA15DyX*s%&*p9#X+4WSX5<)Jri^Z4RLj{4frZS=gOY)qr;np>=*`w&xx3IpxYs8uemLYYAYN=TxrtiBT)qj_&SVa<rPCT7Y;(mC?$V0zTs>nq%VS|w=d$pH4A;?9T}EATDGOzFhA;g4Gr!QoI?p1+iUj~uF+A<Z94UmovbMS80;c40>bGEh1$wGmH~V@|9d8u*1u1b04<OpMYQ=us9+mwp{SP2C4DKOJ=aLfu1tV7&rt^f{$m%qp^#59A-@^mx-kCWnQ&m3)*o(3Y1pQmHU;9%F3So1{Jm_D41tvoO&6V6&Ib!8Nx(3hdrbwOgXsEe-8NzLo`kjQ|Cq~U38Yq&>sDHyNc&a~#WR?Fs-(CbffH9`uyBkTn#x)A!H}4Lp9HxoK=}8)a8zW0nT4Po2cMrHaBt6@6g%(`{ZjWKRyV5x0h+EH<JlFaJf^R{$e}!u=*P7+=aND0CFW8(2K@Pk>j?ij{G=R}XaS}~1%`f5#T3vDpC6iq*_KvbPdxbQlRP_&F{}WvTd1Iy7;7X?3}l&$N{`i@fhJ0!`C{_;iZ}_iJ?%$Fo#HUGP75Xq!KGqb9GJybA*U$BfPw1Ihkg#vptH#-O1P<vA%O_ImBCcFQ5B=OL=Q_CRBG<!T3ceqOfH{JY5#&{{7lN3Bnn~5Bp9HO(B{EF!3?2MZfZiZgjDnSuN=?)SUGkbOp@XFAJH;ML<ucood(WI=LiI}SCO9mfZBw^7opfZ-T4v-Hc=V;14lEbpCwC5_|F!oHfM9Yu;(WgIksbCi+)#<jUf$48AE4K#RHpM>eID|=q|Y$6PJ|>vmgK6{ER)ek<s)#cCH<)WZ>oE3ji0D?sQig%Fxp=EjQgOu#R4{rlC9)`Ya;35eUF)2Ar4sJV`OiEOU-MOF^Q9inlOp82z06^8!|_+Ekhk37jol>^k0vk)NR(XDf+14F8h-L@<Z<fR1?qO`XTd%t04R7?^|Ir4J58qO-+NpKKQ6dQf87Hx5Vr%#KJx4Yct?Vkb?80oh9V)`PgWsFWq^#_LK8HDw3>MuIc!ImN3EBZ({eDv(E-HADWPYS2UGo+sgHbD1Nk!ds=+y)!vOt*J6p!4z+t7KA@ZfqX`KmG+l{KA9YbBrGhJ{P1N1P%ws2I(CsUt}Z{kp$A?P36X?jfWPeH5{YLz4Ccf(nfI&(=Fj<#9H$W<RovLYLnNiL;$?UxqR_os&WiR)#$+5WBv24bu)-+72Rt=iQP{j65mt67>;a?HIm7Sm0#9%v6Q`}ipE6rvg>xx0e61z@ir}2cz^2WFesQU{nEaTf7_PK0%AnR?L=!|OkYquc!B;kY6<`)vyBavNywn%C9+d=zj7dk5%@XgCdPNB>?acrxG{rLI(x2iP<UupZ)6ry;SaIrR#qY#X`%iAo4K>O{g}Kii{dAq(x46S2fb$)+l5>2bm_|d0C{EO^1FM7#zb)8B{WaUR<|x$*=l8ACv=6YUhLZ_UT0us|1XP{F6_7CV5f!j?`RF{Dn~TH+jAAHIe$h1j-jB#gTFWm?#NF^8rM2&VIcKE0rttW!Dm!jfr!gWzcDbeU2pMp+mO=bvr_!9yFaZYjIdH^DYwUTd%JfzO3;JuliQ}W7w&=djWl1RDMg#-CM^NA0(;vd<FVB8;Ject9g#L?wc0q{~s|GnPbN2DukJ87$Z;KPy(hJ8~z=*|aIUN&OO+db^+MHcsN^|-Q;Lu<|5#8t&cB)+8BaF29mt>VT1{EHmk%FUyA8k`<5pMFSU8B3MhoOkp@Mt31+M=Bc{;POVrN?rLoTxP6N046HVQuV*jA`w|4pKr!f}-{r*q;CrD1&Te1~c$f)AQJs7Sgu^Mo$D{1ro**kV2u${mG*}npJ)4Q9h)=m9U3_Bi)Pjvc)r;oqqvQ#*&(o5VvGWsV%@qz+x5q`!fk1aO;AbKp5YO0!O)Cx@8Q7U9$)AmG?(Rf-c?5RBg}~_E1wsz}w<U%LK}B!JUZH#F6@$XnyMD(+Mo|-<k$Sp(kD<Ymw&TaL+dg13(wpK>BSg{pnANL%mvGiRvumr38BH<qPU6Sv`YA%GMn%))j3ha4A7lS6La2%?lUP(lW|?v&C!E2L63B$-+X_1F;GP_gHxvobbcqK^x)Hn!!%!+)XOa^+Wo0`MR%V!1y2}CthvBhD{yX-7t33hsBI-VS&aZ#V`++rtqP9i6yyQd0k_YNBn<DL0P|uQI+qw6dNE}IGaFR3b5O$5xOo3+Q`p~KIXy~yf1K7v|oHQ>g;lZK&l5uexMlff;J|lucN+BkkEAw*zP)S5n`M9zURI9lWPJ79<6`#y^HT@`7s&G?<ROFvE+F5mp^4{&oRIn;nBR&@YoGW7GF$`+l8hBmEa+y62IicOKzqvsTJqpzfiL#Vhqa+3sIVTAv^2a)`x;h$qBWX7YU4Na5{({l{YIg_AmdIVm3l!%#aea1pV?wMEegSDY*#~)GO>ime;~$E0DRnqb~wz3+%84&mCyjdAYq}1|y;4fW~2mzpFBRkujCr?KkP#So~r--G<t}Y=Uz{cE{`2Je?v6)^>x7LRZ1EjdAyPb2hUv0Bs&gw`2l&V5A#F{WoVOhFQ-pg~D#oN@}Z*@QUFH2ls8y1K!uh>hWBplh}rM4~6IHtiQu^if9@P#gfvR;>554YQ-`3#1g<Ebs5ZufI38Kz$wP?H355B#(jb|R+>Yta!m#(ZKL<D@=#;B^;vqZl#)fD2csU5f(qBe1Y$yLeXtN)r>bKc>0qs@<V|V*S#nx!8FSGO;8%nMTlca)wI&>>X#=;~om1(`Be4D3Pd&wPVAqM@q|*l%%k|WT!*ViBp-03QGFCA<$?bI6paRfHj8oJq6a~rF;Jz~G+Td|pmUIx|5bZaSwjbS{!wB$CQ#1p3CXr2|w)C+J_ad>-;~m|+wBq~QR+Q?pZK=(#3XgO%(<&9@A;Dn-MGD&-K!z#J<aGc+`-C`}9S^Wq?>I#!L4ml`6K)?ufLk$_j2<zfZfRKh0ImPd!ABLzdZyQ?Sn$c;HF6GoT~Ib!qk<JGmhe`0-aIY9m8qZxFOL>A43g*V$c|N;$7txV&8w?hy=|VZyz=^p;ACRUR&P_S6DAF4|7(FM^#EnHK3iRsH_H$DolVI3nZoJ0pDja^_IL@!?5?+k&z{faWoN}jUfKVr-DTXeD@We_pX<c+_(6zfxxqOPTbv}d1{0Cg3yTJ?V6w<&ZjD!D-T7|>cj<lUUXG_UQO;j6WsykYP6exUw+R7@#UNSMb6i;id&He|X}tU3y20#W=JiIKMpW)At!Qe|f@F8=1jEpo;g|u;Cpr;<si&&SO=E!5`A~v;O8lu190`gjyV$jUPhP1J$o9Lgyxqr(W$xe&kcdDdK{75-cH&A!l68`uJlBr2&7G&qtoGkk=p#|`v`8^?%E^UR!&253LtNfDjDxaB%^x(63H{FZZ3)|8p4bPv95O<B0;7ePh5pd(dQYMnTJt=qDPuqHQ;UzVU=<&!5AL#)q9tn|hR2>Do@PM#5$dq9CAp&KZ=S*!rEsZU3XGnHu=D}}0weVD;a?(5FOj1G6xrw&^0_h2<Ysu1jR??dPdI{mv=PQ7P1?c!wH<%=Y~z|8u8oJ<?557WZkL`~PKRs#9Lo@LR^V~uSn4A*g%=P+tQi*_HENbNjlys(pc#B$GDyVIaCR0{{h4rrk9~W#^pON@jaA*S*6vIAtbf_QWZ5|^0<!hnYyDs;(LV%Sbsfsm+|Cb_7;vSmw_uXt)sdr9D)No%h0UBgnPYoyg3CZPL!V>2{b{bn^&Q3xIxj}2%P4BO;DD9^c#I)x5EvqCj#Ff%=&3f6LGf`JW5w#5y7e+}L|=Ws8RF1Cy-H`ZICK}Cp;KD<fTUgCbN|Kij)}zR?X`Cub?lXE5F?nSpCF5jm4<Nwted@1FiBos%o#KJAu?FgV=HqDq;rF0Ry1QxV8%~Ole~6fEi85v5zS=4USCXYg{l}Q#<qgQrj5ZA1^nPBQ0JEFS%aCPbCk<YGprz@ZSZ!6Bnc3G)+x-@%F7JE(TmXfSb#huMU+T<F>i*|!#AKTee=R&E)riZ-+Nez$yt??jXmvzl^X-1bo1(3+Z$j@$JY^;|5pKjJSnJ>R-T^P6Hh_lQ6;lw$cj$i$?w*KHd>1JxYodxOjCj~m^f~&N1dGN5QUT@E}sQ{1_z&orHLcNgRhM}NapY@F8DJ9X%mLnkPsd(pwK=Me7vk)bfAt>#h;b#5ZarPp7f=mvDS<CjBpdcG!#WB3qk%NuN&cY5hRz8X|w1vH27DS9;iu#%1VaV`^OyyQT&`CQ*d8>V6j$nN4>$F!&9~1Adbm2uYTimKW^kp7U~<f)>k3ILLCp{wMSW@1Ds(^GGa{i`~v?{y;9fOVJLqa723n&`^%P6$eP1tCo-Q|QNzRK-Y04wHn82*DO3lb2cgF(U&i1;$t5adTW3~raW_jqw+0>l18b@mqB1}n(%9qX__u=6L;B!J(zR3Ljz!t{lbBIx8#H1H4L|_M#v<srcHM_uFkVM4^)2b#FVs&VgoLorjSay%{Lusyr{@UE<=_Q~)`#i33fyuAU%scaQX~JC-s_t4C>ziFO;*0%jS>XrGBcV{a|%f6u?(jrcFkSRiZ{nPQZi)k?)|kWqC1MtXqv=*@00qdvonY<$^(2@#rjz>d?=kNVy%va!_aFg>itL_Jw^9>ll(JLM@aIH*4+}@PRpm2jW@qDR<SIn_@5|i>5JA>ZHFI=&|MB!bc@f(h-nkxkNvD^30G_J@B$D^`JtCWwIskylrLf{!J=v}tXjF4|HZSfHZwd)eIlDIzWaXZnywLOvq;vrY`8UX1QYD_*9FV17V##zEbn{IQA`>bZJ}&3yOgBdEUEpNyz0$`p*lu1{9SRzV@`F1x%X(4WfdZQ5{>Y#Kp>~k0(e|TAQIlh!S4g24HO)YR^QRzC~u2tGxlDd%4eB@MSuau0k{vKqq*}?V%1Ge63df}jhi4=DGUCk?le=__td4Q&={Z9dY{Y_cqCHYmsgC?XxXd`niZY0gD&7R1W5xF)?g$ev)hux;bDwFIR&Z{KE3q8T0L$fc~|+(a|EfT?y@UOc+=TB_Oy{gTcB>xrn4r|26aQER>6TY3%LDr1B3lE<+_N)=!pk9bHbtl!Se~wUA$$9BusU)bY@=9o8KCWn`Su9jX=pBs)jI}GP(UuD|e>}c1!)h0e+?QR~DauBj)ksF2D1)$)rvmD)^-GF4>XMHva&FTx-zHV#tGGc8&+s+CjG4hFl>Mu98|@GCr5U-nOlg-oC|J>1xS~&3&*Y+xD=#^ASeT7scMpnyyBE;r+0!XVhrn5n)>d$SCQX`Z{F~w;5n}0z>hM<7Q(*zpH^oz}UdW#xX^3%^e#GT&UY=EfhicttvQ=pQ()rmdNSC_Vmyi0K+%@h*}YIC&+yf8f80!Pr8~QM+Z2IxO>5LjI9-s-Jly){CV<!P7q7HO$yQBT<^0Mq-PcBd;uZ(W!rt}4*b99of^fGFYcP$QMHee5N6bdg1`(VjnX3g5g*!3>wC%!hQiGo&^m3$W}6|b-`vseSw}U?JySq<D-Yt60C8L&4~PGafBd~aOogAYYF79S0q>X%7eR(C@dCWpvGV(jFqtTBo8T~juaxcv=esoAQ%TOoRqJXXpfvI@jK~J7$l1Kn)m<1_>D?1j|4#;0-7ffNPMTRInn@*)6(PU~G{o0B%p$?GZez%|3!%&s2Ggmk0+Ts)4UBXS#iN~AJ9IOg7Sz3`WjP?Xl6)oAEQ+CyJsV);ml}?L76(pWYVN)nTjVtw0CaPwr`viEru5*`ZS}y9_<~cqqdfob^#U=&Jy!+q#fq^_-qkEumDsUoL>XJuzs3~nDVRF3kL+WHGN`q)p2jpI;S&43Y>$W8FaB=hZPAe5Ay$dWpu=vULfhs%MQKbN@{903wReJjRS{&y+WwNk*xsz_>h8yF`%4pB*QUAlV|;c7m^-YPMQrnr?yN;*7~mRDP|)z3fVz7g5&ya<!NKgN8gtLj>#ce_fd#>j31eDi|68TjCxhFWJRf8GD5@!6Bzt$a`Q@}xvBQ7M$0f)u+v_BjUoAW+j^e#nvL)T`FcUX@XLlMG%Qni;p{cimS#0aSAmGu>Gqz<RJa_-spm1*Rr7v3bw3EXE`L-4`t6LV5#?;mp;W^a%89S>OQd`s2{8g=<DhC7g`KOc1!c3%y=MW(u5rm@kq$IZsMGA;0m1GnzwDgigXHY;&%9sNF+2OropplB@d?g{v4cTN*5PM_z079kEkogi=P(^?-$6*V&n6A_P@SnllRYhO<Nu7qM^jwx@`w~1ffxz}E_%cknutZ_wG-zOxJ`Xl~@zQ%YEew`K)Eq*%JY(`ULuQ+1!!GK|Gpx;d!bb-osHD4b3OlfE9Te|%Kgd2z5rYU%2zyF*NmPUZ7EQ|TNea)|kS8v{8(HJW<H#$U;1A9++&5|%@%gacc;~E#u~5|afHflYg<Y!^0f?IzU|Cl4bzaUPo<Mkr_XpgvjYJ3+Iys3k_762@SlpeLfM(1-#M_M_r;sf}IT#F|8T)xW?)Fo3eI78KM=-Mxfz;E%uIA{bw%a7*?40q5_%zUNUyiq3`7TTUTnkKi7ujbEf*ZSrax-8v2}(kmz|;)wt?8qASKu=P9))*pml5s5c3!ucn}gd-K4SNK^laO{3f@en3JQhM4zFUPCukTk3d2ceL{8<+R+91;{`zCJ0>gtcqJS@Y)~1`+Lj*3i^aF2pOq}ln;SVo0Kp%=!nYBRo0nA9Rd5~l1Bb2F?hH&}SlB_^~K(P$)Llu%zQ-pchK&#<6tJjoN+liemantENdHc=Lu5HXE%K&QujyFH#yfK#=eX)e8=*i6trIDQ=ZJ}0{acnjZX);`n*6-AM)m}dLZex$YWyrh4;K-IF8egRd5<68!J$+}_aGkx8U&D-)vdNVehrVW)j4c+lXa_EMN$l8#D@g6YEda=&-N@mjel9GoRZo3E0}GlA2_78P(smPfQGplwa-H7}H`P@nG~8;GMbS;PD@9LGmT!-C37p?igv`Thx-ghvMd(%lZz%hWrQv3T)*8&wGGw(Bb6PGkDP>3bp|YIqmLa{9utIHs6`(2Ov=QCfjy>W-lqQ8a>`7XGRN&@n(XR#|MT$YSs8==V%yeeO+hKV&z?;`PX<~k`n|)do^or^$&qi8OF#g1+ui}aMpfT`~OwWQ#ttjS;sX0O^{5%~GhiXD(@CE_{faICIKVe42O@#@(`aq7_9lEz3D?sP8Tu*7h&Y7;_NV`-mmG#JZ7tqtyO%WCP0`&;c%Cn2hRLbo+yaalfr2Xl;$m-^&{f>*#;+b#W!WV|<*vi#^vZPam6+pFy2_vNZC<{Kh$h51Q7S<wNQ@^C?IY5HiDkm%4r1qSvmbMPpjYfmd;0(15EE`=>l$Na?)U1P!n=9-ul5pxQ$kpX0(M{A<YImUBjV<kBeEDC7d96nf)FVq`Ko^*aIDlrPDAj!SRRFi0T?!aR-z(DoLtD>HYz#FV`j11mUcoP5(k3R`5f@D%0UUAu*H5#!39oR%$MVP2ysRh+ACxY_P=d)0%qww-Gw=13W;2L$p@;2~O%S(Qr^qGn%xhHoNmp%}N8m*hu$s<A&zER)XT3r^L;+;6$x(bfHMdr6(NEkO%@E#o@ae+~$5?z>x?U?Hs3L*N$;Q2;*YM(kvwR=`|3rE&b2Zjt_oA&AK$tgi{{f<W#a{&8VKXU)5`9F;N<C=ke?();8vD2tz76`!l9lt<DgN`vho2I{(oeSG5Msyt!|hJ7)`Sd8hviq>T9GqY`5b2swsXPoa4Zj=hO(hP4!t3-c(S=mKQAL8$>=Y!fvK)*g7l;jFE2L<kd~^i*9sH+bv{sXtR<5InD=d|+a4fkH0u$rMp^{l*NB7i_-9CVVWl~*y9Ac8RcBH&eq~?h)GzhD0$T%MgIZ&s>WL=+>_sq!S$`+A1@~4<w%D+{J!G*RYsh5$i|R0~)%Gc&DHa$gD{P?yxIMNMw$&gM|F4Y249uQjYhUj%POEV9S4F1yH>wO}N);*--e)T27HRnm?L`$u5suC0QW@1H1nT36FM6Y1lMA#zkU$jom6UkYwov$%%qjb^_huakmzjxP>d{B;q&t&>2G|`s?NJ~X0haTVrMr?0`U`9Ugc!AF&rmh{xMJhnIIM)n53A-Q($9Uu9Te!-;;6{#GN!!UXC9tQav}2tFd;>vfD^H5tP>iBMD?}}O;0FKlI%jPk1T6NXU`F*P0Ugkq6K11dE@kv5_jm~3pNPkB74Tcc*wIK`0@Ngp8gSZlaCtFKmKBYi+id`trKLGZo(z)Lql;vbd`g<H(|RlHrW5i4Z=SVTINowHKf2PXHr&7F|C))S{zgG7nF4S6vnnTiFbY)ylo5<d~ZXf!YOmEL^#pvLyloD<rg=r8bwJywdmm@rz%DJSyg951ws#O8x}i&Q84gzK0`w~0JS__I|0Vrv*&3LuAriaY62eUk;J&=<_nJbK4Z5wj)r4K3^SmeH0#yn1zCI3(0?@!fBP8fD6G>My(3KLl_faYCAhUT?PZOIIzvm+&G7XyASRc)w5ceH`XP$3o>dJ$69I!b?S1`UnWO1Tbz%&yN920$!784%F5i1=%P`!q{oWD+@U18mFd~*Lwn|6t;M5qijlMD?Nx@lG7^qqqw8A+bB;a*uESNM0N81m=>VGyL$|vW5L#c-4w&(F{&QQSbQXY8L&eI}1su<C^{Cdbqn`PH^y62$az<P+rg?)VKBCH3hjFlgeHHOt|+~ArG5EWC212PdY1;C{Zx)sF`q@kgiR;;xhc<j}US<e}H$1YeHBs(I2uB@nR#8j29ZaZp2@_cx(+-m918NJ%+0m<SNE#3qMH*>*+fy)m`O<I=;N>J1gT7L(;Kd_iyV!6<p-;#;(X&2F3|IKG%x5jENlXY7J0tV5=D*RPLmJi3|)(8y&!jg^n&-o|zb)w(?=2L1)(Z9e~ZkK`c`eH0Cb?9<;%8c1#qT2;_v7SY#>ULfS63dVL9W|M0J#<6<4CsHbdeaiLf#yz0HXI{e94VX<5;WriRRgP)h<R8Y-%j6S6o#T8v^C#ImYD%(LA*e??cPW{He<}NZS{iisYo@350dg!R&-T3x=92{MKPCsdTBER#y!l<Btl=N8wS%|!pE?rnAp8*Gq{n*H*z#UX=d3!&PMpmu`RqZ#P>}Luayfx&g6p56=m=pYhMi2hrq5H@6cBXOXcMMI>gd|ZCbi>V~WP!doBJ&StBn)LLT{!$~>hLzB~fiHgBO>xneU=Q!Dq8aG;Vrpk`kuH8}?Gh#<6=2{%6{DTJ{s@O)h86bT^Hfx(@<RnB}_pRRg!F2SkHoO&Q`OD;08u(Ib_C91(LC|uhB?i~H)v}Bw8vqtV@+<PmYYZmAbY^+$dYD`i*5;y^%&`-C*ojtC7vRxyrqR3{PF%MTDoHw%J8I89q@ax38g@d&t%&58^%*bje{ko1PHAJ9Mp+1EbDE_>{Ok<<B)&WVk#EKCwPlC$<_Sll?(k-;3hbH|ddS9JQ&*@HVx|Xn*kl(}bR{)A~F*~D2o7B8UH5)^%9o`}hE_`-Kk!Uci7Vb_x#v~Mip-<_3)1LS-iU`0w(ANR=@WNttIAPvR@M-U2?iLJ4r+qrpU$s9Zv^Nfvi_c!-ccq<NuRy%LkR3QZGN}-YC($PjJH|N-%fV!25VF3bIFys8R8DXwgtyGI!}cX&8od;c71*>8^M-lPGLM`fDK*I7OAEB4=FG>B)x=?Oxw#s5ljrmzd+Pl;u#YqOIF%5fJ}RfYQSK8c8!~A37yJDiv|)k3%EYjN7j8F%CyIfkgVA#L08+FdG(sYk-G)kE3f^S+lR6McryodOJZpRtbW&GFgYH9&cPe;=#dp4!S*(>F+>yEzet<)y7p{w-C{i<`l?rqay(=mD;=sAlhXO!uzPu}Sk0TXc+s6aIlL^QLKEVqw<!880OSZSqnl_T0U%g^Un4NX?^UdyvK!<jR6o?9}ef3J?y$3WCyjDku%{(WsCGe3SIy~U}Rlq|>&m7A6-%5{4B^dIP+Ia(%fXSeE@Go&<h5CdvKf-klpoc3f&Hm-Aya7&L`>t@O^M7LiNi_@g9hX>vOQa#@)-N4SY}P(xN<5kko`@BKg)O1+-T5e8NdXYb2a`%~M_+y3LX=?lj8n=_r$FoN`_Cxz%@x}Pygq|MHLyc$x3$B!6g-;TLJ(yZ2~RDSOzjg6*oDNb+dl_Q+xGyJSi70x0WtyjTTi8f1LkC8KmpS(7ycb`RsskQJZ>yU>sOwkvMvr*{Y#N)zE96R&|*VZ@^*t`_&y8j8fQlv%^<H?xc0iKrNekdWY8p3rio8+l+^&#yw2(v1WyxkIdvb?$W8Vx1p%x~*r`Mwe&We2wV?rxlDD>Lx5EhZIiRptV_E=1)$E-A&q@NFANbIjj&xcd!iq34$Qum_U14nW5T#F|+l7Cm>};~24_~9>U5UK-x7aQBpoi`tx)a0$K9Fg2#?seYM5efJgSpsY3GLrkKHCzqhnOY?xB<n&aCh>5h~knX1B5J_Rgv-ncaI}fNutwH+%Q#mcH_a1L@P$h<#6WYxVvSr@1o-sY0L026L<^aUW6^NG8=f)j92mt%Rv8JdbSnAcCCvj|Hbza?)7Tpxvme=QnJub=BSNob$0oC&?SZNQMU1D?m%fdoM}pU6>C`g{4W!sJS(MUwfs>a%ij>_*IfUWxcsz+kfXw#mQnuhv9f97YSnu#s@|E>swSl1^uWg?aDHK=8>nCac%!|!=^}BdUVpQ=c-7jOOZj;v*A!~Cxfkmh&$OB7&!!J8DgA_1l7B+yXWOoUl^HaI81Yp5^w>HmiFjwa?La_%a@o@m%n$)+Vhbwj>n_`%;!zE6XoN&XsUDWsm*526mXlx}j0(iO8gUR`p{`34lBMybYfPmxsN^OT9<najuMmqx)NMLG!%tD%OCy}t7O!oPcrgta?i3J|Y3p;v!d%do%*+tswQnsLJZQ5C#kvtvBTBjal9bMS8yGOQs6I}Z2`iYJ2k{3t$G=8>dW#h0wg%79#`Egu0CNJsYnSu;>ArJqR%#-n(N8#NnJwBt$x9N_OWA7ZJCrz}t6DcF4?$Gb_>;dfb=6ay+5EFdg}q^nLv>hRx+&BAfG?EusEDtt(Nq)b>=LaiW>gSA0Hmc{?RsHw*dj_)K>9rXmfZ1mim~CoLJ49efz;%IR$Tyts14}+o3}|oL=MC+&+5aI5fl}rT9!FBgujBQPKOYS*wjPqn=m3R1*hgUmA3EgA?>=s{>ATIM4bJ_#LABzGOdLlAb5hW`^v_9=f@o6fU<3icblc}#>D1++z|vw4Z|Ahi0qytm2Kx9$R{2Hl%!M<yvKqa^+GI__TN?~$SA}q5eZm)ARQe_qEEP!FeDs$HfvFkogzsnt;O9=JijIX9R4}P@sEhwri>Txq~xO0`CMdhDL*z`7Ks|P>L<f{Ls^pb1dRS<r6}U;IX;3b>>l|3oy$;8i*maByCUrJy$52LNiAQgGkvcs3>7jR0qu~WR*C_@DrPkaaVH)(nG@zcv~&zsF04=u2<@x>0IJDQ_KDrf{=g@WCafd<f%nd7c`?08>h$v}K3d~&t{gc#X~YTqSjZP9jkZvUpQ&I(m&2u|Njs&XaFBKb(gKI@H3P<t!?2#5%_|Zud^YPS?{Z7`6!46}XA5;6a;a$v&iKuZJKdQq-{0(H!*#xy_stAcEOa7`cyQLiwq;Dz%`lLv{OC&CC^-S3EPDKP4^Sb+%Eq4q5>TH>Wr^b5=Fbl}eL4|=ZrQcjQd;sSK4w80O!GW;CkX1#lT>;7<Vu488@D&#A~)6j2KPI`$p1Zj4@Xln7G5Ai(Y_Hg6_`yC&aLkml=DdWgiqk#lT~jm$(ZV!A}wO~Pn6H}akRPgPl4pN<pwiNp@M|74^PAw3K*bqV$cSFahk)rELcBp0TANc5eLR>hpTdC#G%WqWOnD0K`aKIU@k@U67&gM&Ro{oR5zZmqs9Ah%>66tQqkM$4X~Ru*`}t%sDk{;=_6T>-Bf_DqpeH^Ge1L%sC$Pz0AdpGQbt?#m<0kZLb@JkVB3VfTT)M7t^<ErOYDZm?@9}GZk?_n@{Kr7vCES!!td%Te{O5CgtJ)1_~3-_g8?nMbUzEr8D!~u76^&26MuRTC}$7mX!0J^7{a>0N)>~hDe6;Oc|y*=#4oYh$REqGbVj0-F<(87|Ko*)B(DlmG1}XO$Q=aF<moR5;s5rt6Cgji;5!}78bR$W$bwPDpEE8d%VN^iZs^kGA)HKi$<LJYT>+5CJvX$npN}h)K1C@PObXIyFnd0)zCxQH8Auv$e<bh4cX5QS>Y3eS4kif$!GeCrpACaouPFrLq?LGh4DS$^Gq+1b&@NPvY7z+%fwKm6%NNp^?Q5{gYbR_H#qfx3B@skRuEfe@l`iVBne~ynv~4l!jqU4N4a2@Q<u+K-h$&Xhwnv9G?z>CX^U!f_f;?wp9W#*EIhE;6C?=Z~*79Z~p;WiUF5a!8kjLzjd)tzr)UU4lW%T8l&$JWq71v`k^$yO_0xoS&lZAo-VxrBjm5d?+B_<XDCJNSouucu8Wmmt?OUs)O^cnHdiR*^-LV*S0+w?b`sA7hw6C0#LSfXXU#?y&a0s(d+=sl60NcygOBG@6x7bo%cje4R8`Mmb~3+T=b#YKo5?~YBtk74VsV^3B1QUS@2Q832-;_oOJ3j<sSq6DK&_1HcVjJ#13jL6-45Cp1a=|jki5;vs;FeoWED`CM%6&39P5tU_zLbun7N$TW#9UVqtCpwH*W+Tk_k8oIIsCl@F4r5?`NDhNLhp|29Fz#Fw7*QtG0%PgTpQaGIu+o!eqOTa?PS|aXRBAsx@xW-HPN6`~>z?$Qi|v!Vpq?VuEK>H3eka_OdV_^lF!uhDU|hZ}7JMQK^uEO!GBCm@CN4bd>B}t4DI=VQpu>j1gYkI57Rh-qE-JVr@tJR<%`sLx0`dPBhR*Z`($R==`oDtU<aA6{cR}0Db6KK5ge5Cmy_s*Vsi2EAkGl%9d5HlCTKtq(-zaOQ(g3YnLmSF3+cX}X**;>RVWyMg$~s1!P~nV9o^8Z#cuNX&I|Q~}_O58!jYoVH?PGDrNsLS7KxOsnR8y|W{IP&v%PyXx23#38#MZ0&kDpm0E0wJ*?A(;#5R<UPix*d$>15~Gx2Uc`R@^lSIx%urqe_f~848U%mBRhV8Q+JothidLk^&WYMO)&m5nP200{Gs=rrcU%zm&pE7-L<X7OP02!f^gsn{#tGjh#E_`4{BerjObPGN$3B>2>Q}V=8;3J)^<8Y!}|AkCUJRTwDOsiX|Li+W|28vc)K$1n$`NW+=jVPuezZ@n_mPT7o4U#kfk_ir!U<?|_30|H4p=l!^+fVH9NgUpk{iJRyj8_J7HK=ll7e>{BF&0X^uQOGU6#h$6Ja060PMF$(tALErN4-@DKB3JgI%TkPoF13JL3>~nvM7Ha+g@b|B*g**FGutz9FyR9@(U_4tSyFf%k{~pHyghRX|j%_t*-?dR$qn4~%n8YbPQ=XwEJ9|1YlR&S2ENf6>4cN*HavM=a2?Kl#A8PsHC{Z`QiDF(-_zLKDZw!*r*9n~7vhdr*;Y*h8+8{K?Oss8ws^onuMSht;D%<55F;SsM+dRy;N7-Re$j&5VCpfF3Q1{RS`0PP|o8No~r5l|Y6`hJHTEwwnXj;e{!Gf*~hP`s;k<-nd!I0%<kTrJ?n><;|DMUGgG_3cW5TpRC)sgEZv#gX{9(Uac#ZQ)8Pj7aiGKeYOjHU$onoQPy;=lVXM%ABKItAROt(}^fef#9Ep`<}*J|=b+nbD+SO))I3V$$uP+kcUoLsF*PBIQwdNUp!Tbt%Yk+1*__;#v6&77*PNEd$Slw9vlYEYp#Ci_bZVtmdGhd8UpjUp@W1EHH^!7-xRP_gGIXB#b8dorFEDLpPd1Z`Fn^WAX{FxQ2H%;RNF6w|h0~|Da5d;?t<yQ~g{rE=BA4$lhwJfv0tIa$F^KhXsnuk&*3iY8td2Kxxp}et?)1MmLkf+Sq&?^`SU~Hn08VcJm5}skC5zf+O`+3S&XHVh;L%de9U9P>&zI)idGkrYQwj;%a@~BYNEn65D;?2(8}3aigylKP4UN{Wc9_IE9c#DC8;Du+ko=bH`W9c$EC4um$efR?P@aHSSvBieUFO_O_>V+xNFQw%%zJWl9@LW$t-dP+qQ@G<#_sYPvA>0rP;xBPdMG+;d9!u}%}&1BW054{E2oChbsC#zLdECn5fn%aTgl>S=r&M!Kf{_<1)l`kvCmENM*W;>2?c*;^geIGG}2f`kjUZ1s;jRZylF?Bza(s29|6T6tM!9i)R?*h{_`6~pG$+>&b&@d62HAYCtgbjk28OTob>TGY^u3$~R3H8&nP)A>RR>}dia3CD=i8?!?@0+##MyubNC0b&%2ZV3mZ?fxbSZ2h~y^)yI{JKYUM?@ipzt<c-EZVCp?WfUD`YA8>MN$lM*R{GmVR!Y5**VQZe(o7^#0(D`-Pco@Lus%#O5;SKk-1IlHd0_9?!Xc2v?AFc#O*R~CelS3C-R56KDCugkA!yK7v80!oAaH8y#zJhY!s1&VoY>{RiT3hBr+DiIX9{H09mtPoVV1%6umZj%yXGM?y4BJEIaBGms5xn9Bg@yaYskPh5^3H?+R!~HD|rH3_yh&?2lD-J=K;9`rtw~?33cP~YSW<zCg=(Ev?>!j;?KlR5ErYOGS#9r#hu#*y|e67<YN5&cFY=W7Dn0irP24pR+_7iJ(6Q9(ns}jtF;>}5liZcw<f(Wxj2?`Y_xo(1I!y05IiKlsEGk9wxm6Vg{qUOo|!|N5q-`9#0RO+kb!o<<32H=0aHvs1THi-`!gapJi)n#Pe3GX6WhOuQH2OS1zqJfQ3FvMn&)Ljox8?Ezjqg;NnSW20!1<oix1*;Lw3mIV*jghaIk|GTqsWrED6*r1FibPJ;al(W7{P4NvXwSIY!^}qTa1ZJ}i@NLl-G-PwCr13j0dqwha<Y)&&x5+UPrVl_y69lZEJ2I%jvtI3+joMm^V#xk%VutY&scN)bO~;p<{sv75m{lxd};g<2IUT8b&8WY=E?3;_jcFv!{zbSomlmTrtcHNbc$({}!%1O?J#$yiNsGfs$`RnF@*L_B@HaQ8}Xm2w4BLJ{ZgEu)a-f#W55#3Y=D+VP-wN9OiEp^;cDG8ajvhg2m}{n6?gHNbu>kYV?dtxaF;hCmQ>K;(;BiB_?>hCkOVqrgF+5&2Xf+>_|r?s_Jc03P}sCX@_}RN<!fhzXhW5)7sj)Z=cUpan6GvlW`d;`sS$D2nJEhN(5ufhGz(fDsRJQX=~%*MkLn_fFYjzO>nryoODu)p=U3j#2EO&Tw-tFrWCF0Vbl8;ZE1Vn;ZSoP$NRGjST<_55J^Zc5tlR)#V<&6FMPY+n4B&>C{gFxj2OidK<ZehUwr-jXI!!8%yge`<ARJ7P$SV<9%&s&hOtNpZ$=h8?j7fbhlwoXY-%8z)dM^p+L>kf`bTugNs0!FQPjt6US2&{~BL9ENKs{k3M#Tr76?%iGU%64(^Wx1C7OUa{~G@Fw&;Ic|Znilez8L(y`osw%(f&nQ)NtyU)*HF)$O1I;jsF2rupOplh^ecadfNu;8tB$-6U(!0YP%?^v#mP;Q@K0Y64t(`ytSbxF+YqgE_eYFC3+VD2k*0lFUM-lgba7TUuIz6&uC$+D$p)U$2xd4@c<Hd*swV_lb-u7-<3O{A3yeoV(FaA)&St+bZyEj@_Sch$fbY!ANIGU%l>geuCcIaPGsE3_yirlRhsMARJzNoH;R%Xt@p3QxnU^l94KKdIY_sEoLv&Q<B{r(Q2IiyD#HHAXIoApQ#EU8(BYF?MWfc!O`P_W(WA^kzn>K&?6b7A(WpK`}5S;>o;!9~nP+pNC=ZrKTmhSt#F^n7@Q@znTgR0vn%aI&w!p?oq1Di>vl*2x7TOI0bCxA~#ZT)dH(>ybaVur<Z_SgW+h0mjeiIBfNoxB`s>(JAyv7vtp}|2U3zM@T{8hjn3nuEYQFqK8H?7$pw<8d<b&c`msn@$)XHIj6o6?geET!3>YNt&DCPf9|w92i>5d_!$O$&1lWfSTI@|!*GQvU;cNL<3%ehbh;c^9YN;@U5v_5~pAXTS`<5oFO?{3(9Z}B1rMtydH`s9U)**3@53gXTeqYb|_^SXCL25g_U(P*$D36o}>P#5uo8FbSAtdw|1spj_G|B;J2D{n9m^~2I*e-t!N72RVTmgmD7NrymeF@%^>mim6K@ipeCrdvo4AaH84;$36LWXGpbVea1x6op8I_-3`is?rizC@c@{av&?^C8k+fT+XZkVe}}Ekss{MW<UZmngH5az0G)&h!fiGE<QyFOg=~^{pPkv_}s;R~Q^3>|rTd4{<X$nZ>2#?0-fjf!+Z<*YI2!e2d|jORvhY5UEqdFsPmAGt+5nBnEN`TZ*587yR!+?Nb<)BN%(PN#&pW<UIk5a$rFBHc#XSgBCaosyKhL3b`C^Tf+r3EmXh*WgN91C|B!d10<E?@OCuF4UED6Q_^jw4}-brSQG%w<kjwD>1V~Sq_P-guOv|w>EIRL$>35LSTb0+TnqV0IhRHO=2A$oE@P^>!8--k-n@v6MLe;o=G}=5DtnR`vmG&hEY+F=KU)tV7%k1Ut>iI-pK=Cs0Z12nBN!A~I6zt!iN?m)#B)TbtC3f&|6v@>=PZ+gMm2&-1=yyF6c2gYDl+90iU_FORlOG_WNKw)$X|qc;(bo#YcPipFn_Y4V)<7_v1sY-sT!viou^A8hE{qH_Vn96lWJHzfN1U?A<~yBm(gvkvKi*D#6{DkS@Y(pwdRXKyrk*;m7gr+4>8_Qc819QClo6lUDak77K(D4d$t?pj;@Vs)up2e8xXnPLCQ1^b8;eesOp*c7Dhxje;`)MF!Wc*E$52dxOQ)P(gffybL{2aK0!{_&8Vi`4B=Y~C(!KGZTzeTs;vP4U=H(3bqMZ!*XIulFqDY+kZSYXt6xsw+IXWzIfS_x9d%4x(ardyaL#Q>4V*qXN>?tK2YF*5RYWDo#PixMUCo5`Qu}T9ls+6T0D_1b8=$KLzkd54J06AK>e|ngWJ{T(;dcdH>a2kQMmFyrUqT7yzhYmvZ0j_ea`I}wpJuv*mIT`*B}xMj2Zm3>nCrrzh#V@gDy4Vx{9f0Y`+n7I>YAC48-46?n^E5!(;s1Peyh4CKv04qywYYh?PpRoyaXIP0iZ|!^Fe}Y3Z)BudVRu_b`CB0C&-dLAZc-MkUspp-x)sH|GH=2Na78)7*Bqz7$e(?aZmZJsW8<rG`gjiU?$Y_$Q4im@Ae7poM<&~F{sMm6*`TyG=A^zbM{qbqS}_*N96SQp2;bx$`$zAullE{*gqlB&I61EsfxjnCXeVTQ4w~)mrfJ*F#8^lY~5oBQm;pt=p;Tmowr6?7qQvI`|<N+O6?efw7-?Mj#|2UTL*k@D~$&dA9OO@vd=hbCrBt`AF2p?l@?QVDGnOW1~ww!R>maP6tYeIeWu4VUp{vlkbB17r%+R&DbZAKA;elPt|^wBnsUS6ntw{d=NDbUC#DU>iXDH1mm_<uffqou0RTkO`NKS^go?LGfQFpE%C#_j>@12?X!48M$_F0_7tsSO27~%4qW07<iIJ7W3D40cnE`tnsx)UnXf@PwkLt<4%HlDoN!TJ~uYe&)JE0D&N5DqTb}M#5v%~*;W>eF)W7lk*T2Q0)@T88Lw?5!8aOrO)2ekQQc#E!}q-3BN!#j6Sl3ZY@bl8)bU*#bTLKXsdZ?fiQ5Ms?Ybbr2O7+!vzI`Kj}bF2emSScgiZye&#0#-|yLtx&xLn{wY#ucL0)h|8;KQRX3D5RDfv(FthY4oTGs^Wwp1E^f9wkls@yHl8FtNNM0jY1n%?ltG}eq24mvY0W%=~<9G@l~tVrXaeX1(or#$PL;x|Hz8FrK=G)pThI$bt7q$MjShY`xLGZwcL1UfOw+2>ARrwoD#ekEe@|TP2Ai4fm_@etf5;*jcR*qY>1VsF<k}n&V!ARXotf?F3XiomZz|zD(2HWhYvppD1_yp{#y~4NHWb!nZ=}OT~jiX^>p0<)sJFNCzOI16XzxnL`a=6fl8e~+Vf(h(Gq@BfBTh~Q<u2+o5i+4p}zV{!`AgH+xWG?f3meu2&aYfl1&QbjTt1W4-Mhr`9puMh`j9pp`r^p=um^RsZ=@FpJwz1Y5F7P#zw83q@Ls<$g;kvaY-14LIckvm?1N9qxV2r%mEwL&3dKvL5wYhQm_B!#O_Jm>8PCTwa#13pjcd^O=4lcz|}QYdpx4ldSgrfxhOi$xKUi72AZqJZBLmeuAy5aOJBI`RqTrXP(LRU1Iv>h{aa3Z&bVUP3O9<tZXRA)qc!zfL!Z~@b9nTPny|4rC`&U&05d~0+^|k--d1(u;-;dD+EO*dQ2}5vxM_m{qR2e^*j%n^hb|uq(%D+I2_MjM@15KSE!>kwt*BoVA>b!I-2a@RG9sGem&GYd6H)W0)ko&7fcq=Uf7XUnszON5&OI!VTf<NPuti0<pgXWd=3}E_GZiBv=2x7eHB(&`rS`s+NPn9U{vHR=9mK|ZbSLP#I=(Y!EwO@a^DDWo^WFGH@}_!>EiNyGD2rTX`qNY3V2{hCzAKDk^leMMLFVJqK}U-%BBaEiRz54E7BT{&wD3gM%GLeFPPTh#dfB%V>rC`}su;nLv%T^}g(1TAdqW^HDjbDG$3oi%8G;nJufuemI40I7K~=iw=Q{?4K}dsGVBywSt`>9<^Xwr%mdvh4bR{l27&kt9*k7Blc!8_guHwE5lM2a=Jx+P&$*I=0&1FINF~wuRzP@}8O-46OF{>NMKas?&oR{&iVQnqt0BB6wHo6avihV)&*J=9Xh^%t2o4!e5jZM6zU>;Pbh~Q(3Cvrpzx!5R>G!&xQ$dk)_BG1_K$a^rAB;uUT(L=eluwcYG+%EtY7c~>0so3q$3J@}O_f9F31cX}^i~%qJFaRw89Wf%ZPB9Q15-0#@1jFmjpMBNUwJmwhIqCs}uq<=K_-RG2MXp#J4i!b7w@xtuVjBoyhmjG90}p28Ij=?Z*v*lUaF#1=YOhQ(x2o|kq|-5IvqCyXxSH)?2QpA4EEaMbe(2K>;@J((*u}`TW<DOv!ciYNp2-fsNIq9z!p^sjI(pY;lBPv51oe%gTEv2^;0+DBT)L#qihQcMLz-a1mDr8&XTropR+#5FA?RQzw8)h@-3@{ws50f!B&FrjKm=iMmSmY$G9n^!dSaMF4pST=2?!yI5F{i-U<8CHA`*;<j2LSUmBwr(-AonL?&=!NT&Ex$bYI;BeB8c4u%TENGplg4h1fLNyXH^W64V4fhRqtKyip;eO&@$^KS6C6Na%+lh6NWE?it^!sZYAxdR<&?GlEJ$UUf^nA7DAvLa-%gtYTTwH++l6YH+epX)0{14NY%X+Rt+p--MfoXVnty2vBhayO6&9m2v>4nma#I;BRjr+3_UXnHLJVXbBCk-LsFUoxnK5Bq<~ya)ry3@0&_}dmY)zbf$Y(f02HBbm_KU#zlj{VgDL_$L<3FBCs(Mf|j{N_VWzgy3;V<WxBhX$aa3AZh}={MF~UHIj}jU==Ez^NxFK@v}SeD17OJ%8)lMfz<sY<>&}~NYNk?<E1C^>Kc)paA-cOy`P8L;jC_f}bMNd?95~J&-$kc^d!mO>u(Bqp^x~?u4MLM)4OdAeicI-Ilx%zAa!D8IipB4VQ&SJW!JC<$>aU#;LR3O~Q^X2zqMHv#Iq|L~6LtcvfYy65!f^yo_jR?(ar1C7SCWcAS4?e>A()}e=(TjBbUudZtPDWtSx0^m4_%SYW!tr~*_$F6mDu>{_kmCsNRnVg=TY+gzFyiZXmABMH7TkV&ovkQzzXOn2e;ue(lS@|;GPm<vEQh7l{A#Fks$Qvk7FBAdMM98+}mI7{@l}1Bdg4IJx{<U%?U>`C_;J#u521j#c{BqV+$Ple#VCzbsZHVgp5HY7&gwAWE~-^H6Xj$rya#o|Kp%nvj*;zA1rYvT@+!cz#Rezjzi;#Fbz#|X+Pk~v&V~9BSLESXV;fI&fi3op1L-5uRD;8#k9_|N{q$TNS?m{;LJsQU>T?pR&nn{Rp{XZ#MCdsCPA!oJcOliauzBLbR?%;JK1Zzct?H9_C#d>Y~R%-B!~hTts&BnA6u`Gtn(12_g4`Z8D&L1&2CtTGWe1W1IJ$@62sHv#+N#|r^`uji4dwVCUktFlWxC;hSQ?G2zL-B+OzV;T6fO|w!T)1lkFinG0>-xw~WEHGE+i&JvSrMVsy#_zsVm@=q9XL-g?8zP&CPN<vjQVsQx2HfbIzju<G8^Pd9Kt_c)1-q)0FfqEJkh!#$aq2&g}!+x8&(#V2s5T1gxWhD!lXqFCV+iz7wIVQ=f?7ogEr?zk^SZsaf~PS;E8c1J?^k|yyLmT_+9*A1cZX>rri`!COa%;(0FyBM3pp?k2?76y}|!7A$E(mc#8v%^GgLo=Wsv^Sq91o-xQLm#@Bq8oM@d;0}k^+LjR@8Z5X$7BB4jAJU%(7z-3)UCx#tf2}F4_JM4Xb}47;LcP>(3|%pv^2`0IVL)j>$6M!BM9VEL_Fw=o6Mq!JalR%vfH+^<b<4WW>J3sq#_~@x#HFA@G)^XR?8X-Ea7z4d?kmTsf|HkOz-|owVdq`tan?wJZ4qIxm2PRO;Zde>vApup$rdj)8inbnyFMqt)kB=IdkbA{|@N<uH0;4?s3mzFiJ|gXS9i|X|ZlGz@8bAjg-^Ms5gq>zUM=$J|v-zy~!o}^CVGco^)KZzHORe9u2x2VB#G|gbx^-lCjZXz6lQ|Mct9tZITc4XQO>p+>ffz1?0u{jJAsB0)x#>|G1uu+#K4Wk`XM(8W3!N9-p0tkUKgFgTBB&z>XOUQlr(e049Hk9Z*e@Hc$zmGyi{=Kt`t_T9;h8X=e#qS7OC1TWfy+cK~z%ycKym3k1+Cg;murm~UXf&_Ee6jp`~_W$wExnsHZAC1DdYr=Uu4E8Iegl7-pl6&G8l_+MDjP1m1TCWebDrd60sW53r&t`sYJ10u!@b-2P|!8cY1k7sO-YNvZ=&S>P?>|oKY^ZQk$cao`T5yTOdw<X1u`g(31G}jBXVvl^c4$(6eV~-dg#}3iZ%VlqH?(8)*`y0O~*WEgbgO;(-=g9QT1ckCqvF95;l)-9;!w<j0m!5p;vMgwBWT-c+VI=w5>J6GjJ30nkctw_u-I-`bp6PI8j(>$WB^>g!Wu<qUN}Hyn@NQ*=$<zBSe*tz1>vW;kMHDlqb{{hpGsWrl&6s$)qg~G~<Ef*bpJ~tKvp8PMx_-M?MoDCb>{YD2MUqjnk@xzWu_Bu#*?L|lEAn(iICZb^WUN1}oN|U#3FEPDnEoRwL!5^7Mv3?$nLi^}>&%LI5u%Epqg5wm+W`?AC`e#%C<F{p;Nj6?A;N=&g#ZFT285A-fIN7x;BG}83=9Mq7I1)qg#rc;7&uVKwCEg85X4N?(dTIXV-;}>7>uF8qsMYt{E|>#HHvm|-&d8exaox`LV<c2`c%(RHFzZkZ90)DOnMi)Oj?9fqsbI~Sda!W`iYB@zN%O?g!Cpq%WB%OQmVAb(A~&m0f>gEG<Hr~0|E&EL&5+I3ZDvtv7lhGhz&BQ2gJY!6_1yM4#P^}fhb%EgN1+~AOH~n7$71!gajZ&VxYrA06v%Z|Jkfr`zNf}ot}`EVJ4b(+wNtM8+;8ws^65w5bH=vfK>C}O?-~qk#CQFcgYI0pBZ$yWE!#h&4bP!<y%U$)Ud!!p-o3Aju)9Hf{~VuUZ|md8#}9{IwV(U{C&u!X0t<?bHqz|RDv*e`%*bK{<?joas>cyU*TaTA;N5Brm5&*g^lui<UBX-gd@+>_0XUC8EO~~Kzn&vtHQEY(pqtlKW$i*3K7aEJ~(Kr(-j!dr&Y0Z=cA^zg}3}W5hrr`qR%OYyejvX25YnJj(0*GI&-$#I;>Yc8>uZ0sI@%r5cNV(5!I9D@ER-bx!r3r3wdjO*YwjW^K+FzI$Zi_XYx{p0(vQ8u20kSGhhc&*l23RziE49u=FOV2>5|ho~PgE;$N+0r)~aIEQ|g}-S5*PWy8&7^{Sch$=Wr}FW}2Ny><c?+k=-3nLdYRKOGITxR_JZAzlopJf2sI8b<6{Tzuq7nFZxFxd*s^N1N0E<8aPyC}}wm61NcG$f&eZIZ?m+aTN_JUW3XCeLU`rbRf#vPFMJZtA*7X_A>Gh=y{JU;d-^g!T=;qs8?y;GPULKD@BihQc1wAxI7aBOg}DUE63$~o#O02?%>^F`FLz<hfi3UDHLmkKFD_YWzfxeQz*}k!>;s$gN7q*85RqTh>Yi`qLV2)v!%X<Gzzrc9~v6^lY=U~>eMaT$qPyJ$j^wsfVgpWYH+o(s|XTuXK*j$*9Y`{D7;f@?KDMCuDO;IWQbr9>o8S{cE8`EoSvW_z9dzwS#Gx|k#Iy`J6gEK{_cuygwe`GvjS|SN)-(*_%WFo<w2>jr~XpbRdVn&E2e$@RW(7cYz&j1m<0WTGG2S^p5Cen?nwX&0{!Z32Y$5rn6NRF1O5#KXG|zvMUp*9rk<pF%{*RC976H)L+?HbCtB)bDMND+Z}etSja*e=!Ny2VLm3>483SsK5vb9Yw*PWSp-P~pq*vk%v02J}bT^@m-1bX{H0Y<Zutzq1A3i<6<hsq;D!x`Tf-*;Y3$wOTX+C;U*b*Du(r@R*jjk_>`!IIJ-Fx4XeWODUdR4QG;n4Y5mGBLb03oJ^A?e-`h=LB&kt@?S{(3MZa2v&8U>^@|K?nBExv)Ri>b?)>=5xh4lGx-{%%-xOM;!*|m%U{GLz!aaqum!@Ce6^Py!5l51ZNsGLmMV$elPv<k0y?=^omZiESJ41m`<)5{EDdp5$rgxA**>nSdveXOE`KbH+j<NN`Txv;?c*(^)4(Kn7~jyP9GVroUa7H_OCH?J(?snWE9<<n5INCajd8j1C2oV0+!_n3;}*feXutt7VJigc~<>)!-c;HPUFnxl=9=z*!Vu;??LHZnO@%Tu>H733i=z#&SbYuVFk*Og=8$5hJ86<WcDh*Y$wtSVsjU0YD*TMbXP*wJ*Ku)?Dp;FnqCm_XUS9l1k3!TRS07&H9{~p|CNo+$q@GwOu@A72@7Jp6UgOGH4;oT*fxzPl>8!_JLA^IJ;aem8Ne1G@+6?(q5u@q*^03hk}5^s8rn!U`pv~8oM6Nwi8z<ienYqa4NF*hbq<Q)aLn<k`kSnO)>xzf#w;B*e9TS+977D9<1j^B823Fzn+p?8GIBln$&c*JXh9>yXmW)Sw`sw?hhax>zYm^Mjh&O5@BEKyi~40?jmlqJds*R|`s?ES4~PW6yt_t(={ws<@ODP!>1kqyYI=i4o>8qQk{_Y|RoHs#*k~pRj9`e?n8lH{oabHZf|B|>qR36#kQxispdqckn<)_QBT<ZhQ392j_;E8`lp7`I9m6li${VTy*<TTa7;*RH8PO2Ga_se{$BB@WoAx)af)0|va6ROlYxF@bTN`NfC<8K-uW?1I*u7v|LKv{TKdVwgc2Q;e1c1O-ka#}W`%9}8DGfkK@Iy9FYZ7Q_%7JNWo|z@6d1*N3?mnhmiUB>YzkMM)Oe5zz&g8w=ch5nxXD<`r3!p73nQJXYmckX}^eZM}B>DX)z<{QxB)}}r0;|34X?@eJFApJxOw}Z<!tM*wzjA$EVT-#86E4*>ic|L{tHnNe3>Z8yU3fz>Xptr$@VxyCXn#23$`%DlNe6?C=k?Ro@#0H0vHCVBkU=EKqaeqPx1<FgS1b5-dX-^&o&L%9_>i=ahV`7A8kU^U2Ey$`mNXBt@;!5ZZ`|5&x^!7|<nJ0UNK}j46<?l6o*d+`FZ5MXQGS53NP@DlRi6)%Q=NT(xo^`qT|(i=ag58hm&fc8f!2<bgb8jEO1(AB3|zUFRa8v$v3H(V=X%+C37fR$%X4i^1<%#&Er`$AlmYR@qI=G`Baoq$=EYv+QF2Mew+3Xi*H5BJT3nhj`2@7=uF+X{*p1F0s=f!UHOovI+BE<hOv|S!BFAHk*P30;W1v8sGWW;X@_KXr+6t78v^9p!*U;;|#fFaA?V*?v)`zx42;HmDwtN>=_*2cB<tQrzV=oJuV5-xm-D`E8E+=wL{bN9jD=25MGa!q?lFl+4osd=2qPcMZGb5>N;9(F;c|VzJi#qIR!B?8EW7s7_u4E2*3^(){(Lu(0C{b)>P$i@tqP5UclwK6$j)h{SWkSNr)u|kM-&_kE;ND}|BG#0Bb;%F!VCoJ(+xOWW_(F#H5}^yG6Mi3n9Wa8lwvMr*KcBPBezv!L{kV5G_Ddn=Q1>~cZC7`Le9lYOxX!+golvbP_z}yp_CjMX#FZx#R!T|zpIu2ET0wu?L5V52(r3o{+m~<}4n+L75l{{ZCnoGCaViirpNaklZwY)ffjvk`qp8k11S&R;mIX`>&6*5o5Z|JC5teh3ydN*8hoiwmk&U*!?Rr;VcNeY+hP;;wL6p~KZ`Q^^QdevWr7dW}(1UYC^}0JZHtJ_~P306)?yQYo(JI|YwPb`$$wG$iB2_r8k~b`pCRW+bt0sv>q-=y8X%J2&LbLgK$|FWf;GH1QomxBgzgUCQ4P<^TJ-%J8dh|$XpdD*ZiZ;Wky(!yW5nf|>=Dd3!g94Nmz!9i;PY7iB(dIJvP~&i1@uV9MYDw9hyKN=c$?5<2M;$p2V0X}M%r`7^R=SzHw}d4`$D^7Mt6@5?N1T#1eVjE`rIMxFk~o*&-@W~)=%12;M5i=5f*AZ+ka2g`yDe>e%Fu;4>INNtA3*AV5sTjeurc>%yW|b-DZ&c|0IpeGybKVF9~PzS5E`xk-W>_G@b-~%sC5AfAY*vC0%_2eE<8?4d#R6w=8j4XMs+K4lsEBrOfIvW``~(3T2}kCtP5TGm*h>UH7FG7se`Ymp@Af|C1&;~K)C})y?|{0bF{vSWW4)+B8taTR8Ad@6EFF^NZH`yQO$?oHz9>cLmA|N0!hJ8XKM|qZQm9bnOl}ligH8~z#5M?Zo2#HtJ|VOjZ5}j6PtzLEcLYKg_4bZt(R*yXhfe|9jS_p!L|UZQ6$hjuJd0ihx81O@tBav*8PE+VBCVm7e1>mAv4i?P}{ojj@h>ik;r$+KU2r=@=gnI6A0XRC-<-f=zD^(dRW#SqMI@Szwv(P09ttU)ipZUOk*t$xBK`b1nE7eUj1dpo1<2>P%;;FQ2OjJBg>1sN+8elKgh{h&aG^nbmyO~1%{8}KANzTdw<^C=G(U;P39dUHZe(wGf0ufrmVAi8ZPW2CCs8KCpeKHw(o)f94-M@z;)DY9-rMYopfu$o#dMgB%`qY#pQ+Y;2G4u*mOsw<~G<l2a8!>_$@CoyP)8DrQdidIm8KOhqvDV^iU!k?@Pyy-?Th#&F=t!sSQ3@{@~aQC<!Vt1=E?}8|DM=pFj&}ol$ZocLZgfR4CzFWbv`n%`qaWLs^Xm{3DhKu0-vEVYKQCIV_R+vU*CL3EcpWo=~*3!8}Oy1ckslC#Qu_-kme^1FBlS6n>JvM}oApIq8#r!&ckMcf`{8T;__Bozzwo<cfw<HEE~z?hlh#4mbE}FD`j&>{pszD@3Ugj3`QTOGhKb(!L#XlG2u_%Kx)9xlcV{lO@zdQ%Qm&!bUUt00xw4b{wjmJzS+tQHBb9)5CSg$>{sn9<$xxd=KW=M)v5@Hdd~m2gwT;BTFS(M_K0+D0zjD-+_NLv?NGh5HD#oYM8u%c|BP<5zNf+AWlOA<oJ3Jj7(Y&5-ns|8M^4s*J8C2zCpJ%*A=5?MU+CM#Xb!wchtF6=)sW9lkwygoL+KxvS>Xjspo#+z$1xi?BR43?VbNtFw(KH%ZZ<ipl?;KZS_dvPXnoMx1)U82N>z@N0U&BdF|nc<xJ=Ergj`{@7cO=%7S&)$1j;zi0`YSWCpeDc7Wr(^Nt#DV_~;|9ceL>*H(DS@%5z*{xOq70QdaC5&!FspoFTjW!|ix1Z`wjP{#T1UH+hl?)78$fts)p{(_c#H;iPD$Hk=_NmfW0FS;<Eb%>)Nr)-gHW*nDxav1lH3j6Fj$$w+!v)Xd${PCp))Ns&GGHz|&7nrZgEl9YxZ;`O%vcAlf7UTwODDA?tS!3iH9_2?&rPx^Bn8T~q7#FtGz9=uNUFOxwqT3&B7`U&opee`09y^9P$eSzYbdkSW%@Y=z7;}M5<Cu1#61y3V60XGT{z^hWUUNQaa+G_+@)@|_F_063Hn#Xf-7x%wly@i(wF@FDH$mN=@+Po3+42H1QU?o4qTH9$NS}Fc9y_)WtoJ`6;Jb{Nef`q#+9P_c4hfsyptWS7FBz-$aBO&9i8QU%6n4R_zmQLsW=!#yC~2=@=>R2fYPBj^k^Nn$6}POznEwThJD1lO$>JBq?F4U-Y-<YV#Q1^Bw<Hr0(~e>Vzt}~dz!p|II1nskPci`KsP_sDhpgP-;_q+T7Y=d`6xHEct^Kfdv~9Fi$9oiHy|k8WfmwM0w14C>6OhY$V2=-Efl=Z*ZM0>-v5()hFc)lKz*#j~Y#KEo%{_23y`2MX_;JMyOnFMWp4A#Wy{Mk}?AAJy(3x{FtcD0do+SGQ;YJ<CLx*4T-3~rGM}=1={J-|sFgGxfj8_i{r;s|g)fpl+yFj3ll+9?E!2UW*liC8SL+L8m6B*W|2zAwSz%rwv#^MNDV8eh23>LFkarO!qUvm@eb+G_p*G9}b0(9#oX@SHT70b3@ol%8hGD$bP<j{n$)QVWL@z8chi^Z#0ztb>eQ;CWstf`!*!hBffFQ2}p@@9Fb*wh84i`*Atbbvis;ExL*^&|@$xrG}<N@E6)?^B#^1dw_b`&IU-4Y2B@Bl^m4v2rwi>S1Eyq?D4ca()ezSAqkQl(Xz-Cd@5oKrZYup+pBOO>pynBIc;ul`QGor>VCy0Cpp0(tBh^Kx=VYLCJ5H1%mGmiBJn21|yNn03n)?aFU@m5(5#Mk3g$g1Y`(m>vh&HC}|78+2;Ep&0Yxb#Fcjnc=w)+7LGSUtlgw7?swroZxXo(0KJ*sE&kq4?L7>9u{;kKMH7d7J^IpuUv<g7^;h$l-#v3y77i0d2I!k86b6KK4-n}S5CyU=h|uk!;*pngNKIkPW_DR#4;4MAsUZfn8RFmnDb+;n**O0146vanZAct{u$3+BFH+7ylq28Ha2|!8>t=*L?E$A%K`U2qwLgm~kYp=x&PD_v+yCpj9OClJmBIoR9b_bWY&|vZ+f>uI;EqpTSCXbn%@s`F-L~<p`|<d)=T)!YeWQNX(@0&9o#G>IHJ;JCg)?yjO1m~^k0L3}4S*()WcD?-3XNUp1|>!28d@N3RX+eL4qlk&Qdc<w4fi?!pe+s=h?U=8c(GlVbNmZNa7|8r3jOZrOK+C>Hlc5eG)3{@LHT2RMA6o;*t~ls#S3dTQtzi)BeVQL3&tkt6P;iO!ViuT)%(ppx3;S?Bs5$<_k?08YFWCrSO>VykEev`#Fwzk-@xqkHS^){m-$(^cVN0&600v4ZfVyVGT5X8Y8mKc<0Z6SV3q7MJVDJV-*52_C*I0KQtj=U<+x6^Lc~X3aEkR|(P1~j1;82UrQc~Znw&jFHn-L;C))TSQFvypU0eRj4OIHtvC{2BJ8^2fREvg)G2Bkatc22Y<cZ1SO(}-zSeICuwi-ll$PzBROa^;WVOD%C;J^k-6Uz?B!~r-7zb`K8X@sO&2&c3%zw=5u{zA$O5B0DH{`dIv^@U!vK?upp<U^7t6e%J8K*fQ}v{9TI-0%aOrnen=;QIy9?gf*q7*<IYpH<rR58TBPr!QXqDdd@CIQU0yX?7I>8Olo25Jy?v<=1Q}M)?-AA)x&b_qPA6lmaImyHdHeeK3sT#S8>wV>EwRve>;I+izY;;XRg8xX^7DPBDxG1_keN9lfK}H0-FML>35-A^P>XZoVs8cP%D>WbaDfi>;ElOeF!hmF7s6{0ok&<P#Sp&ajm-`d%7vXDf~PvbC+a3_%2^O=rx|=5rQ3*%;gIKIvCy!_O`eg|BH`(SBF-cpZs?*9@OadQPfZFQ_5fb1FigUo=l+2SG6J#atj99{Q<x#=$5Lu>ejgifS4+`b!C-GGl2aHDt-6p9Oa}z~%4Q3k^dBR~7T@FO~k5o)OWY<Ll41R|V|~8(q|#<l7L)3qc#Mo5AO`e*yjg",563227),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
for _,q in ipairs({{"Airport",20230},{"Copter",47618},{"Guards",16821},{"Convoy",11461},{"Atlas",25206},{"Heist",44655},{"Showroom",20155},{"Yard",14136},{"Market",33938},{"Gang",35085},{"Perks",14514},{"Aurora",9288},{"Winter",15045},{"Armour",7314},{"Liberty",24394},{"Story",19570},{"Motors",24388},{"Region",57655},{"Dynamics",27658},{"Geometry",151880},{"Coachwork",28461},{"CoachMesh",16032},{"Peds",52607},{"Venues",15809},{"Midtown",100057},{"Shell",10074},{"Wreck",5982},{"Scenery",12130},{"Traffic",89424},{"Mix",24138},{"Display",29414},{"Force",31563},{"Cops",25333},{"Teller",19676},{"Life",49895},{"Hustle",20460},{"Shine",7097},{"Villa",38090},{"Estate",114361},{"Radio",14955},{"Guns",39183},{"Boom",14919},{"Lamps",6068},{"Roll",6068},{"Posts",3230},{"Dents",13927},{"Lock",13270},{"Ride",23753},{"Boutique",45994},{"Arms",92446},{"Skies",16472},{"Motion",13684},{"Photo",22362},{"Opening",3838},{"Moments",5081},{"Water",5644},{"Prompts",10854},{"Radar",10349},{"CabinData",56666},{"Cabin",46393},{"Chase",50296},{"Rivals",3109},{"Career",67473},{"Phone",67502},{"Rise",10341},{"Works",39053},{"Auction",20758},{"RoomsData",44402},{"Rooms",3190}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=all:sub(at,at+q[2]-1) at+=q[2] m.Parent=box MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
guard("calipers64",function()
local shelf=REAL:GetService("ReplicatedStorage"):WaitForChild("NYDAssets",60)
local function close(a,b,tol)
local d=a:ToObjectSpace(b)
local _,ang=d.Rotation:ToAxisAngle()
return d.Position.Magnitude<(tol or .01)and math.abs(ang)<(tol or .01)
end
local function partRotationChanged(a,b)
local _,ang=a.Rotation:ToObjectSpace(b.Rotation):ToAxisAngle()
return math.abs(ang)>.08
end
for _,id in ipairs({"r63_sirocco","r63_velaro","r64_vxr"})do
local m,i for j,q in ipairs(Motors)do if q.id==id then m,i=q,j break end end
assert(m and i and shelf:WaitForChild(m.asset.."_v3",60),id.." missing real source asset")
local kit=assert(G.kit3(m.asset.."_v3"))
local by,n,red={},0,0
for _,e in ipairs(kit.body)do if e.caliperCorner then
assert(e.kind=="shell"and e.cat=="C"and e.part:IsA("MeshPart")and e.part.MeshId~="",id.." not a real caliper")
local name=e.part.Name assert(not by[name],"duplicate caliper")by[name]=e n+=1
if name:match("_caliper$")then red+=1 end
for _,d in ipairs(e.part:GetDescendants())do assert(not d:IsA("Bone"),"caliper must not be a body skin")end
end end
assert(red==4 and n==(id=="r63_velaro"and 4 or 8),id..": split source calipers/backings required")
for _,corner in ipairs({"FL","FR","RL","RR"})do
local found=false for _,e in pairs(by)do if e.caliperCorner==corner and e.part.Name:match("_caliper$")then found=true end end
assert(found,id.." missing caliper "..corner)
local rotor=false for _,e in ipairs(kit.wheels[corner])do
if(e.cat=="C"and e.part.Name:match("_rotor$")or e.cat=="M"and e.part.Name:match("M_ffffff$"))and e.part.MeshId~=""then rotor=true end
end assert(rotor,id.." missing metallic rotating source rotor "..corner)
if id=="r63_velaro"then
local ring=false for _,e in ipairs(kit.wheels[corner])do if e.cat=="C"and e.part.Name:match("_hubring$")and e.part.MeshId~=""then ring=true end end
assert(ring,id.." missing original chrome hub ring "..corner)
end
end
index=i cameraMode=1 G.softBody=true spawn()
local prevState,prevAir,prevRide,prevFast=rig.state,rig.air,rig.ride,rig.fast
rig.state=nil rig.air=nil rig.ride=nil rig.fast=false
local base=CFrame.new(R.origin-640,130,1300)
local function snapshot()
local rims,stoppers={},{}
for k,r in ipairs(rig.wheels)do
assert(r.calipers and#r.calipers==(id=="r63_velaro"and 1 or 2),"caliper/backing not in actual player rig")
local rotor for _,p in ipairs(r.model:GetDescendants())do
if p:IsA("MeshPart")and(p.Name:match("_rotor$")or p.Name:match("M_ffffff$"))then rotor=p break end
end assert(rotor,"no actual rotating source rotor")
rims[k]=base:ToObjectSpace(rotor.CFrame)stoppers[k]={}
for j,q in ipairs(r.calipers)do
assert(q.part.Parent==rig.body and#q.rec.bones==0,"caliper has body bones")
stoppers[k][j]=base:ToObjectSpace(q.part.CFrame)
end
end
return rims,stoppers
end
rig:pose(base,0,0,0,0,0)local w0,c0=snapshot()
rig:pose(base,0,0,0,1.3,0)local w1,c1=snapshot()
for k,r in ipairs(rig.wheels)do
for j=1,#c0[k]do assert(close(c0[k][j],c1[k][j]),id.." caliper/backing spun with wheel")end
assert(partRotationChanged(w0[k],w1[k]),id.." wheel did not roll")
end
rig:pose(base,0,0,.32,1.3,0)local w2,c2=snapshot()
for k,r in ipairs(rig.wheels)do
for j=1,#c1[k]do
if r.z<0 then assert(partRotationChanged(c1[k][j],c2[k][j]),id.." front caliper/backing did not steer")
else assert(close(c1[k][j],c2[k][j]),id.." rear caliper/backing steered")end
end
end
rig.ride={.16,-.08,.12,-.06}
rig:pose(base,0,0,.32,1.3,0)local w3,c3=snapshot()
for k,r in ipairs(rig.wheels)do
local wdelta=w3[k].Position-w2[k].Position
for j=1,#c2[k]do
local cdelta=c3[k][j].Position-c2[k][j].Position
assert((wdelta-cdelta).Magnitude<.01 and cdelta.Magnitude>.04,id.." wheel suspension did not carry caliper/backing")
end
end
rig.state=prevState rig.air=prevAir rig.ride=prevRide rig.fast=prevFast
local obj=assert(G.trafficModel3(m.asset.."_v3",0x8e3030,false))obj.Parent=workspace
local trafficBase=CFrame.new(R.origin+6000,120,6000)
local function tc(cf)
local res={}
for name,e in pairs(by)do
local p=obj:FindFirstChild(name,true)
assert(p and p:IsA("MeshPart"),"missing street caliper/backing")res[name]=cf:ToObjectSpace(p.CFrame)
end
return res
end
local function rotor(cf)
local p for _,q in ipairs(obj:GetDescendants())do if q:IsA("MeshPart")and q.Name:match("^WFL[CM]_ffffff")and(q.Name:match("_rotor$")or q.Name:match("M_ffffff$"))then p=q break end end
assert(p,"no street rotor mesh")return cf:ToObjectSpace(p.CFrame)
end
obj:PivotTo(trafficBase)local a0=tc(trafficBase)local rot0=rotor(trafficBase)
G.rollWheels(trafficBase.X,trafficBase.Z,1/30)
local b=trafficBase*CFrame.new(0,0,-2)obj:PivotTo(b)
G.rollWheels(b.X,b.Z,1/30)local a1=tc(b)assert(partRotationChanged(rot0,rotor(b)),id.." street rotor did not roll")
for c,q in pairs(a0)do assert(close(q,a1[c]),id.." street caliper spun")end
local turn=b*CFrame.new(0,0,-2)*CFrame.Angles(0,.15,0)obj:PivotTo(turn)
G.rollWheels(turn.X,turn.Z,1/15)local a2=tc(turn)
for name,e in pairs(by)do
if e.caliperCorner:sub(1,1)=="F"then assert(partRotationChanged(a1[name],a2[name]),id.." street front failed to steer")
else assert(close(a1[name],a2[name]),id.." street rear moved with steering")end
end
obj:Destroy()
report("calipers64",id,n,"real non-spinning caliper/backing parts; player roll/steer/suspension and street roll/steer PASS")
end
end)
guard("auction64",function()
local A=module("Auction")local E=H.auction local pr=H.profile[me]
assert(A and E and pr and not pr.readOnly,"auction/wallet unavailable")
local t0=os.clock()
repeat task.wait(.25)until E.board and E.prompt and G.auction and G.estate and os.clock()-t0<60 or os.clock()-t0>=60
assert(E.board and E.prompt and G.auction and G.estate,"real auction board/client not built")
local edition,i,base
for k,m in ipairs(Motors)do if m.id==A.ID then edition,i=m,k elseif m.id=="r63_velaro"then base=m end end
assert(edition and base and i==58 and Motors[59].id=="r64_vxr"and edition.auctionOnly and not edition.steal and edition.asset==base.asset and edition.sourceCabin and edition.price==A.RESERVE and edition.color==11,"edition source/identity mismatch")
assert(Motors.sourceReady(edition),"actual approved source missing")
for class=1,3 do for _,k in ipairs(module("Estate").stock(Motors,class))do assert(k~=i,"auction edition sold as ordinary dealer stock")end end
pr.owned[A.ID]=nil pr.cash=500000 H.economy.add(me,0,"auction-test")frames(4)
assert(edition.hidden and edition.owned==false,"unowned auction edition leaked into garage")
assert(INVOKE("Shop","buy",A.ID)=="auction"and H.economy.buy(me,A.ID)=="auction"and pr.cash==500000 and not pr.owned[A.ID],"ordinary sale bypass")
local l=A.newLot("test-lot",0,10,20)
assert(not A.openLot(l,9)and A.openLot(l,10),"early state")
assert(not A.accept(l,11,7,"one","bad",0,A.RESERVE),"wrong lot")
assert(not A.accept(l,11,7,"one","test-lot",0,0/0)and not A.accept(l,11,7,"one","test-lot",0,A.RESERVE+.5),"nonfinite/fraction")
assert(A.accept(l,11,7,"one","test-lot",0,A.RESERVE),"first bid")
assert(not A.accept(l,12,7,"one","test-lot",1,A.RESERVE+A.STEP)and not A.accept(l,12,8,"two","test-lot",0,A.RESERVE+A.STEP),"self/stale bids")
assert(A.accept(l,25,8,"two","test-lot",1,A.RESERVE+A.STEP)and l.ends==38,"second bid/extension")
assert(A.accept(l,33,7,"one","test-lot",2,A.RESERVE+2*A.STEP)and l.ends==46,"second extension")
assert(A.accept(l,41,8,"two","test-lot",3,A.RESERVE+3*A.STEP)and l.ends==46,"extension cap")
assert(A.beginClose(l,46)and not A.accept(l,47,7,"one","test-lot",l.seq,A.nextPrice(l)),"late bid")
assert(A.finish(l,"sold","sold",47)and not A.finish(l,"sold","sold",48),"duplicate finish")
local function clone(t)if type(t)~="table"then return t end local q={}for k,v in pairs(t)do q[k]=clone(v)end return q end
local function own(t,id)for _,v in ipairs(t.owned or{})do if v==id then return true end end return false end
local function txn(mode,expected,stored,live,temporary)
local p={UserId=7,Parent=true}
local z={cash=400000,owned={kanzo=true},life={old={note="KEEP"}},gear={slot="KEEP"},ammo={pistol={clip=8,stock=20}},rev=3}
local saved={cash=z.cash,owned={"kanzo"},life=clone(z.life),gear=clone(z.gear),ammo=clone(z.ammo),lock={id="job",t=1}}
local writes,calls,readonly=0,0,false local wallets={}
function wallets:UpdateAsync(_,fn)
calls+=1
if mode=="before"or mode=="unknown_before"then error("before")end
if mode=="lost"then saved.lock.id="other"end
if mode=="earned"and calls==1 then z.cash+=5000 z.rev+=1 end
if mode=="conflict"then saved.owned[#saved.owned+1]=A.ID saved.life.auctionReceipts={[A.ID]={lot="other",amount=A.RESERVE}}end
local next_=fn(clone(saved))
if mode=="callback"then next_=fn(clone(saved))end
if next_ then saved=clone(next_)writes+=1 end
if mode=="after"and calls==1 or mode=="read_after"or mode=="unknown_after"then error("after")end
return next_ and clone(saved)or nil
end
local ctx={profile={[p]=z},active=function(q)return q.Parent end,wallets=wallets,ready=function()return true end,
sleep=function()end,now=function()return 100 end,jobId="job",dirty={},temporary=function()readonly=true end,publish=function()end,
readLatest=function()if mode=="unknown_before"or mode=="unknown_after"then error("read failed")end return clone(saved)end}
local result,granted=A.commitWallet(ctx,p,"test-token",A.RESERVE)
assert(result==expected and saved.cash==stored and z.cash==live and readonly==temporary and(z.readOnly==true)==temporary,mode.." result/cash/readOnly")
assert(not z.saving and not z.auctionTxn,mode.." stuck transaction lock")
if expected=="ok"then
assert(granted and z.owned[A.ID]and own(saved,A.ID)and saved.life.auctionReceipts[A.ID].lot=="test-token"and saved.life.auctionReceipts[A.ID].amount==A.RESERVE,mode.." missing receipt/owned")
assert(saved.life.old.note=="KEEP"and saved.gear.slot=="KEEP"and saved.ammo.pistol.clip==8,mode.." damaged older wallet fields")
local w,c=writes,calls local res,new=A.commitWallet(ctx,p,"test-token",A.RESERVE)
assert(res=="ok"and not new and z.cash==live and writes==w and calls==c,"duplicate receipt charged")
elseif saved.cash==110000 then assert(own(saved,A.ID)and saved.life.auctionReceipts[A.ID],"debit without ownership")end
end
txn("normal","ok",110000,110000,false)txn("earned","ok",110000,115000,false)
txn("callback","ok",110000,110000,false)txn("before","save",400000,400000,false)
txn("after","ok",110000,110000,false)txn("read_after","ok",110000,110000,false)
txn("unknown_before","unknown",400000,400000,true)txn("unknown_after","unknown",110000,400000,true)
txn("lost","ineligible",400000,400000,true)txn("conflict","ineligible",400000,400000,true)
local d=dataStore("NYD_Wallet_1")local fake={UserId=7654321,Parent=false}
local k="u"..fake.UserId local stored={cash=110000,owned={"kanzo",A.ID},life={auctionReceipts={[A.ID]={lot="committed",amount=A.RESERVE}}},lock={id=game.JobId,t=os.time()}}
d:SetAsync(k,stored)
local stale={cash=400000,owned={kanzo=true},life={},gear={},ammo={},saving=true,auctionTxn=true,rev=0}
H.profile[fake]=stale H.dirty[fake]=true local done=false
task.spawn(function()H.saveWallet(fake,true)done=true end)task.wait(.25)
assert(not done,"queued save did not wait")stale.readOnly=true stale.saving=false stale.auctionTxn=nil
t0=os.clock()repeat task.wait(.05)until done or os.clock()-t0>2
local kept=d:GetAsync(k)assert(done and kept.cash==110000 and own(kept,A.ID)and kept.life.auctionReceipts[A.ID].lot=="committed","queued stale save overwrote committed auction")
H.profile[fake]=nil H.dirty[fake]=nil d:RemoveAsync(k)
pr.auctionTxn=true local before=pr.cash
assert(H.economy.spend(me,1,"test")==false and H.economy.add(me,-1,"test")==false and H.economy.buy(me,"braunhof")=="busy","ordinary debit bypass during settlement")
assert(H.economy.add(me,100,"test")==before+100,"positive earning blocked by auction")pr.auctionTxn=nil
player:SetAttribute("OnFoot",true)player:SetAttribute("InApartment",false)player:SetAttribute("InParking",false)player:SetAttribute("InStore",false)player:SetAttribute("Wanted",0)
near(E.board.Position)wait_(1)assert(street.on,"not actually on foot")
remote("Foot"):FireServer("hijack",player.Character.HumanoidRootPart.Position,i)frames(4)
assert(player:GetAttribute("OnFoot")==true and not pr.owned[A.ID],"forged edition hijack bypassed ownership")
local q0=G.quality G.quality=1 local showcased
t0=os.clock()
repeat
frames(3)task.wait(.2)
for _,x in pairs(G.estate.shown)do if x.i==i and x.m and x.m.Parent then showcased=x.m end end
until showcased or os.clock()-t0>=12
assert(showcased and showcased:FindFirstChildWhichIsA("MeshPart",true),"auction source car not visible within low quality budget")G.quality=q0
local oldClock=E.clock local t=workspace:GetServerTimeNow()+5 E.clock=function()return t end
E.lot=nil E.step()assert(E.lot and E.lot.phase=="waiting","lot did not start")
t=E.lot.opens+.01 E.step()assert(E.lot.phase=="open","lot did not open")
local prompt=prompts[E.prompt]assert(prompt,"actual auction proximity prompt not wired")prompt(me)frames(4)task.wait(.2)
assert(G.auction.isOpen()and street.menu,"explicit prompt did not open modal")
for _,v2 in ipairs({Vector2.new(844,390),Vector2.new(1180,820),Vector2.new(390,844),Vector2.new(568,320)})do
VIEW=v2 G.auction.layout()frames(3)
local n=G.auction.nodes()
assert(n.bid.Size.Y.Offset>=44 and n.close.Size.X.Offset>=44 and n.close.Size.Y.Offset>=44,"auction touch target too small")
assert(n.card.Size.X.Offset<=v2.X and n.card.Size.Y.Offset<=v2.Y and n.card.AnchorPoint==Vector2.new(.5,.5)and n.card.Position==UDim2.fromScale(.5,.5),"auction modal offscreen")
assert(n.status.Position.Y.Offset+n.status.Size.Y.Offset<=n.bid.Position.Y.Offset,"auction status overlaps bid")
assert(n.price.Position.X.Offset+n.price.Size.X.Offset<=n.timer.Position.X.Offset-5 and n.priceHead.Position.X.Offset+n.priceHead.Size.X.Offset<=n.timerHead.Position.X.Offset-5,"price and countdown overlap")
end
VIEW=Vector2.new(844,390)G.auction.layout()frames(3)
local lot=E.lot
local function bad(token,seq,amount)
t+=1 local seq0=lot.seq local c0=pr.cash
remote("AuctionNet"):FireServer("bid",token,seq,amount)frames(2)task.wait(.05)
assert(lot.seq==seq0 and pr.cash==c0,"forged bid changed lot/wallet")
end
bad("forged",0,A.RESERVE)bad(lot.token,99,A.RESERVE)bad(lot.token,0,0/0)bad(lot.token,0,A.RESERVE+.1)bad(lot.token,0,A.RESERVE+A.STEP)bad(lot.token,0,A.CAP+A.STEP)
local original=pr.cash pr.cash=A.RESERVE-1 H.economy.add(me,0,"test")bad(lot.token,0,A.RESERVE)
pr.cash=original H.economy.add(me,0,"test")pr.readOnly=true player:SetAttribute("WalletTemporary",true)bad(lot.token,0,A.RESERVE)pr.readOnly=nil player:SetAttribute("WalletTemporary",false)
local asset=REAL:GetService("ReplicatedStorage"):FindFirstChild("NYDAssets"):FindFirstChild(edition.asset.."_v3")
assert(asset,"no actual source asset to fail readiness test")local assetParent=asset.Parent asset.Parent=nil t+=1
local okMissing,whyMissing=E.bid(me,lot.token,lot.seq,A.RESERVE)asset.Parent=assetParent
assert(not okMissing and whyMissing=="loading"and pr.cash==original and not pr.owned[A.ID],"missing source accepted a bid")
near(E.board.Position+Vector3.new(80,0,0))t+=1 local far=E.bid(me,lot.token,lot.seq,A.RESERVE)
assert(not far and lot.leader==nil and pr.cash==original,"remote auction bid accepted out of range")
near(E.board.Position)wait_(.2)
t+=1 local c0=pr.cash
E.open(me)frames(2)task.wait(.05)
G.auction.bidTap()frames(2)assert(lot.leader==nil and pr.cash==c0,"first tap was a binding bid")
G.auction.bidTap()frames(3)task.wait(.1)
assert(lot.leader==me.UserId and lot.price==A.RESERVE and pr.cash==c0 and not pr.owned[A.ID],"valid bid/zero debit")
pr.cash=A.RESERVE-1 H.economy.add(me,0,"test")t=lot.ends+1 E.step()
assert(lot.phase=="unsold"and pr.cash==A.RESERVE-1 and not pr.owned[A.ID],"invalid leader was charged")
t=lot.nextAt+1 E.step()lot=E.lot t=lot.opens+.01 E.step()
pr.cash=500000 H.economy.add(me,0,"test")E.open(me)frames(2)task.wait(.05)t+=1
assert(E.bid(me,lot.token,lot.seq,A.RESERVE))assert(pr.cash==500000,"departure bid debit")E.leave(me)
assert(lot.phase=="unsold"and lot.reason=="left"and pr.cash==500000 and not pr.owned[A.ID],"leaving lost cash")
t=lot.nextAt+1 E.step()lot=E.lot t=lot.opens+.01 E.step()E.open(me)t+=1
assert(E.bid(me,lot.token,lot.seq,A.RESERVE))assert(pr.cash==500000 and not pr.owned[A.ID],"bid debit")
t=lot.ends+1 E.step()
assert(lot.phase=="sold"and pr.cash==500000-A.RESERVE and pr.owned[A.ID],"winner exact debit+owned")
local saved=d:GetAsync("u"..me.UserId)
assert(saved.cash==pr.cash and own(saved,A.ID)and saved.life.auctionReceipts[A.ID].lot==lot.token and saved.life.auctionReceipts[A.ID].amount==A.RESERVE,"durable exact winner receipt")
local c1=pr.cash E.step()t+=1 bad(lot.token,lot.seq,A.nextPrice(lot))assert(pr.cash==c1 and H.economy.buy(me,A.ID)=="auction","late or direct purchase charged twice")
G.auction.close()assert(not G.auction.isOpen()and not street.menu,"auction leaked modal freeze")E.clock=oldClock
H.saveWallet(me,true)H.profile[me]=nil H.loadWallet(me)pr=H.profile[me]frames(5)
assert(pr and pr.owned[A.ID]and pr.cash==c1 and pr.life.auctionReceipts[A.ID].lot==lot.token,"reload lost awarded edition/payment")
assert(not edition.hidden and edition.owned,"owned edition not in normal garage")
local garageList=G.estate.garage()assert(table.find(garageList,i),"owned auction car missing parking list")
player:SetAttribute("InParking","studio")player:SetAttribute("InApartment","studio")player:SetAttribute("OnFoot",true)player:SetAttribute("Studio",false)
G.estateNet:FireServer("tune",A.ID)wait_(1.5)
assert(spec.id==A.ID and rig.kit and rig.kit.name==base.asset.."_v3"and rig.skin.v3 and G.works,"auction garage used fallback/wrong asset")
local Works=module("Works")assert(Works.fits(spec,"cal")and Works.fits(spec,"upholstery"),"auction edition lost source workshop roles")
local c2=pr.cash G.estateNet:FireServer("mod",A.ID,"cal",2)wait_(.8)
assert(pr.cash==c2-Works.price(spec,"cal",2)and G.works.mine(A.ID).cal==2 and(not G.works.mine(base.id)or G.works.mine(base.id).cal~=2),"edition workshop touched base model mods")
H.dirty[me]=true H.saveWallet(me)
report("AUCTION64","2 bidder state machine, 10 wallet fault modes, queued-save unknown-race, direct sale rejection, 4 layouts, stale/late/invalid bids, no escrow, cancelled insufficient/left, durable one winner+reload and real edition tuning PASS")
end)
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
