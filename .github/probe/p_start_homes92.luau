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
local all=buffer.tostring(E:DecompressBuffer(b85("D77#Bpeb!10MxYts?$|kRIrYQxDEWEe-*n^`bPcCCL}gHtW*SD+Rlr~;Rp2O!p$c)#RIC?B%>wJv#+>BNwj(qRrMvLxVV%;0spz&!iI=Mc6WC+h2C0h!t|%~r`nwk2WbVJ1)~KZY{DRm!7$pSIg^wU;<D9VOlulywhYF#Z|i5+TbW@MMcg7gq9lO}<Z7{OF@AmLycSoC-{#M<>u(694tU@K6A2}d_&`YmB$Or)N+Tu<lsYJ(L@kxUgqbu<854%7W4bVHP_^34t60S|gC!c@3D0AUmf5s*R?T9oYt^^bjLp=HzFM^z4I}T&w#(z|wQ$Du(wCaCmh_NWJMp!cM73*^vdXPgv`Z&_tj%h#*BE0-mWTC0f*${&>a@q1r940Z%OGIjgAogOLCyAxFaimUwbyxCdoScA$~0qb=U@H$vNWSuRHJkjwYct)9@2Yp{;Xj%YmBvAHA{9gO*Ndg)~Lo=+j~FDwqm=HHV>p)g!RoRre$oki)CLiI<bncee20zY1JBA{gd3h?yJ+<S*zGLcfQ=JuM;h{Z1wCd+xd8dbKN2eg%L_5NEpBa4lGb2QNlnegpvoPsf3aRN)<4nM17``vb0th_@GomX+$Xl115tBqag!B$At|l%PMwXq_z1n+bcw6(F++uPmS+=Z01@ml14Ey_76Y4uUQrEE!rcG_?U*#S+C8u+I+L76lN)nQWoNaog(Hev*6D%CB(H_oAT$Y)~xf@Hq#bUt8u2&R*N;JGv~ipV;a`5tm5o*RxQpK)1>86YAwy2$2$(zne^6DEL%&_f!9+VEZ_yxG+i)YGBQ&KhXw{C0|WKgW0>C2Bl&8nU}pXdYgX#{_czrh<Rz-;-k82M*S#evXFBt}EJX;{h5SBtFYUgqQrBx#Rhwy;PTD13G8k80FXAkb^i-mTg0E~lOfrq)*`h7t{=L4=HQcLn{(I|RTp!c2cI_r*itW{(Wmu+_@XgmPqqlWHu`-1gxTguX$@5GGYph+YEf~(1i{+wSM6~34&-Ogt5lN;_$j3RZ%fPd_kK*E{q4o}q-4`M?*H&qy#@ecCtav&j*Nwd9w~BwASF$(BZ@N+3JPw_)_s_=6VDH@gDB|N6(n)U{d4`#xn#k=#w(&Qjt_gjeG_r*p-+014GLcW;^3pTmyq*css6s9ha&fZ3sqWE6{I-yTi{8fBolU57d|N0SH^;-?*?bkwX77y&&PjpDV4${!364~?5x<Nr!RI8d^Ewr7A>ZrFQu`u`X~v?Ek8}=7`|RSY@toMi>HS*l;#svyuV%5mRl}<1Z5d?q^W*usVofc6s$FU`rqzyg57gJU^=Zxab*(vPTBfzGH`5y5i=`%g))Z0aOw%-1lFWD3$8RUS6nx)$-6l&aNhOBe26ofeO`Pk*2l4UFI8n`F3(+=Ftl51bnmApZmK<@EYSkEmL|R!WoXt~=xa!-+jXte7C^ApVh_gnYtF<|s(Ix4%IFa>rAzj#~Mm26i+}4RqjXk3GX?F3`oY^gs6t{H^>M8d2Ev?#qy)rv}_8+2B`}q2fLg}p*%^D6db#AIpcUN_IX?cqKLOrxVO<|v^iR8Y{^W1lS<VinzQKi{DQI6e*zeeTRaBfy6+{b0-b+!{y-<&l?rwV)bI2DEkjZY6bUbo0jr3neA4xF8F`|J+9m|~d<u4L_2Fih8+xnM3DzF=fB+Rf~(BKj4K1*0({y1Cv*UKBSk<UP*EP4}PeJ$&psBi`19eB3h3Pw2z!3?lbJzRC^zxZxdsgnu*4ST@IZc#D)2RdHU|v4lM{cAJNa@#EpfVOD!IhFsHOC?VOE$=f#Fn@nUiNs)WH$k#o_!X-lk<1ZRAFy2Cj2FGK-P{C+qWWIyO##;dKoX)|~_&n@FARhh*cHu^R{@FsRuXp3-3vs3|42?VtEoeXq2$XoQcTl|aQ(JSTI@gN9V0b#sQ@w9Q5LM%vk!NErWMGu6ph5~FD5)^L2vRVqkirV{03|pWfz4BA8Bc4qOlJ(k7Sqsx!?Hm`NT=bO{;gmIBv@etDOiC4O0=NF0uD+{kAji|O0b}Wf)togwd-}oHq$1}uFbU8JZY$8U@~ys=i55|`4TFH1E`?X0tJ+CfB{OVP;x<Oia-e!Oe|1ANdzSoN+p=)0ZJI4L<c2OC`~JrCKQxbD5ao8f>H-1DlmC0_007e@y=Ms*INvA+!l6W$bO5r=JR&r;&&nVl$|_m(9o!G;NIAc9tewl*pW;=^Z)bzyYiOr0CtP4<fQVcAoc?UxgQpg`T=&}#imT8)GT@{%0*XYe03GowBm}x$B?EA$FcGxPkFp;g!*dkty;UQ78sB+J+IUnc4_S*o0QOn>55^OMQD>`hCjpC%g~i!Yq2{m#@1Sz(&bELXrc24Rut3P|G%X4hTT?6Y0Y2R4J@opFU=S9;_HcBwsT)(%wC8_Zcj*4<Ud@ZDI!PiMK+pg(!;T$6FZTwrjS)F#g?JU^1+!%EN5LY3#B^IHdactjBl1*n`x#!R&D--IvLjbKa4(>YcVK>>W#%N%@>SJgUK+MmM;&ntu;TP{(akPN^{n#R<*_U2F}mdr#9rCje`@;={#@ycxN+;9h|`ZA$~@lvq3phaojei#ul+T-X7U-zR>0#*g5ER<I`{RA{)v6Y?0#}I&V`cb_1F5tn~4vH%r+<*WNUmX{}hj_P)ldy+W1FSZ4ZKotHK#R)`X!;E64X>lJ!hiM9_HskI2vYA41W;)t>uRfv;+LSFBH*-81j35T;m1H<g*q$nsVxNZ|^!i*U{*t_>!_Z=77B-gR<`JID{^b8&^gi*0Ux(^=84Hv&|ZsRs~jY*Lnio80pSCwUZ8;}oiGkGW*&r$*IEduO_JOfo##Ec41%4*w)`~rRn=Q*7I;>M(~Q$Cf!XlxD-L1;SMn~)MmE{c^)hlVkesgT<S2XY?rjgecZ*c=|B<YKj@)`Gal4)kog<?W?nv1~EqI|jJ##CaX#vsswq*E6zyt@wuhbQcYt!oa~b6zknxL|X=mit<+6L_C`fgJW_T-u4N*2C(nU44HHx3w*P2!q7&Dh>Kazx<!$HA;#V`rZ;&Kd<sLC|5XQ4$i0zea&Qo<+}q5n=iE9Qqlj5}bWlFb4O%9nkcSAs!D<Y*i6iT__TpT1j<Jh$94bIC@Kih8HX8(k36E7jwntuVk*i6&SWCrd3<D!yo2iz|1>=&9Ul-ZJ?jy2!I%BtmBbyM8X<i3I9`f;x#+-WUjvzLjNVlO#ws<|x^$eSi!`U9ov*s*w@6A@~YGSp`S?kPVjb&P`OUV<RrLCS?Xx*B3sA+d%)mE(KOLf**(^hMmVV!+n>x9H8Uu9uSIhC9iutx7i%CLn630n&(ni!6Xg->?IFQeMkSku?qS~Ur0YOlSzezqE4iK~gXmy9+^SgzZeVD~E+S(D<E=oZ1x=4JI>TCw%M)pXWhwbeAMT5DFbREjM|ueIpC7sXf0cKrB<i)<XUO2xn!*kX5I$kEt&TL?5QRJ$WNukjYDkMl5O=B#4(>WlAdJ29=8rd2M~6hbKjBa|qcbG;Lr*24DEI$N79t{29a)*G^cRO?QJ_>d(SHghpZs=uG-4Y5a$Ye*~^%NC4X*;jil_`!%02P&nodVL3K8n%|^6Dm+AP!geoTr0E@CS2gs5f~UjaYaVI0-#W$2mys#|7vebs=oTZhA&M?I={}D%#!7-V!>ESb=5LEk>x8-TI+?Z8o*U!STGigMMSGsGdsC(>zZs`Fw4alI%6lYf2r-PlyvhJV_<Z2bXZ+SN)Hc@PT0LX-_!Y!`mXaOeDfz6IhXvI;~cD?ZsZ)vWr?iwD>g|q@cOxC5Z~aU$SINI<_81^q!33QhB$_Mn+{`=g3?kW9{|Ne=xV9Pd3UhR>q@atHe$!U#tUiawBPDUnI8(}d7%!-*n8M14&i3mHq#7Enoiix$<~cIT;qb+4en_|{nB^eVDEi~!l(P|K=D7JkA+Z)*KL_rYF4qXq3yMw?_j_cY~1+9q*m&eTz-C5am7%QePP1}3>zLD|A8YiWuDd8Z6kGaTxEmPfuV}UI^Rk0T(x>EJS)axHRhhiUIcT4NkCUc00AZPV=d(C$jAsqfecV1(}?6DkMm_vyhF}G)P+nEtGCkn_4P|k+xB9yXgjmN^I}Y9Q+rzTi+YE0bzWPFrgLqYty<UXYgK>A?2?c1m01s}I@q^1o4UTOS!UU8P@|Z|Gf!DY%X_y;Up{`e?sCyrYdO=)T2+<Sx>Ri`E))=jD;Hm~`E?^o(+Qi0gmhA4K81i1C1`*Os1zQsLJKg3fmUe7>ib!q7quBimg~eAn^`=$5JWd*Xt2TAAZpYqV&@J+mkhdP#4l{9%y1Gzmg$Ygjmcpo>LG~M5%+uuP5<pdj9@m$eGx}oM`Y(e8wY_vAke3eW5?JX5C{YU^$ur4Wx(Z#+8gBmece(ay-^HlC?0~4pE;AKJ{>fPTS$TlApl`2@%S+7<X#<f$`hk-*6zZumBM{R*YQ*oY{@O$&^apJRvrgMu2Hh-Ox{L>nIjIb%S<qo;%6JhZ8O?5HW*4z38k^YJ^!hE8I)&|qd0w@_nOzdvI8l$nwT7VJ4lbq&|rcOdeY@_eV8FAl=P}#YcsyA7ilD#oTnzb_eI^-$i3z{9DQLyqM7yK0$(32MA=#wqwKO6m5{cGWNR>;7L#*Hi+LrDDo*$v_#Zj3lu*sfO6+_5(cT{tDRO|H1{E7ngbh@{10qZhcrXGA7@+fWAvbL=NZ1<9{vx(TXY@9nLGPii`RW_-h@%JbgAxcKknmtby*NJ>BM+IQPshxSq$WUt4yG9b5+x9nLZE@kgc1czC`}@ayl(?Ip(c9*@*y?tM<LDFLr&ry!i|3&hLNZFd}iFljazislFED=I2(EoEu#dHbz+==Kp+l+=yx1Ro$!I5PM9P>acaWg1H>qH9=MH&TjI%87Rcr{zRpxp6qNz^!9Tq-H#|CigJAG6c{J36^kH7TgLVhE2#~Bm-w1NpbHn=Z{}jICID$O&+vX{8qXL|CaZ(l3oLq;&M+wJ~>}p{#w)Mi<y_c>JVy~pzHh*)!bw>JEa?bf+e?IMwt5&r|z_BxDXMZETvpai+-~<AGaC!)aU`4VwsF9ZmKMgk2$Tdhx1oPn<BmX#vAqQV$ZuW=Q*jP!el`Z6GgsU}j6kBJde6|INB$}G7+T-SNG{5~PgnN=idN~@s6p6l%`$GW$WKM7s9|E|zi7Ein+9s+Es28iwW>aFtZ9II6b1kRNi2!gD0T3ssYL09puG<#VxAzy?5*&@)kKNaCI_{f38|3rx;W9=Vt?CWb`6bn|x{Wf^4qGFm!U3b9^}b-iT&DY36ymO}_I0*nA9-r_R%aQ>_I#WRw~*H;uDM>4jcc?@Z5?r@zhYqre)yM^Xie{Zdp&U!b~ay<F(ujdVvoi!O>uVZ*F`SW`4XJj49hewhI$9g*p8g;alU4?{-yRYi!YKrij?NMEo5LUm1-*$4O=oyGng!cFB!!YS1$MU4Hq$0)7nJ>SXQwX4w!H&_`<;iECvCCWvoTWGNnjlp!5M&YY80C%!Q&r355_!GOOL3X&AG&YK*JZ8fIy&H(#w{*kannYSr~#tg);!5~>8HQv@Xjs8BLN2>~TOF!}#{R;ePoxwKhd*XL=sdv~_i=HKT1t#x1CTDv{G=ARlXTSEb$0;KtkvOs==4>5$};+zx!sNaD4Iw84<imEgrF{DCPJggYI+#se3oM2xqu8ABsh^ot}&TVmVdz$9nB1TY|ofMg;B~FlF0tZSIBupHI;z>+&aKZ^AI2RPn5<{Dwk@PL-9XD%-9hY+lJnvOi9d>S^Wlla9wzJyO;%P5JC}H{wDW8g#95r22Cx>E>5W)z0^AL_-$k*m`QwLtM123#r*JXFUz--3u6erTdcfPYPNijwJ-MQc+oQ0jh7uVQ(bs5EQ+mMjDr0+oq`GSNCgunyS2_EcmazY>fOi3}`WkM(sPACBd4wR<XfCmx)p-)0Wz8ymK4u_}2Px#49%P1GdHp?)kfuaAnd)3ERTPp8FZMGQ04o+ERs7wnW_Q=PHUByY8$z&A&Nh1*v5C{bNzB|d5q|t+n6}(;+AMxD5LXk4$9L~urI~#BNN=Sacl%H<z5UfD#f(T$hi4%k!1cDT}K`N{FwjMIOv;g|uOFp0PT~5#z!F3?e$ZmkIXiAU>aPx0okYKg>Mq+683hW`rFVojM-Z-VKLU4Pd7g+?rT-&>BfEsuhbyO}1a+#j0vMO;CYD^y6vlu#Fa(mR_z;%8lbcfzkDss`ZH}_#m_KzFMmR43=WaD0Db3c*Qnlz<zUlVRypWe-$VcdHH+8}+pHps_)d<}hoUemi>GtAz7TL{O<=y;kbq3`N=TPMfudLb>YDC8wODoeq~kk>^`MQZcu9xEce>+qiMQxTf%yp<)zYP5;-g4azZ@)PPfp5bK$gKg#n7&JI63P|AqB`#Ct1S}}Q#^ix|X{{AU(sC^cTy3snXa)3s^gfk>1YSUWmOZAnUUlF3S`*4RyVqkGc1wpTv&4@z?OJ_``uucr8jaRy`WUL%snKXO7+)X9aT>>Q{5l7Jo*Fash24@tcjr{{w+`rywij&=zSMGN!Cqdf9zP7#;f9g(uzw*L8{dYJQ=2a2VPDuDINuTf-$Drdy1yVPZJpD8mM<@kh0#g5?7TMK*?3wqR|?%0`>E9U(k`lPVTBv~gft#gzLaf=tiJfFYs-;EHHD;H=qrD|EUw)#>aaCRhRupHY0Wmp4YD{7qHy+4KvL$J$?BhDDIyZ*dJ=~s;!rl|rMO9)7j68KBD?cLnIcIfGT9%Esy%v<I4Kn<;<cj4tFrp0+iKGSoE~2MPX+SPgLd&A9v+xwAwgSe3)c{q#|Mz}zQGW-BF3%r^^oU0-gz)Ifj}M|uxSxeG_W4rpm0w)50b|m`Hn5E(5fiahKJ5k@lEv-d8B^fLHh6#FDddislVtsn-?vtiw=_aq8~@j*~I@UrSl43qc0E-;^~hSk!z*}YFk`*;=C+8OyNsQ^kC_mYL69Xdhh^t9`W;`KHP?eNm)1>UW4oUw|zeQH|0KLb<r6@-f=ol6vOdC#s(KR4DQ2qHeqFMaev;^w@&xEiEG$AXnIwP&3iE!k93WPsae$~$=;xL^6$d+C7EP{T?QH?n<HZ*B&Gbiyfdp8lb+gwV@eJ9R&#2qJ$Bwi*J)ujIxXz16SW#guG$_7%@)NK17`@Fvz?c|AxqS3l&o4(f2D9+MWJMRTJ}y^DWt9Q@>F$BCKV_`BC<o>6JhDR@K8&smg3nHDY1G<J1Iuay4X_{(y_9Hl-+fey*V3jleq#zj-g^3VQea(t$rKyZINoL@zt_=v8UMQt5IDsYHdcfTQ~nk5z0djF7jne5fKrQjq@OW({&L|-^bTdUQ_ClJ2djc+#2Ug(y!aMa$dA*OKMNm$$dF)0i439lv3=KJ?qQ>000001mi#$Bp{Uv#ZviT*xU!yWsK4Y&ZLuA5`-a^G6p$g$iTn=00e*l06;f{oDP-I3Q*lTbVVw|wtB3g)L2m|{yUBL5C3F|ovt5YJnj>^&wX7)(O)uJ1merWunGmVv~&{v0JqDQJ4jpBvB%x@6{k*>W8JT+YwnO~4P*3HBHg~<<4d%5KF?V!8!nnH+YT`HZGlVSxaUv}A0tlq5gu2*i%RfAGxaU%3e4dv0^{Ke@qC0^{EWr%d@)x>s~(E}G#F|5uzVtbL@|@pegt#)%hzPRk~z%$s%**fy?|A{mX}f;__xN$+*M)Rn95Q@X?Z}B7N@-qF2si3lLMjwM66=f9cWS$0iYNT{5DQPlb-)rE?V0Ur+z;_nHjIs5M{3i;`4h;8y(a~p`VWKt+xRwo7?dmy!GFN@H-J7<PJ!;DhTuXGVYe6hb%^@13lhxub+&>e0i3vT`TP%eOhglS-?xejm$4Z47?36<;ogz2}zE_4Yvu)J)v}G6_Qlh(d|w`3+%}<2s+wu1K|ye)w})2w%j`y`6fu&hfYtsEcstsQt4s#acl>3vaYUr+zc7=3lOOv7MaJkoHjqB<HDQaP<P$Aeb=MZRILL;5Kz$85d#u7a_+N7eHuf50CWY^@=?s)ZMZ0+i&uZ|Gd<Z2y!>FSz<RKNp_eD9&+ylU6+a%n;h@y37fGh~`<PjLZw|ySL-k*W*!RsaPu0#NjrTz%>dkdE`#g^JYUVv{a%I%+CpcHz%G4VAxL`Mz8gO$9(U(hqn9c#31+<MP8+fw_YA3wZj#d=pS_UQ4Ip+bDwLSIpucajW%-(MH8}UAq%e<M;I1eyx?}dS*E{vh`xb=Z-aOcZ&sq5UPuy3E62(m4<D6f#e`4EX*HS}|Q<gY}X7=bbK-xBOMSo3gRYw~(iNqQkauIarGr1-g8M2>UKI!G&Ip(dQ3ZUsPEl`c%+R3OgxFLb3m8|TtUCgar(DAt%up%j6NVZSi%7%w9*+7#Te>gCGOJV$C81ZUHKgZ9HBIf3nfh?t`1wB7|nP1Q+wc$A>z^wy3KYD~D|+;l$;Ro%Oi{e|Asamy*>$C^VArzrh7+MhTf5s_gsJcgP?_#S_SNDN(T$RK02ica}XS3IR5ELCZNI&7YInRqM<1EI}#!6PD};84g;i?)^)H9A|d5j{8Z!buZ~QbyLWP<grV(ikP>rn7V5u7T62S74Qq6@)l{#q~<ANKU8hp-C>4K8?^=%F_{rGF8GAY{SbX{GJpua?IAKqJx(g0O+|;K0smZ@^ov%YnjUz=izy=ncjVWF}aCD9>{aEwlM-Ri$0Q$_EW29{hr&Bc3s6Rxrl+*sBdYtg!-EJA^4{c!C>I7`1A7Xm7GK6PN`|p+sPXVOqP*k%aZrQMI;+Wlmpckj%`}>+)GGiCJN9ejJh*iiAg>bIgSwf!BqmDI+$~9>7%G6x=OQ?eZw+yA2MmeUMtWX_~#?q+vs6;TFDi6OZyy(4ZU+f*s(|S&}4ZoCYNhpvpmLT9|O@x)x>y;SZO5>NdZ`qmnqbp-VDC!V~NX_Q{#T#odcOZx?XdWU^nkQFUUi1k7`q;l=qyKFk6&PU}lbQ+NW}B(M%o50&#kT{Z$tHqW}*z8P1{|(517el>VE;>a8i9+FWU<B~>qxfXEC;0}fh!wEST6paZ`QJ7G0!lmbf{%!kQ@gOG28lByx_rw~@fGs*FRFUqYdWpe8N9f-i=XcMKKF5W`kJfdJi>EC~#sX<Lss1KkeoYS5Q*FS@T-7p0`7r^~T;^1`t_hg}!ZN^VsO$5!ge{FLp$C6XyJPZ>9XS}KeKTzvqad*7m=+Pg1ViPc(&(3;nxk&AK<Q$L&{hY^Pl3a_JM@*qD5x~MCB@3>EDovF<J-8zPMAC^VL&;wf0WNZEkb#s}*G60_^{N`{A4)ByuK|U#xwjoKPpS$q_f4{=Zp^WpK@T_VmkqyW&etW8#TO9M!}HzE^{Y6nE!YBa$T!}EY@v(vv5gj%4D--X23elswhL@QP^8XY2Y^k+Xz(WgC~v}XK7JTGEHFy+TDQZP38;%&4Gy!~bwP>1)#m_G5g`GDHU}A;fIsaRNNt&>vaw^7Dym(Y6}xCK{mC_i=n39}3y#6y^q>4XDyW*R(t8zsNPQCkT?pEZ{f)cN-7Wz(FX~QN2%m>YoMzN;4H5=a1kmwvaSoz7P3mS~r(%GKlv0BixjEBv9~mmDUC}_{elxz@U1gNBe&KWkyNbat-TV6p8iaDXl`^I{9I9E3J-|3O+O}sF)+i<{fX^20qH>c(W{+bOSPvNC`u$6nDL|_E7F*md?AsF(Ng65Wz|#TN)dEoaOziq>;=0~^3*yN_HTLeFv|m#buXG-{J-Y{hlw#Y+Eo|yFfL3Byp;Yl5fXaJpw;|!!e5ktiU{#f1@_?(X9|ax7OnXmusYyb1>r6}A*EVakNnF=<Vc!l+`fL?>1F>Qt{EaG*A~uZZB&k^-RuxLosijiBMlC8WC3fsla&a~$fcZl*KsA`a`LG%a1Edd&D)FYMdG`SA0he5S28qc9mR@&auWgr924B*>jWX7W9~2HisMN^zPlR;qPdNNft+4Q$o4(B~GMUTA%O5=aBx;6z+$QCrEaSx!6FRQmAz&tzeEscDvp=h1<O{1dRt1O^osUDy74;pEIt0*~Kl3yoC%9s<z0Bl{CyB!XN0-NE#>#e9@mTXwd`Lv|@!AcW`KF7hVdqoyISzw*6naN3Xz1TlQ79V;L_Zug%~Pa;gf2;mlFTt~|GhB2{JjX@YkV$(@ZRa0mguqxJg)vs<S|2Y;Mn?6EINzFt#<U(#nQ4lMB|+)NYt16>qH=Gsn&Vah}hy$7mXNPOGPnz%;OB$OKidf%YMngx!sDNk;M4xow3X5Wct(D;~V+lfSj$R@ppL%(t(heW!LGbqAM!1p|`$cot;eII-p(GSLnXu`T=4c)EWwC*r~VR{d$mtIC>ChZM`SW;kw>1#7Bt&Hq(N6N|z^RH768~DUXz6Plw6fuBumW<tZWWvoW@}KdsKaDsLBA^^mgKhsBe2ub@Qnq%jSV!3QP3?6in-yF`VC=Ho{LUwUwu3BT3S=!Ghp*5Es_cJE9v6duJb`DhNNyM$4b`74;P@Wr&SIbCQY^Wz^2XQ3pAl5F>>ttqd)7RCQ%#T1zXBUsM21i1(duRX$PGk3eI;--Ifyz5j`Ln5Oz0X6!CT2w#LUl9A1m|4S7NHiH9siXqmW_aTL->&Ib+PGV-U*)~9E{C;qSyr|A_+B$-KjS+92|#|qpD1Sy^Pa|<*PYR#b1b1<ebR|FZX{kuyM#{XHHxHrMT;bCOD|F(I^m42z@{n`xNd8@E;<f)4R3v0q|U-@sfp|GjiVlvTKvjc>XGQH;d#W~U5>Y<c5myY#}ix!i9)zlB9<pD4_y)q#gCL6#2$|T39QWcDgpk1W$%i}+){<CQ>1kIY`rX^3Rq$SR9}<0ce4E_(6|#=MZ!vHl5Nl&0LDmq_W7_jv&uYDW)VfS=E*H^0IpoF_6XX`WIT$IZDuUbp}z%amipZ>f&~JhRiIi{7NP75@NcJ0z%9Jls4ELk=H9!Kt`f$9_33mvo7pQIu<UvhD&g(BnT#ebkd&fs>t+rMr&al(Hl*yT-4R}`@VLS>uPZT-1wGYGZxZG(Ty_(o*hWg;_|2v^#PeF+s=z8?ZXjsAb0&Ekj8KSYbo?_?5%tq0;#&f~KV1=kW8XN(TdsLfy(yc)bdHj*!4`3pAhj9)la9lX1HEbl<$l<o7sWXmzMi$EO$e$|d-djbWPq^l(3rGT{{}haSf^X9)VS}pslGwnoR3q~9c4ycPebi((4#`}t3d_a=gN33^)Gs7vW;dh9Y&P)t*Gv`-@ciw#Y-sOlFS9+bgcLk(@A`K6lBY&dw2k_!*G%J%*#OqYV2PB{;vWh_#Kw}Tv%Y2RN*oij%gjtKU7S6x!~?6$w!E@I%Z2}6u9FXjDckT@#`bg0#Z{<#Zqm~wE`&gve9+%N+ncW`K;*FH1vUYu)x`F`4u!+mfvO;rOXAq3B3@F<*bhNU8Cs+1Mi%Bc*qH^F6R<Vs4+gMpgo`uhLfdk`mUU6_5n?R9y$hdV;czH5c4VuT_-6mBMX<*Cx(}GN*Z}KHP2&D+l#2lt0T*DC-KsNPzpmmVO1%!=_;sPeB)KhnBQK<3?KnQ{lmJQUCY&Z2u<w44Q$hosFl<B1(UUZnp7d0!@#bKgUEf|Vy@w<ufn3A8dwG+mR5PGPKr&W2KxS}$R<iO`XfTATw9HdRYoI;S)}1zhml|G_z&nF+i$OublE4oFZ4lO9*&m;5aQwEr7EpBM;wjMf`-(w-W2fB24+!$GtLKwmP9@&XC1}$bpnw%sJxs6Ihh}OLDQ<V?MCRo2T2n}uvl!NS8K_O%Uj`CmNOl-N6P^9^EUP&bbJnceeq*yq46AJIsGw((Bz-{nin?z|NKYS%NGlP1gVg(+8TeCtDJ}yBpaZ?TIBpRi+;*Y8|*)+EpH?^?EsrXbpdfhZzSgIEQ6-rt^a#`*TH+;i<K^A@Y}DDQI6+LO?%;kIRI^qU*5V)MBuF+rRrTG5ZgC-CsrWs0Wx*@LED1eFLyxOUXnk`?ubE*U^f+woD4OIG-@Umb~L?Wf(RD8r5&RpB(zb`w8^GB@yKRVAIG02Hl1V#fn9Ku{A+9k0Tf#5QpE^Jj>eY=o%8pC1PFL=b2P17Xe0=swapb2y>J4W)J9V<;W_k1Dvy@n?L+>23OgMgLk5w1NDUVxqCF)PCS}#X|7M38CqHz+6cj)FHy>qD_ww0v_bo)lON5o!tt8qZ8wBp70J1XYiG&#_|LF~z$_Y=m+Od>6kXLxhWgr9eiqF|%AIoE!s<w_dAW+q@k^ZA$kSeb)8-45M;Ik5b?m6%}W~EaSc0!}VCkbHUG<<LY3#%!?y<`*58`ga5-U_PaPnz_GQ!UW$!AizIs2oyr)9J#q>q*JC!677$BwV`fWS4sjPgbD-==fa5Q@32H1(MX<Cg(L;n-F58ACZiT_<1i$TgZHUv78)CvZ%~vBLLJ`u1G*~CrKe#<Qxdn1)bm<M9J|ArNS?vG;vyKD<z$gwlzvS0DQ%y+j$J;IHOZ|Xqhr*Koqr#zMQE@D!$jLjr@YCLKH_<o58hb+}U19gIINc?i8U^2^+a1&_PFV;&fq&Q48{eU`hUs$~jITqlMfCGB9NAOj|%m#%E1P(y2>&2Z|V{C7MGMOTfY$wo~Sy&AxZvIdTZ=jwD_MN26PjU9<7HG~N4lEu=fW16+umBuzxMjt*xpqFgBWhO)#Re+bR4?t$Kj-P(-s0fDAQer1yfyxjQ|L;`DDNi9V8oARY;rmlE0_lGK0j^>U-C|Q;M3$Z*@b}xI9pB|N`75uo=t~DSyJIEn$UkJ)WBs3vCW%E|d$blUJJ=jPGdy&>IC;e-_QgW^cygB>DP(%#TQ<fu7`7Yt#-bH|pP(r89iu5I$lmNa$;R|S{`r5xK&gh<!3{g)8oWJBfgEUWYxn?|gIli^nstjvhvxJ6AOXGw1QMFN;Q~)oDJC|?A<9y&+{5kcg)J67=aLvX8`M^0JAT#htCK3Rw;&T-iJ?fLnJ$YOtN=G5+b>^);$KZEc3WPZYW_a=eVt{>q11Ym{`x#UVnu(!^>h-qL(OM<UJTgvlk@v+h$X`hEf?;G3Z*6X<&J|zl)e!9el-d64%#>*1^)d))wE%6~W+D>Am7?qzc3VSjw2V*lt5^*jR(^#~`I(Vx%kfy60yE`U_0epFSp+znLtrcwFe*~u1dHm@Tz4YtyoiQcV2e0xH|D-PwD?N9s%FN8BmUj%23&zafI7+V$~=O-{)@DoxnT~c10*(3d|PNrV`Ik_vD>?C99c0c>gKdGi3n3H^;=SLdxmzhcpidKwR$vp0U<rRiQ=<cF=u1H$N*xUJMRg*(i+yn-*8|ZS}o!^bY#Ecnotkot}yd#Dq%&NT|K;kF*Xu8`U61Zjs4x5Py7{7sAbTNSon~JG^ejwrC#GWixOY8B;4p-yqR?&y+$){T8AZh?Cjb=6d#zat#FuJN_TLtKqv5#QFjiEpo5G`I;^V6(|?ICrDzjUR{a&Fj^l#d#eF)d^_1!<r8jUVQpQ;}IXGnr?vvCcr^ERE*5dbM>{GGP)n!Nt)zHHWLKC0y!5gEr1l5gG1`k?NGTzU(U=gqxMpG}cl=@|_72?RWBc@8J%?t()PLD0z@r2=*ZT4AV`IH7uhu)uF7(`p)l6bsLgOHXEk(THUF?_8fi5D}(aDZoOE`150F99LBfNFgKbV^c{z?CFOV8wZ}tA$3JzFh9ni0orDE|e32L@NY^q?>bof9!lB2jv5BeHrIlL$IjV-sfFCnx@3IZ6R3!f-%MyG%U>NVB||<`R!I~ALSMcoWF^GLu1G~xjY{t)urzrw090gJz4MtCkvBGPZQssn-(_~!Q>~ZxL*)%AUJ<kB#|-C{J8yO<?ZGSTipu*^RC3sB)7b0=lCl6vWg5;lXN09b)s2SG$t1iw9Ic1)I|tvvj(aVuDbY3iOmZ+%xj_^&kX6LK%{9juPE;%jU$JqIFC-d>6v_ZDQ1}?i$|COvdI*`ll652bjw6KouZ8OP#Ffl%3)TtK3I$vVOS#ENyBfVjq}Psjz}PO??k6lK{Q1(lL|AkAk-aYd}m3iT@Fc5{V^Vag~e#gbVM|1?5wl{4Kn<3(WCG*#R9gn^T?L;<lbc(0jNF?Tis0=XJO^xUyhrY!mKP*$*(G*(PJ9H#0V1TorDKym~8ss;$VPs=+*khlYNsk$IDFyxKMb2G>CuKB{;&c5xm68317Cgd<;?VO5dSF3w+{3{^v-Z1A_;4l!1jh0^230iCm+`f8Aj_t*jRBJ;Mh!-cuqPy$_lxnHxQ|ckg#jo_{k8?FH_!KE}1Z?-GcQcM?0rBB)e_7kHfTU&84T{;UcU98kCj61I8N3K67)gUSj{Iall70-=e`2q34;WU|)`!)UOtnCo;dL;q%wHojP2f18-iX^jSnWs4b3#@+e!$j59?@nC)Nl)KUdB8yNe8iwjH!`r=#3@CyT<q&BmwK9|n;M#<py;?MjL83zp69^I)Ji+(@#duIeZzGmBA#<h^n8gjOR8o7fw1A=#I>kKaa*ayl(IGGhEHaAzGbgsRxG=bdQ_b|c&xUb5mk8V>KLf770KMDV`D%n`=-yzOEfoF=S}PE+nga-#I4<&|2rMSTZAZN&ih1cSn6B90u5GWZoC%D%uA>KyW<|c1<|f3NpZtyC#^4C1Ss$zQcLAjoFu%sDffuLUf>J6zx2*LZyFDwWi;*xyJ7v=WL?<nHou*OdbXEu}b&a^%t{w=V&!2FPS$D(a0J+Dsn!@?Zq3cexXnN0ryz{zjHoMJ`yV(3V+@FVd7GI3kRSK1&Q{4p(H(QbI?#gLX{o^)hc;JHEg;4iOx6wmhP6Fkq4njThC>A}0jHjSRIHit@XZqHBgN=u0QN$lxVLV5mMJoDADMlyxeB1y)vUw>OfrwV^20rk>g!FexG7}X)l76%@XHe`ik7I6&rbbyIxdn5bXnDCn7!6?IVUKiwJEA_8yH~>Dd68eISk4<E@J9n>g}MTIzi$vM$UqQy?1@-r4^h-F<3b`s#HAZ_6T5fsZn2fG0mXY+T?(T?6(6{x`$$=DjvEm{ne56c5!1lXQ~zF~Qumr2h`E)Ver`8EpP<eHmFoR6g<w>!uk%JoGY7r!MC5OMpxI0ZGLo<Uf|b#dA$l*@X;*6vw$=3hI5*-Shx-*)zl%B0j$Z>Q5rqBSkMTtjr1ukNN79yJ3NZLoR#1?WoH@gohkwI3UOq6233D$>=Ap~w74#&QR*8>tnDY-9(_MO{Y^)foo<YRQE--{<XfZvHCv%n^RgZ`&;1y$@B(oyU2O7mrxrO=H5%Nr<q~{te{~$G<^MvaZP7U83=2-$vz-J}+&KxDM+fR~XX?C?`IWq)vpH$}y&8wC`_%IoVE(7v#01f-(7=7=~AQj;_LO0@W+;N4@*bS+U#pV@t)V?c2ifIiT)Q3%5_iptdTUT1Wm%*=E*x1;MMZf=Q;%uDR8l%}W#Ww5J9@)9a$D9CgB>VV;d@p4VfzL@^8w4Z{u(2Q6o^dWG85vXxk___gN>Gynz1{4RfU5uu&gvTX`milIpmdp=<532{C^MzjM?>gwezlPb@`4WVLS|o+dP?pkh|ZhO)5cIXQv1NYMcmya=9#9WQw5?#9aT&H&F5VPPZSHDeT>-n1k}x3IK|QwD6o0gu*_~X2s@2lQ!mR!VU8J<x#L^wcY%_wg`B1ny>p<aqI_cwe5+K`G6)oQ=j(vDCI9Cvs*aCZAExEqHj32^;OZRqx4z3!hKKIl^%ojyIEEvN`3N{LYYT^2$TtklsPIgO%b$QLtMn&!%*INhB(<{1=nIY19Q#SF3k1JfEI#h3W_a=DQPu9NuHnVr(A7TM(j(p{Bt6$O8>F*}DDhXlwO}zrmm3R#fG20>9cFmkumufG&kyc2Fk%Yz#z>e8LidCKoEvLWs-(-bn+wn~&<mhH&5=uL=)$T3Q3Vm=R4O71&6_ZiFtNAN?w_Lx!k_Wl`lSi#wk(km$yVeW)Eh!X2n=A@QU4zkzGgp*nb9D=wxm#}Rc;`x1uQV-H2<0gZ-y9r$POwXMr690PFn6PEXizW;NAhMU}=K7JaL?qTiG8|%rJfWe-B8I?=Z;Aq>PDm8p%Q8FX2m0V}{RKw=*onXQCaLD?0%R2V+Acgye-(!;+rBrb)%N!2+cu<xsER4kFc=k~oNF+X(P!)R8%ZDIAuPD6-)v!cV-KmU?OfP)!dB*i=ESGY4pn!a1bMXQjD)VJBewOIEDLMjeF4DC7d~TuUm;^r~FI&Cf@lU}Kb_Cchu>p{PDzVT(!Wq?7iASoR+&o6vgIz6l45NIBOx`&ht(gmk(11RNvt`Quy6g;qfww`lFESkC|fNR8ndP2yOR-%680ta=q<>0v;g+df8W&CVuq0BG;ODe7f_5VKUB(vo$GQx9rG7ZJK#vYBaJ9v&bU&Bdg;ZxW84NTrg!-q%->s-VY1=0=ynCgtv7sf}fuFb%Mab5Vj+O*$rsXA~5E-2Y}kth=1*ak&BpQ2+w0tfN5}7x<<4RK>AY>k`B%T6~v>C8G1bUMgi=CsPCO%rtbImpKsZ)gBGcZhlxhvSh(k5NR-gXEP@_9*Ph3?Jd={1^ZTLh#O5lQTs%Zbp4|{4W&O=dqk|(%IE2Pms|+)nV@v6|DNQ)Nr{(Hn0W7RB8l26)e;{R6lWoSBopr&R;`>$!X7MnQgGI3sMhG3aA$4M!QYw*vZKeMwH9Su0O=}oC1oG|X&_%+ByIT#jJo>;Dr;@<@TZhE__Ks;rW;~vTmkt6*Ueb8+WKm|a4iC`Rv<FIL1YrNJwE?h09lYY<6_Kl-Wm0)p&yhdv~+?*!q@p>Df@-7M+em6Er_#^7zU04iB`M?(y-X|1#!c0e5svFnDFfD=hW}`mcX#3)T-_Z&iXCkc}Br#T#ury@E|1-VU!pyCeYR(dP$^b1=upCb|sEc$D5xvGIy=eksq7o=3&7qE$+mXcph2ovl6LUc<x5B7HzHW7rWLnsz8uV072<QtaF^uy$|~MwL4q7GdRqP6J*@&pcCkn<OI4mCs2tJCL2f7>471#I-fN|?|9$=fl<5^i4Dc|PCH<bTmybYhh*J1AalGHI?W8C(|WNJs|cTwlH+OK=D;(1N|)GSz>8Q@F)+KwH`aQw{#d=_p({mRDL8SNdb4iUY4*O55>l8ZTpH0ls%(Dd0eSVpj1jKt$hrWa->%ZQ@AQE;m?o|QwUdN4(;`4jBSIladT3hk-%GdX8k8FY<;vOV*zTb;jd)N7K4sdS5*Fp5v$@yyb}cRn{(6M7HN5d+pLE&*RC7DE<dG)_DLD)BiDH0Q$d6!Q(&SHn0r;Tx^S7MHBJ=a>a*KNhZK!n4e7jz6jnRh#jZ-eX%yOyLxsX)ydkH_Av@A&|E><<;Vj1{_f=HovmIDz(X1rq-*dKu9)_G7Uy~<oDC2zsb4t7WE;7B4nv+PI{-)2pv`hA6nE=?dQ7#QV-jmRRldnjfS)b-^vcf5ckj;3-kYXfp_RJaBghgLMOXlyq^lLNQY;7hfI`e(rVv=Nbug?8n;DFb9#y)5By4L<z6Kruh&d`)uw(Qty{1`X)GCGO^Og^bucH-nrIL+DFWy{EBQKTAz)KS`;h0&qh~$@Y)J1N(}lW+Z=N-w6fF;YrP4O55u*LUM4eS86V2nw?wP>9YkAXnb0*<rIpvXL3q%z<~M|DdIG!PS4P;RlebCV_(cXUd&is)6xz8l}2MSY~YedW@Hu-+!Lc8cpMNqezI-~;a?>bMes#n5D>nSYmxXVQGq4M4iOPKh%H`nD%}$M<e!Xg<itqv2ouDr$8JXrnj<;vvO;)c0Sijgok=ldxk5CfbR%XI+JcsxvPRk!-I|M+DRlRjj{)(LG?7?ECp)~I&ISO&*sb*l7=toIGcZ`?JWo0tLA|}Wj}o~xFJKuDk;-a?u=*3+AMV>Uf<)X;#Nc6f)v@7xHuqA;<k5ySu~?tH*kDQV$meKt0|C^S0ik}f*4UBtA1=<UD4JZ3?j`%)yGoZBzC^K+xTYZxNckF-y?n9K<*bWYRRh*SP0F-l%07m&rpcsXv^g0^#{B(H9%3MD6vDI?g`JLj0WkD%SQm5T{WXgBPl3)80%W4r7<HgPk(zE{UZARJSZfU0HOGsWA#7|t$Uo#26_X4ZA7tjSViDG&b4R?r&n;>>dT&umAeqJjerKtUA36Z>SQmZ%@6G>bX&zP1n?4T9{AxxtEC7)Wh&xysfM`xo$OIDPl;vm+PwJKdI%FWDGoxYu!vCXD_9s3p78u)aFWYAO)F)rkB(5FRz);#|=BBH_?Cj(z{?`7{IqB9tY6e4qv(bu#P%wqQ%$>nq90yvryy_~Sbp{jCPx{ui)PX%@zbD7hKzGZ+@4j4cD`unJpy}h>ZFBjfwKli19!H8&POwETFSmTsbwAy>HWE7j$01Nhd@m_XR`9Eh*4Yh|9-JGREJSFkmzhj_5f6Yptgh3`&n!$I{CI`0?I4k$xDr~XW{IZ;>oSOfEFjBZ&~*2a_p}-V>zsDVP_!}pz?%W1=KZUA0p40}k92zbu}LN5I8*r)V#g4YV+M9KTjHO@e{SJ%1j(x-@;zmNij^nvRyF6KqDT4!f(W1yjhT6dpl=eJ<<S_d1}He-I&k;m$GrqR8BnsmS3pp(j^|W;1N#!e>CUq&V4NAoM$7<&7$rNZugjY~#u05^s+rc9YxbNDnc`bGS0-cQc-}K{W^)$BGa9bY)Z>J2pqoSl9^e5{F&m;mM(p{+V#N*?5vDztcbHF}P{Rh%JhZ-)HZQQLz<JP13Ev}NT`Eu2@^tlN4+FQ`kTB~cSwGOwzQBRx%;6f8vo>2z1cur$A{!~IZokh+1xNs2O;<*BZpAk_2xhV^pU{kO;xa%R&?>9_cY|7>#cfME=P%l%>e&2wpeJ106W_PfjO4C8T9>U6xO{y5Obg+!8{7L2@nC-#`ql}fV&KreOI~GJ_5ja-$Rr*kZRPHMapj(b&tQ=DN1I6#U`>tlGei*r)7g%&v1MG*@o2u+<1?95Dqc^-;P1`Z?{tYzInA#0-vktfwoq7r)Q_k;RmiGw^bB+ahBC9u1)Zni^g%-zjAmlz*>L-Vsnq?xuDOH;of<S!NW&;W1ma|t7MR$|<`R_S9$;-srPDuD-Ig%<VR8gPef{oJ)im=~5&Wsbewdb^LWS7-*=Uw>zKEtr%%r{L?Tv~o)3=->DQG{Yov0CA^4#P^DiYtsENZaCP;Gx}5n8C;2|d3GmF~lK4A)OTzq=j-WC!3WvQR<!{RdF50f=ROrb5DBUNNOj_uW{<=o*}PSfi#6#AlA<7Tcm`Co}cB$D0(G%0roSs;ar~Pi}%GkO~e`4N0Ut-)4|e-1Us62kX_Pjps1s2F|{|8(H7537&8b1jcHU%$DcTCnai|EKrDpdw-(wMgot)u^Qa<nqeu6=a|EUZaq@e3M*15;DX*PGK8F??P`T4f~w{?DB^I0a0fUQKJMacmR9<14vji~YBXSqLW*lKQfAV`@;48Adjv2U?UE&9asgd+6BWc$c$xxOemYKTr4H=%XYA5=+Nm8=w+rtNtOEtL&XzspX;0+c2D>yy7KPqrSim;hvA4=)5|#(Vy-WERgv^{S5lmspg~ad8rTl^c<yf0sMvy0G&h7`H>Sz<Vk`H)MRbwVp>330XJAYkPXy(+r7%?l%d!YcO=`=PD2Tz~LcBQE!Cc^NWz*|)_Dii>~WuS8rs46jQ0&gc3qu0_IRDT5*8m@mHDbl#n59uB%vFH0wSs@<S4VJhRg5k;!wQ7L3+w-M1xp+jM<%^4c)j{fx?vTvB2<L*DDR`pdf%wHtzXXh$gRVmABeUkhL(t?1Be|=ajJG6!SVSJj6q28D&U2SGuCs6!Q$7rEW<`vGq?kNi7&J8>>cL=rGh2H`+jy24!H?;Ug-fJh?U2kvlPDCKNJnk&4u#R<gh<iA%y6raWP<VlZF2cj23`g2W=_{sF;);I7H?NWsqyC+wrtDBY459?w*+}@m!DAuCX$+6+FVqv67!(pJXTa|_Ci`X5KJNlG0q3X0{zldk-^2@P-mW-eA}CUk5xbv=?h=PepB(EXT)hnzyhfG5**q0Y`!_d=4$&wvllg*!c8@NHgnv3wD(x^?J!j0e>^N3l_(cfn*7eC)~RiW1?+%(j<Sx0>}oV<sM+;hW7PK+ZzZyqZjl94f5&gb9-7I&p!Mtd>Wwlp<7Sq^KZsB?NM=yvMRwBYzB0{g>Q~ja>gvBK9Uo9Egt1U-8=wV?o{n-_F7{jaLFAro+bqV5doqZrwvSkEV2|Lnzje#r8i|B|_1E%3gO-v^7^9hvWN#euCmNkC7_XE&0+Mp+RD2rT)kpi20EM0?6o8zrWw`&gs;S{Sgrg(OVDv{FVvJRI|8t7WCt<0KYS6HO$Rw~)DlCnv)$)BcoAagUf*k5AvRIhQ2}z|XwA<vMqF(riWHo@7RiT$afh?p+oqlY)fM*<j>~wxAxkP9Kpai+2e6{hmd(IjfAD6s!IWU5{-(|r2elujd9JA#ZkvK}tJUjDr53@zZrBDOFXx?r(;fbsT&mxk_Rk%XLv~G3_nnvqA1h0|;^i%BLwJC$J#|GD=@xv__b_gu7a1!JG@wcJ_*u;d`iZ6n-2`Rm(If}EX8nV)l)VSujfpt@|0Pv-_rnCyTN@MJygD&wiTdA9o*PR!{P0jlQ8@Ava&7OgH3_>uV`Y?EuShEIW3_?d&Y;LJJk?k#-bHN3zc4NtcNf5Pk&BrZJq<27UFNricb~+cdAT*j1f%AN5I-}!;m%iays<)kw7#({0IW!Qp2I2QdB=aj1RxZkLynquF;bhc3`ITIXgslk7$HNb44I<@`*mBAKoo+aSMj437Ng8xn2LqlD4A+RLjcc8*oSK}ma`AGWFS1R$B}Xq_QWQ2AsiqLl1XxLlBUU}rScaYDIs_v&^#Ulas3sPHxX@4v6N<{Rk500X@xsc^;_<g!bYL&GhX#x9Rgw>XccYiYub~gxce=6eh^T3cqV%CeVk4DXy7xLBx3cM!rcgTxSfKZ&r}l<@x&89B{z4VD;QD=E%ps!<F~t~05k+I{1w)SzoH6SZCQETxUOS=Q@u%b_G%G3bfK75wf2MltXyySmFdH-~`pKBO<Y_<4LTGHPyRg|o?5|G3@z*yetI-`}O<4L%_A#l((aR-(-?R=eG)D25VMX(SulV(^Uq#P(JK%|)Ad5cSH>r*>5w2s?+X^Eb^fudp{c}Z`x2KS3tqvn}Oh@DYzcG__&RL6A(SRF3L#K^)nxJ;rv1^^f0y~E#w;)_}AMk2cLebS<ZIXX@-h6<2M$lAI?4NThX3nT5fCN_wQ41vza~h(lA%YlsXT>ljedj_@y3UpAoiWN5I{NNNtas3l-V3h}M4?-qEzLAuh7iFJz;Y#~uHGDc{a{Cwqa_C=lt^3T>Cc7@1sejxu-rmkgaHx6xOy1#OPkAXeG3WM=!1dvLk%v<@&Qc^IYR`_aKe}OK*6<LFu$`-d&H#&jcFRfJi!CPAT;h7HjMd>H1xy1?xR9n@Jk6{CWI2c%;S)06m7FsF+p}cs)4QKO;NU?@>v0`kUpc>r)__DZ`h}CfjnBuvWPrz0SEe&f%$JXQNYPLfV6_DG5GkN(uJYE$QwJPbc6j$Z6sWB^*HsLOl?~?zCa52462YCIvn@H5sB^hgrcCoGqftc^~D34UF?bYh6U_*065Wx4rh0XXv}jmp)|!n6YWt;u9vXRlnZeSSb_`gT-BM_ug>6()){+ZKoWofk%IbRX`P$T3k7)^7E8AtN82LK3WWGKs+w(z7<XbT$wxbf4jDTkcX;49McWW2JcUJPcPIn|$U3Ra+A?6_h(T${P_RaXF^hl|A33MHNbWhdh&p;}DzvMrQ@3r8oM<LFBS=BJF!{Fy_5X$`m2VK$q3*V4%(Y5>0YcIlXai*0_l`oG2l&njDgfer_WPu&H_-$}3J%4%8l8H@&LUIPN|4-!ouriDBc?hGbpMhu1-1q`mc{~XVfmdf7j4|d9F`M=pvHNnyR7KR5-)}4MU@ETMy4hCV#$_9lG8m0FFT8f`*##Kyub=|2c+V(-fH08ODAI*bVT)Ds(50=gZ;LrhPm3~Wb@4oi?@_gn>w#%7iOO$E=WaDxo8T2J$+R%P#2w3GY)Y)-%MaQ62{xau|~4H_aUbw2P}rpBTJrz{x#Ba^c}$K^ha|P(@Da$ON5!U4~u}-{CXEk>QEyEgo{B;*q{}lNt95JOdKBXit`2_$UI8a#&3*Eq4macAMy6;PhL{I*oHBfOJw_($4(pE`G7&hg)(F9NTrC<DB!h&jOaK&;nQ1zi~#s{sGMG)%+E#EFcUJ|bKvwxvUqba6RS8a&2qFyW3VpLaLQqnl&Hj(JKt0#T)#2LtzU-or|rfK7M2oc#{g(CPk^F~!*3p?&b5ip_)>cLOi&jW3Lc2>vJZ!nu@RXdk3IZE`0}P5BhEQBaln&;-|a?s!Nz#3evZ#31yF;3t_A+?#N+1xZ1C1tppB&~&D@k+zE-MyeP`{xVfsUaOF>u*Ih{1e1zMdi5NdBmRQYOx8lKC^Lj=vdgz;Q%H$zKwv6(hF5xK$BykTK3epu;Q?`W6fQ+MNF+8rmennYCI#jr&vrjV#=k-+R8Lte=-A%4Z7CJLk4BBtwc{*(z#jDkP3k)9g*#wa#lBj=JvcFR$K-E<b64NN(mw3Bu3cYzRrhQgWJPB?_Ys*qME7pUKh5l*cu(;4r~CE79Yin$|8DK4}z^^$3?xDF!ZJo+vfZcM_*p)lke^m#oMZvHFNc26CbXS;L9#E1c;gOJ>uSb~KE1@=%StlD@Y4F1%B1{=@@dKe4MJ(C`tWhQxm4>Sk}!i@%IM;&n{QuBG5u%=TsCF=N1l*?dJI+%y&I6yw~{I3?x_-lIt_KqKInEtWYz(C&4!x|V%kcpKkfhFbkSz)UmNajXvl=Yds_&*z8lcpRTJ;Tj?yVHEKH|4-#T*gOdX;lC5H7GimhprzLuIkd-+L}j`{d#IfdtD?!xo4Fc^4}GJRH6@;X%^j_F%j>n*``{AyV-@y)R@-Gz#Kj}c6KTXtA&1fOq%g-j>dGJ|G<j989j@;l?u3np?h8wA9p9hgu_aBVCuq<Lk7pDBV)(grJoXy0ouEAE*=Y+LRda2k~#!w9F#XG9)&X*uWp3aDQc3v&Xy=rAD@|B|JDX~Wv~J~D}#(=e4-6h1jJ^yS3Hd|e?_~x%-Nm7b|=m3L6(rsCG%f9U5mJ9&IdmW8J*_RSkof-MGZdnue4!OIVz-JL_ZtX%a6Re#^xpba?b**qZ%~oKUV8=14a|Xiq#E^w9A#;Wrf+Q^s3CD7kR5YiDA)2*Xp^=e`#l9Xl`<4XjDY>08QNy&ip~<21VcQ-!9U|zhmKCccmbyFTFX(-~nB`dl9%aWMLcVFOSla^+8bIs4?24*oOwv_LmC{7#w2S@|hqUakk?f;G5cUC_biQ<7u@45V4;x;eiv1^F#**m|!RzRlxjJTL^mv)LIN@Pp7hjYB-H$dAuNGh*50PIftWHO~$IP=Kq>?FBxB^kQP?XHJHLtUo~oGi{U9Bo{1D6P%=|EK0}%Lj$S%{xN<!?_zGH}*HW5X6U}Dy4<?s+xYDY{oA3r|;_R8EvH+;2c)UZ7H}jVyfNHj(u^*dXJEX>NQOw2^_~itkBhk#~*o#}}2Wg={hII8fUdPbAZ)=22mo@(Rn{DlKZAJP}z+bUJ5Ixy(Q4;2Ch7hh2+<tLJSD<H7w$|%o63$O;MH!xp_rIxbU>=Z`)9hd)y(XN9`4?8^dW!w_8_^6`Gn^fKK*(=;GKyyKv^Bx>aonJqr>qGB(`j8RdUuSN;<L>7)nF`x-IX$p7Qcq>WfOW})0=+;TxAU=iTm{fUaHTv8s@|lCph)z(w>*zR21kC`jKb_)?)FHE0JsKfB|KafO@gi*gS{N(aIZbjEH}IiZ^3m(kcnX0j|d6%o@Y`=3c62_G`%sby#2G$#&1<N|gG#oY@>6(ya$rzIU$oqQ5s;v3n;)fdD1{$j5AU^Y|uVk6Psl1>7w)c#Z@HrH<dZR*TF3<cWdthPZUglxf@D$(GQK2liXvEneHfUKWY>))EYxm62YLn`dBd$96m4S`BXvQv4P+Zq-wDN)qif!pAerd@0rNoyg;DBxNvB#b5Q)rVRk)_sJb2>udOhwlJBeOBDiJ;!wQcT?Rr4mt*?h_kFm`oC8Vem`Ap0YVwDaG~$v(=T%UCTw<uIl|v<<hB6!JDMelZ_-0aEOKNrl_}Gx#x{iJs-9!clW#xwelaSp-BZ586s#tGaGK8fudTBD=-(-^7MKB4(ihrwPAA-L$8lY6d%ff?&<Ii-$>~|m+;~Q1KW|F?v^YeMVp`BEY=n{~sI7p}tev*Zxme!~zHKv_y+V*<=<sNU7nP-XpgYU%sZyGlBqN>^^dX}Ul8s^+c&yaH-ibAv_Q3E$r^60l$rQ!nF@SCa!!E1giZrgHCIVpFE08gKB7lb`Za+pnykBE3h&r#uYos&=M3mc1Y&~$`6y#f+aJ4tkfRu<Na28CPDI&nJGBd^yPs>^eja$hJ?!=ddK1~pEDz=w~+K)m+dsMA5!6a<>sE(6*GEWEWXi}hRfvc2bL+?1=4uG+icjfa2NyIY#|x$&*GPQx1-zbk=JgK3Zf9;*~6`J3B{&GYpeh8h*}_81zi5#NgjZfC$CCpbQ~AmZbPOx)c>^Y#vJwQxn+(c9IdjAW8(-ni}!oxeJtEmwdo?Dj)bf$<p`VwTQiJVz2b)C$9Lx}@S!H3~LINxHz2)F-<`Q5Do6e{6G$EBo?J0C$Ri)+!m|A@sp}rzC7CpBgj7zjcW=gGb2PIdD#*`O(yKxD|QiX=0@<H3!klSXK~*3mjFY;dMCU0R8$DHocK!+Q5%5r+DAHL{XxdOtgK*?dPP9K`$oyQ7^%Bm-kF_cVj<3sq7B70Z5hv3GHc>OKkbomD(BmgGk_4564ddC<*_Q?-*}JWHNU#6_Tbt3GI^@q}2{9TAg#@JFEmY!)ZU*_+z#RE#v!|=PjMidw3<ALlKb%$|;2ksK`l>!bLN#+gq2Rmn+1a-9IBMAE9~%@$x;sP7s<2D2jNy6%uNw7%2XVsS{*R8t=p1l2sPIVrJ$Q(X$TU%yUw3CypnEwE`2MJ3REk@zhKUL{g;{um*X2I1Wa+$6;!$piXV<^u}v(7@12SZS7hKne2yzM46=rLr&<KME!t_{4f#CCjEWIJlL?B!AC$8cxj|n`rDa|(#ifx7Z(A{22!R!ij5nOwj>L9@0l?D)d*J|J~3%E1wh`KFi_di^T|4MPr3i;(ZfY{G_6g9vB&z6fB{rIWWaNUfAoJ-n}B7l@m75Rb(*>4w~z%ihS^vHQY(DYn^tDJC5YKuFC-A*#wvo06NymEEz<$ss0C<(u?LI&iUgWH+4CT!P0<c)0?2qLRlwqy0ca5&Fj_fEl*xLxu)~O15`oW3#~}s7dDj#b40V6RMoQ7kf-6Lj!S58F8)UX9nA)EyAJKv<S-X4?-lxP6Y%RHqF3ppa0nT$ptkFQbcoW7gN$RdKM?xn-7N1$2K=HR~VsuC&%$BBv3g1(Im53G022_TBBaT@U39lKEE>InEJCm=6zSnsk_xM%JbrBE}*|fzK7Ve4s2%{JZ{%-xAXMuRi5MWD&VcPyG!!AyG@y*o#x2PpL@0A|T|8BZT%MyTI;oSV~30u;aZ0ZR8>%L^j3$wZT0Ac>t1SW_FOt3E=ow4KEMCRMCFH9Suv!{2ks1Z%8)O32&ContLUQx}$go1y*HbcTGemOC_(S1QFt)a}H6H^`mXjD%G7gS?Z6h^_$<3B7Rz@5tI=}+K8v*Xjz#t8Skuk@vN5~fp#E~s{06ynZiNU-Wi;9pBTb<YFwNxZ1U=Q!M&)_lA|kRjS)DHciK<#qg&b4xKc$nvtUnOHje#EdHCg}Lfw2xW}VTV(rlJQs19V~^j{A3IUyfl+R7ud&0cU?IxBU&M2a$e$ZkbGXz&{{~%7O%nro?8a5qiMRy%=nbe%p`zs%B{kG=rAP&kk#S%BbXceBIRbFe0e}IUv7QPx2kFVzZh%+hjxe%i?PK=u>NW$Vd1O_&3C@i990W42)((U+_jzm5Rgm!WS&wBI3oQc?nJl~Kw}y`h9FF9PKPSdK5G0`7$-+9v?KR!asER;TIz0oSYT6Xz6sN7TiI79fp*G1sk69CQUI~3%sd(Po#fIh~&DVgfcXM2!tefi|1ITXKTy$UswmA(Vf2|ZN{5a6L=g4`!on{-Shv5QXovP1p+GpCuvEtck9`k|09vvH*G*Y9@@3A_-D%ZcyqqQc|7gePVonk9|KacbsjN_{6l2Dt(PloDQil{p}8lcxX2c|+^(Th0mUwKcl1*{i}KLdyZtVxl|++pbZ9AQP2W=d53G{VRFif#fTU#4m_?cWmh*vZRaiN-OCU+EYGq!@?Tye0dxi=-7QBm}m4<_h!!HoEn+jpc!0fs>{(f$sMKvQFM#=vR@2un;rugs8hO9upVZZ_%GAg~Q^SkqE4}?(V!KQ9j}sJ^Nrp#0LH1gLQg7Bh0hRnA=M7{fHvH(=~?cd2t$7`oGxjbgrCtJrL~@Bef3If%7HV9_bjf?oe5l@;+TE;LuPdiG?tmT+&)0yON#olJB<^onh^<1Pxf)+A&$C+fnLQ)rC(^L3@I@)&ERtjm+vE!2z@0eU0wfal0lyVPOpBU8kLwIl^@w57@@Wdb6H+EW2ohp+{c6M<<hjG!CV{0w1rB?f7fjjf(4N$`OhvFy?S8V-jwPZUO}k&w!A5A$N{bOe><r)Cw7alTnTdO1CUw(JK@42VyTan`vj=uMu&-mi+KF?Y3?KPx`8g$o|KZsEwT$a83nU!31v-2%xqNM)SQ@Z!8KnjkQY6dXs#eFeIh`o!mNi+T>F21kb%h4hfERA-#qaMC&+17UZA0$&zE<h1LvwMVfjSNz@u2KA<dNg(GrS)RdV3tzo?rECgkOm*{)Ta5cHI_5aT0rv<+g*y_uRGH9dAmrC@W*BB6W&T;P5ND`ez-Em!{UPWklC4O^(1BiqwOa_wUC#1&iq)>@^EpNLG!$-p*|2CC1UWVCDpe)L<hvC|Evy!G|3GcB?*5T;+eKwD^nWzxRrYyU)w!^g<xB$c^PH^g4>Hs&izY_NVJju9bmaM2lLtPxXpe!+PqNa=#1p-*J)v8q*!6-4uDsAn2*?Yw_LMERrJSjFb;4dV}4D|~)xa!#f25wrkOoWGt98mhhgH;?pQm0jh5Bd)PN5ntT=y=BHv^AX;(d0C8SSjk)eaA<fGknS?KYMr}!3;Vwg?7PzhRYu|{X`@!wd*u+weKgei*Dtke!4Dlh;o8koad0Sw9#j{SzTx^8H0@Oq;z7=G3}o^2GE($Dz`@?9)roa2rzCR$#x9HSNj`Dzm#fnjwb<R=t6t4Y!oa#`N@<t-N_S*D+UaGRm-Ts&~VvX=nec@YKR9kU24`g=0pO9xjf+JJA`yH8P-NhiHm=L9@DXBh9`I9h<4^+YgJNo%D*HXPC?H1Tm~^ffa=y1T(E0f%6hYD5_=WMV4Krkij;1Uvh;=<LRN%xelgrvuUQ1c6H`Zd>X5TT>SWB|24Tt1g7S4LqWIR(Jy_SAXWoo))5!Ky@?I9}Ul?t<x)V*^tm9t>EF{`7&}RABTp+?jRi4QuRpDp-8J?`k?<5X6{|{^LSjP+^LE(cFkMO%wbKoRlYEgKBQR|JX_M*ve-<Hz7`h#UCfs=xsEChootQ)mrh!G|kdk7q}+>c%Gb_=?es)XZ}O-=O2tK(3HJh!Ggj(@8DA|}&AR0MeG%&Ww;&p*0~Kq>(lOuBz^TWn@Y8raTVHEErbnPJGrmU?T@<lvTdnIVo@CqPZ?_52+D?4l|<O&6NUC1IyE2kI@{i#yclk?w!f+`FO`$9s4XLM)j;ou-+E=2F9LrrP~@`8K>mmv`6G5|_tagt{BU_BqU`mfk!sbm_Jw1zuK>#NHyZZ&6siQ|zD7jZfO~=t2^;4q-9~(EqG;#r*KDC->|-A;;Adw@7w`q`kVdZEbsq?c6EULw4vc-HZ`Zm?sJ-F!@T^(CiNTr+TXG2QLV`!J~J2gqkKD1xsq1LPi%VJR79}R4I{-pBy*D=iXC?i#?d5i31Z0jiTVnc~U;#rB~YOBhzgZ$GYGn^vRwU3i-va3g3SqR&sm)Lo5>jeRI-=jld)Cy8XuW_s>ax0VF@q(xe-t3+X9MO0R?me4#3JtlnNiFQIpK$9DJ=;rxxgeHR1^ANtXn_<r))<%+^MzK4tXTE<a0gbOZk0P)DUg~y&i<$aAn)||em>-+3FXd<FgO;O}^vwKVH<g&=-^kd>Ut^PK#1df08*m35tCJDY>+WT(zA^Ul{t$;}W^S50-5Z>fPmv1rK;9llgH{~SPGv8oUAbzBV0$LC~HA~=f#yK#|P&2HDkXvddD`vu~Dz2)kD*ERF=|OzQG?9#J?YZCO+YR&s;{-6|!NErc2Z6t0_@ld5_Lfp)OUAzIM(G)5n1vXA0WSkM14jeZgrQU_%~FTcQ9-5nVQ5%)u1iyg?cBngh>mE+^}enfc5S^wGKr`i4~3vdje7)+CqTGjTtStto~vunMhPyv<))5QskhZF`?{BZalD}A$2AoSci;8pXO)+YX6(BaDk6dzz}*aEx(_g}rJHdv*e3uQkig>BQt4CnNp4d5a$h7w;pie+RUcVpp6>+>(HUkd61YFRZXPxAFucNWJYjX-xeFG8Mteay_mRmju73Z)OGEhz6)90IzyPPXmfas%ELatQAYPk`&X;nVVH2^U^F!A<@4jo@y1kzA)SOOD#DA;vhhRQ7qx<NnPerQZl<LtGBii-tnp~re@eu+<=|%1mCO&<7EY25Nsv9hO#<WE*tn}<C6Nkf9%9Sg&8J_d6C%1d)e*HM|R;K-?`ZCO>>Si@xnoLC`yIOW}T@;$-i(>tTqvl>+FW~j4eY?6J^A}cjwaj{Pe<UZ|@4qg);~}~YV~Plb@feDTY@Z_#b2SX*sc5notJ`-$Ne~5j=~NuC>Jfg3E|MR|l$a5yD}`R8aI9>RB%OrKPG?W|5tXEFE~E`oKa^Trx~<B~Th#(Z`vZP1iKOAr-m)90ekx0TA70)yf&@qJ!>GKn#K;-k8P#pOCpnzim$$cnoD||qx0ieDjQ#<~N{S(;5_1Jb;za~iAS=V43Xmj)`nx}dAE#ZF`)&OyouXata<i?bj&+a5?e<9rAM|&xDtvqpiKJt!n~^nE7^DtzfJ_Bd58{9zkn;CO`I&Wem7u4JAD`lA{)p4$2)ci+(8Rnd5J>zuAkLFWB+_-#wm*@PK_WHn#+9QdnLee@i^)9T=ySW4C@e`(Eb%eo<7;JYL{8Fq`a}#lUgSu2#%&ToqI|bFvs_qdDJlb+wsln2f#%c7Km!d@Yye!iV3N9K-*mf2Wb$Z89kr71uPB!3D+-QGe}e57M-WK_c#%FaeD_Iy2qXbM1wC|)VOWN)R4QlnTI{tfo~uCuSX*cUmd93~EOgl7fDe`&e0!D8IxC&p<*IcYIkn(h@wiAx70Ye%wVJ{5tk6NorvMB15JNF&G|bjQ1gvE=+Y1^R7&C9MQV@9)1I(6zLk}%Hg*y#K1|}5=kTkLhK>|}I88h^tM5Bri#1WCU3M)i<qtGLntk5Wir6@9mNYaG*tPezC5FA611D-ZGG9fVT&K^IHC89o%_<cU3=?i(*{yNsouKi|HqC=C~I*YYTXE@7Q>vYDQ*4w7DhB<4wjKdgPooQU|ww!fYrn#)^HZEIjIon};HLPuRvzfj*XE$pZr*T))R$uMfF1wf8?#+19?A6<~H{&dKGtQaQId4{LT-IUdxQn~3+jNJs4c|{O@0}whaHloA+1zP*v-d5=8h4q^_-0!78xtLx5m>|I_sICbWSzCW8T$<o5w|F+&kpD!@Z-2+1H6DODlu017udb%%99GHcILAMD?|k@<cs~u-j!CN#=5ONqF0D-L_J0*(&V{Q4_K@iAp{mGaFD?T?lVLSA2<sq-Q&RW1^AY7HA)p-RV2c`^8Lw0$@eG6?-Y(k+}kv+>onO1rrd<fHmz-3z1pqWJB)$XdvD?tXAmQmq#4^;&Th8znGwN6N<0L0QsLi75{4X->}t-xN0UE!occ9A7&^MFu!;z&gQm)nnk?k66G8v>=pKv1DW=+Xae>jTmOn%Dy6WG@uuQwOt7HXwl&4*glZ4~=BrQSGNlH$io#_|((MpD5DTbiUM;e*Pi*nye<+v^-^z<kCyO+{`NxV47@&L~C>sNNEBn|Tz{)tHa|Ep=W>lSA?>$XbBxurUDeQB;!n90ywL5(GcVP1Mb5E+&`tWu?qKWPj-r!>3xCS8@y0Ko;*1_~0;p~Fs$lI3}GG=(Xx9pgOn&h@s*lX^Hl%W8DgC(aFNJxR%u^r@*Fm7}Y8_4~_3`8s?2)USf7yM7*_$VHzDx1XtF@*JEh<zXAU6e}#TQb~lfN6N8h%s1>~(~(M1ZL!C**42d-o}!%2IIio1=Eg*a#|VwA|HDMeV(d0w%|B3NnE2RS{|yl%HXNj*L`6|6gq31sUY?KRN40Bl_i|YsrqRW^e?CcAc0i8J0smI`q4)_u_<~3!dR^a(lygG1C_<~7Ed?NahibLbv2?7xf6;MI$NXA1IboonffhG}DhCAxLMm`bPDPSG!w*S@AM)P|2Qcy9sa}Wx=^B^2**)Eg+Z!^1Pz>X6#bT|3F;>ZUPS+LJ7dw?$=cn=mBr7cyj7bjVILYBM2F>I4@YI~3+A-YO4QefxF_D6?&U-?f#kd$8qJDk8PL;XUo-3%!@9C;MvkWmjR_5{0t|MtBrD9JWk%ba^%l&*Gzo??Hi@K*L-O5Gz6)g&cU$PWIPLo9X6B3D3(JF;~f9WU`#^k2jGu52a9CeZGMP=EuxJd#-kFeuaU{_{%x>q^><dg2+dnO!`qdn5A+(jz+WaVJGN^4uE-N8S3>*R#2rI%vlr?^M8#HSbmKcr%lzLt2<r$Qg{P#&Ue4Bt@5qM^_ACmyY<mr`g7QM#h29#80k{<7TX08c2$g{qL2Q;2zq@|B}N7#;Ztvrv-1ko+mEY(^0g`Bo{;VM>BxwW}{n#u{f6wL$1bg+ifH%UItsm()27C1KB`%W4_xoM(r#&kaUcQGyBCau|2O<qR+`%P{6FOz6Pc4Vx<}K!G&=<>`G+7?y14B}GuAnFd%G2C~6vm9nuxL9oU)TObdjO>uLGlwjEDI@Oz9+diO|Wf?75?7c9qPh#T&@?}MVH8!Ks;IvF<u*KZHSMwuK6n&&EZh(}0!$C@vARTnit1w74SK~JCLDE8rL=mG^(1&(4Y{rrwO0(<QKc7*==bO_bKj4W!0V|j1S|LI4%XckH_64ZKyOit;l3G?y-sM!w(xTed>j}wv;<|W|^!(&`33&qal(F(96i(%Tn_$O&F&e@-8<q!^PBKfpp0KPDB72u$my<YQSIXp1l(;?lN5K)`1%eo)6v|P!07&(n!}r1-^eYICsOreqkdM?*$RbOy^Zk?8obPkK&-wHJPjqZ-Iyz@$x{S7-@|1>#&Uh+oU}S6=8cxg5p2B2U^C**zkB*EH1rQLDNr9oK&?C}QXr4j;kx)pc$}})&n}LDB$R?n{1dM^!WDE@)CML5tn1FQ#$7Qr`!2yS{7@KB;3?Pi*)@5WI@Zkj-x-G*<fP{_&K4f5EXkfC<1Q@8`Z5NrgiUX#1cI8+^n3Pl*nMjcZ7MGLO7OfULh~R>iS0qsS3a;3_^j1!EwN5jwZk3}$J9KKelGUv;C-t(+Dmlg6Ex9hX<hl^q?ge8PAz3c>m#%nC&qxH4D7`2kzN{oIaW3{LJq9Z*2uVt<wp=p-4Oo<}53G{iuo5-l@1+7-8+acQjbM6|de^Qz(!P`4{>!6ah{6|R*IBEWU&?92wK~<<I=0nb8mA&Sq?UNT^_E-)R3#+$ZAk(`QsUrvIFyp-1ATIc7bSN`G<i%&9*;ULkqA^yNj;S3g(4N31W|?^(BoFqC}hdWAHQ1iQYHTHl*yAk*4*^JrcBCRZtFn~;)sM)6{70#ozD|`iIJ$~Ee^l+l+Ro7uUsnm7g|16{aRbGzqq(1|HWl#xN5HPb6^I*_~;nnfsqU7@Sq1Q%N+RDWz1s1=}zm6U7%go7n^Ks-A4uq4-ChHBQQ)r0Sldj1vJc{VXFqaEr7vjBhVrOA7Zeq)o=zaP8b2-989o*0Ui8?9BKe<I5Iv)d~7m2vg;4=@W5z%BLb7LQu=zwiCX;zwW!v8ltY3ip$a#Jp9+y;=cLt<oG6MT9Q5K)k?$K#np%QXdrC;zp`dWr6^ufiP85oTD&3#>#^r+I0!0<StQRB{BcbHK9fc?xL}j$=#t-n2m-~d{Pvj-y_5-x6Uj8H`q*FmrtJ1}HYU%z#oDlr4s>(q>{G-IUfA(0VF41#%q0;a`104J?IpD#vG_X{#tVo4~MZDZ{fTd+JZiaTj2rM?p7>Qcy8yKz&(E-&Oc=|?*vlMj7U6s+2)jLfd#i5)yA&UFSw}&oNhT0R1>PnW07#Jhd;LPXzKI=ned~UNIWoz}v>av0w8RreZE=xL{t6++~A*=wbwpOf=S*&?T+8LX1iz}IeLkgmDw6CC2lpq{e_)+C}@h+az{iBPX?~;}x5heun(a1a3T6{4lA-Q88HAaH54)!E5Tv{XPSUMGaN0MaJa0bh+qnz}}9%Mvg%V>-hQmt&<8Ir>=d|hi?8N-i;qC68ERJ(2kXEtQ{aTja6#GKCM3JIL+>l9a<eJACv(+fk1u#Mkvi=y-joWrOT7AwMJ1OOBi0D~|9BtS?el1PMd@lX|hRAft%$xr2@*eFR;G^Y?^MwtPD0T37n0t5i2qfKaqC}N?4Tu{Z`7&?$X?F_J2TP~}tUvlT=Vc<@#G>Z%EmOz@=pw@U^%{8lhDozc=hlQ0I|I^2J^6za1wRrJ{(ob1bzG&(wF#5>!%w8hacxPH;cjRUtg*@Ev(1bQ9irX?WY(ktaN4}7TXvC1%-dh$o*SnK!zD9DJ!Jf0=X$y>EM9A7a&?l$oIw2~=3Wx*Q2_r}{Ot1BAh_&j#e)KTVU5bz58Hm^-aLGF?YX^p%Jj4?gllAcG#@fEhLHIl76yZn$!UdWbcS}MJR2Cp<lO!w;Y$Lpl@_q9zCdLLepvzb24S)@oa&@IIGhvJZQLFh|93?^^lr)q@VS@RN0@<h2=AW%}K8Px{?j1R5uB~$!(<TdM=BY_}g;mfMm9R!gviw_f(CgCW#D`)$UGa}1!TXm>fOag`N(wF9DilowGfEs5xo(GZ0dXj+ARiM*;kfyPbw}o>L6x2HlD)Ob=|seQNtNrF0x?!IO<TzB0M-})u@dw;YbJ==FBVs^JPycf%J5XEGv?(HQ`r0J*~Ui2m-b}!jT8?DZna{m`y*wsInAWXlC8sE&f!^|<~er@V>?^3ZQrZ}Ill%_FK19CK0OtJpOdl;VYwbgt_h-akoK{Ha8}AvlNma6jg17BI?7DycojWL-eTFl0H*J_`C}&^pzxN6{Y`U#st#IhGm4kNukVyR(gheOIvFLm7`SK)J*flV*$Bkz7)W>WQYsrWJEq$c?qVOZ4MU;G9Zg90vb?bB3~JqHcVuUy!~LCD!#WbNxQpbbv08|~!uzQtbK%P8ivX!U@vfc@x_pN~h2#tK<dImyWQ=yoY=qAvIjxcom@Hv>@pkCsKhy-P!ytzA125G|ccLN~(LO<0aOa5JTZfkbR76v57Rcc0n(J?IJFBqdB#iHClBgWJkeSg0h3i5{KxRbe6-*hix#dspo<1XRXcv8GZIqfokZ4Q>YBH1wpNP9m@^Yj<B#9NV7{VFiRlFE-HUfA2QNZ{hp;Sw{xIn^O!t@jHV{N+Bc>&xyC1_<T&x;DBrg#)rC4rhcTaCWZ^=bv8mtU~F8EFQ@b6t1C>x}ZaEr!$8+PZOsh9ryUtOaS2JkLDeoZ_#DZxUMh{~TuD#s7zuUq55zNAu>)yWu`y`C_zgIdH52mIBNFfN<t%Y(w0(Uf}_ga<m$3tLHl^_({0I&KVAo3EdU|F@RX?MilIVvrL|6OIUOP`GXzphf;<|a}?6&6G%lE3$ujV5Y{qSnxoarMx@>gS}!-d;IS)cljkJrL-vVJ$EYN#;LO@IOs;&DPVy;uW|{L3G1EYjYEbxdt4c}_$B}fR&6|VlKQ9QWdPBTwqRGMlWN6U$-t}!>v}iW%d|XSXg+U%2TDw>m3h4R81vCw3&hM^8kAi-faBIG%B49>omOixDVK2kyI7P^W*=1kpiw%H$!zE4WsxFBe19aUaz<8;`+7&Iv_K$RlwMWFw6F-eatTJJ6W~C@i9S@uV>1Nb!e2_p9SO((^$uJJGT@E8sAsXw<U^d~Z9(Guyk<}p#eaCh@=9fCj)I-1yo>U+cvw*TyV1ft+qpF0$x(<{&;WMRY1OmdBK*&6p)=_a*o~y)Yn#Fj@8l6z&>H}qyQ3g`}M#8<R>NPi+tj+l|CouuY`@ID3^^U}&A9Q4>@gcw%dNW=6F#L-dRXJf+p%R2Eb|{MK=B7q-i5k-1qny+~PeW?haIa2LMR7lU`z)HcirT=9Ff==u5Q+eSq4Fk;GtFZ6#0=K$AQ}iFeu$b~(A1``<RaPCYN2&`i}p#9)_}2){#|o%p=bakdD>}46zzAyr;_^l_Ft<NUV-}KlpFZ68f=oyM^{F#y~8+J$*F16**{1NMBQfp3Z8v@i0+I7KA1+TeQK;AMA$K+ieC=!5}?t!+yQAPQjw165uu9xL!W>KcdN8GN~+Nejacx8{h4D+YKVx!r41=yx&W@V{R55*oHj-h+=W!7P8WoT8v1mU`A|~ZZ12E%5ir_IFT>TY6)cCWbG@L(1Xz<Pdu9%g6|ztb*`88K;g{yFEb=pkY0V3&kBeVaq2>DY?BKzNegE_1f)<+@0YccEXb{*9DBPJam_fK<?~}6Cp?o+{$exb@JtQRSfiJKTP6a_|*i?gB)pX!}gf?wQq?;tx`WTKWSJu!eaj}|lG7+F`&K;u{C*d$;gUXAb8V=ePcLM~Y1sg-``!ZqTZG#x}Uy-E4V6$?!L0uc=m$Yz2ynG4F+b;`5MGps!dTfLMb?8pMmEc;W&;_mxap*H?5+OA(c1E39O7Ej=5=0sV=>|qDUkW}$JXG>f)exP}x5K8~%*MF0fq}A=phL-rP4rh7{ILB1jfbSD`<(3lu)YAbf>`m##e8TjmdRc|dVurP*eyn02~+*+!!|xp$x4^kQUXwHqqM@V^P3wSOUV+Ei_7cOeW}#6wSMAi*&h8X&6?Lpzq}L%7;46>v}1j8cTcHz8Xw9G@y;nzcD{HBx|4dQ$KPWrl0wL7<|HZF!%{3<F@~-e+q8#lt=$PX(O4xw$9pNOO%R`!ac4EUlP+F4(llw{6AgX*rjxjdD6#r#B`mQ5KZUFp=X=LTHeVi5F-9pB%9GorDWM-w(-NU-Gx#|fdR_N7jCg@H4%f=%8kdwOD1<cFEV-Cb8>4CLas`nTfLMv2u^WabQj1r#kAF2_<S`p91~@Upt74!gfNV*KF90msX#+ci-(B$~2c!{#1T=-I1jOKx2OqV(b7`e&wkXbWf=0yhjYv{ZtvvTfQG_mldjOy&i;bu5fyK&<55gW6O-yFoE3?V4F-v=ESoGWU`qcy7CtTQw00dBRNfIR&;u9`yjc7t0ESiYk%0Vl@MKx-tP0wUAHe04Mz8AElB_WUox94^x{MvO1m{Oea0usE1=4Psdj+DjNtP9E*KGKBI(d`awiHegQ)ZL|MR>H6aDP%ZAcVlmP69L_?DfY{z7uJXxQok*JIBN?~w|HlL2YnIp&9;s4<91vpyL1vaBUg4!M2*~Wp*@}cExzn#lRw2K0^>4@@LsTL+NP&;MaiGTGLS8Tgy9e3kTM8Vs+I*hPtWfq95>qg`K*G<88}9ka({l34=D3Hr*q}#l*5-PKQIbJTtvat%8B5bNl$`}a=)6?@FZ_Q4?t|TLlD_qJYw%^s_ECUbY#huSSKha{~}FPE{Uxt5&~cjmP9K3-vYj#SJRsAvQTwPp(yD<Xsn6C>+L@>Iydi@noU#>BC&*=pxD@<PCIP-`4Jux-E=nW*oG>QCNeVE=iM?-t70=QEhpxQKfu{{d_7MqSW2QP)v#heR_2LXBdj8kgW~#b#li}C=(#Z+M&o&+%)_r!Pn;;VZ#q(cJj5&=4b*2x&zXOi$du)8@lSXeq~fdTI+oTRfIk-lTf8Gg+mB?}I*Bn^4;t;QdcWqd-*~l$=?npGq`HPM0CYR8Z@1sgl*$zlsaQ6S@fpe0*3>z$V=nykNvdkA#a0C_-r51eOwlij3@;fQ#S}cr&|!@f`==M%cc}y30K{ubOqpkc6Q~9HL+YuRK%wnvZg@0Ya*2o0kPPf0X!24&=&~Y@gJ4dek7yi<wDWdK_WS4>#P&p$<wKu*`U**OW<QM&+%tt}Z2*<lLcuE|T^G2+IWQiu_5$~H*xj;1NlBNUd0fSyl?cz+;V3=bBq^`6EJ+r_HA4#mO16c}GXIXj$Z|5MgbIY5jNk<dSzejV<+^f(&u(6rVC9ANE2Q$0QoA{By#3#}`xl3(9_J?{$>i$tHF7bWEb_Bfw*Jp@N5pc>oEQsp{IaEZse{g?eLYe68s&E2`??iVw1={Xt6|Q1-pnNAp>Ta5UvG|gD&A8{xm97kvV;JvA<7F=LdjOV<c^<e2{+x3phieX&=k4K5vx0<N^%mExpJA4DnUZS@D#PU8`i6waBVzY9x~z}Op;!k$_{bO#}J87#BOX?244(+5GKT$r3i?ehihU8MNq=)6>uRg?_@q!7VTE}5K3g(&xs43x2FTo-h~dK(;XB6%sCPBY>fLM&Ebxw`ct^xJVT5T(3Uf4YF4sC1_HXNOcA-jnpAObo05f`p1b|`S9z`ABZLk9tB^FDwq_trhs1P)I}Vw5la!8un6BtyO%)Bim|^Dtm&81lb~2^j4|tjAADdS4fLTveD^k!6QYj}XE``RSjENDY4=b3RS29V_zAQYDVa+Z%3A@Rfk@|!)$Y0F9+H8TPD}-kk_M$@Em8d~OU^L0rRIbIweT|wdW_}0$il%pbnj7ROLO@3{1FqP9=+$iln#MdiVEvYn2vVZK)nB^F89t%^oLsi<2r<~)&na!)<XVt(0ADMg3X5MKpt2ESe!g`e-SR*T30wl{C5JX0ZYyTKXdHBjrheI75YK#UMeQM#sccuDwEv-rr+Abf9YHP?FTohjB5*WF3Xlw?uK28ikf0nKNeX@-rhF~s!osGE_LYnQ9HdjLxaEm;5=r*>IA4!H%6ydLmlprz-FWCOLbx_`9Yr+~(tlmUPs2m!O7m%{hv8bc@ZPLO3<&1P=bz8$BiG1g133Pa808=!g;3{2AMEZNCs%MTKzABynti#ES{kra)BkzrWa6N8zssSzGx8K+4BYuLTb!a*GFtZtRocUKoW@t;wC5&82}prbV?E;Gdb<!T8sEep=o!U7tiH<XmHuW#T0J31mavDYwXb>9(S-Hhc7b6k_ftKt_ArGk^%3T-EBdk6B<e~I<!XIb0(J)<uIfpuoKH?m2dh;VH7oifrBl<8iYKX-tsNvSl<BAUw?tO@E|>`Zmgw%oIGh%-&EWVTeNkheNB_O!nWw8GQ@{)yD@9F8ybztVC>isW?Xy790yI1Y0GWpKH8CK(Zh9!aKc6nCG+WK$_XRWB<XNA3GK|jq?^nblU2+)votYF&>m6<Aw9l5a)4EZ)-pB9*wm!hURDevE1rB6IL*RQ{QSb4Mjr|3O=qDm?e2PFnDDvKVV19Qww>qI(ZSM5Y29=UWcv`{$AOFRo(^(^YnISI#S5n?=5D!x*M@vRH)MBIZF>hn%Dw9P4MFo`jjm#zkM}|mypzbfj_+p&26x~a0sG9$B%>_N6vQY!oPMj#Vg9v;J8o_PAe|)})*8*bF$wbm><Yo1iIILlGrnE$t0zH)Y>V?08Abj>qeh{9h$9R?8dOe%MwT`^&BNKNt!1dk4pL-f{?>WW|49-DM(~II{4Sh+xr@RGm`U0WAGC=7|<ay2V7lBqoAOMB}z<s&@^%OSL6ErshvtTQPR`<c-$MRn!Dwupweu*Y1xf;64KSovTWH6&&?VBK)1W=Ine00k(G$^z{VcbrS>ix%l=8br=<)Y}Dlnb3$lVtrH!w*O2GCC>}4H;OGO|$+O$L_Gl;IkmZAF31LZ6O{S;L-6Zx}-{(NWS5sSQ{}L{Es^wj7OOsRdoU@8Jv8p_gAMFo_X0>(X+^|#jGyhV`bwZ=d!Vy-fnnT5aI9rj~EO#-CjE5KkrTL9XI1f&yaiHH_^Sl^u`sXg^vO*GDuBWw@pKq-GPf-&{(HcovAGiMRmH&k)pBBqi46?o?eSjZ7qw-AYLO=8UGqnA|*^vUj|zX6%TqpD)&zxkmM<WQ}lQ(Bf59hI{Xq2VUORV9MMCz4_4s&sKJAm59-0IEFt)?Q}1n-{vPEYpM^!}S49X0#5SwCBD!K=f!M1=Cx=G+8#K57#B=}`!OCUK0Xv66nJdh1IjLycc`q)@l&)I+9a-6eg_u>s6f|Fjys11dViZwnPo<{wF(tt%h44RN<vCzog-ly+2`dv*#p$e-0>eW-p#bli>+4W8Z9Ra2+EE?X2h_9x2p#uQgSl~gWF_!?bUkjF-n>GVf`Q`O@yCH0j$WDX2PRrgq`xbrFiVjZLi^Mc@tSiSnLW<^$E(43d38y*Q>KY^*@Gl&XV2fZ^z?bzu6@78PgZq}X3bne04(T|d1yIpk0>-;sW`#$c95_ARzl73%6`oP?d+IUPI(;6H+YF#{Owg?xEN6S)Uf&W&G?DlJ;Wdlhm#^q8d?dwm`=P*@~z`0p^E3)QH1D`l7p_PugD}yC;AbH5;n!(nOX*k!qx+EBgsa#gpr^wl6PE{`!vH*#*sD_=E`iRMlYC#&OxvXBGA)OW43EiK%DUvusE&WYAn~mV_U8jAbiYS86<BoEb_7P>bvMbH-+#lp)(h|m<4<4h24iKD?_t-vT5L&%}uyPKdH&o?g&T61@Ud0!17srkrCYS3@KD7O$qC)yxg1Pzs6=RGnH^V?L8m8m_@z;9)YaEydbI4ouYmNv%nc<*S6x^8gkeH|6vmYG`W)LR7b<DqC|GUy&Nv&>nZp6r%Qy8{9UytC0Ht~O?hJ1ip4LL99XGkkt!vgYy0+|i7!eqZ4eQ1HQ0>c7kACB@XW%~Ic)f-)w_#snKW^!NZi((5KRt~>tqlebz>ak+f2VsH}}-+Zk!$U<(dA3r8*RyjR@E4!c63ivW{y^V<9>f>w*f!z>p5dam@K@2U$i{Jvx_Wn(_hl5uaG}<8&dFM!Wdi`}=Rlu)VG43|eJOcjX}^TB5k@Ivon)9hSogW*JyE2?#5s7!(7458EUYp_x<|xX8f{v4EiJfC_hoEA5xH)at=p1Bs@hY=PJ6J@X6K&M!>NqPSg<v>k|9bxOuUp|rT$Y<Q-<)cN~MlPb=3a0F=*XfmtxPz&x0U|!xfA6auqOB};wx9Aq3e8A(Kw&n}JGDdrmEVo(Xqd=2_<1&1ykl}R3^G<cihg*RO_cE!xBy@efY8*f}0W*rw%XN__``dfiK+|DJzd#uOP^kr8Y-rR^I_SC1lCm;C^p*R1#N<K^V+UULCU`X})Adisu+fj5+Qknz*GMp-7!{x@%z9_pM6q&VY|j4cA1{+8o_~%_^mgU0a~AggFli-N*7tr8BA^ctn}IL(0RuHGbRliHz1;IHSkFpW@bQaooXrvJs3I7c(>@weYSVS|<!zz5bVgS<QWvDSC6Pkb09T&C+ZdMxh%+N38_+--S^tzbBlS~f4a>qaH;M0A?-3x*z#8i?*Y;{#wg`ZlTw<0&sbygv_dAKJ0HJEIIq83msv{XS60c)nGLE%3f%mZD+f7nU4LyJ1A%&_%Wcpfm#V#a;Fvq6H7Xwf;YNh!)&x8<z?P-%U+9>j&{nB<J*EUxwGeWMiAXWuwO%XI$D%6X~F!<YyIyCbv9Rkhoj{F%PfEN#8s)W#)7>o53_Qj)=VM#l`z`eko>`7?yGzRmGk#Xu%BiR;!HOPh@YX(odBG#O3h)E&E)0=nOtS}Qk;*HkaFG%Wxwg72pYaOk5>CFP0sknN35V;Q{FzkDOOIR)G5Xy;{r-A=q9G)~4C(N1<Cc+F2&XE4gNbIlP#n<J>%N3I))?#9=<ge4=){s+1wQ_Y<XVH8qsYI1KnQvpujkOE1z%*S~rK3sO{ZqS*)2k@ac#85Wg0`tH?x-Go0a<F*!xueYcK*L=|30X)<5C>qql_M);-&4>JO*}4k{Vm`>a}}2`rbi1#DRbx40VF^$AzyADb{#-0tQ!|iRh;opdBp8$ZdL1N_@XfQyj$j&m!+g1fNk?gsqg5-Z>s^js3EHZMGM3%0y<#J((YS6&3K1Ta(&rL^xi(y4S@Z@Ei1zaXssDs?$9o9pLr0>Z)a|Qn13t+Xa*uM$?PNszl^G7mXSWa?1p^3o!!p+7eCV;i?JcFLL37V7i{YIJ#Fag}#T<H!&emk}&;fYL9$hsWjQwQSdwqy!IVZeIA`YqD6(+E+3k5D@~Jo0ZH=tND#7E^0Ih(a1})!_}u7@Zo@kKCM>L#$1L~^*SKL=!1h_d<iYG}t=GXQB9(3iX!*7CS9Fx_+0t1#ScjRMd4(`78-PbgJ>`g9RRVlO*o2c=3y#I={LYcJTsF0kPC$%NIPWb=Q?QswhNDs(3K%(RC~in7F<gJ5lxPnu-~u1^{S(s(|D)BrsmPiwLx(TszB$%48<y`jyepz00Ea~Q!WPj5eFX{9YMl6kRt~2Th+~DoEFf-?A+zFNau%_^P8+}07Ay<a($}Zux1LHv;R5-1r4g6PIsXSgv^%PW2lTn+`SX)(NClU8{M<$}fhtP45Ibg>4~|Xwxn)X*2VfbRgz;Y}FQG2@zXGelvsFpYap<9$2_8!zA+Tm1eI}(>qVo~xEd*Q}>Il=A;Q089f#RaexGNQrKC?8%;CzQ~ZqIXg;T3%Pv97FPaQkQ2>zSay*%Q}0Lv=AK>C$GW<%l7*BG!mX0LfgL9m{4FNU;N6K@|@`U#X;#O2!pFM6;OXYQt;x1|AX!D&bX--@hNw=4!PfFW<J3|LMy&xkN5uL+>o|nF!F{qnT|_A-~$c{49tG_77)y91<!G1zuxS({=Jb=@^1|vjL3*_H{I^TsaE;J$WZhtP)$<Pz#OXb<aoehpu?^v*;zPl^lWp@M)&%3eNFJ&)>`QaKJj#rcHG1-Y(fT8Y8aI^5BeM<LG$w;j3VnRID)cfZ_i)TZe0OfU!8(t9ECzli3xQcX#b;0z`tYA1~7pV%OvP1B@_rL>rcU9gyHUfiEAFXo&-DU5;a!YvZEYH24R6$!~=4zAsVP>kd!~11~Zi7+n5Z-9VU3xJexi$V3NX^Y~3*i|H5yW4#M}7@3nf56I3J(Rav@0`QNgeC8ZRGLIAji5D^;iilsCzV=)t-Qyo<PEL9bo2VmaNKI2!oXS*?M+~X3J*#))E8C`E%&b;yi>Nf|js_u9cDnqRtWO7j!#JNXz{p2Gy6gmOP*CWMlgElObMogWBQ^F2qST2r&vnrpM~}T%9yn7V@hd4glQlu<BlmxObyFN9WcPlS!0@GpFB3;v6ZU*(^57wM?0du?YW}#C_YM?e;w|Fo$9K4+R{ofdlP$iOA1e?iGgLByhAf_hQD#U}MwQFaQ)WM4<i6r&wf)?BxW6=sn_33@X)UoNNX?48Zj7r}*3Lf&A6%Psi#sQH1+;lj36mX-B~Fi0iqLJ%)khUsD8Ly2<v99)JBZWMHj@LfNit}(+BR1mRGF$t9e`axNyqc@&c`YDlw(Si9NP)fk%$mxu3e0YF7*L1vd|$(_jcL&<p^V^`fLz$Pa8#V(m!4=(+(Lyr0T(W45oB$`AqCDmmz2rI$8GFHZr2$7@`3QUfajQ<wT0kq}JZOWKy(O33-PFanHW@-*8e0BYm?|K=oBpK6C|01Sm*UF%tf8jQYe6b~8MkY#?gQ*baSHX<gI<cbVeA*Mrz;MVVo@HD-hoA+&8$;sRx|aZLQTlQ7^5iaH?j(LwzL^QCCnXV2lQ2Bsf~e_snUd?^UEbzBhSZJC)iG$61nP6DNgt}7YaZhl}BzU&)C=*yPKYTJ}0G~^*E<A48x2e#zBhR-&nyz?i3j&K`nsb(l4*`mIYA4R<yGs+B!3I$wBucrsF57$bhPa-mgae^=?+FI5Jl2pM=R_sO|MzRYch31pdiKb9#%}IIQ_M^m?vtv1<P2qM13%;3S!xW$E<v$2gApyfqX;0-rOH!h;?7O4Xhe~ANzy8UfJhT?dqLhTtcMx;vvB?#CW+I7w$_T*AE)I^+;PiTj0-C;|0W2>A^DT$MTab$Sk~|hw@%t^AX8&*1?5{beyofOB1sio^(7CEFlzetZ|C7Zo<J5HtnK5i~{leHT;NI~ZSWlV~jj1T1sF<&yLn)E`UFC+<d<KNIBR1rA3}f=3oxSp>CV?4yeidigP=Wn>W1LY`A1(5xaf^)@>Q?|>4}wKDN#V`xZ%)<0Ms;4K8l4KC(UAzCgJs^?%AiH5st&FeLv|FefQ<$t!sFnQRnU6DZx7v{49N9!g3<qL>}$vvDEbjxt9ZUjn<dFgGz}(FcW?_4Ypycmfw3n<<X^DJF6_^f^RRrf!BlEt#UJi7(<vl&1S5V-c_%VUVHb#n7u3<1b!qCL!pF#tG1m1v)H_%Lw>kL?6JGcu6kRr?4!B&V#Wu))O#A}w<T`D+ok-?w3=mh91T$gj1vOQ@DiJy(fnksFhv)--W$&0Z9sS4+M-to>_wsV#1Mg!g>i^3rL@gq&6Up2~5l*8xUm!<3;y)IVtZhD<|Gyo%nUlyzFA-&^{Kz0Sj5$iAq35-lHw=LbI0>Mw^9T3&2$4N>8?LBAQS@t@2`scVvAEBDywu)B9*_>*&u^g2FGRRwIAQHQ^k;gBtGG{FFFV>6co3eL=zMefIT}oEigDqPw2Dxc_~4`BUn6+&eue?aKB%^#nWg>~bz|t^2tx~xu@VHZdj?l$XKkSO)hJIyP`POV#F)((W4WGbU8o;!w31$NxoVx0ZUBTD+~JNy*LF2s!qQ&SmvE56<cXDBiK=5)0IYS&k-XJL06<D;13>q3;Q2(g>~0GD0T37u6Zn%^+vueOj42ZKtIRKO3(jB>BzP8>T1#y~xnAwamkO1(U0`Z_qk2I_2r9TPns}NzqJ~SOH*q6nR=djse>yWP{n^LmQ^WVq0SoV7woPS{-wKD(&<d;cCt#q3C%(LaI2mF+ID0T;R97amz;Pb$Ao7BKP?lCqX2O8KJhci+<6Mz6ksy%R1~WVFg+5Fsf(;exf})-oTe3^_y!;1n4_Ww$yQE}W_7oh-KT1kB7EAm6!F$BF(IKU^Z$tJ$wfjE)N4j6|w6l$p<U!S({Bm)rV;u&Bm=x5^;VPL{OVko!{PI;pt_>V-?k2^e73JE+3GFq2aLp9Vkm!%{TfN+D0c^ttPNPLOUU)}GF|`ZdaoZBt1>Hb^?IHdNkj?o&{Ade2Y;*Q}`6)vAq)i|V2`ud_0wI+k`?xIHIU9M{gpVUUSV?0UMq4-*1@N=XGx;9@4<dHtN5VG2PsqKcYT$&#00k5dKgZ{#KbH3zZM$<EY7f-daO2r9D8X0<U1ewERa0DHu__m37|BzuAlw>}AQ6nb-VC7zVV|Nz;>qrjan)3AV#}Iace|Iszbr<9V&9aNK0aX9^O?AYaP}c^(%S=wYMm3FyyK!16A3v*gR5l14U?C(^e2t4p|nP!uzk$(AFyMq4y#K#_w1o%Fck9rGbtu>!>D$uXo#PPe_BA9YE%-Dq=2ni8GwMou6O+SVCGK%Y_eF0UbS3t9@f}~tCJ85iERNAMi<%w)!8IbQrgM^<q@VpUK(&<427deg$kigLOkpvkId_Z3<#<b94Pg1t~}%X{PEs9WM$COGgmyeGnxtdgT2}h5Ck0Fxya39k`_ku=4Xc4fGUXX#(CYLR}#<nKhUx`i>1|QR>vR+5!k<aX|A48tdRDYUvM1Hvofz#00bdpe2PFf9j%#OXs@$BrdPvmxCdS-%esf=|EOMVIg?3VDDn>M7yh`r`h>^rG2;g8Z4F<210h&5O>vXXX2+bJ0vJcP=m_esJRtdpf!K)%nD@{0PV<PhAyr(?Hx8h-p`L4~t+qmCeQ=Exm(;U1ogyK@ldal<44(3NfCqLiedAwWCL6IgX${3l2{QjpKNki;<q!d<1~vj<ky1~O740rq!njRTH_jDaf{Zv8x>#yBO`8x<lz~{=d9$0hBu}pN_!>O}dVQkXcPw#U(-NF~4RLHNL|Z6lT=n(hel7_{T>r)ipqq|M)^3y<aIF!9!~1C1X9li??~0ZuwRzc>^G-3w8Nd}5n1hfxRXz0NEw>j0eQ#fC3xk5CNCFPP48!8wXc|V=jwhuFIbKQaNPl@!Jajf(%r;L>65>A&k8Yoa5<)Bkro$lQ_u`Znk6!q;4#)uejh$0e!BbLC4^yA((hf7FAkH~=Rd4SB$Da<B*3-{QvCDz}yOIis?<Z9fjmHv0O4v&hv!j^3gP4_0+*ECI3=t_3oG+BtHh7h{jZu&PWuJORS)R@FDT_gvotun!ROL_s?|mXm{8XSI_WfH`MVj^j<^f2IChO*>Ub&I98+VRV+ER!O>z7q%+!kzbRO?%h@(>C=ckA8|1K4=I{>Sp7U-wY(!;#5hEcl+w5+$Fj`h%^`+5RqI&B5b0j>7SR3aPJ`(|ql@`x>~5iq6)7-MQGfY}oE;Ut~qC1Iy`JB(2-?aLD;vLJY-Y5$7CkRV5;fwjmCM>i-<y9Oy^xfQ%LS+?mCZ*^bD0f+l62bEeTQFTqq)UwNpUCVie8{{Py{_l(%taj&N{+}=V@q<n_b6M#3*w!Vvvm5K4P`LAsR4n!r}cuU5H9@VuyQeqa2Ae^j={W#Zd<WzyPFnd~2noof_XmN5i2Xt=5tMc>I2&piTc<fR=w2!j-y89!6$$?1m_-&Wm%Ii+OJ)-=eRHOqmY-;L_q>$mBpa|#ou?<74{L0v-ZE`lKs^H(3!Y;~m_f$B4F&mEOJ8GEDwI8d*K52L;Y@-HF5FjT~q90l$3UUsCXnF2gqpVo`n7iiB0=NbGtHM3=Q$xv$AX6a>$AY$XO9U+0>-cSM)>lvj@w>>F<*TX|B46-fd^L5<^3oKQzLQud(cDx<@5JnkUqm1p8=T~Mt*UmH?6s!;9peo#J0uM+ImK5{>%6G)GWF&Z2++WumDIX);akJo3s96`ZGVP0!~`$E@EAzBnSf|Yfi1g-8VOofLL+y1SJWoD^)NpbzpIoE7jq{>AYd&CH}2JB?d?-{4(J(yBC_7AbRa_+g;mfayyctoziP6-NUPZ(HNo-!9+Qb6_@`4EPCWmxDa$B&R3u`tnn1Dl#-BQ!Ks;P|5fYNn%Z^0HY|;z>Gak*b2LwZlO=x~D3Y6O=gW$Jg`J}<dSjnQIt8L^<0YJISEML7z>9iYckm>WlWiEY$d%G6Dr4$e~@NnNt*W|-_wNiE$?r_nT9tz;K-^a)636t!!Da4})2La%EXkx5nh4!wHl9zI9r{^nTHCqnGQMw!<EP*!}AHu8lLJY+g-t6+gPY~dfBT1`(f(eh48!MVGV2^|q$Oxs`jrcW2`NnpJ{>2!&4i$wO6l+l?I(d7b1#05O9D*g4^6tnVH|JJsj*>L!QSy#~F0xEla}_mO{PvxHfqty3a5gmiH`@t5YTie)WshO+=)#8VMlA+n9-uIL>dc!=+QMh1(I(G~<gN{EE^f&aH4(OTb1h*fG&X_Lgd`NQ0$*@U%L<XUw*1!=OQ{c*mjIjS4@ecP##zy`F7DJje0YZBO0o;JSW0s)_H-}mN@1jMp<&#eZuKp~UVU(Z_IpR>j#<xWsOY*YB*%Yna`iQCaG1<cX%DtGkuhVFGa^20g7c_1(p!6u8-~7phFwm;G70vwLbYlqdK!U`^^U}?T7(TEVjn>|c=1ZocrH34yvzl4^M)cmm8LAt`@T*Y+{?(#L2X-0C?^6mX-7c{L%}^kc-?iIcKTopKEycZuORnRG_m<`ThBh|rCf;|3$25i?7H+T*@m?=!T1U(?$8xCXqbMFon*+A?$w?ue4guQpUxEmz>v!RX7XHNXx~XzN%_=8I4<4jHfa>ozePJw?AN4%QUsZnh+YfelW%wXa!up>4)NaL&u){X$6XRb^$Og~nw#b^jXclQf(f<xQoEw4UV6lAIn`a#u#04R1BV}i2*^sVweU9tSyygTA?6ON!)FlVSpSsFOjNBtIF`GAvxlKAJm21FFjhpOajfBGFxcSnzcJwlSi{#!%1>>e^SKX!is8(C%8h5`76R7Qt_{gD{)mg$I_(NoTA%;T>_W=~=&CuY^Wsen;ggD@q(igpMbWQ$CA&0Zj}aVW+amC+r%(2PC}Lf{7NwK4U|5u$WN2J79c7AjLS@lnRD#KnuG$h2sc?S7Xz1G+y0x;pH(x(VkjtnMcGLCyd<(VCAh}_R-)DNu>N`0Wt7vq8_;ZsOT_DB{k?F6wF+lk`OIIE~R9ZsKmFwC;f#9<UW3o_&yfkZ_3%KhO=&Z{eCiosaJ_Fi`9x|M4;mXVL+>@q27!z2F@`8w6@x>A8pqTCV`>pa4JXr?lz)uzCQV=@_NIcT{6Vy@bZ+%!ZKjSHTqm7Obyc+P_eum=5X}qhyRD7UxTGnJadtN1wXH9cpn7BE4)?TLe?0c&NXKoXaD{p970LxUrfDtMMJ>-%|1*Bb;g{lP9^<{4>KLxW%p9uwwE^+(?o>2yKc2o<wlpCqtfrzZcH8^82PP$ck3+8%(nr}*P5MmKCLsXI?BEi~2Yj)iTIuNuq-_{hyIL%BM>P#VN^t$Qc#%C-VP~=APH%Yu2pV5{!V2RUn5mK&{1rb;BkKOI=3Edv0C{ZFTpS3LIpQDSwugmYp@p5==S(?Q8K27m^&uZ8xNh#O|_#=*Op67M^XJJ{l#zq^R6)U57{NCQ^K1dBHy20uYPm~9BEF8(!>;CFP&svrEcISl0QBzB$(RS^QPM%NYZp%%7u7|u9(2=HV4@rwuP<IylPedW1{~+d#aehhw1Pluh%y+UdRZy%>Sni)VG{GG~A>i1x0I0?J+=0&^cejGoGTX$|u{BmX4tFKBi0P7)y6*xIe-_nOpnNF)LJVliRHJUvHUwC}dI3io#)3466GZ6Qq+5<<p#azSQ1zi<gp`oAwn(mpEttZ~@BqTGEF9>bV#B3Iv3kE*VV|`lRJ*18Ms&ztZ7OmAD7Jv;Y?94IsN{&SkrgEbGx6z(K^XW)0#i8B$~!O#bkWBogw)E55|(4hN!M!~XVSTA0#G9rW@#1Df9c<D>cXq4yd<GKddzTCW7xLnI^v1Hp+3esPl_I(i&H*B6mFCF8x%(qj9egsUWw9A4nL%M{{`5dWrItEj@o1ozJqS|KQ@W5Ao%ua!*eFL3TfynEybcDaT)VB7!A@Sd-KtDM`5q#8Y~fbJB6y+6sb9HN?$B0B+s169Z+a)z+6|*QYIplvjM6Wxte;{XMG0p^7&GS1lTc$wKdq3=k5I!rs&Hyh8gE{Fr`ytFsK*yOvxw_ATqBL*Xc-;-nxB;Vnat&8C=L<ArUmTI!#|{*feb(8gVoqPbNz>mnYLdUWvxy<+upYzI?^T<v@SycF!K&A&b=knJMQuReWAS{Xe%%v0=!|=WQ#+n9CT=Z!<qy&Fa>AaJ-cr&v6)go+TqOZhFKpJ`zRj-KPgT0l;90i-iGc*xFR9P@)<dB=nYo0cmC4SKgh!S}AqfO=Pur5#ZeO9E8l5LH)x>O3sp%BL4#k!<g7huE)Bh8k75fCkqd+rYO$L5yBi%xLyjkmf)$o#!!#4LXoZ7-~x=-T}MHw9)#(d^-alKugmC~+FUtwwcJOUy}4GcD<b4Fz&<VxvMk{3O}&&JLlQl}O3=iQc>7S`BYT9GM-a1Ift*Q<|G(IS*<{O*`ea)qttQ(%KH=y<J>Gc$yLG{3KOMe!v|~jV048!TB{19xt$eTWZ4WDl-dqVEVi;u7e_*nyPf>(yCK49`$Q;eR;R@tL633;2V4IQiX(m<$*K4<q@x`X9T&}Qwko;@EM>p$cuC8&LNB$RxlNy<|Dx@GCG_1##i{*}4Pk0dGqR;5ueM#o2(hS74#D>{o>G-(CuzMU{4g#2vg65OmvZH6MKQx_Ap--k3SCB}E1r9?f7`5dvu*M4ZW)F3RGIS{8>Wk)Q<01-wguxE>hVcTIK?la;3gpZf!s!_NCYNsJYo@JUztVtis{Q_xu-dV&YVgS68*tzA#`;DELT;*5ldRTlQnG9Yk_E2JBT<EG;5rOg?5l6Ua}D9X{2YRk&4+{?Dw|pnblQ=q{L!)qxNvUttwPj&5@#CYAbn*+#u^t`Uc??5AT-h$<RibOWEJlqSnr(JMskO`lemuLl>eg&gD_WGlj1FBZy;CiybTbQ^v1Yvj600q*{78^cnGwl>L8KV-J@qqbBpOJo4edtnjN}8NOgDaloYa;k`bMcK9c5t>oBQ|IgQ>`@xi!WW>HVy&5m1bN%XDUwD+K!Dqx>t-DhojE6wk}&)%Z`_N8eGl~|!-jbmge(tYw<q9|M#$+OqK0w~-74)osA6yg7)({!wL|B4Hk4dqpPuzV0VO-RqoR79m~sm!sko_+r&xAl$Pz}P}1+i*p!EP;)pygZm`#IuWJ)TO5u{V*bM7vW!+J)qshuH!&N%6;#3yrtpBefX1DI&Bk?_6njEe*V=Ma7fuQoF1o78Hr1+Gxl(3bIMrUd{ZiBG)QY|zzay`g29qh3<NTeSWhnC>BP?h0`DcGl!7NHI&WB@4gw&MqC7xiPXGbpRx8I6w-Mx=N{fBw`?j6uGou{+G_5b74r)v;Sr`!j_i$bFi~!qDpjiuAylhI#;zG$t-r%aa3Ify|XRN4=J~jE);%)V=l|zgPtNVaiaihW^!@i4g?$Kde{GmF4{4}2G!;U(7TwkhrR(&wAMHcCgv|vUI>Q9iba&;CHa4`NtwEPX%9%{#603qAFO@8c7+NOjdG9KoW1)PR>N6KtFMvejGFY)2CZcMEB2yp(nk9>5=diB<rF5v(i1=n12PV`*Xj+hdh6-QM|n=%Vb$k#g2taS}c<G9PbbYMzKeF?I=T&Qe-uop^DM`M@r?}|hSy<-$@K1C{F8tt`8cK#YR#OJXAtN&U_eadZPgjYp#lE&BjTCW!58!MvG=){Pg*W08CJIG2Gb#hC3kF8MbkQkY?Q%7yzM%B{^*SRW7DAS5)t*;!K#@#UD0#XR<%{Z86o$0`XG6tjfu!1=cb71jc9k^~c#;hZK`Jl(li#mA{xvLO+zq=DS2kODug41X4^psLmC8AMfm^^P^7kw%UfU2)NVsnH~Q<}>AX1Z@um8c@(f^HVkmKDPUom?M&KPv_m^>w1u1jWaC+%C(>AvC^>PBJ4`_H%e-$m@W`jJloO(kLlu_lMd{cjdZ6c^3lo=`HJR2d&x>x=GxeYFT``Ev<NT$MXGIP)>Hq0CD<3_sMS5OFsX^#^*2siUOw>{UIe+n6WP#^t2X^HR#f8j5B3Tz+iBrGzOE=Xty#)|D#X~2Eja>sr?&ZWb*1Ipc|sG9CUU?C8c{DLxhQ<%rOZ%O)s6?f0b$M)(?qN&HcoDcBWdKb{fQr-3~Zp@cvaZRPOfmh2lk7GhKTpp=?WR{CBK0nR5wLbwn+iY(rz^mYNNEY3I&MZQ?e8@~?X`EO+LkH9%djoXnOw*lDZcs&s;l@r42YlF|lmoQN`C!NdzN-dp*R%M}faoA$<Fs$-aNcER2zO4Dq?RRrR?o3*r)H_DZ79B^<joXfz8CD!a3ycCfA1)EE@dt(z!B~4cH)W#t#l4Gw$+}g+U3g8~#&7fP*`m?+%BU5(G2i2+y+Tr3OS(mM*M;8s@enfr>a1m}C$J_w{y^yAe+Vuvxb3KX<K#E3*2wVUL|KA5g$5_9!VIPz;X;PMt_5*o!qsa7E!vxyw=crNbt=8^@pZ;+xyOxvT4N?BKIHQG$lM9Nezsv|`_CXM4C<P2mMfo|3szTHH!eB>aalvq;spX3TsGY%!?IRBRT9;o0fnQK}R_jjROGZZqII<YGULRU9BLWpq`(Z$uVOsePFZ%(BA^wJ=TVvLD0UWjAkh0W2=}vJiYPHBIO%sngG$l#6EpdVEf{{Rc_@8GU4o^nR3P+|UB|>2@X?4(3g|#5e8%!|HmZTdL$(j&0CSE|%|Du2^J$4o@%bn~gL?z}$^bZUfs{m-CI9d$7%n_FDCODJQE<wkVrzh}WR0@})``OfwMg6c9U69J5SG2bt_e3XU!;EbwXMSXeC_S6jFfanO#%=7b9M!FUyQ>8y#43o4>L*-~ZpPRq5k2=~&4ww1_2<{HA^`%%L5^Li!;Bv)<e#EE-S8>ks#VfjK=>7(kA%%DK`lt(#)?=3Kyd?(pmeYl`s8Me41fIAJ0XY}m$fp{fN;2hs*43zL!9~F4K#<3a{~JbsM_gh1yZjYP}Me(ekh_1Qp<hH32FjNY9Z|0M5YSD4Id>s$oyh&ikO6Q8)0kur$Sae$e{;dD~m98oKmj!Z#<FJBFnS&DQSUAxFVe)I@%->W<SJ`9OQa+l=-_#Q)=uYAq;@QvTGRLY#lO{z(Ac~jg@-va<2b~@<*}}55AS$!I=S^=loy{(fLQD*lw}uinZ*6AXf~N=V3lc?3O@#W+H!rD`(HwB01)tVvXwTJ-}4Z3z?>s;uz#6YOw+eFwM(h%~8_>#+f!w9HZ%Ko;)nd1!cz57-i)K8y_7srrcN`lPH#=z5NNY;SYL81}UJ%zv$aQY;jeP;a_?Nomp(uJRObqi4$!v$zcp{<v0(Ds|%mr&+@A70}1K<!c#FbkX$;@TX7SMaz0wj&cIkaOS)_&Cwf@ne|;u9<YhX(&*SOCW@@&=lIwLLn`HkDH4C%jYP=vNs>%;fRFN1>@r@Q%jO0Wl1UsOY^;O8CDMATcH`GS#P|i*4Ka+EryO%$SM8pt;{T{%#yh}E~FqTEXLxI5Jz0L~X!y8!QCumOgW9%7ZLdGi*u_-K0-=GNeF?qZ=OZO0770G@6mOtqL0bBtDg=MxcPqNqs9Q%&wG1?6c6+@GNUU&6mZbmEzxL|pap?0o%J84DRE9%X$dmk%x48m#c^0xdu#JM>X!`Ezgl9Xu)9)4R?`!v9oyo{6IWp?1P&b!2P7B`S@)ELNfT^3DcfyAOHu5`#wKtx1o?nfjEsZ?|q@D)|V98YnA%@05fhEX~buItB>{Guc&LBy1w;&CWlPmPv@;9{FqhYsH#w->Ouz!bpC)nTtgu2p8k<shTsvmKxec^w0sN_!uU9vbfwt4xvLY%0cFV6;ZyQvFlW=`2h&J?11X(%h*dZKN)~8OyrQ%O0zO!uQ-N<5fR~GAj;yOFiT(eiS|9JdSVEGSn4x_m#2EF^JOhoXAcA80$*_la-$ym(bIxS&kP=;&xiN+-sb&j?IR*#w(4rcJigKj+c=rY6P>%gv&v>6fQJQ1};H!y_?hYZ@Y3hP!Dv939uqbOA_$D^2+VnH?EP+W?>OX6sD8IY+gl@<oTC=>_%K3-mJCfHzCOQm?jBq!`y2SJ|x?~(70uy#q*`?tnxg)qQwT|3Ia?`0#64=Ahph=^XHp&Rh0^rFm-hMYwdx;6+8BQ-#UX72g8^$Jk#tk64%a%@3U7(@1?*dg>)PS3wwUWiEtv*zz2W7+Nft13QCjJjNA>J`<OKtHMVy`n7QIB@^b9Cmg&ZXvs{1drvyzK8#8@qoZ#Tq2jn)Q=y}L=&}m9VmSr!?nyi;r3_hJF=fP1^*a`Lp%>)#RQ*DHA)Kh_)?ARO3kq&ooiXUrijR1+;jQU?Qgp=M+o0_oOg9}$48Iwo6qzi~$z?iQyK&ts;$pC=wvLBPMwOFE(^#21K?0RBBfmUD{oh}sD!}natB;j*pT?|aY95juUqa@PaLYNh2=1~Q2oc1KN!Cp)_#04);R7gf|a7vxHCU7F<W@_bH1}<lsff)&2!)HOZqfih|JRehXCr|Dqd_aW>#4l=vMhNwuRvIN8eJ8CUSxG2bl=|J*iYXA<$PW%1a&X_D4@wlO6Xi6cSZl-TTQ&L0*m9m-tnjg#aogp~CnNk-D>s!UcFj%*aH?Obe$F`)1LL(9AW+d<2xM=&ozoeO;~A@A>CB~9W~hzMBa3*+Nf{aT14@Qqapijxev<t4(*aiGx1#79=;!QA@Uw3&L&|4rJKdlK!a?OZG#JOkhEz+)Z}Dkm2L+1V1fM(2^G|f^aBNLpE!ssU-qv=e68n_)gH5iYuHCLZ?lol-Tg<0Tq`%kTmul^SNFfKklahdg37dput}7^~D*kGzORs0rJ|@%TFy7}0R*Pqc$80ek#i6N+Bb}HgU^+BLrZea|Nv;IBjiW(Vo=y<dRe#Cc=B-epXBe*kwu*Tu?~G!&E9R_N#b%=R;P4Eg9w>{IU)MiU9JlsPKv9UN9VPpynVXCeTxc*Q`j@LiEW-WKMRoHrkkd3f7grvixaI<X5nN_V|Bf)aIucJ&NqeYMelXh2AZ+(#5iAxo{pwH&*Yw34OI&CNFyGEYf6>rm;Ffc<@Yev=Luj44?JkZe!=Tyu>nCRj-X^MEAjrCS1WhsHNY*mO97q{BXvlnWcx-9J7b7qNV^z3m(S8dx0(`SXsE*ZkdrM$Ssiyr&3}zt*<iLtv`6<>W;4Z!Ofs|<Osz8|U@{uW_<X(k`B;@1X75PX{{YUwHV7rY+?G2GKbvHWJBD<|iV{Q066i}8btwkbbOb}X3VB(kvawivMMO)?g)>iKaUb)uziX!Re><r+_<VwyRTq=`#HR0&7v(?zOL<i6#bvCdALQ!Bk3@1O!8S8`8SM7)y@Gx-{>lHklDfL27i16@zkbxde$r4t0T^OywP1A~lUF?Rc>p>P(lx2@Tt@1j}{3IrAK69;QPbV>Ns{Blwgt@1LbZ@~gnhJGrQqe*b`>&ycl|B1sIG3Sya*53~pLJr#&wzBJ-#OKW1qhyQS@jFwE5%pmw_UiOp(B<U+E{h3@KDCJqU1Ip+=l?wcy<U(5)qORvc3HjFsPE_v2IN&Q19fAvoo5HGny<*Q4am^DHN(?i*LD2p_riOQ9n9di!ii~=gZHC{k<&;gVvz)hgyZHVpaqp!Q(-=VOS)mM^VnqT6kDzxlMmYt(Pn#arZ;gls!Rb62iwes#-^(ve-{~R(<pI8Eq(J&@xSZDkQ}~_;X*jsFg2MNA^mh98t2K%njC;e>yWQib23({Zv*xpVt)ovR+%nP}a373EXxg7=eKt^+i3TE;GOqC5Tr2ZD#HJmhC3B@=C)WAXeHgA&R=7Nt7I5UVx>biV8VnTp^pNLT11j)bOXnAsYk1ps#RNtH2uwa5|vmd(L$$gxBtKI&0eFMPM(Yd|7NFC&(Gczou~&?O(7bu(_^-Co^{Q6y7BHV*Mt3`%Td9b0X4PwHYUth<`;;R>~16tSNKwJI<Tw3NQMjiYB0iL^Mc?c&p!T*x$N+j8)%nr{NF<lc9YyEXW5cN(W9`wjZ+qo563dyPv0G#xHKDsj=JnTI4o7u@djA={hSvPW_~0`7gudTqV+%FG<#)osCWVP6ntQVZEibISp-*<^UO!k;d253^VDJxoA9l6=W)?)dlICP%CV7rp!edKz1(BG}}-AYXGig|9_nZQ`VS#5|my?TmJYb^L@Ah9)FD>`rDzKW*pZ_7`YRty5V;WPDU#$un!e3wBxmAg=8ksTXc6+6&UQrlJSi2<8Vmn$c=|m2RFz_`@BH6xe`nV<m^a-ypFnkZY^if7~Hi<M~3&Z1%U1JP?y>rlOXWW<cIV&T8OFW&^J3etOO*I)-*in1_pN^KMcS%v9oX<Cq7|uOHxzV-B$~>dm)7kFs{S1u{}&|3Jy1A(L&XEVmuy$h`P$-WCJY?#V=I+N@d1GXiO+m;0i-`1?RtP|JvDBo51UzW$s+mz|wcd5T%r#CM9fZD0U-#CavWu&PGZG5-9w2>yMAl-YuVSU&_A;-8gC7>)UriQb)nk?@geVpdcFMxV(pOt}qMWU&l7=xBbqFVFW9UB!;qFHZh9LyW$wM5iboJ(4`rc1yfG>Iwni8i^pJ_?tGR!QBZ?_6V+a4f{%h3{ApB50bqTwg7pPiML5}8Q8;R3Ck(R-<zr;6rPmIBkIQ5SszXzOqyi^t1ZvaO`>$W{319$422RIF?_2-#<+lCNah>hK5u@BR?>JUqUS+!PCqNztJ1hX<m!pe^fCb7!5}TH||E%pqh=tujxj1c8w-gv4s9bM8xDML_7>xAEPr>^-z1q620hZ^c%pioC!EcTqcD~s{Q-BxYH?F$nK~L;y<;$_AO9~#_a9AKq&6<`86w)5!F)-sLUew<bHD+lGfcJOpIiWjsFL%N7o?4ku#DHSZLaML@my`W#Weo({7kd$7geuKRjj7!M6acTJQ`W@X5GIcPu)@sCLk6DEE=uKp&=(xQB^kQU<U2e_<Ih1Gq!;uTg;I+~=j*<RAxQYqy=W&FhF~}G(FZKzcy-z;fa3)oa8-cU>q9t*7smx(sYd{Gm^0P=&|&^=Xm3D(U~s!W%^dLaCs$?msubDi!=o0>{>@=pU08RX#mB1(&`_l+>h$k=FYqo+>JyOBNsCZ2t|7KSANn>Qb{mvkS63-e6}eso)g`${E<Re!Yf9EGLi40DluH>q*qkZ4x+Gs~sj2y)!}2&qcy-w2D#4@{VAEPQD6sEikQbw7Bvz{}ND)u>@<pTwykw5*v9K3aU}V7V?H4i6_&@Ryk?3*Pr2Uy1gChYp9s==T$^dc9+7;4l&2WeOjFOI=@>RccUyPHHq+esrC=9z*?NfmitJa>do{EAfLl)2+Z4qdA2WuPLyOY6w$^`Y3F^nx=qv7>9429rpZg4<~y_{_Xig0B|OQ065bHMBH3cMEZR(yk@Aq6uzM}>73;fQ0tM*aV)yW8*o?|9$$H3hwRi&QI~x?%nA1Lf-=Nu-oAiB!4St;f*5@p8NzodvH{Wdu(IUj!nfQU-%(q)o~nz;KC4%us@cona`@kTIZ;7YNkqV4V!(zz7V6=Y^i0JF=t6ER)`}IM8{?5BsEBIbMG1%b1P6$4&J@O==|3l0-=oe}5lVVt-1VPKpQ!VyEv*LHcMdRXDZR>xLI9EYB-M4NJb6^SG+#rsuWWON!_J%EnV?06gw=&Trj%#q>9i^XB`@H!#7z<i6W;ZaMsOUPLM@F$eB0O_#@*>+0rSf`SgioMP<X-HW~JT!sWjNbp(X`_}Wk{(Aku!wxcL1T{3kb7jT4{LH!M_wLMpW=z(TODRq6F-etA<bU#d(&jcHV!+4Fcw;lhncHQ&ARg$Dft8SPJ1~clZA-;aw-US58qJI3zsuUm%t=wx_GWo3Lo$A)jQ#dbefe|M`Z{TjY(-@-UgV$AZdZ|4>hb@rdaLC#FxO!S9<mp>d(n(TB*pRre{>uV&+dI9?mg0CtK8-~_GlS(YL-WGjyTyNHJz8uq)AK@H%;1?jZ&Z(cY7>-vUI`pqMuIgr>Se9tv(ui1s&WcElj``vNPaBiG2!vRyyl(KYqIwz2QqM)Es5CQkT_dQ<*=bO)tG19{tg_ynH*od9#|QyNs`W7Aq7`kpKcIPM8o0IRK=956(v80g_^cNCCN(;;}m<)lgqOm9>Y>d|32G3P)c@bE^f}3u@rdfeJxje!;z<u2$|l&U@~==g>A2RrtS?LSK!%HFDM{l$k^73+8lQwYKdyYt*u2$@)&7Z)AoW<R^ND<P$$^g})aA8Z;*M!1e33Fq4?cOpu@lhJWRp?pDiY@<m=;yJ?cF)sW#kI939~<^~yau5aa99H~XggOHhLS>|0v+nj5MdcO5FIs>}3`suScuW320+QxPu0Y>qCtOV6H*Y8|o&cECE<-5#TXQUSH@A+=!uqCy~9_K1apCz-4S$@50t7ktDF=K-nh^X40fZgmWNpHw&1!sNlR#`eV*Br!2D@%r2usv0nYOA!B){<oww9UlO3fa}W()@N82nt*XryS78?^koH@3eJo|4S+<1LVqb?`mIe^f7z*=Iqkr=}25ZTaVZ8@7?MdS|6)ECC^kurw@mi!b3C$h-j{hHOo#o5_vEe`N-p$y+<Mn1VIo4O{Q()p!sr`M2rRVgkLG-q45j>QH^5&t<23}cM~HhJ=Jkg=Mxz{{8F;qbrerjDRn|gDZg@dqEbLq$3xB!hK>}p!v@3y5F*?_(lS&4A$=oxvyc-Rj}jc-Gv^zHQb-TGL5CXhPR}#CP1161r{`%4?SNw#ev$<Vx=M<nmV;sn1UpcvoZbxzNpNqhC5nKFDXO~dQRyRNxKKI);qSgf+qnY-L=h%TF+}CJP^Ya>ntav=3SwYmDrIL*<r-FJ)!Q<%FdO@7*LZ{Z-mJ!qnaOcaF$1E9Ec29<ozkIkqlRyX*0GP_I$?^luCiEm1I4vtw5Y`D0>y&SuN_$VU1F;rQ+xGX>5c6=Z|1I!GSl8J|HpgS&RJfyv#UQjj6bf&#r3<~eH4F~rWO#jm9E~je?Mow;`g{Z@iunkTcp=&@1)(-)^fhquN!;xayXn??fvW%n)&IOC7sRO)tegwd(nXhE<2Yc7H>YD_%|C3$9qgcVfb<BS37O3-PHHx%P0M6t>vfpm(p|EEjH&YHLaKP)3>_XvhLcbOIH_5lk&R^mA9LFg?eZ*IdiJNuSefbuk)rjO4K7eoJYfc-aEg$;N>SLZeE@)v$p6?v&r~+oO>3Nc@MAZ>K@J)u-=W$So_tbw%SYdt&Fo|mblb*iQHfy7u|it!!uUvF4JlLHy+1+RQ<1E(H(Na01?g#FL4tZ-*B|nG<$@jIgzpC>oxBUwe-$g_itFJP=IzD34^I}2UfWc^N)L$X(3T3G%`_K(x=2pwlWzp3_}V((6&tyq)82va=RFfJmn?2X`8T3BDtw<6Z~mGw_x8EKk*}tFf96b6NK}w&dYX@G|#%n&?xLY#(0x5&%dm2dAV?4dD=~Z?V?@&I|;%;-zA4saiQLH6&gtNdw0iGe#NJS!VT@icUg+c-S@1A29Cg<@y4mN(_CK`xEC5Y!i4#yuwUg{uH^xDhehL*l24Mxa~$W&wd}Ul$Z_eo?4$$>FL*whw2r$v{@+?_2J_Wf{<m7^+hy6DpSJTut3UR*tLi>l=0ND*|6pyqo+V-5S=0P575hVxlwwaZX4vIPwwy?kxVNZT+|yP}dO49Uumwe$%%AVz7FC=E5`E6DW1Bo6NehuA38V7Fp<RBfzA+~d?bz5LO@k|qbB@KveLCB6;zfFNl&?^Qyx?m|WpKwmw%}?tY3-eIbwN4mVna{nJ?o)I>u4F73O(*9f6mjf9=b^G8)=&*nqXVhFk%K@552LP-&9RV%-UW4GJjw?U3(KdeU25+!M!$2Fw$6}Lg0gaSB{v-CkO&{Qixt8x>cmW{M3AJzD~Ozi7q;(vd~JJAS+R+RMW%Grju0KoAk;?GS;KDn_pKyZT&iNhb^6z^S>(=EDK3Mm?V*O@L`2X%3L@pO{u58tdQ%c6N0uG$3-MDQ5s4Np}MKv&iC%Jji5jw@}ZUXG*P_s-5al+iWT#t!X?N@CP@3n1i3gr8fO&eh(~^p&WZrg03w1NwqvtKD^yL)Qey@Q8W^zwjZAb7f*wrRK!XRc5;#y`ApiqnLNFtn7yvU?_6Q0U9*f7bVs<<MJUgnVgIQr53vX6!>`>}byJ((r6PGOs#{>!xJb!aeWJIto&s;Z1Nea%!Q*cPO3zbD~@J=bW=wj@sNU~HX0Tjxy&n#S;l_}140dDOR+MGZ^azKf_U939(KR<<upJzA441dO!dfrp4t*usTr(LBP<ENqU13Sjr|GSrIC#$KO82f97A%bWDd%+MXU<a9f3R7zJ(kAn(HTpTP@!)ueKUPTctw-h{+-AC{;INgoZm5%F7V5dAkKMH8#g;>In%}D}he~B!p;9Rc5lf(#IDMxs$8pT8%FFTYtoF)Rwq?$(UuGPhTBFgLtMQ;RpCws}EcBBQ`;>g6I;QEtm^>4-K|5rAVOS!>lk#{l>{c-(63r4;Dm9io;pZbt1IhapQ#+MKomLX5ly>TbsZvWNb1X;GVGqrDO?SJG?D^|&swQtXo7A^4hi;W`zFWyaBEA?mW_*M0l-?&MA1+0eYLZA8Fl5j$mc`QYY*KopS1x3rYFzcOTH4;*<*F0RP*6G>fJp-SHwwehBDoVVVR%6WC?Gk(4J!HQ0~V{*@@L5`%lzdlm<)wmg(|(WY{l!`rqTVSrM&jXGRl1-hao~6St5NW9CEOrqXtR?0tsNuPqtlzHYR#f=BG|ieJk1LN_9-x2?VjN+B<~uar}II96=D=Fu_z*_MD?snLd{#KY6%MzOqAbgP{C~o{2jJ<b^`{C*_{PDrS;nxJg{2G~2KH!<|SvFWcv-T}qzqZ^OTKd>fyCugug*>5y2VQg~M<8zvcp*<5G}cQ{ElG!!sYqXZH%XrV?A9mLS#haxgCB6EUOQVNOt)$)W=%lg?Lr{m}%+)wS4r=+;bNgdw_Be$b=XuC*Jg&3%`PfSisq-cIB2~TaA;`zdq4hj`I?UU%(sWVBulDN!jD>QLBb?D9dvQsF)c})zX8}w17TzWcYC&XpSQB<~yYbnu2@s!9B2+dFy@Y*W7qXL>FD_Mpr%`hBKOkBiX-rg(EPVM#RF3DsNOn^D1;Lgw#<Dt&ou`|BdqjzphsF6NW%8Mpiu*y-c8daaGa8V<Tm%J^Q&duR`P`gQ1*sXwNUu$1Jog~pV{`Pj-($;09cH;R7ts>9voV3`is9`B?Ew;OH-jppaKesxoCek)cx4<iV0k;!f_ZDAt)yA}Hll0QnE${7aKRb)Zp-SKa8ZWZ57wJtE#(QeD4o<@)ixZtF8wIo)Lmv5ZDZ7;|=az@*yN9JZCPJQ+5{r~K`>iLH2;8mL7VDKDU>?+2uh#c=*LEk?a(A|>$78EAZ~yPTr4DENZoS)KZYyoLk|=2$N=x36q#HUP<2&^~M_+pubE-=M#bn}f6-G+cW|1QYO6P8rKe_j2w~xK9(2era8Jlxn*`DQcwR6jwi=X2$K7BXjyyl!ga0Z7oYrSEz^Z&#y?`-*{9oONfG=Q91K&0ozwYSJ^rEja#6qP=<VFb~Np82X=F?{6tceqyX0&W?*!5{B(Icsh*DO|M3F15gl5(6|7g$Yi~JZhKg{jcM#+}O!pKUaK*5*TC3@y+(JG)ekSy=<|Vhlg97tt8lnLsI8^#+H-st&{>r5zZ!~FoAJIG$#<qvvxUWC;8l2jwE}2dFj9PK7V&+T(hos+IlH*8Q-5Z3tC8K65`n@5sR`|EY{!0ELK<lW(z81ZmWZyeIyl<zUv8|To}r!`%^ugQd$^V<bOtcPN_BFYegcO`MgxV!QLq;jC#I9cg6rARl=CN=+gGi{5qD+y<M7~@4*Vg!DBLcN7F!b+$ERsNu|DfNuSclOP%dFf>%@uu^q3@hKU>p=-|Md2+)BsNp)lc%sD`Y89);i$dtqeD@5{mq$%sTm>$zNdP(av*WGc)7>P<P1j^LvjYe6AXS7{tT#{zUm}y?TV4Ym(pasjcA@dlSr?$(b;mLs1HYju!E|vozOQAMr44U}a`<s|$x}+-vOYy2ZCArbFkEvqr?Ru%)<zB(m8#Vn*N<G@$m%dU*+qkm1t{wCrBTr0H+QrUoo2JfJ7j}c*>OM7>$z;J|uCx{AzF~4vC=cdyF&opePn)#zal^rljaCc{Eo={kDbKR`!7jQ-qZHCe_0#OM-i!0Rn#=y;_67-)O}l6#uC6?{6o;(t<G07pwJE+xiaEB4#Tv~}o=P5%tEOvzE2UM(<XH+T^BPJ4sf0Y6)SP6a^f3_B_Qs~^l0upvaNIl8A~^^ubwm#p3}68un2iAXXK%5JV5Ej&Uc#xxN?45aJT3%+CJl@jVuKx|Z17Vu(HDYxo3<-(Q6mL{3S!8S2jI@&L`L}0z??=1SqRiYjrPk#BL|ad#^_NBrIb|T=%{fdV+xBabd6jt60GB8+5j;oaGSu=2-2|w1b52xO-GT78{_CCN3QbtXi_JnXP78{9?xhrNjw;Av^VIgk^3YGg+@fBlxd`?S6`gLdkkSV^F%UNL}r>yV>3E;yq{GF5<)1ISeG?(9n!YC;8kaXAoo|(`V-fm8?4;b{6=p^@W>iwBX73+sr-nZx;9T0_UY{M2#5XUqF?{3<D!sQ>V&f+K^B)Nl$nUaT-LhobBsos%S0S;*$wi6@!TaN2!On<0hDgvoRCb(NVXlMe4<xtCILn#M7^8x7k7V$uwsE}Hi<|^gF@tb{C70-LA_1wsK#FFp~;%hXl%VZg5q_<3O2wP;RYIFU?GGPv}=WtoRrQ=;Kaj7IWM7y7pZM`F(i&v=ptY9bhP_zqBaDgg&|RtrcX6W`tegHKMoQ@2_nbO(veyWxjQyp^R{g!IQpTBJhuupj1_+N%5GMuQbBF2sJuEmKX2xX<usLsSuD4-tQ@nrxL+N`UvMvKKtW*`O;@*FeW@CiJnnzpzB)<e+O^c2<~mir*v0aOMAAvV-#jA-4KU|ioLX?bpUD*mS7!#Jf+I2w9LQ{?xpFI)|1u;)2kAH46WC2j(VFa@4|&F^%s=7|E%+mTL~6O!iPmj(+E}MtJA2Zc)Ho2*X9KaWx4NBl^3}<AxTUtem09-HKQ>v{kIM06-d3zpX3lbG*weYLMsJP&LZL*+JT!>FQX5V;D&?N~mismn$^3S>+UogcADGZ_stL-&6^;+Zg-&62KmKXvR5;E+0kWy6bT|4fqX8g*0Fyuf7#fgBMDmbKB9i6d2Q&i<(T5PEqzEOFiD-_(Fw!8Si~<8AFat2a004R%Z%=9bxIUU>pmgbV9Mj@pc-S&gi;TA-IS;wAKJ;9evsXytL*wK>e*rOdU!GKa)4Qdt2SxOyV5Ox+dz>W=L51Wa#^E2sgY#K<FAx)NP<?kHAZx^<MFKmoecvFG(x<gR4KM99m}fw@G(vmgn48`5-{>U8?nnxfS1V3Z3ngc;BijiDjti~1s3DmyoLhX$RzRmLKO7;_A#veIHnamAsM{SAy@rzsWpn@9`!TN$ULc9-WZq)P{3cWAJEh53zd4Da)ShPcF#MMmH`cX)@;KXFg`Y^mpNu>(@c!<p27^o`k68k<n&e?s7*SS~<L%X3f*V4l@K3(v{e*ViAP9NOM;vbrTK26%V>87qT3ae(7~5xoXvwk=?vq9YPm9aq^HQ?=QLyD3DT4DuEz}eunm`_+4GJKD43{+gITH9_A1hw8=GC3!V8J8c%GZf^^F9S@(?%k||JU&`hJUuB(k}5$@0pA}AV%(hU@SI)WkYowTNU`Ka|b8($PH#<0JFXsW0%FZtbk(l-5igQHAt){(&Z|ix1grYSEG<^0pJg^!4qT!6dR9ue9P_jBlohJUp8v@U;c4Uq8%G(E2bo-6&`$?63V=p=k+o3_k;3G9SKdv^Eg(MB;1M=rjYneMq@OEsAfMVBIa?4hq=W*X)lkDxV$Xg4_G!#b_Qn8B`p9h2$O?c{%6ejE!c9PvN<G$A)3i)@>$hqn#<r~TOv{DBe9B@NmA(=*C)Fadot2P^FbVHwZH+up@m(1m0Y;%VIav?lo!c27egC7dwVSokYRrO#*e$ajuqur+`8|Td-$LY>y7rgKWymCrm0riUSF)M%E$eg5S{snl93l5uq*(yN#O4>5pQ{C3u!9M9!bA;Bisw2T7FP?H-`3P(fIgw=2H}Zs+;W6mt=2k$SDH6I#$1FNw+lWHB^uZV7_YI(>hNWW%!aeq=_;b)?C$g=hFT-v??vw`F}i5JOgcA`eK(UQ4qVECdH|ZC|yJC8#i*CzwtgCm34PD_$lhwf&?aag)o@lBK|9KPl0+rrr+A#?+4B}qD=dj5dvkQ-V((94VW?;L?``3BXr$(#l}NRLx;hmm691Oom}JQ?X<iO?1l~?F2@NegN7{WgbfB}8#&{%p&u?FyXd@7uSAO+fiV~>I8riWNmsXpP#o*+ct24bmcxMaN$R(IR>YbYK(YWPgU)HS97M)Sv$FmQry=~GM&S()24VW&uqzTwS+&A+Z$=Llu|Y^2fjx2|DJBjq-~dzN-&3Frd0B(XkZ<L&3^`1s3-#|Y3roit^69qN!y=>vghLyETx2fh*JYX-iis~%olpP9XdT%UMyCEuuc{9ieV0|XNY_Q0OC{Y0_kv;Zk%*JcE0lB4g4&7^N3r8Z0pJjXWH3hcyZylAf5^MLFmO&hPgO@h)QUxV<&P}9@gYQh*Furs7T%v`ee)od#QEYWdbgbt1sUKbeyfUtHY^MQIY11^{Xy<O11hzu7xnzze_f4?hO;?9xa(Mh6~6Ofu=c$X_SC%aJ26!>Zva(voUXb)?CQhTPlwA9yVDBPSMAxNMtdn|g9;FJLQFbndM#J3_d?_9HOak=W~Nb8v4l>%{7D`VHACKK)Ebd<G{Svtb1bs4HEoaDEiw(unXy*#neRqroZeVcO}Lvl2!mY5S3jlzx;Ew>$roAiFtJ>(<&zwhu#><9DU(3}%Tb*SYosf*>~Oi{*r_Agp&z_FF#~1(((a^5k1tmIKuov+!ec-k^?hdkwhES^^?bWuv5+Y^tXO1%Z)$~psVZt80mu5pnlKmjt~y?aVE1y-VzKdr1#<mz@7i=LT&s)RJ~0k_Mjd}4J{W|3NXrO}F$P%P8+h_6QNu?-I~rYuj_GwiSu-|(n^x_@gX0IahnKzFc694(yrr|tHs`dg0aXVQ1|W_;6Y3oEE(L3ZLc^9(^b=fqrHd~}-f*8CN0yeh{9n6H)k}C6edZrlAlI!IEq8_-xTJ|PFu~t#kA1G&&x@x9>YBaTq91(DSio*f-sYm8ks%m`gwJRb{JYzp7)ECs%``gaE!NlOCi=&)<|O_8`UDo*j2b{Sh$+VBdb}3XaOzr*R3+6KY<IL089k4jLu|(&atF)()|VMgW|9?iCm~0-jf-?BdfR-v00q4!q8q?cg%*#5S&SR5horC08?3kR7`vd~`+MvM`g<5R1wSO9@x_X`%ksw!ma45w6~=08uGQu8fB%EEts%@<>sT1(x_y>B0KdP(I4})O(D0Q<AV6FjSLIexeLn0h?dv9|&tV>pxtNzNS;C84N4*DXaZepp`5k~!v@+-bW<@_GAp#ZQ%m-l?_FC5c!!?Q80y~M!L2N9(m)#H5aZki*<vw2BMU5{SmxO=0cvGVwjMy*k{oQud{tkTU@$!l5TW$5+CUZKg+l9>F#k0dIffrnXK?yHN>Tlo@P@JhX0VLCd5^6ehJ5_XxzZ0c>pnrwjQQ?~1S2c3R6+(U|Fht|yO+jG2>5(`B`+wqC;zDMW=1H6~gKs>I$dzT>`Y)qagYBLyNxwYCNofdsD7T+;v#D4qu~;@)EGEfgNK|D;jmMpr2bB{iMgM&*K(&7=BQQU6ry7zHq4same#NfTY+nF@HIOgxz*Z^gEgBBylo{?=>E^{dJkjxq6i(8h<NsAOPJz!a1Q!$0RBAcF3xrXdb374rA5htxIC7>qX`OonhiFT5o5>jcZ<BypbCQ2)^?ng6Kldr(hgOb!s&fZ2I7GQ!jcI-`8L$(-N%pGQ!&%Dn<yQBH!!nXv+hsn%yG5+enHWW&!=eI-)@>fIuib`h&=MI*+zw)iGra4;f-wguCYQ(Fr$GLs%w7UrU|#O}zbJgHj2-KAR_clphFJ9rFzDLh4o6CCe8y^-^o++35Ar50$f>GU_Kd`!sYk?NY;RnFSp{en^YMUui6GZ*l-vR)K064vy^4aW)6=!7R)1bI!6a%_zSSqdK}^`&JOUD`ART>a^}n)eo=2C-;m%*c&*S<=n-&uos-E85=`w=<etL0GsY?lTAU7C3S&?y_4--FfPmDas#HO=QO#JWX>&w?slm|}VwCZvCZ4P{R*s<;+F4r?*gvLep!_|3rPqtVIhB}5YM8b5>?<wNNzLc}LH=*OZ&`N#f`@75!;cybkZZDc+jCP{pWM<_F2v_y}Bn-2U@zl)cYHMk~pX%BwS31$-h3XV5p#|=rW8w5V4MASl@x%?$6=n_w#!B2nq_+e!TIwx8VC_SV?(7q_EZcyT+llfxl#b58m@}SE4>b0IADN^>mE+|zO4hrkWP<s2lWqrbm~a=*hM;vA9qbV9sYZ;D*yl{KDz(3S2pkU0HuWctH+@yK;-Zne<sV=cI+Cc&@FFtKtS(#ywHs(0RyU|t8~Ynq?LS>&(5g=XaMl3aLa>||4Hc&;obYVi6xU%+2<7NaxYNsaa^vBU-blu2HJua3Ey0yX!|^_7JBPGH*=oHY*K6Lmf0|)k&WIwhTpf*39?+;O)y2TZ#YY(Q9}2ueHlqXTL`Lw+DN}t(fs<?shi6v>iZS{I`?IZBkC%=jdc2MK3!(!wG>ba&ig~yk1)nrrdwS7B>;!ilAY<olT3<O>j)VIZ)T)mQcmUcUr_XJb2oo-FDRSyf-n7?y^H;2^-#d_X)F9ivWp6WlL~1%D&+XONm<)B)DLehlfULm{{8C!YXGz!{voqEx*4eNpFUd)1vi92{FG+#1;{qO6LAE1mb_OPL3$`qj2=8GfU6E`7t)Ber*0qV9*v)VyaIFfs8l(<OS2U3AOBuy=HhKbQvglrrrAJ5ACd}MuB61KO;6^sh-H$O!qCW&dL~S!yj*Xj>9Gh9dn8p#HAFvw;xEw^Wf%ou}aNGa6le2~TNH=JWTiHOllg-y<H?3`>km~v@f|v?b0-=Ie_`}pujrgRUo=@bU0Tn;KQJ2;!4W+|xB__@gS&^*&gUAP*gV`3U%yacXP{E`b=AXn>53TV4#IHmS6*0H)XzOe7W8Xx^6q-Ak&iSS!yQi|bO{)7*y~IX5tCP;M%Fp15onBIjT)>X!VnAsi5h&fd94+leZ)1*547~xROLM%zTP=I#tL8+2x?}TraKq@mbnWe(n66_|N4c8jN4=$^UQ(1%`zK1B-d;OX4hipl1yATzxKY|wb9?_2|4@d5t?NNqobSx?_cmo6^&C0ohou#!O&X28cBmh0shxhQ<Y+<aRbys*kYBz_m1p)P`OBDZciu6VDF|XM1Aoh4GUx4QrmjP@`6ndRn=EZ@e!!)}0v)1$eBR7);-!b|rP{)>lX@lEfVZ|C#6XCScS+UfP)hQnN!#c@C@09Jd)dT8#m(H7MC7<i3sRoNM+wM}(1}Wc{J69~PJM6>@5LWOZ8}-u?j$0y)I1&A-1`U*JB31qHNrZkG2Nz=Gu$gVHOnh`q>4kwsLLihM5p=fgaa0If_Tuugkr`Q%UPn!wW<%+GwWCy6;KlLhK^?SZCW4aj<Vu9e%*cCB{#o(MD`SWF1g}qi&#1y$;Adsz%Cc0D*=2t7wH-|_n}96?}}-$?@=4o9wSBNhj|phM$N;7@Bga@KCCnJ7JHW;z#5$QOEAg++PwqXCpwuOI)PUdL~<tOJT<Le*GbbaL6zMK*J<~kiZ+0G+Epl%u*fa^c0zNgy3TZY3NBVjHa@RAj!g}V6x(N}>(<=k1!k0(R?MHeSDTnYb2N{UqV7sr02h)d`p1Cl1h{qeBQpCO%o@pU=xFwSH{-VH;h=zZa-!pKGP_bB-*&tl^3DAmpJe*uojo+M6DsM&!g&hrM_26tJf@Q7TxftQ3UC!oDdboMi+Aj=2OmCzZ6W<+PvMM5;Ck#-E3zh<D>4{nU<O-TAJ?(nq#w2Kq?}$F9DG*U#m4j<?CXg|Ojm$$BAC0^LbVJgQ^JKTgFn{8%S`I+q6*IbOgz-lKdiqGf3@34-&+e^>&0tFqc4Zr{!}y0B>MHME~Wf}{OQnjwj*6BXHt+fm^JF4vAy<3y1J|YTB~oJSP5uzJFt==8yfD)=};H`L=BmcP)Oe406@v26uA}>y3JQWr~r<siUU1`UmCS0)e~7qK`4+nzRKxEJJI8}1_zjbsSqGfrrI?1WVuqp#2b6VF@4*F0Zk-Xb}kSH2gn<^!|Z7wJe-&*MJPcSNmznmq9uBFu}DNoCLJG1s{<D!+Dz$7K;A=X1zH^BuC;bB{Z=>C?Je>;+=(j2=}Ucl;+F~kWe@?<gube(43FRH=4`o94HlJ25UEgg9QCk5i3ZSyHk%$~`O0lvtyHw<^Q<i<E9WcV%0<N922klvb}w?UM&_ec^`F4qVQlt{INpRq^UF-kcxAEEh!A`0LC?dQR>x%kW4Hbc5kPTZc<HY9PFD0&Gapu7n^Gs4WRgi!-<uxMn<Pl_-0w_D^5^D>v|{0C5gwwAp2Qw<t^6UU$~a=zKJuUPPR2_=*-mJ9Fu}UdekfnhAWz0tOM?3)J@(7jDzA|pNSCmUOge2>@4k%iz}UqYviNUMXc@w`_;w{v7tX>a_(X(ZeDoF`n9tQku|G+eShV|@oW@niZ&9juO{4x>V6(`!?Kqt6E&i1lCZgLcF>lCRIK$i1XrrZ7{c>0#0M86ExKPNFR?G$5=!@*nx)7y*{r07)LM#R8N+CNnl0fq+(s+PafNb74DF@&-!Fk+oQL_9p%oWOTsqTN6%q{Il+T34XsxV%6R-%-{((O;6r2?|d?z0(8)j*dCKWK~=IetgrYgoy0z>0mZFM|Dix1CWIj6VFPpc5WFD?%(nk}SD|&9W@~8m71BvN=3ywL?EMUBY+w9XDVHO8$~~H#0t5uAEfM)y(OOyWCLsUUHBp>_+O2dgVtNs_xMM(;Ns1w?w7(nHu%gc16v?&cLFNS#768rxO$}X_{8beMik-2U75}EX1~Fo&~)l9?n7hQS$ocK_4_b=n}-&VmWD_h&<wYkx4&c7I3YkgHm^7!n9Qmf~{TdGf{g_uuDh*o=}VVq|95}ndZ~Siq@~5-SnP7h-^T$k5>MPf&4*-43*#fbdO=doPn?C&3f8AiMtCE5T4uqoCE#Ec^!!c_g#><eXW9ehbjP?(cCFZPN#8X(=!<Zw(TMzM_P%0_X*+7-0%B&Z<O?dSw3f<vD)A0XutLoRc9-KG9X3p4I>q^lpEuQH#mMMy{^-Rn?i7wlO^^8&6g4RL{w;fF)?oynRevn=jl^9(-P$~<B17e=`pThH{*3LOMw@5fv)Cm!yJ)L?VGbE?9K3cRU33O<2fEn@*0g-<SCZS<Iwt9LojZzvV;_bZ^N#=5htL(W+2UE9f`-HhDUMkw#oG68gFn=hE!d=N)fI)Enl22E}Vc8l>-lo^y`iwP_s7RA$O3`1cf@3&zlRN*m%7lPj4w$t%EppNl#rs8Z!63O_qOPx;2b=ca)ltZy;mPQy*f2vp^F@QgP9wU9fs?h?k7w2bqgF>VCI-3<|Sr9s~TlCP3*Sy|klTR(j(NCzz$k@}yG$#AaDM_RMp;dW*MpGqcyeRNy(|&xm%|LX9qCu2z%xJ77;*7?iW4N^5eBkTgTs{Xe;sCk#|g<qcfTYZ51k@&Yv3X%g<bmBmcOUlktRb&9w-%AuV;PB3|>D8e;c;J571EaA`7)QVi~%;jvejaUX0fCrj-#&;`KFvogaN$d5_Hri>9(7q9}%wbkj5ZJ0U*IV9d@iI-<e**lYC1!OktDqd~o!|D=FzM85-d6<liFMEq>N7SB^$+u;d4t79k|mV706q^#&|<`1t5}4`m-krnS!X<~unBNUSBucBwzfeMsj3Js`{q21#F;G;>-mfFth)k2^8ljvT78^O>`{`~JtK0{szsCKNVo#EBjVbA6Wfj-Bcj9KY>8RBvWDQPA`pVcJyuM^-AkCn&M5z>E>6cOUh-T`Q}{*wcPX?+u>oFBkW5{xy}q}!<tug|x(S|4x~2Ib!}SxuhTC^-TFlU#mtOr5cBF+6|1cVWl-S4&J^XUg{rJ-vTxZj65)tE-uCkZBE9jT}Yp>E$nc8>6_lu&H|A?6NC!+EE#AG=rv3{yOLDoi$&X!#Fu$O0nHYplhL#ep$inFTMf@>Ios}BrzdWl`axk`Bn{IKVg@_EC9IpgOwDX76+>3w$gl-HAD6&sOS4*wdzH$Ww>3<ng+yqM}|5{zus1<RO!391ehDkF;akTUl_lXz3^VyUqtz&k^^pUe=#XpR9*pW<Uct4CeKFi0Wo)kQVsi0`sS0bUPyCaL5M86B<=m0pfvuo4W`?J%e!K*_2u%Ly^p6-#Ny)Ht<pLSpsJPLP>tJHeE7g5;>YGwcHtS6%6$jh~+2k8y{{k4b$ECyc)ntTF}JkWm2jLTBDI;ZL3PKE&TkX`kq%yIvien?V!@Z4>&?5J(vDU$5QFaX~@|TB)Ig*x+guJRhkykIwlysaTC3_OdwU=z4)OxCJH2^kHSZv@If&DxJh<aEWz!PXncQ;t~|SfC!%QH`$;8TbNV~aE~SD3_R0xj0E--OdEoe!`Z)%bMgC9(&OrA5RZMofM#ot07F8SXQ^6G&u&)5ra?O>$Dj9scL;|30W^*l8+Q<(H%ryz&=MWj2_PwHzP4#B{vR1h<Ur$L_ai;n^2xE>HHkC@F8Qok{5|}?St{X0T3KwbLBLcW%!n>Lq-VT`jin_hOTU5+`?;?=Sz#IHl_O1zp?SoakbDx4s+S!zvc!76MX7)t?hD-l+%uYL=_k+k&5Cj|X3G$#d)_PKg<UjdkeOd+_2bhO_tfEg*fUJN@#J~`iSso#G>;||(0QeSJY~T<vyOYv=m2oFm;O3IgSKq=U(jhg_1mkli^`skR%PIxkOKRalp`3$ZiD;`6-^lyTgp7g%zVUQPhJOnL~}`V9N<X8jbS<Gn316w=L3+wV3u>_OpMJd8fYMZ!x}E<@m63Cu#ilkV|6!}NYy(5SahjD)2P>L^yGsFzzq8V3N>e^JEw+!-vze)$GfJ>E~!v40LWI7yZDlKa4;52q+QADC%Lc@ALxn~et<d8w;kCP;WaOipP3bxt${kDA2Gm-a5mPa0>n0TR@7C2Lw=@1&Lj9#zYmT2^poJljvsqCNf}HEg+NDMw(&_LP%3=!F;n|HX7(P10q2VfMpDoVxR};zg;f*$KS!k|o?Z6sU|}~*2bRYmZkx-G%+e{DX(CJP;m-;^9(geXE7YWs_UOB3og#0~sG9*z%S*#7bR$2Ef_7>j*<U|Up*{#qNh9A;F$`1G%APpbSle*t<)CA#&v3a8PNuUaH3?i$E2dh&Yv;sD%i!!Bwp$4P1EaFhm8Z8ObSWfc5w6oIPtu8crD>(;FJfr{aiw_S5*_SVt5(*6D<~a3V9iVa%Weow1Q<)Ibj^*AveCtMZiDm64j5w+AuYp6PCW9w$qT&gMyO?wNSc;c$0z!1xp?~lB|MrXMU;S376+5yGJW!JPZAzwwEyVmiM&qKu)K?}q(~jJ;yAzLY)?BfyGA}{DmY}_A%{?}OHXdOL(EB&-=y8lU;~6%e2j<6OYyhh(MeaObY!x1SE`|s{nVpS@$$KRoN;w$i#~&_`e~tSeOqY=XL3443Uoqg*CEE$yGymrd<O05X}S<jwqdTrnJ0uFfUjaY`)JT|z3q;FE6A$;v3Jyu<qnH#Ds!Rtb_O_S4CAQtbQ&8J53tx`1-a%f0z56U`sb3}EZm~yC(e-+c-PcqTQrD~l57Kr$JUunM!Ibx=2KeM6CD}KW|Z}F-JP0RKD)*)d{R8&Y2Z3)7(E5{7y`2@+l#yiffcU+w>tKJKpH=_4kKtnG^Hhag_NO_MCA~B>WGlM{qZg`1DY`HH{XQa8wcEh69~%%YDCUv^LSNMb3PddZ`6CjEQ9Z!`?fLnuz31zPwK)2KeN^Ba!M0oPcz+RfmstIR&`NiBG=u_#F`~^G(SpyWJAyxMOEXUlLm&`;fhWP!x;G+8)RzPON-Vo?I&+^m?{!ISJ`wgftcgADVR~pv1SKQe#2bKtj|=?#@Cbgw#}iy61lF>et2kJ=uF6r{rLynK`d_+BVy}H;JX432#Ld1T95)vo-$u>h&lD23JvDU9Ygw{<3VFBd#r0icj#y-$K9EbgG?vi6dUeVqv&|f&2w(2fGP;PY<+=WGvqYNVnu7mInI#ZtiN;GT>hNF$IK(f#*bq4u-QYXyz~c(n%p0<Ny~1XWTY^#D&-N6HCOJ1C;G!$$(o<5>1z94;H_#3P7tT5)?MX$Cg*RaxBe0v<lWY6zf}*8-fLHsJjflc=D#1LyfE{QSXvNa*m`jnYeCmwC=@x$<l0Dgz*nP2yc^d8FOEK*M%F`lP)hQ>DXhJ?fKhb%hqXSg93%icg501faFOi<JzZ`=IOZClAU8Lk>lcLXznCX6et4C0@CIJSdsn{FvF?|a$vxmCq3To?fVz@^@JF{KvpEWfoqS6;mW_$<%{S(0P)aAHWR42Zot;+(%)blKbc<o3DUW@oXAXQ5)aLCoGZgj(2Y!!c=nm|nsg$Zb?IfQ1{2~MbJL9t>FEC|^|NPyuA+8gzjne~A2KG9bT0}#|9#N{>1bQvNmle)V>)UQZT%mTmF_EW&v3J(%Wsh!c{M<6m>Rv~S9H)90AA@0OAn?i8&_GNWJC6V|6qQ#?7UletD7m9$CH=v)jyEWO`iFx$r^+v#nY!9=i|Jw!|DFWeOA>)VFi0Vg6ib!?@?JS0%OXS-g||~%)bcy0+EjhW@*wz#(H8yOi*hC1^*vgJOj`HT;XMcXjBAH!dRV(4CtQ0uAsdu#I|BrWjxNl4-U>X5yF(f(SuF7G=k8@)Mc|M}@Q&4xkK!ZKT9xbB75*{Ny44_(8h1NKA2fOLL&Sni9@q#>2hvgE)ZhwFm`+4cpCfmmjo>^xMr#DAYq2Il=z540mk?s;Y6f!%5Zhl6U|NNj3pM1mSSN69T0%j(1o=`pqP}T)0K-;5CWAFc%V7EG-GbF2D-qRtvrJy92VJ{OdHOVV*jK5jht<X?LSW{6x}WcEoQrt{&GRLXl;M^!c;9I)Mu6kFuq!A&6vcTg?$LxutWFcNe7u@&h8w1-ft6=ISTbxK3N%1jV4~WF`vo5FBhLZRK+rj|tDXqEW8*nw|3*lsDl5rtxg=zP$e<A%*s?(ow-*TiW{^<vnq(90@#E%DKJ6E4?dB<$ke~*vI6QMT0G*ICLAb{}x8a;p7W?ulr!<|G>?&Pv^6);|{q*H0ErV2H@=O-;hI(kP3Ee?5BtPRZ49wVt2e4GwznPgoV8C#&G33brFgOtK-LBy^NUG<iB`dsCg~qt(_UWb+4VYKbFMS$Mnt0tlGuRjRivu9Rhe-}NwM(WUo<znAxS8BPW^BS;|Cur}nKoGd!3#d1`0PlUVGB6}cL({M%$oE-!eb}Q9~71`it?fb4)*r}Z^5MwaS^GG4f8x2W{k*_(Jk5Vt1-1@lY*WH-#f78%CA4<W7}=Q0;MsfttoE{xK1s(H#SCp8$CYS;tl1fp?H-_NC)*`DiO4=um$Qgr0qGY+SrMW_dUEW7{aF&H_u`(>FEO~V%8HnVUx5Ql(A{fC?$v^<!NO)lIig6nEm)V>L(=pzi1N9(0vTfhKm6%&XiMQK^l$&nEas?i&vr3HV-Uu@|)RNm$?W>uz3q<XDi}{{rHgjeKY;c*#KCiV*{H28WMw+H}Be9&Nr=3JI!%?i^sI|)d@2ET(8tF%eiWWrC~^^)XKq$uuphA3!VWQR5T6<y!Y2D#l?`z37ajny<WPPHKtn0dQr}Ff6S2%$)Iz4>?L<aWTZf`i0KZ^mbOI0J*IRDY(TSQzNS@LDV>062$kE3cCMIaWNe9^+IqB~8g8l27#m4JRYwNu_}<0dVHfc>r&A6Wg(rr{fKyzZQTX7z#hWvx8q^G%X5^dO-nyq!1<`XdidI=NuB4<=J#`Wuv=?fY4e9&z+h+TBIHfqydTs<L@GT}7iCY(MB~;FIzivcG*4cs&Fy4Vrx+_-s*b1%VNSL&**3_2CVVhlUphxu+7P>1ItXz|O@`Z?!xweGE5J?5nz2UTj4<AQg<G>G~tMIqZwVQ5ut5#JLr{y@rrFy5R2?u*uSvaM8v_9FE59>9aK<(;{=R*iPH-|*;8uMNPyBZ*iO-Qs$d~UA~+^6~rpW|%K;+$qfCU#|h?AttDGq&V+V*3z+pf10MhFfdVVqc4O>&l)~>O_TDfG940HUuG`-hg_jTM<<lqd{$kDS2`bc;oVi*VJgG7bn!)%JWXQWVoCq1)6-*%wHbMtj;rMMr9^BB2CTM;_DKghJ}Y(X1y-hc$5Sk)FbawemAsoUOY{T#YKfk4YS>~^*jV{09K;qE8Xb6+-UsT18}5?I4TybJ+<LxrZ;~_a63~iX*70h&abw+nlW!^XCTd({5AonHl@3^Fv}mXONn~_=^Cukvog<1x#kg#41o}dwZ#F4+7yY`>yiv`m1?HvjB8*N=ht-tvYtUCwkmXQn7|lU%PTR|4pGpkGynbdyM=rB7Fby=DCkQxI0WD_-r<wL#gtAL7BN`41$`3|+$+wDor=A$cOG2|kIk@2u+(zdKc~i7!X~<`-9SoF))h3zXf3-hg-i{0mu2Nrzl(2+4_mbx=dhHow9kkj0q9T-%X!R6RzyaC18sy}Qn^K?l%<JxRNpS3zz=%`E%Gav__U8v2EVwzqEt>AAJWDUsBlgK#7r=G>mJHpHt8wU45WoO5MSW}`s5X=QwPNSi0dL(oln9%t(3mE4DoU@u!TrKmySGA8tH)TV#_~k-yPJ)2%-m4wLa1kZ0B>7FpRt17wdtL_qh)ERmll_@n(5yIl0r&PE*FJX;iv|7`vOUu_d^<sIO?EprDUYb^seWv0}+SfuGiNE0F8ruk?Dui$6-P^(0p{xF1n`+o9vDtguA0M4kwUkw2=q+nWen8#M06I_uT9lkb&lBW27u=%C&%1?|<4Dg~YH$6Pc4XY*l}HFr#WZWXDjgJP@N#bkRPvi2gUeHdv5DWE8V5`o4>IWKo?YDbPw0M_&?@74j_)!llACp+~dq6CqJJ>^7>z0Nt=w72r|qTy`4GIbG`&V%0XIQDm$SF**F;Gy0yhbX5dJbK($!$?P8H1TSXC4L~>%i5ersOGz(Y_iibR(f(BtGgj;%#QK%=xrxFgdq8Fa~j?*t^>GSAM?gf+G;nKvJ7ClF9@cyv4~Q)fp$bddUE<5F#+GnqqQ{ESl`~g$=$p>(vEzS2$qG%<1vki|G#Sg&i(|j61%e3q1C1PMR6@bFe_~hiXqb5YDfsdfQcbYsr|1{xEtIaUb|R_rt@@WPXBtWAm4VJ3qL3LS$k9}r!vvDay%dVHQE3T^laJ&D0dL(t)5NVO6mG=5%ux_FwOaF)%iZiO%I}uI_If#bY{Cg*va6wR~}oiv4i{^+Blr+0jZ9RlwyYd>o->4XuqHB%ExduG1H==^h$(siW+*lH3~IwAh|e<fm74rHTq@_nKNDOaHP;-cLD`ka`Gb#OwT0aN^#$9Bod*`CV&U=p+%?0g9CcbR^I7hkg3KPqW{KG@G#7f&E^1|OTH5twGI9zZ-QLc(zx6MR=6Os*Q{*yeRcE-yAN8YfJjcnKJGlWnZ|m1K}?eTs*|Q*;`Mr&`4skLsnv`Bkwl{m&KHenEYLFn=oVo`vAoMnl1BUP+Cb(ljF}de4oI+iN=Wg14S*$n#((?ZSDA&)%TnmW%NCRQ4;3slyTr$bwsdDGb5`JVhwm{Yxfrq<lb0pk^A=|qH1RnD=RdziK98BS%*44=Rf_K2StvD9K+~Fuv+H{rW(<nC^wyk<#o*B3FXe2M#^s-UA`x}_V9yqz_<GMq23v?GbGR1Wg*;=tEd}T9w~CfsXIW#XqJFdrNtDgIBUShsc4Zt9lwq~(A>R)UZsl0OPl_H4GUV~`AmlM-N9shNB5HRGMb1)#b>gQZnUy%-#sHY#(dPFaAx9jvM$xRu_i2$G6AG#e)j?=f^?mvBNGnI<;0v8E|3$kMEt`O~Qv~M?AR@EUl|bMNDz6<-fmEuZXbndMB)H~z>MRp6rZCi^n?V$qYn1mExzB0AbWhU5A;(4G2kG%=u2~UGrvI8QYAJtxyJ_Hy+ICTsaEL0)kCWlC7>7FkBt+H8p&9LC_d30jB}unuD0p%Yi_=$dIxVoP2yswFmnBkManWTx&2bl9;7}0-?bAt@HAEin)ot8Ehr4yA^+fvc*2tVZQGSJ@k6=s(P*CITWY@ksCKIJu?WdBkIY^{L{R4@QP|T9{%-hQU$GVJg26iZtfV%q(HbAms@9EAWSEH{UXuRw(X$@m{c`kys!6I3nQ~)T6{F1QYfsSrx4FZ4ie%4M>$*1TQihnadMPBbi5wZeFHI?UP{<I1$Su@r%)ewIDwG*HUpa_azNqET3p1(SFUig=Rs~OGbc8N~`0$0@2GmOFil|)47KkWJU8GXUQiW!wj?X>Q+Xj!+x^+ZgHoYKJPSWD?k^7Ww;r2#T<EKA(`*fm1Y{$@{N2g-TK(FlY*EFWjshb?ltZ_0<pLB1roj^D!zY&ec8^S;G9c*oFD&>Zm`XF0$c{ySELI#0b2p#k=v6doyiYSdc2DiY^o9@QyaoGaA)G>UkYN_Qu<j-~kE@F^H)%{eHt4nm`Xm%<LuWaidd61T^S3sl(?O&*6tL7Mx>uCp<Tf+3ZwPwDuotje(J@~Vevn?}VRD5j_#!#}@;soA@~ss#pD{Xl1ri_8zzuT)NO3vyMej0x4rF<1?;TaAkdqB1JWZ*tcFqGNxoz}x0zn|~Nom_?H2x?f7&I8)TR`0tYFVW@w8bh~h{G7o6f1DjCiEAN+3f0BWCbz<%Yf<}03kQ;{P7y`4rO1XN3whXa*qwQXsR1Mt`0XxC-_K+fi$HrHxAHr*{F`aaR)3)QWx~;Cs$Hz`prfn4I@a+CaFP|co6h~pAsx7lLp{;hZHA4NU#*c}0?ywfaEqbX9mx!&}&Dd!>dl}2D*UfDvKhbmYq7Fde_*QiigmR#^+KXvv?=N;PETihh^(<!$>|x7$?qqm6^+GkW2j)s<Z!%EKGGG+U=3rf5t-{u{^U>8&WXe2QQG5vAO28cQPl=i1762G5>J0Dv@zX0_O3L@RSAllZgMu>dZ~N|`2?v2<{{`3-a2eV{aCkyx1Hl$O#k_sLbzMM5H0D_U1K6DHBTCeTJ#z}NinL?marlZ?*t7~3a=I%vSQ$t`udqP&bhW}ED-q@)sKM`#Lm>tAa4^CC$eLn8d}KSioa?2~TU4@N<6F;+vu9>QnUrmrp?OVJD?7-JT*Ea#6&%L$KTSSo?i-IgDwPb0Fg9trr<9C0;dw^N#!zSJ&!Z5;;lMx_`{X|78V9kHPn;(X9yXI@)<DE06X0JDqa(91CFLJ|k;lMKs&)kG9{CGHm>tefg0Bp15E@+JH)B$5U`%dN!`}n$i+s~%#TVF)z0Fl9$FX~Gk(G-(4$B1=Mnny=jcn0trmI<8_!4-`Fgh0*RE7%bW?ON%1kwssJ#XMDk&?Yh{HZEexQZ6vZ45?2iT=zMY9Vux_n<Z)P~qV&&@dCsw{%vo*TZ0dt{|1Cx-}Q`&cyt-W4M|)*BsywM@;3)<m|Yc#yVkKE>dxgex1EMfTqB2A2D>Pv&uMFpmLqJLsGAq#B7bj{Qzvxw2B^I&uvB^7qRhF9E;F~;Q5+YFpY<tA*CfTu@86mllBgNk+ubwSfFilAgBEYL2L{wkF0(Jy3>N?Rsz66D0AGqAvJ_gVJ+&!W17Ehnx<sN<r>~DgNh`Jxg5J~&Q9Qsk(xSPhq{GOs*kPv<`=4=v%%uQ(c(sUgr4RLS{+CZYbxcQTa!~(NFIq{P1ul1=<1A8ANyuZA<Wp*&J52M!<sA9GEzIqUb$5Q_J2du2&*M|Cz~tziQRmE@^^v3H;g1CZJ{*sco=k_Qp837_7-B^JIG*!$v3p_->IiOyC53@s^4&Z(>t#J0AN~7=}LH+po0pj%uzYCWbRT^L82aX%<dPO;~_egfUM$7ENO*UoZ~X9d}#yZDE5vi`D<1qLttFzfwY^_*}${gkbaT+Wl`K<xWS!l8mEz}Jaa13bhm?QE2s7mwFS*a#>rGbW?xiZ5O^4C1%?*AV~nKyMSmGIthGK509KA-O!y$}gD{Lb1SM0SC1}fpC^U34$5Ub+0T#07ypQZQ+SdB$(0A)*K!pza`FbkhSy>|7;e0fv{$d=iHp2k^M~gX@hDTPbAKyDww(#3ZH49%QA~>+-Gfu}V4r>GmfOYHvReLs^c{b#yC*Vbv)%kzXw(<9gk%9y-v(5VtRMnQ@KE)+tZPP{PbN}&Zd_u$l=kLt^XfiJD^mUGLN$Tpp{5;(T7L%<(Gq0ZCB1yIS);O|<;d6w9*^%kywzh?5Huu^MkJ)Vr(_o3Cpqw5R?s-*zB-c}U=+(K*uKPteW)IIxb1;j)o3>?guZ6mn`4cc8x4kJ`V0AQ_wtK8*+ElD=Vh~8k%aO#1z={9PnIcnC48?-zKdnu;j>hvg8M_87?;D}jg@UWr779MO^$KvYEp94~7XxWby-vP|l6X1COaT;dfxq*GFHnp${>O&tAc&MLyTzctYfQ9_Xr0-9eH%8R3owfAAueXj`0#j46qxH0oNcP4&$`G-hEnN-6@)*#$>kJGPML&HNq?;lrye|L23nhB08kG2zy@?mAC*gmCrADCSly$_#T^PxU<;_cgO!$(RH{371pRS_pcM15d_KekH7IA-540Mtcz6uoWeaxyjJMelweY5Iw^^e0CyES^OB1{j_47PuWJWIE)1NC9j|48KiM^zH3s-5#?)=r`K4+w|e|=V>+0wdwk&L=X^wYp4-I{(wo5Hvd$=8zhJcRnqu|w;9)!}YqQ_Cqr=>Yrbfr{G}YodD>H7~#_LMBz}k;*<{a2+Ttw~9oNMg>QUo^Kx~3mpqMw59A8Q8UGB)?o~=)-sH8jjD=ndVDL2A*ARAFmK7Cu}G4G>emg)^tTTAWy8SKw5Kg>VEsJ+0)OP}vyrX#Tc_4mfrjSJp<B{&yv!wIOu3P;5C0her5R12P;WSAQ={8e5_8lI5_m<wfl`vAQ~(>ap8~4y_b-Dr^n9{0>U{$KqjVYCS4EalX2W|f!lZ!qY#H^L4e#HW1=_jTGB1G%0leTN9L!(ULjS3T1Kh7)rrzp&^XdBxmsTgUAmUcqg(q);ytlt<I;*HpZdnhqB(%5{dCfX(AP0J!cC`l661>Fe>c%~in~*DgV8DikhfAsVx0)cJYOLnOE4Ewmyg^=rSN(9nQxY%SHt^sVw}DsG=Wbb3OX>wBtu9QCl%gOc&Ix0q_`B_OoVo446gMPXFk0(!5ZXPkIC8LJGh^M}61n9CUqBxs{-Dyf3Kjyv102leYQ#MqqF5Hh1EAk1SP^U;ffSvLPp|+Ved2I{Mu7%0ia*dC3@1u_es53LCkSRFDV3xL?;yVW9trRtE2=Q0!22H{-IsHhaEega*(@&Q-q<r#k~$V*cNHi8rw{^44e?i2T)W?lL?k>*_Hs=76YdO-;)?Yv)VA~@sp8DdNk>GjafQdS6HP1^QtYFyJF$DVx4VS~Og-H>AYqRm7-f_qKs7czMN}iziEeNPZgk0>i)%<$UAA+&RemLeGIOQ2xBpM)Fm#k+7)+nd+#LfKM&gCg)1o`7h@mD>Nv_(=8kgU2dD>dzd=V$_0wiA8f}78(SqNOVDGL+8N~9??`^vmS-UcW+YmsxQgXlpZ0Evj}=K>(wM#6d0x;=n&HWN_8Ie_4uOt7=Xj9<)HW}ubWil3sqZT*8Llh>N~0KjNf)3*hFKHv?5B_Ieat#`0_ZZZ-wN*Bj*z#kde+6*mdvYPdEpg)LOAj<L?^Fnq5*<YR^8j0gGKjW6KqSku+in$nOO%Ho6P+DxbIUa$?=Ou?zXmAvPo2R3?_B_3iZuw^DhLb|!VHOZDK|<kmL2gt|8qcO&6&1@}0Eg8bcxzwQ(jj{B$?{M<(Mf_>hK^sQU*8ezfk{y{kT=Jc5_Y8f8yr!a3ZR0Cchj6E$Wud(rqk3Dh&lECw?Bk>)3I^+Y?ce#y~b<@$;Scz*?gdA#rg3BCqH5NB(g|pLl}_&#BbSAi<JB<$fBmxsu4L-ph2bS&Mksu2`x=HVaqwd@oPfBuqHj*5hQv!I=jvuU8S5b`?Lt{+Ov_fV9^`@LTs}ZKFIqIB7o*mInZb6M0B9Mq<qVydbG>J07`X81w#!+coVjm3UGVUQ1tOLKxbIK`P-?~0R@OjlGjXA!F-^<by+<8qhb$JW!`~NGpu_!&<Y`ELNN`GHg>5~%SGP;4E(+u7*NAP!;d2{(nw5WIHYrWEK$ZUL+k-&PCF7slsHj4Kom${6#f4~DH18VoKW@ag|v2xZxm1yBb1=A3ii1mF=;qeu@~Vm1!JtKC_#@E<UR=uRCo4)9&v_{u}Gk~V0!6f?jn5tLM+}Gr;Wb1!kfd`1RP}pG)keP5TU{+PKkdU0VCxP1@Jw1o4MtA;~oXiLPBN<2o*F0%<29`FXSQ7?vhjW;Z|8lb=O2x(pay~`ao!c2^)Unj?K$fFNO!sqN*#5hf%8>OJcDP!PQb>MoM5^w1$@WE1$=JA2>X^eG(mE6RkB`$wIOQ5Bx$NB=2C!5sj@3s4dpJP_>XN5{mAgfLrALpj2?B5ucMR4wyTEc4y3YYp06LTGPJP8EC2ucGM6oO)RD)Y(zAz5ZMj^A;$^N<2(gNJAVw<o?$%O2r?zWT&!X~x+tv>;VgJ$BL$}4Ei^4WKNZ2#s>&1NRkclMylxJAU!@YQ8pkt%f?m$V><<L1dVaCL0)JE`7Zp%n1=mI?GjNuxtOlq~VR6T@Yq>{onN&rCK!rTvkY;(n<pqd~@J~8WBV#op0#7joXEU?q>jCcF#~sieElfkiKUoUvqn2npJ`m(LqJS^6X~<wqf|I$1tjkK=&y=vmd|NuaM)Fg<rb-j7cqe5I%TOY+;B<2?#ki#0NeSPNKr@erQ5<K)+Q9hyV*Gbnix&__9oPq|J*gxUmXWP=wuh|C=W`chcBte?93H9WrHlNI01$dODg%K6pQxaqxD3U$ycQi_<UB7-Wu)pn#I6pEEqw4{H9DumvyuaQAlLaQ?k8c#(xK!uyQUP&a54v7cEg37g<ZU|3l8PI|1bfKD*a*|4xiNzM2oo%<9|Lff?gX39qnwicN;kpdt{}ontW9?SC#WH<00i<ny2(RAnFxESfjQUIEj{WaGxR2BE35^UAvS+RuI1HL?cC_e6GNFTz_^vAU$;Fz`W>Zd+`N42sE;v5>kcRIq%#$-3@B9c7F6ys_yjU2cIMr`A$ix)K?Ii%J~BFGotNvKIK?wLnINc16{@55xBtnB*4g4%q(3T#QM+3_B+_P`g<!X0#_4lpbwI4mT+X;xtxQlTqjXU(r-|N+B#f@{n_Pok4YIh4Py9IA-R~15(jtZ<m=tb(gF#e$llupEeoa*6O#6E+h{9V0XRQ{XoAbB3_(CkzK8LRhpVDl0Co3BPhnK$MruoWz`?WKAjc2Z4+#NfbDGyHjNoEQV3k`nBlh$Y)McrN*ikACZB0*QhnF7?i;{n0?(>fuA2f2!`6}RG*Y@A*Ck0%_#T+Uvw>!btySL<=@6xe#<4WTdl|+W<0C?V{DKRdgg{@hZ^VuIxfD%7=PXymA45a@7mkwJvUQOu*W;VH;Aspwy83p$EB@+yx{!rZQAZv^+<1T5Fs(NA0EA^(?n$-CL&W&#i{PZtmP`!zocUW@%0Hwols1`!1;`bvI2VHJrPS+whb7nbmj{d!i3TVY>1NPsb@9l?HL^-cILZLZI47lJCaFv`DwqSE@7QWq#1hnoK9`;7-##Y?uKl$;I_k967#yuWtD=(l27{Li-&C))3+dK-3R{$AX<Z`=sIL2SeJCz^Ep{PFN0alaV0uqw>i{`~-H!9<-=f*U?>;`~J2!&Ijds^N?iK=_nBiAKntDVHhp(KiqYs-Xf!2n2PQX~G8lLkO%HHnw#W5Y^6ABp6ELIbw)ThvI<u0_c0`yc0o@Ivb#PYFCZ5gLlve!)MfWv9%xS7(j)pP%?Z^_6Q7gZ4#drnunF{ma%;UqU0<C%A0@XkAuakbheyVeY_t!H_g!9(wMAlQVals~7oquGbS#CXO6Z)PP0y;k;p|xPE=C8a+492wVI%#pVtZ8&eL|63-`>u0G)_5OCYM(PCqA+7;cJ(gL`AGJLdW^ldpPcK^o-1PgqOxO-a6XRBPrz~e5fzakRyfBqr}AyUKSz|9*CPp#q@-USMsOc)ML)J57>h_L1*fi@05D*VZNTHI?|z&LV+Mm7el2^%BNkpSgHm1VYvY)Mo#a%lIe_KKh&vVoRVN6TI3d5tR+Xg!z0JgL0*V)%>78O?6+_6zaM>xQ0%xl+}iWTDe-9SEM>>@{C6SO=88DM}!VHc1P@ERUG0dtFF%bKt;<)FpO1`sr+L>O60gJzl_?;aD-ScQ6uDkd4KwU`W2<#~^G>?+<i$x4i#{2?gKGY;`!A#?Qt=EOC3$4-}zvkGwKAS~qnn=YxkwV^tA;A7Ezf9>D%r3l`>M`o#ND`?cpI4ohk*#j=P_-SWa(F@#Tv$nkuHW_+PE2d8pPYA|s9jTY&B1mKJf1joLyB`{*K?^XP7pczs+zVr^X$DroBv&?%i0>CKo4%o90x|Akz7b*}mzw(-i#0RG3?W^yv(zcI649&0LB7|8fWOd!hhRN()cqfqxM`NXOuF1jgMV0qpJv3oi?ZPV^MIAvGnt{!_%5q3Bv>k$Fc^Abzo}nCos}EJ6tHA~wCWGd8seU$HBXzz)u<ItE&57tnnMHg~G_MS45c8AyqGt^NS^MhL`hoi6@2kkgju>j(39sraYED7blq8Sat~IxuZ!)>A0<Vt}1t%Y9WGILAYtsotr0f3~V+DK*eL5_-Th`{&`A_LmtK2uRNzM{TX8mdh35|^MVf!+Qy2_NbxGCL5S~}p-lToFQEpc?dx=vSc-#EU-)HW|tB{$=TI=&a5;qOKiR<o*_961`YMm-yt`qWYBhovA76bZkJ!5UzzklVvVR<8bheql8=Hyfoatf#+0BPlL%pqW)e)x}WhI?iSgGEcBEe;qCnw1Pzr7g#kBoD(aWjC)-O`&I~Pv8|?Fvl-Ei<4F#+qhP{kl#9H5-{sZ^uJ7HT;Crwfr6=C48G`~-%1^_#&ToqPp4d`7B=d1hNVi03%qW2S*HU&Qhi5a@2uAN#A%53cod$*pf8wIXmXp3P)X|4japaQ0(lGQ^2*|mh62-RIhmX7E)Q@AH;6-FGXd`!s0czVg9v%QEuje-%##!;X5@96XyUf?I#OG=`II5gz^8if@{-i%yI#CIdu<C8#Cn;x)E7;9S;kpu#@1T?YNWH?Mbf*>mBonmeKlMV}T%*hklVS?fn68}_nl|#PlWt;tijK8fV&Nn<qJ0u-*CWouu#)Mg@cp}aqaIu<^D@UHJ#uY;4Q@9_c;l`uSBOqER;ve{k-tIsb;*=MP(pQ4R44@{OgCx5Q58U~pUi)BE53{iDiP3%C^O~|GQ+HcXx}#SF9pL^t1lJ&?=)#(#_Khnl~8$eVBlV}s`VWM)Y_{6dBU9mBWJKdQes`om39$zX*bRK;fb*xDjZ17WR26dX4&~4a{HEvYLF@$Ow-zYg^G(Jl&|D%QOd*7Qczk0ZhkRiqj7@Jf!Tn%M6D^cvq5hI8jIW8+5(X3I+Qpzi9qx^Iwx&Yoy7cc(uK`i+m3Lx#iL6h1H%=+m#M%#e1CPk;lMPE3XPNaR(R(LvOc8H>Yf8YlWCjCLsc8K(;mk{NExQ5JBme^;6B&GAYZ*!Fn$ew;zaz}6Vl`=LTgfq0<Ug>Y0MsYuCDPxLTQDa8*gd-M;Zd?H^s$&X}g!~)bbPo_C?TG2EPh7$#%n3z5GF_jG&WPxp)ygm~-Oji2>osfU>ywuHlKnD9Zm&urr(tT}79I1sw)_4XXs_3u{B{m>3iLZ4-QH>qg=8)?9Op?U<~&k|r-nL1ek%==}o)z`-!mf!JcpXk4r;ay(L=seBT!nrf2;bec~PJYr<*C-gwnl9)_S<KSC^(`M&rtmCxO#z%<G;H*;US8#=K>CUvNkNp%WIu;wxg!YiR;@xRX#V?-ZLM0MQNM*{pJe(~|5zLV-2Am|i|NJ8ayk`-#2N6b{sKCJ*@*bpDObk4&c)4Cer8lRxG88YTkQ^1^mk_ysh4I$z=|=@ewPYhz5~k+Hg^a-FFxMz&c%XR+hlNKv(H#%dAG~{5SCSoU+J*#=JC1iH6W{3N|I`u`Ay+=x4pL-efy|^nXNKcGw>#jIj!a)-P#NqN%ZzY>b6oDEI(N~lLpTnai8?L>aPyvb8fQ4>J-sQNR0Ol#uCq?*cAN4IefHqr9Cw@QWkufv6XYMaNospurpm-5WO<n8n6b03Fiy#9okzpgfAuZt^DmsZuAqm?a^r6p1<3bSrYegCI%?#PM66YUF8M4pbD6RtGXAI6j60nMj+_Y0(<ggoq3B#3qn2^(jhQiuoH>~Imo-i!SE(#PH0Oo8zLyrdCCdL+m-dL8*I%9HxPL)WyOl4XRhDf4pExhg0hdoU;?y&O&w5O%ojZNHU2vfKjMYmOroCsiYC(GiGN_e%0pbn>jRPHN9R`TAVphT_7)BwK;_6JMM))R0Mmh|}@?YDvG|?t&ToJ8N#gX~eW;_&-5aG*mB+gb?ocJk3^f$I!PRPC_GG-`m3ERF#lXFyMDe^PEhPda`{~}>zTfe#F^R(c8$ZFH_=&pcF<FP*thELle<~nY>sc{Eajun2!?R<8(C6-t56yUz)a*Cr;4;qy#trbo)rr+%ZaKQypJBd1O@O-aFw&PB-fN{b8UlZvQswIxess_O0P7tdFOZT!w5;-IYlZ9Kemf^JulGo&OQ*$Ey{p*)wI7NA+R<XqITM8j+rSI2PMTjYvHBoQ0xg=J0PBBKy7Qv@Zb7$NkTTUw`_a6n-)~_>z_tQ_?uRV~H_@n5mfB|1C3h4AWwCNDyJ{j>fnfW#qw9&0JohB_Uj&MK|qE1!sXqgFrp~sUff&Dp5Kb1Xb^l_e8HI%w|a&BD+3i%tzqVYA-H2;ZEB6DMTffL%wVordfM(?`SaTVS?-(6bd2n24d*2`W8qoVXFJ8yYD|LnIv%7IJo)!u>AJ!Tw!hhhrJ6|8Tr=;gDUatd-&h(ROI(tCl|D!&58#w2kg;14knlik6<BdYQhvhyS3`YL0ssJz|yJw;KGcY^eMU5T%ay15kB@l{s;*+$2<Y+`I5^Nz5HB?w0qJJicrXf!nz{uMv;4rUmK38S;WOBprEl{D1^6cO}Dc%Krv1+MdBk{U1MGRN!kj=Wk_%6ubHh$;Rr?~DJyJs}qv4|mn}A14@t4ktpfR%9CI<Vd9V?rEn0Cy<i-_DjEz3G>x!GfAg6954!}k{L+2WmMSRF9BH$3VsD9-0tT1nke)_!N=Wv*R7&U6d-WHJI}xIWT4l2o9MVOR(F{mQ@;~|Or5QjcTpuD^gQi`;K1%osGC8V-UQv+GE5bZmA+~c#ONeFk11M^LUhaI`*M!49`|b&$c^&JS`JzhC`Z>>wN~-0>Q+xOJ~S97qVoAvO~|0WAXuc6F^WGBPX%<x;>B6Ic=2)31i#=M8NZ;eYy5F`wTAjP!$<X^V~F`DafDOqkN%LmO2Y(`08i_!V$gF_6aH45@$~Z1mrqj$+eLPwJsdn_?iOOXv9LniF6Ml(tI366{vhW;YS(du<5G0cKyry3^mc|pxc!vZasjn5gOksJu3Nw~s<eVA!-&jV%(D1`SgdR};*-CVZ!Rbh6LS7Hn&*c}-dOq&=HK~b+F}$qSPUYQpHEf9+A{@Z9R5zC3RCO|P(;OtDAphG(0Ux|<rkL5v=ehp&s``6s`MN2jp<V{O1Ey#y@rlcM!53}kKuZ~>(u!=O9(Rim4$e1Jmw8}_@iq8y@TF$t~SUQ=ReLDDSILsmy?p0Gn{cwIj@m-6jS=;Jmr{f2jD)I0W!-l+x7JOji9HmTF+zSKat4E=Rr^ly^YBTaBIJt5+O_(ElaMnG=#KhuJ@L{`6z3FFf&xdH=fUVX)wq>?zjsbs=s=A59n>jVQs$GzZUi$`){`8mUN)#Wabt}yLrt(gWuHfLC@pHV9eH(#8Qu>T$ViuUuJU3zE;1nekm;;xOY(O7?^9Km10O_$;ku*X_lxd+DVpUflD-n(W+BQr7M80@dj?f5P)3U&FbxnV;`1-=}2{Y$$gFL8f=R^L1nt#A*8I;3%$Z2BN^UG!JMpuYrLMH>US6X4HRJ3jywJNS}l}l9=KYa_wGWz0fv5Z3rn(5S{bnc!l!ntdKFw;wPY6RMssW>X<S+iDyyTsu8jCinWYw}qw?2((I%GY8sQfrZYj_O6!4cSzo|B#7VP-6|MGJ+pCq&^L@9V{%ZW@4K!^sYmwKqD(u~%IzaQ&}wtx9y=~M!V02)*)OElm1QTdZTH#f%%dU-m^7uXr?_>Lyk8x=&K=c0y1OStA?^D&sZ8ZaFb@%^h}`gqEABZ}IErs)sd0K<@*_$G?@Q=B|lOQSi28R&##dT#wPNytiQQ<wxOCK^vaNPdnl`ge?L|3~Or$K*QsDT!Zku_{)N;fByX?>PrK>syzlW+5JXW?tG6^s;{#wAl?BuEie84m8M(DGN0^mT+wqErWbTB+!jhs>7I#9o(p$>@>R|-Dj5)HGum%UrQ$V>nJ=`3m~d{lLFzu6Y8tw%Do9N0$cZ6nnw@5CbEo}sjimQ@Uz=yHM%G6dmF9yp$9p|F&F{5A(q&~g;FxJ{h>ojLGDPPKbxMuSrLEgTV`Ly2|@fQpd-2e_sYa8FEMkv1uPjixV0kTPV$H%3Y(@-?Bnk@YJ?!PhuwjRrl!&{B$6hq)}!oM%mFwCcaGh}gT%5@L4dkC65cC%*6hb#MSeHITjl1#;N1NjJpQz<OqC3k^WQjz!~_9FyPQ-_fFNQH21nL5e!<IE(vv`;#qoo+eV6D?nYdqJeXwQ>I@17zged?Ig|mf4j&-OQu)XgEW@H?SAK<Olxs$B%2&{uF(`$v*FT!(`6c2d6S~9L6^&01k!++~0Sw@lsAm^!pW>rvgv8ZOBT*8PDN6WTdViUC7-lWk?6T+ug?JPA<ds)zm>469R&MLIrCy%7E2+}3;&6Wt1@j^%mlJ4lKf}O6igdp(nEF+s0OK}-VYwkssC;c~CkA|}k^0~IVsp`kTxkAuek|e@7^r`eMIbrr#>ji6cn-n>;^{?zVQ%M@5jY=Dy<KVwaDB4uQU>rn-U^2}n9NoX8=!WmO$2<H?uppa)9mIjfLX>wx#JP3q3__d<fXnh<fq>-2g8A;#@S5)p=8Ila$Y5jw_+H87=O?g|8z1-JVkak>AGwyCN4;$|A`F7LX$nQd2k>+$u-2q4ZuNHuxWP1ch8Z!-)O@p?bO0zf*ZxsEuWU_y@^UV4ug5SMC-Fc|Ze)9H<;Xh6awot4uK5}cJcr<<V$nq=2fiLzRSzqdAy!{Yt2!YokD}~Njll;xv$uNPBy(`uz4EWA7W3++Nslc(xxq?M##puPsle0LETUqLlr1x8cIi^&$On1<>Ja()_CDVu(fvz*)Z<8OdgcU9qlfbgFH?^~eNd=+a>rVwr^3Fip9v+je=*|`pXY{gz$LAz^WU4HpDd7-np%D0L94pfuiWH%R(CAcTv$Fju)qNg*TFDfmIs@&!LlB^j|`=p0&kAk|7~`5E@U51TM8KhZP`BWs7NnC4kU)+oXGD}y<HpMzRCZQn`$YU64jG1*Se^&EiVi;H_GhDQ2{NdUm~j791@zny+vapOz5Kgk=f{YUsxiE3&)H-f29yI{5CwZXuunAhrL>CYbgURl`#V&I1<u9H%cZ>;Sg-yj3X%kUbn=zyK_nf3p8_ro5@rJ0gPVE@d?6@s4Wt0@Qm_?S}yCU?VPSZwt&!fZc5k~*3*ue1z|zH{h<M!RDV)^;Z1355uI9c?Bwbg4CM^zsONb;iV{ah)4ZrN34lW1Rs_lk?>Qy!)xKn%#d>m&h@`UOpQDHphunD1^<rEkO#*L54NmcT64!G@J;MhfMKwCfxNs_ryQmn+f+Z`-JwY_UO@CcQ;*T1qk*R8vtGcey@vrOrrqV~jp@>~5d&*j{bJhf;!33w=5O(qYf?``ARG@8YM=Lk+NZ>0)z1%rvlG#D@H-H?=gWD<pYey$FvwssC^0gm_LMZ5|f%scZbelr@-bP8Y!=scKK<#t&rP*Tv_)U+LfD%~66FMGVzfH$K5<X0Ts_cazlBR873c;@0!DLMCq$qknfKH!6-oFt=Mk^-MWy?^1<lQimG<yS;vW&O3;NGe)JqSCT298Mko(cRh$U|$vMcN><aHr4fNW%;Qg9BW4>+oj!uP-j9l$SgdC9n_53yB|jq^nzGE3H5~LE__BhasWU3T@9?k_>%&T`B$7RS2IN3^ZX2iF>f8#d^(Jpi4$)sM5L5Tkd-X5w^jGCi~dCx%b03z3$iIkaW_e732MdWTp?ZV%oj|xoT$LBuscAB$|0VaZir5R$6HMe9I!Sg}ep?I#D+f5^V-&)6f&iGhJX{JQSO2W%0t8VC#Q^Ape3<N?boIc7cr)vA$-XoL6G|ka1C4B6k?~Jd}G9ngNR}@*2$OURX(w0n<SE?bQLc;0%GpYbZ%L`TxwXbrTmP8pHdY;6%seUA|;<Y6#m{m~jpc-usZW5n|`=HJsOon_eKKU@8l!rG}FP3@GXos$KnXSK&|9$kiU(K_d61+;!5nSBYG6J=sW;d3qgro9Ce;#vq>1ftJDubY$8~i48s-3UJ|h5;l-~gI(_eK^vvEsbyxnAQk)`K@4RsrtwFhi!b#NypG~EhGTjDJ|#(Qyr`aOS~CUr(FtB`;Hyhq5D=&<U_*SvB-Avt5mdD$p;!=pPA)=ANDAcW2c<X(Ai!6nX%SNKW9R3i2$FUf3JByPK%N>5Y5YzHS^llf4$_+tZex+8y%pgxcWErt2<?n&Th7*iMJNerfmFg=QoUjWXyD8Z4m2q%0W3sH+eF==UaNHeFY~sXYklZ`+Xr&5#B0BUU>{h2Q#wss1Qt7}ma!oHhqM-x|04o=d!R4Qd_Mgk@CJph;hyQm)rEb2!CH)tcs`~ZfZbWG8B5?diLbZ@+B9m$hJ%`475p?4o$h?1Vzj*~(dWBa2XV^^%-Y*JY*=bL=MYuWLAlGCYR^n~a|nN~_^y;iBqo0z7cXo$`DKCMOGkBN4$%^fJ7R`F{h$j=fyfMd6YzdQV6^@QMeulmGGSqX<!LLFfH69#o6KW&>wPP}#4U0loFuCMY)697Y*}o4#96^Qh(Yb<z?VXz*q2{3VYS1PAJBs?be#!xA3ad6u@Uk;DKO->Bg*bH2rjU=^WVdBl8Z=xH2O|#FC!`I3>;OT+Y&DfD0RNgx|roEK<U@%S(tJ<uM6a;IEM*r-%*oNVtXS*bd2Ch5rY`F{EDUZBZ7xUpXK0z1>_Wss=TsKAxA|#Qcm8>WKr!KM&P*+6u|eDL{36SA3E6Ok47FOTT@#;=r+}9C(;4JuX_Z>ww2HXJ;&okuirYo*5R+EF#{Mt+fYdjbF7Amhp(8+c3Aj)nRE+R^RLMSOJJ1(8Vb3b92!TgNb-F9zv!4NIX1X+G~k*75nLRw!`^`>OxBUR6A7#tJeC~^_0uo77`qnw&)`j=rFXP4!sURX$7u*Q-1DMU!a$iCbfCSmB?VJjS!VHS!Y!7{1sjuyk&VH~aOb)DSm$64ZrLMuI74I}oz|a-E)A(eBw*Utv`_P67d<>Hra2UhF6cTzTN6QW4S2IIJ9{tubc_?z&$J{j-CX`0r^&w(aEh+&t^`Y~J_F9H6!nPfGH98lTwdAU*F4H}s{MekHo?XK1R!fK=i;u$kyoA~wBQH02_dYU3Dua}mz&b#LDT%08!Xk8_pjg}yY#OVIaHiDfHcsL$Y_~~x)rF|+TN*ddSbV@0Auqu{M;yOx*}_}q6}_OM=u|5=B7to#pq+ZynWZlMq<OQPI*AIjMTqMa$rrdxzbrba`sKOW@Hm9ah(nZTk}vJs?aLw*|NK*txEsPaMd%JPUBjDitOO>^XX@D32X}s&lS+}fIF#``?7bdTkXTOk>bv6=^8vr#*if@T%B$D<mu6-!VJFRotc(&Lmwxn^bh8rQlB4$P_<-7CF!Hh{;U!n_4A_HkKcn6AfWaNfHXR2?0IB=Yy(>Dd?WX6!~^0Vf0^{H=2f)oYDt7=%m|cAtd3ka012mw{!o$^G@hT3-2sf}%}=6hYXD@n7{R!Z2CLnc5iAyFiZRn!{R;z*)duY;J(V^OyZ(JTyUoL`l(h#+k(j*O9JFsp8&1#ZWddt^Q?b}`)?|-@#C7R4P}NzQ`;x-6q~&1#yxZbcdMZ)0q%ff{dHF;zAj{VSMFhXYI)ex%z$y{9U0AANpxM<*3B3Fv>ywEq{IywRKc+qew7Yji3MNJ=M->G%{Hq^7Vpj@nDYTuE3*vyQF%vNg(kgD$?+N%0PdQZ6g_;5LK09Grko+;<3r{S@TJ@CQ#Vc(K9tbjB`i&HWFPn#-zm9=#{sL4U&6t5Wz5j8+66kV8*hz9>A2sUJ@CY9ml6r`h0@}NaGI+-baqpHW?;hlVFE`Q_v+-I>%T3YAgPP?cJ%XA^i<P)A6u@;G;iE+8o$0Je#-~>y4?y2Fr?7`JC^kM3Lf%vji8Pq{galv(G~&b@eE1)=CT7NUB9_wOl}=k3e*sq=9ssnDV9~**8D69#-6RJEmRa7`I~oJ)=)i6&V21X60|=pn3X+T32bQ(~8<?73V*_UbeJ6=qHTxw*&x83X5uRdM@pK|WovzjdtJ#_SGdXKf8|MV<o1y7v22t$*7%Uh*w*`ah?{Vr-=rXc!M|>#wC{LPoF;wpge6>apcsVMtA&Kcvh9}6D#p)}0ecO6Ge;b+=@HR#`^;9{~j*AnS$3*-4^wMqF{m0D_nT-Af4%HYB@swjMGzG#b<to_B!-v<zXbOy&_kHr!^uPB;MBxl=U4H!>!R$o{rAYdQxNup}HP>(Qpe24S^B`_8dxG{&CU0=4z(K7&+%Jin`gK8fez8~H$@PT-MifG5F4}1s`rViMAkDVjeJkD0qtZZIk#LwmntBK0tU(UYudMyQX_#QlFNM9H@yCR6J-r<atOCtRqr3_qd_^qwQ}05T>*)El1vak3(FmKEeU4@fh)Bq+3q7N%6^zssEM}iVTQTwxNjL781>3LI+D+)@YbcjjRx7^1g&~36bzGEGaBG|&z)N;tfK2BDx4{I4KH=#0p{`b5?#*=a&(^#7OB_a&-&Gl{!>YOOd6Ow=u7wpTam8_*1o098e4b+^kR!lMdu@X~+myHsXcO$UZ<&rj0AOa9M+XM_j)Ovj48lnBFwHm=;>!VwnGH@JD)WwPEqg#^B?D^fx%bfJFhost!`K83NT8|8imQGzoGtfah}j02hptj5;+*I*nqWFl<g&g=A}Bp;`=mq2${`v%gu@|ZG&(5l{hqp?MejL|DDg5ORt=KFOwFyS0%o=*R?oF}(-opQF+r_ldwWHvqCW$rwB*Ftf}zzm8#cC`eR7^M(;;KOb}dEIYY+e?{L#Ylzss;>rjyJ>8qH9me%Cx<4-i(EeMeZtH-egOlci^Sv{Gj#dXkEtb0N`!-0kwnvcP7nTz$A+p|S9C2+}Lv=~w1#t==~KpFKcnDhT;=SnwYV#33JG*=>Me8?3()CWd9V7o5d<)HF(v`mqnN#<fJTfXXwJ_lyqiL_h$L?N=VsQK!r1#ucCOM~lT0*#W!Dx?_6Fum@Uem{B0W4+^=Vz2(#4a2veU{|#>)Z<jKqY$*%(Qtd4vZdoA`dU5ra*rJg!FngdwP#ye_Jq9h$5qc812}k`4Nv{c_?Re~prWga_u=)F@(PEO6*$BF7_p@JB`V7|I4{HPy>kK*r(JU%5*3<UXIyk;)D1n9miDhr8Ro=NdneVgql5rp#{rop#ZJwwvQP9_C(pZ>)>}>#bAB?T(M5fJiX1GXkzKLHvUG#l1Z!R@}hd<0;VedqzDLAigXRFQ_jP`x5@MZ9c0U(K}Y8`5VWs<xveS+ZR<<e53fGxB^WOQK8kcYd_<|?Lk2hjON^e-oeeMd-jsnnT=89l#dI2~)itmDNRNW?S8^0SmpzVjQ{U^K1Jr;<qxS+`%9u+C$0V196a)AmwrP~cr-_(IWeVlAF6!2MI^xsb%1uDT&fz&6+6uOxvr>+%ygA^ntV?~0N9ltrMD`0*lJmsK@+H}Z-m7pokghNzW9(kRWNqSoRvn4hK;+Ns5v4tZv*aBB8@hSZQIKjOBq;TQXJ6Tzn|N3BQ|ZxZU^k5kw6eS>ur)|(;f^`q^j13B=y#%JM)W7xVwec>;({S%?l|H~R)h4I*wimpTr+Hzpl8hGZp#!G8Ah}f%q$Q<FYB<k0t3|o|oZ5k~#tvS3+;QaW|v~2QmsR>3$T&CixH|mivg|OgH^6EStAjX^f_*}jYt5xYcaUAH|!c6a7<lL(vY|7}I(Ad$Zk+7FuTFjxnOQl!04(8$Do@U>f`v}9?AywBCR$3kyVdPKa%I~t7p`oKd9@Fi0BG<vL_0{iXw2|P~x-geqElNRq9U`nef9~rt4rV}TOKPDDnchjF>7{}{5EHWwJ#jc%@G(6Rm_(Eop*JMPyR->4+{yE^4cE5{fUg~l`8J8=Xqu>tKU~hWrE@U$r)O83_fzQ)ZhDsv!aC;U6FBD{UBUn*gK!A6R$^}Wb9M}4JbZE{cA<vftM!~VK#2cQ<w%1H!G|@yEPt^p9+BwA4(Y}NOG6j<v2<JhFRMVydVP@q*UwQpHY@AgCFWbUS!WE_rJ$i&RO;N+EKgGwoav}2$aF+d45>S4Nd*~E_8zHus6M_qw4uY|(hfMI;{tqo^rl|zSEll1Y;gfVqnZI6d4k?d#N&Tp@$zf@bPCzQQA#F$3ZTlk<qUa;9#Cq_MAe^8iP<R=arWHjdSCwvb*hZNM1o)pn6n(=ej=&MZQ~e^_QCW-ia^@`WwJ{Bv^8Rq=CGo`UiV>-W>-##CpB5dhHSsR;BGKwriz%lTIy8Xf^(Ee)or=|^Bj8Gq>jZnJ)@+5Ihj}Jh78$%m_E>8yDr1fG+>_vsQ|OjV(g;q%Q7GF$aTt8M8AJS8aK8^bvZRm*`QnL?`D+AY$rvd79)?bVI{8$x517mQUoY1__F!HMo?zYrjg+~*1yVf9Sea;^wg_m{24A!BDqN%hOV8g7I7et-)<)uQ(G215~H$at!`D@QJ)InirO@NP`TcxC2+geQ}{@Sl4yyVb7Uqir>A*67~}RS9_yzf>TvccB=!XsZ4M(!^<%zJ@F9mcM-UhlJE%Ur23N|Y*4M%`7e^e$$k@|t?*<WYrcJlJ$zpftZ(bn-#;voScC4nY2J!e9Tp&7NZ;I|@xr-Zn`m+NaFmcn8`dSc5!}tfqe^zexi0h6qmo*X4I4@!(d$7HfeF>@%R@pyA1q~NBx_m}4wolc!iQLAl(N=kqC7(I2PM%{bTVQokN{1S%x-sJ<8=*wt@OU`A@_12Q9uF;q&EpE=Xy`;8EG=15WstE|mqy8x74M{a^-prSF-se{Gah3UUt$(7Cim{352-u+3{AzXd2M3ZN!lX$QfnH?$xZ8NC$rNjUf95Hj>n@MzBu`3bHw8{r-e;E@Z>kL)}%oLmD-aG^jPJVA43!cdGT}Cg0K^GbUMUg^vAnPKMP*Wy_5mkBzw&8p2T1)X1LLFTt}NW>(lo)Cw~nzUq6~7$1sufVwn~jmg=YIWP-eSO7quK`yoK$0MeG5y;|8S%-M@HYgEl%HXj$`n{LeB_E^(fuyqQSTeU<i?}-!Fj^QISM(U&K3Vcfc%@+`88MDj>xi3x_9GCxBkdQvEosb;fu9@#IB<Kg5@wy<EQ}YPHOD%Rmc&q()``;(pk*=!7@?qPB6K2&;T07TWuo>9Z1Cw+sR&an;w@t&ljRO)^U7W8-U+6l68#682qQMm(D}q5_hEZ)Y<X`OvT7DUtHWhQ5mKVS8xg&sHbqOr&|C^y<P^$oVEEuUGV=mm#g4ck-TWPjz1t8j}vr(O9Jjp~TE&#^&#;(0JwYxUw?7sb0E|`?`Bz@6RA_M4jw}RF<gI&lg8o{&e<Tq!)g28+HCbo7fTru=5wKBMEIWblWPCdX(MjZI}#x;!st^cWu`L1U%sTdhY2dy|`>`dno=>R}O&3Ql~{%?x<Hz6@qJ?<Ie-GC+c0+mTR&jO|}y6uUXrC2Q`Svc<FgkZr0`lYCn{?ZO(J+B48o;`yXZ02il&O4Vb!QCsbsbG@D2;A4zg^DdC${>mq$mA8{RR{vTEri(CCYJ&k=u*lqE6kOUB|lR%FSm0UMTc3C58kKOL7LBT3)Y4{?o{qBKY71!eYPs4;g%d?XetD=QnuP8SuOO*nP)7(0SjQXHL|<vQ&b31{(<dQDZ+lh626j|X8PHT0bTv<Y`nL$nMmj5PyKs93s&}iWQ<Pls*RXl?^*G-cZn4?GJb#`qK6X~@L=Vt<sZi6^36MY6$VRrZ~3ERpa)Q%Kw8Ay1`SK1NmO95_ws|uMz3p)F)vYuDSk7fTSbh^KOp3KBGQl>QEcSpZNQoqvDYiFgEK#Y2o_>ufOSjrnxdUp)C$~{WpJXoN8ybybRt@>H|d#3lLMFAR6?6|YZU>vti%DGk-9QPl1~Uq2<3Si;T-5dEca5ye2cjk7y<m!&&ttca#t1)=UW-lCF7P;byI#qd02pS@PibFawhu4;0b#)So-{?$I!4fCA^eI$6{b0IJunSq&6U%q#I0HP=k|E7VDctYg@*(_m`_eYS?PsTf$cdwWW>+-yE-mQl*gj6I*}dYr(K7{vB&#Me{dD-@x;DNlL^Ji$C6Ojmxf{WOorYXjRbl!^5*udINp!y$}L#BakDlo&6FZo3*KfXMIA6Rm0O3hHk3bqp1)Q{E~CI+PWE<P0)bc`<RZ{0||d7;bn^zGY)$EZHa;a#ezU~?^fz^KYW)?y!6v@o7hP39jUlV4z!d29Qa9RhQ%H~@8SJ>O|wSH{1~L9U3#e`nu!gm66)(Jv3MzaDyqWqRrb9o@p~8gy=ikfGX7dckqMN{ViveZ#t9nSIZ~^xJAFQgW^mODkN2m0N0wO%Poa9HIQ~Ht`)UY9HmPz7D}tV$n5fCLmWy1-H>2g_K&Rc*syQ9^x_%M-1}a<0cI>7a-_HPNF*U`iNQ-Q>V{kA;3Jld;4NzW@^h$F%&gSG}Fp`JwQ_qF)TVTbqihE7#6(!^2Bp|_2MUwzLScY!It3l_UpU`u5bY7jV!kzn3p>Mg2Lb*4r)xGugY)@-<@FI@DGZ|h(bXMJtN=<@rW1|gyg{q9<)+@F<+)CN8B1*NpE9hp#CK8S3**73T%J#+l%B@`BxsJ4flTf{$>7G=XX6Cor8qJ;n0B<3n^al3u!8mBkjBPk5{S;+1M%>X;-hp{K_d#fpKV?*>2d;b=s*yp*4typW^z(*9$CO?}`Vi;a2!bpnAt?mV*O3PqcuW;R21*XXFUsV37=c5kNUG|_tYsfs7NHs0UEx*yJhWj1){AQ>&se$0iKD2T4NtmRfjA!f^@aDG8;SIy*9y7!s@d>QM9CeA2}MWl=bONFgsU6CfLtw=9w<A~A~L$czyT~GdfF$V2r?@UK8#%Rn_=$nCtwcuw<7MLt*JyokosPYgasw{3Km!_7)<eZTSU24?U15%#}2Vy#MYov4et<*1Bv7x3ctey$`^6mnkOfZ5MA12sO5qMCCDc5;=PNsrT3M3(e-W6=E%3!1DU@NQk1iFm!EazM!*ALsE9vKmMSU_Lws5FXTYQ|hFCI+?!epe3NgG8TNUjpU{|oSf?FUWxYG}718iKwk01`*y3jakoEcQiO#|TA?)<AR#D8Op<pbg538+Q9Z!neu_&giDhSa6vFgLdGzhl<ZP$o%;4BlAOv?_DqbcT?t=^p^>r>0JOeQ*CgKN>^17pbgZ3x}9Ixs~n**hI1EQ6<+(W~$|~DqD+bsuc7p%|-FWgQ~zI0$|P$W{NoYL}D?6>3bPQ?feQyJ%d{><~SCQPB~J6XgiQcz2Fgxc_F3r@+JHG->xRmVzsT-QWV=0&87=|S-HlBy?940qU{QJL7v-J5X*-Ei>Bp73^DK2pfz|;(O6`3>68{{bYnO*C`ZNS(E^T%3cVp;zfvG$4ca7FExb)3X~Y0b{U6i#7!u1v?HQxYMjEmaaZew!q7v}-D;Ssx!%r$_W`2x3&;`Kwi*J=3$%qpf^W(Ag%!Xh=K&%5&R6bcBC-JUBZhah?&ElIBH<wjLZ!fj{vI9LQ4K;s`erw0phB<JFVlyjPqw9;tKS~GCw=ELC<u~ysZD~mA5pD5@rrpZFH_v)(?&(J%ff$yTa<nK0YcN&z7O-&8jEm%=VdREn63x&PQo3F;`#21|$PS~`>#7P{0%}syOrafs`W`hLvq7g9qbaiOPE-rDWm+VrfRq~u&VcN^A|b96V6M^_S^3{MC$=V7C2TR=azH3ZnVo)-P02!usVxUtnQIIRYWBN#NXIxNP!KI|1lVj7R-VJB7SVZDCia@44}yM_bMjTTv>kCR)}A{7hy&eeSb9KdEE7N7MbVeVz1|UZm>ecxau6!&IT(`>evEQ)xYK6>cyKbMTdUo!zpD{AgKIqbcBpv3>%0@PC0M-8e++#96KBLDR9DNwwtw@g?p{*-w<NEA8+Rszf7kznZWr_OvTN3Jsyz9?@K;*CP)B|0xnMZQ+1&hSHMzQuz88v~5qlwASdHat|A*s8{%}IaVL*(dJR-Oj0<X{)L@@p-%(JrF$1+Kl?KgDJyo&F(Gb`}nA^wR6I4eZ0Wc?7|*a)fU5D4u9s{=!btY_{B;)FId61BUb^87Mn979AAbWTV<D-^L9U91+tf(s^`vBvz3aF0(fhkhfagNzyIf@dHtDwNkto;as4`YDOni__92N40@jw%n#Nl5R-z94130>5-KyA#EfegWD!4Q)}0zV=o&T@q2BGDTQaH5|nV9A`bGQN%I}hzT}le-$T@X<s7ABKpihlD;2spKUXrB=fA4Y+|Gq6Je~pbE2TX9tED`SL({w#kUUOIo_Lroc5ISqE_2-3ZpC@QYc2lyq@8u$zg8a!*HnT#JFo?*?bs;l6jy!^fv)QirCeg{%i$yAl)6_%kU~Y~PEpR585gKSm$kSwz_0MSWJPdgOnR1wkepFsqps&6F20eL;Y%;c6h#bTTEqN`kCIN~_xWuVzJ7U<irJV>cD$)wKD_KBq*@HX>$IuyyJUufp9&>Lr!sATXDl_8JliF|@lZsPwH|gU(<=iHY&>NHf<8>!18FQ`U@5*8cM09r#TZ^rv3To?MSX+^{=kG+7+sg(2v}&qZC^`APiAg+i`8Vx^C5Uh_AZOJqTP18qs+R}^5OFc%7U#rp7^`l1xwzsgrqyj{%&6HDXh~wxzcrl0j`oUMMPc$_A+x~F(WeTOTn1dq&<5m1}bNJ@E;>+wviITp1`azL{gWY_&B<V-6G}cS%k=5xyR|I-Qo_U40}wBI)dFz^={qVkSa4^i$ofdfV=k55sPOSK&WOA)6a+^zP;0$-09B6T^_1J`K_&8-4quwRHN6NACpUzU%<d@X=j)5h)g(<Gg_!SE(@9m{x;cL6j_F6Y{iSPxgnYF{L6<NbX<K1M575rkmrVmPqfKRA?j}sJk@H|%_=DUVS`(kRXNhaO72A4A%wO{+SrIK@^aPvpXQj=4idF<^!qiIO-FtC{0i-jKJu&5XA6%>KxP|{m#Os3e*^amWauD%Fsd6vXr;DCGT2^;iN<gf>gTBBB!GFhN4}*P#uZ#3CL-vPryv%!p1*Sp0!5PnQf-Z7phK*Q+0#Vsq5zPJVJ?e%BXCwDN~-*a=j31+grMuoP*sW~I~<y6xFaU<>U$LG8%iCij?gR+KF32bwf32<4DOM5t{$A*IAzj~CZJL%S!ZCZS%QtBmHUg2t2PFxcxAU*a~PU}l2Z=_8PlBDLg)IXdkjaG%nyuE$_O*SGZ*}eb^*P_@887_aN?(aghp1~IWReXsFF=9*mT9DVL}SP2#0hr1d#bZ9#?b8!mH|iN8`JnN)HT7cd7VGoR^^-N#({fGRh~odc%s&u7#Kji1B66@TK87#RJKXiKqf0fh)q^T%}4ovjZdt+JO;y>Vc4D%q=pBYwS=nuLH!1K~Lic8F_r&OiO+Keuz33oL@VZjDJp75QL>>H<4`%U<2Vye_%PrCZYWaU53wh)&K$hih^CWlzcw12eK7U<7s6`$9xVF^>dwEr7Bot!Mk};)N9@=uirv($2icN?Z|-<c?(m8`LP?0|E-AQeX&7&LA(A!II#W{q1jS}>u=$nfZ`t9OW$9DIfYSae!$U%Vm3(1bBXfl7J--*UCX=O=^oZ5IzC@*=twMv${!$H7{dOGf)%e1NP!PUpZ?JHVkxQyl1%vIQ+2!Iq$||n&G}ZCIs)65k@h{*;V9NBZeF|-#v7<BNmvphW>>+X{Sd$)SUKtHimNd*c+jAssf$<~=Z{rqdvfbe(ea?vpy!DBp>bwBUyI-i^uG>v$^iv^y?>-gjSFcBX@j5H<DRl#yz$sfOwY#5l|3!IYScoBl30(tk5qopP;_c}4QP&!vWYc)hJu<7g-BE+^NF(x-?YInAyPFC(6zteS(6rfizVwEMDTEl`U^^&+M(898yx5eu$^%HdqxpyRrV&|uKLGW)1oW<6r+XBw#__an;tQ$ID9GwwF5*kd^kxqU@h%?bx^T0zC(_tLCA}oOVcLjB4E;<ERT=2%%JMg4|G^)OhSOV&`k(g_nl(o$`H8QL3c;Nac8>t;HgkwH6vy2En_qmi{fX!XGmwlRF#EHC>>HO(0fCx#}|Vm<SOYsL;00>s2$iiA@N6%qKNYrzxF;AK_7!g?~kw)o5gxuHI?f-4OR%gG*1JWI^VeZRq^Cv^JbnQibIHID{W8C-9Fi1Lh;Srx*e}PJSnZno?fOTrgh2J9=<G@3#k^{&%PMvGJGuf8cG0?>+~X(NO@odQ+ya=8p+PQz_BP8&GgZOpZg1a9k%m6i8*K;d(kUg%o8)_o{9BH>q3?EpO<1vS6|nqn8}0iJ6VG<<OGb>2+;p!tq_~HLXK!id)*K-Uo}y*FrW&OSrAs6|GF7S&YQiLs!io4NrFXE^*Yu;))l+vQ!on#DT92hhuW{MfiCU)=sI^2rWlurpC*bbG3WFy&fpBZooLo5#rv@)f<r2#oR&#00b98piZ}10H?o839xyd@81c}XqSkK)R{_UiU4UwZ-UAkTNWCi4h|n351%`>dlszoXzU_Pm^PJh@3B}(%uE);}3AITU+#UBlcoTe>g(BnGC^8~LjJ8CYu*aN_R4_rA8Letgmozt!k$p9|X5Kmd?N}hy>u}vMFpTNlPN{5w#)i&6=}SwJg>-Jiw4^eQM1#<2NN%Gb4S@L>E@e@xw_Du`yjlFWm;sp0eLt{fG=ePNwLV0IREr08L}h<0_CgAUsUh6j0q6D=Gt2piI?l123A4&i**@=!u*B_VdM&+Hc+7$zbx;hm0;?H-Zka<Mjco&+yB$5I^-#t5e=l%`vy^M;{i9Vdu%VDA00a*J^ZpGsOEx*8MhRT!w{UiUnCW5+&+p>t_<W^DdR$ZOjFak`1%dcjuei)%7@jT*Md1l%(tWAKRMll3dTg}T&lk#l0(@^|%m;&X;4LI%V>)@RTuDw5?tvGNx7x?(2QTI~#!4!t3;_w(?h?UsC8vl=%{0CBUp$K*$I!w7s&Gzplf?=4SgBR<s?<WeyL{%LY2{iBlgRwC6%-fa&%Y8+LW?}pvkw_nPxe7m+eaMr9tcVLfQ4o-GZUs(g^R0_vqr*m83Dw+Uh%;=cm9pR^h)Pp=VXoX{2zcAfvfvy!poWYz(iD`=DI=wyfS@B3S9snhf2I#N5i+qM_hGtcjg3B`5VITrHvzF-=@I8mzTB%u}IMX7gJG>04*M2JT6O_ZmM`DSLVDZ5h+BMBZ47|b&v95wT$#A?WQ{f>Bz|TXVel(`q?ZKWoK6KWnxoD#ckr@XruV$Hw`5^apKp(wcVDL>k&E0qntzU&T?Z+I@`!(&ANT@q|jkZsz&hQO2xYAL55&ZvI~vIgwPNUgke0a@!Mf6*WrvsJ$&V$F)H3&s;_<8z45?&$oL1P#B>u)X6R%)YZncRgWL1>xXe7eMTJsn5amh*x_diFtHo}Ou>++`oR&kEfqAb&&B1w3WajP>;zB|+RKtwF`gw3Gh>in2SUQgbp&xsk4Wz)3ESWweje*2IJg1Z30xx-z_}Ixm_@=_2!E;Im$};ewDrsYjnMOE-lhF=wE>;a!rUb+};=gCIBpPQhu;GS2-tnXur}!R@CVuQ`OwShZvNyI+Jp>MG-u2K1&P@_)RtWg=@n;ZsUdrH;du9^NElxKomKCbyxok%cYvAEuSz3_kWODXc<73vQz@tpZ2kAg`1eJg_o^P1%1;JuQ*O#3`jdmQ!N{p|U<-Y5#VH}0wROJdR+cRNu>?%@^o2e}mc*|<*DiqO%l^t`rSOK|V`|-2iGO6_mc$6gzo;8vUfPqFTh!4hjVD{3uMpXN1v1^kLzT|(j@bG-bb`tp>R<=VElRMx9hOhos&ucT6xgJv0TvieSJ@uC}Fl2$x4w!YH)nJ9>0*GG|zdI)&^Z-rZ!j}-75+(rPeaFcQH<fAFV$BPod2OgZ>Teo1)?lk)PREsg7}&V}oQ!I;Vb2At>`)GwL#A1VE<Q#>m`VqQ>NeG_X=`S|KsI$S2dQJZJTaP0_?F@LslrxM;3?gq&s?9I$O1tIxf2=bTZGsqFGRmFjBq5_BP`MqiLe2x53sUlph6A)@!%nVn0*sIXsos`49b<kAPj@jTZ26UQ4@KyY>AGo<ZCRW{ymfH_S&?-q+D24chKpcQQ_JMCz_P}EUQmH&DcI1I!mt{W)Z8;b6V=MiqRbyEVxc>Csk~-D+b*_>xzkdj?Z$%06KAC0mZCuOGktQ=&b8BivUe4fCnIP&u66r0S{N%VAbH<gG>}<m5+C4!v&pWVFy$jVWZDrF<Vun!Lu3me~-@310q1W)PH-~K+Jh&=)fe1xuNTfKFRw(`RE;*<Rx<ZA<*JRe)+g1=pgQrqoxy6o%V?x?u5gdxANJy-t9YzrL7HES0ac!KQjbmY1n~S%^-SF8$@ou(2mbBhhHR6)}s&S8T4fH_`(;<Dz)wr5tn~9l0;8~cSOR7I9E!TYerm6i9(Gic7f9q^+(e(|82bY%<fZBV(S1q8qkA&&tn{dO3<Rc5iNNf=6sVkwr(ZdI9cY<*_a(MW+Fbfxjp<NIC7;A>i!5YfepCtMBO);Fy5bwih#?ccelqepE89?MFpHTJ~$15M}M&E(xhqnCe1ibplW+Kq8__6+@Kf2eO)OWH9g{c4f!j6?6KS&zKNeX<VD2KLppfRfkCKNaitUiFZibC;3G>4WCg)izS+587nQW^=EDrc-Si)<AdC>#2QbHpwUj8rWrhQK`Vd^wKM@J0j8w6kF6_5hnj8itw41k!xq5}adlmouG0GmeLqEHrIj9vuO7(LCu46U99A#d1%-->v4#cL2uL91?8~`Z8tOo!ggr*Ka4i9YA=H3SV7KkT|THvEYA=V`TF)eL~#f?9@$y8;(shLg{tDxydA*7P_r%kYwPax-p-A1}ygAzj;Z3@tQ^#qM(sVuwpBT=VMwJaw0T#$7)l>}vjs3T@-RUOcv3(XK(fx8SY9Yn0vA!cXV#WO~5FhW5-52r8p9fwIyLtRZWn-0U0ch@S^Gw6xekRVF5I0jj*g<S>mgxzLXB8e#S@vnlN{F^Vktxu|L@XBMJAA`ULN9em?y*i=8&c5b_GAi2wtCb-^%oNFrAm)R`cI>VFy3M`T4lgGRRK%$rx?*aYbR^^}ox58%ck1GzJ$3FJZx~juhN|2vpr~~d@w58()I>2h5&!XlmIqCWak)@@nyhwBvkYy!e-<KQz=r=^hyHVc7!wi3WX8A1`h5wUj3c!P5{M-5MzOpm<b0@zi!dkU6t;zy3o>C~Rv?N7h#645hznvG{J!s2(c0NUP!(2aW`Y|fM4i<Xsb-7)BwKQOaSP3$QNjxeu&N+%Nf~_pn%r*?heXnrQ&?dGLavZBRM%NO?z8HH#g75#A}TeR)D$%SG<Q6v<VF|Dp^V$N5yK;>wkEQiOEMbVBUI>FG$AH*YBNhgM9u<MzVi_6TGtqGgP=#@TIkE<m1yJ}uqdO4rc}tmz{m_xu+?ch62~|dmE!=ZZ=fS-?uOA1#tS#f3jH)1P}YF$Liv`7fge~#L?v^Xj*+N5tdiok{F(32F*unvoOpFW46K1*xTQjj(sMrWExPauupZ=x$qFEh1{hz_WHL)z$^jq>r!V^n?XH@nQ?3MKyb?hz5aqkgSMQd}os;n-i-WsNS))p~a@e*$AdV&_DX43IP%VMys#y4_E8WBAD4=i#zu~~pFM_QFtbKs{rZGW$;`-~*-_Vq<Svm=fqb%s=eDVtxzB;%f$4e4j(c5HzP?gnF2NY#e+7T7g#2m2S(+j8+hmNXq*Egk7HN-VCRRCPe%4WK#?8;eZfLc7@E83XX&^PD!ciTxv_UY>0Ls-2)b_nAN{#O0E*u5w>F^ZEkL>vNmBG~1e;dK~^oUi^nb4IStL`3R=GM)bprQ#N4d$2KMkPVY6TrJ$xroiW3*w0a5gz5w!A3HAvu`9bnVC@=|K6%y(-GW)5T5!YcK%r%mQ)=4(@N0U|KO6STw~V3dxU;Ew$;^Q~);b}C#SHlJ6aO-N<8<%w{d&Dz&hIDPq5`M0S8b&zQw9iRjaqZdPSp$`ZTXGho_o-;_Izoeu{oq;o;NKRfGJ$GEF}-PV(Wq#`M?N+V;V>kumaQe#cnsTFYUE8n3W7G|8#Q$2nfQ`Wy`6ej6BhT1moAhATWS>z2)+^+;CFVN$oB6#j4ylt|a}Ngf<=F<HY=7mkBJmLe@0fLQ)OJw5;T6$-GdeAE`g8#-BO%&uDcd!Ne<R^S`3V+Md)sd|1Kn#M#C&og7bjPcxo&KXC?Gu!GGm@@&0uHJnxAfB?O~DPRwOub8|SLBPgOW63kosXLd`jvQF<pHs#uJJ?OtKa~(qWXxu)knaG)>K>p*GBLYNAI}gkBP*1(3G1gGJ)&4oF_S)Nrr9_V^u#8`op)l70B=F2<MQ-$baFqI)iDS0f3fMdi41};_n$Rt6n+)|HGTg?PaHAdY>_P8xgF-O((YW<sPePCHdW)`lmnxDGz`v$&uoM9um*Z3hnfx{Gpf4AKf`j*zq`M<oJcqtdmI|!u3(Y)b-L42j;=?RRJC>Hky9$p<o3wAHoAp^gO--<HVGtg#5XsQV25kA>Kx9Kv*VLqYMw>@3=A&8!+5(yIgsmg4c@}jlXztxMog{k6s7HWAMTcXM~T9KsL4107nZ-Vjmw-y59l`o^8Bs$NHHttfz%Rfe<vsdG3Za7a9u@UK~@cI`tWcz2NEQzAkT0>(h&~2v5K~LEwd=$!U;W4oDH>@>pt=WmRTmmjhKy5V*JniZ^SG%(bbP9n(^{yR4tqvuLMR2PnQ&4|I18!pP$*WfU%%6px%xsz4#pfGXhJcczS@%G-+;FPztozK0k^FQ?M1_Z*?cjBgXg?A)+vWGw2XhM*(|ch!QRVCjl)1Fi1*9P<-IJoqAB0@x%DS1CSB}PEe{n@J9tToQ4M@)OaC>A9TK+RRyq-6(A`%EMAm`qtnkrVo9M&ac75?>~=SKx6;Z54@#^&+{&|89_)G?DP+!+x7j|`PQB0Ht-cqR^08O?;rni9ip#UVdr~M$Qbbm+mCHjZABOkp^KM}teF-*nrFL&1Oy|zU6eaWJNMErvX`b)PlqWl%AO7&x`kBu$cKS`Mff`<dX1_>^ozh!>l}C-EwA8qEJhEi!VDA$5IlJ6M4k=zz`O3>_TYb21-KJo5li*f434&7Od)!y=j7+?(AGtw7+v?t*gB#p10qw1Yv(e})@yvCFp@R?Ez9nU*;J^kFK=`k(RI=4-WlRY)Q~0f1ikTw%OxYHhGTOj_69OZg6DJJV%rGSb00hBFxBE$LFBdCeQuAc4hyCreN2_<T07h((9eni<kL%%OZpHa))fDVdTz4mDskz@)+GRsiKyq@;_}w#>GY5j-b^cCUTm3yUtyTvP{)Wt*e!Us9Tb5XX?jMNoz%keXo4Yen8#O-^#p1r8q{jw<KqzYIeGL0V)MxS{ajdp!W7Ct{oiA%dC6ws(otJa7hU1|<{@TnxIFcN+Vz)27Zob4eb3O2NPV@TjWBc>z6(z?~+}$dAw)t{c;e{2tL~mspOit7cCCW2RoYhzV-zWW(DcW_ZPpF7}gg#+P3QX=<NkBpTboQPkC!*L%A%<ETliN?gQFcDB)d%_wBD~NZ*3)#9e#Kk@ZiEw}F(5=+kE3@0Aui=*yLbgT<vJ=4?67N#^q_x3>m~2aHk&0gGgZu$IFdo(!QJU?jtC1D_XG+9PMknsq-2+%NWg#;^zjDKyhf*AJ08QzK7l|1(;~ME>`^+GdRmFM<jHMnm9%r(=}M{8RHT)*QFFxr*GjOBL}`~~=5loou>7o>OL_WuJkt|_=SMLssXlX)$lQIN$&jE#zG?*lNC7PvMnE=hxYs#>WZbx5BSz~BDYNG|kjz54`cCXgqKO*AP`In%G}1{q)Lz!T70+(PJTrn~1c6PK?eK~|DhGdJ`U64HXJ=Tp^xChWlZ;J3u+!c3>Roo40`hQz<g0^CP}Z3sP$+vk+loJX*ZTEny%t|xy;6EB_UQlBn0hs1T3zGY-Fqvxb!BS|AVI(c=OdlZcM>Ua`BRcwv!tZ{mh)c>f2P0Hx>?J1JDa~=TQ9YDcJ(=J@qDqfK)+dMd3HAzwH~e2`e*GTYEA3KHgkBh+oo~unj^=Sdydr{ajZGoo@Q!uSEp+$^|dEUtM<qDx}Nyw)ih&^p8?Eq`MTYiEeoWHMCzSXW6fn0C_G+&_v-0mth-mlqIqqx$j+wkX3u(s$l@z0@tNR7YL$~6r|nJK+g-Sde_!<%DWuZs*tvHKG*foUJGO789Mvutxk;C^rU!GnbWEOHHH<8=skI%aaKtX1v0H&93(Qq$hc+6CJ|oNj^-A(-7>1%fq!c=~h$4tn@f?jZx=*Fg<LI{X@Z*<lk=iyff9bdzr&42PyXd@Rjy9}Bc)6vb0RVsmgFpZn7?20#@n}FA4oTbk0p}OgHH$bG&8BVy{tH&4>IC7X+@<Congegm#RtU8e}M#8Ie5B9R|OcM4Q8Y#icG6SPqinwN_0<E6MfXA+cSN%G3JC>)f}yOviW$~;{A-~(3y+05}gRoI-Q^vbtmHTX|3M4H^ne(VBdLzjyq{|w36CHkQuz)bSO}x3tq5f<;{<;J38Z6=*ceuaje52ovVw~0z_6F=-Zn8<U7ky#(>p&xm>ADcxU!NIO3>iQ1+K&U@b2oRPq|~-?6hCGHqG|`EnRM>g-{t1u_UijnoGJ^>!QvBg+2P#MT=gJW&c;Pe{reZr)@P1f~QP&!J9}N%=NKsn+=HXTlgaf#x!#!%iV8c>F$MkNfg~ycT&_q1X8i&PCZPiD`nvLIh<W{vT&TixbjU$d#Ur+<*5GQIXX7z(nWS$iNeB=mUh_A(}kSU<gH^o<>``z5QUuue<dKBdp#)GCiQ0Jk=487*U!>^0{%3d5qprZ%MHBi*=MJ>D4TkRdmF{-WUa+LHp_5=bkx|=sfpeN2+^@Nbee84(%dFDHQ}_-D6`WL4|!<V#gJs1tdzMB`DL|sN!rr)&Ya#X5N(k>SFZp6m)@>OZ4h|u_5_C3HWlXo!*aJ%G>1Wml>*2I^rb~#nbjigWc1IbVOkRpXwK&c2kM;E+s1dCDCCF&Sgml?<l5OqT`cEG#2;F28p-{lil*P_(PpwkyHQMvc|JIaDdBmBDWT@wa7gB^m!)}>yO>R9q>%=Sm)P{kDQzwyqgWsxSd}8v`$AObn6JCx9Y*QG_(^Br&rpCzUKlglF^XU4Dw|LQ(r)%Q(eQpY%!Sc(Rmx;E$FT6EO+<SR-(O-xw3=ak7Fz8jc?L`_M=t4$Ud)RuGFRB28xfm<DcW0;|uqq1;&9Mqdn3ZRx!qvoJMX^`^`=~rh#?2vs$m-4|be~`l>L02Z~!n+pFbmjf$=AIX(03`rh<J%S!L$O#*ddOn1b0;P~nB;(Djx`F_`zNCd^3ke2HJZCWgX-7#os4j*5jIkS0YO8Gse4DS75atjE~XtOMOb_sLtP@u?gT@dQPR#}2|qoF0u;xE3s7@9jKV<%x6wL98Uj6Rj(U|=9g=NvY3=|+S^Cs3k9$>)vd0QP~+e<6(K;&|?5{ep+Xkia|D>^hLh8nfYk-kDPl(NSeV8;Zp_r({{P^tS{`D6O%bL$P2e2x-I(fMlx;i%hw6|3OEk1==v08ujfs;C{f!tJ9u}D|SBje<I=~Y&`N+3%Lo9K~Mb3#G9qt|FF+V;Eu|7b2qo7egXg;F#Rdu@W+_);bsRw)^y(oy;5qfW{zFY1#7NQ{gAwOKeZ8!>IjT;KW=<2tSY2seK4a2KC&=I6IdeJ@%F+z8ekiUglI|7=szKKAuCXSd{NKLz3G3X3{%IAv?JWwv=%I2!pNI^TCj{CMm;CEu*waOw{XI&!jSIg@XAsV4<ei}yBE1>9L;(gZ~iQ^;Dz7UD5HPY7u8~b*wb>v4v%NuE!w7FRPb4}>fg4b%~%Fgz|#`^%x0h2&U8O)Ct?evN}gnsiXDxF`R*`Tjf+?Mg>M%&8Dm)<YHh2s^~Lj&A*Hs1_a<K8R1a37?iElg7gh}9p)9lrn|H1Hh*K^L<%&X1*TQ_0X$Gv+g)$7{J~Ehoa$K+%4LCl)C4ggG3p+YEI8iq<CI4>4ieZzY#r0^vB+nrsUpX?`eOvVmyF)2MQqR~14MnRKHI8*})DH}m(UR!)BC(&}3(HNfop)2KuUN8EQ+rdpS~0D`_A|8CS1h3LQj_hJa_`&LJry(TDLC*Wm{_ww^HW1Yw|loAu5UD#$_{WDw{OpHYsEg9KK_y9E{{ihzN~`81ml+-b$`PH9D>yLQp$&aNHP`>TYMZz2)4_o@W=Ze{>+dP))=)}1dtse0R)1@cuvY!M}PMTzgZmYFv}bwnM%?sd5V7#D`<#8Po)K}{{^3pB5tDfr$T)MiVWkQzc4vbR{^ic<ZIqtN2<~?&wwCPtZJO;y|}!U!j{5r2(2yF9zq{A|Ag#WhCc{N8t%(f##Rt<ylScO!-h6el2HpVhofg`!~$c(;L7Sv)MC-ILRk#m**uBVmZ0Cql%I>#?`Xw%GQDlaQNUijn&1}y<m10{oEHQt9v(^ZIZ|BurJl^_*L#I~OI*OhoDJmLVoNefz}=O*GXkDA5^%GLcY94QEdfsq{fST}pt11%9Bn1SRl6d+!p^{y3|CK*)`_d=-gXebk{YV58;1LR)8TMUl_O<SC0R8+n>BtK1yix4;gv$dsMj$MP)(=NblEf37Mf{IR>IG*k93#P^en^QnTnQ(bQLTMi1k5+R-y3#KWkpfXLlH8IR%L(NUALY1~fGs{fIs|qVCXj1uJpu+|b~|kcVJaC-^Jb1mxHU=JWx=T0Y&)l6z23_Lc8NEMbJb<Fl-TkxXm~m=j_D85Oo7%6r$wygBJ)Ql|jBwWcdkB%k4FGBBpY>mp(9U!A)CCnXqyA1Iafj(aP!F%1IE;i$rCSwCJQ!22}!b4jv9AeO(bZjkG%-zDH$j7>|Q311yvYpKa#1t%>{S%42NlmhbqUsr@EB+>?^yG+tHzd9I8NRbCnHK4!c$m$51f4ZyZ7h+g6`>V#*>DU*0`39neQj!2t`&#u=&eB^NVCiM5tqph$k`U7MFr_rGSwEaJLCUyY=-4IhU#MAgs>WXvcmxmq>WII<M=0r)(TSSzqn%%Mp_={N34m390x&tb&N$9^V<o{e3;FlxBe+)DGJf=hn}qhwhn#TXC(q`4wllj{d$R@$M~lD!#wxGyI5PIch}?1ZVN`JdZ)%fR$F1Qoswlr1O(hgd5C;EuFo)NU5<JrV6K5<8<aYf>L-#eh<i2jUXv64QSv$t<FD-cUpC`%olC=^FmX0=*V-d{V_#Zh5?i_fE3)sUW+zX_7Y1ZZXQ!1zWVdj@=x@!IA?PPBO9Bf`f&A!$zxY)0bw-6Qoi`touJ1Q)73{aK#6Sl7QP*7v=DP%)2?ZFq;4Z;t4z!>trM5cbwni6q*3T1@T9W9YJ2N5)U15`grxCa%$9Z9ONu{~sM9F35T_Xt4^jH1JYs15~0DAQe$m83NADC6HB_4>n5SeEKQcV4GI=_mEfg14$@@2W8#JxT5w!TG2?hFTt=)Nl}8Nd5E@EYU)79q>};I>`s;NV>T6?a%C>!L|tjAnhKNf?xh4VqfZOz`9AF!-`n9=11Nk?$$;NKH;&wXYkF>nhubW&b5Sz4N5^nMf&PYno^@Mg02kr!VfFo3A?sfDL>r7W32m+S$Blue{*~31?}PXUoTY}bCSE4aU+F~i;ANY77^QvXjSbEJ#G)|0$QG?@o@WCY5wg|RAE=Y9cKRhuS0JbVs+h~C{og5{U+8kIQdGO-*>=gQ$`SsGgfW^{3x)Uf#@43<a0wbh$um4g5qJWUtu%|0D2R+Zo+g#hL`X|1YS)2wopw#8L>Wd2?LXQmBd5@I>VATuG=q1W_}R_WXo{-Knv0>4=UyF9q4c7e-V;=bX_+qWNCWr2T9uI_`ro++W80!%SCWk1%F(6R=hC+wVfceV%P-7N$^6$vI{L<YLQ}1>#F6!Bu;v7{w$;jV#QX!<%mak|L1aX8D5Qj+j33zjrc$as{s?|T!rXm0|u-DfcS|ayeG*_VWg32Wl*Dd(LgK6#V%ot3F3{|s~oy#%z;3<cCvJkF)?l&{Ro=x1&ujfXHf>{#`dZc_Mt%oo3?J94WPOHox~aGCeE%7EswzPzzpQ{uBlW>><?AR@E=trWZUAs9Kga-Lq*XIfx4BX3Iuj6;jWf>8}9-?4BUz+x{c^b9B8oOrk33KJ2}*4x#X*m6C(3!4@i+Ez>{VGd?N<qo3$ZfU|OEW><AbCRx{Px-W>(O+gI?bZ1So<u?6o*Z3;6qkh23}0U*}okK@P+i+CgXg|crt)|+Eip&YYSmBbaRGT&q&13vcW;HiTftx`Sxl}1U0e8|=aTi*~%m=D=EtZt8=<>5T6U$MjG{v?x*Yb!;aIFwgevLX=~YDxI4+Q1qoSfZo$8%7F^Rb<UwUQ5~s*wRc|9<<gQ2+e7MQ#UZW?e}zkW=%*g{H6$mN}roVuTB)o(k%uU!g)7UgT~ji805D+S;*?P`2ha>#N01cMi=MQf4y4PW062-k0T1Kj&a@zQc55)VeV)Py&$P+vl0{{Esbg<p~{C;l~M+R@ZdtKcp@Zc@m1(aS)b8bM=B({J4aPSv_pDW570c!y%3+_g-s)I*e8@>1!(LbquKa@cw$WrKGIQi42n~N*LXDxUND;_M1*JWnV+M|o~+u>O!y2?JE1uM-HH)hA$T*K^N|5ShOPh=pP{#ahs~+--7v|ymiRjGnPOAsf}~e~j+~7|55H-aMO#^^2O3Y&!;5L!0v2euo`<1(hl{KHVMgJPZ3!U)r`I0R&c36s8`1Za@c?=|<=WwDelXBKq&nYp<f@zRhxOF9q&reQr=<Lems=7!a5O%L3-Wq;<d_;skB=nxwvy*Zl*Ae(h^-Qqx1J+BI9DoJ_SY^Alb%n{xVa&Xwh}rrQ;-iLbC9td3>f5bpO>5yHtTF|@p12q^v?(vxZ;9XmI`3E!v}})Ma#rixOzk&c{F=raS$WP>XIH2d^qV0<aU~Mbti?!VV|<$!`fCuFyWrv-zets<5Bi}wydRQ+@tL=w~MuGT@YO{BqZMDg$Ek5C7QUJs0h8Cf8UC0x@|wc(rvU|Y#IV|lf?^(Ct)y@K>(<n{kW`jj5R5T3$B{?(OoV8w092QCUf@+N?=rpgnW)=bRi`iHZ;l)+!ODa@`oNZsMP)X+Q>`gZ(k?$&Xck?qv6YN*n$|N_Z)t)jV4MpXe`dw#LHZsr^ub1djl=RrZNI=qaoLan7K<0qAV3eh<E&c!#DPTtAL_;UksZ-gq_i?o)P1KAGy_N<nT1t%d;mVx{lQeltMj|xx&tq5YhmJd)R9klf^B|ew;?g3%!5#9vZ*sd)|B|;)6xT0Jh*^MA5D2MmS6-T|z7pPN70&3as!{bSKfP>1PRTf2OCF=J43RyEEVvEL?%<vqYJHUlWY<6*>G%Cd?1!<}424w+u=CsakRnnW05JfF%ue4~7&TgdxVZo-B5dUjHPP{ntkImm>HtrqHjLWazQ`3|UJyqti_!7DBbH_mD%5H4qP!JWma1$C%6+R?#oS+P_b)j(|eBY;<g;w~^QHJ{?La9l0xY3{B;xkjV}#oogR<_1@l+#bFT3^!A-30eVNofnklw5zk10cLh_jg=ebo!>GFm`P;jW<QL0)!5B4yrISTkf^&ht*)^6{g=WUtbeWl3S$)|fR?x*3>gB3tw4xnzFis2(z(7_XXzc_XPZOd%{BHRqQ9IVazT~U=bbOZs6goIcR*iKR#FwiO->x4sTPmGRfw;HScyeWA_2tGtPyIk~D(I0?_v<t}*fehLMDDC;3Nfn@#?5|;@hZB!+91jLeJ)kIlERT*CCCr4qfOBZ48)rRe|Qn}tlx~ogzRaZP%){5?!)LF-KNC^XD%I->Us&*7Q4TbJRFt<8uTI#cL;uZ^Y!Tm`FryiHR>zhfSi-`g9D-Noy{>7o8a-`WLj;7_|*HWN;4Z+1Qs6^;?wB|w<K<EdU_CB3bO(j@-5X%dZ?J46dMe3F+2z@zqOi-@?-a&u({Zq3P@IRGR_1&>6^$ZMkkCvmXX$F`H@<=T9#|E5GtNIHTbDDNJ@r*+G+5<`f898LEcW;8M08K1-|t`>msD6VuR%;0(Q>K52Ao+j!V_DwrrL%kyFOtapNediLMF0r0oH{qjY&9^v#L3C6ssX8I&<%=cL9n<fklsSAIezc1f@o8kieFcddn3TaxeGuShIUQNSReS(sb|jqJ#@Pj+H57Y-fM<mk3EodP^=x>izRX8RaCPI+`S50uHv7PJu<^Ex%EVji1`bVGB<J2eM<cr;hW5F|fr6$Xqoh4vQ9Ibc?j%z4uzId=a0;38MJ#c|LNoJPhq2p^V4T$ke~IB<$$F?D;CHA^LEWcA)27N0`?z?->vCSiOGdHU44Dd%Hp!%C%tJC*e?;fP;44qTYeAFUO3evuk=CqrqgRJ3TPHlKiLEI?X^eH$wbtYNllcu*rt?PKmx*B1PKy2Mn4VTZ{Jf}O7B=`}FNjQ-5ge~@ee@yzpgmyH&Aa<SK3F|nw%$MJYdG0N%&k2)?Mr71nnf$3A=(WlCNK;tg-8DNOkxe2QZyWumJXW_`psKKFOMVkO;*kdykE-<l2%euFBjjbn%t<J3vr^tX*)d4IxQ73C?sZtn>-~bg!9W^uqPBzWPG|tp;?2<xDO@HUniheU^6*{dz&`UfYHwG@{U}H&O;r%dJy`K|bsQD)r+#EybnuUmUV=m$WI3JW8xT-q<#W4!8Np{7|?z9aJ_D7|`>n9Dr-3b@X1h;6xC6E?&mn|qUFLB9;4scB>(}aI#hc2vY2{_05N=pill{9OZmOf|K0JT{A5Ic*G#Q!AAt}xPEsBLLw7H<5t&Lb~i3b%|ne9w0=6j#Rlj2#q!s<O%_4<o*k!9NLmZmWqZlk(*|j!(QGD<$NC)?M|vH;Ik4Bd1o&;+u6c&9fz%mpe|93xH4(&@c5Zs?Fhye2e_(J&}5uzFs&I_BP&#vG0bxQ7Z@MO7o)YjUVmp12|nhJf>=j$-T$jGIllSeYw}*T#*}dFJ8oRsLK~K=4uMRka?P_X<A_pp3FL3%Y7*tfYj_twX463NjU4Di~9}1g%7X^&S0lzQ95>^$NaH3D+L^{<RAc;LKLmvi7hhh^Z-#Qx&bJ1yKhAR)+-8hkIZu(3WBknTZ#FYyYgyie)A6PDfBIgf7tCr5j-Nb(1<)-de8^6AVI!FN!lkkHTq&s#QlK#hE|ihc?Ic)ayNlX5Vt;U0i^l-yz(D~TgjBaDU>``8uP$h^e7IF1M~kaJ53?Bru_MO7TiaW7_Nl2je?D2Xms5C9+Po$p5F66+~d?h)E!3o3>$Mf`e}1z*5qz!6wz3u2NWR>ld0R$lO}{TaBK0y5BJpNCm{b~Q#{s+G_@nUc9GbvuY&QGMIjU?IWhYBhZT43Bi=#5ZqMCG<|rmK`+$tZE=K=nU)1iq4#z99H9aDB6U`;1fdKh9*p69^fiT<%BLZ8dyiys5DO!?nxo2_jl;{36xjK7?L;&ymS*k04;jf)qF9g}57CcOxq&WlBf%<n^WFotbTAZjMzFmoS)f}gW#fs$!4NqHjSHwU_;H#hO9ivz%Wa{j%u08g|8Vy@M$Vgj#f&S@VX|yeLEb1*y8VwJ@TdN=oexcxvlma3Y@~F(!SWbSW-McX1=6LCg9H0z8d}KX5-U_LF;tM1zpa~g5w}?T_v?wffr@C!_pm8szV?GkYHE1ccez3<7+-j=N4$WIEQnX8=WMsV33+M1Hd<GmU2e*bl$OkfcBabj&M%h%QL0|CN>YM2WxMl?YM2kVQhvg|;G#%v-M#sCPr!z45=*dFNQzEnBuk#17#8aRanlP!9wVtbxUt$OoNxXVQy8{&5D&*8PWm`horF>RO&c}gRr$eo)rYQgJp`*enjb!Wv62N{$*=3`_XqjcuZeX+FKY@QI^Qn5VNVHb>&}!>{+QCwnM3ohW4*i<sv;F1FebBenlaoJ00;w@bScG&p*}^;h!?N;1*5hhekD_&8A<i7+G;xn!J-3j~UTvx&*Bh>@0}!diFt6MM5(gG-Gvq?~#+b5HzKnLEA24ENGC`xP6tzX!VWEd$1z%q)z)O-mU8cvlp*LYZvw5U4_$ndkil?xW*N2OJmMW-TAQ@9C1aA*m4EP}yx@54~SgJLv$Y@yx+o8&s&1nz+Q{d0S4{1Q_htiQtYxvNs<OZR=G%cMWi)O!TI5|3-C=(`hI0||a@dhUBL!qP%aSOfgU#kB(79QGSgsUVhrUo*lQgeeI!~%JA(jnZZ7J-+18h>?Q^slr7U_WRjVEGty`j!;1uP;vsmg#4nV1Xt@KE;9Jk71;UB&^vz>&?!vCbLl{x{>9qSVG>UDh;fBeeUg<CHoAdJ@*5?m(;eBr54uQvD;XC#3-l7THtFbj?~oRp0fd8M>vq+93K`?mAW`85l?SnQH~f#Vr=B-Av_Z;XEF#$o=Y3BGP-AFdx0vM7n-~Yw6gO9&uq~4|B4OT`J8OQA$UIj?Q`3PHZ3s`e(o44%BQQx&Mt!$_AO7UXNs~D+(aiS(1BU~&gq+WGs{dD&3DHS36O``db8x}K_(?bdZ@gn{1_u`<G#nJ@v)LTLpf8p$*$`YlSuho7tBr_4jRd_T?NT!kb87(m9fl4pUI`7x@!yZEE-bR^x)<T-FZibHtw`UtWm_;7e@1s<}L^V5U$go(fL9gNe_kR7m^iTT>%lRFgW}^6-=GiD`V1-Z3Kp<r#(aVu+Sh?#t1Afw&TgWjCkye#w=I^yYUD9tDO*`702VChQt1EA@14?jT>7A0s0?D;SDm6IS(5X)p`P!L+Fklm7{E$3O{jIIU7rYRE)sn|DHZ-N5@}<^K@wMa^i0kN8crZcC6McseqZ&$@4ogx=Nak(x-M<$O$-A5gh7#$cd<hX1dO>2dm+&th@|}xnmsv3lXi>5I6yj76mAv?o>JG5e7((uK~%i)0t>aTz-NZsiubV0q9nIOSs}RBcCpcHVh$3ZlM4ctrnb3L@kCoitCA>NLGOfrl`MfE}XPV(3K#ZZel3_(Crpl(~2BA^l(jvT{qV9GZu>fh<J%j=9yD`{DB4!#5%w4=_#;lG*x^?M4N5{C3lLi;m_BE{vk)vi-64Lz?`>X0rrtbr!-4|+!k0&s7uHd>1hU=a!>zWQ)Y#I!fmUp6Hh4p=lw+TvO}SJ2f!oSCvM~HY9HbECLWV=vITNxJG)nX$`vqO!nRc`yrox$7l>m^72(9`(KoLV<sxg_E52-5RY%Wlm8}3c!qQo$)~=O^y=qCxutQZwtfl>v=l^Uugmr3xDtY&ifOe8bMNS!5;jGNfFVymm39_})#^OAFy&9IVlv}L9`N7O=O~7B{_0f~<4^`)xG_|hgON9>zqyJtkYeyV@795xwe1V|{<fy^qgs<daL3EDvI50Ov?s-{JiKqLYRayG%B0MGdNSzfYmk{G()J2$C@D)O+8Hy4>5Ch{NBdDD&VwszxUo<O;o}naTlnMB$%c(`?S^n5k@>k`DbY-ZhGbZyfFV<MDq<}aWq-I~D**qeqCc=~nud2#kSyz_Ubny1Kw#$2&#P=o9%pW<J%}?_xsB;`M*it#I4w>Rk`p<Sy$0LAp@7zVoiF__k^v~W0h`Dj=fr-=h-zQpulA|*U|Ic9}DOIKAcfr=h_><8ATWUfmC8GK+^nMmT<0E_J%r)G$NhAt8aBYz`#IMU~!`s*kw+*{PVwM;)n+0!0D&>UoE)|RTEVjw~UJlLQ4nL(xsMMsK;1b426GdJwD$w<DU?GtrVst~?=N~f4`@fb16_a5t#NY6x2&G)nPQ@xC{N9oT;%Z=bQloO<o*I~(5bUniT_77*mIWbv3Z*ioIAfC3w^1aZv8pcQj^r|Q!{NnsIt0geR{#!3cY!G`{4;xJ!|b=A4Lcr}_=ZCyL~s3#<z$wkk0@8a)?1c@QWs020fvBHyvuph*w-2jYglU|ENC_Jp!w4>JU#lB)$SF!H)H1cEM{xC2(P@f;^G(kWHSbKO1RmMTt87O+jk~(Sn$#nDSaI%FB2UMlvG>6Ie=jZfM#b^mH~w|{W#mFa1o*pytJdj><%y?RHEtSO<#1hx#WjMT&Lw}Rb&gMbuabq=)x(bx5{DuQyYp%P6XHx)TanO`M?39;P-%fGTFh>aD2(vLF`xxPBm3cik@ATcjUw)Xw}(Kp}702Q+$Y=aj?GnK!boB8NpfWgRptbfrz|4G@4p{W|bj<TQ)!3Tx@S0Y`hiF*++6ylW&JFw!Bc<3N>pP9u}XDW3M!|Z)n;$n|qss+~s56g#&-pzaD4`=zIY{)azpTblWm2LQ483?m<SS7I*~;o@k)yq5-S4bjYkQwn>NO-P6ReLqR?26F49rE~}1BXa0pjlhWO>CB~SpKcAssGKR^(Qc)(DeJD&aTJuAM2Ro@iBV3}f21|f~yJtb_S3?$OpWt95;x!x?)i~V=tnOanP3HGEc)LQI%n4JVGPVsUg4Lm2M&!r{3)Hbd0SrPW*++V)$Ru<3=`^`4>dhOlal0OUHDq=LKb!gM5rMiqzDB8XnAfuh5j+^dV|kc!Z_`f^nGkRWP)`}{G>Q8Z07j{O{&RU&H_^ZzFaD%ur3?x+M_2V8X%jG<m5)qjLrn%-2ph2Th2C%SHKb#xFi_0Z^jR*_xUu)A|Jc!>yk?jF>koS^$_KLPJd9Z2yb4Z$`>(H;qCK;u{llzCcm%#mm_KJR#HIDnu;4zLO{A!YldTjo&{HJj<QBMRZDU8eeB?c<9fft4q*rV0mPM0n_6_vCj4|4}m)A+cTUnLJjO9ab02yTU>SPK5bV}weZm+wJC+!n5J_lHcg(U&=1LSViGlb}SuNtXOWjd=6gD7m^IPyS8-8nZFgam@o?4c_jj^etUPaI557o4*XopY-%0=O)s4%t|<Y>+J7`9-H#koX!J`u|ta;hO{LrT#%w0q-CBxLE{8g=Qqb4VJ2iL>Xmclan;)SJFC6o;h+_UB6<jf<11KkY?&Z^l_Bv9pPSK46YbBBpLoR>49%MHnfGZTErym?P`4g54H+{u~oGWJ_?5PoGK)pGS~V&67&Oc;#%OD+@EKeq0kXH2v5n|Nc{vmCtHh!`0QOp(mH4E4z}oCMHME*#Fw`ZRy$po?5v5v0P<-E*nAN6;olW@f<sIT`4Mza_I8SW<|$nMdzSR4i%#qk$(<FEF*w!8Wit|WXY7l2up(yKnIeWmlnM$@Upb0nlZBu8E`861yE7X{fdu+Bx{z`9a<I%P03A&ryR=!F1vW&+R-uA&VRE$EzDuaERn;{+P)>zBk`Bq_Fv9JFPBbq;E0gk!1MZR(DbmP)`_qg2is(pDWU4(l`;}C8%pLJ~G<Gu$F9b}X(fHTOuF#3sz!w69JM3G?a5GBtYlR;^pi%sjHW4$*t6{v1#_mPLrvYuDB^*~qMpNZ%%oOT-OizG7+U?Vh34NedJ?@5Hv|Aj;R|h88mZ!9O$OpY@(+tv!WsTDIFE+^UxV=alf^Nq~&t`30z9KLwH4<GZC|RE@G6n^y#=UWbn%sIvv7EGx38t>Fhgd?Rf(E=9?W~3<bQ)(#{felGW_0f(MFGwXB0jw2!l%d83`b~#<Ae(wt(|TG<huj2CXUnGGdDK^OTQI+%JAR4DB-1s@Dphbc2s*!tsX{Hbx~UFtxKLOlT(KrB5W)=67fIj0M0CnP;HKW)S3zD*zbf{ByDt$4_{{&*dj+m+Rb4DtuYj`5j}hh!nE>C@ubufx!KaX{H)S`->yg`|2SOR&V?DrHP)St<Yy|9kTz0Tp>0YA%0~;&Nznd%4=hRs#h3IglOhtU{^9UYIfmhjfU{XD3<17?dKIWhLAlk!ND!>%=6x8aEa7IMF{Z{7uGUYHAc_zuH$VZnZR%D7v%Y-i{eudXn<w%mI|Znm&1`h)M~N;~Dfpv4PvNeWV2j;wwy>i1Yl4>a@@+-3&U6^VAEyGz>TS6N#kmC9UHu+`E841`3V&D<D7A-D@<`*?e7-WVCD#wwT?&+x>`BXgc)h6Habvw;Tx{JI#yhz@TpKJEWFdUHIN?!&IfwyljH&?2Cu*1Zlz4_7E&n1d<s0LmU||oH?Ea9etbt_D3v}iqaU{krv(Uk3-U<TZZ2^l2PWd&QgLKI*H<5~I1a<w6pQS8bv`93s>OTa~3;~_{SyT3*7B^Ma>orPBflBHb03``bSq8k3V?nE@B#ASNbF8I8k}%4J7GG4vXVh061@c}Jyhp;Hj?q94#Iym*yrdvO@Q!La%)s}!LD}XH?h=b{UR>X8eEz(C=Yh};M)sXL88a0+7QrgONlgURY#?MxDW#N>qFiYW+9QV<cs^KE2;cz%0vQ6)Gt<TNOtBokHcXCkZ`gtw%j!;iPt@cfL(wc(U#fL8>*=q4WXY5Vw{M@7Hf4+#BX6$Xt#Vm<-qk+3HGim`-0*IE(<GcGT@FG*6_NqLs~*PP{G`THsr8ZV1E&wAA5L>VdFw6<U^*}yYQ$P#d8o7Y^nK<u-KK>T@5krN&u3|(%3P(VzUAXmjtP-^wfxOz4rv|lsEYm?Co<LS2Q@d_ZY#$ouE;gX@;hYqG6Br61*NVcbjgHV5Kt-lQSA+X{*#;6e7J*~zuR)<U$gQwZElsbU2dkTNl#|y<wjR>)LQ8M2?a1A3P>LP=kvO{lby{eu$IR!)n2nTDjBTfdoDgl1(A8YT;gXkwv4ScO3If)4eWSwZ%^feH2aVfA2O*C1$)vlE!jGMl+(@MaKuuUEHiOAMN#7Ozp};O@eohGowTd4CSu>?t8cBVtrRwG*6_SP$CatZQ4TWxRjP5K0~>F{ZI-?~k3Aj^YsiX<oZj{tWSF#|Kx9BJ$u7)#K}aAzoDS!|aip_M?@eXT&4ad@E$4BQou{)@F&!C>mdx3=^yaipzq4E9-~wbRDN7_pA4DCCjc8-(Uac`*Uy7r$n)4l9MvRg@hLUA=mbTTHm9+vVq;N0y;^Irj50wC*gJu9E#A0jhnB6X3x0Q_*r4r8^&-GSa1c(R~L;-|g0tF>7MWt(A?OlYK<}$7YtT`1ew*d4tzFsM}nk7Zua(bdCM}wh&D4X?kq2XeJNl7mu7myJQcZ$Qt2xbHawV|es49TsOOh~33aX<%!yw=rM`~M0Kd4`b=Q&EYWoi(=91qB7gWa1Da(<n|-jcmY$GO|uqD?<8^LR~m8r&Ih=MWd*km`IgKkwRTCBqSI_3?&K_lkG(@kxoq1rNY9POei5t*2z>k#|o5dT5+O0Bf`T?>)9<|x)v|ZCX;1?yqOUqI-(FEmCFz#bug6@CWLi#grX1|AS5xyRSIf0Idl`r`uO;8paNz@RA3gsEJxN6iJ16juL_lFmL#VvA*B}UU>zO0MzZrtI3f(!i)1wll8ATGQ>*}~@Ca#BTAcChmMDxDYCATcGe2|cUoxj-yWZ8>vUgsp-798gv#H{Q*p?C$#jdZas&geO$VZiVv&T^nF7=K40?TGIGsRO(99bcl<<_ap@D)Q1KkH2loT6Wln={PBToP|S%}H(^=jDv8(n9t)+fRq{x)~|Dt|D>!iywhltEy73?szty*5`CC<(=Ay*VdDbnLl@~(^IMi5=|G073EJP+R~0(?FCusEn3dT_Eh?8H=7KL%>`&02~FIHj8`=|8|UXSUHok9{*LF}_7kr)^=JLI>dlrrmvtX1Dtp}=v#F!9Cmd^=<vL91XAddj_ABd;VQ9Hd>lbHq4)|nfXhdt#7-=#rIF^Y+2G9k~MTSSC1gFd~5p|dq39P9CB#KtFCX2F!Dk;%aiB2SCLJ<~KER~z4%Q9wJrkgD#p@xeHlpz9OfD6z@bbu#Ar2+!e16zT_Nu{DZDjV3fVu-pR_vs&Nv<&dUO%yic#`f+`S!X``T&h>P59?I5c5#+jCLc^bJjF5NicE-Rx<*DyO4h1GjMo>94jjLHnh&c)!_NwF7dNb}gj|#=kuH^F7`jUo!l4ur0~8e-)CPw~ht`?CNDBp}IinEZQn6TvWc+w};MQfTTv((+%tI{@r8FKQWh%UxVbkPsshr5i68Z2Lsfc`Z-~%2amd7f&cq}Hem`D`jLsd*hOePZ$jqOUyM!tm>jJ0^Cay!ekaMo8xi6THkXyqfOTCY6Ll;@Q!w5q+=aHYmDbs1`#P{~oURc7|gwioX2gj90TXW2e^sg@C$C|Rm8x-xF&jL3?p?YlN{*~}$~fBftH?Ox@-lwuk&C7HvNNa=cU8BvQwrQ$FPgji@IV*-;TQ%J@{h)Bsrg$O{Hpu`5+y3Kqmks!j3!0fYKT9?gAlvoq&N<CcZ_FMLDhp<MFAV{GE3!)ntG@L|DJ7nAbso%DDuXF#KU7fK;2Y@b?^Q_tbtPPPr8+|iD7yt?RWCujR#f8NH*GW(7_Elx(zx{RhnfjZ%A}A;#CEYF3crq|(KpZ%LGMdvm&+YrJ+r4{h9?Q>#sDojVfuYI$;C8w_GnYCpR9x*>vOjNjrt=AdE=0@=x=?@ybCZ0!(z6@$6x-)BUMEKfM`&Af+%(W^G^-kKerNZ_UvJM<*7^#f>#ZAlFlaP5x%?j9-0ScD=8d^e8^1>MuTcg_LvvwKfCdmJJ)Y)=$E~&3wcX9f*-}41JcxumQA2Y9Bf?;T!Px+HBn*p-iwpu-crH8|APl8aveV%_r&n8fP1CtoF`pOz-d5N>c=+(9(T*fQ!Gpmgz|utkn?evEpk#rhR8kIG5%qhMF;NwJsrO_1r@AA4=C*$JXa3HuEi?U}J@Gp8)`N#f11N|s)SOP_pv{Gbs6WwZlu<zE0+gZc<-Ypq-+TA{ar0N~?AAPP_pNp2@qb&5r#tMN-E>v6yU$sxGN1OctR{L6MzYS<@acd$8!~KQ=$6`zJF~wTcik6T+t1ea$j{o1`28qp=JEP(YU5<x*Nq3A-+i&B?|X=RSPyA{2P5i>*NBd7h5!VBE;JgNlUl4Kl`M^C1V92aVE`N&kVr!Unncf{JnueHv4n5>Ykg_y)f&l3QR+{CEtM57m!f_g#AbusiaFhD1$tZY<n%sOiRiGhyT`&+B*h9P);@gDHepqHGss2fs7tZzd!_V-pduFg@n|tlWw5zI`PIxUTA^`q0;pYxkaa4nTck+Hd3422;7ce1FFV}hL{G#)@<&~@vd~R@4~MV1&@wc!Ml9S?e2^Dcvsi#5LVoLkLFj4+2e6&M#jYp-w?Xl6UMV#7qNAtPRdlcb7PQJ+Yjsx*?`1X0nl1)~=IUPK<D*>JqGBsLPgP>J;*s@OexRgYlxS$`#kC@fw!rg($Oo7p*Ns~==>AKn&D>H&6#NB%ZHUe>t^fsm)QeE5AW1<i5@X#ws0gNImhtopJj?WZX+=c$Tv>=nXj*#G0YwMZsd1F_h*5Q5VnB4)YfY|<@v8VOx0aKqk5{QF;xu`Ns$mLfdOOk0fBQsOGqhI;xxEv%NaN8CDToCct?ICu$(#kTijnmu%GuQQ`*;o|uSdHfWRLLen7^UWFQXoilTRXgf_szDnKvSp4+YpSZG<^IM6d|~T@Ur>kz5Z>INyTFWod)=uj-p&dF|`5J{*u*5DTU32k>A%U|9k`FJ8@nUn$G3D3Ah+%wa&I$p0ypncf4i5DasKac+G~35KBT6bypb0$6BpV#J|<lhY_IN~Md1Yw6f~ud>q}k-`eY?})Am19H;iLkU}AyU&c{B`yM5hsg1X4e>@V%Cg)q_?>+GvJ=#fR~eb9s&OB;Hm(6DfyyS@O2yqY7$b!7n77hKuv>v=kFj2(BFNFQvk>MJ)!^OvxuufxS>^%pW&3--ll!CHlO8hb+0pzMWe30+Yb5xYUpz(Zt-fALrxFY)#1qlK4zraVovb4Fl%P`Z>1gJMMIn|9<Es0e!k#7@5p0N`)PYa&mSGilBE@Jtyaja;5@7i0Ql>Sh4Y!)$&_#tjLxS6`wdN^92nRK1TZsIYWlApUiTIYV5P>l3TKY-NF)1?Y&k5pFd$r5ZeMLKiyEgd$Q!MpiK8DNBO}??R#ch=1(<W)X1f3+{2d<+<em5xt48Dkl$8J-8&?tfoC<{5M6D5e<a^0ahYq6W2IbBjOsmr|sd;kMkgMNG`c1IYgrO>~Wt0$hls0@LZX9Xs{FmehYr-XGkyX0vQPm$fm-R*0Lh}qBPmbZmp#6Ry4;ydjD9`~5N)t05!F6uLw3z-FzK*U`;UwR-48P}b6N3H~*MU+9UB9*Jc{cDm$fNzxYUQ{d~pESSnR`lj`iHZk-#4+>3Ab&iQ<L%rQ3Z;p^p702ZL`P0!4NZviL%^F>_WBraOd)X7%=1_h3*t9tu-FrtZFn5Q@s55I-oEzgZm}{+bnab2s$zeBJYJD?Z*nl}Comv^puAK1ojl6Z`CRdX5PTsI7sfrv6@bsR$TqgfSiV!@{mf=^RM6nPW%vU!C`A>K#GU3$O)3HxNIchi?G|wd;T>}<F@w8PGt9aI*&xD&ACHAD$Nz@r+~;W5Hdv|Kgrb|Li-j~Z`AbdFJ~zrXIz0~Wq7QD&0%+R8xeb5m_qV$A@Nc3T+%#7{JNhbNq(6RkR*pOJ9xEL1(j3q5gly*uJ^cR(3{%6`wZ2uHq1uxbPEji$D0&z7-xMTv{e6OG5i15QZc89QRIp7PZJO!P7UH5y*hiX2u$iN6t+#X7#a+k|r9L;vjzhnIuVOpS&ZlB8pIUHAYO*ltpyZ&S+oQBVC~5CP`W88Z#u0U&8Src#UUA<}ngc$c)@J?a&g%J$Ue>J};F5H}uD^53b-kg-XGoaAq{&TUGJ;;$_E^iBnc?4JBodGnypS7g?{r&gYwqpM&6owM<IuC;p%<kI627Ct^BDl?nO}KTrnW|iL=y}uVKaqk6Qkd1Astx#B}q#aOqw}1i?4X`){Wr5O(Yl7u<ys<`Tap$K&K(dpt#vOQgBj@R=|8Jjbnq^8s`j~&21tJLlNo*vR;InesuBk#6*&y6CuWNPaPmjJK;61MC#BCET<I``6RHD?nE^u%dTHioR&kDMK4#k)7zvAA*!l<AZF(D{H?g<*n~bX6SN9Iq3}M@rJN3skum)A0wN_I8}ioRaE>mbP@Oil-7{tS@A9r#SzLD^GR2*>!IiYEK7t1eH?9&}xU<B=o%L7=<m4<e`Gz(v(uyW-T$GHBV>Z%srjdKXP7wv^@fs7S1jt5;$g{RS(9pLydMy3CbIWLzhQV=6BIZcB^s)FS?qMIqxQwp5(qe*_>v`iaMn#U?g=;dA4s1&<i!s{pDsgzaW9BsB^DDWd9>ZT1U<}$wCjWYo&~3`07*rzm6*=Td*B@PqB2Y<2F-JS}dspRcIAc2GoS~n7h@RUc8XVhIQna)5D>zYPW!#4v{(7$d-|(8G79}bRv?<Lp8AzR6)9~F7Im8tfjQT9?7v;jjjOHjv0(wCQ!?1<qp>(8=Z&owk=9L%CF#0tyG*cw_TI-NXK{AR%(T5>fVOGFKo7Cy6LZ#vKhjg5ZCCEd87EvZ%;xzFlDyio7TYwG{A7Xbt4K1^WZ^O?E&r)!(n<FF+;j+*gLbFr1#@1(96uw1tDrqw4fhZ$J2|x*%tdPMM3syA$kM;D;wa8!#x$zQqPm&8Z*DH3#`>WvgJ|(alNQXB>+aJQXUt{oaV5*16KIv*8)`ZlRlRI(5h*sjg_*#E&Y^}9TZb}-umHRZd&{PgN%ax8Ln=U@khe!kXEAMR;`=I=+mPV|e1|HU44X}WPy9yyK{ILul`3FWF0N6+iEcvX=H_<X|*_<Yp5HULxiLplA5`*zpCp1{z6j?40_gDK|6lpdKE9^vPR+Lp~OlQo8St-8v+Wk3jCHZ4qf@w%5EX_t<?OxXD2v)VR{DPMbK&VvHHVsp|%1MMJ3nATm87<*bt!bY_lDoYttI_uaDSrr~pnA-`<g8T_hZ_YAvyw!TMHMMv<HA1~cz@kf<PEsQfMB{+4z@VeiF`C)@`b9~6qw{*7h7GqSP403_L$Hi=<<5h(Fc7ub-u06MB!P7&xPw70zxAUow;Ne0Ps_UnktwKYqTZd6w2aTonLvaRmrrBNHbFP*3=P75gu)VDrstdq^8GjAZvEEzoJm=_$N*;W!((t>ml>#y%ii$?=B>56&^6!gEbzN!N+ctMdp5;wwZEm3#o~2i5qF0jZCOEX?r>{_MT>jD_znoX#ukUV6rd5HD)X5|JZC8B)1dKka5aWc)%#QLDZz*3@lBYh+SmlXk>MGz&!Qx?wg`LZTZi+Z_dkQEjRH+Ugbb}Osga>T~G)E37`3;rG2dHJ?!E;y8l5sD2Riq8qv!?Qt~fo6|8DY#Ao~6JE71p_y9#L532<j+3wL3uAxv(p9=jM<kS+BlCT?o%e62n%g5r3IOrS-bGfoTviMtSKU%<Ay)ETf!{mjC5cDX|xYyWA&6-I;(uh;Qb1os*(1Z>OAhDcu3bWxw0a@g(g?hcqA_P71#zVL+(tx<9O{&TQlAT6NOYQPJ*`eJ95Oxh(xyAPyp8c8wV6}I8YTu}LNRZK4_7TqquyN)%DwkOu3Px$}JAJ)TmGJC^$<l@Y$h<~pNBmRclJB@3HsMsg8e4ZT#CMhR)7FVzBBUnqx{ki_9?b20XEzB<exNtI@)L7H<HHzC6@NkS;#?je(co46rnt-KRxx_SKGa2Xi&2t2GEz)00{txRA_oN><ZOW-lsiB!@`;gwyklp)b6;d0D=mlqw!M_EJFznq-I{_ETDjfTZwZmlGdX(DNTLJeXn`bddUI=?SQm3-yXCM>AK21b)RH>V8G!8L>|Flqx%7~M@>uLE)&>P)uW-utWgEX%bgreK#GSZmvj`u`Uw0`aUdjnq1n*|$Umxk&vcUC@*Rq0iB!M&3D))e;?FJ&u2e!htC$5q4%*UpvC&OHe71PgGX~U|dYPhfpjxO4J18#wZ(P5YnST_$*&sJqa$KMV5cj1xMS1GiPRB+bWjFjjrEV@ZtgO38N@)QBTSQ5lQuONm=;<k+>q}DN?cV%h`StiOQB%;E+)K6g~pVaE(***ipJUth5YKjxK2`r|@k|M`qaj%)!eL_VvY6|Nbyjv*<%)n~94M1e1Op74_5P^)|WdD=G|9J??i<hPo-P2f9m(>%8t|Gu6Jh5@7NnkYBU<GYaW4w3p!t@|^AxOs+?0(RfGp2#Bu@B*wi;8C%UaG%Psbb*Dt_43uoFa0%fN?ljQUkyxMkcm;tKMo#j#l!sz+IY{@A9SE?O<{LFqkGP<>kD+m5AMma7E36V0-Pg3a^5&AZdN{{VgSP<~cMec2m5x+Q<PzO`^wq$uM>xJIf2MpmOmKJh-;d{NIKcYbcLcc?!?co2{iNhhgCp9tVQ9D~|0hi2ZgFpy@Xz)Ji`iNDAu12U*PCUX(4jF}0y`3k)TaD3uy!#U^rQTPR~{$ecqDphHBCkupKP2%nNmg}{dq*UcJgf`ab?I*Cu#z{0Q<yp@C#8d0onZ3y)r3KfuETs!Nx7*#TYkXL36N4If7qlX-{d`)fWbwmEG!=S*?%FJx?L~`C!O{4VkU|2ryA~pH~)JIlXS|s~U&7Do#IB17NHki80*=fX4zqRSDedFSeT~`DE)G+p`T2)#U6pEf0hza)#rw@li2m~NmYUKIcHy~0VE(tIHB3w01Il^IX)WLgj$AtM6QM1;xx9W+AtD2n)6==)W48>caHFq_yHk=M&5{_ayxl|hFwJ#jxNdfI+l=@*5%xYo>??<5*x+c!x6woA`XMkSb^vmMcd6fa}d5&RBBiM$I8V_46#<)&~qnYOG;ydOFoZ+cWKUt(8U@~z{H7Dr$vD=_p$wQ7+FGf2KgEX#yq79i_Kr2;RVvG(0O<;gUDjk7+O)Ve(Q-SdZY?7DKr2<{z!&eslM@c)I(w@ZVomrr5{wHYK%L9lIIGkIdjiU4gq|C=X>LN6B5E1rH!8RLnxqD-)kg7%dc8B9SGH?9Wy$Ingh~-ns`tD~y9*IR5B2M~4(1k|PlVDrWiORkz@u_lD?#dPs+EUJT_ygNIi5R$em6fhVKCkmi7vCU^=fZ(|@Zya;*~)I{qULy7w(f?8g}=Jen`$6a-%!vbzOvAEaE!VuNyAo$jK)x(V}aSYiD~hI(_yLf1<v&2<b3%jH5DP*q7PNFc;q?`Q$o>|7Jkm}5FAIX22_xT>_DUARH*?ce|>NU9L5nl1{}5$Y_))s!Y^wD92PEce3c<MSV3@DBEx_OPBB1ma7lX`7T2G6XjhrFrwfOyu9Gu)5_ZtvN6WAh^;R+D063Mdk-%vsIBjLa&gj}F(G%M)W#hu1v?)&77rF9#A#?nMr4)5M5_tsu3(FfR<P8QVg$_!P=2E;cN{7j40oNK0`GDFmX-Re4G`S`<j2P##s9HUSt7H`;AZjvgG~z?LC)ShXUa)&+?yWkAxrguRHVG>&!q8H~;Ejz|<WPkwL+oKSl6F1Booyn3Q)+w1u|1vb#hjMuZ1Sw}O|_Y=R_x-3Vw39bZmc=@Eac+@{ge)A__}RGn2F@u>{v+r;Gegl&*@+vlqWkgAFiuiLn&ZinJ#v)yQ{M(BmS-2+D3aZ!Vkp=+_Fqr`q3EoKP9oK?ZKBc7J(Q8mYJ$hjY5Wh5Hm&JTa(h_P<q*;)~z;>zt$Js7_hE&ClG%iZSXU}C{3-d1mtj)mp&?W-|i<Y6pU1V!qT9eeYbYcmR#z%#g>fF1~?u@D4%|qRxQm#6QUB4ZAveU$%gZy$vX@#R*h5-BDg;)(FdIa=o8DYimL1}MvF)yE5vIQ%z!<I>B<TUd>A%**EI;=qC8p>&_B>MY^3YrnNO@k*uy|m7ggp!Ppx&Nh5UOyYRr3+fO*FQ!S^Nq>qTlD&I<67+SgOuwiW^!=s-e%fTUtqZAU3Xb3j{dFennN&^%y?h>*$(3F^2N9g6W7HC#$NUkaXZ`gd(*osP#d_1$?xxk}IC@zWAhlb=mf7jJmMa>ynNyl)EiWN~%sEXp9n<=@h(0!rkpn8)`RfZLtP!@v*OtHTWO44v(WXpRcj9kvYOSXgxkq+^qb$AimE9yBpkY&79WNwN871Pj7#*a4QCz+uTkLhpI!R|YF&X_rCx9ew_SYmu5*eUf_#c>9N5Y}q4xhSYEkWQ<D%OFMVzt)0t31h^m4*Bq6;I70hv)tbkMV@U|7m&$4^{y$M<9h`U*%-Z0YH_C??uV1JPe#RRbrYY_iDx3G-WTYb>_Hb9g4}S83vle&B!dv6@En$ouDmoVDW(|k*;z`kTE$U8J0$b(H?V~6i(9>p7m?|$@>)9&KEy+u*xhb7vMv-mRz&?E9q$^b{-onb0V+V&>7Pu5NiIuk@GNAy(GeBw%=Rgo<t%cwY^%1B8y|xz?j0dXmgW$%_O{#7wIxBj(6-*t>SjI^b#hR(Tr)1lQfmv-7AhJw4<%8TWZ()FB8Y&_Uz4r%=wx~&^2B7f1G$DF1I6ikz09I=EgXmAXOM8|*gMd1?k2g29PATf)@(-f$-u<;+y$F8N-uuJ72xuw_CR>h-dNH1mL`5lwy4l)+oQ8Wd<gR+X-m9X;x3$|uyTdzWx%suMe*P_to^K+AJ5DzvWc&p2r{SRUr$xQPIQLtH96I+d>r#9`9LIf$7b6m<6<%`p#v=VGxWX32>jP?M$P4d-ji;CS!Qncc%CLLT=6N<l)u(hFgA&~8OGO#5krQb;J+bVg24r9pH=-WTZ;!Z|njL1Z|Bv)J03Uf)O^FdOFCE3bc7%kTVyb=^4glq~uNt={g)E{5EZjuNmwRnE<EEJh{v&4|0*%aW;cznIK?!*qZGfZJ3dZyt1iBXv>k53uS2P_1JOPwSsLZ*Cy}Gi!QvHTwRke%mNy_|y2qPC`l7|dAXMKOoF!2da%pStI*#xQw6rHYV@&(|X;-_r^X)Zt|P*FRjg1Sx&Vug{<>cCjdld6(%9+Ej<Ajj6@za9Dmx5{_<49b;yvQOkmHBpa!S+dVA=`L2mUYgK?OD$W{wprv>9sA>%<1&Ia(L@V~2b73Qj&QHiA~Zz%M7N;Z4KTv$m1;I1VC#w{w%6I_^>pH?4ZV(JI*-v{zEG1AgV7#Q=u4ZN!fSU}EVm}bol|f$X`hH+kueBH33t9^O%E=LP&#kL2xY3FKm}i;O3ttvQ@!VS<+4TM?<PYgiaF3Gy(3*aAmNj7<IRgx>-GzAz_udAl)?j^XA&Do3a0cKtUJQmNIEyAc@UlH16b%gAx)6h`*RAyT4s6;=w#r{H_hop$V%8SfiSwh#8H&+&|u_>T%k8@iBzmZxu`qC%Zx~sQrgO#9pe@Q`=6$>$oeCbWS!$pP4y^1rYYsRr^+{?xK8~qiQnnyQGh_hR}x{AdC5as(g;}!q3_=zB7~nJfYkR78Yo!5)#G(SmVOLWeVB+y-m~NR#(TK!#Dpq0@NHxc)FHRBv`3;BQ885_m!zQf@-pfkqrAFqcmh(-y>*W?3`2f>u`8V>(*P1FB80=(KzQ&*&dFAnCt|yXSy7NlNh7G-?Jr>R(-KxA%oA%?IMxDU29;^?zKBiP@)+`>$?stGys{LiK94wmC8E%3x$?6DZHqm4K9*W<cp(r+P?SH#lszIF4=kg2u};>k$8}S`jNpX?2u`sAUwK^u!<zdk>C8c<ys~UsT+9n(NY{vFdMyF65dt#2k<<oGXk~>DNeScB{13U)z_0+jAc)<>id9sxC0^Q^RMf1``g5V8+HY6uMWVLER%Ks}Z4`R=C5p?on299jq5RjCk0t$F>@<;ziP_ZEq@$VV*>Pcbf6$D7p2Hn&X#kf(G%=cC98-r=2roVfVs)#9f`+cp<)EVLCS`;rok>jb(v~$*b(X2LAN`NKDc+F=+tF~~V^Dku(P(&_{wS9g&e1h<%^CSXpT1SqA-Pn7!&z+ti6}-~qp>t{nyxbSS(k=6C*FahnedYJTj_q}Alf_fD13lrdnH7}P<%Yhiqiw%<IB8jNAG~sJF5JhAU|dKI??sBH}q}zmu}j7L5`yT=z)hyx_DGC<NI-=Lh&7@2c<1a8%wbPGF8hufQ+|DQrE7m?}cJ%dW%3Fxnk!1l~V@;yJx-x$YW_fH65){na}s3m02TkMhL{Icd?mzXRKw$BmyjwN1uZrmZKnLiJR$g2TnowYA#@DC~HXvjuqrA0l!xwnZVh>nMw7*)wE+3wtx8hE3V{%EOd}OG>gk3W5)v)T<X1KqyT{+o@$B+er99{RLXl7Aalv)939|>7b6fem|O+}<8HtZ!@=v{^0UxMQyw_hvN~u5*{1+E)~f#W-3!j+Ya-Ixl}KgF>|G-W?TlWa%O-iG-nvs3Bs!{w7jnBmH4<Vfj@Islt>||>rG91(n(f~DRcJJpt3)>)Q}PJ0%FqO%qRbFhJ2s3Pq3H5B5dU{0^JotV&}t9pMfaL^D-J-cuVQp?0qp<$F)7KxR0E_CFyU5<*bnAIq?e=`;p#2@JE4Z^_k<Wd5q!h{$P{6I2=<0()Ofkjc9zss88NN;P3ZnT;t83<5n2C>qNSEPCk@!iP6~U~rVs}5p*dk<fcpd2C1ph=SMlMHf$kmEpu+G0>0ZihMbe~@fQkcW1eUr0JLa9t1wC`*AuFJuNX0i`r`|L0Q@Zl-_SY<io8_&G02Q99;dapB4xx?Jo9I!T^q@|7vs!4z9w=ajEb-&r>#?M6WLWhL{>Jq=rl~bAfHCh}E<A)L+9CAzu?3znk!3T+e9yzB>|K97KlY2RlNma3Iy%@>F4N7uOL5C+RK0xTv*&pRh5}i*rtsMRHO^4M-1Jyv6!O80Y({VMyp!9YqEKsW27IPUA`e`HU6FteUq)C4&l-{bxS<O%%z9mfDYFf69mL?jz_1Z&CxD=pc2KZ27zMRYLAxmmO#F>GwfYVoZ?ojRE6Qo?JE4W2Qg>W~7ia>-h)fQT$GgeOlB-z57G9fpfI8%T{9uxkot}wys8mA)DLoqYr+6M7qTNK!II;%W_AzUApXq$G31>t;MzbXlx_+gZ<W76+eB{8qSqWoqA%i#?0*7*QFs8Q3epnZq;jBP0v$CWhk66|XG@9A|;tGE@cJbq)4i<=+iH@IgQ-XZ3p3V!St224DuT7IN7#E#}bB!NUErBmY8_fL~gP}xIG2O7+Z0t2teKJx|_!YY!tU+~H&}?lov!R)4Zve$7v(gK9)$P1fXyaFd&c1%dP|K9C2c(PsN*B&eeWFhywk+aLBM8PKVU?(wVZ3sHY14*F?#({^RzCt4m?fAuRzE3#Tl$_Ydp`VxpbN|m793dCU-Z#~*Z;7B#u1yoPH3n=Jot^oD3r01`g!7q*+Ip*I`FVauk#WE7;P0b!DMmF$X;Q#H)8S?p!ukHi}e*B8W7lbfyX$*X-kLiQpxXM)tve~#i7jdFA1-j1>iu&!s>!HwB=tiR_7Q)AJIeWADKq=e%rB*jVm!jH@|v2)4G*v;li(OQB4<VaM)MIyiaY2v1I*n#lb~ve3-1!QS(zZI;+XO$ndu+D;y;janIhN+;g3O&dWLgIUk$>4AWM1zvqlQZedFUKFX}iBWRh=5VArWBhM6sW4OwzM2kYBqc`hKHmppP_8O=PvT}@0!@#ymC5*CKHPt*WT-;rz(8KGVNYw;}*!*xsYS#_L9aPkt0}oOd*j&Kq%0PL8(g$n=(wvmiZL+H^4ufI5j{0d`evl|@Xgl)ClYe#?<ojSx(EQfPxwTP{x9M*w;p9MQKr*{JNTbDm9kx_F>8IWFzI)oz`)r67$X7CWPQ=13u<Z7}aV_;DLjpoSV-F_pvoa7>De1Nu>j!P{{#r=IGF{!W3H7QnBp|OAS0UXJ9l8LEZZ`G?%;t+xbuQHbr~mcM3`NLHo?3p9-A1#5eya%(bTg@!4Y236K52J40w6NRQx-4^#cJFDDs7D|gjH6#et8%DQ{L|l8f%*zwa!BeTIz46N{g7OnlA{^$>3XFyaRFtc)iE}4s3gTW1E+{q?5ZxZ3M7MRcRyN_^;2xd6)YL<VXSp7pI(jF@Q3^rMjjTh<3@)<>E6qIqY(CbTJ!YwJE#HateeKv#ejLrXMBb*xwXx@SxD3&uF`(tj<X{4Z#=L;G{1v2J)m4+5oDJ2jSeoeOGlx(1|;?w|ID-F2I-6Ja<LYc2}h#<O}Yz8|M99#kU`Y{*?G%0^n6``dw8KcI&aQd*Va&nFDd!*9R%hbp1QtbVTewhJipdXAZPo%-M|z^J*=Z`sqn@$*t$prC#^8@(6Rwu2p>81b&G%*e`9gn4*0(l^Pl<@IehZxJzK95!t0d>XOjh-QB6Io?Nd*F;$@yqp&HV56(5T|CGTfl!K>+k*#kFb}f$mt~e0*a7fwc2yJ4@V$cz|Vh}x+Za?|pRk=Dt!MLk#$CB=?W=&Kf<9M<Ze)Bj?*}QCZqm-Xhx3@7z)%KC`@uS0gsNe&l&TeUDr(ajl*lG)`%j7Au9z_@-k(j2A=iAk*T(kZh%6a=w8oc+7p=rJS0t}?b{>|fyjBwVOcGL6tsJeW{adq7U9MG5-$Za=mEc$OOeW40@jD8TN<*Jul6q#m19S5OZJn9E=OdLkk%H!or9qV0=gVl2d0c&`KeY{Hu>eAj-=>WM?P=cV&-n4n*jIJMOwd?=?sd71DGv(+L8#T4ySDY%Zmcdm)As>tA0%y&~;c~cFI0_F>?paPB<6{TfpAYjx-{a)T?X&3<yjIS(U{zruzWKuO*a?JW=V`t<(t3mH0>CogHC|oqGg&Gg@KG|!e;`9-SDcKzJ*RE3qBZq#Q3{AMibztyt1TZwcyjypp`4CkRnq8ui?*BQvqNXICq*X1g8TjYEv%EH`v7Fdg=gM^QcW3mhlStJwo0rR8|>oPpcf0|-7$SQTSULPi4g4*G=;J$SYB1lO&<Y{O=kwL7KLibX7@{sD7HT%j8^!ptSjnplvz0y5*?r{#`*NX|1c}uv}jroyqBtf>7F=91x9o@HEc{L@+t;9_#B6cCz~}rB6AKRCv=a0oyfyhPE2Mnkve)8B4*75dTrDVJuHT<T24LhwQQAx?4YvEfj*3*2N!qD$jLD*5sNpFpbdwa)(0^$;jEY}G~j-~_X4hFxpq=3_hWB<kET{=9|e$UVa=&l=!8swqoo+=<S9qQJY_07P{UJ6z)2(dMgpX0SX6EIF{vdR>1WTHt{cw(y+c2<s;{BjjBOXPIkuoOa^yABgSe)!4@U0I;EL!yQ$Op8axFf!;v0g0R<RLXOVKrk)C;Uo6jM)!8B>f&1<=!r=yJFUc@--*;*up77Ww+yd<eO$RuOZ*^o2u?8LDi`FDfQYTlsBKqu7;7b$Zh>Mxi1(U>)WnvYRt&gQ67Rzp9en=C<&0cN7-F-)(LJ>JTh{Cg4K+NjWidm1Sro7Afn?S7TE`LXcQ87SbnR!>K(0XNh*DhQj%dKlQ_PYQ)*gdfeq>G@qOaOQbX}p0y>xE|gm{&QMYSPch(<lyb~Sav^iyxDQS?fDA=GT&S^Z?vxMe&et@QSGoD(0jSB42ZEqpIGBK;9WR-WQ=o8l2W)(tKeL$=IJ3ZD6osMDH1w@m_0O}1M2Fj3hi%9a;Ulcb#(w7g-=wlej1@F@a+Z9i(7WxOU>_*C#Dtg)6gaT7mnG8{WPL~Hl>1>6Fuu2bqM2vR(zR#8kgmA?b~cUvjTq?UT2=y=Gz(1DL5N>{Y{AC^oKMDH=oSQBmEKf8yL;wGtia}eC_zp_+kPjRY!)UkI9;z_R1Nd(Jg0l=4f*jX+@Q8ecvR{YU>S<%_iZ9OZ78jXU$J|AAm5^6R1zDevzlpzry9yEa#KaITb&LcWJKG$WaM05PTDbj2<!Xnoyill&`0H<u2m7jb*cy)$~xiN9HV7OTR<bKkH<GIqIJOu62;*x{Jek)Qd(c>TgeGmBC^M*F2QFog-<!4|1!K-zq>^czcAk_XKk|6x51l$Ns5eW0u70Kw@AAgwfm9H8dhN{hKD1%gE>es#j&e0-;8iGisvhlq&7H&0Z8PvMA)}F<V~QZ>iJ@5uKy-8%u;=6P9y1rXwmov6yaKKn3Ia^$TEH^t%EqtY_^{ln^AlRe)YgHb9SJeR$;j@lpX(M`3uf?4LsvmUCrTIYa&iV%ww98Ri!fT-AI<ag?limFD4_AJeyu`HaL7G=+CFG-84g|zg#~nH=shel=mTH(yQ@fnD|H=k^PJy_ww75wmmU$ufFFAg2y84^=-<nGDjCLP@Yk-e>+R{<_on@3RKz*eG>R{WcRGLz-8nKP~eb_NiT6*y?zJ9`Y;?i4+A#o6~t+6f%JgA_-MHhr4=VQ`s)ZSk>w5&wUtiXbaZ#0@=;R&kqobNA$s2JR7PxUClWHKU}YJ4E`PNzg<L9EEBr{EXpSpJSdzem6%P27%|?5VC5-jpp=Xz!UqrlgjvbZ~x8O;U_2<%lGqN@=+GAcHN+cc;ri^%1yVG?Ee3ZFw|IYyU9vX}BZM9B9ScY1FE~ig;Th2e7TCJ-_eQFl?L^nl*fsE+VIPB|^^)wI%TxiC2tOw#okX=zaK2W^E4A7F5MJzQjg5v@_314B$GGL#m-Ai=uvDd7lNN6b_S{YlJ_^wn~ECI=9v5A{E3mVg6+&O#gJ+R;-p-;|7N}^Z|V$94V$;z-H)?T~PTvw*L*i1j`kUC<3YmR(vnR!H5t|MXrQJ>=b4VPF~;>?(#bmFSe_KQ558ti)gpSj@NmO7$>TXb|fp-nTYLnpYpc+LI&_ckBI9|yxM<i$rqu3R8j+f)9y3Sp`)f?U%h`(h4iPVS^~J~C7Bp!07a)hQYk001eW7E4F=XGi$3$i8>SWQLvGo>++fW6Go+Fd6mJV!P8sRTzqut_Pi!yXV{*B%3B5#=m(_gxy230`2YfSPB;bUer3hI`NLCb#*Q=RCXf_B8F`?Kr>wW4C<<L)y=k9i+K9TDSiM`p(+{zc;)=AA%07+nAp?_0Jw~K<DjM2DhV14Z>aE4KL(}1L!zgqidtSMh3C5~9<sinCG1%k=V|HfP2!iIdf45j@lB8LDN)in4<9iX(rYvyweuN3kqBy0;*~uSqDy~v2@7`&NB<aE9QLw@V&+X5?m(klX3H96fpEPD?#F`(FFyShw8d@yD`)15-@VdeKs@pl1$pC_a|cN&_XI-^_aw9Atjw8!!38XOoV_|X_V_RA<<?=zc_G`zgeqhr*UssMWvMP=At(zw?)4FiqE)Qtat#ed$+kg_S8n<sN{a)z-04_T|5^2j;~ohT*(R{ABxi3m*>m?<-l-7Pr-wL{@KQ|&l&mZfa2j!|_cic_D@e$U1lK|NEdphNMd(;1={*V&(QdOq4u)xGnO&RzRSNOK<KsxMwBVSybe8Y__J2UlE+yhp>%-M#P_3ju45!WZR@T6@qe<{{oyNx>SBtzu3mP`Cd@jg=ggg3{M7ZN#C%WlgAzeoYjX}a%Y+i<nb-x$e2xlK|Bpc}7h=f`f!cOb{2iG@F;f4O>km&@egQva2$X2hV>vgvjCdmGfV}z}%SE1wr6%E=g%fr4?#KG$p{+Gq8=b>yrSk&lV*+TmCvn##goCwFQD_<)ECIm}GEC1a2Awp7!xyn3?EnJF@4KS+jW6!quuv5_>Q;e2OQC*pjwKe$6fgPqhOUw3pCiF6+W`qFXV!hNBc(VGbO!EIc4>#CX0+g%UR^RpG6k0#_0w!xgx=knAxv(9ovX^=XT)q{dRtLuLuv@tAkgAyc4LLG5L^8Go`s@=bV}QsJ673OW_hI#W+*dNo+QpUTv^kG9L%`vJHir&TZtgzQ0(Y#OqH&4jT?mG=uL(^0%ZV{}L36pq9~9}rUzW_pZJ~JID{!niuEFnFrha8T-lL=py(s<Pa#GvC5_#+W5$MvOP6eb$%f<35kcsZj0GxsDK}>2YxyvD;gB_slVkH(bnwsmAQa#TPp`u|Gu9TNem;hxXCy@ZEIS)k|eG<{=>S-S!K7@nc52W_x#{}-m;#iG<M4c%bumx*qThtR`B$Su1KnRXjg=3pqukHas=PmTGxN0u=`r^sPDy}lf%HiS9<~>YiCw7(xR<WE_A>`UdDGEiuZ&a3`C(AL(JzMZ5HJtL<8o<SCxF;bZ@hVXk_7^AVr)a8JFp&C<XWqT%F;n7}`QR1{^$E}92wN+%J(6)<n>Z$@Sx!8&>NcD8!w{KU3z4bnvA4;p$6djr<`Y;d3d|VR$`#g+XRwFBZHQuSqEx#onGa$t@vMTT7y(p4#OeV6JT#U7hRHmDbOGHBAld;W`yP@4{y&fU8<<DueR_g8ZYRjUM1t^NOG}*gtahZ`h~ZjvaXLU*H}x72ytVg%qW^+-PdYXqv2y$gm13CzW5PQRzp2YsoQxZi<VTaL!)X9;(VZh2{28JEh9=D3Pzk7`2uhLTKb1}@TFv`Z))N?KIXvIU<&7u}3RbA;3GIb-ZebR-Xg9O%x%x)7D<SPSz8p{%4LJ`4ng*mH`7FCd?K1ksMI3sUWhKZeiuuVdClke64viJTwqe^X<I$vg8+zC1zXL2JbM57}k~4L{^EtX<n%Cm#2j1@yzm#4ScN`J~#1HK6F&6}u?94Ib5*H&chp;$z07vQY%d_QLFVW|xuLo>T&>m8S?0}hiYI1SKUl$<kWuJp65EkO)6SoMFAq&g`;@2JfrFc^k%R%;4h9(i^@l=^9`te(#eY%;Ayav7{rq$r)>b3z7;8>Y0SOSxbIv0{ewYHvGKMJS?2ezXj;C_G|uwYjo!K-PWFF-&bfcJ{QDcroSmsIBAXg9x_?Q>!5a}{KjN)Lnta08W9?hIN6x$=ogWfZI<du?Ucehi;p=!z#RI8N~Q5=zliH<H@t0imh}&eiY847Fqg`o7fQ*mbIlQ@-{uJ0^Ly3Ld0VTCW+OI?x)b`H~=?*l4>CT%A)Rm&@!ro#4U-4O28`hAk@lM|a+(jTF@fYNsf_;B3?s!BZ_v3p2?=vr#9LqqjP-4Lp{?A59?;Sxk|hVtH|S15>_#1Jgsc)`Jw83u2%<3vrs!n#0`L6M`Ue`}#0ix8~Yv>&n~|4?NTZ5&p`W%f(`m609IQKDkbG@QK>FR6*LCT^HJ&(ZIO5&^Am2V?sA&+saPaS<3}wf~q|-P&5fF==}5u9++~wBthbPSLIOsf5x3p;yDNHW9BU(DUgr-!8-Ye#A4<@_PN`8k1N6B%mbtY@cuab>GLsMT>gVW>Y%<$r6H6hM|i1;spUB+_Eu6D60pQLtC!^1N2)qQ%88a_TxqinaFgF*V5}`5=%H3K89o+}&QkNqUdB#Xnh4Yb`RPsU+Kw^?cj(TqL*fC%;s6?gz!y3ot*8S4HUMD@YXSg-Pyj5k@eerCfBt}nYUiL=JW8@>k#{yCx5VB1GMQvbDW%Bmijg*(RR~0NnNI;|0b2ntJH7g7G^v`G&Az_*?%c`!>>pC{tgSEwm?zsnB3;cU6Ehj%Ygg#3{+Zv=6bCYXuKqD5$CKZu?z^qIBaRL>@$j*@VGH97^*wg@Uh4_V;MJBrwwsu>g@GLT8S-m=3>Wh2erPiCs5FUcqhSdYV4jF!)tH{o-Pxapyu8raFii%+8jGA%^;O+<|9InT!r%B|+8Ak^qQk+q?4hs!zB<46gVIR!5Je`DWipeSNnKXYUrkqTh;5!@50xYAb<7_99mdp(szS7VJecNwIpgEln)@R3T>Y0M5k{3-8a`N0WAz~|v)D4M{Ud8!cW2jKRtF);3{_ZU65A(4fm!?}^Bi{V*U-IRD|~M~`2G59!9zuXZ5<3#-Os?c5&9~07gv?nWBPkw;z&WL93(mu3z9dShncR;&$-a;J9qzbevBsEu=0FD6{0alOVy;&x1D*{uuf~te&3wtBsXM-P@@S)$ZD)6K%2;;`!sH!OdzJmVCENE=c9FAyVs$+uLxCyo^R?i$VgeAKCHA4*73m?9kvK(xB`hl6cGZ7PkaO#2%ppF{TZ5ltNj&Uu!7Ae6Y9^z_&V8N^DGUqPH5(@C_WNcf&~8j@;yleic`fh>-QCwO>7;E6VjOTK~SdIvJgc_`)nZ$^c$a3-%CI!A(1A#$T}WO;^Uxm+*oof!VFtlDcFQI+Gpb8lTn6kwM*}$v?XEjzxlpC%23|QiX!ufG|FaOgy~#qGML80I=yGT+~b&+dr|YstAld6%C#5B$nuq!iRC%j%k6d2V6S2AjLR?kVl$Dhng1Mne`M6%0aa95meGfK{_?r%$JpH)AMBG14v-QF$tgmKJJ~n@-(q_|f(i|kT*KELsG}%JNlbE(Pvc||P(aO)W8BvN*WJNXnM67{SPw5+u2#kf^ZVqvD+P!ct+%RBGvo6$eOvPv-x(p%Ym<S1K57w+$Rf}?Q{RWKFEYcYU0GyrK_rwo<IWkM9lpEO-qnGuqXhl4&*gWvk~Nu^Lm}dP|MM>^bjQwD-?`#&GN&5X{KMM0u48BCzE8K(G@dh2^SJ&0xt%KezSYX(!91{T>%{eAC$FVkfw}F-@-y<bbpk(fD4+w{CqpVCA|4_lmWU<ttDRv5Cr<tY-rjGI&U^c*!*?seq-kuRLKWIYDGP-x2kb$TkV)W*R$@R5$M}92kA%T5nS0-^?{7k671O=vyxen`mvgT_ue{vlC`4c^iL_w};dh5XB6ak9g|VZ3K(P~&kX~~@Q&rlkzSZbsTc-WPs1_wcNruOp&_o%J=6WWkUSUz$wbRuj1Xh^`giY`|_+I+JI!kS%V4cuMBBN+m*t|?)(!@-L?Za673%ZKw-CR}p9~Z(QeA%6<>gnBV@*YRbb#l3iLtRoSi?gIOFqTUyl~ExPP{CXmfs<w8xR^KyaJcI_xzoiIQo&?md?T(a<xm?D7<Zj4lhk#gtOCy@WxCeHRWuc`aiJ=h2+L|%*wPq_jxeMM3yGzzivS2u^&((W&A?om7gtHlrQt}fI$14|fKf{c27qa=tK+0maZbY{1!75oTu>kulmthDDXEksSS3qI$|_+{rOr~OJ{;=9K}cOtBUeF1lmIZWwvKB;#l%Fz2|!&ajglpGL0M3#l$CLMkh;9*DFB6Wrwr^G$%~gVKnceyux$~eP=wJ(1s4$_+D@m;n4^x<1`HZHU`QxjTjeUCZJSnY9LrCrk&i1R1Pi%F5Fil7rZM=GAQ%C;Xapz;P{F`KNq`E5wlToiI1C~ZG`L8VPF@#?4VMF)2L^+R#|h%ZV;lK!6_RO0WL1zNOe3etC}dR03Ik(HIY!9r4?WfWBer4D>ALdcWvqJn?j%>=WA~Dkf1&bfWX}XI!m>=IB7%X|I|qrasALi@cd0uF00M)804NxYM}rcHTvd};+XHkY%hAXXW%bA;#xf*_7-EDN1O^BIW)J`X1W>%HkL2*@qt1>9X4B6fGeEYt&Ib$I$&!X#|A3}LpC^i_ik8C)+tP2cP`1fDtYYv1nmq;gomAZ4K>bOFRR$Gx!mM(Hsx<`_*KbyyVgbASSO+VoS=_nyF&KK5ZognqtSp#Azl0BhSE7zY(Mg9yg{7AZ*vr^9l7*ab(sx!CjCOC<qn7Cxlx@-pEZ2j^ypT1_m<uNB|4P8R#26sz2LuYwUqk0g#vk5^2PQ$l0w>R@6UO+yFOxa%Q&XB+{-I+SRMbFPgjMEqQTRe`emcIe3aEE28@)Ndo3*q7*!)xq8Y$eLb()Ajj$nmEm{mkqdSD>f8*-{Kz2obRpUbjm&=w>L<=~AJgsuKpeAE;}R`If#zyj4Ma8T&!^<M2mVFo3aPkKP~L;^SGz<2{1_I_Ova%=EP=k_X2FDadggmm#6Qvp(=ULj^(9CBCb9A(P(VMQ3A)CG3njQu20>8!ts$~yRLmJM(vp=F{}qlB*hp?W`x@y*DD<1e~G_7gG8tper)zswX^`<?1=u3dtXx^_NrJ!o#H+^K`O;WuuP8uF*BDeu2k6I1Bx(-{~AGVA!;2Rf+;;#nzFfeI_S7)(MbV=&Di*o~!7r4F5^L%9T!OI)=zjB2W#ZODKXU#?FR>wHI22X>_!HPMCw`z)AkJ-V}6ZuOr)MiD3_&?b6RK2$d<waoF;aWmWYPqTjJRC=)0N;WMb=ByQ5%E1omNl;1XCI81jLkaV8GZ3qZFVL!=qEKczj}06Re?i<CVP@P1vdYzFSwtW^fYC`5h?u@|X;lo6F?NM%mBO^;7UTn`ZQ|z`_WU~JFk*!F-vF`m!SOMJ<$FlHT;c~XLrb9sVVY#9?h)942qyy6@)39rMiGgDLBoN*OJl6x<`B+ISMYFW`_Bs4Mt%?uk=H>BLQhs{8nxH8z6q221V;{(5Z*3}24NyVM^<qEvN3{g=AaBrMFI7+!-yEmxhPLEA``Ci?S#bz-^flY6<W6FE)VYwIoHaeVs$7?T;bBJN0;iBit7MLLE}{by3bq^)TQeq46Nkb^WH5JZv{)2Kk>Pynag6f%zQ$#Bhx43h5^;q1FrR<DgmLH4#*X{mw|0)z0qMpwy=bE?HQquL$@Ua=#S0bC!oSHa^*cUFL%V5D(6%7*Vu&#J|(BailG`&QO2m2U6>A^74BP##F%hvUcLkk-Eep+4eOoS_ZA=ZDi{#G?$*nCZ8)37APA*g!4JI+s@;j2Q<wzGNpflkhayfUrKuuGT97_c*yQo9a{{#v&!GUXp)n7k8xGF}9<Pffh6Tl+um^x6Y^fS+b}+{oERe7`11wcwB{i3mJ+vx?ouyC<bO?e?ZK_zIqq<(GBV+{4B@I0csxoBh#@z&&qqTtQLa^HHsJ7{*yvTXJ9SpGg<Xj@Kgt%H`@nlZ?Cf~v`pmvSedR4kao1P}p|Br8Z&8G#_?2`UoSLDQQ1t4Hm4sqDDA>>@abP5YYaXQn38qoW93AJp^{{f@+SxMRU28(n7O1gh-GZWVBYBg9xj!iB9q6}6?QkImo0}}6}w7wJRvTMFToJJkEj`@LN*~-59yoqvxIuH}41%(LK;{RG0XUEHOGEx@0DpI>_ewQu3IA-vpFUwChaN?;@mqDTWtW4-i`Ui2@%q_<xhE=$_OkI}lcK<qTQo-#in+C0%qbt+kRLwt4TjCn-#XXxP%B6STK~LD_<n`EWeoVY@WMdKyT2-}yY~N<XMig!L2v>7H+2O=JyPSy|L?N;v!DO|F0>9*K7!42dO;wI`erRX+WX$$MbOGE0PGEL3%;`}%-SY^ARKp@d>bDb^lPw1SZaUI)VJr6<yPsYEDOwv|A>cz{0I_ra{KXQMihfqX2az!~8UbgeBf&1Rep@mc89;`Fcp$`Fo#)+fgVP<sEn(?T1zunr0DTl&$@k!E8SY!YPI7<Y7}rsw=Syp~Ou>7>H|Ys1(#V<lI_`?a#U9DQA}>pi!14y@PxHs}ZO&9XsALK407j1YIj%a#LbCF_nNX#qx=Irm?W4E20bAOJQ+%E!$xK-<dGFI1+H2>WB4{Lq(~%W-+e;@LD9MEL;h7?J=Wg0iz~>H-q>z|1R-{m3-qoV6wJm(BL1~Tw1vN+5XRz!}%E#xL7&|040x3<L;0~(O#+T}<-r$lRJa{=yq;Omm&4o^O$Pt1~Dm!|I$8Srb?|=bQ0+L{^@yzGbs3)E?sdBtnoOoU^7g;|*J<r3MOXM)0hlV+dD6hezNp&ET9q%RI2NZZLo6K(yL4xj2zO@<=$i#L1e#FheXr3(}SYIn$-90>4PDFUur=H)3cAs~%l)_axg6LCsd9bpO@>gB#TlcHYf!gYgC6t*UVUYMuYFVfHEsda?ARf>_VOWP&4w)Y6^iWI<V8;Ep)7@vWLOezPillDQ|BD$iK2KCfUmCdvn*$ik8}%lVU26KzUgi`yHWBufCGe@EJGp0-dNe8-A`5yTs58_T2h4^;2Dr%wd!fxfe~8O@`@|P@Amr#iI_C*&=jWHUl_t#9i};&pQ}?4g_d5>R0aH}TSDNXQtP4O?(s7@LP;#9ZRL>vY28i_3F4LG0?Xbf*c+;+q9Uy<5e<3q)iJ@c1lkPMxiWREWu%l#Lm;^ik{aY6GaZ_BvaYwZ&;7fHyxG|9J+D`Wbi=l$?*`G?5Q*0msGT8MD-Z}pUXcK+5T7#*LtG;MLh!zt|Dko*sivmS9B8#SZ*wREJ1fR}9Hn(L!VeEmKdJ|@p^k4CU4dp}I!SVW5GQk5%*;h-Qc7ZW9H=|=4t#Qifj)v{0{I2!9XG#a)@KJh`KX8+RH-wDjcKgX7WhSL;j%3I>hhbQ*e2e_=%YZabyc8M!37V5pLT%#{mq}yT*IT<_!jWhz`YX{8+?5zIVt_J7ILj;MX1D%CCzQM)EhH{c0%wenz_=c~A;Au@k#bO0Gjj{b)1`P;K$c7K5iDRliMT1F?U?j}8eCrTbNN`qHTS|<8dc%342=*RCO~}#na-)o9_?QiPyO9(y~*xCH;bW@{g=HFQt|4!8|fF<%5Y=h=!vY2l7PQus~NsE*i>CL=2<7#M`JBVal(`Vrt-I_vUzCgaPFworQ7^9m)L&ak(%79ObH?~2b^#`1CH<oz-FGv#fsDb=)RFND4|yCH`^TAqn2NVrXdcM;hnQs#!44dHP~g}yp#BlOmmut;MjKo6Zo&+KH{0k$3D=YbSXKihbtKWodPl@1Bk4P_52xP1ZxYp;*29B1!aMRQayOY`&5A+Cz(rM7v_ILM_<SGQN3RBY*gJ(RabdAGHJs{$CsKP0<;|{KsvMKiE>CM!oeG-R7k^V_1W-<>F|S>1?K0)NdYVO-4*Mw(*w2ItXR0v>-1R#ltAUiyEehyX8NX6hM$)QDf}T`G)%GTS<mbkI98vL)bdR+U5)m@cj8j?Tme7hf+AgeXK6V?rkvu6f{w3Uef6PeBC5xcWA8^m29LqjhFvbTks_jJ_=%c65~~S<+_H<(oTZdL^<rsLMB;htFcJmQJpuji_(7t5z<|Z!c#n|h8MtED+8$4<eEQ9fz0B~p@=7&G083w#*`HdSBY9H2wJc9!mf9YVf{Y6eBJf(-RU+1T2sa12LwyIri$)S#=qN)>I9y$X>3g5iq!zh{y%)W!02i6;iER3KbsMBWtp&x)xJhqGz^~X0EbJ~SpNW8?{ya$saO|_7FT`TB<w)E>YsDE6IyPuy3&fcM<Q81UJ{xP#6*|HJ?n)-4xlGM#Q?Fhy?;FoG0?FgJiWnbDkZ^SGp1H<l<b#aGu-A}byJTjkXtTwCiR6MvI+TVvRR;uk=1<P{L1tyyhuy+;P!4Q*i*IDwy@(szQh!v0V(OI~xa0abYuvBV!LqAX%0Xe)s&Rs7FqOD)9}i>^rTy157XBm_8T=R)ClVWYV3Em@5z7x3rUWqX?R4fBaq?I3WN~w494aPr$;TH7BYha0@jphvy3V#J90b{!P$4lWEpKezXwnwNf>_oysHGIy`j*;NwgJzPe{mkd{oOkg>iGnOx84Qw!#+%EhKqr|<Bn3uphJ&U9h$oKW#60KwT1+QE-E#E27a0=Fqr|biA#SHm28!wt=2Q?vZVmmqpE4jsIPEaloDzz!lkB4);jz_bHCz)Ri`w^_{zX;w#+=$&F|vGk+OH#s)fGLh<qr0S(?=$j#zBlUn)CGVrn2y)l{cg4({cIz`n@{;?n%z>v4tKxk#qrY^lov4oX=GV{DU`PWQ;A=?0kkZ~OuY$1&nM-5?jmH%!HRYJ}d(F9Qa?(h@R;1}7fOS9@$!ba_lw#!YGR3W$1LGKXdZ{cs}rN<`oIGe8Fvm4@qN-YLPgZZQsSQDuPWSsB(D#I6mD?huwD^93tJT+LGinDs}-abIwqi+EBj;znrdq~lEpS{tGE{v!MjHkbH~V<&^3Buf~~(6GypwKv}CO+V%@&EeIl59TL2;m2vkOe*Ji1e4q&0a3{)dJ%Eg1Hb>Y<3@digOYdB4OFD=?dJ74COudkrhOf|H0935+xOr8qeg2R)d$O8svP5Tt6;_}#m%1p#z3MFqs_Jl4+W-aNkpnI?RFIi?V`#9S-7xZ2L3}n+JVwsdx{$-v?^WocdT58Ok*LblS;zf=plo}jD*t<JfT0%yRZK*g;1HS*NP^hKr2F5{=$YywtNGJ-L7L^YZMSoBwHAx(~RGW*Lj)(E6GA?FR;L5%uxxy%#AY98B79&FWVxDRa2+h$6FnL9@*cdR=jt>#Gqq1y2a(Vx#~ogmEK?2<@?%Lf$?whu=G4!gPw#WM|b`<YS&;28weL8a9%jib$_jq%OFwjgHHTX21+M=zD70L7-IN0RFaebax(~MZ}l&tx^Evd%h0=5j1r1a;kCEax8#^B7ZJ|`4oAxcBSTLYtpy-!L#B{`=sA4zu3G3}MvBN#ZDk!aWs%@n0|`sadWdBU^)JnkaoN$(>cuJt2ee!<1k{z$&XgGOyv$QFnF5jqylyi{<W9BkADyD=F*l71EEnylC)aY?QKu5s800=_=^c1~m}@Zo<fJ<}l)QaiEMikUf!wlto?qYDvRDGo%XSbQxpvPN;RZn`yjy~B3LGIY;I<>*o61WowES;yXR>3(mLgTYVOM6&R)5FnKN=XenqpI#QHrAY*=;^UnHXp{oUat5n#~V9Gki$lUkd)~8nmljePoVj;ibNe>hUHy#48YKM8C{J*><IjPf33o8NBRidHw~nCN0I3L8j#d?0Yd8lj-bWmYv0aOMl8|Q|#oN1s$?hZSP53>X|!zO`#!rIpuNw74cSVen51<GysdH`o~r$<8xZ&B4-_cLp{y4A`8S-cZd@aSm~<3i8)phe9(lI;hVzReW<WzOs+tSOfwSq2ny}Lnf?J?NlHxKj5T;j?Oo-s+O`*QGZ7?AzA+9yStRJjDMKs~l|t)zt;D(@{jN#OVk$p|cg0>~8W{i>009-dRgrRBOMnKtnnc}2z*;cJ9XzjO>#Q-P*cm=>z=@W!aQOE&g!1x!8(ryE$4oj9>FE3Si6o`lzA@Ei-ig=?`t;dtSc&8yuwJ;xH*z$Zf`j0s4(p2u6yh^TvgJWe>a3)Z8|~nH1lL|>toj#8cps9~TAyw?i*XdWr6N^8js+q$nmE@s{f86OMXX+D;r$_f?LXrcbd5tqDCA;8SLcf*ZV;M}29rzL6fm&-H!MuJ3@Ch`iI2F3Go)VHK+LP0XKJ4Wa~`Dpk!kgc0JABfa0m(LLZg$59B<vav=FWmVpgP!ckb!(bT6hMamN@;On$GeD2pMA@_w%mWa*U@sUqra0JT-_4;E!Jj;6%rb{ZaBfS<Z8q}ksxXM*MJv7rppBh)OpBsX#$MhWC>Y(i(v=RSi-vXS{eM7OHG8up<JZKM}iVEdpo(LY$K)Hi)#3KM&tP+EdKw}$8T{^cHk-^(fGBgTvgFwYYuNss9?`gLQ}+Cq_*<OMq5@_+W33_-_YO+liwnJ&vz?S|Y-mc86M;vQcPuYNDUl{xyeN|hz)5r5qRS!cHl@&Z?vKP+IcG++B-Ak*L2CwdUGBr5nc^||<YJZrqQJlb2gkMdjfii3W_&&?D#rcbFbnS;r{dvn<&oj03NB=q~!Pfq`73ixyKP5MR*l)(AAwwb3p#(WF2$t>?rcYaB9IgwECO1XKOzZk_9Xx6A@Jyw{Fv#m3J9iyUh25TJLAw!q4J=3pG#?}cl=`_4m(R_DKp4Rv=Y9-Et&O0^)AzfbOx1u#nX|MtJDV8b-YH20ca1Lf9l8KPt0h2>WLcW7GQs<xI9&h0$TW%F9QVR@yUACn>p|?=zAcoKmRYz>su_OK;@UnAQ7~)%xgHZi)DvK{6K5zjIW`LkP4QmKFeiMJ2z_vc>Iowv(&m)g}XS7;_<Hj>CKJ-_FVu>iW3=cVW|5%yI?^?mNUDKDOsD4SyJ6|C4ORBJ4-Wj_a|2vwmQwK-9S}*21571y}EHw@E86D2Ha#0d{#g?S9myH@$Sl}3<DOS<+?oAoi)slwhy?V_K;>(3K1BMW=SF;eq-?R5i|6en<G(L=Vw9Ce>Fu{?4AS}kcKX?!y8K#XlY$$x{4NcHndC(#)BD4#Q^#HFIdSFw8syC9d5)<BfxeiG(Z)@B<>bxc9nU!-0?Bw$3b%Cg+eOSViL2y>KH=`UqyUdH-8Eyv<l9U8?fnOXw$cEgVq@uIXX)L(Hs-3R6lFjLozVrps#DOwo`VEH}7a3z6ZvA+~#cep_a^3ij=AqJ;DYROu6~t_)`SAzbD;^H|<C0WBwLjy0ETA+67f6?IZh@qOu4CbZ3^<#57A@kix;vlz0Pu9f;+u3fan{$AhX05Ta6FuDmCZIl;*INcn!6>{P-_S>F)ZRQK^xQS7vJtDxx*}}T*gmg>?g8}%MQJ*KJ3Hke)NVnwJjUP+h(K${hPBn&V5{jH;RmRv*Ra$A{xH5F1;Bn(PUCaj^fsuY8{kW+#~N`lwFlsEDP7Ory~>h^luR1+NuQ5cZt_ZaD0&QF~~Sly&9#+I@ye6f24G--i5{OGV->fbpsjbteAnCsqo<pLfE<s^V@RRgBJ8zp~W>;!Zjxc3q4ZsTBaI^@NfR8yTlezc=0#byAHLevkir%ea)7k$go_td}gI~&SvX<MS)oVs$YPI9voa}Gwnq7@7?+%*NWn^R-jkaw^mkZIc5xW60)zFT(#BSM+ywG99Lh%gtfdR8?7E-2cYydL4rK3MK4BT27<u8TdvANy0R=_{XcbZ6(LMz5(84DlEoE9W=7Oy%6tKF`;?B}W)bevM1b@nPQ{AZLA}DOP@<2Y56HwbDupzv0E%GD3?)!?mIE-;W@aPbx&qlW`Uj=PqfxjdKbd5bNhb0(c?&73Mi2%B0jL0`06%St*4DWmlH-dfCz|AU>#-ruefo@ul~a!E!54kRKa6tY@I-ErvV??aw@N$C+1piLQW+@dqQgZ20wDy*jlc#0jxvi7G_nXWpoAPDDmGX+HiU2pNjPS}2@@o4g|TAD5ugIbgba)Z8wNO>WxO~7hJytNN*fpw9zf723=0Vw^x^_T#)gK12p4K(U@SO=01lZ8V@HUn7~v2h0VWtppimGYfrbzS3I`hp&I%J0K%kgF1P~ws1PV4nhQ<PCP;6u*n4!?XV9>w-iAF;e?9f5OMb%+dgW*Gk5#+c4Ar}|uqJ#%3-HKDSnX9FGB*q(&cFLUJQQc740C46v<j0v$wJy<qU9GQ_eo;w$%_HW`Nbgq2n@GqHNnM2Ix`@@+)h(CX_F`lca!K#)=;@JsSH!eQeR!0*Bxb#0yT3SMeyBpJ*_=ny`B=t$ai$~X-IyZvkKMx?OD4$-ho+}U^+-uN_aOar)H7CFqTAJ0PFA|mM64H;Oyp&Tr5ciT(&de0@0d;Qy6fVxB+;1VOZ1@)t?1PIMf2daXEKMx5qibFdnLQY^VWETCOMOD{F5x+<mTG^m$|CET`AgIAu(yGbd#i;FD<smc#+oRvp%}Y#BpCzp@@lly4)(N+<npNeTPD%OI-E0T9sDq-l|K=E{lXVWlB-sQkAsH6HO@OhbMH0awS`8h(wopy2<xmyEb%vxwa>se_x@JBu_`ALiPI(eG6I$uQD<sxAW<rpH%qzXSL6%bk@*vY=0wXp;>RNyK-qYyPlGC5-Th9VX>x;=rUOg&%bU~b`^<4Sh=Hw4<gxznEYybl<)XQ-MnVXE4q=IG^v&>{*XHJ)+@u)=5>Y-TCK>^%9uq>Lnfi2+<(JkwcMMzBN5hZNA+;~57i{pPu)}*@pO9>Z{fH-<TmxA^f=z!(cIi+9yF&~YV{mFi0ENAw8zVju^;yD9rBN}5z#p4SNv38Hp)z0aW6tM<%w}l*DVs&<;6(kd?9*oXvjpniLR)0RoT5O=m0aq2w<4Od?x65);r=h6avhV2A#vGoQWJ5L<Ck4$bufo8xOJ(?<O@a;mMdfSNu{zz^}ZvzMC!t!gdNl1~NeQHZL!t&S6@#Y8OFmn6E7>8$!2wP&M27cX4~zhs!__yT4{K&*6DdwErsr@>fF!L&`6Fa6HmiRjvpB$vzus0>kA5A~~fdY$Oy9hpz%owS|W|A|;hlFM3}ING}a3zVa+(QW~K>x@aGWf2Z}|q010O%wsS2A$Z$CTuIkeQrL3`NB4Lj!~@CQGAiOc$gW*l-|<XU{(-<e7~yPqpd~{wo$y(B)zMyd*_V*2P-25Jp4Y4f{+M(*Fy4d|&}xUw00a}9I#%MRp=0zz<*@Q)gJZ#DDv|*a%;C%Q&0a3VHkME3gbU&gye+<55(1T+UD#2w%SLJk=8#*!-!73T%Ii_N+F!AzFiPUb@5eBNIrxS`whz-yvrZ1m#?1%FJ{)@dQyMZ914{eWH`@2!a#b=q_~%tuL=pA-^P$-90YeYxs4?!ZriKE_XpK&J_!&jtP?xU^!UJyy6hBu!E%R2h-x5s>=qAx8F%6WY`=*#m31+e6Eyz8VDFIKQZ7t^C4sFYuC)s9D&t}el8fBX`^#HCqW5;J18RWmA9SG!z*#IQK?tm2C3{m8Q@%aYUJ=jCym#q{a%fPxNC;;{Ch#f&b7rAK_2v6RI$P*tPnT329L_ta`O$}yr-v0?Rw|p&lzj!flDtkd+RoPjWddSk~ND1}`H#sEbEIlSG!=02c&%8IYYKb4sQb`MVty0dv*lT<oVa%z!;^goPk&FWg;N?PCaS@po6?P$iLgeEaljkOS#k<6lX+RLWR)7XVIMCVPF-VhDbxbYLTgt^dorr|x!&ooM8a~fwOx3{+!*<=l$*o?+#d(B2uwo=6$*47K;k-8zOf1`BLI8Uz!UrX6u<_||koKGca6mkf@yq7GE-$=1^tjp2x;SMPD<~Iq2FQgri_K1Z4EQ}tb8@x*P<xdvKE&?>x&e`ZN(cwxcR0bD6!NPk{n7ubCNy%bRXHbO0lg20P=nLfS&nXML0Y?g>d*%j5b}|>OThv|ECMYb7RAx(ut6T$Fkx#9139~}@KzShg2QN58>;{Ven8`wb(x55>kE7zeg!7%`=T!5F-R(+63ax4padf3bB1<^L%v&jj{Otx<i7-p{)_w({~LNv{GVwAO`y3%6Rwo2pPRifD5!clj8_;ux_)0CaGn>`pA5YxC|+W#K)g(R-V5G>9--0D<Ej!pAOx$O85j5}i{5--AUSAh8Tr_6yBhEt463znZd0po@_d+Yaz`PtXI)4l#EJ?Bx2AuCXozMTbVB1TP1edn@3$|T_2AK44?hd8M`&bTkC^AxvvA*_{PrOrPVF;Gg(lnIrH8yL!hw&-^mZddP?}lchWGjbcD%hP@H<n@Qqi@hC{0?ULNsS>+Q41bhJ9;B<Q4?BZwE6+a?8DrGzXxqp$jR@R<}8C1J&p9LzG;&^hAEJ#^P?$=BGK1Z~~VajUNk-t(<d@cjfT2e?b@u2y&4;xutqU3G*sJ2I`IwOTsy5iD&rS(bZJDxGA&b(1OXYW8Ev)71WNYpPUQR{GHOTPW!L3j!hkABx~~1<+-V(w4{nL<|`vasV-ZgK6N|y9g12Qd3ap*+7r95@SH<CW7WOSPbx}ob3#r_e+uvSiDv!K6W!s2jpazO?PpmejXxv$9tpe`!L<J@`4qvzdS0K!pu1ClS<kr0VJc&%v17rwofEY#5OO1<ZzT-8U2YI*Uu^XWrI|{uFPrNaAOR4htq}JeKfZx0-z}@ZtYJ<UYo7Yz=j;8>G{P~BN`Dz@B0(6M+!emlgW2*#ov_&sMG+TUFWHkCz+1ee$xtM@oOZoq)lzdyQ1Zhs13TBnsT>D1WY~hz__G-#hz$S4VqStdF!w+`i3<G4=a)66IJhYRWkXr?WnqeiAB2f?D`?;%ng|)&Zl7$mTT1M52CFJvjHorYJuD_jkQv+O><6PS%l1)IWr5TAiR(Ye!{5hPjL)gT^_|Fw!pwe`qG2PWk|-05Bt;Iv4Yj1ko=Cp$1XlC6+L#uT`R2^lUWZS8A(B}`#X)U5h>|eTd=F0qJ!j~{(RaJd{06PxuB=E1+F$Mi@^t|56NKaQ_%H4yg>hP)-gE$%;pC98ub=-AcU)+WNs!crn_hQdl4S8*XC5iXvVy7r?5CC}0UY|zPjIHeFb&)If)HVJ@r;LmU&wbm6be`%Y&))JbFUrBPC?VxW+m7YlY<DOk!SP5&VKC-KEDuf2TM85d5mGc*3pUZ8K505!;`LvXU*sjXX+uT?tb~>GAu)W%~Fff*<CH!srLI37L(WMX|U4uwXC@QCy$zS<FQb~YJH*^bt+$Bm*kq(CQ<@SD3O>q;)*{cQGo7l2aZ~x<{s4OZ_9H>cyKedF3j>mAxa%rGs+FM6r-$GIXqWBNuV;hCb`=y5x5x<ZZ5XeNK!T*b7Dn_d^ih@p(DYhYnI#dHv5%+A5e~+byfo4<8LvhH)ycv)Lxe!<02G!$wOC#yZB);C%?URpF~{B?1?;ow(0Gk-rK2!9$d_bmIayR&4$~(<#CppGSUEvyz0WzM!CiR-Enq4p#R%*1smGzLs_UgPJ+0s{kW6cRk=XnNz;UM?C=^EiwRUeV|Ac=LdQzl`+sn=d#MCtuQE~xSP3JS?Yh{yc2xTr*O$(*vA(}NU4j}dflg>}fz7mu2pVIe?W_!UyfH+Gkjo;4?84FQjq+?{DeeV}mzXDBL)8x^D-K48JY8O+?%AsM=31LYS*z4tbB3VsML%!Qp612V_NTy(CB7rR(AifB=HaP>Y}oQb7aQpK)=~Jt=QOa}+7db3MDbPSXW<Jd`9IdzkA7Ub`Z%NSG}-0cs8vdwK7*C$sB`YYucmagHUL<k{H5Rdhsb#s;(eV~Q#-OK$rW<GmPl*>PV3a0-1tY=k#_d)4){s%u2ibLTMk0A=SNWX1Yt_!3YN&#xuGkZ!FuS-Cut$5rVH(hj<HgO?mtPW-2w*7P{)2oK#m^&ZGF#-q2kO#spKEIbyfDmfZ@rXfh)Q`ukcSOXnoTORg?Mh*ewSiZF}9Y*emjR(Bq$vkmENZ>kBqDVL%eak-n{MbtnRVDj{W$bW2JKEL=JaNR?hL;H~{QoT`a}#=LjE&{!{crDICKK?qxEnYH!N_G{zo4#nOC7)>9fMdkNOmwq{I{_m%n!(susQx!}Z{UGM~0j-~<FV@I3E&=*CyII~Ef2hSAr$~4tD(B}()NFb(K;Pfi>IrY+Sl{%jtO#A^^vBU{$)X8eB53q{NG~@2OeIyBH=$(=U6;~K624?5q{P2@*w7rnB<E(^^Fcz9ZOz0p9z<A20<9adVl9Xnx!rf?D*s*q;hR8r;8KIu2lz2PW-n%~ff>@l;xhwjX{tldN;ROPsYzwl)y3}CBjrTSg)^yBlb>p5(K=b}E3R|nH3pa42}h;m+`xX_2(Uu$yepk7BL$>xyaswyJ1*Yc+2$(}<~(uXDkaQXQd~;OJhTX>Py$IcQy?y}nL`qR3rIAk32w#A&nBY;H6Hsx<6vX)?(7HQag1>}GZ%~4pFv7(HJ!Lpv?C;SUrPx490UM_4Rhwry>n|?ab?Ruz*V@s2>TTdojwR-P}EqS9<@GjdKqYV$v+3-3z5|zpKX*{=u_z{zg)WXQp3DfkuF|M;-+0LD#3r+)LdR=*%^5`*Hn+V%Lb3Y@7NJ?A3i+2%x^#{UFH>RkrBVEDl{uV@=V&$i9^D_o1s$ZtILW1dRm5O<{rM!;lAIKrDsPqBwQvk3!Nq~y95s}g-v=)nolLPmWRuv;5Pb2*{!;uUWPzgdqSGMBdS^~J$sFN+@Ko9B_^=;-XlbiTYSZ4qn^RJVA?sEi$c;5$d+YaYIXC#q|xumeJioU3M6A)*D}wt#<Qu}l%<7*%XHe@H=7BB)zx+CLk}Hon(K6@E?ydE2y@)>-N+~y0%i7J<-bsJO$tc=*S9bquSXjM=%dd%9m%5a+XC1xu!oLSME3TA>GEBW>9uMc;8-l1M@<YVB1FBssC0J-ZdQZ}$Y+4tKYZ`B{ZOFcc!-@K_qH$t)`E?kGb+LnDR_Cjq}>FyN)qf7%O;(N@@a$vudya;5y8(40%t=3&6=}Z&V18VeqAqFf^A!^qh`Ggto;wN*-0bSDr@kj)qs;$gIe_wpBXNWun`e{hZreqY~l+iqayO2I;;&ln7p#u&}ykc0OYz^9=ZUyCCWquXt$f8%2>~#g_PgG6p9~^zdtJ+LxJHl;{?9L)h()0=bYe;+N>Ok!+XVvhQ?U^$UD`%fVH;J9o@iie2k5O+oq+AfMsj@zpR>*>E^DD0fLa(|5k@-U~ny&a+rOtgxzfFXu|*p8?Xie_E=`t^>`kz?)okSqUs+HEX^&r5YFV<CAB&Z*NkxF`5>th<|5$PD1r}6<C(EyLU_H8NXy-7tXXH#TzNKOA0yBY6l}(9#+84f;P!~^2ZS3WKWD(!1Y;q@N*a|A8Ce)@dW8rfFn#5#--LDmRVjyzV3*3`Il1qQ!U8bYH&Z;^<X@P+>|4Vp>D`NUetx0I{;<C?lr>Epb1PZ%oig(qXT)PnFxU|ae<y|*3U7X+1MZ3pla>HB4+Gs~p^OY`Z}=iqDhUR{n;ySVJ`jp2eG5%5|3`-nHz_;+^Y|@@0iQ!m)MR37f3Hg0mp;-)_g<3$)B2X93{oR}%4g=jv5>!1?(G)^Fah^<;C+Ko%k9A0Ss4Yj-~mIhY_(O-x+NTYALQu2zZ2YNt5j-ePA-Ts)5ZvPyV}`V#uplvh^FcMEb<RL)jjXWlXd=E9>BrZxpSeLlSmtkhyqxWhvp9fX<JAzw+Jv_v52Fi-e6=IPy#=+4W?<A3Go?S5kd1vE)xjpoBzqvn+I((|G3m&eitVUv{b~7LovXmbh2E|Hee@&XQOcs<R$H}9_ii8utx}8LvX;Pm`ioG8S`~?*sq^apOs5vnVf9(Dxl*MeI>R7skGQXgGr~SvI!l|ZBiSE(t*R5_J@sGCAjFemnp$|p+OX=u+UXByvmRyIVyBFWOHatn=68mM%#o|y>_b4P&Uc(FSIvQcEviLHlh*N;>}enmm6B=8)y3?+Kt5Jo>G>MF)#fm3Rf^OU57K`RHQL=x*?X(Q>ZgUToHj;U}J{mDg|8Brk#Mrr<`S5eD$IkX70*`6xldFefphqFBa@|ucHLJWj?=kFpTzyLlkH8a=igyx+$`QoAIc!BVOp3!$sIp$Exa(ao3xuL;@`{!^~B=`1M8Kq^n=(bPAG(%2tvDn*^pl1(!HPwr6-SS6a4SlXfK8$B-I+;Gj5?Oj7l6>4KK?LID~YPF>Jy4ur|xwSs(M7xIf9xW!)J*t(wrEh|^)-WEyb@&xZQh-Lx#u9|t=zaG^s)Pb_eG|i6IYA~=UlHsGIe2BjV$Dm;y52oHr`4-?e*gaK^*j&5aES@s1eyTsc3Qs$s)|BW8j~0rcR`!71XmQAHW=XFJ&AJ8Y2wD9_oNnu-{rh`Cwp22^m2_>9_uM_)7`=PMt89l!Qo3F7o^*@O@g<etUZ`aIP%c#=8cB9uZnD`=1tnw90gX}VPjrhfyKG&Rd2ji8iFL%@`dRTrLjFPQ!H>t5FNxapSj(GL=D9gGRJo`ZMo~0LXhfBTlBKO*3w5Rel?@=J#ev7`(@0`JYhvIvcX;IB%Nml*V&oQ@Q@8j5W>2a`78FGmJMFI~#gGyRH_=V2Wb|nGi7*eqe*k@ln71XHjCO=}1Q!qWs0(7$17f3rSj0~oy*7Yzfw+rHF$^eIiae~^3xA!PL*Ei2G>)L9zZ*_j9nLC-Z0YI;bRF0ckrYDBY~yulw86<AXl16#=HB;PGrzzq3BoT1nClgaCUK5g2dWJ5-f2{z!<LOczPWu(uKO?$mTDgGf|2Ls#L3}{fT1fCp#TbQL=GiDRk9qz0mpbm<Ko@H#b{6l8g-F4^!!UHlT0Zk*^a26RWZzg#sI?r!~mNQ!mz|p3AxA1k*%VK)%clkVtzK&s+Ct)BnOpgHd`6Kub-n;5|cAHW|K!uZewN|9w!=Z=pNU`=oHb&*uphTdyONj2J<wE5(&@b4xXAS4oMpOpS_N%!4#R-`p5HpHWmA2GHd6&4?>5V(fLmE96CDKtQo}73`;f3Y533Wl#D%0M{V+5s$`SuO>$_ZA{f4mq#n6rKMgPQ4pj96Nh1_d2HBUXkY3sh-3AkJuOZrGBq$>Z4~>{<5>J(qw1<x+^?X5RC^=QpxY;@Ei!)I^xrS;eyMr_$G{3Z@9$BzjFDe>k|EGr$eVdY^<jx40<czK$GcN6VIZ&{3v52#3SZK--(pV%@%ssl}blEgK7D?$zL)0+GjcPY>7#`Y`p~CE?`jOXRw3E_imLPIEq7ONm%26?6$!}ta$!${PWw<$1W<n<^kB8-_X6r;=o5QMJQG``0&mu2j%{j=&-MBtxN`?eYl#~&rs%JWLevr4r*e9F2WDT8ssa~cN`C|d+tLXCBea1H#l&E^F4qZCL@$Cj~Xw^VVL%hOhTpXi@Qn#LTDK$){ST7{KXW2t*!$rJ!%_3OV^t2geI$q1~hcojmMaB)@GaPu99A=$8Mh79%i|eMcx*TR^ODgt!8#s=WXK|(Z&t-(>8Y$5u^M~IFHLMz1`DPZv(zJw7z33z}nK}>mLyd@0=6OTPXt_&>P=z!(O+s_3OJdEO<W~~vsEA6BDd)oySHuN{wehVHZ#-idQnyzg;;CV`Z2uQ>DBy$w4CrA7IADMZCu9g9d|tSL2}mG>5)?Qgg9-yQaBxUL?ryxG0apeLR6wy(8aN3iu)u;}z@S)x3<{iJfB_Bwpg{l_97Iq600$aOAV7#w65;~_+?AXXrJNc_K(xVw0tgTSq<BCB3Id4G!EXf=_y{oyEI<G^pff1ofdYpOKp4R;1X!52F}PrX1QSG1!2=FJ5F`V50R|T^cz^;1I1&ViKwt$IS|ARBIF78PRM63rNebVt2FdpslW6$P;zL3;b1`B2nTmEV5kxbqq#$X$I*B4)#HiASd}Z*y2~`bcd<d;9=D3pzmL*53+5M6=b__ZvCB3d0mi%JsgkE%g+!3L4n<#lx#BwY;uD1k-uBapEGp`vA19Av3kT4<@O=+v#G3f5&@M5d95UDVwq&X#{NkO47%mKm)@K-YDJjyvC7Cv$+&jwbw80S@#-thuV{8)=LJB?p3M&={RPzn`ffvd^<gOD~Mp8qf{5ECYwMozt#)l3?V$$pNqzm6GwL)gR{k`z`eD$%A(FX6+rW{~#qN{=(BJJ}UCZBsJR<+10>(o>4X0vkl5Y)u2ufZXs}<mc_UBH=Ip`(v8%-BiYURc9k8v1V79a)5glssY&NSvpTR3-ac7(~`=iy#8A{)?waV5ZIxirHDcCo(k7;Ad-gf`5+CpzYD({7XmpsDv?CkI7z8kMS>TjY9Scr2!9?9yn^dTViOb7TQ{wFId{!7MfC>v%5SQqf;Kc`Qx4$P^X3%0#Mzl4o(%-?PcA6OnG<lF-e(x;#D|?xOIePVn*6kp_WmJ#CNXS>i85v%%7HKLeCr#Ra5Si`LkWRP$;-VJwC@LW_VBoaT`=c}9=W31FsDB{yPV99Q|g0PX%->lAt*j@%UMoSM_%V9F@i|j2ACE420sKRfjA-*@@d8mfnDsjaUX(~o~pKnrE_;j7#SDP%OnI!+5B-4$pz~NmCHMTY{Aajeh3Ax!r%OeyLJR!Iv35;%^t<4lN1-ct~^_zABl06(N34XUgnh=zvL(j02~|?QN_8B25(USw3i)e{s^8)Q?yhil7}a1qbT?2s=Syogeh478%%Hsbs=vq0$G?CL9znZ4f=fNN~oioMpVHJB$OMDjh`_A>NwZvSV^Y}aIQv06pSMJ0~F#wV+1wW&_D$n{||J)_5lhGzm?XkD9<@#Yt#kY7HiV2q4ZwmnX$;Nq!Vo&(WfC?QMwjgtLEgCh0B%l&a&@vDR6B^co&wKjdFe&tv&cJDIOykrTSAssSBl~v0mHgZ)=3tp+`rXkDjqHJc{|odQzjG{$)!mJHH7a`p;GOWjQ5a)C55P_Vn<C(&vPW%WcNzyh(5!c6<#k{qaW65TA0rVoy_$xxTdoLYXbu-SFUn#kvO~Dq*5zW-&*|?x?Fl7r@0i_!50S(U0!~L>J8z3RXj0bae1`aooW4-I^H{h)M@2syvS`Mcm%-Ycg6Dl4;Fcnd+<CD1z?XCzK<CtHkL~zU!_mzHhsxEQj^A#gsHRC&H8m7AF!3=c!U`v2TB-u?(<$@XJwnKtOA67xwNR1T6<XGBC#I<Q$7U&^k!OWd>hPXGik>KDmE#q@C^${B34|>`;PfC<G+IO{x9Ls%{bjXm4phmka5b>V|Iqd$QYJG5O{&lxSjGy&cA6iH>`d^i_bnO>>v(*bBGeS<WIafxa%y_=ccBMt(}>RJ{9wnEIVg7?9hnv?&b0NZW;&BW4?nR^!V5lWrPi>YH)!PL$tizP@PLZc_$kyw3^2#Qa8y>8;ND)#(9;pS`REvFcXCDF{>P@ZIr9lKu0FpMu^UU_TeG9eRcI3TX0Wl3`K(s4Gh#8))*96jE43umfiP*Fme3<Tk0b?u!KVjCTTrZDJ`l{KLOr9K!1DurmKcW&k8KMc96E|L>?K;{bS=<zn4xx=xvY_;+(Ula>^q-Wf51PR9v-sT$Zz8F+8C*vPZBu&Z(;_Tk;fiJxzNV)gIRHu%F*10S*Klmt#iz%fA(wB)Y7J1o**Zp_xmg+)!Rwjbq|VAEvWC-Wk-!5xbrzAF)ul8AGfu1h+%<{t>!*cKVFbY!FWCI$-T|IkB!Lb}LUc$Xz&Mkq+IQ(I0ELo<HVSw7yx>@nS_e!wxKB4aU!+YOdEE7vN9buSwGoGWpV)qlW`=6ncWL}fTj*wSKv!NmOCjRWn~a=?;@Z%h)H9AA+J+7E!y0?@L3)&cF0a>ExEj~X~BgfR|Sy{CYrD?PCShqxv8{}l!gOY0mRufjK^p3!{;=)^&61Qi8L)3zMu1hgX=C$A#`jyuH8b2z#q&2?aqx^-`5A_u^1Pr1*OevAf0{|CT<pRGA_e<z6+QePMtQT~ruE37wj6R&IYdGm#Y8F-hGyw%1Z!Wp$YVLpCJVC>_aAu6B*zVhce;g(;NL)m+(Ay)v#*v%stGA=R+v@DA_=w0Ou+)LT;<=Gm+M?=74tC{l0k=l{!`HD$Y9)kIaR7rWMSnC)20uLqT?pkkYy^*WyG5Z?7x;q#oKqLi$m)gfd1x8=R9V&<*!y8J_fe|=?a*=#6UpvDG?)J6J*cup~O(+gM8_$caN5ysZ3x^W<e&znfn8OX}?yDY5<f4(BXgHhPyUPaXH$^t{9WeNO7U+omY%*z39_XX|;BxKe@RkvP5j=aaQEcp>s*swo1>TdA;)zmKL6!zp8Iq7Vfi8BL8h0F*48ob8)7w`0=$haycmnvO$j#j~$}k7qHA2(}+Z3s_r!;<5r5{1S1H$E|d08`8L_U^=Gt6Ukw`MO8W2B`C>JlcG*51e66dA}ff%I34UARe!dJ3p?=RL!7kk<2@c4b!xZIQtz%_cnoyCqnvNCj3jHzU^!$*SLiFboh%#vq2-8@aA-^pLZ;IPN-%ok?4NR`XBGT;lrwL-Eb}scID2bHxn($(ZkL@0!LxiQi%4d0h{gYgdca#@Sc0En<yWq6r7uBJ?C~LFj2NnX7$wLLIvyW-w)$ukfiJzV+7Tsi1%<Krh=;*YDSJCNlMbHX?8>V6lf9mR1SixdBjpcBllo!-d_F@l8HhpKG>4&Ia~5KnrmgHSxrnUH0v2fm3sKwe0p_Q{yop%)jy8b}|-oVyu{Dmk-LxaH7<Qhv0))m0;9Onn34M94bZz>CAkd7Yy6S!c7!Yz@_!GjZwa&D&AGsT<m@bN@GU;=s!;@=hoM-$cQ;hvTJ@|AXAC`ilWVO-*Zp2gEuI?AIuzuuOyq6gtOBI(vU1-d6{AR`Ej+D@u>iOPS8^LR;<f&JH-p+rZA61czUUoW3%=2aR1tY;F&bfxobmvtIV|{b_|7M!=*?~@8oo_5*Z9zAA6se4ey~ei4Ff0R4M;kh^I-M58%c}jI0LG&lRcHt9D)j80b~2GS)o#E>9gOG(}d#&ri#?j?~AI$WqFXL1>H(Wc*29ZCF7c5aF!#$%qdoQLH9*`A~ADlK1+WB#JW883&>DFblY<Y---_g#@CBBuuVyDa0afB!J*3P|(2k=vwM+ynRKnT@isltMt6GA{7323N!cEIWUyr-1oZ0<-rWz5Prw=yU-e$fvL9e%1hI8(eaRAYp6S3kncEd=BJfv!f1JX^^ijJbjyL=D5V@~>AXqpl9q_exxV4%#lf?&Y>62T5k!=n3)K3!NxVz#2%}2JA>W3Mgc0rgL1dJMHjLhY+ztXA-?^*CL2iPukbc_kJ;xjtaz81PoA}0uaOern;Zp{lNYuw30$5f5uJMm5sua(K81(#C(E{Q00`weNVO&y_a`_S)Vz&JWYhocj5mvRNfXZ5+&+o49HJi`a)t4>tEry!cbO$uI$dVwP?$m|7s|;n5Sd1YgktP}Uo6tHvy6AAA|Kui~po*2&00IsNS^(N0hdpere)}QwxiU4kFN)5A84!x=YC5vwzxOYsHPH3C+=xz?&ZU1Go<6H#p~U%!RATa=Ry~aM-eaVP%J&kKCe4v?VL1BY9AU#gj7K*D+>La8O^0K6ffenw->TZTPLRm3h@(9TA47>b%xKXVHaNSr)YItgg=F)NcaurFv>Yx9HtLg`*B`Lpy5gmlcGc^{{&phCGDIpAVc--kFps?%;59Ph=h&(nT`}ogh{|OMp$82hZ9_cAX`1DWH(BwV`x(i19i--{#^t@WLD%_&C2<-U_X=qm!yb>lp2>$`=Onn&2~5jc%>*+P%xl|W=juWfWw$rt^-gzXC5ut<m!!^%fp!NAzyx`jg{7gM0GJ$s5PbG?j5GzJQZ?F>zLN0gz^dXPrgU`|WhYscfX}UmZB@-06@9X0sTP9ro4y@Lk^3=e1A#Nx#VBO;vRBC6E5;ooydgOFow6^m7*sTNqzMAUC`}<%*iStOryQMG8m8a^=_QQ1)0i1Nv4%6;6h+&lOf{UWEng{#V2iLy+4TVlg%c;fL>$VSZH5jQuRba;!6tMbj`yC`i{*^GD?Zp#9jw|lUh^!WjEdRR10euG?UC#voBk_aQpjh20Y1>D)kzv6*?a?RP+a3$I$<K;*x5N3Qs`s6wS}-jjN$8HlDpGKBsB;9>454Cf}d_9p`w}>*m-RAfAQ;EC_0U>UO+Fbhe{2<xes9~MHfo3L0=od8YkiJK!)u+3l^EqK_Fb5A2I9&^re6Uy-4O|H>z(Dgj$uln86`TN@v66GEr8{9M9V2)#57}&Q@zdk0%cCC`;^a$ihx+TZ(E4UocZi!#-TEtz9sy7XWxN!CK0r#0F#{HE#Vj!T~Vg_Pk9R0cFzSWIb;vEGPY!VSFtP0inND+I|>?6JP;1#q6*bG!LWL%lti3OQ07I+b+ThOWI5WwD~ChdPK&zPWFt(J-JGx#gZGxOvH@ZGrxpW%m4|TWBT?F@X(67uD>u7=WwVGom?2u1SLRjv09Sok2p=sQQ5Tdp_)_SD1j)KHvCWKr_C{ITQ|R8z{$GrdIKD5GmE)hhSAp24}uP^Lq)1y?W_!-DmMNk{5n^+Xg@(t+;FxX*C38EZ8{JUzj#h7nUf_veNFiF%HU9Ya&^vYk5gly)z3U?x_9tsp{K4+%(cB_$le{X$3sz9qqFz~1SFp>r8cv!Z0b*zzv2Wg11BmBa4a0dM2h25q2#Ax32eKk7&vP@c6-Msy^;YDC6D{M*-t8eVhM1Jm+zZygZRGxJ{@YUKuJTVZhu^9g3vZ3s*?$@=`a-iIDo3{+GJ74r$|mjBaJ43fdFba%0nAB3umH+<X2Z_F>Mv;v-cYiuli?FCnV-!KE(`$;49}5`J_~p3o`DVe!ptpAl!^w^?S~D+NsUfK4hrvi8Ci17CLe2B4JE@6s)@&pRDcO{V3bJzByLWF>Xn|FuZ-GL++}GKy@FS5z|NBaXcW9Izs*;gT#hb3f(POr;^B1=O14Oc=o5%DT%!xe?&3rq^f}iO>kd9^32Z5(Ta#OlH?=1IVWbzJBAgqAsuz`vD)n5yXL{8qfSlI`Xi*veE=;$5QosOwn)E$2msj@2pv}l?z{Eus+Cz-T7+2@bSn%U#4IkmQlQ4D4``!ogk8>m6m+f`E|f1jXU)Mk95y+4_CO^FD;?XC*|9b;TdoI06{FQ@3Bun8ALs)YvQ-1+Fiyh52UGCZzO{+a@J0RX3~J=vDVF97wJj9B$UN*rb`^Mv0m!0l`0PCN2wzX%9<xX?ixoAVv{5nTG!N<vx=fO#v%B0Ri7HLxsY7r3Cvs8$413=~cBFg<f1g5vj=aw;|0ys^2Anub(gfW8gXWH7SGNVViKfp&c#KOk-3QRIkGJiuzs?kCEl#nKxu3dQe9^=H1_=J%xhs5%+2K9OpyM!q%wR5J@9-HNhNFaK(v{T}DITW?eTnt`Y!U)0+5{*)@N9_Nh+H=%Y*9pLeMa`%80iW8DD<{j45q-Rlssn9-Z^}voI`zKl{vN_5sB>HT-uT=7n4>!15blRg_Htc0$Bn-@sd}q-C&@;SeN`R;FA!BMRIDStE+eshCSZI6_=ds^w!1B?50L?t%)WsP<%8^WYK6em`2kXdZM9#{yP@2i@hP~DtgnA&s9LZeWxYu9x?c~c)|CQ3)AM=$-3k6L9I?BB@PGP%hey&wW+qwDc{0AJ+z{gl@6DvcphQbYM^etI^X*D{Dh=6OJ?CYin36tKq?FYB2qyjkt%>HPhRc^hzXJ*V31z}M8*}w10>>29Te>c9Nj?^z`^9&nxRTOt6SA6+t}a^JJIjU=98(|P-2Wtk?nDGjg%NIF?u4GQRGK@B$qV>s*(qjbkhO=#lsLWj`B+A=S0Ovai&z2sZ$ucJ0e(kw_*yANX6~Oq+*Z|1)Of{el5iqrgt^F&DmwshzScs9BwPmRIL&!NSHW)!VPz3OF06N2M5OhQ*EcTy40+2SD5Ap3eQeXb5-$F>!m;;0)#x>FSVEESzJ|1>CMzZA+kUOimlbwO0iFvaz!hIgov9pWSDBxHXyQqJ2u`c26gx6|No!n?D=T=(-iFEFxAdrb5B&3z}F}Cf#QmqlV9o)6dtmM>(q4V<Q_M^O7u2--xf?$Uh6b~(P*fYV}m(yZwS@FLa@YC;fD(WL#P!Dh&)UUnIIP;!2qPX7*i4s4g~0>s#BK2)C6QgXG|NSRyT401ow8x)iiko7a$T&*<5v1BiA}aJS+g=m}sw5)j3nwt*q8kTvZTApz=g1J4v@TL|BlJK<A4239fMi3djF@1ORG8j))I@HfL$c@D<J)AC3d98c^^G9vl&<+yKD_v0xx_y%{(jrmD&bI0e*Nk#J~!Kd?|}4;&w8aDjw_(}A3D1xSSJzbA%86A1*ANYhMf4jT{ZZ_EE@*z2sY$BD5|OucHdv%1sDU@HozIwPn!O-NM}UfYw5rF|2MO+tJpY`S?v!<(qYS$gMdS!BFziL}m$GmVw9(pu`y=44=<9!@Y~IQ2QzFTJ0NN`zrnu}jaoWq~Yjr{?h}iKmSW#zQwUXi%DdZxx@9vB5M@)5hGwzW%bUD4o%#Y3cm<GL6k@H{PXeb^){tgEj4m`Rr%p^Qn)^ar8c7o_KOm7rA6kaJ&#dI*Y)`Lhlku4lU_`lt{`*5$w3k#OD!=6SJO_iN4cvGb!ze8_8N&-(;u%Na8?_=dv`WRh`kJpapUjwou9?f2d+<?j4d(6IM~&z;-D|90=vdd-qzBh*PC1-@T9)9v`+aO)Z`BtQO~fn+%z<x1U#a)(B$D!l_E#3~7AxbZPYu#pb{0Ojk1OnppJAEE<#1vW$VB5qNnK3Ksraf7QY}sV*mXVzb6ocC}FAYvGHc=y>+!8PUFVnwOgLJ}&S-)g5jhOnz$RQ_8m@^r`aWfF|$1Mn9KG_CI`5p59UDUuJY(L-&K%&Y1Ib2&p?E!!&cdbw;?V<|FoN*%FIz>(mE!y`?yh>^xfbohL%h6CZlg%XpHyX<CWnV%0S_2BuCdyQpQ5!jPz)@O2(f$6ZADUPeaee(|yHD*xarva2+QHEr>moSJ+TAT&CeoYFy^`nJuvX_u~S8BNDo-3Gf2z7Hm~m63Q_848ABShwseb|R^vWf@uoV+QA2&G>2RY0lG{goU@cG9Fj9KLL_}#I%569iEZ0Qw9@!O;r=8iVh`3!6)CvIY&Rq*63tZu{IE;SGu@dNbNJ<iwK`}httGjsi%gZd@zESk4|yD*6oeZ&MHnGU$&1<)noL$ir^I8`&Lyy)2Jxv58Ya@qEee8d|k7X%ZFPYD<%~bng+n5;w1##4DG9VMp4AowD8^frb+#^Y}Yi>V!6N=MJjfMjVr805Yh_R{onOzb_6Nv6GE@EN9YuGF#g%xHpUml`ThMJ*^~uh%DdvqCp;rKA62C&R=#lvJxk{Uc9fT|!q<6%7wsL-yJ!1Fl8FnQ2TcV6-lG`kPt&dY91)nB50A&%&(yS@PfcHUcs2(m($0D9w6e>nal^(2$|tW|G0N8rME==nCFhwMnrTi=v*gihNa~dEO<;gJ8M}9Yqwm!TOupB3@og6kb@XsGF&PInYXzlszp8Kb*%^L)7pZLy%tpqA1bgl~uA!&c(_q`yL7J_0CDvJ=+cHGbdPH7ET2F}$M&or7vb@Fg&N}78^YH?yS-pIhJnzNz*M;S=V01KUg{g0p*Bd3Hv6!5aQC#FDULx#P>$lzN-c&fI`x6{@dZ(y-4HQc25_JduizgMW&Q@2xBtkV1CigWNQ^!nE^j2Zxx~*J-hIXeKEa;6|v9;Dr_bNplekv7llz1VYPd-=Sr-PJ7)vNG~m3k27I-{i`?%Xvr4qB>aHh9WRbrGD{45gYFV*2Pjm&;(2=UA&xvr0HY)VwfO_^ypEtvBN8ZmYL&g{Q1D>pq;L|3}s8Z$-B=QWj~cd{!)EzT)|lC{hHO0s&Q6E=ne4R^RK_+=YO@hG66RpxMiK&pxB`FMHVKX)NnZqqA2x9sf&jpau!FU;D)P&11aC0ztib04V-75VSijk3JuA0J4vUAgE#UpHYF+9W^PDY(Ddo$Dj%J*ad~dBIb%-h<QikG*DI7ACHOYA&Ij9$O5DGZ^uXURy(yG^=Vc05m6-RTiZM+j!64=z*4#!kWk>_(zK188NPr>JMG@av-LVmkMGXTn{G3~Tcrmpe9x&FZ89q(Ba+@@*o!16vK-MroU8a2d>wP`?*FH!qikoJmz|VOw^}cHlIy&K7PHPY+tbdoW)t&K_?Y%g3v^xh+6n6c5p0a;!ZhX(9UL5>$5}j`MRFGT-JK;`ytaTE#57HII-QQzm&V~>8W7Wnm`ej*8V-_2j0urEf-idX7TEPztx}ya|05%E8It2-*Ikf^LC-cFzH^WhA{`onwWKwk6cItnkf^n7Q0+Fc#z%Z`IJJ|UmUIJ~cp;<PVg17;q!f!nr$|bX9;HYaIfYW`l&A08wr$(hFJ_AZN#q4tx$ep~j16kF>&kUs7sl3o_114uD6h*zE(1Lb!>~+hnJYf+f?X$O7vwxmk+6%|?2=WxzSCTX5_OlnB!^)a)*9B?)mjC^Dp#yr?Rf~RTv&v$z$|ucdGak;Yt^L}5urj05u)hp0hq+m67@7G7o{(Xd`>rx;?>vm5fR!#1Us>P1|E;t>AH>wY7$D_<{@?Pxx6=0(?;;p@+Cd8(;biJYHV#9ZS5sq@gc95lF?t&VXY>7IY+g+F=CHsos?E~dbIA9&ZuLI)S=7)m-wi}mFtvP6F>pOKmaHpkxE4(@jy+JDEJ=K154IQkYuFbEQv!@8Accw5D*Xm000mG0GoxnVU@_#H`@cjCK6>mEf0!)7l0{+u#j(c%DQMZjV-DWyMn_`g=qbyA5)&pZXL@9<i8z|{~B*Ka*89}1X!Tc1SU!I@4MifY`+Vfvq6y29SEXc7s^cZ;()U?SJjZGoe3x1N&r&i?pK`I^#>Ojy_g7Dpk&y+4H-aS-0a|MNhzU}pvDDw2qb?M$FL<TPq}{Q!$tyWritk>f9k-I@SjSKf(J?De-)4e0!0Opm;?t`e4C-W9!iXwYEm-qv*lsYlzx;4m3{-j*sf1b0ZAB@(u0(oNE&)ACLP-fJ7hcvyx3q1GNi`)GwhNTL&j6Mr^Sxkvmd2e4{f-3k$CKY!+xg)H;B6p6+eG5h{8F!gJ~eH)ZJHh0#Il<FY8*dsfpWQR4wxpT2H2gKr48X|7W7T?W<v|O?PB%dvt;Y!^ryKwETEV+{FcM|9OnAcu8k6kR4?lY_C@ROz+%rnx(zLXV(jfnP*uTx^hX+GmTHlb^#WKZ1B<$X1h8IO5e%QAV_3r<!;*Uhimo`e$6zLa1gA&1&h?lpa>04L+t`5NYLDA$RwFtG`^Yt0b!T;w?@|=v@*FakvqS&E+dTGtl0lm-mF(R+(%BYBhuNpuBt!Mx@wg}l6W*R`aTGeH}ZKH5El~5tr#KszP;s^g%RPspqN-W5`pa&jBONks)B*=j7B`IAit8{O^+tfe4N23jL*}JmYU9!G^p$4I~G2fq3L%`Mw)6e{xXo5j1OtaX>F=ii_H}fugxj-c{-N<!XWlZKTKA40O!Dova@GrXQcPS7!K<-F&uZx?!!_MfG82x#t@a5w^`H6OhkaaEm+AaJ}R{vjU;apK@J$~?e+drUxyJk&X7SHVHf$8iuR{}lGnAfRV%`L>=sHB4DoI_u*9GcoSEk|o-<pc)ku?CBe<|j7OUl!QpT+DGGz81tp70LJrKl8ON5FiYAeY&)6Zcz+-;ea@H)jzL*lO(NfrKXLdbaf9!d#jTlezXCUkrWbkc#)%q`41T}1s|HnI`7yxOca)&>0(>*ygeyRXb_6n_bpi%CUB@i3F=$Z%KO*iI$}tI}W0p9py#_5%hEz}VF|YFER)+|_<1@J5h5BiiUuuC-?0n6!cmq1PbHq%Aaf*C&tld4kJ)@wgqSlMI1)P4Zj$sc((jr#M<$LUqfK?(A2w5+|nY*8cNGD}?LF;Klkl^K4O}SCN4q@jC*K6YWE9xsi0)*w;i7dnGi$R+PbDXsCVT0DuExI|Q6oCr1wBM<6&U0NWe-?Ll9eeAPbB50>m{gy?AAFiyAXyntxEe#Ti`V2PAR&Pp3|(Y7ti7NNLI*R?MNkvZW5PgwnD`O0(H12#}bf`yX@AzA!V-ET?RVP#oMT8$=9rQog(&v5p0=A+T+a-hB<J%Yjlej!~z)lj*|Wt+apE?)`YP7egsy&P2!bO9A)BQz}DVbk6Po;r7yCV<*k@eeU%@eo)>e`PZ!@dN?e0HGSMNbPq3&wTt92?E?ESSnN|y`3F^bLxI-ZTYenfK;_z(qa8pCP_2Cc~c_O$ZslP{>fdavzTc<T}>)aW7gQEKrtRY<XZJulfnOp<cKl|NF?{qvf*Mnpfib)zsygHDQSzrLlN%k$`QeJF9p_nWG_C8&l}F-tP`KJ@)a}{hjpi7naale5N0GW9XA0x>w{$`1}w=z2!fMthK<W=8C+$7O;YiyP>nyfkGPa0Z3k)|G{rB^E^ZaJo_6DF5>k|hgLf8&A?=ZmAfI-ZkAhRti|%W9)WO2N^zn!I@uMw$_eug*+Q8QK^gKy%;ENC0{g9NQ=~)+#)y<(%!~l&tsH9H(8X%`^o>tt!&(NqUP%=UXtP#^jX&bp(Wk#F7I}rOC({AIZ!nQ8q(jPJSt80m387KaFI$Prah|WV`8HfOH-wIy`eIXHvj%dMD`z_>1v{irbG73WliU>K@`W3M>My>^MwIDqh>fyP#`Ja%6-ppaxW8?Os$D+P7NZts4{LL{tF^_s<(t+qp8mpQ#0*1O&T4G*bfDytNam383m$g}E+jq)io3_u-ef!fG*x>};4d;u%{G5rWHNj&)VdY|5(t&#I5Jqf3bnpzPttOy?B+|17`UpVUQp({Hz+bG1`r3Y(Ik@-PT;t(+s+8q?$lWiTnFAT-GxE=FcL2gEXygl>PA#o_gN4vtl39>%7sY}+W01^hYAWKNBs}hlYvv@peSWDfjgw5KkdH0U6%ylM1wWheF%3%+4u$r0D%yOnp`2+dz$t%$XdVhwyx>x8nvqLbfH+P<W3q7cN08EAVG5LfOzKv{yP_?)Oxb{Y$YHXn3g<w?RFjNvq-CWhBm;mAyW&lWapjf{sTN`6QWge=?J!0ejawR9qFSTv5M={UlRLPExGKZs^S989CM0nkjuoObyZWL;GOha-gdA$~7%#^to2QU{U9n9vt%ynH@6)Gn0clf;?;UsPYCKOp`h;(*hp9r=jNp4e;gPD0gDvp?22y89m(`S?pNtvsgt^RJ3w3*MbH15b)tn?cXG~$iEOWCnT~cB`&MZ0tgIn4NZ8tN>fyN0HfJ`YO$cmlg-gFRS!Jm;O2DT3HwhkDO-`9cRviL?1ZZQjU<Vhi(00N>eDTmkMS<4GzqU-I0B6dxfCPtQnXJMce!ii;Lfo*BvtFD@^tG81MI~wPvErUd^u)h#zDd_{fp5T|{Mt#>aF6FSpUoY@of>uLSR3JyK^05cl^{){FoB__z75wPHi4;U{;Ja`BA+m(IDc*__n(UQ4jK59>P_Z6WwKGs+K5^yqJDrGxX;Mi0Z3?0o!*M#V3bcxV3cB$I+Io<kaQ#iev!1SOOh!Sk-nTbJ^kSk74mR~XwoE<7hqjAO#=TAV$~*zh1BJH?uu6%E{nIG}bF|TR@@gkPKicL)0sLEVMh*C1V$B@PjFDUe{zO;R!5k73Pw+xjo6>P$WYi6kU?^tiA;h)vg+C<2y%=x)md)dhXrjaf&jtr$1F0>>mZ6t(9A@oP+r(plGP+VBSjwAuz{V*P4YxhGll4qeD<8owQ<>EPD1n;){-*)jFjra{vLAUyPaIN3Wd(XqCjNy}Y_)d&R^<b4Y2pFdn50e_>Ia27^_-4phpw#|m|HE!a&H#kf;QA@Q;=%5Is-U1Q{Pr2jR5os0~UJxMxvM9B%a$XB5Qn?Y2E3Od_H^DQ@~TFuF;^3;!>-S@J5`uA|QL*<Gb_pT&z(*(Hnstnjf-rzd3btyj0`#^$RSzJEJ&~x8R;tl_j|-U>ZI#wL94-cebn1`YT(GE~F`t_yEoVzmb!veNf|IoR|TNeJk5doY%FpVmM4cKYYL;f}O;J)NU>+;(ICl2V%h!pyti?FX{d!8u7C)<NkP|z`)3?6AXluAS>4c?fk(D4Hh{jw4R%}mj-E4P)+Ba-+Q`qj4U&XT`410P9pD^Ez)^*?qV7KCkX&-E&CM=MT}u2V-Kn66=O>V=H0ODN>S-@V4Dcae$5RlXP``$bUGk=>IZ{?vnd}Qq)2QwflkL<P|=p)&|su@`D4FDy1q(8*S-NPW8e73$anlnQd<Xf^RyV@UpTf9-~26h8+CuD^78tf%&?1atrvdQk1L<A4Un$zWH{zM@L@y*+qgj<%3kl?#C)e)23`U~H@J7aNg1^q!?NzR?OR}iu$NQ91t?%oimCvr33Ck610PQpQGjJ;MmE;UQY&`4c`x&}j3VMjz6gr`#DhlDl>YqQ82Jo`O{F2Trjv#=r4r;UCH*|eP;ySf1!*6E=R|bc;z@wK=wX{&I)kW(1Y2%M*m_10n-_CfhzbwOf0Q>xr&(%k2=bJ~uyifDFQRPGV{*D8A90Qoa~S3~z}3=LHB%zx&no*=vkyDpwdySW$=FU3bE*UiRc$@rW5Pz^)Jkylc)59TVaRwKg`YMjcE3^T@rDIA4#I!8F=;1d0OG(-*kc6Iz%Bu4l%>R(a5#<E7Fh`y)>krLc+i;_C4>#3zUYBC?qKB=)}SWhGq{3BXx!T5^Ud2pY{~@=HET*T!O)=cj(=g{XX}1U>YY@SPp>a7cWUKis59lr3@AP8i_PyHC;lhw6mKql8mV*n$KcqQDRb#&Mu#799}1S9zD#ii4EOOz=_TCDg>A<DUJscIXSfFKH?2KC3KIVzQte-YMgob{V>`A#;d7ZVAvqK)(TQ%@<s7oT`=u41;PkNFC(9O$0=~?9!9@E>@Zbwx>HreeimeDWqEh0cN?qCQvFrwVTH=+3SdXr_i=<(B((rvA3c=~0uownlr=533;7!WG>bJwM32A`mG(^_5K(x>&3Hu2@_E<x=FgxAzvq}9}EO%psH>sL!F2a)8#`28cyom%>vS*feJD;~0)}CAc?2ys$&*iPyJq@R{_&Zp*&{^T}F_Yc2+sod8agIjTHJlq-h<Hpw4kB9PgIwHs;n)lboOCOe0|J7^c!2l8LdgmW$vigOdScjeB}GtnSP#1u{&#n@ZIpQMlyWBZp2)txeF)7_1#HE~ilDp){X{v7*D~e&CbhCSN}*`(o=~snOjC6P5P_S_I9t?e!O6YK2#n=VcXD@t3i>57dZK+yXu(X<gV3kK2a4YG>AZQ0!rtp(7GdSRi0Z*WxY$;VM%(ym{!l#hk3UlVqVx@YulN`X@c1G}6+nfCxCLqpa(Jdoj|}t+?Sp3b%mAo?iv$MBK6lsTmovzCk<TVjojbEH;X^k=qT83BQtFTUDKuM1s+^-fF_BW7ki~AU@Y!&Yl^J}%0Fhr#YQW3~f~O+AGOc9B!KC_kh0(N-95>c<&`RgZ=F?B0J}zn8qzksar{P{x_Mm#}&yh9h<r~RiPLZvU3FK)o*pMqG!N1u_D?|>#R|BL$x?z6m)E)pBks^^0g;Yg0Qnl$&tRBEipJQs`H$@t?Vg1ypoGU&PL1f2TodOWFsMRtbq?VTV4wF;Nhe`HIpebU(4OCUs$_$ayPm*|GoFEy~*a#^?a*vZ!2RWQ1)99nE;k<gzky123iWB4gM?>C}DLbPIk$>?V&4=pUxXmTbMA6l-0#A^aQ4_gK1(=~)0Fm@B54}XW;kT;aQJKjhZR<M-;zayDuFE^{5$&7g0QR7J6TB8`vyws>!CKXwqHjP&v0Vl&DLBb6=+QN{C=pk;JW^Rg$+xTWWf#dJcO>@8b;3#XY;||=>;RCJ^ag=E@qfV>zBSqRH~tcH1BG<L9=1}Ktw2#sv@W7CWG#s?4oBG;12Nz);e{LZh1#R0%66C*zgNhc!U~Q*=3&QKX<TDVXkQ2EFMMe|BUT?M>SSs#gZnB0(l5rp<6ofc66%icU=B1yIBM$xvsI~RDWPX>U~w6b6RxxO6WRxS?LzAfR=Vf7)cZ0_I2HIbrXprS?5G7@RxEDB>{!s93y`Hd?F5V7&}o!}q<%d*2zv6L5l<gRYb08eDUmqq*z{hyFJNBOrNO1CNGlsWA1x48qG8a7V{1dNnaw8V5jXsx+hlwR0Qo^48jDHa4I`M+j*$2*ydJ4S1jZh5md8TXLP_9;*;+VjZKqHw`#}_<!(uO6tRvY5jCdnPc2#f1r*|nZ&87nU$dCcoLa|x0(t0Nd=p}>{W}WfS^yF)NrcNU6Hxr0#bIZzuZL;JDI61`DY?WT?yv(0G$lj$mNQ=<EQf?|A0)SS`C>#e6L`P#W8ho%&TaE3Z5*Z!^>y!5p--2{>1;a!{3t;XG<2szUD@M_&e<-Q!y<{(z0mjpa#t#tj%1awW<o(bp0*6Hrr3Hc61+({n1Hx37m>pToB!5Y^6Jp8%1~ix1_sdBmGs|r7{I;3FC())J0M6=u!w7h_K**p1Qk7?I!oi>G@N_B(CPbrF{oBCa2~v`I1eTOQK>iHX9f7LO<GuWQhV#;h9Xl<F$NA$SKSbEZ^F$EWD(})(D96BYE==L@lX7WP&RA`5xx-=?K@e?N&YdG>EaWukn<`E9-RnIqG{N6Cpq_t2dFh}T9G5jw4>L2oUa+_d=^Rhg*EZU?M`*&bU+{veafHh}u+)cQ1-SL8(s6El1i_r3iQtLBvl}>~^5-63_(}v1re=}kg>w;Z00CzJk;gmt@V+aHXxR32YP#Z8^1o~dIc9Qr(4DlB&0H$u=rEz+HKf1CoDoh{3om1c4-Z*8RD{H`(f*J{%ni)K(q!sADSm_gMgPly=Q7^YjH^6fU>EAq)j~^WNQ@)LpRgKntsX=ur${=wjf#QztZH0E96%+^L4hcS<e-BuaekTcdVC1%>Vb`x;OTVcu<6ze(4uM11R<Gc;mo!J?$z{XDxJbIb<LMO0KODXJk~t;io3l<*E)u)jZLo76(a!w{EFV=ayh<>^?-a)M5fUg<GydzEX?C_ya~Uax5Vp7dG3zV&}M{Z!9M1^32)&5_zeI_Nn8|aBo_G0A{QX1%fIp%XAUgU8i=i(bxk!3+ML!-btHf2MpEV-&t4`UkcGjN(n=q9&c{bHMIpd2yAtq4lJmsTp}@I|sEPG@xB0tF5`@7qxmi{SwSA^yArz@xzJhg+;t6wuYDM9YHgUCf(40`Pq%xq0aIj9p*&oR&0f;35*$pk1$LH)zoKeRQdHmLSD>IT8oX~CW&Ujq~4#oZO3@b?qnERYMBzos^xRntU;Gfj61%19!=Kb}O#Zx@tDS#Z6w=IPxp7khuY)@+2@+G}|eiAfzaSed=hNDfZ`9JFhE@Sh#mo?%_mdP$xqx(ZKO}gqnT1<m=NFGjm0*lQZ_hfxh%NKuic|+>r3$SKB9g-pxFccT6OM^jW8cr-tzqmL`?;e^YYR-9??4GKCBZCy!H?v=&cvESYl#q|3N5V^G)LSis=cDSl`Ob^O?sm%#_kvh+o6i7cy_h6dzacbR8DlmyC=YVY@0%0@2^w?Dn>{Ja?7ujUl?SdYNoB8yU5yUYK3T<lpJ4g!LQp|}Q{vt8wW!$VgYf}Ns1e=lAiy>lV1$t(kW4GPSmkcXIJQ$Ix0hPQ;ZR=Wve$}1)SiM_4$H<;pNf1*3CT588E~AKA{;*1Chf!}A@N`p-=HL(u+#bCjiyT6IPj_^5)<F^s4PyMXGDP#5(a9IhY7F4Q(H+fILW29)8)WaD%mkOdkEMaG>&rWSDFph35@vRCkP#Itbe!W4O`?Wa2R|MzQAtR;T9u!ENQv2gICEqfYCkZF>&*8$)Jd6Wv=5b)r0j)u$;r8<wMaWxNWzv(zF3KouFI`oeBPI8iY=Z5YWpeb!m15Z6V{jd!+YAb)iC_m`h-V3a+!D)`4!1Yz^BRaYdn8vjBo-lWrql%OyBOji)XjMHXqIxZH-%xIdn1^e6yix8gj9+TMxV=1mvDXzZ+!<aF@IKd`7??g7m$VEi$Mm()>D2e2-_EkTeMigI(|+Uoc^&1Z5&sGL@5XA~^WD_Nod@vK9M5Mp8c1e6FUePmq+d}<YVBd7`C2|eFK8m>nA6N}^foN*gW$9g4)!Zkc7PS1{{rGP#RmdGZ!wHgKrYcOr(p}z+TAT@$n+Z=<^4)N>!p{A{{f>cQ})W!>0Jg6Q8YCF9!7t)(o+n1KE1U;fzcd9YpHQU7r%XS0h2jhkmkS!4FZcCqOLwBgV(?6{aiA3`~Xzby2D7kM=1S`!1sjcN^vEoGsu?z+E-9e^NU5XVDRBj_CWIFO91cO}%-K~A*fxPp{rpsM7{|OVMBN{hcEWsKzGXWD|-wi^I-dUz_Isx~cl@iGDp~&S6dxSy_Jg4ha?Us2_Z^J5-kQ{YqNaVF9e?IrYA1lu4W#dysj+Wqp6-T$1@HN88Zmg1yt<b9jU%(<qiRcd6Hum)~GK>~Ix#o&PeZ}F;NQdtJi0H$Mz`XxIF}8t$Cg9e$!9n2R&FlcNgk{%Bv)Uq3v#yhFhr=IW7aQQK`tsdd1drsPLK;FOkyHVU#p@h+|KA{{(|D7oSZ6D~0Z0YAip!HV3lCjG5v7H8GA7Bxbg##Pg~q;qHoH>)4C&h=-4jM?64tJ6IFl%0SCuwll~lYy*1GAAO#gR&`nf@$V$Vn<-<`Ix3p9z;9}Q-&g<jSxNoW0SppevLjfAb{e+lB(Ud~)DOc{5G6&F@7h(_+_9*$)d)d{8Hz9Ei-77Kgjc;~-N47MLHbO*5%8ir9)!q<I-aDyS&1m-#VKC~UddfF;)v<s0&;e%tzS5G1F6Kudh6|lu-(t!u1JGQ%45PvPX$+6CwKmkb4%eygNFv~g`Nw7zVz+Mfm>;ZwHgC1PQ<3w<P=wvF7GQEWvWfC>;DQ?XA#pwNGnxUi@*>fc_qy&OJlxo9%TU=4V<;p~4ReT(XqH@BeS>sOYcUiODMsjjeV=YgoVA@kGJaJl!>)_VGdZRo<%i{Gu5X@4Gh>sDrZQOC*LG6CsaA8SoIys*C%`L&uyp6Ul9<>>-Uu#WymV9)Qsz^Ke#rAeFc?lpQ0)u!mE`*kT%5Oew-jedb>GE5}B#qG#(<p;n&~VG)bDo&13jFb!Hyp$NWncxSYe2Xx#X6AIb~9c;4PSyd;4s?4hX=F2gwD6`*Z3<wrS9&AQjn962t^jB^D$#cO)&72J@rv}a+9D+=UfD4vd@J|$Cj2}?lZWk693VD4*!8crA=lkC>5M=%RplZ5p9%#lKyB*GN!}gtwtYWQ9gEvA2gxaAP>%_8K<6FD#<Y-yGDPcm&6Z?5h=J(rY2KZDr1!b$2cC8;U*U&$n+8FoYq@%B?dgikSmUAEef(M-CxSMRtPA1#4}~uMk`=ume>;zP<$qp>{(~kfNG_%9nVslY?yO!WH9+;*`P2j2sraK>=vA(jRl@$BZUugco5WOiX)(dJt0x=h7}LN$<?g<ybrQ|ITV6LsXmZfg;sEB_`bZ^9;M9nxvX?+VCq*?_bsdJ%uR<Z(+j<qtX$mW<0bF7N|NBV?|fBx3-WZFgO=LlB`uhkf;urK#6Dbr=T%#@?xSIN<KA^G?vuN!)A6+pv@hQWODz#wbC78`+bIq_?;&G6bQ76duoZ&15TC4)<kCt-N%<mBO)(Oelab*2;n3rucDk2$7n&Bor6M=p9?g8aLx6XbpRr>4A0*THr*YezN**Yt=kClnJ+-JZ4JPxs>P|__VB}~`jhbWIKpFJWoke~mEk!cuc!GLgD$b|ExO3=m;QFr<!T8^LdPt^zE0M#_{v_M?mMW<}ke+j4aDWaXFvd}C!)6G-uQ5q2yxP5X#Yri(*--J|F_9LEWaKcS>)6y^7+Mr?$;}1&!Eqqn)YtW_Y}xr^D8N){)Q2jEF{z|mQR|-0AK}!bIfTPl!6~@qoT1XLSL7Lp{NT}pQ>d<~<bz;Cuye>_x*UT<T6m*wXBPAh!roWY^M#j-fs=TIWcS$X<iN^(>F>(wj88_7nyL+xo_2#9!&Ti2+5`3Od+-U|D2$+T*6Jekm2^^|U1P-V2mm)ReyZ<4*MAg8&ETVTPRQ^hN`>>sJdC#d+u74o;5rD)EkM=#ny2IQitYJgo1i<@qU=1kO43^n%>oJ}8AV?3dk)6lsjeLsfiISr8VF*;?Ci*D9U@O-(_VMXo1kw-yZac;cxvQ#4EC25mOMudN)fz`31E%F-wEKB>2B0a6^E&FcjnR{`?xqV>$sW+8A>>9WXr1y+;*K#`<w@>5SE#@1TGb8jK5-fRfVq0+vrk!LK4zaxQvB$pi`&)t$iI`OrWu2x0>JmmIj8g!$)WkF5I%71x)LQS^;0nj3(kooiI9GlSA5-!cef#aI*ZD!?C+U!V;RUltXHZaW#4j^1NZ_<i92=<D`NHrVkJc3E%zA|B%B4K8&rACs^sX)?9DVQN^U>sY6Rr0M7E^RS-SRD3*KKo$y~WIf)B)Q<%A7K71k5W_p0sCdRKA6sl&8AAW~JfCM~*wnXnoq|`-xMGtg5BRcqDgQRjsfq_cwWRFa75>bP<_+HUEje%ja_E3o)X#t|5YN{^2VJ5^qpD@BKsnTrv=ZNX|?l^>=6d`UvJon$Sr+VV)_78V0c8N_R|H{#Qje~l--5zG5GUxY^#g$+QWDe=#)_}!m9&Vfs#dFBh2O+T&lMg3?5*ku2m-WW~LvwrLQiwsVb{iAyt;>>gCZN2zCU5RINeU5bP@MTL`y!q=OB0Yg4c)K25kOG?rq<WFpy$yiE+c$e1qsTiFWlH@I)75;8HTL-wwIb!$Q!%N4ssmht0UBpOb@_vfCG!X*AV@@)&igi1XT$qH88|g9Cj$yXCuusZ@x1H+3t{hX?-oNv6s(w<JF3O$c7Y9dOMicP#-}R;sM5<iIq>>mOY8cZFc~^=z4w53-D8!Ga+qY<aV?E#Pa(f)iA{9O0*_{NT^v)Dfx`NCSy*Nc-V}y@j`_tiP`Upu82#((m2<3R`TKU@5yku<3WL6@ji>5gNT5<avHk=H8W!l_@gb0J&TKf_E@RpMX8hw`au6@aD;AKzq)Mv9(+?DeE!&K9$<$w6cM2JT`wdcbDIP5pKGN>6{nIh*U1h%Cu0d?UxncpLev^{9xa7|CPHNCE{6P3cdN=Z{wA_OhZBZrWpg3(B0pc@?3H<MZni)UL12y8rzjLFfEU}s|FAGR4<c9PV|CN(JT38I26X=(sU|O3-WXbc<iI2oRRKM&hK7YS&InTcNv6UnqA-ih(R<VgFNruy53mWViWQzH9zXw&P(F!5_{9a1##kn!@-I3#nbC(p9SX5D5h}2=vhWVb>0nF8^o4OBCL|iDDbymoh&~YV3A$xv0#GuvJo#KetK*m$UusVH1GJ(FR<UP1G75Jjt_*elA_k~`NyuinyM{LNnQimwC;x$HGZS*tFswX$SKDG9q^uC&R**yIJ+cElI%B#e0JO%<&>DK`V?KAB)UDdm^BbFJ{<7_}zmPvl*B}u=fbr~{*ECO0_T%BBH_q)mnOPYYF?_~U;6*VHrW`3=DnyGN7Qw&+95p$H$?n&K{PsFpzg$)JI3Vy5$Z{l(4o6`+k|19Z+tA37!vJvAp?cUVIPU=?{9;V8I{rIl4s1mIaAenL4~@=Ww~PTYO20kMar<nW+~&QtAklL1OT`@Z+mxQ^`AcPo_;<Fa+rKX_yL&pfC<5RPy*PKymt24_K3G8g2B{6+K%E50pn>6sXJN^qe}P?A)-0iU*VQEBI6Qy`u)bGfGsKVuUW&3jo9v)wdJD9D^fSu#D^eo_^c#X{L@Ayj1OVUiU@HGK8KFt*WO0_-DTW;v%()M+ahi}CBRW3;PT5>jU?BaS#Z!XvYr7xmEgKXi{CXONmKFD(l#z)fTB2yK=a7{2A&11y=LM&h=(e2#|Lx>Ii4kd_U0*@VZ8(%;WzaDXa!%6c@2pGuRa5VS7v0Pv56|X-2xhFc8ScvvUYsEJV+vbc0li$_?i-)+Nc%=EDIIrPk(e`2&N9e0R|u?eZebE(;`Gk7Z81^tq_E{S_?@hDETa8~g(cI@ILkpbuXj2SogWH^=7Np9Y3p|`9MgO>Z~-FO8f|~ypB-KSxFk@`%wIg^5H06D=qx)JkVASDUD=xLt<Tq(L4K%EoVW4Q_8|wo2m(~0z2E~?$$i_A#BB6d_J!73LzCkK6{3!b>#DILdSW@TGjVcY$)MDr<18rzZQR*cmAqSwKGt;Fgh&3heO%N8$8Q7N!Y*I;;-wO3umpd0>aI^ippdrN=CVCs{a5q!Z5ZnoM24a(TV*OXCmnzRDez0DLaA4Yoz<p1uNyKTh(RQi7&}7logi%s_jpIERR7`0;egt#-8AK20AAR~Ov&KPOCecqxW=zRln#EW+&y60;qI1X>)#GT<DTM&0jcR+T><bO(wDM<t^|Wkc2oi4JFJlMjZs|NUbd09fh7n5^l|@R6l@js{Cb!caTQ47N0uv23~Z=)bj&P|#S%>P{$l2=cQ24td?G<k$Ky`HfhrQ^ZFdSH6s+Wa4WRkrPS4Fyjs`Hy7&>a;EBtadN)a0nxEMW-FC?@URed}6hiKmw?J!7egOv;xkQ`B$xzZ(tVo+t@7r5Rf{_>zI8jBPe<M%x8FV6`u&FCm*7}T(5PLd;q^yRP@wm%~cRBLmmLM?H{C}niS7t+|ui8<0-C)^DS6Zqr2r=lZ<aIa@Qle;}l-|3O;A<&e}w2!xVPI)XcditDVG((MQA>=Y${D~JJu%c471wvb6XvL6P9jXoQ#DVoCV!GoFn~jH-jp?JOzD<O=+qG*RL2Ap7t|TPlQ-{o8bx)X()_$-~fENS=5WvDW;n>~0YV3cbWfss11fF)5HpGZ2W`e^jk~R&RI-AI+S1N#Ub2fRpU{_rT2RqT|!$z)Ez%a)*R>=k=_)g$xeBNZHz5e5sWe2BR=Aet+(2{f_>K0cg{wE04!Xc?AN$O5-90H9=bYnf>;*~g0W;hJ9FSKG~@>4V&RyG6wo}5H5^&hVf5|E5QCmivt)?*YG1KRe6m2W3PA_ygZS}8QUDFeKX9qtf>jY&R=D-NL^Mb(_Aoe?z8Up6?N6MW=w!SRo&%O|K+m{R-+5ri%E^LVA9OSG^L3EPC-F}R-3-6a&excPwqL}r_~Q^1&wKEoHNS6~tb+A3B#_d|rzvf&@st4C-#7XrHyHv-6{+I2)Z$BF`SUH04Ju~p%k{2*W{vJP!f;4#R)9^X=qh&cto3v*>S(3M7LG{*!pti_L>!inprd{5?|i0kiL(R&Ur`e0JX(TyFxS)4Ibl*=Lw<rh(@16Oo`){OshPQ;x{7Avi&BY&k1?e=Gk>JZ0WVT%GWydb5u(qGst%lL1YV%8}u4TR+XFL_|1;9oBsAbUG~knytgUeAXXo#M3nYDVSg0Zg4g)wF0BW(w32A<98a*k4|`rR@V1YihA08j0ovI`#1uqs_B6`g$tg8-Y=VWNW5)1Kh3`CbCUNFU`a*D7;~?h<F>6hm0&AjnvIlHGnylJoK<}mVI0vx(#fR5R1TNfY{8@=JAEWu&v9R%f>#fkf|4;aw<ID&B^UhVcA%Pi6Mwcg5^<e-O^cuU9@wUJlsFa?lPIqzgi>*G)b@;`AO70xOVnWKJ00<vi#5p$#&I-!_qBJ(pgigqeRJWIq^4%P+=fMt|f`5Q8aLh9*|3q9RqH5HOjmQ(h9N*#`a1h)yx>e8}c{ZU2C#75sHhAhCTb!910@@hf-)lhsqG?R4X>6<Km1rN1KJ#!p#-K^dPHFIk<G^Em|t61x@t)9q(lBfXBeDGtAQ%qamnpi-%u~oe2az+`sqzxO{HOX$p!YgJPHmD5X2t*?El_7QHLimu+YePyaskHTW`nxs$IhT&j+Q>&`Mnvj;5b|E#>`iIAAz3GQsH&bKm4$z(BI6L<NSGa?4S(LN=ne_}Y=Q&9#3Y@A{?QAIq8BSi2*@il%BrNogmpdY@9zzCP(fskH^h{85XfMc*ghzKbNWgtf;<VTbldc{cN-e_8q2YRDX&BjcOJj*@fs;vlpwX7YlWVM>_hy8si`y3c&Q=+5ZE*ow)nYoGEsp)VYn&Ya}cGH@4(qny^J@ap!1tH&;f<qfy+e(VG7Vr?=h;$R>!>AI`0j4wC1sR6Ab4s)}xT-E`_)s!i^|1x+d)Ue3k<P`p?V)vc(2<|$894`TSCvEiIF8%E86|-shDz+cBG3L9AE$d1dx<;|5ERTEIUW|65Np%dpn+GfrqVg>B-9ZI685So>e+Jle(*_-Q?dZil!%4H!ebY!1hr+b#tDpnSl}H<8#kJ_Lh3LJ0$nC~Xm|R=lZDB^u4ff$Qok@UK$UO-fS;}8f2hng%4@u4eUMs*s6VxSJYW9STne6E<ee$|<36cDcFbLkP0L!$V5RRtP?RXxK?n5pF>se_3_|JZ=tQ*9LFB1XmR<<ooPk;s<|3HG9%vnya1M8?lOQNc{1HB-fP>Bu`x0YK=o8CK1|j5VK`;e6Crg<&j}jv$*1$}r-c2|_xeqF{uL#YrpecWuB%CtH8TkrB(efz_!7@%HK~>J+LfjdQgPFemPINtT2EcTdJ2>D3x!!OtceLeq%-|gXzYoh#c~q?~onkjYi0|!>Z#I$H9#g>E7D@2{CN5LKr~Ah{$;pv^p?hqoMXUZ;1L7m)YkMg{g!=uC6<j_APfL|B9bsUMv6O#7ZZ=bt7}{hpQFhF!j4?95VbxNba|MRYHUB-l#T|p7?`(adA$K3FFw0;wYM>i7CeT8~*G(aYV#<p!L#THMoF?WOL0gKTmF>7F@jp+eAy{jqd;X(VyZ7QJ+ie2cJ9y%LZIQds&C1(Ay3ObTB7jEg8~x^5)Ajv(j{XGb#Jzvili6v!9N-WthYVom7>%fVn$xmLIQ@2k7z1!?$PHe)NVU3zn7J!aIUGn}!p$1q=)qBm&In4bk<`lK1VqF3Jej}}d`G!&UjwbN5!Dy`8p51|jVpJf<IIw%gNyaWw<f-hD|cBOyg-*T7Jq%7<e*3bUK{81xE{sY4xn^$yq7ep_so#%T~KGql1YqgilFkM2^2C_pp8dTAP5w*^y-(Ye3!p8X0F;pob-LJVt?$cI&Q%i2vx{xmH77Mz!pRZ+`uvRi&DYUzV<rNE(u^gFlN$$zhz)#JyRH3EBD;g{bd7N9XnM%x&|=p214dk0Rx|S{`qGf2W!9*g?T-(0g<x{PbGclOXMIa)KcUoou;lA$B0~3jI+Y{xck@b__&&N^let83BJLEl~;XZmISTM%8;kVnp{D+RSaD`MyPD3u!9G2k1IgIOTA2>TM{oyb(Q<e@$~p20Rwm7tyK9~&yIYB^-e`Dk6v1lK!!?6+OXFPbi=12dw}>czSA+un;73lp@4bV#)BNnU<x9DTM6QpC7^15Z!iHqkh@MW^%rs0?nXqUIC7kC+RQ}aLL%$3nwD=#5!9y;kdX)X2w{<vMo`f-@$diyMEkqekxkCUU<%Yn3HRnlBQ<F~9)OgqT=dLr=z45<wn#2~Np`7|&11R%6m0C}*YKh#j>-%hD^B{2Ul_~Nsl&QnxK~zPja*bgtZq;wLg?fYHyELi7Wga!YywrFgEqp-Dgy%Y!mB&>OI4)>>8zIF4r}-(U>3k~%s7~biatm~4u1mM>aai*0dCMCK{1V&lfCqjXe_lHg?%nHXc@sN?v<L}WdYPXT_Mirt)kvo&o=@o{B~v-oklD(F=z{+qv<bJe%LsAEj&HPaEV8DCbN_gQF#76c({-{aR-hG5S2kirz@ePeYR*6KejvD5=V3_;7mGXURswuM?Gh5TnPy4FkJ?y<iiJ(xdVyl<ON5Z=A37T9_-BZqPGr}QQ>0XltyBLR7qiA1b8^)g)k3}i}T+-tOJg-!#7}GWd|IE5Z%y(&mSVw!Z$LV_A1oCgpGQZn*IML2cL}f`)<f~i$|^c6q93ZSuE8CArG;2b5OAjnAt{=QP~REy{xzlX3Bs~^J&D&53AOnZ@0c7NbGoABz-5uc;}h7Fq(7pVF{<u7tgRVB%?kHu(<FCYkj$BMspa2>+JVR)`P!dl|o~{;R(XHp?3~WOqCBi#vu4$EYhEj-HuzFm$0j0j?cCH-|T0a`&wqaBXt>sfIES+KtmtK#N$q%TUYgwla8j-?NB-SH;W-wM#r-g3pi#1V@G~d0{9))Uw9x%njCdZI{^2F)DdJxD~Tok1z3{IP&^N193&F)D30sh8#kNj0i?DLAeYOwRdk#bMx=omD6}#Zn`aVg<yv&zGz+ryHONmDP6lh(y781qGm{ZvKNUeMDLdGC$6Vjt6D&v@r_!KH9QUnTE!ICrc5&tpeVwG_x}%$5OG#^&nL+}BczAe^k$zQlJzA=g!H)HwdrUKUjt%<UZw!XGE6tY{=@UQr&yi%;hQ%lFx2y9sHO@rXWMjG34xjZ&MO`Sb^x9)hN^EOV=k-3yCYo-OL>AqijK?1O{9H@xtA*#!Q-3*VQ_x$uWs-(+s+#B^Yg{cMC_qhuenJVdani{iSb<O(E=S1p*TPDo84OD2rCds3w92+Y!HLBL?ZJ0C@E{kD{kPMGy$eFGP&mnCrV33fGcx;!wV*l2&ebSlS|xZ!K>Np9#ug+#eB9v(cJYlxn<mXu5NerA?`~5VnHqdH$xL6Xyr?j?A{x+JL35|XrI1-L6^Ey2MNC?wSLvn_Lc_oEF@WceEe{)|koAitZdb#-6oMtpN>U6dd8%+4TN0KbL@wCCw((ZWSp>TNVa+ON5M(i4ee_D;sYw@c;E#V3*K(oyWXtQ~sIBR0V*ddOzjRnB3ZBim=M0#jRgr}cNPTot!z6tVpmM3sR+`yHtzRZ@dS^$rEg=CAHeb3Q?0dZ*#xCKPj~9F|z5V+Rgd}5RfAOByy?S_(<xK9&<-CJ30o{(2X>+D>_rT!_d{|qRQNTGVJ#8XTTDw2X!xyp}Z0<{qlD<Ex8Wpr^&`OkCXV3Ji<3oS#es4H3O!$aa`H8AzMZ_URcK9p7+r`L7ppf<4e>6To5v@J*FOMcezx+1VuC^EY<?5QTy=-WT$@g<~R|h0brlzP^%R<L5FJ`-ct*O{WukA0d?duW%qWB%vm$|KPR?RV+>Q_ma)_r5y7U)Luvf7~shO5FXob6Fb!N_N^h7fYUx!JEN*CAwy+C>7)5BLfMAoDXewK@r<iWO6Hg$3KsLWP{8jh&Z32OHqO^?OZb@%}uq!93g0;4Sf?#cZL)1OSsQWn@dgLk_B+_au9rw1_$gG{fDQyY2CBES>Q;7Czt?zHL_tr*39w_H=UQXGX)B93N)%>vAHOW<9Bwy^GJ#)q<|!oGGlxYDV_dP^WKtxMS%5aGsyY?^!sg(jPcWlkhq{c)>EqTqM3tDrWQ3>C?omvRTr!vM3>nJWfse=ua)WT{SOT)dubcR#p+r1Q{*v<n@GdBcAPxeXh7mzH*0K)bQ|%k$E=>h@}6-#6q{jHh%_vDh1|_p59yzBUinjoLCgeEK(A-C(y!Skkx%4nXvO|z-^U(ksM$mWIUv#B$B?Wyqnp)+fS57YNUC(2#}K7U=jeL0G%h@AWY4CM#i#N*>(}v9D(@je`hf<tsPsyhyIEV?OIxoscH<Dzdjf|piDDq9iwjOu;t#@Xi+{ghkHg|f*SmYsrdVGy~|&7Gyd1_-~mqnm1<~h!wDxaVa~o?m-CSBldfYvMMZyD*(y$FpQh9rb4Q~6j6<kmIs9Z)dhva8Q9|wdz4-XcM{x6H*Cn!wc7K~@DHX1c`AK=@CiKq`x&Vwqd^}7~A?wZ_ucjT(_N#eOM+iF@HxhlMR(YYx80~_M=D0;mo2`-J<wJ#{Vy@4XRRr_aMzK`_o1Otr(#Z_6j1xJ~S7hhgwEXf554G7HKYy_srOtz^OdygT^v6o3b%X2|LjPOoMr?ysV{?-HQ5b93VYG3u*wLkfZP1wq@FFzo7cMmap;b+(`rRl;2BS)WMTFWu;zWG`y`6(X5}-|lBCT$37mM);Nm#HvnO*`g`H4p0j(G^YkF?t;d@#j!McR$p@Iq*I!YqQVp%{h+>$S@i=hOOBMM(x`R25e?=YZSvl5h}0P)t{!BOdLbNBboL8BXMs9>mEL)O9`nabqo`5O+1!Y6CO@S7lfgGSZuj;WEOGH1`ZHy_I%fN{qMJGl7n<EZ>|TB#bXmwD8%UJ+3jOw!R&+7KJdM3^9}%6#I#g_lbBVnuPtjpc|x&c^w=1J&fz*cV9?@1SDet>jFX`2a(pLvJcIbW-M~F!&E!9fkmARjUaWPEDm$r59T@(JCAL*WJmE!%ZH47FjOW51w@FiB%FTsT{hD#i2V*KOtiol1x+nx0ZC^tTdtC<7^+lL`Bw7u3<%h(?dl5W6E>?jdG%~mRJ#sP+$W5Lx7Q$GD^a`8Vj~s+m!#h`(wrpuKH$Yp-J3gWv+OYTZ9EwtPH?ZWCud<M7xZGWMy->uT-_n{x5w5#jg%-4$SY0s3dP5>b9wA7ol>>Smg6f8*}`Fpyh>ooJe}5=Kr4#VlL_@jG2;tX>nMkDc4AV5mO&bEnyR7AG|h05XvKr;BpYTPq5$0tV7~<Z2NwGD-IF}&6@t(p^d|G9%XCFP0K$5w(x9(&;Q&&+h@#Xx;?W<E&{#~x!uvBXtl~0`*w@ovq%H=)Rd}VE=>U04l64%a&C*Z}@=GVUg$$K_GCf;ibLfy44gpL%@e!m^sF$LLdaG@as)~0;-Lki%RUsU>RGTxWbt#N=AZW)8*LweKP)H5C`UEFHVIi<HCfgy2IDBiS<jS5!uytplEfS*C$btfKkjz|9rBx~sjv+nrPu4DE8y;+}f&UPYelJrAN#t2HT7*Mwb0GMblQ91?HhEh~SxS=_wx6)oFEB79Oszc{61~spQhuniN`3>R%Rp9ENt!mtnRE{(+>m|_&(MxUO%!B9l9`wUjGYG;^OV-Ayv-}wZ70a9D19`6KhzLfaU!iGVT=Rt&OxqHyJ*$<e=99oCt|T-R{9hjpn1YxrlDdmk+^%fPv3+<IYuh4{pr+oRFlVHTjS|sNCrQ}a{h0*^~DRLaOKOFcQ-*`38s0d#Es1wOwE)M&3IvkZIP10eS44LmUZ`}{baZpp83e;mYc{opKwXesd3gH3=sK-WfMIF^?{Lq=S85ykbzsniI36&1Q`N~<wPecuuQ29*}JPn1TmYXXGb8~(xJy}fUcizl$4p7<;jQ!*x=%y(w}1g;9Ot=lmfB>9ZWh!*WYfPFFGWkaOez)&x*utz<dV}1Vl>{xXBN{Kp_rDuMN2oQpjS~1AxgOSr`ipD=_L%DgiR<MU7B2FCGsCga_hfj7-Sjv#bxr5+Ku&d2zo@xgDKye>+~F5)prIEj>AXUE9C==C+ZOx0`Zv&ggPod*+7e?~<GIZC|^}z1k}4OytyDcK&5gPb_(m`)re!`;nc~*IlM3x_a(v-?p`D&f8cSrgC><?=;!lW&7srm$mKwmix*Kx4ESaSrs355%WKNM?RIcmH63k<t{_ca*ZF;mpSv+vR>4gJqeFJlJG>l3k->gh}>uf_+xks9|c6+WEe_bwPoIkO0`f;R&LhYSRg9{G>&Z;*;7u<Yc}{XH2we`pcX@Vum*5!<c1`G^j0&R5lIO?hAJi|CK(BV>N-?bZ_U2@nH3iu2ogLXi0DxN=k$H&Wpz!}x4E_I{pgh2>UVXW?%$pPf>cCSG~L*Ouu)DZ;|r<<P_1$2+$x7eH_A~Kq5_3%mStmVDONRFI`IMssthN2;%l{=qjqx5;v@Ohd^}#v)8f~BXp*h9)N)s9sfMhg`FI=~ADRar8V=@IRn3WiJXSBR-MP1|vxjJ0W=5LE0kX-Bw;I-nw>$R`>KYxh_3gejFhoCNf#s&|zOxg(Imi5-&F`&_+rPuAceJ%@-q@l0x7oSfhi-0+3$%B)+it&`b9NDx>9g`gIPz_%5|One38D~^%#;Dy&3bOB1uZNs8WI)@hvw$7EaikMKo9D}f!Rofk_RG5`e!EVJpi!L$Qod0>N7dH*{J24l#eo%UQ@BDUYeK;<f+{-a5M&dl3}e@&4x1)K1Ql}nkMAv0!LK?Cn;z!Gfk6%Qmf(6wUp}2XciV@ET(BW_Th_*lox7Y6b3`(qoYPEC0%$5PvTgrQczT0mM%z3Q=`_(=0$M9=kPR5BFu7;NF=0Y`AjrQ3JJj#67o2!lfxOk2q2&o&|9k|LW9FXmZZQ&ORdp`YS1jB0nuS0EM#Qy!Vxm>6a`);FbWuOc@Pc_D2X7H<%9$hg#t-QXGHp3fJ{gzwJ?YhuVeW@<--~nN(%dpK*5;6z!4BnMK8)nXPT5Ucx)bQTGxXN_NG*jRHnit!Lx$qhRkRf!tP9_Xa|ANLmlc}U*&&ITnnd~&Da`iPB1sSX4CAn=Ia6axa<sl<34XsZt~{Uwhx`v%;eVYWMnu~;6&o<c0&Vbn%tBu$|*g(k-xJUGrhBlDU(`!wz2|u=|I2u%Z@1;yG{eQY$D%IN4a@xrayRWZ#K=%Xuvp%MCw|xd2^zfC-%<nxXn(d6;nF&LoPqsM9i!0m^;p)R>zGgn)*Y-W2e&r^|YG#i@zBe84no`h^k9*q0qbhAN+)zqbpkcHf?B-JRZ-42ji2-4ti1B_Sxy#G843@nAlM<K>@))!8hYVAy+|r)FK@^N?a&#KVau#VgjRp0gr_R#YD$qLZahQU@_65NT7fc7z++WxLE9jgrj<>e6)P%q2j^V-6)2L&k9KuoeT!^3P_lsvZoLVZG`YCSo|awK8%btvAE)O9v%!_WISM`k|@wY5dm7@Pr;K+K%=)z5@<+h`8);|jrCeSq6s5Ezo|1f*K44Iae?lbt<llFHcTouDtmWp{0$wRjA2IWsg?0~>{4T%&9PMrN2?*hT2T!i3binp42?38cvZ{QBN-ABm3bmgquxeZSkYj*vaq6(!U{=dgdq47GLM5qdL%0%Cj25vk0Un#L`EV7vfdN<n0!_))CevFB^YbOgrhlmPb7&(Di#U~ODPB-C?;C~Q_)y%8n6ZzieYFLBohfGOVBWnwZc3+0Bk5wKzJZL3q#?7SQrllgiD5Dcrcig6NznT2y{3od0`kMBkPS|tjB<o0b%aQ*y|nRXTO@vuwhtxmb$tn%Urz5c4<21T;9TXgZlr2gXD?%@atvSIiNa;N<`<Ty2FTy!;9j@S!+bC#c81N9tI*sK5w0{59#CNjo!ydDa6gfx{yvzPBe;>(MSvwQVkktXsiqtvUK4|0zf`gg@6+^frQ>Dr261_kU)@-kUSHT5VrEN)@Z?f;*_K)sh2h5plCf)Wvk%^y?iZO)3i~FQbUOWp9sgsvz(@Ba<+KtmSN!7Se-J<z?oP`2!D_%kcUP=8Yn0LfkZAfYI%-&8Lj1EAx+2v<io?{eJ}<_D!UOFh{A{{j9x}UE+ZiY4`P$$Tg&6QcqFGq0t-knz=4*Q)gpm~v3OjBG$Y7{*+W5OWE;iE_~{bN=qsfQe=T&LCm9V#mobP`Cc?@n@G|MeL)mU5%!4H1<M1ZLhik2nGP!U7m86VdRxVv@ImJsd5hDKvJOt}yHI6#Y<N#$Fj`GYi`FO2tBbU<8Jcf4cF=V92-sqXKbfJ!Iic=V#T9aB5`Boa5b9U4Gu+#N)EmfD@zRO2ZC@KybPU;3_)!Ue$ER&_O0e)mYSjc-TAsic`1nMFAqonI)rOTR1UP;NP2=kSs7>qzz8YHacVD$kl4FAQcEH|00T<GF!SL*(SC}C38mkQtL=^SF0+?==TCNDFtw#1hFzH(6;YB%iEWn_NVD;qmibn8vo(;@ph_TB77f6VP{_}QNQ={8xtu{LGb$nIQY_q^Gx_}IPJzILTDKdaOBx!lcn8>Xv&>wa=G_IvC0@3J}6&u)j?d>wJUsdFx8(^vQU-!^%((N*1Q+gg9Kwo|v*v>SgHACsBmvg>u<e}~_w=+-gkzoPfP?mF$=<#%sysjj@bzVCY1-xt%hp*uRajpMvGn<MICCVO4h&*a9A%v(42U)1f#cWl>E8yo&2ru)Qhyj;^Wu^1B>S@5D0LT>81{B0esFMp#iFS^Fd>DU=v)9Lbmy7O(@>8`c6f7@M7M{n+s`@OeY>vzod>^4&qopa8mzjF<f-MZs9bl4he%gn~|Q}I7hU7|a-emS}~b-eqZkNb#3Em9Ht$HP6gi>9d}kC2C&G2#N5o1OQ&SF!uuvud(0=iL3Zd3D*fn^}32lN)neW9PcP`o5~Wx!TIS?d*@;&|g=bem<@?=Em#n-F};6rZO@*(I+wA!z1#`8N$$aB+Ba6g{GRaD_1vk=}6KL8}3dn-Ta%ol(zk^s_x%?8zZ~-q$0j-Sx!A$R<=gr^76utSzFnQtz|ox4EM9O^mT{Z?ys%&yH{q}EhBX7g3+qbU@kHNm-(o)73;K&2mk^=0yA<LAR3TIBr=IK&7wGLek8+6Qi)E(qX;P!6$46$V=#k^0tgTo0U8)h7!UyI8CYx8)&1#gRKQFdxWMGDtoC)5(O&L)@iS3>rnzhRLK44v@;d;nMGT;(A`DxV#pk?<6@I$>4me%ja(Ng|ASGz@Yv=+o^Adr%G35U)1C`U;^i3d_s9&oGQ_mbk2={XPNVLh7`7l`mZmNcJl=!w;^2xq!AOJye^BL6v4VZHc^lH=yg-RNMXLd8mFR?zf4s~k-PCI6f2j7@aP6IzAjFWQD89sex_`~?Epg97wAi(qr5+JAoOwh~i5VI!)nuf~&{-dc8M>!<IYbmqH2)@0`B%=s{5O1w|GXxOx;9}$j&SvFD3h2h9@MA0^W=KY5jV6v)_f<35)W%_1b}qK8hoM@U|9!k?vz>e{StBcAxT)inr~oRfr_cykB~PbWG?!sHI8DR=j=Hzm5&+Pw-B+A-w&Z@U6Q>4E|E;ez!c(acIDn}C$G9cRY@Ur5tV70v2dJx`ECQ5^x(J{=ed*pnVOvfS8oUXz_1<*FAFneo)Q}=a7RAf|reGIB<~WHcj3HM88vpOzZt4u*TL|osSXW+@8PqsH?Qe%&{R0k<B~^7~)bWW{YP_0P|MW6Y6vgF<R2lp@^&jT^LFk94{U0q$tHgQInGZdgh)80KgXYb2B?I0ww^7R(VK0}mGKrz}G>R(yFGwqYbp%4+w664*bN#AY()`PII(RUhXIY{Ag#H9`H7)vzMlagV%3OD$beapRn5y`gr47=wK@;uuNC!TiQORw?TM;k!Dk>=1rrq7cyZ4yp!@WL%Gnn9j6^nsZ)FrjTOOmb4+QekzO~{u?LbHijH1F%vK)TVm_9%|hNwkT4(Py%6odnrW(b2|iF7~Kbn__Ll;W21>S_v~k@aW^qWA#osTd5Ji5{VGAU=;;`hIJijIDu(UZyAxMabu);FgPJBmmJwnvM3_qABQxoHqoL4YaLcEE66}jXjlp>3|1Klpy*`+9ZY{R#lbp2sLiB=n{q`S!6#xv{H3P9>kHsNL?XTip(12HfgWTUWPm7uxma?Y!OAXG;Xf>qd6_Q+P%vj7E3+?@HRwW&??YMk!mru^K<KnjhdVtSF7SrCGBpk(qOFPhl&#SbIpwpEMsJO~wMg3*%N@KlR$~3cFQ%U*dC!4!a1`|QTPNMYK}E<QjjaRLkYqAWD-8=X(P5zTa%bgXWO}@=lzjD@!l2??!}qlGl89JWCqfw*9{5^w7uXt&p{GGC)mzr+29L*rBK>ThzJ51iM=r6Vopl%_R;C@M57^N<RMitYl94@0^3p$S==};1Z(}>!|L2zCt6K(k!SIkG_jL!B1Evg8O19Y5v53mam=Bl)ApP+Il<d91{_k15@j)y9K9;34Dd8VX+)2ZFQb^>H__>!!Fryp`kC+6%UurMaOi$k`7*`3gs%ZA#>I&lS>x)&R&Mf%i@cKEwhrR0G+r?a>;xf=^REz65x`^<J3$GRj-}Zh8q``bj?xm<dOfXqJzS!(>6a>EhK;{8v`0d!JXHQJ<n9DJlo+75A6v21&*ymDqh!35WFI9235M;jw#1C)v-*K-dJhxdC1&X-DGV>@-_*ZU`by&TEdk?cwqT@wWOR3X247Kpea0QB1r=c7o=OmtC8@k?)>Y_2m0R6|@^*08rv{Dp9ODijDvgf+NUCAxE2)5{d{xd(tw})ITMVjRBK4S{JlQy$;A7zJo$YJf>nXq;cHDIhel^WJyX*s3D4;Ccy0;wRAX<T*^<klwe?{~@kzLOhu!}7)=X@HI0nih!wI)d=8f-ems1uqanOfmR<9FESWF>R@KVc}5V$N@Yiy(6LIc6X<YB9_q$x&CC-K^f-{DCR5NMbBGC$)AaPz5I_u`;QrC5YW%*9WcUR?)NV=ipd=MSZ1h(^I6sN=9vk`I`X|N5YslCz(gSEn#!|IWR)Z{&=E6}!VPmT|ExUlR;eqhPa$!TxIL}m=ZOA<1g+{&^aELP<B80=ilh{@eQwe9K)|Ql1||f(QiZZZpFRA|DE6chf9zv*C>lKz(w$DG)qpv}{IdS8&t;iqd<paA--n>kqJ5n&{+kq1UK!T2ISKTi_gqQzwTL1<+%CHbb#jJL5k%OaDhsSB*o!{T(i%-`&NAYR(n}VpR_oz*YoI3LQPIp;lPg@wxHM3Tr9gsr_9@F__H0B>8$Q9JyPvVB=A810o7VN3E{bD9i2R*;0%ik~o%BdZlcKWfy)n_DeIhKHR%C1-spqlL!EtfNpBoaDldhU!=WS3^KTe2X4^u#%4G48X7R##o0={anV-C+a{pP?JHM}&E&>G|v=u`yp%8OW2oC^~woeJxRr6^;`poWPBUnF1DFLP(?!Ul(9Q(1+FgcmEkY<|Fv{LH+8?Lgjgd){ZuHpm!tE4HZZynEhm10c5J4{=k8c74r{1?wr>I0-Kt^h9}Z!4|u$bti|o4r2BvB*w`vb*Wmz3=28L5~{{u#qd$ui3@@^)vt?SY8jzm<l#>}o(&WN*JN|oL+w|Ow@EP#L^=E6Rd+km0Qqj}*~v!HHc-u^i+)avI-HuVp)f|IH&2OiQ6+pt87VC1rh;z(?}bLni3^Ih%t&*I+oXXn=RtRXJyJ^trgP}OB7(pMm|>tB;C3Ss#-ugZjL8&%;pE)lmGROgo#8_Ak{Z7zgg?2x1=q=0hxVuVA^Lo6k$hkBdhw-=4hzq%&KEOe3rFr}NofnBi~BO0C8+<wMFkB=^E=_<j><LYwy~`M6dr`Y&w88vAb9Ybz&;<XBG*PimGfjQ6U#yzQ*D`oGtoCa^q{ONy)7_8yxZ9WY3`N%O49=L+=;4hd!~@Phd;^mJy9!zJ%$)Qh1Zx@p$?aXlD|29_aRzpRRcbFvB2=t9WDxNG2ywxi9*W~l(Ic^-B1<y6=1yZi<ugnFwUni<{$)to1iZkbYc>?uowsA3Eb``X1o1neiO#1*|sVZ^NGWLsRjRe2m}h~6qWHmKn?<N0QZb#brj9zX5W(<2m2)nnM$)sYJgE~SDKC9pgUHj*>+-Ln}`P%QX7mEhtGD1vsu{uwYN7x!7<9W)wc|!<ARF~)Y?^`3I14DsR*7DiSaq6X45veIhSTlsz+<)1E;pz?r36~C$G$mP-gIVA1HwXxv>e#EU~*0MVo$3bQujxf^Gg$vPvSDS~c2?1XZD>2|~bpZ^MY0m%-)bYMuvuHq}Ghv}VF7WQ8tTUz)+7e|}5Ml%hc#ywtm}Hu!re>EW_KpQY3oa}F-$p*EN1%ay|)=%9o_M=THlsN;n^ma28YYWefcTe5j8AYFjaWP3=&&iNH*?%kY}1FZyQJ1~|g$nG_r4j~yg5V$I=);!{Y65Wt_ozRiP$<W+WN@u5dW`t7rI9+t}5y76oCyWJ^wef*h(})5@RrnPGRq0wN9Et*g^)5#<I_Vc1@m$At(kcIJcaWMQ5V{OPNQFh<NXl^ZPjgZ+Oxef7xy4{X8I!O(DDc@Dr&k@dLyojDIhV2M8YD5lkC@09vv3<)ePl=ze)P$N&}|x-CvjXm&888Hw6w7rPP?X|&cB8%{@y?s-*893Nyt<SSiV44NL*(u(Dc$^jue|?EOadPQY=3OBKP;RMJF5*R`Cn<$;`N|QC|pF(Gv!A^+04KGUVF<L^EUq?cg{FEjdqyVv7p6Gx1ieJ+S-{urC=*UFy&nt@DQf=15oCOC`FQQP0rOPljEcQe|F4jo|_|G=j0-8#z{i98%cYXp8$!SB1b)s=U_mriN|Y^g|=<haRGxzuWdeC``SvehB+CHnQ^cJW0)!s!S984JKf!woxhO6+UlLA+iTHmcS@i3GBvFV}e;3BcAAPh}13(6!DMW!*$mTFEf|Y&J6LmBBVPE;O-T8lZh8u{J*G)S6+Y_I6Jna6_zIV?RBBL;49<9>KH0^oac>EFDJHQ1U@^bQ;B27b!g@dO->|tnNcNy^MWB~*7i!`;#F@vCJ*wYUS0*kY=*A`58OfahXejO(uJv@{=HJ!j1+F1vt#<Ynk0%zYzt@84VO_xcI_v(ge-G*gO<xc%ci04S%#KZBcchw;=U;X70=jXbKjC8zX{q-7|??E%LBAfZWdPg5Dggqo(&Y@WRx*J-2w{89Nw_9;hD=pup!E99I{*p!rMejE?ws1jODx)=pz!9?oJ`prOw=UsT+W3@Ji7G*lCp*!bNBLICWB(tsCwL6hH%19HQpcekZ2x*zU5uWvDP{sw8!bbG=J>FV)4F@ARKlziwuFR9Bn4eH<8*Con43J^I9h?HP`Nu(sQw!Zq}Yjn6*AHQO=3pmy9DA`+kviM!b6xS4q(AF1?87?li!&!A#DLSAs$oh|25t3pZZ(9dW^N%t*k$(=DMmBoxh_R$7)HZ*LX(gdL9hM2q}KP%;5O<HN1BQ7$~s~<36U;4^}_NanM8r4o~um*`t#T%5agIAY^LLg5IbvfWi8C!|AP%mUjbD9$f($Lm3$X|IZmtCh9RjF97^l|}6ItAO9r`BN-J1m`do*|<JYuwVC9}gI0%s_{h20JJQ2Owf~g6;TsC{7}q>(b^lq!vUL2x-jtSWQ1%c~V{6zx^0m=!y|)UWy1mpO|LxPfnL@cv^>ZFHQc{Q0c9`2U4tg%?Lw&4w=c+d~Yk(C7A;?kF|g1ouTMS9+(crN5IMxoQ}3kgD3hY#<+G!uPKOT_zU+<f{6jVl6dEC(ISg9>tWIW^s|eC?37VW(oCWvaMN!swiY>@mXAootDA<HM|-G~anpLOlf<Pf$*}}>(k&z&eOLy{K!Sm5#I7*TZVzD=hlCQ@y>}WcDabP5=zbH9`TG{@9weE6(((XV`RZ);3_)4>oTTDHs%{BIVYYDMW(w`V5@>WbSripqQA+Qth<N^fM88!N2|5Cg?uQEJa#Sp$BE=I)0E<<c%3q)Kx(z*6xe|u4AWnh-tr#cIMwzGG4TxvSB9{Y5fx8E<wO$sbZnnkw>Uqyj%Br@zd%WU+tIk+f{!Hd{%2tal_H;6=48PP|UYg=P$bcLuW&Flm<2$S9KnxZKmG|eARUysFbZUc<s7hg5*X69Mz<|%Pgd(&J=q-~-LNp!lI-kw%c^@+C;+XZ%%SOxC(u;OXR1_7FhOm(c1(6(PJt#${atkh*E+#}eD1lULgWbzbprWN+_+_9LS!k7R^W<-VVMNhJVS>ERh#-Q@_5KIKWQoA!{Ehun1m=yi`gZt51Dv@I6_h6<_@U#KbGs%i%!cI5a0Wg1BwlzjUI)0zp7V)oO0~GbvuQ1!R#Bwn%t{r|U!RfX=FHN7qtJgL5|q#(t+XW$zbT|kQ0!)h0QBcIidi*<0BgnSog9|`g>6~99ZeZHawr#WiHd-cJO8RjF+mwC)5a@ZH=JFM*bavbNU*bAGpluR2Q+SPOgIyn@QedY#kez*0mNuSW?h8oVJ0xm*Zto(Sn5oUJ1d&KxvVJX%Nklm=;DAkAY?}k>;$w%gN4Wq4oc$qw1W29Ok$<c*LUvRkK2ds*drInmHt7-XS_hXD;O0%;|^N|B08K9dFCibNbyMup>jIjtAx<x#0CUJ^GRVn@)PDuneYvbPlTR9BtEPhOLy{6hkA+$13}>a8>EoZja8Lv0Tp~!%V?i!oKlEEOi^!rwo{4^Eim&cnDm}XK$&!xn{Ytr3#%;*P+Wh%exiu0Q-Dnaze2b=U>9=EhszYsBAzEX6k>j0!>$B~3!?;c$CO!A!JuM=Zhbt-rrx7x_A|VExP<4a%h<sMMR1*?L#C<`)jtsEF@l_QJ*3I${ot0ijb7X;cL$pkR~b#*X#J5V`|(7qIaWsrbHW&<GYyOPW(D6m^CnyAGgg+RxOh^W$BubZDjs`FR-{3#M~=-A<gBPPm}<M^uux2zlr~P8d{&{%O7PrD3u3gQ<vL*|Vd@+AjjS8P2fGLah>*hSfUh+N3|RLWu~{DJB~+s@4pM<24HrHpsdy<2CC+uU>y+ScBGKHCxGuSj-jb+Wh4wr`Yl4SF(D?0Q2pJP#`%ON;Q<dbGI3^<~d$lYzTW<L#R({ZnGz_(>mv7$;UNnj&6NH~rNLM?3BJS1{`&K#SmAYmZr9-xz!Kl1Y9VTaq(kpjO?l->T&ei*<K=7wF+Kt;7E(D|}hj{43yul}|4d7I);7|-?g`^Kr9g$Uh(=ZSUTt8CeR`qB&<MwX3$lE7f1xh)8;+ck!K~g8(Y{2B-<xnivoife2O%zbeSQX|H;buIqy;P}h$t#pP3N~9zZv34%25GgogF1R3vP%ld^?7r6j41W+Zgdo~*7nR#Rj|v%Xrfuc!B9KR@Eq__E%U{biyzo4?dcT9L#^G<@sOc5Luo{g$b|ruoc*U>0Z&oz8-KCUbSbW7-|Sk~&t?sM55@rF;enR>+e0BW-8qi`1PV&+RLlkv5EZ>X>ug$V9_@{9TA-T~aCF!(C1R0yk|=RhSbPbEHg01JFmS$OKniq)ezvgodRL!UN$VR%_gDEdsFoIGo7Ji?zcEab(Nxf(r=GZ6@m_+=sK`iT@25nn6z{-dc>gFtCAcC90pbxrtRS1fb-e^%kvfz8!(_u+q4PmGYBsKgUA|O=5FQqN+8r?^j5)N1DKp3x(!vruvon-E_(7S}&H;Kj$)K9fE(_)+u_S79%R9i?u>66?xFv{&DuIR&lK(o%Z)s(ek)3$r|8u&>x#e*ACd{B`WxTi>zcxG@djB(~8|Yro0lAXaP+U=GKWkuNctR#B#F>sQB?k7E0__dR^SoYS$YroCj{35kc;5h)bU}nD@ex_Uero&?n_AqoJSkX%AhXR3)CUy*9bh5)Ar%s0v02See3iduNv|32h-~%&>qTgWQtOXDg)030l6s(qkPEpw0f<m67(T+}_Z-mnjt>Prhqmt_<1$e;e+EMrW9JA+Q@M~1y0=P0D+TPv-f0jx4?mZ$3ooFd!5pE9jxJgp8jw**7OOr3jy)+pB(yjcR@U4M9B->1T-JqOGjNx#$sv>d4?s<nkP_xzAXu(LZ8eDW)5X<%PFJnttj>tB0REL~W1kYzX^N6e8+cOg#??ZX(9{d=V^S#Ly!#3;%5k@GwiQzq!C!hK?%NnKN(|dA?Zq0pJP|p`G?A5wE_*TC+qk6wY;@rg2M2WWF=iSLip>H0ITs{wbPvq4rW|l+oO$RMeR&dp?ZQq^df8C;$&2*x|E==jC^?SS%T#sjIGEKYRX%4LH**z#QVN`oNeUouuq9R&6ywox3k-@eDMW52YXi3^*?P{)=M0GYWSK{q;^&_xiQ}0sn?JcMnA3^ta2m%<4G<XjUh%LA`3bdnO>;n3pP13gK9Z$6v4$pjdn~cZ%}IV;5#=O4nrlvul5z>2qH}W)k6Bh~5AKnW?Nt`yd~S6qmZG})SC~K=7!FSXd&RVG4Yu;OUpz<Pd}GrA9lAqC7L(RgQqr#1kR9LQU_07uO_uY_a5tey2x@lWev*k^`y*Z5T^tdWxiY;Q&V6X>`DNiP7J>i$Qm$;JhM;5Y;=ECHO!a|%l-{A#E+}Q~Nw_)D08V5snS3M5n%?-9*Tb|#x!K8tec=r^<0Wz%N{vr4s}%0m^093eOfL&46Hr_OtbKd~p_!^7Vph;I2YDPmiOo*u0p~OwD!*&h`j-5L*z8?)U#4<Ibdr;k8V>oxu#?neHRxHwP=*HeSY<G9i4&B=gJuLG3<9!&=b-(eSQ2%>kLltd>~!Q0mawG>5zXb0BHBb0b+<|{Zs{b2u4o#0=H497E_WcJh{N;*_rwM!S^)Q=hyQsZ(=bW#LSNEH%KVw`urJp1W(*(SGNr~wd*{0$HINq(2q=WPx&>^j?Zu`jwnU)g*xg=L?uk$cr|kcWkJF6L4+4`5egNU_pA{VA^pLGutq#EsfOUHDUt1#0p%pLcTKHei|I#4wr}zcM>OAM?oTcR*vXq8+eK0%1xvUL~_-g#$B9msmzDIuonk5^@OYFHr8M}ec+L?@F6>QMt6CZv{h{T-gl!IR%|HNdeb<gB}Zu8t*c8;6;y3VsG?)FRoi(e&)rzpY28a(P90)2cTA3Z+@PRe>`V=fQO-3<W%F1;Y<5$QZiy!w3=`d~7v5BGIGEQ$fl*GAzhY8s)0SFjM0M;-jJ3w$ux5*lDatOM%507i*TVD)>CghbH(Fyi0iKBzl%2}Sf6Mw3VfEVK<_h6V5BnF!pXj*4@S7U#EeueC&?cBi;ca%a$EGYvw(k3*2kB$!%08L^;$^h1uhIm1#c|A#|tv11~a$W3yAE9{z@pluWchDENiW(m;`6?Q){Koz}gfy*>E7Ln>Lz^%-%U3gHN(u#UGiJ^Oo<(LG;&I*lo>9ziucFuA)qi{FVGseN@FJ7>^89#Xyqz|iB=De)e2sN81JJL#b=Daii5NL?%vwujJ7YVvN{2EjOR^cc#lZ;Y7Nt6j0wHu!-UkiRKwHN=#l2j*hNq}5Ceku0}9{Rw1%VZ%*^@*gh^*!U!*atIlTyjwe^t(dtgp}jG_%gf!P$tYf3%pS>4z{Vxrr^c_^~7@Yam%D-41|)4sRqHe;HD<Xz#*I<M8nY>6y})l=*}EUgcEG)4BX(W%>nmjMp&YlMG_W4qJ&@C(7C3@ZVyC+DK!3SIuHng=9F5Tz&ayeTUyoHvU+PNC)mva9hAxD(vU)(adECvDSJ(%&Im8AL>H2LbJ7tJ<bPr3IBOAU*S-UO-F?a>n9{4?%hswlFlmVBJ!IQ*r4`D~T4+L$BrzPk8l$T@h*63BPv-{3A7WEXSw0M4GPQ1=RGtX{+X$`cwy0t}M^S#z_=osH#s^{N!foUgR}#Xs>xWmwvyPfpFXe62;eX@x&Oog^402#yWQa(Vde6%Sh=d-ySzI^wIo<r}u8^Ucc;^XR^%$v6Z+}5ySf@feW6;g5>P~1?#gyc?ZdINNU{E}TNW7XXztLX*#LQ;#V;T9-lOReH3zZq_@-_(`fO+UhQV|FU2kD7roXVKy@@f7f8-Gg-#}B<lJfjW6wn{C}LfHnSj!G0rAD6#6rQBkzl*|On_Q#1lUE@%WwpX#UDj$dqglQu<YTl}al1mcSb`b&s(9IE&7E|7lW}&}~hTLr}2V%+)S<M&2YFU~NH7@Zv@B^lI31UOy`x*=wW?}Y}0M(yRr50>C(d%4y*s$GHb^TAP`3YpFi^j6;8K_}`T5>z6EdzTD+C<?3B{N17ID{J9iFH0wuE65<UCV|@*hH!28)$AANH?*FP)WA3m&ECQCnq|B7Xr{$j8#eir`(Vsax!FUI{@zf`HesI{#F8o3E;9np(c(f+yV>)W(KH1JA8wv*;YZ{<ElB{FC0(3j@7w;aPMOi?;{N4Fl)4j8P&9k=aAm;Yl!nUqnaGxuBBxg9%8(?=8Nn3!{f(Tj+!{1X)~)5tM1Ug;<3hXgh4u19h3@Wks@%-%xdFVfu|c8ZyjvMX6y*>XNXv*JXj%Bosv+$+ewOkdfo~lsqJ-X+$$CtvQ^>m|A|Eol?}Ib12MkXI$%-3n7;I2%g2DmSJ8Y+g!B6?P%v+SFpNx-`B02aK18BIS~FU8oX@7Y4Gs68L+1pHl`2{12`uOSvvIQXlxjFs3ABZ{J5i~GEV~Td0(#MU;fLBPY^yhB8B7om;)kC<(O2((MtMJ_us6XF=h6IPdCMI6#V|A)56-d{1#<qv$0kDG{#NJ*eCdRyARy7p5@_>h7`To<{D*ZPKzFFaY2DM;D0h#ScL7p;XPwK_#92Qw-vK&pcILi5L|88Ror-A?Z390-_IJgae}sAAirkc5{<{?+25)8e9guJnmRQGI@oIN7nrdRd9P}FAiE(G2D+c&V5p&RE(@QI$X2u{PbM15V8drjb)+HFXjf=*`EPX}h67AfonQWREJ9_~tgwr~!4W+VAMkn|bZHR>x_~RJdyR=}GuX*THHH%rVRVp0q{q)i$)g=PrKSE!Pn9G1E;e$>#1A}z0oQ8~_a+NlcbF$MflcU47V}1hnxXV<|&em-7q#r=`ZU27_mZ5W+jDp&6ElNIZII>m9T$ry2HJTfRRri+#a9b>)_SiamC^^oL7<VQkr!+POV*~)X$ig1sMY9WmEM?pQX{7j^SX(#yv9$UOu&OzF??c=%l~-Y-&$mXnsx0F_%#|%Yph^-sH~6RU7=|0!vs8B{?$Lmb@9Z9hB$Owq@I(;@xR)1FMgk7M%-S_=MxDVZX}gq!a%KtUK{>GkI8bMR09{M97)dQQxpJ2?a2dmHQKZJhjy=dwY@D(4nOL7mRr#3>)5Y~LSJN$NMmFZQLgaYphzQ|BocF`XtNdZRLY*~BV~BlAVv+~W8{msd<_TA~ZNwR|;CW}K^DqWD86S>*Tx&X!B@a8hR!1GA#{S`M!UFenyeS@uinNKRE0cHvl6Q1w^^7cVsd?lzmlx^~6&%5N3Coxy-ul?m+ApBSem-P3BFw&kU};)`w@|AN^R6XyFmh~<a3Ej#p#9REbp4egiUcC#S;>j6D6l~EA~{49F6;$FFdr*+2;Ds#O*&Uhm1AKi7nK-0*L2#Y9so*@#MV>z#aI0hs=h;FXvoCk3G@n6G=kx@h#H!%QDze=_mKkC>9X&0Ol@V=3Tbop5Ye+n!|C=55@o}B<hYZR@oa;!SOS1wA*zGzj7v9Oa2^P=jdf}?dZUD7%pFw!WjU+RRTSETAKiwKf9tN7v3i+UEf|--G};3CekaK=+&xY(=B=RSGE+QL0Q(g3X*OIm{b6GEQx9$PBbr7XWjpQQhzD~t+5_Fb0cera`)h3JK#Na=O#$*4@5Lt**_&uZWjK%*6(LcMEc|qTtibpcoOPE5nt5*UjL^7jRBKef>(w0DB32D$J=;-^d^Up2S-$}#{TnJMKqA8&sI}<}?Fh3+w8|r>=M%w{aKz9w_8Io=v1{$&3RAKGLGWuPengO59q*p^E{TWVN^gKJr)xsDdGUXEsf~m!^-Bxd@Pf3YikB84&s#`2TM+XT(OcK^NDEtP=DmF4F?Xr!=K+P;fN*l9XrXkyebY~ciCZLIDP2n!CT#p^0lVg4#`h`P8uo>*>$%5}e^X4sNx-9kR|W}7?J{n>50H>?GU8X1+<BQqKfzYc3om-F;1b0PI^tjKMl-I>Qf^=$e=ur`>3!Gaxkf&gabvH4fSL+(Wp-5)R+_U!rQ^!Ft0jGI!J;pvdgo@PhRh&XF_~36vNh6|Dv*sOEXy#mc3fxrtafg-gAg1SRlP8s^m%{^{`o?t{79l0r)C1;@GezP_2mw9%|vCYQFgPcV)9Dn>^H^xf^B9#1EmTYqyL_ay`!=9R02APd=?>3pkK4t`AYU4RoB4U(kg|+qHxz>kYGuHej;1^;2_QF3Jn(ss{rc{R=vZq3`F*y==>~w!ZMD+>(?#{%459Mu{}@y3q(^I!)1Jr%08HUWmh=FT6H({F%3BY^{ktC`MC}W(qN^^B68Yy5EUAosK3Z=4<|WmF^zo6G{l83oj~EaWa3U+t5IlQE6d?j3A$KD9p$Vq83_kLyEclBEU|iZOq=1Y|9%(Y_FHyJHZY2SsZ@0(wH9OjunP)s`Mueg)en1nCm;ICpB{%n6mJ~EW2(B{FUbB_6|S{10rm)jreted_M?qLZ^X=ZkY^b1#I6$>8Cbhqj}{|6`6WdrIW%{rN~fUQb4igQwbb=-EVw5PZjR=vZ&>l`-sGDM7egRUIMk+Efxyd5^)`^+<Y(s-(4CmKy+#v9JyCajl7;2QA_k<ndaMSw7r~{Y$!n8z=&C8odu6QYs>cL^P%gzAi2qXW^_BBfG(<=<Y}$Rgtd2+o^>=hthXIK|TW_JKZrC?1Gx2^4v7ymHNMj`LV4{~EJ?>O%nJ}U^_uvE8Bc7z+2R#!yA2%h-urrOxHW7c*3_b|>#r%+nXoajsv|tRap6g<tmf}jVL;tU}wmHxa6qrC!COUL$SOM~(%_W^5+;XYSb-{19p?OKmL<I^#DY19)Iv=PagQD`>{c}^D3P^C!Me?|+a2n8oOH+v_3X-;{$XQ=2QY`|rW@@A?F>|0p)0;6d$q(z{HgMFxcdpf{Uq9afcE$iRde-UB4)q>lxWI)2S8ifj9{uzbl_a2_%UBgs4d2Sr8(U;WG&A4sM>cul6t!$%ixIprYnX#=vm?d@ik9%!JM9Euh8{MIuWgfS{@*Vq@evJ$lNM+wKQfyA21m2MGNEJbEx2y*7}_f&RGsle*lb2gSs$3!`brsL?MIk9(>U7*Q`=jL-HPL<(A5gxt#7D^iK))z-<Mo51SX{G&Yj)*5s>G66s6`7rhbXZ3mT8|_Z}I(c@O)&#Irk|wm^U%03m$y^z*CVT{WI^!h@n}M>hlNYG0o|Pf$@DRXiC<3IH+_#E!f3(us_8tY7-y&=r4p4v4bq!QqQ(T?GA;$ecv)`PPxplgK<<TA+!~1?i&$)oH|`)Qf?g`d6WmuxN^d?F<NX-#M2wWcB%J6&p0Vihab_Bo@JE4FNVY3DKnC2T{E!nakz#37oS+Z6naL_o0A<1QC2j15-($dpX8{=sUDA{M0TQwGPF-a1h>2_6<XWp<y3QL5ZQ9U0D9cNlk=dS81+PAa+fK%fHf8l(V1&6}3hsrb%e%JZ=V)tIB#c<MNHy;2|u!!=ju1?dK_ZuZj1djg2~9u~m_7$hh47WmL%Izd@lh#O03`#|rIj>;NiS$RjAKBNllI%h3gT9TUNcRq6sb)xF3ojZz*GahpC01b5AAdgUZA@x5~Ar0(q$4G&`g8(+lejPt;cF;uQD^0dJH;48PdZ5>)fW8U^$c@7irz!dQ&#l185Z}-ZD{l24U6iX~H%MeqDh=%!C9WRB9EdI*Gau#NCunZp6$S_Cw8EzPQ2vzpdx{UN!*no3w;@W{~ga;Su0g43#d%#24(m9}2e)jDeER}>xK=Te1i@%&59M3$)U84d{PisZxh=+(ofkbh!;AA_Us{ue__t8j-%P_`cOiss?iR?36gJ1aK67HAg^qRxPlDPM3Nex>jJcdu6de|;m)R3<^c4v8(Mo3`*WpZ_Riy>IeV*CLDZAgHPXrKiM;;h)tl~7o2adO227jIs>`ebtXZAg5U8=K#)=6@>ax^EfWulq&Nm2a_?geWF)jlNVvHVdN~Q!xY0{hE4*-uw9}5dV@RVM8n6I+XPXbKMC=AXn5W?FaTXDP@mXQe;p2b!DvUzyq-|3xNOmba;nMK)ya(xNnO<WKFKdSL9PQk`T%jh|k#}>C6>!;gnqN%hL|8MQsCCWQ%UYK?Tl}qaP895`|H~G%}<?zsCW6EPX%QMdi}BwEe;xHhh_F8#*hhvJUBwqqyR#+R0UmX|2w`S_mew0dTkS{*sVYWK1Ih(@DdQQMYj~SD?X@aBBaVLfeEhNjP_hx1o0uW2>S!oP#&qSqRA3q2?nTS)j%*ymMdojEIQ}v=wr5s2gCe{hWIv{8?q2O=uZXtrP^@ThlO-aVA+H6PAAXa^k+xw$r<$n+dOhzNq@!loQm~NGM!Eh&B=z_0qL$f(%PFsC-?b-&u@f(>@<+&_uk%zUGKRg>@}u2QXV($`ZFLxA*GHG^5mx_|d-mMaPvV1wlHc_`FQ2{2r1cf<ee!sA|8x>}~5fz8kDw<`zA<#x}>-q3);mk1t9=ZElr{>v@@KfTrq+nexAkSWi1;Ika+tr+Q#zGGEvuyc#;w7c0ZiT8azi-H?z*?wIUFJ>b;I$ewsc3t~|9g$N-y-A_bCZRPLl-fnbyyYMgw>zd1XYjYV!TDE>P9$Gk_YBGYjf6x*jQ_}a)NcWNnVvfO5wIroF3oV1RmN$1IPZtis5dNa$P8<@2(jI#a7HZfdP17m?mhQRBG8#X1OYgp2%1eTxPeDpoWk2fi(_?sZqKFg^+EgtT;{nt*o4{CB7lc<AA2+Mqv_s-1wZznYpQ~y=L9zZwb#n{ZWtL3rAy?4S&2m-q>DwATP;@!*Ay1zpwpL1)@s8z|Mfd(8A4Y`1yi4pp8Rlz3uxhhs#xt|Uip6rsRDAeN`LR<fJ0{e}8X~7|nJ#g1ssYf|a&8X4z-mJA&;y3n3cTHECr*SWg7mJXD;XB&!Kk~ov@<s?u?K+%o$x;H0{B!a6>4~x9^>DD)jUudL9q<V#>o+5f=op<lHd(OcK{q-YNcS1n!uhYdqLQLTE*@N;5KdMTn~0;_yPdwdsVe!7B8VD^w1%Vfl4+chbyP=b0jhyMx#F~n>IAV1qZR?*p>_R+HoPLPp-3YJg?vv|L)Hu1|_3zy#*1zN@>XGiY5H4WGrpBq{BpIwpk4EuaBk)oCx4Y@_c0fiK5~X&$%0LIVi=2R=qMG6c1$TBES3))R}Bdi|F@t-yT`7*v(t}pQeRGedl^o;i@NT_XzxFLJ1^IzkAq2y~lirKk$t7z;+X_;IPR|OnD0AP_wE~z=J2R1l+u^om#>LRC7DNJ7vnCfQ4o)ZLEYB|KZC6WH^s%i==s6q>1VZz-}J-awK)Ff+1bxTuiQPYIj-VNXZS25fQhCudeolAkI{@Hc+K{MH7Z4kdPfa_@j}o@zQ=4n@f&M*Tu<?AVG_Y!GByw6$<z(eGmN0Ok^9ZKG905mED57XvkR+Vx??2E$ETW*ElxFEAh0YK0s)tY(mA@i2z)*i$s`C5YPD;j#VyTd?`0Y_^Bdxj-M57meCw+M73|<o`r{_<y+@06v*V^Xf?EGq#J?@0pG7+4oYVnIiep8!|10j(Sml$1fMh*HO>uNmS!pb5WS}ys{3^0YbD`%V%3rEH9Vti%H?1rdvdy{CWES`usZg;qWfZUjkzI1<8q62$|eEvc_Bwm%8I|Eh_ELF2Urs0dt0&j*^x0x*ev7+^L1Zk7#XfGKF*ZTL+4Ef9k>9SHj$c%giD{r&M`-}Yc_vmkVzxT7XQgI1h8s>7o8!8?}cv4hhW^wHL**X`P{exRzry!u?Gq(Q#z*eu(gz?LP7TRc%o)}!-gd1EHfK5h+1ixmfKu2Xw7&GofIIL49o9VP}?6x54i+9fPdX3s-*)a<<~PJsuwj*>j~?URVZBEr!e#%Q14IbO|P1$_L8B*@S41KG@<qaOMB&(xuY{k9J^r?r_D<-8+%<NjV`5^?&Uv-7#7fM>G^w}-}GY;>tz}RBGS2;&3wXwE&~oZSm4(BQNdn8af`|OHxEMv*wV&Dtvu4QL7AE0T#Kdkl);l;Jmzfps%<xhSh)u)jZd8JDPwyvu)o4sw_1nI70%=AGWQP@pVo@`Yw6vP$Nn5ILxu-~zg}|F?90f+?4{$4fh^QFnL|b~c3PaNb{-`6Kj-u^%2w^tms8!U??6#Z^jxaD>9b_!K{d!d-$MQS4z>)7eWXRm&X#dh8e#C%9^0tCW)i0>ZWhR_>Z9up_<V!^KKy{=6^Nfm9liJ|>-a^CY$ak|LfMp=MI*ecWI4GvL^^VZ#Zxr>A*sDL6R<@1R!)#X5rz&Dz<hAhAXnj3X)g#-SLk3AiDl*G9(szu8k|y7XUWL7O0{kcB#Ht@^pw^_iX(^SzceuOKPuS5W<?0yz42oE#G<<h&iq~Ne^~WND2wffrb05#0SMnoZc-qy^j<xV-_Tkk=o}eY45oa<xDkg#w2`1LZK9nuu@8|*HIH#jWrngP(&@Q`p6W3T28tz;dW{4W<vnNB4jC(<x@X<p5S--W6fmhtP6madY37~<;lu!!r9z?Sd{;Shuk#E`5yjc7YaME@`$;@UQ2U%la70o3_)~zVMPR5Y!dlttOP?49g$m;V(j$xBrR|{VDix|9JJ_N$<+64}UBOepi?7?{1-}5fi1*4MBT7DI#F9S}BNo7Of0Pgyj6zxgcuED1z%ZjVm(>POcH;3gcLA-+gyPBAw~dGKuUSEnM29Ei66{U%_8aNo?0!qeFwj^?D?a=R^WzcbY%*yn$z#3+sb#c9f~)yl&t0jqPZywy>T?GyPxwEe#Nt-REhRZMY~17NK~W}Npdo}av#BvSrg|5OK)h>3<ZUr^pbxx;PM)p43`nSlA>^8#Y}C)=f!LFJZU*$4y-|HMG@C9nnoFTFUEAFQ1?!<^s2h!@V8PCfg)TM3n>eJmSZ)AoLOJeJQ#pHl((a`+rE8DNNFv1wZF2nb*Ec|AQ@k4eJ2#?}678Ia1#_I~joO@-!Oa$rwMZSj>6j41S~dJj)tk1eJrSghkt(~!s9%HVRo8>+Xx6y|mQpkc)y{HJ<?L=>nAuk~A`;<&BxQYjLT!TL^t*FKl$UDm)1NH%MI`|3;f#ffnV$`il2YAXV_F>Ms;qZc;z&YOLa7kNN3>5RhMbeFaTp~>B2AszMI1s3ZKH!^r-ZGEd9xcv`dJUmIJA73rK2S}ReJz;)H@gQz8J6z7ti2ZOv^5v;c@{p>2W5^qv}n@2QIoNs`t<)fcJ6x$kF^1v)E+QgNeGtp_OFGFHCT`ed_Gy2(1&B3LAinmnrB3q7=&EJn;vB3@>cRX&hG)6c?Q37r;D<M9g25BZ)UYWRcYjZGH~`l8X+!Fh+cgU8-ZpW<p0m;1r?b+#E|z6_G3ySxSFHBD`SRyaTF(EBm?1H<3x*eBGP+d%P49`s#gt{P9$tVa&}dZ)jWv-@<kPg7Ju!1b>|w0;&<7q53L`d1?1}pxs~!y+}}^HSVTP<4k?w`0&`}PiL3W@;M6~XISHDKT=sw3OSGBAp4t~>dBAe-##-Y{4_7HZJKyib^Um{K;r6xaIj<KfpV$d8r=b(A+NhWQvUdSum@a=Hkp9m1|0MX9^x&s2JaMM#Pv$EqYkvYwl*u4Vh6M)8DCI_!!@8TpnIMpc$jH31ZYL(C1q*0Miu|F#uWF<s|v&p@5b+-zP&Oge61Q_viyET#B9HTtQs&_68wRxEM(=vKVy}N(zQU>xMV<tp}+j#(q9l0)4{uVCU%Hj<d8q9IRdoq?MkI`Pl|okc2nClNJdX;oDm{!({{o64ttI(Y&16v5X^I>vWMU)X2eCcK4Y(pCp`X{U;!$^oRonUK^;nr1^3hzM=c4R1U?{)FCND~xfeO=OYy*#iXYdVyZ-f$8&vUEb3UA*W6O|qM{8VzyCqV~UypQcxRYu@;qLCgsWDzNs=Nq5yi#_N0Vs~jmb2AKSyhQ}TX~pTnG($KP1s1Q7biOZKG;x{I0U|cy@;bru{8iSwvN(#&q*Dis|C&I+BAk0mv<+S5il=jh~e>-mV}!H$cRL0emMi*@EKRq6jV#~OEj#4QmeO=&|@mI6puX$ysp^<%-xXnVs9e?^r|$0`rfP}Ac+e2YqIcY#7=mOw;)aaO|a1Ih0x_NNPFzXVnjc{BSZ&nTvD9Q(&*;7(T@qUm@!%LCu7%@A`7TGIkOcWjMLvLPhC%dMP(N8R82{wf2=Kz_5cT0@(-Uy(kkF&7_K5%)DfU(O&_2h@(x&X2mVHhTs&~`#I`<66>jFoIl@C*4Pn<mt!`lw9))YA4NAJL^`Q6&vj)6>EOze=<qnCs|DP0s#?>km$Q)Ln`u}9RZzEgJjl01zWb29wZY}L9C|#@wccdumkK%5=X(>O#uC>!&g3Q=Xi&f;OfA7pLv5sA37R>?n?*>qz$E?S#loRM7(c4fgD*A<G+`sD%8`#2WX70C=2ws4N_RyG;=c5i03jz%w-%;0XX@Wt79O1Apz;IpMTug%s*24<{#>*h$qHUi%BHFj1oj8oYGnpQA0R+{u8IDS(IZoQyXoXZTsZQ4Ob-W#XBDT8;iu%}Jo0`R{)gGYlR5QW%512+5eZ_`QSCjEFRYN+012|ooGg4Tk3#L%Gp0#Imq`P;gfJUb-nacO6z?X1Oz$$-4iR#QI1;6)Pqv<8h?YarIr<Fm<Lma{w?Po-fj{Dv9%iQ$tBmDUuDyJSG&V&1p+7p|Omw+56h!m{ph+Y`<MTOpInH~<D4HPDcC6ZkU*?6_lD>u*?ei(&Ftpdsc2Q-#Hf*5$cHG?3y5GhqTJ<Zo@75eBC>mnSK4s_7!epZi{C0-g}(mFj#lzDe^-18`DNw(^0Kk8P65^SA!%ETeGNojTB5<8Qtjv*7k#;2!)8ds_ozzwc6(Hc3rc-T<Bp`=QnpIsYpMTF+?y}_JK`LK<#?dctWJ`*Ll;QUx`5QpWfq>FX8Z>`tM?iNtSxs(8YPAO2C#YxvbfPKJ<?G<~Gs2}iV9EcIfbzcxui(qda^5)q|`xmU|M2`6y9?+V2X<Pe|NKT6$tD8;H_s88cg#miuMH)%fZ!T(vinPAU2^?c?i`r#6Wu#MyX%n!~!^}t+Yv#5UJ~-G(B_TDG$1axdS?47Ftgez3K+WyQ%%dsi402bgViL?ZFC>#ajt5=>ddJFTd7je%JHw_>_G!qqU1b`$7oi}CEE}J=1|d!(gZffcL?APt3KGX}V@LEUF#i1{U`nnfouAI3S3$=V<U!>2M>GRmue`-2ko=V-@p#Qv5XSdDf+Rp&S-)?uVdecU;khm~p~sJ1xNV`}yUqgb&EJ2P2(5TCADrZABP3Cl+?nRd4(Vv#ngA!}0_y$lwquSSS8+vKbu5dE7;Z{^XNO@Z7~$71n3quP69S>|a3bx^+mfJ{e7hJtPL7$bOiZtdta4>AI~3|XsU(P_)Q^$TzY<#6n7%`-e?(O;I^wD`Ob@@NX(!99p*J0Rj&*l=9Hr(-7JOO&p?b<?3y%72_7z1Ir|kE9`{|4DL@lRM{R@&v1cwt6JMD^X{QTqgH=^FOQo$=9CI7a|W!U%~${2)t=T26bdeZ-cfO7&^&Vu8O_n?_r1ye0ZB(Q5|{*P<wRn((;MTH;b_Y7~^<At8;sVQz<t1QV=M-&dOSlQnTkzv1lrPlh_YS|*;I65*P7*W|&s;F!fy>lW%*~NklTtJ-}$dXbG3ag<i@zT|Nf-ze0?QDc&^#3c;q3qc-ErugZ6ahK}4Idp4U6>A0YdJ!Xvx>)tGv-MtQ<5o_whFcZ03ZNx)d9!>$pNg)In$0S?#xPri|JYo23y1LC!Zo8*6OQ`x^fg#(@;r1hv_J~M*WYCsa2<u9iy;_d~SzmixZ9}(UICFqTHY11=pphL`T1nxf1Wgi6XyEGM4Gwy;`$6)f$`%M=C=U-1$H?5h>r#(IdoJkuDW#Euy^g7S3fHjqxlhpK`_y>1JF?<w7U7YYlOTdr1BCAWM@2dKsm!a@i|X5pk795|emiJ!?WJiq1|-x=IX>Q>KtkL^wn7epQOE*3}hS?2km>{NYPKdxU(_3Q@@NG?wubRjSQP<8ey<7$Ol8msRvj_rk7B$eK@!Wj|<oG>48yHl(OgB=#V(DCuQ4dy*j>4xPHuqgJucp`3HJcN)5iIAcq7QxdIgg31FJRPfa{m`N})LV|?Qan$fkA=K})_px)MtK{OcJ@Rp3SjoS_9$vVSG3!+HF_B3b-GN~$Qc;Z`85x>$A+Hk^E#xAMD&KRmXMe}hhd*dBa+ru(JvxV<Vp*t`o2&aJs|f4kOLmY?Yt8ydJg_v~ET;ST(J>rCl+T!m!<q9{CP{d5AQ4W8$Shn{dO?T(Yf$wQ+>k_0B{ObJP3Wo6tfdrFvOeYF=V8zvB*HSYltTobNyoE!xKcu6+N1|{A9mi0^Eg<REh0KIW4uzt|1nV|BOKB_rrxV&E9~HL9jcVfG2eX8bguBUkQ7TJ|Iuz}`H(0~Lei?3bs-WX@>Eb24L6d^L(-;fvojSFHO|F7Z5%}m$EzW>6+!9gCC-E%IjeDL+za2eo#o8>Q%vlY45w!~CakJw32D$v>shn1&e7zuQDe?S_8_X;8Ob-Buv9#o8Ht<n@knK-ka`s*t<8wTDODfyZd|GeJB>+rK4&hq5Xs!NizQQfjP=QiDvl*)nJH~G4pgU>Z)t6&RPWbchU1FRDe9}|WSKd0q8a%s<i^ZMa5TG1ZI;YjENoB7sm-U@?=oas(sh63)mvEPWS)|lnu@r%k+~L|Mj2NLT}2;8(L<v|Y>Gl7La}%!oJ~t!A?1+NO(8D+E6UVpN+cDbs)uIvx&s|Xr|}^UB!`)_6ScA8!qfGrwU3mfWTfZpuoprlvZbhqVk}?LFB2t6#muWz$?>$)t+VL4!%-xs9Elzwb14c|W+kqTb)Qkg^)e%Ki!J4oF{>pk-mduLipW%UqBj%P5j37Bl@=*;2$HFN81;s@)_FBr=b;7kT1$7`#yw#Xjz=1tuR>Hm_)sNgNjl>4NR3K0YGKs49nmYC8jFxNRjE#y4>w7Li2jR(dQL`L!;iCSgf>-Bg~g)(B&;~*QRZA?{qo697&@hf#8l^*x+|f}X@AI+b!?~6gQYCdB|M>-Stj1Z=@Oy6wthRkNKTFZ=Uk$jBq9eIt~|nXGNj1E6ic?xA5}yplG9ISHu2ztSWi(|LnI<fNr_FFqp;kHM{!_7NP@$Ur$2f{Yg0|o%Bh&~qbD)tD%OIlihGZ@Y1GUZWjzy|=*>}iGI@s})tA_$HN!G{S?Mr(o$9_cir@1s!pJPtnWkfxa;gS;Tv$<mOGau~WX*~jYg4nB^zOQ%DvX{d8ku^n<Bw=FiAO)(NVF}!dXJV_VuV~Ns*;eQn8rwF)jh1NCPrl1;_Lk1i`0lFqDU6f)rrQ8#~{A`62F3PJqwp&^Aby9(?v+qb}**I@oD_hbqr&~bXlHgoc!evgKDoRD0h%hrKZ)#YcZcn$bFYcs+?-|TUA11A#b#hhW5!9d0MAVD=j*a|7-Na(1&BQubzzg3|sAxh&@Dp5XsB-%C#iQjV2ADzs9}lqUvxM4wMiM4wc~nfo{<7s;0pi2&e32nimCx4=Q4=#ZC0^{|Fb=pASGFiirqfw2XZKf;-`8oS|?ZC}2Sa4k`d(g98f~0N_v$O`rhkAb|q@ume0Opalc~h=GLwIPk!L0T8%h2oylUg9!+zAiyjD0S!20U_%Ng(A+LaU*HI9AOi{lc+q%BtB8pqz(52cJU~GMAxw|~Iaor3(7*&4*gyh_K+_Rc$_Nf45SPLP7+^3|hn0q4L|~~2D<OmhT1Y_y1txGHga#Hs0Rj{p#GwRKPzPQ>2LTFLVFdze!V4YPP>yQI!{4<q*if9gNPaff%MBuS+{P;Rrk&5*IC(s`6kTS@5hkLlUMf379%yrVHD;6g(yEY&L!xP0LsD+>Z~2Xe_iH*b^;DQq2Ds+()Ca>*$v!j^WuYRC`yiZD36bZg$Q++d+N}bEOpN2i5M635ACch}RdQ2s{7%(V9<nN%-$9v!XBLx+(iK}9S4{s;@-;k$5QZWmw#*pE8iy(VKFQR`pO$J>XT6ar!WD8wy-xRqG-kr2slG^5C@u^gl7;15R(!}SG`BBxuH@7>(WS&%V-kv@)=hY!o5So%OT;pn8zJ=BMN+jH3cFW{q+^Duq^RL3?H1ycry~l=re6h1(uQZ1!{DiyxTBfq!b3r$D%Y`!J&Q@AUd)L$F(zFd*%+byZ*Q8)Nea^Bla5U4ZBwFt2~{X98kW$ah#byd+TF3&WQem<h)W)wPK~grR1A-8UH~FNKmZeF0Spp}!gw%_B)N0u1N5Se(uoQs!<ZNl5#r(;4naf!F$Mt4fEWk?0b>Gb{q-mtpyB6XF3(j&fCs|Ej93I&9_>x++Uqpw-1oh4=hAv?XFJ+Fi$FGy^jE0pJgf_5Uakdw^SJC{vr~2~k<G@}Jx*dfaaOWSVjgdg(nA66fuUazn%AgTL9zm$3TkT*SWOj0%JdJ=f!EjH_{wP%F<Z|-$eXv$+D-DnS26UdM??U+b&^L;G0`4%)#6jlqtZdzzfIPkB{cJAQH?B;Htu-TeDO=c;I69S2}Z)XC>33#lJY_{O9#w}ALz|4!Q`Q?YOjZL60t8Hs|G<S|LMcbbJBY_XEFFmKriAUwlSKasa0J1)oWmqex6>Yv#ErKUF@qk(!XuBcEQ=2Y2r1MDu6`z!Z2fc074hj3K1{rlGGQv1BdKsHOI4-Y!5YOjgS%X?+YEFYtCw!-NYGM4zYUJZsTMLwlmR%eY7YQgi^?l?k$M7;Df#kna<%lh2Mr-auN4|W{&Gi{)r>~s$)JAb5>o7ZE`0T8?A943VAqOj%()Wv{M$~NI}Biu9M4LkXMwi*k7M!|E@M%vypN+I{MD`LtH}vJX=fu0J$a~Rvc48i4zZJ*K`@(x6i4-Hssq!TY<_3A`lH4V4FxVrE<tgU=J$VO$@69e2ddrI^E;H7RAk_7f1%3rn}Fl|J?EZl~6ahw}zJxmdeMJu7Dn^kIq^5(N()M0;z4kU@Hen9M_%)Ti-Lstp#Vj4v#;>PSIh*GDeyV5qdqS1!KQN;6HSvwB^*$_i)!zFvHF%?MsAqL;c+NhbC!ro4ZwJB3*qEAob#kqea`fj4EbnR@(v@{@L=-M|UPs4U@%33@K#B$TF=wi7i2;neVvy6Hy02Mno7Q!T2_<;7=J+^M*h9$+iPEzJ^f$MzkM`NseC(zBojh`iXJPw@4iTfpM`t`;X9bIR6r4YS|Z7rWw**4Wy(F^U?j=|1wj}3uK?koZfUS_b?J{Rh9YwyoRr_2({6|=Rbqfhvy;rf`w6exR3a!xu6?>b-IxtC+j3QDh~91?fpmTu~3XCC%9rR#+`n5)Xfu^xoEY9-L0~w8&Xl4M+9ngWz(Y+Pvl|yS<xZQ=DUtOf_H@oW8ILA3>^rn25}XKjt8}C1v8fnn=SmUw0V|)Ew2MT>sL6PsTwb!8kN6iP4EmJuDp5XG||6%39i~Q+O0+e+7A;Njf%H<;3>%ukJd%%jGcZQQ>cP;$TG9LpqXf%Myti!&jn?N77`)vE<#$gql;iML>!S669izhRqk;QUOQQQV;&w~8;SxzEw-y}fsouP?W<ygH1xdhs$-UUvLokmBCb-qXy&!}MyZx10Y<~i+j~;5$zdoUqN3qC{W`6(1FL<wZO(Oqx>I35+sirYsz@!lkJW=o9jzk!(@W1;3Vl0#+PNw4u3t}%e#-8EA*XnA)Ea=(yM?Qj*s_>!_*JI;TxLF=a3<xoO3b{sm<9Hhx|%zf=ke4K((XGhl#iHwY}!vj(C-M0*F+;!I)4=j%JCN)>Nx|}GG~YUxUHX||7*D*aMZ>fwUMY;ejzUj6w5N)zh#;wZG{HP6E!t|JcVF`3v20$#gnB)P?;c9m57Jnipw0zE*d8Blb=`E<j`K?E8<lCKoF&5Y!x7}uNlto>_lq|X)sf;uUFl@_0eI2{9DJb{<iB>flSn1dQ;4UN^5cL^(!?KvD@c(kGNQZkcWL-_e@PuH{NmACBv56=jd=DvHN9yL`jkth0^lS^@0Wk(nn!{8B%z?NYnA4Yk6d*=Lers|FqCy1@M>vtxIy^!mfwqu2h7K)x$n^`%VXx+?`xNPOC#nv+B_1Q(-)GK$3Yrmkga%&nt<MoMr*W>k%v;U<3r-084XFTBz06562>QhK;|29|@PtMd-atML?TGh0YQT+o{mdE177|jXmD9HflZ;UYP%O{M?bYJ)L|6FwdMW6<M&nRP;Gm^LNiKW53U0agnDNzlrI8Zh|;^t2&he20cfLf%!N<G}M>;b6Bckv%=mT<0EGWiT0|c!38i~%w{?EI4ApaHQOHMA^2f}?&MY0BWUo(xer=4l^Q~B+lnMh%c$K%FkUcyNtB7+r<PrqyImsD8#Ifbm#deUA@}Bqy+-ZQLeLrR-^9cLXj~1BRD|$&AlcvG^ilj@&#FzQ?PGs-@j6$kTk#-V08IUP!T)pWw0HK>!2<uDP`mwac++scpgz`2*0)HMPliKWAv^NAqr8--$kYl-ov78QTTLV)%S#u?rO#WD#=!ZT>~7K<Vyo`-R0|-acZ*~a^Xtj&ryjKew*{Eah(e^m(&+)gGDnpmJ#^s1>>5v_icDI#Gd#@&c<WyzzT(IU#;oOk-{^+(IfUkxCB|Sa=zJs-`gF~W$`$KW{1E8wu&=Y)Xa*<(ofyo3nI2NQdP)4vGe;V~iviqnT>`gL`JeG!R1pvnRH1@bEpn$Yx5la*@ECxb^ti=>{N>Hp1jLXB)V(HJqR>u;ycg}s6O0n4HwWeQG=Rdm_VI>0%OrmKnS_H`Cx?vemm$4nPXM_p?euQ-0Qw;XxjTi^GsHan?z|pKBG12GD_lub(&7FwETPRqr$%@(A^u!G_ZUD!F6ZDc8YviMp<iJeQKUIuWE4T!JmizyyFrdI7&bPc%PIg+UJSZ;z@M-8C5VioR1O!OOP|gCbTMd_PG(MoLcK>xn0w0^E?H~(Sr@=)z9gD@-Bv1kmZGG$A3dL~LQ;&sSoM(#RV6#4@M<(aUH<o?x%u{-gVfTj_s?H|<U^J;Ru_Pr;ORyA#DlOZZ4hQ|iolwomYMm}P;bp3>3Oz8nau^9Z2&Uj_9Mv~B@)<|*Y5`JT*&n``~J<90HsoBz4E8Ny)x}aa<`CMEC4TfZ;T-lf0?0VU4p&*&{K;*;vCo{PvqRr6a%QQG~$6W#BYX-e-dFD!VM{W4PFB!ATg&Ubo~#*WmqOV$d#rqW#}5q+qSAcVHPB}f#<A=tW|0Wo`o*}9FzA;z>B56a5>M13+NA+E$w;p4JHo|{DloZ$E}~!c_5o5TYgdLs6<)5TWW~c1mt9)1EZsLWzy*oNDC|B8Hy|jt09is&*X0%2OP%9sWV7CCeX^_&tkO`HY2wYT@F`?SO?Fk|C!gd7p))M@>3&`s~z-dVs=6x%PhMA%YZy9hmMiBg7XUC%EcTpZ7v1G2^VBBpS4=tzRz~CWB*<<QXgFboG3?n&JAb@zLvG9u{TI)5Hf(t8Ukvt>lQg5(A~qJW;mM(at*S_?i&fGVTG4Hc!oq-{l<xa5lRc}%rmLDqBNGSi9aGa=yaM7?b-V(hnnGijJAK5dZN(m!tuIW=8{#y0U(7uw+b)SONA<h(RLm=oRYMU#gAA`$Syv?gz$!-ZJv43k1sD`^z5LM>BK=6xsW_Z{q$0idvWJE+H#0!m>6XH6bYRkp4=H8EI>{0^0;Eth>&??>eB-2=LNtXYfHYKu`#OsSn9vC_RP;73#QF(S`$=_7OY9c(jqyO@suh@l%)21>XqsCZh`X}j4&ZC7oX|7Gq~RTjhvUm0K~qOvH78^TA;cWjNs@*&e1H~lZ~Hhns2ZS@{K4L*nZHI%u&rY#}gVeswHaOHO6HND9z}(^3-r_%sN~Z_{hRqR5#)e=a{iXf0qugUzp>GCJZvu`AS7WsHY$a*~wjqc3ZL9R5h*f#0*#zWp?Ri;I^vs2&m$|A<rBfec~Mri^av&Nthl30=OA@xp{n`LSS;5vsY+Jo#!p*9<UQL_A#$6a_lAbYXt*K7DsBXz6p3aJv*?o73KZQA=C<1YLw#Q3p}>Qjbwr4JXM|m#Ax?uW4YH-T~qG9b0Ysf)33=|#CC14$U6qc3Qo09!ftyPS5BMa8mi%OfZ++E1NNZ7|HJhKxxs=9<>q0~cbXkkgID9xvbp7P1ah;9lecU5v&lRH2?oDS4ofJ;^0K(uY&w<8d{*-#07+F{P_wP9uLAR;f)OR3v|RB>;ilZZ^qkP`kL+Sj^>9CaNc6QVOTgT8>jBw}t~F#?p*hxbV;nXAn%l-IG|DVj>_V;PWHPLLW<RY91ih9`CXgYBqvni*u(>m};|fXTAFH;AG4O11Yi5eMAa~AFS@HPf#X71Z7ZDG)k5*C<;@SZ$Yx7uZF~=n#Q>~M|SIG|SO6!&Gt%p-l$xq18IamT87CM~&?*4jLKRuV*CW|m9X(7~|mV%~3Eu#3<vPP!{sDvz1pokslh`=Ke7Ac6_8$f-MRo4;^=<45t&@6cJ&t|NF%2{`y$MM1m>->!%%+{)Sl9k2^SL*G$zSFW%IPstJF{}9p{_LzrSVZrmeNe<N>@2P*u;ytFJwMZ>UJj7N%1e~2JXh<r8oC<8pq+Z*w1mVpk@+t_^A9#`z}nQ*m3Z!kY~3bNEhBiTVoYjAO2%SkHX+?jiN|-AQNR2>EN8J%fZM<jwLq{er%3k8WHLl6n;;8kXPE+Nb*r13X=A3r<ta*QPiw5+h}+B_f{)Jd=q0)Ja{z$ZW{J=`(}n_&2rQIM9m_8UtOhnf_V2W=BrJ*R%*Yz;+mpsw%ATf%VGHfO3k`5>>!16I66`TTY~nfnvvUk%{+IVgf4|H}gh`;#a5{A_HgZ}+G4ZUW;;>I~V{KU{t9xh0qzlm21IG@PL+d0eK=AL_nO6&Y(6y>@fKAaUcVV546SK>v^fXY=NuD~$;Rn8{;a_$KOS!o{GC@cn8ej^rz(S3oq$wLxS%Saa&pk1&AGmVi1^{Z<O=5vZ3VnR-ydT~c4e-`JsYMb|;;~Dw^Lo9-?YYurd9E1Jzt(z64(z`0Q4Tc+C_eeN)?!TMZr60J8qa32&GrupOh}NLf4u*rY%mBPVaB=~1(jm*?XW0OfkzOL{kv>!V3qsP-7!Hh`_TEk;Z&G*+SsP=z}pX4LA0_9K1HZ+p$0*o*D52=yg&gESzl|0k3Zbr+F2hVA<04Zj2jWwv|m$L)j!05LLHMGl5TGkI&kI<agRBG>|<qF`xCRWz?D??fpS`7%ly5=&6ap0Lc1$ROTEqi)Q&+##7VG8CogK|02rl9fR4P${1e&T_j9U4_sLFwG6D7CONt1-6Lsa=R)SVSfS3kZN^w5I;X6EzJ1WZiUw6|J$S{GY&_|11@}MEDsMck~HiyeCBLqmTMf?QV3w!^3udDxGSRb^W)YxzCl@x&={?;95AhiAy>GE!WC{f1+IFqyc)zD&ThH+ErDfM<Lv~a=&P}@jfHZ48MQ-WPoy6@sc&LNghe1DX)_#N;`X_6StZw-D1+GW@9t%5(;4!U<-17WhG?+&$@sN!Q9Q!(ey_GdeeY;Ez)<BX5?kgUy!DA2M)(K$=gvws=CtC22n@Q<rPtH^4tRoE;3qFwA)BP$!M?V>*I?fBC*TY<u;`orn|HEL+?oPPYk*R)ZH=k!Oxj;JsAxP)u<e<@hunszyS3hWr(Ip_y}OgV<R@ViDpX#0WKvcVSW@xPn<T>o>N6;jGdy!^Er|Fn&W>aSt|uyWEHpnKdRn}nrhBe)K=X!mh1I!@r*Y$PO#^{OE_Pjn=G^%qq8DI!Va6frxAO8Vm=6fYif9#CNu-0>z|3}v$4tpcnz49_+sSmk%iy`wTVNXb$%pA{%saBFs@Evo+?E8z;|%oH&2Z^h`TLm*kuQ^#k3^~>0EJa5(2ye3cw1x8gnm|_!9_W$Mnei6kPBLaA=h7YWHP4KEXYY5-~cxa=4Q|Bv(`A7TX68@allH9<7fsyd?7=VIA7HH3+`Z<Ka`=E@r>y`V!bx}FI{mqZgv@Gr+(Qu|}0nT-i=&nrH>0RyS2S@|vTR#3HL>(Dab?IMjqi&G<$d;GfN2>uY4P=;^noF#;0>#G<;IrD^He@-`h7b))Od9~Q*8tPjrZQ&^Aj)p3R|3+^hFM%O^MKTc7pjx`Nky^qpB8jm9X$q$`B3`~`!f>z=ED><yZRZ7t;_eu%7MA)54|VIAA}^JM<;WL&(qVs79r0Y+vFxpVhqkzF^z3oM781E<Z2^vGQbZ@4q6E$f;Mx~?%hve-j<%)EhhpQV<qySl7WsDWKBl8#un$nQ6t%&^bRg++9jQWmO47bpbMbQ(-+Yx+97<lBP|H_mZ<m$+GTm<HCmx2UHmn^IZ^>q?CSoB-7>mEMyreIOSFDsvjR1+$kB5(1(x{|I3i*uhDL{QHQAqf#l%v(wLAixr;~FghDe1OibWl9RBL;$j*Pj0vUPdvdXxBq+Fl(t<$(9EOE+(xHhqB(c<-f&SGf%61-N5{S%f$a@9pK*<bmA$gZ*p^Au1o<P5mY9Rl>Ow#dr{Prfkl)i5SA|(#4y#nH`i{1eRTc+KVKEVg&r6c5YEyhIV+_!d{rpe=LA*^ajIWJ+Y!aV}D__tx8WEhQS86oC$wVXp{GzF$w_mdC1C{i%i&YKkk(2yWuj-7tD{<E&%Q1J_uMTF{X7ib=?0w#Lc~|EX^ejRavI_WLs2;3a7&Ur7V#p&|&`1Qe1BoKiu&2f}fpc$8364a`J6yQaB0<YdoTzcS_EYLOiv3dd;7no9Is~71J56WTl6sy0z9J$mBU4DkhystaOTt@J%gt^-2*_HJ|{@_IfxDA~Fx<3ZEBl*cQZ<FTf9+F#QHOyU7q6@n$|ses^THfL3)G1R&QdC+9HF=gdxpdywMf1X42yO_6~4$;Ey7(_jNh(#~fNV8BMljHx;uvmFn(F&Hd1>sLv_EaCcN-q-m*r5L$c)O8S?*~sZq{OJsfh+Fn%HFJ@8uSI6QMlNCa3o3q1bmkhEZcrYM=l}rZ|3{P4*2m(D6dBA579UWz=uhYxrFm(=$m*@?E%j}VB7NqXHWI;E+Lb@RPDkRa@WPIQ&=AC$7j=M&dxoLTXPLQ)xSkmCfc&5^cP=b32kg`&rO<S^N+w2uC#DxfL?QFFXL`F%B^aOrxp8`vdBV>0k6q5O&gbi6gS`_^m*HCv77fQw*!gfKWxmECYHE}j-2)AoJrAhUEFJ7)06~>muxA#(hAsib5xK!m2~aVo=@RNhlaT#$yuJ)UCe{ut5F``GddQaVk75^_NhrOIonHT@i*?i!xP-k4i`3={f`^q$eGlLREs7C)Kp6j%5k#Bnk+Nu*C`*iR*TIo2(mx;OWqYz-v!=Vue|0E$L4$^J%2(8PYJbiX1^2qn#6Q82r74MJEW&$az?2W0xnz~=m(V%u(o%49>k+MDm$Qt!pXN5_9QSBf1v!5qiUuKMveNmMtk}&|QSesY+skBFYx0JIgHQOQ@7P*!%Vl!&{1yMaw-B6PH;NR#NDkLXD<@eo&b5O$Odem8xKDF2&x8wtST#9?K2qDf4BErQ-1JN@bX@yG_!tSaNSl6e2@ktCBQ!DFU5l$ermp}^mB;F@?P{VIfAdU<7|KC!+iG5q9};EV#L76BB;KO%t%{oB-7I)xF}nPO$1t*x#j*a1mw`#q3Xc?uWLf#mQ}ItuLYFx{fo18ET&{&K5b~T8Etdmnp+z}!y=btBwnAne9JH5^fYF|3b5>`-oWG<Sbj^^07bNU*L-fzK)(<-8HfqKq&*FX`G-qF+RYmNV-hpl}T7FBnY5y-};gvu(z)__n-)OmFNI?5MGf1$vaRFO&9n7H)UF7Hg2~=|iMZ1=f=eJ|-NvxT&3}I8+=M$F;md~=weR~3Cf&GGwIg8qK+j1=Pr?fa~V&)3DuG0|2VK}XkFWfWzE)ddXIM_Vs1u)Ne@?G2*Fl5YCCb7X*QTvmrUFVeKLWE|1H!jR>P4RNUk|h9U%}sFP5(w#tFpVkKSWB#{ow9ubXR0-#+>^ZDPh!i9%7l*FOnY!gxBi=_zbhrkC3CoxTSnazCmh0g=^ao^{PHW5#B8(gG5JI(%t?W1v?%4DQo5Ns;-F-LE7Bk4aWT_H_m1&i(p%3AX>aJqk`DzF4r<o+kV{Cj=95j1_5`ewm#9pw#OTIWTXp|g#hQ0)-KMkaT5e7a*kK{PWvnx1mx(hs{X|9#4Cm%y2o}uY65$$Du1bqZdGbZ>IsnX;$pk+iNX=$9C41Uu-e$=z|1&FRqcWhOt4^$j=fkGD9rRC>r>><`E)fOI)>Ol|WgU&RlruVaj^P!$S$lPx_eDD9y0KFsz@7y7`obYddIp$ZYG<EPp<jLj6wHKi(s2ZSCK+e~Eew!>21F*;N*9sqgxqR)C)uI_crPsgKt_32Qt;=N!&N~Bq8BNc_NYAOA?QAeS>bZK9ooTwIotLpR$VtrXS=C9&MRBd_6Nc&w_hIW)A8O<q9DgBwI&9MA=qvuH|Fnv*B}1Yh}v$to1eI9!am#8K>23kQf{EmhThi{kojH(kFL{Rldum?v&yf!o;O{F3!cW|<3Ambgn6Y5tCut$>`BZi_GnF~36QhIPqZi2BXg-T;im^F3mfo0;t##%*z$cj9<1wcnfrsYNWfHK#{%Y=DEr^aEc4|g0G+MoeGWGoTaY5J_JPz#G_N-+_s`tO&1L}<KJ$UOOe6J)_YaN^NVpGP#t?tC{Z>i2q^EaC31ujZQs;5S-Ts3%WuTqE;!7&3{rr}993qv!X>CM)9XCMg8U+Ry-aaROsQIu|;HU`!KS!X`{}y1S5YsXPTfTBcZ8O<~WBk<ln}&|zAHV&sNe>$dA@oQ-Rp#MiF5W^|J==L}wXgVb42l7u{a%#**<AzyD=`GUadrPEepMUbToK#^>)Tod4P0?m`g(tSeUTaO65ho6dSh3AU4+&?q)9t*GAKW#v6NE&06UxQr)aqy{TGJ}2ORIKD|$F_d4dDUh&bdNV-aE)_VA#R1m8BKxKtH~27e(q_+^s3_yTGVQ7<+CX^h%D-KGDdao+wZe(s@}gX7r{VZHJT&c!eI3O^M5K0!sda??&JBV$t%QrDpF|9|NJl`8|a0=ojs+j>aQRZ$BZJcv|Wx-E3gk_PB9Q834JQHVoXep*C}^fAPwo4*2AF(*)@CAnoiAr#xPG6bzgZXLbB_v>$AOSx={7$g$Vj4&V&-4y8hk7%vv-cAM%XL2|aXL39i)&mxu&2%@lOthgUeZXv>IV~BQHF;EQQm%jp%_5p2DB|B1)?!+yhEYsRT(HZ<beVdg4V;7tSt1mTCy6yhw2KBsB1j@AP*g3A!PEsR6lURw2;ktZdqzSu#5qV}wgP3UgK9-MV8Bu;qQEcc2s)s@v5Gs601TtEGt`iVRi#pbgjvl8Yf11%BI1EW1c$jX_E?SERB3JzQUoYODal4Bxp`&m=G{nyVvj(Qhzzu0&`lTP%8RR=>~$LV7eW`Cwpn4O+@`uwO=uaAFGa@#(KGN1HETkKRF}<m^`$97TL+{-nNqe4M$(>u-dKBkak&TIis0`gL&Wf2$E@5&d`@W39v&Xgty^tXRS~y5Dt84{6;BfAHRur{F)LwG?I%Ng3MS}BMr)ecVH!Zoo)hSdP&Jkq$kUE?qU(mRbsV~8$?wu(?@D(6^~(tNtwcb829=0d&bQ(5GRJjq7g+k@Mv;Vn>=rrVCaXJKeSI8>c!SQrj)2J9G@kQNE<TK{-jT)3x)BuN;lO}FqInqLA(1GBMu7=k6cbZ~xtKbk6Z(J$6j}CWN(0tFDJZ5nF)3QptV>B?N+5xVCD0&&)%Ce(Fh$ILJgh*$vmeSu24Z$DA0HMDhl(PpYLyGipj0djgHoX&po@k2bTnha^Pw1%GwDwIp-~8(je$luI17T*fe=A}I-O2uLePbdw0y#B)UjxtkEdBE5D*Vm#0fqbPX;7oS*!BNP(B`|d_EozNG38j6cnF{36HM1`RK-@8<30wWqn+x2*hPJQOM_GVT;nLsv-g?C?+PRg3Hvg^f6|as)CkgsAANk)I=$)NUH=3RRWB}f~0rKs3=H*L`0+(7Ba%07R;nf97L0h^H?OFOJojM##}@zk%|KiP#T!CL(vYjA`i}l0Fa1Sk_8BeA{sr=2}-8oG6Nis>fbhZ?bsV*J2LOaSWR*>(675*U*BF`lLftcAu>1L#@!fXmuMO~7-|d`O04C52xYfFe+-O&>D#@_(yhPO=gS#a2me|5aZ7K0>m0X#|5_>I!YB7%Z0P$SH^1xWz8k(tesq=~?=A3m7&l5No3|J4|0?S~xO9%2wh2RGAKB;EXV-nfp4Qt%=^%zHniT3&L?a950fyWEZLg3?B{aNcIbG0Nh7oC;KbOQog!`U<yZ>c7JT$Z>Y3A?9?w?;n>CJDw)wtbSHW{Dyw>x^=j?&%zyIm2seBP6RCp&ihFYMR0n||ELucJcfdC~O%=OpU9{q@d=Z6mLK?!_4ONhcvlF+I;OvE;V+IgbC&u``VCEzr-k%Uj5FtoprPhdMPwBTX~QjA>fb0Sqa|Z%oDx%yNHtlGk0jeqS43uS>~wZG3dYfCdrTHzN1k_$Yf9w>y1p;p7_oyZGq3_QuZBc`iQQn!DdzUk|o7y+;<U_v+L0{pgbJEo6Af*K~JzeeCtySo4anO%W6lVQPqGWPC($3O*V^*PKhTJT_5BQB$By58X_KrID`EHldI?mq+szGNBDhJsOoxE*$*2oj8xsVRSnQW3}7%m@`pB#8><m8A`})UH<Y;8XVR#OOFn=_jZ(Ap-Vy-UyC5Uu4s7ZhlWWzI7f#Di07hw`SwlV#7!^_ZvjK%?b$ZEoVgc#c9t;YLYJ}O!^ijdDl??}!iN3Z+!K~D!VG<W{2*)Kf7)ANdGNXIxXVjAZj-ttv4YHs$nM)_dc$piSn%+$zr7O5=#%b#Ua->l!AXmT=i<@GT9OWm!F1QwZ(GJqIXDFQ|8+;l?9jNlPz_}eDYTqM6QUN>ZU3eq7>4eFZQZmH`+VY7P$jal5uz}4qdv{<8BGGs!g<bUQeh+_i9|FpdVx_MFQYUI1&axVY^DSQ2?q!bJk*1SgXX=oMrlo>%_Tl<H%XPmtrav)i!sBeswBByRclxOCCu29eYeRv5$(WEXRUvVNn;0^R_nA5v~0y^kd1+1<3=GYSHf4~9nT1L%u~HtfPa(qt4=VR2O^x4V@{53Uz)+|+caF7SP$cC5?fLfNs|-7fwWX&-gy4BsEADzv!)_qn#k0As759fnUM@=v8bzK(s0(>o)}=#ayLC28?$l<DO$uLJ~5Jo7ud3Znnh%hS>U39#L-~2G)Wp!71F(VBfDiw*;QIu;wh5e>y5m*vMizjXqILt2Lh8r!s^(r#za*mXzSHegu!SyFyv=%cK$YTFbrdt2$Q-{4h{`xL*tT}^czz!5t&P)E3%Y<c2jFkXc~5Q>CL>|w7k!}ZuQFN_#AU58~$sI-LbiQJLsA@`bG$&^r$ex*1imz;o|3~QnuWSf9r9fOMbh?G<2mM_k--Pyu09E$`|)ncZ=U9-R_qg<9iRCS^mCvEc+w(bNG>;-``94WZUh0v?J<z-xKK6J-&YT2xEl&z4F0!9Jym}{I{OtxHkIuG4zi>DBVH0tKqhtHYyeWVtM}JK6DBBJ?atqdN5W-`5onZ=->`Ycf9NG9j|xst-FLkc>VI|UWT&evh5~WnEWO!TyELkTb77D_Fz*qn#wYDWo5_^0^;ExboY|`x1YD`e-3)RAU8oIjLu28uCeN3p%%x-FFV5jZ`m8Avvlug2qE15mu~xgY}pb@Zf1!g_1oRJ&n<uH&{ukV%-sCU>ag*$3h69$boBd2_zxXB@8jnSnTWMJ>D%$H@51Y=E5m(}xA}zdvUy@(TLCZ-s%B;^@?F1m+}<+m*QS1MkvG7RcpXQA3mK>|ZUP=uN2BJ1M$K8FXf%&uo7}RmrX9r3zK^-VwvDj0ZXpnIa5}Ud+{o`9&*unXN54O)NB|j&X)^Cy2AZIm9t$oY$VD8q<Ube^Uq5v2tGu!Mqm2DH_H5N!A?tpf`Bhayi}7XqhG6b~?XDFPKuaRoL^K-BM=I^kIr;q(h3NPkm}Qf=WQQJIq6}Zk$*Y499Fn&Zk{IK+1j2H!p(kvCiP-4y_zm(wClm%oFN>mFrb275G#wurlmn1<ad9v^)s$e9`MB^jTwpRBl>nPfNPGwR5l-H|iNl+;uRFLGA8dbka3A}N-wh276J5~$WQ_k1AEI=CdKt7Z8%QlwVHreCYF#V~C=gj876}?{E*7m&nM`H@1wJ?*(WIf!rEW<g5>*SWa9~*!cobMBv<`GUkg1jgg2-B?s!*#?V2GxLYX(6Pc7PttLt<=s%Wg1J*~hTl`8|}|-Pn@vAQh3Dg4O)M?J-IY#gH!YvgaU_v<n}f-btyFW7%9BF;plKM4$>NWJOz5tcaIYW;C@`P<r7An`??9IjN~)d7lVRAIUY)1i4l)L9I1`YUtaErgcz};V6LDEy<06e1(2H*jRFZK6NT?sbhgzXTeCLQ*mY>5^SX^8D^eId*5Q$&uZAdLALS2G@%znYH!KoE*mBJOOytsatU_pca?~(XzjFOMn~#I{~&Yf(1<XU>QTHnH5OX2c-1j5F`yru4@(uzk7~Lw4X63NV$L<Y+}I?aSe>YYE*ZwsG^r0`%z^BO;sdQ`!UIvvqt4SjC>0eI5j%|SZR2kLk@Y?K9Kz@kDma@3+jFho)f;!?<&C#DAYGD;NGqC#4j>P34Db*V!+`#R%!4+p>#ua*+8lQm#7UTy1acuN0a_Y4KnQ@f{V{X6E?bmlB-bc%HoD_N{X!-)J^Ezq-{``zL>uZi8g0ZPuTF0#=)rFrevE7a=FZC!dzKj7Z7F#q5C(fC4_oL7JOKzNSRS^#V}Zd|f(D_ksC0HpN}B-y0084a02~|>2}A;UKp<yHK-dRl0?N{fjikgdEgBSpI*4SXK?VT@24p}6Fqj|!qe+sx<R=c^uW@sp{Kl$qn%K7vv|pBmzrGRHaSF)!Mqj^8S5)9aE1CzC@Ap~crDD5vNKIFnaR9!UA7f=JL-@q1JZb;LM%HBm)y2gsTzY<{2$uRlFYmbrpYguYe@{JpSeWMfTmM}sDoQl_Q!SuUJsT%}g{+nI@duVB+_VbDLQ;L>22qgQKhN}ObSrpxiQL^=imX%AQumG=sacRdWfn>8xinwL?gq28(n$KDR0XopxaC>e-9xJ-jj)G3K$k?q+D&z}RWU@WYO&uF=}A=TTEG*yUGd4)hdi4%iLI${Y^1&^FPn@s6fLxM;+ndG`*RguSdjuK)2-OddT2EpR)Cioq_g1#d2rHZM{Xr;u>^-MEfqTdzOeC{mU7C3kuAe&8we|4NB&XhF;>zw+3Nr?R!k5SP;2b^z^3S|5tH4<Dtls6P21k)yu^TNK?_R=JQv+)qB?Trd$ib@w1{nlW4}<{q_B!ti9&uVQDkTyAl45lFz+4<B_91Q-eL-#`GyhjrpZKyb4=~Ff=TIz>Sl+cO?gltA(a>lKVWvU3}o9TzTKr<<nT0e=!0wsN;Fd)1;=%d78^owu~{Pyj525F+?sS~W-ww5@FD+#$b1T1G8KF2Z8YR&2beCqF~41CQ?Uhalg7)&k)XJST~e(yzPyFgO_3*z(h6}q(8h-86o;2tnO`MTFvt5)N<$qc?AfFztNcU;ZvAoUc3t0{e}**igi5ovoHf3HK!X)0FqYP;+Ec1FE^;kOMPC+o6Svad6i}~on|7eG{;d6}A~BX7KKUFCJ0G%CPCKB6Hy<$a9@9W+P~l?qYAKIXg+Z>~^V~a}de5ke$b}LD;sENOnNBzI{is_Q9iG@Nn2Y!inIZuB%79H6rUa%IlH+<zRHFHk+&E>kc)%GAvBaTJg59Nh?pw!07W!pB%A3q({kEFTT`KLm1PnUuUi}jbmRNMJ$N(j&we60}VYA?2iF67oS&*VZ!v+w85<6mOl&eaVRGRX5$g+HEQj`0nyw%3lI4}(Lv(+n>Ju%xP8?si0Pn0|$nC4QB31~-sI3o8<Sc#KK(1imcZk@HdMW+YX1l_U}6L#%}aU!lLqb4U;D{9li{&r_Ph1~97GMpsnfGCQICaLoKy<AjtEW#Tw3-guUBu1aXj^QC7&?oKv$o#0icp-E31wAEIr2~XzHfTT1x7=3o)Jh|5HoWiEBD(MB86?izL|_u?B9b-)T~xaSVU1=3WhfS+DOX%-aW!0#H{2jZG(7ZMv4DlKlKTkV0xf}I&|2-1E!0$Z5k&1lv6<6ZBdMU(&l1~^?it*Rbm<#wL_?M)BB88eHxmXo4*_26K2e=s0tB9{K$dw(?jJoG`iamv)scos`$EB3t6c?DYFU`1&hv?X<f_MMj1OHxsbeRlRhmT@yrB=W&U);uA!rTMh#PURy*J%-#3}<Le~${C;7$X>FPrX36<zr&YIW~P)Ch``KrLx*p6ep%PM>E8OB$2df$r_RQ{MxWxHQp5pMG_u!b9Dowttoh8M*gd8QjCi*qVE9LHPjOt>6ZvJ=tv%Hq&a|LwRM;NW7s7?ZR>1_-Dt`ghW6Xc!2<<0Bf~~D^3qi#$X&D#(gQ>H^x%RteWSlMb%puwrRO7OFE8r$r%FM?QG%Nn(TUdF$JlqrfZd)L=00|F*fBkMn(SDWBtA}DX2VqP7)NCi*BJ6y7jhLD8X@7_EZYO(MatoJ(s`De9RsZ94)ZZxc`}y!nhN<CdWkz7_T370L>{>U{8`~S-KD-uEk|sK8oW*WNzr3Ymp|RfTDclL(V=`s1ysf1~ALa!4l8^o1!Cj@|u(5ebdmPu%%GkRmNJXT|qG-$0#p3_O#G(Zuw(#=eG5Bc1VGcg_L)?OpjKMU0|WsR7D7;q)t^f$c_At3I&ZT4<hW(69Sl2L_E?TV>$Q9(BLX%(3uYrRa8FDqSoM#y4SF_xY4VZ(^D_S;9TAqdlA`@)iviKR1-v=NIpZXQ8j6{qAP?C_xwdGE{V{if`S(0@e4JOSH8%LoByhEBflc!Pqr@dWJ0eC+GZa&_2U?JeuG~lrw*o&ZdIfVUQujAgZ+Zc>moXB(s)FJQ<wjAL=)L){5*+q(_SO`Uv`GB!rWUoFl#+cR9{j~IKE6d-_cfNg-%K=7)#)(W{FGsvVEqN<hIab3Dk<bSG=`t1C9_OvUXF^j!_iYO&l}kOLX5U99!k_5(lGAEx?Hh036-;-_Vsi{S=cwJRK*?Cc&(Z7)$H>pD7JG!Eq|r{p#(duJNb6E@52toTOK^Sk4odm~@phO0$V3EPz-<NU2{bZQLhlykhZ9sc`^+cz{YL%c0cXU)<^lCkB`lP#GDNx!Ym}U<~U#YP^YcNC|~VzC(Bdi_{@ed*iObhl6*JgR<^1C3|bnKC4XUwt1!Y6DprSV*$^btdBb8?6*{tsmDF{^HLteRVe`*;tEVZfCx7C8qj{&^{PQXua6Ns{3gT72k@H;o0d+>>Q$JM+i`yu!h^#U(f@*Kq@(;LM3&;~?yD8J74~abX$F+&83dQf?>3<7X#b;XXB=)5$qG88i|p-^ezz0KF}DzyX0bwv07dPwpH=s9VVk&Ei;0D4b66G~mkLE&(M2CN59QPr4wmrh&6?3h^5l{Tz-*^eD_YZSr(K$%eYJ;}`+9jgkf8XoX;DQ{k5wcpMz)7^pcY36WquC**h<L!Ftg@`gkGBV?!Ie;EU=7CTwl0He87&kl0_r$A(Yz@2o@3gi-Csq(um3-U0*OCgO>|Z4e_a4oA_SX4A*}Y>M(8V=#RB9t)v)aBYT_#Vj2eKbj{u|0ZuE7Qj-P=XtWLIRq-m*KaQb@N3T6<5P;MuMhqgTK*zf`RsN{jY1}yqG4OpZoZ|o0u7)m!UXipVU4}fx)5vMzyzzl=cp8Uc*TYrz@9o)!TO^f^;s$h~*vSJ|xc7d#vr#-wp#1n@>g85X_wm5eg$9{B_KY?*K?qLd)^LaaMy!bt9E(UTC33SfL&L(`<uSiNp>W@12_2lY#T_d~I?Y!Y?fL(7+yU0nD*`QH+{lPio0*9pyBA3Z43;mOQmy7{%Xz72Ze}~cr+22k%(Y#Z$r)!1mLs5Iqq&QZi(aC0BiT?9KmvfC;cs~Vt9MFh8wioQ?WeHMn17z3_~w3|%z~o>y!U{}MOH7ZrL0VOwa%VZs@;6)dfp`SiZ}4WLhVxX^#J^Et8Elfk$0ouY|c{X27VS=qa>AdHRlYJrIQ-goH%^}&hv#k6nsm3KefBj_Nmc0_9?TSQHcz?lbB9F?Om?o$=$XwYkGOAuX2r+5!~#Uwzf=y30eM;`@G>oqBfMR^ms8A-0&Q)Bk7#tVcgDUsbC2|X)|!*9|=?|==9nas&PPP7XOA}Wi0uA5^q|f9UT$-q+}dfJO-0_DUUMdM{VnFI*CXo>GdO*5TaUb+x~&Yb#Y9xAFM+8)>UvpH%RC_!UDLe9^-bXXt6LZBh0Eyo2}v_@}qnxj>^(EbM6VW!hELBWhjSB-z)bFJKjE}C<d3z=Q+uQ{F9Sv)x5i(q19n&2zQ}Ws%%U6CarWcn9_^FCY<8kxR^89z1zt%0kq4mSe@VkAApSgw0n?GHC*Rp4QEI?9q^KZ!wg#3p%z*oaBHd<t_XdPCq5yxI2X)<4O@46$hD9r<xxXmCOb*<WjKzMa-n0B{%+B4eZkN#_#wP_S$(^K_U}_I{3vqNL;6b9G<V*NI6}D_tp<}3@&7)I)TCdnM1PIr*^d^y^19HUaGMQCqE8MUj^8p*#{1Iy=5KF!()+=ryWCzE=|Cc<)NZ*BX_4A+S282T1^pusV_-ob7&}*{N!OtL7Ix&-R~!?dl+IVsr;lZ&Hcoc8a3~rJlW)s{91F=|!uukU_nqN$D6xJl&7ltj;D!P{YW`JgP?E0?6;Pps;q%0%CGfEn7@}hLo&uhHX|<<sbB1d(!x4!PpFExdU@)B61!aOsVjq@)--m4P<W7W3rE0X7ostIPnau5d6}W+W0ET%XKMAX|5IjgG&A5v1oVrAS#tnVh-Y6-q!bP26Nq=|sggL_u2Ieqwt_5DpJD{LXX_%Mv)gVf&NgiJ{gG`nl##%JTj;tG?LasxrZ8+C{TRIlW1E3gnrdU(O!z^ACaG+e|&fWT14tieJNtq3?K&(aA`UZ;BAR>_&;#Vc9R$(JA?Ic@lJaXkQxVQrJuR>WPpDu?6$}O2&C|r}mn9-AIqqHFWCsv^N<hk0)pM+9q8*WE%^;nF{Im|l%K44>L+K(TeajUs(oC5Y+qZn!iyBn<~(P}zMII8DpNS?n}fb{|bQd4=AGSEf)X<Sun-UtEIOujJR7MFZnACm1lvJghtBlyIqxuOo%s{obakSC;y3cu@P2Un#cVJ-i5c>?nrgZ2#8>~mn4-t6Y483UQCeu7;dqL%xBwW}~l)$VvrT5ej08^XITAeKqrZnZh}OzFpQ?D#Y$*n}*XYd}Hb<(U^DIv&;`o2MV@%_jJ#h_xh2k;ANB5=Bctj?w`fr7F!pDUqm5Zoog7{DG<%$x3G#_~o?*9V`}NGn(ygF0nF;lqo$t@ItrQmjWYBn?}HzQVWXB;xqIDE{OU;HM7G?_?D$*=7xAQrcyjbXWk`ZnY0hhVygbm)Z)*IvUd`<LW}-?&FH|uUxlZbMSC*o=KMdyNF_B*-d-rX&JuWCy|&kuZQ%0+pRGgSSyD)eJ4)(hxF-f0<YOLr9g=Vj2!x=aX*K{@-+~YjypVAViXm=7W>}7gY5;N0)N<MtLkWiu#YTfR3Kt7yb{g9eBlQKgWAqxjk2a={Xp8Wei;%#+8)#^RR;wHZaM#H>mbu;?2&ndLz|Jxs_DN<{-W`t0rMW+2as#NG3J)nRrDvj1C1|3@!IIU<<<cZ<x-&#lbjmq9N)H;<@SXKk4x2P!J(l=m=cCDPb*nxGC=y0o@vu8Y`xENT2b*_>(C-PVE6Yp-9Gr}FrVN*o0_2tm*JyX3M|Xy@&SbS!-SGG_vs3mC8~kJsz#g<aSh0fc#Q;%ps^m_<i#)3X5D>ycVx=eWV#V6f1_uu31Ql1Q4iAfgyIax7FeJ$mvZ~n^+U?+RAV7ti4B`eVp7jZjAKT*ET7$7n<5Y~fCq7prOA&lt1BwuhGYGMRm<%^hw;V=k;{}{7y_g4HO)5D<JqTLtIr4-AN>UWwo3X73gbBV1%oG!LbyF`vs)XCIxFE-{BCHJrQ6j#iUYNcCu&-Jiy`3wWVSQ;s3lE2gA%LbMvhqbwp2Ff98Is)T&{zFnP1`G2bwehVhL^c~^yZPGboKSN<7j(>@C`$$h97gZ21x@N{yA7~L~tYMH2tFsa*s*x0IS@rEyL@Ac6}>8Pc8@=Nx@85NK`6Rv1eZ8_Ls8jCY2kG=byG~S757Nmt~Q0rzySHfpaOzE7w<G`yW6A8|k0xx)dw;#`mGCxjmL-MdyLpMa-`tKHWvgrM$|}v7hKSq0FSUjkarohy1e0-awvKi*iFZ1>8k)AUyiE4u?ZlD)lnKE4%L#;gm4Mo1_PF9S+W0^$#kmFcrjcZR_$)vzT?F)RTGF*u^*3y4$y!2VV69e_7rM=w^i+7x<f6ZRQpHBn9%JOu*8`VgU3$Zl&sQhip_rG^UH!UQaQ0kIj+=3IhH>WSOuAO<);eqGFo?<XS-l0UMUE{PPYRn*(f8s36f@wz+ZHLIu_uQL~D@|K;0bN9m5lMG&ljYjSZ9awHQb=eptB(elAHhy;x5NSSoTgozm@)hNwSQ00^j%G(fGOcblOX?cl<HrI>fgUQHi*$VruVvMvynt%2f?W}n<z9*X!ZwovN7O6GQJ8zCljIA~uBt8GDl42iqt;t6>WA}74g#rE&qV9OJu&a`KjB5p+nwPzX+X@$9cgDzwyQKC1OUTuHLo-$Wy<z+#{KxOA^Dx5lIeEQw)uKbSFbQSnCe-?Bk@w1mV{qI7Zlx7n4jBDtqw*JMC9E63rNu(O&bKRRJIf~@9U@RAuT@Qhqvy>2A;$XXj13h%>VY(7yw)kNv~YzWzMX`1RgU);S?Mh^A!~v>Tqsd70EyH1iUr&Tb(C<4d`n7P+9BB885GG7e7w{LBL3G9U?HeDidNg_5&svM9n9PQe#q??JS8ltITz(x=fV>a>yT&QS$Z)2E<LM(lkeixgv1W_3BRI(DTp0N(Gb+I!|vdfg&lJ9As~wmRhtgDEU&&V^A1Pi(&*n+u07)M0v#ejf|)9FD5OlNt)^BtG~D<^$WfS6><fgI%dMdmnX&2+ka<g;7oRkSl90?PBS{gk<VxRFfFjoIVB*O#^&MK4E4VHRp+}$Tb?Kub`Y&{Y)rv5-_^4$K2j25f!@6ThC4p|5bqmL^;Y0^g_zUpVK~br^oyNlUNMyG?Cl~`xng|70<xizun7wRN9US5V_cv)X092r#b8WD_ls2vCT2e``wXmBVrFyIlmZ63b)D|YDD&XNjA@2}7jSBKA;w_>IVxD}6SKDwXvdX#kSItQlLxma^I6zJ1j_e1BE_*v+lf!>37ZIGYT2?tfPwKS^&2%dgMvIu43SzQef3IbiP5|mEwsy+}g(=(qDe*chnCTV&!mb~^iz=KZ5-?rF;oP&KVK+~1JO&KlED=&DA72|;yLm9Je@te7G5IWofaSx~Vmk*Siof4#^dR!SQG|-L+C?Yi+H(byiHm*9SbDj<-MAwuL0cTq5;l>bzT*~a@6J-`)LBvGS_A_agc*}Tp+`IHfg>c#-7)NQCer+F@cG>AZofSzaTg+B+9)GTvEoq%|0W%W*RefZla`Su6FVJa8Wnq!Q&PbZIc#bKxPq)8`v09@A)Y!?FZ<Tl#Ia(XI)T!rvQmmnkCUMIKK$@nvY;3W;V?SHOQ~W)>xKrZ%_2bt@7w${W^H?;)4XT_84(eBIb$U+<DMS&wtP;>bkf#%PeBf<cEjiSZZcNkHe@RHhH*Dkjq}~gE45)xYf@q-2cXg+37#`hE)1`7`4Pwe`4=aYp8#v7Fb+4#8Kt=M)$CxB(}P!~<JJ$QkEF8U+z5aFHwID|z3#SngGfDo4AUb4<CPZZjnL(n(3BE~X4b)3eBAlT3$3mB9^t27l^agMZVBc!t{rtA!H)$CpfZgbyM?MIW0gfYqs<TO3k9waV;ZP{F!mwKtJIBKSE-uLt<@!LxE?l?t5`ra>+@#z;eS6%(x&&UMZDRsSf0dnqJT+M?7T0n$rvqg4|dQV5hm9@ll%AmGdr2Nx5;V&g~RuK*k82-K$1j{(GTtxXW}A0GljC_ad#vzRBoXroPviw&XjyI0d#AB+0K+gTU9F#Vj6gwj4nUB2jiXnv=7>+eBtIGr<2nM9v4~>G2wJao54<ze`G>ReFD?YXTKz#4V}Z;$<>kPKBcu3?Ql;F+FZNe(Ck%V-Z#@Sqo^NCe@hE9v=Yu^AniCdMh3%r=%k`%3CdeP#6GlpLH4L}7l#lC!L;1<F<HDJgC-JPfO2J|Gn)Cb6qBo!4wvP`@!<2JDlRK^u@}pp9_eG^zbuIGHyJL@XsJwH$9}*aVthC^4<KYY82E>CfC=Iu#(}assE*Lby4)Xevzo?j)|iF364v=8p-039`zXfOp>I&;{vT(igzyAa9=09%Lq*82;2<-%XX7=Cu?^s>4RJYgbjeJj;)h=R;MLgdND-7rXR-4Bh>h|nH)IDTb?Xceg>b_C50xsvN1!_Yp#{t>r9y9fvmk9vE%z6K-*(GGk&{So>D;PK#Lhw^Y2vW*JP_-zk;Mvp*fbp>5f$AAfnK~i%rJ?nf+))|uYu%XC3F4ct6Wx9-Yeu4f)085Q@pC1^+xDD7`#Im;Bvun)xGU|+q6ZlR)MH3Px65N44S%T`2YfriuZ5xNxDb`BGfR4LxKnGihv`VSsdiD+odyqyCOiE?}M4xt7uRf^23Cmsc2X_aSc_Rsl(b`Q7@NyF%)l}eX}!}O?#vV2`0{d+j#Z?Ajz8dhcsLFU#PeeN`qRVQxL^U4Z8kfL38>3X@(6q_%FY0x^{=BX2IF{ZLih^_zFZkAPxsKt;EJl=hsTnX=i7($3#6fRpy0EF!D<#U}2Q;h-l#~$6yX<wxddeG*p6a9z58S)IHv#$L5y=+J{RL@8Z7zqud07P?TKSLeu=v<Z}$LgN&Yti7$p>DC0pGOI#D;z$|1&4&W2N-Ek9F-Sp$q{7A=1wp#HPVPsB0VhE4!pV6aZSQT-#IEmb^8#Uo!WZ^1N!k~!EwPcx)-02Pii~eyeP;mAvIUzQ092>Q}4xs1Eq?tr*O+86S?UGC}2}9Gs;1F!wdx~RR1M&NIVJjQqa`^*5{IsTRo9?_Xn|Tr%&o}LRN}1dCausCMf)NZf_;Hu1M)1pwp<>F%O_R}LXI`jM1>i2EHj9>5tghq?&1WtMZeS|x!6((AqLVU*7yycXjG(7Q3*5No2m`)swGruImpIm~t4g*wdSS5QMii*@$Q@+<bFzd$ZZd7oTlgkZ+jLy%BOO#=%We!#LETe^^yR^j%8wf%3ELE|aHg;}zr9FqjlK%S<#L`TdgW^`-7|$ZFfG%Sw+i?k)nZ$Hmi6+$Ba8tiSIaD!dim)Jph9YqBJq(wg{L3UNgBZv-R{;WJt>>lkU>95)+z6=#57PZCK*qJpgiDEyG{fHSNo3tALE3u@0g`ifLxHPKGQ$%^ou4Utgh#2p?Wl1(bK=9)`3~H%?yMr25XEw_g&m2u43!*+@Xce4z0NZ)6KXvajC>uyBmCvgkyLpF4co^6!61<4EzJXV;|@kbO1p~<)f>duT~QYfZgyc$B21j`nDD8X`VxSFn^-4?vF(I7GuC-9B_nrJM-_>%h$gSwm6O$Fg%;!!EcBF+DK2V>(@<DuCcR#>WurqAAzSvHBqWAB&G~k#|j30&DHLJ?3^9zToc!lBn5x>JY2RJw-;-A+?d;tX!+B(j=&ljiu9Ty55Gl@){^u@eqoHv?(!zAGV7)%8GOFDPm~}Q(N469sU5*;PN}YGge7T)Bt^2{9mi%kH{Ae~&i@|@j18-W`sX)CH|Jdg)wQno<f|wO1G>(msG&=Alf{7c7&~fvep(}qVu%x-gI9flOgtm@BfBQ!7PQWJ(@XV%PZeU}96+Rb#6y%(lpUyYxWFln1~8eood@eUY=88xF7-h#u;|W#eFBb)m>}-$hQDBJY<*4y!5sm?o5rWDTDcFqk^hrwuu=ScVL|2yzr+J^`h=ZJ0Gv+m76Rl`RtTD}Yb<~?hdmmw1=rr4TcpT_&+;Y%B1-tU)N&UBq0oL;&5s7lCY9uo9+p{>PK?~(@-6KGJk@q2gIInG8t(Ojh7K<>W5>ZxT`5~D&&`P8U>@uZ28l(8`u{MSc>+fRpyN?URWnT*PA<)9ACKZ+-nzAetnHh60f)=Z6;i*T<Nn45hYAbPd@SiHZH<KG_X_?IA3spSsh-{FFpxW@LyS-7vJHE&BFRU=rcX<uY^**W%|dj6ARQh4*6Y)MuFf&2Dk%@hy{!6}29fXy(}S&A555mCm}WLE%huoytbt~vEG3f@DceD}OU}i}i%)v;TMN2*oQp(@1$NiLvM{dMIzuBJ0QT-t4Tr=zYmMpN$5lfn?dK6LjoH$^sje?<wMed3@eV{VA8;z(tz3YL^QfM*my}?A^vd9<GlJB^cq(<QCPV;LBJfeTl8^Z(|7tjQHd8m{!)_O%b|=!qW{eII2jg;z#fCl(+AZ?1tZ~*fGzwN;>!nV%U<9&Lo^Ef4z)Qvdr-k)H6&>fZ?(?sRDR*@%t`NnZ<IgZ~uaURH=Q}2_!N9ewi}Fstk_7ns4;Sa^FS?Y5w%56e0Cm8BQdg+?nNTdjrQ8j%1@LI7WJxlLl78Z%FwQ_<i6D6NET4}f^vCR(^ZpZGqjqai`c#p`g(IcHJ~cB0vfjYoNYq5r(<R2uTdR#zP)=5!*pzvRGkKq3WgXl!O)OqbpKaDOaVwi%O}A;&0Bk|ra%bL%Zo=lm_f)B-D8@ERcuwq^uYTR8@UVI`#v&)c7U-O)X-Vit3q+~p7j13z_3f^vukU$ParbKX&et!xBIUfdoHCjtmR?fkD|1H?A)^E9%L$R;`gMGO`fLz!x+)DKy35ixvQJ;8(ogM&_eT-SHLD7jMmv^s2t)lB{%b|GV&X^ND^XYNLG7ptH!=!!2#1@zZFVwAwitTGIiWN~T`jTf3KQU66`5yiI@ejuSc|XNp8m{y4qh?^nGo{!E!Ww-1fRjLKY`argWXl(4WpG>AH{6UGSKHn;lCS?5OxK<^{^J9eh$yjNBd(12B-PJ!{Xf=Pqvb8)YsFHVDpy!fIuY33W<d3A{^<e^lgDT|E}}48unk-`-up8l3sZFC5>dSwSA0qye;rqsh{IP+mkE*Bcg2@4c&=E?N`Ent7Wk2c^u>9rjAzulplQ6>Q}1GTdF#BhaOP9oCHv$27nd`h@|Hi?3nmKdfEMnxwMi4z{t>G+Z0B``s5q_`KInTBO2|u*(gX+TTrYx)}N2yebJ&pcMV5@f6*ENCt;W<C(43dG{=)~7HqeNXn9ZVS1<dihqSAY-2}!ZTlSimx+vUz-+3RMC!y7_JWxGDD7q5C6jRv|rCMb0NvIQr|FJ*CM7JR0s;K}&_uZhmGeIhTQoj-cjqsz$ZF8L#L>zCzgDQpiK4*w0Jh~M1YNLodA~=+#pQs6vW(a~xrDYRsj8P?IVS4Lc>IP<I<yBDFH*=N+4P{P(crWV~i%MV;#m#+g>#FuO;)IL>7Ci94-%v_)o|}}1ZC$FCiUd(!01wv7O=C%uXCB^ZQXcpui@*m9Iz+BFENVRNY1Lvb4ACY8`d9_1nWbr)nj3QN3RpcjI|3NPu}vJ{A@ONo264b<%F#h3McDEPz774`P=?U>O2G~nec%ojDE8j=v^SY6QbW;sNg9#LMeyhlk6*{YF2`IH(xz;cyY6Z#^(%uZWd&p2E!+!f|Lw#B!bLn0jucP&-ey@?)#~=AsJhRNg_8L*)6GE$mw^HltxZl)Op`y5#(*D$op`>olWo|G4kkm&f>hK65TXFe!t6B|RtzYUNUPx&<)3{<uA=a%Y_o-{NirmtJ<!s0RLru7)5s?F(+CWR;7tNqF`^xOaSrv8b@$jXOBu)BhFL;MQ_~vzO836z0?O!>(S!hn?&fi28Rc(t3q!AvM}zi3k{jvT`|>OI4Sa87fEi+4`*_SU_mN!NA;g)97tvhNzd54{1FH`M;~R|ux=U?0HpxTfx9|TUdzBS<tPGPjRoCzzyxIQm$@Xun7x2o@NMrz-zTviDdTq?bX+^R<LrB$XZrrcMJTX#PYw;Whk&K6r_*P;%_5)o9PbKb0=_tqq^q<D-37u^(*q;?bB^AHn{9&o#9tjnONPYyxIWa@jg2hYC_@ee9SEeQ0)(vUh(MZ0YP6anCDzWX!Fm=Aj8LgSH<ojR~Q9062_OYWy#RgjXj5ddeaxBZEJ<A6eQ}m{ascs&ep9E5tnF0PS64d@>aN$J4A~Y@5yZcH~C0gB<RAsFE907zbROA=?&6g~HE{bjfYB#XLjB|M!Zd(@|<b%Nbg5W|+5;Fr>4G|fv5tkI@ohmMT)XnYur^p)b6v9^BN+dQ&wHMamuNtqMi6wv7k8*Ej3|9jsBrAuJs7bHhpCF{J^xw{u|G_-o{W`al;LPVJIX9d_Ckp&XPH;O-?y=D<9Fbk6iks-Xwy;q?6E@Aen*Q$5<7mVoBXPyZvT8X^pK=Wh(60hf;Tsq5>I0c7z+HB$swegBKB(PZSzZiC0i5EJ_O?oF42~T|!f$bjoMJHOjktu-+v(nGRwfsZ=@)-P_}s;85@_mE^7GNe!T~7-C>QJ5UuP*M(X;mXTB)nO{jxV1r6oTSxJj87;>VDm!k1a}cvonLT=p7rFVu>G`a={5Gi4^i$0q7QBzPVLEDzdi2y*(p(n&!cpOsKQ5fonrW&=KYNo@+qy;e+3jz#UuP;!ARwW=EQtj_n1GxdH8Af}PYM$yfM1~q2C3n6x0k!UX<sAlgcsMQyl4}@PeuIpf}UPjJ3MTUGexol;OUFy8~A#YK#3;};WmSv7@sj<y;O`|ey#O9?6KaO;DU2_8=rG%9$(mkpOR`V)6V6C=N;#yT^$XBY;8O`RXy-sZf2$E)Fg5ysL``iUoDN)#7Oy?)?r7-LO2n=(tYGkpjtkC`lMKYvTcQ*nSLgT^IG7v`ro|(?X+G9a7JTaq1wO?ch;xv<0{UzeOUU=2Cjh#Qrxnv4;OAk&Yp+E@otMl>A7K)-fOkm#~b6KSnTUO~<wp`=tfrNb-b!$FttFdYXk!81SHy{hiH(cjB(}~^6qo4|~JP~nW<VEfQns`Q%E1{|mnedU(>t?)JNCGE_3wH$WSvhllHRV7xPmpk-jqgHgc+(;UED|iAJNz@%<19$2g6qm8w;bSQ2ZS0>7=0x{*(HQ+ejyaLXLfLH@YWpAMO{Q08_TB+-D)HHB)MY}IP^UT-_cEAd>oUU&^%r8T&7~iEF)C;m7m49)Owoq2ZgPYvji<|#Td(j*rS=YuO})PN?n$tq;-uW*-03<q5y1W{;&9b4;nw@NoNn$1SJPJxu7Tl=wQtJMT=)TEnNhIv)a35Jozgme6}Oz8?Z+KW|J96CZ4*_?$F(y(_dK+O$8ENg|^RhV(udh>~V1PK|<PTm$3$5=Ec(tMsgo7KCc+^Q{1Ro(4nE`iggO0y%XkF4PCmS%Fr0$w^Cng$OIZl5DL>QLA{qBn|B>>V<9=XCF@i3SKt+-3FB<|RKtD*h=vvX-5?kt0mb7i$Pz(a3>)S>SLOnbHhRW;xIlm(!;Taa{}5@f5qCx3n9v0wajRS00(Y+I<7OTaZP_O{_$ZmjEcq9jw7B}m#vTn-^<}2^7|9WH*s51hmTm5%Ijk)rz?fQD#xz9p59<Gy^+VW8$Mv!|XiGWPAik5k5O7A#XwI#DpZO`#1!^nJd;Bh9b82NbY-%c?@@}W)+nA4PlDE7QcV~P_ebPaTY8I`h5+56zY{?123pgz9JUcZTX-k0qrISbTtn-+=21MxrE8*A;<qhJ85YUfEV(#??#*oDW2$a%X-_GpeN(Dk?8xA(OBS8PSP<>w^ZO7!2@_dC%`&gVlNC1OhJ8RgLO}rg-x~-yLYfzq+*UKn{mRQbfuW!&Dh9JwTHq)|p_kibyqX-9xf16K&O$o_L7a6{KBOvonS@h96qZdkFnStr+4+IuH)4YgV2-LH~UArri<s~nJp*Q9~HErFEDdHjZ90%05<fI5zr63kTQw_8Q%rw?R@P*NzU)efZoK6MTGVU#mHWyndF`&q#r}u@@5FY&mtpeoKAb}KtH65HMsX>%7Y~e!wWR&aFY1*M~TSuReFzJcnBJ9qW2tb$KcTw2)KkSrt;l?ZyO{-fZ*L03<_M+0n_#u-d-3Wq5fiDWDGa`nl!$L<6Rk0564P#NrgE_LsJ$f!vT2|1Ko>Igzspv&%>~%Rqv&v`B5L8nxfFy6sJSj&7q3<stGzZ^DrgT?8%bOt-L%zFH9bMV@i#MKq&x)ua#+pLohxQ6{ujmbTautI@l92XxlGua6K>u7MRrr-AQmR+Gz7R-{0pXj!OgniZe{*|7Gu2&3Yk86CT@SV_?Q8j5)XUk$f{XYhnD<~(6zr88921}svSPqABI96^8c;7mwSSf*$9xE0<vMM=DL%r5P-Pf8Y#W2#?k1lcJ8wOk+^>w+kxljUeH|KjD_*{SJ!cTFe)2TGwWSkJk!GjJu@1DK-P;w4g?hkD!r(jI3+SZ@1Rjwa0ozpFOQ!WNkUfHGL>Z=?N0s#4%HT#FaiK_Y2iAgBREyD4k|fbz!iL=lxrTa-I4rN4wjHE};?n5TNFtU<@F1#xshSp7R#bW3YXdm1M;Z@VqQ9{?_t-MDQBLt&mc}pRFHZAPm+)q4<o^j4xBkU9x&kZyh+i(9m{c$XtXE{-u?fN%MH&HehsdL)uhepsbH0DDrFfvCG8XS>d9~<CzaHtdcU1(xNc7V$ex~ckka*a;Q^9S-Ws;Y6Lqiamun1cjpJ*mAGRx^iG3~eHIN^Q36P}IUa>TR|DTaasV)w+2B?Mp&NK1~p&b)g>`b4<;W`V3S+Z`p+RjT1qUYLz-R5_%IC{R))w-94OD|HChGuv2P623erfHG)ba<52)^v~Cive->9PlR6+kRsY;nYa<VLe<}*L~PW-bQ_!(==4*_axsHxrjCOEIZ@1sev%<VEn91_UdIL_6KUrM|ALnLJ(3{0_q-Z8LXW5+Ohn?3wgYJ>;RsJwV%-1dFgnM=6VAw$inH{87k1$u>2_~5mEURde;q+IKawn3P?0pXG(;(5S_NgQrw*uyh{EnLiBq${LD;)O_75@sEC{hO^wR38HoIXVUYtBQO{7M>;vH18y_^rL$|xrgaC9&{L%2URW#igNDSt%nfv%%Hfrid+*#KmDA~r!mcuzFkYL;S+OpQF@MGE3ZR<rN>%Ok$|&n_)iYm>C&=<jlhr2+Cz(34Oc!G}|d%-&X&6IG+8g9l(0eZVlJ4@x3kpf|jeqv(q|y-_N(Q{<eM7YbGps>fs2QW?tO87;4C%?7SrS`1$x*GZ81Lgt!z!}|3`F*8jM&?IaKneP}aQk8g4*1UuYWiZtt3B~waCQd%Uv^m9^&s~b9?5CX!m95z?EVIVu1hVXV_e;EV=~ZJ-KXUqR(_O|{z)d>E27lz$0nAn0-u5Vvc?CdH0-CB%xu92O3?mX$#*tE1NA7!AsY=h18O>kreXdmrNlei*?XrON!A-R8;$)J5_L$-jVa{cn=C+MSQDF$p;{M)U2%lP4W@a*sk5{<Tw<W$ppa3XSc15}5z$1Qm%IUG!MueF$#m_KxgQP+GRVJ_hA7z9B=#U|AQV9U~IET9fr8alZ0O|$y?i^Q;StiB1tedxt=Wf&L#EM;1?!BPB)twcvpavgb!@?BgjP(30G@@n1%e0RwA8l#d<Z<&{+;qcs>*6SJ*8i~$kOANnF$RE`p$3j7J0Pn8p>$)W5V%5rKDfM`G1uWr?X$q}Ct3;w0}6w5?r)(~S<$#FDNMTDl;t6bv)siJ<KQ3pNcmQm7#21rXA{cw5g+Yejp(y4OxMd;7kv^|^lb5H_ZP60oxFJAh?r|H@rJLVla@_#)J$j*RG$w^rnIz<Ct<#TH@OpX@p!HUsPyVs?#MbBD><vH52Phd<+ucIVh|4XtckRk0NL;p#z~X#og;Y+zq51Bthv7=GR6(&-y9<c@cZsUNr+P1iA@ns!}6);BOLQ=*$XI+OOHO)hE!<p*7Fvj2;7dQNSGCY6RW#X$qBA>Ej(1|$_ey~X$d{HVX@A1`Z@!mb1p8ju5$D3Mbho4%+!78N$bSVKwq{zMQGW}2~Q-esdv$(lG^hQ?4~H>eE<Be7Uc?Ljv?Zz&Ysi9C>@zx(P)r^AtSVdFd{u*SrT@L6+^RALx~=`^LObyIK+p83PK#i6guCK$Na&TmL5FM8Jt>zX~!96-AZP0M~4A_^*xxWf{)s=c>^c#f=(m>Zp0%K%0t$bf;OTIQE5ylb>Godd*QL7!?!#WM_rBdmauAOy9s@P-42(E@A~_;)XsxCB&~Xa!h3(ED7J?1ZCjPH_r8jx=R_4AV|^H(OKPY23ocp`waHF9{`z*OQM3s}dS;0xnR4~BG~-lm$4{$`?D4nm?UK$%5;=)afJ-lZ9?O_&iKwNXI4KJ;95{B2eo(NZVAz;p`XQkP!6IOF{hpS>rK2T3x|kVED>MNSdmKi9Cs&;$ce%DpbvB^h;M~G!Q&>dg8DaWd+GqN?eq?2~K!-rKbCn{zSitYA=-2F=97HKuzMBFqMND@Qz_va<-Ympv&Fv6l+31B~Dp>Op6_WYwGgp;X@K+58+@y;pLWMn14+T@@%(vzgAA>`PA&=&#lO=X&8*$QKuLv{uiUl4*LO6h?*uiRcNA75_SHz1ZMAatzlS=seDwZTufiZ^X+<~jFXr`D<6H+uqE*YwCL>rvt_J%F7iy##6q3b|>)-|CiDSEK3xc|{pWYkFCunz!)VQOOL`$P8e6bAq!6eCI@{`fFWxm}>5@f)8M<(s5p$^X%W&=!v@Wyw4W-6p@f^7Fe;0(#DZZymN75Hy2nmy=we)+fVSHF`p3X#>$`JpG&3Hbn2uv3w6ycENi)*HS+#Z;S`)Q%(!xL}fg&c(XZ}a0<y++m$k*W}Xd!bdL*+5X+QStwg<4a$;SNJJjFZwMRvn2JDyG>bfHOBfRtF12CShh74~JW4U&^xa!UNoaMEQY*}*gc-09gW29&L7v%^(-H|+tVF=M)qOVRPMf8o+D;W(&y-MxOJxW#mcwsCeRJ`VK>_dYk#C`Y#ct7|46~gf%cxzTEc?nTrFqrU5_1}=K<kMU!WMN{h<TCu6^!I)co)cGFY~sq_xsl`cR`{29w9N=WQv_&>j(L)g)khkdh@$TkU|G;|`rUmDr^}MnS)ohyJHl3^v~su-nVz?U4g`B-dByk^VP6k|^dQf0877UOrImbBp_%smMtQF20XDjde?_@A`N_boOk@D{g_@LWb(iw{Kf}iw5c>S<(%4r=aijy=3Gg)_87htJ91qGw9mo1SbUFps-jJbwO6rC!FROOH5Z~=!glc2XqzING7>j5bvWb_vio>2MNdL0w0~j$W3qa;C<=S0a>d>j)E9dj_)qJA%91F)WK<bbpkqVF5E(gHETI%xEu=ouSErKbW!64bhDt&0r7+~gF8{#GXFUwi~F>o?~E<hMoSdV@SdY?M+Kpp?to8Xyr;hEh_Ub~_3x>tf=))B}}t^~2S(1XqXeE+!ON-=g=+7Lmd-n+?4==KD|heF;}KE@cHznRALXewu%ElP^~CI>o}&!<s&nXxf9nWvF;WOss=T1rlg2hMwehZPZ-T29Set2>gsodwzX2H1A5gIY9)CBPx(^!r4znxl)ZC#*GnzUkSake9^O;3DpCK{)Lg({xT^wIv&bOgF-KWAjocK$hzpL(XSDCb@e<Dsc%g7vI0nd9Sz*^nMkNNZ!EHK^DL%Y&>bZtBfZL9FEgdF<PY1wc_C_J%Z-u=F|`U7^vImh1@(?h}fls<j@6Yk}R6WF2iOWY;@6pb~mnYgr?15kc%wH&sm<n96=U)4H*9c@S_49i!ffbnR;9RG`v3~Jvi;m_y=3tfYZi}ZFDVbEW~hYF;*B2{`AT8m2KM%2m+40tz}aWMr3w-{7Qab<)nG;B(2PVCPY%$O_DB3{dNceS`u6ina;hI$~PnXSe2)hxak8!NXR{r#_W0Gq%eRLyg9&kb12d4A%=_w*{`oGrc)@<H<p#n17}d80kgRY;mDToe2Ttg{)riybe1(InqsDY##ijZ#MG<HOq!#F`_E_`F10|uwwy-rAxAY3#(KpZ=N6b6#SdtAL<Hu%oP1K6uk7#=khaVv8RF4y-~vq##c0G*R|cGH1wUAPTI8o3XKB$_C-SPAcKrdvV*SoW2Y3~rmbd^vZ6ZDtn5FCu*w`V!9T#fZcUj!Vw&<LR+Zb7;rjm&xs5(?n)RwB4JM6Lz`MV=bl4T+EsHl}g1k^oTW@22jIjWpkXma<Y3cY|IC2pi*!nRyW>AIYs-R!8JN+J8Sy@olS*xCtVu)%#~Cw}FiHK+I$3yj=!KsbJ+0|IDb6j*D&KdQNebf!ER6*2;*3%*(tk{`s52aYM(IWj5I2!LiJs8349lE;4<lq7}2aP|vq*eo9JNTupZJ<Z98lFCBRhJ{!UCDkJP-x1<!5?z~+IEDWd<r8U|*g|aeg%DdqqU5qz)U6;9QLU}#KK+*ZA$p`3mKM<gVB%oH;<(u^AK&HB2PLA-e;B@ZHB`PHk#Jc_*+d}GvKtBB@>t*xvFDEgC}&~bi|=3pL7Q=rL?$ERQ~=c<g+qtNeZB=#5G*3&+P-2fcfi*1dGHo0?>MVJXCY)4<RxAHcG65We!!>4dZ0m>7>@EFN;W`nu_($1w2ooU6g7F&`Yefqm>JDG$52Hi=k=`LS}c24+M^*EqL3tI2L<bR-_G_<?Ne^psN7jt(@RXBgiJTLottv4Hqj^nVyCHP)xoV#BGMDISzl^f?NH)Z3sI5|C1rQX(FjBnz7sU9&ag>9)~ZRsDMTO0A_#L9YnV2qQsFUtthW73EZ^cWGSn=2&bW;&e!_$BxBCe}d|h^hisabf*^r5$4J7-~fs$MdKA6WC54e$$WDM@bCyUrqrvs|M2V5$7;G-FEpbobkcT~9YDzXTkUaJ^b1aV(WrKo>TCSpX}5Hg?=s*|E6DjvISX3}$GK}qAd_dD#o;?UpcE3`3xxn|4jpy5OMC&FZDhL`G@;S6Sv(Z$w<!^FsaBp&*Z7t!eCp~YJfR_(RO>mhP;&6H4YckapX>RI2_vq7F?X*mHDYMg)|ojkQdFi+Oyw7@eZdT<`m10Pmyo-00$l^p!<MOL}uYZ{!28xD>=lU8I*`v!Bq2SN*6{vyhs#{u=_rQuwip@Uk9H&00R+Tf-TC7GmGTHG|~K$3r1_S6g4Ij60KeQtT0n6~PWWGK}u$stx27<S%=_Lre5-8^Ms5&8g3_CJNAEP`d;ty9H8X<qJBIdU%a2R2p0ZO1$(q1*CS`qIG|FKZ!+B??&p`<6GPdH_`}5OlFiA{T=o=lmke*v|4_7Is{vPlUJ_JO*SLp_*jCmArW)1Ew+MuZ^AHA)Oj#4?MlcNF0{zl^sO`UFja!=~=t{mt{h|Sxw7khU<JVKx_u)VZlAPSU@%S@D(q>mkKYyIZ4;PQ%D!-G?5g6Lb?4eZxliu>q|D}6azp$>unRIR&S099eD5{nYCpjuu2!I)`KK80~EzoP#Y8qJ<Uc_df<6Q7PRX!R{;j4e9dGP{3%IMaS?1*Kui=;bXUKEE~iU;8Ka|EoY!~_Cz=b~zYD5*p;aDakcoTXx%<IP+Bq#>P)wC{|LhFO_kTpVJELYjttM4D00TU99<Z8kA~>gLyb6gg<d1k+w%fq$^xTlq|K95gxX%P>!;=`=`aQpF(A_L3-Updhpg}r_nmsAAp!z<13#Wv?hWSt^rOY<*I}^=St}1aYnU$^aC>ochisE0&NhT{NHXJbXu8d2RsnlhWtv9njR2r6F6Uene#+L#@C{cuM8U%hZFnkI7NQqdULOZx=C^@w7BO+cWuAMX=?9wVw7PM=sho?|%I9Mg9r1@2ao0yIF9+en7t_Rzgz6G#m3Szc33&1y{$6GuUwBiY+DzJYT%GRarsBI>)E!VjBdfm$_J=GZMo5KiJUJs@=;2(y3Spw$H>0LirydKWoxya7sH)VR6;Nz4PHA^3IL+28~W$@a4Uw=%%AuKV4$d32aRwlPxC%Xi>3x}@zcx|S!G&i8XDSisxx4STUXAiq{5k=`%+Wt`ycVPJknz)1n|2PjSi5B#i4PX1hc?vfJ#(Ny-EqE8T0rL2a^G~aBgTZU0sV-y~g{HnO6Q>}GfQ7z_Xrd$7T^E{G=IJe`O>RX!(g_ugy5%>5m_3(jeYzkpv8WOp;rx{D7APB4P-!N}sV^fECRaM8!clEwjXna!9r#zy*HCzb$5!lwDKmsHk{RXs1<{&xb{et3b=5>k-10g^H~{|+SYlF`atMl!*byGo9eRhTXQH)H&i$cH?Z9l@N^JNqosp*c5vU3qLKQ4U-YjN9yuA>~Ne&qf5cQ@C00N_CZhFZM(V8fyIn99A_hlE?G+F=H1QYy=9BRe-LJK=3_DGZ8pD{k|`2i9X2$=IwD2XYQ@TG>UjJ}|%^xM`9M@`dzP=j=E94><~q;%c%um@K22*X!cpy=a&rC%IQ0r2TrF{9cOG3hod@=Z5dvT_ceE(K44ye_79!^Wa(tsNZi<VvF1`jv*4P>?b~7*1D@`vHomI}Xzmw#&Rv1~rKwFf&HjneQS2d0$B7{^5jtv_<|^A(GX|ga9QW{4@V-N+qKchUoO@B<u3vbAq|((qI{<UyC?Piq<ODa*m-h@-zb&L6k9Oa(xe}VA{w=e+n=Jn`O8;3%_$%q<OVK2elZnOVu@=SqvNFJ-^u*20^?=e__Ips4L5M?W3KCS=2cPC@np2eZszlE^v@NQ4a<hPttPx*T;_fYaET{t$cK>`xOZbYJu%i=*qT(__&OQ!m;b5tTpJN!~#Be#laf12ms!qx4J%?G+hk}U}8_;PFO%Y(Vx?ky;N^ZygE}u<o7pqM-njg1Hs+P%@(`?b&y1@33I}}uS>&sZHg08wca~tYOV%c8`7!*YTlAs+8>diljHv>jH@hZ^_8K^R7c_$MIj01n(d!!BaTfEqIr_NpCr)Kh$~=3*{wE_5m%Y)WZ1_v@owdEGJ$V!f;KN$w~ZFMnRY$z4igVCk(2Nc<|=~N&`ejtp>hG=i||n#oFcxj^$mUvOIJvi0`at!oj)milYH%T_qEQi?Dq?sZHd{t{aWeBFR`j&huxDq_Pp*l`alwyv}3D!6p^cI<088WA=HC`xooupC7jn&?H17PT|s59J{qKgHaY$JMRKA*TenFzpi=X*-xZ|=m~uPk73%rf!ysWxQ9EZ$n#=!C?$SQ~uuneg>+c#yEYU4oTEJ@_;o!28XFAOuHvBX1H=chBHD<BdanXASoO;@b)Qn~+glhroRB{N+BU5m%Mv~~226g^$*1$u&WGJ0%UITQHN=n58-Sx@LT`MRHlmpGPeC;xb(*>A!?teHrcZeqfXRgOGg2EEv$v4C#Dy)QZ8e8H!m3L-MDs~F#Y0fyGly{k6rg7u=ouz7onn^lC@*XNbJgdL&*gN$;!FxWf3MDQ87jPwI9#h#{vDB7K1}~tYw;e_Kq@nmV%bHY4U31+wB;D3Cs>_N8n0rWHAt`sGqshBmsP;@gV=Ln_9_`u;;7^G<6jOpov3`)R1d}Cl`5GVyi`3`BCKr<vPINKrG)i);q?UCRZ+L1G3g}Fihdb0x7PB6qsDDb22`oqzPm^>HcvMuQS*!6Gd?K;|<rq{Wcq`1A8u=E?7sJ-r=GQR>bdoN5o|}d3JtHGCnJ``=Ab}Z-X&BD2K=l38BgLx64oL2S;ftT#l6j?PaPxd&YGouKoY0`$*LE&*tJ(Y)KR7UuHYc@Q3ub~Ke2vKl$VxWj;LU6d|FWm@X-}i}xmpFK@@b2bx(*)&^^~eE;fN}GLWg($IanPeZA0oEEI|p=Nl6_N-VskYCvej!=+lE4*F9^2nnh^YYzNagNmwER<tdR62~i$ziIVAoCK66MWMX+F$s1sA|K)Ke0stUOdK*|7Jax$KbYqm*0c?FQ^EUgvmQ4sx9H;gb!>v;Oz2$9^o8P9qaV8Q8oy7mvR$#?e(~L=1-G4;lZ#5-fxv(XmLs>p(Es_S-gsedn=xPeE7#2hnwK3lbn9>vj1en^kHNpasL|u{xpYkFMt^gevxR$&@WMK|L$0qoD-$ju0_DuA_G@0AffGxSJF&MJ4i0RuyOql>m(R_-5%f2Q72P0Qn{(9Irg<aoZ>W8nmUMsgsXjLR}rLt?*v;&1Qyk-K!uPzoG@kVi7a}~Y!EY2;1fF3I}7_}@TxOAN4fbp3B7@4Ixj4{W`={x{U33t&r>=-JpS;$K@WSO(~x}59D<rEDl%qTXbCM;z12B*jjvF(O(O);S3v$=tRE9Nc1X{rJtsE#|J6GOI%!pp1t)k`{lBzR(!6yCrBur~KUZ#E*`IVA1l*R_xZLBpw`ck`yu?$jA}zPE^FJ=qWZ2G5~S1p67t-ss2O{43nv4Hv#wc3Hn%8o-eF!<&TTGq9wypla+~NB-8IT{v+{lGL~hJJ5(h;LKX;U@%;x09ZWK!Bco#>(=@J8={!KjhTyiqv0cJd`yOz96UH{p64s#Jz1)G)C?X!AU`Vq+!r!Muc~YE{DaW8eC;v*i6tn@8}q9Suc;i)uvTNuaB;!(Rzjn?dCYU6zgXkzqf2k(dPp~<hQnl3XbAr4{5jQrd;qAET;BTj)n6z_T7UI$5+tnmpx!=ch4)w+U%M4U4-gInWF#=+0>mxB86QmgwG#qjSHOG?E2IX^$^E_TuB2h_0u}dEWw_iK|IA>lJ1c?6T@{Oq3sn-)@c1eQM+r{{uYO&fp<NL}-GqUdapjXdhsJDC+@`{L3mzi}#HN&kXXhf3_$IFUlceTlh{}v)UhjL|CUl(LokWDb=`fO6Aozpw(d)?IP%o!Byb2$n;5pm*{cyCHmtdm8cv&DbofsrJw*!Hsm++@y2=N*ls``UpP3{NFM%e9K3*kk*$l%Y~sa$>$@QGy*3je+OQ)jir66nmZ+bbEc@wd}K(V>&A6_|RuIL(`g@EHgQC)a>_zL2><vgd?9qVrGzfeOTM+b~qR&u0#U%^-~?pEtAWHh-BaBZi$^7%;VkOiEIGJ-Ow*a#=CXY_>Lq!Ox^eFiMU=u!z$X$%L6S7g(3*#gc&)e;lK$?AFhXr`lg2x5)>lU<LDT+5#TxAakOsToVX9<PPDT>FF)8OdL$%0$Q^576P-bhN_t6rz)bh;M-YM9@k2v%Kf?(X!3!qs;cxrmjzE+5!Ap-#`HUrCJ{qkvZy6K3!}>c$i_*f&3+;?4A@l!-hp)Yg_j0GdJ_#Xh)bC(8O6DkvNACQiy1C+wS1RbG1BdF6lWDy(@YYD4C`u(Z#bG+pL6moPIuU7FH5_m5W@{NhFH7vowaTs9tRS+opvq7Pw%$pKPU4mYDqc_WhXR1dvW)wtOpbmIX<CfrzZ$nPsD6g9j@Lc@_;|0Yn}#pMs!#YACNIZctTQ=ipr9s^MX`!mY^o?o-24#k}hfbFdm9VDbtj!n=Ni5(Crkx&!&NotrM$PY{E@#MO>v#rnx3DBq`NFW_9q5F17TpO!GTod0qIM(i;hOVvfDtGEui*a{_hq1-P*UvAyhoVn{ai>A^G=3eyVV-O0>{RV>R15Mac4(LkFJLyUW`L#lj%Y4p+_aeFm)0Fo1U1vI@7a0BtTHyGDemt@TWhy<Eq4H^M1Of**Rca9LMztK9P3f3^f=G#s!-St0FW7dRp$25E9Syz5W+G~c;2rY%VTB7}7Vn;MuhPD;6v0Z5r3$A+2qy~{$lw+=bQL_KXIKvpuWXlo&mnS8Bg5#u3WX;EBqv62RI{Wo<n5u~k9LQJ%9aOck4}{ZM)gHha59#&0(vpyP4ik!e$CrtMqG|3~Am{ymKC~$_Eg0o_av9Ocf4G*&B6+N>E#bIjaiB*9;zhQZ5*Ok+x0z@FZ)G46ET1?%l<S%sG^CDT&fy=A)cAP(BkQES%`p{4U>iS0j2ie{{IdZ<q0n(ZiXqzKxgRNtx*zE0{k-7w<4-tmZQx^C>!)%eWBp9fKwAG9s=j$Agd$U9e6MmzX_DPNiWHq?%VhfqJb@^CvrY-m$$Q`cIkLEA8h|LF@SfHH7|#E+)lEx*vTQLJ3qI({WKiF7`V?1}JUi3)EoVGkzPJa&J!+@m7i2w5G=s*t=d~{EyyFi{@24>Q9UUh1ofARRwNfC)7$axa0mcXdsE-J9D>i_LNBegJHMYDt(_2mQ=`Oq-xtplQP(*e`kgGr$ER;Jn1E;e+NEU(tCAu_~Cg$fx<ZF_!nFc%Pg~(nF+5>M>oN-3|E^gm~jcn!qMaFqWWM?N-eu^o#Lb{1w!=wT9D3g-$v#nll!WSDf*7;~>8MQXAHlWfc{M3MYiy*rq{La*nxxZ71GThbB7p7!AV$mw;#0>E_G2&>${w`WvuDSqy(o%%smHj{@_tM%AHY&^Oi;)8ssXDu&jD#t*+$U1s%y}b`6RN)Tx^}dQl;sAwC-;P2yLe;7^~<oUaNK@+bP`~$iLw<+e?U25CyrX1j^b|DjW&bq`hrbddYN7ROz!+<21KFkRYq=5>4C!2RTvPYG~oRwPfyK~6*}ZX)rnM+6IHWfFLll^F|gUxl@k%>X($<8+4?#L<uK{G8<rx?u1V<;=@pb|4gqsVH|mC-FccJIEHWYrvdd+i8$mq~w7-)hJ*2g>Qw3tY%M;R!z>X%i(`aH$gaBPtNYu!-M%bcDM(>igL4m0FIK`xzl2zhI(IRSWQYv_>6@fO9E~2m+oPeRwH0A>l1%*mZ)uto0{e8wG+1Oe)GhgH6Y1Oi6T6b)@H3!)eyga>u2r0#C(TR_$R7@OG0`N<O>*Db0qo7|(K~_C%#jpPoTg$Oy;$rzJ#I<05;+Ky=5MSpe9rRm~S&s1>nIw>#DB(&!a{r66!C!6op{qJZhQ_9Z0At~Wubw!F{L>1jBeQ`!hnrJ_OG*@$Z1d2Xt3<^F#$6{G25zMNTRsReIz5RJD!VG{Qk^y9e^noitQ^2%gcEj_fC`40J3Uu6Tj!eFfh^0{1$%z(;<ygJ_m?$z-sM7xn8bU=b2L*Ec4MkM?;Iq)mcpjv>l>~*$76YCkv%;DQ?d(+?UID%0BfZ)bYR(|{Em6c@OOn!gb-h7D(u#Fideb>`-7N!Keimg?E@uO{3a0JO>Div+Z&<WQ{Zl!8}-_K%~tf5z>*}fX|xtjMvAtK+5g{}DmAtFUTXY(b)H=Ao%4jFxV}Qo!@fj89jR<@fFeEr3g#4fw`b3R=D_>72HU0L%N2n?xs(*we=Z0+a07IRW_Pkw?~VdN*GB*`*6Iw_9VTFoVlLPY9J$uw6s5b~ER{CB$e`;NAzx!;LGB<oWD3T6Oc@$UmK54brLwh)I1UJ=$zZ=%N<sv20nk}oFjnr0jj!}GA<t&wcgkO@jtz5}8#o#`la6XidV;8CB;z%b=z+;2BPdI!OgrMOxBZcI4re?yCzzQ=aBZIyArSDc+=ax($~OIbgMGP#0ypw$;o4fkbg;0Nz1!QI@g?New03HN5K=*FN_YDj)c+yVT@Z_t8u@c{BK(SMG?g7fx%~c`eL4iV8tl%Xl$Nm7(1dK|7GHQhM6kj*TDix9GGQX@aw@ZRW@Ebt-iU9M?X~T(BmXyg1hx-&IF=NX%@9?Fx?1d`R?Be0KpC&$5014N)E7^Xh9%kKR>#UVtrSc(aG2r(K!aLSCNLw`-UoNQL};;-TzHbd1hWyA-Sl1Jlx~(rP1)13lDTBzRxtT|Ze<U@7S{2xG<)-Ge(V7aFl{!n(@$+3@gAMvk(XA~E`H^2my!6;vCZ>SLau>{!gWRu&sCW}CH#Dd?IEHf7^J#XrXjzVGht5}rvRxi$bsb>t@7#JVRqL?LB^oADNIT1oAFK0)(pGIZD@{y<_Ae5Xu=P7(IY(sw)TQnzqsLm`dNohOLaujTW-5O7Ld6AOYI2^r_I&sJDfak8*ONb(v9GaX(!=Aiy<2P!q|P&J-!QElSUl{@zd-GpVzr$a9)nGAP+b7N%XhyoY?ixU5aBZ(Kk4zc;G4nO@>00a#O!Bv?perM3y-AfWZ$V4W@+FCJ`FYyeiccd#p%u?~FOv+69R?yj11p>7Hum+m9etcZO?Z1PPW1Zl5&gLu5BejljAyum0|EEYcm7iQR_GTqJYTASxF#lbRPaWE;~5!k6DV7xXzmHM^$y3&|hvUS1T<OoJ`b{o|s5B`l2P6I3LBZSs;$YqqOCVqw^)P(2j~uoG7_r;l8-Gekb5i?dx7Oa(9nzp3d5*Z%|%Ad@w?>n?9Xi-I6~p~*MTo;fkF?}N~W#<oEH`0e<p)3{{*y^y0LL&AuzHk^~Hjh!}j8LgN=uut%Z>8OIN>y0U6BGAS+<AIug?J!R?m5Xp^s|<(dij)C^`HJ^S?Hd{JOT)=3^A~-+bp)9(`40y!2%|eWUVL{-mwtxn;GkNDFkN5IF`)9v&QLk>fY-0RHJ(-iveW}$d5dtY?`ky$C@|++_@|d9-$(n60_5jx#_wHP@q{8ctvux34<l~aXkM0rPJ>5SvaYkvcgTDkDCwRo^E&t~W-9r<Ap|+P%9l8Ww*H3+Ob~5>gxAP#?J$5OL!yZlIx@q(Pt!_h=Q+PrnD!+|inb}j^qiuFz!FQE^PIf6Fnc*diGyktFNN2FX<(T!B83lEtpC%km4Uzr_nu#h=XTI$Liw$sWPD3H7eCF0D@H3_zVARBuZw6uYw&~=8jkUEQihr0arY;7;~$7T1<gk`V_g}I?(Pwb`V68}9MF5TyZ~gyPWO)@o;ezFU2FFs)s8|(sNveBzo3`JS<ei<>SIX>#M=;B#EdigS@S8WL-UN(=c6Wtd70_HoihY3NQL8rdkIhgV;E!jhmI+<79n7V8({-0mJjheOXiIAuQKcF0VypBYu<|gu6|uY)eq~<!|OE<87i##c!Q|+2&Xu}*0zvEStrmaZlB*%CQQ(@5v8Vg2nSs&PJBo$v2okidq=g%u2mAJsOirGQmn%(jSvsLJ>BKGf)I<-uSo|}#Te$<pTCm8ZIs0`Y#xGe^%l+Y#YvdmfD9Ggt5q!Y4PsBDx*DWw&$+nZRlLf<2d0sl^;tT9)LIw3XQEDDjY+#tbxB<*orgTg)g2iE_d9rx99qw7Lc77*V%6wM#TYC~X84-!?7gW@ZfVa+26nAY=JU>xecwTgb@-T#n`_7r@5T&a?ZZ!_??amb8<)0y#t2jF`fo|FS`D#@Tn>d<i`pRmUq2bXM4ShH(fE1silezdfG+eugXuZm)i-$d(gJkf&{VwYZT-8*d)of=4WYQe-OpW8X#-4H&eXI0;0D5G(+n`4N^J-dznf`x-+ZO$@g#Qy8k-<sN2}J8TX`=~%b5T4tTfDBEpM`(O#}V)<k<vLER+L>wV}(==j;YjM%dN-`-}V<-@0o>Z!hD&C+(yiSeV~W14WJvVZw1Ky~6s^ejv7M5p!b>R*~BzKwXeSjIe_T_YAN7LDVuM%Q9~kahZ8kU^#*-bMTY+&T|v9qf0P~>H-{3_NCIy1Cq0KUn@w=8%nvzmAjn-QnHhBQC@Qm2!QEGr-znSX6ETpNr8C-_IQzYjmXxu$m0Vvk0q%D$ycg-sV1_XZ77|fr=tP?%YQCYxYR$hlSq}L&_DvxN(!s3sJ9$i@{RSJ^(Vdxaja{?l5Y&*96l$?xf6w=<p7D+YADX%Z$(WPhe{y^<W90((SA0OgZB0D?2kv1HTM6EvJ?it9l;%g${$iH6{+I7(7T6mHc)|CM5GW%bBvG)XV8#`pkp0l!C=8RBj7n5wi^;!!^nPdsxz*G!gr4MU|~&^DPGYW=c*hW?3TG9^{qn&8k}Wb0!*;gu<RYt{-_-336EvY74HrZ-#l}$iF99_jj7K;IgPl^Vvo<nA92VLN0i_#BkX9$&JZ47iS50X9!rw(GK)wS6vc^X=PxR_TUaCgefFurkQ@&_K*{T5^`nCJ)C28-Cehxv8&9x6%l|<U+OAJ@!RJ_-*qd*_!ZozW#}Tx7X>Epwz#*|{3CI+;JR)Kzz%O_b+^_d*W(g(Fk(1-Fa?+A?po;mZBH^0u3MtBr$H&FK0rbKIO5vqYL@-H2>A=81J165X08?N90~ktPh;Q|m8ZmUplGqTBZ`QNvSW3_{6jvSdmJnjWOqZ7_rIb>N{BozgWl0UoGNK^B5@!YN1la_sSh7hakCQEyKJ=t&ljg(u9QmcGxYj`E;-D@_m!{cAwUkPty7XU-3)4NBXXT|-=&2b(H0pnDN`$^X*=35gtD8+Ix&INKP%xZC6MYXMtkM+rm5GN;O8uY5skW7`-=caJMQl=G-<4L^<z^Wf2`WgCxyw_Kp+v$A;#SWa^Y%LKj&U{^jaBQeI%YbfFhyrZR=lp(GoPyBDwdxRKXPUsOI_^g+<K>ZtegbV!192D2#Frsjc^s)^YcVS?Yy;|+LwDTKQUV^_CHYzUnS&$8<Bn=4-8g_^}$FP3U}cm<JL<$A&78tkz>*wE$W|zvLe{XNSH_;x@nmv{7Nh}&68;}QcA$BY$U8ceLCtY=a?pT2`vJp)g~r15`H0+Vc|q0u?y`g24yt4mpU?GL<YCAkX%dGNN9-{c=IqLO0d<Sgv2$+q9ufy%(V||BD$4NWI{x06`s~{t+E4~TWewgshPM5P(+f!bsZcRuAQV!q%>gy1VtpMxrl2W5|GD41q+Uf!%$Gco~zuh90`>R$dHbMwu9|eL6~t;k3FnJM5raUr&UDi&>@mIsN}PG3mhHKTU4|K8_fdZQK`m*MJ~J^%i9al@>>Ys=AuH#0|H230ui_g8~`K)U<^u<MuL<Q^gK^$_7XXwVO%syC37Nrz;YL9iOeQxo{ZFCf?5-dcp(!$JWyJTU{KmM4=v(yD{&IU!Lizd3Lfpl0~NW@B>;p%Mr1i~k#rayhv~Rz9T=F_FwaMakFO8`gK?OP%ZMnbXqbw2xr<Uz(NfB%X}VeM(wi+KMWnSU!D@n|QEZ3<dX*X4N~8od=%bOyWHvV+49FubvaSDAP0U^FrQ1}gmf4(>o{fgmPiiEzrIQzl^sL1uI;aAqW)}Fk=KgE4d>9w;Q(YE%=T6u@5Zi|jUaNY%cqQ9!-$dQSm7CgHho*h#uo$95hjv7CRetnv_*`o(!r_2AEI<!OM28L!uuYF0(Ih&$9ahasn-K_YE_m2Phon6((E)WlX)&?W0j+gD&O)ZE>{Js@LZ%#zWR!3iLg%(SG$KJuZ|Q=x&gHpe$XvE+oChVmK!XCu1gvS?TJJB|NKMEGCF#g;fx<<?5)4j&!P66pz_tMn4J92B2*?3BU^*g)!C){;F<>7Eii`*(tW9JtbX2(1TwGGZ5Dy_A6Ch9@9})~79wh1FBC$XrtxK3P?KEUC+Jh&dT~`ik^FUAXwHn8Tgl6Km#qfhd%_F&_Hjyr_rOc<9NRA5$rmd8US8b$?OBdA%92$;}YcdY2RJpD|8VEkmf*@0&r7M)^$TUeN62ki`kuRdD@KU0}W?|4kLZ7(i;i6GcA<3+}#ADaD=s<&z1AJ&7K3sEB0|BuPB7*_82OE_3ap!4l6R9P<Xd)A2XcQ7Iq6`^!(Oe85VMr*bXp#sS?mXP$jzG9j0Bjc&(p>^5EdxPM<UzhA@idmbE~Ru(ul9WC`M0>Zi-v{-9THq3XcrDbK=W7>CS{z<ILWvh1jjH<*j5h?GaY~Dffn99j{~(13K!=|2YL>n%YZUM)3RY|oW|lTAe5@WG>=o5lO(5E_)20;T(k)=?xNi#S!A$S&WbdTWU(?ROv6}UqJW61Wf~NMcMy?C$Yoed;?X1)c*!FKCpa!L8*L*)g@qCr6z-y}i$e^Ihy(`6Fu*{Jb<q&x7REKaxOEYNNP)s3X1KO0Rz*X}Y7in>?Ss;2FwUZ&FcC}>5`nmogP>HvC_r=3Ix2)*Nb_LPEVO0-7m*K*lNlL4W6EtJ3vKJ7sip&y5e<M7N&$(@_|Cr2?SAD^H6!f%4QDwQs9D(XU1q&*m1p*BE%x~wF}rQmM#c2?dWpJwp<B(+xkOlHwm+>ypT{W#au*~C<1(^Iv=9%?+zWppBtQ_WWt7s;5or|_6X`Gwny^3!gLxW8Lc$^~+GR2qNg+hCnYljUat4BAMN+B<f&dXAhze^-Sb`I^LgNmCIWBXmBYShuK*YdBpwNYi84hb)f}SPEUmo^kT6l$WXdb}iy&V}sT7{NjW{Hk#Cpyu^6cevwUV!oYOUt02K;}!`3Rgx_H@iei%+PDl;5cw-5>kh=?EoA&GzpRp2=w*qn(V)?B1u7}^Eq%}2bHbnb6D!pXjZfBhRa02wpUI#PJBs=RjXg(!!8jyS7lnhwVMH*pNFPYtD05q%f9Eobp7i}rNV`Z3RkgIAP#4$i0AcT)$6i?!nMLD_t??gU44ArCj8ht&K%q@K{w=vCU;^&X3`Cp8xA)d1_lO3S{7Mc43P4&dUjnWF?8kXY&@!|-klE5Gn@dyWk3lqSZHm6f`|eL7$)%0q@)qy;VjlDwNr6?aD+@2-FX%xG9ma_q=yX6I2!Kmffh(ElwkpC5ClpZ4}vrcBw1)4NMj|WF|m&XNF)P-p|uSg9%vuVB19uOpr9fW;vsR+$mWK?K)b-u(Tx-o4l-O60vM2FGAW%~ir_)TeP&dUxL~x9=HYQ^ZF{CZD-l1M>(Jqn@sa7x4S;;OXsm7@Dm9q~LR!%o^En^a|MziG8E4|k{a?o#m*#qYrud(^7N#?F&b161S09<5EnmKG)@S{{bW=4^_r2G8Cqqp3uKz2QCHE^XUe8vu#{bU6e5stSyWH&e)0M4twp?>HePM31UY@G|iO%%@8Gov`H~Q<YUbgnv8&~tQ6>~XT&D@#nIW?1^A}Z>yf4A<^eSOT%#Qe?f&Bfk|y}URVV_n+pb*X<|u6)gBMqTEN^?s^rr?%sw_A<8pnx6fdh=}>PpV_IMzqp-sF>R-S;lqWFNEF%p)n1MmxdfrSzKhE}8(YK!LXd*i6kw>70pl{4j!JO<FV0`awVp8m!~+x@8<`0%7B)~Umq`I4jZGM3E4WO*wa6up2@^ap$uyK*%6U}c&|FwZg_UNYO?cJVAi!{OfB^^$8Ze+>fTa>qA_@gTgGl6v777dVVvKPRG)O8*`fK$B1gbHhO{CP7xB9etC$04fXpyD>O%p%{LI9T_a^bJmTfZ;@1b8X14@o9glbDcv2Q>>8Qsy){CLVyA)f$epTI0yrr9M`|h$!`-N!q#yDpVLF`UwM3H9L|z(sAukWlHNjdC@$N5^42<0kjA*t0b5ClmR_rM5087BgB!8qg^y1*Dg8Vw3T6S92x7IIph>DWX0*(IZ<3AizYU^6HA3Jr7G=Zo(}nN*GIz-)`iNKYo}wb&2I@{e75mm(A1@mHU?C^wBM6cF_xLE3=`&W?r|@rLZM`L+JqSa@hvua{)#Vul+h%5Zsv+JQ%?RFbu*GCk!2O4ZY4VrAu=D(fD81BDh?Wm7)T&e9X*ARvBTAGg>l%^x{4i>dqnXGD#>A--^Inl5TS~}G!HYID5kGvifLZnGrCelM8%HnDp6ss%FDz0iAw$PCmxp`m%WH4BC~mDcB%~$WcPvjU~g~b>Yr`W_5BS8*>S&Jckzn0;_Uj%(5IEX%+3Bk*-AfN5~DBUWag+E&J+*h>FKN4->)|t=((AhwxO`DFq6XLZ9-<*J}`~gqe?}@2zL3H3c90ki@wUexX#JU>$*>3;7G<j`wyw{(HY8a-L;$wnQo+R#<h(`J$6)e;lX@JT~HU&QSe}cAPFQ;fX?=lb9<z}$d$$B=4-yVixMqE(lDG37!5C8#sr5gl*ov*4)I~kW9;vh!Pu%87|*|~il=EGH9gD1dPa-%`~2xBs6c?kfh2+h7D*)n#CdbG*u@GDP1;-4n3+j|tC3ogBDK>omGwKL+|^)tieHPip6Bz4ix3q$L<yN0PoeuXQ5+E7LmW2HqtUcX8If_TU2;2(2x0|VR4jO)DQL~ol<wzf_bGb4`|6)iP$(O%$w$mBpAj;gtX2xmjyz)4D_YB1n3;l#<to7w9ac(6BL2*ubxTbqv7A&QePn2fo^rhM_MSb;o9XrOR=D_121-myoU&p}rJ9+?d%T<{G+t9m768FCA|=BJ1?j#{pNu72?zt5A#<eR+KmANqyU)8=T8D8~FPBneI9d9tjg{8U49%3?LUkw1xtkMRo@-gk<+b9}aZ+m5Q70d5nv~lXsB%*jML=Onds_s$kw$6Jh}kOMTzq;#QeGJ$@m#hM6;jw81+`L1>JagIN4=A06t295Bds)xcw$-I&yrCvr}&E4L?cRDqV9<4Quv}^_B&zhJ&Gn9`br_i)kouLjxFW>)L(p>^_b>rFlWBJ_nSPQIUkK)d`MX*L+Dfgx3isJ<1%h7GD3`DX1~J6!*MWFm)KXB>xM~(kBm#wJchPm%eX|w1al{SYb2#Y^p{nZ+445?cjwG~1}F^}P*@;P7&O2DLS(T#fbigfB?5&(ga;28cz^+l11wMgi6pW}V88(7L1X|24kisC7%%|g01zYwXuv=cF_0jEKmvmZ4<ZOC5d#lAK!An9AgV+-3RIv0M1uzo984UbNE)yx2NX#FAR-9^2$D!*iLi{-GXKx+-F4p8+N#+xH%0rhR%Xrx@ekF1@f-P<y*DDQ?&J(D;**esJ-dBu%ZHXDGM*;7`zMCV$|6?DYzQ;7qRk7RS6t^*RnN(RL%a19#&{ggF+(Ol{i=7Ld@g6ct`jjG25mMFwY=_5Yj7kf?FHr87bg1s%^-YSqh0-;lzq;|<zO23LR`f4p17RPLM}!BZR8Wnge^`Qe-ry;-k#;17=bR`I)CJa!x*X(8WsXB4nC5*)v1}4eT=y4my+_XX7;BCAQ;{Q9aF~dY;a21Gz%3O)Iw1~Op6j&W^%E%s&#e9s>)TWTF3m8Db&3+Bg-TgU6sYgo<*i2q}?NN069cd^l)rZz_{29W^dM?SfQvSg?}rG-+*KS3GmZe%&?wxD|$a}1Q%c)OmqktCN0}lwZS?sITk($Y4U_8TZ;P;WwMlfkS&v~Yz5b9Zp?IRuN%h*k8=>;36RY==2lQkr+5lToebu2Rhfj&KDVppRq-hz<3`4IX6Tm5BF1D<nvxqExtDNbW0{3zEM(Eu^j*x;lZVrH$7aoOU7y9$JCFWSrV?u@PF$Q^`K(?R7b<9Evgra0ch4}aXP)?UcrM!wF~@Y~$F%6b7;9+aC8(Hu!=sL?3zQE#C2um4ei4uT-g|4iGR2IfD^s?u#~1~5CrF|Q=$F_=6vp^^A%8FrdpwpgEKnlK`#Sf!G>=KIw+<CJ_*m*pd`(}+#9XY2d(QWG!TEi7@d9*VGSNx}@szovZ!g<#SC-*mH)bg3vbtX|`kiCnFWn<HNlJ!Ja<j3QpD*mlV^BZ@3<|JdP=Evs3SfXi0UIr|7Ij?ZT)ghz(?lpa3HV#@BvgkZjS4C(s01c$M1TQ#<7y=pFMU-SDQ&4dV?AMP+2vMLUteBZ$?ga+j^@*#1UWtqDdLJIk*oVv)%~A|kBt?6u6xLvl*0xtwuQYHnQn%|Fe5cSmzJ|XF*)_JU9|}~d&5zDaFeyORy(BJ=2z`QN2G1kML|Y8wStP~jJQO8G9^QJC-d}tZC-29**6pjC>(I$Kq6`2zySjhASMTBfFh9?0Kx$(5g<elD7Yvr&y*>FqT+e|$XnS43>=VDJSoh=7{Ywomu@Ob^nR*&-3$G4?qhc6a$%oQz9;8ruTS`byXnXtcK`fmJ#kLzJSyHrj<m`7XtP=q4aP+y0d)@{Mel{zsrVjPtB3Cy@w{(u_fs3aV9XN=ObJSq_g^E5NyH7UUN{)v%Qmq~%sq@Ex^xNSa6ZT`E{?<5d^nuc5eyadjk6DObi_uxgym(+?C;`P$k;ZOEr}wwHbtbAr}Q%J=n_${`>|b<^7?x_aXsd>r{~yAmC^q_T2$|Bq{SFzDcJcyasW#taR6C6v>HOzyg)4N^SU_5&*$&!XFiKi@q4Pq|3gFfrC)x%i_NT9t>z?IZ<PGq5w2XS!Ks)A^Yl_Ea%t*fO;(nHq2oTIvpIdgM?4}ANCWu^R+=vv=V<&|jVP5$J5x5=R@TZQ>~98nnsjB$AjsJNSJY**<rV73oHQl%m1YFQ>OlyDuB&Gz?yp|y3O%Y!9#u|4_JIMyXm~bmDO*vNr;z)j6AVEbni6YhG-x<XVjLmEwBJbBN8kOi7d@5fN=-=pBc@p0fY1g^CxtTUR+bMwH*+?if5~%h<LSfE3rbvt9&Ik^;e}5|q<apCLt~=hSk_1p-y0qpsofg#*W>HGT6QqZ*b``Na*ViNin&_1!()L$I(BxeGv@uc4VIjVF>4J^1fQjwYqOc6sv^X@DS1O3J`@?>k@ebNiBKx8%-8Nm75SQ})TOYDv{&_59%duk(0rc6h?xF~CGg(T%@}l$1qpSRfh<0lTc4PR@#h$7Gv{LSq{UmuAACO7(Qy3iUU6f2^yk;j&n{)Te~g(pQ>iC4C^b-plz=8WWE@C@$G46MX;~?=N=)#T%US;Nt4B`uha>IOeCT}J)qel7e9qLK?mZk%&B<a$qxPhi?;U4iZGWdEJP;6w86S|wq3*>tl`U=@vQAX$8_nT8d`z9;Bs2BO?!=V|tE@#mYH~-+%ec%_DN;QZ%T;XIQ&)AFZLj7#85pjpE~iRf7Xz_{yXi4H^|Iw+V`j}xX$lN4e6@(a7)lt&u~At*0kr0*M7CL0s0aXn00ar6KmZsTl!*iqfjl0M<1nr}<l#xx%1`9OI5C`xkPMPW5`+v82!H?v000C45dbU%(C2Qt4#5ENYDKXf`OiKDDzLUVss=)*SxF<ZN%NebY@lUN%%#E|vtqWpr+Gpo+dOrUsL;49FK?rKP70cP@bNe<TC!!r3Y+_HLDP{4mOz_`&@fk5l;~^*f_??=m(FRnbr(40D{unsC@|s1u|Vkrz#6ZQp0g<T59p2zbZ3HYtXbz}%}}u6I_7=nikB~R`YZ18$0P}E=Y>;Qn`UNNxt~meY4i0hb$NbSYt{FiZ9P~<RAM1*MiLt~g(;(iL%7EKNy2q3g(|RrpV`l);B^lyhxqOWozZ`yvGWY{Vmnw$k{z!1OLtTc3`XF~Y{1o62k0O$oJe?eIH8y`yzskIE!ryskNxBefBnDk@F#+Eq^6<}Lc$a;SG=|^6yrW)ZFu<PnkD-H-Q?}LRogm{8jYQjXwd@DbUXpJK>ZMKX(m&OG%W@WLb@x6Qh|5nE#qUgl_6xakviEf((9#a{AT{Ts)5Y~IJtzing2NgrgCRgJK048Y8NRz3izy-l_8+@bmxjn*5~CH#-Sw%;dPpr@LZ)EcPKJJp`U=-%;x}m@1(hyPto|VzL3(4=%;2dc;*aalr^Enpz4XA4qji9$ne3(r<J|1gWEv=4tS+>klzr~uR=DWk0Dr{(}BHuT%3BeiV|0zGRfwED{s@n7i++zh*_-JwLEf#s9nkj9Iy$gNtWVH-&^XSe{)Jg_NF?@>;(ceYKbvI!;`K%NUaFE+U-6xXzmss5XbHBfgn}=OIVSfS9)SoETJA~$tW7u`*L`LEeXy}h%Oua(hrWr<2!44D0H!FEAHq<5}uoifrkiX{<TNqA0czPKu*^H6oswU-aBMBf-wRzbMoS<6|!PJQcjy5LxOAf+BS<XBa9rfKwYh=R8Cn2n7NO?JM0tzcr#09Az)drbRx)*Hb8IZ3FR{r;3xE775ooFhZ^qMA;ZB?G8OH8EE`8A?_V0(Vuj^=6S9MwN7cVU(Mmzwe%z1N<jduJF9^NiZ|fl7-b*^luo<b?Omk68MsiGhtr4(m3cfo`lcFCGX%bVxm4HkdeYeI%U9(I-IV8k<hon0VC@i-`NeftxBgwidc|Faae<M8t>aS4#FJtI~oStsQBI(^$YJp^~&jE7qA!c4OBZrX%NWGlf25ezGJY2)AzwEmFcV^`Lnt+mJmj(Mds6Tza4T~+`Af&GA(^|wIzI_&fg$qQWBV>_qV1}%jnwk5?uleK{@d8E4aoe=Pjg-`5{ohr_NCahGU7iUkh_fKm3^LSVa|@-iDB7=)mfNlcw3jPr%iN+|rO;26;|!EWZ~|z2GMHAdz5PnLFBlZ*OA*2tUcu>h3|%y%VY_Zj$;dne*8rLOGQt1&1SO0GX-c>wD@KcQgWUYxkjNSnD>}HdHc0`**>DQ1)X{Cy{{W2k$%xR~1nAo9G+|!b_m)KwF3zQw1J2&7nsll4iX9V&?Z4Ja@1IvrO$T2c*aOs1hdc<-yeSHgN*L`WEun(QDp_CSZKCHg6BbRni6O|*W7L2&55;C63kuOzJ{vJ`tCQdt%NSmRYz@tN^?P!@EnPjDkhHxDarVz(Zp*d(fLiITD~!dCJUwE0`ket2nvX$Y9+;R8qM$|$T{k~a-U6!pvp<P<(asr@yM~IG_?OTdpvI1JgD_O=IN(6y$0nhw2WvyEiiC3Wca|d+RUrNwEsAw<#)(OpV6RrXur$g6t5O(nQ4<6Z4F2?Z9yQ`zyyP8*c!gM9H=7(DJ@(<cV>5z=y3ceCD;g>x-#JheEJhP*HaygoHB<gP7Dedu0MH9SFM@Kbi7KdCGe2k|IS)R9MO5Bx4y#q0jfbLc*3B|KMMhdqXh1(I@B~nkx`uE40ax{+l~P+V9NDt=;{SnZ!9*nYorI{~ElVUu!}ypZ;M@dCA%5ezfIk#xZ7{O4wz(op&}-Vko_Bj_n{p*O2q%RwBPXr=xxU7{8=lePT@K1V&*!D>t<`c}{rxmH(-Y$IzE;l~z`*p+G^iAOuGwNrbJdt6_F?`hG(!_k@D1!>1!U)|3(9X$SCNMy#t9~BF7>?&qjfDJKVUU7j4GN}o3LmmHS8Z0Zygk3LDXIPC#o-yzLqu+Lq|j0Fz^Ns=&3Uh{TMhGILda-0bv?Gg%#sMR6Yd{h$^&ypw@g1`@$=IZO2xcGI9xR(tZzyMKr=mxeHZhk=Dyb?V_#p9Pd``MpAlk8#Bl0Uhz&m{<<Jk!wzaxaJDWdDPVgLVVAn~!-+M*a4|(Nul|Inv4qLUYHl~&-G@)1t<6gBFXRl}RZtk1E>m(3i@sM(Ngx3dgh-sOC=zhz>S!_pVDx{{FhI4^4-hb%^MP`{UslV4Vi_S_)QY?`;RD6&S`aodkU1x{dI^5iJiUIc+}d`N-j0*$Nco<YPic<1-Lhj_&7llyT~H!;BAv9JZY35V<SXQ0riM~+p*q*Eu3F2&(%bY>HqBe)`exVe#r;_ZI4zu8hl0kQ?xv@8P4=`Tfh9QX0K80{ESb;KfI71w%~p^WgUDajub?oTHKEfV(#y>r_6@&=&l+_JOSL;qd$Q{%XX;{CKNbrP>Ia$gkq!;6*2Oj3<@OLd@89Kg!^;5>e3;#XdeCWeXel)Svx<|_8iO9>JTn5@gU(lE9KAd$(Fpi3tfL5R%C8*}yb#h3GnZ>l8>c&%#OpLW&7UI5?sYZnr+}>1EY(k$nrrz`X4T|rD3}hLQozMwVVrfyo=^vh&MYW#0DSmx?|7tZyHVZB*X6|0ki_?nE|)5#Ylqmm!MoIy2*<()e@EkGg=gGitYADsIyp`OQk1to=vhITzAp;HHiNmE>+_5JT?QnmvRZh9X{vWhaw&AzPaOUB{jB=0u)CD~OG`DJX1OP&>>@c~w;VYxI?gz-P?*9LWTnb-10~^B_FkAUhy@OQFNbwI2%?~9EC7SD;21^!Y86?9pb@$)H`4i!{KPZXN1PbaM8K8>v}Ix)k0+K@A7BzE(%P322Q>?9(Cm#1VU#_=L7F$XvrV-11W4OxE|yKz=}*#F)zbCDZ9q-(NN<d-H~wND0gs&H>;*lc>T`m5AXuRf8JulW5)O0+)@?Y>akN&`(27J`sP=Lca2Japl@Y%O1jKJNF%a!S+%WP|XfkjaqcJW5#_h6cf@(k+YC<$~P<%(Y4zcMLv5_cy_gUFHU@)a;%cO>Cb?o_izSD_GyMaBI&le&wKx?~jd*h5BFv_i1=9Hf+#G$gWtrK7Y-OwJDO=G%3&W;L7YtBE{l4~W(0jkXDVLO3j^}?+nKmKq4?ryqD2I80-xE?C4W|<M)?W;uZ>ylr6(zz0>sMj$=smfr#tZ!&N=tp3#hBf3eGF8HX$X+qOwtv=`CiBP3<FSBeSP$BUJ-LYLSHc9l63*r0?n5yMxLp?w&a2>fCtf0)vF<aHd`xa)$bGw*27IvkPt|-I&F{+63TpOidVW2`Ifq4~p4Ay8hPDBc@;CsOrkVRtg2FPkORope;<X&pQVeyod10Q0M}1|6d<9_#EinE?IwX@kb$7?N>LKbZnxnO$br3$l%2d<9Ru)WbwcR^`(|u~;bfaR(cMLxSoLM12$>`=H5Ln*0DP14*_4Tr7=H;|jc^tg>mYtZ$qW8nakrn_C1HO2(vq9AW?VBSCK#Umx(dQ#0GjX~Vv8)3+pN>GM3#XaUbv_p`UCDc574a4L6+@-$z*MwtXRXA1MkI!s1e(YegN<VaSoR}&{=L8$OyP$_t?j4{Y?)KST&K*oARWBM-e<DU_$@F}tr>TuBf{67TWi(v=TP<8K@j7{fMFnokwBn5q=hIB>?kThGY|w8q(K%@e?KTmY^s{RW~>LH$~REu)bYm}hWj2s|9k1Y&v15tWmv?U+9-byjBEKTLH8KGfmBeZRjM`iV|Cu7f-+y{oTFmk3!xFreNBJ2iGMebys6NJ4_ehYTVRQKN^ZKoBxIGVZI=&OO9mc#H!!qp#J&EpOzpmor*!n_I<Syl8$e!}+aVNSyr(~Q0YKmpB7sD6ekT=evS7H`CG0_BeDX7V*S&@tHBId~hE!dMhqF5K3P|vqQ*ytd%<ng?e(g#Uu{4!vvVs{;(4bA<S-Bmg!ET*tQ++NJU87J3#rWtQKd(Y1dDWTel9bw!HW&lea=dmee758jI{c)Mpm*Xjdxwe`44kGL;-5y4Tj^(_H5xmVK>75X<+QB4@y+fFZQk8m+D(9VQ~vL?d2Y*BZk2={vi}{w(aj7s<xJ@7X#r@5Xq+)QvH_D`kcxv8u2BYe#>OxmW0rsWO4OtQLnKaBG!zS)RFirVp44Kdz-s?FGzPJssXZ|}pSkUxykd_1ke02>4@-0&wOET!^XsBp*;${x$CRo@bkLrH;xMtZnfTc6qsVFUR^!xcO#3}kJivq5ZJg$*{s7&irWXFnIlZtnB7TwCbg!|xQ!Uk&Oa9JeogTyeUfPc8X!smSRqm?Qe9R}X!<jsOrGSXx(k5Vg*zfqIwBC|1-OcbHAPc`QY{!0P4jQ(H%l*DyMPy3uD{q(q>GRBZ`XLQk3JFa*C_kIiLCIZ+sS4snaEf2xFUDNwSRbW5Pw{-OI_DTL_5Sz+nwg;QEY#GGCFtyB)zH;e*=?0{Q^R?Js<lSr;&&2tA)V|<FRz=ODmkP7Y0IuUk*5k<wh(=>uT>!H@nimGQ_q8|M8w#sb(+nRN_UMKCKH#lTWYBfb2g^I&35YM4J@QeqX?;r<X^_fimS07;|&lMnw<IEycd+yZdb@9H+#}qwv1}~<)ot<*(&r>x`Arx=2lP7ouQt)t$R8})kvODH+yC|7ToqApp-Z6vn#-vMzNClMBa$$xO9HQX#_dkP&`fx_8*%hb3f7z>+_o*#mrT3v}F56ZKBU1C_q`@VKzs@zrQ)e2JRz@-yOW!UyQ+ll0mTN;J`A+Wr)&wHzr0km^n}*2q7B_=hEg33Ir;~|576=3IPDQUc;`Qaw*NrPw!4)t*AvfEGcPQpo}zqy$hSWY7wJL+pCmNnMiXsX}tPa%Esdk2Ah`<mvXz3F#RW5;&sMyZ7g*{lEZX`jP){6Cpr};h}px3j45@nXlRAZdva74@lw{ncpqEKlXokdF0!TWrUOV{TC|hA`IPGQfn$0=xEAMW;tQ6}(gh9We+v6;X~Qo{K9-E(C;=5gx=Qg7qYJR7Om5QbA2ASIC+MgICLcta2I6XQ^q;byZCQ7(+GZuYn3`Wf+h;Q7>-zzAl<Jb5P9%+P(9a&WiXjg`k75?OWvPMo>-ZgmI(|t8@WUY=JoV+Zwr=i6QTwDyVi3IFSB>7ZQKVR4LU)KU0#1=lo1odX_$0Kn)KE^2X?oepJ;$%}?vA?jqAA~f_7Z5pM6#k~{;k~5H~g&d1E?4zg^BO`Lq4H5g?#iUgyqd}y-ye77bLR!cJ1WjYP!vW!~!P~Lqmvl8?8FH+%zVYg}F<GdTN4RikUB5p+JF6%)I_}Mlo86-Rg4PU^(Y;Sx))6XssnWWT#~bY;iz6($`xj(vjBhp;S9iz!_(0_UFPzNn@Zlki~=09}6Nunm@>yUltJlt8$Mt`5buwa6bh5A{cGqK}#g8d^()><WJ$-zKUBtp1|i)9bJYSC3OFkrJww9r=X?}{4)w}U#>47NLEd-+r|Dr%z$;853Y<5(P^?39u;>U5Ug|L<bh)>U*ZI0cr|A`;g+05@sY;HNIV+A%ru(9KYE7|<<pD@AwqD$C7FVA!ZcnQ!Wgv=3%(RAsAR9gmB{B#E;$&i<Oq}HTp@H}4Dudol*ODsLVkhaj-8^Wwd+SA96}drkKB&F2UE{U19gY<+X6`(S-(7L5>D9>$zsF3&+Ty{b*dMMqt(qXF2jIew6q!K!n6t$wgf0HFqky8<cYS_3+VR@Ei9xb!KVLbgom3JikXMx*Fzyd>h)QtS3&&!FZWZchKC~3PlhmB!wulL62$Ex%ehka#=p%Hpy`|c1*Uu>*n8_Xu)+H``=p=tVeC`z_~e#_l{LO=LEU|(Fi9teMFfOzNn;US;aKmr-h!nJ1@0n<2Gk){7EeUAS5B<Ymi3Sx7?Ck+GVGK>Afy8TxcYbQu7kPsIs(R0R6R*Zu0bq-4qg=Vt#`@l)b&k7EMkjI<*xtPyBW|A(z;qIbWvOQKR;xYXB0r1bsOD%xQf9DkMrvD|0+w-bg$yzIkv_MbmfLu9Ly)D`(hc;ivtenC|i*-a+{<x(<$^*xG4t>Nl7fn=IaSNnc=7r{+d3XSzKj%i6s-d!iN~mGYXyME?%A&Mo+4sWr7tXEMyuR^FP8l0LPF?!BQPNqLS<Ek6QmmY`FBElE>%v0+Jr-(81y5RA^{z{>|;q?i;vqn_9&@sj)9av4(&%@ML@ABA$^ZB@M8|LEr~SQG0gC1c(HeqTHB5t}MG%V}8$8pj%FaQ9HwAKE;s4*G6lzJq9iZTNu2QU9{(@;v8x8dR(aq^N5DO)E?*q32q#EG*1^odC|Ao`9G?9nE8KAthp}^5zbPr7^AAQs}{~x2hFhgs7^llCa(PK>P@sczr$&<g3h6PQp{KJ%?GgEf`Q2!YmlBLVN&M)TC+QXyOR^r7pu)OB2X{7`kvN}1Xwl6%@ak5|Ma{bqpHaom_t^2^5;s1x3MLbyDR)r9>>9<>Kvlce##WtCQ<Me>B3!u&aBh;V%lGy_dEpwP`SesK!(6cR!+e24ck!QCqjlTFg=Vd2Q5%-_1A&rND_!`#cK0=F!A+U%vtJ*1aDtnJSV2dWmW|&FQ@iXyy9lFSZNg(@;1>xlCA@9G75T4et*btW+-3aU17H`RdUI$)u$xo1p%$iRnkiyg}h#(6zD@N7#SS&nr#^=ls|_9+EkKC480VZoyy0$&~wYk3sa>=2P1h;VNTJc2xvU;FdYV@TC|AKN3vSy!gmH-Qo0{TlQY`K1`^=HD|UA!^9pb?t4s}0-_uQnwDvOW{~m2AwoRQ!f#J=~mU&51s)mIJ`uSTS`2$B<sz1|~S#V-hqexNBbS;w+9o}=PC5YR|^WM}6W%kjcAD;+Y15TxHPW4EiZ(mXJ5AR1xKs@s6#(J})%%B2mJa^fsR*8priE=}Uzq!I6>emfI_72Au#gmxj2b8g0Gw0$lhJ)hKEhHbh9mGUd0-t5NC$VY<C{JLfn&%Aa-=^za=oOsgl-(~UZ~zR*ow~5pMU3<V?TlnC&>s}&<1*uY!s^&R?xGhp%z+T9cu3g=#_)w(*llP4t!k}vqmtDl995D3(JtZx&<|&Cc3X%fJ-9E?EJD2Rm)hDBc^wVeJ)Th;GO`SWD1GXK79&P3yx=}Ia!x~?N@Zz83`)qwzd!e7o!02_@aJMC6zJ9m;U9wJVmi{=WdPue`D*A46SNb93})FWyeN}ZB0mAMy$vP1M`50E{kz@v@3~^*HE_g+q%xb+!n#8L3BaDM-cJ*!@T|krGC68h?e7hQ91_g%JuEWsf}gTopBHAmjFc8X?x?>>^!^(syR79~sY5S*|9y?7ZK6`{v^JU|$C)QsGFRE4_Up>~SbQ^m2!`K)LF8P0Uz!h4R@mk9ht}digY;YRH&}1)A>4|Z5ZCfEGXqg)wfIX|lt?xaQ_?_SdrcC$%*K0iATp$pB5~a)4s9In_UY{}R7yRwvLZkiI=hoI>6l(e<uJs?fvSAI12;z81v99+V$nNabd|Qg$$7i>CyJPtC8`G}YU5o27>BzPGn6?f>Y6-2U{;pA#9KpoAXpYHofT<U=<nl9@r|^2myi&&Nfh6@^KRNP1b?0*N5G&-R1@G_bv3+D!%tsed%j~rc3OIySihY5HZH<0c#g9FP!-lA*Qro!N*T3HFfmd#AYr%t`(vrjbll1^q?vrO6sQ|hg^|XqU{iXE>RU@*p#)%>0fxL@n<QDey9WkEXJQuKfRXc^3#MA!zzQ>s?>m<<o~?b4d>Ux@VZY~zi3Jgt@@By%q7lG$9&G~M&*iH=*W$=7GJ6|cPTU~hz$sUo1eJiQJENPB%%gY-r2ZvVXYs3&!bV$|zu%`|MwV#rtfyS8-Q^jh1InSVyf(kM^H^YAmnLtrmb3n(Fj8oE=r<|J8(DJbe$E!N$A^?LTMkfqj7h@3m=^Yiy1@;#wT;<wsZ69LLPqS)79S#H4R$5R+$qH|PqWlFE6=q*uO}44N8<dlNdV3>2Z83irAR><SG~88q%Snhv44swUo%_7(*pn1XMj=9BdYF#?x0z98Cyy+E&zmU-y=h|S`oXdytgvp_WFTvzyOSLA@@6Kp}GGDHl6bG0lWc@K<MHA;O*GqV~Rwv;&_5;KUkZX1rmQhXb*8*D3Tw1z6?`Ca8JD(0KeEZV#`>``4;n4oc>0AAATG;EN1DZBu<P(D5X<w4_n&T!z2vabm(kF>j(G1?3o<ttW+{6(Y`1HZp-;<ajzrkrH$8zs5^|#VA#C=lAr?q1H#yc)z)is{);N|ING{n)IZCq_(5Lt1~~`uFWpNdH9WnfD-OC8)ytUZWUrm~hfxy1a^Wf7!|K#0%%aLY!bfdjnBh}$PBhm<@Bu9#Dd0cByTN!U?C6HMy-x++*rlZS>u<722$k;3iK`$Ej^=qXj1t$rZ5qY=5XQkCHVn-$YDj)k)WuDUdB;;^v~ez@N>k(*0fH=5l)#NC5k)Va8F3zG^+_H09T7~ot6zx#wh$P^Vtw}1`Ri_AQ79P`if=g8-7%z$Y?5jD6l|HZHJg28#iBb|<yw;|@t$1eg?rA@ORU!HYilC+h(2G#xR;q5|J-*WCt&A2?4{;Tq1;Use&Amgcv*5g@pdk{OwZ?>F{O)wFi(Hq9@q6<J`XdO06UgJ7>EN4(k>-r6%K%)`%rDF^8F0gLv8LO%63nl?xGsU8$Q$!rkG?%n@P1eDW8NKJ=u~F;?3Loy{a-Zk9UNJASU?artGoVwqHO$(szsCL?JapCcx~1M`P-F)t=R&ax+97Rpt|_N5-CY{NE7X{G%fKM0*7qG94-Cz02Qj=FKaTt(j^kWBb5|vK_(N5zYWbQQDB31I;?rS&N|^j*0s-7a-XU?Kvl6cxx6U04cNfU2n-s&Cm9diB=uieBd6}Wc9F2ZiCi<BuH}oAB%i-uY<+@B*I;?k5ft>^`Ff6Yg@?E)=rip+xN_Xal(tbSY636AF%3T0d~^H1<k=uoKZj<w}nY95`advQ9h|gpc8h>I|5Eu@8t4oF^Wsa=<$!ujwEuSjvxo~$NV9i0%&XA8ju=m|D$o3tV+G)1bSppo4=R7B6Plh0hT23W_1rzbpu*+1CjQFEr}IgZEC^7^ej(tak1$9xehwYrAEWA<;9tX@z^)R=1kvvw?pa^pAhF#@slg-hkJ~UvMWv@L`C>R=qUZKgADT=LjW(ep2(_9sxZ~OWSLmR;M5I;u{by02AY)D0z)+_zvwag#42=%ETM3%dNvI%z82lL<OWC;ZT-WMTn54XEe^Dw+7AWJ(hinR>R->{tVAPursdMKwWt&!E}-1w?R{8=jv%b->y67>L&D8dyFMN37mQjGXQ+XVnN+$rjh_v4rvMm9b43e|KCoesy`(S4s|RdwvdF+sna=B(IhE@-EF?2N2O(Cfk3Cz~`G`sT6Y9CyifkN_Lg*N12p_rCA<TR2C#hxLv1X6zOAZ6!MrvqilLA0~n^?^4Su5_Og0D?>aOV(M6WVMFsooL*;G{kj-*kQh;N`8=UB#5QFH|J*;!=K|4Rh;45e%pp02hRadxbz^*=v$PMUjZSmBdtQcLz3XXm?I3m1p$v7Vv{=hidTxc!_!BKBB@9Ecf2u)?~m0s6&)jmOTc<<URc-3p69ni9vxHmTK?9#8iR8sLJDCQzK&fb-w_C3r_&Ubym@We_krb&AEk!gT=Os+IG!3CS}--wW~*Yl%}iBLoL0-sZQ#SU(kF!B%Vp$#|by!<+BWWpy6$V>dReQR$CveZ%lAKJs^xr<i3~yz*Rv3K(Rlb#AZp8AZbNbSUyLpJhxa-_!Ae*EgVvWy&)G{^_<Td5>o3A2hG(DSlY?d77G7{UibK1{TIovAGF%}V<lN`AX+L}gs&exhibBjNl$bQ7qh2{vix2H)LAk8_&;gTF74na5+RJ*y>Dn7v0F$@;fhL?S}&jMdx#utBAIyQ{JjA!JXbM{vt^AHX^W&w3we1ilM~YSjjoVjkf$OhH!P(mrD%b){+9e_c%_IN%9AQ>*;e%MCn1(P%w=%?C7eLmKN-GgTm&(85=f)NYcc|%@#it>lZDigk*e)-<~F;rZN}X)^nVQeuzuZX#>)t7bUi(%M2>fvkLDB#=t6w@NIV8Nogkom73H3n8;Fj)<i$w2(h?SCRhQHgFhCK350hC@4RDYh^0AdOy@}tSL*ghY=^Q!W^nKarr-J%`9XTPig)&Mp)(1j`cUX!D17AEa3@sLbyWRhLfPbO@sT2d2=aVb|UBcjtdA~o#!YLE}IF}y>$)2aa->8ITFvPI`F_7m0kE@~YIi4w-zh!MQYz<hfq9#PH3RvhL8ncmKX_lD7#M(82attJ3%sS*S_*+3q45IJnLB$+-+!N@>#-;kAIAgm<QAFfCK*NW(;snww9nE8+G_f#Q2(V^H*Gwvq$E<(5QL3fswzWr1wG05{xhw$v66G7Mz|7ON>b;jMgdp0fRO}DB3ibUp+jc%KI#Rs@a~j>)hi(70XwoLR8jrM*r3D?oJAP$gYehYVE4iSyV0A{um?!V}h#6Bfe0&=#-&?dsY!j#P7EM0$v?Y+ZD=UUKde&xXDmJOEe<Y>eL!ERsCY`zmc48G1op9el>ri4!C0}Q5IV)EA^3=;b&%?Ul-cdKje8gO5WOy_~+Son1U+fMLmxh{TAOqM6{gsRO>CzVG+I3pV^s~Z1=g*`<I)3{Vy^AHs69ER4mzutlyW^zC>g~A4_slha+g+74Wi%#=olD%HosMXJ?HW8^ri6|Yu$AuDa!z5GO4~qLBr#rmS@&nP^^~LnKI%8R4tQYItmHL^CdX3&IW#-6aKd?96ij76hT8)qY7eVDq9%gC0{P%-R|E<(!R70v<XWlQBprM{-29$epn19sf`C#12Zvb{mK-C@nlE&uH$mu%3H9G+sH8+tmrE6C*2ov_+*%^lB*c}3d7S+gc_76@Vp`lYXZ3s7LV6q64}&vwtGgOXyERr-(GTqEkcK~98frc8B+Ct`3JibWr+`&DmK#_&4W(pvH(jd3_8CBtcB*g)lB!9QR~1s$uXw`}5w4arxiYE<E(uI^3MNt4i>2nP*s~DqSB%5`cUVKimRlTdG1A0JnT4FdJ3EQl$&yy6kb$}}UG<$UeZ|i<i!U7#hj^)93IHF>Qa6yBQdp`bXw$E7A&&DEdV$2ry!#LuK(uQ@2XaNW12cj)QhqswE6^23)MMGju?QzYDNcB110AXbYN4ySyjJUDOA_b2PzTW1fGc{hhOVXyNNopeocJv5+~vEd2UKU&Y-1UnEsfpS-WefL8n)ERHkNTV+Y6%#ENudz+@^6Ln;VzN=$Ndm*Mikm&<G~U%PYO@Y`i;ZU_JH#NEXqzB-p)C#eh9{e;0G;?|Bv3Kns6Sy01`90P~reS{CixIyO4+3s1^FHn|yD3`gJSCFhz@;IL~TCS-+)9#wI;xnEq4bedf=Q!t@}gHbWbx-lzR!c>D2s+$9BaH-NTzAg}6xNW%MG7>BUl5K=v08K}%!R<g{Ot)acxe3i{nC_t7*Yu)1Hl#PAldvV8yiCokGDQ75+hBT5{9rdlau!JY|G?euG~1nO8j|D{6vRaxVJW-tEbqYT95SdNf`pM9G^<Ss8R3H1q0JYiPUlvb#;0&)E!}>MBXY|vFh?J7QcXDgm3k&mHJV@W*`8n5%sZ5OW3YQGp9~%k523v0gG)V)cHKvf8(D*RB-e?!68)^0|B7oc7Laqx2|3GDR1I-_j|t%|L51OXz*qoas-z1A*gh;a?i2_+J`HM~_MH!f%q8ray9&r4z#||=z`Cw!JRD*??ioZhXB)Uj{HNJel;qIVS6;AP-m^jXN5ZE-eJ`=A02^ZT^iZH=ftxtbtb^7%Bw2%~xnS*8TzSaU&kgjY;kiV3l{`+t*vAA?oNp4FM=@Qs+Xiv)?q-{dU8ESq%$ny_8K5!a%jy;H^&TT2XYmY?ovpZZx;gqU(Fw9E>>|tuVsbu|pAa2EL1lBQ1|#VVL<UMEjtvN8V9UDHB3`q#n)&x{>O7DzP*`Cp;`j-@<ryJyfRCv<#m$j+q%nybONgr=37z8Ti|t&Wa2F(!KQ93JP~v|jx#Z1aKuWh|7dJ*Fd&?U>fSi?Cb$(6PvPuJH(GJ5h5{M?yOkxjnV>$Mt@A?$*W#Qw}O00a^eV-G%#r?^%9$l>kxK#Mul_tEbb4@Y^g6f7hrjj=Vc=YtzG(*oJM=d0mJ1`+8-R1ie0<oYfeI0e?UX;x_AF;)$dK`<3)=N^HljdUTi)B@<(pQXAa#(pMD0>Qp1N2x*Ya}}86!<t~;{}r`Le_S=3YqcI18uhJ(T)+I-i{e}0RvD7x%Cf!0kCzw@e((;@!fXI=??GpW4Z3b&96r0?*)VMnrp3(6<rfC#441_EE#Qlg2B{MmJ!-1B#X9L1l1~Sq5$G~k#Yn7Nj|!>ozzFGf?<sEPGNx8oE!=MqCMN1aXCsf`5p4Zy!aKp^D$13o8+^KgH$iLNreJ@d>b`_IY`|Vzgm3UlcyC&R%y8^OJrB+JT6;$lGh42I_&-XQGc7A1emprzs9DiH`E#8HoNS0UFbse1c8PrCP8t;O+)MPjBp^cp>fh)*bbvAuR#y%`JsU6=8mGkgiE#I#2Y%OIj1ybGmaHo71M->$g`2u5VExMb|zE(C*XnS2RO(QhEEVitF)r|)f)?afh+=2muqJ3%qpLi!9|vetP_i-5fUU>iCE0NJ&^e3in(ykHk7gRPb1%yLwC*m%5pL&YF-E!RmoGwt5b60u`%B2MRg=^9t<_)U2klF>;hr~@uJ44D;<l|_myu|uOj!tXL3(~AJ31<IGiyBuyRrc*u>bdf#DD&WQ7e2D2R@=49gK7TUK~$@W1!S4`jrg8p+o~j&R~5(CphurnDK9n50rBSFemQY0ZRaz26V~+xrLsc=I*d*0G~WZG)`mdi@??R1ag@Wkz+TWS6#|%`~hMwf!GtICp2)a<41%#>vKJy79MsgN$XrQch8=xwe`ELX^u~tWd$UYf|r@ivmls6!>1pu#5zGV55_qN3%xN58FK!?2{m6dw>RLs<rjQZBWP95wiq|MZbPlI$xVkCU6e0T%ph3U%;OCf>IhT<BS*?qIpA`Y_S${Vj44ij)ax}ADh4_w?Je4g<*5`AG&{U!3x+)mNudpZ?FM~Pk+k<$A4I3&83bfxfPr>BB*qOl=W>hW_6J+X@}`7s09@VYqbd-(oIDxDKzRF06Y-SJq@qXaMjJ&pk3~>{52(1@F12$>VSWpHbR<pf0dE~mJSY1Vb-Szh~=J2rQZks4zjz)gLm$3Q2UQWF>lhPgcxpdax_GEBb_uAqTMcaO<;%{2#hDxvBK#Hy<|z$6^kDvGAgjwl=$AAq}ahqgl%H}Y9!TLNb!X~R-?cmYM31GgS?_l2)8U;T|rpjLetQ_!ksC?z>pAlk(vkEH0vEd9uO}A*I~WAU`cCH9>qrG);-T0_Et|PkET0F8(oolQrYv3LK*HBNW5R(zJ$G2L~+-7?awY)U0m`=K#`y|3H2Jx#L+#IKAyTrL`!CIMq1e8%I~V(Ib*D5sI-0zc0TH9<tG%H@DQGn)w$ddmTa2^gi+p-``&QYTBo0I*Q$WCUn@Yfs&>Mu5^_#akE<emc3_Wz$`y5b)ypBw+>Rv%8DzZm0es6pfbRYPeKVF$YDVt|I6wtATn4NdE;<1<yTG(E-Rn2bo0jG&>A-={wUa=V=dGtn(4AiaoB#6O3o#~qMIof0sC@PYq!NDaa*(?%cuV;0aGQmv1MPXz;I<?K2OF0Zi+sz31Hki^U*#jvIt4$9%OC(8#x5Le#@kzQ`)8n`Tt}Q%zFGd}%$A-KeaoUC=~WPjdK;G(ehl-8XVOmLGv@bbN0p<6@VTeL+~nS?mtkE=W&r#TG7l)7`Ba>MxCt9eRFYwdy}`6#$ifA<+;|SQx?tFR%$zixRU3{_Ur25N_hX*a_PJ@@CXdK_U*Di9fMGQ}97qPzThi?H$FuP;VW1$Bvv=&Vx2la;`-#)>GLYv<04@}i5gv~~mW#*3jwO*Z9%oIBoT=ki$lBG^WY#*TE@UMO^DaU1u%jvSOJn)^E6;9VDuh4#bDq5(u=RQUVX>)*Wkf{FdzTRcnZDc74UAV{!V_jFPw#6=GhkUTbltFLPQh_qDFnJoAln*k6-BYIhG!hfbLLQFD&-jqxun?UG9GRgZ9@S+0@@4<nll1Wm80)mH8sjvbdnp4MuGOT*=^Ns+QwF)S$8K1OKP;$=53NCM#zbaFC=1|B9w9V<Ty(4Gft?aJqH87y9j5Y;lm2VhCNrj+@wU)*i=aBNawMtbkVETAmb`m{Id2y#6I2z&qlQzmB)!xXkCFue8luv!P<9_(E*xTV1S9owcQoPy^Nr+%0@|XBXYsUEy#RGecl@}n6s*mh3j`_GxPU1%=kjPJAvT$52cWD?ZwW3|A(AC-><RFdg&5T=y{_a>^TlRuwSYeLij|ppv~-0T4>2S7-LbR)B}RW99a*Xk@FdYeHaele6}1<f&4>9zQ7q2Mgm>SULNS?92v%iR2XG^$<STSH5OI9Mo-mrWq<|mUEoonLcbSSGYj`2EV-1BdsCtkD<{-kRAZ7;&>gZNU&Ep8Z{0UxSyTr|d#Nn!(qfZ9ZxHDA_WTAsZX~HCdiHHB=}Ri;d_Rdq65-Ob!hifQ@q!lCzm^{=90v5R?*Pw8o__^k5cm0b0y)ovzCb)YG>`pt*bvV<aL|$v;arVYZzYr;yi1^Iw22*{$}b#+3!@0YCU+#FNMY_b5S*ozAZIi*09&gCM0S=>CK-W@3qo%UWS#d1;<cQ8C^4~T)1&(6s6{Hn9gXN(R+-72!pZguVtC|e2tycLExVzYbBJ};DCzGpLCG5R?F}5Y!%DLV4?`N14<s&nm;v_$i~svmY~-u=2dl`cd+RvOWuuVcey8#_8Uv+lK@=g@2%y=svwoQ3YUdi1L@fuf4&lj-(oN{XrcPG-#)|ZI0s$}q(;u)4*IOG>?~n|{Efr#lgsZejKD@)`1kTNc9(i6@(a2ts7Su*!Z;uK6G=JZ>l2R|uzxmr|%xJ9B>ZT?+Bw+1p<ZZO$_^i0|TfT7GJv+$c1D2w2Q)N4&+JBcA?i)k3U$p2#w45J^_;$JikO|DI440&f+i)+W1M}W6PEwwbskgQSbz=GB;0oIcvsUs};P_4eH9<d8sSt+hKh+ijsNpOh>gXu}+)YL8S&6%$0T(kMbb~c6hD`mHNIDWvDwSTAgSHZ<2;p?{#AMuuDj07c4(AZ1{H~drfuM)s58dj)OMxb$y^{MZ;V4T(0=mQQ<7#_5WWY##R%S)c%v+!7dCum71`)F-@zk!O1WPClo9{@J)^BwNt@&7}1N9c?*hUG$(^R9oiLagR&Z-T~d{Y|W1Ldu(1WgA$F<M4ECIe6;0cPhHz_O{n668aZm3~O(?!;fID`|^XeYbcfR*zIJ4RIay<h{HKnkFZt{C{P#LL|{s6wcS}JppUYI%@!zY@_LuVx?zHUdo87vtuGXu%{H_#Rv2}0WUu^%fEIO36F82j3-YZ+?&qbjN@7$#2JhtuEbHK%k${>f8{dc*eV!mmRJf3a>hh}mPnTLT-rh-^+aoz`{|}d+*_9Lg{0y9fVQ2N;CS@ETWewo%ibi9(=Ym_0>mqVb68Msaj`5rzxeau2^m`-gs@0TR_QW*>mP?iXLsAkZ&OOp5^3#AH4^(YacGX_5gX1kAqqxxsxl%b_sxX_!t947PA?7mT_OQCj1l#$&R|Z<F5Q6aN?_>OBCNZSGhChB9L(bH^Ne8vk$~&9i4*_7kcmQ5QhQ$aG-{@qdDtS>c1Oa&br-3mlP>zWykEcU>=HCi=@a;#UqF9NzWFakzn8-%59b8=NnS^G;n*@-maasGL;IA`&{*1Nw1rxPOIREPkqg*Xi3dU`!7!Ns*PFXEI@4(Kk^!Q7|BV_V&&GV`hI1H|IsN&O&uze5%lYhPAO~ya4w21O>Y3YN(hn@!n@bwy2unrh-;FZCn#3*E-3Yxf=EkF6=7aAY7?hhKz-f>U<s#O+aMb$-D+t)ZHw(E~@`=iYiwaVShATk=W~Z-o$;Mve*xXzy;bP^+HpN)B00iwuR3KW$p(|!^R54!Uf4cYT@4Rg#N)T0LZ}}qR8{Cr-VdDD3Dp5|tF>k#wK2KAm?tEd{ce24(t&PT~*FJ-JUs3)9Ql2!a`Fl7YIQ3AzIbR;OV(C%<M#_ZyWAMn>6zVW5gBZ?hJ&Doj04fm?u@;ccbD(VaLua9>0hWnVl^HS4EM-NH`l!r4!p^9>uz`=RtJOKekl?A%Q3&F%6;<SuR4lNDKys-kp7&2w?hTfd2o-5<nYW^*`mN(Gqe|I{jXnBNK_Y>V=AAFjxvlex(AW%RB(ZG{1Pt2NYu&}TLeGmLHY}~Ot?t0GW=0R<^n9j!%wvpxr73S=x0RTIR0$lTC4o#aooUs$&*En9b=mkzkqh-Z*gc(zU3_59h_nadp-QXYlQ9?oskBLm0;6hJC*71J80p_V!0`m)QTocl{qMp2PK69)z+J)vyJXr&y;j~luC}V=9Tn}}E=g_M3r=>Q3lL;R$W;$cdez1UW2!4d2PWBw_U20Gp-?Rj#6AzI|ER9v(Cr8Zi=2a@QGL-#Pb2}NwuUlN>Vl~LnmJW}6i*AJ^C!n+i3b<(HgVO&bWXzEuLmGVMae08V@h{2o#F<E6m$KJ=Y|7C*kic{RjAZz!UN|XCqwS&pju#g(s2HAW8Ze8AQJ(6ORtJ1?lkg=3m^Q%fG2&!@i+|mLyp`7k}S-?x6Pm)KP3qsfHx9nu6xHMnBZv<q<U$Dn=EB$aYmx&?97HjDuasn**lPGvik038AHEx7{@z*Sz+Q>o6{7%oFC`K`66U|3gzO9!J3vt%o6w`n?J+9ef$KijCB#&?!h2Jp+l>bt9$iXf6WvEi@FDU_ci?HAit0cJ_Q&6-MRmZ8WGG{7KouQEJ86zuHWp-vMlcG+doc%R;Ai;2V^bdx|EKfT>6_&&A@Q1t4i=vOx9*z)7Y_QRZCmMF}l||PQvs(VKh=Y#_EByGM-x9&Qj6RT6aYX(;d)KU9~fl-DvnH&RgEa_AUMJeEcJLM?@wu0za&pUNl?HXh15q`RPpD^az1AK<2kuQ7f+6L20*ww*-L<d4qhJvz2d?z=>&c5pHY0e(&<+3STLd@?UB65xa>S81=afvy+=`weOti$`2^i2q`o`8j85REl*~1O=C?*OYbsIGPoIRDaPyQGWZ0=Sxg@*xYX5Trl<Rub^Rnd0^P74OWgHBL`{B$8;8^h!%{9%Xs}{M;fQ(XA|J-nd$$|ddmust0Yx9q-ly-TXg>HROGLQBL{e^m#4d*?DUn%)zDXeNoI+@)_Qo6uh0j+!i}DgfS!>aq`a|2~MHaJWQox|{(W(Ggv>^2&-cA`nLPLVu>`M&9U9iHuZrp(paEB+kT!R$@r~k|>7c^{i4Hz0NMn0r>;G9`!kQRn3fd&*OjDU8ANOZFr#HsbKP}w6)0m-#JW)N~av;ZkZLSdeZM4e3S$z(=eXCphRE5o@{W+XWa$u>LlRpW^w7#<|XI4#AAL*VJwvrtyx2mLh(MjRQ}AtQf43EJEabRgBSqVx@R$||hh6hh7vcz6TTJ*Td=)-Mq}cjl*(*?!8U(%V!TY~qkcW4c{->eQbPhyi~{14Td6Lwo=_Vq`ZJa{SdfxUZqI?KBYE8s~1^Im2?%S?f~3HwNTW+&G@4X?QP?0w}gw$Th_M3>Lj*W_bv>WAP_3qZy@C1{(_5L|;gv)x=BC9nDIBiic%_t1BL>`;&$UT85%hD5hj0{7FsOhQQ0fmP}HjzVGwO#3L#pr3#jmSKvgglxC87dgP#~nbd3{+3=QD-I1N$cCUK}1X~*WlV60*k>n#AMrs6U<YCf*(~BwM%*11Sl;<c#Yr1xjKhIf9$|Fh8>;M*`$he{lGo`+r5oYIvf+iFF4wx+3nr<|hY`RHihjpNBuz@lO`PL!xK_ZRoltKZyjQThJUDrhjQ5*;WUeotfv@Cq4F{+iYyc+oq5k46B2>weK*CINsB?CR79YaaZ`*g8AqIoX8t^v|dts`Fwg4?<K8XRcVKNjqW&?0%_R9rK;mR_KerhigV5T@*H%DzS*6cC4%x{f=DL16J8u0Lm|1-#7U(_TPxs;E@$jo{V?8}dOahO$1bKu(fJwx55tcdp0VWkWW`=PdFyJ*A%+UA9TRGc6HL?!_hu)yz7(n-0NTYCg{zV=zs-;I}=pxoG0FEwIb{MyNY&=B9JGr%SH!$!ou>Q|K>c+1wMAfU;}9k)={;b~8kfT@2uSvH$=DMt?ZPTiEARg2zw)d`caS&V%I=p*bCST;U#xGT^TQSP8&`qhmNw#aJm_WxrDVRNy>;#%p14-PRlbK?y(L@n|dnKsSGcD;+JZ?Lx)#6Vpw;5Kxqh6ZuDTV*yo^An2u0DF{lV!yNxaB%qqmG{Zm)&faw`E&eOWk&Lv6AgbLU{n2&<j!KrE$(WH{R(k!9;uc)Pex;6>t#hb52)j0e%z`;QqtK9F*k$q(>X2P#&g%^M5+Hj6T2&0<K%3{%hUBFBjyB|jIXu+Nm}$h~jY6$=g1O4aRQ=iDA%?NVmkKYrwqb8sTD)5F#A>vBs>YHm1OLUVS#7-UDyL7Ud~sv^HD8~O;Vb*J2&}W+eoJAG8Z`Vb^GsQIHpPICtOqp`B`&t^MC1>Bmm(waa6XMW(Ew1Mn-j`;SUbUd-{jv(ZWljF30gQ03b`?*+TG5p`n7#m9ocJkgZ8;rbSrFx9+Vv0{Xx~}U=R*t1dPgMOYkVj*s_ZJCE9i#Xye_3syY2e_GD0nV$=0|OP1RqT#$@)I_%g+KDx+J?(e-Ap@ClAg_gNANFJAXzQtc+Qph5T?E5(Jo7Ns5_0lQj_QO!A4&Js{Q;pqLCV?QBdBoTKII3g><jGgUOK9<sDD9;$H#B^M0MZha=4p{z2)y+XTCid8ertRihKJEe90=LDECVl82|`lK6vV39KCf%X)6TdG)06Zk$~-FlOtAB+Kb8^15I~Sgf4IINM%NCMa13Q8FyVJ&red2EfOcWV8H%BNB6}mPh<)pEju9Wu;-yZchN{Y$37=;eUsif67(s~rhz-cpV)hK35o?o;J#-ua6GLxA!3QaoH<)QHup?xe0_(UkLG=T*j;}|L^QOFd^i8pyWb)mxxOe$0si9v;uWea86~GJ~IE6~zN>E?0{XJsnJtRKrr3Cle|F8=ax@n4bk$kC!&1g>yn2xO=yGek)w>k@jQJK};2qj;|7yTm@{d2u-f4vU$tBk?81l*^B7wzeFn13Ac+cpWITyZpe>SZ2{m=8sH2z!xAS>X?_#5wg@!Pi3K0=m;K44Y!CoO^>)=`2GEKzKb~HX&FG33Bp^!fqzmdX93E^i(prT-Pa$iJ?8K^2gc7RSf_cp=}??1CK$(abXpa`l9{nI#P<H*qO7D#WWO#hOwClXf5P;Nb-36)RKY&i&%(`o_v2DS-}10!RxQD$XmXL?jeZN87#J8(o4RvH2ZuZB}tqt%=%4f&1udV>Pd;BP>{usWmE!5CdKS_DuOF6dpyg_C@=_N<spWm?Wu#N#7`#cLVOk0kqfCg+M7yVIZp>ps+<p5avdOXZ+M;!6qoP(3LJEneh>9yAf^SrsJN!T-}OLaj~jTba`Ebo3eJKeh!DZ{!?U3TnMv?(E*Y9@w4CGOT9wzeszFz4z^;f)&7_J!4ce;0wBUg#J}U%9#*v>n+e*ngU8xhJS|^#No^fJoc0&;vDZ|o>RU+@33->OSAfu2a=x}{1;Z=}@26?OjxNy6%%*O_6aiIl4i!^0{VA3d0U_$!S-xE-myIqd8*%%8aPZqOzM`UhadqPkFKd#Yua_C(+zH`fcMIv_T6tQWKi_a&m7{^@#2usV{8S>{fh}P!mOb=(2=+aNeAU#c&LH9M2hY%y3HLXT7iky<Uw_1+hhe~x3A=Bk_?DAfd3lsQz@CcI9)QX9J5VBz)u}hO+h@FfJfs-)xsiE3w<np;K1f+N&fL#oM(wd0C&QxTr_2i)4MDEhPycspku$uHt2x0|{qO^#F)LgwMD^ke`4iFXKFJzwgQ@ex1J~EoTv=T=Qcr1+qGNMUhefYW*o>DMQ_-K#<l0)Pi0{AEwE2~i#gg^!AL9MWrz=PMB?<-l$1RDu0rQe*|3Re)j33c!Nw{F)r+?X@|M%^KS7%o{x<d?Zk>aDNxXYtoS4SaEKDrO8PPpZ2e39^RXwx4X5)fy^#nHI>)FcmSWqzZ<#QlH=#@+meZ;xl(dUgq6aJyFo>0!r;{V%_&@;-|^;eJIwZoR-4afeAP|Vh8kau>Rm(GMlRe3>sUUkW4QzB6WKmtW{7~3rZ=Klokx~NsmDzI9I@y#k%B@YXrCeW|6?_<?_Af6?DanKh33roe+WDBw6PkD!qG;r>7%7y%tZuaY5hUu+0Wl+v}nHRL=f3N|n*)&c>!h@)&qPEK95@JaHJz%a=1XtKQf*A>%ePE7!@_vHxVHnFh*GC8f;*^Ua>dlEXSKW&q+4$_uusOE3YDqUE$yJpr!21b|Ch@CwJIU7PHYa_5LiV)s7~=3|OnkfgYHX=L+fhOq2L7<zTS0Ym{D(c8q$bzQC^lFEddFu@sPm<y4ZrBnF32)(xu>-v;Z^Z%IDd^<wN-A1ddd5l`<F1N?7&|5fez|`SDNmfjf)}tVtS;`KCncwm9DL~=HlmzZtaWfNU$jiAR)rvXcR6kN=siC)ZB{G=AQ8FS>GsZ$GYAb9WfF5)(eq!pKAp^0ITVzo0gKM2O8LoKW@r>E4<X<^SR61w^W`cOGxEDz0N19Q*pCcv;+bk=;rnd%UqH=@r1@E88Zt85Ds~2wBu!mq&rj4hwAqd9me7%?Br8HEvpa6B^;d&{(Ln}Mbmq^<qhbMC$5RjL;*ox`&cj>^N|H-eFNXThy5<2bH9gP3YERql}#?zOI!hi`42(d_OGL%_?b3Xtxe%94|q_w^Q0omvX4i2S!5jZwJR8+mmV{`s5p(S`IGkNkKbdZ=+!zB(~BZnK0zh7L*Zktp7FHxg~rOYW4bt3LVVr->86K@^8iS>Nn^cughOaI>*E~QZEjLiabOpeA=;8s8ba|DSA&v%Sj{u7863w7ZRqmDwwIwYDA!yHI4Z;08t=Mm`ZrMq<0!xGID=(E1?5P_r2#0-|t(-=zV-cK3IiX^9t6#^ik@&+WJhMXFOb<dr?r4(H?0P|J22iOMCDb61fEEjaSrYXp=#8-)1BoPqQ3L~^pCQX#7j-^yXUV*x7IVI0KiXL~1rqIxN{WRnKH?hc)c7*Cw>=@TCDq^eLMa6lcotDi63sD>NOYqN?l>)T5s8elDK&<ka1GcF~S^e6cDy@`n3Cht8PmLlHjk;;T{-@y<^?vZuP6!U=aY9xXXUo`Qx-KGi;jNCejU!`ZI`>mX)GJoZ$FTs>l<!RV3_>qtuS)>J41nDh$}d6igx@=^V*gm4`aq1{86<)zD{4CMTTGB&toje@dc4%edyJ@bqbIba*VcenR_vyH(v1)zRZD_`DvC9s!4VKEJzrgj6@fK01D~Q@R<n!>u#|2|dvQKIIUMK)d&FT@W#654*w8=DcTuuw%n?*9n}Tf!rYqra<vY_iE^U$t_pOwTkC=Dzv1eQ04Zxw{6gL7zQr8{@@UjyNzDWFjLy(X4297OHh42rWADLn<_a<&q;U7+LIa@D8#>IIBvvlhZAlPc^XjZ&f{!Y;3%?R<XHD?<uPZkmKambKn9ej$0?EpTk1pJJp;WCJz+5Ig6^m%DlUCYO4d+yVK-UKi<Blq6P!%Bf1e4G|vkPK6r79erU1ql2+6hhzG#)SAs5r!7aAG1ibRgXaFeqI^*?k5Ck*4Xv_lyj3R2OX?iOUvX(@oa#V_qd>8<k}7BrvtO}OrSqY?v{KX7Z+lr?_Bt(=CM=lZj{Xrx_6-SpovX@%lIW2m8jJ7ND%=w248L#i=Swtr6jTwSpL=J#FaX1m%x~?3gX}co%hs$@vas@!2d~P_5nnwP}N&XB8{dAegX6Z0lHxV!MF4n+(}LK-=$wJ$wYukr;07Gs0hTD&JleON<%vgVKHcf{&Ca_;bJC4OCA35O{BRxG<3RCVT=(-JZbFYh*7riCh7mTTca1uCsCQn@^JQozEzU3vA<fLbulXiyjCQDNwjav_9^~4{Q$c{z~*+0ap*t$3kV#pZZ!9KZ)eyAV`FjgS(Ygisu*-XK3T|nD7KFpLjg^WW^~+Ck`D?tnpC^kzUEguvF!BfL3_N>Li*t%I@r9nGf(Z|&To>}MS4=Uug<6j_K09~b_i=NHq#1$%_70!Fo?YxAwPx1J*#^+bDoCk0DL%>sB!>!$R7!vVJ(xyqnx$qr;HH&CoBQ8*&6flg}0$W<0l1#CB>C4{XVvn`6`OwV&)?3sI#w)-)0poK8qL>$Uta#jkWzN7f}&d$=U98fR<+vnPqT3jl*^w4!at3H8`!3!PL<IsobKwFxR6skhjA7J{dd+e|Wa1*w?Y>mQzsRmZfC;n~X+s004MLuqjOg9R$;#PqFFIJO4GU5E#*&wzfA74!40hD7JoBg0fhv06;d84P&?r&RRHMprTa8${drMTp?VMXOR;qXB<LW8M}13Z}=3S1f^QzZFoy8qab(q{h-|b^V6D|!?h|H1vy1LX0M@nMivb5<KS{sd=72EXFIyU6#)6@Zhp|U4Xw+U<w>cds1XVamL@39jnMJ;Uri^a0)($#5Q7VGzU8}?l`L{`IWdFlrDfN}+b5W%w_LAn1+owvxN@h~ad<Q;&4=6KlJ!GpUfF}FYZcT<nh;3Kwto;BP`{$_I^`4uAcj);8j*FHtDo}&1+#`pu>lneyKktXWZL+Ch%^h3FvdMWTSJF{`rN`yyXvE`V?}3qZ@MV;>_@1;aR^#2Ga;NuTf4IsI#6QhWqF7KdeE!Be;7l$eZ|ZkkSwD~P@2J_t{_kYKR}{Y*`^VSw<a2|g5qXs_|Qp)3eaiOPEtFi2!}@0EQ4=*g)#sO8o(ghR$=FJN>(ceY6tRAyYjLxBuvKRzM*nY{Hd=UTwlF#2Q_!#Gu0EHFWbNwu<JSx^zlxDWba}og13tv4d9RSbrTHbvE@i~Mz)Dh-}DFdH&T(mM77K22q@!6o=(RBeLc0RKaSf1VDP%nfX%Vx-SA8uQ1EnP!<h-uJdI79Zd^R>Q0#J)KG&f$m)je4@hk8Qy4b9-iY2QMXlCAl=*h6gY($EQ@@Tleg=>(ynuT_ct4~%aVEt~m^0I)Zs+GX2iLb3<0Mir(k??vr^$d$bPo;U}$E<gLO_E>YeuM{YiU=DZaGEYuLLsZqWnP?*v%+5Ub&x8nDk{8<5NL!kB~x+r;Er(n%RO_z@>xX<BTqnlKzGfT=H-~H^6Nm{K2AKj69b~}1$+|q&~KKmt1B#r;jgL&An>XA#;!<;d|E+50ORl6Wkmt1A^voN)#9tnv~B+<2+519ts2z&5e-P)iB=J|)+ZEV(AJ8i3QHH1#nM#`a2TT8uQ>rP^x6qa^yF~lqX{F0=gZc(>u9WBGSLJvbC2W(JLvoFA+}hK1abQRl6_>(ud;?^0trssSy{XLaO8CcfFcG_i#GR&QJNtw2OJ>W&>3h@w_P~59<uA&6I(mI^RpEocgUH8N86oY<}P!t!r)K6Y9NB$tDHtIlZWu2(^<F}XM>&`nB_C6nJ*2KrDoFJrN#xl8a!p|yJ#F@^{0L5e<^mv`+Y^z0aj4h%)6>D7benGnDz~>JswfGh&k?lmE8W+!iF~PZhqG@I8X^k|IdDUuPl1a=*ghv_wl5NQnl=><Wi>5jQ@a|wCQ~T;l@rDW@)VVoCM&&kw9*wmG*xd`uPy%N~H!vVq?+VZ_hg~e-h16Wnf)sPQK~Jv_<OpMJ>8|sepvBTnWH|`6q4u0!qkbA4KF|c!8Rh#aP)x^R)p#rpj#?aVpS_Af(5f1&`1uzeGxp(AF|hKF@G@aQHs$L~h||dF&^Taes=~P=jg)NJ!3VRE*cs8pgWQ$79^1*<ML;Z0axcZ${)9?r}`13TpRM5wiYzhyRmOI6h`IM_^UC19WK^Ro?Yy4hYb-L~<J31%8onE`QEoG^qWn+}*_j4ak`&+Bly^Ho8MEy32`p6?tdxLwdA*3i2hA5}|h;KKt&8+62EPM7{VsnCyKxN4eV3w$*sWep2v=LSMjjQV?!pBj`nHBtf0jf`sU`{4wBN0t{OS!nVf9d7*Zqb!VC#ZAYkrU7I6u3k{-~iCURl*t6;ZSf4tJ3?TDIKO-TSn{o1>Bvplp@eom}M-Tp_-q`|fpk*4<E9&xO2!i2|hXt3i%FOjh15Yb$^GJ}>uNbuGr-F9Z`B@`yPG~N9@0fq*;hUUb*#d;t+F^N8Fm}T)J1wd-IH-L%>Fs$kE<!J@3{HHAM-+oYz%05Dx*=nx_W4T<JH><fkw<f}-O2^E{zr3VwXA{X{qGwAaF>-zz+&Vgm3v$BZlcxAgIRr`w<(>tq%Vbec&((Qpy1cg$~heFC2AR^3Zjyh{Ja;08#Fu`ZF!D_?@8t{T`S7*wuBE5S5-@ws_o4$OfjO{QA7Z#G6m*P^(k@0E=v;NkI1~Khh>?$%bGyYH%t(?X)2K1q|2*V*7ikr(K`A`4u{U1M9~8XC|^Gvc2_tEY<W8oN~$Y!$`JJ)i_S_DTc~CyUmWe9n%n`2tFjqHlMYCDCM2qCEDXPRjxkTQ@}c=~$a|CG8OsC^c{n6vTWOt)w<!E2{wGR1gKxN#pHtu_&J`+CrQOR65hgV6u}!1M<HBsR?a4=@K(NMH1heg)+ZW8^0n>eJpyB$;kQ_;wR;y>Xq^(Tc4BoM_Ico8|yroH5KNBSA$5||ZjW})IlOp2NSxF7;3HKQUXFmmX)-Nc4xfIu-ca5YDG9f$={7%9h?Qb1Ri0!&>H2J1ncAgvP%9S81;p**Xx*C8@Si)BAaR{F}^40z~IllnN-R<te`;)^2s(}w+z$Xhr-Hr1k5b<tT0L7k6N4K^CPvi@nz}bUH?&60BeVyVPN?F&shFd*!c(V{9?@SOl2r?wZVH8ABXJD>Ep+h;9qi0Di54p%LU1o=QMR!ILtr1fi0O9{-O1Y&t5L&*SFP3!cakmyXTmDNQB6yhloW2W`$zR_DmHYD&ZzWzJ<kUt$<*Lclc?OZCWGg>P-truvk(eDKVvjV)aEU4XJ{Ke{L0z~R`?!9|oq#!lh3sNXpZ#e^|1m)2oIn5$7pl5}rpf|R%;|#i3Wkkh)`nL&5A<U}OoZq|bXV5DIW}w7tsA2WqLqa1=AD)<bvTny_k^E>B;z@$qk{1<QYz?hASRSW5%Nmc-$bf)lh#TnH?Es<pVVnDBh>_MW-mIL9ip8CrUTLO6eOkasHA5F)Po7V)gn5kpOFPs1Pv13YtxvqkO~>{Mf%TBs7!39HG-FluRz%Lp+raJxLXvFnxu$bly+3m;19kw+$}`fAZ8^NC-DVsB|;wcvny97CGhoW<)g-vNPiG2Pa-gN9Yh&9Xq4!$Ace9`k{K)!<25!0acm530@TnrU?|Z`b8$b7c#OudQ+*-;;_t4UZe*0LPC4$bS<p#53=@V<EXL{A`WFmBZgtrL%%vy#1M6BLXjZbO(sPK1{3exoX0@;@^l1(s()?3hST|$x6wIw%VY_U9+t3dcf2W?*baP=7vKLInY6QAECnnSibpgZPLU}LM(^Q0}p$X44p<j^hr!eBRz?*7zRBmVZ%n(33KZ!h%uF`W;vMm)-ZdcY=9wO`_@~kLQwXT0>n7!Jgp&jCRy!lVy|9ksG_KCioz}YJY7G#dd(wYTKbrx7_la};7?rH^*3~(e)+$Nfmt3^L4G0VZhUrJqVWvHR8BQjQiIsYJ=;2Fwbydn?W-8!_Ni4AfGI|*^O3fF{7x1ELZ>bb&E$*t_^DVT{lMLCb%bx#f*K*uA#VdE^ir#QG&>@e6qkWRW`Y>+KC=W|nABe^&+1@yp8N)gsXJJsz+2^M}<trai+hO{PhfmU`KBcu;SFFO)WtTTQYc8VEfpVcU&mZxxv-|l9F?Ews#FObfrU<(COd2M=ultRNrv+D2kFpz$FaX+3^2f99Jt}@(~NV`SN1ZM;~e_|s^zAFP<W-G-fV#v&{#9<?SY)*c(N(z8*IS(e$V2<qwp6fA{pyIfaxkI_Tu5AZZVeo+zr1^2`IoRWm^bkxGRS~Yj*Qamfh<-U<jkgkC+krPy`Ez2njRRw*zB5S;8M|%=e4DD;VJQUU;@&$XKlR1H)r#lJvT24h%r2N9R#U>YnxCv<Mj!}xY*7mld_s4;l6ZKvl7b#fb4s{#&Op(ZZQ5y#WfE)(%97ysMX7p~%mPJfT9#_gE$J-j$;BZ^^%d>Dp1iIofBG>@xNXMn3F=4J^fq6I;;8?hFruNhC`>x5mOOuqRR8`Xl-D7U%y{#A?9OnUot;WPCT>OA{17)c>;}F8wyZ&sl;t;3M0&i?Dj_*<1!3#?X>5`|iE<4TKJ(dt`CIVGJ3fp`9A*STl#jwUF&g6p-y7d6{(4JZWVFyCPU{{b2^6w4ww43vNX<rK73;P~KEQ!ZSYFb)SXWV;l6!851&+7PC?fj<2LlK-1EZCLFfP@iTn~M3r~O8>TqsJ?N{DV9z3Dy-Vld6Ff_9Ty633pRW&&&=1PdX<W<n^8F#ia!ura>_;7Qx|l_w+|EC~E@2b8Da9>h4Sus4P)@Z>lp8f6c{7-&!EwEa>CGMWN!l*Pmp>H?JfOruQ%-@iKS%ol-PmQs8??BJ~piE6~S>lr}Es?lsjI}V*5jnqSy3?a<(7Ii-_i|zXc6f9vaAzUGG`MPwE&Lx}8tY4JtlZ<N+1Dk?qLIT#30%BksktiSlA`+y<?^?twSGYGFBcW$CU&7*EWA>-P9i=Q6T+~blAMif!?PuSsBM4~;zHm>+$8KPQexR8Isx~%A1wxd$2_y5$)rqigdQd222amC_ozoU?Z5`-m=oF|+)a-p#7o4w3BdfuEt_OGoTvnuzgqV|xeBH4UiDJNPX=C&R;_ynt%)KUKvJ_orV7A$cl21Cy@4AiEMcpWv2hX{0PB`Fkah?zAozwczqkWP)<b|%pbjvChho~wr0&#~ZP8PCo#|Vnh<QCR8kpYI%9l$BHigu=M)lp4{=7uDX*78E=OWIu9<Vq#u%R~qWc@_vm?-Wjxj8ae~X2A4ds-^Ti8Yx=um;E+xM#;P!`U41_(W@PnkAde#-JAl{E{A2NPZ%^b<SmA3f5iWla8_w7`_yvZJqF5M_KIu()53rf0jXm&%B=LvZ(l{$Pvz!7M`M?&D->2>l0o*S;YKyXFp>ZYGvQ`XJG`;NLK$dZ5#B{{E&dex{otzs{$$Ctu%adaBo@*%S?E8Ch(WPEY}K+ru{Qo|p_5;RMDVx!hmZZc^=my{gNW~}bJ<Ip@sgf_=bVzIXoU3LWP?SaJ%QEEsjL>cUEmFm_<99oI5_Lzm?^9M^s8^;#azO-Gsl3lVoRC3QAcgbo`N7gC}cIDQtl%H6%(W;Rt(mnMm7Ly0rRRHj+~%CyL)zwE3T$)C}AsfPTLSxI4_^h;uNZ1BnV(o2Wez~zFK)F@$fa>TmfpDyb%fYa+1vSM`=BL=-n&k<rFd_RJ4x_&+l3`l|7U-h<tMm>Y}(Q3(VK4@0hSw>LH1>A|=!!nYCR8p-9PU8{3b6#F#~lWGxZk9*DJGqPB)%V~rE}tYe<CSI~$*r;5VRiSVK#ME>?cWCd`utq91|+<Zlsgn@fdK(;yKd%nYh=s9ODaU2cgKp_r#HfWgqR`u$-YP@m5VS2YW*{lT#{SfJ7lXp+7BydYNj2;R-NiRkfBl~PW4Rz8KZL#$TTFy}7`6_MtRd$WW5|~@DN_DPb9v`0Y1UN`j9ZlswP51;Ytq#Y)KUQaFn2liq<-$=x@>yOpfpc-OXFHkj{8y4Xq>gf?t|cA|w3RbK^D&U?X|P0KTOn7BR{m<BCg4uWN#~^+f7=JhLou$$?fmk<<eVG_fKx7TMQcY+aS;|yRL4=xEI|B7Vx2{tEbb`mJd;{Lq0Yxgh$qG%1M&7E%o)r*!g`jp)kZbYYht9$-ol4(zqKhfUvA8@`{G;y_6k$9HHQ)VMriGd6Kcg;(dJPe;eDG84!SwKk2vGM78hu8SZ=Nd9rq`-TMqnI0y{jG5b#esaQql*%wH(QP>i*S-uPrcFP#6i<ZcG|MjsHB|GiLFbA!|(qF#1UVek{TuwCd|M77(f9;}L@z2DoFOds|&cLD(5eXE7+Q%H802F$TO;dNo&1EkSoP!0CjqDNLV5CCq0JFkK$|G@(f8W`pf%D`&CAzl(*6%5)%B1EjW)gev{-_knU6lS9H?g}+bY1<_P(Sq|Q?$LQe^zEO3Oa60;i}M}W;!o}8-0ss(dwK{e+D!XZbv)Ai!WV#I4FO-S^<<seVtUj}JTc8W9bWLl@%Z-LlpB=o{fmiB{>f_qH-8R)cXr5SJJDIDfR(c+>d6U*wi)l;x-JAA)Ts^^d(MvnHP~YrNZ%^&uP`*OwBS=+efdog%KT4$T8`o@L;BFYSvjhB6&~)U`Ia{|OuJ4*Y!1MIC57PK6V$LoSu;CWCxFXP=H=|+xW3q?r%BhqDE+guMzIVkoa9yC!$rJS!NwbUVzSn*K~PDM=993NMmMfqDIu%xHiQ5*KpN^(cHS%-{(^K09+EsAI_QTYBQ9JyjyN8=v>2ty+3*}cCVtKb-Rl*ZJ;g1Mj{6Ic^@#*Qc@*L0DX&S3_%^vXigfw_<S9#WH{)t!8)ZPq>(2;0h`q#Pcj9)uHHZo~UfOLWIBF%#YTd6KfA~~#aIScm@yJSfMWAAa&J?6VWGZnhG`y$yXJr(PiqNxKb!{16HI!-y_<wRyD$z$$bjDKw`j;^!q@B;dqKX3>-JXw-0ACJp0c|?=uwhvkif*Cfe@*sy1<M#`(+CDBFkbMWXlsVPaNYgg<YXw|yNjHSsTWubds28lLDn2z6~d^59ML$jq)e+_Td4b*xh36p^cBi-+(*O7_28Fvoq@cs%A{Q?O{VhlyZ+lJ!<X8T+gha!6PBSel*dSh-}PK4OWMiQW>Q1MWByRx%{_tn0r2|c!fio#$)oEjpq{6>pg&K%Xq6&C{cwrdbUeb4g8>wZBZ*C8^s6}~T63r{cDT^8Xu&-4=&3v9)&!+@Ku^A4SiY-oy24?4iiS@ZA6N4x4-T<)&DqWV+KQ!_czekmGD|XrR)hN44En-9{zLIpKCh3!^vWt6dDH+hSQ%$TDqM7|#AbkH5dNu|g(}@+6Dgyx)m4gaIMF;6)&bx?*ebkM?7mH36cZRo#R-=C*NdF6g#9@>7nW~BakSSJ;q8<e@EFxC(rS;c1Qr1tmQ-vO4yI5Z>exJtFBLldWo)Ys9NqGuPf!INZ(9*H)R_<n=@N?2KG(K-MkXU$2zw4Y6%1B8^Ec)3{D87ms$N?!BUllkf>G~Cd*ma|`tYC(4NW9RwiAc7z1>b=s?U7f;_U%Gw43H0C2b5DG=#8jF#MH2I%YTXxTlcIbrUf@f_Mg5;UTO7jf5VtA&ThFmz?roAMJqcstoxqEi9(xRWe}QpN10`r47GH3?6*b5zKtcrw|h_hN5O=Pj;n%L(~C>C)#MICh*e?kzY~XGXKWVEuSx1ykG%fY+&)EphTn%t^gCmV}Ake5q)xfCI!|Y$Y#v8n$gwN3A^6P@ne^1?*j#WCMRhK{!BXB{k@QA<u1?{xz$zVBfmf9p38eCv>e|{eLw?@MB&;ASJF2E-TWfZ1FFuP2oCBHPY80wfbUf<zF2b%5&>VC(6o5qz|><Wpan*{$33`dEC=cLlj=nw4i{xP!|}JsDXE`AbzjZNzkC~D4H0#Z?N#X7HWHVahcUzt4_hBHtPYiB`j*9wpO_`UT^8}TVR40Bk)Xsb;Gd9DKnhz&fqG!V2MP<Wi<dL_0crp>tSYl(i?&wr&_ConPT-gX`KwozKjTvlUhCtCl(<jGKm6^o=r)F=2f4?`1piAPj%@2vzPiwp9#Vx@(I~c1m3T|kK%jFEt5O9k7%@D{LO-QW6qaLc6LPN*S2vv?^pFy|8GOn^$p~Xe0d~Lw^uSG5g>M2wS715eoJTf*z>$h4jtvP$cb{aih+!k9g8*nbJQnp9LmOWFs>}xztJY@)GzhIAGF-c*QY!0?EWe0^5=vD{xR_3%NVvcbLGbRt0Z#G2W~9Pd*ZCCRteY{ubYtEeCe_Z_QY&5xA^(|`eOXR>X5i;i{iyKuGP~cxzf=mUy9ud^6}?d$jrk3Q*B>HKBxY4Dc|U553qUtLduRoB=_-hEP9qa!{E3{5;4*+yq-KPrS0sl&{$2_Q+jvf=2;7$XqN%|l_RSjV!r6=4%w?Nc4A4hm+Q0x-9>llr_1h0cVu+rZ6L<&4%?r1y63HYjV8^}e#dwGs2wM)SC<BLR3p%{A6rAmF3w>kIBr<Uqo9`tyCHdb`f~Q8~j-&#u8CK3QcqF+=1q&H6m6A2ggS#1+6I`n5@8d|P_S}E8=F$ei$<4F|SGl{00tP?E+nOCMVTx9OgwIG)`@}at@T3oJk2Mv|CPD`P>j&Xzh?Wuj7&v5vuj}jR_>WVIe;5)vPw560d;BrA3-1%Fqv0yG_4G;7awsZncS!i@J+3%AS`pG*zejcno~EnE+f7KOecbkt;V^Hp6&O=vS}*t7f?W3&g7K_fI@Krpghh3S9g*`z??&lHxcfbRu|ElFgBQaB3Pm^ZBM9+2aOXqA1nCzt*wy3MT2VSDo=K$djMMIe=?%sFd<mueZK^)KXh==MMAYF3#vL72--`=`6Iv!a4(|H~rm2H;v1Ef6H54ePhKW5di5=YfS}!5R-lHT@&XJGE$By}aBp)5PIitaeCsY<oEIzG)WYDkR6+d%IC&;&)W(mAs1#IqO)u}nI28qZ}&lWz1?K-$fq_@Ho2fvR<wCHs)EVJEpyxW_Lcckm)=nxRJY5hd|5bPQ&R-1E8lc{1E&<tXF;t>B(-RM;~C0X17J^iW;-XS>1klRwq+Zc7be|0<gAisbOFV&U?+!9B;&*&BQz6&d?M64DpJ9yx2ci+^99U{`95su=A9av|yqb_XssB2lR1*58p|7$;_qps};$ePWIGVB54C&vab_|%k;ZVO@zzdH}S4`H2aG-|;iNZNSop$+>yyR8I0yq$7`y$0?=x;F)gB+bx$#Hg4$<}V{0e#pm<8j^fsm*by?^m;$3YRITTrZ1)mW>tWSZj?~_&=tPyvq+{8Zr1~%G^~m^O+G>}EpBhC<;77@zynrc*pVwp1ScOzh%pTbG2x?2w9lN{c~D)HfL7B}{YRh0xeYeD=mhgGH$k(5y{Q*q9PbpUGbe{Z*DsPJy13J_z~{<Qd$|0(QB(ImZ#`_o*m<@}G3`{3Oj>A$s(9Zowb>v|$;znJa9f{YB3U5`t!QFKqNaFg10+H@*nesgG?UPoL6d-Q283|jB*u+c(;v)89++ho*>NSm6x*Y6uGpI)OLVK4>>!VLETF_r@?i&Y(U0VGsOTKSSFPN@O)aR_3la|yE)1{Tqsb0t%`iIx9N}=ByyZDMqLWwkd|!RS&?QsnG&^8mmCfg>XWxe<FUWX0e<V@-;>_tzlC<p(^@3J1>;cm3CAcRCQ@%GGA#cuV-_?X#J6Kcw4HF8QC4<Ie4v#uKOC420NlXS8k%AwR&z>2pwkxZtd(R#o-G->>bIcol3v`+}oh6oJwUjTXHnK(vLHCffLqeVC`dB|N$DvT>6@Xi@x*jyQlO2VNrdAB7OS1IPPlJ#vE4E^<+8g$D<2Vh?55}JyFwAXHe#b2lf9f-?c&*to^@>QjuM-2;VVmvMwrpD@wSw-s;5+9)Yq>CqBv{Tr?athj;D74OU_I$!O|=A}Y^~=z3$wI*<&3#$PL2Zf^TrDj0)_WMP_B~uWna@!w71`ssgq}$R2qysOkA-qLnG8r5F#<%-~8%*OjzADn%;P4C~=f9s=2120SFpgx5o{Qwn80V_EaUhBiCh+Y^ZuNOE|Gb+@-qCv`)n6-cVo~dE{%3MMA6%Cti${n_^?m4AFuo9X(?3gn=79YD599tna2C<`Wzqe+u4oEuri&Ozsav{OPTtIf&j`qgz4u%1d{duv<VyzbusQ=CRSz%Ttd3FJSfFNhj33l5q;2%?FO<dU~IyuV%8qm(gPpolts6vzTv(>YYMns;wSG<}*)G137j*6ZaVNQ;czoBkv$y@$zM&PSEox;@?xVAH9#*SIaYZV#X-W=Ot-^m^0>@*(yd3d<JA*x@#-b%5|Pn4+*XqNE&EybZFMnQ($l~)ewn|OpNCbKcX1siP9;4h0*@Apzi$O5>BjhIuwEE13seuEH}xd_)w)-k#0#q!L!Kz&~VzJFC|8Z@mJayQ}Apbt?6MZ%vj*!#U~L;WS~!4;dL!R`}P|E&%lYB(b$2j!%qjSU$TF{LrkMKal=s#K4?KZ`edd|P<*kO=vEzInAjz~SOpw;GyNj|{w}9O;wodf60t)CX0nKP1ZsLC2o!a}%FDlWM#?TAXTPC;H+_}_VF}Hb+Y^WkqvISQ-9F?Y)h4mnW=2P(`ED5*vc+7FQt8y_9ow9wd1v%YD?!{tb(*`7H+5!g={s(&Fa%hQ(3_l`+tK`)Y^e@Cer}N|Ccse5GZ|ry0oUS3=`5w_hR^f`W=;tQrr1<^Qfx;wDUBV2a|0#Sq`%$l+h#2%9Te@hcYec}4-bI!cBdL<rIYl>+kxy;^E=O8&;Y1Okns`_kJ?zw0VY1j(t3)bWT=vNg0)u$aQi5E7$xV&z{4@}EGX2egeuE1VRKbna@q!}i5Xe&Lb0Bq9V7d3O!&;HhN3LO|4<3$@r7`8cy)ul*<@}cFL4qpL5QUYVb6o^%Hu&`vTU~eZeBJf8vIDCTxjH>qfzr0w)#iL@dOI<OH|Ys&qU>=wzC>Rp?wq}L}e6MB@9szr5d5o;(DU^hyWTEO5#EhT=!nv9A)abP_e#rG1Su@QgoeN_$pDT+Top`?@$+1h_8;zkeHh=w#^(yj_?dyD3bluq1n#z7~sZvA(eZ<X-u+SvFJ~rEK`5{mVax`NvkP}vM+_G6nbYgEfv{&h-GQU#n4#&1r3XCS)kK4jvEU@KPXeQy~1xR?K?{)4oB1>;G%$o+VWIsl-3{d$pp1M2}@E>>e&v+$}{Pwb<%!Wu=SJ8rx-^ig*BuMe;DgpGCL(|!%{o16AdJqF~re{m?!pZg^eeROeH?|V-XPW>OiVJI5>P3i-=el$lL1eaB0Fc5DgLJkYal%=I8$+E_6@kS-q0Glb)B$g^p`a8LIgZAbegBTq+6C@5X|O?vjY*S9=V9lU{=S3W#UKGsqb>BSQ1FKtY@MYXd33oZp<tP{M5X_hK~O(_`HI7VaNDQWn_`l*O2<dG7#Bd#b(kmYyE4*2q`<<y#|%j7vaf=B?{fa6W{0l%;y7ZccbvPO`yIs_M9d5W9_lOkOgUx|Dq=2z&s`Dd5I2(`C*<?<AX8$(@=ZE+ZM5sCA{rqAyh9eFYfIp4j&;j+P$_sXMH2&GzrdpmwaoR$Bfuu0X@!W2t)3cBpQ?YHK%^yXpBfxnpfn|570NiF~jm{ss6$h0>KLxK0sa2R&rL|8E{cJel`u6T(cS;i>1VpHhd|mnJf6inpWHL$n03{_u_93IP99i|hyK;y0ML46B$?tV)-xFK`BX6CO5cLu8@|T~CEB@|lnqE|D~>fspYlw#9CbVt-{K@M+*MwhWw)G<J}@I_-0fa>=QF9;P1ui@HDR=L5$60!oMEMC~CcZC^$}bV!XCkx<1+0f+9QM_8`CWF(JhhcHa?kB+XI5f!ulbD=O!!%|=j1YP94NDpJ7!RtjxS4|=6h3(vS;w4=kh}f>fh{m#d;H@YNEo!ji1zsKmBxyBmV>u%j={e@b0$Lq+J$!NK!Jygs%ikpsBhKAWx5DKldVV!nMquaP2&m#?`GOb_e_OF=)Ek;ZDB}`GLgaVzL=|e%ou~bSg=S)&N>$-C$Qs=WdixIr$hZp=r14L1hC7Et#_o895H88kDom1z5x+srD{XsciWNFyq`6YUVNOH9bn`abDrHeP+d$n+JDuD1V&=ob$I*0vOZlzGyXv@Z%aO`4T60Z5h+|0uYtd|y?@ri3f#9V=Q=vrFy)wxHW#EnB7{9is#rUpyP-ypx0ls3W0FyVDPeVY57R6@vZ<9hxszR}F#9Hx?MZ(ttLzkWDT$_wZ@+u$k4wNvN#k7-4PAHuMAKrE@M`A(F!5;inu<cAq4#O}o?WuY#*p)<G6xz4f$|X`)B~SgsKO=~46t)LVNM}eazBhP5Ya>AW8ZfUcGnC;r5txy}i(I4TRJA8Z0?E%rpRHdz!W#PrQ<kR+^q4xPGN+A7Hd4-}T|`ZHfC2@g=EpH#UY|<a8QhKSc8F%J9X@M-R%*&N$<ekx;>}gkxj2oF$uz@Df7`a+7xy?&4(5jonE0>UfCl}5YoUPCKg(b*CnT(}56Do$ORd8*)fn12ti`h#I}Rw!XVuP@8PwBsUfa+wtV5aZ^Twlph380g7=x=m5q}|mx}(kC=2BHXurM7gxL!yQ<=~dv5r;97p}wi8{gsxObJ2#Q{7TI90ypOPA&KdZ=iuTWDxLu=+w8g40#m|e9fsh_Q=9GR9TUCo>i(1%-1cCHfmL0fKbq;>&G05CA**W_yoBIoUto%1x0{?y_1j<5!e{tkjsmSBImHt&hJ)RI*qG9N+_!~<sfZ4HSWOG;7&xJT+@vtTE9*c00dtEOxGFQ9wkq(hw^Uq;^v-7VdtbX~Ch<6w0ehp{UoWA8h0GysL3QhBk*8r5)kk4e2o$N=(o<0|kIkwaa7TUJh9X>KY!_V7-c6-=Zcb_@H~BZ}g+pO7WFkRG#KfIwf=EUdreS|zKTC(EU!o+@fE@Guh6wNxhwl1#K@w~12GJLq7!POwPC1-bl$^L?DO_%L<{-979HF?beUn&@5D0P1{ZycN8zDl31y%KawWogviXl5pZc6$?tH>o$6K7hdbKQ4#nh$d4vbD6ZnG!9au4_PR)><5fjh6`j20haLVOgEvWPlL1&p+3y(;jD#P;P8$51ZY9%SPcjVR)Sgt)?-8^k_oZr9hoa7|zYB@KngEZP-73G6isWE<V-9?tDZ>8XGz+z;7P8K0ibg?!YV;H`Omq0K_!oPfG{1p>v-AeV0ZZI_O?4h0hS0z;Q_iM4((fMLv21ARjc9Yc;A*2&7)T=+Tan);PQ1?B5=`>v3mBhIO6GWPb^77(!;TDX^>&iv)5RFsp|ZC980Uz{<#}zHKe{zY!hqmf>$m+gl%p3><dE9b#-~J!l%khgz2_?t?>-Uq_+<XhI~!y`Za8CFl*JgK0)}i7Kzl-xw`OM>=#cCVmnl7J{A~?|fP!d~ave=eH%l4`WWba*df);cQn!3T9IpQxlr!?d&&oD(@%|EI*%)`?XZRMCA@6JeT`1+=P%-<CZh_Cn6N_Rx==c7s4Bwd_=l$z$H~)J{9ziQaLlB3K0q{gdBPlCS}D@dn!K|zk#)Nzd6tXfKkqu9U;gp(|9>Jm4q}XS*@S>DFqoZng-}VvY<^i5%!13Rp~#7{-St}P|!xPmoH%l^hzyGsQc4v5>ib7Q%&C)<_He!lpmtg<pK;=v-1FDWY4NOTeK-ll!LXT$WR{$i{UY1?MJT!kEi=L<)Y2Q$RbF~jXiMu!w{7N+3VCS6ab8g&6!7cce<Yu>W`>!v1p71B()GbcTOxbfK}`}`=A>_ll+Q^y_V8{P(KQe@e#_~R>VR3^)yxiDRnh9^0PGZ4B)6H)tS^T>NSz{02wil_KT7hk4o%f^XLFJ$p!FNkP9_}`}w;#1=>Z+(AqwxwV$FUyyo5;?4n#9Q6#e;#UxiQtBYnu$B4>q<7Dcj0-C{HhR1;SCjm}*5yrOI6!XqCmE1-kvZZkx&?Sj$aQ4#<ZJ}Xwusv)QRqNAppuo@X2t%y8k~gsil4M-ZF+|kOWxVhF0KYd+OPZgz3o=?%ngnbHtBTYJjR_&<8Nb{CKuyM&w2Jv_<mk3NgxhxMH<!t+mFcd?YM1FoO;E>c66$G%Q0tYc3e(fXL4mgZWI$}V;{_q?cPz)S9)FY!9pSz;-l4tGFI{ih3qkn5H9~&EM}8HDq$mUYXwMA>>ZA-H;$yr^4x3l^8J7+%_3{W*=ia)WvLK2{F?~Y~ywsC<&n>_tTCH$!LOPw6oa^<eqk)y0fZST<m{s;gIe(&PQ<&BXCVZFn2>YgZQF~$jwC$50?qw}ECR1BF;(S8z_zp>Y%E8_QWfrEw!(EiDOQIN7;={eRO^353y<muHUHV+I@3-CPJu<V`f-?+8qiI)wDi>4wHNO#Cv^E;cwC3n9BbKC29g-9Z&5wv3Iw=9ZOQp2!xre{{@!u>TC0r*sGlr?9fawrs5ddoy4iR8A`S4`L`{|P?DvEM=8nPhh69!f}d30GA)!DK%`Xgdo7^QELX8R%Z7t9bP;6@8-GH7YgklmK&3pMlp#78^Ep9~&xj&-?2q-ne#0y?;vQv}4@td5FMIS##!UZV8$?Wq}-QpG8wj4AM~^QIY~@NSc|r5c0uKn0NpG&nn8D+FnPyMt07pN{KEhQ%aEU8|iD#SXimnS3RSfhQ6DgLh*sC@n#^vL~V#b?w>kJ{r?)@#98dO-KQcE+EP!O`0JW1%b_l!+DT`);<2=h%~o%m3CsEU(gI2_^ybO=G6;BfaXQ#@mB<eP;+{z9ulHbxmj(_VTO<ry}hP5#IY&$raxa&3BLK~R4E&<yN~j)O3bIb&qMPeWKN{9L%=oC$>rx|lo<h#Fqid!g<UrTXBa~WDMoMHuRef873Aq6G5Ip+U(`Yhwg=~?A&a~bN|fF;U|gWG4iAVuSq@!9G%wV$eVe{>8>bPL*rN{H4vQrkfT^1HcPSpit`@E534cUk+TA~3Rh|~CD-G>X!l51?^-Jy5$&f^JDQq=#Yo(3K%n%noygDux<yT%07Y2m?D@l?qJuJ^wo-c-PR{5jMo%oeBx1XWD_`HEwn~8jvqqbW5jR&ye@c<><J+i}6xvRM)tbVD+d=GIIitIGRWfFz@YxyM-?0I}<--F7%bRNAdBzwRsMT-6tlfl#X%#2{s2=l;>z2iR{=7)kiPoV&fVVh_0v-RLHn!-IASeuXOIIOUkUYZpDXhDX+hyo@t^M1MuxysoTLIt0$tYWEH5Xc%Rq@?P}K;Whxz2*736Y-(WvZO`%zA%s(Laa&s#&Hi#<t|SLlUGbkpSS1?gmsECwD!M5rXC{XcoAoeaPRLDv>5kk!xEu_mcl!tlCAx1jce{!9<lObtMCu;pFtN#6r5-@Kh4pKmgX@5H%ncPqzel&9YB8ZygL-4e@(ul*JZ@=%EQM5WHgNFOHJO3LQwNARJRPKDY$CY<MaseRT%$sPe32IGW)A{7=9xddT0B+*yv(dz|iwl7kp6)mmMlfa>K;xd<cLSM;bP({~64fP-U7buw7_M(~GAsM~>{Xt#FDjgM*@1!^2qw0Uk^M4$N0UK#-l~C3+-icS3Ty9JwwKu@d+oF5HF;SYmd{NCC(NwQ1zZ7%dm)(dzi<5oDX@{P&ln7CI3J?-5sCBPVgSAx@wD@JuqUe(V^kn!b!!Fm-btU6X=W7n@=^FxY;oJhW(~%>$HXGazKna-bb(&MnzKy{(R&WfRJ<ac`_k)N0_t)FZ94EGQ+TW9dA|Rn0?zNMf?v<S9H2ohm%vX3~0j8-m)Sm#!(8dxr!cA`WsL=rf`mZY`!n`GwM{G`GfM=#}s=|NF3y#AEii#SZ{~8HnZoc<M`TMTLoaC%PUF;t?E~9P+L>Ktn}g^e|;$Ev)e+Y8a(mYkENI;~sF24^o80+srLh@9bTrhi2!_V6vRjv^)`RSTI<-Ay$uymjM(Q3Rpl~CWP0@ap6^ZVKzUP6#d0`R58kB^fc+J*}x&muYvk@5Q;ibX}Mt)?=a04%7HDc*UMmPWNeWTZ`Duw=@}=eCx8b{w`M?OoqD##>31Syo*n6SWOKd$aAgkEz`g@M$8BG&!?lcl!t4=^bVl@)JjDLsKp?CP5XOXAKQ(#4u$JL(Y*zg1F7OD-Oq(V_tYOlS%#<%0RD>En3a_%c4VtB*9Nx8U@cI~!v64Khr(epP$tUM>emTk<_8j~D@<hinc(ADe25g>jLvUd$cCk-UoLkCQN#Y&&1Zsuye1<>^4q*nypyP?^&B0DG+;>MUb#9Yh=KaP~l0pYYwyxvuT*^#C{H5L)Z_YWfVq*UxPk4hvVDn*ciG^Y-KrX=tQ`>RH?T5+c&I_or44k>(;O#Y`cdv`DOlgZ-L!N{NwheIU5cWUJ%FYWFTqAAAx;zY6b?h02R%vJUh@Vrb%W}(Y9u(!9=xxuGq>p+jet-nUm~Qfq0*H}7DS8!i{gnNAiFe`v@9!s*0MAC%D%8|7#dQ53;H8hX)Iiu;(cF~whVm6aFAVu90QX$WMVzF^DZ{eqLdrXH!ryMQn<OIdo4G4Yk|IzNi0|3=QB+AchP-i|3iV3z0BY@AT1?{l6jRh#b^wq`Z54IIu((_z6L5te+A_IhK^QNj%Un7Gt%;9fh=hh~$x2!qtL#FIN(fJ1Y~;jCyt>cOX&w5A210?F^j-Q<3hQ!>7D1Ho6~bNuLWxQ9!>fZHu%xZOXAX7%d}C+zKI|3-7!Vcaq=!d^O=$514FJNSP7<6829_d?WGJoj)4EuYT;?mlMjPWE{cm%|DC{<ny5O5QQUxJ0?24aR{0-ZXA=_|_nOveVa_bTH88Yl9HWjfn?PpY$SSWV;lsTG3l&gRhe`T&fDW6b4BEKj+)NDiKd&qa{ClAsXzCbs&0%q0tEkL9B5L;N{ggIWJOt~d77CPnPnGSH7a4SLh2XCxc02KM*hcH4fVad=-Zp@LE;eO0Rtf3AWrw$mmIdc+!$AcvXP#|nvfcm9nza{FIWY4E|P45SZrcGaMJA&0t8ciOS%Q|j}MsRB9OHvUJp;K0ln23ASR!m^B5Tw3ToI}u$sc|^PK0FbI;WMZw96Jl%bOl_D*i?wfum^=43P>R$5??pz)J1AEcq$k*4Hv0gPS0d_H^{R=7}<85%fGvF<@;WgcawhYn|8ACn2DEr^h5}g99D9lLlVg?hFrQ|MqHkJ60)i43<D*kozOZ?NS!`CSA@Oenu_4^od<3)qJ9CM-{aO>iL$OI0n-Egb=)G0^zS7EF@@PSK~UKOTWBw_Wm@6{nEFZl3Ro0ge5LD}RLz2Wj8WAyzb{bFo0CX_RHj1F1Wk{aw_llv&sn#x+vGC~OF!wiqxgB7cP`D28fYbsBzt|MRKY`i8K}xbGZsxPj0KB7xLxoyr?G69P4}3DzOD`g-9le&GhT0sRf|!EV4rQ-ydZVkMn-F8!4U){J5lh68U{%l_*NaHGTVZ$++DmWNTyFkn0(~GnwbRDffKaBEqry2@!h+l=R+!VicVt)>+c06i>6P?NpJ|zVRq0ZwOZGYPr96rWT9Lrhi!xwL<3BT;eu2RawE<QhCaDLJ<s?LV6U({h(Uo?<io>cMzGI#5tCT;GMw6lz7i726R|1hlgtz!ctsvy?Vp-ZDjLNK1<wV4=G+#$9*|>0O?KB7YjZnQ%R#t|%FBf*&8XWR4d(AEXj^v)>H$iklSiILa3Ehg_1U(AE#+mDIdD}WF7xvCxJ!Z@&v@Cfss!x~rI5N!bwH6YFUU{qo(J2t6S^&q*E}>PD~YhykU=_^{@$=Dlzz!ZNDKLrO{ZzqOSTKEG65O)c*RJEg|LU^Unsu#@zL)YWJxdzW?JXQk0;~Yqdsn)rer78hyPt$Bmd?c!=v09uiQ~0fq0s_srH5gu}WHV{-Mp8FE_|~mP8&Q?Xd|c^PJol7XJWHV=uGfuoAT4+ol`|YUgc(Zj`2o0^Q?}j(7XH;r<l=<bWok8k+KU0+TXV{QzH`LcUxY9<OhaeO5ebPWX|Mzv6K~>b;r>o72+)ZVA=MpjNyF?3>b*5yZd@nV<YEdv}X#@Wo+_TG@Zr_<jm=yvgsHKY)}|WUOa3#CBy!0YIq$fAsg&=JU31`wpi*J=UT3FM;YPB$a9jENPth!kSppE2uyx@rDT+y53bSGEov`jRI8GIV#a;j^}+0B%Ie(s9c{*x=0~n^Aa0p`w%s&<X*~c0&bV?v42;!ga#~6hg)kjgNIn0Cl|fZq&{}5gp^54)`(yn)Ft4sppTWxMvgOK4J5pF;y^3s?Etb%UG@N1<hU!3JJ#Z`xvL&+nYe@`BC7P+2tho)oFFnh|BE?jPsVYnbj=rOx01;nA|PEj;ZMl-u;Axv%PmGL`0V&R+W7c#!PQN22)1j#{}&$3=p?d;0;CeR(C$CE;7djO)zyM-1jx`P2;`UHX0TV{z{q<6dAVXTRR(zb4@ot-$W8A_dV#RxYN0|X{P0!MEif*n?mOLX@;}W#EFh5;S8H9W?BeJv@j{-OeQ4j+O&&FvPp)j@El2Z(zcz~aU#bsutXX4`3HEk93=mVFp(@e{(Z3xT<O01NPS!N34`@hnCz$13-7{pkNDl*nM-CUI+8h@kdIWzVSG|VWEC#i8O7=LgB;`3toSV7sJh5JrAyYyYbL(i33S3~~nt}hs_Zea>Z%VV;l8YaqN~5Ac!RuNhsk4FTRn;s(!6i2UK;)m?BEZax=i%8$@|BQVH?tkGjhgr_P<rmz{|7>~Re^n0l_aTW9(OD9zz&-u5{Jhc4CYmS*!e~oELUGk77N19z!<3VZhT6cKhjx``0;_-(n}e91?<Nn&SF-gg?gO!xQ;$XP=OV7e8deKPh=Z>nn{Ih*YAPrTx%jcPUq)E33NAd2?7`pVPe!A03r*4NOcyhpyFhan1DRTP^V)aL;}!R26$g|)xa9(<CWNDp+|RI`=riTV|#33Be((j`yO41&iCsAj}wL+_~wIz$r8#r!4U7uC6!dMOF9H;QJp&-ogx<zLZ*1W0|(lrm1Juf=rUtrH@O#HLzYYCkF5CSxte1^g_?qD7EES$zE)vgKoIj56v!~5q8{C%R#c2f9NI2q-jbh)(TR2p-4<!pFbVL0wt;iQGr;Js31zBSMc~CCD&+Pxus;Z&a1IxBM%<LYJ14yJCkhm`k5R*z^sNF486MsIsTbTWgcF*2rI$zTa>}HCb~Brm3gtf0eAIlzCrw*wIi|i?nT=WSAwoZ)3JuR0{N*$?z%4H3dMhTY$0AdjuffCmF}T`$Ex_%;Moap-+Dnl(QZdd^PW-m<L`n+~fv%02Mq|azXtCD0NFfPK`R=6m)<AnWtANP<IpZr>{osbx&wgt;&j5^pvoAw!h-HK3bU&J6nnI1=lk<frv#EmRpR51?I~h{Et1NWt^$0O2AjwH?d9X}tR5qX_4yfvC`6bBdr&(gDO|TeJW-n0GACt~og{7XpFsm}Hza}(BR%G}1&3lcc^<%X8BA}o0;0WEZ+JPh2)@33_VJdyP^(|R9vNv#Am`EDv@#(7P3h>w&RZ)m*kEe2R4TBxfumkj%P7vb|7;ZT1U^HA$d9d`@G@=-+U86j%<x%C>A+;ya@%NqDP#qmlTR;b-rQJeK7Oq3+UblVa^D0GCz{#y}ML3e3wpAiT^$3;ev^no!sbjsXD|(dfmbIla{?+d~pGpncPZ!&2S+?5LIWpNjz2WxXP8dyk(j|~O4YOX*i%s)km06NjcjW+fs9e^z;){J<K}MpI#0FdSM`I*0>()>FX_n$^<z(p|B?($WHIx=c2~?m=yaW&fRwAeoauRo~bQh*g%EuC}D&%DHs+QXifYuCADM`5C3b#pGyuiRn=D_VwE#FRuBwfQs7ul+exf;Blo^GOcxGu5!tW~lx-SFAe245?>;O{EjM`6DAsTdG26>p_f80rQ0ZqS*KR~ItD5gAp~fro*laeq9D-r-{%=xJf>9LMs7?%8x*e%`?<-|oE1BIsPa-*ebFQ8&%vIT$56RGNersIkK^54b?86Mu^te`skI@($A*it#Jn!NZ!{j37cK8ds6pq7CnnLraqt5&?*y2|CvLyD&T%C9UlQnK$ux7gbOr8a7HYKrmeT;h+~NI$hA%i??SXEb#;k2wKcf5nkQ9H2=!abWr)7ZKA00Y;$oKhI93q&r}N5FYqNUt>>;%4p!u?y38zqv#;nXDqZgK!F6cGG{MvznNI}tct}Bxk5-%B^?fRnn@}rnL)6Gy1~`SGB5=h}U*Z0}()XsNOPgk)a|}*qdsz>?0q4)a2yC%i8=F4rR-TpC67$tki?Gj;tVu$yC0MxG1v!LY*m{{<c8_(})3<~D%1~hvNaq~>oSBsnyK?T@M5p0XM|p#obmTg<Or2X<_&yswno180DNdI0c;{GG5c!O3_8uBNT=?iM*1;rHfyOqX4;>Kj1X!R13E=2U$pO{8pd96dk|(<)o{gz!IN-bFxIP<}J5LL4j8dXAt}%%k1Ok^l96{j5(pUCExzeNaG$VMJR6gX*h@XF4=hHj~)p=EEzo6{tx|1FtXP30;Jcvk%HO$b)5(&cPttPo#`2~n2$?uwZ5!!~#sh`ThG<E06t&ooi=nT=E3(t}+=Cqxs&SI`^laa>@P}T#uL;1c@Ki(nG4)}S6<{Z?z$XCW(Z)*GqgX?C(oVwGYgoj{)IGcN@EnGempLcRNL!G9xJvtyXYX{8g<Bjbz{jQ<c+%eXkRPmi*hl2bAa!9Yc#(({$-QOs`UiT-Eaj0KI(ssZkAXXG!+?!fNm}QXLU*WXzFAhB0O`pPrV2@-bE0Fc^*VC-gCpy;RV1C@3N&Zy<N?+LsX>%7Vn?%J@tfn^Lg^KQ|vBoi|V4+Mx>$}iJ(1cQi*+VP*&*J>8LXPOY1zosR_(G-bvh}4xaqNvm>4APTk{L0eTsj*c&hz@#A-FH$on*^+OstmG>^){BU+;|%(#R!)B+)Vmt}V|UNhEgqqgf0dU<wyTyjn(^pe9$#<`pj^LUs7%;j^#EK&UeWHDzybE#pbq)uYt0eMv(&3VmGP>C@0HK(pUJeKy7;-1QUS&4CSi5x1e+4oWPmiJ2nOEHd%d>|zz~hfd$iuuNK%h3sk=<LCBQd5no1{<#$`hBELKHjP`qzsahxLV(U_ZP*2Xp>np*vaBRI%%CLF=7IGN%6@2!)7mM1_(o3qDo>-w9f-doInSp&5WOQ4tfck^f9i#FU2El9)^tb8)^wODdD#ms5EMCC_461gSZ~lFxtLPwjNBg_Hj!IZIxHM;1Uh-)Ks^v?MAQZV00062BLDz6$}AeDR_I?ti`N45YtcU((p~eMcX)y-K>xL5b1S=dN*VdRX_HI@SO5SV1PlVw1M~wB1Zy&oAkr53F{d;sTKtCqm2NKh1lLouAeB;~UlQ@25faT02FWI0vm_xr9m<@&I!&t$U7Zg!r+P$|)FPu0Q~-ABK09SB0>jju8gt^=rLHWNM~6b`aApIgI*_VD5{zkLXdo~|6BOyuVd>G}mY_MXoMmX5oX)DFvyWwBYH)b2XM@>*X(T2H0htC4pwXAEUBb6^?cMrdBg+;ek$%nn68gD&iN}Ym?X9x4*cwOzNB7uk>{`lp=a8YhK-#~-*O0xr=<u7p#hD=s?$2$%_6`pe74hyc0d{QJSS4JDap^)N5;;nTuc5~m^_^u@rr~3fm0KX<bic>i+IH`mL2iDYsb97w-kwL+Y8ZJ>sRi`8)t4KWZd`Awjy32du8kJ}MeZ%o3+!xIz)tDnMM#vy=e&CxD73=uCXL2F2*g1Wn*SjX7vDwnJ@!5>ujQiuMMVVE8`u@}=g!bMFc9Hu4f<@s8=Q~3`$4%;KQgy7jzpk@rE}H}g}7IQ5x&*1ARZ5d1o57&$D%MGjERd7$j>E13H0cWUv#Y_jQt%WJBI!I&^6@8+>Ltyh=9ep_uhVd?EU}j+&OkHZdCt$wY;S456*Q%a{b>AcIu%@@G^}+L!>wrUV+;h#7D!WLgMx|TDus5l8EFVgx^^N6v0!?$8=Z-5k;u8LR@677qVl`y=%@n7yDIn$)Zb-YZe(dh$Y?8*tzLotHX3aa70A@>>g?8kDDE~Yi?dEand>G-#*HQJbMj($*w-)?~aEEB0jXF-CiWZ3;t~BYZn{yYM=8$HY<fqidjdl#de^jhq~A-PAB4YDC~PWJ7_{o6vadw)xl605r%@McCqfYgeZajpfBae6kLwnukhTlWxwZ7@c7&_;F|rJx4E_R1Sb)QP%%OwLS%zn7RHy)t3lGwTl~m6N*K2Eb%@6ef$f|-NWeBf_l}+H$i4E}cQ;<=3*PZzuWOKRubpLF3Vk+E7tOhgjo1x?4Ph|KP}HoVOUVB0L0%FEaqc2Zck=&R$+%CwMwrE{>A<}4Wp^79x*(AsS)^=H1QHkivdYYxm28iYSwf!QH_(8tv48{DyubIgax;aFalu`oHaiT@H-bhOq1^Vk(Y=n)*EO9$`~3(#ammNY{PeeVj34_kd~QuLZjFb;?4FD?>FqZDdTnyTi*o(FPJjwhKKWQPBwKcLaj|sg6i4@G{LZ}Fj+=Uv+7I9Rd;RfSBj97tD<iwt8yR-{bB7-3hFNyFcHv6QJLFA!WRRD8dsQhGGbIAg4$Yj}fOEI9pGvoKKW@8Q_y%2kuiM*wtBvlNd(tWJLE{09{f$cjDRr_j={1RBWj_c>C{{Y=l<E2MRIv&Q3Vi_-z2@+DxP%M*TFV3pluUO$Bi>^NiNyV<R6lL*JR#1k&Op(Hip^$gXB1~9%IwT?rZM-!vHx#qrl)CPe6Qtu^VR1CT}Lwbq!?MfbYBuiCwbLz<E5@pO5VpVqCB~tqo9cTRcwur*D=4sf|UNQy%qd5N1@K;cA|&~^&TT~VS!h+bStB;m+UdRK>jFWril{8#!5Dp&0pzvuRql$hM~Tv(nX+jXCCp~AV0YfW8<`M7182HmTt_9CGRssv^ydq5W*h09cu=prIf&kM;M|lHWjG_@i4;Z?_B$T!|3a<wevG5nR@R`@d&W;&WMo*-M@l-`7t9Qfft;=7=bheh(sYmC!gc*C!a$e?#Bi*4w@S{K!5=vt~J=j_T;m>ZRy}f37OxUA8tSQ=qtL5@i|u);X3F}n-n3PHg3;F5#B&gE}H=TIfn0_bdMF}muYZ4kP=Z5b#p8jZQl14VTqncBqXFad#Dad=kE1t#A1((ySw*A6ic>V>AaeVeKot_AB5$zN#X(nUs@SE8|EfxEF^krG?Wd4ldgFl=-M@jT#zkal<y80*4nNF{rZ5adu+A0)MoQfUj}+uGLmAMDJ|5fd%>fT5*5Z4BV^s?3;kSuUmWzF)vQ45`Qfhia;wBbr2in53`RWNvmP02q$<9Dn1Xz<OE>W%)g}}-G?O$eT_VVAK8?<@!8J5ABxoAG?f1UFQKLDC@VAr^*a{5WlyvNN4I%BlQT?q%(g}|7axWocDqtZiabQ6&mkT8IiiogG29?>&>zMVq-dAbU@-v~RP$ow=+fFVMzP&toH!~;<DEq!$>lRs5!9*}SRZsFq<j1a;6QR(=tOj8@vI?jI+zPB!8+oDxtRiZME*umEHZm!b9kZ!5zr*G{Q6`T8f@CNd`Yv9S5mFZ%xwVM_!NjYT>*1;C`RG8F`!OmfpLFnfkGLO<kYk$B8{t7BD`Dq|_k?%bTfgK$LgByyvCs1;G)>-5<srkNK{Fm0?0lH9v0^am5=}rVBk2TWP3#j<khzhCG^~^vivV;Xwps7BOeWr&=b@ObQ7q0Zip^-kQkKD9BGjBzrpuZhkOJoOAS5_&Jp8l-;L(gZ6M)_)`p-a-fKaNN&1S<>1+)_rEU};|;m{5Q(bHrdQAZXQ4^!R5I@F~U4T_cA5{K!yg0i4t(_}KW{Z60@&BI}}H3x>2+W9=vBR#z5d`OSS4Qq1!oP!M?1coPU>Z)#I*|6&&7(m1+F{>CY*RKu-ngQRG$T(u)csd#L5gna1A07^e!Adyl7eB{k^|BUsbhb4|9mtV%I$p3KY5-+0aL|L<z_Xj(tW{BquU;VxjC0Mq;_YU3HWPN1BO{p4`9De=ilx}r=|l=C&N{SV@n98%23uHc#WE)X78?oz69fi}lD-qQ3mb&&l4oP*9+5tu6b*+6<!&WE3=9UQX+IVTiw)FJ<;I}ZB(^GZsmeN3)@Di;3SpRn34(Vzoz6NZ@<}x(>Payt;wfs=)1B3wj<!<ftZwBC!6x#x@M(Km9NBT15JYYm${m8^?$Ctr&1T~m>z(zf+G-dNNa^arI4;q{&gW3O)PyNO$e62950*{0Mo^?4J?SobchCcMJ{Hqq@>~-Ohlz={6Ac9m0j1GElU@vEDHM})k#Vs*5lP052}3hxJk=TZT93%2hH@0Nre<QzsbIkZ6qZrSTGOF}fMy%2u)Xhg&`91`aVS`cvlK)X1&xk+#3t05xGe(1oD>HK3~O`FmMj~y>kXHe!Fq$0zTAf9U`_-Eiyl}sI3!DEGb`E0l3A-tnI=lJntU&Z^Eeolzl`s-suucig`9EbVL+G-GMm}RBI)4)K@vZ7wW%7-EpSMsXV617nlC7wPHYTg;;AB@#?c3A{mN27$v_qcc7iYprfG7_0s2@t&+hC_f^O!_IXj)svZFc69E&!V+G958L<g2E5GUwm2imj{K!NsHvJ6BjFs(ffY)Wod5C%<7LDrPn**B+i&|@Jm?1TcqCkr+V5F9Kt84{S1hMj<D9CjfBF;YAQMJ7YZSZuSde6js|um6LL;qtCz)>jSh1pbfAtsx1|5bn-0R_*T^qTub^J%lov9nC_T8zPyZgS^n~vbEgrOvk3~pSgtmP(;pbDd=rnzqTE7@A;FFHB0#|!~C3iH74GZR(5u_C>P00z5mBvYwu>cb}`Ur_kI`u-$l?-cR@eLAZ#qY21{!lVF5VsXoDy?%M6F6_jAG_8E1oM&IBHi6acdDSpQ?3KmiO88O(<49NGD=@7wPO9GrK{2%mi3#mW0Z!_07SFei;cLE$63;0rA!5aREl|4R~Ff&!$qbNP{>w|B9<#t%0@4w@(ujb&=q|B;_;%%wNiF*1G*HU?pdp8y{u9Q0$B5x$oGV&j9UfW*Wmb{Ds=Tl>D)>o~qUZ~uCey!^?1jp(mA#|;9s#qV9W1O%Xv&{)6#k_Je2_?V$=7+u3-^p5<NdnciLb`ph1bKZ;}+lTF-h&#pynX+TCB`kd8h5T#XJNKMHN;(NuRYt64K<OOv5a$nFT#e{=*PM5?Md!X<W$jX5(WKm0q0Iw}11U6DX?U4Yl-W`m(J4E1e8$srMrVKNv<q31A08gpcw5EToE`rS`L(v$(pn|sJDPZS=wP6UP6I-579yJZ{!wcM@gtMbR5VhN#EDFw2i86-!P-X;HY0&!xlx|y4K~O*wwhojn3!dbfC9BPJ8g25qDrU2SQzhBR8+*MqM}tMS`98}s!e#<se9R-E|<0$m&Q^Wjjgs>XU&W^Q(^^@gF_WqAS4A6j|^{{yxF#4YA+-%7K3TZs8AMTJwTy!)^gT^3_=q$o5kt1r0czuVA5nXBLOMxhhktzTo_!Q%WQDTxHK-8%hS*Ulabl&WHPFYK^Q1EUh1NCUKnL)T&HMg1|kE3KrLMRT4iZgCc}6uG7IMOJPmD!1BxClRr&y%8BK8UIMxtm0F9;@zZV<^s`~(Iu!q^1&&AG*eYDegfF=hs!B{-~G=?_*ocr*EH7gq{giFTd^0b44g(7J3gLSjiIa{j_C}7*;nSpq;_h~#BprPvgPvmd>Xz6M3f!Z4TLq6!i%-Ca6UUF=y``MD775({V@S*+Mqj~LiN7jnfIqA(uf#{$l8_hKVhb=qzdNiJ?4K{C&NEZ}Aj*nk+C$)Rbq{>znTo(3%qQ}&W565t+s@uj)6|_D&qP3ldmjF!-o<}9L(MN7)hmuM*-t)};OR`z*vZhmH{^D;te5i{LUC`Gff@x`FjvGU(VMY*C`ppKE1}~~q=JOagOX|>!5X9yr*Ry)?;S9a22S)Wdg_#fQ{m@3Iad{MSC{(c=o=QXSju~b0e3lvx4F_Jpz-)u&biaV2nk5R<Fsfyw1`dq{KG9izOh6KesUO7Vp+q8xS{<(i3!>Q@C6$_E#Y)vh6s<*mX!Mz+`=n<R(`iyrG&ia<#kFhdR3^=&svz}TX*Q}<)@r8PiqtX|uu6uqo5{?|lgVT<YdZ~`hQ}h!m^ht=i;7TEO$ZFn+Bt1zv0A5bbV5rpY|c)FdboIWRUeiGiXH?+)TXk4RxK9KCzHu!o{Qb)$pUkM#~z!U)Nts3Y@|-m1WE(t$%s=mY&Oo;y-L-_R-^90N5j%*j>js#W25V`Zn%cTC@t~<Q;i=rR|{p_KlCw3nhn@a4fXz>^NQ>_kUN~t`=eoXHDsLLR%xxZ<|d1ej)leM5n-Mg^oyff!xddv?8H~;v@la<T5*~jGEbvfJ|>|FnWT!%W<WFe=tM{jtkHNN8Z;UV+y1c=Wu{a%R*oB*&r%Koz)O9!`+%P3`G-tG${lOh?Cnn&9tNKIOa%?#LU52m<RcFvr2;Q-guWn~ZG-1xH504@63A^gf_42D9nJ#AQ~FjA0`%Z%Y%CL5aV-90k_<gaTHqkpHrSec^h6OD=C4DbIkDELgtr++<A5HcFaRJP5l-accr+U4fgX7ul)=ao3(&;J!D2Wn1yu~qNP~<4WduZE1^@&B0Jf+IAebbNkVH9%qu+Hk!|-=JC`s0otuB+o+?6*f7PTq@uaer3J3o&G!eo~Wc{mwh_QcYr@m5|GcTA%n*ojom8bJ#T*99ZQ85{wQqVfsJ62A0DVO%$*CuSB5%pwV0qxiYJmfF(7s{12&uSAJVu``}9MQeJHqrXkB9S0s=VNu$o*)djp5F5P^28xPaNbn<e3^tZIZw@UWRlQ6_8k9(TpN@Q^Z4at07>FSdM%X5{62!6Hq9TZgP;15Q-wZGE&6`%H^tV)bA(^P1ocM24gc6tgG;4Jze<c=A_iMWquBn*Slmzw5K<J2d#ay}$G2=cJ$|MTtOVOECvJ;r%W)^qmTxxVqH>Vd}PZ2u;L6vS@%VrTyAC}O&v%Mj(xv@r5c|EcSu!731jbJt{X{)e;fyUPYpTN0sfuZ>$I3LQ_k%nQCGpeu{V*D`gIb%o$_Po%86>tVY%&<@UuotK_@v0!wpq`WFCr%pQwk30ccxPMDajhqDC_cc%@DGnaQM|8kBrMLc+UpN~RuuX%9wc{r!s(EbFZYuf=6>Bh4Ng|z;i#mlQ{B{Xsiw;jfnntH@3cg_kyFDd0tMHTeXw#hBn~an;Tq^l=;Io=k8+oVAR4XAY~=im4rvo?ZIH%|<S=0(NXM;HNrgK+4XT37HGG^WQB^izWWGv9=P$geIP1|LcgI``NYlI<aK#Pv7B(~G19glyhI|X0ab2aE+-94^3{Bpwu^|gC6BO_~xMu3yaT-N}xx<j}*=j3z`FB{b^vb|6phV;fQpc-=k+<`MY1-}l5TeiR{Ga_Ky!sGngt2sO`OgF|&m2NWY_kU5?zD6GFBlL(?)Fazy~|!NGwj|f7_t&EJh$bg@Ve<}e^}gN6ac!*DhV(0y?MEfyGME`k%*S<&S4n@+L`Uj!H+VRtY*ZrmQi>kkYuPz4kmrsXl^V+DPD-znMoX207uYiT!IbHevTxk&IK*`;yN2AJ6|0}wYn<95rzY*i^o;2_R#ogT6yjqzvuGoo54NM&NX0_Q#N{J|D!yAf@ccVkY9w~%drsq9M3ajSKvaNJI-L2zGfb%?>+UrdtI8IF<>hjG`jTcdw}w2?`4VBSg1a&HX)jz92!gSbFEgK7w_}FHPqQQX%T03F7_#O`@|#n2ZMiFOi%%L^f#5R;TXW4HaV7^&f*BcTEzmemHxPbvO%i@u?J+wxh;oM+pPwiN(1c*Zi#qi!+zhU9;}GUa(vM0OP7lxDr=BZveh-nVIeaA?y{Yh^#IQrB=At#17zCoZI|78(}Q3iI#b(~-TitNd{1{|Rs4#;6chNBB_bBt;JMjD<@{j3K8i`SCXw3%)lCH8VN{^obU}*(6H3FS3u;~L*@LLx5*{=jRQfcup&5rju9gB!OkrgI4H?P;P+f7l>)&cHBStI8FH0*~mqUsX9$a^j<WIn5;$i`$v>QSh<#i_2cB{O)r^L|?y>ZE=GjVUr3Dnr;4jp>|fz71D*Qu|#NVUG=uS*m#Li=vUgtqWVVYW2_3};z*srxNucXhX6yim5$R&0kT6DfdJ^SebZ(+FI&hO2NxawT@`Xt{k|f1aIK+FxMk?aVYN0!=eC^&+Mb$RC6u7u#d@Mx}T86=9(J5M-F<<jz3QrkCnRK<N<P#0ibE<TZE6w$>>-iljXh*L~NJ6r3MZAGRP`vBGLrtlWl)v<&s%UUD8c2q`Kj*aok!r9glV8M+bHmuA+4Z5*+(Bhj_!DMgdso2Wd<TvV|)goRNcVY_+5ihdQ)7%`$m(yL&suIyLxZ)deoEC8}X(-$Fj6b#|AJplM$-P2I0OuiMq$!I!8OW{0c4_%$?Q(ZNt#5|9&0xKrIVyUkIVi?csva)bG77#hh66IxiWmsGGVsn(M1gvqC%M$`E8fo<!?Gtg>EYt9=sw*c<tn(%)N%tdh)~CTd1xa1e2BDEc<A;WZY^sdRGtj%4a9szaEm$ogXqj<HBV9}C`$tWg+x($4@ePR=$tL+$F2%P&-4I2akSZAdGgx#|yb_Xn)`*0R63CCsc~@=JNyr6kSqbh^=?|NfoSc?7T_edL5B#EFMa9e@r9yQX$n^<})vyhm4cQDaC7vcQud)Y;*{GibG2um+jo8DQZnBU7d<Ozd(2nOx=CfKOhm?&~qq3xB=A^-cZLfF6Nv=^}>}Ud3gzAtJWKH=`H+wV79mY&O?UxWUj{>slb&PUB0K2|2{eR@&HZ=F1p3s5`O9K@7CB!L&=w(+BBYXmqUxXbVmX{F_kNCBZh*h+^Zc$3A@Jrn+zM-o{JI@akz-t{|@{Z$WQS%Hk%k>gxXP-sYVvpRH0+S)S11ZOx@y>TW>XCf&J3kghCm-O(f5?E1amf<@!<K7(Vlv65fibBiXwmx}@uV7JgHwd=WJooXKZPBUMS;lP#vU_^>SfJcTqO1(Z>c#8g?GBjuvV&kv1v1DYY1?4McBvilro0<Ja8Xhu0B<XCk52UWP>xvH#z%yMBVN!<_X&FwF{rb;2))-wx=tfv=v`&cD0+eA`_QoVxB9I>1Niz;2sf~fV$xb3w2UI6v8zp1)qA4KnXr|Ofnq1Lx2=$e7AHM)=pn1g_j6|pP3ju76c?<UuG)c8yaL()=8&^EI9WR;}eST42cE(z`@U{wR&Wr*BI0RHdMpl9YOA!r^L$5KY|g4p0MRe3NPAggL#9Y!-Cjx<5?BUTQg#PL^rrOMhjs(5V|}0vwrU5^`&zPq7mIDdhxHqemRQ|0ra`uWyx6n()X2Q?lLxGaZ3<-VFMdym5-7<B0QWO=z0jtCWP`oIz8>2RQXf3HF=YyK%p}w9R!tnyyu}RAcXPT#&!}GGZcB>oLwEI4t&|1^ZRUa2PC@%E!Huw66duNP(Nb3pW1y590wh=yAEku;SRA+Rwx^wrIjU}`RLo3cYd-gKrF4v^02w!H;lhL4F*{jA<OOBQLP2D=?8mhNtU7Y1o%1lcCkp4*aqnBAnM&MkE!yl=*XIBsOJ7Cq|5j{1EfglmqHMWL?=Gm-=?t~fdF_3&eV(F>9Hf52o*TqU*qxl<WaDy%r&+r>aw52vgRx_u%EzNgZ+**K0kW2iz>5(6I9ac5s4nBV8D{jhh;Mp&Kk!Ujf$LryJRQAu5cG#v+#F_T7K@ROA(NnHhpLSJY3H?beL&5#~<4y7D&0s9)QEsMaoqGOobH%Vgex{R0k}|^KNBHs=mc1RIFjlOi_F?oS(dt6XxHou2v(T!5Kv}Zf7DK*QA6+o~~=Li?p~v({$WFPo^pErfiAs1OL={RkBx95JNU|o~>0uuPDX0x1$oHbSTQjV}{(wNVJ-aKH;_5mKK=6l)aF?0KFLpjvM+hiK*L0+ZyPQQY0H$uxNh}ANz5z;MvltL}2;XP#U?+wMQwv-^Jbvn`73sg$l_$=wK-~JXqs(l#9ouK8+oVvPJm$M^nU4th#!Z(VMfg?^H88tsL^4%sB9pHE98rG2AS_L9<2$S3)(DB;1=6lWv#N3rD4X_8D_2IP4C~DUet}4M~E%@V3lea`P)L>G@|1Djg`ZG&i}2HoVS%%sCngZOw0UR^|KVo}Ld2i;z6G=@;t=?qw;=x>nSIOqX*o{VNZ`-JMrOSY3b^f4q0c&UOoK&R_YHZ+cAjYjg>gdB}XH&B%RF4An?vEw&h92-og^HJ|j2=^#aNGjH=?76}J>*uMD&q-g*=ATM~vtdL@~GB#X{{U@sA)&Z*5fZmZ!Y3-nV@24jX;WKYV_O7&KTfFRCWCF<8hSz>+qfT^mc8OG#-y4c1CMt+A-%!B9G=F3o=q=!eDMjA_vg|ekb^4p&IUU^+FaAqVWMk1k_0}l2ZqgRn)tD`#iivGfP74l82T{6$+<Y+dX1ICcHwxjw$CPout&oAJc^Idt>YPRMMi8PBD7js<S8}>M${*DM{*pt%3G<q<CcDOfQUGZBL9!z$R+JJWgz=96HcD1LWl0g+n<&)GKJ@LsN#vpG6HEfJ<{c*@#uV)62k|sy8a+QfKNos$x9BBfE;Frwb&Bk~CL-=5JDOS=0z0}JEU{7F4CuWrCT>{+D~=#lI(B~W-P;A=f|Ty>ILIA<2=;~EF2C9ThuSJ$=&+IHB-<nZy+;~KD&mDc4zIPHx%hU~&lC`sO8{BOG*$0eRn%dJXM*ipUq?6Aj%R1&AjLkcn7oETI15Ip9_RUo`}C0CiXZS6E9Y1<7Y|)-6zG3$rY0ZYkMyqxiDhYe@r5Glt7>nLNotfOl`%81cG<K@tuIc?c@%grYJj~B<5YfDdw;*ryTR%SQ_3&l`9-CmRqXtkN8R=%aLcRI2xw${_ngGX;j1-C>QSt{9lmux8*fD$6`Pq_IhuK5t~x3s5AY59pL8ZCeG~_$F4l3Mnq#BmGmL4*xet|Ze~5)DW9eh5vH2h1Bi%h|Cvn0paVKG7Cw^#n23m}PCBGOg;FpJmXBe0{Tls%kOGe-vaCO?AN-0jF2Pp^6-wVEEN_m57t-Y`FH!uQHbpq?^0NpUtTFY5pQPc|qap9i|7BzMJ6GAZs3^Xq_Og31q-*UN)F=Qt8Yij?{vH)rou_iJz^bJ+U0lJdt9R%%`9?YL0&4aGwYG>*Ju5&^8kHZntu6at68Hj*pq5DW#%LzNS65hTD6MgMay&xBEVk>g(lpi(D!;mCmI>XRir^|~3WHBd753mH(_is&xBXaI=ox!=lU{n5x!y$ab1edv$=RcpZ&1Eyu$sL0sm{=>IO=^`<({EW&8ZtAv`9inrDP+4FZ7|o6tp-43=teAiOh|*r0xxf3NN((5nqY_+E5Awgdw}#<1|}}(G5WkDMO)7LsA5QV(TJstK7H)PNI+!g2}GIwNHQ2g;Gh+-Ef1O|AM{Y2IUQyx*1_(eR4d#16b8u?c*<ifKzcVx1NuvYpy@~l^A&?r5^lxro*lw*>_~OW@pR(+<-QhRxS)Pu@%Sl9R95N<FtkS^zL~s;M9Lj-CbePRzjAVBYsh4-$kGEg(ryC6<gQT>0TdAsDIkPd7~t#|n7l&E$GJYL$8jTL+oCv$FwCin=Y2iakQZx&6J8-sLMnGLiurT)`AQ%8M5po3r7OhYB626oW{!dZJMbYPFvdvbhJYc2HUP*B0vuAdm$|&5qm?J986q0vZfvSK$@jb?JOMN-6dFi3B6g;m{{Yoqyo`jL+`O|<tv~fbtvjI>u<q%ySW?FXoWE_u|DfGvGa|RtT-=jr7}En5zBm0f;TaqL>PwTv+Wmg!317=qYr0cwkl`|eHO9#N*X(3q_1r@3OiTYv0WG*TSRaM8K8|WYOH-n&ESCc~WFtB18l1>glKG`oag_ekV%C}5767&ZuLxr(ZLFO0G2di}00|SUqhnfn8}kc?PeC*Qs{j=D=BYol@SsA<Px@{y7su-QkZ-*$)W0d82<*d#H4_I4Z9E-o>rHTrVc`}mq|2icK%(Tpq#^+(yrB(KJR!mFv5A*Ni}y5B#LM+mEL0ntu%(+oW$Ovy6pt83>;|YY<4|yjOh9hsc0`j3<jF&34RYDRJ3|V2TL8`+wv+`DH{BtE;FVB4tw8!Z-M6r5G^!G+Idy9e`>+Pt0AucbE;+Y6i`Y^iC%n#?8q}W)j7je?2os}JV;CT8dDL+(v{=e^itP`!J+OWiyemPO!-$|OrcbPL`2bGo$1ztoX*;Hqg7|q^zBYBf6vv)SZy#AUYTScw3&gqQJme}@TGVU>IyG6Jf2p)*7<*yxHA06px4IBJbPNg9&a@?cIWI6XJ_37oc+?*C4!m=5_ZbWwL)y2yW#t~j5(~J#Dj|m}0nxMIX{D6S0dH<r@9GEU^&>wrE~MSCYyG1yOyCHJa52!Dm5cRJ&K+RwX8O3+Lmk{y4GtL9k=?Z?1Ly)SBOa;}s;Bzs2*X{E7cj?_!`17d-5bp*Q5`t_QOaTAEe-d1((@FQi3`?_g&^u$2~Fg$Qxl=BP8d-6Ysf_>sbN~F=%d&#saIWFkek6`G7ErG`({|t8v)J^l?g3yYk~ZfgEpSh$Vs!Pn|Ce-UVgpu9>vtx&-b9>Hs7@lOM~NbG69B!9Nne7NQn#h#X=;r&XVS%I6DNmI$yMDA4M`9gKL}aWCB_loWB0*kGe#un=UIjF_8J<Yj`pPI%;?#T>{sIbJZooEq{Tst&4e{H^UB&$3SCNU`MfY+y{!&sR~&{TOag?!@4Pw(y(&Lw?n;%8ZVZ5Lgz)W#a|5}&A)-)YxySDA-OqrA*`YE2AgNnY?W@LwWi&DN&8gf)&UF)9NZPEc#Mej`adFBRTejjb%Lw6?kC4hhRQ9M`HQl%6o!(ndf>4hD*~68qes!cw4`xrs+6lLYo?e9xlTS+Gej&)T)T%siNi$S=CzhNOs-4kg;;H#Mbex3GmTzy|K{tSJK(a$CCNx>(qu0+TW#t;0uZ_kfyOPbR`ji^V6)pZmu#UkVH5Kf%<vGl_PM8w+_=LXe6aPJa`a7^Sa{!A>r(cYnX*bZodiZ^eSu<9;PjtPzjv+xcmUH`5;C_2lTue}s(g>-f5y&vB<i09=qw#Fkl`u79w+TEy8~~!mQoBv5Wp0vGR^2b#NpdZAEu&A|KQ0sA^%2cu6)LYX1CLRJDot`D(wM3tGD*PViF8$fzRp-S&rQf+uUfS+eT{$AeF4KW!HT3u{|Ns2h1H8FD+5A<1fopi*b6Q^VI_6chWktp-~7z(SvPSjoq<Ajzt%7gP3}t)L#{GoPc9`2yN#7eFhB1-r!4N{kO59B?GS3{FTf<T4*S2wD|H!s3Rr;hb<SvEjUL{Z-;1vfL>BBL#X!I2*&~zmA}>?+_4Z?p<M$}=zUnZh&m&n`=5V<KEVOgV_4|jd+ByU%4QN;CoON?LG3c(EUtdk>EcM-D01&gFqa6)uTdB69~*uD8ZC!8_W&F-jt4p|X>-{a*@+}dfZ_hgWe@WdU^jgGu|}W}HjEf)sApmw0al`{I|-Y=C4O9blB@VOTnFf61BHF`S*Rzx$x)Df_^GPew;#zo?|hRgAgDMwsb%gMTCX>f>xI&uG_mQ&G+>7sA0dkn^g%&(p)*xw_O6$T<<$z8yPYjCHtaS%#(P47zhJxHM^B$fE^+y0M<W5w$O&8f$=!Y6E6Jz<Rna)Py)N#dEgI24)zGQ0$}nQKR&rlL>j4`umwmjxR!3<+$8=K6+UJCw1?Bos@cdYgkI>j51-3(St5RXBLH20k0qhTVvB81V6D|$ZX$p9b^{5$JUHV3qhzrAGuo`XenVwck>q(kWmy2rQ4Lz!>`_zYSmi@WNWX+VUg#)=aJud@<7(5FFd3!MZGGsc`;1>CmsIwTBK#|9;REf&{Gtvx)OvXMlyq}TO**=d+s4`fX2~P;0yVY*th-N_nXT|Y?n-heHi;)Tw6q`0)JPd56$2_~}`XI72Rvn}M(<f*ov%H)yCKm;IKP*p_Ych<kz2C@*0)!$0+J?7!Nj{g(Nedu6KREt#Z~2@(RIVW{^iT%aMv9UKrG5=P7!MLSqjN5r2zVN%&87CSU+x6TLaK;GTmY`O=(lDhs3mp%`7L(&<Og&fD~!el`$os50+Q{q2s3iMKnH8w%0p#x$4cpOcu2+Xr7}Poa!1P+tC!lAn<Tn}A6<Si5I7**Ot}VBY(7-2t2syv(o%2`VNx7K*`OMgK0ldr|I0;`BV_S_Pts&SAOuMyLDqha`@=3*BRKFpLHCak)cEL~l{t6sauFqz{V6C#OB$N^5~8r>E#SrW>z{K%tk>c{$#+2NkgYAa3*@W=qC{E;^z(loBJnv}-1M*tzU!WWAr@{zwA1c})+2rakq~s}H-RfN3LMkOHYh`QzX0jm=IC^T$ustxLa6LJMF8l@<T=?_$OENp3OkFRwDn4lbKpw*LkR&~kQG=Wx%52N5{C84I3t02nw9u*<X|O@;XmX72ORgJaf4EZF)^4T|Bb3eZEEeU3;v31cGQQh!6i26veL<`Db1Op{*K+?kS-*>oQp~_7)aNUyT<+?^8eBLj+iEAs1JimWq3z9;+GPD#H(@#fSqsjW9r1Zq9}CJs{d}icK){JEaz0sN=;ItZL{|3Gl-)P^UaW;JOVE0zmE}Ab%Aae!n*YH*vIF!Q$Es?R^D+B5h(Pdhs&<5x(!L|vF0MH)zuuE#mmshPNlW-Fxyc6#3eo;`&r6T`Hq5tVyu&sjOCa7<aD1Xkz(mat`$KThdIG2)feBPWE!9m<gUcP?U%Nnu_pDf&Q#G`(mU6vUlaUl=8YTM@q^dWD<>^`@Uqy$2iYRd$RifQ0*xJAEsKt5kD~$y!Ij|kqGPbYRPDk@{rO>%>8bI2FiJGUc{Nt$=;{yWc7CG!1+HtPQy`V}NJH;}a4!*a0>^iPQ@`1Ab}Fw!vl0)2ZRTG(x5dex9^in)y(Y=ASX~#bQ8q_2C11E1^XZiT+N$bmBquPch#N-1(JH@VkEA|MJj^uHY$KSdy%x{4E>|u>1)*up^Tmzhtkn>9{J&CWn1Nw5E+*FikT_VVNAEDF^{2{kMj_LkZ~MVyIjxtf71i5{w+xo8ASDCNdWW@&hx8qN;Du7n1*$;-Qzla-Lv0u`SDoQq0fP_O)h)a-p|7(s%X=7J8oOWhTJr<RptZU>CRCsK@#fl=6;S9@>3Tz;OUt<8n}PQ2Z{f-t9bu|uB>pX){(ayKWh_*aAccrK8IhCyB(Azc53rf%nc{l#bz-%dKxcV`v^<6<@sE_f!mx`+ml(qv_GvxZHFU-t{dWlrjwLNpg+t8NV50g^-S>#<r^GzUFs%U~dBA;OU{m_Fs=X=1K@Jg3tpJ^CCK4k$9$<4Llj}j}Ir_Nx474oyW?!}F_obi^jGH?5r5Du!?600Oz|Jk#%maF-wL$eefbTDIcEDqRtX{kMztuR7dh256u)^%y406JU-lKzjWOnZj$;7^ln0!~pVbwvsCNfiE_G2bcb8v8Krm@Hk!G!f6Hg1~3x=eFcpngd%m*%igoh(r)CbN6h9O<Dx-^qMo4}Fb)i>S5p9+Hj~yr+Q5vOPsvV)Fdx*(|W1v4UIFAViyVP2HrSp=8ti`>yG7khu1X>J;aT;2x2cpQnp{{PG<8-G{6@CLF~pEi036QGh_kfl)s(+N-xJJU*e6Es1;uP{fggqF`;8e@6)L3%3Y;FMOtksOyL^Ge+v2(;(}2DxYPlarqj^7QM%Fxy%vl_GY(`n2RpIA&GE-9}x`^wE!;@v9z8p*wm-of<aTEq!%wtxN)_Dr$G^VI6@PKhrH5;Q81W*ird}K|InoDPWg0Mg{0QDq{a+F?FE)%$U2yOn~*-Jxg^sM7*ER<U)3!Cme6Sw8u+l;XUG+)<69wB1SpZhm81$nx2n$eA%74bPqA|*W)%XdDf_|1pszI@{TK%E>U56-xtnI^2It}kn!qoZMUY=}f%Yr%vKC;Ofd7`nLakX8LRVolM=L9^R&qfPwB=J&{oSrd@k8Xtw=y;)B2|hKd~4*$qy%hDkTmm0&`iVrJWCKgUgfqSV<fc)zG_ZiG+}0f2F8CNkm3<v!`6d>z!#k7J;vjcafQ+ML+WLPEKD983+t0E&jau(S1|<SK0GyB-^xS@X)djo+U71sXqc!ZmZMi0d7lRHeKd&ofaAZ(9&^xPLVy57a%^5sSWOUN3#ppXR3?>r-GTV30m4d}``q^xc~umfMXTAsZ6FU}ILDKIp7RGazq&%#VwJ8UhPV+^o;G;_j-?d3Wez0FSFS&Cf=Gk&JL$^3!eN6<$lqTW8HkGRzvK*p=mO5YMoFvG;V$45X$gL~-pOEV(m~_gJNOd(p;Yj+2t)9Z5z9ue%^iFJntjkdbt2*ks^}Y-68DlO-T9Gbyl|F;i?D<%**GNyVG`3+sEDd)q%V~fv<qv4IGbVs`>Kc_tsI{Nb5q$y%M_8<#4=^xSA{{8noa)AY=QGK!GmUQ`7Xr{1lKEgP!pu%-@0n_mSof=xbq&Tp0l(m72hoF=ChHju&Mp2Ff)d9y6yz3LIb>?h3}d37rx}FJhSH$|GVC?F9JXVZi?LPtbFl!4j&_*odfv!b))ml)h~VdjM5je|3|O(x?G15IKS*af!RBn66}n=MRaIOY^KlZ0&77YdwgwdTTdYJ-2U2^ND*BQ2!vgC3GPagm7j=YXlZeujL?)^{RX@)oRFd6hffx|A5(oKOJWq7?E&W34}h*Rk3RsAFhGR2f$_UQxqxIe=xCluhnOB<5&bRt!VEONbDuTk%|oJ0xSN4UMoy>%p5UJ#D{=||8q@-M4>#p4tps`*XR*muspwCP{uVXysdznQnR$avMxqw{$D4#01r>)pSB#kYgl}YVL#NmCu$n^#*gfR>I}<6{G%Lv$@U|#2Xm*8C@y}<Hdv0(?2S7kH8PpHdgp<nx5LwH_!=E^{&3+3)pqNJ>#=?+Wf&~fyM1*t=Ce5)d_A&7{i{6XYM5}B%oG!LH2nCR6`*1GZzVQO@611<gcS0v>v+2_XUoWko{k3L|c=KtX4MK{FjBD}MAvl)b{x{VZHKH4J83*TTUQ0BmW9n(4T9{C5fCq>={~vR#Ky<gca{5lmF4&m|&GJ$YR@05kB~{YhC-wLQg5GhbUR*a53egcLza<SfXT8Yu2X~hS{bDw5ynTijmzSe3zC<g1t!+G(<f$=ZKk9i><qc9Appa{~!Jdx9dW^YY(PL990a6e9Jc8gs@#xa@bwg6*woo%1D)HEm?iTq8yJ5MhfOO)l9ATF{+htsUJ(}~Ou*=#fvtal@$mz>@M@@Y4FChcIkA?bQATJ4v+5Iksv1YdhXOOYa!qu@{ck3tV5bHRL{;IT-76hAkStoMG8GwlCI+C=;?kj6Y0(`(Pg&@a3N%lro>>y0(K>`x`=#h+>GajQc!xAOe<#{lu(=rTr7Tsz^L3C-{ugzajC7E|==@hPB1SfMLE!Anbz|O}iZ_<YOf}O|UfNiDT=yWn73PNa7JWVL8zH|38k@t)>hG{ZqI<PDIW;-*Zmpw=YTGnD`KHapGl2_7Ir##GJ<g#$PyUcub-VFm(QxMoS>iydOOh3$7A*q$ra>;LkcxxiBar|XLU<lZB_}^N9L;#>+`tK1=W8tM(Y6YFPB&A>)hlQ%WGb8xW%nwPC4nS5P9V+>dbQnzEJQMjnn*48o$x(>~mcWtw)J~Ry7H3iAnNvY(_u9y%@xvaUIBtdOmT-S%>UZM9`i&pxBj^G8G6x8DCD3KqX2&|39{$gA1)wLn$0PO{bK}mMZY-1M*d2Gv_~KPq{l%%{I#H86B{ji7b&YPIx2T8n)p31t^2FP`b($$i=d1&y>U((-9+%LFU@S^5Ht=Xwq8KkUCjaT*rS<l$bVx<9$8hBp?KQm~3|Go5-hl4B7qBgP{i^F;-p71fI3iJ^F3B)DDq7(C7`PN-a+@N{ypU(&TX#GiEifhwEJ~Gsz?GpbPTqa^sJy3qTYkhtq|Rgr!nlNSM>tr1PRxjKyH}Ne2ZioI>)B?t7nXH6`R9HQLiQ69x?iFxACWjxVsf+x;EyY%^DQY5LsSM`d<$@5j)E|{YJP}CB4e2Zr6$AJ`!J>u!BNF~0XET%1pvZ!7_SNyCY`uH%hl4+)030PQ?T=9@ciCpU!*X};H?x6wPzYlL12izAWDr7Lrs;_BMbZ?>OiJh{J@<_9~Lb&L8y92M1d<k1W?v~k&xg{#hjE7DFd5V4;hdYT|+?!^HPq(!XI`hNS(jS7^HEF;JM+b$O5aq!^Iq_Rm0F8pd_yXt}WN#eH86&)OJ;4x7JjKuGW%y1x)(U*S)2f_@}~#L&%?p1)|dcD2>R~Kz;$kQ#n3Jl3D*q(F>8l(XOye^b1)`#d+|KHp6_TkW;V-aYz+KK6D^RPWpFD>>Y@l?z_-Mu<^^3MB;_pe+=g5O9b7)p%uGlhQ`!{P1Jr42BYgR=%-_IN$&;Wz;jWVEYl?J_h&su4jfA;^#Nr>^dM?ezG87Z{xPk~CA_a(qWA!IrO&x_0dtMsqNsE0?1w8Fb4MvulxZ3ZM+gZPvW3pwf5CF$UA4}Z!vN1GfoG%Oe2*r8c=!*2hE(QUFtjW>ESui0j~bY~n^9U*sktkHn41bs+@A7JuqsvO`po|KxzfX~_Lmt{v*4OYn7fH?94li@);{`Aa66z)=aT@c#e{t~Xg-I4SB3>5Qor*8pW`0p7PG2Z6*ovM-2UKH@|G$Gi7!6o5At~&{5%lxton3F?)Fj-Bqd9r{Ap<GC{d4qy(6z%a^1l?n;)>9w=2EZ7L+NfNKl^h^A)-0T0)uLER(PWDHrf-7lt{%)ZH;2p%6h|6A#?XsOKq%(vAALb#^7q9x2P?b7-4qme^3K#Yi4Ccehr_opf=LJ-n6<m46i>f0c;Ps`eYUgIb!d4>#7)<!Hr(K+xWppb*HE6PT4UHL`Shuy>g?)fNXm@RuulYhyja{zJZV6R0!;T=k6rp`Z7C1Y0Z5Ut2S>ebjghL;mKB<xs{>;8WAUyXgObl&@EUAdRMBs9aK;Y^0qt%-)sMDm)klOMGyx#zF@NrHX7|7VQdu#e@V}JwymGx->m*)r6TJ3MifEm0st%rpp$Q;_(i}bx19t^y}+6xNmb51!WFK60rNpk+USCj)#C3)GVIbz)se+3go~U=ecyDllv+Q2n{TWG42<|FrTrendcdyt!LN?Fn=d%W`;3!570EZH|iUrR^O9VIRNLsxTZ>V*LSUXtBmv_KOTLjEm%4Mr|hW>eI3nc%_|e~H$a3+L*J$0qsR0Y>14sD7t0w$@#4B_I_H2Pv%xsrG*A@MdH(gGAsJvoxg0aO5a|z0ne&5?$Z%j6o+P`-N@@Fy2YWhgez=glM3_+=QQ)9gG&n+o3iJK^XLo@{=?{fSx08EX6u7$PoRpr=N)FYK&Sl0%oxw5D;9eF0F2o(&+-ZQIy=iE~;=!6C97k3yo6(X(mvK0(%h>4#F=m4`pZ(ygIK5<H-8W3i21^%TR-^f+vo<!&wrE2&Hx+pSaOku0w-EKD89g$|i>+{NqwRX~e_$+eZoc3iEW?~fB03>1FZ|Gs?YJ;6CXg)KT<Q{b%8%Eh#kx<!|KKYfc$+omsxWU3P_S&wp9_|@O^Y;_lc$(q0_uwBJO#AG!4FCn#$jnH?dq&I>TO&mIM#SsAQDn!VRSpyz%q}1<(^qSZS=n%`6W<lg4K?`Zo!I#eWSOI?^_V4D9!-A#TK{DuB9wMn^GQtYZ_dlta2`jq+N(R5>&gQA49z7Jm*>|YadkX(X=X-8eGs83-N~BP@LKQvK9^oP6q0z5uGE4d}H8Q(Lib`lMzI|xu`g#&2e`a<t@jHvu-iw2QQ^jx{o9D)G4&z^bZ}4fjpf3f&(npTYik7f^rO`oc;xEt<8%74PLgN96m5>cV&Gl;VF~<Zu}V|UOE{F!n01KVyL@i^Te@>Yr`ZLUa9;ynm#76FF(c3KSKGIGici`A>BpcW%d&<J9P>K4Ykdkz{}|W@mVV9w&--C3)tpaSRK@F?eX;qECXny=~e1ZEPqPqU!3SU&yX5VvA5*TV-bD<meqfcGJ_FSo_WM3^T6#LNebe`^|&U~+aT&*FgKJuuV*;hj0j7h7Ktu+tU9L3R7yqIVF)8uwp)%Gj&$ARHCmfg0y8|YxnnG5HJPNOw7&t94k_mWb0dNj)nK+pf)OTkx{|US9C+J5e71}Uw4O|ChL#!O(<NMhf~DT19`9%OVzg&S#R<@V&fbSiIY+)E3^JZB@)jqEu?V`FX=R9B;}9{}&Maj81!fCNJgm^%y+V`m)u;~aH5u71T=yr8m1|{s%eonPw}`d5V0;|F2+Qr#0J{_G*{0_JE}E5n7z6LUrd>B}hej(}f~b-0?%^2H=r5KfogI;0L*0Izll!<w^pb4$^0b6Ch&8#S>N+b+`iR(~L)!2ArA1K>BIOk#z^r=}cFd;%(1e4h!ffwtjb==!-eSeeXzfE{h;k<w8pzjFz$gCZrMdpZJYWlP$`-ZUS%{vARX(;;7T-1}Zs-de&LSEU<?WN98zErc7^y-zXhur{uNA{oUC0CL*^UR=2CZ;APN`~MN!2H(`t1eUh-9^{OiCi)GX1(gVE<*srP~q&`fm%7W3N}ZwiAcS=9%qkDn(#v39IMUZ?N7b!x9M6R0$>JOxFf*-O4!k`wAfZ$YZ6BthjkIhFK8o+(-xHY^Rj33W~TqnZ#{NM$-bbTn;n#t%X$r5O^F@R@aqWlv1%qiD;nc_|GZ`bZQWob$><!bDM*Do=T=f5=5S(E&F)&&uB<j_Ot!N9)~Z16F|n<_~r*Kj8(z`4WG|QM(6<N2v}3pu~g5{$z{64AGkwQA1EVL*A-C;ZRo^<7cs9RIC^J6vIY$2I^dRQY+?#O3zcssWQu(#H=|xaonSsAn$~wYN?GhV1$c-Sb5y@2lwd{L_CMUn+bWSxKJ0uFrGLXE^|+2}wQG&6@PIdcZh@Ds!9835RZ<t?O5aH*mxh=k50KV1A~x;}4-D#vtxHZ{^m=<b9U`;avqxM3Oc}b#4lY<B7mI5k>6>{rD{4tQ#7m>`Ajtg`V%loAb8SVz$-^U}Y9nC$&(g4&`d;28=_B<K*kIxxfO1SG<i*Eu3Zegt-r^~kW<|zBsH(}&8XZUx{B5%yP;<-NIS{T80d3;oF)NQ_Kb?4DzVbJHz+_9vNoyzNlI&RW6IGc?+!aSha3?#cbyTkj@Q=R#%_F!(!VkopWY7Wh5{2-VO&tov?DZtIVXYz^eefF3D1bv<@d=!j%iO+YHi<IkiL`R~<J9ES5%A^9tWqh4FYn024%0*2CPw;b5hI&uyB8T|ujNzSVZa<fzsTp|X%9%pRO8N|g}=;186{o-qih3VFZxF00Lum+w@O7PPnHu8vzgTBpz7@;Fq%4a@$@E?OxqP3#bt(^5*Ql2cM6l!Hwa;qHiadX;*;UA7(%>P1m`W%7e`!h4Dz7jS@6QJ>HixG^^tbKk1`5cDPx~2b?Z)OJKId}rD(TREu8zr{J4_@rrqmh5GY`B++MsksIT$kus>TG5DFSi31`+T_@?aBIlqyqEEEYa`+(c|+xe~jXQxO4#x0c@NDq?Octd;%7zU9TQ!F#QYqbZL1{{H60rH%bn&R}xa}ahI^r(PBpD4R2d)Qc>=qN@iNI2!vppITS{nHCA5ln~HP;lRcJLgnr&_SSHFxX_D1Sb!jX%1&o&pG4?z2!kWhC2nfO7TZW9+=H+GY)F3-kimKEqPs?DHw%krmCzTH;RzWS|fYP3us*bA%6T3-e#x_QeL{=fS!`1V#tEd3WaNJ8Uj>$*EG;(2<<Jco&FV7z7}{C+|`LR1SfM5oiXQdFxhIKWsX+}UzYv+27^X+_|4ePhAws&ot;+$qoVp=av!`aB{2jn2L=PhxEqtZR<Zj=rU>N)KFZ{awd$#muu5bXw3?@${^UsZklbW0osz{Jdg)ns&s6ae`gS|4e~{gBfu0gcYEr>(+$tVDTlkN<uYt}_oIj>;nQ$fDFu3Z`$CVpU(tkUNI{FV|u?i+sxf!9fjND8Xfb#qcfd<{7SnBx4koP(u1qp%qK6l9tWa1O`BG-~Mf6!!wp@{nzzD|`$E<RtA7Wg*-g|6y&wZ7C?55E<tBlQkp@#Z`UmOAOuvBvrcNmKK@xMe+Dn^pzSGY&6+-hy5l3FX{H#gb2Z@B<%sn@Y~fZ}U#BD)+Z#CK(fwW5i9X+Bian!6=-e;~+7v<!1)5h^#}ccV?r=kZ7_hJV0RRomBC?yk55<F*yh;q<~a0HyXozMz03z;_~ZbL4B@IQS*maB2Km*y$0cszJ?0$W_FH69Vf9?0dB@TOt2XKl#hVzkqCdEE(I09hBj8=?`%(hjPOx0rHi6TmSLRpq1z0QARKj<ulFKMI5{zk{WC(|GfP+`MDImSe_#TzAdd0kPPWnq)`Ny2feB9)%j_=pT6drClS;atUg~X`P=vt`L7V6pZakWfq53yj)TF;g?4G3YsNc!1dG_4i{!#f@>JAsc#mxi-Un?01mMz@(-Us2wfQvVz<+6S-`LH})^%YqQ(PqZ!?tv~2LSm@JivTvdIdl(pUz{Bds=YLqbQeComN%ZNhn9X2;}do(mv4LdOVsstA@pfkJ$P~WH6Oj%BJ*CgVe~tp098$a;$ty>7@|Q6OgM1ZjwSLJfu<)#BU7~um%!$mm_{ju19Z@sD4~lfK~gj{2&dy`)0_Lgl3|R6&77||HgRGhI($Qyw-5|Awmd6sz(DWjqZ_!Km>NrqhOH=|%XM6$!q3)^V61zGcOJm8$}DzmSQXd5Cybt#zsffqTR_o!;#g^*jlxm!G4b6Rh+0aiZ9_||uyFnm>-C8R_a&;XY5IuUN>l+5o56In%duHIh4jnRiUTFTeTS=m%t>bd^JYd|A#-yH`@dxShZ68LB@Yq>?J<eeeKg*ajBD3%h>Qd=!s^4Uw=AXc;=o2=*8<!iOzyFuoaV9=BWnxlqk$?qJkbvVT!Bbo)yPa#!m>l*Jy9;m1P1a#VI!CKBxUzZVJ1k`QW@7&VrpskTS$`wBw!RShMAMX#pM%d+v8!I2I>^;XY{wz@F!<<a1Q6K-Fz%Fea>iaEs41#lC*{G4Tcdq^0>kMMc;(e41S1LXE3B0KH;rnL_qlO8`3WVj9YGZp|nmE(yBJhx!dy@BHrCsyh~id85cAj%dzob3@0AJ<|9xtvp8}Wh}J^7i{_*O38vcFFw5~cQ9>Et3^mZ9^>i9^VV36CKQ>7i1cF799uUKlnv~zFFjavPlj`1cg__9B!|nd(=jF~00YGePRdVEiR60{WPs@$`T%?l`f+>H%i^$d#|63}P42V=TQ^_$m)lOhHu^|>p78o7A2}eY01b>cSCR7sKkkyI>WbFy;|DbtrS*7Xy?Ms~Cx?Q3Lv^9Q@t|T%+9N@eCU^i6U%%F^`2_o0ef1IGuWngQy0Z}Np;{p8XfaT_BTpILfJJ-l`_}z1u3#tjf$)Hvg=xu;hC}ZL=3Z?Xj4)jQ{TpxhIl&Lq6gQr;0KKOZ3{6dYue$k4}QRPWm4+3M;R8%vWHev!WZv-Xc!&8tRKdNi*f|vh6Lhsv=PQe-%_YnpWNmJ<Q*+7Bx;m^rnQ2Zc@oHnewoQId<*W@4wpWZ=_(7Btt8~hwf{%N;$sOP_r)_twhHuq*vk2=8qak*8$Z!NC+q)we?^t*PWBxBs_kJ?7E$EU@p9H?;|+pQtFECK&nX%TK}3Rw!SZ79H8%bCLN^vAVEJC<O~PfQq_s<Hk=r<X>1R)i?>Wg==5FovKp0a>SH$y3%A@a{1K?@&EHuGM6wb4`+}+X<?eDAaiM^O;j5B(eh&7mjNn7@g>~yTkU)RZ2MmZe#Ol1XcSjlQsF0gej{4&b|A7Z2<+`20m9DJEzIl=ct-dGPDc|*t4TX4lf%_qH+cjy*MfY9gzTB*1Zgrey2;K7VwIs*}MV2aNuC@*XZ+4_TrD`YhrarD0kbGgIc`!|5T^v(3O;*7cNoEhI>2Lxv5iYJ*=kO4mC-XNUcTGUzyMj$U7-iUaay51Ie<mx7_#~S~_pb42T#3+%-V0{;2OW>_8|mYNmHU9+vUsc=npkrFDv%^8zPCMEYry;(?%!z&;nLIPaseW!z)EKFU&B*keZ=RxsP@^V&Abq)pOojBl`&#nL_trw`7(9z=E9hLi0hZ`od{aom2d$yoY`jk%DqzR+eBwRYi%kigX_&H>rf?)NUjha*V3>V5$M_jLrWP^TtcK*@qTQK1#O+E7l($~lnFq-!ZPVkrF0PEQyNj#w#WN3R;$izjd&yl$b<|NrEG`~$&l9-E&0m=5;``1q{G+deC`w2BA*wM>y2Z+~TBoH;i*?FniN*(7xGg=7YLS}U%hd%^Yh8NN3)lx<J_A^91_62ddXQ=57x`}G$+$X|sh8EcYbYeEz!x24^bn{m5g(8h%xy@$iW#8^z&LSdirCH!t&U6roKvA5)8K=j81h3A1z{0Xk$>p~D&;uLmeX$ET6EK~Ks1fr;Y&oBDz^r1`%%pGe<75HIaF=N3$pBSU6fvZI;41SP13KWDe<7$_6v7wE%Tb&<Mi9K2d1%ECQ>So2Hy+7Uj%d#V?;4n6#Y(cFFFiSKhw+DQ6_qD-PYGTezWH-kC$zt5I#{Obb%`ASNjAZrw5YvyI=}s?aVUg?DjLsZ63hg@{uElMBH$|L?KaVVd5d3hc>-agAKS|*w@t>=!i4%oC>Eo9K0ZO1*j7cvG47_B0VEgY6Wm_cOgUHTWjM$_e+%QG@)#sMK6HWdMHOQ@q6H9@;+WGas_82hg%Ntb4>TZ`>7(VE}XvIEP5>B^ipa&MWy?H;~XXO|KCjaAh=#atCv5Qz-HWE7C$TI=45A;mh2fL~#3DP>xY5ZJR<x_a4*X%Ik-=kb60MK)H_pw%yc#sasGt|%o2D7*7a}uviNiGczX=<3^mk#rCBk@3h#ApGZ2($eiQ#Z2P7&;$1ibv3y`^%|&|4B=patB<xL^S6<9x0kuGim8R0RF{%Oi0*#?ElbQ1`j;jX%7?jwpM#Q#oie{`f`UwiN)6cP~h8((qwq<PFf)TQKi`xd!Dv5{hydaB{~k9y4$oQf^KShL;y?JPCx<|sPuj0Nb*im)bkz4TX+z8hx{&8!#eOqJ(}B?7-%j_sdRw*K>KD?z`3%hd-d1wM}I_Mwx=gj*zy1!b-2NFif0i3^?4Hzlr8hD{r}1PGG4)}iW0zPV|OQl!fCHPwxx<VQ1QU2(b*jUM8B;NYE5i?_S&mCRlmtp9EE{J#kN^IYN5*A1GY7U(*ge$_Nr^Okc5<<9p3M;hXF%e!tL|Kq1V4cR7hubE+Jdl4SJ3g^8Jp5?6=yj<iDI?*qdLclDzic2r<<5cf^lVYpS!1`cpHxB5|W^j@+|Vo~<p13YVKh58k~jH5RVkyJUY0fysxcQD~Z?+nz5~enrlaEkQWM;##^NmC+4{aO$2kE8U?y!l{iSeU{aX0(NV8hH7~SM4ZA%JB||`j`-s=KC=A56(?a!XB{{5^$LieMsb8^;z)$>NeUg&TQgQobN!_-+>|pQeNr;T?3qYVf8{XJ3Rf-xHn}>QLu>?S&R-V?>kxbYKpm4^1XvHW5g7DgrD8sWT)i#C#Fl;wVY1=*z$)GcO&vv6_iS<itoTHqsU7dt6%MLtI**|F;?+q=)o^x_Hd<gqBJPXETpFCM+QUUejMcOv74X0STCzyzFmd!lkq-Z#EK%(8z5~DOb18utJTbE0I70-1l<@v*(ca<J{(P`8JjR$l)o6gAP|a9>KOEO#%oot~RPeXho@jk#YYz%&Bg!-06jG($^-cx+uyPo0eC=vYk?i*dIe>2@R>c(V%Gv-j4v|1IlYkK3;A9lXM}BqQY8S=x=xyv_+!*x+@I$7dm3(n!;?@#@v9;`jdU8;<EhhAk-_eiB?1{o@)a+AUu2s0Z7}J46>SE8_d8L9rPCb}X(YXqFN@t+J6lBOle3U}VObQgYHAzze0q+1Lkc9vTwl{$7;woAu)XbkH{8tO)^RzV&EdZM8;GhaP=u`F(5KHoG;cb>iwPQ0&R7b+bPFVDt@_4%(RX;=E7TH$?Jjx-c;c4h&oD{)E)3iG_RCyT1zz~n%7MegMG2Hmt=4dweLL2%D;D?$__LaE-e~ey#n!vcofHhY$XyX?OG}E|WU=BCAFvK4M9P2Iw*ns92QQpT8uwNg_06T7M!!K^lP=2r1W!0CRe)43{pfReZVI-w3%~%|gC%0mW33Rt#RY9#VH}>2u1rPAK)1z7LsiJ=Dn1%e2n3Rg03yiESs+($#0G=eOLp7>FTW5^`comN9q5LMOG595-fS2V`>Xyg~vWUj^ckBp$t@bk<ChMh9>oS;Kg_h$ZF;O;Oi*o3!eB4N4dM5r|TX0rgYW$oQObTOI8PI>`PM_7xbJ~=SM;i{|^+N#rF_4#zjRII^n<F@olhf^B2C1|Di+=a!lm-tJ6MgiQP7$(5g#pV4Gr4YTk}fGjHjAr=F7pzx8nKu%YSOA8hp|;!OI?VO7KY<u*Cnp+Ir6A$8;+mPA~3YH@?9h7Z)_|Jl@+v*6bMn!lgpY5J4ZiAi&lqq<Mj30hQhXdr7&Zyj2fve0S5$}>`pTU21D+SNy_?!OB<ln!yx9(31<;K7ymK=8Xz`E&ng+0Qq9J|f{yUH+j*ItVq)-(EuB3(1%ZCb0`jv+0ltfS6)e~M%O4i;krYhr9<N?f_Q%>i926NlG}W8^zfK&hZnT=+r2Q&?6bqwBmzSghDNI|s58aOEXNQ1HEN}b)SkXOQGIV_vUuho-z;psCeRGML0NI)f$5ej*<bmA{nOG$zDm}BG7q^Pso&@6gJ7|twTZ&^X1r&41CryF2E!cCj*hTY#mvG@MiXwZ2vzO>fKkCvaZ7a^N=GY~knFJViaT5%L<+q_B&1q}wOe$(os~~cFFiWp(X0M5ug20z{_&CMBcx-^`8RL|rF3_`u^+wx~vNH0vg53#<i07z)($w)oc>oDZb;}wr(4xLxI}GwyuIgJazo@1|zp9Xv?K-~Z55M?;-dp&TgFi|R&Zoq4-QZ>v0gpd)O>Af+BOo`d5~zWQ7ZkGA&xKVcxmKy-2oPqoiPB!1kZ*B<odm9iQzaS;XjEY#<4hP5@b!&gmrM`&pjsW~o}W0il4EYK{7e3=Dlv_gqUusD3*jq%6!6!dFx5PO%#KZy=C{bx`73baW#_kmvuxiQe`atJLkm^FPs%dExuL-Q&sbe%he+z*KD@vRuJP;tO@H7RQ_pls>n%t23^eO<SeXooSw8rMqJgDW`i+3yR8xo>y!aKbF>N+Ju>Ws9`Lv%l4n`r8K#VTjrfD`nNLyO)WvoMfLMS{j`1V)k|3DqlP?nPd=q&0G?wuqMD^n<0yKOB<7Mpwy79a|dNzkjHok7tEHqPAYz)E5`7mH_j&7mbHT|Fj)Vta;=!YX~&(`YqQ@;L*93$trcv!hRwVKCL?37}0po)?<^f)a6S+0zCsouTrh)#|aQ@<;nrQBcHtDYP1^IhwsHvo4|^ky6v^?F1hiO7epeC7x;xjMa_|Mf{M4u)f~<-`{XeKeK+swJOz7+%{z>zxcX=<gDEGjZ%aP?H$5qCIU>qAm-pC^*MFaPv<7l<7$Z|%VFL5g9vPg2WKrq-LwDiJ#UU$K?J>7e-gEVjYsdecR!;@`jvnoZ8gE&_?jbI<5d9dP6&0Ap(_soH7^e|E<FJnCN0@VA#v`>WLZt3s%U_I3;}Y*L3?er2}#DR;|xp*tYd!>tSoYa+SIl1D>Hg=ka83BThy;(O37jAT>zxfS`HQzJOdZl7ZzP<R48mig_cQ*WL?y>?Hnt1jl_Tg4KXQ6^1n$OB6$R7VG6dmuYngRM_!5q!nls5PtOoGM1dGg<^uO<Nr}VQO2b<mEZNKS&kok~#z4&j%*%B)rFZOjrdYHSYT;=b@)BBbM#iq_ZsR02F(tLtT&b+w#F3-49^u$gD4!$U@`G!1KqfOV+6{Ow{fUyX^C$iGJCTng#}ZL~Xj$}UB6U!mI(DfGm?p}*52iykmC@ybY2C1gqyvMK6{mCHXK_S3lyNs-UfOfqMgUmimvgS$F4LSgqNCj$2P`%sSqSJXUJFw6=v)v-flThKnQs}C$81_?*hAFG<x%)tbR}KW`z$l7o}|RT^|VM`Ey}`&RdFgx>aroy>DeluzvvWcNwtM^p$A@^yD$0%MPSzeE2=7|@0^dh$A`9|Vl2(!TdLzP^eeftnl7vPalK&R*e!begtpuf&4iwUUxDnAmSj_;pELdDbf;t~eD5|qh0ji2D(pKxY9_}Zl0Vd7e4>EkO)UFy2$uUc)TdF|=l#z#{QRde&v0bENXw~AgaE>T%#(is@@C6ech!cKFscx*mg%*|;y!9(fHnnBtagFTkhQ|?upafOsut)}Nkp*)1I(V?mX$!)B|3R_Xx9}pKZsK%nzGP~C<`KJ4r`pvm^+=bvV6<p0cD0*0;LtDl-ik9g#hkPYf5{!QTbwzVNwll$XapE@TP45a^P%XHrzV!qjjOK<soiT51~gNvXc%`)__P*QUxnXLgrJ=ggzlsB!4;|P-Oc&LJhn~ht(GkABQ7oxyq(kl6B=8BS1=aD*v+FSh9fflcoG6+qld1G?RTyelio=WQVvG-qDE#Qz?H%dXLJ1kf1yhPY2u1(d=Jco|F&<2W#WMaX*p8V$6}Mhd@CJ0m)3=hC82et3eSI#ZgR`U^C0(RvdgGvTcg<3fVN+IX2(<htDZQssyPaiwiYQrDE-}Ij~_}%Dpw4h`m4=wg!QuJHl@r*F`;SKS?%v{f$o?IVh9i9Iv!r<((SHd5K_I6BAKZ6SK+DPPn*QidfS`5YG9_UC}~b>P%Ho=uaJpee_AF(RfS_P@Rxs9blWV>^N(*Or%=!CoBbp<8pyAcmf6ySK6*DqY~2J=>Y_yH(jh}Vf2+CNxiagmRlNL#x7z#jeiMdTY~UNJc*#?LOL40qIe~8=!DJ(Jqkq1ZKqFNp)x>mGG!Q8bU3z3ayWxXUh@>4_Jv^xl-pwju<4DrS+F%5l-y)+dBdermlPi5<|_eVIN&yw5bNe4Y*KvDX&gT2PeuVkewr>y5Zz(k@tG3VYK1>R77!hjjzt&r_shcEr~~&IYEt;Hq3WX<&Tfp=vNaRKLwof&<Ovj$rhS#fG{Iz-+`Z4(x3tm=uR<2u0mejKBZKQI2whI#gEWg9r;m{Uv}79>Y}s&oQQEaJLbt2Vig*0s?+d0NJ)ku+eSu`Cd=_k8vib5^P(B4&(<a7utcYC>$RfI#9{V}>zxvahJ;&UJunh5u79p4HH~&G3PPIrSHT@kv!ZgxPdbZi7ogZSyF$<Sh$+$3$i*r-jw$is*MMXDzUK8XkBb1_VB3HviUvim+8>CeMCE3GuocoD5Rj63}+L)|3*JZSw#W$dr&02`OV~8xuxyE*}%9R;oCVn7*$(YNSc<4Zv9%$7Y5=+FSDdNDoqnA&+UwpanM-0zzoMNqY+{l3X9N|srEUf?yxMjS(rL_+!lAV`oj#!6laGwesClfJrM(0t98uk>_J03$&p*KQ|3x-I1yE&3VI`YLEq0Tv-Jh77$RT9my6@gxf_`$+7QJcHa$$T>Ch_MfNEY-G0V@D;ByevjZuW>3O&ETL&JF}bsQ1$dMa9mX~pY@nQz|U5Rd3&`n+KL!yMpwcgThz|d)?JFLW`=N%5*4X*KX=CqFrzG+wU>vQ+@A4DaCZ5^-aFvgY5>~mN(-qfaDyCE01XDRY=YI)8G&?a-5G@#`_YW5?vF>ck|U2;;fYt{e?qxVlDIezh(C|Q5a!(whggIfp|{~%P1dPOC(z^KvJi3PPGkkR3<SN)5m3Ua2}(2Utn(1!4{s1re7jSSHAWwx<Zc}87}!jS>gaF96iNcFMGe@t16dw4OFT0j0Z~B3-T`Z(RkSuLT7;P`v|v9xX+jxya^x^kZbst0#;pLsnld?t;)iFlk!o0;9J>TsYObuwxJH|&uy_N4KffqyKr#dZG5e7AbhD?uL!8C3VUjTfzS?G87HdaYGsW}d!3NWoodayL3Qb<G_aX{k*$b%9pmL=`pqwA(6ctUf>^mkE>6j_$#D(~i4Vn2`W!v>DsQ$>FdQ(i$dNHa7WUZ@V-Ml{74Dt3#hCHE`qRCWntlVd@8La2}Cv6$1#=JezOguW(lC55<t=JPUS;o?5RO9*aQ_2}P(vMQ(J{t-(qZWjz=`%8-s=<Ojgs>*O;N2khHzS1q4GdBvg-x769rPDVUMzVZ#L~PJhyI~3rXN1h7j0E}P~Gc;*vYl!S|c)})(Xm&H*mj^{CEA<S#OC)hHc@);I7m02DRrG(T#dJb=jYOYHPv*r6PKXVP@!R34FOA{(_KD5QReNzIeI~f*ycMxW>_itGUz#+zpwyV29Ut3Y<6OQf6E@x#G~Q9rRd6pa1I(!u^-Ney&7FDk1AZlfF!xLCe1i_S8i~yL1o7b2`0RwJdV@J||P*7`-4EZj5Tw*+F5JQZ)7}Z8$KuQ^29cv^WG~G&(>8{0>rvf7St@76Eon`v^FLo=3^+5LH3*2iS9EE^B9P(N3=0;f?+(*?WY1eXLJwNM%~!I1kC>hcw!0Q>W!YZkibe=CWC<oFlJWk~-E(5J0E_M&YqQG3HlWD2+hBg4APHpR93Wo!sqVmo6QZI#_@=(vb)JgEz*KMLV*lJ51J6Qwna#J9YRq1_n=cP$t9iMiQU^WGPE~Q4MHjg#uzm89{nt<fn;S37p&ukEGd^oLGT`l^VF?4saw0!qs|I_6<-+GN!Mxjp6BNTuXic*f3Z>DH9fiW8o`T0Kn=$-J9lT)HCna6J!AwmC0t6(7vvNuB`*Th5o#FXv7Ki0QowA6B0fBz!_94J4a2M36px|8}5~OTw`;S(0f^H|35`&af#g+=nglU?GTj<an#`3LFY0MdkY#4KBW$rC_OAU1OPorfYTf=U!sP{dw#6A%!-<Aiazx54luZIWaY%oKj9YlU)!o+v`@si%RJdeBuL+YsEHq)MoIW5MQ3c||JG@Yyf(L`-;x?!Lsn!;dj){T+mDkE^Bj27$*uB`t0+hrRveEPC9F|-ELI9ffVi9if2<ag)!TeCRuVZ<S~%uMi5NZf7oEiav0b{|(|`qBYV$k239uyQy!uoI1tJ+iy&#_8FOJ9Zic_sG#~9i86&B^{=P8Xrl;K#=B;qy%()M|Xa39NfB0isf1^SWRXBzJSmSzX?Lm7?^{lF))Y%Ja-)O*3(+fj#3`17-SsB4a4rY)dp=8{IqC7#7m1r{gfnj(1-dU@sZQA|aD329}-mt5X{i?7=S4wt-!iG)SUk?orj@1W5Mykx*BDy#z^JF$Ra-Utw~U3TH;Ed{(T2dJqrCVtg7-FM{2;g|o;0TX1U#_e5Xa0ZGL-m<`i1(YPOU1#q4d`n1ra)4XP+6<k9lwW%K0zKYQmH&3}{%8DESe=8iDz>{eWMYOkN6cZpUi%zlr{&Cb?Q0%ra?Pxa{H9S1sZY?s)?p8HE#XS2EG5HrA|T_-Xw`Qn$@+sE;;rRU=|V06JQ>ai(qOzHL62R(E`n_X7m>-uRqROHL#lTH9Dp>gf8zGu4RG3W`S8HXzJAnia84PL?KQ2Oc^Z*}Dn|R16_b<&(#NG%rJU3J3$mG@;lz40N0E->oqc6poVgHqmyT4i!z2p>wzXeQJJji%UIhm+m;GAwd|5ZUZD4tS#l6jQQ`-pl%un66B&VWSr=DaOIw(k16U8?jd%@=oNqn<3aMD_8oM5$#B8A&)v9*hzh`czl+q70RX}fH0MDcZgq}xlD_P%1wjoY(mI9&L$tV=dSQw0=4BD?A+3m+9=-0C-rG@;tKP92C1lkta*_too9Iy)yobSuChK6)#;nmS&Ew#JH`Q`=5mH9j^2JZ8ueO9qQ1tK~3h7@HXEdlg6&`Smdof(-YN$}395-7#m9p^Q|*ID+((wZHIX32e?lhozJ#1C^AKqW6gT6_7QI6IRo!B(NJm6QaEA9-lgZ0sI$I`cpEv!JTtJDuHZ1a({EiIT#?LYru%6EQe5L{31`1+^919{3V3H<MgKURG#MuZ945djR1&mH@!jq+f%SWCoxX^@rVX37Ak7o{gb(s=WHJbRBaTLXV>@RC5Sjs<Z8y7N98mWoo|5IPM8KvOl<Ovni*DwJY~SvTG{a`o<Z*R{4k<z3+!1)*Fo$L=DK`nhqn|!W>k*atIR$COd&uvoo#Y97fy^s1sm_Vk&^*I_31#n=y=v`2HFzL4r)u=UY-$g+ANzU#)FXhY1RaUdQJcm^g$QxLi!byooOZ?pf*m=R|f3*J(8^d#D`qSv}ZO8&w5C3l*ltY=BqjBBvUYm22AJY;(II|tuD9?PC%$<;gT>k3S5@b_Hp~JnmD5Ga$l->bT0AFiW(=uiA?knCV-{_mXg?&(k5K^AmJ%2NBQ4v(A^LSfO^k9hu?Nu+bJfX>1NX{wMf7>-bx@5f#idlW4IPC)@3k^6UKHqEIk0bB-zAB{k9p6wlS`=&2%_F%WO!d!*}3n;>s1Xzj<-z)?kK-eVD^!ltu&Y=Qev*U!%dk|Ik?jF+}!64qOH&q?ln=C9MC9?Y%aDE;<VHAY}8g1pk#`O-vhq3Os2Q1y}<k;ZQ=@rh4r+fK-u@CN9pua@luHg_zwDVmRvQy2}8B7wK2>E~K{qbZP6DWWt4J|5Obyg3HT`vVWOso+N!HI_m?jFWXC)bY2N$=N1sM7`~kqL7W0#5_BvVy0itF$mHv7gum<j(%*|41`qi*wm`5NS_-0kNDFL0M`alC2-Q+6mSL%Bmn%!4n2$5-C8XSHxI`^HI8!{nhT)*S$8X4Ug~~@erYpB=A{m$8*8<8lXJwoXdF1l#DGc?i;QL`N0aW6~ZI7Yk%fT{n{7gE8HDeL%NBEB5jGXI=w5KX&<f$4mB+UO|RdjjUFS<0ACn5M&Vy<#@%2RAXL1SG$qn}`7d5TM{Xs%AML)*I#Wi(+06DU=*3)Sa2Np|2=HbfV|E3j3GFBn)R{p6mv2o<r*w>E08>&)DYe4HGpbW185S!Q9b>Q@4~@xyUBtjV|WnlCkS)=iM<qn{mt2t=pTxLOiY(++_-<yK=8O_VqG4kz2G1QAE?E7`x@W$XDC{cG`T_+?ZVqeS9W@~$u@MWskr!%R&LX1c`~j7RZ^kvkFU7hDuuNpj+Y$VIR@azMjimj<4{9n(QDc%}oVso1JX+!1=N^%^@0<IJA%>mbS<Rg)c58zl=weIBg{n5Ic=f3*2eY%NE;MWuX1iY3j68?}e1MvUi#?$Oj*rSwNB=2-&h&8awd*!?=x*zj_#Y6D(ew>~G){ohMV(yRpxR4pMqU`xRrhLUNSxGx||AVy6*_S&!!;7qhPiLInm0Q8T8yuMiJjgyg7nzQ@Vpc;i3-sD`OWaQDtkXA}`{_H@UXK$euy<pN*QuI8uV#|l7AgQ}IsE@D;N7$%8EjfN;&zG+Jw;-%|tPwfHPm<Ooa@{!Cyi`q7J&uC=C!wvIxAUa-hu%&z=MK&-Zh2X$1RhG2LL}>b!g5lFvYm1W^pwWj9t_0j+%(w^SYkBkkIpN%4I!r!c3g@LJm6z>NAujzRCGq;e#=J0^g<?T80I=4Vj_t<dO7%EvEHy6#o%_^VPQrUr!mYx*opA1^n;s)5?umZ3A!Z^A875k)51z9Y2rpIK!TvRLg0&Ze>h98U$%%lXQMYbPTtNt_#k}K4j@;8E-3n1g_ElrMq1^qyS52-fj~qO4u1^Xakg7V2*IJ6B^WWNx!9s@!==e=$u~gy)gTpvpqJWQ)^TS*OGF?Tq*1d8D*_T`teZo`nfb^(d`>OO^$G>f5RHGJnhWo8I^|nEDtinoCz5<N6BRT<(a^r?%00+b2YgRprbkDm5jJlu1m|owLixH;(+bKHIbv+QmI;tRX3FD|5Lz2@arlR-V}h*gKD6~=!wot|)tVrjw)iic7x*Gd&R+#6y_&ReNVgcqCga^%z}IOXhQM%!`0GRZ0tOa!p(!x{BoYw-xnFVs6aRTW90S83S5-fCt)))kaZ_Hq);O>ZmTPAKNmOAg)F`wct-xrfEd4^gx%VD?y(QzRCF>bJ&aDf}Uy%Tc4RA>Xj}rhZv7}FLBMRkB1bI}*WiUkJ)63xR2A$s#YCmUa?dI)a2RGp$AWbv_HxY3jq=-!ekilh~9M@SOmk1IehO|MKNX^1Vmv*6tX#p|shg9Ck5p1Z)=9#JlAgsTuYUxIohHueVG&b}(Lw82MUOu~Sy!;9IT1M@({LW~23kL0@c_r=ElmDDT>3tUYv$&5eUS%fSS1(tv>4Iu2x89UvyxnUL8ASAFkAbl0Bm!NqYF5@&Qs5`RVV3Qvl1wa)PLv&9=BdB?8jvoyJ=hob%leQccZ2U{W_nl>@le%=sn30b)u6#!E;A3gcn>4|e;7_HOBj-#w0jZH5HXo{;+yEmIy4~<=uztMP!{8TA+-|CBR;oXmVHo7@Va54-QwsxJH~*M8H1KW4uQk-Foto~A067WKR2*Cj!16Y%ibunBs{w`l3{WoCxW}a9gWO^s}(L{M;z+<p4V-+`!(OTxq-yBbnFEf*Qw$+4&;5#g|~>gM&h^D>IVPTwnJ{od%6fUKGY(c$QqEmq^w%lUz{f~?DZak5TL4I%kZdCkSc9?8@nb++p_uXp;?D^htpH8kbC(aQz-2i`Ram&uepkJ*t5Hcu#cSI8Du9rPDY`XEhHDzKqiX)8}Gzo`z!FLGX#JT{R|Wl(m0$%!cYV16Ye&+c-`%f?<CwH?cs)t)R>2h6^oCzx;%%HjG%L5i$O!&L~zQ**vUm(&r)>TENEyTP<Ni)4)s7#MrUOjgY;<Em?r?qyaCXi`r!q)=_DJg3Tt8^OPXZKqB)c3OcfS;EAof5EV<rPx)NUG>_ZVPa`B2$!<s;nOF4*gPQx8>Hx?;OlPVWP`Bovm9z5X$D_hUqhwQa8b7lqWL_W5tNhll^0wUb(M-o)?=xO1qtK6J`vL^%(mWukg{JOSyP++7RMifF%h);4oF>FQ~S}U$O<=lciMB*2wxK?c#Qq!V=kIlR|>l}D<LUgtd<_Xb249AsJymgo!8$RY|1F*$Z1)H>5jJ(*&(J?W@CaivJal<3qrL`)`G=;$CSI6?XF$+Oe4KnV##bDh3(O3h>?WxRFRt?D7F^6_E<r?C&nL!-pQYF@^PPl~#p>JCH*fpY6fczgOupHk~(L9bvdOr#aJ8Ox7%|CkO$qr6Y%w)wQ5lr@{Sg9=XFFgP<AF{APUllXG5-J!sHv{er#9J}grNsD#m}ER$;!ba_VxM1AYD<-5KcVl}EqY^7Bolu80JvGPt7Lk=>!8wvq>6U|iT_`+>?N2CP3-bOEOEEB%PppSvBw`r2x~von2cYap6B|$m72@cEE#w6!!pD(8?I7pP9n><0zI|$ZlY9;42a^l=@;i3P+Cm9xIYBr#DrxJfzsaMHnAbMHHC?{lYBn{2p2DNSb!04FU#v%P8`11Dr7m@+M3&NP!+2vZsQ2nR#l8JUDX3Eqf&F<_L(FXeGWl?)3wz*;`FnVoj03_vNGs3ke7CC@Lh>LQ?1wB7r`EJ&%1C1!Tya`@Vq<+h)n|g?a4Jpou`+9z(;X<fp>uUSBi2?V8PM0)96ybYt5TNjNRxIxXtpAc&PhDTEi6?Yfufo^Axz*k#l(1bczU_R@3N}v2$`;?3>UPoty%xAa{UUv3|D6R7ZOMvLIDSk81Vblv>eitV2MVj{c_7e?uGqor5cLH$>2WZOX_sv;~8)=fvo=aXxKA`;&f-;1=g{#|*SpZo?ApAtZQ$>k-x9e41bRmZ({7<^Lo4>*J{cTW|W#-05Y1sR@)gEbYhn>KLw8p>oqxE($o7H9iUbY^SKz9@BJ-?U&^>ebi6K3~2D9Qy!8lyCMVz(L+ZnFNFMkfDf*<n?mjG#tXu-64be9`Mn<m;KU2NK6RROmxja5Ie@7bT=<~qCE^RBC3U&)<`NqF!qZA&ZB<yMV`+EqAh1NneJZBybw&YB|4av&w;yTx<9`-dxa7EHqE~wX(v{|_T*1M~O99+y!f5Xp<b%6NaZixYL6qPSWt49FdkkZ%DKN>yXbtocJm~}EtBMp|To|-u5ICKT4_Zt<@C^`93tLrjZsu6W<;EIey&%abiB>ydGVoNc(u45Tj)|b>m$g<0a?<V&aG1dp9<IoWj(qXGka|pmPJ#S5a8f8j!GVF>y&eopk3=xLodtP49^<N((WY*NcOvjYf<+?TymuNEV7#7~7p&m8NU~<1O3%a;#pz*b{eWS9m99&Fo9==|L9Z9ttO6>7E}ujT$LwlbV!?h`Xz^Rmbgs5*6vu6+A}RGJ8xjok7`LMWSY;?;21gM(g{la%My5!1a>U0Ni;cx`c6GpzOccpElHAye{MF+Kiu~j{s{NtX$!FMedwNkTEnONUkzH<U{NgkI{X`T7L%nq2OX|4}N6`-jqJ7|IGXY2@6QFX49mgGdn#xQgYr*p<c#l4Y-zv!~#~2oXNTF)NJ21Wqq;O=Jv9D+W{z_6BM21p3e03@su&HHfc7cg#U7b`TEJ2|K3zu7I|HVwMdJn5cITO<+C}VAjTTg06<U~jC95|jZWR3;<@AJ`sRyL?^Ebh9leOuvSc8BKpJq3B<NVP|JIK#~^UUTn793|d(V+57<){b?YDTG{&yZDslmx789&7V%5%>kZ(6;5$Hp#{-}K{x{?l=4m1UykP^D0<ighlYuSD>SfehL^^?iIyWWrdcb*>n*if$_#P|AsNp=hZcAvs+l!1k+zA-h%-@IF(OsC_lRf+gmG`?F^jn{?p71C`k8lO2Z!Or(fXOgh2zuBgbB8}Y;z!2Aj%fnRm9#05f1;MS~>!yj6*N8u6Uu-7K>E?`w?vdYkvL%(?Hg#DM%eHaSObQI(iB=PuJks)1VqbdtqA&XFk{*7~9YqVt5uB)e@P7Dqy(argJ$E8<#Yr$GtPfFw|;I>^+qexk;}?tWmTbG0t|7PN9CsECEQ>cC*r!igE36CD5G^#k=r9<H8-i-qGMqCF_Nx7K&tb5jLm03_LZKQkzK@c%vqe55Y;Al%ebJea(_`Cgtw+Tgvjh^#s<XqQo*1QJ*F-9oMySW^qqjSe!bkek{%e?B|x_Ct1j1m`*9t#+K4W1v_ymROBaZ7@x3;Yj6bYL8*Jv6;nJMzZLYPip<F$rWg{m078ZeaG=s+ao(ZQ-qEckrx+l(2Z@{tDZOVI)QV!<uLu>`4Q!(LkGnIZGw08wvv_{(u>r1BW;rKeVXd-6UOV)nwJXz_$OU;)bQ%<7dlCaG87jcmpe_c0vwVP~GSFn7?cIyhZ*Nm8*B4!jDw%CnZZ}by7W*OQx~_QfdX8*QfaZ=j3eQ6ZQH(fj{Bn!*B)UbIUv^)pBvmc0hm9KL&x4S3C~MMi1ZCF=^`t-dk@WPO)M(}ld-0@#U{5M+pH%n&r4mY%|8Thc4D*#2|3hQaVt&IXWvu@8LcoKR>G9Dnb_(Z89<>$qGm_$J&UoVO5u-BqI9`KoqyNK8RE$gTu2!+OYVMJ=Ht0Q66HGN`#63|2zo6c_S?G2ywxGyb)#Fh6XIeh;l<Y8F5d3P|tkj7^#Y+odwx8)_a8%)OT7eQmjP`X`JO)Bq2d~FmmolX_V<$H!Jw+>T2l7v&b|C3osqj=;D7ZZ#b&4z!_a90OMi`C3ly)4!4E|B=x7pD`HZQg((eI4oxvJ6vz*u2Bs||)hG>#gAj>6H)=~+|p&4Y^dn-^2|@?(XRIfe@iu`vdmFDZ0JJ{J8#1Cy6vE0<g>8{t)cN%SjlnM$NY5sZPy+W1hIwp}k&p=A2Okbujm(JPJ_Du0;C+;Q92@&H^sND>e&C7Ug*^;)4Vogm8~W+kFY!(OCUo4%B^NrMHU%%!c8vm=m1+4l`i@5nxjsDE(Rk^>MCUYnG>x4UNel*ngaufGca^{5%&)MUy%mZC2uf%32U)Kp<FjlFhI9G-v?DZ`9&&>gE?jcD3qn%FlkL@~VAp;n<aKF;-^qw54w@a%6RZ-a7nXU12E?yOoi#fy}#{t(BieO?O5_mzY>+6i_Af57dR%icE<(x}7Wm<qk6`37nQn>$xkWjn0O9-cFsKUM}hh0ct<))p8#u<O1dgf9IA$l>wWE4gW)-@_02(|@$GbFSmj9Me$uRNhgPVId^(@i0?i3gsyDUkdCiEfLC&IMwZ1s*_T-iSy(;a8Hlk>}wd#rd%+&{xCqdud4e0QMO`0szs?G6hI~ZEI?!n0<0Nc_hG?SsOCC{GfeoSH7wu4c0w~>zOC_p%)ry&&zP8?WI|zl=p()k^lxD!2Kx+3OY!Zy`kXf`zD_8xuo5N!bf>3Q&()~}|7s4|GKyOpEHFMoYbwfQC>Ovh)Qq0bUCxviMQE;AV|LX4%UVx()IwZ>J@5f>iP%!$*ZO$j0as4DWPR<>I0*oz9ryO5E?~ZPyz|XRNnI${YK%X9omWo#dnGvJSI-@Ny=G@@IbeCSFJu2^Xmk^yS#qSt42<>o5V1}pg}EU$@NCH*1W@5@u-rdRaDYrsZHE$?Q~XCm%H-acC1?92Ops?DPHf>Gb3i<(w~UU@cuUK)YYj#S+JJV5s<`R>Y>c!=3&dnYs%vaW>ZDmbt^CnNR~Nw!B8CQ-kIkb(P>YMNSax*iexOFz=x>(q%?zUE!?TtD{jr72TY&=`RO-IRT84zSqlv>5EcZ9v7)L&Tn1o34Qik{LE?mZB{DyPu2tBc|KhC7#!?^6SEi}!dd?P7z<6w^)QSz6mYROg8Iau-mGU^b|O1O0-nl9T~bBfhKRZT-y^$N4Zr_Y+Ucv{wpXq>P-hEg=P{Q2TsCHU@EzM;wS-YVJM+h8P1=NqwVl08P!6^ME^tK$F`?uDP14LLTC#(z`i35jKb?B~RFb6m1>Etfm2)v8|WXIndzI~K`A-sA)L)T$1k76T*7pa4mpkj%F#2LlwB1}bfIyQ<yu9?WPbK)E7aF2IZNArI|%7CPVp_hr3P1aWOJt3(k=Na0Q5rOLz~2zUKTS-uM7C8fWup+=Z7okcZ6(@DOHw#yOzK(`Bgbzb)bQb7~%erCD>ihd1!lIIi#mYg_geR719s>j1<XpQ+FWcf89LpVwZoai);8hH=ZQkUn;$?MqLALYwKB|jP%!#sCUtt)lqd4BTt&{=s}hIr<}dzJ$HW-%cJw<NFjKqSi&QnT^V<Az#POeb0c3`-u{3+?CXv9|!XMhwyI7kL(MT9i6`v<~2oQ}0e;2l>u|7L9kO#u(B?x6n~h3LYz!s+u&QYf|?8igz0;-A{4W7VyYIMYa$)^E91U@Z8XRV0I~yD(qEOli(=AI7{J+p^0j`K<OiRfs0jRXx!1jA38s&S~<&l$q&;d*#OnPcv3w1rVX-bl3HD-t(}OL5b$9j_*#Nw*@~~k)SJ9};n3PfnJ=cm%(!l0rC3FMd61Tzc&zUysOdy=7#8AsAzhbBdX?@A1=l{ndm1O#BQmeX9yor6D8TRBzuiQhdupG)r}A5`8ANj{opLgkEWa`ic>1JrVR2`OO-Wq%zW>hk8(e)rVo5*dYc7!ws6l@eD^AqaFQ&lP+UfZR^-TS}jO;^sB-;QaBtwcQKRCwpKZM9l)Bqsr=U2K+LgDmgWytrg$#<r~O6!JDN9KFotNMVxAF4+a(3qpB<L~T5H?>K!PWtndbar&LPZKBAC_A1n8=@*Kx4`$W){}TAhjG3lY)>oOlp;aF#=>26N`+%a0rMx14LW@c5NSbNDu3m&UO+S5EDCb?71f4%B`$NxmO(m|Ls8k77UAxgs`OT)4P_T#ApVMRuM-1#Hi?up+mOMuF0}=|)ItJkeo2HS`yzypkt6>{UQoL6eNcgSpJe@8dIB@_2~-$^YnD^p1Zh-0l4$|6O-&ofWJU4`M8FN}0bCuV&4``$h+~Xr<Xm*Ax?V>W81R0#I+SY^V{Ph$L;e$sq(UI_h=VprBlCx9dnpUqK0sdK(8HZZK=uk|h0PC)HEp;eR3S+-&;GVX&27D380KoG`>ARumC`?64<GU(O3yf#vGG9onppvBH>7I-rI`Iu`W}%pD9CCfoCk_zMQMT_&?Szu9E2rw<S2uUK&yIFC6~o5qD$s=bBtmw&wH4~c8f>I*Jcxg`lr~bTf;zHVLkT1ys`>yrN`PS(X||k&szTa0a#3(lWBqmYJ1l_*J?Zj!m&=XwrT%(7^3%hQY~dKYknE6G=V!O=)DpS4y1$)CC7orJpmQ8LaVNX>oCNxOGcu_*8dKBW8(LiZ0-!Taw1@-%*)8}%I_#UQk`3DJYvQ@aN9Q|%;9?z$SsL4noN8&N`P{xL%3rF{w48k%!EsJOOEd@>_`rvvDUdU_`jY;N|4wMpcJ`$!3mG0=au!#m{#{r%AQc}o@n}t9s+1tlktG}Vc^~JKGBAwiv+=p(4kquAbXJqn3Pfd40I!2x$K#Wxhl*JFCV*u(JInY@}zPDtv`tXQ@|iL2@MKEURGJ^vmC=qxILb82yrNQnrV@>94QzTuIKfn3c|7uHyh_2_Qnc!pLJ(Vc3zA_n6F9W4NGj=4+bv3ShG|3kqDLaxrIX`pAhI6&ZNOWaQ>-;SmO$k5?2IxF6Lx7;zZj0>NkmBg@<Vsfz1QI?xqC31KVVvrU>*LwaOD$8F;@aqLsCfqd-DZbzWoXlR;nid4<MZdeHA2yCN!yZW&F~|HEun7KpG03X_k!cd-JO*;cXbi@3F2qYx&b?-*MOsLf{<OJaE^yA|hX>T(+3?ro;pIU(+s+fxObBXOtn4XlNzx5n;@HPyW9YmWp=MPU{Di`^>u9OZj8u76Cf=rVccMu084TE-ekrIG<%#StsWJ#r@xkhzy8o`+cUMLm~!yIHPtlaDb1>|sOw?nZ)aFB4qo!cCHOg`b3OmV(=(xdqyuOS*;NZ$NS9f#lwok>rSFh>yz2EF*FvE3&o$^ws;$b`0McNuisQtv9U~@Mev#7L?Y%J~$i&8RrA#vB=O^s+vRn*ZbgMPz3<;Zo_#BIaIb=cP_&!ObmDcoa~?_^n$iGnWBXW{#?*g=J5lJTCet^$YP3Hyb>YJS;-@%@ut!!O%t4*zWuUg#n%j$$FO*?nINQoC>g0AQiBprzPGAi<C#1N{IZbTGRFuO4uc>pu|RNs(#+>8s+)m{AI&3Oq%|@{BIjLV1Bh}nAN<POYz1LkQI30P-O2TnyhMWIq5`mB$|GJ?L~f9ZKY&<M;Q){cgwTL-*edJGLS<i|yNF#9I9X;ewB1p8D!B13+~;PXf|z;aqg!jL&no-`#g<3<b=h|_Dt>~cf68+n*lF{_Rbh&kS$6<vXBS7(iUia@S9d&ODE?nQjeB*%0&q`+q;+>eU9t1jl(mQ$X8x7y*|v&Ma*k%IfLpiJ3SytvU`8+_#YCvOkveXb-`?&qV%Y99uArYpSMMVfHwQB%54v^Qw-*-EAmXORj;?LOirP}gYdoPYy{)31rEb_&C=)Iw&`gs7I@vnmZs=0$>;<qV;mSU?a}Jn;u0TItfu^ibOp??UZ14{fb-(;I<eS0LD+K$a_+#ngMU*Y-%b_fJ%1VG&?4RPZRVuax;a|1E^jSDYwNG1dgJmGE`at52Aczbu$txz5ZkI+<OpY-qj@jIeBo@~CUTaDWA8M?rRO^EHplSG*ESUT%E^_eRWQE}%JLfn~ZG7sx3h+jm^(DqF{!rqnzeIuDvfNI+!=k)>lmsW8Y~DoKXFoA0R<y6Gl1XaO!vciWaiKCn2enAMydD0S5T*^DXo?cV$aNARb6$mhh^%r%l@sL9?hTp9bznTTSJw9dh!rm3UcFPm+Tox!t=_`bzw;F6h+ks}i66!ELPJ1;_6dA5UKCIbB$=AfE5{X^GOLg%i6@~V#3lg~)<hQTsHveeKVn|as-<9LUlD9#{c+qnL0009IgvA1B;SJqZRCjx`+0}<iJ<3nT64Thuqv<JogtZhe8yBo?{x5&b<Q8jy6T^a5dVS5a+I+m%k3P*b=vD3M_MzUs>^)^16Xr2?@hu9>c*&tvtw+yJDMgaWZ0k#1rD(TJ=z-<vf$6-r7$j~yiTrUBm<FFJ37puk-A`tvMs{lF(-7K6w#Kg61wYz(rg+C@o`Qk-{1M=dF&xxDH6(AIaDgZU_|gzAU%L8u?<_8%8MK*dA#<!vOyc_LH{D}XNLrO0xtX4<%|*Q9yTj)Bl}M~Ofud7LIc;Di8=v$*(-q806^wgc2r$v@RLk_zGvSdwcr4Wz$wG`kZ8+7X#Z<v%JA5OoWxh!G^Aceg%fw3ayYD|0j_;Wl22GE-+YvQCLIu6uzG9z6k=Vy(#V6c1)vwAF&vDxHjQEl;UBW#toa@niN26(h+0F8^h_Du-I#9vpf^I%N+?ZCdR$f`)b=&Uq1dq*4}~p#7+2;AVeSnXg$7_Wa!eMtp}gCeb`DJL)eeHz1*nJRX{f4}kM`z<Yufde_%<5BIc0`6@a|9U<D7x9B)G*aE?HyQB;}lNs1nBvAx(fwXt)DnuW+l>8a@nEF;E^%@SpzM<yE%>R8Uh2FeL*CNwCR*?vP}5MZdM)%6SPQ$=}P!6b7sh)ViBdC56zHT+_9ZVil|H1#4irPEC+?C*t++KW|bOuqoIhZ3n{b#CqFLy#ctl{cDoEGB{=F{%4%<wYe9SwaF-OT6|4vx_hNI{!_h}3b<9`JeGhPht}r!g(*bW9EX2Ej+1JRyUvuZwtpE-&lqBE!%0!YmP-;s>0!Lq;#tFG@G?Owo$UGgZbz>s!6g-yfLwBq`g34SfpxQ`U8|tA>t?ljq%lNeTgS$PxKmr^t?P~YG(eGq^G4MD=lFTUn6PH6HzZddso+_Kbc84u6sb<)b!ZymVk_>Ej3q_8OXUZgU(+i)i{XUYTZm>BjHB&55dJ<8*tqHO+U`n2&{Z~)Ab>RwrZq2X6W``q&sh<O1Xg>!YDs{D#Rk}{Y#6X+DuH~f2mIja4y2*|;Y}9Rik&!Mo&R*}%3sI|691PiW;P(6(F?FWqvJi5A<CY~iH1$4dgtgIdS~cmNpA6M^efN<{x6!kDH=wpQEyDpw3~A51Ooqe?)HC?43tAOq>1=5PpFf2<AlfKUECmg%O$-rU;vddKKd*F5NdS0-i}F%J1XHZlaKcY1R4a_ekd;@l~M!vUcadMuQJg0B_1Hn3x5qAuw{Tdc&HMo#xvd`*xTiGU|2(YOTBNUo3TP?OfG|^!$IDPUAqmUTsE}*LCMxrg%1xx2&smJ{1+Y>Vr}KcFvtG6g^hyd7GuDdj|^N^k}2z35QSf<6c*|#sORbFOnup;E4x@_s_W+<9v1mpMRy<CJhdkXe_CM?XrY_UU)Tmn-tjmj!%oT;Ig&%{gu}XHcZCLsDrY$KELceWcUh^7#?daHKH$ERX2PDSB^0hb4A=zl0EF5Xb3?+@RdLQ|HZfUu3H7#`?lCE7Kg_Uj?5C9&g7(78@DL;mr-MLZow8x^-+K(K)F^R_^_Osuo9spr=&*I5?!_|0SI?KClHB^l5{`jTu?zqvF><e3R)3VF!9@S#N@PV3SToi>qNRL#=OT676blq84*H$Y_JT1MiiTg<Du*^1jL9T4R5&~y#oAv-K?oNl6WXgNtqs6{u|S?p+X|(YxB<X8v*gJ0!@-jYcfs)(49cdS#)KRW%K~^UEQF&TTh0WF97|1!hCYB_hOj+k#)Q5WrH`<nSq4r^htQFXLzl3C!7L3Uge=R!f&qXw)-6tAysgG8;d?+_v@sa!dJS!frIitYR7E1Or5CUh7hwndz1V~X65&^4Zt39%<9H6mr(~4+1Y@;y$y}k33O#xa!p%~ZZ8454%Fq*&CMEcmnB3gn+v13`#5RVt)ZADkw&FapKq84ZwYdkoHdoXkdO3mvBE<5IQ_`Y&EWJ<^zi|xb3Gr!qDVFf@5@-X6F{Ymg!XNbEW?n4l(DZ=EwGD}Wz7)Ag9Gh$AgDrJ_9P1#}v5jFI?oh0i`g9R{R<^l-+LEB8g2!(1MvHh0al=N4sVJFl>4`>Islbk&4Pxe^WLw014=l?V5!3U38?zF`b~hUV=QPG43<+#)&!v(T3^6v@rwQdaEzbcQlHcQnWjHK;1E261u{i%}Cc|wyUD;zY53Mfgh7JhiE99)j&JC=3o@J`;#n|;{iOL2KZng2wCI2)Pj;)SFi|#ZYOh((S#r1igC~Si?9uO2}^FJ6fYx^=MrubKGC(kTB)L=vUZ&5xp`JtBOLe%-OuN;|N;?#VAX5FhII^E%yScqAPWD|+;6^T#TbhRo0m?OumvuRb|aI_^nPOD~G5H5}9$&MEX5lL+E6B@4=Ef|(0ZAmS^_2UU@E51g<4+993bqTU(ITn^xJtR;pVUkAjD&5(OIth-{nRg}9Co4eVkfzO6m#UAa<TD3PA;&ZXInM<K16Kdu2}|eg+`^8RaE;I71{DhLQ%<lu24*p(RR;qE!6H#d!L0DPICNy+0+t!~{aJ^?zO-{vws<ddsm4)mlTen;O_9X4hzt~LUcuDZQ#zEEQ~;MFM4;nDKlshW)}p>7bj~0^q1X!SVLHmtJKX4#JIvh3+UVpoMuGg`4nf?dY$mJp&xsm5w`VeP%O>FO7G8vzUW1(0D(J2Gu|NNf3%OlUgxPkv>_jeS(Cw5sOC0R+9#XRYptHsSr+i7HBpK|YcY9+<x}%b<yl8|{jHD9BIA@d~pE9*lNJC3PAHRNr#WQnSzyN~46?LqDZLsRvmb%V!pQ8cOtBUjW>!X!9F&K7DAt2m|Zya>m%&8dSO442s&Q8(8l1*r(rYEHvojz2f5ilXf3gujih8xGtV5FVI;S<r>7h5*K^tJh@2rkl82h;^Wj&NT{6t`n+Ck!@;DE7YipgxdAKMds=`P>SfKnj7!$N5e!l#Y|@NWrYN@<#5ZeQKJfPNGT0F$PJs1Wgv^1BMngDbkCp<IJwxwM*a?X`<V@y-a}wZ4P+0h5pu8gXNMmFXj}`plRhs#YJ>pNrDYVw%+Yz{1^Sda&o`>W6(>wSahnKa}dQF+d2sYby;Da$P*-@Jf&rjaNuRLau!M3#^_T{<`ZHFWlzrasY`90(9YLor2$xzM;#IcYY~)RAP&ZjJ{X3kT47#YOYA(Gg8@`z3INkwP4HLt*t9ghVlMH%s)9FZUDeuAnn%l|dWbpHxc@nC8~khDX*|a_?w#%w(612Wua<gmi##)>O7G*R7_iLx2Kd#j`w&e#8-xZ)UlTkf&S4m9i;QsjwfFDbTZ+1z1e86KOe{|UEx9b{9=`xY+g?t986zj@QjEi(ohIZmkn77X(1XcET=VgI#!}WZX!kI4Vuxx^j};wy=o&qRLxNNrU~<<Io^5N@NaB~MyKm;=oM+@qaunn-DF|Kn&V4}mC}Ow4WN`5*MO+7C2bh5KM~)z8woDGN#1R0gl+XixT&%ParYY74Q#X_vaUP+CGRz{qRw_)eY7cD*l5iu7v@YgJ%P0hTMF1g<-9a<byjy~h+PO|xxrEu&x-RhdR7RGcjd_#97G(gi-7uZ)7Y%NYg;sQJ!Faw!Z&3fb{!NfRbm2F72OT2oE@ZC_NzIl`m8m1G{;sku4}B#g5DYa3JGUmb+dGO3e?Y$(nhI4u08_J-|M*GXmhZ;@u}vcAkGwe2`%B&Fu+@>AW#awDf<g$-z^?49e{(=sixD#myl<F8#7fpe#M5Qi{}9=?-kWynS8u0_(|{pp1(~Jh$5@dEE}PT~uuGS>)}Epj6AV|a!GvXcBOcjplh9qX-j0Oljt@_3bbfFdkR?~}e{bIp6!W@*;81yOHlF7>LTPTjZYO&Zakxqwo3Jrfag;ufR@mNFS@;_$+M<GaL)Y5=z~;e9l<8<SUfgYVbw5qk6j?*$0Czk!-9zxu_y@HLzznqNx$NU|5fYu>wxN`AJUcDWNVp;Qo|b?C{V?w{@Co)7ko>3NrEFakx~m^vTJ)@YX#M<OW7ZYGU!3z2CzX`-o_v?Ns1b+0l~>9<D<seTJC<u@09GWR9y0UvATXi)E*%SVG$zmB`T)!wDNV~>1VX87seg7T6ekC(vYb=(b*7@cuJe{PHHo?tOeTyWd&!Maj-%8rff`#>M-D2igiE&y1OqedY$ZP!h{`9C(6JZrW>!HjWd&MYAy0&9%Tc_EfgicI=NQqZ*t=J2t*m3PN<)pxiF16XZ=g>+bZniN*aea0zbe9Gy%?9koLG2cq0~+=DZdzoDUE{kW?1jkP(wW%AhcX-($ROwY}5FIkR50_HCVKr@*sm9e9_JSRFyqo%PE$^bI&pWSk4Fpr$n_p^yyGljRo)xfe*LnbUpaLtUx9a-bDr*FEalKVTGg=HBqMlS{R>g<^Wf6#R9BOEd~moQpyo+&||}?%nJS47kYT=zv(-heOEd)$_!OV6XpV364GScV;yB6AAsW>tv<$4Lg6imJ@4*Hzzx?G(0Ckf<0=qR9V=i&E!?^g7(kn-3xI#HRu8uTMX5)bwYf#)ru;o!S*%d!m`>82)?A*SNZk2M(*+rKC3spnPZeNc8iQTa>{b|)3{=C9mv<k8-|&^jy1wv*^&D;pe+y>LJ08N2rE<QmK{r|}w7|6S6er~ALCc-<bPK8NtBkz5;-v(s0XwT(gSND8^+nOrZq`$Mc&RAAr*{cA(Syz0>8XQnB&TQH-V4e~d~_G?ssOWcs@?d>-rq<UqnW4)#&}XHYvlk&mZfm2;#&fiK$c5+T$31L!pZ~Z!&+joHbChq061(aLw_9fp}OD7@0*5+<vMu-J3JqUA#ng;d>jJDu>9I4@h{lc-z!J(0Ed!>Q**D$88-h7duU>>Vz-50@dsOhv>*{RQtRe&^g&ci%_4Wvps;AwA5Z-dx9AFe)6lacKN1#14%zk&;@ac<q{sisWdeVT9%=q`lbWIUKYox35TKXI5l-Qn_Tg=2YbN9f$D6AF(gPRLiOWZdnsKJW4}HiuE4!&O@VLh7Fdhf|uNuunSaTei*8UODP7Q-h?sWb}^y~N45{guo7m1P0_Wff4YqPvJP<zNQoz6R0pe`G!lYL9GA1Ws6!lTg&B!(^9%cvjh37#?g**+<<V2DcQo8DhygmMy`Hp6~GrCHuc$f)3vO97yr%%@^rs6_1i=6f|wECJQu(I4sV%dPxapjA^U<z--5BHj<GRIHh4q9jdZ0_uQ%@eFr{B3aOp8>f^qkUjYeF!@|Zt~${p8Sh9RJSJ9EB2>OrCJX(qa4Suv046hIqA*N|jhw}wNnSziVrtsJtBf2B$Te90_S9by0_1XTqSN#Kd8umJvW1$`G}I)4J`b^xB2~`UGck_WW?071X;FnPUgDdY!esgUi!~CQ%$KSO5^_ax%Z|e5I-V@Ep!hF84ZM#x`^YN=^TDaH+Ah_6mKvv%5#Ebxfm=HanvKGL_4;c&7^@PjSztTHTmeW}IHO%IFFFv6E05(PT$i!wXMhRXMl!vL>;Vdhf*3mbg3@^OrHlCXx|Cq3U&%fpaVk$*%ubdqDof1Y;uAwLr(CtOa5MyGhF(s4+dv4}?An5@YDD8ag$1h+eZbEqp0)g3TfoN>2@apd>h-EM?`beGwkKNTuXDgUKqiW#-4ctKd3mS@s~MHGiK8FK%wg9l;b?{(Msetl6h;9+#mLDVb!&d$&IY#PPPL(ooT!RKSm)ez={M`65e^Yo#^8=c0~>%!%Rr7XXpk8p15iE25)-qRFLy%!5vTK40c`E)<#c;12gZ)GH#o!WfOOl-sobw>g-)8fo@EA=_@jXju|3We$GmUnlE+k5SUOLka{*hdToPM@vYGg)Pyjr|Mju2adpD<^JpJrt<vm^am$1HR`XJU3XL4E&6k-8da?lei(6XovVEbf+AR`hq*$;E9s;a80v+i7vUn0uP%p{|hx;b!$S?XcHi3e0c0S5sz0s8c1L<CGYUSG$pmmRwZd*<KFo7|K=kc{O$d=m#kiT4rW0ii^pM4@DTs1GOuhNF2J9;}v@$Pi(PhbB)_JX8l-EFQlQ(OT+dd~8BEyz&{PEycu;3mgkkK37y4jfS#tFccU>d_F!noRAPnO&|a?r1zo0ku2|-w@!tihQFBjUWkP<9#)W2KA}vWXW84L7<i!76`~=9goJ2F3fktj6?&1zFVaaTM6@uK9!Oh}FO7Pw+HD(68YP>Q@|TmyO{kFRFNacTP%~i!c@-CWD%x*NQc*rCBl_uOP$o)<hY6&mbBh5%*{>80)Od}{d-8>3gUUmU^2Fi`dM>Xo5zmX{0PH;b8yg#zjoQXYKOGQn11)bO(<SqSn_m;OWMZ&bT9e`Ca&eWgv`#jU(xr+~)GrG3Jj)ydNdXTOv(q;iF1fLddUk$i^t~55%#YjmPCHNC+@0C2UCQsnMMu9alt?6<c@8jO|MuUxnf$4drKqjL+VTEV_r={-x7TV%-H};q&(vMNGF@J843*buI)iw0XpW(;Yv}y>y8Zjx>-xR@J7s>&Z)|m=ZaJ~JWkcoc<osm+%w5~=_g-!N%&zycc2u|P-)*~fzP9Ev*|JUMKr$SR?drQPZ~k=7{Pi=LZ+E-){n%V{&iu+cxfxmelWpfBYtDMN+cVv4r!3ueHdYMR9M!4Q)!1=!UC*hlsLdE_sEl!fz;@Ocv+_IJ#^C|tZEOBtR*l8L@pM@1Jcb6H<^9&Iyx85g6;Eo2vQ~t}#%A(14+D0vvXE-IzLKTW`DMn~j4j8Fld1c3yxQ$5zq(tE`LE}-%K5%rOK#nF*6YEy-C7w@l?YT0B6c#89FY!huBL0v&oW!5d#`)e47Hmz*Hqi0bH}o`+k)+O*w{1sS9KH%By^Z>JNMOw@0k9ldp_GnX8zgP%mh532ynS91{JB19zaw$eR8&5gtHz<GHXRD79Bci(C`66w@I>^CF=H@?lyCu4nj}3DiF|cB6L7pyvYU?#wNmoL4eBz@xfHtNrD6%2PQf^p3Zx31LM6683hGCHYzk2Ar&7_LP=;I%seSG(f3dTDbJN!LzyhSAqN2m6>dQ)MF5DXsKyqDg-*>I>N@83Bc81z^8QzOIbiVeD!aGrEWg!lxg)c-#yG7?1W!KC0(^i4)&U6s@&TyD0YM2b!U6^aCfZqh#Q=%{6B7gkXrN%$cw;#r0mOY$(35UiClrpwu1y!T3ty=SD@>!0APGT3Uf%g8K2fNi*3Wji+ufE}{q<T2w$^1Ut`kF&1m@ej59pbIB-Dg~B2s38QOv4DSUd{Gp@&hGeUC)F5Fy?KN$+urb;OIc^+G%aPf`ddpihD}0}gB|%;G(bGP;O%K@SvJrpVdT+Oc?{dOg(vvGTnOOU8$fs4ab66N9A6>r`>Ik@O;UN%h(?iDM-dZC(cKz@X6aF3N!;EDeR{TAB}+3yha2Yo)rig`0?bNzmI^A}^z2O^7^A#*$btfN;57o=l_>Uzf~FP(AFgYt!$g+A+3;-C^0gDL%W~$2Ws-#7k-o?1_Bi><tP%D2+dND`Ixbtp=4~o<v8G0jM-s$+d!j00IEBU;rE*6pBXTfH<B<X&hD`)By;TOV7keWYu^~#AFa?AW>joKmY^=0001|FLQUH%eJ}k2>tVAT+q?#S4SO@DVmKdT?{aON8~5fsD_6vyBib2w6@p5g<c=L%aSd{3Xm&+>vW}2iEr(B5nS73-rAuF@;MR+jW19l`%S(vM+efrl0N6b^-$Q{0h?QIs@aVnZjN~<G4pPwYO;RUj9>@f<D%Dq41p&ITA9B1b)c{jvio}y)U%+>_^KvQnEJ}v`_5BNkH^z^Np4&MuHB6KeO{zX@D%U4-TUxLMG;VKZ<G@glvRHbHo>d=u)6qmd^hG27z-&I;5*ayIJc=u`JAE3WBK`^T6o@vzM~K~WVu%`O>9`@2t5MBKn|PZ@*IC#=vKzqJ3)`_8x!Gf1XkNXmGYIF=i6`2r}}YJDZiv@U~ukLW_+I3m3NDBE3#JbI0CSRqvl~vWBD7qQwwH_+{B=OUige+{=28Ea#|P)rG@Y+RSPd=)&#G)@=ktKY?iJ?f+_XP4ZxuCrQ^-PBdu_Rc*<VKL8uNF%3rKwT8zh30h|a^aujwnTn(3(?mVSinLJh+LY83|9aH7HZ3f%vor*9J+s;MZ8hjYg`}v%rMKrjmX%%$J5c7@<DIjzkam==CU;+`miUKb<hp(ZbhA%pi2qNopk3L)m3gjNhKl=QSZdd(uuDTcw$biM`Gs^tA;D^WrQC{^pt^Wy)APMr@B9>7Cj^}b?k7t&ViAbD!WHrVi*jkCRvyP2Ox;PK_7o3eE`}y6ucO(I!0|Y&9rSG-PLT(5a%!|R@BNu9}^@fQxo6*+~uY?z;=hcOEs*F+!LXR@Qm<?<W0P~QHEN`cjgk+8ff4$Tf{ax9LhQ^Uf1pVDeDKNw(fo6)wDyM|NZ6LzLckxm5Zq1XA9%A9$5<cpudkLrs4R;PTdY4q|fuGS3fhTLJQ{ZIdXa<pt?%tM;79c(as#RQwf|KNN!HpbXOstKEOpT8sQq4(yGo$J9G?~QamS&n}82W2`2Bn9g9?Oc9{91jpf%J?WC>E?kF?@P5H2m!DVPr}ohey#;vZ5i9FqG0ki!A`&Lj75{929K#t$wE<_g8f*9+TQ1d+g!!ko)`&K_2MJ;6#&NR#XRJwDWZ;MNVs}z;_Ag;0?fgE9ViU_rEI^|IAX-`r6_QNM6WiX6r&-vBDaq1L&YF4SK-t>=-w@V@BOy@Yl@svbrX*=GgCPVayI$jr?Pp#@g2NoJnx@c`E@`Lq#>aAV#`?`YfO>J^Ja=V%dww$H3lIq@$PCdb=`5Xd8e+kd+rqAPvvAa12xPNcqx?Z$Tas-@YKB={9hy3#KE}c8-PE&R-BlERacNqP>p{+V5V5(+$2N7n5>0yEXHnBOjO`Z6;+TV2EceEm}Wx@yv(RK$n+>slDgsG@`@jh&;bupum!0QU7l_zg<XHWYQ6=8-c6HN05lL;Y<AwtdIo1mvLc@9b|n9{qOqxEukHQX%}U2r>li*oP_wP16KOmqkeLc0kMJeuqR~@jcqO-bR{aDMP)dxvrZ?drhQgY!Mlj&8Z}#B&HWue#%_N-@9JHK9$SLLp}GVoeg1h1q}B!4TnMnk6ZKE`8dCKHC)%zXDrMftRlf49%2wfaoWMh{<;%rU`~9+_^KaO{yg{r|02+Sq1<uLmVs%nk1e)(v?&^F?V1~6h7&;JG-BgPwFHSSjNrCM7u&tx!R}jlLcmO>DUZY+FI)G>UegQoV9a;AtoO8hj+e8v_7hR1%1-?#|AA;lcv%!TNH3Mn97ZGE}upUg(z$4{ShP%$a=Moh$t4dOrz=W(_Iac&pcXyYtd)d%cNbEiImGfzx90rU2D@lkQE0qg4b4kXb()Z@=wcfis*K;C(P6J~`4ZP=6^*(|y1g$-!03ZnWgm!&K3KUWB7M~XVe9r9v80~}@bv{DZMaj9V%+m^v`EWzvX+o!O$7z7mlbkw@hKMvREWyEB+`)Q4x&hZVn`T3g@5qPvN;Fu90N-V@D2Ym4$S|ecz}LCWeNp|cm2xHUcH=RwhJ=d3F-rp29a*>5&u&D>Wf%XFz9tlGdg#-f4oL%WXIyBhGi5%05z?qyqW)Rg1`Ts!EI8BBn=bGs%cCP2NSm?-xk?+oC)_ww2WTBI34Eb!cFupyq^!qq9sWe5E017QqoB-dh)AN-Dqi4*Ivr|@C+r3hK`B##q&H2yG=f`y(1SmI=Ja3_HVw|%c)|%Br67*39<k}WFh~_2n1RdbwxYKvn?|>bdB<GlIJTDziJFMC)<7ZTC+?_L0rf}Fl~LloT5?~Vu}C;5=N70`vKFFxIwx&2OM94R1&>mXkY@(0Mvhd{Fi4k|KAXu{I4n=g7=W3s8>xUy6jm7O!pCY)<!*e_GvG|w*q>dcrHz_6SUwY?7gfE1E={HTr6i7qUGy8eqHF3*0Zf6%l$!MKSbxv%T3nV)@j*}?NOTlMV{Ne*=8v~_=~YovZj9C|^nLD<f56G&6B}mE6-aWLXO=yFCG=ft8;<=)sn?*k62pn^Ad5QA86_QkSzwTZ`?G3+6z;CxQM={9tQaeU;y9T6t|&5mI4k0<NrEP3xpToavPz;~d7258|D!rp$hU@@g2^knsK;m_|2qyNCX>9?0Buc8M0qjH?0G1AYrg|46s`q!yiO6J_n%bo$pGX})_{`S!G&o~!4Q#ju>ZKlyut^EuW=2jdqXhH7Nbh+JTJQ0qzXpmlYg&9B$W&lhHnQd%L#asVRs^63Rl0*C?^sYguHMk<8mkI$l$Hlqw_$gCa7)*R{$frgLQbFR;A&;8R8K%@;O0>`O{jui{7dL#UN9?PAk7N_q%#Pbk6~|-L_22-8kA}O;;K4M3;rKfB+Kv@kS0`E*`6`!9sHVXn{%MO+_!hmtch>BiyRW&NA7+?U9o6|H^7=$%s&@hg(_AH=`GQDRnytt!65nA=MdsuQF=@##KT2TKPYO5plrE%Bjz!B%665E;*jLU*?D=)`q8avZC{?bibE?1t`S;u??w3>DKyZZ6DoS3bif7WL7o{4*Av6)k5uCNQs0dF%@6$xI+e`>A8qD+S16KliV1OBL+yoK`(kVrow&3Sk=IN_mbSp40DPF+6jJCl!O*HFD5s*nC#<cw4|HDZqy1wWno(r8)AhKg&PkKW2Rt-yyS&1Mb1^X{G;kue3EA$AfTrcA(pcr9E%66)i8@$e!LErZyjPJNFrr*WnbSUzh)NHP}m=W<51GfGfj;Vu$^T3a_qgT=jYn>H+ujg9qckrI7A%tDZ=k9?K+j9Y6|4QDJ!-mFj{o(lafs&UZ8Uv^1?;f%SkZxZ=ws}zX6UED5ZM)9HfO|l(fWuTic4_vUsd{=&dsht)j~a`%VP~>QmnH4^$1{!NGJk$)j%$7E+$J18~f^sk;<fa=z0u6S@5p--@OZ!fO+p2gPqnRUS_OGti#5<~FL063~5gN(TA+;SO|EKNO!?;}2hHzZDrY#;H6Ch#B2+AR@cC(5d<spS!M_LKp&5GWubT_{<!OqF@5ywYAr`j^~L;s;lZ!CUZfB1SBlNMP`)TR?ep(Iz_<!u<5PKS8}6k#spjBoTUU+w8XFt&#aSW2_kdv$?t6IFn^Dqi1C4I9|oz+xhFD>iM14K3lNA4VYDWU4nUAAk#wwLU9VkjiaQ3aLPBVU8sYXhs>QRJMXY&tl<;powVe0{Np*)*bhCAmp`6ER<{A$tmX*mc2ub83A3CH;2#WW$79STN{1*N4W)hY!WR!5H-kPZ_J#Z(w8o;<Bh;<_sks!S=y0OSEci7QxDnp1M?{O@6-E9OJk98d{3)QM26W+Bs@{W%MTV7=J>$4_KlM}`&E-FIuPt6Ys)xUA1feW{FsrUy@sa8Yxx|2JHal<B*nRAWS5e&8P%!5;6qy`R=(A?N)ikxyD-f|R^g(7!~C_x<khmfYs`gZ0TZzhuXul<dRyQpZ4N*Ym=Mv0gZN=tr@b{~>>c17tQL7uIGB&%$p9kD?QP{;CGXa0@RVSrctj;4RWBt0@N@Ya@1V?Dfg>sUarjKx9MDo?;*aNuR6J@cBVLC$hml6gm!T(noO?|zc9zlu?C?-_hQxmoPF@q2U$Nx}R+sjx{F1pI8klNJva_;l<oJ4g@$GqcSQ;jfrZGqGsEO}(MCSL^$@y3l_sV32HkybKj8&~&8z4aK$?nBTjwbFXD&JAyjhoAid1_t2(RNKdv2>bgMCZQcsTp~$4=Dw&wshvYP#VSO%y$Ze1-+=fkp5a`M(Q@}ALqgO4NcR79JOz-a0`966>MG+hib7z~#)&qxW4a87koD)algfT@E6~4nNf3~u??NGvWI4<hsBH0e-wH+*VE+e$uv7#RNC*-EO6vR4TB&L}gHfL#?VPyru>q50<#U4`ZQ+2sUPOeyLK;4s{<W>bb$!$}<CRt+P!z3HvGAqdohY2g12+(9yv|vbSCmvuITA@5l!_d+pGbg;=jEuf2s>SWq3}JJq3h*WLV>u}G$X($-YRjr2{QB(T=A$@+lY?HE!dgy9Iw${mrqV=3scs5CJOI>H_d7GcR^3(%kO4iXA4x3P*ucE}0XvdkUmj(x!KutT!M)^wGwt+XbL#87ba*(?T?N2w%23OIh%AG~+Y}C<$1Iy|NZyG?sriQx?SPTy+zXm{un?z=L@WxyC}@gsN5>HpGnLLKY`%G@0WB&B<TjzG#QnrxIzn<G)wL#ZOQ2?7s`UjTw+v+p;nOUqWn6B8ndi(ql;fg<5#yr3t-#C3-RsB}j`~^s3lmNmh;zSuP)vv`b^(qWoL6f%s}cb;%=eA4VsB{?Y{N1t?{?yL3=iexXBbp|YR(<7hKUe3ZxNYG8#Z_37v2PfAC%mj5C?86xAUx;s76ZIIUpPN8WY5HV*=dSFk^=W3gu-uwQXnN9^AVWvx*30F`v2_mgPC8og}X6-)pVN>O(Unak(N{bg1)_)t<be;x^(nH7VOxgt9QFIVv5!|90rN+4uFDcEEF70FqmyEi&0~m`Hi&LUUFv=$5-PJ9SqPjneq}Wl?1WHfL|nu#~xW&$x3r6&N;E(N=Zvu{c8$$|ueG`l>Gs$lKu?jbg}96&zVbFx`5NsW3B@X*|7fTcn;=m9fmMfewwV3wbmqyD9LE3mW>bjF1v-CW=Xu#r(1xWk{fYwS$R}t5ZmuzQN>c>MuL=U1hjK*vR~!kB)`c7IGxn!CRL^{UcrKDYjBw7Q3p0I`-s?6xtK5oCo$!$~D7-FG%|ND}K}v(HdT6xWYdG4CrL+6mwIvo^keOI=sNtBdOaD=4Z|bN-Io2iOfb2I)o_>T32SDe~EVGAGBDA5h6%nbm@{O4lT>Y+oK=G`B%EjI}ZKXub5egAhGXIi^w7EvK~@f)0_>&ixd#hUZD?xa9X%Nx>(x7_eL3W38$7bp#tWY9$|`rCrizOzroQbPX;!A*r4x~&}|EIMme%T2jt(&<;zHBg~fFfCis6Gc=a5sP;E0Vt*Kt2*l95?YU>WbG>61%twes+=i8#FCAg8XFroauAz%{VVTHM1_oo2skBdWnegYtVcXXfTp+fMMf8J}_UNgE}6v$OAETYT_L5NQs`P&*7&L$U9v6DhrP#R}_|48NV=v9;68H?o$)+T>Vvk6~=>{@C%S5=~&wfpKlJe+`00RRF+K#?6Em-`ePw<qsK;I(2rzSd<5MW~=ll-c=VL}_ZS@9sL7TOp_LC5;=cNo{crs&Qoaq>&@hT4w*@Xuh&i;yD+=fF9GuQ$BABlLj!}P4-Hbv9c$fm3jhdje{6}X`qv;+{q@;!2usr%=H_Y=llZA65jx*c7Cw|%tCX5?GT%1-@|M6MJ0n|LecJlx-!a^fpF*~<dqSrrTM1(LH^Kzu&$<;MwPHS5+9di^jJ5}Sb4M7OU+=);(UtviN(J;^lcOv)p-Box`g!K;5X88y+bSBAX2RjJY*FK>HqfZ+@q__A*gCzD?^?lfR$++n~cR2S`6o=)xI=*=2yJ<;E*i|?{98rH9W<xYX~+KBnXzgDYPCAle!TmwXk(xP8Mh5o;njeV#VF*j$TtrFs%q6F*=aSBb8HJX&@+dh~C>kitS~<w44pAnYBog<1zKO`p%oE;i+-ar{?nltlm#HMFb{ucLTb@D*d@o9Nns~>ezX(1j9OU&Uh&lW=0q#+-aApDB*PkJ%CNtfG18caWhUpZ2gnkp`p(ACwdten0M)Hla1yA)$!VlcO(Oz9gk4orhBUty9Y{TM#}|^Zy_-HohR^`u5n7LdGiV(!m?DLoz8LV6X@K{g-eNk<E&rcHrZz_d6t46bV(5A3hLqQz7mlOEL*o!C$TW>@pK)GI3CpnVA+yK85>Gu<~<&Bj4si8(_tgm%A<!5jG43!6J<BdJ6j_o^mHC!?rS75ZH)lCWGH^MktEPHm(!zC4yvSLIYz*SRVME{%|WP?NlgPqy9yk!@32}f#Pfw8P36+nF&%-<Ce#q@2qeh@-HIcAupmY1AWBhFy0XTs^Qsz-Y``Y_)6DIFc4enE+W$zIY({nsOu#velRboGyQJu5EO$UVTHFuy=?m0(iRZH*wk*CVlFk^|HY&9alE<j79>pI~T)mywj#_($QS^_f{0?071W2FIv@lV~ko|FzW#kBCI#@f&Xp|cdhISpV?f6AgAcz1%C6dzYujgl!a0)v}fyMo(oeZMr@hFjuNYJ@4e8=ba$S2?;$DkcbvWHiaL|SB@%CP*jtBTo6iKF(S>9hGfs2%RG%`xX`{k;$?7ZSKsr#j^wZ<GNutMm0SL6_oc*a^w^a)!k9W$v+(lZ^&@x+3;_vUS9zlF7RF`lOZMP!*&Sr7M|@ObYsZ>ZTf9U6M?RuQ8DPL%Q%@ZeE5vvd*+DZi7XrdOG1V;3AV+O|60T*OZWPmyk9_aI3shTWbH5)CU3Cv8V`vL$;k6uN9qP>Ul`z5rtxyxMTZ{Y}`#*SzO$^2I2rbG6CD7Py<QdzLUL|K%ZPI1JvXln5D5^Erpt7*MN*o8D4F|r#Boj)PRbjq-;SVJd9G8IA2_+vavbO@C2@GYB$5oK2x(k3WR!ZLJ2M-hZ_6Jb3(-^r;&^}qFLSkrKQddB_4?kIleZKzXXZwi&fS5Jz1}Mhs;`R^BSiFO3N&xE#l3ixg^T{DnN}6@AtTEshQ+5(?Le)1kg=7R{_uG!~|Cn%IH$%UMPK~7$=tZ1k2|Xg(s^p`wvMgR<=^c@(mHi%~_0*?bSF%1^&aE+E9r-3J=>Qh%mfEDKz~HnF%kH6=c}nc}h9*E)+Yw#2}Cz*S&JI8u4O!5501$MbaDmH{65o3MY+XgTcrFAoyRMB27U@8f&Yg22(S#GtQE^+T`m(l3y$dW+x6Q9CCo#KzORfnjA;7{_4_X1<49?b3wUt%&1Lyqp|$pBM&~*cyx+!ZaHZD0?bR|x@e%plMTnYi6v{OlhIkxSb;O1P5<4-tP8Gys&VA%(=Y3dzNV+~-7S=fte31a;uAE`NC2IXgdP+&VjWyJm*!0@G|mo18Whb1Bv|8G4@8$VpVCALZ}QK2-cFi`XaopP+27|E+jc_D(O&tL0lS|CEKOInjzm@Z-H~WN0j&xypnzuejdr*U`W?6CR-xHDn*<0oE~-O-04U#aTSuZi$PvRQW?Pf^vF)dXU7p2rT*cN=B8}|LeQ2XhV~lhN6fg}$qxq+JsXuDP=2mbz|JV-$Ni?bIoiKe!;(jiuSVC&!2eJ^eB!{2{*|F8VOvTX$aaKfR!kGssI*2eFOX%IaTa8;7&|6Vhadq%R=7}<tKr4Sz4Qb&{c%<@Wh?mf4p;LWwEY5HhOzk_`7vj~&SM;t6*I5&SJ{KG9!O~D}MZDK}Z*$0k98PRHUNf}>17zN$WXJKkT}dAmQC!eDD<D^4Q;H^gQQ~smscN;v^RihB67_uehLHkJ3>?orko^TM6%te=hO7{JNPCW_C-=W8(SaRU;KZjuf*`u9GT!6=l+ln7kjs1_uUK%QYmFLQe(@pCwNNU866%Re>Nqv_q8C_me;zhg5L~_Jy{66nU*sN=@nJ6$0hwPfWmZs?MD{ixJyOO1Xl}J3P*tQ|_Fp(oz8Y~p_W{AyOanS8m|*R9K&9h^pZ+tcFz31v_>PN{Qr_rIy1~OE1iMxMQc@E~%!OdAzmn&H0WRZHbHdC*Yl4eNC160Yjx&7>atds1_(9}!FY82qSNMy$)1!BVgn3%Fk@K@4y`GSo5>5Bs0*fQ{<8ES2WIPoKEC$d8aNJf#N*c;Q)&BB6u_Dwht<lJr)sWGL6eU`)#WF<Ieyr>nM=_Q%RAo=mAP;zoI>&I)<d+o8UGWE)-3>Z5yB}A#o!f(m)SlGJm@LwdwPOY5dBfkj{hCQ^-p7e1J%tctZ}%WeMyt*Vg(vW|H-r}XA07n2E^6Mhn?eYcXR#U;0cGclZPT03>yN-*LD{_#*9-<O*p&>))nO<oM^N~0;<=i9N@Cm6UbR#NfagXYUyHctU1=&R#-}#y7_SKW7m{24HJ2WMS}4>Xr$~P7av|7991YqV)are^!va~`+G;Dqz{m+BVR%#$%Sl%%C*6?NlE$lvs%WR>_ENsfFK1O1ZvO7c#!b%q6azK354gm9+Bh<usLV$znlr@wm7$s&AT3G%?KCrta_j`PP=Ju7hy(1>Nn$)+QqNyztk_sTW4a>p`9@NTmqPA*A&W_{{@R$rb2qf~Q$2n_#3%{`(kc0Y6(0$B%q4Iw??(wLdImAXg<$oruUg&us<GZ7jQJUOkeXE%#X=)7QqRa53w;X(z9%)TbiQqhm`<q^G&0I}Zh)<pU0CC+^5t2YRZS6(D_zdaJTCk97>A~h{3IyWUnQ<QO?53u>->95e&g^iK?3}89m#kPS^7h<XhCas^y}B(@3qvDW=jGIT(Po^*X%i#k7Z(TS{7%b(qc1MEop3#Q`U)!?EEH8ji6H<lf#DR0{(<_A=l6m6qDY5_?j*3y(Yg3>id&~rTp68mVqSDgG0-3<N<Yxg&L^znPKVjT&)*2_Hc!RlVIFl+iV@Y-Yreq-F#xd0dMJLmNGWpNV3XvYP7PuurdTpy@*&5PaO;ZFoZ<*h5%;Y!X=dDF---pgJajnr!KROj&Y*ND%z^tt&y(<CVFw(C+ChF+Y;2enq$_U901g!Jc>0l7GG+=$g-?{e<*M^f<Z=CYVZD!7H>)C?zAi{s?B08q6BVRr>YCAsn#oMr9^ak%yf3<!(*!-dhcI_d@78KZdJ|~iM5yZ|LRR7{o`pEPfMi&EK+d)giGDZfAKY|N-1^uPzuv<l9ce(SY&|AJYr!q=%k->rB+Ckf1*NmYD}ZbJ7rD0wL_@JqFZ-s9h;BX$}N3%uZmv)Ga+!BT@(b7eTXPi!s0EUCU2|MeJ!2?To-P3Y++IjQqZ;%#c%KL$#VDi^iP>L@$f%lD-Hxc2-IoyI&RhXzS?kslKVaJ2rD?ty*YOIVGR{3DU+#FZO0xs?pBq@cf6J%Dso+5dRf)ZJPw0ojT8$xhGqjPzbI{%*mlp(4?EyReszovVsp@1c2>8@Y7lIiDn)v;r}Y04x1Eg+%i}Un1zkLN$-jxY1dl8ELX^+}gb6MnvG>pf`uYuy+~H>T<RGa&JAxxB&XSnp6HV@T(uQhDv9AXuu~Jxkgr$LAd#i_gXQkOF2&KBf5k;N4t@6K+N^^lCP0QisLi13Bp}^wa%MVTNT0YB9B{9}Grmv*H>;-XwpJ;4Lr;E-2yAMPzqKu)fIt}C0$LX+mz%{$c!Q*K|NdxdjA)V-v=uKC!;VZW4y6kGUEW6Q(ej?CSQF+PbmS!iTs!;1(O+gVK!dmPmyB1U-P#iZU57eTv__4y->a>O1ukG@7G1z&c$kTCjf9Z&&yL%N6w^X|GeG%gfT>IvY_JGFkvv9bm$H9_I&D0Ee-|a}UY3G3=)8T@iu`3Gz1e3*Ds$a8^G3~`mQD1r{l_({{ErRSF-Gf5RDXKOB|KtP);isE$mTLN+hM;;w>xQ)^X+i594OAWpt#f!H96*61W5^h#-W?5*DxP{4p>7;Zw>rkpFRU?pJtPoBgUHKJWg))_eCrabAFi*3;gTi?(fAi0R{%ilsvl9R)?Qy}8$$#Dsuy(+kA8@JDZFxeQnZ6J#RE$tCLrk0ja=pj{rj^HV!oO09AweW45a&d_}aCa`wuZD^=<0O*!e~%P1%D>k<^n-5e`%#cei1AvkWD>;6vg#0njk9@f3Wb1DfQI?G?DkBE}RLGcV;b3VAps_VH%MzCdB;dsn*zh?0|qT~0X#SYI2<F0-G`)_xc$xbehR%wOXC(T|giYmHY!W}S`|ZK^d3?jbtLv5kBbKTKWX-ijL0ll*2XsD5Jdr@vx11z%<<lr?<A&@vJ)+4l-X3r`O-*#IR-`4g{!ND$fwekkp78y_5#FFl0fTNDkKQv&q0KH@3rzQqou(Qow(c2J$P1JAlF!(&34U2v#IB{WEGB&@v^`9RqlQ?RQLY2C(uTL4CyE6NA{mlh{Rpc~Mg@$n}n8|Vrfzptp!P5GY;!jt<MPrK3(3?!!KP;3EUtx8<FS97-rr4f<Q5OItm(YPmK8mg1x>ve>bv<$jGP0P&p8nDoxB$MKbJ}xC&7-P;OePe4E!HjelVj(F~I8JU7Sh!$T0t>u#(3gM1Xlf4qMw6tJjrgW-8x8PH+{u-g%~&FfxBvtU_u$wA<5gTh`A5*E`l?irbbGh$2A3a!iAPc9=%W!>dEAY|nIkCKt_Su2$7T|H4b&`G=e4*9V&qnf5_{Q8EvAwWwkUY-?={E&!C7>bUP_CD_`6=ZW%V$g&MeU$IwtDQ=JAga3nkS`YqS2wkD4U(k+e=L8)yh~&pPqc(Mn>Oa2N5a=McAb;T8E(lp>y8>~UB?1-Z^F<PZZ7-O5M;=r$=^!?dPE?Tyahr8&b+M>;;6Y%Aqt9FCp~=*fI!cMxxOfXPa^Oc|mBtK&S-IE_Vr?1Td%3pmnjP;!m>VMK$C$4&Qnc3dc>DP5~nbe3bInz}XwUiI3*ixG}u)LoM;GX8NGwd&HpDbMs^f`KQ0Hy)oZi0%b(CuIU5!+Uq!mb(*1(OhK*D^Iv|$d2pUH3)dsjEy2cK!_XII9;Viv*QL>F3|Pm`aJxBeAqZDF+%ToShOH8FO16Fw-L*V3R)G%2L^U16*5QiG2r(#HvVe}OA4H!5&rPfw)_Z<ExG_8C8VV#ZZ5g7XEuc)W6&H8HpQ(_wa9Dx3q|rnqym&dr;Zcs&2}IzLd!>U$QYo7VdAu=z-Y3>#UkUYz^{La{vWheL`JdQ6~m8M^FMP_rcG<h?w=o?*eeT}y4k;_+YHhY-&QoFU2MK70Ml6>yki{#0M+aJyyV2gL<h3w!oimkTBL>ghY27?123}Td~-7@w|)|U`S&O<o<pKFsBB|hLpu=44n7Dip4znM9>O?8?1k&@)m?DfWoi%mJG+2xC3sSFC_=z~%#zuy*<tl4n4)`dPZ(cPlv3zdhUSzsCMe%!Nph3}&U^prALVT7lEm{Mz|AU0G9RVG^5yR|fJZF`<<T9Lc;5$LMuA*Dsb)J;_bkQq3=3M*9vpQ$C_p5imtQWbj+qYPP)9i{hv`>Pw2m$m!Z9P|s}nh!Et(a~yu1UMQEnpt8i6dKH(pZE;Tl6hJJbqzhz)gHvyerjf-Ne@6FGot*Rst!r@D}tJD{kZ-y@;w7A9etKVaz<`_;EOUT;MNzBpzA@0S!if*==(>foP3kT6+w4?F+FR1#s34cP$OvF-VUAGMVcjH<M_aL{6@AHkr0zy%Dqy)|p;0wr#(6GFwoU~nhK(DD{ve^5Nn&`i?{o135YYAtU-INRUoY{YxGk_^j=(G{6)S~qA$y6<wUndz~VrSpK7R^gQVm|(&bf6J2Q;;qh+1WmKZ!JmTF$*@eIkK#nXMAW^7I}$XQrE&aei=4O#*>m*_coX1b1$As@!K1_^c4=J8_L*mve_JoUq&{a{Q}@}EQDDC|_3?m25GLG<H!J0(O5UgZF2959X-Bq!GLYqRJJKljGt~SdRW?q#VUg9u9KW>r^I62JyhF!f<K@uy)7#FlA1@s4r2;*;uw}217t!b4ovD*DfEgH<UzrX;osx_QCBIMJt7E5ZXkU#-$qT|w5|uVk8FuJcqtkZDU;Yl-%&yx{#_qZ9xj4v~Z~fae-HE%SQGCWcwAjTEWvYCuXLkARNHcCWZ-an2TMDPiX&q|zg+tnBSiLY+l_q^3Ad+~s${744n4ju0n(%UlVF^YuZlJmyi@b=x&lE;cOZNPk>NL^O1=_r3{9PMxm_0ipbgFCxo(*hYl#>RwR3@cPWp%}#paWXZhs#+b&yb#4E49vRN6ww<YCwu)d(0rM687I{6hu&PETZoN|0W@1NDW+j{$0ZQnbNwwJ<-k>_lYPx1cb~vii&1i0S8&&3GD^>U9U9EgMx=?H69)YB`C|#Frjl8AeFY;m)Y^{>4!z?`lM}y1k`3@<A1Dm+Ln5Cg7e+p1d(H^*Pj%cCzjYDKOPR4ud@@dCpnnL!9B@U>lt!L#$ZGu@2UZ(at6nvNUR7{^*$z)agV;&@EI+S!#UPZh}Bdh=o6$Ul;*bFhoaS83>4|@XvKcZ!*JxA6$ISIf}@lU@3?X)>KR);W~uxl*egi|Q{b3t)qR9JEocDaIpOr3#`0oBSYk7-Bo1AV!1TxW!(0bhwe1O01G3n=DtR4kSoc8MfAfj#_d;85w2lZY;<1dfjOn;GLKj`swYul9`dU}=`RYME%L4gaV(WG0#&Zzgwf#NDp%J_G`26(6tyGfV*zk-1X+<`@0QlmqwF9ijjjxzs!T8V)uvfNGYF_2YR`Nb3PiY;1+8bB7Y2cikx2J1v@hk~W+vgNJ2_cw?igeC#Aadbp1_wPEBQDBz2MVDq0yv|S11{WziqCh>3aJE5R|1^s2g@t=uACAB8rys*M$nLG+W=pg#PQ1>l6{~~qJJPifc6#|;@cw<k(d+)EPF(=nRq3jHBf^~0|H)KgwNj3S=rsaGor1NNSM?cGsx9OkoyaK0+Iq=0wV?>V8ckK(``K1b!{IKY~!=BKm;7kR=@`iPKM2EBm~23nGYwn%qAm8Iu2IJy(5~AZa$e3jJXj!9FKPK*Zn65iDg&^I!$nBXwWVfNaIL6f_XZP(`40!S#;=JC78(7dC1VZtovkS2#JOv!s%cd_aOtrz6T8hHbfT~CNvvRmC<qJlwc<?pOFr9iJ%Y}G2t}K$fb#BK3rLsT^=#w4kn_3WV+9W(?P>=P*kgdL`pYTM<arfbR5oO1OtSf=wO%)AkOl)74EJLMS+o0K1XBn5kn)wQ6ei!p);TmFD@e3VG&(iNKv$ACweCxx7zgWIfA?N_z?xsl-*H^v#OQy8LZqS8BDt4$@C5WZ@a7=;d>?Ii}RZ@XYDH8`jwQ}Dp+?&Y2#=<<|&UaggMDRm=lj?u4|f?Eool|?6vaWr(5YAqijq29aooKr~k`}Z-ry^p0iF_;ZV3M<z6@ckGFnPzU}?MC*^Cceg9pg->HGOf`j|*<BtbZnk}4mOi50j?tChTXfm)q>(!;K*Rn!D8e#d3vw3|JAqt@aDJlJS{`GfBCB0KNwe&t(Yqi}NZvFB99O=M1rDVi-tCcS`Zo}_Z&I$hXZ6dAvbV>&DV#jeh<>1n%qR0aI{vf5gQ!6VFt~&(L{ktoj_yPNFr`Jil%9oRbv*@TP=o@EL5k2s;E&fm(7$81)f+Bm$&OUKPoO8mxg_;Ap+`v&Pz324m^XP>kOTV2;pYv^FZ2POG^JT}HIWVFEB8|v^s3VG^5tMe>vwqVb*}76xrJ${}ao=gD<?%_k4{PhtBWNSxpg)Z3#;_9-hGh?O0w2<wwpMH3I==5G`Gp!dA;SYL(0@E7rt?~E@7=hJ2ocS$S6*8ut@ebL6W6ydZ?x5V>n<h!TK`3_{+3oN%Fo-oSI&+)gHx=hybhgkI2e*1-}+BH<y#}KX*-tI(|9||Xy-}D<2wqsrj==Q0=j<A5W(p>cGF5pL_oxWBZ@FWTt-+#B%+NeK6pPykhkCmnHrhEz%m~~5QvK&_pwFPsabOcMm#}!FE%(z2n&zCfdyhLE+z)P7YvUUKQAva{!VLIJd+0y4}S1Uh>Rn>QID>&49npAAntz=mtjXEWfljk!=di|Q)U@zWRk`<7d}!v3V*D!s!zd=j&#l$!FX*X#cP#-7j#@A4G{(p0|_dq2NN{Kg!d1s1Ip(rfgwhx7sISyEy&54gT2YGmz3Oz(v((o2_{eikn;kB@lLRUwUR0-3>aec4D}ue`E0M-Lj*ZE|L_Q33uOBEykdbo7y@cK-51PcL<|EuXjp(CL14pBvc;+KC19w72oEAWR8%x21c(hz<&5OPE}IC}k0t7pRX!ielX<d^k3@MuHXs$BmM+qy4=Hsiqs1P7UKu%+^J9DnTVmPvJ=l*R#!%9B`jsRC$B8BOhjn6HA+*<PHKR0*i1zK*i#_5hLQCxcALZ)@`@t%0b>G}tVN%KczsY%HlJk3BF%m}hQ*bhoF1+y3-O{ha4Fsu}Gji;6b$}L-!axJCL){@93kn2)kprhiLNHNl8<mHSW|NIzJ)+r&dL*MEAkuUiv;hkw8VM|LNYH7VjYr$jJ|56jqX=elWkj?rBO`-^rVG)KXtGNq#5X7~O*2w}$YnsMc{t#JjsZMc7r|Yhk_*NA+(70596kZBtDr~q6>O{P>emXaJ{LYJ574JQR=k}^Nn><Ru-*DNt<S%BX0t*oVc+<&tiDC7HE(RU+`6!5#SSa2w&Poe=#^1gdp$;KZPO~J)jilS>mvH@KfR8zkH+|S>%5-R)`~U6i)ayTrD+p3`aiX-OLyPmziXiMDWo*k*<IIN1?p@91&RpcD2;J2MF^Cte<$i~qg}J>0+S`C;rob6vPZC_t(TNQ`X#S(ch1s9OWf8rtyu`drgVF0M_@uUN<$6l;zjvs<lL?Cv30QPLj5QiUisyw520k?a_kIu{pGiiZ0%Yy)pUYzLMXw?<3Wn4%Ry0%;iNcvj-bO1THRxcGFCZ3iEDf{&LvmUrm3`^M74>flR8(GiOM8!w9sm~j5g(bN!mm~5=RERFx0)Pa+N*V;^}B>V@NH~!xLehlq0ncEt-ntX)S9iTe|C9saBe(tKn5$OIlq=p;%V8)wfvLVo_b!SunGtNvbR}SESgIPS-a@Yj^5aIde&yRN<<|NwSFsLp`xXJ!yIz71^Vy#9`@(CsORoq+y%Rq^ZhII)fh!<*GvcD2`rbZ^PXvd!{-RBfK+9($>+IwT<%9(@2lvD8hAQCWJOg)T0umS&NE!lDvX?^~^+H%be~9Gu;_-9_%cU9(k}atwfA>I=<5Fj1$uu@5S#GV@mP-JFnw*e=6&}k~+rK<5zc!8Y`Xi@{!|o8;$d$3yVsv2EUNg<z>owrBjO;=LM~_$_?`}@rOcN)7DZM-O{?sXj-Nz>BHi(#kH108oaW|hh>py0U8Z9rL%6Bv-F~<k|>W%b)Ul74x5tY#(-GbM|U(*$lF&z`y6)pB;B*vklV64gW2{X?y{Ni6MLIldU9ve8~T$N<;j-GmI_*NVWhW66iAkS+S&GNb&@X}A@A!IrfsjS*WI@c$5`E|M&J4zLc|9HEHXAOATBmoFK%R&?Lvv|!iDCVR!w7X(0hAosVE+q<VCiE8CFzKo8rL~IcvOAoj~PQoeeoM72l$6W$#5%{Lki6;jO#kx;w*ux+Ud=C(0*y<@=PEyB^66$>4ssO)c0`O6OO;_Pv(ZAQi-JQI}fMbfrh>h23JI)~w?HTUVyCq-hOtT2_%ZV~EB_Jl$f!7LS~_*CgJ?Nm;tcaSO$K`Gd5U<SwB~JfKIECeH@)T-$eAx8#*&QOsN=zGuXby~IbP!3qihaDt)HDP)QiQbnbx)N6eN|1%|F9<lPsOpwHzlQmJ2e<W?8thZNbjh12=WxRGqmzPQ^ul%<-Quo{5)M4eB`p8`fD?~rnh$i52@=*jK2$U_jx?9!aEbv+KMy_DBHP>xgCuy2|FY4Ic8Ofk*+Va_|PB8YABs^?q+=ZmG5N=2<+fZr>q(GM{sD{-U&dCYR_St}#GBP|EC#9H&!MMLaie=9#sq_h@#s8C}U-Z0*I#^EW7h;b>iT?4ooMnrY6KJgMG_99BvXVd3s_#+;J<CrX&h<4>Ei3)0I@K?&3J3(9y4A9LpjRM|WL2!HI))V6|3j&%l{@cY3AgiU7?eJuoMCP6Cc$1-R96qy>k{<`Cka9h8Ozo3O6ty4cUT*uZK#CU__3M+00M(R02m%7l*q&3U^E&gQ5@+9^kK*nOi)GCa48t6c#MJ>XBa`C0097u0D=GjC{x0nsBy)V%tw!9W*3RvE4Dya<m%i+^=PK=#}N=Hl<-vOjC#WqYLyNdcBGk+`h6YJ*&<Y_drr}lB`ldrjw(GSA__WU7wothcxyCjZs<$@xQ=j9x|&V8e%wmVfK$VGzn(Kpkd2pyIk?E;p4`-T^6#MZeyn3WtCdPjIeQgq$cG1Jswa4QxEf5f^~E8P7UbUAT8q9r75_sIb5pA>Jp!8+o<F#>m*_SP5WFi}G48?}A8M{Z;?tm(5i3(xQ5?djq18?RDs$4d<^V|@A6V(9MafNRAZdVaIf;76u=4?{#rJf0Si(Yfsl2*e5**2Kan1vTrX+wpyI-r$O;a@D7>|21Opeh|cB%ukbXzqW8-s5PHqbAA0w~Y}_jE&sKV274mzIO3O&0^j)Qm}I2^2Suk$9q9*Nv<z75$9&1j@DMHz22Z!cOXOu2KTgBWdl6G8k=xXoJaC9a-+Ke~?6A2276-I8ZcPj?DH?K;I*F_adIxfH{f4#sGuIma<_uZJTuIHlo(swbZtA*_OueLWVcdPF8uVyAAM;l~WF^(QuD4BNE|6r)#7jBO~-s&QoF;>dBc@Dglm8YX>k5Z8i>U#NH)>4d74-LA^6t5z+pKvH@ifB*i&CA%^$>zW-%m^tHG;beHR33<?bck(rF7bw`D_LOW_T;lW)n0qE-uD+gQ0Fja@rbDX{Vb<=leEP_ZmwJ0xL&w;7g>%B0}WJT8nsckhmb<B<>X{HiGQJ;dEy^QdpXhGXAkrXM=DU&V1HAn1i)Poe?!z&-Py7TJm;d9++<?Q5b_wW2L!?uZ>PLDOFMA_lAnE=5sZG8J9<;W2HH9)u&K4>S#?LET2YTq%3<iF|ymd|_usKVxRYzqRPV=dZ$AtFuwENQeYmOA$)nX&zv&A6PV8-qk^g|lwdX<cB?dHigOsG6(x_sB*-_;EU1%?ra%&frX$<kDzxKH}ghl_3s9PS(N`Q)C#N4Ny|21sI$o!pA{&f5AEQ!O98oqE2vi%s)x#&Z8TL>3i7TjkWx~%ox{t#$^*aph(f5C?Ir~Z<gXZU{or_pa5GtiB!^_X)qG&mF(zyAdOPZHvdZav3(KYw?{-1R~NvNIKe5%v!TSA8!we$g~*tUo{hU<j=#8zvjA>kR<;(JHk_kDb?o33@r+rjk?;zwR~M-)WaJMBZ?}Im-hKZ8eqW|?fpLthlwniV?cY$JIC4=K`vLG^8pT&a#0qAcDW$pZip`{}TM;ZK89;?`Px&#yDPh}y3^=!kn=NLhh(6-^1mT#+my_Zx?(3zAQF<(1!vSY6vsf~ZY!F^&Ykdz<sPTcYZPw=VcMUwsg|{NLmue5k({NE!BgaX4pjvy}EW<H+b-oqkvfkVBBwr|Dg%oIRvnnCc@3I!OYi0v|#bwg95}Q6%28myWqfk-@G6FvAitox`nnTUhe39%P)G23Dn`;8K!+mT>N%+W3!WCFkQ)$_6RQ5%Hl$R?$|0Pn#ip`PdrfYbigR*a{oQRH4u8vilhl}a4BNE5JxA1_^Y;?+(3`<L>C!uLZJ42eT@X5PYzOSO^m@K*e7h9;;s_1=&u@6S(#9k}KrJ;w-oM?cN2u3pIWh;w@q#8h2D8AAs#+Iag)jK8f;f4pEa~bNQVbN{uyvLzQWNMq!U@32h2tOOrmjroeM0#~dnx&<(vjIT1Gs}^K_;-PbS1!4QR^zC9#f#uSNLnM=*llLyFo!nQN^HIy$9b$f!ZU~|oGGWdo`)4|RqFYR*ncluON!8DeM`S!dyXxrheA|3B{*j}0VRzv39;qGg79rwuNpeRwJM_*u(mn&M=~2&;DR)+G*>lEp$wl`8ZN;p9<pS-NctDfnSr<oZ>M*=gD=DgE+8W&fEwpwrIQ`j$QB<E9;&o4f&J-C3*`KL4&nrWrd`$TGTZcX4fBQ)w|`28))6c;T<f^;5>v9ot>M!6JbdW48aRo9v(HadD)x1sQ4OCgpM`dj2rz;J7v3+JXxzW`Vh`TK7P=LNJFp2mD2!v_oW;}T2AfJXDm=6t^KS%-D)JdfetdHn!9Kk_wo4sUIk3fO$o#j22_6vq=j9;fPO$Iq4ns47mU1g;u<fs>iK6QFhtgrwF{axx)8rYKVG<fopfxRz>8C^_3Z`1uf2E#sJ(*{0$yGS;uz%=TF8Qc%&e_ik`Kmi)F{<uTY#WsCf>PPk)G7u=;u@D^GP~VVQM~CcNab&LGNt87<d_@E&1yvTkRr}$64ynlQh9+Ywu5?1sz<(69On-*>5~C8l8jTAr}WGfW;Bg#%PnLYGc(_9FC$2ud~Vr^8k2&%fE+T3mFvDP-UL47+9b+F5s8#*6e%n`x<n?of@_m8yr>?#l)g0LOuOdG&{etQ_g%xAvo~=o{;E=E>W^uLP+jImHU==kg_Pve?ftx|hE^}AD(rAp^`?Aa&A$}~wbBvV$#70Kqln;q80MVyz*s(jIairW7SIs~*Z$d}dK;N`^hdY@2s92}tu`|u7s=%bo+}#LnQ)mA@|nWG7~=?TSQ-2;O;-s(9)g`#B)m-G?CLFeGAuE5#~C{%r45pr%5V)4TF)fssML6fztG^>T+D`u+6GtDC%_dNM>$VbmwTM@`vRy}0Ey8$#&CRxw%Y)Y0Ymkc^lX#-f$zP%Rv~KhZ@B+k-)e2!`s!F0;RTmp3VJ#Xet}<=jp_Fh)te#Hq|KXR<M2NS6(2K<%leo`!rB+qnc)#3h|%oPgZ<4yc+3`QGz>nkf=$)hgd1ebFVN-BgJuV>?h5(=74%?R(bVB`_Fk{&-fI$VOgGce{up{8!b?k-(Km=o&e2%JSurLivp$3>lWp}oG)U<&ii)9{bS4{O0U{(c*{CKm;2R_RV2!W*-6(-lhXB{;=yq8-jpxxOUCR8!qF=TL3p~SgWV>X4%=(@i%PHMWCUf1p%0Yn;jnGmLXCjfy<bA2Gj2sq%%N;U!u%gJHN@Vh5NjEs-ZpbjhWC@#11sBvusqTyde&^HD$rmdEZ^Z$J$PM)PA4#JD59vbe6m_h0MXiGm?6iZ0JE=?&Ti1k9n-l6f4#e;dH~+rcbwn)+;aVz<iG})iMFm<9O}aEn03_f)SKtw*w<&n04I{oC;tGcPXH_<>K{uf+lDdUoi;Dk7{;|s#I$7r@@L^`;sSndZ(*SI0i3M`C6Z@dPnEJui=&sDIsLTF2O{7ty*8%SeL>AE=&9#M$$)$)%LG>|Yd0mBA010C8DEEDi<r9NObQOAF#Z5m%iGBnrG#P?1G{h5q-JxV!mh}&8wN}rcxNg||Zx3fxxOSqgX~~9OLTBu>$Z~KC*Vxi-hbrC-KqvCh_CR1YVR_e^S@eWb35%yn>fZblw95h+VmuWY+~N)EQWM%FyS9|~amnA`QW;p-I08fk3=t2gri!B?3wm-+?-)`EwO^M#cfaArgE{kGfU3^WR$!-`G#@N=G?+Aizt7*pUzlbV+<OJWF>}YyviFw2zNLURk;LO$$1^{@Y<#wv+8>oSrtNX`EL2$v;VkVpKt?H5J|VR3iavH)Z_;|!1kMrqP6q}NJpNBno{F%Bh4NWpiv&KE^Y^=c2`}>zq`riVgZmyfj$rT$H*v75EjD_&?gap8kaI}hZVG_G2nNooFFMD}IC3`j29P5_t3c7#q^r{3*afGAunC7VtwJKc(~+OEx2S)l`NXp&cRy&z3$(eL=7tgd`~SsVgYtwk+p(|p&|l@)+VGT({?6Uh9|P^US@XGEjmNcV6%r)CXl?G|1R!V0**;Zg)=mC201dxIW!ATiFAKN3-IG(1Gwjgj?d@R$m^DPv2=EbIT@Ci^58*UKTOcK|ST?xU<+<xbwokCtH@JL|@LZguPXa`iQ7j4yUA$T4a|A%v+}YhT_;}1%DrYooC)Xwn<imwHehcG+A(y6*WY_{=i1pEZ^uB{6#+e<*Y1|A>Yz>ZP_T{K#Ac+eyn{nJuEu1K6dJ43=BX#ogWgtu8Re@uu?JAY>@`7m|&Tw;nLC728rc+{lp@CLaA<SK2$oIU&awLVc{H8nT_sLW7K%Dh0<d%CUy829ME)oa+*$n~r0^3(stL>+zE++;R8j_#%YTZAzHOO^{Pdcw`dRYzUFVBD^+e<v5WimBtnG#jo2^nDYVMf0TngN>1wlWH>u}3vW`j&&p@(Aj^m0`t%qGd<nHKcOCXP@i_nd5~U1B)*3H*TJ%i=RY1aWz;*wUp3v5B@^|YJtXwhBi+ik}GF`{KHd;=^2nTUb<N4FStWtXBjP7j9*Pi#u)cnI|9U|E`8QpgI$D2ylr9$Tg+b;FoE|C2{VNT#gMuSx&HW3o$2uS(yAMUJou{_YbOKp^1!jHtR<56ac9m5j$v+JU=!fD<lQUjC-}@t-5{$IT;j=7Fs}G%ybR(s0v(}4U@k<S(0Nu6e1}{YE+20ga?SOmL&zV^YM>(<0CVvSxwZ^}6Fz;k`R}bNoCt<`++?6Y!B=jv8#D*{<hIJ@mt)e&7GsIHN+DVT$Akdr-$*gW03h-&pCsY1e>0&&dhdb=ArBEz!YM%4bZISJCa#QX{w~B;Ww7K#+B9}A(oz7MgZ!RbIbCyL!+z*DZfhO8-<dAEP`I7heDIdm?*30-_Eg>7+amUBD4fM(3+{p4q00{IxB{)a2sq0Iw65YV2{hBUR2wO+nqRV+EV`qy2Nxk`AWJ#4yyP$FPc$_wLHR$<JQybixWuD>3(M*-nU{BdqMcCFIY=S^dpqJSg!*Yvy_tQ!SuIdn%Dv0cGv(R*rCZ^BAfwm7h)J^^1)y(QbmA1aoEGPj8Y}GFlKgozKe4Rj-ItE0;|xs%P|LfaGVq!ihmF5g%>5dc%2r?%nF=(6FF~4hH@=K;VOWpFX03K(d)tDdJOu)QG?7k|oxY{G^G(}-s0N}QH0tx)w=qP`+~wmS^9axjkf%|rO!NitFEmgb=9OT+Qwr2@03DAEN?HfK<v;Vk(PYIK2wQdOR^wdH4GmgV%BD5aqk5NSs8ayMQ$04%h;HK~y4GR~+6suxIGpf^bdORNO<_lf68ETPHhbU&+F=kIN?PjXS-=)j^q3XtC+n$R9gNW0P1sB98RZ&x6><sN!$(V|B?GKtkT9Dp4|E0YyTw7=EF}EvBcHLp+ee=3#xV%^_k67NH<l@sNw3j{EEDcHV<x7f=*Vlo(CWqI?%&buU?Ytz*r8QR0)G;$;TQwZyT*)+8#HO>dgP^DIglFG+dP&+a>l*`ZaIy9Ayj~T=2bw~R{G@S2=FsWGn=j*3+4at9OrKSndUgwfy?Z=d9VcT!<xpr^`wKn%jl=g*sIdM;;&3rt3anMCQ%Tpy7OgBkf@Umcc@K_^cvTEDwPTqTeu-v-I2HFAj#k0AS4cjJKq}W)NBb6c+~_1+Oa}BAUvNz(q|o85Gez&?B@IL1oFq0d_qDX^+^J?Fafy)A*z63Rs7(T0W;SUK;O}UZU*DKnA`wC)b6mNsSyWU@W`Mdr>&NzRsVCXTNt(guS0yH_Wu@FAX!58jO5@PYz~kLi40w}sU?E?Hi|>kgG-p~Bs^%M6Wcq1&EfJiT7s{$aLcg8-7Gq=EZ<xPN|~r>Hq=W*??zN53wSn3KVS0%PQVxWPrx+8p1hc%jH$-!-Xy?F>k1y81;p9ihMER%KW%F>B2U)-%>ePdX`+G8PcRu|oh^{&59vAbW~t?`0v3~$E_&Mo$9^rlUcVd0tf6SbGWX!~Jby$oA}*FGzRb%?^qXsZF=Ma%LRZ?l1Y1FH0ERIp{<`JqQ9F!hQ%A;ta;M3X5D3ExSf3S8)_sudG3^%EJI@U%)djNH1{P5{k=`;-jk}JXr2ONr#Y+e6yjrAfzpF{ABXtndHmtRj4;mOSbmFp@jg~wTggmjumdZ68IrvG_&>La)1cL{a+(I<^$*Ev5Xuy#XTR6@qj3Wr3bPTKfEDf2{J6I|OeiTp7wU|3Vv|hS65?8|Md4iVqhN5_{lBBnW2tHyH)0E?55O>;V@{D2zR<uP(Q-)&!?5tr@SyKaIT4Jt}$Qk>Jmy88yYJ()+D7V^^y9wBhlk_1|G0sY@ey~-UVcc$e3s+7iVZ5&Tr*pdhj2Zz#Qgu1Rus9eqS_#hJ>eiXib%sK9Y5uNZGe5rToEhrU4gir_R)8Clwr-+eG)^(&a4k{4N`Zzj9{VrSUS<Ys955|Lx8vB(brSg0xV~~9Yyo>3cljCxsB?BXLQ6fI!Xv?gg=;a4SUDdJ(xcc+#FKE_=rvVuHOx`xKTSV%5VZC+Cn7bBu%)&-ED&PK<A=bH)IMgM+xkC79|+OcyT!9`$g5w)&;A5hd|wU>9H|O?phfJW70`H?QTlvxQ*(|9rky7*M(^$kM1S&|w1wg|6tDq~H(aQygL*CC#+ip`7!AFFqglLwRIs`iyp|;N4-YO8+1!Bd696+zwG613DEh7_d|Ml@tmiO6bAN^EP!KL0qZZT<X%*?(sAxO<04&@3@9~&emipHWUt^-MK@^8rh`9EA9*6?f^iR7IR&5Z(9T=k6=FUOuE7PmrH>MeOA|2N25SwK>i&~l8a33CzY10FjrV~4CX`1AFs1YELjmTwtl=z(hL@XMktK(ul)bzJSO{)YORv(A(T(oI;J5XlJ?h#eetaM2$2C8q_|HT{Srg?VI%&f0yUC#u07c^%#BHw?Bfq5g3V9+kb=F9Byc&6cK+-u0vL2OF7923?K>nTHIdGxWZQ=I5(iabC#wJO~U5H*#z1XX#5ZFg`dnJ0KAh-XoIlv4s1OTW^WL5)P;r|pEL+f}V@&-aWMqg=3s^Q5zh!W_j)+NB-$Q#L+SvXE?w1NvU}R!qLz6*xugV0qE*5$bv>!HQ?}qWJu0TF@2==adv49x2pQG|wI-7V}Nif^rR9(v7_V;!_*jQP`;ycw~>jl;e)z67nOga?r#Y^f8zfE3x(gU)p?V6d0NrXQEY$ft)Gf6a|YbF_DlTN?F@&g@$Gv(HSrnA{-d+9L<MRcfdGrL0@oMk&Bqb5xljZaU5NMCTCM}lFtCqog`^zPh2ixRIZ*5EnuXc5?VBiz_5}>Xj=XdWa6*~2yq*^y#=3_ML%8^#rNMl2PPGCgH1`)HZg+m4any=728vATSH=X?(Y_3B5XWq>Wq<Wk{-e|3il=_Yel}CENT%kkr)Yo!?7&gH@$CIrACj6PSd5Se2Q$SLN5W?C6cv;E?EOm|5$PYgv7tu(o0AVdxm!Mhr=XyJvH}pOaZ4ea9(GKe!tMiMlcDvCtPoh_fZUDru}Q?xn1A#x!Em9yN@{rI0X9!;trbkx$rvQ+_Dxtf8YydE_!l7-!EhO8knyVdHiV1Zp%y$86v4kQ!20_Ish`G!6B(-W)cHIynaPfa~n79c}H%j19V<M6A9CC!R8yn8HV)|xzQ#Xp2$8M10tP=_bXc|D4%R;hbPA_KXXQxtPwynayb%*oHRc87V^1lyd5h>WVoAglL%F{tCm(*rELaIJjS+_+n{EUnU@^{*ST5wVARcijT<`vX<ThS8jX31-#S{so4nI4dMwOfBBrq$%9+iU%?IeA$00Wbm*??WqyfM@id=u2d*1Kb-^?f*GzZ4B{S2yQR6Z<=?6rSk!mIaR4NaB3SVYx1Y22<}7tiCkiD@4t0j|%xbu7Kk*#lXmo-AI+u9v8yKv)Wyy!7NP3SyT5T$D%8h`FNd)7eBWDzE!xh%5eOggTloDx|Ct`};ihbBh^4pAr@R6l04LcdX11%;wN$d{I}|7X?cf%8^cMg!M?T(eiq2L!-Noo`*kx>5#GIp`X1~cjsC^`V7a`v(XcQpC8w*&r`AOT#b?6WBNq5UUP{kkkFJ`3wGV8buJ%vm1ugaB=Q`TD3Btet3>=xs!LPEBb*(I?ojyXJ?k-ObPC`oq_({ls-@leXk1$sb2{qOiK7F@{t3K3wNB8}z9k-mIPnlzWx|bJ4E11&44G44Xzekyu|9)CyLF251wSnZ&=toY)Q%zv(C<4@BEiW83xdKa9-s4XG~z5pj$`l`rj_t&*HLd0B<fBIMB1W%FktIPW4-(HMX~>!^G|<=rus%U7R1<}c4b;p6)X`@UKxCLwV~!`K-o|M#ynf{24iT=O5hoyF!yZ&4J|T9y*k;-Ya!SHS`8;CiNV3=JKpJ)2O4Tv6``tl-_Bs6Vb8l!6$IFhEcD??Vgw@bd<(?G<TJ!?`BTxSux{dmni4)tH%m8XY-$YRv7@lG<?}qUg(5C7cOY1=MikeDw`pQ3Sr~8G^+!jKsjL_OZZHxV^7?Xf!*TF%<#`C$FEG_~cd^>WG;PLu)Ne0m-Q0`N%&~W@W+Wwtd;m)?{i2nXE7-_Yq|=6meeW+?*m07I1mn%s9=&kz|HSr*2e$F{B3>lpTgkGZm$z!We(?p4sn#G*B}`lit_lCGH^~6b?Q_@jqD!T=*dVNGwmRh|f~8*gkG=R*k7hdtwzw>(#IhyM5GoLBT!>$k;f?O$+ou*-%CQx|RXKP|ZTdI*_C=cE(kn0~D1rhFBA*sA^i}$Pgpn8gwn~w-vh{0Jsmh}1tpJ*u6z(O=Q*h|sem_*TV8+7=6@Y88Coq1ig?}i&kcVaI?1sBYfElUU2+LIV8Te%O(x=g&&}((3Q)R0|+W%C2cWvrp<SHNfL*ngP%<!gI+>XEZFDs>U)W}|_wk<jdBX2Jh5#`9#$AT<;7IYbi3+EXAYsP032Xz9j^&YHg>;{=75#LN*5I27+^=OR(Z2)ZyWPHpmu@Ku_7EYd(MZ!p=zjAKmrG{@dYZ=59vWE0{KAg*HE*nK@SB_mQGfI-)Vh3oBe?d@6fk@=Bq%Fm_uhuz`FxmM!#_}vcqPWQ$9R>J4N&6nel~FTUi&uppv>tNx(W%)Q+LIeyWGIlH#~Jm!jxPKlnL<P12SJS-0!R39*Ow{F#90W^xj%RsNe3%`AJhpXa};#kvOQ{J%}@C$!DBRlMi8lTpx1rjqc_xQc$3^-Oz*G0^Aw+)%y+(p)76{Qj4k7fLKNj+sH0+(myZCH;&e>iQ86B=xtoo%BOc;?!jEG{X<<b+rgE8bS9Ez(itWKoL(IzfrYtnmJlU=?#P4n6(@+Q;vBjDg^HOHUo(aR*5-WUAev+4`t8l+hy+aZaCTj(>>r{hN_xgYgqBc{-$u&rD^|r-<;|})Y2Q>WoK*%v#NI`3>A7E4ifSy9GvZgyvk$cu2Lm?b6VEGM{(9yZma+dvYx_a<I`iiu1(uPO=i>|-{UHGt70IXn=y<#m16G^WX`}3F{;f+40#U{(zu{|{UZKbGQjX~*SiAE{B6?|efiR&yM6LJ~wbpW5{QEiVO1eWATUTW%V-%xBxEWdkCg@gkuc=Ca2=_*$ZupA?QjKTRRvK>ZUj{>M46~>I%g+H+N@w%tzPzwB^sCPoft>%s`JrQizF6QX*W0+-kjMk9D+R>@F)VnkfM`|iXcV`l{nk@EH_LqRIFf@h`e4-QO@BIo|sVFJ~MaLHSe4J1w;JlFvv7wcm&SZXK8iNJ_;x^a;9>8)i)>>*ibqy({Nj#-Fc7!oOVw~%Kci51>309qLEk$hF`xhr1;Cc(o)w1ZBs+Vfm+(-0ydeY3A1F7m~TbG5t9K^U*m*?Ux+|tYV3SVhkiJ_4kB^;L5<dJnD4k=VXA;lY?R0oS1#ULkmEZRAsf)qzadc>74O<E_w_HRUa<HL!OcGfiHv8S&Nmm@C#j4`DQRhI5HN1eQ!uE^W5aTcI2vfXygL#Vvy(A*v_`LIFf+h}4r-x<$aX>oZ9zDZ!pd>{?XcIhlkL;Ta(2JZH}Gh$Jj)t_uCqXe`ZlGrARY8ceSO7w@e!{@fZS@;@uY%6byLbfPa-9|18WoPm;{XdYrI;}`mBDYO`y1@}lBlzH%49ZLCXjf%k8lRv(!r`J7EDBt~Igf_D5fP_I%-XMOtSy!rS#=0?nLIP)W680^<@mF!Jog#4es<Z0ctkXB#{aT4q0*g3AhEbQ{$pQD;lGlmS)az$MLgQfo?tYBqwC^FByXK+_rF&{0zh!}2I_Fz{dLHtb_TP0=xjoxGCKj~pq#(U<qY6L;%FgDzQT?giN_6RP2s%%^-IkNkY%F;gHY(y#L7nCc1-#Z!uGCf9$u^Vlb8t*9?D>wcb?{Rg*0I-q=}Tv4knDcn)@j_A${O0r2eG}DnM9h#$ScYAX#D19e%a|qYaK0%H9kTzBor=e?AC808gOqnpR41*0#onMxh#3u<zByaa1W_oyoy)Es0iTbC>?-5Ip=TcQx&qhg`77YYKfp>tE4l{)@HQ)L}`;nAY-KvixiU_>3*$ZfV(K`~PW~>RWbps^7^=9t!k+z_Dhnw(o{42!St>>>*jNKnZP5FY9#z{RHwt>&5TX5y-_7l!JFhKVQS7*`sXtN+`h-tsSLRj3MlmqQ>r!UHXxXJM<97jt~7Y6?<)ukm4r6T*^M)cWAM@;Ts$kAS?<qwOwpeq8NFGJ5is+;sN$iLuGom%i%d}Aq%Vf2xgv<R!=XVwU_VefHmQdyTA6CzNatFMIODK&9N=-NE7d(Sb6tic8n6Gw}A;SxQ_cX12{L^4>dn>iDO3W)le)zG-+Gf9J-gjZxXI_ypRnb`5$>!z(6m?Vs~0jbTTe639KTkO)OH`GHrwzUm&3fW*~6(9FN*15}VdG-pF?K20J1<ePUB*jA6~t*HZqNhpNr{%`UbGIK<AeK-a#zzs*mH8PLLYT%PbBNB8z2yuNHBPCBRu7dCn8->A*H*w&-*%qIY%qIZSNWCj`_F8EDjb4*h-I9|VS|72v++o3tYFLAi!L8@BZ9kQ@|tYt<6zn>zDyW)Esbk0&&$TA>!^DL}DbVyXpJYY@71c0?iJlfuKK&oHrBuRRbuTwUEieBvOk-Ax)A0)aJWlw#<><d8NfC4Vh8Ufi>!XLkGsj$?h3Oh<_H{<Ma9v)Z&|EmOP1Ea*-o&@8uO!;HGK*M(}KR4dSfIFX_{+oTLzGuE0r!4`NwbLddwogQ^s|%-24rN2)vs7r&+U-7kKv`@t;Vx9CII@J-1Yy-nxcAB-(QCn<pf)YIRl<$om~cmYZo>;Vo3Dw^H-1%g>3wv}De=x^JnuwOVerDTQk?5cMwYUMo*q-BhveN>lLRc8UQ$_YbCbc&hBlvG0C{Og@|}F}z}wEKj!>IB9qjXQ#k_T8+`MHr<t^<9_0r&YI3@LUWgS7%s6TbQriM9~5Kj44>fA8bEDrOF;#KnTcu%r_l9#PyYS8{%x;o%DRrHc(+}oamaI2fk1haLiad@ZD1DjvDCB5;SCA}5))v0Ls3H?AD7E}ZQ7&Q#cwO6{nNQ9S?cE>q+FO9JA{urd9L5<=K7>AR>G^6Tr`nm*?;|Em<9#RK(^-z3H%g(`4>!-?+K-=p51&kb;0{SL2vMtXg)B|}yW%Owg(-k3t;%am}rwt}}^`$P>Ypo;gR3jz5)XTq_6_oW{Qe6|2=sR2_HVy#dyVVr99<xKm!Ez{A^z{a{Ibp|xEI&O5`6MfZ|Hq_aRr+_m1eu(RVT43FjyhQ}deC&4O8KGXn8CPNnLxF|KK_wJB5?o{r`%FN^_l0n=E0CV<G0k9V<tR{^E%&zofyz{DeFx0`g1QwIp#|!5DEg5;iBxHLS@$G#Z$jjiRLGy7)XIaz9l`ub!j#E1{o~0sKqCXST@WbBE3Czs?-{=*30CPWI)A-?)3{<*jXqjh1SQoBDr{@B3x|EsGBZ*6#9KD$)O1U^2>d1i2Nf_L>`R(_EVLrMBdQh@$M@!Xf?zTHz4EH@;1N?sD`Obm)LGG^7#jfA3|cY9%jfqdSlZPZ%|T4+Vf6$P%E5QQefUmx$(@tq*Ayn1<BjhH5A#k2os0}0^}swy8axMEI;yY?IgB>F1#97enmK5N=jXGC-Vq~Ln|}_FF0GH+e;W(J4`mv6{CYVLm<nu5N)&$?qG&rppc8Exs5ODklC)<=9PSvvWYKh@6RZxm2_m2(!&Zqa(O9jmsx=pVz#Jw2?;yx!`jMFo8^5AIhk==Mv>4gu`TcUi=tDcI4G%^D<{R!BWhxUDNKSi<;_mS$mI%=G2}}CP(7}uZj@C9u`EZ(c#*8UCcVi8ctTb8p4g!|`&@+{muKQ`#;>L<-?AN0gD7D4rpnbXR0>tuMUK))D3{!8C2>17`$ChZ*16TLZ-hccpIsDDM(Cm<eOZGQXmL~+eSceRv24PC-L*-fqcEVMgWx%2pyB^uhz<cBm5^4cju#ZOsG=%i^1a1Yd_;FFS50DswtUTCL*_5mH)t)e{P-WMxf%S;4I%f)mqR$tlxd-7?|!5`v(#wg-yh%MkdajeO4L0giQK3bWtAJdJ4{;boO&3n%(xDz4Mgc;HJAbgyfx9-f?rZn*9b{<ixlUV%4SyN&|yrLXa+Xs9L{SX;Z9Z5U60u#4OQr^@nI0^u{Pb<1r@|CVIPNrek&23%Ff6K@o=jtnawjN;A97<PIi^b^tFk-x-P{n*yO=AzZ}j{4qVdNB}ZDa#n?zwgzzHxah)-vwY5G#U-}=S+aY-*6its31DlKTqdg1X*K)NblMmIjN_*KMTz`u6vo47VDPQzC%27neHwy7#cybB-hUYC;^~VJhFs<-BW$Df#+$OXNWR4tKbBMuZ!93JVR5&`cMiC93G$0eI-)t`!p5GCMk@ntzSLQB|9{e;wU_1(denAhR!KK$K(FbP=h4wo?FKl{xQGmBz1`24&h<PEaBk%-}!O}w@0|+BbLZj2-x8t%{v8IFaQR7J5AP0iV0JB|C{Z~Qz#yf{kbb#=1P`;lP82DlU#*A27`Db=VuLK%8EVV;fH#_ahd*2%Vwf`J&drXLK1|cF&|6(u!><+BAmB`fbZS|t}DbHudG~!`Vh3b~xg%1qnO!yU{tD(S0q_bPZc`PaGQ7Ec{9=d#(F{gJ>UwaSlM-Mc(cHn?<(z1ShR2To2iph!IRZ<%Sh9~B_JXE+jlQ`%u>vjs4TAgCn(Cv_Gqd^GrvI2qW#$Y>yQE_0nBuwMK7~`ILSmlpFy)#w=n8j5lZdFKqM6DxSjjrJVl|uy7Y#5s4nD$_Liy7Vy1C}Yfblu>C-c#9Vfso~{dF~=&s3{TbTt;@eC`2K3aFuu%)V&oZ0U^Llp-Vad=j~VtfHEADL^){OFda)t3xJQ<>VZ<@G)ung6uS(_)t4t5zLwt>W`A#b#m$`eJ(j1K7Os^#q4LjzVUdWNHVjq+NPW}=^URpQkh~3}j3ll_Pp(PoX~_M6{<9g?quLkfMSC?(*OtP#{$wLIq5}mE8Jx!RlV02x5ySjWH5r211GC6dwmJyoRM1k}^Wh!ifN4p!X*MM#`XttygrKdB<Kt*bjyH#S6|yU@x((vkHA!L^s3(NMfXNK-s3ufKNFoqk&Qd<AyT&Yl<=AKxp#abEgVelhg~10`2ebG<I~KkW_>`<Hh+{}UdsY6*B(sSc?pq)ig4RmL_gl)R+1vs@RCpVA##N@bBl{W^GF1(?)xQa4=wHjUD#<$CL`Ny9dY2Q#u5cYsb+D+*@hRSDwXJs?M*7vabHPE}0oXwI3T^Jg06I@g0B@z)CRP!p(OZ67CD}i~pH;|S5QesW=<$KEUw-J6wGxc2fJyz!B+RrGG6m=`nVC-ukfbR#XKt)u_WBs)A(@D@yx;B4^P&vwdPW7g-pSzv1@F%z2G_)zz?E5R$i9OAPG1*0RVp9DjRZL}$kzOzw5`zdL#iz3zsQWE(5M7y{mq0ID8%bXDchao*Mz2I<K5Zbk!>q@x0}|$5LYS1F_uY6aa@?P6t{2v6KqY_rWgXcWp@LM<o?!&G~Bu<m3>SAMZC*+C1FgVipJ3(i1hJt&A)fJ;!(T#iU?LX4Ce}&RoP2Rn+R_eexDgi`C1;5;E0b~*j~I`>L3nU<8)LR%EOb2y+g!WdBschJI=|Exy)8UjQvulh*f48KEG&4yKUDIpTx3>7LAxCK1m7mIwc|aK*;%q4fx{EO~pD5&5{=p4umlV8iKPF1906|>tfrk>@s8fX+jC^<h;~%r<_wG77wozi$9Uj5~ZC<ZXBlRFTvz5CZObl)k#SjlL|`j$SW*|H$bZv7yu<Aa`}?<$z)V`sIj7f1y4UTp-*ftS{M7XzR=Z*ZI7zfhfCsvC#tt>Nkj`1jWSh!q*VWQD3JQ;!<XQMx*G00*bTIx9yM%|)>d5@kQ9X{fa$rov<n|M#i~*nYvVs0o+^_(Z4nXZS;!%o85jYs>5??jh*1RtrGV}_<=W82pi%TdFb>SHjgkeY#cVECh(wXjh(x$GK2TV)_R)D12YblEedu>~TFfPn^35~Ae#Y{RHIaMhx^*HXR(V;(-jW|_DCM<Mvj!~HC(IH<cPfEo3)@7ER8q(_tqI*C!3}*445kcNPUV1(k~l?bLURc6pOweWo}r9*PW~-v1M|_<J^Th2X(rGwIN)$D0H5z<OS_>=<zQ;u2wtpV;=5`wNCdW*o-J<Rw-c};rX8pwzu7Co{+Lf>d@KT*dy2t*P@@%Q;}<mb^tn^aM1;Pgm3oP3()efN&=*N#Y_aO*_?oy6!tI#WCdkNxE(QP^@E!&vpewRe@*~OpA`3+o^1Y<cQ6nxP&POnfvI|5hfBrDaof>#*6nc(oY8J7EOvO-FxIE|lf-tx$nPQ<mt?5KdLv<H9X>8VuV%ACPad!%Q_F52v!RSoY5OmN8#vLEFr>lBz>`*jgtDTlMK#ExXS-CTl2{MBs+=*_Lou*5r3=e>m4D@+gBYur~4`2beM9tv012bgmPSoxlR@}{oQJY;j><Q6L4C<{6Dhp+1vlyf>8F6Z(r_XaYhCxX-c_Ghj)yPP_j{Sl5-{4q0_~m)3s&|BQ<9>ED1~>T~FmmKRdB@6U1vYa5TeEyq%3UXUcd2(e8ol!I@vPprmiH)Oh09(u5_aFnFdTPp^@$jSPQN}zwxL~Y_(lr>+o}RP7hqMmgg>ZYPXpo}cHq9V%D~)CcfVO80rrJ($rDwmpD)fqbe}p`<xD%UYTb1)iCR9RU8$T2+rroBo8p2dE@83aQW<_KG6KCR9pEdxGVx%zvMUv>+PPxF)fIO+7H#A+#-53)>>fYd8c16#q=5ziWH%!%;)Kb-v`r-*NQsp@sbcck>`hnc94l;yN4en^yHIf1KQg;FRm}!#S;Vm5=N#54bIc+qi!l_qn)JlCYNHC1_ki9xxCXygCFcV$Iv)^n_!cw$kW_>eP5@<>>JU{k{kO1m<X%Zn^s)?d{p?2gR?F;W^+aR8*{swv<L9re$XM`}f&ukG7LHLRGTK>v5bVf>sU8L?LjZTJq@1Yw@$VMd%*pQWb3}7KJ=HgzFy?!LTP;W{a?fbd<8@AC^Fv<yja4%_2JAj+NkWxyGpWn<oc#9PWe^K8aM42-_2FnyL?SR=+e`RV|MRsbRe(QCE<sEvTut|&_J5T+9YTB{#?|~e)a<v^PGe!4QDUy*PT=XzcRf&EQ>MCEmBa>Zt9O`CfEfyW+ZrEL#P6u|Sls4oo4KUd=|9><<&HaPD-<-ftsD`Lp7?-CqdI5X3x7lhd{5khE{5uqlaGBYxY^fk!K%y#^a|!$0v0FSuNwNh9)WZo7-7#Y%MAC)cW5!qvg3e7T|;dPbo<uL3PF4oea4hbVxg2ogIXj(Lr{4k*9V9sLdI^Bru7(nP@BII*@9kZq8p-lT75eh?M5X;Q^-d%bsUNJ$|A2L`$ERJ7bO7#rAL0YMR7i4{_<WuDmGz-cESy`V}&IdSCQ&;stBAIyTHK{Y*WaR@7L`Ab={b9l)g3{U8t*^0)1%k?*i45(GAau2Wq%W=fra3qxtghN+>Iqh<Uw;<-)<8eaq;ZAC+YuQ9V)IX*nUTm!=&u>ZG(!vuZDvj4`q_Trf&P7une&UEH+0jgQMiHNhyXtI?2~!$FYi@lkK&QxvZn`QSgE4r{6tY|@TrGmc@N-krXv7@H&~#rsQPpCZoYccyLI2@W7h`9T1PJK~fcoTcXq+@%{;kSVlDl1#OJKVGM%vNIv+R`D{lxjT+*kfC#Pz7@!899U{M$rr)SVqJh0m}I#i*<8h`-PLOeXC_r2<5KVCN%R9MMG!NfTGV-?CLY8HLiT0=2?5G&!vqPEMXRN;(U){67}PpNj2I6*KB|W;d0_nhDa+6i5*wS8g83g;O%{H^(o#4Az<7Z{k`}7pU=Fd=k6_m5wAV`W0Qc&IHY0}czS@&=e!a9)G~rWzl6moU8U=(Jp&)0OJR8?8FUn{<wB&3tPfJ6?56WDLk8t+Lm9+1!!jP51b+&C(`dU^DS>*G3=$FZ(LQ$1m)^C&CQ2AB2*j#NrQftHB!3An4uvlOTI$MiAVlcwd?KQMTLzsSD8Lxop?3C`_dwo*KuR>7(`lKY`Xy*8!wlG=rT&QbH8(2lsgyrG@ib_&?6VL|QY+5vBE{uH@Fv3E|aqk+r?L1<XL|!w(uIJEjtyQrb1u67)R;@`dAoGyQod^B*#Y*7eY?`B;HUR+TgF<J?l6)TGnlzNBq7uUyN5OP&yTjsRv$GfG9iF|#<T?lwSQ)*9(3JBfSNL8J1W8fT<BU(4KeA`L;I_;T6mRQLXxE@?2#WE9C0_9w6Bnw@VP1|W*`Qfg)i>E;ToBl8Mhl0RrCf%TzOFJSq0w{Ts)4T6o2Drc86yXct3nQV%<$iWL$a{l(Qm*J(A{)#)DX^xGrY#C=9zs=eGW=G;LWaLXS!D9ZwpH(s{qoz)`Y<Uze|@9y+&x?3vR%Sn>Swuvr)vCL)kFa(sU`<DcNf-1uHs4{Q{1d{&}Jmuy1||tYx^wh<XfY0Gs(|U=H1GW|&=iA(DOn`VAwdaw4u`Vybwx4O#WO*W%^fgk%-kc;O<mv4fD(jW<~#kwF53kfr6Lhx4Aqh{jFIuu_3$Bb?Gl;_S+MA{nMjiciRyu}sNRK+S@a8d{m^L24o}_pu<FL;-Z_6YkDee1v>Zn*A4vj-|s+;Bz+ZB&zqq!vTfj6753@p)P4#gN{uCm;s~=4a%<nBaHf%x&D#_(*jkFc3`=&%U|@+#W6s1nx|8SpORUqr;1ER<{p0fM|T=ZdWf-W5Y2T-r)#4!yU03QMyl<iNbLUp{xhUD!354dkz|vKI>~BEd(p7Lljy!7Xu(}i+v8podgyvaxX~p%61+Ccw(;=4E2~O*xQF?Oha-S1Y6IDZ`|6`r2G_S%YY}FL24kfptK?}(wd(e01V<4*qKuS-<^`|#=s#TbRNR%B;8lS+JfW~B&XR(bW875GdrmMNmw1%>DLJ4%uzez4Mgw0V@T3nk=YY$B{OaEq6ItRKO~V`ozrEaI6b5@46<Kf6_=Xq;fFY{U(;O`E&f99t3zXOY5Gx9co77gs6~7j7h*karSQ<OI8YaEjbM4p(L18CYZ*>?)!5#%;UM@yLk^tm8JI?I9CM*(4btT%MZVrk!v_e7$&g-3zJt^bLgJkAi#LDDGFARbEJ1Rh!#+o9^$q4yo0zVgf6oP~JT;?KZ{oW?$s}+UbvsYO>ppVrEYFv{aOZiPDrdLje#8PQFkA%wrS=_P?X*y&$N*~sdxnvW-d7}AxawMO}<{P5qZAdV<nF$3eKkn9~x2j~2eFIYRhTcRu)b0F7P=A|9x~4WcnOi=s2}fc<L@eM%KjhH_WA7HC1vCmxVLP%Dh}d-xU3vjbJCYMSlrXui!2-@uxuJfJ2pbE`>}9K0+Fnq-mFg?TgLaN-<G>GehNjyRmfF~(p(4sKu}7Tr?Pw?!zX<4<SA6wP<R^bgG4nSDEiGm884OPJI1|@-bpYrm4mqmX3?AMtIfeRwGOi-al@#e>6~LwBC}U>)R;jyqk4`mTy__1b<iK^8)~LSb+fnyS8*p3)NwBn;^Aim4Y4>%f5ar61c&lB`<oYR$Z#{B#2}{3mPAqS0h-#Xv&-rMy9bF?fYC#H1znEb9=4Cmx2q@a9g-tkFqb3o(1qHJA42{ElP<^0BA)13)5pSXTixMYZ)i))1LB_!vd1T>n4bl>WI=-S615`Uo2C^@oGcKvNRqmR<chZ4HCmgTv15lof{?`ipQ|(M)0an8^Zorp0tR^?;q)H4c1EEB~EbGFE19fKJ(8pQyQ*XtLM}Q?ry{|d6e(YRFQjy;;-^Dagd@T;tt#i6qL_RK7zz0MSJs@hD9kTU8vPt(aVzlP5s;ky)q}U~J+6(8&SZ+jnQ3PXY0=yiS*>OA;=Cpp`V7fzQ7+Wv?MMc)50v#k$$;L9Ec>OJ(sHOGk*I4oZTLq5a#*~$1$gn)Rw${d`85xKG9JIZ<%o{m@mb!jL8hBK@U9og*=FQ;GE@YxXZcLlOEKLL17o`5A1CvNJ3~rBU5>}QF6=|8us>?)qXY?vg?Z|^XNQRHiN>E~%lS{H*Bq#naY`=`+NN{6PKyL_NN(p*f&~UnfS0r|`YbG+Oa5XWRxsDjT1|H-!>j_yZn8SGC0x394OGEw($=!ZZZCVY+ra#hmq<2d!5=jn7kQp^No!$6|bdX_tWPB6q{?IdMXsM=|V&%2~P`xzdvhgD~<F!%8?}|gcXS{t1g*Zip=uRhWQ)bdN!63ddbZBCf`zPrxae^EjPTM<{i_ekUJNA%#S~d`ly?`p&T|#`iL$P!lgXt@mBkUylWbr}xpHqlx5S53f<>2))(1@%fySgQM#&vI_8J85FbqQW@&;cbkGK2-heR+ZbU5Lun3erqR7RuWK66fU=Z`Nuj>w6XfzOgIn^Dw!r6XeF6Xi^I(6LU5>0t`z!@EA0T?lSe%k>`0eY(tS~|9rq~isQfAZ3`)sr=<ZHwp~!wYoTGAw?t2_z`9(=;Yo0AM>9pX5WUIgV`H$}Zk4KPQL{8I|C!Un?KFr6GCZXQysyeIIQrrIuUCuvP?c&`1m)pxEQD3t;}=iP6mvj_b<DwBCBdA%BpGhgfjqDzwE`5c>Gu@*#;;URTWGSs0TO~*CYtfywtCgzCSzHBuPG-^A?qCiMD#FohoNs&Mf%8v`B<^6A<k;b@(n<ylR)^&5+y6%<=T2BY6r;}M~g`U>4R&u1`_XSjo_&jkSV)GOc46^kunaHe|8@9W&AvIi<CHRu<p#J%r6>Y=K7lR1afZzcGi?pB1~7Na8iYVpm(c-;V<5IA_aB|y0ipJ6Hma*uOydpanoc=_zE~^<*1TG?%t={5=(gtO@aj(O(UW#EJstwU~x{Lnl+QcYiump)Vucr-USTRcxx7;VKpbGhY*ea-oHy6G{{WC$SIS^`_NwWyD0dr1ou-0-Km1s-NpZxeGz1p5b-j8`*UaQPcsnpElxO%KVu9)CV)xK4#+v|Xhwv03doi)U$goeT!H#|_yUXx04`yKWwHIv@DWmZi5*maA!eA^7;4Zyf`aN6qsr$_+uq|MHJXiPA-X1~hP7yejM$8RGRuKvPWNl-fE&R9sj&WU&XvujHi6oOWm`t{@ss$&^iERXI@y;PaDpLDN<7{Dbhk(AUzi7UJdjONR)G2Ngc=rEmZ2=^6bVy20I)=ZQl0nvIsl^1rgz|KZ8e#-#8;aWpC$=o@#b!W7hM(AnMtJDnMSR#aOfJxA*3kU#FaW#vH&O$*GQfXue3Y{g*ydGzYCG)+wp+!+rwnU^KE6qeeiScRvRWt{?&}0iHcak_l%TK0pa>>qNX_emmWf21EAu`q(ow+Jb2&bB~GPTcv}#;ZQchkD*MK5Gww4IM!e=c{1FDPHJ)+y{oA@$N0qcccvky``0+zgq>>5qyUc>V$+*mN$3uK;O1G%Z3V(_*{8LQD!hx$nbJI@-;%Y}3wrOUb?rV1<Bay7$l}#r{fxBW2eoH=E-#lS2rZ?h&rDUL=8i8u(k#e+gfNOk^&LCriGN1mIU-^LgHA1bpm|d9z>TVc@SM7Xg9UJMvoGr*p$#=y>-U>?>_&02Fvz%|CCVDkaoUwN(HJK(D17Qf_YVO$w6>xBcxhy1zj*IGQFDlq>HgOIaM^f*jxBZy0bYs<>c&zS3>5aZc(WTNYW&lRuYVi}i$1FnNkHLL{qIaNUto=o<NEjxk_Y_(qhqVQhO%I-9oQ?6oR(W^I2ka*8MF1Z)vEcWlS=JiLM1sX9ava3)5wYt!%NwugKQ#$5k!BA&dspH^d-$OW=7dyM&UD@8T+wREAU}^^yh*z)Mzc614J8}-c?$lv;mdZLT-)55hXzda72G+5-;ruF&rRVXoplo`7*QE$)Lg5V&`jpc&vJfeImR>R6wDILo=6;NY`u-GA)Z?KDvNVUi2()+?QaYtCEtdWdw&=LGxA`l_H3^zR;tA9@qt-=D!6*W8^SsiP+dm$il@LKkuyd@@LSS>-7#hf@Kv|+w#<&c7oEk}I0456DdjdG$S=i3qlqd2g_n~_1Hu>#%TqBBQJb}_ruZYijUq9)eAV?q#`D7b)`7*@MDVT&T2!zKO#;~@iWu2&46-sR#iqc!L$c4-<7CTMK>n&zgi=eB>pEao`}~dMOr=W972!%NHKA7XlkU2HX$el;S^yyj5{S=6%L)?fYCa@*?<L;V4%~B6bMje*V+L=CR1>~j$i2j?FEJ95+nn~(FlbZbPhZJtF>4qk7^?SwE|nHTuq9fI$QItxt%D`17y?!1JW{%I9*HyQwx58X8lgHbN8+0sF@!HMY#<*%WIEYMA5GpFhFeopTOCu0`yF0&So;xx9<Inryjz_0)3_wejMd%pn>$r)kdgko!gO6!0Q_+W`&75*g}4x9c37K-+|I#uAPN_KKJ`qtmz!w_hCS3WVM>x&lVMZ@Ia^1?!_;h4i4a@@yQ;>nfN{BzJ90*$dCqZn&Gvs0$lrADK!TrT37#iBf{EARPs2&5b;GBRpv_AX(iwx7NcL?~Ebv+Q4fzOfac9)$Cg!ZhK%&o>d?eps!Y^F2RM~*augNk=rQoDa;27}mTHsA6c%O%7-(yEpcr+RSW0HPli{;7ZfCW3yq!=3sNmdF9{R;gq7aw2cp#<&%I&XIyLyNX(fB{1{gO;~0WhgxIAPQYsdY-|e`!1E^;*5sJM`TJ^F>S4}>ecKAz<$UZo6oWE4MbF(;8T5X#KNGES<s*fw$4#=RFNS|W$|_S9W<PC=YM!p=Td<njIZ@5H&Bbd6^hiRIk4h*+;pN2Fbu1pGl2NGGM2!3Zd;4?MiqQRLIM}OT<%VBn?(@onX$erCsoE3R)T+gJ)k>)O4BRg734{F6zjJr_JWAdT#z;@_K7@2NZb;is)`Sr;)Tvp*z$SIMI#r5rFMH7f^s9ZeOroT8;<*O{8{4-tj}`r5tUQRHy|_`&v{H(9N%jtgX`+&QZleYFTwvYqJ@26e1m@L5(8gtKd(l~HwKlnbu#c8bWOo19YQelF7@U%#>M}G2lHrC+K60ZWPj$@YTBOj!EJ)3N5ugph(S(hbQkd%<tp3>=5alzrqj;?0TzuN&9@NqlCRnm304}DOsU+c9m>~VOM1;J;#0oJA78~2$$n##6pZZaeFGkyP#zuBc3C7JUWKARXX$j&a9h`b_KU8*!qzRu9l$=W#k`p7^%kJ_%izj;mQ1{g`6!V2?)fP?kV<lm;TV8JPb@rC%>NGu^$ZoGL<sw1PcEJYYXo}`;h9kfB?kdqV#oiYc2=vF_XLD%5qqHS-FdQu$oOFdNRyPu4tJDMqK!g0=jiWt@D@37N&f&`=sngrEWm+c02@pBvMHG|uo_7$p@3*iiH0l?vUJ<fBFljMXON4Tkb$u*m`jKWm7q+wNX4;Jjt6tsD;TuCW^JfiZL0wZT!+!ZQ^4$}3{xLpcF0{L#yaL`+{C{Nc%{#WT@MhHn7N7SgByjmsLTIS2CRP~;hTi;V3MQ?JW}bBmfM`K(*`&R7OE93WT_+o5gh0j>K*l^W54r=CC1tL3D^>!*^JHSFb3V~ERxk(^ymdJo!8L-CNq#hn2W&7T9&znW+dPQ7iuYTc~exG^1q0B3j*4MN=@x^HUcydr!rbz)wGK>Dge+hD8`I2k_2R(L(CB165A_=QW`GTcUA*VHXT|Zj~gDRAlRP=9IQYIV8!8J;##EL1`Q>nw3+g4OHF*(0Ar=jqE{Hn#91#2f^Q2l-bSp$P}rwV3x<qpUY^YCTflATXrk=Vvd=rO23R?KGEi{6CB1s=;#V^2@*l`gcA}7HhUzRFGm!!6u+7#iRx%S~c;l&6S&1}+NG7rc%H=fjTtyj>(G>pBx9pIi?1K0+|Nm+&={`QF_ooqGb5W-*<X8PLFY<W>kq}^Oefxbo^JiZpAT=ez1My?>IlPgINIWz>W8+Hp<mkQ#jlV{v6a)N4LB4}|Yir~*vJ9ofE>P8t3gtnAfjBRg&|HX{sz91wXu(7+?x%x!iKh>Q0z1;${?bRhByT^?>+lAt9xp+#HP=%AuP|WFq*M{FLzoG~L)cPAw_i<yF?DdrxIw9FLtxcMKjv+fdud6G7w1Cbsd&Og+;|_D#NmjM(Rb_n0~v`m#yr9cI9N>+(iQVOea?^+r+q{RUzVsi35pYMKjMizi7r3<2I+fXRpF8BhSfm{MCl)PK>y~e_^u9t_nXaE+HynXUPt3mCEi!sG{mqrxOqp+*2%+c4|gjGcrV>v^J%E>+7CkZUDgbk(<ssLo(wnHLTP*cFE`q%?HHu`G5Ihq8~@{T1ZSu;fG97avx@L$f92VuG7;^d#tv4x=kUG2val+Yglp1lszwPhw@2>!)hkRl_Ru)pmi#L_<#)e87LwetH;|UW3UY<y7b=;UR>4w~nj{+X@h+vPq+Gd@+gv+D6ss|;NP~J-8tX7tHRK{+4H`SM`Q0XU;h00=(4RO-1dak%;Bgjr6P{`a!qW*>za-U<ZP#NKSGd~~vVc#E17+P>lBFP20^)ICWm=R-<s6M?YFKg*IQ}?7(!TptEEdtgw=#qaFfZ=@Pv1J&gzu<mMVF3`m>L`gj#8Nq!gY<rDJkikOk%3xWQ;x{;xz*h9=Wp~0{j6f2#_OVI3QyL!3*&ISs;U$G5<&o4FT2G2+|Q0wAmE~bh#a%Tam#fB*_67phu)T!;)bau~eypupqO8Yw`HJXKx|>M%g5(Y@`)~E4t>1sFK*J(m7*Bi#X8On^+g(B{+BJdY}rwr<Gp%^t)+n4Ju+w1e%Zv%50qxq6PxQeEaNp_O%87*&Q<WsDO>(X3JmuKfbB92Fi4~v|;*2{byGiiok_*5nk0;99EHVr$!$7f|cj<Qno;3H99s7G~~jbnYLL-rPN9^7tp0bKtQLSK4ziba_@{WA(L`na4}l)M>g#)d1{_wtYiL^ys9(BcTV+v)#jZn+IpliM`p!-0ORH+XVQ%AuQZ8_`*J5nYKDf=__u#kl{#8G;T!>>Cs1rFT_6e$3zr9m&_260pUNpf^-?YGXZuFzRmU*kdBc1+!+?VLVAilxRX!&$Aq4Wt>SEEsg<>Okg4(zgq(v&JY%~|}sE`&QJu!wnBEe7>Y#v(Td;WNb6k(_@n>G*<stZ0a!4I^uvuxu1kPVsbYu-IWqar6wRCASS<RJ<T_#wWRaiIQu5)SE!hC+*@qfTK$BkI2?_^)U=wH}rXRqO)NyG(zf3jExrPL_#c&zE7O(1eP9#H4!D;GdD0zfO4xwcFoq{F-6;GP6EctKyziA_5hX3bKg@RO5>?W-$GcK5dAD0;FhzRr(j`H%KRDt&6?HEEfZ60N9@=h~%a}gh<lm-j#vB|5OwN&T2ptbdCJ22(zNK5=R7(sA<h^ZJl5D7|vixY(KM1NCN?X%RVKtgOq-hJ@wfcf(p76>fu=zs(62JCF@M6kKyb>&~uJ(o=cLCc_6xX!r*%B$0i>X+flk(Lv2d7@~BTRZbCIdZmW~^4`SKN8JiWr=|=P@i@n&1@bO7vi2%3>ELOx59uiuta8!eqO29qWqmujSa!S(6`zpS^UZn`JePCN}n#*o`Yv4UD^ia{O@y$2gqCb5t;gm%QE73RWHOb;E@+>)oSPvSzjQy=F3g_D1>29rM>FoY6j?oH_E$)7dqkP_#i^zpT8sVkYNXc)GNLg`t){*+o`GtwYG)PiJ0r=DV6Re^xk;Lk#*PFGVU}qrhtY;O3_S#q+K0x>7a2DCpOHx#wW3ZA-z66r0v3m>-7jvpc7W8LRRL)v;s1+4KC3z4yFr68zos{FIw*czIC~z?XJcl2!ZQ1><H!oQ?oVcwg)($=xM!+mWMXzEoF5Aa{k=`(apXOxi4dTbbP&F5wUVs9M;CeQ1UVsCfDI9iTgWyH3tgs@;2~tom);AGZIIo5`z}X;EB0PwWVEK`f1;w-a*C?FB3;n5;UrB$2{ia`$E?$Vdq$U1fzSl)kknykibdZqtQK?eC*KxgyJZwretPR|Ht_o(8*`kP5!DB7OKpK?nnVe?`O@?odT`;;ph|9QH=K51K?J@9&TaUnQhrG+ps%=892GJt`@YWvTqNgW&-Zv!khjrO86i^<Z?!OPEGczpxLdq%xOj-^pe`@1}{+(q}^F>3Iz80(a6eg}l>4c%kia6sP(_<s+Fk;a^!rcw34MjO_vjV}nN8LR&aFg%U4O%4;)CpI-#T2Igb`?3;kpv1+(fxidam5te2iuOV*(4{XT*4L$Od0^Np6WoPC+2!3Sr!*tj!QG4!!e<jrEuie4#8Nlct<R!e+#SWS?sjiN>$YFpBBqo8TZ`Rienu*GyHa1W-Hr@T-l7LuRt~n=<^tolj-E@5{zr~hkx>gGh=U&)|x268j1;S+^k41=HPx0!F6>)pHP#DFu$1+kX&#Q^M}q2?8O}xEQ8Xjt^aj5C<tiS;}9%5jlZ@y=R81ir6ou3MzS;%NF-)2!c2>pZLS(XeP@hg>D{d&oK#;E99wF)?_K94OkXe;T3cgLN{k_?h^tdVP@1m{f{%k6PQ|X)2k`LV>~kvq<NLpw?f*+242=_q^}#t~V}LY@s`4Ku!Ux7qWPcPk%h5%A>m$U5$Xbr`Wxa4;i5cFUp%X%txr43l!nRtJrzZVi7=vu%oDwz(khKv-E9T}zm3a;Zo0`=?i0MMIWdFdS$PhklIzo?eh@pvEBPCoL$mU6i)0!VEE=@N9#@!Dlsg#XeE2>3miA597jZo6U9z5vP%zO#JOn;56Q30R2g}n<sU8d4IzyBZc5HLy9+OCb$*C5sh0R!mZ!+O1|gLRVS8KT;Rp#!Uxvs7|SlE53B>kOgy@rHnWdK&AzqFv~9i9rBcQk5@O^|ARyF`DCRf`xQ>C^E`0&f%6+E8q4sv4Sc~`PqszBY8g9hbT*;0zf%c2E;>5GRuyCIw7gUz)J^qGs*ZVQ2|Od*96&Z+em&qLca2__lP`&oVfNO=$GmiCDxR1SMeQ;_7fyh{?()Hi*Ga`FD)n}N*svwAt6M5c}O{<YN*MHC<v!9bk~dd9E)H2?Es`NQWdm9oo|*2$_g_z@2#vwM8vK}_<P?b`Uj6kwp4NBpBRpyVmyd5W+rCf)7R~=Kqc?JYLhHm=ceEd@|b~JNRxyOby4mqAq<nWIHX2U)1<AZO@V++e02)4K#gqz<v6c~Y23VZRE0`<y)_9za*3}vkPQErP4JXZvsHqvHB!pQ&%-_Kq9Aj32g`T(JR?FZOlc9Qni@Ot6sk}pQ68-AOHY0#r+zJ?J3GrbzJ~;_d8FGqlH#*BI1QX{BpbULp@=;D4dDf^{jlS%MA}rhpd2WpX!eYuT}<FgU==`Ruu|fz&3LinG&t;4z>>$C%y;%nCw6i>ovG{!ke#`cEst*BH>^8w=tvWZ+^h^#PhiK`)@ech0`L@{*Jy`uw9$&PZCkvGZrmEN`zS{!_D<EQWb$&l?zV}oQcRG_b>qv};&wdQM;!;cZ5M4fscDiA4x<nG6~T6lTbke?IM?Ht;ZUkc7T3XVTRy<Gp$@MBmA+lM@xY^<yv*9MK})0d)7=`mKY1Pk<HPk__8uilZeJPSnXxg)!De)x-|Jp$Z!23)DDNc|rZp6!Z5nsq5otRsxNF=k6Au-KP`fWKMXHs$KYYg%a8PR@n&*6>`hf*wRXc)Phf^wsLa}}{K45xI%ewm6xofJgfTzv6mjY#MtQyM4>I(FyAfea&K`30ItPAWvZzi;YSdYlw|05B!T(16R?7Q~5tG}S|uDFss-{rreD0n|*fPXaNJU{0Euizu?y&gpuoSvIRrQ^+5X&HRm=FJ$jLbz{weqUIUWn~P&gNSgLfh_{(n7e+_AOOt6+;G*id)%-BpDJW38OC?R4O4TSTanMXk{qk24U(9)4vvC;b_J9M0rtFv+dX3;XCKR;5rJYy`&`4kL5Vcv<_8B>ySBB;mPWI@J5lCBpt$-TY~>dlE&}?~cmp_B_?lRPY@qWfTeBMx+Vt0W`*!5Z>b)N)556^2nG_+;9T4}X+VFWwP327NoE-GFVEmdY;qOl~ox;+_Km=DdQ#gR@F?3u_C#P-*<uFM{+SMl9gCUgsd9RPaxZmu&i{(XwwII)jV#=*Az*cS#;m%MghUvu!>J`Xm3rkm^t}#m6`7f<cEdZ$5!yd@Q&>hjBls?$nOftbY{e=d>R7A3R;Cy43=V_qlOI}ru=ZhITf$})hB*ZQ!2H1I`S}-}Ros;m6^y0acTdL@!3Agf_u1OEh0<Xib;;Icj;1QzYjd-Jmfg8FCi*rRUFuYgX=PudprxFuW^j@znW%7I9#0_b-;wo+@igQAszvJ$IBhP3=)Avo7>HUN}WgR)skC>^JVV6^L&+_M__{y=V|E=b^Nd}f=vhOxj5_tGTG}Fo_y{;db7SFG~QlvihVIiFRqS*t!clF<4n0ozFqx@dReY?Jd8S^VbHC{B9Q@N|t$EeWM+h>Lvu2M+23T1^&5VlYJBoj=XPS&;L_Yg81b*%RQ1lJt>>)nq<t1c8|t{RWf<<Q?L5=;TL0>Lf5i(y9J<-}STYupnzXrmos60oll*}gG)!kfdJu#@y0Ae$9rN)0msgg9>#`XES$+Fky1B9}4Z;Fbe4e=_86g?0yu*f=?wo-`I%pL5JEj=WVkArgptnSV?wTn3$r7lX8iD5!&mi~aew#x-F^$9r<+MnqU8CB?z;jx@w4xGwhZbD+5BjM=;cSq^hkZ!ai?YL^D}Os*-mJ8QF>bm0Xb=mBI16sU|XmplhLTkx{hC^t47vxrlkfU2K9m61^hbnHu{j(MxPSuh5ZLKKr_Bhw$&;N1*N!u<xg9)hUFMQw>NwctPz@tBaCKuVdVT%^djKdHJJJZC7f@?ufVu@EtLpkcSv5LH)JSPEBrF(_f8eB`cxR|_BS%*9pLtuqm65{vyS(U(=;e6b=g)*4+yVd(*v39YV)#W&?*1qT>6-ulb*+uL+%s>B@C#&)#+!4UfjjR(QR><fSY>Skgo!CG*Ku}hut9MGFY-)WTR4nV5e)G%-l%$|y)#&P~`H7__|_pt@0;Uo-*(#WPw2+VqTq)NM`fjrdO;$VAiDx)C1raBYrW4V?5@Y;$S?=vkHx|^2f9vYyB8I~tOUBcj8VPRN}`U|Uwl$(ww3pYo2*g!t)V~1mKAls!4%8ami8w#%^OE9cf4=Iuv<i=cH+nB0@!$G1jP1-6VxU_&^dfM>sxPa8RbOq|zg2z)X7a;CDM6=6gM9kWR<M7f2aji9Ll2ou(!MET^3+%6A$C%)Old1fXgQ`FnvF0$ykxSR7aUfg*1_6+P_J~;e-HUelp?jx5lVD1cphO|9kkR;oj;RHCGHxStH+AZYR+=T;Y$;&IWW6`sq9kkJim{-p<z*R*lU#_2fm(@8C$v>d^i`Y{6q-AaVHPPN_>!Z*O29-~LAlv$k^m*b#BM_EBD^&ZR7%tR+KxjhELT<HDBC$KYT6U)tvcL?HhX!q7MMNt%6dT^xDT|o>U&Pp5ps%XT$i9JHW<E{$K0D_APyu&Eo@1kdNCvmtaxOi=!a&(>7G-vXta+x5!SE<3_si@*VxPvX)MidL0!qjL&C?7#9e}w=9#&vcW^I8M}3&!%`ta4fx-J1hICHpbA5=)7biv&zi3;5Q#Xd5kVs&CV_{Q0sz|fc>~0&uaYBbx0S+42%rq1g0)(-IzO6@BQMFZeb}nI9MC)CKnIiTTdH+GV5EwlBC-fC+W#Q8U{3F;mohp5(zNzG^We4zklht=k6{DuQ$F~1IE*|QKsUv<!0y<DPcnQoP&ml{sR<1XKsMi;lX(g?8rpRYXlOv#s6waV{5z5r!>zUg*9+@EJX^4$kqg@O2w`32O3v9yL=!FA)U;}FKoUGZ}Pfq%IkRG5W;f}gssWTPvU=5ps*<fA+w$3R&9|MNhqC^S&x3oR6K5Cs?MrJA0Z@KLqov@BdXi@qLhYM0Ah{V5Fk|`BBU{OEWRh~l4G^TUl$a<rH57x~M{5VlWhURgTt}`;B&FeZvJ3hFHwE5RfNitdAG_QNWcwo}64_ZyVcooe}M7&+nsC+cOw0vhLrxRqnKS8g_pkOi@*r;bcyQa<@AA?&8!>g}grBUW_K-n)x;RE2~-DEdDJ8q^SN(u*UD?R}RFx8kTA!BQ%e{66tSCSzTmy;(oirAubY>yL2r+M{@8yddF>||!Lmlb>zSfc<DVtKH}RL`~jrl!5-;un<2y6I>D)&p#$@dowj$%Aa0*(BtMK9ggaT=Lty<_!PwfIJ;5(BvJz!A-dZTsJNfMUzWIv8JMfsF=&8$EYrS5X|gWmSg%LnHm|l;SI)q-yTqd6!EOaA!c-THS|tEX1+>ITa5pFhlR+$Xh%XF*7L@u*O$YtPzxZ<@at1@y2;39pK#ifeO^Qn4TX>?WaCw?IN7P(i#k<HDpHvHUl~`nLVzuZEn%|&AWO(IU~U^G$}S|<!3diuGvBkJth3Vue*I3g>4F5Ib2;b&X<SZ68Q@gtnzAQ^<D0k!4s3h1J4*F8p?R}DLI-WPHGm5yulN@D8owFzu2hj<1;Yg#!UoR0vrt`bCNFyrWv%b%oDi1*vCp$Ryg{t>)l|u^)_0iZjYFW6YcREjwf8m5kVM{;hD6|#C6X(HLIQ!*xHq`~OfrTA8#sgvK##|vO9<El6~|xg)TrfLFakP*@EA<sj)>YY%wWO{GtA%uE>KA>L|>Ne2e^qpIv*=YI5r<!5dYwVYqYP$>t5i>ATL|E4RQLd&xIf*yEnJwO4}slM`9u<5sWb=!psY20ha-N0V$l4QX)~o+A&yrN-#vAbbD}l$^5#QWEiGlB;qxOoHfGh5<09ERtP(lqVP>`zwh@02kLG(oDPq_Awpz4ba-$)^n0=+BS&&nt}((c%Y{|=f2&bxRvDH3!4#@t->wT>=Wfq7ezx0#YR|Lkj!Li6h{D`T*X7&j(_!ez&`L{9R0BXix;tH+aZ(pY|8dgZbl`h*(Ep!O_xVcu&B$FXv=4IWs>2K7DWROvA#{^VZDl%Y^`_raO3Q%Op=CPOhiyGWDTS1hFqfwoCr0wPZJqGj{>)6fiL)J*6*{#QwuRH-S2Rwxmz}mgf7ScR%S*RyVU-Vl_)+*Cuef=eu^+98$3#fTC}X-BbpmydfEP~e^gc>{SUrfZWpe-#UFz6qVnB~F+SJUVyT}ue`#|iU`MbpsQJr;^tAudE_K!X3$)v-1j96Xq)p+L^YaMsw#|C_I6+ge6P^-=|ZhNo;Fj&{=S}L9p*SSfyayq3_D&1J5k|OpQzkb!;m9TmKe9(la!%lY{0=yl1B_Wml;B#)b({g{emZhoOt=aBT%6^|Ft5B#4-6yS0hz`RRphc)2rQDVQLMW|ZADyjWo@X<#6!!`x42|SR#jyLC%Q)qAN{R{5-L16_J^M&cB_sGkqM#Y}Bam2X5PuOQ6*8W92`$9@8`9S`TJ1@1bJqUK?r%x&FCcW;R&c+_X8cIwM`vO2sM(<dpmkSxnSjD$Z5vx=Y%JP>PhUi#R;=V%4zvX#86>KtIvWWfu%VVm2LwD?0PhYxGB^Q4hz=dx#hPmA=2Y15!gZlyui%1PZ$Qx|AYi5ILa6R&FH~T`sz9Pww{%Sn@^JlzWAo|-wZ#On0TQYW`<oLHNX`lsv~0``tw4jf;c$^+0}(DjQGx{+P=Mm#cpMJfqQRUHZ~#N)f&?GLfVvr$ku;NFG_a|w6zclC_z4K6LipkZ!+dh0A+^FJ5{5${%!DyoX{i+w81u-3m=Y2gl@pbc6ikT@ZfHYpjg-<g=(3l$j@`NE`)%&(a@~y4nQjJmYbF=I%k$~|QJMOcEXk-s_u0o`_%a>#88`a|DQ1h^`_;Sf-3LE1W<FElbFNqE<ivxiL<A(lm&MjmhQ*1VD{*m&JqAWDSvKu#21ek8V`d_uz(@9RkzkMtiApox{MT@)QDyc+XCeB-{^9q2@l(NnF0--WvsaE=OCxHO5C%E5xUf)H1^Z=oFPmHj%FSGT>AO+_yWA_vh|9|G^<I{U(w=7Eaeg|K98O8k=(ckw6iPQr#T`;P%-&=E=$IEVlZfUb4m&4mFH}_TT2X}J7Q;aUM2N?AD6G;Qd~g5XKsCJC_`+a14!)aXAydQ?p27sJIcP<X9SVi!x5n~a7LuCfvJ1IYbA3PuTOTY^lRDkk{bZgjRwfV<sf{|i;45S4X3C7L?Fuk87E{He5lDlH=KxN1s_wqsx9V;V7esgG7J#Z+r+TeKs$n$#80mIRBR0umTMw)VqrMuaPOn?Xi`^}<C#@aWj{WtiwA$M?j_35Ft^WPw$B2@XDW%ihxgg8)D?Cp<ECO1=V>t&Bf+xf?LUZRX#dE4WC;oWc*<0&w&E%T2R>6i9EwX}}h{<B>LksDCo%G2iHFKOwR|Sg_Fe_@2A;Sq(b=$4n+met}opIJJnCyiaO@zd4z1Wzx8nZTo*<qMliW;`V4zJ5ZTcGh}VUR*Y#YdMh5=X4Rl#jYcfAiye)8l#n%0?^tIE&`{jDwU?e&&;+8RhKBvwCKNCH$J%2m4(Pv6j+j^eTOZF!$ceazP4kXb?3stLCedkh*WklxEGBc8FPx^~t!aCs}M5WB<)Ws+n%OKTP(>K8BU1?5f%D3Sn2+|1!6untjIzW7FqZox?R1K9o|vzjJ)|Cgvv(j1OkMGU9h>o)crnQVrEeXHAoyao@<Gv&>>`!6JpM@snbIqdKK`BuY6s8IH}@=(a)|D+ichtV9``=_CoGFaR7FkI3WEa3~rI$Ko`T4}fqu2Mo?6W3Cy!!)eT}c=E+Dni`}_QbC-<pTXg-iMp-i!n^RVGREKLD_r?nqQ=1vT&rl1JKqRohhkg%Q&C*9y2i8bA_u47Z=Z!z@YQnR297F9Mj}9-9Vq~WY!FgUoPD=7e7YvpciYnCIXKg{?<;;+#oJH#-*%9+UZAHdu1Qed%9BfifmGa|$BGQ+Ny{zFi$5cJ=SMXnPnv||rDwFxeZ%1&9ZvQyWu}4ytJ4NJ!FtP!QUEmxu5#$+^#QEFm`2>~Y(vpq#1x(uL=9Y!F8=v-IPIIb9%$`aS`4?U0#6*F9*S_r0aPNM;iT@9*W>IkD_R)4us%T~*UMDa&!phpEXy|4OnOUNO&9VP!U;2;HeN%h<@+re)Qq*&5{aJ?BqJ0uhe-tmm<A|lpVOo_weYy+<2ofsjsGAj;#_FM>pe~UJCht^Z8-+<uF*F?R3>$w^DM<zCb_Cu8LLxs;DE1s@X%EE@z1d=^pNKSM8~gZ9dio$)ndMBEM&?l<Um=&>)orZA(9Z<6G#!jrC8-Dv2*kxa<549Ek&0B=Ms*v1L{n&vil|BEjifobTZql6HrXNI1Ux6cwI~X0qlQE1Gi+B?>RyA-K|aYh}K}7KT2pK#9#HrNPh<AC8O~w?i3iC71tq5yH<fzD^Qr0ZgTLlL`!OUK8QtMp(}|pr{p3T*WauQKWXBz2MG;5VJq^-Z%J^?cR|)7J#a_Q4m)y|z5;wH@fv{<M=Lx{xA?40T7x`fEtntg5D)uclC{L`ZyoZ|b-L`c_tJwNqGS2k3`Zmj-3Bn>hhMOE{wI|aoNSR1(ixGLXhSg$g17#G6B`u#+g<E=PZTIX^w~Tt_~Fj7U*<1RN_ms6j3F>AP9}?-_FQg#&J<wzE!V~_<N-l&T`Q#e8jfS^kwq3<N-j|=bxO7xduad^%KY_Z_KDPClw@dS$%W5N31qDPGDGdaE(jbJg5(a1ovt#bLQ(0Xd4v!uT?o@y%*3?G&o7SPRu0n#Gr5a&pf*diOvTHx?5JyozF;iQs`&;MZRp1JAD#iI`klk9xjdQf0CjH$_G#*_`gN(adJX(1?O-@|LUHChP~r(>`D)leSDg)Ve(nnb+SeV<L+c;k%M6+P{{jRDccNqrf46m;0Nwzigx=Qt#}dxG=5Jse9W_|qc?5duogD0Ml$r^9z=@*Ju9~ABQJpxx3$2zh^rpt1x&5HCz|NENd5w)PR5}!0pUbv+q3q=B%>YKyj@}uv(Vu?A^xB=dN1SAO!U8|DZg%)sR__(9QGw47%28~M$J}v2d`T(XoaeZLeSL$_z5HPYZd$%5vz69fT(nj=EaxqRZ!mFtpP9LkRM8EQZM>{)T8y71IJ>q+8MB+V4yexKaKF7X`;#hIr!zllkA$7fFZeSuCjM)gHh|LJH)|`)-D0gDBjaV9&s4}&X;|ST<wtNhyJoGh3q!&Qpdhx%d>d}c)1caFreu0|V_s~3S!(R?l{%gUH%Mcg`lgW`n4u~tzYjw)#m!+QkqA=ciAx(FzXnXf6kmXNPo}=(=*VvL7m^u)a~|azJcKF5CpXCbsnRvwjyDX%pE~XpBa4t#-KK<i&<Ya`bqF>K;2Jw@Z;73S*pV<Y5&@q;SH$UgNa5O0u>nZN=CtORJN+c-iy72dlBlY#Td51?+26ePT<zf_f2i@fte=e<G`Q1Wj~l7@->SZU2@8~~D2Tkppho*#zI^0%-$%(SuBlx42INfWd`pxT)AEK_wC949z^M82v`f9uu>c9=$>xQ(MYWKNtd6IXX6@#B42pbeVs1pLfiQRhRrFKPSSp4_n`to@@Q=RX))GN%f&6AaW;>C2?XtEIDM#exfmC*Ug(X0^F<e3#ZP8_ja9VCgR(Xa}WxTSLOLTUa^LFV9y#30euH|qyQSwT!@;o}4G5f|ectePW4im_Q%0%0croo`Iw(p7WMQ!q9^%gD<;~a4n9QC{(9PRr9M$A}RK~3qSh%B+9*X~|UX?Zqio^-cC<*lj~O{>E%mKsgh^KK=tIg6JazGmw^;g0xD_db`|4m=v{DamVgFBQl-J|n>1yG!x^a7?;k5zo9D>r?#NaVNW0)QbmN80hP{4XoQaDwH9$cI-B6q`_FdWCAQ}ib3G<BG5AxU<ti8hI4Yz8X{TdI6n!$kh2FLMmFECD<#dR$PdaW^;4g3h*+5h*+c`ln2okKO7R^QQcFm!Xl)FGldBxB4Z@)Tbq)$0+gwI6%VY=%4uX3`f2Ql+3XC30W3JP+jw1d44J#!_6!d>(+=F}*GZBFDMJ)S-Ch}e|rD6xdlyS4In@I|%W$bBo>mmGed|!9evkj+IqO#VL`BP71NZtT;+39RT8Ps6u(gddP)LUT*J3}W}a>V}Pc=3;_*r1zznA}O7b?)cp?^+1bqxR2;lKkgE$*y2S8<8gpr|9yXPEm?1RVk&OUFYhbt6h-)-_Ukjq^J%}DjdkSJ)NrHsQ&mvgd8cj>uMw9a92EyyG6CwL8oi;ZW#YlyrQGipu60@mgSC80Mr1OY67Y_Tz+~KLEyMrzCQ~;T=)g5StPn)^X&ZZ=89J$O5D!l0L^J36W?TXgxCG5?&b{4bh=-OyuQEoS}+Y|=q<i&7v}~@C1BatWZDo$6QHEqcHXh+5`W-`nQ7s7f*3_HD0L@A%q<kR!sM11VCPQT!;)su%~cdHR~rHQ+TUMWD5k_yB?3@D(yQh}EOnsff+#0cQqiK;Vgz#`On)UyrN8vGJ3#k^%w4xUOG*j!<XC7lR<o`g!#_{LQfLkga5Ven7hH|-sMyd{?7>O|>V#z(ko1BM+oB4~XKb0xfAKtP(<uwWH2$$o<_3#Ys**G4MKA*td|G8i>aw4?8E(e6R5k1wYzjuh!m$|aYTCDC&y2lQ^FZU(ybEo#HA~BKrdjBAoWFsWD)5i7uiF{WR(`<LVl7mE?qY;{nV2QMD4Q<d^zTTeugm^pl2kCEMR`kulus#W+`a-uiXS|ufu-lfCwFJ<3ryNAza+9a!xWP9#|G&0_uZDaoy^YHSwk~y+TgNNlYMfnvq}kSm);3{B`$}@?^#Zpq>hz8A6gVX<HTw{1~P$rPki5xj$_A_#5AL$H5FssM2MoYV8SK-7(xBM`#kK)(1By+rk;N9uv6Z%5=0$g_|?Q`mZggVy<v|H)a|0#KnTyO;kUX5S3oSZ53^Q7T%-te0RuXs{RL<Rn@|rhW2dl<m^e`%_@;o7^_~Y5Er{uQmR?0kkKZ?!6K*@%u5Z;?7nm;14LAw1(k6a=i<|!f>NxKO7}!=|INCayc1l!fd6DGkd(yS@!(vN#ORe<DkStkQC4C6BBzUtqt-{<#aZype7>U@^=(2<VVJlT$5|?YB=bQcn<}I2#uXZ3Hu{C!YKdMNirFp6d;)OTc-nKJyV3l}3aNFF#q1l2906oWiY6M_1<?PFoh9wbzOXU|+IX@$82}`e>zv=x*_x7r;F>91qf8_w!GQUu4!juXjab})Jsf3VhfUS~-+2KsQD21#mzWxf%SbK3khz15&!*RZbvQPoe!Kj+AH1y@VEgovAq*Rq+sZlmGS=&^~EHAsvST~*{sMf(O!#SM3Wt-T>?48EgecSh)I|S9(v-W02RivEE#jAqo2vm5y*5?w?Xi|%9OYY#S?2jnzLZO34?#nP~lL-fu))bkUaD#X9qZFA@u3@T!2(uk+Nz4KV=;>RgkJw>ULz2=65?s+hIIzc&Zc9&)M7YMl4cbEW4ds{PPr3`vN?M;8R90*Ct|>49n-vg$hM}xr|AW0&%}@=GmAOxPDT9pE0s=g?lw3}a%?x4{wBXG4E#j-Ga&)2V)B8#3@oz3PzFo$V=ytx8c}$huTP`@A!<G5nbggzfH}~?s_CIThPQnbkfMdw(&BZ$bKTj1mvO5v@SKEfq)*n>E4;dPy4+^s3%eS6|!4keJ+7pc|CWBw6O*hTh#Gy5ye9&4r<-?|it2#lN+;j|2sWTpE1XmD?;!uveC1HUQfczfW#pZ<Zki@~aI}3jM&0DeIU?f@cXH6F%GtIZmU1Gb3f#&O6%XA^As{r3I6n1$RMAy)=1C`bw<%ro-niM8DJ6aTWDD&Yq%O(^C)Z1rh>0VQB>C5ea{sMJc;&e7%sv(n!sgORi^a4S=Hr@g2QlIJ<Xfv#~XWh_s^n0pbpd+9U;s<Etc=wt&8HT@9rl{5LNKaD_jmEGa$^hLBBM)vA@wLFgHqpTrx<1*JTf_2`*FEMxd3g~k*kDXs5bS+t8dY<Y#t=7_A(`q%c={Am5a>+5a5p6s1`M#Msu;4v+F20<w*Zr{CMXTu_`K{0@7z@AB>LW@FclZYVXH7t5-zlw3f<$pC_0@S|Eq7P<#n_iFLtzvBFOnt-A@r%7iFriB!n1{0sneAq8}M`R-#!7vjcZ=Qpl;#7E#!s@9)1?jBdDQnYTaT4#sBFY443yw!A_UPcThaWIJ6{asTT>^~QGm_j<Hhr*#_hLl(lsX_ut%!30K(K5p2}^JT-bhZ@5qC;XY=LJ0&8h1m3f`6war1P9e*v^L8|+}1~3V3~pc`B{C__GP<lt&f`VEW%nIkr3K3G@*7}ORct&mdZLV(Tm=?bt@GTd%DbK6vD=E|Ea19{M2Wp_PLad?8X^WI6Jv;qKU0lv(}xX<NzRZy;QAA9msa$R1d&ZjwnkKjn^5(P}g_31@VfOnFMryIVefqH7@Dl&jH|bo1ngu6f;WH{u={=NURa?uyIVOvs_T{8!P2<nY-Ythn-vFAj#QQtq4s@k>5laX&-80U|6$MZFXw!E&k@j0-**;(SOfw7zaZ<fC~_h9r-{u-;_=RLy*Y6g%GL_+OPg@nkPNFOMv2DkJ9HSG&C~GHIf{_ys@n~LN(K%peJR;O6(el)kL-k0Jy?3l40OgU6!_Qe1p)?$%EDnK+^1BnLyxP+TChti$<90dGup{N)2Sn>WLoD9agK+QE{rqVy{gw7d6Ii9t!6(^oSA){A0#ou`5esADjana3V@hcO4g;mA=r1KWmn71c8`-vmFsAE$)9UG|ePBa48P}ivvv#L%$U1{5xbwt^q3q$+Z=nmTaTr(UOzdv4}-TyYv(7Hz-h)Kx=82mG4wKaQ;s6@3^japfm%@JH&OzG!o0g<^o@c;z3(|jE4+S1ZFY8+q=0N=RoD^W$U?Tv&DaHd3peChgfku|9Fyyn&NmR8|!s7%m@ukZwf#qBcjknm{#I5qTW6@sENx<50))I$Bk!@ZgD<T7#C0u6BYG%mc??$m}i~X>Q_pLurz2>=H%3G!TQA}^I-|k4ihRdIdsPL8M0gLm)tx^YS6_k6Dd(vAa8YNgt8jrOCM;=2WT1-Y>D{eeW`!3y)1BT`)MnGJem0fC>!-q)RJOJIGT1pm%UfR&~SjTZ(KSjJQ*mXNO1-)LuyW^PPSA6|Got*8>V*__-1D6sAp%8LGX_sD7D0D{g#IKL4c)j;13{eK!Mo-oyl`u;DGBpjm^pLaRv@G2^_8xC79H(Ao1v3SyMlvy?nAn7=S05e~<1+2frS}An3LQN2eQ6?@8$IxXEfk+=mhqocr%}(7bw&wX>fi;aycT7B<9jjK`Dx*=0-on%D0aSdrFDf5atAZcN8#%_Yc6dKXcIy!R2Urj|O1o<878jm%D$LR{G><1IJyU90>=s_46XIMON*@I&09(D2_SV{U{-SK3EsD)YuJh&6-c&fU4yEM6{k_P``sq2*;%q5xd}hDRQ7%-SuNBj7vIS?`JQYejg0{L&qu`q^iC-NI^H@Aw092Z>h+Ma5D<dY%|Z)X@PAC5W3Jk_l-sDDA`L_)>G6=F`V_Gq=Wc2gwVEbF>r%Ws#k53{Coi+-mO!0fcod(5A+kv_H^586iLl&~%$mxrCSp)P?X21(<Oz<UgzLVEiY|47qDjup-;UB@tE<s@jTblx_hmI62JB_kdcuDA>2wAgZr0@(EAYhKaEX6mcHM&2{0+9A?j8Le>eSTQc9v<)>fp=L#JpQzL%}e8<k^=Lh(KVB}i*y}Ace7oj*}fc%NBRw-dr!=TQf2A+<$*~ke?0miZrM}sLvutOI~ZDS)O&J60Yz6uPGOE>Fy9@V0l4RmqoPQ_HUi21JH7>Y)$Yow%Tr>zTCs?a{GK7fng5{CCUi02ke<JOi9aO=sbzQ$z#tE0xJ=X83lm*-BW)k|HnQDhD9T?V+ZtNtS-noiP<z+)!p&4Y}LgyAosV<kp>?tJqtrM=np9;Yx=rA8<1%UefciN;Y?w&}^PYF?P3a5Yo0vx+n8^p{oEi{D|lj8ww2da~xg6Hk3#Y#nhvg-2QfQARQ#+u)dblq<(8PmH@z{RCj0AbNjQ@TYMVXW;g=O06o6^sBc;GuCccQ;P^P*K`#rf-N@uMi2llJE(T!ULt9es`@b^%CSX*LQ9bfOT)ltytVt8^6YDq;SP$<56G}dQrOW%ZzTfmE0huDFkc7$)X_QJ08WsQ26oUWFZZV_ISNl;68EqyT<5puuWv#PG3}o`Kk(;U6X^}g_UPP(v?KId&-}_4ggLHj=$ipC4kv+wp++NvdkAXrVy?p8w0-{)7<|TKB;VD0*YySZA;4^r&-s59=-91FM*g;S*9a~KiwzW6#I66U5GM}O2|cZEGyng|1|CNsgvPgy5Barlo{WnY*fqu;P%Hwtx1&iT>2Lis=3ljkg+lkR_ao0!B0Xzbmd~4gs<f{O7=6vlc?m1<*V$FnqN0p;crR|6Zcw}|;-xOLMdhtZbqkITQ;YN)XOP}sch7bewBLB&uIn;oRfwh#fp;!507NuTWsMm6l?wO!LKAyRZrwz#@-21sWTkX}f5^fkN1)gg^c)~Pro!*{9xr3^lPN<LdlUUz%$7x7jn5NXSeW*bmH9wR=q!VgGj;8{P+h0d$#j|jl6vCPU5RKbr>_n3GBM;3n3C+#LW+k#@sT-LifPuBbFeD1<D(|&U>P{FfJQ()uP!2IINL$jqi_oDim0&Qf2q)4>>aU%5QSTS8IvDH0*rfG0>g7X@r81%ij2E)H|-PJ3P4iB*OZJhy%}W<CRh+0J@Gxc#Wvx875y%)MggdgPe>2Nl%$Nsgv+|!!eLM=(mG-UTFPll{udE8V0d8dNHy5UWVFwrC=&H{=}h<WzhbhxHxqP?S8T_3MyxyxyZq89LC&ngGVTa$_rd536v}^Ifln8Gf+baG>A@j18H-35#)^fbD3oR2Jr<k-Iq$Nt<!Dovz~TvW7aJd#`n2ccQ|ds`P!RyPIYBY|irDfcZT5J3nbxlY-+%ngdcO8ZM2hqsQH6kT$=U};y%H4SW2QAS@}8l4W1ITk4va6T66_&$rj<mVDCVI#m|AGs&L_;g0>^JMY}-Ygm=>Sq<G;}sloaU)Uji^$L4f1VbSb{$o`5HF6{Y14kAas(qxZhSshNgZgADg`8Q*87H}Mg(Nd&S$Ocqk0FM?EYGYPFkPz;0*FiYC2+dG^$<K?w|SbDF5=c`Mc;!LAzJA02iWyOn~GL#e-1u8GVc~eJg|HJ<+&m0@$Ni|7T>*$r*68u%`Qdp&fy8h+GO`YroK3K!mJJ*fkX4VOLME76NV(|Z1djYA6g^Aoxs(c*4+9s}k$>Mt7-v~<Pa2cFrCKu|(m?0MsdyI?q*Z%5tgAMcp*ZCQKUnCAzWY0Zt{xPfX5|o($77zmn>cwbQdASzj2~ri!@H!aOsfF`mS75HAS!-=kIx-d%BYT5@oEY;lG6%j&EzjXrnT$C#Rvh|z3UdyZFk5P*Oy25X1A6`6Lhm9@vWE!vS`rvMnr#bpe2<y1M;o(!WRE_}+4nXut=bc!Y3IGRmc*^LJoeK(#=6$gl2U^QYvACsd@(y!ip6`i&!EzN%yA_kig1@zz^;4G4wmws(;vL4w2xqwUpc;6lNXH6(yRE!m_%{3DQ;NN53|C+cuL~!E$5GWn)hzC;RLC?@QN=yNHWqB+rBnT9J<`jNxz!b2p55If-h*?Da9+4&5tHZGLY}8ww@t^|8zoxd~l3_@2#A_pgL1Ex~e|NuHl###CQo+*kE_IXJXZ2W6)?9uBVtKg=^)2D;M0x!JD^7ixo?+ne0oi-{&@)ydU?&QbVdEOiSz3;kd3sR;@A)MB7Dp>O>%QsxX)S9TwG=&K4(PEybc4rIf$;`2>S97@v*5t3}Q<abB_JVgo9lO@cQ}Z;3_u#AVZ08<)uegmF{NP=&1MFuyyA$i|hJ!eNzc`rx$*V}P%!Wnfm#evZ~;!wZE9dx8D;g13PJO6cg@LBwJfvk3z!(jPIE(8Up`CEoV$y82B(e3crtJf^^yi%q7>v`u?hF{{S%l3!GL5cg8YtUfW4Q%Ll0pi^~i)m#*1C7|?Ym6sz~M#!Wg>#LD@#N(?(-wcy*fzHWvJY=JGDjNbEF$4iT#bzxR7=lGmdChV#cyeOIjz}!`_;Q2z60`)ib}tt(n81POQ6u-+y{a19_p?y>MRXu&k#eOMzK%8mjBc+hQ{~5fS(LbtztK}N#f<NbYa0nPYU9Y;g<L^6y?*jg@nOTeCV<3nym`U-G;46=$dboi#EVKgLk%VKNZ8~Hu5NX&wW^L_!oVx;bpX6?TEqtS9?TS+&O86pFK^8`J}{B#-4PFQWdjggq$$F41{+;`$P)F)DX1;@C?ffeD68N8wn%=aV?qIofM&sdVZN*w34IFIspyJlO*^Zbiw_|NwGmgSK?OunT+(LhLYpALAtt_C<CPBMAjNBYS165knT~o*nN%Nmf<T|@xe(G^RlanJlR*hQV8(_F^Wdy)snxtB*&!o)^J9zrPFqM+ox<qheG*gqM~qRF5(@nR?DT-~jb|F6{?D=_p-wqHU8K`Y2qcYCa|+`tzfkQ;qnh{|y2dnWh1TGu35=S))QZAq`@twuppTpjqXkll(sk1CwY0A#3#`hhmKxt|jBvZ>sZn-A)-^{BNA4Ap)>rh5o_nQhi`mk0Y*a!lp^M4y&lS0n5`CI2#xn~{bC>#D^=#1LNBB23=53$gL8p;+)O||)6A64`b1~Rdg5H4=(BwzkvZJyr_yhWWd~?--j{*;|Kk-u*f|3$5rZw@tZJtb$$BwJCDdo^slCc|}>ih=0(`)RKb{P#gB@oQP$6#{6KC%+7%=C)KL^2An_%1$tH#pHOtV^U8C{F_TUFzy~PYW~8)kN2CU$J_%mvc$s9%Q{Lu1#$HdbGa+zIiIpko5>d058L@<|?EIxopT5nFJO954k<FA-U1oFtExeaeja{kpP{jL<E!PTA-i5qLMT8cb><o<$`8sm}owI48S*r#$KX+HbZ!bhVlBdmK;J`m%{?^l`r)oQz~O>2)}`V7pDCiYWDD@H;PM=K<RgYAki?kR8r>amJ$rdSUFKZBV!Mv%9^-o3tlqFYsxww*2&r@iaH+ogVMb(zXggJ+XMJO955=mVa~4WMwHWLBx9<^|HcvZ3de;JSCG&^%xHM*x5{~wa(Q$cSru>I&0x8!#0-wfQYhst>%z<CYm+IO`KDnzxmN(d*_*Tk^X>=S<tgDME|5DroNX@TSBuI%Zi=`z6&Et|TeItfjjb;85jgN4LX?+aSDzoxaJxFfXZ>5c$b(mCZ3_I7DQJs*C4!8u-g;&dai|l#y~;T*mpNDc0TNanTJ5QcWmN_H%WPuDS}~2|P{YauD_v2&yli~t>!!!~#?kFB6B4hDnXl&(!tJX>P&4AYXN{2MwQypYFDVWX9hPG94C>bd29jYS`-w}xyb0`vW<3RSiDz2KZuJCRNB%Du8?FmXWDWvf6ylp5oW`4~_AUm|66gg)>t&<yDel{3Lk9I{`Dp^g7Y9_TouIOt6cwUWQAK7z0E%X?_{<FbHjaJ}k7Pce75)7etiB_$e_t{5R28G;i1&%1pj79u;t}&r*kNOFINa>!tv*j1poye&g`?3jI<r~?H$-NPJj^&El@u^}&?$Q&c<g}u4-qfOct^cGF_;sbN@2&}XCTGGmU<9S7vBmfXqpX^y%t?B?-SH^F?`kgeN4Cf7I;HsjFDv=qzb++KuBMQ7eTp_vW&8^RWHmq6{!Hhp`u-ZxEnc6jRVJYJngbN!O$_whr1-A1>2vM!+eh&+!C2A%n99P*&Bct_TBu4H~CnxOjW;PW;=!iw4QZpQao{=c&9T)o`VO|`=49p$sYF}Cd4hb)DO|hY2R~2E$t0nP5GY$u;_GLV(nO34KJQxu&^IeEG%Z(bXO-y=V|y^CKTm`Mx0fQa7>gpqZK@wG~f<H8F(T`(QU35@|gn1mzD=tXHhMly&fG_4J?fsn)tI{^_F(A3{e>3E{^LBPlzNwk;J$HKLH+qQsE-zb^9U8nVDF3Y7AdMN#qCD8Tq_i#vOGepHzs=#Py<_wVPKuPupF<;IT;>2&fPNhuEIxWJ3F?xRX6axLHwhvl6P^9afgPmq|77Nfmk;&%%z1>}5t@Y~ZMFPyoBh)dl5@FHwm)0@qRn5MDI*w&i?HTF=Jl<Pa!@vB)}*gM_!IeS{bj$Z5@WaVbzm_9djv>!THV475xAkSqD~<U~mT0WP|U#o;k6y0c@zG@GH4#s4<)gjT4)6dVvvD=tL|7_#l+_U(C8`!W`yY|OxS*YX<RN;~8zn9BxK*N}{o6>~*1sbE6Ov`x;tri{(KR|c43C6dUC1h5cHkH?-NgH*ZRf%1jPonX5RjtgwZ#jAmB{;$Y*_N^U#Q@P|u<{PP6f=Oh?d%)RBML>v$gb?p_nLzl4lH8JHud^wA_E00xGMAhSo$wc^{vRjXMPY-tYxJ0|Q?bw-|3fBy?Sl?+51I-{A(Xm84<2LR2_`C94N?;ucEEkTKGwK}iq?f7u+ld<7g<(}UU2+q6i5gJGW^XfzTn_I^y2qHEpJ81$)>8^0Lg=1Nn{-gY`{#MA*n?<8FDVR9rBLX3U7hT33vb!L7`*F8wBNhMI7?()x~u%CRwf2XqCP{xyA#?NT4yjw5P|UcIl2StkfOy1IXuJmUXTgeo~D1-O-fnY?xIq&lNBXS*ZMXk=lL8q4w0l+x`j@Z0(+G98B(A(n2nNR?%2_ZQMDj16!oc*&~~t_2nn3<s;T0JS2$X>OqxJ_GePyV^ee-0E+HyPnz-YlCnWb5OJ42g9qQoJ*kGS|GsYvZ^lOr56Lq0EsM+;^gTkNVkX2jd!~~_U)nqRbaH8bNMpU%d$MEYReIoL<cDQjV-D-fR%)+@)lo%hG1HT@VKD-x2)G`OMu6G=?&2fJfav7IHJeaK@6pYwzk2Er{e^Y(_o$WhoDOXF&B?(J=%O9h2ENRqK!A~iIJiOkeW6MLuaO$Mrh6|E0w`cGD}T=pdNG#+%MG^C&V@L^$zUjeuB?hbHtQ*oTU`AC@~T;hk(=ru09*(<`^F`T{MxT4zZNl6dkgjXldEQbhog1~HhheIzEfwkJic$yu4SYnBT^fbDtGd=YKrbd)=$7}Ef+C5jU5}aMi`8rG<07?WsQeT6iTz=<(vbk`ye43tG_;InC=p6cjc&SjEZ98XlsH<0&B@WjNCUp0@nnAsXe?x#$0zn7Lozj=iC8%K7#NG*zQ^EDzy{=c+;vZP)T=ll(FA8w&Vhjq<hqo6IK+H9JKs6$k-~AUiDEp)+T-BhHaeuKR$ka#I^(fCROwv(2NF9CW<1_GZFqq!pC`vT2t!Y+E$>pjfrt-q4-ZV*Iv;1T0uQ?IJE?%7mvF|&j$Fwz*#~f0W1|V2-$KnhTD0J)qM}(BdH|ndmV_tFD3-i11PkaaJ7|tk`|(4H-$od=DDk$VxM2S3S$HA)dP>TO^;EPl>Z2ttKi%o4lKNPYU4d#fAnEgaMR>HfK2Z=pNB<MyF<MWPahBUa~YVz+&;nb<SGit*OH9)z+V1h)xtcFs*(t3#aVYHt|t|-Ar3_^_=OmRY?bxA>N}Zl&()GaA0+r%1PsCIr71?0ag)g5k$i1w+_*K^uDh1>oS2NT>iu(vXfbDEr_9n9?^tC_#5Ksum?`mF0!j8-J;wlJb0uu?f4bu;B$j%}#k!s6Qv|ZmF2&?~Ozlb)UY1u55wq=9_1#Nu(Sr)$E|UQ%zB|+4Pt+5<ehUBCZ^yZlotym^-K(OcO^qM#bJdjnTxB`7WSuSs*yMRd<NQg(k;j!GWYghl38Y#PB+$p0Gs{!o9n!ONYNlAyk5{=lE6Ak1B%!V%oJ{cYd3{k4UC_M<LsQu7adhE_gJAT#We79xF4Qyops%-H7pX*Ih27Bl+<kq@DrIX7jL_>(bec@oy(5(S6IIyFGy;7WJy?m@djCp|z=pL8ppuw7sm=GFR|Bx{><RxU@v6kk`Y~I+nchryP(KiMyB77Xg2pQt+@;^+OasnuoY*MdJUrQ;kr>FppH!bKeZ~i5sGnv9Ivx~GIGi{3?0I$rJRibSTlA-GxJ`xrm1;}<7TyN;Wr=`INutgtsV$fJIijUUZC`VvWkBSLDQY_uXfrSrW;+3NIWnX8PM$+;Hx!P=OFB&SCI7qAHuW7RviHps8So&Oo^t9=TjNv0VB=m@KSuocf^EDSM3C^2X?-@nq8{gYWpFzM%sZH-L4h`zG+d@|tjBe+3OGv17vh49igG53`HdmKZhH_rDWaLY3A-Sjsr{mCD$zoOm9{Ig8{p!-90Pv$<KaqHn)Mf$=jx&s9AWUEBe!0GGxWG10bMs3P*xXHo_m1+Z=P|E6ZCI7j1ch^d<{T?^0hbsaM-*fJq2o#_}T`;9)|f15hrBhF9cs(73i;garY`(F787A3rFF26LR`B1H##I_??~&@422x1AVpCYN`)nS)4^Y5zx3Z2?Sj9lk^+qzI6?61RwHWd5e8(nl^r9fCa@%U1~wkgaL}IRRIb=tkI3AUC<u+StqXziX<q$Z)tZ*aNswM?>a!$Zi>B+q=FPBU3-O}Nfmw>3Ma~<m)Y`<s3@USC5^NU_>UM9DwJihD{lozHo}YQNO(edG}SzoS&;Fn8F5<A`kduYsw^=|YKLCyn*AG~xD&uazEX(XeM!0y*C%&)DDxH_zz{!7Lw>jm&%kyMWhwq?ken?qWJ2WOIzUL}mLp_d5db$w`?(x6eJCRQz(vhH3i6G`)<!^&Xku_EdrC;Bi=H8Rhm906w#DoyY&5H+3cg@CBKOKI8HEI278JeU6A2Qc(`+`Z4wwwOoY)hQ_l|Z3pf~^YPWXhlNg@z;vOwQPls4Spw$vP?9vVE9*<xH9l}+BnRr^T39>C{RSjeoQqXY2aeV#4j@uF_oIQSl<&m*0p#l}wYbw~uT6cqg6w6dZIO_J(o^u3OM-@`oY>o`QEzSkv-!a<GOWPhl&ZE2CU??X0`@-BvW37x$`yq>_I>Gv@1=O)9~kjx7*4T4F0LEW|5I*K{jjU>b+J;9Wq`fQ>QH$i(C`@;(v#e#S!<_xB^0k$AQU4!JI?;%AD-8CH^2}Syx)nafQ2T8htB5hdC3xMJ}G6H+KxIHwnZ)hwtYlSlxZS=Kmty<(Fo8t-i*&s+W7AqDq>E-I_6+)54p$=YXu#l+T!}TbbH?P&CRVy|CRnvSB4aWgTvE6Xn9HFgxD3st?Xh)(On!3wc6=HUQVu)qiX8|?QTY!{FYEBbmL}ZXiDt+G1dyoN?1S6w%j1F@Uo%RHN6&w<;w)yJu00T~z=k0_|BaR(M=*TXTCc|smtXVA)=pgX-iJ-3w@Z-HNe_2Y)>4uiRP$=l!xUP3S3=tvs^R?8RCw%tf9K_2UGQqh7BD-djGqTnu<WTx^`cX2W1<0o;_K_}|wDq9Pbc_0AZV(DQxr!$LC~#mtJK!i6Km8%-!#PIKAw>|_C>kJc!ti7@*|0x-{TzFMHp-CjtCh8DC>D&93w%E>p>bhPaLruhf+*bM1TO-D11Dbx>iU7bP3ESLZMCWo*D$#Dz)eR>M>`q}<aWf+2~>tkOUqW6G;on7uakBZoUwzc2zXmM|D=fhT=ogvMBiIoV=xqlit<1rgc-bEBqFyuzjL%5_8Z_<f<uBaWbQ=4;apkC*f_^|66B)0W6dtF^&qMcxri`@&IOUzR^q0mM)7019avRHUWiUMN~{$`BM9l~PXg6bE!((!7}wA$*V7scmbQ~{j`9uBH58qO4}<bT8VM@ibJ6D(?2hAGgJ2Bv5TP$VEEWZz$&siTCY}n}rEy4>rt2Ubb8p=O?yMBb&aWG*s`f1}%@LAhgTwujvhe%=Ub@OHQ`8k9>>zb>C5x0~K-F#fB;Z%I%rx{uy5m|1M*_pgwG+0BqdqxeBD-DFY70b=J=%?NX)g<g$lI)h<4oBn2#DAIM&e1y_mNX+jtoWl=JPFbNPgB}ZD;)?vo>IM)?HZ=ZoC$u|J>#o(J>SURU<KXx1lt_n}ioSiFaL#Xmhm*{pS93Q^NtPyUts57L5lbo)!=N!iO=4@!=i*w8gF$H?+6xBAI1Kv}9*gk8>Q_Xv6%*Jy|=F>h$DM`Nl&jB+qLwWA}jQS{_gC?H9tm#W^^|%{$B$(y)UtB`WOR=s{dG^{E5c!s`25z=hEFr7w|lgl}xxqCQQ5OsNgMIAV(oz{DS?-kn`4;lNzZ>&<^T0UcU>{>1>+VA4{D3kVr9fVau)lXEkGa_mFOK_Y&WKw~R7tlzA6$dADKqGTbe#tEndj?N8?>xN8u=yb39koh!$=ZBHkr&{HDon5t{^hyd1XwjAtep!_K80vSR8jTS7x4D-*SuK}4=xQxTgyVE3$Qu;n(w2-x+at5XkYRXNmJYXZh7$&_65SE;rXzsCC()IkbgiuhpVb<`g55?w?&mc}7Q5Zww(C$?T_Vn`;8SkjV(>wXGex4DIkCDe{(oV;%8-`*Lehr&vyk*hXzwgx+nN&ZP)-Z|B@D0IbiP<r31;@<CXFIOuX3rFOED3pklL<S!}ZhSitKXF+=46p)Mp^kG<Gf2Q(-tG8+yW!175lwf*P>v3;58U2YfIQe8RS8^O5V5D?A7IAW;Y{#~NqTMQo&V0*t{`gBC+YcyVD5Cgd)X;2vEfFs~Eyv^DW`tI8<7;v|MbpvCfF>!^fC2~)?o&rcYx;<ymb4n4WCJvO!f=cNwRgUVE%&^r(aL+rJ#xprhWA;`iTm5nE$0z)|a<x0f00xxblROUGQp2KW~X~BN<7-60_h8p|Y26Qf!zNb5+UBnb}sp1R34p<3=%C)KC!X5B#x$KXagk<_eEH&Z!#d)zOkQU`s5C8MXX77Y8Itbe29}tI3#E>A4P4NjE!WF`;G!5V5bdHy99(!7`N=rF6nRqmS@HI3-_Lw5hlNA6y{+O_^#Snx^qN`2%=6e;!9Rk$Zu~lhfEB|(>tL7Af$K}51H&L%!e3TGhUC$xG6YUI+GULnzNaBU3Czpz#NS8;33z37s`r~N#$tgi3Vi{XU;~EEK*212*$v{9zV{esYYXb<`?!{tOS{4O%={Lr+#@5`D)gpJK8`IyJ>1xA#dWIMVqFz0eX#SV!WDbK<k4@oxUsUN<RFt4>s76M~^l)s}fX1gW=YB&&E{*I_bI(JF3=KOV%v=*Q$`mmAq39=iYDhNkV^(Q*(bIX9GBg%r8hD<Ziy~WP|4rFy<>2}8)ryM0wU#kE*;XwGWMXy38GdvpIhHcAiT83TPh!lfX4gL83M-aNKsL?vzXrnC1~r2oEV)57(phKxz-{^fjtybd^h78p>9V&Ny&iF38=P~}FF0X1ChyO(zObrEvvL1;Wn^RTXsltX5Om=Fb@It{W!TL~^Lr8M?fzb2a<2dXnzNv7Eh2LR_i8ho*Ma1$AfmtCCC6B|?b>1~8mGUF5r4<`NBJCZO3E+vM}B1i;1zou+r*)aa}e+WzM}pS6>_0OcK#jK)5cj<g~yn1(K~^d#!m<fB2<w$2#z7wny#V!-M|Aau)KhE`pR3O(|~1&tRTh}i`w9;q!<*dbt8(MDTlm1*3MRRE>;k~WGWjhm&$3#n6c{2^BYt6gf=0*NlSC+L6b0bh1VZ+5HGIyaG4-u|Hl?2OqRmPAFU^{1}dqw15EZlP?PG`CJy-RO=@&V{4yT7wY}h}h~yp)%nFxx<8jZf8(_pO4jPJDs88=5t|eW|ZD*HJSJNhW?^O1A-R%>V{lg<j=y)G+t=YszXt!Smq_AncK-Uopho`x1w%wZ&X&|TujWuC5YUSJPUGWJ7MYfm1ODGG>Ed_@o!4j5sKO-_`X=$ASYR+i7c2yNRwBoNj3~jj;UxOy_Y4#o!Cp%aiy6_52OsJ<rJh7Ch0!>s&Lr84^9FTYg#YwEoA`y_#paJyNJ5VF`<k`pAPA?pnOr=dXXZT5}3d_fF1j9BggQGJKrsen|Y6*Q!R$M0$r9&5GNr%=TvZU<%GHgc<J9W=llQn5D%>X<>>;D(U?)MVZX!>Az9n%-E23k?ux0I9(illd5deR2v<O+)|d0oT_b!<a&xY`4yY<pp=k<S5p=5;{`1<_o_IfE4BFT^&zz)f%u^h41cbl|Es7xuec$~svhTX338I8t>9X7c!G6a_dR!CN=sKTai(pyR~e&MU9KMmET&fdHr$gij4($`H`ii2A{EehP<z+s2_}o%oeFBe;6DW>gx(a-pJW>Kw>aOoFFeb*sEeS8|D@DPcuUHH>EStC^uI03M~5<yC43QMaZ%FAiPO9<v55*8GA0zT$>vM5fsz)mO^&HK%r-^1=bMN=tU=${U&YUOW6B6IBGzCr8bKZ@cyn==yJ75sRTDd<@!cbf@u%UYon;mcA3}tKW=@nETkx6te};8Iu{<=OYm4iB(1Qcz84!k>GY53|gWx9C#`0RFQP7t;}Om2!;u^sL4=|sGA6JN$%zSNs@mm`j#+ugaHp{k{DcimzV9bif}Hy_P3YpCvHB}^bF&(ylrvD9$9MO3gYUSLug&+b*`Rxg%xC(0QPYZ2sI;E8;iBDyGkuV-De79eRUwUtanQdkvQIJ^NewjRTprY1lk^~^YD)}3iz(bqbyv8&=pTbpOx|>OJ_+f1Sb;XTR6RPkf%J+|LK5N0R1n9wEHoJB)035j>2<_hQEqNZ>d6JAQxFu)gP+c1z8yd;&{>rR_IBD)~2>+G-)$@i*)wqLD>nIeo=NuyrF$HIYku%52Njlr0kWz(##TjY}WXw9N{7qVqkNfLMms}si<;C5rPxn579&WGH*+XgnTN^dDAbP){h)i5`A<m#4z#XDZz-0D9Yx`d;WBF+=dXBLT7yK@ap&fDN+__K;~%V;IVp!h^}NaAaM6eJ)dM&dIJy9l?*v2B@hKm5dSIZQ_&v6hg{O}hbf3KHn1R1!6Ne;I9_g6P==6cY-n?zUJ|`w3j9rQnGoJ*OwC_<T1r@cu(N&S;i$Tj^Zp(S$XS$~svwlXiA?!L`B7pd(h!;G;@k7Yb1Fr$e*W!*?=$dUcIxEOolQtTDK=Jz&fi_R=x98Z?XhMPpu{cmZVU?cJ5^CR7R%#nz$eTX_t~DEUO=JO*F|S1v06n-_W%||!wNxGMlN@#YPGc?rO44;<|4}zh{&}@s;5$_>SC>i8}#4STX?noBd@-w*k5&DF<h{26Oh`$bV{7XyN3p=A-QZWsf1x5AYs4<zdyy5<ks1wnlU}|wM<c1nuZS2Ed1Yk<8vD<15}y~IDzirN*VR!N^dJyLYYU&rB!$6FqAJ+2!hgDPei<-*gvnB>Uq-TrJHqd^J@e>M=U4uYI%;w7|F-h5|tDVbZg6FalY)1bP9ItO<A&9mv}SJLTPN;EjwOTI~6`Qh&>pVf@TUbHHNNzMx)x((8Y_HZREfAI+c$@8_uST9~1Cm6F+78^~<a9U1<+vjU~DqV1r}G(1ML|0J{fJc6wO@L!nZe(DhG=kOy@wIjNH(*=yP+@QXx=r*qjj1GaSg@oThyF%sATI||2h@#4r((AmeA1YfVlXm5UFZCor7q7OkzgXZ|1#fSsdtrlfEELI2I%CSPCg2Vd8>K5+?-AK`SHK7(igwKgo7&b9VR&ce#(bsIfqw>LCs13fQNG|yj@vqe)r{q3kYP4y4xVSRj=(i8a)BHbIC=&|-bDgjr7nH5$zya}$D`5pezcjZ1wR|J~;(HW(_FA?*XrH_=s&-KUicM1RV!cp_W9XfT;#fsT2Lr_JhX^K1j`r3R+4n~JxzG#9@arA}a_x=aFEEFyB>EeT5lUf~(>fGO@bfY!nDMw68z$dI+S{x8cvLia*WE8f`i>PbiiD5wLz;e;f_)8&%HFpP8ZuWV37a-m26bvO!7E60;R7v^vHrTQr<PYM2^QgKfDBb|o@n_F?MH1>0S`~hyVc5@X7JGV(0fwpyACS;l?RpFDeC`)hX<Ji9fdOVcnWyM2WjrdcN0J;4IC?-H`-Y6ganCxMjKa2e9qw5>V1Q6p4E!c<T|GXn<ayRwFy=WFrOqvJElp$9h7IR&TjuSdVkjO#OnlN+?gKb+=BlD)yvq(A|fXZ>^DFPnBnP@wQ%xmJ;74M;^q@j2tAi24G<$pAOq7uRWBNYA-Kduxad@*zW#>;#1Qg10H>1<%=~bFNFlXy*T6_(0=PAJgZ_1s_n&r$;Q}eaeG70D3tSOcw!>P6S?Zn{?4u5GsUcG$cE;P%MZ?ZHzYtJ$dRpPV2DB!voRPHzK-?~f+<`>A<W?w3AceHb51mrqonjU7?07kZb`on(q#byH+`}Z?JRf$hX`o4jn3m8XF?BHkng|qrfC9MiTi$L191U~M?_SgC-Z}ncwZF0qnTQZpw}`}R+5rVW0MzpDl}9(0Nd*aDK_r$<Tfg?tF>+gv8WB^`Z{Hyb#4zDm7hm*0WW~`9{MNg%E)4d27ar#@<{RVUmNyl88iZ%i`9h2T+oy7BJl??pQ8sFcc4j_3JenaEI$-ri0f(f=4mw%q#*Sb6S5f?GE9BiN8r`Md<a9g)&^j3N%@+QeA{Q?!1^8>7pFe#C-akfnh{q_W#Z8dmRWJ9L0Jv#u2MQc5|Kf^@Bjz`}l>h{SPf{$lZ3PxgbPwCL24GRZc%eZ$-CO{`ejQud&xEXSf=-e-abe67nC{TZr^(Z;25|Pz>2%AwIpa%xPkxEiCzJN8F_Yik#~n4e<aYrjJ{W{E2NISM_dD}$EyFn``CiiOb&EpSC_(HMBOwsVfA&!D$<QiLDih#2*>B8%Y9Nw_x@n=6uw&s6GN+{JXRA21wTC?4sZYE*$_a;cF@Xpz`SDnX3TLJpn+TOBa`#{PnWQKIEkmMIqzhPjWz@A41+2#C#$ptza2+b8P;~gsJ~h9IFS4-ZRd;=tyA(E#3Ta=qd0D};bfWxdm+ef@O4sJI&(qCI?K+1+4=&Q4*P?z5vU1HCIkQWa(BS>wv!i~iAi4>^?B>DE5{$Q)$CCBth`>H?THjC|o{G6kVKEqq`fT|bvr{~^vDbWR@Woy|NOu!^)t`;dRX7C)N<CDFJ+PX+Hcg|YuD2=-ygxG{6iQBnKs73SAv>d*POaD?d?Hjh@usHp{Rhbh_ThrNSTix7DGBtI`#C=yb3^M)Nv#j^WKg`I07(%JuEtQnC-JcTL@3P|2GV-Mmm?}_vfwoT*ke(Gv?2|T6=x}X+khiUuDPgs%T^w~EO<Y*U9_eorx}F%I`J)026wx<o9?bLS{u1f+Vzc8K<fJk^G!g+=XB}qx_bJ1Zo0#LD6at8ZM6VFXw=#7Q28TpES00LB)##+-B^l{6V;WpJ_OdvX9Us3&{`Ue&rXG^#$%;#QK-IrPJ<O@O@*`3*8VMx9^&&Y9hP9=Ndq)^Oe`_WDWR9(R_uWwlSLXDvYV+r+{v{vN=cu?4mFfki>`377YVV@byp;nB3rTGVhIfD)Iw(tKY@T5oV3=7Cx=a-v#vc|I_yXeBvZMDu{(4<_glxcnvrLe=F5uHqAk~LnK!g2&oxYQkFE-Gv%L6Kd-9|RC?dLUpR`dxTZ>(O=r`I>865;nhiEJ5O_pYqv2r%wL4s=_rpDLWED2$Y9fE^IH*F%nyl)9z#n}`voWwgs?gx;Z{GURX`<pRJ&A829nu@`5$V`<K(qpBn*=f}4b2uvs*k5R=Y`faQf=8T-L7CVB2LWkZ%G6RjaG8lB)hkIg<tKvFdY?W)<BPpx$B6)0BdpTrPL74Ipp4o|T}-VK$aS7Fem1e3`4=0|NXjcwRY~~o77w_O(s?>?u~~3K;EGR)^6qc7V$~0Kanu7=geU%oj;i#0ae|MuBT)~_a*A#mUt9AC5#s(6oeknj@gFv%fns^V^>B7?HQTX21OR9fef<i0@Swe|(2L$MY?8XPC1)w4_eHMKnYPE>bc)Q5Pjy2ujwb3GB90><>$>dIGomb7F#{~UAjRzV&PK;TB@J&ZpC`I`U7+}RfWeAj*6IQFS8PVj6}DZ8IXTr7XUIqh3WnceAYYZ?OMotM5uM9pL;M5oi8*3rkg%7fVO>xnYu91_@F{niovFXgzq^bF_5`{%b7uV3--H~rX&EHQT7RK>kXgkJ@TF-Srd(z4KvE74C%MOAD!tWTL>26ryGAEscJKo0pyDDr=zOOi^fo+K8d2v()~9-Qvk(gUAOKywMccwrhA%^rvK+U|nG)&77&aJ05E^ba#s*I4jJmA^clHMhzyD+uaw#|bs8SH7oU#P<O$+Aa#(%K;dNVAt)E4b(K4XpcORq4V25K13yc2Cs4t>j0Lw7zcLE6sBhLF2yJhSI;8#WL7s`|D8<1+$WD89>4o4;lvcB3f<&Pq|oHM<h}?l~76TRvzs-F(Z1%+d2-Mq4_+?jtuui-ichu*=uUDqLoeS)M)8<7A2e+E~3<vwz=u&9p<27A7K!h1#r|ZjU3|JY+^mo({gxzXyHo#?#<VdEor3WGXgW=ySlu=8shZBsbq<v6&@A*(e;(3ar>&Sn4RX#UA>H*rN{IuwlbBTVJD!<et=Lkveq|315XYAak>4WE>yI-LP2SO-Or_()K~K&p&mgdeOxW5f1=&%yKdpnaOJy5qOqfoykLBMm2^11=H~;c<q!XJ1+ErLBz&*Xb=WZg92m&IENY<%t`U7y(BQmPJrv-4WuaoO0h^EIsl7SZA{)}fxZ2|2LRSKtWY0RrT+~_WY_Pws54nup4Q5AG@{+-X3E_=Ws(``EfW#4y`!q?p=wG30^tGM0hu;AdS*5O=q|28Aq+dK8QMT?*swvu<FWAuv_^yQ#61a5w!n+Q4YsMkbUV>r{UH?WL^@pP#I(B<wsdo;Za5ndXTu_ga^{?1?<k6*FgOBhRgt3Jg$V_Fy%EUN&Q!Kor=!c+Xu>-;Ix5m=$;Yio^!cYMG))I1<oI`@7VBWDVya$iYsm>~7Ssj@%Cpc3xFWYxv{}y{t|!Jgy0hnxqeF#^wcmedARhAlzU+4F&JZG_5DuJm9L-`{A&kdE6J5vky=2q+=ZEXCM`~aVl)bAQA8$M!R#FE(xOwL0@jMM4_;_^om*4I_n$sJP?Do!W!_1s*u_KyZTcU|YBn{I9RY)6+9Bw22F2MxDlNg33v1uX!0097=$(qMArwxw!JQC0PegHD5hZ<{sOG(Fqgv3U#@|!rO0<NKO9o}!!VI1a!!<;OOw<f8~7@HC{mpYGfn2-r;$%TbsBU1s7dz}D-wNCO`_mhGM7;x@baxtl6B^FDUTdEiwOII}~lHIsK1CS}9Zo+kTj>K+M$GJnMC~}BttP30tQ~;3#uy$4#lbJ+fZu=>5ZzHpsj-E^j3nFMhfL^yMbSUqq%<wTW7;k4?Xx^N7W~<AFgoH|DGMEY#rUw=veJoXfNIMIVPSpw0aPE<ZAV5)TsgJB~(1ARs6TpQSmhl5It!i}J;GCc?O2;#fo>(yn;U{0kSoJ)ukFtG-)y;0Y=jH-qv^YPdp{`PdMob4d)_q-DZ`D%$l2&M@_+N^lxodR@qfO_Sqmpt;k1q@`Jr<k=bq6>c#Dtg*Vtt(4`{$5tJ*6Tk&H7%`a6klbSP}Gni``uQKlivj;GgLC$Dnn-!OGm0<XP`sn8NYhMQq56hCcL>!D1_3+y&D=-{LHO(Fy)<`||gL=bkMPQCEhy?Z*FBl+URJf+*X5jMS<O#f$<?yOGBn@y3yUyJCNAZ0eS>F^)1;4=Rj^vF+=1+h6G9OS%2;-gC}yrR2AbF?wIs+ts#*%_D`I-QmLT%l<33)8Ahc3g~qf9qZ((`&;R|>&{Z@Z$Qb?-M%+;-}ekR)?<+E_%;aN#+L7^qZ@Gb!4hzZ|GqX{L;vN|*Vw2+BM1xeW-?cal+z-}5>be%kR-%h2C2H3Of%^sO&sNazyEQYo^}zUh}DsZsv{^YoI_;9TJ=pYk9|ry8jU_2=ss*Yp94PXK9G#A3-;-t8e$ivpb|2gp)y#8s`#|2L1+-(c?CMJd+3Vg!WJS(fIyL;7QIA}&>E;249yv(Qn#4_dGeU#qnW9Y+uJ#zfNz-@4ij(*v|o`Q+`-taUsG=v1Zl8dbg;pKFS@N5<Y2}r%~D0J#TGlWXOXYgiYkg5^?05=o{p>!H!J$wSb&`Sd#$-&LkSsoPP_7L>Fv*}OF{<9UHf{g^;-FL@?HD^QZUPzftoo|G3q&btwMd`{@0#*!%I`>!;v0y?rJDRhy%N7rvD!EbJbaJtjn;;(98}iR$=;MS0pM9NIUMbY<7O8FuO{HMXx+!yu$DjA95g-D^Z=v?9k8qm6)TOq0>x3v35y?u)L+|_$wW8y@};I@<o1sKEBVRbbN5F%g+DfSkJv0gO75=kCb-ZW!KPMYml{<TjleLeDH?{G0(0KFV+PD!l9q}pUd{f%Yvi9f~jEOJB!8AOLnNVS;$4-l1G;mQrX~96QRm+<yd;dbq)Jpbj%(-cJ)nRW{(ugSNN=;NQ%ei{69tiE{_r`{S;_zOh9glaNU9eQLr0qpeU*1#A!)xAGJ#|$At9E9_n@zbwQXH?6Ubo#{Gq|^RQ6a0c0!v=%Cj(!(FQyMet@#Ycm?@CSqwKO3g~6xfv-(MiHzOp_+(gBHbz!VUA$l8%ej8jpC#9==EzqjW%dlhNEmET;;2^c9$(kTAH&o^3^XI3hlB{8g12b(y7`RO}pNM>-l@^{vs`I+1t5Fe6Ql$wcoq1{UNu$=EqPYwBAYKzO=-OJ?zL5B>T`QRL`xOPu_O*FR`g_NAP$NqQKy+Iw(oK7#0lfubk6&`M17J-O4_7e6B6@7#}RtYFo+nvcmuR?K^KsQgn-zh24?)0$l~;71n@MZ#DP(^_{lYg)>^Na$2s%wqT3*R5`DA;w=ZU^de)kh%V$VcD_koyN(KxXnBPPZiQzT<1Q{PubV=<cAIB3uN>g{zJ@LeE`f`wEzjcH<Z_beV4R-!opfzc(1&rLKe4aB!Zt<tpuY;~x+{LS1OIw<*Iaz`c{kY{cZ+;_;Rt3jR2htARC7rf2T@`wk)scNcMq?ef|T!T{CL#r55pW^bKCgGPLv(0&;Wfom3{h`OWdCunp?%}Yoy_;(FbFM)`VVY2vumR&y;UnE7#4pebrTr-Q@mvvxY!rZ_Bd1j<0EJso}<o)YZ&T!Gbn(oYG=WY`ok}yvrHMwKf?V65A}2CZkdeQnevX1vI3&$<Pf+HI-jqk+k71ZP|YhkMS#%j4{7&pL=d4cx6{531t$zaqWC^Nuz_jE5Gs}DVWDzY6qBLtmM{<vf7|XvrqsW7LiE=0+B=>k)k9C<PYwW($0RYwv$(ACj+ko#JeW2!R8))auIK_Ub>uc`%!imWoVKSCY8wh(B?{tCfC_NDf4E^lA;KmMO`5aTz}!-QPl8z{GN*YXBg&@ZjuqZbgpIKEBl?#ygqQ}K~s;L!~dY`A+X12uwc-qjzW~1am_{^FM^UA2tM*nzP*({?c(Ug7$~9%a$*&g5CT233m$O;pJaPhQEpc8TIFF??h!)X#^8`KAhLfb`9KkepmHCZAt|Mz!vB~Urkv{w7HO>5>smz^%z3UgVfH4tiFRjItn&cQ&l75F2n~yz6EI3A;i)^yOK1u4rce$(*^6#xSvXHpxd(R&^IJKMI<2ZY8;-QlikBt<y8FB^Qr@pg)jG)gM359BCtfK4u%Ss`Qo@6T(;=uX05Cdc!*%R#><61v`wF|lJ#AL^YTiQ^V+@?Ie3QNg;vhm#aGuNu4(bMV-z6;l?R>ad=ULq6mVyR}x&d!K;F3_G`W{MD1(AN>Fv@bns_ak6sgN3}Q}TXEXgK)F!eEs-JX?B!J_MYFM~t$x9oi_!7S_i!3iIu7#c957K@Tm=oajlL-cP`fj3~9r-?vDSzC5@XNv-oogcwB#p!(2RxNegKK&xUoA-~Z+q#>~-)r%)E_8oKYO~QCv`>DS27#010=5KkD14gd$I!{e<(lysc;0w1uz=pLCv@&K@YY?aR0$?3dcUwo|8lQ_zWJw)l0K9uzlN+2fNPSx13v%v+XHc}a#%K;xyMG?jHTgIz_owmyb1+D*C#8klW4+G_jA*YfY7jukiD)v802pa5DlUPR!^1mzbtN3wJI|V3j7qRb3k0NpcvFdbz(BZJJlWYD&prjr&xcw-?Rylfr<cn7guOp$NKdhK&BvPQt687(mc(#Pp!#`6<Eddrqj>Kmyd2(Jv6YDO9YQzcjKi#PYX4IqXbs_v-2^DZLWqhB1RN)M0q+htXtXyfzkt!h_%w;j?x2_cD(cxKBO&(yV;-XNW-kh^kFizuc~p5e)v`B<s}ysW6dOY{IO8rD_o$D+FMYSc6<M!@wCvTOCVgPZi=3T0c)T-8u84ZaL(+lBe3I_FAXSE1C7X(J3_WNAP=;KM{=b6I5rk9&mCCJ}Gk&~1QFgH$@DeN3p3u9afdQ&k^??wt2`ZmQae@A1lNBb|?9C{`lqlu)Kn@|pt4c2m9}9&V(U6D7C~^pofLDv-Or+=3`<><>8j!Ikoh-qK(6<^evQtt2rKmRqL7-3>{y<jGy58JEL_o^>vA;(YT#p!BB)(V&odVo34+;~wrcKH^#G%$voym_V1#<1}O*zCeuVo+uU=gR%suFq=wccYvS+jKg<pzUwux1@4*7;R`MCYSp%<u>CL$P&?JxZ`yI`oNt6?_lJ#cG+G^X>*ei*SL0D1`PLXvy|a3BP4hX(M;Ns1`kKY(ql1f!X3A;@rXB8~2FQ&Yet-J?28TMu!y9z;iu-`;x-nDopaX(RD_SdU-lv!`wF*M=aA1lFoyAX(dw9<Gxe(4U7p}oO&-h!oLta&6QFbulgG*#!E8j0`K!JBH2Gt&u75@Zvj$=v?Sa^$OFPF{n!nWdPKwxJ?OsNPKoq?65rTVEM*k6QB)Yk>!Sa6+}cp;%(?}e`L0CE1k8~45uj5~cEOHLmS_K4-aBDh#=&Mv8kHyO3YESZ1yKDa(7$Q8Fu#v$aN)Czw$j;Xab8a~)$yl~O8F<Bo$->^2sIG=jbBJuqK<*6geYmy@QQPio_Gbq3dofv2-7%^(E;3eaB7a+mXivbfA8lwnIY`}&mGA<$vj^?BO5YVhgrP@+iQrLFLH=r%q9CdDNs&K0>DUG)WUU)Q`0}<UlTd@DG&`z408#gmhV%MWMU+juaoo1K-uL=PwmL;Jn=z8Z<*#h0l6z#p|ij1%W)%K@h02up0QagXxV18Q7jjzBSYqU%+nAq`W|W)zyUEz8Df3jYKj?w9}uJ+z-&7#x=L|z(A_;02q)I<#P~@&vA_1*VY;q*BZu`i!cy($+DIQ3wE(7_C^p8J>(pj|LJms#Ns~)D+z5Trk;NiF^FC^^5SK_`Rn#JAsX2T6cFr9GubIiOCbts~<a_uZrtid9Tw4DNDOBNKEie}n8ey$vdr#g!MO)11L*O(P!8aPN>yH|aa-1^-gih-V3Ba+4rMQ!14iqJ6<_4(L@(un$m^xx^o8Q$B>?F98)U4#0OMIBa@^H@|tIJ4{C{Fp?D44NzGQLpuRYJBxazGovzMl&@$agn`hAlPyl2&1MGQy4wRuwvFz_qb5?NP1r3|f4RoWv?05guJta1xgX^=6KQ%1Wf&&#KN*8N%{ks5C6J8j{>bG9N#J%0t*P{*ep6nuX)76bT8Cp>Tp?T&0QW+aU}kI}e$Ms{Ikz{$Wn|7Mh60M`XiNOrXRT(rx5UQRGB@qfh6DF@yy8jsM)PO<#sS#D;OlA+@?r0m1VLk;lFzI5v6}Ip0e!MN5f-_;K`+=?IrC@{liM9~koZbvSC$)w-8oeBk&ZIN<GZ@u@QYmAXEMk==;N4G6_i`rH^XREX3q->S}^(%|hE*&xLqK#cBiE5c$t@Od4ys!1s~l5q*0pai9tr15bB>|@LXeITwb5T*$wL5`7n`~y7rxBwOx9Td~`mCiXZ_?(3SKr(l`iuuazX@@jHBve%khIh<-ztbM6(lm#iv-}sD{I=N6Xd>rVv!4a*QQ!P8_D=gwwlW&!j~^wvg<I0GsSZiNJ^60D4nkQTOY3_GpkT?6eT2AGl)HkKSsni`33yzjEzStea&M4V{q**y?C!w-HfG3v(EL+43x^y4Tb+Fc5**IX{w0zsfCOA2n|JPaiJ6-Esd!L8jJJ(PFT!8btf03V&6t+L6H9?~mPUd?jvFwSW3&Mq-Y8DPgz8iap|VCYDC*6Ck=1{lXoCCL!$aJ|QbY16mJOpIfAOp*o1^A=6_VSL-C=~KV0UQ~I7>NdCe(PqHs=V-ido12u`sV=0#&5^{194P?JKbY;>7+m0PK$&B{dMq?7bp)Du|PXmp2s_Rc1M3zE2V}xJ+_WbLjlpwGvj@p%iM3>H{1t_mRc2QBo;nKpzAc%Q~$5%TSY9KQEL3yUp(mm5m(67-dbOriLZ@18;yeWBpW6#3LxA5&%MwCeR%DS(r4c$-0Q^+bJ|uqcWJqffp;<{jD?|3l{N<%YAAF9d@GFSQ6MMEz;syZj{zD$Y3h<50_w{+N$R<Pb8SMpa=<Oe1Agee*B+$wmowxa;vD_(A$0T%YC~60pWb`RXeP<{}1uz#KptzZ3kM&OPG@Om`;;9MGOTT&22j=;jhk!Swe+=>0fi#XiBDWZ3Y;VyXg0-;D9&}^oo*2RjsaQp*rLqjJ_kZ4Y?VDN|Ac%Ph}yDs-MJJl!F+H5Iag5hH;VrQ#4a(oL^6tQ#vyMBRZ28bO@TZyu#zT$EDC0As_-~b9EVS6MQoXU~L`1iKOSOBrM@b7G?61ik3D(EmPSJag<f12g4=yHaFEF`Y{K_NHYzh=B?HyE9#A7w#aKMo)L{zpqM;fcrgk{Vog>Xq$BN2usNX2DJ#}wnwPVSL8Ya<_cLJEGK9fuJSHYe_Du>{|7lv?r6<^N5>uw}(BDxy28uYvhvn3RX@t8Hxnv4S;2auk??*&4&V)XzmCET)oZ{p^$ZJ=qdn&DugLSF2{<fvb^H0R|4-j4Du-BZh29cte1VnjNfMkpV2_w}Kf>8%}<{u~-HKcu_cmc9$aENt36(1FY3L0)Aa;~Ihz47I29T+4aHB;Q^R4!LsY*JI=v!vU_$fDSEHEo$Hkq%yKj6S^YPgCuDg|HE3qA=Iq#C!jVg!`oWRtC%&w=!QvWlI^4L?2sN7I(#Yr|`hzP~v_aKXDe=>=bbdf3{6sYtvAYgiKi*=j^Pm7>R}a-tI#^-%HmOV)H?UY+S{3um&v~;VO=g4>L<~?iKcHXWas;D24j0h53F!weIODS-(<xTVnD5<kw@BFc|j7JJ(Am^l`}Y`0{x!qkIA&(ELem!o#%?%yYAP!IPuhbul;Oxw?5z(3IE`UZBLb+O_+2^)}}c2F_zYTUH?n(|iBW0K~By7+ONP+oZDCvC)z|@s!&bt0X2@;(b-Z^9wdrM0WeRy+Xkh&m1~{>R_@GHBUL$2q`m|7UHI4dcK|L7e-=tZ%^nW!4gcd^anFk|27F-(PS%Wrs?{ab6*{hZpuNAnG5u28;$qbn{77I0QwCNc&Ul8GB+|BLm3b2Yg;I*Rsx;HRT+6zpq6m4-28q~{9|zuvUT!BzA!-kM*v-<eox;ae{gnoJujqs4iqZn-*20uZ%OEW)}K!^78K=}VZo4=5b@8FX!>L#0c-rY8N+Z*;rwMF=NC2;9mW@lh!Z!HwT+233<Q5_PkB?v5StSTy8UyMBlJ9ne8gs*V`Zbs)3LtKuJyyAD18ZlEPOiK<kJB+b&&3n;bS4`uLCqgQB+&{KzB^wKbJi?w&_}l9L878xnxr+O2sj%ddddRs(l%5cAtJvncIEnnExUn>Zk@geN)vHFSv?s$}gYrSgL3|TOonB+dzEqmnFJF3!X`?Z~Ug(Hf$`*94tz(%9az%eQ5G40IEwuC|X%N%uVOD2K`wKduk19<E3VsP`AJCJP4^G6OYLLHNtjvaR4neGyugqFufzxZ#oQjrBk{M#X;lH+%ItVCM99!U~PNDnr%l>Iog49@j`Yxca(>b_OUXceLLu!eyXL9bUcF12nP{?YT8RCwi99bR~Ce1QeH>zs?cCFpj3Mcorq=x<flnYNsuA*-w)kbitWYLyCzC31%YRsevhug@|^Omh@;gSqgH^?3wG9?Zba1fz3QcKN3sEioehg(knx_k(Faf5Z7uc5y1TZ-^&_eMe>0uEuM=f8c0`4em<x<f=Cm#Y17`_}A($J&qm2gPMj8JS$wG!(Cy7!fTw@~uAFp}vzK`WR!0-tAPtTamx4TB}*kJ~_6Az2SDXu1AdzUmsPNN@%1>wH6I(i-6lVbRo(y<c+qgpc=IvJdyiT`3-R%|haJ-qkvvMw34C^-dtH`nYx#0M#6`4a5O?_i`hr^D>`cMnVmg>b$=tTXD$xnTV3D?Aq@$25aI)7-nAP*ND7TiTN(``14^j{GuOy2nwqGe^;mrvg^+7#)wmM)c-t33{o|Sjg+|Ve9^t%%M91%AztY|B?|O+i_YqPw-4rp|NM=4Dv?Go7Xe<q;=%lanQty^5uR7=1ohl8AdjUA#Njy4B>J3-j|Zk>>Qz7g?u}5*PnWR=*j3|X?V*8-)N6vY%LekHwlinq%VfnF`y>8fo9;!-1=ZjSs5Fh#wmOpWQ+So&Q`eW#CoaL35v#HxtKK!jaCHQPaG@;rm=t%WhkdV12JU4Gunpj9=rDyQ*JY{vHr0j3A(q>H2`sV2sg<BpAK67YL}fFcv+}pe#`0zA6QJomFw;jKmuyrSu`929vHgbJh|rQQ6HtmBOdkF!MAGI(6GHD`G&0JarZJ$J+BJymJV;4RZpts4fxDPg~>A@GwG+G?2JQ)yx59;Te#pId;~!+gyL!em<G==5z+!)hJ|T~!quV6BaYnXZ2Tr+<bHC@w}x%|2XJLq?o{3)`zk-u=l0{dbaoO?P%?IA;XGBan7jD|C74KsKNt^4>o#II8Bz`}q*<py(L?=>-vGHv5A{FQ0fP`5C<VK37Yt83!+%G;TOHsIz=t7xb%!qg(1o0}Xg5Q`4t&OHoWp>iwI@90H2EX_Li+>|dElank)vm&&Zr8jR)SHQ6;=o@avc=HP{NJb9tz2*?fv&RFaDvrksZMEYB0fD`bkm(ZaNOUoc8$)N&gIQLb(iCOR?ES%&NwtDERw5m@~iaY8Y|Q70lw;pJnwD)-SYC41TGMaLZPo=m%YR=zyckBN0<}ePa$gvUvR64(wRnUE2WB5wdj7eGs}*cpW`%55nl;*rP-(HG<XXJsA2_5zYkvq0UTrkr2{l5rHU{yx$VkjYL51P;(*jCbE93YDEvRje`etke+QBPBB9KQ7j9KF+G<RE;)DktCJ^0`X%kk!IVgw>)}d+0(4NpCuj@DFOZYc1n@P{fIqi&^3#3hD=-l4yWUmMH*4F@riUr4N0f+};YzTC_E=wKb-^_Q#=A8Jqz3jYKl((E#?(V2f@;ghTwv2X!fPz_A`0(sL=RSYn#K=veR6Cgu??2kAN=7~@NWbVSxUWb=UY|`q`@LAvY!8m5>H#P#kZwePt(#zaR}JeKH3{(lg|xifTtyx+zkno`hta?O6A7uh63Iht&I|xDa}A<O2!{Z@oc^3MIQ<~vMT{*<e1OvvT$nh8SnEPwx@t_`Z$filMeHE6d&m#x9^}PNI#WF7tzc{`gCfi_E$Y4x}jincUJVU7l2qc%$-XX*DzWaQU)tbO7w7FuZ~0AM9D%UkNA4kE|fI-be?;IAC_*woVzg5`AopH8z=(7#jN4&TJhz4Bdteo%#k6`9@5Ua*n*&rhAn>NnY%Pa!(~0`JMsifPk7x@-ac(fOg~KVS^WO{;d2gWQ5(*yF<6TlW-(8rAXB^F-|6O&ooW)l71ANx^?PM?tya|4$*SPWmyDfPszP?JU_4H8hLWON1cpvo8$i^@`K%-VDQ@u4EW3x{p7SZf1vH0#HUQz(I0e?vHDio2)*dx!nn8^*Iylu1o7~slOi=R?Y!@RdHJJA?F*CSt5)sQ?M@vEzy^!eYJyd_me}J%4_u!8lD2Zmg0D`#_`yRT*?-JSh(nwUAV}rtQUL8*xvstD5p2@Yxk9lcOGg%WV%|^nCkSby(F<$~lDvS;SK%1mn{uS;Q6#?FFZHgnYJpRIkGP2YBl(jpmzd#Z8s<la{&BG3Ummx9AU@@g1Rv)gdBB~E-fc9Z;dx7=YPf9wuzD%R6oU)=>aHV98L;Qt01!<u5Q|giDl#A6$FPJS`_U6@7eJ9bCIvh8d?HnlN_?S06uIHodi_An<d5e~?!Po{e5ybl8GmSDXlE3QNvF8)OEOi6kz2{w+8^z70+9IG{97umU&*E>A-%|RKw-mG1&kZ<)_`+*5L?e?u77$qvuajB&rcY*+mRTRcmrGiDK~aX|f?>xgL+lby?#~{t9H+IxSObQX+CEg4bV6-LYgwoRBeNKfY#tTeKAk*m4WU`IE(UQF%D}6GI%&+JS*<$(87%^pVGCQlh|n=7@q&@i^nd&W9saO8>?NKCM4|8T;{r2G)Sc(~cyOXe7ioL|5%c}8-()`KUCeE=bWC+UtMUqu2_<*-KV@f6IKJzZOACD=5*xe73^rZMgCd<aTk?&QeFt%D+JPBo{+;XtPnmsEqc>P*D%s~<9ILQqJ&eO8QkYk#h^gwu2L=>~Jfs;mwz2C&4)P&dTh;XJ2GIWN5sYwGk`=7(pf+(_RBbST32h5lA+2=P2g9OQ+HrK4eCS!Mrbq1x|6X-Zw7b?@)>93~jAdKnPx`uv^ZWgPwOJzg+eBSg3TP|!Mo^|<q<NbkSfQ(Ge3xj|%1Y@RmALxwR<;NMw0QOO0$RlGZ;f}^b+uWJJ&%^2`si(P1lma;YN2DRU4CdVST9t&HA*d|uS1$^sWFYs_O65v;fbN!O9UavfTIr>YYMx0?6j&Yf7@J&L9~kxFduKS%YvS?aim7n{x70x?Cu|*-uuSq-t6+cM!$(I1d?`Yk`L{$Uu=2&gQ|kU0T-&RA6>^oWJgiJ$&Hiw5@kH}8>B&!w|zd(Gq`e>>M<`0=v{%Oo%izAYKR-%>d-FH@+Shm7A(SNZX8LNZQdgVd9L6LQ8y>zcI3KSyo7-bk2d3ZsfoK@w7%Y%5hk$Sc^c|s7wH2EO9~fi_|tELCAALWrc4EXn$UNmpOQ5^ur$PI%XUks?Ex=3JJ6D=#jKOjjj<XZdc6X`7~_qHSeXsvu@69d3oi;eFvxk$bgXI9=A=Mb%YuUe7o~61np6yNRB*5P6^0{!HFd~;E$EHzphBZ>C?lA;@$QZ9V^l#97mg*<Lsrt0L%2=tn}k8^1|%P9VtxX>Fs+AP0thxLvX!PH(-Mu=i`Gu#b^hFwG#RfBFlp706D~Hm_zR2QKe{ad&oA#&xo=@fqw$N_Ly&#izu>6XY)t|a8;^nAApHKmm6akPrI70z&%<X@+(2~8<E3B|8raVv1qh}5>|O12E4ioD@I@~JU~)i+^j;d~J7tR?3~F~tl?ipKJ9x}-W3Xu_4c^DXHS3;r_V(Dg-p}lfV)*Pj!rZgvY8dJ1aACiR<qcuGmG&O$^6{!h!j%@~`{4VtfGKGdOQj`sFuFLt|Ms=owo+$F+M&?#4z5Vv)FRg`cEl%d>rY@}XeF$G-+bhh5Sq~VsYHTm$*Xe2u-U&JL`(1tqda3fsNh<KY>&`JDYsYJncTSK4ewhpt?kH3+vc+MHV{x_JQGshHUS=MK38;?-8*=|(Kr_1F0iRp8_W<&d3C$Xu8vA>h0g66v4<I^co;5RJ_m}YCXdO<X(l^0--xkisAxtG{JsXRdWol};K_2qnAa+-RDK48ihlUFVm8ZYuC1DrR9c7CW^u~-Ki`*I-7TEKTU?=-)r5xZ1x^R_Ld1s5C~XQNsv;uCka(zNcqSYX`T_i>NxE@B))iKzxMyfMAgvr3rX~_1Kz@J=c&iOhfoIBP7DXEdO~*?A;Ht8ta~HkY46sFj(aotTj*RAl2Z`kCn)ZW@a?1);s#-I#k}O|Wcs=)Y_O>-?AW2Sz(HSB(_vJ70oqjYQ;m!iDQ0&k6MzIv;St0K*IYl^+J8)1DTD(yz)PH}w$!<UlleB4e`^x>@4khomGkvZegW2H^rGJdydrfdbAZaHl76fMBVhO>;C!Q~+5SsZSGVXG;So%k&lsE(!+p$-P)jCcs;mSN^#uCiR33miyCyqeBSc(P-%_<^HE*KQYm8sfhpCYTgH5F=0$^)YSl2j}a3uR`|^i%i0rI-B07QeG_4SH@W6UtvhCQNW@cU?4jUds=R)GEJC5Iqu<NF(&a)XWy$&&-}_JyFvaTHa1_Q0B-E-h7-|V&l~wrPr79L9o^Yap8QcJ_H+OPmPC8N4EXwZ6TzPXPTrHk4R1l3Lf{*9#c`|1ifK{zL^@wT4r&sLZJ64j5X;bZ&T8c#?8TFF#*ws@jYpgQmF_dY2nDl5ExHN*fZ|Ym9^+y|D61G|4M`Hb)e6;&1OB9kljU01!}5x=LyfJ&=Gc=me9_ch@xeOWP-;kWRl67z5PnS<N<l~wzj`tH{drr`pRSSpyj5(ztU%zl1o;gDmvL1p}Aml@dA+&qdp5S4YIyX+|mG9Y}l2vX<fqSywu=O<L>^;HQ^avj7@ThV=*!rk;z@U1T;v(){h$|0ab?ymy*wQeV>BD7$Bg&{zSqHP+!9aeMWkzS&M<na&@1lQQwM>e514CCNzYDu<|eF<%zY^pdKUMy#FMkk3Dz?4-t0@q@}lZG<rf4qPl5N`2T}$%9*k!k1@QU=yRz4+vlu(-bQN}@W^qpsqxQ+G~76nHK3DatfmMPwo=qhTfm@>ejJm+qrT_AbPi{y!I%ksXiF7u8Nf}WuyfL`>M&yNA6fxzEVl~|q2>-W2hqVQh&!bi>ZwZx2Q&jAT2g2f7&YZ&nPmq;U=RE#GZM=()FuatbK>`F04%y~`%^1l<Ca7HliS&JL9E$JC>AacowoXkYUe!hEE;M|8Zh2Qj$elX*FH7AGeSRg+8yjPp3ZyKRf<UsK>+|b{YB#Eii97{mb*|hy4zIo<SQM>$tTDig{)OrbP$N~MRrcCE@{_&r`Yt|5Lxknr%sj%${<Iw*zB{4fW9iwjNQ{sVNfjqHUX81Pq#LK5x>@w6oZVQxwpEO(+L=zFPEgXHXclx&S7^7PaYt|sP<BF*$m@Ce0|I{W`7^~B_g#akA8{dabDEnA0sJxyqd``kxXIvM5k9EpWv-K9f;zd9ef*WZE65=)Hs10Xr_upg^NTC!y|r?P`CJm%|-$W0km&uNBE3$XMl`JqE4qSrW<_Xl*#uR7f(p$a~9MaIyGg95KNWWaFpmuige83FwBqex1F;$Y(yuYFM8q)V+H|jBfur(C$v67*+R-(@d(t@AR%Mnf$0N13vIO+5L%4oc#rzHWP&n){6316H55&1k~qiLdgy#k59TLIm@FSt4K!>loAvWT)rJRMC6~P|+EH4kCOE*lqyNd|MZ=h6WuS2kuZhXKgm1ys_LxI&ls(C$hgf3>h8m$PYRP33Gr%z$3OVyJY*OBUeZR|U!<ah?b|B8NK_gpbsqwwO(3QAm>;NJjmA@!iQ*HJs8pF0#nS`_ur#=gs<^xAxbSz%0A@bwvoT6P=zF`G>m=|oc9oa~5=yYag;OK*cfOl8oJz&JEy~nFK3?17J@47XIs12`9Nb3Y{rlTo=rDd)En9iQIS+Z0^m4DX?prNfO_nR{WeC3ef@cXRe17zf=)F!?*Z-z@Dzn?^#oqEVn*5f+5Q*$Ew3q!~)LZm!=K(gmF4EY>;nh$96mO;$UNq`o8;hxMJVZ>cJU@4ZNMe~zLCw0z_>-7r!FDI+qHT&6Wch}J0`5HDE_b#y)BGUCXA%jN2RDucfB@D>WzkjYwk8rKE=;RoORD03Gs27{1TFLXBMFBiG5`Y$s#-NJF1zzh^cSt3ZbIgtI-=#soL?>KC5y+p2wGbF{=7<Z~@gDshrn!hj!h>lmHJ*=evs>Qoi2fcU%i=}L#X~vTd@|2j{)?1cWyNIov~-+?YSyQyNiJsw#hmplW`~6P4cbg;i+7=KFLmdaCMyJ=#r$u*V+DYky^9{O#hG$1kU(f4C39pl5rwkQ82lhu4pIxAQ6zw_`{pT}m3$n_&$eL1qk`dY)9!AfuRqp$jPqJ)m7kGzSTnhN`1+OfP@Hf=@DU0|z{IU-HPhT4d|?5dL*cl92T{4^Ll|&$VNtixID>0;;!WjQ8_tzwV2kFHIy6>TrMAaH&enk|KF2DDFzp@#j!*h^v_ava9N=4QyIgJ$sHC2J0?`yZ;4SQSLAv9%B#jTiWwy$UpPOqa%&&tswzVPZ>bl_}e)0*g-1fyNEnPX}m>((81b}-9p?VMt8kDIMKnTm$;NUp9Fl;FlM9M^*{2OJCjPWyoVa221o4YO`h`dsI+CLYE_w!G`z_>89(j<iBL^u700)O$-Y~X88C0ugR<@WoPB#K&*J(ipX)*<5tm*8}fGcailcFK%pAC##M*uLV%sSL@rk5vaR@BsW)A;1S%n<vNX^Ix#pFzaoG6@8$xlSp=FW*z-T)CG9-zY4AYZp2^mZ<=cydyKv4k|E$0N$%dz-<QI-+N}AzMFShmKDVS7Xfl&mxJ`;19klABm=cSNikXtNlb9>ayv+i%oJiS&Wjgoz95o)#%OeIablUF46=t12qK|#I1OSw1U@JxE_|zg1eIZdr08x|(ljl=-?@|dDzpmxpZNo@gysRv7Mu2Y--nRoxbpgyu7;$Kp6aI8($SS?disTTO^l+>rE^CVi%$B^-O!Y3$c1iuWNMLVa82HPejekijRoI91I%ET^HYJf(ahqr-Vi)y9+N?O=Pc#De>@$_-F5n%?y~R|;)u3WyBvxsr)jMfoa=^UhY`zuv6^VgjOWWEAQD>fQnjt3~yNtKWCLka3kA-b6n=&@zc`P==>1>-LA{;J;@i-bv7@{XkL{)YZsg?KAT#1y-o_KhtkI#vJEg$h08lnoRuL3B)s_GxLd9Sxo-6WB)A#jn+Ea8{DtBmML#a=QOvVOVZ8CfTfH*mKH-}8f)_0QWefS~K^chP;Q&C`BZm$j-DqYLhpv5Aa8A+@fMe#H!^(cN-wQ7y0rY3xqrfaW<kJwXHGUji|P?ymdkUo+YLgApS|7D27hL{gBHpi2#UnpIel52<YL!SlIyq+AeVSMh+UKsT-3^vq6%Ht>10h`^$>1h@NLd8#N}4($4S&TPWuo9EfxOG}K89`2XHAUhPtnz($Aec2qa{Q<*R?W`!}4Q;8hu>!bEGd}3(pf=#$Nmh!|ky10-Qgjf*zG@}mDc4B+?74I|k4xWY{(5~P{8jIlsQmu*p<0~F#<rv#wMtd73>(wG*9mJGF%C)$uPs;o#f#PW|2GrZK&~%FTp-ll+g}3$=H>pxQ3aOzc1W6DwMxQcG%SFbzV-7`@sX?*dgM3Op8<HmW*@TOy7KmbV#z{8A&RFz=OlJkp=yRVLB4$lDw~H{`zT=h_Fc01E!IA|mvbQ>$pRdZ9}RBDM!tmpXk8+tQUnVOR$XusqM7oUAzzM-wb6^S%ArK3Dewj(Xlf{#Xi$-ws1yjT60zfF{}Zxwj+rCr9?nX%e+EvP)IhFacr4$>njggsijx?9Dk?IJunJoDCQa86--WHZm#`XQ9B6O7CcWhk!?e~R4<LR|YlP(+UcJx<5iX}MzprfjjK-+Ib2^~RN^xT*k7M#@hKYl$8LKUbp8{fY0AoKP66p9oMX}YG?gUVC=)QJkiQZkB-mN!ysbEgkfM`5Bg$LdE{x?Be8Eq3fJ`ucks!a}|E7!srg8%8&aOcXEwcUIO3)^Rl8m*1ctA3OyA$wIR40`pr4I+SdDdf;AQh`=_-Gv%nI8iQ@ZZg~$g0T(kGF>=IvZUsE(wj?aM?X?Ycd$;MqY{q0y17iyOdNkf@lv|fVi?14cv}Ep;v7j240l*T#UT>}+|<ZrG^gQos^XV%uLPD7lyPFItWOv3q!;$529t!}{jLC0cK6Z70fkyZr`Qp*NF$xmiWY)i!EUosmLH|zd_-WVW=49^RmP-(7=K%;CQk70{CBQF@YDN?pN~Fzt%_K69dWg&m;FQ!NJuMp+dDqPy%7W{Tm6#h_jHouiHb_m;1pu;qX6logsY{5Wn26WArVYpiZdkMzXP^UJ>XZBR9Nv~lUo9yt}Yz)dIGH~RRL7Q&_hDU&l6O!J_7tVp+FCEs<Rvh9~e_-{|h@PZ`T$CH_;I0Ihe)`hMqs};t{e&*CK*d<!q1ehy1w}O4j2p2jvd(dQMCq3IQAWgm4%W3tC*UigW`R$xf|4NgAnPr@w)2>u}xH`i*Ydb#Fw_j%@*B5O?c|uJy72NEfwxZag-r&E=U=Moz0-6Th6hzr)_ifEuEDyNG|M)p@G(94)V`-w1|vzx3kpiI1I$mCwd}JIaPxYBYaG$~A(3bu<)*!k>adE{rPa3R^b~L`X1tLJiDsyvcO7zm!V_u@x%<Ut#Se!{~*imXkR<x=rBIHdA9EXOJ+Aw&~!5zf&*HAdMS@J_mark=ut9b{+tEc|oWGT7;At!%pnE0oe;-7xchJjl&9aD)3I1TDqn9YbQ)fIPz-@G|5}A0`JQN4n;t7W;^wVgcZ;A2OSgcQ+2eF3HE#jfVc4Ub<|D`h}|`jj)vM@C^40pTxn9Mt@cv}Zpqw4kRp!Aq&MQQ3@K`pA@6b3@be*~SHE738B4NkTvx|nUNp*8j*==;lwu4~&swCv42Xs|e$^lfx+S_#Pv#U|Of)6BIvdAUU%L;6e5$GiOTj>xd{Y7PoSEc7{HXRmTK*?HITj$5li2$NKU~ebwq2R$^0UJe!T(i`CzkQ5E^XKfZ*1;8)q*D@-Ma(NT@seW8f`H}F?Wc|6J&u9bdm)GB%#wC);Fn$^g&tq$A=Q!wTUrhd_x8ivFU-w6KCyWmTnd0MV<-`X*d(vLQu&?!vF+7Yy(fkKe&i(>mMT5TV1$4ezRb#ER|tRbt6F?sS1F-Hi%Wq?+2fXFWW>PTxYt%F?t#Tl#&jOy0#|xb0@V0Ol23gfNmhqQF*H~+$H>48U-c4wP_@xMZO?xYpNRKOgp0H<`CE-JUD|`0+dBqGF|M=aM>-`g;@l0CxNYODDXy3?1@l*X?zi!V^BO41{TcD;B;{;3Gx~aXuo=C(0_T#b<jod!ue9NO~JYcj3`Lh9VYT(hS=XB%3^+N0ZvMjbr=;yFunlZs*c9%{Ob0MRWBfWl~q-`3W|l5gvfPx*pX2we9ZKULra)D934~KU2g(8zno1VLm=|Eb+MR0v9qy{F2uF_E#cQNZoTB6sTp)u#L+9YNQkn?Sj`-wM8X*E1)yh*UaQjj8a4Eaj6(OcU<UJwLVptZ!Df}#i4m>pp`>vgk%0S)!(7OPco|TH>*QfP0gBqoWJS1Nrk$z;6)uG?&EikLCB!NN-v0S8Ct7&i?L+W=pi&YPlM-ySMA?~PJg5@5EpaZZD^%$8z0%oNKFs{EUUH6ftWfB*lPBMDJCMswKX${AJpF{9_5k)o*=_+e6B}d{2VJay>e4vn?@(bdMFkc0XGDjM5Au^p_Oh1k(E@zH^;YO9p%%82a<ni)lP67N^moB#18*vy3#lpBp?l~QjP6*7Te9CB3rkyrpGH?AXEhQcz+6p27<{gh1<$XP%~^@sAbg9;ZqSVakN(mD$u?SGCJ8tK@D?Jh;c!q!&T4YAqFQZR+Z&F`GQMkhV-z|qsjF`rB-Knan8kra#68nP)(Y2iw$nw4_1F>FbrXgugFJY*-ny@mMzLCFV9`T&y)yK0Ip|j!25wm{r@g)k*O;RJgTeb8e8iq`&fpXkxQKh+*fwt389V+Tqqcqe!wE9ZIj}QyuchLk93H{8v3h5aSC>C(oItr<5hgMysM59SAi8G}q%oB<qB6x+VEr!>Ly6-MQc(0yt>VP&>OSuePNS||aY@UP<$rLHNtP_}-29Z3K78hISwybbdQK??;Ad@p2S1mf6n?}g!1tm)LWeCwY<`FhO>rI_tf3d*Pa9x=aJnVUL>kr-0=2p)1x^y3X|{y&9~O63EMfGjT+o*g_PW>n9M=2|beLhQpmaOjgnm_X#^FB^uG@7!C^k$^RVUrm9S-b0#^gsCGGabepO7d0sRkmi32Oh?hA$+-zr@3Z>5V#)x}p;fvj`;j%;9my-g2O>KAc{|)Aj2HKV655>atX_Mjy`xBLwrk?m>CtO;G}iECjGUn{Kz0#t~vRdy6Wl<XA>J{Dr*b;)5!uPa_MD)Ir!&YiklJ^008t+b$9zDR_*L*+qi|8?$SGpbPT}@xo7wOLtyb2VfmBXiiWb#a3P%?p)eHS;csqt`>q7y&FHVajG;0^)`=FOr%YsO5qNfYR%3%jb~+!{rK5J-0}-NyTN?72oK7VA0{#0?TUvK(Y!PBW2$TUF4@_&kNErMyxJqBk+zwHxS152EFl*C2Mvsa@f~R=ivt~K!t9W}3-n6Gsl<r^^^Jw3^w6;JEZKS4PbJppn0+ktd5Q*Kd^}Y@bPOZ8OH$<Y6POe1KW9=`z43<>mKOIVbCDcjm7JgmHlZBp;zbcp3h7n=nm-7)KuKnfgpi$4sgwl+1QZG(ET>R!Y)<Y8dP=gw0#$9QRA#fK#PG0NQ1v&f!{eT$OZ~`C-Gdg3R+47Y#Z6%{Pq$Y;lq+m%5-J7r3BC1~l*eBsY)wido~d1j>-|}4aYyRonV#~tWEm)dm|tpJpQ4sI^4cMpeJu|-PeWIUEHz!ugV(Pj@_U~|v^EgBz}YdVE*>UOY9areMe>Uh$TT}+we1s~f`ju{;%LzILtdbf4?YLn_pp|;zFta89Y!u^pQB7$N1BgR-*`bcfMd-FJisnA{tMxlioSTk?O%T3_69IujiAx~l0>Uez@g|?;$vt%w_unrlacpAj2uR+Vchy3Ll<!o6w5R27)oyp{CVt05mX0}gmy{_u^#dw3HPmzHgxQsb#@CrRIf|aYnSvGL8q;b{{G3DSN7XafH-%>tVP(9c7zx<@$m#<gTyRUYziU$U_D%Z^{>Ef>)DWnLOBmJCL{qGbwWHg01?Du3=~v_|Cm6ncL1ysAPO8qKZXsGV8YmTk%4X0-$2mVn4$LcXga~rsU+vvS9FlZ7)uwgy%J!HkVA_>U^i?IhQSdKLIfKAGT3sMhTQ3*hY-HGpmU^*cl=*?!1kFo1Zh)`!p1NV<Ukj1FW0t9R68JIQqy^^lbvvPqZY#pdW-Zku)}4Lksdw_as9srpWNg8BL{W0W0V9`Q!wYPJj#i3+8x)&q1+;YKxqqBAK6Evn*Y&)CRP5W0IW!=5#eJhwos_D!DT06!@A)ujdgnQs#Zoub#&ZH1uR7u!cO(VbXH<7;NZ`V0(Tt>2>>sI=VODi%@)1|WOV<_Jsi)dk`;7m8b)0`!DMWc+39Y0u~cm&w-OD`|ETjnJWBVlp2M3?aelbbN}7&Icz4hJKayOmq#o;SmKV=K8PF76w}tjuW4Y-5^A54p93kYcP6n@el>m6`4Oa<t6JmPHk`w{fCaadK$YA`c&H5_+eox})f;i8Y)Ow4E?T)MM-Oew{vdYyY?r`7b0;6xqglFrC@W#b+Q_Sj!%yie81Z)UF-3Q2}E*eoVyP_>*RopXvVMz6tA64cIk)h}I<?Kdg`V<N^-hDIlD{kN;Seh%N&ElGBi{he33&w|ulqzb(wg3Sc*f|``Zz)@RjqY1X&0jRwv%oj<e6GU9X9It%m2H63rFNiJf3m4}wx9L^$8joD-!Qb6#z#ZS=(#KrWVk1%?l4E)6(8gQ*vSeuo%TDYY0C!R!Oc)D2vQ<1TYh1FYw9jmE%NG6+YDmEN)g6g+#Zv$oK<}&S<hQ4rV?l5dU%4R;vQg_Uqt)uN_U1Zo`rX*8B>Wml?o_g`89&pKjYaBj$L;dQmskvBpu6D1%iB{YL@@!?G5E(!*(uE7{Aj#RsYoCHYMU0FfR1ehjHN<XTmoC2p9ui`<8XLS)LD(^5eBvhEn2%C)~MA%2_e?4@w4}>PH~}pt_Scvqm;}E$D<r*JDWsL}4#8xRz{DkK({LBPyU1DS%l*0;pneJ#~aWF(mlAL*dx)RT!Fk@hczAs^7<iYh>6x$UaIndLcIO9P8cYgc7lzQBre_*5tAMcN*xfC&VSF&>AI?Q!)^y29uar55HtG9ee`S5W~`Goaq>af!K6MHK<9-_!>mRh-gfkyu0wWlqc+?Irtz+i*<6yam!~w%_;sO((_~oHPaql39qE$n~mHuF4uaDp}w#rTWt(=I2$0=a#kMX&IVbMxF&yCN?+W<KL6ET<(Cp#B!tM|d?pS&03}PQ-c-JaN|09-_4}6=9cTjo|E4D&Kg}+bT|M~$$c4M2Zh32vhIK@TBIaQae&3{EJWu;6M0(9M|8poxxwr?upn5qW?V}qx!YIxebOt88`yeMoG?(#9vINxv{x_E&{_KVP!|iiCT$$^L0koKwv<OvzHBwIXpq1dlt_@M?^y{Bk|CPxc%-)`>`6n`n#$TzwqJt`FXJMU3$bCRDOsLVc4x)Z!=d-}EJld&cZk~#bSwPDU$ZW7fPq@S?=w?DW2=j2Ah$s$g;N((8Akg;^B*N+&$A??=C3S_Y%{&y|U;KOoNGvSlm{qPsWD~P%Mg~@BX)1%ew=LvUGoYP%Yb$q0DTW==U4QL{*v4F8zY>Q`A4~~p=UFo^U0O;e0s{)E)eob=6>7zFVM7+~404#E!lDNdt;(@ewkkYLDkEkM8kOJc)CAB=1FbP}Fe&h4rLe@B*FHxgVtN?a;~V<W9PauHpYtm2E`K)18=zX$^jon&!OA=nhII_n<W0E7WM5{0+AYeD!O0)EPa)pU^@zN0c3Z~B@_(8lm8!rLedHEas4=tN7}~L!x2%zJgfEI)8N!^QYj}LS44DjoKVtgyuT;On2ctryX!P8fY&DlW8oyKl*oCNn9VmqId%Ts%t`QTP$4PRp=zWtWRXfn*aj*!$sJuXkk)ird6hsfPw3=|D4|C-#$}{4-gNYVh>NRD0N;NMr2Eo=2quY*d@g++^;8EzU*zp40fngJJ*BD)`Zi7EHV8H6av0ZH>%@=<`NNGx|L?v{Ji*!%M$*9Vr7fz7eFkn!^Nk4MTb?QOCYc;q0dP2+gb(zRGK{w8Jr@%mCQcJUw=9m6J+@sNJqDE(+8?x0}9rvwXf&D?}sNSE1A<K7ZL5k=PCJEFxwax2N0yGJrnJCB_yND9C&(VD@?v*hMT)#yj>WJCaegvNg5E5$-H`~g%AYxY~Op-@NSj?thRh}W&O9uV3>iTM?U^*%RRVohjwZ0-m;9wiyc;G?afcL}wd2}p3ILA(W16rZ-eWFw%X*bLu6o>L==s`tneqqFuzZL(tdau!d_A4W36q3@Hoh2efg(w?I^4tlXZ1)nH8Fz~dodE^_9C$XpH@<r>N~a4Cn^XGaRdOn3@zM=bbR9j0kuFH6`XQ=PvT*9rD|b0`X4M02j-3Xj^;nXaLObu2#_!PihAHM9o5lPX%bbaOXYWRxLL8KF1=L-#CY&oGreEmDw^6$Rw+wOP8AKR1FTg?YN;TYCx>m;pLxw0@Nf^=F+j#3j0EeZ>7Cs3d|FZIv(2yJpri?(GSI^519%(L0jYXRFV{8ca?-ACiKQBqyWfssEs9=0NIgw9Oiej4>6-g3!>=58pVi6v80=2kx<2J!+BE`{GAl8N}0Zdlr@fN38o<ai4MS){FEL0{GbflvIez8KB(ZGTKU>o2kx!ZQsnNc9*W>UCQ_@7AsuUnMLMI|&8LtJA+2r~hgu&yHg7O7kv4boxv0(M!vr?fjoXj;W|6;TLs2g&3)m+-Jd?&r2w-CV;c_&TC53vpJYvntE*LN7S1D13VQ*06@;1MG3;6jz^-yDMaK1Dg@e_R5$(L96fjLku@NxBY;KbWS3udxaRiw-d8E6?#Api*-nWT6V6+5KHtGPrKA4908yx3y$Z+h8s=qCux1Y1x7u4m{ETObp#|Yxt+ZfNC;Pn<#PuVg&`HdjG}9E2uOQTA?Xj-G<C5kHxVs(kb3qz42H?%k4`_t*eeoPM$0n^2CmS!v5L9x%NbS%Bxi7)h5IHQK7FCGTlBQ?UosJo0-8!-m2$!~?Eu9m<AjtNphqdl(^yk)l~zU26v|-}t~zmej;Avl&YGkXvK0^Sr!)sD%K(f(8_U-)2G@pn;!}~yYWkk=0D~MW1{cgb&t#Z^(pL*y;a@7$g@->XFKL7{yEw{z`NtR&)y+kY(7tV7N;!m&KT)Hhz^i#?e+GDHJG;G!a`w~U2sez!EUvd508SwA=L@qteWtlGqxffC<Dr)wDg%@;g4)5uR=}EZwFX1UoiiRXV(I_rNV?cPX6yo<ZU@iLn2_6$n-B5ZS@EjiqF(W8M7B-_F8*7CIBEZ&xJ_xCE7ywwCfucgiu2&E*DdOLw9G_!t^SGJMG@C`lVE4VSwoLcjOI5Ay)QgB>$hl|f}zRpqAf^$Id=-j9;B9zlzhZI&E>hEx=&%J)ls9#?^e&ezl(2@giR0r509b2aySpZw-Di9Ph!n+L|<C`_iqxyj#nlFvdjSKcd1Z@C?0d}Dl`RSnAH)yB3)r^d%vPRFD@hIehQx5pYDb+?I*VQKKLQ4sU-*oHAOtL47fDJ6V}xxMk`dy3O4|3Ah3F!U>q_`)~2=y$~s&K+HC#+y#yttb~26F0Oe@<0yKCQn%Skb3@sTA7G5?)(vETmqtYqazaJ>;v=<)h^CaT8Fp&l~RMXbpub4W7^5Y{7iJk?w>Z%6T_^Y^tHD4RWJPADAOi_P|MmU?EVkatIK_F|Na@Mj>abn~F*}+p;i#)_Z(BJG-j1n2N=;Qk86woq~ZUhO++8h>tMAP>lOQdCSW6VljtN0bToY*^0)w;&XWU2<-&8Tr8y4V4*#K-skkn6RcXtix{UBYi~C1?Cn!(!Bk_G$!JqM6hA><NMpufaf>cojAbWdJkuZR%(4PS%`{YS?Hz)+}qvhZ{hTNhD+C<Xu#<8nb)cq+$h?hF6e!8`(S<i>Sv^%%oyq3Ymxmc3syZ)4J)pBxvvuu!u|2PEaFst{Z9hRL|FIs<k|BWE843H8<)nL&Sd@c^z@;Fjn>27Wm#IP_e*ie9zffoan|(Edxn=srd={K9X_5aAlBrcwU3QtGcr4Px@2DJh=L)9g37lj^GBw?B@|NKwrnid<Z&>BS|d*Q;romMwCX&nM6X5#9K*&zS9g}Y-aJ47w&%T+iaFs8LDt9LUxY1?7_|Z(Fra4z$vqrF_)luz5-oPwCse7NJWdNOcnE~t;8Q|X;@7k9urH8<8T7!yG8KA=e6YBH-TNBa13D!YNr#k2{z<>r;{ueq*giDsXhZRo#aAboxpXwdP$Lv)@_Um=2_SXiHbBjEDIS1<o=mGSjUibW@tNQWU(&jdoVDQg@W@9L#kS~{~_RJ1E`Lx1|ycH%x*P>E9Y9Fl~dBdVGzYAvu>WIS)wux>;wWjr+^$f0IN7{JVy)I#lo@+0I;nYM7%!nOKSL0>kGm&?9+k5f%okpgeVhhU%69CDI>gPh^77}|NsB~@B*~~yaA{I+0kf(_U*5$u67*K>3J!RHC?C7zs4Af&pVLqYU~T|)>VwBK+~GfcUNbMQ~OqT<o9-z`|*0rmiu`}j^wv<FKce&HngkwS*3^Ot@j9hx{c``d*04By*5*B8spobDicTbDf}DP0kc;SAeLsAYiD81v{(B&Rji6zJ9uF|v<BokJNt(%Tlc87+g?_0+ZMCbl|YTx)TKB=lwn!{1-bETHKeh^$axOCx5L=DLC^cDwk_R>I@e5Bf7@zfW_`5NpF()>K+vpgvrSV;nF?HCBXVLJOh5<>D=VS`g@}uY35bvb(PFf0H`3;>Z9^KlhbRxler0V2=|=~G@DDo((&fD}y1e|Xdz|IimZ5dF`8&GKOtW;`4%D9Jw2b#&Kl=|*qbiTJ+Ch7Non4Dzpzgcv)}{FvIeRH?-m$@gQ(sD#cD(fqf$)I<0fBf32?*!-<Y1ZD#)U+}!GXbr#zt;%d_V~ZfrSGIF-{~oeTA@vmE5<j6=l$9D@cch++eu@Hy&8jq_HSSGT=}jO;R2h7%A-}!i0fq)mA-l;zQ)&laYzuY!5w~H$&<N7>uFra=Tv7c~f}t=9%`ZB0_w}`KK`#Ma;E5XXc1k*W24Ys?*)tj&~!4;=JQHa?H6=HgX<^BJ?eaUc`=@ofd!p8B-W)_vPrG!`^X@;vC2SO(Eap=imp2(mXcjVYo>U2?h)pFeDBe&c#BZm@t82f>H<W5k<d^oFEZtnkE57F#(bk6F3aGkbglhTpV?|z;t2YaY;>w1(S;CQjx)c^#xv%<dSiL33EXbL4zZiaGZMc{ibaDS)l|J5fLj`6p2I%aM~Jq$JbpQpI;%yME6x+zW*ixrA-6XngpPSh~$Y(@O_Z7>ac2~Utd?p&(R>q?qb%CZ5_vbl%coMJ6<mFdWBuzU5&*pi-lkF(*ErspGUL#klWRbB*%MwQ=Iba`9}Qm3fop|z=)2G){iQK7;9U|(S4}@)%EXl>~s!MKK}1=<R0fE$8jFDi_Vd;X9kKHm(e>wh?$x0iIbh1g?ED}O|#-6x!UAZWx~0;09IT?k)teVZO+c!DbDg$7d^yuaoS!>1Yta4a}U;B_B0A*RiWoOPqUMQY|CI3){lN(Tg{YNC%40NM32wYZYg`S28=?jViHv24WnpQsb*CrG)%%I(o|Ekfl85#B2_~3@sZeeLrtlfM~A1ijMH%&JQB+COIN`svg~#J{lDJ#wYI*-#@n3hZ_Hm+YgL*uluw}iXp%Dz!M7TdzIq#2q59EySX8hN5AksxZvE~U3-zwnp6yR^SDjn0wdSi$|Gh11_1dpr<_?a1eKXznPm#yiw%q^n_1<!Tv7xPnG`bd$q{_o$9px#JYs$8@Tm2@l`qawn?c3rA#57w=%bIiC?(SRelj|nOywB7<Rkg2^Ir7Ywx-V{#<JG8YOTLbC+q?B}bNiY4^<wAxT9YGC!vPYiE-ZQL74gAtRc~J+Tk<U#eW^Y~cC|;mi`#cvcW3z3u(`MEcPlZkibuQOkiY96B$vAyZahHJH|dr82cql)R$XD4S6b$*+i%-=cl}p?IA81XC2K@=C3BGGv?*TKkT`s8gOt(aMm^NS^<gDBo`g8e-8538Usvy1Op;{xruWAX<H16`x_3cgWs*odE)fk$N*?RlxeC9I4M?V8W^5u=eZ6`wZrH>{WEEst$r4OPBw;4ZgdZSjB26wN5||Nb$dD?Kl%Sj>2Fd^|EDHcY0djCmaLFi%Bt(J&8i@qL1yah10KObLAj~we<OB~y-~$Vdg9Qt4h&&L1126#021d$2OQH}vGB`St1;W%Z82}<>U<G0UT1X8^S{6(u!zv_T0s_KejG;sU2M{1Yg+v5oKmfaVJ4VjA@<R~i>G)j7WxXnQza!M#+ezb<-huUU$y)91zIJ<lk3ICUIor0Ct+!vt{I82+_v)`!`V@a>el~7vRkv`}?cK;`TX(Cw8+zDtZCv+Lzia#IMh|1`{=Ljp>Ep>6-aSh!gL+C<0}+x^M#G&KYe)@nVK7txfPx0rT?cU%`H=YlGaz)7y{qKa?u@-_8VI!Gl|&?&kCOe~TMg3a(_3yBXZqjP)vU<->Q@!Fe&ut^op0lu%5V+!^GkJ4Od4pj`AsY4E7!$?Lx#$e6AM;SpVWy8`=>-ud)y%i;s`}vrn@UIzHN&hTIOUrViBpAfwlUt)m6P4<JR<A=gzN-S~ts`5~R^H#pm7SZLzLuzR&St0o6Vdmc%QWI)}lAAQtI;w-I`f^YHW0!;pOaz_<#QQmjPRYPRBlUISqO6cCMy#L;jx7!ZnLQ0oVQ9%rf&LBxBFC+&f|rmI_hDfH*qOC0?}sXXyzq?+RcUe?Y$0CFLIqo0Tdjq-u-&D&|tbxH!JN7IP(&C{O0Ng8^{4qD1$tDaN5(o%Jl`pyXDzom2FVcY=xgJl}0oclgUPz(v0AB6SP%cb_IrSD|>n@DAq7eY$z;Rvm!7f00Q?$ACl`WzLw-wCls7eKw}=w@qB)^D<}AFQEg;+ZnA+6sLV`w@os{nBofd3A*C;19muWN!9xP0yPoWS&ua*hevU2>Psv6{uqDP4vy(ce~Eo`Gyulw>(u!o49S{D?&A^g{1hU=!mNmPRXsplW)_Nl7+F8A)mJQH!)NK*_98mW)$lcTS9szo_sL8B$ox&8&Pw962_Fz6MgdxMbaB#dVsb!=55jk6q>^hB!fo$`F4vlZ$sp;cwY6Fr&qnKp|Vdj-bu)y{i)nnsxE!u*oUm6ZaGJe?3Z84t==g&r_oHK(@Nx}(wdlJckkc~@AvJf-QsYS2<obuI=uhtG1?06sn=#1XZ^jcx;CuL@At;`_i+*c!*XW<#a6=W{Qf<(SA=$@^l%g1U9u%i86$l~y4E!u{vwV$H7l3DS|QC~qHZM^47b8yNW-c9k8cRj0fakF0WP<nc<--hJK&SD7vM@fpvil*8xVmL$(2mm%ZkzfguvM*mV+m+pnNejvy#Q{YVo&9I-anq(CG=7NkAIEX~U}a)q?-W5OR0G3l!iD*BUUW-uH@zoSmkFT#}OHn)r@V#Xz49nqJYdOWwR3i24FGQ3b@a5lV<ku_ZbcpP;XzBZ68mQ3{9#Tu=s|YazKZNhH)U`kihX(uW9h&a9Q}cLT~A9kHX&awc8+;SArti%b|@h$LWdo0T__lU0<v)?W8wpRxbQuos(T7nGe}5P)@d#h;lxjE$$-7bc<kMsU-V3?wp^-QN8g*}Y)L{Ns~liRg)ALxYD_vFP{Y^NU>)24+XtXhgsbeb7L#jY%tLJ*5a(qZH~{pn(|0Pp{Z7z>Tfwy(53bz-dXv_=*^p7882Mzut0Z>CGi}6^x(p_JW=-_WeFip3R>7m&DL51GfYI1UMO%jet#PP_FX1dFfV>)vfc>&R3~G3t4T><>10{8!nVOLyZko<8qxW+y4>nVU>a&s;0_~dI&`?wsscdIqAnevLmj`2AJ&{#i~?>hxOk&oPuexj$%B^HXJ=QcU$P7y!QgD0#DAnJhw-O>{Lgx>fhU20D#Ur`5o>@dim>&wxdB3q5$a@=03c0nnAFSy91^G>}kNiCP(gaacDkQxI34|h5li}t~|QP9<*p2ouH{>bYvg1$%HUt%H2ZBMr{g+M``DikjmC*IKd||h#3QBE*sWG79Ro`22zQkjGQcrh5K6QR4eLqRLm55Mr5z7{e5~lsJK6ZE#Au|Kw)y2q~R8Wz=rO%qk<=G3>ZQVI4=c|yK+HNBASp5)%uf}fMvY3TBqfaEcbD=Aw`*WCPRTzm3n|ni@9>ShBL|Zny4Ey{yUrofR7x3R}lP#+<1S3kLRn2dSZSzI&0e7A=CaU#UaHtbZ1-k;*G|}RqpZVjZs|Sdn_hBzD}V({5-_T7pHm|ol2E!Imj0lbtBV+tfGk<v?pu+ysBr-Y+1uSL^`uGe&znK8zuIQmNnJ@Y6T+nmhR6SXjX}~C|r|R(Ym!ALfLfZ^qqMlj4n{Opu)wLMU1ldQz5XjGRV-XSpO;J5P_$lZkuJIic?Vwq)C!d-RA9F0X!n%??r-&u&64C>-qyVx+4e<iN6rsb%N8ZcIPWxj1)<yqlz^#c7bT$n7a3WXeet=e8~z<;**=WE`w`hEKsjSxQBVL&kB1|ANE)Q1sf}CG{3e8=tKX%w%FHqzn*-j%&}!%jJH*UbBydp6qqIYND|qTnk~%kI4_E>$xn5LA_Ywzo3SYQklTTY%K!<AeJmia5P}ElN}XZYQ7!)awsC_;PaJ{)n=<GdD155s(2103!LhdcVqBhJzD$mjOaw5Z;r(hnwKloa{?RRsyBiX203slQ90=gW^38l%4R_w2-9x~qKKd5zng{MOe-_zn){i~=e|ju~^!xj_;7VQHd^)<}Vx{9Cdc}357r<0$zT7eLHgFCIEjq>VBj4Y(I7TR|Vr@6wDAuJqP+zhbuM08UgftFUx!izTd;&kS?B1Eo&Yo28`Q&>Nh7K#1ZO6%Th?%*sun*NzkcTi}5mc5-4M5ZSEv#~v765=OD51rZI8#g_5l?b`%azak%_9~Sfr`?1Cu^4Vc*&ri7nvW87+nWt7obFUJW|0P4*0|Y2v9Jh@I<0@5lp%>$>z9;J8!r>BTx`F!Nu*&u<Xnt+lV9T1Apa4_N+g~K}22G6wLs=zYYV8>svHxsj{%>o3R=~O(u0&H}j<|&}W>AcK(LBlFcArrzzK%FM_6mc}m!szT}A;u)i_)d*P_WFX093Yb_Bb+1gRnfftzKuxxrrS0I9<8YK_Q;ElCk<m=MF5Q=GOH^r>;Z+;wD%JgnZOpLJ*qChHXfP5r|-v?69g~rfS*Kuzkqxaj0`IaL2)80%o2VfnX1M$k6U$TGdCAHK&;xV^x!V}mIJ0WUra6*7>+kvC=U2SFuDo!Sj83+p6ZxB1uEb^@C!<_(YwnaRbto+Hb<H=|c0!R$gW|i|R!|fQt<p-Mx!5W3S<&*EB<A^RWLqQJ?o!`ydbx@$0Z1KDEnVHxgR`D(q8U;ta!OiY%x8eae5O^HB@59ZT%1H2X#vQAxz4BCFg=pOmW*924NXFusirN$NujQr2{F%P;=I{qFn#-H#>^w3ay{uQlLNL%aEK|`UqS7%eqxrjP1v*X_tZDumYgyAlhRKm={z$9_uPllRLh~P0Mo@It{Cm@vB_xUT&2qLesQg)rz|l8C^NHuRZwhwxp)6aBzR23F<eAC-MUA^(M<k<^O$y=~aM<FWjb53p6B+_?byy<Tu90!1u2Jg$7O3r57HB}Ac7I@~C<%WRFC^Mkvppl0NrcbnrAdcCqoZo1<{vJ$o{pH&TmCHi5kX&`nU^6(lRXG#1hf4((6~R(^p8ZT^R~;g2^9xyrboOxaM68ih+y>$?@@qODBbXskK4$h5KG?zGC=~jGM8BXp>f0cyEF)rzHC2%jc2&q3IanQey3pLRE6QwCACEGAl1K1Qf%YXaz1{Y_nq5`t@<h5gS?=Igo(ZXx~)CE#oOJ{IL&rAd@&d14c1slBQSe*CDa5&y0B<Lud)vjRRC2AQbTy_DuP-mJ2i-*b);}meeuh=DU-&qNxAMvEO-VH{=XlBY7kdq<H1umIhX9Ir=hVlY$1hk-lWe@6T*)guLFaNk364vDd1Z7j^GyX6}w+Fc;f>V39&@xE-yJ&B@Ty)P`Avdw!fxcy*QIh!)89E6-$Af&j>VJ{vIurgC9XnqA@T*>t@YM4n?Vlx49bmUJZEQi?vOfG3X5WSsJM)nYKx%C6cj6<T*&;e*N|v3XP`SzuHQ_0M|YF8y2F|c^sw#kuX#PFo;(APnot~0zDZ)3e)HZhyi|1svU~eOzj}zv(T8X@dPl3Y$=)v*$nm%z@b?SA=kg#xy1irUm(~*GGVxOK<^lO#d<#ty;^yrXRFy!Imsc2yvIZwWRH9olJr}OmZVS9`cM#7X09oU9QCAW%^&g9)N<@S9GE_<-X)5ccT77r^}Xz<cjEe;@ls+~7Q#mnzdC@thCfA=(7%(yKkX?WPNfjxg!*@NKf?e#{H;?lS$|MK1e433^$hU#vS!SHomnyAVa0fSb2c0Ms_LvvgI7{s6mas$XA;~wAOE%6by_DMF`V_PXlA_e1a{|Qmq}CVCN`y~--Ixpn^LVK=G8Abfn>-Zct9BG2B*fP;%bB-1tlTWZ{Er!oS+?OXNpqxOa9P*Hx<jr3PS<3nsD0;{z25S>PKux?ozR3WS>T2WCKp0hsbr<!n9#<-C=Vw|H?nhZM4JZZy;<Hfe8PF0JFR*d@&awT4%5#GT=jt(4(>x&6w|5fN#oF-MC%u?<dsC(f@u+W>z#$qHwpmCp&<BV+AtlEE;CrnZf-esvsTLDJJqwu<O15+0{DnLc>y1;KUyHOsQ~1Ms%y}g<2Vey+!_7dkGP=tLtVwzVmF>CJ=y3F8W9Xi~B(6!45A6j2<-NST_#XC_MK;Jyn7gMdB!QK!~~xbva|<`!~HrRzVyZFua)cv#r7asIn3T1X3fhv-DH$WPyg{X<sIsf4&{}_Zd&YPQqmiA)Gx5@NNo0Ixz^@W(xdPNWd7A<rwX;Y)u&INVHZv)Pg*igA09^wXRm%^JdAu=V<lKXsZJ;v=qy0g%uqL%$=7aLxJm}aF-0>0loll?y(*bz}zTS0AU{wI0i^?8D!S6J2xV+sDKB8%Y{?Rs%SlA{hUS79UHWx2)J-IZTjmh>ESPOxFj|-I<9-vFt~o$O>rS8+xm5OiaR=}O_*9dF;eHo8cfV|>RSVxH6MN}_KIG=APOB!&GK?0{9ja5@N%p<O<=wb6;s(*diFSOUt6nv2I08S$4*drJmz5Rw*QhHHAA?WC;O^e&@-Fg%lMGuvXWm0WUjT(xlL<MG5(Ws6+8iG!2E#U`kN^T`-ek>dH9gY{;0xWTzXME!l9$9p0dNJ{G*kVu#qQN(#{|5w3x;#wn!^Li7)WVzw-n1WAi~>*OOiM$3D}QA1xI%@N*!Bj9b5;GtPM{zcRycjV-KQ4yiv^`gK7$8p(n*wt8OU5ETt=@|L#;A6PS62pHHmB+;8(n1zBvf+5}~BcaH(T1tftbsq^2GC&1DE5Tw4nnnMO{(QzU$E0T$o-<IhR0B_}judkrIg3V%-eiO3YDF)i!>2tNnSxR69RkCCPTq?MkqDG}A;&#rDgDq2=vQT8LzTTDrtr|GY?5mp!6oqW&BWD<R+YoI(6pq%3DOb;5?s2pERR2v;&e&xfH<R1!kc^AR(HS3aYLnA?M3vY9MWgR@FWwjA9Q?-S*<dJMhVPC<7m&r&pbsyIq9hnLqWr6;6qydGsX^S;qJ(HgxZP=#_i^9ztC;G;kk3Silzs{yd7l@^f^Iy(!s@r$kRd}UJ#X<eZYSCy;BkEr*PtPK3pP$H+>klh~76?c=Q=G$={5${4C)Ueg56xukQdl=EwXd>Od@i>O%34v_FcP2Ej{=poS8%w)PXb5b?fVx4uQ>kZ)EfKHO_MNb2r4PirA!0-N80y%3(|4^nT3$<Os0K4QJl6dDrcRE3)V_h$ak|55&M4se*}Ay>X?112Q4y5R!xF=bNf4xB>*@hP7}?;k?|7TVhrzi!TwUV+njjwQ;87sRc<-v=tHZ!2(EE>9ffUb)T=>a|`%XUcUCl1`i}x-P~D@d%-BL10~{VzL>w|J|rjG4atyQ0+~y>oDdSt%h$16U}~p9X!Oe(76i$u%@O_A<$v*fQrFIAH*LgA<&&FBI|cD6)DgW)0wfQu?=6`=lk_U`e0BgNQ8l<I|7F|s-paTuu~p4NQB)$(b0(G=h{6AG$#QoMjGLZ&!LvKQ-Huf+H62OZ#gfpMyL1H8xXjmC&@!w!3QqBuGe6V-uXWBvDS;c$D8TbsyXZOOMN)fT{ApQ7phVLZ8iDofY^~dRK+D&pD*tcs7h5qziIBBR0SKW`57WYFzCD^c&X31E>^%}FtvvP$&}#%)vT|JLYV@r<fq=8CP|P&Fwb4<O{Vb;V6+g&E_e^U<n*S)@f6wro8WzdjAtfv<Ci7EvW-v*21PAn&)MW6i`_0ah1!IVm$o$G2dV;$xS}IW{!esO!&$kO7stUOngC6M<`NBpM<zrD5Y$8NOfl1OBtYt(^ujo1@+Y|ZY7NjOzA9=u1_{1_Fh~PC`&WK4`>^w$PqAA~%9^DTY3(=z@>%EZfdbXS41F`O*`2!3w$T_^c5>vF&8xXhb&bX211}jA<z#X&<A?M}J!4^Ns3rWS@AnJUiG)vt9@Y2Z0vgzyn)Xb6DDE~rTzn0TLq|v~%cM(7&>4@arR+V<z?G)q+z))z%gQ^x%UQhp;GgUJRDEXI{s&_cuqA_`UwmQo>vnzHpJGS!aa63pf*j5Yp~NcZRg;$d4*xpueUlzX^eH2dQ55!(47k%^3XbpUDek&aqcMAQcu>BVt5zS{!0hO}nP4t6o^SzsNOh#pO$iZGBRje5Mv{o*paQp+L-L;$ux139!CX(~nF(|ZFDPcTNUCOPC^9B6NvtT3cDhUK7!=(b;TxA2-lLt98ziN>Q1Yacv9Tr|h!VSFvwS`SAE=*Hnz+R1Fdy~-fFci8s2P~reNjW6DP8(EY=Xf2*gdZu+=rRe-#~i4cnNYe_=T`sz`cXYD`!=CBF!e&BV4?9tce<KB!EVc@uc(-8u+*speD2Dj^__Xz__)ca_m6sa3qdIsNLT}oLMRH;FXX(dpDj>_#2?1402lZ)zJM6w~8=6-<uwCP{Tz=zd*o)rJOFcpEv?uY_QQb>@!~}>}sGZ=eg~rd`vC-BP{8HPH^?6a4e(z*RK@BWxsu{#rs)v+oDVz&S{Wn0>L~&qTSJOgO_Nz?6cuve|T6;{h4>Se`*li7Lu%#=T)S&1e}K65?p*A*q%A{aD=Y}j6><Ym1RC&(iq-S0a!?=o~{tl({mA9(OamJl;hH=dih;H%$B*d>mO+MPA>PAgoa|fr8dD(7enra9h!BFr@~9zL@4^^n7cFZ3m^nnh>0Yw8(%*kQbngkq~;8mzbllF=tT4!8F)9jMPeUTEF0V$DED6y?{~SzNWQ}g2}2+ke`LS#RltuKjmOzbDt<0R#v!GsKHF~*SjZUbWPoLE(5)D*m9ZMPD7fdUCQDKzN+*cma=YjMw$mre=vd7aSOll0ZA*sjtO$u&3g|^EE}^DPIQ|1T1;ctgY*6^8cZ(pv!|2&~qr&49r=DKCpcz6{uz({Z>@Yx{wQ;)>u(iA6+V?7gByL0}RL2sur(7+S){q(us$qaF2Pu`@MJ%6OaNoK&gWHMM^Mm`v0*TAuoU(-E5d`}s!o9s|p|qhV=#Qn{FaaiqAd3+!Z9NSZ&4~=X)g}qO)QX1sh~U;UW^yreuozn`tw`mfBau<JlURrtNud;BLQYlq+i<8RzQm+_@+ORrNLh<-&&)U$F4D)u+!O$3oHUYpNoINAcOw;*yLdOmk%^T1){3X2n}&)u`9J4if@p;(MFFU}<?X`qy<z&Eqw?{2LTxh6Uiq}0GUEUu1F(_+;t@j}qDJ$&&w^(z542a8X2loK4g-Lg-Td1S<C!}#HzmGg+JmC42VYL8yMr%ep15lX8R#HyEV_k3{25xTw#94J4_DajRLK0r=Mh|j(kQ?AdJTsEnlJUr&3%oI(VkxSn57q*(@VjDt*6(y5vBNh(b#wC^xZj7VZBC#?moVDXyHzEmls^UVY?|s38yxPz%a(NhAxqlyh`4H$k?lTA=?tG%9)quh!HB3cGfkWYC67d(ClAW@;W+*wYU&wanPE3c@+Q(K*1mYN28OKSGZTLv2RhPB&u+WPr4)J6ygDq2Ca(4MaCA5BgQlRiV75w;NolYdJLC#QITyV!q~1ByX#MKcvjTmFPRUNr&GM5fiiN3YD=-vrRI;WAqo5oe0GNOr)>W31sbvAMHV8T@{k0gU`%<BnN*+)L5HCI=8G}QK@-Szno>}AQMYXTQ<v49yjV^lpB{uokAVG8nv1px&qmL4pd=<4KxBPxnV3U#X>qLt0#Uea_hs|AD?eIVr89odCb5KBdlPD|t(03D3-zA4pNM1tw_-0aiS#Jai!lmgkyiWHDw$03V<n~Qo7uoXqU{A10|)Hp_D&Wnu&pKW{iVhX)pEC)9@>q|Hpz2MSlNS>w}C{%(VSKo>&)fiUq8EghMgjN4T~`%Emn>qF>Y1%KMtSg;mNhYLN2uO)s7;)$m6zrz=>%L@hJ=%1%?iFMgJ{#V&o%~aa4)Lg&9DLnLcdd=__3wbw01_9cGl|`YYtxUU**I<MJJ|9`#4{GKe$pPnMy4Qps|r6$T)_<aCOBRIKi_LU>sr(iZIrq#a|cPHn?Tq8w4H@$`S24znJkprTSPZpBTj5zibP`N$rjR@{<o4emCIfp0v$sRNeIj2k6#maboAVLH%trwhK5tmZj>!$yU_J55eHln*UWHbL0(VS1-@VN(hC-K{k1yZaBH91{0Xps$8tuXfzPS%E`3gM0~{CUSrTq~*nEO^NI@h$b8+eI-Q)31#E3ku6Tnhb=pAfy-H#Ji#5`2!Wt6qArGZtJ4_NnM$BU#6-L*0kCP)ha9DZ1gbZm`q&EgH-7)EqSEsJU8IsSrbRPorT$Z+UqBj@swsjLt6ll`MtXt+Iqnb&4-(dOKDk38cvCW(ua-yjyggtZ4pG&^0}MhF@TYJTThFsK`k0jR{qRbvweI*KC<X2_gAo0SFuop&GmD^MtEZ9M)VU!3bME@TR4287`V}8TZcw?dgp&akPENdXSu)`A>9tPh?;fkhSDZ?(?eV|@RQe*s^~WeB4|4qh6oB(5=RZZSH6@r(aEc$sML{uUG{^L3@gC7#N%5xr&_)TTX8y3gb~v>wdPulPKzDidqd*>}i3gfUP9hxHfT?m4NruW>rN4(#YlgKG7L2A*c3Os)pCuZ!v}k`stx)5p!NzHd_C%6I)hgU|SN&k}vbt{;gaMkm{``?JI(Hw<x!)42@0T?U8P6Bc7i5ucOmVZ9z0^79J*D~d{%Cpa(8YR1uk-#>o?uS%SNKEo_?7x!I(N+>4HH2<xNj@%?Q1yk7JO;Z;H@MCazJg#;6~>14;Si489bPGlo*E8GA1Zwvn`A;%K-|(56XruG<pzg-HbQ#40V<mc$(kTcbr)LadI(*N&Hu0vXD&<MXOnVRWW*gVaFZc1-!y7G!2mK(TZ2{;^NI2XVb^afC3x_#wr1A0LOMR@tP^q)5_{7ILB3leM0(|bd5_Ns2Bw*jZ)0H<H0(pW7kg}LEQ%E*HZn7n+fT0N5&ytr1JWsX;5ip&*y<;{+(K`Yc!n8qDY%~9<E{M83FCGic}EBwr2>ENBf5Ii+`tquM2Z^d|VDQsy)sGmEuiy`?u7jbVMgs0r8GiZb#7(C=c8mvQ0>E9!DH^=JlvZZXwKgB*yv#XmEX?Ti5#`!AjV~WW|{RlCX3=i%V{$Y%gagOY>v=+FS_pT6?s-3Rz<kmndc+ZX}PecGH2AgD30f1a=Y8PP(VIXYVFXZ}Nd^<{R8S`VZEzUN(=)C_TnEtk8;>ePd%3C8iymqN!;hi~eono-b^dCkC+{5V$%@e?wpi;WU`OQzQL7b_Mvp@S<`=GUZ5&y<wmxFT_>T1?rQrpDi#s0@71UCW7#U%t8LR^>SEs#*l}#i;!Fa)rhZ~7cR6ioNoC!z^~6#MW3miSE>1f!XO}mKx+Qn&2_E!w?+NW&_C!q=%a8GhDI8IVILdfK}|Pn*mriXx?k;gmT@moib4K$WE!-DIy&OBBtSMzk-DoHBBb~;==3GOVp1o31}AzpE5Koj$aDgs{J2&D8P;<~I}b~X;Isaod4^4Vm>6R#5HGf#bqzT&Qk&n+5`NizY}=u>I&69dd0{~4#JNE2s_@KV9EEmd-`*sHMFVz4W%-BQm%6h1t_ta1jjxFqbvgEB&GsV5Sqrr>;ePBJdnMpKDwjJC-q@eZR?~xEOPqw<=k2)~UZN_t;ovTcXaIHk`;hdqzzi(?^D%ZIQHXpr3}ggLV^-&&t|8+Bl{V_(Xc0Ui1_%#&CwUSM5N`F_ZT4L$ouWvGsga~s0dz|jUocVwGa_y!AG$yTGVFoLWRm?ioNkmh8M{MUQbu$AK_7D04Nn^VHWfKDDLA@~vv3Xys~%~GhHFz#hO#2Zhx@{vh|mgbWnOg2Q}NmwQ3s|WxF!BQL&>BVx2RdK{i#GN9|$512J;(XfD}{;UE7O?l@QZBcT!RShf$1R@QsIu@H+(>{+n~cxB$v?_SYRZwkjS@h?GU~u;&$-4Qv!sVc6VHMyA66Rr}N!(M9b8-wk)YxxNoi=^+B}Bh(ORlA4NEf7b=04$?sP#Lf=ebBbqnSO#XB9e(=5cY%!+aG%~`K0yCGsAaQWuY>YAYqz&94xYCOXR4+SRoiM-6)ld#$`KX=<6!WDuz)3l{&KDzm7~a33Q>z{v{}E^-G3C~Z-eq&NI=#glN%*^H-A;`B<t0UVUQOZA{sknUTxqgNUk7`3{R`3kbKN#;N@nYzbcs*N@>k<=(f|WMO>I}|Lv+pu9HBizO)&jDggH&7OclRTxhi2R5lXwgcqn{vu!KMebEM%m8Mmc4@tkp5D_7Os(NAFrOH3jL=J%#BoiPRO1+8e85k6CCytzMN^t7-&u~<P8f|pV|2>}r>!Ly~?v3ec10t^9K@LG6H;HeDs>@m1M%Cd-AZ;55s)@d_N2-5fsI)n&&Ic~+l1xl(EmdnoiJK&P*iov?*y5UO*?R3)f@MVUOd@PPbm=BI49|uqHcqgw!=?=1%3Ikv1^RdJnNkHRGE`+P)(Szr`ID;gzjh&VWIT`>#Q2z`>Rjft5JXZqOO|iOw+~V6Sg7ez#&U53Cj>|Y9+tyfPSRw(4qO3Ghg)?{hT)KZYdC0h(Lidp{w$E%bVr}|x&Bn9db+>5BhA_1x^UGtY^IiR_VvS;ax8*}yoh7P6h-+A8|iPb1haszO7rD8OV7|7IJ*M@T6+e~v-JR2*{VH{Yyv4e&d8Y|A$Tg`t9a3kY7NhkLz&tED;Ih+`XUwzG5n4qdU9YhgpVwqhIhsGI1t%{+O^6!U7ED%MPIJYUNCyjf1#u7$T&>$4`ytrp8}YoyAQ+hIlEZVJNV_3cc2t&QjHpkeKh7H^h_N|?U9hi6*5D{XosUtwRt07i#OnGAwEs2hg6xYe{%!pr(BR$x+}US8ei}0!*2HS@MOsqOnfsyW;(q0g{$|8=nMy;x`G5=)LvpqF@*u0FDe!%U>1qc4zPv{jFm93%J~cK-IuY0&l8R4!FoDShSW;_{CIIcEjXE!bj3+}WDm0654##~*n2%jCrLosVhty9#Oru7+Lc<U_S(3Z>a|b=E{3~1(ri?&qHhQhn-?881N3#mf*Z04IaI*U4)(@!Mh15MJ@GAyO9ZMGm0{YT@`dcXR~V@wRF<_0z(PA6>EOdL#D>t;A)V`tkk1I`jCf3i^f)7$_RR=3GM<Q`kJl|1#FET_&&K_rM9~dwn#C)n7GoYFr=qjLXi^zJsx+QzHhdXk;R)$R^_w>n3d)+E2973HEM~ol4d4C)a;sd9|F1Jo!#ofm>6zkq*&2GMd`Ak;N3*BluX{{+Z)u$Ahah)=UEm#}-rWSnaIy$o6K~;(!Zsdhd4qkIH%LoFSEm=88U3Xq94w1V_Jw{(O0W_f`hpIS4n=C6>h1o#o&JY~P0>ZLky69^qCB%iuv_DlDyCX&8~H2b#!cb4Uv?w4w|b#dSb&na7;WB#zTs;aU@v~lDGdcbV<SSUvs_+qg;QD`7xKF#61<L2sg@hqkMFR?qy_=V4zPZ5F5#0Q=7kq3`Ys$spn-cKtA0x#;yVi0s1T!v3_mhIKQsvgmc6h2xzlPED(O)uqz&+Sysw~<q?P90HtkP+bybiBL*PnbbPu!*vBY75LRiS6XtZP)xh-@40H+~~mN<_EdaGJZI|Hdd#i~9SB}y`tfU3yJf@>lfB~q&rH`=R<e4->v_MJzSThh1n&`RFg113-b|1P5)mMa{#o8G~)^Fmg}x*5G7*ZAw5#J8|{*Y^bdq5gT-yFe`9#ezGYzx89M=$5$}WVc!kC%+=847z^hQE?d#_qZIBDOgXsc`#1FiXSW=N<!7zYLnQ_Rh?{O-)yQXch~Ok31ww0i=~Sw*&TY)3}NPD&j!@NJM<t`Q`E=su$>fC;j(P8(@=YBGoC-dg~=>aU7CSa!W#Brn#TbP;?g+AHfC#hAIquZ*0O&$!zu$dKeZTN7E4go5x{5ElCimu>;cxj!lmi)UahbRidW+fW7O4X?^q>Q`w_`wx>6`bZ-}a;X@O%kQ01ml1FL=Z{5q{`iRxzzlf9H%?Fw_%XDeb;9r}QF1gF>awc!qdOv<)PuOk;;R2E+hNUU|{$~2g|sz1;(U~QZcEb2;4K&!}#DH1>&ik^5(Bc;)b@!8V_q8Y`n6zGPW+H}XrUht!T4&l=y{yN3-lxLn#FodMReC2H88GBc<k1#Y?Xxff$+WdhEFi-`DP$jJ^2*1FqLPxU;ce9xgfsuYFfFQuE>IH)C%4QaMDSTKUFwe^<z!2H7ud!HHAir?Z@Q?WdREa#}gIUZ<TDEfCxmXGgm|6{x)G8$#Xa_U9C0y)6+0J%`Yh9qdi~icg3=+)C8vUly@=|niuHDT-7xr}RFM@j6!=jP@+SpkSp6jU0DarIfN`Byx|8)`kk#7I%79b^lWL_f_R#}r;jWP_x`9&6a5V9b9g#N1SgOj!arFb&Gt8&}n<Qb%F5m;$PmYqLl*)2s&u;*)pe$C3TQF{ZR!*&AHl-gn_U`kC`bgYjZPB(DXm{T{U9_pl7rDwQCeH8et*J*0{-&>3)O@yf`lt{{*(N~N{!JI0zjh{17GlYC^Xnqb$=@xRTZlq^wri$9S*or5F7UXW1rp?tZc;(_fMXm%o4@v2ly&}_Vd|!D48?@#Eb?-KQn^}2^{YeeOZ>7jb3G!&-w8_iPgc4sS>zH*>Aw%3yizD^}^;_bq@AK5Aurbrr{=%JTMcU6YIduz5c{B4j0lhzVbI$2}CT$&|d;v*;$R#sF7tgVqY)0_fL)#2yY=~t)eT@*4wCL6+!HBpi8D+_VAQcq4&XQePiJ2E+O7r)Q{9s1TxjfS&3wI>>&P3~s((A9Nf8II0o|2_!b+dknbv6W|&4d9ke|f1MZQiCUep;do2XpIjE0B+vDV-@_jU``2oPXDwFjh0@!mOMeX|!ju)m~d?O!c=}SHb9#r8%DY=M$kyW$!^&75Hu9uD5ZA6HB}@=hXaShbp`t_Z_TyX1t#1Xu)H0>XWhWb{+FFzpGC3lj;Si)$kpcx4e1ud3iQ1zor+oWbhOz<Ttyi8rH8Yt&v@Yj0{}E0IEvm2ip-V%IEr@5bHG?yvq~9L0x(H^b5=Ew?|H(m-Cx8uxi0SEdgU3a|o|gB%&v5D^Cql6ZpW7?@jK9n04=fG)!Cwltvg`SqN!DAcFmMshZJ)*&ZMXn`L(iYiE<g`SGyVo2qWz0b*~|FrauFbPdv6OC?-dX8nEj9b8YikTgq{x#D$yG1vu#uDM4MFl5lL70M5t(MXkOD52nBc=w2Zm3=DdT}q$(#!C1|0a>L!HInfFv(e*y>xu+bq?jd9nA2|JmENz)A(}Vd%>9*vz9#X6Lo&bom20%Vnx<JGZy~YhZ_cY*^2a_)4I97+aK{Sd4JMGmwadfOc5|cM2v3=@{ZH_8e$N7k!>wCXG?7_ijp;H#O7)wf-;L$|Gg+nY%4StjrnhCu@Qo`Oc&?%*jsjrKhWrwT4C?#4M!GZO1~6O4;22bw9QTnp-wWcL>iP>4W4pn?fR|8<T&RASIah_JWKi=bXwJDKa`!XR?Np_8)#&=v{kPelZ4;4Lopaj9Y*DPe()<APZ)$W87(}^eVWBYzE4MS72kw?4(Y)f}XLzOSVx(HC0PXB3*rx2kmxbtt0H@GZ^)ZydFG5n-BDd-e!(KaCq=6v(Z$&(c_6ZKitpV~_!@J5dd2mgDMMfAx7$}P8&H!TQ4I;fF3005czlXU7*ubcwBNq2jH&K?;h*)Zh@T{TGWwM-?=_|qxmO-#dQ1kg9@xykD4s=ec838B^4G@zFo-N2;v_Am?MxeM1)d-*oBAv+Gf_d-O2A;MfshFuj!Ft?9a_7YdSRs8C&vyl#4{;Hb0;QZSfw-4e3SB?Bb7D`heYURibV?Wsw9otC&YP|=c6E+yJVF*ArudMDrG3%K>M!?6M7wvmSYv^Fv;+-N^_lpMUMee3dnBSanE$#*9evi0m{KbUuc8x2OeBFw;EIM)g^Sati+-EZ_=7&1&XE$36If6~7h;KTfxfNttPGeyU8#U=*uOPtrq`8|O!`z`$Pb6rmTLB%==n1RsaPqRM5i8N_tyPPh%)8Bs`7Y|lF8yZ4mV(~z?MNbPichQW+BE56~xi!3lce5gBr6g8p4%)9)x+`8LO!ka?ULRNA(AIuLf=EVO*`8R*bd`na3}#40)a`hC|$}3O!F*Q4XX&?P1<*#yRq0g>7{Ef9+}ELzy;AS-OqS5!Oxq^76OpE1kkL^^J3XJv|MNpz!O1&A$CQb5HvDy+@zmn-5_Niy-45=MysN<4(bDU}Xhg6;2dtVMOasRZ-I`mgu~q!<uPBKKg_^dk_h`J-;YeTq{=5pK-+8@!xa7#T;Cv3mGu#29|jv8GCFVFNzYmOF%NPWw)e1d9MxBl7K;MX@Ea05~z0QOmG6n4bi_xByq(C7d5LfIPO>n^FuL|9tq8F%Mj|)v455Xw)mInSmhQfd1!(0y3Y*L(w55v0i!8IfGd=&XfB#hm*V$&Et3vY!?#9WCUmgPjstX7HhIoPbF{fEVmMU0zQ2w3qE=zLOI)6^NU3YTAML)9>s@IYGZ?5tN&C!4RJ0{vv|1DN_W+;j%L3OrLGOJ^xOy<x`4rlw=T<XQnMKT!Aa!MbU3^HwPOU0+S0}jWFDq2fSx)Op)M>LdT$Y(L8jAJd7{bB1=>Jmym4q&wav3I8<(!_h;y6`c(9-tGCvljIGXa!K!*6NQglG6M+g!?elo~G#!_A=r>-r1sj#F_YOo`5=j5a%4*9z0&RHzTi%bLq(ow=x0vjos;+S!wkss-$%gBaGUF>Ef3!iomk9L^1VQb6<`m^>g<v5&)&?bHOb-dC{VgfjKRlRU$RBe$P&1#<_5s2~<%K41V%vc_K1#?|V|;t?u$i@(DXANhC=RW&!zLz{wNpolxZ{t3>NU|bLy3thJ5#am=lj*9#a0rz}72$kuklnqiPrI72eWs0}YOzhwg+-|uXupsoPA$_9GE@S7OhS^jaU;aBt8A05E-YJEz!<DBEaTS#9j|71NcvR6Q@WeR7M}WGu`K1$9GXDB*)+vJBW5;k2_m+b$PI`gwRPNFK==0D|e5;T_+jg&yqL`sOdA)s7I*VR_4_vpB*0Ina&2l%&0ObC9yXCQ%uBL8Tx{)owT!woLO^`&l<p3Y6A#e5w^i_QR>WRt2KSa>}QB7+f5X%&t^n4hk*}h%O?nJD@r?sG{9J+^A{-07#6|V|I^g1j!-{NwRF7o9K!i*d189-q^;acA?-3sZUz8Pk#VGTl01Wqs9VaX@;c25vz@nw@1jt1(h%CYtkp3zAeYo7-Bw2p>Y^;d}X=<XvLd|w4*kvSE<L&nepyS$K*ya0I~7n?_0Kg|r}T#!raF^l`|J7q|(Pw)a6GXZd=I;?!yLA_w9%YdXeah|P{cEs(c)-yCDQaJrGeAuo2dsq&g8GGY@$5V(&g(Y3pBDzj!beF;C&Nb%<*8il(l4ZFXwO0?UoDsa99BhR}Agm<ck48j~G|`9@YO6(QU=o@jr-O<~Ia;{A$!JVM4ed+WC-F<R8-K@!Qr_w*^xQ^X(}%`U?a@`%gFnb8?&2><zzUHUZ@|oIXtg9{do~@JX(2@f9tp{@+8zfM7n8n%eoe^VoACtsmRAd5`w@Z7gpMN#0&1)6MkX}pill6l(CKym#4A?h<(4C+ei&LM8dzvl#;JfM+LOpgaM#O?<c7+_?UMZ$n(>Sq;)M)3>sk6o>hMC+c%>kg(Ai8gsHs)e)%BFLX5QHab%$;4Bs684&VzzJb~U|s?)@2hakRPy5m$Cn3K)iWFG?xV+$I?p9*th#*|{^;pBbrRGm8^n_U59&a4ZJ`Q1^ZkP514f3MGdO)k7RND=P~d1aex3^wbA`DJK-%L=p*ACi9GDC?6OsR5-}*QbEHI=sS4k>d>3nbopIY-#HG;w?6xXa1d8=?Er<#S-oc{Q(RnM{pcrD0S|DWjnyJuL{_F9fdFAR?h%T$O#&nd+>!?hU)?&GMY4Fzk=uTwE*fUQ_TT?9*Gh>se=re*(F=dddtJdw*;dj5o{w0h;Lx*7g1Gp(p1C}JnG5VeQN@dAMMUpmyI(G?mx+KBnl?a21z##234zR6mFcMQ4EkyF23-Zet#!i}MCFDOr2!M~3zzJc!P{-^)<CZFIf(W0*CI#QOHHAKM&VXvnZgWoU#Jc&PadedkV$bDiax_Z(e|~sC%5<I#}<<;<T!#S!nA@N^;qLC@wC8gy<;5E6L=j&O35hEdIZuk70Dcf1x&$v!axZk^iK5xXF-@X*3SPa^f<fxrajQ<>8tb>Y>!s=@T(iPFf{<Y7w1}Tc_^+riW+6rJgK(PuHYgHK3n#lvmD5M5ylm!uaO)@%LkIr<ur#*7~9;SN)DHL8w;HLdJ_=wQ9K{rNy4G|bhIS@AMx|%Al7-(h3bi$HG(x{$JlyC2G{H9T&^abMM(NvV9M7S&uSV|)u0LzJibdb#H$qoMX5n1$k^?5Y>6V{z+G=8Y)%s{!5-NWUDsHQEw^@{xCFBaBV-yfrq9rcAK4%i!Zo@kh5eywGJZ&*cM3_QQHYo(^O3>Lm=uo|)cAE{t6WXyWo!6_z=HD(ojzb&(bu}}vfM#7aR9C*iwp#DIJ(Gahm1{$ov}MwL?8~Wl^0}e>DSPCjMS*OS{$VHkp7!4%pWB0_*A|qJmP~i!97FYR!6vy-~;Jr=;?h^5u`2qeFzHCJ%rrbMFYFK$ED0EANazw@i<;dGm;{HeyP2}XhnH|PqEh$GJRZk&JyCAr0LI7Lq~K+U&VwzQkH`F!M;Mg1WY)^giPJMnxCw<O35qt)jb2BzK`njd^xRYC6pb(G=Kou=dFrTtT!9)QqJ`R4+Ki=ADDWF$yDLk;+#fXGK+SCct}yqCBFXGajPv?1Q|g2SSkzF`iAR%h>md-%QK)R2v*fMZzGeldL@#Fk1}QdSy4q!1;G0hYAaQ%v)weu-WI{y1{OUrY)E({&~;y!&~h7CX<O3YnfzQ{>kw8R(~ZF-0dXXT5UWJ9Utt8^ek$S9l6o!Uczhj`%tQFJvf#!tCHu%<I=M@Q`oS$Bx{)2-O@AAODoT#(Z#aelCWMt+RaWG~3LIKSb|>!J=%s?eZvmJB=~gGFk0SLTdn}F28!OwLiNc!*B^FZO+5sS^R){YWu0(%CX<N!%B=MtEv<YSRx1^#vW${0&>H^B8QIAFeDyfhxoQFw?S>9h7TuG6K<1dXC;lx<LCQ!!gxA!*%3pPf@tK&0Z^jrZxBaoGnH)KzoEdiT4!L8_RqtliA;m~El$EqzwqSlpLU`o2evka1acGD%#9X@<Ftc>Q={SA%nc^;r?lKt=&!g0mHPMQ5JX@$-hP;mpl)D$uF?!fqVNEpExV6?>_G?|XdA$&v*_pK-+m&z0JlYc)9>9p}4RvW_a3+;nPT>sI{Vg``GuWwp#VZ^71YHHO=QW5i+T>ny3xoj4xo4&{ZQSO77kvo4;pi<9BB`Rx7;(_U7bqW=ThQ%4Ix}1JzV<2mSuV}uw#!q2;5lRk>BtK^-wu6H8wu}0kAsgq4Ff#X!t4D7rN9P<^fr9(e6ss{0GEWQLz59F2MyW(ft1@R3W{Q{U9FbVtoXNk{bHCKyb9yS|i6W$EmLKo#lx(`{&N`mmpe}c-$lBhN+Vf(I6BS7;f%KuAOJ$REEtW;MywFQkrQ+TU1oDI?+?>-U|6@(lAlw_7w)Jn%2G=;+8-+FiJ<=U0j=SCxoJ#iSo`Kqee}#N1jg{AB+beKVngVI7J|>UV4kQ_Y-)<mfX)M(?HX~)Nx%AG#11cw?7@){v^$w^&y+sL=8jwE~P==gNY;h-`LN8UI$TkHjuG2lK==AsWehX~3PGoV)OW5}pdk&4V;1faW_rLjkpijUBTw1$=XDNUg0B&$n*lzf^2o@fODYmvieI_I4|1vzUzF!z1vixky1(IV)8(s%mSw-ioq5-yFrWPLM^}}|7i4=F}I6O1NL8GmxgyH$&kswi;3}L#Q!T9Yr)O}zVBG2cAQv~auHOg1c6v20rIJ>)=C0Zstd)U`P5_SW&Qr#g4iYfs@WDiz58i*&w!&lu*K~~I-#g>rf?`;oG;;NHXz`BJf(ap=i2<XtYU0b=CksfDl({ZdIf>pIOYVxr1t)?{jeA}3lXYq39`zsVx)clE{;bvxZR0g?i<(p9yi-O|kFI@dbQJG!WW;Sbll*RR7>uLCRCbJem4_%E33|c9<q_on7A0mWBGhL*0fI2sDj@lNd#wHiuAg3?43UUr~0F%qqr!5pgyS5r!cX3fmu1U{i>lmbyaP5{AejEM=n#>|!+J6ABu%UBc3lyiT0<K->>2nrGD`8&Fa%ujH2BWVg)XY_<3$M;@z&v<aEiY;@wNWWBNu%MCv=SLyDy?@xk&Qc0n~ly#`^BKjgR43T?GM>}lv5)n@K<iQHm+zynSWrthaRx7EMq3XyLnD5?=`5;Ein;R<a=ka-I?o)s`?)>PB-Z4P&o{8D>5}wnJ77TE1F3h0YgvIj1|Xx8IC?KbIoHm?^$L*hPK48HHVn+V>AX9z1)GN4TublYijvdYk7bZd193jYUtwL19v4M*6~Fx;er3txh2#n?O>NFhq0U)Ea}?tbMH#~YZ&gpXb?eH9C=!M`O@rwewyJ<&5>&Ex^PHTi1~(*lzdM(riK*E_#5c$F1|@_qFCUyPd8~#B9P0&03kk>@(iikqysrH1gq?{C*UM1=d*Bbr-lUaxIc7>I)<?_3$2efX`~4GvWLq-Kk;-)aLY}IOxCCuAa#}~l#@D9!gcd_*_4nPEuK!Gx}4N#vejQ1<jHWUart9vbfGUT+^_5goEn#Wof?g6?vNiU&Y{*&P>{4g>o67aDQ)_Pa?|RN${_(~5pBzPOg>s}d8<ehMCbq(VQeWtcMikIUs94z7h1p;M5_P*$E2~`b0-qf(W76h32%&qC}!?lMF49|UI1bMVF0MFULb$9mUWwh`blQwoKW_b`hR6=mni52us~Jc<Uh-fvet9DSRt2j%zl4=>ko-05^-6^iZRt<O1zkS#s7C%;=>E@U$IO7cw`wnB;G+AY-)Ck@u+H3fn1J-zPjvJPf?g-{8f9R_VYObI9||pN;5hBpPV7vxKJK4(Z?Ci!uA!RkQatk3WR!!^y=9(yLL(9MIW$jRZUeJhM5G3qh97s{{e|*id>GX?~HK@g$UsVR;WTOFQ6aAY5X|rLjU_Y5D1xIK*T<xST-ANIuNBEl_dhffio@;NRq^nd;e!Dx0o(7%EK6Z82UPJuQ)0Ue?Z#&8X)dy0vwZ$P2XB&rfG&K2!#G_i=b<JM#CQF8nO%1NBcI&_IDbld#&kLtJU4QkDeLJSF1;0ysQorVIu5~FqmagL~5FXRP}S3`UUWuG8YzVFq*%La*HmoRuGBjz2kXPo|vTlsSQWp?f3Wm#c7sqS9h<phuvY=;+Vfhh`~U}C4vl!eyD_-ekK58FaS7ch&Un@NW{^2lqB&QenjB~Pl(Y2NCF4Zs2D88K>-QT42m$q6hMX&kdj#uqydMa)R~g33?`_#_uMlRLCLRlHiNqc;V%twSBz4KpjM$F66z5&M8A_tuA;(dOzI~bmdnDtwi=YKnJx`80)jfc5&7G2D8gI(LryZ*#K{Hx<;z5mi$(%8h^V(%fR=iwma;@z$!?jb?PrAfOXy&wxD<rAx^Ic7nFYNHVhjA1L>y^;HAUBc#6>hSB_(QW<QcukC<{{v+IC-wQaz~9hOy0!6EhM(K6s?4rBMmaEW?r2%&nb0Xl~~d{G=mM{#zu8fS;8Fr`#8c`yOAZe4@!17^|AG?Wu)Lcg8*1cL0*MvE>wLcENRXc6Vpk>)^t#eZ#pDc>Ntqz0`oLC14Oq)Vao795W957Rje|QuB+DH#@mpr=3rJtbOS24X+>2eWAf4`Hb==EFb{nUW8)rA9Go~gyUiHZ=MiXK2xx%##N=3^q455FXDRJ3@tZ>SQe^bpsk&ew`a~hikq=`AQQ1`B+V{|OlLs)P<+;vfaD$>Z;DYDsp4$8SuLXOQ0u@E4>D&$V=0nML*3k62Y<NjyOHPRml9>ES%W}fZ1^(!6K8N6ST$!CgG&nsIE+T26IRQPx`k%ZoqKy=2<@SW2kkOrAq;ej<_a!*W}a)u5$%|XXrGA`?2^%0XB$vbf+T!{ad78QR80^(sUzrC<)u@!FjbTvl0*!VKI?7>R>l2~&48SNUqw5axtfy4BQ4ZVWZ_7<M`5<ju3<6TGXYYDl{-$`xsdfnI;jIn36t=W%@$lcGy)3w78jB76H)|Hg%&0Q;ZA}gf5=DWS#qZE_#pLs*WmGG=>|_OQ|L_wIy?5(mB;v-CPFYIgoY#-3|y%8n>G2YM6_;#gC?cQDhGO~7e!JexfI8K7^5C3H>$VG#D&nF*vS1w8tyW!7Ba4b*%+X20kSFHFTo76W=&M<yp1_!PR$hpzz(vetX;^RS=5^gpTT%=-LfgHPzM>&AP7>9jAomCES+EgyA-VHk=zz*Wsw}X8vdrSGPox%*~=Ka<NxqbR$2K7WG<MxQ7Czmk;!;JIRPsK$(V^Ws(5!0anYXi!LwYm4sh&t!v!&Tc_J3?t_;as;qwDx53+hh|7f{Ktgv_3A2z(QmOl(T5h3V#q`k~xJqbC?D;CtKF^+$m1m84roPc%)+I48B`OjxAC!rJZ&!SjU>T%>f5;J|twI{dzBbxnOawoT7C;2JLN3Su@r0T;I;*8O`EE4|WO*rcz7UCehKe@qpa0ha%z@-Zxs&mGSbtYoBRmh6!Wj|9n+H{$+2{V8|Nf&m-kEE($7mmrMJoBJC>ogr`)Tc_3D!^jE)hvX#W-6#v#EJ5PL+bsAs#+E&lr|B%CoS=jjfY@-l(*CpB_Ow&{Y9)3PKce4LH(dnm-bDv!%P*Veo$7a5-3##k1=aa2eDWIHR=DQ7XzLRfp9dor`Wp_b0f@~M2q*>guvUjV1|2;6T=bVlwtjm1hWIUx*{PbG79ZUr=>I>)}cj0gOOktHjWad=X`5;F}-G_nZGPbi7@q|JepL5P3*Y<Fm5eu2xoNkLkAyA7Dd#flkHfrdW06Vq>&oepyf5{q!UpI3=NJtCzifoJq9*7J%DmJFOJRu2}qaSm_>NG4*nUyPL2GxMZ>BMy~Rt7ol$+4M7WrF0-2&NK`DoOF`QP9uIfW9XcTQXZeQc)u|K)-PQ8K;MA!z1Q>HqC>uw^bjt|RN-#!hk0fM~6F(%78of!xh)Z{gJJ58X%TJq<ln&43)5|kQt8EQOeBP^6^6maY#1ewFLA0vGwCLk4ACuFnwg=Hd&xC2FRJu~TBKL@NPwvq}3hJv=Ei-{;!UPq&12vre{oQn}YLNb;dwX%Yif%$Q0gnyh43{&^G(6K@EUWQ^8kFxfQ$h{uP^c48=LcmPIbq+}#QmXqNZsb`Rrpl=09Ic}RT835x0FhOg;gc>X8%!d$%cy-8QXtPK7tZ~E^xz}Nlj2bZzryeig}tIQ2(16TMfXm2sKs4P&GrRfdvO|vwV?f-qLheAK65)F(}|;ftydC%D?%bRh$NyslB->@q40Wj{Yp14Znx=$B_qH`Ec<cNLpu%^;-FSYP$-JDI5^n#2~{{;zLV2p9`JyT+i(AY6h8|C_knLP;ST~A!I6sRJMFHzArlB-7f+o$XF=LgWis;8{Iy@CoW=@?P9$M0Jrx3e+oInV$>nBx_i5u#?1dnP6*@8x6TkHf$m~KG=h`Qgn5a)lpFvq<Z(2M&2pj|!Y~MYbrRz8e<$osZ#uFY?`aBf92}F14jGRvqkW+u?tkvAUS$qBv`vz&_{r<>4KKWc+A4Be7o&*xiEK&fD`&8irIPQzr5u#wx(okKN_)v-cs<niECNT(kwfTp6MrH-2B_STc{_~?_>2+ir*P&0q_N%`r4gPcbmCGZ?C|Bij<EpKz1+cM|O%0<L>ouL7POsf=*lft|T*2Lli@>4;i*su?2?&H+`(3_tnccb^M5B;(WAP<J)>eE;L|zJJo6o}1+>=kI9G3P5>J%rl{YyZsQr_@}%QqZonOwW!m(#Vk&yeiF=#-dt5{Y!Np|=oQdMZe%VbVc4`#HI)`Vz->xdxaAt)3`m+vY1y5|$$pMIeGE04^919qY+7?xz4_bpq0lkVpO3PWXU)#~TOoUYrMW7v-nuR>!#ed6J(CDD=;|f-1v}EsW8UEjH&yoOhEY*b~2U)bn)}|0W{!zBuQ1xLrpIL<tP{xtQ{W`i{n#005$}j?fB$Xh7!tgPVv&*8OvyqqqJ!x^gFuzM1xMX_F9iGx88i@Ceg4sl7P116c69%Q<l1sGeMS8(Om_mI@1*!Xq<>sMSrZOL%gSVtsF>=Gk?QG+)dZ3?ir244{QK5c`X+40OJ~2%->9B+&s*88=8EPvO|TD9V^E4PQv?JR8B?9P1vi*T8U|outYfmiEC)1TPa{&InwYZU41(MApd+IH@d=nI|WO9fzPrc^$Q+6Aj|nFW?U-K-qzP^sdN&M%LZz?AJi=g2bJJQCc%Db6Do3odsvB*5hiF4Yow+pwFUw(?ek(=eq|)kSiUM#q*9##tjw^prh>~|E`1!r%osFIAt=Vm6g+_2R4%7B5h`K6mu4B1RpQqC10g}QgxViIT2GLgz`{H`ZR8!6D!~bIN;vvBs+@<_@yH?{g<Ma$IY1<(5=aAK_^t)yQTaVisx|>;KO)&Ugo`rcR4q4sm^`8%on)?b1YdJ*w9(Trl~qBgMabteuG^e-QSqU*M7$q4OF<e`Ah6MQS<OZff1nazb3q|C=V0~xYm0S*8VGuB$e$0Q_#z3zq%h4I^cW)nEOFLZe@+EA)#*t2uDf&Rp#$p($L@Dwt>TpP>LBRft)JqAGB~UuQKLIY&=A;dRbW4gdA!;?BzsX-|y1c)R%3hv+74pEbqm;M^Lla{)xVn4ghPr<Qdtx$owS9nB<bYuIQ6IzEJ$7^cwy7x^G}uKY{R5Le73$A|%g*E57jLLejuT=^vBWqmjy=V_heU-*42IE24>=H+?p~;0H~vA$dJdhPe|P#7d{xx7+qxagW`<FdS4Z&>P65t60Xyljg{9h>S&K(*H;0yiu6?9*(Q8%N8ceBOj82vbul+4_o2!#m+xU|2Zg3a}t^dODNKAU{u|hiRYlOrm5wcN4^7!C~kYFf6Rt0Dh}j(nK}#yE*Y17qJ^4~lFmXp+-i)ZnLV$e)^=k>#A~lPzR{kF4{Oa9aZ$gc3|KSAKs<TrfbD1@IEtW>Zp<L$;5N~$cb6Ysp=(SJv*wk6zT_gH8$=;s!k~wrQFA%CX%!KMiWkA+46f-97SfN~nv3K;gG{|A-?pv0sVNzOFQLL|RE!1kgku(i?4}6%N&)P6sWRZHo1wtt?tTqo+R~iJT4tEwwq=Bn_F+I;RM)KnP2T*b5LSuJW1juZBw050d*Vxz*`18Pdg*s(PN|PuDcxb+q5X6VtSlp`?~^{}hIi?^kx;YnR-6||JNGNS@BH&O-QQak2*x`f#i~&DEH^h?a70ISzb-x4Hy;K05g97M8O8dK;|h5scrh3cQq5girGV+-q{s7jkYK!j5snqrEu7tkgUu?L{251x$ckC(2Lmq8Aq`}lfH^4eX^P|*Nik{doiqkFW-&CW=>Nx^HV@u;rddBgP}h|BPCLV|Cm_fXqR?$&Za1T+KNaNG`mP#1LG4Te^V$LgB>x@h2-ku#GoqH3rv@WC2JRS#5w`~WXa!IB4^ew|d~i;HR$dq1y<1%Dl}JRS!N&S~wBCw!O5!SILS{+TbV<gBK)o*2tlo-1(<Xz;c8<!ej0Uum;?Wtym32cow+14dfowQgq(Mjt{hHUWZfkpXLw(;fOYXwrin}ac34ss;7j0aaptS8Ae3$Gxbx1@hzhWS)Gx78=l%S4t{8@6tE|#!Px1kLGSD~3+)E`&=ycD?+_fH6bgd3B`t3>H&Z<s;Tsa#6;8y&#_LI|lh<2{Z{>c`=hP%KdxS4HTKwkXhBk_LzA!rWoKJ<B?RF37G6bv&|&CZ!9BYoDRDaTLYhEh#ohqF0dReeAclaWTp+oi{1=qwnDMiGdWaEOKVgyHp*J1JrAs|E?SPru4D37_N8EBVQd^68-g}*MCH6G{zD!>V!{cj)1-p(<If~r5a8fwDU`jvVt0@f+v>K&S<eeT($&UXoe3t{B7fWwHc-v{3<OSfw7-TaqjCn_Ea`%%Hi7-VKsg|HYR6Q4Z<d=A9pletZwBJc1^K+W$GpiXfLnlgI6TE=LmY7Bppw8h+xw0y1YVk-b}%S8AA^uHS<Q-qpy`CV{L_e<VaX|b20js4h{<ha-vSW6b`#Z2qu`R<d*&S+$^PAH(<~$VlxP}{V-cHY>KCefI<?GDnLLQcV{jVk#ON*&QMpv=LvA8k_EjRW=<r1>Fk_~)<@?91*-!i68giyKM3zZgkriLNcU}<7)R;BBEpDLO@SgquR(d?OMMCN7iX9>7IvxNE&rdXottAd^Y@t_g6J8F+qS>mgo?ue?%Ld1e30g8!}0-SZfyYEE#bKpeT&BD)u!{K6gFD!+uLnYOUu_+UK~6@HaF66i<1|1E*wE_@y!>`h=@8Q!1GJLFUc(C`e{#_6eFMjhjIjM%ZAmNTsqvFJ}wREZVpdFcnF&$Vr&lsL)$Q3q1rIHqQWw%Ivd^E<JX7`iiLIK8b@(td$M{l>3dXKVIxii4lL$^t(Or{Dy{tu)MXj&-NPxDPxcap^@4}%E1&udzCu1x8h-O^s={?1y9}0UwCzm@YSJ;D|AZSUD;(;p+ds&ICNJ`(gDn&-Rm$+}ehGYZ5r6^7hfJ101fv(ZPYQtD2{1FH{LwCj?WebXsF_R084=Z^1<>mNjxl}1gL9g_tLdS?w%XbC#RI$>qjE%p?AtA#S7aUOl)i?1z&VPNGpHj+>42a_HL+xuJw~zWHvUTRaWa!~%r%mG2Ob&01jhq;b@5>=Zx`yi_Iq_msT-bT-G<Ik#hBLrZvr&P4)XRotul~X{frI83H@7KC^7{5q8b4RBiNUfO9-P8<{B#$bP*kyD!&>j_d-@TbgKj>lZCeAO_?Z60^<E|5;lA!L@ht@JtzSUn0XhmuEvvNhLG46Xc*Wd1_^|Zs0rZ0V=S6KxEv1Dv=r6X0(OJD?uN<fdf_yAN`MZ)6Ph6U8?=%mS%>t8<rkhtq6Ivnl0*b+Z`=E-gL<7&T+0e)paPsNogyL3v%Ur>-u{nn6yvc{0-Zp%-V_tAdeO(7<EOq)ULkabMn(H>C#e_!<B|~}A^J{@$!@Cp>67|ky^~h916&dz`$cR5AC-uV@Q$yn&FJUF3lL}~dkP9bl&b*oUD+HIKu<qn;Sx+q*5j`j|9{d<{?ZG!b@*1Nd=dgqz7a$f0}D3YCD#kTz}B|cXlGTz%i;w#fF(6b6#-5cj^F~c@Dc6M8U{zEkjgzNabH9JmzMb`WB<WYoeKKJS4}h5a7JrXZ9v=>Qq3gv3!9IDl=d;;^3cSC3ab+xG!n?}#q?c)SLqQe$%%Vd2Q77CE_2er$1bGMBf{&%7ZWBn_YHUjvylMZvJmK&>Ypb8BiZ0`THs4>xr?5eDQ)w|%))68qIp;1%QEZDLx+h5fmRZGg1-ppj<s0;dJRFZr~EZ`J5%qL3PbAB5Qps0Kn<Gxn0+y`*%@<a_@BRR<qSQq+<XHOgn{2tXF19kIDWkpiEL<7%bCRyLwA{|3%e70>}?Dz<y?%QNaSyGRul&-q*@Ia5&?y!M%RsPl8H<jnPa#2ltVs8^tJ!WP+#|+6tJ`yWj06sLx*P&gBAd63MCKg#9)GM*fE^Fgi%3J3YE@4V^zwCm>vP3T9;8NCfD<3qxqWyZ*?(({0L9EfXmLdm8aj+N?`DsBzUl=8kOaXg~HcGL=i}pLh*n5BH>=y_yRr|J*)V)Je!buDm-wAJCMuEsk^sRstxs!LllKiR_Pu6v^t7oRd`GIPEW>>1Jg%ca6TG0M9DNe<l+;I_8s6%5TJ==R!f^61LSWVw6!r;6L@G@M|<fj-R<;LkNVG-c*0UEP;IsY8Us=a{3Z(+#kPvQ)jh(0G#BWs|I#VHPbbZCd2}4SoHt-`qc;MlAYgrVY$FT)Sv`p=<(k`3?=xliGSbK$DTVmT4S|-<S0R<6yKI%TEEom_E@Q?3Pn5kP0Sv&-gG)xc(N1JG(va}h=Ao7}{!J>-bGbyr$rQ5f1z|3rEWmfS+4Y|n&<EO<TQcX{sk>RLhg$WQVaspRujAh!HKAUN4)9C)O}27}fC=GWs!8Th#=ID;@*rh^ZK48kUQRWTHrr9uRy%r<$;4(wE6yJmkX@W@;gCsyL7J-KW?Gcf5{uduaWzWM8o`1pVHXts1bwm_<Skj4tS(h2Smvb*(rm79AIG#)upx3h^G-G#C%YW2!2v6d&8cPhH^|m4-MH+qkuHVFdYa)H<aOTfnueRnDFV1Fbddmjk^ofCex?2QpDd`!RR7bk^$#Bl%FaxsklVuX=fxs;IWj<8<O}7qI5Rvd#aOS)q9s#*I>pXFlc-JcTJuLHT`plX|Dl(g=vGOJB+YR0_kH_p>da#l+=S&RZf=H0!w*VYJp-u1uBcknMz)cJ6e!yAg4Y3Tmx)?WJq;^m8jGbNds40)Og{hcU<pVYudsdeI3649ZS>x~ee6pZ+;2Q|Alle%thslrDDv+ypCOTD+SJA!S|!9&5;oN5<U7T|_QMBb(+b#5e$Xli(im#(X>*emlCP<<f%mp;Ir0sJ*v}YzB&~{1Na~QBC~Lc!*I%7Zj8UF0?0m^{XsjL0G^Mc_75o?4a5S*z0njCR8Q0ieRy$Kg#=1;c$4{xZTgo>sEJLLu-a}HIP9VZt_NX$GDU=$$XQ8Mw<(v<8dYNET_i$fLhLH8;dyjgm?qZ5x_q=f!lXacC$QWh#!D+e7zgNQP`flW;Ur(puqAb%Pwbj+H){EeL={WQ2bRh74HPc#2;dLm2GxgUyf>H}dM_e*^gqrTC?=QM2_SY#|OOxZO9LVM^YCPSHnjbJ-#E4I=C&2(GO9e~TL$@}-IX79!9Z72!ZO_555z5)8W3ZI;uM_U@iQ-j7y2HbVx(FL??)lOyOucc+YhB#4^i@yzLOuG~R0%xn;i{Kg69BP%=YZqJmRi=ks*f+=TW7m?n2m@9Ylt`0GW??p@COV)7)zoXHksJDic0hvMG<_m4wgZtic2o~9K464>v{D|y54h~4$nMoA`%tv*d!O*?p(&<bO+_u9@PXsSQJJzLpGn$g_ugZpHlR+vUizL^8__6_vkwZo=f1h<m^%M!1T1Yh+%}%d@O4YG{nA)?RhS#J|%vOJ0`@tgx;K>_Ii^%sZ$9*zjAk5Zz{Pdct-HdgD1!u1JE6J#=KxyWUqs{I@m(L1c!GsyoB2C?TGd2i5ER)oM2p<?FzAJZt@qLo^bvT7z@SdpO?Tj9f5FX9K`1>OX{d+*c%-iw!C>w-Ma-)`>GSB(YAK6$@p9F0UOL!dVf1gcTbx8)2|BlSpX3W)4zvsmT*tcM^crUbn)@h0&+EfsxNHsZ7<VVXA39&=s7k%&;Ao3*9dWSMSp$^1Uhk%GLcpM(PRDp5Fzpfvh%4XkD-Y<@PkJ~aahlUibBQyNjNQc^E|2^ZPY=P&XdrN%QT}!ZcrF_{(gZbF6f4*0ek`K8V3xwUit1$cWPVjB(->4oo`(N&I7?>p7}nR#e?uwtlcBs5xtG4u!31^YP}Hpq(WqeM0i!#P%ECBtsW&1khH4d5a?WwzO4o;yqpZu?e@U<a+o0jWt6}-yToi8k~?g84=o!(^Y;KIkf3CY8A=vNbGEI>b|=P=2M-j)!(hi6ys$=qf5U?X4K6ool5H%i1z9T-5j^^&3hgo-g(J}j`Wi@j98>TO{uhHLYH`J-a)8@ch1@wXZZb#A#LPyr9Tu?ER-3$BneyW&u+K;`Ky|~T4KJ_kXb#JXQti>sCuV9<IYW#Kbf){&!{dknJ^hjHt}M$zk*0R`gZAhfAZbKLrHj3N3!`+nqw$c(#OT?k4+_Q7wHB*iS8w=BC^_IT>B=c0bA?Oc<b&FU_u$BU2X18`c--!JK#3W$S&(x@mDH)gyv37-yS9h$+AU=3g7a*4F!PtJK^Jd<@veCWsMO5Ta#<N~BM&#}Kqa8>m3AfA%8BYLbM+zDeA)pQ@N3v%FyQ)6Xf4(8m;M>arqV6h(Pdl>+o%9@jL~#<i3vAlYcWh?+W&52*-{j}2^XN_?d<IgP`QrH6aWHaxj)8Ey&*a2WOW)~>c(C5&CS|DxL46V5K&u+R>?8^j4mJbNN=bU3KDwpYIK8v9fxQuAE=%wWN2tfo{!x*$VxFIy&)mVy;<nZN<e=`d>%7h0Dwm0^GWKfkBjvgoLcWOFe8DtO0s#83u?vNL&-Odbw8CHmEl*E5CZsMZ1FNnvacL*UUcGT<xw{`%(;iCCfG{LI(FGQ;ztAI`Tz=0WDYj~v!(;He(6vYRUMR4IwfVE8CHds>b!5mQKr-&rJT1mAx`gJCYe%7DJkw%vr_!#`u~U5hY;QXxd8V7i5w5+4=y+gHVZr@2skCr&8nHn`26pA=D+_<P3C3ZY~Gp=oxgo`*OuR|zqjuCHk-EVbFb@PY%M}$Vk9fXxhU4CH>djUb_FHbuWOdd8>aVVO*2Pp+%c2PMU{M1b;B#ofR-y8`v{RLi4C|sG;PRGl1<cEaGUfxD&=4*SB7?xbW!LU5aoe$QBZGI3pH6dQC_7iA5lDksi&ZGkTPPo0>HqGtk8Fm&`vZSNEp~hw>4@n8A}=|=0tViYtty^YPM60G?JJ$775hcTn7bXzbh$iQ#ddX#R9LLI;-b4t9y(1{(Re!AAdZ@M>>_Kz=h2IMRe-iz3105S@|Wt@+ZiQPRxDRes=yEJ6zV*$Ijol&pCAWo~(<mdE@-iOOl`j1hjIp%gX5c+0vzR?*AO)zw~|Yzn|~Ee663uZhq_Et=rG~RDa{4BX5fjdA*zC_g36*uJtuhAEs;GP1ihh^C}SsJR;SB5s?g`6lH##&$(+wOipD-?_K8*`DHh{_RIf?kFTk!{N6V=`ZIDeU^KKq2oOQw@gU$NDB!UIVFiN4qC~@PtZa#1S3FmSfs9a-h*KnLnA!01`NUPNc3U^4)OGPRoj?tCT`Z!;Vv(?HqZj}iBGIMN*dLvPgSWX<&E@dZshK=)OkCkh7K<eFf`o|^pH4?XIt=<S1_?H8%4{YE2yW@AjJ5Yr<#vH4kx0}Yd?jaKCS4Yq5~s#OIywopFzU*vL?THpR3_#cA!em5O+(0toq#?aDxu~%Av-=F4Ih*b08LAP&-Ib62rOM#HqC`Knn^6sizM1GmYk)j1c)*$6Tu{a%B5l<h=pY@1)Gio2O9zvUh4Ndy8YLNP)l<%uQuzx`{$a!mz?`~i2v&Ht?zDXDuqyc=$-1E`a8Q?__SAdZGGupKDXKEvXx)9`+PpuY}J?S94ohLT+ZN+pL4fjs%A5*Q&3@bnaxiX|J{3<`7)XHxpJK@9bQyC9Rnj4$z_Ewmyt$m*Od%B1w1?@lZhz>WBjt};Obc|WvvY+QYi;pP{B~Ds$ndpffdr6hF&g|<zGpoVP@K^!f~CuudG&#z-^kUs$t6EVjV_KuQ*8WxRd{yCXT5|j2ku6C>JY=e!PVE*d?M706+o|B<k9_{K$s(8@_&_cnV6f$UC-`(Ezc{`d#+71;j8DS=4f}{v<9hVjLRsCk{mQHs42iWYtga;UCuJ*bb-6t3CUrL)g<0Csn(iwWXSZj)$R)P)aF7p)>>##h$|=Sgw7Mj?60vtIit5Ua<B(sC$qB1{V`sEc`;BX9Rx~&lL20P@$4O1h9X-ODV%s{UEsxL_AgWBwI;sv~3WauW@s96=AJo-pRNytZM!r(rO5W6fJ^x;woT*LT>>&v@8@0&9tbOT*@XSMF?9Kj}ePI%4yy>a*cgnSt~<DNrD>@z0<6*FkXSbjGGx<xSOPVz9{y=ia*)mx!BsS_EQ4@(HZDMhJ#f&0#Kw5S%9^%r#T)6JiE564q6;l?Ae+qbR#dJ(|e(#L54C-8v|NN0@f^;JqE*#1>(r3sJg~F-|7Tqh-a6WT#i5fxzsV~Z7LcV;0j3|&e63A5E$&`_R23x_`y~p4Sw4S^Qpatxn7#EcD9v#B#T;dsD;mTTh#bKQ_wK!fmAczslAa*%!l)}7$ILwfXF4mA6$8<yE5T~-<-i4jbIuaZTCBF9XT!_k<|Fs<N+?#{{=TegMJgBoQue<{0{2oo(|)+O#ApGvvrd894}(;fh#Pwji*Ep>Mk4;k%?61vP2R*-VlH}Th|8+oWb7W{lYpQVK#~Ic#n02@Xn9*%)*kN^z6vLAMs9zDG0y5^8{Y>o5>vkx9Ku5ZKy-^1JwpX{TW6-v?#LoAo+~nN-Pc{GRp3#qe~Q8O*YNZw|EQ8>m+-9Lv_BIyNFq1xHwWbKX>amE2<r`|7wfPS^|x<>PCV9h;@sGPuQCWk(4en&5=;r(!*4QPT-Y%_6Di->tMniNC`y4bkg(8LL5*;A!AuSEleDIaAe;J)>+DCz^#{1#@U%oW=>6^b3<h~=w>D-N>IXZqp0JV@OL@vFhU?cI6w#}SxI>iQ~CWwOv;dxcH<9%RV}udkbW^GPAE(nZ;|Dqh{Ohiz_oUUSISXNMFwZukvioSa4IZZUK~+F8rV%YUNl`a0Nm%$hmb*b;z0Lc=;HMw3<~np4nC!?%=R!HKC^i!XH;peuBiy;pU9?34BRiHQ5ZN7+E1SZS_LXj{&^kAB(%ISU_U}7JJlfn1vkNunl3pHIoM4&Jjz`M)pez+xzmH@fm~6`Mi3_mUf9w`bqLoYb`S6~QA1|Y`F&X1M^zRHgfu8JI{j3M3sftKv@fW#Oi$RpH|F2tz`JR0SrPv2Iv1gsBn`Fa2oQ{P96R72kJ(qB&nm*~1vg#lXk;2kHeBAN#WqAAVIX*sB8`36UJ3&S$En)qdFGFYOH}ItJx4Eam5SYKbEGf7U7ta1>s>2GnGcY>Oxc*QMhAZ*cCo#PHm*2~jCNv%PjFE2m_383GY}}y*$-t}etz-jbV%qu7|L(18IYqDh6C^7z+-ri@B>7L)JCOLDV7gN&*jfVVdyb+b`*<MhzHK3EDeKANUMs18hue94dkiyDtyI1J1eG-;mu+r=Sr2H>OzfOOaQ8Uy*1NG5GffxIgt^iW1e-QtD~<--u>X7gFi59LobH9>!cZ99I@y(aZ4aZ-JPxg5WWCx9oc4sT+GyOU#ldwUZCmy5BjEbV!^FOS+u>}7|<kHDs(pHYvj5}9xi&2p2pW@a?l`H5sQ;R3D@akvi~|mxr?FZxYNxaR8uCK#7%SdGxV56Pr7{xYWs&xuD>=U4s&NoivVtpGkp~9cL$PRRb!Rx{5kY8iy773y%q3Ah+_kfBQs^Nkr9vUA49vX*X4)y&-AMJ4dPT<B|~<1wGB%KGO%tMc|4%wiHtN6_&9RHp%Ajgvd7ps66^L4&wz_dv<u@x%rIUpW68<w%p?GHL>oPUto+lI3vwFzGhcUVa@CrW9E5pg+Hl~G*cdLsF0IaLh6oULu?U*}v@DO-lkoV6-YFETm2cQot(>Q5!IAr(%r%|f0$nzbA}T7SJ0&EF_a3uR;mrlBY0|$3!96S#J-!Lj{YHiRG$E;6;z6RUg$CIkcULk4(82mBxNs{Q^|eFTs&IYj)9`{~xtQbfrp`t-@j<I3T!{<8Bo_wpo&HV_P$(&bc6B(}QrM{CQb35=TU$lCXa05#G%Rv0UkZH<AuRqs$dfo4*rmTcuxLY6GrNp4rh3Nb6BVO1=5DG^UN?&EOp`52yH>h=|0B-sQIJ2>Vr&zyyJiHE`}JKpP+gME603x^W@GE2xn&Y&{FkpCx`yW!!6t$s6RL)Z*?ndclf#0?SJ27tgnk|x-k@g+FtYQdim)rS7`@t+teU?N*TNCp*U2;y->ZB8W17~DI`~<E4|f9B&V-gV4@wF6Kd>I_;7#Eu%TkQTkY<gRzrxLb-?js8lhmK{3+vmOl6;gFLlHMIK1i65|7Qk&muMYd*U;g1pwmg<h@v+Yt@wQqsxx@8LWv7VeV+S}n(cKMTprI(SD@J`2^}|Od#GaaA&B=*>nEq^@wp^HbC@tDa)7xZ>Z%;q&`QW@D-T2WiYJf6lRy_X98ygc5&FY9IaOo#e-i*mPR?6;MK=nzgy1eRD70UG-cy@)Gw3r_O<;)uxG60gFUzsMlB+?T<Ah^i1DrnN+-afBQ6zU>ct;;vrGoqmyZZ9nmxHU?5-4b3-`?d&IXQ|6G|#xh!O^h6;D;K8p#f5eSv7-ap))_b`raD(%fM|WQU1Ag7$vdFj!5Li<CIs)(53{uPC=F_V<`P!{%^nTEpPI=d><Dk?~yEG%~)=5BHC1=4W(SlNUm>mW|EU`)uqK=ziPSFUdGDJEDU4%n;#dhm~@hdg%XPL_^_?wCjcPC0L;RVvMsyr{0GE3$%?F{;0uiT<HQ&5gMjut$Gb_91gM&Q-2$f1c@s`tzt(Zemscf|4ko$w07NeGkn6|iEo9Q@L+HXU+d+w+kV`lKQAipko*9h*ohTvOO1cV^89H7s95j2T=y>E-iYQ$m^mzyGOd)Lrg|&erMc=)81}+e*4Vs>CkLHH#+R3NumgrnpE!75kcR}1-Vaf`OTB-U0GuY5)1dR1PQweW1H2cO7T=-M$^3>ZWHOA22OK54<^AQLLx;&SS(6oSw{)}P-b0kYOV-UMw2>0tg&!~Q@*qcfwMEGUs$ve`A=hsM_L6>Lw<~v^~olo85c}X(%3ROH7D4<KCyE>bPLvkl`X;hTZ5`d*8cq80BRh<-jSz7qWP7F<W1Ww;ex7w2Mb(!5RyV}5)h(8>&*JM4mv4%IM+N6Cf_M0LPvo}&G`+L8&I%igC|KgklYd{`Imv5PmR7M>yl-<i4!V}S3pj^5fu)=)p{~cAadkalSY^qS45+J5?WH<%xv*P#rV9%btpfkqa^teMQr~u<Y62s7uw=pD!)b{Gb>g8A|9&$7@f4%TTg~h-rs@0=b7MoMyS2p_y(kZd?Yr(9Iv3E!dc$E_u!7<e&-($9KKxXar&`Nc*2f7vbsVLnv<_?L{0<=BX+oH5{S+li_kMKkZxJTiY4E&oT%RR!67Y?~97xRZu>xS6w%VAY*9YoC43dCHlW#PlLY5iX0QpIWYfF<OxFViEGaWbv$6Ep3sH0Ja49=$2GKFm4Hm=@5Bd-T@psc9wFnilIJoAyT|3gtli6H(2w6|zlWJyV&V&7lb5JupFSm~S5x_!AbxQ_`BY-IyU>X!+tLaa*Q83Nz$sV&(YXAJF`M19#KBi%=X986S&Y)i49vZZ-sp8+^0VFZn7Ji2g(?VHc%GA3fe3JPrLD5`+O+gUSVIEA>BaljPdlQ}W^uZGjn~!hl`Z7_gTZf!l2{LXSlN*jazh#qpZq3&5V-3_I7&t?XJ7D@67I?GMp%Jqvy%IRu0s`R*0In{F><r4_<FqV8rvus!H^n>qJ-ik&x#)4^Ej)t&x|3#eZ^DbLK?D)he5deD1VDsAHrzA9%V?Ij_9Ef}PY=5z=oTc#7}D%wL&QJ%mHrvllr`VjG=a$QS!LMuW3AByL7#vosVq+7L;q^(if(z7hp4^el<DM~OdQm7T0i;hGF%rm>*HeJSlGvZX?sHK&sD35U5C*?*{(27|Kf8@k-1IgeHFS+MwdDF%>x1o6JK$+uNldxE2%4l@48xIh7#y|0_e?-4h+-7W~$u!ljBO4Hn5gdypjofT)9pht`Xf#sN5J4VA+v_IEnNGi~I?(?yR8efHk0avZoMm6q4RKTlo(`qicUrePsq8rgy77eO)Xx}_^G$0yz=ETD(%Y?5+u*wWjFT&VrVg&#Oy$j+lZSTiTCaUq;uk>@tz%sd4w~7%=@LEpuvPU`va03gOCCm$<YfD?y!yzarpGK-a>ZuJCU%#d(P7!&b7S1-(YI@=MZ!kMk7%FQ_2Q;lcux3cU|Gz<g~DV<A;gk>@5=F9_q+(xKpret``0q0r2J4;Fz2Y~EV!s~Zy|i85^*?}ojA`zO7F$!0KK~fVMLvq-#hQFlA0=N?|MxrKaeZAf;lNDYhVGh;GaHZ!Qbc7=nY=wqNanm<OE%mEMN@}DJ&JrSjy;8|Kd7)e%&Vcp@D@fm}9<yW}NMW8bWE9pM!#7U$_&66xhW2l2C`{m%Lcxg5G@PrW8QR5a^qn6{K8ocZo8;x%GU><msHhhQk8Q(0g+q1KBsO)o%t{An^_{0HcgdhP~b=vl`Spm|@gIFzD15Q14Lr>gW5boRqA+aVuHZdvy(eu(TG`JnpU@>ksG1_d5=VvXnF-jtz2$^$QKX5*Vd-#sQULO{WL8V>!r4#MGR>)0<RhKPSh$!8(MN2*klqeeRUktxN*0rN3q({q~k%OVy8EKbaDF(UA=B+RP5$8Iz$=UGX7&r@3x27R9i?%t#|P{)+V0Z;2!ceUcsLbv*$u>w|@-zzfj^h9=O*HQS~_gT}l&goJ`mlS4YfFYj9*{tEHalY|{CLSW(c^$dD@R?%xYhceXWUFFoU_O$$FqQ(u%w3>1k$CPn$acX!Hna*3cZwOdnG-i8w8w-T=<Qo6gKlPIt=J|E9j0s^TspnxcMHR1(sVjVwO3!zid|y-e_8R>Cn4T5prmxb!N7L#r!#ihnCq&qc3fnyf*E=%800@hx0eK;AeN!j;N;bwT<FYZG9i*s<EPFj0Bz`@1KMmP5Gyq?jSe7OyX_NG%^cOXKI)(%_l^GXzsARj!W~2v1#!P(0=oU<oRu8E?=1aVfa$l?%o4;5hjco0|ni?lYIpEm2k4d97<V*~S8>bP!Xqdfw5?-M*&`7e;%QdH-Ysw<c4?4qY;l5Zh5a@;&*2DIJEEta#_%~gj@<wCbQwO#M+~z&)W3MUd6ZYOhS?W-kd~ULLD)t3Oup#VZKhTO3n8VTtb!}UUZu1!MEo)p3_Pr+CgJ520o($W0Lt7(+p3=bUt9<WMHPyJ0N*EjU1bn^S8Uy+Rgq>#uEc9G6Ff*{*YLPCJf32y-W>KbYz19FbtZp7mrvE_D*mV6Qvqh~wjk+Xon;-20Rtu_&N37xhI^%p;y?lBw?_2$AG$*@ndn<<K?Xs?{1B9=>7Fquif_nk20EeEEr;5q6Rrrg%Or44R^0`?#IF(;`(DEP*gwLu;cGA)-^TNy&K=A@Axc^KH!3T4>?Xj0@!Z=|1*~cN$lakp?SCW<#ASQD${gvO~7%raMhYlAer~-bTtX85g5MAS6lP&?~mK>%6NMrKIh{5{1*ad85VhBgOqHvd;kpR`Z*PP@Dutg;A(n5hz{j^$WV4(Bbe04FNO5FMY1U2dVG^&cyH81T0Q$=Rzl%ct=!8o5i8BI~D)Vbzfk=1o_c76dvVvy}N69z_Uqv1pnQ=C2;PAPpI5aHU>v$Hnrf6INv!kU2BbTbTFkMb8f5Y%LI27!b(GNl~$^zT#Wha98PNXnr_RRpRQ2IC+?RuUF1?TPfg?yyPW2-gi0Y!6M(va8+JIG+<#i)&YKg{<BRx!KUln91A!9=fClApC=3Z#9K$ZsC9@#}d|)Yh~)tRCp%gT(k1+T_B3!ePtEqGm_##9vL7DNMAyngB$69Q^aLqLn5SOm^V1&_6VVU5L}kLo2CkZrD?`KF)r42yHF7Ulfcqi67*gvcbuas)+~j7wlmT5xbKh5W3k>%*dW*0*$Y`3rV1qpVRDR&xLoBvaaVCr&fjbkA0Tj6ty8SHUm(su_`CBSg~;<NXVrdz<yo}+fr>i;H(@6=eF%idwK9j{#aU36+0(MJql4TBOmoQ|>2`@#Pza4x!a(zskfi*B`f*ZE->ZEA4;>SRq{>#q;&Y1uJL(7>^{r;8|B;X|z7{f$wpSW~Hm_`kTy*{);;N#w7li7j-54n5r9^vq3`hoM<<J`!qee|<x30Q7Z8IK{PJ>uRy5EQ&W8eP?z&fKlUqL^ngGtx7>R%7rvHpOM%qP=V2#t|Kp%B;Nn<gQYoUm2DCIz{}enp~)0S<C=Uklf2>U+OGDh_qq)_eB%S7_LIi4qqC?Myol_+T+E;{xsc8M}pSisaJ?La(hJT>lE%HSmc&Y!ghXjAB%1hZh>-S{@1<`DPrB_y}QR0e=^{6P&a=8Iq3b2rFk<d_MCC<+6At-IQVoVBH*=3zkPEoaUhnd?QorF#Uk$%^7FCDJjs$_#1X*y0Q_>OYqou!zSIPwvRkIr+Rrl<REGvF5HKCu0Gkn+Q<CoTn;U)LC0Xts!(m?pg92T>%*DR&h!)<&K5C0hKkRK1^zMf$LCaFBoUas0cS*-JDp++L%F?Zk`iWrrRp({4ox~{ZnCb3XeWYm!PkB-%clZj<BTp~<$#ZIa1G5e2iXvfEhgPLA92P+u{8+^IxbwMHdH84#@Uaf)P7V~gL3qyi5t3Hy4Q=g6F9wym!A*B7I%bLU-bL&de6~c;!oV7tbKV~$0$YWj&Qd;zE@0{!xdzVok+`nXu^Hlqd|u*3&Tg4QeLk9s`kOH8UEH#s*wud&R=Z`zE7CIC+>&Af-v#LVhC!M%+WG4;koAl4~8YPMgc@Sh^{20HfF@$aAO@P4!Z{icU%f@d<KA&3s@gwRNCA}0_7ZzSHB;1aim<)2LwuIHH0DfD1iy`^FgT7P_c9fkUt-T*l&zPpQvKR6XDGhYqyR-I$@F2@z+(sUdnb*ExIoem-I<_^n)pFBlX|J%a&izNwxv7hIR+(dYj{P&#07-rsK>_f?vjC-?}8PdIu&}@>T5END2ET0uV4#ZdvW*`z=Z-Me))2EE3Ch%LO+PgR8xuRTBI0!RfPS86F<F`JTxc4uTnIL9NNJ+uq|nQ81eADGEp(gN+fQK?o$NKFF7rv7N#ry*w`slXv8^iX=4+;!<HiZ%(5TyJN}vwa1_{)W2v=1UQa(_m!Yf&XAA#!J17O-$%gAv;w|l9vQhL-G0gr=KiEv*GlpO!rZFdYDQ8Ui)$nJdG)_aIbY)h_c!09iUsk3&&!*MMje#RH#@6mtej@4Dvkh_t@9DITN&s--%+2?oZ{-L!G1Hs0)5;3{irsQyLQes-eCH~!hL+J_DNRY6S#+syRmlc1mbPHgB;iJqWRU6hyM;mS|scNGN1H&j^6&Yxa7kTl4l1j`T54Rp==y}3jp)3@s+@yo4#^Jcu0pEPmtN*J0EZ#eNfeI8Wi9-me`n;8FU}~-}tU%W<%)6+E6hllvPeyG)5OpE<=F~HDflDpjGfH`2b@;GV9849?(l(o(u}L6_}Q1mO0ZR$_M8GC-dNxY~asCjT_?gr(p=yn_?##Cz2X+5l`+n?L?V%DFTt*iT-MFv}#Cxjz|IEWcUCmxx&M8w;N^#>a0^XutE3gavDx=*}%xB*%~DCVqKXW4K#A`9J1qp{lT7)0YMS@Hg&g`%RPuj4HC`)8Yzk3JrNJWRokYKj5)Lz_Fw@q0wAP6p*aCLd?*v*GlLVTlvN>XRq$5#b)P_=p^MVGhztiZTFy|l*L+GBWH=l3VXm_cCsYgBTL9Dl3x_Y<fYw$wk7WTy+vsN>0j)vp<t76KAS8|DFxpy+k8LDD_G7l~B4%<W>V&j(Q|wOR%h`Tqvuth|Dnd==T<2l|Auskf?9&0x-VS|GT<Wv1wUo@_wc;1&@sv2LbkKVHuQuLS=U0b!j+ZEyXC4QZBu~stT;Sd(>#SW%P;0Oy2dy514n7KBRQOsHFXFWD<7`VxXjJhpYC<aHWPoeB<9XgLH^oUG(ui>8xdeqdW2=*GhKo8W0dJxgj$y;GyIzu-rjApdS)|R+jt^EZ;XqGyMm<zmB%LZ?FtT2p27HX9=lIrCikjs^AlV<mthqzp!vrNL3V<92Btplt&1MH-<o2UokEgZiO4*D0%@_$#RkwwLzzk;CCr{kC(3*U(wvnNa2tAF_91TyqgUK68Kj}acO?q$k!g}suBTS$Jh@3=%i@l6;waYh1KnmlWWj=US2eml#a;h-4$JkD2z9hxg#G)3xPSR2SA8g-%<;a|}Jk31DK#Em$sFTj3C}e<L{Dp#LFg?WExd;jlqOqScB01P4KlkkrCNu_uu;^usrF_lmjh~x?3Dr#TcCs?k?COZL-|AV+RQJ8<;K{1vbO(%Vi*^LWjlvsu@5c0h%JOiG`O02?kQVdpCt!&zJc_1gxi*ds#lHRlFOfbV+H2_?e_x1PyuUDOc$*snTT4)Ybz0ujTB25*?ask5?~q)P6QeBVWUWUvxPExF)TX^IkZvJn9Mu?KRu31ASkPyGRQ4!Bz+E*mL3aCA9n><wps&pWxlvHobQ<6%1p{5ksn@&eu4(mnO%}<X_ABarCtltrsw9a8e2J|)YBDEv)+#D6bRY#pZ)CSjdNNrb2niHX3;0ivKB#eEY+H+F+pO3a9rqgjjLeRR^PV*C0($2D&s}RE=t)GO;3eHK`alRyU?QXi$6BB#^eNmugPTvYNMXZ9%3i~ewi}Outv@O|`YDr@qx}@Tw8f@htd2y<q2fF;owa-?LIj^3>E5_8C^6uw9kUq|fKy8Ne1q*JM2Q)aOa+-;vFp40|J_M+l(TapqC<0<I3t2792(SbN55RS?>Mu}jZ8ExVrqe3Ud*v!h-YB#t_GNg$$&ZWP#jG6-!RW4OagdPWc1O43fpPWX9boCU!Evn8c9J1H=_8&p_?d<35!6M#PObzccUcWECek{y=Vhh(GHMFWJ;nzq?@Ro8aZfvpseBy;?~3m%K&FFMlvw+9z7hAi3BWH0On_PEHJg<D|}QEf_8-uspC%<@-?`;ai0>VV@TZ~`YA9{k|`yb#_o$HL_|ag0$TuH0CxbMsO$gFHKIdo&CgYR+K8-9SwFWoZn}IgQJFi}xqj+uzx2lNH5b=?v+g_d^7k&L!!rfP!*d`S7$JB#Tb;cbtoZMBq;wONG4uEF)S;pHt*md^sdM`#>jxsNlB%D6s(`ZbcicPpLTT({(PE5-EsVH0C8-vwy7qQ2-@8`aRNr>%kIsmh?)y6(Yd3Sc^~aC-+21C1zIwjq+)w3os;=KDYdgosy4~Dc@$g=iGynY=cc0S_DIo%uur{j3(wqr~ufRt{N_8qB-keZO{6lOTF-uzARuPoO>USk~VMZK+^(`d>Qml?kR*Mr#9j6;rdtWXE6sZm|K}al&L?9-7dHJquBN75fFeD+6I4jhOy%okaQjrnS5BW_K?ykLD3J;r;W0c_1?YeIYuC=&5{>=lRwHgD7RqDprr(u{TKA;w3j4`%gK){%Xhk?{q37plcA++jN15{L3L#_%9fVc)?bt-v&RMaxs4&)afZ;-nWcPatHYNvf1iMo!qxC@n?CTgWAIqi`DOvlBFcYvEWT(5_|k(swKkb}smVzm&7CP~r(k|2bkKo-bRnu7?LL9+wGfLP3A5=nzdAR-fph=@o*QczGRblH}CzrC(~1Y6lo!ffwX^d1cs<+HxjD&=0OSdw!r`af|tJ3j}E0iEFe6&#lBkT$<6KqE5apm3peFdG4j*1&ct07sIkbb$*rpo@)_5>=!inLQ}HGo;H2F_X6ldS4QIAj3{Huyr>qms}F2%}^mWbl0chVfNQ_^(hT}yqk7@Q7geI`=nGk$cj{C@*^~w71vy?R>MCJx;Qk$@q^6Gliwu<HUBg98`fn~qZt5?ov}SlI+ddmVHz^~M`DUspY>Nd4(tm@lGo8I71%iq;DwalS#LOanC3HPZv*Wd4{mU=?OC(CBxA3srBa>&lqSFMF2PCO{ga6SLdJH}m+OoIN4g)V!#w$Lx9K+LPA+|^h>_f-@#7`W$y+cT<5N#H95N^|K)~sm0qTDwzR5A9>vz3@cP0bXBDA+a^JW6v2W|(=m1EvjsbFq%*+nL=<vi5!3U-zATJR)s>+YAAyjG&e7YkbeDB<e6;KOKcA16E(QfTGyPY?k#r2u)0?Wzd&o&!`~_b56|URlYZ9hb79|2}Kyt3Bvhhu<vGL3@k`a8MZRK34(im`(^!C995yPel|Da15;fh%q(lD3uS;J<y_e1Q05vyBPMAE2kjc54{b@ni(a+u|~>&X7|iQcb0`7twtYW740tG(Hml`a0-CpAOA@nB}Qx!0#h{gf0$r^HGn$?Db0Ek@HAf7(Nx<fjN|wOy#_O|o%8*09O%AKSX<_3LsaZp=B8q_59>`8KyV!_yG^GnKUo6tw*;8CMPq$qd5zRIo49tPtL;5e>}o71^5LoSkn1YS@7mEkcpx!LS;7bJCq5duXSZc}vy56K*7LvIvT6Q@ZY5rmcwKu);!6T5&mLBPo<QI~@3C0~20*)t&Y0I+U%S>m9|U+W)h3;k^j8ijl!`MHDE18;KO9A@t|g?BlOI~~03`>GHIhUJ$XYTdWK+0-RR%9DC$;E5tu0f<yg534$xy7-lJUuWOYcz>dcPNQl%<?+d-X5-3TDV!GMUVa4H9($?PgNW^o;)ZsXZShsKfgjejNJ_VHq-*fB}#%Snx5)^s<N(@*ar5rMb203}+EJVsUUduz`PVc#zW53}-<|rTnibV-5LdXdCVMI~Yh}pzAHclv9hlD~HTMV=FS=z|2tzd}f67Zfd=;m;jpGD3Av6w8G9_FD3`;zd`qD14KTS5x(-Om5;o++xskI1lk{yM*dz$RXB0>ZglX~Pk(E)IJ=(M6SKNHU?@gIhpdn^e<^9zZRu{ggV&LBhECNz(a7#03{%xANi(NR{S4!M{=f&!t&@$jkU@k}VH&WMNStQq?>%vbe>W9-X?$uyPp`E0h^dP}=VRjuS6#yZELpZvamWDzLoS(m0}WpgJn2eGCe$IE&HqN9@H<uw`A4%K_zE`(UVeXUK$4#kkjiEo1flolG?Gx2yudlY<6x>N7)eF1gVc;vUR#2VTTZI6wTt>?C}oD1nTr$?fk2B4$e%AnBsP%QwlUwPynf5NyEg=*HG9*2=++WXU2^<tEVFe0eAoVW_g;dd<q%}~=;x%O$)QT3N1j!%!w854OXVZQCUr%K_DqNk2z-<|#z~f;*jjymCx^vPEMECJ!Ef0eeGw}Oklnv6g;U?_Lgn$SFu$FUxd>R>garaPKEdR{hl5J3yZI>1qDy>71r)X3^G~+(5D-e~6w*M63n{aWzp7HNbOXc@5vUMN0)x>7;xVg6FAcM0@kwSM#bb)p23eHozq;{m@bcWIiJn6&D&fo2TlJ<z{JCXFa6S$YLp2T@#b)d~;Z+b65e>V;Ffu}dao-Fms(w;)WAY)0Dr63O0~M?ndjFtRYf%FRm4q&lOO6_^2XHGdogy0LDrxBHWK38v2|R&MmP&?(es3ZvVYlYcJC$y>j*FI$<E4ZBr|!!svUMrS<p_EZ*G;&O+X}=j@9rb8ANe{U|5MAPMX0<wzdxg)_FB>H)7kI&xVfX0$Rl#%b8me2cVwbUo=DhX=c0i5Z7p1+aBI8UjV9b>l@28Nz^c+-)QU&K$x+2apZ<Ylk7*QoV@O4^wOD6ER6GB2`0r4Mcf}mWFg9TpEn!iVN!mn--6P&@$8?60VW<3({Aon9Zz}R_x|B^oOck%tJ;`+|hOL7-+Ijmq8zr?4$5{tx6XvjFuFYGsG8(zcN1=7Xj@Tt&+?27-j>P<42=lsZCx)=M3B4plaVG&!@Esu$83oUyET`a#f#;__4Aagg+0&E<0|^Hva-V+(TPDtkvU?}-j+Vb`VBfrF2+YuKn_LoLbgvYl`93^V%7xL@AN$iSoqw|%D}Rfh$<s^%>DZered)}|4A75|%>4U4Ky-}Pu=dQ3zt&4|O}xX+8O@^I%s_&Ct2DVU@psZ1)=j$Fe?cSk{CmETh#D7xrw*G4c7o$0+<XBEC9y;-3#-Mj*-W~2mB<q;AmaZ)%(g~y!SUk(f%Zjip|tY3+hdo09t^F)>F0@IBu`AGa1$MQw{lGXQBZGXkQ7u?;*9}c=rF0N;RdEKO;0Jt)oIfc!q>T8hmnJPKoyF{FHg2NfFR%=<b~SCs%KL`t|>ZOhSQen*YOK7&d&`jK&ipRn^jS!p|p~km*c5Tfhu3mN>1SIk+BXf59DxXxz_J<DveV=yyQc-arA%2$*->i>Z_CSq*Ms)G5LP=VEt`;nIUYDI6oxu@|Xi@eDPw%4=d9U?6>ij0Kn7v*iarO=QjBKHvI%giA2&rjtk~gNWGB;{+|@>G8{yUNyv@|2@V58*UU$XBY1EU3F6b1&58{9QpJL-NQzX0iW~O+#bU~8q#M4(AQWd4x<4yQLHY1Kh$LiN5YJwRGb|KYiWNK!MAB8gJW#~>y(=%@Qd4Bq-Nt+Xp?l?Yz~EiR82OMweYjFQ5$2IU0`QKdIbDq1sDlD@)8JyjtUE7IZZyuQ^()Is<ONJF1ezLEG)UlVhNul7Gx?>!eiUBd!qfL~bQs=BVuyWWYOQ=LREhuMe_n{v!I`Nsgr&?=!&2Z!#bDQ7TG=}zzjq>};b<p@F~&rgc>y&8Ap<W19*~Kb8jsAiW5~IDP8gY80*?+((Atn18`Mv#_#EDyOK?>maxrARB&)Kla-k1d9+HGKE>wBE<*Pn)qlfM{jl|<o{dG$pLzPM~T6;NtI=x<yT1lN=(!KVi4&|({MjJ2t@AjhaU#~g8%2_A9BD65ZS)-RC(I<^>zj~z?I%T8|qkVZ%=yTSHmC|eVcwv|*6mHgP9*3DCh&4+0atKAC{A5$%Jn&uPg6U!?*zMggl=d)g$i%gCRHf&X7IrD5w*tdYu$d{0l%yi4d6;q=XIWI_`EEs_qw#JBBZQSaJlge`z5{mDZ)ho8P@y0o!f9RQtkho>N*ep)IuXWjT996mUm%h}bjy-}x*-u@V4%@_9U5ffWOGYzX<6wktx7owKXj|9r7u@Knp#QsVF6jqfJXU@{o&~w>2xB`N0ToSiJBCNpy<;5Uz_$@5G9{pPUL2Lc}1Cg_v$WMC?4_Y&8OvGKocTQYxAM#bhJt;@8*6qz})N6h&MxFWG<MR0OCNXMA3Mxdvf_;k^8|g3k_&+K_L(i_HRH2^QF_bwQB_a>Z+u5f}SbDfqdD>lFi&O*;G{Y^mzDsP+$rrgUF>K?NTBa(0vpP#)O_qQL=z3;Zu=$Q51mC;Y*xLAibhXB+gJed=U&7UM`9F<b#?I^ZU{9`fezXVr@nhu7YF4%}v^jnqw59gm46-1we%~ozYsR(Z>|UZEwQE#aFG*8B+V*IGF1N<#YUJX;Xam|HqCl{c`D*pAkkVRfb-q&4&Ki(4mJpAE?A7B`oDqF2%!9KnSyJU<rssA{&TAKHw&FbX-`prn)a5kB-ZQgi$<E1PTWc3J`<{#6YkFyUmL^$^r@n&6$d#vg-9RO|f_u4Lif5+;lfAz}{`nFN@qRaj?#~JS{t4WpN(nUo~EepO=&{uLyc6RH#(<dOX;@uTj>kl!DxdiU<q$kW!dXALV)-Uv0O;6qDbJS!gsVl14w$(6E$jyry3=!qTksMNCWz{kaGq!uM~&2MVX7<8EA8pQO6g#|EA6W9pA7GC?O}LFQ)IJ)Q~I-P^BMU&Mv1BPIDFJ;~fsyr2seh;&6Hxw(>!1O)q&8kvkpBw`V~rs?uVM#eiwx%(`)?mJ{3*nOXMKphaMd9r4zGi5a1j|*F3;a+%3ZMhwbeG?Ffl9+^8R#h%fnPrVT@6Tz*9L5<@nU&42GRkuN$!O4ZGyK3AA4pQ+x(b?xYGT6jn3(Wru7bkgCf;TI=P={OT~2fTv0#EtC86eqZhl=5gCy7cq%*7UyF8&n8i{mqeIZ>q4O3x^HRc-ga9DLg%oS8{tqqt8nyZ+yJS-23MK4`3T`=Ye7j#q=dQ^N^8{EigT3Vi$F)2faiVCX2a6_RGSJ!=DjwKc>(&$+vp5bEHRBbhn$K_e7yrP}bFFPl!AIR=Ap|n*7uZT%~an(nYM!lixTr8$;)hWRlGeEec3J4Vj2=H;nNvlISw%4N=%D>^?3=p~kLSul?-gYWWGetL*H&c}c&hO3bhS!GkH|xW|Uq_>%z`}B|fAjVHT3ga4FFM~tSmuUEt}Gde%v;pLnU6Dh9Pfd8;*9#6!@-V$7|H{KX$~<L)3qs|#>*MGE^UCsp6;DxjB#MMX^x{=;@Zu;*Ao2^dV8jedRa)HFjy9PI-z_^-FwP--*=3>%ZCw^8z+uYzUA_gZaJ+iDPi~L*5b&>sJJtkN@a<YGjwB^uH_(X*OP=?>5{S^1gezkl*%u2$&gP?E^W{EmbR=sxSS8^qtm^G3ch?R)OTXcQ9LEjhcF4Fv{Uv^%8Zy7?Vr|@(b?}Hlx_3>qDmC#VzCk{^#b*DpB=g45T4<yBWFBZp#(LI@BS`00*l8Uoned)>5H$rzet~i(W-y7jCR8L(Zcw$X(#^o{y^5U!;e&T0Roxg4s{THNFQbOZU0eWq*_MmZAR+SiW5tY5A*_JZw`&jdzO;LVgX-*ieqs&jbbqEb-a#}qd$cnT3$|wgD3w3M5Q)HJupnEQ07JB!`GOi1SeB}m^IR`{q-@3qfgqCa=fm~K7}dF=Y6%w5jMZ&jz~nh<juJmN|D5PFxBLo&Z}%yR52PBiARAt6#~rH{AX@V8qH=HEfh3Kl0~Bow&IesCv}aM@!jgQ8{0mUuF+%`eLBANk5ST0J9SdUv8IN2h;Z=0^~OdesU%mNlV0i%n)(IMn$Vm7n-vsWYoUurYi(8wl^LzIhza^I#)^js5fJ@;GdOq`>QWAq{O0#+aCOjtR|P36TK}qp^DTUrdL)CEf%MuQq1n4b-g12|V(`w*?JP)H57eY#Dii=pM7tpr5e(9BhI!=fsG=N3)u^I^p9Ja$(H@=$LZE>L*OU~-`hM}xr;@T*dVI$lKcmYz(MqT0X)dP#mHp8}@;(g(Uc+$2Tuq}t4GXuZtf==Wzw<Qo^RFqe0{`REsaGW1_z*3vEN#8)Km32iZH4gTsap?ua;+}uKS+pqSxP^p*ji&>4r4@wv}Jr+A*_(+w3bpMDs+yH2#9waH9jCHtAnh{ONkk;t7WCv*V%vdjFpI{k^_rAVP2=hn(1jMJd1{fcFF<fzyXOAiJp$v6UPaZv85Tynt$E_LYwxd14H^Q;z00D?43BC(t+x!VrV10Ou~*G!w4|aSuc0720t1EFDzh$|1{1=pZf(#Nde?;?q{>Po~bc&JS@Jjpy-UBA)}zUkw*Hd{pC5iAUT&L2**1qJ&<U=4_cxx$Mn=KFinBQLIrXSau-yw#cYw}=x(?@Sx0uWQpdxSB~yj;MNgA9eRQb#-i*^Jc_JN|SPu8o92FQiqqEZMWER;+#03)%KuVVj|Hwtn97m)Q-H=Gx#%PpzH1tTrd)!5qc`P8Vh|>@o7HPz35$2La5F>X-q|0p`k~?v}===XrH9v;fD>q^Ysf82D$!_#fMXSPKFtjP{U17S5r1%<IhimvsgGJz3VJ3~0Q5Pg4idNSeX{yQ^Z7NNLITB`yK>hOwH{&XHqzD;)x0++cxlu#EhIS3~jy@jBAGrtPb1<s@Ek>F<8fg&8_iQC4(NK+4q1j@wh%}X`LQhDTau+021zqCdL=*|4M-VN7m`Ec{1QAeLf;8$&!dNCY)QRt#LmfpS4kFQ|Flb$jPWEQou42n!Q>eyJjC5j+1sD@zaPUtii6oc?-O>elp2kx`S5Zt!V1V3v5wXztybuWt5GJUMP^(&|%CZOmG7RrsSX>Ab5xOFQfnwoSKt943DeTkTA@??xnRp^{EmZDx_}rFpfDRBPkPAVf@tPDXG4NAL8wt?y0pg0NK;XOdKAleJIHQb!*EoUq009_qfa(4qZIi%N4Y0vaXmL^mbOI{iA2-;*oS*=pjKqB303+i77T{V!s~}-gv|4}(v`9-p3+*e`gH@{m2Sh;F27#O%Y3zb+Gma>@^syOG0EL%5QM)@ZLF1^j40I$iMQ*puh@Ox5lpTQuNz@V4rG!L<Ld@<9mqe7HP)U)1s5YX?YQcpHe$7fmL`6cx%EP3k_+YIE1yZgDDz8c{oDxER`>vmUA5csPO=+J_XuUcpx`dZ>rx3;%<0Uad9hzwE1-(Dc`gQul42?#$^CP75?c0Y35EDu|r&9?jh1ZSMrMzUc_v<z5!%6SuR@y0Hg>*iR(eJ!ox`fnvy;9N`rHt{a?(w>yh0*I<I3ca`p<_6POMgnI{R%zOcUfQl<<KRC5Yl;Z{LfnLjPF;y>WodRt#s0dSG{1}z_1hJs-JqfU-0dmHO^|~wEnVAYbSg-tCh4ux3(h~kvgsPsu{{dvqb_XG62g1Fu<5grZ@OG#mGZb3*S*yjn)Cu*P3f_bS&9XT<U*+Lmp;o%rT=u|MIk2lhEmOn4+%3^d<)<tw9U=23M*#9(U^Q3vP_VWAc19BMQ4TjFQl$dr`O6cM7gdyQ5iBehD&^lT-qb&gXWx(<!m+i@`$oB@_3#ZIOUgnrDY6(&@C41!*08U&n$wYILm=iA+6lX<3%t#%M4ogT$>2^D+m_qpar4yVN!=$Rufe8z3xE7Un^k!Qel)G;t_9x+Q3ELVUqQPmJ;TsC8mtNHOhws0@r{&c~Vu!z_?>2IC}T+Q=-hDH~^!xtno1GGwTzX!maD=nd2b2~b95@9Gc?QZ6$`qq7NHWb(5o;eK4QEX%SI1uMd9O<L!=j^p+YjVX&m7|9KB+`_qdr=?qgx|}*O;X#Co3KJwmP+aH=6id1!JT=Q_*#WMBs8qPADH;F>06+t?KmZsV5l95`XgC&1qAbreKUBgA6ABOo)JP>5h<FHs8Al*tM3E5~AOHpc002JDU^Kp1VM>pL7twob3YS?#Ad`M;k=9InJn=sWn5#usuRS+mU=bs~Cbk)Id{lk>l)}zbg}rB(WM*rb{quhglY=*+ZAK^Z(fGGBlMOlO%QpbdkHPb88N~Wx_{*oLCZlJZ6CVf7mBW|h<q%n>oeDCb;*{yo-n2*M$@kWRF$pOod#hc2J>qxOZPhhd34h|r-#jlO<m#O0IEz=!?40<{A|ei_Jt#1MY*79%NFd=#lVQ8P*@Tx7R9ZXPIg(J;h~v1Z$qQ%f>7Bj<DuvUQmtCMBs#_HhnK1stGg|iR?4$oCG@WGiKklEvgTZf~d36!rz$gZaIbOXa69!V6u?~_eLPL^!cl}U_Jie|Oor3z3yTRE1ounXZ+q~Fjk!0go1CY8$v9dFE=?tzYn|;T-xTVk1;)t|(KkD>Eq!!IOvrrhWDI{KB?8$g^s}VQOGhqC2+%jDKhARIQw!iP~j%}r>=Z3>t%E4sKGMloZOW`vT8v9v4LZS}Oe9ilo7M@DC41ZQof?n%qP}}!{RKtM1ma@_z-v149n%r8nhQLr0H94jMus{wNwKUR)^Aw*sAs~&!C$%!O`loDYkgO|3l%DU5tL*F*?<`mjaBRWx@?7choLHDr1c=?|;#nyH8@jU;ZqmvYHdokd@p734yKq&>6z8;q^#gk#5MU9X9c6i#C`xY2{lN1T4WW^PCaa@eDv*@oHO(fST<>8eGFfA;*<}BOI-ohvo99wi4@7Y~-Fxzm?+CKEF~mX+y<WWU)ntSz4K@QUyv6Do^s4vch5}-P9JY$g95kb+>OIYc%zjZ->c#PGba<((Akssk{~r$A{G6=Ldb(o`SZ0`I3c%fMGKFifRzdMS%(v>f6$D{*Zxf#fqm?qvGpwK=fPAW`(J(q8f4J)>0CB?h44VQ9y_+na<5qH`dpesWExBkZTarXsfq=6V-Z3fO)wZfl41*=q(J)9Z52He}yK!eypA>Dy2BQQLzQ8HpEov;?<=pq5&)h8T7lOYk1$|lhUp+;h@*#EJf+jYTS98t}I2iqE>)`V8ZR^F)WOemvlY-aZ&dzP3QH7lPD}DF=qKNq>4KL+x7*1@ezzdBa(yQ#9tN4pG#!SNKa}yO+yS)$uiz}HEmgp-32I_7eQX#KL=wu`<Q*H%2wRodn4Y0!Bu*Nl9h_|+f0k&dbM`L_+>e4H4cuwcZ@gDhGPRmMUi|Z8$r4C<BP^4bZ;(-TFjG+KP>I=V5e*ok@pgEX7X$M!@wdo07+lx?-2<Ksf-p(bE9S5MGen!h8bxiGb7lwm*g@i-fZ74opOfPmI(A>fzi<6Yks#6S_eE+eL;!=fh31Fjk1&|$jVY;zqjF{T=o2uTQH$h%WV7~F|PM!O7sC+tRPVSguVMbCUf-K2bAjbDcas=|=r>@BHoX@FZ0?myBP2d<>9&uWVP(Wko1QiQDqJgilih4`pSTS6)y*@}ie}WC26z!3sM0ebON=y;BC4$(Vjx-E>H^BIu%ViQ8c1GsbCq@%r-wAA-IG=GBJm6Q<VK3)>37g3T$QcjFhbYg<2=wM@4Z4!xk;H=+=kj5sXm+gocj;{mCU?8KLFPUWV#{oIiB0{%Z3}c)lvsJ{6bU5QJVVx-mBI1LXB-y0&Wc+vx#)vwtkxKaE!_}Ll^Q80-A_R8jy9`g5P-;`v?8`-xdJ3*qu8@H6Rj<zo`k#Bil-AFw%#R+#?dmL8;!uimkn(W^6ygXa2}CwI(Wj&@dJk}{}6Q0SbTNJ?Z#JU4E+-|=7%ktd9N!ATZks#0klv3q~^h}9)fQ{`;mQ!D$y^Z`OJ0WD}7I0Z);C*D8?lL_5NWlt4j6@-+u9#?d;Q%<gXx0i{Hq2>N}&al>DnoBpIfjI9D~(4EXZ9jL*Z+J^&d^ZbFCkIAFu}<?i(d$yNnD!iz;OUP?b9G<>FW`ss|cjPl~?xe$MhLM-SPl)W~kQ4QftMwHRxcdbN^^h)Xir~MSixk#lt-(dBNppBDw4Qr5GDtcitn;RW;?L{#lR$WHPFC$X-lXLjG=dN&k^wNep8x&C9U%MCY)kGi!t0~wBjM#%oq>=nNa1sF$CI>3qfF;SuEet@QcsTk~4)3OEsD2>7(CV!1UK#r2N$UpS0GnMmM>XphZ)%G^|8p0PnqJCXYIYsjZ!=*@pu%>K-OXd}Qec7Qq;fzZ=N3&kcQT(6Cf)Lw30;?VMuvnVi$N1wprjm7?Hh(nLTNcEAB-1!c{Vdr`@P}hHuzC2c*-d%skWTtY@mjv+#OD2c7AjyBF4A#JTGw+Cj?MHI6KHLwy0eN1X5D=qX5JQ3LfZaP7ALZnv+YpzbfgXxJ{5S<6#`zXVb#9I}*i7=`|V!A-kkyhoZ$^w9XOg_p4#3RG%|1%1l|YeJyvk#;n<H*c^hR#gyYqY?oZL1VYQeG{)WZ{+g!`-hxKic6zCJ73fe^$hF_KXBYc#r%)Wptlo^+Db3hfVn9WgXgb<@kwD(AbB8Y8NJXfPIQXiP(NHlW{4l)Yd$V5c?9CGgG4S=RD@;cC=7?utcWDfmFeUXO8nhpzhq~FM*xkSXkek@9RQPGgw8)saS`D*hQk%u1Ie3>I><8nL>HR*WsqF7ALByRG%#`gGMJ&)S5K27u7GK>afy*XRND{@lGZh1;J?sY-Z7BxJawvkg9{6CBt8oxUZFYq#&f2lJ(|{TV{B@H1D8oLWI6h(?E;?4n$Tv0gAgWLJ`xtLb`k9rQ4^mRGPz-@s@_;<Pc$p0}+^h=}+zEytWTf4KtW_JF359%V&I?QOCgZpz+!~xTgvvB8*6j)Di=O8F7V*WxQH%;0icftH$oLX48=>Af+$!N?C7jHbvp&6I48}_l(ezNTW*xTQS*mH^Fg9c3P^dr_o17sj*+AxSh_{+4rE`V7hp4UydJrlJW^S;!&VN7qI_myG6B9)kyIm`4yCE9F;uqp%vI9MU!)5627x&;>HW$7^$-1hz%IiW*S&JeJ;zT|w8f{9DBlSu{`r!62kwXozJeeydFG_G&$`Ef_^NeYhR0{GC2WgJ+V5GEE=z~E2kZ&zPe7(5USH!pOd@5RBV4ZHnjO!>eAXY>|4V(<CqPLMH?>djhb+p`Nsii-~AU^uqi$OU6N;uB@O&K;h>oVX)`!S&n<2RK$$84QU3))bLf0l5Ji98r522~F3oYTSpDx$QZ*u#8#BKwBOI<Beo@b(an>Wc7?II3w7(~u{9v9a;8KkTY3CIShMTXaQ1cCIHDP*{h>p6q&Je2MY6^NVe-&#3DiYDkEk#3$Q$C9%Ol<L|Q3C+rnB8sGNXw$QYn7JwBkUAkgUqv+yI@(i0s5Lc|kx5b++S-jJI75keO5AINflL<H?F7_qqL4IJbPjMq5R|^MRR6l4s*C)h?4W?_fXKAuie7Rai#Jg-HaG$R?;i;(r2B>XuBp{uO1Q->@jxndy(mk`WQpA|QnlkAy3Ae2$`t__zpG^@Cfs+fq9_<~OcIxQ1oPT7cd@DD2)2~oyQ6p7}zLqe9re2#o+4~wIe274D^scQILjqUe%bK$5JX4}+N(UEc=&}iqrj{fFf5VoUDU~}NLfpO{*MlT$F`wkWujXQ%av|4d5oxT5@7!ikeu={og&0*EG-UUGjagsXS948WQR|X#=O&|nL^T|HmaIADm?*?Q6VV{wDP|8kU8%0?sL=3qU-+Tsf;B8&z+Vv(n-2OyGJpTE96jK<K(BK<!z!j^?f)zLO)ewm;1aYTR0pWa)-+pJwRfcu?`Cj!W{)=8PK4djc(--4h|sl+b3pbY1}ZQt!1S$~XPE#)h^f!q7_ND^2m|ZHSXfn|w^D`x(sBizsB|rZbkZ8Lgf|0*Gr%lk066e_jf)1E!8nCT`-?WGQ!F_B-m^<Zu;(`Jc0ogOz?iJjbos+mduE2rm>h#0HE?_Yu-<))&})z$i=1_af4JW%v{Qfj!aJ<Hm6?wO{R|M}U<V2%7Ebq48e>yv09uWHb1wGqwM7SH?!5lMq@8yK;tfP|nVgV|_5J3+f+t{bVLe=Z9JAoozh{7iOv>+}M<w87bXnHZtQbw$G>X~%j00E|Bc*R!BCglAwLImB$=E(93;d_3x9HiPdPdpWPds*AOLE5KwYkm6gamL?b|T=M45CQ$Z>A&#RyNFk4D^^&b*;YJ3>f%S4944Xa*JG}!^g9|Yq7zy$()1T0)RIHx~tP<ueja!l5g>3p7Cu>#(A*{f1a&#*aj7y>I!$fv0<XNGXu#M7m9Qs{AI23nb$Yk<&5knz@~H$j{(Emu>GoW%!rU_I|8asd2xpI*rIq|Mw2Vl7u|zpU)`)$q>QKNvs<#;T(?Eg`2<J?hXZ*;-(c<IPM4Q^|CpI#{EY#t{tK+R>Sp_0g6md2K_bRAvnJa0C4lM@$L7!*8eTyzEA82=<T$2ty@8PjxLmRi0|{cy<K`$biA(z|tuf0BK8FJsoOjkv?&SC<i8P6Z00+*7%MWv=A`QDKD=Dxdyy%IRJ48-W4aIetRkauz7iuWA2FjW$j*2My5M5!irUY<#^1$A^qFLbE0M@A8nS}3&GJYGg`JvMWxg}8Qv`9k8mrvZ<s8wcpH~rj<Z3os~@r5(rJ{$I*=f_Zp-A#DdT9{49NF#Y<TQmoHc;V^u<??b=sMxnA2M_M`TO5K9BWnj)HBm(q%>DFX$#s=<eOt#Sgx(y=D}b~QutsNWG^YMqAJm9<P(!+6)9f2vNE=lZ`PiTAB66e_`s6H>26Za~*Qp#wzd%}n?3`}n!AoeC#w}3aOj5@kyCG&8%lJgiIxRi;!eO;ea%Tlz9GWH%?wyG1{s)}bEQZ4LFesc`TzbaG1Cpi?bxdGQ9hnUcn%U3}0C<upLX{LZ9os;774BjomgyrrB!kSFBXme~q)$FusiUA2mJpPdP;)Jy|NA6v9b$xqW<>JM(o~cbN%^#+4MbVAwv`aQV$TSR1(Cf1&u@lB2E+5Lb>c&spgaXSKnxa0Hyyb`YZ9F^4n~;MJlPyF<jVJ_e~qSv=M=n#PMj=T@<9YCgd<T@k3Sb4`eY!liBhNx`SYww<D;(#NS0{4n;T@cZ<Y-&Hp)i@o`Fy>&N~#I)lB3Cs$)2?+`*iG;1{A3npjX$Ic8JvV{RKHFcC)XOqeeQW4?|ZbIC(zK|sC?__}Z*D4S?Oz*23qj*1I2GDVfvy&1({@jx5YZvgVd?JPZbaVam;@|EhkIkHydgg!+(-m6Hd0&Jk=Z3bv9^G}npsD=y6QMsM^#}2TLcG^Ygwyqv-7!~gBnhD%3mEG#bS=6Q5XnGt_YfZo-G70Q(pn)x($qFtUPI$wNgl?C1ni#C6Cg4>9S<Q>jBS44XC7_h^j43=L{eD?Pj~rwx2}clPcyHoBBni+u6-vDU=~Cs;&i`kC!S3}HH0a$LDy2UdL~0n+aVPUc{O6B?67FMUdjZ|yV*rW>$WxN8k0|5n_{EBo%(m0eHY=pbkwMc9u=$|`j>R}_G~YsK<X2c{e)-McGm))s$FG^ytvX$&Y2S7d#DcB2E?%k=<208|3X9y3yuJmRJUyZw8$8VHlya#c53zB-?6!6lT?=nPc)=U9XEeCv5W()4l{zGWCN>yv6^$3MeT}NmOG(hmwbUY=s$g1WSK8l!`;y#QyB-F1%an{Uay-#ITGVx^Y3^iG^m1W;_9r^O>IIaU%XiLod+s@RSsOao#g%!TAQ)za!~~YGU=`mBEJH{ad8-SQNt~P|TdZ8YC!YMyo2AU+<kEHkLRo2#7+Or$B_bA$WM3g?`qDQZaq;&iga<yyFOFU~zkl3$@Sd`E1kqAVy-=*lp5@~reH>y*uY`cg@wnkf-9uw4dP`eRMzLr*jkDm1m>(cdhRc>(pox&K6e_+ETnFIoL@hHawm4dFfP`m5R)bBp&s3imEDU^{jD~e5UvZ@X+CgN2j53@hu&b7*0-RwkLRG|ZDuDaIH2pZ)rfFD{AIv5fxpVL2!Fh}10`1zckfkZ?iSjdNFd<$OP~;;yiS-_hVvK2{Qo7`^Y{;eCg|EQ8SF*<$+al3*u$^`G+lqw(ORJ42rc@9;NGJE4pOUWr1$8~0q0iW|(>UlCV{wnMmj&?rX-sdP{<33$Z)B3k_`%TALiLYS51Y4!uPv?=4C6`?3=4#w3isp%$f)sC#{^{6e-MA=Nbr3AuySn{agR5FrK_@|ihHF--+tqAK>$@176SAQg@{>VvrjSjMtN~&O$8qji#xiJUE7w%S`+++&FU}`QaUoP?7tm$0;PTJr9YA(@Z&Gy4UPq*?gT+9p}@nCL@Bm}2{A)pU#wgB*3|;!1`jDb9+>pYFn&##hz)7@`AVVhMTnDDrjzq;ortxfDR(t~Ych-qy%7%Tu+j(l#8`gvUdUDnF_D9jYUff~uuVab2r!Z1jE=V>jjBpJAa?WmBHDz7hw(iaizgKC=)mM?HODx&$Hp-r)&?qhz)$f*-5b{aJq~~5pmCuWnc~(fr^P}gyGBx+`4fJ*0=xR~K@!%)$n{DQsq$sGZ9du_qk`^fg1BJb^^%OBQG&FzSVseN=blkqe<Ua|-hFhMLk*+2(8WHg+J!KY=Mx6IV`Y13v#qcd7?u!8n@FA)w&GAJ4!Zs7RjwEJvfAE_6FNBcVPZ)+_}fJ1OyiXPRQjmI2_f8DK?vt;8I>xy|EfdD6(_@c$(s+cf3Ly^!llt#I_MTS0@Z(2?N#LV%YMc6SqUjcQY4;;vP?)OR0CC6AIO;fS(E83Jy(7=+%NJ_1vnO>vrbP2W(I&f`ER@4CmhfjX_YTGu4))^lqP{3OYTWispM$NKrSFOZEQ2WVfDIT*IH!YCxML^1+8Vy8fR-7dD4s<XAfaf3%8j-_W&j!ox?bmhW}u4m7%{<wvP^!pwK_5F6>?zgnn5WL5voAz8yi?xL%1scMi-)>kNP5a?Uy~r_Y>|vRe_tp0<2KlyAn=PWO~xQAPr=Z^3X`<w?;W97+3?j)m}0c(9e^jO>Y>8)uUux0O#^$%D6x6Vg(>`F8QSW#K;9*vEUL`>Hp>oCaMaD0T}jBqJQ>{^YO&q;lHD<s>|y$9)t1;idlYOeh-T76ki_IjaK;<bOM>?tMcy%B8lcQpX`guhW`N=zDHY-JLooXE5ucN`x<FSib=Q!bvLNl`3PgV`I^m@-N_QiiLKMZB?ppmfI0UL+qdd#5Z_zp3V!m9@b0F`BoG1gs~1~v##EXQ48?d`8*A1+31ivi&9BOo%LJ?2BA(8p)njrA~CLg+Y+e+v1h+ZAkKV2(86d7<tBGZAfqQYwc+Oko>6Oc8sjM#^OcJi^0Q7I;4&H<(;0;ze7~$6Eyvo=8~0M^OHp;r`uwClX|$gmP*7s8{xrNtj|Pd=X6*&@xx(v?g|B9P*f9lyGfbr`uG8db95D0V(hnRmpL>w$ZEPTfGY8?eMc#Lim40gsyv)K1p>6$|N}dH8lHDh(o*V-!=BFLV6(SZphVl~45?16t_AFtpUa8}4kXqzo@@u01<%-)z;hOU}yY=xOT9h|B_%+<9aB7F?m1DNm(DL+wki0CsxCId|P=CNVGP_#|9s_Za!G?m}X%p?gTG|LKDe`0kGb>nwaNdXtC$N4=*%oQ*2nk?HN4%2-MEoB$0ZQDqX}jTRH2Pi7FIV>)WMAROSK)1;+&cWbb-1_@FU!uXD*lHa^LhytBnjoEnG?oS5IX@!3a%d~+QxS8-ErG$q08=&X)BV>k_phU1cc_-Y_ALAcUA~I2hIoShhw9klE$@D(y>zgUlf4Yw8amx#HOG*>zl+@^28|G6+|iPd4y~~0NkR7U<mbi9d+4`luV!G3CqY+SgY)Ad8B1ul{&yCd+c!5&DW*!WUP9w)OxDuW-q9)!n?vOG`Y|v_%jy!2yZN3C7q{Mif8`Y_;1To-WLT2byyHZS5W*AAfQw)2zql+iv}?iO-`(7yeDYrkr)e+lQ9H8%)9>dm2O5KmEMqye(#=PB_fK`E`WX|J`XMcxi+Y+%un47;7WZQ>aYGvly`Yi*XDl+yFm-F+)i@r1GWf)q?bex-TfAmAJaGzhBvMe#%2uQ%#G^Y2b4}2*dZwsIKT8L9bNTe6Lyt+3x{qob(@)+_e-b%FDB)^0rfM~i3N<6-`PFYI(REX1HAISSAgnZ?5Aq?-R^6L4?(OU$=I?p&+UQ1tA4=7xbef0k6rk?Ou>P2rLP!Ki3OK5bkH68Dud-?q5<q_wKcU;3GobiCeVaWVL-L79YTpqfP4#9P8S{<d#gZ;Uph*Oo9+L@)Y$dRW7_Vc9|TCWBqnmM!5NjF=XLqcp+fQ)YYF#fUt1n)mPoD~By^3w4o6!)ygn__;!HXM9-(T5gc>2BUcSs@-5l?^S`6(E#Hf{sIy@AT&lq>ez{{JbIsH`YGa~d@J$}SJjKOKzL_JJQR8mqngW6Yi?rj`l@!ks}nJC{AXiRP0BeH+YqY|jtzi4mR&F{7i!2t{m5qiJv)jPMBIbVzz*8#rRZ`X;@9UW7qYt#A{F4cP8y4x_~emAYzN84$hpi`}CB)bs#iDOS%#ekdX`C}hFf#Y7mcsl+7t8;NJyoZG%V7P<qlM(Y<2CN4vbQ@qrd0gb=|E{pJzHWV?JqM}Xo>4f;P8#la!aZ}ol@`7BL4q!81KP+fl8}Igtzp99{K=99iVQ#1f~8If*L@>_JvBRfByoE@2M&eGKR1!jK_{BPUfEa9fYZMhU~LP7M?n-G)>Fbxtc`~7lzKPh%;nraxYgYJ57<iBA%Q&GQ_}sVV#VsmfS*6gSA%Z_H*^q7(RpvmDeX=}JM#&(n(z$lW;@fS6`{`tI*w>MA%re`yK3MrqJY=vRfr1<1&vn`{Av_oTvTjgop*Q;#KA<R#U;%;cJ3?F);bX92Hpd59Dy3~NxKPhuwh$@@1u_~_ti4~A)%rxB@@y2L~rX?M}^+{D_DF}HX~(2Ke7I>#A;3Z+f@^eiGdb^JQ94%U-^lh)fn>k;IJ2ErB6pDV=8PDqq)}5T3LO)NG*_2NP9mw4?VOQt{8f9vjxkX&+#}*Fb-#-k>1|D>(Xl)1(S|aXOSmk#mdulZzQjwRS`9#3abVoUS=?hmE<DNeWnH<)}Ntu?rhX=IZbm2ZV0_VVE`OIyoI9ATwPSM8+6O=6@#@2I2i)sYL5DG_$GJHe~`a<hj&7~;X0puqifBG+qGC!)uf|RONc)p#-RIf`83XK!9|%?Q8jop`{v`6d{{y=Yu5%U<;=_%LGRsT>v`zdYSCDMajr|MR;(aGr^yOd`0GRlCTl5h;L6pZ0ed@N4XOA?l>v=6kzYV6EA^->@rj}Y|5mvLTsFLU({qi*I57b~O+mHZ64NR;Ki6my4x+v#QxT4ubJfu~FA@f%e4Yi{9T*8Dh&51Ll@aeJ!c2N?FkWRinJN`3xd}H(8K$h$33K50k@Ci`ZiT<$#iIFbs0|NY?G(~_?Igg3B;TI$N+IcikzqiPm~X|Yt<9YY(eIH^;j~3O8TvU_?pIhShA*;0qj#a;(y5FAB3d=4)So)1TL%=kitG`TN%|XGo@K(7%qSDFCKm5jTIJp(s|_<8?b`@zk7=xu9wFF}a}P-6ueM8?7^D+2p;l#Ijlk20W4D`6fP&F+k6zMlcE*iSH$Xz(Xf?2-QlDDVgxBN5ImrmHLWW~EB~7&ufv8wo5Jxo-^}4{?Bl(Mph5>~#sbYfsd4|Z^Vh^EP4dE|g7($V2STxmxFIO0oXb^*58+szt^Wj2F8_W~V#)F7PBDcdZY!}7~s~~bF)<P<F0~8W-0oXbOiB%e;vOAQ7{3urx>XOkPw)`6`*^bZc8-^G2t^g%|FQ)|AkHD159_{E1FvdX?stvBNo5Vh$P1T@}Vvo@v)g}`}Xof!7QP;EiS+8M~=fvRS>tO>K%QIK+yXFUJr0^8E@`3Ceol`XrZKlI2b)B9w9i-odx0X;Ck;I0V9-|F$K^am`@bsp^zJ`F@VHyxL2%H<*4q!%zXUFfP5A`gf?P4pVrBH}wNU{M@2pk}dMlLz0AcLTj#Kxm%9m#kXvfxo~4|K96@rC7)$wDSo?vD}O>A!&YP$W>~y<kj3@u2^bZ&1fO<N|$dkglsA;&8RFvbmn|c<Oz|{wAsM6i=Bof^7+j?8zo~&dpK|?@T~DAi)dpFg`67BJjA@ZG(0MhT!fk?XVnRXYeXpq%&*2xAB|T<L%#hHe5g0K(<lp%;^>U=5?Z|59%V=XF;C0Y1YeoSJ-Lolhz%nO&G3A6E1Rx<wbaIC6)K7{q)4<>!LgsX1mH$5o~B7V3i%|y{QxH2<o=dGYy{e{X%9}W!`oZ?MSE<aC&HA3G!fqzxv;{ATYtsuAiRWgOfKYQBDn0SK?D}JfpYf9Wt??7EZmM$;*Lw<OUHDMhn+o_gw?7zHo8i=eyTU8q8qh)HOp&t5=U}AW3(dlUIn{MFO08J`R-qr^lXz>^ZDw%iQWFyh2^A40o0g<%@<99rK_=Li@2%r!#z8v#oXtb<x)+2kLn8{%E)VSa1uHn*DrQs1%5@oif_@9?0~5mV|@BLiSq|CRcBTNZ9%z>9eJH5K_aqZP3IJ2Kcwj7$`2t9FT{!wJ;^?NKSSHs}7iYJ!ft14c#-#Y$xmZC)Jn`OFi5L(OfG7b}g&7t}Z0JJNcMsWzNo}1`G^<3u2h<EO%v33-xUiFCoE&shT#@g-n)^0AZ*DJgtEMWB0G4ObDbLj(3`Fy_Y*(rW2@7nJo)@nJWsPgx#!tfl<7;9f=a&07Pb02$~Pv$ta!KM7b){l*Lq}dwHwy7aV;`N`|kVb|_M&E)N@Go^hI<AvUWAHAlv`diV|j_KxSJVzBWov8xu?Lq2XKLC;x;fstAq&*(N-Wyi5g5fZjZ<zpe!0sWE}#m^oO8=DDpfuFHX`!%b$iO3Mm?D*%2;F2Vtyplzwi2c<k@>^=ENY#JX1ybmnd#>F2G|_Ly91%5XCGT%k8!8{|d;IXDuN;Pt=6I`(bj&7FwRku}97oKO)<8mc03gYiE*yXe@4c}hF?8UjVuU7tIO4FU!TcjVLGc8b6AC`w<h|H}^?(WaGDXmDfTjB>IYhY<QoCQgcrgxEJ}A0-%qi86!%o7VR-i5vk`FWhYCI*?e;b4e`+Fh{J}zC+*QOmGq|;-7QGElvsDkh=uzXg&-cwx8BI+J%v>7<wf{znk19u`YsT%0c{YxP6=?kJs%G^3H0C*yydOcs>ot91h4`$mS2~l_t`kV{ZquE7J7A1D%ktEE{j`Va)dixBcuk60R4#7Qs=u(Qd3PYJcb7N7Ar6UDmY->#|velm<VL<*Ck*fx!w{}ZFb84{ok!<Wnru8|V9i+<CrG4q9pKAR+L{x*C;}>O6D^>*QhJp`LWUQ=;LkwN4sOg)z{BB^BishEW$xwSj>bZo-srZn`p+^W_AfNe})Lb-)$=sG_`<35kvTi+3mV+WOcI6|cj1%>Xs5xK+C&&(!Ws9izz(v&Fh-7D%I&wv2QY%dr-KpG(TW{L!Y#O0ELNYn5?t2Nm6K2q_T+sVl588`_{s3km({Ne88ET4qxVyyCWdA$`u)CxK2(EJoKB$htQ?eS)AZX&y!|)WI#|H<e@D%C25QQYfciVa;mE4~YKf05^enD5Zgjx_zFde_M?EOZ+E&49lBT^j`uK@u)p@~AAfoLPwq4(K_K1p=6bk2N>^9LjZfOd|cQGi3tG^_POr=CU+*yMO}iur;Jc6-vmgCnJMkNI2ZsMlZQ$;4W25yZ<0hfxCry>R+ICnx<@E%Q|%1+~ioot^CB>#@$p7l{tjYUFFMnnWh$U#AFSxXzV?PQB=z{i5E;;Uf%B`{+SYv-Us(aJO;TT*<KQ?L_f}t4>C6;r&=#XkYE1ILc@ra?cIe0uixf8X^!KildJYG@pCmPNBQN&^$#U&<SOqbp@NkOL!Sk=NmRG@dyA}jJfm#RdLm}ae!u1RFZquqldPZUFr#HTY_M6pV`QSBB7&QQK|IJm5}TL+@wy8OeXBFb-rdN+YmgtP_D2M%KqHu5BZ2y!$S$QV$cY1i((v{I5g|3oZc6jJ~@Yj;fa`sa48#6p0JT_4!r&vZ>I2PtfP$WZ5#B88pWS>p?>cl!SAL}x)(4c#ZGw`MVB?WwH%skCj=Sz>#XlNSGBiBEJRyD-2Q~sA(KQHe1Ykb{o}^~=IC5-Vvr#}#l2iQ%LZal4_H&r56pcL1A@#{1(Sk8%Ba5zT}+M0Y5k|f%aoxhLH@$+L>!np{=Q&9BsP<Uw~&;w>~;1O6XAlTtL8O_Q>lbbI!)}4j!DGYds$O7#_pRL81~SD)#J1Apb=1v>620NZD-sGx99Nc_Cb;^#Nvuet&gMv`Gy`z$O%LL!+n&jpDw6@%@n42w+_(~mNG>TgezeCW<xBeX1HtE89fs0IH{uXa{L|pkXJpAdj)S|CA?mIOzE3Ev2v4FgI1nOjMKOTRv`Pi2e~=;1f0yHb;UQF&dE1D`(;uLh=Sqpwq@G=&HS4Y<QOkIDH+hAHR3?8E=F&5WgD6J!2;BM18{JEG?3JZZYHwIakoGc+K&~Tm%Yogdo|^$A0n#JtBD1-0$E=$Cj3=W_u9Py?tnzKp5_eIK@?)%3!ogsm}Cm0Q;RF0B{e=iwgn)J^WXTvtoyJ>x-qarNJ(?(XKD%0n2{)kSi^+b_-n>`*V9Dp{}>w^2-Jb1bmEtGPF|#Y4b@SRRF$$UpmtZT2k=G+<LB6ON(e(m&WLpTzc&V)_|JKNAi%ie->d#rsO^PnRUk?J0mV|*26x4YNdxgAYCI-w{i5)bem(f#&1PD&4+GNWNfE2mvz4&Cc=4<b*_bkaQ;ByL=9d3+AQ;`J0nkZ8sDtA3-AWi*Nm%+>WmeqEc0G{~;WQ(pH>;%eP6cDYpbhmH^n|hw%9J&_gEPN*kkHVK%siKRg88pW4}_3X!C&$g=)yjHMavhQo^k#WzY3o0rfu5$^0_q-;kjJqlg+k!siU}nq(H)GrSw!687V6mbJ3OEg)J<B+Q-ud=m~{*0aN<upI{0b<J;_e=_qz>Mw<WSeepNdg?SNB4trdYg~(PH)Qos$ABOU9!+r=}iBx_&h#4gyV3*1496>lCHG#$6cIy=I3?LTTuqu9T|E%%4wyx=sO58T(?Ia`>D-b0%!bU2q+DPR#R%nK{XEW{dNX5tGFYZyv4z40*LSV5`q#}Ng63CPw1)wo3zWE1l(P%!Hb9KfDj2M+8AUc2~qx)Lr&)A$t{JqA+I$tk4bwa6ybC(y~@~r4K{nI@MOn5-L#vBfO!Qy9^8u-LgP(_RO!T?cS+&@5BNyE#hXYO8NZcrcqaf$_|L9Q*Q>*J0vDz||mVsN7W;wVz%C1ICgB~skD+4ugGV{ns@e-Y>(4j(OU8)f=!?pl}ysR|Q&i2U1F5$2rsk$TC-=$}3J6rN!8EvgdaiBgvTnTYEf^GgYFt~ALPVQfd%+oHt8t*Kc+O^VZ;6>C$c)nbS4cnF)J7T-wY9a?R{QxdfJIl6r4qu#rlfy<`oqOKaQFEt6Sd>Psv2VbRR!+2>>DchId`z|umq$3--5LeN16lJ=(L_VU%=8#)ZuOKb70S%1s;n0PGg?QjueiVT|A)15SvJ`Sg8&$vI*^pF7W7x*Ovw_I`ZUXcY)J0T+m!%xKI6}<q#=El&P@}t((=Q=FjS#)}rlo9rW!sEbU}i3PnWv6`b0*F%q44u7A?|GJP_ribR*rd4pea-g2J~Ej$Q63x7A&1OJ4$4rO&uBP<GAt%a|)n=Z8y90z%xus9#S57p6S3Yn4_7ksg#=_{b*`zSko#<axA~G!1x_&Fu2Xa31>JxtVsw_qU}!K{3IY23jr7GF!|U{2i{8TqIf2e9wwr(e$4=*?g62FTbO#JDNpRtv~%+hqWUq!S|Cbu6_VuxnE{n-b~KXw@rKW)s=B_$IpA?b?WqL#?p%{|vBRQRp3j;m4?wv<%NtL*hi+tBYI#clrL9>gHWtdj;j5aTm&RBW)(F{GEwQAM6X!wjNNy$Refu6m8>VAPNho2DS92|K6g$y^y}{O)q^@R7T|TN8x=LfnqvTnJFCYFM6osDWM&i@hF#P{HLC6I&qI7rXfnsI9f9tffAWND5<cuTHI<{2~+k7-8+E0}=Ls=|!`$hwZf`xlPRM|PI_+~9wGZ!GmaewvKjjG<2Fe{ltL?8G=G?URF7s1D=DDK>*^y5Bl-Fba<2AV2-W)Dkw{Cc}14c!_>sLp}Igzx0uf9lDjvT*`4G<jsol*ojEj7*2PJN#G+5&v3Kw=-iCRUrQch(v5N9Ku`*h;|B_2`MWl)>{}5DN)Fh3YUi-xp9<zkIm_UvaYNz30&2KOd?3>WApfY3{+J4HH$A$MdqUYQDRc_Z!9_osecVQ#&8v2JHO@3edwiHr$!10EZc2!PDH~QVILkkIQlu?*d?C(#gt5qL6E<iFU!M|`Mv|Z&9Rx77ZbfctsNx3B!vHZRQ_rh<_oz#s6mggGvM4lp5%|S#aw<jhG1R77q$%?n)PaMc=g8;0ar65RmmPB`C@1k$_c2xmf#gK8_E^SWod*jLKn7<!%bVGtSx-WJ8&^o$q;GAVhFI8D~75*eR<}lp>*a(Ya9X2<-l>!Pzn)&{CQlew+}A*&#=_}>AiD`W>uBs#ZJEKVc(s8jLkGrf5h_tw4O;3ZtZ^kHK(LMcySnpQvC-dBy#~H)Yp`*;Qy^ugHw0th4}T8I*6<>@~Ei|aK2%U@u)~xV;23wdkyYh!p6}1m*?f5Hd6Fr__4mNJHvRGp>jME`#5~pcZ+|WvF_s8)#7|?rGo)+vLLYO(&M^-U?-_tHx*)~?j($Z3M#Scot!{rkwHiLB@$WT|DOsDU{Et!Ld*?RZ;_#=KtS$CIeSC{5;bsFv2Z%f6D9j7Q9hPFrtYEon5?=k3=?!Ubo~;%Jf6QFNZX`ZKah$JJE_cW*}4yfchpPPF(Yw?JR#@M@ET}mw)x$70e{ND7)(R9Qwiu6d5%*JG=_@jDp&n<g8U0X)bxPLA>z}+@c=`cNNOOCm{^~YtiYWs#QF%HuJ5P-@T~U>s~Oj19wpWr-V$LvtQtRl0<c}g$oL=$`h+N(pKvv0+W=Y3yG``)&-iTENf}?*v=Olu1BC1A3q`I0ja$o^R#4e8<DY6k3}GDJ4fcG*#^@QEC2@1ps)qPK)G1Io_ddTXl_|wqhkrreLQ>&Sc*KM$wK+LnCIix@iDt+Gel=g<_Y7He@FvCm4NSHt=n9gA<N<pSdE>TPwY`ha78yb^sVh1nk&1QOEZ?9+_0F+VXlg6aVcr`9Zp65kd$BC5@z>7nhTDbW!?Bk+GFaP4b~}Vbxpy2Re#2UM2TYW5hZoY`I8-A?kg@r<#KLVpAfT1GdX3}Q^1Kk&3cZ3XmT`jOVreKtoqhd+Te`MaTR$*hFyh}~Yjf-7ne>q8Q;3-$fSoj=HV#xjx65@HgX>#iD4Krx2u_F`vh2Y0O=DfialmO9c9XSe$<X$#p#bU*p4#xt7V{R3#bk!HV(05ddLxHR#4|KX0phhvukwaf=<wL)x}uHi7n^&d`V=bxvWWc8DI9WHdpwqU(){Pfqwp;dDy(})?gL@G+CItnS5kkH!6QTQb_bE@FVUg=z89pHq}J-Q5sgz|pEpEO$r2t5<RPK=B+(U+(+1SR)z}qy)|&~M%D+HNKN6P;+_}r&_nWD-60|A{8JDVA2x_AH(IPPT+joNv3|p0v-OQx`ADaC3{y)7VK$beI++9>@;PjVDtC0Ty`Cw|8VNJR?%!%KAr+=Fx_^Ws^>RH(W)H+JMXf{hwHoTnTaNO<<pp0;v`EPAC_SS*uskxZg!op<C9T^jzFX}26mNm3mx~~_xQPvW4tWfu<5xxNgOq5{BKSH1O5mL{V=);grq9>^{xAN}JLg71m7D)&hek0W$KmPm0@@nW8n`a6*m;!J~PU0YGIiuK0$A6mW>OY8lG*VuQ1?Zi(mZ=laLML$)E&KBC<(5w?$avBb6ZnMj6^}n}73$>zus8xQ!Zn+7%8(<Q_xoWG0xvU%v4tSkZnlt`FLy1q_|q5(9EhSo);vuu0vqBqBnB4#7{huNfQ|VIWq_^|0!bb|Koy|)LGgD9!RXphO9DIoiZBi!Jt)fuX6TNbZ-*!F@f|0mI6*u7KM{yJ!U6{qu|EeWqof)L!5g<(z{--Z#12wG!Rk{>N1t_RgsFrQuutP7{gy(|$MY-ticn_svR_qT-AzF8>Y2Ois_1}a;<MraVl_yEC@DIja3U8qD28TR(WI<I(Yk{A)O$r$;YcaW*BvnPRZ4^GHNNfvR_MeB0HXPd8@Ks-zH+`gO0gM6=j**n%krqfT@pdaf{)JpD<ANH2|)XDZ1lRSNfb1^BQp2Jav38uR;P~o<v{9xkzIyLM6k??CmnXwk~|@qq!*2qN9RhH@6$-!jgCY;xeL`^7DuAQD9|r>^RV(Mp|S$&m=+n{B~0X4YdH7gVdf9RKP43?8{{MzzoCot69kBD05s9fOEd&#vV7@^{}<6-A;~yPkI;96y)IG}eJDUnG^L44a|DDG+>UKX)V6c5NEju55pD^8Mhoqo2*bA8q90OZzf}CH<BAwCe#L3QjPE&Xp|zTO9zv{*%teP1^0AY*2`3A(qX&iGZNbWwdBFIcIJi7?RbGMSgiu|Gr8-vAl0!j1IY)zOz%MTXj`prXV4P2wGLQ?n3Lw}vMp;ZW!8dwQ;rE=EJ!hLEgcEf_0^6E#v(yFHi$A_MTzb#3<M{4FX5Gmfigee^)Bi$C(MEUO?gZCFhvrQwk|qk>X#P+l%pqa!L6O0M$Ud1gdKWv%K6#;1&58C{H8fWIYZs_a&k%avANi1SJTh1A6p$GEUU9=BTQz>hf72iB^PXRlt8ADmgERp1+ToRL?MDCpFpBSlLLzmP_RB;1`AYA5heA$fEMc!<NbwGd?^e$hx&y@SU4--fZDkID;qXA1R7?B3GdlV>W08D+C7AHtiBgai8z^=o8a1Z?(jgoet|glh;0P{YNj(Z`Nfl_Xrupy-WlHWQMU}=GFBn3#PGLFaEPVs}k6Io+m3+p7O7l15Y|CWacc*B~1NAbajzm616}|ft#_~{SG?&>+jz;dHG{|Un?2E<>Dh5T=3UP%=?0KL--fScH2<YNQFyBqxF|v7l(xVQRAXUP@UqCqFFt=x(%_2mu8<KV_lt3IoJX+V=6p5qdRq|h#yGnA}N1=d}DYJu)!tqX%dl#aws}ju+Ung>!o;t|L^)Vk%XF;<v_f31D8>K@_EqLs2JpeQC{efHInmz)E;Sn0H1O4xLe?$iNR->eq;yUt}gDN?kwn4F+h0WIbuuIko;`(<y7uD%5svOg&o-p^QFP!SnaN<5kg^aL<jGtnPtUPKG8`yKlfTG58{Z-P4kL+)b>5r*$RHaZJ(;|yi$o0qgmGFeSewTpSG4k{qdpR=)l2+`;de)uFuYNC-nF9MQ6XE4SpX6zXa*whN2@w0;hy`H1L-FO>TVJ%p-E!>N>pQn4_8j@HDZ2KurUzL&S@u#Zc}VBGE=^X*-PB5nAY@GKG(O13b{!rZ1H-}9_NA>3DG${Hk9K9>29n<$y2ASt^V*eVce?5Po3uCUMuY{av%le2R>)Ut7t_T3U}J0&S$jkHhSvTt!axc`ORUo6PSNIwy14~K+IArl%q8s{ih)5smW-8ZKNc=6RRhcj{V~uM-PjWXX4J*g8L%<o@Lu!ygR|}T1B(pc6H@N;LI?$md$Tz9>PEb?pxD<D=+J>bf2GhI;e1a3&O&d{u<x4&lXF;x7Ca>l*C?jiKn(-)h<9)R67Un7%khW;P_tXoFabL~yA{@HqjJ0kwQVQ1AI>k*jPZPm5qzSZlM`A%MTnK<+2)xx!v`{=#_#cj@^Gz;kM$rr`QV3#_E7n|A$x_&i$c1tT595+ups+`b>2hUXm)X?cHzj>ho)E#^x_7jMg949!7;t;C9SN&y-F)G(Fj!_dcz+~f(y0Ru{4*!rnz>Qr+Jj~p#&X6DI>%N`wKH*ix(@v2Qi518TP*S)S&UtP<TDug}+?KZo=`iczjc}^+rbIEgCHcBD}nMxHNjoL?<h?w2r49PcO%AQ4g{-n(wOVB!$UOj`@%aIdgyorP4?ECfxZHYe^a>HskGeyOnF{h55V^IivDZQZ6)Nsk)r2o!Mr}*mP|bW(-DwD1;t2J9`B}<AKadc_{Y=HVaUHJAUJ%k`drVG3Vp^Z13b|U_;xbcl4I*RU5RKL~Fk{B3;HszX9$%MWtx4T2JYmL0^@W1p$fCD~;We!6YFubT>MOPTZuaO>wr(A}EAI63G+i6@~2oLP<e98KF$r2shglO#|x7dxhJq%G^+Hr?U)31j`?#7i-d3>~@bGlS%ShGg}~5MKR8RtZjLkPUV1*GBhUTq?(bwj9`F@^q3Y0Yi|nTp45Hzguouo^C5I9sliGF{7M*BxL}sP&!YZ@XWRfMy<WIKY5xOSP;FJC=cI;P9&?_0?z>&^O0@}LnBvFIEt*XgGjf31DEO|s8)lTc+Qiq(BV0N_!51ne7uRvJGu=T7&XITSugZZL&|@EEG7k+b)gx&39kXW#B5^DP1T8`pd|-B<WR1YPUAc2R`(E2Xn)I=e4&Brm<!kl~8j=P)Lt%iGWxXhVXK;+EMJ{sN(<zSyiNV!n;g5+M8)Ri84*xLnk8`|$?5MIJI3YZ;X4?{L6C_FcYHx$ds{37-Ny1x3@5v+XDXU`>emtwt<3KN^=X*(Y42}m(GK7U4rLG-{{VXf-`rtC`^`ZV4*=Tz}ss|-X!So5tXu?eT@2}zclI;M1=w80Ls~MGqf#NUUX>AHjD9MlLv#(}?E13_dW-p3_I#TJ=wz?GyX?4o4K4c_onG?DWazG>aKJnpk{yC`z{2D0?T!w%r#dI{lhOXOzL%xO6u(fY7lOkzZA~fcWi~Mcf)`X8Yjo<`at5mEmDh)zE<G$@6?AVQszFaU@_OdLkWqxd>>KzQ4$~*e}+EFCloUn6__m;mWX)0e$ZH98aKjt6m31@Zww8iMWaY@ADZRoDS_3G*%f_>``jM=k`Znaj&P6~m(H-jO)adtQk578D-SQ%6GuxjiYQQ&e^QDk6@d;|QL$y8ADyJ;6<N}P2My6ls5ELb1X*?Y~o*t0+lhQ+Y64j#!0E~WqQCi2p$M2P%%A#W&6%23#>V$pUElhEIV^S)`BC_dyIOV<faoQ8^JSU>~+&h5mGhz9iPkJ7#Ar_;Y?u<NN_rJTbn5nfGA!K?9+++a;b|L4z>oV{Kwb{9rl!X^y|P{r@k)+1`LYJ%1DqWxxQF<}JDQ&5pw9@agpcUpEl1BzXizUXqC4B_SJk;1@iO#m7r>kAYi^_kXyT_I5CWHdQJomrTqKo$SYC4;dc1pPS!gjj$NfBcLKOC#j%i)=ef@#{r34`~g=GxDz41D%;*y+JQZOSxvO1UlPyZ2Z3tgvNo*;rC$GoBVN-VhYHuwquqgT)<4R?f#qr+?R8@B<{Tsqy;HOfN8P19asl)?V11gj?V5NQY@_IO+I9$UfmPLI16Qaxw-#Dss`@VYD=x0lO?VjVTjpp21z?UU#VTR!BE>ki8FwxLgqod<V79}BqzJ3e)y;g;{mu?>hrcE9qS{kCkVb*OIT*qJDXm@ViddiBGnn&-VB2|g=o|`KgQ*vH0JuoK6G>!__XLUwou)yM+<t2IuBVz$628#7U*4x7W~>XafF1T6)w~Fy){g^r(fj?faKiXn@XThbT=K7^i%oxa2WumBHBSzl_GLC!xEv;YBe^EEXk1Z1u{(RH!g&2edU4zKy+G5-4aM#@2D{gphc33W*y#JR(XK^UW4tvu{5l%%O*<#-J+(3akJTGQdKa2@C4<C_vdWh6m>q-3Jcbt>|FW*ukn-9RMR8UAbEs#PZnrO+$=x*;uW$_oflh&>Z~0VWff}H>I_Vg4F`0{#+9$teduIa_DVVq5GQ>3`}JrcDMOEVaGcn~urNKPP=Y$kfF5jk0yPw%;9VPb1UM~7+>r>6qYsv)K4b^XAOZ+H&Nr{rRVub`n6Iv+ut_4k!tLpVF1myWLeF1Qg3Z^n>pJV~Kp~l2loeYnKv2|DOOyVo>VYccyfIH?Z<D`?tY3Ki+{~9mi^NvnF=agNC<a+O!q|x@%oc81E!d1dQ9@l}zZ#i{6~6>ZQ4CIe2X<%>aCRdXbUO%@dOo*lba6@~?OW?J^>iH|pSIb+R+_{URSYS5n9R>RkJO-JUyn10ft6eVq)8BA=kfJgmghJKIm^u>3VHU;US_8{5@^^4g_OMq2m>tWso-(EQC%s=5(J4-FEWU(iufI+`lsU0c<!6QJ4B>OOLPMHSC0?^D(fUqJzqtmwM2z5KEPE)I|2sF5f~P#%<k<UQsgl?|FZS`|B3wdZ3~h)>ewenIB&~I$xO(II_~8SYzC1FjwYY_?4T5N%NxKORGw__-$0WAqCIQt`>2R_q)I0P7aL2pQF_na^bkS_KZpH-DDxsOuqkRN7XHVyq${3aSss10SRp`Tw3Sp8Be2MHsaV>P+tL$GCtBJ@y<#Gz>3k<KUZf#^BhLi;ln<j*PEC!sM=oau(2d*EOv5s;9E3A`Wniag9Qp<c1u`SoAq$$-9?UWC(pRo=7ex~v>J3_CTNTkeA)q29%@P7Equ&;3!7g72y}^X+#&!_BPdV^i>SclD(7XErx1eVMYZSYB{=2b=G4(+{GJliXto31*&!DL5YjG&<F1v-JVdbY*QP@wGMy)Ny3VpxtF+rN<*V_UIY4TVUhOG^~E@q(xaO`kC9+fe@BwTzkq5g4qVd6T-m;}6{7pmQJC|!G!ZYf5hlaNzQ`QABVP63)B(A|!@x403Y5z@dHMZ9YUqLgYE?LldP4npFBWJ}H}Pn>$JxGtA(>F*>Fn>t2U-r5lHB0Uvd3j^ZX<lxV>4J;D5DH7a2*71b<(byWupR;U%4JW)EI(xc^jZ=-t{Ie@*p$Ja{{;!ngZxaGIVO6Sfjf@$P=~oO+LO7(Ra5eqIhcgz^%@CY5a7lgEg+mb`iL+1ucMA%7#tua|+!ew1H1VLXk_jb3v`t~8>VJxncF80rz^xrL{Cq(AP<N{bIO-&6+@q2)GkyL0Vuh}vrwqjToOlQ)zw(UCEc`?5Y-sJqW2n?h<Kt{mr88nMMonxSWRsau!%%f8M2yC*A7To2%N|zg`#fHar?;~5f+#M<Lcn#N#ulYv>2dh4+#hCPM?bGDt*#X(iIqOPWaiKlc9HbQj~gJWX%cST-YBlwuGJ$ISg3`7obPK)2X6~L+w?ojna~p6WrUUXNFjONM3T+nY9~`+jvVO_{V||q!o{y{sb3+9${HF#jM?8tQ+1om%d3&d{~6PiR>&g8G$&ibgME#_86NP#$@rgdRjc)rRz1JHK-xGR`D^$}lGi)$33qQCk;&FMu}VX4H1bv^2sm|c`OZ!7M%P2Hb&af%*k0uzPFlxq1j*C<_=Oaayb3~2+X$}R^}O6UD*C**-Y|MX;N3&PM&7{3r0zaXWFw~(EDiYRhC=Joba2hRgzfwSg!>vlwq`EMLh!QszD7QQ=aeL<;Rs)T@T$D~Z15FSA0L2tRnXMQU0Lle^`!ATq3pZaHyRg_)#+HmWhAic`2ui0>U8h1s5~SB*tL9uoB6WAeV^hD_gzAN%%i`T67e288FK?9^{>jprXtlU!hV6{f`Imb-A{U5f@ls(n6={)C-$HNm=6yajI#n<{JDyU{8JK?C}8Eo4;2k+ZY~hUcou_z-?j`wXusbbz;+E>F8<-ph5j3(>10D+MX)%CENO8DOWK&^u}j7aO*nc48Dpn7s^gV{MTm`wWyuUg(^gov%TU-9Y8{Lqv~;(@nbM<TU*`k4hGOMO#p^BR9X`e4<i4-r8hp@=uVEyo`GVq8a4C0!sV$el`HDOzOJQBGK|0R^8IZz=3Ibj4KBVv?J3*E7A)p#TVW;WQ8<O2at@t7dZx1#eRuI8!3L=>(+kS!>nd7VvV2R^FMz#RE1giZ-VJKZdV5Tw03Ow#|H841U`YFJ}>8<4IiC_(fpN){ZkI&d%gK^p4Em#}Nb9T*0Bxcfv|Dp!9JhDbI&_bWbuR%P7^-SsYpidT{84xkuF-F~xQkK!@G-Bc~L{hCcXXp^%^UR7?RBd(n8RGx*E+GAxu+ATiEOs}AeqthwjBBIRx=b~h!i6xxQKa4FL+ye0Ew3fo@bKJbf$_%OKN+^Hnm)|}w^6%T-y;i)T)BuXp@sxCzs5%=*KQAJ%a7d|*BJ3eqsa5*Np&Fz0uGizfAh`$yP?67{s85htTQqhm0%(abW1=@3=2{*Kf(k4B6>ms`XyD^M`$jhjb@NCs$a<Qi=YBMSBKuG)-Nw6`neDYFQqc#ZF>RMK1&|W^*c=3*a6mM@8<d(ztLQx2RW5#bm?4iSco9Wf8r=6$C=!>4gx>Up>rZEy-s^#Oju4>6kJvbMy7mk_0;gT)>15LIdc~?bS>?h-@6|FTf7Z7W(&&I`PH(`^j!~&W}&PBe(x;~vB?`Lmuo*^6SCfmCjiD2pMxEZXaRt?Vx%g6`glWTi~KK_o^ESr_EegMv1)70itt($u?C+f_iqAP3(@<Tj2+N4B1;QyvNLl9At7bjY=g{dF0)B-R%P=`EUZ%sK5~of4tO?0jWy+)7g}3K0i;`|q9R~4_!B5hl>#Fw<%1aDf*>5@I(NXo5<@w0<wFxdr(eV%hf0pnmH!jw;Yiy2^JvOtSSgtGytxg%jCXClkd-zBo5!D4o@YHe<|>VgB1a^Xn>l8Q-EtxOma~%<mF5ZwX;3M3AEV!o*h>CsNQ@qSitGyN>D6BLn8m9Cf098A@S(a`*WohEyOQHYc*q{MrJO*Ftql?<5JaHp>|hx3Adi%QJ|1ui0mS-SX@~I6?@<8L$>}qnl$cT|nzu;ZB8*LumgmY=;>7I;R?_xS0L0%Mm;b!y=70jh{T0VqR*D7p7Jwr>k6oVD{=b0)U0tJXTx56ZNGOYxq_eJBniSn;mk)Eooc5zI_{2X!aMJch06fG`!MnoHltFdr8;=5*Pv(|3Ro?1$u4ff)%!I7BEfHB85*7h?8kUhCp=!5SYy0lmJes4XKOqnCs#SB`eTIh#1haA>{dY&o7u{7l9u***R*D@H86$$H1W)bE?1UXxUbt)vYoBuK5ka(2c5q8_>*?98t3;8*rodTXDeS^&srZ_82arAW8rS$$<6xn=Y3pII@Re`XZHi9t2y7~`&uLpx@4ycI8nxufQpLWaOb&Sce}+g;v=Qf!h3nfsd(2>$KolOwUv;oyNde2+w_9p@%6f$Ul&}{sq^0lVf$W?OMdM1X9IC%L5^grQ9c(SFUFP-Jw=S|SNOgNVXPS){*ngx_1^u&tH}x~TLG;@3N`R=Ma8*WPIqm5~`uGD5$bP3<Cd??x66iNH%zl+xcDnDu<u-A5qP)tW46SRT=4~KUcoMDUku%a^KUVtX$Mf`}RI?4;O=%tG|2WyV0Cc+CW9ZlMSQwAM1hFz+`hE&3*r^yfbPNJ?o6(j8ev>tE-4g2%VQ%WQpj?;^onQ=w016m1zEb-p&0pxWo=$<e<XKL}6OH;FQwc~Xp)gNEJ1tg6+>GqF!g6}slc^K&8H@#Ca_J60vrDf)uSS#wZ3jU&Cs-pG!$kGNn5%8aktw|>LaoDBoMg#PA67?v-G{aWZc?gC1Awkar?{AjmkIi9StVLf@$=~rqOdD>d*HxTe#4woy+<P28xgGB72k^kJjKDV*H?h5U)3OTP2c!|W0L{HH7lYbZB%Df=et<!0iY8uHYf!lrxkPcwm3DC1?;lR%kH3AtlIk#$Q*qDEsxPVJ<zboQyXNX+@$J>QFD1e1sxD@?fFF|Y)q`>o9eKkREznw$w(Z`m*1KF0NIQpa4z1{=QGNz5>UZ}L5Uj|8uFCwZT_z6@Q7iYkl#|oH&-NbL)>6Uox){0bIRXL!;Nz$z27BM4wlLCL$Xe%{`ZTf09gV6Oj-D1j$`e~dxJBC6jPhZAVa#Y+P4Oyty#Qc+Zy=xZdiaBt0CuS1OlCv<nyMTs@x`46w1x_OP|k#Efa_792WD)DbvUm#pIGY?k+xn?1mH!=V1a4VK8AX56JbuY0iU8e}+$$a@}jLn`O6Ul`->j@qgcut~YcF^{>B)qzODF6=Ti7cL|})bUFs2GpS4!ZXCs^33@ZKZ#}I<p{udM5l>dtNkCBs_<+k{y8>1=&=Q!?*7#jjIrbi<lCTUyyxWgYT=bX|G65U)-X|jr4fq|L%d*-@1||zRkl3N~I^nR1Zn>@DRt1MV;Gz3mkttDp1-g#vPpnl=a@yG|z5IB(@!;W}l>C@!`XKW{s!R5(v4Gxd%h3<)By7_>6w@>IVxi!q#{>sot?MRwx)jPkn@Fq8V=BrH(;49tCt_y?G2`Aw2b8lt@)btbJFLQld{dbcP&SZ9V6V_AeNuP%>}Md*s}r>2?`fUw@BkXNe1LUldGp8Um|Sh_+0=6^)WL1|<vbKg$|X_&qxJ{mblz`B03Hv)8S^+epiSK{jYk`fPr*XL75Zx<v=fgi#}&}t<|x3_17K;NaVi5WkOQOC#HO3rKw(o(#aU+pl=x3{N2b?`<Gx^P`-g#DD^ZK9)>s2Bn;^pP9zA?BX#vNF06T#8fhff(3vsq_(ddSm5{h$g_OP4X{24-)cIN>;PWND_TVy^!USW?m0tkp8?Gw(B`w)0bb|ct?6;xS|kWLS-_AMQ$F7SJGCYN`Yw>;64hH+`ZEr8V(Q{n;~z<*5&w<_gdW)&0Av;~zE7o(4cz|}=Zhw$4eI{>T>qLBM&x{M9C4dQt{1r+cWo}o#>JX4)}mbIL6k)to@JyxFQN~Zyi6V0H0Y<`ETrNtN4nFwc3edF+Nt^LfWc8HQ`L9}Q{AOomv2slBEEAs-D<9tQYX4YpzGjd{>l1SC;mUZeTAI!W7DyX(1NsN`Ct4(M8MM?vQCvyh=eyw8&{`>9wACf3DI0Fs0ZhQfh&9)&1Oc)u&3mBKy7aqJPMm#Qz--E*F_sU;k`~vTNs9)~h+LFdDU=`j=H?;X`TZik0uh%e>jP=F068$g()@$F@I1(U>U{;H(b@nwiw^s}!?M1QA_Fg7S+?TyyQc~@8D_A9=i+0)@YWG7X&D*j(d)tk#_KE|d7qyJ{zMjt2fzU*E<z8bo+dyoXv?#;;#+PJ?N?<nsziyqS$$hz)y^vtX)zs|y1bJ+RIS3JX*@s*lnrHh`WXZaQ8lh-g;}WuocqWhvA<TR6|Bs$pPjvpu#rcJn<OHKOs%kT}rw8B3JuQ@!U_h*dvVVJy&KQxo<F4lwLuJ5L{+6Wgkh&TMxMDotTfM1mJKxLWfpMA-jex<eqeS5&3qP~<-ds(_IKt93YJjNo0ZBNdeqe_RA?PE$qC>Q-*u3$-j%AhO@eB6K&UT%GRLb$3z2fYv*b`Knu?Ja+64jDtao+6Kj@Y~jDWtaV<q~2LG0-A@2bP}_aUp}va*!7b6}nqS&{%joJZ+w$(jo)+>%ls%B{>}!LR1%N##r=+EN%_4xsnqOr12Z2bdB2g*S-^$eYK|)`?2_tarVdDi3?{dzL%SR!7oBS#eiUD<mk0z_*3Xo--hgC(3fYQ823FlocIe}h>y8)kx$cH03!ldckJbYSXMqff{EnB6nLekVsFe{l%wa^3tkAA(1*D$Ijp8okxg;**OuHbl?;ah25+CyO?nAd(&%M^T4A1KrEj9giz6&-WbzXU^Mr#V%!J0J6DsGtGQat%+RmG?NWj8=WhEg<?Hao$jpr2mN)jzVGeX2j10GuzS>V|1tBuNy=MkcgW|8fs=le8R*-dTrhWO@Yau#mM=dk7z6@%pP>syuE9Jb9!Taa?IJ)*N~Se{VYq7cVN>~pYHNNTgR@p>eJoVP`Ph;)({)t=0=c59}kjZO9K0EPa_hZcC&kDvyIHu|t7vC!+dC6oYXX+Libe^W0cjr_z9x<>YspK;e=b3zJ6@w!ibW{4G~s9=31TLg(sJJ>#!1H^QD-l4@{*i-Ri2$vU%$Jrlv0{Sl)<Om-kVQb91=`SMK#Xc`H>?((iW_klqRI49cnwMtY{DqVZ1{Hvn_6`~KxEVZ=fak559@kJ#S&KYLe^%*=SdBjS=!t}(MNvbBUaYh#e~7GVost2p@XJ_?Ue<9+0s-`Zd@PlWg<ZBFAd<FTAZQoMsO>%=1_kE&Nmdjv7y$`reXe{dM#`x|BKFf9-8oro&D_d=^6vDoMKNq48l<<@GJ$_1x@$7Ik3rR=@?0_+!KA!Vidm2Hu+>1{hv|&G4Mduydi=LP<QnW(sL}aKHwsE*dP2nm>msqTLdWDDX))QXgF~>qEe~dWSAocL;I^;g#R~(Mg;PtV9hAGBy5KR<8X@?f=E?zl>iqNQH%(jA0eX(p$<U{$$jD3@Kvlg%)j7BSil2m*+owXW!UQZ{7$Y$vn>8q?5jQa$*Up9j6j<_RG|h~HJqU0?EZ~6_*xBzIrSV0$u+{$`YHmu31rOauQ*$1!qakR1k+i(Rk~3Ig0X`(Tdqc3u1>v*LNVo#|l6_{omS8CFaQG;;iaSM^zq&#FPSRayY~?4(Z9Q;Q&JKJ~1kxO;hR{IvlGJF*_n3T~n=$fhA0<hLLpEhWHOBWS`RbdOm?c#8@+qzUX8?T$B%p~i<91CB2<%(NBtQE~-w`bcmemxwnA;}gNld{B5&e**p^z49vFTvTaH+`!(B~MrcQa<{Fw3A}nGg}jB-d~t00DNkoPTpIb^ZBC#}d&#pwpuS5K7eo-xbZ_=B|F@TSysM-Q!nQyjBuAf=c#VAnTd8`prkYDJ<L*8IyRUPqPwl{5HggT`1nvZSI_S7pXGJr@z?@O8dW_Epi0<@vMd=da&`LdM3S1WRM7uhCzU@jC(aVi)wD=DAln^g_?D*MG_`H{1Q?E04+i#!Obd?5Y|Ik{I?kg`%ktA?U+R$HvEnHOC}fjS+1PkV&UMMvmSd7`?oDoEGv2e&mY{AU@t5tq>$CoB-gu4Vew&R>%(s75TOec+g#fP=G&+RtG%1Lv3M^%iZ_jrHFm=v8uA9!D)}5Jlt*lquN1dK`b%-H_asC6E+u`<sI0*4jPh*=DaFn5C>ddn2bDaWsWy-+lgTbbt`5Ki{Vhy28wt=<&}m6*6?I_>N2Px8+`QOJPnUO6xP>3v&MaIh=V)mbuSz_r5{Z$GJujj>J(yep(1%4^?c^VsFdMLcfJk!Yy8_pTl{UnFrmGk#mvwAle8_9oTZDH>v$b4GU|{Oi=MAn-nlx~U4lXnhyqrV(Kod;t&m~S%y?B{`nvq<_!L_^khfCk@V)L49zZ=4Il+w(t^EEF9Ro<(BtNd0pmo2kYVu1eq2_ITFr%Vq9^H10!u%*6UyZ*}HGuA?-c;t-aaa4?7$9;XEpgl4)`I3dT0sJJqy-YLaPJM>q=2jfRnltF8SZ?C<zZ<uC7rCl>bqd(XRt`QIgC(#C$)Rl!8jr6Kt61DoJ5zrFeP2h--4Q1L-AeXBA46xH)ccX3eGO8r80>$0WNs^9<Q)%XVLosQYOVj{>X`qcjXdV=&)NQ$og40mc=@8=9-{o2&nD%k4p(4kj3Sq08MIaVXpWN}L1zl|&~<5t2B{ym0^47WO2|lv)tW&^CR+d?OFdQhn#;4>E8K?%Lf!u!(dL?a2*`Rx#scZrUz=z7C;fLmjsGi~mAF~QI72x@s$a(j_-o`O1oN>yBM6CB!R-;`0uT(@vu5=g1PbDJ(vh9S^aL#3i+;|{S7E7>RVA`2&7<FmY$%Wk=5X=)-xPz>lN`sPJsF|eGi==CEx!N3_*-2&R$hQORSG0BDoul5p&l|}6u&TR{IIYf{ht?`tay#i^%4*<M;I&DCwu$uu0U{BtQ0ea&#C{S6l;tII`k^8zf&Iw8ZFsxpM3eWm-0qxFS=S2??>NM^|{L<m-PxhA^L!-Hl(-j4mDImit0Y~we)NOxJ0p4qHsGhLB)KFQSd=STH8*7Qc#x-9Y|bKj7v*$hwSOg3+R`VuU6fW;f4Dn!^$$lQM_a*N6hah*9-ZboH)DaL!Z3n-l<FVgCd30p|71D^sDVLDtm{ot@Y>3xHG7c96Vlsl=n^#=;a-K!2*Y{%li2M!e0vc{}3Oq+RsmM@rTujfUPT8j!4Uaf*kJf`c33|9iKs-(m4DFPj<{<#99&Dld_*1(VOboAhQ>)Kz@-5GWDL@*QBYN<VILx84H$Ap&sqTvMapz3>oXag?d~^z2{R7<ag%#`QFG%Iu`}!Tj<~7IZValasBfWW(}Cy3k5lD2MG8NKll5d=xXQ*^1IS@RygaWXLT7eh%G*ZxtN>Ow3u359h?#P3c)+&Rz`*`I_U6N^ghil#N*5KM5RF7#6(E>{k+<E<o4+j$3#(}y3O_2$(7CKxPm3h%k5I9MML_>5H&5Sd?m(%I}QP&q0BbPO_X25l_1mcFz#FavoKje@jB60b%$Z|H|41XpPzSjU)gLCfA?ahzK#s6(MLP=MUr!#!`Rnj+_CUp`@977J*;+cqq&wv%L378l465^jH9r$Y(QN#>+nZtys6)~r*K1zvwpOHW9fYC3I8?OiFZ^U2n9-nt>+D`g92L_cvymE-Uq<>1Sx1U$NS2Ty)yH<Aasx|t-q5$<@ArDYb@K;Izh>KIXY8hCp?Ch_q63f3o>jtzG*u`#Ctr$c`jcM(d8#DAyE}P*6Yds!Dv|{eN&Dkz#2$Ip2PIPS+0GzUO4sWusbKb(Oc3mU1lkp&RCMXL3HfcDG;tkg8#=v*D#dF#T=$wY5CYCFXgO++9=@E>vL{7_^;;P3Bm{-=)m+a0IPt2wmFKDHHvi0BuZTR8xeBU2y#`>LTpdGGf#vog_SJ-l2i6VKM)0wjtD<o@h~RH89oJ`Ma_u7xk3R!_8Zum?phV=0Q)bg6L}55T<9)$!}tmS#9b>n2!%F2DyCpaPx{x8?*!dg`UXwNtNxV=9e(|w3kPcxkWQIIL5%&!fXjLI-dIok@0O_=V!D)16!s8ID0g!#2m5zcKBkb?-Wzdl=6PG@dQ}<BDdZ^-jst9fqOLWUOaTGQ9`WHKXG5}6fV5e4Hl_ra2%WugOEBw67~z_!SytpZ35bLV;~on~yK7W02og3w=cB;c=-$(JoD=N`xJH<H6NQWKoww}Q3?M+K*08IzPPmp?m!nlr8rV$bN+t`TVqR=LH3*-jrT*0Ifl4b|Ceq@e*UhTAr+`U_?caT+pk3vQu69>|;<W^xdO%P2GoW5^j!tgdC^B^iijT%fl_mU9qnaHeO7j@KcO=<%l+4=oB5pkH1}CgiEq?W(h%Q>hs~?UrD&k7;H2M=Sax*MfltYo1{eMJ}bLTgD9B6SxDE}rXI8WzTA#V|)W{C1lOUf0fq^A0AQYl;@m+a^fQU<2>7%S3t_Z<|g;Ot*?k-(m{-l7uMrGHEg771;nvzUu^svcb_Q`ev(r=Ts^zO#04aVgoPfg<w%`5mu-9l|uql9(vok6J|(6CY!%EFT$n(RIFqnt}K86cs6c({gCa;HIGBa&AM271Vc8q(zb<q^zW?V$>}U#T$|xihlWZZ2(BA%B>fui%k@mvlitT-uh=2`~0`zSiuiagn=ml`f<#MZe}!}6|jHG)4W*adCho_g?^AfAdPvob9Zp5pd$Fmg+0K7$08OIpC7$d>Wqka&)14bVp++xtN_+}6<SN>2cXmd2T5K@naMjj7MZ~huGDPxtX067z5!9wDfb;|fnQI(m<-E8mxIGebVyj2nC^D$5Jp-ynL=zJp$guxra}lZ@sG#VQj(SD^p95T(dAaU^6tRons;G4ZQlD>(l;r7he_1<K5%U_LAd$JS^%v7{53;M?S`aC_Z1o%yHw*7(3d7<e60!4nUWH;B-WN3&%M{sXe@J1ifzDwBUSw4P2HP0YVj4lWvcsjK2zP(m;wo&3#iaRFST3hJX!AP2A0fPxikxd0C6jW<FY1GJ7i%!t(6Y;PdG+=Naod2biBlPGQ`cN{Y^5LOJs()rTsGFo}RewSCo3$Y1j2n(|}l!^9XVlBfe@({>MtHC3nw|XoTyp$A+#i&nowhejk4ggG~xh>fX_Y)#Z-2q^iJoJy<UMaDwGhPtLbG-Q_f9H6>dqkI<O}OU8E#2wSa35R4I#(-rYk0WGNI2()dwjI*`E;6K^jJNCUAw?DO{iH)KxA3jZyfz)ljV7D;@pv`}DV@0f1Zf<N|B?foL(&|jVGnB(`V2e4%OL*sU6C5JO+R+Wv?@(zC(+#l{Ct%+xH?ZGcG^~Hax88Ua^!Be8p!iaWYET2Z`eY?sTJZZ)^Jmr}Ggj(PX6>@yhB0doz^m0n23$w$XP*mx+#&I>khs?k<&!*wR)g0<Us{R!U=inFovB?)&vOZ7(EydpzdDkOFYP*}X}|lAa}LwfYbx}s-5Ln=(KV8V>}2xhP7&$}&Iq=N_wtS><{9<`k0gVJ8pcNbd4$1s3|$8?ST0q4^(&Blt=gQy@p0Rt8On^Yb~)^%{4vw+UeC^?51OPVbT`84_8p^~3+mL>88&WgIn6accBVJL3}W4Qcaaq&RYYo_C7d~UpU|7LIf2XO9@8aChn<PMubC~n&WNJDwV&+cYY3QNjjYYm^h&UKadj%-p>TLSBC^kdt;{#jVt6+51=`i@_){6Va(<yO+Bfc1d6rSsa8`R8?~Hen2IvKLTqRQ_Kh_*!-H!Vh8PV982fOvVoL-Hfb_)y|Xuv`1(`#umaSaq~S^2?aud;8PmylVuM^{E^yF5an;k9-@GX%uq&Dr>sRO9GhWP{7KN?q4f0(7rGD<|*S!6^eZDY!x-Le(4M97<Lv_kO*sFh*cTe1l;K|6%k`e8U+N-&ns4);F#?>8%e=t8wkjRY=Mc<|P@e*KeK0H(V$Ajg^EJRPErLI~kC_G*!qqRtDGdx$5MEV@r$oa*mTM7V?q{AL-fJ2k={TB#=i6`>NMxKc`BJ(Qptt>Nj_z9`b)KH$UdWC1fu^k}~!_oRdL3+L5%hQANGOgSExvj0;8;>^~8#0mB@bQab<<U~D5NZB0}PMe!%KTF+NV2~koe`!W}33^CC)+lM)(I)Y1Ml7EE|dnWmZY_C${RM0H#_O?|1kd^EsSt>$o3g3dSC<w{X$qKKqJ=+3YIdmH{TgX@z<sJ&+C~bvr)C5{9x)zqE*PQu#5Z9-gsC=NXYveqWkmUqZ&Pbv-wpuCg*bzePn(sdSy;_`cc_089Xv6inm|PGn*-2J(Fg$WjF&18A=LkPes7d4G5(P}S*@Rd>?Jkr+5B{h)&Fdno<nvY{L?sN~p(k~;jl#N-=^=;@6)#<hQDpTVZ2)9Fu_&%5&h!jtv{HgRBOzC%SJVMu$Yx!9+Zs?9veH|IVTIy1$)R>b70m70LWsuDfwm^DpRAkN1qr$gd=4F!_6fy^1b-Yi?Ev1r4}h>sSFD3xgI)Hqa!u53Vj8dWGAnGs*9DLD*C420aiecyf)A>?bbZ)jUSyCrL&L-~1}93Dt3jYO0?J&5OUwH?YN~YU{E-i(+}e{3^sE>*CXWqWRcQ;b&a0iJ;OQK?<DY!nOw&hOFBr-s=$oo@N8@zI%Zr!1h~vjdB?On+fXSC)zc~miO|n1FoebCpYdJP3zHFG=1mClZ)lJdqAIaP0U98b+$qen6NqB^i=DX?!)lLs&*qChT&vY}xqdv@~O;!;1(*g{IK4rkYmIy7gmWlwqh0(d6)xkNKAF1Cjwt&_+8JSEl%~A`Hfo0b{aUJ{6atFWFh|9sQCN9C{|7M-zHfw5|@5jUsZ~sOhLZFsX(p2<G@5!sysvJVbmZEsr)Bj|rlIH36NU7yh^lRycURor9T0<$-crTt2QTS(n+y(vu#={FLl0ch?5yb1-)>^jw=gmwNIsMIqoM5LR%>$Q$8PeJ#Cc>N>9WMTX9ev(^;HR+p`qw&zq$u2BzKx17_C=_0sfY>&0Qra!I;^70eCISmMr`wtYpnSUbTs~r(WWVH$T>iIXvOTu!1yHN!WdU(*GMA`9GpES^hd?ZV6{DYc)moJ0$M07)s`Yx39w7QDcMN3UFYShSmFlSi>Nl9@^dsIPl!}{tx?4;mVL_7&EiuMJh!W<&W+O7to;#Fe0Dn#+yGdBj+a=)<?Div`V;{mVg%ikBfCma<!hC8LiCBncdM4p=>$;<1ngWDXd0V%@4~Y9-9<YCVa5$G1f3vk)rsB`(wpp2gVtwN!=TY0bmr84Zfz4ea9P9&A;##zj5s%A5ml)df%MX!y85?Pe3sC=VfnKl4NHqX+^}C&R(W&0i_YLd9GdZS$q!N?*kn(L13PJcJf2y$*OZZ)DU=xy8L7z{n{=ui)vr`K3)TvC;$&pdE7t^e(0FbS11T00+ngSYN~h%f2QCq}Q7UM)w6q7&N}U-kz@}JMWZ>R^8mp0;rKpXf5=2^|9f+8}U35%QUFd}ZVT4)nvm`t&VzS}61N~_K7m>n3rO1wzsyZ#3k^s}>X`p{WP`(jNwQ)Yqro6&B!ZwZwGR)1ggdk|#Kx+pk<tkYQ79{aoFA(06r4~fJ2%1t$k?e5Rej;}*v|P_QHafqukz%nnnnz)BLSzV64rxUW)^-pc>^6h&X@RCY=>_PW>OM%Yo|&(bCPns=O+oq~_@VwgU6js?A#c>4;;;aUf+(Jafb;%;(_PG*d#~1fSOs!Jsvjg|cIJ>KQZmTO4~fdj_z(3=pBarJZ%Do?;W5OaKCCuuej?{VNoYl~c^tZyb5FyeQ=(m78a)4Id9~OJ-7bS`1>l(eiI|)xhS`lTdTnrV!z-kJ;Jcx5SqfVnIML|>%v=QnL}7qXgJii^E_#7w3>yn%4C2O?4ZL>gJ(PM2Zs;JZno)=0N8KMz6jd3)6Q-hQJw@d0EW!-PRN^oVy7dpvn1*N7#?H2i(c+5nj~nRL<*Va3VyHh&2HY$U@bO+p;95!Ue?TA)M1;lHq#D~p&}tyd>#^*QNmbH7DBG`mh`)xmjp{XMMIoR`K^y)|TSGKOp;O+0vSGHMdD(Ur4$a+%u@Zz*O3wE`1^$&_HP7L7s_#o%V;@d}r3g>zr7?^Iv1HxSbJDa*$xHRI)neoQY1A#7t~#jd;0mPaS~tN7=~Eqq`>cf%ieRmt&eD_`s9)<BO&2e&vFu+^AiA;vfVJlQvIQoXRi@5!h?~}#g=RsyTk`0uZiq9HNbx}pjK<3dWW*>NOZ+3OAM}34Qd)&cG!Lh!i|{XWTg!`FnRA~5cdRm{Z~Y>vY18=+y^<6+9yeRy@<!?@wqlkd)Sx#KwxAwv-6A-_)`9O<&K2q|3J&p`hj5zJL1{4KqOT}U$d_}An&6!zlBi*3?HP_9SCo&vlI603veTa=m7fM+z9~I4Va^8QDjZ9e{DQ%~lvDg1RuQCg+$XmX(oQC(7*KmZ4C7sFq+knM$)vx45##{t&f)o3MW7%fB)ekxc%20-#(<ZPc2dw8Z~!BqtiVui?6!!ZQt46$00GmG{Bcwl*<f84(bzCDy@{*Cq2HWfalVhrbNINZnx>wo*Q;SN|KuN<bNz5|WDSE0Qc2<<CDZ>HmO}eq<(R_vQzwrZ;edMO^?_)yH1*uwtSre1o8kk4Ip#jWC5DDO75bcz>xI+jv2o*}sRTzCMm}gBCHG^`U$r>AqBZ6^L4z|tVWO^$%sSrsi2s~hOL+h&b>3hntq9^vlI|jS+;g521d2j$Mg+djOz}KXbx7!tzRln;{rxBG_~4F>7;@5&?RNPV!(?T1*4#XBCN)UMo=&`tLGA73-TCrdXF6xg-Bk*ZQyt|RUu*U{%m6lG(Lk6Ic2x^Ky!qAmU~z&D>8zX1RQDrm`{(eNQju+axJ(OdpTO~^!wdugBeh)K#sle0Atz|}@3;(npff5n*g-E<0!~R2#|r#!tjo@8Efs&vzxzJIO0b4>m>`Ql^QMP}fgN=E3_heIJsd2-fV`DqV^XU?SGkE=(>Sq~AE!8{xgViva(dx7MB@ZE0a;0UsVQebF|5xeP?*il0tK)lLV16nyv?Jn`*wi;Q|x)p=m#w7qSt`cSy~aMRb+}lJQ6*tq<9c|n@Z&DW&=R8MZV`rUl^We2Se;a>xoMub(P%CPH2|RgD#d0aLYG8nm(*i{<HzC8cSJ@Br<Zw&?Ry#!q50Xeqkh)ddU|X|4YZj<Rmm#b&aFM8SBIvQsF(NTE&e*yav|0Rl1#yIuZ)bKsX=00GdcDQ=Qyb%U@2$5uO}*&uf9!>w>KTm6YjS^E*xGGDS1TS~dv)SB)VK?+j=Ek!>i6PHXq?m`h=jPYOcnvzItPHynxAn^k%fO(swGyQc5x<x(SskLqdO04g4R>f4ZfF6UQn{fUr4Gg5PJd7&QJ`4ftA2Djv{R?C;({I?N|6y7mG&#{ID{zj?M&v?$<j1CE+A99r(OQsOj0fLYiL~i0jVMTirMI)Z*Juk3fu^4;@Y!gT5ESzyzlnwOrc7PC5HJ(h9TJ;EIQ;p}~ct-m@>u-<rk}lkfwiyrn18||R7DeY=mBtJLHxLpkYB5127f1v?6L-eU+#?k>dgb28WC;l$TYUkGo$EV;yn=P}IVmnAsdO|Gei7wcoVIfZq)5FwlI`JPuitnExk4z?{CUa5c`F0R3h?0tv7z~64I4R9gO{sV(;dC#U>H+A&<$Es$ae1JD>Ii`Vr;_iDbk6m2d6)GGMez6MSY1`l$fBDFsIxJ)A_OtGqh@(t_|Cw)p%nPNiU$k0hlsd5M-jv%J)=MefJ9kBtWXy36K<l6Im@f45E-@gv>Oq1Ion?8v6QCwJA@rc%2b`L+u0pW*&XHhED<yoL0rPs4Dla`!PMkw)pkB0e1XFR@@;VMUppn#6Z+^`i=fxex>D;{7!Y<2D>YsDp^F2>cnCL1ImO?z{K_f-Tcswt6eb4(+kvk(3;g&)8?3l)wnbgK+wBVM=O(&$3YYs@&*ekHjHc}e%}akDJ?&n%MJ9#u<{MwT5H6lo{!WZ7pOA8S}@F->Y2NPb4c`3nhx6K*p;Lz5tf?6R@VT4b0<ert!RhRI4jgx0VAP=I~2ik#`pw5PYZh&bDNB~hpLbfvvC&Oh69rRq7;Ee_O_NBiWG_eGWnRh<qUPB@2@g^3LD^azKk-O6GESK6o!OPGZtT+4p9&jB!0PLeG_E3M4xMCSi<gi=eQ_9vslloA1S)<-WPn?0E0(4Nfz5V_5;AP(362$SZyLys1t|*CI#eiJLPO|n7i~Cn@oTT9pF`#nOxT6lX!{^cCv^sLs(gD(9kZR&RXoHbeomjS?h@F<jT?cMv=@A*fo@|6Z*zsjaJ>|r^g{JrZ;j-^rM5%jBuEdvf>Qu@S3oHASr9<Ux~WvAzoWMtq{4yNn_2dVmz|+VavqNlwgV+BE$Gyn9gH9_RNJ>(MtTG9g{0K#O(F)@1{#yXBt6tL7Tt+SvzN5)g^alKR3#0F`88BvO#U%Yy)6w@{;Hb4&6LO{?^G{`e3FI(D#N3$SriKqw$V_3PJx60bkvzl$bXnqeMHY!;!~EgBrWq*HM>G&M^L0P2FHsj1zZTIr^+wZX=|uF~PF4z00soJV4Au6J`+rQw_Gcmt}EFXK*(XBc7c9d&Y?+SlycZWl7?F-o3`82!hNu2V;MTI_SR9D+b}<5#oNZ5Z(}@EC{STZ!RrVS4#5|OHy5tnpn|Z49*IPfVv-q_SIAwoEjn(PsOqUvWLZP%gFXXF%nK!gLT4|K|w&bvwMY|3<#7BPy3I|tYX_+q&J_mQV;ta8~*J$stuiTvY)A0k1UxfB8}?z^)UUhr&^EgF!JouYpH|IY(~ym0)0?$rauHFGFfO4s%Y^Y7guXRZ((&n&C5)*RL}dka&8Z|tL|kL@=!GIF=D^q1J(U9l<Ois;G>ZD8#|!EO0V&Q2+PDhoN;I`%lFVzF=8dY92ME_+6Y!@mXuiIgDle9gQ6voH_=;~KYP?s+WF!!BT*-ml=7%&(|g?BvN0i5Hb>6UD0_qU5u01(p@C7nlG4Yan9rq!+9lSh%v|BJ^<o6TBQ@JMgYF1@-GlzZ2U8Y)SsjuDZs{ysUs3{#>+#f74?w<<m#Dg3_8%G6_m~iep$h4Z-hW1AE3iuvoO;#fVk|+3t&n4BVa&2A*xK&Ra0X2mia73&FW6Ka%8Jh0qGVtqHr$@Bu=>1MfO=*uQwafK#K9KC!`DVt1L(NTAzrc%y(fM+b4{+oZT4T&gyQx9B6lT%7O|EI<O4pw(JUouV_c8=sB0|`op_KhrX{pHtBn6ezOL6sikI!mSz8vM3Jb6?0B8~|lP5CZW5R>%$}L;-Ur5A?O>*rh1Ad!m-(_<0?D0;y<lli1FqkIdG~@4o^A7+XB+1sEDBO%$k>C(s717auxir87kLZ7$&74Y2Ip5uK%-=_SXo~BU5;xijVzj}l?0rBn+(lo=0vfMeAW;I3b4rzS@<~?i8QSVZ1SdKc2K@=)F8oryF5e|K#<={iwni{y9FnUurLpib#FoSY{DBsA;UN!6GCgQSan+(p)&;GeTabHy?H8A40kLzhP&lTa3N=c76s8oPHHWTe3+^O5P9t>S04G71HF^Pmp-(2aWWU&HCP0Y_|Jh(KT`*3q-m?}y#kszDoM$F8Z)pNZ$_zxBYU6Gcez!FIWlBbk>E=KEDF2Y9nJww=;YPX`Z@MLXNtcTpbhKA#z&+tBH`}?gCGe|{-(t|`GauZF$@for7fJx>`u&cWaXDHD5JE}FHNc`l0lp8=u^v;)KO6^g9DM>dcrc+vHcz}^=_As;-qrB{@#dlBX;~<e4v)CnT<QQ;%EdYdK4!8+IL}}k4{wgD_rmlJ@BRTDFM&OPNIe>liG;c)m^g;ln#uEpW82UEFt9z;9|Kyr$0b2ur{n5+lKBoic1GOoxtQSN04`y5wL%1n?b@2yKEm6Jmz`9waCQ|2$D7!F)@sk>(NrmN<9>-wxB8A~s$O>7z&4>mfR6T%!#;rMIGJj=s-@{T%T2O(08rQh7U6O?*|sr;E4}H;igw_#9GBDJ$zl7GfI7XwfH7ZRT^qY?<ZUJioKT5nvI~F{dEBhMftgwEul8mjC=AEnwf<2N*l7ZV@JgvO02QiKWNSMz0c8+t7DpW9d0<hP9huDk2T1{lf5ErO485+QCcAdYq-XG`%R!ze3Zm0EIG`vD;D-qJHxzMwIvb{R_Z7k_hKCS3I!%dsVxE<7!a|SeLr`*orpGI28>YXVG;iK6C$+*AO&^TG5z8rDT~qIC(<+TMdK7>04A8dSCR)AzTl`0O#*C%|_yYWN)KuNe6`EUoQGlgHZ>YnA&XjF=z>C?6ym(pO0NIqh(dl8-7{1(P4Gqm(=C@oXlhrj(ARyhYMhbP{RrT2v-RfrKkV+S-fG-nLUcxSSE~#8BR(R&S9it-`;ZV$E0a^tv)IThm!XwrkA`D>BlZ}Qinyk249`xkxTpG%50+6^v=x~x|)eYu4@R0?(ki)Jr0(6lx(1cN@7FgB|4EjbF;aExcxa_$2nO6qwx~=Mj%LtuwQoN*OB)VOy;9<#KfaHk{_Y_Gt<T-$sX_i1J1<lUP%`FRk<8w+qE`G$~Y)UHm;>@l8nI34ZgG8gknAxmSXvOKy@u<~7b6x=G{*D;y4ISiVzwL-*Yu+|_6@*y1nDBIjr0K*uUg<x6Mp1|#-9r3=(y320O98qE0Eshhp-fo_fC%5`uk3Sbj?z+Lm)bB(2trW868FiM2kg(&99opWlQT&qj1mn8;|?i4q5*bLH&aJ1O>zo#w4#TCr}Nwv*QZ~Xhr-yv(Z|T0cXwUyN7BTJ`lPps#&%e@>K&hF%%UwT1mH0ZKu}%YfY#onDIesi8D&L-Q|x)Qr8qScd}4b?9;8ytn8RP3tA&Y(iVb+E9V_gvb1u`0O5{)-zpgv?NsbKbb>DwxxFzwpM0)?~JWB@~7ZkVsf$9{)n4l`3w8AR5``_9!f$Pak@I+vlK>DT)mV3}JbZx&UP;U?{G)OE1IqVn97KOSHqt9SqBf@807sWO}6@dl-NUuzu?d3hBO+gI3j}whyf7OxjaH}}9^3z12VUjw$JiDcl6rv^`<b3=2pA-ed6o0ygk|cOW&U2Xwwd=}j+smz5nm$b7tDn{D+hKhFOf#4hKH)v9nB96t(F==T0!mo{fDp{jkTMH;BS{gxc#zyahf_pKQS3|7GO=)05m<0mnGXYSTl;R#V<heFuKE=Y$^)^Wt=8G;#cPMDS^<*J)*najxcQ#uJ7$qDkLYYUc{q*nK5=n;txpUXgMYlmaPeen*Xv-IvgT;2#%{I0#!8hiw)PMT&PX9FNH9T3P<Fy;zaC)=GRhF4fPx&mlE`&RPY3*rM+oBzVNg(s3|}qG$x{Rc0h2_!0{NLw1v~I%cuoIZ3M249t!0Hf<HBJAcZD`2IQGQS1+Iv=cicH~XS0=`ns0nU)sfpmnGiFkr|drRACVOmDx2A~gu#9^^mcH22`tOb!stF+nmis7TQd_m8f;jR0k4irx)(H&?P~2oZ(%}|$x>|geqpsh@I&O{-bBAL6zmV-h<~8DOM)Lzm=MIo5kTnK4nT#6dmgAul_r7WvX@}`svL|-(KbS7Umc|BbUA~Nt&kl{!X}q%sYDDyXxm0H87cy#H=r}ZL>MP2N$dAK30c0(!S1o+PD-NhezwZxIp_FSd`$POG7h!%n7{zQoi`@Pv9(U;=PZmpAX4>by)Lm`RNo`bNgd)Eg&)6*KLklaVOD@nvl{?@cOTW!@Sd0=w&=BP-($8=99;5PzsLD9$G+%s_I?*tQa2D(zH5icK6XjWz@E@U9~u+g%2BEI7bTZjwim;6wEBHnB9<2Fq~GYlNs)Y+rB>g1W`TC%r|jq1pQ>G4bpm=?t8PQ~t-l&X-G{8)EU+vpQCZgV5pmAOl=E#hdc|)hcH}A`^X}V#PH3(~&N&y4EXKEuVS@ek=>8{kUtiIa?O_y;-zT=lNhFqU4h6#f85H_Qn1(Ed<2yblYzS<xmq8pqctC5$_@Xv~m}UIt0{WZlMJ?jYM3}MG0g{k|eP6&2e1<*;0#d8FHSpdb0<xANB4DgU>>`GIqKb{lFX**%jfD-I(cfPtG23>N)-wDi;pj(qLh9_r$c$8!NL)UVQ)whMoh7N|cx)AevAuB_%JGG=uBhmzc*wAI4O754ACO&Ufi$HJ`#)M3$@YqdC6kUQQt0Y7+Cws#UU#31#{T+qNx?c~@-wj33~fI#L_XEH(V)O4U7=IAtXHG3{M=}9K`{fiVU=k(_bx}`T($sKs|E<zBp4f`Q(>uE28!$zFEj)_@{z}p|9yHy6E%_QXc69z-<x!b2yho^ASK7exi=8@G#v@xDw9OVP9eCtEfyRA0i0&lp9qkX9Czz4)ZwOqLOD?lfM;g)Yp0YvJ+(H~%Uwr@2Rt9JR$R*^p8^95EzyMzQg%PPN^W_QKE+@m`8WBslu|vIWoziy6Tuweb3unj3mUzQDG4`W4S;xkC~(TA1I^`DN8DRaf>Q9x?ERD8b9IoY<2rY-cXJppgf)Z{1QlSlM12>9NuCq7sRLqoJ1s^OBa&m_H2OofC(!tOV)=uAo~TmEM=tH=TVrJ04z-r9>Ac*h&>nCfLok^#j5*1N^J6E%1qE=&6Utf8LSoj`#wJs{^DiPu5c)HGMgr6g1ZwmQEIj~gsM?&XDzdw<zr6*(vUZH>H>8%|W(4H-9A*@ZLDDk=Gb!+DZCg-pbSt~NH!Z&;iBN)@!2kcH|4;(Q0;vMB0#o|KS)sJ>sYeT={A&MWrPBJ0@72;sEqxegbo=6*^gVo%RvV${LR~t$8(g8&l&k!=>{24phh65m6cr%c=T5kfoBU2xw8X)KcA!ierio4()--FalQ6m)6#_<?lPVQICvXyFq+PGykLG1)C`6eg<RYw!%244gvPPqJd3%EfU>W(~&&lmI5aKnOE>ZZNx~$Un!};DuSlz>>Z$hU*X_svDV%i#Hc^!?fbvqQ8?yivs4l)M`4WWPuO+Z6-z`Q+g%Z|6x-xB^ikf1T4fkUagtE#HH(ztH=NE^@)(rKUW%Xh>Po{jq+XM^I;1r;Q?8`V^@eW!bGw*<eQ?;JN##$8od{&h2whrf4G3yXGt@0ccV{H_gL<4Y_eA?wG{eaI~`aYl|9dafnpI;G`@5k9Ek79Rvve2X<-u2B<DQvZH0$fZ@$&Jc8AeC^;iEBdc*@Lt2`7VaZqs*D$j8eOCj<&a1u?n-wEg8w1*Is68?Ry@D|TI6$>Fgi4c231egJOIN2M~8k~VLDbsM8w3wc&LwcB7|NYQb)VHv|Kk=l?4k_Aen=dSPLPNB9V4Nno%GTiBBZ<B@bbIA0vg#jCzE`>>sr6y+Ums<VakAkQsrQ#AcELWy8pP&#gZfhl(xILuZH_Jz*bi5s!7}_qGe9j0>$@*0>t?K?DbfQUwT&Tk6e*g5b@EnkVYs(uT$cf*~R%Dw|DXa3{EpNh1^DjkFFR4k``|a1dsm+C-NoX&IX6Ger=q2$f8q=E}KlPWRL$(Z&PgUMdS;YU6G^oGyf*?tG7lE@|A}pxRTp2vPdeAI=bUh$WDM-^XaQA!#2#Q9yw2#@hh3TLD7C3>a&dy4PKbnH{BZTWbhi8bm-uw8aL*y`M|FTrQV;Ih~3`0%L&91`>i`z?G$j-nC5scR>OZO~jRmVkmlWS6A3rUN_TIR<F;xo;F@rJQY_Kx~}rB>bAHOPA;>sOd2K+Zi6Tfsp4iXk?dkjbRRJj9fK$%ksdCC6O}efJ#p~|e3q{l+c9za&(T+~bhbN>dhly&G?k>hJ$74;i;3R7s<Y-}cyL579nAgB7}BTfLX~Mm`Q;IewToqS*th&WJb1)4QFv$y7am9t9Huc-QB@!cBx-Ib@kFDCHCRVHf)F(l_6{t=C4gx(n0ql79&gGz*5UX_A&i4@GM77IRJ^8%XS{sE%9*0P81$uOQu9B|K5Rbxdi}G{=esu)5h}%uze_?GsY^;eFDb^1_<nNrm-ikz)amd;cRCxPdoOgZ1!vrcNms~f7^g!PhLPcfp29lkgVUT*WmI;n>}{@viUnfXn+>Ja!o-7z2k8))943!F!p|rrJY{`%evBu)YKxD#>~?FoY;x+r5L!9k;zE&czR&zU8w!8JH=W`c{copDBg<GP8R1KaS)j(a*wIFh2ZNFR{?S+Eyr9NdU}9|c2@(DYW#nDfdoiEMJdO21X&-i#{A|~+GFtlD<9+?Gc1-YlcDDW4YUGpdCfXW}eVQ1Xep|3neNR0eO(FMCM|wPOv6L5hv4nR5o8Q_A41fQoLWFPfYQ*VJ>Rxn-4Rbgg4wW_dLbW5bp-{-(y6)pWk3)urJH+y8E{$6^%dyA%daj3>-;%ltQ)3Gc#o^4%^IS4AL;dAaKV0J-btL*f3nl-^$(%qqt1cx<c1mP}@$YA%WKjO`^^gG&qZq&~jYb|Dy+1yw(Q?{K7HNlu2#|*0z@dN$46+BM37vW=LZ=bBjPdKV6mm**+9%<hHBxA+r1Cvm>Cb-;B1l=^(pjm$`u53L=iBOEA(Rr%521_(#<jK!Y>WGH!A8^M6l~j-)@obA>2R;3SOP_N^_=Q+QFSHjPxlfEkZ=-rq7tAIa1s~0m%a&rG(5M|6fJ?$SN9mOtxnpBV^b_l>!yfhHFKv~E-j37x)`12&z*O{a@UsRe-PtZTVJwBZ<>E%V9XKU)TrCd6)FZkNtoP-t2z@CN?5S8b0WW;iTPo8uM0+5G_PQqqhZe?U95W_>OL5^bTJr&QHtzZJ_U5#yN}}0n+!kzQjiGN@E{Zd6B@pN48#$@?Mt&FM-%aSDDW{H2!Obll1%vjm=EFyrVgt{hKn7@<7v(VqO8xQqQuQ|@6<Y-igOuA4;Gz=hwBMJNXK_ZhMO6#&c(1MQJ39ABfuh;Ik?QZi>Kn=3JSSVjND;~-!UC8W~0F}-DXiHNE~3gCkyr!Ok;~Nw952K@-h4<;{->-l=v^t25ay=nDnIs^El^YSWF{3N*9Byhcz^qc(RPGT~ezbRps?of*J@Ut(1=)*6EbztB^2F8JuHu@f-zp^sf(lOUeqJ`7*g%lggGgc5(N}pL=pj=$?HoFV>TqWQneJGn!&!RO55JRk8RT^?OXiP+%zT2-A!;B{GuSpmtXc^}TeysCQM?>7DhSO5LNr7Rnp3MHT^4RP6J)0(=h*r~NRjyPN*|Rr;_>Nu8-{!It+TI(fg#Bkg0N!@8N{(`<6=3l{)@xKPsQQCo+UKJC@=-U<FlS!6f!2L)e|d46ku`Mp%vTDv6wT`gf`c#rO?8d5q92TLqdL)63%YN!35@d#=Mw+mwL3av~-xFXJ{DN3XY`PXX<H~w_m!kMK#osm%5ct!1o7*Z_b)sVXDB7H8dhOfCk|6DxBuE5{e+s60cj`U6?fve9&Pt6qku<l32!kp&rkJ1H~(y68c8eIYcCF6@IZkjX^CRAKhAd^V5hvHgn_~N%9FCTRl1J`LyTN=&eFx>CrJU9)vp@}ZjbMien?a~(p^RO$cyP&<`Keh2bPRGjNjED;h6So9yls^5ZLmDBh^>fkh(5;0NPAT7el=#!XQmQ{GUz8D8p~njO$U7Uc(fXvue=aM0`;#JTBvRbYpE1hncE+#O-_9yMi_|PmqI8ft3W>mXOJmGx^=K*YNnWKMscthGshm&0y6F=rA4*7ODOqGv`fuy>H{D4|i9|T1tv{dr87Fo6gA_=#nZ!<?PXEm)>%;i|9`aeWlSn4{Npwo)GQOo>-%_MRPAqhF!ug&<cXuzPt65}bHR2R$=R`hr3ZtFSN;COV$~WK5NmjEe@ptF(okBZjL_#9gX75p#(IHu#RDT<3Hmm$Nf$m;}vc~9Qm$Eym@j-`wv(6m42&CeoBNArPFGr(O$+8IcxPr?-m#AAYf92StK7eM~-4jdDP)_xwHn>WslrwX?6_+EdK6!1oSi2abt<C2aH}47R(&giBVy`u`{HG3L(b3k;wu8j-Ik&H-@}WRIiNawgM&TY5SJK#=pK+0nLdC>`OX^(9x83Vu4Z9N<Up`iJnPyc<QJ_4N^VJ;K8#T-5ItUIXZjTlg*2VwsB~|#X_xRWB(XzoX@me-Kugdg}j($577V7Otudk{qt!dpBnk{HBRmH7x4m_AEs_ypp*m5z==J5ov9z8}3qfs-r_s5dCkn;0!kE2y_xr4Ea$HYU&KwSWrB~X`|_+bh>;-#2EgUzjSzJKX=iIbulg6Zvcdc2?u>Z)QazylLF9Of|;yr+5ejSmB1o@~Z+RblRDg8p1!_!7CyXG=f`t@)_rSc<6u00aO8qd)){92`jm;$Sowi^DXMn-BB>h|!4-#Yy9pfJ6w%AfCY(2%KSn5DXLuMuPxJ9oi9CArTTP8>Mgme^p2KvpeId;dL?vx#w{8(i!aG&tVA`n%MtJKO}o>sJ+}&{1Y;9+c#m;Q5am$3)W77YMM?#!$&g=HD>jZPU^MQQw<hi08XBVJx_Vo2x*)rx#6Vxkf+>w*%(e!M#RWg;wn8$fURje>)SiB%NMTz$8iZV;4u$FZikLvm9ZDvQU~s)-N>;&%55Y50HQ%$_HvwWV#Xm^SmbAUp<sPM117A4RivS1V5lLx?pv1u0S+k%Z#)qNzav;>cnSsO;C1%PB>xWu-Lv{9Z%%S1Pzz4C1t7(iX+MbgSk5>VFA1@bUBKb=Xkak_c~WgeH}GqQTQ`LgUDeOzu7X1=J-@}`rC#FvzB<0lR7ll5t+ppY1J>=;B?<?K*FrGJ8p6257YMcpr89)Hfi{{fDSbd3rkOHHvO+{27Nnn9cHx~NFe)r)YQ)W=q!LU<JVmgf`s-PuhNBGBm5fOx+E&}<Q&j{ywQ!;}10nk<)+6)y0M5ayE56n%*=V@xe3&qI0dq@~`uQNS=per`7Z?>p=xHQ8mx7^^V3ne)3XNXhVkTpqpbNIKt0r_*F4Vwk@zU!C^|gXIlQ5C7F}_pW#9j_~!XhIN=YKx8d>wFfv$nxKg+}5D=_jupw?{Wmby7ONuK#*{dfB^z>zXMUwkHy|FD5wAB)G{N8gdMvD!yMBw1kbTU65Y#FwBtyX$1(578qEZR2qNZO>sa!3P#g))(}4>Vpny$eyv1HII9{OY%ubtoJ?M&rKtM?XveKEy`UBjkd_=R>iP;Df36rgaDx(Hh&3eShDneDo<PLUq&$#+03L$iCe2^1)*RKZxi+D)v;u(vH)xgjAQXc!qG{cr?{r;OG9UXrCf;+SFs67%S^XiYcGd2WEH`KsB}t`hK#CUFIN@Nzyp|h~7UI1CJ2V~$9sj1i9rTEV$V&o%kgU5x(+2}8r$Q|NfiM${OriPU=(_Xf>*EOC2@kaOs*Lim*lR+fGub#sp77*g1L&SosX@Fd21H&UVr#|9Yw{NwCm^Q#>u?-7F#0w|v;&MLFMij~1r<lXf>%}aCwy?t*Li=x>At|9mF7Q=VS(iExx$OLKQ2F|cCKzV`*?43B4pmd2e>tL2e58m?2^dZgBEGyV!bGNF^4|^f=@F;>2a`IVvu$F`tdn~uNc+J!-Zu?fbke8>?O*9SjC3{uTSnV0Zh|gyo!7>gbf-r7$QY|N?wRf>+=Tw{rg~)cl8}I*_ij8YZT@RbI-S27;Qjx^w$@d@=Rb}JiTyMa{M#d=q>z};v+GE;_60LQ9BKCBKGf5_~*wQbl&>wH@D1G!-LxiBgxKjs;z%rzOPiH+QLI1VL_HK!+;q24*I?PzKEnW^?V)cKRLT+tX$<qrDbPRa1ykwKV><xh{?fQ(_%8}fBk<%K(fG~Edx%@i9cnQZ8pm${xN=n7~M5DDqw1^;`Z`Nr=b}mFDJjK?Z_ItKx3J1BhqD~IX+Ep2fSZmd7>N9FuA-UtfAS(ZYFOs?_nsbnLDT<20;_ArX2`AMuRn3hevicW=`DMq`hbx)~-l1q%;ab0R2j&rTQ?d!Q`|cSOPI902j;Ej87!YW2ji(q%Mu5A8=o$Tv!?8fx4n7dMpZ153d1Y;7z8hwGw;asU~$;@dE5t3dD#)D}y8ae5&rD$+xCj{OWI$Vtj$eEvlnns)kjKcc?4Y2)wk0f|)`tEMr2R04LCc2c8j_AScgR{E#lsT9Z7_D7$d3+Y%k&N&~G$$?qE3a_SWV(-8O>1Sz%DfT$yrr*!OYA8VQ$;5ZbT?34J{36r9hN2UiwfMMJ720Z!Gp@1c(Mbv13_5wlZV^fut<NUi;T<t#LED^7Su#?%i3-PF6ew)2kNxdt6%sKkvp(j(+7zkZwt$?-v0fT`&-|e#HsgWYDs=I4HIeEt(WoNr!^FO&R(VES9q%a;pDKtnWpeFOC=JV~Y;UxQMf+cOV7-BG%#GN!<6o`LC0mg=!gpGYZbo_IqW8=`Ibi?v4&0ZASkYCG5x$o4(OatqJ0oED(H_-54H6vL**ia9Po~V7z{|w6|V49z^kLvX|i3^ESo_9Y|avXg2KmiEi4}zBn1Q6150ou$n10eCYDrGLp>=GY3@Evm0Rwne(1H0T?RNi`s|DQ2UCj9oy!OjivG3r<tb)BhJ2F|<wXB!B%^Drkxo}!?er>qfZOL}J<cFu{VQ;5~BEO<8wgJKzKtLe$Y@-C>DlY2Wb%hu_RCLXSg?wAu9-JNlhLDp<KP|=<CW9aKP5m+BRis&oOA;&g!n4<|f0{vGU6L1FN-C;86i(>-^G)Fufbses|AF#Ly78wQy<M&m`x`SR&G)jIohpimQ!j&xpuD?m-5hPw#PNt>#2#DX=X)EvVH8M6!2s)SbQ#8yw=)ol@N4f>0TRTZkOusrp;O{svCh%cdT^NfG`=0&W2Fb|VO~WeEV~1{y0zS#tkt9cbKf*x~<B*`z^CI!|6jt*J6qV<=E;R0U`b2UG=&&tk?oF^+9$~<q^A5*d%17zhl0jGPuSn3UCNz!khMa|S8emefSD9h5Hp6>ZyHpN2ujy0R#c-fF9j19;${HSetoB-Imn{rDMohsXl#8yuK?}?Qt<QT(bz)2`wau7jIoL}Gx+We)#GD-bx}74DfFPJwP)Hs9<WjC!(kcA*ndKpMeYR|X$9}tIl6Z^EOGNP&UwAMXA%m98J~9Wl<Fk7<J*o+AZaz!kV6k1^X0{1~NQK*o9I=q4B0cY5)n2!pWdH+n>Jx^FvB7ewgjO;PU927b=kJbt>QJAZWqh4l!NxXDlg$ouIMvbo_4Ihy`T|7?2PC|aVYW5s_ij@d-Jc+zq*%z6%t!$_y)P<xEt{{W`j&0_Un$rEFExkSw2Y4F>!b1kzoe@ViVR87<S{odz(td-d=?p-ZC5!+p(x47Bl7i<d}_etrDXiTMYYc;Cm2a%M}lE?UqL<;N^@wKNe)tFdpi9{gbOzg<YrsI`;N>?npA6MKl}LU0|{Uo*VUCN*dvasK5K^m^kp`d5pvn3+7TtE_ha!I#!FQyJSy34XxQ4#6il*Mll*fiDM7HFi@Ry4>bQT30AQg*+wcmP1js@vkdw!}l9JGZA%L+-6l8&h42WEDLn=|}1$PO`ScB8;b6ly}snp82|AJd73w4@JeDbApr%di}m5@y0z|HVF|7f~vA6@tElXJC66-5+aunwrAenC{d?h{`%Pc`3DO=UW;>`|ln*e&5K57^(PqRo5dB&QRx_%NUiZxM9$n{O@)q0%;mpv1~RI8u)i!i_=gH%4e7zU=#ye~KlTPwf*fE$8Z^Ioo*c57R~4T%s&kLf3=|4$`a%h!7FkHS=Wa(u9g?s7)oi*phWsdM297i_?eDpbXB@zws|{d?k5mtA9X>Ct@h*quEf~6*>3N4Gf0j(mQ?L>Sm7bJD4V>W)+i57E}>!+W|e<p<o!)*_A03ciL5;X!%;-m4_!#CqnDM=86Y2eLhQX4TIJAEWe+d(c$|S;}2K<kr%xa)P~9m#R*g{6l7|S4ScbH62w+CB`H~Xyh<E(jRM`s{<T0dvT<F9O;g|^NF6#7;FGA#Sp=t7IA7;D<;$ST+v#YJe1KoPHy(^@hM}o#2F2+|R#OEiSb`NIP{=e-j?e>^X5I)QwENiS^1!Z-bGu<eG3j4SD-$>95`1Zq>kJ?_eg+AeHMi8o@n@htS3~mJZU+WuvY7)w_E4}A2*hAEU%U?>2?=rgg(-B1pTgDze$_#RqYV!iGhwxYPP1ix)VQ7n`Y0*muSXrSGz{C!BiswHJaU8~IXq=Yv=IZ_hI@L+&{O@g@iNR}x8w%y?QBoBBN=$N`X13RYJ>3&p@gS|ig_(t!kGb$-e<rlRx*0DZqjog|Ce*iu+5wfv)c~vnZ*0^fH#`-zSN_6?!O^rI`tM~imv#1>I<*x5cB3w3+TM6Ts^@yEd+~Jm%|{C%4B4cc6EE8LFC`}#i|CJ;22d9oJLkVRwy?{)ohc^rZ%f$+{EP-QDHKo0z&X)ri~TCioD7m%)pT;T&?Sxn(nH;*4U_S5I9=<5=Y<N&AyGM`$96};yypGPk^}4-0=~iFdUAMm1nVaI0;!oU85_qC``j2n-_q|Z@L^}M^g-`$En9<f_Mh)=FmG~dgZgY=T6&jn?UTrh-dLYvT4hk&C#KodNT}69>DQ;Af;URnd%y80!FlGUsP`EIril=Wf0w>nL-PHqLpHgC%3sUYo-R_lTDdwFypE=VJqUEa`zqkVgdzbcT}89rB!sxcd8H!np5%8S=Z6)gbR}Ae1R4n40S3)jXpU#F*C9+#JP;8t-vgi7q?w1_AJ~-*Y&n95H49>@022Ih<KY`Cn(tzpN*;jEZwBXJhc9Npk4nfK=`jaAj1xHbTOfka&w43r%W9fAQ-=`>UZfb6WuZhq6djtMU%d6=^aEun|~D~1a-tHZY;|Lx?hyRz4GXc))tKHVtNk$I!Y(-8WK_sh3RldLdzMFPiz}?5}TVuz3aXS3O}_>`7>0S%VmaOTvv>@tEZf)8TxnOwEESzF}fsYTvRs>d2-}jc=FTfL<5dsX1#Q<X31IU$X8{Dms6g&$03$40pxuN)YzoByacDODvZUd>VOC}OZuybwY%;mp<rxA^tV=e<}uva-=M(ojI+7SE9LcNA=skY$SfK32W(oLgTD`?QY$bUV8u&!^V@_g<3alyYh?(6(rU!U%=XduM@$`mY73l7h_R}@1A1OVB7aziNHebn{{?;J?(UmgID`(n?xqFD{}2Qa-B&n`V)l5^)6|-4e*c9)e*+`8@h4lB(Ttb$-1+FiR=SkqRwl2yHD5<c?uw-RaL)^e8W`}_^1fCG$SB&Y$isktksGJ$@{IkhO<gAsN3ZDr_)fx9-s~9>ZQ|F$Jjw5AyD+|YcNU}v*9A!EvU8^)pk_oleY2N|Eiw+rxmGIIkC0g5nDvT;>DRK7xw^HR=v%n_+X~H8VrEmN<s}1^q`w~5M&jxfYHNnpduUXPm%}+ZYR;uH6T>Hfiw{2YS{|-?+(tv}N>cJiNRNO_SIpF4Bcz=S%{nk+sX_Y{o~NNt#s)U2BZ<CZErfX$i6X(|m;u?)&@xn5t*Yl*`;&f3Vy(mWfvlxg^N2hlfjhiKc=0)^Dd`e8X>4^iF=(n1mTcp~sgx=M$=;KnWAlBp7gYlDSg01Qug@}+$SmtkzqNl~-<t>rx8{o`e$)+QI!G+IlK}GF+Li5%!K+Ir@?@Gk_Ye6R7Wbh1Vt!HBjw8SOp;O@%kWFQVynPn^F~&heO}h#;^oILA;oNq2o#)Qs@#Hs-lG;U<r*W}-cK{Ev=v6|Y(X}L=xAS1)V@WA+`w5l%NAQ_^nb5YJ??j6ki0Nv4UP<ey?&hH63^Wm?68Kp(B6M@uOfgDaVH|RND%>Z=gFmkL6;dze*Crc)pR@LAfX-B^3#pe_QGBmxT)%M0t14;&7dYJJNUVO|@DTdigF(j=_48H{1@kyH!6DB;Y!za!R0?dk9iea%4hH6)#mw1TOOka~d%>b?kUcmdrGHdv2YEFgdMa*4klyW2rv54&00F8ws-8elx2g)05Dor9JTS@x*~^Yq1A%RgTc<$5#`MbrG(Ul>kr-x)dz?|4yWlY=0*-rTZ}g{&zk0&KF%<sfxi?y#-9#X`cwev=Bib_CNRvGIQ!e0E<tebX{?p|LoPxEDQ{@}y!$rSMt4PR>6Ml+tOjLkww+=hD4~?zhvbT@~&3t>IF5}5p|7_aFd(M&zg78(vs5tK%!&C#Ff;3Ca8>=#=^d2mjH=|<I*hp4#{IvOT%r4s==x_?Aja!0#YA9#Y{)<HVkAAi5Kb<uenChtepaQ77HN~~Cf%355X60xoUj3gDC<^KJYsnD)Rbb{27U`oCxgI^jAw9Gd19?Cp;1)uplcXa83>8d*(*1lWd)R|;M0~Hi2FSu2AXk8Jw}2p+e=(Be?i(|`ciXc!xU-KP$^n*=rNbX5b#bDDMdJBLKwVH77wOAT5JU;tG`mRz$I6Xl9yq(NQ6*k!dMiQ>Iw6rQ07N;KmbmKOH-K5;(7N`>kN38}LEt#Gv8xCmtSAom=Y4!eCR?qs?N7=R@O%^~1mPDhlt0WXP~s$DOY7EK2S!umWvlpQklUb6!acp`h6!sQf0xt$A%NEnL!HT_qVCt`z9cV2RgGe{L@<Wd{Eszda(BdW`O3bTA_kWn3%**AXK?Hvd})0MG8`^yrIotfSrF~-%zLidWhaEWH82A^QF<<|&PI#u+?su(zy=n3w6O3N_0HpwNniR~xNfx4whZ}o7#FC#1pj-l5zU!R6UJLV2)t87o1=`vZR`!YIlFi#{xS4?ys{L(#B)ypAF*o~?9Ass4~lKi>zw@0TPga54rXakhHwt+j*t~N39VDv&P#Ywf<`UhXiHH(p%ndaXiO73w4A)KR(cCunrH;^6PY_$_fFRrp@(&$dNtMj1|oA(*S@aA#OQ`E@j%P(1I)ZA_4v(&@wgWt*TM;m*R)9$XF>+Or}agqb<wTr(>s!ZPBax<aCgmixvoh%)j~2c2spx<=}h#_%nw0*cVwzq+j>Tzq-`uP@Q#Z%F{tBDLR+Phfv1<8Zs8PsS{u;}zMd<%?N4_S@-=v-20)h5kl(b$dJ5{u{b5HDxRa8Yg;`tGDx*7*T($YwHjA)pX!`dEwFm2j#P=$Z?glT6Sx*7-&zbO19!*;(l_$buPY%3_jMiAaJ6XYD2cJsHEn-vib?$a@<<i?x=L)Wwn1XjWO2Jt1kf!Bbz=OMo1c<f9=C$ulr9=WcAb77k(}ls{4a~S^Os%$pUNh!X?uHs=rA{EAY@GkJR4}aaAw`oI7nt6X=lECrtpZZ-?$$DBI;iYm#R_N_ezYsPPlt0%ydJv~g;wA`T5$^ey)U-qoC9nno+F_9^?$_;G=olQpQR#6vs9_Yq)iA*l$Kn+KOtjX*ScP~ZT+~BPPL1^c?4D<AuH^3UyeeuJl0SOO?bp5d(>iP0lLq9AOUU|3&T7x{I_%#XS4(mvE?MZM~I?&M_T3*rX0a?b<R2qV@s#|!cQPdJ4)eZKvk_O4k|=B;q43$2G{ft10{4m+<3-E0;1rzMNxSy73R||PyOUDGAP`r=UQ~N=YWy|zgGbKdU7kMZnGTRsA)*tD0kMXvC?NG<pNfwDleR$Lb;xV`>&-6hVDl@IshxEI#s8!v3DO)qXt6GVZB7o5ez!J(F;tJ+1NX6OtrMQ9<6Qlx1gqdzDrn(o3`<~6wVT<5tLSkIIUyas%g17!Xm!{jQ7JleBe;chM1f3f-!sarn^e?kkgp%&biD7s+%&xU~31gK)UNN(rK(`t#El7XM}0G)}C=@XtTx&hiu#?L8|S5=SeJ1XGhISddm%xCZb%e6fKVpW(f2q6};fzv$u|Su0kB<HjI}Qr}ox*<8sq2CW&Hab(y?e&0Y^Sy6v9J6WdZl5_qCbcZ8cNTE~?mgrAZs)7vT(FCnzzmFNfd43O-u7PLySL@lL&g|8?m%DKcfbTN%mtYx7XMc13*sQ5w+%Hyt3RwT)S=RQM$Ty_8te#(gxfrhN+x~s&NxFUXVbII(kCv!-7I7w}rHQEYk=Nu3<=SpO`{#C^Yi*p_5%w@z?!&2;cmZP_X=BmXq&&4MQf#ntPN-ZQNHwS!$2;cD_;}Wl7hTv%0I?6K?Yk3>>w}DQTY@kOY;zCiO;xhK7ipyVU|LfAMalo|x$b52X{QGAA+3~5~w=ZLb=3gfV)ZND`ibIiIH+F>P)znB<SZ3<!oE+t6+_cqw9?;^a0S&E^QjWP-DVk8k7q5?HR{?d__XW;s=q>}+(S(i5%+`@j8wH~m!3QG)1@)C*l!wmD9l)l=-LkK+Ia5_~cXx0j{6vK!Ca5au<l;?WY}w+U>kDW%NUc_}9ODKlO3~V?#CY%*3invD@f)cK<JZoqQ;Z}s&YU!YQyq;(S^Z@IR2);AmjPn$If=^1m?cexnb78|lp|?+&U`c-XTWL8{i}$qI}#=zdVTT71LH_FuYZY#1_nvx7nLL&Ln5^7!;sryMd9;j@lwyB!v}u;5ITo5Wu(?NG0z+=Peq9<a$x~NjpUHiH&B(>5d)X@KmRW->!DQ@<UiRhA*Rr!8$*3nGT4zpKUI`=Mn=-km@f{{2a#$PLfJG|>N-ICu(|+XCGE}GS}ZDoWN$HOMczipRCa*TuX9S!zgd!I=|vR`6AKpK-Tz=3PE|v!qvJ=hVbSxxB2Z>%Or%_q0ux_R?CY1K!lw1d*0ygGg6A6{i=1w25o%&b#L8>LSQk(_z@@wY;EgOx;i_YkNhPg`%m|Zn<z}Qfga9Z*AsoN*hIu;R5ypx}T(;qJFC>;cHKm~ZElK0K&-ffA&$;Ihlb1;Tcl^A#N3bxZ!o0Ghtzr$dv8eqKgB?;YS|e)tZsIccY?22vISH<u4EKRgb5qomTMu_}Pv|G$6%&0-T?Mty2~6lM8$B=5X<VW~#sBCy7VeMG0$#7u2!+P4hH`8TYNM@Nm#v{<byV0`9-yuh<qY}x3>Ru2y1q@vbSC=-2{YH+9qjbn+pJhq=4t5%m}@`uesoGVN)H-W`+8DPYVk)Wn?&PA?gF`w-H#4exm?0OI{vrjOd|##o~Vl4r7H-u>0tIm3g)`@IYOP~J#GwZQW9aC?J($P?~6%89_KnjNfKZbdBom4a+tQ_Y*h|;#ON{WqFBuhrOKh!qUP_Ku5B{2dJ15^(H9ZerIHqnE0Dw9g}CBq2g$c4R$AItWFjjQTb_suKH}{-j6)e{9Wx^+wVdB(sq0^9r8k3<a`S3zJZVjJ#}~F02vwo*@FSQv>kc};$;Z_bA)X4@*_`)O!O@8IlPH!sI8GaD=66x#d;JY4{(F)0a_D?{SqbJlcqXOk1H3p8wZOU)5HMF;gM53C1MtE#k$0cl)5G#Coq`eVb>jk>)<}S|3CSSQTjBnbLM4!ghikC+W&xqT8*icQl`-DO>+KFqES$;IwyK(k_^lNZ@IkielsTl^Fx}8nHp#Bx@-YvY87dPv=cOC7tPm6EL+;aWtkAWWu^6yO%5A4vW(M@+yDC)XXPRp$OEna7IWFfzkC7Z{#JnGGxSu{s_pK)FgWdIgx7imRS6RFNBIeFe1DF?0x2)YmrbGQ7b#^bKz+_hTgM)fkWd<8KV`RUG%LASlwI`Kvqz{}%gOf0lnpedoAfH*L>RL*{Y05oP7Rrx?2%2D5me!pRKkN^EfoTrMUBmr!(t5mipLgXyG*ZA4mTjB#8q(UuWUqbY+#1_6j`n(E-H_y9$cUrhTl-QP@L9=)hJ*1G10D?pBo|!RQhXcJ<CCrWX_23nBF*AmPQ*`oRJWZgApQ=<xD{o+#Wu?t`OWpizjlFXBn!3|XSuV&GzfbNQjOm1;dWj;D(Jwz+nv&U(Q=le+uGug3Xt>UUU6t!{2_-pey=~e+RR(i<bS@LSOKPXvp(O^lYP_@ql0u%DA`sf|GP)*)`JB*q+vmhkWwNW_n`fn>yt%W!E?R5a!bZ-ix7Eyh`1-|jafLlP&3>{(M!_36`Sxi2|Sv+XV@V!0Vodoh5*GZ{nbTNL_W;L<v7!nE(=;=BlUC#c6NnuEigT3eS|A*K-$oiTC3$-ZAaB&okN#8>ZXU&VMq?3)cCbdl;81=N^8$?Zv;&<Ygj7tpAhR~k~I=6Y}dwy2(sWZrq1uAok1%`aqtJ7BXnwF+s9}QYVXov_>mw1Uci1ASl~{tNvfd5N1==~8{D^#n$)h!pmtago?KX7V$cZ^ce+rBUC8;h&w(v)uT+ReQ$RtZp0l;*SPo%;<|Lz_onT_54q5BQGTNXFjt7~tr`}xwV4_{7he*0^>k$Tn4$2ZC(+x__7Pn0ZFTh<uQ4|8FIBNsQ##+atbD22D3FvNT?nA#?(#(S7gIv2MY4txTaX>4kk#Ee#;(z_U@p}Q~aK_LQ;7LKQs9yjT87irQvFINvo!PWUpFl)MoG2<}4lv-uVqcz3X9J*0&#ZwiPpyyKrYqnTMYq^f_=w`Wa(>~t`J|hGse=()Xcmyn;RN|R&`!bm*wF9fCx4-4BNtX&HGo^8LAB>6oWqwM=Ao^RNewY_`gQU;7`qCsZ(yk6u1yX-pT36*1BJkl<DIn%d1;{6EwVfX-vbRcp9M<fKEn&TBOw8LLM!&$PoI*ORG;khY)$~~M{k1Xk`IL+8;Ad)t<mEnzLINZLC`zx>KQs`JXsC@B%($Hg1uy}M=n&R*#^u@cP#7%TfW>b#CN<G6a@)%R5@4#($t8!9*Uvt8W^B4;B6rTop#4su|Tx_e`$`h@glHElW6_LNvi!>?wSGfL1?nzZno8FR|xkj4EIrng8hP97ao1K+O}@6)5KfOCVF7dFCB++M9XBkeJa%7@<EzF!%|)zsDyN_`MAW4Sc1u7k~EUH4Ca?19#`t|9;+`pawPJ94MS3!92N`+3FfWRA@s}sPRc1F=7bO2EU+9W{ycCV$js_A90bD$g!T)EQvgjF3CW7^7P$0E@QUwzh|)ijAY4$5x=P{x=?)H+NC;FP)f~aP%r|TmZ{e)FLUW{)AV0}rFQNWAvef%gW?s$)4+0+X486Qda(u9_uJ0f>UCJ+ruH;-@1|<CT(Y}A$bDn~GW9uD5-%W4fsPxCz;G3~x9`rp+PlkqGmMFj~CSppdI|dBu`x7_4e_*e@;<i-0j#0X-gOQiHa(cuf4^?0)28)RF82U-u6=bz)LjETJ4l4f%x7S2V(6~*;cQwgnQtZ;23adIFB}G~l#IZs;V}@D2Oe>3Gm3eZ+=yVs&mTW)7!$nx8OEc(r`lc`_Ivi80v3QKF`h~BkN;{Y!oA++SXR+x+U>oAib9zIb3xd2>ZnDYtm|y5ax3|Koi1Xz3P&cM?94Th+nKd2xD!Y;|{96BdbAXd@jYtvpv;$E2Fu-02`I_JlRI{S2+MzOY#PppIvRQ1ypw79tcC~>%WraEP`}61`{S=j5gv$eATp(5U5Fd0M`>5x6k7r*3AQ<Re7Zh=qJ8V|;PD4A=j16sI2&Oij-=-SLc$2cR{sG$H924OI@pvJ5CdI!bLBCuW=#0B=6%go2<C{M6tKWy$F)g3|!LFq@w8T6eE}%XbU`>6=ma?)Ar(L8>epSEVoBg(uKhew~lrP|F8XA%+aCc1;RF(z?20FtAmQHM_hH%b#nbIQQmDATov&I*W#%GbNZMiYY@8?PDv$Wjp1hX_&JkI|N(4f;UPZ08{JqXdrh{qpDharK8M!MEwpd?O<UMU-WhR=Qs{O>EKa;qHVibsE`wM2zOr_?`OVEn*^Y!Hnx%wJ;ADa@Gq3IOP}jG*)NCcc0V%kQV1UmNzKUy}OZ3+cE5IQYseK#-*HZntTXXpFU)4G+Ti%o6$%qx9SZD?XqET8zKRPB~c*nBR0V6|iR>U<m3_QwGx<npIMh0i!*Fp;xI3g@7g^=@J?snxz0x53ZV)k_>1+8b(LquSv({b82_0Q?VgBMF`zim`(5x#rxxi>cgz^bAS7!w6zDY9kAW>M+sq;4jly=!JjqgX<$}PJ=9VGqV!VrwGLOvpXd?)lk54r^-YVzAK4~A<Lg%LHfUa80F~r9w#nOkNxQHdC)<!&hKNSEJpG5hf!d_4TGuFd?JT{8to)I<1j%x;WWFg;OWt9jQQW=3h3wX(IGEVmjM$+^(51TX=jN>PVXiXqf0gi1rDFhM1;Q%prNtMOZ37SRJyG#y6bS&2Q-ME`*fI$fO1a^C3mv7b8GHTz<tMeC{+B4C+_MeK3+34PHo`c7pN&ezk;oxnoK)AhPU0j|_h+YPD`3muD#t|Gh9$w7@V>g!jUg)`H#AqQc#Sq=n{nBFxhw(#2E!`*D&M*CwXm#onzDZZnDo|~Y+4YuL_jkQ`&yk;%40nko7q~>Tibl7-UtzF>5+n=_@1QO&iVIWylq;Zp}|7A$V+ZitqfBNtCX#(+>cCuN^ad}&IIXzWp<ed1R_U0Ja1CwtdbY$>5;(7$zS!Y<#-f~+=nc0?-j6t5qBj>H%^?h;dUu~a`aj^zeyx=|GsHIImytsj>Vi_A5Grp|8(H^A%tTLb4L>MmC6(X5}LlW;Xx0@`ds74v(hCF{K8oDr5Dk<cbfx58Yw@$5mAa9MykrdLi>R-AI%;)?fN8G(YhUdO#U_TS1_`gp4XSGv&({S&Qm+k>QIfF0h)-IVordh%5BIFsUDr=DH@iy{m;5B#H#C~?*bqeV9i+7{7!Dw!>dKht_VhQ;n-BSk|!13???iR6yjYsMuSkzV8b{SE&Nr~UdstFOi&66$10=_%so)9B?SDV54%3F^;_owzm*65WlbOWCo&@ao|FCVECE)On2iGzb&)vu*9aX8fk}Df2ScEg_hAssZbRQEo^53t9#%}5Py-v{6NEj*<yWZ-DA;u!<oBCc?zAQYtWOq<ywV!n#j4s(v&$RR$}CX=TPa1Pe<kmC1!ZOq4rWsrX9*b7UNaX<uoZ=DLQN`=epLC+vb&HXG@bp3TVmYRN6Fr-mN9P_D}OQob}j)YQ754Edj+=^KWkZZSR|(O4-qa^4+%N}F2EswP!5|VZ*;lCB@Q74c=Frf*B+6FURGxx!+hjQV!2an6`o$aCP6QX$vKJ3QkYC%Fb^Pu{R>q&K|)5}3vC;WB?b*JyBFDmMXNU9Uj8WMHIS+_s<D!jsdPDlR|9#exXk@mA+9Z21`QOzp)|^TDdoVT16o>;CH~#9(1}o|{yofTVyCKrld>J3E{?8p1n%uFK9m^V+{pSW-?2(SMQv&EAeInh)!$_D{+S<Ja({o&=BG@>+Q@xU`LkC9NnQ_Y-njXDgnVYYdgfwmU}!_7mxJoyeiAYvrd!rI&`;1xo3Jw#gQmGb8RW!qo0!Cgk;Eu*_P`P=+DWkB1jWDM+*5MW+uPSFdtXFc1&!YECL64l5iLNHjVvpynYR>04Z*t+oCTz$ceRo@5;gr6?9_I%A!C2zT>|01l$+Uoa0Cz2XnBBW;hR{|1hcuU46FnbSOGRcExcZe(aMwqswBupg=cZIg7;~Gf41%;{@#vGqy4R)>c^QveJV-c3c!)7!IcR;gmDpGnjYCJZTw_YWq4No=rM73Sou5{_eClen?eQMiNIKo)#Ls&K>r*$ueO85E2{5~(g20rjaNMkW`y`X4}92a`4{BAqY4Y*KxaymM@&&QIu`f;B?7RUDY*k&=|U;l1&%>+mz0uk_9W20yTO2Q=Qwkw_nLDv1^BiW1rTW26*HH}U7t!0U4)ieBUqYO`2Q|#QcQqM{qcHo@@U|MV%UPjZ;ph$x$%ix&Uq1oJhE0X7CrY|d8`)>t0%8#OcN886k@;t!T7grE=a!d_P_V+f{!BC#ZU#=auo>LT<364@)E5#TR)wv4yh09W&K?$OtqmuHjLW64k_GN4*|TIY@{~x2bl5U;c)N4Y!S(Fq?+og^=&JGrBvnA@rf(zdBJ~)lMvbuzD&|PYMb#Md@WMjaIU_XV#=Ns8g&&Q^));cH#t^?79iZgtZeJ1J7T`|z000BedZD}DqUYb#bW_}nH3e02EWI)j@Y3<yX}1136%+`(T-3YY8;h8-#W$;j)<-dCt+JiRir|grC;suIeo?rYgl313I5&;^dZ%rn~l$!va^I}U285&Y~h@@bKHz>9&a);zCrsqa0#-Ssp5#pKcE^bQ84}FB8kK}O!E$5$<z(4GDdcc{}69#YS*^yHTbv^4&#)UzJIwTFYlKjth56_jSo{!SwVPD&}Ppi2s@SjHN$y?1fWgEM#i!Vioo$pWj5T%rG`=_TlbH^u4ANV3L*YZ)#_TpAK7P^!9MH?`g=c$6tyE-0xeSwpW2~cJr={Dc&vv}D3CAfK8k<VJIyBxM?Qm7*9Zs?Kte&qY+LQS7d8sG*cc+~>4s`PTWTCoFQ}Vw+}I#P0&Y5H^1UjG|2f?d=QawpA$|EuxJAkX-LJQ^OyY|ihz)2h7NMwPL(cmvR#aW6(Ur3Xfwl~^0ds(k_N1*uu~*4^aE_Bb-SYqyg2Io)xC0<r6&@Ofh3Dv-_g_fV2<tPX#N`GJjsAmPm6dzUT#@T`SH(q&YiVBN6Oeb<lnzUVU4r~n>QgMa9R|_MK}cZ>y$rPK5YlgM3|Ki_Opp}yT&W>xqNfu0EC~CLDPAl>5c30Q@U$2lqE^X2ZKl%dXwlE4ux&v>1e+5ezd~xwp;cFYCmi|TqDTc5?y2&j+_Ob|*u3gBr4&4X1WatOykt&Vfc<K)Afswwbt29g!M=4bRW_-kfoJh=9-_BRuqllBqneTXU+i^zgOt^l&!LTfg$Z>x$*BkgcdVW{hW#~YVS7BVcDM`?bf`a*yj&iSy<tJ9{LVi&AOvFFr49zUe5v<@N%XBXbf;((?eeEX4o$riSV7rS7?+(kgNMj&`XiDDb@(cJ^JGRr*XX;J4U83h^(Ja@pqxfe^snu{rgzGqYUkrJnmXJ*Gpc6qETrLTqYX`nV0@RBb<KjZs;X-&S#D@d>|nXZbVOEW#RtVilMUdL{gH_)L$ZCkt~J63I*EQDG?_gSw6cbD)pfhZ&9rW+6rg|^Jp3p{`|-GQ7cxij9Vg-b%~j|E9I|g4;=@ZdULU#<6>P3B!01)LD%>P3B)M$ZuB7ZN>N{qlm)@8o9acXt_9>*5){am@NQy^e&ptW5GPVNwWaP8}EU%qgs`tL+Hjk}k=TXkIW5#N`RR%v8XSR!LD|tgI4}S&&I>)&TeZPttC}pZGvw+2jIT-~^tO8DSRKri+*}cYPz%aYnaONJtIwBneNdd-5)Y3bsG3edI9`<)V><IKutHa_APf@$aQ}wV2Dz*1RMxEX2l+OIBw^tHnM({IJOKvlqvtefAQ5e#(l%ma0;(EGMGpm>0?hvsKtV|S6<Y@YNK0AB!X1T#lJykb(q21PkD^2weD3!i6KyblDjWrZ@Tavusf5|CTr{eAs#iUL>j$DSSo$0#fEPf^i`_-H)(JDf5YNB#&I%p}nHS$Wq{+pDsEnd1B(N9Qd$;Z%w*)R!3dBH?bo;*5!&7b;m-2T#6KT2P2U_#-5@{<Eg)p|#*<Vel3$)-jec~k$);lBU{qothj*+%i-A;BY*=v~!0k{$(BYX{OJ$d)Yli<Sz1K;>K<mF5_AWVVsU?7IW8WI$7-Wi}`QZ)koeBVDD;9?2$jX%fQ+wTIw@3V>)AQi7#?fJ)&52hz9)6hr}1-B_mpR^II;vzZ%2U<4A8jCr=vlZSfKP~TMdJla(>=U15ctVjZmSXfRMjE%0ldnS0kubI8kC+QA-+X-0SNGExZrysIQi4Kykuw<*Op7*p0Wjfr%wH7Kl?kF1pBA~5$S{d_n6&=}=OlcMYvoV##Ae_?HC4N_DP|i5tfqu>70%i256eulUdqZw-ExdJ1mk5rU>sq503PE4<EO(;i8Z}9i{Jo}a8X`$pr$?k!lM#qn6V(Y2irw>r0vzufeU`f&!EQPtBht2_M6E?>dd~(nQ%R=Ui(B*auaZWifXAw^1Kb2<?w?ovk#D4*2J`?&J9a(?$sT9k*yLF8ERFrs1*vRTh@LRM;7x_@DE+FA#EdQ&)i;6OM4f~#=Ql!Liy>=4#?WSA3&17?!-y$bMUrH&VsK_!Sw}>RC6@z4bARHN&tfhJcla}iEuJjBn8R!`ywAXm*2lUtu);M+t;DIve~pg|_{I*nSy($Krfh|~yvmZ2H!Ck7hJCeaPu0>#EE>OYG}i$_0d7+;ePoR#$WdCTrU2|dcJvJfs3~Xcz+nkxz?7AGPht_qBwnvG%1f812INhGRhofqx9UJ(|E(#Gqoqaw?2;U%nZl7f)jkl{_Blv!VtM9`L!sOcfdq0jdK?0~swCUEsf5VtzF}QbLnh&PIJA<m-nF|aDee53gjouNEMjX+d0hoD6NeptmEN-(J_)A$3Qeuxb+j`%l(i|urv;R7njk1H1IaEMgA-CPAh4e>X{w^;>?9F^^9I46Gx2y6hvtctZ_?A~*~&4hE=c5cLi*Q-6J7Re_?{$TWYH6*OzZ48!xp{^_2<<SJul|_#R0f@Usc9CB_1*>kepGPC^<ZB<N2gB@n`1|JS^myQy-2{;Zl5WR`o95-SRkvtjPBZ61qJou!ZuZFK&Ii^9+SrN1v1-E@UwyU=q#j>(yj#Nw{$w_=DqOF?aK<-^Q0pRe(hqj2!@y!BHst8X50aDh|7s+2l~#bs9zm4aP>ii|~PK`9rPj<QhKM2k%Ae^-_*s49bbX<3manVpYLnl#v|*2qE|l#P~r|!Hy9zI5zrqHrWL&Ky7{_8&q+T23F<t6Vl97_@!?`r^_IaWoh~!rPP2aXU!a-<3GSAs{Vjk1@4>BT!^PjL0lZdG>}_+4%m@eOFt*tnS@|Rn&tlSlY~DmWmi?D3V6eCgPZ<pd9gisk*PC0<b;qR4ky5>J-t_v9!qRBZugt$znyX-m*zqZlRZe7-KOp!M^~K$yWuSO0>~|`#EQ6Dj&Rn3Y#UY;8sy`e(!A_%nGY)RS2E|5!oHxX+>hDJ_17v#Y;};0={J)<5MM48dp7%(ivc^c3|$CRb$FV~*Y(=-l!S^+b!P0+LbI@PCefU;v%_s3XXn-AfMsl+g^6{~%q4$_7%>XQk?e#jG|`tR&B!0`o3YkP4MIR+=E`|bH-asM00{!7Yd^47Epl-d`j(g;<~m-*zg<Gb3)EtXxji4+Wuf1A%W>#-;ON|kd`l6lLOv-cK6+jV+`-u`Du1Zj_?Z{8P_4Y&F?QK6c+wLtss$S@HNYD0>Le6=igB|{bdC*yo7f$7b~fx#sLGmOgrwA;h<V&jxi0VEkl7n!Di|`n%+v=*UfshlE#E+$x;|xPAj{-)|0kNRX)x!EqySm1PO#(^6KJVF-)6URicx6u@q<s&#PmZ5R?++Cl3X&O%CTer3PXv0YHtjb>JnTeKq8W8zD2eGVUCksTvf@u$G;hHDQ!IeK$NlGY@ceG^Bb6_nea@p!sz+;XoQSCl()^B4JG{g?}U1>%dE(ABP01#O-iI@jF;_JX-ps@`k>8MfX_<SSc?%CL#|WIB;M6b9$TPDOAt4FYlYBV2SOEGUEabhu|pa1krhMu2z4g^F6Vpf^{6DKNzKSkj&F|Htjm8{00S`2ePvFzLDdm0FIV^M>s47Jq%PXMB(?;uOEBsbhg}It!1k@!jHY)`&Vt%4ZccMKlrWts@JDsgiuY-eL7J<eN{b+ljnVp5R&xA-$7;S_RQuXfRn>lM0)`B%XsR=8VZIY9t1p|zl|2zZXcoU9aWsf4l@jB)S~QJZ1LIWgl|Vpt_Ax9YO!M#vJ15m8#HCtW73l66WdX&fSTe+rhcuk;<C9*va4&xjJwBm6gJ87NyP@>v8Hz5#D}PxW!;s1Za}SBRGYs5_ed-lg5+oKsZseyb>$&`}{6G+tAhhblRO+lXQZvuZ&rt3n$pM6K$)`)JcnyEHr?TtDo8O0f@|A1n?VdEE3#19h%yWv7A6==eqWiK(CzoKy8w((RtA5ti4Y@7W{(~f}Bc0-rPRLRtm6>NvudWqC#%_nKadTo<mzdE>V!@yUhIIw_5Bzf>zCXAHSJ{1sO>`BphNmc?xp#f%hTtRtS$2aiS`;bYn7B9W=czOZ7B?2Brf>|?av|}Nvw;A3mMi{R40a8tCn0Z%QnD?LC3W#G4Y&*-M6b|hb-|hthRaiYg#5*IEN|i<UEZ2#)!Rrt!&wEIZInykmv_r7@wQAB2=fphmLsM4DnTxH@std=fNE4OKuZNsAej*7r3*LZ3che4xtazoo2BcT&mTr}&x*PT>GV418Z*cbHp0Y#_!~9ckQLxB`F@aXWp(>+;231*ptM}$sfd+52Oh??1Z00tT@^#JjpFRxuj0^&x!U)pT)<vO%jBY+t`lhufeDQcu5pRJHf+F*3(b3~kmf1pSze@DC&T?}iuz57nkdb|yqh}#V@(|e{)%Pkxean$H*oj-d1i>7Ux0`hRf3x+{YM8Hhl;@)Y-5w}*R_dS2${<mp8I92w~y>W!{)@n2C^pRT8azrhNEjLAXAT3VAa8?g|cPX4T6W=RtB$W{^lssUulg-{ZBG+1Mcb0OU7?(CBT6%?j-pb$3lzQNn_iftv9C#R(<iciAvs9HWN&Gl$){VWQsahWgyQ#Z1Xu@okCs!&$H#jz-Ovpa_>&GZIxNt659NKW)cY*`IX`kIXjD*m>XxN$_wEKAP>;fFyX~@8xv8hkJ|jNuDsicDT(C=v*p?Zv#u7JGBpXuWyT4DE<u&JZ?!7tw>P*W-WY(hJz<(>`#Be1P!X=`05qnx7|AU}TS%lm6nv`}I2bCRTajvVPPb^M@h*WeU)K8POEf^mLbg~vGrCZ1GW<p=W!YyfSo(pVCWW%^+BFWrbsXhcHhIpX<SA`fQsF(NohT=DZ6sv1IlKUZPatTcaE8`YpZZreWb|42P1`#tqGysP7}3TM-L&{=vtkF`fdU}H4Xkk14z1+t{d56NW}a;J07MY6vOcuNkTH-H8%j4$oVcA3E4mirOJjY=0K<ep{D$cDSmrct^-D`N@sk_>cP&6t^YAy#>Pr_xM5h5e0K;bS*`%W_AjKv@7@ot@0Jdv1IU4u4oEuWxK^^=sa>(@8A=ZKZz)9iW9TM-U{7E98_(nS9CWwE~&dv*5fRS6*O+Yk_0daH+p+HIyCi9x&fzzkRdCeu7Q!}mjXYPvicOlALXc#9Q#9QK@U{DH3u|xWH`*RN|(fKwo6l+!xbKPp$RC*Qtj-n970Z#XbJFmr6i1wDyo245%JcP!^M0r_LN;|lgVjk-^re6Nk>A!IR^CmCx;d|_S{d|scnWhs+lC)8i3Wc#Y4*oroemFT~TGq^SeZ|f+!}!6NY`tM=(zopVq1zk{CB6eXOiZps94FQOheK<7Nmb>QI)~xhIjCV3)Vr&DxP<(FfGT8Yr(YxKQN{kNXB|f(1=_B0o;pq@D~I9rza%@TpWQ0x13LgTgIHX!L}ddl{_K<&XF~HrZXvb5e4Kx!kvFfnFtFUS3Uz%>Tqj40GY2ww;fsDZ$gp3yXP3@E85PwIx3Vh^`0C9=lyApgC`?lIugEqxIGP7=oCNVI%GOg07mUDDAZ#b23_@lD@o+);FT$pw>O95!CbgR<RmGKg;35sgu>pFhlq`YwUsI37Dcyq8k1N<TEp&5Q;#wK{`fRMGxF)P`0I`Yoj-4*_8k5$~|D2Fgis>;=!V#^F1#ERsmLLWC1+|Mm7DrN2YOQ}E?7?^NA_BUabW-F=-sTvv5gG;Gn;3_atkLK-re{$_dtJeu^0U&J)*mq6<VY&I;VFy02}E$l#JN)^#sG1*BAo<8UqUjeTI$QqgZ?5zavVik<mvg?xOTVPdn~VQK{-~oL$&=I?ExT{$fH>aFTwysQ8Ro)0n@}ZIimnXxU;S$EKvJ$ju*+cVl8fpN>zJ=X#?OspH0jeT@W1#V<DN<5J5<1l`LN_fbp89@t|}UQ}|NwwpmWh!kh5*87(=}bUfp}a5r#7(pdE)Zf;MQd|HZm{b+$+aQ$@m&Gg7iO*a$hMA2i!KLljOx^DrH2qe^I4c0yAn0yGyi{6e<0bL;%$7?WsKAjsBG#-j9QTMre06<*P1GMFHUBaS-EYbyR$jwSVzcubTZ8DR+*UsaZyyWz;jSrbr!$wcnU9{OSez45<jO}u}pq||Ov7tBUmA;Lpu^oj=XLRyu(U0nlZU%|^1{RMlbV3}hgDt9wMvI|qgF7l9R~eW`M1SlK(#CroDPmm*WEMiIlfgZ;=eRt2nF<8}2!54m_I;L%KDTB#G!>A%`{|dnN?sWT+vjUZe?+K$6VA4w5*0ZscM0vmjw64Ny^FS>cGsyxJ3VDT<%U?8iQ}4t41$Qy_Wh2a*a1^?#<genxBvmceQa2z=Gl`$Rz-T3=V27ZvkcKKhz!G%8T=hA+BNClbLx7*IBytoX&`i$GP4dV?mb$SwQOB}_K_F>xf@3o0E<WPfS`*0U>3;zs#}PuelRTu>gXo7%Kq@`Zl-y2<i-0vnSO+OPjkZv?r8hDcng>;Jfh^vbM$ab=t#EhkYJN8&~S8uJ=?7Lbc$)`L7vw2kL|oV<?gQh<l-G|Yz5SFOU=MH%fTO_qzTdv8~@l`;u5}OPOteLA#>8jl%!xCjiibY<wp;Q104bkbn!HhPZz@EhPWaSf>qH=7wSw7xU;y&%BYBMl*FTukwLDmzb^s(T0zEq0dS<`b7*V6;kY%)s~W#?0(}+c|FaKpf~lz%j-zS7Qo&c{N~>v7YV9wt&@TmQdl|2JgO1-BLO?tGbr9V7j>;$fZlf$1gN8rtJsAU`G5U`y&P(w)6>xP`1JwVC*UJdP0X?Y^A96<n$j2JBXU1JE-|$wWR6QtBMjhml{x-?KRCq}(G6ho%%L1RVx@;@q*PQ!5st~v0q7g!TwWjMKy`ZupvK^({?3t{H$GHPC&2=T^00Q+H8i+Ao1xEM$`t`p*Jvuejkvgp}tfGj@p&+Y>SfWq~h;GPoDf4(oHEodhQ^DC~saX9vVv0oHqL&yo24;HlY?W*971kwwM~GQ2bY8{3Qc9qyI_^M=X4{pnE$*;k19`1oIvEw<fp3j_&mK$gNfSbZ2yu|?wQ_)=>bdsC(Zk={@kloECH|vk{TClaF$Tl68qFqxnfpovQo0RVQcURm3v=Y5=ldNd0E|C(#jaZpHf?s?WZ`A(N^|^_%EA_c>u}ETB((%_P1cI<&9KYAy6bCcy(sjT08xjmQDus3BNT%L@21N`SXHQP$-N4Lxi7?XKY1MpL?c6muU%m|Z#A(M?gFHFe0!v?SJ2Uiii}4d9yTb?>q<{+5;XOR#BDL~+SmK*(IkoviW$-oDHlW>wQxG*<x`uoGPyaHFnkyQ5UrAeN!LYTB?1PAit%WCR`lx48?owKFdIaPY4QBEyu=_-L-EMNxeO85ABb69U|#HuVB_ZJ1*mGDbPKZlSQqrel^ENj@Z(HX<Ln+dlWkomw5j1U#mMjuW)$GVnR9ky5%4Kh(#ZLSR$$hR=6?`M;~$T~Zex$BDghg?zm9PYuF`u9kRoM#LY6IR{;8>E?5DFL)~Omy)fp%Av&CXnht2UjvY)a2&?X`zI@Q<XAnq?^%{00{L?pM!pnX&`?$E>>h05-z4Lt5KvkW6ZWYFnG_^H?94C$#CPX0M{f)BK2Fp)S)Z>wfGmVl@snW}G=tUAmI)QZTngReNZp4K^N2U@ffLNxNc(&7LoYm6Do!sLAsdwl`MPwqJ8laFWdK9op3|HaIFkPIRi{uV?iZCT~qF;?u;h-tCd2p1c{X6a1`1uDS_=cZW2O9@DUF&oD1H6%8&Br}r%U$U4c@TerTjy9YMef$q(GiHEH-pWoWpqgV25WkgA+qgxh`5#t5rSD_`#bxN02*s_w@s~g@@wRm>m50a$0e&h<n2w<*0C|R3reIIN6NFQG{!+hqK^z`Rr@AY|k^~Eq+)t@``7n%z??mWA`=3^wW2n1#vT(mwycEfd9ibBH<lhUKyuswSs1Epo?63681-4YgfEpU{%PWFtjVJiaU@(cB&;cnn9A(X5!krnwW(Z(IxO5g55Q>i5hd@eh9Bv=x#-4CJ2MPr__r!oXXA~KrhHS=+kBv2$yv9)IDQ6V%n?-zabV)AJCPTLw_h~2*lp<R(`Oh@ABGqr$rUT>Z2J0Og|0&$bLTJgD&uH7NPKqXn#xa)J;$%)Bu7;%_2eOCWC9Gd4K=kS~-S|_*RO+#QV3OdQKb>k4BI&(pMb++<ro+(aZ&Gatn&HSd=5G*yk32laTn1u~vIl{v1{k+54j0!z{lH5lpyVDH#30{cKopFApnR0<i)Idt|1uCe%;3Wpa*^@2=J0#_U;;YJGz1lQm)Hivpb`o1n}-K{vWHcMuw*ZU0z-DvSwp{#X1|hlqtBmiCY(si;ueO8TON9>`xWODfqfMM4es~Q&*Xegg-n@XKSLA7m!r-eMC&s>kBpJ%nB?G?FGZS`$K>eG$fA$thtsH+#`5LRXMv_ug%3zK%a{|bZKPqA+EtYQBg4uh+KRz%rpNq8P1>C6(}O~J;Chd`!9i>62Fi+Ro04(W$H{o6?MQdxr?{tCb1UJ>AB~lGPARwy7*lU4?MfkP%i_H)Gwd2xLTC3gk!>X4Cm*ko9#0o#YLj{@-}6{q`R)QhP>C-2t4a7nrjzM?*R2<i-fV<;`{6d?h(bS!95?_PJ%9w3U5)LG)Wl+yjkH6EN&%3Gl)rEjczu)4=XrkZ`ymFRW`@p{cVF`ygB>2As-99EX9pXr5->i)f&VJE>5tDQnQY%+q>o+m<IdeyAsvzQ@+5TWJvW51M{9(-V6F?=A(v!4$=&YzMEZGZ%w}F%m?r=X>?bBj@a<JjHE2IiM&})2o9v!Q-pCvaLm(y^)4*iK+A%OX0U3ZnK(v5#Bo%(@<1^LCyO=$US^DXR5Lh3jli*$58Zu-Gwj^@xf$`p_Q+Hoypbd`oZA^8<<9aJyoHAYA)3dv6AE>r3`0Ky#FSKVKWb}m6)WuBv608syUJ1`Zxxq7H%q(Mcep=ifGxG;j2*0txZtNKYusdJO>k;>?OH?ubpoxN+li|;CfCny9jmUDW(;jPyugaIQ^cG8rWdS8dcNk!neg@NsMzgO;1kxHC?WJxX)u`*#%&9wHMBP%!Kugfe0T6$T%JX|0%MMn7u`AAMD+=2=N89eHD-mnTWG5w1nszmtd03B{G~h=OdSKegnoP{4-Co3Dv6gG|Io~(>o3rdy$=xAe;j~I0f8?3Jtc4`@iX#U}JyrXB$RIkTU<FjjN=x6I9S{177`;Ocs<R)dVtR}RADnZXK8CCs`rY5V!MsL%yjR^=-IV{UwhOTJTC=MRqSmtzRBv2lhTbgUE3KCo*VtriUJL<Zc_u~MWAnDZdaUEU^&*A=qZM6F+=k%=WfKH9$%GDmwlkn=FBQZ-X3F;e_y}kDxcPV9gtZLsvJB^CMM`O`m>euATl-plFa;9{qd?Vq_xg5>^+S9|l5cMb-!Y{99q=KvFb}O)Wz`?U%hz0J=OH=j5S!c02Z#?%B@m~sgG|3NZ%i(&rtmpu$)k+tt{wGnPVY={$L5x>lZFT5acu*9KlcLQj))e2&(1%2?(K*;#2tC!os-(Zk#3VYot@)HAnIU>)0T$Z!l56=oMPk^krWVhO1lWhN(1ZaI87YcC7Ut_v@97$BY>^r>EpM=+#5@?lnk;A(jqdhZ3HI9TP%kM70Z9cZ0g7IK|eWY7Asf>7&0c2(<fUpU^iP}pNSJPz}!rW?*wfw&*0r}h#haN4bS)Q$Gy$%fJpVX^@<_X&NS1N5D+b+PWj1<>tLnO=48fL4nIiOfux`vh|W+gH~foL6gRzH_~-Hu6-JH+f{!QWl9sHgd0Z|Ctey=DvX+~m(~?eX7>yM{dkTjZ+4P{1f``#LfT4G$LT5#o^Tsl^a<qfug7INErEG@-S##jZ^wlQ}$DBME26vq7wIY=8`J)>_r=JycKcK8x@XD9k3kdD}(k6LQ%qRq^u{<$8;N%3RWqcNK-|gewv;e5_x=bO;tvw94GN3`TC|h>rL{gy>s(+cqJY!7~niTPm^Y%y#O*{-z&&u$zpmJN*6=}6>M58tsLn3IN62v5N^51#oqD#J0dARH)I7yuPb>KGTqW<EDB-_WRLTE73*HZ`5Qu_~ktoRxRmA55bPZ!P<W?ctO?>`R1OJHqi;|xk4?+@uM+kZNzaH4<@B?{bLLcCkn)GA5SC=9R%*08hERWggwjUbndE+thuSfUd#AT9su8{J7}GrRmIWQtw!jnaEjk4`H^_o)HfXb;y6M=%Xd_CW_PcD8M9r7?Nyb}*2)e8IwkJMUSW6bbZ-63O4TX8Qd*wxD$3T8pdR!#@@@zz2EHM;w;Tf-o@b{Xc348}vz^jyA&S)QkWWrT&yZKe{K*H@^b_hhOB~zKlTDr5&pJZ&N&AgI;vCJVK6+u#ou&<0u(;$rpejs1$0JsjX&KGsZ<N*G9e>RUwma$4wJB{kL_=Zl`3KQZ@Dz5)$f_DJnsR$+B(%#&rybFL4=t!fu(^r>x>V87DF<%tfPOhPRNXlZY`I1&ev?+~ATZfi!E@TESQm=j`guT6UJ7WzbdM5H4J6x<>>M!+%E*tJAh+;5kuf!22DPk6nXV<B&dgHAO!_Evu@zkPEsyhm;-n`XxFX+dzU8dUS6Z`Ec_tZtu8uh+j2EDV>l!YSVbj=lpZVj{_o3$u`sre<sOQ4&kzZ6d2JKwL*p%3RE445_!Yq^REohxliW`6<85nY(d)RH=LJs3Bh&-v`Bi)*`9_14kBe6n>2uuU|arJ272qLUvV*4PjT>`elpAA5e&#cqfV1f0oYAYh#-L$sC4ks%z&oqw;&FZIEH5&BL|9sv`+{*$hi6nB-X=l=51zLRa>?d3)?u#CE8+~kAUDp(d$9R3WUE&j6|diJ)RoX<MJy17ic0IOgKPWzT7n+d?Z@OA8%)3anad13<=os4~<APEw1mt5E_GY0>L}rjAP$p=WIay*Y%gOjO+Io2O*D{;FvA&tdk?loJY`Ir@M4*Bo;R)i;CMm0TpBbDa{A7AJCtuMuJxUwlv$nHByLNI<U{V^=O4y6!JX!D0DrEw7s4oy9$u%V?ub;0m!DF;dBm&G%9nz?)342pHiAcB(&!#9@Ncfq$6w~i^E8xTRals?Ysk7_~WoPrPn&^4;gc5L@DEiS)e7he4>%Kr^MW^hW<8%#+p%)zj9*i+cvn?cQ_E0&@dpPN!S3EM;M6{X6LrhR+&vJ0kP;u?XwCDB*OQF7D_r(`2-`928m8|+^GG#5Q%V6<vFb&e8hb+gBZX@^WOF1K_>fz2x>K`u!YOzT6*5OJjI?HI#cP;WqDk7xGdez8qK@_l%Us&$NVf(dbd+!mH<4B&cZ&hbcPJF@KD<QQE#wk?<pS}(e%+Ofe!gD!%$_M6-^(=SvU^>@!eUJz#F*q|0vv~q&N3YHDFj(LjtI5EnQmUnU5Z!dlz&z$E_Sl*hk-&P602y0FKpkmX?QONCbZ0Ci;BU#aiuTt4D!=*vEZ|9s5dit^h)kMk>V}uWhN?df#EF!dY|D>redWF^jQ0<pXsT0Z}A9Nk1d^Tf4|+pDjYh>80ZRtb5P2wKu;-Bn-{bVu?f~*r5NXK=^j*##UIjLmLmQ9KIJEK*1w6?=p*6DM2l-6YPgp&3|yUL2$qB7QBMEc(>S)Y$sX|tq=!u70WNMEFnD70=!=dC5mRc{dq(@bdl2rH(X}C&a~`Thf0Shij5vUO;&lfT_1(E`leRk42yii{N01&%%@m^?iH1DwwAI!(@a%92p3y8kdaFw??(k64tSp5z^v-}))$}?gSIj&|JPBBv|)gxKn|vNjmsZ<g<{6$R}eind?2W;4Q?Ce2P6i=4Sypjn)=3nM&ax=it^w8h^w=l>QA!@D@m<rbSQ|?5K*XJ>wZ4qSY0Zb2emz%HYIdZ$%jD3tFnzX3incPrn{I=;A)V`RBzU+CBsMkiM||_9XwY&VS_tUup9sB;-JeZM;#rIG19>ymdJKFhYShsy-!%F`HuT^F-;f_@p&MFE)#|098{*nCL47?(TH4F*_Xls0~f{eKfYp;_$M_g#oCB!gB?I9jt|8v<qeOG5anjq)k(oJqf~_l*}BZ&({80@8VOXVlKCc$Cu!v6%#j@K7eNm&-tlDJ)&x(4bS`AqL}Z^%pch2GG&WhkWm}?H!R{O}w=vn4N%m^A8ekJru;x8VgQ!LIB>xw|Bg@w!Ty;DTEf8nyN!f>9weMji`(y&m?NL=JWKf1)m;EDv`!8d6I8QRX<T)_Pj%JBkRDsdzqWGn)uu&Bj%heJBV(fynk(6rsoP-;i0A<gH^3)UG+Db3aES)KI@7MOak}stTb_Z%3aV(ZZET(*oG+kJJ2nPccz}40O)8&qRWt0WePwg6=8+u=-wc+)hOpXSdiBeq!t{@CRGP@kb%GU2r930wblGcG{Jx*!{r>W|%O|YOVVi5dQq@08{jILELOsgup0&5z8Rl!I*8$K!|5K|`Jtd~v~vvD~;S}yezG(k+Ylo}s@n$)6Ajqf)T;*M~y;M}dKb<N+nG#QWqvhJ=!3$&^l!ezj=izdKB-0G%Wvqk+EV8Z@qvm6WglHi=zo2UTp2Qe&`ht5b8vDHI?q}0a*ur8b=n(f;a5deG}tjrL{wziNL>JK)mIdoiWcDp+ZrArkVireQ~Z-(}8u#CS(QA)U!)GM4^-ZDC$_+xzC*D&LeRN`<}ESXWyk=46P|F#{~d0@P`DB8w2#%+i@PR)e6Z<@(+%HxW%sHCL%R(jGI_eWs(3d7|OkLm6YnSH2lzDJ}3+0zotDO@C;?7q+eLL>0Z0WbASXTdx<djUw54J7$X&AZb)z`u^ZX%V3bFmg#NrWA=ZH76oZq<Jhj($SSGK6XVP6T?1NZdhd_k3wZ}XR~z7xf4-Va1fx85eMdzQqWYG!V!&vXmN@qeL}nd1vcoSpRdBH$+*iiI;R1v2It?u-!BHQmcIcWvx#-Ab9*h@nlcU<Pnrc5#YRcqsopAZ0P?tj#CeUL-QaK|G0Ju#5NqhK7S;i~oeoIGca`C({s8}@!;CGWIgY{Pme}1F7|y`;N**1ph4-UDhU)oSA?z$R`GMu0tZ+UpC0c%ZEI@il$rERyd2)xboXz;K()a3VrR*~Uwa+t{-uk_2LN(as)0ZDqNW`~cpy`Tfo?DA8i*IRAUm<&S_uz&iyNvjRKkvCjrV|ddQ`&p>w`f1^CjzK%AEGue3V~Y^^UM<Y6!p?Mn8UBma9F_qECF<x$w!J7=2J%e#`|@FZs*aXCJ!7vZ?(<`;rjs`X!9qOg&HJEgx%qO`p9Bg;dM=H#G-+z)~m&cJ2fZ5!b{z!i{|b3>s>`VYyu9#H;I=+7J4#(dL7<6>zM<vMmR?>K}QOEpmMDTbZ1SOBnu4}T9_lnsX9eYKwm_T8A-7C9f7E{`Fl%X`5AK&mcfFZdo7d}x?bl;zW{@daYVj=-}=#@djX6Fh)X!p!{-HV#}^J6;RT-nq~oG8kWS^4f$%?-fsk5qh%kywR}qI0w>T@V*3=%RN?3dev^h#n>&W1*B7|g#hmJIX?U)i~Y~jEfnK=-U6sX@{1&u};g+xG%`l_zOk?80s0ME(C4`!#^^6*$m{|z&1i9BR1nsWH<19qdMY2CElmgFd0&KLJNk{UH?@!0#N0~2_bn`j;N+|&HbnE&^KzoY}n3|l^pG%UKDmju?b{i~XB4VG^8Nxc~$>sqB|GA0H#F`L-6=Ky-jZv9HcDWVNwM#94Y;8(_~{ficmE+-tq5Rkgg=+v)9TvHW;+hjt)VZRTI36)$Lt82O5gDSs43{Es>RzcRH^R8&o>ZA;GL9`NAo_kOY(vTcISw^=&OAlq~exRx=dI4&sfu*%YaBkQ`Oq&Xrutbvi1(qD(0nP}1{CDsKX)NnQ4Xy%hO5l+y*}6A{!-#I%1%l&S<+B;a%>HD7YCWhw*yX`Z2dGM;EUaN-4Q~R>2N*DeBhBGkG_2S+gfIG=7VUces|2AduA)4*ds~_w{q3T%>a>-KMTie2n711_oVD|aKo+2yHx_g?#jRLXT!NPgK5ZQVgjY?C^7VjWX+?gpVwnlu6dHoDY8K&Zhb}o+Wv~mnU9hf7@gVpJpdjD#h`bZhMnts_?LKx>cs?NoxI~1|!+$KsCk22btJm|QK-|K@gQitH9W(4Yt>0iZZ$O1WhlYQ^8ct{{MpMkz*V6RCJVF*?uSOyihUklN5<pvUE4;>}DWN%D|L>Ub0@Vw&1$btoKv|F<VfgMW<VD6oY++QkLqUJY{N9A=I}eI06SJS)1Okw?{48XDO&Dknhe&wiJNH<%uQWO&;lncr>mKBVp3XxH-&PAl%68Geb`eE~1?j-4|4=s8qi39aDCkoKv!uvuAFW*I<=84?uhJTTh~KXWWI@DmJ)8}3+2^JWiGF89_T&Sb-mI`9LkgF9!xywj-IY4p+6Qq104ZrAktF#O3uhSc4tGWMLL^4dbv~Slt3D@<VbXM~qYzKA1NBZonL1WpDA4$Rub!!hYImWJ`wkr67}bO8tF9NHiGeW+_`1wNpg0gx&0cf~JE$CBhgrcvci2;f-EmM+TbYjp<9orVjnS*T#TEeA{(S2>*#77jg@X}LxMne+E!XyBIKe;aQGz5Zm;8Bd=;sAwKNjlTiTD(<D*@X(`E@2P3q?Wt#S`NqJ7(R9)50n8B2mXHQOZz>6)(bjktdD<<S}P{g~=gpPjW~llW4<mOL2ZpuYiLly53j21f|CB64{3&w9XAaFcYVM`%U{iAl3%+gVQzvaIvT)A^-}-5XuheTp?N!`|UN&;A;5-%qptUKe!>Xn50g0@m#9@ND~xt9&&(wKa-kE6&&%()^xjd2i#|z#AmDT2{%Exj)pA^tYD60Q+_wzert`j4`PQyRX-R(ormZZD!55|WGDk;l4v9MXUlgY<c_%bEbYPWBZ#3#k2=YiY?TB+>m*4IlcyymA^ZdXNLF{e1HW$j>h}qLWgIG!QX879zF-J`XOW7sZ4dpD!F8dqydp4F+V(wt_pBy;Nl8n9zUlTINZ&gxm4%?QJAkrmO*>d1rj+7n($-OAbuP0#cZaCNEx3F_QXl&LSIVp|DhplL^+#b`kNp3JQ^jZ_$<mm6N8Z=L#)08NH+6JKGKn$~vM><$%(_S)Y;<;b?wXtVdPqmd*b0hF`^qz$9zC;e>VSw+P)NG${SJs|;rimDibKrz&xTywE3rMzy;!4N02(m?W3B~ZkP*_+f>i7kuypUE&RqY^zbAxoGJu1CyWlI^=eNuU&0e6vKYZ%_x}9mtkMbQGG-U0S4pCTR06$e6)~tdAlKoMb9;XEBbzA9->N-QdWZ3YotkgPmO9@!_L^Dcwi!SUPgRFhj=`$hIdiBQqDp;i#Fj86#$znF&r5TYH<$XvfqKbl0lQZotJW52!l1;B^Fk`mYqy+?S!KW0Xd-BCwqePeeGcWD?c~(+rqs^WVXz4J6(jYHL`zF_te#phTU~&Ah0bjqi8SDD5K)NJJthHCy;L%%!pHoVXnxhEucat3^<kO`9bMh`@o@+0!`P4z@>LGLBFCdOoEA0!?h!2DF`})yHH25VZOXbeMoQx+e13X20ZSHKu()Fw3i;!id?#*cn0Q+0@_!dYOy-Y*@HW8xxqlt&PwO?sSH{+tQ7^R~T<8Ss#(&lK=Dpjma)4xd7+sHeliwQnn;OO7oHP(SNu)eTduP6W8dCc6JV<WQJLP?vlSB|&OS95~g=at_0FeA>xEAQt!D4}RL8SY^>T!Fy;5X08HU^*#1^p|hy^es3USf>`HIG6W_)bh@SnqX9SH%j%SYsuZ>+UuuC*Q@w`?3!`{mn77P1(g3)IzL3+<m%qWo3^IW&u0HpA)wKPRn67Q3J;bA_GcN)al(V&u*Q&S4VAwS0Yx~%!^<!US!N=<a%8C2flpM|3S{qYEiO(3E<j@{TovqMQQZ=-dnIA^<04|wP?|o31C9sf;9z)dC7grnZSzw(ARfUbK`jBjWE}GLs^lm-fJ)(JJcF*CQ5IO56z!izg({ynOV6A!A#sbmmV*Z>B~b&+yH&+N>%oYglV!}G>wK)|19=odXZAa?AEqC6===6@*9p7}Ip|t00zgg$mG>dOIGy(%RweAd05~Z0ixYqVa%%}1@O^5`G#tbaL1+{%am7gZ=R=+MW(mLk3H50k=v5GRCH-7q{sZ%KyE^UvbhH4dROsi+-2`Av*f}u)ivR`G0u&APQzbJ<$I|}97f!sFR5@t;xl=-&B>n`=|4Uu~J0<jQg0>){FE8MkBdcc^`^6CCY*7PGg30?mbY8>ZgJok#)^_UB4reDNo-=NF%>zbll`013cf^forOA8IxU2)G7}O2-RDsBqjaCmwWEUA}O+(x62A&U5GAsTLG#V2LKDW%O0&;wUO5os0UMNQ3nVT1aP~DE*+K%Q7;XfdGC%Ly$G~PBIWFm!RTy-3MTVOST4JG;oCKFc;iz>>_W3jp5Y_BnCulyEFwCt}S$XgLc@$PFbb9hRlkn)1DhUw@<W=@Iqd%`y3HRi>hR6TQvm=WSDiUF1UL8X}Eh=0s_&y({LI`*Mb{<-_Q1COHGVAkWTy~t%zH$`f($=KPvA|}>ZTDVtQ70%J_DEx}PFrn>Qp!)3;SZ%~}Ebgi5J`<m4B!D);;*YN1OegNxcA9##2SPYvYB9Vt*mp85rcam)*@($HPI|q^TSO?~F_nRu-G%_^PBduUi96)ldCN+w!--C~bq@N?1NJ&7K10LU=Fjr)Zq~|bHk|7>WXRCeUS&Ac2hSzP($&apkd=SqMjYazK<^hX>g()@>_G)ROd@W>l#`N($g`|vE#r`y5xAH(VEzj?t%T72WLc_2xZ&%FgWb><Q~MM^=9lgH;WX5TNSSS2pAf6lP0Hl^p^Uu@(2q%gX(pED1}iNRWyj8V(2tBkeW1SMyht`jfo@bLq<=Z25uw1^Xi$FV@kr1gC<OOzXWVB0y&xQ9t9I@K974c7FH{Vh2eybnJ8{Hemz<(uPz5G65=5}|t7BIz1?=|>>dEA*<S=^Hrg49WxQM+>)u{wRmX?tMP$Il=M}(w=uJiVI(*L5e45b&@!-#z}Euz954ks2Z&y7bfh5)*>c;G+lMzY<|y4F&a1u81KRt9=Rj-!;j6(=QtIhPE-ND2a|4@MV~HIGW*4pBV2nG>f^TudkHoT1Tpi>@0Wmo@%ZwYoR>((Y30f|KrIss0Z>l5kw62_l5X_8fi*<$6?;Hau;QBn1co6M)3z*1nIEt?1d`m?>ze`9xSjId=n#%)7AD8sj7`T1d%o!u^HB+is+RisTLD>R)Ax_0phvFDcCa7;$(hx>yp>V~w67WR^|0=B26@^NCaosuC`1IFJRzylF{V4X-2D*yr;OJnrRtzR*>f>aGSE6k|Z-!TM#lagSCk?<MoIi$cck{jOIl)`866#W8_4M*AdwNk_oe)|vo)DMep6x*Uehu%lK1MOpl3BM2NTB_>!ewI&>k9D%s;@|n67-X4)Qr3{-IX!T+TTM0D>(!n{u;wuTn+G?OK%NGh@<6(Mu5sjMc%`|nKk>c3`-smFrY0k?Nj>UEp7^I^?RVxS*0$rWXkK_rJ-NSZ^Fppm^Vdd>Gw4YAeL`KYOpJqf@+Hp{#u0k1Tr{))S*d)@`NHzqV3}H6EBT3w8ptMyr7(w~<KT2XgDcxOFn7DQ~DeE?}9*t`7j-DDslhrO0*_HfmuMmOkB4?TOiD+S~z5&x+PP2RXicYnNA7D|nVAT<rk`Pt!@s;NczJ&3VYkEobpmeDz#oJLRx5kWn8UpUB>r*%U27*xQT+cxmUrya)2Vs2c-eQwWbmIl~!k)D4Qf)&N8yv09&sLqsN*Hz=b#C3`jEEUSUv+;+4ImIlehL+Fxa=@5L`!+jjGEnoqRqN<(jUg~X}|mZD3_gyG5gZ4t993_4y`}=SO+uiO3L!6FLBDI?7$N%mhp$(u)-U~_rk$HzO)C^8#!dFnG9FHHdw)e|I(NQ_w!lqsE3j;6IoY|slnS&mrF^tnR%nYsfz>I6;q}{Y)C4troF(n2&oin`)AdwM^z4(k@A|lFE@hT^>9|{s+Bc7j9-3v$-`2k3;>_mw@k|B3ID+bqKe*!XkGJ(QLFPBfORZf4GU+N7=ivzZ9l&az}k^@r#std-%D2gEd2|<66g>l8AaT@do=mUVRINoiV6#hiVz4;(5+xx3@1~^X08<sA`fL6P}EolYATpZ$L|eP<Ypt?0~NN1uF_*6Gyzz{6e)HkrIcI2%gWTD*}Z~}$GX<tj3YU5q>J5DU%jIS70bxy68?HvADfPf`L<pn=(!Fqq<+ilN69%tYz*|c$e{x=o0Eax1rKblHUj+mE}BS^9n3l#6mUcMv;~$K<djK7pu;@7AQhDVDC&?VGsKO}Q7erd-c<->ue%3t5wC^0|F72Mbq$CoZnei7n3#Cwb*C(u^gtTql~*AJd2R_h0V~#p<Q=Pp)=qh$^o1arC-NP|&b=%Z#?yjgW4zEA67t=5nk3MC;XC#`&oXhzQO1$(oCo8DK)h6PC{y$$;rp@^q?~kiZM@v31P?1?rQy0*X#9h|#tS3T3(*kJ^T*9fKn)j$F<(=49U&`m$U;*$`d0!&oc#Q!;5F?f1bM&i3p8mZ2{q|wIgy`$0e0iPNQ2gLOJQDPmo<-k)XU%4@^vc+v%X`8CVG!n{}Y3DkEba6-X*tnbYb74g4yC6e{&DRH-Zi|J?Rx!usTF4BvVP!t-J`gh9<b3d9K8$QocCpGe`=WmkF@n1YvvOklwrxewo+^35RKTLTc?ACI<}K@eOhV+JIDwc%zL@P28nPR1s@id)&2wxM_fOiED<W&CmVrU5@&u8D14n0gJ$D|5jSsq)~E#dRRc?>!>8qz`4{yJp0C}@nJ=glDX$Abi`(J1y-Vq)S?qa=*g-r;TUxek6p4%KT_;4$RyHXMh;16rwQQmxQ+t=G9$mKUE_Y~dfmmD{PzPS)pJCxt*6>`jb0}HgRdV7PiATT?zbx)@KhMu#|D6iOd*tS$eOl=bGU`)htnyw-Zy92EP6MXa%miNRig)1CmZ8_F_*=emDj&tauGjq8QnBYDUC}+Fn-xD!I5mDeLB*z?j7rt|EV6A)Ng{{;)#CtgT_eWQIRdg@8b%39F6wBKQZc0&$ts~T&%MHCs6_#=rV-Os-!e7(c<eqjM_H_(Kny(Bcty;Us8K`?%-nS6k%kDwTDZj6Lzg2s9?-H5;cF95DC#`zI9@hh2Yk;_*ND|{P_hmX4a8?q=oyc^P}Qq0E+XCHH90eSi4<u*)D`+`I?BREi)_J=hJASur1N<aK81*y!L&fb3IZD^P#WQ3I(zCEm1~HOt|AFUD?@3vovm^N-?g+3g=Q<TtfUT|EXF6{U!=@)C}~YKG$^Y7ZKEVe$4M5?IVKy;tV#ZM*C>jFGzPXfNumkZI?q4?RKn0yt%LvS@m?FSBW6M5>1CsxYaN5DtETjh3di!eldaM5h6)Uz$Y4J5+VodN@TH-6v;Kvs1iF9b$m8J)wd;aExc6z+)EJNirm0k0v=FO)6hyJiYt6<f)8LPWtQpC$}a&9D0?Jo#mb!LE>n~)iw=>CWfh?FZ5`+7SLqb_ro6RlJ}YPsI|#iWp0eiC`ZTh7U^b_GT*hNqjQJ!{6J!`+Tbbz~O;MyHQ{lm63&I@-$wS<6){OMMd<Ql~YS7j@5w0b1)0w&+Ca}JdbL5IM-?e3^gAawy&SHVg@(y@2)Jze>rB5OKo8-I=N?PM)G#WlfvxF8?^3|>DYKvLdqZO@oI(4#A0qq}`Uc*>PzMp1(`Y9AZsI$-#gM9X9|6^7@Wv~3vu^gG%2@wP&{@5s#Bv2Pu66GvJf6i*0uu{Sbi-Mg7!(CT3Hw!_A@>5NrU>PkImGy}-a^)9FKDFn|13_N;|D#wY3G~LOj59gir1mHjpm6a`q=KEbp=SQWj)FQy^6oz>MS0us%>(|_)+?T)0+<)I0PNah^crZKx)C#*4vpWdh18*84-!vk7=gX)m)LUaalmZrsJg|0(o^~V`!rz!w#ckKJoY4aA*+GI<RFT+R6ztL#`0Z){0peeIjCh-ieak2hST~X@L|we-iQpYl|2rGFNO*>(wy~+%#8K9K%8uNL3)eVLqr4&+Z!nFA>omf6uA4%%j=Tp1f24XNv?<Qlo;VtGVMrVjbkff;Z8U^K806x-SYlo49ppE5O6A%k>fz`?ntzCQt3UE&{XvW9u1`UzJasd%59(lLlF$zPYnVc9gez(jg#!b7bnfPD$3CpqFg33OjaVND2|HTul29C1XnbGlRVp*05zA+00R6?a9u*yK_Mt9irm%h*DuiKt|H0a*wA3Qre3Au)gPAM9eYAuY9$Weu7IE@NEjt5lwF`Oid<Mch%eqt_VO7dEY??$T=c;z#hs`R^*f@u+YvPb@XVP{=Il)NLpKN5ulJf^9Hl`BeqjrFs?3Eauy&{<x|CEH)@VnppIG5w2jRP?13Qv+3SejF5h>|no87Bwt*4L{kU_{oeLQ9HPu3Qjb^?DS5Fy#{96);I&jrpRs@$rDPmWkJw#DA{oZxUN3Oj;#W5!D`@C-IXNz=D<k=ia4=b+%H;f)|Ap&5SckEcHZ87$w*Yn7dKEw~X1ESB-?>Q&H(QoPEq$iRg4#C-u+o}H~80N}4S@TRKOxh>_WOY0c>Iu_=+jB+D5%Xs+Y5)o$_i-tYop_RGh(1v1;K2}FYuBf6|&ow5=kpxm6Zer#390Ro?&%;vvyU;_)%$3x!#|Aw*uB2o^{syK;X(EI_>_~Vx5M~7T*+!wT3O8RDf>v_tQjC$gzwJZQf}RQOE`-A@-Uvwa?>_2fGG3-V7H3MH2y)}(-Ke+>OyjJV^|NUVmx%6SwXWtFOq{J&V8QqChes}c67qP{D3bsDYG`hc%@|@hc!G;cJe?_Pl$-@9r*?DA&A-NYo`0s!tg100yqZ#G!7ES^({j#M>xU}<&ovjup7+lNw}jllnxTad1T(*nh$i!$s;~$jtMZ92lZ?8Pot_@GbK%z883=X%lYXlUO3!w&(8OZ79Wu315;)^T(IbBhq;-t9u5WGwF@ju-6y4M-OxJ8Um4OiQ;<k%?1pbcBRe8Ao9aILko>CA?9coWOC-Xd0AqM5moAm2qW7g{Jo-7eJ6llQl@5eklbtQ~uOb#vy8>|Sdi*C}ZGr-}Ve1)aRa3kfL{zM<2Dvv?59}pjgH>wdu<a5imP2*D|0%SqJcAs)_Sxfr0a#;axE6=Ad;3QIvrCo?nLC*KXV$Hj4yo4kKXDd9CNZU-ZX*E?R4|BxsNS)(<On$(DEx59)qg>HG@P>ifduR*5GG(467GX9zzN*8|!BUlBa35BvvjTHfKA>CB!@nXgDa!l`QX|`#smjqu1uNWDmVO)23S?dZlidhgjr=7s*ZcKnC~OH9WyNJwjn&VgVibE(Zf?Y035gh`YPyqnDYbCs;JxU4&TpSSF+N}&%9>wLQu7H1&MiW`lu#J*GMbk>IL8MR*h#bE-E6U2$}Rjlc6%b=!qJd0LxVR>wm66W?IrHw=@2RoAXYrFXGOo6QULunM1KQ;8dLE^=xt8WS_s<ePUiwl*7|6uTT8}keB<-vdj0?kWHhX<5n{QoTnG;+v1%ChbcNG!m9@AQ(r=qx4GV5B7%|on;*5W@@+FAu<*EQMtB-~bk~E)dTE{dq<m{MM<w3=FtgNFUV0y~nBxwCKOQsS_leL68A5?pPEK2T_)s=ftjbBgQYj(b2b9>|)JWq#hHf2PphYtx1Zz=>zcIOSAh-DJ)M8;;MsG1UJ+E7+amR7!w$iS2+)92(83}2ZvfplRBJmb1br+u^F6RH_O+kXWVig0pI8g@YBxNAO~gBhP7zYhXRj_suui$i8KA8TbyzP`%?nJa4kA|6JIKU^*r7Z||VHV5)4%ugw~*E-`J6mYz9#!7|X$d+m|FwaL$glBz_qiTuUb6|<{q%vdAf-AdaAcx<F$$~~&705xZ`f?DXU`OZO7F)tA#L>)W+JZ#E7d9Bcb?$EPKAWm1BcuHC&U{^$N-j(NVqEQ#A@d|BT$C~NRoc>^t;pVSh>{!*Bt3*ux-zcf4N0f?v{6QKgIU~<6`&b(R5#ct<EXRlc=~nTAy7~<d)#mbrhS9+&v(S&yFi}<ZTf@`?wl<mDRe|Ps|p>J>mU)smnUFYaXUm5I=JY<HsJxq|By<MgY?@NI<8|LD4O)4Im@9#xLgqbpNJD+FmV}RJ43)mr!n0s3G<{t{D*Ce_-_8$Dx_fpabzP*6FIHXi9cho-B^P)SEGp91vUMw=&9LtC<Yys2F(GOU0c4ZK1ZctopW^3qyeQ>F-0e<1M^{z3gR0X_UKT%E<$^KI$cM{Y5t*J3_3bu<%M89sVKuaIy}|9)Jnqyq@}H|f{D8w(FEFBPSnA#GJIUDbBQ{N#LRCcWg00P{r~<s4k&15csJ1orpe_Im^x-UE-G&h#%Sm9=E#HoFLe0sAcvD5PuCB5i5|5E3)688+$Oo+(mfDTIW~=@FU9{lMOs*H7<45EQn~Ui{4q4QU>_w9k-!-h0Pec9!!?F`cf>B((<k2wR2o=zv?va(?@6j9jFT_2Ac8jmR)Q%<16w{8gY-&}@8lDVF27<vg;q>0S)YEeD}<=Ui1sm$9V9^O8XPB5-HEBXNvJ0PTSRLCSYn!hw|4Y}Tu@7i7j)no<IQkN3e%x^xU&I>Y6rQM`hwC7M2*6bJDM`LS>!*+5%Si&CKUZGr9vE6Oa2{ZF3EkgDte&UBsTkxK}&1DgXKoopI~Pna|N9NrX$gh)eQ*E*FjPkKs?}Z<f|Z5l}Qy+wd4-EA+s(Oslnb4t1MnPkwf5TXYm{ZC!Gek=5+WkB=+Ta7DQOS9Oji&VPQE_mBH1EV7wmXpg1%2AX7ZTj|A7x5P5gfut6}5T7IG>g2887{25RO(VtjMR6@le){CkP-Kc0D6pCLFfBDkCwq#kOn5`|Ou#49McLqwcD2$bI&|bWSNzufcc4Q31I313SZ$ND525>D_UzzcT^<tfNXwQ<e0JV?uS5*!#G)n$P!LtTUq2u%l5jp_J67aE#J*|F4mOe3_-s-Plp*;3nVPgC!y5T4;<cBKs7Y9ei*0WC4HfPXAl#d3@VTS!2$ROnIecKkZQ@8k}yaaLM(?WzS5Y(RuX8&PQ{JDulxZ@FX_%&jDn&ww08}yfs2bI%5evNc65thIeWYF0WjMB2_12>p;y?;GK-LI_^tv<m6H=uEE(Y($Yx^OmOjOB(9ptmmEp>*MBn=N9BHX->uvXG&NX6*V`TUCFnC6RGvO#;eNu6K1xXD_-v7pqq)vC}9#T2pw{4Nf#Pyr@7<QA8bt!Ku$+T0D_0OhD6cINL_^O;HUJ&QqF<qC&uYn2$U^ImtJe==vpFac8Bghn8I5NijahsIZ>-eJf@?kneCo_qRw@txReoe9r_hlwr%z15%)&jL+QISVxNh!}d8G6Pz=TB9MPzxvA{P7pO~(exBtZ^~%+-;2;Km&4q52;D}umg`A-7wemA80?*}o@bg0<>xpWzXIq2XUErXclL!|s4PG@!;p>zU;|?0#Weea?m>xbe)^ZU#=@5p_u83uT0Bork+)eJ)>#o2hA<?{i%f~Jm!q|IXv)r9G)So&6?|sE|zsZN=-gDCJdIu}P?siO<gl?*5J*Qqy7CtCyc#utGIuAnFAgLYIJaA%&dC`up9VhgqC?3|L(Lqapx}b4+S<0VKoZ>RA6|}{hkXyF?<`ic7($1a`cj*>=G=VJ^y<)g)QECH(EuLt@0EY;xKK0y9kHhlHK}u}9*GC2tt_Xzcquj#$WhOj_rx(zqK2HI7<fhkHa7%8HX{pQJOz_5#)TfL47UD+Jq0jSbD6P2O)(L7;@zeyO%59;<u!Pr!DOwHdO(5pTly1ePXbqd@SF<a$9Yhla#m{7ewwPQc<vr7hiAq1X^HaV#HbzCBMKs&q!#9-7+Wx6t`)|^JYMQwK#M6YH2}Wwj2g7ER7x8JXg*bek@SVm}DW(U~yg*Ueb%T#|vjSHe7)CC~H5LcSVF*<Dyi&CuWRp>yP|}rKZ^F1yW&CP}uO0ZzpD>AKvgr14C2GIb&|AY7yZ}ZrQ<}Z*z;Ynv9ZVKqkd_j18Qc9=nf!KRr!63guWgn%^{%&t{%1x9_&TY@^f~gpfsy^dvea+k^&?2pP9AQzdiDs<8&>+?)o?)Oh+-3?d1HG8YL&tQb?7?=4Q`H1mUdGMQ9+Ou5yKpfP274*%oZBI$>P3a9&5j}06G3J;qME;@-yh$JU_b-BC|H&QFKp5Kgv!_gC9ffJ@v>t#goR#mJ~3QtZ)iLZu_Pn#dwCo2$VVgdoe=g`HdO73mVR{s3|ZNeH4+S=D5*JfRc)Z<hwxBDIFld-hy9F@;SmHf<Y9}GoXtl+}eX2hwxyvEE-y&BT{_nQfBrN7UfH~51g{6tih%6?+_Uxfizdi&_MeORT;`Hehcu;EkA)05<cgzUe3+;nT%$o$#HI~3`W5HPRgxc&$rBDM|s#iFIc06^2uBdJ*Ck6+g2g!>K64KqLde3j)>`fI%G7%Nj)`SxFEb>6P);vY#J=F+J=uBd!`DT@tvjaitK`ilYu-Z+>T_Vjl<2q+t3}&(F8a0Oa}hPig3?F@3Hfi`Jt!&EmjX$);Q{O!2pZO!xmp{=Aq5&Oh*iNP=SFTU0j49+-;c+f|Y4Qp)5S&^Z}x6>?C`ZNyZ@s@<NIOn63Rr+$~an(XuCb@qt!MlLe_0;WUtn4@>OA=bXk?e4sVj!B-Nh(rT_!*UY!Y^M$18+AnC;A_J(&T?i*qx95z^WhM)KXcy@gN+qckR+a@AJ{BlTYV-mzNXm4CDkVDDNDx_B6zK&C<TSzVN!=ZCc_7+EVjx&zsWg(f>WhY4LI#I$g;}qG1wG2CV!BOC^-}Sz_;~p_sZ*=6w?Gso->RR_EUae0!ASE0m?7a$F=7o*1rX6;4BL%#5R{I15#P#%)1$|}f-Qx@CN0_51p#%$6Do+zXZyrc-wxe#y#}n410F+!WyWM<P`t6@y@%mT11T4Yq>VtTTBcs2Ze!vT)QOvM$g}gGUa(K_oZcHa)&#$?ORR(|f(AD}dIcWDJsNRTO($DuBJNttA&V^lPWDHUoMMhWdzN?M@#=Cc=vk$G@1eR@Isw^qrB~T%dhho-0`y`VBF>)J>?J>*Q!*E$!YtGmb+4(nphc5m<Vap1nymvo*2t&aaWwXYtsY#7K_MLa=-R)_1caD}aR6-;xre@tuwaTQWE^PvX80ZtQzeKvVjaAilE=c-ub`gPDR0j(bTIUPxebkqw7srT%Ebx>PnU0mBSU)te;8~@Ip{)LU^DcJcW@q=hs*S0(Bcpd-^fipV&J<BS?L9wo&pN3WFJ2OZHU_3>EB7i7J>l8APmeClG!uZ1Ai-0!eoV=A8cff1M%s2cDUwqjA46;YIpahoe|xeHc8($m;NvPhZ5%j=>h8juX#M}0i&m9m*TFS1h4yh9*;-5OnmI4>c~<bs<}JYR=1<7hdFL>Fxnc2M+?E$VeW||darVHFg2lU6N}y)ZrE@k*VLr3L9}KV?r4|{e4kOiPwPHHvzRvR4z)}J6(?$Uf?Ro`<y{fQSv!R=YS{wCkcm$eYwF|e*KXF@<}JVNG|5G2I?+;;v)Gh+>p*Q50@SqFdN4vrra-8+S+;eto*dXzxyFq!GAV+}P_`}?$cDpP41!C=*pInpY^^zAUw0pKk>Vgt*go6%95{%q-Ns>JpStl>6(Ae&@`7OKs8ZV|oEj}?;t!8V>mzGTpsH#WDj60V3PjjYAVTx@hS51lC|h@I-5BoODg_A!RO=$u0BpyD2CJsyow{JR^Z7T|bYR>mJw<n7Qk>n?O(tqW?K<MI#eO?M3cE@B5)+=iO44#m8%dEQc|4J3q>f;~=uB0r5)+t$f?`6C+_RL=Rw-_>9o*NvDFr3-Wpjc=5=PM7f^Rd`?yJ;<s9KtZxh)h`dIz9R8<ff7U~A{x!`CFY)0@ScOYX^q69kZ4<l54r_%fBHXA|(8te#4PG;IjjOwFR9MlMFFX^13%Tt>6FN;=22)(jvW5+<})RTVlScofhqWGHMTC@5O;-zRj~-Ozpe4N;G<n@%Vnd{D-J@4+b@^2?@fF2$K3Fq4eBpS>*&qpg!+QXzGH*7+H-I6t4cll?6$-fPF*BB5RG=sL=e|K>{E2NDP&K(Mb7QJTaUmNwc6RYfNPi7G#@1QAFi0c5abkVqzq2DFk@Kx3&R9fnUO$|Gvmh(!ZcGnHDlBrMq%vaA~6v1lx!j#ze@km3XxNZbJi%#{kpf;3eqxE)-^76L}PQOjl&HOu6wLOfNCEN-zd%kn=EJ7*AjaAm8uPOHe3kx?%fY3htjy}@HGo{j|e>;{d>si6+FRvoRvG!DUD!%nefcZ+G9ox5VdST6eHJ$r?8oW&U*l`v9|@v$hrx0AoV87N`Dn;J*ohh!o`s-{&qvUpQ<9}6-P4&gH;_-K^}j0@Y(XZn2b`elD1ecqRb*@=Q=p&l+c*cJo#{n~n8-Z?3{$A=7mzFy~&8hf&5nxAW5qhZY!F+q59lrv0IXWz972iuXUs%o>@aH*>Q$+R~(=NtOHVPo*-29zzjlO0-rvBLx$qQFJ>(=(sUzxR@gnZmw_qU`~LpN58!#3G60vYZ)Ax7yZJ|J|$P8~nVnB87v4gJQ42%*O5mH;br~-rx)k?;<N=B1upt1!XA>3?mmsRmGO7s@z2;La+`0qzyaUL<3?kD7C1>#@fSr(h+rRI4ba4!=BJ8P&(Nt#;S}ad2BWt=`+i&-FMtOoeqcMaHMVfF@?|;*URRI4MtR_I<l`4aS7G>5!qDXu!l!TvcUr^@qhuAG~j@R2O_9df+DFD3rV%$3TH(G@G%kUjt=_*J9ExUoV)X~AG?Z<TT&rwm863)0?P^h?ofdS>;B>7VqT*8*d)|}ot;fb0AiUhUJl05E}b#_Uug7~Z{@y2`b=c@W~>Vp>(fw97k7SzhdVnLM+_!%NbqVrs-gfJrS9$HhTfdihO{lhoTamD3fE{n?^=~?hZAWq=GZL8PH}{UH0fiu4_@8rkN)t&fG|u0!yta%U8@=Yn<@h^BK%awimaM|L@*f`5Js;I42Jz7_F1RH^cPzXQJ-4&5Fmd*g{2;BvZ?eF+N^z3e+(mW?;u(-5Jz$lgag8fY`Sxa#CW-GH)Hz+E^x6UZ7f1I89S}BvuA&MbSo_6%TH?(m*b-o#f~ReeYtxi+7WT`anikpI~K(3dHB{5b&2MC4%blV>t%B6bULv;_a>d_vF_}zBb$(rsX+;p7%9cGgbE4)wMNm3*lq;yZtzYhk^a%mX5(4+6tt0DOX(i<!=dR8<CBm|8Q)7PU2HcU%1PZzIBCPzv-`bv*{vn~M<0BW&gdMZ&gr}CN$Kq8mt=7IWR$U4qVaLkhmlTi-wFMEak7+;wu>Jpr7xj{Cuxk*MHeZQ&7QhP!9CdX$)A&3dUrR|_}%YZb5#>EBj`h8e9+yr@EX#K0{_&8f;~w{Oe`i?MMVV10>{DxVlPZE3KQ4uXw`&%M}Xwyvk`qr2!Dh`I1wI>fJ=@ek}o_D7|oNJDm-MKLj{e0%5TTo`XmjFeUs;eaZWH3wI5b1Rfk+65YTn=>_#<WpS>_DgDrC{lAyDtEQfH&x=a_Qu^-Y-7uv;z3jEJuFF%(PP|_@4Z0QR*zU!V5IuE^X@H=cKwti3KoF#BZdfrunE0|+pPJXmnOz?$?$s2*<C}j<>UONL&zR}_TYl`SF#Kj+dQZsLD61b=$>=IZP5T8kE*b_o$%IxXnn={6bK;KVD|4H%h;%j;Ai;)5+o_q0)NYXyI*1Cjkj_~}=|46d!MAlufzF>V}inC?N&H7kvPL%K|c0hK@nb&cKvG#7&@@MEPzJ;MG_Hg4$wl)#k7KRV&d>|P6d`zANVihEbZ~^R<NxhHJooRS#r`;5tGpvNz`7Ht<0HaU<ARv?pq~TyJ5=o*k&=fxgMqz@VzGwLU8a7#7(fha;^$Gm{!n|K<sb_s^;0ki1;<MjLA6VE}(;DfIHAP1%0a8eba<?X5Dnk)v;0abiW=|yG94hI}gnwiT0TWdrJ~_6#?cs`P4QxbSrW2vSWXf`|yUY{rEh~ab)+;Ud1TcBuIEW0&GxW}c6IgzGgF<2>^Es>M#pA!DE(pSQ1KkbzJQ&GO^6rdC2of8U5xoHBmHMBUwGAT-YO6)REEK<y;LWP_oy#OZ+B*!{qqZtnJ1RX9JHnMM3K5mgMo^i2o&-)98^$M;`apEgi7R7(S*Qx^UuC2xQPinVN`x+fJo4@rTZ`FxY<sVnhvE2U-y}S2?Zi|<Ng)%hz~vyaCcr#QD!>4kW`%CDQl1dNzbb20uU5M8El<G2?v*?tgm9ZndpbNG=?!v<oIDyBy-_?4xxq}siOCd-vX1T(7XX^cV&<Wx9h^~aVcE7X4KthxdxU#1cM_>8bU(NuYNb2eVY2hF)rOAv1|3_&6jYuARS<|H5rZY{3Zr~j7}^jQ1dE`>3jliJPhte4MZQlKEt-upItCg`z<xBv6sv>`40&XLni?p9?V)6+hA4gZHMTt|eNONLBQ&urM2|HLH~G8hai+FB)NEL!9Mtyf6{)?6MnI*u%<O9vA6(l{R?iZMEA@r+m=d{V<;zEjf{B(Yv~z35<`2Ncj5~y5W_CD3Lp{A$0C_jy(?PX9EnC@opoF&`y{HqY1En{yazt)TAP_<#nJ!>tW@<C8WaCvwU(r0h&>volwG<G~txXiwa)k<bP_{jREGdY<f<IFSV{$2OQ~o3aBWYLOnB5)4D+P=H0lWghTwO)I?vg|O@RyGi?DDm|G_qNm>3J=5HIEYV9{~(0EbnSNJ|{P@0cs@5*Y7A9NNe-S#U%(I;51lOFaYnaYJ#luL|>G2KQ9#)*k)iWH1O=<)2FirORns?5ShuATU1Mtq|1Pf#8l$;Hs&10Wg*pyCAK*3+7`dvASxm%p;XuTzpTiuOuU8S(p0}5)qSW1%@$`3@~jQzPOcafc&p=+fIIf_`fCKGSYZ<DZWodJqXQ$F#!Lo@8unh-Ov?GsPi5`+LA(*T^<ziJ3qO;-xi0+>zpO!b5#T(~{Ec57uOt&uCL{ZC>*Q8@3Mv++!3|Dxz*CmNm1vzDuGJ~~12PGb>D5ZR7&`z1hVB1nZJ^<lMAtpgL`*t^&Z?ARJ`D=LuE0)I<iuJN5>l2$w~u>o5<=>s6Ek2IDK<@>i|vQqnD}7k3Wr0#@lhL^IU_~=-#%cQ+pY9`vi5ZyKHlE^tDz45c!3&!nrm9+q7T?`hF&rrk5`sUA%3*Zd*$?I;x|VWSgp8{R!Q*7wE$H4IGp+J$%`96`xt0FjVJ2|_1!#3A22iNhk7VelFD4cf62n{z>{2(Gp|?e7_s^OgosJ)r8IG%>9_83et|^6jZwph#C6~vdO}%U6E)G!oqDv)xO)P{S6TVks}*^JNZ@~~*p%2Aq8xJ|c6kxpb)j8A+ZqgCv9fVV*O@Mi^a)*sHhQtd-hFGnWZ#dwW8tEoZk~>w0D4C>+i7(<n8L^v#=h=CRe2%j!Ps<{?VKV`hGTQaKJ%R*c}Y0siw$dJWt$oJxRt`kNgLQ*&v>k~aZF$Az6t&oa;s%@g3G>J(6)p3{Rj7AGDb8wds@^fkr>Od^_DVrZd)C{^6%DDUgj_T^tIG~<0g!S7DBU60qS|suD$64K@}e5Zl|X&f^F}rF0}iR$4ED@{g4*kE=mW9Lh+(y8L<Bhl}b7dt*b|!k&ZJHhz$No`?PA+o>CFsw58xe8BOeXZ<t;hUH;#4Y-K5`EV0ZN9%-lM))kZ}8zufNL@SXqz`vbD*5-t&p^&J9nc)d?mw_PbVTg@>mZM^bSGG)^;qT3pYhIbewQW)Ou0+Y8;j9ZJDNdA0?$b*RP&54iegQOJ$4CxFY@Ih=?$XFXwE@>{nG!OZ(a|U~d$f_6D=3H5XKI@&VL)|Cj7??OSL!N?%V+Sm-17|+y%nT`QG9YAQ>Np`PLzV#<ZM!E*s)st9z3trZ3$$D?JsMri7SQVDROla5Zx_Gy~8J<&LJ=<|4ND^QclQmoM_UV1Zfe502b#dP$DgKY>~rg1N9CDUUfWHi`(J|3qVUIeG&(d7^r;WRjI$JBzBL5B3k=>OQ3~Eyeth9fl>r(Uf_fW42kVbo~>X#g<v7rKO1|V!5%J>hoBqY(qDIiAkXVA2FNrhaR^<$MAf6bL|781>Ce@N=S3tS*dTy`-y!btNTor+rrXRObB$V_?3`~A1OW`C`7S)3kYc>CBxF3r9}jXSmFFV0sEGkuaJqS*@nzXMkf&sOD#ZZK6*U^uU%8Uk+zPO$u~B9=+1iL2A#LVwZ7^+m1RJGx1`!Ml;o4)v$K#lm6P~ll4ehdN5@?*`vm1}%0EAE+mLz9?+5uCwSTj2VNXd|A@R3)G#b_JMUZqeAR;biSb8+<kc!T5h;M*#x(51;8&dJ4eHi!0D&@BDq_5lP2{f&TQzujm@M=<IX^=%K&lBj6M;~4THXxDzw)pe!JST~7^S&hyVda%BpD&X5B6izc;(L+J{R6&Z*UzcMZLV;I(m?e~UZ!p|X2xg!9Og--?cKB9ib5TFk6T^!et$B^-lvL$IJa<J=u)WGWBRw}=t|rACsr6v1*29Ki$O$`3*03bUzN_~L$fokor`7`u)p~G0qC8044CVq2CWW6C>i1z5IcQ6q;-oO(!dS_0PQ}H_lkQ7OrhY2sqd<X)QKqCV&t;B>o;Lkt51!wlaeIucbE?zb%HnLNNHg)=VP@Fqs$zB7NAWL{hGJw=<SHD9C`A!ULQ;ES;)AhB^``<O7hEU~n^=2jfTeq#(4#Ap3<P;K?G6ZfKtkiThh?k4Aw<6rA?4&cwu(l3nhX9Efn<xnB{pHkZZ3t=Aa#O&=g9>GMG|zIAg?2&l&8IjtAJ6)@hmqSXs-Uthv3Df88B>aZCjlRb(4A#NR33KTU5gmIk&IT`xC-sob7_SaWei({JdB?GG{I09|Dr-R<6(1Io#6pxl_|v<#8;~V1F}q7axkl$n9%#{lR&)S(JLAb5*g^@MJ(LZ){kr33t6eUes{a(}5vIIXn#P=y&9xx0UXOjbGo5hZNTCG{xsLSgG77MRvx9DNk!lWIj&wV+~atk$BF9>R9K9tZxG(B18dvcSo5%<x=>HC?1tj!cVOr-ETK$z#E<NprF$2Oe$Wq{(Oc$pIRgd@htoS;{H{J=VL-VK97_V;&pio@o4Xbc%sMuzxt%Z9Hgc$N}Tp4EQE)EE%k*vKOSMJ6Hi=~$T*3iybS~1X5(x=6ki4x5laFEyXQAKQs`=dT9KrX{~?!M!M%Umbo$OOKYuKAN5Rn<3@y$5b;g5`YO}Pz(JoPju$`hyV5+)?Piie#5JC3K8_V`$ahZ3U`^(9Jr$4=|`EjX{)^OxcV*Fi(sa_3w0<)&B!q~Mjq1By-1Y?U`7_ZO%<JB@21wR<OnaJTK@g4D#S^Y~?s=WSA$P+TDsyH9w&{(>CiW9T2wJ6i{@s&v?O|zqMzxc8az3TtN)V;j9#x830yRhKDdobQDN8NciWd5CdXk-LjX?Qtr%CTV!X|xuUm*1)~kb(#_b#%dIun21IboA(Kaq#>Sz}Z*RgrfsSS*@p`4r5fpBsZD*$R$H>H}-zUR#S!C5v!|^m*Z?QTAL*2x{q8<J3^*R(8UcW-0~zReI5@z#IHfct=oO7X21MUy}8KP0^?yNn21mjCg=I6y__2S<n>T4x~s$?X_YQ-5JCtKd7!?^6If{fGd!^bGQ_-8o66yy$U1`z8JdoI+%D{8;jF8h;nX1q8UxV}2~6@vvum;@)d8~fNl4%*w<m=+ghfKQ5mv810@;lR7g{cL4A&`mV6Fr7CU9L1s3A;EX<S(O=m{`lB2h*jMdi(v9=bF;HE1E6g|snLNc|gkVpJ$((Vew5NQjfJR9OUbkw!xmuPwj8<Z?wAp^i!I;epxlc3qytT<B{a5Msy)$CkBc-3=b7^B*e}jsCL-2~Qe8SIg~0VALlMP%j3T9Krx31%VY+m&OC9Lhq;GD~Y`W2#j;NNEm;C+CcNGX)h!Pe!-YyzT_x{P0R}NN6ZkVrZ63h4E;r0rc|Ed@CWwUNHi)}>6SH#g|GoML}(z1S<A#fGFl)xaZzD0kOZd*n!Mf_X<;8mGTw0Xg=v8-bnBv-H#xHkej~OA^SfJ}4%kWwVJ`+g5sf201*xAKlzaEJ;jP;6?1|9*a1ypnV8R$<Xt(YiD4tzm%;KMP95HEO1kzZR2*@bKb2hJLQ0WdMClxkt5qTZ${ffRzX-SeF1PNA>U1h?mPohHhE)Ct(G}kYHz?vM@r+{XM%au9koiKqru`N*xcL?2U`bO$*aVrvTSSBkL#UU`NIDnX>1C4y%ID82*$kHU#3Lm{Y`~OZmausj5$oRl8$s+{Zc_QqjN5l$&kL)+K1aTIF`5IgpFPtJ$7dZry8K8r-TZD=^ZaVQ0MPbC!^FzkGAPWk)G%R=*9pJ2iCaEozUof?mRN1k(=;5vnAs@K{D5nAyQ5`(1);P4s#;GvV+U%jYfyiT%Ytmd|3XG>`aPy383iuCgzO^y~OBOH+8{{;{jwElD*ouZA<}sxGM|1jn_R4?4Z($#8&o=P*C?UUxJ3gBrNvTe@0u`9D=>Bv@yGV_9fOtVXp5GD*vvnYF%-qy$mcQ|Fr!pxVJ4~Tt*vEzO84jvjf1ZmOD;J^Z@Hm^9Xjy7AWL^Z#jl>`q45hM86ypRDwiMMQm-5K#&1>cO2NmZ6hS9Gu0!VGuN3cpguirN2ov}y<;!!QhB6%MrNX*kyIRDKAWF*;RsFq9FEW^f2&0M)xHL5Q+cWu4$gT}{c)@rWGBJ3b$Hdi*G-L9J}JOd;4Iz}EFp)j81T<zD8d=7!UB_*gTgABjmiNp@r^s;xK#I8IjNFON}!aGG9Sc=bD8{tYW9n$V+##z3b>Xg+eoF%$=nYh_8l@rGx4=@n84ck-{7b_o=a9{KZ_}gHy2rFk)o?+q_hx`^)$G|k{y}9_!ISDV5g5zU+hT=oHIs{952~m3wD$sF89y5#=d=dxUp*)fG%d_obZoHUR!%8(rW)B?|`4fYX$YS1KVf2V4Ow2mkU-;%uaGq|g_pVeq(Bz}Oc>^nzGYG$g4(7neAY<l_<PYZZV;CTfDj)^j>eP9W?o2t%4!o5=k675B3tqg)2pAy#=321gi)pwn)HF#(vsFcr8ogF?-+`{jv8@&t#n6Cymm%i_5fo*qgDiQ2NElPFr%Q}QNFuDb@*5jjH^M{{qy$2_doPkOo)9~SRyHM<!SKi%vR3PmGnG4Oe>VpUNaR>iZygk1_H3MA(OZc>9NBO)D$^1I<jn=L)#E1?Z36tK5Xh^ZMxpeb{BxD(J^zfsx&>HcOs#O~Sp34*vU(NX&bkH{q8=A%?cg>f#+*v%R8bf^eb}_Z?fho`T1YCSE@+D6;v_v){pvad`*#Nw0&2v%n0DTrqK+;k-NZrXigff9IN-qB8a7<hCOtQ;9z>7Wp|#jB@xtF1&}BG_Wqu{aCY+5l5(n9O<w{PLg<W>*fD$lUmo!m0qNY92Zr|;+qkDCY1&Q7a>JV-eNu;UP?s|i}jqPYZXKaz3?s);R$fj%#QFq4d>Qk=1c;ct{L?m*L?gF9O!n3$KGjIlEWn}qaQQ1nCh8M0aIvZtC=!`qu9NE?y5nbI{=C(jhkrDoklwcLgwTR<L9vFF<dpdOUEO_k)>cnXs*YW5*fzBZil?;9YBH7NplG}lN$DK1Mv*<UfhgUG2oeO3iZV8!U6&@GR$K}*0itGahWLA)6$Kjt_^nG?jPesaNqT3~73tK)$A8Ko18PHbD3si6u!957+K6F+E5Txs$kyTl^86oJJMCvo`<)u%dRtqNa+%freMf-fQj&C}h!E3HOTr+T55r8w|^bno5eBb)*$tqeP^CJUc>xq(TF&bc>Xc)98AaYW5C6rYG?V})tHv_#`h5}Q!BsOZ)TZO*s=WoWGp&zQFt4|HgT$$S#LLA?9Qh=mRIrIl+n@5gT{*V=8pR7!yX<}s2uKnhSjwWiwK;R0;GHWLTg1(H%xx|)>LbylJO%&n_7%>JW%q<%puB&Y1?M7YmzROLf=78Osfh`KNMf>(Rsz+0^kiy_b65uqK9!X9(Hv}MRNCPQ;xtlQJu6aZvJ||aEbTWCuZDsXO{v{2D?Gd;ya7vXW!l-T<`M-u47;N&j$YqR5q8ONLMof<dP%%+9Jy2f7(O~5|`dg_d2`U{}nN4;;3m5z1!s8<(%yFIn#(`GLxed^$N5|2TB^v2fH3N;>hWCZt<iC{deyv+6p^Yd-_Icszrc^?Lcmc5M4)$Bk?Ph}Ct0g77mdb)`S&KZ2bMv`0`b_}H^AxKbb>CEJW|qPad4k0PbyX;4a`cIA|JeQx6ja;3w%o0@eyL(((b<5sfF}))!2u@;cU$xn&zeqMa0=<*f;;m_jHHKzPK39gg4@Y4-9+OG$m^fWf;-#4E2o<xKtRZLXT+zkYIhP<d*~JPz@)QpHazdec4aA-f?FgZ#ogNR_}bo!VM+ie%)Y5Btrz}g0vy@~GTBBIVIXV}6aTQ(HO=?~&CXK`yC;qDb+&GHCbnCwq1y1ML)lVj4{-jbuY-NJ&Oe|ES`I_EzOCsG=30$V=OfJoi-T4$6GAr@3)^lrV!|r{1)2qf%%JS-X9?D5y{)iZv*%BAMpsQbv*cwHjrm;>^hsL;=#wSt!@XUedc%HHt*4l)T@z={`D_3%Q(~%6dA;zB7b;tSSj`mr8hy!XK;U%wCv+f)`kXZ8vGq$`N%t9&l*v<Sl4lm|)jY|bT8d)%f_KajXFxVfouQ=o(r78V$nPDBMvyAg)0;F;nX3Yu)B63-RSi52GTbI%xv(V2JGasxCBWj=pGL7!v%6=^p)uo1rKVD)V)^G++_s%9L?_Zq^tinVtp#ox@2$8Fngc{G-LA5GB#H!Wd5)7ZT)s@l0;z#}7N|iBZiHQO+*#K-eo&F|WJ6wDQ_-tRs{pQ`;j-N)_4yjNi_59p+8d}yNrx{J>!?0(XHVJ_4UB67=ox?!NBo_ve1BD01Jm<^a@xI#Q1xWJuyOuQCW-YR{A%y^D=M;>Iwg-Y*#Rl?R?iLqa8@0|^l~1fwB1iMxoM%qmZc3m==9B;-2{)>L>TOfYAYnBdRkDhhFkbL(;H@Xv<<}Aml%<{*rg;VSQQmFk+unf^r*S}6wFK%E%;;no}D8doURT5<YrkIBCHQ|6@Q$?Hdm6YHKD1!5LnfsIWN9d!?3cJ7tu!wi@e1(p~v80Rsuooi0fbUrG5goMWq-$f+YKRIH9_Y9R^8f_CP?2Q<+wvfQ2OnMMBaXrjrSg(mJ=g?Jiy46$_f8vt+l`FV=z~kf^pf(}As_fhXDtn<Zr=_@>d#rHdF$5MQV9K8?g*rUvukYIz@vd)N8>H)#}&uBCno*Q;4!i)U;KW8!xFn%;kV!$HFl$E8e%`=VII(C^a#^!VM_Lqgw`Qg`1C6^0B;2_vcl^{t!iB}f1!PYy8oVHjN3y#SqUf)pkS=A-yxWh1}fCQ$iH7t>==;i3TQ*5tC#ad6K@D()FOYgYw_frrT$c$gZXX<8*7$9c(sG}Hy3`GyE+NM1S#_aUK%5_U4W%L7+8$esIcEt=X}$Et;=5;g8T`@c)#V6dm&8*>mI`89=z0@W1Ck@kay|4r$Yid2dL$4vq6;!SCmTmdbB;eqhY(9q2TC2W6*;SX;6{4riSS3)RBJ{L)4<aYKyjH|m8iNa6VMBng7VF>#z*mh;lFf-G|vJC(c2Yrk}wappKVArRbC)BNB<nsl@*FX5Uf3&&N`Oc<+P=wZ&;jB=3ef5MhUO3^{TCMbS6-#!NO%zeu(J#!{J9<4&8+J-8!iYA7oitZ6qXbwC7z3FcMRJkjtmr`|NLa}^bxAr;PN`5xhD2NNxtd1(R7+&unySv0BB#@WC$nDNTmenz9>c645`nbXt&xxIXrx20BxuGYsPZtlHuyofs=}^Ig41>Tt{R!1JYAbTfmG9UFyZs#>4tA^QJUh_>^VTTTm_5THWI#B*_xQZJdHX*$8~m!bS+i(m?VzVUjrQqO^1%ur~FBy{_KEetwDk>iB#7Rel@&b$Mt83c!?bXj<5f3oI@t2YxsCXk+-5o(06ar$qq0Hu#&arJ#{5MB!<pDfR2d8ZT;lUxi^c?<NtZA9?ZRftYnB^A09%P@RKpt1hdj)M6=Vr<~K{UBSiq!nfSR}s-Y`Zan7$wNIXk~$<?xO_5+DEx&YvDe4vp9&KcR^MSj99fw}OR-3c1-ocKErLbTI{pFfrh>s|_2%y+UxM`l;^Rm8T{{h;@fAhgH1Dqx(|-ByN*uOzCjs=uZc%tlZQ8*GpW<_Rs&D;ln1d201JI@MuSw&B}s40L;Sx;l{nUUd$RgSfB9k&hZ2)lgD_C;fNvOA>I!KXhy|n2-33##{w?Il8*MRexa|iF}x^%O>ybd#<`$fxx#v?tuC_HNzc(w`<Rj<#?bN;$neYnwFTGT){MPc3bk`bgJ2lPFWQh$js%hR0MQQP}1K>IB)^ZZY@`TEb&165G|fNUw!$$u6aJVV5;gGxq~N$wmhK_Z77mnk|CTJJztpF|F)%WHSePk%5RrfaA^bcGk5X-d3zu-;;>XXqy7pM^hY;sd1rlrA_w$`^+q=;{R?<NW^#&dg#oJ8e@LHBfJ&2fqj`;sL}`{8K<G;4auY+)B)%j(oyLO<42-eVoLObTSo7l^$th=X4^ZL%F^5KM{jU|}m-nBz2+IN6Q>6UIP>9KAPv2*|MR(|o$6b^#EL#+_IK#(+0~`w*Olg}bri&7G`$ZU2p1=j;fwY$uleNVx@^^}+Ji-xyC(+I2ku3z`wlZlTb*ogGprB(X;0TT25zLegE4&=SpMhjGEjpMGOhACVJ=Q)WaO3lEaOZX`y)P`K=cq+9Ns@yK1#-d1AQI@vBdEn59=TAD3WY}3jqucg0GL}g@)WXN+>L-KJl|c~2BOw7+5n($z33%YyR2>6+hW@!zk)G}IZzFq0)evQpY{bO9Y?1#Sn|-kXkz(5-c4dK7`-Mo>5Z63u#FRbJ!v6zdV5LnSA3DuLfczlLZsAFv~FAo&EJHX!rl^}i@^N!Ca>LW;-`wAkS^&?5E6=v*0O{WuccKrVfSfK1MJncX^>?gyEDoD05pC|UMli&C?@(Sh<mJhF@2{-;8R!QSz!_6ZRvMXH*);46@#RK;bbrJ7XbC)c<SmCSLFX<zO^{jv&t*3?E#m%edT{~IVYPvGaDAq)fmDrr5Or>phS|s*H}6HGBqlsFBr2Ea<hivYr>s9v6qc%CpAP3B7#~uD1M{H8yvVW;XfdScx9i(*(hE^w`zsxOH?v3H&Z~bKnuxO05)m?;O*Y9IV?#3Y;JnEVU64nPrdYrYX6oE8nK}50Bj!cEIqbS=FIjgh^bMp*bH9E6!DGt%rzeNF;!%YMGeaMS2I(E0UtqTeAy!Ug#}u$;6Ik4ETu*sVkXL2rF~?%&3EjDLx0AGHN;S`!^Sbe#g<bPTUU_UF!bG+f+Qk#dd!)4fWbJ8+qvv1W=Xz;4}t$}Qwk~GgThzn<TzE!WsmhO)ZjJGG{4?QWOl*c77q!Lv73G39Vk^EV{hC3zzW7X{Fo%mw8Gw|&*)bqm`Yv}BYAq=%P}@$ru#P_qNH0v#n$bV^RA<iUq}8s$SB}epjFIEm56`D&bCEw$@lfv@BR7MsO;BIciJd13m;4LP6@AS=7eP41^9r%&|v4+k_LT9hz9mB(<NPd3B<$?FsE)gxK<Ph+CcxgQ!N@2z@1(M>|{d>mHUea+?eZ}houNc)z2O9ra!C(*3wCK?kEmO<Pd;EBG6QOO-59Svvh=EsYa5nz<-d_kq-gC?yXOj-bxzGB#e&`WIga&7YcS@9CtJJ7YNf6X3gq+Si3p(15>rU0Ct}l)n@w&x%ayc^$Rdyoqigcaz-dWG;)RTLLu>jxpd#9(QdSkcc16R!cNMG88v<_%LfU~@*!xJ>#NrHp@J&H$z9sUo<g7{@D6tj_hm<i)g4RJR}$1*VgwegB(JLuYiu?FZkeA5l97Hb?f(ZTevb~A)MB+P-JRLzKDm{A@K2J6?mgHcsLUGsrfdJmb3Uk&heB}IWZ9pZ7yQcq_2ehIDxrJr(Tz00h!=mf*fN<IoRN0BDQLj#Z-;#y?4tx!np|<R;#s`Kh*9s8qPUr)rzCstflV&7z%aeP`IDcx??=(-UJ4Z{gC8oIr(85Z4WmguvL;VAn!Ew@Ec7Pv-#(}I&zm$f2OOqO6+)kW#LHh&Rh>`Afg;;vAg`U3KLkU)T9Y_VlkGogToSb0bmRrBe?+fNFC+qx5y>nVmhDjoc3s-ZkPd$$8GWWAM@$^(s34DFvXf8S1!1hiwY)Uu0h3i?XU+f%VSRhKpHXCbT2uJmb;~<GXf<Hc@lYfPrDi?(K7u>bC2u~NAGzvOPO^Stp66)8kMh0tz8Re?tmf&|B2)0SFw7~|l#lVzPJ&vEm|5Ai+!KN|6rTXPDYGwUONnCaO4Z4jR(^9{EhO>xwHrhHp|6D)Rq|W?GcoTap0R*!kz=!uCbat<0r#kZZ8eg*PD-2%%OG_{#GS^zo^`f7<xnyHyJycjyj1v{1PU0rGdG!MxNnog0{g+-CjNe$4d)kxAg#0Z$#4*T(qolnTQTjE4;n@gIwIdqp3Fc;R&aO*l!I)GxQ@f9JvO51C!32RMc|N<J*yo+17{_B;143s3uN4cF%OcQh3X`xC#42`pjdM|QCXIuy9I4lgNN>>T+&2QSyCL#f^Y8t@`#PH2`5JZrGkN_<t`@4tH^Iik+!~QcFBoN-+sD=fJ?t~z?cTZGx7+y46e`VB+{6N51HYiRZ6F1&@W-wh`0R~UoRSnyTY9d5<)LwW$?bYg?uV?K)7LpmTr(R3?EC;sR)e~HH1uf<BZ}AVh(+d(8Si$l=WwWm04GF(hlH0AcdB7!O{zML@H*LdpQv?+sZ8n&KXd<1TOK%bo$zn;G{bVk->W`<4ACx)YjicK3Uo;gt>;G*g7y_KvmqK>@wUWSmkZh({)<WFv-ln6x1nDp9FXh0oiV=vP*wV4+h3B2O4VM&+QO4?=iVUa%#dX;5RK=A!IO@Psk$C3x(g`FNDd+g1FNlF)7kZud}G=u~UVpi<9k*DtM{2RGgjxTFzho4VuH`O$rf~zr6Iz@hyoB+!!%k=`!~~uO;%6^tC*0WI8SB#eOv1BmZGS8OdpsjBz{AmS}*k{pG__xfcB;PDVUdVBu;e)=sF+sx`?4i&eV2oD@`{7z<-Mt4l?mlw*QS^kj$xsUotlV*;g-K`Kug65`b*TA?+HV6ZjZw}Jg7I>2Xh;psyHyNzos4TZ)*xX9ZWbb1y6^j?D-=wuyOO;KGOX67OQu1l3FHi`h_U02y`^nj@``SgL4UCGrU$;tMUSi)%|6JBH(Q)rdneF|75%reCJ(A54;c@TM0Z;lV+;khD%-155~@QCt&^p}3p+;cfKo!#$&9G0RcnNJ$viAt0b0~{^_{!VVUzJEnq`3fk2B~wx?!4zzwPJ`o-W3+ZMUigETNO?SXhNyvlYp7qate7uCd&<iiQNi3>t-1*af5-%e4~hi#s_5YCF1uxSl-i{=MDluQzH3@S7nQ6Ytgt>csA;$rgC!Uic};A4nOl)>1$xmv9BjI8AMb|)fE}5V&}<LoR5DqC(_O0LG#x;s6&jXUx!#-9Jx?KcVvLHi4GMMWU$cT#ng#+B`}3hx$AyFZ^HvetaLk(Q1{lyA9tUeyd6djb7%2iWQ1Cj>t1yu>fx`&%dvzT2G>Is}I9L4wDDY7@dsf(9uZMv|)5F<|yxugAzys<zak}e=2l%86XH$vr9*gm1JF4h@BrWHaDr;8bOc8s0Wfp8l2tQff0P}$EpKxSnjv4-p*je+BmFh!^p|=VgCT?+PD7FT2%2%Z6-gl;mohm2xW4)CF+FLb9d8?};ro-5>(*=sB5=0yzDyk@0S%eJpMB>I8=O9o{Adpukemg0v98RY~dTW(R7~jz>ktmWQZr6-q7Z#@6L&8KVX)dX^-b`W<!H|{UhBbDqw22u1MGL_(89lGm1{DZ+3iJg~+aNnl#1D<lg|ZQ-X`8-3NHH$<nZV$s3lIFg>^Zq5&d83^KxqRPxR{_CV}<gkLKmJ_xr>lp&;7sfq$P6QNpQs+;anN9<GT5%egXQ3(32qzOM6I%pT-i9@+PLXg9PBLbPBVFd(5BOQD`x^&F00nO_mI(@(zLMnDbQC8-=Bn8uZzhtb{yZ%bqWlG&6JBDbowk#QqPmC1es_(1KdW7(2wVgVdeJd1)ba&Ou`QS(pIGk0y6@$^uuwqGKbaxb~@@+qf139GJ1XF0Gz+$t4QcPA<5P4OT@}{&*UHhYdGSi%a9%3L@)twBEmq7S!HGOR*rEoRWx4Lm~r#)^L?n0VPqhe2%Z3cS;PK7@(DYyzz*SJ81mJ_L{?vFJ;n2mYkJz=;dclWpUf@pP`xrthWZw#=H|42DQ605{0}0$iE;W#@M<tSp&dOSZPXC68G5jL&TQ<0M^;ao?Hx5nA^Y-E+KvP`aO1*$KcVfZ+Q+LJunbCuei6J43nUfC?2j`*)N&HQj^n?M_uFqHMmwOEhXSQ&>)EHN<EiQaN@e4xLlJ?sP?Rmwsi&~DXK1y41UXKl>TIbalWz@0dT#*CV|FAEQ)}_FY1y2&@k|tW)|mzTJTh4eFU8n_(O%ly%gSzC4_sIIVcjzfRFe#0(u5&_lfM<O4T(O;qui+#9W<D-_Gp*_jI(nIXM1WI(xe|1HfRV!B$Wq0IqqFjmg0(PV7QO+~SXC2y`35r9utWXXHQv&WN-W$r=J@@w@ne^`Et7<TvwCK#F=<)#f#5AJ>9XT^?9{*oy5N|BJ$}KZbbe&#FZ)wj`!koDB<^xQ1UTa+#~xp2)w_gkLVN<bh9aV#_NZ%DP8bQ^naW8#37~IhSP{l7Bra6YIzt*7QpFMTZEIA*8O`ub~FU3V%hV!>(AoMHSM`58(+R+ypp<<*2;BdrcL_o3gN`hNy+r6f|7P)}zw@Dn%ivF>-RXR2i=2vswE|jYiHw&&JKTGxokYKM-sj)$~IEwJF}CCJKYfV#7tEO-i^K+Z)TanvhhvOh56;;CLqzzA`HGS7)z0ED&6Mjxnf-)nv~YwZR{*0`0>P)nNs1xu%dsq!L4ineD*Wh!M>K`N!S97|@c%Bd4OVTH#znFabcpKObeIb&U#GILL8-@e(<rJz;5(!xUqlz*4>naYr?b^B68Y54<Es+E~#^D<rF?PX%I#S^ZwsK-myO+j<llybe~*R)0@|(@Rh%D5-#<q)7H?t;TikD|ZzKWd>uGzYV%QU;bv%suj*9@f?@(kWHIM&xGgUV$5A!G~ne_a6w=P+4SXa5aCZUIP5<Aa>3JR`AY5Ai^Np}3`QHUK+V1_)=tY8Btq)WGxZ}+YVL;25M<{)5i&^zjAn(dLMXCCp+a$)2_Dcf#nH@&0%kOP1ilJ@q;xSf{th}T;(Z!egwJLAy#?eyLa~0?sfbeNai|W8!pVd}l1q?6(QJ_w7E;&dzVBqY=e$kkNgd41hb`2c9om)+?&#0ATj|TnW56F!epjx2h;c-uW%=(LYysxFu^941F0*>+%Y0dITOQAF;>b4j88F789xcm-wRq*0pu4(CiT>9L(GDmuWlad!SYwMTiZ>GgPJd9mQ{VGn)mvPcLYBA*3UNJl?V`yVtiG;X2MbBNLyg!!-ZrVvv{?hnnqO0NS+4Fe*JVxNFWoKrFXoN0W7vxBS^Tul_k|wBtfkShIuBXC$%U-5j^HCw=>IJQMN%nTwgJ}XvxHURF%v$ghw6$1@79uA<u4<xoG(UvLK`o-!!&RBl<X_xdz!(yfNly_?}QA#OeI-!%DKlyo93NZl_A46GoqJE$()JM5%nfXgU?JPJEZU*j&-9KvJ1>fwlSh&VG}22aVA4<sVAMR(A)7pAwbfM@sOBz9R<I!zsW?*;?S94`)vUbL<9hHPE@Ys-f&-0`YA|ocEYq2w^y)AWzhM0c~lRB>2FT;e7(7ZuA&Tp+#mrF-Px7UlaASe1-BFTnLzZY(?nH%bD6C?)G;4wL)KY2v-`6QuMy^0SnOGUg;B19QmM1FV}?DU5mD_qCVhnXmM8Y4r0+sG<bJ0Uq<}jv>QMgSnj!WGclLSh(163gUY${AzNJI`@?f_HNEzrs1WM%n67MqJqxd&<LMbvvMt4qzf>qBtZ5(3hPk39a&|fg~xM@vMlY@DT=8|RSCUU4kvVrG6qmR}($$(FG9|YSUKoyNazV!TE&yQ$y0k6l~Ym^Uvd4`>34D=ileUn*tca+uV%WKFTN%7vBP5*|i9^HpO#w?kD9a7-<#Zt<~CLSJY7z!SsEyLd;gk>`d$^}z+jV*X@Qrw1>j6863WCy+KAR+kQ<#djeM#Fv&ik`pDUXVgFtP`nr03(#BTR7RX7wLC-3;A-Xyn%5Rve2_mGk+MYtH6tHcpZD5fi=4}>D1=afeJbE4bi@&O-fI+&;3%a2DoF2x`qsu1LFO+gKqYy)64nU2r5<JAOW6@W_B_a$2#I;Z;@-+aa2ANl-Zpu-<5(62@?pk>v9R<fh!0zTPgCEi*NJD1;7tAlkRa*`YYVpMahLRxXmy8kH|2J=Ft~3ZI*#CzLo@&#m(5b(NHR;yWq=ABAqB|v7_uwv&z7L`SP^E4TjA?+Um_9>@1j4;y=fgVe8jE8U>p}Vt#MP%dR4)hDoHqdrMC^lA&_BmUI>dE7&b$>$*cSF@VpdPXLyCPzpY9|9^&*Nt77ve9`Di4WI(IKvv<0spj!+M3~k?i;G?UJe8dAEHt%znqPx})8Ood+>X2~6}Nm0Wk-Si{{`)JRLY^#WPx4imY5_5t*+aWO0jwjFFTGOclN46vy<iLfH2J8P`KOUvp%=-JBdbwm|8ZV@QO03uS>-lC`JX4LVUxCK6XlgWtr>=ED)M*EAj^W_ZD<*JOhmd(nk||AT*Y2+~`cX(Ju1(TS2q`TLM0WOPP1pg&^4%1wFnhO^Q@Jv8!H<7P2m18x5a86Nezn&fOpPP*giK8n6MM%*F(K0WXoa418v*&oY4T@vag*qP{8eA+=%p@VE)iV@3!q;G|}lehQu8=)7r4VAs-^&E-gP1HuQ6ixe%*^x%L-HP^UR&^%1t=EJ`^cJd(MOHYZd%7at4S^g`aQ7&DgS_LZm$_GOC#o>xFJMsV}3aMGKBtb9L#gx+{797Q0Dk(=>LC_ZUs30m3#U!bCAoTWx=G9slmlBvQ+-K>Gxun5Ozc?6(1>WIFk-jtws}&|HEK=vZ{ZOU)$roH%EFnY^vr%hq59g$fepLmJ!q;(xZ=Z_m)|`NG-nB!Jd|T_(IP}@qnk9lIsVuSg>NMfFfJ~6E`?^#pgV8H!jnR<q){s@dOxjoVC=uaB%!qVLNJc~=MBYrm=DC>FJt6#@<RY&JmBS>Zn`2N%B1)n>xG|hkhk_3vuZ^v~W8U?<ocUTqqVbzvR|B+QsV-I_^Rot7Xy&jXZk-+oJfxRdwkhKbpCY!D)HsR!kHOEVTJj!M49~!}FX9#FOmtFu!VR5qiZopBChJI#WP``Mx?qWU$=jk-kGVF>?lL#9hJfG(s)&mPPOcnoXkWB7DAtvI$#P&r^mQvE_}4nrHADhqj_W=ndUvC}@KWiY@Klue-sssLn|~cct6IMe3P0IovuB}P#QIyO68F~D1FG?5+qi3yuiQOLTo)^iph3i96CtxzewhOw*QCI9ElHtP9#m+m10r;6sVnteUCPA=;J+bR2Win;?Qe99ctltl3hDE+p|iPWDGy7JX?)^ZI^yHWhSw;fr(_0y*@7tS9roc(#mz^oPU?KSa!4iWTdKwpR(>*&+jV~Qc9}4*v*zHms{(m>;`B3|L4P=6zwus0%0bt1AhB6O>0?5F5$sGxweE%ZWQlg5`X`Y^mn5(Jp935WTA4(1?M^o8rQzX=sK|T<J~fDSPvvc=4K;W!X_0wn;f$Z?wJ3kaeOL$z*1*U2RV6O<`^A_ASY%PsGgfukSOit$v?yh~nbo-YZC$7ss<N^n#Yh{z>h@&2WP#1hbbbhvt)=l>SrdtHIH~6%@h9;q69(%H%HEqC788-CR<t_?8d$LRI|<-@bDMF~91gHj90^3Uf(x;qCn7ghAQf~#LLH6(v^q4bmbL|e2TU75xAD&-)KcKOj;A-8=xm{>YVHhqm`^m&kdue;D;m-rm}8Nw>J~IT5<koZT&pGp_y-9J(!159fHVzV*kA<bS&esrU1m8(HbOZ%Xp;<ulr^4UaXCz;x7Z(e`{&#VBaaP>g}ZLS=ztx4kT$6%_iAd8%dM-Uv%f<iPv>t(MZuktZUzMvDbbEOtoESehs!5Guo7@CmhIrj<aD_b)_t{oW;!_lKry*zf_OwG2f9q-^i-M#U>x@Ij|jh~nr_;F$j<RjB+JRM#lr({i%*_qtu({skXDTy$QGpRG0!0hjF`L+IiZ|8o?{p|bRWctG^ma-${F1<282ejtHA{9GV(ZqHm}J$O+a+`i1tAhH|9DGHh3~v3;DU$q;I3a^wu+42FDhF4y3GtDsJT0pRreg@Zw|O<2=2pKHr$qN20J7!GX^R4t_~WrY38DnlMV~A<_Oky!MUO%Fz}O8V(m#KmuOSNOe<f0O2UCUO@vw618$7$y1DbZH(>k`;3+-OKLUNmOxi75cfSWPnKN;+vXS8u2}WqixV*&|F0V#v!$;TPc%<D1m%JI$h9O>#2#F9N}-^aQ@UsxpBDYv`mzLh$7D{L21%|=8P5K%Ymt3jbtGb-b5>;J3Nr1d6t*|^U0@Cc;=^Xl3zB|fSn-8>RTF^$1Z?npCV5Vm)$!l=4&cDqab^qw9%#O@(rW5p$to*+)aH)Cd0tVro}dMIGZw)#bwNeYfW9MoqAw1>A!%UYZazbeqx*Rp9eU@5zSEx)>H-t_;cJ;XUin1MpZ{+q@(w4^k6u@l$$M}$+)I8<q^owD`N+epZzFh|ACn3FL)h;)uK43nyl=ArE&Vki7=3(aK4K26vs5$T!BFYwYgwNryXJY56~vDL2P|Bpn`AS_aHD!fD34O=w-!IpV0lUVI5(c>0xjXhSH1CJ8$z`)$w$@Y3kUyGBGcd}8obF>p>(^*b&97jl@J-nbu0+OtsU%lcF%RUIPh<5d`_<%qMQ~hq!G&Th4#ddqrHU3GEH}mE+y~2W_~W3=Rp!f6kpj!lVAWseIL2~y36_LFxC{mdDNdY8!PPb;F!C}>9E>Lqn8g>32i*YT82DzgnsSTyf-^RRVYEz&qQ0sIsrFixlR9pl@=bN_@3p0F=t9$T`kO2Hnb^h7)E6dN3Y&+2Lk22P7ASK*XJ<*+Wtw)lDhu#2C3nZ$*%#7{Y0hj?^7)U8ADHu(&}*&Uutxd2h*_8hOE&%F;})Dx9yacx29BqNs6w-I0xnpfdm$1_)$(7F4B!qXra7KCfz8hca+Zuclu<1uurcgV`<TiA%ct6kzIioefvIn0Dj!HHHik`rYP#*LKn&+ZC$~Y1mSQdSeAc}Co;{R<vpmy^|89FAFR~sQ>zHjHt7rsDc>CVvvZFl*yGY#_-!>Kg(U-ZBlw2TroNleC5bCz2BMPL)335TWmXVhJwm+PSDCLBF-7OwOmAD=@ee@^+>p5+@$E#@N$&tJpUDCxO#sbttxfpvyeLeB(LN$VZVe&70KUU}5P6?3vtkm`kK*~gQp02tFxhVLUIa<@D}+?hBfkt~-RRl}|4+3$m5FHx#-jp^%uyZti9`VhqM1We2CYrer#c;^VZ|`L7)d|8Se8pT88ZF|cP=Mg&3ojtm_p?#gGAW8TAtJ?oVP8vY})MJN)=UlVo%DiD}6{qyOx}sBc45zIrK<?u|XBP!lJin69-=MWnYo+QKld95D-$XcG#9Y;c+HQW+n%fYu!5=JlqCXF+-#(CV#xI0}lD(I5CKDRaY$reMhr>l7&%E-N>;G#|(q<C5~T;qYK6XCi<J{o`yV2u+w94pzBo<df^kPHbFBc51VH(NC9olG$fyvD$4vT3g9Zh!(mae-s}ivh^|`3{q@JIJgum%4fC=vP!(M05iVOwl9wx+6f-`{lU*I<!E1kxG%Ggh(JdGUzX$+R&yQ~Ga7l7>VyBior5+=FA<KXPEPj>eJc+<Q2DGPcH7GN>Z3eH$b$90h<<9e?5`k0Fr8)^cs9Igv`Uhh8jsOX%3Eb6p$5A`V)r=2MNhUbJMO7%G8_r%xh06WWkUQiALiR?X(**FG7ScN1oYTI)I}i6?f#+*;#?3(i6~i3+*iFXS7t;b=ERLsh1d1W{j}NQ?#gNrifnl@VKPY6qo)dWU8XGllm-Im?Z!}Iybq-@F8b>bick;t%xz8r@vZq9z9jz`NLKdn%lD9t$$Z@imKErWlR*lT=)d~WC`M23Htxz^n|H_66&xe!_ZQbmvkrcYhLw`kqS9zG~v{q`AK6`F}4N8${s!8YDH6(TtBYtv?{;fup{UVGW>eB4>x#b~Q-VFo-Yn&`Vqm%OIS3Ru+!b9p8_FUjYL(`6@)q@_igG8(udXcRPQn<WnrF!7H#^7!+%Q|2(mli4Z?9+nhpN5$ry);YHCCJB_MZJ|!8Nxw{lq-Jbdk1o!kYEFMltCn%2*QO4>pCtlq<qyhUHmM$Q&dN`8;?s!0ciJQcc7q@0he|y!wwB1m<_%3lq-%@nk_;p+jzt$Ffd~wRWna~qK=Be*p8?WuR*E$F~XUZvbuEtOE!~3h>WoA-8%>Hl|wia)isrgcln~2vxynlD(lMxHnb^PRPh#Lrlk&{;m8%B6HLS=JgagRidjMBjUf^QfiNv}<%)+E98M+elpXW{G}Aq?$d|RoYmpM{r5Lb@62@*Tmn4bI`MjOkg)Y|Q%2#tDEJ@Ti9(-2xsMcua1*Jtmr8T@lVYo%$z;UDWIJ9|J*6ZzP_*rLRd4+rS42{c>-P9XS<~|iOKMunts)!B}oPTdCp4eWH>AdmesE^y5*T=mP%nOc0{;aidA3c|&ncGJ=?f*5EL$&@{UwOE<7((trXlD}3-4<ozYXG%@?ds%1mCkT*l#NqO?Zr-U?C7TNuTQEIYBh5OO6WrP?*7zc*VAH`A_nzrjJ%fb_-S!>32O?#ySobEUThkIm2EkcEHBm_AObLH3N9p$<OzR=cw7&0x)1SKrpt;MCyuuyhP<9~eq@lMAM2S>XHmn$h=L<o%<Y7BniN|gM`4Iv-1{gBS{JG9#Tg%}VR%s3uEq4H19B>Mf*nF|%^yorx5m*?r~&T2)QsJi=pM%$-XHE;@IM!X`B{cPjyVu)MuIM_oR)dnpaMAQZk;3)`exp3_c@gz&DMn)NW;q1C@g@AJjj!->yQSp2W9^$kdYaj&Y>C9I0-#?AwjRNXEuEn<?!aQ%m88ZEzA@)Pi-Lz%2+XO5A2?f<-rf%YBXI@zaDH6kWxm$>1t6>Rh(gyXlp!0t)b<R#UX=0^~AypUtP`d;r3P)j_*n8iW2>fM3mppOtJf`Wof5o(5C6jTuop_0GvEF#k%DQ4P4O|6nGdijh=9i=9LMpp4`1c)fuJV4$OTI@$>-k6_Pv3vyalyj1U>vnA^`h6JAZ?aZ}c7Dffh~J>l|%h{Kx1hAuDjIDEA|Y3}<RW1h_e5!Vp>s^T)Y1?f+sb~4_jJr}}_RU$q94?-=goX-WMGhZfrx|zn(HK|r!m&}71S#PaZX!EHat|>Qud<lGugW&pp$$ozTC+eU0Igo_7snAJGQ6wzZOyt-mqMV+stou?uBpga35U!tVJd6G{(0|GWFawA|sm+OA6AJQRjlt<5@M#{i*YoEQjP+TcE0~lQ{MPABf+CgM)_>Kj{kQSbt-d1Dsz|k0Ascq)bM)8w=quR*{riKjVDdfyCS8yeoC!~3>V{1LulLs*w*X^bl;Z8~ZQ<mdNRyM}pOsf&43&EF2W)@(37xDvc%9?0+`UZ=6HFy9Kjak5T@@IGhhUx|sNFxcruZ+X`ngXI-#?YG>G>a8<~$NAK1xB3rHFdpZ+3WM^+WW1CLl+W%dCC}1}s9yo=wjR4QPfc%5EXCbF-{=jEb?>fI6Te1zdg_MB<rWqQ9^!6XY=$lCH&D{X7z80eZ$bCs03{BVc}{&wNn_^{XK4ue&>s6~`6|x%FR|yEmtVXq$fb!#uMnj_ZIVrY)D*nugd2QLlM$TG9zx3<s#o9F${d3X;)x{%oM1$ocWS0V0X^y->`YwLOh0y|Mi7`?wm^m9t_t8wSZz^b>YzOtJQb7(#K5Nk{19xLmE`H<1lFWU56B)*Ry=T69kO9QH=%?=xcD0Vs7+%Idns7tVOD;Y-$+Q0bQtYgB@Na+Vl&?{Fe~Zwe#?4SE%OuZC@ll3Urf9kM#jvhngJfz2`<(J5C0e2gD#R4OS-$Z=oGLN1^8KCqO;K!KVU36a~71Z?En7jc#PCI82psj`FSRnZlHAgh1BT0!V66{&ZOeljfGetIXx+{QcQF;5NeQO6{f{QM1lf1Dsc&Iaa-_|RyrUaZL5rw?E9=s9BvF5>W&f}o)XVKV5-{jB90zD_z8Jy=O64#LpBK%wBT8dl}C1t&3wxNKt@mj^UlcYS9p;5ZLYeTHK>C9r<K`st9L9WGh?69@E=A~;=u>KpGdtK#Yw5}~b}mlIySu`v2*u8if(SA=QK!kOss<VcH))tJ0<7D>;RBf7$@0km{wrzI95?o`F1m{p^Hy<jvu(0uV1pT-hj#U#=5RePHSD9i~tSq9fMIecKKoo4By1~fY|{pwnllOcTw>3YnHVC9PIKJp|z?y4=Z-h7>|ua$EJUZFj2YAm%|>SBaZbrdih!Bx81Pz-Rd7SY8Ij}K_wHMf4}SOrb%X}P4B_u{L;9j~onH)e;AnqSYZAR0w!vD;320OY=tXkM=^KLLEx%*OnD${T8~W>8|6{|Kd2*G@!4MD7k48j>_Ho5=thG(w`)qJ{&+QvTZ8p+_}?C{4VAU1hOm=8ZeE^71mf_&={f2qm0l77Miv+Z&c%e+x^wKl3=Cui9M;OIsF8rkVE(vt_l2VX?4{+!ne;<=e!?<2SPsu|;}#KLV&@S|L6j^vV6pGaV-*U2vW6nX%+$n~Z8uNE$CTm;2c<zgs9qeD*AU+F6tM_hviP)6+D``GNHw_yhZhD7{8RRdn-ijzqeP45{6dsxS5bqT;dt#fwR6y5y3;qEAh9g1!V70Y+xJNf<6=wDFP*4sQpi>!c&@B7W8~f{lH`{3NFpGW8HKfIj`92XhhYw{fSd0?!Zthi??bF5Oy1OJJ}0OL$nsHAHmSj5<3s|LRp!*LK2gH+@}Yn4wKwu9*#)OV+;#-qs^|SZONJ%?XK;y3fqJs7A4`H(nQBhlQJfKms7+1URF~uucQ5$fNXBs*4KcOCJI;LaakV3H{KXYP!ADkoYj&NkjMi<d`%HG&86tMMp?MA{~FS<R=F_&&DFZ1}%e0k={umx<ae`y<9OzQ()q(SwXz~v0SVRP0fmOudEOth~b&y=yB4~0S&#In`KLE{tV$XA}j^jYuXU(6KOI}V?q?Eq81g6dFRQZy`|Vo=A-fKE&R3Mc#F7D?!+#i>mZf|Y%sUt<v%!*i#R0@Vi~2&OP)*&$C~aQGzj0kAgymoVH)L5uDoDhU}Hc%uQ=wSW0^!X*yJUvg|bG7pN(juFYvTmWNiqu?VfYk#f-(X83KU1U8Njsu`s2z4S(q6x)_E2;J1~IQAa6kz{6+Y?A3)!K`)|M<a*L4=2i|pS})xJ3!wosB|b1<?}c3N1_n}qLd`bpFziaZP!BC@6(Fv>s}*R3+mG9K8q&pZi7P;{nn|uNI+sr1cZ;7>6swQ5OBkK$Ez4<wMG@oD`<IB)*L{&I_}%ge=DqK?3r}P)1Cq<cn`OO~trKJ~6%3}dn-<6uLQu)FUt3uQ7{8hGfXCYfRspznD)X>z^yp$AdbhR0v8pOx3TWbxk?7J!Y(1j;OM<R0-RyXEKhL72GIIfR@YJ{{LD+$<pJP>P)74(Yf6-DG*W;dpp~n4gdhmhe<IaNnzbuRZ9%SJktr<*_98+aLHFM;v2h75X>xzDa{y8gf#?Sz0g%B81EBHy|qAXG5vQds)0;0_2mVjkm<$I~ox4T?j;<4)zC&(`8tab@avm@2mPmJA&yKG{Ykp0319~>eg4(WL;E10YS$u<mqg7_mWv%yjvB?GggZePWFEv;4r+l`W(8}QB*&1A}PjT5Mb0FlxsHio~)Adq&pZE1@Phc0tUbeY{~*f9*>7L<xCwM3tz>6yyke#o8dW|)VRdy%q4_`FWgdIqb<CzidQaabb<^49}k-9S9sNhAh<1yYosC62-`qbyFzIk_o6Qwt0~Y{gStd!dEXMfP#4&IR%`$><&BWZ8cq#!DW+YDq5OOSJs#XhQv1;7-l!L@J~WX~pH5oi@1w8z(k>iXaKLwVx0aos(dx)a)2jYHqZ(TA=b0>#?>uIf#h7vxPm)2EkN2a<ip&0aUgHgOL<kT6w9Ed@<8rMCdvOIuXUkH>04CtM+o!PXbTf>4rk!@Y}3+7jc(2H22X(0r6s3qT6;gyb8aaUsIElE>eP1)peJ{2Z>Y`jtl~vLnm!)7eFrcme88i$#Ut+r?*3;|M@7*hE_X<enO(seBozTp(RJXK`$;b41U-~jb!LGp^!qWnF-A7Yi#fG+}j3~V4(Roa=a^z#+t;O9E^ahjY=drt;q@C7D<Vza|(l|m6S40H2dhL<G(WYi~UF<7ndM5Y22|@u8Rw}xV{NM@Yz8-PitLFqr;ieIE1;He;|4Qs3X$-jKH&%7;!}t;mIljlCadRdm{=*%7xQ}RA&9Sl@whR@E{l>UPtq;7Ar`Bjm`5wd+K5ouqdd!9qUEx@K_~J8Z+<oBs7bWq6D$ONsxJKz}-=Ro9?q63aXm;NqaR?@;q<tGlk4g=twXCb=d|r6Sz0gDNQF{h0S09mFU!N-@`+r1?PdQ5LkGBnJ9!3tSP*ZR1yB}(W8F7hUewT05yj$PmVQol`d)jyf#OB(dMuiiL_vkOtvErB;-UIE-ERuDIrSNZA?O3&{HSMB7pG^q#ncmdJ`WX|FQz8gHq`nr}L5xQC<T4QZQc<_Fd<tZk@jf#^$*nxXYyX=pI-h<Bjyt$ARh}-Zx&zq4YwSPQ2Lz-L=%S+}R>zH!}r!Gm2glK(0DnvQcC}nGHV&0EPr?b6vtK^wM2K0ye7zoUs-kc0J9eh}SYO=0V3S@t<b8xm>t?-o^AIqE~p$YUdZO>%mc^98zA#H81th$7=Bn^IgjkKs{{-h!kH(*X3*a_Rn@qOJ<$@qA^wkB{MKgcck1iT?thJ-66_s-2<-DJ^I^y*2e3U6yt&dgghTWK%XYt^x+Kwm-W4+=8}noZzoFtrFUL7IWTk_ioeLxR{oxX)6wQP&N~UY&DzZBNN4F@guJ2f*$hG=W$g9STeK}Xu~mAQXaAIcZ#=4Nh+~jP_};5Da6oW)nrXATxhuhyOFvj2R%AHr<|+LAQ3HV0*`(mDP$#R49ab<qU)=3Ghk#C2SxRA|*d&l1!oosw7|H=wEfihnO}c{NK-L0D&<ZfUp3eOc&&PHH?%C0+)k7>mEr%c74JpEPrZ8(XL&ANzLgZUSd~9YW_m=k`AHHBOOB3OjdD`*8a>>Po$^8JaG0F9)DK#GqS$<q$GSJW(qo<*LwO|>>Hg(`H0o+Re^CgFhf%sEQs8l937t4^j^5U#UB3nf(ypKXg+OjgvTjLkl58HgyspK^^aS02I$>`3PGr~!ql{qZKXt32k*nHZC2t-jNW&olnkMMXunf669>pP%<<S$B_NWOKQq&jkvcx59{00gkWZf+v8rl}c!u);pO%6#DCe@s<i+z=s_Ix|^gpc+$}s*WYMjwBYNC%dd>>|^;68QEU?Q>+G}4}#MdI$Q>Yx&``hVg0$ApqH9+dJyp4*u4YlEbqHvh$ml)rNl$CqtWYsAf2oI5-Ko5LK`?<_OJXf6X^#;TcAH7b6E0zcn!CqJOrH&a`{PPatyQ#{OhS5SCg@7sg>?x70&n;WpLfnzp3XrVMO2%tb}9BshP}JxtC-5qi!n`)61FZxjkcHV*~t?Bb3_K>!&ZwQCIkCCv_*hxUsymf9A4{$Hb<2!P}20c&WHctO$3P6}7|<M0h(-$OVXgqSPY?Th9t^=SE`e(6nJQv(Pbutn7g;;{TSvy?w)TplPC5gRI&PMvhsRb0kR|>{2o(n12<o%_$Squ-YSo*U;3eE$o$xO?GrhA=}w1UC(A@bWcO-^XsM|EY}-I{<fArjkUM6Qlk6DLng_0e-1G2N@TtGIHarQ(po)pm%w^1J+x^4-YLis;ACN4m%tnq-E6l$;x>8oj3W6U!F+J$MbJ2e!-s-#`=%|0{JP>id2m%F55TLSM2HV;r04@g=<$)DM<<CWjw1W9>;YJIS*9T>^-j>HV?ra0lAa0R?BH%v2(85wM+EZ6KPl?&{s>qOcx5brdp3Z`_d$yDt|^FF;F{+7ZgWe#O>Pj8fWf~RfV=>|j;?JJZ3~_|w0ncxJ43oU$oXG+aYKa3gCA^Af|kdQOfZFe3Nm!E-2RE3Ku@=Acx;`4NVSnN-n8XemI{{hO{NV)bz{g}^@dRm_H7kJRQKXGAfd`X5`5`zmsdUFTV0#W)%jIIf$JyoG?LNW1?zh${*WQzKBTV9xKP9YN>ye%wmeJYIS7$L39Y$+Da#xPcmmf6F6o`{VEz-u_5zlnDW@yxjp@U?{XxH!n6^sOn<FN07@TeRcR+*ILLp|M<a;>}wyjIc@WZRF2wiJ#fWokjC_DLfjtsP<cXsTXVPZwukc-stQJp^5w)uGZ8hji9$_JSp9Z*Y>LJl*Hqt!HMz@&pvg|%fx%1Y$ecj#tjW)0r~&;iH+WIK~q$e=-T8OinvU=LTN550k_MOH+JW{@En8Otq=9yv`rqo+d?j=?3iAclD%I1pGWiHgXmvBZol>TMF_T$UrYE6?Z+llM-L2#Qb%3ubfSP?2^Y)%*0rgm6NQP?2iAH=H;_$1a8=OM8gc$%qVVIs+Csy9i;dE|Jc~4YUWtXsQ`*Ld3@55E~@aeK|>>09xxX<-OLM$_+7rG8MZZAsrS**GH#lUV-4>;F)vAp>2aI!e)X8jW|F8A`y`w6*>@^!#|z+s)UjZL^*__;|VjNmX_N|%O_;`i1|&!B8Y+pL5&q>x*}R5_aDkLiGmBBN+XTY=u|j-AV44h8ieOr=ss*nSf0?H_|E<kH+u*kv16zdB9!i!kQp8c69NDbNPNKqEWynH8o^n-Zjg>TuQfzouwoG`ZRM+T?pF|p7y%_@El`54=kbwBn6O=GqJB5yXmBP8!f+=-BRe7c*q1)m@l;1he+wbUH18K06Gw80pePs)szTyNqkWKv1t<UkV%fEU4q;I>OYS(-an=~imd7U_6}AqZhohhlCZH^~00CTm$nSRw&E!D+d<pYdVPVSTSI#E*=N=-ibhIjjW{VjuR6!sRdLRT7S415!uHFRG$+i^k=@*lT%;XhTO%u_D>@t8jVJOOZC^MWx+PxLqL7|6F&X4fBh^pqVB!skdFlOx}h>OI?MI=7OLWNxLcuHm@J^mM7huxGFiz1k9<s!5|LUxG@&4#hW_&OoP2B|oU`<z%r<M{aZ5n>W53+K$39$#S^jX-C`5eb^*ayc(!E;irRy<B9f*d&4k2g5Nxte&aRgJ2zgDhoCL4>_`2)xr~%_%{=D7z6)t9a)4&HbO`zm{E_<LEa{QRH5&<4hw?<@x@zRS_D@ObqFoT?-7DV$}{U`KKo#ipijy%#SM$tpumuw5Ysfcz!aMxPT)PlZ4$hMg?K^40fSZCAF8?8MBUJHU#}rc++nx<&4bWTF&~NOFa9$_tRh~R6QXh{aGkK20cm<^VL~{Qut=Pa9p-c=Ux_w)X=56b!zeNlD-c6gA!AiIGf`TND2P-y$TPtm!eu4U!Du)*u@jvYSxo=OJj$@|mBB-So)F`HAf^yAs{QWa8d`Q=>x^+YS85lr+_BKe$!yAMianx3dVMQ0EGL42BD|-A0%ANi`?83q9!<~1DdJ>p00F|Ij{8jU6Ds5~(pMQm{Eg0}oT&X6Ur+({urgtVIFs+Gkn+}k4IdNzhe?A(jA8ChMiieGS<hVhwPdP?%qLhT!h+HyCea-pcJMly5EH@>2Q~St;D{tQVs=QFX(Y)rnra9kVKNH?6*M#*D@Z+Vh+B6T?VK?C*L(9%LCqO6-y`PKbV3^x6XA|U=3|lm(rY`qCNM6dm}zm(GzPrf<@tbUiM&=hf7hvk3~cd>B$1h_w|h*T7LO3!gv?YM!GdgZXzn*Fl1fx&iqz;eHrcF6g%hmtmU5{NQJ!RoJ%8}-{!nqgC&kPhm0>6}v`Y{(3-B@}L^5R;yF6z0Av{KkJeklUYHUY%+~aBI9kd||zHEk617!pcT7j4{ma`X;a@wyQe>VL!tXy8mP#z;oW;`1rhYzG<$^d6S17pg)F+q7I?aDm4Y`z<culC%S(`z{DdZWaGgdzlGh)BcSXRtXFQ?p<>t%PVzf(%iA+dH&p>aLE7u<ZXpDbHp8fJeITdMP34OiBzQ-4Hi;!Z}eX>^M$uz=JqrLevN?<%Q4>5w&Tc>!2iAA%n#f>Vo%Ql0+eaLVuL(yOW&Bo}f7D-uUWJ_|wJ<6*HTMav=#K?zQA%7=l(a10hhn;V^P!{`Zj-V+O(c`ebDkq~;|LnRqOVU-JkPMgCL_l*ou>f}Kqzg3RY=TA_^vR^9~}`$Im6XZ;^@q!j62+2a~D0-4#iF+^o>deyheaOiP(?8mU0@czT5uV30;R0Tf574{3%6a;Lqb$W$Iy<ECq>X;x3YB{D{y=N{G(g#K;WE$Gx$DCgYlSS~T4#$$=pa}X`VBa@T!c7S8N;x9&#$19ZLX>77gdB=Rwi(j={QP#|tLlBk7Mzw^_)HbzDkRpBZ6p*s#d0pnPY8#k<k8TBFwB${fyg)^f0Q{;!tknGETl}BL@NxBI2<&KRK^BzxUPlkAc{~^EZ#1x*O>RLaRj#PSe<lcG_?OiMMYw!)u}#6W}#MvJ^sklZ!0m=HWu9$P0})ABBD1^We=XEp?KAk@E~aLBuK=5kC>9N4jzfGqnTJd^qrDnOfW;4%o%*ToQ&PBABe&UO=TeV4#6-D6N<_UjWxk63`Ku)I7eN`MZQHuc&;)miqRtdVHQkAmhWVQLJLbS8_G<zN@Jah1o;#+?@(!QIFx`0L1dC=;g6t0rm@R2?~p`ii<nu6T__R#(3xJU<_nE{s6;JoY|IG?v$O#K6a|XG$TU$TEdt0q6ah#SADf4bgJM`z2ol6#iea#bWgGwq0AK(BfU%(-$CtCfnm!8(P{*MrqXa-KbI5zQpyd*dA-_(@nGVC(4FBAdv^<JA-05;N#1Jp6>P;`0wjt4o1hvM$6F{YGM=MTFjG0j|`2^Y)cA4m4<5X^XnSWOt`11A>g~OD1c(Y@+YicX1V_QZ7{hDnBWE>?u?OXnaX#Gl7$Q)B=PS1C2^dm<PM=hvW!AKJ#%nNzu?LF)W07H#k-@#0<z3x*v@*BB7;%@nU1|(_vcmAOs*E7)fhEO7>{M1iqSb#HCD>Gg-6WY~>kBA*>I9tdLg+6LkBM9&4$IhH5lqgI{WN#>ZE0czK&@ZcipE`<ZDe@1WKoq7ZM-(>2<^^+z-K+)ygT)31hH^NziT+C}kkSu(-!-99fV{mRl62*_nX4fc8kSK*R&BCv1dEip{p^=`84)-cEsW_9LpAVe2c_laTI&mSbpI$0%r0OU{E32C{Ad6`GN^h>VbS{cOJd|_Jbh*q$3D_A=m$OgO#N-|hJgS$BMwR+CQAr$hmW9Mu=znUKIr$MQpRt>c&FutQhl%t6wbD<iImU29Y}K%;@1jyARc@g3Lgo6ThREA=S6UbDZYU|b?l;(y8*yUEdUu$?)j`HPgkekBvcHI4X7j^zyRtc<wpzT(^bd9%9zJXRU5oo+Z^PG3sYPc1BCEpGD!c~(j@jw4_TMtNf~9nMun>2MK>hT&~v98k_O6sT`Z~wK5?e-;|W?pnffO6zx=$S5`dYmS|xrUc~^k`FME`J3mZ6=!dy=#!T+US$|XrC_ed8$W-eJmNT-<FnDlj!il^I<`4Aup4K#+%IPoe3P-RF(n%n48LdFUQc{ng&X3}C>)1&g>TZvw_%G=&6Q1O1i-qs^!H%wuHH0pdp9vnfYV)2x_zB$$&X6r2gZ^6K|FhYp4JX^li15;jY_Hm*YAm$w+1=h+6tcutF{7B>Zo|YJFI5<%tYy(w&F#&}E1{cMk-}cuYIynKpZ!!o^qvH45FH#Ki{hTryP@#VFz5wYz2%vEP<`B^NtbkE;hkwy8fJff`VnqZwAk{y0gd2WOTpRM2D5l#|%@ORuIi?1)T~`RVpA^P!y7oLq2^c9|4VUE9CPhoy?w9q{Pzsw)d}J6Bv}Up{`|VFHV(d4~5r>$4T;uhNlb}9a2%8{FEGskhsiG)?u=LgmswDzax&1P`1K~}a3iUoto}=+&!Ms&Q8iv_;2nf_mAOfyPJfDJ;sYnw~t1*IINnX}=tfCN2Y{YDE^iaC(C<t*1G9aLq4Vq-#aG&rKw3ECa*VM_NB%;0y7R(sC7~<a${B#Z!74{t*C!1^KuQI-G`82f@o?4wBIAsd?FS#Bf)BsW79)-Jc%uZk#4$8gpjuzIik4B$!Qaf5PIxEr^-XR?Cv=w^jxF)-!$fWf`Gu$$p<TG2q?JXj=>N{k#`K^x82Pg#Pg;jP2+Gm<wK*j>i(q8#;n+5u(iy$aN?Ic&MhN4$_D&Tz-f<yyI<;g$*70$d30is`siyjb_fN&BIM1g!vD9s2#$ZnU8t@hN^nWh&s+?rOe_ViJ_x#P9@D&+1*FgGx|9nXuIY<hS>y7)fnG=^iKd0nvkzGi*iRWIroOr%!yk?4oGKP(uqnz)isk6}BQN2xd4oCPi3NsNdaTui)fe;X#wrLgy5NDJd4d&|?o2fc@yuCE^3AH1O!fQ*1nv_`73vG3$4h`Ko`s-Cl+RgF{H#b^pZ*C11X)$R7t7`2Qh>Zv-0JfP210YMmXQp6d#_wVpg<x5;96$zsOlWE)vQkjfH<#<GIJ0u;6AGt!~eN#4v--{3Xu9i*4?lIX*;;HH3Z=ZEiM8@MQThRy?^Xe)4&M1b#z<?Astt9KY7^SKC<B^z?0hsZoJ`6^M;p>MDpLlPEF~~*Uc$~(4%V=h9Iy!Ks8-K;WXZ+7gH_Ut4#fwL%OP(iQv?EF>y88o>W*w#KuECY6+a9xAq|TNOs+l52=M|_x1k64H(P3v_MyIcq!8S$OKMPorZVJqvqN=;TNC-X8Xr2T?&{jwM(*@9CCt+0P?013GC_42k`Z>;+(Qg!yofPOBKmoUTjC|4?CqXb;&EXwCgM4<z%EN{(4#NiIp?RFU$M#XlMG|bodL4sW!iZc;JHdE|T;<xXD+&?=2yoegf$d(P_Ek_KTX)IbcfHc&nqusE^G5GSj%fW2K5!;AD?wN4QH{~9XLu)<jA@rl#jKF(OaWYAwvF@%*ZKp<<QGrMDLR1T+|AnAqWQAYL7dmPFg(zjPT%Kj1=Z0W{Z!rRXzwDbk8cfLOk;7Wh6T1WwbB0$9oUV!p^Qj>)INYniUZ)BxiXSITHFl8P>;;ZLVziTdQb)n=RH<X18Y`xew~jQDeP(S{!{!#4m)+SIil@>oPY*V4Di}5m8UHn^S7Mqyu|lr6ztB09}f*Nyf&s5%n>OcTtykc^y=|ysr9Gf)kxG|N`T<Po-lBa%2qlB|FIv?_jpc0Q7=NDx_^G55)z-RR&e1G;3OBqN?30Stzw|HYiviii08}lJvHJ6=8#sgGwcsa6O#!%o9Rkkl&uhJOIQY}8mtxW0u7JbQ34=+$g2`h4h=?CV{xS6W`d|p2)@!@j9)`|sM>jQ920duY$1o{;F|TF=pJ-=FmDmd{xwVQ-D<v{U%(VhtNu6v%e={!$Ry&OM_y>QwKPoaTbW$@k^zB42k?gp#_^(OB{_J7xV<Fm-23^twdYhw&z{j#?+rU#Kz~0VJ4jZWb`sM^0`CdDYWlw%St`BpzZ9nO;@TZ(owOvr^$oMsV_%s8iWgb8ozxOky*emc80jTLPhy^=ml~#1h*9(}&d?I)gIm|XD+=>tQ(%c|koMAB8kX?mjvHXXliWR(21nA*Oy|$mODf_Qh1LofQy7#0+9Z|o85gev*DNLZwL+y~Q#J#Ky=h+rSg`6yA4Wd*aW+-R(d*<ZFW7tK+t9H|)jj)JW7G?iTnG|0?_sP_*4^&saka<X;%3C|8_cd@&w#Jz49;VL<ZgXPzj0h$7Z6^lkO>B>t?-5Z`tq-akMJYTUe;d!dpy=bkTrSO?$FZ^>6&j|tv0X%vRlKr2jvrlA>ss)7`w89fRTKCCSL~mA&u;Mnqy_cAYMNK_U%x8#ua)#-B26Y7vr2Ou)MY^(9O>k0LfZhDo+;)Q~+8(qi(h3g9CRT>824xo7GhicGvq)f7hkX*a_%O?QXC@D%r5(acWLpR&QK}cLO!CeI4j*f#a|D$yZ62CPh?b!0$eRVtxk3_~Zgr&a{0g6c8F8pIe?uUn&KnNGYM!?!*q(v|6}i->fbq;)c<x&+cC^eX<&?n47K=^U&%7Fm+Sc?glWi%PD~blA|6Hb%Do_^4C<Y)k^|sG|e*m%ZoRm73`SL8sJ(lPD;hN$_vlpg%l>sUmP2wx}(N&-{Bd@6}!6yzPn<<Ef*zzMyso7@#+#eu$Fv6!D**cXu1Mk{cT!hEg9|l*I;h*)GmSkU+wBF@1#iq1rfOxON!g8`oBm}%@F||qg%`sf;|~1Q*uhMRE0)U2eBG~SX+3Da1%OasnQd8P_GPe#QdIraYs2rkkUx2g?*@IDQ*d-KoYhG7dhhsN07)wrx-he`O4B&v8Y1<ZS`{J+uqQ4qznV~%JA>Lvb$csDUtp+OVW44?=_G~E;_{C+(^F?w*7w<&@jaB!wYmVv7CI+7^vNM(h&_qx~R^%5$e2jeE*t$o>IEeE5O~dc6oe5Oz!_2H-60^cAJA#6x(&d1C2ABlSf6rXvoz&Ea@+Se9t~2sji8l*@cEF``&&FrneP4s9L%_+fcz~-@h`8>XH;4g#3mWv65f)o*4)CYsX>ObIHuPBuha?vo}fVG;$fIMF|W?w2kH=!J-t_!8zc9?oc(u{;$KedxX!?R4}eExmVLL$On0WC0ol&<^0}YOdJuyJjwvNy_YtPu`j(H4pah*cPf<z32U499r&WZTL4T*YLGJ?B9`F%V{>X+Sc(Z%^`C@pDpb9AHOLJ@-<w2d;`l<24&%Tfi+TwXP{`PrqFb7XcCRJkqST35Kbam|AZR~=D72Q$ItnZitK42BB>brKmHnl($4{8zj@JF{8(u$*xt?r(U2Rfp2L>2pv##y(J20FzNu%qF3bok3!^~%-Q#Lr57@v}BCnYIDTW(he=Lykr>EDjgC3$V6n}5U|SJ99me}n->DOE)&nv9+#x1L5eXmwK)_33J6!4wTqz;L_cx`Qg>5)lKRWA2F*7TQCrMa06%>Zc-zDoTZJAGG)H2T2*VJ&2+{F9uJ2Q7TcjSt!>yuFCHzh&nlrs}n0Ul~I-Z=-ESU$4Cu3X~maWK)B+vz>p}0qLeepZYdgIytY3GBS+<k@@n#E`4$Dy2#>%qXg!Rc((||vjr8NvQSLtP&uJ7pI#V=NfX?>#ZU0=J$ZlV*`&-NasJ@QOAh->X-dRYibzoq0VwO_Jom_Sk7>ZNzqadjk$}7kU0J-*gSf|CqF1IN0R4E2O9KZpP-@#T<&)$7Qg}kUg-p9Ddmn}GwDEjG_IgTFSKx6HI_|Rv*^iC8o)|?V@lfouIqkxAFE?HeSpHAhdoRs<=T*14aJqKxt1qECE<W~BL&0rMmS!zd|*XUB?VHWKLijR194)CGCmS*C5iGt6U8FW|jILZQzr)$&+8lYu&D$%i^!7-x=+xu$7S9#Sl1{(eS;WL0<z><_-<v8zE`$t(Ez#5V2i#RB~)Omhg&<qk|_@rH}rJEuNSVuw?E-@ZKKPfU17PeB{=0{MK+Aof_yvM}!F(WG0pgh0^5p3+E;I+pnEduCr7G-}$h_<&nUZFr1@mbn?jsQ0oS<N7`<YZ{`p-gPk?+`BkQe}oKEA7u$M#xr1+P`yM`{C`g<B}&0Hkr1EZ;D{*5lAp62cIvV#n%BO)ZeZ6zyg7D#o)BpR>9^8B`<)ft|;35m?IRZlmt2_R0Z>AN0U7SOalMq&a*=tU|J$cnY_fR06y}WIp??)b#hg+GktqFk10}tsWS$)`prGxHG6^5(36Yg&Ttw8MmfGf@09SWd&C2(3(wXErve!jNGL0<xuuFA&3f<g9MDtZdWiD+6;X&q`wvT=XoqQuKA{0fNI_`0u!Ej6hZm=I*qO$WU=E6<>4Es$hYEZQ`0B~Zv{}oCDY|hi&TMASB&(8LI62+d6(P~_6p)dblKd?k-4RNh8*u}5iLj5T9~E}n*A7)bm_edxG?ls8qk1jX2;NQ;fJUAzO4WVi*Jf?D!W|+5J)u8RUqx+rJp(W|q<d&{Ulds3g<SEs-?unY6Yp&d?I`YtgF$t(Pv$^i7z+_ml%GoQj~~T8eA(wKIXyr4`O^CfPBBO}$pfPmt^kbov;Vs-N`gUok^KOX*ZU*z<$RClYQ+C<lHm-zgWt=z>>ew`nW0QsMi9?(6qEl)Sp&`%A%7rGZiFiXB$2$`cEvs!9KL`k<PRv27?2J}q~0h4;3{vxLzWUSa|ziC^ieWx54scpXbMt~LN3z9)dM2zz1bygeXXOn2S85#%sN*AFPBHel;$F&{ZPptC`G#kX+7OcWh+Ts*@#q^KZDE~08=i6tR09+u$BDOGY3K-_-9AyJz&B*MbS}*S0V+u6o&reVD5`awxtR21*&<^P7@kqjm1Xr)pqAgvbMi_B-6Gg0!AL&8FP3D#&{Z>7M$VTTLoM5$s=?cCM@<!W@?{+PZC&M?hXHG0v=ev$iT@VrZ`Vtr3C~sZK^~@;otw01&a#MAqcpOBzhzZ3jFa;umbBlN+y4MP*D6)v0310`spWDW<ri{D3imlV~II^<-dKvI77-caxA*XjcBfPJ}H^M9*ktXk*~v{yg=qRzy7fRCpkdJ6kh3Qaf)@b#ClqCgwy)NEo8_;OczoZS&6)XM;Q!Sp_C-N2nMiyKmwv}ufs`aAB02u>HZmx(^$tmPw>^f8{c}fy1s>kFqJBb8B6V-66jpTT=xm}fD|v=Y1{p4Y%C%P7^kSO*Dab3+<fr7r+UT_@Zd&NIaDhX&5kVR-=lwhwVJZg^*%+a?g4B$ud%H<`WjG>=t{T1oY{2ZNLpSUa-TL8CiYAtK7np`hmZaw4irw&9%<r{G2VzdTMa!Y@w#{9&g6l5qgQh>+T-;&f-aTHq{opnCzb&2v%NOf4{gLm;4z`w><N050Jiq<YYTBVro!|tTjP$!_;$$Z0;2(k7Rb7)NnT%009?$08sMvxC|-04ZnA9?jS0g2jXhd~#<40VlFk32)zfv}C?fc?kC~c~$W_UpwOaf_{}as(x*ps54eL+}rfa8n=1+p5E9V{b$aZECfZP90Vm!vvN|$(bjDH>8##B=;AhehOB(VUKf5yEe5N=)=C)Oz^$$Pt#k$LbJBU$yyT56Ubb$%$z%DGEoDnezCFv<|}dNMI6%O8v8G4X}Q1hCl|(>7{Isr}cXbF{>9U~@(}pG`7%<(O!HydOKc?0u5VgF_YB_gUwjZwl4AuQbaszB&C9-d_Bq>FM+YpR1ADT}`r5?4%@d-~utdIXDIE{3zd@4vPpJHEL3pgz?d4c#mOZGytg~KGBs7)XvtHfkmR-;*t)Oi<O8gA-&oYPGGp>SsUhW3y#bBgVa4?XCSrO{?x`HYFfU|>%_gxG1~t&r?5{fSfGkb&^cDApgl*7vS;xcny?Uv4dM?KSt8s9J`7W9W1+9C`(f*m@FU4v!L9^3x<=uVi|21D7VY^Mc9OjTHX|M;v5U$jcWZO1pURF<>O&r30?O1;c@JJrl>RyRNSXa&on|3U6W7T@`bNK~js*8%0eT?tvXu`!H8RN4L*_(v@y4837IV$1&{;5!?=hLT{i;Z&FV`3I2|fE~R~Y_p4?JsS11^Qf+GkGOlZ>w7h2+65vL<wIeY#Du_p|qQ1NjD)n#vzfXIaQar(8*U*jCP!U!Tg=y*ixTQ`{o1ClPCfi`ef7uzYQVzm4G-BQD&}?m}ri=9t+ej=rvJtt?8f$5MVUqNLskWF*x*{7Vww?T&k%kmoQ9>%Uf*4Tj2^Cd$|D*I>b33)Fl_0Uwyi5cp*WbAOvCdi;l5OWa@~vVP{`em)v_=1l=Jkko#tdg@)@GMHvpOMpu^&~|wuSWh1C1-uX$FS2R*eL<nxT}8KhiME5*to*_@Ko-aw+d?qNL+Q+fuwAUONVY9l-np>LxI{@m=9g>QOcP;>Hk{uvu$8UNBFBW4aUb+e#A~7+=fLDaH`WtOQ#s#O?ISpM-9KL=*{3@5{_1-~f!BJ%Hbicn@zmsEJveeQL!L15-`7BcgjCwLkSdD{BPSyWXMZnmRUFRV;|05>Ft~)@9F~346GnL1Au)Rl@@JVNS?F)Yi$yb1ctj{?4%Dy2&zo)qV0lFl{{zNy&b{=~%xH|)h^{mfa%G;LiDO>c;UWoQHb)otLsQRxDBxH(RX_b_x_amnPkUOW%WIqIb4qv43}viHi~&6K2<2sT{p|0xxazb78wh@=G>4%TWTmvjDj?en>w`@ItJLFW{&6rBzk-J;T}~N^p2D)bqyAO3AvVq_^$N&9leloT2BMcZgt6EzKV<hwf$x#6T5n4~(F}#UIs$F5Vae%%MOiUXrvIDOdQh&R;HGwb{&H8m<+{jTx)5NRi&UN#PGyOF$P}l+PYRv!W^Vmg-hO?4NgV%r0~_$v5wH-B0<?fzzQBHVR2CP64$_9x5HS1yvOqE)hqnJ5Q}3~35-C^P@#-`a!EZ}k+`F;w(khB>J*F5D?MRXcTd+gBR>ff)mNr6JJjK3W_QtnWMdLo|9+j=IC%17T5@U>;an^sif+m3%N2p)rC#(y)MDiIQC=x`{S{CBciNae4<th&Bn*hkfw)RhsTaM(R3daAFA@JKSZ5X1><?`Imul8_{W-B@=giN|Vt)huW`{pXL*~1XB2*p(}&8;Z`qR3D)>H!G3XBddSx>gZC)1x@RtD_UGSl;LalCoPGSA*P~;=_nu5EHgu8%CR(4z0cA3M;Eu>8fvyQEtk@bqb8%F)%89v8?m|kBDPzFYY(!FePPjst7%4+jJyAC1yJC<0h7l3ZpTdnHeXRy+H9~u*tTsl>$PNpTwcX(Jm3!>0mwaYV9W|hKVLmQUtOD8jx6wLGS~8H!`sWQl&x&)hB^S8mFeqcZmbQ_FPJYC{0<|IzONR1>A&_@ZSkZSeM@2-P<>b&ugE3%}ZY5;aP>S;Ghk&D^!VpDY)>q+up8j3V~JVfc-4)2&i&lm6wR6N3x(Fth}7w0Bj^d)c5@|njEpx6D@Q#5gk$Zss7(*)6mX-_(#XH_&X*3j)w@UYheH_a{W;YKFjS6un50siRv*so`mm!c1-fHGFm9cm1EjuzGW(Z!yTA(TH;>^V-c6BT@-GlsI9fL@(S`J-2CA0fel7oHc4~S8t!qATMgg#@cTg&>8mAOY$F?eLBcEI{{4PY!+nAD;nB)z!m#7BxZK!q=Tq$#Z?hL5wlzF!)OWM};pW~KWiFFclA>H6i08nPA6<DHWxQb2Cfr$qlsLx=itwp^ywj{TEZpAN|0|nDx&VQNU#-{xQ-m^hv<{gyY>Tv<UJ#fZg6kvl5il)=m_5y*6A7N%m>Ee~;4e1_kx=JK=@+t$$55DM<>ik6j5un@Bo!4{m5NsL;mX(E?6I9dDMWXuQw0Yq9k44a`QHQI_6UZx?0>RNYnK(WY?%a&xHPlS=Fx^Ac%3OQb!Ca#Ax%F``Y=Z;AL-AGn^+PB&jO#57<4IHitvBpl-YHwls%I+<1YCU^Spi$A&n28U2GELT5IaOH5|zMU4z+-s^fHy-q3`3g##{rplw2L8~RjVfT()OM6cdd4M6#$pi7{%y;e)-?)v0~696QHc^hgCG{Gt~W-4>1CBm&~P2Gly&Y9lul0d}_g0s`7Xm3c22w$=9gs9QB%mp6_JHP9-Z3~l)Iby<hSjlM%-uy=3y0#bKH{xj95+l7j?y}eR_>3KKiFQm~U^8~J-&3uyL;KAED7+jsy$u+OlFn%UDB)*Cx50Gc8Jp?E@Q#DFUi91Ae)VdjeoAUt6BWw3H7KTT-O}B7BS#xzQCwM3CC6Di5ZRx^#C$t1nX~NYy*-m)oxyXOt`$2@(_i{wjr>;ZoLv0tX3p{{Kpd2k>0Tk)QtS?olJJXUCTu`HU}7c0orsCYjs`=#W<rTrzMa8nv<E`lcI}6xxH`?`*g+B9z~-aYNQIw2n_b(Rv8B5ZA%V6?si&<Zu_{G&{Gf;+)sxc&58DEyF#y(NR2@)N(gDE4{anHthleIkRvhG(DJ3b(CcQ#ejp#K)07U>p0Awsp>8fW|)3VNFb~UH-PJeAJ&tG-2+<l`K8@DX$8yB%=bd%Cby)C=jRaJlgrT)5Wy;PkyM(k8wVb624vpQ-`W<Bea{$!!y&G?@O>qxHps+&(bo6(dPUW;!1_~z!mw3<|=Ev>Rmk;=4qDVxnUEaeLMpYK{)<$5Wm;mLIpjk%PG!)1!8W5sg*9f>xl&i0#9UCb|&o-Ehj>~foUHT`;|A8p?YUDA(iX1f;urpd+1m+~U{?1;+dR3l36a>XjntM8OI2Mz=Sg-Ajq5`oY`hlRkv6aYW~FdPB%5;!C-dl_pXhK7R&zy^e3LLy?ppa-!+aT6x-2t!m@+{3{PvPc|tq0yw==5cWWNgfg$R-fzcA^Tk2n5g95jCw{dUCDMznHYi^tg`zk>o5mmN(A8`5`s`jDaV|$;sI-ayy)iQ1-Z*lw57GQx7NKCS2C2sRy}SLSmEo3sfOoPp(5zSN$pvwYqPsmKX$480rLIVYz*~%jt^deu+mNBQf#C>qV$S;S&t##)zoO0HG!MO<F>bkdA){LasbDfmgkrLp|su#N>|r4Mfd+yS-!foz9u8bK`=Joa6ORCc;ff3rWA*F8X-SYczswny_*O{z|ev$P9Gg}RHE23poI#3FFg5U!gG{l>ME4ctUXd}Z4Os7791P%Q8RX!1UM9LYWHB!YLh3pYUXp0GxQ;>E;O3w5?i0q(yw)v8J!tvJW^&RJ<eLt+|GGS)FOqJk2!o0*<k`<Rrut18a|FJ&#2x&&fvhx2^g4J!UZ3$|9?RGm%WOho--0np5>!~iq-yJiw#L!uuHEU3_>?3t-Q2qyJdIhooS8_G=z?!dY#VT8*ZVfPrAtC^y*!Yw3326Jwk!j&ooE1K2od9iz7%lhh*<zl3T+3^!@=F;U%zFfAr|>iQvjvKrpb0Yc!RgoG9#uBV`n1067@0GCT;r%87Mqh5Po@0-(gRmX#3y$5_el9S-gG4!|@$%xC)%S1wSshmZS)&juMAnOI#!QCaFMiRwhlt#1?q1YPOsBz)jlPGJK2A$VZ)1sZr@6AwyQ=@NE5GI1)rTGd?L<rQv64z%_X_m*k&c+sr4<VSM2BKVu25!)XUM@i;gZReJAP3*~s7u<K5Ls`XYZRX5%#&Qlt$hvk}8e`2M?(<#0kyZAk!Qy=#eEL)vdP|ad*u<L%-LElIK;(75J<U<gqwwxWPy9X2yv%TunNjoQJ!EpF`ZH7<$pBnRh7tq8uemr#ztUuL&m`Fxe~e}KH<DU}x9xpoIofBAs4XxrckL_&Ge=ZzB387kRe2(O`;Zj{_W`0|E$f@XAY42V53q~?p;uGZ5|s0~*m%t3#FXWfrOQWB6L1R}X*VHBht9+-@V1$QP$%Sq6QR$oS!su;N++0tvnmJ4`nH+|@Z*X%?CKTId(DgE3r5o3!|E+u_6r(}2aBSQs5|1l!nbbR;!r&Rr=gF3$s)aIW})z|WDC!EBZ%AFk%v*1L4NS)hd>xflB?#ungVglEZw>W%al?KpV0PD!RY(T$?>_b1Y0FXZAz)w&Cae!jQG^Rz>@N17O){u<}sLgP$I8at3BIQeAR5sM2Q2;G&mC#q+feAxiImbL(IP%aWCZ`jNqXW9HNI%Vlw>)yshnRV<BI?<Cv!Cd#mUL7uTJ~%0@Ii=?F3oIiz=aGD<aWmmI8sA||1=bs)>pu%Oj<jw4H<<?9@jh9kYO_x6|`?2=-Xdgpza^7_W@c`G5Sr?)ox_S>u)zi4RDgv5I!H{qRwvOWK(CULV0$BG1SJ8$UB?W{PNR$oTxq-~&m2H{k6qb3i|tcgM)j5-e0!mPvuJ81H%I&vsNR?mzYE&99(r;J(n<3pvjVIx9kC$THe2-@E|pRLLcXK8H_1>uj|$1Dzrm-v-~halq}*;BNu0MpH_!r3DNcxSfL@Weh;qs<k6ux*|;$ZE9Fm-<2wIvVI>q_w*wHa&{GZJnN&<fL|zuC))@Q&pqAw8gPqy9vxO0&2d9Au;fdY8%YJGcZ|Z#sxYwj)(9398CGB0t!g*wvg~)Mro0~X{V&h%|^*T(KGP0^hyQw0qOxh0w4b$jIOOOQ_x*^pJyrgT)XJdqnY5Q9$XOz6hs_|fPpe`U;^Z4B$?Aq@S6apAY^P)`5!a@dGKcDn(7KsU1=#wIrrC?SKamdhTRW7QZF(;3PR`-{*wme`>$9sDysa_BqNl~!)q))_>$kHLuc2A5XR=<<*`aHn|W^r@_$F>kM7dnNsb&tvg3;$xtnU(@GWHcmY;oDp>wD2HnhJUr$hnEvMlS`myh~LWd0rF3}+#{$csingi9QSG^FD497V?|I_$y&X>#__Dou1%O;NB(elmW1vN2>SUt@Vn{7sjQ$DPMuB!1l@NlMu->E?34c270@2>l@&Dw|6_M;PCoU9*J_LB;KyyIKgPb437SJJ@bE2@Gu#0VpIK`t04#9%L9_%ZGe*E|zzY29OZb*vAtmBz<|#IUQmjdeL}qv->rl2gJ+J%c`b_X(=ViM6+4ev<yJ(?ga7d?VW3s{aQB1j?cCGr`U1#J9p?1Kmb6Xd#;jE%ud}~B-{U8YuSECsAVt9MPe_-M3|m5BPr&kMjoyvH+2erlm0d8-Y{67)A;86dZAO=k6r7Dvz6D~TKbJ?*FC;O>Uduz&V~i+a2!p;kvf{N<_UZWN24K<m}-tEDQ<h8PnzaE$<C>_@a;o~{hMGX76dy(7jr45wy(Qx?;E6mM({lsxhdzZulK!<@2;Z_4UT47q6-R(r9HAoDf&D%?s8NYJOlU#wDFlB-_Ul!+gjmTHD`i37r2a8QAp7FFMdm@RKJU=@%EPg58qo#uKY*wKKGT7ql3=%y9Xn5*Dd99${!`$DRxwB=+dbd-GdHtWPkZ2gb%sd<O%hj`@(n5t{>my%V+8C!OnL-*OUT?2?pKE(BX4;(ox<Iao3OAbH4p#)ObajnUG2FqCZ1+j@<jc9o5b;dPlfGJ(up>PO?+6A3H}eODHKwy_f$jfxScC?jDSdf-pJ?ZYZNaI_D_o6DmL;(HpbmM?q;o!ek|^wftr57NRr@Z|@&t>w}kmK6+gjjcG_e(x+uU+O4aWfp{%SnVGSG@88nB#)Z$&G4I_D3DI$Mq}0q2a*m(x!nlxHc83wZJ5|R0sXiHxPexOYu4O={unoxyK%x4U!|=D1+Q49n5xu)d4wHHdh_<6Ublw&NV>{9YrrlX~(j~TPY%N8qs**;xJG;Mz{-k%7g0D02hw)@N`KbiG-!s&UB>8#!dz1g&!Pm@KPU;vg-9zWlIRXO*<blie!<?MQ?x>I5PdO-Xski_Bm^r#QEfh&{+}H@+wf+wL-X(Ma%`A!t3JLm|Fs2|1Wzsn#E*UahxF8{-lmPE6OJhC%&JhuSBI47uH$?1mHAzsAAwzM2cO|TX(1toh-buVW3{>f`PbIP}mb`L`BFS}uD2mx^DDNj`6RA=_lZk&Ai1MLG47BXyHn6Q&4;`60mWpMqHLcCYL77k@6*@19#G+CGRTy)h_*!RIMVG2nohq980-~uQeUhfiQ}KBA;)!_HvXsZ9S>}|L7_r+}OK7zdQ4jO%W^O#(nI;INmh9`Q=nlIy8#r8Zr=BJz7$-6jpu;vp$;8CO1m<z^wUnKc-JZN74b!n!GhGh7K%l)g)?{^7t%$`WolRuJG%Uk;S$l0Z3!$F<Y*>IfdzxsVY<3dSi*qf9BGl8n#tHFmh&xQ7txz~Z)y@DE%k3uuYDy50kS_vtt%O;As#cLynTiZ-5{P}EM=sb0<8|Zdp*`22Ym8q3S->F^U<1#NQ4E7%NtL-K#{;6Va5R?LIMD#r=<!?#<Vx^xs%IqW{naP6#$0?ZP0@speTx`+`;1D`>Ck4)nZeeER<X|dIXg2rs5cB!HReTeJxSp}AwZ%Bg#!s1Tm<$(hX5DPtxBE+mcV4988EaDe?E`T=hBEU6>e9Ssa2~eB8SC-fw8KpZ?B6-t;IA<o2*VMt5MC0kcGuq1Dw~Q2m=%o5f&hbxY%kF=<Gb!m~eo=M<Ado=J)o1kOwHGsV<$!LLKBA{!tluOd0|#L{LPV2e+OcwB15<HzSUZ=>OxVN}{ItJ*zhCMU=@VU+aDgJ>sO5-dsrTCQ@x4?cXTo*fXl7NuNg%y&n9_ZaKbQ=_1@yvr0n9B<$bpvVapi>R+j57-1@Mv46=O%oKC#mOJROtu|~CDSNZTaj^{>c5OCj^eyaVy)Ao^R>EcOQn_1so0dnD)s(j&WtMPSM+mgcQQ818X?R?ko@*tNYiwSS{hTi5w-tA}31Y7|FOO$d7|isbK|{o@DJ5zXOtg_;5)zu(-Z@$K^17+{T8`rxD0T!&Kp4z7hZC^{WmqtF9{#D8BgD*6GMVbR3_Hw>42zku5w-Uh+nM1D&5wg(m*zqMPAF^vkq|xDX2!*0PG##pl}4Cqjd+lBES>GB^0F@o#5(K~w=ZWW76#gD`b-dJKmH3_#F044sVdd9a4CaB$;@~zs}~1Prl@)0pp&Uo9w1C;u5x5&k@(o84mWk)eRGkA@CKPy5q8W;A{Og3%~UlFM3m7qOrznOI~JMrT_iC}g1Ai9L{)k->He#iH5-+!96UpOS=Owo%2M_hJ)~+fr@oqF^1hpyq0luOPIk^Tf^2qJr;0k3rm?K0vvZoJN5n36q0M`7?G%Bw;vz9G8%?Y0Y<pE#AuvjrP*(cn5*%ixL7?tT{ArXAMZz&HOCdHGi3Uy3oc!6@VS-MWu&a~w3C!YRlSM_ClBndCiq;bV^H2aBAdt=@GI>0n#Tb&t%@6be$W%^EWi&Y{7>Z~JVj)B%VT1u003Zm11OSM3!o-UrsMIA5JAs!AMlAEDs5>S|T01+C&6r^v(}DqTn*(;gEAXS@O&(27Wuuf+L!J@taj8ZJ(&tsfwhD;*bm^D7Vl700XW<BZoDM3IG;AIUNOd<`L=nxfp*4Hj^-dQ{tiHFdAiI!eS17i}@+vgzcL9D(hRtB*FIb6a2vd)BnAY0{U}9w$sL1S%`Q!>3wZ@78faRWV)|3w-@2Rc|EE1tAgB+P-W_TmdbG2jzZQ5vh+6;2yo(C2UAA?OxB$(i0UEQ?&UaiNUCOfpsiYP^w3<U`R6Nzo#Y)Hn!%G6>~y>vXsk`PW+N4Xu%*e0wb-f5lQGrq`5tcFDC&cqB)fw|Wp0BZW2AcG3uMgit6(^7M5>mdIIfCz2FtR|#>goY67i-%l`h4ftn#5)=n0FHT<Zc|rSX($`A)jvEG$LjvRISKiO1p>9wraj%O)|x0<4Yav3JHYztO*V+z7B6BZsNu({o^#8E6&agVC7*;KiKJ(GY=Q8k2*5gkGxvR}ku9FH<M)LqD9K?@IHk>4kJ-a0dd4K}l`5lxuV(95)A&49d|v68zvzhpnKre<@p+!-w{%-@)tBZkR1V+c!yELon6JnFHr*9CY@TAGSbF{K3j5UCSt$*kgZ4>;4)k$wk7K%B9?KZkx5=i%s9R0sQJ8m$@Q^UIJdkr!Z;-d{jP`WQ$$#DB$6EooXur!0b>Ts8(ETT_l|x&48dhC{S(2sZ2tjI2=BA(`DMbs8!cT{m7dK*5*4mk$_`eVUkUVv*x_2flwm5vG3gWRR0Ww{!(o1ldSnajwk0P(AixWBf3*|`%vd%GlT-Ctf#X!`EJ8fJb88xT>o_q&@Clb|`pFyrq3kS9pWb<G*7PumIg&};vol-CDXD(|rX=x+-p+2hdr=zAbKQgv3=Iw&M>li(FjHasVs6K;A#ClnZLjQt(zjXBoxAD1JzOIR!W<K2fLKhEHU4CH?MmSd=a=mBVQI5nCo6DC1{A0A@IdZ14ESve<*-}}H-;_c)WEG~PgAH7Ly!$@NV-MB6rBE?N_YiQixc1kEvAX<P9(-NAoL$yu6~W}0@y5J>Van27hww<YL1R<923a2Nyfb~y2mq)NV=onHuAC^1R=E~k;aiV{I<tuzSiTIX9C}sR=4WK81q1dIu`UUypWGq!bYyY&<|vY6W&4aS=Wr?C${!Up;gkq?7*<1Qi{;&AxeT1_uCr|qOvo$1bwyt@AxS|r)<#?*sG~eIz<WdvgcHuSuO+1K()Y$6-jfwcUB3q^?|f;WqMO>o@;3|M)Jy0_gCx6uS>%72vIsIdj%-_%sZ)o)Dmf*TY75Dm&aO=1rx&r%+=t8XI<;f71H1h>*6?|#f{qWys_f7gZI96gn|YAej6wA(!5}|-2UG9k#j@(PE}pwh#fOZ~tr;$iGXCFIzkZ_YzC1uls)vHGEn7Y=F^$#I5e)E2g<&*&b98udDmt=+ynQ8f?E9Tl!8__<9#HdES)bJUx~1)y$IBmzy{G@~;c>qA9BEBHVR3DUBjTPLw$8z!Aw^#`YuZFnF3FLK`eGQLSd`{6Aw&=hp3g9%?R4OzK>XTYP{DiZg2dP=uRSO2uJ#O`LU7`Kg*Ug6fV6VLB>XdoiBzNF)ORZ_xYV{%Wm%cYQ>HxwR$#Q8nQ#j{7n7csR|Cr>BWn`>5+qkY$pL#xvg<?n8cC!ue(lLF?I3wB04SdR_Cf)21Rb@OFh!2MjP9}Gw{aBZxz^wL2Y77ASKwxC2`Ne05~rBV9gj6e{BG9&Z^1G}UZFM=0^^{6l}ix`Unh`k?!>TkO9a`1dulPifq-Qyv_vw9J2SJ0j{A;a8itD1=Cq>bD6C5(^FO=<+!Asl{ZZSYK0Gl3E=B<3-zoE`^E&oh1|z|#sC?i>(5DZ4RTu;a_F&!#2u9jS<9x#`xxV%p=ix9ie=DzqbLfLeV{syvliIck)cyH5SExFPeaS2hAFH^<=R+wyGR_|(_E+RzX>37}dH@|S7`w;B&svBxV#M^JiyH?&5xP8^obNxA>U7>bUj_qoL1Qn+r$&NM1D9msJ<h$rT9uH8+s4az4|~Tr7FIgqE1{N8h!?~f@a#6&liW;J)XWH<*sKM^ZayEi4$^l;f);YrAf<`SJ?W?M9z6fu^llnIkOvw1^A}K6>rHIJYJmx!kKY($?qLL;A7WR^IDwVo=SC#>#b@!?_a;%;W*R&B{)wskPNbXbvoCk=sbPPatg(3`gCNG&HN-wP_(biZbgL&w{zlvjZcqH{i_^)(wX$-gZ?X`H(O>i68}prlwUVUq038U31OUpGrn3Xv5D4;Hu0IOTawKzj#aj3*a`K+~-vsPn$1K)(T)BrS)Mw$mktdCg*KPw8i4Ru@5`-{<6mdR`!fz~nVs#K-K*nOpH96m?_<+Y;@*ErKv<Zor;f*!j5ld-W>I}9(KgLvXtLG?UGyWm9YvyW(!e|dF%<%Sm5BDg}-}1CWV6k&oL~=fWYFtn)j3?&_=!wIky%#?3IUfXlwNKKI7qF0akeYj-07K%t#^+FtJ>>tcKyU`)bhOt=IpF>N-%I|#2z6+D#l2^61B;sEM?NW<vkC1)^`&2YY2ZgHCe$450FhKfiuF-E8y|^>dLW$vi0u~s(i}mWrH}^I8D2sJndQI>OLV6$MDdH!9aMj<y{|Qm%bUhPB{^k{ONBfv9V9DW<X>&$9*{tKd~5LNgQB^{P|4W$Ugx5%0+24`a0%O{2{fmzx@5~8|MwiLxQlcvF`ZD^zz9uC9;Dry`CnPcG*in@TdesOI4AsPA&3o1dI%fNCNH>(m3vDd-rP}y;uLJAmUKxkI`hii_t6&NI-y=yD@7Lq{)C_ry@!Q)+-)X_q=Sq)GY%q+HwS)z{n#3QZ)<XP<oe67mQGKug>9b;TaMsgY})$GcU<Y%mpxW=1RN7K@m%@%%cw1^Rb1Q)wkk;ol*4aSs{%PKVreU7lv-X@YAhh!m)KSp$nS*IWW4-fBwo1n4n!8<Qj>;siOD{A767yt?v8PXd;6@sFNnR%H~FAWyZ!jZ!A`3MyG0lDwCF3gY=ph;+=4Yp@DP%NV`A<t%qh1XMxW@Eof7$|4?|ZSiTp6!LY$yk6`Eq09Fiil{dguHskw5(5e^BpguRDKD^D=?W8&<~*?r+Q;-n~z#w(neb7IE>x~Vk4-5m911RN+3W&6tdRoe|rkIy|5nQmf2gq>$eL@T1u+-caf;0{Jb+gSQ^W^BBt#u@ug<PArtfyHwfsM9nW(R&p&bRusno|Ia+YYbD-a{vyBI^{GiT8x-Ek=>e9^Gy;?R(KXVW%z@dUzR%+q#o9?mcyPoJ2hY{tAJL+rb~1eis_=Uv`Z?)0u`ca<v<U=%}WbTnnqebU!nE)33-T_i-_v|*>WqGz$?{!vFSnI8B{0cxF)myd~N7F+u3+DT|q}1^Q*Km;G3rg9!hE~n7ttRBa1L;Fke?lQfW?EiGITO(C3R{_PWGHG?PyhIM|lR+PDZ+@z&D^v4q%L+1y6Sjd`vo!zoAUk_OcISgLxIAgZx0y;p?;#0d^=dfVu^#HULo2_!C8Y@)3~v&K{o9-9<%Fgtdrj&^k3K8*%WSYzm3_PBeP*ZF%Hs0uJv$6p&j<mFW(7#7cIs&ZSEw?#yQ>1ecHWZz)K%{;K$56XsHdAT|JXG`aoV`;7WJ-IkL@yg1n6B|tpP3QK@YMhck+#e{T97$XvQQs$iOQFnkfHH+6Nq?%vB$Oeu&8x+<LSzQ4OU7m>SIPc0j)}f2HVvC~mu}LCvPo-qJ%%&kv9$K7XRZX{44HC!tz)jqRh|y!L_ny<O`q;(oS(Es>ryl|V!qfUrLFoWt{hSd0i}S#p(CgXvWf|#$YvT3$gr}=GpDfKsSt+x%|vfB9G-CY`TGaLk5lOVWa!4iVmN~5P95b=dW<3?_ut7MkRP8_Vb82nX<LTA>3=g8M^Qt@9Z$CPeBtCg#z;AE(~~d98;OJJSQHlrv7f-6^QQ4f=TJ7AIIsP#zp0`U*Y;v?F}Z2i+7IU5SG>KhdtlKC<{n5#=vSmVVGC8^K!U)EP^;(vftharibyzAU6Eu=X<b${2Cllk)PmM$_oRyrN?R`m&O%)iJnS0%hX1r&O{nocBlgZ(cO5wy1m+BF3Ji)!Gc!1q-7-v<CY*$c`lT|Gg?-+?J@!bLf!6SK!2cU%0GRx(YUE)CwI{HO=ME<5kcAo-OVF;!JaD>`kA7;!tftODlf&)V84#}4+sZ#)@U__KrO2VwT)((p0!;Z^(rhnQaF1fhboSrR^sndQZ}*KAI~x6>E?TU@f*g|Rmu4BgTxPfJ=l3i(IftPmQ>IZh=t+_uVKKiVx-7j-VQO<*Wn5sQ)Y9mg^amwvD{{La3#vbKJr%x5L}l|0>H{NF@grR9r>xm9EmomfWTe(yGn7Ro`&zh@>lFVKip5;fW1g65Z1@_dpK${z5&fhONFYJ(2VXKGP;PwB&9Yyxs(Aay@houH7eO7{yes{%8*wsUN3Wz}gr$pZFU?rlf}94@5x{sIT#4veqUrW7Oulish8JwGrulwqSGv8I4-hAXHHrL0HbMKHt20-xJJhiVk<o^2ZGkz7Y(P!!QuHW@^y}|F7!Li&?DmMx4P;uUL|aRdAffIn1GhFZ8`M!^^vXo+pq3e5{WRW}x8Jy1Rvm)VJ5LvG;q9QNjc4S-67e41&Z>*r+3iq-!*0Vk|Ggtc{#71|-P5a}*Oq++x*d*F^$NtXO)n-GDC<0~w$9CwZNZJV5c*?q;@uL=ctf1r!F91l|5(UL;!D|6YXbPvgPh=|GNv{T2V(lHO_mw?Sun_;bAlZb*-mI^Oxeo9p;!D<6bFJpl*-`!02aa_;>ntc6e~g^p-HJzLeQ|4r9uaszO60+C}yI1ye1S`q$U8Rf=(k1$c0QBnqX;WJ^hQ0Xe79Yf?<+&{uZE0$w|SfGTwlIuv1uc>*up9fp6ulC~A;~Wu?Hd_P#vd+S5XvhN*sXBvF;X!~eaRLE^3T+~*~HOhA2I?hU?G1k%Y$x9)Md*6ho*I3C=vbnIIH#=7+<O$So{Z_AVjN5)I>XTBg&u0@E#LP1a;WvnuYO)m2bWsIM>ZMoMD6DT!|2vLz#me*nc;G5D9PfAb5Bt|V|TH@^QwsG7MBDHp$pY(@xqV2$g17%LKI04m-eNvB=4X`d^io$-D2%`NPmf{BK_{-RfVKkmkP5|>viylCMI4@)1Bc#?r!DMS0cHr!4wHW?J<*=G((iqC%F12(L37ns_i}t~-YrN%YGU2uXxfC=F3sWWZ{7v!q@-zXqV$kP-KD@1wtsGM>lyV178aRIK2&DUuDekpWv-LC@n4eA-rB#DqM6+NqmaRZw?_8t+_<f=$^hY@S(nUDkhZ975=RY<acXz2B&UHRVniCYtMKa|Fvuy=ctvYO16RV1d)DXE8!Kp42xz-288mAi~PCRN2Jdn&Um3f#dNKwl=g#rz<#6ComWbcmK@9@E|GyxOq(F8o+JOnI=C-2xC5{|G(T=7diqWBaYl<G$S#lUCt00(%s)DkBdS7a6`y{E}99uS!D$Kr9ID6Wi6{PI^?j?^&K0;i+4nJ`>}Y=zLP(ODA^u`+#(o#s`=`(;e1G<*mp<yON4;@hbw4D7dX`fAlMuvYP|>Rs>H{%S9Tma(nYWtMFK6>bi(2=-Rv(U{aBXUCx}Q=KSbqB!H&oeB@BOvqTk8ZqOmW0%v7KL3_u59Z=<=N`>9!nWNM<gHFQmvXxs+zqYI!FeyN^W?}`!wr*LxU~uvI0HFJ(aXg5K0qJu1uZ5^f&`3ZQ6<FA=t574j3Ko4orkqiZNdGVdXdnvK>iEpH5UaaA^Bba$gAj!BN<+3Nxm~8K_|L4Z>KbOZ@C3x{UB0yEsUf?r3^L358Vw5v+N5!9$sxd=M@%mV8>(3Mih~_+9tikAVfX^QuVtp%GgMhgwhXh%#Xfeg^oXk@elS9T*bEPHHn@GZR_EO3Q%X3-HC-E9{c$H1o;aPi<v}3TE|ITBz(E2${1z}U_P(bFmvb3#J2}AgJd6~E1Cl1JORoenC8yVa}34OVp}tv+3a4_)9jjV&j%RG11eKW>{p4hNt>GeOZ8wOdvXe%cvT7__DrP%`r~E;?3D9NF8^+<g<(a{g4UM6-TGS9@tCg}m(0ZN$Ih@b32)8#2`L_cd*y|gW6$j{t<0PE4Pt!yQ(VDWId;B6=-&-?^dGCU5}9BrzvYs@I7FZ$$Sg6<AZYHz7gh;aaZb)UE9v~uA)ok6u0fW>U-Rab>i9MvEtu&dpB72W^^p4NT!%W5)K#eEQ0!KpuyEZ{yIH(mLP!gZbxWecU@9~LY3G<8_}7Ss;qmME&vpVvw=3LsGB*tjvQvt!8LA>owC>i*DFE*zlY~{>WhBr<z?M?`Qz)P)0^d;Zb3KkLNUh$3`PN(8;Qyu_bIif8fF>WNklWpo^tt@x!|*zwmcD*QH4g0S89%`?%&&1AqgSQ9NKPmg=~M61<Y=xl8r)P~aQH8uho@K&dh3aSL)J$kvut6Hs6j@|l!LL6mm;b)=^7gm#8j#{_YV$}7~j^B6-*H0tQ=whu{SL)XwbW|`f4L?cvyCu#YLr<=$Ud++D`@zdVKT{kQl=%Ny#@R&;@@w07S&%g{UN4!E|Gm!SKbFB0}%#PX<WQls(iW2kHx1*Ij^BnA!P~<bVOzoZRYza$pu;jJF#zHM$yX2=)@Jn<^t7+U6KP9{t68I+V$vVc5<D7It8Ay&i$RWg83D;|nW0lc+v`!`={JnoQ9<U8Sem`}~?gw|noz86)+y<j{&Rn}!Wk<Y0LKw(3|N{~0z725!ju73z96*kMysP#m&=F9j`=l5m{%2Wapg);)Hk%ST2%9Rz^A;_r>4hB1}9?A8`lf6OIlfHA-qtUBZajnLROH%Za}dZA&U<UkBfEtGJuo+&VNaW9o(Cd&<OOamO-n9pbv&q?G0f<Rzca`I6%7xMn@e_+eUfEU6M)gDd_Xsv6_u}WZueu1WVeYs#0ll1$Lj>-XV<8-T6=_vb7eK2eU(@}!>jn%3wmqiZg8|sDt)&)uOjUR8qaYm)0A@hq6t_)8lWKtZ<a|lsokb0Ffe^YF!xF&_hZTQLIREk<YIqE+abCHS=(dbQi4)$%>BucCdQ-?Wu*=l74{>r|BAGnuH0W!<BP3?><dSGKA(s7mMCa+SSJ%><}7|oX_A><yFLW|lwm^bq1uCNYj(Gh@5m3yk-5yo9TsJid_YzOUD<1K4w#`Wo3RQy5M*+opl&TsQ$z}%fckZA1dzC<Af7o;P!?e(*qJo8_XLJ}-eKDCMDM8X>Y)}e1k%=Zxv196P-8M?FCxN(dVF#*ChKD$@xNL;fDIO`n$NH=cig^?^5YMLy(iHml+ON=8zsZ}t{6y_JDLUrxM@I3wQm-ogqEsFB*NQPDD$*A_FA-A4km_<Qz5-(>tTK}5j?I#Q<<&AA7Ht{2&wam*_Auu^zXeFM&wfH2bFHoc4gX(vORcqNhT_6h?F;!&a-AsB}VVT`lK}<wAmKSs+O1%Fk6{T9YITwU)0s2(D8MHviGZ3K&7ahXd3h#}Ag51k;<0}tgWxxYo(nQ0ehfR*G8E37E&p#ET0=O}4&|tP6H8ypfH}x!zYIu@WAQ$&jrFJtOa}^|Qn&}wK>Bodw`nd_4gJ=xAUgH(Mq*}Q<EKeowPO$`6lQ*7(o%$6$UgL5*0_J@|w84dq1KKjjkV%?3)T*TdFGb?YLg*lcS&K<b2RSmvRaP0pcIb8yE}^&qa8GA?>fix5XO@U@u;STt#@ANVj&xh8sdD<!j=FyvN~E%Xd-2l$WbQpp<O6EEXbp-8Tqu3N5^fgMnr9PW9;lV(qPDmrqBjEoD7wyyM7JE9GiH_cOo#EY`H+k%1+uNS76bkr!4&`^?yzFV4WQW+=>DiiHXq5aobZbLoUNxJhx=g+AxaO$c))8RV2?q%QjF_%pD->Jz;To%9TAK|AWvj7ko|nHqQZ=h9@ZOq=^w-eJ_@k(!bQ*Pgp;mQIwGGf1q?_AbV<LnRoM&Us5CLT=fN!1S1^;_pHR)Pqc6YJqby$fuUg+f9K~oQc+r3~3*6sLF?o6>C|{M9c}v??hgQ)N#gQq1dyxwtTkUJu2={skbQQ;4Qp*L`J5zM!7u?s4Qb)&e7!>pSFGlK^ztUlQAl*{}D)eI3(HQqbMolg~NswEi0BFqXWrp)rz6j~1Th-x7Tw;Tt6S7W^dwK5t`sXB@h84U&3cY}4BK2ik$%dEGzpsxQqYc53ZO>MSe9P*DRkPEFQ!94}XcyWlDZ#^_0Tlw~!DysU)nJDVdQ|SbGCPJ*%a<DRV_2Fo4YZaX-RZJQpUH}c^ed~EB*u%ZO|!C4GlyJMy+#)xa|rIsY(v&RiUwb|oxLHcTc-*zLNSvv!Wcq=_58-^*xzA9MAomtK!F?;2++t8r+PfS=VO?^5C|v0mf3WjwE@DgTVCxm91~_=i=mvK6Y3CpSQNz9lrb975dw`%k!T7r*ES;C!df-?$BY1Q|IC>-ad5d=fNMgK4`kNq^Nu(P5|TQi&Mefx=Nu-eC+=Z`4#f@s+MqN?SfpZDpv2jifavOah4%duR=p~423>r}vN*TAq)0Uz_)yw@_;8|}ic63_UNmhiDjd}OxU7iPIqN!L9~~KKa4GAVa)(N6iOXUd%n}SYEOQY9Bm?hK1^`HlIA~tg)=7>hi-of0XsJ1zJ+HyX1zSXZo!$ovbuY{=rtwwCe+_sv2e0vxt5h4Z*a_g87^2VfAyh%HRir!J|JD2|n|qAvo!XBQ9G*b;D4~48X$!Ogu>18!xLnsBvwumW$x%#9Y_U0d{lYE|uNu`hZmF;djW~m_xFUc6DHXw;6f!KOa0T&WtU1_nL{y44lrUL^CSzf!cRl7pb_x`=sgY{Sl{M@{&l71A0)5<|pbKt+b_X)uyG({yF1<k$XMoX+h?;mTQ39kZlu~ep@RaA+Qm!hl@)jE^pe*vdM1dCuko%FqJHa>H${&e_89+}`BDJ8%PK>6iHZ~#8_74HvuIVp$Qfry9oA@BoV;~==@f=})1PJaJG~6S)J3@Ju^2D0>Zw|8udB)Ukffoau8I{;B!4>0PDc~r5?hZMrK^js2W3nuD3rHZ~j3IC50bBj-fUA%IQ8tsaiAC+3ZfZKo5yRFJ71S7mSSw;22-N9mf|8E}$5`4^a-7*>eXsaxP!U|I#$2d%VPQmddVqlSE8ChZ{yYMhFeYK#x^}i5Rz1~0_oMM6V#jSMo(lq!AJeFyI3YGB-sf1qD__BDC8k9UqQVf4g@0V%;AUwG&JSiGtocPdp~FdY=YNQVO^rs;?Yebn(^1fl?K==l9oCkgqN<gG{FZKt!)bnnSlStKk?kk*a2RAjIA3??!1lhQT!@ZXQ+h}V{})@m=9Eg(WREqQz0LhjpE-^jHs3URJXmaE4N&@B_Oqr?Yf<1DaLVagLFch-U-JBe&b6|Q4jzH@*|Az1@(2q??K<~(1n(`aiQ^IZiOI9T<&F2b&1KtC;Kpi+)YhC9h%EFVABEL&VMLL6i?UevAv?m`y_016KMxfQ;sF)+;Xb3?;o-d1*9ehk?46X0I-8G+08(un*l+LI*aqqm<_;S|3p;0`49(u7aeKd3@t9Ii%)?4*g;a<V)>vR>{jwDqYMg>>t)$=(gZzr&GEs!pbI|#Z%NlZlUi!cq(Xh}?gZR^xdHnD*UQl`*?Y<g5g~GPd1BCjM>TVCJ%HoJhC{Q~7Uzzs^aCb?X1}-cXN>q0kBV2v`NE{%M@c<gfQwyo>hP+MwAy?IpA}K%KW@ZDLJZ*Z0NZN|>xeGziD}XKW;;v6_u7fXuzXdQ24n`At4vhm9TY)|W+(&b5XviuB0O?Ls)}~TnhP#ZQZkW0xj-}eDy}^r3n`%Wo)ZZ;`j>atPkdVWWl*Skpki6B|<!x5C$yrM|oT_Fsi-205{z;uriA&7=Gce-IkfTeI#xV^7G*+{Mt%OFDDDi@@dIyHOsTFJMtX`%t=*m&HgnqVbKUo}I&>qvnva4VZ+$Pa>(YX|z{2RW@<Xz_w5uN7+bX0<PGWp0n<*&7d+_>bm&p4#Tl0-UF?VnM{8{f|sAi(hum*F9&=Yj=UWE5RWZz^0yF{8EX{hGlEMAh!H3oc<S3pAk|oF?s30MpCTsz7LDUX=5J22U=)?&Bgk3eZyS3pJeF7U8ibDozJ>XQ^n|B8C72lbz$iFiaN&RBd1<^WGP|XsE-77V4<FSxT9`q@0;>tAHZ~4%JK9i7rV2mu<~MaScZpqbDb70J+wIhd49yzS=}zAXYOY%My4ujUMQA<@KYVf+%mMhtasPro-~eLIxb<WZ&Z%u#gsEOr`v9^wVG$uZ$vlwqTC;(vOz^W$5<=^v)*8fdS+QSxK~<<e$JeJrEm+nJeM}jPscAH-OcjA%emXtpII=2shLUZy0T9eVGuAX=~&&IHcUn_tKC}%i`gUqIhsgxfyNbMKbd_iHS<u*aqiv4RO<3_0vLA%TUZxDJFj}A!x&3Rkuq+0-?j386@~A{t|f{!QiH)g}#;*U=wjiYd6h;isouaf9RIT<Q2L;lzRju2l-~Kk?8<|fYtQ*RtNs7;!n8(88udHbPJ23?tc~Z#V=+D$=AWMuJ4>l`1#7jVHe=}uT0YQ>1qpqq5xqCqyZrL+4|lyd4UiSqeru}9I^D@JmG={Pi3wRysVYkYlp+a76?6h6$GKi8u9NM)DHxCA}v7JlCB{~{&<;apBu)B<<u5^4c^_R1CGEcq7-7txB4r@H6LKAGr$Cw;+YYFfgo{`I*3rOK{`or?>dG}GHE~n&I)7MJ{OS%?CT2T_(s6j)@uQB-kQ45yx?YS67%9*u;Q{JJ3gzdg(`q(_<EVJUIvF=9Eq|#m~aa}A7pNgP7DUNp8w)+Ta9{_s;TchDM}7nxTkWo8J)K@Y48~jLxX})F)qyATrd?J=UD#~jy>T74vrPr8a<mi(-2+38JUnnHWko4uI@zC&fV2})%k-rpcK1n7&@ShUe-u`&~9|qoLCcR0=!6wnC7jdY)m6vxSCw0W9T)ovhYI6V{<-)w_%LxZnRM^78O$d5yHKgy-+!8^ngv{g%xuV<lw~#^$+AofDaiYlclK!3a}GWyJ^UcxGTWNPBQ=FflLbLqF(;n)uX_+J+=-QX2gr_AOA5*_)o`ih6F81-PmJW2hinmE6~4@)6oc7?mNypVxmh!6wRuj<!Ok7D1%Lk+DwGRf$ggT@f*v^$O9i>ZsHy2wsn!}X7i|DjWY<dPpI`)^_R{rT<~Lw$1_2Yrv~w8!o)S?@QIxZX~$*3ql>yp)!a^$v{Etcs-Pp1XSHMV_bnWwV3?W(fU{5xBo=NOn~I1)+~fsR3TaX0crz-p5i^$rEg(%Xd%`tvld)6YZ{3?~N_^0;ziDl}x1f6wvJ<FaWXTzKhbMv5n)X7XF?K|9)eKk&d@04vY}5Pu(4S*qS|FPrQI8e(x+^pPXQuGwT=Ro*TNT^K<8n{1IP1eQQeh~^YE>K>k4x+lLIW$e#p@vZ4XW}H!+>CrRG&>^HaN5na&<VFDm-XAitgyy@aQ0!=F`Ebc7Vr9+QISk8oF2U24pF@zF<=M0p>t4sGQ+xEHU<_=LNy(8O$~~hrhlP<I0<!;d~*=E{5J5kReZ5U)9MHq|R^3X;TVeYTMf=RwT+6pfgAG15{JFRzwozLmaX1npo~jP83&)Z%s)nX({KpEiW(q>I-p_LSbPG5X_1wDVmw`5_*UY;O{6E>~e(ZRYC8KZsji)oQ25*Vz6Ek@--Pp(sqGl4aNA;gulokQi0OPf^|)P8Yxve4NOlSo<>3Wm+=l)xBTB7tKqQRz5LT|F8axhRiVWi4{Sl0b%`q=OlXhZ!*jHRJ$^pTsIhvLX#u@7r1#i&mgk4A3@SStW{>?pQW2GNso1AWDV;7qtM`ATIfLW@K{_s=ARBGWbhQAZvb7j7_vfUQPNp>-_n6WSCyw>n)w=s<BY5SFTtNsd+z50Jq=SrT(+Bzn*Mh#DwdM#*f0KKl`geB^Yxtd#YZd|g+|@QH1AGLxayTd&YB3@E?+KAqD1XBpkdfA_JCNwfKCwa03#Kj!v{de_kF^NFnqYyHMMV`u1X{<}V`<7d4|F@!FRNEvIVksd;7mz!tG0raZrJCm7E79Md497eJ`*eWQ-e1nYSdz0ST@=mkmg;ITM2~Uy&$?MaOyXZM*WRQ>wk=w{jV^;C*~ZP{i5qKr9!_l;-SyeVCvJe`aK`<N$_oZxaz4Ok_Ku)L0agM*TP)PE0i7+#)#F&Dk@%5MiS;6hCQ<^UdYFex*4J#dsJ60jUkpF*;M*;^&i4`{*0|#*1g6EY;;;N^(nN{VA(PGeLBS>RfoK&;1>=OBk|#SCZl8Bj4b(Q16e|^eLclgPpT#XU3&ap!aN7BGk%xpcSXX9L%egmPMA0n$+QvIvmcm<bHJD7hbioje$%41Uz-G`8!_%j5VZRzRlTLJW5G+KsNvf1l(W5hG0uZQNAMk)#fFB(HolP#WeN%*z;ziuNLJQ7piLXKjHVpgz(xcy9%5PYPQjhyFFzl}obC3>gpCGo?nOPW*^IGHT26{t{C}Bb8-f(e(`)>OGr|6kQ`&<857=RfAIanx)4CGcE{Lr84~VKvek^r|J{`#dr&Nq2w9<&2UYB5qV%Tx214Kg%I&>!~KGuTU^jSZuTo?x|%NgPM2jiQ4u!ZhbS}16xSM`A^U7H;6=Vnt_)mLK!%I=&svW5!kz}`i2Uc>rAfkBj(8=&SCwFlwG&?|i%k`Aaom{ZsRG5E>v#t>e-0>Fk<NMNro^E~oJf&HApX}zG=wlfm&sU>?6#;Z#kJO>71jIPkichE8+C^+BQq@C{dz`91;vO{a(<wA8J^q-XAy%mcfF3!kS4xtuR0`p4el@mo~73dzg(>J+zTGMyst$G+oj!M?BjtsZu^{q~QmX%{i^kWk5)HH7yc>0^jtD>+T?ERe>t%=pk!@?({%5is&YkX*l%*<9Ss0-S<7e`=#j2F~5RL_Wb&txq>H9V8(u28`Yz3*C!toLS39;)XlqBin`oS<Y;U1au}TV;6B1w$;fQb2(fAIoltwZo`@39H&erT`nPpeNR#eVFI@+3Gd>Aa2`z%6JjfM73Yy@iX4Yb&Uw-JJoxHj{)e!aiRXQSWtm-60j=1$SAW*Y~8vL7~bNCrL}FVxH(~eo-!WX(52X!tD;vXk5;~3O;?~XqRwp<xgUp?4~d<O)6iSoApnd~cL)q6CJ)o7BxB|lQWs!6dVsI4{CSNFpZ4yq%UrK%V}epaS~=zjyd1o%oTXdF@mKz+HfMRjvVgr;BPvt=GH@7p<_SWImMXKmRTlyvUI*-oXT_Y7@Ze?||Bi^YkIu!@H|Q-J&ccKsigK8aK!Ua&!06szt<enuNfU>%;ePy+nFB)0#&dy(gI|NJ5*U6{*k#Yp{L9i5oCQL#)b<e5VDw>^BSRV-GT45MW$~dk@AQ+xOg<%!0{R2H#;&azlaAs92z7Z{!J$5J|ADunP>67a8Ak>z2x)2i8ze9{h!az&Gd&!4589X%@nfWQFpFQInF*90<4iUl{FL~tcRS&hVFo(Q5p(=61bRUUi_Hk3O<Y)7q=k|+_{e6Ni-aygY(dZn0xl2As9}D+$gx-`rbc^{7e;WbK+4@hfhuksMG5kQLF$n*t%G)uNu$jz_4pPt7{R-Rro^s$hp-|e_09%=iWrb}9_Zaw%l~5VlK3&k8~x-7GzfuTI~$;DeOc0nCQ9pQZ$+c3XzttKOqMK*$kG9uWY)`sbaj8yxV>2f@#y@bhDm;%x+taMJ1EOZF=Ex4+Ed+<?0dvcfQfBwP49A|U6pQLF?@vnHfl%t-MQ+mW#)((;*GQ$p|hO)!)EY;0Ua^ru{H{L?d{CHer;e7$);FLDAwfwFM$?qD0%@;O{>jMf_jMwX{}|Eju__CppW1Pp^XjP7EbI7^4@LM=N73Xl7w!t=*EN)K;RD)0#*r}lQ~Dlo5!MaNK1=GvM$xqMU^n1C>z`ShG~QE;3w@uWXOTgbVpJjp=A{6l%%{6_-D{sEI`cDJ0U(PuKXC++=qHABDfXly(;DdQR>cp!KvEMNgpbexDGy>?*B(k2zzOiq98dE<qR_FiUj54udfLKjOy|dE@uI4G7z$pLD#MWzc0XmY(gx<2&uq@jPV-Xua61YLPeA97t%Mgy%u`3+L2S;eh-uS$p&YQRa0YB3ul^Q0kJ+vqWqofOCZFhJfS%xKizy{PU>P*1xvOSC$xjnbUNtht@-PB=-`h$-U*QQI0A|N>})YE$QvvPP8yU!m(GE{gL?i7m2KZB3SUW%4h_355in|rx>NBfmrraQPEWRWP>DpUNoD|wR5XP^K6iXFuGg*r>qsM9o@-)s;ze2m7f+{tG>baG>!4EYbu{)KeOLLB^H(5B++~5-*in0qFdd|4j#2Ln3)_3WO2}k~IpZGD%AXdxLh^T}n!@0S_WH!70R%|32M06X;il8G(G^CMXx_O1>Y$zZEM%p^5?)q69QKlu6h251XC+8s__?j+24jXaf^aA}9pu^$*G6!&B1|ZVS8`5N9)N&wv0X|UKVtyoFv1ZQfg`GQbal#12g1SNQm)l|WzoD(G)6Vlp<RUvnBON25Cw+)&?&?Dj^JGfN-D!sxM&#U<#l29*EI#Oc|P6;YRn8i5Fi9fVDj1v`4$_UquxfwH*igaZCV{`fl+Pm1M0bFF$1V`Vt8l+wmZjaA#@-1<e34kj$#R^^p8}WEQA&Ub1_1%MXY6dx!i_oF65997ADcwgj%>%9(pbP8QHFs#ZGth$wKueAkr7sP%?oct#eX}fwU9jyf6>3EEgJ4iH}Ga2-D{bs*($)AQf<|_-cV3EV}15#xsi{V{l1hySbbSKto~n7lNt**`1;kr*wTfms4L%DjFi7T^#KC5@&6b*m1^6o1lr<)Ne+amWofIT<1wT$smL|GY+iPqNK*MiN&RiR85^$XsY^`SefH`owlDlSnaP+7sXUq7XXV(bzvf}EL8<JtWSUrL!oog@+DzH{x<_c6FWitL4{A9Gh|nPMS@c8Q5RmEodr!+=X)v{os2h|`RwC4;Ol~V%l*WFFB03roCleyBlQJVP$V(uNL{(p&j$Vn;1leM1s3Rd-IVj)5K@ze7lx6LbG(O31%%gQr5G6ZVn=G#Af1!iWb@i{6g*qvmZcC}pX<l2ZMH0ri{`Pgi~J?vSF@Lgp1Y+86~gH>W{XiN$<kbkHsMO83b~s4Adif7I<0megv9~gVyj=<{;(DvSgDylWGltW{4KcEch8Bt=8U{0pRY^I?RLu;UYQX-#Eagh{zc?xEM2B2I=~*We}}G<QnHpj`@;3{N7@*^h#0SXIE8rDHpD>Ff+ky895&4ya~dHFO$rJ9vd|6lSJps}3Dj-imb02RP<Y1)T~e=}1np>U<zepeG|!ntgWsz9qi5iVrh;I4m^{Pl){4Y0{&sr+@iz$n&@GM`wCS3Z;XHQ+CTFWiFz+7ZG+t|o1%}Q|jTA~CfPj$iJL@W}V0bE$ZI=v>7dPgs2cJw6(X8=i+%cSwKd90OIIZF%Z|OUKXL~3$y=ykkU3Cxby?IuyX@8Js0wYFPn)SPu@N*(%f9#Pi+AmiEMB^n6jA3sS04o}UVHS_-fL`}#IQ75Y-=DWG1Ww^huZ@5J(2Nv_a4X|eNlFi&2;BZP#MtNtU&95bfv;^JPO-WIvyNe^^_oYQ;4#j9=Qq-!KRx$40X9aDjb#uVvI_W76)VZkWI-j1_Wz{_BD9I_!~>C)jl#={7bN(eHR!L3X7n5ADMVbX4F6rM{Y0b^7Ma&vxUTjTmzo6j6uzUNIrle!2|z4sOO`UzIkYO__5)T#SEn455-I$#z1_p^-qCyEVG&n}WV9j+g_#IqE)`IRGF2Ff1VYm8vSo?0ZTffSBkvffH>+4RsJtloobeV>_E6$+77&A%)LG*_QAgV1CPnd-aK~HJG%d0$x4?8?uz}_G`e9&dDD%HfDsh>qDTZian>{F21Dgbkoe&sflZ=AjgpirK@m_3ItvJn4d-DBx(MGuxQv#~yo_;lylV~VST?lwXHr*J~y$Zpn>N%WY(n${rl#uP&iwhiYwqmgygYWbFVW7tc(G$~jCNs`s@HT=CRld3Pxc<?gpzYk|f*KkeHGmA)P+CV+C(BG^W>b~dXKg1|S8fvhMw!G6hAngC!vC>4&H}w@SB&D-Wy=bx11W@w4H_1iWvH?EMj#PL<HEB#jh^!DE_B8Wtjr-A*dDz750oM`yO^!Zpn_KUc`_H)yPh}0Ds(rxAXv2J<|7eulG50a_lS1G$4=T(02SJ9ZVx8jbGNRu)cKSHN%EM3owhI)ar4T<3E6h`yQ<aqH_KA%S|rZ3hg;IK%#e&CQ1~k+n_eX~R=xC=b6o<O)Jm4ZoufEun_Au$CZ#14$Ko~V0QejP1>f!OYv?4sTlp~>MsCzh3kGt2mrh%sKrwIl!+Wn2Xz_I9@Ex&Of_C;)RR`kCZ#yNImCAt=VTw;3F(wYyl)sbE4_>pqyXQ>3wqvW(d?T%nrJKQno=MCIJyUyrEe%2zIS{}i2T3E)f#0F^>Nn23u(Ioe=p&TiO2xkMT*)oaSZ(2WxiPpShv9z*o)zFHZF7N?Oe*aoJnvuE2{Kq*h-I%n>*A#8`e^9ENb&2>NoI{WS_3e_)khmFNEQFhE*x4Pe^6BF8P+*ttTj$u2aHwE<k}CLF!;lWos?K@h5gz*8v{6l*?}H0KKK5`eB0}m)sjf>)UE*mj^>x^Yy2qx49e~wLHsPNji}Dno5aliwUfEBrc-R&ptC)Nu`Pqf0Duj?DdW)qHm#NcIS4kwrs#@Bhh8^OacgHk-V#HLrOi9MDWr45NWfgLJ;yL(3<Ai2yfUVqi+6^%*7uALQDlrba^UV2>>9SB4|n~#DCBdH9=jIAZJdXW`ZeZ<DJpA<s>F`PGwJwrl+bo5_m3gUIMQz|VN@76k+1tLUp`Pqfp;*_L{w1{2<jv?soP?n)x(^&!-9bTrZ}G6cM8SS(r0ZD?&XSYZJ<Z$8S~J=%wqtWJWa4z!GcsJizCQLW7@#dd?2=VUe=lc0e%iVzDL&BO*sJKlm6DZ?u4c}e#wr&PwyX(+k3Gf`3Qzh94uZT#pJmle><n5GIFN_kM7s$ZIo^Fa>h9N5-AKNge9mjXW2q?oEZlVq}%&d68NdaG(2t16;OH6=g9n#qZabJY)SVTyIT#2uh8<8v&8V~y$AE1+B5z-ZpE+-{x{Vf3b=8oDVR5gjOD#G04JO@GZ=C{0L;MXd0!!O0_FDSocJ)1c+2#}kbtLef&BFd`Lb+?UrZ6*Xp_^^JR;OP45r9($$uFp?BL0xHYq>7WTVLsS|@B=4k_=rqafIZ!2~9GK#$_#XbKiu11o&Qe}Z4mmlmF=#;1gq5*n%F5tPTEx=$u3c^08a651x9<R?E)^qb#cZ;^b42u7TaK--xE(bDYgP2>#m>M!sWD}ToW#3U9J>u<LJWAJ4n(EfM&j4k<6(YfH(QCOBtmjBx-ObSj!rXOV@D{fNl2iax7XJpFX3qy<PdhTE<K%_Z}fFL`DeIc9eVqRye$8}t31C_fVtkpm}N9&Ey9srjosi-JJB3#Wf=w{idwrFAo0QD^~bg57=xayk5GT-U}4=pNA!&|BWfozz_7B#=pL4)5VHB!}c|9@hmY9OuWR)eGgZ>f%oZm6@<1Sk=sLEV?8u~mU473wT-{}qMek&<K+OAM$*`_8a2!~lZiV6NL_GVTSCFO^22mHEJ|_7UQVDwubSox42tb6Zv)A&fHrzrmAgMjfhW2u?@>gcexs^Nhy-xQwPl7UE9*WSk+GQUr^{3n(4x>@AzP%B<v9w+9oi7Jk7Es3D!O8*kvGcVtR3ncebAC+?1HCEJ2P>f{V1r%^aAs24ltplIX>hs#hJo4Zl1;ob5Y{}5|<)6-W%$%b;?G_>o&338ocy@S>M&^1n9|B+M8BHnibKtPUN)s9-4rCT|1POSNzpD{P>oCp_e1b^T?y{b?!DW0GT=m~i#)2?^6C`u(W@)rNoqVH%-tyuZll%3Wyf#h%`BaSJ_D6D}SEvh=hbo$DuStl_4gXvOG<{t%nac>in@2Z{hO{vp(nwkp+Q5lOwK;}}#4;Rzz3ix?sBt|VFKTMqr^NBbLg}$n%iE1RE56L5ptcY2QO(8A-5@^Gj%i32Ux9%KN6p(ayV4er&DnM3<LFSZ)D-uB;8icG|K&L(*I}Ww5Fa60Ba8|-sG4|F8r#>2M-+bLpTt!Hh{ZaCB*)tTdDioBu5`C5s4|Hgjs-npj>}jr55JiAPXse=9itxb^^=;W}%5nvujY>DbC-~VmKUNZPLk~lR6t8{R2#3KIiFv_@n4s+=WaC@NM*E|jrl%(Z(QIvB;##r4-O>-H1o=(E>jYoXi%1T0GZYYyi(4;C25t-^ry!BOEjA!<Xfv;ye7Q&Qmtx80vpQv3_=aptmGh%I?Q3f`g?cHy$jqILcMT(|gNY)_M9t_kZI<meAmRSVOkpkLRk4VSotDb$h}c%Pbn~s2PdWu8O|P2S2ynp4iXe@FjYL(bc)Tx=1*xnxk%&OqhwS1X03FVd<!m`(Z0c&0+3zAxgs)0=>Fzc*^SMGi2=3l#bd&VW1rRXe2y7;uWl69$7Iy*K5$@dW_`VCqc#7|?s4*rTJ6FmzM<M}~b^^CRmR<R!nUSQp3A)onjBhsLq|>!>?^6fnZ`N3*w^$-Xae0u+WF_keExxfslX_kwGGM^apNHKE)H7qsg`<-IZ7HipR)*Fzd?`=wiR%N7GOg@`=mWX_8{U=5vl|y7HGcm`At7pl>?%O0gYZ;TDD0*RGikxX%nr%OyI9{Rlbwfgl?4T`l8c*g_vko$O<;^IA^rDGVtd#8ogrz)csSnUq;QQ=0OJ$A)?WMGUT|(hxZi>zN}~Cfzx4bJlFfSNW{m=bMn1Bg;4Bs@(T#`{eApO|+qh%l%-GsVH}~{#xH|~pahz+7eNKmm7Xrm$c=?@2&&KlZ8?p7HJ$IA_0Jni4G+Kr1_x1__G7irhWFDY>f<baJTdEH&WOsEj)RA;Ec(85dH!|Q2<paW0c8WB6*;7weXrf;C_A`91>2w}tjbtXp43B?1r|@h*RVzGtBgodOjXO3162vg0M^0zvWkUcNw;W8J>~;s{fjxO=P6&6Wlu-+ZpKvy30zdc{yXuq9677Q=OAoK~qpQvi35Y|X{&sojlGnKd@$3G0HvGM0hxf2Bmifvn7%W%snZH;;1B+wFu9m(xaztx{Il=V|R3tFzkn-O15I7a)Um*r%hypFg-pp?Ryvkhwz3+yw{{qTAF5w~41z)5#WpEir(n5bmMr@sawyK9ZMkx$g^SL;rc1@dbP+|2s0NbOVhNw;l5L-6uq0KyJX|Vq*Pbn9QVCa$Sw2RPj>0tYCld6lmHJ?biPd8wcI|J_indE=}F-r2UYljT&#*o>~-Enrwu7x69AO|!e`7VGPj1Edk32`%KN(?&ibl{2}3@!@{pQz<tqbk{4Zl~4G*YGDj?GYqwcq)O9g#G|fiQ<*0=CvkDtHZXq$iGr=y)EkEv*ZM{BCiY#A+H1Ckzs8ZGN<M>9mtRJGhD>X*>emvp3MJ5NOtnSqa4|@;>lBdI3fhqwQ+6*z>XXXkFpz2F>#9Wkfu<g;F1OY@U1W-E#`oi{~#*hWK*nJb_m|&r+W}lsfPUSg`;)^a@Y0dSn0%e`ss;w86DsL=D_q6L^Q1EHs${GPIF821+@T=vrDQi$X`H}f;-fv(Vdr7&6uR8#L&6Oxp#3Vvqb?GcpVxfoHH{+lm!wHKdFDPV7J|8cmGGC<KR2si6Dh4#E=pQt)V<dUcp*RfHj#*dM?q{ysx8xE2LI!`wk{qDD5~-TWR5);&ZQjB}VH)<P!G+a=|0WnRKrKvw~UnD>cvv4WE)^n*sKPZ7Sj5>PW#w^KxUa=^f7*-p=!Br2Jb_(yCkdFK7zZ>c=cqb|c}OS83GbU0j>?_b%=i#ExIuEwgGLaw!#nE=$y@I|Td@unB-)LPHL-c;W!xLnV;);gDh@!Mp+rKmaVk&K|71!NE%Ml~(D7)YLaWO`wg9nAO^lAZ47cpsy)NJ>~LgH0=O+Ej=A*)vVsw(IebuSVfm2b#OqP=Vpt<S<uO1_Donj-Cpd)EomDA+V62krRmL~amFI83TDkvILBEk!WvW^0m@8V4mcojn*%@)v^+Gz2uBE_!l3M}<#()?Z`J<uWY$lP6P<DD|00omB|@Z3Qf6vWa+At#3=lvBh5^w4(g4>0zp+tero<IATFP3%X`uE<5RC@&oPE62Oh;5>oMau4rUS~<j~5>1o?=C-)zml1c+_PFitp-0f&@*JL#R3&91cg_NwP0ljk21H>h8bXz7PzC#_QUv)(PdBa}#J`dQz5oTY4)QdX09zoH$oKRjqse9%@b`k9x-%>3i=LPf&zBAp~vQT;=0qnI*-PNAxE=eo=IjG52&+ye(r#g=4G6fkCKgl~#*Q>d{thldV=X#w5qAohE!-+39)YU4Dz5xRKg^q=}4_R{hUGQ7?bi5Ppp4)ubY?Lw6JmZx~Jg813XQRT#Wz{Yhq1>ofJjZiy#Tb}xNOxK%o5wmU{M_Yna^>Xn(@0Ru}r)p2Lpx^0&+pZZ}frCe~l&N^cNNbztHUcPI?JtZrnCQOhd>sHho>*A>PgwjDC|I<rT7pl5Yc%c(I-IiLqsfyTiS(aU@{8!=O%7scs1&UATkAhnh3YK%rNIrf&aWCC!LL9!X>tn6nc1smw*<9IX?CL%{8%+)2)r8b~VXv|*vo@aRFrZg0CV867@xTO>njAh(9zRB=a>Hf>hYld1Q#aRj!E0lTge+s`5D-mOuu{a!4>7jEGFLA+wpeQBSk8k`#d0b^hB;de5e$|x(oq60csi*Wd%in7HFIUk1sKE0y!21|qlQI?FY2vsGX}Bk9U0;gA7^`Gfi{#NrZQHSpg^SlR5f7WbiB7)>HMiUP2U)200Phh2d^SSzySdW1U$=;h^rEV(H=^FwOS(m*uL8@v8gw;l3{TyA0rj#@V#VC$@HV_jx)mEVLRtR#uXoJIQ;{i&BqB+6r_^J?++qq#fL>v6oE+^Fg54$@$o7b(Q8-8HbDCaw8YRBQ=FPWcLzFEOba724GoYCAv6>zBJJUs>|a8X&xr_AG2-#WL&Ajg{$ZLN9O@aP?zzF1%+s)1Suzv%=i#6!MLoS|WuW0$Y*Wk@Yy7Z68wdtop37y!cw3e@%UOqzjFZV-vfVPercD$_kt_KlQIJwWQo~mxI43wCC3^TMPqL1uq)9ettwV}?Y;lBdgBH9&i)}uv-_9Gs3y0yygIxe@AvK>8zNetWZ6gs25xltQP0N6qRwD$Ads3oOj7g|O7}_z4pa`=t03;rfh~v?CFcgr+ARLJOl;OsbO%DZ1B&CQ{jK?q<LO=p!6o3JMfdIk)0BlobxtU!1`rOXi#0yLJZPdQJZN~U3RgJ^xKOk-Qb<{25FA|hlWZTK+Gbz8leuzWIz@A1^lMRv_)Q<SBH?O|{mN+OG%gXnsw@4+MX_CX<&tcJVonz~J?J%!|J38%;o3qadun4}I;a`@L)I|yPxoGR5)PU9_<3(`#2BpRkY)A;^)7>$ZuzXD6V^pY(gVFYQ4^aQeBFP32<xH29oX%M$S7=+6d`vEeWx^0bKp3G@q^nr>ket2IK3FP%-3pU2O;W%)&NU_2x#s6UL#=T^ADa)KotjMIqadvx$O9(=3cSd6zWiDtXvUcY;Ho8JBsPg##si>W;nI{xq}W9CAKp1)Wc<)FYcG3XV~<X2A9e0OEkvBAl?9-bEsps#ddN(iJmWNFo5bf#$e1GBh28b-+caNX-Z$jpvxhm)gdS+`#~$F3Y1nHU<clqO#l+o8(X>;6AV!G|b+yAJG;be5hcxtW>*L2p4te}pNxz(7qd?T0xgP43*1J*7K*$o}=An{kp({4-z_cD@k?<@cEMU<z)dB!H#5~8+_Gx)P$*ky7VS}v{K}o%1--~ri4=@h~K-#YyJ}t%oNdht@kl8>=Kk<YLSuue(F&z1cJYV(nO)Wx>0FbB)0J^l-Iq20=U{PK{lZ!h&sr=6?&(5E~xn^4F`7E_w$PBGHqpQW9y@_Kzc@K_FQ5yD%!w!5!%~SzW7pCaAl2OBQlZy^){O+w24@R0vVA}Q{8Y~m$yZ87cg~qXEx64<Oa!(f|%`Wh;{t6<HOFlsY#bB{21COQ;{i7zg0XiQGjEEQ56}?&-N~$QEur9lv^3W-bD?*<IebNQW?a{XR^Gjt;SlE4zW^3yYg;XTc&~X~j-=%k?@HK}l+i?KoRoGX0gPlKYmt5SOH@FOOq7vpuF!Tb(ipv`s!@_ulCUtcGEJ`EPq#c{F-ggz8J>e@C)gHJN^4N5ARPHLl)@XYfY#}nO!CJ#-gc`)vnCu!_lA#0o#oY}82&tl!?yT4rK|?-8*?B`7;U>HF$@GeO9jg1)8BqQlt^blAN9&{xfKwxQjV>l)_`0IjJbmhbqEYyJ+o0<SHN^_cU(zdrQPJiERCB%LG!hx^+&rw91_X+=jysYGn{DVsG4AB5=^f3e);8I;_of?vsDBJBE1E+rQRH&<29~TGj{(5~uqv@)ZZy{4DgrS@TToFg3}`|v2G{KBP$fZ=0QBl6Ge*@IWkgKs76-(d`U1!ZhP+t3vEIr9g@3F&?9|YwZ|PkT>qi3IO){NFfxXQmA(YW#PrxA(4eL6o@Iw_@iM+?JJz52Y5!Uk?^np$3im7CnS;K;~>=qqNGmZ!p6!Hxn2dC>EkSePYY(2^GQ{FFiWWG>uwBZD`nb{~$uwPqyLY+E*pKuOyRnv#<K~VKW|E-aj?{Cinz?+daoc%$#$3%q{#`7y9t_6@)xB7`;l{E(DK%CC+(^OgFHGY+9cA4Ya+T5HdaCiN8EG*wCXC<GqJ{km^dGc@PPa@XxOARj&{!hwlfzJ4nCXUM#dI^gZOD)i>k6mpWRu|XCM3N}Oz{WAv7Xo=a_=^}N0^E@h*(Q^BMgxka<OsJeRUj?gd2j`hem=?etR`@Op{il@p<SfuLrptH1f}B}9q%JW`bxh>FlEJ4GHE{iKQ~oiW%zn1jZ5dCh3h9>04BRF_(TbMz}oZ0&bTdJWLh+2ptyNifN62@RbX=vI*O-+6??>+A=SZ3o@&ihq8Wp_p$NK6ED-Z<qNa;7$OwFg85=SBu@E$=5t~<f$1Uz=IB30`r>S>S8a0aX2Stmg+zzL|>;^@73J~|(i6N;mf<gtMP@{kjXzSj=FdtLo^QfQ-cdR(mPEg-PO76HH-*-aR;be}?8x@B$f@<n=3^fLv)`D%yByH_ICksDgS7hi7AEI??W^MK#exvw&Us45hzf=bX#$4@7EF-u%VN_ng;|VJrrFlCKiD^HOE@9ZAIK}Y2md}d;lO;@P_oCfE%Sf<<3D3#V%PSmjRnrR&BPrMDSs1kpKH$)Cp9)20Mn--s@v&lG-@w3z8c&i`$d9=~;o*3PAz@k6fhc6WiHyIl>bmu#GOJ)DuZNXL6@mbngX?aYQXKz~-N*9UMbnv>Lexn1xe{D#B!@by%Vq0Ebuhn%uxuuiC%c_jdoV#i(Y>wZ0ZxeyE6mFS5Gq|S*xJzOS_n;%G)H80`9^o0bj@7eacGbr)M=jI!jtK&sZ+*i=yzY^(pfA|$qs;$HQZZ~Ldz=S^A|h1L5$(iM%>OYZ4)95Iv@ebee|mC)fGPYU@f$`Y80+E!i;YK=kZAAh!CEW`D5i^Qu{1N^;9o6%o2$dOJ!mv5V_eziKqfx>}R*r&{sft#2QePr%IH_pk{FFJq7$j`40ur<#|7J^r4!944nn6E$BUgRk(&oTVnPdz4D4&&_eZOX<%jZnt?;Hd&FIBKdI$S)&9KVi9bf|cNDJBOk>fP%q<u(wCj<*D>8a28JktNFo>f#O#H(viB0Qj?@X7suL_T{wbW6TA?L|KF_yPdt@F_wS~Oa#Ow87H#-u{C&5(X>vKOjux9KDBpu4ymVW_Fuh237B%p}!}?l8qJbdlkPF12x|&}cKAPN#cB^`G)jyAIDDOa&|)5D1b({w3^P@k57qubJ;iBC-2aH$taY1r8nzy(SI%d+J_D07uQtNi@{FvNT6tELZe1dkBI(R_Bk`7|BI)r!aGceO3`+>EKZw=|l~}mHV7%zT7#`VuVT6och^bE9b-xb9lL`RtBdH!q+_$J;YM=01b2ENY*lvo0{)mtxR4YS*}f`>UKGC8pIGvY}mau=yLYJ8^xmDmOX&Ze7KT*C3M7AOwZ2|zql(pwuLBQHP&dVagMjFx`ShqA@D<_6KgQxo}fzDwjKs%owS$;J4K(Rllhe>1H=`#5O8qfVSSjD%wUBc@u2!pm~2$;XY%1e&h|>t?GgU~1_~l?Q@|IqX8?0VoOR5A1Un^H1%|kKsk<@gA>*`dYo*vkjSGd$NQ8S!wwZmZt!SIl)1VW~DFIz8@yaTOD>~OEl5P$41g~Z(A`w_pc;cGMyhlObxxaz{7_?iQ95M`|WfMLmDa6w)bblqPxnDxiT5hDDF#@f45Ly`L;nuip5Gb`R1fmCwGH0?zZ9d#?^6TLX*mmKb`#d^=NJ&~h-PUYeUpAlbASjmL%ktbW!BEUzuMybALVgEJnDb>2{T#Z5Cp_}SZQd?1!#`cH6M@0+5!z6t8TX|T?Fb=k5P~(81VJZs9P$IFZEC`dy++j$9^`QFA_JeDK4U>IZDwlzphxut!81VQPfO9sM62ED*i27ijZ-{7o>o?-4pTwGxCiIEcmd65D!qonYKMj_&h;R%M8A^>ThEne;}Q0Qex-a0^bl9`G9W1v19*#|f=DJJg@5iVYZ3I-0Mjp6uj_=-hS&o=y%uy;eeby06ITq4Nw;HodYpW>SX6mxGt{QM8xOqL_wXT}nLc>py>fM4=d&ux&@>TJO0Xe}tcz7c!X|<<-k58ZRdB1DO?a<9BCSPRSTf&2jPzmfW@zI)1)BkIA!Om+yA?mQRD_&knuEWD0xSNAUYhI1$<83Z>z#1?4idDgYC=ml-5N>VBdognbW7Q~AnA&I;&vfzM->B{au#(R=&+kVsY^-IzK&+s<zcS7VtZWTP9S0oivLZ~n=H&wedrP=@<1d;`3FqyS*(0Tv-mT$MB9cEI|G^UbdsomJSC5d1v}!=0tJ|>tnIrV?rPd+#k{ktl1N5$6VF#XH0I(CUQYUjd6J!r^n@)MBe$P5>P4P^=K1V+rzmXn%@T$#oN*to`;ijdBV5F0x-UK=^YbW^4CbK5{`+DHAJfl}8Z_Pi3HZMQahCgm)aniCU;<fZ40*$D940ckvvK=bvs8%5X<jaxzbf^g2O2^zp!E$>tS6!4k$VXSS?E=aPVC*Yj<2j;h2b?Ybuo>A!qS`P8v1iSQ)l7G&;eK9)PNdPd7)JwM@IW@VZW}LV}800Q*qP(*WV+f6U8m41a=fsM1(!3;ey~=<In4xd4;Cz4TWH1$b6@QH}Dj<&g@PJ0JPf>FOsTtqJ@f1R0r-EQHY=c*<A{i1Wvp9Zt#@1?HR-PMs(y`cbR)>F_Z>33!Ckqt5&oI?~&h)AG-}QbJagnK0Qaln_bLbigFvPMiIDLdx)_2AO<LGI<Qpid$y(j1@wwER7!aGbZAh<#neOp<<-nVN1st*M;Zd<%PF9tB@vBeHClH(j5=K0ife|Xc)`rJCgvA=z7uA}XnQE*Pe<gS9?<dq|Htv^IJ-^DnlL)lhQ<?Q9SrcP@at^zV4w;~6xqP8vW<WgFt>s8$`N(hlHjRvDjIIGx+h(5#;hG33D!2ydJZHGvw<!P;iKmDkJM;Nf?R7Aw$RVE5DBqQS;frE(b~cZ;56)z@;8|gfyGw^ycC#vTp1;X;?=jg2&`hK8PqMMpwp0QGIeD$NbD<ty(ikC-kig58J%!m<5l+_+Hnvu6c%V9=V9`fr~(|4@Nbvk9_YWZ`BayGt56&%MR}w)BULPCb|bAvzq`3ijHd;5BtRjwMl-e#y^D=52ZmxWOOQ>&W3vgz4x|<l*{*<h+2+&%8a#C?H>&1zP8CM8xid))S(=XEaf1iLCCEIv66Nz58yK_}{S2h{q>2lL(9T8I#Ho_Q%x8xb-NG<g?2>15W{lU$W^qJfAVHkOpVzuWv@sJ=4sQ&D8Df2OikK#ZDgN>bOSTgUJHvsXl#1TtwpcO^k5bs@@Zn4uctQ0KhF^@f*xxHxKR;9X0YsA|<m-?-_3ou*8{%pdi~<?BH)V5<drIqln=~dehBE`IBZF2(hjzikUpK~gZt1~_(ByGLBExLQS9m0l+W34#<P`A-=)NrEYMx#SRFTVW)Vjdtj#g(8xj>8h!WomjG5Kk|Cb@9tMA^I}5<LDNJ%8FEI4Z@4uT;z#v1<tFhT>fTlpFLlJ5_t=f9wU9WseK1$xeav$sLkOavIDqRhw-AHTmNcTnJC1;myG@Hx<2t_a2DLhk#gF&4Fke%hgoYHo)7tr@Fo;$<jkbS}wN67zA)u3iOV9Om3yb@xB)@6#{AL4eARGH?R7J;$rVkWiE@-R=WE`hc9K`WuuB4xLZ0k``vIY$~r}j@#Tm%ohxsX)!hcw0tU-+XBs+w99i_es<yO)GFJynX*IFXY`E~;pmO8X$-S%3{|YS1ut3$B(6V(u$M-xx0VAn<{38a3&)*1ki#5k7;?`0O+qEJ&fHiv}RkCX-rx-Ef=Kbn8-Qz#;WiqTND3J-tN}$}tHo{6O_fbeEFvV1}AZ8gD;;U7dW7>F3|0OUrki)bFh?6|lmPb)JzRoS$9v@+oU!f;kZk8kqe;ol7RonKObe0&Fa(<~ueZ4U1kY|ajC3qQjH>NZskFV<=erOJ8rCta>X?OBxO1NYgwD&SB6eMN><t5)J*ISX{yQ&@Im421h_FWSpsx%Y8dO=ffTpV(TyBMp$S#m9&GpZ5T0Icf6`9%*k%V)98o6jpb_9#?2LcXUbXi{&2w_?OHnxp51fwwJ0G)O~oG!@TQ41Zr^E3%1S($PS5YN_dgQ!~A(=P2Oz<mob{Im`S&a3YAugM*O$R2Yl!mn(Wl8UVw_ROIj~>2mX6L{W`56pt41HSP(_zQ?%22T4=Yzz4ukHdJ=OJH+h7Tbw_d4ifofh#W=SjYNw_$)b<t^@}aVhFgJaKuF>>M7PDTR6uc;PP_SXUs3g+1nO;@?slDu!6P?~IqB+*FulbF6A;n5K??BQJ4NM2ZFG>$&yCTbv>&eu<N?r8rst7w>OVI7Us7nS?Qh*U=puH&%<aHJLVjZ(lr~%LdO<@w*op3sVxfWK+otrVBt#X;)4lUN(oXGeVg!_pMZ=0>y1dbG?VsEG*%1*m132O7Rj%%VW}_XNHAa6EH|ggG|6k|bzNB%DTj74*PYrRG%L+>_fJ&mmVj@XK%DF{Cq{pA$h1}wx@-5Cb+<Lr-&iqV7a>jm!f>2C*SshZw=Q()Vr$7jc$XbMUl_Qb&_$KbuSB(U%W=pvJ^ub``Rr;Go33Vy+3nLBQmMSf)GLBi2$2b_(;712&bYzJ2W1u7_&WY|^rL{uxfpdJy>IwUwf)yhCoGcf1+GITwS_Hs&%nSJ_A|UeQD1C0H>DP|E#MF<@nra$!`&u=hEZ4)?8mU<E#=O#%FM@J62+94cM1FB3+;<@{vW3mZTbqI1U$1tqQ!BEA62<JR^qvK~V8H9f-u_!rz34pOJ)vxoiB6uB5Z6J;&w>FfuMnxDgG5=Dh<2fMSvwRVidb#*N+aL4!Gp#f>=Qx)9eEmPxAQ#Ps?9chuHlNEa@8$z*<rF&G0TFs8YN+8Xprm}nUTFJd<2#!Vg^M90kR+9^DR-lTfJ$Tb9qi`E8An7r=Q6-Wm*q5%wDcoHQaa1@v+5OpwmPAD-wD<x#;Q5RY|K^^?>P)Tm1l}YSv6ceNnmnw-W<i>r#%}6`>JTlBHq5uCA}V#&+kC!YPf}M}*<?vw^nbY6Ndj>h<Y^Moqa!*D6`>ue~36TXq3EI|if**T7I#F8$Ai%yEe_8L|$7MzA76#Wi#<82CQwF&3>c)7CJ|zQII(KI&Ni$ThwpxdX5z?(>^WL_*5;?qYdh&qhQg>AMoc0HO3`*cNL!D3j{Zgp582K*~4@1U8bHA<wcbQJ%O5UqkWdpu6snvA5raiDeFLbJ)Km*hAr)C0O{8NDj^kqBa;KG(@*$@lPW-3zcd4r)64)ucI&EMG|5FD@^(p?vh{OQ^|lz{i@W2qt<%4t@*Fhsstv`7D_c7ti#oJagLjG%b13I!l;TswtQ~vcFtR<r{Xvi#K{D={5+-4kLp6&(Y&E^*)LlX*57|q<e3}SX{6231yxD~1zpv$yR&|A$5$$TvT!ZC0ozxBbC+eLfHe+ER6!?bsh_9EQ#MD0egm9;4>F@6aIqap1}<eSk8qbjebtW>GXR39mv@9}o-c4di!`#ZOR$;dpJeA2=iZ5rpy!`zQsL;j)Q0)QN*mb(3A|=gV2G5oYWl91x%xudk#9Ubf4F@irM%k>dJ8GJc|cYLIIWOU$3@0nElJ7JTvbU*6B=}_??7D|tP^8KK?-E7-!|k)M|CJEwL#MDH&L`0N=DG&QHV$sZL~;n<3b8${;7%rnY|lHnc*2fVD%RiK_7CYXlEWj5eXS6WJMd>$?eh$FPlFqxM{j5%zejBp${PdFT<g6o=H5clQ`-hw((LTpRav?+3kwt2n@9;D<O+e-(MM=i3+q4=IKKI09P5}hh}&Ss=8t<BoMPA>JWX;uZgx6<To7~-yYba|F(5!nzZ_Z&@LP^Iv$vw3^ckW)qHKDE@cwdqvJj$?NrKH-{IBGE-;1#1G-<HGi@QuRA3HfRt^vKhKFgj2mEyiMvbSNF@T-jof5h4(N^<1O6TKZLfn5l%An&os-@fwN399AjVa0n0Dqx(ZC|rz9F%1Oy5_7b5gArs^J8ZX8`=$?A`BA-+A7#%!{+|)R@VljMWZ3oaOL1Qu(g|+rJ>!7GE0@b*smaMK9je9Zay2<_@Y2{-j5&7atd^n;`yV|2&Tj%=epjkb*<0c6Nt>DF=@qSMV<=X)|~PEzIQL_-XCk9jUbVeu3rvKNLK*0M6SvC8D!+G3fL$>|L&8!FY{HhciLa(5*{Tco5v3QsAwDc<4P|`18UT2Lfd|nCi0U-znv^>t^U{$<An-C+QDgS;k~l*c<>%&AceMER0XHWRiXyX*BfanZ;|P0%SHm?%y-0<F?*Eg>@)^rC50c4dL%BGiH35P<2O&{HtR^VgiofbQn}*8jc$MJi`xARbYcr`Y<9LYnS72V(+0Q*0qkrS8QeA;)ZVN%b_Ve{s}W&56>lz$t5F5SQz6<{R4W{jA+_+P8X*peX0WOavrP@u(tA3RlcY#QDll=!OULMMeC>VQSt_t_44gHk7h^7E9BJvlR!c#P6eQ|hVy{8TC?hl?CPx-w3kVAi@$gE-b5~@TN2QCZK;=Aj4G{LaM#O_`&>Cs2`Q^f^rPXfll*xkQ_ozCqMSX~&BKN&290V?h5W)qcyIVMV1Ry~_PaOn!w~bZINLd08Yexku%{s>~(WKu+uX6Hf!z1JpIzJRFx;d7Qyq4)43l>sqWE1G$*oC<};U&n&4?(>h^*KB1s0sJiq(uk#@Kx?>!P^9BBQUA{_h1|g6T|#G5hX(uacviSyGh|=%ssckYmSk{2v+$LT?$roA`#pAa@NAwI_jD7VIHFZrpim-00G0_zMScwnMVLE;Y1i6V1@34Pn||i*4G@}4tw*+hfN_m;4R;#ZT>c$&0!qprpdiG%n`GO)xy6q4=dJKJ3^v42(9v(?HE)I@^nmO1bMn{OA^S_6&>MMIai}$b2BhfL?AoPa1P>l%BgIMJT;CTk*9`;JxLD6(?vmDubVh$kf&;hJPkQ_(?xcO5_^ksF=)2&Uk&uMM-q_-VZFjTPw}^nr%%r1snB$uLY(!Z6jU%I<1~ike!q+-GHBfL53e(no*x6UeP6+p3JUKrc7Jv65I?X0=w0<M@y#$6nM-(rlA>pH7|O^nNLmTZFf<s<M!DO;k1vugUZ0t8qGv=*n!O@d_W)HSv$8I628rsS?1%(6n5T`NoMh{I%WS#kdK!R(mzhkQ<dE!7_5h!lP%ok%(;}7&|EdOot2L~romn4BZa9mtXU}G3QN7w*=^kMmk+rVEf{9(Lm7XCFB%P=u?{~z-(LN`kRT)uNy@f&X-G@|qsEI^`3~J~~1_CgHI7IHj$0tiuz-A@>b~)E>-pf3muP}DGcF?mNTirc@(ZMq(00i-ih(NG1JkIT%BDsL5dp?C5JC8=5LSqgfMGLc9){Ts;N_Y~Wvgp_wEwU&=gR~O_?|uQON#lR+zQU<gTeiPBQe5=br~?|_HcEk%377!0H}cxg=EQ-ZsDrc5XSZFcwi4ldztFI5Xu-EitE+?IlhDUY6V3r_LDN2H86O`_q%C?rJ|rNU<wr_idp(zwD;S^_RsnT3*N%Up{Q6i@R*hE`BkLCw3{HT0XXgfvKK+xP)5AEHH+jkW@su!u&3DR9Pg;H*?Qs{#L5EE3J)vWmnng^OB%O#s&<_j1ytN2oNgg_929`ih`i|f<nzB~SLJhesd?o_aW;o)?J*mbO4LW7TW2et0zgxofTcZANqZ7w)m^5V*Q4<$x-Cw?&g^PzS^y-TUS{>Rf=y<p1QKzuus?v9E&&N3;)44-{nD*wTPJ<)1;bf!lU@l4@<s@Au7bSm6se6cRB4nL<3us`R2=E<+F&-`%`iSl+SKbTh?L4O-tA(KYSG!U0x<7GFYq{?zj04vG)~d+@7Vg|P4Hd(`4fDE1=~ATCND*q{XYT|f8p`3D&vBn0SEzOT5(NZVl|M3N@T;9{v;RX89RY3v_KDdK9ipFLS$pu>JAf*ZgI8k4q09H&2kG1`RuZ827@6jx)`F(@21Ncxke1;BdNi$IoSfiiGDg75Vl81)QruEJbSl!$0b9J%O{`L0euT3%?E@S>J{t?yLs{sMVMdyaq(LkxPv}AF86&GFR_8QhbXugwh`ekHU_}h^^e&4N)FwvQqaEZTc{pL%q?`mg@^qoWD=c4S-UJ*SOl3EmYGP_R*4ij=4&wl?lMEUaVbZi1DJlYcbYva|1kfBn7#2aEgw@k2DE9%a>yA6ImPOAJj#_q0?8RIka#vW?O|Wm3!*-30JutcE8A4z;To)mMHoMQfmGfV`!K}RF{uN(*wLUmWXpi;Nt^tKkEl)Yb0oiiz+@bK=z>QF9!rC5%8|#d&4ducl8F?O<{JJVJi9ttu)rT|4SX+CJ<1`sn2sjzZ`_i{7QJh*0X1a}8gLu`<A;ko67|_G@vC06bn?N4*9SdB3x_euQdh0K7PlIksV)*xFxHauGOb1toQSeF35lgYre4e+vG5@-8h>amOG|~@lH84Sj>9HwGZT@GjN)V*NEx2XDIAbuw7H^Rmo7Ftsp27s$Nv8%yicH&X03;$g+s;<dgxTq;;!H#D_WJ~GmuL`Dj{#e?@0*gjdQ?LvGU+B#5w32{NZlRo5(5NY@o1NtszJr8dBs+yAz)@~lb>AryzjeyESW%qMEzX-SHp4^R0pXrtZu8>UuigIrJ+7Z-3sL$(cl1u4E|k@DsuGhv@;vc(fZVA_5J3bd)b>jux^m%VJDXlz;t}&u9O_bjMD?%&&>7>r!!x`R-HRlt7IlIg66&-P{6zidw>maaN#TqF+?{7sWfqvDmZ8wJj-E1p4#c&DVTK@$2}w%Z1bEwV%F^N#Z>n;TC->W(f6I085%Nvwq4Om0uN8j<(s6KEiC%-<LNmdgm<1Xj8moq$OFBlS8((Rr}63fg_|??L~wF-X#=unM?6=+5dzupoS|GSZ&DNZ&?TKuXQMfE^M6}Jcp&7(Q<eB1U(ui}9y2cCB%NAWp~t3{eFV07pq`>WK8#&u-5Uv7cZdvh1py`~hBN@R+Nr87{f|kf3Io~6ZG~ombO46qQUn05T>=jPLi|4gTI%nFR(AJh>3+T*0!jb3K7@AwcK~|;BPs4*^sOhI*`xFj-yF523eI8Y&AACqC!^D1^c|9g=<{n+jLrevnYA@tFQrvBv{eA$zupPOkf19qK$&p0e}cUttm>L_%>}C=wvhU4uW70<>T!YBa;0j`80%C)#Q+~L)v1516EVR`S$cX^^)d?Ulc)Nj676-5=ZumB<>jLA50|x4h;%%Y;b>Hr55k5e^ljUv=-z2^HZIc7H0nE}ukp|NG7kFAwai%~zE;Pkg6I6$_E|{|yxU{<1I7}LI}cgH*hF-1$s%mz{*AsINDz3b&$RcH<WYjMBV&8X(|6HVb5Y1?G6o)J#$JxL?$sDB+UZfhp8srs-~gc_U?m`nt3PP1VyxEcSu4^Oxva&KNPZGW>bBHLi&39~CL(TPvx^)bYt2i$k20y;wD5*pZacYoZvK&j38OAVau-FJ?`vbc7E2!OH*>S~RtZ>*486F!Zob7JcvEobz?F6+0YE)D&!f0*{dgC5Hsg^4>~%5icleyljB+xwFRuAXMmA(p>)kuGrLG2>u8D!KKd$I1#ys2J7#Mu+Y9&B~c>HX`oiXiipW3grU&ZU^^8&6Or7Jj{-+QMkEx(sis;OuFwWb@Q&~LVQG`jYBgM@`E28>Clv|DC1pa6p)01OO=g@gjiTr$=H#E9Sr^gzlK%~S-oz!l3h)PN%Z1OovO5Rd=_0NMiR%?TUIG#2>wAG9QP_NA-#39Tg2;(9)VRJD?1eG#)5@vBu_?<0XgXs~)ifj@P(P_56WG>@+OA@eaiwolXL5#sI#5}<@1@!8_8e7<F|?FbCB44fR~1e_PMa_#=oeR0epB{xEK{$6~`%+{zs0X_uR)_8e^5o2LB_riK(Akg{kja~%As`4Fi7vFZe2+BtIXf@j8yIgy|JDsfq&Me!W8&U%<+BQK`{xbt~2@*TW^MRFXA9^vF6}oZ_IQ|PRV^m~N=ft_SrX-g@fc|5mp(cUlr{Q8>+N~SI7>Uz|7#c~V86(|KL66*3Xiw0{iUqlo_WyYjlEB4d-)cQj$n-rLagdSF&Mcw`w3rRfVWzgS^!FrDmoPU4v+YnbtB(!Z&nl^5C2)YY14(_cOpZ~X7TteG&Pbwy`9?zkVaNr~tN^-#u-zOiB^-SlV7b90&1cFb4%aTb0@GFrx1?dh*l56I!r0B0eEo~7%D6qcnj!t*{fkp<BH&bj<fD%9{kFi7CWjw_BOLb3R-x*{39y>^_d<)h>l)smbFcWQ_LhW?9&t^tivd_UGRgSaK^L4-YY;b6x<Oa0=<H=>9@RK_7HJ;rnW+l{7o3!E*=1xi**oPg)a#k3N|)Xu#!y-`r~8{$7G)|8`8R7|^MEsSOAhSwgNDXA(C_(=dWkngABABnkNTe*o8ZjMWssWgHv!-exp)^A*zL?kkaxgIV*EH~BaeltNbwe>1g!e~WOG5(EiP;bwQS_uu}Z^X4Csi}nA2qo*Cr))*(bnY#qqjb0P!vTdW|Q5i2;5eG+V60u6X_;5l;YVjkpL(ny4-iV_(T)_!R=sf1<Vz)cMTVHOP0KskGu$V>I_vZ^8KtiHe_K8f`s(eM5*Gh=i9em-c_aoHUZ<6#Nd%fFdzQer#U3uJToy0X|0_Vk5E-86~$Q9%^wUM{PpbWnhbgA#|&xwaJr6qR!#7Pstn$k(9XN<BHLI4F6w#9Z^gm_(r~Q4&651X^5q=t?vyWaMi-m3F)uC5!?m<)-1v6;MIA?Y?UF27~^U{V`V@EbPN!k1+qNoL=wO9677OSU6fHDxK4-T-e%?CYmR(lIdd=!czcc^SME$d3@e2eaj7wYP$D<6p4sxhe#{L(?Lf!iGbjOXxDBx>dqUOHe>CeG5SttI3rjLmw&iofXC4qTo@fnI$YRr_6k86Hj2tFDa~KpX4|R~og{G*e>%SzR4wo@3;8zT=d4lkk7BCtZlm;~8<;b83v`A?HR)nxa-Q@UG=1{Mqu*yjgGkVLp{XP}~R-U0NVX8cD$|22SVT7<-q@ZTm@~b7+oo^P_ELz(g27%SF3uC5MutYVnSvcOcLgg<K&dtL7fm%7Ex0L5L;bI;yo-{qclIvH9H6h23={9iCDm$8h`wxO<x|X(zkC>)S{yK6P$_}s}v;;efw3&pS&`CD<Kh{yB`p2z$k-@lKP2ya0yM3Wc*Cef)!{L?RS>_DI!!dBQF*U<+T53-wGRxMo2*;0hyNIC`x~HD{A~IBwIfqK_Nw{`KoW%7r*8r#%h+zp$whWf@2++`g+F3<H=^2JEa>_i>Md$95Vn(^T@eT&A3W%{ZHN_&#fqVfjKx3V+HQ<#3XfvBjVGw<o)-<Uud}WN%FJc7lGAiej)b2;dbh=;FI`Zp8=0NnwfM@g9DubH57rSpSz+?|*2>C`{BD62PdCN!+f7u&NO-kzdQB4B^J}PaSQxf%tJq+qqLB}LLG-IB(<~y-*bOC*ltF#qID>0m$q0L)mE(DO83-qdV_zS99!@x}<iY_@=3Ttf9?O=2(pM3+>2xO;K$6yRp0Jfk|s*YJ#HKJ{EIrF-GHX(!)BAEMF;LV{z^AU<iQakDdKBCPT+2VSpdx$I=i8$0T%Q~AL=p4pGg<>`%_8+Ca0M_W7(E?kT@K=Jdh5&rv7;!2cAyyOI%V=k|tx=@6Kj!7gvqC}W(0?jyM`@{g<vsl$3-^3%`Meda5(DI{*aVP9$`yN_7P_8UdPlK~m%=M^$DWpAlN+R?fTzW}1dN?jW;de>NYcfPo2qZ5!?7|dG)ts^1>vChi|(gr9vBMXk$5$43AND6?OyJjE;;TOOHNRSC0jBS>Tw|lR>QzL&}HWKS0aX6U2%tojz*4}kTe{$0O1kyCGdt8b=L=~+%!Fb=DW;_wKo+xLSvGwQ3B%wbAUJzkh^HzLPH8~ti?`2j-$Xl#bMUJaFD&WJs&gLwQDZ$u(?$Jo%910S=w!lfdlZGJb~beUt0;nZj_+83!mxZ)2>(Oe}h+2kP(!@4k(6lW3cP*jAZ#L-=-brJHzzO9ML-?5Scoxcb2dn&7=T9E0j-03WR%xEScV92{z$;M!dBm-8@f4m+a6qt!o@VKnJSInhF2{@7cy{_9S<igVlFY5~t;*Bp^(t7yLH)N-Cs(-mUHwApi3VTUCgg;8W?gTDu`2Z#f+TSV8VP-4$L^!qrdb0@L@F9b)L4v5lb%<(Rgr5q+{*rI1iKzTbE-fHRcST@9xIi3ONciveA1rTnN>7I=dY2;+%L&tbyX(QIvanHYATM`}rfe{bqh=*8-0S65V}DHv(;9vNx4iIhk%yfhqBs`7Ir<6utE?ygc7?JE-;x6t_^(4GoSmtJL7bMX>g2aP1p*hIN}3vb*JTDcx_UrOM1No*tXpLTVf2+wV7;C!KG9#9LkU;HWcMXDgfK}=cjUa~3F1(6A%{Pcm=`$0_yzfbMTCdX~4W!skIchT)4A5{kKc=ND+$~S4#g}QSw600?(4F=Y_`#J9dn=5?Vmc)?$=FLeB)`)sOl$@}&Yk(;!-!w^5V?aDtszhJDclBY7k1Zd5Z-<jl?gVRh{2dk@k^*aAL-zjih*1u1&J(%9LW8ikyQZN=f=1lTtrTYS25n`FmLpx0*wQSzmGZHGnAk6Cgo?UWaUybGgTH!MB2-1~NiYZ2=ThyjPZ$cmCnqvbSe$yi1~@s0h_a<OnXJT}(UeOL0CUC7-S`?ckhrp0`Zh`teyFz`BNA#)M8j0^{?W_wq~{1jVPLqe=nK4W`)>ySleJ>|EWwD;2CLn<q}8C!O+lN-f2mwAH!k+WOe*NWwnk-@Q{_65+CXiIMRvZDprwM^GA4-NBTzN1Fx_tEwCUtg5OBww>Z>wC(bbUCbB`%jyH!!gTSJ&QvHK>HndH}=xsaAyRxCL=kJO#vjSN|lMUl2aBBX+#)vG68vqC;;xs?g|B4X*!T^*ojpBc)S@k~18OA%QXc%NywLqdVuyd1aEQzGz$&|RfPd}r(WEY9-KG-z2v|C>8iTwk<20s0&%6|qmk7IN%^mL?QuZcS0lQ3^D$Y5v+Te3x^k@nO+VnD~r4NK9B)SofCJ3Z)HyU+FN6%%F{F`)}Btg`%5*0e<ZCySts1qD_S~X|gc*m3n0AMXY$jMZi)_HMLYIZD5-H@3kc?<Wc4&y#wNM3g!8qcO|@-R>wgbBMGx8rfyy)o|dz04d&6HMPetr*=9*<R26P&Dr64ywx+hQF=(G(r~#F-WRbI`;G{(d2^mu;4RFfQPQNmo52sCp&GoNBc<8854NBGu)|%c7$!tQsZ9>&hCqeaR-VAraj59gF1Cr0q!~q2kzUN%n0Gh$Yfxr@mE@IAX0QMrI7fkde0WTZSB`E*pXP3U2_5p~kPd2BElxHY>sPW<b!bex>^MY}`dsV~S1&4c2akPI!O#iwi(`^!J?mssbu;hd2%DO<-`tTYSi$k-=?3Cqvg|OziQ#Hv(JBy?trt=f#qUYn^wz_jbIr!k9Y)@sgS@cfUgY)LvFsz?t`09v!e{kElf*-~oBLL2#wm@B^$=G?D0UV(4ofJ94+8Sah{lB)%7U&}hilAyE$5DT8FXbQ&1~4AW?Yt?xxk8_?=Zr~$#YLvEgws+N5MJORS{`aac3?hA{82fem9h<PwKZE3y;4`0;L+h}ZJ5=t4B`#j>(W`nbH`WGJ-QAi<{Y@}E*VBN$0I}lGwJ?uPd-V$9y;yf<?8J25P9h6lAfscY_^Z<1MNXihx~fs?(@0pN>!+L#yNF6tSMu21St_at+c^`3^C;cL=~safUWsD<-N0a756KpJh(>tLvxQZdw4G2VTQHw?4jw{T9~_*wALoNaRCC17b_O#3pSgt+0<8)h^C;T+H@6JuA2PZ!*qA78la1^dw9N2q|cCxkw-sU#opdHc--c3ejfq#Z((MDU1{VaC3R#y-MlB{c+oP=*Wr@_xULwA9#ic0;%ZfX6k=q+rJvUqyqs89&{2)$Fm^uqjcBn_UP44aKmtOGN_=i#cpO}}+di0c7MU7JFqv>q@pAJ`X4U6R@*$60ErX-fkgu{maFHm7KK4@R#G-82c)}iUCr~1CxMGPW_An{D^goT}DQ$rV1y!if>;w-zm$$H#|DXzQKZDMuB{{`E@T3)$BiIP>rRnC5BDGPSoR53d69|+mCw)(=2!pSRZ|HX|a@%fxhie$*B|<!EH1B!4M0mN2uBMB!avA0INLWv1$l)chloXk(7p@qo&vHfl`53~~Og}#hAsn$_*IaZ&>wGm0h}6GfV3EtLI`9i?zF8)7DQ4L0TIGcxLpW^?9ec~mHl?h&YKb>;EnWStLsS0Fs171;jCa)BEXx68c9e(!Dqs(bSa%zOy{5Sl3vz!4Xso!KzYrAlRIt8g7SON=`7T5gWNC45qTBG=*Gv@>wI4JuCe#nVT5gydQnEK3Hea#S2SqA7kB#5-o<UjE$0U5oPDBe^CS(al-_787(MDdRPORA28cr2+)Pa*_r-SuL>l70x;XOY;DQUM23{<#oczBG&HzgebW6B$APglg@f*cVl+lJ$ElV1(EN=E8L_^XI@O<F2J=R4DUfVL1I@TE4k>;IO65ZQ3o<9B<t*NN&LLHi0ModI+RaHCoT{4eI3<KcJRB=io&ypm`V1b2R19o=+>F@$#JLRK1hFg~ulPvC=#daj$GYCQ9A`T&iI6JEV4dsnRbI}o63PbGa(&LyyYZb`oW8}I=F8g6)Eh`hkCRFm}}ru3z~Qc|T=r@7f5<nJ-P-o6Z_EHivd_;BydD-s;jdhQ#blFU2(G07SuT;Tx2C>G@RaKl0#0@{K>qF4$rak-p^HeQaUXmsW5VlFaFj}pKtbDfRP=4sR;Y{V2&2@~+fU6b{FXKo8BknsZY2wmeo-&QwfaVKue&IZO4F%$3MXHjK#(S4U{KcsLeyz!F+Uo2?B<(M>$8YdOTw9G)=__CSc@%e=jpV39N6fkR?iD_70I3d~$Se->z2U#(8(JIc{>aP&RfOOvYMr4)cRbL$}*dZoMJ31>ETIB@T`w$HmhPWCF=?N(IqEK9{`WhC2VqaWI(|OJz2{`zFxZCoP0GON2+ssC3nf9(%7V=}SEsLjYOI`}{A)&_!mjXr!#a(q3ZOy{F0&QJcvDNRz`#%5EpEo=STArjDt!g08K1yopeI#-ETU^Dk=GOr-C1y@;bn9zwh^Ww$O4$fVFbt;=95O+xB=%*$R6O|8&ZF9_0E78n=j(0<h6(%(lkUBHD(CCgCXc}qoVvB;l8#+}O}nYw;aIB;3<-)+W<kP>;8HyFCanxrRrA@1n*VRr6lB7I>mEE!;j0*N0*?FI`_|;6&q~E`N4GWSQ}w24$B)I`lFJ%?g@?+Io{j!t1g9Iqu|hyu0`HM&CzOJB0#$QgD+i_TNKikL`WZo8YPOjrGYnqKh`5iOic)hjzJjgq9EM|yZRy<bmRFo5uA^}Y54b2Hu4g~mqJ7w5g8<YIR#*EpZP>QuLwXbJ3Cm|>Bltj+@!7o6DhC3egDa=!t`YJ3+<XR0%Tc?nbyHpx5!mmGUXbB1_R@RHRH$1<{&KtA)?813V0%eSju(p4)}l^j;~Z_e;Akm@A@|)Z98?Y*v%Qg%i#$#6UCx=%Br+dpRI<&2+hXOvl&W4fTEffLu#5~T{o%b%%s=CpP_tlqxsC0+x=))gLe1XeTkxn4T)#vBa^?Is<RGsBwvj^eiJ&koS2BT`$)s!UdLX8J$?30zD8p0Wg19|}5Y9X|=B*pRRYiB|nR-#|2VKRNMstXd`IxRNu49f3j!1&+@3qLOWyH!_v+)?trc316H4iaOSt;`Gde7_qYR}?z7u7HSncayBZTCEb(`9b*M`cx+h7V7&8BeJi#BL0{WZK*Xi4UgNlMIEU3Y4&{5eB1%8r?5wIQ)utS!#oT4X)UbV&tJ2Ubh~T1Qs1#@VuiGTm$5AJt|2+ZPK@u{or=byE=-KcA4WH93ef-$ZF||V2Mt`h9-ecQFR&D(e|BzCNGr`*YVz<Hk-c6)&O+Iz@fPXx1%hJf=Fjr4P(z)QlSGn`on<mCA4k3c=HeUh;uwBIa(}geO%}wvB#AGQq&%L#dbFdW7x?tH|0{TA3sa^Hg_K9S0C3rovzdKyJTBp?83R63Ij2+4FrzOGtr`Qa7G4UMAab9e7OJx(Ky^TJE5@;57%>3NLRZbSLqWbT*E8=o|<vD!ZaynW<ak0{2;lrQnNnYOK-m|SqBKkt{x-QN9)S^+B#EjT`z+t!So8_v#thc57!VV2Q)7bwFFw$1KE5kGqF?Ajo=FLpsAUYvNMC=Ht=ux8UepQOBoWK7Ev3!zCi0+Ic-U>3BWsnZH`ja<JlpF&z{=XUc#!<H3oB0v8X5}{Vuvee6V1kgnD>Q!7bioj+$@5r;6KGi?WRe+vtWJID8p`{iMX?`n&#pGc08u+jKA(C+$hZYT$+oA{|x@PspyTJ<brod7fLhG0+-uz5;tMpF|Y5ScXpcY!Hy#YakJ!wy`qUemxY^+uxGR<%(P#FTfi(vQE(H#ph)v96SCaoxFodS^X_%w4iq-NIJ({GLB-xHiMl})4mRj$6;}#s|?WA@;U>a!!kOFy=c5=m@QXu;{!sLiUZ-Mt?sUzhC3GGh;$>99E5m(V#iSm-|{3_Lywm@D0^7pa#zCcW5&yZ1}GJ?C=u1{UIfZ^z+h<r5)5Y|CLv>bi?X%1#ZdmIJAUHTx1~9ZM3Wsp=28PF_P!xf=zGM9ls`t&QsQ_hB-}1Wd1CqkT7h@3OiJul3vmDu#3*eNwI)PQ_PAo}4d8zvv~UNNeg(alIoLe3!?nEhQHmXfvU(=M!7y*68^18=o}Q+DX#ayyQVK^J@B*^C6oFCyRjDxgqX>|OtGIAmU25EYV3Ha=?G)<4P+oR}1Rb7%NVUiA+QKygMelNKXCU7%k(Q!87o%+Dm4cKw2H*^y*ko@;U`WDCUUw)QWa70np#dh(wtM+JknuJfyMu@qWw^D<Q9^@Q@Gm|~mH!bwN!e-pbr$TZF67x9m+<D44rg!x6%ucJO;xFpcUX&y+j;ki<e^Kh&C4D|F1!lrSl(_CT(wDxG$jcNi3?k)<}AMAE%$b*M5#$VI($+Q47CALuMF(gqbuaJcBX3c_dvd^SmPKf{E}+f1c7D0)%6G()1t5iE5Q-C#cs@rmK_G$3K8yF*D*>ikqDE8l+mRn@=mw<oxl?cC~)Add;R%!JR3~@4QekQ7I-O7tD%AQu+*^{=UDz)11R+qeUZ{zrgN?8{!y-KfoFt{xy}b(&{E5;J99ARG7Zk?7SaT(-CDbMGIxd5oHcaK<ZuLx_<jM=3I&rLEy?P2SyE&YDEX6T2lwhVk2%-u@typKD>#?68L`Un!)&<|ae`PZj~*g4RH_Q?@g!Hk4Ac&QS${Dg5xh3N38jd+(qPs!n>H)<XJo4tuKET)`HhAo#Wbb%i(Y~KT}3E(qJ80x5v1Egi#ZFAv&TVqCvV6@{E66Z*p<Xj6;_nWEAf?txpN7lB*;xEa<c+>yOAG)ro%!}QOR~FCu;XJ6}Gcf=8UDDKpREn0$AJtSOH%L&?sfuCyA8QWc7=xu+Nuna$>+XxLHE4K8jymNv)DJ48_O8QVdQUcmfbHVkcU*)Pd#}(A^9JPgOY)!KEio1gEyyTFoQ9&Kfm`Vz8a(zM@Faw$4v4JVuXnUKOvNOJ@whWdu7Km&6_y*1|JU0uVw}*$Or&OP+HjlxR~DXxjyIwjGdsCdn&$tT@L>N+3BNzwVgfZ=v=Lz3PLox&E76Ah|R0a^9NM;hs|D!;`~5-kA(q&6W6X!YcTiwG2?6|6Ox+NBoRglf=M65Uo>3To7Ee6-~&C>G@Lw6Ud<iUi*U>>GSl;GD};37~zYvT&jtunghE=Dkm%Dd##6r*DxwxEWDdz(BK39D*?_~c{^Dj5>{K^s9^tcQyi2w`5}sBdcHk9L}M$>toQ<}1wEzc%MILMMEpy6$b7c)revCI@pY4r!u3|#q3k4>)098{$ehmzSAmC2u`5$2Hsoo1D9B1DKt3q3dM>(q>q5GTL364fezpI?U+y+&iKC$Zyqf>gkviBdF)ZfXQPp~`|A<1XYEs&gfz+D>z3<~|CwD%O=6lOM9cH+lhq3&n@UOGtTrJ>X`4RwOlw3@vELGUp!c+|)1e-Ex4^A~#dR7gq(bh^cP<?W>xv!krB?h&~+BP8NUzA5&J6D`gqlkZLv;dnq?Yq^yXIQhZ#EmLCDAkJY#$!=U0?cMXjmZoXfN15xcN>57{fNg1!%(29SJv3*XX*3I=JDs~e>kczU|i3_VZpZAJJ8hU7Z}`BR>3gqd?xeY2)k$A+W2)jJ2*xAx?A@82Z($qksZs*T^?ahjNtbBRzp4X+Qe@9!K#2uOo2kFbG`D$dYep&RdDa8GZtkwHN!rBLB>LtD7b&Rl+$+&s@hY)BaunO|7YZdPzm@>`wey=^yE!8R_3YY)Y{)38Kga0qGDr!uCsCs$>OqW0QknkxHpt#7qlSQ+)VzNPZn9*K?s?S@egVJ7N|?J1b9i7_Dvl`zRC5BvMEprzc+OHQ&Sy>iRuG((i4zXQ?2cD6KN{)`nV0;;obJkk!7o*{T$t7o)j?SOX)TZJc1fl8s`qr^BB&GQfmtryrE4It8vBsH_bmvacZn^Ul2_ZuFjY13vlxg5>@?C6#wcyeU{VdA-!LM*kJ1?vJ({kt-#K%NICX_lQ+lh`BIXMi$`P@G_G7A>ms`ukm0`sh1yAN|Bq~Te5?I@0!thW#~`|k7&@+VPv-0vO<=J8`k0BUa2o0KnG{y9q`$z@cmdum#49<jwrom5YQ6}s5vWg;&cdXd)oz%j+c6J1WT$!7172&CO16k(=M78Ar?cK?7|4NF;=HPcnvrq=`sqtK%?TeT;T%(<E91PF1Y<hw)Oc!lq^NUTfpJzl@bqOz?M^8kMsHM*F7bsxbBA>~iG=8+Jb8^wD6@}RBK^;6OY+)|h*%;)uc^BFv#&)hPG|Uqq-;(-9w7W-Dq-8r2#0Od#ELT_1WfDxPF}`DQJWk#piGjC>xL{(D*l2-jOctq@DLeLCXu}I429J}N|Qxk*IBA7Ms#x_LpLcS{7%rew#yiJQWVJp>iw0j@8H8+*ggr&l>*Y8b$TTI@Q3g$bF_%`C%w?O^N*SR(>O;;J`E*TrVQ8Ni4`ihsaHR3Qg?6r+}rpc>q%1_qwDYpArS3_ELASE<RW31SNvLEE2VDs_TlkkJ)!TM&>uA4-?i52Dc)usnQ-c&jX>aCSGAXXhBjRH{4~QDz>7-Ga!8AFG60G@KuQT^Gk@r3lQ|pk3SDgUJQ(opf1@{#5~}+ke25%zp3pXDo=@Ypiwo*)b*(*(Z!u;H{BR>bNB#&y=rGG}rb4|}Tzq-kBK3<|HlZr{yp$OQ@05so=w?;nK~xwlN4m^RN6hwJtU+$6jrir4kc$s(o6wg&1nr;@xzrVi5SrjcB<~-!AY&lC2`PC%l#4(%|F;eyKonkef#^^^W0tIBBLwg+F>hx%Cl=e2OmmG6uBK+A)0e)3n9DCiu}{-lV2MpC`f&945$xas@c>N*On~sj&!FtD&F`P1gx_F3p>70!ZbnfbJyfmw5ZiVgp<`h<BRQ}$t*;H5F($-XypFd!gjfVl78v6(V(|7D+;8SvCU)BqViANPlyU>y@6Ndqo;#0%ZhCUSF}|Jzd?Wy)g%8wq&Y2nOo2vz9WdSYyo<7YNkL<stKN`7JqvPjCeEsd)u;NK+4R?-dE?wJMOLR2XdJ_~oJDjsmT456bfx^6T+jQ7u;UPb0i<)z#S}(iWQ#RShh{g;T<!vCseqv{U3)d0n?9Ayh0oM!=k-h<#KhuL@mGA2wnJB61#z`N(h|M;7YHx-g>aGAB<?vgrXCup&QUNWqvXV5t&jMU<r$Ut@<Q&-l*qA-cR7$$~QoGU8`6=Hfr@`D|)paMk=_{8u9rK1JJT9`col~x9f9DExJRiXp{>{9NhZkoEH4Y)0k9$P&0S%|NO8Wx6Z~5aKP5QDWPKXTGsE3D+)u}Z&ML=dWd=xR98WWl9{O{{5hPdcLkfz^gE7d&|)U(B^1$#_LUI_3@7~P8SCvNptu6bw=Y$EC<6yHGLKXUD9M3}0#SFLU(*4OwAk_-AEur&SYm!_aZ;1fiF3EHy`km7rm8NPw?5d%l}MXgJE!wJkcLSIaFbm}_CK^1(lA^ua-qKc7}6`9GHePvdOfw5Ud%FC~wdcqIF1B?7>i2qT`giNjAt3^w?xPwygC#XdyRR=+GNs|1`%}<ylPEmR-?kzSl?#&7n3*bX9Tpxic8&%*cW4o>#jUey|c$@iiqgY&EhMh5(^>X?&42av>5(1ipe+geOc-)VnvL_q#7l&Dl-7oQrZ(QWbEV&CGfLZ^v#|A|rU-x9Zq(Zb1X>fSPaTohLbzizih3Q_MvTQ-cA^4+1n!s~!W?$jx;|#^;3z;<4LtAJSVZxY6K4}UJ?4e{Y@gaJEjgmEY%@I)svp#{z;O)f~^0bmnbAHf4bOrPhBVJRfv#csL&MU%Ijz8mt-&;?pib55v%g29;3ln7AC&38Zmm<88ufe;(F4>vR8bb>y!YP7`ID<&kb>)t(pkqG&??=F6l-?E8eHK;j<kyQ+SW*Erq19WeZZHvLS^z-|-8M^0Y2V1D$E!_ZRYFIpmYtCegJP0q$3Lz8PdoDvECPeZ_{ar&06`P5g>Km2Ay|7^=m<SW6-3`0*@K<#$rkx5IslyZ8`@_yi+*EQ7#5~Bh3jg<)TK+-p$A8T+`J~7NvNkVL_lVK4TvQ!5le!po{QU!i-+jixj~;gRJUN*-8+);QZM{W3)BldHe>CJy$$zj^VlsWOkP%Y1nB>FOlw^*R`^RR#IRV0d#ImGI_i~5x{ZwQ9gCNoKG|DfqVPDSOc;({lOxRR>*yd|Lh;JDk>`Hi%(HT=Vw+YuKpjWQ6p1%7BjB<`7dx9{GX|q0xdI3XmKaoh5s)zzp%E2i@!SbBoA9h>la_mwwTM?USO)H9Kqh>-D9y&w^8WRJ(K}cCAO_X@>bGgj9c0Cd=Nu`KOcxBg;aYmxR(yj1UMSm(sjCnQ_}YQ<J&SQNZh&k^=k&{u#B}FxZPH}fDFG3f{=K$EVgA|~m>*$z*Q7nN+*fmx{aqer{YI1_@V5$_;GXJk-s<#upTprkpb5)$ei-nXsS)ae_#BKW00K!L9gxoff8y3(r)*t2x>L7{p9UpTN)nk$lN!5!T5y7dQIj^k;C-|?gQ4|`aUi^ZBBjE+RWXiLA%_?D{}1}v^O@@(J+CLrrWRS2!;S=f2f`Q%381XfbITeaXj`FXIcok}yJlrKzPbKE()V|q+xA=fH+#}0+k`I80fED)F(ailK?nh180Hir2sue)<_<9!$VuY}BSXPRAR<YUN*V)fjmd@H4;D;h=_%BxdmVK4F#Mp9pO=y>VQPR+n4eR?*te?XL=`#+Y$PPNz{>$rK#JIlq5rep?eSgE6-I4o#8HRwSto_TqwFWrb2M&Lj@`aCpqQ73Hz4t*o4XdFAQ9y3nG(s!#$N9j=+W}ck({EW#(*`y($t(<pMY!7A{&-beJlz%zEoALcp4o5HP&X%5W4h=JHbN_`F%Qks1*&E65Heb0?Pikv>RMV@Ul#G>?4frFqh8!C0BD)o8ZRp40`ULN@F$}*ExcJ@!tE@fKNUAfhWf$4!74COJ=2w)v|Xs5xo3S?Z`16+(vvcHkF5`MAQ8hX}xEEi~ritC(HmMToCH7E$nbfkrwLGK*0tGI4&%0xMwVulF3r6caP+jHJS(`(u16-yfGM2tGAo8EH6j}A0)SmXU}M`1-~5V1s0eFp_R`HDhj4ahW>16O)6FoGYwM#yJ!WX5?J}{4ibB5P}Vo)sVdA!c&pn)945aui6Nhg@PdOMTr$Wr2Qm{PfQ20=jDD8@r~B0xqJN(8b{TYUIj;@0K&l~y2AB&FI+=hf6+GTH-8R0agm_j=LjCe2?8plxoQPR@=O23WKC1H(6t0T7@i0maEnU_p#>m^3HgsRqA+aV9UV&)^CzszUY)&(<=b%4;>6nypHvQMwn=$4VLs_@CPV8cnN8{4!WGpJ5aD-wjrC=^5s4muqO-BZ+yL2C#tQ5bXLGgVfbq&HfE}!MCfD!{|wN6Sinb6*kUq&-R&(&EA9hn#AGu0^Mjqzh+6!2Ba4*VbFyAkVrbJqA#H-B3aOzY^x@3UZv9APf(kqxt(=qfoQ=E4){0W`XEgV@!2OBkN<a`t8%tBC?Z7{Hb@hr}V(Bp@v!CWaJ$zBeRFExbIwDTgo6f_`H~A8A%7f#nrf$#{#n*NoT{eV^f8s*XC?H86#Zg#B8dCJb{OVqFMw&312d)YIb;XEx@<Ui{VDYrL^B+7u+sM+!cQBFDw4Mspz~zr!B%FpGEcK@m~{mK|^>QYRr7)VB%LEe>Y^bN~Q)dW*3ZAtMqa56Z6fkvs1<Tw6UF=LlhS9gNWE^#<ak9|+}@)!uikyF;w7*=BIpXNud=6#~Z)modl9)DfW*Y1?uQAejK0pqUQW#OJD^?eWEAr+|;!u29$6?;?QLsN-Dx8K`v<!r_?32xFkrdM>J1fS%`~$vBKrbWQ=gWaFsUh-j9k-V}DM@cu6(7Y_$vpPhoicGfV5<LlsRx#fDU>d&^=c+IcuS{juUGp=k;P0LgjjEl%=odvPaq6-1OmYB$UJP`OT&@@^dT^sGgx!CQ`pe%u9yR)8|ed139BPGP?%*bL!)eB<G-TxMI^aYp3-|!QESaB4Pp6v9!`ic2HkIn(ISha+T=l9t1=EadSyDU&hS%@lzB_fbwZL!67=>=rH+mE4yW%2!-;)+e=VNpjr#+8<C%3jx>t_2@&`g9ir)h*-2=koU!A&O_zTc9!FJQNt7n|X%SCq_KR1NzCdBu4OZ+Z@cmGw|Hp)P>*E>#FGf-mSWxHElE29JIJ?{TbNntNn&~Zq-v&;T$$9L0=Ve3!If($|O@}6H3xC8&m_&z|Z6~NCGJWDFV=H|8;%oy>R<Pg#Y`N_k-)56hT^OEG~<6?~*gm9$iZH)@%qS-yw(EU_(&92Nm*b&ujbT!6*s!;qkbvC(F32qMp?du00cW$rHV1@tUT2P!tHZyxAy6RXd*rh2WUb=VqUgZj3~*$G<{Sv^jFzf@m}+m6@0fhV-2e#aeC*_?QtB^Ow&N3r7PU(#W+FgrVxe)G}T(Gc!|)R|jr`vEeA7%pGAe8mnoOnlsXky7~F&wj!3ZqK>({BrYMobXa!P3Brv=lU0v`NigrJ+i5O1oM}CkU0rUAnW+h)nH2}ad9Tybo)l{17)>zq+IZ{9hLXI`D6`bu^j_vv3jVGpQElo}>ae;~qgM4Tyf#uy*rcpfaXha$y3@=~)ApoPQ72g<r7%U~LNmjo7?{3fq=`ZK*o{7Qj$9oWcZ%bhI;P4>+xAiYjA&PyxgX6=v*Pr+G9cU3EGJ2GCk6+nns%WmoM@T}FWPF`osU*sI-kx*2MC#ZPAfPNX<814<8f`52-lP}nHF<WGE<eJHVd+Iwg`b-=(&mpbs-)8<(0IrRqfKj&BnN?9LH5SDa7eGj|~3I`T1ZzosMU2p9_5>1@lWN-I?L?H%I6xdRh|IaoLp-FK|Jpx+!HHlQZXTXF6j@b3}zs8DKI~J0M6Ww7`Kx!W8LeLEB}qXlq%GFgjFJv(kC^C`w~=WGXC4q-!CC%#jSIjZlH<fXF~V!~@sa&60TTD)YTKJHBHgsmzN2Dj13bRYW{+!ws-szW>bUKl*f85c5y!K!P0n>3ioJD&UCl0|VLB<3CG}Cbw8acYf;+JL93{#Bk~#n2J>+Z+wlpCL>4}l$ONy;hZLk_FMOd(YPNN2)}<rp>5jB=FxrIr2g)-3O}o$hR6In#E%ea<^MZ;9kqY&mHg$r;ye+vqS<-$0E3D7q3kp&fLZcO8I|DKYLq&%V$z9HkACT<Tt<E@{)GqAdoO&<Rd)0Zt}o}$&+Rf#Q<btV5&BhRKnD=tMCEohfOJvo7QgsB0Bcs=>yw4DJAS>A-9z~c>#k=&XAXO#B_h)L9<9g8M22F|@^8mNqSqfPMb-ld&9IUfP?#>s1S=9lG)7GPcP%(J#qP)bm@a4WSGH!w@?`3?ATd3<Hp7YBDBq;A@_4FgS`OQnF4JOJeok3V@w{tU1~aUOl}H6!0}eP`HViPiuBOSdd*zZ!WL-6o*m`FVz9`+w_CJJ3OXg+t>0f&X+{U9-9&IyGX<4}U_^cKWl@T$4z)bC8Vwz?K1qUK2#m$|j30keiE{GB^a@|EeC{~gnpr&dhX_nfRw(Ghmw4v9nciY|kyk6Pyz4vZnY$(t-{64O7JH}Ez5VO_yC{DuI^PlL7tPs%^O6WJM;(q0ERc4mwgd}3oyH6*%dP@%vOIH3-ZERMLe^^}EsY*V0RVQ@w{o3KI{3)eGVz-PFiAI^hDRM%>kfXqhye0O%9fMJBcT~U;M&(uYsU8EWu_(&aaLgj5G8iE)7j{dfzDh!cZb_`Ij;f2q%F`3}OB5%f9htMm<idrzNF2aQbm6#!Fxq8aRFrpLq?$x^KAVfmMjE*Yka&bc)3nfxq)5`FYrCDg*E>y-G%?n3BXqT6kK?`124EfJ%Ma}t9+XAKoui^}nOmak6_ji)os2n!fr%LN9OH#Ok3ayJCOZg7NCe-ru>-T~N!aOJ9B((&U9O4MaZ)h&DHxmiB|A|JAqrD8rEUbRo^DShl6s&NkIcnKwb1g@1Ok>&PYr!wsp`?o0vr`~hAOkw?8Ntj+kb@In{NtZ{3~K}i#B!W`cFE)eEsXtms?#@mai7I=~ajg6dV4s5EMWE#-iAmK>T92H^(To*I8p4j<50EpN0{d6wD=ie=g+<?PTFVmMQ+v849UeAuLzl+nOkTkexHiQYzye@_m>aHDhU9Obw3`jf-xTF7`=`uWC)oy9TT(8Y@U#n8keBOs;O2Yu3xrikP)k-pXwsas)-mKb@wXG>S4erYW(jZ0Y`&V-W=wyx<?7vkFT?gc}$3<i6h0N+ErGPm;}1`nO4UcPJr82_@3sOH#ww_C+j$D1-y1{W$sLT6PZ$N%~{|1%dndcjO#noYrAn8KWfnw!2>;%3uB0;47EQQ1!1KN-mZoe}vMb5Dq`D*f)dg5lC#iQFw3qXx!3!uXlq8%{g}$G_4O9L!tN_5Q0XK0MX&Oe?5bYIe*+trORvwd*1|z1fa(kU;6H^)bNihvDjE^2V&17@klUc%rA&dZf;&B&R2Zb#OhF!jwBNwySjx}Z;8+>p*}T|p75J2Mk=5=Su7wT6D2f8gxEM?S>Qv5*0c-8FE4-j=8Hc}2S&>@ejR>!8DH-A_habLF|IxKP<lK}#C&5e@S<fA6DLUp3ylm2G!?)g5b3qMm@Sckz?LwvG2%rCAA}42fkGi@A(5iQ|GxR$-M70v__{##vTe;!g+TJbewYr?mBpvhRW_PqMP*}?IMBbY8p#F-*J+;>+xywM0iW9?Z?@tw@5i1$-UiK$(Ay9&#OT2YlH)`HeD45*9?l65ZqPD(;MfSfCZs?Dj8I}6GYFRg5lHA5FYgGX%^<SC-ci2)Kw1z&6?TIV-m$Au(7>PNi@uXH%a;DKR+v6!GRoK)CNs?AdoST*$x)&(G4bmRa%4<OECa*=Bt{qzS_<^agED;x!2Z)Cz$QS)weZksMAqfe?xNZmg4l!cbvG~0mv7tVzir$0QZ{sM%SG92HWY1cc4jy;L_|cK9u0@^UB!2N{rIofmNKLyS9a>d#KMCl<gHD3RaT5wThxT(yt`(n#dT?9G$g45UaSHCJqhD7c1_F9C}Q0kxo2?_mt@@ZE0KMhM6n9nHpw=(i6&+eWvN;q{Jg8UtjbCLRsL42GLG|@ph{;n5tG~9<)#RAV5dbzOgN#WD1t7jw%Oa0Qpwi1-B-1XMFpx%sI<AK;RFy60Fy8P6c~~R#PM)A7>#CG5{Ug2!G@BR9*7kN4&resD8p!o84DC}00smI1_KQNRa}JXjdH+30ErfIe=X!17wtCBS6UYJ&gDVCFG8Kx3M4KFJ<}|2uXJfH12$N%@`CXdz*+oe5QD)GHTMW!XH2$W$UY4IRUy!xVZ`zWH+2xwR*P-8P#UtPC3##A1Dxhfa3I2eM6c<lk|#m4qR9jy=_;AVkM*X|8&|QBzupr>oEXklH0DXZXg95UlymNoL8<Z{C`NFEukrygsJ|u#<Fkp+iNOhLumK*vIoeE<4#BR=mrU*9oI`2AYbWWqNZE&Yv$4+%#&5Csr9+V7QLepte~SE{_fhl+4xdtmQnE?Yt_iGGM^^B%XDmbHyLYl>AwZV>9YhYb`I&G^au^<0Htv+7^~XjNC2?luO+_AYC1~W55(iF(P)FB68ArOr7IoXoMx^|Rg>WbjWc66Fjs1vI!3-|I`7GR;i8>=1g^3b?gQhGxHA4HN#y+pMY;m|5Ew(!`&sXb&x<YOuZ=5zemgW0E3~EYMK|fU**qUQ^Ey*PD&5v$`s;mT4TSj^$1E%+&5C)W?1QyZ`L|GiF$a+ZdHFcRU;Wl(`hud4~EG5$A?-{{~5uwK@%bI^OgqPkcOPKPW+-(1R)SYV!g~~GiuSXDz;a-S&9S4S+C6ARgEelY>!q&+T{i2cS5$t0m^GHsm38Zf`nSZ+qj2BWi9jV2<Yj(lgVvt)L-@!{MBN^kMuLHH=Cr550_ZLO5u%K4G@r6ABSmKv}|EQJ|_%|38&?VWH-FCRmT#;b7)zA_}Gtp@W2v0~UMYrWBJzWtp^G>zKnV^+)qyQR}HJYV~JDh8Ayowjmf)2#h<V01ksj2U?O-_*>&RD@4kSJ*NnO9_F?MROZ7j+O}LX@OMo9aqPC2rM?ASo0xB3i3q>3lll%j;j;6%TJMJ24Z^gN^tlC|q6uyc#hGB@N@x`S>cCU=O+ip~>_-xfDe)G`SkWhQjBGc|@vai#~rlAP&eln<v)GcaADdEZ0XO7+2`p)wTj8(UOZw1C?aNVn*6iYM!-A&O3NqQ&FU_&{vrO{J0;s0;I;?-rX*nL<Z<DfM9H|An1Wr94_!&7Gt}jmd2XWI}|f|{V!(dr?tpO75`6!o>BT>1yu{hNN>b1b@co{=WCRcJmTX$x7zd?kLxX>0XaBW+fdm?$%xWJ>OmGe=!A2HegO#(;smL>Y$3uL<&9d`v727}%AODY<1iof2ype#5(BeInS^_6#x#VncSRKdHfOU1tc2>fX`5jfww|Pc+7fz}ht6DqAk2F`95*NzOzm9<(Qrx4$GBl%XzJt9%WSr+_)LkJmc)=*rVFqh$&OfkFK8N~AjT4=ZI@{WfzUEQ&WmRaMjbzy)OK}5P&B=_Q;z7+B`EGJLAhZ>I1fG^MNVKDYPwl2bfGpFkasbkpYo!6EETl+)N%xcNvd*Eg*H63Eb)4_og?7G+xrrUdrV-rm<j(Ku^B%eAxM?Vd8eorhK&-LW8a=+X_Wu;Kj)lILnM+QMni*{;L7)6x_@Qym6k&R8fkm~LST#Uxbk(=^byC>xLh`&w#A7Gzh_!lZK?1x&AKdsJz7%-2bqSqAzDk9k3&I-O`<oXH}bcpJ(QiCAIiey5$a8#_o?Nk+HUh-@mq@|DLDLVGt6UJ9^{_JJ;v4m|FcpJW1t!L>j)?|mC?15D;L&^nLsY%<>=+@n<^nzP0hTsPb)c%K#Un?T|7nw`bd_~+E>yOu%_S7#J?JGBQ}X%?*Gb{hELR*ih}GDt+t&}bOQIRHU*$V>g8F?F!EeAE{huD!|k%&RFP->TY}L;uSAN3{zZ*NakUSdR3K0~Vo-dv*aA0Ip#H{2h%#u|jr@FWL`rcPqQlN+3&kteOCz6K?$(%KmKm&G9nRz=0Qv+PP9$!i#{zg5tN$KIONty&KdbmqdV=0_%Wcnx1wEZbVPgk$K!uMShg5>FVheq}hCm6{wx7;AKUf|{{=)A|9>SYEnCg(RS53V<H%hOKrJmSuOIC(hD_o`(oqlO?M#R`!juwdg)Rq{Hg8NKQqQTyQT(GBYKnO;DkY1E|=RbWd-X)`eXr;fb@W-AV7~%A?He`>)M<82VaIJFS=uHR^#Rk)FA4A~>uSn?~we%e&NhFzQ%EucFt<^avEg_kmp<s#aOF{$@1UO`1Ae_+*ty`Jf6-$2<z1Q7|y|7TJ6wv2(7K+a~OW8G`)GAS}p&Sdj>^^|88r<`2jb_e)qh&MgG^fP=%u@r>nxN!}d4TaCLk8oKnlCZx`xJ6(^k_JBVsL_15++<w3u3tT1&)^{REnn?N5OzH>y`0to+i2EH%*zv(q1-evXvZ~NJd;QuWABZ3~)+lC@<`}2C3>y^AH4U&R(j?0CP07x*$e(^~e{9Ji~5P?_y9{zS6jzov1AM7?ovE<Q-CDaVK<CgA=&-(2%ztQWI=5AqEj?VrB184uKO67ZrRpC!noa1m{01qvFFg0CK5@tnJD16<Z5nt|tdifYz_DkA#iz{jO6_wPC9ptF{}+J+Km@cwt{3NH|l2Dsy4AHnn7Rr^$PV0U}GO#4gh9i)mbX*C?P!hcqa_zVf#AgvZX3!n|Pr3hOL|SFs~*4_Z&fI~cP<=y7y|+YKgqKd0&FS^Z}BNGz_!8%NQ|1u!|xe<-a<J4zTy5w)A??+~%Q6iWf@Y}w~H{kEUF*wxV;xlbhCUrO|0wM~J5sddRDIO_Rjukmnev=xxP<Q($jcvN#e;FJ31gR;P6C-`vCacrpKZfW_{IGjpdH+y{3G~g-LlOUC~^=Mt<{Ufy?m@w=s^WopM&I*QaTE-CWvn%L)`IZTebS(lt5?P?yVYR|T9u7u<>3eg9Iw!eYfcpexX1ork2KHyuSXH%FT(k1FdVL8CZ8BQNrj$@AG_CO67mW~u9s7N%ax(;bDa1h<g5R8Oh>;~e4q@N>tybxV(Hj@7(MB+yTbul2DV?SSY+)1ZQsregG>VQ`r3{01MiX#lH4P^CbT3zpWRfLios!-1I)pfrbQ8K?Gf6|~#}~Vqoh!N_Eqn(spVHkb5982gO<jvuHxrp{@lk=po#acKeOsx?Z;wX=)Ly3Ct2#+h9?JrHRX`aeVwo-j?yRN~5uj!&H)Qe<XKCid1`$Yd366!zp3@>K2=2125zaM$T#o;8uf}K3wbF|PqnpG7y0o5=561W{S~Yfx_rg^Fw*6C~aK{+ejN($WTG7uiX2oL#T<3{zK+<^SGweEBxA2u9y(;mpuNsNt%Um-rUB*#Y*C@wrrnYq&Q;BbEZmo65>z2$j5|pP(SAH3`<O$;49MWa1=tkd{+om$<#m%I4rkF0z2Bn4gvzn|GnZ4u~eeJ6nL;D?0C;b6Fduk-Q4ps{Xr=DpN3eV69>)ZjCC^4oIS3J=E0rlX*V(qqg2K)4BPyC!;b&yU&I@7Bw>{iB#94Nz{)Wp**HX~jUdEJBTkg;7Sf<rt?pC)z;d00^nmKB{&=C1xwaXh7;%e@6pmMhNcFA@LsQoI4K%_f_p%xrmd<bv?1CH`I<(#jBpfBX>7Cl;jxEDCJHY;|-pxNilbAly}u8cWnf<&*=K`$VROpLYMm{pJV7Ef9E_kvA|meFZ@kQz87peB31l@k6zln~;?^Sfh`GcWL}ZInYceF64xG)*ch|fR)j}_Spw-A24e}?nUo#5h^)&Mk<I{fUQ41I4FWjk>8LV<4#=69a49~4*nYr6ac(~;noAEaDCymYU+JmWC9ZJ;;#6Ys~PUa5_)J?#2QKER(C|;qUWytGX0tibVORD5joPTZ<W%pIj}atYIVfw%<~poDn0Up&e}bv0zM?Yc%huBThv%|f|>sa`gWv*CO$Z)Ddv(M)Ni2XM^MJYEN^9{-~TF=H@KjZTnD1xD7rE5sk&T!M@f%rSJH^Nbtv7g$Q8FUB@|Ks-t!f@$kqm;lfRL!i2(jWCehPZS3?(C=zZ9|C8b>b6eYdA>={)ARaejR^_hIA2JZS_^EfC0dLoOrXct^{i)4$6sD0Rf?8TnFHqZHnsWgA?NNjLCTuc!8P^t9cF`9mStUtCRw=HLzT?OIccw_lc)YI=6LyWpOEbuRdsQEsLC~KA*y1UyALh$_&C|<-SveW<xmW8X8RaxR1Ul193gvv(&798z0{D9-EuG-+~mM^D%z+82ceM;+$K_-4m&BJ4Q+DZWfbg#SZ5wYj+|MofL%bSE2P+GM=1NhQ~t@sCit7hCAkOzd~t;Fyb4UUm32z=;QC+9UzD+b4g)a#Q4muOWY42~Rd_C05ZHqLjQc)%w_lMXk1{Y+#E<n1gX4mW4>Ga<VkE_(=QV!#2RSYYKn?H{UiNra0qYX&N|P@t+|A{HjWb0lt<ix1m=$w#7zdbk|sG&$a5^Egy=Jap{hP|O6*fw)~^OOnin(wHeteyJU(IG0{;)u|5qBg!9Er-%1_wXs&0<`7f|=;t_QtInx3ZW44E5k3xEE&(&CMKNq%6sx-KX`c;bBK%z`h30b}LU{67K)=0)qZ}-(YR>Vfyb<YfzQ^(;LR6LBb1%EZux}tC1sn%HFoAQDM!N0?1F$E=U0fHTL#FCv7WW7<PTkVK6MvkHhH{NiF=0kamz5V9TLtx(|A<l<nDp|6k)Rn=O%Cl;snj@61th{jdSE_6*d&<KP~(XOG=9F5;dPMen=ZMUH;l&z5qUqTwl7g1-cBMv|9}c+xd`H*wo<#~CQ=94i)rLaXHem$7&gMX6*54QZNN79pJAma%`{SBXp2er23{-zhVu{fI<<8jBrbyTCc8C6%<fyO!Q)5l>Q@~|jgw6CBc`OZ26V*qq9XmRY@#A(9%RE*@%*}M(@RU0Z{w!`ZNK*SkTl1qo;)wxpPq8AEe|9z=KlkOCR?-()T<=HW8$YJe?ofzO8b6gX$Xpk#^>Rj_S98LrrmV=J0H#WhLMfxs7CtA)~x+OqnuB{8cI9YANI27XjRZhhvUb+Z8Fs9g)#ICX#l<=O=5M)9lj}6?O-V}5i2=T?*g=jtLqdr8Tt2G1Od&vdVYCwUd4>CrYK*PM<X(j7DOAG4Y9wTI!J5%tFxsH)TC;qNN&$GEH0nwjucz%qRFxwz@yhe0X%vy6+H1{Ysf|MV-<&r)}(U?-qBW+4h{v6Fx((WXx4?HM6y(#I@<<55KbTfn3pL>xXo<nXrxzmRuUkk&cKON8U{OehMo@lswWg94C$IG{WLphR&*b5S@HcQJd^<c0)GxcQ{y-*CL}Nl({hzz=d+BW6RH$GvNDQRmfvQz1L-4$CT?oi3c6?ni#uj5P45IYVRGC#zvp%LPk@ug@m>)AHL!T41ydRhaqPmh$&w%yQo3aslti0^s1de)$4Cu=Dqmpb_u|li;uuG7r23v@pV+9!v<u(SgcPp@Sf~8zRyzV{Xp=5}FbcVC9oX!66n=Fe<jan9;UpgYc!P{4FWMxCPy}e7Kj{OX#q~IFukA9n9|rIYYhFoFmDw!2zsrBPdC*|0%sN#`NJ!JloE(5htaazIMDqrg4X5O04@Pf2cgE>x*AJg=wypU`a)tpaN}Y*Wtu&V1i_YTE-J{_X9=rV<Zh+=9X)2BPL>5$?o1srcxFW2T7IR!^BEc+-(RM0RcY;fQzQ-!Bgj{JK&vv!JTR*Apk?D=8i~K)$vp6?}d&B^kisBo{R{(#?x!j&V6F!e{BYac;byoeXN?<fdsAuc$_eJ?cgCmTXHLb{v8Xe3WP8FPFAH?mm6ee8^X!yps;Vg$0I_&7YBj&k5ZKj4bge!k31<&<B){1zz5;uXKUHdokGp!tvA#WF?HG^ZSMM8;}8-)E|DW$CU)f;C2koX%-S<{~^<=-R9<2l<6(iFubZV(?niL60=q=8(0>bBlqzHbic#yPaQ%lc77FTHXd%Liiwoow;0BL&>?bs7X7s!MhYN$R)jZdffI4qll_M8(PrP6$?uGsBS2kLPbr9b=ujK@21no6GR&!OhMd%6@KJqcMd1q$yi#(j}w|c*i7#e=FFEU<=e!jF&T#*<Jp<fubII7;e?2OuNyRE<~CTJncWaoLT?zusEsz<fgT1AnX+?=&}>9VWKz$$UrGEEt-H@Q9QJgldsdXbfPH$+TL?RJiD^Ej(~^g#i_qplohnkkMc`yeyOm)2^Y~LeTmAwofdTv(~?9u=cMzA`mmrg3`reC2$tj@b9Z`p2l@cUafjLM7X@MB<Jlmf9jjXhUw`ZNgH`Rfkt4(5#ruxw5|IE4iQR7ciPB@I_K^Z<+fLOR!mDr%4&VAp8{|wmx_ixb(Q(@2ZPCSl=wwB5G?!S58j$~-TJ(itRK}RKr2iqJ>bB5}*Cq1$*kf|<hMlM<06l#S`Afpnp<Y6}(e-$z-kCXCCZ&BeIaHVn9@6|;R#6NU!b7exLU3iy+tM%?c8U1BD1wbR0UDb5FyF#@EguKro9WB>(3vmKhX@!KJfdaUR_8-QLoR&?dY_*@RQhK6VVT;;7&(Nr!F<9XSFimS0)juS`yG+!z^qYi4A-X1+MnSchDmN6Mk>`~di+`sis%XO_gjNvoT`UC8WiKkI4CM-dl3H9XQ@MYla^~70$>1$ZrejB<_OHgVeYb)LSe?-Uk#mnjYf@Pk3fwgc0C>}_K)ByTGp3NgBryqKZI||OQT3VrBNgkP@s5XGzN;W<_~)b8HH^<>3O7Gq^5ALj6l)NllcTiXzCPga{jr*BU;oxp)%(x;s7IM-{`km&!+CMAcP{{j|Ro|w!p|IenGEHYaRCvMKZYf=qZCAjzvQ_4MWGb;~0v?3%0{6Ls9?WVg};=TI8m9*%1iczpzK<^2T>kQ>6b|9d1*nZ$%A_A<z3&06{jawmNGLDj1X@B!fC(sf}(8#O?E<qJx+rB?iRXple>C*l`}+=zhIJ!wDzLba0BtL#r8{MbB|)aX}riZC`<k<~EMXRkTIt`i<@cQfQ;B2Ix2$TZLZ40-o9e*OM{RxuyVo&zh<DQRtUNiD(PQB*1z7{;KH_zr1~mlWT-Sx^IaD26CxZi2?ilkG4}7(L$D^a}>L|)2d2BRF_i*@T}n#c=>9v!krT$(%`?Uq)t_MVui*ou1GIiE!=ZBV9e=f$@<>bY=zDs&yg}X5}g<3*2^NXwMhpugB!_~+Y?lhlqyCl{5d)G9t6e`j4Q$((jfJFcmF3Hvi7LX`DBEb(UJ*~iOO%!{L18dpUDqYHm0PAg&NoM%TuA!QHyO{1R3zfym0J)KpqVzIu{wI<d%{4XFr!<3Q9QCuS6$$Dorr$1@`A;`}@S$x4>3^&Wc?ce7PihjPW+V4_IA>#NSAc6}=MmSP@lLN5^cVPkG=cQ}T_^QG#aJr*{w}$&X9?2BF>CNEjJXdTel0dE!8ghFv0D;*Xd^3bK7}&<Xm)6a%WjeQ+P1<Y^gtRwX*Jp4d(+>X3#>Pf2FcC0E}9O8u{43Pk~7(Weiw2YgF%W=6{U1dF;^jBub?)7U$MWiqWTLzsSCL-G_min|ewtg5=I>87Z0H*eDE9xdDqa>w)8RNe>RK}z(}ad&8`x51wD@#IxLLJr(S83q26gZr|9d-$=k&7lLVXoC>X?_}@N2Rb;p-;4=_q8&o&W=~a@aa1$)C@(3oUWs1Fv_d#R&l?pa*|Q~w*j@<^Af+-j6J9XHdcar2fh|iD)yKH1!=*mX#MDY6pRE@aSV!`0C#zUlHRP+7V<)ILB-p47muka4TPGTISRvkEM9u|;^j<?<PSuG*&^4@y*c6LLq;Sb)QnD{PE6+~Uo2wVHuU^ZY4ll{s8)%t`j!wDnUNWs6v5ppDIaxe_M?NI%93;dBOnFWKGmZwR4T8vnA}~CI#TQertcHumN#VdLH8!r?cbw#Xx@ImiB&v`8?mxn<tQi92$Dqjgr0tm~s$)?4av~F!2ob|jpGSXCNs7*(S`vEr*pLKe<IGfbR)!`F4oE3)ednQVcB01Jz0S$DOgG7b!;YII*DsRAs499pfzy*dy;lpCJ=qBdP`Fum;m8926vxIE)Z4n*4aBEEXm$|)h_Ro%6JeA}a8J*U+Z41LOKUriv`w6?MWhl8AYY-lLgCv+9plS;n%!D&u4(<mzi)87Dn&fh$CT?(=iKYmPZfHL0meM~*>;8fF$i0s;+OE=p`M-AswmkKRXa*~J<Xf$919YX##jF4*7rYAqBX~d1A=!O$o<->bOHuoD04$ZVFLRNjdK2!_%Dw0mm;h+T(=h3m2j1K=M;Px<;W!ZtkLnEGa-QotsFotl!U?2H#&rLZ?GEGx^@p<VGNXs*gKwNxXIn6Y$=PlHi|>FNSVOte#&sSzc-Js=#4N?k2wf322kt*$mD-Cs}dMQCol%90aV7($PYzUo|3so7&dPAD(Xr;P~aEF?A+Swl?h$->2aw-yQAuf2G|uvXnre@b}V7K8G{B{a-B}s>*A6mQ{|Pd%9Vw%=%vbp_8nE4Q;G3F6alrfNK~HUvF{ewwi!B~yqU8|2h@;49v2I-BG*t2nj|TAJzF*}6<7mDfKf0FRfTD8#YKmX70i#Oy4)QY{6N31{BhacYIT_?uuCkJMgs%2qY7i;3jB7BFSvlOLCCOpu-rM-LYZu0d3AH?ox108BAZoMcaNbL2N9KG8UbIrIItgC3_p_yPXbsy5CKKK7C}aZH&^2`d~{&Y$3x+%PvlL8z)`!z`YmVW1LU@n)W!grqlcFk6ECm*YpTSDfoig~F&i>L8}PekD$4tA)jpSCey7xT4WKOMa+djYU4FcVJCQteX-If2cTk)%BK^Z?!V@`{7Q6&XnfDLXjS%kFhmd795CNX(u3eezsIDOo_da}$qB7#yB@%_8$pLFm4I!5{M$oAQ*tAdGO@<=$bUMz*?IdMUCXsU55`}Y`y<HoP_NGN$zQ7K*cm96sk7U3XFQ~Ore$1jD!RAHCA0TQ46Ip2?IVkM<ZkjcemVvj`)`ICnaGt^FLu=|n{w4J-@J6G>@<$&)SZ65jN8OVjyus%KP~i|RCa}bCdyB0J@iW&|&_Q=PrmFvPnIegUS!31+dsU4y<Dx&U#da1ckT6n;*Z3?{ET{1JVm6q2By-Md7@|2!Y}ae29Rn$F>mjFk5W?!&aSs;p;tH$?*M&ffQtYGt+Qgne%e3Z?DyAZ}A0jZo^du04)%gyz3oj`8fyvQOLsC55&Zg+$<B;_iDB}#%bJ->~572wmEhZojEm~?ozzY_<7W)!I{jXRrInKf>P%X^Ips|expJX~_)D*GrZo;$2^^ffsuM5k)q|$>ra1i_G22uA@5EQb4P>+%M`icIbAbT~qPf|bw+rftCCUPAn4c=&Qu%{5rhL6mim05T*d51iA29nlkg30H)^v--{OHvk!V8U0tZ~+ccjvwzCOXwyGbHTBRcl@j-5yi=1#V)+I`wy1Y;)o(&;WpbTgj~Llu}rb?0I(C}6ZW%L3-R*hb$)6xGnl_}bhU;FHGXh{zEo$C$0ivdNNmNK#3TGwhWb-)e9K&>{W$Wp2rQsw0N`l@79=iG0!gHmu9BI~&O_B?+mxbY1fhUo^k%ouD9qZ<DJ3g@u36dukRqV%CB88WGCtkWvZX^vs`%N31mT{&0CQ{ZgqWU(9YF-U5NO~ZA;LZ2bP1bA*vbJwS+4}WJq~i^aWG3*4auw4Z$%`Vf?%@Sn|3Q}5BOytYb9oWB=obf6LbA(bgPiIqc;4pntyJWatToFMU_KJqI)QBy-%z5h=6v)(T3`=B|))=I^Ix6Is^STkV?_rmh(7BZe=$kZC*Ya^P*#;GZydR>ZFjq6&JN2*P@+g%~L|$*cNd4NtCq|%5m`4w-UkNdc-2FjpPeFH7t1A5xxe<w%vG<WUIvXw?H05i_#$jlQz?BM*UbwBgXYI|MNw#7_J-L<!LDlnsw@-W7<ZJt~>kCKF2*9npYjshj+hDQqOJ?NR_9?Qf1t1xNQTIZM7eTewQR?fO_VTLp~p8)B<o_cu;y(o&ZuIC%EA%G8d{PP@<QJ3-vD*N#TKJ8k4)@XF6<wa08ZcpqIixE<QS98_EE{wT4N}x{2oS6mvZ`vsKC0romTM1qV6_t4g_oG(1zX!@<H)$hHBeAVXH#&193)DdSOHAF2;RuS~5KoZE=m?TC?8P@jM9s@bi3k%(uSiH6IXtoTaR`?=oiLF;cu>oumlqC+Qu`8vG=S0Oj;3r*9y3C|&*#xEK2)Sez^_Mvev8f^w%bYuyM5^`Pmp(_c=Xfiea%a3^G8(g`DH9M%fbR6yG9Aw>mRQWLXE4#i-&_7}b%!rE7aQGI<{(MLmPx_*_W5UMFs@I_`h3|b#nZGB)RqT_NuH9b52*guHW=XlJGOOe~0?O=~wtoH*2F6!Y;LdeGgtDa~q|Qkavc4$!2|56GU>EH{pVJ!<Qjp9^mC6n`HsyOThqWTyLWp1r?7opj;U=gq@sacBXgFCP?2O{3=i7k}c!z^Z%#hOz_`u~b7dFUEI!~c-;FAmXY=fBPX)LG2tyE3|`vSjMFlf?h^5_}y=XrWvp>&-a`&Oo=#f0^mqhU{8f@?KJpkyDjp8D7zpY#J``^luR)Cb0=$o1~0_2hCvfen6w(5~R@r}TsBl72X6JsEv(4)1sY`9kOs5n^65tuLrD5cs&90oi|NL+c`S0GPnJ@`1uaGFw5JNny}m92MyEZLxXZkE#=;yZH<-H*_hC0GKQNI?IZr{SM}aQ-F`xOgrIwkBD;JOsr%#DT4`GIX-Wg?^A08X2Sk|?dUwKv8ckUQgV7LbuUCG*3-?5z*IU(LHD<Z#+~uP`NuuO#X?5M<Au@k3AgG#513g_b$MF0LCxfGvObTx)v#A<z*J_r=0WAmkVB@1;>j$uATLXgEH-t!lmQ&|<BpT@05s6}j((5{H>7-fzcoU71KC=yBpUgLm;Ws8*`^qONG`TCdElHN;S+YC!XlTj#t7Eik;)Lh9tPP|kCj&E3=j=@hohQ@u#%jbiN`C#4%!c~pmxVqpU<5y(eebxF6D3s(4x;{O|>ledy^k)8LY~&gB9R7sd8vZ>K7|ZRiuppV%H5o#1t_kwV35{gC4vhVg1r2We6q?+cgC)y<ZT>b=!G<0#`s>3zX>VFmiPQ^5U9B<dz}4@((a3=k&~&0dd=amv>#UCGX;bBM#0vLHFom6>rtdK(+g99idQ939g3C<DFmq%_{TKMA1c-L{LW}8p-^NX!y=XKPVkl^<B0b{%L>jk|jraP}KJW9%+j_bAF|RUVuvs_#7z+0M6&Aq{VlF*Q~jE%37KwUnBNX`wLh8QUbd20Czca?Pc>Dfvr}YI}ZsfgDqM(Ge8TlaLRPVCf8tJDvJvx>!LzXJpknVKu@$S;<D<h1<$DS!p%sod%2gXw<q_8pkg{ClvOX|*f1<}S)&$dmcs=Lx02;t0TkWz5#RN<klk{P{h(wnE<FCilDL1cI!qBYxazh%HbjCm@Q@5d!dfsw^#`S+ctw%D1xbgE^)uld9ikj$F4{)=KqFJ!NM$I_b1x2uhD*eB)0EQCL}o2<Ep;maP%0|l>y5pfb;7|S4bjT`XWQ4ZOotD>4HX)oT<Q$3VAI6{jW~ZPAR)q++?tKC%w`pRrDaix9%s5!o-&OdTt=il{BP0nx6$}?GP?9+Tv_K^3iS4)PSnf@ibK#t#KyGvDn3x#UkoLJLiOgf!;X-MFbL@hQg+gndb3(Gr1ncW*u0->Dqv*Ih=<xsCp^TKHTPS=d9ix$HWAODe(`8AK1>UpHHo=zZY{>hq=RaAl6Ji?su0h*{8@H=O2(KNA6EPnc#U_xB@Ak*xUen?(a7{dmM4SsgnNWWwQ>>o%=wW~Rqgi?Kp_GNGZxEEcotoGaaTY|eo9GTC=oZPE6^$5=$Efu*ENxZ!=3aqb`Un|(K%EtjoJ;Yi?E@@%<*$cZ#5>;4i>yS+mdi0x)LpSrtcUDRhdLws%24*3O)3ZKvDy~*!_w{wAa_CF-!vVs_E<a{Y}YDb5!d1Iakfk+p``UwoYEj{K^8Q6dh;@ljA&91Requ4N0y<VuTNPVQ_Tq$apiW3Q%PPXK~Dv3cMGIoQ0%&!(YJ68}N8i#~146GGns*U;S7F%+uT5jYmIfgB)Df>2Z11<9Ev@^a`MY=>Qpubf<F`!#sc~v3l}{bn9E*NwW|y8&8!B_F_$q_EA<_`ZRG#R3aktMgKhAq{@;I8R@N!_;lumdLf^43k*3Pr1%YL?s5d4(bC~`aF3uq6Vuh~R<+sm=uKUlmY9o|S;#(k!=8k;fwIohY#YFP;gK2ShYv>0XQq5ZrgJCvG7H0wHe$t+vl^XL9$vyYI8c&8ZP;g5Ls>i%Vd7aFd1|CHHtx?0IzA1qP228y-h<!gJ2bh^10WhJbG44Q8A`+cf<&|=N@Kqt=9|Sv(p$rud=#aR+c0v=N^yPeVdrR|Z0Enl`=zjyH>{#j`<2pv@ePgt*|(pb^L*OqP-MZEA7vQ%ey;FvJXz<x{iM*tfG^Nt78b%|fz!`4BPd{iB%EYq*+ec@YtmdSDJ%4c|K(sKx-+0C?G_(YnzhdW4D`gz8A=5goQwG5BfFX39D=P$0A^jXEH8TF!f^3Htx=2w2f&WfyzsH~uGOePTe%lFnG(&0;751X<dL^vbMisZTF~d&$t1S$2I9{wLX!joP{Du^vc5S)YACMyAWQei;xH`XgW<HL>vp+)VMa*-f{6wuzGjdc0@+k?inFIGp2sicl2<g)k|@@Ip->MA9$_Vs)Qp<8NFw!ej;3^6fg_PDwTeboeR)dUlZ=o#kfP!gIB|FrA}s%f6iWZIvf{D%REDEP1)Ub#V}lBd{odIup@|kuwbOlTDZna`2CXr>kWbsO=sbTx8{eLTOGQx%QfNDzk2*M`xC}RVk}nPhKz$Mg7Jw&PH`H&*iIHxu9n^EKD)SAV&Sc*(mb$m^pEMFFAs+WB8iuzuBwnm^flYAojna`*uo{R44>=f=%@D=}p;fC^;~N!pQbKvuS-Ksvq`M@_GW|#Ll7Xc;1tKu2k_$wQk>n4tSn%H2<6X`cy0IsQ*fP|%7oQOE&*F^mj5LAFX;~Cck-$7pX0UM$YHs$clr&DU+9M3^<yP?Suv{F6F~!y==wum^tj!CTbN;PH<mClAGj>EIQ0p^jeh1nOBXF?;CKlu|VUVlLFhJ^5e(emFQv;wy88L0LkXL8m%W@5%kyZ#uF)CC+oNk|Y)xIelsIr6nfGB0wVj~Sz&>QeT;PqFbgaa|<noBO_OC=-T^U;3=5PNlWmw*J3QeQXWoUyjd6F@qJ@UGDag)IDX;^z=n7Gg-|6<6RVS2T-L3Ws%zclzO#7w)Haim7)K?u$Rr7$*CF@>shjKXd|9{ppypS%liDZ7=J>v&OKkkli43veQr?(e+%AQ1oBGrgAE?g)UQe)V}Kho>)mbJ07Ksz+;w~U5#a8QRnOW5$kL3?JY8zIbtlK=zYE`t<W4Lbs$Pw7jN4kBrtTblVs!*D^8<FvQ-&@yu3oM4I)jai#16Z5@(GwiFTpTJvI?;Kvo6&>aRKyDukxEWv_{6GoBOUw1UXU;sDlg&qyCN^vyMTJ<vlpHv;z+1IC?h80Q>o7Zhq<lA3C-lqBw&aFrzzu5I>zUh=1T2w#U&oLRDMZiGk~cAVsz0lo6?XRms05iL4CunutvQJ5sf`HD{feb4dJ)S82OK@Ln(bF6bvd54<8HGM423F4nNZrod4>0N2#7iW|Sp$|O$cqXV<9UvUS`&3w)ARWK_zpo-IZ(lFbJZjvdK$LTo7vQNI;!wRvRL>xae#X5fJbZ^;t^BGrt^?+35<ttBoV+;lFd^$^vQb9>2k3)rOjKJNTm3NaOY}by*49Lxsqt>HFsT)`rR`1${m~_VSvM85!|^pJ_oqbR*e!-tUqpH+Y9t_L{G;|yQ4b6Tn1q~oDIlBh(k?|_2bZiO5@EN>YS+;hN4Aw%@<BTVc_yQ(omsnt#V99D-->s8NdI_069mL9CVLa)UL@Tc;j1B|j}DG;ql}|qc|FqLjUuoRtH-+7iKN`tsV6-P`eAa{jRRGO?pF*s8_O<o2WL-JNOoM(jLGI`LL(dWA&JD-fYvqfRo@k^u(37dPzNC32vk{J1MnA&ghN^Aq$XiD8x!h+!2c*K#>IlZ>MEFIFeiZk^tO;+HgPeBxDAF4@!7F?w^3_kxAgNAP|mledTE?bU*FBg6wrm!6K3NKGj7p6$wSZBcA+!rfQ+3<EC$Jum?q59AgppBvPG+QkM<ss7g-XJvdtyOXcxAd&dwYL%+A*|KGz_0_1{cXvV%ssvA&@g+h1ohAJ4>avjgUhZ&|}*weNqZ$@WVVKjd46#VkZGEV=O_t6qYVnNf@{Cz@2Ut5Jv#n>X|XnfPbJ8!6XtAoW!Z%|nGoU`Gb&isb{vaFXJ!?r8m`bWGVOJ9SR^OV(>T8DT6q3GeP>ys@IyO6N7}|2W~qJA2mQraVuXB92^W3NSiiCC(?p3-UgcOM+QkP`OaRChd&PycG9@!(`NTMJ`?!;1bBa=>y<lHzqr7BY5v#L{eKKN!Q6W7(XE&ceCI&t7H<L$wXE_VI6OI4)k8nnv9uzlp2h9q60IDz$;Xm*4=UXxrH#2_12q2S}yWFZQq!FlPGFZ-^rt&s!{e2yjMKQGClz}6!J~QUhN6^MN1hQ;LAF1EG_@P(p0E>)#c6P=c13*vtMeNV1B8FCaU>7#L<soSuhTBP{6P*p9pTUmLvv9_?F-Cth7#>*Gc8**)##SwPr_g^abssnaHdk6W-CGAG(TZu-m_g$6(aNycG!`|K*EYJ78v=%yoZFAe)wOikUD}*l^3IF?Sx9nnB&V8i0wEWxP}KtnqgpN@^HyKc52=K2VF|Gmn3_OZ+}rM#<G=ekZiyC7!gBT3a-PuQW}*$t-9AF4pQ5?pj0@f_ZyzEXq2RnS!m4*qZq|0*Nc^v_8Bh{G<Ou;;@#wo$PiFEXXN66#?VuxeCF?>kP^-TGG6#Igo%NC%7?&rI!$v^Q3ZXS1_p|DJEA1ql<G3<VJqsA5Ie9M;w!ab>vCVsUGB}k9<RY1ffn*=XQB)K&20ypmeJ5=fP<ih{ow2a=!7J!MzB>oU8R!mkxQoRji8Er{UC_8eN{HkR0TGfi*xv5ck)l`3bA;#se^G!j_?hliQdB=HtIRJ(lyKLaTS87OD^H;Om59^^7Viwgqe$!mv5jziCZBC&+c@B#)<sfO>+@eqKQ42(5qt(+QDXCoS&`&Zy1d_Ht9R2B5fny-hHadQ4Mdw_EE4SC-~w9Y~NZ{|eMm%-t|-8KbyNKaY7dTo4e!z8^p{xKdDs;MTb&xy<dEqG(xgu5J-nq0c0S&exU=Xl$1RNh2ZLN7|LaRnoRT@y6%=8)R1TrjFs^G$Sgz^ws&dhLEaqmu6}`i)mXuK^GV;E^lpi0(&pqqG>Q|WKOB}g%=U^Xp_(7VP0~aG`CQ}kK6Bnj)5s3P(6Ee8xJ&|0{l9ucD?|K(vaKZK|0RMsX9L~aEGfQC0<QYv=77dWHqZAlM^&Z=%^>XrS-lu2+s@)haGtfmCxY_pix(sR@R>uSGk)c9BSVl%9$TaA-qcCP}r8UtVV{DN!O0zxn2wT28@%YOkY#!pF|nxaDabSIyN<JYU0an{2O6&rFv&_3$_=yl?`!B6_vYDC`grqU>a<H?#RmU^Bz@Vwi|YpbXjVm8S`WF>^~yzYLMft7<{NO;uNHazhp5Ik(>v1K6hZ#x&7!Vx6#Xu2C3j1{)*AI|I5~Ifbud<pRxoD?m%~)hsyhfC9%R@%eiXiu=Vr%s{}h2!F~u-+VfIWVBbd^8~9>&JF{QS7*bU1TG=hUVL<ts!gf@MlzHqw(av)Kl?8>i3T4t|YxBhuvLhaqHIt|DC=8>e-Bb8&q4O9VHJXY^ef?sa{PhT5agLNNFF!Kxtqe$xFyLZ$i?O_AepLW;Jp5Efu*%iuu4rqw<;n!}eRmI8ZgKdqZ<egPV9EY5gR!L9=J-G&8<t4>A6dh7Yi4X&DVT(eXe-VhTpwA~p7xs1h_t-#)ff0v>1VloL3T&ed&4AhC=AbNMHm~~2E~W|Pb-N$hBSnm2T|Dd`bE<conE;e8-;IO-A2TW=B5K+NGEM0J6!6)eB3e>k@udpR|`N_>VW1BrTV#2(VNoUd}&K;u9kU+ZpWi2BtaY~T{v8q9_$pPcjuwlogK$Z;}4?Wb!w7LsZQf!rvVu!{A?&afxDypt!21x6&Pq!Z$2*wL&J>vE>@gJOG~CcN(ugdV8mc)FWL<l1oB8*jA&~Dml?~wev|=B+(fo<JDx_}I0$@Xdt~DZwFD2pc1SqdXegGXZ&fmoc;NIc!JLm!xF3Fo6UKB%#Q#vUqeH2p9v%0ZqTafZiV4Bzl{2f?k3+shg-9?*R~N~o;%sG-_Wnz5=25bZ??Apg(1g&bGh?8tkvXt(gp$vK4JSeBLaZn{V(K;mmx#qxkoCccF0)5FzVizBIO$M-BUWEC-G40oki3go`1BnhNhi~{E5>wuXpZ2;5&m9m1f;q~@YtZ|jPbQFYk$LR(3Ai^(*rd3Kp8kf(dqV?2n|Z%67;g!HM`}Q-=X7uNtsE8RkWX`2-s#l`K%Arn%gh>R_O@U&3O6|zRjTJMuv7(u=qBJFN}~SA{uF0p?S>Q<YLY>UiT~PomvtRk|ap?Tg|i}L=z5gP1pIj)Hf5wluY3rL?W>z)0W^Crp>CnTG(Yi;0X9#j<3zxV~>Up-D*=p2=n)iotsIpXmf#g@G^zSX4G^qAt`2KDXoFYHtN7<YsWQq;vB}vujVeA6H&7^1r2;7=*^(NudL&a`<-Khhk75XE|RT*+*cD@o{Kxdpk_^!0D%f)+s~%#Ah_*gYjPM|Vj1V8%yKM<$ad|a#melj(tdXsyD|$W4kSbfwDwIsz+}@x5xV%nL>)<<E|@~OQpM(WE-Z3^q;)7fHC};U&IjJ+fkWHip0`$i-zC142E_(v_U7#s^S^Gz*t5b^jpi-|xB|ldmZA`2ca{2*z-{^I^Lh7^(0TXusCPtZ{M11@4=c2mc{<;NXGYFidKkr{VaQZdIwH1;VWBMIr<Umq@9^)REf<1#Ne=bXtjcUTW}%2DTvBqNtxaxYhdqa~Fj7-X=d!}Vy+sRnX%MO0?VE5xcupK>3-Abj-Xip>mmZ47bE50A_(!7cX8SOOg?HoFhzF2KTxqm#rlO=vpcnr{HDr8)?9|$#IfNBrH6DWd0K-~JOU-Z6w5pvB&#!Q(e=GDLPA$72duz~HqxG)VJfFyMm`6%jMO@DC!bv)k-7aQ^Y4v_}5k{2Pn(pL)!eO5-3$tC1>Cj7m`4R$xkZJ{{s_I<*kc)^6?<H{uG8nmmYcK?Xg~4xs(FA(!VeldILVhL4676QRxaE&LGlEEb%$U~E@!lpNHh5X&8x^#KQxIN*|8}}9QFz4{jsKn!t96^~-6WFG+%>p<E`Ch5G?M(|5ldLkl}MMvH-xY%amMyx>rBNs&LP0mp7Jtd+lVd1Z(-J!MXqJb8YyfX4gRo<i@9TEK3jG|%rHP4xR^T})W;7X&>C{c7i`EJ2iVY;yY;8F3fEYgUBBA$A#BgB=a^dA)#Y&m#WGKC=}D~`Gxa4~Pl(az2bX&fqoYs%!3or7J`yFobK3Ab5?X2eMRosvmF6K5B8diw)JZKv{P&o+SbW;>@QXt&0Hs1wR3J1s+W@;SP9-nVD)m@T>jX;eM_Qcm1DNUL=!4(nDB<caG>8J$RzcnYzaRUygI7<IW=J^s)$h3F*qw*<l2K@~nTDz?4L%X%Ar_>4=q-By<UR|rxR-BmqZo(hpBE7D@uP-9KkZ~j2R<(-JS6KR2*$K+FRtun6Q9Qv2w$hRXo}P9nPJ*wMIfl7&HYK*|FN;)e*3(D37yO50)m^0oyHu;#n>5i&_J<LlpsrJI08x^kWa;Nr~?sR-YYBs)&fSP48Kcs+~4XHfn{phiZzJI)S+%DCHzb?WHAz(%>CeWu^vN9xhlx1Bf655{`L+x)CyLTJsHWBvMNdz`wW^r@{$(z@V{GHaXG7onE#`0jg1v$*o`@FNx)R&#XU<bs^A2Bbeq1!9du}ur=qkv+}-D1z=p9xPgSPx7!J)97~e9VeWh_iCs~-B=WEn@T73xXv?-o8(Bd%i5)NRntl2~s^M{!rl~KC2jcf&q@2m79x;g$@{OaCI(o>irA8TIU_5+EcC&7a925b-vqZ(pE<j){o$4LK3-ro5OZ*CTZouw`8`6Q0`MQR<j*!lvQ!ElNdZ`$hG^20-R0=r;u?mkvWh8vvP>1r;d(|vmuI1t`hgHiPSUwx#d#y^0(g^K|gFabl?f5%=<Lchx~5zI4t#K?B`ttn@R<%LgaLsx%(?1{%7G@npK2R*K7N=%YRFX^I}p+$8pBq&uLv3x{2JA5nuY$93`9Sd3yuqR^26L9Eg^1_s^{bWhvDmWU4wiRk#aUT?ERk56x3F}ju4hiI_u1^#hs=8wPIx$L=mx?a4A}XFq#2AJ#rXGBz5IL=ddpIE@_3i^nZg6~z$1E2cn^l-e`4|=5Jre}#J!zzRefS)i8jwI{4j?KQD&j-Y$RT9Yq!___QlJUV+(`oO5*mb(<X@l`y@F<_&HH2buvo(<L9%EHRLC%^bHCY`HlyzYZj5eCG=@JTZ`;mjxP=VmHVR4$i+y(u6iQ}7$2U!olU}Pq!0Y5ih1BqYE;%qU0pM}45Rghz*M#9?x3Lq`z6v{s8`;&|{iL-0x`NqT1w!%vmFt5_at2fIHioCvjT8wcVnjWRd~is@zeY^vbKz?N^1(RVBonxEN>=YpQ(mC|ZdLU%@{#~((ByDTP}=F2=Dk0(mkS-%$ND;z#D0Tfz)qv%a1vMDQIf|Gu}UDqUfUzlP+ZG1-FG=5e@)I4QrVOpT2zIVY~m@Kq!|QcL*Yn_?_7HTFi&np1i+c$3@-?J1fa2Mp>qZNqVrneJr}M;gA~Xdm@<>0MAK&%Ia07TDM-}Zgf7!YUfO^;+{{m4p>GQW09_wfNM#gSwCqAlc`~+i>7s$YLr)_?@f{$K(F73c(WEkM>kdxh69kc{g8}m)W7K)WmD%S<8}#jaLVj}?xy!A?qZRb~>bcPij#d}3>IHQ*K<T^x@d#ooa+l#H1@rAW#6V)EPQ#w5$gm;d>35RZ)FaqHvdGm~4R_pz-0+|J%W1`n>FS$CA%SGu>#^r&JK_Ya%-sCqKYFbt-q$m?3>v5!KlQ!B_mZ&Y(d2C*U?DLbz57vh2%D0ats59@z5A8x7vcN1=S3#R{q+@XVnYOM8)gtlKz!`o>OtDA^AA{bp!JJmcGF8$3GY5lhs@yb4yHw8GmXeD!xd#cY0YnnQ5(<3{`sR-1b^TTP<%TA&UoQe1Czo2PMZW9Phg<+P-I?8;cUEgW_o?jrgJiBZdDw#^YEHx0)D~yV8l8D-wvsE3huNtB*sp1xeJ)(`wZXAhj>dm06IX7Y%IXM;28Yr{Lk`z6$Wj0RV=6Zl7Bq{MSie1W+mFM5J^x%4pNlGvsIEQFrm^+NyE~G_&~XErTKsX8yv-iw~8~1a|9?!YY{#Y+-5zMRsQ63)fMWYTJ->r?>hX@Px{asQAPp-=Y*sb$cSIRpXogkoB>I`tHIGo{Z}p4)KFf;TA&)1bi#Y;tN+;}wa_HCH4>UogMVg0eSRlbWvT~=shsOFh-h*b@Sx_5gOKFrKc{|39-!kXv#G5iJ|f%ZM%M>Mlw+(VEf@k?D$<zIey0nYN9xs~i=LmPMYE*R4*US7)8VG$!oL4+jMimZmBgw#Bg3NgUo?b(5T7w<ZK`e;JPo_6_~5d2vo)`agoHUB0+Xr_is$-VOJDNDfC?d*tLf5K>ReVKDkE844UkK$%fddxoK`E4F-T($(W_<B4ZIP?MP_aOB4J{IZM4Jl)d3cXDkoyE2}xwPH4lq+VTHj(8(D(!+DR!_E%0bjy>UOkOX`4a5jm{Siy{kUri7`E<0lbmE`i(96IrN11XG&H@3a+J4`x)X2BUKrpj(0Pu4u5e7RGSIQ>p<dhR>;Gi)hkBbY#>8{ZR=QX|=d(v%5uB6MJ-^s*v#AaEu#|aWgh)l(u(QrRq<3LKO%-Tm;HV-=8cc#oRv+3Ke(e4Q_llExlXSeI+DMHe(l9ri=_y=I7EPAj@NevX2Z2L0_EB1LpImqLGHeP9-h0Vi{sL{GTm4ctMXhByL#fLmMU<0(^IZjf^l$o%!GbPjo#2zX=3F6SVy}#VLbutGv@yUca==2O!f$E$x}pP-whv$&qDgMY1Ql8sOHNTaHWHy+&l5*)K%}sVo+zZ!V5bstQC?Y^5+37R&*F805By2Nz>+9v7)J6?^D{K}UTZfFM12HI>F8B1y!m@DHy0W#Pe5j}i+<&oQoy=v!OEJQ};v?3pIT8Cg3@kec?HQf9cbV%!-M1}9?dFtLZ*1Hur&VlwO&8(DxAO}B}<ktUG3pOoff-d1?{4T+Ji^XQc(e@M~vU7J7R!Q>>FJ!D&N!kV=9lz^Z!0(JtUPXDf;kLM@OLcRV`e0S^^E)3MnwK4YqQ#c*1#kUPTQWelB6?^kfDP^o9>y5KCMcE_rg+YI3l(ua_)Hx9G4H5qk#^9u8&Jc5;<GDhy_ydEu`I5%}>Su6Gf?WH^xqzO`7*9KP!lJpsyV2?p4BUYaA?dY-Yz-q!<a`C3nDHlu3<gQh!6VG~Apl9-gwWi^oH}3&g~^1TAp+YY_!CEinb#DUC2l6hDUMX(?l63a#_}J;!Gr+ai6ZnH(fo>GpI3qEKzI$InJ304j*A1aL=Nu}J>Am(w<{KGpB?>l(;GFWnzAG?YD1Dk*4~dKi2X1I_z>lPRR~k+_BBtem!ftJYg7#YO=X@1SYt%b_<%1vCRPHMn(@r`0yz^g!fH2Lc6VExkLj#Oalugr=NfN$_X}^wyg>H;n5i=t$Q`@YoyKudcl)L5!R<ST4^guh<?62CjwRd*XhQiu6S^#OSBu`E{_FCykKYe(=wa(i;}Dozi6^t_SI^YGjdMJ~_cj`c_fxMWT3js<A+1UW$0d!v==UJ4X}GQ}>$sih%3`Dj`cG`v*qxWXx*%nex`6?WE2m0M#F&1q&at~DKZ0BPV|$Sr0YkF;Qlz=Vp}^{RD6(rPggYu<Dr8YI7Y2)sx^e^Vj!E0h!Fa|m-7duxa;b}8`HS3ZXl77Ku#7<sD*%*5@gU$1s3^o9#aU7Y$uufzmxv0~@!itLzfy*)ROH~o9D#8L8<YaKKD<-VVIYORG4dRIZB8DB&w4bK>}zv6BF%;q-QBIC*&iIS<~noMS5%e{l6fYWOuL*n_(yB`L9z)%>A^|E_8AD=qwH;m)8D1jn(Hh!7E_183Jd;CO)Pxr22y+&7)#-$Q-Nm$2rw0v`9Z)_WaqlyF49mJ=L<w9mda?0oa*e5Ec9oFqBq}c!KOf3hFQj!5v-<|B#EL?T948QG1gx@=mCUy!Y7EWGTtK|hl@01r2XPmmzk)BRthCKQp3?zU`z{0Vv4eI5+UVc-haw5)b%1)0H3h{jLThQA(|ka*e8gL80M*y)zqW$#4b^-n<}h}5OQ(ls|sI+ujh#&2Mh~BeE6J{FKqczLx>C3&;+wljqqrg!c*)Ew4-nG)#XyR<2xKg3>M4Af0szn3~y<}bxkiGV_4_#wMY9_x$<z5hfW~_L0J~dHi>0UxH=y!z`U}BPTT0TL5$<6#&jf*fT+_Li_jaU;eCh;QVW;Ks^$MX<$yU=D=$67tJhrhw@jk_PM`qaPi_CXIUvN>Mp~-)QTw`1C!{2I8T9lpiRm&Vm-BUl*NiB1bSZI6^IQtKB^>^&X$bGv6LpVB>bs+>HhlCn@JH>Y+kKWXcIybG_biQ<j(LDhkzxVV2b?6@6`y68K*uHSZby+Q;{N@3IvbZYVs6RQ#lk$22XV9o*Kg%^aCdog{s~^DVQ1!C74=Yf*!;sMP@^j&1Wc=bLUP9EL3Wz20VLr}+b|j^xgBa%TgO$YV>H%MAMGpoK|dluuU8N*Y4z?|CZgTkCD1bNf)8A#x23~FkOt|JXA4_EK~ifv<BAeU;DS>7$Cf&WQ^@ipZ$`ICx18)IX@EUu&-si0nsuL+ADj>_X)`H-L0oeg`-4k>8DzFw-h+Y*A8;RH+Du_%z}Lu2vT0@o)uc>hga#ZN4U0LBTf9E##-0$xuY71P)(Q_UQb@KbS#Ny1^u+k&?c(#!fWLFRpqPSJ|Lc7>N^&<U^Nekzb-R_z{PG4JW*esl$#<0c=>)n?YG(Ude3KtbW<JLrr3|(Q2eY~4i3($xV%5fj--Y7<kk0FeB2+9}laBC{XEGZJUEdyG%$^5QpN-4Ym4qO7wUws)xYp|M-yH<|0BZ)h_632dgK|?Z%pD19(W2mQ3|u4o{w(2wI(MW`aPlGNL27k1DlDCB0N#`3bXXj|%xPt<Nv0m(#v-PuNQjzC>4ZSS(CI<v^hUikcyLV^$pIWnNri!Mg$K<v3ZkNrJ2VE*G`-y4*12@$G^W6bPD+!&6N{8Uo29^#yMsc(%9D6Z8USUu1F!T}!;WIt^vn%XBtrk~pOt884y}X&C#w8#Xg9Kz`wOT<ia*DnWWq_q+h$zaLj#H?RW>)|9f{STxA-|%>|pkKh9{N$io@&}V-PEz7jQp}1^exL#Vk-C6%@Voqopm{t6nUHzy99hyp8fo<VxW6?mPASqNF-rw4f3f{DUhnEX4}h2d1wYy8o=*;}WU8hXkZi*8~qcu}*?%t!$X3fh4;WD!%Pe??>;1Clh&)Y(DIfj$=yTLuKsTmyqBr#kT|%S{Ydwjjc1+KU`HvL}6_*+VpWjK`L63H&nBxicE>4WDw9K97gW|Re&2&#Zv(A{=Y>GX&n6k&8QfIzMS`E-r=~o`gb)jQ~w;X9L5nlGv$*#Ucwxf2uE$mU0&m(F^c<D5^ZcUsC%bSQtxT3Hig&Txhi!H6l_9-<$oR|K|8jS+qaLzkF3x&iYPIC84~yeCoND}fIFL0P117(rkiB3UzwOtAIZ_G)SleJV3cY#^(8GyV}n;Sy0g8oaYrSOtRw>1{4%KdP)-gUd0JzJw64*Ix_ITPC!TUS)xDTWM`3GtV8@NLq1R?oU#*3V_j}PZvO_Rph#<k+r*#j28ad1+0|C|XrW__5*Pm;#i{1`<VTi%y-?7Kid1zx(1^N*sYG}DZfP#3U!1qruOei8yyF8F&mMu!38<X?v3veDkac9dw!{>D>WX;ckNWnWmx(A*q9G50$<i+TR0MMo>xCD*h6!(Wa9A|HYoV>u!Z6av8RIrggrvq1xM&%k6eMbm)1jnustKy#j?!%ZJ+S`U5Qqw1U#i$v6-_vT0rF#`2B|kT8ilN3eJ%od}d5x;{{xI_+#nk-0%s%q%?t}ADgcpk^Xt=LV&san%$ZtNZW~v)3zgiikTN!2G84@XO;WLzvM)M#d@nN(a<^9a13dKyS9y0NVl#H+o!H0iLX!0UEQN#VnFqFmK3{(Yo-zK!FLE=gUzXb*@mRKx?#2lQl;)!G{tIC3e=2q|sDG4ejr;8-uwbV^*L%x(Tzw9d2%Sb=Zc*I@6fiDsKWhJj<)7QEW9bxO5u{uu-<2*<P7<&6A{0DkO!zzY2kng^T3J2ZcV?Zu7X*KQCds{z7p<&iPBOTH5ivlazG2(sW&*ZVVhEE8HK{*+HJ-n5)hKEtOJfTh+#gd2_N4UPz&{dz+aPKLu;l)~6Jc3rD2O9WHharg5xeLClzR<%j?5HhL6P!<@HgEE;Im%pvXKAz(rt$G{$l)NQtD;HK*Y3`w3Y1c!_eZ<GQ-?xjy48??B9L)a)YD#E7+A!QbKcPUJryq@Ie}XC)sFkhF}<N5F1%r46d6V6m$`vOF^d=4#*xjOCZco;x#DJ9u`L;n{4xHXtjeQa?NYLf0~+X%#oE9%|Md7P(VrAZVu<tlbAn!5j8>y@M*I-_7GYUY%&Og}i$B)8nEj-th+9}>{Tr7}iQi;zzkb{gLVK}YYD-wYbeDi&BLWs8ga^E}6Xy-c{J)H1PmjAPCIoajjCWnkT(#}A(!mjqu__+fR}u(J$Khp@l>3ZC6r5(?d1w#&{8NM0jB?g$yQ2(VFrnx&gR*>4q6SO?PxA6Kr{$p(&|KOzXp#aFw<KKX(d1&9^CI~3YlDOkfCURCj{@5hu+}~-t^F|P+KVOLcyJ%Hha0+1)2v8MT*QmvIm9!Vj-ulfT~;DX4kjyhGBrCFE8%736es)33Pqu@;IR)v8)PyqE9KZ`*ApeN>Sal|j~185n)!@5ba6D00<6e_B=8M8xDs>w0<PHnlB)q1v)A>xarCy2K5}Io0Hjcz!TrNoU6f4_Ix7G|^tHKn*!9H&dldFgwsKvE8<aq3<=zWNJZbQEYqHas2%V1Ob7G?=)?Qw3WGj|s8D=XX_F1?abYm}tXpjjh**$c}ot8<Jp{`)l$g0|(tBB@FlaGe^rC-Kor7GJS<^Oho{=|NC?pMrR;m$Khl%tC437fhd)QYPUoirU17?Bc5XdbZOob|_f;ZC&)dV-K);kK+FU6s6&Jv@^qqX8lXE_%8)OdBVPWJHyLi9--$OJC`9t0xQ2p34lavFZIA7IPO}z96lJ%|{b>mXl#wE36>hjnmBjZsO-leS(9rA6G72b2Rh)qUrV|zdVK4@>1U27mW8CS~724B(=TCfLTyGT`2QS%CH73qj$8?vA0n}TQz!Uaub<A%x^dxi=Hj9h&dyZ(vqD5)QEc{)enK?ZLO-3iU;`3caF>z*R7!`_Dn-U4XIci#cFnsFQ&bR*-<eh%a^SAQpl(`5oFCa%1&h+KAbWzwgrz3VY7C##9Zz?-T73sy$oz=tLH2z$0{xGccdJc5;dq1R{~d7ASfH1(brNp&ydLp=EPL1{ym!dhUHocCdoy-MVCrpbS!wvw=0+mg*g^HSfp#MEVLgBN-2=Vy7gGHNz)aNGYHg7#b`R$ZEP(-{&c}uf>->p$JwxS?(`gP{d&&34mvp(5)u@DQhi)5o}IkL!F*)CTB$OOp_^gy0sUUCpI<^no%U;%ZI%zz#*t&(w53o~3+r0TgG3Gqyh4$KG<Li5#r4je*@VOuq0tf7I1E<{u4{qo*U@VM*Rl}7j9^(EGh0XG1CqBVKJ)iec%pq*i^`+c1q-4*_I-LTn|y%E%(_wc1_;5iKO+lHe4CPP1MK!1oPOLCDI+KaFjS2i`-IYxxY_R~{4V@a2{McJtQXlUDc9zVI7HFnNriX<d)ZL<N9vUygJzq?FIbS?ykzF9nNEfg^rSpU&^%D(SCs$wSp1CI38=EItT{XdB|$X=KPzhiF32cM=^AO{Q4|WWf6>3;iGl8W>xjYuF}28SV2s9w;2EzrQx&4XN_M}ucxQ@b6Hhn*_CNn}4Ne|Xjt0K=f-l@JyZ626g_X{!u>>LKt7J`8Iu{^6Fp8Id6d5|BNc#T^6Y|C88CloIVFQ`bkCmD7Gc?FUx@j9DBrS*1R!hSg{davM2t6SPfBD1=G~X2~5!yS8cE~_Fxh*1&mL3EUa*ELFKDz6-_0g2Ny*>F8?uF<&QY5Ta9SS5VGJ<r^ouRpDnnrI5`-&=HjP@p4ioodSgY%{gtVA)qUNtCeiAG(}(!Vj?jOL8)Jcqpz-?0WbBKpJ?$u=Rw`Iz=JE8`46q-m+}Vz%(QO)@l4!8K}|7U+m!C}e6v>)FGz(8-ySIQp8DB>w<67T)k8F2mIuo&?O^;B)j0#B>b;)pk5*5~v*T3EE(dLjr+U6EWeUAZS8utcIvLo;QNYV+RJM2fTsrk0iti-Y|rlwV!dvTyKT2FWG!{2$LyS@lLLx;BVhjl4XsBJ*Qb_$q=<)ZX+QMni~PdpBax{YCF+g{g^wL>8UrY-fKt)nC$%4<`$kR4+Ke$y$EgS)qZ*Ir#B~Pc<)|t`T#5G{D{MNdcJ=hqc=cIvD@NL1xkR~QE4Y8yZs)hDvXpnTnNnuBcZ}t6;Ta?dIYHLyT5fRfIcT8+RcY2sGN?Xn5HR_R*jEivGJq!%(IGW>)d>TMz@4rHqc2o4Vftj>9cO{nsq$@LA2iLtt5=WqGz~c1(++yF;+<$xw7ck0Qh|ed218Kx8)4##=wz{U=6OOAf(P6OW;zzli1g+9_L0PgAdO{>jxea6EtsmeVq8?(d@YJTug#Qm*7-h*}Cf;w7Y9G6J&xCOx}$ciHpZVeSG6(aEcObybZFJCkNQj6N7XwmD5%O;y~LU@rvP<)20*0Sls^*E`|Xiw>p~C&3{n(EZZp(iuwVcTwLc%ODo{Zp97RUWCtFGvW|+~2vT#0CLrysMYvCG;QLbS&47k~<OROiXsg*Iu))}QEuJjP)kTgGB^jW0<^yxjVAgQATV<r(JmKCdt_B6uLU!!YUbExt8A-$*nC9Kl_OH{Oc$AS4<?b%lLR7*okLXjRk*HVW_sS1dIz)lI95d2zAF3Ps(mK5yO{g-lug>Wxtc|0ry_O+o*SSc3=x=*u+Mq(fV70rN=OYM@uR26ozhx_j1rxaxk?y*WJvAZ9bH_dzQg8Erb|FPzS0(>2qh<5Y?qn)Pkx?If((hIfr1A#Z2fL|mP=j4Gc=&>Nv$5ib93F=^HgQ%iB-Cv{4F$vEa3P`~zf^XlkxrDUJ-4bw&5V@CVNQ!zZn!Z=IzgwfjNPUAl%F*q@+|73{(}oniy?_tRn@)ITA=qo6B{;INB$48rzIF}p*b4Osg7^?htpv^ZqyE(S_o7)-0cDvyW;nOstn@?ieWE6J2IuZ(Tuvoy#}{QlX;a53jldnZbG5w$A2{wY@u~_avm`>WG$z=9o;n{9064PnRUK--eZdgKJ0}nh%0;CP4Qjoh=h@C#mu-<B*6<~A=Yq;WS8P(4t<D2;BXB1Ig81F21UhpxXVHl0&<e&ZMTJ-0ieDI{My0_0e=o0;0p_?@sD(~61S!h!2o<McY9dnP)p8=p%f7qIiQIy9f${FX<^ey@c<sKhfTK=OLul~ehQdt*X!8*J-QdP!Z=8iTWx7Lv$|@45xw}7+?)p*Fg@wS`VC=1T3AO3Gq*paWMta|(($kl(s6!lH|?$d`<TXsXGXUQuUGQkm=pT84jV3SYxu0kmjYw5WX=+Zz7G&_v3_kt-}T>&7f9dGxJjX{5gWTBKN>I-ewr_Gy1H@m^OA;^b41&&5iTO91MrmgVMVd0AMi#8qgiPxl9{-SoILIAeD5ZwUL8Q8I#Cr1&O$Y_WN@{J(tvo{3;pV<U=O@Vp7VJKo9u;Lispz`jkR#G74CG<m8!ZI1A^Xv4kDW)*eR^Je}nPF2Y<1vCl(3Jc)BVnwK*`OH`h4OEB8)}>&NmHFwb-nOp#M&t)uj}CvJd5xzDFzQ}68`(=QG+bbdW*82v~M&+0IjAytFJ$ICjHiL-SOH)u3!nE6z<j3{RQg_>OKlzqij7gA!1ob$t@e^-a0UmLiEl#QtG<Gp{)T|8{-EGvi#DTV*rk4g5zaKpp@-3EsRuR8%43v-u-Oph##pMF(E@S1$JwQa|F*Uhu&He9W?6ds}5koM#iS?6|LLjP{nfoWcWa**`~V~W^|8IkUEq2o12MnMp2I6Yz`$Q_!meG|r(&30gbr;~1D%K+6_g!cC9pqA=#lw#>lE=3B?`$dIOn^U2#^#~4@v7syf8S+&$R3F+61EGli-aGZ$*!l*W{rsRLR*o)WPu~CM5J066w6M-21|7_hJ0K!dOzZJLb&det=aP_p$ht#F17V;&*Mi<OW(#xb`*L1^19GD#*s@7q1!vkL&Q3$TE@ZCv{X+KSm+W~?Z7}=@oItBYoqNJqTlvZt>QUH*2F~BMgu=}P#hW(T({*(mkPmAzyyHk7wp0W6ubnOzP;J*omN9(RrLGmaUu6LseQ-uURU$3H@@2u$R({+#jCh<9*c?0%0X}Rn)6>K3s@B;6A%M_$h+x%C`OV-QPiOO#mR6a7%27DTFVn61gY)Ah?v#~c7q>AlfFW)?v??B@`rTybJ*h>4;@Gn)B7t(S(5g5`T-iLPT#elZ4cZ`^poX6kX^5cIj`Qj(+oNHec8Edhc&(eR;x=t69h^C^>7@k5wN}^v6bBT!sV5bZ8Dbg*QN)yLdPx0|FT??H*Ic=AsZY-)yrvap5T(<m(p7(?cCZSI>pPK<QYJ8S$0zJOumbdw3+y7QV2zZ^6Uv683jP`Q;zMJYPVW$6N{~0nOgM450a;1T;xPadMyyeDhQX^>kbABNJVngMo0>&KW$AL2BQl&n&$omzy+9Le->*@iUo$Y~$QE|w??~~0pes5fU+7m``PaD)<i_OJ>RF<NO&NUu`V%KtW4mGKDBNG`Z7+L9V&6ljyE4lyQ3iKqPd)-!<;Ys4kkl4{D~L|g);kpqh8}z_B})Q>67vQepTq;%buSzvouvwhF$TMgf$RUn`bi&kf|hzTZJ}%lSI%?q6cqj-q^@!FvGJhe?D}cH|HZ@HeHHpHp1gAf4q%Fem+jV2Axj7#M(=mpaoA?kpw8xVd9D+>gjxMyJAq8GK(f4n*Z&de#UKj84s*b4ee+VL2#Wft>R?Y3iif#}=rmDmPKPC<p&IZ(H#o+GH{2jHr9HwkjdcrRCb<n-)?6MUb<uxO<89T>AcRUtr!QWDWIVERyQ|9L#u5IFtqHr1aN)4&`U+F%sOk<hWDwMp$5kut9h;UD<}C1^Q!mBo<-K`rKv52*(Urjw56*DBt1}^<W#C5=P;QD9S;(#(9(kRzM5o)@0Q#dpiGymX1E!HcL(&$gfhhf?e{aaqPle90lkG~$7`z)IT&OqDCMvUr^JrN>(HTWCZs4&Hz)K_NrI**gmv9=N^bGorT>kHW{t2CUbE>3WH$u0Kc{=o4F0h*+5;c-aqUMZoquSo<VeCGMEQqon1C4lU9*Y)%G(}JIT$CPMowjF~e-{Mkl40?$hHzk_9)pn8;mtrKWjBIP*Tihk_buM}z?CF5S)2p7f?q{bQP4<G0E4J%IzwuVK{ROHS9!53&zgUI8l>||K>)wnhWXj)MJsxdv_Yjgchht?&&n+*nvw$^T%{|xg)>pxkm$DLr7BZjP2><DF^Y@UQ(gjANv<csi2eSK9xeImk(!b1g4(rj<_m<&HyVVifpUL+<;?Hl!@1?ixvsU{T=4G|Tu8JL>V-GRr?><ExY<z>$1?+h-Qy!MjWF_92?Bk<Mz7xmQ^1h*<)wvnuVf+XzI_p`a5!fV^#SS%E^F>O28%ZUS?1J0)nia-Gaz?WP1Z^on}U-z5ch&xmhRO76;0$E+opjx65qMq5zWFzFp`Z4rSM(O0<a-?%do3dGEUw;t`SifvixLGTJP+l?RF<WR#!NY4I2z;<Tuv!{~4}^B4Ts7OMi}VH+9;ydXI7r;rBqZyM5lvzWxZ}s(mc;P|U2q>8)4T;eq|NLtjIqNPW9{Oe|+uOFm^do>2`aEX1ji<QdQa0GE3%5Q0A01REHQxoPUFLL}yqrxMGW^F^cG(Y&Iq$yX6?!Jn!lL@|-~n#*s9x)w?m&VRcvWmR-+9!N=7_FVMVRILjz1}F?mlC3Z(K`TaP%yXuXG*T9C$$7FVc{$HicBxA}lP&_~6Ge07o(CFK9DM&7Spif9`~dSy*a{@7@SjfEaVu&IYsynid~NINaGeM&lRRByEhmD)CzRNtwjU0E57JfDaqaz>pV6o=#Y8C@Fz8Bty)<^P3xZK<5=}Hv!w1ujQ7kI56`jWBG>5C%f+auy&I?eML>@g@gE06`RJO;Ri35EXN3zeb>1kIyajH|byR*)O@$o$?9Qi(pQ^-8PGT@%_ScBFPp?k|E&vvnh3@fu2^)mGqSxtf8s**7^UKq0m3IorG2htg~+H*~W6LZf@^Ds$`BGOovcjj)&^?=v-hz^0v8&9zKjY5#?R9U)<gBI=(@S|UeaL=(a6jF6EN|mxW=VnghM1Y^|QEB9|-1=}ufXF}EH(AF4O|=>AF_Sj_p*m{+(WXr^bI$-bzLCKMNZil7w=7#ym_PMS_JM=CPpYV0SXqjPA5aOKJbqN4`8El|8wO|dleslzDH{A1QJ}EmxoVL(Lde}L6=L8oBav&VDWZL-@U!y#pXUme^x=oNio6Q_DV=B={ZSq=UUShO-~W<XeVOU(ovC6Q=lPNu)&yyL>Q`<=WdEVM(x6e=s(VRkI~r)6mEkRcW%!;&;t1I#t46=P2vOddrg8{ks>%h}Azh!ScIZDOz6476f9>~dNG7p6*xjnZPjHm|-te?z``p>-PDD1i?8|e~rnx&7Z|B2$uCgjo3^fgH0RYRKHM<iaDE;!vo0kC@oIBRq#ti>t?MrJiC&P)caor;1T=85T5~o@5@#nO9tJ4;0eP!gzR#_3FqiTL3S?-lE?f`AT%Or6NwT%=I|6NW9pBu=E0*C~F(2Yu}bRwbtqHj0v^qR7{Mlr{zmY0Ara?cS8M)Gc8GrR!Ls0Bi+;MtPjIF*{WfuvG(UyTHqK7wyg3g7ZroBwc@(7$!`3RGfLWx_RKw0YfmmE`s9O$iP`!2p#UiwYHnr|eA3l(Jnx?71o7SwAU>$QT=kezh#oXPi(u@z^|^b$66f>x~_61(^3AbykX~Ay?Q?ms(GtJF=>Rvf<#RiY{=2ivzVA__W@>#=-g^1##+tXmjw=#>JaA$%9+x*JO{;=V}Z{m>&R~y!k6gJQ{&mK;{#R#7n2Sr++FUx34V?x!U)Ms3K@7zNOvLn9wERkM>HFv4Vp26AL{6^-rZiQzgYk@0F&P@Ky&euoPFI-{cy`0VxIwb4s=|v7{wb$X65bOZdAsnMK+Mm<|1PJRemhg|na8jHL7HP^*`M<$Eb`a#zc3W;g~Qi?%h_f2!*&Yq@4l!xiT_#YaC|uXWi5=}2dJsbc8Pfn0i(X$5bG#E|XE_SUC0S!NkUrx0g$-Vwp>Xf)YWrOb^Yt5G@hQc2td+gpoK>Dv|YQ#8{4eM#x2&qqpFF5$Cc45vEWCL5Lp%7(?YAf{-*J_h=(SxBtMpII=2A5-(mVRNwrt6hMuUp5Cp7gfWOq=b#Pl2J5F7%elGi5z0cRa22Rm;_|tj@7N0J~URxjLy34E6FO|M;d}>@GK?5FI^nPK`ILv;sF9UXKgvJyth$i;9QyrXmUzp3cXdfxSiQP2bk+pq^9NTr=VI5Li9A!&dC-75c%*x1oyns1+F2it4ZpWR?QL9fJ0!61`I<Qp8?sExkmPr%By~xv?Q8x?p<-hTzW?prRHhv7EMfPB(2*JgUL@HqXo`1${@OR|FEO~9~Jf^j)S(496<fum}bR;CfD?Dtm{Y<8b-w2Z<VkgyA#gPkX+g&EAQt*&(8GY%$ht#m~i67h3w{hcJr1=FZr^xTAkGB=|XEEE<vHWDp;sA;iP$cwUOo2y%kP^T6S%MkhIyd&qcMM2^YI`0Ms1QiFYtK3lT|GYjSSTAhlqf%4)|G!8usKtK)_9K|mefC5aL$ob){}>H11S8!Wd|;IauPK^EUrPJLf&g0CW9s`3DhGW!tu#VL%2>VKJ1(Q@WmPOG{GqTKoCpIEi0n8?l{cqdt~SQUBcos1n<kg%sMeP|`xJ}_sKa!oXK(M}J6QH^2XtgP@J8<5;CAmmDp@9^dUIAXuM+phEu_pn^29q{2o+~9fO0QG_|H-H<uer#T(?X~(^7=dUDpD`OmS(bIF&<i2n#hA+Tu1z*a=)VGes<z1akuREto+d<}F^!Db$D`*d;Qke$2h3=o6N;>1Wd_iV?5{X|ba-cjJp%I8piik&V%mY<Z{^fQX_*a}P#1r~a8wGJrL}E*m?Z{rBFh@6UJES{L-z<!Bm_x=aiN8^`%a@WR=vT>K-?Ub9=o20AI92dEtvTLhv>IT#B|&wEiM2Rp$>auvNj8?m3%}_&>rBygBjPB+}lv}5jhQV$R~)GDzlO%fj~|5VXoDjyXqhxc!d7Phg>~=xFovtYjq>GE)_nm7#3?C6#}NZ;O}C**ZPj@hP_k+91@*Eh;d7<<~NpWpjR-TgFrv!t9-Xt%<feb!y)<2u}*=Nd)YRL+`O3~2Q7*&Mq!GR#hNA&mmO{p!gl?E(+nQ0!a;<%IMzVfwIY+kl&ogxVP~ST5exn?)(C$Q`V+keEqo9D^oba7sXL>qnfj706YPT_g(t=cgp5#uI;J}R6(~Y#Z!rCFOf3<T(()BAA+bRXM=C9<tnYTYMb~0G(A93Irb(Py`Iu~G9rqgv6?LuE_~(ApwP5?ULIO1~jfD<&e;Q%$0N9mW0`<PZpG|QbwR9t>oY6A_RbLM`wTCP)KnoGJy3e-fg0-35$WuBc6ozgrdIt0myT1zCya+)}I9+#S{0I)Mt9|eS0d|cD7&-4SFl}Y%rL;=Q6d4NR&P*?8@OGQY^bPBlDTOg*xFDFlbrPfWi|s)M|0@@ZdZJ4#ZIm})*y1G4(K!&AI3I*$K^Yu|)_AV~GAB7ahQ6Ybk*mLck(<A0p``C9@#ygv`z;oo#!NTk*RmtQQduz&1d#flk2>TO(thF;eAm=X>nYTtNGQ<UZsYX7bPsw6B&lGUhslk`?VhcfaEMTO6a0dUr1}W24hj<^UL)>PO;We^Y~Qb)^4qk<m|x`vUr-Xbn*r8`N$gl8(99@L{M*8jEQYdxrJd&>Gf$E|Uk&KgryOCEEU)Z$`~~uIEGf-EMNg+xOAK~401+Obto~{$k=R#jnl>1uB-7~Np&}c^nQRI^beRGXH0FLLP-M-WZKIe{lP3dkIss>i<jv2>tFBSGR>vk>3kl%6@rfofMp2j>{!@gCPm56$21!<A@w)%G`PX=x<Iydk$Ytf>0mIwD;@<MKd%?!0@+_JnmbLq+iSwRC$=#{p|Le9CkPd8A`8IjFzcF&Cc4w;)v=U%+f#0y|fC-NB&N@j@QR;WNb}lTIy^2~{M@w@S_tP1dmgePM9umeOV7j<iu;ut4P3A#|MDiP3B?}JW=;A@HP9GaBPB;l~%5|+Y18L`2lv!Sp*jQ)K*^A>-03d_0LuxQKD+8#83FR%!t0%eZpXWL5kJpX1o}qH1GUmf=%Y_DBfnEH^$$lSG{hxD6)laqqQ<C+iV%czR<eCq?8aBv|G~B{s5VlC+cpvLF!4#df)2lPuRRdHc<DOG9iuJ~YcW>g1c~6dG*f?Xdg@|VqYaJio27SO+&#RG)P!$#2LQ5{9k%&AA6!<>1Illrh?KD<n{2-nHD%e>g?bUDW2wkXJdM!Jw0sU2o_le$mcf-35moII!dhliIML&{HIuqKGUYLuJA5fLLr*UH4O*Y)H7?y#rR=wt|5^=U_xAu2C8E{}7%=0TxNFw$Tk*+b9dYQ1jVhR2T;us=CuNi>)pFts{YyY6oUYsgWzBGl<4{49IPLQgNs$SJ~j0dmY{NR`h4h0so1b=}m)A}`3%r@(0qB5of!&Ss)j0ruX{Y$V6BejMsqVHOO+=$+?eJWj6QRYrhkxoUP48VhI1n|kav<GmBF0XGl5#2fN^1bAr-s@$7e!{VIBako>Z~J4NH!jQJjxj^CVo}_bHwNgrvk1fF>O2j3%^pKt>lFxSx(A4kfh)ziLSoyo_L_0VigY@ykCa9H!MhgyBRnIG#%VR&be)}$u^LrVmMy-bEno=Y9dR^NA6+|1LoOwDRl;3jJi7~+B|zEG#SDJ%)h-qk2dUKlXId2BuYFH%xIpqF-YGB{K;{756_?tx_z{~k;x=aP;pgP}h!^F-<nqK91t6dtV$tm85;X*>vc{AMMnijkZPsV<Vw~u?U|q~7CJ0XIGYPIij4ZY<v>3unQ4SA@8sNAduf#TI#%6ux{;Ie}M615eVaz+1pLTLULn^T(eF!8B0U^BYc7K*ztWs{*yxijbg|X7eMl$2or=@Wd(aA$O$}fSVUs6{w1}1G-w^NZ~41f%KBO`SQ2?z;}%7Yb>p6m<06=b}qDAoYzc`5GhkcZ_uEyFsAjn_V{Jd7<I$|G&oDN;I&KMxj=e_u=a5KF6^Hi$}BpDJ^VTWJjJGqUhoFyT!{2Cs?MpOP0|;g1Mkl<6NdHzH;3=S+x?Jqi5esH8e)#O-nzd@;a<L<vcui~_ouC`$j(?)T5kmLdX9foiJ!No8Adi9oHOF6<XM_j6XO5oA4UsL*<SI4_^2kYnQLBgb+LSz#d#H5*2qu*M=x?|>14?AR=PXd_@O28wFN+R3?7!1?MdOivPUUQZ%;$NKLN)Y^g-m&2qTZ)UXHJU*FSZSeAml`be!$q7t&M`I4Gy#4ndg8C*yn{y*6MlNMLR9OId6#}RSnH3S^ez03kT!1Z@9A|^r*S(_9v4oxX*r?_F&9F|fq0lxx^n{$_Zo0J!1TX#3hk6x)%sb^==LhcI)bClx8+a;tEPOW2k-*o}`&*2?>z=3l2Cn(&>Ir|8Do61yY|a(tjqkW54MOR)NT7H~`5L3>DAQwpHigkq#!r)K&`~7WWan}O<-HNN0BaTk1{WetCqb=dcl#5QAHgdsC?-r-fZ(U_Yg%xO=p5&r6|SyXeugX>Op(Qw8)c=M2r)<PS)>H(TAtN*=jx&+<*Ix#M;Ezc&H_ch9Qz%{eGsrRy&jBfQA%Fzp_ATOm!pa{)}7f^kC$O*=A4qT<K_kI9(FFc(-np)AX+u0V)tM46mF8Didp+QtLUy8jN^BRu@if`0?F`GV`KhW;d5)l*?>Ze6N7_jR&h04yoZO~BcRaD7w)<hr^}I*pQdv&M2+WWgij3M260l>O)N?`zu?=LEm;l+hUh4wr#@uTJH(^zCfAO?t-4dvYtj$;g4$}>ff!%NK^*v*mf)xhvuWje5N`PJaRveDitenvA@cY*(}MHog`P?a9OrrNX{XQuYZ*7}?IDd|5~bNlWl6ry%ykuDf;W<0_%6=RBAG;vhn4*2dR*CEHbt+Gu#9YD0%Kc12c9`(*8T-%WF$9C9{m<1;H3Wz^h}{Aw*Sm>rt^G5{S=^CpMiu1G~*<|AT;`G5Ucy+r6*_OK|6lZI4%9CwpUuuzcg{h3$jA?{o|?0ljwysV7w>|=wr?x`+AS8;%sBhZGP3P@Kj&4f`4oTZKHD75_$u7AM6FR5Y2Z;UD&>(zo&qzc1UN0e>qi_gb185AJ2)bowfbbukSgvEdE6F2m&}cu?E%Sk4Yl#+Z?pc(1eJEviV81Uy-1?Du)nYVad_tBw4@{dAsJ1^hKS~nFdr<RRPNrd^KXZsqodg;OKI;SRPx`YKz8T3=d?XtJYv0RTk7*f%81wh$=etN#TL+OFy>nElm<E+~`2nZ)pUAscxuurARC$d{q;X3dXta$^-X-Z5Y(3JBf%Ln?;42&dLCfIgD7ekN+;S;$xl%15U3gTrVJSYA{oBxrx-0nIw`nSq0YACa8gV#$0L-%PB6hmbo2}n0AK;()XVW&alG(H>CA%3Y>D9CXdJ<=7cAKL!zxIdZCbc#%L>V{}<!^z}QkA#xVn+#EiDlUIk{>rKlKQ0Y*I;44ML%Wjx0Y?9u!XkgIZ_Fo8fNDb_NrqUtTX&LBGBsya$w;39UR1@<GD%v!l7GyNfLCpy;^SoLi>uLJrVDhl0fDcCFI0SE-VAkw^X`!tq&z^~ERBY!oKpkzq(21&u^k0t{}%hL^pvc5HTv|Wo3;-z(?Ls2am7VQfOn71?qYE={>wZSk-@`>QSPi!N0dAUywv?MD0@b*X<f|zmkq!81?JZC$xWrJ`E1c<2?VjpeNL}A8()t}*;Ls{pDK0wcY8Dxa6;gXmac_c0LWRwwahlhu>l^1?DLLpo!IOV{^3O#@rwYkkND#%Xv1YTs447acFhs9Zki0Y;Aa0)LYe8m@5M0?AYu`Y2=VP|kAkkQE&$|Qd5vwK{ib)fg)k;4+}9!O#e@jG*an>&u2VNS1H)%7a5N<+(!S?LOm3L+q-Qew(m`UCb!9V{JWlAxq=9wg=jKaTgjHaEHe#D;@+CqY^|B`@0a`SD34zkO`yjM5d*N5V2j4MQEjz5@jB&tHb=t(H$=h{BqrpO$pRf{UVY79iP{0@G>u0m(6TRyT1Z@(&JuIB3<djwp}9-r~V=sQjr5DKNJvmj$O#8eCo>5!{#NJi1y)T55k}>b4m%ayKoB5$Un;Yk@`Nw-9c;`(_$bHFhbmq5yBFnSL{yL@2f#!&WZdmw+M<ArU$rCW}Li{-Q60BhaD+pXlbMzmy8`grttV5d@0d-P7V>o|N;^k}G(qrfXQBRB7?QY$*6+yX#?=RW>>Za6DWq6cgJ;dlk?>icF&WHGio|C=1zHA(xk^M;xGsaBcWx7aBv(k6~x*al8#K=aJ8`BWAe)nDX9}ruBO99`c}J-!weJGf8j3e9{0(9+3mdGB9P~%jzY@56E)(m}K&%01HdI`x`9!LWB&qx3dX8-94S{1QofIEs13Roz}Ww7W3kG28)N;h<OiF(<X#n(5k7aj`qYU7WFp@Xnzol)zzv<=0KQ8@QknlqLN`XZ`8_{(p(q~HBt<08*45=@AB;|`PvNEK;(LgN^`L=$9rrX1+4{8XP>6@W}-E`uoKad6W0dT#joc{C!RUO9YKi3?OdEHz%GDGq6u1viSg~8na-2s`60H2K35gFFBGc+e+t{cs~}>-%@dC9AAld5k*^?yv%q_#<BKwwGAmtk;Hi6+&jE!O?WvlhzqA{9=t3Pib(k>bGBy~EkzseIZOV=3x}*@OGc6WAAApdO>ZDgO4lqFR7V>@rj|@kEU=7~Qe_{z-N=c*ehIZy%gG8a_ENqRovu6C3boTKA>=^+Dr+g?dcMiZ7lg9)O26R`rB%)csv~O`8qPqFC($XeUlK1p5F8WX~hk^lf0BZns03ix;QmvYLwTt_DdGHuj)4S5vWb#;EO<4`CqF~;@uh#-wt?#3~{%L8VQIRBC=hu_pv~yPf|JNR1=#bPR)?oti-4YDE{FY7{u{hqn!&_p#9hN&{iiU>P)1wd<EeQ~XKrk2q3i!F`qaPRwSvdOx**iJ?+3z}veyzX7jK!VvsKq?)>;!T~=DbDUrMsxH4s*EEjTr8YPP5)=xI-;^7>?vl(@J*G);Sb)Nji+odDLO)_|$o8tv!USF<Isvxp!)3(MRjiV<`KhBhR%2JnHZ}^~3EixOfaN0L{Vs(`YmooGf>HKC&S8ifvw+mqH{_G(fZU0#VKoe$WKmfdMr2S1KGYUlCbYGA8Asz&QWJOo)oc>~Z&gC0MVglloULxhE=}^@>D){Zo|SJRNL(64#~rT?>MsVLQ&c3@?kdVVHYcDpkw9+x-*)75vXyT<cv=c^&65uNEd=5Xx~U+{rIT^NJwo1?zr7{jc@wDbyDw&!fKge-YTTtHT1Eh`C;HaYLqOUFUtxty}xHvktsZxgPqTQ@>tE=j9gEP@#NKugo11SNf<YJR3TERISy<j)a4k4Hi@ijPtytTYdxp3{GmL$uB&EfGaX9LA3>&d_v3VS~)|=qr7W~^RS@R5qbpIPfBnecWp}8EuEfcMh0kR$Wpv}#=z+@M=ap^zuOk0!k<`jiU3brfi>}9d-E6fWrp)|6Qf3E=pTwfT@}kr$}3ogW;@4_#1z{wC;|vU`eStGgHK#`{w5vq<DPLIPUNM<JQ>sr?MGp81KY>eVgW^CY8s)OsUNbur|ipuM7%}g%%k`~!UrCnF;mBoneITw4AAUZwQn%&pT3G~bEhUK;F{lVnjH0m3Y;h^CNGKg1xSPytvIj#t^Wp|Ne+=C!ITTfGdB+ZG(;GgmL)S{T4wty?mY-S`5v5Yvg1g9Cu++=YGXgU`SxNe$L~*2lkWIH7U&kmL2thYJ>Z8riT74B3MY$+4{X)@&{MG6i2-kEaU%(@SP#eXqS8_0b*P`&G@8T@STcB^qQ1jQdquqi9=C-gRW)%0Q_8mW+p@hGRt3F--8VP+p3-LD-{#7CCmLi*1D4823W_j#x%wb`xj89zVFtrTap*2kn6cf@DcAJq?79b1)(X0=wZ*FRq1A<jMz<&7zN*W1NPB81J}M(IM-BVeH8B02>z!HBjN{^jgBIuB5LC7*fS?-^uEVmKeVmMf@@4NO{yqP0;uu(YS;U%&Cb}z?3^BkCH&(Nwt|{&UscK+OXZ?(mVYq+}Z?{-f^&4lxV}@|juy7`z1tQp^2ii-FBVwhPE!uooMsM>z2!LM2J``PaI8C-kv~-B%9l-sR2|~K?G#tYd(%m_{OK#od6GT^PbarY~c8N*)t!%6!-v?I8%E;RtmV7WK2~j8CMTVa!Qa{fyOtkD;WY1}$W}h<X|F!rKNXHCrXY}Uv)anEn%0*iHtb%^$YS<yzk*_REFS8~nZOh+<kXnTmrMytvrS&FwelD|@>y~B;VD}C*;2G31;61F`QIPWZkjN-lV<iPDaa|bh2ecX9Yu5$kgu?yM{!wqs8BifX4laBv2mKU$KRpkTI}*pZt!jdvVPWcWAPN&|fhux+IY<0o&eg|hg-fgzJ=Nj4ZQ2z7L^K^mzF-|sM4JWru69qbDG=-D>IaP6wbi$!dfY)`^CjZcJTZH+_Z1wKps3ndzElDIjXpr?L$XL?z|R(~mBJ#}$=E#|gp-Jh&H)OrsbJy_VrXe;T2h19Vgd+Upn3LZI|(oWoDZ`AQThJTztJ@3H(v)JaG9w=44JrV`l8{?@ZN8@N77{HoX|jFI1VU=@*I^lHu=PdSdNM3&BUX%bB0Sof3>5rUhsxU**f-2g7m{@oNSV#Q+KP2KFQ-V?HRga;}fOt1Su?4Qrq;BKzLo_@{VS=Oul;J!QkHzh0$`ee3%=WpilX&&`}Tx3rS9M*pbHQZ?an5rY*e9un;lLDI%esHHyGu%$BQ-A_JzaurwW-dt&*FAoA23QJ*n9Tm@(*p~8f~=`nY#a9qV17<>x%dQB6aj&I?;Dpn~(K#(xwY$g6Ib>dNW;mi<8_s}DX;zW_zMW1V{EtV-4$r}%S6X^P*`x=3MP@p5jVwbJW1-0vk3|#Ga616g{^8W@RSGp;nfIQ;jV-MT|X!o7^Oq|;`C^1ZM0!Cn=k52qDLwa2frjrbyWw2yH%;{u>R&;TaeYHFk(FAI!ebfaKRXw4I7a-C+{ic2m#P$x%vc<eVvnB6}O=fnUwgun+wXqi0(hK5T#9Uk&)Q(%|8ISF<cr)6S4yv98!c4HEu2GYUb$ncKljO3quX8>t^x-^Z9QiDYLJi&q5z!MESPqYIBbmWT#PyZc9=fwF>8E3ko)s=FpYvX}kD%L;*e@+MfT#0WEE|!gDqRDB^v46H_znlO)5#=SI*y;R3n@MmUpOXd@7H#?;jG$}W%h~DF@g^C2E6y1JTu`(`X>8h#ouf&ld{e6=C!4RktS-i+x)|wW`|Fo#VMn~bTB|keS8O+k~xoG)+F6S%K9PFZ?zfTF%by2E^D71%2hCm^A9W-j?seenS?!*`^F<faJYvXHjE7tbJ5-c5JNnZO-2vr&>q%tNBn-&ft|N_&w3j#k6EBq`ZXW8b^XjfwTvjQKw1gu-^y{mDb#MN6=0lXui-1SY6anqCk5oSynAUiq>2hne(J4eijk##)vG%_S!t!iNU@N5FWzNVOP%#o`V3ptPwFg;sJv59w=RY7SJaE7phjfW>Cgp2<F7*UuB0ClfvcL@96qQF9>5DV<t&Bt$(mzs!2<t!G6tF=p2ht;7QG_k&7=sHW!n0j<V*X$V*WCS`z2Li9BdqkZie0c_&}+ueO$F2Ly+MnP#3;tPHu$cg6N^t<*CoUaY6*xHN(`@BwG=lLh$NSR$4|DTh#vLWGz)K1d?p3>N6{0r3|;B{7V~jBJc>cbP9MX<)th%?q(H)K1Ja?WDH4^AUIDcX5uSh)2wY<_zQ78p=xTNM`n4wk$^DEpf%d^^+1~AD)yzWd)czZ;z4R;S7Qo8A;^qd{J0YJ`Q(yUmDsoF6L*w<pvtkG>IQd{w`vV1VtAyXmad+sZPLg+grYVIl;Ef;@;HV9T&EhN|JJ>lwtR>wCU7PfIU4BzL=1x2)idizEb+U_G#nL+iMaxutJYaD=gJjx4;hEB*-C<IjXW}_=kj4oDWxH>&N^g77ffdqGI6tsN#K{xKPwnNTK~A)%=KrX<$=$U)&zVTHc@FYxa3J@n3i<<3Pms(j^ypb^x|B<fZz@Vv7}=JYx}v<7VPrn(9^P{9FT=eAEc^fhc}@-KHt!OM)!f<<bSTgpc63cJ=oFTzbRSP;X+%%zv-}d5Wv_l8tC<~W{0p`U>|7o2O87s|HQ8(g?$dqy9;>eV5FpEBb*P5E$}*2@prON)0NvO?KQlWF2di-?P_k5*XU*gKS{{XJ{lZ;bV72c8EE#0!C-Xo74MqW755l}XSdI`vnZttOyY*=AiVEnr*~r24i+u6g~w{8)m7kc?G6@Ca}TcasRdSqSK(t3MX`JEE+T_$3M4VOI%4o_{$Tmi`VJsq2hBxV2^0oMXae<FK5p?0Cb;QRehqmM*~Tvuk1GgMQT@E$5Q}e~ftcq1&(@~kC(b2k_nas!ktbXW9Y9A5>P1u*^Np1u%Octn?))u3@yekevyoR*w`XZ5ZjsVYEptqR$F#(aeWiDsyph#385c2sR`PNnaWC7$WxW8HkrLm-2xPjLS7L4Oh<FImbCQ;cVD@9Y>FwOxd7o;m_;gjdup;;0NcMbfjAfB#!2Tt>CYm9hy=s)Ae{j^q=)mKd4j0ZMcKm*<`!E!%(33n3d0%a;^`J)JGR?8ggZ4FuSZ&QZ!4302LlA<ZSC`;_8>n4lA;UZ?FIFJ-`L3_ORe+%<GJ)8`V_AJf<<Y{6K$;{%nd3CVIQT$@j<3xn1ZnQjMN+BF#(Kt$lvHVzNC%$Ocr7&C_7xTG6qOKEnyuU2Qb`a0gq={c=W=DFc;MwXbAJ<yO!!0<#6bp?f2Bi1^&Qfd#s9`GV?j#V_&B~R`;8R_%>R72Wb3505KQ~_dGKpSBJ@yO;Yx@)=<cu?FkE45MB%hZ+|3F96T?*F<$yd0)U~qdpQ69Ps3*rjcqv#?s!|?k_6h`jxh#U%WX6ZRz33S+C?%*RI$T#WWfOw~WnJ_<NZ16f4pV&zAHVM!Fp7aCCIXQ`^*|Ne5i~W^c=xtOOgIS24iuJr9daLJfZnHN)|1ZX3uU!#QP^)sks)#6iij3=)p4Nw71n~|>JX41NvkvQk4Of~ZcS-p_*G;)RG0#cD)B!q=tV(?NRb$a`5_|$d9<TqQw&zjexTd_lgr?B%qBhl`YPTe+Art?`kl2Apa6m9n2y*3@LK9pl^<{Qlq##N4;(Eyji)#o?0x&!BDgLXGx%xh*HOrjWqs+tEu(Iy%~s%Vc&qEoCJH(4){b@wfdg?3<3lHCdJ{28yMpyz(NE`ITn8BD<~n0>6xy!J)T@MCYJkeaVeS#em+EXS6@{d5rIe~)Z~$rf#9j8VQ5%|G(*rd*aXu0}^3;t{?lMIH%0$8=uXkck?{60oyQYc}y}MLA*lvz-Xj-LEZUFyh5J-PSl@7@H=ft;Mq4&ljv#W!Tl!8V)VyYseZeVn0R=HM%7nVbAfbkQ0oyo*$x55nAyj*ewO&$zdjA=cKfH8wS9@&4^i!NcB5V>Bi_|A=uEd;=7{tx@ee}{_t-r>O_QjIwrc~oWjWfP0hHYbg3C+5n&?deV|pzAqy%b@6zKF!O&L~?!NFf$9!*hoV&=DUE#{R!3hau50eL~BH&tt~+$KU!$E6MeiXlCxM%=?)uz1r<T|dT7LqG=og?SgIhut5l13Y9Xvs(jCbbT_=h_fT^l?28Aj1tW8#;QmdL=#7hiYRR;TyS~E%X-5tjUJJ64I1BcCbEdYe)!lN|I$MkfG@^@tF2u(7{8^ExGI`+qGFvay8E=D(ll64lwNf+cfeRNB;KHOQ*@<p7a<KO@-5;E(;u?h?kzR5)+E?C`ctX0QyC1qydTI@|0ENM;hqn8-dOXVlZ>~KPg+a44GJ1wRu3Qe(=Dv+u0y@8(sfTwQl*~=ErG9CD*QAfZ@NgT#V(DEoYkuYnHr%g|HTESwd)3N8{=)b>ft{hbj72Y<4t%<XpL4o_eaHCneoH&Tsqoi7&F|C#8`=IGnXA(6WsvVm)M1~VNYu5vo0NiX)>(!cva1b(K3O+ZHGEbLK4_BxX0j1JYuJkECa-JJU!a|@`CgOtIutN-aomm#Q%Q1FqB@SGU+64)WJ4Aw&ABNv4%mRU@0DnyW%YB!Sh6ByEcl9eP0+ra~z88z}vdzY()lu&?=H0UbY7IziuR~Y3JriZC(&;Y=WCi%AYZuWvgu@|)$`y4C6rd;n`%Ek?b$}>gSWxW!GIbGp*5$(DP%U-W<zAva!<J@^8w11+gZ=%-CU#+kg7A{#{zgHh!Ged@#3a}kf9$r>z*3Gk1tiV2H=@Nt29jao@*(Nai$(SzWJz)>W;d>Z!Iu<WCtSDvj^1TfyNHIl2^!bP$K>KSguhZS(-+|xtap{P?~XvBD<)a^XAKMGtoa}$=Gv1%I`+#8RbQqRS=8n8ku-2nC*h<wnSx^HDn!q8FG&oyibH@(OJrm<GSI{5TNme(C*%G2ZcX-O;CrcAisRm*OwW3nhdF<uj?!v@k2J*ly?imnl!j0Jbgb4cTU|#5{N^W@0KwKw4ImgQI7~z=$%h59baqo`UuV#XR$X6A0l%V2l3#!NEUQy%OlVrvNU6F2<I6;~3JJ(53^CA*`onQM2~Op;$%$~Tm9Z1>fwxjEf-r`_@J;l(gdtOdBUdes8Nsx9j;F=11!G|{K9fzsCX+}7NkW_31`0j#RHamFAWL}0=k+-#_hUZqI!Ke@sGriEL{bPX%Pk<z!f-JLa$UmXgaM(2^D{!SnYJ?`2xa0Kd<pL3(?Vrgyz`7iR@TtDUHbX!R3F%0VC;Ss)E$Nx5S9k3fhiAS(*@7ati`W$HR&%a2IeyV+&tJU!ZL@<bl}`sEZD%?*%!c9;@Ii736$X#fD;ZaRkE}Z%?IxBRDFs$IzeEv)(nK~FYqK0$c)VGc$Qm<vMk<wd@s8Bo#%xPwe03_;uBcE&FR*?nv^_`8%HdaM&tezmb73F=z-$40Yrep@653mYb-Da?GY9D`rlj0puVJ8j89N-**DyyehB4_3JtW$Ln=;62I#&;{0?l~n`2ER?(sTx3N;A<e+fEkd49U;sLQw_vdWQ=W-5ihs2W5_zUN6|w7Fy<48wN~UNm4*Z26`fsyGa7BwZjBTp$M{?W+A<qdu83LlU2dNNm1f88p5jlq)1M-j(-TY%T#WL4-*13-I-PTw^fR_`Z*^O~gHGiu^g~kvrSLMm}!rc<91M@%!ocSv~1!9iz(Oi5tng!N#$OzOlM0+5nz1ukvM&ueU?p1v3i6=g$$Q_91W^$iZog;!k<3uo_&-7GFc8pG0^qGH@cHH;gUy7DFCuh(9V87iET$N+AI=36w8L1zxQtR{>KCn;rnp)R&qM@6iD$v^~>Tl9!;7)N?4b+|Mkc3e?q7Z2FUzLB`C=o(@)JH+5@oa{r`0>Oslv+&EVzy8{c@|E>Zr)J8iz0y|&IKA7Vk#nb>oT#S3hx<n=Se8<vW)ZB*_2}f-#oEf)HlhvgWf|JuwT4$qTrK_{7f_j*F&30*(eJF6yW?nLjM#dB-0ehP9l|-a8W!{b=Snd!g%2$BUWqBi&!%}ZqkmqvMO=A>AUfk09BP#@n-Ux(~?i7!G!=y0Ow}HzcJ$27>RyI_r{2WswyYR%cZ9AR1G|S5~3yQ$Y;M&~*>$?*Bhv+?i_7mYDm~Y3kxBpl192!;)@p$VDhi`pK{Q@3ae_;#N8fOtp4^i`Z%vMDR`4VfbM#b#r^gZC9q%|Sjs2l7lP4~tNEFl3yuGMOGGN_zYwi0%Th@;J*Qzdxh)z|2DK^Tf}1?qXITRpXN<*yDe2K&8Jv?WOsG$+XYJ2Xt6NcR@=*?Cc7B;wSgfxQnPp+70C%q9l#6*!Fsq*EyYwk%DFKvqFQ4I?iU3gb`1?a}_#H;uR#B^kn=A@0y_)%S@#KRYoYyJLyS$!%}4gtY}A5wKXh{oPLj18$vr*K#5^Ti^&Zmu`x}&=m*#*1W&h%qT|y%?oYX#ZAJB5jeM4)-tiykl<*<kZDH!-)O+g;2Te1SyP&8dz{K!u9X!Wx!vJ;k?G<h_;b^nfBUU`sJHhk;rroR={cRLp$t={)iVIdx9<Ixsd{+=Zx0+(T`X%Kw_NyLtwwqN#Lkqqx<3GF9Q0PLAzl)|OdFHe64NK=Ofdu~%wQ)v@=bW2J0KmW%)lo%Oytn1iGnAb`KX8X9xNw$7R~Upcm}>Zz`?!n86PU@ELl|G#g^Xp7*R>?V{Icwg;EdS+W4Q%w8^^pK(XaWpzF3L|9JqYw>)?a;0qrOpo@Y2H`?4xNcCLF4>Z3HNII9}B%jS;YH04mlic+!Uu<CyRJ?;4X9WQUx#%0dH$#a$dUCjd&p%IldYv~l4q&pN9dCfOEL`|hNl*V)wY!8Iw+u}mE5Y5QraSpJcW<UHMJ>K@u~4ZIF#u!+ny6kn{%`HJ?JE*ckrlO=#{pVmFm&>+{?qIQ@;~F3Vuk{(41hMc-y`sT1V7H&Csi^WJT}9>Uja>e#1+>*>KE+M0w}@oxxN^syCkoeDk5FuKxBB~yuBUy#lqva?{Cr{fk>b?`d-dIDmWvvyKsu!eT8H-&3d?#hC<6Wz=^**L79y=v{@$ILIE<Gs*}g|-<*j^!u&w*t_n@~Q?mnb4~TjjDzCUL>&3!B)8nFrqz}h?K<8<kb%%GhXdBE9rBu4b5!(PM`wpvk31IQMB>(tNLgbZAF;cuH;7-kmq|k<2+`M{N2{ENawA%*9qN};}F*XO6QfR~mt&TWB@#_-}gs@xpw0OH-*Rf%Dut-&ECObc|oK{?hySn|qxIQ3r#io<gBzZO4z^%`@D$(=^{OE0_p28pXK=Uu_qED28ISd2kc+^5Szf`aWJUU=IjqJbxs3!J-Th!AY5)r|DR@L>Kpb1u6(RUAfuB2y2BlCs;e_~+gisu>eco=IE>EK>iRvw<g%?nmRzio*ULH1N?@rxmVoNTu8f?T7;ea6LWpDa6wh^gHt>;DMIlQUZcbQkrO$gHY!!_S2KdHiH8qgW^pji}c!EIl4vYoGd231~fI$*?Qu$Laur{;--oO-EE9gy4|y#zw*&Hp8M*K|#C)ExI41SFImA2j%X`q>pkZQNuFjPFiX|b6hwM@rfN`238Q0aY{L?Hw6u#^ePrhlJdq#jMtSo`5qRm&XC25D8t8wXwxvf{Ot1zmlt|bG1e}BPxS<EN)<Wsa&OKgsgecKyL8PY^RS0W4h`IjATKL4c<*EZskt>~kac7y2tbARpMM;g-l7iv)KZc}Ah&9hMF$`+RisRT#hBx&3|S=}Q|rT<4&(;IVBs!0+LWL=T@nM7r4r?~+iMty?)WDBYfpKy)}?`}zP{hz%7KU5QH$P&>KSMhQ7G6oU_6<snIAjdb;ZHr76fw#I|17O=@KN5a)+swjg*7cVLD!KKgzXwU1pB%?$j(flV1+SBpAe#8jwp_FA8zf|AA*_9`-lSuuRiBytic-mSteS|5Pe^7z&It%qo899ev*g++{kRYL>Bk^m!npmj;UpDD3XBlS3s9BgrX67%t5K`H1bXaRs@4^f$!4mI9a}Y6h&SpO<I?d8{FnY#9GvbmHrDZr`V)TlmVsTnsnN*&9)eCT7AOpVOO&p-6YSZ}-|?-_Au|i$+i{v8iLLVp{RlcDRb597|u$e|Qi?EOi^D;?h9Gj{UqLr7F`cQ3a6zl-SM{u<|RO32?osL6b)Cw^GWsKGvemaIEb{(77O+Eg{}qumtoKhV5^2tq+-!csGEL)uB8-HGzZ@;a37C#j8;~xBg$EqP1~#$;>Gx9m1lU>JC&;t%tC)?;5bYHbAiWc}@z-hS;k+4(Mp`5$sXJBtb9xY=?)0R{^bJM7k@2LDV-b(QBh4kNRF>C`bRaEnS%6kYD@OSl#;WDV`XB#DSSp{o$U}YtJbPadxi}L@*mcqA4;wn$DwPk(@-qbQ>9%-^?UCbi6hnTY0*C+}GSO@r(=QEqqip$&V0%d59y8LP`|&^2&(16T378v=wTYHs<r(uE<dsb*?D?IP0kHT+egBuzZNHO~+}IB((IUlg!orm08rw#8Q2nh&)F{l2UvGHy_Z$*?_E0bJJrtiHq5PJS{2BX~xOsJo<#&jOkgr*Pxd12iOPqL72vVRzY3+GpI|Oo1oj1r)>48DK!l=Os50oN$YTDPa=~uo0XLsN=q58oKB7FIVH`}f}jyd|7+A(0iI1uk^5>6z8F;_N#r}Z)Q=;as1v^qg>Zv_;QhAM?C`tV3ll}Ozvj9_h)(=GL*u~2=*25ZxMiC*hCuDIF8`F)*z<-JBuT5UaP_Df3aU$QN?F3B^+PN+eWRKPdd|KTBsbm=>oKt<m}YHLQ?*c1sm?UF@FUH?Y1kk==NxWTUWikH2^Zrbwc#nKiik@ELGvj&$MRwog%0pW))!|p%vd-^jzR|5=6SUFe5HmR<*-f^2sUh#f=-+c&9{u63<w3Qhw`=E1e1MbVd6ozfL;nZgm*5?YJ)cb^+*p7XCl87@*2;;b4-^=4M(iwA%;ak(}FUlfCI7sWV=PqZ#8`ggEEfEuEdQf{-geGgdt0TZfXeM;jAVYIGevLSA#F`bN1E8Rf)@Kd<dLtkU^x|kT=nsgYsB$()1=JPpVNmOU`5Va}%eSKs|m=(h^Y9F6YggV;K}M1+^WEW#BiI4QZOZE=*Ic_N~*z*UbPQ0gLeONEO?_8xpDR{=x_=6&3wR;7-{&ze%E*)Buu(qiP!edZ&e%m8~AWE32Xer<gghVzEV&mdeLEE_z80L3C^5WCXL5SC4(pv_#Ze{q_RRQZ{HSR6#f2M6pI#H&{S>;S&|fkiT$!b>jCV;j^8A;U&A9KJvx`Wj@Hd^fR2aI3@|<`Agn%C~J64Anvyt&yAC@Wn|xN7)nNFOSV2Hx4a1*5^O{(z9#M?<&=Xo{O_PF$E8IdbA&kx<m2NUfT1#Kk?=AOejSMBrr-p$Eg$-8#avA5V-L9bi!8G@2nJvrct`*x%^lX*W35n0ca%G47>3wQRsrbNmQ9H{uvV8tve>q*^rguI$NhP2{US3wtu-IBu#+jrb%BE6lQd%Q@*2x3N%r#L=r8~{xfSTcAF4i_Ze|-y5mM32Gc)z0Xs|19F+Z+R%+m#h)6v?DY&tX9GpMJ<wYoN(>#!}P7B^UG%GFP7EuU1<NrFXZHaw94%S?>yjAx{V44wJc=Q+Sb$%kppU+00cCpQJ{&0X_<r!+@h<osJd5VZeUtM%q5n-HVH$@sni+jOEXA1ZWG*+e4CrnXSvE4gaft$rwWFk6lXRQ5a~Z4B)}B-fH!2r|A&VE3<quxnoehp*D-#XC3{ljN}KYqwri#vJV}2v_EAF7sN8RhYmlT>2rlt9Nwur*j>$fw#RC?E5W!xO|!c;g|;y9RwHX=7gi7jOMZRv@<6wEU7|CS5T=Tr%B;k--v%HJa(j}UmEs1gs57^YY0SN1VQ<z-ji|>1lgOGnd<(rO;~%IZf#KAjQ;%mEC1^)ej-X~d^qRXf$1qjgt_R{l&#^uR|5Vo9FtOuMFQL**@?7f0go)`5G}xr`9@t4i-=EYC+$5~wur(%cE~yp=gtNb;d7(Av;!Rg4-j7gfma@6MS=_`{wO)@ZeYvb%VD7M2{Oj2_<->H1mWt-FluOkUsEma$Ot(mf_M`|PeB&tyVd@llc1Dg3a&z_h9s268ioP##Cm@=Fkm$oHdy-W2@&(xNvJmB_!}pRWfA41U1UWgKo9NwS{HmFB*Nu;0c(N_@F%>-v{l_YR*qcPmX4y@=^fc?X)_3irW}Ih2oOTaYf65y<Awq9=)mCaZjL`FJ}v#!tN{&cQLn#*N!wb9+R6>W<d`UG^KPC)Z#@+3mdAh8H4tSO<$CA6Of}BQbB>KFCE$2X$imv*Yw(1~3C2!=M`~dj85GrJrcp1YSC2QYa^uPNi-|Vy7hdwm#EdY4@UX44#F~n~D2<LGu{7^LxD#wv6++a8vUeVF)5t{DsP|&*OZ8RDYzLAq+R01QrRDvthTQa2>s>@=g9GEC2>Q4Q$jGxdA*qfEqLPvXC6^R+z13z_b<vkFY9^)E|5~XvDDZxg=WN}chH8)(Nu#^Locd{_pYVU>vo)}Q?V8_%u1+38Me&?0+4zliSj<gn{!VAZGWW8pXo{`u0h9VKh$Xs~L$}zPK-&shHM}W&X?V#xIdhdkE7XGK>T`txnD#Ys^4#8j7R@T|`Zr(Y-YODL1yy(U=+lCDCMy*2N<=sey&u_KO|skO4And(nS_}!EwNbznKDd}k`d;uVsVi7FEsP~s$AXpXQS7oh#~2HnjfXJ`nRgl)^92SjS~S{WZVrbU}=(cFbpFUWT5iJ4npfXo^7oiksUO$_r?BHl}Sn|QzFfNSwv_DfCB;t;sD72!T^)@U)ijyC}@|>x|cG%F-liDe2P)cSS+@3z1kyVXE9ZaYrOob;lL>4FM2_18m~o9vf1;diL6Pt%1*2svZG%!GA7f}`pKA{NWacF;}+-f{O)cd4jRfZC>Hv}!Z597wIL>^ZC}w@sh}||rdUIE9A-V9xn>fJrP2{>t#%V3q+3<Gjvi*dQg=e6rbKFF)%#bXp$7vP5aa;`9AH>L5+D!(C?Fmv6dEQ>Kr9pn8W1c*u;5i>^J`92XSYN;H?uT8%ZR!mYBCD71@O%X#L?S103IG55D^M!K)?b4?&~c*>3CMI9V}2$Y3S~HM$sJ-4F?)eky-1muH(wgGY{33D;-5RSma`zaxB#{r9=g*PFX&MopR*zzu?)+GJm71gH*ZVUMVXx;q!M-mIlxMzz$dA7FR47HEFy>xk_ARj7}@w^0gBQty)EOnG!lX_8xmauhYDZ&%NWwqx1HrWUX)cSaUXAb`UgP$(=N*M+?g>xAo(donNN55|v1tCr!=j@Tt3#7Ztn4F%}Brl?UytTr3$o)u?4X=9;&oL{)@(1azXd{JY^<xt<|kzC$_2{)8o$Oy+uETPTMvNg3tQ@o^)Vq-Iq9BP)8M)%CKdQ}mgGej?VpoU5uLJSuKl<*_y@yMxp`$VpO7X8TpCNywS_Gf~N+K3&>+xw<^M<cLsB3qN+J6-^Us4!Z%xmFuHsC8<RlSX?Z=_++V1bMkJLO2wQWThmNOkjS!FWy_RY?~IaAQE5pDu@B{0O^umlglBWvHF=!$cPM@L8?u$#CUu&xvQm|~L_>KzEM*lD5Hp#8f=G~%Sd;|?4MmEyFd{%;FcOTykOy)AVjw_pkjJwkjRvBDfCEy{z+hm|fWZJ|+)|&8<FN12?lk{NcSj}~*l@_JtEtz<`a5!jpX&R&8!G93jyn|Ak6)ji$Q_}a9)zkaXI!xPsk$Pn8FG<ue00)UFvelf?#!uj)3Q6d^D#ZnPlxB$Seh%<j4h8=Mm!DO?PG17(O{8_d1G0z%k5QZm(eYgFq`;s`O<pw?KbP`RFbGQ_hTLlc1Uf;HvAnG-y<7R>w%s(`?T?_iW-dbsI>O1wGwh50K>5W3=Shp!||X{RHKL?$UXF+hm?{T29HBZK>;C93Ihc|017|=%wQk~As~VfOK}Vh0Lp?F|DoVV{Jj-%0K$<Z_;S;3gDrzJ!IuF@6w0s|R2`oZsMP<v&c|{4*zNvyKURS@cq?Od^pGg0u&9&lp!pfd*_i%DysF%#4o?Bh-@J5b$U1-X@KKI5K@A=@_I<wQb63UsN}&k-rLL$0hYmmL(%!P$A9r5Qb$f8-&;oDYh2irUVV3gJKH)<0%pu3pp742|=8{T|&LY6PNM2$Gwg$>t^^O(O{P}F_xxfk-oRNc82QqX3C>`o*p`K4wpMT3gTjF}Bvx?jX$g7~R9%CtLH_Qu6klYJD?EVJ9JCk~eJW1XvXIXtdVjo5NexXyYqG^|*TS!7BhPm6e&`0?Z!?KINojIft2G>m*R8VH)BbRzNuWz`?-?Ut0Sfd6{5&ghh&XepoYE^Z!0~YS&#NXdQ{}q9RRuYGewrF`z)9!}0Th!h+*z8ioo-JZl6ZFaSHRK}PDq{A6x(io%JOo_i!dWx{Oknkn3Pcf{0$i}8?RYSiU&Gcj%_d?c&*$IAsH9Y0;qU$g(IAC&K=h!GA7=mzQO*FmLK;>J?`qg<0<SwWA6YJSJ_ARLG=u0Bvs<RpCYEx3dL>i|EZgO|n!)rZISsgrRRajl{wEWURDbKkaM967ifjy0b+a4_JWDH?roM`P=lo%`{NMoN)kKt@yLOl$D>@zSTG-S3nQ`4L+~?ExCucS~)#?`Q^8=~ev6x(KaB6gGzg4JRMF7s7!L_bAR=J-7O%Cr~GGZOVP8J$UtJw~BR0=Qe_p2&KiO}?SDdl<)?H0@`9JP)ejjGY&m)MO6Ks%LPDYH@eQr%#kAJ+1{c{m@N3tPvYNiIr0rP}zv?<YW)1**x<6hT>_-CiKN!fgG7uuhPG0DpCg1J_#ZkFXid$$qVZbCTh^Mv*<MCXA%&W`?PNlbmjT=uJ;nM{h_hW%e$D;4fG83_*pzX|S?1yWvMfm0&{LoiS6YDN6X~O9-vR496S2S<?GNZc0T;=^s!49i1ii7*H%q5cps=4~%qMPHP7(ZXqB?9}q$UUCHR)TxZM4IH@+4Q(<)NJp>M8BKUReTb4H$ZlRYq(i~TI23VD<+Lu1xkQ&&eGYEkwhD@i)aJGHlgAw9wZh^7g8{EPN_S%)$L!cGDKb#xsjB|vsNoz504mqze1e}v~%jlmnV?N8ia=G9%gVf3^b3Yi)9BqaxFnLz<D9C?Q;I>Myu9{`p3|0l3=Bk)q%_9&ajUyhielmn*=M=fZvE<~bL>jpWTz($Oe?|G*A(lZMfUCz9C9{g3Dgo^qPDL4PCkdI}iFkLWDW#UBxnPKaFhlFK!D2db{}VhyoOE<z8Ey1@vg#t+a5eHvsyOS<O!@n0bpC$udz6~GSk*VEzG~)DP|`@2E4$q*tP31j5ynDlz?V5hI;ZMKjc>fl?U)8lVI<=v(H+RT$?5We;STL5r8h1(<m9b<Y0LcfRfzIxsbRs`!mljk*A#K1<xxy~matLAJ62@VjI-yKzPWAsM7cs=)i-W|a1YQFoC3~OfLI!!Xv8gGc@%e<!9tQsM8~iKd!pY{W-<+9_>qVJDLD;g{wsCDGQl~7gTsG~Pm$-SB3aeqrT|t6zio*?+8~CXT9{(MFzvxN?ZWI8GYsnKeK0f5Xn}Cl?_or#n@?ZNVaNQr4_2s#jJwR&?T?&`dM!TikJZwUE)V*I_o_b56}#ZK$u%ONKd6mVZm_F72~9RpscswN8Bg<z{O|P#W7A8{8ckh+5j~;>2=R}Wdwg@cP!0VRq9`-3kh&A9^Mur?ZKi&ZQleOXL<vJRkB*y$rQAfDcer0vDsO|Lk?n*jV8x}Ixrj#jT`jM7as2v8+PMOK6~IPLFfJT@oU;{Lp}?GBkG|VL=JmC&+=!hRwyT6ujghmeMd%RtrorH;_zEV>N6ESf&<BN#OPU!W8!b#SREZG+(+D~<XQbw(5zb8|rnMBeJWM(L2V9A1TD~(hd1UsD;~=`Qm%-Bu$k<KGL6*X;aH2cCXNlOH?*!*ZU@E8_B_z%#tIzGx^C+{vN<$1Lu7*Jc>!Dr!O8$8!`|MR1N~wh@PS>TPTD8Fk0cK*u|2Omm*|B!sou7W>+fPTlN<%U-ryrh;m(KTfJZeidQGFOBkmE;?<$^RZl984GZj0iF(|5xF)vHgA>VNw}w$*Li^n~R6Wgw2d5lQzz#7Aka*ygOY(gny)fZR~LAWpUHi}->gdF+_UEc#bj2Ia>(8y6oNOY~_*a)1Fgh3wm8wJ*VLs6K`$?*g_5m3*7uN0^zDoYdQGj3C8=R?#|`kU=N^I@cSmbrL%B@?1Ymb?K@xq~voz3Ig%gqVv94qx~OUWd{3A;#XTzifaQhs=p`EI9}W<LZbu<**zv~-CqWpA+7!rea0B3kjDN&!~)mbLb^#J&tZ$1nv>c)z(E`+_xrQa+~)jiZBiPwH4!#Yi@9zTOEp%a$7V)IXVnrYUR;c=PvVImkvx()O76i}M#(zpcG?*CbUNQLIZ=tDMJ*_;*jc(ov5HPD8%dMh-J%U}{u!pWG37sq>Aa77+H#a#X7Nz-7mNv?W;9NltQg+&Guj6rjXc_I`pbxbL9(@lWjbBjwvGjN<@`^2)zhgm)MBn_3C=BGK}M{Xy`4>dP=je|@Y=p=?I|r}zAq6vPF?Ud1K2Ynh{o1&82VW@+qAEI+tmu*Z}WbEh&e3x9JGg*%P*e5XzJ`@0xpdy!LygEYmbcW^<6pLun-ASf5bQ;E9iiw=0*#y=b1s{?fOsq0@eT92q=VvFBw?IQwRvc3JCR&y%I3Q1Y#nS4f-{k2SAB=tXit%_=boH0a<A&FLDUiBm?86@I+a7EU3{>wLKnJ9k?sdjD`HH3Q?H9Q{SwpFGph4q{PDo4eICt2T`lK`%oL|2Nq2QDP)*qt$t{$WCal_BS@7Dr?@YYA*bVTL6FqkDn7hwu-N>-HrtUJlOqGv^BDb{$w)!(6pB8LwaNS!Q#)Ou=7X!p*TLCokx>0#@zdrdwRhbn3?W9YV4z*ZgF?atU|%W_Is$btwK-An*KzJY{-k}+oD(J4-)~@$lVHb5O2SRgBG*1P-wabKMmHnn7M~C;G-{0OG~G7#h{9wI{8eC8zgF6W_(SE|D`#manyiunrjtW-e3X%_L);C(c!zi!=qhyLhB_?64+FC;kMRKZqW^Q<B!Yq;;VA=#)~qwU%nKG5b^$9lG!#d$J1lLXjz-Fu)<r5%kKu9^C{EuobDHATPvmiDo~^OLAoiM3_K&~I<g(j25O=Rf!dgS$#?XtuPH#$IgR)<5o_Z0T3ZwvS*~}ah!0teSS_rV~J8G{YG2S(P55-(P%BGIu8}IaavE9_;b(9Yg(PV)r0%Z<GyT|UK&dZwMD}{5`HbIf(lQhB?uvQ3R9`c}fwOo8Ommu-2;?F{)TMBC3(^$)E=g|b9aRfzWJT9`wK7&Dzk;L-&?hjk7hsSCB$Vlre8z<<t;ExMm)W^)soDpdS%?r~qVT&<9n#-AsbsR0PAOX%~bQ|2{M3;cWp1#2!?m@fgQvMnISRdL!CcUb3T@1D$xEB8_bov7nITudl`Ab2=GG(%ms~2^$(Y!wb0jsq~a=b%R2Vwgx2eq(H;zgfrCLesXd`Q7=l{3HTE!xcm)yX^jn|jJD_`GpKovo~6FJdq3<d9@Vl~Hhp<VM{E1-Kan+$+DA*_3|X+_e7ItTn7MeIp~~KB~(tV8An$o{@7HmA-AeQo53Yv#!Z#d7`|t0@s`T#*ya`$Dth>{Y`~o<09m~&=~gp#&^{O0NhJW^<Vr$FU^3&pb{G~l@$C9`9LU2-BGU-<HWUF*T=wRo`GTK7|O{?3MQ;ZIo}vdYFFBVf~;Ci6oSKw<S79O#ilsgP_*S?H7stjL!goat6-Kx<Agl-s$4HcX<*;Ofr+dr{rq>Dv|gFW;~yf|6K5y?RwU$#_8&C`r;3(5Cc-@2Hr2lI<YU|E8b#cN#6y^;if)HgNvUE~YyQE_p{J@PlO;=trhdSA%aAad4UEz>LmkS;9!Ea1M_)NTsIM#;$;H}(c{gTvPuI0Uesm-MlKJ34hU4?G<we3iFK2<#5PJHK{b<>e>|Q~bMrKn5IrkAb#WE3m%qSwxgaPv8AH<?gsDi{GBwKdyI?d1kYW0b%61a|QjFngo3h_bg7ylpU;<p_PDZGrwPQke}4o`E<&=Nbh9}Ya+@<9pLUbS}sS;4Rh$4(@E;s=OT*yT>N`YMo0pzR8W?E^Eq@2N>pX&%CSk1p2vkW*WOF0G-`M@r3g&5j>w&Klo(MMWDlV4FOQqs{9!U>XZ=1j$s3DNtLHr|glxZa5g33HfpLJ>pl~QDY%iwiGn$l0kE@6%@q%>t62N|6#75?qwr_8Z5bW7|9~8*h>?f<SG{0V-~|YBF|9}n-M>^&mq)1kTp10JmvSlv(O-N#=(s5JfCbGgLy+_c2#b0_TH9?gyvP=<A2EZdSHf9Y&_+4Ag-~1{kXY-iO(Bk_Igyu1v#|^l$XK|*={ko_N!tTmS?iSf5yZA*>MhSY<eia)u##{PY_9BXaqJY(L5F^$lroqEG6#iud;uenj<~Lbs%0PZQwzpjb;U<vQ?VUXZ*?)Lv~csO^MbGrKY?5FU;Y#NT(brpDdF|jf+cCpLryj9jOGI^gm|u+s2k@_=Wdkk0`t@=sqFPy52(5NY-`k&kd2uwf@3C&w8T#6Yq{Wwa$`jP20aI^aH!KS3X@ab*ix-hcSb!;*MYrroDLHxPk!<+G`D{IdE9u>@cy^V~TIBz;Q!S0w@(J6C4nL^GOD|1s%M#;qa)dRc>!fed(Fq!Ay0a%?gHZ9rzelb?-g=xuy$_Y?)GN%54+eYgclCvfWVzvdBr`oKD1)0$Nay9+@c+U$?dzxj>^Cq_oXLs>(ruYCjI^(Z}PY>$=wVb+Kyhm0RN^(Txv@)g4+v9)=9m!JS_y4-o|Q(@n945>yl<z)#oeldT3!oz(ZYaGDj@!#b-<jZq7fy_FP&CNM9^YDS}h6(wDkhJ<|GY+BSc85Net10O3Fy#jj>5CLcj!8zxL>7o!Q!TJ~LVu36QyCb|j38ER2SYvT#iI#_&75##|*rhlOTRWSy32XXXy|cd+EB_jX$CRid2<y3XU|8)M`;OE1FehA{H2M0h>bW7kFY?!c%w~}t7fs4YXc+jyjciH-v^3u$_tlr|XysGQ{&#>-ofrVL1sOXOjY>EDl`o}QeU-aQB)pOz2(r%dDl?W_rUDhdOHR$6gc2CTavkff*|ll!$<-$H90(r~X=qt94Rj@0Te&vatbT$L8qij;^BK6k`0NkSoDAn24V{=HS|U)j!s`%Z+6BQbylbo56!x(?&E6q!hbsvNcxF!mX2+Y1^1I3D{ku7NUi#cWL61vsa(r(dd-H$~rDu%BL_{7PqYpp$l}kQPe^dGM1NO*k3kN`l0FqT9ieAu(0j@q5;v(B$A_O*Mc<dF2G7(1TQJ1x`911Ffx*K8@{se1w_B6SAcQS2ILCP&W70mb^HkB=BdX)FE6FOJ#d9z2<XYs-DDJaAhjP@rsWt&VS=-G$>4EKLrpAK=H<+^Es{SLYfJ#Jw!_TkWFTrB4=rqhVr`yi(5+U*}(rtgZ6jQm0U-oNq<JV)x_uP5>~tHv3LDx8gPAhc`g_WC=eaRbnUlzl;sZ9-#H`)o`2KRy-hEdBsU*FmLu7&e!qR^R*f|80v#2878G7p`n~<~($R8M?;j$2NsAGU(%FR!wMSkqC;K`{_MKi>U4&YixAQcVR6UDO8Wq{PdeA{n)M^54jdGoa&~Ni{D^&!d;c6py4##Lxp98mJ@BU+QaoOo=iZ?b737lug2QtnuUeGQm0}gcVT2DP%nN+Nc+3ht!f>R@IXI|H`RI>Q!?$~3C^4%?c0k^!P{>LiJ(|jc5O7H#T9U@VNE`o?bfn@q$Yvz%9$pS)2vA2t@YeQ>(vj!S01y*=D%#9QD2iW%{VjzGqR&@kH-&SL7OZ`4&KOrcvDfJy6d8rSga>81##?^*ks}pRi;AM67u+q>{u2jSBcdmJP8t4=g9<U)tvIe9PEFu_(LHwa6gA)|A}roUv>0Sf`(9PGucXlhN82Izj*M#;cb+Ag9`t<km_wuSH9~(vR=0==U^UG?KZ4>(3n#bUVD-m%)>n4mmv*XJOI;W9W-Qctlsssv-NrT9%4hk;zQ84y<+b|Cl*5Fs9m^i+9b{`G#dl|mWWCHdiH(uS_|K?)D9PY$-;ZXNR2^FyYSKNmYQ!VXXyo@2&X^#PIFzH4po_k35m3Kz3u2#Df^~s0XTjdVOC~+i|X){6qGMkM$Jegz3&bm8l|!iuj&d~3?wscnt@u*!I)$p`qurVr9YePM=-2g(=AqqUQztI<pwW|{js>`r)oJv4beNtHz+>5+qvmMaA)sjBk)PnpCt6aV@(8s$4O98X^k_}aQeK5v9ty`WErS_a^DPa`FD&-!*mcGh#hh%oEtBi0Wlx+IQ=cqtEhI(MZa-QRVCkp4WOdVVS=ltD%IP{?_(<plGn|-0ZEY_{Of7FkZ}xI#D-cIF06RlLKrl)YeUYk-J~t9y1I)}T{nd+H%YIRg)-C?lh8U5Lr7_{Fcu^{O&`)lAzt}?LH?bDLG+4{cLLm{nkrikV^z8$z)&&_tHHPk6;ZC)0cekQaXX`a@{PO|@xSaiJMx#AhNg%{F;;XOOo?QEg1Y$Gfo$a`A7!Qqa^W2sT(^Jve<!3pF32VcWL4qf0K?5veYJChuB<~E!|SKhM=CN~*-DS=eK$u=3H;H!5de0TA`-q7080|DlX0WFD1*BU<W5zx9Z#Xe101mul{%wtjLmeS2dJ@3($OZu8qkS7@<(R6$eW}YM|{mqZG2O%hE-tFX7h;akGIadTGpP=Ep^Fqd|$wPjx-lI9OUP3b<tt`I=m1C>&Q|Pg~+PZDm0h9ucCKRyhxZw+EgH}5B08fik}MuD<OD;QoksDXblE|RY}54(F$;;YQBXctXe30cEXiEo!*QQWF^dLTvv(2GcQ>TEJ?0%rBZ*eJ(xl?WL8OrA)4V_E2|q-7$m=3duEyQcU5I6GuJU4M$zc=uk#Cd(hSl5P*UGll$|Gg_R6LnzW9py&kyh(9aNBQa1dz&*KJaq95MHnQTZteFSig;qCeF*W=2Z>88I-+$D|#h^U&wR_u7_NJb^bBA}Ev93F$O(W$mbi9NBHCZT%+yOZY%kmy;nP!e}Y4uxed`?`TkB1(~EydbJq!|1r8?c6mo~wfLzJ!rX(u0|YgP{1@mo<iVxHgUd)?MA$bX;AAv)-s!GpsSd0twlzif>uSaaucIGInCEKo^}moXmCF*?zbgt<an?p9<-#8kQC*}3L0WY{=L+J)AoOXXrE`MeRR^`$G%hz!ghhel<Z)zVj1!SE#K&k55@&f>%=-*^U=nGQhy(wAIbN6!f078q*d`<ghfZkI*V~tWZG*z3mQTO1_De-RP1B1zJSd*%i@3ZZ?2ZI>`tsuHd-?tq^eIzYn&YC*6z;!XWF&Z?nRLq-+<fSRvo&jO${C>|NF;f_IZ;{y%0{aUp6y9@lxjz(>v<fCA0V=ooV$T{Q|3#yiR+SaU90zXcIjc>Uzi4mtdSlE%Wzk~$#p7?i(P{Og9eW+Qbl{vw^G!|Kw_O1m_v1qujw8sm?2G4DU4eyoBcZkO~U+`LGWpkNNzNbeLP_cMgJo#$Zi02i(lZO676Z`i5$Yxmrom%gMI)#tOzflSd$tWOD9StgNfLC!{iDQNM?30u)NN3r+hY7^=T?>;3oN$tpd77PDN~ZtUiFy4obRncP@kt-VA7j@S+SkN1|mi^5>>`LkIFm#35cUmNOGQ@|>T`i^b$QL%5KMi(#mqVomv)2l>`zSUun3AnX!mSjT1NWNXj7GuO_^mJKg1^TXgwZL3k6a{;bk2+r(4rq0}yXJcIlSqNo>b2NA+h-&(TG6xYYS;flrrjMTr%G6diqQTtWKGTBlQnWDhp7>O>s7**Br0l-CYs1e}Z?4cGUS!xy$ha;o21%@giXyqyy>WFWV{^ko(cW}m6000BN47{!=?peAoKPeSQ`GXIA<-^L*REgVxp;~Q2EQTMVJ*(hX@iXJ)8qCW&^dR9Gqc^CYh>IJz}Ts@R{WOfi~`1218hF!Ux|5)k78l!dYIO&D|wJUZ-qP}qsd0XjUym@%D4_kVHfbR#EF&hLBYp?zYJoJmJq|L#DI>4HTy;>y(FSAi`XCxb94w`)tHjGs>7yW9;M0aT+otkBH$>%mE$zh%>R1vBIUB!PgSzU^fQA9yR@JS6jtze!jhu7t1x1llMrC6J{Tvs1STV|FHfX&z`3#L3kT}=x&eEquqMAR(rfEWcPNE>YpDrJJX_^e>{Opp3&sGcU*a?XSS5MGk`URV@<6=cl$E{Z8ON*H8Q9Q=s#{+rBnark?;soGh{{-d5@_{BCZ`&dDT`~qFxgP3e9sf_eKmFK9yCi@ez9^U&aN0ft;>yzsrfrj`z9Sn<%tWTSjO`&`|@tG>B1056axT%BGV6qlv3O$lDUT5^D4LQ!Qjr4@;xQ7%50_Jk@Q70FcxD)eicnf$&NCUl?H@E*S44A_BOyYXA|NOzPbLWj6c74#G(nnLd9PBAhzEL_3-)^1eSRAH#@;k@BXgLe{&rtUZaZ%4r&wK18MUX91kxoou>q~D|0Y;i&em@l97zzVBDe9<bwaFBb0wteGtMhjyN3bO=fY@0(<lAyZ<j=!>iFrkGzm!Zs>q;O8+Atmw5!!LWEbG4iU%6R_Oid95{MO_Ud0&+~$bUf+3{(H)bugp4oz~XWXke(L(xBt`%|Rivk}gP=m;yCQn;fn99n1<WQUwuAWwv<!>A`pGWY-AqDU$sI0OeyOc$xV7>iA-tO*nHEPNyN`7EB0j+t&u|fzZlIlYlJ~#uk7u^-U{mv5wq=tvUfiBg<UFZ+9#T~}5K+8o(we`sdeGeyQQ6=?_`Q}u#^Zk>s^wkw`bwV8TWj;ms5b)!V!ar_IZN()LNiSaFEH+z@G!bU{dMe%l)%;?YQ|2O-385z}I7G_E1hsW!(H@=Af)>1Gz!%vovEeRpsaJA0My>i{S{eq@-H<JRZ7^k(uufW+*Q;K#ae$05gMFb7ZQ!fcNrcu{nYWFTP?72fp`jsRN=DALPjh;MdHUmX8ykvt7w=I$L<{SmxJR;rp-in(0|Bibu|;oNSrmXXtzGtcst0FmM@lXDH<{a>l!PkG**d&KZTms7h6Yz++<)oS0j$08h)Kr+tB&Ua0mhlk6j7nX<|^=QNC{qCv)72wSV-tq^;`6(fHR30hC6A@{aZkB&NNgmiJOMNMz@DwYx=}m;oOaU0FUue8yd}^W>DSKMmtu`u<kr%)%7*+VD+&~)ljQEOE8<GOw1zuH*N6HtulF@GnZWLu#^o3>yr|Kw<}5b-UGN0Sv(aK0a`6xgvcN;zQ3L{D!WV*=XHCTn25ee(~oR50T*AE`B@LCMCDGw^sjG~a%&RTE%>aWkszF~_386)!``j-JuZKxD%#Ejpi29-_YFq+OBKT3+W<PYh}s+7=@nfa=9M{XKr2|vekK1ZJN>hvys10J23($_(jj^nqNhJ_cD)I>My#S9i&?9$K<4A)#G-|ZMZKG#j5><77ODXp+jz=p<@|n!Cp)~H@UnL>miqg(d^9seYA?L1;1k})9uY{PaD}=azdI7ffbqPqLpsoL5aWk%7<<6m%xL<FBj{lP1ZawS+f2+(Lww5=IXkwRt{)_AJX0)(Cj(iuHubCAX8I~5HGieB%##Dbb^lKUSrz)!(#S7!-Xz+lskW;dC_gMo%=8N~_M8U0Sg7`kR(j#Xu!yYgN@yi<-1*GPkmpcdmHvshsF?>{c(2`PES^A30U#F}NZU{du-H#7o=-BLB}PS_TgfwACHulVhe2Z6i?tm?yKU?*OtGf)%uAka9DaWk((l%fc7<UuFKn<B<SJ3cga)_^AK3THt?1-NOFj0LqVT17yWxyI3{`XB^d#UHCWmc(z+OQR#xbh~+_y$D+60;<9JB&~aR<ytp$QeZLo<(0Jn<Xua@qPsmSQR7{T%>&{7<;PBRL(HLuXQjOiXLgS6#;0x?0G(g|6Ipt@|eN",557564),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
for _,q in ipairs({{"Airport",20230},{"Copter",47618},{"Guards",16821},{"Convoy",11461},{"Atlas",25206},{"Heist",44655},{"Showroom",20155},{"Yard",14136},{"Market",33938},{"Gang",35085},{"Perks",14500},{"Aurora",9288},{"Armour",7314},{"Liberty",24394},{"Story",19570},{"Motors",24388},{"Region",57655},{"Dynamics",27658},{"Geometry",149141},{"Coachwork",28461},{"CoachMesh",16032},{"Peds",52607},{"Venues",15809},{"Midtown",99806},{"Shell",10074},{"Wreck",5982},{"Scenery",12130},{"Traffic",89382},{"Mix",24138},{"Display",29408},{"Force",31563},{"Cops",25333},{"Teller",19676},{"Life",49895},{"Hustle",20460},{"Shine",7097},{"Villa",38090},{"Estate",114361},{"Radio",14955},{"Guns",39183},{"Boom",14919},{"Lamps",6068},{"Roll",6068},{"Posts",3230},{"Dents",13927},{"Lock",13270},{"Ride",23753},{"Boutique",45994},{"Arms",92446},{"Skies",13849},{"Motion",13684},{"Photo",22362},{"Opening",3838},{"Moments",5081},{"Water",5644},{"Prompts",10854},{"Radar",10349},{"CabinData",56666},{"Cabin",43780},{"Chase",50296},{"Rivals",3109},{"Career",67473},{"Phone",67502},{"Rise",10341},{"Works",39053},{"Auction",20758},{"RoomsData",44402},{"Rooms",3190}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=all:sub(at,at+q[2]-1) at+=q[2] m.Parent=box MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
local free=0 for _,x in ipairs({-14,-6,0,6,14})do local a=(f.base*CFrame.new(at.Position.X*0+x,2.4,-9)).Position local n=solidIn(CFrame.new(a),V(2,3,2))if n==0 then free+=1 end end report("HOMES92",id,"free places by the window",free,"of 5")assert(free>=2)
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
