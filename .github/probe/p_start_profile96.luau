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
local all=buffer.tostring(E:DecompressBuffer(b85("D77#Bppwxa0MxYts?$|kRIrYQxDEWEe-*n^`bPcCCL}gHtW*SD+Rlr~;Rp2O!p$c)#RIC?B%>wJv#+>BNwj(qRrMvLxVV%;0spz&!iI=Mc6WC+h2C0h!t|%~r`nwk2WbVJ1)~KZY{DRm!7$pSIg^wU;<D9VOlulywhYF#Z|i5+TbW@MMcg7gq9lO}<Z7{OF@AmLycSoC-{#M<>u(694tU@K6A2}d_&`YmB$Or)N+Tu<lsYJ(L@kxUgqbu<854%7W4bVHP_^34t60S|gC!c@3D0AUmf5s*R?T9oYt^^bjLp=HzFM^z4I}T&w#(z|wQ$Du(wCaCmh_NWJMp!cM73*^vdXPgv`Z&_tj%h#*BE0-mWTC0f*${&>a@q1r940Z%OGIjgAogOLCyAxFaimUwbyxCdoScA$~0qb=U@H$vNWSuRHJkjwYct)9@2Yp{;Xj%YmBvAHA{9gO*Ndg)~Lo=+j~FDwqm=HHV>p)g!RoRre$oki)CLiI<bncee20zY1JBA{gd3h?yJ+<S*zGLcfQ=JuM;h{Z1wCd+xd8dbKN2eg%L_5NEpBa4lGb2QNlnegpvoPsf3aRN)<4nM17``vb0th_@GomX+$Xl115tBqag!B$At|l%PMwXq_z1n+bcw6(F++uPmS+=Z01@ml14Ey_76Y4uUQrEE!rcG_?U*#S+C8u+I+L76lN)nQWoNaog(Hev*6D%CB(H_oAT$Y)~xf@Hq#bUt8u2&R*N;JGv~ipV;a`5tm5o*RxQpK)1>86YAwy2$2$(zne^6DEL%&_f!9+VEZ_yxG+i)YGBQ&KhXw{C0|WKgW0>C2Bl&8nU}pXdYgX#{_czrh<Rz-;-k82M*S#evXFBt}EJX;{h5SBtFYUgqQrBx#Rhwy;PTD13G8k80FXAkb^i-mTg0E~lOfrq)*`h7t{=L4=HQcLn{(I|RTp!c2cI_r*itW{(Wmu+_@XgmPqqlWHu`-1gxTguX$@5GGYph+YEf~(1i{+wSM6~34&-Ogt5lN;_$j3RZ%fPd_kK*E{q4o}q-4`M?*H&qy#@ecCtav&j*Nwd9w~BwASF$(BZ@N+3JPw_)_s_=6VDH@gDB|N6(n)U{d4`#xn#k=#w(&Qjt_gjeG_r*p-+014GLcW;^3pTmyq*css6s9ha&fZ3sqWE6{I-yTi{8fBolU57d|N0SH^;-?*?bkwX77y&&PjpDV4${!364~?5x<Nr!RI8d^Ewr7A>ZrFQu`u`X~v?Ek8}=7`|RSY@toMi>HS*l;#svyuV%5mRl}<1Z5d?q^W*usVofc6s$FU`rqzyg57gJU^=Zxab*(vPTBfzGH`5y5i=`%g))Z0aOw%-1lFWD3$8RUS6nx)$-6l&aNhOBe26ofeO`Pk*2l4UFI8n`F3(+=Ftl51bnmApZmK<@EYSkEmL|R!WoXt~=xa!-+jXte7C^ApVh_gnYtF<|s(Ix4%IFa>rAzj#~Mm26i+}4RqjXk3GX?F3`oY^gs6t{H^>M8d2Ev?#qy)rv}_8+2B`}q2fLg}p*%^D6db#AIpcUN_IX?cqKLOrxVO<|v^iR8Y{^W1lS<VinzQKi{DQI6e*zeeTRaBfy6+{b0-b+!{y-<&l?rwV)bI2DEkjZY6bUbo0jr3neA4xF8F`|J+9m|~d<u4L_2Fih8+xnM3DzF=fB+Rf~(BKj4K1*0({y1Cv*UKBSk<UP*EP4}PeJ$&psBi`19eB3h3Pw2z!3?lbJzRC^zxZxdsgnu*4ST@IZc#D)2RdHU|v4lM{cAJNa@#EpfVOD!IhFsHOC?VOE$=f#Fn@nUiNs)WH$k#o_!X-lk<1ZRAFy2Cj2FGK-P{C+qWWIyO##;dKoX)|~_&n@FARhh*cHu^R{@FsRuXp3-3vs3|42?VtEoeXq2$XoQcTl|aQ(JSTI@gN9V0b#sQ@w9Q5LM%vk!NErWMGu6ph5~FD5)^L2vRVqkirV{03|pWfz4BA8Bc4qOlJ(k7Sqsx!?Hm`NT=bO{;gmIBv@etDOiC4O0=NF0uD+{kAji|O0b}Wf)togwd-}oHq$1}uFbU8JZY$8U@~ys=i55|`4TFH1E`?X0tJ+CfB{OVP;x<Oia-e!Oe|1ANdzSoN+p=)0ZJI4L<c2OC`~JrCKQxbD5ao8f>H-1DlmC0_007e@y=Ms*INvA+!l6W$bO5r=JR&r;&&nVl$|_m(9o!G;NIAc9tewl*pW;=^Z)bzyYiOr0CtP4<fQVcAoc?UxgQpg`T=&}#imT8)GT@{%0*XYe03GowBm}x$B?EA$FcGxPkFp;g!*dkty;UQ78sB+J+IUnc4_S*o0QOn>55^OMQD>`hCjpC%g~i!Yq2{m#@1Sz(&bELXrc24Rut3P|G%X4hTT?6Y0Y2R4J@opFU=S9;_HcBwsT)(%wC8_Zcj*4<Ud@ZDI!PiMK+pg(!;T$6FZTwrjS)F#g?JU^1+!%EN5LY3#B^IHdactjBl1*n`x#!R&D--IvLjbKa4(>YcVK>>W#%N%@>SJgUK+MmM;&ntu;TP{(akPN^{n#R<*_U2F}mdr#9rCje`@;={#@ycxN+;9h|`ZA$~@lvq3phaojei#ul+T-X7U-zR>0#*g5ER<I`{RA{)v6Y?0#}I&V`cb_1F5tn~4vH%r+<*WNUmX{}hj_P)ldy+W1FSZ4ZKotHK#R)`X!;E64X>lJ!hiM9_HskI2vYA41W;)t>uRfv;+LSFBH*-81j35T;m1H<g*q$nsVxNZ|^!i*U{*t_>!_Z=77B-gR<`JID{^b8&^gi*0Ux(^=84Hv&|ZsRs~jY*Lnio80pSCwUZ8;}oiGkGW*&r$*IEduO_JOfo##Ec41%4*w)`~rRn=Q*7I;>M(~Q$Cf!XlxD-L1;SMn~)MmE{c^)hlVkesgT<S2XY?rjgecZ*c=|B<YKj@)`Gal4)kog<?W?nv1~EqI|jJ##CaX#vsswq*E6zyt@wuhbQcYt!oa~b6zknxL|X=mit<+6L_C`fgJW_T-u4N*2C(nU44HHx3w*P2!q7&Dh>Kazx<!$HA;#V`rZ;&Kd<sLC|5XQ4$i0zea&Qo<+}q5n=iE9Qqlj5}bWlFb4O%9nkcSAs!D<Y*i6iT__TpT1j<Jh$94bIC@Kih8HX8(k36E7jwntuVk*i6&SWCrd3<D!yo2iz|1>=&9Ul-ZJ?jy2!I%BtmBbyM8X<i3I9`f;x#+-WUjvzLjNVlO#ws<|x^$eSi!`U9ov*s*w@6A@~YGSp`S?kPVjb&P`OUV<RrLCS?Xx*B3sA+d%)mE(KOLf**(^hMmVV!+n>x9H8Uu9uSIhC9iutx7i%CLn630n&(ni!6Xg->?IFQeMkSku?qS~Ur0YOlSzezqE4iK~gXmy9+^SgzZeVD~E+S(D<E=oZ1x=4JI>TCw%M)pXWhwbeAMT5DFbREjM|ueIpC7sXf0cKrB<i)<XUO2xn!*kX5I$kEt&TL?5QRJ$WNukjYDkMl5O=B#4(>WlAdJ29=8rd2M~6hbKjBa|qcbG;Lr*24DEI$N79t{29a)*G^cRO?QJ_>d(SHghpZs=uG-4Y5a$Ye*~^%NC4X*;jil_`!%02P&nodVL3K8n%|^6Dm+AP!geoTr0E@CS2gs5f~UjaYaVI0-#W$2mys#|7vebs=oTZhA&M?I={}D%#!7-V!>ESb=5LEk>x8-TI+?Z8o*U!STGigMMSGsGdsC(>zZs`Fw4alI%6lYf2r-PlyvhJV_<Z2bXZ+SN)Hc@PT0LX-_!Y!`mXaOeDfz6IhXvI;~cD?ZsZ)vWr?iwD>g|q@cOxC5Z~aU$SINI<_81^q!33QhB$_Mn+{`=g3?kW9{|Ne=xV9Pd3UhR>q@atHe$!U#tUiawBPDUnI8(}d7%!-*n8M14&i3mHq#7Enoiix$<~cIT;qb+4en_|{nB^eVDEi~!l(P|K=D7JkA+Z)*KL_rYF4qXq3yMw?_j_cY~1+9q*m&eTz-C5am7%QePP1}3>zLD|A8YiWuDd8Z6kGaTxEmPfuV}UI^Rk0T(x>EJS)axHRhhiUIcT4NkCUc00AZPV=d(C$jAsqfecV1(}?6DkMm_vyhF}G)P+nEtGCkn_4P|k+xB9yXgjmN^I}Y9Q+rzTi+YE0bzWPFrgLqYty<UXYgK>A?2?c1m01s}I@q^1o4UTOS!UU8P@|Z|Gf!DY%X_y;Up{`e?sCyrYdO=)T2+<Sx>Ri`E))=jD;Hm~`E?^o(+Qi0gmhA4K81i1C1`*Os1zQsLJKg3fmUe7>ib!q7quBimg~eAn^`=$5JWd*Xt2TAAZpYqV&@J+mkhdP#4l{9%y1Gzmg$Ygjmcpo>LG~M5%+uuP5<pdj9@m$eGx}oM`Y(e8wY_vAke3eW5?JX5C{YU^$ur4Wx(Z#+8gBmece(ay-^HlC?0~4pE;AKJ{>fPTS$TlApl`2@%S+7<X#<f$`hk-*6zZumBM{R*YQ*oY{@O$&^apJRvrgMu2Hh-Ox{L>nIjIb%S<qo;%6JhZ8O?5HW*4z38k^YJ^!hE8I)&|qd0w@_nOzdvI8l$nwT7VJ4lbq&|rcOdeY@_eV8FAl=P}#YcsyA7ilD#oTnzb_eI^-$i3z{9DQLyqM7yK0$(32MA=#wqwKO6m5{cGWNR>;7L#*Hi+LrDDo*$v_#Zj3lu*sfO6+_5(cT{tDRO|H1{E7ngbh@{10qZhcrXGA7@+fWAvbL=NZ1<9{vx(TXY@9nLGPii`RW_-h@%JbgAxcKknmtby*NJ>BM+IQPshxSq$WUt4yG9b5+x9nLZE@kgc1czC`}@ayl(?Ip(c9*@*y?tM<LDFLr&ry!i|3&hLNZFd}iFljazislFED=I2(EoEu#dHbz+==Kp+l+=yx1Ro$!I5PM9P>acaWg1H>qH9=MH&TjI%87Rcr{zRpxp6qNz^!9Tq-H#|CigJAG6c{J36^kH7TgLVhE2#~Bm-w1NpbHn=Z{}jICID$O&+vX{8qXL|CaZ(l3oLq;&M+wJ~>}p{#w)Mi<y_c>JVy~pzHh*)!bw>JEa?bf+e?IMwt5&r|z_BxDXMZETvpai+-~<AGaC!)aU`4VwsF9ZmKMgk2$Tdhx1oPn<BmX#vAqQV$ZuW=Q*jP!el`Z6GgsU}j6kBJde6|INB$}G7+T-SNG{5~PgnN=idN~@s6p6l%`$GW$WKM7s9|E|zi7Ein+9s+Es28iwW>aFtZ9II6b1kRNi2!gD0T3ssYL09puG<#VxAzy?5*&@)kKNaCI_{f38|3rx;W9=Vt?CWb`6bn|x{Wf^4qGFm!U3b9^}b-iT&DY36ymO}_I0*nA9-r_R%aQ>_I#WRw~*H;uDM>4jcc?@Z5?r@zhYqre)yM^Xie{Zdp&U!b~ay<F(ujdVvoi!O>uVZ*F`SW`4XJj49hewhI$9g*p8g;alU4?{-yRYi!YKrij?NMEo5LUm1-*$4O=oyGng!cFB!!YS1$MU4Hq$0)7nJ>SXQwX4w!H&_`<;iECvCCWvoTWGNnjlp!5M&YY80C%!Q&r355_!GOOL3X&AG&YK*JZ8fIy&H(#w{*kannYSr~#tg);!5~>8HQv@Xjs8BLN2>~TOF!}#{R;ePoxwKhd*XL=sdv~_i=HKT1t#x1CTDv{G=ARlXTSEb$0;KtkvOs==4>5$};+zx!sNaD4Iw84<imEgrF{DCPJggYI+#se3oM2xqu8ABsh^ot}&TVmVdz$9nB1TY|ofMg;B~FlF0tZSIBupHI;z>+&aKZ^AI2RPn5<{Dwk@PL-9XD%-9hY+lJnvOi9d>S^Wlla9wzJyO;%P5JC}H{wDW8g#95r22Cx>E>5W)z0^AL_-$k*m`QwLtM123#r*JXFUz--3u6erTdcfPYPNijwJ-MQc+oQ0jh7uVQ(bs5EQ+mMjDr0+oq`GSNCgunyS2_EcmazY>fOi3}`WkM(sPACBd4wR<XfCmx)p-)0Wz8ymK4u_}2Px#49%P1GdHp?)kfuaAnd)3ERTPp8FZMGQ04o+ERs7wnW_Q=PHUByY8$z&A&Nh1*v5C{bNzB|d5q|t+n6}(;+AMxD5LXk4$9L~urI~#BNN=Sacl%H<z5UfD#f(T$hi4%k!1cDT}K`N{FwjMIOv;g|uOFp0PT~5#z!F3?e$ZmkIXiAU>aPx0okYKg>Mq+683hW`rFVojM-Z-VKLU4Pd7g+?rT-&>BfEsuhbyO}1a+#j0vMO;CYD^y6vlu#Fa(mR_z;%8lbcfzkDss`ZH}_#m_KzFMmR43=WaD0Db3c*Qnlz<zUlVRypWe-$VcdHH+8}+pHps_)d<}hoUemi>GtAz7TL{O<=y;kbq3`N=TPMfudLb>YDC8wODoeq~kk>^`MQZcu9xEce>+qiMQxTf%yp<)zYP5;-g4azZ@)PPfp5bK$gKg#n7&JI63P|AqB`#Ct1S}}Q#^ix|X{{AU(sC^cTy3snXa)3s^gfk>1YSUWmOZAnUUlF3S`*4RyVqkGc1wpTv&4@z?OJ_``uucr8jaRy`WUL%snKXO7+)X9aT>>Q{5l7Jo*Fash24@tcjr{{w+`rywij&=zSMGN!Cqdf9zP7#;f9g(uzw*L8{dYJQ=2a2VPDuDINuTf-$Drdy1yVPZJpD8mM<@kh0#g5?7TMK*?3wqR|?%0`>E9U(k`lPVTBv~gft#gzLaf=tiJfFYs-;EHHD;H=qrD|EUw)#>aaCRhRupHY0Wmp4YD{7qHy+4KvL$J$?BhDDIyZ*dJ=~s;!rl|rMO9)7j68KBD?cLnIcIfGT9%Esy%v<I4Kn<;<cj4tFrp0+iKGSoE~2MPX+SPgLd&A9v+xwAwgSe3)c{q#|Mz}zQGW-BF3%r^^oU0-gz)Ifj}M|uxSxeG_W4rpm0w)50b|m`Hn5E(5fiahKJ5k@lEv-d8B^fLHh6#FDddislVtsn-?vtiw=_aq8~@j*~I@UrSl43qc0E-;^~hSk!z*}YFk`*;=C+8OyNsQ^kC_mYL69Xdhh^t9`W;`KHP?eNm)1>UW4oUw|zeQH|0KLb<r6@-f=ol6vOdC#s(KR4DQ2qHeqFMaev;^w@&xEiEG$AXnIwP&3iE!k93WPsae$~$=;xL^6$d+C7EP{T?QH?n<HZ*B&Gbiyfdp8lb+gwV@eJ9R&#2qJ$Bwi*J)ujIxXz16SW#guG$_7%@)NK17`@Fvz?c|AxqS3l&o4(f2D9+MWJMRTJ}y^DWt9Q@>F$BCKV_`BC<o>6JhDR@K8&smg3nHDY1G<J1Iuay4X_{(y_9Hl-+fey*V3jleq#zj-g^3VQea(t$rKyZINoL@zt_=v8UMQt5IDsYHdcfTQ~nk5z0djF7jne5fKrQjq@OW({&L|-^bTdUQ_ClJ2djc+#2Ug(y!aMa$dA*OKMNm$$dF)0i439lv3=KJ?qQ>000001mi#$Bp{Uv#ZviT*xU!yWsK4Y&ZLuA5`-a^G6p$g$iTn=00e*l06;f{oDP-I3Q*lTbVVw|wtB3g)L2m|{yUBL5C3F|ovt5YJnj>^&wX7)(O)uJ1merWunGmVv~&{v0JqDQJ4jpBvB%x@6{k*>W8JT+YwnO~4P*3HBHg~<<4d%5KF?V!8!nnH+YT`HZGlVSxaUv}A0tlq5gu2*i%RfAGxaU%3e4dv0^{Ke@qC0^{EWr%d@)x>s~(E}G#F|5uzVtbL@|@pegt#)%hzPRk~z%$s%**fy?|A{mX}f;__xN$+*M)Rn95Q@X?Z}B7N@-qF2si3lLMjwM66=f9cWS$0iYNT{5DQPlb-)rE?V0Ur+z;_nHjIs5M{3i;`4h;8y(a~p`VWKt+xRwo7?dmy!GFN@H-J7<PJ!;DhTuXGVYe6hb%^@13lhxub+&>e0i3vT`TP%eOhglS-?xejm$4Z47?36<;ogz2}zE_4Yvu)J)v}G6_Qlh(d|w`3+%}<2s+wu1K|ye)w})2w%j`y`6fu&hfYtsEcstsQt4s#acl>3vaYUr+zc7=3lOOv7MaJkoHjqB<HDQaP<P$Aeb=MZRILL;5Kz$85d#u7a_+N7eHuf50CWY^@=?s)ZMZ0+i&uZ|Gd<Z2y!>FSz<RKNp_eD9&+ylU6+a%n;h@y37fGh~`<PjLZw|ySL-k*W*!RsaPu0#NjrTz%>dkdE`#g^JYUVv{a%I%+CpcHz%G4VAxL`Mz8gO$9(U(hqn9c#31+<MP8+fw_YA3wZj#d=pS_UQ4Ip+bDwLSIpucajW%-(MH8}UAq%e<M;I1eyx?}dS*E{vh`xb=Z-aOcZ&sq5UPuy3E62(m4<D6f#e`4EX*HS}|Q<gY}X7=bbK-xBOMSo3gRYw~(iNqQkauIarGr1-g8M2>UKI!G&Ip(dQ3ZUsPEl`c%+R3OgxFLb3m8|TtUCgar(DAt%up%j6NVZSi%7%w9*+7#Te>gCGOJV$C81ZUHKgZ9HBIf3nfh?t`1wB7|nP1Q+wc$A>z^wy3KYD~D|+;l$;Ro%Oi{e|Asamy*>$C^VArzrh7+MhTf5s_gsJcgP?_#S_SNDN(T$RK02ica}XS3IR5ELCZNI&7YInRqM<1EI}#!6PD};84g;i?)^)H9A|d5j{8Z!buZ~QbyLWP<grV(ikP>rn7V5u7T62S74Qq6@)l{#q~<ANKU8hp-C>4K8?^=%F_{rGF8GAY{SbX{GJpua?IAKqJx(g0O+|;K0smZ@^ov%YnjUz=izy=ncjVWF}aCD9>{aEwlM-Ri$0Q$_EW29{hr&Bc3s6Rxrl+*sBdYtg!-EJA^4{c!C>I7`1A7Xm7GK6PN`|p+sPXVOqP*k%aZrQMI;+Wlmpckj%`}>+)GGiCJN9ejJh*iiAg>bIgSwf!BqmDI+$~9>7%G6x=OQ?eZw+yA2MmeUMtWX_~#?q+vs6;TFDi6OZyy(4ZU+f*s(|S&}4ZoCYNhpvpmLT9|O@x)x>y;SZO5>NdZ`qmnqbp-VDC!V~NX_Q{#T#odcOZx?XdWU^nkQFUUi1k7`q;l=qyKFk6&PU}lbQ+NW}B(M%o50&#kT{Z$tHqW}*z8P1{|(517el>VE;>a8i9+FWU<B~>qxfXEC;0}fh!wEST6paZ`QJ7G0!lmbf{%!kQ@gOG28lByx_rw~@fGs*FRFUqYdWpe8N9f-i=XcMKKF5W`kJfdJi>EC~#sX<Lss1KkeoYS5Q*FS@T-7p0`7r^~T;^1`t_hg}!ZN^VsO$5!ge{FLp$C6XyJPZ>9XS}KeKTzvqad*7m=+Pg1ViPc(&(3;nxk&AK<Q$L&{hY^Pl3a_JM@*qD5x~MCB@3>EDovF<J-8zPMAC^VL&;wf0WNZEkb#s}*G60_^{N`{A4)ByuK|U#xwjoKPpS$q_f4{=Zp^WpK@T_VmkqyW&etW8#TO9M!}HzE^{Y6nE!YBa$T!}EY@v(vv5gj%4D--X23elswhL@QP^8XY2Y^k+Xz(WgC~v}XK7JTGEHFy+TDQZP38;%&4Gy!~bwP>1)#m_G5g`GDHU}A;fIsaRNNt&>vaw^7Dym(Y6}xCK{mC_i=n39}3y#6y^q>4XDyW*R(t8zsNPQCkT?pEZ{f)cN-7Wz(FX~QN2%m>YoMzN;4H5=a1kmwvaSoz7P3mS~r(%GKlv0BixjEBv9~mmDUC}_{elxz@U1gNBe&KWkyNbat-TV6p8iaDXl`^I{9I9E3J-|3O+O}sF)+i<{fX^20qH>c(W{+bOSPvNC`u$6nDL|_E7F*md?AsF(Ng65Wz|#TN)dEoaOziq>;=0~^3*yN_HTLeFv|m#buXG-{J-Y{hlw#Y+Eo|yFfL3Byp;Yl5fXaJpw;|!!e5ktiU{#f1@_?(X9|ax7OnXmusYyb1>r6}A*EVakNnF=<Vc!l+`fL?>1F>Qt{EaG*A~uZZB&k^-RuxLosijiBMlC8WC3fsla&a~$fcZl*KsA`a`LG%a1Edd&D)FYMdG`SA0he5S28qc9mR@&auWgr924B*>jWX7W9~2HisMN^zPlR;qPdNNft+4Q$o4(B~GMUTA%O5=aBx;6z+$QCrEaSx!6FRQmAz&tzeEscDvp=h1<O{1dRt1O^osUDy74;pEIt0*~Kl3yoC%9s<z0Bl{CyB!XN0-NE#>#e9@mTXwd`Lv|@!AcW`KF7hVdqoyISzw*6naN3Xz1TlQ79V;L_Zug%~Pa;gf2;mlFTt~|GhB2{JjX@YkV$(@ZRa0mguqxJg)vs<S|2Y;Mn?6EINzFt#<U(#nQ4lMB|+)NYt16>qH=Gsn&Vah}hy$7mXNPOGPnz%;OB$OKidf%YMngx!sDNk;M4xow3X5Wct(D;~V+lfSj$R@ppL%(t(heW!LGbqAM!1p|`$cot;eII-p(GSLnXu`T=4c)EWwC*r~VR{d$mtIC>ChZM`SW;kw>1#7Bt&Hq(N6N|z^RH768~DUXz6Plw6fuBumW<tZWWvoW@}KdsKaDsLBA^^mgKhsBe2ub@Qnq%jSV!3QP3?6in-yF`VC=Ho{LUwUwu3BT3S=!Ghp*5Es_cJE9v6duJb`DhNNyM$4b`74;P@Wr&SIbCQY^Wz^2XQ3pAl5F>>ttqd)7RCQ%#T1zXBUsM21i1(duRX$PGk3eI;--Ifyz5j`Ln5Oz0X6!CT2w#LUl9A1m|4S7NHiH9siXqmW_aTL->&Ib+PGV-U*)~9E{C;qSyr|A_+B$-KjS+92|#|qpD1Sy^Pa|<*PYR#b1b1<ebR|FZX{kuyM#{XHHxHrMT;bCOD|F(I^m42z@{n`xNd8@E;<f)4R3v0q|U-@sfp|GjiVlvTKvjc>XGQH;d#W~U5>Y<c5myY#}ix!i9)zlB9<pD4_y)q#gCL6#2$|T39QWcDgpk1W$%i}+){<CQ>1kIY`rX^3Rq$SR9}<0ce4E_(6|#=MZ!vHl5Nl&0LDmq_W7_jv&uYDW)VfS=E*H^0IpoF_6XX`WIT$IZDuUbp}z%amipZ>f&~JhRiIi{7NP75@NcJ0z%9Jls4ELk=H9!Kt`f$9_33mvo7pQIu<UvhD&g(BnT#ebkd&fs>t+rMr&al(Hl*yT-4R}`@VLS>uPZT-1wGYGZxZG(Ty_(o*hWg;_|2v^#PeF+s=z8?ZXjsAb0&Ekj8KSYbo?_?5%tq0;#&f~KV1=kW8XN(TdsLfy(yc)bdHj*!4`3pAhj9)la9lX1HEbl<$l<o7sWXmzMi$EO$e$|d-djbWPq^l(3rGT{{}haSf^X9)VS}pslGwnoR3q~9c4ycPebi((4#`}t3d_a=gN33^)Gs7vW;dh9Y&P)t*Gv`-@ciw#Y-sOlFS9+bgcLk(@A`K6lBY&dw2k_!*G%J%*#OqYV2PB{;vWh_#Kw}Tv%Y2RN*oij%gjtKU7S6x!~?6$w!E@I%Z2}6u9FXjDckT@#`bg0#Z{<#Zqm~wE`&gve9+%N+ncW`K;*FH1vUYu)x`F`4u!+mfvO;rOXAq3B3@F<*bhNU8Cs+1Mi%Bc*qH^F6R<Vs4+gMpgo`uhLfdk`mUU6_5n?R9y$hdV;czH5c4VuT_-6mBMX<*Cx(}GN*Z}KHP2&D+l#2lt0T*DC-KsNPzpmmVO1%!=_;sPeB)KhnBQK<3?KnQ{lmJQUCY&Z2u<w44Q$hosFl<B1(UUZnp7d0!@#bKgUEf|Vy@w<ufn3A8dwG+mR5PGPKr&W2KxS}$R<iO`XfTATw9HdRYoI;S)}1zhml|G_z&nF+i$OublE4oFZ4lO9*&m;5aQwEr7EpBM;wjMf`-(w-W2fB24+!$GtLKwmP9@&XC1}$bpnw%sJxs6Ihh}OLDQ<V?MCRo2T2n}uvl!NS8K_O%Uj`CmNOl-N6P^9^EUP&bbJnceeq*yq46AJIsGw((Bz-{nin?z|NKYS%NGlP1gVg(+8TeCtDJ}yBpaZ?TIBpRi+;*Y8|*)+EpH?^?EsrXbpdfhZzSgIEQ6-rt^a#`*TH+;i<K^A@Y}DDQI6+LO?%;kIRI^qU*5V)MBuF+rRrTG5ZgC-CsrWs0Wx*@LED1eFLyxOUXnk`?ubE*U^f+woD4OIG-@Umb~L?Wf(RD8r5&RpB(zb`w8^GB@yKRVAIG02Hl1V#fn9Ku{A+9k0Tf#5QpE^Jj>eY=o%8pC1PFL=b2P17Xe0=swapb2y>J4W)J9V<;W_k1Dvy@n?L+>23OgMgLk5w1NDUVxqCF)PCS}#X|7M38CqHz+6cj)FHy>qD_ww0v_bo)lON5o!tt8qZ8wBp70J1XYiG&#_|LF~z$_Y=m+Od>6kXLxhWgr9eiqF|%AIoE!s<w_dAW+q@k^ZA$kSeb)8-45M;Ik5b?m6%}W~EaSc0!}VCkbHUG<<LY3#%!?y<`*58`ga5-U_PaPnz_GQ!UW$!AizIs2oyr)9J#q>q*JC!677$BwV`fWS4sjPgbD-==fa5Q@32H1(MX<Cg(L;n-F58ACZiT_<1i$TgZHUv78)CvZ%~vBLLJ`u1G*~CrKe#<Qxdn1)bm<M9J|ArNS?vG;vyKD<z$gwlzvS0DQ%y+j$J;IHOZ|Xqhr*Koqr#zMQE@D!$jLjr@YCLKH_<o58hb+}U19gIINc?i8U^2^+a1&_PFV;&fq&Q48{eU`hUs$~jITqlMfCGB9NAOj|%m#%E1P(y2>&2Z|V{C7MGMOTfY$wo~Sy&AxZvIdTZ=jwD_MN26PjU9<7HG~N4lEu=fW16+umBuzxMjt*xpqFgBWhO)#Re+bR4?t$Kj-P(-s0fDAQer1yfyxjQ|L;`DDNi9V8oARY;rmlE0_lGK0j^>U-C|Q;M3$Z*@b}xI9pB|N`75uo=t~DSyJIEn$UkJ)WBs3vCW%E|d$blUJJ=jPGdy&>IC;e-_QgW^cygB>DP(%#TQ<fu7`7Yt#-bH|pP(r89iu5I$lmNa$;R|S{`r5xK&gh<!3{g)8oWJBfgEUWYxn?|gIli^nstjvhvxJ6AOXGw1QMFN;Q~)oDJC|?A<9y&+{5kcg)J67=aLvX8`M^0JAT#htCK3Rw;&T-iJ?fLnJ$YOtN=G5+b>^);$KZEc3WPZYW_a=eVt{>q11Ym{`x#UVnu(!^>h-qL(OM<UJTgvlk@v+h$X`hEf?;G3Z*6X<&J|zl)e!9el-d64%#>*1^)d))wE%6~W+D>Am7?qzc3VSjw2V*lt5^*jR(^#~`I(Vx%kfy60yE`U_0epFSp+znLtrcwFe*~u1dHm@Tz4YtyoiQcV2e0xH|D-PwD?N9s%FN8BmUj%23&zafI7+V$~=O-{)@DoxnT~c10*(3d|PNrV`Ik_vD>?C99c0c>gKdGi3n3H^;=SLdxmzhcpidKwR$vp0U<rRiQ=<cF=u1H$N*xUJMRg*(i+yn-*8|ZS}o!^bY#Ecnotkot}yd#Dq%&NT|K;kF*Xu8`U61Zjs4x5Py7{7sAbTNSon~JG^ejwrC#GWixOY8B;4p-yqR?&y+$){T8AZh?Cjb=6d#zat#FuJN_TLtKqv5#QFjiEpo5G`I;^V6(|?ICrDzjUR{a&Fj^l#d#eF)d^_1!<r8jUVQpQ;}IXGnr?vvCcr^ERE*5dbM>{GGP)n!Nt)zHHWLKC0y!5gEr1l5gG1`k?NGTzU(U=gqxMpG}cl=@|_72?RWBc@8J%?t()PLD0z@r2=*ZT4AV`IH7uhu)uF7(`p)l6bsLgOHXEk(THUF?_8fi5D}(aDZoOE`150F99LBfNFgKbV^c{z?CFOV8wZ}tA$3JzFh9ni0orDE|e32L@NY^q?>bof9!lB2jv5BeHrIlL$IjV-sfFCnx@3IZ6R3!f-%MyG%U>NVB||<`R!I~ALSMcoWF^GLu1G~xjY{t)urzrw090gJz4MtCkvBGPZQssn-(_~!Q>~ZxL*)%AUJ<kB#|-C{J8yO<?ZGSTipu*^RC3sB)7b0=lCl6vWg5;lXN09b)s2SG$t1iw9Ic1)I|tvvj(aVuDbY3iOmZ+%xj_^&kX6LK%{9juPE;%jU$JqIFC-d>6v_ZDQ1}?i$|COvdI*`ll652bjw6KouZ8OP#Ffl%3)TtK3I$vVOS#ENyBfVjq}Psjz}PO??k6lK{Q1(lL|AkAk-aYd}m3iT@Fc5{V^Vag~e#gbVM|1?5wl{4Kn<3(WCG*#R9gn^T?L;<lbc(0jNF?Tis0=XJO^xUyhrY!mKP*$*(G*(PJ9H#0V1TorDKym~8ss;$VPs=+*khlYNsk$IDFyxKMb2G>CuKB{;&c5xm68317Cgd<;?VO5dSF3w+{3{^v-Z1A_;4l!1jh0^230iCm+`f8Aj_t*jRBJ;Mh!-cuqPy$_lxnHxQ|ckg#jo_{k8?FH_!KE}1Z?-GcQcM?0rBB)e_7kHfTU&84T{;UcU98kCj61I8N3K67)gUSj{Iall70-=e`2q34;WU|)`!)UOtnCo;dL;q%wHojP2f18-iX^jSnWs4b3#@+e!$j59?@nC)Nl)KUdB8yNe8iwjH!`r=#3@CyT<q&BmwK9|n;M#<py;?MjL83zp69^I)Ji+(@#duIeZzGmBA#<h^n8gjOR8o7fw1A=#I>kKaa*ayl(IGGhEHaAzGbgsRxG=bdQ_b|c&xUb5mk8V>KLf770KMDV`D%n`=-yzOEfoF=S}PE+nga-#I4<&|2rMSTZAZN&ih1cSn6B90u5GWZoC%D%uA>KyW<|c1<|f3NpZtyC#^4C1Ss$zQcLAjoFu%sDffuLUf>J6zx2*LZyFDwWi;*xyJ7v=WL?<nHou*OdbXEu}b&a^%t{w=V&!2FPS$D(a0J+Dsn!@?Zq3cexXnN0ryz{zjHoMJ`yV(3V+@FVd7GI3kRSK1&Q{4p(H(QbI?#gLX{o^)hc;JHEg;4iOx6wmhP6Fkq4njThC>A}0jHjSRIHit@XZqHBgN=u0QN$lxVLV5mMJoDADMlyxeB1y)vUw>OfrwV^20rk>g!FexG7}X)l76%@XHe`ik7I6&rbbyIxdn5bXnDCn7!6?IVUKiwJEA_8yH~>Dd68eISk4<E@J9n>g}MTIzi$vM$UqQy?1@-r4^h-F<3b`s#HAZ_6T5fsZn2fG0mXY+T?(T?6(6{x`$$=DjvEm{ne56c5!1lXQ~zF~Qumr2h`E)Ver`8EpP<eHmFoR6g<w>!uk%JoGY7r!MC5OMpxI0ZGLo<Uf|b#dA$l*@X;*6vw$=3hI5*-Shx-*)zl%B0j$Z>Q5rqBSkMTtjr1ukNN79yJ3NZLoR#1?WoH@gohkwI3UOq6233D$>=Ap~w74#&QR*8>tnDY-9(_MO{Y^)foo<YRQE--{<XfZvHCv%n^RgZ`&;1y$@B(oyU2O7mrxrO=H5%Nr<q~{te{~$G<^MvaZP7U83=2-$vz-J}+&KxDM+fR~XX?C?`IWq)vpH$}y&8wC`_%IoVE(7v#01f-(7=7=~AQj;_LO0@W+;N4@*bS+U#pV@t)V?c2ifIiT)Q3%5_iptdTUT1Wm%*=E*x1;MMZf=Q;%uDR8l%}W#Ww5J9@)9a$D9CgB>VV;d@p4VfzL@^8w4Z{u(2Q6o^dWG85vXxk___gN>Gynz1{4RfU5uu&gvTX`milIpmdp=<532{C^MzjM?>gwezlPb@`4WVLS|o+dP?pkh|ZhO)5cIXQv1NYMcmya=9#9WQw5?#9aT&H&F5VPPZSHDeT>-n1k}x3IK|QwD6o0gu*_~X2s@2lQ!mR!VU8J<x#L^wcY%_wg`B1ny>p<aqI_cwe5+K`G6)oQ=j(vDCI9Cvs*aCZAExEqHj32^;OZRqx4z3!hKKIl^%ojyIEEvN`3N{LYYT^2$TtklsPIgO%b$QLtMn&!%*INhB(<{1=nIY19Q#SF3k1JfEI#h3W_a=DQPu9NuHnVr(A7TM(j(p{Bt6$O8>F*}DDhXlwO}zrmm3R#fG20>9cFmkumufG&kyc2Fk%Yz#z>e8LidCKoEvLWs-(-bn+wn~&<mhH&5=uL=)$T3Q3Vm=R4O71&6_ZiFtNAN?w_Lx!k_Wl`lSi#wk(km$yVeW)Eh!X2n=A@QU4zkzGgp*nb9D=wxm#}Rc;`x1uQV-H2<0gZ-y9r$POwXMr690PFn6PEXizW;NAhMU}=K7JaL?qTiG8|%rJfWe-B8I?=Z;Aq>PDm8p%Q8FX2m0V}{RKw=*onXQCaLD?0%R2V+Acgye-(!;+rBrb)%N!2+cu<xsER4kFc=k~oNF+X(P!)R8%ZDIAuPD6-)v!cV-KmU?OfP)!dB*i=ESGY4pn!a1bMXQjD)VJBewOIEDLMjeF4DC7d~TuUm;^r~FI&Cf@lU}Kb_Cchu>p{PDzVT(!Wq?7iASoR+&o6vgIz6l45NIBOx`&ht(gmk(11RNvt`Quy6g;qfww`lFESkC|fNR8ndP2yOR-%680ta=q<>0v;g+df8W&CVuq0BG;ODe7f_5VKUB(vo$GQx9rG7ZJK#vYBaJ9v&bU&Bdg;ZxW84NTrg!-q%->s-VY1=0=ynCgtv7sf}fuFb%Mab5Vj+O*$rsXA~5E-2Y}kth=1*ak&BpQ2+w0tfN5}7x<<4RK>AY>k`B%T6~v>C8G1bUMgi=CsPCO%rtbImpKsZ)gBGcZhlxhvSh(k5NR-gXEP@_9*Ph3?Jd={1^ZTLh#O5lQTs%Zbp4|{4W&O=dqk|(%IE2Pms|+)nV@v6|DNQ)Nr{(Hn0W7RB8l26)e;{R6lWoSBopr&R;`>$!X7MnQgGI3sMhG3aA$4M!QYw*vZKeMwH9Su0O=}oC1oG|X&_%+ByIT#jJo>;Dr;@<@TZhE__Ks;rW;~vTmkt6*Ueb8+WKm|a4iC`Rv<FIL1YrNJwE?h09lYY<6_Kl-Wm0)p&yhdv~+?*!q@p>Df@-7M+em6Er_#^7zU04iB`M?(y-X|1#!c0e5svFnDFfD=hW}`mcX#3)T-_Z&iXCkc}Br#T#ury@E|1-VU!pyCeYR(dP$^b1=upCb|sEc$D5xvGIy=eksq7o=3&7qE$+mXcph2ovl6LUc<x5B7HzHW7rWLnsz8uV072<QtaF^uy$|~MwL4q7GdRqP6J*@&pcCkn<OI4mCs2tJCL2f7>471#I-fN|?|9$=fl<5^i4Dc|PCH<bTmybYhh*J1AalGHI?W8C(|WNJs|cTwlH+OK=D;(1N|)GSz>8Q@F)+KwH`aQw{#d=_p({mRDL8SNdb4iUY4*O55>l8ZTpH0ls%(Dd0eSVpj1jKt$hrWa->%ZQ@AQE;m?o|QwUdN4(;`4jBSIladT3hk-%GdX8k8FY<;vOV*zTb;jd)N7K4sdS5*Fp5v$@yyb}cRn{(6M7HN5d+pLE&*RC7DE<dG)_DLD)BiDH0Q$d6!Q(&SHn0r;Tx^S7MHBJ=a>a*KNhZK!n4e7jz6jnRh#jZ-eX%yOyLxsX)ydkH_Av@A&|E><<;Vj1{_f=HovmIDz(X1rq-*dKu9)_G7Uy~<oDC2zsb4t7WE;7B4nv+PI{-)2pv`hA6nE=?dQ7#QV-jmRRldnjfS)b-^vcf5ckj;3-kYXfp_RJaBghgLMOXlyq^lLNQY;7hfI`e(rVv=Nbug?8n;DFb9#y)5By4L<z6Kruh&d`)uw(Qty{1`X)GCGO^Og^bucH-nrIL+DFWy{EBQKTAz)KS`;h0&qh~$@Y)J1N(}lW+Z=N-w6fF;YrP4O55u*LUM4eS86V2nw?wP>9YkAXnb0*<rIpvXL3q%z<~M|DdIG!PS4P;RlebCV_(cXUd&is)6xz8l}2MSY~YedW@Hu-+!Lc8cpMNqezI-~;a?>bMes#n5D>nSYmxXVQGq4M4iOPKh%H`nD%}$M<e!Xg<itqv2ouDr$8JXrnj<;vvO;)c0Sijgok=ldxk5CfbR%XI+JcsxvPRk!-I|M+DRlRjj{)(LG?7?ECp)~I&ISO&*sb*l7=toIGcZ`?JWo0tLA|}Wj}o~xFJKuDk;-a?u=*3+AMV>Uf<)X;#Nc6f)v@7xHuqA;<k5ySu~?tH*kDQV$meKt0|C^S0ik}f*4UBtA1=<UD4JZ3?j`%)yGoZBzC^K+xTYZxNckF-y?n9K<*bWYRRh*SP0F-l%07m&rpcsXv^g0^#{B(H9%3MD6vDI?g`JLj0WkD%SQm5T{WXgBPl3)80%W4r7<HgPk(zE{UZARJSZfU0HOGsWA#7|t$Uo#26_X4ZA7tjSViDG&b4R?r&n;>>dT&umAeqJjerKtUA36Z>SQmZ%@6G>bX&zP1n?4T9{AxxtEC7)Wh&xysfM`xo$OIDPl;vm+PwJKdI%FWDGoxYu!vCXD_9s3p78u)aFWYAO)F)rkB(5FRz);#|=BBH_?Cj(z{?`7{IqB9tY6e4qv(bu#P%wqQ%$>nq90yvryy_~Sbp{jCPx{ui)PX%@zbD7hKzGZ+@4j4cD`unJpy}h>ZFBjfwKli19!H8&POwETFSmTsbwAy>HWE7j$01Nhd@m_XR`9Eh*4Yh|9-JGREJSFkmzhj_5f6Yptgh3`&n!$I{CI`0?I4k$xDr~XW{IZ;>oSOfEFjBZ&~*2a_p}-V>zsDVP_!}pz?%W1=KZUA0p40}k92zbu}LN5I8*r)V#g4YV+M9KTjHO@e{SJ%1j(x-@;zmNij^nvRyF6KqDT4!f(W1yjhT6dpl=eJ<<S_d1}He-I&k;m$GrqR8BnsmS3pp(j^|W;1N#!e>CUq&V4NAoM$7<&7$rNZugjY~#u05^s+rc9YxbNDnc`bGS0-cQc-}K{W^)$BGa9bY)Z>J2pqoSl9^e5{F&m;mM(p{+V#N*?5vDztcbHF}P{Rh%JhZ-)HZQQLz<JP13Ev}NT`Eu2@^tlN4+FQ`kTB~cSwGOwzQBRx%;6f8vo>2z1cur$A{!~IZokh+1xNs2O;<*BZpAk_2xhV^pU{kO;xa%R&?>9_cY|7>#cfME=P%l%>e&2wpeJ106W_PfjO4C8T9>U6xO{y5Obg+!8{7L2@nC-#`ql}fV&KreOI~GJ_5ja-$Rr*kZRPHMapj(b&tQ=DN1I6#U`>tlGei*r)7g%&v1MG*@o2u+<1?95Dqc^-;P1`Z?{tYzInA#0-vktfwoq7r)Q_k;RmiGw^bB+ahBC9u1)Zni^g%-zjAmlz*>L-Vsnq?xuDOH;of<S!NW&;W1ma|t7MR$|<`R_S9$;-srPDuD-Ig%<VR8gPef{oJ)im=~5&Wsbewdb^LWS7-*=Uw>zKEtr%%r{L?Tv~o)3=->DQG{Yov0CA^4#P^DiYtsENZaCP;Gx}5n8C;2|d3GmF~lK4A)OTzq=j-WC!3WvQR<!{RdF50f=ROrb5DBUNNOj_uW{<=o*}PSfi#6#AlA<7Tcm`Co}cB$D0(G%0roSs;ar~Pi}%GkO~e`4N0Ut-)4|e-1Us62kX_Pjps1s2F|{|8(H7537&8b1jcHU%$DcTCnai|EKrDpdw-(wMgot)u^Qa<nqeu6=a|EUZaq@e3M*15;DX*PGK8F??P`T4f~w{?DB^I0a0fUQKJMacmR9<14vji~YBXSqLW*lKQfAV`@;48Adjv2U?UE&9asgd+6BWc$c$xxOemYKTr4H=%XYA5=+Nm8=w+rtNtOEtL&XzspX;0+c2D>yy7KPqrSim;hvA4=)5|#(Vy-WERgv^{S5lmspg~ad8rTl^c<yf0sMvy0G&h7`H>Sz<Vk`H)MRbwVp>330XJAYkPXy(+r7%?l%d!YcO=`=PD2Tz~LcBQE!Cc^NWz*|)_Dii>~WuS8rs46jQ0&gc3qu0_IRDT5*8m@mHDbl#n59uB%vFH0wSs@<S4VJhRg5k;!wQ7L3+w-M1xp+jM<%^4c)j{fx?vTvB2<L*DDR`pdf%wHtzXXh$gRVmABeUkhL(t?1Be|=ajJG6!SVSJj6q28D&U2SGuCs6!Q$7rEW<`vGq?kNi7&J8>>cL=rGh2H`+jy24!H?;Ug-fJh?U2kvlPDCKNJnk&4u#R<gh<iA%y6raWP<VlZF2cj23`g2W=_{sF;);I7H?NWsqyC+wrtDBY459?w*+}@m!DAuCX$+6+FVqv67!(pJXTa|_Ci`X5KJNlG0q3X0{zldk-^2@P-mW-eA}CUk5xbv=?h=PepB(EXT)hnzyhfG5**q0Y`!_d=4$&wvllg*!c8@NHgnv3wD(x^?J!j0e>^N3l_(cfn*7eC)~RiW1?+%(j<Sx0>}oV<sM+;hW7PK+ZzZyqZjl94f5&gb9-7I&p!Mtd>Wwlp<7Sq^KZsB?NM=yvMRwBYzB0{g>Q~ja>gvBK9Uo9Egt1U-8=wV?o{n-_F7{jaLFAro+bqV5doqZrwvSkEV2|Lnzje#r8i|B|_1E%3gO-v^7^9hvWN#euCmNkC7_XE&0+Mp+RD2rT)kpi20EM0?6o8zrWw`&gs;S{Sgrg(OVDv{FVvJRI|8t7WCt<0KYS6HO$Rw~)DlCnv)$)BcoAagUf*k5AvRIhQ2}z|XwA<vMqF(riWHo@7RiT$afh?p+oqlY)fM*<j>~wxAxkP9Kpai+2e6{hmd(IjfAD6s!IWU5{-(|r2elujd9JA#ZkvK}tJUjDr53@zZrBDOFXx?r(;fbsT&mxk_Rk%XLv~G3_nnvqA1h0|;^i%BLwJC$J#|GD=@xv__b_gu7a1!JG@wcJ_*u;d`iZ6n-2`Rm(If}EX8nV)l)VSujfpt@|0Pv-_rnCyTN@MJygD&wiTdA9o*PR!{P0jlQ8@Ava&7OgH3_>uV`Y?EuShEIW3_?d&Y;LJJk?k#-bHN3zc4NtcNf5Pk&BrZJq<27UFNricb~+cdAT*j1f%AN5I-}!;m%iays<)kw7#({0IW!Qp2I2QdB=aj1RxZkLynquF;bhc3`ITIXgslk7$HNb44I<@`*mBAKoo+aSMj437Ng8xn2LqlD4A+RLjcc8*oSK}ma`AGWFS1R$B}Xq_QWQ2AsiqLl1XxLlBUU}rScaYDIs_v&^#Ulas3sPHxX@4v6N<{Rk500X@xsc^;_<g!bYL&GhX#x9Rgw>XccYiYub~gxce=6eh^T3cqV%CeVk4DXy7xLBx3cM!rcgTxSfKZ&r}l<@x&89B{z4VD;QD=E%ps!<F~t~05k+I{1w)SzoH6SZCQETxUOS=Q@u%b_G%G3bfK75wf2MltXyySmFdH-~`pKBO<Y_<4LTGHPyRg|o?5|G3@z*yetI-`}O<4L%_A#l((aR-(-?R=eG)D25VMX(SulV(^Uq#P(JK%|)Ad5cSH>r*>5w2s?+X^Eb^fudp{c}Z`x2KS3tqvn}Oh@DYzcG__&RL6A(SRF3L#K^)nxJ;rv1^^f0y~E#w;)_}AMk2cLebS<ZIXX@-h6<2M$lAI?4NThX3nT5fCN_wQ41vza~h(lA%YlsXT>ljedj_@y3UpAoiWN5I{NNNtas3l-V3h}M4?-qEzLAuh7iFJz;Y#~uHGDc{a{Cwqa_C=lt^3T>Cc7@1sejxu-rmkgaHx6xOy1#OPkAXeG3WM=!1dvLk%v<@&Qc^IYR`_aKe}OK*6<LFu$`-d&H#&jcFRfJi!CPAT;h7HjMd>H1xy1?xR9n@Jk6{CWI2c%;S)06m7FsF+p}cs)4QKO;NU?@>v0`kUpc>r)__DZ`h}CfjnBuvWPrz0SEe&f%$JXQNYPLfV6_DG5GkN(uJYE$QwJPbc6j$Z6sWB^*HsLOl?~?zCa52462YCIvn@H5sB^hgrcCoGqftc^~D34UF?bYh6U_*065Wx4rh0XXv}jmp)|!n6YWt;u9vXRlnZeSSb_`gT-BM_ug>6()){+ZKoWofk%IbRX`P$T3k7)^7E8AtN82LK3WWGKs+w(z7<XbT$wxbf4jDTkcX;49McWW2JcUJPcPIn|$U3Ra+A?6_h(T${P_RaXF^hl|A33MHNbWhdh&p;}DzvMrQ@3r8oM<LFBS=BJF!{Fy_5X$`m2VK$q3*V4%(Y5>0YcIlXai*0_l`oG2l&njDgfer_WPu&H_-$}3J%4%8l8H@&LUIPN|4-!ouriDBc?hGbpMhu1-1q`mc{~XVfmdf7j4|d9F`M=pvHNnyR7KR5-)}4MU@ETMy4hCV#$_9lG8m0FFT8f`*##Kyub=|2c+V(-fH08ODAI*bVT)Ds(50=gZ;LrhPm3~Wb@4oi?@_gn>w#%7iOO$E=WaDxo8T2J$+R%P#2w3GY)Y)-%MaQ62{xau|~4H_aUbw2P}rpBTJrz{x#Ba^c}$K^ha|P(@Da$ON5!U4~u}-{CXEk>QEyEgo{B;*q{}lNt95JOdKBXit`2_$UI8a#&3*Eq4macAMy6;PhL{I*oHBfOJw_($4(pE`G7&hg)(F9NTrC<DB!h&jOaK&;nQ1zi~#s{sGMG)%+E#EFcUJ|bKvwxvUqba6RS8a&2qFyW3VpLaLQqnl&Hj(JKt0#T)#2LtzU-or|rfK7M2oc#{g(CPk^F~!*3p?&b5ip_)>cLOi&jW3Lc2>vJZ!nu@RXdk3IZE`0}P5BhEQBaln&;-|a?s!Nz#3evZ#31yF;3t_A+?#N+1xZ1C1tppB&~&D@k+zE-MyeP`{xVfsUaOF>u*Ih{1e1zMdi5NdBmRQYOx8lKC^Lj=vdgz;Q%H$zKwv6(hF5xK$BykTK3epu;Q?`W6fQ+MNF+8rmennYCI#jr&vrjV#=k-+R8Lte=-A%4Z7CJLk4BBtwc{*(z#jDkP3k)9g*#wa#lBj=JvcFR$K-E<b64NN(mw3Bu3cYzRrhQgWJPB?_Ys*qME7pUKh5l*cu(;4r~CE79Yin$|8DK4}z^^$3?xDF!ZJo+vfZcM_*p)lke^m#oMZvHFNc26CbXS;L9#E1c;gOJ>uSb~KE1@=%StlD@Y4F1%B1{=@@dKe4MJ(C`tWhQxm4>Sk}!i@%IM;&n{QuBG5u%=TsCF=N1l*?dJI+%y&I6yw~{I3?x_-lIt_KqKInEtWYz(C&4!x|V%kcpKkfhFbkSz)UmNajXvl=Yds_&*z8lcpRTJ;Tj?yVHEKH|4-#T*gOdX;lC5H7GimhprzLuIkd-+L}j`{d#IfdtD?!xo4Fc^4}GJRH6@;X%^j_F%j>n*``{AyV-@y)R@-Gz#Kj}c6KTXtA&1fOq%g-j>dGJ|G<j989j@;l?u3np?h8wA9p9hgu_aBVCuq<Lk7pDBV)(grJoXy0ouEAE*=Y+LRda2k~#!w9F#XG9)&X*uWp3aDQc3v&Xy=rAD@|B|JDX~Wv~J~D}#(=e4-6h1jJ^yS3Hd|e?_~x%-Nm7b|=m3L6(rsCG%f9U5mJ9&IdmW8J*_RSkof-MGZdnue4!OIVz-JL_ZtX%a6Re#^xpba?b**qZ%~oKUV8=14a|Xiq#E^w9A#;Wrf+Q^s3CD7kR5YiDA)2*Xp^=e`#l9Xl`<4XjDY>08QNy&ip~<21VcQ-!9U|zhmKCccmbyFTFX(-~nB`dl9%aWMLcVFOSla^+8bIs4?24*oOwv_LmC{7#w2S@|hqUakk?f;G5cUC_biQ<7u@45V4;x;eiv1^F#**m|!RzRlxjJTL^mv)LIN@Pp7hjYB-H$dAuNGh*50PIftWHO~$IP=Kq>?FBxB^kQP?XHJHLtUo~oGi{U9Bo{1D6P%=|EK0}%Lj$S%{xN<!?_zGH}*HW5X6U}Dy4<?s+xYDY{oA3r|;_R8EvH+;2c)UZ7H}jVyfNHj(u^*dXJEX>NQOw2^_~itkBhk#~*o#}}2Wg={hII8fUdPbAZ)=22mo@(Rn{DlKZAJP}z+bUJ5Ixy(Q4;2Ch7hh2+<tLJSD<H7w$|%o63$O;MH!xp_rIxbU>=Z`)9hd)y(XN9`4?8^dW!w_8_^6`Gn^fKK*(=;GKyyKv^Bx>aonJqr>qGB(`j8RdUuSN;<L>7)nF`x-IX$p7Qcq>WfOW})0=+;TxAU=iTm{fUaHTv8s@|lCph)z(w>*zR21kC`jKb_)?)FHE0JsKfB|KafO@gi*gS{N(aIZbjEH}IiZ^3m(kcnX0j|d6%o@Y`=3c62_G`%sby#2G$#&1<N|gG#oY@>6(ya$rzIU$oqQ5s;v3n;)fdD1{$j5AU^Y|uVk6Psl1>7w)c#Z@HrH<dZR*TF3<cWdthPZUglxf@D$(GQK2liXvEneHfUKWY>))EYxm62YLn`dBd$96m4S`BXvQv4P+Zq-wDN)qif!pAerd@0rNoyg;DBxNvB#b5Q)rVRk)_sJb2>udOhwlJBeOBDiJ;!wQcT?Rr4mt*?h_kFm`oC8Vem`Ap0YVwDaG~$v(=T%UCTw<uIl|v<<hB6!JDMelZ_-0aEOKNrl_}Gx#x{iJs-9!clW#xwelaSp-BZ586s#tGaGK8fudTBD=-(-^7MKB4(ihrwPAA-L$8lY6d%ff?&<Ii-$>~|m+;~Q1KW|F?v^YeMVp`BEY=n{~sI7p}tev*Zxme!~zHKv_y+V*<=<sNU7nP-XpgYU%sZyGlBqN>^^dX}Ul8s^+c&yaH-ibAv_Q3E$r^60l$rQ!nF@SCa!!E1giZrgHCIVpFE08gKB7lb`Za+pnykBE3h&r#uYos&=M3mc1Y&~$`6y#f+aJ4tkfRu<Na28CPDI&nJGBd^yPs>^eja$hJ?!=ddK1~pEDz=w~+K)m+dsMA5!6a<>sE(6*GEWEWXi}hRfvc2bL+?1=4uG+icjfa2NyIY#|x$&*GPQx1-zbk=JgK3Zf9;*~6`J3B{&GYpeh8h*}_81zi5#NgjZfC$CCpbQ~AmZbPOx)c>^Y#vJwQxn+(c9IdjAW8(-ni}!oxeJtEmwdo?Dj)bf$<p`VwTQiJVz2b)C$9Lx}@S!H3~LINxHz2)F-<`Q5Do6e{6G$EBo?J0C$Ri)+!m|A@sp}rzC7CpBgj7zjcW=gGb2PIdD#*`O(yKxD|QiX=0@<H3!klSXK~*3mjFY;dMCU0R8$DHocK!+Q5%5r+DAHL{XxdOtgK*?dPP9K`$oyQ7^%Bm-kF_cVj<3sq7B70Z5hv3GHc>OKkbomD(BmgGk_4564ddC<*_Q?-*}JWHNU#6_Tbt3GI^@q}2{9TAg#@JFEmY!)ZU*_+z#RE#v!|=PjMidw3<ALlKb%$|;2ksK`l>!bLN#+gq2Rmn+1a-9IBMAE9~%@$x;sP7s<2D2jNy6%uNw7%2XVsS{*R8t=p1l2sPIVrJ$Q(X$TU%yUw3CypnEwE`2MJ3REk@zhKUL{g;{um*X2I1Wa+$6;!$piXV<^u}v(7@12SZS7hKne2yzM46=rLr&<KME!t_{4f#CCjEWIJlL?B!AC$8cxj|n`rDa|(#ifx7Z(A{22!R!ij5nOwj>L9@0l?D)d*J|J~3%E1wh`KFi_di^T|4MPr3i;(ZfY{G_6g9vB&z6fB{rIWWaNUfAoJ-n}B7l@m75Rb(*>4w~z%ihS^vHQY(DYn^tDJC5YKuFC-A*#wvo06NymEEz<$ss0C<(u?LI&iUgWH+4CT!P0<c)0?2qLRlwqy0ca5&Fj_fEl*xLxu)~O15`oW3#~}s7dDj#b40V6RMoQ7kf-6Lj!S58F8)UX9nA)EyAJKv<S-X4?-lxP6Y%RHqF3ppa0nT$ptkFQbcoW7gN$RdKM?xn-7N1$2K=HR~VsuC&%$BBv3g1(Im53G022_TBBaT@U39lKEE>InEJCm=6zSnsk_xM%JbrBE}*|fzK7Ve4s2%{JZ{%-xAXMuRi5MWD&VcPyG!!AyG@y*o#x2PpL@0A|T|8BZT%MyTI;oSV~30u;aZ0ZR8>%L^j3$wZT0Ac>t1SW_FOt3E=ow4KEMCRMCFH9Suv!{2ks1Z%8)O32&ContLUQx}$go1y*HbcTGemOC_(S1QFt)a}H6H^`mXjD%G7gS?Z6h^_$<3B7Rz@5tI=}+K8v*Xjz#t8Skuk@vN5~fp#E~s{06ynZiNU-Wi;9pBTb<YFwNxZ1U=Q!M&)_lA|kRjS)DHciK<#qg&b4xKc$nvtUnOHje#EdHCg}Lfw2xW}VTV(rlJQs19V~^j{A3IUyfl+R7ud&0cU?IxBU&M2a$e$ZkbGXz&{{~%7O%nro?8a5qiMRy%=nbe%p`zs%B{kG=rAP&kk#S%BbXceBIRbFe0e}IUv7QPx2kFVzZh%+hjxe%i?PK=u>NW$Vd1O_&3C@i990W42)((U+_jzm5Rgm!WS&wBI3oQc?nJl~Kw}y`h9FF9PKPSdK5G0`7$-+9v?KR!asER;TIz0oSYT6Xz6sN7TiI79fp*G1sk69CQUI~3%sd(Po#fIh~&DVgfcXM2!tefi|1ITXKTy$UswmA(Vf2|ZN{5a6L=g4`!on{-Shv5QXovP1p+GpCuvEtck9`k|09vvH*G*Y9@@3A_-D%ZcyqqQc|7gePVonk9|KacbsjN_{6l2Dt(PloDQil{p}8lcxX2c|+^(Th0mUwKcl1*{i}KLdyZtVxl|++pbZ9AQP2W=d53G{VRFif#fTU#4m_?cWmh*vZRaiN-OCU+EYGq!@?Tye0dxi=-7QBm}m4<_h!!HoEn+jpc!0fs>{(f$sMKvQFM#=vR@2un;rugs8hO9upVZZ_%GAg~Q^SkqE4}?(V!KQ9j}sJ^Nrp#0LH1gLQg7Bh0hRnA=M7{fHvH(=~?cd2t$7`oGxjbgrCtJrL~@Bef3If%7HV9_bjf?oe5l@;+TE;LuPdiG?tmT+&)0yON#olJB<^onh^<1Pxf)+A&$C+fnLQ)rC(^L3@I@)&ERtjm+vE!2z@0eU0wfal0lyVPOpBU8kLwIl^@w57@@Wdb6H+EW2ohp+{c6M<<hjG!CV{0w1rB?f7fjjf(4N$`OhvFy?S8V-jwPZUO}k&w!A5A$N{bOe><r)Cw7alTnTdO1CUw(JK@42VyTan`vj=uMu&-mi+KF?Y3?KPx`8g$o|KZsEwT$a83nU!31v-2%xqNM)SQ@Z!8KnjkQY6dXs#eFeIh`o!mNi+T>F21kb%h4hfERA-#qaMC&+17UZA0$&zE<h1LvwMVfjSNz@u2KA<dNg(GrS)RdV3tzo?rECgkOm*{)Ta5cHI_5aT0rv<+g*y_uRGH9dAmrC@W*BB6W&T;P5ND`ez-Em!{UPWklC4O^(1BiqwOa_wUC#1&iq)>@^EpNLG!$-p*|2CC1UWVCDpe)L<hvC|Evy!G|3GcB?*5T;+eKwD^nWzxRrYyU)w!^g<xB$c^PH^g4>Hs&izY_NVJju9bmaM2lLtPxXpe!+PqNa=#1p-*J)v8q*!6-4uDsAn2*?Yw_LMERrJSjFb;4dV}4D|~)xa!#f25wrkOoWGt98mhhgH;?pQm0jh5Bd)PN5ntT=y=BHv^AX;(d0C8SSjk)eaA<fGknS?KYMr}!3;Vwg?7PzhRYu|{X`@!wd*u+weKgei*Dtke!4Dlh;o8koad0Sw9#j{SzTx^8H0@Oq;z7=G3}o^2GE($Dz`@?9)roa2rzCR$#x9HSNj`Dzm#fnjwb<R=t6t4Y!oa#`N@<t-N_S*D+UaGRm-Ts&~VvX=nec@YKR9kU24`g=0pO9xjf+JJA`yH8P-NhiHm=L9@DXBh9`I9h<4^+YgJNo%D*HXPC?H1Tm~^ffa=y1T(E0f%6hYD5_=WMV4Krkij;1Uvh;=<LRN%xelgrvuUQ1c6H`Zd>X5TT>SWB|24Tt1g7S4LqWIR(Jy_SAXWoo))5!Ky@?I9}Ul?t<x)V*^tm9t>EF{`7&}RABTp+?jRi4QuRpDp-8J?`k?<5X6{|{^LSjP+^LE(cFkMO%wbKoRlYEgKBQR|JX_M*ve-<Hz7`h#UCfs=xsEChootQ)mrh!G|kdk7q}+>c%Gb_=?es)XZ}O-=O2tK(3HJh!Ggj(@8DA|}&AR0MeG%&Ww;&p*0~Kq>(lOuBz^TWn@Y8raTVHEErbnPJGrmU?T@<lvTdnIVo@CqPZ?_52+D?4l|<O&6NUC1IyE2kI@{i#yclk?w!f+`FO`$9s4XLM)j;ou-+E=2F9LrrP~@`8K>mmv`6G5|_tagt{BU_BqU`mfk!sbm_Jw1zuK>#NHyZZ&6siQ|zD7jZfO~=t2^;4q-9~(EqG;#r*KDC->|-A;;Adw@7w`q`kVdZEbsq?c6EULw4vc-HZ`Zm?sJ-F!@T^(CiNTr+TXG2QLV`!J~J2gqkKD1xsq1LPi%VJR79}R4I{-pBy*D=iXC?i#?d5i31Z0jiTVnc~U;#rB~YOBhzgZ$GYGn^vRwU3i-va3g3SqR&sm)Lo5>jeRI-=jld)Cy8XuW_s>ax0VF@q(xe-t3+X9MO0R?me4#3JtlnNiFQIpK$9DJ=;rxxgeHR1^ANtXn_<r))<%+^MzK4tXTE<a0gbOZk0P)DUg~y&i<$aAn)||em>-+3FXd<FgO;O}^vwKVH<g&=-^kd>Ut^PK#1df08*m35tCJDY>+WT(zA^Ul{t$;}W^S50-5Z>fPmv1rK;9llgH{~SPGv8oUAbzBV0$LC~HA~=f#yK#|P&2HDkXvddD`vu~Dz2)kD*ERF=|OzQG?9#J?YZCO+YR&s;{-6|!NErc2Z6t0_@ld5_Lfp)OUAzIM(G)5n1vXA0WSkM14jeZgrQU_%~FTcQ9-5nVQ5%)u1iyg?cBngh>mE+^}enfc5S^wGKr`i4~3vdje7)+CqTGjTtStto~vunMhPyv<))5QskhZF`?{BZalD}A$2AoSci;8pXO)+YX6(BaDk6dzz}*aEx(_g}rJHdv*e3uQkig>BQt4CnNp4d5a$h7w;pie+RUcVpp6>+>(HUkd61YFRZXPxAFucNWJYjX-xeFG8Mteay_mRmju73Z)OGEhz6)90IzyPPXmfas%ELatQAYPk`&X;nVVH2^U^F!A<@4jo@y1kzA)SOOD#DA;vhhRQ7qx<NnPerQZl<LtGBii-tnp~re@eu+<=|%1mCO&<7EY25Nsv9hO#<WE*tn}<C6Nkf9%9Sg&8J_d6C%1d)e*HM|R;K-?`ZCO>>Si@xnoLC`yIOW}T@;$-i(>tTqvl>+FW~j4eY?6J^A}cjwaj{Pe<UZ|@4qg);~}~YV~Plb@feDTY@Z_#b2SX*sc5notJ`-$Ne~5j=~NuC>Jfg3E|MR|l$a5yD}`R8aI9>RB%OrKPG?W|5tXEFE~E`oKa^Trx~<B~Th#(Z`vZP1iKOAr-m)90ekx0TA70)yf&@qJ!>GKn#K;-k8P#pOCpnzim$$cnoD||qx0ieDjQ#<~N{S(;5_1Jb;za~iAS=V43Xmj)`nx}dAE#ZF`)&OyouXata<i?bj&+a5?e<9rAM|&xDtvqpiKJt!n~^nE7^DtzfJ_Bd58{9zkn;CO`I&Wem7u4JAD`lA{)p4$2)ci+(8Rnd5J>zuAkLFWB+_-#wm*@PK_WHn#+9QdnLee@i^)9T=ySW4C@e`(Eb%eo<7;JYL{8Fq`a}#lUgSu2#%&ToqI|bFvs_qdDJlb+wsln2f#%c7Km!d@Yye!iV3N9K-*mf2Wb$Z89kr71uPB!3D+-QGe}e57M-WK_c#%FaeD_Iy2qXbM1wC|)VOWN)R4QlnTI{tfo~uCuSX*cUmd93~EOgl7fDe`&e0!D8IxC&p<*IcYIkn(h@wiAx70Ye%wVJ{5tk6NorvMB15JNF&G|bjQ1gvE=+Y1^R7&C9MQV@9)1I(6zLk}%Hg*y#K1|}5=kTkLhK>|}I88h^tM5Bri#1WCU3M)i<qtGLntk5Wir6@9mNYaG*tPezC5FA611D-ZGG9fVT&K^IHC89o%_<cU3=?i(*{yNsouKi|HqC=C~I*YYTXE@7Q>vYDQ*4w7DhB<4wjKdgPooQU|ww!fYrn#)^HZEIjIon};HLPuRvzfj*XE$pZr*T))R$uMfF1wf8?#+19?A6<~H{&dKGtQaQId4{LT-IUdxQn~3+jNJs4c|{O@0}whaHloA+1zP*v-d5=8h4q^_-0!78xtLx5m>|I_sICbWSzCW8T$<o5w|F+&kpD!@Z-2+1H6DODlu017udb%%99GHcILAMD?|k@<cs~u-j!CN#=5ONqF0D-L_J0*(&V{Q4_K@iAp{mGaFD?T?lVLSA2<sq-Q&RW1^AY7HA)p-RV2c`^8Lw0$@eG6?-Y(k+}kv+>onO1rrd<fHmz-3z1pqWJB)$XdvD?tXAmQmq#4^;&Th8znGwN6N<0L0QsLi75{4X->}t-xN0UE!occ9A7&^MFu!;z&gQm)nnk?k66G8v>=pKv1DW=+Xae>jTmOn%Dy6WG@uuQwOt7HXwl&4*glZ4~=BrQSGNlH$io#_|((MpD5DTbiUM;e*Pi*nye<+v^-^z<kCyO+{`NxV47@&L~C>sNNEBn|Tz{)tHa|Ep=W>lSA?>$XbBxurUDeQB;!n90ywL5(GcVP1Mb5E+&`tWu?qKWPj-r!>3xCS8@y0Ko;*1_~0;p~Fs$lI3}GG=(Xx9pgOn&h@s*lX^Hl%W8DgC(aFNJxR%u^r@*Fm7}Y8_4~_3`8s?2)USf7yM7*_$VHzDx1XtF@*JEh<zXAU6e}#TQb~lfN6N8h%s1>~(~(M1ZL!C**42d-o}!%2IIio1=Eg*a#|VwA|HDMeV(d0w%|B3NnE2RS{|yl%HXNj*L`6|6gq31sUY?KRN40Bl_i|YsrqRW^e?CcAc0i8J0smI`q4)_u_<~3!dR^a(lygG1C_<~7Ed?NahibLbv2?7xf6;MI$NXA1IboonffhG}DhCAxLMm`bPDPSG!w*S@AM)P|2Qcy9sa}Wx=^B^2**)Eg+Z!^1Pz>X6#bT|3F;>ZUPS+LJ7dw?$=cn=mBr7cyj7bjVILYBM2F>I4@YI~3+A-YO4QefxF_D6?&U-?f#kd$8qJDk8PL;XUo-3%!@9C;MvkWmjR_5{0t|MtBrD9JWk%ba^%l&*Gzo??Hi@K*L-O5Gz6)g&cU$PWIPLo9X6B3D3(JF;~f9WU`#^k2jGu52a9CeZGMP=EuxJd#-kFeuaU{_{%x>q^><dg2+dnO!`qdn5A+(jz+WaVJGN^4uE-N8S3>*R#2rI%vlr?^M8#HSbmKcr%lzLt2<r$Qg{P#&Ue4Bt@5qM^_ACmyY<mr`g7QM#h29#80k{<7TX08c2$g{qL2Q;2zq@|B}N7#;Ztvrv-1ko+mEY(^0g`Bo{;VM>BxwW}{n#u{f6wL$1bg+ifH%UItsm()27C1KB`%W4_xoM(r#&kaUcQGyBCau|2O<qR+`%P{6FOz6Pc4Vx<}K!G&=<>`G+7?y14B}GuAnFd%G2C~6vm9nuxL9oU)TObdjO>uLGlwjEDI@Oz9+diO|Wf?75?7c9qPh#T&@?}MVH8!Ks;IvF<u*KZHSMwuK6n&&EZh(}0!$C@vARTnit1w74SK~JCLDE8rL=mG^(1&(4Y{rrwO0(<QKc7*==bO_bKj4W!0V|j1S|LI4%XckH_64ZKyOit;l3G?y-sM!w(xTed>j}wv;<|W|^!(&`33&qal(F(96i(%Tn_$O&F&e@-8<q!^PBKfpp0KPDB72u$my<YQSIXp1l(;?lN5K)`1%eo)6v|P!07&(n!}r1-^eYICsOreqkdM?*$RbOy^Zk?8obPkK&-wHJPjqZ-Iyz@$x{S7-@|1>#&Uh+oU}S6=8cxg5p2B2U^C**zkB*EH1rQLDNr9oK&?C}QXr4j;kx)pc$}})&n}LDB$R?n{1dM^!WDE@)CML5tn1FQ#$7Qr`!2yS{7@KB;3?Pi*)@5WI@Zkj-x-G*<fP{_&K4f5EXkfC<1Q@8`Z5NrgiUX#1cI8+^n3Pl*nMjcZ7MGLO7OfULh~R>iS0qsS3a;3_^j1!EwN5jwZk3}$J9KKelGUv;C-t(+Dmlg6Ex9hX<hl^q?ge8PAz3c>m#%nC&qxH4D7`2kzN{oIaW3{LJq9Z*2uVt<wp=p-4Oo<}53G{iuo5-l@1+7-8+acQjbM6|de^Qz(!P`4{>!6ah{6|R*IBEWU&?92wK~<<I=0nb8mA&Sq?UNT^_E-)R3#+$ZAk(`QsUrvIFyp-1ATIc7bSN`G<i%&9*;ULkqA^yNj;S3g(4N31W|?^(BoFqC}hdWAHQ1iQYHTHl*yAk*4*^JrcBCRZtFn~;)sM)6{70#ozD|`iIJ$~Ee^l+l+Ro7uUsnm7g|16{aRbGzqq(1|HWl#xN5HPb6^I*_~;nnfsqU7@Sq1Q%N+RDWz1s1=}zm6U7%go7n^Ks-A4uq4-ChHBQQ)r0Sldj1vJc{VXFqaEr7vjBhVrOA7Zeq)o=zaP8b2-989o*0Ui8?9BKe<I5Iv)d~7m2vg;4=@W5z%BLb7LQu=zwiCX;zwW!v8ltY3ip$a#Jp9+y;=cLt<oG6MT9Q5K)k?$K#np%QXdrC;zp`dWr6^ufiP85oTD&3#>#^r+I0!0<StQRB{BcbHK9fc?xL}j$=#t-n2m-~d{Pvj-y_5-x6Uj8H`q*FmrtJ1}HYU%z#oDlr4s>(q>{G-IUfA(0VF41#%q0;a`104J?IpD#vG_X{#tVo4~MZDZ{fTd+JZiaTj2rM?p7>Qcy8yKz&(E-&Oc=|?*vlMj7U6s+2)jLfd#i5)yA&UFSw}&oNhT0R1>PnW07#Jhd;LPXzKI=ned~UNIWoz}v>av0w8RreZE=xL{t6++~A*=wbwpOf=S*&?T+8LX1iz}IeLkgmDw6CC2lpq{e_)+C}@h+az{iBPX?~;}x5heun(a1a3T6{4lA-Q88HAaH54)!E5Tv{XPSUMGaN0MaJa0bh+qnz}}9%Mvg%V>-hQmt&<8Ir>=d|hi?8N-i;qC68ERJ(2kXEtQ{aTja6#GKCM3JIL+>l9a<eJACv(+fk1u#Mkvi=y-joWrOT7AwMJ1OOBi0D~|9BtS?el1PMd@lX|hRAft%$xr2@*eFR;G^Y?^MwtPD0T37n0t5i2qfKaqC}N?4Tu{Z`7&?$X?F_J2TP~}tUvlT=Vc<@#G>Z%EmOz@=pw@U^%{8lhDozc=hlQ0I|I^2J^6za1wRrJ{(ob1bzG&(wF#5>!%w8hacxPH;cjRUtg*@Ev(1bQ9irX?WY(ktaN4}7TXvC1%-dh$o*SnK!zD9DJ!Jf0=X$y>EM9A7a&?l$oIw2~=3Wx*Q2_r}{Ot1BAh_&j#e)KTVU5bz58Hm^-aLGF?YX^p%Jj4?gllAcG#@fEhLHIl76yZn$!UdWbcS}MJR2Cp<lO!w;Y$Lpl@_q9zCdLLepvzb24S)@oa&@IIGhvJZQLFh|93?^^lr)q@VS@RN0@<h2=AW%}K8Px{?j1R5uB~$!(<TdM=BY_}g;mfMm9R!gviw_f(CgCW#D`)$UGa}1!TXm>fOag`N(wF9DilowGfEs5xo(GZ0dXj+ARiM*;kfyPbw}o>L6x2HlD)Ob=|seQNtNrF0x?!IO<TzB0M-})u@dw;YbJ==FBVs^JPycf%J5XEGv?(HQ`r0J*~Ui2m-b}!jT8?DZna{m`y*wsInAWXlC8sE&f!^|<~er@V>?^3ZQrZ}Ill%_FK19CK0OtJpOdl;VYwbgt_h-akoK{Ha8}AvlNma6jg17BI?7DycojWL-eTFl0H*J_`C}&^pzxN6{Y`U#st#IhGm4kNukVyR(gheOIvFLm7`SK)J*flV*$Bkz7)W>WQYsrWJEq$c?qVOZ4MU;G9Zg90vb?bB3~JqHcVuUy!~LCD!#WbNxQpbbv08|~!uzQtbK%P8ivX!U@vfc@x_pN~h2#tK<dImyWQ=yoY=qAvIjxcom@Hv>@pkCsKhy-P!ytzA125G|ccLN~(LO<0aOa5JTZfkbR76v57Rcc0n(J?IJFBqdB#iHClBgWJkeSg0h3i5{KxRbe6-*hix#dspo<1XRXcv8GZIqfokZ4Q>YBH1wpNP9m@^Yj<B#9NV7{VFiRlFE-HUfA2QNZ{hp;Sw{xIn^O!t@jHV{N+Bc>&xyC1_<T&x;DBrg#)rC4rhcTaCWZ^=bv8mtU~F8EFQ@b6t1C>x}ZaEr!$8+PZOsh9ryUtOaS2JkLDeoZ_#DZxUMh{~TuD#s7zuUq55zNAu>)yWu`y`C_zgIdH52mIBNFfN<t%Y(w0(Uf}_ga<m$3tLHl^_({0I&KVAo3EdU|F@RX?MilIVvrL|6OIUOP`GXzphf;<|a}?6&6G%lE3$ujV5Y{qSnxoarMx@>gS}!-d;IS)cljkJrL-vVJ$EYN#;LO@IOs;&DPVy;uW|{L3G1EYjYEbxdt4c}_$B}fR&6|VlKQ9QWdPBTwqRGMlWN6U$-t}!>v}iW%d|XSXg+U%2TDw>m3h4R81vCw3&hM^8kAi-faBIG%B49>omOixDVK2kyI7P^W*=1kpiw%H$!zE4WsxFBe19aUaz<8;`+7&Iv_K$RlwMWFw6F-eatTJJ6W~C@i9S@uV>1Nb!e2_p9SO((^$uJJGT@E8sAsXw<U^d~Z9(Guyk<}p#eaCh@=9fCj)I-1yo>U+cvw*TyV1ft+qpF0$x(<{&;WMRY1OmdBK*&6p)=_a*o~y)Yn#Fj@8l6z&>H}qyQ3g`}M#8<R>NPi+tj+l|CouuY`@ID3^^U}&A9Q4>@gcw%dNW=6F#L-dRXJf+p%R2Eb|{MK=B7q-i5k-1qny+~PeW?haIa2LMR7lU`z)HcirT=9Ff==u5Q+eSq4Fk;GtFZ6#0=K$AQ}iFeu$b~(A1``<RaPCYN2&`i}p#9)_}2){#|o%p=bakdD>}46zzAyr;_^l_Ft<NUV-}KlpFZ68f=oyM^{F#y~8+J$*F16**{1NMBQfp3Z8v@i0+I7KA1+TeQK;AMA$K+ieC=!5}?t!+yQAPQjw165uu9xL!W>KcdN8GN~+Nejacx8{h4D+YKVx!r41=yx&W@V{R55*oHj-h+=W!7P8WoT8v1mU`A|~ZZ12E%5ir_IFT>TY6)cCWbG@L(1Xz<Pdu9%g6|ztb*`88K;g{yFEb=pkY0V3&kBeVaq2>DY?BKzNegE_1f)<+@0YccEXb{*9DBPJam_fK<?~}6Cp?o+{$exb@JtQRSfiJKTP6a_|*i?gB)pX!}gf?wQq?;tx`WTKWSJu!eaj}|lG7+F`&K;u{C*d$;gUXAb8V=ePcLM~Y1sg-``!ZqTZG#x}Uy-E4V6$?!L0uc=m$Yz2ynG4F+b;`5MGps!dTfLMb?8pMmEc;W&;_mxap*H?5+OA(c1E39O7Ej=5=0sV=>|qDUkW}$JXG>f)exP}x5K8~%*MF0fq}A=phL-rP4rh7{ILB1jfbSD`<(3lu)YAbf>`m##e8TjmdRc|dVurP*eyn02~+*+!!|xp$x4^kQUXwHqqM@V^P3wSOUV+Ei_7cOeW}#6wSMAi*&h8X&6?Lpzq}L%7;46>v}1j8cTcHz8Xw9G@y;nzcD{HBx|4dQ$KPWrl0wL7<|HZF!%{3<F@~-e+q8#lt=$PX(O4xw$9pNOO%R`!ac4EUlP+F4(llw{6AgX*rjxjdD6#r#B`mQ5KZUFp=X=LTHeVi5F-9pB%9GorDWM-w(-NU-Gx#|fdR_N7jCg@H4%f=%8kdwOD1<cFEV-Cb8>4CLas`nTfLMv2u^WabQj1r#kAF2_<S`p91~@Upt74!gfNV*KF90msX#+ci-(B$~2c!{#1T=-I1jOKx2OqV(b7`e&wkXbWf=0yhjYv{ZtvvTfQG_mldjOy&i;bu5fyK&<55gW6O-yFoE3?V4F-v=ESoGWU`qcy7CtTQw00dBRNfIR&;u9`yjc7t0ESiYk%0Vl@MKx-tP0wUAHe04Mz8AElB_WUox94^x{MvO1m{Oea0usE1=4Psdj+DjNtP9E*KGKBI(d`awiHegQ)ZL|MR>H6aDP%ZAcVlmP69L_?DfY{z7uJXxQok*JIBN?~w|HlL2YnIp&9;s4<91vpyL1vaBUg4!M2*~Wp*@}cExzn#lRw2K0^>4@@LsTL+NP&;MaiGTGLS8Tgy9e3kTM8Vs+I*hPtWfq95>qg`K*G<88}9ka({l34=D3Hr*q}#l*5-PKQIbJTtvat%8B5bNl$`}a=)6?@FZ_Q4?t|TLlD_qJYw%^s_ECUbY#huSSKha{~}FPE{Uxt5&~cjmP9K3-vYj#SJRsAvQTwPp(yD<Xsn6C>+L@>Iydi@noU#>BC&*=pxD@<PCIP-`4Jux-E=nW*oG>QCNeVE=iM?-t70=QEhpxQKfu{{d_7MqSW2QP)v#heR_2LXBdj8kgW~#b#li}C=(#Z+M&o&+%)_r!Pn;;VZ#q(cJj5&=4b*2x&zXOi$du)8@lSXeq~fdTI+oTRfIk-lTf8Gg+mB?}I*Bn^4;t;QdcWqd-*~l$=?npGq`HPM0CYR8Z@1sgl*$zlsaQ6S@fpe0*3>z$V=nykNvdkA#a0C_-r51eOwlij3@;fQ#S}cr&|!@f`==M%cc}y30K{ubOqpkc6Q~9HL+YuRK%wnvZg@0Ya*2o0kPPf0X!24&=&~Y@gJ4dek7yi<wDWdK_WS4>#P&p$<wKu*`U**OW<QM&+%tt}Z2*<lLcuE|T^G2+IWQiu_5$~H*xj;1NlBNUd0fSyl?cz+;V3=bBq^`6EJ+r_HA4#mO16c}GXIXj$Z|5MgbIY5jNk<dSzejV<+^f(&u(6rVC9ANE2Q$0QoA{By#3#}`xl3(9_J?{$>i$tHF7bWEb_Bfw*Jp@N5pc>oEQsp{IaEZse{g?eLYe68s&E2`??iVw1={Xt6|Q1-pnNAp>Ta5UvG|gD&A8{xm97kvV;JvA<7F=LdjOV<c^<e2{+x3phieX&=k4K5vx0<N^%mExpJA4DnUZS@D#PU8`i6waBVzY9x~z}Op;!k$_{bO#}J87#BOX?244(+5GKT$r3i?ehihU8MNq=)6>uRg?_@q!7VTE}5K3g(&xs43x2FTo-h~dK(;XB6%sCPBY>fLM&Ebxw`ct^xJVT5T(3Uf4YF4sC1_HXNOcA-jnpAObo05f`p1b|`S9z`ABZLk9tB^FDwq_trhs1P)I}Vw5la!8un6BtyO%)Bim|^Dtm&81lb~2^j4|tjAADdS4fLTveD^k!6QYj}XE``RSjENDY4=b3RS29V_zAQYDVa+Z%3A@Rfk@|!)$Y0F9+H8TPD}-kk_M$@Em8d~OU^L0rRIbIweT|wdW_}0$il%pbnj7ROLO@3{1FqP9=+$iln#MdiVEvYn2vVZK)nB^F89t%^oLsi<2r<~)&na!)<XVt(0ADMg3X5MKpt2ESe!g`e-SR*T30wl{C5JX0ZYyTKXdHBjrheI75YK#UMeQM#sccuDwEv-rr+Abf9YHP?FTohjB5*WF3Xlw?uK28ikf0nKNeX@-rhF~s!osGE_LYnQ9HdjLxaEm;5=r*>IA4!H%6ydLmlprz-FWCOLbx_`9Yr+~(tlmUPs2m!O7m%{hv8bc@ZPLO3<&1P=bz8$BiG1g133Pa808=!g;3{2AMEZNCs%MTKzABynti#ES{kra)BkzrWa6N8zssSzGx8K+4BYuLTb!a*GFtZtRocUKoW@t;wC5&82}prbV?E;Gdb<!T8sEep=o!U7tiH<XmHuW#T0J31mavDYwXb>9(S-Hhc7b6k_ftKt_ArGk^%3T-EBdk6B<e~I<!XIb0(J)<uIfpuoKH?m2dh;VH7oifrBl<8iYKX-tsNvSl<BAUw?tO@E|>`Zmgw%oIGh%-&EWVTeNkheNB_O!nWw8GQ@{)yD@9F8ybztVC>isW?Xy790yI1Y0GWpKH8CK(Zh9!aKc6nCG+WK$_XRWB<XNA3GK|jq?^nblU2+)votYF&>m6<Aw9l5a)4EZ)-pB9*wm!hURDevE1rB6IL*RQ{QSb4Mjr|3O=qDm?e2PFnDDvKVV19Qww>qI(ZSM5Y29=UWcv`{$AOFRo(^(^YnISI#S5n?=5D!x*M@vRH)MBIZF>hn%Dw9P4MFo`jjm#zkM}|mypzbfj_+p&26x~a0sG9$B%>_N6vQY!oPMj#Vg9v;J8o_PAe|)})*8*bF$wbm><Yo1iIILlGrnE$t0zH)Y>V?08Abj>qeh{9h$9R?8dOe%MwT`^&BNKNt!1dk4pL-f{?>WW|49-DM(~II{4Sh+xr@RGm`U0WAGC=7|<ay2V7lBqoAOMB}z<s&@^%OSL6ErshvtTQPR`<c-$MRn!Dwupweu*Y1xf;64KSovTWH6&&?VBK)1W=Ine00k(G$^z{VcbrS>ix%l=8br=<)Y}Dlnb3$lVtrH!w*O2GCC>}4H;OGO|$+O$L_Gl;IkmZAF31LZ6O{S;L-6Zx}-{(NWS5sSQ{}L{Es^wj7OOsRdoU@8Jv8p_gAMFo_X0>(X+^|#jGyhV`bwZ=d!Vy-fnnT5aI9rj~EO#-CjE5KkrTL9XI1f&yaiHH_^Sl^u`sXg^vO*GDuBWw@pKq-GPf-&{(HcovAGiMRmH&k)pBBqi46?o?eSjZ7qw-AYLO=8UGqnA|*^vUj|zX6%TqpD)&zxkmM<WQ}lQ(Bf59hI{Xq2VUORV9MMCz4_4s&sKJAm59-0IEFt)?Q}1n-{vPEYpM^!}S49X0#5SwCBD!K=f!M1=Cx=G+8#K57#B=}`!OCUK0Xv66nJdh1IjLycc`q)@l&)I+9a-6eg_u>s6f|Fjys11dViZwnPo<{wF(tt%h44RN<vCzog-ly+2`dv*#p$e-0>eW-p#bli>+4W8Z9Ra2+EE?X2h_9x2p#uQgSl~gWF_!?bUkjF-n>GVf`Q`O@yCH0j$WDX2PRrgq`xbrFiVjZLi^Mc@tSiSnLW<^$E(43d38y*Q>KY^*@Gl&XV2fZ^z?bzu6@78PgZq}X3bne04(T|d1yIpk0>-;sW`#$c95_ARzl73%6`oP?d+IUPI(;6H+YF#{Owg?xEN6S)Uf&W&G?DlJ;Wdlhm#^q8d?dwm`=P*@~z`0p^E3)QH1D`l7p_PugD}yC;AbH5;n!(nOX*k!qx+EBgsa#gpr^wl6PE{`!vH*#*sD_=E`iRMlYC#&OxvXBGA)OW43EiK%DUvusE&WYAn~mV_U8jAbiYS86<BoEb_7P>bvMbH-+#lp)(h|m<4<4h24iKD?_t-vT5L&%}uyPKdH&o?g&T61@Ud0!17srkrCYS3@KD7O$qC)yxg1Pzs6=RGnH^V?L8m8m_@z;9)YaEydbI4ouYmNv%nc<*S6x^8gkeH|6vmYG`W)LR7b<DqC|GUy&Nv&>nZp6r%Qy8{9UytC0Ht~O?hJ1ip4LL99XGkkt!vgYy0+|i7!eqZ4eQ1HQ0>c7kACB@XW%~Ic)f-)w_#snKW^!NZi((5KRt~>tqlebz>ak+f2VsH}}-+Zk!$U<(dA3r8*RyjR@E4!c63ivW{y^V<9>f>w*f!z>p5dam@K@2U$i{Jvx_Wn(_hl5uaG}<8&dFM!Wdi`}=Rlu)VG43|eJOcjX}^TB5k@Ivon)9hSogW*JyE2?#5s7!(7458EUYp_x<|xX8f{v4EiJfC_hoEA5xH)at=p1Bs@hY=PJ6J@X6K&M!>NqPSg<v>k|9bxOuUp|rT$Y<Q-<)cN~MlPb=3a0F=*XfmtxPz&x0U|!xfA6auqOB};wx9Aq3e8A(Kw&n}JGDdrmEVo(Xqd=2_<1&1ykl}R3^G<cihg*RO_cE!xBy@efY8*f}0W*rw%XN__``dfiK+|DJzd#uOP^kr8Y-rR^I_SC1lCm;C^p*R1#N<K^V+UULCU`X})Adisu+fj5+Qknz*GMp-7!{x@%z9_pM6q&VY|j4cA1{+8o_~%_^mgU0a~AggFli-N*7tr8BA^ctn}IL(0RuHGbRliHz1;IHSkFpW@bQaooXrvJs3I7c(>@weYSVS|<!zz5bVgS<QWvDSC6Pkb09T&C+ZdMxh%+N38_+--S^tzbBlS~f4a>qaH;M0A?-3x*z#8i?*Y;{#wg`ZlTw<0&sbygv_dAKJ0HJEIIq83msv{XS60c)nGLE%3f%mZD+f7nU4LyJ1A%&_%Wcpfm#V#a;Fvq6H7Xwf;YNh!)&x8<z?P-%U+9>j&{nB<J*EUxwGeWMiAXWuwO%XI$D%6X~F!<YyIyCbv9Rkhoj{F%PfEN#8s)W#)7>o53_Qj)=VM#l`z`eko>`7?yGzRmGk#Xu%BiR;!HOPh@YX(odBG#O3h)E&E)0=nOtS}Qk;*HkaFG%Wxwg72pYaOk5>CFP0sknN35V;Q{FzkDOOIR)G5Xy;{r-A=q9G)~4C(N1<Cc+F2&XE4gNbIlP#n<J>%N3I))?#9=<ge4=){s+1wQ_Y<XVH8qsYI1KnQvpujkOE1z%*S~rK3sO{ZqS*)2k@ac#85Wg0`tH?x-Go0a<F*!xueYcK*L=|30X)<5C>qql_M);-&4>JO*}4k{Vm`>a}}2`rbi1#DRbx40VF^$AzyADb{#-0tQ!|iRh;opdBp8$ZdL1N_@XfQyj$j&m!+g1fNk?gsqg5-Z>s^js3EHZMGM3%0y<#J((YS6&3K1Ta(&rL^xi(y4S@Z@Ei1zaXssDs?$9o9pLr0>Z)a|Qn13t+Xa*uM$?PNszl^G7mXSWa?1p^3o!!p+7eCV;i?JcFLL37V7i{YIJ#Fag}#T<H!&emk}&;fYL9$hsWjQwQSdwqy!IVZeIA`YqD6(+E+3k5D@~Jo0ZH=tND#7E^0Ih(a1})!_}u7@Zo@kKCM>L#$1L~^*SKL=!1h_d<iYG}t=GXQB9(3iX!*7CS9Fx_+0t1#ScjRMd4(`78-PbgJ>`g9RRVlO*o2c=3y#I={LYcJTsF0kPC$%NIPWb=Q?QswhNDs(3K%(RC~in7F<gJ5lxPnu-~u1^{S(s(|D)BrsmPiwLx(TszB$%48<y`jyepz00Ea~Q!WPj5eFX{9YMl6kRt~2Th+~DoEFf-?A+zFNau%_^P8+}07Ay<a($}Zux1LHv;R5-1r4g6PIsXSgv^%PW2lTn+`SX)(NClU8{M<$}fhtP45Ibg>4~|Xwxn)X*2VfbRgz;Y}FQG2@zXGelvsFpYap<9$2_8!zA+Tm1eI}(>qVo~xEd*Q}>Il=A;Q089f#RaexGNQrKC?8%;CzQ~ZqIXg;T3%Pv97FPaQkQ2>zSay*%Q}0Lv=AK>C$GW<%l7*BG!mX0LfgL9m{4FNU;N6K@|@`U#X;#O2!pFM6;OXYQt;x1|AX!D&bX--@hNw=4!PfFW<J3|LMy&xkN5uL+>o|nF!F{qnT|_A-~$c{49tG_77)y91<!G1zuxS({=Jb=@^1|vjL3*_H{I^TsaE;J$WZhtP)$<Pz#OXb<aoehpu?^v*;zPl^lWp@M)&%3eNFJ&)>`QaKJj#rcHG1-Y(fT8Y8aI^5BeM<LG$w;j3VnRID)cfZ_i)TZe0OfU!8(t9ECzli3xQcX#b;0z`tYA1~7pV%OvP1B@_rL>rcU9gyHUfiEAFXo&-DU5;a!YvZEYH24R6$!~=4zAsVP>kd!~11~Zi7+n5Z-9VU3xJexi$V3NX^Y~3*i|H5yW4#M}7@3nf56I3J(Rav@0`QNgeC8ZRGLIAji5D^;iilsCzV=)t-Qyo<PEL9bo2VmaNKI2!oXS*?M+~X3J*#))E8C`E%&b;yi>Nf|js_u9cDnqRtWO7j!#JNXz{p2Gy6gmOP*CWMlgElObMogWBQ^F2qST2r&vnrpM~}T%9yn7V@hd4glQlu<BlmxObyFN9WcPlS!0@GpFB3;v6ZU*(^57wM?0du?YW}#C_YM?e;w|Fo$9K4+R{ofdlP$iOA1e?iGgLByhAf_hQD#U}MwQFaQ)WM4<i6r&wf)?BxW6=sn_33@X)UoNNX?48Zj7r}*3Lf&A6%Psi#sQH1+;lj36mX-B~Fi0iqLJ%)khUsD8Ly2<v99)JBZWMHj@LfNit}(+BR1mRGF$t9e`axNyqc@&c`YDlw(Si9NP)fk%$mxu3e0YF7*L1vd|$(_jcL&<p^V^`fLz$Pa8#V(m!4=(+(Lyr0T(W45oB$`AqCDmmz2rI$8GFHZr2$7@`3QUfajQ<wT0kq}JZOWKy(O33-PFanHW@-*8e0BYm?|K=oBpK6C|01Sm*UF%tf8jQYe6b~8MkY#?gQ*baSHX<gI<cbVeA*Mrz;MVVo@HD-hoA+&8$;sRx|aZLQTlQ7^5iaH?j(LwzL^QCCnXV2lQ2Bsf~e_snUd?^UEbzBhSZJC)iG$61nP6DNgt}7YaZhl}BzU&)C=*yPKYTJ}0G~^*E<A48x2e#zBhR-&nyz?i3j&K`nsb(l4*`mIYA4R<yGs+B!3I$wBucrsF57$bhPa-mgae^=?+FI5Jl2pM=R_sO|MzRYch31pdiKb9#%}IIQ_M^m?vtv1<P2qM13%;3S!xW$E<v$2gApyfqX;0-rOH!h;?7O4Xhe~ANzy8UfJhT?dqLhTtcMx;vvB?#CW+I7w$_T*AE)I^+;PiTj0-C;|0W2>A^DT$MTab$Sk~|hw@%t^AX8&*1?5{beyofOB1sio^(7CEFlzetZ|C7Zo<J5HtnK5i~{leHT;NI~ZSWlV~jj1T1sF<&yLn)E`UFC+<d<KNIBR1rA3}f=3oxSp>CV?4yeidigP=Wn>W1LY`A1(5xaf^)@>Q?|>4}wKDN#V`xZ%)<0Ms;4K8l4KC(UAzCgJs^?%AiH5st&FeLv|FefQ<$t!sFnQRnU6DZx7v{49N9!g3<qL>}$vvDEbjxt9ZUjn<dFgGz}(FcW?_4Ypycmfw3n<<X^DJF6_^f^RRrf!BlEt#UJi7(<vl&1S5V-c_%VUVHb#n7u3<1b!qCL!pF#tG1m1v)H_%Lw>kL?6JGcu6kRr?4!B&V#Wu))O#A}w<T`D+ok-?w3=mh91T$gj1vOQ@DiJy(fnksFhv)--W$&0Z9sS4+M-to>_wsV#1Mg!g>i^3rL@gq&6Up2~5l*8xUm!<3;y)IVtZhD<|Gyo%nUlyzFA-&^{Kz0Sj5$iAq35-lHw=LbI0>Mw^9T3&2$4N>8?LBAQS@t@2`scVvAEBDywu)B9*_>*&u^g2FGRRwIAQHQ^k;gBtGG{FFFV>6co3eL=zMefIT}oEigDqPw2Dxc_~4`BUn6+&eue?aKB%^#nWg>~bz|t^2tx~xu@VHZdj?l$XKkSO)hJIyP`POV#F)((W4WGbU8o;!w31$NxoVx0ZUBTD+~JNy*LF2s!qQ&SmvE56<cXDBiK=5)0IYS&k-XJL06<D;13>q3;Q2(g>~0GD0T37u6Zn%^+vueOj42ZKtIRKO3(jB>BzP8>T1#y~xnAwamkO1(U0`Z_qk2I_2r9TPns}NzqJ~SOH*q6nR=djse>yWP{n^LmQ^WVq0SoV7woPS{-wKD(&<d;cCt#q3C%(LaI2mF+ID0T;R97amz;Pb$Ao7BKP?lCqX2O8KJhci+<6Mz6ksy%R1~WVFg+5Fsf(;exf})-oTe3^_y!;1n4_Ww$yQE}W_7oh-KT1kB7EAm6!F$BF(IKU^Z$tJ$wfjE)N4j6|w6l$p<U!S({Bm)rV;u&Bm=x5^;VPL{OVko!{PI;pt_>V-?k2^e73JE+3GFq2aLp9Vkm!%{TfN+D0c^ttPNPLOUU)}GF|`ZdaoZBt1>Hb^?IHdNkj?o&{Ade2Y;*Q}`6)vAq)i|V2`ud_0wI+k`?xIHIU9M{gpVUUSV?0UMq4-*1@N=XGx;9@4<dHtN5VG2PsqKcYT$&#00k5dKgZ{#KbH3zZM$<EY7f-daO2r9D8X0<U1ewERa0DHu__m37|BzuAlw>}AQ6nb-VC7zVV|Nz;>qrjan)3AV#}Iace|Iszbr<9V&9aNK0aX9^O?AYaP}c^(%S=wYMm3FyyK!16A3v*gR5l14U?C(^e2t4p|nP!uzk$(AFyMq4y#K#_w1o%Fck9rGbtu>!>D$uXo#PPe_BA9YE%-Dq=2ni8GwMou6O+SVCGK%Y_eF0UbS3t9@f}~tCJ85iERNAMi<%w)!8IbQrgM^<q@VpUK(&<427deg$kigLOkpvkId_Z3<#<b94Pg1t~}%X{PEs9WM$COGgmyeGnxtdgT2}h5Ck0Fxya39k`_ku=4Xc4fGUXX#(CYLR}#<nKhUx`i>1|QR>vR+5!k<aX|A48tdRDYUvM1Hvofz#00bdpe2PFf9j%#OXs@$BrdPvmxCdS-%esf=|EOMVIg?3VDDn>M7yh`r`h>^rG2;g8Z4F<210h&5O>vXXX2+bJ0vJcP=m_esJRtdpf!K)%nD@{0PV<PhAyr(?Hx8h-p`L4~t+qmCeQ=Exm(;U1ogyK@ldal<44(3NfCqLiedAwWCL6IgX${3l2{QjpKNki;<q!d<1~vj<ky1~O740rq!njRTH_jDaf{Zv8x>#yBO`8x<lz~{=d9$0hBu}pN_!>O}dVQkXcPw#U(-NF~4RLHNL|Z6lT=n(hel7_{T>r)ipqq|M)^3y<aIF!9!~1C1X9li??~0ZuwRzc>^G-3w8Nd}5n1hfxRXz0NEw>j0eQ#fC3xk5CNCFPP48!8wXc|V=jwhuFIbKQaNPl@!Jajf(%r;L>65>A&k8Yoa5<)Bkro$lQ_u`Znk6!q;4#)uejh$0e!BbLC4^yA((hf7FAkH~=Rd4SB$Da<B*3-{QvCDz}yOIis?<Z9fjmHv0O4v&hv!j^3gP4_0+*ECI3=t_3oG+BtHh7h{jZu&PWuJORS)R@FDT_gvotun!ROL_s?|mXm{8XSI_WfH`MVj^j<^f2IChO*>Ub&I98+VRV+ER!O>z7q%+!kzbRO?%h@(>C=ckA8|1K4=I{>Sp7U-wY(!;#5hEcl+w5+$Fj`h%^`+5RqI&B5b0j>7SR3aPJ`(|ql@`x>~5iq6)7-MQGfY}oE;Ut~qC1Iy`JB(2-?aLD;vLJY-Y5$7CkRV5;fwjmCM>i-<y9Oy^xfQ%LS+?mCZ*^bD0f+l62bEeTQFTqq)UwNpUCVie8{{Py{_l(%taj&N{+}=V@q<n_b6M#3*w!Vvvm5K4P`LAsR4n!r}cuU5H9@VuyQeqa2Ae^j={W#Zd<WzyPFnd~2noof_XmN5i2Xt=5tMc>I2&piTc<fR=w2!j-y89!6$$?1m_-&Wm%Ii+OJ)-=eRHOqmY-;L_q>$mBpa|#ou?<74{L0v-ZE`lKs^H(3!Y;~m_f$B4F&mEOJ8GEDwI8d*K52L;Y@-HF5FjT~q90l$3UUsCXnF2gqpVo`n7iiB0=NbGtHM3=Q$xv$AX6a>$AY$XO9U+0>-cSM)>lvj@w>>F<*TX|B46-fd^L5<^3oKQzLQud(cDx<@5JnkUqm1p8=T~Mt*UmH?6s!;9peo#J0uM+ImK5{>%6G)GWF&Z2++WumDIX);akJo3s96`ZGVP0!~`$E@EAzBnSf|Yfi1g-8VOofLL+y1SJWoD^)NpbzpIoE7jq{>AYd&CH}2JB?d?-{4(J(yBC_7AbRa_+g;mfayyctoziP6-NUPZ(HNo-!9+Qb6_@`4EPCWmxDa$B&R3u`tnn1Dl#-BQ!Ks;P|5fYNn%Z^0HY|;z>Gak*b2LwZlO=x~D3Y6O=gW$Jg`J}<dSjnQIt8L^<0YJISEML7z>9iYckm>WlWiEY$d%G6Dr4$e~@NnNt*W|-_wNiE$?r_nT9tz;K-^a)636t!!Da4})2La%EXkx5nh4!wHl9zI9r{^nTHCqnGQMw!<EP*!}AHu8lLJY+g-t6+gPY~dfBT1`(f(eh48!MVGV2^|q$Oxs`jrcW2`NnpJ{>2!&4i$wO6l+l?I(d7b1#05O9D*g4^6tnVH|JJsj*>L!QSy#~F0xEla}_mO{PvxHfqty3a5gmiH`@t5YTie)WshO+=)#8VMlA+n9-uIL>dc!=+QMh1(I(G~<gN{EE^f&aH4(OTb1h*fG&X_Lgd`NQ0$*@U%L<XUw*1!=OQ{c*mjIjS4@ecP##zy`F7DJje0YZBO0o;JSW0s)_H-}mN@1jMp<&#eZuKp~UVU(Z_IpR>j#<xWsOY*YB*%Yna`iQCaG1<cX%DtGkuhVFGa^20g7c_1(p!6u8-~7phFwm;G70vwLbYlqdK!U`^^U}?T7(TEVjn>|c=1ZocrH34yvzl4^M)cmm8LAt`@T*Y+{?(#L2X-0C?^6mX-7c{L%}^kc-?iIcKTopKEycZuORnRG_m<`ThBh|rCf;|3$25i?7H+T*@m?=!T1U(?$8xCXqbMFon*+A?$w?ue4guQpUxEmz>v!RX7XHNXx~XzN%_=8I4<4jHfa>ozePJw?AN4%QUsZnh+YfelW%wXa!up>4)NaL&u){X$6XRb^$Og~nw#b^jXclQf(f<xQoEw4UV6lAIn`a#u#04R1BV}i2*^sVweU9tSyygTA?6ON!)FlVSpSsFOjNBtIF`GAvxlKAJm21FFjhpOajfBGFxcSnzcJwlSi{#!%1>>e^SKX!is8(C%8h5`76R7Qt_{gD{)mg$I_(NoTA%;T>_W=~=&CuY^Wsen;ggD@q(igpMbWQ$CA&0Zj}aVW+amC+r%(2PC}Lf{7NwK4U|5u$WN2J79c7AjLS@lnRD#KnuG$h2sc?S7Xz1G+y0x;pH(x(VkjtnMcGLCyd<(VCAh}_R-)DNu>N`0Wt7vq8_;ZsOT_DB{k?F6wF+lk`OIIE~R9ZsKmFwC;f#9<UW3o_&yfkZ_3%KhO=&Z{eCiosaJ_Fi`9x|M4;mXVL+>@q27!z2F@`8w6@x>A8pqTCV`>pa4JXr?lz)uzCQV=@_NIcT{6Vy@bZ+%!ZKjSHTqm7Obyc+P_eum=5X}qhyRD7UxTGnJadtN1wXH9cpn7BE4)?TLe?0c&NXKoXaD{p970LxUrfDtMMJ>-%|1*Bb;g{lP9^<{4>KLxW%p9uwwE^+(?o>2yKc2o<wlpCqtfrzZcH8^82PP$ck3+8%(nr}*P5MmKCLsXI?BEi~2Yj)iTIuNuq-_{hyIL%BM>P#VN^t$Qc#%C-VP~=APH%Yu2pV5{!V2RUn5mK&{1rb;BkKOI=3Edv0C{ZFTpS3LIpQDSwugmYp@p5==S(?Q8K27m^&uZ8xNh#O|_#=*Op67M^XJJ{l#zq^R6)U57{NCQ^K1dBHy20uYPm~9BEF8(!>;CFP&svrEcISl0QBzB$(RS^QPM%NYZp%%7u7|u9(2=HV4@rwuP<IylPedW1{~+d#aehhw1Pluh%y+UdRZy%>Sni)VG{GG~A>i1x0I0?J+=0&^cejGoGTX$|u{BmX4tFKBi0P7)y6*xIe-_nOpnNF)LJVliRHJUvHUwC}dI3io#)3466GZ6Qq+5<<p#azSQ1zi<gp`oAwn(mpEttZ~@BqTGEF9>bV#B3Iv3kE*VV|`lRJ*18Ms&ztZ7OmAD7Jv;Y?94IsN{&SkrgEbGx6z(K^XW)0#i8B$~!O#bkWBogw)E55|(4hN!M!~XVSTA0#G9rW@#1Df9c<D>cXq4yd<GKddzTCW7xLnI^v1Hp+3esPl_I(i&H*B6mFCF8x%(qj9egsUWw9A4nL%M{{`5dWrItEj@o1ozJqS|KQ@W5Ao%ua!*eFL3TfynEybcDaT)VB7!A@Sd-KtDM`5q#8Y~fbJB6y+6sb9HN?$B0B+s169Z+a)z+6|*QYIplvjM6Wxte;{XMG0p^7&GS1lTc$wKdq3=k5I!rs&Hyh8gE{Fr`ytFsK*yOvxw_ATqBL*Xc-;-nxB;Vnat&8C=L<ArUmTI!#|{*feb(8gVoqPbNz>mnYLdUWvxy<+upYzI?^T<v@SycF!K&A&b=knJMQuReWAS{Xe%%v0=!|=WQ#+n9CT=Z!<qy&Fa>AaJ-cr&v6)go+TqOZhFKpJ`zRj-KPgT0l;90i-iGc*xFR9P@)<dB=nYo0cmC4SKgh!S}AqfO=Pur5#ZeO9E8l5LH)x>O3sp%BL4#k!<g7huE)Bh8k75fCkqd+rYO$L5yBi%xLyjkmf)$o#!!#4LXoZ7-~x=-T}MHw9)#(d^-alKugmC~+FUtwwcJOUy}4GcD<b4Fz&<VxvMk{3O}&&JLlQl}O3=iQc>7S`BYT9GM-a1Ift*Q<|G(IS*<{O*`ea)qttQ(%KH=y<J>Gc$yLG{3KOMe!v|~jV048!TB{19xt$eTWZ4WDl-dqVEVi;u7e_*nyPf>(yCK49`$Q;eR;R@tL633;2V4IQiX(m<$*K4<q@x`X9T&}Qwko;@EM>p$cuC8&LNB$RxlNy<|Dx@GCG_1##i{*}4Pk0dGqR;5ueM#o2(hS74#D>{o>G-(CuzMU{4g#2vg65OmvZH6MKQx_Ap--k3SCB}E1r9?f7`5dvu*M4ZW)F3RGIS{8>Wk)Q<01-wguxE>hVcTIK?la;3gpZf!s!_NCYNsJYo@JUztVtis{Q_xu-dV&YVgS68*tzA#`;DELT;*5ldRTlQnG9Yk_E2JBT<EG;5rOg?5l6Ua}D9X{2YRk&4+{?Dw|pnblQ=q{L!)qxNvUttwPj&5@#CYAbn*+#u^t`Uc??5AT-h$<RibOWEJlqSnr(JMskO`lemuLl>eg&gD_WGlj1FBZy;CiybTbQ^v1Yvj600q*{78^cnGwl>L8KV-J@qqbBpOJo4edtnjN}8NOgDaloYa;k`bMcK9c5t>oBQ|IgQ>`@xi!WW>HVy&5m1bN%XDUwD+K!Dqx>t-DhojE6wk}&)%Z`_N8eGl~|!-jbmge(tYw<q9|M#$+OqK0w~-74)osA6yg7)({!wL|B4Hk4dqpPuzV0VO-RqoR79m~sm!sko_+r&xAl$Pz}P}1+i*p!EP;)pygZm`#IuWJ)TO5u{V*bM7vW!+J)qshuH!&N%6;#3yrtpBefX1DI&Bk?_6njEe*V=Ma7fuQoF1o78Hr1+Gxl(3bIMrUd{ZiBG)QY|zzay`g29qh3<NTeSWhnC>BP?h0`DcGl!7NHI&WB@4gw&MqC7xiPXGbpRx8I6w-Mx=N{fBw`?j6uGou{+G_5b74r)v;Sr`!j_i$bFi~!qDpjiuAylhI#;zG$t-r%aa3Ify|XRN4=J~jE);%)V=l|zgPtNVaiaihW^!@i4g?$Kde{GmF4{4}2G!;U(7TwkhrR(&wAMHcCgv|vUI>Q9iba&;CHa4`NtwEPX%9%{#603qAFO@8c7+NOjdG9KoW1)PR>N6KtFMvejGFY)2CZcMEB2yp(nk9>5=diB<rF5v(i1=n12PV`*Xj+hdh6-QM|n=%Vb$k#g2taS}c<G9PbbYMzKeF?I=T&Qe-uop^DM`M@r?}|hSy<-$@K1C{F8tt`8cK#YR#OJXAtN&U_eadZPgjYp#lE&BjTCW!58!MvG=){Pg*W08CJIG2Gb#hC3kF8MbkQkY?Q%7yzM%B{^*SRW7DAS5)t*;!K#@#UD0#XR<%{Z86o$0`XG6tjfu!1=cb71jc9k^~c#;hZK`Jl(li#mA{xvLO+zq=DS2kODug41X4^psLmC8AMfm^^P^7kw%UfU2)NVsnH~Q<}>AX1Z@um8c@(f^HVkmKDPUom?M&KPv_m^>w1u1jWaC+%C(>AvC^>PBJ4`_H%e-$m@W`jJloO(kLlu_lMd{cjdZ6c^3lo=`HJR2d&x>x=GxeYFT``Ev<NT$MXGIP)>Hq0CD<3_sMS5OFsX^#^*2siUOw>{UIe+n6WP#^t2X^HR#f8j5B3Tz+iBrGzOE=Xty#)|D#X~2Eja>sr?&ZWb*1Ipc|sG9CUU?C8c{DLxhQ<%rOZ%O)s6?f0b$M)(?qN&HcoDcBWdKb{fQr-3~Zp@cvaZRPOfmh2lk7GhKTpp=?WR{CBK0nR5wLbwn+iY(rz^mYNNEY3I&MZQ?e8@~?X`EO+LkH9%djoXnOw*lDZcs&s;l@r42YlF|lmoQN`C!NdzN-dp*R%M}faoA$<Fs$-aNcER2zO4Dq?RRrR?o3*r)H_DZ79B^<joXfz8CD!a3ycCfA1)EE@dt(z!B~4cH)W#t#l4Gw$+}g+U3g8~#&7fP*`m?+%BU5(G2i2+y+Tr3OS(mM*M;8s@enfr>a1m}C$J_w{y^yAe+Vuvxb3KX<K#E3*2wVUL|KA5g$5_9!VIPz;X;PMt_5*o!qsa7E!vxyw=crNbt=8^@pZ;+xyOxvT4N?BKIHQG$lM9Nezsv|`_CXM4C<P2mMfo|3szTHH!eB>aalvq;spX3TsGY%!?IRBRT9;o0fnQK}R_jjROGZZqII<YGULRU9BLWpq`(Z$uVOsePFZ%(BA^wJ=TVvLD0UWjAkh0W2=}vJiYPHBIO%sngG$l#6EpdVEf{{Rc_@8GU4o^nR3P+|UB|>2@X?4(3g|#5e8%!|HmZTdL$(j&0CSE|%|Du2^J$4o@%bn~gL?z}$^bZUfs{m-CI9d$7%n_FDCODJQE<wkVrzh}WR0@})``OfwMg6c9U69J5SG2bt_e3XU!;EbwXMSXeC_S6jFfanO#%=7b9M!FUyQ>8y#43o4>L*-~ZpPRq5k2=~&4ww1_2<{HA^`%%L5^Li!;Bv)<e#EE-S8>ks#VfjK=>7(kA%%DK`lt(#)?=3Kyd?(pmeYl`s8Me41fIAJ0XY}m$fp{fN;2hs*43zL!9~F4K#<3a{~JbsM_gh1yZjYP}Me(ekh_1Qp<hH32FjNY9Z|0M5YSD4Id>s$oyh&ikO6Q8)0kur$Sae$e{;dD~m98oKmj!Z#<FJBFnS&DQSUAxFVe)I@%->W<SJ`9OQa+l=-_#Q)=uYAq;@QvTGRLY#lO{z(Ac~jg@-va<2b~@<*}}55AS$!I=S^=loy{(fLQD*lw}uinZ*6AXf~N=V3lc?3O@#W+H!rD`(HwB01)tVvXwTJ-}4Z3z?>s;uz#6YOw+eFwM(h%~8_>#+f!w9HZ%Ko;)nd1!cz57-i)K8y_7srrcN`lPH#=z5NNY;SYL81}UJ%zv$aQY;jeP;a_?Nomp(uJRObqi4$!v$zcp{<v0(Ds|%mr&+@A70}1K<!c#FbkX$;@TX7SMaz0wj&cIkaOS)_&Cwf@ne|;u9<YhX(&*SOCW@@&=lIwLLn`HkDH4C%jYP=vNs>%;fRFN1>@r@Q%jO0Wl1UsOY^;O8CDMATcH`GS#P|i*4Ka+EryO%$SM8pt;{T{%#yh}E~FqTEXLxI5Jz0L~X!y8!QCumOgW9%7ZLdGi*u_-K0-=GNeF?qZ=OZO0770G@6mOtqL0bBtDg=MxcPqNqs9Q%&wG1?6c6+@GNUU&6mZbmEzxL|pap?0o%J84DRE9%X$dmk%x48m#c^0xdu#JM>X!`Ezgl9Xu)9)4R?`!v9oyo{6IWp?1P&b!2P7B`S@)ELNfT^3DcfyAOHu5`#wKtx1o?nfjEsZ?|q@D)|V98YnA%@05fhEX~buItB>{Guc&LBy1w;&CWlPmPv@;9{FqhYsH#w->Ouz!bpC)nTtgu2p8k<shTsvmKxec^w0sN_!uU9vbfwt4xvLY%0cFV6;ZyQvFlW=`2h&J?11X(%h*dZKN)~8OyrQ%O0zO!uQ-N<5fR~GAj;yOFiT(eiS|9JdSVEGSn4x_m#2EF^JOhoXAcA80$*_la-$ym(bIxS&kP=;&xiN+-sb&j?IR*#w(4rcJigKj+c=rY6P>%gv&v>6fQJQ1};H!y_?hYZ@Y3hP!Dv939uqbOA_$D^2+VnH?EP+W?>OX6sD8IY+gl@<oTC=>_%K3-mJCfHzCOQm?jBq!`y2SJ|x?~(70uy#q*`?tnxg)qQwT|3Ia?`0#64=Ahph=^XHp&Rh0^rFm-hMYwdx;6+8BQ-#UX72g8^$Jk#tk64%a%@3U7(@1?*dg>)PS3wwUWiEtv*zz2W7+Nft13QCjJjNA>J`<OKtHMVy`n7QIB@^b9Cmg&ZXvs{1drvyzK8#8@qoZ#Tq2jn)Q=y}L=&}m9VmSr!?nyi;r3_hJF=fP1^*a`Lp%>)#RQ*DHA)Kh_)?ARO3kq&ooiXUrijR1+;jQU?Qgp=M+o0_oOg9}$48Iwo6qzi~$z?iQyK&ts;$pC=wvLBPMwOFE(^#21K?0RBBfmUD{oh}sD!}natB;j*pT?|aY95juUqa@PaLYNh2=1~Q2oc1KN!Cp)_#04);R7gf|a7vxHCU7F<W@_bH1}<lsff)&2!)HOZqfih|JRehXCr|Dqd_aW>#4l=vMhNwuRvIN8eJ8CUSxG2bl=|J*iYXA<$PW%1a&X_D4@wlO6Xi6cSZl-TTQ&L0*m9m-tnjg#aogp~CnNk-D>s!UcFj%*aH?Obe$F`)1LL(9AW+d<2xM=&ozoeO;~A@A>CB~9W~hzMBa3*+Nf{aT14@Qqapijxev<t4(*aiGx1#79=;!QA@Uw3&L&|4rJKdlK!a?OZG#JOkhEz+)Z}Dkm2L+1V1fM(2^G|f^aBNLpE!ssU-qv=e68n_)gH5iYuHCLZ?lol-Tg<0Tq`%kTmul^SNFfKklahdg37dput}7^~D*kGzORs0rJ|@%TFy7}0R*Pqc$80ek#i6N+Bb}HgU^+BLrZea|Nv;IBjiW(Vo=y<dRe#Cc=B-epXBe*kwu*Tu?~G!&E9R_N#b%=R;P4Eg9w>{IU)MiU9JlsPKv9UN9VPpynVXCeTxc*Q`j@LiEW-WKMRoHrkkd3f7grvixaI<X5nN_V|Bf)aIucJ&NqeYMelXh2AZ+(#5iAxo{pwH&*Yw34OI&CNFyGEYf6>rm;Ffc<@Yev=Luj44?JkZe!=Tyu>nCRj-X^MEAjrCS1WhsHNY*mO97q{BXvlnWcx-9J7b7qNV^z3m(S8dx0(`SXsE*ZkdrM$Ssiyr&3}zt*<iLtv`6<>W;4Z!Ofs|<Osz8|U@{uW_<X(k`B;@1X75PX{{YUwHV7rY+?G2GKbvHWJBD<|iV{Q066i}8btwkbbOb}X3VB(kvawivMMO)?g)>iKaUb)uziX!Re><r+_<VwyRTq=`#HR0&7v(?zOL<i6#bvCdALQ!Bk3@1O!8S8`8SM7)y@Gx-{>lHklDfL27i16@zkbxde$r4t0T^OywP1A~lUF?Rc>p>P(lx2@Tt@1j}{3IrAK69;QPbV>Ns{Blwgt@1LbZ@~gnhJGrQqe*b`>&ycl|B1sIG3Sya*53~pLJr#&wzBJ-#OKW1qhyQS@jFwE5%pmw_UiOp(B<U+E{h3@KDCJqU1Ip+=l?wcy<U(5)qORvc3HjFsPE_v2IN&Q19fAvoo5HGny<*Q4am^DHN(?i*LD2p_riOQ9n9di!ii~=gZHC{k<&;gVvz)hgyZHVpaqp!Q(-=VOS)mM^VnqT6kDzxlMmYt(Pn#arZ;gls!Rb62iwes#-^(ve-{~R(<pI8Eq(J&@xSZDkQ}~_;X*jsFg2MNA^mh98t2K%njC;e>yWQib23({Zv*xpVt)ovR+%nP}a373EXxg7=eKt^+i3TE;GOqC5Tr2ZD#HJmhC3B@=C)WAXeHgA&R=7Nt7I5UVx>biV8VnTp^pNLT11j)bOXnAsYk1ps#RNtH2uwa5|vmd(L$$gxBtKI&0eFMPM(Yd|7NFC&(Gczou~&?O(7bu(_^-Co^{Q6y7BHV*Mt3`%Td9b0X4PwHYUth<`;;R>~16tSNKwJI<Tw3NQMjiYB0iL^Mc?c&p!T*x$N+j8)%nr{NF<lc9YyEXW5cN(W9`wjZ+qo563dyPv0G#xHKDsj=JnTI4o7u@djA={hSvPW_~0`7gudTqV+%FG<#)osCWVP6ntQVZEibISp-*<^UO!k;d253^VDJxoA9l6=W)?)dlICP%CV7rp!edKz1(BG}}-AYXGig|9_nZQ`VS#5|my?TmJYb^L@Ah9)FD>`rDzKW*pZ_7`YRty5V;WPDU#$un!e3wBxmAg=8ksTXc6+6&UQrlJSi2<8Vmn$c=|m2RFz_`@BH6xe`nV<m^a-ypFnkZY^if7~Hi<M~3&Z1%U1JP?y>rlOXWW<cIV&T8OFW&^J3etOO*I)-*in1_pN^KMcS%v9oX<Cq7|uOHxzV-B$~>dm)7kFs{S1u{}&|3Jy1A(L&XEVmuy$h`P$-WCJY?#V=I+N@d1GXiO+m;0i-`1?RtP|JvDBo51UzW$s+mz|wcd5T%r#CM9fZD0U-#CavWu&PGZG5-9w2>yMAl-YuVSU&_A;-8gC7>)UriQb)nk?@geVpdcFMxV(pOt}qMWU&l7=xBbqFVFW9UB!;qFHZh9LyW$wM5iboJ(4`rc1yfG>Iwni8i^pJ_?tGR!QBZ?_6V+a4f{%h3{ApB50bqTwg7pPiML5}8Q8;R3Ck(R-<zr;6rPmIBkIQ5SszXzOqyi^t1ZvaO`>$W{319$422RIF?_2-#<+lCNah>hK5u@BR?>JUqUS+!PCqNztJ1hX<m!pe^fCb7!5}TH||E%pqh=tujxj1c8w-gv4s9bM8xDML_7>xAEPr>^-z1q620hZ^c%pioC!EcTqcD~s{Q-BxYH?F$nK~L;y<;$_AO9~#_a9AKq&6<`86w)5!F)-sLUew<bHD+lGfcJOpIiWjsFL%N7o?4ku#DHSZLaML@my`W#Weo({7kd$7geuKRjj7!M6acTJQ`W@X5GIcPu)@sCLk6DEE=uKp&=(xQB^kQU<U2e_<Ih1Gq!;uTg;I+~=j*<RAxQYqy=W&FhF~}G(FZKzcy-z;fa3)oa8-cU>q9t*7smx(sYd{Gm^0P=&|&^=Xm3D(U~s!W%^dLaCs$?msubDi!=o0>{>@=pU08RX#mB1(&`_l+>h$k=FYqo+>JyOBNsCZ2t|7KSANn>Qb{mvkS63-e6}eso)g`${E<Re!Yf9EGLi40DluH>q*qkZ4x+Gs~sj2y)!}2&qcy-w2D#4@{VAEPQD6sEikQbw7Bvz{}ND)u>@<pTwykw5*v9K3aU}V7V?H4i6_&@Ryk?3*Pr2Uy1gChYp9s==T$^dc9+7;4l&2WeOjFOI=@>RccUyPHHq+esrC=9z*?NfmitJa>do{EAfLl)2+Z4qdA2WuPLyOY6w$^`Y3F^nx=qv7>9429rpZg4<~y_{_Xig0B|OQ065bHMBH3cMEZR(yk@Aq6uzM}>73;fQ0tM*aV)yW8*o?|9$$H3hwRi&QI~x?%nA1Lf-=Nu-oAiB!4St;f*5@p8NzodvH{Wdu(IUj!nfQU-%(q)o~nz;KC4%us@cona`@kTIZ;7YNkqV4V!(zz7V6=Y^i0JF=t6ER)`}IM8{?5BsEBIbMG1%b1P6$4&J@O==|3l0-=oe}5lVVt-1VPKpQ!VyEv*LHcMdRXDZR>xLI9EYB-M4NJb6^SG+#rsuWWON!_J%EnV?06gw=&Trj%#q>9i^XB`@H!#7z<i6W;ZaMsOUPLM@F$eB0O_#@*>+0rSf`SgioMP<X-HW~JT!sWjNbp(X`_}Wk{(Aku!wxcL1T{3kb7jT4{LH!M_wLMpW=z(TODRq6F-etA<bU#d(&jcHV!+4Fcw;lhncHQ&ARg$Dft8SPJ1~clZA-;aw-US58qJI3zsuUm%t=wx_GWo3Lo$A)jQ#dbefe|M`Z{TjY(-@-UgV$AZdZ|4>hb@rdaLC#FxO!S9<mp>d(n(TB*pRre{>uV&+dI9?mg0CtK8-~_GlS(YL-WGjyTyNHJz8uq)AK@H%;1?jZ&Z(cY7>-vUI`pqMuIgr>Se9tv(ui1s&WcElj``vNPaBiG2!vRyyl(KYqIwz2QqM)Es5CQkT_dQ<*=bO)tG19{tg_ynH*od9#|QyNs`W7Aq7`kpKcIPM8o0IRK=956(v80g_^cNCCN(;;}m<)lgqOm9>Y>d|32G3P)c@bE^f}3u@rdfeJxje!;z<u2$|l&U@~==g>A2RrtS?LSK!%HFDM{l$k^73+8lQwYKdyYt*u2$@)&7Z)AoW<R^ND<P$$^g})aA8Z;*M!1e33Fq4?cOpu@lhJWRp?pDiY@<m=;yJ?cF)sW#kI939~<^~yau5aa99H~XggOHhLS>|0v+nj5MdcO5FIs>}3`suScuW320+QxPu0Y>qCtOV6H*Y8|o&cECE<-5#TXQUSH@A+=!uqCy~9_K1apCz-4S$@50t7ktDF=K-nh^X40fZgmWNpHw&1!sNlR#`eV*Br!2D@%r2usv0nYOA!B){<oww9UlO3fa}W()@N82nt*XryS78?^koH@3eJo|4S+<1LVqb?`mIe^f7z*=Iqkr=}25ZTaVZ8@7?MdS|6)ECC^kurw@mi!b3C$h-j{hHOo#o5_vEe`N-p$y+<Mn1VIo4O{Q()p!sr`M2rRVgkLG-q45j>QH^5&t<23}cM~HhJ=Jkg=Mxz{{8F;qbrerjDRn|gDZg@dqEbLq$3xB!hK>}p!v@3y5F*?_(lS&4A$=oxvyc-Rj}jc-Gv^zHQb-TGL5CXhPR}#CP1161r{`%4?SNw#ev$<Vx=M<nmV;sn1UpcvoZbxzNpNqhC5nKFDXO~dQRyRNxKKI);qSgf+qnY-L=h%TF+}CJP^Ya>ntav=3SwYmDrIL*<r-FJ)!Q<%FdO@7*LZ{Z-mJ!qnaOcaF$1E9Ec29<ozkIkqlRyX*0GP_I$?^luCiEm1I4vtw5Y`D0>y&SuN_$VU1F;rQ+xGX>5c6=Z|1I!GSl8J|HpgS&RJfyv#UQjj6bf&#r3<~eH4F~rWO#jm9E~je?Mow;`g{Z@iunkTcp=&@1)(-)^fhquN!;xayXn??fvW%n)&IOC7sRO)tegwd(nXhE<2Yc7H>YD_%|C3$9qgcVfb<BS37O3-PHHx%P0M6t>vfpm(p|EEjH&YHLaKP)3>_XvhLcbOIH_5lk&R^mA9LFg?eZ*IdiJNuSefbuk)rjO4K7eoJYfc-aEg$;N>SLZeE@)v$p6?v&r~+oO>3Nc@MAZ>K@J)u-=W$So_tbw%SYdt&Fo|mblb*iQHfy7u|it!!uUvF4JlLHy+1+RQ<1E(H(Na01?g#FL4tZ-*B|nG<$@jIgzpC>oxBUwe-$g_itFJP=IzD34^I}2UfWc^N)L$X(3T3G%`_K(x=2pwlWzp3_}V((6&tyq)82va=RFfJmn?2X`8T3BDtw<6Z~mGw_x8EKk*}tFf96b6NK}w&dYX@G|#%n&?xLY#(0x5&%dm2dAV?4dD=~Z?V?@&I|;%;-zA4saiQLH6&gtNdw0iGe#NJS!VT@icUg+c-S@1A29Cg<@y4mN(_CK`xEC5Y!i4#yuwUg{uH^xDhehL*l24Mxa~$W&wd}Ul$Z_eo?4$$>FL*whw2r$v{@+?_2J_Wf{<m7^+hy6DpSJTut3UR*tLi>l=0ND*|6pyqo+V-5S=0P575hVxlwwaZX4vIPwwy?kxVNZT+|yP}dO49Uumwe$%%AVz7FC=E5`E6DW1Bo6NehuA38V7Fp<RBfzA+~d?bz5LO@k|qbB@KveLCB6;zfFNl&?^Qyx?m|WpKwmw%}?tY3-eIbwN4mVna{nJ?o)I>u4F73O(*9f6mjf9=b^G8)=&*nqXVhFk%K@552LP-&9RV%-UW4GJjw?U3(KdeU25+!M!$2Fw$6}Lg0gaSB{v-CkO&{Qixt8x>cmW{M3AJzD~Ozi7q;(vd~JJAS+R+RMW%Grju0KoAk;?GS;KDn_pKyZT&iNhb^6z^S>(=EDK3Mm?V*O@L`2X%3L@pO{u58tdQ%c6N0uG$3-MDQ5s4Np}MKv&iC%Jji5jw@}ZUXG*P_s-5al+iWT#t!X?N@CP@3n1i3gr8fO&eh(~^p&WZrg03w1NwqvtKD^yL)Qey@Q8W^zwjZAb7f*wrRK!XRc5;#y`ApiqnLNFtn7yvU?_6Q0U9*f7bVs<<MJUgnVgIQr53vX6!>`>}byJ((r6PGOs#{>!xJb!aeWJIto&s;Z1Nea%!Q*cPO3zbD~@J=bW=wj@sNU~HX0Tjxy&n#S;l_}140dDOR+MGZ^azKf_U939(KR<<upJzA441dO!dfrp4t*usTr(LBP<ENqU13Sjr|GSrIC#$KO82f97A%bWDd%+MXU<a9f3R7zJ(kAn(HTpTP@!)ueKUPTctw-h{+-AC{;INgoZm5%F7V5dAkKMH8#g;>In%}D}he~B!p;9Rc5lf(#IDMxs$8pT8%FFTYtoF)Rwq?$(UuGPhTBFgLtMQ;RpCws}EcBBQ`;>g6I;QEtm^>4-K|5rAVOS!>lk#{l>{c-(63r4;Dm9io;pZbt1IhapQ#+MKomLX5ly>TbsZvWNb1X;GVGqrDO?SJG?D^|&swQtXo7A^4hi;W`zFWyaBEA?mW_*M0l-?&MA1+0eYLZA8Fl5j$mc`QYY*KopS1x3rYFzcOTH4;*<*F0RP*6G>fJp-SHwwehBDoVVVR%6WC?Gk(4J!HQ0~V{*@@L5`%lzdlm<)wmg(|(WY{l!`rqTVSrM&jXGRl1-hao~6St5NW9CEOrqXtR?0tsNuPqtlzHYR#f=BG|ieJk1LN_9-x2?VjN+B<~uar}II96=D=Fu_z*_MD?snLd{#KY6%MzOqAbgP{C~o{2jJ<b^`{C*_{PDrS;nxJg{2G~2KH!<|SvFWcv-T}qzqZ^OTKd>fyCugug*>5y2VQg~M<8zvcp*<5G}cQ{ElG!!sYqXZH%XrV?A9mLS#haxgCB6EUOQVNOt)$)W=%lg?Lr{m}%+)wS4r=+;bNgdw_Be$b=XuC*Jg&3%`PfSisq-cIB2~TaA;`zdq4hj`I?UU%(sWVBulDN!jD>QLBb?D9dvQsF)c})zX8}w17TzWcYC&XpSQB<~yYbnu2@s!9B2+dFy@Y*W7qXL>FD_Mpr%`hBKOkBiX-rg(EPVM#RF3DsNOn^D1;Lgw#<Dt&ou`|BdqjzphsF6NW%8Mpiu*y-c8daaGa8V<Tm%J^Q&duR`P`gQ1*sXwNUu$1Jog~pV{`Pj-($;09cH;R7ts>9voV3`is9`B?Ew;OH-jppaKesxoCek)cx4<iV0k;!f_ZDAt)yA}Hll0QnE${7aKRb)Zp-SKa8ZWZ57wJtE#(QeD4o<@)ixZtF8wIo)Lmv5ZDZ7;|=az@*yN9JZCPJQ+5{r~K`>iLH2;8mL7VDKDU>?+2uh#c=*LEk?a(A|>$78EAZ~yPTr4DENZoS)KZYyoLk|=2$N=x36q#HUP<2&^~M_+pubE-=M#bn}f6-G+cW|1QYO6P8rKe_j2w~xK9(2era8Jlxn*`DQcwR6jwi=X2$K7BXjyyl!ga0Z7oYrSEz^Z&#y?`-*{9oONfG=Q91K&0ozwYSJ^rEja#6qP=<VFb~Np82X=F?{6tceqyX0&W?*!5{B(Icsh*DO|M3F15gl5(6|7g$Yi~JZhKg{jcM#+}O!pKUaK*5*TC3@y+(JG)ekSy=<|Vhlg97tt8lnLsI8^#+H-st&{>r5zZ!~FoAJIG$#<qvvxUWC;8l2jwE}2dFj9PK7V&+T(hos+IlH*8Q-5Z3tC8K65`n@5sR`|EY{!0ELK<lW(z81ZmWZyeIyl<zUv8|To}r!`%^ugQd$^V<bOtcPN_BFYegcO`MgxV!QLq;jC#I9cg6rARl=CN=+gGi{5qD+y<M7~@4*Vg!DBLcN7F!b+$ERsNu|DfNuSclOP%dFf>%@uu^q3@hKU>p=-|Md2+)BsNp)lc%sD`Y89);i$dtqeD@5{mq$%sTm>$zNdP(av*WGc)7>P<P1j^LvjYe6AXS7{tT#{zUm}y?TV4Ym(pasjcA@dlSr?$(b;mLs1HYju!E|vozOQAMr44U}a`<s|$x}+-vOYy2ZCArbFkEvqr?Ru%)<zB(m8#Vn*N<G@$m%dU*+qkm1t{wCrBTr0H+QrUoo2JfJ7j}c*>OM7>$z;J|uCx{AzF~4vC=cdyF&opePn)#zal^rljaCc{Eo={kDbKR`!7jQ-qZHCe_0#OM-i!0Rn#=y;_67-)O}l6#uC6?{6o;(t<G07pwJE+xiaEB4#Tv~}o=P5%tEOvzE2UM(<XH+T^BPJ4sf0Y6)SP6a^f3_B_Qs~^l0upvaNIl8A~^^ubwm#p3}68un2iAXXK%5JV5Ej&Uc#xxN?45aJT3%+CJl@jVuKx|Z17Vu(HDYxo3<-(Q6mL{3S!8S2jI@&L`L}0z??=1SqRiYjrPk#BL|ad#^_NBrIb|T=%{fdV+xBabd6jt60GB8+5j;oaGSu=2-2|w1b52xO-GT78{_CCN3QbtXi_JnXP78{9?xhrNjw;Av^VIgk^3YGg+@fBlxd`?S6`gLdkkSV^F%UNL}r>yV>3E;yq{GF5<)1ISeG?(9n!YC;8kaXAoo|(`V-fm8?4;b{6=p^@W>iwBX73+sr-nZx;9T0_UY{M2#5XUqF?{3<D!sQ>V&f+K^B)Nl$nUaT-LhobBsos%S0S;*$wi6@!TaN2!On<0hDgvoRCb(NVXlMe4<xtCILn#M7^8x7k7V$uwsE}Hi<|^gF@tb{C70-LA_1wsK#FFp~;%hXl%VZg5q_<3O2wP;RYIFU?GGPv}=WtoRrQ=;Kaj7IWM7y7pZM`F(i&v=ptY9bhP_zqBaDgg&|RtrcX6W`tegHKMoQ@2_nbO(veyWxjQyp^R{g!IQpTBJhuupj1_+N%5GMuQbBF2sJuEmKX2xX<usLsSuD4-tQ@nrxL+N`UvMvKKtW*`O;@*FeW@CiJnnzpzB)<e+O^c2<~mir*v0aOMAAvV-#jA-4KU|ioLX?bpUD*mS7!#Jf+I2w9LQ{?xpFI)|1u;)2kAH46WC2j(VFa@4|&F^%s=7|E%+mTL~6O!iPmj(+E}MtJA2Zc)Ho2*X9KaWx4NBl^3}<AxTUtem09-HKQ>v{kIM06-d3zpX3lbG*weYLMsJP&LZL*+JT!>FQX5V;D&?N~mismn$^3S>+UogcADGZ_stL-&6^;+Zg-&62KmKXvR5;E+0kWy6bT|4fqX8g*0Fyuf7#fgBMDmbKB9i6d2Q&i<(T5PEqzEOFiD-_(Fw!8Si~<8AFat2a004R%Z%=9bxIUU>pmgbV9Mj@pc-S&gi;TA-IS;wAKJ;9evsXytL*wK>e*rOdU!GKa)4Qdt2SxOyV5Ox+dz>W=L51Wa#^E2sgY#K<FAx)NP<?kHAZx^<MFKmoecvFG(x<gR4KM99m}fw@G(vmgn48`5-{>U8?nnxfS1V3Z3ngc;BijiDjti~1s3DmyoLhX$RzRmLKO7;_A#veIHnamAsM{SAy@rzsWpn@9`!TN$ULc9-WZq)P{3cWAJEh53zd4Da)ShPcF#MMmH`cX)@;KXFg`Y^mpNu>(@c!<p27^o`k68k<n&e?s7*SS~<L%X3f*V4l@K3(v{e*ViAP9NOM;vbrTK26%V>87qT3ae(7~5xoXvwk=?vq9YPm9aq^HQ?=QLyD3DT4DuEz}eunm`_+4GJKD43{+gITH9_A1hw8=GC3!V8J8c%GZf^^F9S@(?%k||JU&`hJUuB(k}5$@0pA}AV%(hU@SI)WkYowTNU`Ka|b8($PH#<0JFXsW0%FZtbk(l-5igQHAt){(&Z|ix1grYSEG<^0pJg^!4qT!6dR9ue9P_jBlohJUp8v@U;c4Uq8%G(E2bo-6&`$?63V=p=k+o3_k;3G9SKdv^Eg(MB;1M=rjYneMq@OEsAfMVBIa?4hq=W*X)lkDxV$Xg4_G!#b_Qn8B`p9h2$O?c{%6ejE!c9PvN<G$A)3i)@>$hqn#<r~TOv{DBe9B@NmA(=*C)Fadot2P^FbVHwZH+up@m(1m0Y;%VIav?lo!c27egC7dwVSokYRrO#*e$ajuqur+`8|Td-$LY>y7rgKWymCrm0riUSF)M%E$eg5S{snl93l5uq*(yN#O4>5pQ{C3u!9M9!bA;Bisw2T7FP?H-`3P(fIgw=2H}Zs+;W6mt=2k$SDH6I#$1FNw+lWHB^uZV7_YI(>hNWW%!aeq=_;b)?C$g=hFT-v??vw`F}i5JOgcA`eK(UQ4qVECdH|ZC|yJC8#i*CzwtgCm34PD_$lhwf&?aag)o@lBK|9KPl0+rrr+A#?+4B}qD=dj5dvkQ-V((94VW?;L?``3BXr$(#l}NRLx;hmm691Oom}JQ?X<iO?1l~?F2@NegN7{WgbfB}8#&{%p&u?FyXd@7uSAO+fiV~>I8riWNmsXpP#o*+ct24bmcxMaN$R(IR>YbYK(YWPgU)HS97M)Sv$FmQry=~GM&S()24VW&uqzTwS+&A+Z$=Llu|Y^2fjx2|DJBjq-~dzN-&3Frd0B(XkZ<L&3^`1s3-#|Y3roit^69qN!y=>vghLyETx2fh*JYX-iis~%olpP9XdT%UMyCEuuc{9ieV0|XNY_Q0OC{Y0_kv;Zk%*JcE0lB4g4&7^N3r8Z0pJjXWH3hcyZylAf5^MLFmO&hPgO@h)QUxV<&P}9@gYQh*Furs7T%v`ee)od#QEYWdbgbt1sUKbeyfUtHY^MQIY11^{Xy<O11hzu7xnzze_f4?hO;?9xa(Mh6~6Ofu=c$X_SC%aJ26!>Zva(voUXb)?CQhTPlwA9yVDBPSMAxNMtdn|g9;FJLQFbndM#J3_d?_9HOak=W~Nb8v4l>%{7D`VHACKK)Ebd<G{Svtb1bs4HEoaDEiw(unXy*#neRqroZeVcO}Lvl2!mY5S3jlzx;Ew>$roAiFtJ>(<&zwhu#><9DU(3}%Tb*SYosf*>~Oi{*r_Agp&z_FF#~1(((a^5k1tmIKuov+!ec-k^?hdkwhES^^?bWuv5+Y^tXO1%Z)$~psVZt80mu5pnlKmjt~y?aVE1y-VzKdr1#<mz@7i=LT&s)RJ~0k_Mjd}4J{W|3NXrO}F$P%P8+h_6QNu?-I~rYuj_GwiSu-|(n^x_@gX0IahnKzFc694(yrr|tHs`dg0aXVQ1|W_;6Y3oEE(L3ZLc^9(^b=fqrHd~}-f*8CN0yeh{9n6H)k}C6edZrlAlI!IEq8_-xTJ|PFu~t#kA1G&&x@x9>YBaTq91(DSio*f-sYm8ks%m`gwJRb{JYzp7)ECs%``gaE!NlOCi=&)<|O_8`UDo*j2b{Sh$+VBdb}3XaOzr*R3+6KY<IL089k4jLu|(&atF)()|VMgW|9?iCm~0-jf-?BdfR-v00q4!q8q?cg%*#5S&SR5horC08?3kR7`vd~`+MvM`g<5R1wSO9@x_X`%ksw!ma45w6~=08uGQu8fB%EEts%@<>sT1(x_y>B0KdP(I4})O(D0Q<AV6FjSLIexeLn0h?dv9|&tV>pxtNzNS;C84N4*DXaZepp`5k~!v@+-bW<@_GAp#ZQ%m-l?_FC5c!!?Q80y~M!L2N9(m)#H5aZki*<vw2BMU5{SmxO=0cvGVwjMy*k{oQud{tkTU@$!l5TW$5+CUZKg+l9>F#k0dIffrnXK?yHN>Tlo@P@JhX0VLCd5^6ehJ5_XxzZ0c>pnrwjQQ?~1S2c3R6+(U|Fht|yO+jG2>5(`B`+wqC;zDMW=1H6~gKs>I$dzT>`Y)qagYBLyNxwYCNofdsD7T+;v#D4qu~;@)EGEfgNK|D;jmMpr2bB{iMgM&*K(&7=BQQU6ry7zHq4same#NfTY+nF@HIOgxz*Z^gEgBBylo{?=>E^{dJkjxq6i(8h<NsAOPJz!a1Q!$0RBAcF3xrXdb374rA5htxIC7>qX`OonhiFT5o5>jcZ<BypbCQ2)^?ng6Kldr(hgOb!s&fZ2I7GQ!jcI-`8L$(-N%pGQ!&%Dn<yQBH!!nXv+hsn%yG5+enHWW&!=eI-)@>fIuib`h&=MI*+zw)iGra4;f-wguCYQ(Fr$GLs%w7UrU|#O}zbJgHj2-KAR_clphFJ9rFzDLh4o6CCe8y^-^o++35Ar50$f>GU_Kd`!sYk?NY;RnFSp{en^YMUui6GZ*l-vR)K064vy^4aW)6=!7R)1bI!6a%_zSSqdK}^`&JOUD`ART>a^}n)eo=2C-;m%*c&*S<=n-&uos-E85=`w=<etL0GsY?lTAU7C3S&?y_4--FfPmDas#HO=QO#JWX>&w?slm|}VwCZvCZ4P{R*s<;+F4r?*gvLep!_|3rPqtVIhB}5YM8b5>?<wNNzLc}LH=*OZ&`N#f`@75!;cybkZZDc+jCP{pWM<_F2v_y}Bn-2U@zl)cYHMk~pX%BwS31$-h3XV5p#|=rW8w5V4MASl@x%?$6=n_w#!B2nq_+e!TIwx8VC_SV?(7q_EZcyT+llfxl#b58m@}SE4>b0IADN^>mE+|zO4hrkWP<s2lWqrbm~a=*hM;vA9qbV9sYZ;D*yl{KDz(3S2pkU0HuWctH+@yK;-Zne<sV=cI+Cc&@FFtKtS(#ywHs(0RyU|t8~Ynq?LS>&(5g=XaMl3aLa>||4Hc&;obYVi6xU%+2<7NaxYNsaa^vBU-blu2HJua3Ey0yX!|^_7JBPGH*=oHY*K6Lmf0|)k&WIwhTpf*39?+;O)y2TZ#YY(Q9}2ueHlqXTL`Lw+DN}t(fs<?shi6v>iZS{I`?IZBkC%=jdc2MK3!(!wG>ba&ig~yk1)nrrdwS7B>;!ilAY<olT3<O>j)VIZ)T)mQcmUcUr_XJb2oo-FDRSyf-n7?y^H;2^-#d_X)F9ivWp6WlL~1%D&+XONm<)B)DLehlfULm{{8C!YXGz!{voqEx*4eNpFUd)1vi92{FG+#1;{qO6LAE1mb_OPL3$`qj2=8GfU6E`7t)Ber*0qV9*v)VyaIFfs8l(<OS2U3AOBuy=HhKbQvglrrrAJ5ACd}MuB61KO;6^sh-H$O!qCW&dL~S!yj*Xj>9Gh9dn8p#HAFvw;xEw^Wf%ou}aNGa6le2~TNH=JWTiHOllg-y<H?3`>km~v@f|v?b0-=Ie_`}pujrgRUo=@bU0Tn;KQJ2;!4W+|xB__@gS&^*&gUAP*gV`3U%yacXP{E`b=AXn>53TV4#IHmS6*0H)XzOe7W8Xx^6q-Ak&iSS!yQi|bO{)7*y~IX5tCP;M%Fp15onBIjT)>X!VnAsi5h&fd94+leZ)1*547~xROLM%zTP=I#tL8+2x?}TraKq@mbnWe(n66_|N4c8jN4=$^UQ(1%`zK1B-d;OX4hipl1yATzxKY|wb9?_2|4@d5t?NNqobSx?_cmo6^&C0ohou#!O&X28cBmh0shxhQ<Y+<aRbys*kYBz_m1p)P`OBDZciu6VDF|XM1Aoh4GUx4QrmjP@`6ndRn=EZ@e!!)}0v)1$eBR7);-!b|rP{)>lX@lEfVZ|C#6XCScS+UfP)hQnN!#c@C@09Jd)dT8#m(H7MC7<i3sRoNM+wM}(1}Wc{J69~PJM6>@5LWOZ8}-u?j$0y)I1&A-1`U*JB31qHNrZkG2Nz=Gu$gVHOnh`q>4kwsLLihM5p=fgaa0If_Tuugkr`Q%UPn!wW<%+GwWCy6;KlLhK^?SZCW4aj<Vu9e%*cCB{#o(MD`SWF1g}qi&#1y$;Adsz%Cc0D*=2t7wH-|_n}96?}}-$?@=4o9wSBNhj|phM$N;7@Bga@KCCnJ7JHW;z#5$QOEAg++PwqXCpwuOI)PUdL~<tOJT<Le*GbbaL6zMK*J<~kiZ+0G+Epl%u*fa^c0zNgy3TZY3NBVjHa@RAj!g}V6x(N}>(<=k1!k0(R?MHeSDTnYb2N{UqV7sr02h)d`p1Cl1h{qeBQpCO%o@pU=xFwSH{-VH;h=zZa-!pKGP_bB-*&tl^3DAmpJe*uojo+M6DsM&!g&hrM_26tJf@Q7TxftQ3UC!oDdboMi+Aj=2OmCzZ6W<+PvMM5;Ck#-E3zh<D>4{nU<O-TAJ?(nq#w2Kq?}$F9DG*U#m4j<?CXg|Ojm$$BAC0^LbVJgQ^JKTgFn{8%S`I+q6*IbOgz-lKdiqGf3@34-&+e^>&0tFqc4Zr{!}y0B>MHME~Wf}{OQnjwj*6BXHt+fm^JF4vAy<3y1J|YTB~oJSP5uzJFt==8yfD)=};H`L=BmcP)Oe406@v26uA}>y3JQWr~r<siUU1`UmCS0)e~7qK`4+nzRKxEJJI8}1_zjbsSqGfrrI?1WVuqp#2b6VF@4*F0Zk-Xb}kSH2gn<^!|Z7wJe-&*MJPcSNmznmq9uBFu}DNoCLJG1s{<D!+Dz$7K;A=X1zH^BuC;bB{Z=>C?Je>;+=(j2=}Ucl;+F~kWe@?<gube(43FRH=4`o94HlJ25UEgg9QCk5i3ZSyHk%$~`O0lvtyHw<^Q<i<E9WcV%0<N922klvb}w?UM&_ec^`F4qVQlt{INpRq^UF-kcxAEEh!A`0LC?dQR>x%kW4Hbc5kPTZc<HY9PFD0&Gapu7n^Gs4WRgi!-<uxMn<Pl_-0w_D^5^D>v|{0C5gwwAp2Qw<t^6UU$~a=zKJuUPPR2_=*-mJ9Fu}UdekfnhAWz0tOM?3)J@(7jDzA|pNSCmUOge2>@4k%iz}UqYviNUMXc@w`_;w{v7tX>a_(X(ZeDoF`n9tQku|G+eShV|@oW@niZ&9juO{4x>V6(`!?Kqt6E&i1lCZgLcF>lCRIK$i1XrrZ7{c>0#0M86ExKPNFR?G$5=!@*nx)7y*{r07)LM#R8N+CNnl0fq+(s+PafNb74DF@&-!Fk+oQL_9p%oWOTsqTN6%q{Il+T34XsxV%6R-%-{((O;6r2?|d?z0(8)j*dCKWK~=IetgrYgoy0z>0mZFM|Dix1CWIj6VFPpc5WFD?%(nk}SD|&9W@~8m71BvN=3ywL?EMUBY+w9XDVHO8$~~H#0t5uAEfM)y(OOyWCLsUUHBp>_+O2dgVtNs_xMM(;Ns1w?w7(nHu%gc16v?&cLFNS#768rxO$}X_{8beMik-2U75}EX1~Fo&~)l9?n7hQS$ocK_4_b=n}-&VmWD_h&<wYkx4&c7I3YkgHm^7!n9Qmf~{TdGf{g_uuDh*o=}VVq|95}ndZ~Siq@~5-SnP7h-^T$k5>MPf&4*-43*#fbdO=doPn?C&3f8AiMtCE5T4uqoCE#Ec^!!c_g#><eXW9ehbjP?(cCFZPN#8X(=!<Zw(TMzM_P%0_X*+7-0%B&Z<O?dSw3f<vD)A0XutLoRc9-KG9X3p4I>q^lpEuQH#mMMy{^-Rn?i7wlO^^8&6g4RL{w;fF)?oynRevn=jl^9(-P$~<B17e=`pThH{*3LOMw@5fv)Cm!yJ)L?VGbE?9K3cRU33O<2fEn@*0g-<SCZS<Iwt9LojZzvV;_bZ^N#=5htL(W+2UE9f`-HhDUMkw#oG68gFn=hE!d=N)fI)Enl22E}Vc8l>-lo^y`iwP_s7RA$O3`1cf@3&zlRN*m%7lPj4w$t%EppNl#rs8Z!63O_qOPx;2b=ca)ltZy;mPQy*f2vp^F@QgP9wU9fs?h?k7w2bqgF>VCI-3<|Sr9s~TlCP3*Sy|klTR(j(NCzz$k@}yG$#AaDM_RMp;dW*MpGqcyeRNy(|&xm%|LX9qCu2z%xJ77;*7?iW4N^5eBkTgTs{Xe;sCk#|g<qcfTYZ51k@&Yv3X%g<bmBmcOUlktRb&9w-%AuV;PB3|>D8e;c;J571EaA`7)QVi~%;jvejaUX0fCrj-#&;`KFvogaN$d5_Hri>9(7q9}%wbkj5ZJ0U*IV9d@iI-<e**lYC1!OktDqd~o!|D=FzM85-d6<liFMEq>N7SB^$+u;d4t79k|mV706q^#&|<`1t5}4`m-krnS!X<~unBNUSBucBwzfeMsj3Js`{q21#F;G;>-mfFth)k2^8ljvT78^O>`{`~JtK0{szsCKNVo#EBjVbA6Wfj-Bcj9KY>8RBvWDQPA`pVcJyuM^-AkCn&M5z>E>6cOUh-T`Q}{*wcPX?+u>oFBkW5{xy}q}!<tug|x(S|4x~2Ib!}SxuhTC^-TFlU#mtOr5cBF+6|1cVWl-S4&J^XUg{rJ-vTxZj65)tE-uCkZBE9jT}Yp>E$nc8>6_lu&H|A?6NC!+EE#AG=rv3{yOLDoi$&X!#Fu$O0nHYplhL#ep$inFTMf@>Ios}BrzdWl`axk`Bn{IKVg@_EC9IpgOwDX76+>3w$gl-HAD6&sOS4*wdzH$Ww>3<ng+yqM}|5{zus1<RO!391ehDkF;akTUl_lXz3^VyUqtz&k^^pUe=#XpR9*pW<Uct4CeKFi0Wo)kQVsi0`sS0bUPyCaL5M86B<=m0pfvuo4W`?J%e!K*_2u%Ly^p6-#Ny)Ht<pLSpsJPLP>tJHeE7g5;>YGwcHtS6%6$jh~+2k8y{{k4b$ECyc)ntTF}JkWm2jLTBDI;ZL3PKE&TkX`kq%yIvien?V!@Z4>&?5J(vDU$5QFaX~@|TB)Ig*x+guJRhkykIwlysaTC3_OdwU=z4)OxCJH2^kHSZv@If&DxJh<aEWz!PXncQ;t~|SfC!%QH`$;8TbNV~aE~SD3_R0xj0E--OdEoe!`Z)%bMgC9(&OrA5RZMofM#ot07F8SXQ^6G&u&)5ra?O>$Dj9scL;|30W^*l8+Q<(H%ryz&=MWj2_PwHzP4#B{vR1h<Ur$L_ai;n^2xE>HHkC@F8Qok{5|}?St{X0T3KwbLBLcW%!n>Lq-VT`jin_hOTU5+`?;?=Sz#IHl_O1zp?SoakbDx4s+S!zvc!76MX7)t?hD-l+%uYL=_k+k&5Cj|X3G$#d)_PKg<UjdkeOd+_2bhO_tfEg*fUJN@#J~`iSso#G>;||(0QeSJY~T<vyOYv=m2oFm;O3IgSKq=U(jhg_1mkli^`skR%PIxkOKRalp`3$ZiD;`6-^lyTgp7g%zVUQPhJOnL~}`V9N<X8jbS<Gn316w=L3+wV3u>_OpMJd8fYMZ!x}E<@m63Cu#ilkV|6!}NYy(5SahjD)2P>L^yGsFzzq8V3N>e^JEw+!-vze)$GfJ>E~!v40LWI7yZDlKa4;52q+QADC%Lc@ALxn~et<d8w;kCP;WaOipP3bxt${kDA2Gm-a5mPa0>n0TR@7C2Lw=@1&Lj9#zYmT2^poJljvsqCNf}HEg+NDMw(&_LP%3=!F;n|HX7(P10q2VfMpDoVxR};zg;f*$KS!k|o?Z6sU|}~*2bRYmZkx-G%+e{DX(CJP;m-;^9(geXE7YWs_UOB3og#0~sG9*z%S*#7bR$2Ef_7>j*<U|Up*{#qNh9A;F$`1G%APpbSle*t<)CA#&v3a8PNuUaH3?i$E2dh&Yv;sD%i!!Bwp$4P1EaFhm8Z8ObSWfc5w6oIPtu8crD>(;FJfr{aiw_S5*_SVt5(*6D<~a3V9iVa%Weow1Q<)Ibj^*AveCtMZiDm64j5w+AuYp6PCW9w$qT&gMyO?wNSc;c$0z!1xp?~lB|MrXMU;S376+5yGJW!JPZAzwwEyVmiM&qKu)K?}q(~jJ;yAzLY)?BfyGA}{DmY}_A%{?}OHXdOL(EB&-=y8lU;~6%e2j<6OYyhh(MeaObY!x1SE`|s{nVpS@$$KRoN;w$i#~&_`e~tSeOqY=XL3443Uoqg*CEE$yGymrd<O05X}S<jwqdTrnJ0uFfUjaY`)JT|z3q;FE6A$;v3Jyu<qnH#Ds!Rtb_O_S4CAQtbQ&8J53tx`1-a%f0z56U`sb3}EZm~yC(e-+c-PcqTQrD~l57Kr$JUunM!Ibx=2KeM6CD}KW|Z}F-JP0RKD)*)d{R8&Y2Z3)7(E5{7y`2@+l#yiffcU+w>tKJKpH=_4kKtnG^Hhag_NO_MCA~B>WGlM{qZg`1DY`HH{XQa8wcEh69~%%YDCUv^LSNMb3PddZ`6CjEQ9Z!`?fLnuz31zPwK)2KeN^Ba!M0oPcz+RfmstIR&`NiBG=u_#F`~^G(SpyWJAyxMOEXUlLm&`;fhWP!x;G+8)RzPON-Vo?I&+^m?{!ISJ`wgftcgADVR~pv1SKQe#2bKtj|=?#@Cbgw#}iy61lF>et2kJ=uF6r{rLynK`d_+BVy}H;JX432#Ld1T95)vo-$u>h&lD23JvDU9Ygw{<3VFBd#r0icj#y-$K9EbgG?vi6dUeVqv&|f&2w(2fGP;PY<+=WGvqYNVnu7mInI#ZtiN;GT>hNF$IK(f#*bq4u-QYXyz~c(n%p0<Ny~1XWTY^#D&-N6HCOJ1C;G!$$(o<5>1z94;H_#3P7tT5)?MX$Cg*RaxBe0v<lWY6zf}*8-fLHsJjflc=D#1LyfE{QSXvNa*m`jnYeCmwC=@x$<l0Dgz*nP2yc^d8FOEK*M%F`lP)hQ>DXhJ?fKhb%hqXSg93%icg501faFOi<JzZ`=IOZClAU8Lk>lcLXznCX6et4C0@CIJSdsn{FvF?|a$vxmCq3To?fVz@^@JF{KvpEWfoqS6;mW_$<%{S(0P)aAHWR42Zot;+(%)blKbc<o3DUW@oXAXQ5)aLCoGZgj(2Y!!c=nm|nsg$Zb?IfQ1{2~MbJL9t>FEC|^|NPyuA+8gzjne~A2KG9bT0}#|9#N{>1bQvNmle)V>)UQZT%mTmF_EW&v3J(%Wsh!c{M<6m>Rv~S9H)90AA@0OAn?i8&_GNWJC6V|6qQ#?7UletD7m9$CH=v)jyEWO`iFx$r^+v#nY!9=i|Jw!|DFWeOA>)VFi0Vg6ib!?@?JS0%OXS-g||~%)bcy0+EjhW@*wz#(H8yOi*hC1^*vgJOj`HT;XMcXjBAH!dRV(4CtQ0uAsdu#I|BrWjxNl4-U>X5yF(f(SuF7G=k8@)Mc|M}@Q&4xkK!ZKT9xbB75*{Ny44_(8h1NKA2fOLL&Sni9@q#>2hvgE)ZhwFm`+4cpCfmmjo>^xMr#DAYq2Il=z540mk?s;Y6f!%5Zhl6U|NNj3pM1mSSN69T0%j(1o=`pqP}T)0K-;5CWAFc%V7EG-GbF2D-qRtvrJy92VJ{OdHOVV*jK5jht<X?LSW{6x}WcEoQrt{&GRLXl;M^!c;9I)Mu6kFuq!A&6vcTg?$LxutWFcNe7u@&h8w1-ft6=ISTbxK3N%1jV4~WF`vo5FBhLZRK+rj|tDXqEW8*nw|3*lsDl5rtxg=zP$e<A%*s?(ow-*TiW{^<vnq(90@#E%DKJ6E4?dB<$ke~*vI6QMT0G*ICLAb{}x8a;p7W?ulr!<|G>?&Pv^6);|{q*H0ErV2H@=O-;hI(kP3Ee?5BtPRZ49wVt2e4GwznPgoV8C#&G33brFgOtK-LBy^NUG<iB`dsCg~qt(_UWb+4VYKbFMS$Mnt0tlGuRjRivu9Rhe-}NwM(WUo<znAxS8BPW^BS;|Cur}nKoGd!3#d1`0PlUVGB6}cL({M%$oE-!eb}Q9~71`it?fb4)*r}Z^5MwaS^GG4f8x2W{k*_(Jk5Vt1-1@lY*WH-#f78%CA4<W7}=Q0;MsfttoE{xK1s(H#SCp8$CYS;tl1fp?H-_NC)*`DiO4=um$Qgr0qGY+SrMW_dUEW7{aF&H_u`(>FEO~V%8HnVUx5Ql(A{fC?$v^<!NO)lIig6nEm)V>L(=pzi1N9(0vTfhKm6%&XiMQK^l$&nEas?i&vr3HV-Uu@|)RNm$?W>uz3q<XDi}{{rHgjeKY;c*#KCiV*{H28WMw+H}Be9&Nr=3JI!%?i^sI|)d@2ET(8tF%eiWWrC~^^)XKq$uuphA3!VWQR5T6<y!Y2D#l?`z37ajny<WPPHKtn0dQr}Ff6S2%$)Iz4>?L<aWTZf`i0KZ^mbOI0J*IRDY(TSQzNS@LDV>062$kE3cCMIaWNe9^+IqB~8g8l27#m4JRYwNu_}<0dVHfc>r&A6Wg(rr{fKyzZQTX7z#hWvx8q^G%X5^dO-nyq!1<`XdidI=NuB4<=J#`Wuv=?fY4e9&z+h+TBIHfqydTs<L@GT}7iCY(MB~;FIzivcG*4cs&Fy4Vrx+_-s*b1%VNSL&**3_2CVVhlUphxu+7P>1ItXz|O@`Z?!xweGE5J?5nz2UTj4<AQg<G>G~tMIqZwVQ5ut5#JLr{y@rrFy5R2?u*uSvaM8v_9FE59>9aK<(;{=R*iPH-|*;8uMNPyBZ*iO-Qs$d~UA~+^6~rpW|%K;+$qfCU#|h?AttDGq&V+V*3z+pf10MhFfdVVqc4O>&l)~>O_TDfG940HUuG`-hg_jTM<<lqd{$kDS2`bc;oVi*VJgG7bn!)%JWXQWVoCq1)6-*%wHbMtj;rMMr9^BB2CTM;_DKghJ}Y(X1y-hc$5Sk)FbawemAsoUOY{T#YKfk4YS>~^*jV{09K;qE8Xb6+-UsT18}5?I4TybJ+<LxrZ;~_a63~iX*70h&abw+nlW!^XCTd({5AonHl@3^Fv}mXONn~_=^Cukvog<1x#kg#41o}dwZ#F4+7yY`>yiv`m1?HvjB8*N=ht-tvYtUCwkmXQn7|lU%PTR|4pGpkGynbdyM=rB7Fby=DCkQxI0WD_-r<wL#gtAL7BN`41$`3|+$+wDor=A$cOG2|kIk@2u+(zdKc~i7!X~<`-9SoF))h3zXf3-hg-i{0mu2Nrzl(2+4_mbx=dhHow9kkj0q9T-%X!R6RzyaC18sy}Qn^K?l%<JxRNpS3zz=%`E%Gav__U8v2EVwzqEt>AAJWDUsBlgK#7r=G>mJHpHt8wU45WoO5MSW}`s5X=QwPNSi0dL(oln9%t(3mE4DoU@u!TrKmySGA8tH)TV#_~k-yPJ)2%-m4wLa1kZ0B>7FpRt17wdtL_qh)ERmll_@n(5yIl0r&PE*FJX;iv|7`vOUu_d^<sIO?EprDUYb^seWv0}+SfuGiNE0F8ruk?Dui$6-P^(0p{xF1n`+o9vDtguA0M4kwUkw2=q+nWen8#M06I_uT9lkb&lBW27u=%C&%1?|<4Dg~YH$6Pc4XY*l}HFr#WZWXDjgJP@N#bkRPvi2gUeHdv5DWE8V5`o4>IWKo?YDbPw0M_&?@74j_)!llACp+~dq6CqJJ>^7>z0Nt=w72r|qTy`4GIbG`&V%0XIQDm$SF**F;Gy0yhbX5dJbK($!$?P8H1TSXC4L~>%i5ersOGz(Y_iibR(f(BtGgj;%#QK%=xrxFgdq8Fa~j?*t^>GSAM?gf+G;nKvJ7ClF9@cyv4~Q)fp$bddUE<5F#+GnqqQ{ESl`~g$=$p>(vEzS2$qG%<1vki|G#Sg&i(|j61%e3q1C1PMR6@bFe_~hiXqb5YDfsdfQcbYsr|1{xEtIaUb|R_rt@@WPXBtWAm4VJ3qL3LS$k9}r!vvDay%dVHQE3T^laJ&D0dL(t)5NVO6mG=5%ux_FwOaF)%iZiO%I}uI_If#bY{Cg*va6wR~}oiv4i{^+Blr+0jZ9RlwyYd>o->4XuqHB%ExduG1H==^h$(siW+*lH3~IwAh|e<fm74rHTq@_nKNDOaHP;-cLD`ka`Gb#OwT0aN^#$9Bod*`CV&U=p+%?0g9CcbR^I7hkg3KPqW{KG@G#7f&E^1|OTH5twGI9zZ-QLc(zx6MR=6Os*Q{*yeRcE-yAN8YfJjcnKJGlWnZ|m1K}?eTs*|Q*;`Mr&`4skLsnv`Bkwl{m&KHenEYLFn=oVo`vAoMnl1BUP+Cb(ljF}de4oI+iN=Wg14S*$n#((?ZSDA&)%TnmW%NCRQ4;3slyTr$bwsdDGb5`JVhwm{Yxfrq<lb0pk^A=|qH1RnD=RdziK98BS%*44=Rf_K2StvD9K+~Fuv+H{rW(<nC^wyk<#o*B3FXe2M#^s-UA`x}_V9yqz_<GMq23v?GbGR1Wg*;=tEd}T9w~CfsXIW#XqJFdrNtDgIBUShsc4Zt9lwq~(A>R)UZsl0OPl_H4GUV~`AmlM-N9shNB5HRGMb1)#b>gQZnUy%-#sHY#(dPFaAx9jvM$xRu_i2$G6AG#e)j?=f^?mvBNGnI<;0v8E|3$kMEt`O~Qv~M?AR@EUl|bMNDz6<-fmEuZXbndMB)H~z>MRp6rZCi^n?V$qYn1mExzB0AbWhU5A;(4G2kG%=u2~UGrvI8QYAJtxyJ_Hy+ICTsaEL0)kCWlC7>7FkBt+H8p&9LC_d30jB}unuD0p%Yi_=$dIxVoP2yswFmnBkManWTx&2bl9;7}0-?bAt@HAEin)ot8Ehr4yA^+fvc*2tVZQGSJ@k6=s(P*CITWY@ksCKIJu?WdBkIY^{L{R4@QP|T9{%-hQU$GVJg26iZtfV%q(HbAms@9EAWSEH{UXuRw(X$@m{c`kys!6I3nQ~)T6{F1QYfsSrx4FZ4ie%4M>$*1TQihnadMPBbi5wZeFHI?UP{<I1$Su@r%)ewIDwG*HUpa_azNqET3p1(SFUig=Rs~OGbc8N~`0$0@2GmOFil|)47KkWJU8GXUQiW!wj?X>Q+Xj!+x^+ZgHoYKJPSWD?k^7Ww;r2#T<EKA(`*fm1Y{$@{N2g-TK(FlY*EFWjshb?ltZ_0<pLB1roj^D!zY&ec8^S;G9c*oFD&>Zm`XF0$c{ySELI#0b2p#k=v6doyiYSdc2DiY^o9@QyaoGaA)G>UkYN_Qu<j-~kE@F^H)%{eHt4nm`Xm%<LuWaidd61T^S3sl(?O&*6tL7Mx>uCp<Tf+3ZwPwDuotje(J@~Vevn?}VRD5j_#!#}@;soA@~ss#pD{Xl1ri_8zzuT)NO3vyMej0x4rF<1?;TaAkdqB1JWZ*tcFqGNxoz}x0zn|~Nom_?H2x?f7&I8)TR`0tYFVW@w8bh~h{G7o6f1DjCiEAN+3f0BWCbz<%Yf<}03kQ;{P7y`4rO1XN3whXa*qwQXsR1Mt`0XxC-_K+fi$HrHxAHr*{F`aaR)3)QWx~;Cs$Hz`prfn4I@a+CaFP|co6h~pAsx7lLp{;hZHA4NU#*c}0?ywfaEqbX9mx!&}&Dd!>dl}2D*UfDvKhbmYq7Fde_*QiigmR#^+KXvv?=N;PETihh^(<!$>|x7$?qqm6^+GkW2j)s<Z!%EKGGG+U=3rf5t-{u{^U>8&WXe2QQG5vAO28cQPl=i1762G5>J0Dv@zX0_O3L@RSAllZgMu>dZ~N|`2?v2<{{`3-a2eV{aCkyx1Hl$O#k_sLbzMM5H0D_U1K6DHBTCeTJ#z}NinL?marlZ?*t7~3a=I%vSQ$t`udqP&bhW}ED-q@)sKM`#Lm>tAa4^CC$eLn8d}KSioa?2~TU4@N<6F;+vu9>QnUrmrp?OVJD?7-JT*Ea#6&%L$KTSSo?i-IgDwPb0Fg9trr<9C0;dw^N#!zSJ&!Z5;;lMx_`{X|78V9kHPn;(X9yXI@)<DE06X0JDqa(91CFLJ|k;lMKs&)kG9{CGHm>tefg0Bp15E@+JH)B$5U`%dN!`}n$i+s~%#TVF)z0Fl9$FX~Gk(G-(4$B1=Mnny=jcn0trmI<8_!4-`Fgh0*RE7%bW?ON%1kwssJ#XMDk&?Yh{HZEexQZ6vZ45?2iT=zMY9Vux_n<Z)P~qV&&@dCsw{%vo*TZ0dt{|1Cx-}Q`&cyt-W4M|)*BsywM@;3)<m|Yc#yVkKE>dxgex1EMfTqB2A2D>Pv&uMFpmLqJLsGAq#B7bj{Qzvxw2B^I&uvB^7qRhF9E;F~;Q5+YFpY<tA*CfTu@86mllBgNk+ubwSfFilAgBEYL2L{wkF0(Jy3>N?Rsz66D0AGqAvJ_gVJ+&!W17Ehnx<sN<r>~DgNh`Jxg5J~&Q9Qsk(xSPhq{GOs*kPv<`=4=v%%uQ(c(sUgr4RLS{+CZYbxcQTa!~(NFIq{P1ul1=<1A8ANyuZA<Wp*&J52M!<sA9GEzIqUb$5Q_J2du2&*M|Cz~tziQRmE@^^v3H;g1CZJ{*sco=k_Qp837_7-B^JIG*!$v3p_->IiOyC53@s^4&Z(>t#J0AN~7=}LH+po0pj%uzYCWbRT^L82aX%<dPO;~_egfUM$7ENO*UoZ~X9d}#yZDE5vi`D<1qLttFzfwY^_*}${gkbaT+Wl`K<xWS!l8mEz}Jaa13bhm?QE2s7mwFS*a#>rGbW?xiZ5O^4C1%?*AV~nKyMSmGIthGK509KA-O!y$}gD{Lb1SM0SC1}fpC^U34$5Ub+0T#07ypQZQ+SdB$(0A)*K!pza`FbkhSy>|7;e0fv{$d=iHp2k^M~gX@hDTPbAKyDww(#3ZH49%QA~>+-Gfu}V4r>GmfOYHvReLs^c{b#yC*Vbv)%kzXw(<9gk%9y-v(5VtRMnQ@KE)+tZPP{PbN}&Zd_u$l=kLt^XfiJD^mUGLN$Tpp{5;(T7L%<(Gq0ZCB1yIS);O|<;d6w9*^%kywzh?5Huu^MkJ)Vr(_o3Cpqw5R?s-*zB-c}U=+(K*uKPteW)IIxb1;j)o3>?guZ6mn`4cc8x4kJ`V0AQ_wtK8*+ElD=Vh~8k%aO#1z={9PnIcnC48?-zKdnu;j>hvg8M_87?;D}jg@UWr779MO^$KvYEp94~7XxWby-vP|l6X1COaT;dfxq*GFHnp${>O&tAc&MLyTzctYfQ9_Xr0-9eH%8R3owfAAueXj`0#j46qxH0oNcP4&$`G-hEnN-6@)*#$>kJGPML&HNq?;lrye|L23nhB08kG2zy@?mAC*gmCrADCSly$_#T^PxU<;_cgO!$(RH{371pRS_pcM15d_KekH7IA-540Mtcz6uoWeaxyjJMelweY5Iw^^e0CyES^OB1{j_47PuWJWIE)1NC9j|48KiM^zH3s-5#?)=r`K4+w|e|=V>+0wdwk&L=X^wYp4-I{(wo5Hvd$=8zhJcRnqu|w;9)!}YqQ_Cqr=>Yrbfr{G}YodD>H7~#_LMBz}k;*<{a2+Ttw~9oNMg>QUo^Kx~3mpqMw59A8Q8UGB)?o~=)-sH8jjD=ndVDL2A*ARAFmK7Cu}G4G>emg)^tTTAWy8SKw5Kg>VEsJ+0)OP}vyrX#Tc_4mfrjSJp<B{&yv!wIOu3P;5C0her5R12P;WSAQ={8e5_8lI5_m<wfl`vAQ~(>ap8~4y_b-Dr^n9{0>U{$KqjVYCS4EalX2W|f!lZ!qY#H^L4e#HW1=_jTGB1G%0leTN9L!(ULjS3T1Kh7)rrzp&^XdBxmsTgUAmUcqg(q);ytlt<I;*HpZdnhqB(%5{dCfX(AP0J!cC`l661>Fe>c%~in~*DgV8DikhfAsVx0)cJYOLnOE4Ewmyg^=rSN(9nQxY%SHt^sVw}DsG=Wbb3OX>wBtu9QCl%gOc&Ix0q_`B_OoVo446gMPXFk0(!5ZXPkIC8LJGh^M}61n9CUqBxs{-Dyf3Kjyv102leYQ#MqqF5Hh1EAk1SP^U;ffSvLPp|+Ved2I{Mu7%0ia*dC3@1u_es53LCkSRFDV3xL?;yVW9trRtE2=Q0!22H{-IsHhaEega*(@&Q-q<r#k~$V*cNHi8rw{^44e?i2T)W?lL?k>*_Hs=76YdO-;)?Yv)VA~@sp8DdNk>GjafQdS6HP1^QtYFyJF$DVx4VS~Og-H>AYqRm7-f_qKs7czMN}iziEeNPZgk0>i)%<$UAA+&RemLeGIOQ2xBpM)Fm#k+7)+nd+#LfKM&gCg)1o`7h@mD>Nv_(=8kgU2dD>dzd=V$_0wiA8f}78(SqNOVDGL+8N~9??`^vmS-UcW+YmsxQgXlpZ0Evj}=K>(wM#6d0x;=n&HWN_8Ie_4uOt7=Xj9<)HW}ubWil3sqZT*8Llh>N~0KjNf)3*hFKHv?5B_Ieat#`0_ZZZ-wN*Bj*z#kde+6*mdvYPdEpg)LOAj<L?^Fnq5*<YR^8j0gGKjW6KqSku+in$nOO%Ho6P+DxbIUa$?=Ou?zXmAvPo2R3?_B_3iZuw^DhLb|!VHOZDK|<kmL2gt|8qcO&6&1@}0Eg8bcxzwQ(jj{B$?{M<(Mf_>hK^sQU*8ezfk{y{kT=Jc5_Y8f8yr!a3ZR0Cchj6E$Wud(rqk3Dh&lECw?Bk>)3I^+Y?ce#y~b<@$;Scz*?gdA#rg3BCqH5NB(g|pLl}_&#BbSAi<JB<$fBmxsu4L-ph2bS&Mksu2`x=HVaqwd@oPfBuqHj*5hQv!I=jvuU8S5b`?Lt{+Ov_fV9^`@LTs}ZKFIqIB7o*mInZb6M0B9Mq<qVydbG>J07`X81w#!+coVjm3UGVUQ1tOLKxbIK`P-?~0R@OjlGjXA!F-^<by+<8qhb$JW!`~NGpu_!&<Y`ELNN`GHg>5~%SGP;4E(+u7*NAP!;d2{(nw5WIHYrWEK$ZUL+k-&PCF7slsHj4Kom${6#f4~DH18VoKW@ag|v2xZxm1yBb1=A3ii1mF=;qeu@~Vm1!JtKC_#@E<UR=uRCo4)9&v_{u}Gk~V0!6f?jn5tLM+}Gr;Wb1!kfd`1RP}pG)keP5TU{+PKkdU0VCxP1@Jw1o4MtA;~oXiLPBN<2o*F0%<29`FXSQ7?vhjW;Z|8lb=O2x(pay~`ao!c2^)Unj?K$fFNO!sqN*#5hf%8>OJcDP!PQb>MoM5^w1$@WE1$=JA2>X^eG(mE6RkB`$wIOQ5Bx$NB=2C!5sj@3s4dpJP_>XN5{mAgfLrALpj2?B5ucMR4wyTEc4y3YYp06LTGPJP8EC2ucGM6oO)RD)Y(zAz5ZMj^A;$^N<2(gNJAVw<o?$%O2r?zWT&!X~x+tv>;VgJ$BL$}4Ei^4WKNZ2#s>&1NRkclMylxJAU!@YQ8pkt%f?m$V><<L1dVaCL0)JE`7Zp%n1=mI?GjNuxtOlq~VR6T@Yq>{onN&rCK!rTvkY;(n<pqd~@J~8WBV#op0#7joXEU?q>jCcF#~sieElfkiKUoUvqn2npJ`m(LqJS^6X~<wqf|I$1tjkK=&y=vmd|NuaM)Fg<rb-j7cqe5I%TOY+;B<2?#ki#0NeSPNKr@erQ5<K)+Q9hyV*Gbnix&__9oPq|J*gxUmXWP=wuh|C=W`chcBte?93H9WrHlNI01$dODg%K6pQxaqxD3U$ycQi_<UB7-Wu)pn#I6pEEqw4{H9DumvyuaQAlLaQ?k8c#(xK!uyQUP&a54v7cEg37g<ZU|3l8PI|1bfKD*a*|4xiNzM2oo%<9|Lff?gX39qnwicN;kpdt{}ontW9?SC#WH<00i<ny2(RAnFxESfjQUIEj{WaGxR2BE35^UAvS+RuI1HL?cC_e6GNFTz_^vAU$;Fz`W>Zd+`N42sE;v5>kcRIq%#$-3@B9c7F6ys_yjU2cIMr`A$ix)K?Ii%J~BFGotNvKIK?wLnINc16{@55xBtnB*4g4%q(3T#QM+3_B+_P`g<!X0#_4lpbwI4mT+X;xtxQlTqjXU(r-|N+B#f@{n_Pok4YIh4Py9IA-R~15(jtZ<m=tb(gF#e$llupEeoa*6O#6E+h{9V0XRQ{XoAbB3_(CkzK8LRhpVDl0Co3BPhnK$MruoWz`?WKAjc2Z4+#NfbDGyHjNoEQV3k`nBlh$Y)McrN*ikACZB0*QhnF7?i;{n0?(>fuA2f2!`6}RG*Y@A*Ck0%_#T+Uvw>!btySL<=@6xe#<4WTdl|+W<0C?V{DKRdgg{@hZ^VuIxfD%7=PXymA45a@7mkwJvUQOu*W;VH;Aspwy83p$EB@+yx{!rZQAZv^+<1T5Fs(NA0EA^(?n$-CL&W&#i{PZtmP`!zocUW@%0Hwols1`!1;`bvI2VHJrPS+whb7nbmj{d!i3TVY>1NPsb@9l?HL^-cILZLZI47lJCaFv`DwqSE@7QWq#1hnoK9`;7-##Y?uKl$;I_k967#yuWtD=(l27{Li-&C))3+dK-3R{$AX<Z`=sIL2SeJCz^Ep{PFN0alaV0uqw>i{`~-H!9<-=f*U?>;`~J2!&Ijds^N?iK=_nBiAKntDVHhp(KiqYs-Xf!2n2PQX~G8lLkO%HHnw#W5Y^6ABp6ELIbw)ThvI<u0_c0`yc0o@Ivb#PYFCZ5gLlve!)MfWv9%xS7(j)pP%?Z^_6Q7gZ4#drnunF{ma%;UqU0<C%A0@XkAuakbheyVeY_t!H_g!9(wMAlQVals~7oquGbS#CXO6Z)PP0y;k;p|xPE=C8a+492wVI%#pVtZ8&eL|63-`>u0G)_5OCYM(PCqA+7;cJ(gL`AGJLdW^ldpPcK^o-1PgqOxO-a6XRBPrz~e5fzakRyfBqr}AyUKSz|9*CPp#q@-USMsOc)ML)J57>h_L1*fi@05D*VZNTHI?|z&LV+Mm7el2^%BNkpSgHm1VYvY)Mo#a%lIe_KKh&vVoRVN6TI3d5tR+Xg!z0JgL0*V)%>78O?6+_6zaM>xQ0%xl+}iWTDe-9SEM>>@{C6SO=88DM}!VHc1P@ERUG0dtFF%bKt;<)FpO1`sr+L>O60gJzl_?;aD-ScQ6uDkd4KwU`W2<#~^G>?+<i$x4i#{2?gKGY;`!A#?Qt=EOC3$4-}zvkGwKAS~qnn=YxkwV^tA;A7Ezf9>D%r3l`>M`o#ND`?cpI4ohk*#j=P_-SWa(F@#Tv$nkuHW_+PE2d8pPYA|s9jTY&B1mKJf1joLyB`{*K?^XP7pczs+zVr^X$DroBv&?%i0>CKo4%o90x|Akz7b*}mzw(-i#0RG3?W^yv(zcI649&0LB7|8fWOd!hhRN()cqfqxM`NXOuF1jgMV0qpJv3oi?ZPV^MIAvGnt{!_%5q3Bv>k$Fc^Abzo}nCos}EJ6tHA~wCWGd8seU$HBXzz)u<ItE&57tnnMHg~G_MS45c8AyqGt^NS^MhL`hoi6@2kkgju>j(39sraYED7blq8Sat~IxuZ!)>A0<Vt}1t%Y9WGILAYtsotr0f3~V+DK*eL5_-Th`{&`A_LmtK2uRNzM{TX8mdh35|^MVf!+Qy2_NbxGCL5S~}p-lToFQEpc?dx=vSc-#EU-)HW|tB{$=TI=&a5;qOKiR<o*_961`YMm-yt`qWYBhovA76bZkJ!5UzzklVvVR<8bheql8=Hyfoatf#+0BPlL%pqW)e)x}WhI?iSgGEcBEe;qCnw1Pzr7g#kBoD(aWjC)-O`&I~Pv8|?Fvl-Ei<4F#+qhP{kl#9H5-{sZ^uJ7HT;Crwfr6=C48G`~-%1^_#&ToqPp4d`7B=d1hNVi03%qW2S*HU&Qhi5a@2uAN#A%53cod$*pf8wIXmXp3P)X|4japaQ0(lGQ^2*|mh62-RIhmX7E)Q@AH;6-FGXd`!s0czVg9v%QEuje-%##!;X5@96XyUf?I#OG=`II5gz^8if@{-i%yI#CIdu<C8#Cn;x)E7;9S;kpu#@1T?YNWH?Mbf*>mBonmeKlMV}T%*hklVS?fn68}_nl|#PlWt;tijK8fV&Nn<qJ0u-*CWouu#)Mg@cp}aqaIu<^D@UHJ#uY;4Q@9_c;l`uSBOqER;ve{k-tIsb;*=MP(pQ4R44@{OgCx5Q58U~pUi)BE53{iDiP3%C^O~|GQ+HcXx}#SF9pL^t1lJ&?=)#(#_Khnl~8$eVBlV}s`VWM)Y_{6dBU9mBWJKdQes`om39$zX*bRK;fb*xDjZ17WR26dX4&~4a{HEvYLF@$Ow-zYg^G(Jl&|D%QOd*7Qczk0ZhkRiqj7@Jf!Tn%M6D^cvq5hI8jIW8+5(X3I+Qpzi9qx^Iwx&Yoy7cc(uK`i+m3Lx#iL6h1H%=+m#M%#e1CPk;lMPE3XPNaR(R(LvOc8H>Yf8YlWCjCLsc8K(;mk{NExQ5JBme^;6B&GAYZ*!Fn$ew;zaz}6Vl`=LTgfq0<Ug>Y0MsYuCDPxLTQDa8*gd-M;Zd?H^s$&X}g!~)bbPo_C?TG2EPh7$#%n3z5GF_jG&WPxp)ygm~-Oji2>osfU>ywuHlKnD9Zm&urr(tT}79I1sw)_4XXs_3u{B{m>3iLZ4-QH>qg=8)?9Op?U<~&k|r-nL1ek%==}o)z`-!mf!JcpXk4r;ay(L=seBT!nrf2;bec~PJYr<*C-gwnl9)_S<KSC^(`M&rtmCxO#z%<G;H*;US8#=K>CUvNkNp%WIu;wxg!YiR;@xRX#V?-ZLM0MQNM*{pJe(~|5zLV-2Am|i|NJ8ayk`-#2N6b{sKCJ*@*bpDObk4&c)4Cer8lRxG88YTkQ^1^mk_ysh4I$z=|=@ewPYhz5~k+Hg^a-FFxMz&c%XR+hlNKv(H#%dAG~{5SCSoU+J*#=JC1iH6W{3N|I`u`Ay+=x4pL-efy|^nXNKcGw>#jIj!a)-P#NqN%ZzY>b6oDEI(N~lLpTnai8?L>aPyvb8fQ4>J-sQNR0Ol#uCq?*cAN4IefHqr9Cw@QWkufv6XYMaNospurpm-5WO<n8n6b03Fiy#9okzpgfAuZt^DmsZuAqm?a^r6p1<3bSrYegCI%?#PM66YUF8M4pbD6RtGXAI6j60nMj+_Y0(<ggoq3B#3qn2^(jhQiuoH>~Imo-i!SE(#PH0Oo8zLyrdCCdL+m-dL8*I%9HxPL)WyOl4XRhDf4pExhg0hdoU;?y&O&w5O%ojZNHU2vfKjMYmOroCsiYC(GiGN_e%0pbn>jRPHN9R`TAVphT_7)BwK;_6JMM))R0Mmh|}@?YDvG|?t&ToJ8N#gX~eW;_&-5aG*mB+gb?ocJk3^f$I!PRPC_GG-`m3ERF#lXFyMDe^PEhPda`{~}>zTfe#F^R(c8$ZFH_=&pcF<FP*thELle<~nY>sc{Eajun2!?R<8(C6-t56yUz)a*Cr;4;qy#trbo)rr+%ZaKQypJBd1O@O-aFw&PB-fN{b8UlZvQswIxess_O0P7tdFOZT!w5;-IYlZ9Kemf^JulGo&OQ*$Ey{p*)wI7NA+R<XqITM8j+rSI2PMTjYvHBoQ0xg=J0PBBKy7Qv@Zb7$NkTTUw`_a6n-)~_>z_tQ_?uRV~H_@n5mfB|1C3h4AWwCNDyJ{j>fnfW#qw9&0JohB_Uj&MK|qE1!sXqgFrp~sUff&Dp5Kb1Xb^l_e8HI%w|a&BD+3i%tzqVYA-H2;ZEB6DMTffL%wVordfM(?`SaTVS?-(6bd2n24d*2`W8qoVXFJ8yYD|LnIv%7IJo)!u>AJ!Tw!hhhrJ6|8Tr=;gDUatd-&h(ROI(tCl|D!&58#w2kg;14knlik6<BdYQhvhyS3`YL0ssJz|yJw;KGcY^eMU5T%ay15kB@l{s;*+$2<Y+`I5^Nz5HB?w0qJJicrXf!nz{uMv;4rUmK38S;WOBprEl{D1^6cO}Dc%Krv1+MdBk{U1MGRN!kj=Wk_%6ubHh$;Rr?~DJyJs}qv4|mn}A14@t4ktpfR%9CI<Vd9V?rEn0Cy<i-_DjEz3G>x!GfAg6954!}k{L+2WmMSRF9BH$3VsD9-0tT1nke)_!N=Wv*R7&U6d-WHJI}xIWT4l2o9MVOR(F{mQ@;~|Or5QjcTpuD^gQi`;K1%osGC8V-UQv+GE5bZmA+~c#ONeFk11M^LUhaI`*M!49`|b&$c^&JS`JzhC`Z>>wN~-0>Q+xOJ~S97qVoAvO~|0WAXuc6F^WGBPX%<x;>B6Ic=2)31i#=M8NZ;eYy5F`wTAjP!$<X^V~F`DafDOqkN%LmO2Y(`08i_!V$gF_6aH45@$~Z1mrqj$+eLPwJsdn_?iOOXv9LniF6Ml(tI366{vhW;YS(du<5G0cKyry3^mc|pxc!vZasjn5gOksJu3Nw~s<eVA!-&jV%(D1`SgdR};*-CVZ!Rbh6LS7Hn&*c}-dOq&=HK~b+F}$qSPUYQpHEf9+A{@Z9R5zC3RCO|P(;OtDAphG(0Ux|<rkL5v=ehp&s``6s`MN2jp<V{O1Ey#y@rlcM!53}kKuZ~>(u!=O9(Rim4$e1Jmw8}_@iq8y@TF$t~SUQ=ReLDDSILsmy?p0Gn{cwIj@m-6jS=;Jmr{f2jD)I0W!-l+x7JOji9HmTF+zSKat4E=Rr^ly^YBTaBIJt5+O_(ElaMnG=#KhuJ@L{`6z3FFf&xdH=fUVX)wq>?zjsbs=s=A59n>jVQs$GzZUi$`){`8mUN)#Wabt}yLrt(gWuHfLC@pHV9eH(#8Qu>T$ViuUuJU3zE;1nekm;;xOY(O7?^9Km10O_$;ku*X_lxd+DVpUflD-n(W+BQr7M80@dj?f5P)3U&FbxnV;`1-=}2{Y$$gFL8f=R^L1nt#A*8I;3%$Z2BN^UG!JMpuYrLMH>US6X4HRJ3jywJNS}l}l9=KYa_wGWz0fv5Z3rn(5S{bnc!l!ntdKFw;wPY6RMssW>X<S+iDyyTsu8jCinWYw}qw?2((I%GY8sQfrZYj_O6!4cSzo|B#7VP-6|MGJ+pCq&^L@9V{%ZW@4K!^sYmwKqD(u~%IzaQ&}wtx9y=~M!V02)*)OElm1QTdZTH#f%%dU-m^7uXr?_>Lyk8x=&K=c0y1OStA?^D&sZ8ZaFb@%^h}`gqEABZ}IErs)sd0K<@*_$G?@Q=B|lOQSi28R&##dT#wPNytiQQ<wxOCK^vaNPdnl`ge?L|3~Or$K*QsDT!Zku_{)N;fByX?>PrK>syzlW+5JXW?tG6^s;{#wAl?BuEie84m8M(DGN0^mT+wqErWbTB+!jhs>7I#9o(p$>@>R|-Dj5)HGum%UrQ$V>nJ=`3m~d{lLFzu6Y8tw%Do9N0$cZ6nnw@5CbEo}sjimQ@Uz=yHM%G6dmF9yp$9p|F&F{5A(q&~g;FxJ{h>ojLGDPPKbxMuSrLEgTV`Ly2|@fQpd-2e_sYa8FEMkv1uPjixV0kTPV$H%3Y(@-?Bnk@YJ?!PhuwjRrl!&{B$6hq)}!oM%mFwCcaGh}gT%5@L4dkC65cC%*6hb#MSeHITjl1#;N1NjJpQz<OqC3k^WQjz!~_9FyPQ-_fFNQH21nL5e!<IE(vv`;#qoo+eV6D?nYdqJeXwQ>I@17zged?Ig|mf4j&-OQu)XgEW@H?SAK<Olxs$B%2&{uF(`$v*FT!(`6c2d6S~9L6^&01k!++~0Sw@lsAm^!pW>rvgv8ZOBT*8PDN6WTdViUC7-lWk?6T+ug?JPA<ds)zm>469R&MLIrCy%7E2+}3;&6Wt1@j^%mlJ4lKf}O6igdp(nEF+s0OK}-VYwkssC;c~CkA|}k^0~IVsp`kTxkAuek|e@7^r`eMIbrr#>ji6cn-n>;^{?zVQ%M@5jY=Dy<KVwaDB4uQU>rn-U^2}n9NoX8=!WmO$2<H?uppa)9mIjfLX>wx#JP3q3__d<fXnh<fq>-2g8A;#@S5)p=8Ila$Y5jw_+H87=O?g|8z1-JVkak>AGwyCN4;$|A`F7LX$nQd2k>+$u-2q4ZuNHuxWP1ch8Z!-)O@p?bO0zf*ZxsEuWU_y@^UV4ug5SMC-Fc|Ze)9H<;Xh6awot4uK5}cJcr<<V$nq=2fiLzRSzqdAy!{Yt2!YokD}~Njll;xv$uNPBy(`uz4EWA7W3++Nslc(xxq?M##puPsle0LETUqLlr1x8cIi^&$On1<>Ja()_CDVu(fvz*)Z<8OdgcU9qlfbgFH?^~eNd=+a>rVwr^3Fip9v+je=*|`pXY{gz$LAz^WU4HpDd7-np%D0L94pfuiWH%R(CAcTv$Fju)qNg*TFDfmIs@&!LlB^j|`=p0&kAk|7~`5E@U51TM8KhZP`BWs7NnC4kU)+oXGD}y<HpMzRCZQn`$YU64jG1*Se^&EiVi;H_GhDQ2{NdUm~j791@zny+vapOz5Kgk=f{YUsxiE3&)H-f29yI{5CwZXuunAhrL>CYbgURl`#V&I1<u9H%cZ>;Sg-yj3X%kUbn=zyK_nf3p8_ro5@rJ0gPVE@d?6@s4Wt0@Qm_?S}yCU?VPSZwt&!fZc5k~*3*ue1z|zH{h<M!RDV)^;Z1355uI9c?Bwbg4CM^zsONb;iV{ah)4ZrN34lW1Rs_lk?>Qy!)xKn%#d>m&h@`UOpQDHphunD1^<rEkO#*L54NmcT64!G@J;MhfMKwCfxNs_ryQmn+f+Z`-JwY_UO@CcQ;*T1qk*R8vtGcey@vrOrrqV~jp@>~5d&*j{bJhf;!33w=5O(qYf?``ARG@8YM=Lk+NZ>0)z1%rvlG#D@H-H?=gWD<pYey$FvwssC^0gm_LMZ5|f%scZbelr@-bP8Y!=scKK<#t&rP*Tv_)U+LfD%~66FMGVzfH$K5<X0Ts_cazlBR873c;@0!DLMCq$qknfKH!6-oFt=Mk^-MWy?^1<lQimG<yS;vW&O3;NGe)JqSCT298Mko(cRh$U|$vMcN><aHr4fNW%;Qg9BW4>+oj!uP-j9l$SgdC9n_53yB|jq^nzGE3H5~LE__BhasWU3T@9?k_>%&T`B$7RS2IN3^ZX2iF>f8#d^(Jpi4$)sM5L5Tkd-X5w^jGCi~dCx%b03z3$iIkaW_e732MdWTp?ZV%oj|xoT$LBuscAB$|0VaZir5R$6HMe9I!Sg}ep?I#D+f5^V-&)6f&iGhJX{JQSO2W%0t8VC#Q^Ape3<N?boIc7cr)vA$-XoL6G|ka1C4B6k?~Jd}G9ngNR}@*2$OURX(w0n<SE?bQLc;0%GpYbZ%L`TxwXbrTmP8pHdY;6%seUA|;<Y6#m{m~jpc-usZW5n|`=HJsOon_eKKU@8l!rG}FP3@GXos$KnXSK&|9$kiU(K_d61+;!5nSBYG6J=sW;d3qgro9Ce;#vq>1ftJDubY$8~i48s-3UJ|h5;l-~gI(_eK^vvEsbyxnAQk)`K@4RsrtwFhi!b#NypG~EhGTjDJ|#(Qyr`aOS~CUr(FtB`;Hyhq5D=&<U_*SvB-Avt5mdD$p;!=pPA)=ANDAcW2c<X(Ai!6nX%SNKW9R3i2$FUf3JByPK%N>5Y5YzHS^llf4$_+tZex+8y%pgxcWErt2<?n&Th7*iMJNerfmFg=QoUjWXyD8Z4m2q%0W3sH+eF==UaNHeFY~sXYklZ`+Xr&5#B0BUU>{h2Q#wss1Qt7}ma!oHhqM-x|04o=d!R4Qd_Mgk@CJph;hyQm)rEb2!CH)tcs`~ZfZbWG8B5?diLbZ@+B9m$hJ%`475p?4o$h?1Vzj*~(dWBa2XV^^%-Y*JY*=bL=MYuWLAlGCYR^n~a|nN~_^y;iBqo0z7cXo$`DKCMOGkBN4$%^fJ7R`F{h$j=fyfMd6YzdQV6^@QMeulmGGSqX<!LLFfH69#o6KW&>wPP}#4U0loFuCMY)697Y*}o4#96^Qh(Yb<z?VXz*q2{3VYS1PAJBs?be#!xA3ad6u@Uk;DKO->Bg*bH2rjU=^WVdBl8Z=xH2O|#FC!`I3>;OT+Y&DfD0RNgx|roEK<U@%S(tJ<uM6a;IEM*r-%*oNVtXS*bd2Ch5rY`F{EDUZBZ7xUpXK0z1>_Wss=TsKAxA|#Qcm8>WKr!KM&P*+6u|eDL{36SA3E6Ok47FOTT@#;=r+}9C(;4JuX_Z>ww2HXJ;&okuirYo*5R+EF#{Mt+fYdjbF7Amhp(8+c3Aj)nRE+R^RLMSOJJ1(8Vb3b92!TgNb-F9zv!4NIX1X+G~k*75nLRw!`^`>OxBUR6A7#tJeC~^_0uo77`qnw&)`j=rFXP4!sURX$7u*Q-1DMU!a$iCbfCSmB?VJjS!VHS!Y!7{1sjuyk&VH~aOb)DSm$64ZrLMuI74I}oz|a-E)A(eBw*Utv`_P67d<>Hra2UhF6cTzTN6QW4S2IIJ9{tubc_?z&$J{j-CX`0r^&w(aEh+&t^`Y~J_F9H6!nPfGH98lTwdAU*F4H}s{MekHo?XK1R!fK=i;u$kyoA~wBQH02_dYU3Dua}mz&b#LDT%08!Xk8_pjg}yY#OVIaHiDfHcsL$Y_~~x)rF|+TN*ddSbV@0Auqu{M;yOx*}_}q6}_OM=u|5=B7to#pq+ZynWZlMq<OQPI*AIjMTqMa$rrdxzbrba`sKOW@Hm9ah(nZTk}vJs?aLw*|NK*txEsPaMd%JPUBjDitOO>^XX@D32X}s&lS+}fIF#``?7bdTkXTOk>bv6=^8vr#*if@T%B$D<mu6-!VJFRotc(&Lmwxn^bh8rQlB4$P_<-7CF!Hh{;U!n_4A_HkKcn6AfWaNfHXR2?0IB=Yy(>Dd?WX6!~^0Vf0^{H=2f)oYDt7=%m|cAtd3ka012mw{!o$^G@hT3-2sf}%}=6hYXD@n7{R!Z2CLnc5iAyFiZRn!{R;z*)duY;J(V^OyZ(JTyUoL`l(h#+k(j*O9JFsp8&1#ZWddt^Q?b}`)?|-@#C7R4P}NzQ`;x-6q~&1#yxZbcdMZ)0q%ff{dHF;zAj{VSMFhXYI)ex%z$y{9U0AANpxM<*3B3Fv>ywEq{IywRKc+qew7Yji3MNJ=M->G%{Hq^7Vpj@nDYTuE3*vyQF%vNg(kgD$?+N%0PdQZ6g_;5LK09Grko+;<3r{S@TJ@CQ#Vc(K9tbjB`i&HWFPn#-zm9=#{sL4U&6t5Wz5j8+66kV8*hz9>A2sUJ@CY9ml6r`h0@}NaGI+-baqpHW?;hlVFE`Q_v+-I>%T3YAgPP?cJ%XA^i<P)A6u@;G;iE+8o$0Je#-~>y4?y2Fr?7`JC^kM3Lf%vji8Pq{galv(G~&b@eE1)=CT7NUB9_wOl}=k3e*sq=9ssnDV9~**8D69#-6RJEmRa7`I~oJ)=)i6&V21X60|=pn3X+T32bQ(~8<?73V*_UbeJ6=qHTxw*&x83X5uRdM@pK|WovzjdtJ#_SGdXKf8|MV<o1y7v22t$*7%Uh*w*`ah?{Vr-=rXc!M|>#wC{LPoF;wpge6>apcsVMtA&Kcvh9}6D#p)}0ecO6Ge;b+=@HR#`^;9{~j*AnS$3*-4^wMqF{m0D_nT-Af4%HYB@swjMGzG#b<to_B!-v<zXbOy&_kHr!^uPB;MBxl=U4H!>!R$o{rAYdQxNup}HP>(Qpe24S^B`_8dxG{&CU0=4z(K7&+%Jin`gK8fez8~H$@PT-MifG5F4}1s`rViMAkDVjeJkD0qtZZIk#LwmntBK0tU(UYudMyQX_#QlFNM9H@yCR6J-r<atOCtRqr3_qd_^qwQ}05T>*)El1vak3(FmKEeU4@fh)Bq+3q7N%6^zssEM}iVTQTwxNjL781>3LI+D+)@YbcjjRx7^1g&~36bzGEGaBG|&z)N;tfK2BDx4{I4KH=#0p{`b5?#*=a&(^#7OB_a&-&Gl{!>YOOd6Ow=u7wpTam8_*1o098e4b+^kR!lMdu@X~+myHsXcO$UZ<&rj0AOa9M+XM_j)Ovj48lnBFwHm=;>!VwnGH@JD)WwPEqg#^B?D^fx%bfJFhost!`K83NT8|8imQGzoGtfah}j02hptj5;+*I*nqWFl<g&g=A}Bp;`=mq2${`v%gu@|ZG&(5l{hqp?MejL|DDg5ORt=KFOwFyS0%o=*R?oF}(-opQF+r_ldwWHvqCW$rwB*Ftf}zzm8#cC`eR7^M(;;KOb}dEIYY+e?{L#Ylzss;>rjyJ>8qH9me%Cx<4-i(EeMeZtH-egOlci^Sv{Gj#dXkEtb0N`!-0kwnvcP7nTz$A+p|S9C2+}Lv=~w1#t==~KpFKcnDhT;=SnwYV#33JG*=>Me8?3()CWd9V7o5d<)HF(v`mqnN#<fJTfXXwJ_lyqiL_h$L?N=VsQK!r1#ucCOM~lT0*#W!Dx?_6Fum@Uem{B0W4+^=Vz2(#4a2veU{|#>)Z<jKqY$*%(Qtd4vZdoA`dU5ra*rJg!FngdwP#ye_Jq9h$5qc812}k`4Nv{c_?Re~prWga_u=)F@(PEO6*$BF7_p@JB`V7|I4{HPy>kK*r(JU%5*3<UXIyk;)D1n9miDhr8Ro=NdneVgql5rp#{rop#ZJwwvQP9_C(pZ>)>}>#bAB?T(M5fJiX1GXkzKLHvUG#l1Z!R@}hd<0;VedqzDLAigXRFQ_jP`x5@MZ9c0U(K}Y8`5VWs<xveS+ZR<<e53fGxB^WOQK8kcYd_<|?Lk2hjON^e-oeeMd-jsnnT=89l#dI2~)itmDNRNW?S8^0SmpzVjQ{U^K1Jr;<qxS+`%9u+C$0V196a)AmwrP~cr-_(IWeVlAF6!2MI^xsb%1uDT&fz&6+6uOxvr>+%ygA^ntV?~0N9ltrMD`0*lJmsK@+H}Z-m7pokghNzW9(kRWNqSoRvn4hK;+Ns5v4tZv*aBB8@hSZQIKjOBq;TQXJ6Tzn|N3BQ|ZxZU^k5kw6eS>ur)|(;f^`q^j13B=y#%JM)W7xVwec>;({S%?l|H~R)h4I*wimpTr+Hzpl8hGZp#!G8Ah}f%q$Q<FYB<k0t3|o|oZ5k~#tvS3+;QaW|v~2QmsR>3$T&CixH|mivg|OgH^6EStAjX^f_*}jYt5xYcaUAH|!c6a7<lL(vY|7}I(Ad$Zk+7FuTFjxnOQl!04(8$Do@U>f`v}9?AywBCR$3kyVdPKa%I~t7p`oKd9@Fi0BG<vL_0{iXw2|P~x-geqElNRq9U`nef9~rt4rV}TOKPDDnchjF>7{}{5EHWwJ#jc%@G(6Rm_(Eop*JMPyR->4+{yE^4cE5{fUg~l`8J8=Xqu>tKU~hWrE@U$r)O83_fzQ)ZhDsv!aC;U6FBD{UBUn*gK!A6R$^}Wb9M}4JbZE{cA<vftM!~VK#2cQ<w%1H!G|@yEPt^p9+BwA4(Y}NOG6j<v2<JhFRMVydVP@q*UwQpHY@AgCFWbUS!WE_rJ$i&RO;N+EKgGwoav}2$aF+d45>S4Nd*~E_8zHus6M_qw4uY|(hfMI;{tqo^rl|zSEll1Y;gfVqnZI6d4k?d#N&Tp@$zf@bPCzQQA#F$3ZTlk<qUa;9#Cq_MAe^8iP<R=arWHjdSCwvb*hZNM1o)pn6n(=ej=&MZQ~e^_QCW-ia^@`WwJ{Bv^8Rq=CGo`UiV>-W>-##CpB5dhHSsR;BGKwriz%lTIy8Xf^(Ee)or=|^Bj8Gq>jZnJ)@+5Ihj}Jh78$%m_E>8yDr1fG+>_vsQ|OjV(g;q%Q7GF$aTt8M8AJS8aK8^bvZRm*`QnL?`D+AY$rvd79)?bVI{8$x517mQUoY1__F!HMo?zYrjg+~*1yVf9Sea;^wg_m{24A!BDqN%hOV8g7I7et-)<)uQ(G215~H$at!`D@QJ)InirO@NP`TcxC2+geQ}{@Sl4yyVb7Uqir>A*67~}RS9_yzf>TvccB=!XsZ4M(!^<%zJ@F9mcM-UhlJE%Ur23N|Y*4M%`7e^e$$k@|t?*<WYrcJlJ$zpftZ(bn-#;voScC4nY2J!e9Tp&7NZ;I|@xr-Zn`m+NaFmcn8`dSc5!}tfqe^zexi0h6qmo*X4I4@!(d$7HfeF>@%R@pyA1q~NBx_m}4wolc!iQLAl(N=kqC7(I2PM%{bTVQokN{1S%x-sJ<8=*wt@OU`A@_12Q9uF;q&EpE=Xy`;8EG=15WstE|mqy8x74M{a^-prSF-se{Gah3UUt$(7Cim{352-u+3{AzXd2M3ZN!lX$QfnH?$xZ8NC$rNjUf95Hj>n@MzBu`3bHw8{r-e;E@Z>kL)}%oLmD-aG^jPJVA43!cdGT}Cg0K^GbUMUg^vAnPKMP*Wy_5mkBzw&8p2T1)X1LLFTt}NW>(lo)Cw~nzUq6~7$1sufVwn~jmg=YIWP-eSO7quK`yoK$0MeG5y;|8S%-M@HYgEl%HXj$`n{LeB_E^(fuyqQSTeU<i?}-!Fj^QISM(U&K3Vcfc%@+`88MDj>xi3x_9GCxBkdQvEosb;fu9@#IB<Kg5@wy<EQ}YPHOD%Rmc&q()``;(pk*=!7@?qPB6K2&;T07TWuo>9Z1Cw+sR&an;w@t&ljRO)^U7W8-U+6l68#682qQMm(D}q5_hEZ)Y<X`OvT7DUtHWhQ5mKVS8xg&sHbqOr&|C^y<P^$oVEEuUGV=mm#g4ck-TWPjz1t8j}vr(O9Jjp~TE&#^&#;(0JwYxUw?7sb0E|`?`Bz@6RA_M4jw}RF<gI&lg8o{&e<Tq!)g28+HCbo7fTru=5wKBMEIWblWPCdX(MjZI}#x;!st^cWu`L1U%sTdhY2dy|`>`dno=>R}O&3Ql~{%?x<Hz6@qJ?<Ie-GC+c0+mTR&jO|}y6uUXrC2Q`Svc<FgkZr0`lYCn{?ZO(J+B48o;`yXZ02il&O4Vb!QCsbsbG@D2;A4zg^DdC${>mq$mA8{RR{vTEri(CCYJ&k=u*lqE6kOUB|lR%FSm0UMTc3C58kKOL7LBT3)Y4{?o{qBKY71!eYPs4;g%d?XetD=QnuP8SuOO*nP)7(0SjQXHL|<vQ&b31{(<dQDZ+lh626j|X8PHT0bTv<Y`nL$nMmj5PyKs93s&}iWQ<Pls*RXl?^*G-cZn4?GJb#`qK6X~@L=Vt<sZi6^36MY6$VRrZ~3ERpa)Q%Kw8Ay1`SK1NmO95_ws|uMz3p)F)vYuDSk7fTSbh^KOp3KBGQl>QEcSpZNQoqvDYiFgEK#Y2o_>ufOSjrnxdUp)C$~{WpJXoN8ybybRt@>H|d#3lLMFAR6?6|YZU>vti%DGk-9QPl1~Uq2<3Si;T-5dEca5ye2cjk7y<m!&&ttca#t1)=UW-lCF7P;byI#qd02pS@PibFawhu4;0b#)So-{?$I!4fCA^eI$6{b0IJunSq&6U%q#I0HP=k|E7VDctYg@*(_m`_eYS?PsTf$cdwWW>+-yE-mQl*gj6I*}dYr(K7{vB&#Me{dD-@x;DNlL^Ji$C6Ojmxf{WOorYXjRbl!^5*udINp!y$}L#BakDlo&6FZo3*KfXMIA6Rm0O3hHk3bqp1)Q{E~CI+PWE<P0)bc`<RZ{0||d7;bn^zGY)$EZHa;a#ezU~?^fz^KYW)?y!6v@o7hP39jUlV4z!d29Qa9RhQ%H~@8SJ>O|wSH{1~L9U3#e`nu!gm66)(Jv3MzaDyqWqRrb9o@p~8gy=ikfGX7dckqMN{ViveZ#t9nSIZ~^xJAFQgW^mODkN2m0N0wO%Poa9HIQ~Ht`)UY9HmPz7D}tV$n5fCLmWy1-H>2g_K&Rc*syQ9^x_%M-1}a<0cI>7a-_HPNF*U`iNQ-Q>V{kA;3Jld;4NzW@^h$F%&gSG}Fp`JwQ_qF)TVTbqihE7#6(!^2Bp|_2MUwzLScY!It3l_UpU`u5bY7jV!kzn3p>Mg2Lb*4r)xGugY)@-<@FI@DGZ|h(bXMJtN=<@rW1|gyg{q9<)+@F<+)CN8B1*NpE9hp#CK8S3**73T%J#+l%B@`BxsJ4flTf{$>7G=XX6Cor8qJ;n0B<3n^al3u!8mBkjBPk5{S;+1M%>X;-hp{K_d#fpKV?*>2d;b=s*yp*4typW^z(*9$CO?}`Vi;a2!bpnAt?mV*O3PqcuW;R21*XXFUsV37=c5kNUG|_tYsfs7NHs0UEx*yJhWj1){AQ>&se$0iKD2T4NtmRfjA!f^@aDG8;SIy*9y7!s@d>QM9CeA2}MWl=bONFgsU6CfLtw=9w<A~A~L$czyT~GdfF$V2r?@UK8#%Rn_=$nCtwcuw<7MLt*JyokosPYgasw{3Km!_7)<eZTSU24?U15%#}2Vy#MYov4et<*1Bv7x3ctey$`^6mnkOfZ5MA12sO5qMCCDc5;=PNsrT3M3(e-W6=E%3!1DU@NQk1iFm!EazM!*ALsE9vKmMSU_Lws5FXTYQ|hFCI+?!epe3NgG8TNUjpU{|oSf?FUWxYG}718iKwk01`*y3jakoEcQiO#|TA?)<AR#D8Op<pbg538+Q9Z!neu_&giDhSa6vFgLdGzhl<ZP$o%;4BlAOv?_DqbcT?t=^p^>r>0JOeQ*CgKN>^17pbgZ3x}9Ixs~n**hI1EQ6<+(W~$|~DqD+bsuc7p%|-FWgQ~zI0$|P$W{NoYL}D?6>3bPQ?feQyJ%d{><~SCQPB~J6XgiQcz2Fgxc_F3r@+JHG->xRmVzsT-QWV=0&87=|S-HlBy?940qU{QJL7v-J5X*-Ei>Bp73^DK2pfz|;(O6`3>68{{bYnO*C`ZNS(E^T%3cVp;zfvG$4ca7FExb)3X~Y0b{U6i#7!u1v?HQxYMjEmaaZew!q7v}-D;Ssx!%r$_W`2x3&;`Kwi*J=3$%qpf^W(Ag%!Xh=K&%5&R6bcBC-JUBZhah?&ElIBH<wjLZ!fj{vI9LQ4K;s`erw0phB<JFVlyjPqw9;tKS~GCw=ELC<u~ysZD~mA5pD5@rrpZFH_v)(?&(J%ff$yTa<nK0YcN&z7O-&8jEm%=VdREn63x&PQo3F;`#21|$PS~`>#7P{0%}syOrafs`W`hLvq7g9qbaiOPE-rDWm+VrfRq~u&VcN^A|b96V6M^_S^3{MC$=V7C2TR=azH3ZnVo)-P02!usVxUtnQIIRYWBN#NXIxNP!KI|1lVj7R-VJB7SVZDCia@44}yM_bMjTTv>kCR)}A{7hy&eeSb9KdEE7N7MbVeVz1|UZm>ecxau6!&IT(`>evEQ)xYK6>cyKbMTdUo!zpD{AgKIqbcBpv3>%0@PC0M-8e++#96KBLDR9DNwwtw@g?p{*-w<NEA8+Rszf7kznZWr_OvTN3Jsyz9?@K;*CP)B|0xnMZQ+1&hSHMzQuz88v~5qlwASdHat|A*s8{%}IaVL*(dJR-Oj0<X{)L@@p-%(JrF$1+Kl?KgDJyo&F(Gb`}nA^wR6I4eZ0Wc?7|*a)fU5D4u9s{=!btY_{B;)FId61BUb^87Mn979AAbWTV<D-^L9U91+tf(s^`vBvz3aF0(fhkhfagNzyIf@dHtDwNkto;as4`YDOni__92N40@jw%n#Nl5R-z94130>5-KyA#EfegWD!4Q)}0zV=o&T@q2BGDTQaH5|nV9A`bGQN%I}hzT}le-$T@X<s7ABKpihlD;2spKUXrB=fA4Y+|Gq6Je~pbE2TX9tED`SL({w#kUUOIo_Lroc5ISqE_2-3ZpC@QYc2lyq@8u$zg8a!*HnT#JFo?*?bs;l6jy!^fv)QirCeg{%i$yAl)6_%kU~Y~PEpR585gKSm$kSwz_0MSWJPdgOnR1wkepFsqps&6F20eL;Y%;c6h#bTTEqN`kCIN~_xWuVzJ7U<irJV>cD$)wKD_KBq*@HX>$IuyyJUufp9&>Lr!sATXDl_8JliF|@lZsPwH|gU(<=iHY&>NHf<8>!18FQ`U@5*8cM09r#TZ^rv3To?MSX+^{=kG+7+sg(2v}&qZC^`APiAg+i`8Vx^C5Uh_AZOJqTP18qs+R}^5OFc%7U#rp7^`l1xwzsgrqyj{%&6HDXh~wxzcrl0j`oUMMPc$_A+x~F(WeTOTn1dq&<5m1}bNJ@E;>+wviITp1`azL{gWY_&B<V-6G}cS%k=5xyR|I-Qo_U40}wBI)dFz^={qVkSa4^i$ofdfV=k55sPOSK&WOA)6a+^zP;0$-09B6T^_1J`K_&8-4quwRHN6NACpUzU%<d@X=j)5h)g(<Gg_!SE(@9m{x;cL6j_F6Y{iSPxgnYF{L6<NbX<K1M575rkmrVmPqfKRA?j}sJk@H|%_=DUVS`(kRXNhaO72A4A%wO{+SrIK@^aPvpXQj=4idF<^!qiIO-FtC{0i-jKJu&5XA6%>KxP|{m#Os3e*^amWauD%Fsd6vXr;DCGT2^;iN<gf>gTBBB!GFhN4}*P#uZ#3CL-vPryv%!p1*Sp0!5PnQf-Z7phK*Q+0#Vsq5zPJVJ?e%BXCwDN~-*a=j31+grMuoP*sW~I~<y6xFaU<>U$LG8%iCij?gR+KF32bwf32<4DOM5t{$A*IAzj~CZJL%S!ZCZS%QtBmHUg2t2PFxcxAU*a~PU}l2Z=_8PlBDLg)IXdkjaG%nyuE$_O*SGZ*}eb^*P_@887_aN?(aghp1~IWReXsFF=9*mT9DVL}SP2#0hr1d#bZ9#?b8!mH|iN8`JnN)HT7cd7VGoR^^-N#({fGRh~odc%s&u7#Kji1B66@TK87#RJKXiKqf0fh)q^T%}4ovjZdt+JO;y>Vc4D%q=pBYwS=nuLH!1K~Lic8F_r&OiO+Keuz33oL@VZjDJp75QL>>H<4`%U<2Vye_%PrCZYWaU53wh)&K$hih^CWlzcw12eK7U<7s6`$9xVF^>dwEr7Bot!Mk};)N9@=uirv($2icN?Z|-<c?(m8`LP?0|E-AQeX&7&LA(A!II#W{q1jS}>u=$nfZ`t9OW$9DIfYSae!$U%Vm3(1bBXfl7J--*UCX=O=^oZ5IzC@*=twMv${!$H7{dOGf)%e1NP!PUpZ?JHVkxQyl1%vIQ+2!Iq$||n&G}ZCIs)65k@h{*;V9NBZeF|-#v7<BNmvphW>>+X{Sd$)SUKtHimNd*c+jAssf$<~=Z{rqdvfbe(ea?vpy!DBp>bwBUyI-i^uG>v$^iv^y?>-gjSFcBX@j5H<DRl#yz$sfOwY#5l|3!IYScoBl30(tk5qopP;_c}4QP&!vWYc)hJu<7g-BE+^NF(x-?YInAyPFC(6zteS(6rfizVwEMDTEl`U^^&+M(898yx5eu$^%HdqxpyRrV&|uKLGW)1oW<6r+XBw#__an;tQ$ID9GwwF5*kd^kxqU@h%?bx^T0zC(_tLCA}oOVcLjB4E;<ERT=2%%JMg4|G^)OhSOV&`k(g_nl(o$`H8QL3c;Nac8>t;HgkwH6vy2En_qmi{fX!XGmwlRF#EHC>>HO(0fCx#}|Vm<SOYsL;00>s2$iiA@N6%qKNYrzxF;AK_7!g?~kw)o5gxuHI?f-4OR%gG*1JWI^VeZRq^Cv^JbnQibIHID{W8C-9Fi1Lh;Srx*e}PJSnZno?fOTrgh2J9=<G@3#k^{&%PMvGJGuf8cG0?>+~X(NO@odQ+ya=8p+PQz_BP8&GgZOpZg1a9k%m6i8*K;d(kUg%o8)_o{9BH>q3?EpO<1vS6|nqn8}0iJ6VG<<OGb>2+;p!tq_~HLXK!id)*K-Uo}y*FrW&OSrAs6|GF7S&YQiLs!io4NrFXE^*Yu;))l+vQ!on#DT92hhuW{MfiCU)=sI^2rWlurpC*bbG3WFy&fpBZooLo5#rv@)f<r2#oR&#00b98piZ}10H?o839xyd@81c}XqSkK)R{_UiU4UwZ-UAkTNWCi4h|n351%`>dlszoXzU_Pm^PJh@3B}(%uE);}3AITU+#UBlcoTe>g(BnGC^8~LjJ8CYu*aN_R4_rA8Letgmozt!k$p9|X5Kmd?N}hy>u}vMFpTNlPN{5w#)i&6=}SwJg>-Jiw4^eQM1#<2NN%Gb4S@L>E@e@xw_Du`yjlFWm;sp0eLt{fG=ePNwLV0IREr08L}h<0_CgAUsUh6j0q6D=Gt2piI?l123A4&i**@=!u*B_VdM&+Hc+7$zbx;hm0;?H-Zka<Mjco&+yB$5I^-#t5e=l%`vy^M;{i9Vdu%VDA00a*J^ZpGsOEx*8MhRT!w{UiUnCW5+&+p>t_<W^DdR$ZOjFak`1%dcjuei)%7@jT*Md1l%(tWAKRMll3dTg}T&lk#l0(@^|%m;&X;4LI%V>)@RTuDw5?tvGNx7x?(2QTI~#!4!t3;_w(?h?UsC8vl=%{0CBUp$K*$I!w7s&Gzplf?=4SgBR<s?<WeyL{%LY2{iBlgRwC6%-fa&%Y8+LW?}pvkw_nPxe7m+eaMr9tcVLfQ4o-GZUs(g^R0_vqr*m83Dw+Uh%;=cm9pR^h)Pp=VXoX{2zcAfvfvy!poWYz(iD`=DI=wyfS@B3S9snhf2I#N5i+qM_hGtcjg3B`5VITrHvzF-=@I8mzTB%u}IMX7gJG>04*M2JT6O_ZmM`DSLVDZ5h+BMBZ47|b&v95wT$#A?WQ{f>Bz|TXVel(`q?ZKWoK6KWnxoD#ckr@XruV$Hw`5^apKp(wcVDL>k&E0qntzU&T?Z+I@`!(&ANT@q|jkZsz&hQO2xYAL55&ZvI~vIgwPNUgke0a@!Mf6*WrvsJ$&V$F)H3&s;_<8z45?&$oL1P#B>u)X6R%)YZncRgWL1>xXe7eMTJsn5amh*x_diFtHo}Ou>++`oR&kEfqAb&&B1w3WajP>;zB|+RKtwF`gw3Gh>in2SUQgbp&xsk4Wz)3ESWweje*2IJg1Z30xx-z_}Ixm_@=_2!E;Im$};ewDrsYjnMOE-lhF=wE>;a!rUb+};=gCIBpPQhu;GS2-tnXur}!R@CVuQ`OwShZvNyI+Jp>MG-u2K1&P@_)RtWg=@n;ZsUdrH;du9^NElxKomKCbyxok%cYvAEuSz3_kWODXc<73vQz@tpZ2kAg`1eJg_o^P1%1;JuQ*O#3`jdmQ!N{p|U<-Y5#VH}0wROJdR+cRNu>?%@^o2e}mc*|<*DiqO%l^t`rSOK|V`|-2iGO6_mc$6gzo;8vUfPqFTh!4hjVD{3uMpXN1v1^kLzT|(j@bG-bb`tp>R<=VElRMx9hOhos&ucT6xgJv0TvieSJ@uC}Fl2$x4w!YH)nJ9>0*GG|zdI)&^Z-rZ!j}-75+(rPeaFcQH<fAFV$BPod2OgZ>Teo1)?lk)PREsg7}&V}oQ!I;Vb2At>`)GwL#A1VE<Q#>m`VqQ>NeG_X=`S|KsI$S2dQJZJTaP0_?F@LslrxM;3?gq&s?9I$O1tIxf2=bTZGsqFGRmFjBq5_BP`MqiLe2x53sUlph6A)@!%nVn0*sIXsos`49b<kAPj@jTZ26UQ4@KyY>AGo<ZCRW{ymfH_S&?-q+D24chKpcQQ_JMCz_P}EUQmH&DcI1I!mt{W)Z8;b6V=MiqRbyEVxc>Csk~-D+b*_>xzkdj?Z$%06KAC0mZCuOGktQ=&b8BivUe4fCnIP&u66r0S{N%VAbH<gG>}<m5+C4!v&pWVFy$jVWZDrF<Vun!Lu3me~-@310q1W)PH-~K+Jh&=)fe1xuNTfKFRw(`RE;*<Rx<ZA<*JRe)+g1=pgQrqoxy6o%V?x?u5gdxANJy-t9YzrL7HES0ac!KQjbmY1n~S%^-SF8$@ou(2mbBhhHR6)}s&S8T4fH_`(;<Dz)wr5tn~9l0;8~cSOR7I9E!TYerm6i9(Gic7f9q^+(e(|82bY%<fZBV(S1q8qkA&&tn{dO3<Rc5iNNf=6sVkwr(ZdI9cY<*_a(MW+Fbfxjp<NIC7;A>i!5YfepCtMBO);Fy5bwih#?ccelqepE89?MFpHTJ~$15M}M&E(xhqnCe1ibplW+Kq8__6+@Kf2eO)OWH9g{c4f!j6?6KS&zKNeX<VD2KLppfRfkCKNaitUiFZibC;3G>4WCg)izS+587nQW^=EDrc-Si)<AdC>#2QbHpwUj8rWrhQK`Vd^wKM@J0j8w6kF6_5hnj8itw41k!xq5}adlmouG0GmeLqEHrIj9vuO7(LCu46U99A#d1%-->v4#cL2uL91?8~`Z8tOo!ggr*Ka4i9YA=H3SV7KkT|THvEYA=V`TF)eL~#f?9@$y8;(shLg{tDxydA*7P_r%kYwPax-p-A1}ygAzj;Z3@tQ^#qM(sVuwpBT=VMwJaw0T#$7)l>}vjs3T@-RUOcv3(XK(fx8SY9Yn0vA!cXV#WO~5FhW5-52r8p9fwIyLtRZWn-0U0ch@S^Gw6xekRVF5I0jj*g<S>mgxzLXB8e#S@vnlN{F^Vktxu|L@XBMJAA`ULN9em?y*i=8&c5b_GAi2wtCb-^%oNFrAm)R`cI>VFy3M`T4lgGRRK%$rx?*aYbR^^}ox58%ck1GzJ$3FJZx~juhN|2vpr~~d@w58()I>2h5&!XlmIqCWak)@@nyhwBvkYy!e-<KQz=r=^hyHVc7!wi3WX8A1`h5wUj3c!P5{M-5MzOpm<b0@zi!dkU6t;zy3o>C~Rv?N7h#645hznvG{J!s2(c0NUP!(2aW`Y|fM4i<Xsb-7)BwKQOaSP3$QNjxeu&N+%Nf~_pn%r*?heXnrQ&?dGLavZBRM%NO?z8HH#g75#A}TeR)D$%SG<Q6v<VF|Dp^V$N5yK;>wkEQiOEMbVBUI>FG$AH*YBNhgM9u<MzVi_6TGtqGgP=#@TIkE<m1yJ}uqdO4rc}tmz{m_xu+?ch62~|dmE!=ZZ=fS-?uOA1#tS#f3jH)1P}YF$Liv`7fge~#L?v^Xj*+N5tdiok{F(32F*unvoOpFW46K1*xTQjj(sMrWExPauupZ=x$qFEh1{hz_WHL)z$^jq>r!V^n?XH@nQ?3MKyb?hz5aqkgSMQd}os;n-i-WsNS))p~a@e*$AdV&_DX43IP%VMys#y4_E8WBAD4=i#zu~~pFM_QFtbKs{rZGW$;`-~*-_Vq<Svm=fqb%s=eDVtxzB;%f$4e4j(c5HzP?gnF2NY#e+7T7g#2m2S(+j8+hmNXq*Egk7HN-VCRRCPe%4WK#?8;eZfLc7@E83XX&^PD!ciTxv_UY>0Ls-2)b_nAN{#O0E*u5w>F^ZEkL>vNmBG~1e;dK~^oUi^nb4IStL`3R=GM)bprQ#N4d$2KMkPVY6TrJ$xroiW3*w0a5gz5w!A3HAvu`9bnVC@=|K6%y(-GW)5T5!YcK%r%mQ)=4(@N0U|KO6STw~V3dxU;Ew$;^Q~);b}C#SHlJ6aO-N<8<%w{d&Dz&hIDPq5`M0S8b&zQw9iRjaqZdPSp$`ZTXGho_o-;_Izoeu{oq;o;NKRfGJ$GEF}-PV(Wq#`M?N+V;V>kumaQe#cnsTFYUE8n3W7G|8#Q$2nfQ`Wy`6ej6BhT1moAhATWS>z2)+^+;CFVN$oB6#j4ylt|a}Ngf<=F<HY=7mkBJmLe@0fLQ)OJw5;T6$-GdeAE`g8#-BO%&uDcd!Ne<R^S`3V+Md)sd|1Kn#M#C&og7bjPcxo&KXC?Gu!GGm@@&0uHJnxAfB?O~DPRwOub8|SLBPgOW63kosXLd`jvQF<pHs#uJJ?OtKa~(qWXxu)knaG)>K>p*GBLYNAI}gkBP*1(3G1gGJ)&4oF_S)Nrr9_V^u#8`op)l70B=F2<MQ-$baFqI)iDS0f3fMdi41};_n$Rt6n+)|HGTg?PaHAdY>_P8xgF-O((YW<sPePCHdW)`lmnxDGz`v$&uoM9um*Z3hnfx{Gpf4AKf`j*zq`M<oJcqtdmI|!u3(Y)b-L42j;=?RRJC>Hky9$p<o3wAHoAp^gO--<HVGtg#5XsQV25kA>Kx9Kv*VLqYMw>@3=A&8!+5(yIgsmg4c@}jlXztxMog{k6s7HWAMTcXM~T9KsL4107nZ-Vjmw-y59l`o^8Bs$NHHttfz%Rfe<vsdG3Za7a9u@UK~@cI`tWcz2NEQzAkT0>(h&~2v5K~LEwd=$!U;W4oDH>@>pt=WmRTmmjhKy5V*JniZ^SG%(bbP9n(^{yR4tqvuLMR2PnQ&4|I18!pP$*WfU%%6px%xsz4#pfGXhJcczS@%G-+;FPztozK0k^FQ?M1_Z*?cjBgXg?A)+vWGw2ZP*8vNka2?zM;{nS7qStp`&dnN*hxYhuGymX7a?pz1zVy2J65Gu6z}Gp=>%Wif&!<<E97}O`tLWM0%VC8VR_GGFm1!_JQ8Sb%&opsXU;Tfd^iQT}*QGw8BK8sbgefU7xo0H-1@Y6_dy<@pVkd<dYHdtzKLJPC`Mg#i`0^V>c%eP4r|BsDin#>b2q#2iK!~;;NACav43d%&6d$-=Y%$GUcIrW0#t-8Q4?s!`I6<lQz#kRVa2g(rP~(Lhe$e@PRu#ZTR)D17u)tpSJr8@HDaMz2_AIS7^y}64^60k9UB3CRcb&HPKM#o|g(}6J9a^&6-Q?X$D;GQ{vGQ;$&t7@3>v5!zIaA(d`&2viK7Y6RUR=t@Ug?MLyPYX6&;IU7p(sfaS-Dm&52bt<-mA~Mg?aQP*wB^Qy@4>DI~P-w%$Fm5#nz;GzAsar?0kOs!&~cTKF8SUH?an4cnO;QA}MxCZ~avsHIC9!<J$4alBt8eOWfz|auYeEcuD0eFQ;ww;l6d7g4IoeTjeAON|EnzU%fLj@wR^C1_^Dedw&jYaKi+&w-(Muqp!p>*A<2iK4klrl$nA98%O}*zrIq*R;!gUCD2Uaw{j_Fis&<CTV%>;0|!nBoUP({)@^GXp0xvG+l3`8fkG0U8HY((S{4tm)VsxE2V@i=!7bf-PObtdJZ_aPx6AHwZZXAjM5`CtN)cV`4$ua9HeLY8G||K{YM>STC{mDk{@vz~7*Im(Zx9WZO?b(N0R>D;NwrHV6>_`49;I`sr<Hh1p4_HZNjs;Vu9QkmMOtYaHCGI9tpwXhly*sGE?4IO%g?&Gl&6o!Gd&S_eiXBk>N7Wq%-!di3<*l)t5y(z6wrcU1Z3ledz}+V#*GU$Vzj=HGJB2#$t;ws@5G)Yny4`hg}WL~Bb}5(?Pc9t@$6R2Gb1QQ5ZGkd4zK8=a_}dnKM)jsc7|n3ul))-$=C!0JKbHc-espLAP*-<zB<?hWt|BEg|er!t@yKdZM_y>UA<CzEB5IB)tGuUV_IF~+ueIBwsmD|3?M<k1m|OfbK-;nn;E8L0DvGk>2^P<?d4)6OlqFY^{~I4_GtA^7Ql!NvV*Vw;c-2@%&j<ot(t-zitFy=EH(GrO1o@m3P?__8NYkRa^^tryUyQfYpcIUrq$}e!QYU%)2}yUcFPhg(ES4u9ykU&U~_jSYNO_dqFCG)l=Rpj5C}yry^mp^i26)kB#zZKZESjSyYpp@sDujiJHKA`yw0nh_v$*Uugw+L>S@odrkL8?eXXwX=hqs$uHEBnKhytOvBn+#YHRm@sdv5mk8Rfes$SRO>D95m9i=nGW-Wz<nBc(&TnDmN3xXqQr!e+Aw8^oRv`gz-OeV20EhMx;dkA|D^Al6TbXJZDf}ltw5@8?J8j6!#u4pe{Bw!c-*xoRCxmvO%?k$QXR%T3nbx&|4W1)I(^pY!{e=)}HyC-%eaeii1sHs8`QDk>f{cBq-cve(MBnpXAR3)t85c&B1UdI{*CG^Ov^|jWM-S41SDAo&0G^00HgEg0qI}fB^r-NR=o%kY0ud~_C-mX@CL%iu-sXb;3Piix^{@>3Q--~F`e@SjJ#n{g6J$ceekZZlVn^Mq%9_i9^{Mc`nBeaBMrb?Aj?T&b|Sl>t&(#4XQKv!*;I4leZ@hs;>Ga6?O=i0X#&u&Kk(my}yttb{T<fSjpbe#8S#<QEs>FRxt>Y2;Q=uPL^<NxjEI>s7~W?KAl9a{~j<5*6n*K*lk8GJQ1(|PueT6Fid?lDX$Kr4Y<?skBAhMegF(qsln&<30y?i)P?ijmFcE-KUG0ZB2_EH6n#Hk^50jjs16<!rp#d+}@??`Jo)_j-2Sq_@JT^EruO9A*QyF<=Gek>&iJH|_0Qb}XJXdSh{|7@j}1`160`*30!R?jj{Fe@aqomXy@ra{i0q&-AxiH*48$XEWaN*K6yg_Rdb$=d{K1TW5K8Hx{)Xt=0Nx?ILPT>%}&6c(dE4aqgNU4r#gPSj`c~nxpM$rZ#)sb#0}-Crhh#*AxG|nr2)reg-hd<?D85wyZClBK1zHvF0)g6dtd?d-e1&*4-;&(Y&@;WM|WNvuC|RWbu`h_)PF3wMw1S_7<Y;?Jiu!JN_btRJ_%(^BvnaQ;uqvi`=BkS<{0#T{<RDu2aLvO|9)XnXpS|>{dt?n5)nZZ8Q>nESCT4l|;iZIihF}DTOIJbZiktP92T1Q|a?Kx_OvN`HU8+Z4>jC4xAb@zFl-)(xtp?7q1|v^wQ~|RP=gahh1A_y)^Tne?#jfZ?@SinVG3#?y<8HSN3KkgTjNm)7u;o7A)=w6b76)fj|k01Pn+)AHT-haauoym3;z%0;c6PO+=LJm0=>aRO{|itUF!1UFof!FV&vs;qG;{wt60YjW6!J>MrL@b?!P3{|%HVtfaTeH6s!LAOMp<02mgKN5tV^JRXq<)Aj>lkz4^m=fR00sCVP*AG7%Wna@ihI}$)SoPkDCtGIEKR2ZhxQ158YGi~t8QloVa@B^gP*SB=ce7&6!wdn4we%<`Crc3_C!nzy&d+-aheTQp6HIL!aCwueq34~cQ;N&h1V4ZM=ZJ22<6jkbmmgA#N`HBc>uH(zhBgL#xB*{4PQI9_o)CE<ut=N=g?b2)l8M=nG{?hsLV}PlpQhrUWy(_Lgw)HE56LJT^a&JE?v7BmW#30-Y?az^*l%dVoQttMmkJ-`D_NhvoP5c0?2}o3OEAN7t@b37Mf+hyfW+1Jx!EiQAnR{Tz>aCg1?o2BO%={D4x%^>WX@pX<WQ0&u>E;kATb-Sl0s7UvkNdobzpKRJE>t?!m_8eB#m(UklHS$E4Glp`;!@BJQ`57v*jou9m4GCZ*?}|19(nsSRBUC~<4U=$aL4jH7EJX*1D;jQHY*DK$7S^56HhrgSyfCB7I;awW)C|8WiT#|-QXN<>KaRb$+^^>g8wL*x1vEPwK=ld(ixCuHSUnu{0k(2l|im8ohso)8<<H?3c3dkojRu=G_*(6ks?%~TbQ6%G5*8o%oS4Y2l)82A-%C&xy)q?%_j<=i=(WB4)#yJzYsC*Q}N6W(g6J0-9!rQR;F*YoDtiq!$m1n@CYVW{Q79Mqp`VCUw#R+shx%NtzD!Fkal^=qvh<d{9J@IjPuUR<I5aE9m5AgvCJw;j)k>-;j`pTnIFgXGU&8J8XheN#{pw+MJ<v+5#R`I@WJwBewva2H&=3tgO+aBkyw5Q^JektPdV;Sw!-lz`B9#o_VH0Z)r%sw3)*3s2}=?3{TR{VmHUW1A}$Lcz3UaI)KlS>8B_dB%u<{n07|SB_`nnDEmh5gyr*L3I@3T5LFp)F8j5FSjBNFy6E*N#X!3@+LCT^;G}==TWDtXc{nrOjb1n^m;o-*WDUJX{iPAjg=Y;$8X@XyfK7#dM)Zu!j7p+`M(Gi1fV~lkU_V7DL8Fe7h@b12wNtT2gHv`c-G)7EPstv@VugzEh2)nf8dP&Ckg^gf2(AV=3WMCuKo7dx(-c)h^PHw|9J_TAPI(d53h3M}k5E3*y33L@u-jepE{o3ZoD22#UY3>$5R&U*KM>H9d1rg_JK%ZsAG%r=x5zf$i2i&5e)4ls%H1y>-)3jjCxae>r3{LlR*pvJ}L&MxTvg_wX1hNXqX}7hYhC-d=MWat9;j#0pbxcIP<2nL^0L*Zylf<7<zpZJ-hGG*p4A1-2@OCKk`beQRg^)XKJPl(7<E$7~82Qc;`3CD4r4K3^jnbyike1n;1oBO}6DF|UF*KwODqx-O-8l?R>3tj|w7;I^zkR)ud#ODLy1yTij&V|+U$5M;6D)_)OTr_$ppIFs<Y{dLNx#vFVKT7YX4dH0AgXv2<Xz`<z&sR&#cUail^B^mDmd}!%`I6FzUZxQnxSsu)&x#zO94GNv?rke<amAgrBR0(5&$Cj#N))*?m=3@i;r&c>tj8-w3{CWDZ_Ds5A2E2kJ$E%H(cEwC{ywl^0P@`l_iSZn7Bdk#-Mz;Xpq^qerA)ICqs|gwqdSS55J_@M89`aNCJw`YlL|yQT80^g*zIc&@Y5!H6F%YUmtjTm=WkEHJ2gPbz+95*!DG5<%*zX%WeoWhWSbkjKZT0T0+g%;rA)RjDDfMChgR0q48;}myW+U<FkMrMpL79I|khk0C{zqqu`01j)a{g_YyG5jj<y45qac^+)WXd>w0^Jdi$)LeDaEijJ(wUfT9BczX;|-hhX_IRa&<@x`$Kh_7uYQP9((SW~P1xIqh+uIH&ho!Dx5<_w`KKA}yO36^LA9XpA1bK*CwV3I@(0ezbgVPX8pNFKK~ZaAeGEF2b-?L(~%CN`^HAYr!O7iy1x$Ofb@HWjqR%aIg?3N<NW<dtVZ2VV#BxPo(_(<aem^31{aj6#yC<*f>7nZN!&BYIaS1^Bx&fAIS+WDd+@8c(dB(+n*FZ2geNCmuFe$q7un=ndHWEU1+vfQ?lBLwUts8Bbi18Zqx)n|GXmi3>f^EsvG@Dqp}#(q`G4370V?%N@<qI?|`Mrm)C+N7`cYcXE-w3w?*i@D0ZGZCq}tqDd|!fzlbYDka0>uHr}DeH~HwlU~GJMmXMa`PlgFY=x^A6b^D?y-mO`EycBVw9;vA1scg`wvU~4|b{&@POl3$rX6(S0acQ5?>ht61Q~>ER;t_^kw3+TSxON3Ll>`sFViXdHN6vJbSz(;6O0?J00I-J>tw7(WxX-limM(aK!W{Ca&h#tl*I^jZP=E|fzZH2h3VENYkAa+n9Ev2br_?dXTh=ldxBiAd*E2oCWsk}5AY_%Fet0R(VR$WL_mq+Li6jNvJ1?8z^42)RB|ndvGp)j~$b`+vWx5gAk|99|Zw%|O8R*x1fY|^PmbF!xJ-IXVVyULFMvP<J9wNkLjY##kE$|^=2qCGXuv~I$kv5ab^n0Anq|}7Z+gPFmRi4+{jz5;zKfuYU>9@Wp2#JB)FXS_2r%#`)%NmH)FjOuT{mOWVklA<a=)CBu_|$$_=(=Ucje65LRL*D!Oa2rhWl6x-nDcI!$34~)fO$Nq);LCKWLXoOr3Bl5cM*XYsCf9N1fD=7(k^N-Q*pW~z4iupJZq3rMW}m+@}R=5CJzy;CUXC9YpaM5dRA{?i9j>qSrLicB%axaDJisQ4P+pN{knz-(cY5QNDhXAsIGnZr+_9w(dI+&JS3V%3)+)w1y;LhV_7byBt})O$|b4-os{LENo=mOk(%*TTy#fy1o0Ie%5phMw}UM2c>)POFyB>N9-yM7-gR;wbU>6y`PW!R^0vA+*t0Hw@VZX$gqCoy{&HekLtLxtBjkYYB{&n`NHpt*l-S#=LJP=+#oZ`?26iyTjd?E)xB&bED(ooqyo3`IAAydO$~usod^)f2Nfiuy=v6q`yzWSS!R@K6=F&WpJ#N=&$?X^sy?1!tY6hH?A86Ykp%P$sA`x3{X%O~$!*ag=#`bj;YeSDlgAPuWs1Vwg3aBCJHfmHx?ATHU54??eB`(m}iJx-h5)<aqm7V+tIm1D>0p{8x`_j-Ex{(mbwVIu;;J#sTp}>Cz+8^k@z#EWyYtJs@t@cj@4WX0T|ISknEdMYIWyJ%=5j2zrh-R07tpOlqi7K52)*4c@Y_64~7KJ&GruPFx9o$iDK#@Ic=Ch89SMq@HhX1m%*I-mCnT1A1*B}^^pw7W^C$czzpvCd^dyZ|&nNI}DsMSCq{BAu$90`E#KMd5^$}skgnNm|Hy>Ye_N6wf9GcW&H2@F4d_V}Z*U%3!5T45nQpE2>7R(by?Swc7ZohbS~_Ri{!X<Ri68;{rwq}OUqAl=I+L0DSJQr7#L%?Lw7M;I%cV;bN>kn&b58`v#pSQ5~mfeaEp7@WT;wIfZ+HLUGO#xFb%Wg%GpldW<kh7n#JbX~V%YhrHxjVt2aDpvqcn-cl{@J$VOHNqDy4$Hro>&Yw|{FZYqV0Q5=q$=`tL&>o`^A5qApoK(XDgWi@wYq9f9)^X~LV?H3twKOpbA=(GSjH`mzIrSHAhffT2+`0w71-{xzerYE!3|};B7VUBV=LI#cEWU!qsQnG3NZYsG~y?kIhR(=E*1YoWpH1ZCm<7~WY8j~8U&%B9nCi!CG1vcQR@afH-Yqb1nFvE!HNjLYSf)a5^~$eASs(nKw745!m>8PCjSuTtWe$%QErX~9_ao#5E21YPpnTg;0I}7lj3;<M500n0O$(mj<b14{R5@w)0R+hH`KS@$9tcB!E{TkMl4nWa~mZ_(L*R!hk9vOA2h;An*=OpI^S>{5f*>+D4W-$KK2fkJ)_x2ZUSo4Sd=AF;Ms2)NB6(#6cy3zD0~R1UFFoH67=Cbj7h}zYcPQ#S4)%82L}p}V(4qWYhBA|#p@@!sqhP)L<LDD9*=q++@;OoOE?h}5>8Z(>Rw+gFXxppQL9zZl}4Q9UFnwRNxpsch5x<^1ksq4J-@?YCPK|Nu=-(!j&?~pw!|CZnQxPKvmMJXDIFUYZgXH87tPOk<Rc*cWsC+@)*1sU8C1AZK)<Wl0`r9=_sWh@H&GuI*{qA)DXUVRZHGM<dmT!!S9p9>h=3(QrZ#~cF>nV8nOGcB^MF<@-f|Pg;GU<sJ*#5?)@4tzNwx6cp%e4?p&lfC&rm>vR5T{&?b-wnhxXCdg+dnSD&|Kx8^uLTVsh`2Xc8Aobg>&PrBC(n&FX4nRmG>T>CV@jaG~IpNccu%pCI=BQ`AGo+m)ZbP8oQ!Fkc{8^ZKp}A@@@GQz%)NQ8yel&ISTJ3P-6wdFaaTv-{?+w*=EB`X5zhQbHU@-C9Eve29d!;~)xV%I*NWAWawd9-<()fU364%v$=%DEb#{Z>ppH|JgI#1oW?FFgkzJB2=>CEt*cI{|}ryBud9><Jfuy>2q{4Oas0e4g1F5&>f+h7I!n^p-CQ(hb2AX<%+b<=1FWfAO}tU%#8y-&6Sl++mmb8Ic71TtGWn<(-dL9S(C{iLR!1I`o`pZ;GvT~CD8M0a<)b1M7~>xprWLMzLE0niwR;g8g095aF*D^QwyzSAzLtDz~nKXn^hBNA0xTxw>KS+c?{Sdi6NJBFauV{+h1eAO9H1$;ow3d4&kORnzv!3Hes8tr2Vn{Ei%!Ktn_5nP@*~5iFEpuJ{S@!5uY5bEa6OdANwuy3M78sJ8T02?7N(W|3uYUY?0@aE5)q9%7rL~i_BAR7~(zlEQk&$+}WTHm2t3&B)P6_BC8`uRR*jL2rt7^3w|;w1+Hu6#CQvony`p?=WfFcu%_;>10bX#U4&-Eg1OxQNRE|3LeHc`Il#<is+BF!JI%oDgGW`Ca|Np36RHdBvy1nGXSw);Mim1r7jHurpW-r5X2YM1C=rQS1_^hJCb)^-im6u#JQy<)_*eK$wQO#lfr=iDaB~($Cq|+<Bjyd+G!gTdy(hT#t;Afo@c1GiDjfaFF=fI3LnY*^_s6X5$4a{P6;Lny5wWtuB@P%<B5CSd9#wtPMEzXP*kL46M^2NiP~$if1tbv^mB~Tub;$|Woz}R%vO!0Ex=g^fpcVd}Thz32+`zxP?{OtnflFQsC(^Dhl8;4Z1HN%;lAlebzv7Gvz8*y`4SzjHwr9kVnKR?}D@PB|4FiDAm*CS4Jqe1>aqr8N0?RyF6{}&1Oa`MAAO~ji*|{(aB58TRt#z;ew|o;ov+8jZy^6RV9MXc4AI@bRuA#*^25?w-uynnzw^YHxg~e!)xAp6;&aKp4K_ZiO$VyE^J}B}!&0%oFwB$g|?mLJ<WFYmK)0+%jrMPhNQ^z?zalgK-)QNO6MC9(MdiGH08kz`CohvUQM3Of~0Il^8X3N8HO)B-dr5qBf`rILMw5oYz?2WerZT-b*b7h|9vEgM5=kWi(AKJzv*IBg9h^1YD-uTUYlnE|k3dO-=!jrzGHJo~nNII31i-a5l!I;f)3z&F6W8<I>sFc?@m{B5Lh{*omuV#>2;Vg7mWZYDX71aEr*Aq$p*wpU&ATwrdvRSBdEij%I?I8g`<lQ)x3;MR8O)uaFBDAS(LE|wgdvx$+<#}UrBy88cku{UMX(JdpZK`dKQ@~m&Y_L64ID}9-Cm|9c_=S$hj*jr(Yr=QenW=5!pb9ypmS_<mXWf&>0ZMr~UIx_e)FlC#f`40_)+|b4LDT(KiWsKZBh86X&?^fOA!U4Vz_jzEEi1a7lB8t!09FZBZ?&c;0z<O`5{beF{AmlEf!uPCfep4hfNf!9`12^($jKgkzjLM|N#~F_05Qt29ao#{shQX`CVx;X;_N8{fzUw{No(NR+8Xd_|Bd2mX{-tB^fncBh-w^eHT|}%O|4qiNvhI&jv~wcO=jvmjRytKT0&j+v3%6G$k_u-X-u00{5@xu4As!rhtKgZ6EE!CBWpf8I`NIxzrJh?;x(oOmS&SUUHWq$MMZ(ojHO`0+@B)fz$upq#7C$GupdGH?)%o*HKj<Stev%AW5cvJiByUC69btt!0DWwZsN&d*i#P0h$m$L_q7?{8o=qW`pp}RJzb6gf7%*@tq##vOhe&*8~M5@2i!>ckhI4k8bbk*u>)*BMLMf|rGQ?8`}-FWTgBtb4Pakjb%c{Q9RLTb#VbDjV#A3Z%N+P`Q4h*8ah`+&J-X?U;V1dTdR><yGJblQkweiGwNG0pNe6cPPAy|c<5#9D%Oh1$$Lum*Avh}a?d{Ty^eDf+9hsj+@VKZhI?F5sj5gIKKyJ`y%fq9Ru_l)>|LhPuQ=#z+6>H_{k_7>+{YN%~I(74;j2ohOOO$If&q76-N=hhU+xVKKw0At#XH_L7TtYfb+?`BxHrEz#O@I%2#S8cU&Ykd}^BVIvMKblZ*kaQ!tC=JGM$X58<1yN;s}YM{`64!om1h(Mb~Ef0*_@npVUvA}(XS_+Umn-Y^Bfn<079n9H?+SCN;}G!SR6=sfi)%*_L@|{WK>8Z2T<IMJy1+3t@$sQ!Ikq2DXYHN5`6VS&15z~y<s_Nf?QgOI0`A>c%xqCh>zb={L!_=zK?mF>>U(ohFy?J*X05XEM1Y%9m}{X6Zt8pRO)UjdxAp;f2*AIu%h1=qjvS_{EbJ~;il{=1cQomDGQ>ze5ryut^_PCKjhzsq1;o$5N5^$ZwolFC{>^#bF*Xn*<f%pQW@3_nFnMWTB}+p-(~xuagqkjA9p-6NPSUV{W7P7B;p!Nr;mR8O_t{->|8y#4i@gmOOC{xqCMt%^=2iSLQ&yuRK8<KOK?Gne`)E_uwV!~V6h&<aRp2PVV$H~5LKOsIEGkNu?vNbqPfnGv2Fp}Qz2X}g};sZ=>JIN9?N(Ob8=D(y206dijr=_o1Xa+V@~vkQMpdXv|DiVzeOP<mA{q7s6B8MYc^OM8v)AKmQVXG;!-Z!?)gHxb1PNRlK>AVmsp1?{fHhKY+2olfR<+X<1F1sOpcutYXn5+438QCy`88&DSw{SNB)b!BD0l%e6QJGj<CpYZANRc3Vu3}X7Q<LXR5@0Q}XLm-4!_05dFsXm&xkn5!Ix>BJ|GRzk4>k8UC9g9F!C{K7Qte9;`zO(;YzHIg14?0^GSL5!Vh&5hni8jto_ipuv%OR9rA4Q<ynqEhRUUFSbmkZ+u@TM<>x|%q<ZMn*WMRKp3Fw)0u~q!L+3_MHD2Cb)PN*ASp1KTD12OBG!N;A2`meUle!@@$}A&HG2>-2?|Ld;0Rpzw6;MmxBn4TLg<Y7k@r@X$!ENMrH$jH-|)aldM#<+OoKSti5+I*b8Yfq4`(ysYEZO6Yi0}gX%HW8b|-o)Deu+(f^H9c;$u}TY_wsSy-=dQin>dhN1oWB^*pfF1A6f_y(0w8H8zIcVc?zanob7|9Op0X#85rc;9909r9s-R!e~X>PD_1e<M2kQ-Y9<;x#Qr_O)aM{0x79NZ2HD9EJfK7!F?#2I&c<GUI^1(ceH~I(iIyqOk>O=h#Sz<-PE{13;LIdn!`;A&y2B&&G@64C~W?_KkBFLxP8jyyoAaa=?%cK#kB62fFffoVZUXr<TpQll?=7(sYw9dHw-N$-~gOaM)lG?1>8r!AHJ|hOLTuqSPpOpZka)X=TmD>-3yLOts}=T_kgI%KWb^0t>Md>d{Bsi6^b(go|!;XuN-G#5O>E}Fpz)2Q*z5x?~;Va$q|e>*TEfhbKT;i9Bgt5#77~Zn<avw#*XUZb=9;vNvAy-0-b$t5Yg6uaLfHl;T%VEUzJ`!>w|WTKo>()=6)~(kpXJDAMqE6seWkQJZO|8%cya*OX-Jf02*yJ=pj>wB;BorS=e>J10(qYp<0|{MUDyv#j7ra%}%B67TsWCLydVxg5AI}Oc6nn(kHrF3gKFhI<xnN9QBqd?Rtrb!H60zA&fvDin+2$5MQ}?7g#-wD&T{kejjQH!h9B@imf1gBPJS~S>)rbBOwZ!;oWi%bW;O>+p)<?Q<{$<N$f;njievsoAuOX-aRyOf9Qq2tWd?S=c)J-vGoCHN~F+JfC=|=ydw2Hh_qoHu>IK322`+jBwU4!Z=^MI1cg}a$0#CT)E#zAB{(2znNCGQlahj?Y=3{$^@s7WEZ1R8d`-90zjSd{+}gs9SI-doGTBuG=0~j(aPc6ehLdz6>ZeaI#a4=SfJYVUiXS{9so~OBKLZCe_D=|~X_u%>{r!%Z{aRlu(oOsvR`hCXHhG3|cPwV`36F1khTj_3JV2Io-x6$YQ%d!sq@ZVl6pNUVP-Xl+epva0hPCxdY2;4)&w9ICe}@&*)7)PVZ9l$$>Z$J7bKSj!jZ`LPRNW)|mAD7u@U;^fbN`SKIC*L#FZXT5G~KI+hBfhcH2U*jN8gx<t#$iSq|}S`o2+ke>Xl^e;hWE9jv%-*tK33*RA6EQ*E&$hr;sQSQGm>Z!TZR;vS<*%bWM0|66pvIEkU4AxR&)B1FnGcYkkf$_Ac*LikTAV%v8RVxKA#bf#nb|S_ZFyR&TdHC=?C&Mtrg#MVjoxb?xSnx#`#&C1;!CyBA_H@dL1dOW>;&`0?wf@x(Ax5`*lDWD^``!G(q;EZg|3MGI>RhnpvoSh>e}Fq0w}t1b1mT0GC)ADqiS^ET{I%Z0IR#1<l~7@0bARZ!&(F<{l`$Zv+oJWI3+CH+<-lN!g1224Y)bV*}0A=toP<<Kr+4&<@AljT8%iBafSN6_Y8Ks@X+i?TXi7OgsUADT2xYS&g+Pc+xxX~U6c;_SMn<q=ws&u5PAj^>rf{@E)D{=ruwR$IKw5fGL%ssQ>CY-Nd6fN*UI?p8+c;LGq!U{~bPZ6puJwSzTBwL}fVlk>bjuY4`CG;)?50hU~WoGlxGAH;OLS&k)!&kSnGrf_jKTvNOE&L|N4UBMsCcCUI8U+|kEXEQ^<9hifKj<G&}5<^yB#5t0$lxc6W*xW`H$dQe&)UH@9_l*`ZWEKCOu{yln3ffa2H)2W)MCr$|1s-t;^pSnQ%3hUP8+O-v6meaaPqOK#hV|#k00#Rbd-5V;pu}drZHRV~C3$p@VWrUALiWAOYe{l|Ud5#3fp(gL;5aR3>ONL?y{NA2tOm(Ny#%>XiE#VqRr!hXdFug2ae7YIpz)(yRQfIVDYCk4PJq8YG3Twy<bIv~A5JUsfFS5>_ee+5V_EM+_}EXT&iir6F9>SvS}BUiRg;>el^G&hrKEuXJP2_wzJ!#+s84%x8q)agNCyep#f6H1CX#N}3p5vVM})O_qSXL9*c0NIV#Xd+Ogl;-IZda4Ds?k@eEllnYpi+-M>JF~goWZ>Gqdx$y@=oY2=g6K>ueo_D~qBAL-y*W6VU+(dsqY&gQ>TGm(8GZc(KH}mj7Xpn8KrM^`-~VwVZ${6i3f2NWh{(4>+a5_Zic+1tZWl{TM^{j*{vO#EilZ+pa<e>Rx-KoqR`M_aiM-N)`0>%{A4l_+S9;5VwX?v1;A^QfzZ<VXl#DawhIiylg={goE)l44Mbi<HVFmc*-PwWotY>mJG(xfY_dp!KEDKF}&iE#s2^kH0hc244H4G;VP?fGeICBeoiugqks@7w|mKv{#n820{{EI$p6gXgDZoODzotBJ$i6ZpVZQLg{w!TH;=amCypU9tS;$^%ZDFpL1e$RZgy(uFLoz*cDTHH?Iy(8eVAcAa#Uvb1(<zm-kt7Fcl)`Pstc-{h}6WpHSj@WR-#F$sfy6wNBFN)r|<SdSMZL^#Y#hfq_g-U=Q(s*Wftg}Gd|8$5oQgF>q08#MSQpF1nr%(PnbD<g(Mhl!a+S3DLSS(4%)Zn8}8BjbNPmk6-CuPhb`sv@~vJc^&U&98__Uju7APC2z?43Y)3PtwloHAd&=va(X-^8o$JP92&c{hWuriHh>UAhjYMS@E}%(%zx8c&z*!v8oG*ZMAjI`(7TG{y{D)j=G;Do1*UK~~Cc5(183aX5gE>Rulab^B@_oQh9@7N(mVLuU$P1xg`#u_5>3hBjETW^HOattrn?={D(UCBC4s{8=q#T7D%JN*nQ^`{T)~26e+Vw=cFRjC1Oy130Dw~%Dt7j3_09Ko7`In>!U^AgXxEmomsDE$B_FL)P!N|TBy#RV?sarKf_*O%l*?toCp!@nKu{ywD_&<nUfIpBwVG2kOopHz+bPY`lBP|K8O`L~Rc5IRKK;iRf+&hb@p?QV>Qsn;s)bAh^l1rD)tUM)&ev|4{=jni(SLe{eaJrl<(d)iMVo=Wl++Pnvvzl+f7~L>)0_G6g%!zo$1&%ySX%^m4eNWo&7;=N}Hj)n}=K<NMkx@^{(f}+4TxH#{oB}itZpQzbn3{!Oj<X_{ZK=+%dZ(4%V@^|N@BnN)LxR{P<QS?b&V6`fCkeW^1NMDhRZ}rM9-in+@nmAwMd`;}L;`1hkWQw=Y>J{-rp%K=#%Z5!ntJsIN~Wn^2=raf8O8Q6eJ8SHMO3fZO*%H#Q><6(AP0mXZ?VWpk;G(mFT*hOO6!MM8Xvnzn#2zWPgF=?E>10n3GOL}?6L1dH*7mwH|(N==SvN}cP$98!QP`UJr_$B4ZVn^AA{Sy(fafQ{+@V@ng|vwK+Z{O$pKUM$j!g84d6fGv8`=o{nY#Nl^V@dG%P--_0#G$?kR41_OzhMWM)$^>Raj~JzSXG^dD5YD0B%ezgkTO@QPO+vAsy10?27{Vjl^5>eI<MMrRqfEuWTesUr1q+gt9w5MBQHK8Tb3V7G?BwfZ1@<@v!$hjgcM8nQ^+25#?z=~$&${|DnIf^hXb52Bp8A$QUuY|*TE;#2J);by3e7F`xhdF>57QHgUV^qVb8P&m)yDVk+$&SBkT7_$=fZhz9s?BuX3bXeX7-&%{XZAs7h(ju@lK^?n+Lc_F0Xucz$e999OyD!l>CzH0PHI?(x=(HjQGuw~Paf)u&W|gu$-Jp+PHrK0P#^$$~d^fZQ&=cnX&X~4B4!P>XR%Ni*W=QYETn6*Xh`DJn1j8<#6dGxVAI`-C%G+jCKjNPz%XK+^p3PSgSj{d>m1e?(QjTy~*J9}HKR7)%&nS!!B2OROZqt2iyI854aOHRvTpjaCM*|;~{kXlxo?o=_?m3$_%1E1D*NO|+#==GCNV=(lflbKP23=~xQpcz_)KZ(5MF+7UFzh$`#KXfKe6mK(rBVH+^cf^YdOh}Be*daP?84Zn4h$PjU33(#r`XzgU8IhJk%|eP-@vq#i`1ENe$cjie*!bnJ8q(?sz&{!8MME0@N?K~vFcpG86DY!g#%2usMXrrPyg#w&Q@gAgi{oNbaEi}pr`{lj8rKZ4da3cWX?ev0S7aMX4*g3WUNZNN<+73)keQtjupDTK+$EsGDkX?dP-<%(ed6G`W_k+-*NpB8{Cd6#Gi$TxiRwfz_>O_33PEDfWkFQv?RAO&r%vgqk3nx<@J|_HhdlTCXCA<;~tb&E6ye;SZ{L|$qtuoEBa*L)7CC6xC!{sdwQD`j`cKapD2CI>Hu`H&Lcb7jzkH{49R2El&O7bU@TI6=$%Vh*c5e*Ft*U=F@#mdaK?^}Q(Yy^o6%^GY2Xjc;t4hapLuy{$MK6kWXNFh0f~2}3WxDf?a0(>dq{IHU^8sA^;XFVLO}|JGV}{xkcx5`N?(xOUL<*Mnc=IBA-;__QTDrtFLdSNx$?XazVLl~>%fn&_h+t_qRdy(Zn0eky+8AHoLl4!%@_4iIfPxGnYo&sUWlJkHBDQXhnKak_ma<y0$Mh!(%5leWRgz%XXAbgDD!D-0yEf`vp~AeP_mM2%t{Ndyc~~C%+v7oev%+rHXZP)G!+7z)cRYoBD;zLTsM<Vk)r%;<z#|B>RdTk8&FQ9-3qt4<PY+mKnlC0b~e(7s-B3d*^ugJGDHAsjzPV$6YrP-dPBdZ?w^8Cqtu1KCB)6mwgB2dcgy>TG_W-C*Bd^^mVrDpmt-Laqgnrd%T8(tTSN9~4H?&wB)0piRfDc05gH$NdZWjX>Zf!NaBp$)+|(7LY>J(?1evv|VphU$ZG_WE<Ss-ZU6ZRj&<_$s^1OBU?}wsl@?9bCvgyBai&zko?Q_ci_Ey1nGe#|qQ>OU!{=;foZUy7D{I}v1OP0tS3eyI8NkT^XYQLb1JWsV3XM??B><XHT`xXfq9iS$&h9Q1jiV=-vem5eCi9u~i_`9BR;S^&3(Yc=9;ldN|_$@Vyb$zgZs4oUdR%;J-PST#??%;h-En$&QS}l{PEn8j;iq#lb#{#8y1P}g&zx#S1O8m?3b&sLwsATFou&8|kVtc>}kF(|0Z(w-3tWa(Z9h17CMohy4^lj;*MP4c>M@DcHYI1vK?JXr5rqL}-xjA<7#Sc$I4tKN8W}XyjE_efx8Ng(X&{?FRCOV319fdaA2WZ^F>VQFNbPh@i-Uof?eOEh?bZ*{gzeT$sRb$CZwRDVF!W8GBx}rtdgRGLlH?l(XWjv{34XrFMtqhtuPS?Tn&lN1R@Jv0xAlR`Uh;(p+dn^Nz-JV#&dQP%7_Td0I&UqAQhfPdXdf+ob`W;4Max(p%?u&qeU1bhhQdyIh<&^D}*1>cj=ILJQs!+<_$>>)IRf8=14gwe|DZ6a6FcPvFO%Uu!yiJJ76MR)J$r2jry|wx>p)N4*a!@eSVWYn%{=A=2>kjm7)a1Ayg5W+z6$Z5MjkJ88|JTfYDeE{NBqV9AvLL4kNeR2x@1Co#YY(L=NcHWk&_75uQ5aOb0*iKy78^2PhQpX5SC&kG+0P*{X7WmNRwmo5!nJS*bOl}eE9^`1op1)Hz3FdaZkB!oGDa&e>57N7k{2T{donAO-at0)Dh#hDSQz*K{=THx*|Ah_tjN%k%;aHY=1p@C-=W~oiWbt8B8gICf^NtZTFFy|CP7<p)U4R<yM{S9n`CC@Q1BC4nDXW-?7u@*8=@fE@1IqhbSHTT{|O%jvxu5^TBSY^YF>NfSf?{sA1b<E;^_}|1A~P9?u6w*b%p)?q1(5Fg-v~V-mpa<vkn_HDe=V)8h;2%#YyR!>{)Jp)HRzaGvAF21I9i8oxW+<7+B=q?Afx<j@o$tfO~MQmC3cbG|#zFY@3X6x?=mhmBwM3PFy@^#0L>F5}#v20;19?cjfE3`)jl##?9I-$;b%8OUq6MOYn2(2D_E+fZ11oN~Y^k9;(1>|DZS<y7|B2g04SbUr>nb&wFd%E~R*bXbxuA#fNOWYwLO!I3RvIUR6SmlJ0Vc$`xePtkctJ>AROA(Z%5eaynATgJ^AMx>5iu&QPpp-dWqmN+)!YWBB;dBBQ~bDF(`}^}&fqd6FAUP8}XK%IaQ(>SvdFd$-!S%uS!g-=nya3*uNV^43_ywb$kuN7ilZafxc9h_xqd>(AP{3Z)=fXFadyhxjLY5cV%6Q>g1AL@m>SVE$at>|8I7NrLPn$QnIsE#k*T2hg%(fUpV3D<w4MO)v`q;TY^k8};AjL<poD0tYh=e+>qD*Jr4l;<5<r*F6rF;Ca+}a7?HDGw@6#uYj-|<!Ok#A6HA-SQHA+P>d4zG*LS?zF+vxYWq}9&W8BCb?I^6G{}v58of><e<VXI8R;T?!VaUZpleOSfyym8xteK4*CA$OMeMw_mJj^hf#&A#qV_=oDErbP<pL9jmKqQfr{n~nL2}_dubFSopvN{<Ht&3l@)j5GTRh3Qca@TArs*<>o&d;v1$=bE*U;E7`zTfXZifO7VUl#dPUWiRCm0Zd@=pO&6AXOFf(KR8b?ut{5SCYg7Qk_wj1x)b^J#rbf&hNV3O{ZAsWN{=m3Xv98|xw}^JlclKeNUZA{{VZldP$LaZ4u&uzedBX#h~<LSPL&FN?;eVRL)R4u4qETOPZVd+e1>A{O^M2`pbQi@xtvCywt>`Vmi%ws~MR;%w##6V$-%>V}aj3&82FwkOy?17UIYLCB4_(qX3%=@dhx){VgT?^2boZXQ=x#>L4w<gQDtu_c0@>L#eo2=N)Vl=5q~HMQ(O9wY+-IsA__O8QJ$WNSdBdSyF+!$5D1LK=6zF|DKqYr9F8uqzvgAA<O;33WkGXP2_wg2O?aEtA}Q(C`9?^j+CytqR45^1~()hM4df0nykw%y+72kUU9?4%Qoyk}Zr-{D(LA8ROLP!rrfZt{m%=nGj-k`$YsU)CuJPqZU6-hJo~cvQ-i;1wW@8HOX$r+7wx8S7LdG>c$Wx_9rh_E;H}>xiyi)@*2XDfmuD6$;%vE<N8uW0%3mze@e2>6f^%(rfbltYbb?X`_xVYxP{f-@3%>LXYz*}a+&P@jbEWV%OL_4YNrrL6_~{T@C^Ia1eo`RvZkbnPIAXkz=-pnH+n_T@mkXdiXl{Lbs)mcNrWyXKykS%*j|kNXtcncs*o+IFx>{>Zz0P3$gZ9E4WNw@q0;VNV<eLRHdng$w(-Pm#_)hm(>Jw=^2Sc7Tvr}22OEEgZt}jED{^?%UuhI9jWl17i#ZZ|VsAkWu6(B0$jFNt-x$~T4jWxRth}&_G_Vyr4`F9W<+vNKT;&|cH%K7{cy?$iGF#{l!O52bQXp&}2-S;!Nr;Uyh|4>r1$#KGhrK5tI}g~0U~coXDJ0lZ?$N%+X&1$>41=XY?yvH^)LlU|ApHYOLI3YIb~a@HhBo~7xZH0!M522e-z+D!6#Ce5^{dXZBD89;WHew1DB@klo5r4&Xjs8|8zE5(nFEzS58>(2m#qe_$a%A7&S!b8;V`^1&@~so=$FkB*onfM9d!N0I$7Ttu)_i`T@m$lym*<=FwkeU39bPQNdWAdRay)vr0Iu{eUw{JeSoAL)pmEBxuFuxFB5vFqu(Mg4CVrTPpc$XFsr-NvPTxDyt+XS(?6w9ATc4pHcNdf@SFz_Au4_kxFwSnl!oM$d=^B{rtnk~Xi~`OXIV!l7KK(Z9hFDyuUG+1<QfNSEsr+H#K;bg7M=(j!yM@3?V<72>NBfMOPsO!;>>Bib$RAifc|_XN1c2)dhz5%C9F_u%kcF0bQ*glvi5+|=Gne(W60e%{9U;5uX@x&UlE-k07U(|SQ%|oN@XOl-NYR!G<yQykl>FDTrW4m`i&0BGR8L6p?JsqbaV*RZ(Rb1#>a81ZRyIt;55nI9bLj0to3JeC|DTdv0$ky6D&RogBq>%5#i%bs?vxn(M+4=AnWdrkix4W3TM~gU^sux7Yu7o=VMlWRAwdd`<tDwr?1S(DL@_D1qH#-&@L5nu!se#SzrMS!j$dfJSskwxw~{u?g;hDO>ErLL*E{n{gIzyemx|hE{bneDu2xTse?$EjPOw&=FGS4Q^Y0<I18vJLW3qzHU&bV)G8mly!IyA*yg1_>8~mSqULC-y+_srhO_dKN!jp8U=7RzdVHbVn|y_I1}Y2?5}JL!i!}0B``dr)XeqD3r~kT#y$tffYIdGRA@G`_62Pt3*Nf4FQPTDxD=rQJuR6@Xvp8|-JTxqOjbsxk>fszSg&g#cgk0PY?^$8&7#1H{N44Xz{wnEZ*3Po%lFdE{?Vk-sZ}xI_B#~9tByzEQ;u!#mTK#!8MF3vOtcu(7uOmtI_!ysC6e2K5M1Fv;v-%lA_U22Cz^ja`)sG<rHg}wGpkK?J9t%PM!RYny6%S`IUEZfkOf441-G$D%?JEde7O6wytWh?I7Tvj_(<~*R4j=s=OX={<L3*M3C@KK{hc;h}sG&kL%I^kCT>{XID%Ipk8sLSr0FP$`A?=r6F|5QMBS=V#dLZ^VO7#wKuRg}F7|4|jeVW{WZaXcs<+4=8B=&aI-2Pvz3IS8A>KhgXL*lF|D1|cT`aKfp2XUIV0FlZy&nBbLA?P4Im$$k48F(gcDGTB3-Gy{_-nct%D4ena?1%{`Z?9PGd}A_ZO#%bt!vJ9OK-335RM;7Ym<;kG@;<@eDc+f<y#604foB&zF_%6#D<)xJdZU(R!qlDL7jKXi@i}FR3=d%|s5tuADNY6pW9EabJR9cDY#jwMXwc|Nj`KIbFjoQZG@abiqS8#LAu3yi2+N1#NW1zjp~?nTXLg{R3dxi;a>+1)nh(5a-V^OjidhHTPEzFfmGUi5-|ijJQG&=6n_<37uJ@Tc(r`4kXBu9~fI_qI(`8reiPysy@(6d|xA1T?%JO%G9zLK^{FO!(Gs3H3yo}23#fV)2Eny`bS4PD_<?PNB;ydgiKr}7p6C5KlAXj_bExiagInZB6Ot3AR>pII1Vm*T#*2OXpwe>GX$j@>6u{8wE{zl7YZCt)WU|BYj{V8Z$-%ex<ioxT(aiB_WwL`I++|MLaudstmp;4@2ezNYYjwo~$x3K(*xJ5Hl_ZdY2ni-T1)TG0tjcW);cnill7Z9zT_EzMF1*SwwkkMzJcEn2GD)N-+`CgRfOO5u4qy{@y_nJ-}hFf(JWZ7Mp080i_haDn3HagPtKe+<zmPL7u9Q_EI3FFw$$g@aNv_}bF=`PbEy+YZ|!GZ>9C?pdl>^6jHC79w#sVlnKpmlj(CHlTyQAqr8xV4>&a865Ha~jFd^dvoPgmZ=P6c{LfE&P#y{r7UPFB=p?(ziqv5zx1X!{g<cfnNf}Dfuu3@>1$mz#>A*trjCeubK((!#J^oH;cxY8c)2mzDkBKLWH^j4!~`ZTOG#w)<5qbDtzud5tr;JpwcX6Bawe2x~)pVkoq7Cw^I*W?2g*vg4!>LSJKPZieTN-;SWD<Lt4|fWd{=H0=SEH_XsNst9}yxh)AHIA4=mRjlJfxl!@)Re%N*?NTy_8TJFG$Mdi+o^&;Y8>9%OzX~@I9!E!+qgs+lPJ{1^(NQjNm3lJZ%yR@H%ll1ADm)>;l01F7_^iWCE54B1-k@R_iPCXDpP{f*rfP7|D2<T=@v_t@wC&PJ2mvy;`l$b^kRPOjGW#K}LB=f5NM*z;i;M|P0WgmKRQ%#*;qa+uoBt0vjB$+A8m>ZcaDD){w+jij`Z)r%<N4eO-7p3ux`YJ~`xi^CDk?5ymk?aD5S^+wI&=o!~ZJQ3jAg$9hqz%}SjN4h%U~EiiT8PlB!=m5*uZrudCm0S+mSbw8obNWHOfsdEQYI@m8*$?z)xuaE<2wN_0c-)e6gts7!6urt$26o=7>P#nS~{8aq7<e|-G#P`oG#R=S1yW&5r;@cM1#^STW)cD)oDW32_DSXKfhHkms?F$R*UMJex70xjO5q!S-%_8C>X^m=&`ltS_)rsm9;VZYGBQS7)6)<1_`4!PBf7O6YXW!C;IXiop{QnDU$V>o1Q*;Z%@+%<k;f&wM$Wpsw?K6RuoTg{)h!4m<1&Em&>11D8&RWaA)zS+OPVBho5O9%hiy4MyUC!+}WC^q}ZuU3X3wM($DaPp%EAoT}YxW$|6k{v%YM_y}#v$+ZBO2L6GM6|2BkuW_o<{X!!JMrsJpj=F96!Wn1qHmS<mKyHu-eKP%-KQIV~=CHqo#OtCGN%4*qLac)o12}(m()XP~z(zsM8D*sJ`vZczJb=P;(pk0#)hsd$y0CkA?U%!i0D&<Sr>Ock2D0Qo1RaES8xT3DxXyAaL4-5ePI<84{K+V(Q<|O0k4-%_%En(_SJF73(S$ZSu@78_PZe`if`C7}?yq@)`hQFx~Yun8!(;=IVYL@%E%Jnq&vfDkuSXoQnGKN?M5LWMAo4BdTahM2q^9HGIul!akDgC`TdB9B;WjD4G1J%@%dg9_0?dE-~)0Z#X!WLgBD!;7Irj)^!6$s?#eAYPLUCGZWEE5*ruehFKuIriD*rKf$`=&q&pL8dHXnP<I@;v?foIteO3gvaqIAsmuR!?WD_7^ksy_Qqi2L$sswX*FK4M_^*+%=zRu2yn&D94s@x~J5=xPSh+bSX=+BY&%Ht2rUo*uJ|`Zt0t^UAR*o1FYDqjd(^j5{zslWosc)2jZDvgo9>jA_|CzXvc&pAOe%wSdak01`&j~V13!Uk);nhU=Mn|I+G67SBMZ70iP}=OUU2UnVp04Kzd*V5Ga5|_-N;L&TG`p*My+(KnCt1<H1A524`yxdm(e8x6{^}QixwHkuCDF4jCOx00F>32oi+IkCo8%+OtfrRqkX8mag{JO$agt$JXfgf!81(3b~bOGObVoAOKQdK3Omz;zU&12onW>s1V4&5&3|C%AlqU66J|M9I!!UAG2lG{(qtx^D81@Wb#0)*=p-l)ai6M69OBOCgGt<LUlMWWQXHCcqf?0F(p)_A$3C4FHM@n<H3<0Xj4K(k&X@vpp}wDhr`Ytj^x2n5#ki#Oq~sga~{)!EGHdoJMn<94h-OQ&#z;**^V>v6>&J(EUADtDwOidh*YtZN)gPesL()~RY4<lgsG3Du(k%Lj=Q+HXh1@RCmc38NpNKprcRUsH%&4i=%AY*3Zi*F8knHzfiUwiWoAJS<hekLh&#ed;=WEvX@CW200AHh6)X&p0Xo1UzyrZRLIRTmECGba^C*i4!$RN0s3_ap?c?%<RKQ>ymA<+yMnv4@I_a<1Q_d1%9Ik3DVoP!y3=YOiV6UD?Hhk@IaBMbr57dbsT~NB78z~sKq4c+6Obo|QbQVf&r07u%Mi6EtBo7i33>qvpG|X~|N78ZB=`^+^Cbu@|>d%P70la8>G%8w<(x}T&nMhF-21cShlGfF%k~K{h(Sw({u;6$y7ZvHiS=`3rR_0a)+PF~a;c##!PR0fHrk;(L5QZ?-ZD&grQek!uX?Doi*yopOeu}Lh-=|B%yUy5>rM6O+S8j_?+K?{Z?)AOcFZnq_+C=+H+c!xjVsol>vR>`ok_=}QJ7SB7Sc0nYpO4PZ?g5W(th81eJ}U+U3DZCTAQ};gBO-}Ro`!KC`vED=5bo$TGV6x+PIE_nOnp3{>6IZj7=1TPkN<98SxD_Ga+s6a9aoArP#H{-$9CLrSe0($gw;ys4F0JE>A5wcL6QB1q7{>lfgFo$$34`rujdu9YS$#Rs8LzKOX-)9L5Sit9S<-JL9AlSs^8LnI~El0QA0tJ&_yj!uBPILXry1;>@xr6Sy`EpzC<W3(zE9lQ3zJh&-9CwVX{|<6_6+#Sa~ZnHkv++?NOhAd=+R7>DX7A#Uu(?y(y4K>WU9$?R<*4Oc<|(n#Z0b<8U`GNE$++$TEzkQ+TbYW!Vvq#;i1HI`|_H7sd-f4cV-au@?(eH21S>``fk5!7Fn83!DH}B5bcOc7^v<!R5&Paa)XrZxC%ggjf$%;c#N8N60?WdLYt-L@PP6;=o9(g!if!FF_z%wN2hCd4v|^*;b)J8N?*l{mEHbT55$x25_w2iy-##hZA`k9cdc)nr&z_q=Rq^{4FaVu?UQo09Yyu^p9DWH!(46`6h*Rrc;KiPSUt-oj(4XNDq|9qDK&Lk3*r0QZ{pk1?EKPEBb3{2B0JlOBKBL*86ktw{lS2gy)bXEV+$ZeK!cxVXThX$pc9zkGSZ78y%)-%Sptt&V0A~<Pn%!dZ{nj(2wG-)l6Wwo~}ERA6&W{R(=G-@Lc_Yup{<cl=FXopckuWItni;53+yHErhw2RQ?9RkN-3I6RhMOt6nm=T=LSWJ5004>svzWnvvg42hWNd6vYU0AxHV^YOCQ_<(6Fzz)u-k)%2&`{3FCEl$E!`+<n)1KZS5a#`hhn<Dnv4_yje!`Awfr%Wn;u$=ly*6e;{u+DjiO!`bx^t{GM1tOxq4)sEx=M?)fdFoMW=u^^X6?`?(gwXT!byTYbb?z8hvfr7H9tSq@FwsNH%n&k+HB(aHi5eS>Dha)~GhC{jCTJ*`^JXwS}3^zm_efxk?;v@nDg&Y~J;vSflUiz_8|4El0F!$@c)2t<HKjkY2%ZGZ1J$L|x8!&n9my_-zU-!&~?&$u-ARprmgoHl|<QHlSC9{;etmodHP(m2Q0YzUS<^#56aP-;>7jo`X;XH#}P4X-VyWzK7g{XK61z;hM978!AX0}Jp|0V862~4ZUQVu^zUXBP^ukr@#6?duGV^T;OK2v0aCBQVa<UtV-%a^b|Zg^Ed7Is%qNZ-W)fgA9~r*fJeAa0VAs;~jyPa~zGHhEs{yzMds(}q^S{Cf?}{h9-)vS)s(bkxx%<>>uZVbA4wS>}-Q$ySHPQ86x(7A#eXXx=3)*Yh7ZDoTFiUmh-Y$2(>dtm?J<wZn$*=Kn>vCf2fNJ<+ej(FX5(-Y#dhZPtndz29}7WT&$~IEP?GUs8B+Tz(*|3th!u^?|;+Mr=kMQO_!tgil67+Ywqn0PYl93>u)a>1EJO0Xdm3Mhf&hbjBz4Pv&uLE%XcAxxU7UE*;&jDO{nO!F&6b2pqH1=|LqVSRSLr)wq!ntaR4(mqnmkDo*;?ou;Q$)sYwsvW?d1_511VB?Ed|>nqzwk?XEE&GNOCTWh*EkWpeFfh$6&z^Io*GR#YBge%2n%611PJwujV?-(g3NGBSA;e#d*A!Rof>RYN6wja7&#$Y}+$UPaSc&wd1e^n}$hXMm7@bXF=ij!V#*D(4IGX%ceLs0s>r$&yHI}3Iw)1PNWIkdacg#k~AOT=QE#8r6I{OwMM^9%dbQA{j-Eo-(GUSeNr{!phXbo>_fQIJC>a?$r3Kp)J@z|U#ajQgv!Qiljk+|+6ez^zW1UWxUy|EcxVeG0rVVeA<y7KrM*>xsJU8T^NJoa!`TF=}F%fo9Y*^$w~qA>1x3((whmAN1vmY2fSZgFTdsAW#&AE*>dYro1!waf8La>*kMZ*pdJaTxF!OMWfcsGVb*d%Q>ZTX`uP8FxALIkNeTVnjk7KPK{=`c4u<qfgpl4|KZu*oo_+P|L7986d&^(+;(Cmq(<f?+($o^9xBPOX_(@pMr<*9mWM2_EpGo;A;ul|OpUC0O1Nn=EMze(@j|hJZ<^X{cca*^V=;=qVxm1bi>XGd4?oi>B<@B={PvSPi2@ZY1Jbd8ojJwkonhNd=JRlzO=LC%T(VX2*h@Y@fAKdIJ&acG=bMZa{4DBkD9UGtzX!Mu5-w6xylME+67__WXeK_+Vyp_}I7k)Gj;eTZ;ME*bd^u(4{6qcidfP45y#AG)-E!Ls3CKPes28OY=o_j3NMZOh+;=4I<k>K4t072ME#=4!A@P*%Cv1ddt9PtL4hI0jhzY=7>O`UVOtj}fhH&A?Rmv5#Km;s{mOP%mp-76+C9&hU-`LZXScKXq0X-x|biCEYx&2KIR!?PI=j<fmK~;CBDD0OJx!g=0IMs_u8}lpJ#nI>)hdU4mi|?4g5*z<8d}ZVcl|(2Cr^S;@FMGj59IFC}{XuHddX6>i{RF{B1;7dv<8=??=pZtyFczy84shn-Z5B#+Km!~-ns5j<qAwq9cF|;r$8kv`uj~~6e#>a3L?@Dsg9KWv0{{_M0*>^x?0vwW#)f``#vYtE6>7;2e_8ZjB~J<>jalrTnFO+Bc@wm}F3-M`j8IZhRtu8K=T05X8w;UB+ijP)n}@m4vAWQ0ufIJ2xX$BEMs$401@cjFRT8~BI$$RWffixa{t)RxgQjKsqH-tfRweRRIpQ6DMI;~tS3ZK!4-x1uvNE|9FW_6RO3YQOJQsBCL8G??ph$H?361frtT;9_P<Y>!TB!y+RRaYr5HT2pxC-e#CEBvYN&UF^c>$CCw>$&4YKj#Nf=nX}t<;$cm2~UdkSzMrSp`Wnofsw8+K$5G2oylYIfNZF9i@^itKiGQR#rU*_A0B=D&B&!3WYDj$tnn-Rk&5HLYrnhwQ402=1!}KB(-Ww|EN|-f8qem1=XH;m6+O>Gvf!?pttvfv69+vr+H#kBz<2Zy$Da$*xMMPtg`*bKqY&b8yEbMha1tpU~RwWjsL&Mis7@A!{IVYpap&t0W>N~L=HnbFU93LShAxN<n`F|X<Ab<{#La+@(nc}QKUz4i%^Uk*ez}#ZP>7A$V0kGOf$(HK}lyWtLTWiZiadfi<c|)LewyLL!;%KP@xLQ&xEF=C5L$MxCwAd?R6eo==DtI#N0mxXN~V}oUUGDH=l{MQ0@-=xLiGa97BXMhK6|myz2Huewf9mI%xO@XRv_@Ez{)5b{`!TQFt+w<Y#|khuKM;<p{X<a%(&7g{0682;A1f2|CLY`d>;D2I)heG@@CO0q??1&Act&ALzox_a<@+fJ#&G$liuZk}qk^83WR_wgmA9+6?{|_t$9c(_I>`yy;O>_htXEP!M{q&D2K$>XRJX)Vg5DqgeWc#>oAFfbw#sY1Q^TJRv+0=ceSsw#<2M6sL9YLedCo2<3CIH}l?0yYOP++SR|Tz*s`_OFa~KqmY1m4$vwoIH{Cm^sXBew#7X|=BM&V7sy<98^mf}Fefc5^$U}u<;Y6;bc_hk_I!lQ8j&Enw}SwlQvMr}x?NieNZZA2FK*xp5=|z_5->o$i1_Sq57sisX@l`+L6(uyJuxn!w<ew4(fUPbsMIe+?so-Go{lyhS-WGh2qruIvWurYmg?~St>k2;>5DCyd&wxy1g*CP11PkIB?)=-f%#c^RUs0>NbB-XWp}u<c|56gd-a(`PgOJGAH;E&ILDST9LI#X2O6IK#PMKdP9C7x*=fiyBxI+5QSU*x1zVPATO<)eX_8Oc@0wA9<kdEWqo@1tNLPa7$s@JRq3>ttMaaD6Hv<PUGM?xtSnvE+i*_x;K6NsKTc-i2iOR;8Y6?Ybc5sAK)Shz{jUs0ev@|$t%ZgOqKJkbg^a$WLk3S$Sam$^Mhqopgeh_=OOW+4FcmYw1y~?sL^7bt@OU-uQ#X|R|kRC4W{_A71aHX&n-t0Py(v6=oMdCDgY*}BoF!!V<wU-3`#LOZqlDYlp!HHC=P`m|_C&$YLvjA|h5Qwa-4#<SUF#mv@Je(Q^Fl!g5vG_;eJ?gF5VL?48j32n0J~K%)xN3|X8)Ttz2RD{+qOz?fz2}u2{V*ieHUUMRiBUeZan=_Wkc{Guq^0xCk+WJ*QdI+BycvywUI54EwvBz`|6GFq7GB!1+7B6oBR8VXR_l)9A20ttir>8VLjY#A0tbFF(0k;cdOQ`K#4-#qy_h^CAqm9SRx>k!_F8Smd?Ey^dPi2R$F@TgCvq?0as$z_CNyM(|0I->+R+0u0_!Jmm&=jBo)Ufbr_FCoa<I8~*{b#d@Eql?dy3G(%5u)#3yQ2yy$MSeuMfyS6Tg%REI(Z^Y7W%UX#~3lX^=aQp?-QNdt32VFBuCmTTaAYvzge3N*)OlZe*TEZjU%j%?h)p|IhrXfsZ^YqL}9zp6Q(LwIFx66j2PFxj^I`W8I)75n^bAaOjDWwFC=sRwlKbyJJYSC2(oh0k@o$76L%K(G`wXb9$PO5a_lLx+|1lOHwqI4SG$f86x8z=EXl-PxT8KtA#Fl8Y%Mx(~NBMYAN73{|s0UD$(}m%|>eiZYHY-7^m*me9^IU3Z<_=unSProxnd*L3=qt$S_i5wI8dS097zoVO{4-#V`y;w<BoMvZ7paoGeBNyT}iMO|tkt)<ym6E(d2X5}{6NrPV!)n%v5T(s+i$jMyZa4FHi1h3OI)xc##I+R#D_jWl+2X2B0_%Eps3G23;LOzU||C)jRN*{cV_=^J1!t5F!7+lz#v{I%*{+L-`Z!~rlVTQ&Ez&4UMQAV@~C+m*+D@LohLA01Jzz6K5zYygqWjJ_~cM~<~Gt4>@YWzLI&2&72ewpNId{wNoUEwb85)Cl4bv(kxAL&%Khh%|7Xe%2X8K-ZOE)csk7oPOg0R9prK&fv}d0R^X`Qd>22FnBX=bLPf~ByM3KRWQTF2~K$FVXz)qLce24r`QJRVsRO}XZYd)r_AOAL0SA@Kep7{(zNPotdH;uQO;y55f{CxoT^#|v8{PA#FL;ErGn-kCH+isO7oCmKawb=UGLvQgyx_~-6Z1&Ru`;H>cO^zVDK?h{f7~04HhfhH%CGiCrZj`3#2@A{If1nN+%_%C+cro&wCst)x3;9>-ld;sIa>z9)mF6DhB`Gx?TokMC}AcpclebXP}5w!Vo0<q3Z;@HUSsKpCs0d<ItZ1SWp$%`B0VEVg++;bIAAJc*fs4oJJnJ^9YWAi63BlRoy(Yxs_1Qv@Zprpy$<n(Y6Dt^`t<aKe04*BD-Q+7UOX|yEWwyFjw2{4H+ZhLS<J=yp)kOUx6g;@+nURZK|v2l?qmDbj6jxqIO_3S27A~dnI(DtOH4fyj27Lz)pj~2B-zq1Q5T8gFAfi<ym#rqkybqFVa>214qcnEFMU2yNY7m@#!YhA&Sc)X6!zczp?6|Q+=+Q5i>F|E9xqwwo;ZzAyeKz@oso7DNGPW<2vz8hhP}nN$%9T`Aq`Zy2AoCW;&5M-{@+m>`$^^LjVXqB0^qwI=O5xB0o$FC|fy`ZWk$+#m6~5s`Z~N`WH~Ggk!&{E(iJy8W5AMUo#HQGRh><+J(~5>34OVYh7AMq`iz}IN>cbq|>>vgeg~}jFvIUx)PwmQ$GGjP7X-lBWqrBM(>6Vlu;0h1fK}UnHR|9`%N4E?1%SM$Wg4HW@O<QvRH*=d@~>D9>{V&0NZ^UaEgt+scybL`FIoCoSx3%c@gAk83K(c?I7b<(gFtmG4t8!T^sT7ssW5@OGA5CCFcF2xcl2Fss}!yVliQkQSwMQu+EW8o-w)Spx=QI`*APlEPhH&BDjm$>?I)UmHY^NtaMwUc32R%SYi7DT7M^38k++rZ_!IG%f(GuOmIK+6<Zx>BBRQx2*DXtWW`TtEGTG6M92k#z|^uZXl{drG9F&vExv^<`LhABcBKO~$asn{Cus1lUV^VZzAmwc;z%m@yk2Q$eoU<ts7g{r>a9D)8vI)gv*-E(6(qzo9If5Sd(p)Ze&?y8S?I0V0Rww|1)i(p6eOXV9*E$hfZz&<7c0ny0oxwf<`-@V5*!o^qb5Ns-c5ms;;MB`POWbX>;Uqs1l#;h2IwX-!|H+=D%?<dV}|cHqg!Nl;vbX&MfdtQ_^{ty_FJZE(xSE?)VRVs!-#<Dm_}I=x7Z$u4jIpZuN{l<(z?zG40uq}8F$qBLJZPDbAn>1`3GkvUq=JhGy&Pb+6C1qg#iXcdy%}j0f|DERh&`gG&^zU>cYevDa{qI<9vWL0B8YKG?b2nEz7+f4Z4{JVt%2rQr2)=-QW<Atl2}0;B%30iVJMe69-HlrD43EdgQJ%WeuD~ysctACI8X}@}!N7hVV2INN44HvA_@&(Y~k7?5(NoE8+F`*yA{?@<4o=CG^8GfKqOc=2}poX3sZ{y}KXy@LUO>l%ByK;Y=XFCfP^sq6XMRll3;>{mKVJh1$jD#V44ip5q$)IL{x}7^yt6%SD3B4Q}hTCUuEUt_O2<)WCn1oWoTofOn^{h`=B#5VI-$KO6!n99o(*=sUpu&JsyK2&+zZnhXEB?zBcPpax1M8KL5x0u!v*m#M!OC~s4UJmeMqVEIQ6#xQbFetj>V-U;hvyYtqJ9aF8aLjuu0W_NeceD7>|2KjE+iZAu{zchFyKE@9gyb0S3<EangKp0XKT$(y!m5E>1)M`qpzMhkTmCrhBFlg8;#z9$8-%dNV3hG3GlAX}}s9ROwqjhP07`?R8!V1PcG{(n8CvdLu<ERqQshu+l-b!x#t<WIsJKK28tgaG9R8an1)MV1(<U45ntg{i$c?OOZKuLXGNz}#cr0wIwgAS#>=;(qfAn>BSDI`PCm1%QQV4d3$KOrd8zVu5}L1nz=$fLhuR|@w}*L@&D1B-w92GU775Cg*4q3-M>*L_`qCm7|50`D&m&0_rje?W1-;=-I!jF-}&jl@UC194qB^C~x>Tdt0ODCpJftg_G9r;B4;F8V`}^bU#6IN1(~SE26WLk%Kqy8fFxP3h6SspR|Y{b?f0oS3a&@>%Ty;2;i!1&JmFOXg&Z8I%p$VpZ#xbMNs=#>&kmk74LS)a}gj@8f5OKE!HGLo{gZyFk2s=ZLS*K4bkrk3)3oGZ8qdBesOn{bZAIk#YSN>^QluF0lW1`f~kC&4Y*lR6RIUnX6#3Xpx57(L%MxE{e!}M{2!ADP)BiX}dKPJW^hS=E|f>C@{jNzS#*b+YGEyJQ?HCFs!UP38SP~ZGC$LHz->a#@X5>f;E8g+<bRMM%N7o3@YoJ3=gOnIJv^eBy+MahJ)IOr#VHX-{e=D9fJX`j_v^SjR`6WJv(>x#5=nW`9Iiu;QQ8*ZfLaR@AL<ea37@dVcJ~B?6T~4Kui6to^7UAw5M0PughN{UzxpgB8q#@v6E|!TltTQ5+ryq=mFGySO!9x61{DN`dKr0ZBQDcS$_uNSa(?9WpfqIZQH>Y&{ZLV0m$_ccYQ2XW#-|2{z<3w07S;*<s}#SmtG|CuO`N?WhVE2H%SENmbWNg7#X?MbWFXOrThTuY2?MKRU(7@knf@*M^hh^hi&ren}?<;v{G{s+da}mA)Oq!navkT2qe!Z{EuPV$~K;zAAoftd()f%EUBty<QrTyKOoXRNRlLiZ$6wnj6^~0F4!0>kl&Iag~baW!U=tIbj`hHwU*t*nG(s#ysxG$>xT(L>~DY#mL^sD9*_M>{%dxo8N4Z!!+Qjto@{xM3830c!Q2iT)bTm4GrR2$J&5(S?p1!eLI3IEAgF8DyPL?J-_Gx<tOJoHp-$BYb;|LNpwTnv!~<P4cillBqL+lo=GDB+K9rLMS~@%8v31Tird))#IZch!g-gs2@CKrz3dtkt*^M3u99n4hYfuzNVdF+m*!2;7-h)mw|D0%#bWJ>UNow+TcPcv-R6gEz=%$1+iQD1~k#7|&LK>at;MzEqVUVX?pFHzdu#kFykYRQdZ8(Jo@<<RMMmSsFpP+x&ugn-QF4yfC>s`a83GZ?<{;WxE8HXt`x6oOXa%Z|HGi$DFpI>$=G-eMCd_dHpO{41c>k3h5G68XUo-+4z`Vn2YaB4k)2$OYy@(h&o5vNxDzOi6iZ<%=^l9djtSdrn(_|k4%Ux!|)3h4~j?U&=$oHFv)egw-zI7=^Bi3;QoLA0{eL6@DZZ4MO&fgvCDhH>m227B@G;;oKym&t((!GVl5FqSyglta>q-sRPYeAcYIf*R$ub<756=^Lsx{hME^bsgetgQHGqG*pIPO{&^IzPH-Tn>R`pcxgUPmm}|jBYEcp&IRd4tZwTkG3(o8=w{yU(T82D<S(VSNGrwPUN?23*bGnk?H^m1s;b(n`}Vbjrr8X#)HvXKFwTFVR;jLdnTs~hpKs=K1Dz=KTCk~1T12K9i4gDrHK0+pht7pw|2CrSesF4)sLe@T)5AzUVj6+7wl~zyjPlAzEGQ(DQM6pRA#HQQV%|%VIv~Y@7C;%pWCt(51bBqn&1i{dX=!_k+gu;kN^wdCYb^?O$#C|&i~+j8#u@GYth`q!fVM4SR9I;MburZRVEFJCsu?t0s)kHwj^hdGi;hZ$4Z8`5;&zAW<S6J#)e#<kuD)MF7tF7#hgjSjqR#n9Xz#AW=w`aQZjhmeqR^R_gA4mwF6H>UkJIKvA7*pGB_amc4k=cE#W@tD&Cg)e2W(6zEhePegdYgMW1bF)zl9Fbz&#(*7dk7C!daf3t_&TmBom&|Y6iAEq9Zh(`c(U=A;(JqNFy3X8Yr?CrM3HzmXQN&4J5@W8}=ELVg9MFrI+j2#UxNPv>Q38G@3Ng0tQDjw1v1Na|M%XNoyi#@$tfwCSJ-MO=b<8db4u?R_e!uJW69C0g=T;w27<et}==}U2=hk1^%i~J~nb;R&kq|^k*RHnfq+IDsm!!7m${eI5A^Y-PW|;sHP<c*I|3ao=FCDSd^UluPNNyf-Nv>_U05q>NeQ~01;R?6Sg5<qkOh%juINB_D%QYXKYH3gwRwntk5SzK*JQDpdhh1QTkH@bD>6YypnNkKIZ=9a&~<a^=et$31&rkEYrnj2CNkWn52|#(o(^9Q#wc1Q6PiJRs$Q$jy<|Teatmc@`Bvhd?h$L5eKo*E%eNrjXmJ|XBg<8x&<B@%b#N44{jtd0wOSIcob!8*8S7zF0-%gq1$cEh=^-gF$;U``Ehf|Qo3_?-3eN_JWlOxun%XsAcq(g1x_uv#r{+SvdYFJj)S=;OU}RAT;4Obx^_*tXga0e&Z43pBLhXbmz|6+BFZ%WAw)_aQQ+vo`5@g4f$rBY2P^7_+%4=8`N68pY=YE;LjDd(`|js<P#j)wRo&w4u#p`F3-i+<+^)t+cvb2z#abYof4d1^!LbCLIEz)+e|d{QM~2v%$67`!oN8zW$)E~i&ng`<h!_p-l96+HIN3*MJJ}FlJ55%C&T6~>zd#k)UJ3C*Oxbs?jX*9B+0ZuX*`Z3Nk!n#L%gVjD1$4jaI4L=#02<h1a8KZ85au>aa6~9z(N(U*VP9D2s$#v{=_8q&U@65!HDQes-?nHU_*vVdni6MmYv_(8{Q=WZG0S4tCEufPbBw1;B2Ts+!U9I*cS+dGI-*akP1*UPfVuur768k;WwQ}Sr+O!%H(DO9b*pkh$xcl6uhKe*-{?HW^SUbl>cXuII5y7?Y|{=bYJkxHSb(*`dA^%wI8?4?V8<UKGeMR|lu!oasmw@jL{Rwtrw%<Aod`nSrx$7k&#a&L_vov39ogwS`2n4a7#Aq&eM+qNs$MXRENzJ?IPn^->5RQcd8UqV16&w8Zh{Sco48bF`Qi)Z4Hd)Nwy9pmP>WQc(Pp40p`Rmvp4A?-q?`;1hg?h=iCe0ESt{x?h|qHwaOoA4Uu#R=!&~B@WC!hgbHLtSpU|c(cbuqQ{Ki0w-1;j9<=hZ3lIw8@@#5XMV#=m;A}^y1tH-J5&Q}@uu&1^KiH{T#n!$<;Er~(GDhK!#&SQL!Ey#NNC^eV$FXFx%gB6ydmIc5m<1b2k&BAD0<d3aBnDJ>PnDT|MN_XQWFx^|A8zYh4_na+o-jM1+g2iP{#Qtdu-j(z1PHO7UF**xrFc*l`&2D9pv%0hcjFaX*4XO(l1xR_-1F;c^R21DljR$B6jAf<zrQTSpl7Ru|>l#?r?K#_v>1P=AI(!rljS~=%j0uz89vzm60FP)f84G`g533mFm;=2$Op+@Qe8Lj26tZG#VmRF+{mL+B)&_p3nO>%JaY_Fr^MPat>yE72LiwWHt`mWPyt9+Pjghc|;0&xPlHM~^zsR#ugFP?*Q+ZjorOv337VLCZmA_$!CQ`sQ<JTUW`}qN>9K^o{$t>eeWmZ6$AX`<Z#B)_bsxD4m;78uZoXXtYNo(MvrrJ?95Y`m^4nUtuv;}H1`?LoLF{a*e7bHw<;yST7{%f3ZWgKXz*H-JAc2aRzY_uM9R^}*YRU=S~CSE8V$`#<<^>^^h9PqK&Tx9X0{=fg=!MZY+5-NKMgBU@Z4FC+6Fafyg(u$RNM=QA7*c4X)=Ax=9TyW)hSE2YzWMf{*f45Mp<c)@wU#rw;Fr=WtL;ZM^0xXG^nj*K{QA!`$em{sVhYH$LAUf}b+pWQ0KJ0OKo5e>c!O!)KXD)t3J*1?uJa5nEfFdTKMUGW=W2S!W*&<lr5gh!>5D{VD&+N20%1|35q5CvvUj@>7(Ro3KFIe&MTtP`0fxkR5Uk2Uld<R@4|1g!Ivm6P~HD#n=a>5alS%+45Ui)(cwl8OU?TzJ@ihBR+3UJoT?qSFZfyl4t?4;{bT?&PwE$q18i};M$Vg=6?btrDwhP7jr@Ika14{}@Bpk14f(+PFqtfScz=7>NEp6Y6Ru*Nxf235Wyc^k^M%<mvz4>?>4w5144P6V8ch<#QEe8+@)yTFFESELHVyM-|{R!_itQ)<Q*<`MV65Tjpf=PbB^0@K`16WkY^v*WxGK^u_&F6J(Ps7k#Azp9{02^4Is%xi%mRWLQE9Q>Y7yW^^>q21wv73*l;1bGIBw|UEXWXHNrfDF|oU8fcr3l@%w-(<kLXJN0Q*cHYilEKa)xucV0=OO<S)dEgALVr%kxIv1Y)1I=(?i{~1swWka$$p)fumSQ9%vhFzYN52-$b76APo)HH_)iKdm<PCRUgUB7`9ezY+J5?x=}#ZGmmq#KFsT?Q+WBYG4`Gu+`&IJx+mI9utqGM!U}Joy!cO9Y%mG{oPq;DwYMTu|AMD7w6PxYZV1kh(_|yEDn81ql_653hip6V{0rzk7P?~-0+Gg#uJ%F{=4Ha*2Ndgc^`)Dy+BW!n7ey85Pi_+Sx_yT!6yoLWws4AL~ek**#%48RzuZOD=4S<~G-yFhqfz$t#f;6XAZp?Ddh(~cVfH_ep=b{6Yo7yu!B<EDWbkSEL87`2v+2aY2^(-yQ^n&KHMZYNe9luuAncG0|c&+4Hch^T3-;fObfVWVOj&)H{jQCne{VpWY%HAJwzb>fjrHWZo4B$zHXVDqJ80Y|q5lk&zFyF-v{&mrZ<^Lw;N><YF=Ygo0i0UWhs7087l7W++0NS1BBeAquRFI6cD=^T-!C2+#-vD76_uw^~X34)M$_E_5Ahli4^XeqcOIRQls^TQuFZ3s$wy1e4ydf^yRG9iwNQ*hwAZrp!`EKpcq8{ebo351FE*6d5{j1+7q?g?<5|u^!Wcj<_vk&)G3Q?bxaq}bz*GHC!yH=Eo{H2o=5<D%ID9Cz~b6&XfkWA;>pytO7erIIV!Fd(3JPCSTnjD){)pb@5e|*IFmXAnIMr4_Kd7$0yV*%mZ=Hp~OeNi%nC=Qf?k3G7#DHmVUK4z)pAQPbZu?IcK0&t<)LIE&1O$Y$_M#awnP8@(>00RdwPh)v1fU3_`_y#=vdyG$zrJacKOElF#+vbPUGS%a?1MlOf{?!4Bb<d;$fAc>si}h(7{i&~2nR-yYauWm6Z7hH;?q_q^PCn$mO!o)Anz09E_R_QSo`y^T6ex4GN;D{BwaA`Qim-rUnb20ReH!!$C|T;BZ{mXKC}#&0O7sxy*>X$p2L14E9N-biwNzJ11~H_^=vi2_!+F|N8jB2(vq){n2E-Q1qCOkQ6*A@)7Yb;Kh|$;0T`97(!-m?*BbMrC=oK@6KfDah)s^QPQF7Et`+UP@UVG;sZ1G;YOfzll5K2&@1HXKaqF6+86P)p>^N+w4W8zFetbOG!Nb$Vh<nzTr5860IJ;W7cJ1UwmAnHYAmA+&EN;!ZM8k3u@g0$a=LT6cd^3HXO*CF$3D?55^wJX*z?cGXs+Ejr0F8pf_lGr?@$*!a(35Y5ANCl;B^e3)BW($yDNQRXQLO@j}kNQ8V_Lu{Q10Z64fPG-iY)%XHRnKO-LVzETB_30>JEw0b8<}3*{Ic5T!rAvid2W?n2ok`J?)m;%+RBHb!zRJ(5=RIY=e+1J4AP?Vl7l>50czQNB|i{rY&rly5dh!{z0AhPx?tf%mGPH>0ssIM@{G>TNVB#^>y3#ogZRDFlsxAkQ%WhNlmxrNsCTph0DvmE0UrWA0!jjVo%`SH>JzJk;kh>Rtl9sp4Us<^eKS8yK0r39@l0G7$H8gRYTdr7%>1{{?mkn0b9ZDk8ae51Qe}ZUl_x?352!Ou^W47gy4}0C=1sYgkTf3-=u_oxa5deYi3}B4dzS3ao1N*L!X62Uc|8&p6(%P6l%;1k<|($%XYAbI*br@3$L)a%Q>|9s{Lb!;zuum!Q|s%8uD5Pzb*hU@F2BW_d;Q(A`<plBK5hIL(!WX|&qZ}{Dl9yiw5;Zb$E~$jw%yIg*-}SDo_JA7e54NNlgaRCE*C`v$GWTw&&Og}NsT7+nP!dUHBIMU&1c5Hw+!r|Pz7(5wxoasR>z89$|fdi;)H#yFsvN5BI@@hW1=cHQ}4(2PjyH9%x(SbKlwYiw#@W@cD&BKMHwMBQD-!gdoY)U)Entk0##@(4@KL{ef877_wM`S=C9b<t$Ez;TkFi@|F)IY8g|ZZx~kcIKD8?I=~mKbJ~?%^#YW@NK%mIzbW82Vo!Q@vyY7pv?PqIy<Y(<h{C>?mUjI#PoUHqbvC#S58Eg7Jg%JxI$_Lg*>gzA0n-&x?;kl}d3IpO`E)PW_qPP(!Ue)AmoS!%8;%8&`cRcU5pLngQzpH**^`4eHcj`V=pH!z;%<)8VFl@>O+n$mgt~6$2&!H5#eFpY7p@_Ls>=}bJ7#q;Vg|wVTsRD5_4O9dQk3@BWtcw=kOO+*YajFfdvy0~yR_3xm6r7Id0#y~S?HBVKg?$6aB4a_YI1^Qbhk0+)7V4@wW~Y=gG$2jKBLTsK$#tHXVKX-H6mjvd_^rKxY4`~x3Twim)1Xn-9D5}U&y~T1OrrZuie0kXh7`M&NFjv)NCU+zlu{!mx)f3>)5MBWOes;O`phPK;wNjmhYUd@ft`r|xQ+EqHkdgT9|@Cpxjwwk{MMLR+c~drSQrVNoQMoSVJj3I_+MQ28=gKus6ASHLb8VJ$d2upfY;ez9yC<&`nIN=|HsU!GPk2cG(r22u_aF?gPA$p)@H@;UdH9$eiD?MRH`zn3G1q`NX=+44TH^(JH0pi5g&vp99Vmu{jK4)7544*vRjoCb;AOul6e2BX?D8wdfsjO9jB;*pry<DN;S>m>Ehe=*Y`MYU44)FU1cLg>O@GIPKA+CO|;8qHf+4^-o7L`Y=CoB8Lrv}Gg~uN+21O*|3rUnA|DhsGEKqRRG0PM+OMCz-&`SN(i%izMOYZbpkgp}v+*^tbJ;7+b@iUxoR#f%>u+zEAL(Opc_yk3dtGd|jT7~nH){Uji2)l@P7z!%T{cU4P{+Estcv^FX4CH8PSwpGIY9({F06>l1EQ!dUW56~cJi@z^YQ(3{`~p7fCUmob#baHQy=4}&0Eu(HO*Y@tMFlA<en5na3mt&YBukPoxH!O&h&ekwO<#%HI-$TCOn{zMFvHcNvzu8wC$hzZF>Wk1dVGW!2yE+s-uB}6a)hWhAc!wf+a-6uo7~ah%igXhl$1X>2UZk5m`1!HY_M<R6FIi=DYpgnBCv1t7<H@b8mGk>Cge`*$QgjEj!%YSI^aK+lV3E^cIzcu~<qjK7H@CsdK{C9G_RNI}u=LZ92{LM2^Q#Y~{>Dc#g?QQW^|{ilp}jmy~RYH(S~I-g#};FIl><PDd_;7Sp}he%rr$;%3Q#1rqZ9L)87=2{&<9Hxw3|=l^}(^k&Oi^LwSu#$uW2%wNT<Q`z>iZoO2g<ME4WnOpAvUuK!xdYaP2L={poPb;0@7+0s<PsJ3(!p64B(~5uFG*md~c#y<WQc@C9QZkiHC9lbt%@A$yE3C3UcVo@Um+jB=!biu0LJH{9fe^AlplQN}bX-7WK(z@qT%$FfPvbf?_HdW=R9jz>p&`3pq}a71#n|y9g%qP00uCD5(Lv#XWWT$Bjt*{(pWZkfPeo&7#(vWA83!3j>S*R^CcnC@&Odu^IW>fwM8^U%k*JMWWlL4d?PTl>A#ur?sHh}XnSX~wDz>n5HB=msC&HrOPUqD<`N%YkRq0(W{#t9(WqxGxlri6(io@BE?|H);T=s4EY$_H=G@B$*aal~HUN&XX$H>Q5ZZ(7s$J60_GHZLY|A0QAYsLH>*~rbycd6s4xSd~X=aR*&RAEukVDW&$)BZum{aCi<=g8=3@=FV0Gc+Cyh#%A1F>Zh6rUY#sz+3HRU!w3tR2Ufjdw73hKm*IHFp8{u^F7sn*W2%#@AP|{v*l*0V&~?s>SH>lvnJ>3em^TtiMy?}6H^mUf3LT-U;j@>PT%F$+o;#_IorKv>;3m`qoXE%zdqufZ{jAdH&6MT-86sly!XUxci(rLe0rMQ%bVU3Kli=yJ|A;PN`X)f7?e2NI|B~~#(pVD*GmZmpRy8*$AulcOkoHy0Rwuy7EcRmg`ufD7sf(I=#xGF8dOzGSgTiM@!-SZD#FII6s5U15}?22XsU^a(7+BU&piOeasWeVz;LyYBu+n4#g+NYz>xSzppS*2$<P4$NVy;lXQDOIrP&}#oQlGONtHBRQ7s7q(n0YuXU2_@j02QWBnm;Pi0JA&C-ORC+dkf==h^UX7r7I^HRXoN?F@<d4YgDA!m6m5{@;|L-4B^DGaH+ERqnQ3s1=G?SPH~w^uQiQ9+wA*(ddN3aw34`LQxDv(}x9!4+{(|Fp3f}5yS_H<$`!=b)cvbOQGO!VU%c68BtWq)ZkP`AC#&vOO6~UP$`y+!-IM}>;qpOa^uqB@Nn|L6NCT-TqecfBa`DoB|<O@UMLUN!K4*Ulna-9K)C?$p%jS7!@`(H$Y|tYGy;(_@{lsRz)mhGme7SM^nfy&LYI^fV+cngEJcJBFoH<gV3rhz5C9UU3xqnrqM|aQMjlLn6e`6d^e}=*c}N+JCJs@B5yV}i04W#7VKO4(s3;SJ=nw{gVz~y_<zQmKhDZX;fyCkxi4YrZfQVLBBzPc#3N9xIP?v>j(7CRTbZw?ys(~oQM1*3fsL;4N5<DmmOhzC)0ze7iBVhtc02Yl-k8h}?k<O>BGXVes<FWuGB#lU8LWv|uA+_=WBm|7o2#`ev*^ojR$BZ%xhztx207eJ^00Kh=kE~gY;Od5^1dv&3W_k*P7?v2S$YZa%O;o|RVAxKIqA=sdFQ1i9MYyfNh%*}%4~%qk)ns3X;N5H%F3R*?p+p1UjKxk5-Pi!j%K?3^hr-RdGbL-fj&_!@WhJYslo={_U2?(f(A#CIbKih|%TrVanVFl=WwBPasRM*x5;Ux#(1|e>8uwhsYFbr6LDXOIuw!mPAK?^P?UJsJqiyDJ2Yhh8Le7D}xSQ}`0l0ETrV17RF<~Y5E8dbb@+3E#AUvw@@!5i9nX%H_Pe~x#6gHb6jN#hU8Ru<KH6?&d-YFw=7vpdx!9$Wwul#QKwC$iOX+s83O#_Qua<>5N5~#bxjY0EJ$*+S#pQdH_Zo0ChPWmqt;owkj%y@+x&8TH*SL-b*6E7K8%j%9$Ks*ix#(=wFg97fhlfl<A1)6JSdDDVvJXsgE^8&1d$`c81`!NbPkMqZvV~dS1E5?NzaVUS4c!3Mh-hGIvw4Czn?}@c7h$;D?MK)xB%B2}27O1drID8;9n?>SNlx{g125iCgw*r%I5Sdl!kVo@UZMEY7GXnOms!?@0*xqx4|KS=4oB+7MHwh<r81r94g@=X39&wE0+I3sDxO}ZcWPJ2U+lKLY{Kge#Bar;E-4Aoy@T4EKM}aD7wx!-57|s_HqI3&6NGlf4R9@L|EQ56Vy`U|5+Pwpb(o`{<3C4U0gw}b4-15!Keda${kMG@u_ryrW`8bwHgF}^EG(A2Y^AxAM-SQGStc3J(FbvXJQ$8M(hg>T1EyT{fGC-i+=`j*d8RvQ$ebqd!Q>ZyRknR=v8NehO!&o}3+oUJKzE--e@s~|1noL>L{&SWRa)pMt%qH0<8nq3ru~fzy%jQx@n@b$hnw!?DsGZ7dhs_)458kUN`zVT;V&x?hh(2s<f4>2jV`zWC0Kf3>B4tDz<LUoIL6~d09wjd(NSiPHhttFbg_;PLK{^)rF=4TUizRK(Stp3?#EVAfq__Aqilvuz{3O%k)AZlDU^@Q#y-*UOEwlI=>p*MY57DUX#I`Sh6unFJU;(qXDh%<?Eu3e)d&cIglZ<q^rBpj;eTSKkxj2SK<Mh7Xr&H;i7(cL+KnadN1vLke6#x%r$=h>zQi~*=MQV@*yy63RHFoIbA3EA4+XBfA`@uSm8}4L>vL$|tNPejUte{%(w7Pv(Tdu3p#uiC2@)!FIhyjrAuaCI<FN#vTN}#!!K5T+pXADY<8kjK^L+)?nRR*WCH;E?YV*$U3_k@Gk9Co{Q_K5x*M*pjL+c(jl=?;&Yi_DjGup_rPOE(}>Si(>P4|0%-AfsH=&u#ZKw*LvpsLCm}k{&MNdv`z7M1RB0-QV$Cy2n7qP{f(7{|&0v#_i>Y?SmVGg+9~9?y9KHrZ~`8XP;;Z^LB4lWze@E`szCBpr2uigs3I<b&1D^UEM?z*KOTWdUS=UY!oY$5uprJVNsUY_HoPBfLR0lweWjA3{6RRo*5a4#2pb4?6PWR7GrLqJ9T~U4x{+$LJJCzPVCLqd>J@PjYyBH<Z;n?4d%$uI-t#=r)ZsDK{;|qe87|tC5Tm?)og@`<tz^@(f}SZaTn5`Td_psp=W#Z>mcs6>$GzWNP}u00TDMkoCy-ys?`JN{IanKO^x+*+pb(NYH-H|g~=rdxZyK5{!P73JZP-mfUbLSI$hl1sd<OB1-Z0a76J^u;bN0(`(fQZB_xtvES-s#m~IYm1npOAbX4jqBRAd>g@69b6;PdaJ}7)0NgCeoeDEY$=J4`rk#R@X{5Of5ZF&t0JNQ5~Pr2ewYV-^HKQ%C?d|ivV$Xrk@QbFap+rH;az%GVI!G`(PE_=z|#CMMpy@_kevNB8{{5|-uI+6*#2pfbD$Z9M#lBGI<yzlNVylZq;T~io>rfPB#!ssqzL(1BBOiPpXE^GIaENn!q17yMaZ=2i*Rs~7oVImWdTxRD~9ix(G&P2ld1S3u5U-}q!6BSI0@JM{uZr_0WO<rBN18T4JpiSp@z}j#Cke@jPmx|XXQWNHnGiwYgnYEi$DsEu&jZ2@VA9x*qlysCcP(0NQelXP(oK@eM-dialtLA6(-(p7^g-{LBBe}XO!VElaCjC1UM6a7oX(kdedZMm7xgmL_b9;%?dzL0Dp}0Lp0DuH2u9}o*mdEyA_<UeHOA#rkK!G4QxF6!5CM>R^y-ujlR8OR{r~!slBV%X~h&acz1ry<Q?nHS>S>l$twi7O_Ei*<|K}Sp`=Y^VruI&p_stlPdw|KA{+8QtFMRv6q<=g}2F!{fJx-wN5Gx@y9qLX@lcS4I5DZ`4o+e@f;43!y-X$uspE~41VXCd$%5n0cm<m{HWCIdQrp?;be)w6@uqaj@^lQ0ZfcyB#x`Mqj6F!%&TuC_TFK=l6JFZWSt7{{+K@ZzJ|SYf!@M}}Y&32jN$B$~QX!VcMNr8H}r{$>UXq*Ke8fxtujibTKRgVl0Zc6&625<sTJT=^O*lZ&8bQ6*~uMw75Qk;tiGn+>>-!nTGlIwH^D0z1t!vh4L}XX!|X5!(I@v|QdUT0txYXx*a`zw``^{Av)%kvVj|z!-=yb%45x$kWj-qF>l895^AV&8pNq?aWq5S7Yb4jc3)%I-_FTc#HK`sRPvB4WXkZcR)CD>_H%Bq!YwaV*z(e<ER_s{@qi;z$-scZ*mwBo#08DdL=4&6Cz-f-1v>`qIMTn6dm>Ne?y5{xwyPs=MYm^D{JF2^)3L0Mo|UN8Q`gBRan5L2wkjG@B7aZ4USsP)O|%PYSWB)F)Ijeqge$8MNw}s<5!3q-b9rZnwcUa$>pkWNk+|T#WXy8B(IP27(&v+wN?svVzrA`do%n1S6SC}a}uz>SYMc&tNknN=}`~Pl#M~vm|@2B0B?~3V*()X=Y?;-ud-cnrp;<&TYMbVd4P0BpD)eY$Zy<(j7sf-E>lyIRXd^}w8$HLED`Z(UDMR08vr^dg?Aqx{tj1bD(0uYmr+8A)aU7`*fR>nl5-Hnl#l{(;MT>{x~RiY&M+IOJD`W9(pFMe&#|Qg?VR9Eg$4lxWNL9Ft3WtiFNFwMkH-A~dM;EwMNP$Fgb69;7KVD3=$WbdYkQnhIN&Z^rLvhzl4oy2(AF9=Ds!StQYB0^k4^EmUQ{a4E=m(&K4)Ef^Et|fE|}lz=yPHt00^pE-rz*O5pqy4^xD+WOK0Lh4U$Ak<C9`~W!P0F>lJRY!P2P!rQl!d8Cn+8EA;!SY)N~hsD>=Zkte|(I7%~|JeSb;Mj)&<iJLKh7gTgbSD(o#^0G<j!?c4C)Boh)@7g>8C{a7w&H_A*1=##RpI-#q@T0H9mm)#flY1>Af(iy@lveQ1aK*F?0#b3V!hUke?}l6Edy7fMvpe%^HxdpnlW(fHzgb2`G490~o0ZCupjqWCc`UZTFQ%9IY{b=|r7B;M?XZG;__q?IRhteavYoi1uB$k|C{QybfcP!c+^>5-MpI*yOO{-X2m9=pjG2FQU4X;@f05lEbC=5JQ^^(y|K@ZcF5w^Qfqs6_e_*tRxx#N8ss&iiTXI2qvJo<&m3L1DAZdaE_j-i^XI-~6TRlOB;)+{zUKQNCaW4tk4SzVJK%EJG96)LW>d2$;4;s!Z+a+^<M|+xdwI^yc6$v2TLFl9>YKkf!*&+pUToM8Hn^BZ!4ut`fNq=m;-|->s@$$%)(7?sWQOI%ad3YIm;noVAHWNT;VoUt!!)~3HVd4C;7b3|dS!}$?{!#Q{=Om-R3#-#PCRPfU&cz^zY2zhP`t73owy6fSYu!i+WPfKHmrYCd0!CchShpI5;h?RcL<IW`Ox(%J{B%C*{Pu0ph-+HNLN{yCG-81^xUbO*f5!<N7XfEe&_Nw?NVEH8bZ-Ovwp0`XP-IFVm#V2n50o_O$TxuU2pE!PThMg%>jE(1dAK@tfC#7l?ac^Q`c|NpdB1uR<wcNd=J4n-8K&#ZAUA#j&a4r<OhE4650p93!n0)p7i(o=ZVx|v9uV@bsYl(5-M`svV>2j6>^jk1$2M7p{grzE;(n$asB^zD6`3p&HXFZ8(}E?wP2rs+NGfPpGNfE9YsaQv#ZoLyKjVIreI@<kmOXub73FRR`j-RpmnZs!zRchnhy<pN#o>-*7u@~l1m;8rG*QBp+bjSZVlt&F&1$4OgfF-d`PESW2dGh>)`CQ-RX=~cDQ;e3i8?vkyq21yCmE}$M9fMnSyNCv8+C;6=yK#6hnANqPKlL9&{BhLGM01?PTML$CuaNeXSM-ICNEaGF?}UXhmqG7TUVWjRs8!exLAf*-MX8!C@N)v9acKylIY?9=HIeF^fuMnkhKXn1%gstBRAIFs<zXV05+N!C;0Qza#{rfWuo3>@CNrIf#&7k*t)-%%V^Q^LxNANi90F#-!+)55xG3gn;=baN2wSQ^0TcQ3}Y?K(wiWv#Qz#LZ79Ar4R8Fd@|I_>bVo1!cfm?()`^Y-wT5#l8PV|F)Z$uad$!gAAUf(|=MU@Bm<@^CKDPB_U=F7=6C%O&l8lflR|by!pD}31BuGU%ej=}vQIc%H%~aALDLeTtO5cdwiu@H&<U1uqj~En~BhcmTaobqGUw0;t#6$dUHbFl|AYj~w_w}%cz(~13SF>&l;&mzTSHLlsf}B`@n<gS&Mu9L13w^mvJkhw|B%o0mQ2vaEMltReh<L`Aey(<p#wg30KIGHANkdLI4Rs)vCwt>WVaf4sxGcE$<_5*l>>O<X2LL9mnm5)6e{k5<fNq_cK8DsZG#5_!ygJ$dl+ATt8cy1xFO?!{vxY6BccdP-takWV0>xoe&!9y3cy2S18z_=d3~1a)l(Z0^_4C#o`k5845a1A)%Fx1DoDntTOOVvwH@Ed?NHX&chmgX%AV0K(s3`G#JlGEhWXC0EbvRhcf7eUKaw*a0Vy}OOx3|m!zSZM$F+rpw^l9K6Id<B65GRI8imM!veW$&S)T91h{5D>_pOdblIx=&^m%dn1KhzpKpgKuj@9x+ks!9THZj=0m1JY-w5r5&hDhtNW%M%59ID1$Ai~a3R?yNDWAz;x*J)q|+H>BG9b=&2)^M+e5kAC3~Qlh_#-SapTW8lI245T)woFv(3|GLwi(Z96(ydOmx=ijA$30-jtl8?mjzWQoIGNN)Fi(@B8A#*V7gmRbbJ2DVS8J<iHDw4oPFFoR=G(0K6OTCC_Q%><@1sKsL(zSp-+4zC9eL#VQvg5@<_RGNYu{C=fMIQAxoBa#JUzS(JAV4pDTg?9E>XbN7Tz+i`w$u(c3UbJB@Y`#RS1z&cMz|3p3PXAzY-ywuFOvz234!qTTg=|U+E=smurDTX6|6;8dZI;s{G<)?%!h{JGRRhMA=<Cld@S&mJ4cRSsQ=@KaBMZ;SYj=<MN4oTYrHd}G;7e9Fc5EBnA^0UJ;c<09o!2y)s^0m=9d}*lLJ_A&^w-O1d_pVWrA`nStatjyXEGwFn$;ogFA*2w~JsW84_C%g2>wt$&b>2PE`&8kn&H$|L|tzMTgy(b@ua;K8f%3E^P#l?XEu{jAHhZ9Hzx}0pFbOqr)m!eRoD-URNZX(co@eI_nQ4+Hxo_91C?J7XBO?77S^;9$2W%$gkyR_)Q7<@a;9kFT&)zwkK!jDiC~4CWy~4Lm1JA!O#EG6A;qbl7)j&oe3T##@p%DRykALf<&gu*5WN?{MJXKUAztbmRjJR8*u-g8iyvI`5}dNVT~9hCPgsC02r^+9Kz-`+hUCtsJ*`L1$Glx0z?-DL`46+k)**KgaKkKIPA!^N@=cEmHX`{1FjZ$NoDivY+2|7HHwAnu=`}l{F$>X#=>Azs<RwHp-wR<q@lY=NaaM<zQef|@(IlihSCa4clr4dBUVpKRqbOkm7@P@Dm=9T?#ZL$zL^DQNBb|YCkJluw8C4PyDk&zJVhHAw@vtf$$(y(c9{u7nHP9Cy^+J~&br#)bQc*@qp6m;J6QL6OyC%%IL$C+ZL3i^Yh9{NZ~B85E9zx}H+O`fFG1*;D4nI^B$1%}6m`Q>Y~FXl|680KZPCL3_t+rTH^q{z?Cw04I#>mFM0D7b1I**cUU7JE&6@b8SmZ(s?Bw}VBk28b|2Sx^e;`qbZv}{L#E_nagDo}eq7s>uF_-BFFr+y}bdQ7K$`J~!Y%zm}b6|`~-nf9aU=)BOtf~Xm{FG8wANhiEcT%b-Qoj9f6YiSSUIm=#epBLX9$^2{huCO6K(%10Z}n4DZlYv6rJ($Q<jD*1Fq*NA<e^-`8s|xA6VnR;AvY>7g)A5)@DO=1$TLVh#ecyT2u=8TFl%&wuB)b)kj|INXW6un!E;8~?*|l`KegXS@GniOOdjdQ(8f(Gs=tF^O(|OLz^Jyb&1-^!manfB#Hcj~-Eile)QuJTliEG3EwT$#oCYy*Je{B=$n7#fqqsSz87|AYIMg=(&EbDq0p<q%HR&dc`|4FcUS0Z(D@+An8~=dcED!4vgNt~4{OG3L#@HGv>^<aSJaGi)6YkH75^Y%2#OX;>N<%r4fAmypRiU%Lkug$FmsK{vU^HJey~_uLY}?yjbR{~HxYcGiY`vIs5+c%xl~$`x&qkOP%@43hE=VEMsOP|;xT@CEA1QfkdX*8h>s4<sj3yb%dK@zDYK`V`$n3}v&BZbXCbV8Gadl-Y%Ic1I)X5blA%Vm;FVYMeaxq$t&#H8L%&EqaH71gHrY+5mXO&z`OfI&Ttbv~oX7i;_IlGey=g|EoTaV)Y<VJNU!+ck%#e%1eTOc}8PX9uL`>vdFZSBWt3|M9`-cG~bBxS4^8_<C3sK=BoWeZ%xX8oHv`@7>t$*$m5Zd~toKYPz7(-x!e=IokSR1@65>xU%@f8V2jia}2z!qCa_Y?7}pU;lWE3vz)7ZDb&`fo<o^x1s*Do8e;fqWKpTH-Rc96J!l1z(^z}-p`$O%<}q4hm5}XVTmO-XQ2)5umom_%WQGyslitDGUqGIzo7JrjSYy_m;vP7RI7zMN<aFHG|BpBSVskZWm<t?tvk*{1}-&8{=_Ih3BqYY)$nb0pA2p;D_iYRMj~@Mw9W&@&{ic~tFlQzc-E95bygnTifzj@n@=fW0*gt5Pm&7yZ^{fLp0wC{^g?DpL4uymc|T^O7kdXZ5@NvI5KuL@Bc8cH0~R7jt>b$;LOKm+QyM)EoaDsT8<4?aU6f4zoi|;2d1=*}<vqOZL<pGs{(y;e-fh=o+9TcxM=wa}v%xwT$ytN-UL&8RqhSvYjv{qnUqtpHzQH8hfa1|Qt4-9vU0ghZRYyklQVO9m^R3c6M7OBKIHOz|B9$eg1R{qUH`gFo4^A)(G4?u(1cw4@e^@c^HTdTdja?T<qD%SWL$Z7JGo?+tf2y_N)e0B!G2d44g=jbfK~7sbt$5Pn6Ndjmhj(Pty=FfN6H<qezAZ$t<RbIPt<pybd<b|HnS1BVF2-yxL{&8yb7Kr<b$**#)Z`FVRxXG%xpY_+2?o@oSE|%Z#ZERN)Jj~G>Q-EBtuwX--uDM^C4#;Hcoj{0Gzv>j&wWvcfsvdmEUBBvxqlEPa0vbb0losq`Z^|B?f;_?wvS2U{qbCtA|?P_VdBpFAXku0Yq;?5U-$zqm6TG}VT^zR^!zN5bW%D^TyG3Rwt%4}nLZuRf|`D2c0rdcK|zrJW<qtQg3|>U9dC7Qj5GZKWeH4iD3j)A)p^GukLWlQ$kNjCbOZ=4hhV@?&3wU_flzP6zBof5>r5dfsIP5#wiJUR-k`mGRmF;xq&UV;Savho$8<;%W+2$Hb+49eQY0`Nlt_T~vY-6?(}wiVxlz(UVq6YBkhS@FngZP$DXNm?T?tE<#A|Yv^`JP7P-nIU!jNjY?s3v{Hc41t!z5GAu#1BUl%Y4<-uIblu>Fztn}?@IG#dd^nVN2lLW=X(y~|4w5SCZ_Ll5Rsnraet3S|jiTzc=La}L-@2#mtN<311Br!9+S4eaKNdxiyQ!LrL`v79uy-KBreEGR)q$I^y7B#ZlY^*cf>1KwIA8$+zJ;xJafk;)*&QV06cIKd<36|IIqyx#<h>A`W(xC6IEwhGJRdOxl1DD0Mu+vxj4*}SkuPln4dt2`>xxF2G_wn6$PQZ%%r4bc}27@2C=?){VPrs{6N*Dv50&+bJK<ax#zIzUZ(tf-EIHmWF>UN;N=*(+TQ_uX;Kw7>!f6rYCl3bYK_YPCZPqIv-X;*vmXqzqwVuhx2oac7T~UNH}>u~rCwV*$VfVFH3Bg1SG<2{te+GG11qFfU_hwBMdc>uM4A3yn=N@T$6pEJcjcM)Cw=tXGi3mn4R5)qzJv@x?q^%=v@=ggJV(HP!YVMtd^GJw@^6o}|mJWHBe-+hG)82Nb*7FP<Kd6<ot|qqE>NPFvb4X0Cmf?ZuKlPYz^=*8tA+ScZ{^EUr30a{Uo+w~?634eNIV?6JNKps0<lXqyd0GW>z{f`|V7c(D|a*4Y(_MVP0cmcu0!w!rV9Ypas}GS13*QVV`lSBFm?4c595elyDkarBkA#r{YRaG*xFu4x;=@to^U)m;$P05qH%F-%GHPYdhc|8JAP)nR5%Zu9FM`?V|sO^2_x7BLKi%gb=0wx-b^+rX2cZ*Mk%xsSegW>o2&#PO41=2TVM-@rOsqMN#P#7#H}@leJO;qd&Kr<}|J4u@rVBJ=Jk*}UQ0szM<ACE6`P!ywc0)HMfxHK@`u+2yMRIX1Wbq~z9H+hRp^a~bGH&3ez&rj0YCXUiTo8FHOYFZEpEqcc;0D{z>F#ar<zKn+OL1g1+b-=(QX#H;by-<6N!Ek;Tq4OEej(t=bOq9U_qsEfDN2L)vIS6BhU%D8e_$@EkZYL5{TjMj`jYjb<$d8>~rEu6~0GOv9_zT&om*;UwdeoRGNZe68oQ51h@EeF%~)K_8>6r=Vov1s>7B~BTXWLYRj_6W=VmjjN`{<KugRD4x{t9gz0SEo4g#a$U^T~WJo5wP}EQ$dQ^Y+dvfaCmFZhX=w~L<Qq!^wcU4>E(dYrYL_9U_7pnaw#j~;PN6?^kjop`q?@y0bEtGT(KHXpi~Tzl!tDy2KK=Q0((Xq1uo~aFy+dgm(siYF4nI7YB`6qc1eD(oXiSy8NihQuoogd_*W@FA|WQDEAu>}hJb`I1Sf{baFF}1V=J!RL}3SXz+sy2SZj$(nVtAm0ajLIU{*a)UstR?fcScq=nF7`LTz<5uBoo304pT+V*zTkhPTwst?J#28E-+C1FT%p#Y2BV+e*ZW7^N!2w>--#AwQ&{7qXP^L2)(mj9!!%ur)wkx%AxvuPa|8HnaFHqK{p`vO{E(xnvf=&Wq}Dz`UIfC9nNKbu(zQ2<R81%d|VuDzfKd&uB>iVhoHdxC2fl6^K??6JIJ|B_X8iM3b4vSo`rI(3j1V8Ltns!s*ozf$O#64V~Eeh5a^GQ|VQ19PH#pQX<-wF)Gx-KkW9**L}le(TK{tYl0f`H$&S>jw3pb8ht%KS?d3)9ylbwN3@1k@)@CCq(!5E=a)XR*J>0^2!IHKM`PuBILdi)ssOivuc}aN<n<6^5pvM9Aeg%tcktlP!IxkLjaU8N*VSzo9vE#6xCBwgOZAJTh-Qc7mvIs+CEaBxJ84Ja<p8EMuseqwBp3Lk6W<jt<j2DI0#=TdRu}*ZS&8FPGN3*Jr9-@+&j!;sLsqSWCS7a}mw9oNrIw~n@)J?DYS<SA0#!BTK3r~GL?=OWEZU7yH)eOk6VHNin|A~}KCj9wu~@@Qd6f=)2lIVu@aXyWP`M#i1|<HVwR<ji-s>9wXvmSSX>RtA9P=1HhB4i;Hf1r-VR_$r$)0NA3^0px%2FQQm0<R&z2|+Qz~>HAgoXdQVII0aDEu9cRV&Q+Nj^-9gCeW&f*?l0;ZnJ@Q<cz7*J)bo*)V(rp_l@tz(YbPUAgBzt3AI>&Oa`k7sBCEvQM_pi!<pQ7k<3!@eq)?;-kovXD*0$-L_-VWmUWXuXUa>1%W==G+35WVuL-s8iik`WE4)&2mzeQHT5FGn-s%JR<tkd;t~{{BFG%UkX3r^4R+JJL4J(G4$pYvq*hWCR00@)-PqIG`#$2vVWO7SJz?&Go_VLWaFUk*QeTMGz~vOt?sPAq04t}!+bniNHv}#A1JZgk{RJF(XRPnK5<EXIdt1w*f?Pf`0szfIABMSWN&|)Y#xcPB8+Fh9G`6wz@^H$zT-Dycg(5b-qW0cB6A*%2CGtd{X;KIkoD*~q>A=?X@qiR?&KU*C@mCVOh|p(QM3AAhxW5V>SKVG$;cZBoI;C2)ky5caImM=-WotidzjvZt_!wHPyZ1_b(YZq9jf&wd^9UoR-gaS{Kgy`#r$icl7mc!WjIX#sPRy0ZEleBa^73<4p~cqn(>prv&TMzv1)1#4;d_0ntSWjEBs8YJ*ER(ut5&G*=x#{PTol{<J2h-rSB@=z`Vgb{&@JcUn>n6ypKB0BWkWaNs5B>Uq1~;7bO@P0wT5-usJ(HcR1Z$rFBS?6rz!kR>bE`k;OBmD6KK8z;!_YxFaPYU7~bJ{EN#Hs1J4=>2jmI>q_qp64XLW1lbca$55RCcwOX%KAkJ$`qZc4Bz7)J-sEI2E8Xdx`dsHG5)@tI2NZuoTBY4co+M3(Gwg6mImnoufZ!na3y(oNdJ?^5Z*gKyfC?!>^W&%U595j1W3m198l3W})ejnH1NAo|=B`0zACs_loziZ<ano_NE*xj0Ls$7y@5>DXe3{QH=?U0aJlSTxIezsHB*jp<-W(T9)B_m{o6y!GaM7K#>Bf}nH#&w{k4z2u-ttnPC_Kq0uXn@MYk21Qseo{3l09!;2rgt(1)6zTX+1k)h(JE0*!DjGLT_EU2^w}oD;;sgJW$^ttp%EC@WH3?>+b9GI)}D+Bf>PqTRKz0UX46TA#R)b#pgg3xU^qbeGvSpa+#qbk7eAcm&ShyX*0k~-HSUxBBmkPas}WKlu%>aG<{4-?y$c~xhMN@CzS~&%9kU*RyLzFoYyx!x$V5?_J}M`r1+rc51EGtE*pPtqKUeRTyDZ5)F_Q}>P{(p5Kh?_rZ`NRvv`3e<(h8H(iKC<xHB3tPhMU-P;(ZY$b%#g;pSW=xDSMvnYC5kfijvp{HdWR+CtR=?z*JFDerS0xNK^J$+*{qf4P<Gtb{yjb+jl||rSVV1AvUM6LHoLPTx>6s>!q7vG$Y)9%{4NSCT}{Ii7KQLEP()uQXB~kpe5;POTv|a9RN5di2#TIk^miUpR{h!zDz@3mA*t7CEwu5oPJa9R^%Na@(al&23La8%hVN%+x80Kpl})Q!_ez6d{;6ZBp-*WXj$EmDX$#n7f$9Ey@)zf4Pp1siFKbf^TMrDIWtp|f8ib<*f2vIN7EBVJvG!#!1!aL6DVyXZp(m5TRlSKq9Z7mXgJ7gV<TiF?aRq=lZ=}$E!zvc)H;0DLyI`H6r6ieMJdQVEv`sZ?%fN6yzi(WEwad8sZ^DQd8Mu`61$WT!^D(C--eX5$p?cd^5cl^sA<@e1%noLkDGkwt=%xXzNYPi=igWHk_@kts(AhW3;sC3fH>7O>0$i%_wg#e{)C3_(KuzahV5q>iy`!Za#vU5WHkipSU41$;MDvx4yEGGHWL!%4igf%{TFpW2}M7di7bMThd}uFL!gJ%L5H)M*lZ|X3u2F24fQ61hzP=rA-Fi09oV0D<b#<yM8p8`5q{!c9H_0X+)J^Qqrjc6D~zbiD}*$@;*NLP#ll-KOe5U#UYRF4G!73h|0IPEdT<^5ORz|JyAp<%RVb*91`&ePtWr_UCZ1(RHkoiQL4=G%*0M`9h^yHTw5$t0Q<@BNDN4Pygb?2Gg}?@&Kj#VmCP73QFAVOGR+gt19un^>5rIRc!LC;VWbsfqpk*Z=g)*5SH)1WGzdQu7MHnHmIzYrANH$Q=r;b28!v`|EY~@JIRFgr{hDBKZ7=e^-ue=&ho70T}LxY6fP^*WwsAFnkp9h1|2w;$5I#UEiirS<D!yr>);1IJ!W=dp4<icba12`~}@C>OLMyQwl7*9<$u%1qGEPRmo%XkDCw60Fld8n3q06G*wfMm}>heSLO=h^m!=vNw7Y7xIcWpKCT$KAPrAa*)nSi*%eg=0kcgT!-Siv`ciD<FCmbRlqA(3&&uhB@*N81K4i#7brJSpfZ;b;~gZ!hk=}@d#SMADP+@2r^hkxiE^>AO0|1zPh#MkTbt<KR=Nkc^h7^DsoDj!eV4z_CZ-UQ~uaR7P;?{=Ar2LS~Tnz*56|xdySu=^%N4HrKdJ4*+iz=q)7y=6fKKBxb08m?EG{6^ciMpWz^v2Q)uDTT5jVH{3t;=B`cv$fW|*4+Hv8Uy9Mc!*5{gVJ}XVSuk?;&=eBK^>X*bSaeD+gwPAc@_{~jy@cS;zbBYX!DaSGDhh<7sW_3n2GH)nd(JOe12NX4H+(>E!@=1qlC||O9LUWga2m#O-L3&MJD<w*X1StGKJN=`+)8hAbrE2^7j8(bHILe?}Xsghrnqi__<{9Pw9?5JO{)s&SLe^Ac1cQ+&II6tb<vFV8RPKLz#0Hzkz%xXtPU$}zjD#N}pqt9vgBD-1RjHRxuMc#Khjfg_eVNck9Kwq10sMCA{|mbgSHv7^aRUWYa`KtftLmwbq8!pgE5Ub2@wQE{df-fU@Op{oN%?;S25cNQ>BEtS;%CJC!e^s6%7UZ{<uj4uS)WxqAVC-s%s~7O;{gRE)OM_{kB81V4VB@{1Po*aw5UiUM1Vps0G{nHVy_J;oXB25wdKE1RV5Rzo>pq|3-B#(-)<jKFTVT>>n|v$j6mYd^=>qXIYm_uq@}*9GZZv8pC~Ij(4&hn`lLvpG}v?xxDo%pCR?ulKwgR{-(P+okFjrO4jd!y>OehTM})#1rP6OdA(ACCm<FN)CbZcPMnU}E!7V(>a6gD132(F_)c3|zuP}!t3mV*GJtx>P&j9x+Q)?#r!zEq@V2&B*f2&5~!Ghh$#vEk^VdB+g2MV#5K*IKdwW1RRYR%5RWW%~C-req&m5<~CS+{=xue1lDZ^_3T=P?2F{oaQD2h@VFenST-MUNURTIY=#$lQi%VL#%F!F}1=dzBMr{aYcoL!lC|I^N_Eie-tKcp5H}fq$mC%=$?DZq`a-NY+&f;;|xkX4rP84u^zutokaB4P8&F(<yFRT!HE1PfgOWF?lu7$ryrP&J#zllO*XDtApFe%5baLVCB>v`HGawX-trC`TTp)@Zov3LJtSG58m}Kq_=uCN`gm7ke)?CTTIwti}KzF`+_D<m!puy859@kA=M+z5bDbnbV=G2QJT$*t-nHf2)_TbD)h->|C54_Awi)nQJ86eK!ZVPq>?lqDr#jP9TfBc+lcgYLYWZ;mJ^7QBA+!07`1XW(~_I3%5w_~gJ?L$3_gU;ve>2u`0n<Mp{-Q_?Ah3^s4zmTaN~!;sIv~+?79uJxW@Vbu?uOtXpS|&q3X4+(=gZvByshr1TSdn_;dIri1YX1UPR#6Oc58B6S1ljM9foXc!+b~?z)csb3XDPU|9btZ>9g)E<pb`hgB1(O~7l_-q%rzVM0NpWn{c*@C17GHP&n#<%_Z1fQrYZt0A5tpI1Y8(8K%~dis;1ha_P&JmXSM0?{+k2GW&wt4~qC8QkDEIO=TQmJUtd&Rs&j4Xuzm?9RaYAG~q!Of<N`-*21^ZV8f>c7)0*_P0l{UV=^Qv6sX3PF&O13pIa*7w!uT+&%;aSo>B|jg!4v^iaA*D8U~=+n4d*rP*9acz++H#`}_j-JfcinbsO&eQ7Nb>vPstPF2>5%gvF&gIkhscQX0BrASA1K%gy*a1YJa*PJU>441AtQ%IjnZ_7_K*44WqTRo!*yV%!WZ+JY8CmH+TRg^fM9SJ?gtQJA@I_464l#2xkVQ>*R2~AW3pK1649Yq!8LK#X9ozBUQP`zSX;do5P;wU`j*x_Dv+ka2%Hm0x#LL)1<M4KuFmV_DvzLWsYx@o$Uy3PHaDQHd~)xFlkF5Y;~rC6-8iTvWhg`WFq2u|b5pX`i3I`fg8P+jWW4HlCD{WIdv&xDT&2G*I>BM~f>_rGTj+})wBtVArnPMzPeSSi$;>Rej~1?o||n=(W7FHR~6Ecfz5ccmaPlEDH8NH@?F_3yiFmH@okRf-hGzBsZIEZ1`HxAYPY>=?m&5JYN(P+Hl+(00RnNpKLFMJbjq<}V!gY3a8B&?o&!^5uo}&Z`}|V2{b7-qrnd3)<KY@<6bKCGp9JIzbfpcR4-4e|P^qsx6E;pChO?73sAEm^%WcFL+e}gd<GYo2gwHab!vCcBv%CSX^T6&%*5Z0^$Q8`YbV_jf5C=$8jKjysVEJnFV@C5NEqQ2Yny1Vmm+`-j{>G*v#%9UoA$7m!M24lA~Oh*U>Nq)g-y$=TY?0oi^l*apt_WgVbt>Aftio<j0#}soy=E68d7I?{nWR2J^eL7CQHWN$@_6d&>a=1WO3t%K%rhGldOWwaR4)sQ)~XxYL|h?l=xHd9c>@AnkW-E{V}IWnM#$*0QN!_@~4}24m02a^_(;C)@aS=vH)NrXniM${a6DMJ6D&=<7=J%@5-8q)lsAyAspf*C5E$Ho>I(Q@bS(6*YcEs)P9mGVttOkSH(%_*0o5shxQ0j345(era_FJing>709AlWnMa=tF?2BVQ=gdgkdJz*K~2gQ$AkS)yJ~3uVITQN|NU)yNuREm)H{Mp+x#Ljj8`|iMjNCQwwSxHNB~Je|xSr;>giczF3}xf>E-+nl3Li^cm%}n)2GRN@AO_waVRQi*T1IaJ{j%#*qWOl4H-i?JFNChSq^emX@jeHgPM*z0k&(WmdfRQ**Ie!`NW=)P8R~hIW_!_^pq^+r`5opTDYhD`N*`8$@0o+p1<h{m@f$5L{;jn@XCsaf4gr<zc~^vhHXtc_Ba58n<P~kM=ozZ|C-Wvu5+lF!wkmG)yT?9N0C=%>;W*ilpP9Su7_|h#5QU+*>+!zTM9TOY{pkWU<OLr6?whpR*UDV?nRZ+9>}#$NnZA=vR|UXkneWiDp+%5;tt9B$>v^{@$iY=G0$Q(eE)LX1J02n)RNcu@Z^Pfcam2#lahoZ|v7ZXIM3Snbv4gpjGKI2EtZf>PdR&**JJUBL=uq+#Tm>&UMP8PySu(U`b0@TnA|#^!GgOV7#p<*}_eYi%tA2uHplU#CrI`54Ez75zNlV9QQ^keF^hfGJ<^2Db8$cPH*!?5clu>@+kjG*|{oPFH2L$vdG*O!E_eLzcvo<mvrXpMTdxP!=pRP*~cR#Q=2<C;JzL|0@T`tZNnuqbFSq{UGsBHjJ_;TbwMKibP1isXjKjOWK=s87_Urmf1*H67JsnyX%a&b%#-!RDhYg*jb{yp%65}jBz|5AN+=hlNiQ@Iv*oeBPB=P{&cG)ELI~7`7Y~}_f*{@Hm(poK$iNZY_NOw6j6a=F#6tRveTWw?J;Arq?W(-va>uN;(KHk8eFPdN3l>mz5_q6PhFbo;K6Bix;daF`$CMv=0s%{zyHx=fpCL=ccqR&w^VI&-kOa`rkkImRbJ2}31DDBvA<PP?+J`dDp@~GbuK0gWQP9Le6lI&?2?EL}!RRR5U0t+P#|diO0VT^lD{4~66j}sMK`ZqJ)(}?Rb!hdWEawu^EyFa}P#$4ybMzhfB)_D;Y)Qg3frI%UKeAIqKx&@=<u<+<SMXjt$bAC+7$h1s$&X+@nBR~!Xb60|1)s!Me2>Gj>+S$J(oK=<v3=?khE&Lx2Zv9mSBNU`($oNcEtE7P_7Coml(QG&&%j~2VLViO(YAt?2r?9QPy_M!`U}B^8hm$v*)!rVELB$Td2;cYf^Z|<O24errSB6CFFOC2P+y4cp3OuV3&g+qjYGv>ujjcJ9#PddtVJ}At0u|oSkuC*!o375I_LT-nqZfAoDQo?DlLR13aU?duY_?seo#X64)b)hHWQ~!hKAU^?jT?*asVQ+H7PrNrx{DTmkM5LOy9Mb^{RQ*Qjp77Fz7b5l+UbwlBwo?<za8F!56q3ql9cApPqj6_ka`q*9*P4VSiQ?nbmvpEZX>iqst?h3FpvP;tA$8Z641sV@OiK-P`V&o+>rMDvLcQK1c95LOqlUgKVD;k;-OOGA*;C-T7m3w_At2Y({B&mNl!0cwMaF=@71NIjRPim2ge02M0lT(Pb^8uKj<putSuKTapq;;pn~=>MHr<pYMN~oEXV!1Yogi0}En}zgamb^E-rq(+Pgg^bzi)tM1gjo{t8)>+Z!2qjcZI1E(cR3?GEz(sK99MQ2fZkZ#2JmYcAF0VGm>;>b8!sw@DO0uNoP^+=Wx94>1GZhEK92pEfJO{p7$M+7Vu`{(WjJ!^YQ!T3DD?I*t1n(g$`aPGvfP<cPg0C=&34mMO|CU*EBeob8p$|?b@C!J*;&oJqQ+<);0YiZ7p5kh#g0`Y>f4th#w?m9nY`)Fj<h0MK4V(oFTWJetJR$i+wn+&+@A7m7<V<ZRCfO_+Yx57Gm*=H1yKEdJvq)Py2G+$o;UI1JG6BqT3wSB`I!4LqJ{=kL1p|epD=5LVDMk!pVAA@WFrN4*~QON}jGYljjT6^tcA3!OxF2)XBgTumTwoE<?lZartfjn@j2%aCCH3UJnj8f+wrhySid{*%T?KJ}3P=phot|A^`lpzp@#>Q0=Dv%XIkP<yuBS9%X(GbeuKpYV$x)*OM3vQ4>0^P4gCM+Q?VryFip(+X=A;nn^2H8dtY(|F(C#BbZHWA{9315B62)>pv0ej(95f@_}&KWkL%0n;+KYXv??yh{xLa5`AG{b!OL*=-A=AMCSL}2^CsAO0symt|(h)H~56`c&R-+>(asYYQOv3vfKlG|iR%K{gIkTAI~)6l@6!-Op+;#mkb5sS-XpFeJeU~piZn{%RY=9nPeXev-LZZ{35511>P?L~tpHZbDPd|a3v7#>Cln);pa36#0wgUEv|F%k^|5GPKI=krl!J4CQw-a_z-H$sq?WEeZv%T<=J1ObEFs1h70Zvr6#gycw)29sP;Yf`vql8dx)W=yIi>6ef!4Y`x+Ut~ki0Nig}>_Y()>Pf4%lQ&R2XXKt?G-ADWX$zlT^|N%G*+B3>?E$Q+-3-n#k|o_zvDyhG010Ql1hNxuFq4V7ZSETN_mRf#bo-~*TuA-UM8Q~3^K}%>FbCLY|G}}^wfddmX7;f6zpfdo^`FYh#;z!tv~X}N;f(>dTsVm{2xguO?9>9CP{!`O?kN}g${wcv)>6&i4h0;6zBo{=|FNglWI6<LDR59A+QV8)ZvyyiD6Se0RWWnP8GZHD&4USDQxsATu&04GBF>=pS8U*A#~0egQ26e-t(%$*2ZZDs!)^CsNnppyEekMcE5p5|zDa_ku^NV9b;_fTAP(R`23Z0=?-p$Tv2Y937GVBf#u6o+dc}L5qq!ud(SkGlM^@$K`XWzG7{sQf`QU(0W!+VYmgBxBhG;9?P@`kbT*6+7GxXNk$m2H2`hHsn+Zqz1{U0w1B6ISW0zR|udpkcDx~K5FMLa)8E7F1iPyerF2~4DU%wb#KTUM`)v6HqUzbRE6rPJWxPR^ay5-f<Aoo7#JIX3)sR^=T%bKQ-6A?_Rzrm%kUE>+$d0gy#{^ag5H(t}aR7p8QmZYfxyoga*C<J7k<p(tIQflP`G$*@6QH3Fig92=YKWJHO{$?Cz53?<cFdC&Dp2`E!DVR129Ota8X%T9TfSV%rMG9h@CUZGB0m;j3?P}d;u(Jkq1wY(y;*K5GrB0k@*2;%?cVJHxLWX1_jJ=yJ09&+GN@JXIm!*L{CLjlf}C(^T=V~}95AjQxUCb-#^#<9s$<uRbAL4?SbAZu(&HEX%OIdBQu#f@;T@@5fXC6~=-;eeQkTNQx<6F0eafr2o(bkq4(?Z{h16T}s%Hiu@h9Vh}%-qfpxBeyeONCDVbp_8#dT}j!E{%24ehfFXAPcT3rX*2dvr&Y1{DnD0Ip=U0{*yoG51%lNpnde9W#`T7!$y#E4W)YwLCl=0$c7P=TR8}@Vc3-z*R?b+~eJ-JO43yU;52z=}B96{bR9U@y4rLixtcH7emi+Ne+TMmKJRGY3*aY96Se_b6;eg!&@CGpK5zXMY2{>X-sqtM@{kaX3Tiv-+!vCIFNU1>L>kcA12%YZ+K6GLe!*=3WI4ps0P@dY#UG^B)p`t$(X)@l^Yr@e5<t+`XFw)-2z&ri(V>6t`0)euZ(CX8ln;;Lch?#rl4~q(Oc+|QBHXysr^~sUr1y2>nE65~8Y!`=wu^QxN|N1A0t#~V>1NAj5YbP_=3#1AG1@35(=9e}@OhT@I&Y`-{6*K3GD~o}YjWiemtnqxLX`Wy7S)o3sAISt9^yb*(@^yW{g`6-$OauG93$!n@&rJ7YI%KL7!BsBsEsKjLNSc^`)JE!D=O}_o`;qn27z_T|>F^Ss+{`hUASg3S8#xJp>k*E@(>}MLsivy*rzMV(OL0)9QW~cCy47WYYbBR+qp(P-fmKnr>|ixA5=(j1znP_4J&?2lK}RfQRL=UR3V(V<-O-;n1i{{v{lPLK%}Dv-RYjF%fv`!05Z-WLCIP~fZ<UzEP8u_iS;IkX>Px~zOhw|UG#Ok8K;+x9X@doIG7|@j1G!}zf?!0nxS$5Mbvz81m~08QGekS)i@*w}s*TCgGfgu&W|jl1FoNn#8b-DQ1@Vp|wETt6f#Y2xGen7e;~-$*dNyHW1GDp+3$yPhyH!uP4Tt-pDan%cZAl7&i5Aco0|V2ouJE8H7Ixl5{*PPW6sl1JQ}4)y^=v8C-#bF>rzl$r9r|7XzBu83cVSo)T%f~rk^%yG#EfB7HEK+jdsP5XWz^X+4W&t4M#3ROTc12p;AR$Q1>3hUipKA%y#~jVhIk_rBN{F%?U>npspT4A<|hp$O}$o)g7KOIh=K*yD-T3AOu|)g&2jYAy>?~+`}YMjN)>4qC)as7EbK=ALwX!xG%e%<LbzgeWO#-X|CBpyv=8(JaU^+|L+<g>g!34?EhU^~NSkZmM~{Q8$A28`gvV%HE?0S9=n><UiA<>3`PE7>UPv&DN!*|9p*6a6e_;!b)6<6^?8^lz!Fr3)azTG8m(it0KE!z{O{Iu(Y@<H0mp1#Co@b-q?1BOy>)p~#{8*0{^Kwz54U~U|4yC{}c=33O1h5gdPDl=0yo7}X5Cn1IC=46N2{``K5}C-f#TOB?y~geY-4hqWvu=!g%XOgBK=u?G&98okBZM7`M~xmq^-!+BlB4x5h}#Z5xZ2+01qcDgT;?_lu1M$;%V%*~E+L7WM;YsIke*`RD(Lh?OTw{x7Y4IN#m0B$q-ruAqO5TrI0vRuFO~?K@w(6HDvE;poziKn^*~yB>IdTr5jeK#q4v13UUTRejdi<XvM7{QtRiB8L6c<Af~pT=+iHnxp~l8fSq8##HTX35>jW?1&!m`8cf;&F271gt#7pv#q#j<?xD>j=RWR-CW-3+RW4;e$)QP_-FLEY4ft4W&xhOHT_ucJuHu15dceYWUw!XPlad;fdzMydno<3{~R*!1U;LAW~oIYrk+R^!f25}B@MZpYVi5%**_+Egxf66*a1dr+uw3(_>HUB{(_X;FVcD5WAjDZK7Cjd7lMMMBb07C%7FdYDf%A`45u(X3E$kz!HZxCB`Ob*xpBE$<}5(dkP<m0(7>-z{+;~{C3H8><eMQ{>%2tP5yp_d0g8ay{^Fi8hOg)G$$h{qP@E%8v_YhfYpFsBV)04$w6VG@HA!e1CAMCfAba9~(z21P;vodW^QksvI>Jk}n_c@Gy0Asb5&RtCTkd>lVvu7jMB9CdRNd?y5s*wV-39(Eieh)`k+ADveG?SkjzR8x!#S4_{a(=p}{>XM?U<3zYvBAlUa0bKY7zzRT)46+Eyh*kI{uezPk#d8SdALs~^!{xIWrwJpxe%OXZ`d3cyA|JXjf5~%d;tQlF(0P;31j=a1H<dCpCQ~sOWP$Chu{Fjs2BD0AK*Jb>tZLE$iCS?A3kpO*9wZ|z_VGtXOdXc3{q~SN=-TwUX79uxrVtS$BXlgxJI8bkv;``nieWdWtfK(`E+C3I`oi?bd_!7*IJCqX;(;W5uk_NDmHQ+yq2YP^NiB>qjT$Z?zvt#i!KWw;hBU8TYcIg0PY1S><gO^V%`RQ`*;}%$g2958AiB@ZxSt>}Ms5}El#;xlsov(iJzxu`O&<cU-!3_hIF$)yHEH;lwVU=%>Lms6Hp|3neqYf=Zd2dScpMqeq-VXv7OaZ)anOSh{&ZHZ#!6Ac9#DkRu`I;pB&{FcoF$q(;Q9t!_fVb0hJC`9`Nul%hqE#g*)Ws-hL%SW;RRUaUpvyA)ZRq$b-&KuDSgMsLmzu=Xb%5?I5Jn=;$ch<F9WQg1BLLf)_=v-#4{T_nQbaWj`$td%wNV&3X+@zJ=K5%*-v=Y30A0p4wf@{C*wkJDUkhOY8I|#fqs6*G%z$&b+H*u<cAUjv;FG|!g18y9J{qjJ?b&5@kY7HGEK`0ZeD;5h_N8n`HIvq97vcsA=gnm7x=*t6+jf2q2o%F6~aK>NfdgdImF%tHf~EpO!)=FbZV21I3>o%zvpAUX3y`9iU#~LN*$NtKzsvsF8f-f$+wfqO-Loqf%@h7Q4b%oE;|`45;AG)rZI7km3`2JUJz)>BN>zPFh|jqlj8tP<NyR-k#*$vQPQxmq^RYf5;P8yy{B%aYhMB0RnkYR|G&n$aZ$M{JNg3I_eG7+vV#vKMjAoW#&dL%I?%zX2(Gxo5hOUM+tM^oCp=#8Rz}SrXWh}g_q!n)hMo*62XAc%F8MNmE)Bs5_J4v+sB%>h7F_d2bA-aMyi2=T3W2V)m@r$v31EWbjYbq*>R-hWGl7WL=ulP}V2H|qv3cnOV~A6gbjv0f5gG-Wq2VbzWsYA%^3f-FsnE(R4e5kbJ$sTk_fQK>q+~XvLR-IDDNqQSF2j1!mY*E)J%(&d!oSNuF3uT)#`&l08*bnDG2D+p1nPU^nVuO@AkYrS!Nf3w4ZN^x1=)%Q&-)ZnKQlhXo~fO#R^u47px@WK#9T2*>mceuSeK2{$I!EB$<hMU+gM6tGg-iy=OLi8^=b{Lfn%0Lsh?{#Hix8)K8>*XX+dA+NUHWXBQ)HTR9KhxOtG1!8L|W-WKU2PBZL~??HPm2#822wdI7<&;K4Ul@aEq8dB6e27+LfImy|WyZyLYZl`;sV=;m@XAK=G}4Om{7NQ|+q{DK%J5si1Y1C%fT#?nG4Ae9>dVsntAz&a8I@CQRxP4*~M{A4IHl`kU_*_+6yVmzl5fJg#qH~=*OHvpoPa}L5`FW9%d_Ijp&mJUekanK5R&NWA(q74V*G|L74{~DXYCgy{DP_$t@SixKovWgchJ{YJ%^7yyzUN3cB38<hxQk{IC4k$0lZt-yzVUE=q95?@s^KUNRw>aMnXSt5u;|ne-b4^>9-tULO1Sk!z%OBX49SUGeUd5U}-*3^D;2HIjhYH;7@|{$h>zv1zm<Byk$Wz2%{(T>8IM5ddIGZ{5HmN>tE;^+K{3rM_YeM83i$rcZ2mV@C&2W6rl_LH%kQxGY4YoNitwL&QH!s{MnFxXIsG&BSENejs0bwZ2A%hSh#7TP6&}hm;(lA3LGE$ftg<%d)>GIRv6I8EPtcV60s<+6znoe%T7IYoDKo7bLn`j5`Mgu!y_#e+K7E^2GU1l1xTt*@GN&Q8S7#_6nyDM(Z#p!o!vQ&ifvDj3D*mQzVW$4-`P0kL`RS9dsd5}6CsE|gJm!eI3*)|Ao@y?Fq6BD&!3y1Bg{xosliuxU>-Lb+|J-kO1GL2nQK@3nZBs*i66oOP7wh}J_0?(q%>sVnY2@!S4atc<|teRLtE{PC+qX7XFB3{UfJ#e%J^aHci;HQMN$7hm}q#OpA=@uU|f4(JT0NYALQW8^%AKecI>Ty)E3turLg5)TDG3BV=oOACcbd#-XAXqq)YH}^s_+d27B0Lwvq$a~5dYCP)W|z{sBq#Es|F&fUGXX-w;L_tFNSxG4B4YFKvzZQ(h`!s{ih95o%OHsyI{jh;1!-By!xN?~ewL}C8pK65-2^U(W27YQPlMM{?~lXfQ@jO|!6LMO|IxI*&@jo3reArH2_6t4=F`QEN!+ktrbnVt5@yszN(LWo8<1N;-ID=kxG;J4BAZ-p>RJ`~nsch$>yH75BEzybJ%0LpAYttdOoyq!r@;zqQ{aqO2Se^Cr;U9oW=agr18l%-huqHk&GAMprPz`21&PdOKnA5j5V8~gf)KF~uNg*yS|GSVn0zlQM|yBfl8uUen_0}a#D<c&Qdq&Sgl4*Ugb$x}XxgKtXG~$JYAViTdm1Ar^B{r>e^2FEawB{+MXgMV3cOxiB^|`a8^k_NmEKhyEhtftuJe`e_w#B1JUvVM_vd1{9z@DUc_p_Y^d-c)0P4`t2k&SsbAlXLL@Mn0L=RcNE$X<yG$*&Nr^Lo7Ua?|<7fjGtovhk>I6S6d`1d9jPH&<1vYhW1!=d>Nb~%W{C}`Q(;Ud7TxP`^l?>aMt*}w>hX$d4}4sXZ9$eSu%O0H<BOs5dG_m6!hEo@f|lyktMGiI5X9~%ebIB3skL##rnv$w*fen8`R`1&y9U|!k+%hle-lj-y1sgbF10y)hB){D^i5qI;z1<X=E{P6E4v4%i3MaT>d;0HblWR4gi8w`8tG_@S}fmGt{7Nf5Lmdqysz$PJ0BwhY02Cg5t<SXoq)N%WP4qn9w$p0#jycRQ^AyQ6K7_SRtD||WQtU8<|8m~;_u0i-LFy6sOf1apf)1yHl9$-)oLGup?p)^H@mnIJ{h|g}^yg?_*5c@JOR!P{PF0ix+)DYcIgDJph8i6C%c%4Swgc-=Wp;_n8Bx>)EjI)b4wZ%o0il~29lRs`WeNIb|dw!m!V`2WwdVL_G@rChLL199#L3GC-yP1{%V7!x)n++gXU0Vmt<s#~SB|Oy}=-NCy<sE2t<<9XV<B@XXd2=`BUc=4QB?YWDC%8pYxc`FF?<^b=@d{ziPnbmk0}utgDRJ<N`4%oe#o0xz5Q4fCT>E+gptYxGSN4LdJWqBua;8%Cx=6tax)@dXKzsswz)n-u>)V)^J!sI*!qV;ob+8eYI#KdH<~RV5H$g3Fhu?d6VU}pQfoJ-WPvn9*5C6-3ncer{+2&S+sN4(}BhTmCIrxTOHG)=U<W!&gvx{e;HZ!j3`qQ7fKb;xAPqL;A7&aAK92ZT65eL-G0s7DkCOZIYh}#$dSg>I255Qs%8ySIb9T<+Ln+5Q{O*)%kk-4tTw3waqya1W9msWOfZc36XSKA$>{~!H_5_JMY0y_eb1SU9zs>-ZGOg(0Z9N{LVnTn?^ljXXL=VHs2r>a_<4LFF(8pJ4EtEz`{OZkY!O<x(@c;=XhHKsvSkmy*LR>5E}7))z4M&ikNV*xYR8xa{rXErfo6i;7y(-Hj-tLH9AJ(nXYIK94+^yVR_3}RS@i5Mor@qlx8{$rvtlTP=TC;QHkl9Xt4`~(X3t*R4){K-wvQ_h^6AtHK0Wej5q4}}7eYy$@o2@;7&0Z3N@+4U#fZ3hPt<TkM2ItB;VN)8+#k(UlE8v;jX&;($xF;VH%m{Ceon$e|@;T<%RIn$O*=R%R0KnQyho8#ySClFR3<UmX^iJi!an4~Aqgg8}1<`n=WoCRntj5T5`*`pevllDq1UHRDBf5!s~7!2v^v=Sf@%F~UBX(2uoWOUR2N~N{npJ5uD_vyVKTRucsAmVr`{l#-aPyhnN0oYn#sD3Ga1RxF#jsc?CFQrtmOSUB|uY&|fqnB5jHu5>E1PKosT>r0<QW!_AG^v#JN<1ABA`3j2&^hUx(td>KN^&}Y@K7ZT8qsXY0KtIB0`J(!KdYy^J2~f^v%Htn!E~o5RqHfFvo&r<_)f6(C#Zw8687k;{09jR5{CLXsxtbA8+k&q_H(%_6+Ow;#(@eA!^DmYeB!?w%mxav6C%kv)CRV}RKS3UgM<bSQ9~j~g-j?Q0RtF-NYz?Ap}~QGtZ_c3*kTAsguYg`gDKU>0S*4U;Yv~T5>$XpcucR<(u`Ev@Zhk30|!L^#8Tgj>(e+Xl~$4>fPil#F^!-)86GG=NTBbm$P;$L3nUyl=Z641O?&7Bw)$&%Jp+S_WVAPa-#S$ytX+X}I<!~9iD{%1SMQ9=n^AtzgB2MwXSA)gLqTcQ;Wh0;j{fzj@>DW)%){Ymqm4@iM{2AM4b7xw?u+uCFJvmr)3USfRA8#dJ$+r@y-Ou29e(8Ysq_rpr7NFw!&OZ03t&+dRm=8@EXf|}bmpUCn5++YJ^Bo^j<u|PgilylpMA6>@*?^;3*<5l`Zq<#n>6SGwYT|rf$rObUQG_Vw7lt<@ku*iCgTvLZ@P#^IX5WdWpJoUTWNZ8_*EVzS%0{S#1DObD3!*t!>i^d^pQWQ!OZK2Zp(PjeK=R^6wxv!G^48*5u-6I9y&W!w4^e+KB>L!G8)gri)n55()8J$t;ln-csy~vkhb+kRnG5B=*<^>X^NzZ6Bg|fi>|m>5(xv@BhTU@5-8+K-%a{z`#4c2sHE+TJ?V?K(&t)(4oBUEyveRJ@`^pyhvntY{C`)cik&IF$CxMhbY|>4V8xoVB|DZD`{n!`bp12=<cP6x4BhTk>hNCw_i&9MsW5)k>CH-#KVZ9#9V_^*&3sf;rWoVIjAKc1#(@vx!2CGKT^m7J<P^fNcC$jM=j{s>({0S4C3*M)B&k1_aX1-v0iSai7=7EpTy;jt4~!BsN@Et&7Ws;9MJK_5W+RCn9aqls<zJWkWm%eXT`(CoW!KBD=Q<VC(<NG;E|Z5<RaJGzrr@SUjU~ab+JhH+tK_iLlG7NcElE$nz&Hh$p)elQr8z<rIX+LlkGgriHE1QL&((Qxk;``-yQS*!EljLbEDtt_Vb9lAvQ~RfDq#P!s~>r{hvoZwT;B)2mv3_+J9?W!=o<9gxwA&go7lMWEdHKW`p9~F?(l>fls=RB_c$v3@v=#dZa&vHdKN1?+-HuqYY`9?HVzmC2yjkXkU8?7s!z`GV6i_q9O{#X=8JuDAGLIyS#Rt+B2xECeRB6>Ys;{avBVc$tUo~*T{95LjyjDP2LK7zU?PuNUg%raL`;v*L0EXQ2($bECY_rQRdg=PpmSAU9=XUIte<YqN)B0I#l?YrQdHRLc2d{*-na8~mS|m$iVcj5h$>?_!}`gxa+vD6vL{b4*K7)$J~f?X?9ym)dPH(;R{MlZg~ny^sbp$p_381!$<Xq!OF25r^?E^N>SE$lE^IVYvhuHq>uYksSVTXONLZo;T3S^n{n|fuXDA#|%@G_m%8zAq4Dv<#kbH;D)jEb#Mx`2aL_}g5Ow^3Qh#Foj(U$@n^{Mm|F!VoWsGv6{opW9?H?e&CIukc+0_(HxV#em{WDkFnoMatN?B2W6A;r*U{~8N>6wgb>db~JmZ-QPXS91HTd}N%8U8?9Wobw}}@kI~z`rv%7(pKfH(9VA<%{*DDF?JhCS~68<uYb$g;W<A~@To&wi52OcLgA99^*qs_#3a)4(pJNUdpdU|=Pa>5U9u0|+INec6j7I|Pa0H`FPi><VdM`>{wnQ>Yu$vz6<>7L27l<P_swLP=+z0iH=lEly=5d521bKit}53cjSP9(<Y?L1E5STjZ{WFxcXpO@c20)r=5mU<lu@0NYc67&++aaTOE6cKeSJzG+{u?Kn&Xv+qMWVN-#nnbzR;+Ot{PxNL&M{+3MZ>XtP*o~R)H3-EuQr%%Zi)LW@9yFWn@&ES7~4crFoR50eX1BA<(zy;J0j1QMsBEnhtM%U_cBbVi?Ra3IeOgxx67~4bdU7p&_m6h}Jmh;Q@pJ$?4&`o|$Ffgb<TFoFrQCk&!X8n9&jKKn7O8=ypu`v1!f6CnuA9KZ$YzIXQ{1{Y1+6lPvRJ*L7VN)h=`JPLn4hR)`bJsAo}<>%#S{nf1iFDeA)2P4(4znoL}Ff!O77RaI4zXk94iEb3(&D4`z4fv`zWpllMWT2ToV+nN@YvrS{0$t7kjqaqcts-mj4s+Le~QL2hUK?>EJ{8SXGY8jZylfbMiF6N4)t@)69crYJ@2d(9KKou>lw2r7rQ<Io8x^070Q&E0+&=ej}w=^^Gc)(4TZ8*=056UtRD0}W>tq?nHkFqWmIdRh)4u@(xU7BtJI7%&$g8BJbacr6Le^c`3?rl@55ZZ5Yx|9<2hxC6+Zw(=o@kY-zmZA&^{)-qt7hSdYwj9OQWU*1E%p+xmE-V*Nzu$TR-@_)3{=bM?sH1*fbgw;2hA-``^l62Ux&)(#?oubC`LMZ{+KXDPd6H(9Xe1mzzo*laWVE7Y>svJX`1tAJouH7gEC3z>l(eWsm20KRCV&FNKmaTv5=%ug@jy?Ll4B3F<4cuGP$Z>jl!PhAj3NvS07xJJ000mO0F6Tw9SmVTke<AK02&`uNFqWyl7*=pw}>O*y#C~5Tu+4+5r3@m?_&v!oCI+d*F6~dxC*%WER%+cyJ1-M#;xkH4h$I-vJqAqP3H<RFNI^$Gsq=9;WX(96WvV!VqQOG3E}I*Wp=Kg+LW{Hy9*-b1<wyq_|pOG+YJvE&PU+dIb)BQKn9<%^`danJ6`)JMl9Pq_+fJUm%g5o5ZD7-<VvdFUMV-=dDg@^tYhYX?xjwyX?gx!%6<!ZD;LgEfQ<JU{btX#fS?N+WOq&HM2ox8A#{G~G)T_{U$8Ld2eX>(%Kjr3kGty{A_?0*&(o!&lH{gBhF^@O3Z6H8*yTEJ8mjI4)UkPAi@N?)0D2#VD5MIsu;4LmoNAZQ0x2(v?3x_NryZAWTMLx=AjmD{Wu+~GO|=0HlG|m_Kj#3&P-l|CHsNmoFxpinmCaUe*-CX2Mi{bwV9p=LRHAW)u_c<Cv#%)Q2HSk!JVbS=O+M2PZTcDF9yV4Gvso9466?9{+g{iSOONq1&-Tu!Vx)~ra>ok0GJUr)@i<5!r1(bPMI8%82u?P968qLWS;K?B`Gj9o8Jl8(pUX`hKU{`)eEunRU>SOuq8g;_J%i(7_NseY(cxeUb7tAUg6SHF`2f!45m39Ow9;OzlyEyqd3H*qNZTrQWcMciF?KwoBQhW+hMV<Fkz{>M3XR3F3rVd&VHTHI;0d6EsQY8sZUFs}8YepGxGQ2)g=v4_IC!K2C8$a)`*0GqYCc@4>1sa2!WdZ|xit+}Ludq8@IaaePo7{Dc4P7NWEd=+RIeB5`vk2*#dlywt@25S+wr#tdtC!t8HWCZ<C&C0XZT&a{Rk^%jtS5ZhYG!Wh7qsb0En%JsCFjqyv3x#<fIel661+)KO_ZV26H)`@W^da+D6tua=D&1ud7>A@Qk%9=_aGf18&!wH8*M9hDDI(oD2Z3<Nc+J?q<)V`#_!m@ZrQ;#t3%U()K~lz}y9FJK^e(&#79nArk+FQAUlPk^FpkjCV=VD?EV}-SJRjc?driWmi@Nu?+YiT{gyb9*E0XAVUnRGwt({TLqAz2|p$}wt4Ipr&b(WA-y~%o+aW<HxEI4CX15AV&O3xv`oOyIuxDZrb+dD^72e=QUC!4g8HqWYG_Zf(tgNR?HTF%6sgVAio^K<+v#&dUTLzOY$4V=l`sz$b(T$sBM4^b4wzj5yhb-k;6fj|RZ}KwRvj>q8r=NcG>stggyC3v90j6R10|jNYvRa!Cs6G;B1`zdS?|E7m#$O;H>$^4D#=bnbzwt=fyDdGllWpy2x^@^H2KR9d+!EfsmAi<4xkO7P%s*P!TnIJPIAdx`mQl}_l>Jty^(VMV!@p&>V6d}aP@U;<YKjt+gOs$IN){f0o?@UQhUY?!Ss{E=OrT84>3sSI=$k$mzn=6))0Z}&+NZz6XyDer9S5MCxgO?M^>D87BYzpWLl!Wwa{wE{$BNT$GyXmA_diS-tg59*N&LNjI@>9#O+Mnj@i2<t=(l@hEI|J-df9c07F>aRL|@oF1>=?l7Xu?D%f>0GbzzD`xQGZ{ed#wNT>5Xw0=qj#|J-dNs-b>0&$(2C2=}N^frs_7Y1{_1naDB3CmbT-WcM7*V)CaGgBT$fA~j7pT(EL#m*Y<4?&(>zb!K?53BXVo3*`?&5-TsGTnv%yFx$QfZzos!V}Wr8}NS+pH=%y0OE{#E-P*GqGLFl3(xVx%6t!BL+Xt9MCC{B1<F_h;WD!^*lGi}x@0WY3WJJR8(V!)G>C^vLQ@9S-&<~d(vYE`la5WPW^xwu=?^lDAV;Ty1ZD;|RhwUaNgx$G3`vX>s`?>;o}~tmo|MI{GKYkys8}9Ck(9_Pd|i}V*C>W}*MeRV6(l`3+ZFN?=Rld`V}3{w9zvWSh9rLykbR<(%~yRq(x2*BNm5Ofi9*i3)O*<6C}g)1;vTOQFBpuBb{6sHc4GBDO7GnuG{!-A==vw^b~hkSc2b}VLA<bsX?fF;_(mRDF4`g@A)UVOUX|>Cf#<~|W24j;N1jqj1izvj#3F1A?*9n<TSq*0dp1ZkHG<{v5c^IrXsDHA8GUZzgJ1mSCC}{E=q_4wY9(i=d(My<tUQs)zt62}ty6UxXZd;>rL*{tJ6M%LTB3w%WMTyjIWGNYmgI>HH}gk<D%_)kZJPXEIWlKI7(se6{XeyW3jHBx``1}Li>BSHC$~SU=MeEGor=|@^V_f+85+P!OZ)uLI>Z7_R5UbXebsxx(fbK`;0xW<F%p4_l>tQ(mE>xzxUvwjEC4-evzLWdM^}qP(rkaytRA!UUG1NGM<)?0#XEEI=ElK_c-*g{vTV2-60K`N!A3bmo3LKo0x%ud-hLs^)V49Q<VCF?uYo5-<75oX-mL~qnz83SHJ=9+aUWK6cFQy=duc5qn*s`2_8ct6?5srjz`_n~4aqhfI!Ax&xX$etf*g||hlqA&<t2Pw4i{Gfi}i}-Pl{geFdI@}K~G_cWUS55JLj~VxYKI_td-pc1#$P+HkS50Rh`L*LxAj03WR2^Q2Ynly_Nl-D=+5~Y^9v<=Uvv<D85F8$FP2zn@|)BauNY-XB-0LHTalb4Fo*!IGlhygX;e#8Ift9O)`v0yntpX*72h^NuA#WE5xZHWf6Xb7l|JXix;y*th7x_>NfG9ZorVj7FchHd#%Tiug4cTsz5Nb%<XPlxZ$Zn8urQDmL4=`Z3aY*IwW9x_IZ-8-2Q>^i;Qfnx+|>WwmzXVB-(w^oJl#mpCLS>XUaLz38^i`0qu5=3@9tnurjk4@CEbB83r`^OmG;|w`M>docq)cE)&hgro%uL1+DHTn}Rx3>bDbxn>1qid#dKO#s>qi{!&@z1!;5{mc(fZSB{+OARF2-$@J?)$3nDy@SlY@Yw8pk0ARDz)VdZ@XKAF4qoLRxz>PjV_5^5(oeF2cPNyQNNnIt9l^rlVY|vAyM=&2)Ev@d|l5^O{Df<Z!2f2eAAu77TjOCiEb40=j`3Qq72S!5jq)B%NX>Z9~>Cu94EI5Z}DB881OX2;+P{1;mouTUCerV1#!e_UN=2kH*bhS*t4e}CJM6Rh|#cM52Bt6L^lzeXZrA>F#5p#f#oSy};QYgn&18hFoeUsu4YN)x1)j(|cR!DJ}dG=F4f2c6F%iWUtAsI$1`hqRMcXj5+8%qd@619I~V+iHu#ag9Jy!7q%*!Rv(9a&%`4Z$aV*ce-Awfk^Qu+&9YUe4jbOX{^LDj-Cl#v6uMlNf_@wA?XZ2|o@zZ=+18O*>UKVHps6b^Qc3IOZ}>Le5GMH7tqbC8WQ|N_IM837eurW*9RLSBcmCV)7mK0z7UW>|%pQ&;)gX?+`+kqeWc_K63&K(|Dbb?&VJ7hRj@5o;M0J?d41(_*LLSg+i`VtdW9*S3k?!Rdg}i3(RRWvfvS7?-^S-jfRnRuZP2_XW)$J(R>t0TCg&O#Muu`i_-T+^r95TS(?s0(8|`MRk7k6#!5c64y81UHo*s4aPa_ZtOATaNXxN=sfA(uuiAi#pS8z#RSZ%8>9Al})hylw@XXe<Gj0o9O63ORsD!JD!@)YTtkVhR2$JUgTnYoxo`7g%9Ea=3H&U#$d<nu35ki^qV?07Vjf^kW)5(g^1V7pqpyGDhiyUEMLp(Rzy)QH`ACt$yy9fYjSnU&>d)-5L(5{*Cab!evcq~T83>M&e*_%+L!K2=M@_Nj-fR1Uw$PfVm;2MQduamZFP6WCRC3(L!5j?B2xI@tpVMt!uyFuvu{1sK^&Z3zGVQ=^CUXcixQI{AJ>6m8xMP!%7R!I2hP^Pjkf8YFIvqAS)l7o>%KNFx8sQb~Pe%At<K}At@F|-LWzf6bDDGlZ@23h^Afk6jILH`JtrUa_{8HVHtqz&)Ya^T5{*Y?Hma6aP5KY2e779)s$6}H;S-7&CBF5qy?q#SE12d*~6xkI>%M?_PW(`mdJR5%S-fl7G&A-y*le8JzW-p7woo;y$y4na-S9Ge-Y#YbEPA;&fSwMg^z5yr4~3*Nt@WFjpOz;rj3FJ3*VI?nwcL7)>fJGk;`AdVpTbM%E*iC|A^Fq1I&JHk8=j0RYLyk#HWie8C^hEJ!iYrJX}q75-L1i_X4p%tsl1&kv~hk|Z^&K~1nu&Wl4jG;C>w|6L##G6KcLKfXhFgQ+=xTo9r1$;#}ngP3V3u}&*d1`_L)Kse_ONTIoW8OdYF>Y4>BotDSCc1x%@%rp9N+1r;(0@>PbRjv(;EUD|a=b!R0$bt0rbq&DI-%GsY6d{mG*dyu(32=L+#%@I?wK0S_A(`6O??1t5{@-%?&FFJzQq8Ox)l_UZjv=80s?lF&SPpz`G<Z$TW&=5m=OOSvuYPskw4yoU#~W+twj#*)`X!Aqh|qsOz(-f?f@7C04hmr6gn;zbXf!rp!$~MaZt)!Y$#wguG>_75V`s~g(KWTbCQzQ@p3cyA}=LTQu<aoWj@84VKD)^?aIJ?l$=M3PHQJ_L=V<i>!xuhC4^6Ra+BPeTGpudD~sfub0dtc8zeJ|hfayBk3nw<6@PhrtOj;E8qO+_{}QOOe3RWUS$RQPUvgR<JN7KZmbU^Ec_C<Y+jNm!1e{7A?-^D}3DFxbJ|vZ^tq7G78{ij3*h1tSTPEk);o=D>Kf{GOZ`)>6d1jz&*H?mU%c=Bgyg2Ci#WgzChDM90hK^k~Ddm)3?`FiYEXBK)pD7%i)5)s)(PG>MVRg3vi_MPvVU1tQ8Gk%@bGG88teMV-rXmIm{gLYOU{j$^6HEN*-i_Y7Q!^Pf54eKujwqn0!G!D?>~m1OXxdjwfXD440Zv)dZF|9WQAKIKyL4fHyQR^4;jXpTXAp*NT;A2Lp*dTf0UH`Xhwk!^ZN;F0#sKHdLbNJztbQB`pI{po;`ZpUt|#Zr-&-s%UCI~8FeQjRbc+UjmKg2B9aW>p4}x}sLHl?qqRY<Nm98k2j6rdNbBm}&JKXYDTozqyeC-`g!pIeiz*FQ(WJ`85nPLC+Db(|cw=@G?iU~ZcZpeOlft|${->hN`jl-`RIx%r1590#hd?IR;JYklPIp+MX)b4GJ$Gg<st*vIbz?v>BGX&f_nnE1zs~3-8QA7OQ3BZRz>)*~!jj`0}au{fZFE4Iar$r1rthD^V!GB!`dgv8;EZ)#<Vh}{FjKJ8zNfwx94u=LIxp>x^NmIdqB+UYrKNT4S&>|G-rA8eHyMh_exb70oJFkv~6)w!hRN;Hq`lz+mt*TwdkRoQhA>d|hEk<8+9yq#<6G+eqUmv1rxeb$1FrTXFne2FPMbl<h#FDs8PRg#~w#JOpfjs}fQuVn9WM}~)!W`wKMLm_%x;V20(w;^n%;j;b`}KX!<bh;zP3aF!*^n>!l<MHwgAzT(B9I9v6;O~-*f{mn3aTP#Ey@r&%?~vEARP*-3fwK?wmn_x869H#p=6()aY~DLeTXEPMcivu01wveZ$wUiQxuRj&an0~#@0mY*G@xC;IM*ER-v|r_pnq@y%?x`dSUMjs)n|28@Vb;O?Bn6G4WT+E*34@X_TjoYf(u?P^`N(Kf;ChQ1^B>S|}0;$oJ3~kaJRKxQzkiBs-<PnVZRu7fr-8RHV-iYDQF3EZr1HcudvO@r<nTVx$B&{gZ?6k;;ee0crn9AwGGJ#(AX%pIKo-;+M;)CGIR^PA81@y;3eXj$;-AVV9tg0x#+6K($+MW}yVi(K{nRUd;LO<qrnz3YQjioFWzkfrwUo+S<ZLDcIgeD|xgnUbTO*7P&uG?@+J}tq-)r$mB^ht_a&JUfYZ*>F#PoE4*3ozBoC?qM2#hd3^|nyN~{|1HcHDgid@7OGcU1N6LRVp+K_OjPvVTVK<}{w595I2$@7uhp1)GaHM-ggYe)}uDGJBR!ln}seAlf8rR%CR0lYv*cnq`N1DSdtS5v8K3@GXyVCZI-G4*6=M8xhDzLgKE>TjyR=3uw8Zm)v=yrxoPu}@a+>$=lzM&=$bK0;AR1xtSEyrFXy{=cTPX5wRDvij(geLHHtHckvoaZo1`B;c0x~qFqYwiXL^s*}2=_=r>A!Mk>PWk41bD&H&>jP~o1u-);3`tT#TzfHc*NuGy&J4&7=fo^Np>{ocg&5MJ)9l2Uo&wq@w1Pn>U~AMQp9lS1Y*Vy?NW|otX<fSm3N(E~@5W7N*h(?_VmDgUyc#BwQ$KbF1Gvn`3GGBtWGeTDE6*(~Lc#u3tWfl?(EE5e!wpv_at&vT1X50xTE~9tSh3{F6^LY2RX7ky=j2xBD5Zwqg<-T^asr7)^G{>K#8a$!<HZ)j1Wnrdc9Ia7l$UN`W~q@A-w7j`xFgv?YaZ-lFCeiQ=6F4un-oE%5$$qe9Adma+9utx<SR|GY}!#QL>tP)4WNi9P7!d-2`vRwx@nMk3yy(H&krn<giS{bLNX}Pn{P2P@^*kgGC9?pOk?<j1Ird&118H-(gbPYY>WcJk`1B~4rWIxJZAkR#J}xdbG{<5b9Z+x*#P;7Q)B_oH%^Ac2Rg_0snhijHwp5Tqs7!r_I)S?Z286IUdHXQj2`U{`A-n26rc!-zTgX&3?lCu=72Jw^UtsZVOm<erEXO$ipD<dn72eZ@XH|?lh)IWd4n>g*Za}C4a}=CHb)v%sW3B;%FsX<TXP3~HKJ7q>^{Oeca;3m4&pjM+bX(h09>6xcAS*)1RXAVLOP+ejs1n(;$u&Ms`yy6>={6hwoRu{T`}4kv22xtOgjI{WfZ2r0M@<)Zn$zhw0KI|uN=@$4~t)>F#@63@DY^}tXmKatc3dGyIU+Xd<pp^>fmA(n!ts{6Xm@$K1)?7=?=JopkEQzAbozv?=xhX7wDVF$_*wT(cB3uNd%j}^Sa4fn21m~%+)4WwwPnG=EPVS`-T9IrRLH4dBbFnire+v$(B){>uW2?PQ(w&TN1TiFH<3GCnZEe#Da(0L>33OkS{LG2hC)kv|>e47z+d&YsBUJC3t@+^mnMm?B&2mp(&i{&yBmFnQ`}Q<Q<<fmQ(*B721`?sqm;`9g5}L%{<OPE2@kQlM4svDX0tv|JGEXR%%;tgFc4i<44b>q{BET(DWt$Kq3sRL+qpL4>u{`S3w3wB<`U^e&gtqtlL}Rh?!q<&K2bV-H(7B$I!+>A?iM6lG>}e<Lt5nfZiGkGCWDdK$$w5v0j%poeBfD0$sbgfcfC~&zs)sJXWS}9jHo=e{>4Q$faH<@J{qW2&CqjXC6jtoB|;i2r8LM`%qLE4i!BJLQ_-0n#3ET#9@Z1<a{KK!=rcab45?XrV8hRm$3luH4%7sm9OgoyVxa8p4H!z47M7!O@lq{1UFo(7zvR9?5{r<IoyZ`_IZWrB2Fa<UeGQw@?S)Pn>a4j4Wg?b1x2I#(ZwhD`B_A*`UyD<EKF<lbPf1=!Zu=7^?&oceTLs&q+vwLTeXzW1C)~B%5hgfxs+L#r@q&KAr$rg!*Z7k98&{GY!%K9UTI3?DQo&>$FwF^&3Jb&G#PJ<Jc_}6S#QYSNM`@DMwtNLC<09o+dJKw8me+Vbx_V_0%M<!qcx7Oc|b)8f<{0d`M}}U={n@fu$>SVcnkYdxue3Drq^$A*n1nzBZiTH6;moZ9LFnW%wsL2^$q|HJ9g##L2ijM>`x(Lg|l!9xo75DKNtwS0Wzd0IO>y6Q$y@+Xr)rsLdnXUvIk`Mfv_kvi`y$>7OksE`HE+_fhVgH<9ncP6-2uCy|IM*d2C*UoGt)jOo;sdmFBh0db^2OO(;)Kur-6`EEn7kk!;4u!pr_|!vx@F6c~=e$QIGVSD%`J2Y$N<NoiP_FCtR)JNy8-$AfIcz2BceY|U2!P}LdD;P+A_mDj2PR9Yu{e8p;H5!{n|RpGr4SPt{mg=C~JL|U~8E`VZ&Klc(L^SPq7SnCs>rr%xT_<7*N2?RNQ`!en7$?JxI*qYf=Oe0_1k$r21x>nv<`9!b%tJ9)E5HN&Cw*WV2V;~JE4vXT)^WK1vs&nKMK*5`!DWQsb|BI=9JFyoW;<&<&2ye6Hox(8k++5Q$cZ`ZcmNG)j{GX)}&yj^0<lZUaZC3hIpBKeKd%N!E!Ad(L7Me*L1*I01Y&4&Jllijw<W)_=Y5vEoEr`K=_6VAwTFjh+E@RsrujTry*1}Z|&Z5#480x9Og(-I3k*x6hEN4))-2wg5%Ia9CU*3OE3zUAQhg3^?pK;jGKtToOA;H*fk2VPwl0*V<cK{~Sm3SBnaLHXlnc7frd!+Q4Eu=-Qagh-g)SIZ2P@_GK^N8d99~E|UosDMZ`RkTSS7eBJLRl)U0%yfFE;pMDgZ{BhY0cPVku?kp$V;HH`=DkVp58y&N+Gmp@uwzQSzeaP&7cqP{|rQN)FIdO9`D&U0o3OYQ20DLZMoSSyx%t=nUJ+PApBhCS`;VroVk`F`a&|6g?M+$3cb>xSPCa?vRT~Hj=PTxWy#y-=YLO;UIn!8X=5G~zj*81(1SEVk{XGjC<IsVifzmP;ezcvuS)#t2Gw~7;=?S|VSQ58drJK;I)CH<`y#3*^jHXutqIJODgG2+g)^gwMOMilN+X<xIICzd2&+mTp6EG#ULR?iM0fa^WrB{eETFOmbnwjSC!?t15-}|(?nbkW7|!(NG+*hf!+pq4G?tU7O}Ir{5dsC3VP!&0k4j3i4It8yiagaiCtQSa5DA$!CJq_J%OI|boxjWn=uvXQ_v!&dqvY9D<{7frqucgD#P)*WJ5wd~7Auvqt_~+?8%uAXbEYE$neljw);ud8GfG3QlAiP~<0o1~KlZu(<@kqw?<HbeFrLE$E58fT2U<IN!(BUvS(D#fSb>u=Vf^|I&y18l6$l~&i?FEz4pGi%QtJhTJaNH;$TFAEBhccJjcy)?gKURfAV#)5BZnHmMFXwju;BHOsl-bfMYXu>WE?Pw+TnQFN<TCfzXBO!%&5R-n{;S{uxT#uif!V)3w;&F)NB*=jOXx6@bDYjp7sl$cz1W`+)D-MJMwW3J2!CQcWbbRx<*J9TuWht`GGE`1}MTRgL45mtW2cT@(${xUg_`-4d7_6=x->*0?!pipPdAu1ib~oeC?SlBAj`v0;n<sxy(`$LC68e+^p0zs_IxyGQtvyVmR6n5`qA3T$AK@5a;Lil*TnM22#~5qa=u1d*(<!_5fMK4`LLutGJ(~jPfT@3`IyX=T*rF9TG2(1Oy$4%Jv%g|IYqNl%&y41|u&OXgJhL4|15H&+l7D%C9O)V_vju7A(A+%UqhVc4Iiv#+;@@?t>{j0ge%Mb-SuqgGc%@a#@^6wOVIR6_X<<M6^OjJ(0Ow9~Yjq9rCmFWPpb>dHCn$&j1_IUU8O9wO(&JQyv!Tg}Q>R-QeoCI~)i-in}l++2S^Vx(_H`k+&pY&3<1*dI&3FlB_$u7~mE`%Fs5FpX%B#O$-`~qOfoCnLUqcbhJ=BCjTN6C?)qZh!RuRTiHImW+6>33o1krif;O`BI@x6jT0XyS4sv6tsS)_g`~z!+*!%{YxS`|r^r9@5!*XPAwISmz#L}Uxu6@Vig*$zm@o{=9X4B6x4Tfnp$mFsu~sY7hTF<kc#6$b0>HqPebsrE)a#cg&3wh{=0-zfhXfu^tXRAggKexHugkA-vQa5i1~<)K9s7NMhLt1F-fvCnXVo+>D9^!>m2(5eCnU-fZoL)EjnX^t(m-BUkRYNM9Hr2m@{B|wC9?Vs>(jQy+q6AX<Z@Urib4P~f%cPIz097H9FIj@$&&cG=ZZ4}V*!?qS_^oYiFF68N$+|W8+5auh{_Y{xCcs$5pRH<T*bmfl*L&z$~Y+As?Bj!qM^T{BPvas(fLNvXajC^FD>~(PPC{#w{yRveU~LV?ZY;}lD^>b0Cw!Ode&k`viH>-qovM(s#Jx^qGMx(JkNpi+Ebcl%nQfn8g`X4Ijbn)bJ&UI&!_{^8llsTtz#>LdnBe8Qd;FiD@U#qPJ_fiV8FanQEG<Nb9Rl%d)r)dp-DzUfYdtLR(HIbdYl7hLd4IqXFuvtA?Wm|PrR{U=1WB`z_b%X@Iz|BeH&8Bgd4x&r{g;WY_C`nXCNW4ZF-8-bre{ThsSY{Y*k|Z<$77jTNB9Ifc1~?g8BpkPk1gI`yeAsyBh{(38_Hfc1Nvdffz~#JG^uWX3*5AQGfEJ!U;$43#Yr*^+y=ku@ny*#jKT~FurkIHa+p3Uq)lR$-M9N#qBIRfaQ`Fb-NF=oikduA)WY|GgJqjN)JX-KT~ZgHHHG#^H9X#|J=FoVR&<4_{NN%B4?CfGmJd74q{9{RHsOQ6r{xP<6*5gaIWoW+XC0V0|YmMHStrZ5ZZ0K@m4sd0|7Q$q7?TW@>Z1Qcb;q)X%4+iUGbd7k@iC4CmT8xUxHyu4HI54Z13~<f~6j8q1y>;GjqU5Ik0z^cf0u3Ku{37zm8W8o2gaURY0LYKn&#8aDmcS7<Oed7}vE&xG)#odnJAX^vBGeVJXWd1CWcTGvcvB;WGIH;3<neOi+L{NOwJFQj`r7%3R>85`nJd@)^=Tc$k`de^Ml1Put$qKVNQcXs9N!yoa$VA-gwr;byr4NRw|*Dwe;vo(}ZvLce+H%h8BC@pAW@q8JvC3aOjIIM=c7y|<Tu9g_=E{wOhpHnYUQ!=$qgN@<|v#CXY*eTB;v%mI}4)8-6FrMCmLDAOtayJO}{hibr*{7G#_L$7JfU=iCG4EH_kxa9XVs1#Rwo{Y%fT=7yL>8U&fYr@kVLva(Bn;{iuiV=XN^@<{A$UtOCVZkILs)~p=pel1@@X@N>OpF2IQ;DVvfi4X3J<;{B^+BwwOG?CWM}fywkKlN2j^7^Q@}f#FQtf!~csD1{3;i#aEeJ!lBLiMUF?Hi+jR(gQ5b}77@b=5h<oVOG95f?o)xf?(F@U}AJUKx`<BO^#(h;A34~GS@ykZ#9+YgzNT~FeVCzxSKA#zNZo)XyuGbd`l-4H2LC{0-ap<e;JW^ANrq?NoQ%wfJ~cNam{P>y2gp|Ouwjkz;QY;lEJ=mH3_GgWX2I#!+hbG)<QEX>>!TpY4x%Cnd5oYqpwxzKd#wc}f^o>%0%oxwKkh91J>C<D+DBmU%0-|NE5q$Rr)AQBnGAW?7@3<HOqcFeq7hjd=1js~&+W!4A(<?iJHN7$pXABk!Jv}3v(&7%JodIL{{g@nWmYO&VTz=6etrN8F6D?XiBGLUMln6Uh!sWVT-$%fT9#pH`Bno)QhF$PYqVIxr$$B_V*|B;|9Uf?Q1q;vuWs&QA2TA@h_QvDR)Qd>D3Szv@sg_O0yw3I~XjclM#Y8ZHyPDWm55Vh0-2VOB_HD8APf2I2zCt_3Lqu;Jf_c!r51GmXjP#&7-snn{|niNlCm6_%8Z%u-iC!M-jTi3Q8R9ahnC}c!N<NCaAQ&|AtFUHgkgZiBEsfF_l(;&VZ%$62oiP(15B@KR?{wKqZJJLTrALsH7jOD^lm~lloqvd0WVT+1a^xmJ~qt6q?D9CM8MT7Ar$4>*}a1HuO6?o;Wj3gnRgeC*w2(M&|H(QxrR-e{z?iWxq{j-o?xbMPDXj@5r*Nm!%J==k-Ubc91q(8GDu<ozqxica@yFT{myyjk=z9kl8t@IV5f668ayV9?*T7!D)7uCjqPZ)&usl)fajLhc&TGo4_MwOUmHMR_DvBht{-*6&vVF%Ys)5ok`rZq_MhE)s*T?f%+u_$dIcTWbhG?)v=y!1f4V3N<Y?-oJm;kvOXn1Vbm!|Ef(j;>!mZl@4cGE<NaSj;G8t{-J{F|m5aD!l_zK7gNnRoDCq+R@EC;f&#|kY6F9_<47YD{!1M$Vj)2b1;Ekc2`%Ad<S4X%Q+cvD%-RYEDJ31J8PJ)0BiJ;%W$=TOXfN&+r{_7+UJ`{%$@~sN&k%XfCI|Y)2H5nN*mEx!w^Tel!mAdIqmyM`7FHT60`5Ws|vy%%qw3_Sw|)iJXnI?klVqAPYj4m8D$H1x<50S3Ph%5(|Q8KhvuudqVa_wNSdu1KcvVzFDxl+X&#8fMtS$CV67?EDz-WmW~AeeyB$Q55tO1%*PH>aFFc>H4i1h{t6h2GH_~l^UA%Qe`bHxvZ>J2cp92sIpJC5~bS;ZF4V-g|CIBa1^&?VBq2Z-B;r1$o0K6Sz)ZZP7F1r?vfXK_ZiTP-{F%wUh!D29GZaG!7DQ)+<S!NAAh!X!9!4@#H9<VsYFgk5b&R|iN9`<N+p*8G{>Ra~cH^PBIFn6PL@T)<FRNHA!HFX_dcA9`RtQm#}=PQ-G98~&=os_XC*T1iQ4wOLIw&jBACpqN$P<mLy@!FGvmBiNnW%(5WDHcM56u1J#?_Q-+mD}cDhMD{J@R7cDp|~^KR!7Y71@g{0Z5Cfx`N2Y_jvFX0vr#Lw9oJlM#=ZdTu285x#&4-Hvd<L!td;*aB_Y{Bm&h`eSl3VtJ4ukZT>#>Hx<h^{z-bNGr1<_rrb6T-f>%l3dL?pVEA$k(^)9RHB_$&Fyy6IXDu?^)ws!8N959(O-3ivq^|NU8ZCMhOHmemLokw&~D!1y{5l5cNCha?T33lT;n=ued;@xhsth5_4D(F^P#8@vu^M>_g1P71aN~uFe(GF?+bws*hmm+&*@?+$nv&q41-$t$QeSk)rKtRcgB3?Tr^tK=%caLtM1~3qePEh)>Z5Dfjf&Y!p>gaGT#CAdDnlh_pz%UVcrPz>pN`59z1j12L)Jga(008=aJN*MAdb2`6qEljU)7iX*M1~~@^-)s&bGF)_+q^BZ2w#%x>frM#T?qwaczf#sY>F#+uSX-N&;?#F;f2%@o?f_&tNK7L7I06OR>b|RbMt%z3gnUipaCHD2|yY4l_PinZQ(+9qPie^>96u1|C(mW?+K3w9++|I4;7{|NR>E&gJU&(m}b&EM8kNQ@3CF>CaGl#>~lLo%P|O&@M?M|vZvl<m&tM-P3w(I3xZr!XGcb-&obM|+KM<De3IvfP2zKu2XhR2E=lKP95DukN4^6ITA~ye%5h}<{WZaJ&6TuY6HVer2J$TRAvCcqn?O+<wGrlqc%b|a^A>>W13j3Lck&NL=Z%z_qcL`9W{<A#!PoJK<U+U6<w)jHmHgUCER;hkA;vo!0Fu(f`piZ2?gk8Sc4SZpA{v@N@dt0>@lB-@Y=;?`u$U)y;1dOG%%NoDzJEm);CO<l&)tsQykm!N@bJK`TNw)2fQ2@S>?32qF42m$Fj85o;hILw{V=OP;<Qa8ZiYQj8PcbW80|b?1EXN>0v7rgD&^f)#%C1v#Uw8KXDwMSu9!NbK_(l{*x(6Sv239+MzF9W_XX0^BxXICST_+=zzF~6?cq8GBf?rEEYDT=?@P>-|5|q69(5^<fLjJ>PldX1O9m=3>lS6*s7Xh6+NV^S{M%wEZcoS12?qxOg0W+<O92FjwJIKvq?$af-3T1<h74H7O<IYi{(?@T$xy@^yh?+j>@%1J63r_2fP$^nk;|32s*2N|+0ej`DYO<Pz?mC8b1gn$m4)omeDVn>vlymarE!r+Jd&<qD0V<A%^iGr$6T+g3Km&oqmDr*8@DnbyhZ<y+4bQke2s0NjupGWL`icVDO*t?P<!}SNI?|`Y$&D62%&n9AhN|!fJ9aSWO)R`Q5rK_G>?(tzl|uZ4NFQO_`jq<Yn)ZEdD%ze89q@?9d)5>(w@f-(eqAGBj5(I@MyZ#6<H?6n*rVN-R4?vu9iH1cKtoKrl22lGd+Z9Q=+S_{VY+ffTwI_CiGp+V)SI^gfa*`LSy<C)<rYOP`XM<IYnxfd9Ut-stNWZ6$;?NFMjXe{(~KF5Fi5%jZ8LGwyn&YS(K9E=p4I3qmHLR#NUaHbG!*@e28!ar1%EYrrGl>4mDV%_hkxBrf!;zR;E?)i)|PC7L5{Du%d~57NjpQk-8KT5vkRvwQdT>Q0ouN7|wI&Zeha>vIN}A?b_Tch+q$Egp`AqCZL4+5h6BJ8YyzB#-T0D+K<`(ut*hTi;Nhrbe@~I)1+M-?m*iV8N*Q>MR{Fa;L{W}?LViw39~xl!54G%yc-qNCo=JabdNq|V5B!4)OFL@TsNCpYu&t=-Vey~AS57!Y}U40gnTrb$^Kjf@(ug8IuLHgsIKBoT7qi-NftJF%$I`=>IHN={MERp%1}=aNAZVOR#^e3Mm@53LDco>tQo!lS{}A96<zw*CU7Re0>?yHb60!86*E5RmG`&sWLW2uL&}euVNr;c5N*1#-LIV?HvwWgax^VK%G#y*-A7B<tFet&S8J+%ZFTL<UbbVC_BPgc#|p?Nb5vZdtr_Fr4`$oE22_rv*G`bvj=%(<Tl^01+uY7Kt6Q7R<YOcl$iD%%1;1$~TSD~q;3}hqqI*=l7};H{`HJvOl5BL|b;{i8y9fpIl)cnpH6N-?ZCzopHQHP`CPdB>Le5Q9r;USuHnZbv?2k0#{SDKDaVyXO<<mnec%c;s0GgF&<hvz{m94QyC8td$1lt0$A>Og+JL^MVfB(iJJNQLAC(5Zq7Mh!#oF6cw`67@FMKwB|I;L4dDrWC0W^frHJ{V^d57~3b7B$%PEkEuU@ZaatsM9Z25XyG!=SvbE`h&+z=D3XFoybZtje<Fv;i_zfVp_=}q)Q&BBgf+NMV(j8NL7;pKdD79YwgjNwoSZ{8*xDhh=1iT`#kR8N6o5pC&2fvfGmtCF1CIwW%+Rp$`Rsk^f=5FFuk*e0(xi%`7KBX-5=)(f>RxDhoPQN4%ln`FA~EhEz?+vK?01|m%Ev{y8($KQYqW&MS!{ckW7&X%Ahl!Q-)ncjAWg8om-SOTwN3&5h<Dk%VC3#nZi?%q0Oc-fm@ygr27O*O@NwS+E9Qr+hSPlGp9OQl`wn8)B=u2#31@xzTWMw`5IsHn33Z~O7*a&p&KVKC1-EE%a0}fOc%Sr32L-s%2p4CF&0V1VGdlhFLVgaD~C@+g#o?~A0^w3Uj{ucet7Rd>^e@C*6#0l7G%QJLO&^Axd{giyIus=nLJC(Q<%4NpjT7QQ_O2FrXySj#se6Qlpo$Y*{6eG>p5=uqD@Isw8ujQl$eY6zP`hFE11|sLrzaXl8#P<oc|mh=tshP#zE+EXAiZE-J8Fts3_qL7m*;<Kgx~uPV0Hwug2cG<jAm*gXrUg8dVg%Vf9ETgS{FK3Dyi+3bWsuM#jK}gaEXblWM;keaKQ&DUpb}^CN^f2!hA?P?OvO6Y;N=F|!k(R)iQ8ELWhH2u{YQ5j^P>8aK~gFa^nqw7<HGLL58cHOlw{AW~z@>ewJbiV}CsXc?}IzX$%s3t@1N1wi$6jxY~jYHj=Iy5zLlWe{gBBy~M5xiN8Yh=VoLYN<4Fs<NVr6zNU!{xXuA^f`kws^tK_{fD~oG9ix;LXg0B5C>o2*usZ=_ISb&Y`r^X9+egaqJM}sO8YcLbVRaBv@;s_f;M5s6y(zr?~l^i@0Q$K2FtRb{sO{j2NBLxWf9FiFn~D5{!|^u3S;vO3&H$kI}qmJra{b*v@^DrCCl7UnBzc+j*SD1`Q~37!J34Ok-Ql~K@@UOtwjrYkvY)y8J%thGkukW0m3<(9c?9%W<WlAC910$PAIU_<@GnlzGiiR#y&?R%<N?e770s*78`{HuuDRw5zh&RSszpc!ys{QY?f1Q{07_I!XNIHN~t^AX$Os|G^m3l+E;x@jtz6|Q?1gRfI77Xs;vJgbvhnMw~nCuoq^>~Lz$YBzFA$^p-z=`K2Xcu>B)(Mzz!6A2kV%EaaJ%XVl6`hk)J4mo0UY$aI(sbfCKqAj0aJ$xOpe=1WImn%mJ#g^dBt13QZfp;m=d|yKDb6!XWe7cTIX}pCIA45iKoAN@R=FQA2|!*HsiS6a^su0oDQi0g9O!Cjgv@V)Ou)I!3I_VUuEItP%j4poMG!RTL&$$a<G_<_yJd*0iX0V3>B~1OdRI8pdr_H_OHn%82R!u$aSmP6q?9XUmAWnoJ$0&IL$IZsfoy1VPeq?;ow<<70N3b5WOqgQqp2(CIWO7%&SDr;ac3Yq%_*e394f!uR*CAAHcoelGWS7j`rJ_u%V?Z9VS38#%f64Y%FlZfq%+rG)<6lQJ^2bSuAUbTUHBGr0Jx;1B!B=-BZ-DCK{A>^?r%@?ne#-Y?V8N%-I=I2YZ$l<o`8J#4Q4<CE@AdVCihl<yyg$L0B$7#*G*wt=Baku<8Sx^PR`0uc}qiVy|qG+PryyAm=0T40_|YZ4QVWWz#4Q8BiXP744Wx2?fCejo<Q6tWO`Kv$)5HDk&Y<bs2lQWSM<*^6mRzNUu92fNtE^P!(huTO_wtV<p&B}JQ_%4eh{YJy;uDYuMSni;GTQIv|R34k-_M#l8*!q%K_d3NujeCBoWTqr&id*4-v=!1$txkV{zQkqjkf<x6ZRT?xXO^n%@AFA^K@F8&|4y-5lDHl^>aXgUn*<zu9mIhX9pd5VIt5wYi@ii!Ko0bb(ZkM)HAOQlVno8>-945#Vi_Z&4QkmwA;2_lp5eY~hld0s58dVr0vq3?5MHmYY32wq6vH@PlEXRZm1B0V9>--CGK{FJfVq@4FD3VWfP9`+8O&}&s!BoLK0#tfpCJxGJvw2|HFwBf<BZ!U|NPwzBV~(nmj1K$VTiNfTlh5wO2O&Rxe*PN9C?k~a_W9kxekk9sWS21h!{rwxKa|hiYwrC{p?7o4``qmRKKeg?yuR%>EZAdnet#GD-}Cb)nIG@#$F49!hfc!x4!_%SzjLrf+5FE*h7rCNy+L;_LiX6-)}hpf``sJYeV1e8=NXZ^LFJ7MSJ}O7MJ4>W{Jg#PpopIOeVZY1oylR-;Gnr6Srp5gmwE9>cH62h8?hT!^8urn>2^ukQqDz3N9Y3p$0D2c+h#vgB8Btw;&v1*A8lbC67gV2P!?+GaM;oaFe&z2H7->}V`FDqk5Wmg1KlpSzaMn}+#|Drh>8OU77jF2^o#NNd3^8R5_Ug_QoWyxEBm3k_*y!CFT%)RK^_<%A9b*)1FI{h>Iq;l0CSWlrSz_7w8eCnfk>7&hK(uvW+v_H7dYt41Ag$-+qnw!i{d*qqL1e5|D_)(BMLWFrtdw+l)-(E?wB3Uh+;A7y!V4QpPi(8@0~yB|2{hSNQ@%6GErb>1}2EpL#X0=P}n5sNh6^^U}Q2RNQkO#9039KAko;!WKf=n3ylL~I@zV(WwY?`aCEfj4IC00iOsm!7;w%p%3K%g%g3^?T&u-In-@zcRv9QE2*p?69>Wt8a6{`H^FO!;0__XAkaK_DA7k@6gzRSb3*k3w{@uT3*qnjz`3K~Y>^KzNdVF`6yq<e+=nENdW`5T$Gcoc0VKuz5-C;1G>yj70h%f#yXy1Nx?0%VF#(O)ihKTI?6+Foj6n*2%e}FGD4-XlNo@X-s@VRDw3m<pRu-PXtleZ#KOV{h(S>yh%e~w*7I%hJjx1*wCNV2D)=-=DP|IGW4Yx(dWV7~=S+)M`KE^p@O8+~G8Vqs!ox7!~gB+mV#XFVbL_Vq$UhmFBdo6SbEk?`>T14R*Z7}@b-$jl($Ufv1=ng<33lIIf<5_Sb{(-16I6Cru)5FvTDu$c&rMnZwW1_I(ilY!7UWHt&QG?@nkl68<+P@rK1!Z#vl9NzZFV+48b$73U*Zm~;)M>!}1nQAhb+iglhAr5G#0{!WrJ0&Jmqi<kl78VFZOe`>F4hj_y4GZ2>FsTyAG_{0)A_POkGcO<%Iz>DfqDz7!N7(NlO6LSJ5)u2}GIaY^#)cE_b=&`(gYYA!Vw0J$?3FG$>GJs|APAIi;Pk0Cy)KLOQgEruPK*vGHomUwdQJawu)1_O-dE+9%GDZ)^qy@D^r19}f@239aA0L7kyv3Tlj^30C?SZ8(Wf*$69Og=cL?o*O)xwprc*{}BqO9?GH~Om`k5miu84$yfO-QI5D`(4kPr<4X&|2o$^Bkf-=<`Hf1AaAe?4xa>d08@M%9&%A5@e|d%K8Or4Y1|yf^CP7ByL*LOcoc+MTPaAy$e=0Bv++Oq8`%{X5=9)qoMFWggJdNy9;5rR7&_=|-urSIyFBx^5iS9jke9vdv3H%{EQ3bz>Q-aLB&nGMQe?d9PFlo*$U^>|nF!<+eYTkh}e*N6C?cad;$Xs0O9NZ6QsI!`ZY-T2jUhc2tcTY0eK)ha*DJAL>P3s`aEiqSwaU*oZ7zj*Kw~QSUtSfK=i|eeTB2-;{Mnp1M;mLfxe%9sZQD$XsE|V*0EOPq&WE%xUv-yO_+aONGMXdF6|$Yl`(%2y=g3*J=x>G;1I)N<!J{x-JQ0PU*BNW3DTT0R1+BxV+<YPa{kxY$D+?$}kgkQl?tKluW9l%}&|^C~c-N{jes4k-4$**L8^|IznkUP_FSTQ5Z!ct&(O%9akzQ(}ZvVayvUf5mQy9fuhn#N=ceYnVKS40}9tD7&47SX(UsWw5W6zJ4zw~0tF-kVi+VI5r{+*fiMiCEUbRig3FOekK>d8DU^!AB*ZbAVa5Og1OqZ60|^2G@M^dYL7)HH(F2fylp}aduQR5FG4L2XPR1O99%w(Mkcbz(WI^bJqQK>L?Uv8|qpeKX$ZcARL@D9~B4Rxa_>(t9e=5Kxk8|yaVKj2Fqc}H&VQW<U>y|l4_FDh@o+G5OqHC}Objhzlfs9`AeL_-dC?t1w<#t`gQcAZ)f^CLWH|~$L-q{B)7zj*}z~MmN7A6d-9Zc)_TURgBl#PQxTS*y2u*)en2}4aQ+A=1EQu={|;v<J(Tq4_2+^u>`9$9IE1|l$iySzoM-r4-Ee1PgoLM`z#!#?a4(lT45@@v<>td_PLKC0^5bRjz$6{I1?s@dCB^?ss|P04c;UwM(PzeG8dAsl(xA}<SZmIS;quIl}I68Fg7>jb!ds;;K12=k3E>A8tVsw^zx!#aqrRVTYuQ!U0+GQ}QW208T(NHTFp7SgIH4979X=WO1zqb}K*`Cv=aG%!f^rk0(Vbg{qz7Fnl!>)bJgrm}4X1R=|G!fRm<jJEL#HIIUQqm8{WUyGJjAJnx?XEKnTNHaIPs^83K$P~$my4OB0`*fugE3*dA5MK;91fPePNRVk4k5K#^QFT$3xB>FziqKC#0P{*CutiD$V08{8{%$%&m0!KmBeP}MtbPBvZa$?q^#3si>c<={iM5A%A<><O^pkIJhf^su5LDEHIj33uGYjkx$XXCHC#ZKIHYL=Nnp>3oRhUu<DQ#aL6krfz-vk2apMIJ!)!Ju_+bo_vE2vg^CcFd|)itY9c;9$Jl8z+mh)_>?jz_CPrj__eL*?%yRSJ}hD-R5XQwXlKhWvO0MOHAc;QB>^n8=Pg|G~HQ{k2)SqOXT**vSh;DHy_{6L#>85=IhDWy&VmkXl$bW?t#a9vvv9rgH#V1_r9rX=TBzNzlaF-SP+Wcg*s@I=6H>u`Fod@Z|qHvQs%2Wk@HI`2T5FWhEvB!W)wEGTFNg0VKl{M(^kAD@ewAZUzweCW{Nu*>)u`vqL(F22ZxkP-2>QHB#PKt{SwJ7)S{?C)KWW;ds*>lYD8NsK9ou;5zq_)C^7zEe8X*gQD4H8(1mz2T!uNi0o{YSdP{FBsR>&Qty7IKPvlSnWcC%1#c~Rg%JHw{wG{cL>+QD0VwG<c%nM<veK<^QhW)2cC4I!I{#NRuMR~1znbVe$^du|F>RaIR;E;=Eu}$x?(olgU82YwpVqqkV|1Z8I$@yFG_8702y;o=lGOP%R-d_?FuqN^`AC_+a-yEF03$>6C4ncz7<<mugh=k<+Ui{QBhD2yt;~$$%nCKG1zx)yT@MS=feF+k7>G85<sktjGS~hzZSV8wGL&PGL)?^V5L)z?WyIUyP}jeoi8b3_i-@NN*D#%4ne1SXR|t1ma~y#*#bY9=<l`4h!=KymBqyhKcG=RIUtT!^fYBZmk|avUksnVQ9sCCPBkISxcg_cQj(k)oSXHl+z)Z>bd|u+X-*nGcplAb=brs3$nn^C0qXOO1(Zhb#DY&0dP}VlEt4VgwgU}g>Ia!kr4~n0aH%WY0r~rN@F~ZE{#gXZa8PUA%n(xBsU?|{rCU{O1bVVY?>glPDD?=0Q9t&waRW9)^O;fHNdU8&V9PI#}iZhh{kBRGQ&%=?7<yErge2sJwv${U|S2*MvxE;YvbL(q#VM-_7FE~cvk*&di>T`!2ig_1RlJCO@nT!um>SOvN{DyC(;BI&)ArN<A+DRI&rMpW^_5zN;W6qdXVe$C^NB<^1$fEw=PHK#;Y8G@Uv%hO5oLzl5no<A=FDGn|4yllkYy(cTmZpBn5~s69`D}RLQ05D&ZP^-y&7g_A4Hdv+K`Ld{TI|g>XBu^O)^vk7lDc7|LZg9-Q-{)FJLaWbJT?o(0~TtE2GW{t{y&KT+OE6oy4XOgM5->XQ%s^#AxL3oHGfzfM@Ol8%ra1}vXWHuL{g0G+_6I7Ibfz#Fi{jvols;tXb7{n6h<F7W3Pu$rArr9*8<(DveNBOlE4-1ET`SC<5_%lagApapy2w(Zlc+FIO+9EQJpr?f;e00kLb)doyz)R?S95!@uw((wAq&L0jW{KOnE@5nZzydQ!!MVLPCik0>o~;YGOK}%#gC%6yux<p2JY$mj96Eo!BYt=^XgG#iTF<V9;uMVYj3rwL`O8=2~oB&QOvwF%SH*VBx@{>yV`d8#<+d%lEx$axMX_DZaFv--5pxrr+-b16cyNd5PAWb4kAUaXOngRx}#4NBNM>kFrxzZT#?)L4LwLwG=Y7pL0D8mQ76KUzceXadyA7tlsic<zkdjb{U{L4*>?g@R%+RG&o8>_1VY+jCDf?Kv*x!yu{RlvcomxCqEbyrVp?-AC|zf<*QM6k_enpLYcg<6|Ne<^bR47ZCL=e6RU{kFaJ;?1P}{Qhv5+de7NQ7W!)=pXvK%96UI|)9+a+41OtxUeKrm!cke$-Eo&oIE>T^<HdJ58z8!k3M}zJ5<3xI9(xl~|R&G51>}@`sDR#F&X-?eI$lddbS#VzD)`mqUB55CiYu;5t{zC=oH$k>2C}*NX&F&&@j0<>vGh|wMh;IfYjlyj>=*5tkge;I%(s~-Lw}XVUkekt~<Lh0p);h(xyka_qZ^fsuQWR*Atvy2MCdxQkp_xCR=6?(dfoCg_H}ld(<bhvO&Bv;WLiv#a*eb1<oK;)L%04RFduQsUSVXP59F|~{>zZGNK53ypnJ=Bul+=8RIku{QZ+;p(cpKo-uFR0k0fVMZYA+5qHvm`gKBC~yCW(4`M$Z*I8Zc%(C9gV}y9{}vpn2PnXp=IykpZy63Cbpm$GBk*3lGUm^g}p-L!E&bv5@UWSX2umS3RAC0g;cMPX7i93}v_X5dR4!=t?pgg_+D+ks!7|%ePD&rr&C-CFR??{b~n6G8*?-)IaNvQL5UTD#ncb;v$qn_}Pnph-_t?!&<2A<^szK_UY}Wq}P9S)XEN+B+BSDw{15^U&>`UrV`}r8xGz^Mlc6!S0(@R`(*f=YvGh#!U2$yx_P7IxmC|3b9aH4ioqI1#DjW#h}nz}6{a?_fDpD5B?kwmDF{me9n}OT_{?h-$MoELwYk7BsEzc}Q6ceid0uRAtfDO$_UymUOz%%WOBd(FJ5=~CMPyUbkO>Mn-49lo%%*oC6WtYYS<Tu;UQA@B>QxE-YJ9(?uKuxL`%}&`^+P`dE6sf?GbtVNkoqZ=s!0T789lr%gwR@jhHK1~7zjua&b5(=4@1@AC(&wcUav}o;aQjWU2~j^5JTU?upf(-VL|UwMf>X`|9THchaou>954ScrR+DLG5J~nvGOJe8_UQ~*^@%6P9t{@CPz>lO(o^qdx-ZCKtQAQ9EAdw)w^|-6nK#CfyM$Q1E#)6SdY(<L+aH)gBrN3$3z?4h*n2)!}zg%DKlMAe{N5)g}29$O@uq3)HGv;Lm|ZFG~}c0Lat-~T0&-ZigFddfqBP(*hk|u^^UDU9oGY-IVoPesDQruuL28vOu!5_-H%*804xeG0COU}KTUwbT<-fPWXF_UUjP!o{2y8|wXh?aw7m=GiKsalL<D%EgW<d-IEw|A_J}_@%q*J0JT<AQXSG2fvc$Q=NKFoS)#XrHB)jnpO^7BIwkkjNdXU7GPD}AB5zMOfHy~A0BN)^zb?{I?r4*BD<{s_$Sa=%dtlmLy*d5`JCzJ%4i^r#4yCWQ*`s*j0PSTIvTcMilcALOGVG%qvY%C<Mx|<;_xNSV(=7BBG6BXy^Pad@L@yPhXk(&ro-%kexRh1pH%(IrhJCMoRJSiu((uyL9$h^=(xK}ZHKh9nXG50RW3OGRpCcd|(8tN)iohdG7u%r651JHf1m*p%xOIw9&^2VOS<bZ>!@Y9`r&3WNP+*Rs)sWL;WwyDe8N5;PDDqGdyJ?wAF@JsbF%=_NGF8|Q7%r6uHS+A5pmM??xwMXbbsNa_&M7`Xz<hkzLy}Y?2^Xe%uJP#*6=g4d@&=*5C_f{%<n5phm=RurSAXI_h74{xXdV~kjtq}RlMxoB|fF)G%fxPlSm`uLLttCv3HkFRESazD^|7NPB(v5p>hH7#SGBU5dh)dx@&`4cb<G0H?F6LENWRi5ruFcfa#L$)!!6AIfS#4!bqo}w7jG@i`Sn;W&bBiQ8708pXDUqbLFsoDrN1UezBPk^!^8ar+*-d(ewJO3Pz{v;l<JPNdoTjhFM=}#P8x|9PSTT~Ha*w+PVw(PX|HR=T+PBd1*LY$&=lV#|o{%UB94ptYA{D~?#Y}yAu=y6SH;$Q5vqXYQ=5;2c;#L?j-x*vvMb-FK?mJMTOsl_(rUnih)VMsPh2q;{Wo|BGW$Lp9NpoVJo4~Jx=4^&h3*ru3Oy18s2yP&2c%!0o@=v!h3>%plRCBQscEGHmU}^hFT(3xRK<M&XXB;~w*VC>+c;FjtUtQh1bB9JS0F*B(fDLs9w$L@0iz&@wyRo|#g4lJ|8~T(A2C)ZW62fg9HOa#5;L5PKv<N1d>IL791M(TEnp=?mc-3JI$WwjTbWA?kbVX6`o5<?vI1-@bv*yasc-!zKP`B-=8G-Wuz0<plB=Wl0Sp|3Xi7>W4!h+NWkJtVsJm!M?vqg|RwhU4{s$detS4CcVFydxJ#0>MNH*LPqaplWq^Abe$w~YD-HW5N4OKv)lgtdm*V?ug8zHyRrIlAuJwF8C48xBXoDlQaoG^FM;(to6nvH!~J>Ue;7FVabr`nbK#2t`6VgtJ^Y1K?a(RQnAiBOhsD$YYp<YcBQBE<M=I-Ok&I<T$2nSW8R?e{l1KQ83k#O$iAXL+c><UCas*WeE%V*CC$ep?Ov7G)SMp#Fx?-j;CJ~DI4&}skx*e1{$x6D*#j#;_b8D%BklC=YC=K`KTK0e$;(g05TOYnd8d7iVN;hqWHf!FJ+Z4lRteCaF3lTK(lv}IfKqU2vwpLj9g}@GKF5B!UN4-gQfwdFWTpMS6$I>Cd$-#rK1MS(a#<v{)QThmfRndmyWi5d^QFCGo&`3&C%9`XDVDHB^0kj1zC`2aI8S@mvClXuBf{%>Gj6SJ5;$7sXec`{93GH$9naLJ^m{wFlTz^XR%y`P=Kk!xAa7?73~q=o;t-(+AjdZG;z?9IQt1R4VJ3ROQOHR*(GS|{-)Q^?axi6gt!<6Ua}!7I`Yyg+VEJkTO~f7DCV&A!!2CQo9Q{{xjzYolZ+lxKEYt$2Ly8>1ms)dh;_a9==b2-<f*#Abvd63`}sU`2KQsIw7TiA+R!q%_l%_H%qY|WKw{FbSp`dG#q10pXjRgazG~>xg&XV})b)Brt+?!dkNB{dHd2FWjBnmvFY%yui}~1$0k~#9mNc<fw}YDMa%FUk$tV4xF9q~aQ#pWH0q#eiMm?t{UaZ`(TDhEc+CY94mlMba5>_r4P5v*Fji@=dj-v&1iEg}bPJ*E34gO9cB|i&Rq?Q@}I6aioZYY#1br)%UuHw6TRczRDI~Dx$?14@3ndP+d<mjcRH*_!mnAgY(N(`;7p8&HhYDQC>$?HwDg=mb_KTy;&G?GL}ft{LK9CFCWvxSER+bWVefMve0E33<zCl&xp{jqkT*!dNJf|61nbv=lA*Mi2Bxwvlc&!aU&r3_dPVQVHyg7pN2a>r=w@?$&_Py@f(h`iLMrCn$SsJ~1%&h8{bWT!2X9m4s)PyO(4#PW!2g(*aw_;ZahmFAY3N7>q!45#XpU={|+6!<wwf46QaDz(J2-sl3XlM@79OZ4@xZ*SoLd(-Hz9h>@8FSiwU9tZ1D-#BKf>xInmwaHkOm*qN4s|>@%{Yh^&(WI;Q(#<y#X9)7_)1eBcSkviMZ)8iVPm!5Du}%r0`)#g%3d){90$&&w9RG%Up6T*=E6zwvJP}R87%PGx8nnLGJ@UDzf8=LsSm3oBv|oI52Xm9AVt`F#pimIH8+46@dxhZAuE`zARH(~w<i}i%`9eFm@#@F;;^`Bs3eKm1jD9!lOvxHjM|1)Ghq^|G0Y{+D^^pB;&^L)aeQ*V~FzpK4jf8(eVnl%2A8#}>9?_;W7Hai~!V~j@G6=bk#Q^dQGWw-=q9`W|ilgDQk?s`9VG|GfJ$4qGa%$cgO+n0~YIVtlM?laD)~Ad3;o8LSZ<##~e1b{d2N&9x_A;A^Ds+<6+sB$UB?)u}_5I>C?fPJ+wH2US_Fm&Hg><UYf8ucyaz?~+(z+F4i`d-ZG3Z151ZJQKPXL$%q2pqB+^Cs%I&RfhBifK~1`}o!*Pp5#<%bw8a1F{8n=vg$KT)wtdg$jhR*aO>w-$8>gR>Xe%-8!RTZAwh(LQL*jCbZ#SotkOcI=jgC;arCpacwlP~ZBwuJ4UC-eLwGQQH(r*`|U==Ip<)vv1*>9M?s`jlgM9pk1u;UQd+lNi7KY%9*Ww<p|St<k;!m*&Iv_yH(Y#FnNu&5&0^;hYFJ3e6INo-#+ue%GDhXx%H8d>$xmR<qh__)WjED8qwC?3@7MeQ9wtgeM`n9TorT5h}%;f3iNyHtXMZLeJkESMLQ{;{UogeG9qY%yJOyoOs1^szwHti-}t<F1@3vVOwqdVn@Yaab-hk!jzlCt=L!6ZOJq8d{7PJ({6D<67{;kTZ5w$VO)+7eArtqW<01$j&mS|y^N44NoBjfzpTx?^&|RsR<PF0O1(d;D<{S>7X<IZ?0J!4+FYHkXLTMR#OTyO*F$S@3(#9zD12VY?$30QNcu)HhNrQRNRvx|+8+0#+TbsoJ^&D=cZOixYpL$^r!~&~+gAy3Q$Vo?&xa>S)j2G*#R;Y&fhF1s`j_yFhIr;Vtk-Xs_?>l1yB{pgXs}E&ds2dp-EDd+YBzcOilW1?N2aug!p5>&D5XlcJ$HCU=cq5$fNf)}=cCV$<{_<D?wBe1yziWg*uRQ2XJY`O*tyAe~ya_q@@QT%Fc`cu}#&FRjnhf)39-d3l!K(7n>FwBOkKhALL76`}WFFZbj$e5G9d&oHSQ#^IV@gfZFs0S0pa2mEs3lP&3j$8X+@>}b^Wr3`7p4yJ$}i1>k;V$`e@+$WHBhzc!G(JRr3uH68YtV99*`ZFeSU*4C4})ydDo2vuc(_1VZN`|91PFX_EyO#G$O4a`6w1vHiG8nYN7Ja6H;aYMn@VG0++B!_Tj<4FEl6#v-sihHE9=^&^ynN8rrZg7Dt|<Y%;UxA)-0R#q|uBAa&#_q71@YzF;+u?g#YnDFJTKqzf>sS#g{zdazD}>ctFPzIzV)RIBM1!gAO{HuJ`q$BdG=xTTK1ynGj{{OeY>SuveA@lrcsmyOz0#Uvv440=ZOZp=@q{MQ@_8(oBtHGIQuIvq#XYx}OP+jF$cW^b5T18Gmlew^!i!LKsliC@r&$U8m(s^@IFf733Jle(Qx$Vt^!j&QC3r5v5Y&Ui8xXmaVZLOv8M;T4efwWuQzRe(wkM2KLKD29fOXNnp0I^HCarPgJ8q|7^?w!s6M4S%z>l~X{0z#%!i%j2(A3y<_L4K(pD1A_822<R4uzl1FnW}sn$=~%;#$$q-`p5Vdkb7}$OgBA>Dh>6_&wG)m^#8$Pw*=645uyhj1Owm-9Mbk)Zwn_$zHHt{$v4z!hdkPlE8-IBfdLcn{NM=@`nBL+EBiUdQTrKhRGf5{VnXZp5m#9T}6d;T8yFuU{{h$e46?D-y;W<${!X`MdjN{tedios;aqLSnLpi4rZ=&B5aiF$8t!z^bYddY?R_BgreU;WIpD(@_?B1KW=gA>R(JUT1kSe>*=^b<cHu*7Vs(y3px1Cdb>sh5G+))U|lCH0-uE?P}Hise+TtABI%`@c!wHjb@`)@92ww=5UwQ9nnabSaFjM)284U_31Dnskq;2pP-B}6&5Ypo|afaBz}{e*loK7*%e=!)QQ;Uy{vEPw0o?FPtq7T~3M=eXi*jLpzjaO(!fdxgKLJ|h>B7cG-csgNJK(y?JWb^~m>y&BbA#Vw?wKt5!iu$U7j(P*Y#?np$hC(6(jP&XNAY7YzO!5$VOqjYK_eH@UNa!D{kQ()4C*8K@TN+lU08li%~uWHU9S=*S%30jH>jgY@cO<~U{G!imN43qPNQd<lNvU)xm%oX*OSr@fGTrpF(<b}>lv_-T)>qXU=Ja~`#8z~UN<q9ziwLHu?ndmaO#{!8VY2#X9IeE{lWY&ijz>=Bi{P7#nV?R}9UbvYxBhLLho#$j%gE#wfp?tsC*um%h{~E3H_5CnIobTcV2d)*GwJWv<slT_N!vtAk$^uS2u}-WG;A+5^gZ}k^$ABuatPpw-GXf$R{u`u@xCFsPPb8jmgtmYK!)T>PaWI5YSEj2T9GmKG_3P>TrgIV51z@Wo1?;ve=iqosm9>W%)R>0pCCRMFbD#al=P~E|1i%FH8DvblkK?;K#CM77V10&MrssG8xp)8&lL^FwO1mwo>Q_!72^x^)XPLx$xHUNZ6s*lQV7NY-CT%Wa!KcYA9|psWd`QX<m*q1&zfm?5KZ4L88)wo;9>^{kwPd7&FV=Ij^o(L(?tee-@kF>D(;ANY_XTBV&l?-$%%+)W9{hraf)>)AYBc^tX3rY}-TE7<M2bBi?GNCqOEr~Svw)ttO?AIeRz$r4>hkwJLQ*ZVcK}7`*ElH25;t!V{T3y!9%<88FWn`SOO3@<xGvz1z^%{*A3^E-cl$h<#^e1J#<jG+7<ibk1l_Pz&KOdkzsyVFKNfZG`#e^Jjxe($_xIM+HD+J;u0<D_CEJ_|u^Z|k2{!tB!@d<W>IKo)93BZrLoEZAk}Yua2jR|DsMvO;E(_<PQqMW+A}+@flMB(K)MT8apkmMUzXX#dkOLtR_CYnj>VulRbu9pzczw`Qq*g<CNwpzdibB;w(Tigs3cd9U*g2=xKb`XEHvk#NLEaXc&TbrRrfzMXtLxBO^6=&_d^&wEM5m%w&{)o%Q?SBFS5>BgA=s7iPB6kG%B1^z5z*~hfMlZ0hAvYv;Al8(4$&@__95_AKK#M*MjbE_n&SU*P#L%m%lOX3e_S{^&oz9551=At9PyAoahkKJvVYq|g+bO7Ys_;WPj5guPTuqkGhs(qn5+#O7SFv?%6neAOzCPIZNzg5%uQZv&Vd(eUYe?cT+w4J&GUbnH%C>Ay%vb6$T8I?yLy?(V!SvW(UU6KD)>z%8iYy#AHcHyh+OFaf>8X0v;Yea-7klQJ42uo^CbtMumUv6Y>K9d@i-Yz9H~3EtCJbNFy>lc><`T#;R;zXF0FHZl9p6=Lg^B?+hw<d2vm5s<?i*2mL9m2KF~q9OC)A`c*cKVq{}Eq8W^XC9>*Xk*c`_8)6^+K*-Kr5OCl^33C9|E?lZCIm~>eBDn#Do(Oq%m^!!xh0Q0^uY($iaSGd)dA=>QUg<ePO{(k9i<I{ibKr@u=W?s6H$1lcrUg{<GOas;T+*#*=1Bh<ws(lG>VzTQ~7$jVjg>K@MPzMGKy1aMRSwv-_qle|(_Y&q6ka@Sj;@N447z$>=c8to-ZRi^G;)JI~tAU32-E&vL!<gwXs@DSf902+F<RAjP6Q8Zf#Pa_H!(Hrcb&nMXuf(AY7^H(^dU9RtxU-uQTtGiRwJ&57*e7^Ts>+ZFo)SI4dpN1K3xTt=tiTmwoS~w}Si#W`&z6^zQ;i${G})6@?ZjB7O*jQ`sV%ku6G9G}{3$3mW3?#`;izY0S!ZrjrUNGqTHzn`_0x^T4nPAeE{-Ae&`Gsw3Ru8>oqsLUorOkjbbH9@<HhYeL=clC3N?lhEuxKUd(}IdUDxbo&Yat8KRu1Oi_J78OKPKvX?i_-sl_qb2Ju&$op7wqhCk=6O@JZKqG{wp1G2J6`2$6*c_4_d!>-n1xLn`RY_1NKs4eZ@tD$Bb5{^LBg#Q#cI%fC*Mhh>lwZ%x#mQGLc04eBJ`=G`JP&fxSu6`(BgVq?pn=*^3MggQ8+~yzn`OC=MHwPut=CfqV`^&5ix?!P32Lxae@*#+U+i@}rS~FdCP7L<xJ4$k%Vk(vEWGqJMsrwgyP$Vm2`_RZcm4oz+=;rdDjkCRg+AEjC80oY;a6I>t@#Hg)IzY=Gm|o5fyS?uT11j40{cAvC3FCnd7TkA`FcQzhVjmtCRFw}jdmmrnW*n$N{P<s&6M^~D8t}3=?%4P(ul?@9;<Yy6`=v2+k=W#_;vTck-03FP%XEnS(7fPb8OvNEV#W%0Fs)O^Zu@r=T1wwFVT?cXq<Ygrba%`R3x*{}Ke+X`hdE8ND7?BfQNHAFs8b&gp+58GQ2xZJk!|-#dQ%lUwk3W}3rhi!krOxAaO07iO~_FstVS<ka@ntBPlv2h)KZP`#U?->ht;E4f!0dH%u%!)awh`tr0nduYt(P~QhlOSxVZ5Hb2|cY`BrhO@vYN2Vc~R<P$>`S6h$v?mIfsJL;~jpy79=VFVFpkO6?Lc3c6}p{-F966i9KZJ~<%A$?OVQsfpW=7jEJ*IVqNCq6L71lRIu`n8@0LWn4mun?|qb?uxyHKUfL8jZBsf-97sj8pAaUa@4t*OsD0E7;E10wk+&(BbiOSBvHga(haW=kLNIJu5%M_+`k*M@#ozzEHIT+Py5tPhb+8MPoafCx}(s@Q&Y;$m%xU6gS91Lw;;ma5g?<;G2Nj8(~nFcJIr^O6oCvl^Hxe^=E{$_OEc^sCPn2Mj)R4s-tj;P(r4>D*YvDF3=upjy~Fd}q~B6rV&#{Z*8yrW;RS`n{Yp4~{>&tgg~gZm|2qzbROBB6u^`c2tKAfJaJ`IwtZLPz*J~dS%I!uWyN)VR&Z5nSpp5}L%Yof9W_W-3Q*c%Mqhui0vaSUHk8^1=HmOWjo>1F7c;@K(5xxKvL=VAmgv5{T@Mti~%nL<fU7$!Y#7CJ<cw4mT0DLxJMHCDvZ>uI~mQb}+Hx96HBQ~H2j%lg)FstaUM<jfH8tUAC=b7_7rfCou1^5=ibQ-5ou=p>ciU$}~ty}@l47j71DC6(bov@qXp9;!WbxAl6Q;f8|q^v57JsI>dBAM>ziPuKJd`X7>`|~aq+9JCGhN2`KfLIohKS`4vm<fr@z?3TA&0!l6q>3Z>ZF7Qy#|_su4o;jiUo@S!LJfxIYTFImMJ5KWlqJORpP@Y6w~mv6zJuy(3=Z#cUacrTI)Hp0WM4Fj+wpLrsNKZ(C>1HZhl=x8y)}e6qO_`S%&Di2#WkF7dDg<ht*7mfWkW$5q<=;O@?VG(<OaW!OPK1&ho<MQe!`3rfwbZb78v42g3DCEzxp4Gz=~)LP2d%FeP3eQmc@<%vGev!Eo<4nHxZ*^rxX`_Hn5T>4g+Fs%yGL-suioEWzDfi85BOc7KyU*UEn2z3vq(Z_9A|oXqJZ&I;a@%bDf<DG_1&Z;Pn+~X~ClcyE^%M4hw}Gj+cU(@0FcZcdwRSk6_wSZ>z*C1iu#3C4HF;&@FZvibA?8d0PC2n{gKIA|)(&O@}pi<Grd#Cgm%<@k4*etPu9&6Cpo>ve&2M5K}2*)sR3J2!}^TALhHz27zPYt78-<nk6AiN~T#C-ZMau+@*E<s!INFjcMBl7-U%`+X~IKYD%ATAT4ypihnX0p8VtT<8L*0WzPSwl5~u<s`asq4>|oO?EE$sI*%;>!V^+szHu!Puk_hx81jgGLRyRJ{@?h#+O&vF{tL!<jS+-Z&S{MsujA3m=M2JTf_emX-k2NQ;$f#=QL4iY?0c|ClHP`Og$<(N;M6yzDKbYSPBws@yz+JKp);)k#h$iF+Y=BFT#I`zd}KK-dvl>iBWP$RBn3MK^F{o<K^+mXZ#ZFxO*}F&{Q?U`uq6=irkUmqsox6~Nxh(7@o2;oFuQ@J=LHU&#eWe&kBN^$KIV4<fiV=B&-SV3kG~8v`*XqXJH@I}F&&XL8@{8C*3%tnC#<fc@Mb5OUXG&eW%KF;l@?I`Ijn;CGha5Q1v~DkgHhh0d;v5P_&4L=2f7|0f*0;s7Q55cqR$5q4!I(j0w)K-Qkhx`E`ZXIG|1)Uh`+8y=<5k>lDgtRqLG^#V|g-_^Nrai_TUUl;!}1gYZ6G+Wx)qVZcY^pQ0;bChh>%5TQ14=9<E|?CFyxFK~&lhYycBAXnS{NNvS!UCmXZ~)ayE8VcxUkz)>(yuy&7Jw6fVD67VTIv5OxTBD62y&Rsy*jX2Hc0?*h~Jrin#A}$C;fY|R#Zr@9OM37hltNvAB>e*Y+;9?u?a_j&3G{;fAi&h-HJr6C(5E>xWel$kQj>#j3!OW_IW$?^xG862=*azU00`;=Rht6)Vb^oF#!u<J&TY8te7?itc%gSM5H=fH@gmHwsEB24^Czr}QXc2Z9qj8*uu7ip<+FRS(jg;ePf+HQ?k=HEB>10QXy5*ls4uqhchsRT5D471fK`GeHh$sTb%s>$1SE9GgTwB$FIa$l{KQnp@sDx2}H%(j%K@m)TAcRbkE8rCaZ?;~;2d68R)4`*i^d2fUs{j{nkKUOjSNvHN{T8GE(mI4zPzq$~U4qz{u#TOUb=>I@pDuTLoT`S*)3ED(NN;PNc_}l+ijtJcpdu%%9<poHozWRwT%j@#TxA9JWc|<xP5wXw+gGE-SB$R=fdf5-XCyZ~vx?rGsrxYi?hsy<iudN4zzVFtE7w8wVajgl$v`gCbp;MzsOCmDDE;h!4Oj?VkFW)0@ey_$efKFExl9IK_5H;UOzT#BK{$hGstIh!7X=ack2-x|$?`L0B_38MN1p)Iv@)8eYL!LG=QR)_{WwSg6MwRv7xd9#m;u$KizBbC{-3Wcp?#l>*19q7b$M>w#JT`9odw{(A4E{^QEIHt9%OeRg$JHj>v+{uepg`t^6Jk7%I!9L(H(kWo%53YBfpaN!5Hlwdp=^o+kzc-%lVv`px_c>c92`sfkOZyu;oBrpnK;buCV|}gDuIGSn|0?GpRTsoVdK}=K>%Juj9@UaqJz6KD+BY`q0XwDx0F<BZF(&w(%d;yFfz1Ca*1)x{?E4rYtZJ=&=H{M=#(?F)=-(tKkN`P?$C^(<%d$6xI}SrHR!H+^*0o49DIw8f6^!Ikv+e#gYpbFwtJ;>Hrw*ftwNVTqkyj2we}q4XEgFixwz+jdgjg{v=iJP#@S{Kvh6n`r;cAAnH}wHI;i>ySa@E?mn48F+z2;R1~j8juF#=xOB)>JxC!QOw^KsI8Sn=NXykL*ExoucG4fHj9gI-OOq9Z_U}2lS`b+BvbivbIuzkuS)f8-*+I)CJ#=%*r4i8{gAUOoT>T+Hh|7S}X4+AL;IF8Nbk)`6*=3e?B3Ap^drk=0N$6W<>boD-s8dKYMSfvnHU!0<QXrPHZf*Fg*UVWvE=^=`6-2wV@#KP5kXSh;V_%G=cL47lu~&NwJ@fIp$GXdpX!4n3BP&amBnMDgTkr?|6!E$<cJ9?8=lgc(>HJD^8?D;F%i<ZtadBKm_>ca9I`?y>TQa?r+R8oeks%-*f-tb0$m|+ah$#*u;1cUbs+4F+VP~a+{MM|o9+;c$(jU72Gxi?sobnZ^x-(oy2*kI0FEr5@A|=T$cZbQeQD$p}*&U*iNo<2sEb&Z1Lb%h+`yRQ|pMD2`u{u=VpIquEe^B)=B(JMBPquR=7eum<!Qj0pC@42Z<FO6!8f<w*oc2Q7(<eoI5eq_m7V|k`<orKK=0$mWx+IL+m`HruNl<-alv{WOSoMt0pg6s4q##f?$I7+9cTo0<*nv2Iln$P4o8}Pq3{5hb3*Q>m($MQ$8gs=w3K;)zBAj7-f4pwB@xKb*jQX=lhi3E97!?D91l9AGPIr`T4S=(Aug>vsqnIB93{jW^Y&C{KzEampTQobOtmxqTzDteHGU+L(#;u8B0XkdqWDhTtcm;82bCt}RY8;o_C{rht0P|4CYL{K3en#khn|VsmF)fPPxc1bIvq3O9RX<J^n3o~8M6bg9YW`^Sr^79qH^Xd#eVCJOS{3L-j!Pj&-fS+h!6J)sp$!o#`jAiaTM0G%bDMRPLC7|*!TOK4j{21E#(}m60_QE=y~PeyrV@nl>Gc+mUHK9d<*^{9T9^7DvnRn`Z?evPU%_rAd8FIJwPTNGS>SUdOVANvE2arFcQH?dw>Lx?bLspjZVSTE1(DN{Z~oOVgvp9Agj+$1MYf6LMS}67UGwwiwksGy^w6@MEqQ{zR;0Qq<{w#%bF)7f`q@|vQILUpEA24r3OZo_!42y%iV<QP{?Hpmd1ADL_HH3C5a|$HpaKy)DoG*CFf@_0o{RH&D6=`2S+wnrWWfO0t0~KWO)}@se*a{ufm-Go7e@Yq&6%lKK=#_WP9day5`^cRF4(`D7`K3a964JVvo;I77&6+>w`^<74w$j)P6{H$2Q5g$H7sx|+T7({hnO+cX;(Ls!YVM2qVvfHVk)j^5Xs4R54bBlDvk(90)y2|W<&ESDpX*^iOsw_6NUiV?i8RY%QqOGw58{?5bs%C9<1aX(%`1M5@!iK8PqB;iGsG^`f}bi!<e}Zx!%44FgupN_LVsM;bx>Fd65|bK<~a79Whx2dsK`g7H36tCWGF{hOK6kLE)jxN6})&{6?{8_!AF**~~sEA-wz7yLq4Ujy9#)yT)4LIgjCJRfcy)qWe`03R6)4?03kAo|c%YYSVLM`37o2t#`PfOh4j>;k8Wl{Mpzf3r5e%U({eOg|)7FNval}TR(X0e%3fN=l~73ub}#^+T1KE)D<$pxWF5j;)FP4LedU3*N4+2vi>CIoZJqD^>e`7?4pxUa--zs*-EINFL@7zdu4{eoD!((WucK>;78LkmOe~*omb!0#fM5!Kf6q)kv=4T5f?m|Z=RWI0%!D@84V+_ns~#^2W#Wc({UbL*i)3gudlVGHm-U?Po*%M8r}LMti9FVQAH4qG|zLW0WkK=*`DPZPlk~Iev;B+*6j+?w6B1tdGcT<U6+8NLs#;I0n8b&iWDY_L1*z5a9fpzuqbnpzQ}5e{kD`aPfRb?Xk^xOw2pugDwIX&6ULVkJ%^s59UA5z{T|Y?AGIK}TCafd1-flhA_k`?<PDuC>hlh(t^AepJkqM)wY(X<F`}kGW>~=*b$xK>?^J0x5&82cap$$V*gy>`RP09XYRpA&Dyq6w3hYf*jySsu@ZCiVEt69f6b~^$KxLk*3Sp_kA;s%^Y6ZChg@s;Z&3#jIn{>e(qq`=nF?o)IV_~KKuRI!~GxJkl2ZO3_e*HVOm>uXEejeWBBwF44Jveothj=Bx_ECaI<f1;7hW<y<jr-10ON)XPRMvt>rEm-oHqBJ~PQ%DN0=^X7UZ+3fK=MGDGHS)LL4v}I@J`bHvKyMd6{}|PQpe^9t@3zd%nPZk_X$Ca=U}Emh7a?BT>T3khh;jM`Wf}Yg;ox4Mb~mVx-NrB*YL3G8IZykL#83V;|)h&36AQ*!7j3FF#sO74PQj_;B@}woq|+5A?V}D$#0^()*R|fk3}s)tbewt#-fbiJ+(Dk`r6{8-@)SjViNXDQl%1+>59gJW)kiGJRGF9>FQ3{TF1_zurdZ~pUT*yQQPC(BFx{6*i1CbCiDj&pw#gii9qYi`ch*4un|4Qq$b3gC^ETqSu%B51ZaxQcpk|U{#z0;{57JH0#OLo#dOLWM5xJ4gXSX*?8`%99l-$!UXRHOvVLTyOJ+NGarA%^JPf)~U`d^0J*I~cI*(35AJr|F&lCtNcNGdQD3iWOV{N_(My}Ea=lvL{@Bge&6)NE+nm>s&iZZluzL4!a194ov3GE}jG(~Bog>)cjK*R}*&c~ZHKwwCWH$MQuF8MKIhJ_Rg@S_8{Kutx_%`mFueIvX0wOqDtjs5i>Il1^RU~?w7k(@>6xw<D-8?}E6f1?U3Qo32*LDi;w`Gq$;dbd^!5=WbkJtBJlUTO5wC|9DB8_p>_sVL2t9R#F$b@?-_e|AzzRWqW`8Z+NKQS)Ew5}jd8bCT70d78b(+6fdhmUmh$9?3Ik5gl;EVM!sD_fOdyG#%jckCAAmJYuS5(ye3|?((f8LU%8jEN>G_RSq9dn5$%xK1u@xpuFO+BZ?*8j`=S$k|?Hf6JVr1oZ#k!p@xPa8q&=GV?-_UeF|g;Pt?6V%E`%cgj$0-oW|Uy_=oEN8d%yB%9iI%Vh+^lMc(*=B#6>Sm{TE(?)%C*SahO~&o@6l?4$3lpR=P4?6{|=IVs_Oae7wKHlXY|>q0{lJCsFoP-hQHxswnYK(%Z{TXBXfg#ajF%JvORMvM*8Hp0nPX0-Vc4l!$Ea<G3JntkS%{)#jpDQYP<+l3!J9chd_{EPrL{jVnA)U*NQM$kfcI!`#~oNsgfVt7x`i<X2WC4$A!%0&{!7-NroIIRG~0G0p&ACr*#SJ&5~bRJ!7UUv$s=Xg4wB<<asBPA0?x7;2)opzfyyO!=^<CRX9%vSvYe~bzU)UU2WY^QdKp!`<I!rNYcgi#0rRWeV^o29jp6=JPfI1_VLm=$$qyW9q~ak-0PmgYu@sa7s+LtWQJVU`Jnav2}S;Y>_43D?p1GAU~yw80n#F7}D|%+iNhV|px%Wm%JCbvV<hwbJDugHf;Da~1`)=$Ku*&BP8g8P=*wg2G6YH-p>WXkxL+6iEu373yN5d`u=Bn=U4{Pyi;ArIV6|bOKCfg+(!^Lx5FYfK?zxqJy1<faI}rL578@7i5rpMif3GlAkDQR%|6eR06S3n^V-8AEb_H!$#WR0ntVz3+0*<M1e{n4*&p-F^<p&sdYld0NqwNj<aD7f)bIiPV`wHp*T-7Igf`0Pyl2w8jPk@84adYnhd67;vh6trfQw)x~_|I6cmFC3y+h77_~WqXtN+sw;^=-+^;!)Z}VgKe(xXkLH)?hlH*2ghVIb&{U3}CUw2u8I;$H!8c}TDkAC9Cezf=a0+~U&ZF^AVzFJTfYBxs7gCF5b5ZEt9W|lGjH*|FwHOs1VNt)zelC}_LO8m7#xN@C#TnP93rMmYY8NwH3WOw`Eid=L=sWDKh&BVE?)Fx{a&-ACD`-O}(EwuxOQl)m{b;|7#w$%Ri`1IRbCG_@{{;tm}xjn{x`3?K+OZfhMgx&4?`tYUti~ssT_~Prr=(2ZtRZ1!4ev}gGy6k_AP^CiX40jj0jjJqIU%D3C>px`a-Lcb=9T4b&806pa$f$4wc^TyS{O7qYY_vUn@AzJ`z87V5=Jjt<{(t1>&F#<cxwH5BdWHME^U8|rw$K{-H(2-zii#W{1kU_tQ)Uq@f)&K0s8UT+tqEY2I}rhHSPfe~GdIXUWcW3JefM~XEw|eg{v0JT{3{3rmI;yJuG`<5ta^FA`lu?Ne4^~&4=RzYLo14dFT25IRSlD;OP>>WrB6g;AYT`w-Z}0Lae^*3&47=f#F!|4Y(9(m-uPPOvz%J~o*(tk6_i2PTd%pe`It`yv>o!r{gm^D<bWX`jH*asO8k>=<Wu-6-gS7N6l0XJ6;aoo!S(~&YHl>?BNKEuh%NAzOg2tZ)<My+NKfAY_i0C3zdC{JJ_vTa&c-gT!SPVgCt!C+f=H5%RzyfUD2?<rPVdo9J!wF>nq$`hFGz5wEjUCd*x<)l_ndj$)({;xe(06Qj8nu#>(B$N11wA6JZR6~Cv8fK$X=?(PT(Nj##TgIaX*4&6jxcrn}PuaZ13#fn@{F7uF&GbZc$YBk5Y_*SWX&2j!v*IoU$H)udv79?~jc0=1cl8)FOQSye?A~RBFfKu&KRGWIfVarEItVCvpOh5fS$tM*{)>A7u&?#}bHBj6xEKgzloNFw)pj(C1MABU(7EeHWVPC3R6pQt(tc4-3+Un2M(f6o5?dXo^8*?7elr7L`rtw%TwV&|~9~->)cLh$#FPtnmbosH2N_#fj>kTa8VFWXB+CW$mqX!!Qw~$C793#w4E^L-JCYTUM6)9?kuZN4H5K6k}$*%amxyD=I!k(nrK{$EYG&D#Nx>R636qhaHrNIRt1re0U_%G+@IbK<+ZA`HI9v|6cKf<KD(An;j@LjWF`CfaQrB3M-TJHbJ(ppQNcdMDS7%iG6b_Vm-$gecNN4AEQD>%BicL1HD^nuex?wdDAg`I;mktRi5<S%K-O1DuS%Q^w}QK#e;U(LdSs3&glE4%+<+~{>GAV=X@uLwnQ9}J5>9>G}_dhaO^`4=>0Q-Q}l10S-O?i7B5L<d4hbQ_gPy|_rE*c-W2gBCc6ze5fiL9@Nb1GD%)8p**IxhO+%l|gn$~`Pyi2Z;6{H;CXECJ2Za(karj1IP>@VA?%gdhibor8n4%0PVY%Zq&iBxm7;o5v0KGo54;z;$-F{yBj-KS0P&9l{2u++l8;w7}=1a4j6_kMO+><5PuR~kVLn_i=Nve~~gOSZ42BkI&*D1)}B#Nfd<?=*>#b+`8F2$irIt74Q24+hfirHuAgX|`WG<`1CO+M+Ja*`e+H5kquY_wqInxDy6Bb7YA0K9sQ31UCt_^T&40eWCD8hr>jCLacKYNI+5f@+RwLfP<n)eKESAyh&${O2^7(-y$gx|$%d^9bYf4II(n1|r_$w@Qz`5s1PD@RM$`2Ot!z{;SE^A%;NPN6uD~dx5HSU2&_kg)#X+%$py?D<rcul^S9|+)0MFbq>f}wl*<*$pi5P!h?GtUt~ZA_Skg<Imq^0(6WrJ;En+Sl^c<7o?t4^J>Ab!_wzT6ef#Gr*4K$yRq@B&Tz=0l`G)Tmy~~Gms=Xzft_uh31_>9226_qO;%I0h5mF0rNHG2zqma|2^Gdg+)E)jpYP#~XR-A}WPhS@eyeJ_YfGBOG1iyeBf5x5iW*ZE(l=mN->u}CsLpYb??}{4Z1xOPSv0FEc`#O>h9xfa1<z}G%&RqJ+#wnV(q6d8ddKFrvw3>APtJSicL4~(=2D=Rx4C{X8ev}Bs?3J2@htaE(CBF^+>6N#AQ{Zlk8AGkO6eM}o!W1QjmD;+#brTT>X^$rVQKiFmflL3=k$ypV%t+NDBI$)iX;UTg9tCc7<D5Di@e$>MLujt-v@qfK64$O7stP0$!GY!cf8CWvK=jA_4J7*oo_SZWfFIS<4fma+%@%TFYj2(AIjYq9A2xYCNeB#JiJty*-tUJf-~=l=)4@B_MQ7oa`dnbcmGpD8F!Z6)jA9pgc-Mgir!a`XdIVH$&>%yz8(-8UOyHSd)MrSU{$c`>fO$&@ght}q$Q=PG_?W9q&b`2t=5dRWu#nWa+PX1n9I^1c>8u8cgb?_+_9P5lGXnVK*(&LzGc@92`9<`#L)4MQq(9fP%8u5fDEAE%%lhYM@2`};+T|vI-}G6#jW=y+rT;2E^3@MdeLE?=iAZ;f=)HDn*M^c&ae8t21Zjy})}Ozn+m`?0g?4gbaGEmr<W{x?K`v4)<FP}y#s~;k_zt3*$kwxu65#>@hBv}iNFo$At@&z}+H<To04JwPFn|XEe2xJ75eMMzZXrI2DEIm$|15EZ*sgX46b4Fr;Z)}$-jTm8&1I?`FT9cRNl~FD^T$04Nbr10vd^)-o7S4UDlRut#Yc06a%w-(C1<vIkm(E~GDNeZ=LGTP1_fA#oOIEYHvKxhetJQ|MdIj6WCT$K)R>Q^szjU?3)}f#^%3*>zPHOuoFCB9^dTfzPmAcN0QIykjJ-#@ac4M+{AYskBxuU-kVt(j8TQ;do7lx=(>+nW`uuX=@T*%WQQwH+B>;zrk-esBCm5<*(Y+-Ln}V0J2~Fb<5#2dJ#o4=?hne6Ep>7057tvU24b=uDLj}>QGNd)bJ)c8anb*k{iaZs}9S73238|tbb&qTpojoFFC;WuNxm3~kfT{u_U4b2k;#F1rEtEoeLT95`q8T&&@>&II(?&Wmd$y*f23Z7>!BM~kj&LU>eza5?qOuhSLHoJoI)^zTi92KyGi_doq0q!SZNtxH9J-`T%wNZtM2wlXEi0qD*4e97=gHq4Oy(g22UjZOi^Vu?BplHbYbfy_mq1?chIsEN6ahQ>l@IYzx&rJv;6@WG8qCXMb0D-5JE<xBX%l&apM4y{!L||pJ|E-;3Ww}M@Qk)JtyY^N`y#{Wi^;i5)}uAR@&KDi$#}Eq4#%31ubnqH18xgoQ5s8|MC<xtusPD8R$~h`lx2GKgYUz$Uo6^#tkfQ$PlaY}4hFB0Qr1@OhEqf#EvvH5U94UkfvuoQp7w<(w+mh6<|8WnM!EX`w_9inli1McX<U+;UsPoW^fyuh)}@qEF)#4rSu8#K%3`5^(M~Til@5Rf$t*Rxd$D0l1Fo9mcfRiWr(&g2+FdJBSIjsCsmGK891=)M>;F}mc+><KmD>#?X+wyS9apZa3tJhlZOO2qyKCJQ)ig2kI7Y8xp%T`N^3$}!H90k*(%zE<P#J!N3vI71T)gDheDfeiqyo`}t_2>ZK;4I-{uR=Nsh~!-8a6eyZk)4c47*+u4d<$PaL|wQquT7+C$~63=KlsQ03p)b?^%;tUN)kYY^t3p02L3D;s)?2Uq($e7%HW&;sHgPf+v+=1LGd4=R^(g<V;wcZUX`-M*^|(Yvxj~VM93lJYl&=K^^_dPy$>d+@Nnm)Kja5?#}pBXPukxVlabo;Pw3naHCa1IG>E^E7W<j^_2Q%Bk*?(urS2ZtNor>dLrCcG{h6tr&i{u6vFLV(lE+G_}|lowhgml7c-07`*v|aOn#PA-vIzfmn|CBSKDP71L<&yqnD?unk^f+>~;(oD6`WCIYG%&(+hbbUs4JE^ry#!*S0diAWo*ooLJ}5E`^f)@t(wv^Y_f9H3|TsNtq?d*F|}4eW><6w@EV1fv8_&UbX_AYXgEr#_-+l)L-h%25FCSsie<fMm;pDzCtEo-e^&ktqB81`|!mUFKaxRq*2X#s$Qv0gS*l?@^~W1oXXXh=fPo09u}Qf+ado)aopCK4<*m2c!3UthE!0DtWvLf5Ua;`stMb`Z;52GWN$=PSEDiGznajZ>1lHz&g~n4f_kL~IMyRd_K7*Me?n_)j`ow@e((5KrUid<Iw?Qk$c!+4a%z$k@Rg*%x<suGaKC-~`vaCBjt2%k`Cw>hxhByT?*g9S3Mwa|AohZQ#yS<~Bf#s*yS_z>A=aynY7#K#E-Hu9M2*^HCaB^I-}*<FzLOr0$P0N<o}@`Qtdn=~yt359?JHTiBqTCEr~!)jExeCR6q?M_>_ccAZ4yOxBd0E7j#M@z1l%l!9VVnk!4|Q@XDnget*d?>W3YkD$vU~yH9q5r+)fjHM(z*l0;$jDxT2~eN&(+1B6z>6#&55mSVs{eJpcqsIV!`kp~w=x08^X9*RSt}>J=4R<#;(Mlcr+6oLX$Q-F3mU2_u~Zdx7%>uhm|b18#PhEqY!~PRc6!?h3ME2RENF67x)_bpCFSk9!dr{*hnCdM=NjJ*Zd?N5|PEPDI`vT%X*--(;>Wv=0GO3yQ2Qh3Q?F!(DYrq2cEfq27Q#Avz?Q;;WZ^*!UhM8Z*j`x%s@{Y00JZB7&+Fw-sq1HjYq=lh>;aws-YVz|nL>9$7rQMNZvdhX!xzxamlTI`yUEpoiN$)gR!lq6iW&=R^#W-@gXb!>D8#&?Kkr4M+&gQ_lGP?-vJJ<{B>`6?D<48<k^sO+=WriZh7-lW2u_f#q*~@Hl%^-!)WUi3CCy-CSBl-|dulDKKk&W(xRIasyJLEf<OQA<hn^eLGM`TyF^yMU5P~ff{vLZ9@Q6ri?(QE#C{aiJ}`t!a(ONT`;v2aZZf<t3k!=VydU5t?1tH8GOXE9nw8%uBD77tqTnAIsK^A8GX_|IgAS9dQu7zXf3nV2<yd83g)Z&pTSu<%$kQQlzG!Bijv3u(M4$D03aZ$q~`Ix+4}1FXklou{P=o77uig|vdH>29rfc>hHw#43Z#(!eFICKndcQX2_k|E@d0sq3MlxkD2GF#g$SW_JD%}`%;ZE<!mRn}uO5UZ)=Pr$360O@&$uV<r5x+)WK#$BiaC!R^HRhV(mUZ@IecMfV4w=gT0_En-6;`zi23st&35jBwFRnB1xK%^BBFA-hUPq+`+^h;CLykG=zfUE)l{=hfWO69AFy#awUx`nx^|AViV3l9u>Dv9gaP9N`+IaoP+*2do;e*)BZD`FXO;jDfHM@z0IJcv7a4#pWH>+#UjS&hJIJL0q?9S8lt_t!Cg>o40d4_u0WHc@gRB%_L%;z8my!e{1KOYqC=+5#ki`_85-%S)AM%OJRefEyrymo7aQiFl**lqzSAU_X=wl*p75Xp{Q;q84VLBb+5R;l-Cn_pYqHl$ZD&KRmM}Cfjg+E9_Xqbo+TIid7YUL8$ds6qS!gh7pNp_G=LVERS6h<08hMP}W*s)Tq{)~w>oB3YljZOo#n`k={uHr1Q;lD7b_=(Ak+EaDLj4A0nq|S6nG2H4?u3bEf7aHM?xaGLK4qDQw`=gX?a3e8N8icWldBQR_S}J&uX>C#bte1+O)st}wp@qa3lN6=<bhDPDubLK>;w~s`hCgtSwba#yg!P=9kniM?r0&A>@eq|v#YpT5&iM#__6jRATG5DxQi|hS4Z|6eJJ*UavxCT>kQN?nnLmjt$gwC^hiGw=M%GNS^!p?G%JHN!c{)SBi9f110P3d9BgPOZ(Abekr;ozN^HU8UO+gRW$Q%>I2q{m8PYw_m8WIf&fgpf`!WK8#X)Yg)_0>FgIBMH)GNMOx-l7;gQgw-}?k{R4d}k_Vja)AsuUK8}HtUbsc33&hGSblzG!{!))>avUIwhY)oq|!9P%L#4iic$Ed^6;jHD{#SNeqR>Sd2Bh{N%6wtfVd_LKIFYhNdA>FT+qMD2)0aGA34?gzS)T+s{1&S(8pk8l2KL(Rx3^1J_$bnuC|9n2ob=TKn77aff2ci#1YbVN}A{u$!_&6qBz&G|{&H@{cl4X;V`{8oeyBB%&<b-OW1=#&{&y4>w^PYt)osc+8c3>15KvQx~nD9vkN=pmQhbLU#JfSz=okNvI)>GlWqSr6~F+<>tCb3(KZVQA*p9Jd5ay6muz|(Cl3MQgoR={PH7@=%r+7-MG`ZGJiTzq_<>F8q22o#}Kttb5-+6w}j0~x0(-M_G6xfWZ-xzLs7Ceq|i!K`O3ZV+oGEdohU+&k_x#D+<anNPBT~0X6!}#9}~qb!cod&XnE0NMax3^Y#d^%;+Tv0o?)#dWp<xSt&xQMzg&<KF>^m73R9`9ijinTsvtz3k^%))(M)7i@oXehw#S)@iIUB0o<t@TF&j$_jjV{3r;|3)dHNOOW!w_JOXTBbgg=GUmd=JNzV3QCq^qLEjWR|j3BMZQ>XVtwF>1VdR31b$IYPaROt`E^W~OnkA5U31MQN$1vSfrd8&dHxr;JH#$6-jr;&0}qOVlx49nwQK9Dh@gsM@$8?hHw!W}rH;e3vCNq&hGBI~%j5R}_Y#F7%vS@n%jm)1M_XW~MQjM|o+lDxQRd?cp{h;#0_PE;_7IC_nq+-PI-)Pj#k-t!pwB)3r&~aaHFk`YdW5k~Ko6R+^SV;*@S=Sbasgq1H`N*M2FPT8C&zRJK&~&`7;LY!Euh9vw!*%rH`NqC{5l?lUdKl21vkPWg!)wltzdBBI+ZDxw(oQuKF%qZXAom49kSQ5A}av~76lj7&WCpou$=shMVlkQy2ht)zHs$do7R%499;Fh;5N#%ekR@#8{gOi7z+f`prjkzHnKOu1?$F)7x($0Eb18Ch`jOl*Spgt(J8x9}lG^cy0TC``?)Jifv`=yjrbl2H5>-wdYW62<cz@^VuX=<%+i#y_jmn$=b#HIbD}iR;aB(-p-o_?>7v^%9ORL^9HNL4qI3G|1Y^JS%g>jVYNes%ms7h7K8hRridQnwWOT+Uxtzw<SbF5jCDh?&jiRf>Rdl^;i9ho%BeU6f!4`RGZ#zo9$Q(X%l=JpEDh^n0n^86Un51`7;Z%w$ysEgGy`-i;tJYeAwuHlQv@XRC30usx&THWbSBYe|wRKb>fg^(P{f%GP70~`fTj+#cwg68H*fh?IH4mNPXEBPFM|2grtnpUov^oMa9|7BjuPntIxx1l^&kGPtk)YpHVEYiN~>WMIwSTBa5>EiczSvOU};TBm<@iFi0SX;sHsO#K`6VRAY`&iVDTkcoYst5n)IoXaK+fKrk~iGz0>I0KiWVg7*)6ftKj<IMTzs?jChWc;^5CC(nJImqMssfY|6*rDLMc%8#Xw7?sE#<spUe4nfO5e~0E$|NV3dX5<O5VH?TYPercpANA-$h=`wp;IT{=LEu>@@c8el4u?UBJ(`EJKG(1wSAaKT?K-=_=5LmdMbX{F&yMA>s1JLm#apW8-Vvqe!9OGjG@eqA8;7VB2jP8)Gz{}X?&7=|?o9i~jINa6umTJXOl{0`T~AS4X_vQK4^z!yI2lAV${l}~bMWv2n;46~l8x1D*ycg+rdqyAY2#j4fQVa+tM3`d7(s`Fx)#}3t1D~&u;4P5Al@Z0cRL#T)`efrGGBo?0h9=Gxt-h}+B=P2O;zHIz2S}rT>3~0xyo_`w095GGp7U3AK~!K6(#1x06^RfL1G>>1Sp}I=3pj~Qg3B~b4xMRAp01Gjy&weHgczdnf>a!!nFxdN<Smn&bAHv7jlpluhdY%(hHmzF3m(>8PO`k;}&fjqbT=1sp}|m?X-?`mus}B{!m2kpxO2br>gN39jc`(tE!Ezc}vOw4o+psJ?P|7fA)bg*ss#NdC2H(_lEoPN<Olb6?qIQZ<ecW<BQo50`c0Ohquf2q8WNB7cD#2%>blAI(7+V_y8y~55e%$EG_d=e!HnjUV3eB+}TN+tH->VG|?(7IZ2<JmUFTSXepF)E!|pxCF`g*3A=6bp=DU!8htr!Vlo_j{ujX0y#_aQB!JmLaAEZRB^4CxBw(GP-So7gW(wn?_({X&mzh^(PL;(A@jFM_WyL*XtptjO*GiwYZ}lNj*f%5dQ72Q^$p{K0cUh>S9?C>zKOy;S`{=}ONKxb64SCC*p02P>|7zDo;pb_2YC8O`MAI!ZpG!d{`;r0=?DQ@o_&6+t4xd<nx-Y915iBUwzYE$dI5}W?EEMIe`fC=fK4E=Z#)X-?tOQK1+McS=0=EO1&C6q|&NMB~tN{>j<HSH-Vd0<e-)kusAlI_y?`EzHM<iXA&trwpCu`w#v!M$Ot;%EyB+x{0ZGZkt6SFXOCSV3PbttyG=T;gsnZ>-|r9@0ns7+#UGiwxmc2fUNfEBlVdk=7@cEhc#2Kp8r%T>vVGXLYEbvvCiwiU~Xe%n>G!X&szxwM{jj2hnEC@7izcjm2^+Ni+*gj=&?pmlzP3P2_`q0IJ$uL`spXo2tFg{&m!5~ni*TC~@!ak%!cq9JoY`)fd>thNFZ4~M|4Y82+`nk00++RVZ8o=m@A*&|>ikO4QRo|!~WYX&D?H^hkLQ_hX)*6o|#nK9M{xUw<tem_i18RD;NuKym;m%1~fJpkf8o)qR~h1qFfKFU<$AY0YL-`PFh^Wyf9fshbYfEHj!I>Xkz=_0ZmJZSgZGm7hRuUv2ipc*@SBzOSx7+<i)<P3HO@0^o5a~UHZwd442@1^zSqx-q?Ej<0bSx?*HH}Lc%l%ksbNoVLS#z63PR_-3-Ie2U{5Tu`w2!Y#dJVZX)_jE~!*e3b5<sc~v>O)HV^J=5z+|OUoD<IfcKhF!Tp^caZ0<R^&1c9^XQC+AEg&L*)R2NB}b~(}btv-60cm7uJc2ZxS1L-2!6LxaXA8$=%bBF&eLmKF9qPEL+SR{~!HQDN~S-`A5w~~@&7}NG>nV5I%i-@-YXZ&ob)Su4zo}oJSTCj(C3&Y@>)YmZqT(&2$;P;Qmp-Yg~Fwskxk|V<3)xo3uY)ng8jM@!$gY<l|3$KrAE_EFC3#Q)ZM#BX9*GJe~!fGIG2hJQuawXp5ZNW(G0{nLD)m{H`F4g}vSR1k49PCG@D#ZzYvd10wUg$)IQCm;FB4b#5`+>FS`*5Y(5FsCMAbn~RoY)X*g_gu^@{RKN-?d}+OFz_%St8K*D7OcT#iyT0Ae!G&{H)lmF$y(Gcv=+QbBu*V>FAd8YF?rEHy@~&w3+>3hoe3uzUXA}xeSue7b&49{!nyqX@Cbc|3f%n&l>)ARcJkeskNAUMUg9?pEt5p!GaI<0m3wUy7Dbh;IaM?%Ri(w1$UMoKZj^~Sgc{9fXEI^cRqj)%>N%AtQSw)2cM)Jb23Nz0gwxc^DDlFAVS}vS;J+VFRuR`y-%Rl%&A?Nti1N#cKpdU^1Gjt>U`x?n!M3^M`{wSdL4~G28(##XVH_T*k<Rikx^cCs`CJ$iloSF)4!}tVs&Qvn@fK^LPgDO&HzE(4w}r<+Mvt*?i2tzV=FhKsz`UYC`4ruL8eRTLd!|XX4Wx~+`ROEPYPEW2uuM!ek)9!FM%{c=NzjztgpJ9lIyLk46n(1^eB@5CLT9IM$PApg0T@fJlf*JZeG^%DzxST2<UE(?B4*2n+^M^{lCQDgthEr;0SpddF275O_|CiT-$yI)k#sxxUODFB3yUwN2|X>UkY0m=HQr0Q&lGC07!I!S=V_qWvl``1LpicJ^)d>?4RKNOT26w{vR2(KabPu%F<v0Gt>!>MN&4|Z~$_t-E4y$;%}(bu*8l5kn#>7k%w{9^8oL*TN+kES{R+hu{SVCMd(7Ytbdkp<a`G|O4T{zY>B_xTm+qwY3k?OD6IQ}VS!VX6Us_7>J%}llu`r=33!b5ED`erWM3mXzWO`agqfX|#TCbIuz;Nnvm?h_#@zr**Z8jzo)du6d?hUzgn4hywS(peAjFE@Kxnr<7~@qAxCe&|0DEdaI$V*Ul7j9UaJZB%u$re6Mu%Kd^MA7ylCWRt@&o}d%e<;l1T}&9m*dSzQ*&#bRBVl$(Pg%pR8L>6=qEiEcqki~w0teZyjq%SvIFWv=wAL$dxJh*%36#7n^Pm20S4z`MkJ}z5!J%1;z+j&2wKOvz2Kx?G|<k1^9Pjvit6UQomnuGcK4o1yw_!x7vPo^4in?vmt#vFK&P2)AsJTlP?E>6?K{pT_2XguW1><Cu%{thR=Qg>nVIvgLjkjE7roBLmti~vHiU$$t?-L~Y~f){-w_qSNc29J3;5U^uNk9urWD&G$K<xb<qVK}3bed&>?q(;(9xru_A&|oWT0utcY}7A?8_d-N&v{slXb9~il%k(@MeGRk^*;0-{um(WZyiB$u3sO9s<LrSy>XvqJt@sW%!O3zoXy@m45blCl-By<Q!hg^wl>g@bbts-bof6S;n)>rY{QVEFv@hUonx?lEs0s=t06~kQd-|=yX3vV<l78>G!=A>t(d8m32_&oOw82B7(N%3Sjl^DhJE~z*~<)U(OkBP?~E5`5@6z&isScei>S*f#%IWFz4e8<TiXE#j6BzbBNW9_@>(8`S<rrA^xiUvwH5;Xj3V?H1W{m2|NaL<mP@<a@xmVRm?jfGkUkSViqyrS~J_kbggzed06R{{i$aDB;K!vW}W313X@BAA(ffEjyqXAHd<+{TPy%8IK7CDU*rIdzqZQ((bAurYg`8y(?iy!!DftjcTw20S8SvM&gHHA%DEzzkBk$xP|OAutEs3Xm-ZZ)o0TT>#a>U>@PLcWF*6a?%He)sN?v#B@R(sU3JaJ%H;sd)!JgNQ<T~n1Mr{7yGvSCos>=d&zW+aYWrMsto`yB)Ww7X-JvnnRa)nuq9Mr4>@~m$xWU2%S(^Nm$dw|FRUdLdLU(cw@w;%_-BNx%=bk(8ubu?wwAAf@(ZD;Fz0t5*~t*65B{ZT*Jm@}qc->HEz`kvSqb{h{{OTP>rL~i^3Yb)lmaZZUM{7Ivx)474$^4YhUuomo>rp5bbg?X?icA8mrl;{k~pT&g)=x`6_JIn6Xz0(O~j|1*3lk4+dnWlUS@TpWT77M-L;cW}nY>H^Ux!f~uQ4`V}&1lC#?r{EvC`t#bZ5nsYwm7$$Dg(CCZs!eYM`ZD8BX?#(?7TX)yg}+$#X!wl#LizXMUsD!D$qzVlMDmSP3Cpsa+&?}b!VTvN<QLO{@8H{P<ng|mn&m6R|5L@o&E-`2PSs?ANG0<mU4!V8k9)W)={{G0T##3l*)T)5yS4j7|*G*3vo7Jp-Rm|PQ)V%8nV@KGn{{lZel&IuB>*P@I6|UVx;U<PK)9X^67WFlVx!t-|@13EqbAJOK;c8$W-y3sw|67VA-f7S$rRWA<s$Z=JJ?UW1BOcMJvOz!}fno;z_uqC-M-FC2#3`mF_TT#y}xtw0SYa_|96b9P__XEsJEvMZu^e?F*!i88%jFL($P2TUy~zM<I)(1Rxv4focPYo=Gex^yi_=%tG<HAm4jt+F$$>C}DDdw`<07JbmWA*TNJ9!X}$%@>*^VK6jwp_O_4o^n&-ms->eYhnCSQ9Yj827K>cG(-8c_PE`bjOWV3dq^pjRbDjqQ8+tZHzRxUz5!OF$ozCx`8a+(y>S2>h6}r&ranX3X1oghc%7<<^HKoZ8gg`p^X~LLmV*JILcGBjPX;Xm|<qYO~5}h=K0&EUZ1>KMSyib4sQ8;QXy%aS@^+yvQ+Iy+%kiVwCagkWs{ye4#l%A4w&+JsGFd)<U&=Eo!6SE?XY##EOE*0;6?uG9~A*3Z4FRA|?k(fym@1&YQdYDfg9(~&6lowHd(h_TZuXeBfw-tNWu{Q6{w*BYj3fI;f(XbG{5=hsXZ__yAI%a%pH^~;PH>FTi&P+Ws*Wxdf4`aD*Lmbq);G>QKj@XAqBI?8PRW4}dOMosD*hkPfk?J0|+$i5nm25AuSDH<j02gN+S!j`G^h%D&7OH$M_MG=kWpho~FCh3Y0eO405tMWWSQ9k5-#?+JQ3FszVfC{7m!BDnNFX0kGf?-%S9Wn-D>I*>i&-h_d;@p^5MKF^D1a}Kyi&n3BIgsX6Do&c5CkylRh0A49gbsUFx$W<O0^LTaV!Ex^>CCtcRg2-+X29#vReUI0}78LZ4wxy7uyVz4hZ7&vxObSO~v^%13@#v{m5U+9D(Y*I1)rb;oj@rsbc*d_aw%3)`nF(6{&fMLe0Nr_|N;9W&SKfzmk@-JvlH%!%)*G0k$IXM@#g2p6+udJnAu3X#>n6j$#BYUB0lcz@zwLVSf-R2_)edx!Snv+MlEBj0`h@)2171=P<Wnn@1e7^7$LscukPB{|8OofqcFdA(~=y^A_y45pn;AUK=O>oVk5`4t-l@E9FsXfwpSj%q!a$nsU5HVBK1v41f0^+4Oz~nMgUcm>-DR6sjnXVA(ZW102e}ap0&4WnSZWfs7w<*2WU+A1tt<y^V$WSa))?BjIv#3P0iYrepQ9hF_#>AHzUH$a>^#mD~8j;(ZxfbZE5tJ%OJ`P;B_@$FlU9-G$BP9Xr5C_5C`Oi61_VD_RMrKF%r_f_tq>jrVh}0UBeojV7w^V_*FUCExaKP1?^%VE%iPl3o5XyEad&=$mTz!wL~490YYM-avEt$HBe_6@;|OD>wz9!;dh_(57U#v=yIc|M?uvFNe<4I!X}#$Kn)lsc(e!UH#FJ<t*inK?-Y{9|(Wb7z4o#(7iAKrYSH1`%?TVXBxWNeAmB{4CKME5im565YBr623}mjkVbw`7;r_&0fFJ<5a#N6bJrW@;hJpU)d5~Bo{i8#APl?2^?%1K+MFzifvOPXZpcQze?xR7`wi3!!zUWRx~H9)9Z*Sr=6tSX)L$`RrqlcXMOWre)4T#Gn=Z~3YBPM$_@@L&z$^jAQ}BmiHZY%;GgHBtCfua<|8CMNQ{f!6ICt|16|u2U0@bZ{8CMkm$iY?E&*kk~z|2Srw7c`9YgV4R9^ct`jJ+SBHx_A%5eXw<vXI4DpnsHFV9i-cjUPap^Vls51>tObL}jBqfLuUwtTO<2`nvD6gKW&XP9=rK`8TVWPn`_$iQa7FKjDwd&9m|sjhcX6*#O4D^BpMHa-TB2@_VPZ<s{GwtELUSr3+EA<SYz@5al4S;>Ueiz>d&mbPkLG>Hr)4?`dD`%qk=SQ?9K5j~Sf+54v}g)%?G}gOag$?O;^EykG6z^6}+Am1o{WiLY*2V4xH8|0et)_g}Tq)6k7<+R)id4M1U$!0PFyr~W|((S*WnmZ<7u7${Q*vH!u+LL-<6_NK5;@w7XGUCB}Zba!MBJ3YDOH|13Hzd74BqyLtm>`a%dAEjk;8AI*T)hx({J8i%ad41GLj>lWcky=tt+NVKIF-n}--Ky}u^?EdKYrQ|7UfC@=x1e9q1X308a)xVGl9TKlUcMG3#53ZV?d!9UwmqJFQ5fp`CA&p`>Dx%j@lWf~YS@~wzg26dtv{zzDpSJo5CrP;-G<(`Jf@`{U>mcY5_gz|EV`tmEMO*v+oZwcE&ZbD#HmpYVEjS|OYmDC$$aINA`zx>1v-E$7P6~rU%*WXdw_MUwp4nng63Hz0~e%}GXMrRXA!WakOS;ANgz8nCCMflGRz`i0AB!M036TXHp|bUOAB>y%m}0XgpV;Xw|&OgAP&<|_ZXWN<rtX6zCf926<IYJRD9WivRH%U>w|K!-wYKmqEf6RI6CBIRhon3TLv?yzcAaO?sp^p3ofClFdU*pkOP@u15?C;@Up$Rm(dXqana)R#^<)duzL70xVgme3iAsbGdH<G9#I}5Kd?iG$>bhwch@br5=w?txDaAZjQ?te2@UD6;hhtPM_(96GxueLk#71uhK!VqOJ<zOGzRVi3o$j}Kn}*^#jQCG4gCc_x?s>odOplI1`wDeP&;l&mZG{4cuSpgMk2wOJo`Cmgnl?*sO)n2kf}_62ufy6h@BfnqX#Mz#7>t95~fgjxIWW0XlzyX46B0pmjr1<Cz7UczyKvE6cXf7&%TuwQbGzd9Nc{fsbyA~O2mv3yCEn+MP=g?oF+Dsj=gPP3sr>pfH5%tW1WGf5fq9MflS!-DWli2eKg}(rS~Cpd?&1$Ojh86NN7aAnhayG8<@n)2!fQTf*L<Ra&rO%f{dX^F-fU(!l+b<Vi-b%AfljAWJCfH2}Ob=B?U=3U|`GD$+F@3I}7D2(9cMco7$0}1=7{Qff)p`dKtPd3i3+Fvjx7r{>=#iFMyVT)@pJJ3cI`Mt`vkkSI-P1Q@ub?QWnWkh?)EjA&=hymRxke75S6#VDecNzLJ^XP`U?<6Czf9KoTHWqb(H=rQK`w{Miw)&1^i6{C+&kT!igi+&1JV7BO1_5<8uQUOlHhuj_cTYpOYX&a-_rI(LL=c3<-{y_q>UpkO&wRyW1qI6b)cJK5D(tboY(jbF?4Z|M*hSyj)2&>$sNNZ|4nuH$p?TXM4!B|8QWaf*mGBo~V>2W`z}OFI{{YI3zRxbx5gI;fqz3iZ$$Jigoq$eIehjg8T#OK>-8@WnAM-gQlsQ!1yH-wD7MQCNX|=DciLF$ey3&9!H{`FVE+>YkWU0BEaWcNH<O2_%&!N@Ewl#dN#+rd<L1QH2LI{&-wqr2c%t|2}U<9!E)m1-=Th;{LnnX}Ckei_s<PL+&r19fc}ne}IM~miu&Oz+$X90v55f8Vf>vYg;Ip!vRSgIKQ6VtNAssQFppJEr3|xwaBEX>bvjHM5}HUfQk|Igj!7}pau^c;32)WHfIc7(KJNlOABrJr#U>-28Jbm+MQrdfL!${JG6L0o=3J5hb4`~C{_WdIycsi?waBOMR%zC8t0?=g4g+0KZ8b^wXPQKgpgUm_%0?Ar7yDg?JQu;cv6yA=5QAbylOhZ3KamipaI}-Fm8^I=I+QF2%xb5)N4h&G`G3vhe?<Fkq<n*9ix|>y>&RXhLhZ+5+?W`gja~Qry*0sQHDVQ<ZQGvG^JnUhirFuYDl*hi}pUU-U4eP|8I)8GJ<%+txpBm=CNrsKG~l?7lC~Y;z^NW`7Mw{j50h|826kr>xqn(1OOLTnTMFN2Xs_<fGl<GL{%6xd-C(UN#QG_RD+!7?Gt{x4D_J6Rhdx%MAbS6R(Gd4<gKkKaS2eBFDV~%)XVPGmfmh8pN*}`f21ZRCL4Vyg2onN_BEsCYF6-{mylSZyp)v;$@@wEJwHI_A0hJ0tJ<%bS`wL~at3cH5w6QSR?{DFrq5pT@>r8SNhI7VnZLJtXBqV;`?Q$p0yd=3I?JDOqD+fj?6}9zgBN1SSdPSTIF!J(U@s5rNhFO#bq+kAKP?iRn;1~<M_pnWx?v6D-=;7zHj)$o(|18hoUy{9z5Wj&Fiha~Q~%&>81$<Aw9~yu+#(?jJZmSi2-ITo3m*ueAMaKGuUEaWa@`m&03@1VU~6T=8-mHiWz%6F`tEXl>v%mAt01%u*|I8v&Y!V-m;A=qiP4j}Y(|&Ml?A!LPYZ?Z3*r(4D@;nhtJykr^c~U3!L`US31kO-779|RQwow&IkaW5j$=2idFFv?DHzbFF330T{^tw3EDmrz<XK4olpU@>cwJ)U%9)r4Dp3%po14XoYAE3)5_FD0D_128lIbdEqO{O6+t3oumi5gUevr^7<lIa~fcXXu$jF@mx;PACS=?qy+aMEbeIpDS7VYwk?rF+uwJnsHlC+Rdqeu{-pz9wIJiv_voIL>cp<X2L(xeU87rEg7YeL5SRxM2-auo_pWcQ{N8_g1pqKIrFY^F3u08jv90Bho$_*Pl_ws-5P>;1*axX8T!dwF%fQT0c?<3&yF{jPm(TcY(P`?7Oe&ttjQ>GCe?T-?Z;pBCQgUd*|wxYniV-mO0m1)76U#z0*pT&Sg9VfaWXbU;PP$f&%c!&B<CzO701_j{BY_p%XD_YPY-Z_N13-|kB_Z+Y>;^{=k}rktCrxtewDwwZb`bN6+9ouUOjoxsALi-*9X(+x;iHZYP8jY)*W1pqU$nJO?Smy}9IbxI@)UQLem4isIcvzch~<|1F4tz8IVlL=`$oQ4!8f(d0bozjRWcrUu+5-Abmku)66^3^@W&=hjL;wVA}8>ARX07oN0fmo<aROLZ=J|v3~#wbj6sDn(HL)`MZ_lA2Q#dX@rtBnivX|u~d(_~glRW-}zr|t*DY-?tW_M_bgl)r_?hr77&J_QX73PVy-861fUf|aPE<XTEnDhvn0A%p=@5F<HCA%rx?2ZC@o3S%6ELJAVZh#^HpL_`9SAPSPCAcYS56N0o5_NtG(5D0mDtZuBz@2^x}NvZB;-Axu3zEmjOJ*iWqofFGPGSrg;?TF#V^3T_&jM$~aW*daou+RBM&^g>lHMu+XV7QDTzymer{1tGpCL2hkhI<f%W}Yf9ITMTq7}n0A_6c;@?3cSc2fax^QO&aq!)b$?Zy5SU$a8X?z55)QXYNGM#i<R^W$idZWA%{VuS7<^MxCt0zRbQ!&lF`8{GD~FpcTi?)%%&I;)CR<z|AR9Ir((gDIY0QK2WRj`BV2$5GeQmB%*QwOH?hNfsx0@5*|F=*d8CJqs^418qPY&W{W<9ydZut+U5i~!YTRq`io}bwuG#bnT>?$oF+}DW|SI=qLnZRX`Trvu%K+vQ3}EPycZETxj`s=LNNYid)@CWMQ6pmac0s)u%@v`V6^gxjxV$OVGjO!q(G8AB)6<{?<mUhxCOpjT4Kn`yzAL=!-v9q;1xH7-=ZLsNdHuLs@<`oM^GZ34`4zj+y7yonkqIH;HH<*S(`{6xHL$IWJIh+H?ahj)=_(mU5n$L$BS$_>}9lBGP;$8CRuuq@nsz_pQUz(s;KUd7`ZJ=D7UD%*V7oC(Sgo_>J*swmQ%RTq%0Np+zEop=BEZ&m)5n@#W>nPFC77-pA(b@3(}LNq2d2UtfCP<<BL587irK6l7gig6O}e}wxe)WHr#r3lyF>%U}T*H2Yz?R&P(T@Y1@|079rta5+9$#bfZ}#Y-?U-XBdzg^Q=WPbTUOJ=90s@mIahly|9`(2pixB+p#a{k0xCU#fn~`ek~U)`mJwas+_`Ib*I9GSVwgIrcn1>EI?Ed=UbVW-Y4{s{Sh<V^Nwve^7}dBfkA)lu=-}u!!m&^!=Bt&hNY9ETq4eHXi*qyh_1k+LJhwhaW6d((dK1Z!L)HKjFPslZ5FdUC){c{&_YGgk0^XCKr;DX0rdLMHT(yFgV4D##4`uQ<=yCR+#N%Cmuo1H+UF5KEd8^|p(xins+Mohlv}HVUZ7H&`3%~AZ@iNs8h46iya*eQH`);?$c6E-%Yw03wC8*tm@M5;)U`j_1G`&AEEWglk;j#nV0O$h0SX6OC05N>!y_x|lc0?@+K9m#6RC7)UQ>ztrimjGO7wCo(>|1<kSGph6dWSaxi+PH$dG7d2O`K;bH>*&=Noa3#3bMT7<^vI$EGK|LO&pPQU5>!`+Y}d&eQeh#jPJMF{J|mmQsDh2&89c@ghPw6X@!9DPR~$ek(EVIumieMJNHHumz_8&|wGdWsXJ}D*HOBCTK>0F5F1Z7|`NSae(}5???+~G&PhHu=gklb(`<|9`L%ryWfw9$WkZsCyw(bolk?Lu*d;}*FI1UKdOGL#ytkA$iRjCQS7<F!mfaYH-@q-I^W-CK$-<CF@v<PG|x_r{Nl(}9fY0`h;l1&ne|_<W)oc9ME1%P^o((~L>ZJTy`!)|*S9vMdLrUvwtzPx@d7Fi{mjlogNxVCMG;$43H<JYXuClaE&&#ZB#;7tO`F_JdgCd9`>?V9y{)alXM>Jy&uxK~xm7h^MK;2g1rvRU%`#^>asnF@R|SpHq~x;rn#$c@z+6<VM>mO*ljHA7&RWMXm|Aa81y(2;E}qQP7^Ps=;Jn$e{e~7!KL7jC%E~{rn>+YHPY<6QjVZ9!2j3CFya<LIfIxbj)ME!o$V|A}Alt#2FI&XT$$l<^9Z!B~cE;`rhCY&lc?(^gSdN<+3GG5g<Lnxr)Hvv;5ERrABw%FLX;$eRD}DiRLtTClAHfo;Qh22*$d9vl)S(xq<<+fq(YWhs2T_@J4=h9D`OR>5U^YtY;~@WvKP&!OD8I0o4y;84i|1BalrARtOeJF5oHffFM83J0a9H@%WfNs>g|7(8><?d2*gCe9PyvbyM(5diYE#I=3_y(aT5PobMA)2V9Jl_!a+n4Jfz{q9bAx%59`}H?_c50mL9`n3x!jAS6?B1+KPs+ss}`beEZ}KzvkK&P00yXjDB!T_0pb8hrF1`!W*F|2`(|x^PbU3|_;qbbBtlw9w{$y<F$QY{9CiSA0B-=^hl?@?!@leCJZ8@49M3r)?vX`LMuH#8aXuX1x5=ov&RRnQoj(k_t}Mw&8qu+=GNYmB8+VO+{+gscB6JN2&=Acf0KmSq(HbPV96*<luqtZGn<i%j3Xr4TcER_;CA^e0a!iDQc*q`d-kEPGMkvCr6Br#^{WFVXu|R35Sl;6|QIVjepI0Rh@4sw<qvW0Oc(zVQgD|2eCL=c)W|I^dMw6V>P-fG<?VHQ<I7RMA{?dCeoZ@*Fcx2Iu4w0=LpaZn`-r2zeb|hX&^KeVd{dsfCD3k@SkdO1Y54XjL`MB)!Jo`Q`5AZ)>J6RR=_$>jy97K9w0N1azdWydxI<6kV%bhAas~XW<{a)&Qa$KY6PU_a_sX?uN)}II!n0gwmCaSW2Z4_&*{t(Is-9W+QGCPFMF${*-VHXzxC8(Lme);7W9Ta`Nwq_MsaSW64l`$KSEXtNOHBJ-pI8}a8cS?IFt|G-0jv05N)&x#4*2tQEbaTg?YS(pBwf_3G))9@j@@h4tb(H`hJgJVu()>o&=9DKDmUOshV>|65wpOaCyqqe;b4G^NvwD>u?Av!mt)-~BFGX#&>U6D3*$;&&s6#7zHc6pIYZEaL93&ISgA#ctnnPe_(Fa3u;*n$&6N5UCMI>twaYRIfL;?{}kR(Zl1NhjKsQrhafU#pH()RWP#WKOsMd<J%IFt-o_q~4cyQUF=dFmJR5A5_DBkgdy7km^R>R>ED6Iy~ifU?6*>Z}gaBl)Q?8(8F9=txn<ha(o|`z`%BMSjA#A38Tf+0cj_wnq=&&Kv;7`)?!GBH}T~Eqwmt>gX0Hs{}U&D}-5Us6ZTJA&Yi2qdF7%(dNN2tSx$Nj1A^wDa?^r;B_2nD|nU##}PKo*h;LOA01uDe8}2bGXg_PE@o#UoxXy1%Q5Ey5f_lOe@+B57-H#R>Sro`li2b@rjr0WZ6>n4<8uD6Y3goox|XzRKn{qEUh{!sQ1vdO`Yi4qV1aymzFoMIfcdfwSAWIH1Q10#@jM{6`oCzuaRU*8JTf;hM*dQ?JS-4E6;4#3eLlSPc=*I+wL`cG(X_h(jip@!Ci?yadKO5hH1e;k$f+F6NOtpw=^wql+T9D~&=qK7ToEnXkAZ(5U><C94U{lM<I4t8Lfb$V{RW!ksCpopKbh_40|vUfoi9*t8e{8?hSGQX!OiF=QZa+6?lb{fm@#g)_$Bc%Xi&H)5+0|#pYkPRKwV>~M!~2me1&g4mT-jO?mW3@W-ItaYv=x{Sd0WeA<LB!&&_X=(`GzX<%<tee$*VfAB2zXkz=#`gsg+ki&sHx>~O>>yi-H<loyYGt^5(=V$%GPK_0<3co6}*l?Es>k7jkdJvK$2iD<_};f}G;x%Mc989$yY&Ot_57HV^8id2dB#vlNxfR^Tu$>F(m_}V0c1r0XU?8>M0l^($3(CEyuBAZVO$Ovr^Ut#!jg`6=$<*2mSEDcQbHCMIC7)+I9zhJ<98>zfOwoc%7B7j<7Jo`x#ItG#x6cqU`(*~@8|3x(GwrMMTQQ3%Z6R^pW;;$H?zi~fAO*GsMf-%;xv)?Bk6!=$KgNjgj;YIv(zy)V#3!)6mq!IZ@S_ODCkils;ejBAHWRp21X}7~z6Kp(ixRP=O2tRX5o2&YsBOIJ5Q!44achbKvS89orrqS6AGHjyJqH%fw{?|?#%R)h;Womr32ZpyfQ!{62TUb;?r*<uz$0&##qN4l|xpm+je_P6&VD4aa_Zaz13J2?8JfnP(9L%CtOtXbrNKzvfijkv1W!Fxkq5q`{=`hknRE1_!OoC98)50l7QH+*?%+6KboPba(Y1B>Xgl=Z5xe0tC>UGYdXLEM;bo3?Er6rv}(WgS#DYi{YQgM&&7OHF#+6qfJL2G%7NE(C3Gen6t=%k3sLwQ5B>Fc!{T0B@89dpC3V$MQq1)C<0gCDo(kq@Ys`KtyCQ-CfSCTcXrBsV2lzJyOE7T+CXS5k&tvDZ#6{&TVIj?Ex0(5GAmVi$F1{CNbU0yhItWl+A<639XoAkZq|iluWA7Q4ZAY~ZJ>`;F{}y@j8~LhvN~BPjNB%}&SO4Uz&k-6uR%kGQt^r!t3!$_*5{&MAYk=l;negs=;Gx(U_1$W}~eHSxEkPbO9JO@_!Ob{4MU`OLA|qbAYU{=Mie{(ATQ^<A`G2Xp*lbt_*zlt;{;>2z?b(L-ix%_s~R(z3KMy`K72Ib1ncF8*35ETwp1#6I6^gb1B`18Z!`_n!Y6zWK01QC?9tYL(QfNht~X#W5WnLm3WsVoD4Cg%DFCwi3fajX&K%p-w8Zo501-Uh1u>5=?SmY44oOG`5~UBgkOtajMyVKK$t)NReu&KuQd4@s5~%<aWXd)A>(nJ3WA^?V3F2Ad#I7tPFIq{UfqH!QP2oQer1Pk>|mkLRaL<PX-m{qcE!Ly~K}?dS7>kVVNmA?smL;c6ndq)-ALk&~@;KE*2qU%E(mgAme2C;XMW)Om4(YGj&&P<08xhVzgxN=_}#@t8##59v51oss-Y2_&q!)M%t&pL7gzO4mU8Ak~xfUJLkknWKJ5JlK~D4g^)toE6UVBk-IQ9x!1&%q^0LXlEwX}Wh?|g@5<#LAsqKlzSvx2Fan{iKMrpVC*ib$N@I@F&mZ-qY0u3DxQ2zWp`Pn+Wgpb|K$5#)?yo!Vhsq>8iE}lTJx442PRV3C6azuW;^L8<rgzT0+V|y#(1L-H@=FRzTSaJbDz>jPJpmI6Sm33Uptr|Fd}n`k^gq>b>`6>XPO6??4R5Q)%JPai0c-*fj{JAI(-6ssWA=D-7qsFeK}&28gSGH;C_cs9J~RZapp~leLBXpE->5|bm#s=~NC2);2Ae<cO3oKkpr@1Nx|OB)YY}=#i_MMDYH>VNtn7V2KP1{C@`ePA2Uhjk+*$;`zRZ33l4d@?Vc<t#v_$6tF&(Jjs38L>XYv^zVuDnw3KcS&Mu6!DV+|njHF6m2L{}Mm8#_C$iV{M^o5-|@oS%8}M=KFXxRZre6#+HpFNE|->qD6e&4z`kU%BU#uu&=*sXO=0*S=m5+h1TW2lEMLH`pd!U*i)VBq#+UxI%h;!-(VK1<uFB3ufsH1ZW*nNA_YiX5qhluE{!&$Z*%EG<7i484*+*`-ws3tU6Xs+#(*YD$vw`&L|h73$tZn4e_)b+IwVvK%R}tMDU_d)Qp~L+JTDu_LQ1C$}SOcBGyXaRJ7{CY4VsQKI_RvfkGouGbP#Pd#<~ME@<7pSKY=xEBg#(1hidSb>+P_$mSTCWTxRG-sf##^yMc9H+>H}za!>jMmA($emv1^(_Mtq|JVqOsFF9s!4v6xl=nQ%jIYi+hDA<PCaeqyCmi%~_g-@{;6+Fm=eBaIILHvNsAmqY32a(DImX?UFE`K7WNf$)sb3DEHy#w+=ekWUUSie~-*MD_es)-1$Rb+N`dmb9I8NOCB~S#d7_)znnMeH(fiw=`uD2)_)({0B76;z#+F{6m?#}(rdKn>VF4mO(tP9XJ(Hr4w*@xq^{8+?xt81Fmoa6|*j^P##;NHok2ipJ-96!sT>H5fy11cXX44$sOAjPh>AT1nZE5ZQhEjVi54>bd1c(d{2Q&JJ#XZn@~j6!VeUqDUh0Yq%Atj|^H&%wCRy+iaT(npSS9(vz^nhT;*QVjfhr&ic)`S~*gk0K4_2RYT9JC+SAthHp}c`lD~OGgb+r6}4=9;4nHhsjA$FCV5wilK_drg2yfVksNj(zl{0GJWUWM#%Ny3;Es7Yh4NECJY@a?2_hHTY<^bwm@jN+$dvWz#)1qQ*EWwfr{e1%BV&UKjBSESah+4PAbZ~C@Gv<8Kz3csG{8RN{Dd^;4G#EnOYe{PXH8)s(wE!j;c4T4S?ww#{K#fr7I6P#&SbE--&7D<%Rp#7qp3P(5Jt3d007s93=5X>iy?e^4MrCfVAT7!kbjFE}w>Zz@4$X9#sb&C2+;WW465#|1VUQmG+KO=0I)8d=PFinUm;WBW({mWxO-2xy$L@+l7zn+wXuxB0%E9vNS`Ti8+jL+7Z}39%ON=Gi#Kl>VYV8pfqjdsh<i=gKiUDQ9iB4xZzf~OV`w99shZKI`g0Dizxq;NJ+OJd>IW%WFGc|Y5u9g4fFIw<F$DkhQ;Hy`a$se7FlwIlce4C?;R^EO|ewXT0PC7)zG*0w0MXK;8l*gCQF(hTl&sX>mgn=!XzM#n%$6?w~iRyk0O;z9It^}jYA@5=uIBl?R6XFs9X?y@{%d;H5Vs5lsh>w{OJ%I9!@yFoFhrAMEC3PQ8jK>i=apcTcO~gmx6E1TLN2`c6?R=Q&joSOt7w(4p>U*3=<Yr33`;33<cyR(tEJ#;t(&dn*P{;mg|2uz2|<HlcNS)#c|6-({cn@`tO$S>7>)Cs*Q@Lx8Gmw=TTUd^)cz5+pVKi8m4ZdERjguj4=D+l@jkp?id}?gRvd6mQSL(8K9Qod75V#VZKV`B+JY&NQm7A5!gkJ2uih~(jmy~x+g2J%Zp%F{k{^6cX(}Y@|RXda5ZBg12qh)tJ=`3=ZoGe0+W`h3SJY~#{5M+9ZS7NL{~BFftucJRKE<{W=%2gb&l&1W3>1c!iMblGGFkxv;;7BM44Q@$HPdhkbb1lbyZHt$kA6k+WH5b=5Cl<b&WQV^e3h62HDCF142|RLC1iBh?2uE@VBNIk3eb4o<sm7%VhVeGLdR*oH0ocs|FzFl@BMF)USn|5`>4@2Ga8o9Qj&Nbh+!`o5VS?4;UfAu<Znpmw-B*=~L<wDs^ocBFTa315WT@sUt{IH)24BacS&n!BYb8R35iCGR)Eey0(ZOF3^f{asx$t4s<<4Xs<(Vm|@a6GfdMqpDuhA*_4!&<km|hA#3P4;0iAWFP<O;0>uHS0bW^^3<ED*Jc-)W$0Gy0w3(W`bMb<qFMD-|{@(9n7;G0^T^lvElI-6xu9K4;V#wxGoVc*_LVd)<#8#^4R(kSAB-+I1YW2}p9T^xrI5=RVB6IdzQPs`|WQz`qT{1`{NRE<{LW8zTrACENs-<C@>}K`w$Y>rJ6&06p4V-Jzy4F~dAL_QckxcrMxWW~o1C^9KVwwpQ4ULlo?LKa!rrMmVuthpKSKok`T*6o$9zdW>NGwyw$g055Oh`l#awC$sX5*46s6;_1=QtIEimL4ZoHfxR&?h|$A#IH}uQ2nnY4ARk{wn9jWprf>p~zXF5YaRzGr~Ys0O=rbQu@W%7KDVfCWVANAuR-CAw57L^3k+ik+N_;EYUeMtz9rUQUrp5nq?6HK~Xp>avI9ET0jcbD2@Y)zyJdkkVHi!(XQegER)t;C=paf5h;RD6{?|hbR>{)cTo-6B``q(blIQ?(6CFjQBLk;ttR5ut)>qT?g1ttgaZ&BtaKI%0{x&)V}Q1ToLlL?x#@SJj=>x=F=?0vAvGx?BOo9|K!ju}C_$3Sy#7?t1Wg6;bTlVtX%z4mOHE|2nurvNC704DK!8*<9}QGpf^q_X(!~_lJ+5x|_3Bi^WEw+tr-6w;In81Oj|ZGypwT%}1Q_g=DTH|aL=YaQJeul@?5WvHd9|u@#5$S6-$dqYg!y56{qdPIO;pTw#h%Ks8!rzXmaUZvQJsn|9_&vgh`Y%(I&EFgR+H{(ofe^Kw-M!>O9+Ha>NcaMljuws`jXbAgwTa^-?}A*2k*$8jjG*D8ypyvQqauB*3Z?Qtj<=G6XQLqQl{8<Vxy{`{yyrn-POG?y({C@wg5AIkM2fSR;cRw@sl+b{<)Lz?<p9tmcp&oWyRL6@H6T2{~xopZZ#gEk#zQxELBQAUHRR-R%LGbGbf<DlmstW=wp;waou0tVVuLEnG9pGUCx1v=f4%i-XoKC9hfEVvZcKVpB0xqt5I?qB={8IphH*VQ=3LVQ%tG5jum>eR4!MP94=jzn{AO)l&sQJ<%XNs6-T`fIVl<U-J)#7izUYvFIZ$^tPT+~t@dkbRFGzRR*}=3bhJA;42%v4By_9*O0MHlYe^x2d^qYjj!Gb*f!s$+kT}>n)tZymlG@di)@WFcB;zs=9Ofz&4;mL%*82OpP+iYO(uImMDVyn=Kb?6hT-KOaVQ5I0$@Z7)D(bVGxWwF_Rma0R!Qh|{3>9tI{00UFyq<M4My>=5Izd+|dp2MqK6Eq2kDXN2w~7u`o8dom`(`qR$i0$je=4u{XJ;=rb7qQ_NXdEpC2p<wy4`1O-+ll0%vNOVy7E(B@tYH`{Ey@0^lgee+vSc)9Ti6SXZe=6@bY8(GS4QteP1NGK=!Ql8Mim=a<(gRxmPCc^^Ci$`Dbb*QzsBrOlQgvx<IVeqtG#xDdu!>Acojg0td(K<)x=HVBpZ~yPBmoDz7fhsChN4sab7=`LD&C>B6NTjKsx~`ZAxFo9TOZD^q;7$#%8V-5s@?EmZDTrp#GtCcAi)5uYtS@=DumebJZqIWsjo^VU^%Koe~9@$k^zerL*5x3Ap9U6q`?3l<KfyPnpSh>Ht-eS7K1pQyGe(8x3yK*q`)S)l+K_v2_57uIXn`$ZX7D#mnW6=|n(wt<i*afLj-VBzQg5dwlqMzu><u3n&iCgMLPVirx~F2%(~#Y>e3O}g-zYEh*s$a57q7(A5KXOr=c9+5Dy-I?n0_Qgdv+hnVV$rdj6@nTx&-tz9e<W#nrjBBNCFKVABWbE;s88&}fVQBD%kq0&gXa+2^!1aTL!!h7qBU`Pf`G`2OOd3W3LZMkFXVN66K>+~rbUAZl520i^i)YXI5DoQ^u=Ik3MI$+8uZ@mG2E_TWbe@BW7coW-l8oy86jT81CguZmK9D0Sdq`XneHE;NkyMaKptP0?2u)5=Y_{f9FqsHPA;M`Fx&TSwL`Z_7NI=n=laChBAfiD52P75;kO!J5p_Dr3L*n^#MGxjlJxmit3CaZ}7>u?;hKs=@#OpR`uc}owNQ5HdA|fIwbw`NqMVcrn5hc<fl)e`*wO|20Iw#36VlkpuHi%o9?N(EO<_2kBCG+vXduto5ZJ=&CjKoEiu@3{O{aHOwdK~9zAsr9WJ<zJ0=%@s<9v38w14WihjtQr6KyXKC4W&^qngso&h$AF1YP10Kq+N|fL!)8VJ%Vx|%C^jN$pt7;G>XEZut=c7!L#8Y=@UKYSSHx6CVno2(&d_<mmlfL$a$C*oz<Lx5aj^iNF3NU4rm(+c?%F?#-(z1CZ{xM<YY1#4e8mrnwzbn4JZRa5*^J_aT^;PAsQJH7SXkWC@pbZqNHnZs+QCu;K)r~whFDT2opOKS5jo1&kNec)Eo2p{rpv5?XE6gn)!?G{%rsJUFl-Frl;)WV@w%VG$Tj_bEa&m)l8J5s1%l}UfTdV<3Io$9Fj={5`jb_h(SK*19T!wlFE(5!~iWCRk1V!4K;=!Kww}11|ncU03q;1zOXKI@flXw8PE$nOT27?@<7=BZy`uBgqQ2-!3Qy@9N1JDe~7wVgc9h<gDx?Np);zgE}DIX<LSX2B<Yz6(fo#!h&7rxA>rS~Xkrizfr=)=3{E@Ige5?NVe(P?{s9+H>r1eK>mg4KH+MCiN0hp94q=l{u@+eCFB9TUsj3Sd%Y7cQ5OaWi;IM#;o>rQF7GFvQDzNm1Dvfi?OnQpFObS-HLJk!mqHFGD3WHA2=WUNx;`I>l9yW9_&=T2^_`I)hO@z6@OP9WgeZ)VR7{W%Ato!-)O2pp+$ZSjD%fYq^gHjc9iWMAYl4)BNfz7XJB6($%{cj>=Oy1buc5^Wd>TtXPZNXVhS-V#znbQg;j+G>142>NkuA??sk>n7>he2iQgt!S5@_L~ma>8GFe8+Uc=w&SOwasBvdO5-H+jd{fB&-BXstBA^X5av|@3PY<BpK}Al@&pk)iP)R@>s9GXlJ&<YIM?REm|f+*7q71%fzg%)@qF?P<7<J*|r=>tJ5~oujVb-f2_QA<`|It#x)vOcM1%<x9Fav&CvV_uOj_=-)gs;YGu`9GDBFTs~hIZ$EZbVj`|kg&IYAIQBY(81nY^s3`Oo^V*l!tj6JPjlIAssG}ursyv1`m-EpiGTF5RWOb>R0a}SOM++ZmSLT6v>Ze(c)1fd|J4c)+*6C&=|@5>ibe#u;D%D0RzpC~!Fh054iE6iMxEn~NvK8)8rrdu#gCs;&*zQ#ax#>6Y?;tNiUMS?{^av>q`oIgL&A@p8o>#t9BfvjGkWKCH?w!p31KnXv5aqYS=45`yv`ufr^F{^z}!_9^wF@vjZ05f%ML%-vuXkh?XD^zxRk{pd2kBZmuAwa{E6yqEPxwJ$Mrss2ItlMpLT<pK_hN!CNdwy3GiYcD2#jH6vrxM9O*R)(f&W<ugKoHnjxS^Z{zVGIBxXNbKCH`0WB-^YFnnY?>ekT4hl@aCm+KK)MkR<5+oMH)6N_j$Tyo6f3l%sFqof}dEPMM->A7Es><Y}wuV+~?hk;3};aEj!XXCC*pljjk2GGqV)Pq^c@ylZBTV}xn6FaZ|f&I-ba0TpZPeq=djU73JSf78ub*$N}pqh`J076@Q{;x-t+z~CU0)BD3$f@D+?XVraBrpYLJ-;~xQ?G}H6MbIdPNv&T8|NZ;T0%i@+L00Do$HMpFV|57-RTDj&KJ?9GSTH}}-m-&Ccc5S>QZ1ag@UplCVCIUvu)FuN6_-LTd@nzUIN;%u=7|~y)1r5kKGoHEVaY)6<LCpv3*}*bGzmuop8)B7D1{{9$n)A~1;cL=ZI!iaLVSLB$`TdrP?#8ehIRlX+N;96!KNjrEOoRvOIr>4J3U)~4?Xsm>3%&#l3KCEga04m7TRT8;p*F!C`4dRwjKKzA^wD|Cbuqn`KsD0pL<^lp<;2R$`j&9X}mO~7^k{uD$l2!^wHt-E3SBlOhB5oojY3n%S^<F@n#W(Pys{zrA~U1MAmpymJ!zx;8^?rNX%l@j5mE|btAFt8fY*w4>dVx5g(3rLs^abn+X%b6H!@M`Ek0Mmu3qQnQ41E&Sx>hM0_b!CnN{1hLI<t`hp36jQ-9uf+#u#R*545mj_u;e<&$P_d%4>6PQxOrT0Au()l-L;VW>dAQj&e4`-Uvj9f4jHK9Df`YfrD&VA!WWIR|#E-q2705PX&<X0UXHb%)zRfl(?=vBOYIux&xQU~CflS#rVDUfik@(D0|>>ySMytGo1amDW5n?wIt@Gvm4OS<C%blcsm+cr_H*vW0d?EwRx@_;)U#nA^<JjWg+Nsat8LJd6tB(Ydh#KY{n;$Xw>96Dy31VL@O9~)wC7ofD$ecZ@OMQd^q)&Sz}L9K0xdbvy*xOB@H($1Cl93(&_m?SZOQ1K{$ZZ_O+s@b%ExzfjMr028e3{i~V%jJqv%>`290JCrKpYrYVmJiWU31Sy5mU$(BZqX4o|KYYud!uofx!BSpt=6pen((LQdN$mw&vG&$T}Bcf4Hxd@xWPk<l8#2J%&8B>qDx@!R`>3gADdp<d?Ah*<}f5j)~O-Twbt0DWk*o)%nx3~o-q3QO?*c$K$G*oG?5ArcOxfeR{-|Y(jCb-*G+&QbnJ8vvPBR%gpuI|R>OcP(+(p>!}UnE#ZV+3uWc4@V1z3*6CqWIG95JqiQYU2RQ_?HO944z0+`^jaI9)?41m}fOEXy88fO)i<qet1Bsy_&pb%v4m5H<6Ba*>yNAY2C?~^kb9Hb4ow>OTZd)|TO@TM{0B<f;sI}V#U`WPxIAG~E0QSLGmpilDgiHuwz6aom9tw<&bZ!x|ijay383DV&nJ;^r?*(6GYLZbephDa^A=mbO8Bj6LObzKny$6=jZ6)_=+g*@9H5dvjD8)SNQ*)|4cN3^6D<7?L9X1UV4q*yVOlfp0uQ_l<%heyO*klb*6$=6TUS2#RHDx*u3kFQM1$H{ZFXpAt(Gflq9HjB!ekud)~mgOP@?pza-nJ5CH0Ngui$zMhOR5VZ_amoAmh?~ivABib*Ff|9i;gTN2=8=%mU$*(vhuBlv5j}q}bA^an<mg!l0|QEZNAV9A^20lBF`^*3-1}u_kbdr$5h6~kJk|mPow-FK*&|(R=Q&gk3Rw}YSu^UF=Kks>yMHN<Q48_NaR>677(Q|BvUBZz_)kM^M&&|kA~MK;A0cGGcokUq!0O-|2(v6-ZRK^TO(ZdP6JR+QlS68%tr)F&cJ%{-i6)wI$nt=A;Ai8HBOvVzk(=Jv;zH`!T;kvGio*iGD}%NHmss;x3ZYz%Zh`s18`%-XXjiRh?5^aenk#Ua40%n_sEKKrparW!uO&6Hxxhbm^BnAVHa(umXty-}l&=lvPNu6sr>Sk=G@}VeyCiENN;>%bDz!m%)6-l0g752@A(j&+n({PpjNDmG*0h)<F+;n)>CgPZ5uTeo{7olVhk|}nYK#9VK6lOOe?N;qcs}_}rj>!woyTLLD-p@fz#=dqb>xRz^|YEH#zL=50jusp$Mqw!aIk+C%)Qbz^;;QX#PTE{3FZ-kAfjjssC)8J)9ws_$J>XChXA5K_jece)z{ci=0FaCEX8b5VjjiyVu@R~)D%IF5h4HMBd?0o56>g#>E7_H{XpSr0O+5zf#LuNo(4eLRsk0Z_Jh0<sH;OBm`91_Kd{}K3)q}AX;7{S{(|5bVH^Dgum*Zj4cEpyg7uO3+mywmKzr+IGihdF7U;W{WE#zNSkeG!4_<V*T%9{6JC#YRRd6=SC64pzX*02)EU14K=r;)nt__4A##Vh!MLW;deO<uA9MBh9yqUIH9V4&;ZkNdEuXN@<dsNM*G&B<hZrPR7aRJcUKEkHYCp_yJcnJd?;~X6F0c^OXF8`X2@X#@gc$eGOBZgKQx_H<`<DZ`Vv+&jM9I8N4pZ}^wyxF-Sd`28)^X`TB@~gMH4ahPn-nkm4$|MFmtEzv9P-n@|8V!y~AHTI%H;=%=6uZFAJIpoXg^gpWCMC-6eAP%xocY!mPx<&XCz<{m<632ItZ#to3%EiUuBPY?$&fy9!tPcKfa*;*P6<kOt`EqEILeIW@=Qr(jE%xLKsrMq3J=?4na$TvXf~ZRRSOli)=T8c^-xGj2l*-E0(P@$USzH=bg<lSE_iwh*44!>q)jIRlPQaCuX*4}p5Ld%$%6!H=L7l4CoR{y>IckAyPzT-kWf2RQz|_slicX=+WF+XabKwb{JAe(c=C%POXJ9Ox`cmqz+;Cur#YFJ)$PJf6wT?<3{nE2C`v%7)7pc9awV$b9r{bMgfIl_XZp$ieBs$8Nl(mFJ0+#Td<HgL$V3Cxk*Ge+g*%m-tzSW${d2NNW~Y25R*2#%FY9qV(lCFj-R<}q1+Kw{ujp-#<RJV2cCNu?-c5LW^O-7f>B6{T7vZe0QtKBm6F$`=ra4(H2(i+fs27y}hYd%<@AsZm7WVC~SYd+`MR6z6G*eh^S|a5*V>tzyBTlbw6xO3ddCGBqw4wrkd;UN_kH8<)IHXF8tb5tCjWkC|py?SLVn<ol+~2BB%4l{6n}_IoDR8ZLC@KQ=b`mb_2SAKnIGz@zX0Z~Q$7d(2nSVu}pil}l_4OyxuglJVy%3%y@x6v%#`vw+@cfx{8+iFRY*di%^Q{wf5f$RlzXG<9V(V9P7Dj&>EWa6%rPGI5;rEQ+333Iu{;~S4CJ#@F(SD(|fYUhB#WJ_mXQ>heRA=L~7#h;nVToFph^YnNM<8jdgmH>^&Q|qBVgC<rzY?kMh^m<~;QB?5vfluOwRD_bncC{g`091S#(F7llT1SgA|?7S(r?ubrvE*<V#S3lB5T@Dshhu36?8MWjsa9pYdvEEs8)~w3=(X_>!0Zu`bv9SnHpbiMHJc<(GuH}LZZ%P3;p^{-DhBd+H<qvq^NXCvaedgAM9l3JGF|~ZQ(pKCIg(5<h;C(k9I0UpC7g8zD$P8T&m+;^AkO!E5dfdFa|N8)S9Wz;VyOOch`Ba{E3HR`Rt~eju7CQ%6({SOcz?CN~wU5<1;6+Nk1M>MUSw87mb}7%2?=pMO$P(9~^hNK9@`q$M?i`jtcS5&ZxqO6tJz5jrtA(Km6(^C_<PSL%4NXaH0Y*`U_bAZ(T{9iCGbOT@=<y&Wd$I!pZp)ly%Rd5^$yP*5|CQqwF%Sc`1O&0|iWz@`7~&Ti80ee{Z4?T@=<Sq|N~4nKPD<7&=~(h5W%d4te!^iv8%lx4BT8A-0CV8mkbRnfPpzg@LYJt<+Q6GhhJ6Hmw2=*{AUsbcvX$hy|(&0oF#?v!P};BtipL%6)j}Ktn8$_r7ggsG6TolOggFHdl2L0SO`QA|3O^9P?<>gk_ba?kXzhR>mV`Iq%+$=_To)J0SKT9~|<is-M?4E0$FQY>csq)X;^ZEoVlmg}5o32B>QS(LvcWuMI7OUlg{M0nN^?VZ(8-47m;>RTqtj!UBfb-e6FRC{t=B0$r3z|CObRa!_k=3!PoIsV}<#r*TwfvPjPuT=q+344CkS1@esOe7?9qz3MoUJFhDxL3?YMR7R6_JogD?Ut=3((939qR73a9sOSuvCw9vvAIM|A``pM4mF>-=l~Ws(xAE>m?AF8{JLZAp(RRZ1C1>7axaUnVs?a8_9`L@!2EZz{!*EjGOut>q2e3CN@P}X~jWpN!fB3ddy{B8>GhXo6&ol}cG|kbr*!_(SxzjbWO(3LQ)id0$nR)YIS&jwy1KH2RZ+ug-Uiy{}R`eXsLPxKs-*`}7i`UtBgRPxFE>+!zvp{o%7}>Z`h56?w;G!L(2t}XzMjbVc-2ISnRTeC|gO~|q?G@}>l%s8DCev(-WV~jM{_??oOZ){bY#lig8!zem+l(X1`7ICsEE(Vo)*GLGW*&T)M0CsD0#+tcmm3YbScHUCXxiC3JC%kKJ!nhrEY@5JfmI7>`4@@K$CqF(Ct*5j1{<4kAWze<x{!|iYIye<T)tvr`iRv)i+LQ8W>IDcizr5Q-)_Q1+$5{Q=1#4aVMEVez5za0ypNAIjAp-(d#^EcIdE}M_Rb^;do4M^LtWe6?x$e}^L*oLx)9=_=iPFSETWGn?vU&yh<&<(p*g&eRRI+*>70phX}%LSp-Z5D7vJN(#6u@R*T~6`A&+cR1jhO+*$VeK89?phPgNpaHdIv=>eqb0&R!W`K1d;&bIEg?BQ~(Zj+O9IT_S%O3{Dg4Fvi;HgzG-!f+9-bFZF%yJ6m9=+V;L#w8z5nB^Bhtd6)9&O#*}K#Mh>>n#9ZfNgNF$Fp?KhwymEIhe>{T?$S=I><vp))B?c*1RfCHH$jAof>dcppcVyO9<*8nS&Ti?O2L+|v7e%!9Or;-eCg`Z-jYcQs8+4uEgh?*%Us<B+F896^iSu-j`K{vy&kj3tiCA9rNAdc^Mz<%`&b?r1*+No_Ph86=7ZflK?R^Zx>YN5f=!*GG+*t{Td87~F&qVv>MGfW#D5=aImeo5tW~;}Q7Ix~X{qvAjGsC9JSj|{u)g9wjtY;Wyvp@NtAq<QtEvvINmU}Fqve2wsdI#IWi}fMPJgBGy+W043!7s)@CDzJVNAeenJb7RYw?M*pQ6cRTb0}jve04(sHF;y>bhqAuzOE9$zTta)~+vJ+vdznaQ)jb`WMay+E(Guq%KKNTBg4a4^eo4JT?f>R|t;G>N)FN%F3bG9t~t!e2r;W2)lID+v2o;5%x1=kP_GT0J1K|SLcpGt{Euk8Ac%Nb?jtb>v4I$oa$2C4q5Q126_|M<Pd>3q6J*TV*Rw<-@ZApLkgunMCH4(p59$Z0E?~VvoHVbz&N|6<iWMB<U$m9*?y7(LHdgX%GM_=<#(*GyIK9~n777?&WXG$&eowe!mBO$NePZ9e8ig+;-dd=_HpS>LC8EVsz3TNP8E`ZK(VIQWi*YVVo`D{1f`D`j5P)9$o<;C!o1Y;ag@53xRPB5!_`VhXQt?i$#{wJYfU;%QN2yFD@fCeBI5^J)So||*}W_h4Cdqlrlo1z0Y4AK2m^L^fzdK!RTD4y**WSiPxnV_fvG%@FVNbilhA$Sp<oBdKIn}H0_b`T42KsmvxeY4?Q5d!<MPwSVcF(xc?x2<)1bEnT@~3XGn$N`W+)IyL%4<klwi`!AHz!*xv^9lJeU8BW2|Nbw}2%L-}}BFbJ2M3A09$PnxdTRkCKX&1&c6mTp1m_+|!GmZ3W^T!vIjc|4^k}(GQEhhC|m_@vu(dg|8F(+S+*M4D}?`<Zuaa1pQ*A$EgSnIrC+Db~bAm<LS-^*tV{~(FCl;5)ccuFp|kY2^i!Qob7~IXs>;~{NfY9HON?Djfn-jzVNwm&&6A7EvbS#zKHx&TYWH7dx6+@ds@cCd{~^c<(;gabx4Y*sV}N6hSQ}GY{1pim6R7jGVJ^8O$IJxfU28U%g3`=eLF{=)GJJaByQ*qnvA;Rk79M;0yAm>iN|G>Am4@p;m9!&R`NqRyiscj7aW6}A={xjh&)&!TbOC>x@d_KwDWno;_L0c4G|xDBvz?#`K}#G*%6EE+Q|pq&Jv`xYCC^xU+Y+IIEsA&eb4hv*xXCEwFu=cyq2*UWD!Ne88{_<`UR#>KagSc%r7G8G3d|^OzqV0mr}Tl(5{@o)QpHLr;dkQybgNITY^i0O@f|fpc>{imItj^bzd1HnIpq5ve5VsX~@O+qGc&Es|<qaANw(tpkZol=FB1A0hmt76J8MGjb^x*nCf*MpXLRgck7shWVv2H?&$8gz5wJm-_>ESc-{H!nhf);k?*$(Tm#Z>ZbYTl`GbN?+=!@-vR^2rqfQL&VR?K|m(T{MHP-tNCOA5%hPf2o@>8oaNCCKNMOH|o($xk{6nUP3_yR@1S(zAXQGRuy?;=fS#qV~M*d8!&Gp90<Pq<6Nb9<n8m)PT3aSS42rbsqu-DdU*#^qP$Tp(0gX^SVfG%}3U&sV4-7cW`l)t{)ow1;$jH!o9O9+m!g^>;;F*WV<d?z-*fR3&!4;s$3C2}bLa82^JzsAg1L;|Rnfgh!!DmE&vW7eiTTZ$Ho^(|EX9{X5!v&v;S>QI!mFxOtja75kqMLvYiYj;}1ITBoS{en%R(mdR8;7-W$33334o-1bVse5_MlJwMXZ7i=Yzd-26)h7aN9R!{hm8(_O>Ne_nBePj!zdPIaw>PAEa-?}$&pRd>i*5-c^8I^grqC|(rJ$40oOzf=gYJden3;WX8sgY}zP?R95a9vg{xy>llyc`>+^;)`zOwwNpg&MZhMzo<AD{HHlMX#TlDMWbtHM0L0i>K*gA^m!+XT|Q))L`h3Uh#59&=4>zQZGo$?~&J)zS9uHg-bm+WGUjWkj~@LTA&xjqMu<twOkp%PfmU3iv<&g6plE0@069D%EcqRwD6~}!b)qUkEA(Z<WYw?_L2^obZk!T0u+*sT6srp)F}qEMq&UdfBr4Nyn&V;8U|NkL}XQgu|p<j)SaGmm!G(pSGM4lI<K#S1t=CvG8mTEx{mv5z@`V6G<!m%pcL9r_~*n(`t`d)H=7C4laR`YG#IyNS{q>|q0;6->5T$}Zl?28IX#xpRLDHc+&kzgr@EY&R~Z)7qEOhcFKy1t_?Uu-DP+6f9}?b0#~VxCdPFS5=w;-cJIZ6qF5!(b#`|Ut&^z|kazd_coeBQd(jeq4=+<vF$>rm6W*vEM)`BcbQJpmPvSdnrTHwJ{Oc`lJ+JOBGOK|((ys<}iwucze76@9|Qd<4XXV-y}GZ2!jb}Vu*atBQpaf#v=D5sfl@E=U!XP=_7`fTXQU!pyrZS>8dz4n_lkZGU*7hHATQ&6oo7}gvw<o3(FkUO%43tuIV$I-W3X-w7dNebkC(-r}Oi1a9d9Nid7G1={^l%?uUbx<JmQXUMu$74-I%zQ%=>58tcQ@^LuFs0!nXyIx_g?>e<nQ$mrGjg2+HDBSoU2P@<<vj~wAo11o1UHc_XO>l$BNICisM>M0xk`5q?$`(gvdy;|N#!!Z?*mMBch>yd<#(zQ?JS^dVgR8J)oj*_f%qcCm6o0;_Dnm6ksFp}ULDY-rFL*vURZ%|#dV8^g5j41U?M;!KE)jBHd`Am5w!5}Ao;Z1FIdr*Zjsr$-XZ+TDO4hYM>dB)YljPl;pNIFgzZYjv7~$VYZ_rT>eS0L`sU4)zZtUfyR6OCa6e|@vb`4xOW}o{9JAb%`iF1D#Nw{ZUcV&v%rZZDsqbY5$*rO{%?4#~AWKHQNUZ^&x@p)QKiUL8GhKh#qvt{>IB;%O)2oP^@pg^00=J6%7yfT8w1TG8gvJBAaR<>#Ph`PGEJgU3@u=>Lf_1I(ZZgFIY8bY*L1o2ypKV?l@Kwb83j{rCc;l;i5j8~JVcybU6F&TrQrpO#aYijr{AQNo!$A5V4ExJ@NRozQmI6qZm|Y$PIig(*XB_<@hm<+Hmb#haq*UPxDAw4gx~@J%g%ixMWs)bsSV=d~F9&0&+QH134pHUC7VrHFv83hqudfE}qguvcRfbM$zD2tQU=yn$4T9%1K+US=xl_&*14&l>I1m+aTH*5Pi6J=Lv}VwP6GX<(ljmZBJT5q9U>%AxW`+HkBKO^z|H&9}0%6b?T~R;8wkheNZr{>`)t8>l{2|5|dRkS@vqIl)32hO=%nf%F37|rBDmfZ8C4ofO96?2FT{U=DEm1*slU6p}qv}9x=VGOGwTBNbdUFS{3?oHDT5vP6_>%J}l=M5N>tru(y@fi|Ku^@g8nI(%;OBO+U~3t3LJ_z8^q@y;Qrdi3r%IxR9Bm^?v-!cmvJ%_!D|8pi3cyQ=h(FN7D?dUNG5r0vKpqui{v&mDdb&Cn@)M@69Zg}fCYf7m)T#XD3(X84JTESrV?4nGgbVq)SSG8$7Ti|&X=a<D_(j40PQu<Z9^<}`>i)#J1Q3=+mXYlL=yvl}Y^Oc*vgRHjB52h)MO&6%rM7J=;VVYfPzlS`VAE|>u0whl5|`A-{_79%5U-M*y6SjoTGTBBI`hRRdBEqPbY)bI;|C9cEc+|&l~2bfikx|8*2M>-(7Uc|;%=$HY31RhOOKn=QzAc74BM5qe>~Ix#43#G_S{me@@c}ux-jl1?8QW+PJI!{6ntKWN0L5$zd0Ul5qb=>271<Ep01e~KV2GBJKI+wX1sJ66{^RvytV1GTPVm>O|dAMqLLb&ZYhAEE;}AjxY*iU0HWrIgr7wkr+g~Qyv`x3%2xSyW0yB|R~04E9{oUTs%(VUyVK-Zo?>J&_uK>qeAfLC^jOt0H@X{CA|X+MR^@otj8Np`I9JIoSCG6Z2}~&h{WY$J;Nl3G_2HO@UtqDC&Y&0)K(HN#@<gt9f}V)6@*80_kV)6IpVOPLEh%*fD)wPdXcfUVr8krZJqaJvmS@UC*L5#98RN*Ig&To>rj42}q=@E1KyjU=g_Zo7(!tcnmMtg9W;ESqL?sj_tx)nj6@~>LmJTeM!E{4O{Go<}GJw{|_X23UD=%#gsb$)|obBo5*uREdyKp_eOxR!SKgJ`!)P2`4IiW;hzgan$kB5kFI#WTS`DZ1fAj%7Dql~2cJQ0_Mk)m|!K6rSmt1Mna1I|T#J1Q1=AW(M$f?!i%(u=o1FbG^-UNtiz34yM<=DJ`U7~EybIa0`gj9*3{qmbOvu#;%hq6f^9Qt*%pRxPtoC!}-1eoW<i-!tnO3kuUjkXoU_EqDfde?aL714&$2luVuJa#SW9T>TibJ0zT4g_svgF2nu?z5Q(+1f3IyPv=4MjyfDw!0#Tz(I_LGLL`ta!0==~cMo1TaY^4<gl^tW>UZ}ct?SR6dfW-6cUG@RR92t#f*?kgo}>mj?ZNXx;}+q*umLGSzH%8}9Jx!SL$lDP^lyV(uCL)&T~&Wcxfl75=k{m-;AL^!lAAvkqkh)&IR-d3PF(^@k53Be;JrooILHjA7Yyz>k0?(p+mfnnWcg!a6Z2A*ux9GjFPgj;{=IN<kTY<>qEKT|fgxUEr0ZMk4x~*4^%6XZQQ{<5XGYgxj;UPcyDOxx_eHb72a2^`WDwOsPo^k@XKRjB0k`ZLThTLI3hgvg+r<H}>0AEU%lJrC_@ZZUJNiEwP8=`;h}PQnBy~a$lYJig;uGH{P$VaK@K4H9$7uZZ`WQ4eQn?cA`NmVA(d>;Q5k|10{t(?z;Xn0Irj;${gufS;UZ@jeedg1q32m3YGL}ur?$Z|^$J?W82y=LB)F<q11Rr8XnD2errvacM`#d=WvY`(Y<9e~<&~G4w#_wRU{-_tcYS}@EbXqKtTFvc6E0Y_Ijt?7sz~v=mdX!ZFT}+Qk{54G?u|;a6-bmO?WbIZk1jnenM?}%9Ejmvh<gWBEfE*BTfx#LbwEgM;k)Y`5Og8`>yPl@ogRQ3$91`S{L0Z<{)GAUfrM9=>Cf|>c+`L=s@$~YRczuanzi6U+39Pz@HN&tSRLhK@`>Xd#l*;kM)}BMd5Znv7$-+K(A7h^g_*a2RMd-QQ_~{~nwh~7%d%e#gWLQBgw`@7DZ(=IP3`1z(%5r;BP^xfMVnyeW&UFH){hO;sf~hh)Ye<_M^wO>HTqI>2LJ`Rl&tjI!ngG$$0e+}h2)Qn2<K$~aC9Y;uR&FZUDTHmo5ywVAQH(hBilUR&$f<B>JyRWn2L^CALH&oq(QdHfiJ+eehYCh_KhN=*Q2da4f!PE<G^GppbhN}YO^}~h>Z++@*Yfme2sb+b<IU%g=@`gF2!sMF-0Vd?X+2;vln6qTMlxXR$j6~neGE??AUbVKlZaQ>g*&)EDq17cU7z=6xy3<7Dn{DLL4{%jKq$j1^#^_Lz+p>-A18pYur@IXdTydh7DSc84X)x#I42lcFe6&b9ly9a37PAvs5VGE8M-&=d@@o>mV{#$p7MgdXWo(BjF-w*P64oL@^UC{7N>X1`jR52PfA!Os1xFbj0w8KEOTFg0G!{>0`xTc$NS%S=!&8=BxCPCfG-yV01i&v9Duiir1zbg0Ok=)sMTUkYy0MNZ6vliUfRHPW#APMTh(m=xLaLNP029Unb1NBP>pcv{5Y*XbigV3Nkzht5DMJ!mT5S-$iA0nB&I|>Wv#8yQa*<gZIQR`i~_ldUV^bW?|-c{`lF&?A>erCPAf*9Q{h<RD~d$oYa{yK50(WIl~NfTCs9ji?jZ!$@!QNlsO0EKj6@D!j)}+BHI400BG0J$YnTX!;XAHq!XOFNQrOT&bO<b|e?mkNHC>O|ua0^v!?1x0Z4PZ#Y!jzZS`wRPC7D|k95G0ZDb|>nTv#XTq1$gt9LIi5tgFhvP^xfwVbwZ`5h-Fy1!0&qg7Srrj;YRIH07&RuBpTVotmFsL&wN{C%25FF7mF@#38+k!k^L>8w@zSo$0m358l}5-C4+YWTQq3$=w{PykePp%A5d#;}z1zL034L(t)%YVzRBI<K)>#a>5ODq54TzFie!LC#zcWHA>*9u0)y>bT$Vos1OV7+ICjSA=r4k?|=<Svtwj4a@2a?9;bs(=|S|>KZOXPqao`v^^mZ3Xh-1)T6(Jljb@D_0M;5UxW`<!M)$(2OVg`&gKywrF0{bx6Rjnwf^6F-7I8p}B4Q(R7L>~*j!$F3C~(xBrT6BbOt8>&s=N)0<nOCd^t>I|rhx_lVGww}(DHd&b%d~tDI4!}7lo^7qV!e6v+ldHrY{Mp84S~eX8ICE!(Y@_w(WLN(|+z1>?6B9wS-=Dq|`;8=_WvXw*TyzAU)u`WSf}9D`7})D_4=`;JHarSQDxqBb(~EQf)V6D}vmZvgQ;_KDZYw8i*sf6n6b-U1jf{Q>;G?F%&eG><>Q=tT=SYv$X9x_0fe}3>)l}@_Ztr<OV`4yMDmWk?UJ676OaTgR=H2E2h2ICl`WR@g$d-*E@FNe-kuHH4D>-eve9!=kReA*kv7>NzB1Lp(R31xW}G#!BYPAAlgROkYwEwQua%xm3%=CAMvr2wOQ+3Cpio#cqj!$?AHjALl7xf;PKGu{Lg~3x8xOT_csL$jD{dzU{ER?CItreR5?w0cYu^)13s+ApT~E>4`XiFQ5S)*K8PY(H_m6gIsIRrnsH+qo|&=0S_Wpm2~9KVg6i<A9rc2|cY1-LGYuT}X<`I{2X<ArUg@OhQiaWwHl~XF5l@F;&|nT{#F34Ge15vXyD|5AxdZ>EE1`#+P!KI_|1?Fw1X`w`MlKUEBc$;;lNDB<QcXscd1VM^tvi7$h=sa5$9&rhT`XQ>6e<Po!GW+|-_^YsmSzu~&zM-(_ksUQsp7l;iw;RIHzH8Z-{UuvPnYrq5<MhKLq0Mh1hwfo2no2!U-Yt2H@@s(+K|`3MCE}>PSWkICnH*!wF{Ilil9O8ekicQ9YQfY1(9hHDqZ0xNV!GyYHkNQLw@{*mD!dXkyrh<jJ(zHUu0lh?eZ})-?I1zU8eMv`$kMli7wNjihZ4>+X<yTxjvOUL`_O0E68>npwS>Dlj-BCICKi#Zgl2QXhC=paa_5!sreug*g#CsUJ~#;T9M(TGkn3d<P2V7;9S9U$q4!uYy<MKNx!M9+}8DgCK?sz;_0%Ar`=Fs_m(q5jAp1dL_~g>(pBAK-bfX<#!Na9$^BOP=GlPWc;&7VP~n_M{S@%#*+c5O-I|MOmA_Y2rbNx!426R_<t{5(jUieR=>r^MiFHM0=bri_*{x1KZ)mv?jk-Ci&GDcaHXOCv^G1IR6}#^&W`tS4=u;&+*_3XL3B6WLBu&&mjtIP_?)*}!VT}pD6-x9tY-W1S$Oh0-i<A~%ErZkZh^7FWmnU@iR57>=<pMb&<fMRd#BN-8YTeQEJ<ZpOrbs6*j;_nX39f7UCDdns1&J!1lZ?;O?n`BjfJzF%8h_cHut8j6YcAu)n%7BDoaG-FH4GlHV*5B@?ivD}B(6M5A#x`1IE{bSUR_txyu7X;M6`e9EH~Dsw1b)>f&~gn0zyO1l3#5KbFOnUFPJ)-8)f}&l97Jt5o`!HdId}I-z+Gx;$HO02}5B4h*p9Gz<R<nV=onl^b-a4WO~4aeZa~!O}<4P=*GVosTQuUv*R+KeR$XFO|NW7Z(1Tr=7Sb=rWDF$kTP8qa5Y_JD*eBlnL!)V^v0G@$!3mdf=5`_H67R++Z;ipD=ZKCc)ZeaontV3`UA{Ws%awMnHAmBjqyaAxrHmkYM}0(<lSB@S^?68=FS&SP^n+x_5K1Zvm}}{{ip?CcZ-LZwlFK}A{p#T1WiULg2#OQIn%QzbN7Ei1g%`uN0&(2Ne%*L)a9R#XM<K6nUuMp#{nKyL!Ud&#WxLhcxGI5+|Lcy)0WeU&Z<RbAR;0MG&6|lCOCg&ng2J~!{#AghsD>rNXX2jK%qYGajVK32jj&gA|(wvUz03E6Z$(H4!^|;wQFW}+GbJbKu}Jdu3KM3u0MG>d{kxwv0t~a9l#f*9~wtg^N8L_EAJKIn4yq~6b3QBj>f@%U2q8iYH2DQ&9h(xm->B+o<?#Y)2d#d1rdCUKCn@{;Z8cC)d^gP!5-&cAl|;H5wiV_sFXl%0r9`n+iYD2Ko196nqii_uZVKEUHfL<RDSObfSN{w{&|mAfEpbB*3chu=u|=xEc~b}469_J6Apa!D@Sb&=HBwp(Gi=b?;&~8sZUaFYL-#JxJqH6l@VK+)GU+$%~Kx>KXKrPosXIqs6j}3LrxQ(j)%#Cm>?z83v-MBZOGG=@~J#wrJYzPZl;JGXg#lA(Ng+esM0tGE6U%oDmq?u^nJPIms9)Yjay<TcGIh*YN}N=By9Jj#NMrbXCIZwG}?kCM+do(cQ?v7@`rjXODIlY$+gnKAMIlP*^IEDNcO^^)l^3E*3V8M7ajz2n-pm)w?Fd<qGHXcv?Qd3jqiI%v>Pnyu=sC9^FKvZbxeC=@Bw;_c#YL}R2MIudn|o85m~Foj>tV8;Y^%c<v&*yS}gM}+Q)^eCxS@$H;Zn#iXUZl3_+hr<@LHRiS%(qC;rMB7zuLZ(C@`-Kp%rpunI!Vjwj=&1y)Vcpup*`@(I4XfX9x*`#{D6(NSSH7g`xwVc8Ax4Ln7>D*=Z_fhMVX?#z?WMHSv@-uss+csXpQp?AnaCA%16B#MK~p2O0f_up?>oBHysKz-JL5*L6=d#8*hudKuh)f6T}87SV{h@wO@RIb?4CS_Dz6P+g7*m1r2vcerK9n!C`-M!DzBp}zcJQG@M;T-xQr#8dkQ$mGe{u3!HHbB6L$tJSaW)Srv#lgY`apeSZDu=U=lbj`8v#jCGy?sfC4o1=n9$6t`Hi9Z;G16l~YBMZvk_&-%PBou(Kv3I%Pu{K^e{Tf8!Ys^zYr%{>5IY=t%%W69Po|3?;8quV4<RF<Oc=o|AQ7L(IFGa)Xp5rw!SL0V8<SU1-%3<*i>CC9c)cl<uZ(JP5mYt7+FBC3n(cG(qk{%%=QDcRq4V9Wd29e)Wiur6W@NAoMg18{zO%uMM`<eBSiY`9O}0=oh$f+^WvFyk(9T1|LEI)tvc`&mC_5>ELsyle0mB6Dd&t`gg8lir*U&7mT1}fme3f;NnhBI+BBe4!iL50GtH6XPoM6ZVS&`%gxCI6B^i1>t=%w_QVrA^>vJ?~zi1hEb3A)TS_FFca$Ut#W*Xt1%qkIBM<S92wo+95k3!N;5!QKgCY_%6=0ZUFVTE_tC6DVv6-L{wWTZ^gDCXr--0=mZmB9n)SMH{pHEfcoNbhXSY<Zw9!Tv2PtL#$j7hDjYjSL~6WU>4REkT(7OA%&S(w@v;JM*O+$auZB_HRQCn6gN+MrNNf~6*T`6@HE#XxQksb2ftqbC{L%(OfUf}M18T664#3)xM?ZQ_0m6-ql(Sf{i@S~BV0Xf(ypRUAp-UqQIyM}hky#kH&{6ZAxkeMQjy(h4w6h-qdE^maV~^(3p)srIMI1qTw*+33&fND4^Lqk%vr&PJcNDazyEu+!uK|2l@$@umSn3*yQ6b4C!TdXq9xp+-ynSvy^)h<Pf;NxFDdzNrz8LiutZk;^}Hvh&Mv7xe0qpVIIrjoJ?}IH4$@qa%$u`VR=oP5gH|5$iEy5w7*rdJntxB*mEi&wu}ht6L9+~wzndfY<_A7H3jqy#>*$1TQztS@GPqkWE45+pHM1oS2F+`Pu&=*&z^ehMkWj~$(Co~`OrDVYVA&&H6yPxtF+R8hD?2q=7O~6A!34CGWGF|d;U`JRl3sS#g!OOMzEbIEEVi}-YjB{KGPw%KsSe90mIF%v0~9NrB<5aYaW3jYmAL`$fwoUm5F*2+XZi0L?AZN@1E7F{etY7&hC1&JNS1#C@4C$DQxe7U(d(KXICAI#mhGn82^h$x@&o$Q@8KzXK+UrU5Ln;Jexu|B-k|kfKW7gHmC96w1U4FJ%q+T%))SF?hdTvT)YVy@XTAr0h~`fj=6{jc6~(Wcj*J;gIQePXVqcV9V6Tb6gK|KSh;qEdxqzK7j-?(Hfc|=Y<*M@6L%p~ODQDZ71nRV4%Baafe_=k}yvXpy%N-r&j1RaZ=kmXIs0b~PJYtf1XKWE8<<GrF1VTbR8Bm8`tiuC*@Zl5kTDaM`9fNjXgf21wXBjFmxkSI><_OJ7vTD*Px!7qsyMi5A(_egNgpqxGsfH1_^qhK<Hv#<kYK33cU<qP8z0fKM40l9#-6Z8BaJk+v!?Dk25(X2KhFO9@8bjf@W-8?vOdm4F3PiLdNoU<g++FX>oIK5NOc{%)w0(+Ya}2yhtWx9+w4Yxpx&(Nr3s${21icttAuie~S%KJw@04Iw13^zh=DyEP`aljWQ1bI0X$Saa`llD9QVJYO1ug%mm%jdD4Xe2KS}QGm9x#8cT3!=I_4_d<knn(<>{?|6-3XjhMc_0T9G~(EOL2_;?RD~AF6);A7<E0RgMHwcf&0Uh+<2U;db3gE_{$;DaS?HqSJ4M0a~yBRGTzO|mi4s|BiY@A!gkGDnIy><FJk^828Wsfq%*D$(eWe4#(%e`0`}mTdx4h?Wy>DV^FZWb0MBl;A&+{I)rr3XmY^M{B!$grMcuIXkOU*F93S2?ncfC5&XaNINw|qns4)qVt}L4^WHk*tqzWtwmL)3r!vZYbeGAp_$t13>!1v%6<qSz>gF`4%rUWFwZnkV2+Yl7oK5LmUNJJ<CYNC7{HXx0t4FC+oA^?C8ixsA=e!H!>Myp!<k9_g)r#EsBPmcjN`h|(m%HA3Iy=hbR;U~ZVAS@Wq0nP!!0h$erMdkuQ(CLgSm9S{7CT7nGi8&EvO9?pZtfC|^tDY`rr7<ERVuA}qIjveLfl8oS5>o6Ytwl%T3x?<>U4QL$u~0~uc4YBj*11@?a%nUg3JDw^4$s9Lr-GLu!-Y%`<_peTut+2p-s`2lupxs6vk(r`cH?E~WgsT(FJNqvG`U3OX&$Oo*;Ym?zDiT+Iaw)v(#q->Ut5dHP^S8mY;*!1Wv$i*Z!B27+mxY;>WD}>3N4GRjc&irCKXDDNs=<sXqm^q#$=Xxx5~5E$T*SaWnSjui%;#>F=qYcDwZjl+=*UtBqzZrsc?BTc0aCI$p$gk5Hgw#1>SHie=S5aOe3tGQ<e3mlv6qo#v`>M;tjOYdKJ?ERiw8NRYkrk8gCtrW6yQTqK(y~G2{{V5j#Xh8L18_t#?t9QkMorzAC;*VTHA2+iq)ygD4QAH1uwR273x-R?PaG3(l-JLkf-pb9^`~81@_(cWInYbSg0o!sycK`Y2hU8A=yTbIScCYOTRgiz-A?cU0(*uGYb@<9R5VOoq9v>YM#MK1%yl=Q*t@tEx&3nNMdcuB_@!_#%}opU3AbpI7fl8-v6c7*{v}lJ=HU$h*sqLRxust=7uL8Vn2!9}Jp{*I+k+wE}Om9f~`YTa$hTwt6checSF-RjKA+Gq*;$|6DZ9Dc86iW1L4|@88QPR^bZdJ<8@m{5I2440e4IIJrK9g|DAr%~m)SNI~gATY;Rn`Awzw(%tVn??%lGk)#oGBnT(aPnG5cje6p_GBP+9*b>WyuZI`6#Uf!)&`Drv3%tH94Eg(Fc#XO*7w+cpLkgsPPq4vgg8%U_*oK0aw~;n%Btdw@kOdPKmILhikHv^b@9~*u0xs#}-!*;Cwz|%)^SQ(#D)Hg<k9{_n2m#aG{>QuiE0he=r>vfXO<gu8LdmJip6(9%b*<iuZ&XzqpA8&g)zvAS{?uz#ftW^)YZ8#LjiZ_LX`~O%dkSDk5}cs47M&H#I!ARzT0tqBy=#oLS~X6u@gHV))R4Axr_Ai(d9_mO(P+Ru#u+7y5CNoR2&6M{CJu)~r%IF%LW@QUVFR(w0v%(7OSoGPA}yDdtP;XrQOla33@Za0kl7C)wN@G-6Bf>hIN=u-3ovYul}1<uc;ebv@MSN`b$N*AU^yE&G%g6ChjD@M5I`6gV56hq!03p;un6xhMDC2KZ5eEWwq=s|PPs<14MJ-odIy$TuF|cFE^Cc$d7CY}t3N7TttQ?6Q1^d?CX_MqgcG_YE3Kq=l-|&#$A1y~4-vGwB_djNcNOETJtcSJ|Bp}}_sO{CiHJlFEV;F5<Ru?UsreXO>5+EQ12k*$nZ8xY$9>w$-bsBNlvIc_?$vYZZ$fQbkHYZT5^B1pSkh07tb>tZ46u^YG!3W2P9LLMPtSvK@no>r&wnawfQ)6Mk2ifd8W+tp=d|ez8<kh?B3N<($M^J+AT&pFY(5fiHk%E67a9e`0On${e$vtSFa`@=c4>Bd<S`0WRCuA#v=Q={_R>t5%R=7X&a;M&<sUS6QdW<eku}%0g77_;B)a#k53T-)j<rd%KiP|a-5Z-|aL+Yu9<IMBU&dzeYGSP5V4e>%>rnIgb6LHP?`Rlut-%T%i}&ia<kR`7BaNo4&wH{I{WY)m>o1UC!FDy__qZ4YW$HloW{WAyZl0A#5<dRpgP&Rkfxra)t>3L|71e0}WPkf&QU=Z&ptvG99qVG3fVD^<C_hEuFnchZRDz&!p#QooGlhxoFl6VN)Os=u?Ag%F>h1JFt5%5zyFPcImXWQpfh;pR%#6*loeOJR7>0GCULiucY>xz`5t2a1$^|CiMMj5WvLBSaZ$*Vmt!1qFO3W?=hW;jOny+s4imkY_qIk(I{7D6)sIVOec7K~NiIh&tXE_XW$@}qbuJc7OlfKHtzsx9pXMl>eIlCnmWG#{KQ<dL#ti%5SClL(2NfnWOi}oL;&p*w0;l#qS30F92>NMn!M}wcIpX^ptI2T#RIKuytIMBqR;-Rnwf-)<YankBh9>!Vbh?MGU;^TAOp*-^RfZpBiy}!{HS&>Luj#!;5wX9}5pH?fB50LQ{NbScoEJ>qAwwyI0V8wDnCD~;$dN9DlhYtJ!0)PQb11!t!#4zlxYppGl>^&oIxqgCx`y|3a0cMFx+<#&Xv!aRzC$pPJ6(JALHSsT5CZ6BpBN~>~cP7etJn$b_fd0b)#ie5k9T$uQ8L+f$0rBQ@{l~KT-?We@wACWQ#=@J6F%ksjH<Z_~=0Q+?*BfJ$!PijfkJ-pV>5};-EH-r>SD$+r=cS8YH_1|X7h;l5rz2f@vpA4f{H?B3TGM0nb}5^}C_lcK$*5#F*}0N{2mt_-FaR7NC=!X}0f9V@vm}#u^g#(y3Qq)yV+C<ojHMySSb~fJ1O!F^Mg|%n02ngd7)Pe-Ehw5VMD=3JAKcZ+5Y{aoa(0!!(67x=^I-u&b5dCm2Xa8f<y3TKSyfD+o7c>D^S0A9hl&Eqhe*nzx(iqNB~iWh@I#-?tGPe&wMHve-j3LoefW|{hC1|=S61{@50{McmS!@O>Q6kzhhjMQXc{yCm&zCyL<Jk@-cA*!5xIf_ITJ6lCN=%xoM!#-PAkah8;VoUwG-*oxm_;jP`h{N$-Ije4DQU8uBg|X@F`5b*we)K+3gC)_81oNXMBLI%|5+s!)#|~tZR#=fA+T0os(P2oKE~~h3ShW{KtE${MQ>WEoD_f)*C?8E2H=j4;PV?Xa}%N!R<n|5RDsRs>mozthQ>4sOB9k{ss=mdf3;>QosALn!rmX?Y6X?1?h`rux}ve#PgjLk3186Ah#+52B7+cR_D-_+)#kSCQ4ht!4#f{Rze=4OGOs`tL=s{{qG)if=AtF)ADVLGXV<e6pAdo$ZWkr_D|N4J!p{%NUc4eq!XUyqU`><HR?|WYji4@6xYPf2;yv2xZt5-MSjcnXTqRIa5J5G+ro#Cq8x5|7A52uYP49BHvsXJL0hh8Y7DWEew15LCIs;>t4s`>pv^|1XV5b?6cQ1BsT~hSu9xhrO2l`8MuXd=kb?2Oq}#=)X22vdbnr}vGt;b3VOhisRg#tcE%yc&$p;rjv{X-R=f@kQSS!nC{vU)nh`wlY$z;Ij^h`=piAV!nAru?HeoyW=Hp;mWHJKtIt3IanWLv`!b~!8kZ!lxM570|cYE%bKP`c{=OtWi^lFkLcxV`$M?@urh=1voQ$EBb?v;hOJ(RTDnEE)lH@-pcGw+0<fs(w-=3UbBI^QvuM)NneoxvwAU8EX(2bnO(f$hJL#Mv&fXkV&1CN>o<3=#aCDe2Xq+{#=S?oi9rbBtzWwv85<<Mvlb2<e@I+ho7bobF1^Mh56R)#<S0Yf0G9p9TAM%ULz<`7BMGe{3H4AMoP!Vz&ph+28$OOObRvMGpu@uW1H9_&O?mGdE|;?q9#DUNXIrST(9*DwK8`nq!@e=To(Bu_W&l~xP%T!jxLSVg-YpRM0k`9WeXw1*OD41I%TrbR}eW89A{Y=Q(jA9p)YNS?xk?<l@k`X;GzS^rgTn5ZiW=j0skmYfetE&6PPdCk~F7vSv?{~MVYsMC<!W@$-IXR>pL9`fS$(ZjBhL(004b6pO%=_vG5QT7amCAnldXTtM1VBi*P8Ct7P(G!VS#^6wnEx@eT~q@KD_%-C{w;=bD>E#pKcruQ{Choxf09LJIjk#H-G-(XIe-$mK9lk@+$lza_X-11k6kDaA@{lvj-k4B_TO;-W|dRgN%Ds;LXEt|sguve;#)U~W6ZkYMm9d=h|r0p3x~=%J>~TR#4d5m4ykd0G(+SLh4l2Zzv)c4$-zISn&x2gPC{KMJ!3kX(5zwySib+0<r;teL~{2#gB}6SflJiCD1XMfRdYM6H5tp6ZWKAnJn-hn8Z#9fqdwQkw8c+>Q9+@uZ~xA0-U|Y^jkDkbz+voSH`nn1*5DL*^+Vgt_B>26NJYs{DOgc1W4`kEUF@Q)>!FLvl;V-S5J|l5w~R&z8{B^6>e1CDTt-^#^SF!2j^4dP53*cyvSw*CV2hm~YY{BA(2zH%>W^udXOr&v|YQ1$>Lq$zAawzk8%_YGe0F%`)e(@YzWCOz*nll(o`{ntngnlt7Qa8q}NMX!}Il^TQ$Gk^>mRwuYBaw1CuYD8+~)Ttd}1`;1ZDsgLM(i~>5z1>t}8_|l#h)ZyL?3+jsY$qyysmrDalzZl6c)Zhogu_2;#2A;`}+!=@NVebuMetHgN{t;ChU$iey!Y00PIOGnk34XK+{=6+y3i0AYZUj4lE|!sgN(Jh2>Pl#NA4+jnTT^+?-zzIop2%44V^=>vvSk*G$Q0y6r^;ao`lnM?F#Zy}Wiw~HWR0P=EWvse;B^<RNlh~MOfLJKBtB=KNpUfY-tHy}>^}Zx(eu@C7j{>9x3gdRk?y`DuR&0JXT`%B?Mg3JnNvTLoy%E>31U5Q0Qib-)G3^zO#}hmuWF<BBCaiw+ZOUR@BB6Z(ki1g0bu7z_49xf#o6x}`G(!!Wx$p7{DQ@We$zJRn~vC#BOQmsk@fI_b)Twk*5TF7P{UdtrPKRY_B%T2)sAeeRbCWAwla(%m;fV6MTd0H)>x2MnjuP6Mnpi<7##9W`<otuyMx33YFOkP18(_s<PNeuY=Vf<SeHnQ^mu3Kh>`nt`8cH7%pccW=ClH(D9J-1<F1%KYwMih9kp^fA>JY0e%Vh+aiL1rL$?@4Ma(86hhQGZo>p7TQ8wTbS0dQ45zK<S0~P1s#z9OZ^zkYyT)P%jQYF^ZbpQULT5(=A)Ikn{+Uq6I+}@rI@G!P_9O_(;!xaOpmd`<AwJczp>Byx09}tR~0Qar?&P@X6v0REpQ{6GWv>BT4J--k`gQO+e!XgQMH-nH_E#Zi^se+3?0TP!vP}w$c+?}q>$nAhH2~0VzwZ>hdX&>wtJ-WguvY<=WDb_`iSh3@|mMB~WDzWdn%M~TO%Lh;VBW-ZR90$EJarLP%++g=w5H2sM4<OWKUi)e1e-X{VT9MA1a-4|rEExIYRh73Hztw1eQs>AH7@LY_lva_%=DZhZAkH5WAcR?Py7M0lc(ivr{Cv|I<3<=MAWL2}kFnmj?{b7}J6KTtqzPp_3x;NAPDX@O9B?!M-eY`R6i^{j{d*?!+K#WRy?1-qX>7<%pSav`F3_3hq?A}1)zVq6;eO39L9a25BSOpU0|frO^nhB$D^y$YY(41GZvSO5idk|Z70EKIpLUYW42^iqULdh4gtOP#$YK2P#5IH%-FKXu`17+dhu50g%2$`laawtR5!-IyZL5EaBu}t&F5G({aF`d0Qvz3t=*#31Ddp-lM6D;-t*OS-wrguUH0CKZwzQec&&kwDKySNbip>YmI(0|SExXSQ3EFFH%E$^fE-DS8PJ>%5_>j=JyBI~NLaS<!2@_Hy>lyhBm5bs;<>s6c#z};$^f;jLc2M)5Pt|USiuGmqGnY)}oXfR{U{f76ty{WufMbSfw3M$Ni$sO&rN|l^C5GH-egXG1`WniEaZ6bNTGo@0vV1r}qVUR9?Ws8VRkr`5?4OFyU``k+)V2z0V`^J&N)}}#Rxo$!R#LT{wY)^}e?Y6Z4s}8pTf&RUlR*K9)9cDOa`w$uu(QSB93`;>e`Ga;#S^(bu$4j>zWbaR$Yj?vaRxC-iZO^g!VS+hzYLn9s&i0OpTVx$k1n3rM>G8g#EhXh-@x*PW6rn*)K$?OZir}mN0QakJ>FRHo-S_Xk-TV#Q>|6;I|v;00g<jEd-NOOIEiq{6VVmvcfpX*j_XhqlJaJ_6F_%JC}t>ngu840b#l5mldFV;P!{VvNI1i3=AK9n727}h{MG4`cC4<M4Kjyf9P?8v=&Q~OaaGs<$)WsbIDSNbs)laIG98#+va`ok++n})X_z5M^=AXdv4Z63?7+R4Shbjd&D8Ep1~>Dpq4+`(It6M9vz~#SnxXlY)xMIH(4~Y!sS1Q*lSb&zNLeSe!>KvKIn_%Q9pO2H8+yKwVN^Re!?#2J7#_^gptJJm+=Lj>5gvtwOT~spZ^`C7&E(T_WeG|gD)QWaS5{|ikY3>CDm9SPMwF719*pL3vV}wR_;FhjF@ZzXtf?7u#I;w!E3uHHnK%<Bn8E%XxnK)pl8T*vNojyL4h$eueKNgPfc21D@4%3``}mEEw;li<?N~C*pyT?-x54sHZFe4qAOTR*B<z_W-EE_~fytJR*E&eSVkngV2y|a7;4%nI7?m#2K)sl!0Il3bXuNz|HcrL8)0&~Wi<TwIP>M5zZqC2<2%kAS=)^@tUnTzMi%FBiGa3A6GeL~I*5NK8KughK&ks$l<N4)FY?^vEfj8z8zBeZ1ttGQ=bn_oa{qx1~IK%v(sy~+uq6(SzQW`<k9n}xT8r7(Vj;P+H>Mm%BHlTbWfF?L~bR7h)t77DEq<Tpu4_I96@U@Ioac4VUtqqoaBk<@ulo%DzRXtBLhY+*1nf1yMJ%de6GCd$PrCEv*vvFiHgWc=MNjev+k|vNHH_RI`5@tO|-^{)cqIBr3SyWpD?-9%Xi(5{!+82TQHVgbDi=*U)jNj9gLEirDaDBWoal>ir>Tut1P+1<Xjneu<H<>_Nm#}8)DI<0bS&fprT0+`wE!aY`Njd77=T!~ufD@Bf`EJ?7ODKvj*2yr_XeORW<Rl@rmVB{5nJ*mcUnPL)6|J!dv7+U<ECQe~5!oy3VJafZ=`>>y;Z*wkoKN%%rO-J;xA2ATGW5LMT?kI~l(`-dg~_M8;8Mwu$<7CRJCMY>ueLP&-T4yhuUMY}!y$LbjA$z_6=Z4Rvo;F=6TLZ*Bl>J2&Ux09yf7~Jf5?+ksNE>lP*>sddOQ?`uV_o(S@37+DSPFgMS(^jC^D1Y4|g~nq92YNMm(C85TTs(i=U*`2bIT55s+>5a;Z~zj)D;e{FLG~h?|k;2l^!0xG!}Iz0{3l8H(#F4r?#uhrkLHh<M^KX8esm7D(50;Y$7Y6QXvs!*W&r3tmIP;B6~^E;<xtKJII=FLy)vG~FEwy?#6p(}{4gq~HaUL#3W;jEd?yj$7(w!OS=QL%d{7x-W^-b>Qy#x7QcbdGtiqq`+m&bO<HH^oRZgx10DUL7L|hS$+esWi-Z&nVPI*csb_6JM9Tb8)As=$$=fV4Jb^=M@u9rYaoFAN>8y{PjOh87=K1#LAF$iElPbz&QCjnQex~BhK8v!8Snxf^<V&Jf8o?|G@@1=rNt@c<Aqe`MN+Ofc)+3S(<9oo*B;s{>?L)_t??PAGS_0}jDsA;dAtNb1p(OcfE_A_2E|_l`JNQSFa77_wzG6Ifym*Q7!gi98NSVC0Z9#te=(5<v!vFhT_rIGBOt{vSiGyrE)KE|->J{x>9jfZiV^a@^JCz$_%FTIpTdCy*+*4)!JsJsL>e3&N6uDf9pw_%gur*xp-cDg&K=WX(KA)<_1@{HiZQkVh%lRDfVe{o(vXGVY-Udhh+p;yArXla3LCwGJS3qyf7r;r6<c+PS-HZB+o4Cm=%%oU>#n{v+X!wpv_d!kfb!k>@h4q(rd&YAQ|-9Y%S}DU*yUP$AQwu5RZ%(t+!@&SfxwSxt8f<~Wu_-xnP8JL_DN6cH~wZ`5$iV1Xc=)qB%2^zpGJp;i-k7(ze)bcUJEclm|HN*O_FWFva`-?&6O4-geoU;FBOX<%QV?$sg&}A+qFGTvN>btVDNrEY^~eAmoP<+eX2kUHa1aj0EO@Nw1w4G&a?Hw(8z(uislted5uB?T@SZrZ9T@!Nkhysi#EKG(v+3X9gLNQRnc@IkbJ`Pv}Mo^HcaBdbo0uA-&@(J<}~@47KD@&S6!`S4h2T_rRf~s7tB*KyD5ES3p+4eYo3qSv@(NY^PzmFuwIR`92HOe7#qyLz^!Sh{g;#DwqV3?;Tr!9I@tRcrxwzTfL`Bv>3;}Yw?y0pcX&CCK}v@ebT(%>pxm2U?bkBnJ_l!r4L4(iOw$icaK?d4aPn><&>;?XC)jVVP!$4TVG%4)UPv!xSU;^6njF%?V7@&%uQftwgOc7_<Mg6qLpr84nv)~kJzzZ_@pSo~TM_6Lj&vBqeltfK?g%G(&T9SDno;%;IRi#(M?UmR!<!)ulYyb?u=^>3JI2y5ba;3bXSD(=qKVJvp^zr6B4w#>px_+VKTKWHJ=x1a-BhA3vEV?a=m0sP5CW?ZT7DJ6{Rh@PhKME499zo)ns2Ec6gkUg_V1m#LYT%m)Ypa5k#5PUqA)%jDhmpw`jbupS47Z^!-HYS&nBG;g|Rj3O+d{>7wZTU)8l3!zUmgrMvGmgk(;BgJ$i)0RS8@sFT70khBDkh4?KqYFeY|6qeaH`<aI=D9mrW6yo1FH;;GR$$Vh0uc)(C-<8Y7B!2;8jNprJKX9<&$LUDa-CHFpQfaBO%sL*-8pG1h`q4Ao2#VE1tfVOGdA2MieqbhawI$e<8YiVMTmd)1Cg@lwufKy$Ax3cp1Fns*>AwKL>?N7;u2}33iSgY$?7dfpQVgn#!6L{GE4UA%Ny}AKjhh2-?agbi05Kk$Ta0z{UbuSkc5{hF6Ps>yjY{xS`DkF0KM<*>OyfEW$2f1iXqIB22Eb}#-pEU%w8E+|dw_Qq}!|sw=2K1|)M@N$VPR_%|3<y4Q>W9cjwE^j%?tSwi&Yq3x+PX&94L|2v4};V8kgnc1Gx8k67(4o>G6_S5SwhNO*6JbwhC(&9t-`ao_wBi26MXc7E`z@w2VgXukOjFGk^%!sSwwR+KSX6nnd68+n>64T4*h6ei+;mVA$RVIN>|NAwW$)O8DJ%<0$hGoK}Vg_F{7Ik^ChwHe$wdJ&kwmK8c+m!)9r6&{1z~<2Q@DR>S{>giPBiND7Zdr+n`qLI$_28h|%$I2QjN?+@XTc)tFg3Qqm6nmizh>=}E-bM?lynga>w6M(ReIm=a|DT@dSO7YA+dGI|RtoGxzFQ-)5dP=RawMx_mN?m{jh0C~I&97%xYZs8lLB&48B*80s%5oCEqF=zm@sfYie;o?o#zf9527ma7Og%A<9?IonnX6ea^{a%MAR_lxUS~Gs;GK#`Fx*^_7Uy#o#zaOZL4qJ8UrZta5Ni3H1!GcT}gvTD%D0v-Gc(%Twj5d+?U?Vhc=nBphcVQ58wiB&TJ)mVnCyjREbde}bEzy~a>tVzY(!$n!N?_>>t8(u<g9He3_{8GhI(Z<%$|!izrB@!ljs&gUQvk(st5ZP~&yVCglC3SU@1%d!)0U*?+C|JG-Xa3ULj{}LM8<$mvJL+97~L)E9(#SZWJ6LJBJ)9X;Z?WKtJRy9apfvWiU!+Km~iAWqv~30iu!0#&YCp?K#kz8+%Zx3N`Mc%2sdBs!+r3Umh8FYK{X_<_E?-U@ZPjXZoaTCR;+9V)I90&U7+#v7JA>GDO<G5$s2y;7+!1o&!{E%0rGDL6pPhfGDJWxNwR>|uv(4!tT9pJdd6LM0Z<ELxT>1`wOUB3pJ4{Dj6sL!-==iu1ia&6N39Ia=9%Vc;(=v6lM9whpe-HR$BEvt;l6H|p}1ooW3HAWQoMxZ6BsSy9Es?9%Zhmhm90VXS$x*7A~k@8fRXBf$IPAB0_gw9o8)NaluvDRoDu}gf`a3ZRnuojtu4<PI!sG@GUI&^m<YWW_QV)Yr*F9`Kc!yiDN%=D1k1G$4{04suFdyOhuMJs?+DAJ?5=C&{+6_j{!f-Q{2EbniNyH|^Z0s3;wwFyIb&#;>Hv3fs4n?xSTPFs#JxApmh=KKs<rB=>LT7Ykv%`m-W+EqpGc$eQLp#R*w@@GZYi=qwrb5uNCt38oeL!^6wsepIm;ph-#KP&`@t8HL2*@<uP9(QTt~$@CV=4)S|b3t=^-K@7?<^-J^9lIl8Y|JIQ20U_X#Vj92{MaN_GBOn)!$rJIwmFuMCnY9S1Y!jrQn-CPUN>8i?DFU4@!)oA`_Xtbz<4ot~Myu>D~C5Sj*Sc8Y*do0aI4k^6$UBUqF^_?0Ti5^S0>q?iDu>vl8%#7rBKcFS`RCQ!lS0iDBUq7@PbfR4D-IopdG!my+S^D5xmqXLX|HIuAlX|q)mK!2h}2K^?!<7rxC8gW}Td@+&oQlo#kI1pFBBhQd<>E)VYHbJO!;g}T2qau(0I3j8Dnw_=WCkVb_1JvpZ<N^GJ@kP1l5b26b2$gRS>V;0fDl2MpGGz!6u9w-AMjWV8-~Kq44+qop4f;+M)5u?#RIEpdDXxR?i@SMZ!&KK66w}AZuz}17a6ocd9}NDwsd?fsgvWFI7L@e?0m~qtm(<A@EdNpo^1y>brhy(&N3tv3HIum1G6hcAATb+UD$Pr@e7~#j49e+qMeKdYR%}p70hma<(G&1adcJmao^Tq5xpe<8tMZXxNST|MRGS;M)$d1d9hzmN(ZZ(CZCaZaGik$R9?v~r(S*=Y94uc^l89IWw>&3mn20Vb7A2@N?n=Vg&m1D|ZXlJ-T*A}=Dwbd5N7&@}SLw*p?XXkgX>JksU(y=i+uWgoB@J<-L|MaJ8tVu)k<Vf7?RGDtP%rPw=F^q*&;Q+IC@Ns)4_!3XJV;^5;=fo}c%l(cb%1pD;Ntt4UGW4q(ESAp=IqVsR#^OTO+rmzDU}+DN<z%M#J!7-O7L?C`Or*L#R_C8kn*FDW89ZnU|Bs*z)uJ#l8^_MU3<d&vOs1$vAu=NHbl9^`ymC!kYhn&@#b$EZ6T{bi$P49a!D9@jIXBRUdg((7VdAuQk)0P#XD<fTMOID`wl2L{#LOCm<O{#QjTbOHCm{+trsozqA4~@QmFC!noI{$Zjg6Ju=cO(I{Gd~jJSC=NI-@fQ?{r{+)xM*--Yd6#xzBOLVrrQAXfGG%b$P@aJ}5W;>Flf!LT1x)C=q`##szM-{ry=9dmJ8MP+WxtPV5*;P2*u%@uwcGZm>!!ODIWn!xlt>&wVf_$e!##1}TgqQ~J;-vk{GK7fNwkEp3^m}L$<vS4?ss8EiqCRkY*{Hg`F!4@o$-Zak;2ycBp83B<pU?R50js}5dK<slLRA6B&;>bR^ZK8)Rlp6|+8ZgWhmDTT#T~m|j&{gc4C&jf7xcg)y0SAz6raDE7FNte_PpSa(fSlxz?YXdI4fd`!s}@WsgV(=d^%iRm`>DiLwJ_wH(P4Eey|b}U5baI&Ly0O6S*ME!(h!=@5JTYi=r^l;@Zd?2@JdL2A%W&v<I%-B-d?DE8&zxC%w|cOd*m9=Nv6PXhkF3rf*_XsBalnJ1Q#Z*NEC5ADo4awH<V#T39UYb#pKFlXj-#Mj5#5ly@6XZS#0>}#FjR3AFEUg80S^=(8=5fCgg$g%M)pZ1Oqw^F+VEiRG~m|u>gfk$f)zZh3(TYvr)?A({FgdY7$!ogY8qwAq9g5n>d{OYOrK(AikKG6hlG6+3M+XDEm#&m1wqVv3bJAPU>k#v@3ujkO7X#?x6ksurc>L?e<U*@1O0}5C_Ko9UMR%vS^GQMlJ{=3AFIch-f`{{&qsZ0s{!+n^}Ks(||$O{!xP~{`xh*lrz&@lVJBS`AGdb7XdDA7s|!2{@Di90X&mVbX$jyfs#wg5<Q*8i~`GF^LXqM+J`+`(YvK%j*GadSO^_#v>}i+`YsDo6!la2mXa6<e0E!XJ)bvFg%_EDfa^%2dN8z{GWR`%${j^KOwPXXeWlR%Hd|LDckX(o!9uM!EOBC=SPb}>)GY}SZ^z*FCus{&E&(e3)0fZfo2Ba4OYB?*$XswEAkfiyuLWPYzzUb4S%g-&4Or+9NjyxGn-}c4MxZzEf*7#+@N^ie25G&Ofm^%3;9w6lLQT*~cFz>A&kO;6faqi_;t3YzijfdfR9yZh(h!BsyJUdZ7sllIvq@@Qa)lk5-dGG+6#91h5Qg?w0=!LQx&o+WGm!z{JU#we$M4xE0Gk)mdT%@Y52Kdb#B$7(uLCDy3O5N3zy3S2ZVHdgTg3-^!J7(Nt-V_fPQIVwPBnrpiG<VnPF}MOmwA!7Ux9<cJDOQIW4yY}<(H{76ru>1&}+3+r<KcVJ(Y1f!n=!+Jk-Q**v!4w)E|9iq)1F(^G7M^+F3deQCf=$d&z*hoMwPGg1)cTuS?7{3<5qk&kB5~xds^A6rzysI28uX$s;-72X~#uJ`fm~Xd2>C>da3wAc)Qne2`q5<6ilfJL8X#dDl?#P5g1w0~T?`=KZS&LaN9{r#?VsI-L2ojSJ>{DsqX`Pvw#nP;AeY93<~3@dMZTt#6o9exZPqVN}RJ8zJa~_&oKjOq$ROAY<Ew9~nO)K${OiOAJo>VkXJ7YZ5acAU<=`Yb|SRB}n|iv=uu7#i99CjnK2K3q8vX#%SC1;~239#w8AQ0E8O8#~2qL5E|Kns^ns!FRk$NsUH?zKo;1{MZ&ZDgHqFX+g_S#7mVf#%k3}j5`{bQ^Hfq%24RO4NlTRI*TyC+rLia@Iy~R(`KffcdiQaw2J@e*=bfE}lXsOoH_A;ih^&||!=V5ZpC|F02`jz0(coRdjA}8S`&mBwN5lYq(?2rlIIaBdSj+dZ%D^jNweRj+(qq;o_f&`!CbFd@KL>b{Lm75FWZt<POnbDn;tby+*N)^l&Q6`Kge%oPrd7q+`3@Uy15v*Kuf)Uot=Rd|NrUNR_&OmXI`lY|jPGg$njqR~!C<_p7<XEtB`D1#jvtLwsd`VwH;L2*C-<n5#XlF>o>h=sf@G+|)F{xC_D(XtagvGp>r8|utl6D3{n1_09-TI3JqA$8kf3s3vMAv}c#WwYp?#K2WYob`9oz={kZJ4_{x2+Z>DLVhNw?ru+tc_>5n6+l{q1vAHka4Jt;PcaTV8@7d`^^pP-C!zPzPW!m4uTXBkf{yVNd>D%9Br3-7~QZL#^<0D}}G$qq(E##4wP`9k0?1Y5#p`PSNy1vI`FN9p-!bQcK|QIyX4iBcYWG@v%+jLWqDA6{jHPq1T?QThTF&V!kOgiVW8gKW9(?mwd=D)dk%&83in8Y2lP_=tGOe%^?ig`;^SY2V{{qeE*jh%$7qjOu@(T6VvUkU026-M-z^<soIS2r|LIlD+^5LrjGZ(VoFvNw!P%82b9D_9{-v?fWmZk)VDcm>X*aJp*K!kj%o<<=JgjJow7HI7qr*)LY5s>&W;3hM1FekxwY;P)7abCk%vU-C6jd<lF`B4{|%dLGFdhw-IFY{I$=X(Su||f1f=BT<s%&%VTa2bQG7w*vE1Xu(q!yT)N}G-_1c^XcV~vDx<`@~&G)T_{@WajigNN^aiB!Z^SR`vz#EWa)v@LpBR=OYZghI?kv#h9aTAm~B)Km|_yG6<Z1$YT;%}werU?q_PlwR<e5T+U-5H8byZzAO))!B5iJnubO>sJb?wOl@fNoByUM`(4_gnd$bwO4ql-kH2fgKq2eKioRy(yBx5&{&0TC)b6Jf(pnn1>m%7Wu=*N3PZZ8V;kA%6`Da_lG!pnwhErj+O5Hfic<v5B;<aK>-E`@B{o)wHmE;Ks}!)VEW=h?>A|~zh!DA%&|Q-=!KPDNvUHH9sb)JG_>Bu+Q<Y@lywDY;W<O1Q5EC*STUT=D$K60lwYLB8ElD7zkEy2??O984r2Yz=&_wG-zW#HMc~%#n!#-rC((v+<4~XORq`{b-x|4!gANsN=xdcy1(Jg}teFYpAvv7oxa|NBQCCuc&~vQMa}L@#-tX$7%`z;N>_-)#Y)p*MgjOPXr@t7E?C~#dK-X*WD;v2avJKfTgj+&NhGliGylyetfx-UfVQ&5_gs_SFFsRl0j*$6Bqhzx76_6t>t=Dg@TtwC8&TCP$AY`<X(D((p;pAUJH2iu2A!I{M+9a#|hdoUuWGVI}*YIW8dv$h^!r8o%%Yvc^dFUK|r3;*FBP?<ParFzEr58tAVGLwpX4CCeZfe#XJ~=NV!Nd+}<qw&~N2!A4k$X`X6Lc+zNZ(D@9N5zct^TC58N%@n*VG1SNa$7R?A>*KVA%*{wj+UHO%CP~S&nltJzQUxS0TY_76Y<@nmO*1&YuHx=XTfK8`ke+(NIDHxh*to1#Tg6DL@jLf9R}@T`O0+;xumyIgQ#kpYO;TvktBmG;7Tf$`845LPVD590N9{xMyfL`D~*`Z)q#IjU4_Cr>xr-@J~_d71loIN<u7%{~$_wVTY9?ibZHFEb5hZFuF613fI!O!-A|Z=oDt7S25M2GgAm7|M)CyL79e0mG_SXmz!aNO!YXxah*sEaLMI(xojCW-eorUQKcKPUFC*(uT45;nP4wUU$`<6_2@$rCTPtemt=YogSF~K<?14w284zIz+gu92;gNwbRW=FG47lNiu@mjhIbtC6`kcxrVnfxpwwa>bt>`@**gTDI))#-NF;G&JMxfVT?6Q1n^dS#2N_ya*PV`HlzcRh3Cmw|A#kdv?pnFOkRVj|{smW1anbuD6_|N9b8Mt$Qc$*r(pe7eN0>kmRQrOCi6bhi>8zoOK7qwOm4&XgBp2cHXqOvX3|9>}z`Z(zx)zQDMwq6#u40w17vsFJ`me>_7iS?4e^AI^*C3!H@xFKDEf9}^!7}x25EMK-YW;98q8LO!iS=>+u<NXum;MRO3{fiZKJUFzvx(p9t<){n_0jVPbTE0LE94UGb=LcGwjSvri8-Ma1JmQ&7VFTgw1?zo?ma}UgK*!Hl@8)eVOhP-Wn2-DXxs{=<xa%6(X1g@$(W8UdoHHLn5BF>)O&;19>Pl?Ie(5cBSR0|aJ@O!&#@W67&dz%7(xUoGzaa`IC%<Lzi0aky|z|yl^?bOveyu@dRM7B+E=icHOS=aXsMP=>_RqW9|IWX7Leu|hGrAfYqP{4Yi}T?{;=G!R3!6sob443MXuWziIAx5Z`G>@`jL}n7n;is!<D;ZVS*!>*3U*<FkgSVA1_99-y3pmDb`2cm99#X38=7BRZ@9v`^9Zu(+k=7<dC-+9W=PG(~aQh^vJ{2B6E$RMqvvMw*~83)=7@5QX2#v&hIn|)ghRw1^6Is>lU4{#Dq|!p;=TuPwF%6Fs_da0#34<FOGylpVP7wsm(*`CF~W}>*ENA!tI^0e->i*OsOfms%S_pOTnfV$I)(WlRBe#m8{8X;^J7r2Gp|lV(H>xX&#ccgL1Gm6v_%wbILwmK_bx|3=Wc>84{{Hi>D{v_ADh;c`B(#NfB<N2gPqj2{ce(yo7$oD{<8nIf27YI*kn#kzlJtyvb$GC;wxGPMVk1V+a?*;&xFhH8~iGA#(dh&%iqrA1aN!p-qM{cbD07{7qaB*I-y5Yn4$<4|;a~;F_ZA{;ua<6NJ96$DzjI;x|*F+>6j|JbNjx5|XwunF{L3nSr#nKO)7i?hy-#GzB~42z=ojxU{~0?O-_<;ru~hHFHJC=@5^iPLRcoV4S3)fGw}xvChI`a5<GChU+l?6`0X$h@1?apm<hV2Q=1PA_AdG{HbE~MXTE*8!Yug2s|LTCqRNJ+y$%4>|&25l*F4!T^`!f#?yGtAREI?mhNFwN$)~w8$BN-u4yK0g5az=H!`W-OE+Kn(;*G@-S!-4z}x;_#sph^CiJEXyo9~P(f{4m+QX``MbIqq8_1fjTB(z}d2(H@NE5JrpZ&yfFC@j?&}g-GT;H9U+#_4bK=J~wInZV~Dr8dZ_6iT&>-Fw>vUJicSFO&$TLXEJ0UR9+NBGn1-0=BvyW*kcm6(r~TAIF)^MR~Fp}_($TF&qJW#K91(tDjhpXyE8JC-g-WIAK~e4t!Pb2O757dVX?(qp{Df=k!zK~>lK!Y6bF*;Fubrk*l$;+KoC+RNLqoUm{PwfINxuHso%fLe_a06Ne$4lvOWn1&Y?p*z%8h<p`~MNoAWKD#kk<K1^~?0~lgcOPBv1g3<+94CoSEdss0Njkl6^i@)os3euEn>QYEY#+O3q@BO7^Qs^y^|?3OG2!gzy9XK|Jc82LZeZ|f&1vI}>bmx~C;hzqlEz7rr<!>S+VM@kpDtoSb$9Mppp-L_o#@=tXGuMCIv*m?b7<gYK!_z$^Z+hc;v1Hhckupz|MP3k4Ze&2F&Sp2z<)8gRwnFUSFez88zvO9qe5xf;@Y~chr<z~&CrJuji;?0DHV`CwpY;mPp?Tg3*TVzt;2@Y{;6@QuRH0#>(lO8uB@~1KqR#=>m+eJV6kRtp6BvYdxB=!xD6}VHB9%P=dj5yTm<d+@(xVqTmCY~8hOQ7346@1<;?co6VUsW)o`23QQ5XGOWPv;2usO}X!jbEp+ZjSgf@ArjC=}d5ne$n*&PI(WqG!98$_#Ml&vn0_54CH!LXv+KsO%AshZTd?*|~&bGGFK?m_s}LN}fnZ@fNh1#_UUXW-pw1eXz1HJ$<2R?UovNb0m<v+y0%gNxdG<7FlSQg6I@$<*>t-SM)~Tv&<_&Nc*H4jkF7^W<)YQ|j0SQW{$<kLh;`JGAl$d-tdEZ0s;rz#(TbkQ85mZrhYtgU)9xqXAOcTNuH4-kvz^&~Sn@*D}^YF~<BwpYkDMtT5TF=x1r^H0Tqz;(DI0x)*?<bF`_^=BzMnXa?H!3^1^M&oXyV{EshfUYLSnJ|auMfh-C1_XH?~bv|zt#zaiOs2Yy8Sub=Gf11<1`W;zFe=xShTCa2<s7BJfe{OPsPNWV(mvu@l$pe;m^SH@+qdduT=N##fy0_Wd&3L*Bpm+Vb1$lm1XdSq5JxDacH?ra-az#I*GLg92;=K=vmpc6yq&p+#oe|=&j`091OFv=tjn8OnCpOik1>V+j{}>3o^)?>kaX;+~3{ndBl=36z$5+4OvJ$B%7f%o^Q*Q*Poy+u|N;f_5nu|szmPPC<4&RAH<zB?3ORH@y39=~JrBVD!EtZJQClbB-Xq!!U+3SLB!2(WZqdpVPBU!uJ7W;WD?R&^qq7h!@9w2gIO#CaYwkjA>wZj*H;);c*r&#!e&-a5!^`Wb-Il(olfQcuS8AI<Q2T=%?&J&zlATSu#`-O@ALE&vhz3T(1+3nOX0U$Z_1=06J=}s+3$iZ&tlwEFh@jdot9&hE_$)aqaRRCaY@Tc(|>Y1b0e(WsJHdgHUs<qKhr^1eCUZb@`?Xt?(aiO=>&iS`Sdv=S()uKl?iUf6}LF0p9XZcU;29EhaRWgN9s}dRc)VRw%%OlW|Dd6r?OJY0%IT3b%Zi9=d#ygqg_K-sDO5*GsN_E>sA(ksdOh{efjUaG;vJ~0Erd4sP8z$c1OlZuH0!A~SQ1HC&!Tl~F7p!~e0ahfg0)MiJxP?S^hz~j%<Fn`bWVh+1Pc?*hzj}gi_1{ojJp%39+zPUiO(?1H7gj4EC@*t5J@U^eZ5F2lO*NQPoPG&==2gOjIfg`5noDdjea}oh&F9wblW#BQ|In`>rSwS3p<8Yq5sv|IiWZ2Y*;j4hspwm_R}J+`m^bnC+jAY%#vNt{VAkfLd`%?eviGQb%+J4r$^i%bHS`mIAY@1o9V%odw{}{%y#~mU2(5c(zt@MZkyI!F6~}M7W^bL{_ct9zbf|*Vq;JjtV2B_yUN4_8B?-O{l7l?6P#?M^ZqCdWubt7zO3Vr+wYxNokh%k5f3o`nvgBh;Ig{4Yr=f5GdqoMnT6l$#KlFZNT=IIXyR3WI4EW_lvVxGdOgErm2y|Se*$J)QZvxHIj$nl>nG<ws;%5VHwN>gQ&Y?ToImLP}*+#b^%pSZ&laQ$Ud#UXE?mk<U#>qW&$-;<R^yA%V@WNF`x474Ym*F{t#FfoGOZD&~AQ~4t$M_WML+COiNqUh?GMP;h_uD@U)%?nUr^XUJ*PBEuKvxqF{N`eU@uBO>yZ{5{Y7F#bs;c_HYtP-XG(dOtZ_q6#c6K}vmpI%v<cvD&b{eRtHar$L7!_%ib!lq1v6Wo8YV9WTl76>fiywES5sd`1#df4=zEFu$G8)MQ>HMIV%vlY-0zt|K>ZXDLUQ<DNzXS|a#}l^KWvQNv#TrZVN}+49WrP>aKb9T?#;8><?*rbdq?blWt|Foj{UjuGTtg3H?Tz5ht_21(y`4i+vm;PM!PG9xp*zH+r)0FtX*P>BR777&XQi^kh~RG!2H8?;$m3|!`RJS+`Ccg8g!>4&a@Fq1K7PO4&Fz{lr2tPg_$cN6eb&bRF%*knsunVET#A5oQ3DWHvY34A;-dp!tZK@Xv+Oec&LC$gh?E`PGVF35>0P41HV9(bF$o*#)%{QqGb$1|=t47SN<RO_Xue>E#sR?vcEw+-&t9Qg{ACPsmSrDJ>B<-{YeS17J4UZNLD=%Sjw}nU;noa%+MQ+vZGE~$4Mf4MdX-fyTv5=JPmBTNHb)}=qk6-4idOJygAPMbB#SOa=l)|`ttfFiOM1>$fTKnRdtLwM)cL^!A|STF=5f<grL-5Jl++}8Kzn^vhi{H|1@4pl%U)Bk=q~o^1|-2xiMe5J;{{E#q?UBF0{Q)DP{CGE34mE)Zn=@?>EY2YN#{gd-xPcn_m-ML%GkeL8vO1?w_K?7d+j+~4AvRAE#O5T><%G22j(U`FHl2u!-|?p=u|1;)1-~)v6kaWK@8;zJ^s(*KzNtbtXqekC+A`--3GB&x#rIlwGMMssb$_Mw_de@^#C^@u6gukdlASH#BbLUs#y<DBsOHMB|Fo$W?ZBXzTlsZk&$HS)(I`-@rHY&zP`vO?Z=hh$W7?<ch=pRFlUmGW1hmBp-ao<x0@O<b=wP9*4Z-n+GAXtx(hI`5%ICZKyw|;Uj9n4T1;~M-e<yLzeWr%BNcN(2`oFmwIxkUUt;z-&Y|4XXpOi+WlCg-MbA{l%_SZ4ivv8ZE@CVJG(q|va94F7N8Ki?oeJNKBD*%EBQal+<vab{YS|whMBEe$PKBAl;#u_K)-(w8CdA|^2+N*|Sr@P;cf@~@)Z#fuu#EfFS}&z%<o+;WQhGAb>#$e`iN8&>5-CcuL`xDtaxNs!U$r(j62z0wM?V4uz?v(&bbK6Y>is?UO`t~jQ@|j|Abq#R17N)Ud2sPX>ySwbNq&X!1b&N`XiDR@7Kei);<d7pmC`C}Pt58$tvWYpS3<bZ8fcTlN#<D*&gM!5STS$AZNQVvsN+XN^sI)VL}2#e4G2H<cgf)$@+XDuaSpDN4|eU<PNh?~5(=Zlc0?XVZ0)9`8!#eAcx-0<GxW0aGX-6RB-*%fCP*9z;)jXSHj?GY|A{_W?7ORxg=FxF6zq}?wiA+=TTW*1D28emIqtXA6-;YkC9e}$OgOfi^X){!<_?-o7`?E06q>dYSW-$pgGH<4$&(QPXiBFFRgKT55H*ARl19vtetBdO8v8OpMQu@!Zzf7fwx=!np3gm>++*vdX)|Hvg>PUK_vk(#h8nP}B`zpnN$#*?1f}4tJ*3UbCexe>Gh&FsMqI8KVBZ(k$4bhDCqwMt$B_7PZ9XtReiGM=^8GT2Ye;r7JUIS{5|;vVl4ik~!Qy~9SqU`tE!GTB^*+hu31O(?L25S~A|Z8$5kP_xoU}2$U^Pe8N|n8gkd*-;USTgBXs9t?G(rpCniyNOldrA3VJhF?$<Pp|hXeK{+oMTK`dmle10=}p<k2FwGQiJSiic}Kq!mno+`8#L8Z3)E+7!8R$8ZRuIe|IgowhfEnTTGqh_+H<H3QCkySEFeep!ctM3Z}T+4e;>r;jwkS3K<0KNykPFukffO2^FzLPwrva+XIl0JC9hq4efZ4mb-|t$wqy(5aUr)vS&eZnn-z-*R_Ucxe8_#nCHK-;o#+X@JxMy|pR48`Ybd5FIESWcF9QH}^kpBz+s*E4()7oL>)+29Z)Jwh)WnUrV0@=UT!S<?nrVKe>U=A8W}>+y{hEzV@itOx|1um%3$v9r!?K%|$91Lfh?x#q=81z(2)M@E+&R<GZDle`<!<^Qj#!_EA{rC;*Lew_Z9@^oLs}Rh@GO%TrT53C~fK;N~D~OHqoY`|^*}=j|@Qs<}ABBV`D2<Ehm<;S~2Fw$Gkb4IF;N^9Gk5374{|w+XS(%>n%_{)CY$UCDPko=_>3JyN$wrR~VF*tGLH^JUDt`yQUpnQWG%7c7@MS+2GO|AFNwg*EpN<WT+<3U23(6P-tR0N1iHF06`9D~vnOS+z@Hs|lC?qdtn`!P3W^d!n<5+uKhWiY8+?cv{Pj6SPv$-*?m3Q<4dXCTBK7^J0F6*j;JZ;X=(-w!r%)Ep#R`SEO+5dDHewoyqmxuAK>s)4+gD!})K61o};Tuqat^aAd({2z4Ex5}hLq4gAf89jM@19>cpr-%HHjh!Pw_Zj5PsypKc!Xkr=V17@I;BEHPX5nS#v_N(3jeZLGu|AngIh0)o-L852CMU6v~4r%x;65YPK=hdr>gyJktI>w)b2&sANofut?Fq^Q2tB4o+6mIncl7H{%=U8km(r8_3wAn=%KD!?oxoZ`m7quWf+*DZhyR?Pw(yP>roo4-`z!;bz5X{aMVX_>we<ZA$fuSENXk0xYmW|u^!QH~Gscu9*#{fCNNlqCn;AHi#eOgt%J{B-35mA09fK*LVwWghXe^Y_uFoe&lh#lCE<y#>t6nlz@<;&8J8=Et-!7YPGBy{<M11iD1W*Vx6f5fQE@X`0$XE8vsr7~({75$Q0#Tw>jZ>84J_prhID!(x+Y@sY86F!dPJFkv6pfP&NHfrQhxrKeK!~XpqVg+aj8gwu0O(Bm(X#w>8R+RpP5Wb%X;w)VS%OQvBv@HlJwpF7Q=M!yOvNeehKrm#IVhzNqEM67{P!{dZsQTHJ*0_377A&$8E!9=Xf&V&+Fy^LNWqztnT*<wFlwHRovkz%&yCC#elQoj%Qg^I|<rWq)s!0a3_{8+0Q&<0~AJ=0C;10%<ia`(Np7n1uz&NUI69PHL#<a5^sCmvW^>l0ixqOW;d>Y~tj+U5_pM|P_nA%WzUPqdvBuvzC!JRd5r2VwFs<yZN0cyrC%(BHZRF^n}JL)Vj#7<zX7`1HF;=<M8;yn2&tEk+&KAPHzd!Mzu@LUBlenNe!QL}W&LRXpTO>>2js}=>=W$sw$#KM?XbR{-<audgd62iHFh$nsaYU9!~jgOd5sqZ=E1>_!FeXliMR%MZ%W3~<<d<xN4Y}$D0s@0*?du9z~(ny+nR0Xk?j?&P{ZpDT3NC1tg2Qb8#NsuM^Sz}E$Fqi*k6rig}V&#aGZyA5!Wo|<&1w))<43S+=EJ!qqz|i-*>olS2#S|;GE$gIW=4Mavz&f`}D9cXv0uxg}bf&s})=9mVIN!$c|5e1n9{$yO7pOixqf7T+AESa;)13SQx;jf*0gkg?yW3FC3(v<Pi7cCm6e%YV?x9LU9?av|Aqnz;LI|b04g)sy0SF$z7Z0?cs>SW)Ro3Gr7+^l9;5n7VP<nKV*r-Eu;c}#mN+V}PyuN?qh_{CP(FVbBU6D*C5r&w&1}qpsx>X_p*JT<9U#@f%2!=~KWMo?(PhcKbnjMbTKxlsbP6zu(#&R1hQVLC?feOgW<J5ubM0S}nevPeUDPW{CALV1^qTw4}RF07~fJ>}<=ud0P%u+2wE+-53pm?x&q8*)D`|`b;)(}oULH0^G6R3`w9Gpq28IfebGdY%QfUlPT!SFFjk}hv>cPX;drY(mD-UB2J26l>F(Y*<HD^4N#2CwH?t^olN9m28nbZKS^J4g8MIOk-!O0YXDrQDsM5%eWe*vN9i9?wDuM1ue(t1xa|I63x-5g-^_ZH<7jNcX9Dx_v&rMHc6yoX0KE+%_0-Mz)5xCG}g@sp<0NXJgB0UJ}M_Fax2vze~u}&?yFm95DBsL73=>b2cUH3Rf?=tK|O@#(6F0V)a9iv7Y)y?B#1JB&)Y?55(q5N7e}1VnJ9(QJC?()Si6nC9F4YfdiOM_Fr`_q<>|JRsSihGz^$A(cbUdv@cjRJDP2Bl0wQ#wF9#7rOUL(-H)})jRf!rTRWptr1wBD@DLf>nkjr{#M`%&N!}8q5eAr#L!wEc3OJf7a0?|6n%Qiy%>2x+<$}L@y~-jvI6Zn@4GdJ0T&@Si?mub<yp{~y=u!mDd)L=ibL}Kah0arM*MMq*gxgo-4Y^jXj@{(HB+6nxxr1E^e^{=_0`bw1gSD&Nh$|EBjvQo0-??x&cEzu22%dF!DiOK_X5Lgmgls5ichzgCY_ZtHar#y>UX8U#B0wkG)Y#_SZS?kC$b+XXito}I3>Uw8_VTJ*+w^%wwrPWm0jM<uEe2HXb*Lk^XD9XE$59OysQa2Q+0C{oTNVmUh5To!h*7DsEm1L>fxz6wV4(v`68(7x8s@+>tJpvmX|iO|WXxc33^mI!%U`~IdX?^$`Uq=F$J$*e0mjMf&$<5jrdmGJjIqI0$J3`X)82!5QzK~xgjR>MA$c~$856K-<Nq&t(55+)T#=)&vQg+a<QW5T(7fMAS<jlK@eR%<__kOye_>wp+wZ1dX6z^&fu!BsRl<1*d&J}+&SUm)bi)At5*;VISxHt&oCw$AvD7hR4QDHIrQHOcj7V}UEp=USX!hldH!O|_&*-i?`_8ZhoFpZ>D&(zN*n~oZCOn|k!dzv;Avm5Ra<%7iIndCfP2X6c%_2h&?3DY(L{T2H8F>Eq1gakIYN~%Jy%yfmT05y=2_yNMO{Ff$zAgk><4_O+ON*=4)gxlAkJ91o1QrtH4^4@f0K}+qyi2+PG<*WuB>gW#Kxa7V!!Ya)==Z|v&JQl+S;2_@13h7WaHchN{?JAhs|D65@d@~Yp%Ej5kO5kQHKmkNN-1TNJMAr0v@~a#8v+sX0{H^_0^6L&yB61PuH^Sz*^Y(_J<)eB_4}XIF*_NP`}C6aU)d8I*%R;X&`%waF&TX=_vZTKcHlw<5p0NnA{1SdSKmcglE~Foz159;PXvf_oCVLbAVVb#8Fn#bl499?ExPV4?Tf?%iUy9$1QrVuOEiFp=cA9P<n+^@C&E$(3KKktE|7@QrI<z~4v-2KP@RMsJQQ5<Jrgci7GMy;qJf13ia-=Kp+N-H7nx8dyX!Z@E=*{U@{!Wl;))6CLBLayFc+F;!^)YomK)%SfII=XNCd!=1g`VNY0KA1XaECN9iZ+!D%L|m0oTlVELcbvOVm*Dz=5m>k}N5MhP0lgJgk(F5up@>$FmHA2PAtD=_%tb6FDL=ULrQw<EJnsWg4siY5XYC;sgZnKyXp@u#2aP<98Ey6qP<lLoy9d1xN^cEHMsw*2Tg!RF<amZU|fOw`!AbZ;Et6iT4VFMia?eQiz=@S-+Fr+UfG}oQKVIs#hmtA1+0I46x_V(OgK(l}+-6Q@oPBaZ&wmHumOUI&?*~WsOK85#)EJoHQLyIBV-8UzfD5LkLCf%in4d6GraKml{D6Rd=ZpWW19=TtEUMzzdQ%Pyn)cNGv9kmd^d#X*#P7<{M5`+n2hbNJo9@VH=FAo}OKp$lTa~G`k<=VK064iH7ETt@7@m?c-K>>QEJ0noY-3*?t~%FzjGan^47&3B;#^Co(EU_4ttlZE+_Pw(FEiQ)07=zR<S?a$&4tYGE!DNEQf0{gg%|c*?MS@vTeNT$+WJP+enU2$2xGFGrwj?MQVgOBeG;5p|E)i1HUfQ96haFX70$Bm!|siQUl_m9lDW(^LKs^pWJ9C7hkQ{FRFY4@ht^i%0J7@z|FzP3z=CQ`=x>zX-{AR&lCkA7X#x^LqDIt+raeYngefzAYV{^=5Uqh-i<w)T(Oi<upsQRZNm-FnQo$;*s{M(5ZU0Hieg$jJ9+Ww=QdqZEGbEmfn5*PoH)+>ytB0`pQp=wel(~3@&UI>*MjB_qIBw>Jq<9gpSQQn8jF}#{x&I?xyi0@qPcb-q9D@H|4Y_G5PYam!}0{X640yj3r_f;-Wh4=J~+Z!P4ol2p%cJ@S%7@fZ$zT=MpKgo{LfxY>0R+E-I33JWd71IU5_zvq3?@7>M!M<x&A12=P!vT&~iodzS7c!ed1wRE;y??i`5+)_N?(;^l>gnZ)<$E@t2M<3It3fk~jGT$jhJh9$=zHMphu1`(q#67t|uvu?ofJn&q0AFpp|lu@qFOS^10+T4=9;}y4SiCNvkh{U{&S4nHoz&LPt7)To!eG0&V!^6O1gT(c6?Zj<YR|_tT&Vj=+m#>M=VW~y~qKS`YunPpQypRGL+NQOnwTiP1uX)3}#ftegsxax=Qmr`F)*%xrRS?Z&LpEPeuB{ZRTbHL!)uZZQ7IC8SY*z6yyl{ZkH5qc5MAgN%#!p4tJJZix1`3%0GeA%)C?KZHV3@%!gIUPP$jHzLz2M~PD&J0J(qF62MCHwVX#9`D1jAtANC_@jcpeH1A}}<81raVx00NSd#zY5ZZ9<rgN`nUtAtJqI8oh~2h-)wqL?tf_1!mSbs{_@kSa2ZM;UtabIv}efS%5T-#zIG<LK}*Xh)YMh@H`nZJa{TFj1U@@7Fci*5duWwpn<&1Km-O)g$o;)k3w;P!J-;q@VHzO_C5&$2p8s9d4R%_@q~Cfbg;CP8!?-OcProV0I?4rERV$lV)H&!Pl1jKEE<a+4=O<}3WVUi-a}vX({@)sz5GSIh3dZS`Bvic_0MxhT<fs^dU2`qAD^b*uK#LXb3WYkXZMwgnRu!0-b<VD@9;a_7v|%#=dE4-i=WS(aqSxBVyEizyE=CM(*D(nn%L`5`FXXiE@ryp^{2c4I%ae8wWluDU+UU?n&`-RxcV3GGUEGUBL3xFUb;4?u2fGyWW+;PWL8`O${43m69gp)BCnG5fglx12qy{ct6D|9h7(A+3nwTVi}Ibi$ToAq(zarikMsdrZH8DQ|Hw*wvQSF+p^YL?G+E64_>}KRFX*F$B0PbZp^v0edQtXWqknG*ia63$I+~3}1F>JZ?3mtq4R6{fs>b)Xu9|CV^j&N;So_?`XZ&*<(_I<4*EOtSOK;ElPsLY=?CKg2rr}SSrFY3kof)DJ9x9fUXzS=X8js#{X^Kk4H<O$-l2RdbUsw6tyBATNL8O5NWfCD`p@2mMXflBi0Rn_cgouR%2oM-NU=UFN1P1VUKobTm7(^gI1aROWY9L|3AVL8mJP6Rh;sIGO@R-1Wg#-xDgb2jo0fYu75erBn!5r{_1`-V*IB*ax5P2vtQ4S&x07yU&iwF<sF_F-KL7sx>uhMSi-|on)R#8(`sFc}QoUHh5mnq!(ocoOB&h4^Y&zx^vw^=9BVotq|-ZkhvwvitX`k*_j@75BpyFL9i=H^2$L1gDDDM{XSjpu1EW-7OYiySySwmkBC#=-h9T+oxN^6toS_4hKyJ7nHbd^(h_b~j7`^GHb}Q2c0(oY);fl+MoY+^MD&q>H^VqQ1ztn2l$7-RW7l<&CJfdd&hVh20eDXcE0%#OIpc@%w33FUE_ANRB1bUJvNFR0U=;GAULA7Ur6V*<y5smzRZXd#Bo#Qm$$uvM0~RvCm(hU^q4<bnvlofgvXpi6r4&(qrK9f@_mgDcgQ4yUkRs>@n4{Z^xx%Hzz`q2=zJ@28SBP<st-khs2@7?k*36{c<3qf>w5$pB+y^kziz9C3&7C6nIP^fk&jJcX^JO^P2rMHyY%#y973xLrZw=+;1d(HRX6lLsiqTt~n=hD;j_0t=ChBB9TV0xt&BRQOWW0VX~#hkiLly)*Y=C9a^znR?dS>af*}7WusGF(lP4GtstIiE$@EcRr2j|?_W<My^Lr@ID#A;sFsd{Lx1uWXOen}t?L6CFz}*sp+W|QQ}Ll<9TOe=*&re5s@zQq3cYakqwBizTik9e9F&ZS?pQ0gQfJo<UrgM|yaThBjEjkpUWG3?;?-)lm^S&oDIL!4H64(4RIOuv#e6*uyJtL=%>l8qX6>{8BE-ZCnbS(5m*_+}E<?Mzr{62Wq+m9xM^&%en3}2k%9`j*Wn(3ox|k17-Ee-L?YSn;U`#{3-RJEHQ#K6Ude^zqyI$+04W^GTIT*dirti(ehKFr#R;}D$Q);VoFt>f`+^K69q>|oF*L6HCWZmU$_b5^c_gnldX|MGc_xo^7HTv^xqp`7<N6v4q4dJ*(MZ}~K2ej28I^buTZXcftKB4zhn0GhvhJI+~fa$g7vYz(h?rNttcwr+d)~vr*kof#m1naD+A#>`|MRlJXm|C%igD-9SQbo|5qB|-A6#+5}ntLdCIF1AoEVzDkV_TPcxuJBumFV&E+LKyO^(dao<H=w?WI$HWQaKe0%&()siL~sl*+bi7=T*7m%nbH*-ORI0>X)fm7MAZ}Bv)TYX2FF-gGU1o2M-AgOdb*m64tyAhU#5_fFw12#TUX+5fv$?3FQPSn2ddxo6ZQKDg_g#xK5JO8XL#clX&0*lx}y=(lJkw(%_uAgdN0bG$0QqoT%7(4EHgOh`Wo!xJcl^vw%t8-1AI0@)2kDg;brw%exnQM2SQcT9HHF6G!O&qQyzc2_r*|QA7K@AccIQligo%u{tTX;=@903_$USX#e)-CqXXhF_J*(_cwt&V!P1P{F_|G<k_@c7*@Bc^qjdkxPcUw%4!c)+Db&URom5Dq2ZbEaR3Qb?0iln{F}%QWy@@w9RKlGH)^DtZ>c`8Ej1l6m8!3<Ps=tKO~a+~{-Twh$tU4t#K5217?~RFqAEtY8Y4Q<h$S_i7nTg8DM6G;2AhOHQo@?*sFW3|x|S6XC<p-4KmZsRl*!~Fc{mtnc^v0^<blc+OHTx}P%RBMD9$kBz!-vo0RaFB00?m1l((Ux8owya1Xa-2z4zzh%y@T!@4#+<HOWMFS%Z?~j|5cGuhO4+l#qIz<mf}9GBRkP*9C^AWWF<w<EN4xGxWsR{*XUmSN3*9UV2w*dKjtn6y}X4d0OL{<*~N;F*Uf~<?LGb0VEB$rMn+MNe+d^h7iDw*Z0?zoK+wewemkeEhINZqve%h|2qne!Y>9WM9|z+&r8|n`nYhQnc50VKLKM)MK^7&OK_%YG)SpoTMGeEHl8Vchg=Z3)J+|@%pNTI;TmBQzzGyiRFCx4_!Z#+=8msI>A+riTePPjNstPo#?zl7gO#}dHvm|aqMK&)QvVbnByTv*D0zl&>}%M$c+TaZz;z1<58bDk$X4pK9PNo@ngJdY*j-L;<fyBuJJ(eOzjVs}nG+%)0n(a2BXtSf{d_yFSbO?|8UJADT^PZ}F6%C2(GVRdQI(4{N`diCxNvTR4bZOFhTN!(d4#$Ysy^Bz-~*eX!Y2!1O%?8|HR~<!Q>(4rc3u)^dJi(G4K!uIS{8C})S#12mhLCE$Y9y>9k_-XpG)gVJ<^a1zCXFqO4le=b+d0F>%+~*7F<yFqjq70aE|n!I{yL<G9PxvvQtXP?_Q#;fFHS2kv$zHL#|ZWw)XFl+jI@w-7uSC^E1)!sefY6C)DoJ6db(R@Wf4$T2&Ks0|Ac~6MGL!q+PG8bz|h0T{r`#b=q)LXNVrz#=kA=C#;<6owxsfr&@r>hC2z1h9Sq<5G;At*`Q8z4dW1iJYy3K_rOghUu$2|3W$SY!KaT3E9Mlf{wwe|+;6`}nng_|KJqhn0#SLf^q0DnNKT09=s=pC=HosPGC?tGGUPsnG+!}r=+mbUAFNXPEQE@O!gj_df28<&ecGY5jbT)^ydT_H-Ngu?D$t^2eGziniX!K4_S@(%TuM~OoTx7^Nkb^OV^ZAtO(dJ@02z0dDT&=y%ZX0b51k+OeQfWmN--O0$Crx`hyjaBy7M+$Q3yK1krTp@WvWPZE_7<R>BEm{k!`;3AmLsbg;;;%P9Wm51e)fT2Cu^X$XzHTJ*5QQCS8ow7)W@XAMLSJXMt`d%LGn7QF^ILs_<K*=LAeum6&`@002V>5azSkBtZar9vG!N?F`}u%zt;TDb-@d9%g{t_ck2~Z%W70$tPpOqxUV4PDO}-lsy()5%Vx($7U0I0qQrd`j}>s6@gebnud67PylXt_d3iPeFe-jAtccKYtYQ%|CGY^E$om#T)_+#*IuybUdiuPzPPUm?Ro+ESU_Q2QE#%^&iVslq)_O^!@NntZpooH99wE*X91-hEQj60i+Ya76xF-%#<Ng5H>MP&oFOe~H)6+Zu~^9LvMV^|&SQsNnkWFRw{QBqkwU`fSnn#EB<Y-a1?Kn7g%o7c>irA};=&C%l1|6+^=Bfm?)I-{6&TogT<!_c9dxU%!bdslf~dO=*bK#HN6}PU-fHsOg9Sn!BSDl47|%Zn4f8*ccOpe7@uP$ZgeCW9+HsPR$>;S-rwNEG%9?TwBqSDU*TCVSwtlj|%s?Z6du}}!WJOZIx3n(%G{{N(aNm&=v(rt9C}bouWa-@=fwZq4lLE0Bt8?_t57i^uGpR~v9LYep1ZA*^h8||o*V4xJA<-K~H(>_Qzh|I=!U1902bo%I5BWU_VjPXRV{AB!9{eCOdxH&cTRVJajMNymEI}33#hBT2Xn=nW7$pQOEd18%Qk|N~OjRyhe^l@cGkr?N;HH!jye9>41$PoW0~oUkF;Zi0b+4E?yLMUp{h92xL#1BXx(Z_d&^+meQHJUJLZj$7>>cbO+2B)AqduqBUeUBn(mYL@Hojq0$#9MlTb7_i;ki8$QS0Cto6d_?PqhP&B9`eM-c`XE_yGY}40unygH8e#6_Gt7{+(Xb562o(wl~Qk^Jy(I=Y`yS7!<6#LFKxqrldHzpf3zK3kg)MW2T+!<TY|%Beq_Khq1%ML-c^1wX&CPole262Ke2)?BRoCLd4UtXc~GxD~ze-C<v3g=GF61-Wg<=kpx&XF^DZRzaWRgMwW@S4hYpu0XpNlT5L07QTF@fsVd1Z-hf#{m;^$G)|ga&knE3y)D%Kb?v^3%T~v;_G#}9e@wz8>-*rzw%}HGpT{!AxhDuz^g4o7XWYrEsj>^py9Er}SMh}er{`keAr20|uaH#f>4AzdI^`69EPxC&cWJ^ZVlCjuAjLpu)+9k>)L{SZstDR<R)Y*`JIqJ9ivl}3NEy_br1UuiXBmiky?aTa@Rh^#=EGF75vbh46L*r<IJ9P~L4md#`@_&}{CA^*x!;lzs$=*g>6LtRN`*Uo?lD4*6io$+D2J9AIJhHl&*L?Y^!Ge|&_$)@9>hMJY;Xf{Xw8+wy&W4Wqj)ZORmfg*r_k*c)E!yYOu^0Y9u_O5}RLsbL`6KD{Z2{C?dkq4Qb-+ydC{`tEawa|U2yLFA(0Nw@7BXSTY8!Ob{j}z;MkPA+;?cUbVFM}Cb4UftIZEf>8t6zqK?}b(F3uK=2lE*=W%^DfI|MkfCUM9Y#_Zug+_h&EngNUAmWK<o{`EZ?(1nD-J4LdZR4J2cSwK!K{yXMEVJ2{HECfw5wZKs86-4xqKHC&J%q*eVtV7SBw|5uyvt-APxOT3>5vHS|3N4P`Pi+v@XK7VSx7fd4;;d}1EL!H$`hHmIAMR4}`p!Q=jg?`p_7$wRY(t{NYfgPSCN~p>{*O?APg2pasWmpuomvZ8G^LvL=o{99d@zO_okhTY*60tuZT`{^H&u}TNwE!16Q3w%eXMDz<by&+pRnOczL?}P>D|L)i)ey%ih&>SQ(Il~j*&sDzd8)iW28nlNeTe>Wz6)s=1GkgZ+4J2oVhmGp>C{vPyoQA3f!EO#@#XHEf;0i2=;iWh=EJb9X)xOj)fvH(lz4?0wE7Ifs|@5B7+)};QCgQH`ng2*04_9`J7Zp{v@!HgKq~_VF7uT^H~1~%dJ?#y+5>B9|=&8F7Pf(j9bYY)lVMN49h?UWnEb69zH7d14Us~9;zHU$+)j$0R$zW11w2r6-xh4mTCc!Iy81Kw$xDDuFG*XhCO$dc=-;~tZPc@iOg*u_bPnd(S7FQEaKtneZ+E&Up{$U53G2CP#uk~t##dpZEwt9EFTbX61fjH08mCj`BUtZPO@22QY2?0D+-@ORGu{!Yb_kt@h$9n!hYn%7SYbPaWhh;4(#glLJo4?OdkaM#9H_8<Neu0u<9ILw8x}K+&~v)rirY9ddluh6O`VIB=^ytR?PDC51^il=^12x#HZ2@K#}e|dj3VOagezMdxh&|CV0|X@8EtU^Qq@A7U<%+17p%!(?OAT&;)9Ona_7}B7I+{t1>P+Ma<C_#yq8kEtpdPlnOUizR6Ull+vYbg=&AA$ToVP!BBFd2g16^$~?f;8smHbBJ_cLpI@UZ3n>Fes=TYX8$?^$?5kyl{TO(M^$XL?wpr-o8d|UvHWCGhPb^2{o!@dQnuD7@s=9m$<zg;3Z;rgSit)6P8!1e_E*V+_d?SKLOs3}=pf5YBW2@TqKz`E<)1#zIOS=P(r!SkXR#4utQxn3;6@4j|@IXlaQlKJ2^m_t^&|)D5u5tfL;NKQZmxA2ZJ}m_1T^MxHKKmc6aDq~(&;>_SvJODs9gwj60WoO*7{=uJ!PQhf$2Xpaw`Cn!Mh)0d+zdf@1#F<l5823NXfEb3PK_GD8w0U5W--eR6wm0CJEHTGZp9q&aL@L~)Pnj#=8Uai(X+{UJi~`~?*tMn9StZ^nkS4Af;O{zH0U>&Wnw<SDEPhYcCeF7H5`Eax$H;33=|#j!L0bT>f6f!LJ$#DDmFA-33cz<ZabJ4qB*@Y$#vbRgUSC@ZsGtxda$suq6O^!=zirHHZUp*CvstJ!5&1$u(x@~t9iMa;{z?Md~;u6#BBIC-eUhV?@+V^z<(0CpkLYywq~4&`bX00J)B8bp<;@8p(#!>(b=Ojw$5pst6b>JnBy%f#(0Wt&-=D6NUPipK>mi+89@Ri2wZj#>}xpy;!+k94+2nIp&$J4oX+RPIkj?DdcyKJs0<QeUeSA|<XF?d_<554J;}CX){L7)&wT&*-^Hvcj7pB~A!r|1=*SrU%aeRb039cG4(aB+*^RMCMkbSH-U0bLjeryUM*jmIQks>>acE|Gsw)nWe-<7zk1vd=?vmkRk!a-{N+Y;d5ahXMa9|c!Kx22v;)+hvA;-hpG4_Ec7BWx`lpYNZ4x&){80^w~5wd#|fUcOD_<bgRO7dK}RAOe$8=}r-JW>=uOiGBzp&^7aq`{<GTViuEmxt|z-u*sea2&IG+)&_BW6Tt_$K#H4c&DYEArEHc6az>DV;c9&XT{TY3|Z$X{r0QF>f;Wi4khqZ^}SwI^0IQ{t#=V&Cf4m5XGOsL0#l=c>8`$ADzpe}G^!{@#{I_{pg_yb)rc<3Vq{^(_}~&`mZ3BuDkQTmOjn<;%YXYB<l^H4300J;U%~?)TCI!1O?^pXIUM<|91sUp63^)2WbefYLbP0L+(O<bXTXeTG194=5*8GT-|MmZa|{C~5f&$0v1u5pd28#dIbn<F8cUMo5>W^6aRbVYv1YR-17zD{Ej3O%^IaSRs%q4_z%u%H8lbWLjL_&b5Y<yRmT~&Y3oII}sRE&1=6*n|jSKM@H}SOTYUp}7jr4*Ic9IIBr4vQ=AV9KS-$LaPhahP7koZB&ar^HqsexAg#kpr;g9c37HF`O;b3rvaObJgyK0NMb4l!WexN*)!R`9<24Xz5V94FQFP{Ckq1_@Vo?IU210}dmYG<jpX$tvBaj&lUqFkE$veBVGwak}Bjr8F!9tF{r;0ko^L6t@F`oVu9OyV)SGr_JhmzonPUv8j0@+yqPFt7Twl_acB@^9|;&#UFH2yc9s4{!eDwon^ZrrTKohAV%Dh5iPzS-sBx*okKO$Ta!=@NyU2o$K|1j4sE<hUc9^d8K2frR&!^xAF-ZB16=xmyT;Jr+wGh@o@svbX5)T{v-LwGj*#vRdNOJcSBHAEHsDS!x{stc$_n~kLMI}WSW3kjDo&1BK*-8+LTA?2;cywg$NNj_?{M`$V5_Ak3E0T66nF3oo0MK^-u0b9Lgs&Q&2@w1Fj|cmq1|<xH|mh^gAx{jdTIl`Mcd4#zLOVPZSaB<<wYBG;z(c%J$#8R3b3sU@wj!wCf@Hp$f^$6OAu8;`wyZk4+?$R*g9P31rpTooZ`A369}_?f^3`7E;^kJ^7iibbz}A&4+_RL&ny|BgYgyTX-|2BM?hmH4U$d!xpWHI@0S23vMcf-3<EYfLCXV-m*%n7fvOvkxB}TN<c%c;1PW!#P1I%1A)AJS`@9+!r27(9btr=R^DvmW*}?&;?S_L&!X$VsbZ!huXe_EPWJBgeG)Sb}dBG9tr2Lh~l1I4#X*ZdL?!ZedzR!q^o7UTT|E8>4Ed*w9;%De_20b)OvHw70`OH&%gdvK_f|kB!f0WRS<_E$35U(=<K0Gm|K`vXjipYmF!tiD*d8-%Ep2p?}^!!&8NOIvw6C(B2aq^~NF0L$ik2-J{&E_YG*ixjP?h{7=k_g`<D$x*Q(xIpC{z~m(H|N-U6JQTyv3%=fI}EvjbD+!%t~i2TQ&gqQsnG-1wp7;sQSKhmMvVca8FSpvJ_nxYH8^Z{YvajQ>0t#4^I%-3yE&!V@K6CId5u5oQA2JKF?tFyx@CqmpSuh-0y2W}6cVQmghBN$Z7u<>ha%j;{3PkSOLyEy>)9|bdZ#kLYseiLcIgRNv;Ez1)USIBUJ=u&*hzhpxUJ%xsTX%wp;)|-jUqP(S#!ltqK`XZn}AGsdTsSZ0MSEY5$T_<6(s8_`}Y`soA>(Duc0I5g)q_%LruEvcKPUe+AV?REhgbRBEc%Es^&jjX}zOujbMinuphC934VZLx@kpGu$M~-;lwd?(2G-?WivvHnMh3thVpEw4LO%~x~5i&gOhF<Kfp5U#N!jxP4n;P`t9$eB$P5Ca+l_0aKhkHOOf=ay{1tml9Vx8ux<|?T|?4bz~N!t?)T`EZeWnt&#=#Ok`*<%2v}3eyL>RzlOzCu|75Q^!Zr`A4SD^#Apn_p*g(9(7)6_oWyxImLP^WbYZZ~lp2?sopYkKpQO}757-rHU*u>qiVV5^Z@K82`6S$A1!*%I38(O}51Oi@NiXUQ*_(bPnB{<p<i1$1sUiv33IE@#IBRM;_%{gfR`}>{$wi*HoSRh**J@OSRa&zjdTff8k0yB1fu9P{H>`L1=RK%LA{q$&qNyEFA2d?~y)f*ed&OteiEtUP}c9Tf;aU?<%X#fXfEd(fjRIEQ2t*K-wYMfrDsj1FFOMJGJBe`l496&ADqa<$Y0}o`~+MMKV>2qvBJ!PWUsi#{DtU6z&ct4}2e}RK}FHVacmp{=wk2i^LBk9EaGhm7YcquqfNTJqf48>e=(0%$^y(IR?Xv)d}Py#%lroEAHnp510@*5GDzl)Uh?GR>FmRHgb(|NG&H&1JC6SB9PiUa)Es2so+QasIRs3W;mH+Cz#Y{_zFN^sR<W)6{L{`K9+(ya1DDY-CqaHN!To-!F=04_4b@&&`Od->qa>~0|aMxvEBUsDnu?n!ghSU4vgoC?v-E_ER|h$9IMCDgIvbYWe|PqE^UAM7?NVB=)G_)Joe#ZyYQ_kTV9@)jpP@;n47aCS6I0r}86l%;gk-d9&-4K8>Ywa%(kiv$>am-P#pA7~4#gIm8-6l^EQ1|aEK?g)95ZLg?{{LG<k274-dnd-VixujOnIN~t87GSuq`dq@SmquAsy0+ABT1u{m2t9(=nmGS8Tw||!Ms=BMaYUz@#SyYnz!g5L5Oc;x{$Mjd1{fT|v^Nt*k??^0lND8NrZ3s9B;~@&_i|jTJ~H90Rt4;1tpMm%KgrG{<ot>z&VuwQcqSEvCGP!9_ldCUj^zZB&g|<048VT?Fn<8s=r9Rrj_3z~W`$I_3}oZHKm!z|0H%x_v8_07Iy6r>1CBm(bwZWZt#e9a_gj@V{}J?F*qmAx1Zh7Ic@594O7QP;&QQ8olmH2a+xxtW$nzx1ZNUYOGA?;~<a>(_0C8=<`j4P>`TQs+MgSO7RVdhaY;UgZmq9|Qj&oXRO!}LLZF)+KTegorQ~~k*NQzqMJIt5Fq{Q%<&g+r2?oJd!_0tM^lY7re5Yth{2V8-63S}Jjw0#Cy0c>!qR)r;!M$Jx{hEwGd;d!KT9Bcg$a}vbc(xeDsq%24Nuai@4pCXnVNJN7B8VVW;LYzyupx)7D%a34F7Q~qV<gp3;^2TKCB&Vaqfjk`na7ICK#pChDa$#b~yy!lJaaLJoQDSaI^V}vnW-WE<iBQRo*VJD!n$l5v{t}+^91ggK`m-O>>`EzF9QO&Uctu1LtzEuNdkAmz-JLgp4gwQYFjahd|0>O3>=EkY4}U%s(;Na)Nl+9TZ3))Y><qs=R~aJ{CeI>fmz-@be8R1u3<PQIfVM2^aYph~Wv{)9K5BCom*j*+V@a5U>-B~p>SC+2S@YG0)y=eBf147Rk?AP*fm1oo<aJ02IofLgvs6-j3k(*GML3-{4105+qS0sxp=sn6B(%0P+X=d8_iAWyyDK8DJ%ZR5L3WDJlO~Yh<P?{NKqq~~I=Oq=_wu7^oK|7r6OTRbif+D)K(QJ|snAAb;MNq?B~c?~My#q!bN%*gBLDtEH@?7Fkr4d-BRZrg^<o`>;ltH`m8NX7T3yU2v>G{x?YV#sd|wxXvPAJW{0aL*g_b<luu|9~Bsq-d+#=Za3>Sl)1P*}kY>7dEK#UFzqBB#RC@R`sUhU>=Fa(lT$kKev(6!kPHn)0Ru&Tc@0AB6Mz_+8a>|Q8tDAI?pymNiq-Yc24MN}IBr?5R_1Fp7-KwJ&nB;W#ertPJ%*rmuOCA<ib$QSb)Ilm#87CfwPq|5%Ppb`9(ZArX!dbYF259TlkS1q^vaK*4miJAknBhmiNW`z0%`ouDyXLmszo?o8i>l_{)q|rfJA>e~qQr5~KKhG|~p(!nPz!uXbQ8u2oxZ9O?tLvJ|Sjv+GJZBLYv&gjys8|iX$hfhxOc=;02Rtur8+*SPuf^EGOH6I}P>6zVPTjqu(U)^&(XW=tmJHfGA}GUrg6o^zw8=TMS+fMk-`j?0mgw#c%I&ZuRF)5m0?J43q6fSJ4kS#?-ygBHi{2lJ=qZ-3H?hmcpJAcKI;Y))5-lJSIMzU*Ra|r<Oih<&#GohZbC_gN8iu}UO0)>lC6(tI5bz~F4g{O%+P2|b9WsKrWf7yPxq5=+BYym@F*o<{2;{nGBm1qdu8mxI$CHDnS&ZRo9MlUvX9#Xu`)sTB8069R@q9vRgZMH$16xkSg$|6dg7wDVyKRoBc5EevG-J;07xgdkn4ShQ<4%*1l5_B6K`qC=`SwDV+V_s~NX-hFx3#=br-<(cu8>Tqj*{OM;1vX-33_FuvNsf+i?;wz)~0_@Sx+qFZq5~4Wpp<L0?p{q4ep^B68PCBj7a`eQ=3>9ZDn~fF7(o)k%14-F*v$Ktaz02za~FPPho~Xj@2Vmfkw@nW+j70$+Ct7a0iLU)y#H?kddM8T#L6{4u;V47^5B531*L7?)xGPOE}I^cx;r`|91kc1_>Ha55Q5-C}HYp61rQZYo`lq)$Y2tDi!{uVA3MTMW^TN#-L*|kynXU;YA&?Zx=J9cx5RhQ*M-DdMnALgIR2J6RXFZOK@<VM_gYC1;xq<Z~8Z8A~iYKX`X0ZP4@(=HAAd?KxTt}pY)KHGC9hOsMKahBCJPdbO#{00yy}2D=+vba`=)RWpr}_CvR2wW*pH1Q)h72<4Q1ML%v7v{#ci3V5@kdnK39Ra1ay0a^f-4^SG(zvk9qiKgsDh60eyCDmX6c-^-eafn^UOk6SLisQ|Q$;PwEa-pw!PO<Q`S37)Xw^-%~5xeJ`G^;;jC8A4;jZ@DGl61Der1QOfAIGjBdq%fp;?iELZ>>SCJ`{rmB=B#3gt4dNzm58Qe%8|q$rxy9LOAyG;AIy>^YR>SWsKAk{cb|QDAP_R~e4DtBzJ5h152ahrYe1;yX^IhHi-K<=CmesvY<+%O<l`#z>+zQh&|F$b;B$V_%r&{|zq0yy9yWuKdB{|`DA|R~n%da<Wn^feiK&et;%aLis}qhyao8dkTQ&(+CZVi=IcG4DIbE@lM%tGQ3SH<oxnuHd$jDuU!w{_#+>~H$Y-<gD4d``_{X`D&pOxz6-X=)@uxLP#R4U`23f+quYJ(ke9s9M3@P!aOP=d>Rjo!hh+*<;?g$a^|V)+Ze-ZwlDu=l=MKxD}m_k}hU-Xt0XgvOZNTj^pNyN=`V=2Dc4RU6y<WZC)=q?DJG<~ktVnL+7@Uqt?QdL;S!u_UHJl%Bn-jNCrB7dqmv>!G<s4T)xW>ma*KO|!Z)nx#XMtx2`E47U&I{T%2N<^s7^+g5q|ByFaC6K~Gshk!WadIk2%gzp$-8JkQv#9$DM;WdTCsg$NmM2uOh=q`F!68*ulSkxcOif4@)m*`~EHI?lnY_S>(8{W~V;H1MDW=@4hiy&m>R7IK*YykuWcS~Kz_5P{Ly@5&=cQxT$3YTPc0_*rQs%D3VqeDN{N~D;id9KCC(AMcQVk=Hrkr*Elfj>5;wXb|!i3WJkl+;(VU1EN;W?WoOt!FwYp5JO*B<U6wZDR1kjigP>1TtxR)po1P;wHa8vhfW??%#LtIofhuERJpcYZC1os;OsmQN4Uzq9EOFVUf#(1kyh*fb0oFu?O<@6{v~M*%<}gPrza)gnd*3<%QyE3z)pgBI(<8ymnH7nBC`x@;9Oo)kB!qQ<7?Rb@iiUYF&{wu5=*<@o;eUdC<c1nHtVnN7#i30rWvnL?`(`N+s4cLK*^Y4E}3It(GXB)CcglIUZ3<QGn)&E4t|%`MjSD1Ti^fR#cEFJtlVAPYx{$`;n(I{*E+^<*Jl8Rdu$6;~q!G#%iTg&3H0#4wz%#@yJDG0!d5c8BHAL{9M5o(Zm2iZ*%k;ocVKwhyh79%fNega}lIn2!4UC1kRlL6^C+~G;Fx*q6kN@l(zE$i$d9%3q?BoD&iRKK+MUi{aYx8#`ZAV-B*Ea28T6MTlG5hs269Cp!s?7<%mIfHOb^0Ns{G$9>vkX39igO*s!H<;HyePIZDAE+U~!Wg#c`whdti?<%ObQnrQ&RAwxG<6~XMA!25np_B<ete)B8EoHt8Si;AOUx2kO(;5vrSB4|sWtDAjMtkbIjhvw#wyv7P+&5V}ThGW>T^F)N{6KZ*2bPTu$Y$f{Cnp=5wqt%D6tMyS=UWDPA=`gsUCC)GJg4tpFvHnm;aCeYRvVm$|m!1e)?PI|F*z(eG|B}H2CxZsFonl2TkZSAfZWn5a%M42gxiYjRZ^O()I=Kc0)c!jU=Ls6Q0;#o=)0tVV%{QF$`Ffy}RC|P2e{zL_NL5rRG-wv0==O$JJh-OmrWrbXUvpGM&a_=hPoF)*E+C`DG>6GsG@iB5hj<R$mDkV_&4#t(lu|DgWb7;a-W8pYNPHj#ovBt7icEJdDv=Ytx7<M0V+cebP4va?eUi41@&RbGM8Z`lk`fCrTY4aDZ$EFeWP!N-{Gt84CuTSN_blZZx0b$Qt;OyX9NGplzT0YM!jdDgtx}L>3qr51+WVLjn*Jzzh%G~_f)&%#&i$WbC%(u94hAr?eeG^e#a5#$bx7S}BoMtT?hMQYY1eSoMG4ojsN1fxM0eN0iW+p=mBYq{BDwp~4S}&kc@g_16tnstr=eXtnat|TIjO+{qdNC87-^80q|P2s<(+sC(S>xa8zW*l1kbge{of-$2h{vx#Cb9(GEdSYbcTJ9g|ZVCVKy}Bv4*3)DNFE^0rQ;7+c*CgJfY1`>45zdN-ejk{4{acM_#&JVXB><kD>t~$OFPYYC?PpI+nz4lEC`&<0&&kj_oupZ0pWy;km+c7a0qOBCG@Wr#SLl3^zPEkn-DY76W?7(jF{URN8sSK%(RzVWDHERE=zC+g@K3qt!qzK_!|kM=B086U<k5%-X^<u+TC{rR<wE6HA}en%fN?;$SmDAgX*j@k}&Eozh+4s=O*Q_<4#ZqNe9(x<wP6Ey7lEX_bfs-Nwbbx3lA=4gXGhHv;HL45b_a4UL&}-1J(B5CP(GKcD}swS%yAwu23SPNH*2GK2EMisD#4zT89Ma?WbdWd84f*?INjoSO0ZUD5Ec^0bZ0R3^z+z7lfc6q!aZ6o5h0MS|wlJZg)gDVFeh-^bq$d&G;8sL=Al!gu%T;jMRCVC3Ac7H^FKkO}P&N@CnkSL{S*)B)-m;QQ1%QKuk{0KngWqk>&rfTv=Nr-@Tw?X7Dms!Afi?uz>V7}_!WJpv)wyek!aC`k;0#s4r6QJWS>3zP3|SMKpbd)k}At>0$ITd9bCea>}?)JLA*Kie<g^_6`oH~a)8Z93&bBc5%w@65LxhP_`zVDKi4ixtozTvGE5OgM&#X?J1Usfmj|s`XE6&7_2x(&iKIvB>K1F1!RsfJF{{v@CnUvXUoutzx7kmHUYyk&kHr%eM^x`QhN<B<ey3r(HdM`ZuH0f!bUt-P_FR!2O>aX4l}diZLqzn7w>Va?2QRiL`7Y22xBq55x1h5AL=e^gmSiAwJip22i^Bu&~mvG{SCStf4U7^o4-JbWT^e9(}h_yE?#nm$qUPC@n9j{}U}FGsw{lz{TL+uNT<jzd<gdjhK4K{f6a__#0rTsq_qo?b$UGjQ`Q^h-|o5#3SZ24mDuF*|I=B!Mw>>X)rFh$m9o9JR8hR_F<w+;Nb@R*)iw>b(xJDgcBjuYee#m1O7&2+la+w6qqDP&6kh)=L<)lQN=DS6`JIzXLB=KK)v=A?P0Tzl_jLi(igwxe!NcuIeoEwarg1pOMN<q3*6<@R*0JI=31tM)sTh%zGs?)m%|PCHff%fDCA->ntTSJZz9ri56jA!tr`F@c;BIfLl!6a_N)F8$$j#DQG(BzOCcw3ny9F8p<nxYSA+JNYt%<|SKVq2m5Gzv3q$BM$_yfGGEURlW&a<0XKbs-`dw|q=WJ;^ph(w{`i<<9fehBBGX7DK7)Jn<WY~k+aT9$s#0TK-6}=}AS2Y$|_VU(GT6vC)zk2zJMYOQ@afQ`@OL6uREoGOL!q99)*<K^|q5L>45S%{})U9Du=?{>KFMH2!Q6f>=O)vL!NCg7mCU2P_ceem|Yaci{0D|_dp&Qo9&PE21Q|A?iYN#cFL^mm_LiPPF*ABKETt(I5_a|gA|Ng<#H6>7%&7=-Mg8oLJ-}VJPzIM0^hg)t26aH<C=<lQ^&=#j2v##>c)l0~V4DP1vd1Bz~Md~UwlpLMebD9SiWhE;@`a+;fs_;TBUd*rnb6a@qq5Tl5<h-M6d=OT7@Ds%X5kj`2K<2SbkogFFW<HS889T3}Op_2!()G94_PhO6Yv`9d6_i`#7L+a!)KI0z4SX4hZe>K`Jzx;)oq#L2f6@?Jb<;q*sAH+=O|K9G>cUnfyXj8f+aS!<)UY^`B>LE0M;6`F^=p48I1r4C!EyvQ8)UZXCMd`MmJq@u6cnReJ>}6<&4+Xii3n01BwU-pVoiM)_&P~kGxs%2v)RSU8Eo`0eee1LZ(K(hcIHhs3gI&;;d)F=c96^j`974aFUA5{h#m)FF1(Gld2QnY*}LHqx@+BtaxdAd6R%+;L7W+7UPG-g^xwA3aXJD=uH-}nY3$V1o{z`u`s52WvR}_o#G)55s%-g!66YDTC$`v5oL-`25A_W~vgzFRTz%ugFUA-uS^^Glh=fpC{MpS{pf-8EYIWUnU5b<EQX3*gY%C1@<q#=?Yf2c&GcWo}*<i%2+8S&EjVdfVhE?U9JA2@|F@0-(D)~_Q;8&pCSvpAAu4MpWFo(J{t>Nl59QH24V>Kd58@6C*#Il0GUmu7rB~s>tzj`fbuA}ALhHG_Coy8{CvD0=DHJTZqMXh+N+909;qC_eQkQqmUa~dzDIbB%OSBv%2Sl-_Is}g_pK)Dhvy$qk8V1D$)$E)xPKj^Vy;oe7MiA4iw3kQ&Pd_}fOFq6wwAY}dN;|r+6ZTE*lNsP-&nAF+43XvGdLBS@GpAjIQa;t6?UsQ5O6rSO%2iZKr#my5a#>tjx6H9A$hA{D(zLjloT@SU&i#Z?;xb5w-&~?Z-B%DOLhVw;65o(jU71>MOmMPkuE}4$4_F{JJfxk?XDUrI>BmMo`<iRY9<*+0cbl0}8sqf{&s{uzY3HC-noj3x3n<LP2W=KFYDzZ=cUO{eVGr!1ZK@^GuL=7^ou=|0}bEXz80m7Y7q`wbAPy?dt;tL-Q%<}Hw@ZLs~Q&+~+<FS152g@m6K;~8w>-n$i46e`V$w>R4NQ#hi?DSFX#-~PoqB|9CAJh}R1S!1EVxPR0*+W$GC>^@{C>rFu4=e1;y}G4(x&hkEj=KGZ7*aFn^p}GTBl7q)?F6cZ8g|$^DJTWjEO16PX7C+pyKJFh*)CH8xC|pPCbewA&=l(veql?+iUcC_j>sp?|6-s?^?H?b)fQL408(VE(DOZ?%@SH^1;tTjgFt_{MF`$l*}YE5(!OazGN`E#H*Z(ON&<LV&|Xw76*7W{Dh9>*P(mM7d$Wx`vSt8cL>j0rGAv+IL8ax))QUdXs0dFc{X_0|DdGG2JW2T}*nkYeqJH`V1sjyMsz-T!dG6Z~l~A9%7*mPnHTg0yRNVIPL`+dH2~OLrx&r4(o!g9VTtz(uk90uIKA>s^hBl+lH}D!uDAbA32|!OMHQ1(>0twKlUC|;x0iO90fIV9ee8P&Z3fhg2oB@;Y-T#=Wvk`m2lVW2D_050=8FwRWd-a1NM1y*C+BnX2iC!N~ZaSFXLOY+ISA;OuVE|_??+l4`IrX{#Nv3S+_)uA=(_e{ZbC}u;?AVpyT97uu%<z##D}p32PlKPGl2ZvYOMUqS)bwlS0@=Md;YYHxa;`CIu}m^n|1z>1q?ckP!A`<hosi5N3YVRNl=17_g9b-%P3<#8No<^p;M6;}Jye>8D+85;Lxj@$Gp0T`NH=E8)!;n~e)$b%6xm2+CiG~Q=wH+70<wM)!odkzGm!!5Y%Ejn+-=x{kWuoD2WCU)H?sv6{*IT-r~(WUtQ=?SrQ#h51_XTxwfznT&!ucYUJ?WSs;l26lXU-ozm`?mjoc9Gm=)dK|9V-F=zY{@HkCF5W(|l<E3Vm`YZVb-00@5#u=#?08v@cySTFPl?!q57!&FpyTTnOvPS7V9m-Kmak%SP*Q^P%$u)%j&9^1b}m*qa^TwjNPn`;E84AgmS7}A(a6efNE{1=kmMb{;M8}tI8KU{QBeUvr}QCi{SUf}kn;qoL3j_1FBXRO2lPz_I)aF1bh9a0aLH40M9!Ix0y$B7jCd6$`SSR#W0WqceDYjeb~oMF#3H6RIH`WG5yLxL^yWefJNyx9w=sl`fRtmkIgQukRky?Zaa1~&T?GR~SxoeN&7rX|S<6<~>)Nra<l!)~dOl}3tj>Vm2v`@%{spOFmjiyp;wQfOHIeuj(x7hYt;IzoXaJErzUh4?D(Q1PK?rv+<*72I}wL^#^|0+^T^J*_qe#46o9VAs_sLtfjT)t72T$#-<aphm0YM=ful#1rh0dJm5>#QcDcF+^6oV$1v`yZ@#x@xmEtBSJ=~DQ{32U01B(pNHYnl;fF#QHW>C_NRcvc1yR7F6($8i-7~n<H5&$^nO6%XQ2@r_&q<7$OShb-UOY=fh!A9i7vF9Dwd;ySG_Y`C*e}{*FZqg5hFCvAo-H&6@NkzWW_fRDH=sJYg~hxc$CzNp+U?&4jRE8If0%fG4#(l`bX0>Jq72+%o63Mq!rWTM6q4@&hEy6Pcp%<mH*>of?WBk`W7<-aAJ6rjR0z+>$U=q+3C3+O?-7jiyz#{<HM8Feca|pPxag3iEfh9hh1<wuO%a+YP)X6+5ZocZFSsrqF($pCvfiWym;Bk`;29k)v}#DWH{)_FsWq_n1xvsKkGPUHX{f|f1SakOS`&5)kb%vM*})EWUSoo<yl5U;Pg&AKVOs!)0!4=c?%R+`JGz`<+Id;s7VP6jheq5!)P8qhvHg!w_*~Qdqcxxf$w=jyH?Hv42N1cqoLj`#Cuz!eRi!L7@#&=avMfHLv#y84=aY4f)`nM^yi8nc{iW)qlq|&!o(ZUGcE)6%M|~)up;;zTa-IC@c?T#w2=vc@m1GPT=g3IPM8vp9`FDs7w7`8t8WbCpPQLE01ztpdc%*%xCvTi14I%WC}qM7->`|xkrHp<3@b9p(gV3uEEgEUh<leRh;B%$!QO{B7?hwVI$VX6*bH%WhokXW(&QZ?JMUDOYJ_#3&^-BW6j^GJBo?<v`D=5ds@~E)EWMytm1pGXH!Kf8T%7`H7I_7>@o6(8E5LMIze@m^&<@5KJ>6fzzya(={+&nSIJ$WE3@#K@5q3fiOt)l`F|^TP+hj3JK&??57Jzb~Db(pP?auKUb5UR{75~=ghW_S=l%J!0rc%zipEezI;TFj~t1HaF<`Eu_1kSA`c79o=mmxSZf*4Pu$)`MivI2P!zd@*Dfzw>8a07@T8BqG1*#SwvOx{xXafFbUvPPJV*1%(R9=dCdRW1nK)Nx#Te<YxLFEQq_<uVNML%Pkyr<asonfR8?glN)=<?@b;@&H!9ImvOr5i<~M#B@K$DX<RAt}0#cT&oUvRdi9AWG*grH2e&}tTlZ{7*C-K&qyf5_b|_JT2V;mgG_T%UTKe8f%OPAsdD@zN9yFcHdS?0KM+=6Apyd{HnhNTe%Kg=JPc-1#%AlTfMSENVPfy-td08sSLGhoLou7lIK!=0Zim8Ah=xlHTf6w$axOecz1scS2sCCOCP#z`C~*JtSw`lt4C@aIO$GIb7={B5Kny|y2bWy@8qhfS@~BtN0Ek&_Gl0xS-DT_ct<F)vh0X|M4R88wi8<w$U=9QUp;j-VZK)tO(2n&YCXgJ07>ETaCArvXhR}NBmH*Ho^9n~dZus<(KF;v-MYjC+;A_6zY1p=}=30>xXlq+%d;^?oLGiZd(pdmJq@>dkY0H`OQVtYCci9#m)-Y2`tk=kT0FENKuW?|E-U@B^9|BWz3j^<}S7D2lo$aUzw=lXO8KkE#B$mvCWFA$|ofX?b1q1r>@XY8zPW>3e7%3c!aD5_K1}-wrcu5TssKN9ADI(dXfs3_ZsH}o0o~a?TlMEc7YM!13b4sN)8mlP=bM1v?oEMZ$JKCns=X2CJwzt#{#JGWfVP9C7%>DjzWs`V-zBX_@cxe^X{FcwWXYyROpEIDUYaet!cM@W}iv|R5hKd>(f1Ed9V0FTlqcqUCg?XG$8<D?JmhnsU{A><Z1Xkq9a@<2`K}9VyZfm3k-90he5L=!L%&7wne|AIsGl&$?D2YSo;$a;MY)<%dT~y|Bp06(Y5cotF)#bU0W)+5-sc<0P?6zZ$NM)iC4S`hM^-7hHiL`6#lf?y9hFGwO74VceEf}Kw<A9>SI>8|9{))rSa3bi5FpvC-_0Ck0<PS@a5~EES$nOoJ%@2wWoa^?AHqPg-^c24ivbJim3hzh)%_>#G)vq3475>2G-VRtIt%40$j1lO)ulZaoU|>cD(yzmwwK}mqP7G{(F93*0!I1jp?_6^qzLaZR62pq+bV*wVrWJexSV@Vzyw**I@aPr1EuM9zDJy;gN6uVr%H>0(&)?UbXo;z8y@U`$U2GJHyLHi_maY#C>Z}HXtuVY$b0rL^XFKwDO|u2TOQq%c(bzGvv^kiq0b@@FQ6rtW*qt6l)ASFd8%mpBSslx~E2zlV@^y#9P~R&&hlsZ}crO%pe64e^CdXmSKzr}@_>^owhU*Skp6RXFSYW@ypdDOW{tPqJW=91keCoYL5o}?Fi-MVBD1%N<Ho=k&Dzsqsv`N8uDYtAjlMK29vgqGH0A9dlzQMYG?4u`K_#@Sr9dYz4g4B_ZgATvO`f@LinkaK?6?No9VOE&qGOOhFs~-roah>INZH{?~nBPfHaheMMnS(5}d_J@wL8@~5s=AkH?&2mulGeJT*|@=zg=m5ibqE056eJKWX(iyHnchBBXN?vHQ)ctX@At<$r+>1bXr#rc``~oyh%ZV%2N~Dd$_rkYg%vS4@Cu|&(1Mb++G!L`>`TclXE9fL_<U{1gQ-Fu#?%KS7i$s*&Vnpj`7g<7A!zGyv79H5rMiZjF`G3=9&w@`thm6&&MSOEjT|$ukesg3I9?+!Y|Ncn4~UOWNF@cMX`>cnBT>)n=(_7Y9IU)Y=Z6xI6UYL{(R#ph-j|y@@P0#+`=*~c5Qlgi<F@b?_-sZxoVk(y<n}QU@h~KiRZc;p?&FzA_}v`my!?u{9SwV@2!Xi|Up`>eCVSxUvu94!KmgqO>W|6+z}{c;A45Cco;Tj~lk$KmbT1rn1)YO$WL^Rx$-pTpNJU;bZ3d=DV77$-IMMi@$7<tT_pbq~%OYK|YrYaUk3lp&re7d;`D>vs1dDAUl;rR>p@-W$xdDqe-E>P<!}jY}dBq=Rq43mPG|nhG^C<~}vzjbLi2Uwu^-BX*tH=9Vq|@&|u;>p3MdA5BMw15x9!pr;{Zhn}oM1--oFdjlOj394=C9)O-GppHzMJ50etJIB0p!7G$si?)85_rJUhv!CF;@HbJs`%F?7KM`cnK2kmd8wLx)LR8U}ruLNdSR}3>FR(dHvo0th^gj>cwD&NT84?Q~arK`8=#xiJ+jchC!5b0P97EWd;>Qk(Rdc9Ux!;cpRr1x{waD+#|VGgSbQ=-(FmGSL&;_s=r3X>}+R(KwuRr0Eg6<#PYYTX@Qem;q5=;7<fNR1QJKmC_&OxXv9r&tBU2fOLZ5hr>N@1p(K(N9YA>d>nC7$8V604x7S=!x;nXFQ|~p<S?6Fzs*uRtMVnA_a?H$C$qgjsrW-C25-KArePZ$a8M_+hQh|@;y>W4kMGBB|IONmLY2CcH*l{y}D8_mdP?wXBR=_QeF{<LFTj^ARz0mx)O{<XO!(-X@%!BC;uFh>cm+Kv_<6fpy@QttgicOAz&2$+J6NAhT3O$4SQCqK<*PWE&XLy2s=E)24idy%lqAF0iN%7RDu%AH<_ETEVF+@w4O9>tNuI-pqt<sC4;H-695JsO>qVDMyVc5)$UEK;ilO|d2te(G2qzl5aZs5FChul+#n&E$~^BJHWZjVb$);x@>T1~}Dd#e9Ado}rm?WbL_Bci2gNAC#>j8Vb$1zPC-ZIHV(*TleXa}pibHGPDo9%{F_ON)3Wa3+Hcei9!w3(p21_+2P_+9>X$eIj*IrU30;y`qDaM7_gC2JFwWtW@rA4uq+1XO$&=Rjw9@)61Dt_e$m|_vQUA;7K@rlVh9-_qyAZ)Fl&oXScYTT<{FG$}C3uQEru|!i+@C5b=CsL5j;rvDry8hKVkL+ukqrWo8MvurfR=N%Rv)TcDRXF7WJ!a3oVL3)`%avt=kYD4NrCdbd9cNAW<=O$972jqd+I7nM}AcBYdp@|0J!Bdcy%=|bR_ZtpO^<iJTjtJVfrBc-s$fnZTKDGZp0{<~g7U+|Yx{qdS{uTZyNUN04RwIMp|4R9cb(1%Gy`)}VC5>Piz7?K|24Oi?S<=8QF!ZJvfWMU@4<%7FPY=Sz16Dz(Ru#JZq550?Umy#M*kGYn1QqbI(w>I$jjx2^)1C~|s1#LA$7SdN1MpFdvb6x_s*SDB|kZs>0Vs-sq8FAAn!AT&E6iremt`+h%HflIZ40RIt$TctoYGuGVo<?XakIAO`z5w%I+`VpNRMV>D<6cw2VBva5n0M^br_bh;@QvA)j0^NbJqRBdy;RUwX*Lx~V;<hDkTu(CeJJSD98RwJ=fT6e;p8cg(^;2Ii-SP5+PAB4!UOf$Z0QA)vX}r}cPkKu5X*qZZ?SwY)YQ$M^KmOVpRQl?Zmsa;wMwU2geoy43g@}KJHKN3f?cI3Q?eH-dTy7mu`VNQVDzvsOl+HfXG!sN)Xu%mb^Vl10OGyDK&cpgYXR*G6kypN(bmcZhL8UA(I%~pJr2tXLdbk16L<CKLsw3IvfQkJgHxNj5-4H~?Hwsx!D9FanLu({mvfKpaCcAAXn0Sh0d}DAc2zid0^XS-)Q0DZwz6FLrzcA$7E`kOkn0|vr4Z+Af1Wm0Qo2+{8n%1!+jh7XGW(77+yodSSwc+3df*pM8u+4}vfGcoxUv+Dz>CjeTDf%@DZAZ4NTG%$em2})XVlc4_8ere1Q!gKr+Vv0caxhe0Bz3!6&{B-X||j4(VkOI_q*dW9XM(JtD<mlJ+Tk${d(hYRl+ScCOCQs_=!!4<cbo<vVJAQK!?oIN|<b%Xmf(nDuM(NOY_tc-Qn0e_gq&~4HV}qndq2%>a}g`wcjw1Tk6LN?{{>9rakO1ijK$>;g^CwKVdf{r_uans~t)#*`C|PZIswpxLVZJ?V1$OXDWgZOFf||oZq?esSk>&vgHQb{NY@E7aECbQ`uI`CChswbgdox@eqxxv^%XPo@K4nq4pe05$hyEbi_f>JFVYyi*}$M1T4hJ>!kDyP>=}nsaD*(&RR<@e9^-TYu*<=$d1>g-vbjaW$aE*ow$@{W5Q$|HT4;bX#RF3NygXm<d2T?-)?B_b^Is8y*UXaEw;95m!Xd>T-ogWc$)-#gX#oZGR%^c>(23!8z7`gNK+dk?3jP{m)t~RX#?d4E>1D6Rj}Y3ACRR4Y7OJ$^{GuXpB#T@)>V8}OQbT!Zn0Qc1%;MX69XkHLI^jq8I*zE109sHiAG6jCCgR&QgXu@vO%bAAw+!sz$*trr($SwjN?+<mFt1d+sT^)#)WXCm<kQb(Oa6zARg0vCA3>PT4HH}raS}^q4vzg0t`s}NkFl#e+potZClGf5~d9W@dH<Q;NTu$aZhQ13@_4^zD`wT4;~D(Vh1!79CIK^Qy`?gL(CPLU5AS+*fGfct548G!+<xg_~S8z-da8>mBxLYxkfaM5c(QB^t^hc!?O$(Vd=F}{X{OdTVLQ%$y(8HZHvo%p1`mt8*A3%O8ZF;8$^<(>eEDBa|sG^GLT3l5Evm6$KoBsG=B8cTM#ZGvF3Ebtk=u`>0uaB#Y`gu{+QtO2Gk!u3hq47Venak^><GrnHv}!Zd_?Vt4BRN!CZM{=u;sP_B;<(3OVGlbhg1rzOAkL{S2KzbqQe1(;5Sc3kaGIQ}2u*Mu4&wUKHo-&<x_sU)dV4-};#!2$XAOz;UmA6(~i@Xen*CqGkx}qFCJ~yr?+4=gFtw4FSY@oJ04Bbmy=qjOg2RUjU&i;7B6G;)GKJW6C=u;1p*JcS;cvPT7PflJsS~V>pFW(ayju2Gw+n++fqAwbnwKChgaVb6uqsC3k`=o;7ahB8t-{rg&Lv+Awi4Jg%#wzeEcB>bh;)m?^Jie=w(KJZLxH7@V|G4{%i5iC|gWganeuzGqc!;r#OnnJIr^7c=R5X`uU;vB?IaC5%iWuu8z0W~iPyFy^E@Dh~&AF1ufwF)<C3FXbq7>8LW<F6j$6B?b)k#fw(R*F*#v<`cB2`xEJ(03SPGCrg{glcXgou#nT_qtGhjOUs7bDw>AEwc)E}IDW~M;h@eRVfP==uLYM?!WN~jvfT{hIz2llI@!4532A4OZ9WIm1cc41ETe<m5pLEiAb`QSh+|ek%WD-q7BAf5UvIt@oTBzeY}5d8hNvHidp`5UsZz|?LWMeM#FB$^O(V!bE!eF&;dm4j7<SE$Ec~}>4FzAJbNd@uh1v48Se(NBVtCn)I()@B<^am@jz_jBI0fKka#19W$Z1oiNQ(U-ns+0x0a%wA(XJh0P2=0z6wOfAAac?*D2(c<OhsP_-qDR(jo2Rkmy6Sq18uQ=D88t@_z(gy#$L*(Ypn+^O1$f3dTJP+XoU1x`}vW*f&)JFRKSY1@6(b#yWbE;SI7+>ys><9X%`nc3O*KUo33YA;B8nqdg`4^o~3~aD7Y2SHW~_9TJQ3;!GjDODo=P5nl<$*h&XvPIT*39hDCXk?+v$4x~NVuhFkgp)G#J(f8i0TpsFh7({&84?uxB#AQZ*=)486OWcqLupi<TCXsUnqK6$O!i~M1-Qq?xh23n`jzEQznR$c)A^bZ-sCxilj*HpLCLbQr~39|yHeda_yMrFOymRNY}h)S>(yb0|@r+A%hc`3@TFagrdel3&EFF%-!$!Q^g#R5gN_IDH)?kT?O7*!<##2iV4vj}9yorE1bsi}&<^Qi<=0tvEy-tGl!bQ<6m{X{~m4QJ@JpwlMM!soo-n$Ri`0+D3i>8-}DxhYELa7|MdT4V59wc<G1td9S^Z`B5yuMo$PHwVTGIvgQWjcH;?%k(TK#O4Yp4i9N0-va=WG#)SYmvY&9mj`n&{x*a|C$xS{l0rb2KOkM$WTDJwgH(l>Tz3C*x1gt&e8$ZeLr9>`VBr?+?R2}g=dj;tAp{BSTdih|AW7jgujE37V}rZ`U;B?i39UCp8LE(g^7M&Q*`*X0GYmH1n{R>vSHRI+Lb<Aww56Gl#@^zMIT2w?7Pcu~iLRTK)N^(5;xO4QVA#bc*NwDqeS$T)K9Ff_Wg;}5)K|{gJ56j45`vJLwm)&pV`f&1>4-IazWkqs3Tma}ac1H{n)T^0<GBO#+m|T?5zo816ASqg*8mKCb4=YQ;Y+(yXZ-@klXX^4@NkCBr*-4G7;sQq9W4?%uL@|rr=4g3X1u>d(-0IBkmLD^OAx30X?_}xGB88<ths49s^zU18qxEmJ3e|}7a|q|+%%<#+mi|s95J{V8CFHW<B(Z<d+gpYAZnZVHSqUE0Gi8>vz8GzK8!Jj3K!nYCxErL2C2-3lxEXfYT?1?E6ODgLy$;wvCJO7X=5e9rEYz41BRXb#$><)H^<R}2Wl5`Y48jwPqs+A76Cj1Me`PDf&mDq{yCN5z612Kn`9AhY&RK>S=>_u`>v$$GQ+^3K$$rxk5BJBR9@mgm?*Wq8brs(koX@x<}YRGY8#x&AFd85fh$;LsubJ>+NM%XLes4x$57?6q2Z7L^y+$ZBLHJ{6}erF`H0y_Ea4=*R3e5+F;bdHI&d6QLdQD)JL(+RoK|3`Oc;Jx0@{4o!}5ixNO4FUSEBxf1o`E83T&JN3dF%nHvnyj+Wh}c{~vKQHjKfP`0FjK_(kAd!)gHl00006fZ~7qE8WVSQc4-oy=h4u9h(3Dq5n_<aRjFXj0D;eKbW@NJJ<P||F>Un%D88(37`6JK6TsJuH|QTEZL?>Ww$b2LQUs`?3A<onA6nF&6F-u6F0I0O=d-ct!WRsRn<|L{$J4PI`^lk)x8Gcuhe=Wujz6qYhsn4*lDu^_S8@5_erl+6TZ&pp5HNKO=+KX3>o%wYKIf$roa(#KwT!-kqLyJ-^;0tf=Z+P@?a8~yr$2!^KY1_A^CQ(L&5Qc>38+<x^}v{uF0#N&hu%+x)MV4T6rsk1wkTV3Pm*;I;XC`VZYaO3@0M}PslpKzU}NB=JL;R`ng=^B2coE36^Z{>o=FK=|4|XfdiTf9yAp|ps9cWO$8PaqaWC5vu|tuzfN9VEJYH$Y%fa6kw32u5Dz$6U~pOPwVAT4xvo)OC;vcs5WWQZgDUU#XJyx}y)|Y3F~~%`Dz3+VskEFbw^+4BBoW8*HM9TscJ=8iL`uh<>YaFkg|_~KyKjZu6A{#j^r|wo?>9?+tLw|T?_vhNZxOL7?S&t;=1$sve=J^jhtv?mG+^+jZ-97Thg@~FX&KxvbnEu<duy!@K4>yQ#ZfsRfdm{51QJMK00$T(4;V0UI0|Us0g3|+L>O>5A`@*A={D^`P@%ZZf9g$X1PD05L2)~Q573vcde^v@O(M@F^X7lA*PMU4y9k4UZzKEM?%QuCag27aQ>fgzx9`E1I8PisW!|lv)a$GGoizxw3W0K`F4kY^zG?olz6$V}@_eqE?z6M|ElXevbeB|gS++XZ`#p|SBoY7BY>6(8_YFJ2+)OH1aSpmjrc9a0S1Ghuk`whRPL$pODq9bVS}ErpEZ#xTj$u1|X;DpGV=u$zfZ15}`705gyvaB8kGxz}&i|+HcqflvXG<JsC#Tbg%&zV|7ind0u}=-cNl)~b0mlOm5yt@x2~**_)qbh-VirvOykR1B_4f7SxBFm3nLoD-a&P0}KhtY2zgyp(Icr|Y!tcoX`;Tbb#udJtfimiQQrX7K&3T>SgeD{3?|XXx+@tZRCsE2f238^y8CAU29GOrkzpQoAk)H4~e1;MI_fA1U>ln6EPzc|96qft`@Ob^xmHcG+F<yt|OzF~aJ9fLP{o1#6OkIQ`QOu&Ga6_{)7s?`g(iDc9yqr@E@wF;ACBJ|!E;5s#M-*!62SLz^pL0*Y)h$D2_aa_tmY_>Q=65oY{4-po&mTq>>pjQweoa=KZ)>%ADTXjfc~i9xDO*DxXK^YZ5U0H&IlQ;fsQACw*I+)@9%bD1C5~z9<kTTwW8L=L9rZwBo&Nqyo`fBA@3esHo1nwLP>-s{y{-2lD>FX`moD#4$^GhVu)02{@LRvOx|X%=KK@tC>YDEPkS+HFZseO&!cE;*Xu+#ga#daTl0P(=`SSPRB>(S_BFU(u;2<e?Lkg`blkKf;W}Hf>{O;QdsnnVsIi>1tM;GZ2=3}*JF7ndlzpHKxw_j6F*G<05m`ZUaXi)?Tv)@w=AG&**Bi(n8n?Vkj_;?#WBFTxeN_ZnQbGa>sv7RtMcwoR(JkOJ$%Z2xmcwm8IB3XD)A>)JinkJ2ASws;awSlAvkrg2yiHgLOOeBOG3;`)2#!249L`3j%o{QMp#Y&rXk()$GOUepqkx?;1;$pGd1A-tvPXh%E4iB1P0(g>z7zKcuBT_enC4x|)QsQtpoQs5u1Slg!PzVc(5FAnms@O|JIz$^~WITw;BP6@D(uLz9q3(ntx=OHAFxVv`BBs_E0cl`7C^EH1p^#D;p9k_l9=tI=AdlCHb@6?7x9(|xcve(^f+)48j~F5GqP>0w5{wg?;u|p*lpuWAo=A9O2EyutL9oGJg+LmfjwQy;bh%`5q)hRFVpNZ(kd(1e4Jv?)DW9~sSjYy5nDXL?5uRL$6$bNAmX76uQYj^9qPajg8X%$w7RaNckcUGX1x<q7NQEwOqm#*@lMg1sWrE^;<Ar#EVL-S*3~U-$03$W@bxODO<!#H5Phoo!$^Pm-WuJYyC;ZxJTHXX(dy5gF=<{da)EB~KXQ$5jJr-H+=6;=Wb9TL~F{~P?Fh`ER=YDIIX?7I1Z(-8}UFE%%DiX=l2ig5Pe*aQ4+o;XDXHb<J5N+)Kv$p=N%<1aWEU`uIgxj-Zt#y)rr3^^#nHuI>DPM9+$ytMX!l`KlP~>mG8jx`!f{YN2e~~wN@4TB67fC|bcR#}6=#NA^LRsyOK#IS1$v^vkscZS;wouPP`Gm4^{QMtjR_7E7JojxPHLGxQ@pboMzSK{3nW;qLCJLR|IwVMU=|bFdzb0~bt%}D}0jc<A>%k}rkiUr2XQ*!C__6ChZ~NTa-uKkiZL4lOU#G9SP1gYD{=e?C-z#r-tFycMzkG>1J7HS$h9u<&?(2Z~cJD)7wNn)QW*tmKYC{4`xNH~R!vSAzI@<b^xQS%augxq2Wi+Zxd_;<L>!8Ub)=K3)B(wGB5b?)+)2Xxek9m7@cYoWeF=US+k1u;nTg8Ix(9}J;+e8s58XPhaw=zrC@#`wP_0`pt6Nm23-TJ|eG<yeZsH|GT%9<S>L>2GBLO5-Ei9{>hY^7g+O?55Dr~y}#g<X`gjl8{;U?C5s!C4!fXrp6cy^+<SSaGo=O|+pp6cmMsf`TqhBVE(KQQpLDGk(V_sXtRL^}Sx*erVmdaKE)F{N7suU*%R!)wa$QhYm98Wg;$lcoEnl7U^EY)-^HN=l1%seG_#HIl1C>BW~TD;elNJOsd|l4)^IMY}UI?)49Uyp8adL>8;x@D|{<Cju(_hbJxgBa+pgG*FqXiQYczgkD*g;_D<KtBhLO5vcvA)maE{)SDhkFYF4CR95qcXGSiVsl?m(!17V9KkymMpOv-pw!R6<A6GmFU8*n&xM8M#Uw>N*2E_>MbD$EILu><k+Hl*jCgSnfDUq1hRj?-I;fU>t6Hi9SpqUxv4w(s@ZSJ&DaWZE1L2xO{M{au2R26;VSuWwN)|6ua}QrrWC51*|<aN$0GOCh@}jWFvmH`8X-%=Hl~TMGJIy>gxTKR<kI6~b;C)o0b^h~SObq^!)A#R4i*-~H^{@~*;_t3qmJ-uBnsj={c^6Ck@Ye`n4$_I?7>+DeoF2_g@y4J|Nq`Hm4F_~L~pMgb<6AP}iM+kU13AdtYLREX=8^{I0w=V$K(6wdB<;d2k4_IKgcz)*!?V2BY7;-Mv4;mX2^i}1JO?g_;y50SRcu%9|^?XP{)M<*bME|v)f=CW+NpFV7iAvfRmn7+Hlo~*#U7C;#&4Ew6^xnIctnli)zAh63t-NN&?E$6>|%?vfSlN;2<5Az+5zqza9fVTA8w+TSN1I1xL0uv3OvU^nr*FAUed%RCIA^hd-&Rc!*AZgAo8!yvm*=`+*bl-c&k~({hQt7AZv{!n&KQl-{hc2ZAGw%7{oqs*z+|FO7%r<*t%}njN_qxQ&r6fpb5avrrjawZsVoVJ<d&2z$Jz@6CWv_H|{{DA)y;tSy&F0OR`$K<F28Sa%UtT~eIcyB_4RVoi-$9d$gwEJ<c}~4Z$V`qWK+!h`ZU=_0qTd!$CT<ehH)j6TBa)Z>O6{k{tP#@9+D)XP-m<u9H%d1bOWaNBrm613S$8|qW-pg??|)%)<4mo~!FJvXnS024sv0sc=$=E(<l1y4P7XrNSC1?Yx4mCnMBD21+Vq^JtM)?$LT+DvhLL^XZ+?-SVRoWSMm0YPtW-4NLQnX3HB^3)1;m>CB-LClmgqHAuqkZZD)nyis}?ot(tm<3agdpDrnNbJSb49hw_cTLuOrMhRi==eHO*G7Sa!%rTtxZlx+V*eg>d2|EYV1MO-1TgMZ4!7xBGJUy2r_`Eo(CenfhkEXa}lzE&TH*dFR~^uwg$76pB`y|4Ab4Au@S*&f&ZEK75X}%YMySU|4N{fq?`h-W=+$J#1yqh3@h}r`o*QF87%qugCu0J12iG-La<z$v{s{+k2GZjj%|H<9Bu65B*iS-!!)#XURy2b~iAZw3^K;gNdFc5FkKa*6Wfx=<L6lGTh3K>F#cRbg^LDgsh1XDJMow=#MCDcG1wdhAayiCt^}^10w^%MhpxK2f`s^JdgABHh~Y7R;hFaF8l|ZDKxA_sk`N(U^`6!L6DL^TkV(PaQf44pa*6HQEU^JIV4?*b|*aPS)P0CJ*O!fSN2);S~&ErDoQ}iQJB)&E;DWFCJ2=%^+O3V7ish-`LU)~$SA4zub-5dnSyvJLyz#0Y7vx9EQ4SuBw0jGF%&6_7!l*sW1V>5gilONP%zeg?l))W!@$5`kZ3Q261NZ9;$+{huZt{izQmuC$x@u@@|Q3qB|TLO5rT~5M1o4Pu&{t2yD}L}tRN9rHC;8muO?rjUD_q}iMWu^=dopkMFh@GjcAV+EEO!@>uuX(k%T6r>PbC>9~w_zeRCs|pr}cVhEz!okOt5lV5LgQ6H&k<M9YwdgJpn}L`z&{>dG!{wb?b+izVVApvcBTA*Bb|Yy5)`QX2ZSwRk~<RteXm5o6<{;{p^F&y(On8THd;bx=@2$3M-y8v<8VCTr>P7^`ReuXEWwlD|h<ju)gJ7+h9*%(W@BCSr7f#D2VBxv(EeNW|xvu0j$+@j(!a7r0v0y9YaaP_ueyQhHaK_#k;7$<c9GJPC405*Ee7Bo=CRWtOP172=?9P-umMCL0u^_XLYYtwJnN)2OzAI3{p}PU<59G=Xs0ui!iu2?o(7*EL~66gM9vL7J;l6*nGTwD$CYk(xnLKBU=&rOQP@QRJx3<*i(oj>HAyl9Gbdv%<(oLSiLG^pt=!3lo^c#*(?&M2Tm!*=$yJCN?IXMQNimVWBb#s!KDD4G_)NJuS;vt)n(lgjUk97&{fwh6MFM<4Kv)gN1>juc(MxR2fjFjHU6}Y&M%mBXe~Z5@A3z;Muc_LmU*_4-RB0iDH?sJQiM57;1vUVV2$rrqozsB!BmqSgD!At9tE_k5jUBxC6p0?I{CG>2=gtCA9H=q-PK$USJo8YW`<kkM)Mr&PJ#CF_CGlV;h?gi$$Wf)|yB59-WK~&Lh$^1TRq;)N4bvbt}@y$OulAE=zOST-I9|>~f*lJdRcP3_{T{NMee`wP2ZhbTW_$=5Ra}7aR_VZ2icHq)a8)RJkq`pR_Oppi6a>`GB71Y38gQgOJi^4mw+3_Sq2-j{;A8;sv)F9D0zn<RcJ1Xhomn3S5>BjZ0OeASIYMZJ8KcNZ;1zY)oJpA-xJ>ATc}+4kkjv+3UvzD)bO!0tH;zTx;;L5vc*9(;cj`m@=ho3MX=PMTLqNA*$*{%eRw*1ZzRB<uQ#aI6NH-@$nowD?WHOHY(&~L-o>ku!u5QB!(S2*;b>D+khnII$=U|0kTkmA~D1Up5!EFrHa~X)d`}Yac{g5J~^?&iLR3y5QF%v-EScq7kQDb(}@zKHqs$EG9FB#!J!!$DS?U6K?cX-AOfQxXN1ah%{gVLv8nqbO3(4aL6K4H3H2#xC}>*R2LmC4136OC#-P<8Y)QnWB$7g6aUvumK^m4pL<4s^olf#b#22+2(O#5pM0$zZ<=M{KPA9EOy0LZ@=LMXIGlMU=m!(e~EaC-E8wJH&vBAtxtY8j@!xWM`$x*e{C_EsQGA)gRMf4!!JE&YLf@RQPAtr`;fZ?QwO%W6&jvlf{%?>?|BE=^oQbdg_B7-7A%LtAPmIH->0Yz+TEcu8V8WuD%BSes?L;H;)AeJdh%yg~CV-QE$P|%7P5mt;DOfbO0*0OXQV5B1@*S>ctFrem>aL6Db8!LlIA_GS!al|61b<vg$5HVUPC^W3a7@KQdsBkrzye>5>Bs)~4hUvgyh_L|zlNd5493YrYZgP?jW@Sp2%f+&)Jc{Vejg80MQ~VZsSEiJa9-JU%x_KZP;)UGgdq5CGA8AG9Xg-0V1Zf66pkr0T(&@a$C|oqE%+of~1GR01kzm<C7zOeIX)?H6F3vVc3c+kVnQ=Q5?CM60vD4|KI;`Emq^6Meh!;AKLLnGPDcDpATErYMKzp5}0ul+D)*cELp)PYG47#{-Y%Q^qAEUcF_E-@O5E&r>z!4KT5En2c6d?qNlL!VyrgQLK`|XR1&Bn6H$kmkaU+d;g?srUGY9>@otsJ}*?S86lBb3&NZfCiDBM-dJ-p;`&b}%xsx)G@A+-YT(VOyBJo8;Y$q0{FgvdyT3wmDL$3IKp00JAUv92yc1<l%TU98dH-@jjHnNL9>EMYKRE7@Q(`1{!LNQGjFs00a;K003;2FNgQu_CY_^L}=&c!oxHIKcpyjDlLuV#K7!wfNtGGH>-_z{m;e5F=OZ$E<aT<BbYcM7BHSwrR}VAjfNpl_)OV}^9GC-uX!-NikTl+iPR`WIsRqB1arJ%CN$6*p~d>5a>ud$c|zs5NDbW7;||*K$oJ;+C$teRCl8f?N`J#TrST5b4*}xrf-~u%;<@K<s8%~A>A9@K9U8`%?Oo`dE?1~Q3R&FH5`)=tqgte0bx}j~Ygd_0u3@TTbgqnor2jgP?Ksb`<ggu-Y`(9JQ|cKwEJn1bUke@rg!g(jyVROz2m=GJr{0Sn;C+4{RQG&qaU2*tC#RDSxe2ZpkVRmQgfyH3`ME9$4#kZi1Yj5qfA-^`2@M3;Q^zF0{`FI~xj#|~SbbJtkp@Fx1eNQgs6Zx$M`$+i(Qp&KH%vD@5G&i<-|-%-9fRgzQK`sg)NoMFL>1viw)LPtF|2wKY8gurzSaJnuk_fN3uhKVB}5xQX-)xtgyk@-5dhB5LXw7xh-U6upDWT|*lMb?lx9Yel0LB4IGEeGIHHei9J7Ktt5km{)4{LKz9~OaAo?Vwx$iQ&OnN1~RAC!IDsn_(HA|5{b)<3942f$vYhsu=mrt&&X5{n}*-0C8zD&erGG*ys%l(skmx6pJ4Sf4{=HSaGZtA$<{v*+Nr{z$(8g!|_?YsTCfjk%Y5ai3bYwKiHB-(KoPlmLbDny<rfz+~IJ1>bwGy{i|{8=lU@bVq@zrfRH2h&_#CcGXsUDb?$T2OJNW9`392tHRe>j4#XNhlW^aKe4q4E6yC0EBxKM^ztk@leMQioPeo<2VVu+1T@@aFjYG1&Pfq!lv^?Kr-vgRI3TGX&|uL<~+a+I+o@}3C`o~-v+0&fG6z%eE2QC2QyWIaQCrrl1+p+Zw9ScH@a3#Nh|%sfc50PtL;<6K34g0Y#G6#kM}BbE~eiT<73;%%S!P@LManvqrG%l4dMC1OQY1#dQ8_r>6RQ~4+tkll(c8M{T#)Ooy|Q3Gduo<Wg&2F@{hp$5rV{HO6M<Y@gTVc!nrhgc<okcb&qdH9Q&T|zIK;XRDfJy%T(G{pj+vTU(k3_3mOB<eA{UnNm=gk<w*R1&izq^d%PSXkx(sh(Fufs?ik(iJENc`b)1f!MY?<D1mqhc@6^fE{?CX0PflyD$V6a+i8BP<zS{U>D;ohtsZ9J?UJfB_uhIL4AxB*;Hl56BjOXBy1aqQBr6%NmgZN?g{N>_(d@Z`lwpojG8(z;Qngh^8@vBdTKEhq|JRO{{VWAx5i8=G>&@y@hxqi|9Nmw>QrUMAkR27nPQ4(g!V8~JR!B)Kdoou(Lxq=ge$>t&LL7ONF|2>!~I#R6_v5T5laWo${8b5?@Cv*c7JmEF!D8rhLx{LZd>wP20Qx_uso<t*6a+MEPb<~3?o)E}%4(k>t=)!6W)n-7zTu_%5h4Fu%`0=GA!b?12JXiXNHHn@XJS71euMRlHT*tiu9ZrJ-8UE0i(Y=+Z`+uSPgHO?M*!B8J!KRjuzFaO&-Wqmc{bio$Yv*qV!(sCAexP}#;Tk~7ff`?-fWB&BcDlzCq(J+O>Ys*6Y=qXO5v02fy%)q$!G6yr51gbSuaK$B@yac{tWN|@@oMhjsGTSj?BTq*=!t9Kg;aqPBI^%!JSS|^_(NXK?hxrT{>A{VcF4u#UwXbDx|pg93&ayFs_4>MRrk8^42J=QxCCk_b$r$RF>THcz*PUNKIpd{bf{2I3F(H2Hid1$xYra)t?j^3PXZJcj!}=Nu9>`6sWNORYCw@zMzRU}sP+Xudm)1?>*t@_;u9%<A`V%4QiPylbTBKsz`ahi$mI)Bw?^A|=)LYbMSXmSbOydn2AT#U*nnbnQ;QPZiMOt$+Zcg&2Rz%9?$AJ*-D7u!ZOcJr3XvrY(F=l=QKK25_o2Gk9;3*JxbRSvD6J!qi;P6nyib1uVZdwHJf3FpPMT6UV%Xndz~;Ohe2L4xLn@}_C@R`m;;qJcc-d?Frd;~#wHs;=9{&DqduF)AwIU+=P>YCY&3{~6@#!b&s&>_Q>(&8lvr%3&S1S)OX#gMhZRYZ2!gbGD=lG)DyraZ=K0vU!kM!$QmI;<?0hLXoxS#W6KPT%9c{sLzxD(wcO#}Hc1Bg}0p=5t|=D?tDYJZ-!1Z=$;%t)4cx=(yOaw-!++7IcO2?wKSc~Q!k(}|`=f1_YgLR(uEYyec%?8t<z!Spbw)Cu}5^>jNm{k_Ye7hQ<0oPd?A37Ae#x6RoDO#hK}t(g{)*=P*$h5nLyR4?Up=~;pffCGQnn8n2UN}zM|*%jKjU<y!HzW`#*1KpKcx6Rb6S5O?C%BO||rVMd!y-y~)k_&X>3<S`}$3CXlNcm_>T89OV5c5zS9g<z5>Odov5(^V9t@bRc6Tb{2>{PN5kk1EUCN8X}y+?uXrV+sh6y<e^&3K07s}H@2NfZw~n5|k^$JXhA*?;~HooS#Ulg=7Yu5+{wj6FKT`k)H5r0D~v|8&DI)%<aTs7Ua-Y3Ag;4Z0Sy`!m}$(%{izSl|nh!CEu_>b2*<CEb;hP|;xxAy?`!^82YU$)~sxD;y0Q)x3I52~wm2x+J4<3XNsqm!33Kk~Jy43(CFB;sjgoR7?FnEZJl)J-iZsVLMlsYTx3#5<OF3<6d$|`&k`zt;w0A`N$X0XY;5l?`W&i<&|%ScjYq-h=18u&?Im5MI6U8S8OA(pf)WIYvrz-$d93^A@fBikyb2)T}O9TGz^Jh+!T{r0!<v9)uU^egZJ|?+`N#fm~s0Nf}d9KkD;k;MQ;Yn$N#Z_h-MODf0n)`9r)2z8-idcfXIF;+_DYBX9hDoDB|)Vqqv3HP53xAZt-5iOJk^Abp!p^1YuBJp;^_}=3W7uxABVbK>H8U_M?5UcnF~7cDcBVJV}5mVTu1or$`@+DKewgJV*i2PUhz%Gp`c3?%>b^f?-PzuBWtzSe6a)EsbxU7jH?(kP_Op|6J{I&#=M19~DzFIy}eR-5P^HDi&@+NE3*gyGqn2m)up5+??ouD^xsr4116}Q+Q@p<u63J4)JrXaFN&SAr^f6ggz)M>L8(bde`{;u`I1-er@D0u%J@)KK0w>0;_?27q*4eE4K7Hthb|8m%tqu{LH)=^;$8v!G2;2Tvb+d#~~v7+Z(>3&)z}raM9hp{XwxW%9i0Vb68~kubIn~EdCht5*@ywwZvd_gS_D1XZ1*QHgw`$1^SX;VMJ$9bwa;-a=qN4=q&xJ_=QYQ?V+2vUHKecuF3mxm-l=sAKQ&C8%>_S&)Nk$;j5?&2^!vVt<X*GYGz}c)3yt04)7Ly(M#fb5wr&~+VkSk4+5m=eq=+?iP?mC1<IcD<tu<SIl4UUCx#237|2yb&L&Xg<OD@7t=fNt5wIz?x3qU-rXcG&NO&0|GR{$+K@684cx58K1|3E3=Ui3{3nO|TDkK2WCGkumOv6WnNklg!%0y2reGN7bRybJPL=?Svpa_%WD(f|Lpa(B#YQTio<uM9k5!&85J^W)ZN!}?x8CC(mks+xO#3_4mMlnDS0=-Eop|mEK+z&)X*`<%mV82!9R0$2i5IdjY7k=?uof|_aXR3*46NC;`z2?jRAP*)t#VN}(1R^2(RS<)UG#zyv1{E#1$DYn&0i=Q>{RmR=Exbh#sJRT#v+1<nh6#iJ|CZ4TzbKrpf+dX8w^EIRpbdedraxeMU>|xvq8DdtBJ!tjg8S``q$dw+K|D8qo}{nXpZWyLbKD0tq^?qX+*osRx@j@fWG4V11@)x(3~W8|C-{N}-eYxqIXn~kOvp5-kYnV5a2Tqj^NR<J$@Sg_-{0TVe7BU6AVZhelm<o6EQ<`36ia-yjFd%#SSuRfi_Y=)u*Wh8FtH)xksQz|N0tdvfVq`;G<~I*syYx>HQ2wBmKFcKIIncM*|j<w*Bcl?1moC%IL~>3nyId&Yf(z7BBt4hwN2XrkfR)hE;2|@(jg*h7EPSr$p-)G4cjvzul^z$kkM-ahENnlG!Wu9{?kgv{Q{p!8_tXSqYO6Cw`jJ6Q;%bR5*N%}gl!gU3}S1l@efo`A$O^rl%nE^*yx+15<N+i!1-aj6n?sM5!ZKV-Q^@SK){+78+V<U`nB-&aA5<*<Wp%USj-7Q#ojr8n+g?fnd;4=m^||?P{MYp6V1P&C?;PvJ)X>NzL2(wpcxVaHQP2VTUXI;NrAe=xP8pUGbL?Vu}w?6t!8t5ZCX7QmKY<wG4}%1<pAbq0Y1+O31j4`EoPr3j?A@tUo~X~+$rRaTzTbFIJ|4-&@G^e4jrApt{?s7;gd|nrXJ?n)6MmY!1*fvlXiYbugT8fT@kJS$YxpxZNPDm{1M;0GN>nrJ??((7*do;6GG75T}OB2H}fw|E_B9_Ux{!~f_*bk7o;T8@S_n6-I8g6ktHlbA2Gm)m~<j~nJbSd61Wg|+5q2NF={|Gj&5ik(IFBH=4S>6=rRhtz676@@AIgQ9o}mNBygvzL^@rZ+#}`%0NH8*oWsBJHZBQJA?Mg+(SUmEj{f$_d=Xw>fnwfZCnM4=|Eqj1rXH1Qt|tRVeWF>ixY4W4^B~V5pY9&6`nxv5*fb8wx667|kY>ww)Tw<CNiI(04yUF9mCT?YqbB&f*vyf21_u5_<t+EtK?DlK2n15vg%Y^7pn&+O_8_owfw+CCiQ1fxXy9l)596tuZ3?04<yHshNYs}};T?r`b@q;QqF9GQ?e7c174%WoT!W;6m{AA&ExITSR_8k3fAGF&;aaK6J4+MuTC9?K0#8d2BuqgE4}$hc0A<`*L}H&a6YrGv!o}dGIU?wRlumG2n@S1rIRHL^?;~~~HZDm*VNrzcTUS^Im5a>l;O1(OHB6Y5ZzXtf2n!YZFY%(YXd5zRiWTe7-$|Z?ksCE9P{glqshy}iMOGt(r?^H|0_Xnoc@SbtOI6Dfh)0IVm8UHtL^hDS_4tHwSq`FsL<`UQ^K74T0s3gRULauUTHJc(vtQS+ppGj<kDm=0`2X1b`~nU6XDpxu>v*N}YdUz2DITt=a<#L5%!UZSSu{c=g;Y<l*p^jWXq>?_FkQ#SYoa}QqmbMOyh9;|7|7Dz=-Lmil;SgN0X2GHU_QpMX!)?Iq!u|0HS5$)f<i*KEM{IMwKYt^`|22gPt~&ipBx~q<EeG?&{b4<1w%~#K!W9gJ~Uirrw}6Q*VE+MG|>$jPngdH?NMvA-BMhW&~E12a%PzaG^7FyY{A2yu9}Kel=KFZK$L%Vom1W21^DW&iKax1y0<v-x0TfyqM-^&LP=jF|A6qRiCB!|!-51MV8!#m!Uoj%y~A3n5e~H9IxaP_P8(0U>?GGp)e12qm}%ygpGi|AVa1K?y^z!(yU&?(`vaO>m^BlwJFb`%M{lKebOo<D)0F4?2vPwKNACY0mKLME9Es<Je*I{OjXbQD@slwECQw=Cu*OaSMG?N<IZ0F8|D9Zk=t;{FLVTS$_*q0W7L2m&>)q6UL3J=w2~_w1t+p{GWy8RZjBZ%BX%BOC@%nrg#cY3n`dAP$x$c^#_wsx=?$;j1Sm9i(W#;&7EM5Xbu9<(b*2!DukotBX^Ax?d?6n@EQ<CMi0p@upwz%;9s|tF#!ufV(Y@r0dz5V2^NP(fjl#KQZYKpYEjm#6@)ng-~no)>>3wkk-e;FFv3%>6W)_Xy~192ljdYei>MHdct$yo!Dlo|EhuA`Fcln6f5Kig(|>8cKvKhZr1Uq5%Dd!HsBg!B!G%vpQDg)*wFzNH0<MCQ=N{s8yM(V{(B(Oh7(?-R-lH0g_-i7^cl9LC8IMF+ZK0djK(4zEI%r;}3;tJ)tuO<WXtKD)pXo|`TQ3=A#@cr$_X+B5%6945vhh*OW@1H})ajh1hPs6h=|_<_(&f)&<OsiXBE6eW1xYM}7@Wr9?ein~)nr3_G90%QOQgl&fo{8G-=!W46^1Zh4_W4z$j72^oUdkfIwU3|vm)EWhQ%0veVL|c6{QvYHJ<vB+h4O>%5Z??DwEF{)T`|%bY?%Nd{NQ6*zENq?zv(gAn4baza^;AX-B&i8~B&09WC4JfLA7Ec%;%B|D6;Y??$N`JZ%^iS5=GH@**gZjIZvVpfTjbp+*@PDY^JC}=FM<9D4vP?a#vZVyf=aE*dpWoc-hVpwmh`Y99I9MYKZ~ox&Hh$C#%_rw$kl{?BeIa}Q{G!V8?T(!(c|$KCz+}aI~jhJMe#mbqmTbp7S#{(G=`2{qbb3(K-dySS~3=zbqsgvg8#r>B8NfdLI?7!CiuN`2x8hFLJg^0Q{jh;C6&n1sD_=}z}V1d?e&OW2O-30Dny;VeLn+GRM(d0`|S&?%g*!CPx`B8B>YW?Bdir}(WsA>LU4WGrbF~_*Kxuo44Q3BXpVC7zmlDI;9UG+&Pj;RL~&!x9_=|!C0weAI&t7rfcvJm%+I^b4p_5;<l0f{fd=9U_>x7g6D6AV+f#G#C3ojj+V5yAz31Q4XhoB<j%4CFwO<i>*0Rs^&W?nLNSVjiDKX3eD*_Mc79U@vHz9(XMRiMg2ZtGAw9GDxjOiQnkb$<*rCuJksv2*i?k3?;MF<@wwhFNKq7uJk$oD5-TGuUz4N$8B3q(#GT~!q~V+dNTxr8@dd4gGeL#d^UJ3Gw3SR2oxxAt<A-U?Vrvj33>$y9qd%f6XM81#N@!Is_mWy=EV&lX^zw0?tWIlN|P^68ntT=f5w&Fb4jMvNu^v=jjL8VMJSwLeR0Uk6=9ei0%^V=R(g1uz>#g`O+H+5rhZdI&h0ducLm<+JrjUbus@FgoYNO}Q2);=x0a%aC$UKtsbY!YM@Bg7Q2f2?+V~xT&HdrXk=RY7I|qpg0reUUHx!XZ~OBi)75~i88z~Bk5WdcRr)5)X6hWhF;ba;AAJX%}gxqG0<s{UX#y{TEl~p<N)-)FkkT+S#;MTGC-u?GyTyyZJnk6;9H(LH#k%&D|($F1p`Y|8uDGPA6-tj_~+P#+7Y+e)Gw}!rn6cY`Z6R$TqB=g8nj<q8ItMsr%TW<K5F~}{W**f5-bOv(<jLmu~XWX^k5f#XwK?F&Jtl%nV8~hS55O28dkC};kVKUc1*AqI=U^}b0=_cn{z)gKC(!#wsqqlL1GFIM1#Xx0KO1+7>z#yVVS9|uS=fxL)Vd%YWe$XxuDqUVbqS9SQLvghWUKF&5ECqEOiaQBsRHp8Ed7Tf2K!klWw3k6n;~|5f6t<ls~1Qo^a?9{@YlymN(n3seOu#<)jJB2`FtR>~V-%h|9YDvSX63)p<|_(5|n3>7CNN>rqhm<MD_2+AO>cCQ4nnc@DsoeZ-HRrG8C|*&?1-hzuLlX*A^mTJ%C_k>k<=+s#`qyT!aLNvtWgKrmIy)!1Qz0c+l!1n<!$Ns&Py7(lKB<8*!9jiqdd!@mwDa#V1K%mS}QkT*Iz(-<Ia+Jh%9)&PjT7FsQm-Vk>VDEFh|U4ZX=j^*ogHfYeXzUmb<@TOCS?9ZqX(%F5^D-MQU1fJ<j<RZCtM}o6r0QnLrHt0IoZ1qSxr%>8jB$<<wO)*Y`sFcP*GlzxLnX%v84-FxMS;Z}cJFL^aJVrzAk&Mn91{Sm#+1DT@ysSJOd<0e*m9;~{^H2VL{JmJ-+YF?_^B7XGfqGZuz(#a+V?i$1RB1^xeF|A&mKVP~!hzOjQP(bJbU+l%I%Co791sZ2dKJG&G%Ie$>kZJY!P<#h0Yqr3%R?nJa1Ez_8L7sbn5z_R->YQ!#bL7ut?2O-TuXi(i)cfNneuzI3RsK}+9VQ79k`mF@W5x1U0_0S2hnx~bK4YqAxF3^$h3s+;_0SiRd4v2N`HhKHyts4hI6~&Nb@GkMC)nOoG^gR5ouLd3CBvPrp}x+NYu}q@(7lwoq;rhH|T`am6ejU1L5C?6PGPP>y-sYMVS#qb-4&2C~~i(m-F*(v8PL^_XwTR{o&YC0xe$~_%)U_>^;iUcm#aSa-9%U8IL#u^EHbJ00}MezY0xvg|^C1pqjAPe}C~3z&#|k$;x!ahd;t(5DR6&eS8ihl6EPR--p<sxPO5b`f(lv1Mke5W?5;>ORHUievyqIfEjA&ueTbX1&3hcWPe1tffT6rCkY*Au#SGTOimQ0)>WL!khcZ)v>*MYR?r8DkvAy<Cf!5on5{@yD6U3@2b9_xmYK2+$1Kr~z4Sx`X8-6zFqbL@DxSfY`Sld#ZZVu9Tl9Hn>B5Fs{qvdm=WlN@`(d-aSE4bLx0g5sAO!q5D>d|(W~6#QTggmS4f%mR+cco<Wr<rVI;@;)P+kA1KYo9k!R&OElY&B;nZ~g};68^M)3wqgRNsE1MEYO3KHkH_jWf%&eo7tGgtyPF@SvkjHXb<7$%Furvziz>dJco@^%sQDC;w8mEFTOS*(Iq{haMg%wpN)!s3@s7n(~lRA6R#{rRrK*a3pL8Ad1J8Z=7Ao1+{zEh#?xjbe6Nqf=+==QQXczJ_Bli+=DNG6S7E%!imRLf2ASNET0e`HX8nOK@54a@xfm%u2ztPHUN)Ngor?uBluQiT8ev8(`8&@W|>Gd@+f+uuB%gWv~<D_FQhGa@RH7hWbK{Abz3xvbI9poW+P9fC>IJ)X+|D#MZz5lX$bG>C~4b<imV_F$uWLAUji}R)t^Wj-2#t<e3+28t4Iwu&0}bMm|bPUN)OOZpE;nxHK3C8lR)f<UP<ai{Y#^*DBMpQh+v_5nQsGi41LMbPC%ik3r<7^6!qeE1TD#55+}hjTC7zERc@ThthJUvi5HQE8ry&tlnN})xt@%6q`L3KW}5*1rvNI3fjuE52~YA>!Ck`(2^50EEa)(Xy97BExo75Jlyx#5JgFu#h{GV23%0G5O7v~@!XSJg0<wyO&#gR*z3FtiV_2*80b5Z-Dm6o?NhA~5Po~NSWT`mnUPCEGt>X0-tV1gJZy~|YPWU3`KL*`rZ|a3_#LuE8Z0?SJ8J6?ti1Ubl>H=`Qm5BPalFCZ0ctaE*PefS`J*Uo{j#^(>CM)$Z?9d)j<1i=0^<kuaQ!}zZx0^t5Ht4%m3p@M*jTU(qI&D&`f4lf<R7G0UktRwk@e43U!WY}RFV_w*8Ti3f8a++0oZ!!lZ94=?HI$~M-9Qh3TPc|mRctKB8S*K|2<vqrn4H8&h;}$MQ^hDg<0Q;LqQAm@-s~N_^2(d%fhOt7E3xS>V6y5WeT8UfRH;LQi<UZxCbSkb^R(n>PgSeLeU2aJ;|PNT<QZ$8wGQ4dUZrZ(ejHXKRSl7#)mH-Rdga`dF#?b`kX07?0?hhH>2y0+yJ~vw2s*B(PNM|JB{gpdCE>y#aOQ35%zUj5_-et@kXe8-Zc42=-EIzSy16|nzR;d!S9}lS$s=Wpkya5-Z8fONE53hnOX~(xx=LbfYr@xa>Ke@2Ur$2VB$hNqm+n7@6I{<}^9e2bpi|#9L!eIq6&;qrgW2vs=yUZhg?q1LplT^Fio3L4ZIOFhM|R(?-E%7dY5iy6<KXaQ13Hky>BigpEPjqT2s-f!S7vAksQT&?V4M1{xJu*pb*_F}aI)anPVf-yI2YSlaSlaEQ?r)6Ua|FB-A^8J8)>R<HtuZNF1&%+iAA&(we;W_An2+j_cU@a%0MFSGr2M8JRiTwPkAv!;`m}m1kfdR5-9=<^XQDD5Sl$EcbVI#ap#J04g$o7ExzF0ox|}>G>-XZPf<`!fbz)QtVh-U|7d|VGsYBZ17ep^uVnJ;Tp;T>A;ux;GHHS&`j0$WK?z{Y*4b?NHH#A<wC_L|3r>s3deu2JyY6S*3n9bfE{r@wP{O?gFPA<J#&c*|GQY+?jq2{E({G}%KXTTI6rFt=tcdo?S%D-xuobT7>~C<Vqzlj*cPu1j&mV)F<iIvy6=a^_serwRdSLUIsd9BqB@%=eu3UIgQA}o^cUMs6leG*)h$)d_Xu8zf5gG%GD-KPVfOvI1Q%6Nz9g4au8YPKDOSWQ4^gQ3Gk#GOk>n@1N!ZRicT^07nJmAOJ*DWs_S$`k2)%77Yk;6Da@Ong60EqPUP=MDja;&X+f@~GZWDLOs18Yn>WAoJz<oAzNfeE<N*(&{=`TaPPa8yF&q+=3?o%-l`o1qjCZg+X^UOe=AUq_e!S!fF;3!CII!>IiSrlDQKops;ba^o{`(iCf8B&j-mcAc*^sY!9t?DYpjZ@UT~%)~G>WZxi;tnXhMdalksd(fL7#v|}fcEQt%=<XlI$iC$;CoXPHFekkvdRQ!abMZ|ce&)$|2T#uR72(5%EEQ5@-b;KLht6oxMbc0!7FFfwv+sWJz9U5riS~RisR2BEts3UijgksXSQ22%oDakBe-!j~Gx4@`Hh7uzHC&w51e?3$Xm5I}{yqQ>6^tFH;lrUDK)8el9Nkzl{=#Wq2;DLR6v`6de;duH!!V-<B`wO5&m~|$#fCEL|1|Nj?}ON!RKn=?3oQ*OSh^W#=&TNgiN!4^)dVm=v+2)(ZVpzj%4o4vrihkKl&JV_{gNrhB);SJQ);Tr!p9=3O8px87`yz`7(@kT7DUfqRVpbz9Q4R!zUCQbE4vG(NqN;L$sp3j4h6USQdjjny?>{PDK!Ld5z(@Cgmh5Uf$&XsicQyul5gj+U0O3w75`y)7kK{_Rd1o-VddnfhAWkCG}L`YVw$8C+<_7Wgyq6Y?g?AguK~%qJkX8+_7Y5<v#hF;SpgpFHR?<QWf-ohKN{SJdSSe3G?j?mL%+W(PY5?Nx@U+a@9s(0S5MHc<SOyvTv)&y(;~L;B?sujsFn`XZOVnFC$Mynd~F)|)ajq`s`Du)he!aOR?XdXY&Wc(`8#?NR!Mx<$n-Z^jPUzP*1=x9o8E~Skc_1D(ua+#^9iRK3<bn416Mpn#BhtoLIIxxOOO-IVl^5H^y1<~WfyO}bTTe!xFiR`gL$9G1wBtz38CWyU_$O99?s9{g8QHG_$IWR%?TO`+>M+J9SySj_yDt%bC;P)ToFdCZ7Bf&mX%3Si~l<h3WFznXBG0|G|$c!fD*4#!vg`HSyM!b{Lilw1OIJE=;w&^6w&s=4R8k8f-!$?YAD2-M=_fmrm5v1s!MJ4@l!2kv@k#$xfsEZg1-suSZ_sFm3}k6%J4ln@MEsmBx?WaRp@UfqLETe#BF~(azfN$#qFK8RVva@CNJg{4;TWeRO52Awc>hHz_jCC_z(A3)9JjlVziA{DjmM%LF7WpOg}gocQk|$0h&>f-7+LldOY)e46?ic+%h@yZXl%cuA05^c}N0jrA7Us$L759l`3Ka;HD{)v%L0W0<hl*H{#ph_8=X<yUV|H-g}*uzGI-j_7O%&sW61_8KJn)@CylK(BQzl%y%U%=U=4wTsa7FO7JdTCfVDr34YZie_R^7;{jbrc0X9m+rq_K+xogKWw=$(-CEpo%8)ue7SP07hirhaKI)icXNeZ08c;Jv3omSPSv347phYat6?6h%dxU}6sN@RWPvNb7+ku1efiVMTtC)}KL!LL<*wM6ziWx+WKsf}x1hknd@b_7^Jv_inYE$+3x-`X5&3Q<C6iT&)=n%S^d*mTklI3<LdW>t$EMw6&bGL1uyp+-Zx#i%~FZAkLEvxu=30|rI4%c_TlLGGDMtPbzu1lJ)t3Ek{Wgrd|5MxI{9sVm!Jm%by=u4;w+?7z^ycQE5_36|_3BfBOX7i%><2aV_C;jK&_1%!%9m<OQHx~$^v*LL3KdN)@(5}RrSFKPi7x%K8cl&IwmB}e5jC-kCq~t}^Cs|B8mpUnQf86pB5XoTdY4^>iXmNiP+gbiU(J(+5f4p}cJ2eW|YC<|7k!6lW>Rs&QQaRZ5vVm8@K>FyNE`p+t<b2jv0T1A)hFxuiw!`YythTK<9MWxDnzv=r(uU|ZcW*GXp=nYtgc3hc$+sm=wli*LtLc?<EA?}fwT*Zec2QQ)nz6gBwGq)B1Utf+m%sCsA4wDqj-_thKQQ3dV`8wyD+La_C%H|kEL`tffKzrjhwU@5Bc}=)3RCb@*Mo_|>#22SR=bvf%A3fu)Mf{8@1mfFfACm;wug_&R%ijj7feB9kGn3nS&XJRzj+jN#zCxZEDTOG1hw5=j_#Ri;J^fz25Ctz-T!-6@tsB4@<4h>l2O1wxG?0{=FaJKeT$y<SCuX~NsO@t7sVCU(^TYUR^8zkIa!ZxaKU2YFjMr<%+911enbp*SwO@A!g4Y=$VEW_@_@v~6R_GxAZT!j%Cu#8hEHpDN%aP+QNn%ip6G*=-xd?*O{_xIcii;5!GrleiLI(JQVT$s$_+eD$jXFG;zZhFIB)h9>jE(z=hDWkETEBu@<lP#Z=ok>T}DUM9cYcpU8(Ecy3~nX_P}g{yIL@Xj+pxx{Zvz<%+Z(});NHCEBi~N<dLk2533;r&C40dSx5Qd!lb=&(o_ctAJFAif5+lBznmhL;13i_IKq60j{S#pWo|_9z@6<?@WgTAFMaf0+JWw+S-|O)2L>myp4ZqYl@Jj&WrF(btbT~iIf*(Z(gqU0>`bCJ6jrmjYoBXA;?>312zZLWsIQnaA_HvoK7VdPQUx_}ic{_`(?|r3WPO|Yf8XX98nCn%+WT?o<Q<i0y1$`x8If<nZH@FGZRqTdk1Ztlp63VoyMUF%C+{DJjdzQ3<pN%h-_0M`MHoSs^Ukmeg{C#Dt6L*GZ)apE_~ONeIJ+X4N;f71tR?yZ;6ep3e6gMG#G9}7Jfn*a#8H)`iU~NC$4hp2b;k*!k>;(SAu7^sC<i!PELda_%6IS|YG<H_*CFj)!d`2^9%tB}!fQ+NC_gn>0k|Qs=Hgs7?7T`N=s&{SD<w+iQ|{9*hFD3)fm1CvDX9UQx{lDnGS~^!aDjXe{7^20H`cn}Q>%-MAn$N*gKFS`K&x$w8x0YTbD0OO=N8i&+zJFg%7m}{wf)hTGP43ov`n`2L`OYtDGKzgM@aLt31H4PKg-hwWfTPs;Z@TSpeY#eN<lqoy^3xJfjZ1d;EdAo7#!wL=`%GG3-hIkMw*I0Z>ojD9HO?%E($kV%GJX*EW$rvZT|syiRCBa&M|Nc{tnwYdM2S-o_u2X3uH~RDUr({ne2o<KgE1A@^bf5JJ9&g{4h+-il>B}<=>nPS^XVNMAv%MFx%hNJXIvEC<`6$(JF&=@}Vqi`Vf4%Jo_`PD-$*U7m2{+2O}N|P1S7=!hz5~<mO2cz6+Y0OMT0_38$~_%00~;Jfyxlqm9oRG6u%Q+^B|XISfcTg<CY-NjPYP?$juU>Sw*5!|Kio>H;>u;<w967SvgD`~n}hkxND{HTjP-jT>=S9?eRWmK{QYqPAR4BC6$5q!U<UbJA_=nj>{V<#lNE|Goq1j(|x&?Ht3+SoWe1+f`Sfm{aMWl{qY99oQ4XyLgje1)gnLVNHVwmii(9cc)|JsPhsua+y++UQKOIbZKpLje5W$bS>X!Z}5=LB3E^R`4&870DZF9%z!k?{NEb&j|x#v2?_zeaMdaF*f_z;jsi<OP-^wD&}gX(*8Zf}7!1b4bk%_SqUh1Cem}Hpk(h7CUa4RMF@e%*lZ_sEp^XTTN9Ld59YF{7%!`#Y-u#Pl{gvRH9TNN>G06*6V5(~c$X<vf(WD9pk?b&|QVJf}CTky9i-N#S3ZsT`#~;6wA-M9`z03(4v9;t87KoN|2mlW&Z^*Ciq>1j7ee-WSKdF2bNX}Jsl)6@VF?KZ4puZ~~OaW$H#v4<W>Ci!J&cINsXr)Oof!(s|8KA7j1_`<o;NWTl#M;b(m@Sq2tI7lur5iZixJS!{rdm^X$OF7(DUQ3u`*QYsNx62uvc&DEZj6gXqiJxC*SPwPJZ^XVTIqqy5LEXcCzGR?(^HKn(X5q5Qvwbl6M;g9s3i0~)3*AzA0@VxM1Z(cd9vS_DflAOYioLF57l5@-%Jz?LmxRCj<?;#n<DJH&;=g5Hvqi}`ZH8XOr+-LlC%Vy@7X{wQB6L=&KDZ8%vwD{?XNs`rzcPwM(^8Km+bYkI8gNA<|<2S1@H(!V0&;~fI!VPtBEcm_d>R<*Rsayr+C5CE06?E&L^P82J5hz(3XE%;Q$fiPS(Z02?_BLVL7#Kb)A$43#zgRiERrMiO;MtUVfNHE=nz<)jSlj8lTDnZ#X#?A`IZ<DtiRYe80D-T2ZMRIkrZ*IEEFr3`m`wT7-M25%B`XwT!8{esEhrDJdBn{dFSd`gzP#$jR^RZ-(*$|Dt|p2pSq)7!x6s6wDFOKZm!L57Kg0a*{4xMBRe%&?;XdEkP|JnfGf|)U4d<7W%Htkrpi@V<|-JzQPH<>v4z?eG9Rm?Mi*N(Z537TQCy9#TLGZ>`no5PUrIku~G9AD{dz3mkk`otCdn)Ti!aFxTtqPRN1w`oFYT|cZ~JTDKNsg(<6h3u@kC9)Fc1;S2P$&keyZQJr&r-{{_|IL8bG#LB%xI-FrF@*trFIDQUpZssjct+$CA|``14D1XeO6^(@(XF4>i|LsBS)J6ozEn+Tt<RnuR!Y|`zOTNI=%1>_PR1qr(l0+sep=ldZ+A(vZv0s7E^?0k2RA5V54+TRSr;{GNLHaqP_X|3tZ_cy95UTiu`RDk?U?OxzY(mg#g_YV`Acy=j6Esap)u|F~8@@>KCts}b&4@VLX!lG(2X}D(YWZ8Z;-SdV#Ev0=;M7>nYCQ+fmh-x6>4q4F|dfLi7lflFoE{HQYnPX;qW4T%6!BIv$_FkE|SRiz6k3q?!KJc5J#|_JXOK-$l1u6vP5ibk@b;iMe7KmhSSeHo;(SrWECn#j5*y^(Iex0WSkVQs(-gJKrA1(NRgj)Lrt#?Gn{ZA#YaF8-mZOemo(KUP|y&(6f1g?T?-U>nF|7%|+|5jOIo`ePYglTOu#)WnPXlPP58{ukj>_($+0UJ}y=Iotc>buSa8T?4<)1Jo3q2@S7zi`36U%?{gcB!lARa{yBy^H_&H4)e9$WUgHN;7@`OTqKkYXJiTzX5|-$tum+dCG$w)d6=m&@zcsfY7(Xt3A{rNBu2~IJklnehqAfC)XNJXR18>vIYB`HoF<@3{3(VA1Fg1{;$Nm5um+j3PQDz@52+O=dACH|J!!?B6!FEquO)vr`GG!>X;z<EuHhCjnChBlvC_{{8mzbeO;GO_Nju<66p};PAUm=3@FVx!2L+D2mLq-_=c%T@I?8}xoF53XQC^87056Usb_c1;g8ec|1Vte&myFQ^(}cC>zfvR&ST*P)l3RqX4Hz#fYp>ppj;lGH~oL`$?p{H<uyxZzSCr|dPJQ8QafD;+5}$;VeFNpZ?DSgRVh%UKnd?FCSo8NJ7@^<X$#wM@yKwzkJRU@@R|RKO4y`eYdKY`=0(yKQQYM`S~v)}HOFbABvm0^g0bn(gZv+@4lt|lr!oNrSQZ6T$I+LL_N$AS-;%k>xi++UkpE!HocraBmN_4lB!Pl$(K~RvzlQgMB!f_4b8yeZf-zkE0u!E+D~U~h-U|A>>)+S_XOa+mkO+G+nOKovXavcYhJYSmA!x$wiYik#Jbx;IaR`ioE2y~PfL1bPO)32xq>KuZDS}y|O1ds6UhSZ?jCcnd>=HLq=#P80GrVXQIn4~D^%@{MYCh8i3p#H!;BJagfs$<Aq{4iYJqyO6^1eo1pn7@5Nnppd2Kw9%Ndq!)-Ffb9Pbi=Gj%{ct1IK5Uczjwjj4z*{<LcRQ9jemXp}0Y8xkxoMc<sJi7obkY$Vj;XK^Qh=*#Eh@vfRWymt!5)*r2(Qjw{>mAEN^@=m7U_*X!(0bc~5U$qTuYT39lk*ycN$HPcOm8q|g>I6DB6M9udQ;{dEj2zBx{5Uz`L_~|t9^agljG^E89njkX&Els!zfMHncxvSgm+rHo+s>_^b3*TVbWRj~>nAU9=br*aTaLJV$I7bToGx17>y$f|ZJSvA9Qwe|KLeI?VnRL*oBU^(m8D$joYu;v^$GVxfo7qpZhG-X2QJqZ3Ll1yl@}BM+FFr3*R;byj7Fbu*z2cN)NoGgEE-0e@i@0tp`;fvK%oWV;suTo~9{}b%t+|L}aBkl{&4tb+)EZ~xe)@VgrR|BssLZ5ds|xbF9+lCwk<zDEEk4=8l}?tO;X>+<_MGE*+yI?utoO*z?Azj)Ys1Y^9{EuOO{a5@)gmOQVzgcbfmC&fV8vLpXySe37dvJCxbG6oI$;N2oNX&TRy*M&Oz>=}26&_ce{&#%i$OUwq|@rFoOdHKR<NXlkVX7*hnx=>DmI-wC*W1`0I?>#;L{4Ms&7d^iNJ!g#l=GJntx&S1ieNzWVy(HfF_lmIiBG%Y`q=&qgkS&>hUsVJJFUOmM1@1Cj{BAL<`C1Li(pab229KvdV^{Yy)cL3S2)U+X$S8%HdjC=5i`P3BMvZL~kX+s(^~8yTpL<Cc{f6+l!PZxh8a&x>Wqh$qX^gTFaAd21);lWFVF2HHU&fW(`Z7srFYp*z9ST)}(hyQ8N|D#!L%#?#i@OKFUno{^j)4Tk|q7eiT-hSPJN|)fcKj3HTJ5BW?CVTPbIkM-Dls=pGg~G9MC2?^O&Rb%*rZ%C)tgjmR^UNxT1-oU9iPp90o4z9gA&72!Vda8PH@g`RCepIVB@RO7)COHoA0PCU=e-8*rj6g+&gKqua>*P<UUxQ!J*=%*JLsQ9yA1MjE|P%%rfg{w|-cD7=)1WFz9RjMfp=3)dzE(u25D>Xcpp-N~b(t}4rV2W5zk{%X#!u!T?mU{4I?zCAyxvx2AkiPhRJc+67;%NlGalA0E>i!-GCJKrm#&^#<*@kTfsac6t<T2)Cv9S4K4jfv0|4q(ZSUezffA<`39WZH+A2gtrPE(vDJv8ulp<_6}{z`~_lE+2q>h;uqA4p9`R}Vv_V;ZF4GuiSpPDu7VqBzq|or<Q<6Dlm{tGBQlS2PMz@?qoi(Kw*3j7U)~Z}HFvv3SH9E<`sGx_RY>Rmp{DoesC>g}2E<rFS#Qql^PhM+kRLIOI+n98QQ$2T&JKH~sQ+HmkJtVg&cQ>=iipQ{*$OTPmO)>JeCMLo2n**|GNOXZe?coaDo6TJ-rYER?rxO`MWu)pHY@e{J-+&25)R5u%w0)rj3JH7RP<VkxOXgyZ_sh}F`w2&Z;dpe}`*K~;@%yg3)ZouzFI9w(-|-sV$PXaNqGa*6d}izqGR$VPiG-~x}bhjfJf69+xQu?%rzq=}geq&rJJs+Xy=5KE$na7q%zFH&J#y&=<;Apley%XT!C+N&O0gvC{|#nJf7U60N)r&R?*#0?McXaQAgCnXd3b4<Zastvl45ssHu9q5}{Z{hQ!R#t<4LgYl2LD6%a=h;--lbN&fa6yI82!SgAsQ7|%q>fb27t{ixrE2sn_I&W^O2?uPY$SsE874<b-39OQ>0U>7ue`aOwOz?aosc}O!%67CDr=^|pkVYZC;hCR8Uy#O%C+d;HwdC!s|pzn#2iJNVEWS~=2?`r+j)00#Id~~Tz`p526Xq{@rJ}u7VO2yGqqd>$R&@syl>?n0<fB=wvy8dv?Olmj_H7=H9QLyMP*4UXVcf}J^7lmF7f!-D7kuQx}Om={A`(PurW7*wb<w}M#xb&{9Q$CBN}1;Dlkt~Tmc;ybeh&9av}_15+V2(j4^rDNU>(psd{Mn55^I(tv9T8<QO1OPj2k$xMwr_Pt?;ig*j1NhJb_d&(dqNG?ly+%o{3ZoTxr#LAI!97G|Q_3i^|$$z>$`$mLWij704<{>M}}kjbeO>L0mBU=2&>L?sGQbDc+=tMI-4#~bnrx&g?+1w$AQo8`6k%^Ku}h{D=dJ+d8q4Vtwf*4$;Gir4Z6+g023062^TO@Cf*pL1Uz%gD>2HLMa724IvFrAy+RdD(GO>Vk=2CL8bJ++hZ>URXc!UDGs3z33<lg4GqPE(TsK6!8)X^G_&9QF#?$wjS3r(#l|(%3u64f?zzn8_m`eM6D9LS5HzbRRGIy_gi~<qLHb8hN5^;Zfg$5n3~E3F)Z+o>K$unrH^>l94~VEL0Oxp@V}*lYe*sMZph~T07JA3856>nPDSLeDs1m(CJI4&yF3&3NAvclR*%+&)Yyu!zfA@+ayJ+6);eRrvCX_BzV-NFHQeAKdLs^_{)c}0$wk~<EM10((ZzgUS5NR2BnX2cWARuO%DSWO>=4=j9B>1UF1h@rIj{nmdwm|uOA_1_5>*qE0Sdob(8QwMWc>dBV-+@*e|xtQN;1(_s7`ue(TU!57aVt)sFPwDkNI?}5_QHRc9G%)fMZr~WPqAsqhAM2vrL@Et)XwW-c0!q`6r~I7NhP3isQ4K(ue4dG-|{%=PZf%#V8%>?ZYv2+Bz8EmFfEZba6Vl&TntDSD6E62(9pzb;@gTvD!~vHs?Ol$(a4<Jl`N7w0L0PqGF{-t8zKl#>HMG)(4D2sfa)pW#hs?6nF(k%~n>{s0N3R?86qWcLiK*qu21r&U_+#Wxs`y%=R_SY_(}z+yqSWNY)Z>P3oYH-^ZZjB*M(4R*BYkqFGW3ea5Z<DS6nB@V)H!`5KRv*;R@z1I(5BD|KItN`-g5-V2L^HAZsR7wjf+3T<5eN7zi*)GuCz<>y#Dl`95dO3?t#y@$%wd;A2k{{=wjX1%v_cD^n?RIIrD&~$`o`}rh*BZ;2*GlV30o$dvj@nQT*5^lI}ToC5wfB!-UelOk#<kAKiP7g<yDBC%gwCQ*^G3Bf|6Wd-86q%(=K6F@W;6R_mh_g@NFQ+Jk6JMw>rjokfSi1DtFkrd;>Gp9qnz&u{Z=M#+8#ySqawv--k{TXx6tQ5gQCE1KT|56TTvKHmq~@ykq^W8~AlzfYUuk@~ixt?+fjehft2uW{dDCGyQu`iat%_suG$4ug%O6R8^=1&X=l)p9H(;b&P0SD(MhEeKN|%0+vJfVh`_e*x5m?DZ?~+Pqff+`WU$_<zZm?(3Uaq+WWU$YKg+u`|dd$Qibw9SGWx#C%X?hYQ!un-|F1|?3f|ZEuvt4G$;c18S!x#<?&U>0^_E<F2>qV#BqoYL0(EIZ}Gys*!*hbbB6rc{zMR%rv3R7pKnPS8u_wt6sNyEz4C1}GqD7k0<HHyR&x-L025(zU2Qk!8jwa!Dy2514E9(cbKk_;-109xo(5Z-U;*nhCuO@lWVg!?AJj)oNk!z|rO5Cy5+4mt=`&^!0M^(Mo-Bz{b#8P`W%jBL~U>nWr4sPd<n*}@Yf!Df}YXu2l>tPgS3YU!$R-^IIxhIBjfo5t7W=a_Xm+gyH;=O72y3^-*28C;9|@B!BH_q3K0t_0vI-L4a*ADLQO3KuQ88Qy=)b!&EA_+7x2Ut&urj5N}v=oOSHgPSA{(=ASW-#P*OySvK)?v(!1RDIUqRqV@CcXD}#;=bqq!IJVvwP@jL5P?J=VN)w6m8}7&uJe^^oGQg);}L2lHY7ZyX*}CmURHMoH1GRLxQg$Cz0{wOUQX4qdUBjYmfaeE;@QpkX0QyqZb+xD>EnbW@;h3d3k}cL^j;Z;DX%J5M`>>ue2VjDy2QO2s>xgmPasexq{8Q0`rAbWO(!?wI&Wc-wm$*K`d_Pf)lRlG=zT}cQKo0{IMUa;gi5%Cs)Ce@#2l()gr{oSxUE7SaYOB-8oOXNU_-Dfcj$w#YW5ZY%b_Uav$kYb<3+D_w@jZo)ptv)-ev@lqQ+kJGqAiKfrX<Du#g5E+y(0j5&L*g>V`uN;)o@zb7XZGJ)^5JSRDe||Nrtu3{2esM!lQ-cT5;<u|!1r3RP;j!etW*lEw`%FFHMZA6z^TIoLN@`s&Q!{94B`Lk1E00O{%^as&YFZfF^t=5uIXFpOuGF{64rr=J%7fRo^#PqIC6<fiUU@C*TyZ67x<sECSFfNrQC(K^JIq)57tnv3$BqX&Zig+k$}^R2?w-o+CoiUR)ZKlR|y4j|V&GzP3<OG-?nxH_3RbFsF-IgIk(NWYtz$F>xxXAIOu<6@-)qE3!rgP+X3Sc<qLLLl%+joz9TYM`o6;vvOf{!yJm+ilee$lkPUwf~&0?ZMv=7n}QGJy51bve6x62&1SCI3R}3S>(VP^%Px_P+0CKr+<@TcA%Cv@ZSBAIK49;nu1nQ9Tc4Oyy52OB79u_IHmav2^wP6C;9Vz3dSZ1PH`tBcpsHWSl1mc%WG@CqxT&iA^zRrjMNsTCf(_55gcBBLlOd@7+~Sy;ynH0Bd`)Y0&|o$yCsIYnV|kRiMB<U)-$xVV2@O}KDUBJa=T6TBS;1A7zv!PYd2$E$7?y}+l83s1Hlvu*HgW?JA>UU(Bzv&-2D)<dR0wdsjCqs+sn<rj@%<O82P$D<RAdbBLIg58=Z*@HL?$WeXPO3BJG9+6H1>1G|Xmy_EjSmAHq*}jiT^IIq#OBxiWxl@`nE*FSbgt<v>;rUtrbM2p+gsRVOmbM(>po_--)j>?9W-SP#`*_JQ|!<BfP;wdEG}N5`j-u36!&g`El6rTlJB{BNcpr%8Lgis!Yr&P<!^g%oKE3}h(YkmyJpnZ$rKK~%el)<EjHlRaUI>3^Xl28O{;2EDu!OkB0lj-L=x8^V|$7#@AJFo@Mv>Roy?lRu{Mv}U%Zw{w?j*$<ZV<Ci)d=Xd$VVO=x%h>=Bldd(@*5d|Kda#`0I=0F~@eS18~{&n0zP0a}z_;HbN6xq{W3LQI&&dVAlgoa0-*4hytB%^?7--AAX!%_&-?IQ%N&rOLQeCjjY0)94Dr0?`ut9T+ryIDKXhDU4Gk9BmWMli#Yz~#p<n)>h-_#j#~6_vA?$Ayzai9Q2)z!`~u8$Ih*>78?#Dr5dRC2O<vI1~8LoOM^aX(t=)Z-r*_*9pWuL2@vZ>~C|-TtXTq6%<caQ67hR!aG~0^fqlD%-O0`@ol0^q&ErK4r&k-wZnxMY?<Aizu<Tbo31m<z+!ym*{MwzMtLR`sh;b!m95iRV}~9+lx5C_{FhO!)Fhe<*qA%l(#*9CgVP-d`0E3?jXu%?2V(KQtb$07A@rUVKe<PqasCbn9eoU<i(=Qlsk#2WC$y<wthB8-cT_e!#d5=n3ELwoEB4BTZewdiT5?Ez)2RmV%!vW-u(L7L%EC#siXeC~?O$W?YqN_3q&TbQ5_n$Qieqq=StoWs4^Hq!pS}MSZEs+A1Yl;YWT{;D^>b{_xC_)aE^8pQ9}+yE5O}lWkI>>60>2WVMPcBt{GDJWHAq^mG|WAEq{Ur1XaMhxmym9cdEHsc%Oh{g94Z?VPiE^oH6jxHJijid`0!m9xg<4$<8*lg6AI@BLy@Vy51hw9-0`0E2RCb`+*k>rsLXn_vig5yc4UrX#%DYIPy3+sY?@>T{21N;9ndSs>g9BDQB^Sxp2EeNAh$Cgo(P~p2$;-^a)g|vi;K3RqXdrGjJ!o&iS^2j0{X7Z%&XI&nek>LA>#>LZXPDedBi0_=OCONbGM!=q;jN*%c$UJgdmg_Pch5a8R>s*I_^A=K*2J3^H1X{dt!&*SMv5&3|d8&^Jtj1=u0h||GWBt*t#Mn8N%~d!K`C~R1*i|o&b!o<w>pZo5q3$h>kZ>sU(l-IE7saO8Qc@AVLnvYy|xmW>)!$6A?XJnkUaYb@07gfg?q8=U>g`kr_$?ZV?b9tIE0Au5ED9#<q_37p30aLw86{6v%Mj01wI*9^;#=4N;VT{<clRJmdP!)&rnO7znnQoPsZJQ!0-2S78vz8iU5R3^d$VIH%autZiFUKzckL{qqMu0Rxv!qr~BDEBGXX`wxEg>`x;DoFTJ5j#R=-hP$&tMozp2#9&QN63@f_ADCC06{^%7TI&BE=kkh3w}N#ju6+W;P{okM&CK{|cY}CxUpiFI`Sv)?UCvKUR?pIN%*L2Ee@SEJg1?KG+@n*9Kl;RkP-JSN-%+8$!EERuH#>i?<$gJy|J=Z94zGtD<En$1G}A1<gGAwzHFicygS_75c=LkX`c%*;ZiHQ<X8Mg*+G#ImS|1`yoFmrY9oVzE!=0?9TtQHd>>be+Rq^tiIzGC?ZM~FoesBAE_6H0zz4pUhTYU4h+sy>p1y2@`iqa)S?%x$_AXjx56x^bBNJ{`~V_#2Kr#<HhJ{yi=6Uk?$n+(uBm~q8KIYD}MU_293j)xqLgj%|u`yJ1L!3Ef-a&fbsBqCfp7~bqvmt`{^1p2UA=Nt44%5T9AdUEOFH0se0AhiC4VT7YLP1zf6{=KLACJJ$!hT{Q8fE@}cyDo2tFUI^1bXCmOtvWWDA2uit6Lih4Gen$?hF(x4w!F7#nFC)4@qC@#!Sy<#ecoRvs_eG>S+w7J@s*$*Et#`0>{$NykOqIlceX2~rr~8rjC6Lhtadu%NY<d0xlo|3%Y2~~8|qIzHm8%rkmNHei`R<KMyB*pu4l1X*xvy@n;1agsq_$QNcA3M(hff>^ql04wa*6gdgveoX3kAZH%Bt1_6d~#W)aK9sFJuS9*9%(LEN4-l|zw-ceiL(zQG!b1U>x4q0FH`Ro5jfd3M19t2IGIhfJ~4J8VnEh_vD^!7q#3lwgj?k^Ne{VAKWtbu!^z#~LC3w|K!cw35`ie5Acxc%Gfd0rE?83Yuye2>T&eCF1Fnv6#@|<VW^WeyvTOe8AJS*pVYl7wiBpnmn@1bdSpk)hYlW^W?{fG|8joQr;4d;g4lyladOS@kCJ4j5*MA5d(LC9$Ax~Tk5P4RWJ?tXRyx9S^4%anP=}V*TDI)Gf2$UhtLK=%aOodx<!7EiBU1yIJ7$4g@9BeJ~0q1zU}%kggieYx}JpE>KA2#c?=aN)lSIH!=oZycPq?}8|PwRVTWhY7i^sasFM=4Ee&{;5~H7mxJFH8&zAbNj&FgHpDvvxM#!ynC=A0;3hUxCx$?hHaXm{+^EL1L^$9))vmjttgYW|XG9UJTW{3lDMk=$Ld#i4SY>|$>JP-LXGsS|s!otd`AGAUQ#HY4>+!+x^KwgIlVuo);%&E}>^c9DdPTpdS4SUz+oDL$Q7|ZHK#+ZyfvA(`YsoDY;KD0;&NE!R6QU@5<<pC!SI#@C8#b$gW7G(;)duMKo^n+85W6X*YWjx@Pnm0V-SFMGg#1VYln3OU%&vl$MN#77uaA;glnb7-`O(vVemu0it6!JS9g^|X7MxM347*W|ypH{#r`W-ZPtYONu8`72m(`<C=XGuv*zRfi3*7%gK>V9A(z7GC4kp#GP*vBy=xIH_pECeLZ9+x_%TsALEi8}-RakFrDnezfC@pSM**h10a?5#5^hpheR8?sdniU=T*40d(8;px&nBpK43dt^@P<P_&HPEHqJU=q-^oe^X|T0h=5sMXQt@EwmmAAQ*z4<|=}ysIhduXxwz?Q==203cl$Uys)tXB`-2Xk$Sgy*Piffu@}2X8mb*RCtH)HO5WhjNRrLyUYsWb*O)zRw|36d#rx&)fGh8opFFxJcaAd)%5hr+Bv-K!>6K=)SMux{&!%aIM~+Z=*nJ-6`@d5=CuOs8+YmP)$wRgIFY5P+cyR+uakduB0{E?{gIF~QJ-VPJQ*2X_Sc7qP<ygRC_Xvf_Yi|;%A+u5x(Fnncs+U`JOi=%-j{^7S;>`7rUiNE;q<+t!7iN7VLtdKh;Fy&xXKJyU_lApoeM<4W|fA{wp8cU!uWOz(vantKD<wd+omwjrwooONX2{%B8W@^D0lk3BR_m?H}!hZZG!=35IZXuaW*4F^Rri0J_VbU(}mZ~eS?F8pyF7xlgJI(Cv{co=XisEv4mQY5kXgvvGhRi!LVlru!)TMIu=5u-^-9YKYKW(*k2wHEgx?w(l*?HAQhD|x3S>Rp^%<rVp+E`eDT_dyk}ErZ%7FLw=84($A(deQvw=XwfF-PJoFP3ND<p>a}j7M;}|=F4@5NiQh-A;EBw8xHOyR@bK%q_D$_|l?M2C8r)HHrvfngJBt7=55%tfh+U}skM0NN;5-Y+#77zC1gK;|l`Ktd(1GfvJY`opU;J>sN0_={7plf9$YyAv0#UziX)BttLPx`3f*)516c_LmA?5JDTwmyMAzA4C4^Rli1J7AywrT!@f4<uMy!V|jc@XUMq64cCDwVHsp?K-I??u+dl+^%F1sykI`5j<JDVDMwamr4Uw)`^)$=<2xDhU1O%k&G3WGOrg4penORM9VpSa*Yb3jSvsB4xpLiR!7wOqA3>IqApS^6fb^OuorAMUhR0lr%U&S)xCDtP0kEQXw?A(c0Td5S-Mw-1K3;_XQ-n1nqW-BphN6+w@5dL^3IgBkz)X6GNhX#<&Av7XQWRuZ?Su5%l@NH8)ArRb{;FQ(7;oW#nuII;=z<s5`p`M22L(C3G7>(RP1e9A?6}tj8Ly-6L$|;bNR^<0qnpJ;hs5E*o{d_lUj|6x~C;O*3<hSFAUElQhp`!yp;GndXSRm-&=D`j5;yiz{Lo>y<Xez=%?tnl*j5bz^_h>0|o_&j<o%G;#hIN@Cj24Ym2xax*nxKVs}ZB2{_WRGZ`ijI9*`nwSAcypIsC@W-z9JvX?-jUYY`Qn#3e~1Hr2KI&EW0nVgtva+Y`&yHLeXoRO(^GVVSm!}cm8Q*J7jqq$3VutAqO>WMvMn+TOdn5Z?r86@}$ie?007;WDt63r)iZ$~uBAyH!MFe-KaB2q1OUeRc?`R{dLNVGmpcuh$2vI2n_LQs`0@1pU7I&3(o4QW+5REf0`<2ZCI(&wEZn=oZy1<V-Z=7jMJm_6K;DeQr5@S@VEmE1Pwsv4bwH!-8ILE03`In3retKxK>h69`{gCK(@`a5ru2W6FC^o~yuZ$8{ye%KmHvrfzA>MqBRlBJPp(va?rNG{4kQj(TR)jAxauBFta1Y-UEWVu&F(Q+w*NJ2(TEG@Kq$VE^niX;Y%=kswi7_$~h>bU@_#KGvH6W_F~rb?rd`)i8jSe~1zC*A@UAHp?w>f}O`Q%+fz74@J+rf(XjL<>NjLKDRbKrxHElTsxtM+<<U0^Z;X*@23vG>mhcON8;S!k;ft7XEP&cUEPap{I#saqG2f0lBF5<+p{*y?Ucm*T{`(C-oMV0PUqpXppnQ!5EH^K`+=T>evOG@dEs^8(J&yz&(E^db>b<q}`c%WEP`Zx5<EMaSq|9>pqHjbA*5DHk&z8NE9-JVjF`JD!BIb2N$#c?kYGdsGO=T_t-|1>h-HmU_6Fu5d~$M35n2?`N+2?UaHLOh+OQY_KPpY%f1x*{Zb^#+($i}ddBTlfd6+70s8(qU#hbcMMLrfjOkz5E;1BG3E#Oy!EYob#(72L+b4|5?QsxHHeUZb6)EJS?_qSsf`P%ezTRN;F#73h2<!ed!3$%0H&a&yq}XF*7D7e`CO-o(Se`J4s|CSZ(<%nH<*EcYfFV9}#=x6;$sxIQ<VtebuZ$dst&XN9+4n0Y0_z86w{4u>t6@6%o~v0P_htH+bXK|RPv#<uXA*NA+6_rGeQ=6?T4#vEO6Cc7WZ?THkV?8c=Kx`?JZ4W8#?G1sKYz&WbEISb{!&wU)6T*z$trxC$)@sJS+7n8&kd_EwMmq!ya+yrMxn*}Hc=Iu<m)mDC7oZmGmQzC6gI2KSnV_!7^A{RI8|YM8k`z<;BksYG08H>GRO0L`z`O>3ya1A!ID4*j{qQ(Ll2&2UiC$-CQz}{`<fvq9Sh>4m#oQi3SSBNT)2epL#ABC{o!^*juUirMN<f`9%k7$GeXO7K~$Q+e-eySlu6-S`YmyZCBI-Q6pDjv|1Fw&k#LK7RgM?wO<HYjF|>bh(j$pc<GJA>59u~narnr2^8^S04g6rS2e0SP!dE!7VFlyVyP13~+nse=zbDqoTUwWr!{|c#9f2{QrHsLmx(w@JsuqLlD^q8ocgU^XGG4o-W!UhM;-DH7%<pAI|L(LL8^<?**DDYWcd}xc7lP)^#IVL_w)29`@JzP7z8x#04GTTa17}nTW0bSecUxdr;-u(y`&6)N`Mj!IDe)CJMBlcMnox<jW!W63JwJBchK06M-+X0d!=7v5Mgk$0x=^MBPatl1tGtE#9-FQwpbdMLE`A}*RZsM%m3Q&~#R+xe_FiKi#6KbuSee=FtP5jSIq%O6aU!ss)StVM5m;#xVs<?WU?}tHI6~p7;(AR<JyR@u!wybISWTu(hr(K{4F#xYipHAiLm{=pRup>_k8m?j!qq3gD%<h7W{_}FmWTb(!XH;Uuq5rpKqE-VGHvf}vg-23*mXOfRtg&f^P`sb=hpe-!MfLlhxF>t(ude~sLYOr#@zp5kK-PML)J{RhfNMFo4Xo2r@IPs95$F)G9cc9f`s9CKRCe+9BTx)y1bwo7`lHGwEc|BmTQ_p%(>~r98OH|$CvVo2XC5j%`=$YpbdRDWV=sN?#{fMlxNgx9o=|fk&$Da#DS^Cymb?xjiiL&s1eEg*D$QE%_}xV3{SHOY*J_G(X^ML(XK*bF7{DVbRlCa%(%Krsqayjfl=XTdSLl!{003LXPjT7dZoXlj2*WFGGkA0w^2BbORx98iP<4=$c&>XHI63z5eehR${l~VUov0o5~#TG%~Z&uRQeh$V=O5<yJyouRm1TMO&kQ<+rni`$J0D#pXXjLB1IdwU?#K#mta*<PH)R)+xU&~*(%&!vS<`iD`2*2(WO2S)^-#vw>S_SW!>P$UbHiZ^$8U+bdk)gUN^?&A--iu-z}EvlM>_NM;H{Otxg&Jl$u+<2Qp=tkg^4c>Qu}wv>abcUHkmBtrv`ia>(&-42AwrN9GQ^w?=Xr-sijpy4o^xGrzzCD=d!KTqanv6OV_rG6aA{iG@$U;>u@8)B|)xqqV09-O$A2u;S3?wpXarmxfhg13^<s2J~Jdje_f!htnp{)iOw#Ytq){Xxn7J0|U1d&hE+nu@)R1bQVBYQw@+gh-)s{GygJc{&u>ht%083nTmmUOh2(Fbz69n!|q?YGR5|>o0Pv}Nq}yPmF(jRO0^2XYwNL^+#iff(SE=w+tv`i^h*5Yxo>>_EM&-0OZ2zVlOik{wJc{V#duO=rwkT&=J7h6@-fuBGkFjf?odDv3r<s<Qx3>nYALnkw@WMV)5*N~J%TDn>{CYLr<2Ou8w&rh*Coo`e9U&9V-1k)W`4YWCTFZGgTmWnm-UJ+v4fcr%&3>B=ZIyhrFAR@;u9F75}vQ=R!f_TTk{>-C*orV78ocTnh{x|;S0s3El;#i9k7m|ufYAYa4)i+QPO2lm_|o-`CB^VYoy=;4NnruZ;d2KlCJT}vXz@neV04eXL!Q~7*t0X@QJ$=u!}HcH891ecFixi!-fQu3Ts#oG>hCWb#wjDV#<_=KjC0{3+zL4Fsl(s4!l8;L&59=6CtBmlB(@gId!`)Ty#&EWp+|^2pQG?q@caR<Kl>v&+#h&4oePn!$Cn*qHcwrq@S2GAwrvSh7ag;2?Fh%c-PLQ%rrT|z!W*+9*{&A710SY(5IS*yIu3zoiB_5BxXxl8(q!P#`z>Ax@SRjD(G=t=KURd|8Ji#*4_&D(qa*(2B=_zL$6zDl0c)9`RkTjy1rq|$JX>8lDUmwbjGOQ4I21rqV3rtFSA{P5TlAw*9x`8+`UtpZr3pX_5}!tQGgr-iEtO4;lLUka9C~k-V(kPC&i)e%gPe=VnWHWVLHfjV;u)-QTjc0b<2M|Pf$d0baU$_)+tEM9hj!2fe{-GLPL0|Rhj~QwS~)eN}K;li4uwNiw#%?GnSbBxG=D+?qc@k=!Ui733-%7R-m@`0g^pxPfNZTN^QG}*!Nha4uft0oZ+AuaFm?9Fz3`TrMc>oR6aMSdK*Rs0VOPhbMT>GiYQ8Q(kgv?mtlH(=J}sk6k6BJz=nn_&O^bnd1=iD_>wbec@B3Pig_h9K@PMq0c}%?NwO2nc*FgvUW9GhqDNwqB<nnY05-daFEqMBA?=CJO0@@ocZWU823iIgE)L^w6)_ASdZ*mc=GOAonP4MWz-RJ1`ZBOsQO~EL4u7EZVYPOfE_VK*4<38fI`U-(JTecB`N%Q+UY{okB>l#a$ph)Wu@sm?b9ZkNqH?YaMRLcu|899B3o{vc+{@(d1Y}2!mz^WRms1*qa&EbJ#*X{owyu&e&kMZCEjL?dOl0tHh4YRNmyF+zwZs}~boAK`JR-XAm&A>RNq@qi$`yhXOL2}sb?0XXr>>CRp40#_>G$q6dr&me)0B()1e&vECO_VYZMwCi+<Sp@B1jpzXq$p@@_O%8srl+@BS+-uGQ)V_HXz^FN&EJtSy-z~SsQoU{S!e=?W;`f8!(2@gtGk4+I2P|1~$_jB`jbCalvKz7R(CTKz#ykq+4nEt=c_QWhr%EcF#I@SdH(e*({6*Ih@B3S*oov?NdrgOse!&#(`VE3N#@n(R9l3|0;RNWNQ)&KZyKKyDXIRM;eNYxrn&P#<m>+@G3m|UN$~w)6@;mB&bV1qR_aI%L1giX+fl7g@6ipm6Er)fVG~YEdXjl%I9?yQ4*wP6j7f748>p&!>OixC=`F^IWQaY3f>q9CvlBm7;-h_St**pqJY@RY{ByJIMbz%(*WyXGgu3SIK7~FEIE^jY=3bgO`LirKBC*|xTrtM5m_AytFS-Rt!f1cw$(FN58{?gqcMGS>**G2tYN5BnCMo#&SLwKLf-+EUD|Y-&Lz8ykN#-zS;gL(=1J)EP|~3Tr-ZCl^TF?upok5lpP%w~H24c34O(MfY>AlN0lm)S%4lE<5myF9Tu@GwMx^(%0B_?{%{~m<$@xf3+I+JcdsqE|joW#?t{}o5YmjGA(BUftx*0QiN~%y-(lWo|9ws0t;}rHJ1LkF<)=zK5qcWpm_TW|MyF-w`Ox%CF;X90+=hCcfnkjZ6z;o4zy&0#>j~4=I4p#}JkoYSTQPAEgCE|TMDad`Ii7Zy&oOhuN5t%AOM3jw13hW)`CUSQVJ<dDCahX3MY}O#Gn(z>8KVN3`ifS5Ul0(x5T_ixCW+RI&F#^T5&i)AJ_8};2K?<}!YWEYt!I&@dZ}6<G3`x_^eXRrI<pkQbH>`lFm8i}j&MjAvSyGk1cW+}6h2=|6_Gv%1SD<@lqZ?%<v<^s)59tUJHn2*-l>YKHKPjr=<d#veBu4oSy<OLi+lo|{Igl(M;`HT6G^+{no8)DFdHlaQU9saLx_0iPB#`Y~u!wg(*>YwA4t@3|9D24o@kbX-iE(%+wH)7!>YHiJtH?0Zx!=yz1u(u#XByx^QFrKlaY@__0vJWE;IeN4(C?SBHF}n+YIxM`&^NgpHkH}Go?fc3l>Z$z4rMGCTR`6q-_U|%yBA!(4TRq>$5VXXSv&12@}n;=Gbaq8GLw`sb~C7_J|F)HxeQqJ)x(Y=M!#U*BczGCEi_Ttac<y$I;9pUwFN?&24|7cuoA@Av{OyZ07@9adDlvg*euO_r=ZgQF7>4Rz@Vqdb32lFAkX)sDN*}`1f|k@-tuE>qQFKmDy_IwF1OQM&y|n&#H{baw095CPx)pVKj;EclVU&X7~O*FhP^`_#yyq<8j&#%kuvY5qSY1M2UjUZ(X^!kj?-R<n}pdH`KI0|p;Dl;{&?z<erWUnt{RgDbIIa?A)m&i1|?(&^}zLvT(#8)rtq9K@z*4<*Q7=CztfpX{%HY)Zt^qX<`HNyT`)v@bg!)ZEDIQ_(GF*k;md`@#>*<a-ag6SMd%aA4jGk1Bdc_yW^Y$rznuhwHe<e)fdQJ(k&0jc_oaJ4$MC4%t!E)flM0~%iE=o;FEd)RxhL80FODp!ZX6al)$vXDB?miI@}!hnVIs=^C5#>crQE@4sZh5#=`f{LIMt7mTf)LkIQTa?9QjijJ2PWhpovN<13=C*C`j2kcnf3>;$UKVW}*7qOWEpNlFSPe(X*3umm4RQXEe1%TQBp1#m@t}Fu1~=e2}5<5V9mV116t;gLsbrkEKFvWvC9t7&jP=BTHt-t4iZBOB}y$2j{+{{q#hUkl6IDbSEtI+HN{&B?S<`Ss}(UxghU3@gE0b3F0~i3T$f=<%Ipa-~nc^+SuR0iJr{hz6@zUB;ZurQox1Gm63Bu8}4xUh_}UMlHfrp{oegXP?4cmaoSUc!U`HW+P8gt+RE@vIqAp5VV&~ggSIvyQdN+~Da;mtPl=#$@G*L0B}h;oT`M!(zl9{?A#1l_Iik0vRGr%H;bo-ni%M@&JzQ^l4=)OetGxE);pV0;;SMyO=UT!XM2UwsU^MBN$g@u?`J_H;01(c*Xj|K*0Lyd#w!SM`-VHP^NJ!&>zk_#riN3qvp0kg01}qZjM(g^0DQA<pCN_uOA57uD1@<@Al~i2Q#d`B03W+{4bbxzbs6P{8nXa`0L8B0OHD5gm01nJvj}$K<MyjoWc|zJqV2()vKifqgdyCv!t*@oiCazT@%Di3oL6+00iQ>30-hK1>m2QL|zO59+hAt&p<^l}E7kt!T?>u@iwLxzrFAh+8R8|2845hE0*rNAaMSW%HI~8bATv{rDZtS<x0@X}MhuQ7_C3n19<b^xzW>+JB>*q3;YNkqh+a&^_rp$K3d46OW#JU!<mZ{lmIreOj7Ug{pp1*;-=dd}&8JL4`J8ZOX6HMzFjb*<0%2-l<E<)EaZ1;$(J%YA&IVRgcP+pGnWUWz{V{SffhB2$t(WRIx3bnz1&}Rvn8O@fYbqxLN5YwUUj`@+=Txn)n_(a<bi<tU2(uN%e9CWh=6OBr*ys5-NmG%X)9%Tiu?gzZUO?tXJ-FAS=ruyEVhD5;H%fIKAJ&?X<4a%F;Z`LHrokx*-<L1y#L@gcIv|b>gVv`7*gPvy=v~A3%dY}~a(W6*%6@MPr68?;INrnzU*ZRldWMLNew>J};F&3?Zbw>DRZpLz`H{1Lsa7}Y``z~&{d+Bo#F;SokvB$@5MV5O*RcgRR=Vw+Wn;C(&A-QzmR4J|o4ZUE27{3r`q$2)HZxQ`xo#Na5McF^eKx5Ut(93QiJax8SI>_SeAIjUiF$&RHU9d;PrjK8KS1paR3q*VZBdA6kGp*Q@11@bVLJJV<)3%25KVT}X9NTjCDYJc5)MG4I%iI!&N?Too+ijva%+bx<zG^Vk(Kd;bsKnb|4mSE>MwoalV!59ur<c_85{4h=n3!pb#8T)mtkD3SwUu*UY^kK@l2*(~Eq3GqZ^s@hOx3Nha5&n^qLU4CV)KsHBL7nxA4D)hn`_q(>6qww2Fl9%x;NLMfaO@kcF~-ei0p#$vQVm=T`v@*EW<F?EQ+_?;b=?3X5#P_Sm1)3JK}_8A8y&}2B&}(tHy+-^`e}THR6vc+s4Qo4CH&IQv;iF`JNyh3+1&pO78iU<wPG9$PwwOapB_|tWk^GSdqZlf_xa~DuRX;O=wMAdZFF4qt^ci`l4o;nXD3nRgh`EBdmYPyAdHy4zBkIz@9e@Ikh_BDvFVp0_ug#0FW~&V?s}<)x)=7<diM1r}r)|?gr>Cq*$e1vq%m_d5;Q?h`xApECxN!9ZbYpq^Q3`PzI19Fy;+Q*Ii-~BctOXV_f3!cbEncxC~?n$J1!M7q(XsWVykbqTb?~W2Hs}FDl)*-9oBLM?si9Iw3c}tswEMvAY=KlQD+2<13k{I)~!E8Nn#}RDtIWMEhn7r$G891JP2)qDhCdICg9vWr6hIyoFxzFV#}hjq|av0B-!sH4#n3p&RbWH0~TxR6wJE-J$^`!uCHccckjbj-gT5{8P6?)yrUk83oPTS&N9;(vHEyr!knYU@krp+^Q2K!R#(a5&a*WuxW@C=XzSbIOrd;J9yVf%5TyQ!I#V5tgM1|<KUDZ?ThoH>d;Ph=E3kKF|BRkI4o&I`<*2I9f|}6EV1sKclHmxU5*Q?lnOGjzvop2FzxK#3XdPno(vRQIXe2#93OKGL$5p2%WX)qo~D@}j6&bRRZ>YSz|zS-pFZrs{4Owu&E?LpEH4cZh_bOwz&<NmmBVV-mrLG72V7Pw0F90Z_!g*RkkYLK3SN-XgI63jtB-g5og8Z;M;?|-U&>}4^?%dfEQ_0}_$e&v>TBBX7kt-`yW?cdmzP!zPrROFXJ}wZSZ3T=EMfw>KS)9YWcZO?$L!}-@p<|0f%#Ii$E(R`vAxHVL~b`yKdv%k{ES|DUS0~JZg4Y^ma$Vvzwc2%c`#C%y$oEm1gc7f4&%Pzjr<$E&O5u%RDGwn16oY&N&*IJI*_PDqnxIZn;0{O*kEPrz%pZ}^+h%CfEWAFvB?Q9?D+=iUZ$*&E+qd(#A@Kxz%W|!HmGJ`+zkQ*kOJ|sDLUgz9dHju_AhR`<ou@U9qfdmvft5>Xrz9aiNV6xnFr~iIo1ZYKK0IXVz?lwy(KBx_Z(@h0nmWOIY1yimHoiw+JTTQ5NtSNg62ADM1+q-31`z;&Zth#>fHn4@`ZdnpDcmcfhBn(g$v&RP6Dvb-Q_-3seP%A;TlN;VQ!bPEiZE&UlGG)`mU7b|AF!)JGXv=z&?r5KMugsv}26a{8fIqNXzO-2L=#?*t<;eBv-rY#%q@)1vjNYO1NOv>EcpRUpp-QJuqB>v*E|VFA1O#yOK^Nr4&n1!V|P=AyA*7#Bn_MLzA3`vcNtPf?gUlo!bmn$C&Frtz{oMqMk{-(yySc>|7&mof=+pC)2svjP#Or2#2HvjGLWeZzZdeO79A#e8s-tMpbDhjI9Z~PzD{C3+$#{)#25k_=_v1Y)006$OPf_sZr1ih#Wb(kluL5fEPv(QWT`Vctbzz&3{nBR&&`1omvXd<I|K+7a@)#R-_;<-f-9sp?_(;C!>_O(oGr(yh_g|4g~m%8W$<l)%nb>PLoQIM!M$P+7Fpyg2e|sz-s?sy&=x!GwE}RgP=WO>E!7;uZ*OAtXtos8h?IIus~d091UKi%R$fjbgpH*0oBG~V3(EfL_aoS5K~&3Vh((5R+d$~?Z<pdW&VShJ$C-{tm^JrCk*-WXemV2EZMYT$zqH0i^#z+i-b8P)xx{0zu}JKCY(z>ivpxgI)cBSx6TV6#$FcvSA}C*bH&=hGM~$y^=Ig3jGn{|G~u8sP{-%oyA%r;CJ6GyrRGh`qRglCraWVKWyUvvhw3_oZQAxgXn1&G@H27#q^-5T#LeXNC`W`X4>^fKex`4+u>nPAwLt%QLERRT3yp?zCls(4&7jOCTmlQ8Z>QtIrlVYal09On5+w9i<fU3d-O^V^hpTlh72!|_-)6?#p@96&V>MEKiP|2@TyoGiat02|q0A0N*UTnB<o>;I*tiewcM2O<ZL$YYfSofWAeS;@0wfg@VyH~*Vf`#8fdpQLKSHzn&X0J6NFumq8NTHpQE+Gd3<~o3l4;ne^HLEjT;(Dzokr4C^T90mLYtLl=UVxU-qeFi`I{T1)1cMLChI9Ph)mbHpKVw$Zq=h_y|yvk-&BXFyw1Lam@*!AjpcE&5qiojS|Js0?x#Q{r4(pfnWwD=NSA}4>N?2R8t@=LDen>j{Y4>Y&b|rRnoaj9D*BxZcSwH!tnk0{%Au`zb;gO!xG>*|**A92;CN7q<+%RUvLY<50qEMJLquiPJddZl(|>{N?P*ZEOl!Mz-B~vjbwPF?@?!@4fYMR*LBjf~MT&l<2I#pMVwSoZiO6=E#Ne8vvLw7RK3q<y%L8tx?B^dbvhP7ezYax;R^HZz6>W5F4QKWA#6>wN0jst#mb_8)Z|ee=D@GukFtl(5TUXa;e_&fVhbjAS8!Yamb6v6~`-%W#FavjfU0p*Y(3lo)McfuN_P*pYb9pPz_!&}Q`HZ4&8WQY~`zS*+#VyPG#{<{B!7Zn_c#T}+LEZI>F%9=DN)RRhV8;^*2Vb0XiKADBy%&nhu#+UFE=wepuvJKQU(4nYoCbJpg5^enq0RIHu~6NeTn6{CV@@P4y3Z_dab<`8*=(!03D{xS#A;@zD^hcmpKCA4OIN(cg#VpME<FAob$1=KT&3FFu}%XnNhwHY2if_`O<}B;KNUvDe!%NlwWpa?aCI_`Vg`G2{@peP`QM&%=bM_l2ZB3b{GqEFdbtzj<2&amNKxqcnZ(o$WS1Xrj*nj%LoHO5N1;kqa?|*+M>0a{W{JJylSCQhVcOC;^&Iz{Z1c=PbF8$;C0nGYmym)7KOOQvDYftVs!qJD;T+I8h5%V!>p^NhSp}=W$`DY??T&iD<78eD7@i$Ru48g!&?9IRlKg1WOz4ndYTJzStjQuX@Le~C%RYsdn;=1t`BS-?5;!jOv~_@!KwkUv>l8D)sx7nTn(*d%iL!K}8YX=Q&BqwRC`_BgyyCOWbpu*}G@{1bu?2#@ZAC^=8!#(^;n3!6jQCeg^}`4d7<pxY!g^)P?|W4-n-1^PP}6F#HDU42|3|l=xK@I9Rdl5koYT(Ssb*h;vSbAs+D^RVIDW}1Ex_+E3Y#7$(sM$zSr}R?vDO{7Q9!kYS+%Fl;GRxzEg?R&CbihgBjr8isnXOaoCPk^n|rrl$hB0O`g9&>D)RZMLyDHs1GsU7Dz9hBNv&IYhg;dBE-g(9!^ufMLq8h(PwCceMeSh5s~fTw8enG%DMI`B*Mmf$nUA$5C7_r(^`QLI_$<f|XuTW(z<D~gKMDQYZu9njfy1O7{()cIoCc`=0nqhJ1a2=4wrRnfv2RYgE67H$<mA*4b>$pxrxzrhtdJBp9qd&GSY#?kNgYQW%ttV-;t1B{WiJZTtwCDqr#?mEQ0ce>s31QU9|FhTy$E)-dww(-fHb+)-$H;qKXUQhQ2!~PiURq_mwI!%5JUT_&unTF67YD-F9@f@Scy{Oqk4jI+Tq_k@-Od}vw-{v=Vj?WKKNg8&7_d<_%y+NbVHuHR+(vc4UORazmF*-TFzIJ<#F5xY6~mEdnJ%K#93nf@^Xot*?6iTd9cF4M=+gfvIW5^qI8~kDQftrjN25%7%Y|Oz!gptt7Mgg=|T2Ds$+|vWQ;_f2r1y;Y0e?$@Jc+-4-Z%&#xkcH&-!>qX->gyk(!TcGV_95Q$@KslM&&J0kLhYM5v>D$V2!U0%(J-T{{)zfqX(3<;uAtQgn(=z>I)e<1F7*$-e%rjLmc;CtT^VDwsMfiX^ieAQ_K~M8yPe6#Wxrui8do#j913xP5;)TyQjWLpVJ@=>&a~O~C1yitwf-t6rBL8+>76vEgQ8vux=95jZ|!W0o%9A8jKAn0Ki_aUp^fU+ri*rRcHS2AO_4$;vyjvJa=k_z?#cH*l_|3#%cuGf*7O2*ka6TyccxtGh_sL25-~DXLqRb+<{fz!_<Et8oM|J~d=do+W$JyoMEY<+OSVC<9s+?Fk^=`(FythqzTB7>SQ=KW0tqam(M)vqde5=q>uw6oi!$JI{><jAhZ~1m2d}q;1bd;i{H2uyi`CM8<Lvn;5fFpF)L`S}NE)tI#X@34q6%0b@RjDs1<dodWV(G+{Fy5A||2uChjQRc$klx|M_z!}c0YP8UmEl7nm{ryF_`H~<ACY%wAPA}=THi-gugCn*k2z@xE}oC_X?VpluZ=yW`x*#%1)^wF=)u%T;ThMi4Y*3D$KXwCOj74NME94lrI{SoT}scTlJf_ha&B5I&|w#5Y9ep0skamqcM<YC_HERzsU@7lh=51YQu)<xqCuzQqQvu||qE@xLttluH;Jw-pNOaD7{IB#Evn0U&?%;f;RI6%YCX~&)vakuEc*7M972NsZ{esJ_yH8nz<8u1RLu3iR>F6GmKYtQrUhY4+9^W26y6~S3}xq5K_!E(FT4iLE*z?%VH7WYXLZNMb(fXawSmo&Y~P;4_DNEOI{Ro&DK6#Kwi5arskfin#X>sD`%VVv82=>d{)Y(nX-$>Y4H?o#4z@qGvEY;meRIAZlBlB9p^SG&CC&(X5dc$(;^&%w8_BKs`sVqbhlZUBT#(a;enA_Kr~?oz6$4k!KbLK$^CEugY*y5mRFnTgNTM66<?Xcyu4QhX}B*fvBiVN%@%ruC@O7FqzMWrfAH4s;c;ymyk8L`)i9s=s!wz^#;TdFNHW<{RK)fRxe|tw|vd=4mA^Ja_>C{!(boBYe0aWFOiVQn*uY>$B)6=tyFz2mH<U^stKiLCmT_QB#pxv6HX@i$^LA{M5z+wtz`6`Se^puj}Ia0t7D&ow$;-8wNdD0q#126e^~*IPy_;!#}n4MCrLSmOVr3#pjMnsZZG<w%a2T3OH9qc#=w|?rdv9A={MNqYnXKcaq~o4r>~`O6Jw<o}X@yz-^Z*n<EVAL8v5FKX{wjDa~heX3hR`2Vo&D9bT`*8{+J8u*;2TS)t3$$p>KUR!$YVN*E##RLOSKtBa{QJex$)yMc^v|Fv-!)Uj#^nPMRZzhe|LJ6Xt8lon51kyGhlHtUOz@(fbB;e8X2B<)7+21%&meVN=qL4&lw*2J)48_V#LX3tlIlMFY)dLxWC&JyIa1L`7izf|%js=f3zBZUU0uF5p!l-yJfln{vIwDl3&v$BW*62Hz=6t=qg@pQigEeJZSIIDD}?~c1gdX5HHn{{25%_EF1ouO1rs?7H+5z}0|i)UZj0N^v@Kn?IWo2MpYyadofj3H+Z24SrJ#G+~)_PZCkB1Sowkbd;&H`mL1?6^HQG*;f6g=!WU8>#w(P_0pj?#mGg64Gq)0psYE@WYGG^=QK34Y0_LdV220G?MaxxCKFX5yH=heX_KFsZZh$MgZAk9KSWD=(;yyhmq`aE2b_qK(Xi^V}r0cprq{z3%;8xPe)n>w3}Ah3ABO3vU}JudzkN6pcYSad+vrKj5Dj9WwgmHK<9V9H*gKB@i3cSe`m*%U@5v(x}Zx;ku0#zh_Va_wb(B=geoU}DHHMXIz5SCz7z;_!i(&#%xH+N$+XS*RY%qXG?0uOwWf{NI2`q8p1eTaL=Z;$?E!)aVV86oUWQu3TZ&nqLVO*G<yHbf=kj{R=5op-Ri0Jg_MExk&S+`5h7B9we2efeAP<KrhPbMsbmJ274#gLZeAuWhk~5sfa_v=6!G_^)vO}qCab;fEnICV6+5wFJSrY~7u@yP)C#M2nJqx7eH2WH1{xQlp9T{nP8@;T1P*C~D?&y}v!f2kyapE3=tId{SPZ=`spa0iVD1&(nk?F(q;11voh-q5ZMa|baPkM|}oN<yn6WKT$>!8eJizaexNNScD^`nTBp(}%N?^{;@y9?T~!mwi`w5IWEUU%;Err|^TvO-+`ZvW{^|2fHLAg%P#6~lH{j)qu|*hM4ydJj<H71)fdqQ);7#14Pz+{pTTgy%2sBHHIa`42Um{TJyQiw0q7Xy7NA9llr-c+(gCgMLGe!_yhk-0?+}G?4Ne&=tFf<3x^`Cfu(Kmu<&4tI~3wvT5`%hQReGL6R^PuQNx+Ttnin&LxL|U`UCKnF~SFd={j{PeW~z&x?#Qk=ABpPzR*7X7(%0HOU_zpLz}J#kb)eAuU}2nYR>q;)6uGNV~$zth7<7><Ykqv#iL_`D6k4?LkoTCaLmsVXt0a52{!CDB?iOYhj!aG!;xa<CjI{_0Cz65+vFzIz(pyE%pDB*MNa6ZQGCqXv60FEuxV)EH4jkCCH#UosMKuG+Tz*VbW6$B`mQ_Qb^G167*vQ+}2#OK5pNqs6zy^m(jJBzyVzD|3AP>A#sgGe0v5KnED;~FO-y=cqx$82TL2{z7{9{Zp9T$8NwsRSj1A(3n*U~R`^G+#vY4}CVOi|%zz%70D@t?69$D4?dU<KV!(!NXtjLL(+Y=tnk}G<&j3m?I4N)>7aaz2N~DUOj299i6={g8ss<stMrYkwS1f7k{4@^u5`*jdz4-;g2+zpX`LddnsCW>7HWdLtO*U-Y9U;_LV4hnkttXFF7hpx(L6U{`jbRcn;@%|Md+)wE(=9QiOj+sg&niuP(-{GTx1_rpe`W20P8}Sg%MzMHVYF4~px_HjeQHcT<b|W6XuE6LL>-C$J6-!K3MJ~?c&&&5;Mo*q^a~~fTY1QtDcZIc{M^I|6!vVTC`E;t8`p{v0SWVbJ*|obZn6gYmR20{_a9P8Scm&nz1t46WN(WfHPby8l8g5kYuMnCU`z$Dq}hr|L7SZAxJ_33Nu89gPcz77O>Et>@=#_5X9T)5u`%W*i}w<-KlXz5czG#|%~WQyrrRJ%gwk)Y*PumAtC^cmmZ6&-0Bn89%zB5YOJIwdECkr6TQ&ME5UrA}^bA^8LpnHcErXhQ$Sv8556<7|pPZ8$Hy7ZOoud<TXerMH*N&4*4F*S;9R?PAm=24`0`YqUQ4=^ai2D$#%wHY?@*}7mCRG1Kq~|pz_BC_%%BPFc^xa!&jE+z=%>og5joUy1kKKaXG5<M0l3o`{jdmuj?X21;T{OJxL1<#e?FmxLtdDg9p9%|c#3kdm2F=v7aOd^Ip|y0tL7?U11h}iuo}eQXSw_2sZ1Y0>M=4N!-~s~+k>8MJYaTf{>~@0vr2r%{8|#MAqDlF+%@+KIX)-<UcQq0K*4Mf8EIqS0wD~SOHYTM}iqqzMsSp5xMG{3!FR%DO7hCziC4JP1rdYhe?_QYA6GA)arw{Pr;F+Ze#V;bi_%zz46G}NxQVlFsPJI;$XI%`cVHAhssDj51ptnYHiUVYgM8$DZ2{xV{$FVWm!cxS8+IHC>-*zXja@hTnDRnwAY}hJ=f8f2Lq`Z)_C%m%HuvwOXEyx9-st=X=fY_s>68!Ar(jO=~>Rq(ZQ9W7F1S9o3S=-h~xp8ff_=xNZNaPoY4dkqg>oz#mpbV~&Ar635a>osu7$|rTkVVa5E-GUo##r+lnU^gqmt7G#U?U|o*d(VV{(@kAT9RVS0Em4WWAmj?L}tJ+O@U3y-123Xls-lnqVH`j*86ABML52Vv(mzl+E#&Q`UbQ@ge$oVNVN_xyCSn~f#{V*fEbqH;#63!fvE$Cy{eY7s1f1`!sk!>%Z<%a0WsH+&$gjbhn2rkZ``8zB0^g(HOOaRw0r_0RoUFD0DajfBZRA0Sw;`Z4ss2Aq20FQ$Q<PG%x@Q(C_=bxQaR|9f=N&Bi4ewe>*tu>VZr3@gGeknb_Mv3F~%hxB5H6ah4@-SJU1D)6tp<98*&Q@Z!^Ioa5TJEZ5x|+e{@?x?n~au+_AKB_`)z<kB<{HEb0Ip9JUOwU6DW!en3sW$lpW_=JUWIc4AX3@w0e!9Qp8QaFk7$Iy<^Pe&<#)1MxCNppbh)i4f<U2drk0|LFuF`Tw4RpP}<ZSHc6G2i?Z3v)+s9M|L$Z5+r?vqF=rSQR&3HM#fb1jEwqurcTe<o+&nWCosvvvUJ`bvWuFeWI(yj83J&i#Igp|RptKcC;ED^K9Z7D!&^uIfpW_qLB#ADCuXTBa;;7gzz4b-7>v({v{c&`YzWP81lqYwumySIHR!;XI^cKWt-SP^j-HZQlx%(;|E4yDP7X1yei+7;j1+<P#1%r3s25m841wTO@)7M3Mc|R5#HIrDHA8w3=6!FIQv*GQG2Hxt_Fq8GyBFssQ_lOE%2Cff3NP|kUXKF-R7eGCDaneMIrwufP(jfup87%p2{qRA;5FB~HsqZMr}Dw>#w`V_Yj@$M>;0k1thO{VWi7>fT-jjVvJt)ZV^LT0uaOf}(sfKAU3`F@GAAb#;J#-8`yS`xWsyLeb51jhHdzm4b}9Bjg0}p_t9s(W4Sc3{4uq@}#KXCSdHPAXnbT~)0hr%AsGg%GEktQ5nA?Y$TF^2A%2#u{6V-6dypuauIj*g{gJ%5akL-|B=~#9CE=gWGI*Q@2@W-o#<FlBnP~2sG1cP5-Z(G!r#G6gJwffWe+RBYgwD7a<Aj&A8v!!K@8edj+p_jY!X}SsY7UdC`HpfMs%AG7>7uoxa&om7~y@Lr^Z(4A5$YE!6M7AE&3p_YT=v97jm)sbZ9A>HMR-$_sFs$WNl|ZpDOq`S@VL}#DfvP=(pfQ;KnJN*pk2Ri!Kk$ml?#MREx&~NS^5|6^e5$i=ykf`S?EQI!wE=^+2nyO0lVjo=K_7W(OamZg|7J=yrkH(ZWdI?gLOHmDw?o|q?9}4cShOL!$OKKv*z!{~WXsL+cE(VDzkX?JH+3{UN3sF#u4+Ch6WCiOkG@iXonzN2qCJf7o~2~4^)dZp_(evju7>(tEd~v>M3FN%VN-IpoNfldp99zCLsVK`zmrY2B%7s!HC>3NUn0<lQzW#0jpmXBI=StM;MbSF!=3?q-XC|MHWT!ig+lyzI30qgh5&7qcaziYHJr_qr8inJ3r@MV`DAuV7r&VVz!_1dEt|WoU|VeThLMGMty-){n-v(F8b7`{S!Ac4X}*;7B{iH_CQ5Posik<Bfsq1P-RZ|0pj(%AqqI~c|BI1%ePhq@1{f!td;@pC7yV~Ix3){%@BlR=IfDyykB$yvs~}1#gB1YH?>!G!8};0C_k_EZv-ybn(lhL#=(Yp7QZ9(kqK`8!i;}5D-U!DP@qG1Z1nrnnC7gWFKO=NeKOQp}^PA?1nFw*T)E3s7!^}odfNjGAI!A+v{$VgSa5G~5JGpOyB4aRuWTf@1J1|Nve9oPBbHsQ6U~bC@49H92yt#HWwMJ#+e<_S)K}e7*XP72TC7UK|)4N%=R{9r?zmc?0p^O~9-Zr1ar1*kE;wptCEPmr){M83?$MN|QBUU|_+R{Kuv@;u*4ryzDO<)<*(kqZ0PObn|Vy&gqsq#(CzGBGU)WIOiRY>DU?tFVMr3@H<0&Ds9-4-BNw&b$ugkejI4vAzouRz!n-T_{zx>I9&!T+vdqbNVQwCET%KupFOoz3GI0(y#u3Bh=bQHW3N<qBkXDFZ<bL4Qq{_rbY0QLBYNY@+{-Sqxvv&5B~o^lZQec|F$ZK>=&0zT}D$iAQ(-&jR<7AqmWnV)u5Rsq^;C{D^|`e=kWPBOE%o^5(_cy5Sf_5s7RASW<qW7!f^3fA0cA?a(m*97VF23TZd~l(V!{l{v@swI17!`EZZAdC@q%d-f7qj7i6eQT}V(02zF3;fJ&?ISNza`=o?amxX*BpYRE6X7xT@DO`{+`ySefpn`C!M27$;Ig)vUb=RRf*myKT72Vu}B4Td>N{ZTkUx`D}qnJ68bw;r%8apeO@vxdWysPDu$A#8f${`J{qOrw+kjL1}W@zJ!_xVUK9lR<RuQfSXXki;kV}K1DkteGoT<i6XL(MNsBL5`c15JKJzK`4wp<EQNEr6<dz^W#PV^97neBYvC(;hGGb0MJ%u8rc7e|j@k$93ld(FX=J3O0(aZy5}zCP0!oav(Be>ogi%IWM9mvQ-Q!CNPeG!jT6@YGQkdInePMo9#3=au(=Eiv>dBG^m(qB>5kGh7tYOm2DwI^uZBa<vELK!g_%*GL8k03Kp>J)eK$aBb7^DHY+0#v+*^$khfK%a&$fqxr?4VMh6wxt`CoJ2pOe7goFd44<<M#Jw%670{jQ!2<`HeKsZ?<lFo<l|8kE+N(C|23+d*Uf@DY-t>z5#FRg+ew#1hUT&ZoY?4;!P0==1`MMRx;i*)mQZa&twk^_~6RCd(gcX~DPUr4#uH60!bD1I_F(7rU3N}Ra*uv{s1n#g`?maGPvIbAp#yxO{awt*bH-`OW^X+!-N*YQ}rtW~T9IPSB~Bv}m>5e1$^8mo@sSp3oBvwImj|3w+du0v)io&dB)mMA%4@096#BPxYuS1g|mAt3+&r@rLey_8G-BjD(w>X(JYG*|&BF+)3Ff0nF<aQ%?Q+A*<%xQlDHjR65IH&?3)h_r=p{qTGRpjDz9+vu1tt<Wm+IG?WkU$YeD^ajPx;q6#~aqxV{hnvZXFYY1q;zW>Ao>y8&9wg~Bn?fyxI|<ORx&+L-Uvma_;{3=Zyccg){1Ebb#_wmvj2FZO-IFR~n{WpSk1@^9@au5yv|@;*U^9=+R8@7_M=f7REUWZU$-{EfPtv0x(c$6cu4o7`|E+Ib)dpU=*|mx!QVUK9*1Cc@?TPr7iFh`J6oj!PEAYdZB6?V`2^a*IzPX4(YOFv~FjJewa59a^s0hPk{#Zz2`o`5p7Y1g)I!f+pSG33cqabPUJ#K-Ke9;g(wP$^SgqlC}grF^iAg6Eg`AbywMEE}<&IAWZKsXZVYM3e&^{t0<)k73)9)Xj`y-A86ySk>>-C^0ZSLx<3n`HklzWK%2E(nkkW3AV#CG5^<Tx)Dcv)sw0^rh9te-ZrutB;S>2&=tIZf_{s4gK_mBKXaL`DI-rYggjEjiz9{yF`zcb8{M32T!BDTBf8l2@PMdDFkWc%r1@3h1K<w=J^(o3J%TyeBoKLR!EDON`Wdriy4-n?O_!;#YoHM-B#>Io}pqAn~|=;#5>=g9jPZ$y9u(5Icpou6JPD0k?iMM0_u?z3Y2dIieRBWM$k-(s0{${(baG?F@$0WZo(CXU;)+5_%Ht3PksRX8^kM0W+V{L_KopxWBl8;2=2Or@9yrMQc_EjhzOrrsu|?!SL)5X1G@ty1TG)krtUDl>2E%cJ(;CTXZcZ5k3}P;d(Y`)gwVnFktvigc4U^&-+Oe%7kAQ0;eTxT_}}mMi!A-Iubfam_cx<#=SN#I^~dwOLMPm&P20_<KViG*{@ky(pOkWLOZgnK56UV3`y-S-HJp&@^F4R(WAyJ!I&Sx%VI97q=wX78zsK3{``tt8({=6o5lKwYcj)xz^QTWE86}MG-}z_D>ake0Zmpz^s30JYw2`)vwh;%?Kr}W!nR;=)trwvYeMFQbj3=D7S*yZD{TgC&u6}@YKp#1ou9p{N@#!#eg}p74xtjIapxD@51_JW=fIw8MJPj_Yf>1R|I3Kqp&7I30eR*pQ;nD~DCbb47ldg>U!|5gxnB?t17X<==E~<HaQhzPgXnvi#>S}i_*;MsRH$m6abKcyiPgPH{Y7JJFOtjjzvZI3%x6Ed$jrP6QrP?Nsb5d<$);^|KNv|K1Y66-}saGU^u_xDF@ye)-D~Ok2)ZOTpSkOr<qrMCVtVUe1A?6VT2oP4M`P=BRP)G%_Rt3RK`M=subP{F{mi3zDb}}+xM_3)!+I5qYCNbs`Zb(#<>Qb8Cc2;Y*)_iLzKA&sK>kw#P)hN3X743};2D#U%Ir%%{J(qY@wcZxyjL`GRV`BsKA$foz4$89}Qw8E`dv9W=VoR<|lhGz>ns}ybtV6Y|vZ$7|h+F;*Sww8J#p1JM2|~BcqFU6C?Y1Q53gYVVXjY?Ir9Ras#!MzNr%cAFYpPgQQl++HV{6;XF6DCJ4PDlX*j2pQciyfyb<!A2C8A+091~23<m%<xo8^t879?at9UxT*g%ZlJ_EUAREKs$cDoPEyr%2V^q(q;zD!z#YMRT>QL!z2X+UL`83AtQqh)d`aT`m{qlH?<F?SihZtyNAUq&0Wd;I!W>r%;>w6Nso?93jaAwX)jC8I`8GF4vp6I+d|!QS*ohX?n71RO{gC)hs|5bS`~Jz%BF^#1qomc5so~sG!O~wt_5cAkc<XJs%&OWzM*zov+qqjnSH=44a!`a0y*5j3beiCaJdMyKSll-&NZ>Y~a}S;$Y1;+PDz4_WjuG$1U**<H=-W?w8OgNxGerRMmR4r%&9Ut0t_P&)#!V(mb-nyV`Z1&Z%w?(n+jL!h~`{BmQRLaohi*Yp*2i5vz^m)c9F4wMv>~&)AWl;lyEVH_6zH&Sj-n(i9yPrv$dFT5E8*U8AJx&4{U5kVdR%6p0cd@KNb4U&jYGzW@8!Ozcj6{#MdY!~iT^0&5wO-}hVl(FlHTqN@q*hW2JZ1PH(Py{<kC&K8o;x8e7DE|*fdUM+n7%du{#h$M(GL>HnCQ512AZ2!LK3%x_Lk)k5iWQ0q1KKWcT`<4u|vRgAq^Ra2oFq>TrCPTttF4h<`W??aG1UI3A1{@nS_wj56RfB~K5GEd!4?d`%sF;|5Ah91PUe51W6DsgPST%_;^=}FD^qy$k!=CLVcN<%q7DM(FCyA0^?mPInN+5I-N!!Nei_#sW?*5{isBc)G^9bo&hGW34UZNs4+)**kNZEuG(W(t8qAZe)-f$QUF6v|hN_C@Qcx91RL(~u<Y9&#X(I(&YPEJ=t)C!%-m_i~#S4!$sOz2?9i&}f)i88s9m^4|{1SNYt&1xy_x!OV@?m3F}fdQGOi|r~YQ5dl+4A^|4>eMp0VLGbIX+lR~yi;xJRE^zKIBaT$x2t`54K70g*|`iRgHnl+Zcx6~-kfeb(?3T^wPQu~<AK`{)y#*BTwKVIk&(eH)4!uSf-b`nBikMx9ro<_Tzl{6HuyW;zGv_7hi~@AhtwH#4d_j$chvhJSrq5<<7n&AGO$AGrhn?Ff9Octs1ch=@q5z5IR+OXI+EI{9yYWXF15)HJ^I+DtWYTW%ikxZqd%Wz)5!GQqwf8&A$3#2=pudS-g!Sq=;-8s?Geh?b3%XAaTGNS2HT(A4ROSp=$*Zp&i7F^UFP{1!sj%~C%4~|lg{qxOCgo~{7nn~9^EP9%NV;Ug@p=268fVMde4nic8m-mN9k{0!pM)`O9>1V4l**_g$I1GM+n9<te|u?`Z!9&;#`DrvFYl=2h6@%Mcn&HQ;)OVpQMp#hF7h#0K!HzghIATI@>B81{WO{9AsqdVyG}&LV<#2!o-HdLbX;9m0C3{6(WFuc#x@p9)Q${7Lj3Vsgy<1wQfdgke!-OVwMc&Y9KUj3La1=p(zFp7+|#7q|;nXIJccj>M?>mH&KmU$>{xlsl31ULpV9)U)`Gy!u{_#f2+yf5!}m<VW&d*r|dN3$MHo=NBDe0|BQNsp$ETu6GHf*_|&=UuNX?G<8&K|M4p9BxbQH}7#}<HNAAe=_6*5K-(zhE-M{JW&v}O$!hJbslnv>NE!*GWl-uvL8NP?pF{xbWbT0hJvHeAl{+x0@IAf&!ADiQp-kqk-`+oA=et!HMS;i<Ko&H{g&--<>xWgAOB-HF(_kwoMRmdH|Mz71eke#FxMG!^U5LIN5;4l$c5NVj0wdu?o?ivL&qK5}ep0@@9Z6db0&_uAQ7psKn)ZnDhu!&@tXzmD18fAjwRnRF>(LCW#!oR}jlWyXfDontdg_eAH?pO`9*y_448g#No*IBfw-y)BSbh!x5!_vL}e)+1cek_KA!379LQRnzobgFe&hVQ+o@syFo(_u6RbdZQ1On@aI0!}~y(FVLPC<#P9Rs-gSv%!lVU9;3`!LX@kcRF*5EQArOfel0&0RAy(jpx*=7Aq;DYS4hWH7Is~`q8l63Q^mz>5Go&jPEukXVwz8VX>B>RXldBrZIslE>OTQ@gV?BgN}wD2FIXKL4^t`L_};P!vqj&H&rzx4@N?B!K_n>`dpIFhw@yWt4=z6Bx-|WBjU4?g!G_0HwgQmC2jUMKWg~TnZ31r`YXMH^r%tV9&SUgqzWiM`VwfnbBmAC*qWRjtH;vBfu&22lQz?en}kw=^Rs1bS&J`YH^+<-Ad<T79JO+Q)XG>#ibVO!sWyQ~voW~X-S63rqisaI7d7T%QD_q_LVyCa4efrgOe`P(jU!n0@_`a<MnhG>qr!1@V78;8A=(a&N(52GV?hxJ!AB+oA=r=rPR7E~EIl$G56Fsq!GKsAm&`R`!UPK{oDY?c%4K2r&>R<FGL;SqF4hH3rUC^Nbdb<2yMm4N=~&eJX*M1O5k4FwL;#_K!-KIb&F2H7;iF*yk)@)Mz`_R0g?ZK`gP~|NEM#ajI5fV46Tx-n?5J=c$48?>=>`KHizh?jv)kVUkGU`u;PbEn!-I^31<F{Sc7S*|nN8)YEX)Lj4(4KUDonUIAC3R;k*T;?JTRG!g$WhXD`2<)A)=`8P~iZ@=ca7wU@|D54i3n=TyW_C*<>gkR_0Q%U|pQcvS6kjm`i3ugY)6AP^fGy7etxaU<f%ZkIDt}!Le*CIx0Yz3=a$i0%+sfWkop_2fTpt|8A*(I9F6In@Hp$5O`o6bbu)+qSj#|qM(o>cF!YXAsuGLv2z~=y1&^O@P3!2$gheq;tpKh4+kJTcRA#B1l;HL$K}Qt#xs7tk@w=pZ`t!BydRL=4Z_LMbBa^VEJO*pKJF+P3~DgT*_n#}KHO;lIpw?eYx&FkE8%+6*uU|$`$sw}%CYyo_+Db6=tinLYTBJ=^o{t+Nr8S5k1_6aCh<LArOgNnU6)Qj9tvTdShgwkmO9PnRQ*uVXpzZ|{U4`u85)e}`_jvLvo#lpEWm(&m(OQ=KYTdfFO+aH7-N*X6)oGT`|FT^Y#5oqJfnR7%tk}K_agsI%_m<DkeA)BA@Gwn<=1dRr=q9<@6B2yc0>791!gw_xZ8JQn-2@-`dAz|8C(c{EDjriM2JUGYamda(Ae#w+iYW#s-ae`((Hz#$#A4h<{68YcRf0;_6zsj%Sv{y$EoqYx4=T~wUPMPD@5I7TWiqCZPG?sq_q?QF}T&Rgk)GWAC3v82@d#CD2zhs_GXa2d-37-YcF>`>i$0dE#s~nkq7<vJ$Jr_VUY;8vuo;ACsOMgqJ~(^%IP_mJh9!glhn_1(Oaq@Hu1@#H*3|2+K<qu*wp&F25L>s=q8`m704qwiK}8a0HJaBCM|T;gL%Vf`B(<iq>EZx+}{1b_*c}vip`c_vo=YsMW~n>U02dl=zeR}{<-ZSCF4}hqVlS(<8Y!!Nvl2#E-DMqXFZN5=hE4V-KlLm=O_F5r0;sM$>$5d?PPXc&_#DJx;J^-wVQ2Uq}?LipBtq|Yc^Eje10isGeaqt!T8T{Slf1SA~xOOY>H%%*{8;X?Rzq|NFOi-Pq3^i>p^n6Lnr&Y``Nu8K<Kc+<#3i$fwp?M;DQLViEIP$p-Hjbqpe2M9ByovMM0@g*~TuSPVK05R(7Y;pm*5T-C8AzeY#REj8~|&g;3)!<#X63Ddj^ZvJ@<;3`4DZq2Yv<MQXDus|&p~X|k!j8XL<cJoGy!mD={;)Y@xJYLx|RkWzC4MJ;U)QtleHZXIB3i;17(Pfgk^of(Tntt5_x@0dg_$b=(ptt1mwEucJsQEoIcQ>~UXL6EdT17lHOcU7zEsT0q#j0@v8IB6ChehjBFl-(v3iR9VLwN#xfXR9PiX`-yPs_EWwIFX2R98L6zs}o0YI2_k5Crwf{c~v6uKAbGyNM^eyP0gxmSdvDPY+|K9DoCb<9+fC2O>9F%wOA-^m~;q{cqOI`hGQ>js;-c|+J_Rcs?ah>xvPtD%&2yyHpJZKtCFPINK-?ah)b*@F-Z9$c~p%InMtA;l&Fk!6xT`W2-vYTrYch{yR1nXyR}(Z<G9Oqu(p^C2J?JP=eK<PD2zNO^_DME3L$+y-)y=bW|Yyp9e$kiVN)8LJ$6q-j_^GR=Z%G<f&4t8n22zqXUhjo@vmRv{hQx#;_;(^5ypq`Bp&@l;8s>j_}nhDl}2VM>B4QQ+ia$WGR>-&3+FyE7ZQ6iMk!r3o!%jpg$lp{2hg3qr|?bJa!w5r95O_2<NPV(gHdu||Iz5uf3l3uW%obz7@cv)b_t{7_o`uY{@Z9BbYyutkFX7euon7em+g<fch|udZqs)Tc`iT8vIMB)*Z4J?0RRA?0h3Sw7#<Uf1oCh+9uBi8%=7`|VaU@<kA=vwS}-&O;tXY^QJ}!UfCvmANCE&Q?piGusSl2^3yPuy=+L8_GoSR$w0fMF4_Lc$4k}(vw?z#zyKO8uWBtP@;QsI1L;_TyH3?1Y0uoGnVg58HI8)TEAeDAT&3@_eT~TL#d%4Fjsyj|(>%L15VI(bL@L6fFgMY@~IQ_JO53Gttu*hJ{K(06yEgQny!y}DQ;Ohu>iTg7PsHfWH=O}K&v-kte^(huc0)7_*O*$f=KshM6n{;qbA^}F<O4S!)db7i7dhmmww-7uTtho!Ve~8$1Xx=>jBk`rqGPB>UzbX2Bj=tY~p2s1f`YBTOHzy8aao|@~o&!Sovu!z>Af>7QliLChM?jbc7pNi62HRSZzqKyN*TQR9*r?|v?rjyXUZ(@V4o7N6L;1qNZ^i%&DDXdsHVM7$n<Ue0&Id#aOqX1Z5dy?v`vUpG3;p+5fAj@${R*3{(tPJejgR$hY5VP{>N{KjNcAi5(OWEy?GMhDV}ha}3R*0LUVGq8Je$?1rrl*(8_07<tCaG<a|lsAxA^<&DZ}!q!+kl#TUkL;D<}OMnDd-l_J4|Q#SW(ER=TG(KB{Ej(g73C{Z3A~vQ5)VYfeg|n|W(=^LuAjqC#i_nQoJvu>Q;DigT{LbcqD<Sm==dtNP#R7F$0~YuyULYhaM~lsVEy<Wo$X${W2JgD+%%UJxSN`%gw=86Pe0Z4T<}9?$N7W9IXc(-*2!gXuPp{a}|`4_gPAFCOR>^+0d8^)M%xAJt6Qex&wS_60m#Z26Yfo@qNg((RU(A+@HIa+MeiXh20#otQAxmX?9zzMS)#w~dxfxsJY9{ffwUAlabW=N;beo{iTtX!phjH=U1pRt1fWaF*xVCx*P-r+ENTLi+UtFRiYlrfxkqz?#~KL@|@*=8<Uy+#EMp7v^DMWQQMX*cZzTe6KYG$n@QTLEv~Ynu(CV4@9R4M+&w_iJpWsEahh>FdG^m4t_u@iEv@t>G+DLu9|U@V|WR5<rlFMA;@VM9_04&EU?9plg<Md?v5m&4H{}f(zyycw8*7KU1+HgMdO)R+LNL6XzgJ?z~hFy<?&-yHwO6D{O?ye6q!_Rc)_xTsmbW34hEffOR*i)Zi}IP-(q+aHn!9k1kXNp4@+(o>Irm9b|L7Nnq4vQd|(z%mAAy+bpK&tmVBg^_?NixsVAYTRS)cvp4x*A1A~;$IY}h(&cs`&r&@bmgDhNPVmqRm{VAsWfHq)TlNF4=+jHwNX|pE;xith)45SGFyu!Kd9DUA17vyh|sd#9D>j17S^jow@ADgEdH<uMrk<2V~_`$TFX?i4>x1x!>Zz?#|&>k|R5-3eFu_2O67KQ4N)SH=m2voh4){<#=NHb4~oM|0M2MY}(3>z|RvQ%fBrrVIQO@r2037R%sYAQ}za;ZW7Rn+cw#9g*5iCVEn1wB{qNC!D#8D3g|YJi|A^D<tO&KZHka|K?tUb)xg4A_G#RjB9@T>{`v*+)fZ&fJHyIRj_h*kVen^^4L@a994<)QY=4Pr~{WGg}6Vo)b~tHoJ|2Knv|cGAX!u4&#FI01TqYl()I`JuYP~k6Jg&MJmk|N;ETcS<JffVumrD|N3%^uM!(J=dhh47B_bA(2lwAg`_aX+kD4;w{YcqtQm>Uz5TJ%OVFq%93x65Yub%MYu3jb^}E+a_^&rgg*e|R8MB<Rw_na!g&;VJXA))bT^$0|>x^`<ixU3^aih9whi5d-X3bFKDBett;;3!s=+&}>b*O*6<wQ%W&C*BT<P?F#q3ZBzTU;RLHML`?8H}BOBM#x}GOpvlinu^gM4a;q8APHyxGu27ENyWM@cQVlT_19zm!jNOiToTCoNmp@ycDt9z_2tqZKQpO?$h+>ZCh>C=pEqLN|k#bd`ry!AX-=VIkE3a5l8pO9=wcO9v#a*zwz-y1Ta3Z`ollFXd2*`kr{H4k4~GcN*!vX^EeXtIdza(ajc;GC=vn26~!J%oIW@`Frx$VaUZG?13_{R5*{m_xIq~+4Sr*YQrV=9s)Mz{q_o)A7r(?w683~hx!QW`NOwVyN1eC{?<H`V3gx~V&|V8JgBCU$0OP8^NF>oKT4WUsLkgK)9iv54rmxoyxiY6HfZ|w70!penf$LD-Kd&5Z=T;nR{YcS9^KP1gfQm-4cz7~QHYJ`!2=Uy%MkptLQXK*dL45de!aq2aH1}MsE+-y^qMRK7>bVe9Bu=U&1mD;ZmA>%fH1R+0w9nt8Ku2rO({EMbGS}wF`YCbKN?5Y;{!qhDFcq|cb|GUv1&&3bep9w}(JvmEcJ5fsN_q|%NR|$iO;>zZyzn@DD6R#1;*)FPxKFCg*M)EUZ~zBGvUe|Fpsn2(_eHYa)z$+5cdLTp179c*Z9UsLf{F7X1>vdPCBpK#L2n!LV)zzf)mzEkgo4kPI3ivgaZtC8u@{&2lvvjK8A1xgfD7^MGd#KXEc;X%OF6!R65#+_Dj{dY%06l{Ot=D<Jxv%9I+A8`8+}!NZzJjjy<4kDc}w=ft6XVCkSkmn;nOu-Dr_C9y~$5)4g!4vmxos;EL#gzVbT~t0|{%vjn9y%y^W<imIEekiai`#n!<XhuG~pciO8W+RbSJc`rx_Bw*7%dRo6MZ**}3t#{O4=+<8n72&Z^T_s~%9L#L2An)fmB3*VW#pyb*MhkqAV22tFqYRWxHbFCY!lf<LhlVGI&+3nGivl<B9CS*TVqF6u~rz~rqJ4X&u;v)Y)ZJ%0Wd=oX9ky^+hGUKsAT`pXfCrX|iz&qBcU3!k4Dop<a_Eicqc|}gTRwO%Yg@Sl5|FIiwcL<;r&4bA!@3@_ZN`yQ@6q<<Lt5#X9J0XG;8mL3D<c19yju7d0s7OCKXAkL{4GDY5|B?=Da6QE2<Wr{MBnRmx)f9WWh?V*WwYLa(PBd8+bJR|zWtDXW@6|MqjF%PAt{dUw^q!;(WVHQa==~bSGkuB^qj<`2I@LB=qYQMUQoMMf7VLlC2mvib;+WQ>s7T`4n+@4;9=1LKEyo<LVvTJ~_nG!_bfQq)wHP-)H{15jz3{D>)2?0#7Hu=2H{k|i3rq~nvNGeG36r^{zSzMnA}vo_@phkT=q3s?BTLn>(=ksi<k=qFHz~qN4)mh+dc=hz8TJ<hDE)bM$hKG=$hBHWLG9tDGR26oP4S+sdrCd}Lnx+z`1>khg6_xip(v``e#A>+D3L$!TW|Y|(3-<=KH*g%R*-nFcqj>c^I11|4$@?J-1le=%CaA9Y1QIsN*`~>ASPJI?qaqDA4Q;8o{#gJgHzGM1mKg60`Sn|&SH+_JX4$Yjj&tE^07CCkkGP%fok@amvX^p%VCn~J{*uT<#JTEE717S9y1~%{B%g8S9%sgX_}%~;S#c*{Q>1=C<2_nN)A*K%FO7R0CGrhZFVY_G@xD3Fi)uBkABIF$SnF&c09wDdo@Ga(B#|Y59WGYZc$8}CO=;AZJe7-#Cs#~N1=W0|Ag>#j{y@Y+jio73Sga@$X2nPN<pf*5L>k;<o5;r<XrE1@{IgNu==pIZQ!r>)w(%&^eqssWt&`loF)E3F!KYbh&@m;c97FWD3`9rR!7CS|5J8xDYtdSWv5)(R*7k(xdhlTHlo`u>_VPwDopj_lfEZbgBo69DvL4)&^g#qivrW<3yC(5vOSyZE*R4H)?UdNxjivTu&5<t24iQX$`W_5oY_`c!VAfAWcXo-aQjzIG$+-u=z!i7{Pn#-$H__Zh~U}pEl(n!k9>;}H6O%ZG{71iA`X_64Pb%g6=y$D3xl{bge(*=dn7dx7j+eIgr6u}t?|&xPnhEEXXUOuDWmN58D05vS&JR<(dJjrD;Seps*pS7Z08`3plKzb>-TL1Fk!E00uBUe_X28I;Jh*fW16)4$bSFzig*h(hE(sSF6TZ|xi54~T=osXXmb;|WCJkeKubj9z@)WwCzQJz1SHlYrGLn`YO7g-1?zWRo$}|*cFjs-S#)(jkTQfkivQ3}I06V}-rz{5Tx#jRY!lttSGxw%NQ)hAL+H5QWu5_Hp#?4U%ICJrJn@up;Hm{6fk{%98M4BIW01DRniP2^-kpffCfyNtV-BxXdj+N(n1?d>`qZcKV>FGOqiMd@Wj_-dSTjGxkv{akqh5X;+l2)SA+9{;Ja&&+hh0zvfGxlgVJ>+|)h*y|t%E-76M)U^fSs?D`g&*X=M}Bizm|G6$o@se3_&@4rI*NWr2(UVgi;^M7%=sp%;T&8<gx7!d@jQ<*ne5}^*wB7a^8l;pp2R!!YABfgIh95Y_AN>r{+y-SWVq=l?NnxpK~ljtMR(Q3QF*WnyoA&EKn>PWuOs8+XIERwGr0rS&*FWI282rpI(YGy3&vp3*u?yIGAe;(^<<ORUaa~1e%M7pfRW&#sjh$K`94C6%h(Pp=JSv2y=6gkH66|gpKj3l`R7+dW&c9i#o0m5APLDtF^7WbkD&6S<ZDxY9B4Bsd}x&y~<PvT$Ur?%e7DPJzbKEej=sgo^Ba&(|K*f%DWMhe3q0A2Kb#E_S`TSKuZNn6gej7tm{K-1wUS*=($8YH2EqMYT0;UF(4gzv&0y*riSG$gP}MVLFYNBBCCLO1m9&E+GM}*g^J7o=Int20_;{JP#IwOJ!ly-BpbMPIu<9BF(&#F^iftDAO^tBi2yP?z_?iQ(Qt3BCI&k#ICMF}KaTO+K)8@k?lyQ(KE!<mSML{~)eo;&&{yBY6m`9wtRa#;!1BXy&df3SYs<&}LINivryIEEfIhtmA03bj`H&0*2dm6cRA;FVg(~vc$=MR8_zf!PibI${gp&X<mB8wh2~oA*7?})N!#^9!wLp3y$EED`R3~=q6Wi>=<skYlcF!ZYYz`pvfvOjTcR?E0TGg*d?R}AJgYUP<!+Z>ML{RvF=@$iU10&&W=S%q5Uip(hps_rpADtH{KufZUlsJBw$fxon-?q*u$uA+D#R|BNQ6NuFse#_29MbY?HWv9BS(EX-JfibBw!(=C!inC?C!MXte+G|2Y+AsndwJ0Cy<Gis?UKkPycOzvBp%<_xq*%$5%1`$;$=uGkd#=w#fgf_vH&#c=`nTm5PDlhO@agv=Al6fZwvGkO?bJ<DOl`EgHaKWx$Oa+U?)7<=ZOAXlTHb;!pEGODrzDDRvPLX&ij77pd(;~`NsCn{P=r=egyhc>L-71-ST(RE>`<7#ZN<vl4}Lm?0MfjUEGH_Yq2Q<U9&x~aI-d-6xn*bacBv?2zC(Pnz-Hb^x*QoP@zM7;~#v7q7p&yt%jw!C-<;R9pUJL-K(xiqTw)JKDMVwyip>}agCs6%@AD<)+~{c?I)EJkZLC@E>;Yp*)!6?Ze<KWovMthk9?Ua^OjP`(g&1A53>O$)F=C>(_jQuopg*(CqZDfVm;eyX-mAW(S7;VYq?bgnTZ#q^%Ei`AF59Hb!_Q|vQc*GCQ&Q8AQ2v;U0c86p7sw?80=XIqctir7^e}oy=c)t=WrIaz@#H?4(BMCHIN6I*Ho__nx`40tGLLnrTwvZ6LpY-e14x@GjQgdyKx@M-8T+`g**OPf5$=A7uGr}n=bkG+aO~uXyz(9c*p<+SMckp7k;X$wxUzRX?C+-V(|1G<2hY6Zi$<`T~bXRK^BY_ewK)}snP!r+1f^(>Z$rPSN`%EW<lu>{aT=jh*wv5HRkX{P&vm&vG{LGS=3x271F`hLq;jRh2P!Z5XnZSMRbg6`%^eViPImL^3)O3pkWC7dmwjVOO$vAis-6LkV)PO^RW*U^penN&J=F(P|AkxP{-8hXZ?;*Xl3YEpON21xskv=XK>yuWYXSMSLY%*6a)m)B)qh_<R86SUdzXwCPs6qcsCyQD~<qch&E@bQE(bsA>Rz)EFYaa!-)7{Bp$ek4Wb<O9HaF&V|(BXBYcNqKDwk)yTW9qb+}DleXIr(hf;fLIImXz$lpc9J_j}D<FhYQ>e)B9pX|9xMmZ|!mc6=y@8i$8-MeLo#ME@%iZCH7Qi@~(<&<US*SK=@FE%VgB&ayRWWBM2&cYfad7YO=c$g4JPN__c`|WysdIehN-n0prYP9+FdSpjuE@4F7Gtq7fSm5P5BG|F9lw4GB)TA%{)Hv#W3D?N`o#_`P$L%EO3lEvbpjR(tp@lv)laX>iA+<x&`amqo5mFrM{bCo$l9&%{F@Xy*v98e}v|x3UKo16Fnig=Xa%q*=O(C{;jI6>Y)8n>c3rvx@U`bkhOXv+=n7?Vo0U>Y9@A|3QMev`?hZv%C`7oJnBkavZo@|yt|N4)4*sM9SmEgT~G`?g8gPm5=4+@*-UL&I(pq%`-4QewnT~r3agaO4c1>N|n)P(WERNbyck5zfYr))i%%@Pej4xGau4>abf(i2{^(8z`g6V5*BH!iwpHz5WJAw`Lj??*onq7S?YFd<Vc@6Td`%Krk!$v!Z?oQff9F02kll?t5g)Z@8hfFlW9+S$~kR)61)YW5N2o7;YPG`Wr~6X>}lh}+v!{&$T=b&NqWax$~a5W38K7iAKK-E5U;d_F5xC?cb)ddMzIABGGIi#)R<e=&$bu{MA?b29Y@%4|#gp5)dtTzS;vs?E(=%bNurxh7JW(ox+{ZLmx8sA!Z<>6P@^3t<&^93apo?&6Zcr^g7!msmn_YY61s>2cWJWwx+<zXqNdVgF_fT)-jLhdBkv$q3W<tH%*55H6wzQp?1<pM;#F?Xw<avEE1r9Z}~f(|kJs$^cXFV>1st_Ztw0o9KX_gX+qS(|iH~)-AtEM*N)MB)h3sV2lba%`9s@od)#Y)Rli)7!MjNHv!()U{u6E^%#7a-380I?l4C9cA@Akl$^{kGyvICh{i&<+rS7l6K4^35;Z^&_Sw}`YinbG6qKspH!qLnMy#&rR7f4z^D84X{dQnN(6ku+5CRzwClz>)-qR!%L<2mTvOEa#;wDk5FN<|tmzrp)z)-hWu7?IA@)9V5a8;b`Qbx#u^^<Vgf00I|;abl=rXMz2Y%sg&uHMSueI!;#=Zvn%e;^=Y-fRRRE)l~QJ-jnO6$aF3Dg~p3gQ%&@HGvIse*H!g7SNQ+H>>7ZgqWg~l9rYGWY9n>F5Ns}$b{ZFK=)n0(toAL6gVhUc$klErwPGFSM{XSs(UHFdddz2<m{WAXMGWsGS8}SK1gUT&pl>QI2HaEH__S8v*9b^G&OJDY;Bb)0+Vzw0Z4{LTpIBq4DvIpZ_9A!yLg7h!n=z<o?h5<Y`XeGjH^oQNFI5|Mqa7|G#*WQtyx4j^Vd}<1d{_lkfdzeAWTxJOO45^I#vd%CMBh*OG^4IRv(F+TpPQ`DND{Y0a|z3Td!@~7<Tz5Q8$n#LRDk(o^LBqRg)wE4c<MJ&vaWFNMZyXt>_i-_rFC0yh#|qa0@W=Z;**a7gA3N+EML^@%)%67Wg^tHzXGrw^iuxE6V5D>;gZZ=QjI{i>0?;&o#niIwY>uA4dGpUp!j9n(1z!%wMU(maZ5fa}kdpfOi+Ar><%>v`cbe^-DbGvRwSzz;^YzSKl^M=O~jIY;I?3vJReBZ~5)rWPbp+s<K%@akk+?f<}ZI{k~IR{Tw?PQ~lRVXlF|@Wt}89W3N1*Pv^>~ocVvVk8HLpF#u^<hw?p2nKBhtkK%Ftn5`oe@gJVx*XA&>BGW2IB4hO1!Y&fURAh}z5=7W8>-qts?LZGAySuenkDQIp3rvvduTD&X0)IztqT<PZA)1&o?_BM<Y-|Osr%ne`0xR#_##EGd?m@F#Om8{=N3D4Pcz%LThP!b^(sJvC<8F1dYabv0Hu+_Wo)}6YLSq;Rg8TT~Mtv);<A=MqMFf@(Bk&5rRtdc&Wb|{L(!~ws&ssKlaLg$%`~xo$Pl+SYI7n&^m*OeJk`OVZ!0^)R9pA{qUE-*qZok;6fpxglHMJ<@{kCuMPuuO_r4N^iNvQ<sQxX>+2)u6~i!TPaOkdk*R<Vva@YEPu5potoMd!b|%l2pmXFfVmdlH<*4pZ7rnWIKeJc3U>zI=_D<j5RuZ<t0@=O@!lpb}5KQ!0TORWPe_!34d=6Sj(hp;01Tdm;QMpOK?Ujo4Fbppa^k^F;Xscu|m)14pasK&p8k-k;B=DDWyIO)ZQ>0)bM8QZ2W;S1L*EE`o!9LfZ~lo^Pk~XtPN<Sgm3B9u!`RRj>a7628@xLrT}wjS=C%UFJBr1*RZ-tB52j@B^-ZC0Egqqq@*aNpFUeE4!CUqiBN6%$Y$_mvw)OCoa$=5(_#kh;Uhk;4n${5hN7Z`=G-8Yj;*HCe9<*%^L_;$A<njdAfnyHW-vv`FdpM5^UB`uC)!b{>SSHl_ha{s^}zyZSGN(&_+Y8kps{IhcW}tv=Nr48IVJSrZ}a;8$p(56*)QL{oyViTELr>$E=uDAOD7CX%f5taq}2jpwAb|(m$ft<;WGl$fhMitZybb$WfQ6v&o3TfnMrHGFc!>Q?Q3%ztL$f<5v<c+;jKMGjG7Gs?SYe!*$Eom~xcf6^eR8##SR1Q4TCf+HK1%0H;O9)gstqWZNPml7Vr4T_)!kERMSWW=UHKXgx9zm4_c$J08)5LOQU7NwI>WXrz0Glv9f;5qe-XISX2&bBWc(!}90YBP81XOay2JZ*?rq(9A`O&78G4y!fQ&B|HfeliL@9km#!43v`In+#L+tajXJacJC8c$d>o4sgKxMcCic6{hNV5+`_Iu;P}j*7oO0s44Zjc%x98pOU0voT#*b|WIaQ!Kt*Mu5G%KNa@l4IlQ>B~6`~&Bp<+;~oUVgd2&1Uhf3MGq#qnS=(-Ud_`5I!9>9Kzhfst^c2hST%Q->!Nu5DU7XTjyc4$_)*3*J4&K%pRWDL}T&TnjI$Y+g!&=9WwOG~Z!wTgy8_x5726GjQw{lKA7&V?<^_8{IMehfHF-v`rkn3rWTbq&&~Df~UedL$*&K!8nDR$pSX!p7Sf;UN`A*!sVT~N-H5dqo-SSZbM4iAyVt3>m^)s6YXlTtbIF8=lo;~`n}|%;rC@&thf>cO@BgPLAAxkaBM6onpnHS9@)i>Ik@ZQb3mL#RP#MNTmtBAPfp8%pYs(Fi_4^h;Q(7D#-xeBas+2`WYb)Y>D?)ehm(IXi{rd-X;7Lyw}WZNoU9%!iE~o-8#@NcxnhKPCocLb!E#msQ}tn^1f$@$7|ES5WbOop9B!RWUz6%c@o%FHQFlbWOgB+r71>S;SbL#>IWs$MUs)XO20s-t;S5a_NyX>4wn{`uOc`$K!$8M!*kQC-K6F^gPpa3$mHF6KG6`$0s=;B4CuY4IAC{wKOHU$!zS{Dhk{&%2cGON<>+oU`bMjkc1ji|u%z)YwLCG$9+sq&qpOC}+?l~`jj5Ine?><0ZlwT3_YI~2Mnk#dcNg4C4-X*Lg6iJ~TRG@TGXCeg4M6t@iLCz*m?QkpX8x_@|I}IFRd<T!ytHx-zpppb`TSBZ8UYMa6w-mCY=m?KChlq0KJ);XSIxR-9DS^0CXodEtNvlw&=@1@Bo>BaAJFOnkWjxAEfYFem<uGG^og16A*SHF4fxfnstY+y#2&?128$w8NA|r_u&f-Hs;kz#OGVcg_(b~LcQRr}WQ;~CG1=E<fsTTT7D6K_sXo%<6bPWK!BBbrs6I=6whWdAnh!*;br0#?H$;0+HwL3~ptq_r8vn5CzJaf4|FTxZysfQm3@*W>-OL#w$xr2N~?AZ)1w8J-0C58DZF8QhJM<8%-Twe~pvk4+=7k;hv3!a(T!RgZ6hZK+pEG9>xmS+cfA{MBMF&%G~lg}rUe^db4m_+>TMKn;demTp5zM-X)dFShCai=ARU9XRJ*z3R2AR4Pu&--2^Y3L0o+2T92UAmy7?q(SmpZY8BM@u&|anAMW;Oj>kz)$j=Mdb(mfIBXHCwhN7F4;npZ+g5oQmx1EKKW@fb>|dC&o4g>stJ~tNxDuD81Wfr%7a;_wXj_9w-55($&#W6ug@HbB6H3PZM!ZAYrDhv!$F3~2PCiPhH}_NyJEtXWsItewO}X6Rmn0IllD<wD2=1k2rUQSsTS*(2f|$6z;aUiMxB^0Hb@JE0gi)5;l3$1$a81wc=bHY^t}zL97T}F+vJi8Wy>IizcWfF6EBIICJos9O{R(eFH*o1{3S5k$VluV)vh#6Y)nYVZ8$P-#dU;^oqXdzLjt|Feg%?^jTLG6OngYt{5lyNLhI0qv$V|48<`(&JRS;i1eiChp~4IsuFj*5Jqm`jI&NVml(NjW%5_rZA8yvbUwmL>Qc}){YA)-yE`+ES>#CR~AW24SxSDhUItAc@enFS(=z|Sn3sqd2Ta;EC*oz1YZq~4p?o%RB@-yTVITKNK-_&|IAClUNOPT|izt>43u_OT6MIiA^X0sbq-}=V8Xu|n0`%jm@{L&zgdt_Tsi4Bsf%D)^f4J|`0k~?>|8vZ05c=5G2XLaD6FEGF`Jh9o40>@8E6M*@tqf;or&jknS+6T?acHzd;GC^W>vVJ1ElOtl-4E+&hTx*!}M4$<czJolkK)M<$Z<DpYnn28Kw`B8~D_ha*T%BzKT7#TycAg97eig-k{4B)H;h4QDng7_+ii#+0*pXBKt-rXKLB-#y$zNGCA)h&2s&NA(&o3GvN+2unzTJ-Ud)4F?CmGiw$>b=v{1$e4)RJF=Xm|iod4qg>;P~l1%9Y@;@n|U|xaD&Kr~pS<ZvoCxMyE@;7RG63x*O%x(3=fI*=RV=;W+1MBcNirS~8xeSUz@QNKq~bF-QMU4#ltaE@MpnRfrr7*qJ{|eQl00^ZSqvHf9gG{s&jCS`m7De|7JehNAt`(~0wd(hhyETFsH4@^(let)3k0aS-1i<o5g#iSg6R;?gM3+_RuT7g|=7=wVYjZD(#NNT4!g6l2ak9m~q1)V^rdw5b`2-7j9s*9CCb>+X)FWC*Uhny1f%nn~x)ly&(rm1yOPCj;HXPaE4}mqKf`GGPh|WyVbY90a)DM1+O8gyhf5I@8K%?G+1WE=8i+BF6$8xR(BF7<8sXNL4r;K|NOBALHq(2$Ak?^)%Kd%cyBBk%iIeuSItlMRF7Td7lw1A|?dn3DG7YI!e;j&q!kdgU2Fsn|-jVEj53EZ;V#_Agov#Q+(H44#$~)O<7gS@~!ky6^_KBsPf3(e6ap(88RTaJ{ewnS{TJK*-v1bL@(NdCm_o40X5PDZGln9Bl_&r^J1}?lemJ>*U_S6;!q%3X43B6_lkRH`jV)eftMp19y<VeVTgW3t51FA-wvo9$fn51Ns#yCqe<pb7Q2Z#<^>&?FC*I}=`V;;@if9QM8l;Q+$^Ik!cv>~UQtJUWo<<;@T-n9T8+{J%fqLuvjd&U*V;2}2z$T*SNl8alQuOhNN}Wa7=X*6$jQ$Q;YcCZue6t#(!sny?kI$qp=13ltXQu9wnm|-Y?<!$g=-*wN3XSMNhx?unOhl}z|gQmp*y3p^^cEs*6mPVp}|>Ou}V(?Nn06w#A9vi+1Ls9qfX}b%VNQ`Bd!sv^c#j^wY9?c;$v`HbQ}z(CFWyT>*EFa2rb-Z4#Ni2Jr2n-77gUth=6=Ub%f4ve(~^BQZo{-Q+Z{k=c=w@A|ggfQme^DvP^(u37+I$T8?TI+l_~gVktf5v_d+G1B#p56{e}CRe?YW;pm+4fZkhrkMy4D#i|z!9PKm`wa1<ZHarWL;E#$^0w=-4x)Bjd-su`azIqbo5l^jeF__>cRa+ApGYC^|Bhzx0<C^&Hs*`VcGQC|*D|otg5h}Ph%B%oc`b2k<m4`bei4Es#!Rp9vUcstuvEq;C)@c`u;8_)sLynUzb9dTneI1L0=y{G$Fx0}`TRSx==U22CcMlXqlwJ2$DOZ%O{>Ek^yR}1N(Oi`S{*-pmMtSt3$V-KAbBx)6GHh`axv?zk@C1hj3cLkDyZCk+2ic|ApiBOmGq8>|L&2T0k@nRO%=7}wF&e9#^jUo#6M#FG+Q+s!h)T9dWO>FxW6f16G|%k}I~GzwJorCd9zYauJx8KFXEgv8hL^oT3-flGWa0d^BjrfE<6us7ogjjKnSbtaR&+qJg0&BY2*U1b{(ojZu45<GZ}6Qlt|*4>%zn!`Dg4%K1*_KGj4;_icwgz!Mo0#FIm6IZgEm^ZDRwru5UJ?ar3xaRdg(?&mqj|Pgk@w{-A4%-GfMS&jP2W&MQ@1+Fx`n{N=qZrDO;HVuH+y2a$6odj14Ia@B{_uHKtD1DZx5Z*|Lt!GMORj3HSx6EO$9k_AW~3Y~v9juTaX~=y2eGs>l+&?;v)A$Fz*2Q9_@#O+D!fX)mFPq{_llC9PN4SEa5{T(!zOkA#~voDvgTp&>1giAlZnbfVHu_?KWFVNWIm_Xbp^w4jJ`9IaQS9oQ(hWUq7Tk4-%Ik|TI8m^&+cVnRO(;j~}4SOo`SsZIuiQhAsJiIs#&>JPAJH%=4}N7@z=YUAN9;*t{KiW(Tsl~pmiP{sxTO)Xl8t|WL)JjJPbS@Xea=1;Y`6baZ_C^rp?<X;ntv|1;lA!~-*s4<7$7&!_6IC`m?eCdR1tIxT3J+Ywf(!p=7Q$k}E=v$IZP@V4G+Z`ftl5Ezh2>p@zNQNWcktlo*h{R*S7UE@D7^43Xz8>;`2IQ2=&HWb-IeYGaP!6T=-o`?&)toJWOsT4Ct@_y{1APtwffh{|&ecfGZunt)`!?}@hM-xqgf7C5UT2o!aXC~1{%i8^s3jFe$AGGAdW|c#L|*rP6f<tFkLzvmMG7CaCAEI`E^U&OL3BGOS~v*bB=8!vxM||BVlX>IBOx1Eebb}IezRM`EwyY!;w<R|nYnGaQMOO9rvV3#MvU_xHvUGF7$YlBt_p+1Mzn?eYcKrIIS6F#+*sK~7@&ffucr|0wukN$W<g*K?6pb{260SJg+r;6mD%YfAX0Be!EI}cf?EM`Xqlpw3ZFyz<32#Q2f3k9dw?niMy^xMN|o$%#a<Tw_(&Z^<hvhH7V$1I(|)E<NM~^*PclpR1zC}kG@e!i{n&s!*-zqr1Gs|}3ZY<1prDT9#|2y<=5(EN7aJS=$_rD$PoonW85EeXwj&e)b(vzf3V%T%3mL<Hyh6Vesvy)vsnRjQI0O5##Y_Hcr#**LZp_f)=fP>XJ61Qe;`9ER;{_<1XV@%Q2WXK|0-QdmtIoySd@~4hfg~}XtB_Qi)O?S^YF5=TA~$NhzkV<@aQlYY#7sfd!?->aQp8(_?t_^OsP-oeM*d6uRNN|k_cFIWX3&bB29Ek2pYX<oM#X@f!zA9El{rRdDY<<LF>WNoj+BiN0h;r`2dwdyuR{WC5tQd#5P89(9epRiS@zgaaL_WoP1SmjsxiBM`(78Rn$3#UhlO)AD}jyOogHS%_+ZO+x_ProC<)x!m>YjHwKn6<2}8$DZV99>L0=EnJF#opNpXaV<A!3ZRIJ~}DSl+AVWh2NAE}dyZOq*JG?<iGg1)3F5)2suIYG-xMINGwfc!ceFX*eiNM@#qe?@<M0~IFIn}7{=h%a!ICO*w`4X!5~+E#s$7v#t7q)in|cpfDTmAvRzh4TRBLqW0vVTc3oBaiR8M_n(Tnw8g^4xv+vZBVHGdNVyZKfD$zGaiI$u-IQNI2Ep7P6I+EfGbZSB^Q^n;{%pyaYyqZZDjHu7Ag2)2@da@$oPSo)6JWF1ZD~NKULxHZ_oufJYYM2wW_qpPYngyMooZoJc}DL(|Fc_j`6eUm!*4T4=U5BPzh)vkzL)uEvYOA(s=V}d`)za3HOl+B-zCIpZ2pU&s;V@TQaUOpCJCGZ|oeFu-wmuiDqAuf=n=>`+ZEpB4Y|EU;{ToMuGg-rLAZnUhP8dCR>T0WVo~)!~o$19E1+#9b)RX@-{PkKQ<Yh&wmLNmAqnv*}62Fq-JKI6zp^Hdn*IEUEkuBDN0*ohMG^bBG|xcB7;n7Qi`rucE;*8mZPGikBZU{AMNg<!_gf-h#^5R_!Akte}wx_gT1-TKk#R~U$S#)?3X*?<Nm-MvGL3qoqOKE?K~5t;}M@qj-B3}0Pr<>W!akC$(rzTL8|S<qI3U%@Z)uw!^X#YSJOl$0iE=Ey#^m)5kH`3&MjrDn3`<F6}hL#WcT;W&5qt}KNq7nQ3`2sPt3v1P`SGY*BV&!|Axsv6%Q04+No^(xeaJa2W?ggF#1JJ%|3?-{K;zCZ|FZSr3!cs?pYk)lcn)lvj;IZ1cWQT^8cqqo5MiaDzIgI<t)j%7e~dKCVw1+{q~d<vvBnwgU1ckmwg@KwRYHs-c@JszE&J_U^c?JVo*;2For6*4(wLcWcjp!3F&PFTCM`_c-xSVBga%^Sc`-M&CzTE=@KIr5gR$K%>+&^7M6w*CHy+yJbhv1IrPKzV{t<5;x$4+PAxjO8aL4)es&CoJy{=Xlc>8-C1`IXXX4U9ch!Llv)%f3_xh`Ct4Hz@Kg%{04%1oD0uw~j?Ca|~!Whii!t-8820{B)^w60*``Fgut7~2KaKlT{&*vhtrJmzUNBm{~Gfb#@sF?dE-GedkTB98=)u}!EP9(em@ec;N+jm18@LxPy@xb+>!*_ME0td^%>5pfC8i1sH5t$nMYo3FZ<2ZQ40;bA)1Dz(3S#hJqw2h9DZ*5@eU#Y*(XY!^Z2S@@8ktN5J!so$H`(v0yD?9U=J+Yd!k4zXu)YN7HOyYv@XFGVx6opjrVaf~f_W9S<Q!ncKk(7HohcU<r`H*IYSrKi`BJLVk8$8m{Q)`DM;aG#PO*IghpGRNL%+U(TMdN$daD<Gt&(jWJ38L~PT*`Vhh+h+`#u8GeuupVMyUyO^w-`c^)VJ4IdVJv!V((Rk_VM<cz`}JN5thd8qf<bHq~TjsT>_bP(;rLr=FB*IfZ*GjfQ~~TJ_jDZTYzTREV@VGB$8b!JJjbg$ex~33SB~&$AYAfg)Bz#_%~{FF|b<M^f|a||82)22k@XX%mn(nut~tw#7w?kchF(Xt{QY45Yup7iAV}#mIoW-tTlK14q*KT&HD(#Lu9vGDX}kIbe|Q{3Awhjt)?%770;sc^`2O5f{56FGkUJ^VBJDxurPWyS#bz2=#M+9WYd5PQJ?HE8QQG92ueUxgrr@MV?v$T0;;IryGYHjTA^7?UKD;2FFri%m#@y4cSViBGIkC>5AhPmi++QKpWR!pVFC8Rtc$2cZi84r0i-y~T$&(Td_8oc$gP5QpD~OYi#ffnzausSuV(JAopK8mDMRx&%5YFq?Lv?sF%g&Zren#J%_c?u=w2FsYX5n2vy#BINS%?R<%h#m%mg}*?e3tJpReCRqhvsfKcLJr;0L;>VYEXwGju{dEPC+L|Da%4k7Id}+p)h7oN>2lkM$>eNaqt28444FHlRxvQB%p)eyPl8Jw3g3Qv%c$^_I8bg5WV+broJ%sk2OFr)3;6s%ckxwF>EDy2~F>))U>9CypJAOiqms#5Wm$4kCEDlCMZZX+B4FnqxU->wxwPe2;LhTeuFO!dwd=n_$#iRQSulhxaJ1v3B(6o4I*DU3BD3q`|{6=%IJh2w6=2v4gK0Dx8>*Z(W}x+$%K$R04&kMI9pB1|T*fN0qj-OBUb5f@_KnLHWA#BX!Il(g@ha@t8Sx#;Dqk+V-4UzsUxw<cc$20-VP1p>1FRFq9g0tmR7~ncikKT3`vFMf)I2a6ypM?SIQU1EP|F1epnPfMw$xF_d>L0lFnri7k6PX!!33fBPkt8r{1*6`Ng0<?wu6ZS2+qjsG#!qETaA3H^7EUwv@cXV0$ZGfPa?1oe53It1A@o0n8%5L6T$PVO>$aSzH?>2u3$p5GyN0tYcw>n9Yh@k|Y>KN?z%PNXB{CW^6f#_43~((nEZz~_(zy2M~4mSe5aPcWsNdqC$H2@&R0#muKC&6vzc2(~ixE|dAtRQb1u(ZMnZxW1>_$ai1_(ArZOhrX&miggPBkpFb%N|vQo)x&O?fs{*#9X@bMp}9VFHGpOlQlI;X@hAp`-F3r3kHi4VeQJcz67V)JDA{-QT%5dA=yg0T4-XRA!@3h^TPWzW$v3=>IES%#pUMhGZi={`4EuY*5yEJ8x%RV2rq^Vcib@gGOaZ#udmwBqF_!no&+lTQIA@0T4-SvRfatKTBywW<-)H0tqLV$ZsUys@ZV|gZ?0HX%I464^5DHoCkhXt8tc%mP8q)<lfGg67qPd_NF62ws@Og5~0Vis>we0<l&5F&1)0oPc_5iVCvIH=qCCQJ6S1@*K$sRuHAwt7@P$|0s9%hi=U?#&Fn`SptF7Y1qJ*{MUFk$5G#o9j?GF0=KJP%qNSBrUR!Vux5l+YThV7q_ouplsx9Osh7p`%B95TIVkhBCuoG-p?<NJlp2IpQ7fDuX<R9>;&x`eZ3@8?H{$9)JMt|GafumzH9@Lz^{9%O2E3jW-mcj7QAey*=I^CT~`@=Ftel!AP_~zTzjVC_nz7)|g7KY!Y91)8o7}t5{S|yYMLQpx@I_SiC)RvBs1WYI>XlUeCUa@5l%a+!)_y%M~9O9zy|bN~2fAFNO`Ak{Zt_Wd<Cn11BI~a9iWkjJ`D)qBGrC9&p1QM~zJ;`LZQ82T`HB-+FO8kNsNvKy42IL|+1fJvF{T3P)Fo@UTzMvjA@kw8IqfSX<A*^Y)Npbw~^6Q0!DhYvO{j1GZks%yO=x*;tsQGp-B%exVv^2b8!#8fX=~7Gfq;E+R<<k-!0IZAiNGqp0Ft;gck}(3Mvqmor5@)iX2(&46@}(|TKP0GOKLzpS&EKQu@(SEKayQOA9eNdr}?ND}q43b-w(m*jJKP`FQ$QPDKLgV*|)l3FH6KmGUxf4V3{4$CdIFf1<Cf*ivIrp<ElWa3kBzZX?5;<q^Zf0Y+$69YPPu1iHn45~gYR{5UiNuZ82=qW*4ljv(wWGNqE6V0wpP$|!&e?X4|Wh6Zg@E!q4p~%lqq7k!=A9B(V^ka=M?8Tx<K^Vk)`+$f{Ruov$3*dVXC4Y`0s}$v_vH<(Oh%VdloOq9YAqT}{QXzodb|G0h$cYG5gj`91F<}?c6)iX&3Tb+}04RO13%{c9Kls$#Y+8fN#hDnVaRc%~6U}{Z3wJx6+cJUJJhI`aUU6`@^OyM7ld7Wt<hxvN3`C>y5HSsv<Q52*muuCBbzZoFM)N@Q>hX+Kiy(A19Y{s>a*Ro4GFS*(Y9o4S=}JcGnUhSmvXB+slQF)K>kJqo9xa8DO`MgyCL%h9F@F-hu`_i)oP1yW21FL89{n_lS!rdcY=ieQL5!`bicH2xv9l6h!L4NAlYgagZP4Z@uY(ZD=(Z(9p%|OO1vNt$bKlwmRo6m8v!gdPeUtWTWtiC<V5_dQpBt|xjvK0qaiL~-i$1sd6bW4T)}SG%e5Fumr82UC?@E>av?@Zm?K~1HMP;$sXz8W;Glz`B=($Wd5Xh0ZF2%%ZAep7JNh62+$oh;egF>Sq=S|E2RpH3P5n90yJj=(?ex4F+q~`&Jx})Pv;YCE1?WXvj*;F-frWeX-X{Qx4{X*XTa}WKrCPF+tqs5{LCC-USXHBCzBSE~fc!_<ZrQ1vq^O-MQxT01?JGGoawLmIDRu8_U`z(juX>Iz*);RPa8k71`7|<9foz$2>z#%oZ3qa4S{#gP=*o4;zB6RN9GIrCo(t5$2dC(QqPbeCQRx@#A(OgZ4wyhz9m5N%bwMBqN0+G`uBjS}x9AffJpzOS7PuE+JJVm#&CvEWj1J$!mTYYS47ZQ^>;zKTJTi64VfSAwLan45E5N$_M2HUqOV9BE<9o%Gf4f&s1Rv^{#ax>l{fDdk`TW?gf1Do~}O6&lz$30f$&WGT9E$>TM4NX$v@u(zz;hd5`a<;NW88<F1Y=1J>SLJe-Hi7#N5_)*_4)x9Xu=a1g8i+~Opk>UPO_2;SH#NC~Lh^$Ku(LOUMJcYoz{s0iS$Mk6{7XxVZKQ5<tg6oft3|}jkT$zM(Qh?;l`K`>Gj?wK&RnaBVS@QOVF#e3vXQ^mBN4|c|Jk#Opiod;*;!Q;$hP2EygtO<5965D`V$HdJrTyr@}UW?JK9<iJGdCS8gs*DucK0IM1;S$6ZXjmheP*}|MH`zXnHA7r<lbB%eW^0py{(uxn94pE+Hqk|KkpMDMz5=!f#Z;YK*SRqfvU~F+dd=(Od41#izkA(rN`I_Ez?!<9Gp&51??|!jKyw?HXZ4p(cn?J?(X(89gt1>V(-~!z`SoMo{V_{fot;6>Rd(;otwHmi%PTVWr@(0EK60lfW=8L!X)=F4TCJl)9ryTd86#AIrEdR~}NQ8p#K4&aa}K$pum5s(_-Fe<Te+_6+tkT$5oxV-1LIAmExCuy*|^<2^3gr#^e+)jO0uhXjBVf*J%!0OC=5)*pq%?Rnp@{lfyJD(+qKn9ueATl^hIRLz9gi`P*I0%JYI{?zhol|Z0knq=`=+8*3G4OcM$E{~uEV50lu!cb|-UxVbL_ebfhXZ4C2xwoPtZZ&~-X5qqSt23=~7Knte__$7C7mX}=HoX!ENJZ`ayWvJ-aX+>TUT7mzrtF5P7Fg8)APCb@zejBAN_s912mMJlVMii!oTYVS)eeFGv9RyY27&q2idk&2+kjEpFHjc03tW<}gVkdcomoDHEfGT7aJi2R+*h!fW$klL#T0Uq--HrZj|;z`4cW$ChHK$|!`5mD&bry8*K@G4BWQ{2pctrWE;bJ|)s0-F7xTLCt^MM4>nn-U{;&UOS9O?ie+f)dT!BubsYd646SrSNO<Mj03ZYEnOhi_1B<!z5z0CmtR52q4O7Aq-;e-KAkYRkgee2G8Q>2-QgtmrqK`~;P%;8}vL%+ZhlDKSc;9lC%59pW^2;@BakNp3Nv;Wsr7zQK@>w~jq<AOAtR3%5|+{dq-@cR`W&LWHW%VVN0$6anGC2-^(6f@j4PbGV{?Txq4itRxtKQNQh<d3zElrF3iBOB9-;}PgMDbXJc{mqIwhzTr_VSnwVw9B6k21=E2pjAdqFca(zWFU|O#m&3w3ER!y<AP95hF;*#*m7BFE#i>xMgZGN-#qYdX4j3}OlNo2<g`yELf{Ral<OcYg8yVxq|tG$_MMUIuV>vh;-EQ15qtI0=Jj{64N-J@3>oZJR#KnwSBm=J6EzcuUfh@R>@xtfu-(E56Sk&;a`N)IR_s+e2UAmax?{C!vR_FvDd${S-6x?!%UebirM%vjclM%)KqTZrpYLVuYJ!w;5^HL~C@>9F!nHb+u~LZuv8pK~$Zp%#@$V6qUXdr|%6|>m%O05cdDZ6<<0dC;q<N)Ia1=_nOKF;r4@8wGR+?t%o)UexA!c`ZlrZtysEH8K9;Xt7)LTVD)~S!~0%A)%GR&jC?pfk(d1UTqpr_ME6km;yXs=BMLSwSMQr`)i<#q&K;6YEAJCK1zh`WacDmn4xO{=WFn<_SBGlQp)#^rI*#yuseh$3|rGkx=byY!FN>-!|dsb853VW9La&-$3FgaLE@JGrNEuHTXzdeh1;ecn{(F`;1YP_R~+*CR##w(3o&QWSo5cZ92l3&De9$`l`zLsfH1e2O88rJW~f&+2vQm!qs@qR!Ov!uLi(K96;`&Q{L!7)}f38xlqvZWLWFyCLjvaM#b+Qq-0usHfxXPa^-*=ne3^MWq6;2$nS6wN=v*(-aO{8}sz!vF3MB?1XqHPxn8rB6eN&v%TT=E-2yS<E=F3v%)1rbt3jN-r5DeuOm-)Q5!#CWh-}`+qVko(oa9T$q+!Xc>%0aD$L=gTgtbJ8A&SC(tS&cn?W!^mVF*>zG!1f?b2Fs;nK=)9k#`t^aShT+=#|J8R-z|t^?Envj&b2b(sdtsPig`18?VE?$hZE+EQ)5%Ir2}#`;kuo;drJy<nn*r=+HSY)t*p-;7QQA7gK*X_d$@WtK^4wT9CauSPc<yB>Olw&vU}+3)(3QQU(kYup|Uh`W1&<>?xYM)is8EU<*CYS}*P$Z|!mDVAGY2*~^Gt%~I9Bft6qrpNi~5?jN-;-Fjxs6B1IB_y!FrP5#vn6YIH5d=?=izB=JI9O~wsML?^tnTk*q0Sd?H-7}G>-ks61@Gns`r_h2ALiM{l>=?Z#Ul?Y8ES`UJeyh;YzJc|PA!R642oo^T@S)JnHHX?zX+deKt_JYY#aSX-I@CvuH}Jm5JPa?g-n;>fg2XIJ+Z@)`UF-iQ60^k%xPtK^8KK=|7j5M(U`b7WG(2~yE1qXbX)HBqpZ6K3@O-2HsiRei?O#f<{e6Pqd?-d8L`bv{=r`0o)R@+jD<fZ5*1A%&!yFU2BT}=jt2#B$gJICGI`~#c~PWdpxhC5ZvYCPGI1!mtu*RGsup8&+ERZ{p5!$wQ)2?F?1}?u>@hww$5l~5#YV_InsjVmnS~iQLd-I+@QfJ86rAf2ULLLux`8*Q^l?pCEP;qmL$w%x4nyj7f!i1IUEv~&QHkdZTz91a2DyiFA`^^T9|lRyV^28gozMCU)1$QrDeeJ$;ay(hrH6=E(PF{((L1sB0Zohq-X{g@;`m$uD@?@c`i_L+1<)-`BG=pu0-V=e6%Nd^#}h(p-Q)66P@N;5RO?oat_-+b?IbfCP+)dP1_X5zqZ2=0fS12=y*;s18v0&em=V3G5G&q;2>Ehp5b)P$6EgID@SegbnRjr^WH*iG!P|FUno_@7VCrY9Yj2Y2FEWYM6{QiLIg!G&8l~6k^Qsla)wfEj5j6|6+>4#+wg@l&?QL4uf1sd8<(@rXmT&W=wf=NGhE#F4(>_{g;PYont<5PMTot&|7KA@7e&sGEjkx~!@+%0rLmeQypF6=RP5rwM)<zdPd*|DKPczZKdJ~KZ-Iewi7t@#!g>(K{m^JdL-TqNB_nWZY>B`FSMS`5ClCzUKEaRI|G^I{lOG1TopM6iEkSbe#7~*AE4dUMF-ai$B3bg(7RJiI^uw*wjsICpn2pn5i45kU3zo-c5`b~nL3gYsyCl)|K%bq{^isPabOxMWB=0^S4X_Ei($4MI33xtRNuXJz&dhTKl(}#z}sl$tZVaAPsc55ZA0{%1wNk;H~93TYboGoAynB!3;Tu^cv6vx;S(+6jZMk_hKrpTBH)O`uLnExtp2K`_R5Va_5eC5d+>dl5pR=UO>Ar_IiXB@%}G1=n*@A|HgCqaI_=Shnix$3E_8jnQOQsUT{<^d4FYs9ka(a@@W6|Tawy<ti+QKMGz_0_(f^>lHtfwEJ8H++lBmF-1bRFtK?7A|koGQ`%0qDiZFl=ud@z=JGslJ^v1hyh8~J6@!P>U28t|Kc#siV+1Nk$nz<bNw~JD#>lG!%U=BRzolxB6pR_)Am`a2x|Dchc~C{RNXkYsQx}7Kzy9@bYl|Rry5#s)AavFkYP3AG~_Uab{=$nsLCJGk5$(9eGFQ23%B6Q={i!y&40S9yNw3WVUqdR@=Mn|&sCDEHvP~lz9c#<W&Pz5n;J5SeH)+*SP2lc(KlIb4oB~mAbAc$qDTajRGl{D*V0X2TkF)G?^e7ZQqOC_JdqlHbkHu@mz{Sk#lkC2gSQY7SF*q6h`?=dzn6v@m*K3IB!-nRhzo!;U|$FS7z>#`89_)y&?bt}IV(dQ`7D&ZYy)*30g7-`5)m3asoJI0-JS4lPg9iy2ZgUfHtC@*0oLEdQy;?b=Cm$prE}qiHZML~FJQ<aOLh(}aVxKCJ(g?tUHExo1rx&9QB2lLe9sPpe&jhv-69s(3S|YntDxvZsB89~xGd!pUS$d)R3eI&A83^9?Qo9arKxe}<#^^CAkheqwepGa@Ot)eBLpxH8G74f>OdL)HfXne^e6O0^m~_R#|G7hQ)z*eWKa{}N4;d};k|6W2b_DvM#V(U2D_gdj6-YI=$@&G7>hnMU+1zd?AzSym@-aIrZ<v|9ggi*JxF!)gLq(){<7)7Arb_*P<BkPf|enF&x!aHHZl1!v1)P`EeCMu#!wR#nO^s85!OeV6yY*}91or`(F~{}dks+MG*Ci7%U;@(wI7QuhwKO`$WrHUDJ72=FsvezSLFQ(xjAg`J>}?(t8>AxX(IG_XRB9PO-tov%Q~)|1BXPNarIhX*I>0EffaXBf{0}FR(+=3ieOqt6%f@teyXJAQs@Xqh7JYkqEgg-8kQgMB;D8H@FG?eGCnqCvorES0@8m=v*vg$Ja5VHco(^#WMf|{#@iaa!9Q8gdymcU_aGhMmH<|JmhGJfnU9i6m$59hTd<eo@gf+w=p-DO)VPd*4}0R)kv}qJ-4hqu?r1{ntJEpyer`OiR>CR%qe*iq$tjGa$kg&oYReeea#T0U;Ye-B3%o}o2F1u-Qy)DW3yAc5PSY6iX-VO#@Q#^Gp7}OtgoXS+W!HYN#$3GDOigk<E_c@>J<tck6KwV{attI!-t`jWfEoy&)9PlqP68#vrV1l(TbUwLR^pxTFV5kY2%x3XJ-&loBX=cnlaErO!Lu-xn@I(G>n=Z6kT92(A!gBuoZ38ctXLPK({rTx>p!WswFS5&JGqAy5^$7D^DQy%i;n+!Zp*H$d($mdXqolx=mc9I(;RubeukRy$ju+zkY%Y<P9V9d0(jP0^C1AyP7_tih+bGJWf-9E*mS0?&KhHDavLN^KY#8)$MX0yr`J&u>f;xS$uJ41wZn&`0k!THmzp#&ut2e{H{n$Cru*%}{Wya{dlZ_O1T`EQ9OSQG345cSDOt15le$SHDI0J?3upE_5q{(jc|6F%1;MyZp1D}nj7VN4ERsphz>6Va--tV5xd9b+$<M(^HY<wMODw^V);reNH`Z=#zX_#5AXb<o5;&eSYFw6UIqb>^NufG^XR^aL#7gw~?R$5+h4;z`Uk(f0FvX2ATsb&1IzRom!(eft&q`Y{P$E%mSJ|r$)dgk-*b_$298R2lL}y?d3yQP%(3wLaML?W6L_<7~f1&U+khjAgS0rZj8NF)XO<+WcM36Bdhj1sfUd00#a_9nN&tgFfBIM~81r5zW$lvQQSWVJ+%Bx2pkL&`gVNR$eSzAB&RPc|l-WXU*Q)D-}tVT|^S4=ozLT>KiGI9Uf%ako=3kYKXW~35Ka=PsUnccS5x$UMzOB&Mu`xa>5enoVg=3*k;4P_7YI);%R;-q?2ZNX8Tyz*xX?}2_cEh$@Lt($KHIM~Wpa0`f=EHA>vuy->Ni@2uIf<_apP|Go`^=X4Dx1Mv%i1D&*l@5%%jgC_D#!KMQ_vr2*;Y9{P4VZ8&Dbmxl-oQ3f`yFhYuR)%l|K>SdTbnl2hX#P%FNjtSl%5}cA<_HPnnF>-Ie!JW%MCF{7)@YBljA#<3e4XTyvfk^zUdJU#)9Q~1@_W`R6{;-Y^5zPpM=NZN%^L#mBRVBO7r<y*Uv5AEhnvb`lw-xUd<BFgvn280=1W>2yc816rxXs>i@5(8o$-bP+CNvJTvl&XUy;#7k`~i#qH91Bw$ky!;mZoG7Sm}Yg(xYtJDn0Ax|ALkiX=f37^N-1f43TgBW$xd^;Q_f!<2j$>dmRTugFjG^)yCu^G!xPdCg!emlX`Yt%5z*tbL|XrTe(P1{tbynt5%A;o2Gu{hE#X%l#oR5|cI&VgtI)pS8rAoE1F#T8win~VYfoCg)%TGeNBFJt%uwSs3)s>F{Ai$oPjaryk=Lj=WWqv5}SXpALb#ZwX5JF~0CM0DUbY7N*0PMYF;-H^2fUEKMw7@QGIm?wDlW+b8P>B7#UxOeqtB^x4A=jBN7Q3^6%do#r<jL{3avlJC4`E^U{I8RALf(%}P(GHwC0KBk9=58k?3FSNce)#hT{Q-fJ2BxT&ynW*xK}lbF%8+UNhHx%H3BSzqDKNY(QXmb$BF=4il;1DCRMS1~(Cf=CSy-$*DMH*PS2|D-U%})-?yU41i2V)-Nr5K{bwt56d9Lt5AFvz54T#y<4-x<JP`(*;>VBnAx+Rt~P&#9J_0xmc1CmFv+DbaDYHr~FlpQpS=TMm7hZ(JZnC}6pN}`qLFK}{fu&*#=(*e;f=-xu|tezt%XxCj8rC^P8#EZI0$&D8F&;rRl1c#6d=wdMTlP*)N2EqBxCse|5TqXcIXB$x8g1-A!|92(qJG0zdHE!_+l9%KwOL<{k0_8PgLCipV3<_CvHp+OlF8z>E|6l&=nSOI!?^#9s@>B`r4*D9wVA_fmyk0L8nx^ao1Qb&$ey2gKVgw{Kf{NW^uFDOV{W;J9_9}{U`pw+?$DFj=&leOdZ?MN3*}k0_klkzWH<G@?ybgWa0f#tR*R9$$*<@R-EpFz6(T~;IQWDs}w+)U4J_2wGf-g?-;~(xw0KZ)P1OKQ^&lyQ~@l3tNC=O)*Jw##J`-W-2_oKUxNc=dF<F9Kfq%xr9r&*?b7`iCx(HCr{tgJv=mgr;;DT^M2!v`+g=W-h7D6tg6e}e4aN9ziv6GDrEJ|bjy+3!$Euu|eLHC{e`5Sxh}&Xh=^E&D#|FrtS2^K~hnz%=^^QHL+HSRLdmx#onfJEkJaJplDCtsZIVVTC#!C$Hjd7YG+f^DGx&7hV}Jb=@IDE1aOu?k4v45m#j@s9jd!ByxpUgesT;N3H0xb@NlRcn3l~r+^Ur$Po^pdL_+}WqB>}HZyF`r!+Iro!h3@#a>M%Po8u#MV%Lr<wIW`QNG|TN8qvg5o2jlM}cR(j)CeKU7-6U&dFh;&qM-9|LD(r3eQrUPK&|yzm<z6ZHCYwGEzm58T>>Fs1Jpg(pR3JB`+BS(^i^n1YXE`rsn0(+I_AU5|_ZF6~uAfpI_fQ%6WC)ilqV{Y{`j$$B)Uv$G#-%y*l8XkNp4#P|3_#1L*nKyB<#PKOy?nyrLlt%<TfQhH4S;0(uVpn4f!(P-iE3>Xa4^nytP?&8Z5~oN-&=ri4zGyt8ADEp_cY8$_gOX$Bp^Ofl=Zpd(~Sb9;8Po^Ecg2SuCd5Vl<2ik4MALMB4uhBrHlu4djVtW@O$^7wxY)DSM5IQ4xKd?$ux<Pkv}6_`o@SS?9HO4FOKJXy`=$~)XbRL&p@`ejQa(31U+##Yx96KspuM$`3gHF*4>kyvE>ql;s+L{b@N&Hx>Qb^?RQYRCJB(8`z!i@>fC@x!Ck)$Ad2H8dwt+v?+`388}}k>|nW2rZ>Ri&9)iz?4nb_a3k}5ChQtus5sV<`TAW`=Eue)gE|LVqrnGd;k-!hqgW63N{Mh&QlMUVmG;8HbhM#ss)0!EzP*ZuH1NbXLZ+0EK*ClR|qVUk0QBcR|W%!sM&*6O2qOJYqf&0^eglNr&j|ubsvm43noe{_$}ll)M5{?b2x`3Af&|_L4l!D4fDEVY4#a&4%#RGuE|T=;vAeklMaijf>W16RVjf=#{wV{)&1}M*1y2v?<Vjeu@~BY%`zmqOMs|$J)X|3HN&)#6c50D&#kvEO#7hou@Jafwqlz-&-w7=x=cEB!5(hDJR{7*TPcY_=Man&MG%5O?hCToeJSP0X*#u@91XW-l~PmdK+_o0aB=o#esUU_1G5*&4N8pUS@xm6O^rP5SCXDu<py(|ObRaQWkHje435XiLw-XMlQdKBS@UeIrcKG@nDMYt;x^E(T{dY8I0~^k);n;~9T60`!2-AKo#|dMnUZ`=W}9(SjEK`z1w}>#5qD<7P*WAsL*LA`WFnEwuN5*xJP!rW7YJta1ZK}LXf9+59HgB+Cz>w={Y{kWohU1vfg}3I!-4#bzQ7?hBF3UJ?7*g4XbneZ!Bex9>{^3I-`ef2R746bA#+gYd48q#i%OouJU7(#zU5ckefKOr;g)qLAgszFej+ifHxm6a<g^M>8iGMT|JWqo3Pid1E7*<>8XiFCNmk$fkP}Yy^r%Hb274DrSw?S0TlDklG7;ovG<EIKV74~wEcCam%6vz7fXWeZ<sr?nF_vOJLrLi5Cr#!uFCno;lBm-qI{npEbJ-U~kqxlBl}+{3*<=o%X0~m$eFSLkyIYQu!lf7qHIS1hi%>*se{FVm&FyKVLv5<%M5)s^K9BNrPC#3o^351){Eu;~QBxGAh?l&)UDm-9`KWFs#Mf!8pyt9Q`r;U(&4yj(3VO=I6)5Uq895659S=8vf{*cXcwgccx83FsLA9u+o_QeI+7x;q+)Em%2SiH%ELjer8mv%2B%qlDmhUUyB9zoM?Lh;?>L+v><uH35J{kYvS$=xQDhGS-++BP_xof3WJL9sqh+sq&U3`HQsK`{Tz)e1tNcM_>qMMYI*hS*o&e<f-zers<Nyz|<*a08K@(5VA)PK{#TNuPjqwjYY6f4yrWL##wr2ZenQw{My#xEtN`)v>~ha<9~Cyl*kLHo235N$@fx~D&Zz2(h(oMsYE6~k7D(x&pKOuqF+)*d@X(P}Tr<sqjF&~t!_W^!a;3)89p5GHwzBy6F5eq<~djzJF;LrI_zDY^KUUo|XA^DAqG&_WZ^+i^o6pXom}mIArk($<SL{x+&6)m<k2srUsvT#H3wX|}CD;cEwO7lsde<?7R?oKY~(pI4TU7Zn+H@iRW3NWmAX%H4i#;4e@Ufmz@RG$0m`+uC+8r%hM4flz9QZJ5C5NWn)5b;p+L<n1(4V#6RRhA@#q0|sZRn!~5m<F8cGaXF6aDR~D;fsL%_59&rxYvT~<#%(`q6~r@Wm2^gIk&q$?4)>clKdvVzEJX3mH4lcNbwU*lSJUy;<MaeH<GL>Lv_7az5rhbX>nNG!KRb%iGl*Mz6PxbqC1)f1H|)2y09UM+)h`-%yQZ>t<-9zA7(>P(dc}CjRovk|t;r{wYvBNC1_s(tnwrehzzPlPE<vKFVM&F#AvYrlg-Ix|e=PNoJh@m;SRLwHBWE-ZsIx5hLaNK|C?Owpgb?;;zeN!?oGFu(-t4`K<52?`K@_pBj&eN#A~QMB8veoE6S8h|HqZ1}En8-RtkT$4R&3()>=|Qc7T8tSjgjBLkDdY#JfV$wV@kN?nsOks+~)({>iPiSfF+qF`{){0jN7%bg7Vw?xd5(V;vI!$$3!Ez+3DZEdBY&x{Nvgy1c(=%auuCG@J0dWw-#CH^XhkQdWhH+szZ~P|E1|E#eWA%_NAtKO+NSV!q_XQE2?eDbB7nE)-<j8MaaF{5b&0;p5I-SA;FDqDgEZ$e#i<}UtMi00n5ihf9h2)UM6#DS7t>HWXloe5+`0N(Yaw_L6vPwvv5}do^pxjZodMV6*KsviN8l{XLu8F6+5-OlhJT4TND;qi*1oQQ1_4HgxnM=pZJ<D{;^~E7IvvOLFY*Q1uLOBc|cR0?g2y*WC4a0=e3*Zs9@?Gs`z53!s<ns!zZAEfxp_eBsNa5kS`zCm}c-}L(a{-CF_!|mP{(wl_eAIa=?;lxWra6*_V*f&<J^FwFFUjt-wI<o>^K&e&(b)NUb@zPz$4!^FHD345!|FM`^DEptH?VF^Nq~0>!=Bhe>KkruvE<SQ*gJ+bO*l&{(2t0uE(8+<$BXgsh!%$bPb=tCc{Tl=zvFt`@TqiINNRM*aL{Zgw4+4A6qE6B(S()FU@)p9RZ%uM~l+UZAPmJPBk`aRuRaDFD9MgxofyebdO3|8Z@&u4Qr0O!E|2O(^?i$$%3v3VnTMn;CMvT@dG)_J^wgeBw66+c&@*c}HXozKUxGzyv^x`)CMjEXJm>5N`T%uxz6*VPf}r93aA|g<^aNxBR5`?m2S>7Psi$-fRL$D&MJ>_`3rM$z;TerNM#eJpbK|;K1{-?~j4dHEHqE4D$cp9SP=W3zZY;;d*$Z?;P;QD3O{cBWPyrTX%>rfF4K{)P`^&1>&t|&dX_BEhMXRM6pq8m9gor0e-jP@ebo=%iA}#Hk~l>;QdnkRG2_sFSLOilxHKk<!mJD>)xA{0hY@-tDv4VeF62$S>EcPUE)nAAp<Z%+Tf=7Ih6M;{HN8|>i{(9AakX%WrmO`5}_iN&=!ptWl8rLf54Z!>T8sy#$y@xLc}Kj=SB_~x(~}`)<rr{2~2E(Vf{G7u`Khmu3)G2G|cWL!dFJ!#*ov+a#fiv%0E*()4p=--EmnOuM~gASu=}{g3}bqVWdJ-X`u@Iwdpb;mA1Jpo=)W>e>c*RB)Du}B!X0D9>slNJFwF~c0jj0GosYpJXdHsH{VkDk<`=>d_0Xer|c<d<v9x!P6@^L<Ry^=h3V3RwUeaH^uSjqKE)&d9OCF3xvh-x6Bm~cO#C?k)_k$Bz41q#Qe);0X#~H2qOYKMx8e*kNQI7y0yO|j!t-2WQfUW07veYzlFdYVM2K!tT2J2X54l5HlII=SCt5suwHU+6zF-(tf11;JVzve@Hux^GaQr+}KoI43ovM3gb1nNJ;pFhJ(tz+!H^M7`YJmmf7gY6+Cu58sBIbLi12$DUpE9u61rxqk@#k4)&4TN;PH=hSF4$6sU5zj<;-+fh&*_v(YSSHZT@um4H78Pen2G+7`9!h@gtD!pX+K?)0}-n{g)WU;DFRXs#PA?9hy`=kKu+t=Q*PU}OgI;!WK;`Hh;o7!;$ug;w#KMt`wN>HMj;v~wzFivVg2-2P)%V+`IIkrll`Jc0C)){YKhW}tz<i#4xcz;v5eXRilH0{YFd2z-Sct06r5oczSYa~xm(6v#04V7F`FNL)ZW+iP+h3%n7F*qmAqtA8ldZ_;|NtaYYs_kIsTl#xoc61$6)G#K)IHj%;~A5bud^=U3V&QyGE%9_J~y;?>APdTj^CLE*k+vhiGGh-3OzYnKW>uXG}o+EagCM%{e5)%{fqKeYmd|nU*KWbPqeXUy&KFMU#;KBV^0}9p*pzuy?{Ch0pW}9TqHM^zywPr}5>Lj?^}(Sxk`NpC0-!17Hr8HqvT7e)YH@CWCg^cuNalXIgMUPqa3bZdIVk0Ni0u;;v5JrTXUuFJuS^tVriM*En%o7;!GEcy-L@x5{fDLa?P0CZ#J=Mf_kR_@t|$WX8^#w(8>AwMN9WWAE0^7D>;oX~YZ(qQY|@h$lF~%SY{F(nLgB%9hfnQ1Ew$d?5y7Y^#IbrELgg$AVmEk%@P}??-=a8Ulj)qJ99t>f3qKQN-ZtZv64bYQ%}COY$nqV(w=54OTn1?0ZQUD5k49V%v38bEHT4bKIDk|1Af{$>$_b+D~3P7Jd3sjkR&S7jKAdBQYZ$Cu@?2gcz61*ZQcG$ZvIP-cvy}MoL2C^pHGN&X0ImvpLP-d7q^?QoCBC(TWQ+SnM_^?XHCSx%lth%_HNMn5BsqN)p7Vdg_0YucYJxqpw?Tkv<H0%({{VtEjG%SVr<heyb7*;Lu~AHB99JJANIuPTr#kW(l<^6XieQyFr!DXo}D5+>l6`?`Yw6LmmIVwoMQ^P9sa55>&^;5*=|E7T<^TbPP^+CvOgv)2BGV<Tj@HT&<5LRaXI7SfBwC4#GU*9h_2^afBOL3rdZmH{JXy4Nz9wO4sb&s|6G}d)dF`{~B#(Q`y;!2sQiW98jMBAofd`JY^j>){kswBmD$WzFv|iwxTdA8dTB&!r~27trsw2eDAUH=a%@zQ*XH6GZ-e!i(2b2M=#|6$#ZE5@D^%h7l(jkm<RS5RxdJA&qbR@yTXg$rK2?w?7*xf^4{z_=BHg?BG#h<@Aso#@=4KsqeM~(oI)E*BiVb;=lGL0N`)-(;Xfxw7rCV3Dt?;2su@XB4UP3qVlj`$)NWsoStS}Q?eYn(&t#6gT191H&p`bug8<>;(&L2hdXWbp;!E6<?@*Rn477@bZ-^~zM>0<~)mLoD2w|$URHBJZ7DEt&eI5_0EDk6y8JOP=$l#&c2EX*)z)-S*w<~UeMGboD!l!RYmR;Oh3{n-p+r~}8V2NOB^{QP){~ePLZlu69CzKW0YXicz8pH%$IMqMY7GdTL+R<j&ZY0Z+kiB3dLs_q%wJ72VeF&(lg2sU?Nn0}jg;p7TzEpQGuyqkOdAYh-8lD|GpaGG(&cgb^`w&2%dH%Lec0=m4p#oRsyl;$|byBK*GzeAy1XWylj+hLff(m0r=_gm?6ejBh7;Wn#TC$ahKsc{r`LE1GgGK8#6d}KQ@I1Amb0B8S&P8yRd$o9AV=XD*mAssz(%UcYSiWX<03<YK5g@Uow-Ug9pGa`x(WEP_)Pl-ZO4Dln-b5LsTVbTCO4^4!6&rR<GMC_p-Y1Z8m2GJZ3Fa!qraDuNJPNwBOHgK5jj{%q#$kuQ<`o}d?lYyP4qkM2*orq$9o5Um(Y?tl%j<A$UX4oO`42+~thBQn2pa|&93b{Xbt(_(SvgLthZ!a`s%%)xwTjxbE1LYhnv<WrzV3k_I|$~^V61DH+P=uh;b|whd75!P)>p=Ka#Vr)WDhWEC<=%nw#aE{1DvOtC^=B@%%*RNg}*g3vu8*S<l&t4#)@;X9~CShs^D?~>9@EF+2t9&ds&Q;!{v88@{J>mWWI1Dc#2>q?T9OpIlj#Zz1tzl(wRoi2}|37i`aWCmZq~rCnGKRUH$n4=mGjETP*vkwbf?F7vsD$q8EDDQj!SlK&V<GFzG<|ldY@<R0)&dxt+&BrTA6@KYIq+^{Ep`KkM3S0&1@9t7E6s%Kio?lG@3Bg7>+czf{KqZ}R>UVPbTKdq||bX{;Ow)_w%~rGioH)}NF}nOK0(|L7|N2T7@mO)zFQYjhe@fg|cWrL9);T$=zv?y+e%fLb^J))r;uKt$nzngXNpVcl*4O14$FsR8E}W~EODpTtk32nOEyN5POX!~ln^UWP}%j1V=IFvm0oXr$GqBmMfH=zcv`ouIBVBBVZ8W1_+ly=Dly2|{xRx3z`efr;-Q)(m;_;PdX4YbDzm&-;`>9SX+j!V{MgHc-^69we~HKUo+cGi3C<3KUK7A@RZg7nZvbA0vV4U~m)A6NDS_|4m(f(4=4#ae;b5k2I3J4Sj-k?+Ci%Pp8MdhN`3H%Kw$1aKm#^%3IGBM&{I`*Qa1*do9@pMY;T=oUdQyL1ow4y4F;TA$)_g3{)z=t!!#kXf*CDu*vo=4qQ1_!=t!CyC{QWEeo{W<baH!Kq(W9t^QzVVPd}3UXXA7>;BK>c1zjWi$sBiP>jZ3)5Sf(ki_tqtC!i#fKv4;*n$udD4<wzjBouqMB9to*6DL<$8!=+P&}v&gv<zpsM@UM3_l=JGdR^SnBj!<kJmv&c<40C*dQXOzo1ElQ&}L%VArUof_U*WQ$)T6B^t4_4KiMknzWV%#PW#hZ>#ohqs&XW__Mpz=ni-kO~;_Hsi9<;d&cA=9IuqC;qP%A5_<Q8aQ~LdsgMIi@HQ>R0_2Uy<n5!G?!&JlbF!p|VC^taTXGuws*rhJ4El!A0>tRSVu41n^n|p4LhV^OQKPJE>|%#Bm+iG57=56O)VLx9g@b)10P|IA6m%j)1%dHrcRs+_j&84m71_e`B2Sq`M)~c6-7R-^V%43dka+d+@*)!&0PP#c0J7e|S2gEpekjNwy}BlK-#9Yr*roy8+DRQbz{o%(3yRb46_|5C^r%h)a%6wBV>bk*2>xJBm2(09|I5aoL$A=b)Ld-9&78(JhpQ9ieB@&@piDJUsAdOfkfakkX+NXH)J7E}V9s*x;CAhl*iJpELf&ji>@e@Y#tM_)n2-XsXg?psvO7qIV`hHfX)n2}-ewqLWDEVGbC#wRz%zJP6>4Zso;`Le!x^siMIyqBTY2`a<BsE>iC^$2H84&@`nSy(b|{PZ>Khft9;!y4=!?)K%DC#$XeVcMO4eIG#@2Bjk}Iags;TgJDwmg8CeE(&*h91NaSHPqS)VO82zNn+htC(@FEhOTHGxhlkC%9lGo`3lbwSQK>igI4?~ABUT$*ekCD@u8KfQNxPLRo_w)(Cbm3ZV#%bZUMO)dqF+#cZ~OKXdrnUPK8h-52~J`xGhO)nk}&FPw96Y~#B=XGLy`DFk=Lre+^E_l+EX{__^#AAttf2yokP+&OzAR)8gl_>Am1Y3T)z&a!#U?>nj_^NCz2*sJ@hU}x7{&;stF@an!IxB9eLLUI9Lejl;l()y8C0^u-157srr&J#?<V`emjLF*8B4ovba|m3om(gOIKKX=xrY*g+*32-IwGL21>Jd<b$S$>B27K=`)3YF=&NybfcwVJl>9Nmi5$1h!p#}J7ti34Zz1J@&)-@UTijJE|$&vwf&(N!z>{S;gh8U?bI=EOH)kahH2=GchHJNszkmNv)e+*I-)X?QpD(8(Ad*jIPNFJ5oX&%zI5Qi~6M`k!OTXWEj3hYACk?fP}!rFA04(Y&~dJ(oZR3kb^9JY=k56+|iScI=;GdN~Ld27H9LJ@%|lG*y=a_J_*D|KTnehn@Ucd~4E(sx-fO99sLUg2SpiTK}qGg0K>oDsA*Y6y*h{;BtQS3@)F`2{ZA@2xb##Rafe_M7(t4o*?~J498Z=3~|4BJ|rEXO~6#Tzi;1R&ljQJ9JrpSx4p};7*D+!pxO#jc5O5bb94cJ0u1<JZO~d)`iLZfNpY^lBZd$J_2LO44KL_7|=qO4e+|3|2@jRQQRX@E`-P+naxs71pg?4d*7YJTc+7WsZbt#C0r=VU1K}MwXMS=cxkVigV^GO#_7^jp4TMpIH*v^9kU*kQp{((@P@_A4z5<(P@weU95v@*Gq2`94}02Kkk#yW;CR;$>sxiSVhBRDWM?Z~+{7bMHq=4lY`7ipSd~?A$hYonLp9qykah4mi?ZlmMO4zq^IaoP(nAqAoug-vzgGatq32F?@Ie_F5@yTXHF1iuf=_luGivgKuhnrWYUySf3V71Ki7dJnR%=}Q3exatDtBX6(d|&==#MXjGA;Fa_o{fr;@o>C^u|bmfL|+vL?Gk&du1-a8L@2QYl>CnC+d6m$2nIhs9e!EPC5gGx3fqo!&F*KG3Reg{V&-kA+bfqr)UZ2SU%L@QIVMnWS1vI?6(w!DSg%ddQH_MayQ?Vk_MukaZ6=R#+(h|h6Abc$d(M;S8wn}&}4#Aj18(krMcCJ<;`K#pG5{M*f6s+)-2@V1+Ol3w%9&wh`6BJL0t{QC>8vO`ReznqP6{NFgMf<xz%5X#OFH19AK_6COGuCDn!A2AM+5-ij&--gDV4?yE`AD?~&HpVy4Ww@N}VQZD-ILt7!LpVB%%7sIUmaojy6-txyw<$ffT=0yeWB*T9~s9FfLMo(zM7hfdwgle!ENZAOik#%JE$N6KqWWrA1f#_fUE+?T|Zg0qyTNyV^aXQA9skC(9JzB8bKtG1Mat){>DsInocIjzh!>|Hx3?WWO{R-dj%VSS;G5FFY|>|m|z^bmhR6od>}kFM{2o+3J2TKIl^+@T(cmh)SdN(*53KN*r<NP;K(z`zA<98jU)aB<MYO^Ua=B;OU)pbwLJ8vrSYR+ln1_Z+qP(U2+C-#)NdYk)mw?6pe<4L1rAayUAN><Ty7Tn;<1Cy1|u<K8OJK~y-jI0op@pE?>jbi2;u4w%}|wG#h<Y+>a5;(vu>BO@;g%At>ISdX*3129GfxsD#^N)hxTf_&qd3l%>qq?qaCL={=?H1wq_Crw>W=0)Y99-1rHZ1AG3=2)&}{PD^Z`S~e)2;QC86Jh$2C)^S+j$q3m5c*neo6*AE+!X<`nN#MAtgVl3`p+B#IWEz6@Di7Q>FzY5r+r=JvEl+oQwhc@>@f|}w|}#w34ls4f~BNp%Bep7JO&R~Itd1300E`V<gNrG5k=WN=xx-9EaZw|iB`EmEsT?VJ80q${jvvdAVd@_zThrS*@(O8JKMgS`bqM8XqKq#Qjank;Ju`myEfV1O~IDr!!p_2SQC2T2UORnG`DI{5XP&3)$TagjN|ojX{jQ*$$hjzs41>Ug7VlgOmGWpJUkw@g>!3gYE!Wqq!nkoN~7-jlX0z_h&X)2;uNQk^Bpc5aX`SM@=vKkPppGbu5osz{<d)ignw}4%*@in*WVVq)Z?0v5d~`^1c#58Z4~W0$G)d^vylDlY~?RsNDyPwQfPVM<6-WjoBpQ1r~5%bKFi(8Rcs>~S|0aTt{7Hj(W6_NJk|SVe-;#iauY;ATohfm!04#48-NSKtwIp&d^Tuy)$aHQk~*)XhJFC|SPphZqwhX|T39#?JMTlDj>7&0_ebo5$AW+YnnQavfW9|FY-|L+3M+{cbYP|Vo@ptS4mwEE+DQPPYc3d}tuUZ5GGhZvjVs7(dA!X~XMVh5z=x8nd8c5L8n7<u8D4%lW|P)gG0ijxtp@VC&$z4k<zEUvsESvj(Qhka;=?HYBl9VAv9&S$-zDtJ>u=Gz%bs2X9jnF1mISihWc-~ROgr+d9UdXOZ2fi@D8Vs9qeIz_HmzVLUC2i4;e<3hSt~`@=A%N`KM9~Qk&-io$bA&*Y#<I%1G!>_Z!&)>M}pl_)ZzA)xJIv$hjTSGK2{v>R`<BX=l-J@7Xos@X*Zm$^GL{)^}$EdXp?HRh~7ZyuR!TZp&7Uf)DZXgDfNc=0>*M9e6fl30WUa<!hk+b51pBZRahLo%aw2RSMp&lfF%kQJU=@db^Ae)=>--G)lQ3*CD4Z@`KTwrs2$@gIQ2SCR@JB9rdI$v$QAQNGUrY^K<Qyr-Nf_*E?>F?0Q$H@d^uFoR&>FO(*M=U@uV4sy)FjHG0*n<$)JgV`&#`}UTTFPYZ^|`@E=HD)tj)4C3Br2n09u+#e2^*DUf5&dAxDb=8+_T(T|TVH>4@nRouR-4f&C!bJ?5|sI>HBCt#$Oqe4`XnLOB#op8jk50J(W59_;~6TIz`@DI|7!4WOosQN?G`@4H}wlWI&qe+Dt>|M;>U98)@-?ma~u<Y2EPk$wK(l7PiByS>7>1XGy;j!nNrE>)@`oIYpnu3K>*Q?1jm!0vPJ;?pF?D<oZNEt39^ah+orHBt71&!1e4l73edE$1k=iM_<E`cu$sk1W@o~)KwMhja)tv&nsd)o13>Ql#(;Ga!kbSdy=c-~h8IfSQpFs!^~$*V9Y=6C8mZQO2^!B@31Obq;fcsjp$wti(d0)aIg5^!35J__<x2GBj&_BlkrK{n{jKO-F4rRHDE*mA72m)Yl4b*g*IkeQXTUu7IZa4cC73L$**ACi5zpXn{WD(~$RORD6+mI0&*8+)af#E^DSruyA{GHr$5jVp&7(bmr-w|mcWG`2pOixImRlN{C->nAP0&hp&NYUPt)9%SgW6|IBCzUcA(Osq$y*vLtTs1wQ2xa#SC%H>^kJg>z-<+Q{DjmxKU4vT(@zitZ4&?WDyW;d(*_y>M*^Qv!gI(VM75fV7svK@J?T*N6uI8vZgg9L@H?o~S#>);Sd))2FSuGah-#{K48tuFPoZ<-hpX{ix&qr(!RwRocJBR<72kuxQ`NV$Rp!>1%ld;7j*L)j;f3np-3riq4Vwg(8oX?=JcoC`g07*H1x*XIw3I0&Q+!45M@h5-n;eb$^^l!NE6NF_keB|&*@95DW|s80KVS0~iF+XEvCQN2=}Lc5a0?ieOw))YIv_QM%BRs0`LJO>&cY|4;JBGoEJCs6cd6Xfm(>ghhR$sLeMu5S*IQw~mZlCY+eBRJzo9ju(&;yzTZxmcb2B0VEjXae_$J9f<q8u77!QBlWVb9Jm(XFT;|X2CC`<w<Hp1<tD$y*KgGkPJbdGids0JZub$N$i!CFxFKwOxMSLJnCQzx;;6nyBOkC6^}MppB9)6z58dKm|`#J=#BUzE+ajjWG>@3HbBzd7BxmcI-tIOl-j=<CZeUq&V|@)*SUS{!grwlp4k}8diyay<#uOE*KcI(j1pi)2!VkPHC(#{xOOwnc7nm+Gk0))XQTA^YQjoZ<|{%rnVH7RYN6^X*FI1<=X?H|_dJyZM{(Z8N#P`5B3(O|I6x%0X+}V=-Xl7d$wJsv3jshMPF`fViA)0IA2Cu^09~uF*gsgrh*3F#pe4mXZ`D8?{q%A(1wMdplYBze?K0cWUA9D+h^w;URn#(cW$STSGFeg@`Hc*OJ&_er!x{GC%b!MOBulAyN(D6;F5Qfv#9)y+iue+eUHE2<;(pyMPplIEVoXU~ic+b|nQE)+*X|Er@k;t-N}Rm}Q@|z#xk!+7eEcqSg>}*<N)6NVLEDBq{0yiSRfOQG*diTR=CM`Cg0wYDD&>(-==!wwH40Lp)(RRqTEP$)eYG|6uFq#RvO86wxTosyK)ji1^%iT^Dz{$~J(D^AGFn+OK$|A3?I?7~kaQo^z2gs+t!9PL>={TkpQ9|L>q2ELs;B*Af|e1Tc_llBZrtDb!MIBTy{9MX-Ik|tG=aOZZd0&Xc+SK6<nCJCIo-UV(YwKvB$QMzV#_m_Q)}G1gEH{-9i&L$>%YLF|D${lH60De;*(vPq`c1fv8Hh5S%w+{tFtaB3IdDKcCpAEP>Eu7ltP4hJQ18+Ek4>fp9{dwAS=j4q@Q&1#~ce786?=r3d1EK;e2ZE9aM0$Y9#SBcU1(nL(X#<C==f8_jDStv0{t^I5j5Eslzd_TZI@S(V!<;iPDIm8?hj;c|IAB*kEv!&UN_K#e*`?1;rK%!C+D|TM&g^-G+30?zZ9Nl5-e!5a{C8W~sp0-1TLnXvFYwPUZGIUCg{Caybp*t>~=PYPkdFVnNgBZV)Rq6azV7cnh*at}#S3iZo(enh8Q;6Qs~I%=#Tl$z|RH&$RTRT1K2&GNs+&=6j^JRSy_EbCh0fHw;pUJX0IGm~0iD?zH%!(>)`9LZ_R&pmeOs$BndTuPv%O!HCS!b%Y*kE`5jV@c)x#8FD+GV7kjQy%gH%0CURXg`O76OBwB$*AdK6KRnK>1a^^slW1|=UF&KRK3XPD#tN=@hg?P@3MoUdx=UNu>xZ`rc|%puXA(m;dV^)ASCR=hZ6OYWpg-t)rC>ufql3S-=_oqH`KH-8PV-NvSdmriqa6}d0Z-raPY2%D@O^saa8&u}9&B%*c4l-|uh}>&V@CV*;GPqy8$oZ3@Lmg$5I(J1>>6&6xMNe23zEix(BFwp@0wKvwfk*#LCrr<>(il}y%#3YLWUZ6;eZdMW-0M&E|3~q6V4|fHSHdp_D$L$@A@ROz)cjdy1z*N^i<0kToJEg1slu(49EI10Lr(BLF|vQ<Vs5~WkTyl>#*8`6>9R<hFJe5l;N>SSoDmEF|4}DWBDp;_(A2>&x}`OXdNlEhBW#u0fQHGnXeVR04fc#CscBP<YGCob2r}@D;y&HMW))zum6=$639_*Wl)I)2r6U=Y|ZS5xk<q*Kdh^WyOML)0$Izv>HrU!m(+ygqWp)_(&?gMFqWZ%0(c5bi0`6r4#Cq5m++>gHcp(04;v0hY=Mvha_;ps-G^C-RvaqJ%S@9)_5zQbJ9z9TA$H_e<)kz=geM7iCQWxML$$ig5wwWoI?k9F6fsx5v56fzZUO=4q~jx*Tt<COF6?!=B>d1?HzP!gIZ|-m8WscoEC}TN3RK^;VKExK)o3%a5e*JW*=sF+i(+LOfx!t}g&Xp&mt%L9>i7pBJ5gHW9ppJ|8Z1)Ph<tl3()b?`8<}1Y_^hmSXdqJIkbRnen+ie;{T~_(YG?7LA>EWE*BF?nv<}Tjk*2_T-7l!h5UTP#v4GLG78brNM(u+CcV|vqNGXSogy@kM5<`JvgW;dTYHF}bSY{EM>Q59Bk&<Gv`{ri_y%#+O+_-0CB`hGgVL7)Fnpj~PB9T2w8^*Vnmu)nkljTh?G^E0#v4(NgZ12t+Eb_92pvi9m_Tj@{>q79E-mG<U^>_slF7vcJ6;hZ)IZxgFAolURe8iW+TEH?{e&WkQ*{%JBpiKn8%Ih5GTb>ZKPQlgIP<9x?)(*p$l5V}Fu+TOU#L&#0JnIdu5^!~WM?&{Q>lm7BZ4%<DX*}ZY#nnRzz7=a%*e9w<PrA|7q|jjXTf%&s_)5-mvO+?p%XDp!7E&xSfhYa<`4t_8VIea-8CJ+8rLE;+r>hDQS4cy)@+#xybLDJEa!<=+P9t%f2VzlR0Y$+1Cs(K^1F6M!QSMv^wmq9NS&2te5qI`gVk9K(08=+cip@#pO=n?E7&Zq%mn_H7W6gm2VI7jo2{?{6K=YL%{IYPpzn|p4_*E6B(~Qs!8J?^_|8oZ4#OB|aOK$|sijhb6ESox(zEER-!*)%EMq;!@3IoB^qOGQ8pYm7Z)Ee^fPOjcq4rb6Bt7mSnZS#1r);?&+q9wo=wNeG0>IO~OyIQ34%ua!Mt>eGm8L^wxcbH5kE)yMO(&pFwV{RCMVUoJlQI5v{&Rw#|gmn8Y8w(ke{qXz`C0x*4KF$B14K{Hx;jy_iCfNav{$34swoGgVNa(hgXXoZq#EmQuL>lJ&mKyUL8)OK8^1QTXVOt2XEc=Nn(A#Yy?XUz?t$6$aKv<b`!@9Vwm}4VW_Fpn~nz8|&$(K}OJTlwvmy-<ov_ov9r1lSvn4j2myV}w+w^-UiZ6t%<U83Z&?v=A3f`XASBpDmbxO7iZF1nPfe!6_#o}J<H*&WId<((KL1U?HYwaSjfC+h8GtDiM-lEotwlYpi&0O|2gqa}*PAvp&=3GOs1WUI;2;<J8W4Qu*DQ-fO_8k>h0Q^$5f5(};b0s7H6q`hXj<Yq{|cs@j>!bYUMaTdk?Gb8@t?}qk#VIhV<4AqQm2dVSZ^c050=!n7-5vZ@C)p8OUf}C=jS;;8<64xtP?J{)^BVVND=zwUudLy<75!|vvwjO-8$;v(ut_KP;SN_~~6+&7PpUv0AHkO+D#t5SS#0dJ^fb;}6J97$#I$Jp6J91{fRpIB(H6ryb5O|PT)HFD#fc1#d0?G?7107jad&8}{3nz4zVT>{@Eomi5#~lTixh}9j2Z=6T{dsTpvK>aDoHZ$bHZA3LmXe2YHpp(TzkK0ZD<6LRfGU?DiE?tiF|xf|N3f}2Q21mRY3R9Y-K48tlM7j-$!DQWLo$fl>~CqT8i0ULffMoKcJ^ShO|Bz#UJ&E#Da#XCyAor^otR<2&~44WP>TJO?mFmi*F<yZ&Sa|ONua2OUh@&&qXY(i>rAnfC*e3o#w-z{D!|RbRQBx)D#FVbr4Gr;&#T)MC*Iq^TL@5jmvmMfFD>-=+BK;YJZC}xkOV{F**P?*f=XdC0d?>Is4Gx+$t>8a!2d)RYYLgVtaUc^Ge6PET-)mMHS$D~EmE=YO?th7P1g)&(`*+9;%1FC?*Et^JQ-)BZ9pJgj}EJnUR0f3g)`AoUX?3uO2sM>t$dDkz{8Tq+Mvw<s5mKM2kzdsWNrcu2!`whXlF0tpn)KBp7LzCR#z)2Ysx2iR3s2P<1!xP@@mpV5&(H&03F%lvZHv4ahhZoOjGOnh6+Di(GdpVaO)*_Kn9PON;G!3)-4ePgM_6}*w*5Fp_`d?PyM>Xp31Y6Q_{dKwzS&GP;M4;y;-iFD?iyONo*%K%U&I{o4(;u9hPTIq~NCKFQ@+ZI~Y5pES$=+5|i6ToFZ6%AD_cXUw^&s6}Y35SOA;eQ~y5kf(ncI^@NBXLvBLPm`<Nn6)c@+VOM9QR%Eg(KGU!=65hp4f(cgyi0)(1W7qoxTy!n~fd2J~GSRF|$nI&rZB80323=4rFIg3afd<LN$nZ%d8Wo&VR*q*DI}Wtlv-uUg$N*bTo|>pxg=^9>=5UvrpdxXK9fo@aEsxMDtv;LYL~cr<Che`n|5v8i7JGfJCIHLLamGKna3>sYz=^Cm@a^;xg&OVJH){-G4Ua^t_AUJ2H$|ZUrYvH3PjS)UXR)^khyU@3-;}wt<JLjcZ6G2cX9Q+E18xU*&&08`5Uov_oHe64*LYVPUno3OoRWucbATYy9=)@Uf4Hh{cpX;qBp3hotaI(h^uM~wBr}w#VPfOgB+!ST6pv7U)-K5ynx&+X!T2o-LYU`M^NU!|Yo$goOv55E9l7%YWoA9rjSe2rfaQ`_zODuzYZ=tf${m5vEiPxZs*utDE6Kz>5$e8oNk=2rb4jxcOMI3Z1-)zvMQvHD5=WsD(yNaxHzojKx49^*k7Djva3T{LL!bM3VUN<Zli@p*x-tN;InvqH;r7shvbSy?_rJ|%G>zpl3f*5oCR!e{%!-W%6EuId$5n!leA#lEyzN*OQZ`s|KEtGX_W@Av=|%jHQ^7&MavCyoVd)a5!0p^Tm71CV?q9%2EO3(%UP!U8vU=}_QWcX@n0+hbmhsJ``o$Ukkb>$ZWQljhI2GzTY0<CUT@T`fiEey&`GHE$uGlV^pWNn}e=Do0I%uT7!-T}s`sy?+RS4ERoXJ1omb=*OViTsfgJ$noT5rfP|Jxsn4c;?w^u%#E4Y20;Nhvlhrr{_vCLvVP{`3;KOhw;=jX(LoC+Yqu?fgh?P5W^hyWxd~pY??Cc>pHbU#2V*9_7GHu>#;PEhPfyBx}KbD$T@6HNYH*e}AA&PB5R^3-&&Zp2a9gazgK{+^jULHEli@^S#tz4CAT5nxl?%g284)lffGpwh&)#U9K56M2iZ3B^;Dy*}Pis*#XQ9Yb%w}e00Ur50dK^x6G?Rx&mD{B+cCa^5<fnkFhF*t9jC#87x?=ht@|!)KBc#j*4yx(^j-2!y&oS#_xO7DN|ycrzpv3I$GLY9+cPO%A!J-9z;FV&PtoqM`W9g9fJY`pj7$VLTva_7B0b+)ol7y2&|c0#+~#KJX@>#O{4OZDrU>jlEX}-CS&M)_qVl!z75}xvQ+^Qso(0$g9+M6wV-e{shIDq=@`OzF%55(>cwRBNO??_EmBc=-4ku73+yTuvK^l-vFO9G4}3xBofTNV?9zKv`*839Hr&BnBwtrleQrq16E%VfD7167EGg{ekv$b<E$nf3)OZ9&5ug=WVtK^_$_bai6WvRMJL)P`k;>C)<uAJJ01X>;0bZkl3ct$GJ!7I>SVUn$FApMxr=8($2>i7;scJPfDHP9pz>G8)AlRrTHi8o(`X>trnvB6O`<0)=!pp~_9o6ZWlA*i^3HUISDg@`{9;3|*<)9M~mri!NyFkTMadzybYjrBi0qotOMad%KRP1I5x&e_YBC;i(+2TV2BBwWy$_$n{MB7VVW<#t-PvWx;4MoPknVpjG+{vUaU?G=&1GCn;Z64U~1?ouY3H#H$9XQZi_wdnx@@vpy5<?hpR;dN@35=Z0bz-Rp-3igP(>gcBw_th@8)C6bv&;&8k_QTzmP2b$q*8^3%Yb^7lCg4O?=RnO8d?FCm~}*pmx7pJ6x;gLP(@ywUfDl4=+M_DDe-smRxM)HT@~=}pSV3b+qLBv9QgcbFqg3p^TE<&8i255sME1odYj-2Gfy!nAF9CIy__i&Yncv!4t>(?z;m_2U=Qo-^x6KnLygb}z4d1|S0VMMLrK^PSOp_Z3l4sfsN}gQ7npoa1cqcZZ;Ce)s656A7is^!Hy3ffpL)*ia><s)11ftdG*|z~cwrat{EQObh;V@1!$U|orN~bNnV+Ek4r*oyiMQe6yq&Xbb=>+(A4IK$>beT!>)z5L8?C4q)8DD`a2U!n$f^!K?&+Ch%S|BL?P!I#oLSHMC5YkVotH4xhS*pX7Y1g81V5A&%)XlTzfOD*f@bh#f^3$S2nVD6lUDgp3FbHgo7CXbF(>_cmu_gCR>@tnO0SRFH@darH{-*}{u$ZHS0ZX6JUV;)gb$pm1M1jxC`{mxIBhV@A%+=dn1THuFB$(Z^&b+6D7oJua^cgv4F&Yg(7NY7%x1J#JpTXY^fg$W-{OH5)vKuN-rO=%ddoya^1&bhGR)uzGcQyEl>%r24ALK8`~Oq=IxB6)#?`ickIPrRucuAfaz^idldVlit<LmWN@<0tL{uA&^_#6zN}IYYaf~xVfsHNKI{VrF+)UdMCqF8yY^Sz1+n(M}(KwsE?6eg+tj<tkFWs{3Dq(jTr2QT#lPh+--Pn&dh4aG1B(x!2Y$|z}7wFqFE5VPlRo_*ms0djyh!W7Ho`vQ{dz8_hri%}gCf=yzLQnH|{%$u&>a&lwD!XU1f8<F^DIrfpg~e36ntzV5_B9YWvOz07szJwCs1&=*tza{YnA^P<RaNfFMm(;1liW>ox$}7>7qdulsc=fUM!jS^dddp*;e+Aj_gK_KB&xI_EzqVDq?Mn(sY?EOaubBnL^^q{2J;wB=W@-JeeUIwN~S)Y>26G%nrl1zOe>wWyGbh+!rA>Q@6WFY0wP9yFrdUHgyZ8;u!JZ>+9)AyY`o)#Olr*}e+^`3jocKfqORSB!8{#NZFDaQ?~GquzbUzyxEb{K{X`U1RnS2jXGzSi#LS`=F8jrZSuAU;)#xo_Epe!ns={O0n_pw;|4YyK^U1YpsKy_TYqnoj|6N$UsDF-ajpm;;fkAhFocqxQ|2%~_x=KYt6@H<Wt<hM`$h{<rPf(=NbuW$!Nhf$YO|`5Y`|0Aci_FDH8-W+rLUL)Tl&hruB1a^W&$)sgPKmQ@>$bU>r1D?}2RN8INbo3*Mwc69X04k0&8`+B(2aPoc7l@F!?LTrx=1Gxlc@O<(zg*tSgC~d<Hs7^sfFKNx%s=fz8T349DK#q3qi_=47dvvRMl%MdgRaNGi&7bRn_Es@UnfvFSk9DOI42#2x(Rc>x550n6KM$92Y54$;k;v6WX=0v}4MRto#ZfRWBr}g+iVVDeVM8G4o}<6klc#HvwjlTY!nGC|I?es*S3RsNm|7LM_EbwjiisgLRcyI4JJ(6z5VZolY!VwG@;DHJ|b8Qx&|jxy_%jUvNU~^anzKv$s>SsbtvgjonVm{oPs?2jy-}c8^jr>{PNteSbdG=R#?9pa5yj0x-zLp_L0`01`wl*$6wAj00^ZTXC-~`xBBQHOub1=i1833enxIY-_#UeWWWwErX0fUG|}pDB==-l9L%SGVro(Xa3w2a*b96rB`!S{@UE%p1jM@?Xs%TWN<Tn{OC3WtA)6EKL9G`+Sdv(JXW?5#*7tP{S?L)YRy(a>jAdf3FHF;BRXhpOGLy7kt%?9Z;=cbumOb#5&mL5!Qkq>;Gu@=GBFG$w2D2%;1m%u(S08ihg34W5Q9aPM5nIklGsDyI#J*8(E%$4bp#4x11L}*>~}CAf%JgE0vI1=2em*0*zsY4j15Y_AVvxo&;X$V)5iz&_^>cEm@@(nY@leE;DZ}X*JTcc8w#dFBQbR{U7whbN-(t>Mhw&1Xw>24(oRk=?c>Qv8zGnK<l-W0O$7!Uv%&?2WyG>#1=F(9R#rqPEEzi{<I{=_5*20=E-~j9mg2IkLx=?OhMYC_yKL`TyLR*GL>o?LzyD#ne?3raNQ8)ZkYETUh>RZcgK|wMyDwK(`~OlQ(WEl9IqZ{(n=e-u*Be*RRt;Kaj;Vs~s2dW&N~211`8N9W{y_P0sZP_x0ML)`&R1ug^u^Gm0qkt659suxt^N$9iA2Z(D@vpl5N43u@o>Hd=P9S9@W8;a-YX%2W5SV@uW(8fr*TTH!*Oq3F;`W}O|ig34Ng&`RVheTvr3F0-LDak?g_V#lIYF|A%)DUfJWfJfdz`X)ur6oqM%Uhn&TNr_I9R9anjg=u^Gb_XVzv~dl}|NjRk4m*Y%>R+GWv@p_%dVWmH5J)?Z3U-J`?#5yHvgygy~51$7!|!gnB~l(I9S1kETX&o-;O7ftq8XJIqEyfc>4XY?w4elYjm`*J-eKyU(eGb_jUlTF`qQ0lm0S$&qn>TLYgk&E0h^50FQ9P>?gm`M)V&oa@JTsb~?H`nHe&TXi==NLOO{WhzAI7jVoDdqcni~r!vyu|4U-6hoO#ql07ZY<@X9MT&{C4J-m!L>K(VjUp_8M4OCiv17ODZMJ9lyZ7(K03Zex3z7o?R5v`Zp<O2eC)X__VzXR#`FDhW9r|;?wc__(#^E0O1TX&=+k+GA~6(Mlu+&WuJbSrn=gCUxVa4L)SAus-lyPgcwu*B-2A3C^j0s?XhedvB1O9|wuUw@4+LKe<}!mVRAA0cI~%(h)uJQ0I5FZzE*H(i;-b<Foc|h^8p^SW66{d0ciKC{*rEF2b2f5+^XlQ&;%FC$RZLn*35E%l>7trnx_cYxWmN9wVvMg#OLn<el?5(~!`FLXq6%{udi?a39_=JKq05h7$)v)pLNzv_yd8wCeRK?r8HuEFkM<s@l3@k~uN6Tcj8_ya9m0AwAV6pmFyTB9+Ex1NclQ622igJ7s$DeZ3n55sI`~sCEbe9Vu}5?u7iM8$0Z|BYZ2~$0VhFlKxRo5JMYG6xZ~{C+ghj9yP6Sf{J?e#cAtrnd`rhz^<mmA55fLLoY({Vgdx#hzIg~|8q`z=+k?+2su8A%KVv)<#U+f!#z<eTC<WZHpBAw=$NL11{yCN1C3l^4jnkJ;_U9N#K<38fO;*Y-ja$%#q$v-cQdN3_Yj8b(srqaUOm^&t&myk)vM-`jgi{d84Fbpes1zO80hD8$13KwN#uFIawt~G3N9uK#7EE?~7^6<zcGa%Tb5ok^f#p8HZM9^nznADYHDpVHVYt3rhBVnhMO(Zc2?a^o?(s$Hp(^*hb&UyWJ@uSzLOr5igb4ts`+0#l1{XfKpOBC?VQ#}&ZL@SoXsnGKr**Yptx1h&AHidJjmEG($dgt?TZlRHOru+MRVu}y7EKkq&*xi;ik)4l~Z@#~dyPNc@o)Hya8&N(=L4}-{ugAht!N&Z24KyXQ#g)hwM^P;tW^nji_dcIXoxF1VWIk<53}jr)O=@a)O3&DgXJnq7oMf{{O?6-1#I!XY*HW$~<!Tx!Hp;R)=WfQ`#_+=__tH3-A!#Lzxi23$c>@(%!wjh5yd%(v5dwVZnG(fSXGo13Y|JH9<Ca}brn|zBaorP!m-hQRrpkwT;Qt*}7r7Lw3rx5&8?A3vy6!S3x8J-O7#nl5TS?75Ie~@;*|4GTU@s%PQ|qoc?^fc(t9g;mJWeMkd?MmXA|FkGAceSD{&`7A3h`yWArt(^%u4|bYmH4zlN~(QH1TYZg!ro3sRX$Sfsq-8<VkA>9Qo^0X$7ebs5H5XB?*8a2$L`X92$@a#Nl`_7>uTAny4R?fe2FyPz1@s#c*VdqZycygb`*CC;|dA7-*0HaR6j>PEmR?GpVMd1$S5>S*UPE#nJI4<%Jhsr~r-wK=jG=CqpR={)4QnOHdzfbXmnJX+YaMezViHL#%@Z#~z)FeOa}H{NN3}R*<*6iRXm8ll*I{LVdst=D-K!L%(_x?%S?krVu0TK}{RoZ1jrHuwM8PUpZ&r;I(HOfnaIp-3`joRzx6>G-sD2h6bhbjdD1OpO?x8tJ{tg{}o1_WE~esAE8%gcL54k;ElMqi#(IRfOdgz*F{LY3PND8hOa33eR2Oo#{6pOk&tJVP>D{!anIhK!Bt#~pivYOAP}lcF6s~aBa-&WnPHnA4u;!oZHha71PTU`**hC!C65{8FVUE;sr*jA>NZx2`^NCy1a!`6Smj|Hm_0mk-;jCcX{ks~#E;61u<SM2yM7QQ?6gOBG#fu83M%msI?!fFvC38!?sRCzj)V*~+*VLcF)?!|Z@5Lw*KunLWd<<;7i28r|KwdkN?~g5_I_dh+uY)SXi;B<E4o!|i3Z(m3?-RM4*~oM5X}L51)Cm&G478pEnF3uzWET&w0-<Y%yb)LRgg0mvSX0KJTL#ZLCx_lmhr|1q)YBWwQFeQM0u%`9LBNdd>i7o?Kldu``SI?s3wE9AiZ`B0~P8(>C9u~&$Pee@j0nr1PvGB7{(vS(t0_k!d+Le&KoGLF+tr(D_)vP?M;eA{<MQdqLeO_ClgtH`uIRE>}>!T-hQ`R07fW}B-MdeC8thOHO?L)nnt@u(8xqE?I4?7X#FP{9&`j|NK~fxvOI<^Nb0u5{3WjI@2GRrph@CAw3GIq9$&GFt^<e`)#yWU4-y;0-Dc-`!M%_K@l>67a>v$5jwc1DltAwgB#vTXBt0o#v6L;@2Ka_Rr1O{jnG!vEz~l1_6xCt`6Ca((TfppH!TZ}@0x06x=?*$sT<&BKTLqIMSO5u5D8(tJJ|l_oC^%IOe`W_)*!AlBW>E-bG?*YzP!A(_-H2<WY-`D?GPY}UD4)&YCHr$rk#rZCI4ANBF2cC{4JgGBE5F#MxsS2-v9TUll<Qy{V9*UpFQzLxVjnf9`2I$?s=y1{1H7RUWjkB+rwg7jJddvQ&E=^cJ%<@x7x(7&@2RrOOednab;-z1KjmrBb5uoW*`gTM?B8N>Js+(VYl<bfJ}M8$YAp2tW@{||dwdpmML*zUFT|OpyJ_A38Y2Pr)WG4rIZI~RK2wcc5d6kc;?>bkzUwt4)a)#2N010eDFrqp93$HRJfbf5y-A52f?GElED0NipgYc=T{!_E|AGM$C_U2X2@A7lxyWAEZfMbr>Vs+W)W-A$Qo}9DuhWi9c<$E(ptyQ)J?|7}6~*2547=(t4eOF?4>~=CPqz{fO(gSa1H4I3U&%q05zSo_^k{IqKG|l~+*cDP%<p*@V1>M0EUD)xLE_>Ziy%c)pMWA^(Gwj{gVa2!&TgVvL)XXWdeI1~9DpinBUBEAvKJ$|<sxZVxcDjrvs<IH^A`@=(}?CIrLN-`DO9}61Wo{iVV`Zn$(yQ}=ZsJ%WUl&q_!j?ps-=WvJn?sn`M4-S<xe;1p4sDR!vEtQD5~*D%#qoJw>A}e`ao=C58d)8FY-(39&K)o5``hLFWf>z&<N%kpb4GZUEpXZBn~<VC_nPVu9Z;41Dq)c&rL@>;*P@W(!`6h?T-&#e>{UVZm8wVX$c|)+lZ(f2nMmf2SQurr^8#UiW0*G$_#&0mkD(o-T@HX#>3h;o}s_uAR8Kp>^!N+4Dg(s`qiPJZs-&6c@?$I;xrgjgRVDFROYvD)kS<bF_arVZ6Og_7ICo{GK>{RN8A>#L)cH|yJbjPVkIVvmUXauA!yY|I7R|Xrn!bcxv|)WQlw@^0*;d;q>#(Fohb6;h>p@4GPPe6Za_(sN+8fK)Ueknp+&*220U$mFFB^J;?=w9=*;I=TTqk27U2vH1TnrGYE@~P*hCsoxn<e$f-jJ&iigskWW7X}5^p-DRE>|8UXhb~y2GzEExaiw;Q2+&c+QZBN3|}#CG;sBd+PB`-vyR&!_2x#pr!y}uh}V9dV2`7IxWtuQ<<(mBBY?Predp(_tiJFvF?R{v^WNl6<mMvkXTz)l_zPmY@)Q$8L@zo#bbuyVtg17D&1*wy*-MukjZ+OnfWJLf(xNp*JglQwH9m<!#eo)49+xc;V(uw|9~|lkRm0}v%Fb#Jl=H-vMt4CRop%3La$WuMHnwPR=K<=J?pSegtGK4cL!u{^5^b+m&c!c(GOBj!~q*1Hz_d7=>K8`kJ<4s|A(%X7G)~xQ3<AkA3b78qP3QBXa#(r`<6|UEJG(KN4X0eS+WX`F<r3T!2eHlnl-Npb!1M#=*dWNIq&m6Sc)C+QO}V@tC6Du_FL?L^o47ue$v1botuaN;jk$C20wp1gqQsAxe>JBl8Sns&IoQDkK_e(dK;S+Ftu)pY&s^(j~<<VLLh5N0ejo{sKzXVA^dVLPFI|OrwOLxO1Vt#*$_NeD63QiX7XNFBCrrmvGUDGAz+-IoH|m6D0E^Eg5{!<5LUcK1O56BzB6Lxdr&b=x~y=1_UBMrPu8?-Mca$O?BgDKA%vYDc6s+MS6nYY5p0F)^0_=s{)iZXf(-1O*r33QD6YHnjf)!GtaL<)Q$EqkP0%b5Q&oY2Gx|qVscLrBZ{D9Rj9L}fvzQR&RAyH^xBak`NPYHDRTfwLgi!Gm@be1%;HRQR;YS`6pvB<@;lpz!Hb39RQzRdyB)af@x{sL*PK#-S@wPRElZa7643}u)vnf>lVTWSH6xJ*HqEBI^N6Gmf#+e2BM*pn9yR~dWH>rIt_&*WXEp$SF=`fd_Cs_2|L72~?=SQv#shkanv8UuD2GEzLYJUoO89Mb(@&7V#jRpB1;E9}RRA|C+_)NQP-Knl(AYA)r`Ij5~Bohd#N?FZbJ02s(1EWv(18!nSg7;h++NsuWS{(11OWwPd6%U>@hYhCi8ID|QJL(Qy-Rv0YV6LC`fTYk?4@2&9TnR@TX=0%Pwl%vmz%~%{jUfSe_+2}e$cecAxI{iOAU_DbJ91vL=waJ<T#51+o}8Fu{q5|DF9Em|OaG2pB{oo~L%2IlpK_qnm023by4Lf8%*qNxg9h^>n()Z!e}c#uj1|u|0`O_`-&FVb$97uVM>_82Vf9D_3lEI}h$ieOODfl$p$M|EuJ@fvIgkljhzR8GSv_LnT*rx!`i^qnq3AbKOm>{9;l%nnceI9f38gd_`>FaR+X#u%A?9$ZD)0%xZ^TNP0WiS`nt*H{EVN2aSRWh4NO&GjMV9it)u8!s;g=Q$`Fn@#=@q7&J8(T&s8;rkj#Cm@D-e?u9SRC{sV6j>AunKyRoPbk%eHq1_xw_?Sg(6}{f3KXat?{&#;}@G!Fdj4@||@7i^4Nk-d61RmsAN|l2TAM>;GNv-KCTsqCZCLIZtvxf)eW0wQt+8B{Y&Gj*C>Nn!bEQ!d|pWQy>wYCeU9&auvhW8XLnPs-w{MA1aV-p(ddVxQkLa&32aB_FZ(z;k^L=E%YA#CB|jd>%iE)$M@-lB>KJ&*7s{VsQGnNJ4gi@FEkI%mnjnl*ah5wL2NVi5-&V=`GvXxV2Gs$w;7T&8Wmmy{yrc{70$1`3nfo3qG#^y0Ejsx6UIeo9v3l<$VH3j_I~LH`omEqWw*#@Oi5wu!@odZ;g--w$AbtoS-8$(YI262u4fAh7e+s5$xB4`?>F*wR8(8>j%qtH4(oWQWx6h7E)$!!<uF~yuDRqYVcUwf6~}5a!?HVA&`951xXJY|_I7q$6}-jFwMNgZ1oAm7LYHA<>dSC^b`kA1f@UBT*;s1s=?R^H*;FNS5?3^AW1O=K*ttZZCgkjp9o8D64+%XOn1XCp-yxiG>4$Eln_k)^W<%$2jLrFP#`&)euqUC*LIncD@aC<qrkAVt>(s?Vk?SUyi~>4R2mgF#md7J4N8sTYgyfkI(_DYhou1CgPZEn?OIQnoqV4Y`lM5>*5V>XXIN-EMyj0pUp}_dDsJ?!*oJbXHDe#u0h9cxyGO5Ac8?fp~Hf%Q-XsjO>{kAe#RGi~-R>0D`03t~ll(X`^fX}|k;AiV_+XP5$`-2SO-g%i_Kpnb2(>-ZFR(TH~k|<-Om0$~O3)pG+yeP(-SZ__7_CzZ%{cuC~tU3p#P9ok3qm49?t;*ef^RZ#wO-Vi0+b~{SRc7E^-E~(r1({qh|HOw_$Q~i*&Oy?TgMt8j_J(y==b~U2mdQE+u$#=<r;K5KYHMPvr`q_cp?<yu=Y2ygTCcwCe*OSOq%2Swchy*4xb!W%ezw*TzAv>o2wI)gGs`+lR0R})x<g|+mc<o)T%{E#%P)XbJMg0#2E7Okx36sXVGe!+IBj1E`VC_r44^p)+7z~_TCI5CU`ECtB83BLL?a-M2Ybtp_>E#~rqLTjQVTB{Ocebc8FKgGVxvLFyS+X@C4*kZsqY<`m+hzi$r(BH=&wt#@%Sc48CNdJ2=een_l~@Umzi&Oh<6fcX`PPPG_=^ok}~fOaz-1gNX`B7Z)S~cwJw&v$Wx@Yd?4Osh8WGFc9@G9R`o-Pf8JDK(!&`D^_ZoK1}L13Xnfn#T?qJRf&D8Z)<_f^fT}LfVi4XBoqgnGofCbnaoho?u{;k!$Om}}cyDiK^j5AvbdiD)D*tr*r!J>+qMwwi-FtcT!hM<v_kc9uBfLK2SvP>?S)8K`c#QR-)HS05t~Y2(Q{#vr*)7%XC6eH)S5pG5t_Dv69kFLHG#NxBb`YX#$(F`Zg!wZPKb^=En8sw&>NY#iR%noMV1ME8kp<SGqq*I$B~-22)mfZdgX|IFH6;#38#BuB8*YlCL`*WO)x@MViQp3K2m0$284E&attWDk8VIQoMJCq+G?`|04^WlH@OBzQI;P<&JG)*1#GHk{;NmYtboeOr{O~uIlYMjnK`^#kE`x09k`HRX@fQ@%m)+D%9Xcv`rLSjhBzU~!aHTT6=^6rg8SkH)1IFX5S916bl3qej11U@2zP<Xqq<F;;rL+iy2%Y&12YeYNpmg3;{6l4wSCy}wN=q}`DE$B0Cm$YX$H=ae{D95E{aCm3G>Cj%-a(If7>`TXE|ZAXLt$OnMf;%`km>;UU_($5nGmWWj`VGf%dVOa<@iwY1)|v*W~HN`&er4fo#O0fGem>pcmy}sp<+P0r=&et1r(9O)f;qJhD~$`rh2dM^7?ZTa}c=gInB$QK~8y9`qOPE!hIF5AK~5b6azxtr-d-^WjG(5offuXwDz1>2D3mgMM2<U2mVMC2+*#FrU(NcDbdR~j3}8)w?Uwdt|b&il{24PYfJ3Pv)uUtl`&*MM*?ID%U$!lFL}ZV!ZpJ#Of6HGS#ho<3Du-+2iC6g#!=E`r>N^EEZGw@S1hPbAS1<;%yVno-lc=}&xAYhl3D`T&c)pq5Tgw*U}q?R89gk*197b!IcKoI)qqwsTcTl7Hroc*UP7%k*bYumJ##BDt<5)yh+Sdii;pNFp5eNrWoN(Q*<==eYe0e_tjvm4G-ecB_@_s7*_(_vD{^+4Dc0tP=E<k0PkC>LtF9WkcGKX~^*=Moua#blru`NMQ)7~$F|=;86{$z%z$l7CF_igUCtdRGI5L3<{3_($zr+1XKbYq&Z|eJIvclvUH14Vb{TE95bx{au{dk2UYmJCxd0duzYwnh6+B^p0JqKSAgvvjJq!s?BqhjS@4T`aDzF`iVEXudyV)u!ro9Z<UeM+g9fF`^dnoX@TL?GL95y%QJ+^PJrJAmv=?uw&pa9?$KRs&cSEVj#y1oq|M9m-8<ty4Ouc)f%HEH^ji8~X^Pu>TnZjT;Sb!gCAzd%9~A_s4zqo+xRI^V2xr3qFixCe<c87=Gy+AYShwGhELi-4J4Hg~Ycm0P?%>sn7c)xh%_a@Iqoz**WNHQ(oUCJ81|2QlU^Jb|EGD8i&6V=a(@X+@eyUaLjEh&Gcsh#HP^e(rjfd5P{qhCp91=ALF1XtzyX8F9ZMEbara;W|lR8dbA5&5??VYAhrz?{QE)PgJgySeI7919>f^F`&$j?n?bRj)KZx2C~)(}#6rbFeuarIkDT*n6}8b&?pJvrTq&mEJ3ESSC8C#U#&et7-Gh=n8uu;<JpzNn@p!;5jDtfKW!A-U;glxj)ozKo)WHp-RyyEeN~0tsh14XQq=VF3OIr^avg%HoKc0rx(jcFD=%IJ&S$GvkVIup^VP*dFW#)`~r|&L8M0_{K6{_3M206bOF^iy|xYKqE-a->MD*M6=aa%a#TEXe+@^5u&U`PjL2V5hX@-{#&q<b+K+4Lm44M9PE`rcA|!IeCu_GG+l)gv8Il2>HdepMC%t9q2;)DbV){bcsc7j4f!4xPx<l-uyu7}bxYChXAkS)vpkuM@ktkB!>}tcgX%B_W`O;{l5#<^vb!Sq6ec*AWB9Ral}->gdQ1sDa5C!pg(A9s~`b*5~fiSR=THc(9Y=D$^&muAarbqt;hKtQzMKhJ$=}5*o!NY;6(G71N;6-LI#+$$RF!!<VI9JWP=nC3r-W=a?CU9eAJf_G*JQd=-bsGGS=2BAo?0h6!{S$;H;wqijtfi;lrHpk!|G=^2SrJ@~m{Zx+#3$(Z&*4Bs`17%V$3d60;+oMfpxJYqydC`g|VQ9(|a;E-UZ`LvBWP4q9H?x{%*0zkdd&xaz#-Amrj)%vmpjyxF8q&^_(2Wzg<sxK=(gd;pibp%Ce5bda`n5yVev8q%8{SHlh?}@r92n+Tq%wpK%RWePb({Lx|6$2L0@&Y_aKWHY!6nB1tx!1rme9~!iUx-7BUx?xtJpli&VkB1q86^-(`O$RkGQmHQ$%JbFDjB3tc1_c&LKSIcm$#U3EsfrDik!(XbUgj6jc#}^N2^e=eP&?Td|$)DxGdg-c%<xsq?zF9`HHbbaj_WZ+5R)&A4-WSEULn3!3Q3dJ2X+jE-cP^j6iRNA(NEr**C}7P)qYM^Sfwo{9&bwh(uh853{$MaQ`rcaSickjx09-fIWl@W#PTk*R(!u=gCvPnPTQ45`fwW(vU{F3@TfziZG<<-0&eTOVWvsN}l=%o*KBloie40BA?@E1zgUPV>JrFT;yiF8qJoc#HG4jTWs-yjOr%Pj40P*2=&~4zm3l^{U#cHkTaX-;?)olylEi+q_kuPjzaX~e~p;((DtINW;e7@g@ShJgIN$C<^Hsoy+7_O9j}1)?4CD*6`=4&Bw1rEpA0<@`CVER07KoynOHOl23kM_^sn>;W@O`Ev!rpbKmP%g%eCZ-N;MgPiFPt8>LGTII_o95Q8J|Jh@v9F*}jdf=!Xk%Bh;URMeXl*$4vKVSjb^HBCI22&<eG)c;1pL8~vy3Ak(O;X3HYofHiVKUblcCn;*9}8*!?zz#$;A%mMOJR|?w6IA8^8uJa|)08N;H#I3?;Ib$$D^N=R(h`jNhH#OU2k@6NA+n`rqm77dOu3m0yZ<D6Hmi)Q9hPG?LwMxD>x+?i5b7dN@R#_Dxv71H96jh(X42PYk(nVFAE$G&#%B*GJ;ADieh0xios~(rxCwMpH=ukD7?*4vQl8pWGNR+L)pq3@LSB5x|)Zm7T@}^_)BRtV|9Hu-|WEwJ6-|IQL7ZmO405s|G&#kJCD<j&|Z7hHU16?Z_rC$OTdF-WJ`NxUWPoH%z#L+E;zyY<EKU8K!a2}0+2`W3?=K~mqJRUg`hw_S6*CRl36nXM)W_c5H1KbDt-kyso(Ef9>buiYh3Z_U5WA5d$xY9E*2$AV@W?~z(cr0=gp0dZPqTB9Pfb{J7HKVGCK0zNN86oy5u^k2bIX*j_ac-((S}Ez;CEs-d)f*5%G93ztlm2d|qCnB`axJ>ePirFER}(jH)@!l5svN8Td_R!QlSz@^D5y@VzaG-8>El|*kdH6`aki2tK`k*{j^<oI%DRju1fc;7x96ZIgVpD6MzQMw@NW0J%Y2uVRG~$Nco;zTYt;Jfi467`AoI4eD~I=N>qEkVMZ;v23QZGD9${4>Vj9aH#%5yS<j%@6ocr_M-kJLd0eP2NVk-#8S9XMMotk;DRp-m;T=_!hD|>cgbHL5*Tu7()nTU6_WXWaSS>YC-l~p9)014eLm!W~w;pWF*Cb?Ch7PgE&>Vmj~D>K>l(o(qbq%#o?g=EcR8OakSEIX5e<LueaP@yD_ssRK($`%=xR;CL8AP@hH1K0lklJ2Y4y}4f-p$Et34b~N8kdEPV#8EsO@niDgUik@}^{@Zxw&M0AQ-N3Rx<JXDdjgd~F)?OU5|_eJ;~~i;#2$3|l-PqNEhihWYgG~jb$PUw1K3Iz!T-hCS0w0f?`VCvW%{4#89Do&=xQB|-gg$hmxR7i>0O9oGKR3de>mu*UyMM1Sq;<4<ZtFBZ;C(eqok3~>a%vJz=4ZXceqE#mwm!ne9&R|>L{1ZHH~@LEYh@_gMJ<YAO;vEfpEj2#@aDvF}g^xa+5p9n@p6eQp+VWc=u>0oO$*3#3^{|yU)aghrkWtpHHmYo(_}fuCc3^TgYG6ym?KZ2X*r^rYke{kAoYmUjVOe04~=3HO$A#%q2PjnNzXIh`_)Ln;{t{UBzEE)!`(x!QK_7?Qxd&*1k3ysnpjeIEP-P4JhBHFNT9%2HU+(tKC)fVWpnA><ePN<*`C+q`<)rTE*)jOx-a*2U+N<JQbW&&86vdP@u(D{4LR9N%wFQDhF$CEw+xA1hmWj*917}kWb?6DDkAKn7F@5QBFrq=wT4tcDhB?M-6$6mJh1SY(q@$N>%{>Qp8FPO6H1#plr}~uEPx9^GhC`bvrjH7uYzdD9K;P3;1Ir|0&H+PGLKY7N{Hd^$^xGT>-0B<TN)?<>0dxH;H&g80W^JyhlAo89^H@dh-+Vp+nmh)~Z{D_!Hseq)Re@n6-N{=*n_W*u?-@$-X&wp1i_f`q{GNku}(~wFqzUZqg}Y1ceE@?>fY!b!w<+(OU<4XvZQ^O`a(lrW(L;D=;wf0)>hazn;j_aK6UBi#vH3|G{VfV6*~N?fQQ0xc~*V@4CkxqC4E_wSe=Nh2^|kKI1OBS)tQLqCH23KLG_({9v_la7h3KuH4Q;*#_(wJF`fbaGa+(CO?yzVlUsYV)yO(!dfCHF-o0;kX&MRK*6>`=bsL`z%E4&3rKS5V(G4Q^aqh?Xx>R^TUVk^R-Tyj@e>IkxQ<||V?J|Sk<=*0%Yb`XNbL2t(G0BOtjIUltyep)e>hAv)sGEkCFQ^G1H@Y!I6+fM)fZ)RPHrd%^&Z0=?augO?hdSL<9kv)cs5}CYk~yY`SG;Xz%Tq(%wPHc8xWt<)8aB5tI=4Xu!kNX^8DuFzgxHvctW7TI23HP+~Yud>YbSO2ThH%JtU<IwTW6B(j~XJ%!Q#WV?2L0tx*A8XTh~kqJTo1T?pex{h7IpMY-8I*<%41(;dBxWHW@m#Pr%74#QYchvp1F@d-#MQR34=3e-<wN#F*4_>O?YCrRE;xE%NFFJ1lmZ${M4@^NUcr)tba3x&fcr?5UZSloh{8F6D|r7Ac|+XAQ1Fv~$_hcL=28Mtw21ois?w$8k%MC$}qw7_o*44Uf_e~iH;AZTUU5J1Dr?6pio1o*&Gpj}vIHV5u3$;BQMKSE<u&G5o@9TNE9nz0qe^)M3YM(b8TKigv2T%65h>9zZF?<oF<P-C1G>eC4`aJ}j)sE^N?u5WN9PEj-w43;|fsV4d5$Qk<eZl=y7YYNNg6bhAr^~v$K0fb)^5PFbPywc(3%|99*w0pRS@#dMW^`^9Z&>|WQI?;wO)C8`%wPj^H#dt?jEF(!e5nj2r=Tk1lrn?iM7R_m#GOyl~2p5G=oRX@JUe=)MnP<G2udmqy@e(BWQH6e1YS8jTL8mvWxVfqU(<bV=tDPm9rwrZp@%cEAyLaXJb{xF&zYQLl@b&E*1nfUlVUbP0HINZL8r$1lsiRc|$Oe~<=k2Q@vr}C&TTKd_JMMUX1H@p6t^PL13ku{}(8xMQq>b^LmkQs$<%&gWS<o2H|DnY*=en$#L`u%A`5R?FP-p}Q7Xu1{ZY?A8#M;F%vcDQUZQ~W*`Nc`XG*nGka62oDK+A+{qT9IS(h96KgToq;XkWxShVkZwGC?w2XE1(C@3Y34MIrQIbc+WO=qRMK47DpC(7FM?fDw61w?->Hig=b;BsPMp@%W#n&J*CamE=Xh{NXrQjBBFlT;8Qw*Az(eVJ2wLnLEO!4|Q_$V$f+Yq9oMpJ`*HMc}9=C@|leR7&6faOEdE-*5~3^=G9irXa!HSb2G!UcDugQdX(66+`lwrfNqS)T@tG><)961+US{stTe10_c<}z&2?2cKL?>C><^PnSHA0(lQcgB6Y{ClPe|d&UYTOBS@xzeJP>I44rYtNsYPnz?rX`S@wOo(T{H2Up(!+IN@tji6@+hkkpRRLy!Wn=GuxPPUmI0qSbk$h<c8vw6DVOC^VOKi0OE_122@@V{hFRkJ5c(!(h1#sl0<LHi!@H$)7jUVyhgVjwz?EGnkNBvpH!A$2KK$vH=!GOFa_ZQ!|@!iFdG@7aW)8}h{Z{Nk3wDDp*l=(Qn%}3?#RcLP?}Lu@&k~XTv3ifCq7f5fp|J}s*6Zg^pxV+4XF96V?ib|tPR$lf_O~2!pU{p<5LAk{apfmC#1;M)jpCx?trT47WOd+(~;L_K&c6IAnzy!KkQ&%k9$XLAk-vB=RzwERPOl&%a(y`*JdLwUzpp>btO@Zj>|OTIlYz!Rc9zpJHT@_m&I2ZB;kO5=XV=}8BI5^B(JOArZRY#62=xM+{NJmv?pMBGue5BnG!gL+XAnt-{BrW&@<giCzGRA!%KHkebY6wNKCVp9Xs{vXl{*xQk_N-bhX~j<g%Px%`qiUmBZBv$aSv2F=QQtmq9sAOFg!<niGT;(qXj{I}|LLzEg#VIPcmOm6O$*o)=J~8rL?Y)prDXgQWyaLV%NOjJ%L|#7F7;Sw+NhNwDo%`7lm?Dd0vX+WR}$S>VeQW?^><q-V!mwu!%h&SqF!8R&QnhJt5SrNw_NQ|}pmiEnXfS`9i2wzJP&l=8CmZ~dNOP)B%R#UJ)gv}~OVr=7vM1P6#e*J4HIpQ?VG*B`jWV1dR$=q`l8--VDlq6W$~@n~u>QaKYrf2vk{j?kjoLLlXL78qKePcg`=Jhx)$L+q7Duy*{7ZMgm&ah_r28T|xV>)+YP&7qxSzvSipY+MxN+o_4ARks#O3(l@pet1$QYAX+7znjFGm8*Jn)QHCkA{q`tpm?hBeH%KiTEa5m#uD^@v8ZkmqNp}71;srLK>hSC_FY9`^mI_ur{7l$h6F7NgO*@^Jr*?2@^~Mww@Za??V=up97xp|qid`g5Qr9FuJh$Eq3+WlpdFFs!tOenPz@mLv27ztP84d_iaWDj1$uk~0cX+nE9vR>ds>cl$4|CXXpz0_?Ak1d!yz2o#KJeVa~+`e<2|1N89Bzp#V0uNqm<Z~bUEFh^l}`t=<;mk(m}T*CRTQ?uy)F%(VfRtm<Kf0aMf2Mkr^BzyP*&AnFWN=m43$gMyI_xjc(5?-*1Rp9hjAno93mPEKLNG5c_b~b2k6+ZFSoXUZWi$jdyTv{4fJxl*&2G)24M%05`V(X(AiY?awSFw8#efqkD=<i-qaW<td0UDg?W>FNiUiCI8Jk1D=KIb?9ETlT}+}ceWc!VV5{=K-tbA_jfjP6HdlBcz!}zv(V1pBhIr(_{HQkZnm~0My0q-h31+Jb*pD4a$;v15*{s74}twbXT01(s>Q}+VfsiGg!zN#aKhy)&*rfzq1+0owFT4ZFBHP9et`*K2QXXZxIzhpfuz*ji<wDc;>{Qlnh=3PZ4~GCJ@IB{lvOs`6<TqS;kETpekJ7~@zk~-Agug_CcdUZLT_Lo7}C?zCHf_kW>(;Ep*Kiyp%Ult58oy0r<$|L$(UNOTesAMd<oMc%@KXK{|$s{<=r%IJ<Xb8DWA5fErNpKFAJI$nHgy+sN<pcefWiW>$c(hA#{_mEU2Qo=iAMx+8O+efoh}sT9!JEKR)|s0O9s+8Swcg^asKpsXfu$21U5|>8SU_k=!7Xo4U>M1CLO?Ngv`TKld1eORO4{FT@lMfSees<o&(Ps2GHI6nOh%X3n5t_d%_KRL(aHFWCt0<peQ4J+<k9=efd`7f;EM8=&}=^>Xpk>XVL|+xm1_Q>A5SKYAs#rjl*oA9}i^E8zS?%5#L32-EzG>o{u%#~R=RPkO}<gKBwRmZ1Fx7MlkaU0#X>ot<A43X%D$+5!coMSeS?U?Y?hNaQTJo$2qjn6|iz$d^oHfSjtjf%Zhe(#!iDy7bo!e1U-s`P62wwG?&CO@&_|L!d5|*9Ybl_qra~9%A4%l@{qE+0}j3XbrQHt$*Y3l}G|C`d|?6;O^6Q{mP$bd5#}nd-dS?J}M$HrdtS>qqEjPb8h9rn-oY+1XoO-B6SFlp*MI*3E_}I<lV}XcU)60QsOhf25Xel*ek~ug&m)p3MLEl^BYg0QAvikjFZTYj<bP1Fh&tXTJooPQ|<B_zPG1)Oj1okF4dGG3S6uT$3h70^e6lx%h~z}t63gq`KU$6;RICAe{`Y<Qs3u~N!Ms7hGp{K;m5xXPsQUn>%?;8iad9lZiQB<wL;3*L{-Bw@lVI$^{SQHVaTn96RD+2>5~jBfWB2sZ`TEZ<qoRam^1z});a`&H3}no0CAMm@KlIulCG6yV=ESb{h$_uPw4z~yFl8#kNq!kgPP!8C_znV<<KbX_>E4sGS54Dh^&k%xP|KwBm{6-twL0Vr4?vYwV*%soYX$rF_WtfJZ-acBq^T|RA_2YK!hA%1o6XcRr+M+Jp!7}hPi_eE3{i@wqXC4Uv=?PFGESyD01M9wOB5s!Ou(%P2T_ovXYS!J3|L25b{u(7%69Ro=U^Gpsq|6EvRznv=+$q9K<`Drq_ljP^2|^F|>z=Q<zLG1#q`IG)%uS1_O9OOa=ddM$QgSBFcFY2NpTOlGu2CeT?|oe~SX4WAlG{&o=L~*UMb7eb2<^EA%pe%As5muv=1FFro0Gp`?h`TO$2JNXEprpdGm08A)aEg}%AAJ4FigvJ#NiFGAOhc(Z4aA4a!`)+S9wr9C=ikLrIo6=_Rp#61?KT~rL`$^1A@REr$vM>q8tTY4f54<cv&gIJf<l@CYXG2swO)H@Qf?xkMOiDqtHB3cLh0bzecHUSrV1EOgaDZ;DZfFTH!L=0A;Sp6RfhC2tY6(s0QA!9!`X^*;}pj#hlH?FTyf;V;t%FP#Poi=#+UP~#>-$zfcQ1za`W*|{DVaQF6YwB1nOrLk&-imx~m-&O>tac!H*L&k!s5-qGdvsQ+k)T7~o@_uwn*Z1j7`UNI%hwWsb)R9562mxMDM-zzD4dAXzzdFGcQafmq3u(KSpAO1eM~~Uu@4D2XHYZ{9X|R6VmVTFL#NzpS^|VH4T_a^a>fPZ{vbbVyhK)q6V$%hC{iEv&0D?1uC#XUAk7Vvd7dn|HHk}vGEX#5KS}1dA@36c^2#R!_6X=wi3&<B0)6wneMVcrvO0#%d=cNnX9xLGR6Z*hdI&&#W7%`Vs{%C_sW{2~4&h^{)2${8(U~>Nzw~~F<J>zv`tTN_H{Ij&zQ&tYoV}ue3%C@d{O!^TtVKUy+2F2YTq2uKZENu}>XC!&gsbwx1RW6-2K&IndJ_1)|DUX@OhF_2&<FMK5pcA|!c`2(u1BY;{MsDkk?s|P`3C|gj@74e>~7^3UM5Zl*lLwA93jz>D7SZ>+jWcNedZUaxkBwrWllK!7#bcGHVq-ahGxW4l3zB1JJr;rcJ<XYIGM}l(1e{6lJQ7X;Gt|9p+o=Wt|PcW03C5dj)-%9AcGP?>R0{kaA)Hr1hp<eenC3BYK7W`(Oxd0l^~XuRY)ET1*I;6LWZgkD+l_>)%W%B-=kv&1eu4xEN7vO^oW@Q^H@ZWhj{u;<&;zA`yNaA@o*gqri#peVuEXRP;R$!egTdu(kLX&QDXzigFKc)Or(ND5tmPARj0`)*V_F-CX5Gjx5JpyZxBSQju<VWL%{S=N@G6i-PKbIkfMj?zl!c;WK8mN8nzmkv1VeVE3F8X*P=G+lp1z+@PDqIplTf#eizG#g5HeM1d~-_GOB_t9;a}y-JhwASu+@s`2xcw*~#fbYT3N5et>$bT|Cg=5oWn=ddyTtDnL+2gr)c!5MYLBs#2G2u0}^5L<|caYO_gkO9W>3iO(T81yOK}fY5;vG#{O=>$1*0=WNcZpJOOevtbgaj$Uj{t$>eMjrr05{K036*Oy4}O}wviYaW_51?VH=dfj4H3pP>dh5hxe;1N*cKuVw;xuf9R&aCv}!L)eStn!RP%zS)wAdR|eNX2O~6H8q#^C;a!h}=fQm8Um2*iPH$>sw;i=Pq0g((pC5JY?UVPKmfQ7}X*NJPLL*SXR`#8B>Op+dQ#7&uGu^VtaH_rarCCn@#LJmw+<elzUa5MhQSx%mn?_M~By}2HtsI4;ert0g9x;cjyZK53uLttlbv-tmiU*QMTyI+YMv<-h|8_eRwDVRbzg59{>lG{C<xYN$vz4zNv_4?9m~uR-~oUXnD1aF8@LwfNk}|LGj=NqMB^O?nyM)TJU?JzsnAVbzpTRvCHSc3tE(TIvwS!_}fqS{2Zrq$1`(+-%8dLCq?XZ)c&Ca7MF+3o<Ze@**sf2w7&)kvvw8C$zB8S8Ok{94qPNvOCQ`K=tUW7SABbX5dcl0z(vOwz7jfh9vaZbU=*tVtn}?(X9jC}-`q#QY+Ed#$#mlPo6>~{$W-tT{@+Bg|5pRBASe+Qty>_!GUt_l;V-rj*t5q%=5R5~>ddFBw4{FI;#dxpjJ^LWHS5yD-llwB*gH<e;&M=%R}7X?&~sj9+{IVPF+BE11e+>eB)s$`(zqGzs=I-E#YAp`qbSUmB+ps94ziHMkE2$YO5eyQlAE_KB!Nb|JeJct_B($nxlo@t%(&F)tK1yS)s<b~L;Sbom^B;}hlFHl>4hEv;$!z#<SUE&Fd_nL;8<yn*_J*}WT|59l}~0ZHMRTFo9Xn@-^JkQG%nMp{gdPqlhs-tw90yIoF2&VX-Z3eLAXl7E3lrL%&+aQT;`p+XDdiHSvWU2SYw_MPz1s*uD%(KK06qxhA6UXqY4ckG8Kkok2GGZ&AwOWG1*xpPwaIG_uIu458`vxc03W6Q_Im7k7pZ}TXIUi`;vB{7Gm(y6SYNk?@|BBPh6#XiiVbxWaC{#I-7w)Nc5;+OAKvTUMG}*OPkuF`KH4PR2U#TL8cagoZ;C|%0S>Uo$v49SZCU~&3IJ{M76GP)S4dc9H<6qE9i8`Hu5!_ck2f#Ub+ETzUtIIT=@8QB@noQ%(RGgGoaZz3c|I3x_9Bamf*lG{5e+iC$fF~cd<8&bdKMMOG{WNlq@1(4NO>UT{GH*S(!<e&D1|sGSbK;w|+$UlBRf=9|tKkbiTF}>48)eSjL{lk*b2MZhSM`6=1r9!u_GXGch*ib<jMB!zyx};2em}C=kkLcBE>e5K~g|eD@Vx)TMzQ40=G9Y=LP2QAb{%Gknxw80=cHTV|HfBfmju2BUT%9%RW3xtsN2;?pe1E^ow~LTdI!&Q&;c(h5<t_QL^Yy5jX~<LAx5XT8sh+?efo?~()1=^LTvWR{-yk7PNfan6fEZ!uuN6jG->QG6&0Ae-^5s!<iq0#;BKQuk8RuuAcD;VW4bz0C{WD~-NJuWka-nrH-7e?@nOr=vfK@&*{gmg~m9ricWAU7NYKAe(EO#5{;ImrLo`E5?vhwEtr0`r}-WzUGTfT-{)7kjU2M0p2~_Xm;Jrk{&%avOdoIwY!+_cNiof`A2%$f{<T?An9XCi7=2Kko93*O|jHgrRifst;1g!=;T;^g6WJn{5ls*RsYmAbyke^g`rIyaYVoz7n(%S#s@IHj)vwAPpp<O_NOd1aM?qx#;O+^dk==$KQGh4g-^|OR#!Jc9i`+3o~k%Zp@NFwH*`FLG6;As4It4*ri+-yV!Zms$h7k?uf~ibE@&((vhrK)x#0il-q^(Y0sJip9K6QS3z;4r^b8pzCM1DEQ5YM88SJ1v8sIyh@3V7?ky`=|1ZFRu;z19Jy?_d{L&FA?5V@0QUgPrajgs-xqmQ6L^2TI?riCNf%CV{S)hS3rq7b$R<|20GRm@dr!_=1}X(v*va`*-d{Ew2(Z6l9or3zz%5X=kt=aa=kf7JtHSP;rVsvrE4<)7pP-d8-?k4I4X6sE(F{#rFRm}vOQ5uz7)sZxSCe+jqfqaIem$Zk5YTY6wSewVa$czJV+T>wXg^$dlur-J~FDd^539OWj{28azD!fTk`5v{+|ML;H;&{GaTysDz5dP&h{U+yL%8n@h#E-j*IgzZk0fl1!R!S^=ZoPr4_m{#ff1y#VX$_B4k(s9VN5p!jp8GgqX#l^frmy37{%JYJ4h&g9)$y8m-I|C(L*n~I0z1ow`d@z<2_#t8;nR)AO>f`25hoT=|PB+xHKui~+2WFq(v4jQm^7U=KOf}adyDvCu)HozE;8Z!xC#i5ZvvEN(<^d4C*j>xdLA6lR+T;V_wpRGt={tF(;y!2#L598X-sxgr4J7bfu2r;mckcBEhe3l*E8yRJugQ0MyR)rz12OAKH!Z4NV0uO`<mdXfQfhXcN~<*w^{g{`he=2O&tAGcShT6`+D<DW$NqeLq-X0KbJ;Unj8`RIX9NL@R6J4tXU09fBjq{`rPW^Pt?{$x@*^2pemE0N87!U9b@1~G6*aM%>78e%pT!<x(u0u&Gs0f&fA0?;v2xblM{%Tw#<J3QApl{ZshI31qpvx${n_aXHnAb<l^;4|ccf}w*+t9mVQoYQ>QGNm0#VJ)U(0#~JN)?-9K7$fML4By|4LeKrr9C9c8aRNqe1ir%aIV%RAuHAI`%^eWJ$J$9~^(?>vC&ej46m;{Cd+y<hHFhi=FUTUW77GF&f9lk&#qd0~_~!wcUYV;OaHYHsR{B0}5-sabgb*EcJ8Nl4B(#CpDGy!f~rC7KXFdA6gu9_N5ksWyp_$7(s~4|9ykR^Gf0#s!-6H>7=^E1f-0{=aO)%m{-+hU`;Ui4aFS6-VT0f2GY|OU_5l{QZ4<JYGqOIgx-y9R>pDQRHgAhe5a*LFxPmd-82*X(=@uMT#%r|`(^b?$_uXoE`a*yX`LN@P^U>XE9Go&Kt-E_qO#z-YhH<Yl-R@q6@gF;#jR{fli$}0o!tN_FLdU*(HrfHA>Dh8RX6p%i46H$SL^h*24Q_5!8AWTmVU;x0&<7D_S}q9A_lGnrUBl1yN^7vEkXOW>W0;Z5oqCQk)><bfneip-Ir}MrXBjvydm+NCI$aip&AZpW}hZeLyEgK*w!or$?dWSCW@SimJD4|&0EX}wj~PIW?p}1AM39g0RKdw9n8av6gxM`rHAHh_!im98~_;*py0^z_?HtY@=9trn*<-B6V|-JM28lreni%39QuuCK1Vg8c_mB?H_hjC^3a$^)W2Y4h|gD2&!3#{8zp`o0sQ7`Fb0~+0!`*`@Br_d1mb&mK=+eJlK|Tb6EqVU<)*kY-&sm*IhN$&*BTj1e>OPXG#RwTLEd~1+f^s$Z6qm8<o8$I`vw(H9*o_<r_#Y_ayzh;Zv8u5oRRFSYAiO6YgS)M5pnxTHOWX9(tgjJHw>5GFgvaB=)1SedMjd(CozP2&f)?JzV<1F({CD$GxKZ7rLbX}C}$xluRkT(k-JuG^|MVBLSnH#vP#+aryQA?$7FWhnWYvqAE^iba8Z7R>j=geW`MPrMc^3tY)0P-ZA^iY$_1~8HFcHIkj*VG8E`Ex+$*C~Ac|Qn#X!QPL#vybP`$mNUHqg|tmOmb_(jE7LEROVColV~E0lU1+Sqn&XF}+1<J0Q-%RT_h5tehh=lV>YTIbG9O-zbAH=^UyekBS<f+sS7p7zVp06ZP7nqZ>hnHAaP0kC4=|Alu$)Cqrc_^v4SZFaP;2dmC-&3Hvr1qcAWw3=iSIi2xz%+WJv!<Psu(7sdIMM{NsepHzn5dhJIENU~(bsL8{h$jReQ2ZGErKsDU=f^IlP_g201uLQ0mzRnQ3z%5tgjr(@i^IL%Q`OgL18b`5Y~yGw#(r8$@P5FD@<23>Rf&bk2-C6;__0IyKXIr*HX2pN$;qV1R0DhJosD!%4CjL?Is~V1!h{$x*?ZAFhO(f(tMbc3-?!z~fPptpV$4a#bcXRs#fUUk{~}0KQZi&bE0ZbdvcTIU7&UqZjUDP`Y1~1~^a-Za2^}4mKHw%(T3qp1ZcKY7;A~}B!^Y_DyZ0tuQ0<lvZ+TKR64m^Oo9&3%F@6?orSOz~Vq9ln^K?JR=>y*4lfm5E?zy#`CLc)|r$e4AkF+MKHhq2)Ag<HV-+>3+YL4?7xrHeX;KInuin}{W-ixzmnUDY&p5m;Y#WBc&9zFa~ObACAGVw%iL3egt1LqqZ93CSaGFUBD@<ddi8n`b=^mp5d&|7+0#u*IAv6rjKqJm*R5!&ek;{u*aS>a_XA@^x26Ua&LWDH-9CvtHcG+rrPZXH-bz7RD#)AF>=NO4?E#3<jz!edGr$dd(*LmfBgHYn{Ual`Z!edna)hQ^L!d97^o%bplQN$`5fXQ?D7Z8gV6Zs5GKQ0Scbm5AmH)KGPRJ4>mN0Ads62IW#EEmv@7oIhaD0eK@!M-I}oZr_3A6(Go)3-owUh3w0<WZ{Ao4iE@E{ZJtp%9EuM1A?jTeuzWtm^E*H15;!6F0pPhl_yw2Z%hFIa$2!nOK50rFJ<2-LrObiX9UuM#;&8t(@{>7dl=7nkRBv7^&;j<9JIr<CK)!}8PwDF@4X$k7AsAk(57S5%4|ILQoi_ka8A&+&{@vpogor4d9uzjlLwWuIY|uupQ@I#y)?&hjY^27Xk=aJt<>G3^_fQN*IeciCcsmEUuqv3Sp6{QKnUwgZh=nr3eNwhlk}x9hOVJO`!c}SLOy8D)1J&6t8FU{SalSholx?PT@La06g(0K3H+FNnyfV3f2=VdDcZ1_#;7kCF0yVIBZA|hi9o_(k@{e}NC(G9qv}^P1GtXJDWa+`5dVV$N_aXHee;@V3#onOSX7*d(11?6SC9Xh6R&Arf<lb}9WG#$i#r24$1ZNWzI4*pODlb!rsg-u2;qj|YuyiV_|hllPrf_w1IRDH483VJ6;l1}ga)D6th1@BUjC|^Fl4BH=P#vx96`PG(ck;YO|ZfB=sDP-J2-$<0!l?=eJjgZ=Nd>Ssj~*`!7R?JsUDwV_;WQiDbgOQbg*3-g*=@?{{qP9h8k&rhcA^4o&u|@BU9aYA4e+HhW|SRJ3LGu6(;18A$?0EyF$8jnu@eGS4K}Klf&FE8r*bqdB_f0_Cf~h6Dd8=io4BZTfKt8WQ$>MWF2Oal2i|I+E{Kx`t@|la!Yuy{fxzTy*8uWhViF~2;QUPb$@jk)50#SosZ?&ai;^|=yTq`5A>BpU#yooY0H(#TZ0==uNr0wU0ZqcYAT_Xs1zK7^qKWk(O<h9N4ddlI|HeNH5x-#$fYW#q3qa2PT{gnGG1vV!*8nN0B|tq>|>F~@3+1lz-zaLN;sjuz!_ZjPkj_TK_kmp!}s%y#>v0O+G$4GjFh+BQ^QU^aqO7;F#Z$pJz?VP+dMI%&Jmgj4EfXZ;-_%|(~d^0e6E@0ZW<D}V)YFV8jYh0+n{murcn`#J9?iW20#NjQJX4EkFQMtF12?E6zdb>O~`^B2K!WDhfhb4py_Z~#je}TH0L?&Ed`zDT^F7=M)pqvkal_GrgGL6#aKqmj{zyHGS#XN^s$QSD|0&Nj{kGy_fu@UJ1nJ1um+ui^vaYc5+alT-?)C$O;Ha^*jd{dTHTm7B-tUrWarvzb}|)|*N*q&d2W?+w-`yD&bM&Zl1Or!MFu1HP{vS$j<H#w2*|vRla>Ag^6D4!nA!u+zR~c^%I)o^+WDzfAq(@|yPiVPz`SzKyzc$Q(PZqNqpC&ysEjK-b9>L2@ZQA6dk24phpu3d<UPTkD11H*MPx5*e;giV*!~O|aH9G61XJW56mX?e8Sk}T=30+oo_DXX&a|A?dr;U!R%R1N)dUKWMr~Vb;*<Yy^M`r04bex1KUm~%>3dOzO<uW2bNKU3V1uK9D>eqzCEX?lCd6LBF&-A?OuUqt{K}p6yTUmFnZzCuzd%r5`|C7?VFa?zdv>QgbtkcWLyNAv<eW_45$#g%VKmsTwB}{?p@@i41S{~pWDQBET;G|j^yM33KaxT?p&w4oA3L*g6Bq{;9NY0<lq4-{G&!WQ^M{sDbeJrRqNWp`Z$<^H8b`cKG7>gj2$LYSM>Iqct{gQ^fA{{`X>T?~TVGu*ezx80x@=e-RB!_D^zwSE9=f1A3Dd!_dSf5xHc!jF#XblM-u<^{WI>u<fL$)3#1g*cYU%8;R8+?75@@{l78q-`ejZ0su1+M`%|TN_ZY|DAiGN;s-kCuCmXAvNIrH{Ue;JaS1<4M;kOHre&8%txE=&NM$pn<~&rYG`<dkSU8GS<k#+@lw#?X_HVkPJ)qk29(nr>2khwC+t9WC}{v);!;&JJ+Mav^pcx^;|nQyY~uU<xqJ$}0zKJ;PX@(92>ZStVGJf8Pd7ZBcw_16Fs+i;&38zXrS#n9;OU%$BELIpUc94nJ$aq?9$qNQmsc6#vf|F!ky(>0|Sm^z(8s-T5?Uz`ytQ=Qi{hL<ZOQbK8@KqRk&!6q(T5UabDL8Qge;d50y|QG}V9)}VrtNTx@uG88HqPQPGPndNG++K<g6ydSux{Hho4a;a^O+9{g-!x@r+rR|FBezOoS2aMmddic9knjH$vcs21J8X@@4-<xA62jpWT0R`RQbU@c0J@*_YmY$pA8{?k#AW5njR0*UAlN*)&g+x_Y{vq_UBsc#Od#v$74tUPSB75Y<2<X?b#@#v~u(&$=M;wLjO`sas+(CLf;5Rmlyod2b{29MlW43sZ$PFM}iS3W4iz46%p(J58^RX+r5vlS4+qXE_qC4wHDp>Ffp09@Ju|7bPWhp?+4-4N21q-|*m+wRZ7B-pU`@;*L9+?HsP<C~$IwY~csarv^oprD7ds0F7z~aPOl$nn}666V#Ke4WMvml9h@IujLOqHt8Wy#u8%`Q$Lw8^T6J_C~{&cYJ5tmg>@rMEv)uCwV?hFsoK;!a=@^2I{>O;6I3xPHLHdT4LK8w0`y0EY=2(g$o?qtNKTgXF~V<t;?YRMRl25I91kD}rY@dgsc4_d?N`wYN&{kwOJobniR#cm)HvvS*s~x%Uh;)NB&gWNTDLVXj#nhVlJzL;#e8=Ll?5S(-e?*HV@cgn{0`0y~rym6Q93%GkC$7JEGrLCgZgb(D@YE<th{QG#{j-qP71G19;j^JYTZXl-%|uA)bBQ3T#;m8Z^H5<2!zSBJJjEhY8HsK+8J_UBoTjyz)zoKS<v25AcZDZ}{(M(Jg~RU9>Zm21D_J}l`te5ws!J6TK?E}s+V!(^Lo-<B30Do3Wg8A?ki-5XJQ0vZd==u7{XK|{ZK7X1@la2Yk%YN4Y)!%md&^m?KJ_-X?b9t_S<L~-36R{0mJ)>iS^`L0th8I|W~B-nZn{lp-%Ns%MzI&5kxhRktW(q&Zyn1y%&7_Os!=7mxaf_CtRqGjr$aMq*kR8>7iixQ@7ZvrExf_RVDVy3Bm8E^?hp|IH1D;ye3Iap2OzaIIU*BxH9f&u5QHK&R`8{{ZAL6tK`D6Jj_N;ogjciTl?-u0;pyGFbiSrx!+A<YA}z|DMk;2a_&!XSJr>C<dfkRhF1k+*z|5Wk5oeqwhOs9pUgOxEKC1HCNQ)d^c6j={3e6;FW%<8NvZdz-FsA@G8|p+r^q1FIE0SxThsmYjM^#2DG6udh6u>nr!)IH~&+{vet1#ft+Oxw#O^aLZjZ^0EmHrrp&;KvyR8KDv#KeGJP8T{8$U4bMt3djStTU`08FC>$|&40tDucY`ZvMm(kvhKhjX7Y)E`VusIZM)s%7Y=aX628M?GUypLQ#XM9@17P($RE=vrvB-vh3Py7e0bV2y9M}gZNc*E=n@mtY*52fNV21(LLy@6eV%^akBR3O6$I+Qq7%j9=`M?z&xhiRSyA+3{$AMSPIZF|n$3jQoD!Nw|sxmjJKdq<)>T~AB^?q$BE7wE4!;+ArED|8W*lUVv;PAiNJGQ1WdZHM~yEL_?HoXua$GWKDhJJ|1HC9_qOFbfnbvsWTmXHuN24a$dh{gv<r#}U%XFYi1>@?rTF@kmrEhxKP<T)Jhk*><?w7W~e2x+qpW8|U>-tHZQw+^uwg+fF<NwM?{!0C}Z6_}`COQ^w^nw#E(<l=8V0NiaM%6eXBYoqP^_2!u0RDuo6mloptcUb!A&1l&lq1(o~*NUuGmxT~*Hw4-*i%f|1%7%U02ghXx3+qs&c=1&m)I_LW{K(~hY07|bKa5K=vS6p2=ckJ^DL^3%F}wpE=c(cgKU2;Ikn8p4!-!uLaMtuqP;b1FoDd1>E2fab#qH9OZ}Z%o|L6|tA#n%RMLrcv!>Km4!NLtA43dZW#or*#04{wLVtb<hWZdb*TE&c+u@P^k;N1|;t=@*h8P+{<NCu>sG;ju#K(yT>(>yy#ljIbsF;6~YLq2ue^2!!Xyay9qWq|U>?&DlLPI8_q%^)qLAjt?KF^t_4AB5xPAeKy9hX?<F_z}ethD<r<)iva((WyY_O)6DGk5RUG8mICRAhW#!2VFv^-<;GH%sI(Ecp(4r1D);~>XksA46JG@_eqq=7;`YB%t0eYN&tGVTw$-YPPHR3@|UHDKv1nvz;PQ+HWv&s!CQ(^_xj4%rL`YIq0nm$ta>)sf@sKD9?*(5h~RVvt6@=z0~Os((g`k)Atw9edU|Rzo_#qIYYw?Vfm+%ME77X0@#qQ2!(~cwmotyx_^BvgmiBU)IUvffyyj~%I-n=QfRTRSs*ihp&Hb<hlTC^Xr5Ii2wZ{QrZNFmhS;Z|{lH8oIukBaxBhHrLAn&7#4UL;3#M&O$EKx}}6W^g*3mc+-ytV0&Ec6lh_xh9euiCGmsWfF~5$>qU{#E_T=~exf0rF^YKzInsd9-V8k8@f-D(<Z!>rutnPVtRR<TBKNq`w*vpl?7tZpVWG3Gyyf0=!v-vd3iAvLWUf=>(_8<e<?WHoxo}u}6Pa@hTJ`^g2ARJ@I%q;!(9t<c%dtt-=M6)zto|#FA3*+HvY9u-*0awm43GiWYsGnoKAR2WpctUY@u*u!kWFMz>n!^l2ii!W(iU-Qtu*F@b@W-ge6L8_`rIpM6(hzJoWBK;n=?52~Ri4caC}W4r|fgAiZv5^^EqOVyprksVj0X7f4c`CvFUt76^)2txcKm0CHjO21+@$|(sfp`B#Md*+2E)%fPSH<`%#P;vH!>o`5;5tj^X1jg!KV+EA`j~8~d{5+j9u?AwhF1YtU<`S3dV)Jo8Bpz`L6-*L4+N^KxtuXE@nrC#kjcQz{zT;t4yWD<UfqVMK>h+`!u*8@CbDR7`-)WPXYTf}_f=llNxJERlWsk#YD0To)<o3Pf$nc6tY0E2z(kTzi*N#I5f*1SMU0gRnrS=;~W^P!8fUuGy;ZJe;nfxot#uC!GeAWt-@bg9n4Fjh8OB4qOr21qIh4d9~S^g};Ay@Qo1(2?;q8NIx(KiV7lP`zf(5~vZ_!{#1DMH(Zy$S}b30#UHU;rgJ?EN@MwDF@4veNIz?FgSVb|qL>KaR_it-@Lt;|V<aa7(DzvDU~*Fn)5@h6nYgt*O<=|2sg%#c@Acg2AMwRCm_fEEd+CQdvAq_W#!Lu{nUzZb@>3ZveV!bgUG1VvemezU%KVCwa5n7;$^V0T)%%BYotsaqLDJ7e@OPv}T*lhqm$ccY$^Zvjw*^doPnn#`$EIUK-xZ#hbx<r8%$7!=IzjZ@kDH1AvMf7Tkb-)_}9h??PkUvye7Rl|5I3v3HE=@MCD+4oS*C8<k(21W-vo4u8Tg(*w$UV6Un_E=n#bB8&766xBG&RDnGPT=ttD8~yD9jtHLYL9{WFd+t`<-$HI_f$yN$JlEjL69iUZXN4QTT+~7dPm%ns=G8~MWE__IKsz4nxkw;IV-+@d4lTMv;`Qhs;{R_7U)T+iV7ije3Yu=K|5ty|1mNN4L#?BY8Qj0<kY^M({4N3~Gd`YLkB2f|L!zl#Fp`61T2mzw7|xA%Z0cTsCB#-B2atx#9U=1%D;v=G$$^p*mBaM@gS@1#f``!=4AoSt;QMWUo_e=lW!rfxBy<!jZ-H!#rAnWasq{ry{tL0g`;6WFHg$_vnJpza0nKiEY4zbddsgwc1;A}?z}xl!^DTFWw7~49c0b}LCbzVbpWSq8YCBeynNUQs=H7ri$<1k+K`<B)JL)IcaS6WIW90@Bh!bn@EXyUNxAb@4q+3^9jx%BV5mmrpB>-SU(0MG+cRf3ea|MH)lB;YrK}SEGR$)c)l%VlOrsd)pKSDVc2<}6lQs31{hv@ju<r8NzB(jP${4y;4GpjoLSsWeMu<3zP^5+A9H4@_s)(ZAB>rYQFz^ZMSw$CfT92D6vz7$O(M&(-YVdeELkIW^f$KgPbPIb$@EF@n!?3uq}NFt)mw+v~d6uoG2_QFHKJ@5*^n@lcAZQLE6xgf`EA+~Uvq9LXl3rzEMN)#Z#7Xbq{Q`}csl|&v=9(mNuRCC|>DHt276c<!+m|~RX6cK0uw?Ceb0tI?g61tJgnO~fjt(y>#(eFa(ub;7+iYieqiE3g|fx7(3vnHTV;Co-?{6TTjl|ix8b(Bj5ChCqT)Y4~~>F3L-MzRK>_UOw&J0jyK?cSuG4U^tPuX4GtwF;U!bVaGs`>&o^pw(C07Xq|Tvm+O9pC1I!b^cYn^*3RlDjOf8?9_I>B8ujj3*oEZ8T78-456=R+szQOMP*K8KmSu85HN(}qO1khS}r0%-7$Z>q*B*-iGRvcO;%~<lTw(*1k9+(l78VPJfI|H^POhVw?sylgzW$UelrO&EWJd0aygiAy)NDXEt1DXGjKOm#S+UqOI)+IUa?<+c0G?SEogYb6$)Ri!Z<UFedq>4eeT#6w5m_Bl5|k-DGXU(8Cc1BgRFT6$3r*g8K0!O$gtZr>_M6b=R~8(xT5s3$Sfyrg6NjEh-WgL$7-Q`gfn)`=?$Zx>bqr9JhL8)e&IwF%NQ_lTLKy%2<M>b!4in>r9vWVV_A09A5Mv+Jb?lc=;Q&W(8Hj$WtSOE$Qic9vTf&}<OIwU!<yCO5QqGpLWCW-ne9F#aixpW?5P*cXBev-3O|bVu(|ajm09Y`RH<(Xp^NlK=%Gc(+xA3Dz9r2(=?_U$>5ZPGupOde$V>7R$PlhA3|Y<B{`lttci*L8mmXw7>e{<cnRSSd3on0#3Z6w|Zp9g6a2KxtQo?<JhKJ-zHJlS_L}3jQHcO&dSdF0&!rx<{TS1sTi)D=+*2Ltfr*X5W83MAg;bJ<UD|(}Q|4ke{AtnW9&1>?M2?AdIx1H{xUvuTKkup~{1(aP^FqAThg#D)d$gx&wx+q=Te|~v>kT*-!|B2umr7N+9cT(tMGqIm?8yg{KQZJSrt>v*<*SIIBz!rr*NAdZADpQt)W%CX2iR$9MEz(XikTXP9)z>Lj^M2^AH3c18@fb>J)}EG|**2sRIocS!DDF-~4uAafgrF+m{QtC|HNM_DTDvpyJdwrzQuB&j0Tgp*E)3%-QY~IeH0li5WI&Qk3<CxU5E@(0rx5H;JrJn_b-cgU4GL?_KVh2n|Kk_BqQRQ=yPuf6Y`#~F`Eyr;-d&Av9-W`o*h2>=d6B0$lwf<Jcc`1E$oCn9Da#Y6F6l^1YrmGa8ByKJY9qabEK~5<Ls3bwm??Q$yz5+clQn}I;Z1REo=f<jkE%5GT+4p>YTu-fZ9WFW^8lwX_QtHW&+%-I8e+WEEy#(o(W#a>R(v)M?lA!%M*I}_TE8F){am;YYwYypKzJNuLkq<I01^@1+bJ|!y30c?!>-@2ghteLK!a+Dj{U`s0;NcVdKQ;DGhn>B+sjAK5Toy4ho^k3FCH8j33Sj>$%5|H$nK`!ZY?TH;#)yoIpH4U5a-+o=b@{5%;)f|@V!}Rg=K|ufzYZgLvaZKO@XDF2*t3*=R_*(HW6N@{!Q8t|8h7FjSS17KJr~fG}@UElv+pP34H&f2CUbIgel{PUimpc!wTq5Vxm`ut`DvQZU(T(B#6)pOHdHRb6DruiCQsGJGOMi>fSz^586k4e^-Yqboh~!5@J=<w+z>bh?Z3VH84Q_BawWvG?(M5$63J1J*#>mHQpoqK#ZU#4~Au^`JzAB7}1nk$*e=;s0VrCWEhkZ9X1UU(MH016{;U)25&44h&c9lMNvXlg85lUCrI(Q2HUbHZ8J&HrJBQroGL>cW||O}(YfKB$(r5&t*cgxbSuGm<48jvz|<d|d?6!9kIaBaf`vohsxu)6{w%-f7gMFz0Z}`pw^ePU)TtQZuS*_XQUVHDQl@U^t0DFyw>}dz5I;gI!rtIm%7lcs{#Kq{RrsiK$KvHn-VCccy(WJejr&VRiCQO^bAaj3#M(ox2i$<nOLm%P-@8+XA3mxX!vT5%2LRq>pf6K^0w2>SSh~+FAbQ_$F*NW~h=}Tm;&u@*0ra|=G;+<JYzCSKpk4%)6fj~F*P5nEe-fYp^aX(&VDM^({Xe`MQd#}g*|;L@W8Ugh-k&1U`)YL&p@Nhv4Q4aq78EDcV8!Z<nc9DX{Ezcu?slib$x^&U$cp_67h6-+=(9SH8eKEBPN~>Bh**(elSvZYS75=aW(s!0KX{a0!r0a5vl}Q8LFTpLxcva-3Tq}T%o<L5O}x<}<o4QA334Dax*0$rDcHmnJ@%GV0Bihg&g}=Cq)s~$Il-FMU`9-Iza<y1F&HSsIOklbHgG$_nN+AT3nHb7nfjxDjyV{5obht>HqgxZ6k0pN?L-BrF>`M_84p)YW?h)~$rK(ABhni~xLrOT@{tP<Ax6e(AoyY!=AFM$%hs58bTS&c?9oWt(5ciLNrQ4dj|{WOhmN291uFKFN)78#bk+Nnlc9dbB=E!;9kIioQfSYt3r|XYu7~<6uEbBbU4$<u2%CTds9q$<Dh4OJ4&>b(|I3)Hm_G8-l@vmhlZ+DECK?2@L$wLP!)-M%CRLYC)<Xk8uVZfe*&Zw8<0lzPT&S~ZqB}JEaMr=g0-SI9Ie5uLWqj5n9$B_NiP_#4zay(V?&v7*$j$_RV3YNn7cJwS-wm`{h7(V+y@+OyB?<)~3F0$Ge?T}<U*rSKYD2cVFladd&Jv)?frK!hZlM#lKOe%6DcOFu{*vl{An({U6wduS%!)3C7@@&`vNc(uJ=0~9m-4jl#+6|v*$1FINOYBSiAoQE(!iq7Sb;K}7=-{%no|nck#yYL{Dy0@uoE`;816hN>|0<UNA>0n>d*3hL?AEPnWm$H!b?BR!tb`LJb}Qu`=Et0{}@2!&SorUS1j3pj?;<Pep9Wa(Hge!bm9{5FEZcoec|uGeK)Nm?1&T{9&o{;dX#*IpD`vCdd!k*NMDI1_hiFal#P6GzDPbUQ$@aXz~p+CT<YB=-y`}HVT64U1S%aL>N}eVNk_h6;vD%lm@2^^y@m?sK^POwl2HJg=e9G-%5W8KL%IKYdD24|c$X9~aJfN2O5zFXVWD)%a6AVU{u^;U+CtyQyUC^tLPZ*=HsKP(trL#KQ*)7e3zhO%Xz}hV!Ds;Khh{482;u{UGSlsPb~^ONtlG#X(lTtMOR4X37c@QE=QOSSx*EMMIsLeOD1NCDvD%OztUO2RD*7x-))5b^8#mHNC5sVqL0wU<4|%M7eL!?aT1(OR*{OZirj!B@g|doQb5JFFu5MrxoLdHJMBLr^WodqX2{8^1hze<WH)%}%6%`1=I+3Q?skFB=o(iRmEID-8*~hC@Tt+Vr&4>j)AB_CtxYe+@p9w&QPfdGsRgkp7vbF}-%)WY>#`iXYkGRHxqUXW+zB}KaLB_`+QT#Nt<B#V`!#(&-&0pDjB(xQM50Y~ty_EG$8^T$40IAKbM<qWuXGW+D?0eARdsd<%OCe?Ao(+v4p)e4>@%@`6!Dz9QGpF56Z_ENHFDX@#G{pjyxY-K+VKmA7^JiI@WJfVJ_Vi252Jme6SJi-g;IhhcVvM7XDvEwt7FvQ$)pk?@JI(>4Og_wuKoA#OwH(u1W<JUU_NJO_tU)HU`|hZgz|OOW6M@UorSxq~jybNl<~`#eX0N;ihfmgZn@}G6mjm=p=3P?ZNB~eKD46MaLUkNhlGCQN#Y;hX`);+Wsw!ONF$Gr4ClUjuDu3QO!9C`=B`RMMF&V=>x(G3r`)fIyX)49}Y)HFe5$Ef91+8z2c#=pYptu_5-G1+b7$QS!yjjqs`lWHtQejk6(q?Cx6>-+7R(9Og4JxKiN;h;r1_(J&We$FLb<sW_V2HLA@HcQuI_v>9Anf^s)y*e>q5%)Es0jR4qva)+KWgO3hF#3fXikBboQI&ecNt^AzcQy}@p7c;#633XAF#Su2BSs;Z40L^6(v0Fd<aIq=}y63F4>Q_C*u&BizVOA|8<w#lMh>=VYApSxl51WRq6n5%kZ#0P^!;ESM@EJdmK`l>5?_8a%Wch3+F6?7w(}V#DP#mM}NsSeB&Ac5`WkC+3}f>iTyqRin&GL!fq~@5tH5?w{)gD>4v8p+$0EteH+6QC+rR_DZyp`f`y+s8D(Aim!C!ol3G}{yZXU`33#7^NR6`@bS#xX7;C;Aqkic>jPp;;U@~}!F{e!5@*wC&sU>XMTQmfln=;AlLyeVwhnIM{&D4Fy82F@vpll4?j6O!&-}**CU9CBp?faona4q@hYb^QS6yii|vVU7xxUP>INt#{+kl1zoWYsS-nLV_J)st8V%V;bpw$7g(UbC1{l14QVaE-erO!w$W{u@#W7AT;*>MXsjjt4270(Y4V_*AH}Fmb?R;SWs#-pxMafSLE9tjLZh&_&rOEWN+l?4n)}LAi4=0V~ZEZFP@2X4iAi>U9c`ghGXi&fIew+1iI~G3?p9ExflEZ67cCyoM|F6<x(4+W^${GM()wHk~*ZAwB-8Hu){1yeal9m_DLh*?F4uM*ateh~fC!L42AvBxIv4hZqbdxA??ckueZYD0sSqjfcA|<_hC6knqdYQ6%G6V8LZya@v^v(N=v&OhBk=j<#1cge4cMCOV{Xq~1v4wtDn`5qZh#JH_Xgz%lh46_${psH+hd*uQ2-uW=8>!92a+BG1bk^Oqlgvoae}s9n7_&kiHVB9;-&1ZZJT+{|?{vaZyE2r*vL>NQhbBl>Q^@&kU<kMX>iHFRL>iFqQ&F;>cJoo#U{P@nk%PFv%H#8Y0te-40aw}Et`@8C^%Gj57E$TgSC=2LJfC2?6=baBE4*1m}v+{{UCO+s;16;`oT31fp&WB|7sq$Zt2A7cL0VU78o*L<y-G`m!;T&@O3%QzM14WS58ke>C|M&}-Ok6^&d-W(_+I+XhAlu5c)siGu9dJJ3fMG^u(=!exTB;wo9{;4YWHvF_{#-Zrbm?1q53Pl;AouaP$lT=g5e{vAP3bdvI%j#A`bm5^T5cMY`U%ce#RYYZrZ1IYe=YOe7N(?Yb48U<xh2)4cD*}}CICAq(G;kM~tn@(~yl5$Vjsskb(1BB^hq;z+c_7-++=1_09QMDfPIPy4rDKIEpqm0*o!Dx^AkoPhfh%dWc_`GWBE#|(PO_f>50N-eR)FGli9Z6T)Q>!wHzAT2{TWFF4_usWgLtC2<Ov=cda?yhF{9byx~3;Me*#g!n%Sb4DRWMmoP`R2ty>Sa#T3rySV13bF2YJ3if1b6LOOTbolpoOn_3hyeJ>GHNX}tE$ZSCu3aRCra<*r;%jM`w6nj4nv)@S>j}=uSK*TZ6;i*`GxsRCH;0FV~V@@Y;xvp<mEsuZc%eW$MexL0J?rkRt>vRi9PwpLhjo$=Ah1u_qaFK!8H&eTJEG$k$LkG;KYFWo1bxf-jFCQKN=vri82Fw_k(J`?5ms+>WU*NV)-%^Lgq_GskDI6D<v|&fl+rgaU5%6M(dLC9kiLxwgr-R1`TZ>MEy9HnT0kN#F(`J1Q#Vv}Lp?Hu^sa^Ub6Rf`8fES|fRbMmicOfcL^|hW<-ieOklZxM$KPM@b0;ouF=^eu%L4?VS8`*2ZL4m0usqF-5b9l99DO1Bwf$(N5%-V^)gF7DuBcU6zBmRM;6gBbu=h(-(*q1RLSIrBZWml>UZ^mb%i`A4~Dnp7*uQG9I)CQct_^;2x!~B&37suboh92tJ$gLb=3{fjbbG4rSr`nMLTdcJ5_;to(y9V-mZ^{WiM5%?$ren+h{Aa}-AYVxWfJfax=|n~RIorIfsIFM3j;WHNV2QyoS&ZxFe4VG7wO%nrx$%?Q@;C>WGr3u_<X*ts8*h28+b2eMd<h^b#y4vh3)%Sr<_mAF<GGcveMZd2KL7b54Zi25Phqn->Qs(1mUu^2CdslcKboyG>lw4`^1EFw+tYbZ6014BZKx9S&^eZHmzDmX>l^UokEhZ&v08#PXsu^xM3V|-qoCJ=C!opU4#2I^Vl(cZqTl$+wh##1sfP69E8%%<30EAa0_DYDi0ixog&!vSz*@?ivYI2eO&6KdK}oPxL%SoCq{XVh;e!0wSrXB}y6})C-*yU120~0|AV5<@Km(4ho{)EojI^8xV<Nczx`%qy{f&Ye`wY8!V`PlXTCH9hgfiMhgEvAXA`oEae~D6O1$d6~ko(x{(oA4_=US&7K2{i)L0S6md1JjjetKK9J{}Mb0(gksY$#h25W5j!g>{Jbl@tvEb(ztL9H)5~W4*ZyA+%CP)g@l6{(J~Il4^DHRS(J8SU)3daxCY1-!a0V0DdNnnERZUnUxUduU7nCdX^Ml9ekC3iB|)_xfg|)IxqP9h5~IGGEB7P<_q{Qy(VylEBz|l7ceuE|BoPApTLEY9X4cTXoiN-UmB8dZVy>}UYLrts+q|PzWCY=<h-zO1Y<<TX+RC!V%^0K+s>Ae2oG7=m>_=Krgrksey=zH(8yNZ{9-3O*Y-D*5Bw=tm`E@@;TjDpp^zU-!~hpI`{76otOjEuDf{0<)esFY8`WgX@<k|TAi!_}{D)s3(Qtk{z}`*8R=;(qoQDTH=)@sw&Z3{WF{D!BDi3-U^AZA8C2|Z{dOT!f505(F+od)e0k(EPnT1<Ik^{op=0*^UPVn#(xCJvROF4}+xA*JeLjLOamO6eq=JfW3nq2#3qpC(YBoZy}`|BYRnATwHyHcdMc>Od6?rKatFh6^iuYB~3Ve?~<{K~~xopp05unlVJ#Yr~ZXchiD#^r=$(zN*L<h-HRhcR&0GtaY5Rw$b+nsq1ZEs31#Ns>jjNEe#QGY_P(sp9?S30i+(rVkOQ7GX(U_|mf}%oG|1DYvwpW;U>U4e&t%;oKrcY9t{%TV0TD^x&XDym{6<xG~C8!DI5^6{($ax{fbpk!z_RUP^y<iLo?lO26Vuja4a59ffakc6GQFe-+PV>b{v-ugk1S*Z|6>kcdwQz~@1tP=uY-u!B~Om<UL%*<@=3>L(%eNqU_;M$y#yUYavk;cWS)Mpk80S!fnUPoB@Vm)jVQqfgf&fVpu_&6Bo>8fk6099A@|@gK(UET1W40}2P>t;_g+$-i;{fDz1ou|?FRYgTWdZo`UD2V(<J25YctN*33mp#dg(ZdGkj{FV76T*ui3scm*qp#lDR38|Tm@6a1l&X9tt2kH}7yM~KAw327=0A#38n+|OeH}DfJ**3&8|ARNA^=z&9*AX7666EIcS%Ig$!BY6;-(V^Kn;p`sE$VqQJ01Q-sO&Qva+%CDGSfc&&W!$q97VGpp8huv0TWvg-!Ry`zLC)~CN*#}f4Q+qkHHu`ZdVvBRFuxUHBUXuHw?#}!*E4yOd{UUq8Pe1!c**g5jRJ5<tSb}tynFla$0i1FaG(Zu|(2igeoL4LBBX&0vQVX#YHE=(>EFW_*-aR|0toX3$*K;>prfurW*LBXq4*L#KEip3zTA-R=E`NsP{eh!zn46gmPU4m4oMz!O-dnXKIpT<Xx+dm4p0+%lQ~QKot485@GOS>AJ>oM=W_*M#BB6euI=T)`=n&-=!m+tg$ZnJ_PchcFXy}Bg~iL5&Ozcu4g4@YDYdE(^HmQ@_&k0Tk}WtRh5>%XpKJEn~#Hrb%e>(Z>1E%N!uD1;|X*wI#2070nmd#vH&+scWXT>HH^IcpcGuJq@}*c{9r;5PTeBeiK^t*`_2HGp@pgxkQr|3YjhwNz~(QpLRxii5Q?0sXKalG(C><$F%eEfjT(76EMEp>liP#pdLct85HS@~J;jz61<rz%!3v^%pVaax)QHv;dThnzAEFdDf{wimQC}J&J9g<%z3&J0@3#Z5#MBMWH~He8g;iB?qIuF2(!r!KR$OEiYijU4!rMiPH$PC5e2ES;Q#IZ23Wq3AVPwJ%ssd$iHUTXXLdKMyF9u#I|MqM`8pLy!Dz99&`Yp2;A`V1=XlF?9fUK&x8d=+m=5*eW`l7uG_FP?6>X6JC&4Q3RGe#WB%_-<$0BF!wo18!Q9UL@HYree)8OO{5KZB<sLhF_iz#<Xx-cp}o>&MP#8w*k8UcZOfVf0(5Zb0EC9yt(nC?#(ldJJgCHWxT*4mbzBoURm3@K_Iu{)qr<De#<)TM%%AiK<`ERr#imgIXW89BA}#Ov!|wa7)Jk%CV2jE3OZqA)SBpaw2fJ8X?#z`QnjgmIS{Ni={?lv%*HZ=={C@79lt_$|k_hEV*rcG><%)JzxdWq9>jixzD1g7HGxY)EkEH{6AFgqDc9KtWo?LwgIc~*05AIf;o3dK1Q;=%FqX4I-b3CRY?4<3f!m{Z$!?7vi*Buz$4XcP)5Imx_}F%FIBf&%9C3nhhnQO>214P3V3bwT>FS#P&#`ALpaSfno)@rESt4@c|?sE_X$gV4Wke0Gm9f(5@5U9VwqpiMMpTFs+RyhcZyHkN8^fRIHRFExz=GNAMBg?e>QpyK^ox1F^AD&2_3>Z*VY`YjF<Mp$CtAxVk?nZ+KZ#H07+0McI|XKu`*H4A*ulEj`zu%2nd3PSB=MjwW~~)m*>AgW2pZKxi?14dZK(@9$<ySdbf#@UwH|QN-}(TygT;#<e%}x`7`*lWx5l{YmB>r#PN1^`RKh<^p*W;JB3#Fokm5k$Ru^PRaPx|G8qz*7D4{JoZ)<jXHI|iD0t9iN7Ytt9@Rea4ft@F73~tr0L^?`(GNkiN4<~d9KPT34<Po+<c^4<J%b`GXt-}_dn}T$<AqxkSw(z#Hy@~7yCTv<5H_GRN9bvV|Av9x0FBP%Hcwr0MKvHFqg&$Yo051-cy#)IIuzC1*~nrH)e>Zk6++3UphW8Kvhm#TqJv0|G5q18!?A#2PakrT6UWp|<!+ApV}ZIb2jLf4-76Bq6lK%JIv}?Ml3dM;BMlyJ=L&Fa<qU;aKtq?Tb|twFs;<<fWkrZrJoz-R7*jF8gZQ~X3WzGOGg)WoOf38flHR#HAB(OI-t0&R+(#H9rz0(ZIi#zDySjjzPk*BT$W?_ef|;C6Whhbb3FU^K=0Fy^T-^NEm^3<O%p_VVbW4E!5P+(xtOig3u<`OutUC;B9&kuJ`Wb;UR8jMJIvZZ-bm_OaGKu-SwpV3VNN?H_b}zIH1U3RymQQme&BV@rw&POp{NQ&coq+<}&Mf~<xhEY0=ul&PqwF1t{pJd1y4?cKz<cTJ`lJ<!V1R5Co~v{vPo2IsV0}BU`G<dMaT?7PTrZOcf|l>)Y5tOZ;$wRko<A(lgGmfgBzApsIAaH&d0}<WJE4SggrdRP?cie})M&A~h{T3>_o*P2|CPgb%2W7Bx3ckABHDls8&Qw)!GXJI+*HTt7IFm&Bf@caH@;(j@Kf1P%)O_a8JZZbWiXR;Fa(8%`M*`4dks<NV#HJE6^e#tg)~Py`MRlTIKahbo{Hnyu|;m4M+JfpB3*C#zB(bqVcR*Rf%Bzjk*<Px39V-4RXnI00%Tcax9b)~td9u{K#4<+;;2AH&Jqs*t;pcFbwn7qnURd9#^gY(s!Pur_j_(^nN~^n8a#XILUbyw1>Z)@f9R8(v8#G)VMl>$Gu%FiLDSZ&LRr}1L0j5->c}2Sfx|IKkC@8vx-N{L6m`tXu#|OLuSQk~B6sMSxEU=tgjKYzQLC*A1z+RKMm4Zh9{dVN9mt_ZV~EHf$Y%u9?fW~i0-Q!l4UIaP-Op5G(zA^6XG&U}og^({PhQUo;X#*s{eI?Yb!qg7ono~V_*1x09HB<vMQkMZpz(PcZhfUHpt)gLgS$kMIrewm<Rk0_f(jl4XsN%ueURn*4ylQe+0=3uXy(I%H)m+6$>7yr2uoa20DK^LA~ny}6E<Bjv;R&pw0!!c@H1(x0=cx9M%GA+p(;h`qfScKJ(r92wFO94VLx8%b3?L`?zcW5iEP#o5{!idx?9cGj3^O+SV9f~*$)qxn4gefESIetB?C;Ri5PXlRTv@Cg^VNhodh~>0-`!NDh5N!dg!SQrj#Y<FY9koFymwKV1Yp(7O`Sw7{`qs<q_?TY5PmFO&j0+odmjd<wHP1t;6<3AW4qY8_6#mY%-v}$=6-tR7eCxtssY`L7K4OblcMeh6tYY(SdlHy^XKEaA&5)?JcO#ZvsMZNIIyhH&mn;w%`=wJ3P&jo;>qJ$7h!O1Heo&KZ#~@#wNyVKyRn#Du}*{-D>UXgzi>vZEb5UQyu{R4dnX0amA<4jFcI~KU-Ln^lkU@j^75@aK{9RE^?bX*sq8p;+=%Yo~fmpX4`!x?T>)C>O~Gt%#@+bTyt|bF?;1(07%=4W)^mOz^u>2&s!dD-(g(a;m9CXgPMZLh?Td1cHx5UBO-x~Ao@dFyf){#5u{XsZ0NwMR8Hu$^OS7R?J4E0e=Q0*NL#DLAN!ThEA2=|Nxn_CpXP%a>|6YGNuci~<dQ!!jiKi%4_dYS$fN-YVR(Z9u*=*6F#S-f<d;=Q84^3+tZR(n;Gm?%Rz5Ec@YFl7mMlJs@@G>#3xIGgIy(|p;_`W`mKcWO`d+P28AQZ7V#D(E`w>XHTBT7MISedbi#<~oM=jVH#Z<(a{^&Rh9GCz`d7~>(Z`v?3Gc(m{Vlm8**=X|M{X%%c4>EWC%S&0gQzn@yy(PE*Pd5`L4+D_^m;jmpKj-%UgYY@Wos;1@_UMJIx7oUn&Sk{S?s4O{W&f4?>F;`{3=X~CWMto5b%#5BAMd*Jocf(OdHUP;j_wPeV`sr8SqfhlBV5_@y%SdtR>30weRUi}|0mQ3>9C2Cw23oNdu*c<y^*X9#)eG-Q+ppA)&Vt%M;B+{MgRN#kR4>vPufV0lIUuR#9G4O2oU-nA`b&$podv6p9ddCrsIzaX4I?@I*AF5LdIH9_)bC@?ff4;$nJnI`W>=n?(+^Svs;eiSP{$jCv~O;L;(~aWVIzN&vNO9zVa$=(I@_I`||eze9sk()b-(R+p%^YE;*r3mPVp&8#az(4HIq?&9h5^%oKM_X}C-FOV^%mf`-YQuCbhw9WW2+vF*HIyZw!C2Ao;X%21SMq$MF$-6{&oP|6faYL%qhHo9!0FjFoNQuD2Cl!Q@Ju%Y{hax2k3UX+pKD|oin?lK2QD+sD6UkxujrK)`EBE+Ci&d4{G7Lv6oVK`Mn)*5?$*30Q$V>PpxZYX1kQdXQlYS(mCl1k4*WS{#!x9-?d{Yp0^9{FF%3EH)K@^H}OOpg<Rs7fa)$Po#U1;h)TN#F!9UY=b)b}S2~pZTHBcE^ijqM~vsxWs>zN~L#A4W`|uCw(gmUCyL408TC@_Lx1M-f>^YekdQaOP9^QBW89PMZX&kZA3G2>74(e%|i=}WI_LAbp|wEk#U`4qM5|k0T&Wh>6?(xa^AwpuGt1S&kaD|W|q{20CliW=Kxdg#z{f2QD0fIOkW!G`sTRn86^dVxUAz^n>R^o!(b3377|Rw0+B>aQY43o`~eK8ttJq60NQ+#G=wfXh)ufeYyfbq^jSCl7j{GAq;c62?&)eG%tCWGXM=oN9Mgw8h-dg>#)^<LXFpJr8=bvpiMI!xYS+w)<_2tokt8qXy+LCB)k74qCwCz%6(^cIXy2Zy+T9MMPHcSOF&GI&Q)2-MCuHw~d;ec2n{Nb)`f|JrDo#_o(^#Kh?wE(?n&gA1407fN6AE@NTf|dI40!fS44ew<hY%1{`c`x;^2>{u=!4Aq>Zwn^aK)4W?Q;X(kJ_lANUioZnFJ7v`JD}kX@doThOrQXZefQo78dP;ZjXrB)Z-V_99Yd7MC24ZT8U>mSwoP1p$OnV2w+OT<#wILB1ea&OsTqgbyTB8niY!&PleW8kpAp!REp}~5g&@1?Yw^S;?u7=8xw6%qaV*I=uZCC7K|Z6{Ur?=GVnk2%DB-)Grq?JwCg}rz<L&<O>#<#Ki;(z7ZTHD5634hTrtG&$sjc)U(5eIl0L2vfeH%!D!(jg<N!?+^o5DSnRn3`kMMsIuWYBa28|02E?+uSRXQbNhBfo&MP@(YX;G+>`S%m@g@^IEfj6Ic3XOi(pPWL>%4*1JB^#r3MQsJgn^4-OEFU^q?d7k}(4jLvgpFj=0H*bQW6o=c5nu8=-wqD%(J>m;O2m@>w{JpUGS6mDnmU@fZmVsDKiHjl$)DQzp0J#wxk%gvcx;s2VHW#v=fiP*gJj`}!=~N*@L2!^QJUN5t;*~|8oez&>rw-Dsb7UH>H*R&^umlg6{ad9zWyo@t3sL<*~VsnNERRTYCKHm-vA;3AIL!5m9v7iH@HnKFWn^=07~0JRUtol1rJ8)N(l#$`t;C?cv6hDj{RNoE0DunZ&**5IQ~+6%?{}+9p{Mehg_S-{?KylI@}((lBowhTIQO#_=SzS0?K!S(d{j~H?4A0IFGb}C&2!s-rli)Yh|gD=4~O=I=u3>)M0PWs7K`I=c)4@&tfUzVWGazyshz6%5;ZdUyH+ZSlYYu_&^ZLR+kWBXo2A&+hwU;1<UQ~n%=gO;?H)^0gS*q?7Dyj*w~?wwWorpSiA1V$FKOthppze&}_sjorEIMnJoHr*#yk?2Xs)3p)kbt+p0i!f2i=NR{fdlIq;&=F?oZDCz;acU*5i}UV_~wBfob5Hd$Vn^OF0%U+Twn3AjJu__Es~%yR2U!+B?aq+okCoIdI>qmx9o>*7m|X)0*Lj9P8!>UZC1ZKin3>3N*ST5PjEk&8h}Wov(m_hL?M)7W`47eAe9z+69VYIwlX5Q}N;22ke}wJ1+P6I_eUP1Y3P3SIQl1fCq@<_p1c36S>ykba*ma>IXQ@i%hJrq<$1fm(~e3-&F+9a9U&A!LS8e9~7d0L{|c`TjMIHyjWv?k=hflew7>4nqp+Ll76I{l7z&ByzuWlqm=p${FE{UW3HGCZ`D$gxN~eBN`CDrLjcQnJt9NVw9n3Jk!xab!f&jr9E9&%L(j^V3J~G1p02V;PLcBGdDb}iKhIJc1^UW`>PHq&i+3b|M(2(O~LP`t-3^o<SN`Z#){7*b`$Z$d&IEwG_b9Pm<Ch6A7ixx7IGu@v>fdx^JJZbWO!*Foeke@4^+I8v<-juZx-$TQ;1u2L~nxIHLI_6Ry6s8_X6qL4LIjX!r+^ht6}ECUHlIBKcsCc>HF>C{(3}WeisF+P3F&9)1$DxOkctfUFeoh25Yr*BA*>={e%u!cZH$N??kg~B1So^z=IvzO33}?bBQPoGzm0T#sJ}>weZA%9q)0n4R}hZj0i&LUb)<sdj8OD!qcZHmF879FLi_D7W8XVK56*5Y+oBesPJbJ<QEnL&xOy%dY1(}cow6f4KSUt39F3@A(R@l>E-=~0=Xr0ZaCs&Y6#C^2vLp=K17Ke=Hv;-d=k)Tw<oWNEGN`g)2E*8Jb#a9zPK?j(5wzW7(yfa{2wqsM1yTRyMlW7$}HZShxUC{tH6ab+2$3BkY>%>UT}B7TSU}Mk%D;;;US{L7$zRIyx2~W<a~g1Q$aVb+<Em=X{;Jr1>{=}j?~PL3g8UT0=)boN1&ARn;L2ZPNd`A=8mf2r!tNv!}{dHd-R%A$9bdqX^<@w3Xk7lVxU&k(A?Lc7zM5(@kZ~{tkKq#sU)`$Eu$(irLVupAIE01#}pVGii)2{7L`ihSzQXb9HpGg)g4qyQk;~M?2q3*1lu=Y>o%CL?_9{(!DQ&|L`+OKT4@=86rC}Aqlp%XGRQs!{lT?t8HJXS)Avh7i04ofF;iL=`#GS6p2&gmF?$hi5yvT@%a#4MjdRLenso&wiKXa^)*&g1$|ZxAugqK9?ME=L25*eoKHE67Hd{s5^-y*V-hAp1tpW3FDe|9obw`hmYSyGRB>KA3v%=Mpv9Lr<Cq;SRCe&ICzDXktweHLvI?pyp_b*W|7n0RZH7I(72;M+&Y6YfZ<+#<BlC6J#gE(6Ps+JixMox{;PA5?NNnp`kA;siOLj#dcdQe*T_dO<*ND5Fwr;29|*~JV8IialKB#DI;tfMyEN!_9oVmTr9hlxSbBCV1nBdOt$OATOBb;BO3=asDGmCotNC<0&^l++Dk&z1IFxqQ?v7;wmiY3GpihE5j3SWElWTUfrcns1{Of~5JrZ-;?^L8nTIYf0}fjRtfDNniglakExa(2CNhr3xmvq6}DjY+Q4?W;nu5W{+C>G`IfxLjH0qV9{Y(&d+s;pQdJI$H5O6e_3n`FWq8*VoS<meX^;{@zV9p5dS?L=r~M#ve(oNKfipPlWxNt?FNxQMe?9QWC^=1doendg$o;XRh~tm>w>~)kJSVr9nZ;1yqTA6*2;tW;d!IXBq}oYV4rx%^|wN*-oy2@9r_WKOgboR1`2aceNP?@VL{R8(2;L{!R@QI2Dx$6Bzfj@^4a)cgiLK*_Zrm7vPKhu3DGI)zAT{7aG9X4o8<BjY=F(uzF4$1(#F^28(CA`)#$u5MX?)Ubr^hsb}hFH=#YJGovfluDhLb80bzTe4<<Kr6>U=JaL8NJ31?Rpp0<}CB`Hl&#()W-Xp#7N4ZsDv&4vie`?!6wYRl~_T`**h9tFcj3cH`V_kLhcT&<yGlZH!g!xfH$?dk1J);VEZop3tYEted=u&O(x1W*Y;K}(mCedcJh8D*z-j;hksE*}&k-B>~RDPJsrML%HT%WsbTF7dA0Q>^tg5sBl`;)<0*0T@bFG}o*oh*?!k#{Ln<Ij9f-WI*M_Cl%0Oa<7G01$E@n935;6D35KctxMNAw_eRwbl3rerv&6PTzF|rcEj?)Nqu}mrzp@NzdTKC+@@dZYn-PA@ZTpXSG*#U--wLo4A~Yg0G;-B8c)T1dU=?5vkS>lJP}A`LscZjnn!g1YI8qBwxSO1LKYOjwJT}wdp6_zL7tLQ=X+bh?b+Dn-IKtjCz|}#f@8-`39M-X^(;0=jkwY(216yr!w8Dp>9=u9boY6tM`)PU`E1<5M1X^7egtw0C3Xg6%BN!j%A%Gj1jPz3C>rQ&K^D3P{P<*5HGtxM%sTMUy{c(G7+=Mq?z8%>pNwHuq~g1L*mz^s?+)s=2*ojXqye`RsA435#73?IEVv*VH>^C_#d3|C+|N_iB7C*`_=uZFbrsRq<mB-_Iio|(mYz)+Qy(af^z4rNo~?~rwn8w7IKKuVZYBE^?!GvYs5M5LC`u)bsWDl|EQ%JtZ4Xl<6|4!d82UbRy`&T285+`1Uu+t7;e&^Kd}AKb=-NAyT$|}+)u8`>50ZE1<ZX-&p{KEjxc<HsGkiF^)lQGjgH{f9){!afX$$X3u5XMLGg%6`%31Xw$mlJU2lE>OOLa)k>z_3zKsc;MJx<sC2DAkH8zcJcz(Y#q#o41%NGIoC0#RZ4TX`)6<-uv+G&$Dgo)yxY28EpoKs@}yhnS1u65JJ_HTGk>|1&S$3UnT+*DWwr&O+s{=WDfDUW2$(%{I|->&D(kB-`7>+D!#R%eU`)3807nbgmp7iLDLL$q$E+?WG)A7wTi-2+lit0rWT)(16A=+u;>~#k#F`dP#K-H|XoTGy_b-l#Awp{vlT5(HQ)((NNWQ&RsU-B5H7}bI+}Def^!QH`$12eT+976=-Bo<kN;!@tpV(p}NY5iS?A1kfvqUR0NO+n=uH}-5J|ghco@{+GsU*;oVEGeUaIP6D^YGj^SFQ*;Vu`U&SQ1!9_wQC`8yJ5ED;VxN?Lj+({*kN&yRc+8dy{Q$7SMdPiZD$_W#&ap;bu&p%xBDDToslzzrjqE1%%Fr`FS%0TsOFm2@ffLGhVYMFBj|K%LJi9X{Z2IBFxA+hERnzwR}g9%dhKG>#>tjd0v-+2Au!iuG8g)BL=^7-RDpls*c9S6iuyXxS<*h9(Z<77K_ZURwho|GC99_!(mJMshPk}MhL4JeweG3Vr(jiq^ZQGwTr-ZjeY54q|ud8aoQCbg91<>LL3@+QD+QwZ0C3d|tj9fUv-sfH#;`GsQDDLze;Q^g?|c7ONR35Je8^xJh;5QICbdIFz6h~x89-@_52;nEO7HHJ4(fLgmady4por_x(pf^++#LK8);LytDO5dCIw6$yWxJ42JyK&DJdHc6WX!0J^ujkJ-7eJneO;kDvz1q}}gZO6w)Qc8r|9O-SLDm+l}glaoIv*b6|dY=*h6rppT0y)joOn0RjhrG6fHG!v0c3gjRRJS9QytT>t9gAvgXuoi&F3=Q5|Il<);jBwcu>ed^TzvCaHj&0COx_-hmJ3p*#-XXbKpRJw=kmzG+w0(#;Ho6i+@cpjT(SkQ3*|GTjXq(Kc!3b9S%64#!map(4c{s0_)Y9UXt`1L7F$->SrMSL2m_*mVY{!jc_<Hsci~V28j?N^b5J!)j3Q$m5~AMhg|Ve+wN;~*XJ=AptI1;8{|qH%-;LL#f-3JLvkn0PYgb96o7__EOYHKVhwa44ReBLFsjpL7=B*1Ohkz;B!Gqh45oJqrtTvcplN-zj&gi2;Kt>?hJ?^#>PRz90BmfNP>N1rpt3i^?KNIY@EL=v7+heoQI2O1`k$wR(h~rRJX-I*vwj1qhq*|t>$)}RDIx*BwVgCe;G%)hE5Dk=(iUq9yRm(on#$N3P`_sk4X7WWTQ?Orexr%pBRPGJ!Cr9L7%-<w>%mOC?;~yB;W)DN+kvphMh9hGDV8hq_>n;tgB}UgNl#_CqfT&-M7X3N`Ow;W$>e5wU%Qbrc;z0Ow!1P2gCTa<iF?7)Gs4~9E62lykDOsp(#nk3P3I$D&_1Sp#N}X@nwFe*Pke=(}jl4xbZP13gG3+7kGXUT#(6HE|1ONu=U77JHrU8cich2z2AjFf{l|uE$o*u{zV+emjA-dnqdD5TlKCP}YD<2InHM$Kl@Ls29gqpp~MJ;5Z0=o6&C^{gEI2{0(l5&y27y!T~M1%j`Y_K1K(_pbaF8XJC0ZW`-QQdp@y7~n&$&^w`ky^^^=M^Xt1b_j+egb#`g943ZM7jQ_L>y5po5%b?>dTwnnjKGr*+c1=UsZCgK~p<3^roBj(%8J7jUP!?QUydczKCk<`9u3-7qPOO7gn_ih0=TW@vWoVTbw;r%Q{oyks*U>j|^pwrAJ2Q)TH*Q*&-dOGFgYPrsh-TB5bE`Kt<6Wa3GQ#ZPdx0Gu0k^bNdn3^p>wNMS(j7fF9{=N5>++=^9)1uGix=W)Ba~<WSe{iwd~S>@f!wI30+SuxLWo3Td3Yw96F0zX|%S-~_$fq?>+lk9987RS?GBN%fbNVYH{^A9uLU3Y3d3NuTauU}cReNGp&HofkM!4ISzNdR#OWoVVH7G-jR58*cuYy>w?@?BGzFr9QU&%a9SnF2A{O<5)<jKwhnaQCfMXs#`=eD<DrPjF5}V!cdoskOnne8jOnr!NtYF2tkYsUO=9${^FS?ag@GGS(oXSI=Z)X^4#3EEgR5$++Z454JbzA){bKEo72qa5am77E`J&1b`P`%n7>lGx#z{p51Z-h&_L}s*FZJjvQb?XjDu+&lv+w#moEq2DD{}(F)$;;H6w#x(H(~Rb}&9HwC-KT%F8Z7qFckqO($n_yC$j#3HMUvayH5l@@#LVrnqNPt;=G8RULRN5OzS8d0<DB-MwXt%}(O3XyBw>CXSO%Zor9-isObC`ugM~whBo$3k(ZZZP%=3Vt<AjXrzh-<j>T{+UokKHVAU|)_2oCHKa~@cNK@GVIC|H91h;*#b^byf)*AQRt*h>o9f|2wCaN2^GROq1=aXfdd{qZ|5n(CpVAmpTYCkGa%IJqTgm%B+?c72lU+B)oFb<(zU@y8AD72%wzkMoD4Hon4|@5{$m%2NEHsGC#_&FOj9YHwhs*!r@$?f#{4BQ_J(_$Zed^kojG>OO@@@M2kb71cf3EElIpj3ed^n?-Q<K7LpmB|(cV{o<mp;b)tT#is{Fc3Ky8N1-m2fX>bFYuG1gWm|T^Q2jW8RPC`1-ti$A9fLe=B=(%XRrYFT;XxfHIx3u8%(0<|{&^(kOeyue5Cs8Il>dey+{6>X`jH3}^^%MBeM|ZXPvk+C4dbW!-G2j%~x#iL>E}OhS1v*;)gpOv?-~Kn{+$O=p50wB6j!<JL*OPkSzPEY+d&pId6WI;9)4i@r78?q-yX{W1cCC_*BHYNm}g4TQ=}*a<3u6zYJ&iLlObAeh7i1tc=2CE$^u2=`3dRHt<PAg8G;<@7F5Tzc4Zlbe+OKvD#c_9ZD<Gt-GPsjD05N09F0bR~t9*ZFzI3^(bOA<0D!a+&uYd-DyBlTWToJ6n)sb!O?9Ldx{xAtl(Y%Fis_`13f1tZb3lTGt*KE<T&BWa;skYs7i@ohU*?B*G&mB9ued9Ztj}4m(ss)i^RHlMW3J85<nPfpI1r3NRix&Icq>pPrGX4g~5`PKbPHl2^pz0y!FTI2;fvtD>o_2tITyOrzF?0tKbi!2pMc=jAkVC^kskiBLkpiq4%zUe&<d;4mqJ0m+6#FnA;AAUYtC#NKskdsmxFFSVI*YtXZI^P4K2Gnf0hQ^sZ8)ql1Q31FNNbm=epZ<afLjd+mmQk$Z2Wz0I#EE8RNhMi16x9fMHLqkI)u{rlHobOnqLD`$uaMw$|%2|XNwIlo+xGQmHpWC|Gy6KlSndwlq{-Qd67Ol(m%F7-@#gEy3=i|hcI2aI^uz)nxj+q2zUl%J|o~@u)GWl?AkSODpc$Qa(95ZV;W5;##vp-Y24C2D>Jp;NjhoBynMVf6wBFY=(>phYv3Sk#d&|RjqLHg=W-KuJPgfZru>8B)<Vf%>tbZfOSsE%gpKxGoQ$%|6h$V;bpL>Pf~*=^tkt0!Y+`k^MstjhbX^AUovJpW}Vz)(#l7mH+LqSQs7{~=Nz+vmX%$uzsIQD9~>&t|qwqsWlxavDNlTPIbQ{h7UQmyV@fXPh$&10IJUk6im{YMt)&?oO+z&CT6ULd=}}tNKtVkVC)Iw_Zol35r^JBzM#Frv2rG+~exrma-Ce>puUW=FmUop<j2WjVY(piu>N#08v~&4tgJpi;ap*E?l^9L22NCEEP(H1PK)qmL`OJ&^=Y~`<Re4O;cf2NQhvCgpLCeaL^e@1}xCBSR7?}xL8yJ(!jxDvRGJnXl!vTYGScqanuI`24H|D6wqh8R(IKyebbqcBqSb-whtF3i9}MsC+F1sc>42H#*eS3L%|`{Gao+prozg`!E#LnCqy!dBobPml)FH5>Eznl`Rg6d=}=|6$&dSeG|H78Q~t|dtul#zteK$Ns;sFzt5lxly4pk#Zs!numqyX0S51{DsF^uan&RxWN;vBY>KJc05*{2G$5CdJ+NMi&iQV(r)%RiimMH$XtM2p><P!vazq0Z_y-%CeZDU4yGQZ(zkO&VVVz*k{-hGGB>?Ddyw8&7sRQ-Z*SX6D`SY%AoQ??s$y58@mK+0IVpImCmR;{vXWs(9G6wpj2jst;G=paC=1`o$U<xs&3CXhG~E}91oAdpN@ffK+72L+XJDoTOJW5YvL97lOL3=p9*4unMH!tuDkjfrBFkBo+<LjXlY1k~C(69phZfB+T~64C(yC|l)cdgwdXUnEJCh@bcTXk%Td>ikIVpE@`N!3JUW*m$X`db0C<ues!pgVZT!({`@Ez3wd8KFpfVc%@U?dpFWY9cMO1XDX{o6y4|2e#Xo!WlFEJ=~P$9uGz`0sZ-S2c022~Tp2a4hQBw}G_rBRBzPi9Wj45b*<wHp4*R$;0RROsY^r{wn=&d(He@z9790o4=Dn72cWeG`V*&oviDZKKD9G<U=A@ilJ>8})s&`jT)-XvnV}Irh-?RSK=6_jumN;^@m?<0_WTWT}uhtBi<)T3YB0>t55hevhbEiy_i@GIA+DCd;TdFe5aHno^NgI^msY$R#z%>0WXJ<CMwyt5O-;nE1u5qKwN=f-Ns>fHAwPTyQT&s6rFr1~)L`5ybmJc<DTaucD)n6a!Nl>(rPtiuu6Z6rlRV-aCfz@==DjL<b8qG|gX$d$;TqY(qPF7&6z)ZkN)nG8HDYKJGal3#-&SfBeqKQ>;mb#qiX~@d%+1Z_W>*M6~eB7#g_w25<=W?7YG0MVf2MI9^ZpJ0&G5)}2tc_!liD@nv77Y{fL{PMjy%i~_#LArWrtW~M`Oltnt~Fh{dpl*?cs=LLbr<CKn>n{sZ&#8|3hLOqvu5wHT+Ig*GB~D@CbhMQ%5}ler#NMLmrXgDmn*I=SDdTu+_9BNEzvop%{}z0s*k;^PF26F-tu2MADv4njRT!Btn`(ve8v&<0uxaH6cCS1<l%roAQA;7)A#|?`2WJM<ccbCU6e3zq^h`C5h|U}LEHG(w(Tq#aEWye<88eC*XE1=-p`X%1A6`>F}$Y%wGdkZ&V${CAZi+<uzXrws#N47a{fVQ6BVaWE9QLPU0~bL8}Jz!Yy=!ybyBN6#^Lp=6#RSFS;eV3q0mLumd1ES;&Bf>h)rx*w4tIHE0s%eB?!g~VDGGhv3w(y=s?kL3&zU*X3#3-xvxtU_P>{%4H8BCb9oCe*NM)r`+iiG$AQu8Y(SDE;4^D*SmC*65c<cR8Pfo$Y0%#>OZY}B3I|++=!cFZwTW01Dvwjytt=Wh6I|Od`WKJ6<(+WUas#OB>rIKhV}4$VJdqnsad0QrZw8L(Z{zxN@qw&{!B%3p2B(9wklLd*rxkUE!&eV#tc%CcMtF%9%i?|;TEb2&fscucBx$)AV5~MWJ5VJ<?i@qN0_UZWn%27=%Ikx(p|bwjO&DPr9F6OFB$N9<Yz9?!{ms~1YNkSf=Tys(OhWJc7apXWrvJA<fImT={3{0Wz+9RC&2sT&>55FUsN4ci3oH0|`|BshxtPRBBaK_X7eKmUFC%&&YN+u?y{?6o#|KmJHb*a+<c(LytGpScG?;~6u~ko*8-a`TbA!&e=Fh9@nW?&x(15JYEXHr)Lps^SS<$wxHaJe8Q*X73!S9)Q)5n8$$%59+siPJERoS19APXxB)bn7$?y?o@$^ds!u)qx7ZM6-5L^&iCrcm2(mFQ&jV9~pSBx=_4%2u@ID1rOpY`Iv-E=cp}0yT=a2WKBA3(_kEC&+y7Dol)&NOz}-*|4hu(Ivnd@5?AI%T|1I3(g_ah1igZ)y5Djwk0{<^E8PfmY{C-gyA#RZ8z`puLS`DcfTPE^!41@x4Tnju!*kH0mcYa4EwEV6IJ@$kdVTHtef3&St~XzAE4VsDAPc!MXkvZwkD=h1B4!Ucmcd(2*A)kbbd3>F<9G(8x(qyI|JIz$XBpbbmI^`QbdaszW6BP%nu+Mizv$k7*PY{aX(bA>~Rn54U0P(625(Me>g!>-OPF{k!NXx4L4y=JSTo&FGd+ZxMegLF&IrC5cZ#=<t@3>-#^GoU8&adQEFhd!NKuSi`YisCsu7aWb9YSIj~T4%zD4a1v)LZ5LQ==bqNf`_NpH5OD6Don&GB;aiY!TCSU&P?lUg;GRZ7!QX$_4*%N|7ttsVmh>&w1!{_%Z$h|S(EUGc7!^EbJF}8+P+Ij)PN<@&+<4iIWiL7AfGW{a+x7;r(85QmCzt%1j@qD+U=P_TJFxu<;UAF@rHuA(C5AvS_7?vcWdLqGx5W;njj?J-3bKc-{Mr0stY>NAxVWr(lD>{zIEdH7s=ckm7X^pzaL<R`{aTwgYzMbMWs}dFxXo<B374%hIx;OKsOQac(WaqDWQ!!_%uS4rH%NK^JN}duk)17qU9`A3CelL4wL@~H*@ETgeBs@C;VQMKn4kx6?311K-<5lv&G{C#YPEMC5T#iiJu~wuy!R9BNjEsS%1c~7jLJ}l91GIX8{XS57?DCh+N{zj19ii`ToCztDIrZkzIi%_+L~CI#<bRZ)Z%A!RXgnX=H~9pYhOLT9zMNpM4i(|-eD?&i1ABwS-orw=_SRHwQj5Y$eJan)X_H9lx}4`Hib^Jq&~J)i!ZLxk4X<L@Du2I32on@aj^w}N7)M}0AO)R5=zPl2UB^2!$$GZp6>qHXeu{^YyP$B?n`L&-+AAJ}9>6nUmkzg>lV8I3%!LW9d#z<(#g^PtGz^h*k&I-U3ZAtHL09{v5d!TMD06rZ4BF+*VhkA>oR?>nFbM)}m}TmqW>lOJe8Gg^q?J*OE~w6gK)aT29%R_h_Y#7;tOf&%LjNe25S+?DAN8CNXr@DMmt@j6*IKT@%AciyrDF??5w}+9DaC4{EM=d*-fz~snTgPkBwM(SWTO<FgNEk5^=!0l_KEMS<r>bvOm>ZOtGY(%{+0x>W5Kux0;;<|P?Hn4`(H?~E4%lMc4HBr(Q5fhLXV?A_||}4DgVQ$I)NVqSBp6b-M5xygn&%;L1)3b{qJhryJbI*M3_<Q@(iES!D^=G<qomP92<CGHNktlc`MNODe%#(4h6fldd5M5=9LA%bKi)E&y)tS(8ru7Fwq-^6hUB0h{!3pu~Z?Q-XsM85Ax8Vt%wa5w0!1Y$8^_8V#~zBbT%)IA#G##G-GSKZt)P;*vhoSZ&}WY=@4!7#9=s&tRvKfow~3}5U`vM5mo?Y3sMMt^+u~XrlM+)$<`5QIGHMxb3RF;vq`h)$5&|v5sMu^1X)E~vB$&7ZX!(fy{COy8oMBcq%1K6T4_QrqQ=8yaDk=g>v;iHySD=0g|Eo-qCt8OdXW%9nY*dHjY^a?E>^8HH_Hyg%8uq%mgQzc3ek-N^*&=^xTt%aUkA-7x-xd#grNs?P2yZg2aC?NC;y=#j~T)lCz%6Ozx*J9)OoTg(u8J`F<$cTNTIKX73fhYB`^zo+KgX7xSq`EB$1<e9ASgKFa(V9Tbue{nS}2@yJQ3jq!At<T7EI9wjC=wRh8fuh*KTg{lG~1B-@0o48>$!rmO|I_49r>@qY*{z*)#A47wdKHI?792V}5!I}hlw4*qDB<QqhO%k&oXj69vhLZBl?Wg(z96=f90gz^+fj_Os@3Krt_P|H1dm?%9hJx3(W`)xx?rAOKE^u+ZS<K?H};DnDwNcg~hO@EUvrvGRKkTl?Y5Kdv)w&XyeMrJ6$dU&h3nA|uNFky0ZKRqMX-lUA_?MzQ6ydrYOHwR~9Z&i;f1YWiBqJZ-!&s{Q{^VL8H-n%;e^Q)<uG1mjnor|zgq>kgF)Dim4Yf7|KdIing`ic{gEd!z-WL`HoKbBOSL^RKVN>cqKTD!yH1_>&sn8zMZ3=p_&DkjMan{AXy(QHOa5S?%RKuwQ9-D)kvp=ck+cHz_bj9e>QfI<dG7B;u5FX5xyM!SCw3c?)<g#T{@nDi^dH8Kp*n}Ye210PP09*LxAF!`Rl{F`!0w|_bepC;j)i@q<!>=#*7{@kYbN&$v+tUzodoCcXYXTsk@73OiBj75PHLipa-xO(FI(;#dL@3zR9sR4W-Bi5^=huRSYzD9pdkrN`M%LQ;faOVBgW(N2oJ?%s5zua^}j~=`rP`98Fb-RH;nD9&o1|u|9I)LLxK<NEADn4HJ_usw5!GhR1fOy0D2~35&P-R001W82*&(eWhLxHOD2wx_|ewrN*=rcMzCn0VN|0H`j;L{W+I^h{o&lKLR(19_|tFGB&;kz(6L}H<KP%!z12`-FvYcW`D2b*sC^6Djl9&OX3hn97Dbyre{M04k}$N<rGk*P~IdN?WoK*m`$6Y#xJINpDJ#|&`AWv~jg*6bu%Q-NED%!y9DsA#E&B|3|OAdGa!F5n_iopC@9NP1XO4i^&>8oh|$z|Ddf_@}sxPdnA!0C5Ljwq;Wb!bpBG0ykD#B72!`S#jtI8JxFQw);n3C>R2@mmxwyqoNQLlbyzgE$KF~#m3fWgLV4`eT_X>=fA>80xE-J4!Ga`Z<%p6gnJ}BUsWcX*{r*a6<d%h`4M2K2S0Rere<&Bf0rBiNQUUBfpc5`pIXBH)dbw*GMMzgRp{7DU*RBt9KL!=qfz+}FUM|MO|V#;f2H0Jj5kGL&jQ`SLXrk9e+WE+)pcP;sK0q$_n-Q)BMo$@m?3@+U}&@TXPt3mmq-JLhe?Gk3@C?uZ?5!Zf(9>1B54dX)&LS;4Sn*KU=A8uGb3yW*fmj=PA=V~;CO0Geo3H^aIO6xgAFN-xtATFreH&`JjyuHGk}72_e^2Ow^!;6#PHR?E434dseRO<$*L)>qMflK59#okD@H~<E5LAoVUCk`=@3W+gkI=n53@x-R0jIBmDt$H-W(}IE*G1mU><>$ee&=SdC@v237{06be|wgWPt>?kCr9h&tz`8WF|n8(NBerJ#Asv#=7N(qT1RE!K9?3&&c3OKcOFV_!#q1WqeCH$_3+?V&S)(B6b<uWu6HVoC6<a)L&ri*e!PoeCKMdNM+pWy6r1e<I&?bU1GZac)daS7E~6aJL&9Vyydf@5!VovDL$ZC`MrSUDFH1mBIg4+<v^zo8y4aE2D=n}7DSlLNa}PZutA@%GWaLSvkp=LVB!$i^4HP;{gE~2q~<nI6Qds}pTpKxCWVLt`no|nBJ%KNIpV`(Plra~2m2f0Jb}P(Ly-_;`TGj&VDk6<hNsmF%tBjIPQRd;k3Gvj`){^CJcS$%wn>M-Kmd)TXYEpf_!-$utU&UHKz!<RNaZ6fh*5hL!WZ#j=2O@^&(4W*)dh32=ufa-cH9aK%H@lL9LUt!Z<zg;(0P^afjJTZDq%M>LMuX8iy%+eWwHK-?PNDPE#@=&7|CAgb{$-C2qgIpKhA8%uftko6}r9vJl3SF3QdQVA5=^R`k+Hx0^!~15jlG&gOT)3^mL|N8h3JW-@w-c?~7=qFf9Wg?g&y4BfhGR5xnCjy|o+YR~m8ExprHDrb}VP<ftiBz!kN$6+;L9Wn^=<^9H%VI65g`KLde#ZB8D1C469D?6<1d&^|vmC2GCHd(ts|EHq~fzsEyf_d?-mCa8+*wAH7p!}lY}PsQC|pL6vaNGw$am8Ki-ECx3E^35OshXG(xpH4lBTfhLoV`fi{*jttWrR?7oiJ4id=_J9`oPs$d?76qz=4spmEc|iox8KA!8@(w54n=keC3r=<jOQy|`7)TuLX1$RfFj%2GkH>xb=^Xn9%4dX#clif$tnPb>gb~8$Aj14Sf*Um#lh7e%{D}X1|=GqNB$PFcT!}EdB&MYE97J}Y-Y2jaQYx1)YZ8vARU7X?m#I0!0!CYS<K!o{y$gjt&=k9RH9HjPK*TVT=IQT?T?|a@jNLRAoGkE%a~6<;?XS^OMIp}Q;R1fFWFN}oyqZtAKtO@>|?1RDEwaB@4U}3f3k`wZy$uH;erbHK6CWKML)cw0pq11Ys*@_{<@WMT|HYPbp>B3!V6}Ph%yvh$IINp-J?ISzOO3?%XI&RiCrs;LLb3xH4CH^bx}BpzV;PkE^Odzml8X3UeH?X_xSkCs5fZ|q#qmsyS)F$I^a}<sV%uH<>Ic4nnkl);5GPO0$M(_?b*?NyNS8@&U-aqJFFkDGeiK>;WVy&B&j~03~=ivr2MnSYDRG%%w;gw45y=bt73ABXApo)oG0R@>xy!|irpnv=Gg9E{#yrzr(-)u3Zh7NAmm9TV@H{Iu}bXx=K1gpepvft^xhKF^!cz023Y;Ve4}i?L+l2;39U#s?7eu@z}@qjlKW65dibdy!j*lF2Ah*=3pjUBc@3{Bv6^NRsfn1q(6A=b-6$)Kgz^v05E_kfD~6FV5XaLWBS^SitQ`B{qki3y#>M?Die@I#8kF!hE&#VYpU5>pO%3wv=&w=z*xxGW>EOFP#Ixa|_Hb;>gU@%m^!&tqP_ZFCZFTLfYKWS7+DK@dopoeb#fR6dD<*j0rjV2+|I-L77;<m>EP)J-{<Z~n-Q;NyHv+-9s%Y86a2uD922r!&VgIDBrd}~`y1tygkD$mp7q4Q7mXPc;G!xHPaeJn|hfBW_{5wi-RyX$%t+Kv|3SgUXy-EeCr?-W+x?ZTBD)-UpdcUhaLzlTh=pT)}qm_Hv(7@X-)Gn~p#lxqt;|(2Sv<Sy%1a>!v(4F>Q0Q}+#rz0sB@b&#eYNREi*__7ncbN1`Y9)xXH%J+Rs4&KeL5Kqt6qiKQ3#IntTChTo5VFPJ7fhQ11VsE-guQF`gCa7{Ek%j9{Xk$ujd7j<#(#sNVtiM|Id0L9Jy(<^W5WwH2s1AvK4tBsXBkH;%K{7Dpw6|uV|z71RID_5A&9eE({?K#N}MiPkINbu9{AlNYd%H(#k-LpoPIg)3-4iuFcu8D5t5P^;3D2w*2(9!@uhba>7+Ixx{3rvC{s(OMF|!o6$}u}L6+xq5knIfx^#h?*mh{uvv<GGfkf<Khb-Yf2V8z=mo@+ug0%gUVH&gjCM_W+`NRnHQV$}ghLt||P?9iOY)XkhB8GY@nxq{EzvJ4{_AZY(5+QOs;Y<{JEJ{&O$UOlk4u@{>{U_y&H<^FLuX^r1D^e|du#fr86bhU{ZzS!K{KZFjq%bNO#vMY&MdF;b*we12mDVOdn`@FFTIWhplLp-KFlYHnm^AQG&Hs4<DvSeIK7UbS5kO=QJG4MN+ld@}G!N`72!8pbfAtC#C6RXc24Z0O<w5<-cro52%45kE%6R==IH67jUY>c-)^I%|Ab-j0wg>SKYdLQ~uN4TJV7GI~{9n(bSP2SC{ODU73>#d%)T<Qtk2^4VdX4LrUYVU<3YSGsuTKys{_nL*r_^aB_%OL|K?%?;fE`@JjVmrMXuat;kD~mjHeJ9l*|(lt3Xr_wFSKNW<zL9)URJ{DYkVXF<*Ig;z>X_<eWhSpEJAoO1z{~U5N4^+(t7y~07|@I_ci6Cb%n@#O=xVoC<cjvXR)a}62}nFj5KHx#ZrkDX6E$kS^SBlNpO;_A+fY8a@|nUBiJrfnMPxU80Vvy%wNdU0a(%4*``BlxqA{)^Eas>UiJ$dadP@|H-qa1LfA1=3&G4tDIXK_G3gYvBS;_g*yu85q5T3m<V`8Hn`khwF#A)#>W0R_Ddy8>s)bo#zvrW(anebnw>xkalM6smpD9fwk>#|=Akk$MD{kbn4DM<RC0BYGf9#c5rYL*!kZb>yxi}UACU<5ftFDF}$0X8#NXNqH9*YF)zt#<7$<GdP9KLA+1{rM+cd-azx2Ly(m@=<?^xHx;=C1+pbZok4E+u*N=gxSW^7JOrgkx2-g?Bkw>liw$qJ9m^!9uN-97R8FRqJm9K2O54%R&v;M9NpRihSXHZi9vi%b6km^)MF1yiiw_$8slj9jA?>>K1o>U@)fo(I(!mbQLh?GjvHLqXg@(Qms9N({OkC5oY1dAMNK&&YYUqhq8j26sFZ0z<%@eDHBtPzSD|Pmz5=1w7ov<xL4iUhUoXMID^u}Q}kUu<}@j7f{SIpX|eB_4M)DQBh~`iHfZn|(lJOQ&?l|I(q-dF>64{Xk5`y3?{_+#*h$(ayWer+<?n`<%$Jl8{4Q-w(DD&=r?ljzQq{Y=p{(!Pzh+HIutI@q4MA<IKY_DkEfM(rJ54f?1Dun#VWS5n_~S^bRBQQDInQX6ejh^_I61Gh^t=bIzrr>KcPy|91kIOPW5`aY5wFg~ZHWwkc=7?H($Wk$+8+s2lOOdlLH5^W|5azw^8Z|fgc3>QaZ|GXlj0YAtl4TW!4;3M{B>jDVI^%JLQ#f<>68EMI53Kno#x|~Cq4fzn0KwC)WGl{bToguq5yrKO&wz%%XeELSt&f*eW(@qD-1&CD#G*iQ2AL3%#^O|DO8=y{{Q6e`%9x#3#d=yV-=0f>$Yk#V98{~@XL}CmrJho6o1#NKDvgf^kVyU3sBrQ7uP3?Qj#Lq6N3Us!{qF#=)HY{dP6b$u5nSFjIZVxU}7;J!y(K5$REl|TubeIh1AQ`?k+>3O#+AvV;F*5Nn^WBz#$QKG=QSzBs1okx9FFNf@`YU!3%`#Qg&<%G?6NIw5z^B%1~hErpCsV3SlGhq*4f1YLEP&ZSiOc2-0W>_#*^`&)R(`=7!7VzHiJ>XH34Z^@fF)F@uu6psAp(_f(Rnx6?kf#*4?3UIIi=S^^GjrPMe$#qaKm=ZR*RG#CVOApH{Fw{u+Ly$IK$8M257<Po(`gIhw#Kh)GILlHOcXJQ!Wk}++R&G0<JQ~_WVXBa1?(8x?&7>V9`Gc>UTv)2Zrype46|H&l?rtulXqz#+gw^p_Gsv_Xeh8-8b-w|8aHVqotqdBjU#RZWt=0*?LL&py3$EvHnf@9;H@Sv^!#$6pnxNM4Y6+(YW>ET4DqsZJ|6f^mmv;O8+^^=ZBan|~SP+Mp-aU?Ej?;x<bdC}3`xKlyJ2ZH4|Kh>aXgp)-LsY*6%%6PaQnP()l9V4>*7<<k`kd@mv*AMlb>P{|9WSH(1&1iEtK&t3k^!Bx?N9o8T*01r7TyA&JpJX0%ImI?3Vf{y(_YKVvkq98{dc;^=3bDZTxk_F0BcxTbN!k@X1x&%R@L;$gtu9*!KAD>zv1^kM=G(g3qEg6$FFnL&4EDz2Rd%lr_<8XD^PDi~O15c2Yx~(72fbMX-P}F6LG;A14mR0*Qbg&S-!KSO#IBBwJy2q`aEcm{@(lZb25)w`-8wNCwm@KibixmT7vkJt#)nS%o6r@oxiJ6A&{U$5yuri3;$FDRybJV__kvrXwOo<VlKB~TsN<o5WKp<7&rTc{mMh@u*G&>M*%&3XW=_BP9AN0hRE^G*@mH$hGhu*o5NOGt{kcx|K3>#kDf;_<53pcaU}%H_vN$xne%9?~wfXKQ9`QvHj^JM4hQ0V&@|s(MFFHD*q+d3rlDg{(ac}(j$=o3SL?R%3&Zan<m2j8>$8<t1KPpZD8SCAo?ZMKbeim>u&tAXVtkK95XbX=N`x=OhREghZfL{cAR&GUG9WA|=JTb=W#4n<D*5LieLXPdw?z~w>Bn`-d%95DuZq%JEw;rT>Hoi8K>fXecwbB0|pB8EpguBHy{&K(ul=CqUy58J{uBR7+miUBvpO0$S))M6+qJyMSPD7~EFGA8AWL~rM;KzH#L!m<<%~K;#NX$_I5;ycHtmH3xIHH0#fbHeJ-W>swwwGB=W_i7-lu}V7@oS{s>TJ5D<QJ?b!i<iX$%hc30b2GqNzaV^cR^T}HvKQ?u;ZazKVS^G+rB1^mim$M)eRi2*Hh*e0BFxmI-18)Pf)AKHJXG0lSohn*32(g1*+kCf>9LG(7zJ{m+!1nBew{x*P2uR%J~%cEpPK5L2wG<xq!-<l9ljn9;{MQ_`_yK;5^Xgoch{<41DPn0YHEnIQ5Ixt`X}=0qUEc%?_;mC167Dr=<X%fM~-IRht4B(GKdK!R~cEts5Q}?;*;pM|cY~+?r}q|JQs@G3-NGt!ZqYVJBS1X8Njs#^zZLeW_`z1jl`m;W+!}K~b3ndo%r?N$_^psloHQcBW3P38%c&s*37avyGO;d^sR25>^D#=P%cEq1Zs|p!8v}U0NA;ZRngtVNj+)2}}(Vp)sR`gMvd&GQk}uDSbx6u;&j6s5Y<=Bo_@jhOdVyBs_v=*yMnX1sdrW$^*-D2>KI<M4Z?nhqcRuT+fe?+Lr(TDg?+}v0zz8UQXoPvt_LzuXm*?mf31SIUdc%#kZ=W^sV|@OU%AvRMki{EhB%zCsha~L4r#eQ|fKlXa-ji2*#1OD-BMit{jGbs8O>f?|`8ePjaY`5w2{yPJxJ#6v~_jAfME?zsYjB3|=;Xk}GY?#l(c)M9(m=nBPcAy7QqpcY+n48UUy@0x|&LsZS_X@PKo#{li*Dt({3%!}r)ZK_4=0JZ0mw_&R&aV0qq7&nZ5?qXbIT50RlhYq<mn3Xap%n`hdE8YtsYSB8xIB&DfDK1(~25-2M_0NY`;#v9b3F3Mysa?l6_NIM;-VW$bK_Xsb8gW*;O>_u_PzjYk;cU>X+Efe#h#@;QYr6G1(b~&A6Rf=>D|4^#_!^T3!uCI%`gmKvpNr$|vQxrYT6iVX)4j2aJD)-A8yZVIQSj8&H+1ka?%zqDoJ+W%6TenUn;TXY6AOTI~W);8Imb|t(a-42EywO6B(id?;h&}IU@GS*C!_p{ApS(`B&q1V{QZqOi$B{{=o9xvoN0~5^l`LXi<~BAa`Ij=@qrU=^&;*J@#c{Z}qJH3)3lByG(PU;dQ0=GTwb90-LGo;`P-=5VTR7@uX3XYmK?DvO;><|(@RP~nLGIuy<<hf~0ZL<{A$Y%_yD@Yh&!|Si$Tq7oGpUuI!}MMXs^J9HqctduF*C6Q*TR6l4XW8XWFaAX%M&8>V<q;MZeRmyNx+Vx9O8a7Ms$5W9eG2lDSuvE+=~^;nV9;XN#nB<*aAqt3Twu@8jMo1;DU=bPBIa%Z_VOq{ZLL9=yS92hw8gnZg8X~v|OxjW=)=_a{Nvvbixj9C>G&VhfgUO9Nvrv><Y*7TNaljR6Q~ZZWF?nvfl~9JcntrkW~~Gp6C>9=3tk}2=)%VTz7={v_E&mVkMr(9gzaxj)*4n$zJ-Lx+SwlBcTy46VeQZ+%Xt2`KeZk^$;IE!6V7U5Ol!jT8M~&4qCz!YK{RnJ7r9$1uY*ZV`wDqH|#^mixs^k*Y1z>&f5y45G3iRwtD%r{Ml@W3Pf}KbMfz1Okv#8$b@+%&%rJc50Tp91<i1*1Zau33+GZG+O)tCIbGmbRw9}W-r*GOtBQcuvRLI8^&$Dbw&5sB(1D*&sIFaO*y)?^FQD!$iV3#!qw&a<yP0Vkura?Brz}4d%`@%hfWmTj=tgj}^^0D^!X{-c>*T9obzfS5T?-tc<XCV+HY20}QI|0K#M!Fj4&_H85+Hm&MJ+hk3qH@XKy(4}U2}Mt0}%Owb22m%Q%rHrWJ7YDWBryM;ya5(3K@eEIr)rh0I^rtP`0?Xqa6k6rLufNCVfDznl~1Kl3L;JZx58jFBueQVG%f^vAjNQm$JmkiYF{+F+a@1jo@a}839m`N3*sb3!)9Grmuih;9^x1j1G{gb&*uHIi}!RoQ#^(s+f&d&qbb8k_&xj6Ur^*ZB=h2hwK3jr~v(!(S9vg{%rS2h{g*5S(!#>AP&N2w0CrG;hkNlNd3vo^R7r>?0^>%x1)*Gn~ooK%cchB)L#`)##o0w0$m2zdmNa_gj`SJ9!*QZ9psiBY@TW?(fhG!iaL=7;N?0iciS#uC#aQh7RMA(rg!L(9?TTMo)75BJE0*}`06Wo2$>WbBU7!Cll}IVVG#JB7gAXU7;YF0hSers&Azk0bwWK`U;9{^Ik&d{-E>wN)D5L|`+`Y=sv>}IQ<}s@n<NvkHa3@*3wt$*9qiV?9mJ-tmfbO_T&+?h&&KYAC=a`c%bkFZ)p{v6fgG&Xx@Vs>TuX?%$vC7Ixz$FP_kFgcO_fXu(MmXOT?qQ$6Oc(Sx^zS2wih+xi@zn-ReebfNLTFzdJW9GV~It$)DyJQ<(QuY)uCF5LpIW+6_dZ8uIpy}v{HZ<=-!H|D!l+dx^qyP9PvL%tmx<YOo1Wf4i-_)e!&38GTVjAK}4oC{HDDh5C8)YayY0My881gGzuN0E;yRaR0In1ZGcWuZAC9o^ykfNt3u%e6QRSrJTeR+I`lP4=!)KlB}xB?q@vpA8Hvksb|%Bs3+EzXFi{9%fFxCA*?<)|$D{XSKP%hOFsat1(z{r%O{_RUzO2$GRaz*BR&Ip6v>ai7K>JKB$!t&2NQO?l*O$L_RBa{sb3Wy8@W`yXKK0m}G;BI8C0;U+5R6nwrA|dzo8?qwf)7(Uvd7v-(!LP14Zp>+`mRT|gT-SJ6}#ehnsMY)BvWt$q9uNP?c1-DW5A{T0cfzDpE0#oG-|n0(-R%D*a6!OY&PalM5)(6n)~*Q<fDedfa~>dO$+xn`J~Tcs{V;&k~8{J)+n5>i*MdDQ`9hp?+whq!&1wUQ^`lhbZWbKj?EL-A$Q>t;kjCYRN+JwP3I$7{E|y#7>#}OInn~n`LErJ8f-JKT^T&dq1f#oB2?taK0xCi_-xnUWiZC97bh8FxLW+k4-~`_n|%MLAO(;!BKubM0!wVa%iXTSRtox@`9l#qcVIf-s`U}z<yOGC98*I(p*tCD;!Ab#Z>pR!E-|*g#%@Vk<JRY79IcgQvt$ZMpGS3@XHO6kv*4MM@18S1Xp(zg#`H*lJ((Lrv~|Vm6Moh{oz)j9IU~~zH%hFe0fIKnZ-*)NOZCp?wW{!Gl`$NCj>b({i<q!GQ#Ql0ul3V?(wji78Gl88&M(w$9ob5ltTS@h`9W8OHM^zRWsd1NRM1Mnkc|?4Yomj>skQ5Dab+Gy0K9u3b9cM%%=JvZdbYCQp>^tT*>^e}lbYZCr@0h+UDI)$+vT~BJpP22$Er~hM&Q9yVy<s?gLIFxw1a7%;f)(aLkFm-<qyvhE0*bW6P#n6XS2F9BplSKb0%9e&0fWO%rKlE`vVlk)U@OupF4*zsUmr34=$A@hCyHs`;G6dRykri&Hyl67`?qCEL->?!W5w6%NsL#F!O!Lxvt%p6qN!wd<4+;*e>$YZ^Ym`KQEkCnA1iKcX`12FRSks7jdT5rVXg#)sPrmgTm?DF>AexIGae6ZJqI_O2oIIFmk;6-W-?twxlPG^z@BTky!;~yNWdudJ6N(Q}it+{;G%<ESZA;lL*`i(-6VNn~7aHNYunJ#8fvx{V&(_yPCh1rG!T^n^_Vk{@7<thK&({lw*bX21}p8RsH74c2~-7Ri{j}wQ{fqfu07CS`Hp%(IT@1Hp0O`cd6eLXE&+(z2qgoD?&%Bvg(#OhHyB`eh7*hItu8X{jW=o8Q4!}8|=;u5@5QWT9)qZu<j#T@(hAb`MW79(9#A2gD#<>=|YM7D2J!hP;)o<?77n*kEs6Jsg>4+i>K6m#%ABJO>VO~(bE1!qS)-Ed27skQ==MSu)gPK_3b`v<^C|6CvGXG>hJ!U9g0}*8fN?$*_jzkPyXWzM6?vRbn&Xj!xZJ4Oo4Q66$6IVhgk$1afB7Yb+wNJN!=PL1T#qAbHszADw7PV5W*E!wT|UNg&3+(kv@_z%P9T=KG)Ud$;8v4A@?wqXtOj5B*)lUV~So_z>~}L8)5H2o}EtjQ{_W_i-z-@uo{65jRtbd1hEDA5{(WZaB~85Y=%}eLC?fYG&gOwR`pzhqHTr(1^&3J2s>x2I^7ca_|{OxiWg!Mn3NM6#J$CZu8I%+Qz5o}wyE<HR)hlH0}ga2xW;BuXL92KOaOk0r#w9UMGu9)cugugl&!`H1j5G>YND#x;vjldc3gYxpK5ESuY6e3mvqz=M?t5GPDV~686q)SG(Z(DG|F7y*>v*{+l@ONDo?HwI(FpUeA~gcUsxF^6cSqpr^DB4a!;?iCfPkC#c)K!YTLcio@o1L`dO@00uG&ea=*b6XF?&9o~)%kj0splyvK|>=1NYC9L*DiVEnTXRx_Pl8GXSZ(dim=jRoUKSmp8{!+FbCO(w{WvsT#ZYQP^D<YFGi#c^~odQiyrGIwQq=g?xPce5(jvzUntQ1fXA2YWQCNthK>9_>5WtAr2yRZeAv8lOU{1OM0ZhwlBQ)(q<#XZ{9$J|968sYL4R*GaTgGraZcEknW%%3(T<WBm;xN%7oiR|6MyK(;s~RSV??H~~iGDkjZ)N^3VMhFIJnPSGF=_QSt;LtF`~2zMO22LB@Gg5xEDYg{t8%~n(9`DDx3`FIj);!c6P1zT<n@h2~~f%-0Bd@mxf{X3uC&X_3$;Li{}bVR}=Y(#(>8^q(184L}@LVJ-kH!a)4U1O6}5sX({lZ%#Ha(HOk<5iQvg~chZyaC1n+)r*R!4RDMpRo8nfv}k0{o&i3mj&(C0!CJya5MQI@*J<ZWHT(*ZXeX9;Gza-x+{Z1<w)@Q+mGN|*_F98eFo_?lv1A^iRuXkjM3RZf7g?0rCng>xmMf<f3Mr9QyrZ-uX+u$LKbN(J;^rj`n8rMLQ3}YT|LI-Uy%5bkw98!QAd!iA(u>)(XkfK@lp<+p#O^ibP~GQwHuLA-Qo1gD~^wHoK`jHQ{tdm^eH%^O+b4|^Z&$;Y8&|L(c?uvhICF>t-KGIiXG3NEUdG50YsZkv##s1fmE^wN<PdzW}ORFwQ>fK*lB1>ApMWzF>fWT7tgSf8BCHlAms2vuyzDQhXw-(qPb?yBr7$6=6xwWoRI1suE{gNIlBHT7S!!^h@x9Cn+4O+BwHYUK(wvFtTaMkE9)Iz@DciXEaBAj&_UZb1N~t{=mjm7RT>as?P|RB0xlF(&W#>5W>ZK!kV+%2xCTWxDg6{LQD|rBhoHYb>3}7@N6i`w^er=fU}8v3B{KSFRAdBm9D27gkad*|1k&Gs@nR%Z3gG%e8(E26Ynpz|t*=%Nu$zAD!>l(6)^3N7LjIP^JVbf{e`4`y-2J?>G2iMwXw&a?k~kW=0bXBtL}tMP{MB`ww2nUw669_^>W=#GcF)PuiJR19#74N-tqkD_r$8g!rUMTXBHcg2*HwPb{Ru3)J%nKYV5l{Z5C;TDKOb~++qoOuoe)y{v@^;zNCb~h+47vBietFON{0pVS}YIwq8alBM18hXDvwg<3Ddo-1L#>WTfb{|J%N3CWhhI;*5i7Ds^d$*Em91$aut{MAv}1c8g8H3qqb`Qy_&1^)1!k&WMN-vVv#{E<U=Og1CzdxX|iB?UKc?}dzXM!ax|{E{?X!&bIS<n&%`8<vjzayXZ@8mSHSKMc7UYtB(^G}8y6+Df^$M5VykJ|E(_M8hw-MDsoq5YLA5+7#7S3JiGI+nkr%6U(EM`*^__GDbXZ&;`lbhq&WL*2I;aM0AY>*_{HutuX(Eg?QQIwu16#YPYFII8tA!RYQAVXyVy}{j@F3CMh+VKD7Q}mc&MvPR4V8oLfmLo9-;*BXiT@5*YUB+VAOk>XwH2~eZwg-^ND)-$4dgg&0Ah>FgtMp*4ypTQy&&QCa1ufhIDi`ghe$lZB^d2<6N+;6(Dq7`(#AiTqwGIRD<=j67(b?nEFNg86FwH`iAGNF*ncCTKxKRTiTz||{DRHPI0JY+PyZ2t`#B%CF`Tu;<~$7{%4EGto~)JVojFlom<<{U)@`cv40_)caPJYCC3#)Y>K??H4W=m6w%@-+N*R1gXsi%u`a-jFKEVIXgdn3SPKMcwLes>)KI*U&(COwK6fEQ{tf~t;JQ~kHqESjp?;|b6gMyGs;v|-;kE8vQT6qrKFd~V>hl?T66aUP0(9hZkn!+5vvmi->2cs^+&QLHsCsTyy{@@;3Mp8ILva}&pKm#ne5dxZSASz?6K!A8W_>q0WomK>|9U+6ltJ`+WC>9rSbnCZm&4^+D-;*~RZVu~JVpR?%DljC;pMqak(&h|o%YlcF_(E{tSssPBq^Zta)Q!wVnV_n|#i}AAW_VIBm*LB)AVoeXfWCrX6%VFB?aXI%R31h^HRyr10-$ZRaR{n$Pe{q2m{%VHyJhEg$GbPcmn;`z5P!BnN64inCZP?n6};v*1L=#^V93*e<*sCMo{XZW9F&w4ta_5uKzizj&N4t1DlA;Eiyo=`MLrBzvoXdmdd4?F!zm+9zWO6Q6PU~~X2BFA5ARWe;A5)AIQt_@=n45h7>~4{Hj&S1+p4`n+NX8+IM-NP1nTL#o;8ixJgBQ$sYW4oo?Y8mPyi5xd0Vy+8d=HRBFqX-WV?G5z0auT{12Y9F!r~>bvf+n?HfE9pA+`$97XTVC+sK{$zECK=`q&>m^JunT(1GviXE=kx?C>pJn>xSOGwIRiD!Ko@X(+_G`RdqJlHc@2+UJ+=CHAj^?Y?BMZq<wj<%_ZyMUP#iUR0Ala^Q&Q2)$maLjEp_qdFosnB4+HSY=9mZ)+Wk5JT}9E}zSDQY_Jxwz?3V9~O_W!Tt)*5nXd!y^bRaCYc0Av~l!>+6=t9c1nS7;hF?6Cycuk&%H6=NU2MeS{}GmIj=R4G2o0XNDT}wD}_~-5kL9X8(B2#;5p>VpSh(5aKgrZT0wt)J(yUp-sX~#e%e;_ThG(?iX?k7EQ|Kea@wAKKBb-ChLeqW+XB8`K4?jZPl~LRJmCrDAmy(Y~RF{KUDc0D-90yz}M&?g`Uj;g+K^0CB@!NBsRFvX1SIAG&j~{3qRFZ*zbXT)?kv*aRh^kD0x25E~;g{!SFIo2@iK5aQyyh=%-D5fd4IY7=@e*c|ugOnUVfK!UZAT12V`j*oGvq(3=kT111Ji15cJ3!j!JQ9|_=`vr!@t{rn2>pS4TTzW`HEs41~-jn4+l!EQsIzRHtK#^S>xesRjr1(_?86}NQ;<20ui*aHw(+iwg~1f&;G1SBQ8(8HL>?KeZ4hu3od!Y}_MiybMgRM%M3v;Rm)Cm=>rGi*yZcF_(wCeRk(ipbIK7?vTgw!q3f)o(jR4-T4Tx)WGiGQ0x8@+%0qmUL?w>_LWy84lfe?{y}oZQ?+HqRtgXx=(>nD-xzlC8DftsYOZB0;K{?y!+?Y2#_FO3||_pqg6mBf#rY~!XhYz>fk{!L6ODcFDTinFE+u;*{1f=4U1lq3a-e|VOpyKlOPai%HOhA&3<eHo#1cv5Yg)v3mrI7u#k!#&O$-O8Q>;ety!NW6Ky(_xq62m3^1g9w?Dtj_e>HX6nWX<F?y3ZpEBFFWC5KpP_hOHu2NGg#<;-@qnHr}g7HTlD%~oA0p=KHdP-%!|K$H45IQ|}kgfFLr<7{(=;}XODrQuk&{abV%p<<EtguE~>?&fJo%$E*>eVcw-c)o(f^wxU$vw_5%8~Vu>|G^g5)sd17EYn^qba+Jn69UlZ4B&gO(qQpUHK`lEK1prk+}5XN%D%YDcVi#RbXVfqOtH{Ts_!jxjpB|J{0_rAl!?25N%q}#@+K+jZ&?Yq2f86*dgBM&VeLhb8w%(q;c=5ydzJZc%<$B$zAdMRBexqH-2!JyL%+8H<S2$-t19Doi!$%Xb&nTNe^Ym^p?>&dUccEqpLt(wiq#d*QUpd&?FB}Lpfj#w=1`+0c8}G7S>7~zV(B5ha@=tRw{=ttU^D@W1b%~vILxzUQGkm81r(v1eK0pxIB<jdoKvw&q#G$#CoywfWl`c^hl)*-4leAom6QCewzv?>zo9=y=j!Be3K7dMi+5E(djf}x{3v&KiX{QH^Sbx5SvqHZ30S`^#A8|exO&t3}7!<-c3lD0m#DXhZ$a2Mx5|GrnrX`)T$Xd(qD>y9Q%m|L{gchxIoDm^eSv#S1@_~imL`<U8Yq2<@M;(1tt`CXzoDUmqY)JvQ+zp;i1S>>Nn&po1y=92Gj|#o5-8P@K12<^K`yaqv+$4#6j)KPG~t*ku$3G9P9>rvh_qD$Rz=z2uNB*YAc@fYU4Vsf>TVScse1{e{bkGky|HO2G|r+N;PL0D<5*#0>Sm#FC}w_BBHI}QERj##~H|+Tg_>XrM5AYo<&E_gI|SrqrxZBJYJa8Vr0zYI#(gZPeGxolA*whP=p_OeX<!bjwFdJ)-)<Rlj)2`-%*WGO!{f3QGIP2K17K{qwq*82bC_mjKUV7jllHJk($0NBnh_V1NV=JfJ%ZQLRV*O6W=Vgqg6|9Hcu)!5+|^%fN#TpSP~Zdvc?AhX{ccne&&LDB?eWmBMl6DCOJWPjvCwi{}G1YzV9>{1ZzFutOpbJWgjo4Vyco~;3^u`ht+P9baB7lJ2jq9TD)%kQmv>v^G@yUWZ@rj>Ld1y7{K3}y9wk@V`WAw=Oa4T#=?r3(6l*KSgPV}U$w+U>+#=0y@Q9Ql+@$@SnhPjrFv_yx_8_nLsh0!&#Y)nh6E6Kj^$At8xlkO*ym4V3_jwUf$rNel&!88jia|6RBFBZ+N+7&Y&5mZC**qo%RX7Oo{_kJqXKs&Ef&f}ErfSC!C5VXn0^gHxr0osXu>q7SAk~jx&0L|AIzhx(5hF)21>c5ErNoi@iu&>GSYSRDn!M6TSLmSCwzy-4O9LrXxdQub3dC{{EP3-!`_7_m#zS1@mOl>G$eG9H!OWZW&!FVKwALCXMv~g010yG_pFILa-z~f`5+Obk*Vd&gf}BZYvwNYTTY5drW#ccdKbZ@1oh5tA}?RYZW_UlUQQ=o!4!UIGV>n`DO`&9(M2kL=)R@c)gOD+#*a?M<A;`+s|xapH}7odLGI!|)X9|^6sm2K?xyvbB}Di=2kk`{&a}z}uFzB2%bw13@=B_a=yeVPqSGw2JFMHis1Lzwo>8}v*NQ({G|QVwh544SxspQ8#G}AD$D1jMMG@^4AGbKT1mnh|sO)<*I^@SQ4EWSAP%gN-o61b(v-1S*AoPmkhFAx+qmgf8G;|R0_wID~n{gEvMbx*R(|~ZOMj?GECSjLbFYdtFCdl+v(n5r&XFeUJ>yu&6%Eb*qydDQuEf^sj+a?@>l|=j$YA-16(97KM&45d(9eB2xWYTtL!6Muo`e_x0!OAE4CX6M)<!bkVv5p-$O<!ef$o-ty#s*h61e;!1_b@MYK;IXs%TqM?Mp_psmFaS)Ceg~=`1q<<vw1wNuz0}(pbQ)<Wa|5CiOTx&_JnpJC-I*G6by3o^${MoIS_(UWj{h<)>wzY&2KTZ_PcfkeQhT2uJ7Y4#vGjZJ;!|^;+u({`8@Fi)YiS|{zF)H?9jd0vw^rPO05rMSzzQtog@+p7wCW$koTmchUKDC<=iAUq4A{-WrQW$<+M)+hMdgp`$^yo3eE-*CoIjZL>m>Rbuxn+F*!|O3k1<hlM^q}rt}FskdfV18Foun(zU?>h*|-1=#&*gjsvGQ;mQq3;<PH0({&Wzwxzi_1><Ip{WsG_M_jx)eyU|2vseF7NsuQ`z*-D0x3)=sQFAR=U+Y~5*r|PTQ7x>>dHuA@09ohIow%fPopYckGB^jh$aiBh88#exxo-V3nmf%il-j#rsST;!mk#twy157PGxNV@aG)-cyd{;#yxy=ddc0mij{s&SBFn%5z`XekaVb@fi+9+<Q|2Ir^Zw{!UBVbCPT&}w|1MD+7?>c-*TBwTj>4)@2HN#UG5-Xn7(cQ4lX=oR+uG=xZ+e+5oAZ+5HchL}JfoR3WyVIl7lk@9s@Zj+)bAy_`DV0ujaK_NtA9JLXWRoMMt311A_!ERWCOfAP;q&;thAa1qsZ%JE`%-~tI-NBL5JMs#@tcm4J*pLJ|0$fW~owps(mz7t`t8e#lS{5f^m6!f7y@Jo`}S*WEhd^y~_ScAUJN34`2t6AER{Ou6K-*o`|X^>3o=`^lXVTUZM=|L8~!kfGqS`6xbL_h<BjbZ&;kmhv7s?iDo%JsAJH(!G(cP>nmlBw*=MCsYPHQnyjS3cHYzxrkc_n1~PU`oS^jYS}Y`r5fx>4u#`it1iV;m$wa<WTh}yaZs3f)YgP-!1_z>nE<1?|5ViN_GDr?8_l|pa);YNaIgU_M<7A+#0QbYe&C$g=loXhbX;zrswZ2}~F@&CcbfQ0^0LnGDx73i!y_A9Q!6Ht7t6FOl1<w<Ul33c(3%-qY_--*p@BGpXL_4$tY4Gv*QN48lJ&F%3AIjyj^25Qgf+Mfr?+O)kiuZLP)ZTE(HdBdm&#o3*QaDr#J?-y`)G^PDLmzt^BT0#Sly$VcXfDK}(eWr6g0F{?FJ1grc&Fb6VxBn<xD41Nci%=8%E&0`EUE8A6)72-?~DNmQ@~ce+B+EmNdVR9%Aez<@{M!xq5$YV_Sr6&j3W6F&vgGU4^VY!o^X%z1HV_IZw--YM1&7LV=h;u5`obEou<xQM)?4{g+je9u7AjT4G1S`YIObIw`lnVGkG~ee}bs>VBW;rmH*c4PTj_K!1=GuOY!JZ*Pv>2R{e6Qe@58hJsj88!{3c$xU}`y)?N%$i=T8<5}tE-#{0EKH-XTMF+*3$Lng!_qNIQ%Stx?^h*gkOpt!Pw@E)g_4nR8U2yi)(oRl^H{eQWcL%{-Ub)?dhY<t~~Y}C)@nRSzs$8J%tkP{aiWwI0Z42pqO1sK_jXu4ihYN|`zvNDH13Pj?cVx7eKTArB}pG)`TJb0j&|IFJuGHnqb@Rp?s${j&MQC6_*JA4`Ph@9(9Qi~dUpf%x=D8|E0kfHpi;b~r^q@&m@x`7y+GtzxtKE;H|?-F_t!1^4PdiBP7(9O9l<j%)(P!<b2v7+?coxJwCasH?6FWvU4_9Zh!Ev9Kk#fDD{R1{F+ca(p{=$tAb!eHr8Pz14@IkmWjxK~vgTEb6Td@GcWVbmG&aU@3p2O0+aSLyp?ES6RYh190ju9g`KA%o!4Qm-AxtVo3kF$9w!SiX&YLHpwP^cPiX0G&5pNIQpMEOt(Zf{0d7ncK6arP+VS8FpoEbMGID%}U)-T6TSwjt?7E9(tY5>UWZ3R8u~56nkui&|WyMh3@V04k&2YcZAS|d<P0N{1AJ6RA6>8gQEqjrcS}Z?U)7aky6=btp3MEnX4`$KJry=rHCix#HUmnl6dalFw<HeE09or%%d9qY>jB1J|Tu@Y8lNX%63(ALL{PZOapp_IV#4LBB}e6#I_{vpj1>1B}Ds&&+saWB{GaUMnX)hR1$Wzcu9;=-^@4jALoFynOqxRhAaq7a~$0qJA1;~GY}%#zU2j*HxoHbD!tz8o8mi;hMtak{ZolOd+r10Jf4JBby`sOb{8)i-z3f`9@i07&ODHO82uS!HV8pDipGr*5k)+-+_;GgDis`eBpX7PxmkASJ<QWv%pe@C4pq=37Z|}SA>!8mg><x+h=T*Rxn?sT$fgSnX?la8;z<4f0ZKS7n8gJ_F^8^K=D_ZAh93Y|w5#K>mZfcpKsI_41covjFsgwW-<@<WEP2@`bh{r{v){(ss;0}7)f8U9AocBeEtu`Qo&U6-AAeT5-If#%)guYmPB@L%S)M8OS|2O`(I%teBX+K`dT?k074(0t!^EN%6gc&n^DhMGrx5(39qvZ?qnWZsVd$yN!g&JVHBhk%r|t2k|4)%H-LUguza}Z>p>k1Ct^xvXn-#u@ktVC{w*qTT;qZi+;z+BJAgbeJ%mIxyrogv7G_0^ruMk=!Q3XX)8!#vKcZwzeiamV95|)-Bk3`w<8G4QddU6LfQ&u6d9f>;}J1F4I!}QY%Qv=};6WJ6I1yD=^0%DQBo(Hm+^Lcz)46(mN7{qq}c>!dP(>OH%y9+**J5|gnnU|j(DkaHMYrc;l=5w3rRP@lX<XZVs?SOrLIQapvELS(n=SWV8wt*1@m@jmS_GJnv(>5<;IJ+(3+{#7*Jx1G0BdP3_{_Q%jZHm7UC^8TfG6QZCS_?E^AGRuyMy-puGKQhSH#%VPJTSAOF+O6`6~!X<F{w`t)19n}%O$;)yRtz4P(-$}(%l9*&cXhv9PET!W;|$!BvLDak!0fo6-ud(GNebGvk{bAr8R2kKqOD<Lo*;C|AP<h5Y&Em6<@Cw4^y^nXd!Xo5bQC+;&h4%708%-gQe7}`Y&enAv8>cH8YK-GL5ShU<@opb5;!nap-Edh$;4U#fLbR8w~nE=r`r&+?_U+s4E=_o2uG*Ou(GqKoHik(lE$E0=_iUb)27AQaYV*5``K8BhnHybXKJ;SL5m3qkh#G^@xCYxVl=g39L;5qgxA5S<+JQ1)hf9Qg%N%YUyQAOE4P-97w7(4k0N)qN+}Ij5$w6+8Kx%ZgrZzNI#A-OkRsW^C?z=GlBfmF^XBS#<WdRvvwG^S)lCHHrCwjxwAz>!>qjb8qa27lfhwpuqTQ-kOEf%YtOmMOLmf2c2zv2lC8uxBrZOvZyr=H+;!tnR7k$SZ2+DhF~vA4pEWgIs!!|$`LE#pstG(5!1I2+tn~+f!14T3bNYQmH{9K75|AE=#{?+#(has5aY;PYT4B5jnC1?~6*X`l6TAW$%ntFBJQV_y8HF2iEE+3iPDA5Dv_1t1{4!IaJLQ#IUL^P+hl|pUPy8%a%8H&$6`0Ox_67XbA5+r`_zHv3F?jz@p*fQts2YafD?S<Uh1`mH6*cMTK+-!2VHWP{?M@M&=U~1ob?M+e5Z~bfC%Dx%W!5ICB!N$f!Dg~2zAK_Q`3>9$KKjyQ7PFh-kd4XAj09@A2vu?O;;@pXb8qu&CvNMnVM<P|g;w>iXkEiolH%$Yu*9eSlVcyHgjwJs=-efpkY!yKm8Qyb1@Q^Jz!4#t3q98YFx#5D1)DF9t!oqL;*WUpv7I`*1cpmyTQThXM{YUYsmi_m^sXY9eu4jy(mjqsz#v1d=OoUTG%iaq@vzDkN@L60v&|KQR1i4!vuFy1?V0B&Q>vLhOR)Q>%Z+Cx19XA?l*99Vd|y5hTTXpPwGzm{L?tcG4DpYkrLWA{3Oh-4Z9Je)2|!mRt_Mwi^r(@>Z|uu#P9Fdf9i9zuVgSL7v1KThU^}+Gg<{_t2yD43nt=t{+qihw_ZN4JEJ`8MK3~KSgU>!fLXq0&G=KP`oVx2I4#V>%P-*!6t)>X&va9d<1<~|_A`+%881?}XRg2*E8HKsPIKCNVy2GPto)MW}c$5fnmq<7{@fOy8aH4J9r$)7{bw*+@k-gg}Lpdf-Pmq_$MSKhlG+Me^Y>(Ub!}%S*K!vROc9aW%1ESV}?MLPpd#^uHtr;58S>MH+A43tig~HaZm2QVwr@8pDDXFvyS)jVghqJPF8J-vyztH1v$KElmT1F(RUiGBIs_VT(>cx*=YT+^94}5Y930JTI&48LVDJ`RTU#`1+J1VAaWY-E<{AN{m=h1zry%d~U{N+%h1!xC&0}KcAKdX%$m!{;1q{hv~ay0y5rvigA7x3U@e@J1wydA&?4HcqF4~2AuGpr-#x+ZbDZC1STEvqnuJya!Q@~>?g$_Y4n>EP&!b7dmCMe5B<NPFlEXmzd$r~kk7?~X_Cqf>+efQh3gYd}E))vu{0Nu`KK|1fO2rK8j(3k^On0v~LW{#=pmyz!xXe^1V2t9dPSUI(;i#mu&RgQappxe=FKn{sr4M*g`2{QHK~+xO57#aNOARG2nqkq@$`@wR(oPTls`KAFpQL*wL<LjS*EpK+v#V(*9OEakWW*<?=hGPFBOT`PkX93D&rW%puaLzzHa=Q`2WeZs*#Lgi!eV(NE@&I1WYAmH>D2<37OamVnin!DCv>&AEG6}A^^i2MZo;4WnByVSDk@Sv2#rIT6Q)MixHKSO5}9i$D)K6wkA>qf2oAL9i9gl#pigN>YPdLAN&&RL!ed$1k6rOip|s`UHkO+bW@KVR}Q7RqtU2<<C90Z6U|gFYoZ?vArWyP%52k_=Nn{cs>*EbkttX!9Kgasq{Df;TI81g6l7rTy%s8b+DdcLj^_pUDZjN}yDfzU6-(xsY9QUPFmJ<(a~zJ;{5+8_t`rXGQmQi~Qr`F&E_@`1;J7bFV2`Vz?CFhQEyA!tl3BNfva^|5hiy9y$7_^LjtQp7}sh!(xHcAI5N9NG2yZ9ZMoGjARTgmj@VVQTRSwD396BSRBKsLH=hS$-xR2idZZaSp8u<pj)HCwIUY$#9J|RiUs{sMoxb+!H8AhHmcapkG*e2S;=H%y#R)!cMogM1~kr_;@l(94kY+$tF(!dmZlQfKIV6a87^Fh7YJ5-uR!zRxB?Eg-t2k}YHlX+`LK)HTpwVoxH2?XF%aNDx)HesnW>tu5<jCOHVq^10*E7-je*UXAVj87DR#3%M@g{(Ho9>BhgA!bE()R5QWQ;xF}9@Toa_bDay@kjQ$&(0zV?i0GUTUEZt|@eyAc9-x2snf-oh&D7ry8$_gqx&Boe!%Y?k9J9#{m18`==Eh%0~aPe{8ZV)z6_4lShMr=HM*Ja{V*Q0cS#bajyFih(iM)umvNp)>3v>aDJT%Le((gqC;6@n>8p2ubc{{PD<pJdblQah4pVD?Uw+NKkE{fFiGvXp+kz^ztW?^sC^$R2Ec-LwLzHJt)NaQB@QoQ5*YjN?zo?*~|qn`WpQD3(uOQfDH#n-YNXRfTTXdvr$_iXK6CKtFh2}8I^3mlsPjJwk%hr803M^qU$Am&-mtJ@T33KYTGYPx6I5nli%kNe^YjRV?#TpJ!o2Uyj9nDuL4OEvcWmVBz~dfHRZS<1W(<{^h!k62>EbAMEq6}1ccn7R#tjh2GX;=0x?T6|02j9iAz4I*1gDAH2yu6l}LzX9(Ht)S=*w6h!Jdk#`U&?aEaCBdO)5;(l72ScdPuCwkHP-<IuGahB0kn0VnDRN`5GWvF!dyNB5hoKyPZ(&n|;`E>t;9dZ=X0q#VwSKY}GV?fj|~F0KR!;1y}WdEmb=qtEsbo*tSWOjy3Pf|6a(;xSf>e6;s450=_ZW5Zm)oY2T(&r0kf|L`m`I8zcOk-dQA>sAc&VUZfL?pvY6+K}t~Q`h27I~;|`sZYbgR@s$?^3Z_MFJ9bbC6L>Tr*kT8oQDlXKr`M(otR3i-Asv+kSt`#@NA1U<^Z}94o0S<d2JL<m3#*L9FgrA9h`2MMjYv|As&U}UEEQ)Q3E7B*|AV)c1jbr3aInfA;a2G@VmR69{iH3b$0C$LwhHe*A`5q;9ChVZo8kVgPW-M2{am;iIU_*C67ZV^NoIq5p2s?{TIrY33hekD-by5%N?wkFYiABI_O~PAr|!@sho`@IMmT3@<%#@cRA7U@AEymIq%Y=RD;~thF|s3G>77c&<_Fca29GfXU|{*3g7j4w2xrl!SbGADBc5Y>sw)+<lD~A{;$m*Xc(ZDkE?qm^i)X!#x0REFp+b>fGtCWWUfS?%0UtFQq5>IQ@0%zt!dKs<gi99m|R~oYb$$;TV;QdQOZ6TkVC<M0E7U90QNZ-U6eAMEdlyU2@h6+RFV^;|G`mj)XW6tW<2jl{^KYmDBB1v{3L<3^!N9dUVs4c`S>Z{j{P!SzdA4e&i{8+-OXq2&)QeSV7pGLHL}B6W8g9QVRB_J8hX>;-~CUryLObmXE4I(1KF5Y4>A8}+vwm0^xucV`2d|R0~BXk?ECNH7yBK(hIqm-jB?w?t<0|5ls$r6rzLG*()Dw*H`(8vi++01JI>?|o=LnXGfrw+b|FD&5g~OM+kcV|oFX<#Zh;kKbfoQ|b!Crc<NUjLFKZAfc7?BJb7gy8M`^~JS5XRmc+8)|_tXJ%Wx?-!?^p8NPKHJJ;Fs1R1r4H`s;Qc$HJPMB$m_bz)3Q->TtK9UhOk6g?5P;a9hxj5SEy!l+H8I<kkIval3JCKm7krxC#zg^_l0)aO=(w~zpH^pW95p2Z>Ij*#<H@dwT9E7g*q~p8zbPfsKT%;f}8JUVT|u*&i^sPr9)S_1R9{8QWq)8eZfnVK80oG2!Fi^J~AWQ^P^*@a(Ar_Um#U^1_$)$^Oe!buhfOn>WGE#<=57E!C|Yy)m~y~Gpc3L_@XKbk!W2Oz?w{=^)??B&RsyVOHGio6@7zRDPro*+Mzg}yPBaCWn%}WhO^}wgOlz}g{{adkw<HuI-1y&qX$9JUAnggjiG~J0mcT7=ct6c_6h)VFaR7hKpc=s1oCJ&OR{*)J~W|*%}5c1$YKW3038qxVj30#8I(ap6M%pbshN#3^t8|eF`Zg6WkOvES0u`U7`5)7#Se=29}0w=(cP|)AB$ho<+A!k$M(ZNppc=!^sLYsVG0oATHQ3sO-gd7;a`Qo^f2@yadrR)*4&%IHIw?M?~fsd*|t$(S<34hOjyFhWl}ri@jVX~#AS3}2YANvLUWNl+DCzDs~3vDf(kbf<R1Rkn>Hz|fE_OA7+>;Guw>adEZ7mkdI2{&@+ZPIDjAXl)e(H>T1+?tNt^8Rl5V&f_{lC1t&eNE5{}#n3ck5@oMeAMvg(!#ew`FZ()>*t1?B}@!AsU~yt!Am(S->A5>p*oK15G+8*YjZ#XFbsO}(#W#Pia^YIY1(K^6KN2c-ctejVNn<C(JMaRL$hgE4+17Wc0+MLq+8k>!XEF*Dyyn669<Pv2gwHCZ>Isr~2CE_n$WHj`CIu$=?o8YBi`zMN`-jVW9}Ed*=W<Tcdb@7U1Ec8t4o4l;sFv4ud3I<79J247en#sRdW+<%<IpzQ0m;l|O{;HyXb1hOyc1?K~-)y;QGfRyk3Xf3zNivcuP`t;@(8H`eG-9hi=ZEcas{cxowz7}cu4NY(#VQIkYvKZG9X8f1*FF_pKMrPL@<S0q$u1mSbg?dw&A4$NCt~X?KHFU8UD6>EjEpZcCyw*oCOpOE!T>6#lIv)Mq4ZrC|GqCiX9thoGC%j?K3#kl{edw)#xsL_P38LQme(1%K@_8Q^QOflYR`6K@4`j^;4W_Y>bVMw_2?C<+HxQ={Nv??dqj}oc?ISEDEMSf=Srz0xj#t&#eL0Hs6yYJ`lD2_ahaAsPzfg+Q!K27<cktfZh^2!@q<qxT7O-fjJ09NXlC<m{zFA2b*b#~nw)q91+fyz}YA1JS7wdt0h{ST_%LO*MgF9MqI<bBH@Wa}HW(|*UzTb6HUS!s@@q@MgmoG<ftikcLO1wgx1Xj(ofGJ2+{~&~xgNwwYdl@MWqjuz1ZcSar!Bdf3Z_Xptqr(jVXTWZwO+7e{Q1|<w8P0)M8WNjnwsD_=uG5x~&5Qst=5tH9yT<#xHd+(OA4vVH(#a$SnTlKkeC^2g_ES-7oQ>@0qfN1NGVrT;HJPb{I+TKBh0e;!uvEnmfo1)Clxr(={ilW+KATgfeH)<I49@5)-hV)~(YWhrE@y)ox<q38U_|Pd8$KBKjPVY`$j;>vN17mnh9}4;F4<A;SmcX_J>XxOKEmnfKUQ43b%f;J0TNv=nRqNE*Yg7qgVW?Ul#0SDr-?UYi1~z$2AAxBd-<!1d((IUBXWI~wmm`zsXsAy5oQwgsVrG4=0#cMCPT-tJj>-{fKw9@F^N?^-mH&j%tsC(V_1No_nR{arA>L~#i4P=PqYu_yH3_X*IjU-rA7_$>1oz?<eM%h8uw)Mn8#y&a69lNQ{XPhAr7eZOL7#EV*itB2MB=t6R&PJAR6ejQ+@}7>v1PEaK)DGBcDpcEt%B1vOOB8ZT_76I7JgEBBrd+BZ`DitxO{feEBc6NF=4;LE1fng77TjWnw3}aF-%ZU;zQ}68=ocNq`2QSwg%3fa*V_FOF6P=;~G68|dIqqic$uAhJde9;?PnB^@JU)bUG<c(x%VmB>6IfJu8H;li-cT4f8BEC9akdY%xtn%YY=1BD+;+UNlBG6OMOm%3`}g1@MnT-*Ax27y$20biDZOc^awY$i{NRn8ACm>?u)-~V&Fp!oK^5Aso`C8wpri`N=aoQGLmR+ZCwYb$L$q*>D&mflxAn>5V=NGX1HW_RH(pY>R;rH@W*EkSFAgAUA*81Fs-iq`{2{7o#D;*eX+fx3_=IT?i_>XEy*tAyfYeba~({W-S6m@?S5n(0DjQb3pJ1qEz4(br39`P@;CboPV%%v&(_f(-QH57?vQA`Yq!gB|qZz;yJMo}ITyE^BIfK}Y@|K>VG=9`sJc@~;u$X6SwJHt~_yw=ZU-eXTL6Y+cl}F`A=J);5Zz^8o%>HnW8*o{?QDc9Sh5^klMWf=ulU0)9}<k+mea&-Z4|33TFZ&<XUjNJ_AQ!<QiUO!)_qQW!y7=Gm(msKwT68c9ZBjB$iUI2`C24Qla}Bue>TS^K6hB6CXGnd~vzD^|T$gF1_-o>6x3*#y68<`s5x6=W=khD8~14|Zuk_?8IK9LXn4>mnLMu2ZfO`kR<g&ai%qh>>>14=(#nRP&~c-YY<tRz9aYQ?o4&B1jyl%}Ash^HZaphZh5(>~#q(CfH9RR$0;&O;L=Z_OPee?jP_u9HPRZmcsGRzs5mk+MwEZ1e&vQLsZtX5`dDH(X>;P3CGxZ5atCWS31LxBAqO0ju0jr9$~a;v<lMA8D$*bF>Xo^2aQ<%WIq}RJSqQO%}nsc%XI}h4RF?LMIYWkL~FVy@RM7*3o!KBvpQ_@`cGp`@>H7{1<HxB+2oc?$D*rZTMaF9s%Ej`twcg_4AJx0t${u@T^}_Ck_a!wpe#SA8Q5~`xpufI&Lv&pCml}El9E>^jm|>P+y@OWk}MJO`<Cg5aZ4q7N*|#us=`OI;8VC01~;_LBH_oL%wa8)S~5NVTLGvY{ghXgVn4;Gw$JyA)Ci3nV$LIzUmbfQL|Ai3(xx7EJ%eC(++|D}PN~8B2DlBoM$S-WD#(h#uD|mC_JL8yXy@Ll-z`vfR8YvLaJ*L|(CK%!Ux5K8LuqMR<P&g=ey1qwce9OxW&2%Z<$h-l&B0Pe*B~(|6O~U0OCP;{*v=*_J?Q@O<trPev7Q@ZD9%qDKtyqzf1{%*UH6o{dgmYtxTPr@i#VW)_DLp@4igRjHLOhK-8^RQ;tW3JogC9bW<6YRJup;9&wYa8Fa#G%TUQ2)*|TsmGy3lz>1?ID2Q8|K=-L=9h~NZM5uFvdR7Bw3LFk;2wHfQ@j;wS(y)+vHW0{m1z7|tm=P3Sd;wXZ5@e$$5_C#L<OvtYjX-#krmWcWtl|dDBRJU#zEiAxJRO|PP!IH*UDKAz*oZWzpsDh<j1$>Lyphg71{K`r<*Ad0ge590$je%G7ersh5A!w<-9+2uO60Hf_Tn;fKMe?tsx0T5YCUY2$O!M6B@G<Q>&Ek4Gs#Nhv()=x4Y03`2p+m68QL2w<I|h$b+hn`$p;VT+M_3JrP#mN>bu+v0y7{D5+C&fDy7pJ2mMqbKPbriJBq`*Am`9!b%@-MV<F`!qTNgRMz<aZk1Ge+*=BM6WcMsw@Lg$f89!Xw&7cwC;<I@YussPVi>ZP}5j8ybM!6N?uRxzvkU;d*_DQ$_T*=C$@lN%US!-0mJk!+9V6~-yBcw{E>)5wTvg{V78I$C@<m4NgfU5&-q9;J?x<kq(6>QIfLH6G+|3S%kS^7;9p+i;Dr%-yNS%P=wHSzCjnFjnkkHYewfOjZrq#o9#M0vcnI)e0}kV!HN2=}!4TFpKuRh)=3tRRRmgMMDZ>oe7`Wab|EXC*l_<6zVFFbH@c}`iMjnh4GX#6sVeHp42gOtHz~QMD1eKImseK6)@^M3F&qJVVeS_g}?sWQN(?w>*EqdNmk_6NIJVPgCc&zwc9h^HqFchl9o@9bPHTjZ>4$@bC%2&%Nno<z2D-_M2tC-gRkK*nWQjzE7#6VJ}$nN*%np}QqQjjj}MD(@MLca(1e=Vu`9*3jRp~l)@@wTm9}4@8rOqM^A{LIcuvq>Qrd=c;1G?I==(F*>e$22f(M?1`9LsqW!<wx=~LR!RTH3v6yP8m!@+%me2Se*FyKJf9I-;%oHOrqbTt6(Fs-w-aom|I{jB6%jE9pgT%nBRWfDyTc&6mW4sFuX2|nynR9cU_R<jtM6@ni2IwJs;0#khQQ62#aj)#(}@&QF=ukH<bPfAWNgMHxy_!IPOCj6_S+hdWw{j+0RayfEvSvZDE?_dRC^X*;>xuWoG16CG+&7v>1+#@aQVeAj+uN~qKBYmO}!IR{hgmRvu4Mr%o(tKltew%DCs^vihlo@E(A+^hY3c3)5=K8Y;)|Ayaq8^EPiXh%IF9d{^DZhLttHUK3Ij#@nm`k0y4^xQSOeZED7^u2nQe~`D1b+Xi5-dpWV3rCj?B_!gou9@KBo=~IXi6pD&jq>39y4PIlZik>E-A*BB&CL3Z<8(RnXK>Z7<J%LU!AyAp$7w)JPQHQOjIQ+POvN-q}=Yqs&%nK1|UMb;S(R(cwWXwDVtlO0W!M{{v>w7DUSJwT0h9K(Z2S)&8fnoHD?tif!!+jM&@!riH$hW4Lz&Gp!eC3!gIF0`o7qjn-aR|ow%k=2!VF|bhz(7F&vIL^-#YzW0M9*S3`0VYETi}qm=r|I@1!08_8o~qkvO{=QyW?VKXCX{$hWsYl=hp=%g}caKr`Taf7}MA>a*DX!2OxP&9`Qc*nxkBeb9;4Sp;wSzbRTog|Z>!{CT^w5+1+kzp5cd!UN*Z-EYSK-=tQTJbU+{NV@qFEXM!S|Mzh0`C=eKJ_yu!jRb~NHpqNN(J1DnO^mOh`plursCro1E_y+D=77rqF3e*MbOaVUJ;KTj1-G*m{T6E_4aX}K#)&3#xB3k`|7NM`o)uail5$WbAO|1LhY$YM_TNnrSYI}SfJS`pd?j@zl>)&M$UCfKy*<j)It65GSOzZ1H2Hh4L${3xOjL^9nT9gY~JS`dJ{RqwSKN*)XH)?EEhxn$V|X;3nVMZFffLMFP6!*X4bHh3m+TuoMm8V@o02`qMYeSMyJqH15hSXR>h(?(Shc=J0DE)t(bAORN2C#qk!^)R(@EKA<e*8DU@$)+Ud)5J~UF&Q7D&lKhS#q-{vRrh@Rh6sF)TTMM(f~f%@Ezj_gpEyKTY(DE|5dr-)h$(w+dpN0WRucTRj*{Q6oj;F+$jC)%JwB1$4T!-^DzsOp;I5IsVBK`$&d!5Oj0A18g=QMeHBT46JV8cd6WgQc@A>+tfeU6|%BIy4;mi*dm1;R5>Z%tw{rXam2;QT)@wwBvq5-VI<^CA&21$h0$OGSXAKYtI>Z%?c?I4`i$kE42J-3g98+a_{0@@D@xA4&V(dEIu!jne~fPb}fuEMkB?Fs4q<aLIuS9_=U9LL3l$P!A9{MSUPKyS^qO(Hy#WqiFrjC(;)gsXGDK`V>#T1uJjNWUhbUPf>=2E#y8EQ^ASqPxgNR8{7p<cKT8dF@mqi&a9}!KNJNQ64Tky*503MxYAt9#lXJp@I?7?5XWT(G5TdvX^=<pHlaxuY=op|B+Ry&jq4>|XTR0mY%TpH4n5(vI7R8oqQ|YR#7pwFL@BEtWenX^T7iWyPACVwx6rI|r`#PYPin?zhPlv!R&Sjc{Km#yeE7;`A*CAe~yIJi6!?Y1%u}fhA{95c%Y__imlvFGmu*I%Hlq^HJ(BPBPb@^vvbsUZo4wyu1Vs7XyK7_7zp*kjI#DSj5w^uJ%mqw_$xkcy+Z6a^Jg4?l;Nc@8SG@*7R1CmB{rg7UC9E&9n<Orz(WA{Vg$k)1=Aq8UlU{EFfM7q~0-~9~9KW`}XEBt~A#?3Fx-{vgHoG(#TgKP*>WXy@qTa^4wgofu;7v@1zH+bL>7?bB>elFB5N@4=|N6B!6%Lk=_l(}nmHWpCF?L79b_|G}Vopay&_MEhJ7;G|l5N$9Q^LvU|vCABdw&$R+IRyXi<iV?Gurx7`XCdQxjN~S@42kuGUk*}cU@_IGb}xhW7c(6Kkz;ELAmf(?`#04jI>rZstb`MZRsgY#dlJZn@Q#uc;f>wk3t2;MV|h2P{Oa`_;YiRVjlBcCos5#zn-j2P<bvjQb8SGGbvOf<RNKf*gVQ<3kuANzm~xVe2GRJ#>;ZMF>;NZvb7X#zHIo;z1)X;!cg{<@rliav2~T4uApFfoXoa@w5+Tl-MYX1fwSgS|FN=T&9R`b8hzH&cz>X>Qw!zCM2RA27C-0AFGNBBWv+RaHCJRbA6N3llVS0X?Lqh^zdI3{cxp!F_Gn_&gp=COHPw0i03I{0lCKHr}#TYlK0~yavR*7+Qh=xbkeqrcLC6#hBpDGjaIC1%4lED7+a)vuPH(|BUSf1%eU4n^KGBwoU0f<e%UDiN+@tj9vcivZCeV)A?R}-3h=(@fB!Ezw<z9r5hJXi3)65s<j`vtcDiV#4teVi%iO|(CxH?{++n*e4n(As_?L(-7$QV-mtB={-=g8?<R#@}tZ%^la=NxY`C`$sI?Yp2ZlaW>u`URe~@!;k~0C(}=XK>PosvB{V1ZfEt6nn3yW@eAiBje8adctrsq6fE<kdmMpoS~5+kF%NF)G4DAPe>Ps@X1;YAxb5dOypizZpCl;B!{f>>_b~)Apv?UoBrO^v<NvZ6%Hov?HHHw;@H{C35wWBh))17mAfgtFOdkATu+5Bv`pf3htbc(QRB}Smo=aD286-~{Z^PXZi<qRp^(q&SLKyeJP+z|$vgjEfI)<`_fJYcN#X}UkYA|ilL810(jiggT^)-Nz9}hyF1ODwJqciYH=#D6oQ3t@v!xr_Pk3Oe9)2S=T3wria^(fOx2p!G?BWLFAYqP3<t*Bn@AG5OIDez&x`4AU%7KMS<IY!7+dS0-c7H^|EDu>1l{0}>bdWN|CWCgOZcbGHB1N6;GG<)G-Fc}tQ+&0ZM9jdh$8I^4WOK9V&@?gh54vt)2?-@Y#o(y6;ed16uLSNB}O)Ay^xv8JqlI;|Euc%^2mzM&bmJfxAy92=>wxP@kspSq5T+P6z>mCMtqK0mD@Z`1g6ru&OvF3@}42ESX@>Og#S=Y%FQ!nRT-4KxkEpVRTTY8Lhc_l-<lHTs{l{k?8yc1G1``P*AH8$tcm*=l7;+z|+5`w||QH&}?&T@0ZeGYw8*W}Vu8-V12AN&jzstnm@cDPbEQmPotOkK@0R<ts`Jn3;q2MMzm+t5~2PtDnXxO1$M@n`5vMB<nwU>NLrjcHKY6O)YMvP0pQh*J61wn#I5BaXSrihi<OdpvmIrCF5*p-+<rg4u(XB~XhaFhF;Tc@R{OiWTI7>)plaskbwk%xl31wE1@|>8Ts9(30k3APGixjNkE|S8feTjv=dAH|Rb{5f#pf{x$9*W=@=OK#4#_=r`(JcL6GcoPzVA2|7zMau*(PflJ*OX7vrAqc*`&HcnJd65V+xMO|kMCv{^$Zf%4bLti*pNP{{F8*{QBj@I^UU*AQpNP3$@T)nP)`k4|v!9{ELKd8d?9IQ(~OC4hLA%|(Vr)-vm#Ea3^%GV{eVVja@Co)&$zN^sh@J8TTs!1ub#4sqXK@nHI$GH%d(f=`ntf>Tmfj17o1OgZsH{<agoD{^uE%8~R*topY9q%2F^pdm`rXlktd*hIG489<_A=J^O3Yt{dL|*&w*2=LJ{#p8BGe@t?O8eNxZzGscGIHL;(hpE7zmGERZiQ#8{VG!RYjwe8fw!cq=hGpCt>yW8_Za!g!;&a1f4yU8q-?|Th$AOLc;<fT3ybEN*Dj~@kZAFn6+wV1Tw^)-G06GHi<IyL&9I4bklHwV8b36HB$n15FgBTN9B<Xxo~TA;y1#ir@S`8Hw452l5w=4qf{#hrYNuRk*TKn_Jzo2c?Pq&=fzgY5Yq0MLjhd(UwMma_niddpQU#N2!}XYynWw=nrR^WE)mF$uj`ZR&m%6c~%weG~`OI9I$U)S^;Y9>XT(SRB%^HJs2L}BJ*$nI!pZimqm79ZcP%D+BD#j?|13`q65Uvi@Ls&1g9x}HmSx9V7KSA-OLw9nmIh;=l?1Msl!?GCqgG_%{6i7Re3b$<<AEkmtgs~EJVFbf=2)*s3wnluQnPKu3*(JMM-ak`1sL~pp_gVb}NH=)WlxU-85er^j_~PR6G=xJ8b|7=CL*lXskKQBwEk5r~=jSMF_ONgFZUQ4mt~Y)2ZVQ?J$k|z3OVrWt3TfcmEu0D>Y9)c^PbGcgIn-BryLmn_YE?VLr|q^lSl*=S^M14L(g4urU|FGu#1m<Z$jE5u85b39e~<bqAQ!B&@pT8kz-dtYi<JuyiX)bjqC1T5A-YN&Q7&+>V&H{6H3JYAEh0blT$b_ulTFdN(q7`SUa*yZ`U%J2$K-RWAs5ePMz}2HX`x@E$FFL?CQ)Pgzn#AOu%fcMO@cf)dl6VYVd>R@qzq^GG4K&Q0brF6q)cKQ@O$YB6cxZf;e5t@{?(Vl&Dn|{Y6{bFeu!Sv0(c#J7&A+FikzC^Y;M%Utq$HId4QxISQtgSeLJUrU1U#3(bu?B4v#0B4t0I+FkIY4I~F^{%UHWAH&UAZXrZK>rADm`JjS9&gTl&L%QN6ZeZ5_5*0s84nbanAl9znwjD3-5y>OGlgIq;kxYG(Q*XNhoDU;CA$A!aP|EHJZAA|j$ZMi&*#v9k5p`gp@$YAoN1#(Y(JyPeF7Blg%W$iLkU<OF?ze@P+M>Oi=6T?9X=!cmO(eS#Igf+#9l0eG~=Ob1iH3Y9I<icszxliECNY^|U)t?0GJXGE#lhgM?iLL0sS;iCMWBTJ+xj5^PY%ub|Q=VwSVN_D5Cb_@8mB-KH1ID$;a0UqCROu8^!8S`ufDFw4=pAC*Q%Zp1$kt(0F?nZM;?8mM!6)|6F@r8qIyWA^NI}t`@d>AAL?2wxwo2+ZeQ;98R)zsM4Uo+54l>1Y@&dK(c3xXce*|~|;H!5@oKe8?D!_AZ*Jcc~q?B1WJ~I`q&vPFCPu8gZvI5((eV3<vfCR445qid0PHgHO*9&c6i{u(JVWG;G<r-}BN<>N}7dU+{2u`flInfGWPIYq%NmqtSWDR+{EUQG={jZU#E$AM)Y9cwp8I8->fUR3dcP0kDpgIOg+hbnKKNb(DusXrIBLR0WMzE_F!AMe?oZC}Ln(7pH)JbwaPMN~fO6!|dOaNl6ZvY_Jj0sSRiAs}B{j&n_gAHa~3;h3<anF3>v!Maqm=Qa)vC4^1C$3q>e#p?Fu1)XC8lE7IfN-(a2qaoV5bG&fj~yE`@={?nk+{N>9ac$2%{2AI&n#$!5Ba~;^l&+Yqn~d6flw}x<~wIapK(ETeF};Ew_V9BiycESCeVj-CoVA~6j<gR(}){<-Emfe!3xG!17rm4LZ;Gn1Da$)Nds(n@8#v-!b#3k0@_g@njPE2?2Pi`y-l(*Cj?Ck0J7|oFH;($6f-1qiN(wCb}77_fkytz7&=9xfv#UhCGoBo%og(73Eu2tawB^8`a(^efs`kNro|&y_;&E{ow6zmD1HncFXF^QsuTwJ*$Zj+%EcEV$mo&Gf9lyh)LY>}L%f{awjA7@ic(yuhdjtGJiN-6(O#>kP)P&5jB|QuNA6``hYHT$EID|4;NpW9-8X>E#4#AlES82DK0!VpXy3wIwaC@7UilLB8E2=DKI%YU{G=bPfOCfjy$rJ&c$+Me^a2h53hi;A_+z*}3!NS(IOT58pIHtYX;a5fEfzDgMgR&~*N5WVlSRb4^Bs#u`Q#(>GZGnTlYN^)B*qOYdB2vmh)~UNE23e60Th^nSpzF)`sxTU47MI`GTOU#nzJ-RD(lq0ZB?Y*RDg#|RM}=mDzh#OBM-_?+xYE!?9<c`Kv&vTS)A>JZg~qr&GXx_!9VGjrv)K3%AbsqU#9;jPFY8o!|+6tLBb)7@<<m$Q^Z*mY<pBP=jl}g#j@=sZe3@evRpoaL1whGg(Mf}0=Hum@F!PwGfoR*I%~0q#axY&vqtcsOH={{g-Sj&1_kkhm9tB^1j}4>!98=7<^!31I$%UrXNqJ$=VZ;%(F?NL(4b@*@MqXME}ILYeQ(x-sGibrN6I|!`NVaD*ER*3)TL8EPX4Hpu6%(Y#hFnaZA=gY@4j^`-gah&UMO3sn=x|O#SRd|^}_j~=v!~6n7vZEDrN{iUr|CZBeiiboe)GJT?!dY2##59=(1)KNs4f|_kaCt?3_nBxPoOO_AZEzmJe!Kkq4;4R1rti>fELWDNr!We^@6CZl=PXlITQb8kX0Ebb?$w)K|^o!3o@l`EbkhIFRb>;ltlwzTqXz>R}EY(7PSxR%MYDGKAs04Mac<O@;0pHBr2(NF3@Z5lnGN>HUFcT7loO2M`V7F#CJUx>tRnWXCGg`ewH+pZYP4g^a;3t|7!3vI~K-D4R%Y?%7*AMtQlseQAAA7S$wth7ejdVJOuTCu9N71855b)DtDGEKEB3y4_)^KILq;0N*%UmQH7$q2#=Kf$>{9t;&?9d42R=N7^s@Egx+5H^JWC!~GrGA>HTuV124lV~WvKq04dOx<Q@CiZS%&U|2!`S)pm}F5#wRxk|&8S+2uG*H*H*EgZwQ4#7cB_k%B4Q(J=+Ed2dyTa&#gglf^~n2tx+P}3c)zKdqmCX2bPYtk|?_t=cbVow~Sc5-Kz4&u{dGd{%Aip8A$fm_>)_D+kxC2pnG_8ffq2^sHeIxLk+cfu8RqIcEu)3h+74{@=%>2K9I6$OqZI8*7;TgAy2D)i-l_*MXO*OKMFhn9O2$HA+mHsh}6<7-~(><SOh6LG-0P={JjFS#gvz&4VuBHejqV&qm_BG%}x;EB&*8B$fS(Z!J)!f@a|$DN5}3Lz)JGoH4bM07juT8mBh+zE7=A<7dRr2!mYl$jDs<{lZXzWe=)zN4J8%#Asdg;x)K_lO$>o;1!PB{DPy?HFUY(bUJLO#HU!%eb27UR8#~Uw1Qv7(+NWPT+ZGlE=mh!Y7tKR_hZ*-gBOv=>`jhveyV`%(s9q85UZ0n=>6-c#&WUW#SiJcyCK2{$>!-6#4|?+-+B|!eoODSv~=je()%?bpEje95<8*rN{9(Z%0yhct*#lV%Vw7YiutU{@M-gnWpSuiz(y320mb$xDNeW(R52N9Y6C`b*CJVzcBBW5_a;v>Ul+)(UdMuhCNDFk5Kx;47_b%I$x7Vr=Nny#&T3ZKI9rAOlnb?#RUPRi;PaHWR~<;|Mw#!zVPe(E%KP@5IDqz-wOxg%qy}hrbq%@zR43E^-M<{Ok(h)b77xGtJRHq5V-#34-}#5lGF}g$ajsC$NR64JJgNp{u`djJx%hhOT~H6w)mZYN@m#*pB1Zrq!WsU^2nhyJDDs9F)QVWcu3?dFAeqcId1ikK#-w@1P4K9d!}r4S>e`m&~BtB&WFMbo#>hcRl5@dX;*e(E17cQh|LcGpnyXq;2H9Cg$0B!6JZKxZs#%Rp)v*Ypn9ytht!D2w>%ior<#r$w0d84ENInii6_DHqWw-ofN8XqE=eb~-r{_4fA~Suu}HbpyKto|Ue5TX8w@d%%r{+M#4$n8)U}<;Wn6x!1kM@p()LC^AnfJfjwY0X$JU}QVZ}c!`pK{ot2G@rfe7N2z@tCHp0gapy|g>0sOVAO0A1jfm)`dF;f+#pN8?P6#k44w8<YpEy9HZTSHJd`AiDkV@Pa68b3T@><b&~r6X8fS5**58>bc!a(0~~_=?CINRm7><J;(_f?sgW!Tfw2=OXkTf-uDZAO=s~ljQ2E00EXt(rpwBB6Pb{O4s-#%sI+N<1T3iZ71hVdQV`%hfn6NN1>E%s@u3RJ1`w!jFVpgkuA$0lqhjZvLDNP{Py?4$#uSRyzoHCp)1*=;y$N<eyS1}7nfty@kLf#s@ti-2PFvABS!6ZM;_AS;>f2<^JvddgP3-XAk!#5@rRIe`>c2#Id)$hAAi45<frSpgTSNdk)0m;xrA9udhs;`NNPjg#OX$spBrBna8SysY)+Ib^1fG9f-^)0c>0k%F$3Ec_UW+8)h=`q9<NvUs`dJj7-l8z9%M_Mt2aw*$XJdpMF_`IOq36LmH*ASOR0B{^3%cc+i(~EGp-i!P)}GcCwSHx(XTjoyHw7Yi++EZ$D}m3KterE!5fulC5;3(=zVyngs!8e;*ei>XK?WVeP$^%MG(B(%tsykw<tA}%OGnIaA6qD2#HkL$kpS?w@)qLs#(p4R0}>W{aQ<(dxv9O+@1j6n<b29sP~ClZ#F|JjsnGXZZFBT_ev<p$&Kg{<opnf5v!%~clT+`7w~jdjpDA;>&GRSeg&Ms2l{Qq`t>ZJ&{K4Z8fD?qS%nXN6(HSMe|0w?DLh^HVZH5@TFZ7M)d&PS5e4_^9TzU)(c|qIYXGJyF?8I*_>-c$s4H9+8QsklP&*CR05`^^;?iLlK1{zS_0DH^Kwo%tEN}nb0Nnn715m_O;v36sIrxGc8#p2c?pXTkT4+xrLHfJFo`FvI5gf}8?QVb})_5-CS95od181EEk&|X~b`%xE1?w<e(9W`D~b#u;=>N;k8ygzL7c~Ykp|4W7Um}2nWGlus<ghsBdyRz--s`KGJpB{>=@ZQh^qTTZMcD$&)Sl{ob?C-542*!GMmaDRrz@6V0a8MR~=ae2bCGMqLxsd?`Xb!b5v*9md@03kees%Ynfn?pr>4Z61qg}*Pn@1UfN1)C9OHjRip0^x%+wOQ${*Px@(oJ5Zr9=cY(%LDzY@s(@pKXdE1J7%hPXtXove2j&sZ}D)2_Fj>pg^J$ke0MkZmTIY;Qzn~yT`x_P;$en0mF`bHHa8m$U4aODY<LRjsV|}x0E#9J5^T0KLAa>K>bz;0=7tEq7t`EXUr$gRrEq|$3!o-1C#;+_+UWtA&JCtj2xZr)%tKS=iGI}yw6oxqn~!3l{0B6+8J|w>G?2P^qGKHs#a=>oF&M+M${#r8EbvXq>D8%L}i~}5Pn-b@3YCnuAcq@ISDTH;L%hY1cD{)yDTC*1rwdG`})^p&!RG!Nz5v$-rh~nnbpF7&?Bf35x=4h8z?#tH+0tSM?feF<XLC~aaXE+Om;+t1d3g0KS{9A5K$X^QtNWC5jgIex4?H*AI1{7C{xn*b+BK)wWVul_c4mkX<_OkN&~Cryhi|gSEo*7?@Tfyf0IN+1&ajJpVFUdcRC!J0}2G*13u}S{~j}>kw%8!G5$03DPR86m(DLT?a4AeJLP_d-Te*cliwcWM+d<q?S5uTC;jIxVbjU4eNrl6d=I`Cn<;y@?D*a{>?zWZGd^d?Qu6D_4rfzt?<jfh^k}m`hctdWo&Wwcx<BTCzK1kYEnHY+T&T~Z$k9LFk4h=pwDaqK%+%?_h(h|&*x%A0_WU@Vzv(->!+vi#<)m^WrR)qb`re$eB~u6?H@637>5I=TWycvkHVC$}W9)Crk}{Q$|4IIK+K^vjlc_g<H)WU7+h6{J&WY4%^#6X`&F|jPBjYWZ-)Z-oQ&QT@l-a$fU-J1Q3dv+(V4&bGREI(Pj4ar#l|5uwpk!!B9&ErR%9jMcB>Mqf)h1lMJ!u^-5vseb);=hQ!OFfspHO01?yVnsAU+uVzw-5g1w6RT-EFlF)rR5EIbI>jl>Y3qN-JspucxIxE(Isp=L~Scgbf)P8!k9lplAf35r7N91or)UyUS*0nv6O%3ksB!IcM3v2^4}&elT+P1>ycvP1Wj>WPxWvtF@DD$6aW=qY(g9SynUaalSa2I9$oy3@@Cvv>nqc$*)Jb<1S1jkbnmkz%Ve{0>dj<^T2^(r3p?U7{He!cWXN--M+OVWm)zVuk4eE)UaVBe$sBk^vHtoG^$Q5xge2zsA;5*-s7u1O9F#Yvs5q%8O%lw!4fcx1a`pyV0j{76$D4)PlsYZZo&HnR|%116fTj@x-Q73Hi77fkf|B>DxD6j8c<+-_&||?2+BPle#1E9lTu1J>C2AZk>Ptw3g4TNM)>hL_2yVHFCqnuE5pJF=AZCA*)mExoi4MtQ+~63vV{tsAHx~@r^`s!<%8be)T7UTkV^TYoRPiZlkXJKD;{3ppkYzbSRnNF7vbb($x_BRsq{A~M@Z?MPa}ks={}Y3-zkjqzu`}B+C3>K4T2Ej!bhLO_$z(J?+53~@7esCK9=tgvRq12&`SXsGA3LZC`{mBKH8l+QyJy=d+gjEUwjCqe9tNWKe-e7oc!jS&E4%ZN+=`brStvYqaCL|=XXJIuPDF>E;OL%kfE{RLSy=SH#7U2J}HgNlg<gb*&Vt=-uTV*$w=YsC>J_~Fj5L*Yzle%V^5cqAIhIg;SatQK?0@`iNjn}%B_woyJwV8bKwe<-?*K(8zfD(-Y0KG**d05X<*&oRlKYTPwfQX-QSO!LS8Ckb5Hr-(|>-H@X-h1PspPQ@<-UTC(qas-(lnjX}gS%|K~*Ac}|8N|49!L3Z+TZk~o(|0zC~gs<oA%D3qS~*tj^a8N)$R-!89Yp-2?RK`k+H?e+DtsEYk}3#;+Py5ZrWYsuTz;)9e^53WbzG>W?G<FYIYws*DCu)(;x;oyUfLPDe(BI(S_%-%;eaHya#?*b-`w9|i5E$8zHSEODbti88h^e9yje_-kWvSme}Y6%NC*Z{MwO4yN!%eSrbx<#F>=GLUHN$bbf#>&cTay(|`mq^9q);>U@_~D9hw!-)qh$A9-gFqn3L7)ff*zKMhx2cEnj`9LsFSS=t=FPot@&zmGD16b`kIs5`crw8D)<=hmf5qw1>qqT?Kv`<#z<QxLxPWL>22Tk-BMPRm-HDD4Hq{P>af|?j>iLX>H0}s=@a-I%!krXbXg#m#aWY3TX_}<4O+KE)#K*?QK8Mq4h=xX?bTCzFk}75D@Ki^!aFAgoBRFxu`)g`?Nqz7hzn)w?c~L^1OqieZbJGUxNuEqRAws>wxQb-l)(?uKSRbK{Yhy&HZClYtXh(!5N{KdcFaQek@z@ZObdjQ?G^*q>P{<}{du}h%UTH*YQ@&c^-C#Q!Dg4{ra3MQOcCP4$Z=zI}C`BJ6R)oYqMZ}PfK`E6|DI5(68t}m?AQ%ItX(GWirQpht0l^_HwcF7N$#isxFbxN?Fk!;vsW3gv^G0to=___o859h*T`G;rn$lgC!r?gf?FUC)k_^mMiCZ?+9ci!)QQJ3WjYZ#8mWJY6`kb(8^h>|+@*+}b*icc`%Hd$OI*GE}jB%u1Y+P_${i22p(@~^b=%!RRO+&)9VjP%tA}9)V2!pAND3s6A;T!#YcY)#KV|T&V@40sWC@7jtrh-(TZc^1s1SGx_k*tVhx?pq3xYSEy4ktrpXUELT(oJ{KA<JlhJNj5B-I2DV<)GoI#ED|Fj|&B5G)>bqO&cg+Oe2+p#&$ADoeoEZH}t+R(Cu9@ITaR^@91DElPUTlil8H;Obx}1lnE(5a$|7tc1r;#(9pF8rUw~zdlB0N71*(2(h`U?op+0mPXb1t6*Rv8_ni)KfeMT%gQtL#frS*vre8n+%Z7ugyr+T+cwDG_Z%Kf_HM~7`12Q2U>L0K>1ZIbaE?*mugZw=LlW8c$_`0KqumKD_HqjCA(Gg-p#>D|X9tT30?r<|SF1%%W8W%LAPNwrSHV7U-0OVtd@;&{y%n3IH4>ZUZpF<fLAVc>#y#byIC(5Rb0SfO^H>Z0c>_jnQG))^I;DOY^X7svYoR1@vEGdlroO^nN0SmH_h(aC~SU_0}QE02kQkkHi4RpQjvk+850ti$oh&`)f@f&ZWdsWT4Fv(}a4}|ft#YXOU+G$6ydOB1dQ3Z+oqfS0BEE+q<TrMCGsDYl8NNNKK(brX-#a7Kku<AP7cs3r7#L2c%8%Y*n6{&A08dMOR5mu?23Uw16$}xXfR#nvYo@JCrYMbWPY{M>0(?lUEv$FrLGRnGIC&YrJckQ;<c@LduvY}oXNFpi>7_1Ns7(%3LgYs};Xm;36!o!cNYCfcEI~f;zR1@k+tQ3;f(>xO?Qa#NRn^{|3Z4*=pNhIpHwnNmRkt`L~u*I&$LN2UoErSfIMZ%In3F)dDW!3CMtdNQoJ9b0Tfwh)_L#CQ9WJAOvafL3Ab&KP&Ci?JUV}q(Z)X(SBs(OiFSDRR(kgH7iL-kOtC2>MJTxGh1^qnRBf3x%2)%oYN%3cLE(RN%b3N49h(_uBLR-^auLxn2Zs8D&R@LaoGZf&TmQR$+E;@;QwLxtU_upTN%O*d6#8x=n)-bPg(@7vmsx=ZPkAQ!uz``B$fJQf3vO2yi}+wVEoqvSGv^9Q@s65guH1>@3ItZ3e8Cfo?;JS)+JwpTNvvE^B)5Q|0PX94k-^xhFxP3YPY$OznL-Yjbt3GMojt~R-(dU16zwjZy&Dn|lhN)Bg<1<O7i|9R8Myub3TyIwdod%JXh`tMy(DwH$`y)Aa>Y;mlrrq1$7V|Glf5g|fgRoly@qN>1eA9g)Rs(eqn$>$nL_ic}7QYKSobC-?~-jsx$?z^UOy@G=M`^Cu_xcFDU_O?D-B@MeMlo6*tm_O+BefueY@tpQ#+<wZ*;`cU>P*nPENsT-egB7r1O3yy?FKiWT!Ivf%whQF6H=nm=>ZsiZo7sVA7I3)6klTZhUv$t-W(TA52d&w19nyc_kUr?Lr;^sL*?A}h;n$F=K#aV$i7dev9c9&Rk@+CC4kJq!{V=jyP}01?86k`vp2j-@b8)URs#G{$N2oNGMk7UwMRFOJ8C|g@ABy#=`HX1an!=)DE+)kgOQTd!UPjo@Nljz)zD1_^31iRg>6)iO{<t3-lv2{BG!5@~rSuKHZB5%w7}Jh;+jEdxLK-Fczwi4s;_1=^O$(-i;V92$17`$7yGKYSoptTio<{QjgROA{hS!rk3&b%XR8LgUNoc+}0%a;Icka&xKUPn&D$A<t(;tgJlaI&ssW`mus{T~SpW2eggcDMAWm-M9Vq2)u2trCF$BxfazDPZCl+HZ&BR~K7CZtf(o!$W%OecfOEK_yPW{oym+{`wQ5iZo_F~Z2EQ#Wn188zQ(!9KMo6Ib2J1*~G*XE@VlBaP??g-ok%!_hJmUeacoB#WVAEmD?cbuF0Y`7mKC%P4DG#ygTg>WIW6Br*GqD9hqryll{&I-20;nZ1C~d>RJ~yOPF1M`X^4%8M4)p+Z<H|BXo;3~STWfo!t}CrU^_G7jur(oAGm%`}-0A2v3mT1jM<1l0k<lTn$ITLOEO+L{Kl*+k>WytB+*s2y3BW!XrB1z)u$q)ojxSCd+T)F`WcER*`ta76>6IgaWEs%j>N3=}MEY{+ooLZicOpiq&VG|4va=G&V5?$)Fx3jMYRYbAPK<P8-1KsThv{m7Vg*lca23YT^h$<Vh3>MU%^4WY-&a%54Zu_S9jaWR3ywICqXq?$<hA8TX^8=1qi{;|aEetMuJNuQ1oNs@k6qKA+q=>kLS2jParHrEdmTnAMt2@-FKrv%KC)uSwEwVT)brq9*Llk;4*u#I<1G;PyeaD(QyZ7=Il76m2oXw;`d04NtyEunGIJRa@RTIi~wijokjLK_>cMV@sQ5`{y-3P1oszDIv>Hp}nml+~PJUk#)mvcDwG_MFD|a2`+c2hq17f4n-651eFa&>}ZNb{Gz}qE}Qi^xim+*lD+vSMj>T&XFs;QAh!4oXvYFosu?1cULf-?}>C|t6%#zCwpuPw|Ge@+mS-&ge&>M3;5zX>^R?>ul-X>nHTf%h|GmWTgVFNS9_5o1u-4Z^T{5oq8;O*l<PCfp1&>kVa3HpAAv!ZSlnjQJS5IzHMj~!gJo(0HerHDw2}rTp6AgjnUpo|w1f)M(|!r<#lEJ?^Xdex6W6;0Yb8~C)Pl<<?P^zh79Na0<yA51iLB>=;CS$LNBAx}=IU|RFj7Bi=i{StB+_W4HBE@sKyXm;VSmUpH0mV5mPlROd#xgFBOht7PK+pEY^xL&W9tY>N9M3B29;NNuJv5iQ#GqKOXQ*YacRrRYL>}rHrjBSq;jcBEQpm%ND`6#Y^ycXY(|`ErwL0!XGd&!XdyNmxlP8AiCl2NKw+e#qqPn(Xj_9J(I|e1L>WjZlyO9CNJMik5Lw3Iu&8SRVu?bU1zD;HWD&Y*NYqiK%%o0WP1f#D^$kCbtLwc;-#`C$g+wZ7RThh<VwSj+<=yanK@n^bQierz<$+mfUs)s`Rz`K0fT&niE96mCR_LShsIW_9kyxPGv4wiMs&<JiTw1fW4OW^8MQn>$77=Smq@Q=_au2!*p{koB<WWN*5f0?88+B^pK}n(w+bWd`$fE*nSPYX!T^%M=^>`9;fhdv1hAaZH)~KYn$t{`z0001hfC9rn02mw*$OQ6mG#E;fAW$SfRKkhUN)RQ~C?%ANK$3wOXOw}&fC4ZuAOr~l0Jar~Kdg0S?Z4)jK~5J=KBg(|UiH9emHv)TB%VM)EmuHQeKjWWO^i&g5}|DWhRo&<=`mQ)sU;Az>4hiB78#XKA{FapV%NDl7P&jNMPiW5W3zF?DK2d>n5woRO!HhK2m^Seo)PaWRA!c3BpnbvXGL0Z2+dVz8r7e=I^IIryIFurW<!_~-UzR0{DL1nrBUUJN{tOwAzZ2<gws9rO8vQ$sC0n@&S8(_tqh$1RfS8#rF^a*5EfW~>TT8bD*EM5Uy)K-33x?NCZ=e46iG&P1LdU;2TX}A+&aI{Rb(547B6a~nnmKQ6NpfnokX51+m7W02Ixbq^648{wP&D))G8-ZWk{ia9Hbn`p@gQqZKnRTa!*Ln4Wa!+X(LAW$UmpjhD{YuKyj(;;o51YEfly0KnaQJFpl|9_hqii_)E$X*@_aB`H$+Nz?%oGNqV!;XpDVhz<3IOJQAqO^RXVS50`_8vU9TPobpCRLLXqv`-$=kF|`}u5^T%J5ua~3<*1T0kwkiFB5Agm4+Sm;5^_gwMVKwpqz=vTDSh$)yTu8Zu3orZirunUJ?I$!y+QdTH)g&WT^5wBs|u3%)9BvD+e7I>D~`fUd_bObOa8-aUhA9S8snB6QyvGZ!#hX-F{`wFW4Dt_&``bPLx=)&uAi+g-51n~6-dsYp$m+~FJ@SO0s;C}DqsZuu~_f1`286e3T=vY%Q4WS3S^l|tZAHTlAzvK-Fd1PZaeJicIT3hAPZ~Dl+97Sj9m+Obn8JE(Q-79Jqt^T^H@Tg4TX>>iLe=rl6aq?27U?S1l;_`%D!gKAgy5DV!41}4J7g8*2d;J(Pk95=3_jC&8*4A3;h|V9-HO^$@Fb;*YB7Cg%-7T^agv)eWrA^W<Wo~PpaR~j#f~@PJfq6q<s&PWlNMJTUU~9C-IfO4^^f>M~8Xn%HlLSt_I}2FYs*?d5ewqjE)Tpf!(0+Xc4G7=%gRLfxu*89oM$@ol0&E8eQIJOyeF?SS-06qHc$cAXfD}brv?qzq+$9PhXFWw_ml$U*y-I{o55o8+AR;<6pYKVNr{2ho+a9JC2#1C*zQi`qKw`#=^rx={V_vZUn5OTz4z;c_1#gUT9&Xc+%@v%gLzlO!CGsEw%{?7y41*1i6WnjThTGu)s^M6;H8%2-2e_NItifZx^>loqj*~<zl&EP&@pNDm(}%w{ib&n_k?_f@EiAmHfj!LwiL9Agc0`U?cNXpC#Rqf@O~sePf+>@A$ShbXhQ@kiMi!2^n}^g6#QKy4ThCcXmm+4!m9B57YDKlD@rM(ryXl|8j>IIGRTyrZdR7Kbyo-a`Cv>RgUty5yfmL0^G7Lvevh5cC`;J)~!$S!!m*?EK<8`Ix^MQPaR;hKXxQ_E9g?6XRHFLRE*=34In8B_@J;tzNwU&xzKg<GcK<g{#D-&ou^5PbDtUcgO+i>ztc<VnShqApw;dpAkp(|e^{)4CB~qIj9Fm&Po%U<0&F5D$q@WdU-{!#I$s*8^j2h+d$+QglDH(g0JACGc~}A3w?Pdv7MF*>o$Y?;MHM-sP2rK1I*)+!Mra7;c0$`Hl~s9)z7vlq?>c6?m|GDQq`RVcXObJR%=t^&YND0{;M|9!53`Tb(N$q3V@JueaOg52qTrx$zXTflWWxIm=%1m1cwz7Ig54`v2Lm#Yo-ZGA1=P9C-mG>%;=baM45DQGk4+{`ayvor+6!>^DnCB*F#<mWtT@QEDl8Hd-a-3g2Tem?TTgz(WdN(Q+9Ix0i+cu6;%J7TFyPep11QnhUvMeIUc-E20Thf{h{%<=(f=z;jYG|pn1(0u$B3Pb$3!la<&5t0p<TYqR5ah<XJPwew#geb3kP1MsYiPKN7$AhUY{0{15VPk<%p?5g0C=KmkH#vU63zbr9k^L^3<x1K)lmwWQ;OI;T6x*hI^{j6A{{2J(k41DZ**iL_G{zB*{k@Q|;3`HwRSM#;TKHGPySnlv2<=Vl_s2uo7tR6l!mL%kO%I_<sk6X4^mQ)gYn&oB^UsGeEs!{H_(73$rMm)TU8c===OUgWI&m{r0qm)B-9=Q|AcPtiBQXRf9cc#!yhRX9W#=GLgMPlGE`6GvX1~@*UOCwa*x2CkioNS-{jlg$o0;XoicN&)*~VbhF#*31M4v&j@s2w=|~jWajAI32y8!B!x&=8vyB*up|Lhu3^dyXW7aZC@w^Sg-UIK((s%EgWGI>k}`Pc1x{~kF+3z6taCkqt)N%V2>O2$;E;t4Tp|kR7AFZ$EZIT$Chmq%(B<YB9AKiH2{dUCV*+;DRTlk4YMbZB5h;HZT#Y6LHxLj5vGZ2QArv}|cIK1qgb}11Za0jLI#QUu9iw|H9<0kWx~g&);pDX=D#XDJg`}$pg>^jFTr``Q?{^p>ZmFE#u`lP=`7mD@gVqs7ZW0fXD_2*;m9!h4!;afhmKgcact6?9IoKx3nTBH77cp;~sc8h=H!o;*bKH@JAs%Brvdn5c?YO5jGDf@>N;IqdmPq-nxSksFfb@PZio=<XJews#n-GmmNb=3nlX+?|gPSgX;8Ex$GsimCGw&_fHn}pAOvp0aqG#UT-Eqmd4lHPnG}{8P=7+32p1WXGY=%*V;6eK<(*MN*TyE%G{K#wl8O+Z5jl^xri9;+0dM{Sljx&~bN%WcUSoX3^k)^zgQD=gJj3w<j#HLcq!?-&=7>~Vs&og;8n!7x4*4#U&8wKKYT2`qgrw7DM=oy!t;jCET!lqTEYdo6G^J-=vI-yU`y2A%$&4i0Ud+TG1dJNQRRJ?#a*CAKyTF@+{$x0N)I?8Qw$qalU<Rns#m5j;Nl<*^qO#OIn4M-s+KS;+fR;;Msx|J}N4fD63!{D|P6DChnH0n(=?asjLj~n42saZ0O<fu7zj$ZASF*wer+=o6n>W9IX28^nVv-T(~T#*gNCsGV7!Ju-Rtd^8<!8)Bk19D#}ZxkXV41_l}IQ?LQ`=L@hg(Q+45a5Ehw%fvMq~y)W5Ikrx-wHoln>P!2q(>rg>1AOI$vJ}DJ1mrqi>zpzcOjUi)6W1Yu<}saom$hax0APu%2mz;$s2LMKs=m`l&qyDmaKc)^1VsxMi?9uw-KC=2~kUC!bl;1JRp;}I)^#MLY<Hb>6JFxNIs3AaELjSFf$GJa!Ufw-oG(U#zf5runc^m)axZp0KX)YI^t6_)uf8YkLK`rzKSfE2~h>MN2kB`$nT4CXqX5nRed0Tu&8e>_BcbUAy)~*fGcthu2?-*<_ZHAr}H0c^B%3|W7s88-E9Trco2S(h&pVG?LwK*M##Ygg%D%k0N%u01mxgBwo2oV><(~3ei)NRc<J%qF8^lR+VRPLgXZytMcW1Ul2hXUQT<Zc+WyaAiKWHYavz$zS8UR5hk4M4t49qA)uw1fZ01TUTV4DMh$v5-c?KV4!Ul4VJpPHBZ+=80h3d$aWbqC;AJvwgJ3$<Rs)Nj)Nn`h!xV2=*sH8+oABZTh8iAE^64Bo(y-X9KLA8QKQ?oLm?XV2=BO3^F)lnN%-2Jv%Cl(oQhBO-qu?YtVN{w9~v3I_Y9UIT@DU$I9Fuw>-<@*SegcpuSb#v8K*MLR_rvFmzuseYws(0`~vKsyOTEj{2I20JJfqelAN?xizE6VkZ!4Rc;xWIfFmEvi+qtZH5D4N>j0v$n1<Wv&e1rpQ%D#mJ6Viz2z-Zr=^Fu?BZr5#)X%z)Q0MY`?g`vSk|7%ya<XMz2k1J#H^ZZ2iP@AL_x_y~jm5_4RLYt?V?`9lC}pJ~BSjf3Hu!{8`)D3HinMJZ#8TD~Wiva3w8$hNDx0-=^0f$4=JWiWM+ZcEuwdKRJQY$}u4R#oa6!yON51>gb=two+F@YiX#<)}T`*)zG)`(08iO8`<}snh%o9NiUpGj5sKs0wO%Jtaawe3S<fgNDUkdxdoaBEE2;^XD6!wKP`v#?79_PTR8{*U%ECTb(>0b~hg2%*!}AzMo$^l6H>RIwtjTuapn!TCwNOLS?9&NYRlHA0qi5cRKBW>4a{p)!{{7^|`ix2lI(~1-N1NgQS$Zn}bTxQPx~Wo74lD=1(C3X3)i+!vy2ipb#!wA&{(R`4$B5jJX19D+nA9yUc;@g5Uv+murhPa*c!}fPK}$J08hdYu}J8nwjQdxPMZ!5>nK$Yu|RUGFWO!-BzuI>{Tae*;c+rFfj~$0JOZphO_BrH!{?p6h9%HOH(=2;7pQCp<iLN0lfV{3E?}|DNSfu4#szuZoT)$3!bFDCOM9AzT^XkKf-P*`@`tHj75vMZ!jZ~st|}6w1H8UW)q<*gOi0*q<fi{mC=e=l)Kagd>2B><_c<q%|laNG=9bMOmlv*NyzyS;JCw}su;NW*6XTe`oO|$Vo-Fv&VWLVDVA|aRLyogtYC)AR&iBQ>9Dv&h`iX_hGiXqK;;P^X?@NW?G<@OjEmop)FzegRjHb~p)n*;BojlMCu=@~JIF`X`Dbx59*k8tCWtTUIXMMJwUzSGAdm4rI#|OLX^v{`RdqHYO^XL6xjQjS;RdifrO^9b({n%o+T)WcEIpQqL^39?SwwxF2y5?a1LYuQwU&G|lefKftq1(()e#ZD7D>55x`R|o&}IL4s<I<IQ%HOFia@Ma96RZ6T7e)@=o(-N6nRIgzcvUL?DvGNzRVP%uWNREc%-inMlB8UiX7;t!7|Ov9oNNt?14H_BgMe137%9uM{mh*Qkl@5ts;ShqL0BAU*@)2!VQvy8WtURcLFqdYY>OhM8EJp!ZRgQuT@46?HqXN_aqGLBm9k-k^79lul%{s4njhIczI0g%#(7J3P)EOOW<+D$kGa6WNYtBaRmMr!K((%-sq8lEu??(F|x5ynA%5wcJMw^mq3G`j!x_N=~E4Ajb9W+t&||hGI;z>5Mu>ITw=Vj;?<7K*<Ev`RGRQP2*TN8Qki*24(NxxO5m%w23nZk4afywUgk+K4FF%kI$4uEl(kqS2H<?;OGdOlBNi|;f()`Fs2U@<pdlj|Zv6XQO-0XO<&Uo>=q|9_@lbEN?b-Akd8K7qS=}*y?g~rd&!c_6<3Y2N&}9%9$i(#PISb3N5L&S`30N@yDf08w(bpv%Zn4ZUAb}hv?V@)$BT*-6OQv0VXM7ZtZO87ONi>kq`K|25QocN)JTrd6&kIYr5yB&M!SqgN3FjNV+Ctf|iMQ%Nyq_q2pvgIL2J^;(4k^|K@KvJoCi@I74l!Vs#sC$!6u>oDa8>CmqS`9-)oIiLo4jhLm#@frZ;Bcx93kiy_;aD|y#60~7ArJNFxO5_5rz`_!o7Z04*lKU%-19eA~pr>Ejfy>Ejk-53Usm<l54<Qi4;69%h%VS<%cd@ScmUyDP23m#|oZQNGe559)l5()P|n9ro+029K~p^w!*>{^#_4Oi)x!%DNy^6hdf}*B1GKTc4K&!6LrL~Azhs(inL`#n^a&ydz6P+*JWy<NLMsf-%!F*=>W*S!X-<oTGhIZ11DQ=Ne&ev{a|bHM?JaQl7RQVteu?{bw28dO8wqkLM|7;kUFt6{Zh`>gU+2hhTs7Nr^3eVWNvF6NpuaD;?<6al2vhC;Btdv9Q0V7)p<_F7ut{oQ4|^iVjlLtyA*T6a=JN?_19oFg@=${%KF_FqE|#j{0S8@_kKA1Zi5<s0sK=J%JTx$tm$tY(FAltNPw@O_1*ZY_SuLDktB$l-;+c#7=<xenq0Ei_;@CB60S)ZWNvXWnm*66>kl#m?9@}fxi0{cxEfVqEf8rLRf1e*<3Pfi<SE&=2B0ae{=%I^T$skPU(A3fwv2_gkXEzoX%J)+ZG)v!^E8K3DK<{cO=Ex4Bx1I&S;1&brJEVFb!epOF^dZ!NazmJYNO;v$AlBkl<>Yu38(c~d>2D~2q%iTlR!Ax3p4J6(J0v})@2=^DJxGfkz56TH>2XhIiPv7!8D^XTsCePeFWCAsffxPMG=3jDvZf~6-%r>trt^I>0nH3jbTp*rwk68z6y`CpB*?4#Lv_TJp`|b;dDsircuu-DJ*zs?usp`?(Z6S#<`Dyw=*mQ`PLi)4b275>#J`gG&Ed*{nd$sgW&W{4(aC3tG)K<o7QcN>TLChc(_+tU<z)jHJ$($)C0)6iy4+lP6@9i8h{_@LhH%JPzPdh`@MkCF-RtpKDs_!j#@gb1Epl+YVykKw;JpByoqOEl^{Xq_Mf69oMyhQ7!w*7v!Q2Z(5|QK3i<CEF(FV{LDh&~>hW|r;5y|;<!#%Sk$_rPxybf|T}}7V!N{(LP0s3Z`(qn0bp9W4e{{7IApiTmqqVK%wO7GD{{crS%UlTB)0qY;V{9BZmCcsJmDW7?4@k|lwxI^(g-M+z)p1L%Q$_l$j<A^0+4$sC7Ir=cR9rBU<c)R3Nvosd1KvgFTJbLht<0=YmThP}ZensKlmSRi?VT%AsNoG6Fz9S$9V6k|ibb2>JRN9gDMPr+9R?$K!jX2Wp&?%W)OLk^vlTKSJtgBhw)oYFvzwael_s?cK}_fJl%MP*+)Kd*5-0^EY!xX!2^BCUCSzWGm2`;_>ujfQHNrii5GTV_!~+zv!iIYw<?C>?$IKS~w_M;j)kXGTfu2azR9U-!SY3c+)Fn0pD2F^`BV;C@@@0amQUXbQHIsO$#4$2QSP|;^XT?zfh$0QPGLaF`5Ugt>Hs!p;coXK@#&cdGxZ%8<9L@{>iUvpO*}TM)^Kvwar@g$82UiipAwc76^HO}Dl5&(#A3Yu-u=%HRc`$=}V~9~xQHFf-CI{FXy00^D%x03C5o!~aoa%)!RwP_JLHW{M%!+P;AG$eU#RJkDeaNkX+0RZ&;1yd@P%VtA1|sz~P_UeGikDxQD|;EbwIYIw`5iSkA+?+?PpKmEVhAJ?gI_Z$q_P?>NUM^SkK(442mG(&7z7aV{}0v2$_Ez5&7^+Ykrr>_aMmmj-G0R?)|9i1w0GIq=$Q{n!XrWO#Tr4&QOe4liA0BIU{(;Pl_yOa#x~6A6{1YkN^K5d%y7&dVQq0*6?Pbm7qKB~u|^s`K&w?dMZwTIvE_Zf_kBJxpfyF0q^kz?WhSA&FEi8Yv?Q0+e=pA`WfbM<-nTRD`O8KQ?kKa~yQv|w`G6Xm)7dg`y(!!V0cC_&5Unb>fCKa3$NkVJiqj>RLg6g*N84%G<O#Yk^K*Qim}!~cD1cr-oqDAQS;}9F6U4x7jysb9j?yh2zY4TePGom)0~GI@Hx7ENnOTf?H9_8-4#=$(sy;Ikzize;<$H2&jm(3hhGNAyf}Y=^t5HbgGSC&+Q98%G)O|;>-*|8Z>0sJ%y7agTW=mCs9Ee^I87bD$8y4o(g`}|^;R>Q@6pWncH*)Z4r$G$iW}(4Brx$Av5oiP+p?$*y3#1`7d=7n#C^^Wx#WqTpPY4MR!}MhX=yzqvb+?fkW$pPtkBpp~5far;Rm1{Q>ZqX-9xi`PDH9G#QXN10OsuL)=y(J~?x`MyDAdhxQU+!v3+TtBS>S=0E4e(@DEAOddkZDr(o3~$L&N5zR1m((;Mv7+V8fz<eU)3CN={J&n@I>-Q~qju414x*B7;_9tx$8lZ@6O7w!XnuR#I2uc4ChvLthCBW+-qg!xy3d236KGo>}@t^sf4ACy=C|Mw6x2d7y4gk?)#!?i0x7|BG=XkB)8$BDAx{*85@E@+iC1)lnmmC>U^$h^EHe0e8;@c&sVNWMMq(7w(%B7<f2{6Hy{KIW@<ktFOoH&pimQk8WGjKhN%oFOO1hcX>>=#@?)R0A>r*=$2c%JgUqHZwtFeCWJ&L*vQCq#@+G5DhsLJy0D!YF{lDjw@t>QiIct80|+^VjVzlrF<V~vjtsO8OLb4)2*O}!w#UZ#Kw0qCm)@P|K`skYqW2lS1p^gknK4WDs3Hr({)1t55M*qfVAcP~|7;vaosFY8WN+vttg$bJXUn#X+zN%`s<1!S+i=`HYuFX42xrrv$|?|<ny;L<lKHX#oj=F^l{K3p=;K+MoFzf=uQ%YIzhJ&F-G`?eIXGXV+sA`mpqCBT-xwCQ>}bSn;3&ge!~9wiOY$t67j|`<oiyOPC5sioYu*F{lvz$bUk(zmqq&gQSqT52jsLbPrNQ7~s>0MOJ+617XgDxbrITSLJVKdDcx(pA_-+WLgGzB<5ir!_4n|60A%6@jzA&9Vho_8M0&kpr;o%J(K+;a8W`6|tuPCJ{RovQn`D->J{lVLz$ISJOSJ6A>PdKhAHJ$$#7*4(2Xb%*6Ay|38kBO&EFgLoN5!;<MhdAO+8@4aZ|3LI|L~U&UvZed)3@+a0cch~^LmMvx<#?HSad@fc7B6iVF9~>+Z1`quth@m*;dk;?sq~IpRuH|QWZFE-iZ~HUBY_IIwfdchfUN7{?}Iv4g#S;$VH>J0OBif{e1J3bAVIVDmd4lmGl_#xDwf|qjHH;orRYPM+ib6!+r-fI89H_KL);JB8f5y4XyRoFQACr4u+zY@Th9C}dx!7aolVs@Bn^nC2Cso3W{d4cOAuT+Xh;un`hgg3lZ-gEz-_2Hr}foO=j2}iBE21|iFlvr#tImkB;f%}#A^MGtOfG0K*M9-yt1Ghz_adOr8(FH;3#Tt+)Cvbf(qdHi55#K(#9W4z#v49yuyRgJO*HEPEa6Ja#pgymeRK{)^CV4Ev&9D6eyB4IBty<4MRoBq{2NkUqdnuZ>ap%8!|OxiY3!=Nv-kx1(f<eJ2yVjl*&WNWIw$aKbor~v@K%FO3a)bLC2qoV`c(mzQ3ApDi!{FUU=h$F^%K2C-w@yP6`0_7^(VgKtJ>u-4+=v(PX#*M}ocuVSbr~64fJ%?c-CMu`XqNOkg9%z0BUSoW)=3)0?gCLwCnmd}ILZMiOr>61vdj;I<8Gu`DxDo=Y+$dE=z79QnG>#H9=81P0;E&D96TZOU&(hZTDLgj)8(5*K^FA4=wS4!G*_UTv`fl%Ze#9Zb!ws-CF^WjU2t1A!Z*aie~q_j!1^`Y|rw3Y0}<f?E`e+#xI3cMkO@1-Zvc!!S`2K}%Miy+~EYddSj-R~KK)#4jeNtQB*qZe;RLV1k)HQ`#tAEA}ey84@Eqo2e_B@fWgVHv%=qdV?%Fb+ijzE?a`fvW+wVinz4?D1=HO<jDmoGQ1l2B>03;U6{!c4eHG-Rw7;ELittPnrb4oOwL9C_=3f`vqL2<@Fcp2<n|^Be?Z?eT?bEKXJ9rCA>v=1g9iP)UotSJE?eGDpop8-TKg18s_X?MQ}>yQ0P^pI8*wo_EaT`_Ed@9T<P-ik=^YQ*>fBymukygzUn;g(_Ji=%t091II$4Nw@%B}#8nuymPzT8t%*!j}MJKaJ+wkXPoXFdCBV~Q<&|k6LXKx+2lsab9HYiNS?f{)It)jlzlGgCojzcf|mSB4djuj9x&EeZZz^)QhX)|=39O3tLNizgU7VX_SLvAe$?T#5*9+7jK;}5ay<LC=1)>h>#pZRpaDH;t|6r`J^(tC>3A8)Z~ul_CMHL3_;Hf8Tg*c}Cgc9cZXx$Qr`mv>XK0Kt<?vF|4&t*HBaEvT70!Qyyc7xz%;DY6~e;AbDsjp}T23>&trZ?gq8pXU-%iz8tykTNI?r1M*A71-IP0nC`fM<2FXkYn>5XMjN`1=<4nU>4T&gZu*sLEROsg$#R!$`~BTJ$T&*iR%vTwjH$bY~Bgk%(l+t&;~plcH%%HG|j=Mi&fV~%ZBMJE&<EFvIjXJh}G41PhYN_B8smBm7y_&epDg);Q38KU#KQ}nOaD2+a|VqCCuF=0_ae6;=bYm?xskCZY;X6aHz*RIK!T;z+`A5>N=A8VvR@O;Ml1FR&{iMO{>vm0<a_rm4Nl>oIJp?)Iq>*r4g{>klukH0b5IHXh(A}%d!Zy^lw3fWdVR;l3>x?@#Al}M207VBXZ28U6At7NK4uGCxMh{fxpO11iegv6IpI&tr>BA)wp<b9-T{FBCS|r)>W1$o5WBgW|Ae!j6$0QVGk=On^Z)wj`p~reUpivwPtrep7H#J`p0aB@>`uG^097_rbdC7JE!4+V&bQ;E$g&hvGOAN1|%7T@(5kw>epzhf)9oF@TSb-QeLqzdbg!lCGrg&V(gTrCp5nVZR>?>PN1<Z?!YAkmiW?v1;v#Xu>-rtdtf={utnDjR|*MbZqyzfI!kd5$G@1&!oEWs{_!F!6y^g<f8y2>@|Ay;v^T<y5v$QhO$&S?th$b5<b;pRlpHlzQF&A+%);fXZPgWo+te(couD;(P2~L0qM5Tr@q!aoAz|CzxY_Fp+KaE>JKFN>*!%dtk!w5p6NcAob6mi*C1Q8IcISlG_=WC`-t38N-A;%qK|#33_TXoLV7t#5jNTbdMTfjlK7>XSP(9%mztIbf(>Ju3vkwHM96K@>K2o!2o36NzF0ZQQH$&=z_IZy`lKWzql$AIj_u9>sZQP7j{S(A@kR_3rOZ(VE!hEFydIz99az3HQu%!4b5<;yWjJgHHOcy-myVyz+6xE?9n0$falwm7TVQJJL?_Vk=tQo03h{dMrX+(px6+orKp_|1*8a2ekmH7#zhOna%<GGv<`cY~LTvR-0obdEqC_yRAest-6%fDCq@GZ$_oL6>#OKvhI<7ASq#vgbrX4R!q9Uj)(zZnm(K+d%{OxD<Rl7rmMh5)P)udczwPaiiai9HXCIGPdQW+5VONbY}^J^nXOX`WOqiS9~9unl-83<jGYmt**6cRNGE#27*_xUNUKiK8o5F6%`ip5#cdN&)g+X5Y)gQFn!V7onzBv6LeKQ7ovJD$R_^eZEkqLGz^J7lVLqkUpOJ!DC;0AQc4gM{YGdF_ZT#Fd<DH^e@-@n=!h#&SJ0xYMO@_#Ma?d8-yWIV$oWkRblucuYXG$RbBn4DutNV%jeqvZ&dv|Jnqj?CS%g@_@~&C^^SWJ1NmHY5I{p0!c-g~h=t*>|1#K;IwPH9T7h8|cZ6h|Y}nwwpQi_RHh6k<yId`QmNqZXj>dJ1-~IY269nrd!{X)5d6GLgu}X?L5oebC3rjMF4~Ofu`#$Vpn{qCc`K7fbPk4O+6mji%0zXpwp=@g_pEKQeDxj=*wQ%e9V&|Z+Q%NA7GQL0<P>MrGn^E{YoHJB~AMMJ&4M^4<+>Q546xtPJcbMoJH{#gr_ZQZ-PXDk~N$IBnL&(Ej!6wnUd3$!^%h3LCgozZGmz>n)e*PvAg}WuFtt}_A=A!K!ipmlGSb6|AB`GZ})dpM<{Hs-)bOfjpK(L=aB|tnB5_^s54~A>cU#Q3cMj_>bG>y>l;z}X|zQUM43&(x75f5|n?+>(TKI$LQj-}8I3jTe=X3z`{zVeBrVK1uWAE`4jP!bR}LIOvzxzG$#QMYe<1`|M(`_@UF2$bhFMcZLw{KfZ0nkCQgR>UW^oB(tiwvzGuJnNq6-T6cYh2nQ26702}Q5rmmeqQVI&_$?Blw`jO=arD&sGMqLPr@Mmlbm<2nrL=H(*=Gc!-ob^pXg}@(?$LnxzYmol9IG&Eq?`Dgrc;nK>CM2Y={f(sE`CKfn^<%bs)%^^EGI&2&xh4f_>NFk2LTxJ79!_2Etu@-+OD&RHYzJ3485QzA`u+|E$$rtAd-;r$2$Zm~;^4$3@d_Aa>$cy`<GRwbZl@yQka9`sRE`4J%R%|9{MlSs*iKEGS()&3D1hb+LBaIB`4PUW&5v6xx{8)?#QzhW#>5;fP?<IsHSLsraI84P!rV?l2sSusytMsPwY6Qtl$(Fn0m!|1;1CRbEk)6kg8Y=slbnV>hQN0zbH;_qkUc!fX=RMem54W-desMDSNKg|Ds6l+Pvksx~(WYzm+1<c<_Zcw&@-K_GYHGN!iGvyERtqH7|IP7o&wAHS0l^lJq8G6w<7&`>%JNI%CGZZlPCL;pl6hR0ZJ4y{ko+@PiUyTXK7Qc2BhF>++(^G0PB%F~^$(}dWnIg-=XlKEvy0gcupSKP9_F~rQ&U3nt5Ex(7~G5j-?V~`30HVbhTzQCpLo2Z8h<2(N(Y7yZNuYZ0Et8LX_oIr4UVop;}y0wIgk~6amB?8&`izWy$8w5z2g75Uhb>>h<l6cTs5RNSYbv-m@tf@>1(aq7`m%Ww1q{Cxf%R~z;S}J7F6*-1~hj;g%2%ju`5q#ix5QPTr4p`s0fpM?3A$2;tNElt!Hs_1Mg&dX$Pj@kbwk$o-{LZq=rV^sh_8=-x3z3`Z%Kc;FIVa01`<(ycGM{t3?Cq$vL2}wVSp%KKDx^!2I)mE=(YF6C@JT{7M(^iV+#|`ciRijj0(U66%a%8!N@EBFt_))-hnBDZ5c|C>5t#`YwDtXe0@*_=Lq>y-O1Iu=LMK8t`Y*#F{#f?SAjWt;I9mWKaTf6}rnP1fm|RMa>XUuRjg~qOthRFuV>gOP(cq;Myz4Zw`b&{NWlkO)ObCtmts*#ZcqE{D>|;`tkPbPKgzRX5Dc#+HYkd3Du!(OmZz2&`vZ3paOZ;u_H^$L>Mj+GBR4U?%N}kZ-abH{z1<q!G?-Ib(a#@Jhwlx^4ddHg1^o}yW6?BXNOi0RE6Xxrr5S6nQ)S+CgALNH*!qGmDnmjtjxdQ?5|LLwd{}V-upt<!`Vs=Dc&8@}RrG-GBoAV&OS@?j5hgx+gJYMtlS~Vs{6li-HD3BfAeuKu$WN6epz-dQe^3P(Tbg7kej6NR_?7b-#?OEV~ak1>0!3VO!J*BUG>(g{9oEH2b1op8>acFGLlCzx`BXrXDW_Orwioz+2(R1mE?@+Q>6rjT&emh|{ra>C@Z|6T9e)=DD&v0U!lyiiD#UQFx$whu{Y_F;1|NObKbFY`|Zi&zaV@btX1^83<DU&L!@VKr{HcUYhPS}iP%7eVE5y<E2&&_>H!Q-OB4e`b4E?7FfV-I}WI6z~Fe`PAThSTZt%LMkEj3u{HXLdGJpgPaoEWGv%dSWV&kvI-N!;B`HP&kkuIUP&!0EH63IvHe>Y+&|{?kJ(J@VnDeq0BA<(T^SN|G$AiY~U&QMqc$;e@vw60g|aLIxiP4AW`h=pQ8iv<(@7M#TOXqv=pMiQm;%0)B%w8jAQVQ{&EJXP?z)JK4hh?=1E|rg%Yy4=ocqd3*6M|xL!lk^d=r^ir&=*`F?yJYwaQ>hAD1JL@tP^ZW0nja`IT<I+^PU!)LcVuE2Ry;;@}|sgL-3kr2IF0y4wg;dlvKBz6NRLj_ScXt$UYB1Vmcu~5>&X-)zmh?Meyvjtz)6Y8UsG@Ru~v{Ec@a|$kB>e_@Cp^QgSD_YSkieJ;9Rc-tAZVn{N?L}1y1av-L+ogskmXD&B@1RshYe`ip43#6c5ejt{W7GbU&@YRzxx{zqL+JJI78IPJv{-6yfv6%&&1fjCJF$FLz})4R2gqz8wcZC7h4;mIYe~urwy7#^ww@rY#>yXDK)JO-Ih#F4qS3UtKz)RJn1Y%3`SphD=_+}+%m%wBQ&lF)E<gP8N{vyXm-$PHmU}N+MQfJg4CTi*Ogm)%av#n}be%?QOFGj47Vp)4dsvl}=`0?HomdXAxdeKMq0(}P_C557x~d;@1R!_`7%fOVmm=Q7zh|x`#jpnlAr9{m3e5GjiX9B5VA@uAO&Okx@OVrY`=l0TlE2(BK3`OI|FGUcyTn+;Qfy;Sp=e4C(ERVJ2US52#ys=TQSMz>pYphKZhrDwB#v7FHL@v3F~oXyz_iZ-07N<S@RX2A)>x&495WTNh*D&OM0p#~G{^*YFISTt%7T1e*+5-<43e&y_27De4iKg75`a#Q;z3vpuWXoz>}k7Tu)<W&54n_plu93{OB{r_#xv&HjOUinZB|9AP~11mIQu{%g?1n)6zq%qQ9z~sPshNGQmH0SL70gC4j_8M)32v4eqDbi=DtO#nk05w+9ohH1TmqNP*8g6`GaVNO4Kan2nZ~i$^p@kQX_Crcd38QiAU@Cm}!UpCnl&*Ly6{P&_Lm`hFhbuWCnVo?u{7?pF-dU{~&PvG$;YNya9%qv>NXX+<P)0-$M+COU2)jTskrkuzAp?#P=kv1{XqEg8<-0W#0RXY*rhJPyd)u(#I1mOAKEvaZcwLm!C?CxD~DZI94lv+fl-4d$2a22hTRJVc$t4FGOpw<?+&lO2#lGr>DlukxRJ%*5>VLr9lZSp0FDpW?9=u_Gws!?wZ9kl@-n3=jU*B$<u(bg`&qFx(Ln2mPMNiHBcVO>jW#yXb$C7@Z@eVjSmx?=RXL25@+~b>a)Z0KYw#@r0X1wYkjBJtsFawtqfr_8UD$8tW`#q&<FsLDspI@ftcVJp`i6ET11nlv2LxHRo^ckDpEW7^#<`sU1BV3<F|%hM9V@`VC-f;9<u2r2LOsMrdp@GE=>A*WK2=7s0r2XnkZk3N%<5bohPtVv%Z~!Fv^Bzo@?Jx_FL!)D!G#3Ns;B6fi%_F#qTB>`3DPdFW5?&%I~KhBYe9{LuxxofUS<f&1;(jyeL$~*M1YRZFkw_;t4>D+;NcYpCZG1_M^d?^v~TW3aeUp44s9#81z_<2=db_8AB1Kwy*3bje<`N6p!9i_!?X@fPEVePJ$PDEQ#ruhL64Z>56wLX*fJS>l3nw1BnY62ksLn=t@Kufvj8+eQ?G0G@-T$k}V9C2cRj^)@%}^ckc=fFL=Ox#B{SqJL+mO?kVjz19|;BV`5i_QX@_%zQ69mE}{g}Oyq+p>;(=|`%nRu#v-BbMaVG7_fY%?xe~RpVoo6*TXucNFNmMTG1VYu5l`!(=w-$>#hH;4{r6&KrHS(7``ejtV<+LgqUo_EMo4Q=cInZf5bR>>kKr3=t9b)-4jpKxSsv<>0v^;cfDG+jLkQ;vk82ipmIG*+6lH`(d#xb3@I;cwA!`#u>>MfEA*w?_39a(K{-lD1EGla_7ckL(@hevQxV)*ASdO(Z6%?<PCoNS!JYJ)w4G#dr2|7<|)oYEAc0I{%NG+cr9~|l>CVS`0gc&xD#^utXYy>3W2y`%1BtUjhP64M5qjf^Z!dgC)*yzeZUfanT2l3O;@QW!TlWc@k+ZdqTdAR(!A$nd^ZWyy6IPaleBU$h<&EM8YWaC^#K^kVw4X_Qk?O^zCVpSyzgdieQmN3^F#$l}W)r>qJ&s~$C2K9G-0E_N@l<;-2KI{MwDJZ28cXhQ}_mgh-@xkvw-{=M+D=NAr#_89tM-RX$dANO)!Ffp3YQh@|NammP_?6G@<M)v|WsK|io~cI}eVAi3>9&FviV8-iCB_9FqyPcH-#>X>3f`<%H-qB}CzC;UuTOlqU9Kn`{J|<onpHX|QSfnxAwmJv+^i%lb><WSr?c!u=$7w_fPw_M7Wnm&gB^bhF3?wXECf_Nt&d<V8#;Te?s%ES!9$P&?2cBQJSA9!#fX+p=>g(2s44S0C~gm{2LlT&j5a86AT&gE`zWzg%p9nArFq_AX0RX`IXGO<4}vo|#NJcibAA&pPoH3z<v=+f=jj+zEJrrT{__~@+B-L>ETRIK<w!8@m6hv$w&JwW$lj4CA8s{kBMGN25`ozXOqs~G6@VGPw`QNtlgV_<q+(+UPd1NIO}Ze!nZOz=+E~KX;QH9^cZJubuglWIy)|4Ib~g3>e@FR<44wU*;wm|tGqZ_gzge2#*S?{a`)jHK?P_rS!Ur5!kw*Ga=uQHTE23UYejnPJ0I34MjVM02kRY}6hW!dYQnrO65)8xsjd=q6ypvp0c<`%}jowWWoqQaYiSt<H@_|Qfl226T2oWQfHp$wx_l&&28X-afQo^VIzr!>#2KFgTxV-kTeJ?Huxrz~8f^-rB0ZN{iTzirO?`P0<?Ld==o2MnJ3wG0;K+XK-ZTp);14uu+(H9|`WG|KU$7;}3SxtOls6vO*gFF*YcMBMoCa@1_!JPiaU~p)I1B?kqHi|$x`CjTFc_?GgPJ|gL=Y>!kAMjyS0@MKJ!^#1#Fx|Zy%SYq)I3vB@lTD*b#CyY{29m<VgcL*A<SrWs*m3Hz7eUZEt;P+p`K9r&D#>84V0@ud!)M%<B5uo>_~4->X+ZhCq29s8|8QfMq<o!7E$b+{!?1n}up8jwy>)P0-r~3n#{^DL1&4eJFh*bwv}{gC;ohp3Z%9;}4OvyBt8yvwwsu}jwIDJpkr;ylS*r{l$T4#R*Ri!w+}Lnl?z0$KnxNVC%mXO;nkj`E^HYOaHKen24PnH@Dy0A<-uPgL=LO_AhllItg_iZC5Yp|h=&*fd{tU{4Qs8cr^1*v>LHG)`X5T<)n_=bi<+B@e%`YaA(~={UHAsb=wSfvE?4uUtk6kLD?L5oJyo|@nUucy-g1P5ZD+9A0-EJ1iKO+Mq(_oI-)^0hPe9Ng&-O}<xb;?-Mx|tdK5ii648xn`Z&x>7QJ;Jr$pMg9{azirc5>ya3O?7T3aaRJp2uRsI+^Av=?6n7x6s3pKI*N1+xsk^sWFA1cIs>~TM<a`5|9x3q)5)oMCRQ&JAWlH1JtvY!X%8DgDlmB4+^cDLBmm;_92W-?bdVr|(Do3I30nX}Sqs6<x5?d6Yr%5_iM1}$1YN>-+97aDUb0kINSh?xsLK~fiB8R}C_Mg)AY|l$qa6=rqu{Mh)hWK}(i*d%TU>OEW|zL9yw!59t03GMruegsjkp*R9iDlD9LVae;7PJZ@QJc{M;Eg{!-h{*3Fa7PYRL;US-Jk3X-xTytUZ8CR}c=F<H;W%Bd#c|u((JCL&TF`FkE)P`X`?15y7`mR=6c_4D0b#FA0jnW<{Fe*D1q3RJ<0!4kD{=7*}du=;gv@-;UIBVF~%FOnjZ>BeAjZr>?jD0fFo3mofTdOo@HPjU2G=e?3S`{Uz4G$KDqR{Tajx2C+3doE0(1vjgJ(Z@55g{Pn8+DG8jPn*8q&MR|IFg=7)8QqJS%X1Gx$7co)l^}KHp-?|@NkeatNRiDOF`H$8MIG|X-<Cr4guwr+-k~Y=Kt<p%BP6v{q{OdUujGwq#R?jF(Z^#17@#;6BonG%raI5Q~GB<Bf1}8ODGcb_HBgv&TBqjL5A9FwTqjGwYrWrza45M|}B8Alg(1|;e{`18gND|=;V*R@7TL=o-xma}Q#3I@PYqdQ2YPWEX&6J;8q&-^vO$SWS8z#vmz3|n?YmW}_7r?El<AHveKeX{ZqrP$F2b7ag&`D_fr6eMnk-dOe&PY9*`hTCnR1K7~)*;3b{2ljBSs&DV5L9!j8o?VA*&nuCZ#%7~^oEd$4qy8vcpir`ock+3;GcC9)xie{uS=(FF;g23`X^aMbdvM)bO_ujox9w;--G;y%c`bIvcenvvE0SM#Ia4`WSHzLfTUAA$XmlDey@E*V2I6%7OV~He9GG{mi)lf#MB1WN4Rgbt9lBb7WDyTY)Fus(fDIMKE%!B4_qy!^g9-4IP$O~xhQ7|cwT5ke9xd^0`C1BQ?ZSSHS)%~pD9;heps@5+3e+6WnUDwy9Q4F_PeMX9k>KkFkw=0<0y?iefH$PuR7d!FjnZGiv0F16S+h^7~)m9htGuaJF_HbI@P{-<(8ypGX0P&#G@bKqOF2700J9xn~lz~mIdPgd*F*XC!NWd?osVKX4Ez3ub6Vlzcn3J2V)1w3EI3sXCZkx(>E*kNgIWE^Y79SF=2G1Fe`_}IC9!8VkI%Tq!y)%4`8z80tY<6%@N)vB+u81o?S*A0`*t_NIJip&2_Nsr`$4zD>v3J4#jJ^&Ora`N%v{CKq)zBvlqYlf64;RhcuWpK#3)<V%Wq-=IyO_KcYl$Y<0vFkm-b}42JLl<Mc%XE4OHAfZdjaWL1z-j>!gHBSS3aRmWvY=6RWb`%2>HyQT&Y9gNGgIywq47dhZ$N8mb?0D^9ftYJ{Qhdgwlo2)>kL~YbEk^0ZmswFus@>F^$%-Yz~<bKqNz{&2xY+<Nc9(>jVdPn8x|Ex&{qIsCNXKY8I;T#YrSO34iPn2mX(w|MgR-08SjgqEHp%kZ}(p;Gay&MjNW-{C>*s1`83Y&bBotB~@s9s>N<ZunCP9W?WMW7b}=VtV&oUIli4IzDCb%pusM{_`Im3-Kgb1c?DZk*>V6v@s-qyVFa2J?SjaJq;6#D@a(Y;oX2os<I~K_Q=l85kxyyG969Jt`1a_ce#Gz_3Q3(>{z;Pr+QsPC<3k4PT&$DS6{8l7uDv=W}N!pg?kmp{)8DS6nMr6ITtn=8T;|pa3y?Zf4R}j%KifX=NzxP9Mc7OS3U@k-KFk1BJQwe%MLe92!ZM=H>}NllMSTyGTAq6^=a$26_+??IRA}c_O5h>}s$Jb5doMA)PvUZCtvqyuh`1rg$qZaWP3x!VyagumILSD2*HBfc!V4Tvh49nMtvl_(dqX`^D%9Lg4zNcc8;|$|3=)*O6%cS-PTz+j_=SEzJ0P8_(5AA(E-CBg;~s;nzd3N&5?j2c_c@$BAZ8SX#gHRc!(wtRh68`rhE*I-;Nt)Ls~+L%Y$yV9M9XReptztE>gK$N8dzZdMzVX0^$fn8c*)){y3a>~w%rB_>TZ8-IbPyF%<4f1NmRV6182Z(W^%|L-@uDI|d<=~^&1wq)MZY)TF{7`Dj47OlSU>^(7t#|7QJKSsZo{1tUC@H&S2t=gj_uy&oP@Lnp7Heb<nH}Sae8g`J0*>8hs9(vPyjsMO4h7S>30&%tAzRKqImJ(@iXZ~z2oh)s>?6qf;YOkYUH4^l$)84Fpzi6d-)W@^eKlIh!Du~`5q3$5CD|*HxF?Lt3x~SQVLcpx0Kdfzh1C1;Iv$p@&eM4z-fEUv`Byn+dzwmtO38qxzm*|x@k_pc2vvn!*YF(q6!SKMKBb%@dN2l^P^WMt;qb=)a&tEv<*_T>Q!WK{HJv~BnKU~-|S0Lb4LgkY@$IFk{90b=BFhgaTdxpzoa3Pbo3{X6t?<c*fubr<Ivy^eV^!UhboY{uWp~xH;-nvK<Xmgn$&WF?<)=`HoMKX!#kiIL9X+cX8yI>UhzOVGG*ELL~D4NT#Kz$cu1=%+Dpa@Yeu-P!!%iaK@z&ANuYR^cyMBu}kj4R@Y3L(Q{ftWWxDs&{T@u;|hAKeV2I=KlP;{$h2OA;Cw(xoo;$nxl*S==~d1!^a}N?ACHbgjNmlYM7Ub{tQH^3M1f<Ls@urVh@9o<29pQeDKd!JhK`mcGjtO6_m~!1ip#?d-l`kQM(NS0@!=l<<!=H`F`fYJok_LFA=3KWBnDV(L(Msz|5xZo23Jt}5OGn9%BQo%YR|8bdZk%XutUzD)Cz3O>v_@O%41)(+9D0Ih>Db<Iyi|7<St#>gxkg?TO|m)J3lQ}i8YeZ{y%s%pNgW062~{i;?t<m(?&PahK~HcJ`}(}qd9p<*P8P^)x-sZEQpZ#>_edNq50FQx5MD9moUG&tZleIVPoC;5CipD?NBV3W_8Frhi@hmp4Bax>CJXRnWe!jDA}cdl4Pu-}oC=QF(pl9V}b;hER8o{PHJm59q~rW+o666C>w{DqBAIKhw9jl%ErWlLgtE(uF0zsyp2J|+A$Ux-h6h94AB_J5y=f+x*z;zS8>pGGt66D7Q5RUBIcq|H0ny$yj_Qm;m6ahgFYex%`oL!ci1ffK;-3?4_+iKwkHqoys5VDD^GW_YWtMl()j?1I&wr_)P2AO5AG3?>f1lCC9=Iy-~cHsIT9V2?1krz|v{R6itQjW&!zr~HZ3(IUbjBP`ZN)jwlJwGcPV55M~t<Iegt>mooc$UlW-3~<>C5z<ulPS92^|D=1p0*FPhcWXsiV1!sZjAzQ1!cb0yZ?)fRIteEW{{~-w<+i5BPheyVp<M5#Wdf^pb=x$GejinD(sPOL!SsdTiV>%C7#cv|$kEAFi|VOn{oA)@4el38I$z1%1$6_90a!8#P8B*f_Xr~av+fsyhb9lMZq9&Ko<oMdN-}>zds#5H6tn?yw?ivrOtkk19}l{6iQiwzJO-)%wsZhx#_8bttEgBMgl(TToHw7Sv~x|YCX|kH`#h+vFx<Wuj3tpV0bM9y85d856Oeo~6qV&|_cS%yc{t~S1F#*fLTkypPtz3+!m#~c*{#zQ7HrZs5}9Lu9WA2@j+_y9D#%;~nzl7H{W%=W7=)jNM*j+gm@G7Cv;+m<$>~UJRT`8s-)|S(B}&cF*cwKX(0cpPpRE=z0rqcgTScd%45jtg!pAQq-FlZF<9JY-x1Liux@jQw`{ui6+sfRx<)`L`QJ3<Jf<V)l=jNImTI^Go0*y*w!6W{gDJs0=HWy9&4|$&xDJtFE?(aZ>9+y3EK`R|ls0(Wy9qxp+nh~PNF-aEAIS_5i*0h=nM67+IS7GErpkXEj(9OFA$}5`J&0g&{XsUr?*yFM9c%>b`1eM%UAw$Gl8%yf(6cFwynytqpyz}*VtTzOSaQApn7k9#4nl$~(#}u=9rTu8nA94h)*ICbPdPBUKPi2BWEokJ0<YEqez3E<%p`<ogIe_GBLP}xxTEK;gC%*(t0Nl$_iSF4RCFZz*-p~8Z;C-@@v*QGPO82*um&~-~CzEnmigj+jjgZ(6kiWeX$r45gcw~ZmB+Z4bgzmE%$1HmSsTLm+wzB4ijxh?sIoWH=gT1Yjz-mK&1GWKHn-;o*b;OItHPH>OrT!c!2T^W@t`seX$eB*9_k5HH-T=SqD1CPCO!?{8Dg8zH2r|N&yj7B#DJT#h3+HLX9}IaF>*XX3s>Noi;+aO!X7=SP-Mxi;Pn*{}+``YSvoGZF(O)umq7x6FsmVxyp06*}A54A^^as)2o_vd3SYc8}U_wrJ_iGPg{VIxI@&1RBfd>#SBm8PTi141#?6gab3{3aQy)|<udm6b6htU>-zURju-hz4fxwN2Z4lgngUy|D<xHhBy0T7t{@OfRD?*=m+1DeS?bM~T81O63o$lHtNIx^d8gUFxw@S<(`lqqDe$Am2frXwhDRdiN=B!nvQMf@ZtT*WJOs_O%l)JL<CFXAB^)J5{KS7u{YW-<^58GyudiiF9EuM<uG595|};jgM@=eG?+{8+sqT9~|Q4s&meJUz3m^kIYiGZj42{1IyAkFcEDN!>ba2+QN7y&tXmB}jb%wZD836MO;H?-0~B%fKmkY5m_J$2gZ=Xg1fJ*7qOg+^R(5g%(qLh&9uEMwFkrxIz>BPEwp@P$)6d;+=y2Mw7%t`KFytr~a%85WQ0BI3pldTZ|5S*#a~mRMP@s)0MG+AdDv?Z~;<t6E7bqWWBm9(D-%S=2_pQztYwHod=~C59`NaEoVR}crv>r*7pg)e9)d1M2S}6e749191SN09lmKmS(&U9+(`>h9;CC#&j$>yApT@UVwN=K-~n^RtHdS%hYM+c9}G^yaG8hm#0cr0qw`Lmar_$@f9+nwi&(6$0DHhn<FkGEKz`fcDn1#id{~Gi)Xaq~C_F^x>N}0TqK%d7*I&Wg{}DZ1SGwHaXYIcbV*{hnje2FH=BK1U(+rucQJ?n0(vjMPt2Kgt^usG@;#_X#{9zA@3aGR~*0oHB8f^Tax>N94OPl~eQEeRxw+kd%v0!mY3HZ3whO3|yP0NZ0h`XeKrP+py9CyoA`YRAQtG;pg`Bo*v`a8qXA{n;hj2z2d0Zu8GL%sz1<RiDmFO`Cjl<<XKaRlpE$MGsV{Jvh+C#i8~xJGwy(fLs(-+G$eMD)QnBtk0dTLq8grBMGr#3NzDYbx%}=wuWydTXXBZaUZ)U|YG4QzN~uG}x06$JyXX_Bo2M5{&ky@v}w@L~J|9?1dqapF$-WYm|FdsbJ^d=(5=T#ODiDkDg$6h2(0JjPKq<J-oHvncYt1FT(zKX(Zu07cfpm0xwfDEWuN?{`Dme=`iU4>P1`tF!XPJ@At^j_3GQ;$Py8(YTi_@*c~!C);|PW3{`4UG_@`roDqDH@}2TlmJC~*WO|(3KF!q0<TtKQRM2=T=R!5OhVaJ3?Ng{6<D)>SwjGfolGo0y3dShx?NakZ&L}Q|J0PijwSluDEupkQ%r=KlRAWPyPPlnc46MFnVRBT(%M3j49nF1X%2O9Uf4Os?vuRWgUd9`K-5$uJm!`w7juv{(Ex%felJ)TW==sz45ca^4#>o^ddEC^b%m#5j?hHwJ6)n}QYkLZf&;Ly{g=S#ruax%>m(CA60bG;asiU=T$w4R3df+fNC@=;C(jWoM00M|kPzhafyw`8XkYZlvgHC5EY5f}A703+=7VfS6g0u7fb*57j9-EhUa`lC_P`E$7CUxEp-)#-OxQsNUE<c-t>|Eep&nLABBWca!X&vJZbRkW7K8(j~Ip^Ja)YhoW-6=tB-l9fL*g<XmrLiu^nX$t!@UWPN0C+T|!PtiPKseg|75A=?kdr#~O~9$w_-@JQBiy~Slev39r=rA2sz_pgGbj?w6`7K$l)CvfAtbN=byd))*qk_Lo+#G_GDZ9<^7rW;h+<1m<OjbxJP*DY3q;3aH6n$efQb-c?N?2A9mis!|1`yr5GjEJv-_w4`1<y8Jc{`E^rd)8PkMwy`vj{Q_zij>F8|L9Eej=Cv;=JvkcOH>4o3ZB%6xg`tX8P{PsWg*XSx)Vi}E1Qkh?kF!9Hk9C@G|odLtA!v&)v0IP&1OQh5@>p`9C`d-s`3#v|a?28tUv`w^&5cU3smITn^zxpelLmSBeF8NoXw#Vbmkgn7cz=nohNV?i|i3YONQ1CoI=?Y*bmagOQ{5VbHf79TF2b^fx_R3nO<;ztKv%i$Eb5(BAnQ1btc;dO?>E@}5d+w4h*UKFovB`+-wb(5@`S_O1(bibd;lr|*4G`0Q$lz0#E!2w-{uSX5WPakv}f02bLD22i%4Orn1$wSK~M%?5mrNe6WLdh)R7jcOww{X5HiUZgm`RJlycuc{qMMazpPph4H!Md^8Qiq~o_W2V<fH|YlBP1JFr1hI<@lM?joV-QanxU3&T18NxlEBqhMS*aT+XYaBu(E4@0IpD}@4g#i6~FrzjS@ubvA0v=a48^@?joV7w1c_m(W_@%8L8{fk(2BK*uE1DxELR&QrmJv2U-iUg;_9<;+dG}=IyN_-HFeRsVtYqkup&&fIoO_ixh9CO=-e&fO+ZCh55k>s_lhB22n*w;e>E8N}q?q6#y7mru55hY;kNADJh1_GF?naTgr!T<IKWOQgJwP(F0iSz!6~B-~^P{E1FLn_NVe1A8mQwCLUzyAKed#N52B^FI+Mx30}vAz3XXW8LN~}keDfTd}H2g!*EDqk4Lps^wfG`TPNj*`1DH-lOQCfb9%UeTz%EFyLkuKkH>1;Kwm2oo@<M*^uYywIq=SZ8VOgD)ZK2?z))*CQ|O(aRHX*vR0v@vww9AyYC4OZ{#l7VdAgN;j5}~!8eY(xHp}ooeu#<p0loo*&YTef6ulQLuKe2!O*;Wia7r1cH37&jQ{GL)_9aJcdZ~gEWX@Gj5*#>Wi~qRO!Do(w{BzKf)qR;BiMprm5*wZfC{sdDHKH(hgK7X<Z#4^t0QV|`j9X2HHE0F;6*@)Sd%|&?kj!&S(SC{e(;#1u=$m|QE|E#*7Ug7N&lH~*pTU8{PHT4l$p?g$a~@&O;%u%)>wS!-qVj89u|c`|_4uFbOLTGu>Ta;FIk8DM$en?zSbeocvj!@Xy9bl`pA^JIcALYhQ%X6Ftfnld#q%E!#N>Q$0pV7o6W~4~l8+-gmhTG&I)XjVF7oV97<^-P_x`_Egz={WYC=PlrGw8?a*+C(FX@#GfoT4R&sbWk)jb=VSBa&#b4wj#PZoZ<JP|7xR^ffjO^{8@C*uiLu|wwEOOTQ&u591=&D9AA8t@KMU9W!>v{RD{R%(_;9eD$y)XC}&a>4fHlg_L)YOG2jnbj5M8^Tz7RZq41+%S>dM}D__D%+rUL*jNkl;6yNSq&y8^edI96;?hDCOEa*_O(bT{05q?JE>(~qLnVWns)s^X2APT4Bzqfz8W(F4H3NH#Zvf8Cgiy(B0W(P!3eRwK;j9`gFWFT8GKRo*{JM}z}}9*wuTJ$PE{Cr1*F&V<_sWw00}fh{}^+E4?E9$jJEFf<S}tV^MwfyZMYft6rA<@?3C4lHx&0foj+ctO4JOZf4qC$s!uCoH3TD^MYm7b<_Z(XB?KN5>8fF*Mc#(rExIeBD8!ohM*6Z2K28`}fu->&A#w5lREpu>UwQ<LJ`CAkgCL5jS&<I>bF<-3W*p}PL&bW7#8dYCsyu<sb{6hET9-5cvA~XhgN?!+X|{u9Omk4ilPA6U33DV}>nt$Jp&1^n=c<dz#0=;V&B})-Z{!UUcM0X#CY=v@fXjzfCb7D`o+4;ZF1-|0vvCji1v3P^R#|8!BLMaKfpQWKPD-WKf5aIz({2n>>rf6m6DG{;Ra;MkSPYRdU~^D|WD`(>*itAr2t%m9O3KwWSsjfE$)JA(|De3}cWKlh#Y=s2C9z6Mchtg9TBKuo<Z6&0KE`$0%?awTNZt!@QpQ0Ba8)8@`aluBO-G!`L&4sJe+FQSB*qm^Lg^dN$p(u*gEP*qqD<NyqF%;Q2P)Z?(OA-)HY#l99&B3x4?v+(!AvEv9cY+nXSHe|0)TDwvaN}*P!xMo+voYJGUW=&L{+r|`9e%`jXhzG(GtPks?U!?;?l(MHS`y<wr|Z$Z$z@5oPaqVFI5pJQTTjc(Oj0Tugtu{-L}Q8^Xl-BY>}xfN*Yx9a1Bb`0kvH#hAp<H$)EY#4OeD4QR%7}bXXiZ(aQ;TSfE65j5W;;w{L{k!f(7Ue1LJvB}Z^^sg33%JLxD`GACJyY<LvjYb+!r!#RDHKuZ#|OJtHj(<W@_*)5c~b^H-Qb6|h3k{c@$q2XnCdVRXxM&M2m+lOHLP;m%YiMU5&>Bks#78zspdd4xDOpupL$US-$&>CkFeb<>?8WiTH^kBo#m=c{*Xtzhix9PTU))*O}<vusC;+fG(0;qw{z~@x^gkI0GBq*B*0At>VbnMbm*MWawmqpucBeq<Y#w3QD$#wZk$1VPA1k|qB(%_rmAF3=|FV}Ka1~Jp2;cgg%8|5H!RisA9$z05(=KHB_s(UtnREJVv<L<(S7{pFvqH8EdlxqO=Ndk%k-U{+N{(FhfRE{>>$z+b9Z_dvh71$lGY~AH?k0Zkcp}5$=OXH=q7uJ<z_26a@H&n}Eg~El+UfYSD2UXo|PY)Y;U$hfhRG02(k4)@2gghTsC&c9RxbuyGE!|94GF-xk9~}maZVP;1p%A$g+UuRrvMBBdoM~YM+t2!O4je`*#|!t<HD()`FQ#TG31oBGSIW4Sb+Ye3Wlh%{_sYgK9D{D{B-%oWwn;uVso(oC1R@4%Q6)gYr$&{$&=%ZrWxN*Q>85@s3!S7-6-O~!HAOZnV#sq84r>}p`^1~onMBFIXvbY&$WcK>QjtUrTw+IfU5dAsO?lp&E~TeeDa^U&G`xJk#V`}ma$<*s(|~pu|C|?(`yYR#n=e^frvWV69mej$62`Cy6-%m6!4OI3#Lf@P&_}L1$si-Pcn~q)K0`ekWuFRU(Y%qPTzak!^EtLWJrmN<QIM~drX&_H$0m4*>dX-L_Hb#wL=*)%l#c4Y;$8_brGHVfF}{uG=_;$?2C9#!l%4_{jSxo&X_}6aXBW%6vf6p^Ce>}-DZL}e7Am4OiH1IV#R%#M3y{)FdWHRUF{4|JJ3z#(UETL6P_rdAXh-yk#q(AziQ|N93c!t+DKI$eSm}k``D=!D#*z6tFa$A)0J)BiBaEBwp*7dX&%t2UKJMn!hs4^Sb;N|v386{ggFQR;#$rrMDFW4{Ai7?5t(cxf^7a27;}Dh>5=_$1DncS{EoOrV1$4&V<>(+`L1p$j0Wff1Dv-ZrZ>9{#Glho%Ws_>Gv0+eUuS!d0cmZ3H>)LM?tmT?#%%A7JVI;+p#<teu%%oEa0f!?o*!v3Hwwk?-{H3BREx=qXn|<Qrt&CM7H~Z9!AQwdD5d*|~zRlV(wU#hMUtvTw@srMPF5j}Dn>YNiSS=;Nb|sk_Ya^7}Ni9*)<UybqfszbjGXjY}*5<6pFd|zikwloGH3^}9mqB|PhBG)B0pnq!eUOS35e!oWJ8+slrRbbYJ^g%5w9tvq3C!py*m$OtKo+Cea!Ld_R}FDlK0mYyAMX|-HnnHd!+8NxFk+>+Z9Vg|lI99~ou6VMRhFV^cY3v~w*mLjp69SYmjdZL4T<-Lzv=MIoTEFjnYs#ONL1;h-0a?{)`>a6cqw?!;h#s;@ZHSVMc%M{7xd8xhnlGH6#j#pCy>ldvhg0W_bDJ%!|2tB5(9jzx!UCm8LWY|GH^_LkC^OH!}N|%tu_w1VXm(;h*VuNV`X70mrUT0QTz(lFhHMfv)sEEF2J@ee+o<no@2|{TDt~6l&|GW=-^rL^uzfQI7Q54S4I-TRXF`mkyM^V5+^cgH%tdvKa(@D>#}NfvTa$>LLvG0)##S$)ulP&(VuPxTwM>Kct1UGHd^+-2tXqzLey&x7@N|TeiX>-LGMUT9d2NP?RQ^@1&6jqbpvPxtJLQq2mVZmZZt(HMv(z1Dyf1Q8txw)CN>1`NhqUK=UZxuJy(KY5C;e+t5Dwjo!TrVKIx$v!yt$yzbHMy(^{L<R>xI~wZ@-@+?S*(&8QAhf;6M`#n(b?3YT!7BVlE2cu7xajid%z@b!zn#jEP58D&UDpI0^xaG9K<eu2qlfYf<1z)cU%Vx*u%OQs6bi|6o5WM3EuBe61GjOb{)d;&@02hPukhOTfJ#p4u;B20vCmw1tv>)cV{Zce78uV0j=-SlI_R3hve<L0C6-VQJYS%z1khN+Q2L_K0dEkYQ)6_~Mdj#2N6;0Ql}gnFzF5`(queT`;MK9*Z-OTkmzMGX$Cp9L_yf_3asLN23#onC!XDQW;5^zB2_##v!dm1Egh_ABI<q7r|8l`lQVF}8(HX<sdO1|`qVGUHRN6nH~EnDq8BJ`Av`^EZP|yuxxBtJ)Q5#`DaY=pCLuZ!(`V;LjNW3k8UZY`1j`|4Nr`!48=0L>Aw<REvSFh{lnTjEO%do`3Tgi-V#n&y>d{*R&m{y{Zor$+RYklk39)#x)F#s+r==1Qea!^n{ouGA0C&&&EC>zyZw&u@Q`T+BA7ug0oN(I#ucjrg#+vh%p%M)V?{P?u*{f>yQSDLK3B4SZmP2=<k=`-0F8Yp)Hy21gbNJ!n7`w8xr27=xENZwpb`|;3R~%)|$4&l>8zLyXPDh1W$Gi$2NSO@9{j%bueW}2i`%P`frjL*RU2FvFpSm+imd;70Jr7xKSw3GGLJIF-5*5p!P14cL(wwnn^s%-EIYuQ{KrnoNIQ7%z#YhXl+c16qSe`;q}!>YY<=ICh<_;gjKTE2G8NIN)0>q+%&EJK!$~zTK^D%12vM;iyyxNN!q<ExU4hOGZHh{m;7czC#9*9KKxj$;TCQ6s%_c-LJXCa;L(9t=vQ)iPAsz*Ks=UszjV~0I9SR95|&}x6RSXxazXhM_e7U_&mpI=S;Cq4ppK*O)CoK&Er|h)*pv(?ysTyd1$wqrpun(*^lmNe*;ci6pw{@q1QDK7cZWqKz-iE(r8;4%NT%(J@zE1qVs`gtOd_{d!U66#_M-*Kh6#Cg{Ck$PBG`3Pmz7-HTf(1Ebiz*q5&7mP{(+5>Hq^jfGy6l75~DN5E``UI9mw0A4SP%K#k2&6zbUqePhlgeYg|Q)vVHeNGTb}W>a~{Q2Vf|#60=w8R&iO6F8L@8Xi~dO3wvno^l~zQw#sERuLT4pE9?hI?M$;azaJ%+sWUkS=Se%bs@QY|j}Z8&yJMZ`^wH0YK2f85YJ`+~Y&;jx(M`PGsA`*N__O(b%=MjUE)BAfcYJ0V42{RZeKX4)cmL<t#prifO=^CBFVw%CN07oZNSyAf6~2V!e~)0W@D>*Id}~-_H%fc{(dW!f^hl8UA^Sz88<bETpbCkfxfvrAw!@n!o$*8ky}-ysYr&^#ZQ^Eav>t}OP=dX|8026~)K*+EBTgWhGCk2QG@7m&5nRT!NjfG=+q8$+3c4w*QAm!iYa`Xb4QfV3%}VeS5eUyS5~mMsE`;1YdY88@MsT6C4>beZ&h@WAhT)ZYon|wM938vvo5iIT=il}L8K_r_WP>``>xa!CZxBj1d0Vn#-pX@X0Vlp7IuJiz(*PU%@NpH~x??0b7y>CDL?Wjt<dix2ZRT0+$5!E#iqu&(?9-p-f~xSl#dZlgC1gevdQ<LH>3p>fkF^SLuLawp_2}jlR1**j0X~^P5hRz4EAA<}PWS?S36R^;D`-j(I;^UW;3(w;OJ)j+2YO~lm>#t^cU<Q9JaNS0;`X86T*JQ1!Y9A2QZ3=&R&~thJz9@dTR6NL0XzO7>naq0P4`tBVkm1K{0@-UDe1*NKgznUi(Ti(mmQ+Vc6tK_W(}ic5L9FXT@3k-{5JS9hz-0-NuAh=ap#nV^`*2=K(qH%r^<H3W#SA`as$bk4Q-4=M>wXAY0IzHFNBmatYW}haTzhM=Oea+5!DM&9)>C8m*y*f9`atwEk2PscqKd!^5TZ^>9QD*?BuwseeKZrorO##!89a0pbN4b>z2{r)dJY1*(M*j0E3rN$~fz|paZ4;q6LDB<XT?`U5><@Z~5pr<c$BS?}KxDR2%qn-i@-Eqe!28Ackm2KY$Oym=GNhL;M_I@e&w#UtiKjtjM>M^F#EaS%cr+j}%ey-r>8v2ZNWGd<vU6Km)*+pf4kk@IXOS$MYBiEEvus<LK-Tm~eTZZL(Dbyx|%6bdprhPeY1d&&k$b4Dw|)7KgS=ok6k}^EN|qXSO4b=Hf*sQ4*Qq*)@J!C#09c8u_}*tL;Nt$t`l^kE3JVjKCc-1IGdU@KmAyU`np*pEh-=5nrC$EtIT`GlKgQKjXpohn+!WV<CRgv}G9K3;lVs;T}xjRdnP3XveS#4h6IO_*XKZ7CE{QUDoE$3D#m`UKPOIVxJrQTAeg?O4(pjy~u3Z+5(Lyp0~RFZyg;=AIeN2=(EKDaGNe>RCxzYg;1=+!Fl$vjv^0b+R;$DapV!+px9l_J?cKsDF)oC2{=#`{|&)lEIMlz+X!6O7=o^~)G=(C-vU698D`PmskWuj%CgptKe)STc~7Dl?y+n!R;*@rd8T~NZcjd+34$nBfZ<;v9svirH-qq_8?qu|I&a7ccLY`r*Hp5bFoi%0`6f&TYGe^@#)?x&{=qvm3$up93Rmt_jwzPwL$ad3FAv=ZiZO6HHK>rgJg5j}`|Pel%4&x|@nU^s#x$=vMUv_VV)w((fZ`9oVYUC1Q)y4^2aHjeA`+|m9b!{Ddn%OLZE56rDzFRq%x1dROt?9vVfw?NRxw8O5RLve>LQyhL_@G1*^ZfsYWkt?jGSBGcGbHinh`P+3S-L!A8Wd2kFs6U4ET6@|HT!WW;$%n5rHys4}g&6*yUsOR2;fabsR~+-y6d+%p-bhDj_TM_TaE2TTS#T@(&xe_IAE(X(ZFaZ~c%yaC(m*TsHQn*1(aI)~JWN6Ke0{&k?PXlAA-Z5=#qpORT}nT;sC$@)LkOn(fL#ck+FMgZ@In6c~*QsE{Q1gd4@wk`mT9pOpde0)7j5t*YM@`IzP3W2hX-E9y3;|1*Z0)4JZ>=VqN1Yl+fW3^{fRw#(Jj)%7>Sy3usSIOLcd+n}pMtLU6xlnhElF}Ei`UbANc=<$r@gQfW=qReu6_^uYh1vlMhlSuXf^u*6Mu2mnN**{u!;6#aF^Ku|)5llHDox#Tqy-}jF7}tkF^ln-WOGi?Si3yOiO5R^Y68W_u=Ve3jo<4D?LID8_&}0C>C1NHvGT_Pn1j&^fkLLe2(TcmX?bdqyIC=hJatiq~epwiPq8BjOwfSj~(Em0ijh`?Ib^B9`vp|vHTX@xSgCr1j@)IU2dtpJO^YN1NT<u2wI^6uG@GeR3Mz$b;8a$2t0ayS$C~+tQ;&uEmiofGrn{uvpl9f&uy8}d6M;+mh{ShVEAUax(FfPW~2sIQ7L*od&C=(d2E<?R2&aos~QCB?ZWeMgB8XK+$9iT3z+^GU`&e?;(WCc35#ua9c=~tmnov+49f@~b>Ih^E96gUf^gPb{x2(z&l9xfDTD@zuIo#qCVEaN|Uwyq1ttJR&>!ml{VH_`hNW~L64N~g?2q?tADHj91>jC)AQBAISMr5~$WwFF?pIxy&07h8+EB)^z;$N^f#D>ZY^{N-k~B6F!__2sD;EPrOJz7>PwC*(R{LAqX^BL=-ZEglIWws0IM*Jw$?6zRMTlgS^>hFqo&#@_`T+$fRd6>m_`5f!hy9WF)1d1y~9tY0Cb30KBj>cB#Ixel1mgDiQTOmZ9SZ+>%qv3sY;rU5D%<Ff+oPBz~8dFrx?A44?8$q|JAH6S$KKD716*vx%53F0h*Ebb<l!)sxU`|#?b*?JXppsTA%kq)fD0tNf%vb`8JKfZ|b+As~&#Eu($_xO*C_^p-MJ(?=-Q;Yav=G4lLC$=(wiK2r&^tc9$d26O3S9O0nyz$`-JYrB#fmLLHn=)+-#!7E<LV<QnSdOdHVBnDYB=%K3^}xqpy-Lk~iREp@BphUE{H0V-19^T*zp2kGi;;fAJW#2}-v*si(HQ<6jPQ~r`V(2ISfGVUW)frQ>QKiG>hZ_|9wjqj{fQGl-Cr=<L@_**@PTR@5(65%)#c4IMY!uU)&v}-3akp@PN*cajk4v1E}lHn4$K7t!K0+fp=XV;(o52OEE$YZA<%ReCT&Otw6pTf+6k)W_@ZfoW!54V4tHhh*V^;}V*wn+cN9!O9^8>$!zTmN(Qs9$>0rC)k|1SUS?2Brc|H@MSfZ=y5zsZ|DGz=zUlAC+1TsKoLEd+II%*tU?)q!1^OnI(E`ysWn>!JZsC47PIrxhCd_tvlf#i?`7g->YDJlGMcmwEU6a^K}Vz=Y2a&fkbNiRIAAVS9rL}P6^oBM?cEDTwh_;XVtG>hbL`RpzY4W9t?Mu8uqrd}n>T-H9WuqTlyHaLJ600(4YlnVtOY(tN}+C|(^3q7Dahy1`RCt%$!=Hh}Xz&<QIpE44+E`N}h42^&n{teGU(yccKunI#HJ~AP!nYpblp$|5x*~?0U7`&ZABVU}=|4-Hfvb9JcF-#s|REiFioid(99eyziV50A=5x@BZ*|ggJksKj$<3@B9s23AXpL#WEGms6ZdNYnfZgdRs7nH`BQ<GY;9th<2IEMTzhgt23@vHfYFvy4Kv{mR#eOUH^z$?_pz3U_B{dSwfj*{%JCgC3T2GT(>!{>?7NWG<-Y2)iEInf*KfJe*Ecv@H3hpg!#FKpnroYlu?1nQbLlg3T5{JnuSwqAX|#@2a89Nl|`fZYd2O04T0=u6y*uza4HAt{Ptid(Dg->I3_65D&_K|#fgIsJ=#ZNnliM&hY<JTnl^xmPQ$l0z~4I{w_I9Jx=g)&6tYEi8`%<m}bgv%u*~@kcu?6J>&`Bss&Jx_cxk{{*ccKtU7Dux9I<)K@jURa^Lm%^QS32MKi|ho!X=lBzC&f5Dm?5&d<AD#Dms1X2K|_@(p1UbI2l{EhJ+xw#C{dXL0`Ba1^CJq-#~yVPOpSz8*Z<$!OH^Tp0XsTffF_Habhj~*I16BX1@gswbgy&U*U(?Anxn$j6_m)`p~)@g3)ulQR<Xw@1;59HnJpR$6QU@0GGswh21l)CNhKyvdLZV~4O<u7ezBABxZ7>2X{tW!b7S_}DlMp8Iw+@Rs8rc8{`YMn5x2q7^kE5L955kXyWyW>60_hqrKln&kUH1ag`K5^>!+LIWtNdo)^Ver$qUA<sTl<Lr-9d>j5BlTZ`+j<^Rz>b9QA;E0U1oR80Ir&adn;04qdH~7El!UcYVmkmKOM(Sgh=PJUWE|E)kqt#y3}{KjTF_w*Gr_U}&uiH4j0T?*wKg?;ITr>ha2Jx0=W=3}+kT7~!j54tE(#&Bc_WWct}WpWLD?{4mMA;E@gqE<;-i^mpD^}JM1!RKUW;WMS**IOmfDV7V%O$Fqj9}fWI&GNW9XGlWJ6hdv|DZw-t-o0GoV>w2)huilL!By4Ojb1EUE%%jxfOicv%ZEUx)!ci-S|)VW7uWrK)wqaRZh;r-Ox4ObXH1o=FRWiqq+gf^3JZTT(U>uEl<PgjQ@zl_{orej<VR2+hH$fH6~z$6tu>B@%WA4>ni{b@#t8ZH7F%Kh)#n63NA1uX+Ll=q!jf(~x6IWOH3Oc0eTF-1;H0olW1~nv)jd8gTalAN^@bTF9)Rh-RAres&+5L?b>i)hW^Y+=|Eap*U#dF@itm#~i!L&w2D+kSP&C&Gy{_TlUFpMG5vKe$pvpGj<>4TX}3ahc(7!>ZhzHjMZCO@(>51XH35OGUjS^?imBL6WMA&@4UZu4(%M!`JU=q-FNEhFYO9h;bx5Gt*H8I%L?Mz8k6Jg%+V`cHnCe)0PUU2K%CGVh@A6HT)P-=Fa|d!Bjh;9^qsGa4fH`FX8KFEHd7{6*q92;_%nL?_erCi6^>Q>NU<k?y3!2dE+>I8GtP<H^C30kTguSi`MWm<u!<m8Pls+m&RTB?qM8}14sc54_iWVKpi!cMIVhq=iCRXCe!_r_T@_B=&WZ&fI5)jKLo_#@0qvpjO~;|fOET(Wgwq_B1le3ckW-nZ)^;LIV^pq+0V(hJcK#oYzph|Ou6W`U+I3REL>~~qvp|ZdKQ@8CFv72!8`dl)5yR7^Y7|#8%=qyx4Xw@fuS?-2q#UM1jZCng7?97_xYeKl0M@GDZ1GUDwyfW1boZh!JjKct5ig0n=f=0dQmY;hoJnw7Fnh_;BMemZRc>eqjhVn8AHTw46d^TACaOjJVdBb3grcr4(qBrBi2dGZ>GyOb_Og&n=Ym3r?zSN~K%2<TVtgW4FUebQf8m!jE)==}OK|Zzs}G#Gm#44lQ#I5_nn=K6Zq_`tUcyu0UJxs->ZW41^nST5PjaQOug8a{@0CijM~F;IzxEW|kziLK8EJd3m(gpA6W{@Z9^wJf^TXg|(TUP~>j^o9vdkVWxy4+aFW|20x9%O{2A!~}aDw_23~g(dhDpd19uORasX~_)_BqP)q8|gEBt(3?%WwHPQ<VU#<O1kVjqw3?bF)OF)0t0j8-#p@?PNMlBQPH$4`mZBJ>Wi>kRpcW1GCl{oA%wE-zY&C0B}aow0}i}<|B6A@+2^Ozp{IDRg`~esl6@-P|>7WEZU$tptsKf<#i`Oc!e!%zsj328lZJ!7GQGmbpUN3ES2|mLqPdSkkSsWtKcs7S2C(dEyn14cn6|pDhx9xix6xfv4{+JAfc^A!_vqlTWa&Jt{YPOGz_T!T3r3mP>#1{XGxV!P-mZED(6>`DL{@wPmADM(ED)zL)yiv&d@tPa&skJNC#!*pUH0+R@;nb17}vo&Ykqy9Yuuc_&54us8<s$U*A1wU6?hwqxx2XjhF(Mg49j9UO9wM%Zz4kgxc*I6v4%2?|EGy8FWn#mDI^g8rp@QK`eQCAB71rL2x_g%Tb|BkS=FXqj`34xKuC3xGxf=QB18aKVM{?_t5}*K8ETE7)gpi#uzx3(+3mG{t<0}99H_}u8(-nI>3t1n-b+51^^GBJA|$==e?!ELQ7>ZWl|?+4@;$>tm=EspH}1g7yq8AKi%UOUT_N#b@lz)2i$HyXj8E&h55tB%39DQ@bWEIQIYU^uHJbKzUb;sW^F`!Oj1h!SCl$``QWk6OS8s<1{~TsNQV!0MqFjmvGo``wJ5be%!tIA04`?_ApJy*dK3eL)?F>{-2)MFL2<Eo%2iJgH*Kv3WU)p`IF{4$(HYiEtx98>2&+*nHjh?HZ}ni!H$2470_2PYPtjWqg20ehUj$PYusU$a>;~8aG0)<i$YLEjLEgq44h`Zh?%9UKBP-mFyFggqGv5r6ea}5No<@;bZ|eO>>tI=YIuL-gB~S)r;k`APHW<SDMY9N#O+43!xv1o7ZujyHP<6?RD%vZwV@gPom~3F-uKbo6jiu*x%St0RYSFIepR^&<?4LSHRKR;(pTo2$0rkrsw*GE_R(jsEjS|?F>?%TGBJ)RW6#M*Vkb9}(+cUDiQW1&`Y~i8aeP`gO&rm?N&^gG?xmQTQ>0#UetP-J-dr3LTrf>nP*POjNja;wLdYdZk=EwLYv`nCu%=tVxiN6+lXgArlaxry)>vQ5=l_8#F@}C5dTJgX!N?aWHW4~fN+fdUTagT;-cmts*Ll)(z0?q~7hDtV}DXu*{5YR6jYt_llqW(RYgHsFqfadTZAv~=*<3lRie=}mu#;c?1^(#jnqst-hbjhTgfVg}GcupEY&h%cBIWIvrC8-4_%|>GuXkwxF9E5(W)45KuN=M*tfqNSFoex|DzWmiHBd1mLy+UL3*`Mt4e`%sioS^RwI>t$-|7IExc4zF1IYe&YpwaRLh>%5kcUp&S4Qd&ICnsksy3h86mFz}@DXvy;Itk@%&u-oq9JmA?>qPM^0Elo~;SyPzK#C)X_ag_y>D!jQB|fF6=TjQz$fg&8z+=J*S5w0pu|$~@i%Xmq3?VuN05lvXywyOfO9BJow*GhZ$<T5&G=G@!|7Ia^>K}EC0cjXUK%ELig2=&(n*`iY8hDN87{`J0QfQEu`W!?eQt2%Fk25DpvUOY-%TRfrmG@$*J>tl~kRU04eu7B6Aj{Xr^kb<5^y?gzj7V%h{AUYjEm(Tp9IVEaCjdb1I^Mf$59?@s1ZjCXa}A0khsC3ZL}*qah7k~-5m<aoy2syagj*+~2ej=6c<V_560$)Xf!_}fFDkE)E78nyMf7V8{Q%hiYAHnd;SRCuv#>wh2`^XuyKREXgGdC$18t6o<KrDb2|`1PjfyDZWdcXy4#WXbzJ!y&Ef@0gf)7Wwm%<HNHj#e?@+Jjh6p?ta5$rX<><jS=HZ4UNiqZ{CsM=q@5z^p~tEYJqXtYR%U(RS%G&k|b4p3!d=?FBG@4$?x$+l;2`X{I&X6%G21<C~m$oaE~{OrtbiVqd2kU8xasMNbq`q^H=jZ_I$pDu~^zYlj5@TXjLC_dcP2cfHmG4XGYKv$q08%B^viIXW33^L)brmV)cOHD3`m#*rpy2)W;|4R{E;<p}4h%2~FZ6~bzqAbJ{_*sHK|IZ7EPXrjT0qYs42L(g!8)VOBEm4omBG0~-kF@dP4<uuze?o>M2gI2M=wEO`a^Ljc^(HLHnmOR*V^xj2sG%?ko};&RlEC&hxi%FHZ5$~{s2l4Uya*_NIgwFneZ-rFWN0k@SF5Eaf+tox8ov93?`_MDfdl~jUv|1KoQ6l>S07L><q3zW`{cSSxvH7CWF7}-%crCFsqf?PDF~4XPaWB3IAr7f8`-bkQ6|`8JGc}~I_1|P!_$CQn7+u{sh{>Xb+p^>-MR8n@Em5$c!o#0N5NGD&ySeKY8%IF(F<c#;DEKQ4S2TBq!1Tmc}l&}Kr0!LLu5`m1Q_GJZHoky!o!p9tPdAR3EZy#ggv>_*=;6dsoU-xxRW>>jyGbaV>81Z+y>k}HBg!lQHQ)n!85cGOPQ#p#V0JznZ;XXA{j`<G>_;~+qVXL6IVMhy7p`!m5chHmU4+gS#E49t%4By!m$7(S`kmkvRE#to4Dt-OD5aPAsXod;n;x51?kG_4NMlfy`}tfcV`!OEC{XnOZOx*k_e_|vQAySA6HFFRI|6T{|D7Lyz%ftm%~$?VIVZ7S4wfEn&zJnX5_*;I=NK{RHMY-TCvR#G<hKMg$iR@o=w){IIV-qfV9nJr}JE3I73~A8B;z^ddq=%beOjyt^C6Bj7}l#<(g1=0fs!vXz1zE2sQ#axKCV5^dtQ=Eku!E2bA~lDDN_!O?x{qxmt0E8Y+i&n>iYrxAaf)dm6$Z2EO|e&n8w-8iH~0^#dI=#D#4{&q&M}^AWu&=?fIo8t<q6iA)t*nSDZBUS9<}xN4|+S=q0}-G0nM*b7PQ4h#jz(WI0BdxxltbX&$ZS^HAO%(4>sv>IU9;CjE%rR<TrL6h;q#ibIx!WH&Pxf35mG4N4AQuO+YVT+lis8UgZBz5)ELs>budWG)0q3Md)-5gvA9d-+K9D1DBWMZgHJxD-tAXaMr8h{-v6j5WGQD-|qWDg$F7&8?k${B+5%z7V-dGrl$wY7%6$q+llzRoA!%%nELz!({U7>NM9v})^xVQk8m<*8k4q*t^?awNt-)Z8pU=1p1sqACH2T+4Q<BJP9lmpPh-hNSg$orPNhD3}O_bpd+H*g`)DTpomOF~d9xHC?fF%xVKhSzY*H8VrCW0U#Ok!ooX!?hzEAAg`(Oxofudt>^yzF1d%VdnfbML_kxNIa+M(ZnH!1qUE)p#I)$YtDVEG?5-dFtH%_pG-BrXRmg+td-cQ_R;UXlum*FUQVUth3ik0@$$|w%heXb})qRDj1*P&Y%B>~WBHAo5c_5lHSbQ3Hp9ZWB1KDTafhD7Dk^GVasO$_xoi8wpBO-fszYAqMR?fLwTy~l=n$K|{SkO0zb%5jQbm?@>$aE8!;>%1T%xuDdHb4}DIQ&T}<yg_TbriB5*(FZp_$Ae@P7rUWsNDiPNL9T{*BB{~(&h5bFH!v361qW$4b#6`2i$9M#cIGt8c;S;o^!<OcdKz67E`!J%1#B;yTA*`Yd-YY%2zqDfu}2iKZnZHx8@lE(j@E+b}%?jVu_JkxEk;!fdx<(4-OO}RBj=GJ_r~&9qej0AhkP)Q1M!nUL^^uPRMgSRP0zQ0bRH%J;l63Y$BpyWxXsd;^Zx(Ioh-vU&2xMjMGmn-$;Q|;o>}jPzo3R5SWSOlk~*Tzm&Kq2^obSpaU%)<*11v!qMaf<<rF`$f8;xA-9j<Usd{h5fah(#eBeUlF@|oMweh1RkUfAzV%zcQmz^8>C~sIWg`YchP%V+#&`FNv#e-`+F^2oZEaB_jk{E^12O&3e@4%VPPq8bGynpn*AFX1C?UM!VG|*}`a1Z8A8851&vX*}MTNMwh=Oui9@sWEUi`?ufH3eW5(cJZoW02=GgDIxxuNqo==3J1>a{{k_eLp-cd8`j0Y{Ppaq3)zl8v}W{>r_-#3T?>Kf93u!MYP$Hc$Oxg*c(wwKXHMpf^vfA<#v0nJGwF=2KAwYCA<ob9X!yeB5mu_CrcwC){}7bWzlIk1jV63CNE8WiMh{yx~IT5HRgv4Cyo2UVy`A{U3^q_NrB^YLxt4>`NYj6IHn#?C22MjUwS_!75IO@j5Lr(gMzC{DG2Ey@8>^J=u<0ld(-GcHVL+=e3=#+d|siOla=pilN!W#b`iQoZ19Fi!GvjfHo60#HZT6TW_1P`v`3?(NGam&YI<~OmwW=+Il$u^Lt}6r4F3?gylt2@I*SjkV!w>JsN<ak&bu)c?ae0R6Yj@Gj-e)vZGg|akSxbjdp26)FlnUDl#3`v1(sz@53Y5aE}V<dB)@UMp^3>&v81E;TB82-_mE(t}nl~u#T=#jt5AHP1%S{qXW?R@I{Qs8doGE$L$5`33e4x=$VshEk&TG3YO^7`FWy~n9yo4lyg2YApfE;GCdI-pDKJZ9V36*2KNb(@CM5F@|o-~^i(_R6q8g)->L%f7{`QQ?I`fkHv&mJo`k5<v!?Q85)r~H%tn<^4LQt%8v0D2bL73+r4wbOWCTBvQF7YPb>i*l8*T~C;4{P-x>48bb$2^I<0fxha8&#hcsO^bSb&=^0PYAk>DlGThC4&0ZN2C@;TdvGIc7m{Q>HC1c_HS;fK5_Ig$_c#M)!Wn1<~2T;8?p%VFrOQQ4q^rpgDc`;=e9)ZXiSpx3%_z{t|Liuj<hDhaLl}s%XDpu@jr5yHHYGVUH?(p=5Id6CrRv&E^dB)T9&Wc@9E8_>5X&Z{%8oN#4Li#!RKy5XZ`O6CazcmyAO@+4Rj4U1B;hk}h_)bz_z}(6N4m+~DbPRlqa{`Ji+5p@eL*tQ8xR#Hv5TbMJB{J#`d|b?V(xmRU|R`@m#8j51C%11w#&gwN3F{_k@A)nBq;p!28?4<SRW8fFm7R%tb}jwWnayf;0Y%STWF9+#!G2QfX%s|8l`B3HC^<Zejj0S5X&0Gk@~iX`cd1&P8j&YV%<VQs4(IOhj<AB$j*DM9JqB)NCmC8Z#qgq6*Eko9m6xijFPlt6A4ZbHIZON68f3@>*SUgK60vy!|i#Ar}_@Q4~Kb1{r4#eRR!U?&VHRHC5;<&zy1ej*?hV8581u6WOow`<_XABnv5eGS(Z{2tsVkONWE1%y~UiK@T5JflygjW0=55U#N|u!<t&NVoGpThDf_7-<1wuWHM<HV~P78?Utp14V!RQl?h7`?6xHB!C^4Yu~xvB+UFTIXm<mCm^9L;0L?v&x)H3NaQtvI;%Q`Z$DrG4Kt-@ib=c!Iuv2N)D^vo39~9+?YJ82!2{8=rq~hr8E@948krxn6biWG{VW(qjNmDa_(LGGCEliRAj?8K9z$R^+S3(o3;JF(;2EU;y}wf55A*Gs#&;*m<N1S}RQY2VP`kv$f$g^K7XyNW3$vqs@w2JF@CE~~ILE*q?%xEYMuK&IxO~fKrcmo?X{Z}$aa6v!1X91v{bU5K+%6n=!0DJUCg}SZi{-q-*CMNfTq24op2}UI17WZ+^L;eB^hXUzO=Gur6MZBn(6`j1I^@vPpmXte@Q=BlqMCN^&zXXpXK4Z0f_4HgskHl^z6PC${*i(0!s)Zw<AyLRtz>@>yAL?2nEvvvz6|u`_CjsB4v)RhQyElewwQ$KR686Hukj3is!=!z&_c<oS$&4iSFHJaRm2d4989wD=jL^1qNE*uD7CLDKS&Ji2so4ip0tS~bAl~-!9Ff;G$Oe`6HMZx6MLtJSb^Ayk)qlh<xq^|0>(6xoK2f5v3tF*rIUOalu=j&j=3>8mN8{%%P0Yp9(jGVEsCFDK(PUsq93d-ZlwIj%}TL?WEpvZR{kUB%IiZ)dnlW5I+IY67zKdr+BeJzM;S3&Q#pqol1w_DFt)V63^M2i7w{0i05CUk4ZpXYBLG)l&?Xuwnx%a-H0mzV)HoHT)}S;<ejQu57F%&+a@%(7R8r`fa7+r`acGYhREk|-#kQc)%khGFTio~5cm#@Hrf!Mpx<oc!K+1+ldWA6x3<?uBgK+tri4e>FT{4xSYN-5`C%D2^?CPbrOw|}Rj+iLX?1d!|3cCESMmS*sTY*b66Xud73uB-`f+1kM?z@WmrD88kGMU06LsqVp{>@J!VGL;QmRrB`39W05o92^5auZ1fYT1^Wgm>i<5AJfp&GJ#<R7=v54*J|+J_ltnHt4kQU0V#Le7HEhw{G>DaL1or0Gr>y$G84K!d~ln?7Uvu7~AH67^|j{iQ#oE%Kn;<XFD~o1_5WREz36*eKmlKoYW~dZ-pv6h`|)EK`=<Y2Ev$cvlCL=YJ(6#3aSdVDcwiT?S)g&$qw$f1$ECbLC3^-J(4Kk7huUWS^Q1@Ej<zkZGleI9uF&>G>3#**wmUxliHK0X0lfH(+S&T*5(mZDHd}~+blZcIzVe))j)>vxEku_LHmL}mM<wS?v1?Ft-weH&3%ZAGNJaX8*dh&Q0tg2HZyKPZb+C5g-OYr@7?g<7VGoEWJzj4&E~XULr>h7k;Ha85Z9riuQ9rou?0M+mf9jO9ZI!^9uso4H`^BOb}_Y3`ZKjBg9Ob-Rr#v|?C)CSEw$cXsPd2d##75Td}^t~1Jz13rchD(4^OtuWym(+G-@R+wUWWq>nFC_U;Z%>;ZJl2)f7IpycY~H?UgUgB<`mAqmKNNnizSqS9s;`H$o%LN`&Lg%K;XB*agRW?Pgn1H1l)eUF&VB0B9WEzaB2R>I1z5`#iG8kenG17U-cx8qM#=yQ{A4W0d5wXl+yy&b;jk=y(0#L2my|u$B;E%FfC?@78NNFE92?GiF@-#oSd-EeqKnur~yTeF*uM<O*nY9QNuGzV3R;lu3wOM3iO#U~>>Rixl2tHhSxiWmfkkQtuEKK=n(!-<c{_p{}F#uiV2=Y8x=TMhBAWOG2^_vnAGOPCvM6nSTXVZt|Y|K7lK{I<iFdQTtIZyQmBr7~KD>OVs)}NUv$rC#@slWt1-6>Qb5#bq8tJqN6w7)%xbDl4vKnjP*x2Fo(O@bn4CF5@u5rGSu_QVn$QVHLYl>av(Wo$>7?TGY<gqTIV;nbMYDoH(9MF=d2PQj=s9_CbA~V*zYTj=!+h=(OYR2CuY}?0hGzZB|_0gZr*4eJJ&op?V{w0K#$Qvd1K5>M?jVxZ*U(<63cnH7I&QIvM-ex;<iJ*zAZ*qtpOahV4d>rJv*He*}8;GwQ`{?(7zjcegw<sswd7WyW%bBst=o=O+UvV``*>8_Q8v<5lQklU+%TKSslJkv+qKy^gFXkLh?lqHj>=)e%!fy<nGer{;%Y|%aWUSf1ZF>-T@?pb*-D*c4A+o6;$*Qq31nc-0%zE2@Vg;NyoT`OyZ3YVptJ-r95eS-ugC`#YMaJdg-R5SfL;o7OFzR(x}93A$(FL!iz4ih4TzudUoMPq=6Gi_*R`;<IuqINl}$K?|O~KK=3KKD~;5nC*m>-ZfvsPDH=hxQX0kJTe+xy5a~JjElQ5Ch6MAL3O8eUx{6XdJYwG_fYA^VS1^E_GR?U2lnp|5wg*AMPA@czLNad}vc}qU_vGcuIP#mXt*Ix-0|9-9VFm3{T#`hYHr%Uxlo)EHXzez+F!YAI&4G9iv-83hJW0SqE~+WX4`}~)GA#oI&j>az5ksujK*6*3tG3-|Wd<>35IxCS7dsoRLDX6xVf?stXZ~=Q{O{njD4;J^pft#6St6XhvYHY+%Y#a_I8evE*Kz_U;X?2lD%H6>+Re#}M%N*1qtFnU{MR*x{d4Z@T8$Nb`kl9wVDk@ixkxqAjm|qluR=J4hjkh1?~4EMoix?0c3&~dFVn@0jsM|b0(C4F4vUhVtx7)mj{<^wQ{Y9Ec1|PK$601OXfQhQL#!~_?xKZ{@QdF0hye@s2TsH87a@Rj`~C#IH#K}6&Y{Gxi%UiozZXmc6;ty;bzxP0`7tF^E@wraB(iy{>>GmIO3B?9+=kJY|5DDArJ;TdTiU-e$gEo!p_hJUEEbZCStby^{7=&N4@f_#Y&ZL+yryvap9BP1{qH;Me}&!coU4H$;u-7WY0WCgtZzL)e`RAVTwTu7nI?tN`>y)bC1O30ej4(tI$+w_S%PLK>=Qu9`aO-vghM=s%8X11R7+JhAkFt=Z1-xNELj09!K5T-Fp2e=D`P2a{)(|H0bAru8t9`)YHYX2<P6Oai>c~$F6)bir|6S)EZqccvaKT5bf@Q<F`sQDa2|^W4Y~(z()_L##O-;akH6+Wn-j;Dr4BnrU3D#~Z{dmpiJM!bN`opLL+HK#u`gFaL)eK<_$u6(1Gyr#o8c+FN#%Tv*Oy%1?6d?a=Z!WFFPEb&5aDYDFlLo|)N#q9vx8Si&-wxN>@qMHAKylebTL7oW{+iAy2dc~Q2Ta2;OgMN7)a*EFDev|`rT~kYH#lr#S8$o$rBd)&8Iso!Zm#JIjIQO%4&QLD*UoW)4qCJ<j4;f%myz5opefqRZJGBNUyM#B_?JmpQwv3s-()7hJ#WOKG7yqzVt^1*7+7d1tF~9UWGKI$Ny#MAvD)CrlbC-kHbPIbx@lwB(1F~n)xzqkT~fMLTOYAjr=<E_5j^VK!*Bo`^@)g5}UCLAZeE(Bh`oFKvCGh%1~&!G>UWE8I4iBHO_S*R9<AWgD`aU6HcF)PHv{@&-0+0TOVo(QLpGx<t@AunzF)FHLZFINhyaZb->-DH+@i*I!0U}%2+3NaW6R&!R)hm5cyXMeTyQ*l%|j3Qe?i40d8$C{y%f?$2IFPQ)oE*eN82^G1nto*^mfo=KMz>(G!^xVafgt)dAw<ST$H>bd}LE__~Zt2oZ7<K3lsd@#^ldJJGW1=D}$O&zxmL9d|j|nO2K4XK;m1-U`cXa0O$S+`AsS8wViUu3~S*pE<|gz>~x-k^}_DWdg@bEGwNh9}nRN6x5-wh=E{+QV--2c;ZpwNeFB(dFqHN$YIeLi8`k1z7!g_r%2kz#bxfhGu7|Enp^CTIb`k7evBxYeM`$0(EA0rLx~1mvs8BOGeyrn|9+J@Q`YB)2KlhFm#oqd5KzJ`njDLVUB9rw-!CG{d3^220~Fb*))7`*E-2<7(z<hYiE8n$&j|F(!n2O^hs?kY1F)BD$|q1Bfiw|@$Fp#LX0KS<-`zH231ZnE-R@#ZvI4;>I-z;)&@&yvmvulth^u|PM;sJFN(Y?85O{}G9x)YV_^LkC^ym?ev~!3z^h%^))|qEm1XO=dyg=wTOQ_NmWq_DhN9`4=CfRSaasY<k0mK{xD)!tgM&L|_ItM5RF%22#Sj`f`Jp;bxP|&_2jZV>8ew#5^Kj-zo;qWO|p1GJ*)fTHO=JLeurIa#BnIgR@2{mJTV~nvOjPL@-0=WXK0#yC*H`PZ$)z}UgTq0HeptzF(L}3qmwj;!#ome~xTy+qMK3;MK2`p^==#P(8D<~!mHnS>Kt5&Jq)hJT6EC|r0fdz#HZ+uYH>bY2#%ca&0r!u*~F@TGU2#A8gRvXI%b+tt2?eWf%S^xFu$S|muDoOKD`_N^3S!+=&q*^N~3XBcygJR(U1nWYGx+u-{`BVbv&&PtMRZ!Fi5Fl7Wu@Iq9B_w}Nd)8%xnLldf%d`-xN<mU<!$zev4X$BQBGpMGKKT&}G2jm$pi7!Q0`S`=@<Ad2=aTn#l)&#FoIuZKffJws2>9*{Y>-kEkn;c+_)D%NQ14>`SOFJke;07zAt(SyLwWBDGVoErfQ%z3iHM&-%>r29oKqE390kfH)N`410}ptZQ2qdXuJ}@cQvXI1wzNStuz-p~{s4r@>;VWU3=&EMTvbz5nc;=!@v0v(04O{<_#rmMH%OsK;^dhtNXnx`qGS?*5z1uJhY4qd3KA_}^6(&mlPB3emfl7wJCzwCE+V%G<&4xlbgrFh(!Z;N2@*mNsmFJ;XM<itCt-JV?!EUUw1hG)xFr8kDqXX`pFY3+pSuee7?VnO-LT`N&&78~<D*VD2a|U&{zvbQ@bz>tI$7Ur2qk>9`jkK2eXO!6qz~P6@jbrR^`*mx@zI_Y!uTG9@5$Nyq;%B1o=)AnINx1c+TxFX!}b`T`gHxGH=GV#wrd!jbMYkx_n(vg^OjT2e;g;B@uNFArJEcJeT$qMQ+7+|^nbpe6h3W-^C^Aj?k9zDx~7yX%ZnXnlv5Mgcrg*Lq5x9?1~y}%;S2nyS8W`r^US*DqYW<dMaA}I3pca2#IAY$&@vOX`!pEQ>pn(N5gm<1r?Zw-8zybaoC8HUjB?G{Y4IjQotU{|`GO(C<k{Gatc%6Pir`WW{E=2R2}?jkh%f{P5)njTutk*ObJCUIa}qxH5c-Tw<=d2Gr2Q|(3FV{n<#*F5J$g$i``^uo2>;Wmj8nRvPW$7GPN(zvo|F#%U-bCSU!3phbLk*`@O@HuIOS6pp}R>XlvMhI5jxs1M%n)Q<)pA@%NM#(7vAc}R)jcAX%%;Ct5hiDS#9goj0y_PQ!zA;Ho1zS!4n4&EJ1mIm?k-8P)aokqWV#JAllrhqT%u3J-~;OXLZ%1=?+asXq$jEi%VlRXgCgCB9UWfJqlUopU1eCYaWGbG+dIeUAmu7*<Wm@@V%RwKb9SzMxt2QTM}DoS#Q5WtgTn&WMG(iN+KL=5)v3f1QYlH#8x3zj+LKb<*@TVcLx$k6B<aAn7OK|iYrppCYLY;ei4r4VXj+6Yti|r-J1_;Js+sBpng<SiE^E4t;`p;Il88;721}o%D!VYGl3JngX_lR#s)jr4w)t_be<49p?@a%=}=VtttFW@A_xSv#{YK4r|S>C2#vL1S5Q^ZX~v6b7KPDIxw~3F?k^2?`#$x-X2@Dm!`U%!042Y67;29&^C32(MA%3qH>1&Lxxx%u_XutG+yOjkwb3DDua<9#_@IO((V*gqiWN98ER^8h3d6Z9EG(uChlK1C(=!fy&rSCvgq?GLX<K2Kx2if|fJ$V8KcVzRo-%nFpWG-B$z(Dg+{1+W#NUJM5Xwm0q=ON-c|Y3jD%3^4%>|DaiITTX==PNN{3NlR*J95_qS|Xta7PHjQ|4KRtR?ACr@2}!k5Pw*Wz{8BQjLfpAyKNJAk`9ITu|(VgLo&Z*3t**f?_QwEHEk;7Z!s$LHn38puKqNAmX6nfWq!h76z9{)6)hk<RW{f2*64rCzFS_(lq7`^Tegl2aFCJ^-@{329n(!{4iv#bv)mdVF)#}DUCGVv1ZI#>*26vHw$+-^Y1CF6{~{wQTq^MsbSd2lL6z`yz|=G&Xd6xa>cr}jw$54<5Utn8F=E&*v^<8Di&XM_!_lBTZO27p$QG+`K*1cW;p(Iv#G|@M{}j4fo-6wRa~o>H)?#7wryA*ARZzrf2ht#qh>CWj)x7~EL0s}rXjSAMiaFmRQf0}#>F|jri(RXhk?;~6uHK}Mw!!8Kc9?2Q$6L_LFNlmvrt!TYFF$Ahs%GLoiUDgQw3Ef5#=yvv6+SKPYCtP^@Ov)CJ8230*{H&=A)6(sHzY33Gwo~(4k7ynf0b<MHC@xlsP2p&?d+<8ceO23?0W5bs1-2Yet}KlWj6}8D<p3rfDO@Tzqpg!LJ<BpYDj)JENUNe?Bp9+AemjAPZ0lW?W<c9+YlUa<Pse?11fYE5CG4Fo?q(&IhPg4^G|K9bur$$~FwTGLFm!<nqlJ9X7lj)kbZ#>Wf;rKKp!eA?3t?5iv3GnuST?q1Q$52!FEir#rWvZG70Ypl8}vnMv9<IVrL4(T~1yp?t^oZRNUC*7<dG6t_utc8?uOmhgKY&gtRvf7$h6j0PD}*y&&}@7i1T{8&GX*}y=^Zh~YzzL&WBSu4gf8JBSOd+LwpZ&RK=A5z)uVCBwu+t)4SUaI+i$r=r94TLP6EtzPxQ@x@I<Q$0eosM7oe|gycs}GOYDaF97vtLxe*AG1<PI{CYh3>+|ZZ?|@wOOx0li{Nv5XiX;s}9{Ai4M&&XuoPM)>>>`+D?w^M(t#%==@Tvn5^CCP@7H6bmx-!4CR;0+zG3QCD3_eC^^qR#D~ak)BS}Kjgz+?^g2;GDBfG$M1evC15isMQHMgu4*N*~)5}=oAZieac$Xb}HkM3=e~(A&g_j2AAe(78VEEG-q!xg>5~xZ|-LRce-~cPN5-hJ(xvhTTzQ9OPTtRdk9ju@F;c8|J0R$=l(J+p&KsUvKE9~rp>F338RaJmJ7tCTIZF7+?KmcV(9of!lT^?V{mrEv^CPzJ{Jms8}|4qm<)~Zn}A%nT{%9Eku>ZeD|B}8ytb)qJqCeSX_tX{ZI@F8_-i8HJTN<Ot_uykrqAyY6!s!fvX;<YaK^g%gQ4vyt~Iqh*djjvztm+hPuUp5I}@cPuS83guZQI&ZsDh6(n@K7aM#leV|XJJkAgk0rdM9;p8T{3FJ!ng{?f?T5u)!HL94@WIkj{RgZW2+WV1RSkvQ!DC;f`vy#BpF0UC<_xHJc3L_d$5+5V&z2`uy!cVIV2uXU`tKnb9adT*@=~qYr=-m{?tC5j`g7~&qX6tTFX-FlwnyMPPM5Gqlpd9#6<0YC?4Y6ky+jbj8n6WM^s&Hf-P)F+a$D2(=Hv2ssTa1wK7D`z0$hFaBNsH9}t$QS{G$PRZSf5WXZgOv6f~HR%Pna_r8Y{v=OGX&auu#X1$Jx(jSsJ7^8DsE8#*)*nY0gAR0^?_o2n^<;6|S$DIDh`h1@L_qsQulN-A-!mw=c46VrzL+7(Izy9ZQyO+tiE6TSv&ah<`xz_q){iii;{>$Yf9$g{KsvVs1A)2ruepM{4intwPVKOioRfOTqm?9DVHkiy6#BA5Hcl#*U=FiDB>Ub(Ki=L~6(xTniBD{=s(YGB)+#J+7ZF1+H(%<}-u^)9y)s3~Zhg_5sb=+9zsbip)G4Dc`TU^K<9sr>5D3Msi6!PyP#rSK*fDS3m##T4ykTEg18{M)Tqj=8ArT518VS_uUVUzT)ks$k7W`d|`{lhM<S*R45TBQ*H0001kKmZsVB$-IW(Qq&pW^p7a9|U5FkjV|j3FDP$U<gGSn&B8mBtZlMARxd%lK{{?pnnMDqtOL66{fSp1uT#D4PgMRc41)&8z>tVZWD@z;nlxIFjYt=aTN?9K&>keAyg>k7Wn864h^B($m5d-0Y40pZWJ96A}W}Ul<qA>_SgWzv2vvD8oP!!FoXgGU;$A*|6*R9eV;&jZ^dVCf(Rmj;s!WG$Q=G=)x|{jN+b?PI_ltz))Z8ThwMub*&LA*=`Nq2^YpU&1|jics^5y3{syw48O_0J9acSU!_NwbtqTvuacuj01P`Ygy9gh`YQ={8z>kY=v?X8I_HRuAPpATgPvoZy1#rx(?8M32OY4a~9(bo_z*ez=LHfZo31{4UiWAll{9YdUhwy%f4F1d}4>znkt~W&z)vt@m62VJa^F7;Cc-_%}OR5A{DdKpE2G1#r+zdYOlPs+bG#Cy8T4^rbt_7TXS@WKDHe@F>ISZHpyTrZ3K&PXbeYsY+QR)JVjapJmM!nldWRWbvtz1dAQd}DSK3u7LHi7%zE2cSrX~I<NyF}vLwR2E&*hZM}I`;(c1WJXTJ5fvVHDP=x;3HW-46XV6&_Q|eyw1M=(U#&c#LX=2&QRx=;*GH)o6tX%t%=_z#T?@Dg}fB`2?q2>K}R+*weaKxRHeMYpb5qUh+MdXb;#M(JamnVv#;hOzmw$p@<s=U(9a{q1GSR}*lAJQ`R2myaW4w5MH7rybdwg~^#=sOL`L13MXPq~-B7v{T?j6rr*hj@*Q7qx@@;1DKZLi=nwU($k3lJs*9TL=G$@7JTC~ByJ1eqcQ0!06wo0uUJaLi=MseG|7DUT?a@S!xL=B5jz~Gr5V0)HE57VOD@KY!EX^bLxBu?fGb8c1DOr1n>CCua7Sq|RNt@IKy5NrVXxk{vP3|=6%o<i^gGGX(3%!E#+K@mhq915y6*Pvm9GEIk`o~)E5vR-q`?m{!|(i>3ciqa-bi8~yttFdBlO?6(tpSy>QXT3S|y7CLpL;}hI{MR}K-T?Q_^LB!^)j<Aug633yOASj>C)824ELnWjE><6;&J?5MNkwjwf1BR$zxG~j?T?z=$^KC^hIU<pzM^^{nPZI#M}Zu)&h*iWTafO3vn>ZKL0PsP0fpNX)L}3jjY$PxA!gqzCrhmYO&3W^PR5@Qrn*vHf2OtkcuOy_qkCR~0hhuGdR^n909YPttb~`=yR=p|c+dj&^kT1^*gz7oF!WoMKbPyGc$5G{A~_+CBaEw(V_NRAG)LIIY&2*o*z&J^=_?Q&?!Iu~psKElEES@5i4@16ba1@GKtnrk-g{;|0fz7=P(&-E3i@<QU;k_v(TAt>Tr(&AyqFm3*9w2Xo_l>>w*iBjI9(7o=FVE<i{=>#P{1<mwYl>eQm&ffpX<CZ_(8OF0I*89Q=u~UB;7}`)Ij`%b)CsMK3o@(-gO{kWAD_M0&H=sTifE@f`ah#UUDrCCgOSdGD{>%lvcpTY5lBLQ_gD;7Lko+T>g0&7>8<a#Ln`l(d<#;yC4jCq{c!zf5ewiH)UXAvj|uTbezpdr$W<Yk$IFK!gRPi#^GaVBg9H%HoP?eZ@atm<YDZmv8Fq{9R^9Ac(_)I)<J-MppnNKyg-P{U~E@dLICDP880V>8LVIZ@-W3rBG(nWY#mp#*#|ToySedH)vO^Gc=ppBGfkzi4v-_REV{z=&-sioujukhE+F+iFWKp62$n^OHjxgCnkYZYxqJ@VXE`X=!X6(57oWqYd_fJ$vqC7&s7>4Ra^nwj*#;>!##K)wb0l;(GZ2gq-(_IHc@|+$FRRL>lFl}3<@RakGeA_yJ<5*!MTt}u=enBOHGx#i()i(>MsxYzRZE5EqW>6%nJeQpUuevx4%iBY-$R6~%L>DYlu9>YR5=u@a}5aK34PUeLLb$Yi|rFtm$FyYWul|~2TbrT0Y>KMOOUzo@0)$k$B8M!os5<Czb<`HcY#+FWRYC~-VthPYAm6QF+@*ianvK@s;uryMsqO@0I}*uj?<SbT0uksua8%%fLg8x2%I%>=Qd8*#9l5l#4%4BJY&tl2N5|E)!--Nq0`qLz-;3dv#-#}RCO@?j<pefhNp=6qFNSX9Pe;3KjBy03$y#TvO6o^+P{^M=xuRgJS{Jj57@K8l&eCM*=JSG3Q94$#<&zXMGq;Otr+$%gSDVqFfW5r+;c&i$(SKdnVAsmBb6h&STETxwMmd3SNHERS=UIIOz8FS9S?YnR1N<n3RjuAQY<Q2!Wa^iKR06vq7`z_pTB<FCj)8t`D~$cNGM~AHvHz959d@|*(C}aF20gwKi7czBzz2AhW-4f-JyR~Rcv6$atSfLW&kX~IF*d6nIV!=Y3Jo7?S%Q_fCz|?X91T@|4`TMAz~{7h=sIw$$(_>s+<~`o;8SD6HXNi82yV=0-((f0lj9_GzGFq@?~zzyy^;x0*C-<`DuCtD>gkt!<@|(>BHbFESQ4x=`y+fv*q@2LVKP8WKq-2Ey4tBfwA)FSizx7U%Pkr!}3PPcYFqHHaXI*kQq5;uFQZHhePn(P-wtTc|+UwdxaOuDVc2uT_lNW&PnM`f2-2*9DIE8$aB_52GbL)|6hJy)<>{rr9v%$wguw~+E_0ICgUAaFQ&y^F7m_$0yc?q^O?G!oN1JUzjISG%1s=1aY@K0f>kT}Sg#5S<pd_-GMg>D`MI<N%tOZfh?MG&P*%JNZ-mZ?Pz`PEU#6yAS=DR}g=JKzwlo*>r}xibd!ON{edw_T9!u5lt1Hd?tUK8Em)>Rxw#;L}53sO4XT<#IaZO(eu9kOl&`?UukC{aBW6Mg!`~<}S-aE0FAOFvAz)cK}m`6qLiYfpkq?0*`K%a{n#|d?Sr+5z*rHj=!6ZfH?eTqqQB-?diNs_%n^7|w|a$s*o#Ht)di2a1_B4y33PnARJqK1uYV%W+%>nXZ?H(x}k{GG@&{tpjpFER>)^2!j;#Y+3p%3fq;a?9MZ00~CV#VlKr)-lDMUY4VwM)lPyr8H)6c5Yss!Nsj|cYG~dK~NDY^h*MX^90i3t72eBDdAbk&ZfPm%3B)Ib`r(I79X{-64W)y`J&$-uHK6_sxIs=C-j&jn5PugFW?!6;S11m0!G61R@rZNMgU2Opa}7sd#KRJ5+#ihIXIZYlh-9I+jB0@;PhB_z!Rf*@(kk|-n?1zP~Rmlv{A?y$@Y3r0~76M(!;2#=HmR?+7f)wNV;$?_;yb>e5?T39a#VjJJbyA(zYYJfekBE1mGe2NlvVA*vlgf2}p|dX_m18J;9|4ZQ#$;YL<Br3W3A8C=NZJIMTR!>DzD*eqAE^jmHOj#QJViHSJAVd+tRHmq8GimrD1nO396flrM+2N=5<5z4l)eHLqa?o9njKK745f_7*b|ufRkKP$tilFe;i?r^POxi=(=(ih|Q`J>nHT{v4(!k-coK2_SxEKAzLYb@cBV7FTDj9KQQ_F8S#o5z89b-elIW*5oFA)t_@ah@NrA+#CzNBsob&H)6j<iAfW*NI7{pn3pvS4}ri#u6qM1y0~1?;{!!~aO7r-vdqFS=VwpWQn!T_B!Aau+?`@>OnF*+cyrhNU;A>6Ou!y~w><lzA)==&6fucCoUMx&p$?e0-Kh&Nl$-T@TMHLbK|D{68nSK=esYiFH|nFz%y2bd`!|=(6kx}02=jPPP)Ds69aO@)(rcyGzh{iwdZ1vdGz`>;Q5Bt2y?<Fm&Xo^Cwu1LVUb)ju6cl0O;Suo|(o1b{)J-$2wF^Vx_I@+r0^n_EcW3w#-GpEc`$`px*{`eHqSW}XWg6%lE?w54!p64t4qVn1&~AaL(fY(!R)VzQ*0q)*&%uuNuGNZ0^>&Mf;~_31qSWwf*2*uXj_N_r(Kni=g>AN#!9+0pm<k#T4yE{tGlwi#*-84LX>~v=shC_w!qLH03gQR5I?~?N`tT#00KUV1*I3|UuSw%e3vhw#GBG%C_tinWvO)cDoBU2tMrlNDe0s`Q61xzRdY=t@;9gXS#-@O6jk<Lfz%eR>sTw3(K|9&V;E%Xg-7<Ox8AJ$KlTWwo!ouWJb_=;!x8dg>q8wx+ou?CZIa@nA&3OuUT`8o1J;iy*K{fz(ybfE%ITlOnI&*vY)edIfA*%C?u1TwUY6UAT9E}DuYv+Hvw(+L{%8ZO5%ztu&d=b8YEg0xk1zVwiU;4CZ>wJPe96_K+DD%*Oj}v{leEJOlE9Z0#>YfTRLcF^IUnshXy~76>-!+U~c!of_2|c|SL4d@9B=eG>cX!_joevtSXMegL_8{UMg+~Kea|<f|{G`43;xK30)d8xZ7Lq>jWJl#rBsLEQ3fnc*&~roXAq&8R7;?g<tI(MS`6Wg2Q*ha!!H%%riMnU#uR8{LpeeL2omuKr^3VD!XdZU}@IRUq+$N(gd}>(z52>DVnfgnv5dNlD*ws_z9(cAY<LL``gxaae3c587JG4x*Eif<l@#r<!+RbGEVk}{S1gb%P<$PEmeTkTBT^a+Ej)59HrG-4@)Vo)v1{O%t&vCX$1j@&(TmN#BaIY|T4!{pVJ!Fk;Hh|M12p10x_aOt0{ia)|-<Pe%TsMW&)L7L)^dP2RG8x&q^QLX=Yh;5febWT3O8FrJ@J&;NkH<O2qJ|bNNsZr1G}|5X_^`)qtv<oXk-+^}5Tx7WhipJ-Hb|W!u^b3In9vbnAbglv;5Iz*lYy@wGf>Y51n>v=^2?-vD&&}q6}L&^GMBK;zw^nL{t9_<DKzFQ5BsSr04kRdXj0!f9(0-Y*vez!XtW-1r11GmKEHdISwfw4WDWGA8$vnTQUpAqv-$Gk+?3&uy1p9=bSZB^bS2Ey6~SR)fBXJ*<9*7rcecI^eGIV$iHDJAz<aUcPv|=(JsALPxF~>6OvJRd?ikRn-1nP4p}_L{jMr3@`>J&LVk5uf$_Wu8dFby{ge@Y5W9VSpF8V2;36wukA*kyo+$9qoMCVpF-xWx%m-H@mmaN+Nh!W}85XTA*jM-HCGPf)`ROY!Oqth?VR$}iEB#j__v(2F6{hKmUbU4qg2Amn{mKuN2N*l`{oA>EOF2zwqV3pz3v*}^(OP9QMx63BGvA@vnXm4*;#M$EZ5Dn8gN-buCm^J;&Dm!JL|5`7b&HS8%Wr&o7p0+Q_at?M*$d~%$@K7ttDn9CM@}?89kzRBRhZ^SMC|3}D;1%YN+=S5=>8}V7MpStqwf|FPjK@bw#y(0S-Xs1mfusgHV}&Aeax#2YG^DXzzf4EtH3Wg1uA-)qWW2C!HUEgk;2aj`1G3-+Z03i5$p!s5FbGh0-GP{)=fihO<5y2KUI&SI_z!-UPN*fG?Qmi0gOfG2gM6s0ak$W)l#^LiLHXuiIQeVC9DMoCt!AQ;jM*Tlo4B&HJYc^JV_^2l#@|@)od0;54PNBF_H@?%m(rjL=!xYDbbcVG;LCEmde$&dW5wb_ohuzQ-E|1U1=NQPF&NL|_eF;w02+;Spv8boJQsV_is*Lu{>K1}Rh<EB<Qxp~3zq_!sQlh3BZmt_Jz56ax%}pYfW)A)%x8Ul1Bhz*7U1ibzkr*`^q)3?er7>c5@zy+F|Gi5ef1WAV5N9(SK*@BV65#nP6*#|m259n)tJlA;sbX;ZT$cChRb?Tv*2i|NI&x!v7i*POy@=ucS$KqNsr;C<E1VRktTDcOD@e$kwWY$A*Y+0Wk4Hb7=47EC(_I3THC4qWsB(aLu6ZFNzS#@2R>@_^1N!BJMPnn)gI91!04vOl<U0u(P_}A^Xz0A&3TpfC`g?XkfmPNI{qNXiM}Uexf0*SHvMq;qc>$Vv}|RKgJuH*zFVGSJG#wF+L7gPvf-FzE;OFjsDRiTgyJS{y(@R^0KM0-dOC3lljZ4>jVT$(pUnghv^!G@AI*KGN!Z&+xJ{4fq>S%px|6rR$?~LqmA0TNZkUhNZk5rhMK&ri2~X>L66Ado5&%A41b>iNyA3rDxPg2WI?AmXJKq0(BDZn?5L`s`b2OH>;n=x4z&OaiDwQre%0U}A!KrV;#E;GUnWm0Jz*xam@+sRw9CiIEe8JPbr6M7BTdo^)ADu94#>Ot$0nIS!pOsezrsXT%AN|z3G~N|Di{4r+nx+SBBVdt+W<8oz%8;&jfm&TSy|#^UknJ)c>2ZQlm3#Ese*F9U-_9tHPGJF2<VbG(sSHttl9JTC?mMR=wA{)HIg|5%m35hK2ku5aB=1M&#J~{~03tywiN7k8_J)UC<i4lMy{~5jQ-w+p?oBvn7*M9%{ZMS(Ka)t({Z9=0WL!fSJ2i89a}+6a0iXqr{t(V^ojiKTSE{lUnlKn62Xj3Xy3f`3sjHBWE+i5c=(aK&Vh-d$9EN@)LMeiZRB?qiH5MqBBkPgzu1|i7*2Lon26qxWenth;6MeyccF8xfgFFOUJyqi%p^Yd~@`+@r?FQ2!^~IA=iH7H@|CzUinCbecr2q&Rtcf0UUliMWc)Q5pwE&!4IB-;H(U=PFb0lF&3SqAsH$kXI`b4JMFE|y+TFZU3EZhYJomnBpXdj&Dou$V#>H~-0I)JdQJT6Bw^noRi`SI^LAAA=KV2=`We}G~XiE@rdkYyool}Ac21X|KQ%sKnZ(7TSI%?O~@MJThifR6FX!rp3nSWtvR_`D7ReU2?!v))FM-1UsSh9usVy3S0qvumoABclXLhA8Q(lBaY9CD-Xs%oOobJsHzjp4BdgR_uTYwVgovUghJKWDEYG>7)j2OY}jX7wk=-40;)?{JsD%uLPVOoq%mF0cKM1^TDDUkr=uE5KXJxmY@^FBS7-KGR>`YBUuiYVHA?W(+*do_0ci(!gQGpHb>l&S?)#K24MEug!C;;&h~QR6lT~rOqI`I4aiC$P0d(~udP}vvE~574P<*pYUO6)O^wpPfn>wu8}2Ka;FlwIHIS5w%Z$E4TmrNV+i1f9V#<6?<iH33LEPdJjs?1qA1N=l3gnvDUaEjr*pAp1N50(Md%Hv!N=$KXlzFQh97|M1ZK*W%mH?zBa900$uUQ3U>py5hr_9nawzsRYd$VZ2y!Ke@_{#f7<}_Uu@M08k6hoz^gR0>DB$FYQDeKhkpCFQ9VW)Zwnsb7h<W%W4S;U4Bi70VO0fH4r(T{kRB4id$vb4|!+t<MN!d%?*S<vW@N`z!YD?=Gaza+XQpqe6_;Kc+7(IL}wR)UX2<-7%AwSDHqsDIuiEzT?DM!Nrv{4h<_2Z#pWnTjURc)po{*`L62wF#c!^&>|s$7<k<f~r(_5;f-WKHd5MvX5-@rYMbWZv8X~=el}9fjCJ3RUneCj2Dk1B=q0({H|~<Xs4Rt0q&#cIRIkw>|y#39I@CiBml230wX={jg0i4IOoNB*dCYr?x@hP8jrpBXZehf63?SDL(U&+?mMQ&Ld@z+GUXA6R0)s8{lC<p-D@N-h^cgSg6`5Y$kHXH(VLSb3U^lrknLzEVS1KxPQAcvYj^;1l06vAB@XJ7<j}*}!f*t6aMk~>5EPzKlBo}VC{Moz9w(NuAZc>n{%en~wEfI~7~i9+iUH86=++~Qa9D1ZfCx=2MKa@R22{rU{H}z#EYmu>EF%2qVi-UGT?G`F>x{yaJV#3iTTf@cj)=0J`OB_aDx6ZmexIS^?o|(yW6}-4)x?Y$m=DF=JP+%=Du&xgen)DE^{u+03Dly;c8{w>S??2nPFz5k0DKwZTxr{km-h7@Zv%z;;^Micz-Wk4fPQ#dq|?d3310v~Eu-DCO?Q00YrRW3k;KfUGf)<I`8$pgymOXGI4z$408wKHlXmC)p^01w1ZY($F)1lREzoZoMhQztR|-i_wUA01fXMV-z3*<m#y0TL19<g|XCP9kR$~@1Yt_#_L_5w=R-pwp-h#auh<F4#L;d#Hhmq?xh+&G8qfdj1K;kjl;*!MlI81+puyiM-Ae@bSd4KRR>1(r`&8>*L4u@`Hs}JDE5}x;19=Y^@(2X}KXZ1&rsD(4L5(ER4iJE9+gnH1XvXOa11xNchrp+6gaj9`FCKdYUz-kz|H;wcA6jF69jOkb(W=aja$<p9EJxcA!mSmZ+_ebhvSL%g7Xbd1WjtEQ3ilf};KBr4%Hhp@h?3gC}=LtiVai+?bJIrjr<ztBJiA2?0v`jc~D@-;cSmhy?f!}mVNYf%Ca3}Obo+}iBLIP71xUEhIZLs%io5V*Q5L?^M7eQ0UHlS}?;pcOqMpwWa1j5{Gqu2qA_9UE)X0L+r!8xM$3^1mw1Ytsw+z!ZLH0D7hT(OPs(!Uv~5iXn|4woA_EYF*ITvl#jaYgvqHx(CouH{0FPu1$M=>)8V?ga9y)ze4hwiKkt0S$$?UZA8Zp?Q)7<aNYYG4X%eHp;wGV|$`F882E8fE81`SY*BBBk7d1RhCYz4!#0Y(e140LqAY8K|!9j3cSC;WOV6N4`%-o3A;tt1r;Kn%CGJfB0f&O>K>((1lthY!hh<Ku#}JO)HH#NfMH2QNWFqpbT3J6@_PoJ!{3ZyZ<}iG5%WhCqf5RZ@AgKSK?X*kp0|TFZ6Qg3$j1HEGlxPv5Wuiy9(X%*q6&J{$0VT3gRr+eNG9IN=LS?ju=}XnK`x)6_n1^~YmKKV)`3U<GzDR2&jaf(d+NevQ!{uj+f4@}XI=+mrYFSaK%g}GPOyPd2Cm*vjSf1b(Nq4lde`*J9AquvG)OZIw~usHm@``7RY&2QJ-Ugm5Y{z03Q^0~3S>P{PweXw40X6H$chi9iG~fJot@xXOzp6J{#k2e2OXJ!CAdc432oRzmUiW?%#E2iaSM!q84rJf;tBt_lL&#M=n*H8(*-LK0=;?PlE#M@F}%JL9wlrpJkaLl#VWm)6fb4Y;I5=dY3(a&B6M$5k!_=&uKE;jjSdn{AVhUEUc!BHUJCGDqC9{W0Oa)><Z>_heVd1ABRw7r0GzS<{m$Sgo@ch~n;88f+Yk4O0gW9sLrY&p-6-X1%Yfi3e4Q2>OspaWV^*V_{Mx-1lGYkpHVf|_!4{DU1Z`yW2W$OK|1r|DfjvxdJ!}q2F{{Ha4Lt?B;g#xP8dG}tp^0qXGACWks_S4BH50*qQMxpKR$wsEq!osoE7fl^1lynPR?G_08&X02i4`9O6zdHX&qGHTMzGw-Q%cnxc-3wT#gQWZt4O8zhKR#(X<|)`Zp+0V{a<pZIyHBf$RKqJ=g7tR?M%xxH{#Qi)vwlny)D#_;uAh;pR1)P#gIRP+_$S?5ic`pL|khb+ea=7HZuvkSgP@(d_H=9L!9z(n0yVYc@@g{i_aO^lse-Xb&MoOCe+hxH{wVwrOX`8<R}<%N{c;?Q8eg4>3^1#PM{($9Wz^NMClP^iYy3=+P}n*>)b!Faj+km-KVMi&jfjDv{$5^4U+Q=>O1AjvlJ>JHA4=b#5kaO7@UxLi}oQUm_r9>FnnN$Mu~ueb_CU(Jq6I>Zqv!8*dRh3kcfWF=^H%_)m!gFXVDCzae)NC<?uHm3EZ);KqMF|uI}y~<N3R0_TQhROZsic+j=7%>K;$D2fO5@AnCG_QVAW9r9#;XH_57na)EbLmOvJas-7})^K^~Q&?Iv-I5F9n5XK;c)7JHWS9Pco!`y+!c<unoNJ1$H!hGEbvA?xQS#sj!TGR}O8nt}US<QERCrZ(#Q=DXu*OZITNy6*&Xwf@48ku!P7y&{#z8};=$9pxWxZ6SErh_>m6)&n(ElNeqZFm@c$W(y|J<m{;Kx$MTs|q~8ahAEacO;V#dLs-P5C_=NW9J;|dra@flY^iCGj{G4K(ZY$dcv;jA_nNLritpH&d7zyb`z#G(Mh;*=7`H`8seo08jdmY0<DBRh)IE$L|3L`aATm#wDKL57Jn{BiiYsSh0kJi@nZTotad!<burko^@ztoJ6c~bXJFE6xLO6N=UFv=7w{Pr;LO4z0<onm-g%XWGu@0Z1ep>A=(pTmMd>%3mh|Qn)gctLZwj7|X01bXk`}zH%C2ip%3z>OVH`X5EE|I`3+h3M8#c&;tk)s5N(yO1URzzJf$eq&1Omfvx_aEKoC3f#aw2Z}*z74jfmrQxT>W$ApBsnbxgTl@<bw84kK)3RpMg^e&+5KwQc|Nhkvz|MP2rS<cbSy1{h1al1tcso&a<0c5@KdCyHFL)up2B1rnC-Cr1W)^ZgMDVQ)rJCP<7Wr)Jq1Ozid!pJA|R-Fkydpl52qT%7KhCF$=qbmdAH_N@#A5@kU*z7uTs>zdlTn$Nt8*BWWlbn{dj6WyA?+K{^x>uWEGVXa2w3fS0ASN`6P4K$aTxXHrb08lE1``6OEX`FEVw#oMOp$wD)_RCfxlp6|OaGf%-9^34MYJ>N-Bt6J&nTHl;JBZSsLCS^bqSv(AwWNl@5oTd$nyVM7Mc3dp*+l0O9uh&;pnPUxj_k?6{jI!%O#+x-u*uCOSQdzt18x_v50Wm86uchUGT3Pzk@S)E>7`4OT82aTYKLj3Aq(lN)RVw<=OEw99{{r(uUjYI&V>6eqldqtK7MkB6)hJAkfmH|k3BydAUG}}<I_P|~Rhr&N(Q74@lR5`n_z#kaDi1J=^7<y53mNoMP>p4p#{R86Id&|&{xA}art;WfKzV=dB;k?t*_B<XDk62msi(urEs(P<dio5toDDO?{s{=Sr<)<-ZHdoDcJi3pEp<-(aC0F%fvkktcIwWad=(Vf4f~HT0Qb7XSkV#7QD`BgIcoKQd-=RmkGH>!c>yDTO%xVG><6uKU(aA!KiK4mb`H{~ezTQF>&tvK$hK2?M!=q=p&0{JOGtD1+TN-_FJWp9&WzQ3Xp(34Bx&dDyyFJr?2JqfmJTV;0xY$yanVn44Wj@jlATORiatfLjLhKt8EdRmDG0pHT*3ErGuc9@AfrHBtpQrAhM>4sHla&TFs>i}Z9+wW)xv7I<PYs$^oQDVY-u}i(fbfZDdO@_$dnVgo)ZPd`3!{0c~tFw<|Ahc44R0HW%dgudcyg#V1uWmV~x{w61tvqxIq&gW<!8nh>tow8@f;|eVSi{r0jTsKXE$>>V^m3W^dqF!MyMub3r(g<PX1KDGh3<>tkgWt4tENe^qqNL^)^r0c_Tk2^KFf78?aUPj)K-MxpSp1wMHR7;lKO1xs^0Q^}#q4aENn#)&Ix(+rf#D!7FY8e-WtjaC6+izXkq>SlT0ml@Df+L->4F00;bzs54JQ(%rA2+y<@Mo+CoBm3AxeH+1)puApxa6-LEYQ}{CORIWYlTO$g;{keOXiUcMn?*#_bB*PWxPZOBU;DHejpS*G;x9pj{?^hY{11*)a9upYEObNs@{nab_L0(Q{Cm##Sm4oxrdf$22lUP7^-4beNP}@aK5Au-Z9vt5F|SwC_64h=z@-M-<$-j#wF?Gyq6s^*Bw&|Xv0Y8?gbrkPOOL0yiX=?075I}a0AqPlVxZ=BRB4GK$Huz)MP;lDmeT@RDeEQX4)NS`weLRy4ghOBbsl!$B4^%Ie>ROPjDQ&yFMf=~ZP4pfsuWefIE^d=15=SHaaSz(5iBDtJo5-UMXD>v{hrk-Pv0}qf}>7ROxcvjJ3F8DYh74}ngQ);7;B32$7qJjy58rHi!P!Xf6_Q~OJy%}@5EdVBipc(JC{Fer0aP9riWCWDVJv5z9AM$5G3lv$WZwxQevae6P4@269D;K5>RtFz6TTRJ@Q}V*V~7q?N_c1*gX-V3xW}j3E~u^tLTDRMdz1Kk7JtTpD%z>5qi4W7s<9*8vyC2j`Wrs=8%mTMY4o7$GIj5f4dc>;mt{}Tw;#-DhCRRFszFn{{!P&h=hY%bSXQI*xas2Av{GB8GP4|YzQ9jk!448=TLZ&#zfKkKQ8<s7yd9UVG<u=H=sRcxr$abx^9b&T9{h_O172ppH}?!K~cvGQ4MVh%Cm{T06oPQ@_$>03b{B)saso><i@%m@P$CLqPhG(|F;Y^%B-FO{T||bbw^pSN)Y<4rIOJtp!(<nE~@~^5fkDBvEU|C!Ep{{S48j*k*+Ij+mC5xIxBbxXz6u;HD-{HSA=B)jT&RNnJJ*M^Sy3%z15}vWNmVtBeiOVQ<1V@9h8ns4zi=3+$svJesD(ac_wyZR_!oTwrrk`*6VUjt0U41h3Tt<)M%DI9hfw;-sbUG=wW%D)pb5S>YcdN$|=6LU239QgLyi;6MR4&RWOn%OX6*i4ZDS_;Gd`2=&l7|9-|s%6Q#2sKofqk$KV_HpKxMAs7r`y45gD(Mw$Lg-*;;#So^3opBF7|UpBm`X#trJt}axcDH&mxVIKm|UbZq4rcb)_2uFnq>-NY9%ngzUE0%JOv9$~f$Pg2+W5fvtW+-Le{@R*2wu00!UxRD*wgv{5y)805%6-`FOzzKBiBHdu-dxA5YQHdm=WO{*z;Hn@xq=fdeU(}^2`&760*-`>GMj3Qod1ZLJzO+nXzlO;NFETN$nc`{TPC6hkItP*TzT7xW)jP<&C8dimhmkVn)(IDrQq&C)1Z^M?@!gtZ?A+SUOASt{b7=4`xSSgsv=y~At+31V-hMvTkS~a6#Tar(1r@ERHSOCF~Oc`6uDqbkhR_^qD6JF$P~iQf>>t5+~06k-ur?Fa~}w=I24Lqx5gnQ3Z%$nfaeTanrN+3A@3=K9i6mdBjL^SFdtYx(Lx(_9(1BUC4$i*=WFGc&(%T!ok?y_5p7{~bHz`ab}s1VRiKf~L;>eJ(dVys*hNyZ^L$GmXvD*nwJaYQ+69uLr*vZ{61Uf7m0I>h?b*_vzoE_{8@|-T%dQ((Fg>Z6ADr<20)VR~50BiW9<;EC=!EJ&WZ1x;Eiu|c+&2lt0eV;-fl-ZStD75_3nsNa)xmK^4*mM$b<tFQf2QX(Bhj92B#FZ`pVN_R`Zo(LdY<zF%%OF=1;k<7hyz>*T%<*)o!6X)o<5PlYS=RpwymW2XXujkcd5f%=vZMLM6<;IBdBp;utO5-_A{JB6!L9AU)-c1W_i21sg&OJoow)jg^>yf9g-<bPqgQwPnRm`aA-!YcJxvaibrry#XOHOMmXTq_q;KF9<oJ(;0E*aM{<j%6O0^bBj4*Nwe}AF6M1=`EK6GA=-Ix|n<;nv;GJwmVyk5b+YJpSrUP`CrW!FF=ivRXy0yiYs>;ic4kJf8<b(@Qd#^eC+w=dZf-^K}Y6YRkQp{NAbsUKnXyE;e<#;mLNf^`zv*tlByH(*H7z&_a1cL*2R5nxb-zOj#+7MW1hxVDy$N8_c<mMR%5tb{f5?$6zT$gZ)bB|^4?$-%ZFG*fFxz0d)ec>!cui=(-r7x{|D-h-1F(ieFCgoqM=v%Vpfn+B^3>78rsU;vI5NMJelu1FnZx}ON5H3ZeXsDK_NO#g*c~X)1D-ZOffw^t12Pl#ykn(G2Y&@ka)cJ8Kn}UTVPRpI<)8h5d#v{Qsat%Bo;%F+^=`3Ai4*vWsm00SY9tS2I0R%kCH1f$32XURC_TrDVr4-yqYbS*L^Bum3sIG=OD)OJBIX=)xM!~_G80<u4WGju9SWMGi2O+)W4b!Ie0GP@+(qC?P)uN9-A_OyW9@L4!fw;M=ld#&CT#Up^eY;8h%Lyf?25C{n3bVxC-RS;fd2CRQjaW6KRBRFEaNtf0<yl(^6AJ)rHQMkhrJkiVx(yIn)!M7DKsA?>dL*$G4X}?&wl&Mav?TbD*%js#2T`A4Y(xYeqIq}r#PYiic%3Icwq0NnZZWuRawTTLrdE9h9Y;3-&qyrn7u=O(w|-2>z6p)jn1Ws$EnsEVMLl&CB{`1i=3pnMJVxGwc~(T8ElL$ZmfC4R--{cQk0#RT?Kmi4dvY)F8bIb#d4q!D6bh*2KNktW$(5ucQ$80?SOh$aYQO@xW$yD^*FA@oP2R(F9_{j~zaHEEhB*an<bM4{;>7C5a=ynvmjN2;iM}5>d;5;7HwKaSuv$91m#=92DAROhkSI9b;<^2sQ1**x%bRV|B58UstwM6l0`nM?MYS}A&7L3ysjoriF=T%-Lh$w+;qfg~00AJFuM!{oJ{F7qtr>0?0g${WJ=|=puBL+R?k#B=iBNG4=Xc1f@<7|(0(&Uu_8#6FeJ$weI(1`1@a$)@$du8<@mNA$gBafdpN-Ji0mDCo=ezy0fIos9Y<Q&RnbSY4ifEUopBoLc48dO@2-60D%s7(ZnC$L3!1sdkTe+w-=&?&VrVa!HJwnP_NGb3BNUFg#Ws_CO4hO#m75N|hJ?_!nqQU#IwEW0YP|#ZTP)|rREt5^?xZi`#Q{>(QQ<#F4)_a&_VJ9rhnEcD09vDOb)6T34me+-gqqDWM?a`;xX(FWrm7#xfCqbuN98P4I@SqJdP)}V52nM_yoS`KRb=oaK;pRRrnP%oan&S{MPhCvO3-*R5RTKiU^mIJRA^4#y(6)TWkQW<bCCJ+(E4h@aGhw~a#lTmFExu6_I|`K>RPg#s0Z3-cX-q4CswK(>v}StF`;)b*u`TCAt-{-Xc0C-xI^3>pG=1JGcxh0?Zw4q6z~vSAi!Ne^EU1Bkj+fdi+@kz}s6+$3hE&vUBSA2#fj^8_;D3UDT)7sK$LN47(HaP1&tVrPgacoxvT>_h4Il@1)E-rLv3$+yty1lyL^(0YL*3gXe5sI~TC`qFv5*DEgVp7&glBV3{j0(pEvS~r!R0tDgcjjeN<2Gnw-U`t3B~y%@TRSJWrvE?foaHz@f{dQ!tAg8{h8?0Bnowk>ywl$3J+E#r3Hz?I^glNW#)Q3NHuM3|7UUB_)%Q^88M}zA44yK8ZTsehPDc`^eZe|{O%JozR0{X|7HgQixeu~I?#e_yVZ44cg)=&(7lV~j9Li5xA5JwXM&&~17Cx5GWNV~X#t_?ImG;E<=^WbymT=bL-|ny|8XD1i@_jAjb;sD=AI;iJ-WWKiof#xB_ZTN^nTGBfPp`ELF*2rj5~tdWWK>-rT>E|6+#O_>f)TED76HbfOJcLGpzVuJoUFEeH40=fKkJ(!5#{{5z>PNceBew*)9|`<>(~G+%TAXNEy+IkD<vTu3bZ&7Z|aJ%jwdvy+PI2YXb_Dg%`*JfI8*XboFQ335oo~U0KW_cC7v}J&Cyn#gKG!%BAv-+W!s+`Kis^U+@?Rm_HtXhn7vjq{CWR31+8cDIOVS1r=}JFkT&>u|a&951zm9C4PV!+C?6OW%s~7Y%#A3c(Jn=UI0JOu__3qThQv(x}fe?V&ofzj5Dc5nfAb;7VA2~rm!DkjO=+3y#Sw`4Brk#z-O^itej6@fw`_cG_??*p3FPX4Kr1}uz``*G1K5mmb3%Q6uIORw1i46x|$Nee&rSAVbU;>&p1b(EnKBKdWsLko6X)2ExJRzRL6>aaeu5e$>{znKyn6yz{M>?4c&8SD1@j@N?ddjHu?yHK+x^jXI>{BL|Id?{@r+je<;O3BMB%cQmNnJ7sN->6a+I;6AyiP;|L<JGrr=WGp+tP8A?tSJ~EHuztrLrBWpAm8z^~S@96a4$wBv8#+#4%ct2XC9xyR?Hk?6(IU$2Q&6&2`I|gmpbL?5HRQF>CL9@hqLJFx+19Ma0<0aNe!G{eS`5F=mvh+Wbty!|tnqW|=wp?Q17y8H!A2HSenGDuW=)0P$9H6-?pCAJSZKM!@ABz2c6Hx!BzR79aY7>7E<TCeSuSFRI2#Bku;xu#&6aolqfMgQZ4=$LT_b0JQM(Z)~RJT-jw^)*}m6H33*0YF*(O^poU4Se}v{0L4=pNx|T>-ENi5O8kLZ|9H+zXw&!Gvo{1ZNt$f!@s3E#fesbjdbzU*VUjL?AwD$XE)fyq6-MmzWPd?#yG^451promskrtTk>QrHLRt1%%rlIXO?bG6SVm&OLKjnlsD|P`e8-<F`M9Wm{_wh1xjAe$*F7T1+vrCPJbE1k)9o`?UYt$_}Ie#1LCZbrH5PhH(Y3uE(GD5cjepRNTzx8SGX&(xiz`jD=cqGLIpyM(-TkvvY3=D=hfIee?pD{8!gYJs>+sCU~u=bIs6^^yEmNdy48Xv?Z{{HUywyv>WqG5WpAdIL4_8)L!5o1YH<ljC+2#IN<6BfRrGZd*EUWFbo3{Fkn07!^qMebKv=xfz_}Le@+1w^=E62@)SQ6qqDS!pyKK|_JPM&iTw7>ph<`CeU%{=*$aa(<XDe*pg%`tKh<ua&7anaI#J6KEeyH8JP_0U>FN|sAQb|;@3+7&XM9ep%tI8%Llbr_hk6ep`!f|r#%*-WPluW=8Btp9f}@g=MMN|%oJO#sKBQS(hLk~GxariW*0X3II}Nj(zM|YvcB~en%>?{O7n^^RNwjm9e~|mzuV;5RH~_|Oj;yFYt7LFpl8i!g0D>^_4eAlCxl>&CM`NKBr(_}n#^4w`qY$^z;yaW@WSKr;VfTz!hxEoqAMz0xPgiVe<9gxV16hUm5+1-%D}?$nNUIvt5$J&zj*|!WY~;K>C^oWqLcfiiqX9HX0uD5<_S})x#Au&MX~$tTB*<`w%<!Ced&i#7Ccj_%(I28_R5q5U>wK=l4ljhN0Z3iY=+4|q5<deFemP#kp8}pl*D5e}j>qlCdAXX9{wMAD*v**Eg<$sR{LrF|wxGQQq?wakYu>w|4@Ki6Q?3{J{NvzwD#8SCubdP?yXSEB>6o<1{D*{w4686+F?%o#P<DD9C#Dlnc60@`0@9cxR4U1b7iR%66)<IerT-w{K6Gz_cQrI*XzDGi-SFY$J<6$1Ugz`&$CG=eppPf<HZ1PGT-}Uqcj)gpyHES;|Mv?yWL_9ObDVWg7Qf^#5ZGSEkc0TZAH~Kj<2hYhI!^}n2RIQ9FfBJ|j0wV>kCs=hd!|j)HvaEKeTtLt%SpiYmZ>IB2-fM$wXAGQb3wGkQeJFCiI8`g_r)ZTDdEw~u@a|bjad9;?T=ogcK*%OgKwX<Q8EA^0OjzJmPX}q_XpzzR{V@6wj{?IrfMp--@|hva>~~DOOPb(Xf``fJu2RS6N>SHDR4fS&y%}YNUa}JrGxtG@BHu#`-3f;8E5a5XMn@S9DgKi-`_$Xdqot4B&Di-OUNMdP_TY5WMWE2F64oxchk+N0sg<hEK85@!Dl~?6aSEvzNhe~?6cPh8Lyo+RwqToYVCr2c)CWFVbsbic`qvrO@}j6i%b>wD5x<p*kmDKF)|U$09fSV10Vid^>sY_2*%KX8>0urZP3uDY+`uRTIk}qodKZs;v}vySB8I&k9odo)ZZNu*21;RvOO<LRg!0C<zVTl<!c=4W!df+IhF#TVQm|2qloVa^L<9bcb*}K$5aTlhHYI5v2Gao@HH38KD=l?gmt^=9n}!d63Fv)klTLE50^^|BKXQ#q8{V9!8rWa@8MD0Io>7Yqzz#_#<tT(b)^7z4zak?;QpI>Z>RG^+^LFp&dUzoHb)tH*u6h$q7HMMENaNLdOraKAM=P;;!zaJDXmaA)}F@t(=>sklx)f$cu_J;PvLXN*C#3od`8yrQnDW@r5I#f4<lP1Z0tE{^g6!`@zt-!rhWrxV}xN%){sG)Tz{}7HFdK!7%XE4Ha{Xp8u?C;?(%DVz!}wHV@>7dpNH%)w-X?BY8zN=r*=k3m!b~wvTDlGGv11oyxhs)W4U)Y)`2=j^&q;FS}r*IwAOBVOW-!eR$`DG4<$aX$-*p|`L^{?Dln$DFSIIC&}=z(6&Mn;j4l<q7CU<oI)OpR9$08YQ;xGD+qq@4o*a$Ac#E-1n(Vo30kQ_;<n$dB&&Hg<7#K8e>7^37$^25{pfT188W|`d76K)?A_f@k52{WQk~0coYOYi22b>R)9>#qIQ@h>P1Pg#ZgqA5(=G>!}U;|V*X_Otha+=?iLhLShe2=mAg$~O6vP?1(!vuZ-QYmEk81Skx>x-0Fui2=!46q39=i*>epP1>qYN<<p{R>_45FCV``c>ts&*C)0eaXd<;)7_&)4yd%$k6VC=L>IR0n0~P*Q3J;2$QMM4mO7)DeTq=HiW<k;{8Gv%l7`xDF!GkUx|Xf7ZH2QnnopQk_Ip9fpwaduqLE2TqER?R!d2N!Kp|i26W(np02aYY*v}8g-lU~Z{*dM>Je#$;-4C^o73lZ-~@uZ$wPI4!Zp(7R>XRm?}LHx<csa~%Dk#N52VHGdL(~@b@un`X)&pTJf<*rA0DzG>^$fNpMGF$iv%FB=l`-@IuMg485M*JL^J_F%0Wuqesovefzc1poxguNV0nX4n}D$D=PdmJRrLbCWhe3_OeC`#5TZ8aCCF=kQEaG%>+a6Pn<xpjdKmd;RJ)jb6W`GZPWz-xvJ%XBJk`=6g_gwM$`DBeAh{k9%5s^G<Tnzdhq0R#_9>a-;H++`uMm~jUYeyPGzSyg=|8qqsyde_j2i&dBCKfw`Va@|BAT@zmfve|Y2T!JUkP;&3Lv^DNnqAJ7Sg~GV*l&=orsTJJUJObERlp&bO0=?+WR2Cx;uBvE<64bS2K8!mP;~eG7WNg!bSP@pF6~l!e^tj!!*WyP7$2(^I?P2kY-U?!Az+)TnG?*)!L|6$e5sjsKb%z+&IDhI|H=i-?@eaKF}rOWE_63yjYj0ZU-WYwa&T`>fGow5;w3((;?ZlJ>PX8s*d{VU~Xhy`FnPp*{oBre~`4&I7tuS9hL%aNh!M0982=RvUO@fU`JvN-uM_fkOtB-lE|SBt8XrW84Rc1X5OmuV!c?n$59TmmPAGtf+&lB2nX&*0yd-wi3FyHd87GLb;N%bd})M{0JKTS{{X^=aqBo<8(l1}Rdx=?9NYcUjcn(49TaROfTUeVkAago_T6+&2jc&p<z<Y!Qogv^_BIJXY{C0FNmWRC$mlw1<j6~|P^12B-un;kLMD`GT=ms5l7COO1T8?zrJwdk*skQ#M&-_vM;2o5Jg%dPLRUSJw%03CSAoVlIgv|s0HUd+1JC!6-ZKO2WREHJ6sMUfp~Iiz!I+LlB*KP9IgHe|#as~n6mBl&#H?IcOs%uVmQg|Ds*Eel_bsvJj|7P*9a$yI>UZ-&){OZ0?GxQ^tHIUD#sEY;u&=bLT^=CCBO!?syK`GWK*@2Ju4o*@f5Ha_8qdDaJd$QqR)7()L861wc2vS$2=h=%rJq*tR>W-uu`&=qh#s$uDN{Ph$aXc-LK+VH+G!Tz^89Y?=*-K>&+?qIj<R%Oxe?$3>IuEp!sKW1%3pUlvqZ7e*jV;YLWjsmgjem!K=!Uadl-B25-uNC4)n#yTQ?>d_!ZTPniiViMPxdQ(%=SRFy5+_MDVJd9A>pt468$%%qtN}U!d{kqwDD2O+7ns`xSAx;pmHoGLIf_%4&Km_`|6r=)Z5@dZX%+!HI1_t9l^zy}pF*zCu3-0U^oSlj+E7D^<OI65&<YYEHiXkp4W5?aNPKEw<XiI0lrc#mF+XOY!W~M^>Vq=7O``aWAp<u($XP!(p`8ponrAB&`>SxpC-^t<Xn?M#jTHbsnrhinIs^@19viLBgd?GVvcmT>jqBCbod>ZqXM+RM;XJX_uh&5Et^Dy8?xQS&RFbDj<JMG-$MgG2o+G{wnA^aj#|G>&&HJC#}$DqNdfO7i6X9e(5{X<{Uo@;2>BQnf~s=)dzlAfO~o6oU@jSexat)2L+2Qt$zGc5yrvzM;aXI?`2kYb>XXZ?Ha9REKUTE(_n~~6wi^h@5a51Sn$Z${1W8F<sC4zjKL#s@ps2y8-MCJLet*(odM2hql6gV6(x0;Bmdl&ww3=@jo5)0BqPegFA>n#$Nd8ByrLb%R2I>nnk!kz^`AC|Hc0$>v(t<D@mFt5J@sZ6EuDneWT@<9cJO#92t%%Pg2nu&u7l6AFm-e&<6s9BY_3&wvNMdmz9U&F_z(W=%q$o{86L<yhMD&~hielJkXqR*8W9s#_9{Qmz!ix65BYphzFS|Fq_$hh*(^lu1Snp>Wq3^Gl$*J$5?@)4b_tKF)@8R(yP=l3Jo0BH)6nx+^vU55A~}^FLBDNwkEOGmB$NoLgBd@J$SzJQzl4z-15&@0v5>JAAA~U<G%cn;!>>ph;t6SH4m3(bBDy6@pW%W>2BAgtcqk9F5L4ZgVq5e|UL}`|oe4_Z`>Il!pv3h4`-g%3U#3qutB)~LGdTZY^q1K73XDV-#VlGP8D$|UR!9g+!LCR{bSCgqFPvxsbNpE-PyNUy=ycv~r#Avz?)~^aYN(suZM2OHdyVjm2)@RSgODF0z-yNW3)t$@E!}a2JKv{c-8HoFeqW!r;l(V2?G^?Avic3|dl>*Y+lZp1?!u?UKir0?PzNZ~H4%#yP}LcUVi8;sBk(t8ISH4UO<V6?YEe2U_1x@K)k-@WJ}R>iVG}zHCk2Z=>9Sy2R_Q5tfN-$1k9@@FHKP5A?{^VGe(HWf5457zzi;D`Hz4C_-F{3hDpfb+Wgxbz0>G<tTS7H6BjK;VwEkv;91B|-X+4K^BL(ix6y&iKJJT*=+cX7|5+4(Sb>S%5tlX|h{S(}SWQOS37mmD8*kB{g!*L<$|1LNbFU@5b`@Y{qGB~G@1^iX<_~Bks8F0d@mVkZY-N1IEVa9`9fuF}qS`b6^u<mue;dWGifX~)I(e&H1{R-Ktaun)zC)`R?byr+PC&e<~8X_HmKLWvBVW3Xxaozn-vycC_$B1;jb!UP(#fwDOpVL4t2RsvPY?ARTm{YbF)Kqy2m%kJ_5w!<Q)w#AUB%A|`rnK6UqO+!+B=VrV&jv=iPq~WYOY|}B)j@k7`WsIuRLnbSmX1d3-engD0hGjbU_NEr@PfCTib!BIZncs=OfNund~DJGt8~zGoY@pfr=_RknQMK&7iaG+e;K@K6B)VAoqC0@=Xe>OG%^#tgFf%HzBxF68~TB2aV?wOV2F_#-8&H&Z+KQy45i&7TazqmwdK^Z0ROGw{4I7IXSXvfHu(z-V{mnoha9cZeF%`E&Jqq1lz>ex%yN%C;e3R8tc*Gqko=I~CTi0>0fM=0b)2YE`pa5b&UPTsg9u}SengvqPImds&Nonr_~9_n(9ABn{DS`J0gdAovM>AyxU9B&nI{!@qiams0YOKlz1aSyPD=hXRvfqu_f|$9u`P-1fK5I%W{zFv?^ovz?Eb$JKp;r?NTEvB0;TD(Ul)O69$hRZ!PN0q-;@z}-)CILNo)&;FLD11%gz3g#h{`eO>Ag;V4r%m&T&M?WGdX>eY#b`{eFk5=z(3IgYnUc&AC6?q7D^1B6ZeV1E_-uz%n$xfJy_E!;LfFnwb)ah6_HxQN)Q36;D97=^W!geaJfkvvqU$c){|!a1)k-U{ARg3XvSWo{WCMn83w^Ir)Bs?OyN=NGPhv8~D7y?(v8FO?W{i0O_cx41`fVWgz`eWgvl;TojCSa93O+bl`wROgFU$G9`LnC~S`I{XAqeRD?5Gnna<RK-p&ry;?Y7ke`{Z`V{clUp0b8q8B6hL=~RcUdOq;Dd6JGrwOwY>H-$7O!}KxRu1N09!&~F_XjGDj;!b=|6dkN<+9uOZvNDA)FSEbmws#nS|)*-lz>e01G)be)Za@7)HjlP8fFO6<!nYYnQt;4F;XDqR)5(y0|V76CDOHJV3SG0u2=`p;j*t+U#BSTl)NMxb_TPIMf&Ml!!B%!S96EsI&(q4LcXR7Fm4l$B3XXN5p$AU&Zw?6Z0D<WCowoeIW!G8_T!N0g>{z$oe-^Lc2yrJV$zTXp8n_-w34G>yd=c*vM-nhak|ttd7K}XIMXJ8OyH4Zp5diWKH3>CkDn|xxNYjZz{fY!+H4AwTHdw`e2#Bf%k~p9vzbLe_0T|Xm-IIspf$$9Uc)?b<4vHsO`6HxrC}v+4xT8H+Wc$2uUcGxaEf5Y#oW@Q^#^Rqs%tCLvJjt!AdWY3BzR{uLT;q`8w=t%g;%TwBf-Z6A0LjX+N(%h{Ay%any?J4nBGV?vq3Ogn?(hR(nX!C2-}bDB-2&BzlGe-BPumvZ9}fL#BO1mqVfeP97b|PUjAb>8lC`ngnBzB1%fOrF*I%6(=pD@X8lO5rtMUU)zJ0_<}h}xoDCgsnU)K3Hb`F~=58mU8`58lp8<5moh&&y8iP)JHQOEXaEd9t0L%UhP!{aR8NPuO-o*$&RSb1YGtd;7pGaZ)M54I-V)iB#34y$p-;3-|gb_GL#uC0k&ON5rtJ57a@DAp@xF>KS%meuXt<{u7vVDe=yIj%H!VWz|e~69s#TgG93Sg<~EGfdYKaLAcFuBjzONzFGz~om1v*fs(5OfT2Z}Q!SL~Q5ro}7?O?~1I*5aF`=z!%G;?Mj`vwQF(1nUwhCsU#T~3wgw=hv&}2uyFLOv-g=e>dVv^WPAMRn9EaiK)oRYSY4KH1pp4XPBtE~e^>grf4GAh1AExHR`ue)2{5*jud6apGfsqcaKuyBw%M)>F*tAt!609HkAsGCD|1RP(-(};FsIAYu!YX_*q0Os+a0AS91A26PUZ|~FevI=ALNhv>WXn??|+^@_*20)B+C<Diu427R1y9@b2^i%4@Ed{Y$)R*H;xEJXn_=Yk+b8K#$;fSCtf7;0AKU@A(c(<!sHOWOAeU>Me)o}J0$|^FtKkYb)w{R?NYxVze{=_OK2^-d@m<n12<duc|h_?hKP<n0rpu`o)K_@VhA@6>AXg?n)Y{Wut8or5X?HSMn8-p%05XM>b|)2k_aa#v~b8l&dnU-uye9FjPVIZ9i-AffUOjp+!LM)U^)W4Fx0^uu37YMoZ&7w;y-BgC)IJ8!pS^D4OAp0?Ij$f#~h-KFA2aBin|_hnH?Mm1)~i^4}>~N?Aj^`>vWRT8zyf}N`j(@Kklqvfrx*+eRY8({sj(|p;DWhSKSjM{%w(pd29~}e}nDf(VInmRoWAK?rvI(YLg;e0p4_hxuw@Qd1WEeyHDVNY)zON?~76#&9rqhazdBcpSxpMrVB3TN$QJv{{?7;lqcZW#g+P<s}AFNqC|`ymTZ<4cKm(q!8kxG+NNHo$TGnzwul6vKVUDjkT{GTo)d8MyT^2<F}9+|v9R(?ijAJh^vg#?DFh@PynRR_+Lij^<l?sXJ7{Gu?hi~d&3zK`en6Y>4$QU2GRR=(Xn~dmi&o(UY0|Dc^Y1(1To~9vC|&S{{qtK8K$k7hI0WB$b8gpH`*FIzy@^aZ<dA}B46rzxKtL?4FayvG8$cqj9q22&QVY2|=TqXM;hioW9bcsc1oz|_72l$pc-P=r!Rp*X=(K~nQk@lR*hYyEX#r?FW#8w;h&0gn)?^{$C`c16Y9m8Ni7QK1e$Am7b0kGlAaSeelmfBmTr3)jgaN?7C6J$oB_wTn_WWIz8qW|1(}MJ0nw9kP<lRN6CqKWy*U=QRPVe1FVl0rgwucNsC>F?vNy%&3D8fgqWvBmwItFN7@3M|Y9_x`$g{Iuxj0bOqoV-^$U66)Rppvn(A5B(6rqSds_f<~0l2SL|!L+h<XOq&chdaK+mzla^PCE{`n(NNDt+?pLa-_G3Ak`lY<5;f!QXt(}iG@{7M`IDi##kzeIT{IhAVa+;72-x<zFy4X<0Vp@?0p#>NE5~N%NO@-Upr6F-8wcxKP!|eQ7Fszdj6VCkQ?%h-V<g-!3s;D8VU6kN0Wgbw!viuHi$Lw!OKba#j$Z|txn(K1cf!X2+KLXKeV@ZE@qKQ)$JxzPr6Fn60SV}#c|BCPc2-FCUnWN8nI0Mue$ysimH)!T)gQ}&E%PkFBa}=bP;H-Kt#dKbRgvcM+zqd{v)k0GA(WSo7JGmyTrW=OCieuz$@nk_985e%AZX(L8ar$K;S|pAcr@>ZYcLX0oSZ7tm(LjIhr%+Lr9)bh22LOUI5***NxJ3suD9bKoXsHoQ;f+d?O9@UMj&qU>48asR4k>SZ0dgW2s!T2C}5c8DlvOc`;{ajC)JeA*@x44YVuh6|b<2A>lgz)arpeQbC{nj{N8N2q2ihMBH`IHz*9cNLCc;CRXJgLjD)ddqb{1?Y>|+1Lzmmh!hf5I}L0#HHM8ih>=^j)RMRoknoRwpuJhlU;h9a+<yHkh!v84fR_J!G`)?~_J8190Q6qy2fGCX7(+5AhRY&A)wBS)SQPn!t_x&IJlzy0{>oYp61LHvG?T<fJ?KHq`1I_lqldjM2&mZ~`2}V5s6l--4zW9G;9w>f+)k=8ahPS<xCPETVYS1dti;>LEwg*TFkR)M;Cz_4Vc2_Ny|25x@)X0KhB!DNv9i$+>WEa5k+x~nj$!@z5<Sj}N<cGdB3Gm1wn8Q}h*RkZULvoLxjl2l(iy6IvRhl|IYY=lyu6c^trR2M*9RGwkh!ZdM<ejKCV9hKlG<eHsv$^$+)1o#CO8&PRw|KSg~{IhD@Nw6FgCsWnrjZ<4+d8VL1T?qr{p;Pq)tuMWGsn!;nj_C2(=_fD)m#qC3R5+*#g2J1KelUnGUJ@@Erb3LihVYs=iq3W!7Fatf+G}6>l=OPhLTJ>ypmym1dc9L^g`&(HCyC?*yt1POm5%@f+VgRRzt&2N{WIfw1_9>9_o}l5K-uZ}bQmGE<8g(%?Q!wGe<YxsbM)%yo>{b*(AsjK{)lRNw~)5G10(H=Q6rt|E{R14208{opzZs}Jh=kKWIOj9L3<8LgWYQq2U6enUWFXrxyeuKGk?$uWFuWE{1TbF&(UxUUNMZxi)NJSp5k&FnJ9Z7|{_XHiy`Y+1|Xre=aGCN(gA!cB2PC^lJ^m<cyjKH@Y~L`Kp+2ao}Kd%g%XIb;=}$2x>zKH4Pzd_k=2WmNq*T<yVWYHmnrY|)kPEY|vw2Wk-NyPT!7;|SJZw9@C7Lp%|Rsn-XY?mYhwx`jeaz1of2B;V7G%YD^ObpU;6=;Jy*VPs&7>J5rqIgHXN@`3^}3z{M_!RN=FwiHnO(?kBrMax|!U7P>@IIa}Co%&a~fvj{Qh2znmsUSk2106Y<Z>%5hl4U6MZxPd}VbduU4g|JX0`lAqYH9=z(&Cl7*?nQVA$F|+<^sNqysaLXkDNjgd8=AVG@#QB=|~C>tPgc3Cu^!mCM23?xWSLp1y`phYc+H?Z_z~qq_&1%RWu!SG%o$9F6<LnEa3dJN8XOhK|yS<u|2rIG`Joq(+05Zkz?Uhz*|9LvQFQZ*<wBWFXPmP${IN<XvE#Xz~nP-S_40c%Ml$I%y1h>=IuwOn@P&20{wfHQlim+Ju(?&cQ8Nv9o;lh^w`j!@;J-vbwblu5m`hk21|r157(Xo!sJ_$<AztGmu%<r<vcFsdt=c|d8Dt#GJ<Ac2ny1!L&g_ditQzGW}^cSKd!sLE3NYx@MpXq1GsIL<d>uyP>j|D)&=eQ;+Ar7+Q5!crE!#1;Wly($NC33iKckQyI5Ze3B<zNgwQ7aj<ilicgfKtLgPbYaHx0VmHJp422}2HY;kT}-x}VU1_*mI1081?JWFCRE)rMfylRFZ*v<e(;ApU}3gUo3uj;#zTwB>a(Oyi9`PC~YdOt=5R7e}WVLbfPAraQII1ALhLj#i3;KI-lNsEtIL#oLTaPqs8)lQ?Q4UR^fmR~HRq~fR37vuUY7TirkyWK4ouZC`Px<M&f1wQg#D|@+I6xuH8C*v^juyu8H3>smYUHmJuR11Xy3n*KzUS=vPs=p3Op56EoI36;o&Y%`uH%@8&j)8WU&A3T7?wbdPC#RhMKn!V}&8e$F=QO-kS0kuzFpOeG7yKxiRZ_{9h7D27;Arb|x$1ylCnMTXCyjN{(fB8nz5A2ZGzj821jiF<mz`IKXak-zWA=}r@L2apcFq_s*fzW$rDw-6W>DH?YVvyB!<0@wpo1CfmX!T0W1_GrTV%=>h~Y&$wy*|Dd<DTKU)<yOjojD{TlPV|60x#@|B|se+|LhGQ9XRcuw`8_Mh(8KIuRwo&TJkvK)ZOgt95w-St_YC^7g{W{!=Mv`<I|s7)fsql(lQBv2O(O>*1&|RjUy2&^Wv0r3V5J`#W*7Z&1osE&M$Sw0FIKin^X8MuEv|aO_aK8t$BBVg=%b+V1o=F8t)zrQ6wd*h@?5XZa}jqd=da@=iqZnvuWZ0n5ib=|9W(coHe-6GW=9;bE9QR^URaVcbotg3_U#>KWBsJN_h%C;E>h``fTHx<NvjFbALjQ|8#dl=2VvGbeLSX7@{dR%&bJ45@zP(go*KfB2xYwkA2?621%8Pm#{V1iYmap{@f5QlGKv=Lt9hZVX%>!lmP%&6u{&s0ABt8woUwGW}$U<pUpQ9-HJ4hgJcLM&vSS1mrjH4AG$c(pG-N1$xEieU!#t@Kpm**WWX>h!;N(|Ep(NJ_LlZ+mQ73R1jYI9+uHchoomYWE!NP%q>Av@l9eTT?a*Iep4d$G?O;siA-4xy5)hI;389c3N-6E?D*Vwx}`4CypLht&Nsj;UPg|0Cpv+qOuXQD4MggrGSRXVq1?du3^d6VLB^G_Tnt>CIsPw`fyOPIne+$r4Cg-PpumLz{;vgV=ebX<vJ_zf|MWJK3cu<UybgQ#LE!6VjwY_mq_%&S!~Z8>wY$O6NQ0@l?=n`{#pXxe)py)zG3a(Mb8tsHBYFo^Um~Y=w^jPR^ch3zd|}^n%Dlumj&l!(oxYFf4C;+kqdH_3lGC4(uWZFwBOTn%J?+G3dqSoVCje_VpDGBx2}<yiAidci)I70I8iw9SG4a-4_OyGibOUZct0k3-H`=^Y6Wz3Sm3_+vs`DE>rP=R7Wx7b4Gis#I9Eff+Y?Wfuj6f}nep+N-P>Dl5tmEVBh%VHDLTO|2Y=3ZL#EM8sM!+5+Vzc=LjL}7q(g{-aWHpR1Y#pt~_)(^hL^}-Q#&;-hx8Cg}H}DxyrvZqph%qYl=v^#kyR0z(od==S(?}%NL%Y*PH7G3jN@n3r))UQ`yP^f2>Y{~g3SkIjfH&pqw1$9!$L;WBb~?<~`*4;U(f3}7W_$+qr0L}(NNofr)r>Via`=}$GZ+vqI-jN^5wXM_#_z`^I24iE!!$o@?x>K0QM}7cA-1r3!Ona^2}!I_D~s>FhPubTqpjp8n)=g2cjA+?Q}%15X`q3UPbjlGG?~m4@59u-ITw8cdS6GBIPy7YulK76P-lXXK`4G|kyF^UzMz8f?+_30Gm<0&%X~$}K$W;UlPOqPNc;0EVhpMydu$8$9p^{m%K)Sy8*7^G;cD&wsEJdIWEGyEqdsI-h@JsN6GgAm!w#8Uugt7{AAIgN#rJ&ZPOacX($y_d8X!oj>XpLn_YrcZUg@dCt+7H~=DCK+A<JJ)OQ4cOf!vsZUhfk@RHku&`fiN*y+DtXlWD4}&2cmbkW8a~hnf0d?_<~JPB_I*;3ZhK(23ofjS8J4|0|jf!&t{O{wjB~ctUmKh`*SCb%cwRn85x{?<B-;1knkNkrco+(7wDo%Au`3wtcB8j7JM4IPN7lq!l&7w*+aR2Zw3sBpWN7U{b*c0lQU^iy#D?y$k(h$xeXZpd`W)zvW_MRqOdJ$9d5y23mc~7u+=u3!sl(g7JqZW|y{RTlu{s+f#0mml+nLnc#1NR3#P$%erKR80j#V`wrbgd(b5TZy#?p^zL3Bn@wwt+QLPIq~6wcl+0rdtS{mmfIM*KiSjPA){06q%eyCgV6tQk7ZQT@O>(#UE~$+f=x`kv&6<L#`5shPro|vvr4_9iDRtddu=mfs*HB$a-os{ounPsi%Ph3SPoJgie}XHY_?|xm%ONbg<61!RAKOcj1nP7pu}mR~F<A{eR{DJPDEMa$9bi=hdm#u5H`P?9^SBf!`tm2r<mMmh+yl{<2SFWJdP#XmlR%52Qp)56r;A}ftci5nnK){uDXf@y#z;=s8?Ur#8}5OSKDlKwfTIGeL!gG+LId!^M|ihsUg*%^?=7V2YS^9U2@QF(mmLv%p*#)>+IpY1RH|yId{<7h8%chdJAv1pw_M1Kh`MY<=1Ud0D*+lxN074vD&uQ42V}&XDgfcMeiQh9)LPE1LRiEf2QU}NpjHdkFX=KCJPJf+P%|P^%oNNB1}wY*vBU|xgj<l#e_viY=>#bGjj0(A-|>v_E;3h0VS(dwB-%*kw~9xyDu@8Te!OPoI9`Vpi?8FLiL?|Ho#OQ(Dx>rEedzQp$TxA`3*wF=L$wA2)4T>jJV#^Q^U-9);1jUsYZ&FY9-?H+^>!_nQ`D&`+t1;zHXAMtz@HwECbzwnDp#fskf{?00(J`X(whdgYu5Ncjveup8PL$k?1EUOGQ~eCzD8^cZ>fqv`L^yt;o*opxe&^3Si<5zUjS~|i`~2~tzD61`v<GfccSvl`6fyqZ=%9Hp{YdL9I<?o=(e#3TfJsD$83;>=g@+ZlKGGYqtez@=aXu}Kz78gSQg@RV*BnbZbwwl05o;3V3{|zd?x1?`xVj(>HMyp7RW39WId5<EQpF{5xj@zC<3eb6>(j}%Eel&F;0v<TWmKyr)ev)uo5;iW(b0XCwVi}2Nk3|c<#zSqYGXibOk9)n&rp()VTqWd5f;RDBG_yfvcmy8t0o`EtL8Yq-XInQYB%1_`ZmiX9iXe2l%Txycsm2+*S(el8`*h?GF-hT_l8Pm-&!IDiJW_CgyqM!=7H`>W>8;6pbI>RMVDXUF$m}jZ8^>ScxHF^GGOJ-iOQb+rkeOGgVR-7#mgfaV0McvJiZGsgpSFy`$*i@HXSwnT$f|8IBwmgF<#I7mbF7|K<;U3yLRH9fJ;TzY)~hKW@~^WK7y~LK*WH#a8KY5^+=<<7MO7<<-m>!|$NGENN+TXA>umHMrm@<ijJL+lRdE_B&~q-y)iz$5DnD#!qlJvYrl=3VLP%>aXowc=K-zNt}NUnFaH>%CD$|V!@YH#1xnFuJz$%fRWXi!73&q1<^?Ep*F!nH2{O&M@0GgjS7<ppJ(I~N5-bQ7UwNJ@^a-Cd}mnG3ut<)0+kMomp`h}<^GX7L|Ndb69pUom?P1}7;gOw!-MH_(c5U%iPO|ehl6^AjW1UF$@l2*NWSVo{eM{5R_l|Qm=CD!Rhrt$qqsYOMDK#H+k)Atv%1kWZVITk<6pro4cGM?y`NZ~={#^b@K)WASI3=mWAZPT-Ehz6+v$V^p9_xRvCoOOz{$j5we~5x;HPnFgaMr(47v}zxNMLd-!QDue#kKB4+!Z(#<qpHR6*XjVDTFD3@@%D1P>MdL8KeIh|?lfuZKD&*>L;FPbWXIK#iGo<Tg<*c)&pI{j()@8GL8qyfDvSF4fG@L9NQ5V}})jSwYoRzQ-+S%fISKigKw6Ql~AL3GL`E1q8DzEuk8t75KaYif)9JH$oyw<o&d{M6xtoWesI7MH$Wk#3+4HDnugkgxnatW*T4ol!a__06!tW=(Z={d4<}E<eM)usYw=&nCC;h4xr@oGOkKJImhQ0j-<TsZZE6Z2Esr7I;`;!;MSvDn4w9U54Gq+KYWRZqp=a{9iUd;eK$nEw%USzTd4U!Qrf`rL_5%&IBf)N6<_Cqsqy+-)vdYZCEu(%^*w*Im5@f;H%G+l>%8#RGpvS^qPVcwcTx8EBRz~+)<nm#gN}5bBi!>ZY@bYI!y69ZHZ|$fAW8PzWayYaLe3_MrQT6|r~Nt!3c4rtl7jY6GfpZYUzwAripcj`wQr8I*+W^1av#<B=9BVT3>$WOpnyZp(|J4lkMEy*cm0Mpn}9yt4Z*YNv>SJp?^jB&rkbaX-fE&uE9oPDOd$DlPS}H1&$cFT%PfH?Ue1_W!WP_pHKVQmSMWk2EP=;{I}kaflMgWw{bJPkK@1ooY{g<Rj2Wp1u`<T2?-FJu9KB)@Lu>Jy@ws@_Mz)PhJ|+35RKK+jhYl(buh>|rNao1q+zhh$LMOs;g$ofn#I<r@_$YeN9E;`%_*QNq2tQ1g6vYm=kZio0kMYeH;wMMRC}zXJDz<S2iFP(f)OMY(!ytasTTd<{g}k$mNIfcv5~iN9XPGB)=c4$lu`-#)B1DcXB%9=LA_+pc(pK3OCnUv&r>#;Xw`PkW*jmbb2=RlrH)crdj@Do29kT=_v&Ri*EbSX4f4&3;_nyr|^4+x$G0!;xg!_=vU%L-kY8_+*e2EJVD~_bPeTWNPKrIjO3`VvDIqJreA0oQBRN0{qQ6ct2>~cXw{zS;35e3WEQyh_PAa(M{q!W@lfkD(Hf@l7@TF797K(di_Cu&-(#GmD{-40;QMJo-vgwR9lO{&2fcKHzMpgH(CuPsf#`kX-!lrSglKA@};(|2Zd;KaruqoY@Y3nILA0JPUNmr)S0(LdDj#t9<A@<M?JsT(yxM68;=R^nLTw6rm=l4P(zI_V###)xQ_CeIgFxfl@+W9lb$#U;gC|G!=1pj2^vPc)IH5TO1qqpi}dO)Q6Cj=uQHAs+G<KcsO^q6qQ>vHJ0Tw5=||b%?M5ERtN;d=Js<bJOe_aQyFPq@{;=Mg%zqg(BDLk%99qgbo(oRiLth@vh6KT%-Py2hYWII^?au2wt=kh2qZoo`jaXjjSRI9J~q1C71>P=;UKjuTMd~gP9OL`4x>Sw1#NOntjr9aK<~DdL9@^@U<R<+)s5!?CK`ElgMnrjb~tb(-hxF=cJjjtf^gYfv=1QgUu<-4fBP=4Me>_Zq>DDX@*^6#{hEVVYXSi9|RIQobL;@|3*tq2m6q@56qW@dt228C^n2__iwPSwV!oGq8CrFL(8P4PRTS^{)~eL(R_t^kp@r{CRz2D>oHg*vW1YAB!PCxv}=<Z&-P1DV^Jq^2=N0iPPCAcUIV;w+xyo!`*K1H{%TPjx`hy?VS|z`x;0tla5;kOp;KFhAJK0=Bf?Wi!=S-5j>i-15-gFe=C4Yfh6BS8#Dt1NTNtVg>D8e;sPVocW;u{wTg+IS<JOja(9VOwoynwG1a3S&#-x^Enss6v-NsmMQRlW{k0%V>rPvnhD;NJ^POwe^xB*OEirV4)RbV(0?E}bx=UEtbbt`(sMCt*y1Q3f)D6(IvMl)Qax7Jv&JQbU+Mx2PEyYdv*3Zdfl>0ol$I@nVs>kMrqd<2nSDx{wy4JtP8y8ycXQG+hS<td0`d?Jew1cF+bUd%pBYQRlokUJzXhrku>^J>0(vT@x~@+9Vt$AzRLL1ivikayb=1S?VL`!_P{!@nNl<}VdU2Ry+O8zi?k;yllWT<id0j2S%;zNao6WV*1(W(yN8ymCiCc=16GgJEFeRLga%WjfCVHHjIeT=CN>p<KO1qFhf-3^L4kw5IK<`$#m5e1*TDthfP$Z^L0=TKthM6GdA+{kE0APlzGq^eK%Bqe^9a&Bum6Jy|hpQO6})fA30J3}#u+NwGdxryw{ps8&ovAb-#W9c}TZdPbap@I4azQiiRk2Xq&_n~dhhAqFi3WNr1}Sc#lji!ZoiS-8~Bh6qF_3Oy5_TDsNfal8il%zST^S1c~7!dALH)_jJBOt@S(e*9Djv?wRd-&Q^De#4;L=m;3L4be7OVR=FT9ulhcmo4C<P-6HDl?y9{mgrcMJTYPxfbAuS@u2U3{Z(E`Nb(L9w>p;$4t?}PEq8Ad>Q5;2=<BNPHz@fW{RFzjcW@A0jIC=)_-U0}-`|&%b+X+@mu(Y)&6iLGv~J=>UQUW*e(3mG$iXjo^00P62W|c#85pM*n*N6R64z-kk3hN2a?f_ioYXw^v!f?OBD)P5-DO)<;}*_Rl)3{Vt|!Su!69v-Pdzm0PI$X=kc1ud`jsF>Gj-}7W55`qpMe89nO;EPicciKs++FHqFb_xY^W}M^8^^Hrw$_Sdk{htZU(iwAvAHlS_hHcW2eSe6l5<6I!YMrF-3H&3kk&PGNrKGp-W@iihg>9LV#dVtoBT9Xv@qsWO>hj7}j)XcYdRXvE-<<vxsKHJ$$P)av`ATuK#A~rxGL=lui?PPDrKBGx!Rrng=@u)F}=hM17}w%!+9qGVkDDd4Gd1npuIaeHKOxk<l%V<YBzmjl8m|US!@@o^Yg#Z-AH!H>w<qq9nGce1;%CvW$fkI3i3ZZ})hPaQCasw!xG}#6~O!(gR1^6(a~Ne@>X~o>dM%-Wc-{Wa3|QPJFv7ZcqQ2_=8p_#bFUS^UVlG`oL&u)f)6iK*^arsrx-Wior4!`k$vEfvrZ0MMU$-^vb+Y3J%mv;ZZUO?&*>yKP^Z>z$wDd=4gfZe2bVZ#=q3!zHNTgzRzM0ei-N93V`s__PcTZ>Ox3x-QZ==sg16f{SgGe1P}5wA`ehp1t*tC*;KM%I~cm{n|3J%DbPmX+C#q=B*>iK`x4OC9Ff+hj?}18?v&c>p)ds`H313l0?AMtz-9K9jH*B3SS}GNqd=R0t~BBH7h7=%2dnX;AwhH!wZs{Z%w7hflzCb3kUjMcBCdajB#>NPbK8anGA)#Tpxi=IAR@PX2b56tlW+AHZseGJFe^77x2-bbf-ZR_Zh1c6GRr&4Bk%bqTv&b|-Q<t~3e8@Xitim(@ZXV0fw8`boZcr;Mn9j_Pa_s*?*%6fhYxwfV4teYd=yN!Rj53^Nm5c|$6!Sn|2a_}l1&R9=6rgKF3ud4Zjgsn@V|l)_mJ*A5Z*EmdIH{J4OGh->U=WTXQ?1;k-}ykoxK?M#26J+RQ^-yBDC)Lrtwj*ZX60llEl59CE8{ux@Wm%04$I<NoN7GVK+K#DVvPodXkqqgo-oami7!zvRH-?rc2z%PAx;Q)w=EImxTqfttFDWPW!e1FU^|nPwtk;^P|RkW*kd=;q@>@GwacpT_kuY1yrqIY+00Wh5=U6RliIO<xEW2qD1!wnV$7dF)>I~9DeLR1`&ag2k%WK8o-hwO^ocQ?%0uw{oqhK411ntqNix1D89o~$5%We=3yoxbxKq22?QrnJ^g$>!b}6`i!^({Kt_TJkJ&wL2e}U3(1lTh(9c|vj-q6mjW76>2^C6m(vmk66)4{hqq1ej?MXrP!KfzWYxgQTf-_=}t9@~Y?ZJ)rmKtmt_PPiZ`YQ_8bn0bF_Hdto=(re%J-GdN65JO&NAS)qmi60JiRF<ZAPLWhN`Y@2flE}?w6X>6#oZV>WLg2>X#7Z%TiCI8$sZSfzS9t!(p_XYc2t+x8QGhz_Nu~76TjCtgI-RWa<oamdoN={N`_$6??Qc(E>ra*G-NW39M03D*~EaF5rImHqk&)NfL%)zWWn+309;Lu5c53jpbb~D=q?e~Mscv<4ySLN-#Ev0Et|wav?=*UW@nJPvW^G#4%+~M|Ch_@Q-tdkk5W5UM0vXQMmm~i4|uUa=+d1F6@txxTD+_Ds0x>Z-FzA4^2ChPsYk2rirB;W5eHquMx%-SQhG#P)bI09xF8UL0sAe^P&4t`iFhMm9ws{J?7b<5g$5GFyKv~mywzDxz4X?b>Gli{YId}}f9yL<-r*6A%_xG87I3R;vLQtBe8a%b<M1|Q#-1^7o97d<$p~CW6&FDl6{$-?D%=i(?w#j(x>#0bEzs?4Rh`E+6UU@0B%!OF*&czoDi_)|sS^Irv%eHABBa$hnf`2Ei)P2poui02#O&e1C}~siUywk$kuHdhdYKB>ET}X}X4fBv&?B&L36mF=5Q9g`ACxLCTVi%`1%*zDKxeY@Y0m8T>kw3Vvq2}$HKqIKm*D+%fftO&2gaVG_*>lTO6ZnD1`il2i9?cKx3o}63tx><fQ$~7yP@<0PO`Y#HYeLI8nj@n1vtBhQQ4_nI%6n`zwdbWwNToeTO-|iAUl^rAkYwIne5@Z0FbM3H)R-b!+QDiA53v~A6#HV6;lY?P4?EuxS<IU9tWW*2}|;2)@MZ!@|nI%Esnwng$|E4&AXmI?S+nv4J#;}at*~WFfa!+4F{GmW!2K(^D|g5v1#2Jd{CiP2*v<d@;bm(b|l^BDR*<e`a04fwXPa7ptGStzNrkpeSRj_;pwk1W;qH`ty!d;&$Sqz2M!Z$4uSi8JWonMz<k^GO<IS9-POhG@lG<~SoP|XN6$$MyCZ!iC}G{6oj5U=D16+Qiw%*qX-MNfG-@67p+Hu}$!IoN#WjtUh**v3Waa*4>R`1N;M}vaCJ<HWM5L!@5+2!L9D`}dp>PZu&I0r>hl4N0g|`*1Wm<2)>rf7CNMWlo@ID(YIHl(}%9KEzrPRl_wZebO8X{XHuK%fHwm-1<tkUbWfy-28nN}cSfu?B<76yv%=R5?@t!^W%I?K`LDq5M-X~K$z`&*}qiWwt{$RBR}g(5ETU15`nVtx}c=eYfLbuK<^=!f*Mq^PU_)nzFhONw)}EfYu9LF10JSd!bsh|+9BoUu|nL|erI#DYjm5XyIJd1iOuq`SLkZU!?$f+>}vvRYZbf{Ku~!U$dzBZkUfIp-MY8|7z9!KKP=(_5B!;d-TJ51xNp&h?3go!tAYp56T;5SC0Drc`O)J~4TP7OX)ut8%5TIuN^unM097OjO3*UZ)7fl{msE+B#D&q+^VAvEHdUrGtOUo}kE7-YD?~Sp|Yz11nspvF&|uSPcAgjE_lOS`rS^={!M=$No4>jXB=<#m0KV*a5o9jkM^wIpBd)C<>5ueeoAM0D#yJXkqjJ(m@6(_%s18UmQ`f7Uyw5@4gbqrK4XEp3$;+d80k~#ma%tdc&diHWd3KruUx&ngzh{BF@TZk;b6uQo8K1xNL^+1~%n#)n)e`E|chX5GX*Bchwo^&Cl17^3lH~s@>ZTb*E#NR!2EnHIl_hyQafC*W4cg3FLV!yCyd{d4w)7Fdtk916F9+fI&-=0mY#cPb>Hcp06wr^>SpXVmN<0KgcZ3C4Q)!v`1c&opS$bOhK7b#9MosXc+izz~NIBmr2F=jLgALjK*)@i88!5AFzwU^PA!j#Q6cj_%jKfVH4zQ$}JfMy%}my+zDQRcqn3q53zve%D7)iZ=p817wd+3_k9psp14a)bpIS`k%bz@N@%B$xis?(Z=R7y+L<3cJdrwswP5pX3J+PW%Zx1@&#)?wQdiy265egltYr{@ltZ>+=VU<uWV2b&vj!Y39Ha;c1J<f;r#M|Fh?j3~ln@JCw@ZC4-z9d_K|+~w+=ZEG0xQ|zMi4C84HXx9x4v*<=)0k@DooFrLtRH~88n9sppDR{3Y=Ye=>Ni!kIIJ_f?piIv>FlS-mtEqYgg74<C4VpApS2Ssca6ucKPb<&-QRyNRavJFF&3d$*7%l@Ku$Q3=B^kR~w%JZxb^k+%R;!gG>TVAHz%>v0?af$M#)kOL{9|xCI5?GA1J|pNS`PBBjnqIw@~YYbyl9LK8#8plsolrg{isDyWQ3ylX%Q=~=1E49cL8YjI0eypB|*F+J16bYPmQ;<2parUqRHpqK#5OIz|of9XPS4yb#U4aWxqZ7AM@O8LCB6~(L8h)yukVx8cOJ+KTI_n!I{9Ux(HLWKh?)r{P71q>b!hbiUVZNoAxto3JYvdX;76Pp{B12z|MN(HuK{nQ_N+v#2HYkG-YYVJB3&?ep;fRgO8cQ=d9yP&^iSmh;Qq%BAwJ=FRFOr+*9Q@So4T!w_S#Xt>Ov!y)q7&+uNiIj4Boq!(6|JnMe>py`L@Zo1v$fYGJsgRufY-U5I+&?GoJB#c55aXW%WiRI7O$g0~dUlXSjL1O+q_m{$M*)rx*gVjQH7&X|w3kbOe&yB0V4o#njxvrNvNht`eL*2nqKs@s2uafN5=@R)qH`PlZFd-y>eJa$83HTzOyn=FF<<Pv&aHejrgBJ&?Z$;oAm#?9{oPG3u6d&P>Nl0;=%vO~pu4TYN<Ur)BzonYxQlah{bq!0p^XU=1AuNO=xXb2f@xdgNVH=E7okS);8{vJsR2syq3iQ2kFDDIHqai#!q+F)0ehAw8ILvY(qT{d^5w-|Mt@9sNR=k9+}-r&Y+?hd;DQgNMea+|DxB>=y-nls5U}YPcu+3^a&_UGqJ9Sj`BlA;QoP%USilxQNb?wEe02~BpG|1KN@V1YRE#O@SU>+8ri7mPu!y&Q#$YX9_i#pSo(tEq^fBKF$!JX@=A(=^fnxl@vT%*M$g=bq2uZIo3z9x2yh%Smr|UCi&8~Qd#4Rzyg^hU;4?I2Bi5lEVD=M-Z-NI3p4by}~xxmmx6y{BSWC`LmI2~EatQ6~7h4i=wc8491X8{3>HyC6Fvj#%{0(jFid92)^@G%fhadYdZ=!iiTN+Kg4EUdQ<i*a_}4Un8R#v2OJ`(kO%nn~7<x*iG@qswZhf!{*}E<k!$lHAOE3!d{W*-Nzb0}j|2RT34~3U1ek1}v$ead25U55zz@hW3$OWXtA=D@R!s6`H(il9ZT13ZprBQ;8s&>)E7UHKa8g0!DNu0L##GwWk|pr|bYdo``T`-AGEu{;*0kXLJx%Y1Q)qp<l?i9uR%yZgt$^TaSN=(pU48Aop<{2?it`kvjt?>8$O0LYuzFqbxegyA{blr^Q6RRw`pUIRGM#^Ial`oq`nxh#kbN938`xYR@rf%jO1XSo(gx*~p6PRVp?vIk<L{cR{DM1Vl_L0|^--Z*xPWhYJz0tN^%&4T!!5F*cs00vj9j{_qgwvEnB@b_^MXrkOvqpl}rV_GG7H`il4gj%+MyrlUaS5Kq8&5-+y#BE|+&p}$MCPxvm}XnNagQK9Lh7T#X8u;_X^yi`BGo->EEEOs%;bNBh>T0Sqjjf;J&J|DY|VSH>HtF8wn>HSGi^0{Kcpgk>|fw;pU>a=?#2GD>yj9j$5{X7p=X(Hk%oC~h!n<+fi*1ZALr#ctJ59We{%2U*sWUAA+S+xXx%r8(TQC9+P&jhA=R`jEOq{M&b($J$NIkR1{9Jf@EXoX=7f;7{wNCs0YSgEm=fTt>ZTc~L7%L-Tv6rt!<>~jnWJ%LBow66o463vYzaNtJwAm;p1AK83^tKL2S@V5RrAzBvEd=!5_nTu7)h4>~n@=j6xxuJBIMucM#VborpbdY<kN|&auXblNL9f5BnBNO@!tNV9Z?o(=YWg!V4NDfN6BG&psMTLg@HAE6O9Ju4^W`Bh~`ZUsq$o!T1P_YBEG8>)S{+1ib+633<O?FiZ#g(N6LB$DB<)hkLK+jE^!Gp{mz~XqqbVvLC`pqdayQUHciChH31<VUv_ttds2GG4&{p`d*&#&`@t|gPO>R8-DI>d3;TIfU^YpF}8@-b9+GcM5qL>XVq0j6tQmc|S^36WMf+8j`V`{ehY4i$k$xAD&feO&_#v39zCKl^Df{LrQ;1@uD)dvzew>w%$ffv*=wPM*aSE-ET9sXw9OP1Z$YOrz%?ooKgWTk&3V+DOw{w9VPrxol5-te-<JgmpXb;cOur3;gC_lqZPuhkCezIQSwmH&<O5_0S{xi83vhB2#;@n&<<Isr%_=SQXD7-))a@scqHTJY%f>MD<!Uu{Ai^Zsi{yPiH`kk2$;<=aC7kaie4+3>r=f1@m9)Bvw9bPOqGI|BS8ju+L6|_mLjKfYa8JBrk=?up3Y26iIQgYYU#|9O>EwQm&oue5ti~vI^B|&7N{ejvv?7-Q7rab+T~$P45<#(jB6<H{+2=2Q|D{>wHDe8f7`7*CViv-O|T^+FRj8t5KE_;j$e8t~VBOhU|K0^teDFH&s3Q3YNJVswoPKrzoo|>Vucvigv>TkW3>Sm|y)iiI!X0UT){d%#Y?b1|)tgJr3($2wsrht$O6d$2PP6G|i=_y5C}RSf{yM$hD{K->_4vevD^e`IE~fS!X646E|+aMkcnl0!EMPtevo4JQtV{kYf)Txe*hP0H?=rl!uu@QNwPc77Fa+MXS@A2l`2(p*V791+L(uqua|dE!3&YaUrZ9Hn$S$WNT`Wt?Za9S`V+iL8n^nB-frOs<(-o-!pBH0Rdg78|kFj%VL*NK7KGh{oFXV99YZog)?OK+1bD4$IAJ;-+CBp7@HVLBSFa4e=hs*#vGDH;-Xrp*tHag2PczFA#4jHqpV6g27EJ^dO}OXuB(vGFA*vP&K!;vK%9o0j&p1@!{Y59)PSLb8V8%;z~$M6Y=cFS&kq(}%#GCYo}7!-pxk#;r*in{H(o1{z|(DFc!^bM+y>Nl2X(9$N-KkVbNiokir3CpESyd$8h+@->lCB$N;^6Ie}Igd#gLD~0HhP+G#Q@{#{hqoBfK?zn%mGQ-G)Z@z>jSrRG7Kx{S9nGkry?VX&s?Z225+R?L*cRG38e&Wd)`1LfDN&%=Hlb#36+5_!60#>&-VeQ&BbY<!N6V2yZm_MFAbr9t;ZviM#?&Y7RsyuzGfQus|9>0R%cx0j2AmifkcPiOwOaM40uT97cvLe(jXgXxqY;3SRJYl7(14SR#dR1Vsg5bPSW9Oz0XQk#Sw)%#|XOp$kVqszBpSbs#lz>)3EIn4~c9jE$nsv_=3}O)0M`H$$?;3(ScIer(Cm#I&-`F<Sw^=&eDliZEhIgvtJ5(fz=S?%~j3k=*wQUp+1hM}8<1RMlbDapjOj=CRTa8gcy9>|+BC4Dj;It*#!tV&oddwjy^OzpNGVpwHHRdPQ0JfDMe^0)#HCf8xwp3>R=w8A~kyz+fF<Vi!Sat%FoID)-&Bv$(%2yQP+uCR7)JmK-pw*?_!EZkF%rLYCts%ms%Na4s+*<0UxF@>tC&UX3Qfy|_KPZ0Jhq^p9;ajVKr2F;gxU4}zCm9mM>7+u2|bHE0Jaw7dbS%jr<%|L4JAcO?~+F>Vd{r$4YDQC51m)5T-_Esp|9IDKUMCaA@y78LP#>{nVe3S;Ax5W$E&ZLrM>v>Y-=@OVZ4HozUm$prW|urmLc82a^`zZL;f-Oj$o<UW7eoG!l;2gG`&cK!Wlc~H}cQr;FnKwsYiOP&Bx&kZ7C_IkP0A|;l@FSAwYG2IJ|A-wE&@2ekNgCh8KX2p^sL8*<Nx3k8fI@qOv=9v?8td>uZ4%7cuLk0XhnWH79^x=1|=h4V%LGv>6^|Yq3kW1<1KtK6Yn_t@k%J9v1^mN<6B@U+zoxeN5zYaCSK$n;Z7nVd}Y~Y7Rx`3(fDmzVbaoA#i^;UaQ`eG~*i<3mziP_z!W)#xYWG#_c1epDY1p3lmio_va)es(T9?JtgY=0Ah^-iO@=m?SKn0o(M^DWDdMWmrfX*i~-1lflys9R!;%Uj4ge-sPtrm-VQ$NYp&hD#K+Km{S)?n6E#z79QA70ox&TK}wkI10~=tZp_ak6K+-vNbSt?GB5YeDzHMNK0f<+cNAGV3C%mVu4{U))d5XD%^eGQhttYlOJnp5X>f<EA3m}_1$eoZ5O^RRJy`*QKGPgC?PfVil87T@$qQkZt5Hb+(lmnH8VOFzKZ6(k{-`#i-huEZ|jVV6$=H1W1B`yML|-e{Cgskqzev!x)e3ePoK5Zf6z96>b@97;ABr159+IaR2n6C=PsD}i94Rw>K~cWqTa=?Ew~gYjW1~gYe790?pPO~`^8V#gd|n}4|3;C&|Cg=<oc|lbl!4I>u*Oicx9p=l<~Y022=&FL3t-OV%96el-N(rTdG7fY>Co?=!Uu1hF{eh%E>n?*ho9lEn?dK0;4Co+P5rGlB@&||G+o+GBEsELa`Fw7zR=vJAxH?Mrr$E&BM2!Bj8eKRpDr00=*3L|BMMiA&o;{DS%#t6bEODNXM0Ud`DD^+%^AO6=4MM$8pdNE9KuOmi?1AQ=pZ|7&=g{c3P!n^eH%l0GBb&O!9UJqN+qfK@MDBltY+x7~g;~=+qV{%1n+HoR)Lj8OMr0hX5K4j9mlz^7JZ0@JxoN4J?vH14)k8M~TL|;9eG)nW{xv?JKH^N)0=WIOp)-CxLImH`epjw4W#;?B29#XGHf-gyhuyU|1X;EGh({0-XY`0&ydPFM3t=oMt$xZc+;(cG1;I+U1L7O5PC6sX{VcT5HXpV;Y-Xnzhs%)VCl2Qi~d2SoAK#xo~6$uEF`?SdgZTgUx1|QTvyeg{aaI!7hyhTiZEjg$<0#0_HfJ1{e+*1Yi#`3^o&sWm+~b0O-xa0Ho*rv9Ku0ICy|D!DUjRta2`9he9iDYSORz-fU*6OeSI&U9L0{4TH%bV)i(qnIg8rV0g{QDkm#;*A1ml)@&${f*_C(q+*7g^w+-iHwWFh7&9i=Zmvn`-u-*bZ1MiqQO0PA?v0(~D-ubgJZuM#uM(YWCMnWot3+?j?R9%;dGW!Cb4#;KoYJo{aXG0#$#;~M$$Q7xK0ZY@w^Z6C4datM<{*O;itE<TK4}t0i36o!bKw5}`1(EU$i7wFYi@BOkroN%VgE}ivhg?eo`vG>pN##D;d>>%vrOJ8E}67%u=%~c7u&mg(vm1E6p2Gu{F_DcyeD08K6w&~v^<Abk&eZ8&)nSe_c}@_FNu_9dGCGY#VDhTk|yKp$KUKLk|>D|ts86J4L0ZGKjlp*(*N5;5-agNpIG9H5-8t$?Jl}A-;iW(#Hi`!D37ud$JkON{o2%AkVq)Xf!Tl!NfV;lkhWNA2v*<jM*5JEnzU2;(D)jZnyO9{W2(E@q87KwHC4LcG(9&;r?#)Lp@@vee(|)g8#1??!D%PC3?2GfGk0b#84yx;TrkLA7i>E0`fpIgV-Oe>4Q9t?N}bcJcui|oERD#ZoJ~wrd=iAjiJDdu!(!c-Dr`(P00Bh0%{v{c(&jlkF4`1Fnpc}wpja566)5zpOVkYOZEh|s;@rFz83MU%X4<t_wZK3iIzbo&BB~gW-EGWTVXh1Xs}xN-=g2g0ObvV3NP?SY15qFY*$;r?12ou!f(e+VAkYNTSZ$2DKIxh<OhP9H(q-dnW=cVX_Lw$j$Fv#a?d`iJefRrw{X9C>){yz!k)gWz(s)$YSg2-4WDOHTH@Ow2$)n!bLk1Kh!{Kl?8ww1E;~rQ3#>W(`H3fU~V+*)g@tko(_T3<dv|R)?B!TwLV`o4acg`W4T?XnVN-_l#)>+^eK`s!e3u8ut*<{r;-Mgp6U9r9u)k`caEU4w!3pG^*%d25VxMCwLxJP?b4H0S5?xQ3+_W3Xc6ZjK9s*-NpCac}feLkO$grR7tqvnTFpru%MYph~!l=Rt7t1K2J8MDY>p~pPCJXu7}Nv4H+Z+wiU;)85j->e@+MGG~iqI|}{cu6b<lX%|oq4%WC8#L8Qmh7Q)S)hKRRHwI`Po%3=M0F~iI2NU=>UfSwPt;-x)XXd0RF!&Uk2OPQI!&;mG@eK)s#i1To~3Mdf!b6OP*WAX<;=Kp?-`n0YJ*}MT{^49@nTJL=j*>;QUjHdOB-snvAJ;D@s#>!w;HciRWY)Bs=C#lx{xAEed+tfMMTx3Qe_v@0?o~b17Sm>)zu9O98F4}S)?-~?U)v{lJ-YNRZSfn4r}lbA)#Udhl&XtSab7p*54QKLB{-yc|tcc29*MEv^~WTsAmJsTC+Db4dNp(eSge4wiM%wqE=_0sHV}iv(|W?M!5g}ltO$*NKDO<$rxhC-n>ylrx)s5m-LZYLRw^^w8Df0X$f0=?sapo#RZW5@9s(j9?yc==0`s}{pmes5sjoiS>W4KlBDOR%aTS?BuSr7r1_X16ef74Db2}(wOB0ib<`iFI<iSI$nB|P&60X>wXPVeU^5|_)BI4!9vU#AIW^Yw(AkWP5Cj7ZSjYwvun+|--~j_1Fn1z>Oo;@@l&}w-ssR8Rl+M%$F@HbCJWq`AqiV#cKXbk<Lm*5Ews%-aS?3EAxPUhI7lDWvOmr&}y0E>yVoSiFtE*LuWx)-5DY#?gw?n5;y`S{u5m_Uu2oNd|KN#C<^z~@0_9Y~KGT|r=gU6)oX8sy-F;W$hvd8L$y^vd@`FLX!qMlAPvDRW!t!>JJgM&#LaVz$)27|Ve=#W?w65Fx9s#V2n-A$YVNO-JM5!EkFq{BlZLZV{=R}m5t+s>fAJf4+at;!juQ@osE!wt|tDfbv;my$;$FXk-UEeS~T#=vlObfoq+Ivbr|vbBatYpcfG;xk7;1)g8B)c_fM=F!NJojIuu^ex7xD)PGT<V0=Tsm-psCCLpR0X5iMvl!a3`%&PGBMK8m=bfFQkWWn9_jo+dTyqi6|J2CN!7;H{k-TpOg2cg`QB*Z3GY6{`tMNf3cXG4Ye6+dj(BH-oc0>1$uOBnN=FHVM%KpbJ<9iOe=N^1_&b<ixb!3*@qEelSL1Katvv0FXvn2CWh!n@HK-%m3)<+O1YTS0o5+pdsZJ9kns_p!ZANtGv=PoLwJ#;|wzy}(jJ`qWnv=S@n0uBUEv=Pnq)dx5L0s%mUO9cpIl5{9UC(vBxhi9KliRy^b>f=Jq%%pTxkcFrVU8>pek?`1Rm>(CNB#QLXYQO@!4-XO#r0K!3+@7wzIQU>)F^bq_`fxZtoEcsEa#<H$cOBb$y_c~wV^x!RU=<NDF&Js`d`wJ{p_h-RvLB_Gn4KBAFek>+G{bVuHnnuSRZFAW%ag){s(nw*kt+^QuaEEGd)fZ)R`lN7plfU9!N=aBCjHF+<U4-tvY(UB|NQc!dvp)_d*Aw{OK$wOAr9O1hK0y4IvC@}*X+38efh=y2wT5=ZtdRr-D5wOE!)TF9UX-K;FH{sn`7DSq~vaon}a~0KXVZ2B0KlGz2CR&e(&Iu5WaILVS8?|AB?g&d{Odq9GRWthRhf~chWrvW&GBjY%RSZM=2xwI;28N2OmB!WWqm6e=lP*_k=vUj|-ub+}=M*>F_;pQ2x7w?c2)-dAV$kL359zgC65DY-Z+_@66sBYg5A!zXK%y-Rl+~IDQf{fqS#&)P{OIO(qculm!7oL+3%~L4-jgP!@w}r(!TpL^?NgzzC=!at@Bw2z44VT7riAA8;W)3MQ~mW@?}y;};Dk+$F9Ul}=12O-!hZ8{_*Jk(ek2tp^SUtUMTAWA;&v7Br&;Qp}<vmafJk>Ge{HF2{0Im<h8cR727!0)vRqVBPg&UDuHEAiU5$!`8R&jXC~n9dgc|Uy!s#GtbyRQR}U2Msm$_vJkfOAjWlaN}y~6N?di2G%2Yf(4L+Ms8;vhzn{Bf%Qp&Nt$#;m##NgGKunKq2dEf8lO!KMj_>tKBF6?@jQ`CYq;m@FiKKY6xWjZ+WvKg?Jc?`X-G`*^Rh4$d!L^I-5k$FpXoFY`u{gr?kzuIC>DJ`VPkO?5+f?sr+ss<r%s5s1zOLR?5)^0oqh298nTKQ*1<>+<7}f%5OrNS_%?`<939$VT8PqA~|J`fiGd<j<eNl@d4rebM4yQq6o?%hAlPEN@2!xapE_fcEE&eQyU_=-ji-+foA1`1J4>riCwIZ05vGI(wjhlPAJswYo>U1P!sxfg$_LV~prIx59IC(ab0D_<Z(@+2$Ad?BC;b<@t$-*>Gv^@l(2$af>1!<u|G%Cii49hsffHMdj0D%!0jHUtgE)KmoB}f2Z`~d5cCaqItaomv{yqsvm!otFgwRwfL+DdTuaMi>yXQYIst^VOnYN)o}SnWrkN`%ntJLo=JzntjNmcrYKu2$O=7eBe^{7S6tn(5yGGv$8tP}@I0ln}L6-#wIY!ELRi(GYjE+D`LAC63WT)Ma4C;4*<x3uy2J>ipA@><s^4ro6>xhD9dRP>qV>C$C#^9&E!T4#q#?eD|i}y|MStQ!5_%J7hQr_T?V?aAV`B3KfIhmQ#WAQ@Civg3ik#qdS(^F=YQC5pyZn{HWzD<9Wtql1b-qr+ItDsLp!oCWKS|o!EKK-|}_OB7S0Yho88vXSHOGlA2HJ)_#&rH@kCORi2<(4@e=BK`zeVK=-PLkJ#<pT`lZ~X>9@9npHtI%`_VoBrd>0Qp>EuZxWQgHZr2WnajRNw>Ya$F__1?K_fa}8NE9s1B`OMxl?TR)J@ZSdLSG@*^7?rsESl%2H(p4q>}EDR73<CRY!lU`bdeeOWdw+vZzSv19R<8VX(&LD%FJY5L35pqcIZb!$L8DT3`7PszxP8kv!A{@Bh<vy*JXjp^?ULpvsM4>oPB$3lWKINwC%BlfE5HCxWVSl8}JH&Rh;jnOlN9b7JTFYe~P)9~QEHt9qrj`c-F7?wp~-2-4Bq8xfHBtKmP9W!onV2Ccmf6Y_peq;s?XUO7Dz_%3$s6jn&xi;%u$JFC`>bWgRo5wv47wIx(F261juze65zEAR{Ov#ZRSUx{R22Q0~JZ%Oh<fUH~a3_Z^C&?{&NF=ZhoV3{99x8|y#p_T;)7>Q9jiB@f}3NW+Oo3(N!TA?e>mgtp6FTJHPG3k_xSBB`f+%$<#<1yZ^E+jZ8RsKx{vmyHKH+28z(OCOtAdNsUB@i>)FFT#Y1*6y|-V0^eHmw8-gcr4u%F*@jw{L}_>ci|MVb=3{`UVkFojK}}d{K2`QHphTTFHp87vd373=TDGSA~!P@_bfgQW8qa2x_=Z(bIssZlNfaGT<xI2uwf9{tAamLVyQAc1A3^B#~1fun-s_+}n$|)vr|%_Vr?57fz#f2L&dW0`!X!r#Aun0973`?;9n8CHE8TSt_{Fybw~#{#k~)nODw<=)wyfMV;H!k$CJ}A#R9|bJ?WQ^Dx}<Ze)}5@OYWF($-%J9~FKXr&fnf4PvE<Hk-`S3ddyb05&pH<0z1gSC2l`JXS*wc5SE#+Gxz$K25iyVgjo>@7q#I0U%1}nM#ZyEpEcnCrLLs)8zqcp5rF~_$``!LI4*3I+7+bj~A`7I0D}X9C;DRm^AbM6-G6`Cgl63Kb6OKg|$vBHyDQq72WIoC>+MLL342)gwJxC!JG(u-Bnp4>q5~lpmZ;h3Nj&akUC@e6Li)dV$hZVolLd)%+?>RixZ^lgGK7qgzg|;oyW8wU)zZhTggRs@tf2TWzken*>$F{CFK?bZz0!>uzQWx29HV~2SCQ%tddsE3118R0Qsca9T-M*i$pETOfn}x!?Qonz(@rvOvmB@TdZq_ZkXq%SUY+Uw^(k1Vb6FBg6W&R<EQDA)^JCTAs@1jG5}Ji${ZGFqeSZqcwRJ7wP^bk1kj$m7Mi19FW|jF|K)XnkVPvYe%eL)LVh+Z{~t}IwrOH+K!Tj2?F_moi<w+Dv>?DBJ5kXkZrfrf-U|pH860*<s)zm@8NSe8la<GPv`HSKkF!1%x%;iy+c&;A{?Y#+QE<`z=OAmT>+tgSbp)Pwa7>)&IMVymni$Z!;WRoK59zPvzCf|T4_vt<aRDKUg0eiUS3NmI3xuGCs%7LzX0%AR4*Hmao__K}!vd2d>^>WrrnLGtyGUgc=cwUwjA-vt&T*@8Ik6H0?hm1u{3fOL0?n=y;&oe^)b{6VWR#&3<XwiU1G5!v$9AyMGVJ#R_N=n~kygVnNn?O>p7F)<4EZ^hwiy1pB*<YzKxY7%X|Xbrxa(}E3VTtzS?0eCVlhnmUzPVO72k0D&(bRNUzD;VDgwYBWu~ydLbIk9bt|0zP`7vv&SP$B$dAWAre{qXEFLMu!xI^qe{;{r{}d=mTH4)Fqh^7May`(3n(McOeOBWx4EB`-$U1mCKCo7T(WeEmN7_L%L`{yZO-A0+ztz!8?*H)W;-l{2@Lv(Y5`#_9w(2e}P^Jg%8sMQYj_|C$GgozSIq$pbSi2wbi*zR%qAT1!N63&^u;@rp3|LHtLnRui|K+b1r6Y?3L>T``4PUjwbQcMF+R_6?4FT+gk-;|lS@z#H0$=LXz_<{dqmWjrEQE@sT2E9j<TW9(-QPCQdS}3JRPkyf`TGjG%LA#vGlE3iMdae}i>S<u@F(BcG@GH6|J_$lN}3a8I0>&-1v6JpMS97Abf%xwF94)jSG#j;)_JqWc4InUn*`k^j0rhtVl(R4iZ-ss0QW?kY41%zN^3n9tZrW{C3Pjl<>R<5_1K7s-h{!JmB!pB)YMeHXQtqX%r_|!duNMu;SacIoZf%MHS7<iw5L#<BAyPJ(Op$dADWlwNgGP|`)Lid`Sc%k2)biTz9(`~YV%LEm-dy`7J8^gQZHBFz2kayd0UNCAX>8GBQ(G>K&2A%YyD;0<keEJjMZ8VGVpy>OQ$gDXw%{O1wasH*bdHwY8VVCs1t%J*taVfl<1a$G|40^Vdh1|z`Pj3g-DK);7wCJY0W705g($D0ciEDU!>N|N4qn4UF|K2(VBNERol@s3}F0;iSru4!jP4fqokOW4ziHN6c4SEQ$xOy)OJiJ^o!Fq0S(bt_$5yf_bNpR93W~mqrcut@42;TQA?zZpvu6xAZjB{+G=iU$_QB5{yo~mxv0;997P|0AIbYlD>rx>nofF+a{|0IVi15JMX)3h``=1%h!*R7IRQyi@)#5nZKxQ%z*Kh%RkXrOP1^P~dKz%&hY)_L@>lPi*TXq4m2uP49(FfNSKMxx%gEiPBlc^J^yoh9Sk>^9=e1@+x-&G9X^cw{;7LRj)|2%llTP&VT;Un(Q&abFI~kvi>1i1XE?yOEc>ZSHI}mE%>cf&yRK3B-s0DY{E&z3yrHcsYlyH#L7Z6}tOwr3rWl)`P$BozIEvfz_0c_k(P5QwW>`2mJlN;iKljPa+hMi0u575KMrt<h<u%%`UHty&bSfbxpK_?Oj8NNdGZ!u|63@ypRNx8MPx{{kc6_d%6N+c!FB``k3Y0<hc&ZJ!42(cDjR|#D-g@C+1z2m1k2W4@!AY5rRs6y;Qceo%npnKx_-BCOalSZ1o8HNipUZcw3_9SU8JU(|Rc6J2tj^*G3+ODzkj$Ul{=&;$Uf=0EY9YCT7kKAh6fs0~t4a(VBED(+RR4}^K1j!YXkiME0qTQyYqa6#46{KSbno)q{p-Usgl=r=$w=KirjL|nnpcRSW843!R3v5`Ne_lg8(FqOJeu9zuJd%YCncD{rum>dQPPqQrowRSY2u-E-x``i!Zc5OYm!LjRc!_)MA>N!0vNME*1|Jd81Uf=gSaE?NT8MxLZc$iwp2J$S%@pcbE_oFO(S6pr8#Sg8m8(w12r+4>Y9NGPf8)5*-VJD94ma*nkh>G)pAS6An;%sBv@lFL^?za7ahmiRteZ~!;udP2y(2;^4<xdifZ7ginTF(2(N!4_6zq<JSD@c-GG##doyMcI3D@k$PrN@vMf;%Nm^J*aTb^SN_xt9)hM&+=yfyqp_6@%{2@XFC{r|=NlCJ}G%(U8v_U0cYMG8-S)nd}`LT|>e$a43v=qa!L`<KGGnhywG<Nf@?R<Zk_Qz8($+My;WDP-b?%dUlAN}3{<c^VR6KhmV&^cgUA&UIPvKu}dEm1~$aD?`i@5?on0)8=yR?mEdgzJyb-y;867-e$q&ZrEjaA__nY)jkM1PC;0{kz}gzpd*E>bynd6wIP<BkEi7dMm?tD<&}ODhYrEj#x9}VoN>j-eq}QM2A6uStu+2jO}e9tgwrdhYGpdYv8IOF0M}g6avvCoeIn?AIGuO`4AOzjp=<24SG;KL)|rw>-&qH0>yY{V4eQ)qV`&5e0xM~a7qa)!Xb8GhK7fh|n(DH^MR+;Od?P=at^jzR4p>@XL2;?Tvz$FjtD`SfG^t9&A9afn9_+nucR=wsm$?36B+-eH8EvMLbHHb-Eju3dV#sZ_EZ}@VNgug~)(!$9A^s3(mGb&Q3UAg~eFK7_3b1O?h?w*HQM*G8Qt*0CVCS}VfV5&=I+Bn%hCIHnbRPKF1jwJfEoqsY%*Tqt<zWq@Rhn6kdO15E^T2J}vEj^&4=V!^APE%Zt=Di6c=;+a>m($_B!E=z4WSn<H^R7Kv_;y@r!<v#=~!C{cr>m9B0%6B9JOE_rZkRF`LI=jB9N%A#8D!LimyXI-T0*)gb6C6PR|_x6$&{_r+SSh;^<423t$EbAXI6&r58YM_lXtOF?A{)<{WR(^7O<7Ine`hy=HVAywt`_W(4e!#<Ef)3BSkYfh7?ey0UnxLN`MFVw##m9Y7BuaKU&sIy!Rq(!F)ry)s$gOyCUZEIPmjhG!$2gOLOsROjZaRVhHmtPK7#7(QwsGHc4!-}`8)9apYx0Dl{4P+S$|3KVmM^;&EI4cgCIjwK{iH3<$Ek%EDBE@|H6lwM4k_7!BdaY(65FQtVx?=Z8&#jQAiY>nYX5UOJtCafjc3kwr@c9>ESDO6#lk-qn6?}PKBK<;O1g2c&uvd4=ag@yzSdNvt^m#(#t`^zzbg5?;oidGlqZszeTNcPCN>Q6X+)`JbgM`}t1COL1F3NDphU11GBTyb#%i(0Ym{DrqvXN6J~kOc$04Gu!z+VM`DNKC+rp?i!6oRV8QMZyWoG?ALUI!34l+m?)=HKHenAwgGJ7Tu+At&H>j*Yr2HaU({t6pU`Jo=KY6;($G7_F~ywP*biEMv~WM&GC%Sh71pORe}Tu)nxlNC{<0)%4{}@@DOe>$JFve7G97K4!bmT;j}K8tieU{uKE8}-j!TA!b<B6U7%n}y9NpH47cjRd^@c<wx4xZ9x!a0h{Hqcu}S<kUgZuh<fqz9oNWr86P%#inL)lR5QPnpEqLE4xSvnaNGQmIXMf;xZhSD%6~*|{+r<wBIS3A=mi#G2;FLs5o)vWWBu4nG8sBNTEu_aIIMKy>`aAW-qO{HwtSqvuh<PYF_E9H`4^c&a#O(&(uSdZhvJ7hzEjG+(E83O0v0%`OA(Uv0sBwb2LW*i;ztf~d;kEMnU{1R#hWVxtr2@73w2{s1=c>)uy;eH-4pg_XTZm>#fFhuPT*(%H*`|?#YWcIjFLuz5?BZXQj+R2Z(zh*Na?}JMquGs7>wda;c1;u2{2<zGJ2W`LZ)3XFT9{T;yBK9iKF7?zwG*^k#RK`})^^`-Rjei9c3%@f<>N{P_T4cW*rjb!p>TzT4yUMKi*zxLa^2soJiU6vGRc@vmlNHP2a>7XhNTof7kVF)QJ<acjw(2b#7@hVbzS|GgvW!5_I22kqGWU$Z7y-y7&S1iwpcXkNJgRiM+m(csK6Zf^1ETY0Npt_q36ffZ;&939^-{g^886TvWvQd{g*#EAdw6CZ;zG)Vv@qL%O2uZlCyN1d1Li4e)5uJqyBj!B+x-i>jra3fjV>G*aoo6am`eUY*mL8Buovbv2^+rL#S`kGqxD{U#f3<839a%zs(gmrp9^h85py+x0&AS$)e#~VHC!$KgK^9T8Hh^kToF3=Wa!5&!Ed&83_|N_EZD01nYE*D*VPl7GRi6ye=0aHc}rI{ljhl(#r1TK^c2_qbdC#u)SJK+I^k#2l5}Sh(0Jo+n%N7hS3Yj9DWP~HpuTU-aGO7*h<nTmU<fg6E4V)&+4M|!#uCE@n7-$3f;b}L8!lT=Pas&`TP4y-qgMZBd38FrQL9I$m8WpAI>MpcG_uKqn~zr6u}_EqTSMpaL4wBT2-rCi1hDq)3hGj1##Mff=_q~A)T2642=~@GPpof@ZvNa)#HB-twtL&Q>K2}P$}ViGrihi%Slm{i=59_W0SSkPjE$>yvVNx<XH)5S0j5O4^bdJFl@>0m!mtnl7ysX2Bld5m*S-<H-gsib=&l4wt=zD?r=|+*d|KXJ_5Td`1gODKBt+VfvGhK`!@}7<e56I`;75`vp8Y?P*c0a#IU2=uS;JR5})P6P4C*e{xrY=vjQ*8Q#MpTD1m)(7)gv`ViO~RxmSmr{C4pDXMHjq#J)ztel-ddL??r@KxVc(uO!W+v3^PpYw5j8w**jAXCx}PnN4b@7?X!uJ$zF(ieRGYu%TY1xVi$MEf$#_xZSvF$_fCMt5j!RLC^dbF(Ke4I#lRpAqu~aIwIcqS8S8f%Dq(}+|2R)^W^=Q$enJkivLC{4K7%}t%VK{tp1=xgu#nIVPWeztpUKhEB`_zLLq><+uSPR!m4<cBj(Yaau^L*k1-6of^>vbz-~fW>3$eA7my&TP{_Oy{l4EZq65#rj}e;lLc)u)Vnu4`=-xWwT21r)kOD|NiAH~zD?C!P`a`0q{{*nwBE_Sw2m*i<ne7iSeFai*Y*Bk#0H-VWPEJHb&4l{sUeZjIPj#k^IdgL>?YEbWOad-w-e0-NG&2DfDuhR2qNKQ)*Yzlxg?a`f-cna!`!X?1I2VP36!-sgcVzPC5lsCY)?;OY6t4S4`b2C%8o?P!x4x2cVb&A39u?$&yH_>-TI~87oVG+eF!x8Q7YpEUnm~!9ywjk;qp_Qi^4NEkfHqg43LCqwZODbeM?x6#_2BCR#TElz8PZ}oqN83kQW94+L!vu4Ewc&3i;FpE)mP~}YIibNg}W>F2?FV5xi>r%lsfSf6Kqvub9Oz*s<0y}9uvvNb4krMm*BT47C!2}R;7(8Wf<C;_f0&T1T&TC2;B;NA|rIDjdq~9JGWov@)p3O&r(`|4aLOZ$e$#vt@Z6)KTjL*88hys=F0?9a%IF|hskf?cBGUxWz!1C$S-gsG~K^rF*c2MK`;h{0Hk8XWN3O8!q3Mr#*2MZ+vi9bTEHaAt)9~Q24};IuK`a7ri41etm6>&qcONc=ae9MsclzTfiS;t0nVzf_0E8((VUb0It&aEv$f)Uy*1FsRvC|4Nu-Nt0cwYP0O3uF0{K-zoiVgk+M3wN%{XEuKA8V7?jTT=njgV;AsgaTHyh=H0urJ_ki#_JWAHmD;xYgT*}dngK#Zx)l&^{=xg6ZLH|z#?<Q1Vy+=u&{XSSeE`Xr~74YfPvB<I5tWP+2;omtp--#lhT;ty-KaumtIeG&qvOAn+2LC7h(#5^wkQj>6-AnQmqOUo`}h^v|x64T{DEKhmIbHOpKH2dHD3R!)Ibs!`XjnxQB$P9ZnnJ50LAfYW77Rrn;kBp2T+H6vuTkcs`2C^eLx*-Q+Y^Wt7`)8x2tOEHj(N4byzgj05G+F3P4<-i%aFwrs<rsV-FOyMCq_&}0x>*9MtS_HwKXYO5x-%d5MIahDp#=<?G2NUG2+>JUkt_FCI@eUqp7-UXd(}Y0CaF81W5N59Q!&REsHixH#szsqM=+u%y?YvsX$<=Dj}ccPOBst73rPc{X9FJmd6waaNW8FKB1<t@J;ILr;an|##zifb*X2GDB@$R*Bgi?cj$ny9hN5)AuOKJ14q|Fq8OC;6X69~S#|sh6MMv8>8mitzEVtQ^96>`qm-f^K&UPpm#~sm9k_-5O#jQxA3QB$j*so`dM5~^H*8XVbEvfrl3(O35DK*i$rI{r(4)(vW&mWMXV!Uv0)v^V5EL%g)qSbTqkrhR$GmxRn;KT++2K!j;0s4nOquU~FXdB%m@2O6)yN#=Nll1odhZKt|*@Uo5D9}VAaJpKYF{EF0lAeQZ_HimFTE*+iTMQBM;t`yzo^wE88!at0=naEZX{s3suJ`UL%|#PU5wWtB%P;<dRg4#E%lne#yUfu#rS5un;XJ08I*W?ec(oMsh&%YTf<D>}6XBT0Q_MAYtE`qWg4TWdS&LHVGY;RY-SPeMOz{_lMTW78oH2V&JOR>fmVfg=wx7aacts>Yf)h|=x)nZ3CH6kDliPvvyF65GHf3CVK%r|b%8V6|UbzF({6kDJFoJndPQg5qhM9M(%F{V5x@L^t3~zLVm<9`}lg%9MJGRtpqnPY7e-2H_IMPaq$31x$=UBNn4xZMwD1$Okyw{b2661bHvbF%T7DdZOVt@aUzDQMY7eSMpL0;*0WfpwE1}Jitz<k&giligoh}6_%7k!>rL7+<z>RG;AQm%755NSs%@QlXcV#!3g@P{D;hb`&|3eaq_>9uL4fQ$bn#-$p-In1)_rN3CT*{Wrpg%f@P&vBIfdcJw*p%Z0<+7{;49O=oN!p|0-i8rvb3_ai_<&JGUvC`~d$=DfPpXZi2oCHfnk^D~o+?A3}$i(!^6e+bPGnWF-RDi}+kz-0ad+n6wMRmxG1m9<2Dj=4z=MQ;$W?D|e9lv#bY`hO7%KdQoN4r|mHl#1-Ck)!Jj-}AoW`HK-35!v*LiQAjf;%juyNw>o3f$JK^f1_B-w7H%2R%ih!PlrBIh&LZ^EO-XJ6j|&n2%aecJX&o2jCzB;gjOaQs{Xy4xfywPN22bU)oA_F`9|WK<U-iV76830);mX&({?V|08Z<PjS+?>kv1P4eIz-DM1U@Xde{A!0KC4f+_pt)pNVL%0m}#PYxuo=o)PVF?!D(cT~KmBBd|86EBVXmQ^7IDlL>k{#0WPUA<2URKWI@Ewo~(f(Ltjy~y;BAO8>zjNj+x;twK(;-esrV!5b|F3qf+6UfP-b0#SF-aY+FH5VvmWn%xFQ}j3B_O#$_U%$t@>e&~>c}iumkZ|w#RjA^$f^^2TNu0;I{9v350H85#D;39`)*jiW;Lb=4pJXo9_Y(!LPc$6v;EB@zec<J*$mF3n5bvJw)Hk6$r*`*^voI_6%R#H`^-(I2P2b%C+yxyv8dpLRY9dB8v|qt(jxHi^Wmy#8R1Uf6%F5m!rIY+t2E9*+4q*1B6UnoT8|nE$)Hcx(e0KCE^(~4PXnaGk!EIh(r^4XhBvvg%hERN>P&D&fD&&=|vK&@w!aY9HLLAkz{a)&-svpH^OU0WrpjFK~f%O5?F<%o}|D96Nh%pzTX|jrl!XVOU8}!i%5l!}eUBtkdGu%GXF$`iU4mZl_U<86b{Sni@@rHw?KFLt=W1~BQ{sTIYIGKVSkTi`F5{rW67Pamlm`;r27XKN4V!#v!yB)itDI1cLxL^uNRhD5hd|ze3dH``x3%h$Q4bUtvucO-#etkOX5uKQa)g`F*vB(zOka{Jb#=TFI#jh}($K6MQF?64d!F((v=Gx$=E6Q=(CbxY2<U$=Bp>7KCN!Uv}lXwm{n(tvvQS%WIFbT~C|Fn=~wNh@Nbz|O4DU|UEGPMzqf;KVa2I)a~9<<jf+PjW|xd`Nl40o8oEt7}T#d^ob%d_T{1Jh*kA%_I|@PdwmUg+o|L7{s%VBJm$6@l#uiKVV<TJEiOEbqHGCAm^)8N3FY;b>`;62P3Nqblu{L*t1twi-{%E2yE|V*DA)5a7%bf^FCih;)EYj5ZEFr%gZP?NX}sy>1;yZ@1u&_2N=&ri+f#dktkn!Cgu^vc2^a;x@BpYic1}B?H+wC%0V}fn=C@M`g1CS-qcJ?U|nV5lW9%bi(l4(*7}FXGgv91EDw#5k1G<naFRF*#3=MAXAC+C}d8t*{xb_C@Ua>Stj~jUFziVAax3K7dgt;3L$i0@Y;(EIYOsbX+2#MEAPm9078mBtC(11(m;gCKIV_RqV11=f}fu+j11xEWRK-vTUr~E+K@_TC?FC0qA;oqIha-R;{{Yj{n4&uC;15zXRlTWWkPmnfWux(c<Q#om8|J*azyN#u-Kx1q?Jt8W<v4`58<7@0$P6sGEGnn3>M+45XX;bSc5gh6T9JJPT#WH#$w85fieLi@(FLWoatT#*=z(ltHcX1<p{_=kjCf^VPCHY!lyD>YBsmq)+}bm>5bOG34knLy&qD{ro<`F%LJi5=jLQ@ildLi=uWm_7@=i3#pHU+fp2akHz(yU`gqqd#fgoJ1lA|C{qnHBN_;<S**V_&U$6;)Rb>hZN|h`<`OwhH{23b@>b}>669~JB>sbjkxA+PoKR1D$g8=V^&|`Mwn{;Xm;zJ3oX{7+rrBO1ZxF^xRM53|=>f`eWsz7>Hq9mMyiv8QU=G_R8--R4FNHYuo!LgJVaiamAotkThjqmHT-}3#*n)<|sdKpuIzLd<~ouW7|XC)>HEW8ZJ#OzK&ZbJ+$wT%K+&x3a5E(ni5-`r$5pde)?WNQ7`Q7zI*soMfuz{A!Bm37$?H1{=TpUYa7DvCQm?8stSvyzO`ebNNmL--Z^<66!AJ84Ad^4E-pbH!xx3R^5bCk`FZbU(!el~0ne_y2qx!S%q;f>3ajaeQIy1V9+BvBLZj(%mwN6A&hshR~~El(tB+V9axU$oR4bKK!aTi8BK4rST$48Ys??%v8RMtlFN6RBil2Zt<`j@{AH`IU;0aj|dT=Kzw#BbrIp{<8ZDy8x9?UT~v*PQp$Hy>-P$<3B9JiLSPnWMDTaAd5?5~4%jAeSN$3Yb-G?g6p)NVJhJ3UfO^rA+?g?+&#l$g_aga-y2OcsO6A^9s|qSpm+G9peJh~d-cPDgnrc~qcpg$$&G6NS*4i+f1HvCow-lBgj5I+3A4-@Pxie~hrsoh;^LxV_mwomSxI5+}D6j~fO48$$y<5O$ZS8aj-rtOiEh;|tXa?%SN6N@*6^&^w8cD)v+&o&!tF$I>Y-OQ0B1rgkGylBdOUD7BgI3fw3xrV=MFm*FcSc$J&c6kCOJNeO>!6N14`BNL^Y$f2DX=~P68CrO)ef)BHG8AL1;ZtWJb^09I&Qk-`{~Sv$J0TPGIvy*Ha6LNPt71S2hAoI&711zmbn?iqzVxXBzx^Mda7PlbZq<QofFzlzwWdY`9m2*Lp`|VqBy^4A5N|&d4e8+A0~`Cy{%V~x4hahXfNAd=+Q5eDFZz0Ua=y442PX0Xv|$h?^^mML}>g40^+4b4^qn@$|G00OnzEb%6W~DBqS=&y6X?EoJGXjpFUc4yvNT6Vg|K|3TRhi`wao;sPTD^DT7k;bZ(Z-GnD|HQLEANTx@j9g|^b{XnBzS!V@YpI5J`1_BX?=$}C#q|4woNG%^1=u_KIIp1J2<=LFp!QdzEuY2bL!)EDY4xBv(3fhDqr=Uk9XL@=2;6rd(->RH&%_k!KsodnN31Chc#($4}#RMvt7H~h>WiA14RAGz|rLF}cdXgf^SZn)MqZDA!viEBB5*|0A;9U1{QpUY9rqy#A}3d$@7-rlxY`L|`}eiQ`_bj!0G60Q$Bh0@B?Fo}7+Y2_?KP%+M8t;Xyhy14<F7rWD?Mu&mg+ZS4s?F5mpU7`pn=#^L*C?vwrbIuk`xIu|=tja4pq{*;&(|7eQvIkQQ#Hncg!Ax+?4g}!#wBfG5$kP&uvfHu*n7!~P;-zjG%JtMMPi#P|WQMjUo)_e%-t;pue?FB+w2fY9MuKw{kN`Nzmcs@_!fd!?u90aH=+%4ocg^zzODVE|Dpd*_gq$zo6FsW<pDfN%gv9lQa>XE#59t^6nFt~T@>{0bFC_kqV1T}}B5xWp;ghtOhnxjb3WfXcmlp0#lvYZ=B}<umVmu#IITn>TrQT2#tV$JG!ZSFYJ=oE^2zt8ULWKL*sez}RR)R~3raI;2<Ptq)Jhn7cru9qW(d~kZ5ZOiAQIRF%l*H}^xJoQT6X|tz=3&voV}U7<j=YXE)_mFwzgcw|a(y?q47<IFl25R4a;a3I-Jj4#I5d!hRJy0+pHLnO+WC<KC12ebOdP+{z@oAnbKGABfD#B=;i*qEzZ^-{IggEl&LhmxIBE+8aN}d<)RQ=e)f73;4$}!~vp1YJisIy57kD<ZB|OJn8`@pr>aGA+J|um|FN}EHC#)E>3Y$I!Qa5X+E6;%0cXNKycmiC^Wq(%QTn2Y}S{68p^58a;e%0J9o|<4sZ;nB~qL55H4R{0&F=gxy+i!nQ!XmtXuC;gt#PZ#=nkOU{m55AMn8TP+^pm(@10FP0`uQ`^4k*;{w&1dQw+M46ucUHhG;2BPCMEnc3G5Ek5_D~UP`|*>83X!Ts)-_jba-HDaw1(lv%Xjhy-JvllDd;>Z^`dP=eHY5ysT8L;8-+^cuo3k=l$q~iBm2KjazY-CQ@{Ie%y`xUgi)6&)5Yf*Yo*Y^(itYT~blFAtZ-vau$NZXdsRust2a7t~e+@@1si_nC(orvjK}>*;upVd6p;%C<sVir`#P@(@7Cq3^$oyrf>iZ{fUnl&%tw7$N4+Ehr$Yohv6ia5NWW%LVC8qdst^t>6WlEkdm0TPZr@eMvT)C((3h*1)YcgKAeOf1KXpucVSU9{Lpnkkq1ZeiRA6{%s|D6AT__D{4AujPinYhGMhtN*w#mN=OVv1A7TnDTc7HHC_F8o_2KB%4G*wXV;FOHlGv5iPZ(S@<=Mgde)W)8SZsi~9E8sV!dSqf+HSYC+7Et6uG(}mLqaSl(T;q;ttgPw;7Xa87?L81+)SqF0QD-CC_z@R$-wEbm2&Mo799wVxrRT_6J0@LQ_hEiHb8bBYlxWI+#eXhHrqV?3m*e$pHYClzN8=>uK?Y3!&w$ly>#E?XoohTxx54%so;iJmDM7KAbx{-_as}BJz=hJN4P2zc7R4clDXg$8`EgD3xz$~RkC8y?Sv_BUqGA<tmy!A?W6*k9(KWNaI5jOy$tWnB}y9t>2O-PRv!xME9FB5qc+YX0PM$4E_rY6b=vghY2wr$ARtN-6MD<mWnN7?-gN4jLt0vob>>U#pI@i?7OCsDZv_z);p*5lDcerue><*l0ta>IS%oupHw-RAkn^uJy8WuAE#k}6@6zE0@VI0=w88M4j$Ho-JFMu?rD$R0fMYNsQ|Z1cIX4{s5~^&eR@@?L(Z?!m0T%zVJGR~)WC9%hvk`M5BTE^(K*@Oz4)^&nRJmiDtYjF`Spgar3<Nk?LPITb$`&D`gFGEX_(_2=JJ*0Z%HF$-ZxHba|9LEY@Gr3Uj%;=@e8W5dmY!SO)2|=7vyen|?IM>eDcnycx`T)-Mp)wD4Y!5X*qt`&Y+Ls3v<|7uk;rTuuISg(oV8;Pd%IE3RSHf*EU28Amnm9wPiqOxPMVyp36Vk9dnD##!l>t~FA<Qh7b^+OZN!NPB>iGD3C4zTR+@Q?53_=Q+($Bk++ul@k`k-NVoY;4YW6<u^q%6vMRJHGSlzEBv^9`xT*PHf+sAV&c6xS+?oN#`y;;M;+ng0$0RVt#Wx-akBLGadp2HpV;siA+Gf^zhS4hziKPl7#*%`}^fEOQa=dwoEEXSiN=;Hv*Ub$mFWxTCEX2pEC?B6W3R*%rtpVI+PxRxk<{jm`*(aC=Fnv%lkQDMU>GuMDA)u6<0PvBo!jD2sYq;{Khzb$)ym{MnJ{fhT%n_79d=2U?Hl_u*^WmyM*tQmZOF^rpBRZCrJ2TM0F)*u@WGe98mKa~w`MOfQyVoeDvv=hp+5nnaTf|XYNY_TqFzN?85v=79QSoHS*&Gsajn7cOHJ+rN4GqBtw*{#m+rd#Ob>O|<{Mj`q&Rf#ILsm6{9h2dv0sYjwEx@|L78XLAT_W_BWbOP9v!Se!NhdLuLXC9Dz39dWGP1L!ny)s4z@P$&K5>T_x7=;LXQv}rD#H@nac9@zVY20xB(MAACC?W?JglG(4nY}rOEpX?H(gb3?4hAeu1mBS8h>R>Tvm~h83@a+Q6;x;8VcQ+ki|OC!Fo-~;_42Z+Lj6w62Zk{#?Vvvl8{q6k-A!v76f2K3!H@+W8`_OAI9W&@3D6Ff$2zy5yV^#JgQD+bc-=m@@VQ%6l;_gr$E7+P*5-8vvI5|8AyGRvT%QUC<$g6wDTg{L|E#%T53)gd@K`)wiGm-JnbMFa5{Z1JFSqL9-UJB}K{svU1ZYkw_lB1cB>JAqmgF(kxFt~~i>!O7$geWPR$b3@;A;_wutE6@Yyy<o#Z0h2fcz}?v*<++nM}WKfIQdY?xzILV!p>vEIL{m=O<GONN6`@py%Qx=%oId`&{iZ-JDEfrMP_ZuxWI`Cg<Po;^>I{*6fl`lz+-VQMZ2OBSt48#B%qzx>XMsE0&FiX_@p(j_Zp!0OzpG5a-kEoLd_#Q00AjqTScRx9a^s)q5nnR@z&Z_cj&*OssDd<Irgb@G}Bo6);dwRiPq&74qSOpm^3}&0Y;!yL<qqL}8(`JJfZ=)?<t8K!HRo7spq>avT)6Sa&alFKu_0T7-IxSs5HB@DlO1y=Bi~b5DMs)z%~ayHUtr4l-V-QwP{fMoFsncObyJ0KenYa}Cnx95qu3JKS3F)^og(D(8!YXVThO-2v%0`K210<6`zqyC8CxP0D32U3}}p_1N5-+ol(ex4PQ1J2X*OQpXE3BBS=zq##%r6>7S$0@r*tkmCZgk_eiq7>S6JX5}g+0CTUCUGs*F%*3AnWJ`&au4(6(3~Ms!P&cu!TEH(%mbG#1JqmV52_*6>a>o?%=Kt{49RyPGq`jc<Ua{2^)l}Tt=b#*=Ou(rB^)_J$qVW;X=2OM&Z5bLB@@gx>7x!(QwY61KrFuC}#H_l{PS}}js+frr7p>){pTih3w-gq?Z|cKDsIgY*Z@hwZTkt2CoAYLdx?W(YH^nF4&j|*kkVNY7o!s5ebI!Dmf|A?yIO|hE6L<nS>vqaM??Qkj^(bK>YEeLqO<`?}D5&*}!uGjYJxD70k(`8!=&x2Bac)gDa>ie6{K{Be66MN5K$@~bF62ES4VD8_Jo`9;y@zI%po%}=qntG&>tm%H+FCH<&_F!KA(0z;C!q?m6)yE~)EgVh5rdQFK<TLb8!SCi2L8yfvpBy=oS_%1B+aa7y=6IT&O-fqdCoz;o!YxA3=Y2hcFo#$+ssW`7>BN3?a%cRA~Sa}lWvj}42q-I;aJ~CyEa0=am@ydfIyveHTED6a_nRg8D!055JWY0flamG-OX|&Q*j@x%qne=99ZEae_bY)T3m5n_<OOL^f3Gh2j|P^&thFrLw2zNUC*cUW|0ygayz!bN=V`C0UmFdY0T)E5;36x6!w(CC{yO4sh~*gD(XQOeiJk6T2?bMkTh$ex(1rvF?kd^&^iPqbqv_+SHPl6tO_41iT`|ck-->?Vl9a@uoTuduuUZ4ir;|rd6wwV@#S(NV+x`^S?U>FnZ62<xvcO~tzUSpk{JU#>Gndb#~HCDG)NLiQu}<9qHg6f!V$D4tF7>xdmig^=Ryp%_X4n>-H;>?<WsWaLL5s#pbcUz<8Dd<c!q;XTEt^SWD|!P{EVp#t`f#OsTny)2p>*~y{5lj-km(wYDfRjUISz-IJB+ZB4-S5N&h~dkOJ%fANo@yEU?+8cnIW75}L%=R@9c5ibi9&;b21xl#V*Jl2G&mI-roLA%F8%Z$@W9_FEUVg79C;B^sY)Ca=`s8NNkz<ZA#l{USEx3mHzei3bF9cU6Q5kOmN`Kh&7RN7IlQGY~+5W3I;mx;3r>BV6Ix;VT~>iB5Irc!*b$AgXPAEgJKrqJgez3EDHbdNLYU6R8k_ESn2R`mxB$w0ATi=J8{yd;xRXTL$Q31DVM>|8b)5GR1gPxR8o`&$zxH4pT-Y{pzHxzXA!h?7+Y!)eI44{Vz25?Go?^6cs6D&G68HXJ=pdDil{TZt{##<o6PVv@aP7psMnnDrDJ)fQI1Gu(LMh#CyIVL=7UUJ#(N+t1RZ{t863`TQyD5H^f3ntf#uK-v$I|QM?3EA$BAl!Na5XM2$!*YQQH$wtPxl{DzXmIc$0m>=uNlv`!IE55j7fi4%)`UUW}{O6xu}2w4^(!Vxn=9gVgecMJN(DsUyPj!JL~GrDn`R~T26a~q*x2Wh)LEEpuqhxJnu|4BPGIjhpBaUqXisz?hvHb-M+OJHjdBaG%U2Wmov4q{Of<IAqfAQ3<W>>yVd((a89U)2`U#e<YFYf><nC`S^L^aNVHz*n%PIDlLQS8d67^}F{4udPR3Z>mNOsKgXuLmye528^aO?AM{>e_Pr~@A-mVO|wK1t<qUjJNhyEVw#=)&>SRGBS}VO!*J`mR~Y7oICu{mK07dj$V_p-UyO5*5E$mhS81U-aQx%4$oY_D;to^_x*IetA8u&dv20k@Rp*iwVM8q^SnGvUcK$Ww0s}3Yq#YLqi?;ZqR;-$+D;;DQ{6{{>C&O87zE>)U>QxJnJk^M`NT<RZ+@zRjL+sy?-lF1we&XI=_8djR#^vFQ+(h{w2N>8y105KCMXj7HL_8RRG`6^uoLAQ<bq3kkl(It&|1CR;f*Jl1azjz|S=i8j41UiL$@0DrhY}wb7He+>u}+i(!<VOGJ-Ea22K<0|jn&x+%9jkN+o8~*INCB%Jr?;Iz$RaS=5-(+h!fO^aiQ!&U*`!~2&;hTB69193I}TCcNBwo{HA4(So3xca*`*v1DSivEDK4k?AP(&ywO&FU$_^vRqom{hy+Ad11zpV5`CSwO8a*!bpcBQFbFyw#sFjZ3H4!8x;hm!aC?`S(65IP8sLm!o5I>o4_XVVBGWS6Lnqj}^xp@hK<4Lj<3DU}tY`3fD_$>~lko(KaNl;s$9gg*9+lTZi?}{LO?}v`KPvZc0Q0aoVKu=Dx5L=T4?sbnwYjMpF_UqvRtf<epJwI)9x#*$8@8j`CP>i5(E=^S2)$+6DbQ9~Qqz+q3<WoD0Xf#vgi_F8jh@%aqt1>T>-g3F-Uz9*gqUxITtx*JULnVlr2yhk>~iI_21j1w&`&(I;F^B){MjLvdyqGjmoK)HzmZzFKa06Tj=eZAQzDwFJwz%`jpei8qf2N^lSc=iCKXU#oe7!)T{U!qeQf{q&!(EV-dXFW{EyRHFfn2^>6ih`@Sn`q*<96lAflL}FR!YeclSP-ml(|6c^s9Z5qFr?o;2Mtm3^bg!x}~<rFx()#Z}HcF%u_6)DfKie*v=8X*Mnb0lqfSh)5$9pA=@3qlxDXZHmvi6R$-H>W{Bwq(1@jQsi`#s-o!4*qE#n3irPbeQy(j$fYq=Ayh?G(PVJiYEV_MKSFz8R-8kVM>R9#3-Oj;=Lgv$JYp^?$VWjJ;qgHJU4KT;!*(%cO`;ez%rX0hIW0Y~Q_UVCZyZX!+eY?3TJJBcYSGdX8f+_>0YU7xVcN|&0Yu2QM&UB#syP2dG)`g0D-_oAKUwr7F44n?yabg;<;?q_GSO`nEX_)TgoD`6U#?(WLDGf!+rNKn47Tu;5T{N+ysRNiVfqCce0>2P!Pj9+LkCIL#>SQy2w{%fvEl^p-J;=tN4xn+*F$j(21+~)*^{Onlmh-T<t{cHQ3Umbh$Jw*XibD)2$0iK%?F)kSA+cczD@`9<P122pwV1!PB+zH<Ep{$mirt<{ccnZR?q5&lfohxp)gfUBeT9{&)CL+G{_`0cg|;s<Di-M4mf=?^y&R6V3IL!fWBtl3$oz&c=~@ZhTsFG+%*X1b78yZeo%1em?!(ZIu)BTcQ&HvuWX~tfnCJMVSPJyvGduvCyw%cqz7gio!uN0E+aCt#BLgsL^b>5tqYdUgmLG3YWreao-^QkpZfAmXn%kXMC<aP_8GzPR8+nU{1yQg8+uGmM*)0vW(V?&Ked9X%Rv>wxo9SFr<BI(6XqOqTz6bLt*HmVBD7C1#qAv6K14t0e$IMl9|}j1BqRG{*dol}@ku!T*3l*AM-`i+Mdke6hE0L#%Gr>>A)5NYHsYx-M1QQGaYLq3qpxJlhj3hN9I+zyVAU9W!<$f{VraFXzY}B55Z7>X<ec-wO223SEpLivh@T;&WZqFhHt}KQ0v_iDnw}*Wb8j%jyEzn<tsGH$EkX@{*n)oqZk-Q3z#)nGR~im#$~ORqW!I}_Hv3wnSO4lxqmO!q$Fqi`+p+FcalCxmrrSzqTX>Y1Hq#CJ{{1$+`C!#)Tw%CUo=9?6N3A}}Z{=gf*@ckpN2XRB>>Wbt^AW<s!XIqJ(<)0Y6=$I#{^Ioez#^37tISGxjopWb7D)rT8&2(;FSy==1j{Gf<lnJ&@<zqN4*I%|*Ia7^FQ$6v=_WbzI19pjH@n5i4u{98{1@rv^z0}u85FmIFY(#@TIf2umFk9Ey{%FCRaSUw-t*NQh$wxv>a9M;hX>3gZ2zAA`PRU{n6n~y+lJfI1~kcUGMAXQusG)3{QugGjz$>hlemc2$>HkqNisfPnJSRT3A*?9mMfl-gqq#zEDZF*KPCFDM(F;l(>#L*Un+NRQI>+)xEO<<%D!xC)jnY*;TSF)5KUUN(;1qI08gxKpY4M=xOor~`2CLTgq6ZmfZvXEHBITTG7}b=9Mus%PM!qE^vxl^XzF*5qAE(Y7`NQAS@k9ZmzJBHJWmJ7?3^XQ@T7`st<e+uC$8`Ymd9&gT-JVEMZjUX!cNjLLE}s*3F0Qq(7KjC0jZflim6I<R{z+~HG5!(<7l$homYq>6YpMasz8_vwKXts{+RDEUz!eOmF<EZpzI)!y0j1+IiC!#2}sA4^v8%QIBQj_Bg}?pdC(wc;d9oX(l`nFP&2?vfY;cfw)g>B5@J8QjNxmX4?d~vCr*wR8W0y;*aZ={fwr7+>~{^F?-&nm1F|>==bY?uTG8n*ATLENtJNR$-{A(h>qJkbd(VNG8V0H1t_-@W%+r$VE;Z;v2kI-J>&hDZ9Q7F?Ju-JxQ7XZQcb)S|yoD;9Vwl63#%@$>gEip}Ab~rx!<=CBIFw|R167#UdXM3_%BINOKNEIahwX)Dq}WaXWFZ4F<A7MH^VEm0MEXvHIhZeI8shZBJIG*-Wzb8n{6&J{yfhg9-UyYK2D+?Efm-0tn3*p=r=~U~LiRJnvOB02qVZ^oW6+2*dCvR*As;l`{Pj&<>{*?G*)8)S98Z-+@&-8%Y28?v;vtLz04S8nu`EO|LBJHwaihK2AXO1wsB@wO(ROoJAj#GJ7y2OuTO{<XSZll==Ld2-*8>)1rdl{Z(1wvq3g!1|+_LmM0TSl(nXb&!)Y*r`2J0hm%TLQlluyM!i|WjoKsWT{m!Kd<Y$zc_J?!A8PDtD%MtEu^NlFPHt*{JS#~9o{;FMU&0WQgkvVVnQphMoEqBLOFW#6!spjc1Uo@2q%o?XQLU;>Tj?5uH}-tfK$vE+rvagGN_Rl_Xl!=G8eOPQ715PA$7lL6oFxC^Qpok=0G<a!aI<7G+9ny_P~35C#sO-ne>)0v#TUIj=Mji}({*h!TI^z=Ia7=nblvz@~KYn{n|wB>AMvE^m>gR6Cc>Uwytd@t*wml-p%0`1H2BQ#XMtWFm*sHLRQW^%RF37KJpt9ac%#XO*b$2cL4NWGSS%HrD!50@{g*|9wW&4l4DL2h>9b*i5BvIekV5Eosl%Onv|J_RVhtBnD<>pf1H0Ndz00>sbAMu;o!9CetZbX-WWOzKb=gH>`cVTGGf>j{0=Hq|-4cf&%rS$g1P$DB(AqME@SuESVG#uK<Tri8o-I{!bk_@AD@8Fvvijk~E7j!BY)-hOWZ5%BgX5<oOqHo>|RW4CG;$$Bo*iev`=Qxt8tVRKMWUfJSQLh|oU&lJ2&8OEXVVT$SD-~Po`^;FI$UFM{`<>J7>`$UwviQdJbIRlC`iV64%3_m{I!GX19;s2Y+e-ptxOZ59iT8X`tq*`JIa&GmT2<o^Dl3fOVS7MB?`BcKTMVcA!#KAijcaTrn%#CM)?&vMaG;Sxfbb{qheE1pd4dS?h!Uv|B&75qZ>EKY0jnP*jsv<+gE-L{qj_k3t0ny!BQ$LX1Z#DCK8EN^LdwRYSt3!F0=zd21hlCw;wp2$D_9k>$jl$9?tFmXM{jyWr#hl8C#zOVO<CQde3dLY`4@%Qj9UBXlgCZLH9048oO~!?ta!4;PBtB}boFXv{Gq!&$sbt-x)g;~xZy&${539^s5`r{2RX>FgF_~@qH#KNES<)G=)_poHE;Tv$7!=x$Nx=fH$7xuS)%HTeJv<dpZ&krlp9D}*%52#>I{2AsIVXCthpGKj+{37!No<gs;aL3xvV#Ej*q|gh8_c#*@bJoKeJCLz%7Kt9t_MjDx)LsteS`*f&2X@QF=HHk@o517<iue$idr}`Tz4mc!%$Az6#jC@ldFXV=I@_DdAw%Y_<AW~;_P6I`?umWw^VPWE(kwsx;;8TgxZqJAs1L--d*@~W{f3(CTORZU$5fU<K|wWO>u@@g7EKnD>x8`VeEa#*JuF58CBsrfQh)-apE4^yGvXv-4FJ<J6MZv-#V|XJH!$2=|?WyDT#5^`1=J6!5nznLGSPtJ8;>1b8eMZ{FD4KpP`H(i@`^rRGVmsNO^z|99GU-$aOjHf{}Y!vl6f8rueJD56k&*8v%0lL}Efi9j%K%I&H*Qz+Acz*MIT2VF6MA;NgvpfYG3U)&tHVXkJg964b}PHiQhVHnR`|q2N=o5$k#Q{S_bm*NBCKQ0k4NI3WLCny|-SvD|0TyA@>sQ5s#9Vq?C>Z+S=Ib|m3C!giEiHzQj)E&Kf(Jsp^fNyJa(JzhC$)88VZP)Fw}TECE-42NB9QITrS`KXs__Sj|2BJBMYK%heuQu(hsWKk{?)MG#;eM${}SS1z%(v2}Bz-H{uj}Rvhg<fsyGme0tn4sO00ppCfE`*7Ho7-}2RR@Y_%yi1lI>1zI3(Eh45xXFC<vz}cU5$tln3<kq%9=qS8Od|KDgF6rH2@VL-mF-R<rN#;(V8Z#-~YF->6aeuGt;~wk<fPX83M*MYTuklK;~E;guK<QMtTB2;q;CLwV+)6kjoE}ZXbDAuIR4!fiOO}`%b~~To(t8=FNrISw=HeVv^8^_&#ktLvQBNX*dv4qS`l1a{!Gw++=sIgr$03s`b9NIG)$CC~Wrat_Kiekr<X#lo$2x`QD4IyzoTwDAfxEkq-=r@KNI4XstTBAX_A29iO5D2p(23tZ)H^{;g_Fs`GUE>3fb?;-&W0bQR2Q>_iFk3B8{Hk_d&LuYRCpgt2j^U|s}5qj?pw*We93<T48pfmUo0hk#PlHIxXiig-&Zo6ZR6qycz|t+jn=7F{eoTK(ViSFSdFBB`~jfYPTKEtBUHbEaI!PkGie5zDuwy7|?{QcKE8*Nd^$L5Ne_>RpgU<FnZopuxr!UUtzO=;|*EgEKb#Q&Q6$a&7A*)}aDga?IRGPY!7_bl5V@e5=@!q4Wz_k&)$iI+CMd!Z83ikRb5aPE(d{dP>7wJU#gX$_k2ON)>MD+%HwORwDZcrE8%~uByj!`rs7ziU{wTH#<Fwgb(Ole@+r>)L(adMW#@d-iX`yTmDtY#5|(yY*UEW{-I3v;}Q=(_dd?_orBxvt#1n0r$7vQw7YI^+OTJ*x0<PE-7G|LB{oA|FbLn_UVMBV;_(dE@RdwGe6Jj@y`v<L|5Jih*NBj3(dK<SmnEJ%nPxQg(LimiJ+2IztmJLpMRMrZh}SXyBycQBoOCnh9Nm%l8HDB=M7m@x)2VP<0C$A)B4iaR+UbCA-SZnRGQ+npi_4i{bu3>Hy($#x;W(rvD!WL8xB!b=&c0@7_^@V1`;Tj-N?1Od-UZtXLkkLrwc9gAwwcaGV$^sb?{J794*pPc{miX|N7qc@z98enB7D!i<X*{vMWBn8g*OsbF_w4oN~9X?l`^8c&hSx~cp(4*$TKOY3$CVL?A3v1*x_=TfBau!OUz&;-@M@UY`7C7WG7so4>0(449r+V^UqPZ2!kgi0ATrVDj10ncc>eC4wy_l%OGGZrXQg$EWw`7VYSCmAVRE!mEEg|MUbdJ4R3G#|6$b?!VGF^a<P?f-eBoRYDhD;2g5rzoW)^W3i^v^V{3f)DECToijd+qE$AIH+@@sO4NoIL8)2kkak@ZJrui`GJ)#JR+7yTs^XFq%ho>_9;ZeKYq+rTfXfgbH6FK&#$a?Vqg#TXR_wsE0nwYfWw7=n;<w-$V&0#NG-BMVCH3N6S0Y+e~Y<aCSj#$$JGBLTuPhVeCqRU6B+_2(OB3ee$?kWSgEutUF$6nS#(X4}JrIeAdyf^KA#oPdcXnG>g5hET?)Yj5wv72?B%PEiFa?6Rn!p`C3sn+rd4JLTFOSUuaSuY>7&;w?0a!v)EV+Kp>W$=QDs|U+`;e}eW>+Ni8SK24TttLmPUO$N>Fa<dJl;<*M0<+th6#9=1S?*gbQBd5lagsw+G>VwZcVzw0$!O2#uDcZ?TGb-<NTvADdPd>%E)2Q42tDA2u7@Rtm1rTK0Z<#&uq=du6YyLX4~K@DDuYm9OSWXLRLyD~*AGI5betblizAA4$>Uu7JYHA4my&N;y?%gFWuGXf%=Fo9xa<-E1r4zSzni*|KWa0scTuFmvD~RLNNO*m4_pG2Rk2TCy$FxrT;>{_`0mM3#%~EuTXRKWBEs2|x`l_QBInvenec&m8yJ)1@l=Y?FIAc=x=4%kMFD&HnRYo03Io*yEbhwq!irPnblsU5D>yCeeRyWSKG%*WpLOp(*>5r$5Ahg{6h!DH1}$S{L%wblCU1iCT(iivCW*yE0J$phHCT);jWt*IL~?*RzSHF9LsSEzCY1ON1`(oNNhqv^HW^!}u-Oa!QmRI*K|MA1?GEFdFqzKD)WCCsZO=(13_4XTVYs!Cy6keKNWkU+PYQ7o)k_;wH%Io39r_W96Ea%rleeKNYcs0lfL(VjbbchDYG;rgCsmmq1aV6Sd4p`Em8Y0NWmXM*%<mxBS?)v_|4)=_qC)3FjNS%wT(R~GG8W^gm+N_rZ0(mMrcGGlCd{bR>$IRZ7@wsodrL(q;0i$828ni+_PG1^1*~7m=Mvp+XbZjt^h6=tQ2if7#_X3Rz-jg{qd8bx`w;Z!=!_Z$(?g&#I!jKE8;jHWq6m}!1<t*BjbVf2ELuUM{k%qZ0KMa>PQ)$z<6Xw9ksZ){)h>wfi#rVvAJ}Wp>-J(7I>>YEd1P1KJwId?_$i^#tlM7=o2?rw@0hh_R6wB>;y>166lg@=V*H5!&+5KVqBn^jHah_K!Ei`rH4XP`vLdD9J~3z$X}BjEIaAjtEa*`H{SyQwY>Lnc3*KQHLd9JDLG*?1VB*&X_GvN$sSVNvPVB1!p$wsuPgsI|pAZ7v$`Eb8V5xs+3o0wu-sc6ss~Uo!`Trf@<AlUkvJ5~vYdEGYgdZQhq|c&2lCA3503W_RcnC~Af(TlR0v|C*Gch%~>lV=o^)*|3aMUFS1Zt$w+0|sMI6G2wSQ0!SKU)gr;vm48H;&h?=mQ~4{0Y3LdP&IxA&5AR4-O}^C7Y9037B}oX4LN8F71H}jr#SMMS*?PZki0tLJhoE#5B3D4&lv8@f$){wYiR!+SJ^6u#HG;l3uH}>~o~qP%csv6N2}qP8K|I=WTy$ynF{9?4=TQxZ$N39{Zj8_DV)2(#v@$iJidV!K|8}2?Ir!K*vRP_A~q>?Y(fa7ZUqnV;ynq*aPk0w{t8Xr*FhQ#J<1E442R{gW_h1IVo>bOH@{4m|6!Atw0CTxjGtp&_l8Noi<0<T^o2ep1mBWd$6f-4rUvObvwQ;;ZcxYHt#^2l+o(Z!(*sBdfY&2%vcH_HPN$k%UPm#67O}Y#@rBP@L;pJ(5)$fPmo^}_he2(Xh1_PA&;yk$|^j>=P@F%M-4M0AOeuuSaePFEKT$?&4K~m;ruts<h2iJgdy>EBzjmH2D=gxJFEx1x?-Z_1Tz$1Rb-VEq)BMBC@GSALeZC+lbZ&Ube1HpTxJ5UxptW!O?d*N);uAB^m}RFd(~?-7Docl!Hh+U8u1vqW{k(ITV9orbnl)fNq?23j*jx_)mQe?K;+K6P@tS;;TzWrP;og6$5_+vGlhAjyEch$w7e`d)14HS3#>2E+2RdCHWVLFGsOI1K=?WY1*JmaiVw+fkp|fNop_asVSF|TuvzwbK=PR7_CbMvAf)BErIp84%#@E1f{PW&VDh~kG&m&x;EqOpCe4(usuc=mJ`qhC@D@2@^s3HT@Xdo`Z7{`u@*~Go26f17^gd@VyoC504il+ZF})z5AS)z3#%4<73RD9fM0Rqp9lSn?=;w(yZx_ZTn?P*2+!Oh#;*oMvFW`b5ysBSK<<On42-EMI@u6Eayhyl*ny&HsuSmc1CvSL~;SgIDN@>4(r2RZ*Qm#)1mU-D{ot07Ysz1o3#5AtDrEqL~KV4i|t`l+~D(8i@>MMszvM9;9thP}mC-1gH#z&8|Q<o3UvWMBC!kMxp{6~4^0JNbv02`*EDA})w0vKGeAPR(McuUmoCP=Xp6tcFM6^G3GEaYYE`HeVxV(S<ahq$l;#W)CU1j@voZ)a`-dpew?2?CDB&rt%(5I;nMM#kaMj5=_)M-o?2-;<Y}oBn&JMGK-m<8domBQ(AS7S0#I*afPbyl%a-<$T$v5_(FvRNDmb6xvxY4T(Ppf<6z+l8F-02UfO~O=ZazoE^SPln8nWu{iwDL?a^_JDUo%1Kery#LpX|ly$z^sI*d1sFW$y7gUn&S7+*0DTISVgcXGkj6IN_-Uh?<{!qJSpq_JS<m2J$<|-(Z^A3*7potLBpqFtxH$Be_g9iOpk)OjQEKT{mKP*s2-zSqiea+8Np$DMH*pP&IV!<X^haiE`g0`;ho((LJt+EwJLM_7-NOw06b?FHf^>*r&IV;viE1}I9(G)S#)naYU%H^rCqsZGP-et4NNtX?6h*6Vt-zLXaR`;C)$rNL+`C}MvJFgv3bBiIY{E!68JS5XPNjjnL^!2w5jWUoh*=?EwIndAC04K^o@H^^AWy@8DQGX%`QGjhy?$W!E8Bg``Y2ld~wv$PTD!meoP=~|EJe{B&ZWIw5h(2)3)B?cT2Bk1yg{Prdf_H2bJQF<(^A*!pGrPwbSV@kOK-^!*i?Z(P7>{C-s<1H{$j7ps^+*@FT_x`$MfZb9lk%b!^5?D5o{!TUm(^8iVx2j-2Oq6JEKA9C6lc%G%2D4M)9azQhpsC2@7GhX2Tn=oas3;_I@Sa6BBO*c;#*-YiJFpd7a<zHxB&<B!QAnT<SP8L215oPr1|9<T7f@ifj02+|Ias}!CEjqRO)W1-W=-L+hi!j;9T7V#dYgwFBNsDjI9j|449$Z20kb|u6~}E=>Y*O(A~{E-!!5MB5vRd$@^R`BhZ*s60HjSc}nkE+VB#z+Td6>dvEybt?T(0_nl+U3^*PlHoNFFlg1dG`LqkgawHRGK5~sK%h=Nx>x0))zoGsuy-zKbqfUF@?xjh1<!16^{$1hXVFNpv=2hQH8p3P8V1mAP2c|exyc*%{upm#s*b${LInOLB=$ji6W2dG~Ld^Dzx8i({ZISms{4w?|asjc6^7F8Y$Qdb@UD!tv<9H~^JRJND?KmIcQ3K8r<gSeusk{8Etu1-L(}Dczzj9p@p+JZlGMHbVhU~dD2d%%Ad6~`MCIyM?`3_Q&n|6+ryO}ut;tD1S&n(5dvu6SyzT~B+nLfWD3-~8vUEQ7M80@k^`G{wnBD=Jy4kE;xHueY}Avg+!95<O{sVb!dhbDzaRd)4b#U6lo>Wf4>fp|8)&~d~rAPNB>|4I#zWP3RfB2nz*e?6ub;ia^hbYbUUnL^>(DI9Le6M&hg&H5K!S(TCb_VqsAka77F39jlPQZsM^?PCK8!=V+K(;~So`!vvcKFEYVtRz}e&fGl?MyPk=SY7e+RPG{lKgt`=L)JMkE7r&XgK&>1Ef&k&9!~i644@2QpHo|G8w#u2*qLu3ZFb+V+Mubdg-oY+d}6T9T)_>cDGmZWWO;?bf1d4C)n(~cdbOMcS0y$=`{X+!NuL`-<&V1d7lOtoO_hapAU;S`C$g)Xr!5{75Iw0D$weDg)(cY#`V!z$#)5|ypRm%47{XN$jHG`EAH{N4y)=Az6?c;(@o-=r+GZZl0W3U)a6oaj%&#%~A|bzrGcHhc@mwW}V;$s1*LH58EK@fy?E7JYqKusuRpU_Im@^1%S=&^!0^d$h(KJsk0Llt*|8plb5}pk`<`!kASMGuEuxw=|t~B=Ci)cso)-X}`soRSoA!(fuG9U~puo!G7b)7LTG$bp+`(YY>bRrsCDQIK{&}8wU<9X}t+Hg!Qd+em(L0NY+;h02o8?cRYxUxeMxG=Ted@~@+?RY(K0+-l%W`ktrhJNW<MxoEv*uGtW5n$-j!C-LJ6Yb=QS{OH)ob1O{6j5ivQTTG4A;@B2buY*=0_DzMUkKksz<IhuH}r^}pA4&#VGIg9vgz#66aNjaMoV!EMz7#f8#)_WZ=Uh5fc{1P!Mw$?MvmmQ9CYlAJV+Yt6W1mmb2)R<_jNeaPBOXW?NMbalt<_(=Yp385w}4F@?=?3F!gjyTLJ{w`74PB9LS_%(Z3nO=8GtdVeyzU)Wu`1hL$p0M0_Dq<_4icr0Ef~W*v}uOl{r_2ReSjZb-Oi6;S!ez$=J$$nkhVd_z?9Y{i@fBj3usj9ZA)5e5UO!3g;x-jMGY^iZJSMgC5!irE;_`X}H50hzz3m2dBe&hil%V03;4eMP8~Jy2!>t2v#jZFtjZnS^^HG63$6qzt3JKZA9>OW)c!Ln~#$7eBr@__AFlC0T$nOBEt6(D_t}tt@<#3vACr67j5B(5l_9;hSPcN>3P9B%V(j{W>_WMM~wWiDcA21Q#F(B5y(~?|)A<y(J8kNWz)%j1+F9>ws|ET!H+_r^I&0r%EO0Yb3xb@Qf)v`+`f^r0#)z-!d{AhF1U#FK7JZCR47{fx7JX?6MMOXmSFqs7Pc%-8+!u-SHa7KO!sEVPPO{2<@cb341>SyaIJIhYiLn@|kb+;?%xm)fh|3rv7HJgI~u5Fetn6>;BIZA$}rNmkc7{ortsoI((zrqUU!ud5XTlSh1ny9>tFv73X>f@f21bwq{pDF@(&l--$jrFw#7t#m8+1tV=p&7E*3jdL<SOkK0loV0NFpZ!|wCBws#Ai;{f5sbQ;ovn>FefhQRw(+Uinr|qQmi-3NLnGpNnNL3>Nl4Kp~DN@$IN!o6Fhaa2=JzUwALAXgBeHp3Oo`!ZsX~}o(=f(4WA1H(am=svEp&$=ez0~zJOVQKDO5FXvck6U9j>C58YX(|!Mi{1ar6R~<%%)#ce4wDAE8AU;Xoh1S0DBnD2Mr$i&;1wuF9EZ+_xJ?4Pt|UQygt$HAk7tHAL0cmUP$FH>K|??d}O;nHqBUJfb{IQ6O^HMYHaD$XXhcY>z8}>8dU^~E90cL3YJ-C_+_Y<t@h+Dat-r|t>4DY{rwLP&v95h>ap>*{M}d_d`+DVt^Nqt*lOVrTX!bJ0!3Q;mp1VixJuIjsl&_XP1jj1&{RTu{gS5BPpXXP`MNV2rB$Z}bFsG?M2Hu(0q|O{Frgdmz-5MBW13*&btfqJG?A0bp3dQNK6%-A&Gboqe?r@YrX#uyE|QH(ucz6R7~Q`_z#>?3-Rk7f(_<X|MsF`xVr)n4f-Fp~a#d><8bECbJ`l~%fG9kIN;ToYFb-F4_yag00;Klo*SC32q=AW9feJTAxZ4Mnk913-kOUXY6{mEqR~gJ&rvJDJp)glE=k`Ml#t!W>Q-r=KfDVEr%%@}^A4ykh6?fyKO~LSX3-zs3ekVYtGNR!bQ+1D({K-^{fBxH)HGi}nuR8Lhs;FvpPJm*Kte4i5n<+qqWhmr{Is){-1fI1fwUVn;(Q{qGK~2W-)RK$Ox^knVM5(eLDfOP`wzOXBFlqun*GZ|h7Z9~E_ejCAH@JN*G!M}7Xf@R*@vjrwL`~IM4=sR_wx{fG`L3pbiY`l<GC1<`Kp^E)m2NJ6(^G7_Qy3#oEl|Fb8KibRwwe!QuMMW&ReNkRCV3>q6gB=r7xm-kqWgg1Tt4-7lyX-{k!Mx^R9JjQe-8<r?W!g}xvsp$M6t$a9GcT=1SB9l%p2~`H^hd+#h->q+Q69z2sb2d)agPP{u2p>n4?KL$LE77vzurfhej_Y_H;_HQCMmYl#`Mqkd(bNXd%pNXTRRwhxdDirJGVn%Pi)i7RdW&7?%LYY=l0l7TYAV<dyQ6l1qo<z?KF&K@e8MmlQ34u+0UyInT@`sn}Yi)K+E}<<K0jNo(ys35g!0$^Ge`$Vm48GiLJ2Z=^YB*#Y)fJC>z0iLVWJ(yRWGLlE@y@R6d9q5$-#tXEnkrE?rwxf9E;5Dlp;uu>NW_67#+7*CelT^MdA)p9_vEzuqC5gKJQk<E}%s2O)F9G&<<K;6N8EOA|gf&Gmhb@HkSAS)j_5WEQ^0>iJ^4{&<q-GLIMFRup<2_FfBsH1Y-LB13>VufH+jkK?})*T(FXjBlbw$}J;VaZyS>^JA~2(xb(SJMLUk+8lYKwD;gFQ~iOap+vIKSht<K`$ynwWaZ4bRkK$kLfqG5cmrTCNlgm`@S$OihU0N2nI>-?d@jqQn4ewM)g0Lsv~|!U%&k_BccPO(gR%mxShhjt^kp|je`)4qfXzRUII2Y&6!UVY~V`C!h!~33Cr^C+fw{KEc)>o^?VC{5#A87u>T88YTZy~z}seEJ*)}lAm@4I>|IC-Fvej54NMuqq1R`xRl>4Gp~PoO0HJ4X^@##tgEBv_*Xnd+VhMf5J>|^31nU~dz(j=L;Md<2k_kv|TKQ4J!B6s~W$7P;@17U%9I6izoA$?{UTf;x;?;l#X$cblOg1r8vIj`>ayvdq5B<1V{hAX*0-=n=@{kOst3?XDjj$67*+Wu_gH@N&>$M<^Zqum`Ofttty~}-CIbtZ2cKsiO%iO6$Saz0ic8Cf#J#m_v9pvFu%clId;Jw=y*i$%I;f-L}*8E>RHzno%1fxkxJGnxQGLYu`B3xd}JGuJ4Ws(lQqM)#*=61=JQN#Kb@;^`@>H2~SlytIw%su-!F2TxYG503vk}ok-aT$4d{?685gS1{s01w<fd`1Yt7(aI87zlk*T!unJr-pTcqP7>0lAJ`i3CDp|+X6P<5q_N~v}VfTN1Hy7^4-X8Pv&MPV_ZRpH^_JIv6&npu^p2(FPVEk8cSndvNG2=c$3w-+prrQn~Wn$#)qb)cws&9cYH%d<^E|k2oAH_hO8?SSgnFU&L`%z7@<WO7RG`~L8cfqA>pC}sf2$YGbLcg8VuVfNToI*rB)V~4|N&RD&o9E^5vY6GP#GUge1ZSC;scqP*Z`{^l$DS%U)9pIii3I7pXex7nI-Y2F6z{vF3|h13`yZDr`iq-O@T|k@L6vXnR{Z<=`MoK0M4X8X={^_@<DDP}HW7swf{2j+#da4P$BkFH<JOH}O7QJjMF+=`D#%tI_HsxNSVZ#x&7(5M+^8#?|wEj3kuTtnY~kDzeMaQ+i1gUTSC{jQ1IubPYL7NZm%;Myi7-Bve1Vf9djh$y46=&jV2etia{8(I*9b?nAfFP$>>|I=#Zp9C_YBwKy)TV6kNDMYI(S=*e~kwNOXCOesjG?G%b<ueDXdl>}-~U<hoVg9n8FLeyh{lv{k3fX~fVJbt(RVfvr6N3RcPle7qRAN_hwp<@w_Fk^wf#1>&nQeG)}RXe=xj@63?8*u}38spdiu5b~i3QZ()lgLxE=y0zbeVyZ!ueynRkFq`T3w)G6^k7`#h9-75l4-cCMh8$ZBPJ~Zg?yfsN)O1$ydem>-N&A{1-ovV?dA%K(d>(9ocLGQQpzZ(Hv%d5carPg@G=)ypCS7kA<fG{9{@aJI|(qkn+mRhz<(R?;*9_T%3SSF4ESjZCpLV5t&c3kHX?8_)7El!n!n~ph_x}$N4z5O^+<fRM#0m0y#E@@qc1VN)4c4cIbzVc;a*=jOsn@c{Tb%>mOp`e!S9!?)4&6)K0+Gi#=%2FPVkg&VmfZNw3J7U$YH<?F1dBIE~YJqJYYr#VcT`O6WgZOrx4zHf8MClPuw0&M*j`Xed=x9C%W?d$v3?EL(G9>T7>9zZ>x9MrcGhd+IyH1n3#+_<m|f5Y!HpoeX(i=oD3LM2A}m-J036h`g%4O%%(Q1VyKDhD!Rgc<lA-dy3<Ag!iqkWJ%zv#P()jQF*Tj4dgY9bo}a+c{6OO9)g{`uQ5U{Y(`ww!&zlZ_G2}45BPc=~uG{6=M0F$vo)TZ9j<Tpo!5<x70NyIP^y3{t84?er9uphHr?dlj`h-lW-}QLN*@is}L@pSS9=9%=PCKAJhPx?z!@%0Yvpy??Xq}(2$lw-f;E%MN%2g7_{!LSGif&m`D6c<}onk}DZMvFSsX@nNb4xYIyedAhRotE``i>7VI0{U?sBxD{jc)p0sJi-*Q^65g7l79VAjl~+1|4@Ct5aJwI;qhqEF-&#&V^oWg~CO-xb1CG)54Ki*UR!WNbHDr$|Ng<xSI~AtUHTSijn~Ab}GU=RQ!D4q5qY5<G*SSP*|u_j1e^cO7uKzGj+@Wq4aGPWtR)W&X#yb^n7L&$@g7Lvmg>F{#EP|>HzcHcab>I-6s*g)?;I|mcK|0X4+X$N7n^jo@A_{5EgeNyPR3>iLF_kL}}Bp&ed;%3ZE|XJFOK_%Y{V-Tvxi<)v26i8v2v)2kTdQjnNc7V@-7@sV65Q7anywHfeGr{4*8;tXVay9r3h^6mrTV>v1*ZODMQ60hVk6KQBQoz6wL4stz<pZBHGYvUZNWB*cuy2>-%L&%D8%T?PuQ`f;`=o~67<ECe%E8;P8W-X2>%Pw<XFDtHA}G^}`Y-8_x)XL#rug8j@+FpgL@T3`pPaD)kv$nhemgppFUwFEu+S&*pfS$P4;uf1SQxq1BN<_<#6R=UH$@s9z~K<67CL2*1@)ihmVnGao2TU8&)HU1>K{MOi@=f+15lG0^TZpB+wm-g$3(Hn;=KkSZy&_P3QEiFW@Lx!k4M3VE<A~#O`@{EzrO@mK<QLkv~m=g)p$XUZg1;nqs`f7epXN6(9yEQ=-To*Y)+w9z<0&0etW2C(-SqkEC9&4o%{YbYJ4n|WXZ*?v6&rz-2Kx^UWCo5#4q8iaE?c*}gcKYkgjY?ciT5V<1qbZFN4doC_j>>nz&BRC&Fy*68d5zYsqqq$Lu`5aSkKi`~j<;e`fMwwSR>MrQ8DSG?lY(5b!DdorlS-55GHc4gQHNYeDsXE+wFhr0DwmhvbFCVaegt5BVf&zfr3UbbtVV(%c#ClDXH=%7IH;4hR;LyQZ2-c~W!xO<N0qWe@89QbQ@h!0sRZyS2U;|gej;_1*({;{-TrWW1}q#$ny(oW?i)z)8>V8lI0^r<TboRKW32G$IOkcDasPB^4b(jk{mOlqZpSO%*+Wn874+V(8Itzd@2Jy(Kuzlj)maa(J>enS#GGeHM8^eb+$E_g)KB9Pa`sRUGP<jTLPi%R&X}EN3_eCn@v;xD+#hxRv-pU3JEfdF)=XXKI-yt6`&4(-q2&zdK@_&}2B$b`Ic!BSWaBW@@c3l3iN>QnuHY*q^vJK-HUNRl+T+0i(|FyRYqWxNuPE|<)%%mymV^y3-RAjO7rX%s^fjAN9eed>TM;47;}p^%Z$(rlL{TcG*6<CXNE6ODOg&Q%Cs#jARvcPlp#_KwoXX25s?7}YDmiFWbc`T3+AFD#t8}me<gKXs0Kwg=Hkfy@loJI}NfTsoI*I`V<Z3KC1%@`Je-P{N34Dw=HO$=O%O#}=nF$Ecf6ru%gHQJ5PdNFs@JIYELy7Zq5eR<X7ktEsw$EyI!XRhH3b<8lGFn^X^`i`MLP@Su(S-CNqTg0(WMpUY_^GZ;)a7!!_5Q3N4d3Qv$Ib-JMCXN$muFus*d!zGIk{MZ^2K^os$M&Wsgxdp9ZRelWErW{9;A{t>txheN>;`3ll5`Os<$oNnL3z>+!w5$K}k{tOql>WhGY*LU`tZS0n=tYR3-d?$|bn=u84?4%zqg`5ELNw0PFzo0C(Vo##ptYeOMTYWF!skL%@nSd`3ERZW~w(n+YG7OkjXeL<Cy}4<hy;G9F)KMWq<1dZ6g}gqh%n-H=5aWa5>L!x%zA16Hfmy?3bB=oXpkGlkfNkEIEZMpE%X1_c2KFy{AJa3@nUczw}-D3e-5>ShwcNA(&kF`|-ic+tyE0RT{-xD-6_U^fMr?06L4A-qZ|votgGg^Oc&*w#fJ=|mLbfm6_+u7w7Be}ppO2*dy8Od6pt-pnaxKU0J#?;*9;!<fu3VL3UkQhB1iY&xeA%Yr#|qzAGgmJhP1xX`pEgaif_P(XD(JM@7MSpnin5KXV&;!DbTkj~X4;vwg#wTrPPPB{H6cEr>jvY`=`j|T`;3b$YMh>t%SOGjy_i@5;<_>tGiUR4$qLt^bkZU_`HJqvdsTUN?gwf5d#jDdqfVicR0fJqQJER;BOe&`~pzHF(On1@_izjm4?rKP8a=Rks6P{Y2!4hkMt&=Ij}9-N8M-xh3l*PZxpeMaIiec}nhAO;6tu)pJjBkaj4%cYkvj1FZ6M_99b(~&@F@al288U50Pp?P8P8qc5zq#i?9Em4F=^noU97>za4O&~X?!&Dt2_!f6DzyX^5Fs^*|H&!7LV{r?H2xocj66Ws}C81!R$~YGMipaF1hsYW~bWmh7?86!=vd$ADzt#*4ub^}2Dw(=1F0_Khb3ZH$5Ku<3CDIsfIrt&iU1h=$v{s*)H@nmlF6q2+hmjk|w4T6e9FAb(Ca4oCpV)$x2xEL9!hyl83FUX5MObLQ+~UvFgYq!>FWU#yR2-QgEuxC>4V)uBz7yyWDYRgoFlsE)!Z11uKBSK4=R2OX;-F1S*c@|uSR;lU0#0i&=5lmqYS@}k2+4QQX9e=WyN=MaG|x`;LQ+SJV-ev9-7uLr2112?!rYR8Q{asJ2lvb&9}|%Tu09g`geMb;8&r62r3SS(;|`x7UC3SdoYId{Cb%pNHmkAcY#i46tR!8G!8lP~_(Vifh$;{zLbn!A+RpS3tByP|Wj@7=Y?Y`uvytGAQUNKS-Hy}1UgPPPX2vNZ_Er?^dD4&`LkOsgQgrue%yef=?D)SROBAw@%0xw#H6m67hTXHA*;4^!5u80DC=(YP?ZQ{7V%GL^k@54?8`tp=!)rSvqAv)>Bq-6>VJ?+2PoU}$R%et;7mv`KvWi$3xCnPF%*^|_C`_X%kksmgzdb~EM_i7?U$K2lhg7H&M~lgA3}e&@AW#%2heOA)BxoWc^rJ9h0&x(KV;PEPAj~kL2ttsEl!%B(P};N&fQ<nz#?$=ZY`$X8sv}0Vg|UD+jpDv$Q{5x<jHV3(&J?2x{&xK4`ql3%!|eKx1M@W+jyV`SaX+42?X?TlLn#j5a|>7xm2`^yYK`n2ZTR1X0gR+92yutl3Amk!hdZYWsD#v!Pm#e?lzO-`@R$d^ZUX0415CLj83Zob(LCgB6Ep;ru#|JE(8_b>pRDQ*W`1>JJ4GIrK&M-)CO9InN_DL*v7ZVZz%m~`E<P1^)b_WNyV>#LD!utVf#GCrf9CUHIsf0Lui8IJ>1^;K+()rOpcy}IzEu6PQL9@TadItv=BLsY-_=3=Lm-IbZ^!2)d3s1U1QK@)$KOQsAQz3sDk_Rr0!xzI)ih#GtCmDpetVQy;*@e_qi1&nHFHSlHW7pJ7-B?z33VOLNStxj_;U#nRhWei42t?|566oFg;l}Hs18Ut1303(6;VzdB+mC`?0j;`i?WnA;Ed}23St@$l^v~(yWK1+2bolfOSYKkl&#cLWFjeQI=bIP`v*0X5-k(tQLrz{v79QgFen<gH>Em#zcpN;OGBvp7oL+PJ6B9;LPHpO{C&hOuXeWH!cVguAb&ya7o>2e;cG8C*ug-04Ul%%0g%x_j+8q6p3)G)P({e8ZwobplntaxxMu4R)<X$JosLb3TLylH!NGv*U@NmHsIZ|fF6y3-KRP7E3Q+S<RL{RDiiDJ&qCq3F%>nLj*y8{OVNL(gC?v=LjZ2Tsb|}8d>bUvf0iH`unH!^Cc>9o8VM!9DGy3j4&?i=#7yU~bl?a4U-^RaJbXA`#!P|*w=shFN=rj?ZN!XCncu`%ZE9M04hU8YPo553tg3<9%`dh`<f9V--Nbro0Gr<1>>yW=<@oc62<+C?{HFUv9!n1s-CAuTrk~fi0-~0R<yQvUh?TS=eh*u?!v6YFtXKSo5VTrra=ILljK4u*MCU92D3gr4gl$ZOK=GNSL>Le1PM)beWD(tP7H`*NaW4!l99pC`8R%3ZfZi;QYvdN!3@jE1xe^Z&^6r_cG0fu?y&;N#g?F|M!>ou8au*TbX_@)(OR>CK9qW&`v&o+_C62!ac5co!bATl^gYe`^B<uDq+h!;i2o_VM?B95vmFBA>T4x)SNY6bf*k$@G)0klh?k?BnAh`y3ft5_W;iaLR+z^DA8J`)(J<+D5eR$=3wFN1^FFFtOFfG2$#pi#Dg#)WlWu3HHrs<6)X3{%JJH%kna;;^MwR``9{!8}69=*NNf)_3O-OKmeOjz&9p6MY>IsGVZJz=i)!j0O>NwS$t<IQX@4u}pwM{BOzvKIWtB$<}O^h?1$E{^*^rW<S)%HM=};`WzaKeCla1M&2b^^>Boz<`a|%4b|ncuf${2PPc;$>VL0VBBW6Vd-LP!H5zXIHx;|lkUR=#naT?`!%^ni!GXS;87Wo8v`jD0`3Tben2w)lunQ(9@jvVv-K3i2ZSb+o<@<xlxS9TQAk^1nL<j|+isHvVM_hz5r!_deGWdC~`xk54dFf=2Xyq#ahC<mt!xq8eC||HYKvkT^63=$N$8+`YzeL2L^=jZB7DM;gt;zicW@-BV_h8|cu;3f8PK1UC^196eI6&~Po@C=gDuYZ~K$Lz^ulXvNgKOUm>F~1kY65`V`35MXl$@eV4!S`3l8HH3z5p;Ae2pTEiFgljz}#vTQZ|jgG8!WQa`m5CrOoWiwPj*T>xJYGm4skxPFO-D*Sel3$+VJDgk&wemB5f$a+o?32>r?###S<sW`|bq;14#G7JJ4A(^rqW_ag<JC?Yl1K0A((=fmXVfW~`N`r;ia)d0W+bWrWYZ;uT7I;@dgk6haoeCR;OHfEE_y)ssrQ&!U5-NK+*K65-DX2P0TNvMeo__Ff9hI<p4lfu9PI2R|AOxAfGSy})q(x%pmk@64g$#lIdjv@#EMH+u3O$C3-B|QKuDoG||bx=^!L^XB6Fwzh6xE`bbhV|&gE%6mIf2urC9wP=an{GTX+~dA%E`Fcq%ww@5iXS$grJ?NamLfmrSlBEah%$xFb84U8<t(vwnvHO=`xVHBuOXg=j7Dkt941jlM${-3U9^H>@jd{5sC&7+X|_x_g*e?W;oJi21ZOQbxOYoi`&$1;ZWyfM*fe1DH^_Dt4Ce9}@*QCM%T{mu=o^~}I~oId>JPR>nWfF=;Jwq&#{jjB7&Jc5!!&zhef;RD1B6DD?WgwwCG!SIVY~+HihwSlw&SvH{pZlfY0*JBNpR;@1(O}G;Y!@@ZXa_P#evj-@&t)rc>JHuISd+4{F^qKSHa|qd!zd5WVF=vh)l1GDw>KOW-cQE%K*IwA>)lW7x;AOmc|7=IytZX`Lre0jdL)g$W}^|df&%cT_Xfs`;&FUgRuE6(O9wrZ4iJxQS_=s+~iafjTOd+`d%`IhFFzJ$I0hWBlE64*O*6Fq0@ly%{&JLNtHU4%#KwncGM3Sil6Bd*>5F>9+|0Ez4PI0hE~lxh9X-vj{*$$cV^-7Fe~lg754r$p^a^RULZ0s0T`kM80+MD$u78AET^s0XOf-J$(%T9HX;D~$x_WOgNE^;Y{Qv(VkR!lm`9l(o|aiu+42<8gD$?{Zx)-eGwrbm-`jqDl%u=Ef$<r=LbaSr24$i>mj-h^vX}pnCY-hk{;&>fbyGN8pwbMb1H1LHdb`w;CUo?;>Ti<NjyA~@_er;_IR*`STz(4DJlWq(W(v#*Y6@7FwD;(nKSQG(#E=@q6AkV`?c;3O7(^Pk#7hYjEfso}Y*y{cO(31)cEh7=fwQ;X2;4*O4A86Xy#5`0($=-#QFLgIrTT9v3ix90o4I9G23QSPM~*OBo~4R!!o?GtH~%dFQAQh7s9T+&I`^aRH;|{3s?u>QzL{tCvq0`xa(_b^qrF1+?_^K<#;};^;8Qu{ZqY^M@UmmF*dUK^0;PsZ>4cYRw_6iFnrFYnq^aYyOg&y9Ku#Sha&uQKf3>~fF1~?Bnn7~4VHB^xjA0a9n}bIMT<l5?mFd_9R28Xrx$c;M!in?jcC39ujK@`@T*i#`)*Rh7x9w%l<l$s3cyzDAxF&h}!Hn^Wfj~{PavIP7ndD?BCu@Mdi&N#(pb|u{9c^XTHWH*sM8e{lFAizaS9{_28O(<fUHiEQt8@=*b2Sqfzdq1DE?$|v(kEv`#G~5E>QvdlmxS*27j7S8?8q!weq!9isz#<M9M)*t;AU`q1U@u^F(zhSVx@!WV-^)k|9@-w)Zkb+KWlN7Ee&TUNda?ExBW<@*8qbDcGbpMcw3Dk$dZg?z!!{wln_l!^hM_G3b*~h0v?K>@_ULM;lcuM2n0g~uqYFTg~WOeWch|%J{NS1t6)QOZi4*kf`ch1jHSHSxPd{V+?d^Cj2KVTK}@`9mp><(Up`{}*E9uo8>f%Rkj7zr>FjrU=07V?AX7{0l{JeDQif17iuGp5(L$bECjgE0^pAZ~l(C^$4aYZ=J)WII*<dXWUe$ksZG<pR!etI0{YePfaG6Q~4}+NlvCy;Q^{-_6sS--g7zl_HnDty6#>$8w+6Nq0Z&2w9nV}o;=ojP2GGcZvj#o;neI$XsNDoROLg4r<Q3rQZ7W9`=c2u7>?xXoV^KB4cm4-Vr{ugu59H0s!6e-fRSg!OhvTEt{0!<W_)*2!Nyxihxhx;Z^73;s7F6>gDKM&!dQ@n@irUvD3B#oCJ1|Btc)rQ*m?bHi%a(E>FUHKl-_c?I0SeU4S`yhmGIze?^ST98*7Ahu$_+Z2D>AQ>zvbt$9n|HyWfK6ktsln;{QgNue0=Xm-pem2lMJck{h8kjKF?j0)OBrEqIhP!}JinJIe+|I+OS(@})KQER`-T5wulUMBumosI>QMpn-dz^EBFxzqi_@1LeM2H8yIlg=Kfx$%`5kt*2y({vK%lx*ZFbwCRHGLGk|oBL)6lV1H42C2RDsZ~psvdvioy>Iq8^2S$~l9`6=<W56>-UDCztzOQpPeM{ob5#49Jb-13x8J2Bfu$#+|2#w^ZfAXVBLJgFK_H+{K+d$>S)W|L@ks9|menR9Tnn!Jk=GO%D)V?F_0xx&m2Ih6cjTowiw4R=Cg+PB8Isru>4CF)*qQ5bz0A=&8D$Bg5(8Kf_|9s5QRAMxiyk7>-+vF#cGly9+Vdb{b=yb7^SDCHJeWo=&%VJB*63I<pz1zR9=^F2O<jrRWiXY`g0h?-8O^kW@jA=Gs;$fbW>aoR7(0DlMOlX&_M-l)A^wC%k%W8;2$+k`z*)uPpfz@s$paB+%8Kdj*dD0Z%wFXalLnd{WUrP!uDRQY%W87?lbx0;36(qp_#cE-#T>Q1Gvb@X`*1%|pXtRVbougCVajF;m(j_Z=s9o}-=rTJ^ldXJHk<N}wgN>s6QkBCsrZYioKF_F2WI@LRJZw^=F{XNyTaI)1&m7kGse5HQpMd2J$m2r0tE+??s?!%wa>el~`d_u(oH&o*>we9s^wIN2oxEysRz5<UxV2lhymtDW`hqx=Lwfi@vIQW;gNeSJD@Nda8N)9~0z&Ng{{?~25&+OBn06`o;j3vU76#!Ya$NFK2dWozh7+aV!{8+P8Z@$Ug7=!?KhY?Q#HmM}-$jrTw@+_s<Hi}sy)%mrv2mn^^7ZNQ@)hVav{8r%V!!-bVGZ>~dXtKzH=3^s$0xacnm*D`7qJF?_Yn8l#dN~+SDHcxv3F6@aITdomzK)6P)Hi<5Ugef~(=DRq=PFgo!8a7UHWyvmAoY@hxmQ-hPa-z)-y2@JeF(RO9IbYeF2$nf6OXB|=n8>j}6Dhe!RnpEh(~%9vA8srwl+Nn@Jj*c73<i|4N&XuH&7LV(T&qtOQrKm|mF-1o5}wX%xBS4^5lKzSU{jexZ3o@gCb4bCv5z8h!yTNYa&{ai(XdTfR2gK75X`!&W=Sk<QcDpml)R37Aw^U%-~u0;1g#q@YM3hJp94pp>LMUVY1HBKIspzyp?yFv?(?@FtpIZz<i7yAqUaMKKy$JjM2a(~H$@c@;cArFb0K9)DM?vI*ifuRRr&CWA^{x%9s%||N><zE5}IqoJfvKhm&8I1omI<=*X7RLx<a22D@vqfDI(c$MVu-UnknL{6>V&4#x4Iv<!?l#rEQH?!J&UsG8uBoBm*jiW_mx>D~qVo>f#F`L-cKb$vSF<Mm8Cmm`cs7Iw^xh$)YJlX218-i#c*aOGo4)p1h|Rq(d!FTPda_l5@L=hU5xSbQF_in=0}2#aVPFG{cBF0BPpudzF<DI*pj62pS<j%jNXPmF)={a=F@~&c86N_H+y7gb%IZ=F2CR{+HE~v}G!(60O+NEc4=NYTipo?0gP7yk&lYB}5EXDb%UqEGF$<ET@Z@+}V)S7I%th>3Hf|gdd5|W(?*0ZxoprHcM`<WLQ@F89n)sF*S(@wP;rbq>;Bj$90cm;(yu;8+XuXGOlC%IoZfiD<P$oNfxg>!Imwr@`^c~2@w@H{imuOai!SB=cF6EO!ca%?WbfS<&W%7_Lej9kCxij3NI9vdBu@d%Y(wuusl8^b#oWi;rfuYRy8u?UL2{Rif0jB%FAx0bQsT?Reu;uj$u@zW;)BPJTa6+aWsiIh_%X`eiE6PanZ{0H$s0S3b8?6^GS%D*-XYeU5c;jr0+<pf1G4PlN^1+<Jkoh@yq6tAey1))e)M-B+ouAk(nxq5jywL6s;<4C8>*jjW?s1q!KqT$rGX#X=F4}<1@l2a^*GNM31aXT$<{=%IaudRN>cz3^)16KAJhm4ohnlQ*+KeoSdi|*0;Gc5_3o8`a*h?9LH8vIx_mdfjf=KdHFRnEGmsXRUFfdS8*9*rf952?e&ooPPl4e3>)eQSr?N~ZJRQ~AgwahME13KP1<QLclkWgiY8?IOw}>CzwXztCDl({Oca`4v?IZuD)F+ZNQzsc+!2*oFJGeA!b@mq!j<7wA|k?={zOYhB7L#w^0;i8Vkak=Xl$BB^tSYML7H*Tk_0CU16!K3N*mWor&owxPsJB&S>|aaSJ6K&1!p#|Mq8vZ#ngvfCM;Zw!jj|I3{A9Psnp<3sX57gS^rR{=<!WVX_n$-@fN8f(WD|Gi4b)im1abS)p8P4)y>__M>-d&&qj#%i83YCoJDe;({y%5RoNSUVa?1tI7M2|(R~IHAfPY-01P4m0%GBTl(_(br0_swVS;$j$$$$I-N8~1)|iC}P~jj!w}nBV1_B%o)1V-L2NMTAfKXw83o1BRpilwA0*ElcB7#{!1qu}e03m9@LFs`x>`;lYK%u1=sUF+|E#`PY;4tBU2@@tr*kOkX4<LjC2@Wne01zet4J6RHNwNR~02nA<^@Cx?o)5J~bXdT_1`;HQ0D=b;Fn}fDBtb=R2>d`JP*9;34$D9chQnB(0S)BGf&~^xFgS3);cRuv4Y{MHq9T;qzpyT*6kRhiXey(i3ga`Xx@xj^D~qOjS5R2`IIlSay;0GAOKxSXxL6a{+LmeM#3lXvBGv9HrE@0oOj<9Id02Q6gG)7=S$Jp$nLq0cqBoLQMbwUk@nEQ-XZ(6n{Uyk>;)qX2EBw;j*$D+noatjG(^a7AU94k7MVnofR*^U+s>CcEPb6NN%3|_Sf>Oi!C&*1z{+h6OWf7Y_r(w_d0f=g-gsqM1>k;$-lT-l=6b6aGKtY&>ijt|a2L!=K5)X_-#p8lVkO&8cK`9JkA)GM)10VnZ5C8~+X86nmwa~j#Lc^I>QaT-Rk|b~)tO@U<jQ-9AfTvYC7y-Pdvt&cG5<O^0;gEHm>^IoIgSG9NiA&9SuKFqGyl~b%*VFBCjmjae0KTgoo7V}(W%6%|5LvR0XJ<(OebooVw*NsAkC{9-T1N7Sd&w*M0o-~pge=CHwSOWbS0tv#Qp+K;`tL}?Nr=P2EmwOsia-+|(fr@(jOdYlRP%RJ=Wm$tLg*}iiEa*$IZb}r*g#&!d(SQq3}+xz9O4RqrVEx>Bc8W&4pnWYnFr`u<;5vvS%rckDqAcd0ikgU>8)9MtXj}s@m}~(Kis+Pb+XT2?=?OfNdT(|YK-1_s0Ng_B88+IWfOh@a!AH16gkN)5c^Is3+(U~e4DTlg=KEX`K&aA9ZH|W+AKLy{Kj=l10tr67(Fjr4d_^q*$_sqD<%HPHcBT+QX7U@fxLQ~Gw0@3$6nu37y{Kg9?JPNo@-)w;d6MwdR3jTO_Q(MGGvO`Mpq|Sj^KvY_3dWtWYq#QEH`3dLusKnb(n)_DYmxp-C*l!!hr-YzL8`Ah#L2B4h9g`)vP-?8e+GWAp<$US`icM*+yHG4s@`#KXO*#7Ou&Xl6qL}NMf_kWqf1QxayWx45rq}KUUp$q{xe(LaWtA;AlVr011p;{iD*|BTHpBSt&vg<i(Fmb+N2LIoGAWErANaSw+*sHSHr2?9%-CYi^ZxcWK9$L>F06L^{-rqhT)GC-?@k>}v&{XM|Td*0?e>iKK7VfZ>WzFJm37qKguR(-Yivu^@zP*#iCk0}6eJn<*A{^zc{-6Sm1FJsWi}c*n}&)RX=^aEP;G!kXyH8y;jhBuT}NHP<<wYB^K48%gM8fpz`A_Hds-<=p3Ag25x8>^$50c)YT20u7@3sZy-pOB?s|<tOFomrOw&@46Q+&sMiGZUu}EwwW5#HX)S5zmarjx>xS9J?yp|#FLZ+_vmc5aaDJPOv&(TK#p|LE@cfgi|d|-aLWxI)I?eQ>-6_4R}o1#vzA8*uJJJ?$vXGmyn{YS_<_Zj^_UYLYqP}!xaQQ?2ClXofhFt09f39}9hWlz>CK3i5^!M6vj>6S=mIMoX+#pQ<()UMn<>H;1W<t-R)No2Hj9<4SRgF(J@XO;o`^yw6)XNOtiCX@#G{1qC*U{C(`rex*az<jVV^xjfCj^jK!r4CcnT>OC46<98t7~CC8%#yA{j0;x+NaXNvCgGy-^*e?aigK6}Fqcm44`>0OV!WE!OT;qtyP*u%Mfn2<D9%txhB-iB#c;^-Cjwp0@q$`z`$0_fXzq-WF;A7WsnPiaq>8#Q-yjJ49%}fg=<7lEy{i#|0JdqsIV-qa@^sv4k-P>Z_zH3Fx4uo*qQx8E}feMx6tvJ=a|U_iVh8?AFfN#F`PbbV<PV3C2#<bfaDEZpRd@ZROs6A|5Xw2@J`?VvZ}SKITAB=2cFlSsk(i=aw1MEY+meN!(9sm(Q#!;M!q?Y+5eENraDjKQm1(NtJPL;G?(>#(!AwWDX%yFH`6XW?zFuKy;^VPwnv#pV9rIiQ6O-<AyusxaX1g8isa=V`%xR1g<1!#tDS};pTsSf7RN2$y`k+mf;XEEW&|4qSfoDZH^=rcmZ(jFHXviLfjBZ$FAmhBE<SsD5~%0ho)L^YzB&OIJ=}<hI<?QMp;CcbEj;Csy;1iLdt?XzS3d26+qZ$O7q7r6S?w+k%QR&aS<2zkY#U!L*%zeFr7_v9ZUCZCJpq*hu-+U2|c)L*aH?Afvkror`$PO&>Wu{vLCWLgpoKFVYu}q7Qi09A0K>0s@Tj>NN2l+XXJ>%t)h6iBpGxMuNaGh(bZfbaI>p??jYN?USOHriOv(+izF}_vZt)$I6Qyra;PmJ)dr3zb&cq^aJa`WKtmp2L|QS{T}sd7aKl0gObtc7Olrl<q%n)lAK(wQqX_C08?pL*qlnA#S9Sc`4F0C#5GAQ>sl*?+v$k)Jh0hgBZI7~igSbLb$Oi<`!UdjmR6L(Lx-Q`xrD`rx2Ny!IiD+#N$fgW!Cw<d2GCNw#%{pn5??qrfDA>F5kqWB~clp%!e(o486>@xQgT8+gByiCT;X;@z<xx^f920&dSNH=GAe^?L6L<%lG?rc721$)SS9KGH%i~o|=Dp6jc=mMsj&nE|tZCB3q+E5xg^cO#Gy+0+(}fxH*k^~QQ<IRF$WE*ar4V$1OWnX(l`Z>9ZYlH!(gz|A@Kt_tupiwNOYJYXD$t^GOX=*<p+;tl6Q0u+H8Mu{(_$tMN>d|4e5nKSfzg7vlNKsT!+Vrh8<n2q2aV>3x8BYSAvK}^k926zBd!9I{WD$0o{kC`r0B2=@Z4_cf(S>4UsVFrx&DlzSMC`rN5Nuf7n^Rb8sZU@uJoF*4ar1uuC`W9;StL1s0M_bBsV$X;S=-!x>{VYIX+6SPX0&7>Kp%5?}i*Q({~=bdfP>H4<#cbUqWsLbV`LT`7v~oKv@BeQ)mCsN0v1}b9u;6NW==B;arldsv;-2hOZ(p)X?(|b_lGv4=^K|aevO<y!Qc~q?yS1#~eVbQNZ<ra$3p{$wC7XagJx9;nj6Q#eS3V{ISkHad2Gd%TP6_grjGg=2S`u*B_A_hGtli`k+(&<Q1@5N8vw3zR+N}WgX0KKXf3ane54BBDvKAfr@NXuo^^1aUwW$sZPO;FC;Es@wbR_xAJ)BYG^=IG-AwZefTrsEydZNn2sQgBAnbMnCj4!w<jBPH<x=sS4MZ-!Z%$YU0{_Ibn(+_089j(qzOwAPI}t%KUGklGa9fD9e}<F!B2vIE6uR008r4r`5}_hX}BFgK+*E?2n-)|;b20;Q~R2t+yHSeMZ<#AlGH?2vyV-%xtV{dVssJjm)^G{aoq@f@OW;@08?4g_ftn>VaHBL8`%O}@f_4X%ht4SMPeLdih?3!QUe%Zg6IO#h!lSG;s;8T2MEhD1R?|6l(a9}b~^?rGPj?xhR=$I+cR@z^{q*05M_-{hl1B7kVIep83KhgaGpqAQC@dO3q&8!s>+lT<^=x#1uJ?Ruh)nAjs=qc5&0*w58Ydw1;@VizM2U<FU?I}l9>J_*^t#A<B&KGRXMs!dI+SJ=@wc(5F?QTjlpeCyn2Nk8kuzE_T&hcvAH0xGVmZ~5-v1v;>iJIL+=W?6|VsFdQ37T@7M*m><%0(!-V9Mvi%vZPK)>R6*$&La>g_!08@>nJcW^hf#}rct@<tX)g>qmdd+3tXis3R9N4UQ{nP#@o&bv&KpmDTw0%R*!GZyht?GHxnA=~;{^aDc3P9sX8g1E69x^d#;J47YLN)hE^@RhU7b<JJo5MM=F4<HshaP`V{j69!1ZDnW#}9b?Q!2%Y9U5d77g-E%>pl}@o@s=F(-la{@Q1O>>v^6TVZuk(p+L$anS0aW?lrWA);=`O^9;#KA3#=*R1``@j8#_6HzXi&eW-6D6ZGDN9Tu|KuE|ax)=44AH*A!k&Obm3!fNj2K$ns;q2BDva}RMW*s99q4Fi}uGXnMYhkZgK=><~VkS0*`#^4-<YNOgdL?h9plq4JcysBb53V_?@48vZq5}HUBZO}vyExUF<DA`_kBqCJ?3tllcT&T}7I`{Y{N?rajg={)8@7};1)~QEJ#@A|biBpNh{(;s*kQvwud@Kk{p<Oh6BM0d(dB<qeOPfZ?lr&*bWVB0!^MPmKpC+9rLJ;jmBisr(<O6!3)7FT%N_k{7;x(Jm2WVN|g>5^lv(MT2<cvQ}-?8$QBm;D}W-2HGX=fCdYb<-!uiJe4aVfZh28w|~KVZq32S)nZ!wFXpXuqgO)BvLGqZg{F2tnk>k7K=fYK!FPMIl!u)XO&U&~NU7)rg1<kgup&lVNVuaeMufS~0zO)-A4~aApMl6d#;J_BGb>?m?B!Kt!5Rhf+V!);^f#k1v`!at$&$tsOn!dqH>UhK?=p4xqt}fi`}c+=jm6QmgokPYK(Ly`{jcHr_)deOC`?8oc2PBOL*K7Mv=@?5OyXZzezs3$Lo%>izR2c`(D@0VFT7tXS2p)6A%`Q6hP&)R4zBql&gS#PPir<Y<TJBV51uL;U{=s^NsI6{LU|ht(Z`?ChW(ihpF1*8L6F4F6^?(z;s0p(jR-B8k^}4>u(Ro<%?#O0u8R>SceYh=yIuNR|>v3`%RnOfaLt)Izw{4KILR#?<XsR9QTL$nX>AX25~;kvHBr(u;Vx^r6vZV7eu2d2<%YSh}yJE(?rGO5Jcsa8o}n=S0_7VCSsksxE+3-0$ib;y2SphjMhOj0OEuKnBdeZ0IVmkIZQ~uC<yX@WDmNtAM9rPgzm1|LK*S56#eY{#oAKzXHIyL<4Zj=CH3WJ6E%Q-Ps(&n$gaP2%d#Y5<|eHJ4ewJjdvlfuO~mpGB>_E@_5Mlb245-_6v_&^;o@aGidx7zLI01Ko|kVQvVi@CRg#$*6ct6`5(de#TGoidqua82>&~-OK05mGBMONdfz4QBp@6_1OEM~qiObOEz+aLgYv0HCkrK3ml|SxLUp$Q`taLE9FdRZ0WRn2L?ffa(#PQ}+6(h?W|>O|>c8=epxKcz=_|=rzCXIkpEk6*+0%(yhmQnfm@%)n$5k7jI;bC}64(_`WbTiC*gJrvf&ng^xiAQQY+z7bVJ-~&rNGsL57rO#I7!W|8Jc}`j%9?*9`(q7s)oq3r!M;(@jb*beL12h;HdJ_l0GlD1Y>#a^`<?&&QY@F8l^XUOs$k7ia7v7Vq;4Bc$I?n8FRQu5B{s*C^nj~JC0iLPNB=-Yv((kQ;?RG=j-Iizd3{?4AkoTTcG)nJg`=*&P=43M$k3Nj$5kz$<%l-&KAx*t%yr)AIC`qp~+`v=_l6Ozn0Nxg*7%PXN~4|q!b{nh*!0ba*b+LNyd?Q8$p^($ZyTwQ7<J1RPASY;v`B*Hsd|Bfwl~Rtc;)=f@0MS!f%UX?^eY5Q6fr(J)-{WCfEU0veBFTvva@j%w;K;slDB1(4R4okwDRYFvC4WUZY48{<z7W5#=KKslJxaDO6XhvG(rWb~u%=AJon1FDEjBX#uEv?^ll=7OKdz-gs}DIAC$r;g;&dCQilQsDiVqh{G!vviR;ni`ub|m(CR4$x~1Esd;^b;yd7q^%t|X1mj?R*zYLDaA1!nYuTGUaA|}@V_0Dxc$^zzz2Oeg;vDiy4|Kk4$C~fHe5eXQjiFF_w)sAGH9BXF*xtbV;$C5lQhu?9<;ptNR~SRSK3RX#8m8=*(H+^982P#qC+MgdK<RppQcR3`MIvO7q~snRS47>xB6)H4lAJ(|-Z%p$sM0eV`%;6zV;bp(vR<_O)<PCoK+sb{Mk83Q&!@?1%D##=kyo$v(mvS#qsIC{vX0x@?>$<M-qKEEYH0;XyjXWVi0B9m#Sz2>hI9py$$34#<pDwa4cYMW1RYHb0-WmWwc}omK(m2#vt_@Y1K-kO%j@96ZJu)hXno>xDOn_t$I$(gU00*GZ&=QETFt8b%+f^%3uNX`<3iLmr}lY8G_qoW{8FRwia~xpCO#;`6jH6nSqCaYKCE7hfT7rG?2bj9z_pJzL0F@xdLol5{l-3yo!A<sebQt}HL7$(k+2OdTYq4H(8>TL+f%7K(Q>10{?jMn(9k|u+}=ALW=jDBIHQ{?gBu>{n*X7unB943f0rPR)CHzeL8Bzw2WaFtkG$Yz!46<m+h?n_#TQpH=6HRNNWzoJ`|TE*QIP+~{(7lukSUhittRPuer?@}U=0LaO<0mko`F^PuLFg!J_UE(cTH)lezgj@;V)cmwkK%{&Hwmai_Dw!9iV%M`~ph}#%uXM)+-~M7IQUE%&Nj#tI2c(Bv`7U(5VYh3lJ9zn-*MxM_Z_pi^xzx8EL@zy)|e~S@It}EKm#d9LthVO{_o<n>`b$QJM&fgXm0UDm;BwdZ=h3lAYCqDqqt=<2EsDpqq|YdZi?~T%IoaN*j`<`^QizI=EO3@scm;jMrl8S5q0@9P{U<7MCbuO@EMCsJ|J=g#mTwwI2ut&p3`V(4bT7^LPciw60qKH>3!k&qouU2GvsY918ECZXJS0jhD#|UW$gE?XYz2>#*v(jS)zvj9<EN1|n;Ze$Vy(k7<zj)#V`{A?iN<1w!SR&p?AjPxAScFg))hZtzacA8?=S!0aD#v|BX2Cf>P;+>AwE!}$qJRRgL61ujDXO@`C~+-c_*@vr~~7R{t20w=9u;P192#k6YRj|B$;J{@2fjS`MevmW@RTBdMIDP@u=$x4~_UPZhG`2X<w5CWqD;R4YDu^*(Gouim#jIbY+6r|qE|8BtEA8&UL#zsLH9R>Hp>5tAi%DICH9*_4tN@kY)C@32mOcugg%U{NBA4;R}_Wm)pK6q)Tqt|88n1-Yybs9!TyLHttAg@IUg95&POZOTVK108}cS91gfi_ZV27R34=esa2q?X-bgzrw3?RR&o4#&~qH09_T2RemqNY;Xc>Rax@-%@Jhg6T!H@$MccOzI6mv>n}{^R^ckyOAU??ai{2EU{H1Rn=~Hc7F~1N#865-)7<t<H>UJQwe&%XQ&oQ^7Hoh_}?9T&5Y%we&NzRbPk<AG&o3y%;h?#=CM2KWA{@K1upgW-ybta7iWbcDUKT(VLt_a?-II?{|`pj)|V;hzWXwklFzk^4l^(j+>`_tgF^%i4h$ARiEwc6_!&v&bQAmr0aFke+f@Ds8y*t8iE*jxLv^L4P|lrs)m^`D*e$_F>P6;9K?q&Kf3iWo|B4EyLX}^dWQ4L+c#XveU-G+j=<NCs!q^<NJXYytGw;QK{NIuJqr3EXk|W3d$c`_1<Zh~A!?%#(TYmOsh0a~y?Pq^IPKX7TWm(pvI#4nG9b*j5LTHf|Oau%rY4p*L3CnX58<*Iy2NFnAvyN6_nxbHn{G^N@A8dx~Qo{G25`U9r<MHM%-6Ba!*)M74f?&I+8h(WSkIW^XBaH9PuGvEOP;oowt`<V+Tt?Ri7~8>ivq4;FgIJJ&fb`kBoju4fzLpR9+E^;@9tL=Pn8rSyG#}~9b58gUS%+FQ-rMYcOveFv9KEb+R+yGjb6O3M-JKxM-rl)J*{@}D?D$-}e~KM<zjKG~;Q@dLbk9{XirJ}qi)8yh-*!M~Wv_|_VlTZ!m!1?u(#uPYG(!{KVIE3{A~Dahj%&6PTcIP<rcz;9YfUSYfhZG7WJ2dfkx*1PJQa+&PkgPjt3sEms5VtJ^&yC+hV)6As*H+^wPZvxwz3q*q*dmevLZ(8Hn#Fv-9$8lWo%|<GI%phk4G)p*EP`_c3~tmn{dsYA|jY360tyGo1r8kBI4q>_*%-&$!<^Hk#^Zwi<vHuXRnMkS({ZWVll}k6Und$%Wz)SUYX27G-Ep%wlHT;lL(Z|P9l0~uGL6<dU9w!y!&Aa(`PFrpii}PL1MZ6e4r+T0topSP%B}Uok~(+Oklt!c~}Q}#DaM)UN@c<+H(!^TOb!WWCh&t>=(T-2urG-Ajbn!(P%VL092#Lb03du01_P3j3mv}{%VX;Ys|&x(u*d1?3uUcRFb5S=pxGIPzWg}x6U!doJ}CHWF1WqnV8CCisqb<_^8x)@4;Xn4UY*bOQ%y=79(TE#-i7xbzO%BPr8XDpP0TD`L>%#n>8ngCA5ik);~2nITO^|0;FCN*OL+lPy|E?a4>*^m4L#6#dE8Y=Ymx*nJ9z>v<`PVj!p-f4-Cp+D%`FrQ>#`<L{O!2aj~kZZ!fD&Rwvb*_$WX#d$A3g*CK`ni3kP+cwpFS2QW8}H5@o7c!me6Vt#K92sr>sVJgceqEPqvhIdp(9FqnF3Sf|kG7fG%D`>lY=q_jZV=-4^YWuqD_P#w9WN0*k@43iLId6Tv?{$249aSO=iAtqCvPa30age!PP-Ve$!8@Lf&h+?(HVfX?3D>GQ2QViA9H&(h4RrpC-%={o@1kP7z2*PI_m+|?|53cpeI?}RpmY81!3f>G?3VI5<&To>6gw(5bm`QK?m-7RvcG&1!iU^!@`QTNec?N2*N^Y<<+F76;O4uZYbpXrL;<>&p~L6yq@%q5;jSOI=Y0FgsPT#v<3)dl>>Rl}K1a24jNS|$P|u}1x0CEt{FF%928RQkLQ%?`5vnm!6loI<KMLJdj!fM)eeWVsBza1r5o_k4UIfBmvrmVNeM?rhmDI1uvf1daqn7Fkegw8`^5|_9Ihd(c?uhdVmJ3KPs@5==2_;%R*wZDsBG<HFwu)U%RKCX6qLQ_*>i%RQSErO6G2$FT2|tUZX##yj{~bS75;eu|S(RZgqD(gVTK8M%5htzm=00*Wk&1$&{Tsy`d#a^LpGOhBe%UR@*DGCwdumom2pRh~yC~qqj`~-s8Ah18*uUfuGsT>`WeU1%s|-^_?9CGBViGd!%1FRW(6_Lc^|tIuS_zlAOXY6mZCV~pR=@QqvxL(^AI~yJNdjcj$Z%<9Tq}`WWAlRS=X5c@t#Fr{AbY)eWn|3ia+wt(L}0hjloGYcCCWfB2nfa4-Z@$K^17+{S`GBf6FUMWp3ApJ6S4JhC>Xm8{;3x9Vdf~AO!Zub6efp5F*zGidw;Q=8NSc#Koq+$76ouZVTwnC=)uXcP)ud(I+aG4YK>HoY$}`Gs51L{JZ!^0ar<g|YK3|BnmW^S*^d9hrjazNnG_NPhmwhrVOh2CWQv*=2iRa#R5(1B&s^om&LZ)#Ng+3F-hFeChj@cbs|Y*hBoT{k8fK~*1`=@^hG8h*+_A`{@0cY)ER!`+6`h%M|JBQwjf$-xo*&DyW>r;|vcJe7Rg*dO)u74y&T4)>*K9aBqU@Y$#AX#$FqNItG&v%6F$-;8i)*LIvlAAGY1wF6U1zJh3b`m{LRsmPL$t@!n~6J((xE^=)3Owjxj?jMdgkQLP6`gxfrDM0q&r{~7n_(R!JwT9W9p$$CY_VP0s+E<2Mr=hS$Jnz8k_O&Ach4AhECI#z_82J)F1)~7!nV7x4}m6*$;(?#CyX$6&u#6h%AdGubiSta$O#ZUNRZV`+3Pksua&;5)}-K#=^nlzXkjN8yqU2DvN`25kl#pz&RiT5@1UQch~`p42r|IqhbS;4Ag^T04_yQ3^Fcw7|7aem<7UnvI55rkbeO?2k?V*$qdXBfKtJufPn{G0ONrVJeUHGxBVN4&cT7lQvPV?fI|Ztzbhc01X|+f6Z6|lhheHI$#f#!3?q_WocJ|A=s}s<oh)X*P3h9$G|ORGmo6llK-x`m9+BM;Wp>^ejHGZH+YzZoA(7_Po@|d%Oy3v<gJ`rbVjx$WXt$lLH+DVj)gG?*Z9cC~4FcM>nNVHW2Z!nB8hfgByY%s(Ff|AWzAzHg8NivCi!eg!N#I?!zxzTLfsX_xV1WkB4~0T$lxsN_m)+ga@XQ7pr`3IFt50=_W`$@onR$UGP?Ic^raHS9g}@_XoqMob>;w-V^_<@~w32t{!fn_HsPpk3@;j#TZfxRfDsR=Q>mj#+;SNYK{GkB3MQNe)88K*h%$Je{Jecs!k-Dg#a`{@_9|R221O%o)LI4L400IQy(0x22=Qx~i&SSGVGY;RmRry^d`7<pZGw%;e)bF{4?~d8uRDCy&pa}_zGssQ8qd}i{*(j>P*#7+Q{=K*4QNG%(BNvHy{XVJek5!|<k90nBIwWgjj{6pFeAmx4oep~3UBOGV@dbxHcef!t$S^dcWsQ_0iRYM`i9(7BP|r7?L(nKNq6WNUl+W^u6DmT42+^KQ{FzX8n*5q;4YvQ#V#=Z<7Hk%zUTdfv*+o*~)r&5di#6Rdjbkkm8j60cnS`E1BuskQO^z+&Nc7H%)UyFCg+h6s5~j>?QaF~(XQQdV(8n`3c4JO!TXMNvCKU&ZFd2zSw1P0t1;XHbr6TFPxEgkDY9dd=IGl#Z!(ouJy=G^^G~FYY36f`m)S1yMICfdO1WME+u}BAF>Ozv_J^4q|vWSwTx=9ndxPUIEN{Bv0F%;^dP|N|PRj70~iZ&Ba1mi#eARds30|I$C8cjkR&EtN=;Rn=Bjm3$?v{-Bk1SyzNL=k5Q7yyBRK+pgHsCtsc?TY-&#&wO>;g@F7A>EeEQ|R1m(-O?ddqSvCUzGf8m)^XwHo3-SnVF(`@lgNb>)38)hB4E0X6}MIM`w;b(Nen2Mml;R6uW1=rLxBzXyK3dji}e|;*lNvf(1!~+AHO0y+JC$&IuJXLZLVDKioOvtAHB;Yfqb3Ot7G{6m;$limEuG^JZ5ecjXcI>s$A{_flWA*o^O9s0QX!epU8k4^JBPENAXKcFDn+0{o8Wg=yJv;jde0-|yZHHEkYo^`v)!rN=KYrkCLB^GZC^ulClwggKS%o}V<}w!0+tM$W!2TDp)o;2+z)QaFwHICQAYCJYHNezg*Yk3s%(dMS5fG<z>}?>_><ys?O**;l11pO)(&Z3~|S>cn6rej(+KjWWfb#61GuiH$Y``71n3n76nS-3oWIl&a40g#$AJ90q@k9I!y)Gm)cPz8}gtmIIfsA+O2u;KIlLIH>@4OOS<eh_?&_aQYD^-Uw6kk}?zb#bOSO>nmsv{sFIQhp*7-#lC*zIZ{iy!8HjSR8r|loD$`s*XkD}X>EJ0W=@fv3;KpOgb;A3_q%~ZrY@mM&7DB<QZa89=h(M$mN(<rt_-BZq|KDojAK*<D6cP@ChZ?w*my1KGaeaH;nODP3nk9!vk{9L3$CwurO0fKd<<ie9NG{?-D8g>BO}6F@ynch?-=AScBKiRPPbpAr;=K8Q@O=qmC|6RMA)x2l1a?$g@7hGlc9RAX`W(^LH(dlBoS4eODf_ygwSx~HSwA#H_T!F^+NiUu5+k*hYVwc_8#<WDO42EliulHwA?d2S0&}M0lBo%@=z^o-DJYY&mh})$7A!&(ULP3sKHRtVhWOSt+epKSz!(isjzAkS61)bgK%BGC_n&dqZf$7VQ99~)9f8_yq+V;6tY{ol$XFJpOn%bq|8DAX*DU5jX>Wgf2BLAZg2`eOm=_^N2i;B2$NClh1{i$>OU9ZxZF1cdNPcHvuW9fVonof0$@T*jG(mxpp*r;ozheXk?-tjD#M<Dl;x{oXYr^&&XyZ{7zpN%nJRyjPP*P~LBPPRrw*A<8>$A3atI-3qJ@Qu!zi*Iu#kTD%42NKump2Nbc$VEbU45f4noJlpbQ<#UIV`}xDtY44Q2(t6CNV2TT)76$pJm8zwf>ffTRkf<g;>B#J<am*YhmWt4|l;WH3vv4tx65Hc${ItN%)07HpG@g^eSSyw+9-_=>6ud-`l6AAtLJyd?(cX^N}s)a;U?R3W^m&UjDA$rN5(*SvHzAa;3|iLiA{KNq$!r=u0fpkaybh_y4^0<E;1E|M$yG+?FDDkDnSmjSN=?{{Vy_5{>h6Virr^hW-$+!U>gidMv+2}(00RJtg`L=OVRG>_R9s)isV8izs*7&pEJknD8aixoGnY_XCVCA|pvWGc{8*6UrORWHG_j65}>;NE6UD0ia;vR)+Pnyfp0AJ?l5iM)#aav%hSqzmZ=7z3Nwi!o-{Ll$+(R2C0Rv(v*sgqGO7uj!swu?)yl;YS<-MUFH7#gmiKYp6plS4?ZfM*6gqT{b|w)1&mhOi|hi`Y^$RS<!)KmXGsl>dgS~88^h)^Vgkn7oLil_)7T+1SjfvE=YpaG%UP#r%_wQJHQ|tO`Yytsb*|0&B7g8UDE>#&#*X6!DMzQWnFC$IOQw9MIYff+1)g}Px&qm;?AA&%{SmqRQU6zK|7TbXaL8qqGS87p->iLnv6Ib4$f-u`RTwO$0UM!14ATIh(Of$_iKK56z%I<MJSOcILp*m4R=2WRId{Xek3Abiu7Or9VhGRj*#`+FO(@CJ|DT-Mo!7jPQ`;pDk&b=`&PnD=)@G)PvNVYH+m)5Bruy}zPxb8spuk0-5vqthRs0Addjy!70rHjPp@6~h=)MRzU2L0bX^tkYK=fJ?If%db7oO-h%yjRKR+fmdiFyCPE(_8U<uGl2)^iG1$FKvBYMInRQwY#EzWY`b4Ik22+LEm6x43iCecr8giPhPtdwt#z5&DJOcBYe^b2?7Tf9ZMzWY39WOcn{Hz^xCnv^#f9Oi;Lg&l42P0ZHM^U%w%F|HOvD0LLAfTe8D6GLR@n=H)!lV|7*{W-Z^AI(H<8CB?WS}NC|fv=4{kHX0AXyyg;5U%}a`x2%uC7g)_O%q%wBW~hzUyB-nULgTP3p{%rq8%&qf~3<A;_SKU=fLZo&cdNX2MgS6*dy;q;<Lm;UyUw3<cpW~%B*?aKXSDPh5{{v=+r0LdRAes^~#A#i|um5+@8($ELAQGO5iBVOVNja-GCJxENBfo-KCDZ+{u+lS?=-@{4Y?u!~enhI#h#KmbjJ%VX<j55{#(*tTTW>=&%F6fAh5>d$*(|gl?7qM^czAtLtfW7sE47bOuNo2*`JSgOJ2<%r>gALM8LNL&2DBf+tJ2Ob?EVlc^iupHnm>d|sNz_@s^CmSKPsA{`W80m;*j?E$C_e5gQu$fwn)T5WLu2=ULuRXV2^o)h9DUDQ`gDeBR*^4zErF>=gpo07K|TjStnb#ftBU^q?#^{(K4jR;_-l^@6;TtZ6rCd7pDm#<TOIW}(^p)!k%fLgKbNV8Y$R{*Feae_;BWn#i3XjWNkkCorCy`CPnM?5Ihlj|t0yXO_f{$Xjq7tOg1PWOiuBd{f~yS&jF&Z0hr#%9zPLd1#aoPs2+24Yj@na>!Wa-lXedL5f-Aq$!8iCM?81+HK}v|vYfHJuhp08gv4Og0aY0ej)dcI&Y#sL@5x5iMlteZlSblR<6OyF1iyEe|Kp<sJ0w-8AS$%+nd{W-U?vjFj#Bg;6wm2n`0)Ea|ZB%I;zN$eKBCNhA#<|7FmrO`fjrF-;>4A-A?(NL-BC@6Al8O|e5RM=B>c?0s`>OR#3~+Skd&-W1NU!VM1*7B#r;c%lL5;_}YP%@>#u2;;|QYY(F&mNXu_@@t>G%GXFL;$GNK^gG0;dcbvl5w}x}cxBDpSJX`8k368MFLKt0jOw3vCT8M3WD-1d;2_1~w2hkMkNReg`*~4jj#=^YFLO*TlzB>)1HoD{yJ*RqyhY1tIwmaxe{4D--21pgC;{8^XpDi9)+%8$^*J*cezK9?ULGxi4sIKTS2VU6tk83F@}We-jf%)jz8*AFX-S8XqA}+zHIJ7e7{u%<AVGPKlG;ik*OkQX4zSJFV+|6JSp+&<Hter~MTDalRk9UmzIsYtNliU8=og!Pkw)wD)f#CvoNK5<;<P<9zgeuhY`d2Qog!!Wc%j9)M}y*kdT<nS$Qy{(llfdi9I3YiC*`U9h}dvrai$-jNb#E^ts~=StZ||3qv{l@hPiN*k&p$oZ@7J6SICHE+Y>zmga{Q~DyDTe_>Xuo<~_3@m=fUm>LpLc3ddD1Z(?rp_c!KhPSGLyiw!gCUk(gEQ@~V1BuZm3ZmIy0OAtr0bzhze{t=J>vRYGi2%4OPlpheMP5GjJVKvH+**Y8uVEDi{xQr!De3@zpJo263b%yi#(kgl#&2{t0Knl_<H3#Om*t%i;gCr0zypDB*&|%G}^Zdonw4)x^=>^SQ9I~kCT_0n+qX5=woflgTT!A~h*n_EQSW<|c0dEeO^Ex2r2?u>Bz<6csop)wJHUrY0HU-69Df_rfwU~rh(poT{5EdL+TMfdJ#H4fP34<5qZqsh`=#Gd|`asR>`HVQr(4EjyYRy^yf_qg1piM+F{0x+Tp2!5RpM3nXi*E}>0fntyv#_^CCmJj^a1KL1AhIZ#=sI|4IZ{BQ%E5<)0xKPEKBrwbp|L;*`aHHeLIzd20F|!lgcF_!eYNrFkXe|0(k(sXc42Jiih*1f<Lo-ru&a7D8oow;9kMPY$6U8p8Ii(`MZ|S5|AXrsrq*n)Uo~?VBhDNM5Z7Y}TYiY<^oiK$wq*;T_DCdqR;njq`%-OOyiSyQN}jxPZO!?Gn`rYF9?qssVv8Ck@?U*#%=9P)vcYevr){%$#ORIL+s~4JLD!!?-YPVs@;EHAh#?$tHXwfgCNL)jz+vkc9D?}&!%;4ZSQKS}0^~S<7CS?U@oBMJ2_e&R92!<QhZZV_^Dwv1Delg>Nc}Kk@P47DG?k_NikwE61`A-AD~-$e)>_&-=$4F%XP@vr{~H6pVodpPlkkO&yW*1HkE#1N5^zq4qCAAc*-TKIQU-Wjz18e*`0yf>y+>C2&eP9PRoeXI5QZ)stBU30N+-v(BtF<c-YydFqb=iC=Q<8+zZAD=B3Kaukh$}nF}?xCa9L)`mH_h<9)00TH91bt;vU`A1&9bC@*pkC6bq|!HN`lJL+0u=jKo`sGdf+vJGNk02frZ0v|kkf{lX*Vcf;E<2g;*prK4}lCaodI;gcAC8?#1VbuRWC6#;}W00YkI0;_KI(J`E9jM`9X^rLd7=s_tQs!#CqyOEh@J%f&D1fgjyqZW}X$<ifj)eb-a*FQ#WY=!r=$t2`+P&Ec40W0<dllnNgsZ)0=5&Bsa$72dD=5mC=*61S*&A8RUJ{=st4j~2u=eEMjBX?CL0;fH~+)%INp&pg=x{nLu#Vt$tY5}>j$}2w11N-2>AcbX?GL*JDjHW*79hmwxBGi%I&r}jX^O{i6WiP+sJzGB%)<m76syEPx{)Gpu=ERxOUR54GS1=@I)enmZ6dK#<IqtBZs$42h)iz~lIxFxl+IMLI?1W4PS*-DOsh*#M6XY%JA~RI58B)_B)WgX#Y^R9AZ&#KhMNU+CRL7nw2{dT0V%LHClYFP|PA}MdsQ3E|x{ydxuY1j>+<NS4Zk&+`v}q(#uI<hPEiZ=atZ_T9Idz~Y{)$5^a{NSA*{tbD$Ry(IE8BQ;H^J-#;}4ls6Q1kXaJ~_H^YKh}5cmQ`OmySIB^05&ZU#z4=of49Xj&M~2+0Y>eTN)skrDH^y||YQV>;oP9gMKc?v6rv8BFkFN>Xzf@tFl?Kr@mX17!`%UF1s!nfMvs$7t+R#-fS-QT!M4Er$3?W3QRPdxgrGB*evKTVc+Ao#r(wIF*9@7@?9{yLrUggU&Q23Jp8+u8z#dMpx;AU#lCUJErd8D>Py6hD0%JnXeGc?%SmKNE%Xf4`O_wlGDJ1F3`{|JEs+}@*JALB6@>Z=0bx=_Du4Vc0I}4GC#`(97wGG<S;+a2Ehqjg?-{xInrPTHjh#L14<9lK09|k`;WdV_WE%lZ!*rasEQ&F&!JWsCiQR2OHE#xpm5=tHoO}<2BB&s2<U-JhZY-p6<by-pxs7PHF>vf^fsc?5^Y}U^w9NIU@PAV0ftfl+;Ka9pi-mvpTQ3h$WLzwd`WfENcLbw?6s6BXOV6r!4q{8nhUO{17;BV-TA3;N*XTktrHiB4g=FyhY7a{y>3@)!TMx55u`iB9<#{lS`27WV6JXksc>R3Gh8%RkID^#9}PF*9$P(xGOSLmE?c(g?@d3<C)F>^&mJlZczl#b5V+QyAp>DcRM;M0;RH)(PueSirQczV7~H(yPG5c{kK{60pQ0dktIx(It1)bIN;2)Ep{_J-sHPu@IJC#9)e*-!F)#g;*>&h}U=5@tD=ZgLRIk_hIc-;swaKqBlCAv$$((*;4xnkWy@t*S!-~%TB@di5G#DB!!6yks4Z8!H5=-Ul28N#<2h^^J!jF?qo=2H1ivp8)88QS3d4a~VG74ZGr}MuA*!=BxQ>1-cV2Efm6Qg<o@vEK_vBPXUsesG5mg{FA5WorRp(%dZs5M)s5!-X2mUz}Erd)~n-g9WuuLRm+#Jp%u)eC=bTcR*gM?mQ<e$=AL_a*b7&Ao8cAIQG>(nC|toYwQ}fPP8Ke;&Dqn;l52!C5>Q;qs+Wu!tb#iu8mVT(MOaxmGFn;S=~Pm|Pf#AmZ?~&)MLtyu&gFB#~)zUojF)1X^YAC(KS*agHzPAWobNh|4@TE72-~WRVS90l2)r#PIjUp^l_W43s*}CGqEkzIIdL`>IMmjmmWAvhm$01O79W#?R|*)|hS}z;8*(N7^^PkgAG<a&#(nkU?BS6}~Zz$Y0ZHhG$d0Z9f+7|0|$t*#5D`fmFnKX37Tkec}ZxN}+JM91EJADU@g?h7~%Hd)r(;tK464roE6}AT8hSoh)iuV2i9bbjsT_$E+lLDzg}Za){Bse$|Z`k*2;wNn_P-R-Zna^Z$J2?n|?+P!TC4{=QJr43=R@94MrHSYW|Clp=E@z4lcYv48W2s(6R9M2<4HMZY~?Q91Se0Rpv`_L4KCNc0@!a1?oNhU^s)Qv{+aFC)wPH?f=CNg}QOS+3>h1tS@M$j5qh*saXxPOq)GIBCgGvumXvLoxVBKRS-l(Rb^Qf{5OdljdC9)+Oa5`v?mwME1*$fe7Vutd5}BL_FiQ*n`cQ*W9R0NO&^L(dFjO0k7Z0{v`i2{qZ2#x8VI(uJmtfxUD$7p^(e51m#9IB<B%{JanW}cA+4$DFBVPwi{tzi253*w~zxRk+-kpg&^2D=Gc3DYidQ7x=4c90}n@4`ZPLFF^7A8mfOsBf2ksdM9pdj$_s&e@BIzAZMEOV8~xh!9W>v7Ji8PeguZc>UF+Gx2VnvohQo9rIM~8wjJRnEmsK-}5>ZIou~Iz3hRAC8X#J5E0rrJx*?pYPFA&9ZXktSL>&Iud5<Pzh|0z^cOM1v*B8w}I$NW2xFt&piSo@IVCfl@8MHCksmaX!wu1dNSpniL#YW9GUX6M(=)22a4>*~U7(4moc%-SMwFLz0gRk<Q0H0p;=ABcvZBLn)y)mZ&Ksn&58G&1KJ8C2?l4p<XSN^aTd)7kZ<fLIY2`s32exe((b@gzg?gCHqv?iSuP^fe4IM*AQ|YY36r8BoRZ%y~W%5uKEME?6ujyipF~pXI1`(ejsK)n{i%7?r&5N?wqOf)mss3sD&@rLA3AeY6CLz%d=rkxlmCEPE3l%%!s$3im@1KO|9jdkd<&u%T_bhnEBg-dE^a4p^EOgK&Z>HAd!z=t?hs8w7{khqoXT@fN>;>I)DC4r1V-CcW!$t&KL-ML?ZPsVdV^`_eRVE8^0%%!;ZVOO*?Dw5yNJ9RG96v0*f>l%@Y)N#?+F9&9~?;ZQs2C{(aJN_T!Q7E&4J4QW9LaoT15YHc8|HAqq#;U95Am7YLFNwo~XbaLSP+Q;(}*V25z@TJjmf~GdWfn2~|AZy#FpB`K9KKB7-5Letv)(tIkw&Taal}*d@*e(0E^@+q(2T{~Z&zCpPof$qW+1soJo}{Wg$^3Wi`51`6u>W-tp!U3LPChY*XAwh!irEn0(@eaL-}E(IeV7}?w@kwxmaNiD-A`;2rI|EfCOj{YnKYB(MK(l>Y^KrJ3)xJ|y(Jc_d1?WuMWPE1f_T5%Lhdi#!-#gyW?JV2ovfz=Ih7Y^@=<(Fv>Z7S#NU&`H6OXE<D)6fD4GV{qWJ$!-Z!zp91Rgc70KGI%BZOM#^=_XIT6_4^+uu`OJlheFA61u(hQ?k`S^Ms#0nJ;2YGKH*Xt0GiQWWc#D~HwR?g*KYrisF65+KlefF84m3LragFW^@QB_N;olySl6rlT_v$V}|U{pxj1@xSX+qUPO#R%p@2L#}Fr6Zr|>5p4p3Fqqz^$ARhKog*$rL`(HYbL(Bg9Iem(7)~{JCj%kQbCM1Gsf}B=NB;@Miij7DH5N9$L{5l7f7bHbJp8Bx@2-jf}|AeDPtXH1vRz4P({X>9=#gCe1~`MUGoHodsYJ4z!6Shz=~>iOL9@ZaAb!8pdyTm!AGTpSoi?BYh87?4W^8?kw}kbX_C>_r)jTxyI*Lp>f*h-@}<xgAp<J3vDDB;fik=wi1D?^=voGo-AdB_#B=6#-HP?+f4Ju*G9w$(ip<t{D#CR_#hoYW?gfUWatAibvQ;;x>vtO!2_Bd2l}k^4ZdlxG%@73#Cn9?PA8p!NNGX~Q_)HT7*rS+!>}Z(shhJ2w4{6kI_Hv)Di5Zo})`l-$8pEkKrl<-VV6fO3I!IdOwZRd}kcIYXi#A8>4zmg8iO~*PgkRX`xi~H1VIT~fF_UE7*@^DPN|m37dK{dr_;!jmj<Y#=-=0R|W>a0LC=Y#z4qa}1>|-c7V8}u*uO`<aMTCvfN_rvDfCh@q!^sT?adx$7$yDTBZP^&lT6CQFjQs}-QHZt>)tpDv>@EC<Mrgl8f9%9(wn3U)m5Bt9lRTXBY8B&-H^z9*+-@FVGUsXGka1S4g2DW79N~5<PL!jsbdbw*iT<e1qqj?x$Y3D~=7QSc?xT!%AJScnkuOWC^A7$ne|u&}cXyxr1_kdG4wmQFH>q~Bly1c_j_*X(Wpqj>AyzOLr#J&Hd+*mP8R3J4=o6sPe?WoAz+jElY4Ka*i8zlE)-r3e(@{Epv%I?hX+;5rE7Wu-P<697-*XLK<e18%R?5ct@4QQmcX&z&q__@6xgZ*UUZW<vSQA@pb_S4kvU_4EAP;<};TXC`p^AD3FyXxnxy7|q>|k6LaA59TIbF#}79v`}>BtGxN{0{$&=-%IGhau|ELfNh3NX7;?Hh?i90<IfSC~0V03(rwf{vwy+59|3BM0<35}GI6JT3v75<2)i&Qz(<nVOoTf^5)%pxyAJ5-pP&_EQ%W^`{BNQB;MZy!EsYzuKgV9u;g-{c726O{$!5#JY0yMuXF4N2I7gOvczIY)SQC5$L4K5J@?yZV^ujmy%S^1VyRxuy~tPS>>dvg?yy_ERDqWmYA{X$>XnYmnvKm{f})uY|Lz_f_zk}DW;_ws1~;BR-t>=spalTuu$MpjmAajvg(dfjWLkvo2E?_mqpyj{8D#R_(3t?+LhbH^1gutV}jP5s&&pjaHNPq_LRVu<Z<3gQfx2MKqP(j;P&(lwH#>y`id0Ud#fUqDzkfrmAD*gK;(hhtDs&JMNt`)S@L)iSOgptoyplr>IvfbEm$CTs)_8A2$}3cr1F7KrZxJ~E;T*Xw}+{(_bJIDS$)e};ejXMh_kLz!o(Z(Exiy;ku<5R>Yx<;M?NR|RwcTgfl~{#v?RKWfC<~k9@5)ih5-P3kd2Cq4xnakuu>A|bK~_or~1W@;^=rok(kt{tqObsj^Ia5U_9d2If3w@&E08ovs4BV)!YYvcKCoi8&dX#G_u!vtPo_RPvWay5+t)HF+z}<4N^;xTKfffCYAGZkP7FbR+|6fq)_YqtB)z-nkog}v1S&z(kI2(R2F3M@DknFlUr9pt&-cmPa(MtYVm)h)oj`V{qN%*6E6a{sA#pMjDZj35FsTHhNTsO>XfFEBAcI-J`Jn#|5$bG+)zG2<@Je5R;jTggZ>2u`8(jh^L+!eh5jkYiDevLoUHXIi9HN6g+AqxJ?$SY`IPO>(K&T{5wx&L1&Ohed<QrPjIaP=1B@S9393*szzjL}cj|D;gi_UP#`H4LXB}KY&ZPa`@w?_CZ%;1~qDs%n>k^LEl5>4aB5`aYsMNo?Ux^Q*P0Vhy%$>1|{Fsha(;>nOZP8IF^i1Kyazxs>T$79lPVQ_#M0Rs4Nkaf^YhiEfV1X<JW!;%8-%GwSQnMw^iI@aQr;c$Lq?`bFkZN4h{F(>Rt?iX}4@GdEU64gypgyZ3AG{+yIj1$Ec0x4)f`50_)Wym-lu<%>qsfN(+hWq1&6Cs)+xgEh6G;iG?K`H}fBLu-qQ88Df7bRNO+0u>PqplyQ|vPMobp_{wm%(^M_ktFdu1HxpX9nKojCO5d-LOTj{PjbRQx=h3+YnOX*L24Dhh;UCU<ZxUuUQf;WN4jv9REsU`LAKD<02L?puH@tL#6D3LQk8XNt6^8Utn6jKzYg`vJ{bYBH08EN@92q27waNG+aNvR)WTs6t5+^O8R<Rtf~;E=^^qduF%^Dz8Q2Fkv_sjrkmT07I#+m~@2KQmgv;-z%a>zA(A%(PD>Zj-zqF3BwRSMKEVtgg#V|Xk;!AF9i^q_!!QrDPb4aDJ0<oM%3+{7=sqQZ?<m*sw1t!e8z1bH)WymD!H~Rd+f7GHqr)<C7$Yp1b%jB>#)rK#EWa4^rT+_<kcjY-U*0Uh<Ev*l4_Zs<Fz`Du?r&{u3fk>MHABR!M<?O4YZ*`&CI>XqB>nzMSjqcrrWt=39j6N&d9luBGCXDjc?L-BvB<_C5neO#%U7o+UG430LFkQuTPQyp#B8Psqgq$`B~9zA<$cYiF!TgQY5zhD~5xkoh;~}{$X@81&9o#iql@w)}6`!Z7f!&6MRkUhi)}sA&}{JyM7BxhqIapGKmXtYsVNdh_@=%eB+O&0H#<)?4)+WfZ}&xCWu7P&9<~$@33)7pi8Qice`;Gy-WOwjnU@c>5{84SDw1+T;t#Dqil)P9O<LA?J&T76`#74;L=t=&AUO7+5_XlG5Jxr5ynLQ_${No#1Yq*(I}|0&DBk<lV&@AN5g0inBIdNt}MWb#w>6&Sa(IL5Z$>Ly|U;=mA!%&U42RN<5l(^1lAMze$W3@1x*Ua1hl%2qBeOYAHe^z2aA;pIAC)U378FuDjLMq4HjTljdCzG+is!?y}(9`3erAtVHKPLPNafi!qO8}At@LHlsLW(3?_C__UOr_;78=9a8eyT`(5wJYn~TL?^k@Eu>{*qOgZ{N^;r7*@^#Ti2wRhV#?Hh;k^2RDv)A_M#l<{J92d^rgcEDzI;D+2&q~(;VK)S=DG~|QSsWXR<uL~Iq0>b(O7q;*Rd|T^LRR$nFQ~{e7o&{NbX1|%$zchUOG)8Q&1e^>MI43v-Fq#89HL`w_Rc0~g(U?V)Js$&2KXk|T^7WxT`^G2h(T1->H#a37VJNi<<a8h9tF+gh+7&j(m+U#E>&?Lu3oL2fABhDmvQAV*Gei7i84Y<+%XX+X`E*T-gFo({$CU7Z9Q{brFYTH>Q&Z<zEq@19!jKQbp<+}E&vA;Mq&7xYFA1CJ1tckRcWvauP%dEuRtEv@vitYYqU)aXnPpVnoY?wlc>N74iY1i0emnJW-QH!M{zI(=M?b42<pXAEjug`cG!qY;<bV-+r7K(q-91g#<ad2pCnKpS}I|NLcMQ3(DGw~sRdzjc~OZa_Qqjca67&bt<9zM9<{1HgJmm)kk}HvJNud~g^+L50YVl#@dq`q0Rc!Xv$7`Ab>L#7OAKx2iz*@@$W%zdZ-7jm2{yZ24(~KBU|e_>Q=?pi#%}h-uv-12>DpH3^vy{;Ho$E3hjty%z4q3y6ug0N0cMcWWGB)&qJ(lt&B!GG;i3m?xoDQ|#26Wa1|@I*=wq+z#YdiQCkolyXMVEPe^!fwWKPc^LS?{~AbM0EaiizAF-+DavouP&F7w)R3|WaOeCJT3Z3dtmwmr=xuP$NgZA2@lIexR8;~rDIXP>2RJuY14%at^~DOD_$e0(vLe4L>~2%bIha-_3(-vA#*%L^a<h_7wOMRtnRIZ)(XnjeI_DeIPJ>^a<l@zRlo1+f}aU!NCiV(1~3-F--1Mj<TV{zC32hm6nL4+>n=Nfh%KVNOi;9hy%i3Js1TfQ}q5iee0{O2vgHAV$oB<rHMqEmYC7#gvhPcpp}aN$hro=?YrL6qVh?kAf=dSrGZ4FXf>Dc|G3kE?~gG!UmKiBIUuEBeC2cjr{xPcr<mE_vEf0B-Ge7D8}R4@b`+62IHj<9|<pcWZu|lwwLUekJA0YC=;n58RKj~W?bo-;J-E0x{i$tDUpbZv#kFYTK;m?BZ#Ub@UL)o)SFSNVh!9rM21*H1LpP&#*mvRoRNb{ELFH{?xY~Gl;@FS!LqblNvHvpgdEnNBqvKZ9X;7Vu^{6|$Q$cb-D8W2VYw;bc7M%8z+=VlwN>WpYB>u-Nj0{pXRd0@=)shJb{(OT?5dhAc5SsheqNFOI%8fQcMe$p#MSGm&suUVYGlZVOY6M%<{a{+<@fbnt(~9IRm<1vqx@Zx2)}#}vCg`s-dh}zFe^u!m4EKj^9}riUK3gb4-Zug;jb*qTz1m{69Xz=B`k#Fz)CC|G_9a2iin|D#G3den$g?uaH$!}1YM>rYa1tBn@gjQEC}kV_3*_Ho<1q(2|0Pv$Y@8sSZ4rCcJpPe`m&%ZEVUJwxw>g$hj*0>EE2ZY$O~tPOxdKDlh7%{4M^E{T(fK2;SQrM|E&^5AM8|CsV@r0uxd6}nJ#TY?JEHQK4*=l-j!@{rMNC9KY3LyWXiWDzmSE71%&#=5m5K_2i;`S`WjGW-^M-Ch$&qap+P^BX2XjdoiY-M4lE&=U53sCt#gj@PDz+YyuA6fPqrN_g^P+KJ|trAVd3t{1~WV&QsJ@HZEc}k#I+TVeFo>DOObV`X{w^Lq&XFdgkO9Zn9OB;03tp=Kjq{%IpBo*ehs8hNO<bOGoxR*<D5i+nkIPK>51nxysIY-mcb~Kz?yUxzZy&1PF)FGSm(Zy(>I4s<Lr5^z>?=|CoPZ!F*)WD+&;PFGNAmIj^ykmc~aylqf$|xdm@d&uZgi|IOtI;034@(OQA3a1P!&qumkS(4Dx3qVdFUE)x9$E&v<MB@Z_$mg<Oheb(AtVckI$w<c*>JU5h^yAqz>8?zQ9lQA^PuQar?VfRve~)|hPJXzClk+(yGb5KQQbBr&6u=<xi}rFo+&vhiQkAabnJ<Q9h)#4PvcuM@Y0oD8ZEpktI{91q=*i`PlL<#yzE2m7OzqCr1F%g2r(-C*TTBj|3y_a={gD3pd^+|<GMF09;TfBfR;$WhR`g55nuiVZriiIAUtw^`bF^-O=~gHLc6Cm8E8LjMJ5MxtJrN*OO~yZ*#4J8~L^s)(3$<FKsMu`g7S`}dlrvE!0IY{8X4lC1porOuRDBzcE(Y(ArF1LUFY@s8f(u9>_PE1vkaQ$L90K^6k;*k;}&Letcm(eVi;RXpq&rl{6wc!1Oa=2H|>N|0L*rfDV!o_R=Xpj;A+LI&&n+f*gEiF07JZN`C~rgqFCygB-Hj0YMgy;6KM;{-hTO!(=06ARl$%uaScF%8^_45X^9vEAcu_`k$0W!^AJFmiAW`EE=*3k-?eD(W=+MuUPoIR3Q<XL)Mwae2<gWDPLT--z+;%)7^em{{Tw4hUc+JIsLOv(rX^B@lTEK|&5-QdX*h>vfMuE~#RHlfr<ogBru=cslByiBKOf=LtU;9o&&aEkk|E5R@yFh}ek3VHSRy);pVryaZGfuspi+#@r7?I*8A)k>;CVlo<xtbR01prlpf$ySihTG1fv0A(r(IZCW!6V<${Vz{en*I0D3<F0arw?bvToaVs)wK10sc$S(||^APRiuz+zdWFhPjAsDic?~khx>UpU)JoWsp<OMr)8e@;dzuP7_ZQ`D^2a*<C9Rj>czA{AbKq}fC88%1(9kGYgq@c)#+9|wqWg|oM-W66Op5QRTQwO<~a6Ffv5|2H=njsmhE!!1h0-x$o1WINL#^_|S!>zE479$oDQe8S>ok+L$nayBGga6U=R+dldmeSrUGfD7(lWyF5t?!T7IpcYxWxpf{%kJ~R|E>K2EetuPk<c`t@-9hEcP_!FT35SWGIwCPW6vf=kF|~4X9!z#e<ZdHmzcJg&P!mJ!Mdd)HXHt3c0L<?{*G4cEuMH$FUY<JS;urW@w!E8&?}!ZT2dSgf7)0a80|aUkt33teiG1Cc$|fr9jxi?LF64j7c>F)M|TJYfE~+7-j6AJJu$NjR(7<uRXwI3%03W5^WUwz_<7$pIfIpim!|{1`7+F@eM=HV_-`2#0*gRv`Ievq$DK;`n<C5Alp33CAZ}CD*W$ORBnD`qf-%A<<9$j};8Hjga=Q1-psoNK?>Vzt;SQY@0;TQd`UgHJPKZx5nAs=XwcWaUo}^K=_=eM%W|w=VLY24<CWyhTta%8xHagZ$832({e27$9A`t_oAw?NPP@&!!CJW(fHsHAyNZo3*ryCHcG4?ZP%<^n!n<&m{#qM=&1SS3BjLrRfE-ys6TQtp$U{^7T53~b?rwm@%y@sse(_wk}DbvLVq_r<#ZiYq$!EhRF#&3jHPg}@|DQp~SjT7vglNUvy2FTB4^xTfykkX^3Q=EISm!wd0CtAtD+@rM{k1EIp(DOkEGGN@3igC82gR40S{Y1N??-zwEh|Z2YcWT`5XVI<btwA;8pw|EUegx9Rev#!{GIQU`bsIT6#==p1X$22DlH$;2()t`p3vqX8q3M1XJk&q+h4tGO{jk><Hffa7157&t*s#$yQc)9qvRaB}8dEge&r@}Jr_S<Lm<H5oC`^)gql-~gL1|X4%s>B=q@$mSEwPPEe#?c-8PGH&Chok?V2W5b2;EelTRz5cy5t!kaZInMRvB!sqC})bqKnmOT{?ABNXY$A%aD3C!P+Sh@tBmmScO9xrW|y&m~$|C0qT)Yv3a<m2WwYfP20+vphoiE=MoYeO2v4IbqfP6``_|17N6OqD-2lCG?QBvt_p-I$5(qeW~`c7x&$?0)tsHarIVBeC5u++!z|Deq_}J`?rn|O<ND=Hok%kABitk@ZNI!YiZQ_4(lv@enSCVD8}^>`!dz2M_MR{@*B%}8XoxbG+`P(|SXouzUK&~H!dgW(E$yDe@KZP`iMHxKS4kE0OdY*$W5`J*ybHsP{i>y=8aF67o>Q$fI6rlCJ^+s0N}MZ#oTOaNr2(l87ec0Ki!wZ5TA(+FTD_2+fiT+%kcIybcin8T)`;CNLN!D@YNaQ-A3)762&|9k+y<k<WNIYyzlB_t7F?s!Www>6Ntx_k?q&(Rs5W4H(6aA&f+0e3N;&CkJ5Y2&Gotg&f88#Rb?BrvI*peXN()tq^UZg?%9d=O;OoGZg;E}q&?+D1vQN^@p4&>nH#LBnz4ZEdB{%l3f)%*~$x>S%A<>%E<>pBxox@0(=&!j7^eo$Xl?oDwnl$7XMD5V;2qf}22O@TJ$MC0>I|x1QRb$Wcx|`@Y;APItrkD)EHFKX+>suDKG#x#6LRl(rS-ffd8@6Y!S=^#g2Lt@N8K9Eitqvb*#=(x{<N4<ajcZtq2ol6qWMV^tI--AG5os#a5EL9(v339%wRG3`<E8(Mn^%f7RUZ7kYfd*~b%Uhs*+Se48Zyn^@Qd;KiZIxHOG0^T24qNgn*m*iSo8Bcrw7Q)+CIOBbs%#?G%_Xp=N0_ID?nKCC8U-$Xj3{dI8bH!F*#+aei#>kPul;a0g;d+N`(G154K9cP=S}`Ol^St>Q7E!zxAy~I?k4Ma77+!CCW2)2iA%EscPfKm4-=SsigMxe`@xp?Wf~hhFWmbeX0?~ePdrYtNuh)1?!)NXL0lirFksmRp^IDSye?H`K>tQJlg23F5WIJ!&op040<&@=sjN-^!6+Q>lVn&)ithFMA`vP&>q2sErqkY*UQ&BCnr3+bR)w>u#O~?Sjt|+_=kuGws)V(9Ab8bx_3G8sBx+`ha4cosmOBf;mtkMw0WWyl;dcw@>FK(IkLQ<(uoyTHqaZ++5Ngn<Ixclv)6*F^U}R5OY#?+2XE{VdQ>PS&ZeF10qATy1ci)j5ayjOC^_XHKFD?_UmAT>>}Lpa+MOa-psgmw#DrMw--nHL(t8ER0KJJue}sGU*}~*%PKHqICw`nC#dJ3E&FctHDz=n_lO%+eS3mo}X)O2kpM?WICyeJ|s91u8mygmmsceC8&`E1`%8?&?3J@&yfLJ#1{<**K<4<zt5Gigc5tJ!hq(V5Ts;XWuhnNBP%$ajek#;~q1t!!qjIJSXz%5IE-!Fb{h}H)kS1=Th)E&j!<DCl5c*JuF*aan(aL+t;3EbCLF~n5T%^WKb>|EcY&;7LAO+!W}9hU#@4c6r1{#TobE!sl3_cwrVS$#-Kux1n~L(D#?#t>A*C0-F%Q?C)eeu?W*=(P_~{lWCC)?3vo4+bmH;V@Segd+S1%%G=_qFx!p_9gR!0@2t%qq!*^F%bP4QL~Omt!E2WWya1L-%F2$iJq?CoOSj~vwpUYJ3wW|PNo*`i1>h>16!oblhVq1`Kjw>!me@X%Hu~#YY7E(O34!`c0#ma&2&HFo&09lE#A`Q<h;;PbLiEP-r{h1?%>YCwJ7mh#V`p^p)gcqtrRvWCs39o%(T_Fo8ur<9hJ5=NJ!x;$j-WA=bJs83y}FSLOE?x5ny1qUz!h?C|HfVtf*-1cN*__q4$WAS5+aT)nYZ(Phhg@Wb#pm=q|bd8es;l!tTP7c;EpQeWL$>aj_qsu_OtICe)noFdDN7?f}%WBH0<auuAT#XBb;2i^7#eJDBh)7<=Og;dHE0C9<{1j12LPBd|p%D|jM~v8w4X@uaY^R`#^{@THAVA=%z`a~1CY6D%My8Ta4SoyU<^;t^`642@U13R0}Co<E;rB?{srMk(-J9<&2)@COl}0+1laR^BJc*B^x30KEFRk0`DxO`Q9cBaN3#J>Y&)6DPnd-)yRINlM;MAR?*STNaL+z$CV2rRQ>xJBqDFl<2gxG+~BjG|v{UEL^xM*g1dZN(7Dk5t2-nvR9(9D&%Csy2g;p?@rp&Lt;l2HmW<T3Q;6vq)>sTu%`f7IE}dP8%3dDOdzszv4lLpT5Z+>u~<X5?V*9bHIp;FPK(WrtW^_2_ntV1jciK;=Kh!x^fJf;=Zcj1jI6zp`kG$M5@uhKATa!LW!Ujr##1)OkO;oprmnWO&~%b!kq}yg6h-Wnj(Rj9<+cG!dVY{2%l>4R-3iondPW08j14PW1b}dN5Yvy4jcNHQ!ylvB6l`Ej3nbng%GED;xB@}gVH0L=Mua($N%Qu#di^z(9GWGS<lM4F=hy+{b(o{jAyJsewhs?3&p}<&NHhEL7`GwRN;p}aSW;toiJu9=zrou(qlvMtkEoCoQ${u<<~-}i5Y|X2f(B$vR|dwusSn77OR0}MU@+!W1oihEc~;@FHC8(CVzcqy#SnWS0^|=*>g%GrYj|**t&+X1;`qp01`VEiRf;3`XxAA1dGm^^>Yg{tT}`5bM}fq$m!JhBq_Ujq(BnhC^-W6qQO#hP?A;m{>dO7Y0%dybc$w_5vQl+k1h(;^PZ6Jj&6$7wr!NicIi-Q+KX2ko`8|dFV-g)6`Qw270ZF)*d?9iVjPi1(Ifm?(KIbRH<SZZ+{WTW6`W)Bi^8~X)4n(11-5>=qT{qq$1O848=;Ext!_~pG_}znKz~6}8HJ`wjjM^_**LLHPS6QZnx$^J&?-xlV)r97@k(&e%!Rgu7xvCD9U%F<6BX&?FCI(*kk%kb#W^Ad!dNbvUTrQM4)|t2czU_F(mR~zxuKM+zV=IPnpMoP4IeLk^A7&Ihs5kH}<a(iM9*pIgYOd9gUojkzpLUx+`_V}BaeQoYQc`^yVYgqX?XSecwy{v(IF`AH_>c%%J@uT`T!w$|w@ltGF%vL!>R@2921v2LgHB28MeA6=!DRfaj0nA$V$&RO^y#e9g%MX|C_Cfh(xUF-8LbGDYhe2w!6CXQV2QC!;w=^_tgNBD1~4buhvFx71^CUVu+6P$=?u}S{!(rg?}JH)VJ3*=rP>AZ0-v2dNla?B?Uex+|Iix$Lw=Q*ap}8jk)rB#8%rtWX$M4=>39+gH#2!mBWj>^$0-zViJEl*2Np#Bx5dgaF`}}Nx!4E5A=7*(fc4}{Z$-1pLnn{baWUAmH+X3>yBM8}{9v`su05X}{|8Tj18URa5;uK3?f6lX)i$j;=pdQB&qf>j5y_v>cMtBY=_9*OqcabnCoS_U!~1e;11coo?Ob$BHHPeh9lH!7L5(>HCh=}n`Dn;{a?DewD-y=GKphy$R#6eo7&NHgzTl#8G$H!n$w9~X7fTdNAO~;D3DGC|uWz_Ac!mJ3T8q|zSv28rsdNe|-(2wtar@hxe8FK<1aOLZWR)dGr5W-eYWr7=Y8;=iR(K$WlXqTDZ61JKkRYFMW2;9;nu=sHO(?x;BULdKLRyMoP8l8QRn`360i8-YSsL}iN3Km3`Eu{X{v*~Qy-qaH>gF9ByRRe$Se~Z^`SL<rI!*x4K$=$UfXs&)faYNEurt(%G0v7`9dPMrQeBd>YzVH&A?4Chh}%UgLma_*5|LF7D|j2V+_kS&8s00I=nDaGr@Q(|=#|?y5XLZ?(r{1XiFXS|``bVm?KVGia^r}SM+A*Ew%;jorv>Ub2ItM!$IH}Rs&3w;Dp7;|_@*TfW;nnCBWpjJvj8O+hraFv-flRmi&$7;NZ$;yyB|*0ex_n?Y625Ch`>mNG1-P3YLjz%^AbSP$~w}za~P6dY4?JZh!0#F<kIrJ_}*QnBM1RpipJ`3gv#$i=2X2S`NB~fF#+esLMTh0^Tla&c4JhGx%`y35WZ!)Mi@8`D2c!2n(fp0bE!VjOpUH!>jZl-6bD5H!{!ReFq3y}Rv5!}t|!8$a&wj=UZgxv*xm(QOJVa`pl7(S9ZH(>f;P$PHxfqc6)YOG@m*$NCG`!?2OKTlPxUmWrgP`>9!jWsdHLePylPa>;#%+SpjA8@S~M~9Hcxhe>YTJ4%I~0JSjo9&E5&e)Ny9-&k^5}TH+o=JZY*dBxH{nOQ18cIpLDuW2Q)YJaMGn+20L@QtZ07=_A8Xb*w(3ht{%L^bpoXmV;5#+>IhAtP;V0E0m>QMt7;&jmZRI?$E{X?xsSy8dY_>;nM5QWO5$N))-qV@u*2LQyYhgiQL#GkktH>W_Vz<@)#g(T>{=?Abq)*&Zl;23e6j6pjJ6Y^UTQ^TsrIu;j3Nf_t{0tWDV?>SJS%9oxEdVm#M=9>W+&hP7^LoTwjYhOk_xllfTbw*LY=k1alpS<lyD{uMo+>6b!@;xGh$<;kKZJ=Zbo&Fk!+sRAnG5$?+7S1=@e!BH(=UkKhxG!VS1zPj?$r9IWl>YPJpl%K0~oqm#(PrXo8df1n7nK*4!^!KZOUNbi4Jrd5|R&U9fq*Y|7Us-BS|$xteO35|pNv9!vT0r0q#fWPw;<RJI6_-1#!=8Ltfj@$@b`A@Q&f+r9AYi}|&nTYnt@9hT$cDX$QB?c{n;!v|5M8aR3lgHv%7AWY*@4C9(nzjB>nltiT5FV0{iO6c>X-nVFiXf{&D9U@2!S9ybRe%`BwEy(H1s&jMwKKd)DBmAu8Y?7<f{*{0;6>(trmVW@E$Er?2rDiX3_O)>hmu+S!vekmSAnQbG9T*7ApHBw<cL5T6hinN~%+%h)2T^)yzsrs-YPscLx#8VO%Kb{eM?L$gs@3j92@(5FKuGY8?PSxC;=T3`bW5Z90hB?Qmm*LfWK{vb@Zl_ds*bfxP?W(YU9EV=x%0Vi+SXtY`{Y2W%GDCm(5)vgAvt$WI^yq~KtuXajr)93fO2QP@G}P!@R0&7DHDS~GlM=aS4n6P7TX;`&%Km^HgM9>$h_<s^8Pb9Rl=5cYHu<T!ZZ?=4CL?qqPSVFJM`8SkQA2^bg_RDn#iGQq%j}^&ZEG32mFu;4~S?8$UIizGL)Uw?drDjT(bZOeVe!cc7M<?t0isIf_|k-yg*0jRI|i0<B4gfDi`!ibCD7&^{(6&UKTRC^2Myn&AplJ5y!%H3@W}$QTC0S;y?ud3+sjs%E5x541B?Ta+kEYACjAYDWB(0U8$Wsp1I!=>WPG#v4JiW|EZPaa$dP&U27TM65sm2&ne3gZE$iy{$|~*zgc-VWE}_txDS=4M$mT%OKX(3>+oVApIUM4i6;~)rI)gl1Um9>we<c>wV!q>dnKY0!Jy?MA==W04QdR4n)Z4Gn>=OJ9R?#-_`yB4PF9`Wc_;o;Q8~C`Y;_vF6Z``G-8l3UFC)bhK;og3c&}LLs`+(-^$@hOY6{R0<h}adjiTrd>I6!!`Ax5AwN%>0kTQQ~=QSR`EM^=Nr`>F7juUHFCNei806)rv0s?OYVyk?H(W|o)rERiW0mODBlh&fnbS0AvYRobOL-sJIt-=E~@|ZFoQqszlqpk`4y`n~1McY;q6of!HLFN$OE$~7wYnzdk&a@<rmGSAi#)hq;#4D4OmNnn$;Zhr!bFwb@6bNFC#fokwwf|hNc#c?rOJtHs540|*<qE?rCuKl}@;tU14i(`b7tYOibk`Eg#yAE@!#!ba5@pXSyrBHgD5y!ftHBhZy8y||R?PT~GyoEWB4y!F(9HNPhSVDI=(w{%O-A(qMPbc$AKb|TtqkhxR@q@-;@MzI;8+%QkZs<DHSa%9V$*v0Xln`!*6L*r5Ht9qratUvKXTJ`J@pq6fapsobxt|_G`jmRUA{BsBU&a(Cx)nweemXxaM+74{-Isp4pMeMK<ALc#yT~O!|wYnmVR#uIU8V!85q!?w@VXd3m~=<_|ewYG*OJnRY-T9_OyYsJaRmUJm3Wao6+KsEhoFaJqO9UB~}V_LLFBlKMd~40O|XZCKPA}FM!N6VWH;Cy2dmy8^<{frU}4Qe7PjetAHh_5LX>5-*y>xfJQiJf67y}Z5M<FAV+%&7ey+GXV3(}*|a0xJ%4;Fvm6Q@0rQ8Lq9GtWWOIpKKkc$a_hqGr+SY-tX0gsq<od}Hn!*2q+y&0*?YN&#oM<N~_Tq}}XtnDiA@Cg5P$>FPm==gLVR|hA1>_?bSvB<PxJ5vgF5Fu?CL1Ap!V*umYazw7e>in*8Fvoj?jXn7@zr^2T{33}m;z&wr=q9E26qWjkt7-WzGj##mac}VmSDP3iz(}y^@4xwL6G?JnaXM#QM-P0HuBLFfs;MCB33()mGCvUh-DDi#{_d)S;AGLRIS^<0I?rtFDP&HD)A&yLb6OWY*$oGAsJup)Ys58ttmx_W=ED)(!zlj$sdxZ%Lx&fZ@g8eX-P-0Zj+MsyDT-&l_YXNLT6%mQ}>@GnJp*hi*o+SIHR%xt+kHKWG#(u9w@;)(Bc4zrMukq#)t5HWLr1vq8K`EY7jNY6cQkOzmh)PufAY`p{ntB=Hv&xXCZjwT1{hof#$LUN~5{dK~BhLVdK$Y9zBc>MtVeCUzwvtWOZMgYmbZFC)r8c1~bI!H{Az1wK#^S2=%e$f|)D;xKda7e9CgiN-WUR{7NcxHXftDz^&Mm`(_>tDjA3R9~IKV0_+NGawkn-y1>4G71kPrYqkX3ZklCT?%paNi*}^iQinQLh~^}*)(F$3iXn!hZmvnN^C3%CmO^EdMbQZhJBb6XR}d818^-^=n2)UB1d+zvC8oDln0vTGi#Qx3i6rE*>*E0srF<YG%nA0htiXj;#2&Vf0asI*5tY_}jW>onhWm?*492XWI)<<la$LcAZwx%V$S0xW8NL&F4FwU24_!Qmg$heQ9NPf5zb**v*5x@F&p)e0_a8yHvOA@W*yWX-k5$|_EPrO?D!wg}$?-5UA_mz*=t<>6ZWf1FZ3=xIcD9a-+od_vMDK-18_iE?=J^>SJ@e?HNm}cKxnc-9goFN@y2YBRP8?wrssp<$Y$~KeN|==z(N`9B$r1lblU7!qN{-pfd;xyqTTE*Qk;QWljEnJ8O4Y~WNyOmi9AL)UBkp|)l7D&hND#m!WM?VOzgcG@ghGOG0I=5iw`(XS4Of&>#O#V!C_^=npqt1lTupD<foV#3B_1P_N$UJ_>eA{KlhRgCQ#(7juoX)lPGpqPipix}F#f!aT_!a+*-}><BjgKTJa=Q}t86aorNLp})l~<rMW>?=NNd!xBJH>aMV|lCyc)Qn_&FQ2q*ZwAmr`K2chr;c$7A{j390*lmTs{&DDEWyd2}#GYcDc|Ea30F@G0t{bNxXmC7tR!{{mM6x-fGG3i$jZdl~ny{zS9qur62<+hhQT$4#K-<^^at4WTG&IvXL?xz3ixc89se2g$r@-T|dyWDu?B&A729PAUo$P0GSd!ZqOey30@Ffi!Nm2tmR+eF&!gMuNTr>ad`Rv!RT6bE@@(4(-74&NZ6i%EofVm~kA32^Icpl_Uy}PV|IFy^K9;RA(>YhEG9bvUA9@^u5X{$cA?*rId`A3>?5pGL_R=kSmMkV`5J$kRKuv&c~DmUB+UVYSe#eO|mq*&9p*zad=%7eCYCov)AA19>X%I!VN{EUIg{1fI;j(;x0bJ+E?ikAVzQHAuDK88DVr>P#kx$Q#vuq9PH1-H>g<V6Em3d&>I-6iXR<aEqw`!cJifx3PoU!I`NLwEiGT7qNUmuf0h*-aDY%+o)l9@!H4<n`!EnRni?LAU$*8211wg8H;&f>w>Pt@3X_|*8)U4#vhJ^?5m93}_|9EJGJ!{CDH3t=_>~xshzo{RH_Y~Ahb`hqeb_<}edIMjPUcO>gicpLI&=gJ5RzutTkD9!oK?Jjd)S+G^fs?&$MN8sQlQ1c{d5d{y<~nac|a%m%9dM|=fPUav3v|2Z<AJST3`>b+`Dj*{5!>e4i!v0gpq_a3i)MiM?76S-~ajmVfbtCo>kitCr4+`Ko5&Al-rmfG!eAcEuYkNE^uMARWaU~31%91b%W0dV3zl+Sw>rA+(5VC`zne60x=|dlOZ{u#Uj3z{8-I7NMsbAi!eUm0iQ}uQmmo$YJ`soX77^|JlW*_Q4Lr&_4YmItBt(o&^9lVp~eDRwn&cv7b;8w)ZFXg+}EY2>5Ct%0xD{(D+Q%^aYjf@{2~YD-X|pNV>lXtsom&5OJ=-8B!Tt^2>|5^yFtiBLc<p<gv@7p?+A)N4abGP82rY@Y-p`1ls)_VFYJ|vOB$Y4;ayp#JO*^$OT6!n*>KE{rSQ%U(D_K0>MaGFv?7$ob~b4aZvO`7zmS9b0VtIAL2rB2_*QPG(Rr<jG!t*bl$Z@!;ig+fk|}Lqf8p5-a+5q@b}(|PyI}^S2rbk$kNA)*_g1yn#N?a}Fou2kQ->N()b^<ZJ^VzdT&cPm@Q3|Iv6~KYh~-uOF9pu@hn7-(uC_nrG#*8H+ut9W!RLck@xW~-tbEc$Ib@*q>f{d1RYTq>@}*iM>E`9Nq;zcVh^@<;Kt3bHI=u;#)*(ib6OB2E@Q76d>5Kk~yH~E+w_cs<HVnnp;Rm%}O*K`xuhi<H^6D@c7WJDk`a#3|soAkXBhsPe{D~dLD{|nI^>Lfu$;m*v_lQnn_ly8jB<r*z?0YL5D|+~A7H4E34NH9NIW~SjLGx4uja3N=0`Z_rvXL`!F_kDlqtS%qdNI*K$K%{iP7c(q(PY!|y+8TR68ni31J}}pnDM3VuZ&()G`F{#kZDe_tN#Mr{LpfT+9T$U`LtYYxCND2*;BueUe}o%{hck_8ZJ}=l~iym7>mv$3p5BrLL;GK9|pq&kWj{08F(ors@v$#CCUS)neX?8341SxIY8}qGCRpPT8oN!ER)0^9JU=Qe_7jZjHR4n@~o`iE0VC}jj3gr=O&0X(6y+%<@s)6C}ip^i1jmYG;rV(KPzdc*^uETM5kT!y*)#QWG28!G$ursoHuLituSRiZbBv!I@jLeO|+F@D(e+NUT{xdOhq%M`O1mLm2#~q=}V-_FK)|E^1-sjVN!NsnHUW=g(y`1Op%Sghz6|SC@sqQ)AZ`2_y4VE#KLTZSz3NwRf|fSM64lS*PuV%j0)n})5u`Y1Y2#*dOyuqmD1AbJGizPcz=iW5b&98^~e%Bo%EeKAaueXF|;8US2R!o;fx)z!EAYc7~@kV9`;}yXw+pwFnQ9`WST;=#D<A6?*~;S|I82lBmM-V6KsHe=2+@8^RzC5T;*T!Vf1n5SZQ+_Gf-~;sM$lJh_4&%P`2pSVm}VO+LZ8!yBuGS-4q`BS8NbSAah;&5pOCSN!?I_W1^H`(<AMeLO*3cy8e~-qcnaI`dT*tFZtY?Rw@j^Ls<?=Ct57|UhMlx#-V@j-NHR{b{CN-$^Fp_&5IRZ(*IPlYbBsZs9V*7v*t#vE0HiApE;I-MgY+`)U{maTrY_68zcovBa<EOS{@hwD?S!4ZuuSCTAacP8MA;l%;=@BWUw<@Q;|lvG`Cuq-vD9hX@ie{A&rC=QL+O6My<g6{AQhVvI|Q{)_A7#aJ;2FY6sONn+kZP43y=herV$<T_hE$2?2x9D6e<-L8tE?pL&k%A*)=x2A=pnb{{LftUcnNEo7Pj(_=nqhnQ*z1@XK456@g>jdr&jr`_m_5@K}t^sF@aGA4Il@bFiCkQaS?WGFEb7KUm_+}2yNBoJ(XEVSF#1MbyHWha2<IKXR|#{xP7<|gj0NOK$_gi^hU`&P#?&9%=)3>IV5;)}D-kgZ3pH}m$JaLv$-HyslK8vdj@x2zrz@cU6jT${mP-g6gT?}5S))^%oSi<VU-C7+PCFr@|pIt{Tc8j@iJD_}+&RmZX%a<aGx!eGDKU#ws^?l&`aHy;*@z1^!(O<MToYV`yZprAFpa`LE24?~Z28|0etUzImjo(GV@`a-DH35WswU{vU)d%&z?NU|m(Aiv2fb1#h{mj{KP&Y8_`Ghu1$_iss{p$L_s|6$?~cGUAohJ(z*m2{z0b%h}>>?Tlh+*!b_GnbKKB`jU4FNr){(E%vAx?-ZfI4kFtpp_&c6kmdoFkE@JR2_;9M6ldJf~-DXDhL-*2JzugtqU4r7#|G44SxFjzKjbp39Cc`AZ5>p7@_X<qjfMUi0ZXh$B9&bAPJeFUNUq;8;~)fLn~D~Lc_A<JjcT{0N4;_6h35jmSbZqyfNZR=oEI9SnR$yiSDO`ZsN}gpu?=9$exYT-q~8Pc(Hn|Mmmn~0RcIlR0A5#YpzUNrOIDMiv{mUO7VFe&k}I<U;M;EYr4|EJD9JDfi8pvIN+Z@X;>2RK_n!h>$I>wkcb#sYPrmO^>t{=Iuxm?E0rG7rqO*ug%To_xH9~S*p6(};;3-3C=$GYN{0wWr{Ajf_Mi@4Dpo9504qBz$T-w(2MH7QQ8A4&Hi)2C!R><(8xUv^pAW)TAyH~3i`)~n3zEf;%8pcNluLYP+()1uAS8}Y*WW&@7eb#JRegxU&c1!?Gl#%~9zX2qwzZSHV(eEU8${IQ#c8;LOMiLvYxTf$<q)S%$yS}6ay+@l*a<idlEoe2>=>d>2}6l_bvmMCB$t970d~PUz^W_hUN{l<eRy$YF4weivnshEjwu5#9q+0dl$P!FD;t=H+9I*6X79~Cf+;&8J>0N)!knV7vbBTMg;R(N06QE3(4bFvb4SyWrEZM~&c*6GNGV&pH$qq>ef&cpox+xpbSkbTFMTiRD?-t^pTDFVHd1AS{BeNZ|6Co_2-r6jJ-_l>*3RHe6a)(`bux8~$Tv-8$O0qt0{>XdfwgAnNtvC=$JbHC{-}Jh>!h~E)Uh}&ad}CULjra?{1_D&K(r;Bky^b9mDb%}iv)$9IBhDViU$?jqX&};{z|n`%))v5K7l2{Bsv>^`TW$ZK!1WcgB(<y5y8(!G;KqPLCOf7TwHhxY2hsm?%XT^IidFfTky0fgMUC7A%F>}D~knj$lI>HF!q7(Q;ie~)EIH7$Tb5Ff*Waj9kxO4=QX$P@%`D1;MhWK@477r-v^dt8U2ezj5cQoNEvX;Q^&xv;wN0XWBOxhXb67)Go-qfwaexJU1@dp9@cmjt@uWVNyqDsv$XXh+55}kUiUwx!`>JGvdpVo4i9~ub|`g???#r>6?cVc{!A~K?AL(^C??)qq<9xoyTny_#m+}K)|fBKH_cUhmU$&6h;pPg-yPHHG|-Jp4WzHI{cGbYmOtj)OT{6KM>Zj1!cy3Wk_3ipJtG7=HGb_X6I6SQ=M&5wMH%tl1{jGW6gZ~iHUoY^Pm0KcIEFkuygV71A`9tuN60{cH-&(G37$aPfnbC)S8CW(OGC!PWoBdtOu|$^8DX<{ryCjHdC1L#7CBmJ!I|ifNN4rx)KFG%3}~ZKD)2qC^`tk3?xqomc#`x+Sm7eT((3vEIW0Rs<60FBouHvYg^xG2uh)On#IcuK=_H(kzsq6JwY|<-y;cgu<bM{cCL2~oc~Uw-I5G<`NKL3w%tIKsj3~VJ{;kGHvf$E)`GR%LDy})qYFpv73+@A&(%Pl5263azy-HZyS-qm2B+3LGMzISagcTKpRI>QdJLwdoLTF{Ha*!&DDq=T02xorpMveI`jgJYWM^l6(e#*Tu6yZHWqJ*0C4Nb*^s)Bln3c+pk=;(QprX(K*hm;FZOJq3pdS#+S*TKy7vWTI-@=#1ouUBmv>9|e?-L*InTHQicwoYVw;u1FCQhM&|;E13n2>wNq$GP`tZ<RKxvW3iuG32E!4^_&=Y$$Yg%v{tg=#ceVPla>>ly4&#rE!VqC2!4CLho?#*qmYE#3ikCiI|*(m<m4|NfVm<>75bu2{vS8g-mEpIh9e<u_@_^A`nu>wh~AqVYXu_!59gRTeu&mUw2LHzmesv)Q^H-jhUD>FCf8vb+8KX<EJozejMQle45IXWz?N^U<piv?pm%_7A3Ux@><Fchj&>d{n|y2c`)!;7Us>r201sD&=66WLOR2%O>o|3V&^=XrRTAcjG{B!4+7)stXTPZAn!)Ij?&#dqlW!h%(m%wZ5~Yrc4#WykEPMAb3Q!W2e!;pTeQ=`6h$&D`;%&4t`chGl-dw*4a{I<bFEMZ0K7qP>PX3PLp4z%BCt0{%sm2R|6?I&De)5udgY<&7Z5uK+gLKg5fzQ9nn8n!af4uG%Y$wi!Q;7`{#CjUzo}wmGl+_TS$wt$^?)+mw&7%(heCt2Y3~g*sDMY|z$GFLNXRf%hq1U1w4BTms@y1o{rbV4RzBN5@huJ|FNJ(Wu(HGm!%zG2FrXgN2|}w&loZ42K1xc=L>XSnoH<W*!BQ2yVr7EsyDwQ?!3yG)UcFK+OaYKtiWDZIb5mR3N&Rd&#1)to?agB*aB(wWB(ZA<iS7c=44Ag=uOnr@4+GW1*#rrIy{g-%p=V6DnLDq~f#(+Xy4)ZG{vu6Vm`g^kuUCRT8=NHW*lDE(o|oXG?;4v|+R=2A!O+2Dn(n>uPttfXodT^>J;}f_Gx=pau(u&F@D-{JK^#|Ne9!iq{vc_u9$P$Tze#o0><w3#XL?_1%L}B?aV|XwVLgX`vs8s)eEo|Wm*quGzc~0H0MQFQc<p|z&p~OlMQXEs*ghUO1K=RYt4U>&v@+I7UB)|^C2!G~qY|slc1swx*=q<+(F5&Yu6$|f8b5&o#)n-lbkUfSljQB@0#ItCx+D@5ycRPS!B{JZAx4X-Y~7{pqy<w;D${(p!)w!0W){oc?NSqZB%|(TwfLxU1C26Hh!4M{RIxh{b+T-KJb0uRx?;XxR@HI+40O<RKv0h#(l0%&Zt>MwQxAP!oxne@#hHReZJ3geXTiYn{T0b3yI;&sv_LXopu;&yI@kmsAH>g^b)9oC%ukx%#hT}c`w`%S2bkue{`l<rju}1veL9XTDJLJ}df$V69!Y^lcag#SOI?r(Ju%DiGZAKu04@p3uCnZkeNI~-r5#L*TugP~|LLczYcDWL!3xL0VTKlsClhzBQGWjO)@i`%EU+18@mi7!;K@kwWh;{Oz0OMyQ;W*KC{os*qx#1M=FnVoKl8DP0*hUSclJ6$m+~X@`}p2STYNQcfdo_@JuJ&SIb=}bhgkAF9hZ+FS-$`G4yr`Ubgv(Xeh3Q|!eZe;GBqvq7qPi{-XIMT6P2C4%TzgWI^(y5Xs$9hEPk+eLQfQa*>;~Kk1h#7udc2B=yn_4FF<>&Xc?yn%3`K4-`+yE=sntL2D1P)M=~*478_eKQBQ^Ua-oHoL;z)K!x(L;>el*CrnS*AN^gd+ETJAj<2k4;m~C5$WGpZobgDDAJFN~UuQO`xhCz?}-{MIlBMbi)$*wwwu)_h`n4^Yj{9mNfzv(s35LE`imsiA?QIMCfVY^L+6y;4jEYc0yD)Fntd8K-roIWq4{QmJ4kmmQGc0+AOvD1{R(EF*4je*ivti`R{)){J>JYqlzura<EhXaFFynnRt?B69!Gxn0>Gi<ask+_W)nQdt1o5Quv5A82#o7uT{T4+e}xXdswL5~zBLyK%ot}#^zKHDH@JGn`OL%*d_WxIrFYJc(`PQ$`{yG4glwQjj>9LN@K@1Vz+W+g3%X9R+P;AE?|<G3ji)Cr#f>A#7=2L2`PnsPdkHeRgQZ(1%7myH5(*z9_e2>a08XavfoO`l>Cb<$Ka?B-wX2m=XB_XWn#PM?J^v8;j{eL9#=glBobk3~SE10oz&|Ddn7W!%4L>Haof&UIajbNFzd;lRn!qy^0_pc<6<Nli>XzH*lb5J=`eRy2=Xs<uHV%s^EiOx!z}OKDIAR*<20ciZe_TJ4sV!i}37<cEm$Oj|oAxfGGj46u4#>jI8Z6@9s9y5-u|J$luYcsw{K1!A?q4UYtxL>?;>B+JELN$4oKIh#A`ux{I|RZEbl_Q#S{7fq!nzX;7z*ZjIT!vJ;;2*8ekCesc7;eAx+tZc4oksm~gP|{3TIESWqxT?mBp7f|pTaN`pKsP)ZhgIz;QE%#F$`Io0iBc#FSQ@I;`c0@y)lNLh>HS3G^#>?N>Pf8uur;5ll?CaW1ji4TL7yp%3-GaZPMjN9XUx&Ss%U*!*d$<pjri1y<<7bvz-Tf66WnZpZN#YW{k3HcEn=fk1bT_N22D7c<walS$8c|Y+4B+3TWMV?_qZr#zA7*Hn{bt#j%97D^>6%|;WFk2fWly!@<@~+HBP3^_FR5b;C!iHqkF&1R6J)hls<ljvXJFF5K@Sc*OBmCNA-2Zj2VXn`cGsWkITqBwr+^SABndODC7XzE65etsIF{t!!w1<28qdaf%wKe&@re+!$4f+U!n@#abqJyeAN@0FUn7r6%CH`M@vR341-?Rt<ZcVa-_fu7-&UQjsz1QIsvB#Dc-AdpLRV8yQrF5Jp1lm#ncuNwLz#?S4<p~P=pFJjb_Wo0D(AB>W%f)eQGit)jzqX4G1+da@0=Gu^IHt`y%pQNYc8=4S;RZQ-6*Xpft1JyqaM(_Wc7)y;x`Sl1(W5LA<PDGM#F}&1vEo$)DmVld;lMrLdtqT*mf|ZNfMax<`eRe{kCG%ttgsx}(Nr`9EEx2bD2blE#ZgU2q%mz9A23Xz9wZ`@w?vVzN=;g&DrJzgy$(+F)s&*tS^Jf2+WU!ukz00f>$vrWhs<fa431|2Y?iGY`PldV?xi25JvKk6Lm-ksihjFr>%nD@l7R<(svk&-|1=M(+G*bAp}p1~IFfOXOwD#g0O8e-}R8<B?7Kr!V0`V<ae!`vQcoke47b4>(vn1Vmu7HS~%-LLlk|>)2vLUG1i@Z%WSG_z4$QLt)AU+bf{pA?-n?AU~RyEvlGin4+jgBf{r)N6Yq+jaxQ(Z?8LpussvgLgWK*05d-eF8cpi0L`QmbD{4qo3mxwNgO9bxKELiH5u@ql`tJR6f&$yfLhHZb<SnS0Dhmf{rz%UP=7QqQ|F7=$%%v<r<{n(*{|i5^)go@#2EHtf<#9R94u;T9_j(knkpR39S@yxq*iWqbQ7#yr?wKnTcM30;Sw8Je(QL~ZoZ`e537p1;eD_nxDykVqUI`JYS=<jh))ZaUyN>q^Q2KZs~}~C*VUc15E1RPaV6s05Xp3MAS&KTE+7lve}&*u(WGpP;J(!mEoX265)ufqz#Jo!nI$jOd=WGN8iEfPm5L$mDvJ5!+p-H#&)Cw>@)Pp=e}_*Rb#`b`g?>Wlh~_|dAHOn-#_cy9clA6ibH)wyslHiVjn&eWIV?2mKhwu(`zW9Ef7uIezGKKbP4mu}MIT^xR}B&?6K-FBMsoMVEs7;|oT16-$HwJv_>OTDjWBZIGU~%>?(c{_p4=Wjv>Ch&PYq+!(DfU(8RI%VABC15_~s8is09H(l-B9l_fr5!AxCMuM;uL&t?W6c?7fyh27c4ELJQN8tmTBqTYZ0J@t_+Ac{)V&3D@c1R$SURi!&ak;bu%Dj78Y=HH~Em$PpwXw<+0BNCG#8yq^Zb8IV!+oglss2Bch<5(+cgJLeK1?hV<8W?x|>jVA)RP+#aWOmTXaLOke<UBs#A5F<fhAvuJ0CopFwEckv&^_ZnC6g_cy?7)iT!j|fEci`|{VUDCp20`>!I;|kgD{l>X_)h`X6ft;7dA1@SibKC`1ncjmKH9!tBPc9=X96MD@X;(0o8#({&${)mK}q~s*rHtdVDF7@QFnz&Qv0L7K_qMwNjB`(syLZ}WqS9DPY6hdMylEcBOt&HPjbewvNkQy=D7{95>K>^bgT=$Nei^TDXe1Ie1=K=cJn9_F-KcV+&)~{+WS*Bu_K<QV)1t?{Zrd&yHyO675UrT`YU;9oq7&!8J<&=b1j-I|7}>apmR)TT}{@w8SzTFyj{^Zyz*zp(>+OBQ>&&8$|sl=?6x;udg-jlJDkjRP3Ba$PcX_z%@~9@-R!nr^*-oe;Ui>_P8!iSp}N)(*b3N!r;0(JV9Aecp6Fq5!0B8;A<haL{N6(nxXpnG<$R>I@DhCQ^c_DgIdS<cjLRVvsC|&<evQY3(5r4TE;yO<-vwe{xK7S+o2;2!$R=Y-mC^*V45V!l8Qwydz{UTug?geO+wFx`7AI2~R4lEUzq#N9JK%SOEF5pZ<cz1aUh-}VPwJKnO9OCGuC!8^r(#Xgd1xprs_?;;$uQPcfK4Y&wdOpXdGs$P2y1(th`*ux3q>jcKR>t1U>V>vw^E+(!QEUvG03;yE<W0*L!yhW2)jv>*L?yAjQOHo_q&2CIdIlTotR-PEGD=1F*Afj>MmQPnQ;$cVA+BYUlBw7jso!x#S@KcA%4x*+j}x=o~Hb1#tE^evFgjspAVyhB;l8NFZqnu0$gaIqMT(mZ3+7&_%bj#g%%nB;m(JI6BA4M+`oN@yoS)1>YLglYb!vT32rgn;A`ri`JjT+&eg###xTYy3njq<H8IHN^7&_lcxR1-`tdb)LstMSfq<8<#^>+GWzW((uL=Y|z<#$?`*bk4Mp=x$zKsn4;7(J4OZZI(NCwT&KjNZXPBI-;$tx^Tckvc2!?XAbF|+Jus4fV~w^y-nFxW{eAzIac=dE}&<_Y}cnA@+OL!2j@fIjW|L=U}<2Cs(;&WF(zb(RuYtwTP15(YW&`@hiZUWZT+LQUlIKqo7@w(j_bX>O<-mtO`Gt8yTm>5n4wob1K=5!Zxe(0L7p8G|64ui1r`s@-OQEx31mj}%E*g2y9Pkr;U|iv4{^d8!zI3PLC=Dxhnon2o6^nBH_~Bu^dwyH^l!i9}IRnAT{i$Rg3<EZYkwItXd?zPzhdNRdeh1K2QHaFo3EFucEN3_oC)76@|RsmsNBps=B}0&nv4pZii;Sdk1L!Dr?UI`<Ly3O93gaYqD2F7;v42_7oKl{pjq09zSM*zO{+Xm>GW)0;PenR^GJj2kTcLJ><Y92TXMp(G4Fa132cZ{Xn2MS2kZbubL6RbSD5mE29(Xb)I?ml+0}LIE~#oHP)5IsicT0&SymIpdHpGf2aR#>_k*Fmx<9u#M}hfJmh}AoiA0N-0xm<k9gPuBuuQ00NN!k^qeWwhqaFXzrZvbw=HKp_SMUrKSXnDV!T?4Z1*&BX+YwqQ=(!Z68f#31+=pnR`cdlqPvH(joQB`}gUK^~nU(FBw^8x|3ujOCL&?r%&8bHh3+Lxq3vK)M;rAlSCBC*smD72=#G#{8^=wX#h4?mE{gHLIq_W0Qc=*Rptx|CLS_%)ur_fDuPvE9}ox%FAuRob*GlGn3{buNQPY~s|bCE!88m~Et<T?n)YR1X1eTNpf%mhYO*t$bqXy9jG+nDeTpI7*{T!Nv6$)xiuL1}Rch&mhL1Gibhl7Azg`$@7GZHhl&ZCuQm+sH&e<Z9l+rSmT9JKQAweY6^|@U9xWMi}S#2i#?h)#UqCfVSZOcF3pY(Sc)*a1eP8x51X_x=jVy)u4S!iH@%=#xsF%!$g@O1W4{4HBunO-?-XRcmBA<I4<?DNaig!Epct^zSId|k29@o@#aky*d%ncLR-d0;3#mbjF2uOZ6#xsSEiu-aO8&(78UoJ&q8(BgWx%~snV6|v*QmlMjhIqDI`IyrC4^|uBH8XP<VRstb$^$o0*2f<neOG!HK7ZwQ%7Z$$V|F811Z!Pakzs}BBd0uZkTv!n7T%1>cK~~s;*&m()K%AC3C?I&@ocLz?l}En6yKtU%K9ZGxQ6KGaarVwwXyThYi)n>T>Vj4Ou4jM8_HOmR`fn_jlAQefX!|Qj?{ueNt?#R4=Q`<2*kdcl(NVh?_jIbkK?{#EsI)t7HJ|`<AOH*u2L*-F!CW$z0t5lY55yqKlna$)mbev4Hp&4B1_THI0w5p&KmfAYzr`ao6wwTH?=bM{FGK9GON#U`7xu7~0A(oP{519!W+02jn91Teu3VZ}r&NTZU@hBqyTSKEC0Q8EsjVf2RK}5Hw@P<D0Dp{<c$K3E9KtjPTkn$2Le&#+=xKqCl@k78p33xtJ>?1nLWr59d=z{2Kv^xySyb>MA*{AXs6WMX%!aH~MpPjf;Q|18b_SX042aq-!Jo<5h6UCR#X_w&mg82I{f0n`vj!s$9c0(gjNx>q!TE)A+tJ?Zko+F%aHq67<iKVfvb>}^6>L71=(InhWo>ZFa#&pkB@T^m#>Z6{Gi(#9UxQ*vf4o;LLtAnao3lk;DAa#|N@u&oR(q<Itl3BQ%FG8`n5~LsG+qa+T4Dkk!BLMg6(?v&yhkj1kSQ{GCNbtwfM%tU8`$3j_^2a2i52(m*gk*~1I{Y>GHK3w39$F!r<C5IwM*%Ej@#w0<=3LYqCQLEv%X}<-`Ww($2&X#@Wc);^M2)8qP#!JPAK?MGpo;r$r7=es6A&6L7rHeIs_dbdrfxUdRpb4vBtV-3o-;FStZzaoFig8s}$62HdaVS#CUN<1tB;+xBfI$>ibP%oSUU7Rl$8uNU;<7ie^Mo(GX64X9YwZBnGYWq$9&tElqHD`nS)p$~Bh0YOveCu@&SJ%a9b6#IUNdEr!z4Hlaz=jZd15MU_+$;_n^ydAQqmvWp@>0XqVs9a3kO*}N|qbfm+6V_<UtCl_=G3w%98K2ltx!pN{g>{<(P7qRj6F1H$IiVz$+SOd_T79#ayd0vV3T(&YUe~-<gg7H2twp$9J#Soh^PjpIE1SEt%>jt={)+V6o$Pwb#&teaHnLHMsYw8L{-PlE`yo5Rq__I*!d<v)4EH;keRN>crpgazKt%GrJJ8@1ql#}!0fk&jY+`TEmQSE(fXGqH+l(SPf7??HgL%}-WPPt#<m+;SaP$o3YE`m|1c75P&dQu_jxYo|bEO>q{7ovD06K{_{f^{Lh8_{Z0JE3u3to9ew#=Lvzh>joRH&#*1p*MY5jNR1(rPK@BpSwF2Gx7z6#(#=i7WBDRQnX~h_cJlV^GxReT`Mc0s(v?>m%KPVvnK+@n}ry|uuKB^YdakgZVXNJ!G6pTTH+Hp#dcFU0%IL<9G4an<=Fb;Y59v!Et$CNUX6>-t@r+}$Ka?J2V)XEl&0rixUe#?L5g1$bY#s*(VEDvf+?%)BT(0h&E(|BwyszUph;Ti#?Pp`jN~;F2hyj)tc4y38GK*#W1??TJ?ZF!4so;5sP^y#@*NAHu^ebf1F~#2C2AS3O49M3BLIRsUsd*yQ-v*w4QKDxQU+I<zL=u)J@s;4KWGB%wa&4dGUXzoV-9FSHA#=U<?5Oy>s+^v)kh5B!<lE1@L~-if3aqSWTe0e^ik6m^IXtd#2*69gl9Z)IAOTUp7dF;&z8n16SC}O&&WU3L1dURAH+JA_EJ)G&1FU(RBO=Pvk|WryqGnc4c1G`8Ia?r&uUz*?a|&fQQ{?pZQ%D~qW!8_y#+ccD{;356o?hPgS66~r@#FT-GHmE2P9}Gj!4yc)-Zfv;yDf+)|X&c5)2+QUa(FlJCvwDN9mS`Ng+H_lUBvG$~Mi?tm~CEiSMydMY`pWmwLVj@A?Q4Bi{cAYSFKv2=dWVw|=1Pe3e>6yy|>QE+z@8xhcBYV+^lXi+dzBZNJ&1VuAhmwDlwOhqDS4MQo3Y-N*fFl@*y!?gon^W`Y@mRxbyqEdYb9-67yun7Z&4JAwflsyq2We`)v|Rub#B_-R$&r>nb|5U`k{z<7!{U6*A%fx_5Dnj4-7oW=e^ZIy1lVX{!C>@B3{Z~*Q~6Kvc!_A@u~cq%@nkcqn<{-L!TX826fG!SN3Lus?L*_**2N;EeuRYbvN{V0>+;H4UJoRUOyZu_7H1rdfq1d-G|gmN~DQc$ZZf2EW~keyI53Nu)D7;jKqWyr9fgglh1@>rG<1@Dr&lwr!>7=TrTQwP~{#-6CFo4Zv|)qF!gO@P8)+JBS?BdU(cZ%93^f~%69xynefxFrfdg#!tO?#a@sv?aLoLTh$cB{URMY%?-_kS0mS`)T3-l-7)_$n?ZAA7A_cJ(@sBN@HXPwDvlq)%s4|MBi#;3p>LnQ|7PV!7uIq+h>wKx#cQk7Gl$|OE2O5GLaSP5l?~wuaRd`)l(oMKr?Ft!V(vpCEgnC&UWMGA**&SwEdl?rg@0JmzYt>DMD<^%0rc~5c^`+aQ-&W7%@@BtH2}h^7I(}x}dG_9j)}SSjRn*Kaq7rlq&y5yYE$r7obn3F0jdnOeqtFk=N1?Cg?gZ2$a})g?;4l^Xj@6e^o57$|0@eUoaJT13?4?mdG?Z$KmD&qr6<f00^23s*VWOm>y_E05W_Y4)aZ9>nW91G#a;fs`)qrS1?E<d@hw{$kPAH&S2-RCEmsG={?f{+7g4@W_376DC)BX;f=jut!xout<YPj++xZdL<%_V2q>J;SKL72*`LrapCVSAPs4e4V75~{5sd!bY|F#Ex^v9WTY1;7y^-9PbF=#FU!+|W_tsHZb(?5Ro153`Y-*o^;i91ltp<~<k(s3=#V)FdJFG{hq{d{4v;UEWwF54lW8W!~R3+}she%Z_S=ZM-i*>cZ4~5h#6%d$#y&KT^{!WNIrgYl!=&qk$QA6eR7?ZBzbw6-{(xr&k47cywEDMMupqOQFa`*}OyynWq`Ahxks6bMBgc{R|Y$r45lRlwyTJF}k;Ymh(!b<Li?~Ny*)%M1;cIY)Y7DqMTmb%DlBcQYzH2p4xy~a+5e};3elXg#)rI+J2A!Ojpm;?iwo%A@ca`hv4vs`pn?g8h2Ib@6!nK#(;u-2O7VhK=bOoVIF{BbXq`*_@T48uws8ltO_YMN#9e!_SJ{`!3#jZDk{L1X*m`Pi|B)ZtN=Tp=0n72~Xq1g^{?L7>`fM%GA8VfkN75+8)S6%1yF!mN=q5rqX(LnE*Sx;9Czw@i||(dB%9fw5tt{XBF-h%m;2KUN^Q2CPjE)*VJ42e4u=QRXwuC6{ZjU4?0@!EMJd(KQM|nP_p`h4H3?Otg9%c9l^&xL#zeWD!#>5b{CGCcdqH(xm%`_y|oL?ph(ySOu&esy2A3o`B?iILF4v33u)Ix)G(kE;PUb8RabQYP*vzHEmoP_#5Dg-yT_3oKfxNxuNE^XKK2z+00Y&Wfmig_3t!kVF}M9SGxU{Um1FToiYEpN>F5mDZAMNyBeH<TPn~pKWP=&>3p?+%zE4qWXxRK?DN)cXo53vmd!Pt)CA=?I<hk?K(e!xAfSL-WIQ>yK^{g^8N>mlR9KbutIWkd-O|?SwXoMtU4@z+5?CjI`2>vSBBjKheZm1&{BY-7iFe>rY#atmNcf$gNn_X8>GNL^F#t5th=EzBQR)H`jg%~oUuyvA6VdxX%I9*s9-#BuaVwo#PLpt|Z&QcE2%)SobvbHfcilyhq;#RK%>!ml<6lmKUuFgvN$&Fh@*L~RRf#f3o@PiOB0Z4x-15MYkt?}T6R=%9tT+deGi|Qro<vFQ9LOF>g1V5DlDUt4EQVu9{-x|#GJ)fZ?;A>V`*??lwa=nsnQ+3LDMv-5ulmNh4LHb&eouTEAU=gJ>!`^cmJD1OQc%Ib&{_P0#F9wz1r31+j}cMEJrFbfk3)%-3a_z+{MEe#Fkr7O9A?f(#m?FGATEW9;%3GGphP3F!?UG+J%syC?ZCreENB5<v)8d%_0)IyuQzKpAgmkT7j7~hY`DDaqwTL|Wu{xKvSQP{B>oH&jvV&Gp2!sJrX2CZ%~4dO`z4VV!R5*VvWvl!REiyF0c2pp7Sv9y!@o$$)udfZCXyZMmE*&jgApmkM9zH7P@e4Q`>c_xtQN3}sUtyE7sd4H2;t;zxBDsi)$1kmg@l(y|GL9M&~FAK_J<hiQTNyk)~Brq^A}&|riA|BDZli_e{ORqX7yB0;{rHelb#@yL_MDZfdh+NOAn-fpq%N3r)mshnsajE$R$u7u=vTf&XL|)BqX4CvLX0UM`iYpcGatZm3HBY#p8BEL0h^eSv3HMXZ}u}bBYJ|z!7L_RmYjj@C?~V>uQCKAMJJ(q80a3Tgh2u$RTI+=<wHZEjpbwH=Sz$cozs%zwwrVzdVW?V!(H6zs5gS`<%|+!JSF&W+(>Ww4f}(m@67G>aV68g*nK_asd$5rnQc)l!(!Oxt25_39{x&b+0R1EdBnT%x;G9p;No5f7P8c*>rTZ>vTLaSVjTlN{E_Pi@mTHHMxNqj(m?ib=s(o<1~`fFZ+z9DCJ^5%Dzt2f0DL4N>aVae+dqMpuiMj4WGwE^8suuUFBZnU}$NhD-1j*74rtpg)5{Gfq*InXF(m(Fn~#9(Sd`dWNkv(juE=Ovrj>_?F+i97)*i+v?md&%`wBp4plrCEt|agrto-zsYfvk%v*}8vV16HjGHNA&LcC2(-sLP@`GhjH>|A=X;yA}Oy@8&DjeC4*tbjBv?Z~t-exN_Ayl@Pu%Myu+o!P~R^c3aY2PJo?X+DuyYu6Dacn!~PYvv-ytG((Z}Ft*J%0+$ag|od1#(zyGlfGg5Hu6IzOMGFJW;^V6okwlD|FRO&mc|hL08NrICi3&-4@k$r3;lieBZdk5i*KsW=MDi2}3b3rEuIlu=DYg_iC^j>I*Mqe7SuUb$fh>I^N^D6T2<zQ179T!&Vam>l11Jc2psTQ(g~4Lk1(?nv!;$_y7VC^GNiD$m;F^EZp?jXBZ4`dRJ3%y0=;6%=3fjsd-PFFpvwdZtNfhHr9A6OqWrhDP%p@Uzo|>wY@EAc5OZvw5qu+e{t(a8(9k4X!aWr8uDQ9aD-Z=!fq>ZBQ)-X9qOr9%D+J<t#><YVh<G4xpCcf$&7p!UGQl8_`YKnXO3`Z#39q_^`<B6r<oQYL=pHTLXDi?%No#|%sMd&=uo(ss<9`i=+M=i?l+@*4A7>kuys_Rd(V`<x}FfyPE37Amn3cZbwP<zdYKTmV4n(Uo;U17fsg<E;#7sK;euTCF0(iV<dvoq0#oEZ5GeZ~CBtd%IEZ{z12TfX0SryDDTDD^JLr`?Q`CiGUCJ34Q+LWKYK)x#sRfu+i&4Xsr5rz4c59emECZ?XFMy0I61Fx3(@3r3kt}KO*EOCL(m2>`jkQAD1p-a(AA=v_A}taMFYSnFAWa$s>pJ0R&|xVS_pKDX)t=@HPBgEE=T@_nPtg#)Z==mKL0awMPP^j4ub4*}oi%g2l<r_U68v8(NhCZ6aE4H`&-6mtFa9a&*n!{TVDT9H@$O^^L1bc38vEL02%)CC-;{Ra1L;Q8GHy%uyXtoFkE%L%$%eJ1bR*j`Lrl1sz-sxw!Tyrv*LvnfuF!8=5`*;3V*-9yOE*O9aiXAWFe>rBIUq^8`Jy^|Ow#Wo8`e3j<?vexr*-lWtj_WGT*Q$w`+f(3IG$dNW^pr=h$Ra}3njaahJ{Ex;?3MD7R5JhD?e*FjJ?DTT_etxk0HeD{6b?<lx<ZcqV<~et7K1<Q4xBg<}mQNUn|rnn1%1p3BE_BXvwbuAO{f+^Z7K>k9V1@a=8FVuUJnvC6)pLSDs6UHwwm&_gj()m0H`c#kzaH6c0X1aJo?7VN5Qf0xe<?z`<pC<HAWSK}@y{vfUsLaK%So1{--iOErkxolzYoilC|6$|_4a71rt0a<&yv<j9n0EEQ_=GC@odmQFRv1Z6XaO;@hp!iqUvRAn;-(2$RFZ>OwAUNs*J4KbhCg-zr%iPQeN5F!jNA~-3Y6#sCU|8G%6k@15U@<-5gtIu9DoF1BTwG)y;#Mh4(FVi}gA|1_`PnzV*hHR*CK;ztjQZO=a&MkJ72p~bYG--&B*g7?fxI8QdO<qIL&2kmAzHapBJ4c*~AOvn9qxXTJ3D22pDOxz{0u@ul-}m$Ga%dX+3g!;(Mse*1i4FGRDSn~FP<(secX61<0<@vh{=>9!<>}UDfKNMpcV|yaXH%U`syq{6K#y2^vB%>vG+CnEIVS<ffT{WKYL*1Zx0sjv4puqU%yThsB|P#s()AXj3}*4AZdfKo%hlLg<<UaNZt->-&FE^>0o<%BkOJs<P5EJqfg>PCjigk`A~Z$;=@vT@BBd}vB)ZWOf29^5UYrP=E4>QA&_|&<DAg4#V0tSgL+3m=DX5W}M8eyD>A0gAHFD&l?|vdF4wAM*5bDC5Xl^c40+S^k*<no!K#Q<mSVWPCby0UG;=+GByU9%uu0l(F$T_{Jv}EB+*$2;0K4g%Z8+7QISCyLcaF+KDM^nCvv9EJ228XBS{!gdEHIYd}T^IOTe_w-Mx<Ku0*;LLaN+mv$R5PvGQ%I6L8$VHA)ZvYAt2=kx!8+rE23j_|LhrDiQ!hsw`?Ut(D@Ua6gPo0A6fvoc000)k0%@cPY&Y5faNyv(yMhl`HOZ@8{q-(8&<7WIfvSYuqW;Xjlm+P_w{+y@vchpLP?fNgW2(WTpUJ#5HmZvnFSt#d5Q!jrH4z^ps6=SKvM_FH&5zVqsdr2OaTrM6%-OIBVoK;|r>ALi_u;|=w<CT$I1q`8TNu<GPt5~=CjG-wav1paC~nriP-o9lBt!sRh>0qm4MkkTqkZ#qiyml<!Nh$G^9TDby;Fa~a5B!1L?oiQ_cm~lBc{B7Byh@<VM|oSzhD+uaR8;42hvhPPvg~eps!OB%$OUWK1>};j-D4P71@MhTt1+95$PlR3C+OQB=jqibfdG_H;EM4R#SZLfzoeF50IejhF|WJ=jZHVq|`4nCT}th_inR&camJawJ^w>T<#58(~hhg6#`8;kZIZWI`D-Q*R_E71NgFmOsz#8MWLE}1J9EN2~Mm6bkwjMnjITrv=*gFM#uAiBrG(o#LN2+&hxFM(Sw<@s|l6_yA5}O*ZO>)>HnZfGUQS79do%Fb|VTXF0!*EXtXr4OidUYHTG!g1T7<nJEj2&Fi>Tne_fg<!q#6XAg<8c3I6n4+agfD8&%DIzMai>arl2~lOZbKZzG<&U+_p_zeRDJkEy7431ly4dQWH(HrWVsc#wHUf?Ixb)-cOUuXyyC_egdD@Jgx#P8?-!8CCR=R8J1X70h8N=Gn0_4ojTm8b{>$Sjp7Z2$PFwwK>-{A0f=8y_x~y@lP}i<U*(p+`?)%8(<WR1)JqmjSzu<{03vkZgc{Nkxf>S@@8FItKUOt%HC<!!R5`o^Ue)tIRMP=i-^U5<?Ceb%LqabiDL!1d;iclH8<}O<o;CLi}kXAkVTlgj7_krP0xuWhM-TJikQehP`wCNKhR6W@oDJPGILmk98;3URD<JjebYO)^b$UP@Kx`0Sg2qwOOXC<F7TqneGxse;$myED#qurP;Jl?<&&yY^idXhe$FYiZU_vEaB)cR_}KSENfij2(FQ9*?t<VFs@n#^ayPH0xJsVtT6mg>lqOA;T&YppQ^+@QuKKQxZC#*Fwh-B`0=T<%wwG~pK+S+2>XyAf^ynyf1o#y5nB&`BR~GaN1(GId+<8=P6bCgdN)R=ktc<{8^GM34LY9lxTs4B+cqVY1f^i=+fa)!)K3mkUWU$?y3i=|N%i3$=biO?|;j0DY(iUYmxVo?^;HoF3G*7lFQKbX@HD`(Z7fgM(e@3Zo#(qkexcTNS5<E*rTshRb%)|XT(HbLOVF1HZEX>dC@#2<+d@CTiwiG*YRXMFNz7b1-x#D+SmyoCD1|W^OJR-jJXwldJ)|Obp3wWPcyhXfoJP0ZXcmeH5DdWE1HaC`eCjiRa^R=Itx!(g_QT^=F@h<Itvf&aGWi*A@HXyBUVo6gFBUDJkbKs%3>&tdHUl@DOXi+W4QAP)LKI`W}o$gPNZtGQvDuz<@n{(Ivm2Y7uT{QNHamudh;|9xoh=8V@&#IF~6af-G1epqdtC1l+QN>0So)#aphDEH{D2~+ha1KSnU;lG#?`9M&&osSty~$dHUFQ`nd0$>DIX7<=FJ&D|l&v#|0EL8tTUCoT5gudpw#}?kPx=@4o&E_te?Eyro`M?rYM`2Ztz83lmpIv5M}?`8Zq7Bi=0Gk<Xqa71*7TQ2Spi4`hGh_ZGC`#z_hpq{Jo>ZFBi=0Ezy3|9>29rs5B&Vk^DFn%F5CnzIz|>fwbfQiYInUz({gY{O9pE@id-Xn;uW|Qj1F!q^Q&sAY~(;6v-*RgaD=*tbZUYHMvQ_Zn$Ev@`Z!v;S~`tw!kE-jI@+D*oQLO94nOT-=f})OgD@)7t>&!3F3JymF}+Hq1UtcWx$peZYE2T@AIT^q>>1e`@e)@C&oLr+I%AEtovB$t+js5*c!ReTVH}5uEN8EyP6=taPeQb_tJ{x#$g&&&rjMzsT|RAf+iHh&*fxtzIo_1Mn9BGtuVj@&!RJJilYB3g73AD}zolDIORe2fo)NLwFGKH=;dtzuz2#77LPq#<O>P-ozp<}8o0yXq;x)F`oBACH+MvlnHmOeT>9g1#jljV6GbfS6kKi+Mmb;x`CsIuER-N0S<d;xNxNNXUpslZr+`Jmc$xf{M!*h%Sc|pGAkiJj0k}Y3^=6bhP>w`ar{fGh1759552f7A`MG8+eL`X+2YaBJulU{S3!AJ?DNvJhbhD?D_#I-0y#W8U?Z%F{Q!(kMX)Q{q1JwQrtY|KE$$G5H!mV^e!PQ%O+2}s{wAHk_e7-=IgoU|^Thh#c#q@tQZjh|e3<w)(GxD-YWGe1+G;DR=PZuKIXupCKQbxh;K(`QCVhyX(Mfr~O??k>c4*^^1qg&PT1oYx3wR40v28PqNmW{F0!!E_CY#E@chXovS$50pf59k9F*Bt)?q9`+uSWXd)}z+w79J-?yE)ll1%a$mthX12*{=M&M3PG^R92&-o!nz5tt9X8GORd>;Kv^<uU=PqAR4$K%C&1d^QwP)dv^aHCW`ef@!%ArDk>ictoy|s(%{$VcSd~c~OQZom1f%mX41VVbU&fVlom?b+iR9?nai|?~&ylv;n{D`9dhj$I~%u9y6ZO=M)yu*kc`H%vK5v`VEVFVXOXagTTVj=&#(b%8r-nTIb9>(Y9dZs+GtCS;5qG1yLmYP<#geh9gYap%R_0gyI=B`gWmELe$rj9@IS$IYujg|ub^X|B}N?(RHDXkO+TNi%QH@YF<3ilr(wYI0h$Hn>E)M5kCO+72eQ<c_d6KJ~f;1a*(YsB#V^=uWo2r&}7QKPZ_b@LW{iy<-7ZDuJMYxfp~Z=rU*N5U#~-Gc?<z6`mU`$9Ot{faPfg8FvB!L8rKjJj&T$2x0Tg;DX4YIM^A2R@IAYm{zxf0rqq#$>XOR~ZZ~)NP4|0P*-hlwuX=1e}5y7#<FA67BVr$ZsR(-Lm)oNv#>Sl}01dkb}sb0;x9Cq9D~x$3rze+AY^yW<ub9f#sXgbb?ba&LT>&+L0wvt#=@mZEtzGsr*rbSLbjdW7M^7J?xB2+UY>5IFeMgn=#uEuf@O<XND#riUxfqumuXPdO&-rY9N45)kBEtppT6lar!uhC?VFL*me}#w|oi47Uw<^xL05<*(Yqm%zOZ50IL9sa?$CYf>>{ykv2g<<M2oX6*8-LM7CsGGnB`4qg)_swDg7%HrdW2_H~9pFEZj(-=tS0{4tXDlEz~p;cIcZ=cBKXC4LE%xqdGT7e^5B5&kwyYl7*icPplPqkk#{*t(<0uk;sfcH#$2vN!^57!#)Oxd^9+P&qID^`m>}G_^z<AM}z+c+~(JAhJu~Z0|sod<N=;hFG|&^;%ZQ;Sn1c_R!NXLJz<>m^<VEW3?Q$>FtqQphn>K-mzQ`xU^9eQq;)h{mVa`AnnI6H)&MD*}EDT3a|E8sfvS4{1cstU;C@MvYrB2WOHVBc&I3PV%>}q!iZmd>$X(<A3?$6p6g%tZ2?wCKFLxPmV8kv4>*#OniEQvI(i3NT&~XlKAI%#?Ax<!Fw%n8tpojw7omzPCMYN|*+TXLTO?lMD>2LAE*U9Jj&aXH1_fJffc2AM3d;5Ncekxm?bHL4Wd$-5Ohs7=mSTm+{-CZ)TVbz-|CtM%hFfxDP4pKu@s{8pxe2QgdWqya8L6m3h~jK*ti)-WP?^FVUI9_6qvM%&-dhZ)^_-Je?92`t%)_F>iaf{OqDtVXj$PzT+H@ATVu?2s>iLYosnvDypOtGlTagZqDpT`lUX&&RYwK<89lsrCRZcE1YkU|1$^D=JErcQn!X{?yb-5HhU7YIDGVG4G&}@>Kau1w;K7}EeEz`wJ*^)ovi_wXFfOny;RO%`BJlDwjvH<|2|I#laU<?mlP#Uu%fZKLCtqAP5BHJ90=<zuD5rmk0nw$y;NDvQNLKgygJmJg+(w$IqoJDdDbYjWL-NHkD`rT-aBvDh9P}H(3$x6c9yF{aS<N>q0Mj^jlt{;mg#X?fll0$sQYBy1Fw-{%5uccl<7e&PYSmgw)apRLIqNM@wVVefE^7KmlMZj*d^K}!s?Lea>w1>SClk8q&Ud^8fvAHntRV`xY&NW*V2WDGCcP|6-l&nOKOGKU>+(Y{|e1P+(b#)iTNNKaXiW=AD*zaBje=})zbHDxR>3akV6|B$Y33P7P9NehsBji%WUT7lmwbLMF*1y84O$y;rBN1kWB!}olu5foo$&*w0JCI->sS&_h@0x5kbiY*UyGz>z?_84_PDn&POLq7^W@RUev(Ar7v9fC33{XC&us91BaVR!YskIfNE>W3OfZ&c<(Y3*)$4n7wK#7ugO-+gU&U?Kq>23BQ^w_4orO&L|G&nU<E%K&(U_De`nNdM%_1*YQS|7$g5?G#f?~%3qsJ7WRSoRL9#WB;456dibz{9bpFv!Usi!`V<si$<`3dS%Kc&PqRp|325mDs3;&w<*2d@jW!!I8nt_5Jgg;ykEU4P3B{Pd{~<Ah+Y=A>}&R^0Wl@DSuyRH_}3xh*5iAY*Sq*-B}G{<c<D)S1X>t1R}dw+AHfMPTQO-7pZ=ow#RL`v(Xb#ZzX&`UfJoS=`8C@MHxwVT(-U({FPi>F-U!0-vJ=YIm>V)bXAnpq5^}2AiGSc2Uh?lAT5|`)0m;0(zUUD2h1*F9*g8QOjQ>WdA!#i#LH|ka-yCsE6mV{Wg86;gbJ15qO$Tx+uB`FEYe9c)r_z?X673pQal2r!9Ny1Zjx+(EC30-Y`cCrB|VD^k{(q~-Kz<h;~8<-YEA`+K7suu&o;NJ66P}>Wwvz*Xrzxe>bmTV7UX33YJZ@Se<g6}`(68S&WS*8cW%w7SG1(;*|u3t`r6YYvOTq~s669&N`bC#3fGS{u}$g&xLgP;-cb7Q|N1xzD*UERJmBo*9%}}_)QPDV3Y&|%ATl}#(xabIpv{Ugr5p;qX;VG?gjD@ds9kMM8NSmn+uMlzkOnq>K()Ut+bxLur+q<QTPZykazbD#3`#NOzL^eksG5fyD!RPkoQl*IOV3lc#GL8LWvR4veXi<-ZdNaHu5JQ`Ng?HEm6`ilF?rS)+E7YzS^3S@ps0#+`l*LRmzvl$B8g>aAc7Fwvj3gtMd_akDO@z0a}Kv-$|QrQhHP21{wskmb1<q=#~90u%^YRgTAS>8)>7xRvl~*}Qvu#G$F7Nu$%RK9RSSeYSn$+!-C&U+FX_M0o9$>iOXqxVKA-0(Cnhk=<(w==Cj0j}x#Jl{5cbDuL|l*U`c_WYT;cRC;Lzxvg)Z`XIxO1=Jy!x)(C;MRPuMt1Y#6p_gBg88JSd7}yPze%mRTb19UGoO<x_>upwDoUL%agOS(>zwcoIx_NtR9Bg3c@k`ULB3`f0M#BHIcP+5{0t3wJf+{?qaUX=OITtVuQzIim1m7%x#tw(W}(u_Xcw)mVj^`o|{`e!1=Px_qbGll;9hXbQk1y==9Cv_F%S&WLpW1S*Y*wJS_i@Xof13lkcT?0Vg!M1eh!EFpQ4ylJ)h|MGqd0AHf{EXGUXft+31gJo!|9#Ts2K*5KJLtmnlqk`H@9)dnW0ky+f<!9E|pH}O`Sz!f>M`8I$V44(2AAyRwpa=uPf0@%F(gF2yX?a3X`)4DH6nHzv>`Xaa$IiM|#HONQ)y%Gpb&o&qf5J%`6lmThM`$lBp8^q|_EHmhBq+ny1-WY;XFmi;&()Lc4*fQX!t>EaOi4rHgPdt>P|MK<Txe>Od6_JS+8!y*g#&kCciPFNb|l7^;(CzQI4iA<bL5cJz-UH$a6$t@k@3`5r#H`@hvaAF`3%{6<Xg_N8#nhAx9Iuf+8K?yD&m~PJ%>1${1FZbge;NSWOY8P_B`nGc1T|p=d;XwonGGPuCT1?#2bm7KFWL(%4BjEp`QMhBf!WXS1diJx7>01#|5S}3M7{jAkYP*pZ{b-M+0f3Aik1G?8-^w-eHD^TOjwt0mI96DWrk|j%#DJj10s(z??S`QATW`&&gvJ#ui0N%KQNX3Xy~wMF4Tz9Q^<Pzca>u{S%zpEF`Dwlvj*nJ{UvYeY3Zh&7xuqQ#(qkj&vkAP@eiqJuJbS+)^f)QhHO8PDi;cR8@hhC;_Gcm;r(TmjwReRsV<O0gMMmL?6|@$3*pn<0-4pK6_bd&@z*ZzQ@odvses!=^xt7_MMJy_5i0*P{!}B0@vqV8uqoSi!p=2NG3?JAXfA1ZWsy<4!4}juI^*%y(j$!<|mE|2lS_upCWCZgd&%(HgCg`jO6`Lw$f*q*IoZAMc>6Bin&cA4f~k1vAPi9tfy==VZfd+c++g1TYky}ZIK01%A;VPui)t9!dDjkWM#kpN0o7rFe;bfDjRJ!9o5c<@`U;AVAlPlX;oz#o5!pcMZZ76&=kWiipB`0n2#5>*s`XBO_!#l>1Y5Qj(>9`w2g>^qxzuw2$Pxk>{TTxv-@wNBWfSmD?Oe^%GD}%WoXaZYg$E%KH7+i*ST~w8Iixo{Tus2#Lqap-;4X4pNuVnpNgbwC-fMoVs9TwGM?jqSM&WQ(SKxc$yC!pG=c^jL?JjxJL^$dEZACBCmELm(^oVep+w<HM&#K{L>>Q;X;=adTr?dj4Df8wGMo9^Di5Lj49|!_Do>FCqoR3KJR2Uz{Y1?m#5pU73@s~i%>fkz1raD%kL<Ac_~5>o(3X?T@UdGeeJ5i`M4ZM%^jphTelapvPUv(_9M0t2YSwymJ+sB~B&sQxL=r0~kCVrOWdQ~lsuluxjVBl3bWaVLJTGjkt2CI_HcMcHayBJ_ICM-)=2JF@n*%Mw!6putiRh#(nz!_)7LJr1;5wAZuFGTB2j@Nup>0Hx_UqhxEM{W2!vaxi+ohZk8$}UFuZod&JJGgn+qNILZEwrlcP2{+y|<raD6umSx?FwS)|(RoDOrV3@@K*Jh^~i3bA|Hpl}vJdYB?no2Lwb~vbW9_wKmTYBd9sG#-yCKw7!<631c;Z(2O(Wjz6_el1d)QJY_@@-va{jA_oFczFlCwxvePYvc`cJDfVsk*}QQXgpBU9dB*K6k{c$l64zRr_k5YZmOZC7W46PZ-jPGvM2;Q|Vbu5_b6mMAjwNYuMqJC0NVKY=oYfBIL|#W62yzL>Fl>Y*ZCEdpQ4ZDhxMUtUK0Kr=A<wgVQk0+6wB1nXrR*=+ByvrMLha*8d>-pCiSifjqt`llc6&$F7F59nD75!0VONlG<wjoDJSh>8O9-RMPeu+mv%5Ra_~eX`+0dhjO`^?ap|l_m3XrZN)xPGGh-Smrz8yS<?F{vkQo8LZcS;G7z1&rYzR8`1ovT%-woe`*^0|!j!Jb~PByLMEtz{+wLf63_N8a4b9X|iRyB<$zMEUthf02Dc_pBq^RaCq<j5wGehK35gp9>aX$QWO1OZPV$dTlL^-48~_vJE`{qG@ZW%Eyo|RRn~nij$hwI|osQ+YK)&SK|_+v+w7#aeHlAc5gOQeb=o^EMUQ{b`4Tvl6Ja#N5~R$=snGzG>)_==(m<9AO`L|k8@LKfcNI}IUx~RvMT2X38zldmVGfxJ>_#tI>ia+%^Tfnoh*A3w^wU_uI<J;eC|~xsyaY@;tUc-bS_T;M3uBnJt$#kpnhWBj%=K~J;*y>b0}U}Ta|Svl=Mo<<6-rNwx#<}p%$dtxvdUJL#Jmu!$*aMq(FiT55>+P)8=`n$=KuWRqUc9XfpLQbtc$=Vkn977%6#3rEKEix?WQ{6;3lwiz$t2d*sCVNam01GXw}|KmJX)6E5kBHi#AI!ni&c?0SldzFi0@7D<}Ub4rGyl8HVl0iySTfnnI^p$LkwsM>Aa26>%>BKIto7tyEUwjf9I`Xj*7Fnx01uGpX@vTlsZV~B42_7owRO8;3cO)k*8_>;1-U~8Za0NihEK+!oIO_Wq{MvbPzfV-dVsv?wp%H+8eCBNs8byAEZIOwAdgbC_$1QO{9rHsfZG^Vxqe=xxE;fM6Y;Z0SJO3}ptM&<R3Iwh+T5YEtD#>bo9Xq3_`Y5fM;v^t#qd_wl^*!x&}N>nc<vG2*lMTm=r5)abz=NB8|!g)L>nVX+vIWfo*ww`pA-i=K@Pw|F5C;Y6lXdV_P-TyxyZR*WcZ>F5|V0`@~5~W#ZOvvF^YDQU5yhTfh1qHK4)$53qu1Y<{+agXC3la)cm$ll-){WIF;eC?YRN&6ddVJDDLL91d0ipk>M0$sB1O$UH02CGx2*mMlJRA>aQ4Xm6^nk~YNf1QK0te9u6^c_dLoy6dVh95;Krk3+0sw<$<3j10GZmexFNMfzbP$1zdtc~aC~Bh2WpviZPDtXa7XU7=(fpQZvcE~lLB*3M+&4d&R;ND&`;ApgFC~JDfJ&*4gL9vwaReV<#4=&}pkNuEvB?J8C9B~x*DGGhSdNYTn?)yi#nRSyNVxm%!u<!!3Wp(0{1|u{AZY<5Dso+FH>WlL^OeLr)T`0Y1(MYnMoJ<dzAU7hID;%#<%6~+MgdbCJkuZBr#p25A{zaMlh~P>#kCG*Z<3#%Sv6ec6nKXBXF|WXU>e4~QUH*!6?I3bp>}5#ec&kB+6KnPrvJng6TCWD-@eYNQl;eQJRs32(4KY+J~v#j*rTQQ0|ww&q3u=pN}`UL@@_r2Y#ZfdCvpP#=nBhn#Q(JAq9|g|4^kBDyk(^Gq)xZ4a3^X)-cJ?RN&KbUn}mhBWt*~^wDs08*;NyyFO83~X>mvR<b~EaAD#l<btCs?r>>>HfZ-WH5v2xZTcny|xbA<2&J!1Y=Wv}bzo)GEA{Vf6;s%#*G-J~fFwtoV{3x{tCqpN`i`3gCf^sI~O<idk=@mAhbZpmbl5NeeOPRMU=G_1AqFM5^yG#@`xiNm8LDBwL4Ag|2@E!xWlr8|9BM;K6@x)i7Lk+mkjYcjgvL{L&jBuI(E&-`8d4>Ytfx9PV%QF+2?$bw7Wp<+KnFn}l4{U>L4S5HVy_pE`Vq8k6x3@NP_!LshR{hFCDEm?^Q~QrebGTwWe5%)4GZOWKc&ry>IDCfA|MC%C6|nVCkSEMSXe`v$TD>WSr}mOLn#t+bB-&U<x4yzqBo*x=#R`U(`OG4~;63*1RtAB)RvWIK_0L53lQcL`yCGpL(ShG|;|uj{%Mo2RPlUS}Eui}>nC1=tD8BR-g@-Ref?o)yXz1N|rp*b3nT_obP>(Ez#Uz@A@QD>#6FF*s1qgOdGtQ3(`h7e&MI}`_h6L_-DB^M&*A8^OtPRkx2xl<S#DAih_}51^K1`x1!sg$A3G&D9rqCbmyAOA;O!C86-^CAQ$!#_Z+sLA6c8o``5Q7P2jy)nXl$w(wQASh*lT3)Fnv}Vv4dYa~|3Z*kW|P%JWoYf9#g6(7O{)y1tJz~^?=O?D1t|<z*=h!Iml(m<6=<WKQ+M;yL<T|Jky1q^NR+cFr|MBSY;Cs)(P*sG-a9Gv;Wnqf-&!FVUd4;PCZ91gNfFHC3HcL8Lzu|5D|8L97`tp;qhlGAtWsVu9T<G{un%p<E<{{X519cpS_3=ocn#}3cR!Lh`QaP9T>w>uaPcuq3^-fe331xoEtEiWr*~9WFY;qbVP>r};qagu5649Ww79afs4i=yRC(hwfnr(VQN>%B`;=d&xsj}aCu!H4wI2be_!e6Z_#g!N-16HDRE}=>B3c>RD$3Ijrt*&b+ZEGTk77)_p%c-{z}u5o6jbIiAX>Z->&G=m<JP9^b36MhVoFTwEmy$V_D?-b3>;SPLE3bPJXF^51hK=s&`6M&{`<cQyyTb@Ua@gu?g)*=Zqy~yHY=-$-IfWD<&1yqi+Nqry-biE48|E(LLRWvQEAFR9+bTf=4)#AkDlyR_I+Lf+Sm?)o)4Pq*wT;@4VpfMkhx81w3?rJZmxIWCNhxE4y%~d*Y5TpNWKITOjcG8M4(%ggV}q=3tc4vRmc`P9%MBkqC{y}*@oBs{{^y+Il}2HETEm>!16}3oGCU^1lSSsk>wWd9WM`X-AheT{s9<7R|~DXmq91!ta35(*hT|HQ!9Q=wuC>VP=AdNe9g+-ALmHB#-gzdfIw!zf{{zy2~RfZDluq(d4mPHJgJ!h7lIpOm38|-S;jpliB$Yt<!s|LMOrt$1>*w30s2EO>xvw+;-^VS5U=(EjLTjpwtC(^cCT(EfYcwPgnN3?Cv6%<mIHDIbkTiH91YZ!SLl!#5__$mJ0cB52NQ0u#a32K@tb>g|ItjN^)t1DOZ{nLSCO`(Ci++wKlw{JnOl9Q%1cTGaEZ5GN~>N(fKbG4p?Y4VWcFf?chpBZ*Zv#67<9MoUq*zcvRj2VFAE3rQf|C6mW7Y2^Gn}w#Hhu-(Ki0dg8{v;C>UZA<#H+SF?dT}iBMo?Vi8M6`URG%5<Kk!Ukm!S-B#nuHKF@kUp$E5XIUPRtm$^f{uQDTQ#W~Zz6c|Rs}jp;SPBDxb%BSD2?(yM<NHu5r_vj?d39tRA3&t3lgT0i)zVl1z8$2k;D;zN??<7_jjo)5z1Dsf?lsOF#D%qbIJyd50I49S(>~+$OS6(L!QpELtUt#&1MOy7>bs*t9X2%Fz#0dSr7+S((INV*43KlJI#RMPKy&bsuy0}%7Vc|P;%ljb6Z#@p;9Wst#gzPVuqq1KzY8hIczd8TWpbLuc(mDvszm4!snxG@8_RAhF|ul3`T?G1b~Ccj$v_n3k*~?5{#N`;`<Xom{2gr8=8>)zOegSV{+IKlNu`-Zinnem%^~3I`)qR5uulvFxXH<z95)pXVjJ;=T<7+XRdPCRF~R-iYdrHGsB9}_u&L^bINCPmAoF8V;@`%@X>Y7c;fRAUQ+=Zmy@8S{%t;-STjg8`*2at=>2R6C{yxWZ!jNJ6bg!AJ?OHPu5SpP37vWQ7PI4acGP`K&=imt2;Y%*KbExmq%%LK<X<~@1mo52;XW|b1O?wb!R0wrZDT%6Z*;tQFsRNEUgTfpi6|chRn`_Uihv4#&axWc4dIY~bqpkG3D9~Y-;lL6ztTY30`Q;!{VbU+1S7BW}o{jR2mS=g0G*(eWU6e1rz+V<jN?H(){-l-U58MiPiezKTe`*Syf@R8-xZou?@t_KATsL?LjSb=eKd`HAcXo4<P{n{V{C`EA3AoRH^J?I}GPM;COjuH!eiq{B8}u-rQXp?B(gd1VvpJo{`kJLmuugs{Kdxy$uOfl->TBlFJeXYwsc}YK{Vs@YJ*yU*2Y}Sd@*UK6HB*<WRu$xlq3>L)F$cbb1+Y>VGSG}BUh3*Wxn>Q3g646daQ4{xbTDtC2?qi-|ExpEZr!gGk5ZM0TbSz?y+NLo&|fuIL;Zkos+@jeAfir|tu_v^EFVEcJq^;=WH4JbckDixMz(=x@Qkv?Vdy`ohF3L1TCQ29-jN}SOb!0Y@U&o|x@AZ^MYWW18Pyct6p_AdRI@WxPlro1xc2_^4hgGTXJbe-=w<Ie6k{eu8@G)&-lq8+odMw6Ca+~wQevR*l$5rRmMhcnm7&ribR21XPMm0HIvkZ&Om+qleqQ@;_YH(nqpe>PeHPuBLkqh=x8lhiev3W=*1XHI#Xa(}&m;*vc4YhH%%=@EoUe1|!fT-3^9bC2Q07+CxTM{HSQsZ3io0=ncQO}vtZ<%BhVI7F+vcJ086gt_1^r%!p-xO)9ArbbMOiu$0Y=C<y)b5Q)*tX9VssUlVqEYrnV-eMfNffgCW(`B?UigDA+D!{^Xc{zGQWsBDDw&n;6+v_sDlxWlKEG7_+F=<Yu{@9UAC)zdHj5dBuA<#l24{S?)yO@dqsivgB76o#<i94(990_h|37CqcCP6>M4maOIGUfo$fE(+LzKC9wZ<og}7?-rG>h>%s3v{Rwl76U~8bD9ukq#2tY>z>{JF2VAi=M36>Sep94KVAo+4?rl&V%%!);SLEN~EaK}(`PQgU1Yie2aGVX@3rZ0PSktRA^xZO%t&c$1FrOtfU7qVIxvfg;1d>1#&XGfsL6v1$6>S7DBe|YS(1Z~v!H58z%qGPHLtX1)f8r?t?9k$-5cjqWMf{-biW~y*B(yf_V8nUGQB4N;me67}-62B%!2Q8n|>A9x1?5e;~-*OhIv5USCt<`^TEekxbW$tjOz=U!cC%uAP*8q*|#7jkz7x0AqIxymIT15l#vglqdXS(4<PvZhZe@icb_$B=0=bui32c;rk)>19X`2qw_<|KrPVn-!$3EYT}9;i#74>E$Esj|Pr_De+Q1w(!_H|R<mzFN}Qe(w%8o6a?#tV%OtPodKZ!DTs|`*r%fSVvx-)@SVI$Msa#sMSKD_DpTn77?an1-1XUxTv`bZf!kD5{2hsIHr~lzdr&d-fk5)!k{aaol1^-8aD>Xell2)K#$D$tJ?xGoSQJJV)`x&3Oh&(vAB0a@YwAyrliShUJ3&GD+U3aK(~FPAD%>;$wU?fcLF!jDOi`qtqr@VXu}cRiv=SF2TD%a8X}Q)$k0;eRf?AgDtfBzK4P$UhKb;#%o04v^=vIHNdx$hW-V9Kju)b)Fp1+*+xj|+_+5r}b}z?3<Rw3Q`+HZi{U+})zsi78T@JLM$#MBrgp>h_&?o0Bz+s}iDu_NlcE8us0|<;mmhk_)5pPG5Ge5a*$OXW018$jV@`d`^5KpK4v>#ExLWuZ-SJ97*kyT@HIxEL}{N}TP+f6Al9oS<L%2<fTF%PgF*sk{z---*;Czps%9#7o_d$Hp**OXawwoBrogp9?>-V^fNB&W|68@6U&F|q;H{PFs823cuHZwj|D#dVq>B=m4NEsYUWeMW&NZ?#)AJwklfo+a+$bse%Vds`}FZJ?F=V?F}7S-8Xun(|hp<$5%S#x#?l-#Kj<mR(v^60?lnB#J07UJbkwHG(juvpm$^2k|5zreQUbYU_mOeFdLJ(DKagx$WoflS)kZk;6aae*Z4nz&P46*N-PK_}r3&?}y)JBT2>9su?1RQncWf03yt0pZH<t7cg(nw9sz_PnQEcP;bZSa#VbR#(!<?vv)9p>#4Z2HYc5$LB8MK9`g1SmLq8SFrW<Rn1h7`u!NLn5(hz;0TND5Fv(puR&s74*6Eh_$He8Jm*FAsmUb9VqZ{gF07kB&<_u{S7hjwG<LS7`)?9{7NdVMRvMes+?1Z>D9M>owf&*4Zxx8@J^sa*ufJRvnIIYOfCKL(zoW}2YsUII`q<JktqLWFI;kTmPUNBb@OhpJG(6CWYs;S|8DA%&rqdyL76F!(lQp8Bg#)Xh21rDY+CiEN1-q3J|s#9K_OuQg|xk~<P1Y3e^ih-15irrpem)b_nn!qljIcGW@-{03|NnMc%)qbtS^Ib+*G00Wi4o(iC2@$%_LVQR8-B85W*tAZHdRr`}L4`N?`B1EdM9W%jZ8*S?)GD!q)~=FRsm8Hro4>%T%TON0Pwxfkyz7soN-P=OKgK==B-mL1_d*U9e3NY}v}wr+l9%FcI4ND9x?Sj<Nm1iC<F?(LBuRw4cuJ<=hPSC}RIDRHSa8l-CNh~o8l-}!b5JUq#>OR~L#qaGM^|)GY5C?^ia=T7TO7@g1yhblo-Zsdl0Za3C0%gRV31taP;7c9i2dr$!>#AGWF)4xKKKOE=Cxzth0vrvcWqIFMUwZj_CVtr@ZFrNv=2Pq3ZyXD?q-9yZ4ZM9j4AH;1PjZs460-5DCeank;*(YO0**uXsr+9_#JT9P|#ur9v$R&FnCvH@RvH_l*duJ)WAaF-vb<F<fY@`OY_Rn@K6XiH!9$Q#l4_4)s6-nc)LTCfatOoO)~k+QG#w`1kx4(6Z7I=nGPq(L;9u2nA}T9AQNI&!9$cXsKi%2-<~2tG$myrIWW8k8j&FjUn^1E$SW<G#jJ|^p2?My(<p@x-MP-lM9Ws&Ub|uH#sm4{8;Vli2?%=(_vB5sh;{z-bSSO|JJ7bjbKzwd*jD^)kSz>yQ(P5*TgYwHZ*8}k7{Xypl^t!|S3FLv6rF`6{YC++)j&#kk+4*V9o~`k6%(%&mBAdLf;iCo<W**Kj*3Eb3Pe9oFee@vIvW!olAoaQCWCRS5(ar$La$w@IMKe5=Nm}Y8dpKcH>?}4ZRG}dY7+xlHFK!=G)3E9?`E?SCpl;Z%E+PuKXcE3K5FL84fA>fhi>I`5Z?ie=iV?*IaV(y=)J_?LH;=s*>!ald?)!0{Qqe1Q{v(9j#fCchqt+L&M?NDWDHQ~asn)GYHk>iCp)!<f9X?nCh7Ulj_P;#r-^>Pn$}D(>0F1AgNiT&2+qZ8q?{m}wvCt?R*4={8@-DTnhrWXQ-fv#YaKw1f(P8E;$tf6`1k)^6%AVe7KvsH<KB7VJ2iRt9)S@3-C8<C5>_P1xcoHCccR(K>sS#GMKdP>gv`pxQ%AuGS=GcHEH)*sILH7bG{3{0KdcF_;YZ+_2suQrq|zK%)q_3kcB@?D`^{!q1?b*X$5+MNKQ@W*_o~VE8&RT=lLnZ{5kbJzZP^$=$;gG`g+u@za!pAVaPb<ENP4eX?K)xs(!wefarmeX$z<^LVYVV+G1h_WTQO$>Cq-Be7Or!ytObAIm$;^I&m+YdGWu`VW85gLs4%Zb7Wk?N4r2A#6rh44w`G@yT+4U+!^UP06i)3|)P$il&2-4JR<5PlMR{78*&EA&UC`$XiLa&B1<6%E60VH}#${a*5o!kNQC-6W6^s(0EYO2Z!m^L%>w?<;Q7)&@GQa8qGSto~{PPHlA$)A&JfpJ)5F28;bM<bs6S823^Az~Vx2E;d3WVsshmR?@eXLu*+nLz7@p<wrp0RJaUgq64c9K|h$FnkrFkcr|kr1-T`RE=;k9ZKlJ|Md0vSB1-n{!wD4})se3AL2H@VJ(4CbkMej=7P*Pz(lm)RB)b47$g|<Bfw?;gRb1d(;g3Jd7WLEW;ue660#ats<)j1tpVE3=qGuhn9crG5nOxn@G6`<94Qz1cC!=KjTJ&r_l85iwU{jAE+pj#J_dB&0o6il&y$U4b2bLx~kjv?;@1ot^ME|OIoe{yr%pk6Hb$}*M^SG!j!4o$c2DF$q^JEf|$Ipzl6UPn4N)2Zwh$4oe_}tSWkH-rAMdb3v>Z;0=+eT<RI+QWCtt)@#94#`4CA8C+Ebd$XqEb7t9foDZWgmQUQ6?@oaWx?;E_C{Pc5-4fa3a14|_EtgGScPOW};Ay8AjM%;81Rq|HAVb<YE#582|<mt0QC_6yFYYmeHA*UOsVpHG9p*vu0D#8GR-`)OOzAA;QuTbX#v^SH87Y0^OJE7LM`K5X_0pc=aVLu!3{~YElj+?rCTsRA`6YoioEWhpYXl*^BsP<{+G+}3JZ3=tz)!0Y#@v?pZqNAf8Dl_J0H)>ICWB$cF&xtk9@5OB%7iKlib*-BKo_1R*Ht@&bf*4%;cb-Z&9o^az0MndhGgb3!*ze9sYE0UGwg;v@(6RX8gnw5~{1!!))1_s8hswpXZ1tF^+bV>wH%-8howh(L)^-){T|^a#dA~T;X4cGsf=Neg!+hO{L<(Z44{sBG)qgA;rZaCR(anK2btoY%yaGK}C)jf><h|dPfsZr_Q&rml?gLnQGr)4@RBro<5okyX;8hvoO~c}IBV+!<+xV1B`40}^kl#xnLO+({l!7UzM4~vU^K)*6q2mV*L^^fS^d+hX5IszA$TioS1vgnE%!Mtk+Uv;cfVlb!r2+Jg>U(NLFH1ogq$^w43na9=0z##4SoJgyeHoq=4oD)oi=07wf81%xoNt|0r;A$LGNrC!+a*>9sG@qq2gD#5Hc$FD!TLFKUU$yo@oX_r&+l=Ej8l%&3eVp|h%A3VhT|SZ>LIt+Tn#(`mE&uK(uQeZnvS~dP^3_SvfW7m1i+Txg!L%KZ-lnCQDLW_e>#+NU5N)i6F_GsbJH{9)>BD-)8wXgv<xj5-RQm0CrV7fx5~!iZ8rf)M<9%S+BJ8TV7rB)<2L_do=DLt{Xa6)h#E3|7xBXB2+Q9Um|DnMPpz(XRnf-D0nCni{OMb1VjE_e;~~HBpB43#lgW#iE}&1Ez*7-eFR<8I2qzd&tnt_u#&>z@I-HarzNipIo)7SFc^rXLRS-1D!r&%S&W78wFnF?N)N67AJ0$HSGGWhpc?Mzi4C}=Xfd%(DkOL6ws>e!HM2pw>CMSgo-$UWfk7Wa1<sd|BTP(|BxQ=w)Kw)z>D+YnCPLq%arO704fMWpCfzmOnY5Ni1Jh{|)08H39lP$3Eg`0AS>sC?eMihduQ-W#V`vatv0mgeM!fX$ADReFO=3Mh*6Z9W>a$b0KE0%$)Fg|j0r7Fd#5;ZI&OgcBam2^9)d)sW68wyehH~a^wZGSG?)d0OQOFoeR4A$CRprIK3N|9cho`Y<Q^~SJelKdSGcFs*vF&6E)|7NwQBkmQxS-auz{}Q;=HoNBPmLzXL*&0z)HU{7f`%i@NoGZ$L$yVt=@=bU?dqQ`_qrPT}G#>R~)UkU~wkmX<x1$DLF)puXZj()h@Ezv}*v#`ON!_Ym(%3>_Vz*e5TV_!k1I+NdG(4)Dt?p`DB3Z6{V9s|Ji=`kAdi#cmbq6d#7XvkxI@`$)r1P+($NvZl*H$xKv(gr6OEi3E&!~T~wKoGabN#cvSB<F>^elHGTe#lI=52;a$DuHwQD{MnY#YX&Ge6Cr>lAo0IH6^RY!4LeMJ4+3L)Zxa)>SibF<MKe-;ka(@$7J=$1pI<j3V!SwAbB%X$j-PjlGlh1wlH6Y`$47T4`g=TQxhrrRbqJQo5|*y0o`bkdEP@Ty^#wZ}$Xl&oixJ8mF4ZWs1hdF!(t!(gLZY@U2DM$00K?RGQCR2xG%6bC&_<WuqlC2Bm&!9vE3OYA@;sSb^k;TdcQlf}0sNzaQlQb53NDZkM`I7d!V-;#4+*q?Z5i>mzB?5jMk;IFw3O7mzzjPUdY><_83dJ4CFI$k=F2aeuKt#=Sk1J_m)h5~VLqv`)@t*&>xI{sptU+JuIz&S)kH@2AMktUb%|Map-#ObFgPv-HlF6l!|nB4C>gt8mTOZ7Yg2rj|wkA=+s7)^AhTnIom+ORubS(t$Ngu?2TR@BE6Aj$|=rp``B|GU)_(>lsXvLvtb*N3`~0<9}4wz+;2?CP%D8v&I3C<5vP0r+3q22E*VPirO1YA~ZOqM4TUoR@o*8xelH01kDUfg1t-bVu+2?@z0ikT66nFUzHA}Zbr+GrMH<%Zh)u2nu~8U=7o_yOoA}`t6;|rA{X`75WF8;gwE+jfJ$B6KPA)RMw&ovjqw4nPJ)?DD9MCLh_1@*GnK%sO^!7iiw7cf<Os^lx~!cY@B{USgIXuy5Ie*b;G_Jd<jDGt22%}iZyLvGY}llT_M(&=K5Wz#ujw+JthY`K%7G(T>6DLW9tXj_QR%9p1YZrgqj~pWgG{|ksKi3y?81Sg`65P@qCF1I-hwE~_sxqkDhN*c2$h`tS)z(_lKbHHIzNtj=(aMuRP3Z3ie97P1c(UH-IDN|#8by%QPWe1s$oY0?!k<t=pGq|eAJJ_kZE0#+Bbushw2W|ymx3j%JaDIcbO6cN;_aRjM9Ppibj@O@$DJJ)~`*FTDXGQZyq_r*;1{7gci&}&3te_ktg1LC-=@>+#mp?fu4%~kMu2I^=9OPtPhWR^b6S+O2<?ILo1YpDmA&C#T*Xxv*kb#83}s7pvA#fpJj_{31!Hv>88|AcDCm@DU1XG6EP4LxU1j7Zbz5GX};--=5OM@UbIIxZ6Oi3!s_~HNKj%}HY1|CXSRnaQ0+#8Mm(}9u9U`7!JTHBU4kC2P#Gh=9p9;{qL~0}h|)X+V^bM_SS!BNgj(IK&I!!PX2<?p;Rtbxp$pQthE*C;@2bm_MtY@m6;P=}iwuQLrXW*NVoI5o%2yA;&5TvkVjECk{edPno9HpUd+C<|z~BU_R_WGJo%0U4Y$Efa#uJPfiu`En`UK6e0^Wkdt6dr-wufOU^MLZAW%U#`G&o{$?HajA9K>Mjy1g<dk8JQl<YV|j`JJfbwooq>wle;+0F2_(#vf@u)_P2JZ!!^n?(eRj#qVUx4yb=ju>`k_?NVHv$03fqp_deS*0Xqf@WWvq`SxHELPRX$UzuHMk?VF^N9|LN1`urjf~2vsk1ac}J`9lGoYI~S)8hva;D#LP0YC!90iyIZXZ;DSf&%JhpkJu@5YKa~j#F#s>gw3Q81uv_H>nkqsrRu|2{AZ+D7g1v)uFZ8j;89yM`91}oO`7|Z|P<<3dc*_0-!GEBtkR*Xk%R02^9S$T2Ic0FV1}cs4_{uz~RL5vhEyCjb1t_G3DRahHM*_A~-of@F&56Kx-%y35$QBtq2UV%Fqlhj2FTQdG+toMa{|A-i|59=sfgFE~CkAhR0kh^PNrB8^6^)L<r7gw?BkT9t)wgV%#6EEFhQ&meJHbyF!c({I9j}AJ|EB_le#+uS`ra(3}@)hdZ_3rr1Cu3=__^1wLAG6uT-UR~&8b0_O!j*SW|P5Fq3#CgwQs4XV#n5G`j#MOgYlI#r<pxf^d+U?BU;+s&{-Cw-1o^1BSw1RUEWu)i!5U=0pV9TiKN3O3UW)x&nH(XTy8ta)gWRmJPnZ9Y`4zCFo}0V9V>6E|Ioy-=lWpTx6AnY37;Xi`^^FK6Qs6KK@M7UfZ6pFCqP3H~~=xTg#~vW}6q->cNU-VV*<eUw%|-F+g3;#^edb!B>j;kd8@3ae_fuQE;umIeBle1nePta(BwZK7*nv~)%u+<_0?;{4cR{ydVuvJF>FHx8lVW;J7kqT?jhUmfrg#qh=xi*R1wy#fiWOk%NxjckDAHmU$(6Y@7>T?bF!j*j$7u{W>YBEhp7PSYo>%t`7Y)OK-zEG&$bf_tEKZJgnu*}$%@2f2^4!r=zS?Yh&qq;#K@1zN&81qM30msh`P>8S@KgT#?=3<Y2fglA;FiBP+948$?Nink=seOJBk!Tms_kkQqB=6gEb9&GESWuKf-KW(y-_rM9l%QzfGmL@t?ei$+$MIXN7|2#k~39toa1K0}J@$@xx1lZbC0js4s2^Bbs({|+6IV*!`8%2ay%(|w?MM^tCyg2I2i6Xc<Rk6?{W_RV)nRi-|bF+n*`P~=`#ehcd`Gx16Hw>npY2Y#jWW1lfxxlb93Ns!@SafUslpyv=gTQNp&-K(Ghq-gmp*H$6J^)3I_YEq251w~bcxYxz61kTEoiZn*1#0mbH19XX+})SP8m$D$(=s<pGugsG#h5Ommjh;u?jrJQ%7M2{G@6Ws<483M2o$^TI+A2ac?~*#>Ljbpmw+k^;7fXOLrR5%+0>f$2CB?oz*BeCb#M4`TMA;Tu!<lTocG+#3Dg2Bf;j>KA+?lpR-pX6VpDK9ws0s8m;^gwL`RGfD>>m`Bj}4^@umQu80XT;1Za#Bx4WPze?|YdnQATaZh(K#l0PQ;S@f5Zz1iB!6L#ujFf~tsV}tUHqQj0JDqxM0k1-!D5bN!dg+0V$th<0$Q@W4hBy3F{oJfrhY>J$gII>A@>D);Sely_qNJ065cMmXk+=}SnM!*@~ubT;{v8F=jdi$c<T9M3!K1YMZcn)|2NN2v?3H@RM6q^)HBr>JBY4eyibQx}@Ot{gvW!8W)GY(Zg(eTlFLL>ZS;_yg>TSlPYo+k-5zT^EdiVY#6gK9!;+u#IYg6I-=7|3H-W&;X1_dc(r^e^rS>6$|rP=i$@`q1wa*jcg=RL$;A7Czb@)yn*j4M=;Dvy2M#y|<@BY$v8dg*`0sY(xH}-|5f4nqdR!3b#2xF1uy9;YsC7!HRd_)iFmEm`rte8}GyR@(I|=+;GgXbXd#5uXMdG9LQ*verm&auVYOpc`qlpKQZ06dn2+9A&}{<XN^$rE{&xIjlS&`k(s7D0Fh1XDFNHO5Ck5eO6(E(X?E*@1E6kQsWD7;D<nk{kWYC-*8g`0WzpzOBioi?QCW|!dFQHl;~W$ep<opWYTyzT4<E@GZ#-YX9Z-DdRKbQInEN^?C>-S~8?W3<qt3Z5oJ`HF{>cJOLDEUbFU)bMa(m#9LkhWq&t4jmLFbO{0-iGGhVQf?e)J50r?+EW1-uCkJPqm!F6dQgIhR^0I-n(a_0R$G)4GH}!87e9<`lBm`xq=%5sv~AEX@QOmi~zkU<+5)2kg?|S#`Z_ab`TvfErqD$0N~gR?@ZR;iju7Q18~N*Ev3#@Z;*7+b)xdasX%{Bt(5nI6XdF?lGQPmPWWbZHeFSVzIKJ$RV~YDg@FAho?TysFmkJhyK>UY%JUQGneS|w_KIU9`L~#yIzCH(tYuzH^53qw#{=+{VaJgNvF(@wuX|30B!CK-7-zonpfw!%+Tu#Xb2IGLP98<-RgacUbeKzSenHnd@=Lp;f~{C&i`#j>lLp`@)6l3MWXc-8ft=&&6r|ls_qL<fZhGvv;07_)vt}imj{we>YWcDbA1(ynn*FYpO8#N<!%*;-eTR$C{ta=(4Wh1L1fNj?A~57(40ENXDrhq#vAHYqebvn4QCWsiVlNt&)63!r^&79g~-io9_{TS7-<FqSuXKrMk(<?;1Qs_RZ0h6$^j!K(pKLPF%xAD7-5gGlL%AZA#Te9v(Vl*Qr%4i3C>FdG^4CGXoCk%-2e#TkA`bCwM<^b%>lD9D8n}<4@gA=lt3mkEm)_L+DR+xuAT0Akeb*SqF3d@r{FPG{Un+(ze6N78jpegL{_LGfQe%bCp~3XKG_FWIu2Bvh7PdcyV>sDNcWY$c@B;_U>R4WKpEt=Vm;Zu4T_Rw$Tr$8n#a5}t_OGLp)S}vE3P8;%71&&FBbGzQ^F0qBib<6NawrKZIt0=so?|1J<;$4{O%M8c_))rms3V<wtD4P8Dsj5E<pccbInMzrqI>INErxIB{*JFskpV&u&Z+vQIp6rql?mDo!P=Dz}jiGs)J}sRvAVpNOA!<1}$6dWmj`=@>77UA;GeCAm|PdgCOm+ng;n0eLgCd_=AnCb&iPXol@{{2Qg1P^a+K=1}#7=P5b=9WfRh#-=*dpR?2*4t(Zi{;7lUMIYMsj>6KU$EP?`C&88Y)g^;sE-G>tn-cOqRF+oxzR6^pdbqafHUK+h(eW&*aZU|0tu7|wIu(0&j9%iOI`jW?BMDbrF=+zTav|v3o+|M67&I|)Ru{IG8js3mDk3cxb34ftdrAlD_rBO!DVsC7usgOtfH~9HC7ReLEqFewGxl~4x4j7yonKKq0XeU>qB>un$H;-zd;7A77A;{A|GNzA82jihy_V@}cyBiA+afdsQBqUkecx#-&zUM1kVx~JW7YG9VRqi+6JD|Q8)YIlbJnCR66b6aKLZlAQz-W}<hFVi>FJM}cYLw>-w~p|Y8~L9xW()z!hbSU~5kc(%?$Kh9EiqpR<<_P|qb#RyPolj?gn&UGL{P?1&e?&}{mEX(O52tMue(plTzdyhf|x#IK#wVJq>3Cl762Key)!p!m{HWQtl2QH;9W)rgP8jDjytpfRygRhy=HDMFaOOAyKCCi`Lye!xKcw)bjw>OW8r=B2XP7D{>Ua^8Mjt6-e5}I9jkPm)4pr{5Tt!xuC<1{RAQ7573IOdW-W)Sg-(XL05xfj-{)?~;MSGnP^7Iyt+ql~KLLuz7@S~d;*kt*K3?;-04$JOt;*4hW*Woikl-yTldhucLbB-AHmX7(g2)>+kDaA}SBq1oWE&WdxH4ABtr=6$*it&tbOyEyPu(8ACd}q|c8bIe;54Pe3U_UWh`Ccrmx@ZUR&XmNbzRx>)GPC5<{%++Sfz%e2C(Mhg8TK`>pnAhjX7gA7!WqGC^lY#w^S6YM|3SIwPh<RY9$f%{-&?b#}85%sdN^(Fhsa#unbA*RwZ;=xp|~<dnP_R&W7X>#>a=IJifNPBLXv=SVqGsIs%W7y4RWR4I~zRP>E+MGS$w~7DYZ~KFJ0@2@>>;=(9|BOKKQ<Du6q0tsTyCd2wtw_n<XDzKP|P7F#NTL(&wJ993|SK#OfDnq_1>)%#=l!#FR(t4Is}_=AJD{DhTB+c&@d04|U}qTmSNXvQqV%Lu{}9=R~%KAj(F1kTe}dyoNyc)Mec7ctNyP6xV)Y0`acEj#b1hPk{sVb~U>X@S$NZp%h(;fzzt=ZsG319o>W`x<A`7?=kJ9-@9iIxC{oM-60_lSl4rQfHT3ubZmXMOg$F#*NBc!l37XAZP23j+FYG_jsVQ@9K!MYnTP7T#b=vK;UUELyT04aYdJ%ecf~!u~UEtnYR1vW1|@c(#G^_x<rjJnS!qu?N{X_SCc$+$}$k(ve@J%!E(ake6W}{OkVYA8wMLqvZ!oYq(lHj8d`M`B1c3vO8i)=s%$Bnz~4y#3_Q(l>GirgD$j{gmRjsecH<JAz2#MaBug7fLW&6J>zX$q?YPUO(;1eS&Y@hcy&FF>qR*o{d{>MMDK#l=hA2iDMaqyt>QmEIG5R=COi9wFGoy)0-s_0SdiKXl_vfI{bA_Lg1VM>*zN8*b!-fI4n@DcP@?c8dF*R3<h?`6cSO|jTfhR3m1<KqGbp@Y_GS*{LNY1dUx*rM`%0F}i1^OaxK+CFel}yG*vncGcgCv<Lh$bf`Puo=MAg+2Cqwy%&Xd9BB+B_n$Uf%L|>V3h&5UtvYK#Mk1fjH)LTd0?e5RfiKwxATkWL#eww<UqZL?}-?ww^hhn#*IVg1dfoyJxq!^a`1Mu3Y+S-g}yAa4ufbDWqhBSo&q84VR$Kuw26z66!AeIfzKZhKuDi?_?`U-!ns2le)?XvGCZ7`}Y`#cxDkHAs}#W;3%3{>olLG=xtM#-Y^#;m0sq|qsmY=4=HLbN=k(FQeR6#HHo-aR6d*r$s+#EqmrG6-t&`Zh8lB}7IZqgP7bq;T72h^rLaK5VnYvlL=2Y{qcX%;KIi)67Ixtg5Hy!=i*R%`&dQuzIC(*hCL!3{GZC{Jo={N9<t0S#&)tX8PubaFxCyWV!RACLwX+uxm_h;t24tajB)-ag1s{x&zW3>)xd&=Sx*R7TXC5RG&&kBI)Z*Yhwb?92EC8J*w>25i<9h>Qia~-wb7?PIl8?>{P^33rtzpSEk(pzFAWbO@v<sifxRq8hp@~j5cGZ8me^0XqO5088COYv)22TW1#x<5bae7Aw1vgJDFeYf92|DiTphh4H80>#Vw8QLwb-eO%VRIr0#m8m2`_Kd!7<fr&vtP^use;DnhcVRZOhTQh4z?EBMQ1(w1HF;&vrz?0M6E_IUSjCG+%Q_K?Yz+P4KFZmDOP;*0Q^EB`oU+KK-mBMps+08!6S3HFEY7eUawNk$$Le8+MJcxK0mkx!y;D5j;V(g+Wk}QK6a#>hlG!3xCtHsUE)a=K7gER2+d?s(PSa8Jv8ZzUSTo?0m*{)L3d!PPncT7j;#~m7mL_*$5{!AoAO$+CVMk?MqC+_7)Q7z<Mi?Jkcx1Ux3#vv&P3usItU6APSiV|D!`Gb`V<JnDOkiq2gj2T9~WTY6rnrKt9H1(+Oi%<bH9nS9U6xRhs7eRi`cmX5~DUsyu60P>j=qyiM+9Kc$Zb7<esLn>cVT8+{Fn9d}Asp0RQ=<1TASNx8^?bH?kt+*5bYNWf<U-J!t`G!3Ev5o=MNi%3d)y2>RLc`@?h@;*^T63!&cl`@Y-K{@8Sw%P#OEgO}IifTf5_nH=NV53$HWpQp8EI6=982a<_yc*5LoZznD*h&TvMP%_SA?dhTE*7t8A-}_$Be*uYEvRLN)bl(G@2ZtHAfxryjl-4q&=A0SnP;W2&8e(wykJw`w4{aK%U^DTcc3Tt{wxCoBP+to#>2^Hrm#QYocyh<5+v^Kt9zV^_mO#VDh1leX9|8l2fjC$o+^nLs!%&oJ<CFmCr^CTTFzRBO%|gOw-+~;pAmcXP8gT04FrU-u7wieVd5XRd2+_30V;5t)iu?#LMjOor<$QWAKxmMI3ygV@)ss$#bfisjgW$1{f}!aZcxW911jT+#nR2oGIy1)aloA~!iDVQ(AVUi-7r8Z)H~Ja5u@_slbHsQOw$wgw_zfeik4x%gNgWMvKY4|L;4OE%pEdkf(G@9VRDh}{RlAV+{`piUFIFdNI3O7YH0zg0Rluunvq&lQ=&Rs|g+aSVEXJ6|^y-2}@xK2dgYk5#xn_7|4hw4V=aDz92?c-_jSUVw4+rzr;Yfea7|LA$HeDh>?n+*`XvG~2+dL?s@Sp7tk&LVi2B1o)$G@O~gzStqyjGbVGsD*hay5$o%)H(P`e}tQvz})mld8TB*wr2@*hhZ9=lC@}LWm2>R#7$MR-$x~4cq_d+R!vkp9CMO;CMTwJ@!~*NB}}08DJSCcqQ1RVM!kwh?w?9@EwnYLJmfO)kr1qk!<>%DZ`*}CHufxdMLuA{rHSsd)Tt7B+KkZbtgZM((LG9G4D^jk*;p{)I*>LOTrZO=!<I#i>SBubPT^?>!-;M@D(`aA)awf$#jRy^TU`&Rtsfij%XmhxC0nI0GX>qG!R3cdT*1k48Rf3NcdY8Rg^3)q2baY<m_u97+6$dJx>+m=K-?7r}&x$!CDieu~GN}e&B1nUslYsXEvJRS17+H8h3nxK^SSR6c>Cc`6M>ce!cOF)vUu-%MFwUWA3vdC!laAsDN*9Vg{I$vK~27`~!0a7VlV|xn=bB4}(+dV}*`z|AM429V?g3#N5w{s2Pxb2cW%aN=&+-%YL6t%>(h_vqsD8XnHK4SK5GyZ>Ha;=CoUs0_aBL4n|VIEshH3A!eTPtzQJ&JeKAPk8Z&Nu&WnW;jGPvq}m_jTyUVQ8xQqsO%X;1Dbp=i<5GgM)-CqZrFGF^JabD&<TK)yr8#3a)nKl<WzQpWZb2U6w;HjLLK~zQms`e;!eGz@rCTrmxcBAsUndyj;Vx|r6y{VSCqLw0!Ijuo*Kn=mfn01{45%wQcN<Y}IneQWQUT3i{fB#9AcCNK8VFy}#OA)xwLFjP=h(_k@RGF^(F~CU?@-3FhkBB_O6RH=mD6!VNJbdr#7B_(wlW~oW-7X9sixi5ztt^7Pnh788dO*A!LW*Y#s*%4TW9~M8j%l~++`cFPZ^uN%C@(z|E&YSzKv=vSIi(6vj>GJ*%eoNo0|M#0_G&t#b_@6y0R#}BaDFP&_Bo9^p1Fi1?dipzhx~QJLWliI5RyNQQeh$wq$L%X3{^&h;C2aV=u-~i-|O^r>1645+8oqU^|UHDRpaP3@l>vC|o>?2_MxOF5E?~Rz-I|@$_L%C5F2Ht{h!FG;@T=tAwNxAq$@OP=R+(7|YdhN#`-E65b^AEQpyxm6=j*GX$5zOBzRAtqmJB*jKkh6BtoBXm?TO0o11@Ha=(cQ+!$`K(M&#q@LG*kHb8qvn+#XK1_tpYL1eWM&qg#V?l=TpHc%Ff7I&~qoHE+kS`&>`Ow>jk}fn`b2^p9B*rqSybK^VG-VyB6CK1OHfmE*cGhJFT0Kuq-HeL{8CNw622#7K<(|fs{b-k_hINEml$$=KB4i9F)&Cc-Z&<pe*j=!+5r<V_M3IwI?os@+tTM;j2J=Ieb)j^;q*Om%#wX*2n-6UaXZWd^aWoAAdRqzbN#lYE2u5Mj$}3wslzNUXijU;437nkUgp3XQS5(FE?&O<;IsD7ESjrHJ98?EN`CfoLzedHS!K|EoEgz~k*okq!U2u$Qt24~Miwmi7RUpRoVwJ_!6wYi+;;Pkvh^s8a;{{jiz;!=BT);K<h@k&i)@GQkB3ySlIE${lX;8ZGc=Z0&8RP*F1$D58b6=aw^gtnAc9|uQ+)F0PW|$%qoGemwx=<~?a&RhwQe=!{PrB4KV9g#jOSaB_>tPzk9{{FVH2Y+UkQ5@1$cSByZt!S=2J9t6s2^8S{+LT#MjxI*dMELQPfa=rL~JRVAsze!mCzzRj)}!3x_Hop{jn;5CkZ7e*ssAX2{6W@V#>Yw?Nx!-XD4j_OAQ+Hiv~TYm=sf~WWy5_dI*W+e+#z|MIP>1HOPE)vE=#113c~L5nPakYs-=l!q!hT3hi9wZ9BcN+ngZQOI-QtFd9$+0z?1|HT4gM?dcj%0<=Jg@8Sbja_6!?=?I^OBXw}P1^H7qZPtkA3lQ3>VAy^C-6{g?C!~d0Wz?baWsBGm`?M$vnekBGHR8T6X96vw7B1a8cK!YW?NVxQT5yWnCf<+u0;^qz<Sp*3C0%Q0NM&jY+SH+8|9D~~+2%dZ3cxV00=G_kEW09ouY)O^L>ap{(%Lt%a&l(tJn_?$-vtRcB=n6d^5i+-=x^%QtRxRWn2+}%CfvA&-U-lP!nN==H_`3@QD~<L?f<q<#VN9%0)}Z)xa=25abc4Rap_jI;7K6!ABD{qXBc;arftUqkm%>Y@w>y6ixWx_u%Hocpmw9Hf|11_$HOmee(5k6=i$x%=W%pd=+`xDpb(4Or+|^h6ZRtpYc3svp3F5&fP9~@5`{gulF3fqRuAHROlY)EQY$J}`UD*cJ`6k>mM{y+f0}(@X2gBmDvcnLK#L1?cE&$NJP@H+8b)a&evWfge!e+nqk6aeI0fFMBcjnC?|A)@@0sAT+*Qb0RVBf<qvY~UZy|yKU@Qb0i9lElmX~x{t7?$--qiN<);cxTNfrZY&D<=UIGuxZYbs^cX`nR6EAd8BWS)6%Q8UcykT~cT`9Tnt<Dy6y>r6sE;g>j?6eKVXt3HYes+UOt5I}eVEgw3&-^e-9;}UY;_c8*Ep?_O0w3i1eWzqJ~s#w@N$gv)$>r0CzVx>Ti5*EBn=CuCz7(+h3>PMZlj-SX5%9$C}Uv%+4w4SY}o=xSh={P|HX`=~qgq^YdI&8h+H?&(@D&hg(PyH?f%Q7*H^+0zD>pot)eI0ycu%A{sangm@Mj#>5Ao{B#5!v}42)NaLqOC+!$bpJg$<jqN>GDSnN(S1ggds4T$`Jy=6~(w<W!A!m`+FBksEo=cp?b`gujmix-pE+=T%acn07{_3zk)Wrk;xHB*s@m96!)lpBMhjE+^hkLEjBFVVvp4IDPK%t>Xv4jYvRjCKywUdnHy1UPH-*sQ}gm;eL>#btqxo5RP?rF<=|4u2=L6Q%G^^u|I3xY&km51T|c$&7>C+6jLQ_YXa4+Zi(S3L9+M3ghHH5r$r<)+SseGvtsK{G$1XJOKmb{&i7>TriP1btqGiNDm&YNL8&Cz?Esy>H^EG8UR*|(P35bBvoNuLltYJhCx3W8=hs6--8<T(Y=J9=Vh(~BqSfc|?C=*Qw(-FnwGTK3hbV{ZyEUbRovd~YMGro_BhKqQSY)q#N7Y}3^yW40W&!HbnTGP<780xpwI_@d1qIoAck+ZL7QvXhFZ=yYCjdRhs_(YmtJ&sI@jY%n}1!xL~$FBY2V*E~JVK|GW82bg%M0WV$daW+9*XV}W*+07o!G*8OQ1k%gjI1_;EnMUs!9{SZTdPyrmhYMXZvdqJQ$Z1}_&A$~%-9P&M7%vsI*lCFxs+Zn+YIQUrOo)zqSaQkq?xjwB|)5(L7qEH9=2UwjdsP?(Ah&1hUCVU)Rsc998A6Ov$X|C2(TKg`8kB7;-5BbO@lRN1Vhe6sX>DOC}Z&DsveXW-of#?K#-S&rG-fY^ndSg{eEXsVM$rU=~DnU_+vof2GVmOuy6t*Dczh7)gZG?FA>3~Dg)=i;~z3{B6osyXSXv^yNALkfqrlFo)%F|H~x!`LCba%xQh3AfDv$MVo*q1L}nRt#!oBaFmy?LJ@^f?8h%PFbxjg#1H_P)wT-&5{~qIo=^L8PFXpYrLbC~$WhU~TbOV`Ac01B8)bJ)CLRi0<ugPfu{0e(qL;-FYyhZ)nY-vNu#mfeb&)g#G=A7rU$qx6YXQ^U`0n^4VwC-~69FwmUG3Z2%5$ITQWB!DUG$|sb*pGOyQ#6N;@Dc|?TL+$N3LHE?xFEekThGm_YQeJtBuKuK3gHJwGW1J+Q9w9w^L~U`Iq_^rKSrW}f2NPgH2%=-IzM@LQ309Ox~oL^jo63IAE1?}eFayd^l~L?UoC<|Zym#oEgccCmpbBa)Nm_N^$86ebQta%Y7(*B^Z{0CtXWUaPyGl9Dl?3Jeaz5U(|Rh2w>vw1_%KsvwH(Hp(TE)v=J4mt#G?PMB1-plAOMVo+e<U4Mr+G!UpqV0IQfvZCD;zE&KqPjHk_F*)p(4?PJ<Z4k%32;D14J#-N=S*V0w!Px#ZziS8c16#%p9o{mM!NI%1J0cRC&{p7Vs_`L=FAvfSx#*6S^Jw0g25>WA#CrcxS68PT?19W#t=)Io~qVNoQ3MuD9iiC-vDaKIM%R=NBAZlk!3=pt&~>{cmMhE*`$|NSH<%E}5=1)i*`Jmw+SK;fu(hnWF0M+&;PlTbQ@<PiF82i+$o{7f^Iu#Y6P)9!P?K0Z%@OZ`@PrX^B=`dMl?EWms$Lr;XdHIBreQ&EOFf!*rzky}rgOHYpSr7{XZ&_wdv5>j}z7~ixNs}d}K8o`k$Z&`Qgxu1o_AN%w{R;$5>Wc~JM@pWy+{g4*mwlT+rdWHT7HX)1f#!)qw-?)%rPXBuq3owxi5@MRLGoPcQB!OlT=VLd;+_!dn5!$yZ<sSyd9M2%1-eK*f6)Lq-MlK;0acHPe4Rh0XJEWS_H)1WrIrwEXPL8KWTnZ(tcgrVmR?i!esp<jfjW*pNd%lk-_~%<fw5b$iHo?&ooS@B!5DD44m2|ZFtH}BxB?PBJ<=QboVwIMx5u@!aJ~Lt>2H9ZBCcPDZRD+a5+>I*>VTG&43a{)R9-R#Cq`s5P*@#xbew`!|Y|6x&mOP;s1}mJd<f6JD()d(aZGw*BsN)S3cdTzz>^$RsQR(p}D}<Byjp)jntda)aLWoZO?%JX)0w>S)oTtn_4%jU3Rc<bqB$DB4GZ%`!w0tekz7PCBal@SEh>7gT@<?gjhnD%#66VKhMZ;X!<h)7#DmgL1G8j7kdPt`$V~es})DW+=&ld;$O`?llehH9U<b&&jafnG+Wxxc?$0L}rE59cd>xiSl9|vEN(lSBa#47`iEAfPOWlfIZX1k(lY-SfRa6NSVc;ZoiESlsRg9Yaj4jPc(DT4g}9l0ed%*F$X^!na=KQ9kc`IX@=46@@59MXz}emg``RFr#*(bIHtaP^z`fjxzGlc*D6LQ+2nnc5#?;5FXBEl^70V%SDl!#Q9v^9idt0!@0FQUWN2)Wh|Lu$tJqylhYNq#7Eb8+t}L-e5%}967=R02K#KciTX3HCu;>CjD3Nc;{0q9&kd&>r)`eIFIbh&U{&19^u3oNy67p4j~|1-ywxkDw_jkDH=i(LuSR1vB`hp)&jpc;Ztb5e{EhLP_|Z@4h(Pbb<D$03Ydw1ImJUC$_-(44B4xKV!jHu*6C(4(BCNl;Q*U;;M|A+;C1SdMwp%t-zenr^oyicJX3GlGSk&YLr_E*V5!m#v$4!mboMB-m@ea0NH^+*^bS)cha?qC&!_*LNc}T6Gb#i3IXf-aWp<0iE)O2XD_HCntuR{zhS}DfE2{ndMQy+skq%LIC}<&~;$vv-kX{EVe(=(lRVSsx@WllICY51<@al75IbJfval&N4lrsO|d@}ad`O+XOK4gN-1ZN(;<JS%<N>ybRU{KuY&)tYI6b6*0(!SU~sIHwS4dXnUAW(n&VUX?g*JM7Bbr5nm_xrdo&jybKUXp+tsnU7Ag*z46@D*G5MXIq{N8ktoa}Z<r1f+mG66Yk(w$yK~TS~shWVE@w1G*zD{eo;c)nGt1RFvBHl=-oKxUA%tT*<%Pg#H&NxUjcz^kUYqQV!9*P-T?PxL*{IOFUl0Gy(x)B?$b0$6vn{rbQ;}i%I?0z5WZ$zC9RCd^kr0T?cgmmo@W_!A1%|t41Yg4&hYC3~(!!nR&p0H#{1qBYg4o*5}=v(VEV|Q7FcW)L6thC9H)7$Lu$6%e4#4>qtWg;Qv{Ba+n7`ek>wy`<;<pS|#(;)qA9QEZ#Vg3Ibcp`o<Q2K6_j<C5*LB%!LXXox@=f?kVOROx3Hlb@#`|zkU?r_I(V0*oU(}@2%rmg}|bN%onG|C%V8u+FQ=B_k4^vHu<Bm$b(s%_+Zl;fL;QS*h7Xu+Vl2<0Z2JF?XOK|F+%X8yJVd&vUEqKeanjba9mGdwYnF@O2TWdy&>v~nkuaQX>{fa9BwajlP>L_5^jzB4Df|on80%vACy@C$maOa(eE-+5D3V*qo}jL9zb@9Nkb!Dd?61hn&wkI(3o{t{%6p~WxX~Ju2sTTGEs%$blS|#ZVOdF)^1U?EjEBX+LSA!eNkKv1`3BLF^FxW9bP@ytIFh#_o<%&1Js^LQ#4?`h+I>81$H@Rl$Oy%D}LKx^1~=2BNXO>*!+gWeGh_VH2=_7ScXJe9xP-S9w({`LTyV-*mOALS7jI3V8hReqUu6tH5207S5^??`<GMbdH^EUkq1G8Kq10V%YoI+aYlwUpG($d>Ikw>!a&zCFURYcwPElm=yT?2qRa5B5l(T0!=@Y*Ctd0ULigfXETMqd@sSR)_Z!Qx_=iG#<Xtg%7e6hm1=vm&lh|pn=n`^RY?QWJ!!9N`t%F!wg9Pf4n@*{5<c)>@l+t-+13KA^k}i4;rygdS{$n*wGnN0JaFxg;D`eHr{KqaUU4+3h8SDp{@X?EcN-tz%84D`Gh#4@`GoK}4Fq>c5{FAhPX2hdkYYN2`FMchu%QH!oRn@lsD%lcv+Y}M2r1l5rIVDR9$dT^v;@Q2}wwK!&v<`GW=pB63ftUXa-2!ALig(V$u;=+NGh^TP?fqAl-7LU=btShPztvSdej6HKj+LQ(yZ?4Lt(j^TgJw}+m=C$@Os^es+W)gy?aEU$Scu(rCo<tB{0x3ih#1@s#At4%pai!V-<yVZ%szKcT}(odqwvfqM9p0Ti83ED^eStK8iHvIC;%ojXYJx*2<jrQhVrtR!8zk4IA{NN6_rMs>;~v!EP)0J7AGFB@`%B#ShNzY<?8&Q7N*R^wPjFj5vouYVqib5aU#?+Nm+<nscl~={>Sb@P~BsAutAss2>qbM(5W1i2R-z_>ucPeYmqo6Q@mt=QAv)_Z^;7$n_&QVUj@=o1rHzm5~;0u`xoLv_sK{C-k1G0V*EvqHQtb9iSezoSfCOnd=%S*(K2WsWJ_K@keM-!f>TnYvPf3b^pt~~LduGQxW7#az`CcTtr%Mo7*GuIKd(@<du(oem>mgJFvdPwDDzsDBA5Sa$Rup3Ym)qk?^{*mY?yeda;{$jBeRPM!PYyq$nX{<N1r+(P8s@c6h}vge9&$AHFu)_I3I(P=69cyd;Tcp$k31^(cuI~ygF)n@E_Xm_Mv6FJSBgXEC+kFZ;84zR$Y?lqkCpDw{I|>Z^N!yf>VW|`e@_rb*225N!A1@Fs?ok%*&}^Vx8iNknnAr=_Q>;xlM}d&0Tz5;b(((&ACH;9S67Yr->>pl14K6bqMOY;nY0~aJXwc3~3ohl=jWc7d(}k$yy@w@#6~q+0e<*0^0TMw5hg+$5$~x<|5}sN1P1Km>6mN;8)UAihGs~alho!2P`7s2cwRgqiA2c?$Vb>FO|$ou)U>+zC=iS8i;eGZ(izm+40Jc6bMjaeHBkmG8O1y3^?pz9EupmO3_(1p+C&xef`4Or5VU<E?jaea|w8NAt@8B*F?WM^K>#4HvFa>CH#os5(`1eRK>e01ivW~Fdg@?Zdml)SSw7PcCarh4W18c$aKbi@Ca=E;gSVe86#nEfXK-k=A-vk%Pch)7!k|1(wG8oJ&WV8pU#1&xHK<mky^;AgAS^msY`ndOnOAbA1=TJ(|9p$eALw#_ey;xcp4xcj70-jAhQRXKWU0e$6D<{n{+1{Hn(n}!?!wJg`Od8ZAtuq`K5<9QcQuLe!GH6rhyyLDGHf@<Y@W=fZz|RP6F`3%OkeQJq5L~YmxhuhN2N+^7~CeNXfATXPo**J7<6T+_%}+f0|j7$FI#?kOCW*wXdt=V)WWSnT&Mcl}Jt6T}lc%m8F7>1zjfPPyZVjKlQeu4h8Zy6L_Qz*gnX*tmXhys{x?q|0jL{1+q}Moo`!NtrnqW-c*)xPQ+`1g#oqVDF{qdYb+}1-z*gBIiJ0O>JP9w0AFZ{&gjyH>mDB-wFwOKGOR`eB+tkM;A^Nb3{@Y=6swjCe>tJ*k3l)=(?T^CrFRkMIPqRYnR3sv`#U+^EfX{?q@M8cD7lqroeau#*mMjCDhbSCPKvXL!h7&sfV+T@l^pZ+ymNms3WOmq&V8k~yZ8HO@4W?B><6A_Fi@|#w_**aqKun@-?-HerxBK+@ENlqr9mrGbJB~w3k@mtT}$@v@V}D1TASYqkf#P-pFE=FI8Bxi<H2|e+Fu0d2R0=r0FvZlvjam$605OBKip@XJc9CS<fqg;G1=npZ_@i(quCzjUiH{Ba}-oedJ_shL>5D@-_3tjuYmS~p)U+{7r3Xv<k4ae4k=LqRKp+$&}?q4=WQR2W8=NK5zJ(SvKZ^@dnUh`Zg~S{KmqsUW?d|_CiC!FtY$oZADVb*a_<cba)FzM_IX0D_%nEEh^<Ph2cA~X%%Bbm`%<`Le2J@vh|OUkUTaI(%CEHKigeQTP6L>arXmK)j&b|wJ7G`VfHTpV3kHKYyV=IBqjmZ7xg+$Oe-(In#SgFY)f{rl98VUkzII#k<XdH0YP6bkkp!lo7i%t}UHUOh?7HjcFcN&QCI_({;t(V{1MLQZ0hq*rs~@Gykv{+UZv<Op{RHYk4ZVw-{R0MEb*IW|L4QiA1bds1)w4GO3|ixR&#&|72jv9{#A0J&0*WO(zm`vgO*K~~lqecCT%okE@P;mV3t+-dI&^WOrb$j)`C)Bk-R9%4mVr^#i06J*`Lc%g6`=;OhLo7euSS=f-^x0>PrY~JM_hP?7HsV*S@g`{$VlTy`*aQ$kRk%l?lZn!&^&8#rqp~1g-5qB_C~nOkbB^-*Et$%P#a@+Trx>}*|h^WS0I2*2%C9W3xi=>vDULzr8z-EVT9}13yk-M&2IXZEz6i<4OTP$+6^FWqt$Qwa?WGh$3ZlplM5Q;Z5X!N3g=AKvuu+O(h?{`Y{PrJm+GFAY#zgXr(~q=xH@WD&RjRZaU~QzkS-Gj+-a=mb6{J-!dg*0I;20PTIGojA-E_E2@79Oy0l&|x4;$(6uX0pQowc}To4MJb?yZ;x6P{j$rgQxfPWLbV==4FAygb-O`tTkkS7O{>zc4_zqSM{{Oy_j9JeJy8G_SffNNtCM~nQMAbF~L+a<Dw6)bLPGY%5`r0iqUf2Y3Y2sjtH(LO7@KorWZ(`Zf6;e2Sx{+$zmiKivenVQv0UUiP9S_WD4gS$kG(-v^*o0^C2=o5#=Tz_FNtA!LC-IO?9qR38jxA4g1RE_v`jRb$#j77(g0MHvt*hj|g3T5M?TIl?#lLO9ZOK+w@{m(BylLw8@g4D8KR!%((pN+J8L#5sOcAGkVJ`_8kLIflZT_c=suN+76eJlkYV0dN2DRVd>zd#*x4pQ{hob9&`i@}C7A(1D|l2jb!`orD#aHIB>%$A`J*n)oy&<7u|Y4L8}X}K{lijF*(?)a>>*W&>v`JGtH1ru;|RbZ-4?2R57PG+~~yH>?OY92t<vsaeqKAqWn!KYb)379D)PflZn02Ms}xy7A&gLYwf8lsHiRUxfs7Tmzg`JSoz{sOPawE-ZqRYyAlmNvcW@5R|otT!vbhWtiAUqIUPMz)E`bz_!d1G6}|cAN{i=?CwWW=6v`^eAWG9DI(k`!2lE^VVf($#JH0T{gH7@vflKlH%J`1BPSnp2$e8w&0uu$YxOXQzwxvNb;RDNf4_=qgV7lM-)IUoqJ0hbeIXE_amW<mtsrOU!MHRNJgKdHTLkYWfhGCU#wnKTk=(6!Xl|>VFfb?31djctT&Fsiv(=P{Awe1j#WVGPYXh&9$1S1unF_tOJkRI<cP$}XAlQt98S5gcZrEb=M2)Xy+*d%MpTv7{a+-;KWB4_)6fc@TmzWUQO&nYnL`A@@d~o96>K^%a13pV8}}U&zJRM<{d_9sq-1e62GfD&Dz?jQ1uLF_FldMQ_(jIicRW<b<D9bXLb{BA%%V<_IOTb=ng`hn^2y}CWMGKaXyvae-Qj=LDeP-spBzXLj$w@Wo`LwL_f94{FQ0r21C1)96^TzA@aFzIF`i<38n4$vj=DxoeMO>MC0058mC1!6?g?uhXDp?|73gIwrf4P92T3pmK<5!JLkCAgpbK(>XVfUPvcdbK24TCxp1^LX*=nB|wCgkX)%<52eG<N~QG&}xO=e_--R)LEZG&GC5l+VKU8YO*wC6+q=baLSA>_qjy69-ndyW{D5#LamhnJHlm^duTMzGxzoJt^|fC8!64Uo++S!0^h8vwfY{M>YEe#HeLOOh!6lLeq$P7T4lN**irDRcuVCL@NA4s&p8{a(&Cbf$sNie<EZAy>3WU)Kf3$i>h}%>lJok_{R~AbV$U20#O#_&$KJ;)rp@SIUaxwim|tNXy2%T#;x#jMI!xYShK~7r3{QBbRZY+4iuVAyv!($gnpyVY!e_NRe?iuvJo(ed}*4a=})m9B3UW#g`p)Ti>c>c$D1g+SipE=t5&Ki?c4BKG4BKz)<)*vJ?wKTBXJt$?NLTOsjZ-rmIh#g?y8pWW;LYHYhzR6oprhSNw~?m<sC`Os2aY#^<pYUH5LpNBoGmU6!$m7+hFPN(vL|uUjNV$sH;$I{kW|hycd-4K}&62#S|S*i~{NjEcxgJKMECWWA=y(z+Jl4<iMlA+A5+frhiJc3Yi0X2V@4AXo(Z4j3oL+AYsZ18N_z5(J7C#%6Pl6yPVI#-ce1xP}iC>~Sqe2_02q5jf1{ufu?L4=*PtuC}gZTJjejJDd_K(r84G?v#Gcc`7P=llDLDEv1l4#2c@?B6bzDJ*3a#mOAf!x1bJ{PjTI}ngzxCMEy`v-AX^%fJFx?T4_>fH+A&;bVI0YXbUo|Hrd!p-TaV8A&4TjS=w#jF3_<c>uelP@$H1E1@Y^UGpo)F(gS_|-wGmC*{#7uoIAMU<B8{a4z56#@`W~}WfTYtMbk!y!xa??)s*LOMfqvwevj7TlAXqKDYAggNn4x|H+E%-HwjWE`wYxT{0L!JLDj+B1VTQ{uAEE{5rlc?w9wrYff%lG@nDLqlsL+rP*6lnIs?xyw!9qG2bG6KFQ>y61ntyL_XAs?BE7#r?D3!pbkN#Itu1;UQ3NuTYU<)^aA0Qh*>%Qixihgn(E-PF?P(;7OKdCcNLr|@;z&RFdit_ASgVm-jp<?#sTKyyd<TS`7_5Sjls;9qniy+A(AtN&Qs_9r5JV=5;qR(7+;ioEfV$J+&|9Htd6vEPKer`n&}nCClu-=@MJs41)6&hsZ!nw1GV8!)&oCU%ct~dNuom6TD<CLm>b6R+TkYs;*Ilr=uF+!3+SZ>~BGr8jT3KQIl!1?d&Hzig0y>{J#IGG_ILKa3l)U}|lM)xd0*U0Xm*EEd9?S@ncmk8YkR)Vgj>Z9kxBocNcf5R-gZ*(lb|FO^;`YAF5w?Tik{FwVF>3z&Sk_^XCgZ|zR_S6K>vv`Xwf^_y8Ows>o?H8jeWAw}7NGKeMhqQk=8(`78j@=OR#(I8Pj=(wb{wT+t#z#SQLogVH!<VgW(5#CGY^$~)(%_9Z&AchAu`w&o>JOywsXzhUNw7rA}%EDM<1aH#X5pSX5dAKdI=~*`yDnemhXtMC_o^O<WmDUJT;Mfc+42|ldG)V&;G$z-`$I8ScbU>l9v<aK)SJp{O2TSI7H=o+5a%W62ASPQX*xF7b;(cK9A;u7ktjhCgOI@l{T1~JL?Vpsme+jj}*O1!`@Y+)w*l^tzhw<whq;G4S{W~W+$sexx-c#oFxLs8#>HU6uEOrfvku`^4}s_f*hdaN3ppy@_0%p)a&3o8O^xgK%~bw(YYcUA1s8mcr43r6}Jr*aCBBS@-T%l;iY>wGRaQ-9K1m9LfkbB^H`f^3f(3$rQJ)B+Vu)`=2G$xotHPeNOr$2E|vA`<M<0NsO|fG24@Ip9H{y)$Eyu^qpzr|l9k(2E<#i=#Z@S@f%LTLkUYzNOSBB&1@IvWBZ(Q}GwG_x-0!GsSKu3>W{k!GryP;Yq4w_0U075ps@?$(VlJ+1v(fOzi?)%wa<%iY8m$D-==jzPbhAQ(CXHT5=gIAKOAdfZwG|;gK@f$`0!!}|N`NYYM@aY25e-++$N@Y9${@f2d>IiWJ92aignT1el+_OX7;4dlV^qT2=n}9vI^f`H$@sExI59Wurx2`)BJMMY%n{^B_0{^m&QdS=YTfmmN({G;+Qb}Tv<G60GY|1O)?tf-2nsw*qORxuHQ0=g6EUOjDt17Hp=b8e2q!ENIziE@Iq;BVnLMq|2ow=DBJv~TKm;F|qHrloBv!}`LR_2M6da92rJkY7EFclj#W)t{T@s=T)i4(C&UD+)QE*x(ld&J2P6g6BBgsgFh0Mgdy<v}_e0^v{syr%>0Te-V5pv$q!|}qAZ5u0=D}I!`W1P^y&(i(!u;yqp>{6+ON)_x0>nElLx#~{k*-CN0JV~I<>(%H&oi%S-z5&<vp&$uK9}rA)vCg~O&+(T-@5K_vNR;IPsX&)d_Z(&@4?q`ie3&wXnbJxXJcw>(AbeX&BlN2bpTJC(<tH&EnTULc*@r3%)#ybRz5w0a2TtobL4u#X5}6sbDx{S1kF3JM##E#Pk|?KyPX)IBT9VjX*b>4oHTZ)~A`T=b(UL<v=gSfaJZ%Vg#cUa=Xd)hna-lW%D4Ea4+BKPd1M?5u4Mj{;U6CQmc^C+8qEvfir!$XfO4FUoX(R0<7&uyP!cl5;LjjpfN%$Ry!eDG`m~eF`xogcD#CK^o?On*N>hiy!gVkiKzX%D>AZlUf*ar0p?%<7`jje*P7Dn#dYWmWg#0qZC1#_%4PSJU6djkp(fM|UWrhVP?HXeHa%^NS0X^1?(C?IFE%tXkS^+sF*QFfg`&tE19WML}}8Kpwj3lV0p-G@!8>Ao^kT6q2%_lQWlcbeb=b^<ucX`_vhgn&!gpmU^EVSn48KH^y@VR2x$21Q9m>l0R`eIV|mgk5_sx2y-NSzM<FFwG)QWwZ0Z=Db;po#^+oPix0k1E$@DEYA6n=UxKiFh6RBv_1`cZ;1rXz0QdvkHd`+VZX<awDQcO+!22^FpsUMfp%f4UQJ;kHi&v3Kxq_8&o;45nFCKm?s!?1^xFT<MFbV2-VbC1`~X#4L+ySuBm+7US}W*biEQ}hRT1;c0QMH1Xm8RSy|amKH}G-XoPCn)c6c=y`Dn0P8E8I#EV8U4-I<o;KOd;jyXu^)`1hsve7W+;l?6i$AP@+NlK=Px8l<F6EsP@Yt|?Le<*dd=yIIxWLilh-Yz^OG-VZC74y9*T+tcf^*@N!~J^Z_r9|;2ieAe7L1z>&4&Um5{9)vj(!Y}ZeW<Jn7_Uh?3)b1YpPM|BtdWaF+M;N^7q>3IlIzi1_bPa4CmbAkG!q(Uge!OYK4T=cGwIC;*sd<JSi}fAklcFOyl3XRJL5WMZ+oq<|t1fWOOv&+Ggx)R+Dtt*|u{wKn3~LND=LhW4efPz~^SrL|ej;xo?1nwR(g7KdUg`yxEBLUfQ%V@l&#0T-jYBqHico2#HNP|8^@UxG+25G75eIMIw>!$xrx399xLLAsyDno9sx(@)%pjYLNJrIu92gHm2k{te%8#cy)nmh%@yvV#iUHb5NDeswlhgrRps)A;@7mrUiXw5tGX!_zSMY#~!XEdh??>2E9{!_0%90>bN|{oMe91HeGj`SgKfFGK)d1B1+W;9ABq!HP4V6@~W>U>;>Hai2q)^fYAQyDja5gwTJPK?}AU38%;Bp`U_E(euOn{a_$j~~Khlg?+0L<3Sqjc7)sNri2>&Gw*drCPr<j_MoIXNLP+Ds2>ii88QqB<SpKT8>xIy?O5Y_S?jUcO2hm#ukJ<HKa6e4MdhWLaz1t0)jsyw@>xEK4Ll*b!;*-D#9d=c}Qum7L5gGtXp~wy4D1V<fC&6T>c8#V|^w#@Z9~X6LfYJElJ)F`6tZ)f9+POrrxe+uhBoN_AF^7*-V{%?P?ki=N7-`~2)Mc5G6Qets;`l9MFqIWkEUMI((Q$;%os>6lWfnt;?%xwpHd{ct+=1LE;;8KXx}ZCea|F!=nhSMTm#W-h^3!8y@##sy|ewMTZ+Mz%AF0MbAn4j}<~u!{=+w!3&vnKp_*vb+(tdg4QF3Rjc*+5FRcIaNKIuK^bFgXAEBLaE`R5WhFfh<aecV+L-~p{EGAB~XlrGSUg9#==qvF@mLh%@eG>AXmU<nSuIupqUtBirx$$zUSi;82TY~*?TpFl&yaOZAEt$XDU2Zn?vcVq{PCklMA#`olw?FW}TJtQc^6I6_r|7HjR#theoN^YTYKvs;#xw-U~<n><IfcGAxe1i^@9cK*A{d9fj=&K%9ghpln5}Ob~25y;DX82gl{(i8!rlmNzm267sJxraV42HV^r?r6$7J@a397nrSupAR7o`OP5dgmv;K)(kXeeLy6N-7u01!IQzv}vwHIG((p-t7#S1`2FgYLeA>px``PNpb;*S>pvej-Rj*KJqXPMKJPddggc@jUcr+4C_*C?wXDDhXiI4&zDj*e3$%E7JHYuc!Yy{S~3E(mV-lps46Ixn12{u3&Y(5llAmr-VXhcp&s*-TdLSN-ZBGR_C+O<lita7DNb*H+WFj=-1k8M+Bao2lqfG^~B80M&KfpaMj9;B=_!dW=Hq7-epEN(TeR#o-LFgmmBxPYbmYG!IOdt9gMo`U`SzJ<j1klwg`d;gC6FQ=!r?ZZp*=8sM1q9(KKrwg-Y@9vR?8&1kEru&I=TzQRJj__8EWaKnZ_E%9=-&a-#<!hvMP=P8Jk!P$_x+hNp2nYb9FaQ)75(p*2cr+A=qAX04{RtQ@TLv(F^3CG4{Ahu)p<XjcZ%3XSdUJi^2<hsKy@B*=foe8{G_Vdxjqf9p{oY&B+cQf*k^%8dfvyU_g#+{irV}V)$nU)TQ3rW!R|zfl$1dQ$+mjL|6dlu$f?mE_l$65TJb_<oB|?2*zxj8I;Y=79$*3BH_o@AkJEY-jLLq_>bXPR|57SV%C5(yt>6>p<d@?|KQ(3;0QNv5fhwzAa>DP})G@>@nmpmvc25}RNe=0F_3_|JJb&4lEs}8$<MRIfIZ6of!8VB`7ug-WotyUt3d2oe4TV)d%hM)?tPuZt63Sd9B_>IT0jYYs<GH5u9OG@@co8K5LT;c+kG~7JOm_2StrrfS=*AOz8^fY{g4Z@=%E-7Jn!&snu&rgy~SxK#~9&amILP#V{&$0j7DQ{cHm{3N{dFjeb#<H5euuU@@KzTxg{rp^%EarqY`@&-9<a>yLH|t3RG+r0^!Tx8xXkwO;`C@kCXFMiYs3)v;3t@NpuW}LJ8!_1X*g4l5qxzh{oP++iN$Uicy9QiCdu}E$gaUDKn@}_*P2>AZ5-h2~XZI-2@&}iu;De!9Kk+o~---O{pm}NQY|BMS!4~cF<ciOh@nt_K4ZZQHPZZ**r*R5t1|sInv<kk)sycZ`9uHOIkl%#}MMydC5Ng8i#U8aKJoEXXz?vMwB@RiKq$MD+xsy>oK^!%^>pWT;95%QT0T}0aMQOHUy1NABI~y_emrS$`08g$e@mD*T{iqJ;=ngCIhLuj>)b<;BIQqS!A>7SrkwZR7B=ZCi6LMY=#||@uW+oRW9(fMmmP=>ls+LKIYk6X_?@0?gKS~s1LR4SWB=0R$-0h)u;PfJ(MS@bS5DsK5c|9P}PxVo>mgyxOX9LIR)3BrinXV5zO4?4TX6-Q7miZf!JGlT%zZ1TmZ_S-4zfw@DZ>S*uKDJ;V^KQELpWvg0)s>*|q9L`ZbuFW|eEt{f*@{Ti(r~k5QzhLv;gyZeUtYo52GgBg+ZzW3)P+TF5%XE3OGu4lk>226rM+Bv(1{fO#MV4^1mSujM&0c?M3vWNWl?zrV@Fo@5BuOLodVk(pl*eUA;$}!|7z5k|AJ5Ggx#ctLI3Ton83w`-hJ2XN?}iK{Iq-@HDBYbd(^pC0+Ixl?ID-8QMWRkc@w{^1b>+462}VR0$rhGrH+aK_WysY($cbNijoftqFRauZxOOiPFOUmrGd%5K!~4Tq{4bmz~_K2k%00BhTJHC9TdoKqRAJwKFCan5wrEj04oh>DJPTyYcuqfA%%RuF*^gn^I_1US<B*}jU+j*cAH%Nf}eAAB`kVt^nW*8?IHnlw7CUIwd7WRu)jarRpV0|M6xOgaw#y!6*Vk;M-4YQ<9+Zn=KUw%i3_-=0$<y>tZ1T1kWhlhPaNC<XkWOU;66Rv{h%h$9<YH@%h1ROQ&Yz29TwY~C%gKQYYlQ{(EL)b6w9N79%EgTSLyz?qiQT5A>p=AzwVHV?X(XMz0cWhOWETde*3{vRL0261yD~FG)j>1$ur$7Vz8)3fzIHG-c-9xQokZl@^}CFeyCG$=GU|UT6svYm?U4$c27VRL1RE0^@p%h^lTO-b0UFj{$4de#jpS#epwo4!jO!jCln^1+K^)_!I`1J%T?~dUsT2>DL)g(0-0lC0>bs&^#3Xt25PEAE!Ux-2cHkk0Y+Blin#}HvxM7O30c>3L2op6mYd5I0Dg&*6A%zmI2RG_=f*n+f-&P)#~<Ks=5!ixf<RXhaMg<MdG~cbg4z<>m{{7c6Sc+Y0b(*l9W3!+QG$J7&yk*_V#7FJu`v(xugeD<ZJT5R(W9T6rD++6iAI2R5{k?2-&hU6G@Od)ex;)yY2oaHS(S|`5*LBM7CGR$+@3xuL>Dqgvwj&*bhdaJi-(z*cUBlQ)r>cF(>;NE7Re6N%jWaLjm9xdgvW=!#Qv?L!*ifz!+;*@<1BOFi{-`9p}X7<s(?1MQKNoPIA(&VK}Z}}TYt%MCM|rm8A3iMWCpOl_4!7P0>>%Q(&~?0py8TYcwk0!HdJnX@X+}b<8l>ckj@T*p9C9=Av7zL5H?)~2*u#*@ntS1HF7=G)GA4pjZI&PI0T78r^QZ!7q%(`5GT=E%+iW4P=PXbA60a)hOm6ix#&$k2b1S-9QH0hmZmE!KFJ%rufa*Pe$B0-!x}kn$$-pi(#~&Fo61-(lvgDp9r}@0wI{VtCX&Q_Bywg2SA^w0bFU~hls~p`c0X*I4b^Fw_O0gB;H;do6`-Pme#kn@rR;n`1pt#nY`=liY<;zHU2Spl@jn7xJ<XL#*2-fi5STz41&NUBC9f{PGE{OUaAs$zZSXw`#1C=iCQ2M7>H>W0>MyyQ8B}g!W|D+LdFsdpQ%B!%W0bMt5KZJCMIAMp44)e(mC1=_S+{l4Il#X~jvo`8@3qOzF<!CVz$WH)<+lq^iHPdHO*{-Wx~+sqWuBeQw+@4UXP|z~+YCO$qQ%5Sos$*VGjra8uodg0ou!*z0y)O96v_@an)22e1nmROzXWnJREsM4@n2l;uX2|^?laMDR+YE(XnnV&J`%$2)B~r~NenjV#V{6(_1oE{m2SND>Xn~Yswm&qG$Ddkd9<OPDK4ueM1gr8ZTnrGJysKWaKKjl02b%LhK48HWCAHiC)y5<*RkW-p0_F`g#zm>^soiC8Ga!hV^$@1Otw;Fe|0s*cZ@CN^a<QU!J8rsDj2qv&b~=Y9TmqT*I?^Q98>~n1nfVd`)GGX)d_1Jt6lf03tExu28|-cx_VMq{yKQE*V#BlJFrU;$u0fAD=fwnX~imv9b9$jgjKN-vnR?;WKBZWO#Og+*!);G&1|LzexC>=5MQ`Vh&@BJ_|sdGv~MHM5HOKo8NwC--hpqsZ!{i!c22@-{3c;1r|y80_*(!9jKz=aFX<%U;_SF<=FWT*c^!@N>1}DIT~#9Sc=so@pm?$~<Z8PnZVXu>&}-4t*5q{ZLwTg1X-R#5wC<_QQ>(j7p+2|uZ2MjK`N|U9m_)*0=|U3Ra_gY}`x7{>SII(A;~2SJJ9>moCA@mw+CY${x*KP_8etHgI*WJ(^a^n%*+gBv<6Lz#UYxeWf9Q%BR@G>Tqdj=jq8W0+c#g-`NttRg14WJAxO(0KN&j*H-?iV&2MH$;#CEZP`na97Sfajt&v*c>I4%qh>CQq#6}6C9pmmqu+d%oiYnVupl?x>GXcqpomCOp)biGr^-vTHWJ8>YDPn}|>M%RPi@ss)&q@n7la)Wd2`2#{wS>T|`-RZ!k*yT5YoxRp~WgCOo)@~{2u|1u;fQ9+iMPt83;pzNoxG%5u_STol<8hF}iK@L*4C|Ho=J9STyU5GnubjDZmO5=9UMIa8#6jM3^YzlMj2>066#^(@&~aFcw(pe@E#J1%fL97DiOBo_D2BleReJ8|*-HDr0w*BzKHA^vOSm9M^LB*0zAve(=O$#UX33Z_j45bwb$gRF3s4-81}S0pkPCYHSjb$Dq>%$F4mf_<|LG+JiE{7U(~QXV#j;Es;(6hE&w|-KJ>+?lPU@^hy%-gUoE;oJ^Y$eo^$jzYv(a=54afi{@j=9Ail(~F^<%Imwu#E8K2HpP52)cR;e~<-j}`hb-$kOt0dM-ye6?0#F1g~1uEEq#N}XDqQIde$QbuRj4M@2z$5aUz5z%VBGISsn*vT@CKD61uIWa|TvZM5aZcVZw)q}HdT661^xIs0Lbp!|+UvJ2jiEnGv1=+flrOkkz<x+VRBmXlyYyC1tJ|jS<{UngPBF}?0L8NBs-nu`{hNe~k(KjnVRdvqhmY}lG4`tXj_7!&IV0EF2^e@c#VLB|*8s_l?pivwx%NQyL$z6DUpVAfC-(I$AHHxSfk3-rz+93l1!@o>%I`9OhvQ)U0h^iErn|+JtchkQW=guuynv}t&ioM3E(s9L>L|E<(j@YQIu&>am6Z0(Zk`rnh;?qoM0CP*o4Ki}Ji3<(bkzAJC`f+Fa@3qy9W2lcQVBm#(uPP!#6GL09$PIWp3J7M@noakp0D>Uy<_)=go>q#LuR%(@Vp^mhWGvVuH8VYr&CpZNBT!GwdR|C+H19*;Fgnuq!?xByOezOxwmPUYT&0NRwqoILgAfm|piKSV%tGSamK%BbxQC)s`c6s{4Y&3oCDuq<=!e7b&0RhTFRwF%chZarA+C>ZNIk{=2<Xv}B{q3+6T^c_7R^=I$c$tc<`e<>@BWMqoF{3t+dnL=OC-2;;#}#IO$xhZAS|>i-Hm}6sfD^ey#2u`!wfR#nY5gksD!&a<!W6|ZM#u~R?v}o=K#>DZjNBngsrYJ9N=L7n!**Q0%ZmVCKQ#C#+KfbE1?2$Gu?IQ>AZ-kAPkXz5lECt>dBQmtqmnZPI4#lwGn*lKIfWg&vnSa76tD*Qi|)PY-qC#Xq9Q7E7zfMS;kyvgdSl+&#~LhJYjea>>93XG$EqhaVBP8n{=Yyi|~bL7(9IkvkC9>Je@FZ#r)Kh?jxrulN1!R=qK_9Iq-A@HiM*$T(I{WGGc71XX==N?Gq)8kihD#UtbdNKX%qj%jyJew#DV^aSUm=fnIqd1oXTUR+%3*HyD39a38cypo}<<L2?9u`YQK2$jY?n+PCpF_bM&ja=zlRs}0pu=!|ELEee!LIwcgH28@!LyufgmU#|U#4dEkNs~Rx@3x1pFv-3k?H15N7^@ZdY!W=3Pzi1-rVWPn6|1<k?q(oFOI7mxM!n`{#tYY|z-<Srw#arA|CqlGOUl$<k6zFDK<0d4&YKM-qZTm0G)={N07C)~;ZC+7p6T$%{gXN4BX>f!kj2IsOn1ZHOCJjZprWtdNa%$D<!4dyaK4-{cg^D&^oDea*9xa&~<j|>tRL|HL6XQ?Bw)zV`W2C^br$({n<)fr-1aN9H?!cfKw|O*ZZBxyJ;^ScO>#cxmPWq8!X5}-Mu3^9N?aBWWRTs09HFhRz8g>$RE8>^uBup-J%4EjQlo2~qmVoXjr{mKUHrtSPNnrsZx}4m(2AELAmu|6QD_mw^j6}HC$2sKnDxzKD<GK0xdM*L7u$!}cte4o$W{#e<^G;rTrr@C_9Lv~y0{Eb<^?e`9d2?8P+2SBf!R<l0==s^zo_G`o9#!5R4O!^)CwcXn+F?uF^VfP~wJD`UhBF7!%Be4s61Jmzl=pKtp}~doaS6oW@kqz0U?dxSic8T+Lk;PSSg0o+8Bo4YD3-hoUPOdP8RYNFf=C@jl->(wL$k7u_k$kJEoelIsg-g0hh5|0Ej&oQ{L{kR185i;V@g%`3)!L%@p$HSpMbccEic-)HkYw5w4(vb?ZVeuQzKy1o8!HD@gFzxHZXMv&Z1L@-8p@1jJif`RzH6xBW_ktD**DrONP1~ijCaF4nA01#{40i%$|34Q~8jjhR@}$OcXCRSi2Wg0EhnPrDq6N8bgEfJ1iO_<-i6bvY(e43;K*Yc1@XxHvqS!-Dk-?e;q`OnmqbfSCtwftdE30aGFAQV38?CzyQpYwxm1TK_8-^tb20#(WIM~RsS9lk>rQ2>ktIPqzNuLrb}F|z%EcngxHR&K%8irQ`P~Ig2Zh}UaNC1SmilSrss8^Xku{i%%(F}e9-_y26J&5P!yl&uKTeYi!q?^rgN{Nbw(M0LT1I0fBH-htriGY?2D7J%zmp&l}TbkDpsf8Fm6o+SFRJ6r{Fr@6F(E|n4OqoolbG7X(5xfY5cq0R8)m8Iw#`Wb<vqtbtCkmF}xhcZ}SXeM64#xj@7Sei9Obe#>E%06o~au>0KpnWf<WtSjeS@4wb-O|AO*W5r>|vDKHx!e!R|UGsz<y^IX<JW4O}d=o9YXuV~AaTO&7vYwy^elT2xk@Szrx07?dQOO}I}9C{OWfDA`;?s9QIG^eseQ9o$PMp=Y(4@VeLpc0-30N9a?#1aPD4DSQcMHIXQ?JQT~fFcvqrQc84&IsbHZv>k#I?ReLVpfok$G9#;l9YnbY`{$HAxoR;>sm}nX|?Xv<l6D#S~sh?1ZOkvu7C9<J)P~h-E8R9G%dn_;ZqupUWAW$L*K4;IAn(NN!o!B^KsP&WmR%}wEikV^S^X%%DESlNav%CUHS$qILLKHcW-UT?x2DkgEbX6n$UZg?gy||ua4r_FF&cO6JW^|0Pqk1Ea~{N0qv&RSal{@ca@Vn6s84l>Mm~9P~P$$u5TJ)H=YAUAG>8X;Q%jM0@&A|?ECZdWPp9KH|?WN6Dm9|Xl`1{>TM>V0%-l#?O&+DF*}6`YQ?}b>4xGSNkd>Q889a+V?VdSu$;tt`LrwDqRV=)xb=R+yL~c8eZI>+e(0_qf7wJZtvJ@Sz?#+Vqg!<OPb;crO|{j)f@lvVb0ZEixqdkUQ-Z$%V7N1tXM_~{=G@ua)iKK3?pP&#@uxm71wWg1(fC(1jdkY_G`Uv9Q4$2d@IaYZ5KXJ<N4v&s&PwF~s${a&1An*ex~w-}`}HWe#?UBLt>~QRSxD)@)Y~_CQ+hVc-|7MRMbA0HH}O)i_8mcM7;v(iZm5cJ9Mb47LWBIt@r1o6&X^c}aO=wm??`Mca{<oG`X1-N{zbAGMvH+alW>Oj$GZbM8y8w%fDDyB-R)bw1q8gK*t3JtZZhk#DE`Wp9YLfCJ>D3Y^r>`9joj(=Zq)vi(bBnU<p2}jwqqC~&#a5XgITUpLlmK}eiNR55WwAX<RlKAhM3Tot^_VJgEVLw-!O;zs1SDJ4#`HpbU)Rrn9-|J2_Ve5wLIw}6sqiMIj@^Dw!nGDmP|k{Q)x97leHOM>y>eYyi4GHg@T$Q&1S=KvN>Nju-459YPXp0#AFny-DGusxNtiKNI2Dha$perLFbBzfni)krh1SoS;gCtVx%Tp(9cAOWpkoY)s4!b$AhLh5&V)F`h<<g_>%q+V%Er|B&jJ$!n{X)qIEKu4=0scrS_hsIJ#>G*xkG<?Y2p5d&K>f2K<n7+}_vaP9RqWhXgs@hcqovoCU47UOn80oK%;+L)U%{XrcggMYSg}&M9^6i&!)eXFR2#ahrflJTnsLj40JupSJ_J;pz2;-kM<-!9*i7@wtCirPlAjZ)=`+(Izg{wHN8Ko9?;sv{3=@-{RAMkgn~$JWRjHJfs?BgrsD9qKCsu-SnmHG?ue$RdxtXz1p|M0^b*;gYLuimw9RYZl^Yfs{&uT@VOpdxtma*Ye2V3jUX9AzcwDv-PO;iS;cR_W>=+F;cM!PTJG~sr;~@7w20?T1QNp#Dyu0)<lZ2urlLGTQ(oRkx|}t`Y;oLU((ls_=?(`C;wtH@kP+Q98j?kX8$t*mmO@jyV%mBYi=-a6OMrR8o<4-X;Lr5p_+C#~S`iRLmu0W{y(RkI41n@o%W^!JVsm&y0yKv*_>#3uS8kkDiqh4@-1t3XdL%>ceRPN|1lKdnDY?S?3_>X6yA>B40Jr7q;hVPsNH&F6M0mb80MGx%_9m2#Xp+8}bjo>dc;k9@V>qfCK>0NUb8&_p+);y%`!4o6Ip-rZkV1M7z|r6Hu<w=;x=a&;gH;w`7vNV}A0&facjb2G%}R*gPe_5Nhv@X##nmDbNGbb}c<qzJh1=Zx!KV9WbmRcJ^-s~m^CG}_1Z7V<q&Pgl+Q+Q5#V$1F#~J4cVMKZh*e$nQ@2KnOqG7_c$Vu)uZaL;J_XXP^lq6T#reZ_JChL}YMJCDoD7!1Gj9hfKYjxAJRg&Fg3lHJbb#a?ZcQ^T`y$nO`ZAH#ah%w>^MmE*-v(;!}68QHLeNwK1Q6V#0UyRaA)%^!};r*L_KQ}wp!1v)g*-IRu{~;A)9Z2`QH0l!}#MGf+rA$p+uHH!2q6bm}2E1@6XX@+$y;xb{{ZRO8s@E=x@uP50>ODa>k8zhS?h-i?>x@yH8N_=-=$C%%go*RX&7Uulg;!hnR+iBU_(OCIckep9HA}r0dkJnN2#DN@H}DRGOaQat;|mO1a1#vK$$zk&86e4FqLi}vM~nHdSybm1f3RwYHu6$&&;&Y&(}4_54LKfa<k(V53%hUCiMsgk=T7DbMjq8@Vv5(T0-#@Wt#BP~{uK#$w^}Sw^c<QGn=9zC$49yiJl{}+%;lo4N+v);@Kyi`l-*BD<2IJI23u*pvYOz6T0OE#X;vUqqqFrN6Mvpq<s0ZMG?mef0<?COM<j^)x-b!dq-BjN#o>#7ML#H(Vv<F4bt#<~=W4uV9MFP(GqQ~)W)61mGoui$V)klg*d(!yKYjhxfe<h#9VpE7lyj*>#UIHH!AeQ#VLdc@^Tk^a8=wI)pN$ojeI9&Um~^ZUHxqyey!}`K;z`RTl?F5$>RLb2n1p7wZq7T!)2^nnPUtI?PXI|=yPQu=Zr{(Yfg;XpZ*3!)%uu!`P{FMB`B#&CNr9A2qIQ&Fkz1I>gKGu`KV@zQ<=f~5uTp7Y9_hXF%h#SO9IlP`BpaA?&*kW9W9B+gGzbpPvTbOyQIJt8l=PsJIOvJ_Sbho<tb&3Vy4WBxN13T+b?nT@)2{G|NEzn!9zl#ADZ_vk*i0}%&ESLEBD607+<f*PK!gAOnD)He5iFIgP{Tw2ICSq7Jc7!PVs(pi@h__C2u`0rS;x&Ag^E7%d%R|E#SHE6bPa}xnJj@hB^A;4y<usBkC-W>wVhcAVylgU+!me(8r67eug#eVu4s*trYKr(k<j(d9DO`o<$qwMqjI4bUF(hoKj@mvpmdj>r@WW9vAiB|z}Cp^Pcq600}lbVc0om9-V`9%VtPpGI3}~-fv+!BTzI;N8Dd?>=WQEdJxEJ(?6rxC4p`|IFj3bUH8Hiw4PRyqh4lYWe-q*xtq|JLz_vpa2FH95lS;Jqf><tnf{D(xch2kaYlKW}-~!$M*sm~)W@{*%Jce@K%oZ;0F^!}fqqn4EY+cv}3Q1N>FM14&Uy%oF@?#E}EKoGo)Jglodu*xDeL<2m%HgaAFiRh7-2!zyM-acbE2EeEgDTnDvu#Yj+yfx!mDsDp_B_1+uH~G#5Q{C_>sWeh-`4;A1*CIDHc@nt5!rY&N#y_HfR(}8SsG}H2kyHT+mU~_-;%}F3bc3u=CGLY%^@}x>OaOOMQ-z|$mjhAo8j}U;&DRwvNUi(lgW#|2vLt=-%Ji%MluUX{fs=iZ=~wztM+LV@j~F!iQHlfB`@im$6tiEm<WNG+1;%kVm+Q*>_gBngUDn1L&zqA<>I7XucQF3!4`rTo9z#>lS+H_U`b35`x)!Ub@}MG0~E6tTL|)si&j=xo*E9nCG$jN2MaIhgy<RiQN#($PNWKpYMqTFoD<$iTdIZzy>t}8o*SGrF?8Duut1fm$Za3@@wy)0AOV3~Aa5D~2lgE6ThFWG4PVnYrBO{f=`X4<c~9KPb&9PomU2n`5GXEKqH<X1O}IG32B*{A5bwudh3<5<MgvcY5j|o`Wxb@jMKjYVN?B-Jfnkd`X=bkm>IgQbJA6cGn}D1vPrOk51N>_*_>j&LMaer~Ye7WG0ZAoKX!YVK*pP@V0Ne*KQifd4l+kJ)s9L@_J8dJiQF(Gqq7jrBV%`uBAW3+9n-`gRlVA0>291V;?;jAL-3#sIpdkG-HNd@MCHj3rI0{c_M{f=L<k@pd4)yTb`P$3MW>^W=iF{ty%T<_Ia_6ZESvo`>3Z)etDvE?Yoo00Xebv!)rMNLh-6JYp_gW8A8#L{{Ws7MzVSL|m;NQ2VPRNL`v)HSS9B?WVw+%*hMoU31Lux=y89W&7#~@omM`^(k^WA7Gjo|nf`Skqu2SAi+Xtq7_z5Hwe`g%Nlb~aH<_DIhNaU6R<UUGKDl6B)izJXO0B@6p@)M8m_bD4<WMQepsIR@cF8z6p6C1!jkF%-ikEjbo#(nv#Uc3M+wb>Xor6}3J<W|NIs;TLwaN2FO5`H0+AHV<FwzWMsZ>iKG#P7)!uN2lu|m0G+J+TYxY@<Y*QsZQD(Bb3*tcF^~CK&Qh3VZ-NIW%e^`@T$xB(RHSb7GZT(C5pHkau6`RE~O&ZZCmCU189vn9IP%0Eh1gnzpuxAs&Brh3yusdKCZj)t5>JLv^1ETYbZ%(PZL}(fQ<D#OFf1K`;c%xvTCHw49+cM?srCK112^t6}pSAo}k0O<TpF)up30AvI|rtRx6q3p^1TV`u?sk{Jzi@<Ofn_MnwAf0)cJ4mqtcGO`m61Z*#Vyo^fPUN`OM4o21jt^E9WC+3W@H%@Ew6IfsP^u$^w$nxZJOVa30(2=2{Dj7`0gb4(Z_gZS}XgV2oM!V)B?wMEFZ6`FmXnFtLb&fw2zrx>2Pz``Fycv=Za<>c>mh&2}TnXuEw#76yjWxPEMFfS=X1pFOXd`kCBc`&0kX9QW^Vl$gimLnt_&?FDC+1H1f9GiH=bnRv0y~-yk;8_-MJuftdqz=>9;LZ{%fByKV&jp@4xwB?YBZvu-D@`q`>1pa&Rem4}mp9-(r(!t^>)ESml;4cI-r`wY3N|@Vf$_6iwG=5{_D2De>IYHb4lu3~n6HhhsE-(D&!Y(d&r59RMB}9>;yMU!;dj>wv+~!2F>*}oUwG$9B^zjTN~c&62hOijYiyX-IxKce^f7|xiEBMTD_b%(@<Zw9HJ!iz-*;ovP}&x)*WMK0nCEc%7ht27&Y~F+Cl6jdpvKVuuM(uM44;iP5}k<E!iH0?K|*0GR0z`Vg&{tTGJ+cq^l?Bvq_Du9lXTvupY~km#N1%(G^jIusQ$i**1>@??a3uBs<!j&)r>biWQW&n1EI2bT74R9$2f-{IY3sHS@0Wu4z=`@LPqa${6d*_2){(M(n|rb-KT9Zxy@K?^TY|FQ^)&zaiHyL#(ex(OjMT6+oj6;H4!Ox(cbq1nYbk@)kgsJrgF-6bDx-Nc&puyso(gZFc-)`rYsHAWFdyQVl{MmFk*K>p-3P@S#nVs7IXR-_<-kcmjjh_LPC4uS*tfeCtDeD*~g6DB;c8UzUf{`1zQc^t5l8v1le`YkiG~fqN>?UGSGwOyE3KRJFqu6C;*^2Q?H2w@|eQw%ZLC-$ppZWIk?fw{~2!OlEemDi)=}st4mZAX0)zVQ}I>>bS%6`voQTw?0PJ%KcM^qh!)dz^dLqUXwf4-@yozPRKQh4?=h6~$EqL8A;9qKfqJJ)2)V#`kQs7fg8GPQeuPJw+lMPFP5euvya6K2ew*A-$LGcXx@uPHJ6<IRpQTZAYYaUF!C5qAN-o+3cquD9Ut5`C=s7rD6aZN9!bG44eq<fl!tY`C6e;E3Q?Tgm&Ce*)wH{j)ug}V%8Z7X~TjAicNgk=U%tD%lJH}YxPVEEC?6^wbeVV@JzXt)D&AS=nfiVHcEli~+1<g4qr~tp+91J}4tPBVbgl#OxwXX<6dtDsN{H4fezQ2V*=!%9;;dTQEzJC*%<aWmlsv+^Qa1jqX%eJwN$owW$>ak(rXrti=-p=a2gQxL|ocaoL%uPlpH9B4Sswq<*zUgTx)t7+qIq&Q{kFVeG=O9QgD=nb0>X^L$ph`l~5B$)PT<OprfQqPu$af8I&M<EGun=!iB|$(2x|<Bs=hNz_p~S#0Xu0=2GGGne-4qX4g#4p(Okc-2GL?J};ADqK@c#EWv>PdV<To+EFenyga@X_^aa(ijA}|72rM@ee*{KLLNDke;8;0<4cMJ1Kw8!!A9iBKjF0>zfsp$9-cF`hc!t^0-G1wAgW&^=y&d4u~0h-UH$Sn~Uwl+oipWV50uU8wNx}Fc0B7%M<Ma-`m2h9HkU04VoR;xU8QPt#)r+YmtmW%e8jZ6f{s+2ks{Nt3&&xb>uczL*_AFVZeAl05sE@fOEYmQ=9{oeC~G|#~4osfd~17Cu`IdLOhzXt;h*}gZZCN!OF7T2KKPT|-8P<&IAN$YNQ2g|Bc2+%-2T9BiH7T39r8^E@b)V(^9&3+9Zm_bo(k;jwvqfFjNgbV5`1iAI8i%mmEqZptCZK%{Qa=Qrql~{WtJ|`9xe{jIQG$DAqPLBB%6;$)T#6f*EbSX`M>c{`D5rod5`I}d~%sQmpLZkbWZ5BRzN>S5kWDLG7R&FD_SS%Q37>KHL>sUI&^tC71V2J$PxAGo5HZqvSJrJp>q(XkYDJgyf*fWbLXn0|wRRwS!<jkzZ{2IgQFH#k46jDd~Xto~?bN+nHHmA|2x98dlZ6brk&oF2|E7(ARN|Kcsam~-iJUhVBH=IpFkOMV-vFnrFe!nzLfAlE!Zx};R9qxnS<S;?N1Le#uqPu*w?d+Z8hF0|~EC@7ghAEnyUNCIC$f?snk|<tC?hrG@thK;$6=GGd)WAT$xT@&arepr)UQD1xU!Px|mX|OiOe{(@vCXjrr3H};Jwx0BUXMV##rU%HN{t0m=?>oBt?Uhv?;HA}Opa1!BBPh?0X*(c5j=6N5XAA82xK{qppeeSyR}IV$A$ADuLoh5CMFLpNcQiOLfkVCZVMIw3lq8sqcT1n)$Wy5$WzHtW?*s3XXHCRfpoYsPVxycABIW1Cb^CYo{Cr!f|2;b6B$7>A2j|P4m?@WkxBA3dU|P5bUq)*eL7vjE-xdUg!MV-;*dQB;)F^0tn3M|ADNHj#NAUb(bM|b=?C?aKhp%gd~-w$CRWQ?8gVD=mZTyR)E^!SaTVd}R_Uloh%a$(mpKcNrNtDiTv&lMAmrBl0aX)&>=T<eY7D0PMds)z5Mbk=mLzv*@Y9~B`UuOS=jk6hjsnUqg$-l_CzK~jxu0V4xPtc~q)Z1V?fz0Y0MDz~G>-fldPeDCv7X$`D;0G=oAs!7Ip~`NhK2l;Q_~^5npV&Wv4A728#&9~H>qqm5j3xGD}#iG-a{J_pmnfq8G|S>43sJuTlV&>?i;a2yS?tglSm!dt<QlMXv75eWYq2E4EI3YHW9H@pl|Yn{R*@lvtX%26&daX9{Q8-Di3k4H0OYWTkoxJQC-co;W<wJPxd{so7#~813_ie4V0@OB&FgFkIyL2qc#bj%RiD;57kDpuMa0BYWGhrU#a3~MFJ=U<d)0?GwH8_8?z6=r7z}Pf<|nXa*A>04r@2Q`-y)4B2I0Z8M73wIv$Qgjq;M;O(u`;nSBUd!0<~r7*qIO8rqb!@O<<l$c%0O!FWmPZS}_WBu+L<Q^Hj0f#vj(w8!qKPT1^flgZ3;^P-;JL)1V~et5lXSzWFo0fiymLU6ECW3OXUr7zbpF4rY=b{ig`Ag$Zz77_U}Bxg9)P}lG>20KDV3vvrD=3%gKLf|DJu$RRl)UpQ|->wBT0_<XadH|2J2WnAz*ENPYgkq%=&@&x7{HiCF{I)b)TU!;5I~tvlDCzzyXd^(TV5LZ`cGX5ZyAbJu;7R2FW!?T*PdkUClj-86j@7!L$cnPyMMmgEKkL09rnOk<`tYHeq*2+=j&n=_5NhwXp6u+8OWT9R8r&o!B$tr!d{-a(=8FppE@YpNAhQyXyVzBa?VB<{HMm6Z-xCV6VfoZ*LO5W+(i7A0&hY?WfMTOPuAo4IM~dju&eUz1-8Q?HgH`oa{Ue6(KaQ8gBQEEON_$=k)MMfHk=AJ2zOOf(w^)rXzBLzZz{W}fxu;%XBWuI^PM^}DCkh*~R$~1&#Oj>NC=rS|nI&tPsFHN6+lwz=c2V17-jjQ@Mp4>~>ptgi^Mo<<6GiN<M<Ml2!_n$3JxY`G!BRr8>eoUXMYJarTR;;<gb`sq4Mwo5gU<^k8(hj<KrThn!+ME*g76)C;H9WcX)i^Lks&D2vNlm(iVc)fOwoFejw#x{l&5Islw_#M{l1lyECRmQexm}qq^Wp}IE`Xt2lg?%U=`U7E&P)qB*S|$x&!BjPsR=acHPm*$W!&tnUk@4ypxf{#va5=2v>&?CK7QB4*(ck)DfK&l+j#K(RM7dq@W;{e(`8J`O27>aY&b#k!^PbGX4=hiY|4x+Y&Q+%MYc2*oYa07cnDJE+r%OkykPTG=C%(vT2-o(ysEwIC8|Uctm;l^U_R4ZR!*savqElfiCJLVM>jcs6|NGC;Gd{!&Lbk1Ioz!%*jZsCr$8)<;k;ywPM-II9FVn^c0Is%t1Mv2BpJ8iOL9C!J-POj7tm-OqBlVeLo|xjzGVEVJn#$lp#$iU;irzu79Vv@_8Cao<GbF<WRGW)S9_MIvC}Uz!ub|dA2|x;wQh#cz#c1EEEng?W8|jojkhS-Fib)d!4LS02(==-x(Y|^D^GR+mv)~3bvhws7Tc<nZ1fe%FX098mE#rWp&Ntl!1N>jbO3Di)5b!7R1x7{i^%qXVAE&A}R|V#uAv1Nf>x>ekHMZc!qcj%ynPM9jQD?ySr{xVwhwp)YPeg8<0T3WX4p)-BFb|p{%Ofy5?ue{n|jv?=n`)EH=KO7p9nz)g97Ucnleaz3<voE>rY^*@H%SLoQ<e=w6wGltD$rjuGB^KNrg)Q{QL?Sh!2==}D6QeH4g4BzF%-U}S2Xm+MWxiw=3<pZu1EM$yeDmu(s4(R?$};yr<LWwQ0VsfSfl(rKYAa>Ns)bS!GIi1R8DzSvHVt*|<X2?N<x<@!XY*f6D7u}-$y0^MxV4*+Fjotj|Ibc1d^wA=-v{5e^>92gs?b&t_Y`1^po8BR_bZPi%xSXYe=vpR2ZOZ$`;y<jtoD~U@rwgs8m)kHjT$wMT>_cpjNr`m@N-fNz?d;elAf>Spxs+xlAVhlRrisE5F`=B(qtxi&!4VpD2*{mmE>rq25?Gz}<Yjnv6ovMQ1ufa#rndEg^Mz;rOC0F@(<$Y&G-DXCBXx0Jmo%xw;0<Fo=$s5wakezniC1E8mN+naS3bMg*+_6nAaF51Y3Yhd{Zg{5;3bac+aTec|mTHk)PuIzi$j5Y(+()wg%Le!57&r5W#rC)kJfeNKe}2cf3mMGd<it}|ppkant!~y1;u?z@>yGjr66<E7mxmRC4$9VA%S#SDTOWw2jBLU_-Pc5WfeAJV_zL1iK$@toXIu?j<U<^oT207jSwV5v5qaBxRXth*OEuk{ojQg@5tYGJHT!34Si6rUdayqV$piGg0H&yODNt2%a8^}fj9G)rTO27%pw`;_vJ?TC@Hy-IEh{1-<RLPI+CrvR3=Dn%X#iUQmjb-7_dU2<?Y$uCX}SS*SHW>DQWsr^<1Q4Lg{MKSMFt2d49jI|=zOB-5^)M3bt+I(CZ|rRc7n3;NKor^ENE*@;%QH$z<}{MwMn?JI4R^57&=56#~nb5W6@|}L?~w#C<)Ytq6tg|QoA-Xasmw-8Fy-9Aq7A@Kmy;)Y*|vNdwpX6%VX3$?QGWHcg@7?Ftq4KGDMo?I#3h^JP}3aA^3n;S&7sH!XZ&9C6;H-?S012WZzZIQ~d5`yPokz{2l2YKDtZr?DxK^19Upkg<5z(XmG&RGA@yVTIQp}^u!2kmn-M9WR8kqyvSBjV%}wo9kYM!Yxm*irlkCTxcL~i&%gPNYkYAN-`#)nA|NJg8KsZW^kS{uy1kY!w!7<`tvRi38q~#@ElJ(_%X=A-EnS+LeoJ-pa%J4U&zq`@VGLXNEK$34;*s6|o^xvF_(qf2<-E93YHwa$df1=ZsoW}|>$jwt?0l)1nN~Yf#{Luca_nTwY~ovc*R-Z>UVc{f+@+{NW{q=xdS}kWMmPVQtpSL%tQ6WSb08@QlTZK@7MII}BAGBvavaN%#1HXo94`kXRkb-=AcIxrD-wf7b=n4u5bBh)BugL~)h@v6d-M)^Zy<dnH#%tx*p4*k6?^=WTHh79G%p2re!#K|b*BfiH#qtEGl?F^r+d&aygF>4yAxI(FS#Tkg}rdC1}~btzH)MuN?9;{BK4W{y)_yuZ3P$?M8G&y{{ugvivr+Dn|LGyWXG20R-ZZ5UC*d2qujlYY||H(6RBHJMlB>p{d(BsQ1p=l1IBrMeG*%ps2_SnJ2IP36d%KK{kU$wc~Li&0=orm=k|{aTHqPY>nA*QP*WP;FV^s!eZ!{L4)XJNeNkZvit=j;_8y?hc5<y=8rp>=U*&5>u_r)9J1!7&A;}<35Aj=?VAG-Bz?6eec~$#EI8jN{rnmq&;N5&}l|rs9$9780$X1<)k^7B!yj-^ofT5jF7sn+jfpE#yldv*Ok=BfD*uo<|d72N7T^SmnOB^?_{@pXc@}zMBaZ>~}N)~0;2=$u+JUmef3H={G{`(3^LbS#y72a1j_{jOez0xT%d-1S2(mW9K(FtyF-(aXB{ZL#|{GPLzHr1#Dl$2HYMq1IIWINU$D9zq?87yiJy8;1q@=I9HxnAj5#M={Cf}XHVb|ItyhOUf|=4edRh9$5aCBJ&%gMzv`gox#tP^Ai%H!ra}dadn>EUZ3xPcicU_^>r&GIu^7tieNFb;4GDjx-=RI#ehk4TeN^DGY_n2w03-O(Jl~z=12}&e2rFl^(O-RAhD)XJ9&a!D;1KWpC{FmtN@S(iE5wR(4mRJx7JEhYu%mxk#W1QpnMQ(iBb%Lqkk-I46AGs`C~bGOnjRkx2{;+IZm!5<o_t7HNPUBe#&;<?&DNZDGMcM6(DMXqX{3^~+XahWs6*6VrB$Z91%PnvLf`cJBt<05I`~Pg6FlpLm`$H+vz8gJ(s<z>Za*?!I90*F%8!`ae(@2<DdVh8qM^P_5T-XQY)9C##IVH-}9_Q@o}O5r@Q)Tk;5U+MNj~^B-}T*OR!G*s7vSuPH9pU8_!}B%fch(hLQR$#9a(lu;U3pV<DV9>e=GIryr!8jkScGzTX@T#+F5g@JN8U~Tax1B%$n3wH|AFQPG};hMBYccga%pyYwzcB(rU*9V%rrkfFLe?c-wn8Ov%YT<Xv;T~ZhW(lKz$ZG2!F;AWQ^kGKZppO3ok^luGu-h*fs`gd9-q?xQ`}FB*RY?5a3S+WW<X`(uzC4c_yy{hgN@Ot@5B0^m(Dp4uw|1K9Y@Bi5&up{wA~X%kM>!64n4CH?wQ*^IydWatdoT88rglVLY$__*HHI^LddRzUE;^d6RE?I0ced6jJfC5l)ZXQq`aqm;++ZQde@6Vc3g+UaGB7d6_=083mQywBPvqQgh8Zmi3Qp#5Ah9Wtuek|y?AB%(Z-$Pdr&XDG%suAcpc1&^XNpU1<+IUoMv9cpM4MO&O~9>X(KIV>_vJuln(Y)6#G5t72lS{D?(x#;072xOLLK#VciU9WN5^rGwlLzrf(j;dXErd*CgBud)KOkioJ`S<w)Lxjb*g6gz*y!zf*5(W8g5GfVt5wd&Mgn^OtFAk3$Prbu`co=E;}+z$K(pn2Cjis=KU@Wk6{!K?gps&O|ml5X?Lg{%2D|fO9DKWfjd!6?xCoKfmfoghrc}h8h=W+&qtacvy19Druby&N~UwJui2m2@FrRX?#E1g;bLN-vas~iT5e-0vNX6LpNFcBWDtMP%YwYLHbo6YCPm7*xq@Z|vsF~V-`2T9ZAlplPmlB*S*|NG7$5Zb87&nr9Wbyg!}m}|SsuLc$H-j2R2bM(j#T`;HQ)qs%^FfbK)X{iZ4BJ}HE5`64eg}~r@L)p9_VCN@^N|h=$IEsLKUu6E&nPV2{TeLkd+Oeh+Nxru3SQ70(=UZJ668%-%pTr+0jQ?jY#J}<8HBvb)UFZ1Wto<qvyy!C$&cOG}uoJ0mbSof9TiI7FrJkI4EBLu4Lke9;NS@Z*pHl$~2opGt;xP{9V$-2g=n*9|<y|$6+zP!K<j<t0|JMtOOI*r%g)U>uoG(PCdwJDB;@bO}}OF2tX6XLVB-kBT7|KGwoAQ*4*tP?1Z|0{9B#>CWY_T5Sy|<wV{h0_qVt5$S6HfiW^lJD{ny&a91*{81i>#h$k0Vmkyx$0jwt*-~cL$5I31=Cj>p7MY@k=$sAs>&JKAY&AiY7Awrb{ly4p)(}I~E=n%ny03vDvN{+j@?yLXP8=QY8ghNOvZ%oRq)Wkn5wRcB55}K^I>RtIBYeLaa&IjkY1`=MfauG-$pHu90DT5A&us-+q#G5dkJO!QpEU0OeMS74l_-B_pHn)+oKHcU+-ITTAM;twbL>dq!3VRGOKz`8O(%aX0a$R980S9I2j=T9Ez3rV3TC(Np*0x4ZnOG%_?kf4~j5JW9oq}F=`P8EWsQe#G<P($U4nG)C*l-HSR@@|!;PY~qTMU=CbvPZ$7}b2S%)xwNV4|=Kf*q+QCfMf#OM5D#f32KE>r*Zi!!(bZe{K&qe%05O0I{bs%bJ}zSdm@}Gu73iU(Ei&kv9%TTSddRuoa=d{<C_^6I}6z9;DYmo0=u(u%@Zr06~AucDLbe2h3C7keGEW4KFz|6d~p*LB&54B)y}`f-rH*?vDqq`(tcvN}b~y%<Wq0p=>L+SL5Ce{T53aV2Q!~lByPLh98M68YOGh=feItD;@;|^u%0!ZjYAZ;u^&o>3#vJSA7fpBkRni7`iz*rRCE5bGE1D`rKCvY%@HtXiZVp>hmu7RB>aYRxm(bB&OCN$BZpKxLDnhZ%9q7MNbI*&=T5$4kEC~O|}6AnZX?O)Ut%rjuJ@>Tu-a$;J&8i-s8A#Ej6!4@l;I|q1Uw|wsa<-GH)j0waiNsiRcKa5=VAbz~L{;ICes+b#W#6Izb%Lc}+zOVthq5K~G^T>eF!zo21|vUte7mRhxXN{<YyJ9suy71i*%D&^S8d#<~*@iyg_<&w3;a3#wfbSN)Ru_T^3P7@MIym|lxW=DDXQ0(T&%qwK?0ftPQCKcf0aq7zBWJX%}EU}ldk;|fuMjjcFwwL*?Rx|72%M2q`;vG!rVF{6wjwRoqr%GtxVd+0z;K{$eCMwS+Z>p}BQ*-@Q%98>-|GAys$3y<L`L<nqzh5TrD)!B;}r2|YZ%W(nmWV!la)wmO}xzB;=1>4rS%DCILaguHnRy|<m+;jO(THt8L@IbN1m*u~O-+NO~F%IG9C}sBemI2@1TIlHpKoV&)=-&Ol2MmpjJ0yTaOW?0tP~^lK0>ZUSNXUq#!5MN-mXB3Pz=pKdeu(JCUH<m#)ib?)|2;FM7PDY})8p!P;Y->J?G2;*Onz9HU9WoHC+$p@y?teq$94S(brOy#VdIZAjw&{DfRXUw*)LQT>*k&D{$yrf$G4kdp>2Sjozt5<e)$|i)L3@_$STL|Ft;yXa=ZBonoSr=CFY`<RLBn5^GF7d|9YXBTu5$Auqi_E`1}vx142l-SqGVdOr6mM%QK~hf@%+)Z&DDVh?b4ZUI78x(_)@McYre)>$htrpJ?l3Zldvg@q3C8a4=1)gNt0ViWFITcm3nVyOdTD#MuI1oWs2f4J4(w*|1uYTknrDDxZl5Q!w;$El(5gw&VVG2~UV<(Zu3LW}qFW--l&ROiC<R!vU%8AekW}|9Zqe3ih|tcnSl!c5y^eV$3|lLRjx!Sy>gIS*U<6FI%byxA$pP7}L}+9#)S^W>42#769T*jWdwrt7O<0?M55CqqIH&4j(O-l5I=JfPR87UyD&q;J`7gJF0d80GgPCA~s|~Vm}873v+As1>ByO#-sJ~<c3*wyR~Bc;iqg}B2Z|>4M3r_7ocYfr3X!+tl#-1^sRfLB~g5Jc2mgYs}j!%2J>EV3dw?QU_APz(W5uGr$)tf*1W=JQ#XY~P3W3F?50R1Nw)nEjI`8&<0`W*E>}~lhi;lEj0#w!QNb~Z(Bkcld50jw49QcMV(Cqvfz4rP|D&~)#>#u|+>EWJb1(0l_x7&fB5InWR0c<-h3Y5P0%kAq<2)B8CU{(`@!S+9+_9n(dyG%p?SXY!L3KR^uR|Y7ny}E={YlJs<+3zsa6KCzYmr*0fxj+;A>Xs;n3-Za&nFyjnfE*tz@!!FR#M#lWpjSqLNjH?L@x#PsGii(c=)n1YbR}U&r|BfkQ|;?b5pJf$_3JEV2aNBxsxfoWLOISu&C`Dr)j+zTF}VuOnnPauy+JXB-$gQDrRst8J5Uy3cs~L4`M7<x{%!Wv=v%5^!FqK-P7Q=+@)-ok9N6RAV!afj8iHAtaTLH)WFFS^XU6zEJ^9(P`XFvxU`Z_t`d%lv<oo&WP|#hN5kZ~@jE-ZNue9{&>yb_B@8HLJv&=EQQNS$z<{NE8}6$9nyyL@LBGC^h9Wbs5?@>OD&!#9u(`_PgI#)>c(HltMzZdSOo6KIKpD@HNCtz$>S|&#5Fc_?TFbhmT&1zhHaCbiL0;Q;vm6>R5s)9{@$o@V2_fU+LkZ9yweOqfncQ*H_!QTKt@(;o>(CKQpbBNyY>-{_9b|`}tGd5(`7N7j&aLbvqiLu)LGxGOSY2#dNbE}1Scwh0u|Lo)(r9b_O!bU~yqlhgQ}l^D)7#fcTuoo@R{5d;-W%=zeu#My8w0A`Yx@n0A}76hnhkr1IH?H8F;jtoxbA>Dzht5X>yQGhxR|sDptwnZ12`uh0R$mYjJ;7x?1e7p$#Py(Lm$zbCs%6aNbqNyt_6VdIR|*4^v8ilU_y7vdQE11#LB_eD)dHPc|^KN(63RnzzaB#0<w+-CIz@nO+Fh<^sK^qd6PT|OoR+w`k0E+SMF2@D(TytlYp`Az+h{`=`dDG92ag5q5%lvKn#<iDdO#_+Rm;cVR&IT2_31~ekEJ0vu$16489__MkTB2^HDGxW3$}dg>^8Ogwkx$ms8k_2{H@X$nupyj$4hktv<r&p&on3Du(MmNF1vCpk4#VQ>M+_E9+HCIzS}eIA=I>6g~1jo-0Ol(pW+BLZkac=8Vs^2No+|k>t6D+7fOQ5_~Pt9~1w`uvtZkoBG<RhIv*65*f9swaV}sH?Aa7IDuNR@|iE(JLsd`+sv)B@nD}Y!4ep=!sR<BW)kV8Ec8y|>#Yl$F9<gWsL%$Bv#^=pzlaPFO|8D;Pek(w<2?LFmF%0?4JGW|3c1`oP~jytKy0!x|8&3RQ?XO2al2Wl(_K3QgJR0zY*&#tJj<pv9x=piEAaeOyyRZklOmdBFqg25AW%G?AbSXMswX(P(hIeA8$*OV>!2J=bul{HEER4LE^uX!;1KOQR-LWpn)$GBT8IF(b7f@+-kg3qzuJ1E9F;V61sYrvh=`?&gOkL;sOk8*AFo`z@%T;y0eoU@zcMbDHf2Yj7#s=H5vo?O4<qNDr_s0ADQ)7LE0DQuIQN7^o$sC0-fHs+M{#Go`n*0AfpcL*1Nc#c?j?L4R#aQ(p2XT82+nF#-r?K`-(9Kb9qyF@<@mh|og-;*y}J-LSBkHLElyNzjjZ8b%+0l60BV-rw-tJLVS9LpSw<{Aa@nF?dMw-5JP_4eDUW@iT-R*QsD+~j5`d*df9FvU!D(A<V5w`{cVa<L5f%i`i#`}$OO}hROxUQVj;awgq`WGl7*%x#Z(Ch|r{n_$VD-D0vixa%Oh2Dnr@^{q+bXYw)#;Qj|MR0poM%i#m?)zfa&5wLsACCDJ{wPN>Yft1I(q;I)YK(?sh-Jn(BxP=zh1z=5r}7_D?GyZv8GClp~ae@jkDE#pX~_~?0ymBFx)rZsr!=M{WuJ~3axN!|3VPJO~@*IGg~*p;hG<6we%c{Mpq~T6pUf;_{$*>o@sddgjrf`i#rDYyR1IH0U#YyeVrK^&i45t%4wPf;wzCzdQ2c)%3~Ok86&F*0T!iyGR87)B7~}3Gx?TaXyo=T{*F~L95=Pl6|AmD67Ug<wZxgJ_N3`uO*^l{?N~O~c;F1P)qcZJ0U>bj4-=6Qk1wsO^S+nQw5a((O5DC~bP#^OT`)Ks!$$<vqsnQtcms#Tnp%o~X3iO^l$$BpI^T?iH_R2bRV60O6ZAR4X{-%UH2ARlIolGp&0WGvnkhDVrPHytFQw@6)oqV@hf_A6AYS83ws<B9J8Y&O^6O+JV}LL{OhIV39AI*S>(h|RT$@(*LED`Ei)(q~6Qq3uIEE)JW%iYJh<>WB(*sZz<zOU}JyRPe@tXwMG;T?BjJ#{s^`T(7H%3pH!VjUJl`Qg&-0~&_9#Ib8pV4f$w_7VVcsCk^kur@e4wrLs)=@1~14#P>JZ;-wgKUy5m@~yIfkH;zzZ><u(zMTzTA$DNUI%t@5Dp}6l=2~RB3v}s_%m6+Bp?np@^z=B5qwd(dHqA|Wq#i%npAQFj}BtqW1#;u4b3BAFbo~43X>+b!anAQZ2bNti!AEJBr4UxriGpcWxnkU7DQOgzlDYppsQ7&p!F?SmT}Md>3IQIJYF<yNECk0dDNs|Iky30q{)l%wh_M(yljj?c>kJPTbYMJJCg@vik6OJv@qP&`~XK{B<vesMjpqnT}Al@whSwpZ(U3l1*^gO6Ho}3keA1&eIxrAUm`NyTJ@u-C*~I`W6vUN(#G>Izg$2>3v*~r@G@V)(1R^yI#uUBAslv*r>Dc-+lU`-+XRxD1YlT!xeGbtGT|=&b6}2=IFc%BCd51uYZ=sdVGw<{G_*ka8@=;(QZ*moQLK`>0(cnlO64MX4mrB`dTqb8i&XRULAbpzlm=7g;)HV$;hBQB&_%ZVrdXmMQBEOLxg9d6+Q#(2@PZ2nWj9XkfAG)UMr!vy$e$H5pgyaU|JedL*Z51!Wq&~j5sQ7@`xWL6rDHtAc06G90m!-bGv>5hNY7S5Yb9Cc{C!N#44A1?(yvBorAyx7H-AzqRD!~6rf?Ii32>8YDv%GOSAZUnV9T>q%y2hMjY5084oBj~AGhfHo1)0XF{%rWF{t&S$J)iG%?nNXx7ENFa;G??|NQJvRx9Xj|DpOer5z+1q}-R`w2U}}{*8YnZjD@b0tARFG#MeBcn<33{PGh^!yZuS)W7~h2_kmJOxf?_w=c~kWOeZQY2qd9n|>8YCbxJ&u1`;qu|k3xqH{sdRS&Xt&a9XuVF>}!b_A*~Q{~THD<(0p5fkl%mbP!w!rd#?#{u31JSGIm$pQ*%@P`CtwE(vNh#gQ(k~UBYpfmq}mq13RAzGJQxoKw!T32GlEL&@T0C)g&0ADcQz<{BFGGZFlRj$h1cUMGLQ6*s$GpC?RaVy+{h1us77h9+JUs%yi*PmD>hKnkuRhUd;zt=~u6f1fIBE}4LxWZw<H&zFaXKapYr+a74Xyn@LV9~Af`xTK)O^YCosJtyHuGH6a>!7*bn22Fx)lnZkmZ;5BPwU?*#vU;~jvb<*m&@MZ+}Uer_BVb}uDeY~anLfh3w@4E&rDD#+Z21g;X@g$b~ya-OHV#^Sr#-mGSnN^Fp_+2^#;wN9UX%%ydq1-?o6~I&vZC4<zL}V35PswS?S%T(xxdXyjxje^7MYoA8$pT&H@26OJP+tbfMNo6f>uGAM+Ha+c#t4>5lfPqn@8>&u4MGmUaDhx5_Aq4B4w#+FK+Ur4lysUVk%IWV1ZkdR`|h@^nNvb+7PbtUs-sa)wk1<FRg-ctmB0)3Dws5nm+!j9jfVE9OOr;^%19N!d27*dyPqL-b4~4<a~F7!o8fI1~Z~DDd!Tu@K?G!a@K6AOpfkKtLWmSa7!@j}l;5zyS&t3K&3O;6Nd4(K(zT2of_@N2mGCD&iP07(;_c&oVv@Dp6lGigt0|SCz21>4hjlfqEJGRL@a0cr~5K6ehikT_!EUsnKMLJ}gLs82!XWNncg08bWIFv#h2aE2T<{4Bd@9W~Z<oh_t9w7H-o42?PLR!T<~k9}1(fpkx@d1{ur))IiEnhf9LSL8Wlu6c7jjLofgkfCm5!5Rn){0uVwm(A^;b8JL&<?3M@u7OFoN(h_iL0dHG63Auugbs&8KTE;YX>?9B%_uoyd)VE{3eXZTg6{anx)8!baSnD(o(ml}KDp9Lph?@~n9ir@mPnZ~-*z9{nP5W)^6azvYbG1BIAnNaVc4*3$crQ;&KMc}+ZO)D0=)R;}d0@IPby)TCY0eQpRXD(uQvfn*rwW));bs%>PpH74bK5`OS|Q0=z08Ucf1+r`=e|}(v4TficlgbK4qc3;IaO(`ek|w55^;djBbppuNm%8i=46rM?yR=%A!X{G+j~`6&yw2a9?cB_k8)0eR+T_`@@rOH_V&GHv=AovBb%+-nts$vOpqIu?aY+q+O*0Pj<M9l`{mLj84j9vxIGOcGCs^LXt91^X3y(eO;BL*VaE<NR4mP>5Oz!NA~qp+vwgX~um;$b^_Lju^$jKv7NPH&Oc+=X6~EICBRFWMMEhinNb-1U?K_OEcb0Kq+j15z$`J%~Ew8OZ<(lHO-a}~xV5SNbAOZtgr7~+b_-_*pdQlocZzA$LXD~)CXB%|kvm6*!Z)Y!0jCb2yXE{_dDRQx$w5eW=`qtDoF|hC_5)^iVV&w8nU|#)r+b>0!Z|cnOe>|<&4f7GxGA=otSOe(ecOM2`!v(M1%~{;AJP(I$<vkA0mBD4(T8{lPwpfZzmUwSV+bC&65k*E+aeiA4!W8>p&S-`El3r|}$;sl`hWSNto&QyY$0}&(mPH6oddlzKnPr5UxhCIG%K=ifuxb3VDxzKc_Z5Xta+PmZmG`?<sWfPea8z`!G-?Pd_#oVfax1^hG}%a}p*4`g4_bT-k7&j2{u;5_k^2HI=9cA$hY2;Z%bWbD5!5k`>pe^t#;t&4cnMOu5DXt^^V)}m%~Fp0sTdrYRM84e_LMcnNR6TS@DbO>N&K)~p6QOpic$vj{A-bA$Y)`1xm35T91D;}Fvcu$M(|2GYN|@1P<o}&m%vv^9gg?iumt^9Zi0=h?uDCP_fKbGsoAs%e8|n?-rXj&R?z8N>g_s2v^8moNm`hxB1yZ#%}VQ<;&yasOtaC(J4ZZ>-_NhHZ%KY5!V0}KFV_x^RT&qDMD8dxkR%<p15vP)cCghVZ1b82gYRugT8~Zk;Fc}0*P08Q9j&x<b8fQFI0rGC=oFLY^gQ9+;LP#0Og)r|$-+54-bJJtFe-0!_TxK~(~QtCA<YiaCjYRM%%wN5n++*)SB2GbRl`>ZE)aOe85gp~1H!`b6baxc>*PN-P2CBAaUT8RrQl4TT?PYSrXIH=(;bIY0^l~VOq!H08F3ki?@q2&x<GuUN5mi?5ad|+a<qzY98&RBtrHu6qeE@g=Gbt5DFTdfW@V7_!e}gg-}?7hl(kGpZ+NwZoKgxxiDZ{$r@z9&<;YqY3tOWx=M@=S<();^@`~(gfu?=QqS}>Ct@6~Y8%toDCU>?UCcRzoFq6;la$kKUs1RCGYVcvK$tyd}t08VS?B}$I8x~%8r73fsSUf1`v)gN*u#zQNGsZ2~+yg8kN{3W{;0aKOI2r6mAY+gT$#J7^3~ebD{bn%oE*P^Q5yw)x8T$NBfrMqGb2fuRxbfAI%$fR@YB2=BW}#Z)KTbu!9b(uI4pT&gv4J{*7v>Ql-*{4={J@<Vm((K>Z8D4~xD)m#Z`iR{`e0zyMdgC>h4~|NQPl%He<|3wFSGs_FSR(407Qb9nXb`}y=5CW-1k!+2~DU_8`*i1XUy~=^LzBu!J{Wc8jY|5BN5SZjyO}wb$tH1Fh+l*Q6%EA1*uCxl`^DB2WG0{nMf4-E24yC6cXbGG+1sNlXuuiX(<mh4`lhk5oqEH+X_)9eg&l0QyvF@ChlB0zY14~SEJl<$9Yt=x?p1zqc04Qkr*&5rDHdPE#G0p1Y4^r7`?cgegR?XD+GN$BAyOsEXw2xuGb-(<O~@4;r3t}!q3b!)4Vi+cPGSreEA2w#|P|bAWY-oJIG{%+1HkX>>*xe&lg}gi!zsb%0A&P-szhpV*Nhz6dizlQE59bPLI`_dbmFuTVJ6e#{H`qN(FFaf?wHV?rW2A6=I-NGm67^7prAEm<JFt4GMWfp`V5u`;6kBw|&L!2S+@R^?kb1owo4=_?{i_y;Q@g?@WQL{RF8Oq)}rKX_0WZ0&h>h8g|(8I9Y9ft1M)oKI*2{O3rM7P|~oLc!z@jfaYesC$+0|!&zy{#XMfXS1nQ{zCa>*I)*$vRo@=R>8qq%<;Rr;5zCF$*4vC);*q-8<8RZ7(h?r3U%?#%f)%O4o<00&jVVZ&^^>gA+Xcp)!mCxZi6#x$A?eO-x<Qi@^bCpTb~hE=RaA18&)u{N@f^|Nj<iR?-tw$~(+yR!m9?bbV*@hT>nG71T3iv?qXdH44YsxJvsKTas=f)WkmW%d5&xSFbjs&4B1d8iR!usZ9Qq(WKlioSaAI@4YuhQkYik0Vh4#{!7L$$@-=~<-LZ90bSh`nC+cLF|=7UkM1V<Sl7zaSIG@m+c7Tr|m$2if~;sDU1GbkbKjLM==RsUt9P_pb>w7WRO%vCBQ1rWr<-q+=Ai-p}!cwh51%o52+N#=$)h7Ws2qrkPNlmZPr4-?npZlm?GV!e9xEgcKR%CA_3L8(*k=)1WN_|7lKLPcyidvqi}CcyMFh?t^(ud<LSy-#SD>CoQ*z<xV|=9i8`&{yAWlScGy*Au2+Y5Rp4bHMo=+QTQ$uXY^MbapVJhAOV$&6Z8Iuf|RvSB67aE{)W$8>eCg8NeR!7J@5uW+c8{?rC3u{ND<J!kci^1zDUZ1VI%eVgJ)x0)Zw#BVuH9<5~R<ipxib<sipM?_rK2q88Lem{^m%hp(uPqxq0;qhYtbFICLmf@oqwzNSL{(q1RmtP*7&u9!3xEa)Xg4>&|Mb$2P#)Q>Jr%_J1jdET{BRpOIhGJ+>1gC>(AS#UZp*9l2+R?*;9k&FdWHw7N)5oZ#Ox{^j>k&y;^r@8cStPTAy7W8xpk?(wuFH}wjJF*(k9JHsX&1BZz->w>AosZlc%WnIi&@lq21C`nh0+%q_JSBYkxGmQ`>EkmuPAB(We=2gk%{ac2ReD~)wT9-q%A5<j84$N95~7=<8WI!XL}HJ4gREI`%vhB#N|Q({tGtKuBuLTpl@tP<*we9LpyiUp-SlkDZ$sNd$Hky7KlosPH2&FH$qoqQq<^*Rw%~dqd@8^V+^i{H_JPGM_0?4fjWp=)ZjlzkFU&w2Ze0$+>lhADff4N-iqJ`0kH3$LvzAT=Bie38IRJlu&Lv=8G@hln(X<Q=ozS1ZMBkJK2epfylzZJi45aq9M6!PZb9JE1g-`Cc<H1z`<JH;gp;&E+s;i@y#=9afA)BLk1NtH4O%4!@Lz$)xMAEiU7ciawP6(1qZLy_uq)O@ttc60(hs^SpQ{7U=GcIkr*^q_ME!B+YwVCaEO%@g&8fz3jkGCQwuwy{g8Ywo9Sp4%kiVouuRdmVMl8wj&0Tv{D;bVP3z|2E_b-)+e_(5)@LGYJ+K^-5<J6?bT^I}6zt}+P_*wZb!pSuo=SIQ7mjjf@*g8k}x*F~^#;aX(5yncV&kX|^I<1ek1K&k)>IebxfO;1SxKjpcD+&oN03{p7D-G;hOn*V20FNKe&&k^jf+k6+anf1+3GxH9pP1mmF43MQjUDk;Kr4V*_i)B&87My>u9e05{oa=y#&aG%RP0t0G&b~F#`2Wq#ETd1~?ebpu@yx$xtt+AuukH59!BW<n`ODkM6HvI0mp3*5hdBN0@bS$HzK<lweSc>8yW$zEVFPHTM*8dg0efY@F{s3GOj!g!3?B%F%4uxZ8JF{NN2u%3FmMA<O>%bSa`#JWp<N9Ee<GHYE8$6k53P<Vhea~J;4!5up;u0h1|piv2p$alq=Ufiacfa6hs<gCOsi776np-@C&Hg;S^6?BQ?)GR<-=WwJl4rh&{pJO70q7j(@qKHGA2GB?!#(-UGiKV&C-Te$nYL9awF;pcPt*-A+S<viYnc2y-D*_&?H&ZG2K)Ha9Fbr8NC6<ZknkM#j%H`G$3`VfN*-CuQeHEiM0p)ZWyKiu4?1>=oq9{%J&TtN1yqIO7ai4PH0f_7LdL>d^C1Rq_ZH5{b8vG@wMeW^-V-dW|W9aS`0b92YIat-5>!XSt=UK-mHPDRZt#q!P9b0dLMBL$rQUbq-@Q(!QH`-#gp-PDX<;s;nCBEEy2xA=)hBC;vWUi;3C=fj;pdTkJhn+h@X(b?VZ!?dg%Az52+~Ia&_7V>FRC|lfap|dFszAv-1yATLH{-8gX)Jv~?fHPr((yr&Up71P!@8vEsMO0~&P30-wP$NsCdSw%(_F*|#+mU?#RmaP)^GZo?h@2*YKIq**fsB?nzlV(CwLd6Rt`)=!NOq|Zi<vRLxiVPwm^5tmM#WOKsM-Gw~XQ5FR;NF=|_*y(Nh!0??Zm){jn^mm!`wN<@y!3(0g!|9*YI^VqMHqR-y6BuuMMM5%VxankCwiq~3GQq=BZ=Y*q$Bz<zV6AzhU0#stxIj~@ro1fd1oK&@Sw}|02)tzrdL9pg*`e*N-rV0&*TYpGo{-*&Aqni?OjZgNP&sT=fRs4ZUxkMAHNAx>cPUaVG6Rg$1Zir}b4#{RyMVJ~SP%WFl8b10AbT1d|B2a7;9?~#QV<|Y;zC=>NVw^fT<v(}vqa7Rc;G8+Bw68?#nwqg9qNw#>4H`P3$Y?|5gu;K=M5scwUXdc#2Oadgm}gU$-)xzT4u^9tEp`(q2l*9SY}TP8pa$n=D2Spi~%n`VO&xS72$6!B{{eiI8<kTqL_G`R-m0X^aT8FWdH}wuG3_wRdjz6V8j%-{27$tL{2?qcc@YwcdQn8)<M!-uG+mv=ykbw$d+Zr=BdTp6?jN4m2>A2WPxl_JV_gFn+g#`oelalH*nV)(S}ChkR0lqltNDN2R@Ec?<vbj*PgWo(Q8$V=exClgfWO-Y~Nhv%_9zNo&I&*Jd|nfw;NHFJ}Qjq^7FM=#dE;aQNKPBPMOKwzB7W<Y?VL(D?KB70?X}$Bb1z4HKePYxn$#}IH?ON8Z1AOLYDB)0?TiR0AMk#(enp#G3Ow`h88Oyquhvqj=)pQlCnrF>6>IyyG}LPsFy6X%Ph@zs~7u{XM`sGQXF2zV#<bLT}f2JgmvkBWEiA2`QqslGq*D3X=l1U9?yN@yAA*-3wz^2P=bhY2B&btNts^|=G$^S?lC0F(VRb&edvH`oq$D^83aR)M&YVYY(Yvo{3`3$it|c2P(gN<`3#KQvJ)ufUDh3{p+*GYfINutK$(}Hi;K11{S5d8p-&Q&ObWDIyH?(o&8QG8L0BVRaAi!FkQocn^bF2;&08_sR{JQ^ktyJbAojmF=)#t^I)LLoa^CErfcv=8Q@|_sBnRMl6Kd!t<h|bo?s>(}%?f%4^oIAnkGD4u_$=}XlN6T#jES`eg}(pbM_lsi{gu7vcXi8yg$Jh51Y*CC+A45lpvb<5xX5;s2vLN29xIqbd=I1W>18S%$`P+=-Wyaj#M1p~&|%p#;=JGKV}sIDsJdTZQjD-IwVaz!et?~^%vn$C9jHE&1Xq)SMpsCqKhqS_WPuQ~@wouV|K$1)alMl($pY9r$T)g@NgnF!s?%}dg|l=VC2>kk5!|7>eNlDy@c3lp_wXNmV;AgcrH<ZS-~Mjx&xnO^LTn(uYk2lVj?y*(5SFwdqZ%7aV?p)E2`(pxE|}Qr1)yRFedZ1CT8^;k_pjG&3o{0u<qHc-ZpY-jgTWlR7RC>kEIfAW?Pc0bsI~}?eM@|;ehfxY>F|y%is`*uSTBrp3W;lhXhx{W*y^4OFKlFZhr6N*zuDl{Q&@(jh9m4AQY>d$l1d`$IIid787fu13(lc>C7m2$vJU=|o21$bCb)fxda%1)+A;YD%k6+p1N~#XvGvA7$<V-)8*`HIEyQr^Eq{n?^j-4~*U~D9#OsU3vQ9t*b!%Hd4v}28LXC>Zc`5Rr*ZS~8<nt1#CdjpG<geL4udnQOI(%q+2_9dwwTXli@qn0>V{T^K4FGxbJXC{SvC`d=5ZJ)#z8Y(CvOblyg3IbUN1@zX_JkM}ER!(Azg|zUjMe;d$}#zjj~&I|Fex~YhpT(D1I<qddI3=(oSex+NxCS~TKu6x44lM91<`=qk5W**ZTb;!b)?^y+G%9ynksy(>MbW&{v)5d`LGkbKa<hs$6R#oY7Pi0Yo#H2Sk2-$W-C+q`m!NZ`9r*H53@Q@L^|e6#Txc`_JJ?@6JTS*bRav^JF})<k8p2Zi~%y11a!f+EZi!Lhzyd#1&!iLsp;(8x){h2ZW;aba~+t(v@$p*<j~${b@N6grcK=g0A3o9Y)YLtE~t+?NJn+To00!CEO~!wM9B_WJv~&wiEbJ{L&G>H-pM}n&DcrIbv9xxi&%=9-mccwit_8;VDL=o39aX~R5OhlUvbV|5Yn;pH1i<1(tAk?bkwz<);wU0Vxqm_+^i^4jgv!OL3}=zmMn)XF&S5|FZsBa9mCczJ-xAF)-a?LZ}|#T4tmh~*Y>JuyO_}{m{V=@0ucr%jzrF6UPV%=^sU?@q$pomGnAzw3NC}Gz!w2%VUH~~B)aHK1?LtXt7+2B{HLuoog$go!YGX{h3MK`lqq|Bs4+uAdk{nQb+#D(1<P7!p^H_o-3ueApdc`$cme<b",564098),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
for _,q in ipairs({{"Airport",20230},{"Copter",47618},{"Guards",16821},{"Convoy",11461},{"Atlas",25206},{"Heist",44655},{"Showroom",20155},{"Yard",14136},{"Market",33938},{"Gang",35085},{"Perks",14578},{"Aurora",9288},{"Winter",15044},{"Armour",7314},{"Liberty",24394},{"Story",19570},{"Motors",24388},{"Region",57655},{"Dynamics",27658},{"Geometry",153757},{"Coachwork",28461},{"CoachMesh",16032},{"Peds",52607},{"Venues",15809},{"Midtown",100057},{"Shell",10074},{"Wreck",5982},{"Scenery",12130},{"Traffic",89424},{"Mix",24144},{"Display",29414},{"Force",31563},{"Cops",25333},{"Teller",19676},{"Life",50102},{"Hustle",20460},{"Shine",7097},{"Villa",38090},{"Estate",114361},{"Radio",14955},{"Guns",39183},{"Boom",14919},{"Lamps",6068},{"Roll",6068},{"Posts",3230},{"Dents",13927},{"Lock",13270},{"Ride",23753},{"Boutique",45994},{"Arms",92446},{"Skies",16482},{"Motion",13684},{"Photo",22362},{"Opening",3838},{"Moments",5081},{"Water",5644},{"Prompts",10854},{"Radar",10349},{"CabinData",56663},{"Cabin",46513},{"Chase",50296},{"Rivals",3109},{"Career",67473},{"Phone",67502},{"Rise",10341},{"Works",39145},{"Auction",20758},{"RoomsData",44402},{"Rooms",3190}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=all:sub(at,at+q[2]-1) at+=q[2] m.Parent=box MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
local mats={}for _,p in ipairs(workspace.ApexWorld:GetDescendants())do if p:IsA("BasePart")and p.Transparency<1 then local a_={p.Size.X,p.Size.Y,p.Size.Z}table.sort(a_)local k=(p:IsA("MeshPart")and "mesh"or p.ClassName=="Part"and p.Shape.Name or p.ClassName)..(p.CastShadow and " SHADOW "or " ")..p.Material.Name.." "..(a_[2]<1.2 and "stick"or a_[1]<1.2 and "plate"or "body")..(a_[3]>40 and " long"or a_[3]>12 and " mid"or " small")mats[k]=(mats[k]or 0)+1 end end l_={}for k,c in pairs(mats)do l_[#l_+1]={k,c}end table.sort(l_,function(x,y)return x[2]>y[2]end)for i=1,math.min(34,#l_)do report("PROFILE96 shape",l_[i][2],l_[i][1])end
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
