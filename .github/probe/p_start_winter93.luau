local PART={start=true,winter93=true}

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
local all=buffer.tostring(E:DecompressBuffer(b85("D77#BphLtT0MxYts?$|kRIrYQxDEWEe-*n^`bPcCCL}gHtW*SD+Rlr~;Rp2O!p$c)#RIC?B%>wJv#+>BNwj(qRrMvLxVV%;0spz&!iI=Mc6WC+h2C0h!t|%~r`nwk2WbVJ1)~KZY{DRm!7$pSIg^wU;<D9VOlulywhYF#Z|i5+TbW@MMcg7gq9lO}<Z7{OF@AmLycSoC-{#M<>u(694tU@K6A2}d_&`YmB$Or)N+Tu<lsYJ(L@kxUgqbu<854%7W4bVHP_^34t60S|gC!c@3D0AUmf5s*R?T9oYt^^bjLp=HzFM^z4I}T&w#(z|wQ$Du(wCaCmh_NWJMp!cM73*^vdXPgv`Z&_tj%h#*BE0-mWTC0f*${&>a@q1r940Z%OGIjgAogOLCyAxFaimUwbyxCdoScA$~0qb=U@H$vNWSuRHJkjwYct)9@2Yp{;Xj%YmBvAHA{9gO*Ndg)~Lo=+j~FDwqm=HHV>p)g!RoRre$oki)CLiI<bncee20zY1JBA{gd3h?yJ+<S*zGLcfQ=JuM;h{Z1wCd+xd8dbKN2eg%L_5NEpBa4lGb2QNlnegpvoPsf3aRN)<4nM17``vb0th_@GomX+$Xl115tBqag!B$At|l%PMwXq_z1n+bcw6(F++uPmS+=Z01@ml14Ey_76Y4uUQrEE!rcG_?U*#S+C8u+I+L76lN)nQWoNaog(Hev*6D%CB(H_oAT$Y)~xf@Hq#bUt8u2&R*N;JGv~ipV;a`5tm5o*RxQpK)1>86YAwy2$2$(zne^6DEL%&_f!9+VEZ_yxG+i)YGBQ&KhXw{C0|WKgW0>C2Bl&8nU}pXdYgX#{_czrh<Rz-;-k82M*S#evXFBt}EJX;{h5SBtFYUgqQrBx#Rhwy;PTD13G8k80FXAkb^i-mTg0E~lOfrq)*`h7t{=L4=HQcLn{(I|RTp!c2cI_r*itW{(Wmu+_@XgmPqqlWHu`-1gxTguX$@5GGYph+YEf~(1i{+wSM6~34&-Ogt5lN;_$j3RZ%fPd_kK*E{q4o}q-4`M?*H&qy#@ecCtav&j*Nwd9w~BwASF$(BZ@N+3JPw_)_s_=6VDH@gDB|N6(n)U{d4`#xn#k=#w(&Qjt_gjeG_r*p-+014GLcW;^3pTmyq*css6s9ha&fZ3sqWE6{I-yTi{8fBolU57d|N0SH^;-?*?bkwX77y&&PjpDV4${!364~?5x<Nr!RI8d^Ewr7A>ZrFQu`u`X~v?Ek8}=7`|RSY@toMi>HS*l;#svyuV%5mRl}<1Z5d?q^W*usVofc6s$FU`rqzyg57gJU^=Zxab*(vPTBfzGH`5y5i=`%g))Z0aOw%-1lFWD3$8RUS6nx)$-6l&aNhOBe26ofeO`Pk*2l4UFI8n`F3(+=Ftl51bnmApZmK<@EYSkEmL|R!WoXt~=xa!-+jXte7C^ApVh_gnYtF<|s(Ix4%IFa>rAzj#~Mm26i+}4RqjXk3GX?F3`oY^gs6t{H^>M8d2Ev?#qy)rv}_8+2B`}q2fLg}p*%^D6db#AIpcUN_IX?cqKLOrxVO<|v^iR8Y{^W1lS<VinzQKi{DQI6e*zeeTRaBfy6+{b0-b+!{y-<&l?rwV)bI2DEkjZY6bUbo0jr3neA4xF8F`|J+9m|~d<u4L_2Fih8+xnM3DzF=fB+Rf~(BKj4K1*0({y1Cv*UKBSk<UP*EP4}PeJ$&psBi`19eB3h3Pw2z!3?lbJzRC^zxZxdsgnu*4ST@IZc#D)2RdHU|v4lM{cAJNa@#EpfVOD!IhFsHOC?VOE$=f#Fn@nUiNs)WH$k#o_!X-lk<1ZRAFy2Cj2FGK-P{C+qWWIyO##;dKoX)|~_&n@FARhh*cHu^R{@FsRuXp3-3vs3|42?VtEoeXq2$XoQcTl|aQ(JSTI@gN9V0b#sQ@w9Q5LM%vk!NErWMGu6ph5~FD5)^L2vRVqkirV{03|pWfz4BA8Bc4qOlJ(k7Sqsx!?Hm`NT=bO{;gmIBv@etDOiC4O0=NF0uD+{kAji|O0b}Wf)togwd-}oHq$1}uFbU8JZY$8U@~ys=i55|`4TFH1E`?X0tJ+CfB{OVP;x<Oia-e!Oe|1ANdzSoN+p=)0ZJI4L<c2OC`~JrCKQxbD5ao8f>H-1DlmC0_007e@y=Ms*INvA+!l6W$bO5r=JR&r;&&nVl$|_m(9o!G;NIAc9tewl*pW;=^Z)bzyYiOr0CtP4<fQVcAoc?UxgQpg`T=&}#imT8)GT@{%0*XYe03GowBm}x$B?EA$FcGxPkFp;g!*dkty;UQ78sB+J+IUnc4_S*o0QOn>55^OMQD>`hCjpC%g~i!Yq2{m#@1Sz(&bELXrc24Rut3P|G%X4hTT?6Y0Y2R4J@opFU=S9;_HcBwsT)(%wC8_Zcj*4<Ud@ZDI!PiMK+pg(!;T$6FZTwrjS)F#g?JU^1+!%EN5LY3#B^IHdactjBl1*n`x#!R&D--IvLjbKa4(>YcVK>>W#%N%@>SJgUK+MmM;&ntu;TP{(akPN^{n#R<*_U2F}mdr#9rCje`@;={#@ycxN+;9h|`ZA$~@lvq3phaojei#ul+T-X7U-zR>0#*g5ER<I`{RA{)v6Y?0#}I&V`cb_1F5tn~4vH%r+<*WNUmX{}hj_P)ldy+W1FSZ4ZKotHK#R)`X!;E64X>lJ!hiM9_HskI2vYA41W;)t>uRfv;+LSFBH*-81j35T;m1H<g*q$nsVxNZ|^!i*U{*t_>!_Z=77B-gR<`JID{^b8&^gi*0Ux(^=84Hv&|ZsRs~jY*Lnio80pSCwUZ8;}oiGkGW*&r$*IEduO_JOfo##Ec41%4*w)`~rRn=Q*7I;>M(~Q$Cf!XlxD-L1;SMn~)MmE{c^)hlVkesgT<S2XY?rjgecZ*c=|B<YKj@)`Gal4)kog<?W?nv1~EqI|jJ##CaX#vsswq*E6zyt@wuhbQcYt!oa~b6zknxL|X=mit<+6L_C`fgJW_T-u4N*2C(nU44HHx3w*P2!q7&Dh>Kazx<!$HA;#V`rZ;&Kd<sLC|5XQ4$i0zea&Qo<+}q5n=iE9Qqlj5}bWlFb4O%9nkcSAs!D<Y*i6iT__TpT1j<Jh$94bIC@Kih8HX8(k36E7jwntuVk*i6&SWCrd3<D!yo2iz|1>=&9Ul-ZJ?jy2!I%BtmBbyM8X<i3I9`f;x#+-WUjvzLjNVlO#ws<|x^$eSi!`U9ov*s*w@6A@~YGSp`S?kPVjb&P`OUV<RrLCS?Xx*B3sA+d%)mE(KOLf**(^hMmVV!+n>x9H8Uu9uSIhC9iutx7i%CLn630n&(ni!6Xg->?IFQeMkSku?qS~Ur0YOlSzezqE4iK~gXmy9+^SgzZeVD~E+S(D<E=oZ1x=4JI>TCw%M)pXWhwbeAMT5DFbREjM|ueIpC7sXf0cKrB<i)<XUO2xn!*kX5I$kEt&TL?5QRJ$WNukjYDkMl5O=B#4(>WlAdJ29=8rd2M~6hbKjBa|qcbG;Lr*24DEI$N79t{29a)*G^cRO?QJ_>d(SHghpZs=uG-4Y5a$Ye*~^%NC4X*;jil_`!%02P&nodVL3K8n%|^6Dm+AP!geoTr0E@CS2gs5f~UjaYaVI0-#W$2mys#|7vebs=oTZhA&M?I={}D%#!7-V!>ESb=5LEk>x8-TI+?Z8o*U!STGigMMSGsGdsC(>zZs`Fw4alI%6lYf2r-PlyvhJV_<Z2bXZ+SN)Hc@PT0LX-_!Y!`mXaOeDfz6IhXvI;~cD?ZsZ)vWr?iwD>g|q@cOxC5Z~aU$SINI<_81^q!33QhB$_Mn+{`=g3?kW9{|Ne=xV9Pd3UhR>q@atHe$!U#tUiawBPDUnI8(}d7%!-*n8M14&i3mHq#7Enoiix$<~cIT;qb+4en_|{nB^eVDEi~!l(P|K=D7JkA+Z)*KL_rYF4qXq3yMw?_j_cY~1+9q*m&eTz-C5am7%QePP1}3>zLD|A8YiWuDd8Z6kGaTxEmPfuV}UI^Rk0T(x>EJS)axHRhhiUIcT4NkCUc00AZPV=d(C$jAsqfecV1(}?6DkMm_vyhF}G)P+nEtGCkn_4P|k+xB9yXgjmN^I}Y9Q+rzTi+YE0bzWPFrgLqYty<UXYgK>A?2?c1m01s}I@q^1o4UTOS!UU8P@|Z|Gf!DY%X_y;Up{`e?sCyrYdO=)T2+<Sx>Ri`E))=jD;Hm~`E?^o(+Qi0gmhA4K81i1C1`*Os1zQsLJKg3fmUe7>ib!q7quBimg~eAn^`=$5JWd*Xt2TAAZpYqV&@J+mkhdP#4l{9%y1Gzmg$Ygjmcpo>LG~M5%+uuP5<pdj9@m$eGx}oM`Y(e8wY_vAke3eW5?JX5C{YU^$ur4Wx(Z#+8gBmece(ay-^HlC?0~4pE;AKJ{>fPTS$TlApl`2@%S+7<X#<f$`hk-*6zZumBM{R*YQ*oY{@O$&^apJRvrgMu2Hh-Ox{L>nIjIb%S<qo;%6JhZ8O?5HW*4z38k^YJ^!hE8I)&|qd0w@_nOzdvI8l$nwT7VJ4lbq&|rcOdeY@_eV8FAl=P}#YcsyA7ilD#oTnzb_eI^-$i3z{9DQLyqM7yK0$(32MA=#wqwKO6m5{cGWNR>;7L#*Hi+LrDDo*$v_#Zj3lu*sfO6+_5(cT{tDRO|H1{E7ngbh@{10qZhcrXGA7@+fWAvbL=NZ1<9{vx(TXY@9nLGPii`RW_-h@%JbgAxcKknmtby*NJ>BM+IQPshxSq$WUt4yG9b5+x9nLZE@kgc1czC`}@ayl(?Ip(c9*@*y?tM<LDFLr&ry!i|3&hLNZFd}iFljazislFED=I2(EoEu#dHbz+==Kp+l+=yx1Ro$!I5PM9P>acaWg1H>qH9=MH&TjI%87Rcr{zRpxp6qNz^!9Tq-H#|CigJAG6c{J36^kH7TgLVhE2#~Bm-w1NpbHn=Z{}jICID$O&+vX{8qXL|CaZ(l3oLq;&M+wJ~>}p{#w)Mi<y_c>JVy~pzHh*)!bw>JEa?bf+e?IMwt5&r|z_BxDXMZETvpai+-~<AGaC!)aU`4VwsF9ZmKMgk2$Tdhx1oPn<BmX#vAqQV$ZuW=Q*jP!el`Z6GgsU}j6kBJde6|INB$}G7+T-SNG{5~PgnN=idN~@s6p6l%`$GW$WKM7s9|E|zi7Ein+9s+Es28iwW>aFtZ9II6b1kRNi2!gD0T3ssYL09puG<#VxAzy?5*&@)kKNaCI_{f38|3rx;W9=Vt?CWb`6bn|x{Wf^4qGFm!U3b9^}b-iT&DY36ymO}_I0*nA9-r_R%aQ>_I#WRw~*H;uDM>4jcc?@Z5?r@zhYqre)yM^Xie{Zdp&U!b~ay<F(ujdVvoi!O>uVZ*F`SW`4XJj49hewhI$9g*p8g;alU4?{-yRYi!YKrij?NMEo5LUm1-*$4O=oyGng!cFB!!YS1$MU4Hq$0)7nJ>SXQwX4w!H&_`<;iECvCCWvoTWGNnjlp!5M&YY80C%!Q&r355_!GOOL3X&AG&YK*JZ8fIy&H(#w{*kannYSr~#tg);!5~>8HQv@Xjs8BLN2>~TOF!}#{R;ePoxwKhd*XL=sdv~_i=HKT1t#x1CTDv{G=ARlXTSEb$0;KtkvOs==4>5$};+zx!sNaD4Iw84<imEgrF{DCPJggYI+#se3oM2xqu8ABsh^ot}&TVmVdz$9nB1TY|ofMg;B~FlF0tZSIBupHI;z>+&aKZ^AI2RPn5<{Dwk@PL-9XD%-9hY+lJnvOi9d>S^Wlla9wzJyO;%P5JC}H{wDW8g#95r22Cx>E>5W)z0^AL_-$k*m`QwLtM123#r*JXFUz--3u6erTdcfPYPNijwJ-MQc+oQ0jh7uVQ(bs5EQ+mMjDr0+oq`GSNCgunyS2_EcmazY>fOi3}`WkM(sPACBd4wR<XfCmx)p-)0Wz8ymK4u_}2Px#49%P1GdHp?)kfuaAnd)3ERTPp8FZMGQ04o+ERs7wnW_Q=PHUByY8$z&A&Nh1*v5C{bNzB|d5q|t+n6}(;+AMxD5LXk4$9L~urI~#BNN=Sacl%H<z5UfD#f(T$hi4%k!1cDT}K`N{FwjMIOv;g|uOFp0PT~5#z!F3?e$ZmkIXiAU>aPx0okYKg>Mq+683hW`rFVojM-Z-VKLU4Pd7g+?rT-&>BfEsuhbyO}1a+#j0vMO;CYD^y6vlu#Fa(mR_z;%8lbcfzkDss`ZH}_#m_KzFMmR43=WaD0Db3c*Qnlz<zUlVRypWe-$VcdHH+8}+pHps_)d<}hoUemi>GtAz7TL{O<=y;kbq3`N=TPMfudLb>YDC8wODoeq~kk>^`MQZcu9xEce>+qiMQxTf%yp<)zYP5;-g4azZ@)PPfp5bK$gKg#n7&JI63P|AqB`#Ct1S}}Q#^ix|X{{AU(sC^cTy3snXa)3s^gfk>1YSUWmOZAnUUlF3S`*4RyVqkGc1wpTv&4@z?OJ_``uucr8jaRy`WUL%snKXO7+)X9aT>>Q{5l7Jo*Fash24@tcjr{{w+`rywij&=zSMGN!Cqdf9zP7#;f9g(uzw*L8{dYJQ=2a2VPDuDINuTf-$Drdy1yVPZJpD8mM<@kh0#g5?7TMK*?3wqR|?%0`>E9U(k`lPVTBv~gft#gzLaf=tiJfFYs-;EHHD;H=qrD|EUw)#>aaCRhRupHY0Wmp4YD{7qHy+4KvL$J$?BhDDIyZ*dJ=~s;!rl|rMO9)7j68KBD?cLnIcIfGT9%Esy%v<I4Kn<;<cj4tFrp0+iKGSoE~2MPX+SPgLd&A9v+xwAwgSe3)c{q#|Mz}zQGW-BF3%r^^oU0-gz)Ifj}M|uxSxeG_W4rpm0w)50b|m`Hn5E(5fiahKJ5k@lEv-d8B^fLHh6#FDddislVtsn-?vtiw=_aq8~@j*~I@UrSl43qc0E-;^~hSk!z*}YFk`*;=C+8OyNsQ^kC_mYL69Xdhh^t9`W;`KHP?eNm)1>UW4oUw|zeQH|0KLb<r6@-f=ol6vOdC#s(KR4DQ2qHeqFMaev;^w@&xEiEG$AXnIwP&3iE!k93WPsae$~$=;xL^6$d+C7EP{T?QH?n<HZ*B&Gbiyfdp8lb+gwV@eJ9R&#2qJ$Bwi*J)ujIxXz16SW#guG$_7%@)NK17`@Fvz?c|AxqS3l&o4(f2D9+MWJMRTJ}y^DWt9Q@>F$BCKV_`BC<o>6JhDR@K8&smg3nHDY1G<J1Iuay4X_{(y_9Hl-+fey*V3jleq#zj-g^3VQea(t$rKyZINoL@zt_=v8UMQt5IDsYHdcfTQ~nk5z0djF7jne5fKrQjq@OW({&L|-^bTdUQ_ClJ2djc+#2Ug(y!aMa$dA*OKMNm$$dF)0i439lv3=KJ?qQ>000001mi#$Bp{Uv#ZviT*xU!yWsK4Y&ZLuA5`-a^G6p$g$iTn=00e*l06;f{oDP-I3Q*lTbVVw|wtB3g)L2m|{yUBL5C3F|ovt5YJnj>^&wX7)(O)uJ1merWunGmVv~&{v0JqDQJ4jpBvB%x@6{k*>W8JT+YwnO~4P*3HBHg~<<4d%5KF?V!8!nnH+YT`HZGlVSxaUv}A0tlq5gu2*i%RfAGxaU%3e4dv0^{Ke@qC0^{EWr%d@)x>s~(E}G#F|5uzVtbL@|@pegt#)%hzPRk~z%$s%**fy?|A{mX}f;__xN$+*M)Rn95Q@X?Z}B7N@-qF2si3lLMjwM66=f9cWS$0iYNT{5DQPlb-)rE?V0Ur+z;_nHjIs5M{3i;`4h;8y(a~p`VWKt+xRwo7?dmy!GFN@H-J7<PJ!;DhTuXGVYe6hb%^@13lhxub+&>e0i3vT`TP%eOhglS-?xejm$4Z47?36<;ogz2}zE_4Yvu)J)v}G6_Qlh(d|w`3+%}<2s+wu1K|ye)w})2w%j`y`6fu&hfYtsEcstsQt4s#acl>3vaYUr+zc7=3lOOv7MaJkoHjqB<HDQaP<P$Aeb=MZRILL;5Kz$85d#u7a_+N7eHuf50CWY^@=?s)ZMZ0+i&uZ|Gd<Z2y!>FSz<RKNp_eD9&+ylU6+a%n;h@y37fGh~`<PjLZw|ySL-k*W*!RsaPu0#NjrTz%>dkdE`#g^JYUVv{a%I%+CpcHz%G4VAxL`Mz8gO$9(U(hqn9c#31+<MP8+fw_YA3wZj#d=pS_UQ4Ip+bDwLSIpucajW%-(MH8}UAq%e<M;I1eyx?}dS*E{vh`xb=Z-aOcZ&sq5UPuy3E62(m4<D6f#e`4EX*HS}|Q<gY}X7=bbK-xBOMSo3gRYw~(iNqQkauIarGr1-g8M2>UKI!G&Ip(dQ3ZUsPEl`c%+R3OgxFLb3m8|TtUCgar(DAt%up%j6NVZSi%7%w9*+7#Te>gCGOJV$C81ZUHKgZ9HBIf3nfh?t`1wB7|nP1Q+wc$A>z^wy3KYD~D|+;l$;Ro%Oi{e|Asamy*>$C^VArzrh7+MhTf5s_gsJcgP?_#S_SNDN(T$RK02ica}XS3IR5ELCZNI&7YInRqM<1EI}#!6PD};84g;i?)^)H9A|d5j{8Z!buZ~QbyLWP<grV(ikP>rn7V5u7T62S74Qq6@)l{#q~<ANKU8hp-C>4K8?^=%F_{rGF8GAY{SbX{GJpua?IAKqJx(g0O+|;K0smZ@^ov%YnjUz=izy=ncjVWF}aCD9>{aEwlM-Ri$0Q$_EW29{hr&Bc3s6Rxrl+*sBdYtg!-EJA^4{c!C>I7`1A7Xm7GK6PN`|p+sPXVOqP*k%aZrQMI;+Wlmpckj%`}>+)GGiCJN9ejJh*iiAg>bIgSwf!BqmDI+$~9>7%G6x=OQ?eZw+yA2MmeUMtWX_~#?q+vs6;TFDi6OZyy(4ZU+f*s(|S&}4ZoCYNhpvpmLT9|O@x)x>y;SZO5>NdZ`qmnqbp-VDC!V~NX_Q{#T#odcOZx?XdWU^nkQFUUi1k7`q;l=qyKFk6&PU}lbQ+NW}B(M%o50&#kT{Z$tHqW}*z8P1{|(517el>VE;>a8i9+FWU<B~>qxfXEC;0}fh!wEST6paZ`QJ7G0!lmbf{%!kQ@gOG28lByx_rw~@fGs*FRFUqYdWpe8N9f-i=XcMKKF5W`kJfdJi>EC~#sX<Lss1KkeoYS5Q*FS@T-7p0`7r^~T;^1`t_hg}!ZN^VsO$5!ge{FLp$C6XyJPZ>9XS}KeKTzvqad*7m=+Pg1ViPc(&(3;nxk&AK<Q$L&{hY^Pl3a_JM@*qD5x~MCB@3>EDovF<J-8zPMAC^VL&;wf0WNZEkb#s}*G60_^{N`{A4)ByuK|U#xwjoKPpS$q_f4{=Zp^WpK@T_VmkqyW&etW8#TO9M!}HzE^{Y6nE!YBa$T!}EY@v(vv5gj%4D--X23elswhL@QP^8XY2Y^k+Xz(WgC~v}XK7JTGEHFy+TDQZP38;%&4Gy!~bwP>1)#m_G5g`GDHU}A;fIsaRNNt&>vaw^7Dym(Y6}xCK{mC_i=n39}3y#6y^q>4XDyW*R(t8zsNPQCkT?pEZ{f)cN-7Wz(FX~QN2%m>YoMzN;4H5=a1kmwvaSoz7P3mS~r(%GKlv0BixjEBv9~mmDUC}_{elxz@U1gNBe&KWkyNbat-TV6p8iaDXl`^I{9I9E3J-|3O+O}sF)+i<{fX^20qH>c(W{+bOSPvNC`u$6nDL|_E7F*md?AsF(Ng65Wz|#TN)dEoaOziq>;=0~^3*yN_HTLeFv|m#buXG-{J-Y{hlw#Y+Eo|yFfL3Byp;Yl5fXaJpw;|!!e5ktiU{#f1@_?(X9|ax7OnXmusYyb1>r6}A*EVakNnF=<Vc!l+`fL?>1F>Qt{EaG*A~uZZB&k^-RuxLosijiBMlC8WC3fsla&a~$fcZl*KsA`a`LG%a1Edd&D)FYMdG`SA0he5S28qc9mR@&auWgr924B*>jWX7W9~2HisMN^zPlR;qPdNNft+4Q$o4(B~GMUTA%O5=aBx;6z+$QCrEaSx!6FRQmAz&tzeEscDvp=h1<O{1dRt1O^osUDy74;pEIt0*~Kl3yoC%9s<z0Bl{CyB!XN0-NE#>#e9@mTXwd`Lv|@!AcW`KF7hVdqoyISzw*6naN3Xz1TlQ79V;L_Zug%~Pa;gf2;mlFTt~|GhB2{JjX@YkV$(@ZRa0mguqxJg)vs<S|2Y;Mn?6EINzFt#<U(#nQ4lMB|+)NYt16>qH=Gsn&Vah}hy$7mXNPOGPnz%;OB$OKidf%YMngx!sDNk;M4xow3X5Wct(D;~V+lfSj$R@ppL%(t(heW!LGbqAM!1p|`$cot;eII-p(GSLnXu`T=4c)EWwC*r~VR{d$mtIC>ChZM`SW;kw>1#7Bt&Hq(N6N|z^RH768~DUXz6Plw6fuBumW<tZWWvoW@}KdsKaDsLBA^^mgKhsBe2ub@Qnq%jSV!3QP3?6in-yF`VC=Ho{LUwUwu3BT3S=!Ghp*5Es_cJE9v6duJb`DhNNyM$4b`74;P@Wr&SIbCQY^Wz^2XQ3pAl5F>>ttqd)7RCQ%#T1zXBUsM21i1(duRX$PGk3eI;--Ifyz5j`Ln5Oz0X6!CT2w#LUl9A1m|4S7NHiH9siXqmW_aTL->&Ib+PGV-U*)~9E{C;qSyr|A_+B$-KjS+92|#|qpD1Sy^Pa|<*PYR#b1b1<ebR|FZX{kuyM#{XHHxHrMT;bCOD|F(I^m42z@{n`xNd8@E;<f)4R3v0q|U-@sfp|GjiVlvTKvjc>XGQH;d#W~U5>Y<c5myY#}ix!i9)zlB9<pD4_y)q#gCL6#2$|T39QWcDgpk1W$%i}+){<CQ>1kIY`rX^3Rq$SR9}<0ce4E_(6|#=MZ!vHl5Nl&0LDmq_W7_jv&uYDW)VfS=E*H^0IpoF_6XX`WIT$IZDuUbp}z%amipZ>f&~JhRiIi{7NP75@NcJ0z%9Jls4ELk=H9!Kt`f$9_33mvo7pQIu<UvhD&g(BnT#ebkd&fs>t+rMr&al(Hl*yT-4R}`@VLS>uPZT-1wGYGZxZG(Ty_(o*hWg;_|2v^#PeF+s=z8?ZXjsAb0&Ekj8KSYbo?_?5%tq0;#&f~KV1=kW8XN(TdsLfy(yc)bdHj*!4`3pAhj9)la9lX1HEbl<$l<o7sWXmzMi$EO$e$|d-djbWPq^l(3rGT{{}haSf^X9)VS}pslGwnoR3q~9c4ycPebi((4#`}t3d_a=gN33^)Gs7vW;dh9Y&P)t*Gv`-@ciw#Y-sOlFS9+bgcLk(@A`K6lBY&dw2k_!*G%J%*#OqYV2PB{;vWh_#Kw}Tv%Y2RN*oij%gjtKU7S6x!~?6$w!E@I%Z2}6u9FXjDckT@#`bg0#Z{<#Zqm~wE`&gve9+%N+ncW`K;*FH1vUYu)x`F`4u!+mfvO;rOXAq3B3@F<*bhNU8Cs+1Mi%Bc*qH^F6R<Vs4+gMpgo`uhLfdk`mUU6_5n?R9y$hdV;czH5c4VuT_-6mBMX<*Cx(}GN*Z}KHP2&D+l#2lt0T*DC-KsNPzpmmVO1%!=_;sPeB)KhnBQK<3?KnQ{lmJQUCY&Z2u<w44Q$hosFl<B1(UUZnp7d0!@#bKgUEf|Vy@w<ufn3A8dwG+mR5PGPKr&W2KxS}$R<iO`XfTATw9HdRYoI;S)}1zhml|G_z&nF+i$OublE4oFZ4lO9*&m;5aQwEr7EpBM;wjMf`-(w-W2fB24+!$GtLKwmP9@&XC1}$bpnw%sJxs6Ihh}OLDQ<V?MCRo2T2n}uvl!NS8K_O%Uj`CmNOl-N6P^9^EUP&bbJnceeq*yq46AJIsGw((Bz-{nin?z|NKYS%NGlP1gVg(+8TeCtDJ}yBpaZ?TIBpRi+;*Y8|*)+EpH?^?EsrXbpdfhZzSgIEQ6-rt^a#`*TH+;i<K^A@Y}DDQI6+LO?%;kIRI^qU*5V)MBuF+rRrTG5ZgC-CsrWs0Wx*@LED1eFLyxOUXnk`?ubE*U^f+woD4OIG-@Umb~L?Wf(RD8r5&RpB(zb`w8^GB@yKRVAIG02Hl1V#fn9Ku{A+9k0Tf#5QpE^Jj>eY=o%8pC1PFL=b2P17Xe0=swapb2y>J4W)J9V<;W_k1Dvy@n?L+>23OgMgLk5w1NDUVxqCF)PCS}#X|7M38CqHz+6cj)FHy>qD_ww0v_bo)lON5o!tt8qZ8wBp70J1XYiG&#_|LF~z$_Y=m+Od>6kXLxhWgr9eiqF|%AIoE!s<w_dAW+q@k^ZA$kSeb)8-45M;Ik5b?m6%}W~EaSc0!}VCkbHUG<<LY3#%!?y<`*58`ga5-U_PaPnz_GQ!UW$!AizIs2oyr)9J#q>q*JC!677$BwV`fWS4sjPgbD-==fa5Q@32H1(MX<Cg(L;n-F58ACZiT_<1i$TgZHUv78)CvZ%~vBLLJ`u1G*~CrKe#<Qxdn1)bm<M9J|ArNS?vG;vyKD<z$gwlzvS0DQ%y+j$J;IHOZ|Xqhr*Koqr#zMQE@D!$jLjr@YCLKH_<o58hb+}U19gIINc?i8U^2^+a1&_PFV;&fq&Q48{eU`hUs$~jITqlMfCGB9NAOj|%m#%E1P(y2>&2Z|V{C7MGMOTfY$wo~Sy&AxZvIdTZ=jwD_MN26PjU9<7HG~N4lEu=fW16+umBuzxMjt*xpqFgBWhO)#Re+bR4?t$Kj-P(-s0fDAQer1yfyxjQ|L;`DDNi9V8oARY;rmlE0_lGK0j^>U-C|Q;M3$Z*@b}xI9pB|N`75uo=t~DSyJIEn$UkJ)WBs3vCW%E|d$blUJJ=jPGdy&>IC;e-_QgW^cygB>DP(%#TQ<fu7`7Yt#-bH|pP(r89iu5I$lmNa$;R|S{`r5xK&gh<!3{g)8oWJBfgEUWYxn?|gIli^nstjvhvxJ6AOXGw1QMFN;Q~)oDJC|?A<9y&+{5kcg)J67=aLvX8`M^0JAT#htCK3Rw;&T-iJ?fLnJ$YOtN=G5+b>^);$KZEc3WPZYW_a=eVt{>q11Ym{`x#UVnu(!^>h-qL(OM<UJTgvlk@v+h$X`hEf?;G3Z*6X<&J|zl)e!9el-d64%#>*1^)d))wE%6~W+D>Am7?qzc3VSjw2V*lt5^*jR(^#~`I(Vx%kfy60yE`U_0epFSp+znLtrcwFe*~u1dHm@Tz4YtyoiQcV2e0xH|D-PwD?N9s%FN8BmUj%23&zafI7+V$~=O-{)@DoxnT~c10*(3d|PNrV`Ik_vD>?C99c0c>gKdGi3n3H^;=SLdxmzhcpidKwR$vp0U<rRiQ=<cF=u1H$N*xUJMRg*(i+yn-*8|ZS}o!^bY#Ecnotkot}yd#Dq%&NT|K;kF*Xu8`U61Zjs4x5Py7{7sAbTNSon~JG^ejwrC#GWixOY8B;4p-yqR?&y+$){T8AZh?Cjb=6d#zat#FuJN_TLtKqv5#QFjiEpo5G`I;^V6(|?ICrDzjUR{a&Fj^l#d#eF)d^_1!<r8jUVQpQ;}IXGnr?vvCcr^ERE*5dbM>{GGP)n!Nt)zHHWLKC0y!5gEr1l5gG1`k?NGTzU(U=gqxMpG}cl=@|_72?RWBc@8J%?t()PLD0z@r2=*ZT4AV`IH7uhu)uF7(`p)l6bsLgOHXEk(THUF?_8fi5D}(aDZoOE`150F99LBfNFgKbV^c{z?CFOV8wZ}tA$3JzFh9ni0orDE|e32L@NY^q?>bof9!lB2jv5BeHrIlL$IjV-sfFCnx@3IZ6R3!f-%MyG%U>NVB||<`R!I~ALSMcoWF^GLu1G~xjY{t)urzrw090gJz4MtCkvBGPZQssn-(_~!Q>~ZxL*)%AUJ<kB#|-C{J8yO<?ZGSTipu*^RC3sB)7b0=lCl6vWg5;lXN09b)s2SG$t1iw9Ic1)I|tvvj(aVuDbY3iOmZ+%xj_^&kX6LK%{9juPE;%jU$JqIFC-d>6v_ZDQ1}?i$|COvdI*`ll652bjw6KouZ8OP#Ffl%3)TtK3I$vVOS#ENyBfVjq}Psjz}PO??k6lK{Q1(lL|AkAk-aYd}m3iT@Fc5{V^Vag~e#gbVM|1?5wl{4Kn<3(WCG*#R9gn^T?L;<lbc(0jNF?Tis0=XJO^xUyhrY!mKP*$*(G*(PJ9H#0V1TorDKym~8ss;$VPs=+*khlYNsk$IDFyxKMb2G>CuKB{;&c5xm68317Cgd<;?VO5dSF3w+{3{^v-Z1A_;4l!1jh0^230iCm+`f8Aj_t*jRBJ;Mh!-cuqPy$_lxnHxQ|ckg#jo_{k8?FH_!KE}1Z?-GcQcM?0rBB)e_7kHfTU&84T{;UcU98kCj61I8N3K67)gUSj{Iall70-=e`2q34;WU|)`!)UOtnCo;dL;q%wHojP2f18-iX^jSnWs4b3#@+e!$j59?@nC)Nl)KUdB8yNe8iwjH!`r=#3@CyT<q&BmwK9|n;M#<py;?MjL83zp69^I)Ji+(@#duIeZzGmBA#<h^n8gjOR8o7fw1A=#I>kKaa*ayl(IGGhEHaAzGbgsRxG=bdQ_b|c&xUb5mk8V>KLf770KMDV`D%n`=-yzOEfoF=S}PE+nga-#I4<&|2rMSTZAZN&ih1cSn6B90u5GWZoC%D%uA>KyW<|c1<|f3NpZtyC#^4C1Ss$zQcLAjoFu%sDffuLUf>J6zx2*LZyFDwWi;*xyJ7v=WL?<nHou*OdbXEu}b&a^%t{w=V&!2FPS$D(a0J+Dsn!@?Zq3cexXnN0ryz{zjHoMJ`yV(3V+@FVd7GI3kRSK1&Q{4p(H(QbI?#gLX{o^)hc;JHEg;4iOx6wmhP6Fkq4njThC>A}0jHjSRIHit@XZqHBgN=u0QN$lxVLV5mMJoDADMlyxeB1y)vUw>OfrwV^20rk>g!FexG7}X)l76%@XHe`ik7I6&rbbyIxdn5bXnDCn7!6?IVUKiwJEA_8yH~>Dd68eISk4<E@J9n>g}MTIzi$vM$UqQy?1@-r4^h-F<3b`s#HAZ_6T5fsZn2fG0mXY+T?(T?6(6{x`$$=DjvEm{ne56c5!1lXQ~zF~Qumr2h`E)Ver`8EpP<eHmFoR6g<w>!uk%JoGY7r!MC5OMpxI0ZGLo<Uf|b#dA$l*@X;*6vw$=3hI5*-Shx-*)zl%B0j$Z>Q5rqBSkMTtjr1ukNN79yJ3NZLoR#1?WoH@gohkwI3UOq6233D$>=Ap~w74#&QR*8>tnDY-9(_MO{Y^)foo<YRQE--{<XfZvHCv%n^RgZ`&;1y$@B(oyU2O7mrxrO=H5%Nr<q~{te{~$G<^MvaZP7U83=2-$vz-J}+&KxDM+fR~XX?C?`IWq)vpH$}y&8wC`_%IoVE(7v#01f-(7=7=~AQj;_LO0@W+;N4@*bS+U#pV@t)V?c2ifIiT)Q3%5_iptdTUT1Wm%*=E*x1;MMZf=Q;%uDR8l%}W#Ww5J9@)9a$D9CgB>VV;d@p4VfzL@^8w4Z{u(2Q6o^dWG85vXxk___gN>Gynz1{4RfU5uu&gvTX`milIpmdp=<532{C^MzjM?>gwezlPb@`4WVLS|o+dP?pkh|ZhO)5cIXQv1NYMcmya=9#9WQw5?#9aT&H&F5VPPZSHDeT>-n1k}x3IK|QwD6o0gu*_~X2s@2lQ!mR!VU8J<x#L^wcY%_wg`B1ny>p<aqI_cwe5+K`G6)oQ=j(vDCI9Cvs*aCZAExEqHj32^;OZRqx4z3!hKKIl^%ojyIEEvN`3N{LYYT^2$TtklsPIgO%b$QLtMn&!%*INhB(<{1=nIY19Q#SF3k1JfEI#h3W_a=DQPu9NuHnVr(A7TM(j(p{Bt6$O8>F*}DDhXlwO}zrmm3R#fG20>9cFmkumufG&kyc2Fk%Yz#z>e8LidCKoEvLWs-(-bn+wn~&<mhH&5=uL=)$T3Q3Vm=R4O71&6_ZiFtNAN?w_Lx!k_Wl`lSi#wk(km$yVeW)Eh!X2n=A@QU4zkzGgp*nb9D=wxm#}Rc;`x1uQV-H2<0gZ-y9r$POwXMr690PFn6PEXizW;NAhMU}=K7JaL?qTiG8|%rJfWe-B8I?=Z;Aq>PDm8p%Q8FX2m0V}{RKw=*onXQCaLD?0%R2V+Acgye-(!;+rBrb)%N!2+cu<xsER4kFc=k~oNF+X(P!)R8%ZDIAuPD6-)v!cV-KmU?OfP)!dB*i=ESGY4pn!a1bMXQjD)VJBewOIEDLMjeF4DC7d~TuUm;^r~FI&Cf@lU}Kb_Cchu>p{PDzVT(!Wq?7iASoR+&o6vgIz6l45NIBOx`&ht(gmk(11RNvt`Quy6g;qfww`lFESkC|fNR8ndP2yOR-%680ta=q<>0v;g+df8W&CVuq0BG;ODe7f_5VKUB(vo$GQx9rG7ZJK#vYBaJ9v&bU&Bdg;ZxW84NTrg!-q%->s-VY1=0=ynCgtv7sf}fuFb%Mab5Vj+O*$rsXA~5E-2Y}kth=1*ak&BpQ2+w0tfN5}7x<<4RK>AY>k`B%T6~v>C8G1bUMgi=CsPCO%rtbImpKsZ)gBGcZhlxhvSh(k5NR-gXEP@_9*Ph3?Jd={1^ZTLh#O5lQTs%Zbp4|{4W&O=dqk|(%IE2Pms|+)nV@v6|DNQ)Nr{(Hn0W7RB8l26)e;{R6lWoSBopr&R;`>$!X7MnQgGI3sMhG3aA$4M!QYw*vZKeMwH9Su0O=}oC1oG|X&_%+ByIT#jJo>;Dr;@<@TZhE__Ks;rW;~vTmkt6*Ueb8+WKm|a4iC`Rv<FIL1YrNJwE?h09lYY<6_Kl-Wm0)p&yhdv~+?*!q@p>Df@-7M+em6Er_#^7zU04iB`M?(y-X|1#!c0e5svFnDFfD=hW}`mcX#3)T-_Z&iXCkc}Br#T#ury@E|1-VU!pyCeYR(dP$^b1=upCb|sEc$D5xvGIy=eksq7o=3&7qE$+mXcph2ovl6LUc<x5B7HzHW7rWLnsz8uV072<QtaF^uy$|~MwL4q7GdRqP6J*@&pcCkn<OI4mCs2tJCL2f7>471#I-fN|?|9$=fl<5^i4Dc|PCH<bTmybYhh*J1AalGHI?W8C(|WNJs|cTwlH+OK=D;(1N|)GSz>8Q@F)+KwH`aQw{#d=_p({mRDL8SNdb4iUY4*O55>l8ZTpH0ls%(Dd0eSVpj1jKt$hrWa->%ZQ@AQE;m?o|QwUdN4(;`4jBSIladT3hk-%GdX8k8FY<;vOV*zTb;jd)N7K4sdS5*Fp5v$@yyb}cRn{(6M7HN5d+pLE&*RC7DE<dG)_DLD)BiDH0Q$d6!Q(&SHn0r;Tx^S7MHBJ=a>a*KNhZK!n4e7jz6jnRh#jZ-eX%yOyLxsX)ydkH_Av@A&|E><<;Vj1{_f=HovmIDz(X1rq-*dKu9)_G7Uy~<oDC2zsb4t7WE;7B4nv+PI{-)2pv`hA6nE=?dQ7#QV-jmRRldnjfS)b-^vcf5ckj;3-kYXfp_RJaBghgLMOXlyq^lLNQY;7hfI`e(rVv=Nbug?8n;DFb9#y)5By4L<z6Kruh&d`)uw(Qty{1`X)GCGO^Og^bucH-nrIL+DFWy{EBQKTAz)KS`;h0&qh~$@Y)J1N(}lW+Z=N-w6fF;YrP4O55u*LUM4eS86V2nw?wP>9YkAXnb0*<rIpvXL3q%z<~M|DdIG!PS4P;RlebCV_(cXUd&is)6xz8l}2MSY~YedW@Hu-+!Lc8cpMNqezI-~;a?>bMes#n5D>nSYmxXVQGq4M4iOPKh%H`nD%}$M<e!Xg<itqv2ouDr$8JXrnj<;vvO;)c0Sijgok=ldxk5CfbR%XI+JcsxvPRk!-I|M+DRlRjj{)(LG?7?ECp)~I&ISO&*sb*l7=toIGcZ`?JWo0tLA|}Wj}o~xFJKuDk;-a?u=*3+AMV>Uf<)X;#Nc6f)v@7xHuqA;<k5ySu~?tH*kDQV$meKt0|C^S0ik}f*4UBtA1=<UD4JZ3?j`%)yGoZBzC^K+xTYZxNckF-y?n9K<*bWYRRh*SP0F-l%07m&rpcsXv^g0^#{B(H9%3MD6vDI?g`JLj0WkD%SQm5T{WXgBPl3)80%W4r7<HgPk(zE{UZARJSZfU0HOGsWA#7|t$Uo#26_X4ZA7tjSViDG&b4R?r&n;>>dT&umAeqJjerKtUA36Z>SQmZ%@6G>bX&zP1n?4T9{AxxtEC7)Wh&xysfM`xo$OIDPl;vm+PwJKdI%FWDGoxYu!vCXD_9s3p78u)aFWYAO)F)rkB(5FRz);#|=BBH_?Cj(z{?`7{IqB9tY6e4qv(bu#P%wqQ%$>nq90yvryy_~Sbp{jCPx{ui)PX%@zbD7hKzGZ+@4j4cD`unJpy}h>ZFBjfwKli19!H8&POwETFSmTsbwAy>HWE7j$01Nhd@m_XR`9Eh*4Yh|9-JGREJSFkmzhj_5f6Yptgh3`&n!$I{CI`0?I4k$xDr~XW{IZ;>oSOfEFjBZ&~*2a_p}-V>zsDVP_!}pz?%W1=KZUA0p40}k92zbu}LN5I8*r)V#g4YV+M9KTjHO@e{SJ%1j(x-@;zmNij^nvRyF6KqDT4!f(W1yjhT6dpl=eJ<<S_d1}He-I&k;m$GrqR8BnsmS3pp(j^|W;1N#!e>CUq&V4NAoM$7<&7$rNZugjY~#u05^s+rc9YxbNDnc`bGS0-cQc-}K{W^)$BGa9bY)Z>J2pqoSl9^e5{F&m;mM(p{+V#N*?5vDztcbHF}P{Rh%JhZ-)HZQQLz<JP13Ev}NT`Eu2@^tlN4+FQ`kTB~cSwGOwzQBRx%;6f8vo>2z1cur$A{!~IZokh+1xNs2O;<*BZpAk_2xhV^pU{kO;xa%R&?>9_cY|7>#cfME=P%l%>e&2wpeJ106W_PfjO4C8T9>U6xO{y5Obg+!8{7L2@nC-#`ql}fV&KreOI~GJ_5ja-$Rr*kZRPHMapj(b&tQ=DN1I6#U`>tlGei*r)7g%&v1MG*@o2u+<1?95Dqc^-;P1`Z?{tYzInA#0-vktfwoq7r)Q_k;RmiGw^bB+ahBC9u1)Zni^g%-zjAmlz*>L-Vsnq?xuDOH;of<S!NW&;W1ma|t7MR$|<`R_S9$;-srPDuD-Ig%<VR8gPef{oJ)im=~5&Wsbewdb^LWS7-*=Uw>zKEtr%%r{L?Tv~o)3=->DQG{Yov0CA^4#P^DiYtsENZaCP;Gx}5n8C;2|d3GmF~lK4A)OTzq=j-WC!3WvQR<!{RdF50f=ROrb5DBUNNOj_uW{<=o*}PSfi#6#AlA<7Tcm`Co}cB$D0(G%0roSs;ar~Pi}%GkO~e`4N0Ut-)4|e-1Us62kX_Pjps1s2F|{|8(H7537&8b1jcHU%$DcTCnai|EKrDpdw-(wMgot)u^Qa<nqeu6=a|EUZaq@e3M*15;DX*PGK8F??P`T4f~w{?DB^I0a0fUQKJMacmR9<14vji~YBXSqLW*lKQfAV`@;48Adjv2U?UE&9asgd+6BWc$c$xxOemYKTr4H=%XYA5=+Nm8=w+rtNtOEtL&XzspX;0+c2D>yy7KPqrSim;hvA4=)5|#(Vy-WERgv^{S5lmspg~ad8rTl^c<yf0sMvy0G&h7`H>Sz<Vk`H)MRbwVp>330XJAYkPXy(+r7%?l%d!YcO=`=PD2Tz~LcBQE!Cc^NWz*|)_Dii>~WuS8rs46jQ0&gc3qu0_IRDT5*8m@mHDbl#n59uB%vFH0wSs@<S4VJhRg5k;!wQ7L3+w-M1xp+jM<%^4c)j{fx?vTvB2<L*DDR`pdf%wHtzXXh$gRVmABeUkhL(t?1Be|=ajJG6!SVSJj6q28D&U2SGuCs6!Q$7rEW<`vGq?kNi7&J8>>cL=rGh2H`+jy24!H?;Ug-fJh?U2kvlPDCKNJnk&4u#R<gh<iA%y6raWP<VlZF2cj23`g2W=_{sF;);I7H?NWsqyC+wrtDBY459?w*+}@m!DAuCX$+6+FVqv67!(pJXTa|_Ci`X5KJNlG0q3X0{zldk-^2@P-mW-eA}CUk5xbv=?h=PepB(EXT)hnzyhfG5**q0Y`!_d=4$&wvllg*!c8@NHgnv3wD(x^?J!j0e>^N3l_(cfn*7eC)~RiW1?+%(j<Sx0>}oV<sM+;hW7PK+ZzZyqZjl94f5&gb9-7I&p!Mtd>Wwlp<7Sq^KZsB?NM=yvMRwBYzB0{g>Q~ja>gvBK9Uo9Egt1U-8=wV?o{n-_F7{jaLFAro+bqV5doqZrwvSkEV2|Lnzje#r8i|B|_1E%3gO-v^7^9hvWN#euCmNkC7_XE&0+Mp+RD2rT)kpi20EM0?6o8zrWw`&gs;S{Sgrg(OVDv{FVvJRI|8t7WCt<0KYS6HO$Rw~)DlCnv)$)BcoAagUf*k5AvRIhQ2}z|XwA<vMqF(riWHo@7RiT$afh?p+oqlY)fM*<j>~wxAxkP9Kpai+2e6{hmd(IjfAD6s!IWU5{-(|r2elujd9JA#ZkvK}tJUjDr53@zZrBDOFXx?r(;fbsT&mxk_Rk%XLv~G3_nnvqA1h0|;^i%BLwJC$J#|GD=@xv__b_gu7a1!JG@wcJ_*u;d`iZ6n-2`Rm(If}EX8nV)l)VSujfpt@|0Pv-_rnCyTN@MJygD&wiTdA9o*PR!{P0jlQ8@Ava&7OgH3_>uV`Y?EuShEIW3_?d&Y;LJJk?k#-bHN3zc4NtcNf5Pk&BrZJq<27UFNricb~+cdAT*j1f%AN5I-}!;m%iays<)kw7#({0IW!Qp2I2QdB=aj1RxZkLynquF;bhc3`ITIXgslk7$HNb44I<@`*mBAKoo+aSMj437Ng8xn2LqlD4A+RLjcc8*oSK}ma`AGWFS1R$B}Xq_QWQ2AsiqLl1XxLlBUU}rScaYDIs_v&^#Ulas3sPHxX@4v6N<{Rk500X@xsc^;_<g!bYL&GhX#x9Rgw>XccYiYub~gxce=6eh^T3cqV%CeVk4DXy7xLBx3cM!rcgTxSfKZ&r}l<@x&89B{z4VD;QD=E%ps!<F~t~05k+I{1w)SzoH6SZCQETxUOS=Q@u%b_G%G3bfK75wf2MltXyySmFdH-~`pKBO<Y_<4LTGHPyRg|o?5|G3@z*yetI-`}O<4L%_A#l((aR-(-?R=eG)D25VMX(SulV(^Uq#P(JK%|)Ad5cSH>r*>5w2s?+X^Eb^fudp{c}Z`x2KS3tqvn}Oh@DYzcG__&RL6A(SRF3L#K^)nxJ;rv1^^f0y~E#w;)_}AMk2cLebS<ZIXX@-h6<2M$lAI?4NThX3nT5fCN_wQ41vza~h(lA%YlsXT>ljedj_@y3UpAoiWN5I{NNNtas3l-V3h}M4?-qEzLAuh7iFJz;Y#~uHGDc{a{Cwqa_C=lt^3T>Cc7@1sejxu-rmkgaHx6xOy1#OPkAXeG3WM=!1dvLk%v<@&Qc^IYR`_aKe}OK*6<LFu$`-d&H#&jcFRfJi!CPAT;h7HjMd>H1xy1?xR9n@Jk6{CWI2c%;S)06m7FsF+p}cs)4QKO;NU?@>v0`kUpc>r)__DZ`h}CfjnBuvWPrz0SEe&f%$JXQNYPLfV6_DG5GkN(uJYE$QwJPbc6j$Z6sWB^*HsLOl?~?zCa52462YCIvn@H5sB^hgrcCoGqftc^~D34UF?bYh6U_*065Wx4rh0XXv}jmp)|!n6YWt;u9vXRlnZeSSb_`gT-BM_ug>6()){+ZKoWofk%IbRX`P$T3k7)^7E8AtN82LK3WWGKs+w(z7<XbT$wxbf4jDTkcX;49McWW2JcUJPcPIn|$U3Ra+A?6_h(T${P_RaXF^hl|A33MHNbWhdh&p;}DzvMrQ@3r8oM<LFBS=BJF!{Fy_5X$`m2VK$q3*V4%(Y5>0YcIlXai*0_l`oG2l&njDgfer_WPu&H_-$}3J%4%8l8H@&LUIPN|4-!ouriDBc?hGbpMhu1-1q`mc{~XVfmdf7j4|d9F`M=pvHNnyR7KR5-)}4MU@ETMy4hCV#$_9lG8m0FFT8f`*##Kyub=|2c+V(-fH08ODAI*bVT)Ds(50=gZ;LrhPm3~Wb@4oi?@_gn>w#%7iOO$E=WaDxo8T2J$+R%P#2w3GY)Y)-%MaQ62{xau|~4H_aUbw2P}rpBTJrz{x#Ba^c}$K^ha|P(@Da$ON5!U4~u}-{CXEk>QEyEgo{B;*q{}lNt95JOdKBXit`2_$UI8a#&3*Eq4macAMy6;PhL{I*oHBfOJw_($4(pE`G7&hg)(F9NTrC<DB!h&jOaK&;nQ1zi~#s{sGMG)%+E#EFcUJ|bKvwxvUqba6RS8a&2qFyW3VpLaLQqnl&Hj(JKt0#T)#2LtzU-or|rfK7M2oc#{g(CPk^F~!*3p?&b5ip_)>cLOi&jW3Lc2>vJZ!nu@RXdk3IZE`0}P5BhEQBaln&;-|a?s!Nz#3evZ#31yF;3t_A+?#N+1xZ1C1tppB&~&D@k+zE-MyeP`{xVfsUaOF>u*Ih{1e1zMdi5NdBmRQYOx8lKC^Lj=vdgz;Q%H$zKwv6(hF5xK$BykTK3epu;Q?`W6fQ+MNF+8rmennYCI#jr&vrjV#=k-+R8Lte=-A%4Z7CJLk4BBtwc{*(z#jDkP3k)9g*#wa#lBj=JvcFR$K-E<b64NN(mw3Bu3cYzRrhQgWJPB?_Ys*qME7pUKh5l*cu(;4r~CE79Yin$|8DK4}z^^$3?xDF!ZJo+vfZcM_*p)lke^m#oMZvHFNc26CbXS;L9#E1c;gOJ>uSb~KE1@=%StlD@Y4F1%B1{=@@dKe4MJ(C`tWhQxm4>Sk}!i@%IM;&n{QuBG5u%=TsCF=N1l*?dJI+%y&I6yw~{I3?x_-lIt_KqKInEtWYz(C&4!x|V%kcpKkfhFbkSz)UmNajXvl=Yds_&*z8lcpRTJ;Tj?yVHEKH|4-#T*gOdX;lC5H7GimhprzLuIkd-+L}j`{d#IfdtD?!xo4Fc^4}GJRH6@;X%^j_F%j>n*``{AyV-@y)R@-Gz#Kj}c6KTXtA&1fOq%g-j>dGJ|G<j989j@;l?u3np?h8wA9p9hgu_aBVCuq<Lk7pDBV)(grJoXy0ouEAE*=Y+LRda2k~#!w9F#XG9)&X*uWp3aDQc3v&Xy=rAD@|B|JDX~Wv~J~D}#(=e4-6h1jJ^yS3Hd|e?_~x%-Nm7b|=m3L6(rsCG%f9U5mJ9&IdmW8J*_RSkof-MGZdnue4!OIVz-JL_ZtX%a6Re#^xpba?b**qZ%~oKUV8=14a|Xiq#E^w9A#;Wrf+Q^s3CD7kR5YiDA)2*Xp^=e`#l9Xl`<4XjDY>08QNy&ip~<21VcQ-!9U|zhmKCccmbyFTFX(-~nB`dl9%aWMLcVFOSla^+8bIs4?24*oOwv_LmC{7#w2S@|hqUakk?f;G5cUC_biQ<7u@45V4;x;eiv1^F#**m|!RzRlxjJTL^mv)LIN@Pp7hjYB-H$dAuNGh*50PIftWHO~$IP=Kq>?FBxB^kQP?XHJHLtUo~oGi{U9Bo{1D6P%=|EK0}%Lj$S%{xN<!?_zGH}*HW5X6U}Dy4<?s+xYDY{oA3r|;_R8EvH+;2c)UZ7H}jVyfNHj(u^*dXJEX>NQOw2^_~itkBhk#~*o#}}2Wg={hII8fUdPbAZ)=22mo@(Rn{DlKZAJP}z+bUJ5Ixy(Q4;2Ch7hh2+<tLJSD<H7w$|%o63$O;MH!xp_rIxbU>=Z`)9hd)y(XN9`4?8^dW!w_8_^6`Gn^fKK*(=;GKyyKv^Bx>aonJqr>qGB(`j8RdUuSN;<L>7)nF`x-IX$p7Qcq>WfOW})0=+;TxAU=iTm{fUaHTv8s@|lCph)z(w>*zR21kC`jKb_)?)FHE0JsKfB|KafO@gi*gS{N(aIZbjEH}IiZ^3m(kcnX0j|d6%o@Y`=3c62_G`%sby#2G$#&1<N|gG#oY@>6(ya$rzIU$oqQ5s;v3n;)fdD1{$j5AU^Y|uVk6Psl1>7w)c#Z@HrH<dZR*TF3<cWdthPZUglxf@D$(GQK2liXvEneHfUKWY>))EYxm62YLn`dBd$96m4S`BXvQv4P+Zq-wDN)qif!pAerd@0rNoyg;DBxNvB#b5Q)rVRk)_sJb2>udOhwlJBeOBDiJ;!wQcT?Rr4mt*?h_kFm`oC8Vem`Ap0YVwDaG~$v(=T%UCTw<uIl|v<<hB6!JDMelZ_-0aEOKNrl_}Gx#x{iJs-9!clW#xwelaSp-BZ586s#tGaGK8fudTBD=-(-^7MKB4(ihrwPAA-L$8lY6d%ff?&<Ii-$>~|m+;~Q1KW|F?v^YeMVp`BEY=n{~sI7p}tev*Zxme!~zHKv_y+V*<=<sNU7nP-XpgYU%sZyGlBqN>^^dX}Ul8s^+c&yaH-ibAv_Q3E$r^60l$rQ!nF@SCa!!E1giZrgHCIVpFE08gKB7lb`Za+pnykBE3h&r#uYos&=M3mc1Y&~$`6y#f+aJ4tkfRu<Na28CPDI&nJGBd^yPs>^eja$hJ?!=ddK1~pEDz=w~+K)m+dsMA5!6a<>sE(6*GEWEWXi}hRfvc2bL+?1=4uG+icjfa2NyIY#|x$&*GPQx1-zbk=JgK3Zf9;*~6`J3B{&GYpeh8h*}_81zi5#NgjZfC$CCpbQ~AmZbPOx)c>^Y#vJwQxn+(c9IdjAW8(-ni}!oxeJtEmwdo?Dj)bf$<p`VwTQiJVz2b)C$9Lx}@S!H3~LINxHz2)F-<`Q5Do6e{6G$EBo?J0C$Ri)+!m|A@sp}rzC7CpBgj7zjcW=gGb2PIdD#*`O(yKxD|QiX=0@<H3!klSXK~*3mjFY;dMCU0R8$DHocK!+Q5%5r+DAHL{XxdOtgK*?dPP9K`$oyQ7^%Bm-kF_cVj<3sq7B70Z5hv3GHc>OKkbomD(BmgGk_4564ddC<*_Q?-*}JWHNU#6_Tbt3GI^@q}2{9TAg#@JFEmY!)ZU*_+z#RE#v!|=PjMidw3<ALlKb%$|;2ksK`l>!bLN#+gq2Rmn+1a-9IBMAE9~%@$x;sP7s<2D2jNy6%uNw7%2XVsS{*R8t=p1l2sPIVrJ$Q(X$TU%yUw3CypnEwE`2MJ3REk@zhKUL{g;{um*X2I1Wa+$6;!$piXV<^u}v(7@12SZS7hKne2yzM46=rLr&<KME!t_{4f#CCjEWIJlL?B!AC$8cxj|n`rDa|(#ifx7Z(A{22!R!ij5nOwj>L9@0l?D)d*J|J~3%E1wh`KFi_di^T|4MPr3i;(ZfY{G_6g9vB&z6fB{rIWWaNUfAoJ-n}B7l@m75Rb(*>4w~z%ihS^vHQY(DYn^tDJC5YKuFC-A*#wvo06NymEEz<$ss0C<(u?LI&iUgWH+4CT!P0<c)0?2qLRlwqy0ca5&Fj_fEl*xLxu)~O15`oW3#~}s7dDj#b40V6RMoQ7kf-6Lj!S58F8)UX9nA)EyAJKv<S-X4?-lxP6Y%RHqF3ppa0nT$ptkFQbcoW7gN$RdKM?xn-7N1$2K=HR~VsuC&%$BBv3g1(Im53G022_TBBaT@U39lKEE>InEJCm=6zSnsk_xM%JbrBE}*|fzK7Ve4s2%{JZ{%-xAXMuRi5MWD&VcPyG!!AyG@y*o#x2PpL@0A|T|8BZT%MyTI;oSV~30u;aZ0ZR8>%L^j3$wZT0Ac>t1SW_FOt3E=ow4KEMCRMCFH9Suv!{2ks1Z%8)O32&ContLUQx}$go1y*HbcTGemOC_(S1QFt)a}H6H^`mXjD%G7gS?Z6h^_$<3B7Rz@5tI=}+K8v*Xjz#t8Skuk@vN5~fp#E~s{06ynZiNU-Wi;9pBTb<YFwNxZ1U=Q!M&)_lA|kRjS)DHciK<#qg&b4xKc$nvtUnOHje#EdHCg}Lfw2xW}VTV(rlJQs19V~^j{A3IUyfl+R7ud&0cU?IxBU&M2a$e$ZkbGXz&{{~%7O%nro?8a5qiMRy%=nbe%p`zs%B{kG=rAP&kk#S%BbXceBIRbFe0e}IUv7QPx2kFVzZh%+hjxe%i?PK=u>NW$Vd1O_&3C@i990W42)((U+_jzm5Rgm!WS&wBI3oQc?nJl~Kw}y`h9FF9PKPSdK5G0`7$-+9v?KR!asER;TIz0oSYT6Xz6sN7TiI79fp*G1sk69CQUI~3%sd(Po#fIh~&DVgfcXM2!tefi|1ITXKTy$UswmA(Vf2|ZN{5a6L=g4`!on{-Shv5QXovP1p+GpCuvEtck9`k|09vvH*G*Y9@@3A_-D%ZcyqqQc|7gePVonk9|KacbsjN_{6l2Dt(PloDQil{p}8lcxX2c|+^(Th0mUwKcl1*{i}KLdyZtVxl|++pbZ9AQP2W=d53G{VRFif#fTU#4m_?cWmh*vZRaiN-OCU+EYGq!@?Tye0dxi=-7QBm}m4<_h!!HoEn+jpc!0fs>{(f$sMKvQFM#=vR@2un;rugs8hO9upVZZ_%GAg~Q^SkqE4}?(V!KQ9j}sJ^Nrp#0LH1gLQg7Bh0hRnA=M7{fHvH(=~?cd2t$7`oGxjbgrCtJrL~@Bef3If%7HV9_bjf?oe5l@;+TE;LuPdiG?tmT+&)0yON#olJB<^onh^<1Pxf)+A&$C+fnLQ)rC(^L3@I@)&ERtjm+vE!2z@0eU0wfal0lyVPOpBU8kLwIl^@w57@@Wdb6H+EW2ohp+{c6M<<hjG!CV{0w1rB?f7fjjf(4N$`OhvFy?S8V-jwPZUO}k&w!A5A$N{bOe><r)Cw7alTnTdO1CUw(JK@42VyTan`vj=uMu&-mi+KF?Y3?KPx`8g$o|KZsEwT$a83nU!31v-2%xqNM)SQ@Z!8KnjkQY6dXs#eFeIh`o!mNi+T>F21kb%h4hfERA-#qaMC&+17UZA0$&zE<h1LvwMVfjSNz@u2KA<dNg(GrS)RdV3tzo?rECgkOm*{)Ta5cHI_5aT0rv<+g*y_uRGH9dAmrC@W*BB6W&T;P5ND`ez-Em!{UPWklC4O^(1BiqwOa_wUC#1&iq)>@^EpNLG!$-p*|2CC1UWVCDpe)L<hvC|Evy!G|3GcB?*5T;+eKwD^nWzxRrYyU)w!^g<xB$c^PH^g4>Hs&izY_NVJju9bmaM2lLtPxXpe!+PqNa=#1p-*J)v8q*!6-4uDsAn2*?Yw_LMERrJSjFb;4dV}4D|~)xa!#f25wrkOoWGt98mhhgH;?pQm0jh5Bd)PN5ntT=y=BHv^AX;(d0C8SSjk)eaA<fGknS?KYMr}!3;Vwg?7PzhRYu|{X`@!wd*u+weKgei*Dtke!4Dlh;o8koad0Sw9#j{SzTx^8H0@Oq;z7=G3}o^2GE($Dz`@?9)roa2rzCR$#x9HSNj`Dzm#fnjwb<R=t6t4Y!oa#`N@<t-N_S*D+UaGRm-Ts&~VvX=nec@YKR9kU24`g=0pO9xjf+JJA`yH8P-NhiHm=L9@DXBh9`I9h<4^+YgJNo%D*HXPC?H1Tm~^ffa=y1T(E0f%6hYD5_=WMV4Krkij;1Uvh;=<LRN%xelgrvuUQ1c6H`Zd>X5TT>SWB|24Tt1g7S4LqWIR(Jy_SAXWoo))5!Ky@?I9}Ul?t<x)V*^tm9t>EF{`7&}RABTp+?jRi4QuRpDp-8J?`k?<5X6{|{^LSjP+^LE(cFkMO%wbKoRlYEgKBQR|JX_M*ve-<Hz7`h#UCfs=xsEChootQ)mrh!G|kdk7q}+>c%Gb_=?es)XZ}O-=O2tK(3HJh!Ggj(@8DA|}&AR0MeG%&Ww;&p*0~Kq>(lOuBz^TWn@Y8raTVHEErbnPJGrmU?T@<lvTdnIVo@CqPZ?_52+D?4l|<O&6NUC1IyE2kI@{i#yclk?w!f+`FO`$9s4XLM)j;ou-+E=2F9LrrP~@`8K>mmv`6G5|_tagt{BU_BqU`mfk!sbm_Jw1zuK>#NHyZZ&6siQ|zD7jZfO~=t2^;4q-9~(EqG;#r*KDC->|-A;;Adw@7w`q`kVdZEbsq?c6EULw4vc-HZ`Zm?sJ-F!@T^(CiNTr+TXG2QLV`!J~J2gqkKD1xsq1LPi%VJR79}R4I{-pBy*D=iXC?i#?d5i31Z0jiTVnc~U;#rB~YOBhzgZ$GYGn^vRwU3i-va3g3SqR&sm)Lo5>jeRI-=jld)Cy8XuW_s>ax0VF@q(xe-t3+X9MO0R?me4#3JtlnNiFQIpK$9DJ=;rxxgeHR1^ANtXn_<r))<%+^MzK4tXTE<a0gbOZk0P)DUg~y&i<$aAn)||em>-+3FXd<FgO;O}^vwKVH<g&=-^kd>Ut^PK#1df08*m35tCJDY>+WT(zA^Ul{t$;}W^S50-5Z>fPmv1rK;9llgH{~SPGv8oUAbzBV0$LC~HA~=f#yK#|P&2HDkXvddD`vu~Dz2)kD*ERF=|OzQG?9#J?YZCO+YR&s;{-6|!NErc2Z6t0_@ld5_Lfp)OUAzIM(G)5n1vXA0WSkM14jeZgrQU_%~FTcQ9-5nVQ5%)u1iyg?cBngh>mE+^}enfc5S^wGKr`i4~3vdje7)+CqTGjTtStto~vunMhPyv<))5QskhZF`?{BZalD}A$2AoSci;8pXO)+YX6(BaDk6dzz}*aEx(_g}rJHdv*e3uQkig>BQt4CnNp4d5a$h7w;pie+RUcVpp6>+>(HUkd61YFRZXPxAFucNWJYjX-xeFG8Mteay_mRmju73Z)OGEhz6)90IzyPPXmfas%ELatQAYPk`&X;nVVH2^U^F!A<@4jo@y1kzA)SOOD#DA;vhhRQ7qx<NnPerQZl<LtGBii-tnp~re@eu+<=|%1mCO&<7EY25Nsv9hO#<WE*tn}<C6Nkf9%9Sg&8J_d6C%1d)e*HM|R;K-?`ZCO>>Si@xnoLC`yIOW}T@;$-i(>tTqvl>+FW~j4eY?6J^A}cjwaj{Pe<UZ|@4qg);~}~YV~Plb@feDTY@Z_#b2SX*sc5notJ`-$Ne~5j=~NuC>Jfg3E|MR|l$a5yD}`R8aI9>RB%OrKPG?W|5tXEFE~E`oKa^Trx~<B~Th#(Z`vZP1iKOAr-m)90ekx0TA70)yf&@qJ!>GKn#K;-k8P#pOCpnzim$$cnoD||qx0ieDjQ#<~N{S(;5_1Jb;za~iAS=V43Xmj)`nx}dAE#ZF`)&OyouXata<i?bj&+a5?e<9rAM|&xDtvqpiKJt!n~^nE7^DtzfJ_Bd58{9zkn;CO`I&Wem7u4JAD`lA{)p4$2)ci+(8Rnd5J>zuAkLFWB+_-#wm*@PK_WHn#+9QdnLee@i^)9T=ySW4C@e`(Eb%eo<7;JYL{8Fq`a}#lUgSu2#%&ToqI|bFvs_qdDJlb+wsln2f#%c7Km!d@Yye!iV3N9K-*mf2Wb$Z89kr71uPB!3D+-QGe}e57M-WK_c#%FaeD_Iy2qXbM1wC|)VOWN)R4QlnTI{tfo~uCuSX*cUmd93~EOgl7fDe`&e0!D8IxC&p<*IcYIkn(h@wiAx70Ye%wVJ{5tk6NorvMB15JNF&G|bjQ1gvE=+Y1^R7&C9MQV@9)1I(6zLk}%Hg*y#K1|}5=kTkLhK>|}I88h^tM5Bri#1WCU3M)i<qtGLntk5Wir6@9mNYaG*tPezC5FA611D-ZGG9fVT&K^IHC89o%_<cU3=?i(*{yNsouKi|HqC=C~I*YYTXE@7Q>vYDQ*4w7DhB<4wjKdgPooQU|ww!fYrn#)^HZEIjIon};HLPuRvzfj*XE$pZr*T))R$uMfF1wf8?#+19?A6<~H{&dKGtQaQId4{LT-IUdxQn~3+jNJs4c|{O@0}whaHloA+1zP*v-d5=8h4q^_-0!78xtLx5m>|I_sICbWSzCW8T$<o5w|F+&kpD!@Z-2+1H6DODlu017udb%%99GHcILAMD?|k@<cs~u-j!CN#=5ONqF0D-L_J0*(&V{Q4_K@iAp{mGaFD?T?lVLSA2<sq-Q&RW1^AY7HA)p-RV2c`^8Lw0$@eG6?-Y(k+}kv+>onO1rrd<fHmz-3z1pqWJB)$XdvD?tXAmQmq#4^;&Th8znGwN6N<0L0QsLi75{4X->}t-xN0UE!occ9A7&^MFu!;z&gQm)nnk?k66G8v>=pKv1DW=+Xae>jTmOn%Dy6WG@uuQwOt7HXwl&4*glZ4~=BrQSGNlH$io#_|((MpD5DTbiUM;e*Pi*nye<+v^-^z<kCyO+{`NxV47@&L~C>sNNEBn|Tz{)tHa|Ep=W>lSA?>$XbBxurUDeQB;!n90ywL5(GcVP1Mb5E+&`tWu?qKWPj-r!>3xCS8@y0Ko;*1_~0;p~Fs$lI3}GG=(Xx9pgOn&h@s*lX^Hl%W8DgC(aFNJxR%u^r@*Fm7}Y8_4~_3`8s?2)USf7yM7*_$VHzDx1XtF@*JEh<zXAU6e}#TQb~lfN6N8h%s1>~(~(M1ZL!C**42d-o}!%2IIio1=Eg*a#|VwA|HDMeV(d0w%|B3NnE2RS{|yl%HXNj*L`6|6gq31sUY?KRN40Bl_i|YsrqRW^e?CcAc0i8J0smI`q4)_u_<~3!dR^a(lygG1C_<~7Ed?NahibLbv2?7xf6;MI$NXA1IboonffhG}DhCAxLMm`bPDPSG!w*S@AM)P|2Qcy9sa}Wx=^B^2**)Eg+Z!^1Pz>X6#bT|3F;>ZUPS+LJ7dw?$=cn=mBr7cyj7bjVILYBM2F>I4@YI~3+A-YO4QefxF_D6?&U-?f#kd$8qJDk8PL;XUo-3%!@9C;MvkWmjR_5{0t|MtBrD9JWk%ba^%l&*Gzo??Hi@K*L-O5Gz6)g&cU$PWIPLo9X6B3D3(JF;~f9WU`#^k2jGu52a9CeZGMP=EuxJd#-kFeuaU{_{%x>q^><dg2+dnO!`qdn5A+(jz+WaVJGN^4uE-N8S3>*R#2rI%vlr?^M8#HSbmKcr%lzLt2<r$Qg{P#&Ue4Bt@5qM^_ACmyY<mr`g7QM#h29#80k{<7TX08c2$g{qL2Q;2zq@|B}N7#;Ztvrv-1ko+mEY(^0g`Bo{;VM>BxwW}{n#u{f6wL$1bg+ifH%UItsm()27C1KB`%W4_xoM(r#&kaUcQGyBCau|2O<qR+`%P{6FOz6Pc4Vx<}K!G&=<>`G+7?y14B}GuAnFd%G2C~6vm9nuxL9oU)TObdjO>uLGlwjEDI@Oz9+diO|Wf?75?7c9qPh#T&@?}MVH8!Ks;IvF<u*KZHSMwuK6n&&EZh(}0!$C@vARTnit1w74SK~JCLDE8rL=mG^(1&(4Y{rrwO0(<QKc7*==bO_bKj4W!0V|j1S|LI4%XckH_64ZKyOit;l3G?y-sM!w(xTed>j}wv;<|W|^!(&`33&qal(F(96i(%Tn_$O&F&e@-8<q!^PBKfpp0KPDB72u$my<YQSIXp1l(;?lN5K)`1%eo)6v|P!07&(n!}r1-^eYICsOreqkdM?*$RbOy^Zk?8obPkK&-wHJPjqZ-Iyz@$x{S7-@|1>#&Uh+oU}S6=8cxg5p2B2U^C**zkB*EH1rQLDNr9oK&?C}QXr4j;kx)pc$}})&n}LDB$R?n{1dM^!WDE@)CML5tn1FQ#$7Qr`!2yS{7@KB;3?Pi*)@5WI@Zkj-x-G*<fP{_&K4f5EXkfC<1Q@8`Z5NrgiUX#1cI8+^n3Pl*nMjcZ7MGLO7OfULh~R>iS0qsS3a;3_^j1!EwN5jwZk3}$J9KKelGUv;C-t(+Dmlg6Ex9hX<hl^q?ge8PAz3c>m#%nC&qxH4D7`2kzN{oIaW3{LJq9Z*2uVt<wp=p-4Oo<}53G{iuo5-l@1+7-8+acQjbM6|de^Qz(!P`4{>!6ah{6|R*IBEWU&?92wK~<<I=0nb8mA&Sq?UNT^_E-)R3#+$ZAk(`QsUrvIFyp-1ATIc7bSN`G<i%&9*;ULkqA^yNj;S3g(4N31W|?^(BoFqC}hdWAHQ1iQYHTHl*yAk*4*^JrcBCRZtFn~;)sM)6{70#ozD|`iIJ$~Ee^l+l+Ro7uUsnm7g|16{aRbGzqq(1|HWl#xN5HPb6^I*_~;nnfsqU7@Sq1Q%N+RDWz1s1=}zm6U7%go7n^Ks-A4uq4-ChHBQQ)r0Sldj1vJc{VXFqaEr7vjBhVrOA7Zeq)o=zaP8b2-989o*0Ui8?9BKe<I5Iv)d~7m2vg;4=@W5z%BLb7LQu=zwiCX;zwW!v8ltY3ip$a#Jp9+y;=cLt<oG6MT9Q5K)k?$K#np%QXdrC;zp`dWr6^ufiP85oTD&3#>#^r+I0!0<StQRB{BcbHK9fc?xL}j$=#t-n2m-~d{Pvj-y_5-x6Uj8H`q*FmrtJ1}HYU%z#oDlr4s>(q>{G-IUfA(0VF41#%q0;a`104J?IpD#vG_X{#tVo4~MZDZ{fTd+JZiaTj2rM?p7>Qcy8yKz&(E-&Oc=|?*vlMj7U6s+2)jLfd#i5)yA&UFSw}&oNhT0R1>PnW07#Jhd;LPXzKI=ned~UNIWoz}v>av0w8RreZE=xL{t6++~A*=wbwpOf=S*&?T+8LX1iz}IeLkgmDw6CC2lpq{e_)+C}@h+az{iBPX?~;}x5heun(a1a3T6{4lA-Q88HAaH54)!E5Tv{XPSUMGaN0MaJa0bh+qnz}}9%Mvg%V>-hQmt&<8Ir>=d|hi?8N-i;qC68ERJ(2kXEtQ{aTja6#GKCM3JIL+>l9a<eJACv(+fk1u#Mkvi=y-joWrOT7AwMJ1OOBi0D~|9BtS?el1PMd@lX|hRAft%$xr2@*eFR;G^Y?^MwtPD0T37n0t5i2qfKaqC}N?4Tu{Z`7&?$X?F_J2TP~}tUvlT=Vc<@#G>Z%EmOz@=pw@U^%{8lhDozc=hlQ0I|I^2J^6za1wRrJ{(ob1bzG&(wF#5>!%w8hacxPH;cjRUtg*@Ev(1bQ9irX?WY(ktaN4}7TXvC1%-dh$o*SnK!zD9DJ!Jf0=X$y>EM9A7a&?l$oIw2~=3Wx*Q2_r}{Ot1BAh_&j#e)KTVU5bz58Hm^-aLGF?YX^p%Jj4?gllAcG#@fEhLHIl76yZn$!UdWbcS}MJR2Cp<lO!w;Y$Lpl@_q9zCdLLepvzb24S)@oa&@IIGhvJZQLFh|93?^^lr)q@VS@RN0@<h2=AW%}K8Px{?j1R5uB~$!(<TdM=BY_}g;mfMm9R!gviw_f(CgCW#D`)$UGa}1!TXm>fOag`N(wF9DilowGfEs5xo(GZ0dXj+ARiM*;kfyPbw}o>L6x2HlD)Ob=|seQNtNrF0x?!IO<TzB0M-})u@dw;YbJ==FBVs^JPycf%J5XEGv?(HQ`r0J*~Ui2m-b}!jT8?DZna{m`y*wsInAWXlC8sE&f!^|<~er@V>?^3ZQrZ}Ill%_FK19CK0OtJpOdl;VYwbgt_h-akoK{Ha8}AvlNma6jg17BI?7DycojWL-eTFl0H*J_`C}&^pzxN6{Y`U#st#IhGm4kNukVyR(gheOIvFLm7`SK)J*flV*$Bkz7)W>WQYsrWJEq$c?qVOZ4MU;G9Zg90vb?bB3~JqHcVuUy!~LCD!#WbNxQpbbv08|~!uzQtbK%P8ivX!U@vfc@x_pN~h2#tK<dImyWQ=yoY=qAvIjxcom@Hv>@pkCsKhy-P!ytzA125G|ccLN~(LO<0aOa5JTZfkbR76v57Rcc0n(J?IJFBqdB#iHClBgWJkeSg0h3i5{KxRbe6-*hix#dspo<1XRXcv8GZIqfokZ4Q>YBH1wpNP9m@^Yj<B#9NV7{VFiRlFE-HUfA2QNZ{hp;Sw{xIn^O!t@jHV{N+Bc>&xyC1_<T&x;DBrg#)rC4rhcTaCWZ^=bv8mtU~F8EFQ@b6t1C>x}ZaEr!$8+PZOsh9ryUtOaS2JkLDeoZ_#DZxUMh{~TuD#s7zuUq55zNAu>)yWu`y`C_zgIdH52mIBNFfN<t%Y(w0(Uf}_ga<m$3tLHl^_({0I&KVAo3EdU|F@RX?MilIVvrL|6OIUOP`GXzphf;<|a}?6&6G%lE3$ujV5Y{qSnxoarMx@>gS}!-d;IS)cljkJrL-vVJ$EYN#;LO@IOs;&DPVy;uW|{L3G1EYjYEbxdt4c}_$B}fR&6|VlKQ9QWdPBTwqRGMlWN6U$-t}!>v}iW%d|XSXg+U%2TDw>m3h4R81vCw3&hM^8kAi-faBIG%B49>omOixDVK2kyI7P^W*=1kpiw%H$!zE4WsxFBe19aUaz<8;`+7&Iv_K$RlwMWFw6F-eatTJJ6W~C@i9S@uV>1Nb!e2_p9SO((^$uJJGT@E8sAsXw<U^d~Z9(Guyk<}p#eaCh@=9fCj)I-1yo>U+cvw*TyV1ft+qpF0$x(<{&;WMRY1OmdBK*&6p)=_a*o~y)Yn#Fj@8l6z&>H}qyQ3g`}M#8<R>NPi+tj+l|CouuY`@ID3^^U}&A9Q4>@gcw%dNW=6F#L-dRXJf+p%R2Eb|{MK=B7q-i5k-1qny+~PeW?haIa2LMR7lU`z)HcirT=9Ff==u5Q+eSq4Fk;GtFZ6#0=K$AQ}iFeu$b~(A1``<RaPCYN2&`i}p#9)_}2){#|o%p=bakdD>}46zzAyr;_^l_Ft<NUV-}KlpFZ68f=oyM^{F#y~8+J$*F16**{1NMBQfp3Z8v@i0+I7KA1+TeQK;AMA$K+ieC=!5}?t!+yQAPQjw165uu9xL!W>KcdN8GN~+Nejacx8{h4D+YKVx!r41=yx&W@V{R55*oHj-h+=W!7P8WoT8v1mU`A|~ZZ12E%5ir_IFT>TY6)cCWbG@L(1Xz<Pdu9%g6|ztb*`88K;g{yFEb=pkY0V3&kBeVaq2>DY?BKzNegE_1f)<+@0YccEXb{*9DBPJam_fK<?~}6Cp?o+{$exb@JtQRSfiJKTP6a_|*i?gB)pX!}gf?wQq?;tx`WTKWSJu!eaj}|lG7+F`&K;u{C*d$;gUXAb8V=ePcLM~Y1sg-``!ZqTZG#x}Uy-E4V6$?!L0uc=m$Yz2ynG4F+b;`5MGps!dTfLMb?8pMmEc;W&;_mxap*H?5+OA(c1E39O7Ej=5=0sV=>|qDUkW}$JXG>f)exP}x5K8~%*MF0fq}A=phL-rP4rh7{ILB1jfbSD`<(3lu)YAbf>`m##e8TjmdRc|dVurP*eyn02~+*+!!|xp$x4^kQUXwHqqM@V^P3wSOUV+Ei_7cOeW}#6wSMAi*&h8X&6?Lpzq}L%7;46>v}1j8cTcHz8Xw9G@y;nzcD{HBx|4dQ$KPWrl0wL7<|HZF!%{3<F@~-e+q8#lt=$PX(O4xw$9pNOO%R`!ac4EUlP+F4(llw{6AgX*rjxjdD6#r#B`mQ5KZUFp=X=LTHeVi5F-9pB%9GorDWM-w(-NU-Gx#|fdR_N7jCg@H4%f=%8kdwOD1<cFEV-Cb8>4CLas`nTfLMv2u^WabQj1r#kAF2_<S`p91~@Upt74!gfNV*KF90msX#+ci-(B$~2c!{#1T=-I1jOKx2OqV(b7`e&wkXbWf=0yhjYv{ZtvvTfQG_mldjOy&i;bu5fyK&<55gW6O-yFoE3?V4F-v=ESoGWU`qcy7CtTQw00dBRNfIR&;u9`yjc7t0ESiYk%0Vl@MKx-tP0wUAHe04Mz8AElB_WUox94^x{MvO1m{Oea0usE1=4Psdj+DjNtP9E*KGKBI(d`awiHegQ)ZL|MR>H6aDP%ZAcVlmP69L_?DfY{z7uJXxQok*JIBN?~w|HlL2YnIp&9;s4<91vpyL1vaBUg4!M2*~Wp*@}cExzn#lRw2K0^>4@@LsTL+NP&;MaiGTGLS8Tgy9e3kTM8Vs+I*hPtWfq95>qg`K*G<88}9ka({l34=D3Hr*q}#l*5-PKQIbJTtvat%8B5bNl$`}a=)6?@FZ_Q4?t|TLlD_qJYw%^s_ECUbY#huSSKha{~}FPE{Uxt5&~cjmP9K3-vYj#SJRsAvQTwPp(yD<Xsn6C>+L@>Iydi@noU#>BC&*=pxD@<PCIP-`4Jux-E=nW*oG>QCNeVE=iM?-t70=QEhpxQKfu{{d_7MqSW2QP)v#heR_2LXBdj8kgW~#b#li}C=(#Z+M&o&+%)_r!Pn;;VZ#q(cJj5&=4b*2x&zXOi$du)8@lSXeq~fdTI+oTRfIk-lTf8Gg+mB?}I*Bn^4;t;QdcWqd-*~l$=?npGq`HPM0CYR8Z@1sgl*$zlsaQ6S@fpe0*3>z$V=nykNvdkA#a0C_-r51eOwlij3@;fQ#S}cr&|!@f`==M%cc}y30K{ubOqpkc6Q~9HL+YuRK%wnvZg@0Ya*2o0kPPf0X!24&=&~Y@gJ4dek7yi<wDWdK_WS4>#P&p$<wKu*`U**OW<QM&+%tt}Z2*<lLcuE|T^G2+IWQiu_5$~H*xj;1NlBNUd0fSyl?cz+;V3=bBq^`6EJ+r_HA4#mO16c}GXIXj$Z|5MgbIY5jNk<dSzejV<+^f(&u(6rVC9ANE2Q$0QoA{By#3#}`xl3(9_J?{$>i$tHF7bWEb_Bfw*Jp@N5pc>oEQsp{IaEZse{g?eLYe68s&E2`??iVw1={Xt6|Q1-pnNAp>Ta5UvG|gD&A8{xm97kvV;JvA<7F=LdjOV<c^<e2{+x3phieX&=k4K5vx0<N^%mExpJA4DnUZS@D#PU8`i6waBVzY9x~z}Op;!k$_{bO#}J87#BOX?244(+5GKT$r3i?ehihU8MNq=)6>uRg?_@q!7VTE}5K3g(&xs43x2FTo-h~dK(;XB6%sCPBY>fLM&Ebxw`ct^xJVT5T(3Uf4YF4sC1_HXNOcA-jnpAObo05f`p1b|`S9z`ABZLk9tB^FDwq_trhs1P)I}Vw5la!8un6BtyO%)Bim|^Dtm&81lb~2^j4|tjAADdS4fLTveD^k!6QYj}XE``RSjENDY4=b3RS29V_zAQYDVa+Z%3A@Rfk@|!)$Y0F9+H8TPD}-kk_M$@Em8d~OU^L0rRIbIweT|wdW_}0$il%pbnj7ROLO@3{1FqP9=+$iln#MdiVEvYn2vVZK)nB^F89t%^oLsi<2r<~)&na!)<XVt(0ADMg3X5MKpt2ESe!g`e-SR*T30wl{C5JX0ZYyTKXdHBjrheI75YK#UMeQM#sccuDwEv-rr+Abf9YHP?FTohjB5*WF3Xlw?uK28ikf0nKNeX@-rhF~s!osGE_LYnQ9HdjLxaEm;5=r*>IA4!H%6ydLmlprz-FWCOLbx_`9Yr+~(tlmUPs2m!O7m%{hv8bc@ZPLO3<&1P=bz8$BiG1g133Pa808=!g;3{2AMEZNCs%MTKzABynti#ES{kra)BkzrWa6N8zssSzGx8K+4BYuLTb!a*GFtZtRocUKoW@t;wC5&82}prbV?E;Gdb<!T8sEep=o!U7tiH<XmHuW#T0J31mavDYwXb>9(S-Hhc7b6k_ftKt_ArGk^%3T-EBdk6B<e~I<!XIb0(J)<uIfpuoKH?m2dh;VH7oifrBl<8iYKX-tsNvSl<BAUw?tO@E|>`Zmgw%oIGh%-&EWVTeNkheNB_O!nWw8GQ@{)yD@9F8ybztVC>isW?Xy790yI1Y0GWpKH8CK(Zh9!aKc6nCG+WK$_XRWB<XNA3GK|jq?^nblU2+)votYF&>m6<Aw9l5a)4EZ)-pB9*wm!hURDevE1rB6IL*RQ{QSb4Mjr|3O=qDm?e2PFnDDvKVV19Qww>qI(ZSM5Y29=UWcv`{$AOFRo(^(^YnISI#S5n?=5D!x*M@vRH)MBIZF>hn%Dw9P4MFo`jjm#zkM}|mypzbfj_+p&26x~a0sG9$B%>_N6vQY!oPMj#Vg9v;J8o_PAe|)})*8*bF$wbm><Yo1iIILlGrnE$t0zH)Y>V?08Abj>qeh{9h$9R?8dOe%MwT`^&BNKNt!1dk4pL-f{?>WW|49-DM(~II{4Sh+xr@RGm`U0WAGC=7|<ay2V7lBqoAOMB}z<s&@^%OSL6ErshvtTQPR`<c-$MRn!Dwupweu*Y1xf;64KSovTWH6&&?VBK)1W=Ine00k(G$^z{VcbrS>ix%l=8br=<)Y}Dlnb3$lVtrH!w*O2GCC>}4H;OGO|$+O$L_Gl;IkmZAF31LZ6O{S;L-6Zx}-{(NWS5sSQ{}L{Es^wj7OOsRdoU@8Jv8p_gAMFo_X0>(X+^|#jGyhV`bwZ=d!Vy-fnnT5aI9rj~EO#-CjE5KkrTL9XI1f&yaiHH_^Sl^u`sXg^vO*GDuBWw@pKq-GPf-&{(HcovAGiMRmH&k)pBBqi46?o?eSjZ7qw-AYLO=8UGqnA|*^vUj|zX6%TqpD)&zxkmM<WQ}lQ(Bf59hI{Xq2VUORV9MMCz4_4s&sKJAm59-0IEFt)?Q}1n-{vPEYpM^!}S49X0#5SwCBD!K=f!M1=Cx=G+8#K57#B=}`!OCUK0Xv66nJdh1IjLycc`q)@l&)I+9a-6eg_u>s6f|Fjys11dViZwnPo<{wF(tt%h44RN<vCzog-ly+2`dv*#p$e-0>eW-p#bli>+4W8Z9Ra2+EE?X2h_9x2p#uQgSl~gWF_!?bUkjF-n>GVf`Q`O@yCH0j$WDX2PRrgq`xbrFiVjZLi^Mc@tSiSnLW<^$E(43d38y*Q>KY^*@Gl&XV2fZ^z?bzu6@78PgZq}X3bne04(T|d1yIpk0>-;sW`#$c95_ARzl73%6`oP?d+IUPI(;6H+YF#{Owg?xEN6S)Uf&W&G?DlJ;Wdlhm#^q8d?dwm`=P*@~z`0p^E3)QH1D`l7p_PugD}yC;AbH5;n!(nOX*k!qx+EBgsa#gpr^wl6PE{`!vH*#*sD_=E`iRMlYC#&OxvXBGA)OW43EiK%DUvusE&WYAn~mV_U8jAbiYS86<BoEb_7P>bvMbH-+#lp)(h|m<4<4h24iKD?_t-vT5L&%}uyPKdH&o?g&T61@Ud0!17srkrCYS3@KD7O$qC)yxg1Pzs6=RGnH^V?L8m8m_@z;9)YaEydbI4ouYmNv%nc<*S6x^8gkeH|6vmYG`W)LR7b<DqC|GUy&Nv&>nZp6r%Qy8{9UytC0Ht~O?hJ1ip4LL99XGkkt!vgYy0+|i7!eqZ4eQ1HQ0>c7kACB@XW%~Ic)f-)w_#snKW^!NZi((5KRt~>tqlebz>ak+f2VsH}}-+Zk!$U<(dA3r8*RyjR@E4!c63ivW{y^V<9>f>w*f!z>p5dam@K@2U$i{Jvx_Wn(_hl5uaG}<8&dFM!Wdi`}=Rlu)VG43|eJOcjX}^TB5k@Ivon)9hSogW*JyE2?#5s7!(7458EUYp_x<|xX8f{v4EiJfC_hoEA5xH)at=p1Bs@hY=PJ6J@X6K&M!>NqPSg<v>k|9bxOuUp|rT$Y<Q-<)cN~MlPb=3a0F=*XfmtxPz&x0U|!xfA6auqOB};wx9Aq3e8A(Kw&n}JGDdrmEVo(Xqd=2_<1&1ykl}R3^G<cihg*RO_cE!xBy@efY8*f}0W*rw%XN__``dfiK+|DJzd#uOP^kr8Y-rR^I_SC1lCm;C^p*R1#N<K^V+UULCU`X})Adisu+fj5+Qknz*GMp-7!{x@%z9_pM6q&VY|j4cA1{+8o_~%_^mgU0a~AggFli-N*7tr8BA^ctn}IL(0RuHGbRliHz1;IHSkFpW@bQaooXrvJs3I7c(>@weYSVS|<!zz5bVgS<QWvDSC6Pkb09T&C+ZdMxh%+N38_+--S^tzbBlS~f4a>qaH;M0A?-3x*z#8i?*Y;{#wg`ZlTw<0&sbygv_dAKJ0HJEIIq83msv{XS60c)nGLE%3f%mZD+f7nU4LyJ1A%&_%Wcpfm#V#a;Fvq6H7Xwf;YNh!)&x8<z?P-%U+9>j&{nB<J*EUxwGeWMiAXWuwO%XI$D%6X~F!<YyIyCbv9Rkhoj{F%PfEN#8s)W#)7>o53_Qj)=VM#l`z`eko>`7?yGzRmGk#Xu%BiR;!HOPh@YX(odBG#O3h)E&E)0=nOtS}Qk;*HkaFG%Wxwg72pYaOk5>CFP0sknN35V;Q{FzkDOOIR)G5Xy;{r-A=q9G)~4C(N1<Cc+F2&XE4gNbIlP#n<J>%N3I))?#9=<ge4=){s+1wQ_Y<XVH8qsYI1KnQvpujkOE1z%*S~rK3sO{ZqS*)2k@ac#85Wg0`tH?x-Go0a<F*!xueYcK*L=|30X)<5C>qql_M);-&4>JO*}4k{Vm`>a}}2`rbi1#DRbx40VF^$AzyADb{#-0tQ!|iRh;opdBp8$ZdL1N_@XfQyj$j&m!+g1fNk?gsqg5-Z>s^js3EHZMGM3%0y<#J((YS6&3K1Ta(&rL^xi(y4S@Z@Ei1zaXssDs?$9o9pLr0>Z)a|Qn13t+Xa*uM$?PNszl^G7mXSWa?1p^3o!!p+7eCV;i?JcFLL37V7i{YIJ#Fag}#T<H!&emk}&;fYL9$hsWjQwQSdwqy!IVZeIA`YqD6(+E+3k5D@~Jo0ZH=tND#7E^0Ih(a1})!_}u7@Zo@kKCM>L#$1L~^*SKL=!1h_d<iYG}t=GXQB9(3iX!*7CS9Fx_+0t1#ScjRMd4(`78-PbgJ>`g9RRVlO*o2c=3y#I={LYcJTsF0kPC$%NIPWb=Q?QswhNDs(3K%(RC~in7F<gJ5lxPnu-~u1^{S(s(|D)BrsmPiwLx(TszB$%48<y`jyepz00Ea~Q!WPj5eFX{9YMl6kRt~2Th+~DoEFf-?A+zFNau%_^P8+}07Ay<a($}Zux1LHv;R5-1r4g6PIsXSgv^%PW2lTn+`SX)(NClU8{M<$}fhtP45Ibg>4~|Xwxn)X*2VfbRgz;Y}FQG2@zXGelvsFpYap<9$2_8!zA+Tm1eI}(>qVo~xEd*Q}>Il=A;Q089f#RaexGNQrKC?8%;CzQ~ZqIXg;T3%Pv97FPaQkQ2>zSay*%Q}0Lv=AK>C$GW<%l7*BG!mX0LfgL9m{4FNU;N6K@|@`U#X;#O2!pFM6;OXYQt;x1|AX!D&bX--@hNw=4!PfFW<J3|LMy&xkN5uL+>o|nF!F{qnT|_A-~$c{49tG_77)y91<!G1zuxS({=Jb=@^1|vjL3*_H{I^TsaE;J$WZhtP)$<Pz#OXb<aoehpu?^v*;zPl^lWp@M)&%3eNFJ&)>`QaKJj#rcHG1-Y(fT8Y8aI^5BeM<LG$w;j3VnRID)cfZ_i)TZe0OfU!8(t9ECzli3xQcX#b;0z`tYA1~7pV%OvP1B@_rL>rcU9gyHUfiEAFXo&-DU5;a!YvZEYH24R6$!~=4zAsVP>kd!~11~Zi7+n5Z-9VU3xJexi$V3NX^Y~3*i|H5yW4#M}7@3nf56I3J(Rav@0`QNgeC8ZRGLIAji5D^;iilsCzV=)t-Qyo<PEL9bo2VmaNKI2!oXS*?M+~X3J*#))E8C`E%&b;yi>Nf|js_u9cDnqRtWO7j!#JNXz{p2Gy6gmOP*CWMlgElObMogWBQ^F2qST2r&vnrpM~}T%9yn7V@hd4glQlu<BlmxObyFN9WcPlS!0@GpFB3;v6ZU*(^57wM?0du?YW}#C_YM?e;w|Fo$9K4+R{ofdlP$iOA1e?iGgLByhAf_hQD#U}MwQFaQ)WM4<i6r&wf)?BxW6=sn_33@X)UoNNX?48Zj7r}*3Lf&A6%Psi#sQH1+;lj36mX-B~Fi0iqLJ%)khUsD8Ly2<v99)JBZWMHj@LfNit}(+BR1mRGF$t9e`axNyqc@&c`YDlw(Si9NP)fk%$mxu3e0YF7*L1vd|$(_jcL&<p^V^`fLz$Pa8#V(m!4=(+(Lyr0T(W45oB$`AqCDmmz2rI$8GFHZr2$7@`3QUfajQ<wT0kq}JZOWKy(O33-PFanHW@-*8e0BYm?|K=oBpK6C|01Sm*UF%tf8jQYe6b~8MkY#?gQ*baSHX<gI<cbVeA*Mrz;MVVo@HD-hoA+&8$;sRx|aZLQTlQ7^5iaH?j(LwzL^QCCnXV2lQ2Bsf~e_snUd?^UEbzBhSZJC)iG$61nP6DNgt}7YaZhl}BzU&)C=*yPKYTJ}0G~^*E<A48x2e#zBhR-&nyz?i3j&K`nsb(l4*`mIYA4R<yGs+B!3I$wBucrsF57$bhPa-mgae^=?+FI5Jl2pM=R_sO|MzRYch31pdiKb9#%}IIQ_M^m?vtv1<P2qM13%;3S!xW$E<v$2gApyfqX;0-rOH!h;?7O4Xhe~ANzy8UfJhT?dqLhTtcMx;vvB?#CW+I7w$_T*AE)I^+;PiTj0-C;|0W2>A^DT$MTab$Sk~|hw@%t^AX8&*1?5{beyofOB1sio^(7CEFlzetZ|C7Zo<J5HtnK5i~{leHT;NI~ZSWlV~jj1T1sF<&yLn)E`UFC+<d<KNIBR1rA3}f=3oxSp>CV?4yeidigP=Wn>W1LY`A1(5xaf^)@>Q?|>4}wKDN#V`xZ%)<0Ms;4K8l4KC(UAzCgJs^?%AiH5st&FeLv|FefQ<$t!sFnQRnU6DZx7v{49N9!g3<qL>}$vvDEbjxt9ZUjn<dFgGz}(FcW?_4Ypycmfw3n<<X^DJF6_^f^RRrf!BlEt#UJi7(<vl&1S5V-c_%VUVHb#n7u3<1b!qCL!pF#tG1m1v)H_%Lw>kL?6JGcu6kRr?4!B&V#Wu))O#A}w<T`D+ok-?w3=mh91T$gj1vOQ@DiJy(fnksFhv)--W$&0Z9sS4+M-to>_wsV#1Mg!g>i^3rL@gq&6Up2~5l*8xUm!<3;y)IVtZhD<|Gyo%nUlyzFA-&^{Kz0Sj5$iAq35-lHw=LbI0>Mw^9T3&2$4N>8?LBAQS@t@2`scVvAEBDywu)B9*_>*&u^g2FGRRwIAQHQ^k;gBtGG{FFFV>6co3eL=zMefIT}oEigDqPw2Dxc_~4`BUn6+&eue?aKB%^#nWg>~bz|t^2tx~xu@VHZdj?l$XKkSO)hJIyP`POV#F)((W4WGbU8o;!w31$NxoVx0ZUBTD+~JNy*LF2s!qQ&SmvE56<cXDBiK=5)0IYS&k-XJL06<D;13>q3;Q2(g>~0GD0T37u6Zn%^+vueOj42ZKtIRKO3(jB>BzP8>T1#y~xnAwamkO1(U0`Z_qk2I_2r9TPns}NzqJ~SOH*q6nR=djse>yWP{n^LmQ^WVq0SoV7woPS{-wKD(&<d;cCt#q3C%(LaI2mF+ID0T;R97amz;Pb$Ao7BKP?lCqX2O8KJhci+<6Mz6ksy%R1~WVFg+5Fsf(;exf})-oTe3^_y!;1n4_Ww$yQE}W_7oh-KT1kB7EAm6!F$BF(IKU^Z$tJ$wfjE)N4j6|w6l$p<U!S({Bm)rV;u&Bm=x5^;VPL{OVko!{PI;pt_>V-?k2^e73JE+3GFq2aLp9Vkm!%{TfN+D0c^ttPNPLOUU)}GF|`ZdaoZBt1>Hb^?IHdNkj?o&{Ade2Y;*Q}`6)vAq)i|V2`ud_0wI+k`?xIHIU9M{gpVUUSV?0UMq4-*1@N=XGx;9@4<dHtN5VG2PsqKcYT$&#00k5dKgZ{#KbH3zZM$<EY7f-daO2r9D8X0<U1ewERa0DHu__m37|BzuAlw>}AQ6nb-VC7zVV|Nz;>qrjan)3AV#}Iace|Iszbr<9V&9aNK0aX9^O?AYaP}c^(%S=wYMm3FyyK!16A3v*gR5l14U?C(^e2t4p|nP!uzk$(AFyMq4y#K#_w1o%Fck9rGbtu>!>D$uXo#PPe_BA9YE%-Dq=2ni8GwMou6O+SVCGK%Y_eF0UbS3t9@f}~tCJ85iERNAMi<%w)!8IbQrgM^<q@VpUK(&<427deg$kigLOkpvkId_Z3<#<b94Pg1t~}%X{PEs9WM$COGgmyeGnxtdgT2}h5Ck0Fxya39k`_ku=4Xc4fGUXX#(CYLR}#<nKhUx`i>1|QR>vR+5!k<aX|A48tdRDYUvM1Hvofz#00bdpe2PFf9j%#OXs@$BrdPvmxCdS-%esf=|EOMVIg?3VDDn>M7yh`r`h>^rG2;g8Z4F<210h&5O>vXXX2+bJ0vJcP=m_esJRtdpf!K)%nD@{0PV<PhAyr(?Hx8h-p`L4~t+qmCeQ=Exm(;U1ogyK@ldal<44(3NfCqLiedAwWCL6IgX${3l2{QjpKNki;<q!d<1~vj<ky1~O740rq!njRTH_jDaf{Zv8x>#yBO`8x<lz~{=d9$0hBu}pN_!>O}dVQkXcPw#U(-NF~4RLHNL|Z6lT=n(hel7_{T>r)ipqq|M)^3y<aIF!9!~1C1X9li??~0ZuwRzc>^G-3w8Nd}5n1hfxRXz0NEw>j0eQ#fC3xk5CNCFPP48!8wXc|V=jwhuFIbKQaNPl@!Jajf(%r;L>65>A&k8Yoa5<)Bkro$lQ_u`Znk6!q;4#)uejh$0e!BbLC4^yA((hf7FAkH~=Rd4SB$Da<B*3-{QvCDz}yOIis?<Z9fjmHv0O4v&hv!j^3gP4_0+*ECI3=t_3oG+BtHh7h{jZu&PWuJORS)R@FDT_gvotun!ROL_s?|mXm{8XSI_WfH`MVj^j<^f2IChO*>Ub&I98+VRV+ER!O>z7q%+!kzbRO?%h@(>C=ckA8|1K4=I{>Sp7U-wY(!;#5hEcl+w5+$Fj`h%^`+5RqI&B5b0j>7SR3aPJ`(|ql@`x>~5iq6)7-MQGfY}oE;Ut~qC1Iy`JB(2-?aLD;vLJY-Y5$7CkRV5;fwjmCM>i-<y9Oy^xfQ%LS+?mCZ*^bD0f+l62bEeTQFTqq)UwNpUCVie8{{Py{_l(%taj&N{+}=V@q<n_b6M#3*w!Vvvm5K4P`LAsR4n!r}cuU5H9@VuyQeqa2Ae^j={W#Zd<WzyPFnd~2noof_XmN5i2Xt=5tMc>I2&piTc<fR=w2!j-y89!6$$?1m_-&Wm%Ii+OJ)-=eRHOqmY-;L_q>$mBpa|#ou?<74{L0v-ZE`lKs^H(3!Y;~m_f$B4F&mEOJ8GEDwI8d*K52L;Y@-HF5FjT~q90l$3UUsCXnF2gqpVo`n7iiB0=NbGtHM3=Q$xv$AX6a>$AY$XO9U+0>-cSM)>lvj@w>>F<*TX|B46-fd^L5<^3oKQzLQud(cDx<@5JnkUqm1p8=T~Mt*UmH?6s!;9peo#J0uM+ImK5{>%6G)GWF&Z2++WumDIX);akJo3s96`ZGVP0!~`$E@EAzBnSf|Yfi1g-8VOofLL+y1SJWoD^)NpbzpIoE7jq{>AYd&CH}2JB?d?-{4(J(yBC_7AbRa_+g;mfayyctoziP6-NUPZ(HNo-!9+Qb6_@`4EPCWmxDa$B&R3u`tnn1Dl#-BQ!Ks;P|5fYNn%Z^0HY|;z>Gak*b2LwZlO=x~D3Y6O=gW$Jg`J}<dSjnQIt8L^<0YJISEML7z>9iYckm>WlWiEY$d%G6Dr4$e~@NnNt*W|-_wNiE$?r_nT9tz;K-^a)636t!!Da4})2La%EXkx5nh4!wHl9zI9r{^nTHCqnGQMw!<EP*!}AHu8lLJY+g-t6+gPY~dfBT1`(f(eh48!MVGV2^|q$Oxs`jrcW2`NnpJ{>2!&4i$wO6l+l?I(d7b1#05O9D*g4^6tnVH|JJsj*>L!QSy#~F0xEla}_mO{PvxHfqty3a5gmiH`@t5YTie)WshO+=)#8VMlA+n9-uIL>dc!=+QMh1(I(G~<gN{EE^f&aH4(OTb1h*fG&X_Lgd`NQ0$*@U%L<XUw*1!=OQ{c*mjIjS4@ecP##zy`F7DJje0YZBO0o;JSW0s)_H-}mN@1jMp<&#eZuKp~UVU(Z_IpR>j#<xWsOY*YB*%Yna`iQCaG1<cX%DtGkuhVFGa^20g7c_1(p!6u8-~7phFwm;G70vwLbYlqdK!U`^^U}?T7(TEVjn>|c=1ZocrH34yvzl4^M)cmm8LAt`@T*Y+{?(#L2X-0C?^6mX-7c{L%}^kc-?iIcKTopKEycZuORnRG_m<`ThBh|rCf;|3$25i?7H+T*@m?=!T1U(?$8xCXqbMFon*+A?$w?ue4guQpUxEmz>v!RX7XHNXx~XzN%_=8I4<4jHfa>ozePJw?AN4%QUsZnh+YfelW%wXa!up>4)NaL&u){X$6XRb^$Og~nw#b^jXclQf(f<xQoEw4UV6lAIn`a#u#04R1BV}i2*^sVweU9tSyygTA?6ON!)FlVSpSsFOjNBtIF`GAvxlKAJm21FFjhpOajfBGFxcSnzcJwlSi{#!%1>>e^SKX!is8(C%8h5`76R7Qt_{gD{)mg$I_(NoTA%;T>_W=~=&CuY^Wsen;ggD@q(igpMbWQ$CA&0Zj}aVW+amC+r%(2PC}Lf{7NwK4U|5u$WN2J79c7AjLS@lnRD#KnuG$h2sc?S7Xz1G+y0x;pH(x(VkjtnMcGLCyd<(VCAh}_R-)DNu>N`0Wt7vq8_;ZsOT_DB{k?F6wF+lk`OIIE~R9ZsKmFwC;f#9<UW3o_&yfkZ_3%KhO=&Z{eCiosaJ_Fi`9x|M4;mXVL+>@q27!z2F@`8w6@x>A8pqTCV`>pa4JXr?lz)uzCQV=@_NIcT{6Vy@bZ+%!ZKjSHTqm7Obyc+P_eum=5X}qhyRD7UxTGnJadtN1wXH9cpn7BE4)?TLe?0c&NXKoXaD{p970LxUrfDtMMJ>-%|1*Bb;g{lP9^<{4>KLxW%p9uwwE^+(?o>2yKc2o<wlpCqtfrzZcH8^82PP$ck3+8%(nr}*P5MmKCLsXI?BEi~2Yj)iTIuNuq-_{hyIL%BM>P#VN^t$Qc#%C-VP~=APH%Yu2pV5{!V2RUn5mK&{1rb;BkKOI=3Edv0C{ZFTpS3LIpQDSwugmYp@p5==S(?Q8K27m^&uZ8xNh#O|_#=*Op67M^XJJ{l#zq^R6)U57{NCQ^K1dBHy20uYPm~9BEF8(!>;CFP&svrEcISl0QBzB$(RS^QPM%NYZp%%7u7|u9(2=HV4@rwuP<IylPedW1{~+d#aehhw1Pluh%y+UdRZy%>Sni)VG{GG~A>i1x0I0?J+=0&^cejGoGTX$|u{BmX4tFKBi0P7)y6*xIe-_nOpnNF)LJVliRHJUvHUwC}dI3io#)3466GZ6Qq+5<<p#azSQ1zi<gp`oAwn(mpEttZ~@BqTGEF9>bV#B3Iv3kE*VV|`lRJ*18Ms&ztZ7OmAD7Jv;Y?94IsN{&SkrgEbGx6z(K^XW)0#i8B$~!O#bkWBogw)E55|(4hN!M!~XVSTA0#G9rW@#1Df9c<D>cXq4yd<GKddzTCW7xLnI^v1Hp+3esPl_I(i&H*B6mFCF8x%(qj9egsUWw9A4nL%M{{`5dWrItEj@o1ozJqS|KQ@W5Ao%ua!*eFL3TfynEybcDaT)VB7!A@Sd-KtDM`5q#8Y~fbJB6y+6sb9HN?$B0B+s169Z+a)z+6|*QYIplvjM6Wxte;{XMG0p^7&GS1lTc$wKdq3=k5I!rs&Hyh8gE{Fr`ytFsK*yOvxw_ATqBL*Xc-;-nxB;Vnat&8C=L<ArUmTI!#|{*feb(8gVoqPbNz>mnYLdUWvxy<+upYzI?^T<v@SycF!K&A&b=knJMQuReWAS{Xe%%v0=!|=WQ#+n9CT=Z!<qy&Fa>AaJ-cr&v6)go+TqOZhFKpJ`zRj-KPgT0l;90i-iGc*xFR9P@)<dB=nYo0cmC4SKgh!S}AqfO=Pur5#ZeO9E8l5LH)x>O3sp%BL4#k!<g7huE)Bh8k75fCkqd+rYO$L5yBi%xLyjkmf)$o#!!#4LXoZ7-~x=-T}MHw9)#(d^-alKugmC~+FUtwwcJOUy}4GcD<b4Fz&<VxvMk{3O}&&JLlQl}O3=iQc>7S`BYT9GM-a1Ift*Q<|G(IS*<{O*`ea)qttQ(%KH=y<J>Gc$yLG{3KOMe!v|~jV048!TB{19xt$eTWZ4WDl-dqVEVi;u7e_*nyPf>(yCK49`$Q;eR;R@tL633;2V4IQiX(m<$*K4<q@x`X9T&}Qwko;@EM>p$cuC8&LNB$RxlNy<|Dx@GCG_1##i{*}4Pk0dGqR;5ueM#o2(hS74#D>{o>G-(CuzMU{4g#2vg65OmvZH6MKQx_Ap--k3SCB}E1r9?f7`5dvu*M4ZW)F3RGIS{8>Wk)Q<01-wguxE>hVcTIK?la;3gpZf!s!_NCYNsJYo@JUztVtis{Q_xu-dV&YVgS68*tzA#`;DELT;*5ldRTlQnG9Yk_E2JBT<EG;5rOg?5l6Ua}D9X{2YRk&4+{?Dw|pnblQ=q{L!)qxNvUttwPj&5@#CYAbn*+#u^t`Uc??5AT-h$<RibOWEJlqSnr(JMskO`lemuLl>eg&gD_WGlj1FBZy;CiybTbQ^v1Yvj600q*{78^cnGwl>L8KV-J@qqbBpOJo4edtnjN}8NOgDaloYa;k`bMcK9c5t>oBQ|IgQ>`@xi!WW>HVy&5m1bN%XDUwD+K!Dqx>t-DhojE6wk}&)%Z`_N8eGl~|!-jbmge(tYw<q9|M#$+OqK0w~-74)osA6yg7)({!wL|B4Hk4dqpPuzV0VO-RqoR79m~sm!sko_+r&xAl$Pz}P}1+i*p!EP;)pygZm`#IuWJ)TO5u{V*bM7vW!+J)qshuH!&N%6;#3yrtpBefX1DI&Bk?_6njEe*V=Ma7fuQoF1o78Hr1+Gxl(3bIMrUd{ZiBG)QY|zzay`g29qh3<NTeSWhnC>BP?h0`DcGl!7NHI&WB@4gw&MqC7xiPXGbpRx8I6w-Mx=N{fBw`?j6uGou{+G_5b74r)v;Sr`!j_i$bFi~!qDpjiuAylhI#;zG$t-r%aa3Ify|XRN4=J~jE);%)V=l|zgPtNVaiaihW^!@i4g?$Kde{GmF4{4}2G!;U(7TwkhrR(&wAMHcCgv|vUI>Q9iba&;CHa4`NtwEPX%9%{#603qAFO@8c7+NOjdG9KoW1)PR>N6KtFMvejGFY)2CZcMEB2yp(nk9>5=diB<rF5v(i1=n12PV`*Xj+hdh6-QM|n=%Vb$k#g2taS}c<G9PbbYMzKeF?I=T&Qe-uop^DM`M@r?}|hSy<-$@K1C{F8tt`8cK#YR#OJXAtN&U_eadZPgjYp#lE&BjTCW!58!MvG=){Pg*W08CJIG2Gb#hC3kF8MbkQkY?Q%7yzM%B{^*SRW7DAS5)t*;!K#@#UD0#XR<%{Z86o$0`XG6tjfu!1=cb71jc9k^~c#;hZK`Jl(li#mA{xvLO+zq=DS2kODug41X4^psLmC8AMfm^^P^7kw%UfU2)NVsnH~Q<}>AX1Z@um8c@(f^HVkmKDPUom?M&KPv_m^>w1u1jWaC+%C(>AvC^>PBJ4`_H%e-$m@W`jJloO(kLlu_lMd{cjdZ6c^3lo=`HJR2d&x>x=GxeYFT``Ev<NT$MXGIP)>Hq0CD<3_sMS5OFsX^#^*2siUOw>{UIe+n6WP#^t2X^HR#f8j5B3Tz+iBrGzOE=Xty#)|D#X~2Eja>sr?&ZWb*1Ipc|sG9CUU?C8c{DLxhQ<%rOZ%O)s6?f0b$M)(?qN&HcoDcBWdKb{fQr-3~Zp@cvaZRPOfmh2lk7GhKTpp=?WR{CBK0nR5wLbwn+iY(rz^mYNNEY3I&MZQ?e8@~?X`EO+LkH9%djoXnOw*lDZcs&s;l@r42YlF|lmoQN`C!NdzN-dp*R%M}faoA$<Fs$-aNcER2zO4Dq?RRrR?o3*r)H_DZ79B^<joXfz8CD!a3ycCfA1)EE@dt(z!B~4cH)W#t#l4Gw$+}g+U3g8~#&7fP*`m?+%BU5(G2i2+y+Tr3OS(mM*M;8s@enfr>a1m}C$J_w{y^yAe+Vuvxb3KX<K#E3*2wVUL|KA5g$5_9!VIPz;X;PMt_5*o!qsa7E!vxyw=crNbt=8^@pZ;+xyOxvT4N?BKIHQG$lM9Nezsv|`_CXM4C<P2mMfo|3szTHH!eB>aalvq;spX3TsGY%!?IRBRT9;o0fnQK}R_jjROGZZqII<YGULRU9BLWpq`(Z$uVOsePFZ%(BA^wJ=TVvLD0UWjAkh0W2=}vJiYPHBIO%sngG$l#6EpdVEf{{Rc_@8GU4o^nR3P+|UB|>2@X?4(3g|#5e8%!|HmZTdL$(j&0CSE|%|Du2^J$4o@%bn~gL?z}$^bZUfs{m-CI9d$7%n_FDCODJQE<wkVrzh}WR0@})``OfwMg6c9U69J5SG2bt_e3XU!;EbwXMSXeC_S6jFfanO#%=7b9M!FUyQ>8y#43o4>L*-~ZpPRq5k2=~&4ww1_2<{HA^`%%L5^Li!;Bv)<e#EE-S8>ks#VfjK=>7(kA%%DK`lt(#)?=3Kyd?(pmeYl`s8Me41fIAJ0XY}m$fp{fN;2hs*43zL!9~F4K#<3a{~JbsM_gh1yZjYP}Me(ekh_1Qp<hH32FjNY9Z|0M5YSD4Id>s$oyh&ikO6Q8)0kur$Sae$e{;dD~m98oKmj!Z#<FJBFnS&DQSUAxFVe)I@%->W<SJ`9OQa+l=-_#Q)=uYAq;@QvTGRLY#lO{z(Ac~jg@-va<2b~@<*}}55AS$!I=S^=loy{(fLQD*lw}uinZ*6AXf~N=V3lc?3O@#W+H!rD`(HwB01)tVvXwTJ-}4Z3z?>s;uz#6YOw+eFwM(h%~8_>#+f!w9HZ%Ko;)nd1!cz57-i)K8y_7srrcN`lPH#=z5NNY;SYL81}UJ%zv$aQY;jeP;a_?Nomp(uJRObqi4$!v$zcp{<v0(Ds|%mr&+@A70}1K<!c#FbkX$;@TX7SMaz0wj&cIkaOS)_&Cwf@ne|;u9<YhX(&*SOCW@@&=lIwLLn`HkDH4C%jYP=vNs>%;fRFN1>@r@Q%jO0Wl1UsOY^;O8CDMATcH`GS#P|i*4Ka+EryO%$SM8pt;{T{%#yh}E~FqTEXLxI5Jz0L~X!y8!QCumOgW9%7ZLdGi*u_-K0-=GNeF?qZ=OZO0770G@6mOtqL0bBtDg=MxcPqNqs9Q%&wG1?6c6+@GNUU&6mZbmEzxL|pap?0o%J84DRE9%X$dmk%x48m#c^0xdu#JM>X!`Ezgl9Xu)9)4R?`!v9oyo{6IWp?1P&b!2P7B`S@)ELNfT^3DcfyAOHu5`#wKtx1o?nfjEsZ?|q@D)|V98YnA%@05fhEX~buItB>{Guc&LBy1w;&CWlPmPv@;9{FqhYsH#w->Ouz!bpC)nTtgu2p8k<shTsvmKxec^w0sN_!uU9vbfwt4xvLY%0cFV6;ZyQvFlW=`2h&J?11X(%h*dZKN)~8OyrQ%O0zO!uQ-N<5fR~GAj;yOFiT(eiS|9JdSVEGSn4x_m#2EF^JOhoXAcA80$*_la-$ym(bIxS&kP=;&xiN+-sb&j?IR*#w(4rcJigKj+c=rY6P>%gv&v>6fQJQ1};H!y_?hYZ@Y3hP!Dv939uqbOA_$D^2+VnH?EP+W?>OX6sD8IY+gl@<oTC=>_%K3-mJCfHzCOQm?jBq!`y2SJ|x?~(70uy#q*`?tnxg)qQwT|3Ia?`0#64=Ahph=^XHp&Rh0^rFm-hMYwdx;6+8BQ-#UX72g8^$Jk#tk64%a%@3U7(@1?*dg>)PS3wwUWiEtv*zz2W7+Nft13QCjJjNA>J`<OKtHMVy`n7QIB@^b9Cmg&ZXvs{1drvyzK8#8@qoZ#Tq2jn)Q=y}L=&}m9VmSr!?nyi;r3_hJF=fP1^*a`Lp%>)#RQ*DHA)Kh_)?ARO3kq&ooiXUrijR1+;jQU?Qgp=M+o0_oOg9}$48Iwo6qzi~$z?iQyK&ts;$pC=wvLBPMwOFE(^#21K?0RBBfmUD{oh}sD!}natB;j*pT?|aY95juUqa@PaLYNh2=1~Q2oc1KN!Cp)_#04);R7gf|a7vxHCU7F<W@_bH1}<lsff)&2!)HOZqfih|JRehXCr|Dqd_aW>#4l=vMhNwuRvIN8eJ8CUSxG2bl=|J*iYXA<$PW%1a&X_D4@wlO6Xi6cSZl-TTQ&L0*m9m-tnjg#aogp~CnNk-D>s!UcFj%*aH?Obe$F`)1LL(9AW+d<2xM=&ozoeO;~A@A>CB~9W~hzMBa3*+Nf{aT14@Qqapijxev<t4(*aiGx1#79=;!QA@Uw3&L&|4rJKdlK!a?OZG#JOkhEz+)Z}Dkm2L+1V1fM(2^G|f^aBNLpE!ssU-qv=e68n_)gH5iYuHCLZ?lol-Tg<0Tq`%kTmul^SNFfKklahdg37dput}7^~D*kGzORs0rJ|@%TFy7}0R*Pqc$80ek#i6N+Bb}HgU^+BLrZea|Nv;IBjiW(Vo=y<dRe#Cc=B-epXBe*kwu*Tu?~G!&E9R_N#b%=R;P4Eg9w>{IU)MiU9JlsPKv9UN9VPpynVXCeTxc*Q`j@LiEW-WKMRoHrkkd3f7grvixaI<X5nN_V|Bf)aIucJ&NqeYMelXh2AZ+(#5iAxo{pwH&*Yw34OI&CNFyGEYf6>rm;Ffc<@Yev=Luj44?JkZe!=Tyu>nCRj-X^MEAjrCS1WhsHNY*mO97q{BXvlnWcx-9J7b7qNV^z3m(S8dx0(`SXsE*ZkdrM$Ssiyr&3}zt*<iLtv`6<>W;4Z!Ofs|<Osz8|U@{uW_<X(k`B;@1X75PX{{YUwHV7rY+?G2GKbvHWJBD<|iV{Q066i}8btwkbbOb}X3VB(kvawivMMO)?g)>iKaUb)uziX!Re><r+_<VwyRTq=`#HR0&7v(?zOL<i6#bvCdALQ!Bk3@1O!8S8`8SM7)y@Gx-{>lHklDfL27i16@zkbxde$r4t0T^OywP1A~lUF?Rc>p>P(lx2@Tt@1j}{3IrAK69;QPbV>Ns{Blwgt@1LbZ@~gnhJGrQqe*b`>&ycl|B1sIG3Sya*53~pLJr#&wzBJ-#OKW1qhyQS@jFwE5%pmw_UiOp(B<U+E{h3@KDCJqU1Ip+=l?wcy<U(5)qORvc3HjFsPE_v2IN&Q19fAvoo5HGny<*Q4am^DHN(?i*LD2p_riOQ9n9di!ii~=gZHC{k<&;gVvz)hgyZHVpaqp!Q(-=VOS)mM^VnqT6kDzxlMmYt(Pn#arZ;gls!Rb62iwes#-^(ve-{~R(<pI8Eq(J&@xSZDkQ}~_;X*jsFg2MNA^mh98t2K%njC;e>yWQib23({Zv*xpVt)ovR+%nP}a373EXxg7=eKt^+i3TE;GOqC5Tr2ZD#HJmhC3B@=C)WAXeHgA&R=7Nt7I5UVx>biV8VnTp^pNLT11j)bOXnAsYk1ps#RNtH2uwa5|vmd(L$$gxBtKI&0eFMPM(Yd|7NFC&(Gczou~&?O(7bu(_^-Co^{Q6y7BHV*Mt3`%Td9b0X4PwHYUth<`;;R>~16tSNKwJI<Tw3NQMjiYB0iL^Mc?c&p!T*x$N+j8)%nr{NF<lc9YyEXW5cN(W9`wjZ+qo563dyPv0G#xHKDsj=JnTI4o7u@djA={hSvPW_~0`7gudTqV+%FG<#)osCWVP6ntQVZEibISp-*<^UO!k;d253^VDJxoA9l6=W)?)dlICP%CV7rp!edKz1(BG}}-AYXGig|9_nZQ`VS#5|my?TmJYb^L@Ah9)FD>`rDzKW*pZ_7`YRty5V;WPDU#$un!e3wBxmAg=8ksTXc6+6&UQrlJSi2<8Vmn$c=|m2RFz_`@BH6xe`nV<m^a-ypFnkZY^if7~Hi<M~3&Z1%U1JP?y>rlOXWW<cIV&T8OFW&^J3etOO*I)-*in1_pN^KMcS%v9oX<Cq7|uOHxzV-B$~>dm)7kFs{S1u{}&|3Jy1A(L&XEVmuy$h`P$-WCJY?#V=I+N@d1GXiO+m;0i-`1?RtP|JvDBo51UzW$s+mz|wcd5T%r#CM9fZD0U-#CavWu&PGZG5-9w2>yMAl-YuVSU&_A;-8gC7>)UriQb)nk?@geVpdcFMxV(pOt}qMWU&l7=xBbqFVFW9UB!;qFHZh9LyW$wM5iboJ(4`rc1yfG>Iwni8i^pJ_?tGR!QBZ?_6V+a4f{%h3{ApB50bqTwg7pPiML5}8Q8;R3Ck(R-<zr;6rPmIBkIQ5SszXzOqyi^t1ZvaO`>$W{319$422RIF?_2-#<+lCNah>hK5u@BR?>JUqUS+!PCqNztJ1hX<m!pe^fCb7!5}TH||E%pqh=tujxj1c8w-gv4s9bM8xDML_7>xAEPr>^-z1q620hZ^c%pioC!EcTqcD~s{Q-BxYH?F$nK~L;y<;$_AO9~#_a9AKq&6<`86w)5!F)-sLUew<bHD+lGfcJOpIiWjsFL%N7o?4ku#DHSZLaML@my`W#Weo({7kd$7geuKRjj7!M6acTJQ`W@X5GIcPu)@sCLk6DEE=uKp&=(xQB^kQU<U2e_<Ih1Gq!;uTg;I+~=j*<RAxQYqy=W&FhF~}G(FZKzcy-z;fa3)oa8-cU>q9t*7smx(sYd{Gm^0P=&|&^=Xm3D(U~s!W%^dLaCs$?msubDi!=o0>{>@=pU08RX#mB1(&`_l+>h$k=FYqo+>JyOBNsCZ2t|7KSANn>Qb{mvkS63-e6}eso)g`${E<Re!Yf9EGLi40DluH>q*qkZ4x+Gs~sj2y)!}2&qcy-w2D#4@{VAEPQD6sEikQbw7Bvz{}ND)u>@<pTwykw5*v9K3aU}V7V?H4i6_&@Ryk?3*Pr2Uy1gChYp9s==T$^dc9+7;4l&2WeOjFOI=@>RccUyPHHq+esrC=9z*?NfmitJa>do{EAfLl)2+Z4qdA2WuPLyOY6w$^`Y3F^nx=qv7>9429rpZg4<~y_{_Xig0B|OQ065bHMBH3cMEZR(yk@Aq6uzM}>73;fQ0tM*aV)yW8*o?|9$$H3hwRi&QI~x?%nA1Lf-=Nu-oAiB!4St;f*5@p8NzodvH{Wdu(IUj!nfQU-%(q)o~nz;KC4%us@cona`@kTIZ;7YNkqV4V!(zz7V6=Y^i0JF=t6ER)`}IM8{?5BsEBIbMG1%b1P6$4&J@O==|3l0-=oe}5lVVt-1VPKpQ!VyEv*LHcMdRXDZR>xLI9EYB-M4NJb6^SG+#rsuWWON!_J%EnV?06gw=&Trj%#q>9i^XB`@H!#7z<i6W;ZaMsOUPLM@F$eB0O_#@*>+0rSf`SgioMP<X-HW~JT!sWjNbp(X`_}Wk{(Aku!wxcL1T{3kb7jT4{LH!M_wLMpW=z(TODRq6F-etA<bU#d(&jcHV!+4Fcw;lhncHQ&ARg$Dft8SPJ1~clZA-;aw-US58qJI3zsuUm%t=wx_GWo3Lo$A)jQ#dbefe|M`Z{TjY(-@-UgV$AZdZ|4>hb@rdaLC#FxO!S9<mp>d(n(TB*pRre{>uV&+dI9?mg0CtK8-~_GlS(YL-WGjyTyNHJz8uq)AK@H%;1?jZ&Z(cY7>-vUI`pqMuIgr>Se9tv(ui1s&WcElj``vNPaBiG2!vRyyl(KYqIwz2QqM)Es5CQkT_dQ<*=bO)tG19{tg_ynH*od9#|QyNs`W7Aq7`kpKcIPM8o0IRK=956(v80g_^cNCCN(;;}m<)lgqOm9>Y>d|32G3P)c@bE^f}3u@rdfeJxje!;z<u2$|l&U@~==g>A2RrtS?LSK!%HFDM{l$k^73+8lQwYKdyYt*u2$@)&7Z)AoW<R^ND<P$$^g})aA8Z;*M!1e33Fq4?cOpu@lhJWRp?pDiY@<m=;yJ?cF)sW#kI939~<^~yau5aa99H~XggOHhLS>|0v+nj5MdcO5FIs>}3`suScuW320+QxPu0Y>qCtOV6H*Y8|o&cECE<-5#TXQUSH@A+=!uqCy~9_K1apCz-4S$@50t7ktDF=K-nh^X40fZgmWNpHw&1!sNlR#`eV*Br!2D@%r2usv0nYOA!B){<oww9UlO3fa}W()@N82nt*XryS78?^koH@3eJo|4S+<1LVqb?`mIe^f7z*=Iqkr=}25ZTaVZ8@7?MdS|6)ECC^kurw@mi!b3C$h-j{hHOo#o5_vEe`N-p$y+<Mn1VIo4O{Q()p!sr`M2rRVgkLG-q45j>QH^5&t<23}cM~HhJ=Jkg=Mxz{{8F;qbrerjDRn|gDZg@dqEbLq$3xB!hK>}p!v@3y5F*?_(lS&4A$=oxvyc-Rj}jc-Gv^zHQb-TGL5CXhPR}#CP1161r{`%4?SNw#ev$<Vx=M<nmV;sn1UpcvoZbxzNpNqhC5nKFDXO~dQRyRNxKKI);qSgf+qnY-L=h%TF+}CJP^Ya>ntav=3SwYmDrIL*<r-FJ)!Q<%FdO@7*LZ{Z-mJ!qnaOcaF$1E9Ec29<ozkIkqlRyX*0GP_I$?^luCiEm1I4vtw5Y`D0>y&SuN_$VU1F;rQ+xGX>5c6=Z|1I!GSl8J|HpgS&RJfyv#UQjj6bf&#r3<~eH4F~rWO#jm9E~je?Mow;`g{Z@iunkTcp=&@1)(-)^fhquN!;xayXn??fvW%n)&IOC7sRO)tegwd(nXhE<2Yc7H>YD_%|C3$9qgcVfb<BS37O3-PHHx%P0M6t>vfpm(p|EEjH&YHLaKP)3>_XvhLcbOIH_5lk&R^mA9LFg?eZ*IdiJNuSefbuk)rjO4K7eoJYfc-aEg$;N>SLZeE@)v$p6?v&r~+oO>3Nc@MAZ>K@J)u-=W$So_tbw%SYdt&Fo|mblb*iQHfy7u|it!!uUvF4JlLHy+1+RQ<1E(H(Na01?g#FL4tZ-*B|nG<$@jIgzpC>oxBUwe-$g_itFJP=IzD34^I}2UfWc^N)L$X(3T3G%`_K(x=2pwlWzp3_}V((6&tyq)82va=RFfJmn?2X`8T3BDtw<6Z~mGw_x8EKk*}tFf96b6NK}w&dYX@G|#%n&?xLY#(0x5&%dm2dAV?4dD=~Z?V?@&I|;%;-zA4saiQLH6&gtNdw0iGe#NJS!VT@icUg+c-S@1A29Cg<@y4mN(_CK`xEC5Y!i4#yuwUg{uH^xDhehL*l24Mxa~$W&wd}Ul$Z_eo?4$$>FL*whw2r$v{@+?_2J_Wf{<m7^+hy6DpSJTut3UR*tLi>l=0ND*|6pyqo+V-5S=0P575hVxlwwaZX4vIPwwy?kxVNZT+|yP}dO49Uumwe$%%AVz7FC=E5`E6DW1Bo6NehuA38V7Fp<RBfzA+~d?bz5LO@k|qbB@KveLCB6;zfFNl&?^Qyx?m|WpKwmw%}?tY3-eIbwN4mVna{nJ?o)I>u4F73O(*9f6mjf9=b^G8)=&*nqXVhFk%K@552LP-&9RV%-UW4GJjw?U3(KdeU25+!M!$2Fw$6}Lg0gaSB{v-CkO&{Qixt8x>cmW{M3AJzD~Ozi7q;(vd~JJAS+R+RMW%Grju0KoAk;?GS;KDn_pKyZT&iNhb^6z^S>(=EDK3Mm?V*O@L`2X%3L@pO{u58tdQ%c6N0uG$3-MDQ5s4Np}MKv&iC%Jji5jw@}ZUXG*P_s-5al+iWT#t!X?N@CP@3n1i3gr8fO&eh(~^p&WZrg03w1NwqvtKD^yL)Qey@Q8W^zwjZAb7f*wrRK!XRc5;#y`ApiqnLNFtn7yvU?_6Q0U9*f7bVs<<MJUgnVgIQr53vX6!>`>}byJ((r6PGOs#{>!xJb!aeWJIto&s;Z1Nea%!Q*cPO3zbD~@J=bW=wj@sNU~HX0Tjxy&n#S;l_}140dDOR+MGZ^azKf_U939(KR<<upJzA441dO!dfrp4t*usTr(LBP<ENqU13Sjr|GSrIC#$KO82f97A%bWDd%+MXU<a9f3R7zJ(kAn(HTpTP@!)ueKUPTctw-h{+-AC{;INgoZm5%F7V5dAkKMH8#g;>In%}D}he~B!p;9Rc5lf(#IDMxs$8pT8%FFTYtoF)Rwq?$(UuGPhTBFgLtMQ;RpCws}EcBBQ`;>g6I;QEtm^>4-K|5rAVOS!>lk#{l>{c-(63r4;Dm9io;pZbt1IhapQ#+MKomLX5ly>TbsZvWNb1X;GVGqrDO?SJG?D^|&swQtXo7A^4hi;W`zFWyaBEA?mW_*M0l-?&MA1+0eYLZA8Fl5j$mc`QYY*KopS1x3rYFzcOTH4;*<*F0RP*6G>fJp-SHwwehBDoVVVR%6WC?Gk(4J!HQ0~V{*@@L5`%lzdlm<)wmg(|(WY{l!`rqTVSrM&jXGRl1-hao~6St5NW9CEOrqXtR?0tsNuPqtlzHYR#f=BG|ieJk1LN_9-x2?VjN+B<~uar}II96=D=Fu_z*_MD?snLd{#KY6%MzOqAbgP{C~o{2jJ<b^`{C*_{PDrS;nxJg{2G~2KH!<|SvFWcv-T}qzqZ^OTKd>fyCugug*>5y2VQg~M<8zvcp*<5G}cQ{ElG!!sYqXZH%XrV?A9mLS#haxgCB6EUOQVNOt)$)W=%lg?Lr{m}%+)wS4r=+;bNgdw_Be$b=XuC*Jg&3%`PfSisq-cIB2~TaA;`zdq4hj`I?UU%(sWVBulDN!jD>QLBb?D9dvQsF)c})zX8}w17TzWcYC&XpSQB<~yYbnu2@s!9B2+dFy@Y*W7qXL>FD_Mpr%`hBKOkBiX-rg(EPVM#RF3DsNOn^D1;Lgw#<Dt&ou`|BdqjzphsF6NW%8Mpiu*y-c8daaGa8V<Tm%J^Q&duR`P`gQ1*sXwNUu$1Jog~pV{`Pj-($;09cH;R7ts>9voV3`is9`B?Ew;OH-jppaKesxoCek)cx4<iV0k;!f_ZDAt)yA}Hll0QnE${7aKRb)Zp-SKa8ZWZ57wJtE#(QeD4o<@)ixZtF8wIo)Lmv5ZDZ7;|=az@*yN9JZCPJQ+5{r~K`>iLH2;8mL7VDKDU>?+2uh#c=*LEk?a(A|>$78EAZ~yPTr4DENZoS)KZYyoLk|=2$N=x36q#HUP<2&^~M_+pubE-=M#bn}f6-G+cW|1QYO6P8rKe_j2w~xK9(2era8Jlxn*`DQcwR6jwi=X2$K7BXjyyl!ga0Z7oYrSEz^Z&#y?`-*{9oONfG=Q91K&0ozwYSJ^rEja#6qP=<VFb~Np82X=F?{6tceqyX0&W?*!5{B(Icsh*DO|M3F15gl5(6|7g$Yi~JZhKg{jcM#+}O!pKUaK*5*TC3@y+(JG)ekSy=<|Vhlg97tt8lnLsI8^#+H-st&{>r5zZ!~FoAJIG$#<qvvxUWC;8l2jwE}2dFj9PK7V&+T(hos+IlH*8Q-5Z3tC8K65`n@5sR`|EY{!0ELK<lW(z81ZmWZyeIyl<zUv8|To}r!`%^ugQd$^V<bOtcPN_BFYegcO`MgxV!QLq;jC#I9cg6rARl=CN=+gGi{5qD+y<M7~@4*Vg!DBLcN7F!b+$ERsNu|DfNuSclOP%dFf>%@uu^q3@hKU>p=-|Md2+)BsNp)lc%sD`Y89);i$dtqeD@5{mq$%sTm>$zNdP(av*WGc)7>P<P1j^LvjYe6AXS7{tT#{zUm}y?TV4Ym(pasjcA@dlSr?$(b;mLs1HYju!E|vozOQAMr44U}a`<s|$x}+-vOYy2ZCArbFkEvqr?Ru%)<zB(m8#Vn*N<G@$m%dU*+qkm1t{wCrBTr0H+QrUoo2JfJ7j}c*>OM7>$z;J|uCx{AzF~4vC=cdyF&opePn)#zal^rljaCc{Eo={kDbKR`!7jQ-qZHCe_0#OM-i!0Rn#=y;_67-)O}l6#uC6?{6o;(t<G07pwJE+xiaEB4#Tv~}o=P5%tEOvzE2UM(<XH+T^BPJ4sf0Y6)SP6a^f3_B_Qs~^l0upvaNIl8A~^^ubwm#p3}68un2iAXXK%5JV5Ej&Uc#xxN?45aJT3%+CJl@jVuKx|Z17Vu(HDYxo3<-(Q6mL{3S!8S2jI@&L`L}0z??=1SqRiYjrPk#BL|ad#^_NBrIb|T=%{fdV+xBabd6jt60GB8+5j;oaGSu=2-2|w1b52xO-GT78{_CCN3QbtXi_JnXP78{9?xhrNjw;Av^VIgk^3YGg+@fBlxd`?S6`gLdkkSV^F%UNL}r>yV>3E;yq{GF5<)1ISeG?(9n!YC;8kaXAoo|(`V-fm8?4;b{6=p^@W>iwBX73+sr-nZx;9T0_UY{M2#5XUqF?{3<D!sQ>V&f+K^B)Nl$nUaT-LhobBsos%S0S;*$wi6@!TaN2!On<0hDgvoRCb(NVXlMe4<xtCILn#M7^8x7k7V$uwsE}Hi<|^gF@tb{C70-LA_1wsK#FFp~;%hXl%VZg5q_<3O2wP;RYIFU?GGPv}=WtoRrQ=;Kaj7IWM7y7pZM`F(i&v=ptY9bhP_zqBaDgg&|RtrcX6W`tegHKMoQ@2_nbO(veyWxjQyp^R{g!IQpTBJhuupj1_+N%5GMuQbBF2sJuEmKX2xX<usLsSuD4-tQ@nrxL+N`UvMvKKtW*`O;@*FeW@CiJnnzpzB)<e+O^c2<~mir*v0aOMAAvV-#jA-4KU|ioLX?bpUD*mS7!#Jf+I2w9LQ{?xpFI)|1u;)2kAH46WC2j(VFa@4|&F^%s=7|E%+mTL~6O!iPmj(+E}MtJA2Zc)Ho2*X9KaWx4NBl^3}<AxTUtem09-HKQ>v{kIM06-d3zpX3lbG*weYLMsJP&LZL*+JT!>FQX5V;D&?N~mismn$^3S>+UogcADGZ_stL-&6^;+Zg-&62KmKXvR5;E+0kWy6bT|4fqX8g*0Fyuf7#fgBMDmbKB9i6d2Q&i<(T5PEqzEOFiD-_(Fw!8Si~<8AFat2a004R%Z%=9bxIUU>pmgbV9Mj@pc-S&gi;TA-IS;wAKJ;9evsXytL*wK>e*rOdU!GKa)4Qdt2SxOyV5Ox+dz>W=L51Wa#^E2sgY#K<FAx)NP<?kHAZx^<MFKmoecvFG(x<gR4KM99m}fw@G(vmgn48`5-{>U8?nnxfS1V3Z3ngc;BijiDjti~1s3DmyoLhX$RzRmLKO7;_A#veIHnamAsM{SAy@rzsWpn@9`!TN$ULc9-WZq)P{3cWAJEh53zd4Da)ShPcF#MMmH`cX)@;KXFg`Y^mpNu>(@c!<p27^o`k68k<n&e?s7*SS~<L%X3f*V4l@K3(v{e*ViAP9NOM;vbrTK26%V>87qT3ae(7~5xoXvwk=?vq9YPm9aq^HQ?=QLyD3DT4DuEz}eunm`_+4GJKD43{+gITH9_A1hw8=GC3!V8J8c%GZf^^F9S@(?%k||JU&`hJUuB(k}5$@0pA}AV%(hU@SI)WkYowTNU`Ka|b8($PH#<0JFXsW0%FZtbk(l-5igQHAt){(&Z|ix1grYSEG<^0pJg^!4qT!6dR9ue9P_jBlohJUp8v@U;c4Uq8%G(E2bo-6&`$?63V=p=k+o3_k;3G9SKdv^Eg(MB;1M=rjYneMq@OEsAfMVBIa?4hq=W*X)lkDxV$Xg4_G!#b_Qn8B`p9h2$O?c{%6ejE!c9PvN<G$A)3i)@>$hqn#<r~TOv{DBe9B@NmA(=*C)Fadot2P^FbVHwZH+up@m(1m0Y;%VIav?lo!c27egC7dwVSokYRrO#*e$ajuqur+`8|Td-$LY>y7rgKWymCrm0riUSF)M%E$eg5S{snl93l5uq*(yN#O4>5pQ{C3u!9M9!bA;Bisw2T7FP?H-`3P(fIgw=2H}Zs+;W6mt=2k$SDH6I#$1FNw+lWHB^uZV7_YI(>hNWW%!aeq=_;b)?C$g=hFT-v??vw`F}i5JOgcA`eK(UQ4qVECdH|ZC|yJC8#i*CzwtgCm34PD_$lhwf&?aag)o@lBK|9KPl0+rrr+A#?+4B}qD=dj5dvkQ-V((94VW?;L?``3BXr$(#l}NRLx;hmm691Oom}JQ?X<iO?1l~?F2@NegN7{WgbfB}8#&{%p&u?FyXd@7uSAO+fiV~>I8riWNmsXpP#o*+ct24bmcxMaN$R(IR>YbYK(YWPgU)HS97M)Sv$FmQry=~GM&S()24VW&uqzTwS+&A+Z$=Llu|Y^2fjx2|DJBjq-~dzN-&3Frd0B(XkZ<L&3^`1s3-#|Y3roit^69qN!y=>vghLyETx2fh*JYX-iis~%olpP9XdT%UMyCEuuc{9ieV0|XNY_Q0OC{Y0_kv;Zk%*JcE0lB4g4&7^N3r8Z0pJjXWH3hcyZylAf5^MLFmO&hPgO@h)QUxV<&P}9@gYQh*Furs7T%v`ee)od#QEYWdbgbt1sUKbeyfUtHY^MQIY11^{Xy<O11hzu7xnzze_f4?hO;?9xa(Mh6~6Ofu=c$X_SC%aJ26!>Zva(voUXb)?CQhTPlwA9yVDBPSMAxNMtdn|g9;FJLQFbndM#J3_d?_9HOak=W~Nb8v4l>%{7D`VHACKK)Ebd<G{Svtb1bs4HEoaDEiw(unXy*#neRqroZeVcO}Lvl2!mY5S3jlzx;Ew>$roAiFtJ>(<&zwhu#><9DU(3}%Tb*SYosf*>~Oi{*r_Agp&z_FF#~1(((a^5k1tmIKuov+!ec-k^?hdkwhES^^?bWuv5+Y^tXO1%Z)$~psVZt80mu5pnlKmjt~y?aVE1y-VzKdr1#<mz@7i=LT&s)RJ~0k_Mjd}4J{W|3NXrO}F$P%P8+h_6QNu?-I~rYuj_GwiSu-|(n^x_@gX0IahnKzFc694(yrr|tHs`dg0aXVQ1|W_;6Y3oEE(L3ZLc^9(^b=fqrHd~}-f*8CN0yeh{9n6H)k}C6edZrlAlI!IEq8_-xTJ|PFu~t#kA1G&&x@x9>YBaTq91(DSio*f-sYm8ks%m`gwJRb{JYzp7)ECs%``gaE!NlOCi=&)<|O_8`UDo*j2b{Sh$+VBdb}3XaOzr*R3+6KY<IL089k4jLu|(&atF)()|VMgW|9?iCm~0-jf-?BdfR-v00q4!q8q?cg%*#5S&SR5horC08?3kR7`vd~`+MvM`g<5R1wSO9@x_X`%ksw!ma45w6~=08uGQu8fB%EEts%@<>sT1(x_y>B0KdP(I4})O(D0Q<AV6FjSLIexeLn0h?dv9|&tV>pxtNzNS;C84N4*DXaZepp`5k~!v@+-bW<@_GAp#ZQ%m-l?_FC5c!!?Q80y~M!L2N9(m)#H5aZki*<vw2BMU5{SmxO=0cvGVwjMy*k{oQud{tkTU@$!l5TW$5+CUZKg+l9>F#k0dIffrnXK?yHN>Tlo@P@JhX0VLCd5^6ehJ5_XxzZ0c>pnrwjQQ?~1S2c3R6+(U|Fht|yO+jG2>5(`B`+wqC;zDMW=1H6~gKs>I$dzT>`Y)qagYBLyNxwYCNofdsD7T+;v#D4qu~;@)EGEfgNK|D;jmMpr2bB{iMgM&*K(&7=BQQU6ry7zHq4same#NfTY+nF@HIOgxz*Z^gEgBBylo{?=>E^{dJkjxq6i(8h<NsAOPJz!a1Q!$0RBAcF3xrXdb374rA5htxIC7>qX`OonhiFT5o5>jcZ<BypbCQ2)^?ng6Kldr(hgOb!s&fZ2I7GQ!jcI-`8L$(-N%pGQ!&%Dn<yQBH!!nXv+hsn%yG5+enHWW&!=eI-)@>fIuib`h&=MI*+zw)iGra4;f-wguCYQ(Fr$GLs%w7UrU|#O}zbJgHj2-KAR_clphFJ9rFzDLh4o6CCe8y^-^o++35Ar50$f>GU_Kd`!sYk?NY;RnFSp{en^YMUui6GZ*l-vR)K064vy^4aW)6=!7R)1bI!6a%_zSSqdK}^`&JOUD`ART>a^}n)eo=2C-;m%*c&*S<=n-&uos-E85=`w=<etL0GsY?lTAU7C3S&?y_4--FfPmDas#HO=QO#JWX>&w?slm|}VwCZvCZ4P{R*s<;+F4r?*gvLep!_|3rPqtVIhB}5YM8b5>?<wNNzLc}LH=*OZ&`N#f`@75!;cybkZZDc+jCP{pWM<_F2v_y}Bn-2U@zl)cYHMk~pX%BwS31$-h3XV5p#|=rW8w5V4MASl@x%?$6=n_w#!B2nq_+e!TIwx8VC_SV?(7q_EZcyT+llfxl#b58m@}SE4>b0IADN^>mE+|zO4hrkWP<s2lWqrbm~a=*hM;vA9qbV9sYZ;D*yl{KDz(3S2pkU0HuWctH+@yK;-Zne<sV=cI+Cc&@FFtKtS(#ywHs(0RyU|t8~Ynq?LS>&(5g=XaMl3aLa>||4Hc&;obYVi6xU%+2<7NaxYNsaa^vBU-blu2HJua3Ey0yX!|^_7JBPGH*=oHY*K6Lmf0|)k&WIwhTpf*39?+;O)y2TZ#YY(Q9}2ueHlqXTL`Lw+DN}t(fs<?shi6v>iZS{I`?IZBkC%=jdc2MK3!(!wG>ba&ig~yk1)nrrdwS7B>;!ilAY<olT3<O>j)VIZ)T)mQcmUcUr_XJb2oo-FDRSyf-n7?y^H;2^-#d_X)F9ivWp6WlL~1%D&+XONm<)B)DLehlfULm{{8C!YXGz!{voqEx*4eNpFUd)1vi92{FG+#1;{qO6LAE1mb_OPL3$`qj2=8GfU6E`7t)Ber*0qV9*v)VyaIFfs8l(<OS2U3AOBuy=HhKbQvglrrrAJ5ACd}MuB61KO;6^sh-H$O!qCW&dL~S!yj*Xj>9Gh9dn8p#HAFvw;xEw^Wf%ou}aNGa6le2~TNH=JWTiHOllg-y<H?3`>km~v@f|v?b0-=Ie_`}pujrgRUo=@bU0Tn;KQJ2;!4W+|xB__@gS&^*&gUAP*gV`3U%yacXP{E`b=AXn>53TV4#IHmS6*0H)XzOe7W8Xx^6q-Ak&iSS!yQi|bO{)7*y~IX5tCP;M%Fp15onBIjT)>X!VnAsi5h&fd94+leZ)1*547~xROLM%zTP=I#tL8+2x?}TraKq@mbnWe(n66_|N4c8jN4=$^UQ(1%`zK1B-d;OX4hipl1yATzxKY|wb9?_2|4@d5t?NNqobSx?_cmo6^&C0ohou#!O&X28cBmh0shxhQ<Y+<aRbys*kYBz_m1p)P`OBDZciu6VDF|XM1Aoh4GUx4QrmjP@`6ndRn=EZ@e!!)}0v)1$eBR7);-!b|rP{)>lX@lEfVZ|C#6XCScS+UfP)hQnN!#c@C@09Jd)dT8#m(H7MC7<i3sRoNM+wM}(1}Wc{J69~PJM6>@5LWOZ8}-u?j$0y)I1&A-1`U*JB31qHNrZkG2Nz=Gu$gVHOnh`q>4kwsLLihM5p=fgaa0If_Tuugkr`Q%UPn!wW<%+GwWCy6;KlLhK^?SZCW4aj<Vu9e%*cCB{#o(MD`SWF1g}qi&#1y$;Adsz%Cc0D*=2t7wH-|_n}96?}}-$?@=4o9wSBNhj|phM$N;7@Bga@KCCnJ7JHW;z#5$QOEAg++PwqXCpwuOI)PUdL~<tOJT<Le*GbbaL6zMK*J<~kiZ+0G+Epl%u*fa^c0zNgy3TZY3NBVjHa@RAj!g}V6x(N}>(<=k1!k0(R?MHeSDTnYb2N{UqV7sr02h)d`p1Cl1h{qeBQpCO%o@pU=xFwSH{-VH;h=zZa-!pKGP_bB-*&tl^3DAmpJe*uojo+M6DsM&!g&hrM_26tJf@Q7TxftQ3UC!oDdboMi+Aj=2OmCzZ6W<+PvMM5;Ck#-E3zh<D>4{nU<O-TAJ?(nq#w2Kq?}$F9DG*U#m4j<?CXg|Ojm$$BAC0^LbVJgQ^JKTgFn{8%S`I+q6*IbOgz-lKdiqGf3@34-&+e^>&0tFqc4Zr{!}y0B>MHME~Wf}{OQnjwj*6BXHt+fm^JF4vAy<3y1J|YTB~oJSP5uzJFt==8yfD)=};H`L=BmcP)Oe406@v26uA}>y3JQWr~r<siUU1`UmCS0)e~7qK`4+nzRKxEJJI8}1_zjbsSqGfrrI?1WVuqp#2b6VF@4*F0Zk-Xb}kSH2gn<^!|Z7wJe-&*MJPcSNmznmq9uBFu}DNoCLJG1s{<D!+Dz$7K;A=X1zH^BuC;bB{Z=>C?Je>;+=(j2=}Ucl;+F~kWe@?<gube(43FRH=4`o94HlJ25UEgg9QCk5i3ZSyHk%$~`O0lvtyHw<^Q<i<E9WcV%0<N922klvb}w?UM&_ec^`F4qVQlt{INpRq^UF-kcxAEEh!A`0LC?dQR>x%kW4Hbc5kPTZc<HY9PFD0&Gapu7n^Gs4WRgi!-<uxMn<Pl_-0w_D^5^D>v|{0C5gwwAp2Qw<t^6UU$~a=zKJuUPPR2_=*-mJ9Fu}UdekfnhAWz0tOM?3)J@(7jDzA|pNSCmUOge2>@4k%iz}UqYviNUMXc@w`_;w{v7tX>a_(X(ZeDoF`n9tQku|G+eShV|@oW@niZ&9juO{4x>V6(`!?Kqt6E&i1lCZgLcF>lCRIK$i1XrrZ7{c>0#0M86ExKPNFR?G$5=!@*nx)7y*{r07)LM#R8N+CNnl0fq+(s+PafNb74DF@&-!Fk+oQL_9p%oWOTsqTN6%q{Il+T34XsxV%6R-%-{((O;6r2?|d?z0(8)j*dCKWK~=IetgrYgoy0z>0mZFM|Dix1CWIj6VFPpc5WFD?%(nk}SD|&9W@~8m71BvN=3ywL?EMUBY+w9XDVHO8$~~H#0t5uAEfM)y(OOyWCLsUUHBp>_+O2dgVtNs_xMM(;Ns1w?w7(nHu%gc16v?&cLFNS#768rxO$}X_{8beMik-2U75}EX1~Fo&~)l9?n7hQS$ocK_4_b=n}-&VmWD_h&<wYkx4&c7I3YkgHm^7!n9Qmf~{TdGf{g_uuDh*o=}VVq|95}ndZ~Siq@~5-SnP7h-^T$k5>MPf&4*-43*#fbdO=doPn?C&3f8AiMtCE5T4uqoCE#Ec^!!c_g#><eXW9ehbjP?(cCFZPN#8X(=!<Zw(TMzM_P%0_X*+7-0%B&Z<O?dSw3f<vD)A0XutLoRc9-KG9X3p4I>q^lpEuQH#mMMy{^-Rn?i7wlO^^8&6g4RL{w;fF)?oynRevn=jl^9(-P$~<B17e=`pThH{*3LOMw@5fv)Cm!yJ)L?VGbE?9K3cRU33O<2fEn@*0g-<SCZS<Iwt9LojZzvV;_bZ^N#=5htL(W+2UE9f`-HhDUMkw#oG68gFn=hE!d=N)fI)Enl22E}Vc8l>-lo^y`iwP_s7RA$O3`1cf@3&zlRN*m%7lPj4w$t%EppNl#rs8Z!63O_qOPx;2b=ca)ltZy;mPQy*f2vp^F@QgP9wU9fs?h?k7w2bqgF>VCI-3<|Sr9s~TlCP3*Sy|klTR(j(NCzz$k@}yG$#AaDM_RMp;dW*MpGqcyeRNy(|&xm%|LX9qCu2z%xJ77;*7?iW4N^5eBkTgTs{Xe;sCk#|g<qcfTYZ51k@&Yv3X%g<bmBmcOUlktRb&9w-%AuV;PB3|>D8e;c;J571EaA`7)QVi~%;jvejaUX0fCrj-#&;`KFvogaN$d5_Hri>9(7q9}%wbkj5ZJ0U*IV9d@iI-<e**lYC1!OktDqd~o!|D=FzM85-d6<liFMEq>N7SB^$+u;d4t79k|mV706q^#&|<`1t5}4`m-krnS!X<~unBNUSBucBwzfeMsj3Js`{q21#F;G;>-mfFth)k2^8ljvT78^O>`{`~JtK0{szsCKNVo#EBjVbA6Wfj-Bcj9KY>8RBvWDQPA`pVcJyuM^-AkCn&M5z>E>6cOUh-T`Q}{*wcPX?+u>oFBkW5{xy}q}!<tug|x(S|4x~2Ib!}SxuhTC^-TFlU#mtOr5cBF+6|1cVWl-S4&J^XUg{rJ-vTxZj65)tE-uCkZBE9jT}Yp>E$nc8>6_lu&H|A?6NC!+EE#AG=rv3{yOLDoi$&X!#Fu$O0nHYplhL#ep$inFTMf@>Ios}BrzdWl`axk`Bn{IKVg@_EC9IpgOwDX76+>3w$gl-HAD6&sOS4*wdzH$Ww>3<ng+yqM}|5{zus1<RO!391ehDkF;akTUl_lXz3^VyUqtz&k^^pUe=#XpR9*pW<Uct4CeKFi0Wo)kQVsi0`sS0bUPyCaL5M86B<=m0pfvuo4W`?J%e!K*_2u%Ly^p6-#Ny)Ht<pLSpsJPLP>tJHeE7g5;>YGwcHtS6%6$jh~+2k8y{{k4b$ECyc)ntTF}JkWm2jLTBDI;ZL3PKE&TkX`kq%yIvien?V!@Z4>&?5J(vDU$5QFaX~@|TB)Ig*x+guJRhkykIwlysaTC3_OdwU=z4)OxCJH2^kHSZv@If&DxJh<aEWz!PXncQ;t~|SfC!%QH`$;8TbNV~aE~SD3_R0xj0E--OdEoe!`Z)%bMgC9(&OrA5RZMofM#ot07F8SXQ^6G&u&)5ra?O>$Dj9scL;|30W^*l8+Q<(H%ryz&=MWj2_PwHzP4#B{vR1h<Ur$L_ai;n^2xE>HHkC@F8Qok{5|}?St{X0T3KwbLBLcW%!n>Lq-VT`jin_hOTU5+`?;?=Sz#IHl_O1zp?SoakbDx4s+S!zvc!76MX7)t?hD-l+%uYL=_k+k&5Cj|X3G$#d)_PKg<UjdkeOd+_2bhO_tfEg*fUJN@#J~`iSso#G>;||(0QeSJY~T<vyOYv=m2oFm;O3IgSKq=U(jhg_1mkli^`skR%PIxkOKRalp`3$ZiD;`6-^lyTgp7g%zVUQPhJOnL~}`V9N<X8jbS<Gn316w=L3+wV3u>_OpMJd8fYMZ!x}E<@m63Cu#ilkV|6!}NYy(5SahjD)2P>L^yGsFzzq8V3N>e^JEw+!-vze)$GfJ>E~!v40LWI7yZDlKa4;52q+QADC%Lc@ALxn~et<d8w;kCP;WaOipP3bxt${kDA2Gm-a5mPa0>n0TR@7C2Lw=@1&Lj9#zYmT2^poJljvsqCNf}HEg+NDMw(&_LP%3=!F;n|HX7(P10q2VfMpDoVxR};zg;f*$KS!k|o?Z6sU|}~*2bRYmZkx-G%+e{DX(CJP;m-;^9(geXE7YWs_UOB3og#0~sG9*z%S*#7bR$2Ef_7>j*<U|Up*{#qNh9A;F$`1G%APpbSle*t<)CA#&v3a8PNuUaH3?i$E2dh&Yv;sD%i!!Bwp$4P1EaFhm8Z8ObSWfc5w6oIPtu8crD>(;FJfr{aiw_S5*_SVt5(*6D<~a3V9iVa%Weow1Q<)Ibj^*AveCtMZiDm64j5w+AuYp6PCW9w$qT&gMyO?wNSc;c$0z!1xp?~lB|MrXMU;S376+5yGJW!JPZAzwwEyVmiM&qKu)K?}q(~jJ;yAzLY)?BfyGA}{DmY}_A%{?}OHXdOL(EB&-=y8lU;~6%e2j<6OYyhh(MeaObY!x1SE`|s{nVpS@$$KRoN;w$i#~&_`e~tSeOqY=XL3443Uoqg*CEE$yGymrd<O05X}S<jwqdTrnJ0uFfUjaY`)JT|z3q;FE6A$;v3Jyu<qnH#Ds!Rtb_O_S4CAQtbQ&8J53tx`1-a%f0z56U`sb3}EZm~yC(e-+c-PcqTQrD~l57Kr$JUunM!Ibx=2KeM6CD}KW|Z}F-JP0RKD)*)d{R8&Y2Z3)7(E5{7y`2@+l#yiffcU+w>tKJKpH=_4kKtnG^Hhag_NO_MCA~B>WGlM{qZg`1DY`HH{XQa8wcEh69~%%YDCUv^LSNMb3PddZ`6CjEQ9Z!`?fLnuz31zPwK)2KeN^Ba!M0oPcz+RfmstIR&`NiBG=u_#F`~^G(SpyWJAyxMOEXUlLm&`;fhWP!x;G+8)RzPON-Vo?I&+^m?{!ISJ`wgftcgADVR~pv1SKQe#2bKtj|=?#@Cbgw#}iy61lF>et2kJ=uF6r{rLynK`d_+BVy}H;JX432#Ld1T95)vo-$u>h&lD23JvDU9Ygw{<3VFBd#r0icj#y-$K9EbgG?vi6dUeVqv&|f&2w(2fGP;PY<+=WGvqYNVnu7mInI#ZtiN;GT>hNF$IK(f#*bq4u-QYXyz~c(n%p0<Ny~1XWTY^#D&-N6HCOJ1C;G!$$(o<5>1z94;H_#3P7tT5)?MX$Cg*RaxBe0v<lWY6zf}*8-fLHsJjflc=D#1LyfE{QSXvNa*m`jnYeCmwC=@x$<l0Dgz*nP2yc^d8FOEK*M%F`lP)hQ>DXhJ?fKhb%hqXSg93%icg501faFOi<JzZ`=IOZClAU8Lk>lcLXznCX6et4C0@CIJSdsn{FvF?|a$vxmCq3To?fVz@^@JF{KvpEWfoqS6;mW_$<%{S(0P)aAHWR42Zot;+(%)blKbc<o3DUW@oXAXQ5)aLCoGZgj(2Y!!c=nm|nsg$Zb?IfQ1{2~MbJL9t>FEC|^|NPyuA+8gzjne~A2KG9bT0}#|9#N{>1bQvNmle)V>)UQZT%mTmF_EW&v3J(%Wsh!c{M<6m>Rv~S9H)90AA@0OAn?i8&_GNWJC6V|6qQ#?7UletD7m9$CH=v)jyEWO`iFx$r^+v#nY!9=i|Jw!|DFWeOA>)VFi0Vg6ib!?@?JS0%OXS-g||~%)bcy0+EjhW@*wz#(H8yOi*hC1^*vgJOj`HT;XMcXjBAH!dRV(4CtQ0uAsdu#I|BrWjxNl4-U>X5yF(f(SuF7G=k8@)Mc|M}@Q&4xkK!ZKT9xbB75*{Ny44_(8h1NKA2fOLL&Sni9@q#>2hvgE)ZhwFm`+4cpCfmmjo>^xMr#DAYq2Il=z540mk?s;Y6f!%5Zhl6U|NNj3pM1mSSN69T0%j(1o=`pqP}T)0K-;5CWAFc%V7EG-GbF2D-qRtvrJy92VJ{OdHOVV*jK5jht<X?LSW{6x}WcEoQrt{&GRLXl;M^!c;9I)Mu6kFuq!A&6vcTg?$LxutWFcNe7u@&h8w1-ft6=ISTbxK3N%1jV4~WF`vo5FBhLZRK+rj|tDXqEW8*nw|3*lsDl5rtxg=zP$e<A%*s?(ow-*TiW{^<vnq(90@#E%DKJ6E4?dB<$ke~*vI6QMT0G*ICLAb{}x8a;p7W?ulr!<|G>?&Pv^6);|{q*H0ErV2H@=O-;hI(kP3Ee?5BtPRZ49wVt2e4GwznPgoV8C#&G33brFgOtK-LBy^NUG<iB`dsCg~qt(_UWb+4VYKbFMS$Mnt0tlGuRjRivu9Rhe-}NwM(WUo<znAxS8BPW^BS;|Cur}nKoGd!3#d1`0PlUVGB6}cL({M%$oE-!eb}Q9~71`it?fb4)*r}Z^5MwaS^GG4f8x2W{k*_(Jk5Vt1-1@lY*WH-#f78%CA4<W7}=Q0;MsfttoE{xK1s(H#SCp8$CYS;tl1fp?H-_NC)*`DiO4=um$Qgr0qGY+SrMW_dUEW7{aF&H_u`(>FEO~V%8HnVUx5Ql(A{fC?$v^<!NO)lIig6nEm)V>L(=pzi1N9(0vTfhKm6%&XiMQK^l$&nEas?i&vr3HV-Uu@|)RNm$?W>uz3q<XDi}{{rHgjeKY;c*#KCiV*{H28WMw+H}Be9&Nr=3JI!%?i^sI|)d@2ET(8tF%eiWWrC~^^)XKq$uuphA3!VWQR5T6<y!Y2D#l?`z37ajny<WPPHKtn0dQr}Ff6S2%$)Iz4>?L<aWTZf`i0KZ^mbOI0J*IRDY(TSQzNS@LDV>062$kE3cCMIaWNe9^+IqB~8g8l27#m4JRYwNu_}<0dVHfc>r&A6Wg(rr{fKyzZQTX7z#hWvx8q^G%X5^dO-nyq!1<`XdidI=NuB4<=J#`Wuv=?fY4e9&z+h+TBIHfqydTs<L@GT}7iCY(MB~;FIzivcG*4cs&Fy4Vrx+_-s*b1%VNSL&**3_2CVVhlUphxu+7P>1ItXz|O@`Z?!xweGE5J?5nz2UTj4<AQg<G>G~tMIqZwVQ5ut5#JLr{y@rrFy5R2?u*uSvaM8v_9FE59>9aK<(;{=R*iPH-|*;8uMNPyBZ*iO-Qs$d~UA~+^6~rpW|%K;+$qfCU#|h?AttDGq&V+V*3z+pf10MhFfdVVqc4O>&l)~>O_TDfG940HUuG`-hg_jTM<<lqd{$kDS2`bc;oVi*VJgG7bn!)%JWXQWVoCq1)6-*%wHbMtj;rMMr9^BB2CTM;_DKghJ}Y(X1y-hc$5Sk)FbawemAsoUOY{T#YKfk4YS>~^*jV{09K;qE8Xb6+-UsT18}5?I4TybJ+<LxrZ;~_a63~iX*70h&abw+nlW!^XCTd({5AonHl@3^Fv}mXONn~_=^Cukvog<1x#kg#41o}dwZ#F4+7yY`>yiv`m1?HvjB8*N=ht-tvYtUCwkmXQn7|lU%PTR|4pGpkGynbdyM=rB7Fby=DCkQxI0WD_-r<wL#gtAL7BN`41$`3|+$+wDor=A$cOG2|kIk@2u+(zdKc~i7!X~<`-9SoF))h3zXf3-hg-i{0mu2Nrzl(2+4_mbx=dhHow9kkj0q9T-%X!R6RzyaC18sy}Qn^K?l%<JxRNpS3zz=%`E%Gav__U8v2EVwzqEt>AAJWDUsBlgK#7r=G>mJHpHt8wU45WoO5MSW}`s5X=QwPNSi0dL(oln9%t(3mE4DoU@u!TrKmySGA8tH)TV#_~k-yPJ)2%-m4wLa1kZ0B>7FpRt17wdtL_qh)ERmll_@n(5yIl0r&PE*FJX;iv|7`vOUu_d^<sIO?EprDUYb^seWv0}+SfuGiNE0F8ruk?Dui$6-P^(0p{xF1n`+o9vDtguA0M4kwUkw2=q+nWen8#M06I_uT9lkb&lBW27u=%C&%1?|<4Dg~YH$6Pc4XY*l}HFr#WZWXDjgJP@N#bkRPvi2gUeHdv5DWE8V5`o4>IWKo?YDbPw0M_&?@74j_)!llACp+~dq6CqJJ>^7>z0Nt=w72r|qTy`4GIbG`&V%0XIQDm$SF**F;Gy0yhbX5dJbK($!$?P8H1TSXC4L~>%i5ersOGz(Y_iibR(f(BtGgj;%#QK%=xrxFgdq8Fa~j?*t^>GSAM?gf+G;nKvJ7ClF9@cyv4~Q)fp$bddUE<5F#+GnqqQ{ESl`~g$=$p>(vEzS2$qG%<1vki|G#Sg&i(|j61%e3q1C1PMR6@bFe_~hiXqb5YDfsdfQcbYsr|1{xEtIaUb|R_rt@@WPXBtWAm4VJ3qL3LS$k9}r!vvDay%dVHQE3T^laJ&D0dL(t)5NVO6mG=5%ux_FwOaF)%iZiO%I}uI_If#bY{Cg*va6wR~}oiv4i{^+Blr+0jZ9RlwyYd>o->4XuqHB%ExduG1H==^h$(siW+*lH3~IwAh|e<fm74rHTq@_nKNDOaHP;-cLD`ka`Gb#OwT0aN^#$9Bod*`CV&U=p+%?0g9CcbR^I7hkg3KPqW{KG@G#7f&E^1|OTH5twGI9zZ-QLc(zx6MR=6Os*Q{*yeRcE-yAN8YfJjcnKJGlWnZ|m1K}?eTs*|Q*;`Mr&`4skLsnv`Bkwl{m&KHenEYLFn=oVo`vAoMnl1BUP+Cb(ljF}de4oI+iN=Wg14S*$n#((?ZSDA&)%TnmW%NCRQ4;3slyTr$bwsdDGb5`JVhwm{Yxfrq<lb0pk^A=|qH1RnD=RdziK98BS%*44=Rf_K2StvD9K+~Fuv+H{rW(<nC^wyk<#o*B3FXe2M#^s-UA`x}_V9yqz_<GMq23v?GbGR1Wg*;=tEd}T9w~CfsXIW#XqJFdrNtDgIBUShsc4Zt9lwq~(A>R)UZsl0OPl_H4GUV~`AmlM-N9shNB5HRGMb1)#b>gQZnUy%-#sHY#(dPFaAx9jvM$xRu_i2$G6AG#e)j?=f^?mvBNGnI<;0v8E|3$kMEt`O~Qv~M?AR@EUl|bMNDz6<-fmEuZXbndMB)H~z>MRp6rZCi^n?V$qYn1mExzB0AbWhU5A;(4G2kG%=u2~UGrvI8QYAJtxyJ_Hy+ICTsaEL0)kCWlC7>7FkBt+H8p&9LC_d30jB}unuD0p%Yi_=$dIxVoP2yswFmnBkManWTx&2bl9;7}0-?bAt@HAEin)ot8Ehr4yA^+fvc*2tVZQGSJ@k6=s(P*CITWY@ksCKIJu?WdBkIY^{L{R4@QP|T9{%-hQU$GVJg26iZtfV%q(HbAms@9EAWSEH{UXuRw(X$@m{c`kys!6I3nQ~)T6{F1QYfsSrx4FZ4ie%4M>$*1TQihnadMPBbi5wZeFHI?UP{<I1$Su@r%)ewIDwG*HUpa_azNqET3p1(SFUig=Rs~OGbc8N~`0$0@2GmOFil|)47KkWJU8GXUQiW!wj?X>Q+Xj!+x^+ZgHoYKJPSWD?k^7Ww;r2#T<EKA(`*fm1Y{$@{N2g-TK(FlY*EFWjshb?ltZ_0<pLB1roj^D!zY&ec8^S;G9c*oFD&>Zm`XF0$c{ySELI#0b2p#k=v6doyiYSdc2DiY^o9@QyaoGaA)G>UkYN_Qu<j-~kE@F^H)%{eHt4nm`Xm%<LuWaidd61T^S3sl(?O&*6tL7Mx>uCp<Tf+3ZwPwDuotje(J@~Vevn?}VRD5j_#!#}@;soA@~ss#pD{Xl1ri_8zzuT)NO3vyMej0x4rF<1?;TaAkdqB1JWZ*tcFqGNxoz}x0zn|~Nom_?H2x?f7&I8)TR`0tYFVW@w8bh~h{G7o6f1DjCiEAN+3f0BWCbz<%Yf<}03kQ;{P7y`4rO1XN3whXa*qwQXsR1Mt`0XxC-_K+fi$HrHxAHr*{F`aaR)3)QWx~;Cs$Hz`prfn4I@a+CaFP|co6h~pAsx7lLp{;hZHA4NU#*c}0?ywfaEqbX9mx!&}&Dd!>dl}2D*UfDvKhbmYq7Fde_*QiigmR#^+KXvv?=N;PETihh^(<!$>|x7$?qqm6^+GkW2j)s<Z!%EKGGG+U=3rf5t-{u{^U>8&WXe2QQG5vAO28cQPl=i1762G5>J0Dv@zX0_O3L@RSAllZgMu>dZ~N|`2?v2<{{`3-a2eV{aCkyx1Hl$O#k_sLbzMM5H0D_U1K6DHBTCeTJ#z}NinL?marlZ?*t7~3a=I%vSQ$t`udqP&bhW}ED-q@)sKM`#Lm>tAa4^CC$eLn8d}KSioa?2~TU4@N<6F;+vu9>QnUrmrp?OVJD?7-JT*Ea#6&%L$KTSSo?i-IgDwPb0Fg9trr<9C0;dw^N#!zSJ&!Z5;;lMx_`{X|78V9kHPn;(X9yXI@)<DE06X0JDqa(91CFLJ|k;lMKs&)kG9{CGHm>tefg0Bp15E@+JH)B$5U`%dN!`}n$i+s~%#TVF)z0Fl9$FX~Gk(G-(4$B1=Mnny=jcn0trmI<8_!4-`Fgh0*RE7%bW?ON%1kwssJ#XMDk&?Yh{HZEexQZ6vZ45?2iT=zMY9Vux_n<Z)P~qV&&@dCsw{%vo*TZ0dt{|1Cx-}Q`&cyt-W4M|)*BsywM@;3)<m|Yc#yVkKE>dxgex1EMfTqB2A2D>Pv&uMFpmLqJLsGAq#B7bj{Qzvxw2B^I&uvB^7qRhF9E;F~;Q5+YFpY<tA*CfTu@86mllBgNk+ubwSfFilAgBEYL2L{wkF0(Jy3>N?Rsz66D0AGqAvJ_gVJ+&!W17Ehnx<sN<r>~DgNh`Jxg5J~&Q9Qsk(xSPhq{GOs*kPv<`=4=v%%uQ(c(sUgr4RLS{+CZYbxcQTa!~(NFIq{P1ul1=<1A8ANyuZA<Wp*&J52M!<sA9GEzIqUb$5Q_J2du2&*M|Cz~tziQRmE@^^v3H;g1CZJ{*sco=k_Qp837_7-B^JIG*!$v3p_->IiOyC53@s^4&Z(>t#J0AN~7=}LH+po0pj%uzYCWbRT^L82aX%<dPO;~_egfUM$7ENO*UoZ~X9d}#yZDE5vi`D<1qLttFzfwY^_*}${gkbaT+Wl`K<xWS!l8mEz}Jaa13bhm?QE2s7mwFS*a#>rGbW?xiZ5O^4C1%?*AV~nKyMSmGIthGK509KA-O!y$}gD{Lb1SM0SC1}fpC^U34$5Ub+0T#07ypQZQ+SdB$(0A)*K!pza`FbkhSy>|7;e0fv{$d=iHp2k^M~gX@hDTPbAKyDww(#3ZH49%QA~>+-Gfu}V4r>GmfOYHvReLs^c{b#yC*Vbv)%kzXw(<9gk%9y-v(5VtRMnQ@KE)+tZPP{PbN}&Zd_u$l=kLt^XfiJD^mUGLN$Tpp{5;(T7L%<(Gq0ZCB1yIS);O|<;d6w9*^%kywzh?5Huu^MkJ)Vr(_o3Cpqw5R?s-*zB-c}U=+(K*uKPteW)IIxb1;j)o3>?guZ6mn`4cc8x4kJ`V0AQ_wtK8*+ElD=Vh~8k%aO#1z={9PnIcnC48?-zKdnu;j>hvg8M_87?;D}jg@UWr779MO^$KvYEp94~7XxWby-vP|l6X1COaT;dfxq*GFHnp${>O&tAc&MLyTzctYfQ9_Xr0-9eH%8R3owfAAueXj`0#j46qxH0oNcP4&$`G-hEnN-6@)*#$>kJGPML&HNq?;lrye|L23nhB08kG2zy@?mAC*gmCrADCSly$_#T^PxU<;_cgO!$(RH{371pRS_pcM15d_KekH7IA-540Mtcz6uoWeaxyjJMelweY5Iw^^e0CyES^OB1{j_47PuWJWIE)1NC9j|48KiM^zH3s-5#?)=r`K4+w|e|=V>+0wdwk&L=X^wYp4-I{(wo5Hvd$=8zhJcRnqu|w;9)!}YqQ_Cqr=>Yrbfr{G}YodD>H7~#_LMBz}k;*<{a2+Ttw~9oNMg>QUo^Kx~3mpqMw59A8Q8UGB)?o~=)-sH8jjD=ndVDL2A*ARAFmK7Cu}G4G>emg)^tTTAWy8SKw5Kg>VEsJ+0)OP}vyrX#Tc_4mfrjSJp<B{&yv!wIOu3P;5C0her5R12P;WSAQ={8e5_8lI5_m<wfl`vAQ~(>ap8~4y_b-Dr^n9{0>U{$KqjVYCS4EalX2W|f!lZ!qY#H^L4e#HW1=_jTGB1G%0leTN9L!(ULjS3T1Kh7)rrzp&^XdBxmsTgUAmUcqg(q);ytlt<I;*HpZdnhqB(%5{dCfX(AP0J!cC`l661>Fe>c%~in~*DgV8DikhfAsVx0)cJYOLnOE4Ewmyg^=rSN(9nQxY%SHt^sVw}DsG=Wbb3OX>wBtu9QCl%gOc&Ix0q_`B_OoVo446gMPXFk0(!5ZXPkIC8LJGh^M}61n9CUqBxs{-Dyf3Kjyv102leYQ#MqqF5Hh1EAk1SP^U;ffSvLPp|+Ved2I{Mu7%0ia*dC3@1u_es53LCkSRFDV3xL?;yVW9trRtE2=Q0!22H{-IsHhaEega*(@&Q-q<r#k~$V*cNHi8rw{^44e?i2T)W?lL?k>*_Hs=76YdO-;)?Yv)VA~@sp8DdNk>GjafQdS6HP1^QtYFyJF$DVx4VS~Og-H>AYqRm7-f_qKs7czMN}iziEeNPZgk0>i)%<$UAA+&RemLeGIOQ2xBpM)Fm#k+7)+nd+#LfKM&gCg)1o`7h@mD>Nv_(=8kgU2dD>dzd=V$_0wiA8f}78(SqNOVDGL+8N~9??`^vmS-UcW+YmsxQgXlpZ0Evj}=K>(wM#6d0x;=n&HWN_8Ie_4uOt7=Xj9<)HW}ubWil3sqZT*8Llh>N~0KjNf)3*hFKHv?5B_Ieat#`0_ZZZ-wN*Bj*z#kde+6*mdvYPdEpg)LOAj<L?^Fnq5*<YR^8j0gGKjW6KqSku+in$nOO%Ho6P+DxbIUa$?=Ou?zXmAvPo2R3?_B_3iZuw^DhLb|!VHOZDK|<kmL2gt|8qcO&6&1@}0Eg8bcxzwQ(jj{B$?{M<(Mf_>hK^sQU*8ezfk{y{kT=Jc5_Y8f8yr!a3ZR0Cchj6E$Wud(rqk3Dh&lECw?Bk>)3I^+Y?ce#y~b<@$;Scz*?gdA#rg3BCqH5NB(g|pLl}_&#BbSAi<JB<$fBmxsu4L-ph2bS&Mksu2`x=HVaqwd@oPfBuqHj*5hQv!I=jvuU8S5b`?Lt{+Ov_fV9^`@LTs}ZKFIqIB7o*mInZb6M0B9Mq<qVydbG>J07`X81w#!+coVjm3UGVUQ1tOLKxbIK`P-?~0R@OjlGjXA!F-^<by+<8qhb$JW!`~NGpu_!&<Y`ELNN`GHg>5~%SGP;4E(+u7*NAP!;d2{(nw5WIHYrWEK$ZUL+k-&PCF7slsHj4Kom${6#f4~DH18VoKW@ag|v2xZxm1yBb1=A3ii1mF=;qeu@~Vm1!JtKC_#@E<UR=uRCo4)9&v_{u}Gk~V0!6f?jn5tLM+}Gr;Wb1!kfd`1RP}pG)keP5TU{+PKkdU0VCxP1@Jw1o4MtA;~oXiLPBN<2o*F0%<29`FXSQ7?vhjW;Z|8lb=O2x(pay~`ao!c2^)Unj?K$fFNO!sqN*#5hf%8>OJcDP!PQb>MoM5^w1$@WE1$=JA2>X^eG(mE6RkB`$wIOQ5Bx$NB=2C!5sj@3s4dpJP_>XN5{mAgfLrALpj2?B5ucMR4wyTEc4y3YYp06LTGPJP8EC2ucGM6oO)RD)Y(zAz5ZMj^A;$^N<2(gNJAVw<o?$%O2r?zWT&!X~x+tv>;VgJ$BL$}4Ei^4WKNZ2#s>&1NRkclMylxJAU!@YQ8pkt%f?m$V><<L1dVaCL0)JE`7Zp%n1=mI?GjNuxtOlq~VR6T@Yq>{onN&rCK!rTvkY;(n<pqd~@J~8WBV#op0#7joXEU?q>jCcF#~sieElfkiKUoUvqn2npJ`m(LqJS^6X~<wqf|I$1tjkK=&y=vmd|NuaM)Fg<rb-j7cqe5I%TOY+;B<2?#ki#0NeSPNKr@erQ5<K)+Q9hyV*Gbnix&__9oPq|J*gxUmXWP=wuh|C=W`chcBte?93H9WrHlNI01$dODg%K6pQxaqxD3U$ycQi_<UB7-Wu)pn#I6pEEqw4{H9DumvyuaQAlLaQ?k8c#(xK!uyQUP&a54v7cEg37g<ZU|3l8PI|1bfKD*a*|4xiNzM2oo%<9|Lff?gX39qnwicN;kpdt{}ontW9?SC#WH<00i<ny2(RAnFxESfjQUIEj{WaGxR2BE35^UAvS+RuI1HL?cC_e6GNFTz_^vAU$;Fz`W>Zd+`N42sE;v5>kcRIq%#$-3@B9c7F6ys_yjU2cIMr`A$ix)K?Ii%J~BFGotNvKIK?wLnINc16{@55xBtnB*4g4%q(3T#QM+3_B+_P`g<!X0#_4lpbwI4mT+X;xtxQlTqjXU(r-|N+B#f@{n_Pok4YIh4Py9IA-R~15(jtZ<m=tb(gF#e$llupEeoa*6O#6E+h{9V0XRQ{XoAbB3_(CkzK8LRhpVDl0Co3BPhnK$MruoWz`?WKAjc2Z4+#NfbDGyHjNoEQV3k`nBlh$Y)McrN*ikACZB0*QhnF7?i;{n0?(>fuA2f2!`6}RG*Y@A*Ck0%_#T+Uvw>!btySL<=@6xe#<4WTdl|+W<0C?V{DKRdgg{@hZ^VuIxfD%7=PXymA45a@7mkwJvUQOu*W;VH;Aspwy83p$EB@+yx{!rZQAZv^+<1T5Fs(NA0EA^(?n$-CL&W&#i{PZtmP`!zocUW@%0Hwols1`!1;`bvI2VHJrPS+whb7nbmj{d!i3TVY>1NPsb@9l?HL^-cILZLZI47lJCaFv`DwqSE@7QWq#1hnoK9`;7-##Y?uKl$;I_k967#yuWtD=(l27{Li-&C))3+dK-3R{$AX<Z`=sIL2SeJCz^Ep{PFN0alaV0uqw>i{`~-H!9<-=f*U?>;`~J2!&Ijds^N?iK=_nBiAKntDVHhp(KiqYs-Xf!2n2PQX~G8lLkO%HHnw#W5Y^6ABp6ELIbw)ThvI<u0_c0`yc0o@Ivb#PYFCZ5gLlve!)MfWv9%xS7(j)pP%?Z^_6Q7gZ4#drnunF{ma%;UqU0<C%A0@XkAuakbheyVeY_t!H_g!9(wMAlQVals~7oquGbS#CXO6Z)PP0y;k;p|xPE=C8a+492wVI%#pVtZ8&eL|63-`>u0G)_5OCYM(PCqA+7;cJ(gL`AGJLdW^ldpPcK^o-1PgqOxO-a6XRBPrz~e5fzakRyfBqr}AyUKSz|9*CPp#q@-USMsOc)ML)J57>h_L1*fi@05D*VZNTHI?|z&LV+Mm7el2^%BNkpSgHm1VYvY)Mo#a%lIe_KKh&vVoRVN6TI3d5tR+Xg!z0JgL0*V)%>78O?6+_6zaM>xQ0%xl+}iWTDe-9SEM>>@{C6SO=88DM}!VHc1P@ERUG0dtFF%bKt;<)FpO1`sr+L>O60gJzl_?;aD-ScQ6uDkd4KwU`W2<#~^G>?+<i$x4i#{2?gKGY;`!A#?Qt=EOC3$4-}zvkGwKAS~qnn=YxkwV^tA;A7Ezf9>D%r3l`>M`o#ND`?cpI4ohk*#j=P_-SWa(F@#Tv$nkuHW_+PE2d8pPYA|s9jTY&B1mKJf1joLyB`{*K?^XP7pczs+zVr^X$DroBv&?%i0>CKo4%o90x|Akz7b*}mzw(-i#0RG3?W^yv(zcI649&0LB7|8fWOd!hhRN()cqfqxM`NXOuF1jgMV0qpJv3oi?ZPV^MIAvGnt{!_%5q3Bv>k$Fc^Abzo}nCos}EJ6tHA~wCWGd8seU$HBXzz)u<ItE&57tnnMHg~G_MS45c8AyqGt^NS^MhL`hoi6@2kkgju>j(39sraYED7blq8Sat~IxuZ!)>A0<Vt}1t%Y9WGILAYtsotr0f3~V+DK*eL5_-Th`{&`A_LmtK2uRNzM{TX8mdh35|^MVf!+Qy2_NbxGCL5S~}p-lToFQEpc?dx=vSc-#EU-)HW|tB{$=TI=&a5;qOKiR<o*_961`YMm-yt`qWYBhovA76bZkJ!5UzzklVvVR<8bheql8=Hyfoatf#+0BPlL%pqW)e)x}WhI?iSgGEcBEe;qCnw1Pzr7g#kBoD(aWjC)-O`&I~Pv8|?Fvl-Ei<4F#+qhP{kl#9H5-{sZ^uJ7HT;Crwfr6=C48G`~-%1^_#&ToqPp4d`7B=d1hNVi03%qW2S*HU&Qhi5a@2uAN#A%53cod$*pf8wIXmXp3P)X|4japaQ0(lGQ^2*|mh62-RIhmX7E)Q@AH;6-FGXd`!s0czVg9v%QEuje-%##!;X5@96XyUf?I#OG=`II5gz^8if@{-i%yI#CIdu<C8#Cn;x)E7;9S;kpu#@1T?YNWH?Mbf*>mBonmeKlMV}T%*hklVS?fn68}_nl|#PlWt;tijK8fV&Nn<qJ0u-*CWouu#)Mg@cp}aqaIu<^D@UHJ#uY;4Q@9_c;l`uSBOqER;ve{k-tIsb;*=MP(pQ4R44@{OgCx5Q58U~pUi)BE53{iDiP3%C^O~|GQ+HcXx}#SF9pL^t1lJ&?=)#(#_Khnl~8$eVBlV}s`VWM)Y_{6dBU9mBWJKdQes`om39$zX*bRK;fb*xDjZ17WR26dX4&~4a{HEvYLF@$Ow-zYg^G(Jl&|D%QOd*7Qczk0ZhkRiqj7@Jf!Tn%M6D^cvq5hI8jIW8+5(X3I+Qpzi9qx^Iwx&Yoy7cc(uK`i+m3Lx#iL6h1H%=+m#M%#e1CPk;lMPE3XPNaR(R(LvOc8H>Yf8YlWCjCLsc8K(;mk{NExQ5JBme^;6B&GAYZ*!Fn$ew;zaz}6Vl`=LTgfq0<Ug>Y0MsYuCDPxLTQDa8*gd-M;Zd?H^s$&X}g!~)bbPo_C?TG2EPh7$#%n3z5GF_jG&WPxp)ygm~-Oji2>osfU>ywuHlKnD9Zm&urr(tT}79I1sw)_4XXs_3u{B{m>3iLZ4-QH>qg=8)?9Op?U<~&k|r-nL1ek%==}o)z`-!mf!JcpXk4r;ay(L=seBT!nrf2;bec~PJYr<*C-gwnl9)_S<KSC^(`M&rtmCxO#z%<G;H*;US8#=K>CUvNkNp%WIu;wxg!YiR;@xRX#V?-ZLM0MQNM*{pJe(~|5zLV-2Am|i|NJ8ayk`-#2N6b{sKCJ*@*bpDObk4&c)4Cer8lRxG88YTkQ^1^mk_ysh4I$z=|=@ewPYhz5~k+Hg^a-FFxMz&c%XR+hlNKv(H#%dAG~{5SCSoU+J*#=JC1iH6W{3N|I`u`Ay+=x4pL-efy|^nXNKcGw>#jIj!a)-P#NqN%ZzY>b6oDEI(N~lLpTnai8?L>aPyvb8fQ4>J-sQNR0Ol#uCq?*cAN4IefHqr9Cw@QWkufv6XYMaNospurpm-5WO<n8n6b03Fiy#9okzpgfAuZt^DmsZuAqm?a^r6p1<3bSrYegCI%?#PM66YUF8M4pbD6RtGXAI6j60nMj+_Y0(<ggoq3B#3qn2^(jhQiuoH>~Imo-i!SE(#PH0Oo8zLyrdCCdL+m-dL8*I%9HxPL)WyOl4XRhDf4pExhg0hdoU;?y&O&w5O%ojZNHU2vfKjMYmOroCsiYC(GiGN_e%0pbn>jRPHN9R`TAVphT_7)BwK;_6JMM))R0Mmh|}@?YDvG|?t&ToJ8N#gX~eW;_&-5aG*mB+gb?ocJk3^f$I!PRPC_GG-`m3ERF#lXFyMDe^PEhPda`{~}>zTfe#F^R(c8$ZFH_=&pcF<FP*thELle<~nY>sc{Eajun2!?R<8(C6-t56yUz)a*Cr;4;qy#trbo)rr+%ZaKQypJBd1O@O-aFw&PB-fN{b8UlZvQswIxess_O0P7tdFOZT!w5;-IYlZ9Kemf^JulGo&OQ*$Ey{p*)wI7NA+R<XqITM8j+rSI2PMTjYvHBoQ0xg=J0PBBKy7Qv@Zb7$NkTTUw`_a6n-)~_>z_tQ_?uRV~H_@n5mfB|1C3h4AWwCNDyJ{j>fnfW#qw9&0JohB_Uj&MK|qE1!sXqgFrp~sUff&Dp5Kb1Xb^l_e8HI%w|a&BD+3i%tzqVYA-H2;ZEB6DMTffL%wVordfM(?`SaTVS?-(6bd2n24d*2`W8qoVXFJ8yYD|LnIv%7IJo)!u>AJ!Tw!hhhrJ6|8Tr=;gDUatd-&h(ROI(tCl|D!&58#w2kg;14knlik6<BdYQhvhyS3`YL0ssJz|yJw;KGcY^eMU5T%ay15kB@l{s;*+$2<Y+`I5^Nz5HB?w0qJJicrXf!nz{uMv;4rUmK38S;WOBprEl{D1^6cO}Dc%Krv1+MdBk{U1MGRN!kj=Wk_%6ubHh$;Rr?~DJyJs}qv4|mn}A14@t4ktpfR%9CI<Vd9V?rEn0Cy<i-_DjEz3G>x!GfAg6954!}k{L+2WmMSRF9BH$3VsD9-0tT1nke)_!N=Wv*R7&U6d-WHJI}xIWT4l2o9MVOR(F{mQ@;~|Or5QjcTpuD^gQi`;K1%osGC8V-UQv+GE5bZmA+~c#ONeFk11M^LUhaI`*M!49`|b&$c^&JS`JzhC`Z>>wN~-0>Q+xOJ~S97qVoAvO~|0WAXuc6F^WGBPX%<x;>B6Ic=2)31i#=M8NZ;eYy5F`wTAjP!$<X^V~F`DafDOqkN%LmO2Y(`08i_!V$gF_6aH45@$~Z1mrqj$+eLPwJsdn_?iOOXv9LniF6Ml(tI366{vhW;YS(du<5G0cKyry3^mc|pxc!vZasjn5gOksJu3Nw~s<eVA!-&jV%(D1`SgdR};*-CVZ!Rbh6LS7Hn&*c}-dOq&=HK~b+F}$qSPUYQpHEf9+A{@Z9R5zC3RCO|P(;OtDAphG(0Ux|<rkL5v=ehp&s``6s`MN2jp<V{O1Ey#y@rlcM!53}kKuZ~>(u!=O9(Rim4$e1Jmw8}_@iq8y@TF$t~SUQ=ReLDDSILsmy?p0Gn{cwIj@m-6jS=;Jmr{f2jD)I0W!-l+x7JOji9HmTF+zSKat4E=Rr^ly^YBTaBIJt5+O_(ElaMnG=#KhuJ@L{`6z3FFf&xdH=fUVX)wq>?zjsbs=s=A59n>jVQs$GzZUi$`){`8mUN)#Wabt}yLrt(gWuHfLC@pHV9eH(#8Qu>T$ViuUuJU3zE;1nekm;;xOY(O7?^9Km10O_$;ku*X_lxd+DVpUflD-n(W+BQr7M80@dj?f5P)3U&FbxnV;`1-=}2{Y$$gFL8f=R^L1nt#A*8I;3%$Z2BN^UG!JMpuYrLMH>US6X4HRJ3jywJNS}l}l9=KYa_wGWz0fv5Z3rn(5S{bnc!l!ntdKFw;wPY6RMssW>X<S+iDyyTsu8jCinWYw}qw?2((I%GY8sQfrZYj_O6!4cSzo|B#7VP-6|MGJ+pCq&^L@9V{%ZW@4K!^sYmwKqD(u~%IzaQ&}wtx9y=~M!V02)*)OElm1QTdZTH#f%%dU-m^7uXr?_>Lyk8x=&K=c0y1OStA?^D&sZ8ZaFb@%^h}`gqEABZ}IErs)sd0K<@*_$G?@Q=B|lOQSi28R&##dT#wPNytiQQ<wxOCK^vaNPdnl`ge?L|3~Or$K*QsDT!Zku_{)N;fByX?>PrK>syzlW+5JXW?tG6^s;{#wAl?BuEie84m8M(DGN0^mT+wqErWbTB+!jhs>7I#9o(p$>@>R|-Dj5)HGum%UrQ$V>nJ=`3m~d{lLFzu6Y8tw%Do9N0$cZ6nnw@5CbEo}sjimQ@Uz=yHM%G6dmF9yp$9p|F&F{5A(q&~g;FxJ{h>ojLGDPPKbxMuSrLEgTV`Ly2|@fQpd-2e_sYa8FEMkv1uPjixV0kTPV$H%3Y(@-?Bnk@YJ?!PhuwjRrl!&{B$6hq)}!oM%mFwCcaGh}gT%5@L4dkC65cC%*6hb#MSeHITjl1#;N1NjJpQz<OqC3k^WQjz!~_9FyPQ-_fFNQH21nL5e!<IE(vv`;#qoo+eV6D?nYdqJeXwQ>I@17zged?Ig|mf4j&-OQu)XgEW@H?SAK<Olxs$B%2&{uF(`$v*FT!(`6c2d6S~9L6^&01k!++~0Sw@lsAm^!pW>rvgv8ZOBT*8PDN6WTdViUC7-lWk?6T+ug?JPA<ds)zm>469R&MLIrCy%7E2+}3;&6Wt1@j^%mlJ4lKf}O6igdp(nEF+s0OK}-VYwkssC;c~CkA|}k^0~IVsp`kTxkAuek|e@7^r`eMIbrr#>ji6cn-n>;^{?zVQ%M@5jY=Dy<KVwaDB4uQU>rn-U^2}n9NoX8=!WmO$2<H?uppa)9mIjfLX>wx#JP3q3__d<fXnh<fq>-2g8A;#@S5)p=8Ila$Y5jw_+H87=O?g|8z1-JVkak>AGwyCN4;$|A`F7LX$nQd2k>+$u-2q4ZuNHuxWP1ch8Z!-)O@p?bO0zf*ZxsEuWU_y@^UV4ug5SMC-Fc|Ze)9H<;Xh6awot4uK5}cJcr<<V$nq=2fiLzRSzqdAy!{Yt2!YokD}~Njll;xv$uNPBy(`uz4EWA7W3++Nslc(xxq?M##puPsle0LETUqLlr1x8cIi^&$On1<>Ja()_CDVu(fvz*)Z<8OdgcU9qlfbgFH?^~eNd=+a>rVwr^3Fip9v+je=*|`pXY{gz$LAz^WU4HpDd7-np%D0L94pfuiWH%R(CAcTv$Fju)qNg*TFDfmIs@&!LlB^j|`=p0&kAk|7~`5E@U51TM8KhZP`BWs7NnC4kU)+oXGD}y<HpMzRCZQn`$YU64jG1*Se^&EiVi;H_GhDQ2{NdUm~j791@zny+vapOz5Kgk=f{YUsxiE3&)H-f29yI{5CwZXuunAhrL>CYbgURl`#V&I1<u9H%cZ>;Sg-yj3X%kUbn=zyK_nf3p8_ro5@rJ0gPVE@d?6@s4Wt0@Qm_?S}yCU?VPSZwt&!fZc5k~*3*ue1z|zH{h<M!RDV)^;Z1355uI9c?Bwbg4CM^zsONb;iV{ah)4ZrN34lW1Rs_lk?>Qy!)xKn%#d>m&h@`UOpQDHphunD1^<rEkO#*L54NmcT64!G@J;MhfMKwCfxNs_ryQmn+f+Z`-JwY_UO@CcQ;*T1qk*R8vtGcey@vrOrrqV~jp@>~5d&*j{bJhf;!33w=5O(qYf?``ARG@8YM=Lk+NZ>0)z1%rvlG#D@H-H?=gWD<pYey$FvwssC^0gm_LMZ5|f%scZbelr@-bP8Y!=scKK<#t&rP*Tv_)U+LfD%~66FMGVzfH$K5<X0Ts_cazlBR873c;@0!DLMCq$qknfKH!6-oFt=Mk^-MWy?^1<lQimG<yS;vW&O3;NGe)JqSCT298Mko(cRh$U|$vMcN><aHr4fNW%;Qg9BW4>+oj!uP-j9l$SgdC9n_53yB|jq^nzGE3H5~LE__BhasWU3T@9?k_>%&T`B$7RS2IN3^ZX2iF>f8#d^(Jpi4$)sM5L5Tkd-X5w^jGCi~dCx%b03z3$iIkaW_e732MdWTp?ZV%oj|xoT$LBuscAB$|0VaZir5R$6HMe9I!Sg}ep?I#D+f5^V-&)6f&iGhJX{JQSO2W%0t8VC#Q^Ape3<N?boIc7cr)vA$-XoL6G|ka1C4B6k?~Jd}G9ngNR}@*2$OURX(w0n<SE?bQLc;0%GpYbZ%L`TxwXbrTmP8pHdY;6%seUA|;<Y6#m{m~jpc-usZW5n|`=HJsOon_eKKU@8l!rG}FP3@GXos$KnXSK&|9$kiU(K_d61+;!5nSBYG6J=sW;d3qgro9Ce;#vq>1ftJDubY$8~i48s-3UJ|h5;l-~gI(_eK^vvEsbyxnAQk)`K@4RsrtwFhi!b#NypG~EhGTjDJ|#(Qyr`aOS~CUr(FtB`;Hyhq5D=&<U_*SvB-Avt5mdD$p;!=pPA)=ANDAcW2c<X(Ai!6nX%SNKW9R3i2$FUf3JByPK%N>5Y5YzHS^llf4$_+tZex+8y%pgxcWErt2<?n&Th7*iMJNerfmFg=QoUjWXyD8Z4m2q%0W3sH+eF==UaNHeFY~sXYklZ`+Xr&5#B0BUU>{h2Q#wss1Qt7}ma!oHhqM-x|04o=d!R4Qd_Mgk@CJph;hyQm)rEb2!CH)tcs`~ZfZbWG8B5?diLbZ@+B9m$hJ%`475p?4o$h?1Vzj*~(dWBa2XV^^%-Y*JY*=bL=MYuWLAlGCYR^n~a|nN~_^y;iBqo0z7cXo$`DKCMOGkBN4$%^fJ7R`F{h$j=fyfMd6YzdQV6^@QMeulmGGSqX<!LLFfH69#o6KW&>wPP}#4U0loFuCMY)697Y*}o4#96^Qh(Yb<z?VXz*q2{3VYS1PAJBs?be#!xA3ad6u@Uk;DKO->Bg*bH2rjU=^WVdBl8Z=xH2O|#FC!`I3>;OT+Y&DfD0RNgx|roEK<U@%S(tJ<uM6a;IEM*r-%*oNVtXS*bd2Ch5rY`F{EDUZBZ7xUpXK0z1>_Wss=TsKAxA|#Qcm8>WKr!KM&P*+6u|eDL{36SA3E6Ok47FOTT@#;=r+}9C(;4JuX_Z>ww2HXJ;&okuirYo*5R+EF#{Mt+fYdjbF7Amhp(8+c3Aj)nRE+R^RLMSOJJ1(8Vb3b92!TgNb-F9zv!4NIX1X+G~k*75nLRw!`^`>OxBUR6A7#tJeC~^_0uo77`qnw&)`j=rFXP4!sURX$7u*Q-1DMU!a$iCbfCSmB?VJjS!VHS!Y!7{1sjuyk&VH~aOb)DSm$64ZrLMuI74I}oz|a-E)A(eBw*Utv`_P67d<>Hra2UhF6cTzTN6QW4S2IIJ9{tubc_?z&$J{j-CX`0r^&w(aEh+&t^`Y~J_F9H6!nPfGH98lTwdAU*F4H}s{MekHo?XK1R!fK=i;u$kyoA~wBQH02_dYU3Dua}mz&b#LDT%08!Xk8_pjg}yY#OVIaHiDfHcsL$Y_~~x)rF|+TN*ddSbV@0Auqu{M;yOx*}_}q6}_OM=u|5=B7to#pq+ZynWZlMq<OQPI*AIjMTqMa$rrdxzbrba`sKOW@Hm9ah(nZTk}vJs?aLw*|NK*txEsPaMd%JPUBjDitOO>^XX@D32X}s&lS+}fIF#``?7bdTkXTOk>bv6=^8vr#*if@T%B$D<mu6-!VJFRotc(&Lmwxn^bh8rQlB4$P_<-7CF!Hh{;U!n_4A_HkKcn6AfWaNfHXR2?0IB=Yy(>Dd?WX6!~^0Vf0^{H=2f)oYDt7=%m|cAtd3ka012mw{!o$^G@hT3-2sf}%}=6hYXD@n7{R!Z2CLnc5iAyFiZRn!{R;z*)duY;J(V^OyZ(JTyUoL`l(h#+k(j*O9JFsp8&1#ZWddt^Q?b}`)?|-@#C7R4P}NzQ`;x-6q~&1#yxZbcdMZ)0q%ff{dHF;zAj{VSMFhXYI)ex%z$y{9U0AANpxM<*3B3Fv>ywEq{IywRKc+qew7Yji3MNJ=M->G%{Hq^7Vpj@nDYTuE3*vyQF%vNg(kgD$?+N%0PdQZ6g_;5LK09Grko+;<3r{S@TJ@CQ#Vc(K9tbjB`i&HWFPn#-zm9=#{sL4U&6t5Wz5j8+66kV8*hz9>A2sUJ@CY9ml6r`h0@}NaGI+-baqpHW?;hlVFE`Q_v+-I>%T3YAgPP?cJ%XA^i<P)A6u@;G;iE+8o$0Je#-~>y4?y2Fr?7`JC^kM3Lf%vji8Pq{galv(G~&b@eE1)=CT7NUB9_wOl}=k3e*sq=9ssnDV9~**8D69#-6RJEmRa7`I~oJ)=)i6&V21X60|=pn3X+T32bQ(~8<?73V*_UbeJ6=qHTxw*&x83X5uRdM@pK|WovzjdtJ#_SGdXKf8|MV<o1y7v22t$*7%Uh*w*`ah?{Vr-=rXc!M|>#wC{LPoF;wpge6>apcsVMtA&Kcvh9}6D#p)}0ecO6Ge;b+=@HR#`^;9{~j*AnS$3*-4^wMqF{m0D_nT-Af4%HYB@swjMGzG#b<to_B!-v<zXbOy&_kHr!^uPB;MBxl=U4H!>!R$o{rAYdQxNup}HP>(Qpe24S^B`_8dxG{&CU0=4z(K7&+%Jin`gK8fez8~H$@PT-MifG5F4}1s`rViMAkDVjeJkD0qtZZIk#LwmntBK0tU(UYudMyQX_#QlFNM9H@yCR6J-r<atOCtRqr3_qd_^qwQ}05T>*)El1vak3(FmKEeU4@fh)Bq+3q7N%6^zssEM}iVTQTwxNjL781>3LI+D+)@YbcjjRx7^1g&~36bzGEGaBG|&z)N;tfK2BDx4{I4KH=#0p{`b5?#*=a&(^#7OB_a&-&Gl{!>YOOd6Ow=u7wpTam8_*1o098e4b+^kR!lMdu@X~+myHsXcO$UZ<&rj0AOa9M+XM_j)Ovj48lnBFwHm=;>!VwnGH@JD)WwPEqg#^B?D^fx%bfJFhost!`K83NT8|8imQGzoGtfah}j02hptj5;+*I*nqWFl<g&g=A}Bp;`=mq2${`v%gu@|ZG&(5l{hqp?MejL|DDg5ORt=KFOwFyS0%o=*R?oF}(-opQF+r_ldwWHvqCW$rwB*Ftf}zzm8#cC`eR7^M(;;KOb}dEIYY+e?{L#Ylzss;>rjyJ>8qH9me%Cx<4-i(EeMeZtH-egOlci^Sv{Gj#dXkEtb0N`!-0kwnvcP7nTz$A+p|S9C2+}Lv=~w1#t==~KpFKcnDhT;=SnwYV#33JG*=>Me8?3()CWd9V7o5d<)HF(v`mqnN#<fJTfXXwJ_lyqiL_h$L?N=VsQK!r1#ucCOM~lT0*#W!Dx?_6Fum@Uem{B0W4+^=Vz2(#4a2veU{|#>)Z<jKqY$*%(Qtd4vZdoA`dU5ra*rJg!FngdwP#ye_Jq9h$5qc812}k`4Nv{c_?Re~prWga_u=)F@(PEO6*$BF7_p@JB`V7|I4{HPy>kK*r(JU%5*3<UXIyk;)D1n9miDhr8Ro=NdneVgql5rp#{rop#ZJwwvQP9_C(pZ>)>}>#bAB?T(M5fJiX1GXkzKLHvUG#l1Z!R@}hd<0;VedqzDLAigXRFQ_jP`x5@MZ9c0U(K}Y8`5VWs<xveS+ZR<<e53fGxB^WOQK8kcYd_<|?Lk2hjON^e-oeeMd-jsnnT=89l#dI2~)itmDNRNW?S8^0SmpzVjQ{U^K1Jr;<qxS+`%9u+C$0V196a)AmwrP~cr-_(IWeVlAF6!2MI^xsb%1uDT&fz&6+6uOxvr>+%ygA^ntV?~0N9ltrMD`0*lJmsK@+H}Z-m7pokghNzW9(kRWNqSoRvn4hK;+Ns5v4tZv*aBB8@hSZQIKjOBq;TQXJ6Tzn|N3BQ|ZxZU^k5kw6eS>ur)|(;f^`q^j13B=y#%JM)W7xVwec>;({S%?l|H~R)h4I*wimpTr+Hzpl8hGZp#!G8Ah}f%q$Q<FYB<k0t3|o|oZ5k~#tvS3+;QaW|v~2QmsR>3$T&CixH|mivg|OgH^6EStAjX^f_*}jYt5xYcaUAH|!c6a7<lL(vY|7}I(Ad$Zk+7FuTFjxnOQl!04(8$Do@U>f`v}9?AywBCR$3kyVdPKa%I~t7p`oKd9@Fi0BG<vL_0{iXw2|P~x-geqElNRq9U`nef9~rt4rV}TOKPDDnchjF>7{}{5EHWwJ#jc%@G(6Rm_(Eop*JMPyR->4+{yE^4cE5{fUg~l`8J8=Xqu>tKU~hWrE@U$r)O83_fzQ)ZhDsv!aC;U6FBD{UBUn*gK!A6R$^}Wb9M}4JbZE{cA<vftM!~VK#2cQ<w%1H!G|@yEPt^p9+BwA4(Y}NOG6j<v2<JhFRMVydVP@q*UwQpHY@AgCFWbUS!WE_rJ$i&RO;N+EKgGwoav}2$aF+d45>S4Nd*~E_8zHus6M_qw4uY|(hfMI;{tqo^rl|zSEll1Y;gfVqnZI6d4k?d#N&Tp@$zf@bPCzQQA#F$3ZTlk<qUa;9#Cq_MAe^8iP<R=arWHjdSCwvb*hZNM1o)pn6n(=ej=&MZQ~e^_QCW-ia^@`WwJ{Bv^8Rq=CGo`UiV>-W>-##CpB5dhHSsR;BGKwriz%lTIy8Xf^(Ee)or=|^Bj8Gq>jZnJ)@+5Ihj}Jh78$%m_E>8yDr1fG+>_vsQ|OjV(g;q%Q7GF$aTt8M8AJS8aK8^bvZRm*`QnL?`D+AY$rvd79)?bVI{8$x517mQUoY1__F!HMo?zYrjg+~*1yVf9Sea;^wg_m{24A!BDqN%hOV8g7I7et-)<)uQ(G215~H$at!`D@QJ)InirO@NP`TcxC2+geQ}{@Sl4yyVb7Uqir>A*67~}RS9_yzf>TvccB=!XsZ4M(!^<%zJ@F9mcM-UhlJE%Ur23N|Y*4M%`7e^e$$k@|t?*<WYrcJlJ$zpftZ(bn-#;voScC4nY2J!e9Tp&7NZ;I|@xr-Zn`m+NaFmcn8`dSc5!}tfqe^zexi0h6qmo*X4I4@!(d$7HfeF>@%R@pyA1q~NBx_m}4wolc!iQLAl(N=kqC7(I2PM%{bTVQokN{1S%x-sJ<8=*wt@OU`A@_12Q9uF;q&EpE=Xy`;8EG=15WstE|mqy8x74M{a^-prSF-se{Gah3UUt$(7Cim{352-u+3{AzXd2M3ZN!lX$QfnH?$xZ8NC$rNjUf95Hj>n@MzBu`3bHw8{r-e;E@Z>kL)}%oLmD-aG^jPJVA43!cdGT}Cg0K^GbUMUg^vAnPKMP*Wy_5mkBzw&8p2T1)X1LLFTt}NW>(lo)Cw~nzUq6~7$1sufVwn~jmg=YIWP-eSO7quK`yoK$0MeG5y;|8S%-M@HYgEl%HXj$`n{LeB_E^(fuyqQSTeU<i?}-!Fj^QISM(U&K3Vcfc%@+`88MDj>xi3x_9GCxBkdQvEosb;fu9@#IB<Kg5@wy<EQ}YPHOD%Rmc&q()``;(pk*=!7@?qPB6K2&;T07TWuo>9Z1Cw+sR&an;w@t&ljRO)^U7W8-U+6l68#682qQMm(D}q5_hEZ)Y<X`OvT7DUtHWhQ5mKVS8xg&sHbqOr&|C^y<P^$oVEEuUGV=mm#g4ck-TWPjz1t8j}vr(O9Jjp~TE&#^&#;(0JwYxUw?7sb0E|`?`Bz@6RA_M4jw}RF<gI&lg8o{&e<Tq!)g28+HCbo7fTru=5wKBMEIWblWPCdX(MjZI}#x;!st^cWu`L1U%sTdhY2dy|`>`dno=>R}O&3Ql~{%?x<Hz6@qJ?<Ie-GC+c0+mTR&jO|}y6uUXrC2Q`Svc<FgkZr0`lYCn{?ZO(J+B48o;`yXZ02il&O4Vb!QCsbsbG@D2;A4zg^DdC${>mq$mA8{RR{vTEri(CCYJ&k=u*lqE6kOUB|lR%FSm0UMTc3C58kKOL7LBT3)Y4{?o{qBKY71!eYPs4;g%d?XetD=QnuP8SuOO*nP)7(0SjQXHL|<vQ&b31{(<dQDZ+lh626j|X8PHT0bTv<Y`nL$nMmj5PyKs93s&}iWQ<Pls*RXl?^*G-cZn4?GJb#`qK6X~@L=Vt<sZi6^36MY6$VRrZ~3ERpa)Q%Kw8Ay1`SK1NmO95_ws|uMz3p)F)vYuDSk7fTSbh^KOp3KBGQl>QEcSpZNQoqvDYiFgEK#Y2o_>ufOSjrnxdUp)C$~{WpJXoN8ybybRt@>H|d#3lLMFAR6?6|YZU>vti%DGk-9QPl1~Uq2<3Si;T-5dEca5ye2cjk7y<m!&&ttca#t1)=UW-lCF7P;byI#qd02pS@PibFawhu4;0b#)So-{?$I!4fCA^eI$6{b0IJunSq&6U%q#I0HP=k|E7VDctYg@*(_m`_eYS?PsTf$cdwWW>+-yE-mQl*gj6I*}dYr(K7{vB&#Me{dD-@x;DNlL^Ji$C6Ojmxf{WOorYXjRbl!^5*udINp!y$}L#BakDlo&6FZo3*KfXMIA6Rm0O3hHk3bqp1)Q{E~CI+PWE<P0)bc`<RZ{0||d7;bn^zGY)$EZHa;a#ezU~?^fz^KYW)?y!6v@o7hP39jUlV4z!d29Qa9RhQ%H~@8SJ>O|wSH{1~L9U3#e`nu!gm66)(Jv3MzaDyqWqRrb9o@p~8gy=ikfGX7dckqMN{ViveZ#t9nSIZ~^xJAFQgW^mODkN2m0N0wO%Poa9HIQ~Ht`)UY9HmPz7D}tV$n5fCLmWy1-H>2g_K&Rc*syQ9^x_%M-1}a<0cI>7a-_HPNF*U`iNQ-Q>V{kA;3Jld;4NzW@^h$F%&gSG}Fp`JwQ_qF)TVTbqihE7#6(!^2Bp|_2MUwzLScY!It3l_UpU`u5bY7jV!kzn3p>Mg2Lb*4r)xGugY)@-<@FI@DGZ|h(bXMJtN=<@rW1|gyg{q9<)+@F<+)CN8B1*NpE9hp#CK8S3**73T%J#+l%B@`BxsJ4flTf{$>7G=XX6Cor8qJ;n0B<3n^al3u!8mBkjBPk5{S;+1M%>X;-hp{K_d#fpKV?*>2d;b=s*yp*4typW^z(*9$CO?}`Vi;a2!bpnAt?mV*O3PqcuW;R21*XXFUsV37=c5kNUG|_tYsfs7NHs0UEx*yJhWj1){AQ>&se$0iKD2T4NtmRfjA!f^@aDG8;SIy*9y7!s@d>QM9CeA2}MWl=bONFgsU6CfLtw=9w<A~A~L$czyT~GdfF$V2r?@UK8#%Rn_=$nCtwcuw<7MLt*JyokosPYgasw{3Km!_7)<eZTSU24?U15%#}2Vy#MYov4et<*1Bv7x3ctey$`^6mnkOfZ5MA12sO5qMCCDc5;=PNsrT3M3(e-W6=E%3!1DU@NQk1iFm!EazM!*ALsE9vKmMSU_Lws5FXTYQ|hFCI+?!epe3NgG8TNUjpU{|oSf?FUWxYG}718iKwk01`*y3jakoEcQiO#|TA?)<AR#D8Op<pbg538+Q9Z!neu_&giDhSa6vFgLdGzhl<ZP$o%;4BlAOv?_DqbcT?t=^p^>r>0JOeQ*CgKN>^17pbgZ3x}9Ixs~n**hI1EQ6<+(W~$|~DqD+bsuc7p%|-FWgQ~zI0$|P$W{NoYL}D?6>3bPQ?feQyJ%d{><~SCQPB~J6XgiQcz2Fgxc_F3r@+JHG->xRmVzsT-QWV=0&87=|S-HlBy?940qU{QJL7v-J5X*-Ei>Bp73^DK2pfz|;(O6`3>68{{bYnO*C`ZNS(E^T%3cVp;zfvG$4ca7FExb)3X~Y0b{U6i#7!u1v?HQxYMjEmaaZew!q7v}-D;Ssx!%r$_W`2x3&;`Kwi*J=3$%qpf^W(Ag%!Xh=K&%5&R6bcBC-JUBZhah?&ElIBH<wjLZ!fj{vI9LQ4K;s`erw0phB<JFVlyjPqw9;tKS~GCw=ELC<u~ysZD~mA5pD5@rrpZFH_v)(?&(J%ff$yTa<nK0YcN&z7O-&8jEm%=VdREn63x&PQo3F;`#21|$PS~`>#7P{0%}syOrafs`W`hLvq7g9qbaiOPE-rDWm+VrfRq~u&VcN^A|b96V6M^_S^3{MC$=V7C2TR=azH3ZnVo)-P02!usVxUtnQIIRYWBN#NXIxNP!KI|1lVj7R-VJB7SVZDCia@44}yM_bMjTTv>kCR)}A{7hy&eeSb9KdEE7N7MbVeVz1|UZm>ecxau6!&IT(`>evEQ)xYK6>cyKbMTdUo!zpD{AgKIqbcBpv3>%0@PC0M-8e++#96KBLDR9DNwwtw@g?p{*-w<NEA8+Rszf7kznZWr_OvTN3Jsyz9?@K;*CP)B|0xnMZQ+1&hSHMzQuz88v~5qlwASdHat|A*s8{%}IaVL*(dJR-Oj0<X{)L@@p-%(JrF$1+Kl?KgDJyo&F(Gb`}nA^wR6I4eZ0Wc?7|*a)fU5D4u9s{=!btY_{B;)FId61BUb^87Mn979AAbWTV<D-^L9U91+tf(s^`vBvz3aF0(fhkhfagNzyIf@dHtDwNkto;as4`YDOni__92N40@jw%n#Nl5R-z94130>5-KyA#EfegWD!4Q)}0zV=o&T@q2BGDTQaH5|nV9A`bGQN%I}hzT}le-$T@X<s7ABKpihlD;2spKUXrB=fA4Y+|Gq6Je~pbE2TX9tED`SL({w#kUUOIo_Lroc5ISqE_2-3ZpC@QYc2lyq@8u$zg8a!*HnT#JFo?*?bs;l6jy!^fv)QirCeg{%i$yAl)6_%kU~Y~PEpR585gKSm$kSwz_0MSWJPdgOnR1wkepFsqps&6F20eL;Y%;c6h#bTTEqN`kCIN~_xWuVzJ7U<irJV>cD$)wKD_KBq*@HX>$IuyyJUufp9&>Lr!sATXDl_8JliF|@lZsPwH|gU(<=iHY&>NHf<8>!18FQ`U@5*8cM09r#TZ^rv3To?MSX+^{=kG+7+sg(2v}&qZC^`APiAg+i`8Vx^C5Uh_AZOJqTP18qs+R}^5OFc%7U#rp7^`l1xwzsgrqyj{%&6HDXh~wxzcrl0j`oUMMPc$_A+x~F(WeTOTn1dq&<5m1}bNJ@E;>+wviITp1`azL{gWY_&B<V-6G}cS%k=5xyR|I-Qo_U40}wBI)dFz^={qVkSa4^i$ofdfV=k55sPOSK&WOA)6a+^zP;0$-09B6T^_1J`K_&8-4quwRHN6NACpUzU%<d@X=j)5h)g(<Gg_!SE(@9m{x;cL6j_F6Y{iSPxgnYF{L6<NbX<K1M575rkmrVmPqfKRA?j}sJk@H|%_=DUVS`(kRXNhaO72A4A%wO{+SrIK@^aPvpXQj=4idF<^!qiIO-FtC{0i-jKJu&5XA6%>KxP|{m#Os3e*^amWauD%Fsd6vXr;DCGT2^;iN<gf>gTBBB!GFhN4}*P#uZ#3CL-vPryv%!p1*Sp0!5PnQf-Z7phK*Q+0#Vsq5zPJVJ?e%BXCwDN~-*a=j31+grMuoP*sW~I~<y6xFaU<>U$LG8%iCij?gR+KF32bwf32<4DOM5t{$A*IAzj~CZJL%S!ZCZS%QtBmHUg2t2PFxcxAU*a~PU}l2Z=_8PlBDLg)IXdkjaG%nyuE$_O*SGZ*}eb^*P_@887_aN?(aghp1~IWReXsFF=9*mT9DVL}SP2#0hr1d#bZ9#?b8!mH|iN8`JnN)HT7cd7VGoR^^-N#({fGRh~odc%s&u7#Kji1B66@TK87#RJKXiKqf0fh)q^T%}4ovjZdt+JO;y>Vc4D%q=pBYwS=nuLH!1K~Lic8F_r&OiO+Keuz33oL@VZjDJp75QL>>H<4`%U<2Vye_%PrCZYWaU53wh)&K$hih^CWlzcw12eK7U<7s6`$9xVF^>dwEr7Bot!Mk};)N9@=uirv($2icN?Z|-<c?(m8`LP?0|E-AQeX&7&LA(A!II#W{q1jS}>u=$nfZ`t9OW$9DIfYSae!$U%Vm3(1bBXfl7J--*UCX=O=^oZ5IzC@*=twMv${!$H7{dOGf)%e1NP!PUpZ?JHVkxQyl1%vIQ+2!Iq$||n&G}ZCIs)65k@h{*;V9NBZeF|-#v7<BNmvphW>>+X{Sd$)SUKtHimNd*c+jAssf$<~=Z{rqdvfbe(ea?vpy!DBp>bwBUyI-i^uG>v$^iv^y?>-gjSFcBX@j5H<DRl#yz$sfOwY#5l|3!IYScoBl30(tk5qopP;_c}4QP&!vWYc)hJu<7g-BE+^NF(x-?YInAyPFC(6zteS(6rfizVwEMDTEl`U^^&+M(898yx5eu$^%HdqxpyRrV&|uKLGW)1oW<6r+XBw#__an;tQ$ID9GwwF5*kd^kxqU@h%?bx^T0zC(_tLCA}oOVcLjB4E;<ERT=2%%JMg4|G^)OhSOV&`k(g_nl(o$`H8QL3c;Nac8>t;HgkwH6vy2En_qmi{fX!XGmwlRF#EHC>>HO(0fCx#}|Vm<SOYsL;00>s2$iiA@N6%qKNYrzxF;AK_7!g?~kw)o5gxuHI?f-4OR%gG*1JWI^VeZRq^Cv^JbnQibIHID{W8C-9Fi1Lh;Srx*e}PJSnZno?fOTrgh2J9=<G@3#k^{&%PMvGJGuf8cG0?>+~X(NO@odQ+ya=8p+PQz_BP8&GgZOpZg1a9k%m6i8*K;d(kUg%o8)_o{9BH>q3?EpO<1vS6|nqn8}0iJ6VG<<OGb>2+;p!tq_~HLXK!id)*K-Uo}y*FrW&OSrAs6|GF7S&YQiLs!io4NrFXE^*Yu;))l+vQ!on#DT92hhuW{MfiCU)=sI^2rWlurpC*bbG3WFy&fpBZooLo5#rv@)f<r2#oR&#00b98piZ}10H?o839xyd@81c}XqSkK)R{_UiU4UwZ-UAkTNWCi4h|n351%`>dlszoXzU_Pm^PJh@3B}(%uE);}3AITU+#UBlcoTe>g(BnGC^8~LjJ8CYu*aN_R4_rA8Letgmozt!k$p9|X5Kmd?N}hy>u}vMFpTNlPN{5w#)i&6=}SwJg>-Jiw4^eQM1#<2NN%Gb4S@L>E@e@xw_Du`yjlFWm;sp0eLt{fG=ePNwLV0IREr08L}h<0_CgAUsUh6j0q6D=Gt2piI?l123A4&i**@=!u*B_VdM&+Hc+7$zbx;hm0;?H-Zka<Mjco&+yB$5I^-#t5e=l%`vy^M;{i9Vdu%VDA00a*J^ZpGsOEx*8MhRT!w{UiUnCW5+&+p>t_<W^DdR$ZOjFak`1%dcjuei)%7@jT*Md1l%(tWAKRMll3dTg}T&lk#l0(@^|%m;&X;4LI%V>)@RTuDw5?tvGNx7x?(2QTI~#!4!t3;_w(?h?UsC8vl=%{0CBUp$K*$I!w7s&Gzplf?=4SgBR<s?<WeyL{%LY2{iBlgRwC6%-fa&%Y8+LW?}pvkw_nPxe7m+eaMr9tcVLfQ4o-GZUs(g^R0_vqr*m83Dw+Uh%;=cm9pR^h)Pp=VXoX{2zcAfvfvy!poWYz(iD`=DI=wyfS@B3S9snhf2I#N5i+qM_hGtcjg3B`5VITrHvzF-=@I8mzTB%u}IMX7gJG>04*M2JT6O_ZmM`DSLVDZ5h+BMBZ47|b&v95wT$#A?WQ{f>Bz|TXVel(`q?ZKWoK6KWnxoD#ckr@XruV$Hw`5^apKp(wcVDL>k&E0qntzU&T?Z+I@`!(&ANT@q|jkZsz&hQO2xYAL55&ZvI~vIgwPNUgke0a@!Mf6*WrvsJ$&V$F)H3&s;_<8z45?&$oL1P#B>u)X6R%)YZncRgWL1>xXe7eMTJsn5amh*x_diFtHo}Ou>++`oR&kEfqAb&&B1w3WajP>;zB|+RKtwF`gw3Gh>in2SUQgbp&xsk4Wz)3ESWweje*2IJg1Z30xx-z_}Ixm_@=_2!E;Im$};ewDrsYjnMOE-lhF=wE>;a!rUb+};=gCIBpPQhu;GS2-tnXur}!R@CVuQ`OwShZvNyI+Jp>MG-u2K1&P@_)RtWg=@n;ZsUdrH;du9^NElxKomKCbyxok%cYvAEuSz3_kWODXc<73vQz@tpZ2kAg`1eJg_o^P1%1;JuQ*O#3`jdmQ!N{p|U<-Y5#VH}0wROJdR+cRNu>?%@^o2e}mc*|<*DiqO%l^t`rSOK|V`|-2iGO6_mc$6gzo;8vUfPqFTh!4hjVD{3uMpXN1v1^kLzT|(j@bG-bb`tp>R<=VElRMx9hOhos&ucT6xgJv0TvieSJ@uC}Fl2$x4w!YH)nJ9>0*GG|zdI)&^Z-rZ!j}-75+(rPeaFcQH<fAFV$BPod2OgZ>Teo1)?lk)PREsg7}&V}oQ!I;Vb2At>`)GwL#A1VE<Q#>m`VqQ>NeG_X=`S|KsI$S2dQJZJTaP0_?F@LslrxM;3?gq&s?9I$O1tIxf2=bTZGsqFGRmFjBq5_BP`MqiLe2x53sUlph6A)@!%nVn0*sIXsos`49b<kAPj@jTZ26UQ4@KyY>AGo<ZCRW{ymfH_S&?-q+D24chKpcQQ_JMCz_P}EUQmH&DcI1I!mt{W)Z8;b6V=MiqRbyEVxc>Csk~-D+b*_>xzkdj?Z$%06KAC0mZCuOGktQ=&b8BivUe4fCnIP&u66r0S{N%VAbH<gG>}<m5+C4!v&pWVFy$jVWZDrF<Vun!Lu3me~-@310q1W)PH-~K+Jh&=)fe1xuNTfKFRw(`RE;*<Rx<ZA<*JRe)+g1=pgQrqoxy6o%V?x?u5gdxANJy-t9YzrL7HES0ac!KQjbmY1n~S%^-SF8$@ou(2mbBhhHR6)}s&S8T4fH_`(;<Dz)wr5tn~9l0;8~cSOR7I9E!TYerm6i9(Gic7f9q^+(e(|82bY%<fZBV(S1q8qkA&&tn{dO3<Rc5iNNf=6sVkwr(ZdI9cY<*_a(MW+Fbfxjp<NIC7;A>i!5YfepCtMBO);Fy5bwih#?ccelqepE89?MFpHTJ~$15M}M&E(xhqnCe1ibplW+Kq8__6+@Kf2eO)OWH9g{c4f!j6?6KS&zKNeX<VD2KLppfRfkCKNaitUiFZibC;3G>4WCg)izS+587nQW^=EDrc-Si)<AdC>#2QbHpwUj8rWrhQK`Vd^wKM@J0j8w6kF6_5hnj8itw41k!xq5}adlmouG0GmeLqEHrIj9vuO7(LCu46U99A#d1%-->v4#cL2uL91?8~`Z8tOo!ggr*Ka4i9YA=H3SV7KkT|THvEYA=V`TF)eL~#f?9@$y8;(shLg{tDxydA*7P_r%kYwPax-p-A1}ygAzj;Z3@tQ^#qM(sVuwpBT=VMwJaw0T#$7)l>}vjs3T@-RUOcv3(XK(fx8SY9Yn0vA!cXV#WO~5FhW5-52r8p9fwIyLtRZWn-0U0ch@S^Gw6xekRVF5I0jj*g<S>mgxzLXB8e#S@vnlN{F^Vktxu|L@XBMJAA`ULN9em?y*i=8&c5b_GAi2wtCb-^%oNFrAm)R`cI>VFy3M`T4lgGRRK%$rx?*aYbR^^}ox58%ck1GzJ$3FJZx~juhN|2vpr~~d@w58()I>2h5&!XlmIqCWak)@@nyhwBvkYy!e-<KQz=r=^hyHVc7!wi3WX8A1`h5wUj3c!P5{M-5MzOpm<b0@zi!dkU6t;zy3o>C~Rv?N7h#645hznvG{J!s2(c0NUP!(2aW`Y|fM4i<Xsb-7)BwKQOaSP3$QNjxeu&N+%Nf~_pn%r*?heXnrQ&?dGLavZBRM%NO?z8HH#g75#A}TeR)D$%SG<Q6v<VF|Dp^V$N5yK;>wkEQiOEMbVBUI>FG$AH*YBNhgM9u<MzVi_6TGtqGgP=#@TIkE<m1yJ}uqdO4rc}tmz{m_xu+?ch62~|dmE!=ZZ=fS-?uOA1#tS#f3jH)1P}YF$Liv`7fge~#L?v^Xj*+N5tdiok{F(32F*unvoOpFW46K1*xTQjj(sMrWExPauupZ=x$qFEh1{hz_WHL)z$^jq>r!V^n?XH@nQ?3MKyb?hz5aqkgSMQd}os;n-i-WsNS))p~a@e*$AdV&_DX43IP%VMys#y4_E8WBAD4=i#zu~~pFM_QFtbKs{rZGW$;`-~*-_Vq<Svm=fqb%s=eDVtxzB;%f$4e4j(c5HzP?gnF2NY#e+7T7g#2m2S(+j8+hmNXq*Egk7HN-VCRRCPe%4WK#?8;eZfLc7@E83XX&^PD!ciTxv_UY>0Ls-2)b_nAN{#O0E*u5w>F^ZEkL>vNmBG~1e;dK~^oUi^nb4IStL`3R=GM)bprQ#N4d$2KMkPVY6TrJ$xroiW3*w0a5gz5w!A3HAvu`9bnVC@=|K6%y(-GW)5T5!YcK%r%mQ)=4(@N0U|KO6STw~V3dxU;Ew$;^Q~);b}C#SHlJ6aO-N<8<%w{d&Dz&hIDPq5`M0S8b&zQw9iRjaqZdPSp$`ZTXGho_o-;_Izoeu{oq;o;NKRfGJ$GEF}-PV(Wq#`M?N+V;V>kumaQe#cnsTFYUE8n3W7G|8#Q$2nfQ`Wy`6ej6BhT1moAhATWS>z2)+^+;CFVN$oB6#j4ylt|a}Ngf<=F<HY=7mkBJmLe@0fLQ)OJw5;T6$-GdeAE`g8#-BO%&uDcd!Ne<R^S`3V+Md)sd|1Kn#M#C&og7bjPcxo&KXC?Gu!GGm@@&0uHJnxAfB?O~DPRwOub8|SLBPgOW63kosXLd`jvQF<pHs#uJJ?OtKa~(qWXxu)knaG)>K>p*GBLYNAI}gkBP*1(3G1gGJ)&4oF_S)Nrr9_V^u#8`op)l70B=F2<MQ-$baFqI)iDS0f3fMdi41};_n$Rt6n+)|HGTg?PaHAdY>_P8xgF-O((YW<sPePCHdW)`lmnxDGz`v$&uoM9um*Z3hnfx{Gpf4AKf`j*zq`M<oJcqtdmI|!u3(Y)b-L42j;=?RRJC>Hky9$p<o3wAHoAp^gO--<HVGtg#5XsQV25kA>Kx9Kv*VLqYMw>@3=A&8!+5(yIgsmg4c@}jlXztxMog{k6s7HWAMTcXM~T9KsL4107nZ-Vjmw-y59l`o^8Bs$NHHttfz%Rfe<vsdG3Za7a9u@UK~@cI`tWcz2NEQzAkT0>(h&~2v5K~LEwd=$!U;W4oDH>@>pt=WmRTmmjhKy5V*JniZ^SG%(bbP9n(^{yR4tqvuLMR2PnQ&4|I18!pP$*WfU%%6px%xsz4#pfGXhJcczS@%G-+;FPztozK0k^FQ?M1_Z*?cjBgXg?A)+vWGw2ZH*a7RFXdU7K<N?3|DCx05AP|aLdLP3+5%rn8NF1we+Sv5ucIV3)Q3)k_edp!etl@ZQkH0qa4~`@Ut=R2LubVHi&0G(BozuMj``G?`dPT{x6nD3Zo^8GyR(N5BF40?=29pytLy7WC6KD0+|MyA%WQulO>JutrAE8f}k^+-^RuWJUKb^fN$%!a-Qi!3}#^m-BaFm_TYxRMCg9tCQhxIfarC%|ZfE(e2XbcF^*5l|MK!8C~GJ@g**NZKtxx=-~PCcm0_+fnE0Z54fCn(h(_@javPQ!x{YP^uc4?17Zssh-^3Xl{W7B5P}(dp+Qv7}I?xU)k`cDtLrTWRHj2PIY>Zspl44|Y9{6f$SZ+iag|r{3r9R^N+D`PeJ{@O`&4#pT)GJt-6=DIzP^%H^Sy55s%)dABf+z62Y(QoA=0rgP_Fijw(qq_5bTG|%^C%9EYX4}W-T{mkbWJN+isKn*WJvtJ~|PU)?`%A>|nT54Q79$7MVuy=|3oLz1rhZHZVeC6e|tv=khZd0(jNpP#21VJhCJ?^V_Mke0YkK7=kZFTR@!3}PhfcDnH*=Y2Yc;>po(7}gn-;y#@a9{%oApF-?D%onaGNuHYDg0J0#Y_=>rfiE$8ExRe2>}IYC6LSA4lvJ<GhINM%peKcfYZZ$qo+VIvf124WqLdyDQ24GC8@}U!%0E1Ream_UyZ}Fc3^C~aA65cppZl}4wJI9EFNGfi^UGeC_rB6)^l<dK;eO<%k8qeoLfw>9MNRG&{m4LJ3t$B0l>uuaf}*B?-FW%gJ`g9!b?63C}3Jjs$Ej4klO|JD4k0^t;AdM<TkZR+BxlXrBrGv(n{N?xnh88CD=xyv`aE`xjF|}e%8&UJbgT#>50JeqnMRcpSek7?mo|CNKhhQwSoYofEElRAR9N_>zqI`Zd|YtqxFT9*>fC7W}#etC-x-KM2%r6+|_Uz>7*QLFYDflXSZUW89_0Ez$VLfctszTgFi9-fuQKKGb~$r?N`uA#wH-x>F#><E;~&Dc{oAx)xjnx>r4<Rls%no#h<-v{d%-si?6O;DZLeY^#5v1y_zwtuJP^ey%pQKvNZ;fAYg*?F~T`<!hp>TQ!)TR5S(<opVanpu@WXVPv&~q-%fk9dM68D#0J^HSO4(19$w~FoWE90!4AcBcXF1R`)#FNHZ%n!C)bSMJ!3g@AoyM9@3ghm-y_p%b>QG{$lU4In=!j(i52Mnfd~&AgB`HBI}^20^FvWA?n}4ooUy-X?Qrh0=Xuv+&+E;%qZMoKUJqmJU9Y1U+idIK>s^d1#q?UL@7HW~&DEp$ZM~n;G~b-NYxTuB>*^YReyy?V+C9GZGySg>Yuw?lws!xQde^)E*k<jo>UABSULEV(Q946x)>2rA2_AgFbs%fCdxPLe+9{0v4sCL5CGFDs7L!SAObZFE&>q5`!~DdQFrAfSf*>doi9{IfY;_bTxm?j+z(~L_0I<Db@^ZCgOWa!&ORUV8`s$wGNXA0-+~_4&JpW>h-FHvyNaFm=s!&sfBBIFdqWagiTJWr>kVq5~rKn0+!y)qV`@N1e3QFjaSL<u7C$rq|pjar@3rjSkH&=r-mmWwT^aAe07dd*J&8_Y1?W(@@?`MneMYQO@B)6DiZ0Gi#Jn1CJwO-v#DQH2Dbm=*M>^B=)LNZgO%BXfnJX!3ME~JYkGl8z!FmYHI5aL<Ri)J*=9L}|GHJ;s!{H1?>)LT(3V#w=-H5`q-A68$S={VlB)zXY-H<i=X>iWJ%^~~jDwBM@XbR5gc^jb~d<NxjEI-c2a_UpL%D}%4bX0mr)e`Q;A_qFaZObHy1<5g^{CSOlyo`h`iQ^Pag7F>%D%|@fO*ZFS#clf@Y8hbK$p6Au*dVf;R#;dg#&(`sNc2j%bb(7u-qt53fhH;n;*v5brm`9fLd)~CSbJ?+Y*65AJwPJYw)Z)+ojax6*x44Uxxcn(etyxl1f6MtVhCkEaYTc}5yPeH=%U`dpm)bi!S)bDu&u^XO+1*&wdbC#SpS6pqHLVxh%;C*$o5s0ojvQO=IaYJTvF2!dnyJlRcU@bl@5$1t-SxyjucjGSi=P3^arwI4nJw!Jr%1h%YOJ}80)@xx?_NE9jCJ>lSTwIK7TMYK-RxPf5LtXBB|a0pNUc)mw7rFdaN6GP!d1NEFH%UwTOB*!v3)b;sCK!?O}d;lJ($y_<H>bu7`dsn9VZiZ>5Sb9$pUi~+M$g`qL0P$f4!1u7$!#)?IEQwWrvO}qR6SEQFbbQ9!ED1Qz@U(BDHN|{?dU{W5&0O&P%$Km+j&e<dj}I9h8b*5A3jOi>&i{(7&Pek~iCImdwmlG56S6i7R_El0o6Y-RW(P2n!bX1PTLAoIs!iMFIw-ppRc;^^Vi}F|6zp2ox|auW2HpWUmYpbN88klr^k`_sOxN0RR9=0h2%g92O7=#Nl8(9uX+h^aFj9?P)_gaXmQy)XpLAmrYp#<balRVet2EK%!9lKl(F?hy7ZP5Y*5K33!e##tEgr-tQ_w>LIZuX=kjZ+b96wBHy^=J{saQXjW$$#9hox*;M#!!|<g7u`PB6tul7Ga1>P-1yeVS0$%69?()&NV*q?$*Q|E%IVT=Xd+Wg<yod-)0iSm+p%NmlNcrJzAB<$*^{2dadLu{xHOk8MXKU6RgbtpBuOW?RC(df%V;G%9SYdeNwi5Kc1W?SS8?j2~3L;4G5UaVPGZf1P7?o;@5)4J*5(N!iCt{uvf|n<S)<L+6V_WwqLO136(L95NR_D{wCClh)G6WY!*zk?V%(08sK5;gP+Z=4E=(xH42@nj5;&9hXn}<Hbe9UAPN-A~Fa3s~Kc!l>Fn$ncH_a~_oN&16ZL*WCq;ozz(<pq*q$eG0Z3-V!EYI2sJui77}hkvcsMhB;iEo6;=Gt*%o<l98FYp<dV=eF%~C*%*PBEC-P^=7+7nz<s{)wtiTxgLNZg603M9JBBVkH}SWE)DK)1~TOmMGOqc^aNhFHI`}DeWG$Oh<}2e%fuEdACvU2Kq5^@{R7Z_teaw9<K*YS*$vV2fh*eNayMhj>8W$wcnpUiDVembXh^!03+cHt)qCz2J1;3c2?%G=WtWL}W^3BPX#s>Nt~{e*a;Wd<Wqn<^^fasKzanMSNv0{Eat)f3Ue^M)Kt?(~d!xfV1A|7Z4$f^;^XSh?&Y|v9{7EOc6$?VCP3#pdmx1&Z@rK0WUswUG49IA?>fSBX;3xelpouemN}O7pxjj`Z%BWAbKP+uxY=xNwD->ua^YgQ5JqB2z%@pR$r?r-e`<bL}p`U$f4m#X-smvO7)_TkpKa?vgt0o{>!na9>uqapH38ZTtd`y+&v1h4%o(O0I9meQfU!s&_;W(KNWoU+bScEde<h7UM6&(T{qX)tg2TLxU3ATFS(&T)JAIG**skA2=A{qz45o@obcCeukd@ya`*x=0wPmu@lCh3iXtHjdJgSw6Vrjk_;Y^>)um~cVDDewJPV^W{VOb{!D8?xjwfJk_6Mr3&FhM^wgxB{TuYK8yvRAve-%044z6{pev-jD!4X+qKbm)Vi~2B(Z9;Re$nL2*NK@vI-Vt`78LaXp46a!waa2a8Cf6>0XxW0X6u^$fwuk%4(0v>N`)h(f$5#Y25!xQ&0v%>?XDF#dC$gJy2!%EpabEN={<$TQ#*-#Kpl$wcQfd16nq99Z>2$=#t9VwzG>AXYy%Y!gfvq$So%<D?f*BwB%@9)uukyRjy$9=CL*`cF5}rLxHXmT6FkQ{paGe$7^ogf2z6)nR!<Hih2zG&Dx7Ma<L4VuaX|^wI66V@MXnN}>UsLI`ubBwg_?b8QdEc;?Ez?k3ONBVR^oahmx}!GSP4UE$hap7tEIb;roIo{VxCwIV0%YY}xidc?a>pUefvjt8<W6n)1RWQ;8s;iV>R%N%A6>s9dryv%qvE#9^(N>M~1jez+I61S`}0p5cYKo`IJ-*?AD28AlkQ5vNFzU-H|k7Ln$9UjcvI5}t9$kC9cUhvq>ncw*1MQVR4asT#vC1a^!U@>=3E{<t~a6ZS}xfCMpk7MDHSkMf=s^s@VgHpfOiDou%?lCL%j1Z`J9DJ58aUiVeghMVa5=-~sJ}Njl&(tOHAbjbqZ?>aOddx$vUJ3y{JQGbq0OaWUaz)I>8$?(D=v+eSc6Z6NhL?}8jn&sYGgLJ{=9mNUBoF)vqjB-}h>Tb59zYXa7WZC9YAs8FZk#AyKn-?#Q8be=q>g73F0<ks)Yf6x7VRAJ8JoIq^DrW~5yn=c<a7LBa&&-cUMTj8IFkcr-2v_)cA!t!T(w`Tf>}~A+t-3hEia9gwxNdD!<39OGC3|<2vq`R15*TH)Py*Z9;a|+NV*zNI%padZvnH6z90SVomW3x&X`l1%F^>DTAcChOE!KtdJ?&k<it<BMjAxF>zMfU_Ia1iqa1M`3RJ@&4;^ApD}Z+?xa33LUYvDw@A{up4C4YJ0oj{dvQPu$s4spPZM{<gBivEm*EWR<v_#_1uXto>7!`Dx47Ri#49_Y4*{*(^{+X;xA_AR|qnOy7<QD7Vst&=Oj%_H0VQD~&9Zu0z;GojV9JY&~kP%nvcbAR(9@<mlI?s_^NpmTPdnjTP!cO3n0}j(vd=KMV;lp+?cSnDG9mVpmCxR<pia;6fciSJc$>HJjXhHjW0_st;gO*Nyrcv5E8<*7y7p5?1uAs80%u><ED<N-Q!ecnD1G^CFvpj;aEDL2)s%(*B`(#6@+jZI}T%VXCVZCbFAt>S7j62c#=?E5YJifDXNh!xCVY(FMcbf5w<DwQYfN_KGf*%+bTyxA7_da9r9xMsT(hN?Ry6GuR@0J1nCq>YpM=vUQHsctnhO`ILdd;gluNYE~%pJTnZnO^{`uq@jEx|Y$$s~{$UFIDHoU1=&rEj;b7-D~6!Lv$12Do1rB$}w{PkU%$dpP_T?+elG{`lQcsNd<quf9R~dH0|K%KAcsN=5!4A@6fRU#RE4LnUbJlQ|}7T*VFsZQ!(XHGVPZb_W<bFr(7QVV}}DxTdDTo%4^@n9Q&p@(?l5-Z(K_g2+)b(<>B@wy>FfrgLsJasM;%T(f3~;V-Bs%mPbavIdj#Nfv`1)-l~{bQV{v&@HY&L#iKEA{+rj8j|{j<v6oeAK4~R*70>FN-cbfzA3gK=3G|e_p`*V-rM{uyR`;lA?`MLLQV!z+S}Q=lc22JoMZ*cj*UZ{%>K!aCWM}fyY}Nk*Hw0G)XSa20!D{|u%!@TL&Cp}IWMA^-UD=hW}Kd~jynoRr5{0CO4$7S><^3p#D-5IdIv(0!r{tT1=gi%-;2QJ%s~z<^17z;2i4<bA`%&!&{1`JTP1R6UU(m+1~eafg5}(jkpvw{qmb}uC<F9XSL->4H<DOK&mDA7bxe8x<(>$L44Vt*VR0wa&{SRnFtAJ?J1_xd^7*<p<pg@@3`2VM#%Q?>UACkWeK+k$&#(wKi<YB&?Hg>F6&U*f#EnjWfbS$USc+08?-=J#UlciilF_Dzm9%-TX}g0fY(aU{_eskdB8;++%mjSz&0Nmm(OH;T1l_M3Swa>jbQ}OEFoO{;_7)~U1N%QHVX<i0@qNsw0TfO+buJz7;JmUwAwU?Ss`82QI^(Z`v`<Y1JA3@p@V(2@t##UQW{me+5;)M*jg4dPNy6@?Bpi?>@6PLnc6a)f?dz+j1^sKnO+=|uj0sIXRdaeqC=%wy(M#ePzs2cV%(TzB-{pWySk5O`Ji;Gx#w}$7Afu=ErS4?tcpRwLitygTa)aPafxQv2J<tzbT(C;UnpuWgU0)+~3mVmaI|_3$X`vOBX*L*!(J12!)9%3_2J@%_0^l41F-%d=5?4ki>XsW?-dTxmdjG{B<=F|7!a5DEeuHD;`I{va<LOmm!F?IBSYOEm@(*jB_?Fxbx)OLtvlp*JLqP=n=?V`bes4M|PP7`=4_0-zCdTr_d()vSosU+MqcLWMF%19w1cslMYJNM|Z(N9nRbl6z&(u*m8@~SOC#l2N&cy#_1Me$7`q#|b8WSXgvTdmv5Vd7eINGDksL{u=6MJzmCXPkEFf|AQxF(_>1{M|cF6C)@J_2>ri;q;&*Tw|s$V%f;%#CpT6;EBISJN~i?g85a1A(My`KJ8|C&jQ1C`C{oQy}m9+|+cdh9}SFwfq-+LK$TfA9Ie~wOc))39#MnNXex;D<-J92V{idB(ILDWfrF8adALj3ncc0)_dgJEBF4T-Rt{ObRP%kkSfpNU?#q_U_*vhVzJV14T$`(ai#u{O{500ou7}r{L5fNhvGwL<J%PScpw8P9D}{+Iml5!(*#jGJ#aPbZ@@O%YAJ{A4X{$31{qmEFW%~T(=!4J5DERL@t6TNZFN;9a>l`s=VkC1AwX!e8Q`%%4TTY>doFTt@YT`}KyNQ^xiiGol=PFc;{$f;|K9-huSt+|9#MbgCw(&$lJW?yRBsl-fjFQ$6T>Kr5-w^)=ArN*3Y9~>8nnC|aMKpShnY@rIDT;@UwVTf^qh`OJj&j93(1)PyXh6x5-E6AZ^hl+uXTy+(wk~mF~<FE;5dg_b1X0e_Wu%2aFEl*1O~DV_Tu=hvfmHa^TTj(=iB#RwGUQWQi~@>F$Z=Mh(MlW*A@6z!cDWBG0oS;S61CeDZo<1s5cVDlSKQ`N&m3~3=y>~fBlJKZu)c$usmsoj`p6Yl++u^L7&&PfQ-$TWX{S032Im?gW3aUq=RbCDn<@jb{Rk_Y0C9KAiw-+oxK4>{z8t5?9-0|&MO;kkku#!q=V0iFX_Yx8$L!V1S--&5QF%8xZI(|4A$@yI)h;|PdO<<B@eSkp3#`V-tlLwqpfW>#t3)B!0D0RXDIJHGQp5AHGXkC12a4-MK=pT5%61yE#hh>{`7GPPlUs!Ic7Ekv870~Cf~Gi6e7_iaOP_@c2M{V9QR=|PwH;IQpiEYTMH<!8|&FDoDan-ogN!9)c)H4(ZdzXt3xId`yhDTy{mhjIdmZF$$rc8&4Ymx^N5!7#}bhvE*GJNA4tCA2sj0_-cG<asNQ&s&&`foQP#d0SQontc7D(Nr*xW~e-Xk==lrN`@?#S1K^d!W3Rh%E`-+K|&rgX_XO<0$eeULy#P$4!TBKYzTW8<#$uuPRcS6EGq&qmO=(@(Xj>3jl3iE~2SPqvJ{Cwe36aph)_)wTcg!VQb2AdeN<K#+~gCKa=`}9e-`QSqfLP{{tqR2@NofGvG8-?peM@K@lzwg3@O=-04Qt<X=2hHgiN;>TEZ86h_J|U_}pbd0i``?}!8|OJ-+Z%&?x?hT0m5RQ?O)4eMt3rkeNSwoNy=$-FNZ6*7t&;L5@{7no)(t61pgyVKOk=R|4ZFh#lw*88T4{tc(GBGEUq$fJnV-i81ePsxLhBRvuGHR@Mpwc$!AcIo_!<JQX4b)b-)JE^wpQhXzP&}l9noY(w{>#gi_{OTHlZFD%9fYOhxaQE@h6#D+G*N>yuG_}K%g}wzX|{|6>11_Ed}Zv0Vq-I)V=(YiZcOaE}%lTfTjlm<{x}7Db6b3{pOx73puXcJ&onsufS3mv0Ci<RFVsy!2%8c*q>0O&lse_FZ#M>IxD7rCGdC{M7&SKM`bEK^mvL`FlrHpSUZ9UQ5j1%&au!jzDPCKc$iDlzr=|NfY@KO;Kr0a|EG({r`{j4-jDUQ?Ku%r_)}5e3cq+pib!FV#aBvo!zxuyZDSvZm?V=D<}r;gL=Z3yP*lb~*y@rKwu6%|-9MuaM{tdxTtF51duH)@$hR?n_n(@S*4350=1@pEb41n*sSWGJsX2ZLl=`dp=&Z2-1u*p0Xbf-n<ZoFKA3B*$jeCZeF<fR1M_4*=YmBQ*Mm$IHTzrf}J7Nfg5)f({%P%8fiHM}i10D@<@xNsS0K}@8JF!{lXW=#!oH-%mYH`3<#xMX;X6+<OSp9nR3hESPgI(((cXm!mH-(9;v?;4(`rv?@>b3B|=|jPrE5AD&7BMH%XXRx+aGAV+k^ckb_{96VBCYO*O%YRgtBTP>5!=XwrSw>-{v49j*a4c<K4d8l|Jo$=$|YqILX>BSz+*-cRw87e-(f;Dm*(kG3g(Qn+5PkRa|&pbl$Jqel%GW4s^WwaO*01DHIO3molOtGT291)Bb{=L$CA4{zQ%0N+ag0RGD2Vh8%&JFNQ#3UNB*DPe0g01l;})RMNh-qR8Q4<`c2&y%r3@E?rMdcW!pzuwh~a%4hArR1^e1378<MwIGuEkIi&E=qGKAdsyJ3sj~1Azs%)3W--cVdH;`GT#TLBKfym4xkSg1Fv?U1~<Q_c|5;W~o?n2{@r?*xB6!uZp=bB09WCeDzWF!k)*ZUf4u4miRkOs$Par3MJWc??wG`F!TJ-+G&qY`Hb{TKq)w0gDuf%zHi8vB0$0BN!*<3Zq{z@#0x+F^~MwEL27qa440$oW0hID9V+(O3Qy#-`;9*PLlsiSzJJKjH^vov>@~p8DGsF42F~wXS#p%dVtxfBAKon!qIW^iLi9|J>Jw;ppv7K@4)S5OjSDVqDxNee4zhxAcC?a#Jb}#O7+kk#&7~=Mqk%e&BqLGSs%i{a@3!QPV6Q5y>s99yW=~yuD04Rts8C0Hjb}Go!8}=wC57LW;2Yqys>_)8b75KzgS0i2;3wn_Yy9YNdxIWh=4{l}OZ-Uc!-(OH>mXq5w>+b8J6FIjeh01Fxm`s~hoJ)6>cYC>z2jgOaxxFbAW=DL%F0xcP#}nyPM9XvrY)-&%ugkcknfBlM9@x|f3xH~1@`<Rwh~7p58ge8O;V3*>aX;7Ea2xJFgUt|litZ7YO?xS{963I+2KLiNiQ4<6v+0s({%yZ~X+L(g~Of*XlGS~F^*`e(3(FAor>x@IrnR~*pfK4`<8Tetg3zpVr@JO6e}EMBB>pKLA0<`?_qymP50@98P<2eb#m+zo;<Yqf^tDcpSP-ekY^$Otucv<;{MiV9z%W!7O1XV^ThEhM|L6$FJ(O9yrU9qAeQ=+Mxxx;|PohK@k2`(yR^+Fq{(+4YL!mkueVqgyd#K}y;}7m|-@6-Et9ZcpFlbq{Dmz=v{E^}nq;80^vVCOU6UFGeJsiEsM%r{IYVJrwz$b{du3Sr*Op+^kXx^o`ffu?0JmIFFmbRumI;(tMB-_=+z;?m>QCaJ=+m5&HY2qR;^DUaF+&k@~hUKZ{v3V5r{{Bkk3w`5hi!cTCAu2)YyXQr1LwIX(q-UJ-zmX;{7wL!qUHA<P*MixzO=X;4g^<xWKKv&4;Np{)CjcPUgA^cI~?z5=0!+$SxXFgdmchKiHA+8Iq1PsC~nPaXaLK${Oe(7R?9Y$y^RksPTpO}m?8tcx{X%2EZk>3>H7z2LGktkR&zfmK6nLUw8l;&PRG!ZHbWVO7~sbB9>Ht_vlF;uFq~UTz3nUm&g`g=~%emEUO26jM*@b98zD?FhwtiehQO*@^ioDI~^%S-DQfv|C`8wM8LQF|`H8csOtsBkn{S8xcy^5HEWLVkTVB&Ui+5Pa~zGv#ky<WORormm@F?Z>(q!M4K`EGBP!({3aa+20_qi!{vg2UMEUL>fc0Kag#zWUBJ6}G<)FN0qC#VwVG+tuBJZ;PztfX_+Itp)0@8#wy>~93?j9J+>Kg>A&JryH?zdI-e>N>pB#!nmEteVa`-XjdC@*N?kHJ=$XWYL94UWlcg-7735>wB3Lvx~Fpq3i3X1k}QVd@5D$Ql_&AEzjB%2#*5_|>oI<(+WW0<s0KB4zH!`YGd|4Ia0Q&am4fg}h|^4`WR_8o!8Fx&3L9<w)(lTnTaxDCcj2eCC$x%>O>k}ucH2<2|23ixR0j$tvieBM4_IAajUmY9ubw+j!Rl5ri~X2+&wc7>j71;dUF7Rn20hxIsJAQQC({E;3v`_I#APY}?;NW0w(@mh6F^vC9tkNkW?(6PGs%XLqHz84#awqWA}+8;p;B^%|A_|BGrcqCcGC}Jv*g|xDey%XWS8SqO&z%J~3j`=(B#N0I+;StImBOEhyRzQv*Q{Gv$!p6~^wHCNpWFR;-z$F{kVZRH%*O}fen2e9apvk@%GlVd9XTYCnyNzXk%4HCQY7x!Dl9}PA7sO{8jDkdpemz9E{XXo4H$p|^LQ9Wi{GEOnu}x_NhVjJbFitw<2UiIS0wMC$Nkz_-<!{QLd_$f?tk4%?I*PoFh_O*FHZNef#!uSD|K~4SWvJi`BjY9E#he?>j=tGW5m6R1DwSfQ5E9K2#B66rH}JZO&Y-N$nr(p2!ZeA9({Xy_cS+-1W@ocX(8B|q0f_h2m6FAy$w1_Q5#dAhi$yGazYwl<ML|cmXi*ekXaWiF5)TTIGp*i6&rjBp;$(3;0<1DAB3Md#0)heZtkzHW)IcD2B{Zs?Tf2)=%X5kK<c%)GGpdFx1e#*ykb?7%I8Y?esL@grmZtC%`-b4jgKYoO@~57i?-9QjCMB4lY3OMrXi2PXn`^?Kq1zgQT2$JgLqDmLwH1=pYrpAfK#*%_zrCSqG<M__X8m>IOGN4iswokVo}x@RnG+S+b0F%5`+(=CfVQFnzmXsnY)qr9kt-ymVn0F=0;BG*BkIBdQOWcvlA4qP7-j$aBdR})g=JZtNzyC2m7b+bv+C9r_Pa_3rYDoBA|N+vkx;7#FEt!W6H&i>f+e(0TnB<QSl9I65J?@MKK|J|qOfg3fJt?SV&Z52h}_rqb)s%U=dfbdTXV=$j5}`8f}il1-ZS(~(>e#_NdGNCQ5B`26C*V}6Q?jlj9{t!_weJEt2nG}uS^qn;eV{_+qyfZ7@pq#^^o=w^WS<ZA3Mw4+qjX+#EYUEgp|_uKs2s)LB-oMk^!!s+W6hRtTYYxDY39aJ&iU$zSprg6S1}0ek&<)v3^ta4bD8J+Wq_R*)$^v>{%7J@NNoBXrMO?6#f?xB|_ArnGpCs`BxGR0+6l=PMa`0Lc=8-6bcuyerv!JIDf3M*`=Xny-M*A0x~m`7s}f+M`o%BLPg8KePGDbO%J-d`L5}A>VHX+dbqB9Ib>pb>;cKx=J@nNP)hm$OynZ?S_OJM`dNH64wa-Jx<c3l>q$tVVVPwYziXl5n#$qj@l4$8Z@z7+0>;WGy{!@-xakMx?k8Tt{c5=&HjTJJ2&(}LXRZpmw1Ee#8lCvf5Sb^4PGO~=YB#9Syl4Pu$ek`NMhl`F*r7PIB<4b<wVg*I%rG*F9N`RF+Y5-JuCq{P$H&I1bM8Z%ra5ie8v8)g^gL%Y@=TmvSF{{L<Kg+p+1=8tlGry}CC5LwO2oDWb#eoTr3MvUD*~)5i4_Q3S>n5u&Aa##{1vzr33MCJLUG|>(@8C%0eE&^SLVuBL?(%>X+Pj3e}F&D0Qk-rj5nKWg`t@}{n;Kau8wCq?!6ld1YcM1rR;T8Z{h_HN!(0kFqqRuVPPOv=Fj8ES{Lyp`9gB<J*Jz{RKYy*aFxIntG#b{K?YszpD|RYH(0=W?xRLbVSOl#7`E3VmOvk}6Ij`RLaW2>SifS9%kfDz9o3-vI#Ix0dt_T)6bzHlk!u4{PQIm%#xV>OG*!rwb9*hR9{`p!NqNwEr64n>MU1+E>8>lNYn$~Ux$t|T5L7yB8GCKMP^xZefN`$hq#9^{REwm)?VKU|v&|9k+au<FRT<tt=l|E$wjP88G3y*rKz4ldPJ$Wb%%pRFTmA)A&7KvZ5sfrkBk46i#A+#X5Q_^kZp9KPIf=kYPnQE4**j7o8EbQ+BB3Nw%k_h1W8DX-4i9WJAcud3Hc-%U2NmhYOo)%!)W9m;ijFORO7M(PoxvC8>V$|?+M8x{RJA8@dzm4A0@S*8j>5X4kg<@xe&;}B0K(ptMT+0(b>L)kDjz;fb6!h)5NxLGDO)}19b_eEA_~OGG3yepsMG^asrdPeeQf~?Xrn&FkiEmzI{y?y<;UNP5Q3^#NU6<U(yd!j`;@T)Iy>cC<*I)$h(82fzsaapm%kAA47Lz=#G71+`4d)dEso&$_z?`r|L9ROC6XOQlDf7PpN}nsF;*eAAY^Yh2Y47=31RtfcnM8CB|T$i8)>%6s+gGtfDoR$jN%{=0LU#~@=m_l<GIEAd%xsAKk&e#F$l^kkn<fn9I0QiJ}%+aE8@xX-3yEJh#aezG)42_$#o#I@2r=d82S(U78oBUua0&T{Oo>5IFB4v+4aF?EH(d}ZQs4^tYudV(x)La@$N1h(3laCiOX!|Xzm02Rn?~R{Lz(sBjIArA&630zLfC{WR0>2=#`V7r>cNim%?$;m3bE5m2!Z<&A}68T3x{rj4ndq&($1VXoj=4P5Fy^<o&69<zq%M_0L~>xmo$p*J-^ErTlF)3>nk6V8#SKh@ZBjxl$V%iL)K?BG2bJ<a*Cd^A_?`Cjqz7K>0(+yQcO6XB8r>B+tL`Z9U+nwrIc?Kq`>oYBY;zfGFID+%OuvzMktPniCdX$Ll<Tp;nVQLediwBmwz7>LiUhf}Lf4qekO})~|aH8r$e!x``~}gN_UWwj!EDUun^uFielQgh<jJg%V2gSb@{XPa;;PhalQ{slF}6!*T}i&D<%UcLk+qf!6*Vnq;!?$>`rOp+BgbO>$6wXNdN<%FMyaeJzRsI%%m{F=TKph77auB-}x|`b1*&e`Rog6y1M!pnk^$h+aF>kTKRXIu%7K8K}*jhdk`qBiTUt^JH8*idj43g8ky;{r%MI7!;mckB+ZA9clecsAJ92A$Lw4LWkXy8QG%Kvk1git;M%89tN;lZ`&j_q2y%T85T{7_=_X@98BFT{7`)_w%u*W=3X_DOH9fK>Zp;ZR!Pz@AO&2_y0M%ZG!Jg3+gX^Fg?Ep!CY5Zd&aQf=m0n{`rp6!vYzzZ}&?WLvx+v29cjYHZ`uGy|0k1l9@w*?r(2cQVY1UQkzg$K7F8!3}Qf)Sc;@PFtkt^e@4{sWJa0iOhL~rFfUar}}<}-B{vSr1J$80AV2m2}BtL_ztg97Vka!KvF3O9OHAwR^9Hd7^bpez&|QyD=_<+~gvWgm62#j6Xt1EaHa<1Q|Ex^&R3Yt0}V?%sCg!C4tJ(1|$x2)26j%O@P*_r_z~#IHmF$yd@32T;08HoF<w4F3<$X>BXZr`yj}s@cM#u<%_ipLVx!O>wicrw`2~GEczZ&(a;~fy(Sozd@G^p+nel)Y@bat9JXq#&Y6RLC=yyYb?^UKaK2Sbi%l0xoJF0PpOq_XQ_7!G4jK1gP(ST(=`mG)duft=LQ!e<olG}kOi$>pt=vF$0Ei08^k{mh*k4E5arBvT#XjB)n-H!pK1n;+enGK=$7CJU~lLoWyo`(Z@MUA!g>Bq`5e<bhjb*v7?rPg`%5ZyR|a#Tq4*~F)>?#XYkJNLi%#VWb=(CM3ey%r^Bu|ZX`h(fy+fxoncR@3yBv>5w-px5@Ou1?Q#xHi70T@C1!+W+IbD4^GXKrws-ZRjp11=zhO`xO$hD95$b-eU!g|y49hz2Z=C-jSAa?nL@X0OCaUkyp?j~dUg#W87s>|{7Tt7vywYquKnj{vqGrqMQi$gDeV`{EF^AMj2dG7GKk^40Fu%6t5F{8Ec;^;3O6F8{ouikn)zfi@x?`)bWBh7SGdnaHY3lm*O!VMG#h9Fxubf|+%T?5NdcPkH)oyDO3u-D`d&(3z}X&W&oM)ET0J&>H@@%VH744W49>td_AFkG~C$x*15Vrltsk0Js-$`d?a!KqX3QDe$^L6h$F0h)-0bCXt;Hp<6l&-Tj5uR&{vRdxYk^kWMYj$zs*?Q3s;`K?PCTaZZ&PSFEXmjl>yVjkEKq_W^Lf&&teKZocA?6|3!Y1*mAu_m1^9o?S2Hu`C~Rqm|<QJ46N+~{1oF_9&NhWEqJ^?FWv$MY|2Ks&xLZ`LBVjiHYR!)c+UK#T7{bq+uxBN?k{_LD6%(x2B2Z$4?b5j9+!5H11<_dwd3!t6oeyvw;pV%)W?XcM@8wsp+HOX?%<>RkeGtR=Ii8R>i02CR$qkHE}yNea-gRSx5)L~WEN*3!i%`%La4rbyoiVEcTRM|@>WMeL|J)Kaos8IAf_2KGU$oLCESnUELv9^dFeCI*pbkazE>?-?7_4$iDLMV)nlnr5S&cMFc=7mUyp(0{gKRGRase4o_m4as_mnZ0m^_7dI=w%<j2p(_{1mGeUOs{if12RgD|d{fmF<-N|kg?Ab2^?5JgoRKs1UZn-%P!~OB&D9*fkUUM*E^T36Ue5a8#Xc)~uxd_8Z{xqfWIOqvhx)BSiSO|Q#Kit)(RBJkl@(;*RvH-R<S05YiGZ!oNn+&N^w6Ucs0d(W%h!qlRx}D|olG<(YVxs_lL`K)yK=B>KPicJE97>?FT{6(2^NuBYXqKZ`tyoeBh`Zmi13p+hxB15${B(9hMtzXa|$9x(JO(Y5Vx6aF=+dIJm(YKxa!DXYRDW{2=mlj`dSXY^L76%Bx^agM*NdCB-}%g7@muEO}dR_G&0=!oi<xkPh|msKEx?^QMZh;5SDHkV$`O}td76k2&2)-9mqmDCLfonlM<Tg<JRKu4+^T^zd**trg`QSXG};|OrziJZ3W9^iz^HzdE)Sm2P<<fEPUtk-I^<u%n?&)tOYWY$ryFleM1-cKPs=!4)uiCJv7(X1_5GnAPr_Q27I_*Mojihsf8sTCgmmJa6jX&DJc6#<$m&xhzH)`XQ@m6_P^4jy#yqZT6}nTlID!71NQy2)I@YCwIZU%X?H!*tGe(t%M_g>GF(^O-4KDm*jM<keS^YbnaTBEb$cO+9VE8-5L#{R1gfWJCDr!Oan;2%%``qBZ=s(o$cX|_q?C&gNZ2y-#v*B!=I_Fon<J(#a`ZCnu#@$2c`_vahBt_;VJ2gU+#(D$pG9r2w{+v4NW&gZrwybFH=v?Wy`YDI-)gTE9a}ZoPthhw?Ff9UOXsnBxN;nVdtb;OKov4_g99{QN9R=6IA?gxiaFzRxHdfgM8QF$XXYV{ggVZJMwd5G4`d*z)6)x_CnRU{5BCS-jORdG*uu0jhdmIKUqTe-CGYh>y9+6pRp%z<lsQS+Pup4volOTmOh>ANhEcwoh@L{HILfgXXn?AUGGz0C(Im^z<j|hOX95hKz*hx=B&m_zbE_%?Y9g~P2ZcKsIQl$-&-)m4?m*v0CkOvf2ySB+;qV1-y5;YHf6H8#wvMYoK8Dr`3vzmpkdS-e(tjm%`Ov8ttG($uodm&phH1qoa45HEutOT=H-afr<;aDX`Z*(R<}WnF%2Zo)ITrGOtiWq;1%64w3ug8-H@+=Q&r**}hQZ22UGp$j?qcF)PgaH16G+BQh2Yx(iwb-UUzaehG?r@Hsx?}cnLEV5v}@YKei(RKkwco%2%^qN*BUAUD}Rd6DQK&Xl6AN5*eIuGC6>t)disLSX5P99|5xa0V-!RE{d;wTP6!WYKf*~MmQmxGcB#h!&0~)oR_Q42ON-u1JpF&|z!0$69k4V=U10Ga^naT$uvmZ33-<IgYp{zZMShWk=dVbm5Rt5jeAb(bvSxFt%=3}rV6hK?lQ&Hb`>MH{HGBKnNxSYF<Q`OeC8>5cy_0TgtrH_ptF@ZWr8q*<ik8j|d@;m;<m-5$0IYP4`||Ppev5j9QBt!Z6C#4LX}Oa@2=qMLK$g)REZZ~~$!vR*CoL>{KPt^0>i)mjpsUZ@78C;O^WC&=gVC%_T!hiBLru}@_OaTfkkG#8SH;qzjJVr~GNl?ZxA${=+U`=R<KnyI!IK1X_gieTTsoi;WkBtfkCZKAqY=657-9T)k<VZnD&u6=^}$KpJlPFqrw)x8MfDDo<THexy|>(0W+$J?Z_!-21#v7FS!*oe+H3EqM~*eNghZsG_}LHK&L5gxgc5+P6Ca`T%oviM2<!KfDcrgoBGqJYGJY?#I-f7kL?9ayNSa=E9b(6#1F&)<uow`Juag=7%`b>xU@dG!j`(kLp@d`{f&*C&{pNzc*Je~sZD|DT?;J;V;63_zC??eIDQF(bS3gt^rElu|#I;iHSQvz398&@8O4J=4?-kxtrJak5wO#CfkR<J%eyC9oqpuU?XJW7_C%cMI@37EIa4S=AtT|IBVke#LIz$#$z|C1_^TW>_5dR56)EXi{Qa@T5P$1o5<-H@^A-R1NNQJmgqxs<Zlis8<^_4GRzT#Z^73Z1xtWmU^=u>g;1t>670hvZ;F*Fcfqe>KQ<xJp7_!CaUsiYQo3BpAVtP=oy$%Qvu`HKW~T(f1T#U?MvqToNHVWP=;I>oPo;J^#9!q2TeCB_>~6`w8PW?e+({TOV-W7eQP%8}V?kTZQ?o#~{2zE5K#9R-412dul-Wy_evY;H@@!gtHrlfw#g-@U8}Mxs8j1QOTFman_UfmimYZsVcVIx^5qoGSBV31!eWu9gUuD8ciK?JitEfv*fb5Z(+`bRlOA;ao%LOAT>v_>whO9X*#-p5ovQQs+c{yG{k|D(6j`32_;}mhRUiH?-lPJm?1`dAN@ZnlwpO<dlIG)k<^#0mHlof@IumW4e+$wni&iil%EIeh6Z-Ch+C)DqTvp78v(TwpMb_gM|w~qxoi*ajGD`lpmNl*keLQR0)O25Z|mqQR)<0a!B7;Otf(X=HK3+XUwv07wB=}lg+KVyo7?IZ5LqB0zcG(nNplMB?g$2lc18efIIk$BeSI`o7Sw<d4{TrAxcP2T^1LaN6TX?m%lm~vS`ME?pThG`AS27B~;>Iu}k_AeXk{AdLqo9pjOp*%DR@cjs<TkYrF54NpWBDul$k0*!(oF0z1bc230DjXpkx5N&le@`gjBw_J&<YIT4@bhW*=XGnq5F9++`j{`<5OC_(C&Lftt)mP)O(Tptv@K!0a+z>%5|4v7%o#l4>e&G`7fa`FweZE}dh4y3lo8u4p#y6|4)g`0-mm71l+%w~a?f=W3dIag&O9v9mbd@rBM--MsCRj8yS`Ct=cB#K4eEfv7@EMOs}8ZkOUTu%@(iuqqef~v%@cA+$UIYKFaw31>KCw{L~0>LGtJEc(>ad!<&9tbupp<N&rF0KV3b`P;8rMO{|WY$q6fN|R{<cTOmq`_z68tetrwJUfJNN2$moBuX@X9M=z(1t%Am->c7B&fIft>q+?qK_=Ee)%n9!m1WaUgHb_McyTNr?I0A4J%t^BQ$C^bEfhq6E=PH4cGWpxHnVgd?vd!94D{5wCVB}`Lfvpc3QaEN3I`IpY@$Fc3AS#6_&n^m6r(^4Wv}-!8w3|2!JxPdX@ntwE9Wf=g=mk4@9=3mhBER4^*P%<ym)j^jq@753W=9^g40}le(4qc5dO6-P`3b^-~H3BqaiDk<_ONKk2{&qT%;o3NqQm(y)BV*MZn&3Q9F~l@vWmmSyC`AZXR1qvFi{)hM_`p6OsM^<W3FjJ&{k>W*L|%z;6!Jt`)(`rInhf+KGJxp~;$I-mF|ppS>-OihlDUMzWesTJyJF?=1LPQzY_)E>~ZdA6_H7;^Uqeiv^1RfqaOE2$?405PsEHm7ZhD~U<&&bUh+olf8$B6y;Ku1gG9qpw4@(%8m31n+@A&I|$dM5o};1aeh%Z<_Ki5GG0Ijx8~Ubp3f53Jzm<4J<XK1cQ&lFQaunM%b~FYIKAu8fm|DM7sARq<l3*!`U|+jOSkSfnlA~`M8yz72bq@|CZNF^vIl)1YBd=s3%w*+EqmkjIne%3k<*@T*W@xkBUt*cW0-`JyCDJDI1sd=&PZ#d+?LYU#|(&<>6~e&Fj20aS-v{2tSmE*?HSPiWmfdQvme@Xt7D8rvMO2t?{4ByWT`Ad%VggomFK})EsrS_XwN7Af|kzG8-TXE}?rstS_{`Nh~3qLxn+sl%~&ek;Wc-|M-s`UFS7=^k40;7lM31P3Lkb1#YA06u9&HdKFqSOBx?!#l<1$Rlt0B79d?(?uPZJQEWsBJ)B{wkbymckh?d-J<E(8&*vlKn0BnJsY<$<wOb~dOS31S`?EmN(OwRoB&?DRigYX=dItbOt4l9U5wJrtcX7MlbvkLEGUIcHLY!O@lON!As~bb$UiMle^D2X}x-qoCW*)~5wCk3G$A%C>FgiV);^7#s%kv2nQ>%?-_M&rc|BC{bQR+~PHO~h5qC32DdMglAL!tkBC7rodklyPSMFmj*(8Gg8OjO9q`psbJN(hQkwhEu5fnSi;;P4C()9&&s-fHYIMF}ZT58;oaT<<9AmB#2513?MkPLmPHZRbK;wiZfElHRVy@BiJZ5E!?rk|AQjke;ss&?<AQ-y<fSAWmNv5K?&NSz;8rg$}ZVd0SM!L(a`@WuY8<PmyycI(O#{)mPbqiJ11}?T^*YY)o+0bg)1^(g$n~i2Cf$3Om9OQ$l`3-6#7y#dY(P6#h3Q@$RBI;!*@>Rb&iBH)_#rsJgTJ;t^O8p4UuKz#*W5l24yG#nE)3$b6sUC&TZ|+M_^%1|40=IDZ8Ua}e-O)5$3<YMKcdqB5(Hqg=op4Y%(lRM}K>W(U?&AwXG3G8smc`Ou5zZ_vU_HFLnlNQwZ_a<A>_-98~Ya)``5JZ8N3<%YQ<osPzC(eSc(DKv*)z3j@Kcn$bMgShLy1xYufG~ZW1;{gW6t7srGBRQ4K%LsM@MjRE;I$F|kWdvkY&c;k3zQYy*#L;3t>X@ehy3*s$(~EnH!+msgf~|F-u9NuSRWOGET`ZSSTmNE&#2&XFts!W>Hg`5_cXBHN(^4bpPeI@Gb&)Y;7%=*ZL#pJKI~3c<VN5z*g(Z|08nqhplVxXRM4{Vwi|SWIT{M$>pGg$J*`Ty>B^fpiu46c28XTvb0CDYf>ypnFm^3dyMxOcE5g~mm%u~kC_M(_CHP|Oo8te$wYbtdZRH};*#b;fDEE!B4b`s&S=t$51Bnr@57AZAy^do2{jAK6|Ymua=9wmIGy9J26hPpck3|ge2kWQSiTN0)faYZbp&giDg*5zrH==yd=A@RrI)^;w*c`dQ#WF$9Jko2?>&J@B^XQ14)@J|Bv-^;<iYETSG-x8{bIO!h_@5?bAWeI!_WWpNIi`1*=s)Ea{5J!R-75=;rdtwK-8jUeEo+xSklQgafak&8&f!iRrdW7`_&%Af2pt<t|U9zu%$~b1DEq+UMu9bpI>a#4|T0ghgJ&Q#uYQG|2N$+1P!aAnI7=D}$$!#B%Eohtz;;z=;Bd$8E`l|3}C4q|mP#TXk_%xrTCbsYO1Gh^7lagK0atE&wD|c?z3yu~|w*}EoQXXy%s|BJEzGRs3RA7L_05(Qd0L6>Zi+)O;q^Ik=^sX?6IxMnLLnWm@#8mD<GG_~P=!;-d;%XKu^qHnYK)hSd5}`>R4d+L?xXVqXW;B9W-64l5ix*lXpI4=i02l*;b9t^g`;f&=<?DEllC(f2`Am?KRHiIrZzQ{*(5EC7TZD7m(vT#Ka$!qf)Z-bosvJdguLa#B>7R}nlnbO>0XlzJ7Cta-n-0Jrt<yB519B|Kqg8Df4>zpaI_x_vI_&?dxPFR3S`2A}aZ?-Rd}n%@WJ)QeOjd3-;?5$~!dM;SJOM%hY5~hmHTRUd7x#1NQkP^${#M&|t>%PSWBcw(xutKucHv%m%$-n)W(g+Iq&>z#N|ljtXx>XFvtqQuRH?hrc9GMCT8zal7{$Y=L!=_2L2Z^Tzc{|?G$AVh9?aK2zg01qTTN9~i|U(xp5)i`S-(5eCfLL(=&@yMuB|X8S6LgguLjmUh*fmyZ;&u*BV`jwGSOmo{V^)>6--Yg>oYe!ee~X*CJAK47Pqh6ie6M*G56G>7y##wXdselKw^)<{GLzfgakHlXYr@nuR6uU&$N-{a*%vRsQIeg*_x-M*s08ki!!6q&+vtz5f~C(XwnyDk*14TW7gu{-|~Um6@fZIkmmRQHspCJUYY6f&7<MdtC^0U>YFdGE0t}%DK5|6!gi@<*?v~aGom6}b4&K6?3iL-E|xgm^Xu5{aYnu(4kw!>6_7@SQeGL6Dwa|yl35iM8)&mAY^07b^^q0U-r&S>7Z(>0OrY>kA{`>fvIFEH;(z@vR;iRPWs3t9WTVurid9jux8aJqu0z8H1btuu=*Mww!T~i;i<^{;ryr15rE3XOZ`xUXxz5rXS@(DAK5DnJZ0LNgWour~`c%W;)Q7e0=9KA>j*e=U`@5@LPjfN5-4cwJz2q%ph5>|m_u9lw&5g@MxSOkPul!akEB(DVeZWl?WjD5R1J%@%S_0!1?dE-~)0Z#%!WLsDEWfPKrj)^!6$s?#eCBYxyON(zTqG{OZ*e`vT-P(P@kLuN_C0|UKIsAgqV0h=$n*5?a{|$BE0otc<CHasTRokr+F#7j_gYS6`T@cGZK;-RmuN^<Am^_6Omo$et5Z1^y1a5*gwlp|@piB8#eT`p5mHCAzqEamXd*gJwNBQny<4JTjbfJ~mY{O@&qwEHcUJ7xMm!@O5{z_6%C<tJ4#Y#jNQceZL|BN3D94ns5RuVzRG2V92NZ<RV13!UF`1<hK41`fy*iT))mMlRM**KMCQHcQ)S2Cb13{9Y1Q9NPNcd>ycFt?m&fkOxKmrc@gXY7B3=PiK8umiwL~p09H>D82SRz~GWgap<umBRkgApnSksm9e>$PW^UaQ>67c5=vt(y?!032JRU+*=@heB>;noKQ~0uX@ImroTEh&U0IHp)Z=AgT-)HX;vXP#DyNL83hI0}5<V*~e_zwg0E6&isl<7@<56Yqr`t6?Hlt&Xhqz(k33NCaSY>Av+uA!At2i$vloZQIUq!301#DX_Lo;BR$aOL`4w}jtroc(xk&-=MG2m;HU_3ig2cm2E;j!=|Ps14z{IuK$ygX0|DRrjhFf2cID-cxoqvOUkU6rRXpsW;n<fR=7)bfpdOI_xyO~8V>{hnTbNJ)V}XJKVgfv&iUk5JkST)!2MkcDVBtd1p(7^=E{(!e3IjJ$G9c)nn;;6Zc|IVRpy`27^D(7nK@a4)K#Pbw!b{@5PDz<S1?T_+pa3XTH~<5rz{P-P!U9tSJOPBq^C*kw!b0E7s3_ap?c?%<P{3dumA<+yMnv4@I_a<1Q_d1%9Ik3DVoP!y3=YOmuvb$g8ou^6Haa@)9;g#NqENb?8!H&sQR#2Rm=}(p=q!}#kfKL77(tnxNFOGY3mPmow9ImeN78ZB=`^+`lv^8g^=GsZ0bVpc8x<``ZPaBbO{6LcBO_HFN$YA>$(kmM=)u!mSZq9+i;9fkEUv@imgbfQ(zsCS;cRdwP6h>gQ_sdr2t%0awzH)Qu`oM_G(BW!?DI=CKgHIM@6)y6U1w~`Qd=31bF8#h8$K&SkpSaB03aHYh$AA2NT7ysAo~GGi|lyn0D0MYF_vmUP4as-aeJ~j35<zwuNO&(HB7AKG+CwPVJ-yl4Y!9^`$*LH%N-syaq~joZvt`-K*TlJR8me-9LOhrQy(Hxj176|{8`+|5*o?R>3;n(9qaX6i5KNT3aKAvZPO)f)DWc9CcU|R(<V9DHtFxSq=tdJd^M_0BE1!H<J6P-EZ7;5WU4J_*V^=-E1D~s1OspqM%YII3qRHj#$!R)p1G#FbOy&Ug&2_+5p&}oIP=WHpr^h|(qf30>uuvOU`38R#Wfz0E*7NA=3AWf6p^QA<``ecn>#ug!Y2V^P=fau8sng1QyeSMAhb{9kVjfSh9oKgrE`io+L_<DD#wm<r=66O`LmKv=iV3%gmx7a%~-k?tSGV-*P#Zwo>yK}Jd?;mmt=t~O1w-4r6#Uvzg1u&A_}{v&P(>2Swtp=LJCP-F6dymHuWB<BE5Jsm-4q~ZAnH-A&TiW&*ry?L79SdekO7T>s>k4fJVn#^<ANAT6$zGOceq0QP3{>xMg#VKNBTXqs5|Q2gL{3J7+~EQ^s54%Nx&9IMU4*ri>6-fEs$UQ@qC4XIV=QF)@`i8RR62iSYuwLK0iZ+{Z!}m36{d|K?g}FiW}iBB$+20ekBgyW0Cza6OUrm<1-oG(-y*;vhtAc(^g@88V-29mq68vWooG958Y#@ZS36)Bd|w+NNkq5*Y{Pbhgk^_BhjJ8ktj8_J>fZ0Zhw#0giqA;U<qpKu!Y~zztuZ6bP@(pRw{$h`{Ix03)>k{G8Q!6Q@QjilVf7Ysw(7DH<1JQ^M5_>4EZJq~{Ut942;=%4X%T&YkF8MSo4rTomyzIg<BYtv_ei;D*FWAP(`2rL+;Mngn$^j)j~$dO+#*5siAXhr^U_Iq6tdZ*I6x9uZWdGqv>a_*R^?8qQYMlw}8PgUU?8;D<15$HhOpb9BE&N&c@7bm1z6L+~Z?Mi%g;hh5f4=v~m(u_pn)g45h*D@TUOO0)-6kBM$(jVsd}Ipn)(v21sfQuDxu(b!kc*%t4u+_DP;_#;E7^6L~DDuNKDvi>e}d*1q4rxS|Ee?CX`KU9P{pP-H%S(DOf_>Dm$Ir}4xGL3&rduf0$oK+8j^$n^_(4bzO+LL&|5VJ$ffuDL#6YcWwTP>iI)qMJTR4}57eD=ToOI-F8l{NRo7Ou2Ivmk+ydNJ8v1g6;v057M+a45H1;W^ohC+RT%<A$iMj~;NkIFT*r$Pv=2IKVXRrQaJ-Rdo9ubI;B@omxubXTEYs`MC9jdiPMMp_2c8sp&q>bx*j^9mRi;g1H({&;F>zA2<0HwT@DDN>P@#{Z7aQ3=%*Q3G;Y?!J8eu=cNp6>Qq>tLAH8k7KPmaTP{LW%uN0b!k}{~+aYv&RQY@2ey{+ydeq9%gXC3+a`Y$<0bYHV8a#%Dq>=NlHCY0ghITw?17ay*+W&?Z1Y{9+Jw^3h8W8XSZ*10`(E;KzIjI60@ccAcDr%GG)2`aCLNM6S%FVym(A+OQfGYdqr%p#boc$f$ah3F3f*xcJI;dxLh#l48BB{Yrm7eBl((*k2(NSIU82|2Yv^&-@n;=y$of;iv_%8k~x?SOxI=hqm`W@Zyn&<5}a~+Ph9O&(?`XoD@{n0rME1r_Vi{$bHX&vY)KCJKbt!u<<)P;K1VafSqq}uM#`eATaIAc%(m8~y>-V~7Yd@+Kc->oz5vA;48Y70WY>W1|#PE1Kq=$hyX*$m#rw^)#KU7a2j@?3=(Ev>~3j$nZcoZnf5-%=^khwQXJbyXcHVUSH^DG!e-FE1JB)AGLFl!bVAt!Z|zE#6wqy@!kve{yZ2!`ei>(1_u@v?E+8;z`~+H|ZI(?0N@FDM32X;LM3Le?Td_q5Rbnt*~vOi)C!{u{rL^P=d$0^!cl@VpXUbC_$B1jZV1qYP*Kff2tuc<Q{_3KPwe751d~R`I!Ec7|J2Dj4teWN=zaa$0V-Aqx`k%Ih<e6{fX*i(-#U>yYMFaR!M_eRiVW1V_$+CA|Tg&&n-&8ydeC7MhzKt3MqAnz{E|h#sJ*vl<Adk1^rKt|L$Ah1qcH#2C+ia+oewwZ_nUApkr0135zl2@EB)CEva`vh3VjSA&`zc*qxy-b4&wQXCK5vxp)D1C!+C4*)nCC!Jl&(CS8|)oWqusIB<oLiLD;ZewKN!0xy3lm`mH{yTMdbk38;E2Wdj7yf)#GowYlk1`UG<##D7DduMeE68xiC+)~V#=XW!Aoj~=t_a$Hb0CK1#!=^z?`WdJj<k23wytcUge}ouvh$=m@JSF`GgYe5@So8%);5=!HvfYJZ-%c<n`HG36*A)B}jXr!${foG96!lvr@g>StFbtl;KCI*vTXlvdGnq}9a5|A$5^>1^$76@)0DYU@Mf5OQX_gl<Qt+avc<)Chk@pSYHb@u<xbRHPjS+q(MNOCBIP0+0joaah2zGSEjR!C1AmYm@L$4pIZ`aFiv1W0F>#LOAR!Us<!9Z;Tm7$a<{6`3Hm(6|W;|`y#qP7iTWUEeuoDq`B=zZFrHBP-_QzUQzA&isj`Bx}v#b-fB4ulAI4l<-$VGBfHS*GOU=^L7)09_J1=IAXvO^L-Ta}m>-O<X4t-JjXtlwtKm##PP^Bs}PK7m5-t^w7%9uLGxkF>zykU8)$GxuSCi8e#j*?U!Qr&xTb-Sowcwqj0J`Y3k(_u*I<~JJtbEO`+$=lSvN}d{mIELNPA)HI8N?tIDw0ws4G#{LZsq!UHbg=#hpyuwi}S6sq$k<2`Om8hpK$u=m?VD}_1%Z5#yfVl@EhxRP<CuVL>4{#<7C<20e(R8wJ>`f!s)|7}W?80pQ$c)JnEoi&mm*~`<j?Pi3~iZb4iUSD(A-)!ihPW&Ak0%*eJ<i?>wuGaR=2IF;ZZ!stBErLZ4;-ix9-OT}E5)X58YW9Z+7y30lJI$0kVYe!gzseEs_bVb8iMY}cghGf&f6<inEo@uQy;^pzQsueuat{DK>w3hf8)9e-v$8VS&`jZXS30Gd_0$n4sDX&dpqW%iFDjXqB~I$c#ZL>6jKJlYjZ|2y80%vixm6|345&m}9}LOzk5bi=gwx5>w%m3^9!ISJD%K(F6w`4kd5y}x2xg7SF}$xv<yP^QX;dJ58KhA~tfR^eAXVBlVt-U4aWKzEMWlXITT(T(Li!U5z#EA6cd5kGxts|<#0EV&-;I^j)HcDss3Jk>lF~zX;>MQ7fMp~*H4HDT%HO!i@9`TH?Tc*tJ<{wy^)RfwDG8hdq6`{KHx8;%Um`LXQhg~XFR$_)6+ls^J>S#XQ(QNxJtNCdV@RExO4b8oGQ7g#0>8etMZ-U&dtxq0?gzm;bHjx|%$1;r=GVSh{}Q@}!5JDY<=_fcKvW_$B`rC|FTPEHQ)*r3vAwpuL{6k>DL-p!&E9ae8@vCar@eCL;Me8s;ZqnUlsGiBtHQN!OXPxC^{+v|KQrTP0qB_~4|is0Q~!b)LkWGx6Fbn(>MVeedo#D5(_T!q+JL~#;#;B#IO+dZMktUz)JdanBpFcT8#RI(^Zw!E+kS6C#QdR@%8u+9rX=}-)|?R|U297af1u6ae;s#?)|Sep@yeSXBXvLb3l<7mC9$ni7T|p7UX?`^>G<hMlh72o9xy0}M9NmJ%)=I96H#x5TnNjEr$&2P4KE>$u12u)=Gy44Y>!JXmRv(k%rXolin`20F*XVSxaUBv0)jqBMh5P>K;c@5Dja?qk92`dcTcNW<%@OZvRoA`DOwI(sh*CAXl&01$czyQsarb;_o>NWBhuQTr2sTD+wo!yT)`rrBUVBK%nQ&7o#+8s1|4m%`Yh0jKk_HS0r1qMue&e454nrVg{b?P;HlDlq#>(xOv1N#rw>(OMWPbjSf7<#%rt=_wxuk2g6W{-O(A=PR%Rqa$$DIVDz7SB^72Ss?p5PHcP@{8uzIg9vp%JEp6Nq5*$~9BWq><~NT0x%(l&8C$jr%u7n3MG8I0til!w<12)D~@A;iH(O4CYlKYCv?Mv$}0hVcJ%|H$S_xIBGNv?KKE47~uEH~D$Dai)6{6a}lDHD=F_W!)!EyldyF0V?{RQKdRUF;E>H;TUDcybhyCTP!U-XKgU}6S1#6BC|6h{666~q#^FRlk%I?&X^9+9_~8$K@VOiYH?Rt@+IEBwPq==?Xw8O?kS|7p|<n71FTvpY{HvKM^Rev6Q*!DEgqZcmv+u0Nu=)4cL$hLWVvKwKWuP9l`0)?q4MOIGr}waTn6HimDur_P!Q%2kdcQo!T@HiqMsG}2)z%zH9IV*2leoSa<gY9tOi%{$g<%r1nz)FFivLnYrXfklD8j*qS_iz6qy*MqR=LOVF$?+K9O{FzCCPKOQoV}0FSq$3Ft*}e10>=S600R_y@vEdscfU19E;N`fO_5P!!|kA4Kunc2oz#S5(}<PX>A){CAJ1qLDn0p{5t(hh!ju`2K2!CJ<kT$-1X;pjGc;)xOwPXd*@KC0uSGSp&`J{M&!yPc;cRIz~4mJp2T3WE#uavq3$6-2K)ehm?PpzY0Gf&H;{4&yjGMTsPf4W0CNbTH&R5^#bcN@j@_xm4}w*hvRfQiN<b2O&MbG)F<~6W+QI3(hfhw&WT>FYb*QOJw<5ZM(p##{fL`UGeP$M|1Uoc@X<ykik38nB%S=dw&Vk=aLKKv3_$Z<xVca|A=lRr8aJZkNjpK#>O`|U>I@062w==R!m&qZOaM_gN`j-U^@~PP1ezUE?}}tWNT046gI+0Bpv>6Ar7~>GQ~fHj3ZRQ_CS`yD%gAaIR#I5bKdk6Ops#_$vk94lO@!<Lj?BrLFF$daTG3sQw*r)v((MLP(4X9=DU1-T>y1^zQPnsL80q;UadQFK?Kt{SHc=HHER;I>P|87dkIWucOHfa`3s$mMCuB%9sojJkXKwXaKAtg-5nYL<8XzP`@m!(+?&ynN3uwg{BGg@jA)PvF*?>DptPn~f$2RY^6XtCUOy&)^*$oh(Y1#~4dzwN+DyufFfykfPjQ2|rsVEa{EL#9>2qrW1uVvW}U>1>*n$xJSt<gmVtwjxWX4!%{USQc(;>$?}5;Y~zI)#8au}6wKQ6bVsRcSg5g@e#G&^3XXVbbZ&K*z6Hhyh(nr;2oDv-{8TfCq#dVM4|Mv-bNHKsqH&vZJHMo4Yc{9_J;2!pvJ;DHBIV!lQw4dW9_d$(B^acIgYUWQ;Jw@4TBTGe@;Ufdcl8F)u}d^$~BbvkHddXsopl<V7llir`|6{RNy;BpQ?pXwsCJG8I4}hFGzYN-2Qfe>x&$LPfrlaUax3us$0P1QXiu15Nd7Lqx$_R!QGdZ=o2W#X;F>BF&LPR56-vlITuU=ouV;Iu<$esMD*RVgMm*<*G7fu}D=hoci}lAya&`tRd1VghTv53}|4?tss!*$p>!YT$GZi1P+d)!3#uoCQ`|u)3FB?X04U`E-o$xcHlRKJlJ_5=;{!lwKdbSyL~ANAwbmLYNkM6t>o3^?7UU&@B)8&jz){@FSA6%LpsnF$e9s|1|S8JEld7NT@`RSG1j~sNozJIs)~f^RD`+TSK9b62EmTPKRH-i<fjcuXcKtl;369v;Qky=gD?Q-|4#(hv<Rtex1W6CG+rj5zost=P*PlbKpypOGupaE-8;2D&FU@^LgABfc>p+UqtUp0E=_zg0WtfaRRdU(QIYa#-d~Q?P_j+zo;t;~;7zo~Funxh6oM>I0wW!1q2SOtrJQ7Rh0-+Uu#nyRwJAI#XY58F(BScOAiEyp93CIRAQy_y=@@F|@C5QW=nm+PD@v^s`uqhBgP@dU#W=ERb}hAkNOu#+%0bpLVEac|#KwH#OWm5YPf83a1^ie+3<=^&41$Mz{5OXIfdlv=LXX~w#2!0$5B=urO`8|ec>CBk+-3TGt&oFWzaX}<i%}s3lJP-4(8<+`;DB$(YvL3e2$SB@cn0FlnVIsO7`;UH(`N|eAc}&7U*Q%Q5O(IvAx&w(9j6X>lGcV!oO&ebb#Zr%QeST|!o*_oI6%px;(-0&$XKP6o>#vEIZj8s%vt&rnk4Y-G2BbQtXJX@@Cd|~Ld~!xp0UDq1-JgngEKM5PTQiITo#M*t*GF7=qac;)&xcsRS|&RrNRoJz%ZeZ5{d8&6oIK_VL;pl17&yke7Ectu#e3H#2S|l(IEE}U?j}TyLhy_`1m@6i3ugC2=aQSZ}l-?P@pPF6{)xG6l?KsHPoJ?3sj#F({{9WD6dD?Lr{ySie{*{W)}?Xp$$~7j-LR8z)UWr9)(gXR%lO2HUgOTXfnTWvylj)WEeFGI-yAlM-*2BXL`VRUtm9wUnMZqhcZAPAsJQ|%uv08z#C>xdN;Zyv(x<G$SNeSQ-iPi*ATsJ03sC@0&<P3y|WGerj2R9=(EfA$aTnYj`=#UIG4h8qJV%6HO#c5;uqo|12ktS2AF?9W>R%@U=<UT4Vax$WhpE$Ah(y{aRsa>q+7)qWtQ0ycdjmU%#qVv0j;A3NCUpcDn&u*c7w3o+sGfEIg8~LYAe{}xkET-jTaUB9oM=kTBviLxL|~+fa2NJlXsmd6xb~Ct;NM@SxvT3l5F8Ll&8r+>jhtng#)Q*Q;h1nyHc&Mgjd~TgO0AA^4}B!px6*WmU4ZB*U|!&J>MYq;vV3Lz(V+^_6ffQXF#-?BMCVZ3BWL#s<(%?D<2#cY7LtbpUpJ&k84oD5&jUz2$gJ|E;2GVyaUsk)YUs_`ODU!1OKr+3__g%+DW~FWWyLi15N6x-<Un%)6xW>?_l>iOFn(^G9|JzF8t=Y&@#OM8z?5p6l>}Pm~bU@jQ+i7c}76~A@Au2D?EDKe3^r~^?UVnuMMx+op;e|nQBFdk%IQIzPp2xau3ThhWB=;Q0cdq%Y#SaV{_2pN7!Z_PdyN4!<eF=JyaH}Ed9Eu0!m5=_8bDMJVDumLF*=*4a<uAwu*$6QAZ0z?8M|}+^Pg0uS?^@z>>vkwe6juF$Nc%rgMiMZ<Vm8%*lv&fwbAT@`JG7Z09wDx_gJ%L0EkJkbW|e7S)<%X5$&j3j)=4N~xDpt;?~~EsF0CIw|!*r_7UPHW&9MpZq}wfsIRx^=V1`g<w$8WiL?;mGM#|kJ^R^C%AvQS2u_VgzMoOPG?eqyL#UuUQf2>%?l*W(^RaCzYEh9?!Vjf#qn*_)zJoBI^!FOuksBfzH-J{xk1IbI`H9>UiYGEd_qs8@!@ru>IAa)5Hcpo)VO#Ebrc^ukeEA>@89vXLWA+AlIj($XVw-b#O(hP$tnndo466yNVF?hJ|`p3OKRK}SFMkoCXEuE)#{9#%@`Ki?JQr_8YM`96&G-7JVV1in&LHa4$(3;9_uH09Boy`&_`a*nH&?)vr49kOk8cC!VyuRf^BuCKUW-O9@PU-@Zb)J$AqZ!fdt%+7OpjT(Z#zuO`8bHAuG(NkS$?Lk+O|5SJ6^JEDt!#$xj^64qz4L$rzJ{A!Joc7{$cuOOb;(7ucZO#P%+cssW7V=94SZyFNH(P)Xk$czDIY$Q8yd85eV~AJ9f7%?T*ICcoPI7z}cCln3r=U{F_-(5b8E-q~G9_k(o;_qUFA1EVE-r~inA`@#Pmqj+;z2W7t-TIz50Y%{&0J^j+XU*-z=VwRi}Su%Hu9bIc2$$wOoFu{>Q52)@#WgxUE?QI*>znj5(Gp!iS=ra%>sM7*3o~v+f(hjwNr3x7gcm#`->tCsAGiCDQPkLr@Uo$2TEV;;jl{|8PHDNwkX5#m|O(HnAeXwvtM2N2j8S2ce=Lb+t$t+u~5**}*U>7Ahn)RR_wh33#JhZ09O1+C%t^6eg>14r8Y+lG0A2c`Ne+JubwlSR75Ui8kgXRJVNmYT7Z~Ox1p^^4Uk|YvmapL5EdIf4DxXxgK{FV$QEI#<WM39@KOWaGULD^l9$&g&;(=d5iKT2q0e>2#i7%fF_$Je_&t;T1X!jq!*>-V}Thyj;R0L9I~!{ZS5Tpi|`voY%E!B}bQUy+^@q<U@!kzLE)-Ma7m#(q~28-lFfbE@i|Q%>pwiC(NG6=;}v>tyvD6Cj9ezKR?6OqwA0l9SW;y5{U)N*i~S)6_{~cy-qRm(4u2{T)yxYWSd)(1B*Z3Y}gQyEk|uT}QzuJ@5oxkBYWP*T+-Gq$X}RrV;}ny+b1hZc3_Xw<{+8C@WSF)08uB4od@>+jrAdhtq#Gg}}#hm}JM(=F@GTk6Qdigt#^QU-ei0at4EOZ{3cW-V0cqoFy0G&qmvxahMX*$P7hEccf-8v*yb7`Q^d@M(m-$2Sc5>R8mO4PJ+iACh(W%DPyl(-$x8br_%E?E;&~y=R-No_S8VSZ}@EM4Hsu3IsUNX6&dcVGwsGlHgusvNOQSvj~u42myu()+F0)ATzYZU1W<ekr<F~IU6y2p`BfYMhJ4f;#<6!8?1jfmwK~pSns0YT1OjW?1ldSa2uTyYi>oX7tXV+?HOjA@jg#qputbOc{x22WT>MyYR8pLtdhx5zDpq~BRxVUitJ4A(g^%BLz*WuyUNfm@DP8(aeD@@dQko3>4g0?I@oTl8vCxLN2F}{xtQ6uqzyVp?7UrU*iuORPy@qQF8X!yI2Yeo;%@4$p%M}-6L&H$v4e4FT5v8UIwwFH*p>^_M1ez5LCdzVma-)~lX0qJ`cntuWJ1H?I57p-;j&G-ywvV%`OUa}KHHk8w<_pJ6+n!s6_u3=}EU~bXEc-As#iLYSJlH;=IW(iz>Q-&x`WWinATpR*6rv^T?bkT2{QehbwC}UBT=92lEhVUMaRI<$&ZdX_!%nm27fPwxna(ASy>E<;e}|0~6B6aC9b6q(ynAv~zAkPSZ#JPz_UrDMCt}>APeekCx3GixXA-;?3`6hyLRT%vX7F14ltXtMv(2F%Ht~Xs8%)RgFzhpnFX*Vv#bnn9Jec5KObXhXACMCn9+6htz?}Y(CoiXhIo(Gg%fx^MggHGS6Y^*&2ERN_BW8bcsvFcWs7YW;BYQ?_QZO!RZ8s3Xk(c&*Kbr3w#<{_WKY6QG&GiZEyC_~VL!psllDb`AxlqB!ksKmEj6@(r-)T9s6rTo8C}Mo>o_*HzP%q}VZ+iXOzR@`*6FwJRM1ye^@l~MMgG&yNu%E9u&$p1vY84~pNZ%OZl<8_yz2bt$Hf4uW?8x$U)%~W044q1HusYC1EK6q4#zo11KS?Qjd)FdFJZ`QK@@}&xKraFEGoc#dTjj=9<P@V672TXKpJ%2-8HAUTAw{1Ltq^`81&uVsf$~q`v~)F=<AoeY`&juW2LnPk*GI+L1(*cNaZHEJGoY;)@+9S5vlffG1;`7Uj)BR92I#9*_U!Be>g?7`l?ifV=W96H3_OTIx4<@I9>;;-pXEUH>L&Qu2>xW73v#W%U=)R+!94X_!}f1mn$#_Bj~urlMMSNzLT>gqPtHv!Yd*^H;ZAyKd5E?bVIQgGx)@@kDe!CQ7XH&q$ZFdCHw!$PBsr^L)A`RR>RLU)P3N?JJByBfjSMv8UUm{LDAUl?Lx>W6e8IsZ=YzN*TDZ4#oT$`qaks%o;Dd#kXbII8%K06fMsc6sVCj3URW-}EvqpASyTp$}xKZr};Zmtbl9k{%zt1MHl133WwmD+2pRz3)1_!ZyHp`h-JF2ZrB8!y7y=yvnp%P8rl4H*GIBAdcLXNe4{V-vG5cvoV{7e;@ztZ{wy|Ng&HaoS<Fgt5xg+ttaBfw&07Qwx63AfbHDNu6c01((?lumHWATs}$6}+BBn?#|-TYq8q74<qErw2|q!EK7!HDRR^dumalXk^<XVk*LljyoL)S|8>t#Q?_cWxh|sEoMBRL^Rk^2%D40^?|U*aB+I#f)dFW+UJ@u83n9>m+srJ$3Htg-iSrG-<!@ENcNUo_(}p0dl#{k>IG!o9}5S<;7GR}NS@ZR+{we1oJx}h=R=`kK&jAL$2E(@PX^h5i0WW6l@;Yi0=2ncS)*ri6K%-r>AB|MAFGqkCw<S>7djoMbj#_{poJ&B4~ckQ@e9MoXWD?+$70oyuRW@1vxaa-jTan4VUNt_E|s~sxc9P?it$^;R9`}^fV7_l0%wL_5;b!aLRqam$#n8z&>@3K%i|`83X5NTdLr}%1}yUxTIkwn^)Qi`l&ta9o)K8VD;-*I<t`Vs5kHGq<gmZn39AV)(5D?C?(Zfj5Nv`^q&oy)Mf3NZc;&za1S(`z?nu38W>ws?BqtPBU*cCP8S_210PE31+b;W`i2NuBLbQ~*+1ia8e=6-K1G90tJ?84Bn8Fuq%8it&J1<KBN11)&ML?kMv9U1UZ0k=G%Tbp=hoeipqRtaep{~2*y(}1WE;g*2a!4ehbqS8=fQBG6NC7Tp6#{w>EJlD^QJ?$3C%!a*Eh`x>l^aMU4p1mx3C;3&&&l4Q^a9Omm7}p}p@8IMTtJ`n<FL*IXiSUIpv^M-G5>IL$Krd)*9HI>4y=@A#qPwQ^hfHIVau#tcBL6!vUG7tKa{9JWWY5?zA!$SB2Cv4xq!T5ZqJRFu%h6M7yu&IIMjTRXRQW%ME>91FepiVQ$<+R>Fj#`lnV`v!r8rUJ#OyTSxrSC{y7M<rXwNac7=mjU7oVfRRyV<IC+;InHzH@bGnnvz(<;Fr`bSLQ&c(ta4P8*Q^(ZPrhs{vd+m;qhOFszVoCh3IQt?dpioa*qiY&T1!1vkJ?yNcQO;DCzAl=uJGhm5z`Nf^(CIniW3jmi;YE$-_wvEIG?yq;wi5=if_55!7%ou)d)2XuOY^?w>;L^J+M7_!4S0^K;4qCV-$(~tmNJVu66v|L*2^0TZKxLf^n>96)f{qTR*HQRooGti@_8w-d-TxYBpmf<kMe3BH^!u<dik5j{x<LDKeF<mne}swz)Nsre(Ii2F-6+fqVlfn*jqlTvo$Qx-5gXhB2C!U5p9YpWsn9Xf>>G;sRcjv!nksW&2({Vui#c^08e?7ul(+vmI2|A5A?TyPq`aNlyZh(-QkMJY`E3Bg#7k^1)sC0dt-sWM*Unfm3Yv~wlSd!lccog;@+YuSMowr3t8O5BNE4}SjXmS8j2BbgC3hC?jTylg1Idgi>~d4c4D4W_Hgh?(fL0_{k4R!=F7S0VHYo`Sg2zTQr4tX22na>b19(g4-h4h0Y4&E5B=c%6XiqxIM#K!D=?YC!_=^DvdPV<=ymZ}&I6x$4q025ZNd5re>Y+R<^qC&-rF`B?fucfE}Y1lS`K>?LG=>9X{;D@fl0hDInX=&l%ED;3s*l|r9}&)Sl$sN4QICX7V+thXr1uHppU!`H#8P%dy2oq_PS|nuc6uX_M$Swo<TCNh1AX>|D)OsPI*axNMx~t)H%~cb!2_XwKgQC7n;}pU7j$8=4Hol7J;e&+F4{bzta#10tNheMI+{sY&)*1qdjjSe(G3HddB<^jvN2geGiy8Ochc6)6R#ONWtzZT{c_j6fHNli;GX3clBY1B0;7}teL*NvL0*8Ae9StIqx*h*64Q7Dhb|>EGA;$Y`t6shTYqOTV+fA-#j>BpRL%l+HHYrSn0NU8+?y|3erB**}@dodX>Yq_svzc9#{FGpB`o+?>10HWgb51c|&H{OwhN(tuzNP9@K|NV7i^u(>L+TDJvGWI;YNSv>64C6eM%#0R4^sjE-k=t}WJRh)9MPR(tkl3HaR$i!*jXQ`urKifqyEO3=j(QSr1`?kqjmKw)l5M*Y-9sYhv^sVGT(B}hFVk?3UiN3jPl{OkR~yr>7%`@O#FjG-7v0K^8PV!fDOVF&cPsP7{GMs_V%#PIXLs3<`7D`kr$JV24aNhN?_&O1>9*eujPM%op0)#4B*(yU4#u#fw*pqh72-}1@^hQKb`D%0aiCX-7{Ko+Xe_Hzp6P}Ikw_Lh2F+&tK5^+gl*I4y&e5R0&zsXwbeOlKF>jMQE%0JHh7r%^^i+a&@j%lBltyS!&Tt}x0{KC6R32NEtzNQ7Q2l7;)rP0}4kFBTfekA_y>fb+DY;#2!@AF@+sq{)DvC^7{}cwLbknp89^)|=CJM){KG{XIrx{lw1`SuAI~<$?RST#N-VT^EKpd-UCwE%x@+xJk*QZvVhT8Fa!3fCOzb4Zz|ENdU^r#(o3XxT2H+5<kE^9T8DLRXtzf4epfIOFRLWm_mdv(N6nmts_obTDNN_d=ho}kq%(iO;Zh^o2s_B>#a%j6C5mL=1X|vq6cJ;u>)P5pQ&QY`93q5>K}L|?;e!(<>k&hjhPN8;I@7>V^+$kF`iO}FoGJ9)K;T?0`v(!Sty<d>ayu5&-N<x=rQcpazP*sbo1^T;0ef;d{<P4@D2y+Nmz8ldB#*4fef9qM{9Bf#1_b+>Jj)A-QyE&1)S7-q7G4eDWEdOhO~u8B-L-|95a76ya>(Bm1pr!b2R_jeZyv6>*pV2oLsV^E=lY#lptVkK75bA1Upj`nDJEc?RAx4;*3EAYvpAZu`F2u8q|m+KOk#rIshgBU<vRbNyZUmk;sPDLi+c4%eI@U`eE0H>iU1{&FQH_2I{3|-1!2TQc5YMB;FL7{70)0h{_TH5CSp+NCMhd!NbDHJt>gbOb~#Z(Yzye^8TVa)9+>0eqH?5P?lZlct9VE42lYqShd4x+duW&_U?7=f3vGktP+OjTFkR%_djbx<j+RmOb-%|4^3t~o$J~-xJ+8D+gFvD|MuD4XX<b6hKxobCEZP`ED)#i5I}$j)R>leZr^v^?%iASrqoPGna>9Fsd6>AnQqTarj861S$mf3&zqg;e8QdyiFrK}6&2<s`IMz+H|8m}&u6^OjR_l~?drHaP+h9k%A4QWz46!Eb9HKc_0aX!4J}S}fyw2!cyq76`<plBK5hIL(!WX|&qZ}@Dl9yhw5;Zb$E~$jw%yIg*-}G9o_JABd?e21gURq@ET7GFQAlj8%ewG<DwUMXWH66u)|#esujVu3-`fWEP^f~pN?TIE0*hlwFlC*I>Xa~#l!lbURz&^YWK2}WX6pUe{;BSWpSi7{{U?9t)|Q$6&yLrbw<aURCTdJZa?j<mkXj?1N}!6&<)LVMxvzfu_uhSf-24?gyEWT=Yn^%g-?p+k!_L`FS2erOr&eV?-Aa1QC#TM~&}2Lr2oxEdZmHe4Gy9uy*L|_I{cLTI{H)!G-;Wl}JYN4zZJez8da=;?-5G28K7|kq8_EaPN9yY@q?;Bb(eYf>MRfsfE|-TA5mDTT6R&D=HqOtRbn&yX`#YX@+fTgK)B~;gCt&n6`K5)h85z$7#D8h+7`GpDQ-U@#@K&qYmnb|E6$VEC9^RK6;J`8~wD?}Ctchz=X+WG^Jg=}Ymj$BOa6A{Ns(5X`nBOKL4j>DR1;N^MDhUts-li?oRrAYEDP?3p8IETHg6ER!JTb#&bl^$i;$QJwd*kBp6G{|T$AaUKQPv!LB@EAnxqwWf`%Q}7Hl*0KL<%VcJ{%}kp_B?C(WQ_=nK~&-F{MP9>M@&)P4|!?WG1i^@gKLbKFJ32rs5-A@+{Yf*O}iMGiy8NlnE9>LM0`l158*71qc2Y*Zqd44-o2()|QaWAvuy`IV9k5G?xbs6}-N!Dd+z&Z>r4Y;1EgBK4fgkgTY{84!5;g@w=CC`L|!h<R+D>jH+W@6&9(O%%xqh`EjTBW<TP8Fogqaud}~3+?Mis*{#Znx?y2cO}u~AGCNs%J@2;tj#E@Y(9&gnrI}{&WbtkL>wBEHuD-|oj<NwFaU`S+r^3jnI?b|~4I8if61Oi!4jb596^5&(!OYf7Rra@v?LX09+XW8_8<?ipXsXM4Z|&F5-fylDB54hxuq3PtUQjQXy4m=e*tzUg=DK>%ZO+PeyY;s>%#ZZ3xICST!(JELZR13}=8c+vSaQIIlv4y3Oqb1)9>lROF011Hw%N41w^MbqLrM@qp9@Rk@_;C+i_ctMvz>hG-F$pMoj-s6E?|K~QC*v=%GAI3Y4g_fW=%6U2vAprYQVWJj&y0JUaEoUgyaI%P*I_AaUyt39*~4YbOc}$z$bzPlK?6joGXIHrHSx>Q2@o^ut6%KfdWGYq7k72B5FthxkxUs3Wo=Y#q{BL@E{RYHbgcmC{;V<w&uJ2-k9Crs;g=&wR3NEE9uYy=~)VD-Yq-a+*i-lY}<$--Siffb*WTFEIxhjwW)K$)*PQxt~(KEXl**p^u!5|pV-QnhwvMclB6=12ECBp8$2?yBi?Lf>wD+5UB6`M!a5DX5ZX)kV*73X?unZv2i8Z(`wvm~dnepv+*J*Qh35HxUpKwkvex`wNu#k?VjA;TG3!*ey{ua=RpNB~UK-|>`~R0&=C+=u)ag_p74wwR`HgXP%KcPKKP+r)t30LnH;qGu1C9qpDkCE!AR{Bw$TaereAx_<2EW28>vK2OtbE!2Ofh(HIw+igJ{$-k3j~@ZEC>e%L<UrwP{TD^<M}j>Lt_tjSx>d~6&o6|`$dXfJ5r1tKT=3BiXrfzp&T3(AVl`N4dCG5*7)gd!|_x!MrQ0K9FK8;ktB|0o?`N=%i{dA_m-0b$W3r8E}cYe#41~=T5cy}Cy0nkR;QwxSY`elx=^u&oXerwfIJcw1$R2HZixq`U93vaa`D$%n=aD>lc#+7=2RQbhJ4Q&*5I;lyJthOAfnl%iHggjlX}^dMIIp@U%Ax~I2#XV^U193&He-WfUXtuH)JC>FW)7Or{Z>gt(`~qvQmXbg@eTd3Qzk7824itm#v!otgEY;e~7uNjG5WUpS}5>>c8vl_sw_uz0KKjGgYy3^H=pT9n)Ep^L4+U6{p1A*4l}wiKoBU+uE=Hrz5BDa_eo>Yx$h*UbFT7d$-Y16Te>{@y<7K6W5!ke9mr~KY8AJVz#^QyG=el&F<w*Z;7A#-guvnCrC<tPz@N2Jls2jjt9nW8A(^mNCcm<kxGY!<q5-x2^i4pt$0>YD~wF#xh@tsLZ9sU*PyDRW3675#e>g=D*`m0rKrrcnE>ryZZcH|AA$orq&zo+NhJd_alml3kS0z)QpJV&%)prVNT82}q1oU7`bfE;%%;;B>B?vjrA<ZQxui;(uBes#_~4*;nKR=?NJa)_l!!)9C>M0~ofCN-v27o3)AMY2w~O3~-<onm<@Sa|{D#`8X<=2=O#g4%(C&xKn3;{uyeN0uEK~}`D(oa;G=g9dqYev1#AsA9p;971#X?aGM3aYw2oDPkEHH`^F;RqvNX3F^X?>um5j&yqU}2PKLK#ui$<*LbMjn)+uu6^|C{QOA%L9aVKr94XAacV}0>M*+00vwp#lRzTf`v+qU=_4b9gKrXDVio2ED2#^0l-744^c;ju?~<?2*fBP;v@v(WQ2j0SWGG*3{wcgWHf~=Cn3fVjxMm13(SB~#K{J$oIHd8h%j9rRE7!)%7_|uFab`ela3I?DB=X-WHg#4h$@UC?ivL+v9JjwA)*NtMS>9>!T?Mv*WkJyNDkPzkN|rSvA9Gc#D*ImqLdT~9*Cd<OG%G(sMK-Jm#H%W00Q%(03;+0Nn=upBuJs8@&PoY3(|;?MHb;CMKX{XWfTw@7!UxA5C8xK6ks9}LD&n`0J{hTzt<Km@Ozuw{><0S>aQ^k7e*WkI=orp1F3!Ums3MUv52C)Fn2}m<ggu{@@iE|IVjKA$wRpN0aURT4*5}rFuy?q@%PR4LG9^GrGA<$#rsgLN8p<SbnS*9l^xs2v&fe4ec1q)Yz?|xvt~4iqb4HWbZf@Y60jjJhem0#mfEzcAr3%~vGkTIOd|&<t#(ESih~bJY(V6^7u;r5kXtmgDrL+Vrs6l7W^X2JRbZ&h$YF4ewAEEP?vUV3oBaiqd9Nr(gE1%HX$xo^0kh?gKG0!shb=Hu>>Q1h<@&aDxQcMT&t3IMXw!0bSk$y?@RMD78ikPN;@eeMKWgXzHg<araS&H!m~4$MA7I(LR~QsEK|EBOTTn*Gg6uCT^YNS-XSfg_Ose^@IzYsd5zG&YWsR|*f;}p%fz8Dv;hZel&nAJ#0YW`YVe)3H)aEl17<$EK1Ozq!T{;ERW=C)d`iVqG1b_m=7^E^tS&u9K_L(;wRHZQ_3k1?+Q7?Dx{ulxA?%(VM2vqsoMt0LC3`>L7&o)Vb3q?^9tPq*qQwts)EZb#&ugT=)Yj0WTBS*j$XZUEeoi__$ep53lv_!aL!<<zXnntH(usrWIN|ZcGcv~64aQwJE%!|3)`@&AFZkU|Xw7$n+L2}JQ?7(7a*#1tY?LRE;Q~I)5fhjk!I}*Xa!ZmGTwdGlo|58FnawymqxZf^tZNts1g99m7JAJFE9e@&~=NeKKfH3YpdHJlk-LmaH@V<0Lx?xOi4G5^+wsz8~h>*~TGC{CaZ6nGdXbm9n<23?bHgT5i!|uf4uC*tf0CN;fpprP{`c9!|{gAy|s6jfhRH@Fw_P{d4v+37v7t^jq528sH(?^D>mOvzdUMKc%o^3P#w@o(tT^b%OsdSEWO`kWE$TiU8rrlHGMAtxGK8G2RUL%GHc#$G`Vln}z3fn4->hOXKEqrtyL0NUOO1rNz<I<YdDF>2-D!-2~3C0{tp1n=#5}bqTX`}a|26~1gr}pQ7Pmq*gDKt1wL?mZKL(<R(?ZvoK*&G9CbAw0PuZdLU*(qv9u_=ZB#J#_=x7zs804^NZjO@nWH{v23bo-NcrHgf|DV>ZKKCmZ>%A;tX>bKxUI#?Y&&>@%=qC8L8zO%rS0ZT7e7_cn}JV8$<60(*Puf-=<oV2ZDQ&~Qr2K&zAe&|!})sO&end9GQRZ<&ei1*s**LeVGdQ}Ps8<@paLBu-?CZ72YEyiEXWY*tJQhz}!Jj@K-MQj?Kr*u6~rzAMSr+D4LL2%$Hm=1^xBRt6WxE{@s&PY;Jq=qywD=wX|SofDgxEK?%2Z(ss+Rtbj(3{=Bs?_`a<(K(S91gyyqvpTmhbsMVk-bemwa<VE0{NB#V1NI)QLt${dd{?$jb-c2po$1v--zOY{<b%u-!#W2F{FHx;QRcZ0wOkLZqL{rPxZcNyQ);X)?_pN!=nt58OmntZi{bpgPa;jxX!?X0wf#R^+ibCMoqKrzXr*xL{ckhyCU+sOSGobTMAs9olT|t^M%;vICA<LOK3B>z2CQe-q?(g)`ZXXeWu7n1R8hIC%SgT+i6spC6+0VRY$4o=h-6R(iD5(<FR;zZG3YOscRyiT8`UVz+{LIG=nNFktI_o+S@ds%m9Bax&w8gPm<~{8wTRI1BQsStmK)cfm?`9h28tXN3^<dLGd2RI#w~s3@`i{vid3+2=ARfa~|9nKy|40TE(nO!rhS#+agdF#HdetHXbpUAphn!fPX6PvgIBlwlMNAz2$qIDS*nQfTRU+Tg*pMpuHW=kwrFy>y^7u?R?NcJ<gFfVDC9JKn#LQZIip)y&O2aE*~i+IM*|X*HWAn+3OG#9atNMq*8i|9g-^TsL6F>P}_hK7l|)6%|~85VDo)|$BK27B`E^@D+7hXKYv~1pT0gH47v?S8iBt8rwkLMd9ZRR*vBsAH@TK=stxlQe9B5sS<+6*^mnrVXfUPpx@C{YY*4>KLB+h=@8?2*UE14$u?p5DJtEA+X-~(OiId1O7D^!;6Fi1GQrW(i*ohU`V=Pi6OJqW+?<0k`YcngPiEe$SFsTY5)1Ai#%la?|S(7!HDA%88PKf>oFhcJyx@HJu4>`mG#UUUWNas`#46%Nn$z$&mGn(G~;W4}?>PaoaaHFh|zeQ$E1YCFov#h1A=jK;ot>*x4ekKJZ74=U)CP6>8Ul7<ZYamt%YGCFYnkbmg^*Ss5=VQ&FvA?#F;N&Tgsy^(K8|p<?b)U_G1udxGpYGC&xH_G~3^p#U^!wn4#G4h{SQwD>OuA-r7x8lA_EV=HOT!^?xKzg%0C`nwMUpc?zp4kOdDpg05fqS2fwypvpCY6VmZj>l4gqGxzUE+Q!#dSy{ustZsxx0rN86prqSy$K=xHv1?+Sq|vv*c!$1r>@46RMqRt41peXNvg8pMaX#xBbuN79Az;F~rv|G$p1hKd}sy51JMlS<@3gg_Ml!-_ydNl0pp+8H#|MkrKq#v6)j9}uj>+LA-hW5o5cobmtz3cf@;O}wLLVAQyhuH5ts&C0mjlC`T`wVd^yV5vZMNCzEl73GUYRLYCvCrKmk=dLRkR+m82uvMvSiPaZP?JIy<*R=xLl)juY6ZIvK3;clqeSAbaJ{kep@~^gXG>iq}c`zio5ekvJ(z3{%2Y^vA^qe40iZJXCY(KfykyScs%HWiAkaL}c>9Y&!NF5`%{tXg1blF$kEaMi`6CysS8T#thApRrc>WILGM6@M9)loa;pdg|)*qa=9v($=J(Y)W8ZxI5t&U3HJTAZXo3uRmuQCOuEP<zZoA)4HW>&Q`r@MVWI$c17ABJ5`aZcO~HddR?R6;Q9OG@|I(B02QXyQSvb3z4jZjqJTPOPDHp>yvUr=Ctyw8AUmvjPOlX@k@^g{xK0yt4I}4$Y)vww>EhcGEilAu4xEDwaTo^MSN=0EPXM1TjH*n{INns#voq}h$g;x6)H3v-u(!z>2Z`#=hbrfP4`@7A4isX)?vkqV`U;<_SSsHSU{8n)je~@*k5nFFbSd1R&igWXIzvT1A-#+i|KW4!C+%TS8$I-z|c(PvJz1LYOh;-&sS4`_zt#T|FzM~zy>8Lr3%kVQf-WO$HHBn;{dQB;^+`fkCS$T5<?23J>GR3xE6d9U*j5~Ro*P$h6iKM;}=V$NED|q*y|rDS5k8kgi+3L-2OJ8kEK$qq^?RnOOKh8;P_t#IRwL1Z(E{JI9)H*5i*v^=RkVXRMj$d3W*7E`9B0EA}cl%o_1n8E=3HBEOb<j86{M+@gs<{H8zUONk{T4G&*vmELhL+Ezu%E69IRGw*2!ocYPL*zt=Z%VkQ6(;1n^Jh$0j6wqPQNod8Ik$xIF7!UN3_1*y-Vr7W$raEc99`T~@_e@*(@7L2a&QfacvR}s75VXfiu2-kp7+T+Q%)*B^~O|T;(j`>ZSGRJuJ`B2x|b;J>-@k3;-ZbM8FkN^;$SDn_me6HBe=Etb=i=zjA^u>56BLhDL_A<4o>Qbh8h566d&2}D`i;ERjFOB5(-JV{qPAZ>W(rP<aMs#KBr$YEk>m|yRFD~2cSe_<$D2K_Tuw{Pxy%4hDz6Q#wlti``)262odmL?Snw7-q#GYoMi-XFGxE}4*Zqb1Kw6|@v)jK%c_|~|vW(UjI`!(7HNDlCe*}XD%UKvWLTO#G(oR01^z(u{#yRY;=60O8sp}<370LSOa{G57<i5(~9<Gb++noDi97T>I_?yZcrjm$u|CJTD2iF-FXL01c>dS)?Dv*8yGfQ>U2c?TYKL;T9h%-nyKB$B%B>A|LQ2=E_lzx0H<q6%-7h!_Wzja6u7?d4MTI{<#@kFEF5`O((285s#p{frznb6lBnOI9Kybz@S?N-9mXsvo`b4d0S|Pr33glFZnO&Vw~A%0WA4OyIYOcRB)btFd(Y1nik&Y6Dt`otu@LCGefei(1q~->gGuseLrR+_v4i)wmRnZw18^w$BLNo%AiA*awVnU%`s_ZtyF#^4OPl0BD1|e%^p|oH)SF57KM=?vUg14Jotmih|!NM9TrPObM#5A|<bYZ==3{xAy%1z5sHuLr2<8fEdq%1gHX7JbTteMH3Yz#bkngtx9q{ueOSVM;w!RA-n-u_Y+rejqYV)ihV!d<+(i3R($*z!CHBK(!&ErLxkFB>iNF5`@EYK&F7aRhVkpJxe0-YzjB)1x1S~lYI<(;L3>3B6X5r=MXsSYAe^ZLF#{Ul3<J`NO_gtJTNQtX&$zieTRXS7Wlw>=>M*y2{vri=@e@s>@2j~6EMYwn^3(gWYyAJ2o1Bo2CVEfhrnR>gPg1B7l19jeECq4Qwyq4J03Aiani(E6g*|^jOO%qhRp*tE)}ZD9^u4~AHonqK?VyS940Q+}9hYC@kV`N{duydVhkz0A*Cn0g)0}eKiQMx1!Eb;wAbVYEtf1BFFov;SeOKy04uAcNR{GvGOzx;FisH?F?OMUO@B}>o_itGcdYgidQ}tV$0_s#3%NsBD$abnYAP!mMHh+p=PW^$b@y@{p-UR<tpecMdThp1Nvajg-(6<vS3nwL*>j3XDA~mFWf=m;F`$5b_32GYv!x$usdlRTDu3rn<4MpLt;_lyyXP)FC_M)Y;yWll7$3sW!t+C44BpRZdnqDi~9%?!O#E-U2`NMh&qal%nzBZo>ghiBQwj?-S(h<_+%77#PWf>DKK+%zopGf0mI0+kB*;*Rp4a43=dx@}GL3Kq0fs^Ft5d$T2#FjiaH%Ilub<`xgd5D715@9idGvj*k?pA+@m6Rj1n%lQvLR|{Y3LNE9kP!>Mf<&O0(Qr&cLoqIsnKnQ<X=s-Ql&1Zmv5xZuV4mTmzvbc47|J4~lkg>P(n;OTCIiIjo8EX<*mtlSMGJ+Nxsh?S?noQIAkcJI6W1CM2M0|xpslmFk72b8&DE4o*1$I;vMJmi!?~#UOM!0I;A5Ngjx^&oT=P6m2KLL_GvX1x)^A2wuRFq919~^|w-EZo`fN8xV{dU*sA6b=WxVMuh9NO}#Wn=@%{L7XX=iT#5Xk;6K>c5k{!d(JDEET_LAB&`8UF12?+}@B{7@vb*cd-UI+nA5Kg)Ouq9Ae!A+j4M062+_#EG|(&MGF)-r27s_b59rIU6tQr~c#AOS8eRL~p2)?LbIL5X$O$4v9ijc++X=TAU$$h8iIdzWTBV<h;mI4AF0PB~9#sVA{;DOc@fMKD&VGZ@EFJO{Lpk<Bxs#_43pTf4Cq@t2I5KXX*x?x6h)~rt?T-3GE+u!Xo;sf}giSktGvpiPJ(SPHbq8DK)O1$k1&f#i#hl*pZ2C=+Z~M%Vis4iR28AP>Y@<YOG6t=Abk~OGs5O(AboNcor~>3=rvdK%XprAZ#Diz+&3*RFGd9__l17Ij$`z{LRX6Z{WY=b>5&PFMUg9|7dl}D^J}8Y&KhJr5p+}Avo~RYs(h`Vjb6T1D*lK^FRpDNa6?`;}jE0L8G_b-UKy<f$w2iW%DYqi~Qq6=ka(;8?^Vt4B}-RNpHEdU-1oCD3)O!6tO`5fnVm>VxSbnQf!MYAt}~AXGG@Gpo<tFdXy@+<UD&e);=hv2`4Wr+mhy5H9`ibx8T<`p34W4dvc1zFqX{7tJB@d;8>8pyI2fm8)j*jG(@o)TPOpO2OyI3rMagXkAOe^CqsURv+B)<-G+4L&Xrz=?`17fgov$_KQSjo=_NT%f$P1ucsoW1GFMI2i^9IFHowuJQI(c_4kRBpdWss0x-S+Z?J6v!Qo=j1Na>NC$WInb3Gngl0M;+g<#W=L!_5^2)SS#9pD9Ba(1$^s|M?A&!Pz9j0jHfQuq1|>(LpRYwcNr*YGscjDFw>bchzp2O*-vW44(#bzv&ytDj(lale=I!9E?ffU@>?g&e;~CGMT@^pc&9u?t89wDJ=ofML#>yb|3#pKz>J`*k|E6L9J3RtJRw6x(WeTs54Pho^wbn1_w1N!}U8m@)G~&Od4WgbW^&8Ii64l=Lxau&U&A+A<Nw1U<+HJ6|zt|!qT&mV8r(7&{CKCfJ~+9KTU;^ss;DTXItO6ftG;&$Lq<08yp4SP0e?g<pM{+6~;X$sxQE>C`}5_{7dykcU)rRKHZ?M@^AY^=G17X<=F<-zFr7?hiQ&=Ozrk<R2RLLs;`@3?X?#5Vjxj_9rSUy>B|lsv?h{1s4zv1P{5dXCHVFhSI=8yGr+{`1M8MpL`&SAfTbF8!8;N6_e=$o|KsjBM!3$Dcv&pkCBr&d=0Sp16(dy}-0Xh<WQi}RGiy*kl^x=E4!iojKyQ(|=||e7IcRsp!E_~*T2+9UQF2Z<pGgi|K>Rn#Ugy-+fu;Y{EJHskhO(B_2aCK4Q;`JCCrzw4-W0;AO*VtJ|MX#Mv=&jFwG>|!p)NNhX3$b3{i!GEg83Oeyn*MTjA89Yq--eq#X(3M^=^VJfST|k`Ojr$^FGB4$QIg9;Lj^-cPLzUO<N(&CiOqmypaK8M&9iQhS8tk?-T!*V5-b4l*4#uvlT()iokNhQ+S~9+w+)LXoV<+uDr!+G%vFXcisnN1u2}`c&vd;2rBr@D8U~(l}o_qGM=MgJQ3Rc$J6A>*8EM5dAR}{4f>1GJ&8l=RR_Pz^mZXjHD4PO9DgSd%hZO0^Kkpoy|vBVHT2vC;G$Lr7|tu+uQX-aWz=2MlTeaEi6KD=YT)ieS^mbTLgd%0k^qnjz0lEw-*RuQwY?rnfS~WzKCZr{V=iBa$ej2i4e+;GS1lqRz>L0yLhe`3QOM^C+p`!cwaD&jI%v)UyBmj<a6;=L%(c~hn$(He)FEsaD>*S}&e%ZJ72-I{4|_O<&zM96l9RlPW)RICX#Z8Ya_2EO8Q0W%C^9x$9y@MOvN2S-yjs!%x*uZ9$Ul+mPEMIFq(yp5im|}Wke@O2t=AT7v)OH@RuL%o%Ol*<b58yi7*6#lpMe28gZC!dvXcCCg9AG|cH0sMG8(pdYFf6x$PcFZO8DiEVD0)@TYNWpG0AQ|&L2fJ^$q-7I8EV)4gG@~)ai^1iyY4Y{`!*TkB5;%2sV>P12P!1oqzbxRsJ;j;WEE!{1+gaXcSXE`4cA~;T03h5Kb;;C9i`Mm=paNifx{=7&CW8fAbNSsU;4k2?C&H!AH-(-r^{>DG<SBa@f#RwCwJLKJo--_@TxSts0|~-30=k?!Xf<v?sFY#BkRn5YvP_;9FxTFkB{AYB|QWB9k&StOqPjTe)`OkdXl1ta^jgQ|GrH+qQjeVw;2sGzJu(fERSblu1kJqQ3Qf8$l{am1{)Jbd4V?xW!%@8fg_UJp@$fsv2*4pusC$qK4v_kv&>g4i$;r4OSmnw+t+^WCTgD{JS*~US8*ck#(4P%})fReShdgUfFH0V`>=Q39A=m>+_RZAIVRG^}-{c?W17@4n9fhKwd<?LVVIBTNKFgowdZtKkP(4g8vpy)+2SGnKFaXQ?qW#!8l^M10vNd)&e5s>S(UD__j{a9<d~yh1~~1YJb0onl<v5?d4+K=gk*!aASHX4f=D_rqj7UZFq9S1$^S$r}z*cobjMSaT7R|6#I#G>!8COnRu@O7`O@TAjI4h;vwatiP5bC6M{d1ONtb5=Q=Jnmnx)Q^=lq8hT}HBPA`fxh_Vaqr$U!by&~JQ`e7n$nb$ERo5m(3j<OYMQqSUe*aC+AYh?*x*ea4r6FpL8$u)9CwZou6&I&@yEo<%z#w0kNPyJRPY9s3(UY{cW$phO*@|pZ0s7fglfLxfM?Ntyp$gDLS-S_X{0X-v`QdBTLj!t<#8<cd3>@>9-GcZ~(uO&@JN4vO=Jo8h~gRrBZ&)ZD&nyJV)fEveJvpV8Be@+?v0VkB%nX?Lx;IKz@J~f#nwHytAE|=vJuzNIL(lyZD^w>vexX+qXZiCd<e$W0=ZY%2AJE^_PxAGJxexjS30eegzy~5aoU2XTuZ<7ibv&BS0tx5eP$e$wcfBqAb<{$<~057bW$W!uU*PG~VSYAX{@{*W2(om$a!EV|w57`xnH>Kq^ULVcb6pz0g5CJ)38iyJ$LnpTV%4gSRgV<j57v71{to2R#3St;l8FwM(-EV?CTi)>h_n)CO0-NU){T58OG|TJd9GN}`;HQ7*eI3HS5S9h-)~y`(UImDZrK!+xO!4UBWmz=ug)C3U9(6jD>TtX2J3@E^FEt?tLmYSFFsXl-%AC!=f$wMl0|ez~Ttjf<Z_eS^Q7)^v3%A8vb>eZ46|KrB)On0+==+lqJ=h;mhB*^!`c@{l7SgY_ar;y$8s4Gtg=`)4%#E>#ZtC78fBg=M<MDs-PM*6PLpM{?dWM(d-$oUs(Cbxs9D6Ce;ZuiWCiyA6KlIZ`@7>D2s75n1E7a?q5OZZ&BV`Eldo^}4e1A5(bh!xEX*#hiY|I)afG8jYgs1%hn#di)hw<td3QLrRM&a9XdV&|RUI-289lT`i!Cn#J(Ma4Omd9PWDv~6;t%~ueE>+B9V$O$;8v{Wv<x;iRVHhVv$W6>_%FwIXB`bDowjJ0g)w0;N{ao*X%<6L5b2_6@<J3b|dAlaKY$=iSghe3Ngo02^pBnaBWQ6L_-2q1|+(tDox4GO=wU+WS7gCe6qI@<U!0`vx3m*LcW1dq$D=n5X78034A5)ib*8+in?!PM1&p+#6C@uV;?f{)!24Hl9^i3=qqte%K%lr`@;8>q-jo&t|;*r+fkh`p^0eCoHVwfJjo@UzJH{T?Yzr#$O+~(&y_G?!Lz7I_;zk;xJ_J^TnZB3%lwt+Z7-^Oer=04agPqC^yisC2TqouG3>Vj-&iMruH6?X+1TcXU6r)=s+eSVn*D_q_yMP|LHOqar4RK7s5OSG~CKSAcUGl*5=)zD3IvORnQXUE+2W6te{LW;81fd!xwZl=;qg#>5d%T`U8x|HJvJ=1fA%%3m_u307)F2syi%ryW2+%J0Y{I2H;5wCSAch@|237k>yG<q~w)Dd`P9l?)vzlUIb4+=bozg`H?_9=*qA=A1e`n}vv)LLNDtn~GY;H^X|Ezp&Lq=^5Okt}TmY6!sQOSS9ZYISX|C9hM`S_CFqr>{&TNOlb-V%o)#3JzhM$7PXvnm<_il?HPn`dogo<Jev-uASdVUtuNJCTSO8!_RbSjR1<1p9)gUqOU`)u9Hw?K3I}bIx0gDqo-DYpWc-hR7I(q0O?z7DwmQX94vP#<62#{0>st~FELczV6as}+DK!Fq}&9HMW7FQ5C{p`m~uTwU@1xV&6d8-6=LzW*AzEFQ<Qo|WmdJ&e_jIEx)4z{w=XB0grcIZ?D#=?1PmsrI1vNoAoeFCt-^K_FIFHJLeacqNhC7mW-vxiERd*=+ke3GuDW^vI<JLTFTkV&%KD0JQ!iZytD^170v>5ywrs{+RoM$Ii07_#<G9c(4)>$7<zg#JLDd`B+9K<R{3J&&U{pkaaZPLl;U_QHJAm%FaNVL-(Jv4-^Q|hPabIA8AtLy>z7-(Wiw5W5(>0O9bsvT5gjBN*?-ydqbUV>nLcQlo4&i{cba$WzQWeXp@=GQrm^_s4;@9MiF@`|=iY({xRN}RocbqQt2Dg+I(ckGfXWOU2(h9t)x%f_0DdCKEQ>%zQ6~m^?JXab%Bb}(DGb3U7awt|`ssFvBQ;hSIb^S={0SodHL;_GJxX^8h^yn3k?9!dIlZ(z70@kkZ2xzVc_MFT7j>Qe;xk^jkyi#y1T@Kh5#Jn*H4G&^6<PxOi@tS{s5#Q>vK`t;_**-7|8vA0Z1Zl$(;6%!wsWHW@>uT8v*pN&CU~w|Bad1h<een$OU9f8Ym_D!ckXCJnNmOeUDTP<q<qIgmjvMY-p$ej@Y8_+(z}9uB7nfOXFA_{XeHg6va?vBOs@nJA`^H7<B;YHe4PkPN;z^fyV#c(g*T6H5s|*mC*5dqBMGj5e{O1~6e15D}J{Wt`D88Y8@6WY=v~i^2%rpC}j$vr5Ry&Mmu$eiFPj!P2t(QJi&GYVsnp~{SVIDab5n6kWzm)mp!8$A>V-1_5d#S>r$ET9{i=Q*UrI@L06{N}JKpuwKb*6^fY0~AUwWo&HA@F+YCQxojpza!fer8#o*{7;#K@7$X(ons3`v|yU@X%r-ah?tP11n2K#w~I|+<<92gRXhC)9@Nrg{I)q$93b%;>_0AMc+p0kD7di5EN*Dg}7!fx^a`L*wqjniXFKepzj3vi3xeDlZ(ghycbBFUD;j2OaZFU6d-m$6d?R2o5tRKofRC=(&2yScFQvm`UQCMh@s9GsP~9AWxTsGOI$#Cip;jG-IfgvjQxI0*YCezb?+Ac-F|?#iL!TZF{sa_Aj1UYvtT}+JEAyHA>XV4<$HqI4xO;TfG@wP@RzHA`bP_%;=4a_Z`%mSL4K&brg}1YM@5Kt4gYh~FjG89Yn_WgA#nc7fOj^E2R+d+bQotg!lSIY>(O{4N)xBVoHz~5Hz&5(B(xlG4_W*UZxa4o8|dz|QW|y6MTxA!eRCe&$gwvj_|>NYNQ=c!yxv8l@LuheLy(1a$m@oITqLH|@;TBGVi(!$9i3Ncw)%WQa(b)hD`HfuN;8Qye$(c_%D!c-l_^iTV;*2m0;~8SwUn(Z1lW8(Riih-mdi2U+{L-w+I`<gpgSWk8tyF&y45V*e34Dj0-kNhZyZ2Vf;)jQLfFDZn?K_88~IO~aTZ*6&L^cOg}U^epAnS#9UC48D4?kFSry^CTmjg1Ru8P<xEiPVGwSW73OBcwx2_t*6*jpP0xTLc#h4gd;)sD}tl=0vh0ZWF7I6e57|iYn_vRLD(Kk@`^e%IWQkFvVhV&vh%EUO}xMDM(R#-u*WW7NlxdxQIel4V~nqIR|a)ua}Q_2%g5|%E+1)k~$ymrub1k*|1`MQnn-F~|y-8|>urkti{Y1xnvD3iu7iSzdj*F?6)l+3PEyoGJZ%D2ny>DO-)RwKDRJELEq?hG0E9TZbgXuw?)55ho}r*viAT>YoAqz<+MwM^Nr955DJv||lIhl*4}o1(Ut&$!s88yUDwL>?Q`Z4rR&tq0<Oum+O>Kc5y8+*{+YrW0g}cN;QB0m^MZ*%sk==$5JUn?m}icEZF|k}ygxON@d5T2*`r4WOm41EHmGC13{t&IykIjR2ScuOFuKJsPKsR$%)u1&cHNQ10q#;Py%D2JK7e^i}Cglu_~>PiE*h^=?Jp5hA~kT;jNvp!5>zip6bvO?VV8<NXAB4GiCvOpoMapekBcH)P5yPxytC`9&|H&Qxc1hFJGmGcVjal_AWO<lo%mhYd5daWp+))Kf!@bs=E<5u#xzZ6j{WfJ$3Erf~_O;BesOpQP}kkL&R-W0CT9C7hR4Xw*jICK)$hTDCX5)H;0Dfflh8oO@A4Y2=<3S0pO;?u8@oJ1R(vEb><<m8#MSe5I}}61$WTXJSgCZ$nDj<bxxM{1`-cRA|_e1%noLkDGkMTe~y5zCzmv&%dwYB^h2PRq^`$H-2z{0Wnn5q)+hU--A~%5@D*zk+ic2%O7J%>GsO2@w6GbG2nD0?1oy6lhp~-v2Z9Bf>YrSW1v*ru!Rs3<(?1{xcwJ(KnX=Z2@_caAD=+@_$Sb3b<n`D5Mp70;<X_5sMV<#B8Z4!!Z^Xj!R)|(ct<`6p`M5sARa_Ue&Sv{)K*vSrP#`#;ZD~TM%3jsAq8JC-tmTZvG5k0(3o4^EAvDL5;3M5$OD&(@%&g=Cx|_08KusBLWdDZJgnjm?KNV8)T~lbg-tw52(n2C_Yy=%kjPqgiH^9M{h?)D@DNIqBbTDoTg!y-j&FtyK!46*{!K<i87~a(kXDwbHxG&Tm59Jo>Dcv3fGi%G16o${Q7DrTTo6Qy$yz*r`Ha{id=MeAIzYrANH);up^iWt0v|}&Wh+C6wx~0jTAv4#(g;wHVKmefMXH*l1H%Aga`=#uyfP&+B62}e7{*&=Tq0_Z`2{Y6-ngpabLgiH=h2^uAfc!-OpV6iQu))JK|UE&#tSx%d-`~FiQRMaw`vh<zPeIs(m!VJ<!sS=te0@>f-r)m6fD)vFsvs#i&50SzOh$DZQ|zlMXGIyX>-j?FQ`@m$4%o##Re^;rUAdQK=`2+D6G|fA_#Ry<9`87{HfJbB3{%#P-CfHLybHr(;Ws0J$ptDtw)^GBt4$moF846UzmH6?F>rSI~JxAUVA(|S(>Yvbo^!Du7NHm2wQcWA0SzZM6R~!VZ_zN^;&=zr82lJ8Ik`Ja0Ew(GfOjOq#%u}d<ch1aM<Q~zXJ6u(98PE{;YvUH<Xz8Aoq?*i>y8yk)ajX?6+JcAdtl=-GZRu{17NUVjyRB^o3z6bojfe_d}w!K$iZZ{d|Z-$bYO|Rn;k{6n4nm*9UWjT=%OwvMBmq(>xRrU$68%HwLd3RMdD=44uYsbXRxmB*k(lK?#xsDhcJ!S8vUUoWFne=01chu*3}BaSEF`$T?m5iH{OV=YC7x6NvZ^igu)SowLBKJn3U<c!^3Q*>}4~YTXvx!#vo@ODvyNr^*!HT_peJc6^%7f@+ve!nR|3_u~j7^z~y#(k+Wf*QF{kjt3OgWfPD!>c}R}MUcOwY%RmR9~}sUV&Cc&yn?;>4N1?iO?xgzLraVG?4qd|^37kl+j7)FC3DNu#bCl@EE6)Cf9hmfho{8O{Z{J%h5`$v!37naR+;So(=s-orH!2tEq6)+*s$LGi0{x(-SF&TAD`6A)$0QG)k8YdO|48RBQl{P`T#0BH~!WxNG%dae{K)KD}+!aEvsJcK~Zkxfk$KvlH00596W&YrFUK8d9M5;0+TY_dC$SnLlH@0Ct<6jB+BEcN^_Xl@t~T8RG@KQ1TElqhkStC5f&cn;!#7#hC{<J4=CfsfD9F24-t6c<qfmU72LH^fRn+y;<nx;@Ui4_sE=Olj?BL$|8^n}naoWoi+|ZQb%PS{#T)Z+<0!>DIZaNhLZPzUd=0kPK#$QWo|FE7vcK`>dw+_pNH+WYu%s1HwtwM1U2ETbjwNI2(i&Ohj(RTUN7Y(CyCym^*c*r&$hAIv{({&bm0Q@00e6Ui$!&bz+;@kmWNsu$vMJtUoj6DX0m^pVBGe}Qp^|zA59jCef4YVaV9qj@XT~O@Q;q7LU|5VsNO*WxP;^LzS}e~`<*;trkCD5fnx>3Fty@o^>Tf4@D*2RhauPVZv$qlU%ha-2zh{7yj!zBHt@B2g%G^e3fq3_e!Cl##_9`c4{o5h8L#Gn(s@(*Uq_SkpZ5R$vTzjUZnN{!jjn7KHfZkLo`H3v|M99pijzv%+0x}dE2am_{X(Mi0bV#-NQ;@WMOfDsQ=5Tw)1SC}4eeQpW1XLISgkYjPOH=EJ8`9HHV}gX`L+y*EKF{+M8XWxK>aJsWjn$Wks7EM-LIDyQ#oQRS;@_J99Q5p*B7Vo<Fr2I!UO%gjUH<HFN*awET{aB%_tE8Hx4?h)$B|h)k6h3eiiWlzOkvt9l#eKllgRF&maFW5!w(%03q)C&kP6PaeGas8unql()C@~*3|AgoENG(P7-R4OJ4+{<Drm6V!yDRe1(Gl0cF7?dV)O8Pn2O@rVTu;EVH(vKzGdtphBfVJ9ysJ(co-IjQ2|pta(V`KyAaYY{6hHK_cghQAW~ICytG72p9&(P5uP|iC*Sm2_WtRD;lDka{xe^w|0!)$|7RtOCs4P80i~&Rxropx80af9UiaWpa?2>^Gcx9-gH8pCXT`-3&+eaBA$riux(mIbD$#2adQ~Ok9_xnaeNhAHL#L%DN55U?!EaDJ&%U(|t8e*VbiOH~kVu@&<o_3D#=)H6d4pkpEE{YRYAr2=$~x=^o5p%{_}0^3vg@g%!>_k#Y87DIS1aGX2S-)=R#OI(O}F%r6-9VK8PUFx$K^{i$)WIOFItSZiwUMV)y7V)^>^CSI!kIhYilklYm?>n0E5?1&9|eOX3{ce<HIV@mPlz3vn6KE&}^`!o4p0;;?f2AVHqo7;!RsqM8hD?bTwj(N4V*|j%Zb^t5-uDY)H%^ES-=QqLI8)kaRrGAcD*s+xj!!j_4GsTn>~$<IvJ<<j}mglonWE+BXiuS)QHa)$jgSUTv!g11Dcu$EC8x5~}#FvF2+75xX}247;*BS138@-1dSWySf3K1K`+ZlPL?6KRkoem`@37e!^@4^x`9bLZ#GN87!W``Dez@g07wjmiV1>7$R62t#2n<-`ydltQ1^0HkG)eF{c3evg246915a=HvkW7yUn_#QTU$?rOWnHCX*H$AlbyH!{=`+5b^Alqb_Ld!CBxZySV<ihe?WX7_rUO!g)6cSD}Ak+umn;S=PClZ73EW0=~q~)->OO)=usq31&p<or;ze!+?|DxO&8?6)r0roFdE?WJjC3C_(uD4}XE_<>uer(O&RuJ{zPqwfe~j0-JwMUv$^v3Lwmyn^|KMP56@2?1Co%UEO0FqnfPfBm(`q{M0cGfDi2Q&UUc=s&J0-kY(bkJw`q<b@M*lVpyS6_ia%haYoz6R@0&?<yt1-q+<4(E7Gv8z)42z!MNxL1*0!!C%H50H4n17L!?&?*i-s$g1Bz#QJg?-9DR!V&hyOgfqL(Y3JC)Eg<(<@f{^q>_%MV0f&EiRq!rUDAYjxchrD!gZbLl9STjJt+BfLr-VsVt4DgY8AROyTu7agc6_t_uzmknvjUl46@k=3aQ>OEazHpbnb+#4OK(-}ZN9Tk)-3u!1u07$JpVHS02i@4b;f_!3JifD#<eOe6&OhR4iLk;gf&sfzdyW)OJlRHKa9KZ!x{H#Zy@iM*ssZI<_(v`JH>&mb^J5!uLVV2=&zz?gWnD04G&3y}B%?3Q>)6F!lg9)R0YFOJ6UDgmw@dKR5BABSmel-PfBExq!V#pqlw!bUEGQ^b_tji7jY0uYT&p_&mmMUZOs<sLEx!mNgO3Y=<u>B1<CQon-4h*Cj~E&RM%!$GMc>9+*|&tAY;d!(?T?&`o$6nM^;0u^{}|X+dJRvj7MA9RgFJa_+Wn5oltl^h=-ck@JiXSZSO^YdWIr^+`o6JQ!t&U9nsTBGJbBH{i8jvUj_dH1`hd@E&X;Bbl=*xd5agJy@g27pl)DLun%qeD0Jm6ZpjwR0%HQ8{?AZQ>2TR_H3Ou-q5sD@zOe}AIqk31bb}~eFSclxs_<Ca#hP5`GiU0!kIUeOUSH6t@XCwE%2-rEkYkKT6ZouG5HvG(*;r#N!gHhs4zABEXY9Gohr*5-q?fEUif>^7B%M*kyzP4W?zvs|-)BuE~$@v}4X+L+(!^!vq?psoPCeiw>gZq^)7(}!+KxVkPZ)wAyC0Ug~QfEE8=#O&8#|xBGspoj3`YEx0W-O||&g2NZCR>;?KwchCOOt#)K~AOIIzmk;zC{_X@a(m?Y%w^|8)0+IK$mxT_RlW#gYjG`6!b0<<h19BU^NM0Z{i9@&DC*_u1N3Z(bu4DPcWn}O@|)LtIJ*>dDgA~1_x5dpCcewjGt<Ky~hw?=AoKyNRGT}^*O;%&(k;|ig;d$lTgn}MG`8T`GB!UM>Se9neixiq&aHMZyemQ1*yHiB|Tz5&&Nf!?H@HNV*j-vxrVe$IQ9iBJ%T@_+f{kVLPtbF@sye9jU5_U1(#6#q}c(7bG3BB`W$dZBiCieFjERdRtTZWbekr8e-L{HCUcR9T&Ys011YS0zCz1^=@;WDGcXzW7m!)8s(UEQ9I8l!_qFD|gp^OiC=<8mo4`1V3k<Xp+tP(epEy&ti3ua}QKhGjcmbAf%4-F*LCs;Wx>Opc0Lvvp@|sN(Hq4bU<2<Iu=#p3H!ZmTp0I|)8_Df!Lj85(uxl=drig2%rN+)nX*b_uyBL>MJ<`>PXLJq&q@-A8FWz=Egbub{-G@uqMv>19kpZdb)qND0Wi88gb#HM=Bm%#Q>dIfhw!b#-hIZ%Jy%*>-3+t&yS3Kq)CQv<21Hw^7w&VSdqxI{#kxw?YRSog&mHGxY?l|oq`3%wID<oMiuPW#F{f3_^j0|;{CJ{&IQ_S^n7;qmwIs$@i+xoT#Awf7?YS0P9M_Z;y6w;Pb=L3xi`SWU1p5wa*Sy!Cy6L+SF`1uL7t(;j_;oMsgo;CRwO%tYiXh+}J05d8r+OQV)fTXvbJKZXUU0qkL)3nM6An_iz&EG$#a&h70ZFH~b9AUXaB*$O^2@#Z%LSGw=Dcrlz`s@j^>zT~;u=#ImkN16e%(5VyC@pWcG&)aTjI>4P@#*CixYDg-l+6;XoapR;lC=^mD{=`QrN2rWgW*s;9f6MSSj<J{jC~S{{X7vcXi~T#f$iZv?*PrlhFpm?0tnnC_8wLF>#h2f9F0n~AK=|Z+1*jWYCeGh)>gL1}>mz^xT|3!>H9!|&MTM3d{+bTzit|Bu3|+@mX!pfvOI)Xm<Tj<FrtLy4Qxu%wwDNU1t6W6tq<7zW%}=6nH5D)-&O;oDL%(PND=M(zNvlBK0s*tjnUK<p-napMsWZp#w%khq2lilK0AT=L0Kt(hD1wF2GvTE4+J}V*afk_DJ(LlAEh7Z%g;zz0i~7dezVk+K24LwQZthOQM#Y4`BhyAHT&SPJII;jJ{Y3;3btM;cLg0}6wD#J?9ss4tx(N1ko$+jfX3OMZv!M!_F^Jvsmz3NlfwXM62|{LaUqYwDpeM{06LHuC3(*CNFvLSw5eH$E6Nsm=ag~G$WX%LA(Z>oBl;R;eQ;q|1#89IyUZ`x`AV&h-uSG&wCMIHQTLYmgng=1pSq_#65*-1E6GH@thmSJb6TyCYo8T31%*ab}#s=%<Doa>`i?IfVa~49CPjG}E1K(@h-IZ_IggOS2W|*HpRF2!j+;gZ#4BH2SN`@tb_b!Htn8Y`$=;XwH4>|S$70H9ceOcefSdE9IQPy!tf{NfI@(_MvhNqX09}S)h>zJe$m&YFdxHZA?FwTW@qA<)6M!M0|P!ilObWR^IS2o*=jwdz{#1G-)X7(@~I75Z{4ReK|%oRT(9|wcms1gh-ZxSH_gvCgZrjnjgYf`Xekc_l(W=yOk=@f{*oLj}7RhO<#;$Zix-{<WP^A(WtR_nn&88j9jZD;eViwcmjnV*WyLIRS{TY^p_QCFA-t4515GS`!84!(@hjUezmqOaq8s-T+j*5OIhFq6tmS>31kE3*;O9;k~gsqr~}Wst%0r;$mSCO86*7V?!hFKn!X7;xCgj}PFaBx)Zw{wr6EAQ)`p@_9bTu2nR8`Qp=JH(KTku$WnIa9;vqDU^#GM-hBJBVc~mVo?>CP)|CwUv|fM&S^Yj(c-1L&~^n^Z9?gawFN=LI!3S>y%}-hBrCs#`&kxBISR>I?k>F>ok_`DBX`a5dy&qn-0)9nE_nT2K+$r&r5uW?&O?r~<cy43x8j(=aputX$*!;U?V+;x^J8*uEv$znvZRQ{J0@`sf`{kwq}s9*o7i;<aLU79$tl#|8hG>5pa2ojPkEsAKlZeSOz=QU4a^A`c(7=xTmbkDIBNc(k`yi>2~qJOJQ$~IRw2Cu_J&D2<G^cDh=pR=SJd69nZy(K_NhM>kZj+Wdi#pik~^z7P7d13FeIt(h2Utcgk>r^<v~*vhk`X8EZaPf5{$@LH33x%P&FT4jFLQG;(aLGT<E0{h%f&WYGvg5$VgfZkHOV^q{vf=c5$Nd-}iA4?U)-l@tv8g@|6%u4>&tw_$^tla^Ys1!|u0B=0ibZPRvrsUe;Z2=iq|y6mGYOp`El65i9lt{53LxI_cg-&?bB<*y}9zxB}oirKwvwc|JV+IY7;$9Tc;Lhm?*G!ym$`WYE*6hsF2e$`P&f=m%)#a;yyi*kq61Qx{@BjAHplg$|yL9#(4SH)@*?^*|&nN>4H{Pwc&nVe*lq1=_PoVA-9F%$N*WJ=?XX#HM53LzJ|KGDys@Xx+_%36{O(9bh3j+USJFt7?VF#c2fmiz4L>VvdeOZ_D)+ce;*gt@iaisv;Kt^ABU&*y))(;H((klJd9%uEV$Mc?JR^-?7|^s=OCHX&oObHUI?}mbBw$N_sv`nJ&+W9z4VWY)P|TQmR?&@MgVBPAYDMa}_tWgTbb3Y=y&XB2rKS=^<{i=z<7g#OeC*E$Jf%5KUu5*xE;1#Ce7hDDhUU8Y{U~Y#{_@KZnX>VUClsL+GCyC$2le1ANZF0g}mM55-uOd8hVY6&2R<LZUyvq$Lm;p7fj}^%&P@l!~Rqe#~yYbW1GWi6W~dM=IkU0#jet%S@h$pz|(KOblmN!Vajn$?}7a80*sBMS^mSELKkmM3CJ2CUsxH#199BKQ<kUT@0fJu;Nf_fp|j`_K2SR?Q*<1a%%J!p*;6#z)g3cB=f%+3GvZQ;B^9tPOWoYdxzx>FuapE2&qeeDD+c@w3|KFK2#kiI!(>vb8R^K?p)I_8HV1QGH@XC{GAL3Wr3yaCA8jjktfLKE<$rpJh5A24mVm)!scYR<38D!ylDC9c!*4z#CGD|(W#}}#y`x0(Tc}OT2dv$YC9>IRgqMbpumTs(tO)yAlb;b=K!mlt~hh<t#T#gv!u~N?i9~JYMSlEDXZw_Q${kYgU%dkTvT0Kx;!VWZquOK3!C8x`*VYQ+6%e*6u3?Z49u#E3Cm{lrL~Hk`x?bLl|MFqI-|i~uAQMlCO5hPCMd`ZO}i@ra4y0TJm%+BnL@5I`#4ENvS$Zhs3c=5rtVMH@2uqWTpt#KYKB#e2m4!nun15d*Efw+z0*m*BWTAgqmrtJTJeHcy*uK(;Vz7lvNKqp0ve@BQv{4v47dmj;nx*rY%NSV27r0q={18mH5}QdP=h9^R5O>g$@z+*h?JN0A7oHjHt}Q}qO46w2jjLSfETbKs0WSSLwJ8V8@kMg_EyKLDb<!|J!BYW!3U0Og4&0Kj;z{D@uDJQ{&MGFK~U#31a$evSs;$<IiZhDvx9Oj_Nu@6RtDh(*p%0kB$3r!l1_wz8bG58e3EV@g(WrJuyZc(|JeVsP(Y2O`lFYq$4ha4?-yzuMM9+zp_c*>7^m&`3d2631qw~4Bk(QhAu;sV4vp1vj|qU*MyOlZP@by`$T)bk)jSvFWM*_$Kf4!<XjH8_0CPNNh(Ueg-ow_F9c{a7wICGCj-(;9aIcwP@LqcW*tEgA$m7U{4_!I0IUjwMf}J%0iIq5w21UAxlLNmCE7#Hgn;udatroq2khj?W4GVGNDR2iU+Gk@y<cYih8}yiU;y?^+%NTA&(&jYqf=9;ILn^N6#Gx{7-Bm^^Cd~0?A~4iMemP&Uk|glJ9K#>mp%A+EUpR&n_v#}Ao}mIu5V}QiiKXAw<q;d`Jd{3_14WGjZKHp}Xxfgi{k6Gb0lwB5@}@r)v&D8?v1qr}|D;1E@GxGwF1Y{{3ftNe>Mgokq(~4A&v!B$=L;v9w!Da}q<B2x;hWK&^gMYbJPm+>q`Xda4rq_l7~Sf39?#m4JfhZ1SH95IrliVV4>9jU16P$S)__o$)@9yi-xX$kcljtz(<Lmi_DIAs7%-%G94dr8X^>d5`-*9^>Vn=mkbaUu86}K+QCT1rcd$e_jMt}=?iVq?zdIdfEd!*%Q`;}DP{6&7aw_D;=(Qv3QLVQ>B*#Ke#lS>>U1%}}5Kx<FOsP!_6#%wXED+EYIsmYulrqVbl6+(lY$GNBC;%q_vbqRnX2V-jvF95&j+19`rTNcggytG4dE^hj6AG))$~UtRmS!S=ffuh?1k0M9Hls|(Yx(_fW}c<UICu{Tc$NreoxL6-fe`7%b<^RoIwY44aeO;)L#sebh*ubmi(?c@-Fnic)G(Q1y^!>tWe=_40WA5&)Cs-l`nV%P={8hBe3Z!EyofBvqT_nY`6{|RcAxQ01|@*@tibG8W6_X+P{NdBMzw_l6x;GW>W7C%rWIVZMh85g4D+iRb7RVV#6?W{mEo(6d82`eb*jsp(nazRgYemPT>&21D(BEG#$-_gw^|I!O#!EA85{7u+F(7FSzHm3KxT;qi?i^0LY<AiA4E_fN{ZhRC<>6xK-9bddL(w1x@|0YZv`<2CV2hSexTS&jF11$$K}nQPaD-Q?9C`(95RRW4F=CK*JcYbdeMZ*TZv0lzbJmx(}#)uRR(HFQE6QOF;Uk&ZP4^y6u9J37L#X1j!ihC{Q$Pa0L0(Fb!7M`e<&<osZFIDjf14`srPj4i&*i`=d)VqbvkF9P&eqkRT{c789-5hPDf3fX6QKV|0pLCE;ytkMLQ7QNHp)XfpfBzQ62!;?ZCZ-xtRtneG5qrGz|oI_fCa;r@;u}pK}{m9gzC=U2}4C3c|9!OQ$W3Kv#O0aIW7SU?avGiD-FlaRn(r2^q3`LV3wrL&^z^$jd}94)LjkQq~V#8|f_r5lq=G<bE~$Jo*q{DOh<;lQxiMu^<u^9+D%7l%OY6l;{^03XIv@oxR?>wMQ<`9vc};OWa>RhI68^I3PLuSOPJ=oeLBY;WuyC)4C&)1u~7&V9Md!fJ3@g5?dF*GZe9e762j+BN?z;4q*H0ei1C$vMmy1wK7R5rA)&$m~#S#2EdU}AQ*<iVQd2|7l>g&a3z76!K6ZY5CD(NU89xAmg5?_m;I@$N}AjC5X(RM2s?+jXQ}SgOmwZMtLSXzZ#l^y`&iBMKXZ9c(u?+`pn9!66K(a4y;)YqqFUCNOt$MM_Ug#a+OFs48u^uo0f6_Y5YK8ek%$l>1D!=QGDCJ@I1IHZDM&#|S#|?tT1H?x$p_UOF^hQqly}tGog#2$!3h+^2sfhHw0FS`R7vUv)=&de;{(*DpqFr+VNU`8&c9~gZ1+nahe;J{i_w-VcVQftKNtr}>2Z*cMgY{Mr$+|WVx%sfkICdNGJEZ|c8X8#Q>qc4nqa2h$!RKz>suJ`Dmb*G+CTGqIztg9I#D9mF~{)L@bl>BaRUkIvzSVB5;rI6;A=wYp?E%P(?_Swe9B?4oeZK946c>u_t+W`8-B@wR*iS6H?OpXDh##}!>T(!{gFpKH}E}<nsR$shb;%&6g&}NIAl?tXqV^Pn2HVmiHXGyivqtdYY(Jr9lN*p${<NGNJggk7#f^o{|;IT5pl-A$Z6>40=U-#P>!~L{$}6l7FZmrXTw{N1RzSDE32(Y0H9fHKerZ!Fb{^bQttJgF8rH?u|c!H>2?-OfOUXqq`HFMZOXX}KYMc9l^iW#3HCRu8Dt>HgOQWyme%&Tz@p|gTO#nym^RG-&)F`$9Wlf_utFaEm+hv-q}~pRcUj(8^NTCm!P^wZ8PCBZGTpUF;@zr^eaQ5n!4H2{&ajKG0dquBI`)5@Og8?s@MkT+0rHpXy4ot-Y^aMblZQ38A4Fy5vLTqG8oJP3gb&!}zsBQETxnuO-Tx2gvb~$}tdCGOd=me<anRMdmcre6VE_$udJuli|8A%WZXi4hV^XIaJxj=$&kn!dhymm;0Jc&>C_r}(0qq6{a+HMtdDhcOvI08@)hR;atwx(9DJ3nnSN2L0dIsUn1vCIS05<>^R5J!g{jM)|{i5}HvF&h`3spV(z@8nO+RXAl@BO43ZbNm_v$s3@BSWN|M}jMSjB5d=jq*-`-8P?!r9WdldPRZABjz9xFNj@R2O$v(#ZmF=I&W{Ix-J38oZpFFzR?CG?5S$eFE#`3Sw<D%=-#VjxO*nF1m;@oBe66(p=I5?P*V<#&EEFoa0D0#*WnNB65R=?D39L!{@Tf03!<%v_~8|CILN*|ED?x(4{cI=H`CC)H`oO@Q$QaouHt|1v)ZG6Q&l3aOF)={HpJgrrvn8o0)g(Ru{N95F$e*|P@GdpAwuM!9@5Zs$V3n^LnI?9tWy}~IbJ1pUZiZsPC>lwpfb?{LBxs)mZ4NLnC(?kAP|RWhTlpWXFy1LwNPDoVuFvg1z!I(#x&Len(q@JA&^Frt0m+&TWo{@=uT>!=3`DjJbAEj!GiSWY?h&*{X!wNRN-DILa~#d2+*k3Gv%p-=&BAWe50&=#x8j#XfjRw%B2s~;rD1_jM!fh0`r>Y@K4izS3s<ur){0TX@yHqKFa#_uH7xDqaowWOp1uhfR8Xv(a=T-U^ofMalr`r9|l4cDBWC5ixA;~rHtJ@>7{z*ifFJw^@>kc=lTL;k-;GZ=;JO4Hf@k$D8D1#|Km}H#ne+gPQYQnWz1sV&|ehBphA0!TZd~Pu6(bPWgjZsQdfgG(+PCLFhifbnH}H-01R8!;ajpnKpK_56lvwvwn3Z4J6h>V%%KrkIIy5v(p0E1l;gm0#}qDGm%U5~4ZE7`OMpUgniXYY$gDVg#{>Z~&!YYMv~V~H(YK_^Zz?ofkx0RnP7nqrHh?Pm7qV!NiPm=fLBcS2Q$l+0R2g;6frwc`h%wdg8>bArtz<?@tJUsrrnt~16NSy(`wfX+8r2H7IP{!zow{VkWYZ4BJkF%wGnQ-gi$=4kUl>^P<jQ>=`)yLgOljSgi+Sn4?cD2_)=Xanmuc}PPPUSS4(d?Rp@X7EOzbs9kEL4SM5<5+TWm;5!vN|K<;jj;@opmqNtTTneHPg<Qce3)D(k3$$04c&UVvnv%FaLkSgkL1n4ckYw7h2`Xc2z#k;RRzH_V+$jc9_x4C;}RN*&q<>K1JGq&W;1qGwRDq2;C?3z7djr>wF5pdmsG%M^N4)t5rTfH#&7V}d$E5bLH8ihn0V;V36ESPDBOURobSW-jzdr_vVjW($sN&b^eB`6Oi~1#Be9@WY49g?Qc|5c0$n1`@8ktjrQkm?)ZWb|^73J_8$7=9<E)suEy`?U6pH);#TzLpSGNVVP8<X*-)EU3rRBg&U<xneO~Ma7|RUM1GzOu2>IZ=LMIKStWH<cL+*Ewkx&r-+n|5z#7j|?fmnHtq181P(EaBxYhRXDcnCajPFr6V<tKWn4~^?J`6C2U-myP;P8`Uj`D5eL|?J;z#E>RxlUH~Jsbk~xj>0cOn~02ri;#rY`#hC1|M?2=_+XPgWn{9ThcJYRR}sWle2*qpdTpYoVnqSb0CT8C&gT}6atf9yZ2vxCIx$rhthX&RAe~N+^34Od4yDSD3HBTYVNI)*$;3s9?l*FJeV0V3vxxYp-untJOPmtr=WvjfN>F?9nvZfoY*XPnGXNlBp1XyW7@|k20x%lAWno6#xU0RoyjuX2c*&=_lFMp4pJ@zfSiQ5nZM-^N^boyI7cjmNG94380J;D?DY4gGi!-O`jF`))#7z2wn95%oK5KXqXCuaEVRWTc2w}zqKfJs4PJQw8#%n@FUAPc6!+OId3ZRKwqe$A?o@_&p9!!8ArN)p-bJ8<KYC)UAoI#ldJe+lh}Y(sftV$lBR@0Yzy8=!-I>#59OEjY{9HNxNngbCw1U!#^65(j`e~!r0s(<@ux<qib5Q2--BCpyZ_Bomyw?0RlNGN(TZg-c0Tjvsde5*WI}mHeZFmMi!Gh6efI>zofu3m8qXlD3O%e23Gm0ZfK;aG7jZRICX7|&3X=V53(w5wE_Pxdk0004iZUR06I0E+8D87wLjbj>bE8-I@ERjNACJV=OX^!wnU_zuoQJIYo(+D#}j_670g~D-)M7dqz8n#SvD5}BfKtEH~9yZa9LQ#&6R`L*o8NafZiCMHj%q<O~f`yG`X%maZVzD@eOIR#8IcG4u?0H5+HsO~H%-DqESI&5Z|3Aw0^(NOjqC%uMW+I+(NGW?5mRTTXiD*F3edjx*=`!hz5oXDL)W}Fi6gGasM1P~I)F5B#8MBnLCTEBUucnM)Ou>;z9+7R}01`bQkSKuYN+7+yL|=b!06lI43vM?!xHfX|@PNF_29_Q{!!vLv00W6iC&q*_n$d(VeGT8BkjxjSTsD=7OZDFK3c9A@^HuLn-qSoRQo#+>KrG^wGan5Vk;MrB7W%@o_Q47*lpG=aTG}gdbme1f{~He|SS)1MX(c=$lBXFG^8$1zxNxWcl}dXder9QJ-lz9IbO|8>1CYkk=r5jAfdv$RH~`xV4K-ehAA!e%Lt_AF`b!yA93$(ImG?nHQ|RT5riJ31Rf2>E4Q~9el1`SUHkwq*dL^C>2@nPzRCG={r?ejdx{;g?6o6184H(dL*`R;{5C*=Hk$+N-yKi#NIcIsVW@GV<SJcJ<nvQWD!gqqLFF_xqjc|m%%7-A~A<|GELsdfmFC))KR(G9!Lg7`mG7nH-8YXUB5GDS-!E~SxI{}L9Lv3Ii%moa9JV<Ep0Qm!Y)W?JZ5-^~FM^vrF6C4@{$O`9UiY<nCMDS~+JD5?09MIt39c~0cFF}RJgvazo9!*H44iFv~aL|D8pE&Y+aeWFWrP4-G(2Nl9gQCMxbd|cqwJl-cg3i|HTwdSM(2#`o!uMOH34GNjPtN%4m2YASDaAGVMa4}hJIFnXi<vLx*Uf~a+4!z$|7rR+N)u<2X|y;RLkne8C^QmdWnf?`m)S4L$DH9pSsa(1`G&$mIsMdm{dSi|QpWdCv`=NsuPaW)Ni(`)dS3u*qM%%Qq{xvRA)C!~R1A~V@ot3v@@&Lf);=Oi*jJr(cm(1g>NMr)OMBi)u;HrqRG#KC4=b;~xfdy^pGwOahnHA+gW}%h5+6$4Y=}ZRx97rLXr_tVXvWsqO&k{4=;(>W|9o~N6UTBRQmyCnP;^my7w7-ncHx}s=&n_YXczODuxkaha0?9o+Da5Isf2Ev)L!okhV$=YTD?D-aW-cu@{}+<c8TkKxUCnea{i{GH&=MYB@t?pz~C{0!6_=1M<Na62yv8#NT84_{hrj-_E4fq(1_dFlR9WCb=}%)H0>Lk^g5wfafH=Dad|WU-L;|MW=0<&%+hl<6K)`|V9nW*8%l%ja(4aP_?dJvw8(UWd%H^GyEndbxJHOjmUz_}n~kFAc-{^jQqNtP>7b@eF{Xi;#){-j^Bksm+3BaRg`NzG^uaLiSzqMydIpLaEzF)3aX7;xX>^@wG#OU$T(^aVU+<SG&m`G_Nnj>%%vu~nzF@RqOK^b6L|}xCD`)xguPesOqPXO$STan?E|*=dH`L=&1==W8Du+=NMY%(tUZz2e6|u0IdzEid=%M4Ke^+9{f@J~Vn8?s^>UFf|jjcT!Me4fFN<&e8J9Lj~gl}2kWI}PTJ^Xw+w~@7)b8-RupSwO3y*VsDI;Z_Q&%Jb+47urb`d+sevuDp3EoY$PiL>~9+UOx0n~RO-(_ZwK%R8s3j1HGo8TNGT7jhIUH~O=t-Yo*6LgvA;00G_dg3M5SsdfW`#nGYB&?sSOzBo$#kjwVWM#tVGAdRuoDD{2V+%{xfDA2)%^`-Y<djpW%G*XCZ0I(1-7AQh4@AEBVB4&iHAuc!>d|8G7lid@7g56p6x+%XRq#|oDcf7TY;zM~9l?IM;f@*BJcjR?`^y_&x1zJ~wBEzC0g34IVFn6+~+Cp7d=H$w9O_#hGC&sgkT^J2Y4oHU0@;Ko_f$0o7lT59waYpFS<VSHhMj1Bc##%AusY23BGGs6_vhuI0{i-S!4A55*3lvCslt$G_zxqq=mx%^cbA(2P@?#0RK{`nPk>9Yn+K8W&(Wt^40g;vl5;a>aAb%HI@N0pL`ZW3p8vGwORNxtt&N(YtPb}ZM&BP6>UUfD$%-D3B%;9fQM>f8R+qpaAqxjkEA7f#T;#s-a2rtf>lc1IAM$tMe9hoLNtU^J5-<%J{2_59%SlyehD{WQI`t1Ct(ae&K9OG!Ah)1N__Qr2HH=gse^q$6tCvXydlu)STX=9dX&q4)pS#irDqaDva$vH>t&luT%(b|s|cLdQG)hJ=mNV*ug0EoZLy6LPA@n6^I_mW*8SLf4iy6(rZT_Tc&MSD6^RJR8sKb$5tT5fxzmn9n=aP99-&vMRDlVO^<;zXmAP@Ph@hFB&$STEuc%ax_yI3p0TrOOnqi4$j<+EyCfJfJzx&?X9}9G-)NgVWeVlT9Etf!RHqJPhp^oaHFXf|*PvWBFuVTu>NCVIIYVaTCVj`IjL+o^P(-w~T?BGBxKj<Ga~m@h}UBVK2+3$D^F)iVit*fbjtx{Lv_na7;fC9y}J0l&<S?W_Ee=JuKqr2(+H#;$mj-!Xx~F%d24F-jK2*<Cup|R+4mIL0LU5E9lx+Qo^sY%zs_ibzPHp*6&J{69Fs0iDi?srpT4ya@NdzV(!zF;c}n+@+?(VXO)LloTey>ia@I}y|yNoWnN@*nC8JMub!-eRHbNSf^JP~%2~#-OjUtd%O*HMjG`vWEy^R4TM~+rOiwboCOed5qS}RJ;vz5eNy9vexHbQ22oI*C@SwFk51^oZljhJ=`BcGt;cnZTe1bBB2TtJujh5yH9FCXCvW&)A5W7fEc5ytJ>xZ>I9BFftbtkBS8P8}mlS>!In*dEI<xMX;KP!eUPx0N1qU(FxjOu&#o19U~h{k{Pf6CbWy(izn3%Pb2K^M_`2QhXHyV`qOhM;3I*d)@$k+MD&l#0hc-dgdT!>XqL4x;vP$Q=jUHAl(srJa>Nt<TXIJ?LLw+7g=oT7T3W)N0LAG;;(KVffiSm0TpD1vOg(l!~ZCm20KRCV&FNKmaTvk_tsK`9P18l4}ptLyHxQkmQtX6lE!?j3NvS2nYxO000000Gx_7x^G~lgT?pi<1^vMkGAw3jASfn18eN`Bqr6R7xQ8{65dI~&$>`vF^6)I9tzSy%sb(4V2H9cS}}W@LZW2>$><mWMyw~&mg#nt!`l2{AeP<u0QTR7W&zvM_xKu+!?#p)4v#;da<g%yqNO1a2V#u3_duY70!x&)BkwRZc?(|>66=pyM!>2dAo`BY{{j}?k?$_9k+27wA!-aaUmMae;2ws<Y}}z9^VoC-?i%4yd~z;`d5tM1O^9F8WTr_|VI*n-8|U>|f)Lgv;>;lZsEwt!J>clwlzo17&Yvd1&S7}MI3xlG&siYa1ZV$*m5W#>{rlQ+F=Bz=!9{xacoDWJ8PXmILn4xoSd}{ij<P25!`@_u<X&=eEraL(Qii^eci@Hf29P;Cqu=Z@6%a;23vbbM|7c1#Duk{Ul?G|J=oV~@L19)yTbTb0;c;7B(<iz6=SsS?U-H&e$fSu;Rl(_|NfS)B6^2UtJ|%79*JLi43Xthn5Phuz0WA1In<d#LTp&4<aQ-Hz{hT_$O>Kel9EjYoJV>@h+SDANCV8>UmUGUf*mWlPZIf{W0GZvuq@HZ$7OhktVZ<WK2L}0JOd%Tgi7j!hTlNNp_LBAYfrltB_2e`8p|$QE9BX5RIh(a*QE~>?eIJD?N%R<(PFnB6zl-~Ek^EWV)J@+PrkjIwrW9Z1yG$_a2_bpIPr=(NCd+&9jh}GED&x>C@IPr&hnmYe-sdMp2>?SqgQ|(Oy>L5V?5O%26<rWaVa_ZgP%xbbF`wqd9>K*eRg|_}gB9|R^EpnX6uGZr2X=3Ijj@1d6e<JtG5lIr3`y+kfv{S<8?$Lt3X|5P5KjQqMAaL^cCO|9)t%_{)~|@wDonv6#=$clC<R?&+4Mf9IrFJaO?TkU3|2?LkrQb+A3`I*%7>>ry7C00up2qolWAv962IQZ?-5#k)$~}LwaTX+V#&V(>~#jBG8p|yjt5dbJ>Yjo>|v;u=_FQiITY=MGK{V&1E97ZfZ7?<O9V3tW1mihmw@EH{VXYX8SdtEh{t!LZl_s;_VD#qv{ECQrf1(>VLBOw7;ygHxVi~k8(xBR=Y)ZI9bX<^v@v^{ZshU=Bu+JN8N@M9OXim^1M|DG?WCr)e7<Y@hARBKR2elDwj>h5RS+fiH+K~)TgN4dTTA%ZDa*1Egfff;sn{5;p+Fqh0`@SB%}&hsiv_?9P1G>KvVq1*I5jJ5ee`meSeA%4T^`#$11D93HBdinb~BM&qjKm>G*8O-BeZ3Ty5<a65ajp$#G+lqO4ma+NzaJ1w@3jzkNDaTuw7p<M3g4%$zFioDdjw{r~}$`{4H0W4uSEj>9uqd1TM;<znT(XbKvw&RF2(8n`s2ZPZ%uH<4+U4dMI(b4H0+bI|;SRj^y!yvyekh4!RD8<|uMCSK_pY#<dI~28~yk=ibE{1~fmT(2$oOhS_b<Qcc(|8bEmUAk}E_1@~(;p5$`kG;fU^-4=Y^-R2J8R|#%agswo+2%QCPBmdR@ZDS-mpTVko$>b&_uFjKUxTl{Gd?_G;odJU!Z`3Qmd$E6UvA77J{?h-8Lkky@nC!b=e?}<iF!I3(njw?OaE>DCn+tWfa=>0s#NB(3G!Urf>P=ryaCeL>W}K~TC+=tFcFbM_Wf2bVGJKK*@YGti7Z`$oM9pLmIp~$lEtw#41A<*jvy>7OvtO6Psv9U1Mmqi7ruBnVaDVWJloTUT642F2Eb*o;q8CGKzf#=YTelA99>0v8%Nt`UPMPIl-AT)HZV&(I2)6i^u-N_g{WZwn>kl)-nt-()yjinXR2#DaUEEs`V^{RU1`yohEIeCX*$T2-A-7P!L_(HP4>71UqdSI8c0unwP2o)HQINNtpNRX(UdS$yz+Pqsf=#vhpp~d%t#DEif{~jCMPczkVra^{`g>KzE)5w*I;ql>YD~^z82v$p3vv`INXwD@Ghn5~EeRyFhY#sbe~lj!{`qKN(*s+SNam;@5*5o0P&zoXwAb<y(}`oC=vqW7;zy^4v#mou;T*0xEaop-+(8-1!us-O2(nKx*{IdW!1|N6N|M}EUKC32o8Ck8jRK#QK<@EA@xsc;aF-FkXeU;WQEJ%@iccJb;4Vedeq{sVWGCgi5Cj6-Uja883A4aq`Jyda5_0Od4>GAC#(7?}^K(jlQMuKdB%v#ygB}FM;4&UTaeKr~o9+h4C?ZhBh~e!7Q-zK?eleY<XzX^~=y_4KGIx=eQ>$l&x}t*29wO61xcOX$fjIR}5eA&6!8n`$n2bd-c8g0M)AUjAq2kheQ%hc9_~r0N=?-R$@b8@^a}I{npqVGvbHBjP9|Gh41%M1z>if#$`p$SxHu9vsV#VrO4Evvlc9>6Tbu65jC#Yr0jGz<WbT7DbKOrLcLNj$(L{_n>C{s!&d95w3EJQ2|LeHt>Wuev4)m|cLmY*~WohwUWm7(P2vDZ~m-Wh^7#Rn@5gTH2SjUmnumafG>Mj#JL!g{_1+v!HqYr0dWn~jl*)74e+@>Z%F(>3DcePjTb9cbQXd|uhebiDT2RZ!FF<#=M-R1dW{)xm;JXJv{n2DWIEV)hfsIYQS>b#9;$;g}RZMC4I{D)H+gzcLbdk5()xe|1IJ#;}Zq)tWpc^KB;h5#2Ihb6s^<tL!#dfV;2TAm#Iv;Y@BqF?xUXAhh_(8gW&3sc;AVb~$HYHRT+bNU|nHVQOx8F0JLnQR|330!Ey1v{02%%(n^&5acItD(n!Y{rWP(0Q-FF8YU3}eyU&$hTgP!{$nD6<hnW*VQpWe;9z)NtR^l&+k_Y|6A$D@M~b<az5&(CJ_a-zU${^Oy3iMHU)sVB&w<i&`P}C2L8FNouy=eR0Zp?{0u*lRGWfa3zm3!&W@Vf9vz#HZ>x*bEMc@5AjS#h{oUfOF5h<?8h_;fxKP8Km8EC+%+`pW)fZ3OWeUP4D@W}UBTCI0;>7<}JZlW{LiWp_HK(C{I9htjHb+)_5I$l%s;PUCupEZa5A_d`*h_#PVi0c&C5IH8TzlbC$ME!#=tnezNPF(>2J<OFVo~jk_ja1kWip2%s=@WjFh^7cu71r`QRrn`rS0dx=hzi(%bc}kI`RuebU@w)N_<ba@lYt-$Gu-~Aq9`-%tXt{g3IpO)Oj#j@5Rx-Sf;q_CDVgSu)(%G=a}Y@J!?3uC_a_U#?5pgmRaX47%YiSncQZY=4WmR?rw%?UuV7x}-wKJnYtbU<B9BJNeZ%jXyrUc`2miVIWDta6c3cN_;uG07IfwGG%uT+Qz=lJGu!ng*KgHdI3TL~NEvcH4Vf4{AY++zmXMeP@6q7Ph{l5{jRo+$5Rn(-D$laSg*xAV;s|7s}a^nAvF}#+xudeY+>gkHcc^nW;g|@O{f#BD`!7#ieMpcfwa16fT*MNU)Gzc}DQ)R1?-LY4_zkpT856r{VS&36?OK4tq=`VaKUPmlqrYK`t#LVw1!PqZWz2hz53~>hQ-e3qCj@j*Lt$lJ|U@8|f2V!S5>Jvu1(bH6Bm^P*Bjnj<tJ=0KP8<<}Ai=&6b=v>14on`2XUQFo%*~uJP4luJj^p;MeX=Jq5qj2i^IU^Y~5j7_ptV}&|_CwRUM0^pyD7sZh^V7sLNqV#{R`J73$;Z}SDb0#as39~ieq%+s0QiG69cwi08OHaj{h9bZdTUk15ak~h7KF{yQj);VY%O&XZG}y#=zwTS!2xj8tizpkI^7(>2R^Y&A(dqlU=*3gaDDqti<N#XL9jAHn6n8Qk4#Sm<BxiJFsGV8OItrw-fnY|qd;tk=VtTz1@rPVc^Y|_HISC2ec8D?J%oscFdICMrHBs1#c0jJLKsbb4rM5K6wW8ljC>o?Q7jlfnJs|LQ5aiv@=?)52iBpq_B(%eGuABLLNp1=$qQgNh~v+bp^A;TsAoY8?T%k2Iswh<68A+8CXc`T?7lIC-W^HGg!bj!kr`k%oPSN^z>r9~1i%M%KVdxlS}-%HG*p#@Hlg9ibPzc`z>voLsy}JqK7bTtA3=3WAeukJK#o8<;XN(&Jg4z`z8E*>V;%WkpTdDYf=E}XRa+Sy15M>Z07rq8vr;+jY6Hm~<-3SQG-WxUtv17f(*QY8nXZSY_e_Hj{0+JT{{iKp290oQX`(FH%wWGB;wpeSM$uoFw9FrofpxgxZ6a?>XL+DXpT*Mg_pPksp#KrPoS?74OCMx$WX2ygUl=42#H5B=62vMa`~m{hsDO{R?Zey0F43U)bn3Xqs~|7h5Kt2*xYf$EdXl*earEs_s12mqV@?cE)$++0SHnYx4kabAZnR5e(M=4d-!ysk%L2cLujn2#V7u(Z0^>y<N05wK$|}RsVaDeO`%fFjzSa8)Ju8ZeZu4SkpFNMMh{H8>9P|$3NR9;fviCt7uNjrV8XQ<XlJHLF7MtIi0mCy*rXVKlX_i@aEPM5Ori>F_rds%k4}d%2lwr+xt~lgdIA9W!+T(!hU?n3UFh$*Z9As}F&JQRrMr6K5@$E6IXyF<8<4yVXOd04bmvdL33~d#97AnW4PDt;-8ls*ZN@;tc*;vfJMOpx7jT>(Vh524dZ*Xe`YtvMGFgbHNl@!uLQ<9R=@kBED6fbpAf+mKXbUs{~85RNdc4f_fnVd&N$0#RnL`~L@ibZ259E2b^xygxz+Fn$0n2uD*a6(Si4R8=jPsS2glY<rsExG4Al7v7r8qW8~Y6*x~R>p4FQhA0(Uxu_genM5CmA4udd4Z78ZMh<86FijwqGv!QCCqNM`H*}qSDh+TJiuR^um#dNahad%g^MSZ3=J33ylr7o))|_zQCJzdEsxS$a^Rqa7uUeCf*b8Vfx2SdY>HA-eLVKPdYkV;N+;mK)1y@vpvAle!s@<5!{(3sV;x${lfMFZn{L(%K{M}<A;nV|3MAF7v8KWwBbL|`-X5)Y&rQH+9=?L@)+sQy!K~R!+22vTK-$+z=En&m!ILr>w|c?CQ8lOet`x#Pc1soSg;>kuXV74hI1X2+d3Cl1Mr&xW575isxfKHdjSb415ov4U_^#}uermRzV%_NQS5H<l|4}TDzk@FTVoGTA$Ssoa5i#V2DGH3XKM2$f1`6S&2qi0LmyHS`8Ta9!=e9t7bOOj}xGYz(%i3Es^f9Vfpr<q|d0B$eb_PX*rZ$65u%%k-l1yA%<)W+03hXexXdVq?YMgpiO^J!;d88Mxa|5EdNd|`gM=_ZHNNsmxzPd~Gh`Gvk;8hL6)gfT<(L}^~zFH{b3OmFvpU^%)wEktCYZyUC&tdS8@P%=^Us{~OL#pK-4xUeZKt%`9V-1>5YzDh)Wy)g*Cu6|iIUE9?XNpxTf;0^W1l1zQ`tx8A%oah9UViHOu`3h-&UF`W-g$MZugqaCtqKpj{zR=|+}_%9wic1%4cWIfjH30m_Q1j32-;UgB<c{^<u*hH|9q;x7mcG+D>_Rw5r@QWdMW4avo+?N4&?bK_o~+((9!}bN4}XvqMp&VF3MX1F{dA?=7QVm)^&4d@<p;-Qrbg5w#h|)r&{n7M2U4`QP2d!3FxbnYs5UYJ^>52jPeM5`ePbylFq84g7Ft|TSXuC%npetA1R_|LP|@pKKv8d0`Ilr;EOf88<C>F(hDSwvaJ0WgJALc_3cnoEUaK+&?oEQB`y$D^#-b(UKslQDX;AVQ?BL#mrm^4n9fq$#gJvY6lIxlX-p(bi*<LNAFz-Zs5|SaMv6q5xg#`Ymv>YNZXkde$@r-Ub2A(9qJl6C#ZuZq1JQ1Z1@Q0aG^VC>7!e3~NQ3ycf3hGvB6-qbvAh4+o@eLLcuCeMvL~3Z^j#6^p*zc%(+O>Tu9P$;C(M#S*c>Pv;3>KuQ0>;GStzBP(ayAx7j~X}>p=n2!sjJGrwANHpsW=$Z4Tkvwya0aN^0$^S8uxLi(CT#9p2g8>tp0Frg*Z9E1LR>Yd0f6x_cba46h`-Pfw1qQie;muJ6Ku>!ZEwfUtliqf=Z!DO+Y$le!OQ5@0O;#L4w7+nas>-K%OogoKgQXhgb{+`zqyLCir3u8IQ7R*VLa40%Z|!)xju>f@gh{)~yRG6`WS*3-fQAFt<_U6J;D_4bhN8v{ZKSz6s7mncDB!!*?@S)V|jcN?fo1MmD)+`m4}UgJ!@Iqjhf6dGX=9nN0U+?-c}POz<jQL@RdLoK7Y-Ncn#E?Hri%2J4BbXOw@RPM$K+GUlqlPchjA=<G-o%`mb=407Xt8VOE3Su%ejGv^0Q~PdngD?BIPB+PhV$i$PFRduiN(8dG`l(YTJ>|4dPz8gpfNiTuLmpIJtX#B$$id_~(>gE%3U7K@?{-bl*t#(q#;(t~yc&{FM?HLo2)IVZiTgOwcPiH~22Z~sLC{)O<l*++(EEQnL)oh$xqfGA0vYB@N5_6^syK7y3RJSn6%NG4Ib^pZZxX}rQZ@P~ImJU`=BF89%26z%alHj)EhP1R!+hvn<+U`>XsH>*rwl1d+~MkAFuL<M2uN%#b3Cc$_D7*UqI%sP?HI3z7EO&T`7n}@PCFe7kBBm*0bCI^S7aQcK}!cqH&bQa8g<}G^PA8lRiz`QNd~=?#CKiZJ*x#rQ+I17XbfL!U=56}0p_w)DIhI_O<BO&6a>-20o>1oN4g(@{NFa#G*%h_ySvXN##t>;L>B*i17t|0&~WgddRvchlju!*E$(Kr7efuh7ARisS27wC@6qlq{{ex@8{nIu3$Ad`;Btgu_$UJ~e*=~kOs2(K*}jTJ`R%95%~o+qoF0Q<H1%|H|0SgaHOt62kDFdB``C<2ipUbAGN=$}fYg}`Xy~m2vX4NY!_jrbLR{^kZHcZLy00@p4l!kHqrw+GvyMA$!|m;B3G4|Z6dx)rds<g{Y)dI*T=VQ{IF*Vnx6b|L9);-#plM$bZoM3d?TeCyE9;QaW5X{~hJaq|W<*U776k;4S7rSHUkuC)WQpM<;~=sM@!$&KOY%~1nqBAqb04@twqJq8eZIX%w;QqyT(m`G<wlc_z}!45Npl;!bD!ibOk))e&uWu1S}ZZ*b7HKI{kH(GQ#)wQzhRii_3aGqJX@#__}Xr=AM%6umac8q%LJY6WDh+DQR5+RBJ;r3{)<cK;g%F7tt=s_b_Jr0NaAuy2{NA(`W0$zd#P|3(JW5R=f*{7rbon=Q^^S8hyRF1Q*z^M>7Xb>F+uLmjMF)YDidKskE_=d?G46mYu>5lw5`mbZH+eegKjB}0F)E*d?|W;598CJ=k5A}PDtZp4?tz5TU#Q3AN@&kc`IOa)=FmPdObk*Ct!|aXrr(YhOa3}?RD;2cL6ZuHxH!_u@ix!3{1O$*4|Cqg#oW73st#*G&sKWjr}@Am35ytS*6jxsx-#S(oyMl6ZA7Qq-M*9hM_)A0b5r%6`oRb$Wdem`yQ+Tfu<rJ-3@Vv!-grXu@Y;;i@Q(xphw^4y0f8|k_7J6h+?;J*MYzm#U&G;)ksUms2YO}i+kD$HwCNK3+eLdJA3eV+<344^BH#$29*SsX!l*jas;@Ws6Exa&{a4}LQDBkye69QL#mqmt{g@^=63e<8F*{L0wt+>zUEzh%Dw$cH$&W5wKzFXMM)OR5oSOMKc&ed{l0)f2^Ic_mCPlNObyuBD9&D5wY12SY?@@p`X;2!C+;4O8Sjj&k3sdaR>@5ayY4dpFoEGHzMGKRJ>8o6MJ1k^fhQA{vd^)j&PF|Zh(w8wM#Q`#;N;fn0RL7fvT&iiCA3lrB*TlLSEfeS#*O}=PLc@MGnG1?BVNZX$=bZ?ErNzKc1HQ7vOr|mM_J^CbKx{e%j~Tm;0U<4VQDBhYQQ)XiP&k#3PS;frc5BCk73sUeJ#}T#Hw`LqN~9ssn1>p(G(M2_oMDt&|US>VnNI!)trocSGbgM6gfp!RJEe)tsEuqTb_zuEVIa2UR@|6!0g(#mp!p%Nx>m?@PNXf8-;{#t!+jPlx^&#(wMxHhfeKxs0C!lLvWpXzlN=Xz*ina%^4EGui}wZk}4%o{Z96ziXkH}T(jJ(q=z^F=J*?z{7BCbxlVI>Z5cBW?s*9h%}y2J_ZNMbezA;W^)?u|1gQJ^Wz6sC5SIxOYkEulMwUH9I|Pi=MYs9IimKFWFBT&~0TVpD#kNr!LuG{VTNFo`rw)W*&L*E73c?gm34+wqAGh@B#Hipi<R-KuM08WG!F-{|%{865^O-1wBjd)*BRC52N?FoD?%29t^hPkdez6q`O6Nl0(M+X`xM=no3luD-v(ZX;4(5&K^9*%M)m0y}w7|d786}Jcw|sPp9*lJtyf*iLTiaKGoJGZrF;r0bTvP1c0W-$>>P`!?-68$b!s=EqU;cgxi<5qwL&_k%g4o;8U_puGDa95o`ZWQIlSCqRcK~+MwedU)@TJH>lG;ddJ23i8*@9)J0hjR!VocVPP$QnE^W^c~0l{p;pN;jN^HrY+SLBOOf-Tj%WM}0*F1MNtOzKw1pJdXqC=1^T$kWi+Z&0%v{_h_xtl+n-`2TTYENx3A&!7+Ae}-tIX_xDFd-v*_ck1)UwNV{QVcJ9+itipF5zg8iY<;ftEvg`L&RjGQdl?zaUOYP!U>;`@S_-E&^@C|y-rbRf^0Qm+p1oB_-QtDyteAz0d!BjD?BPxTrba3#3hyiU#I_~>@L_w`s}d`96YRXB@nIJ0@ILiby{P~U&p#5t!ic&GJ!XbR$FwtRia)hf;VenSA|K#4(g;@}&H@-@!m2M1PgIYeYscA5q85H+nf_obr>JZO9URg5v7i8G$zx?GAwyvq8L&>9w4>73=RTO9XrS>?Lja8aBLoUc!pf*d6(y8pAIM0@^+-aCPuLR3K^=_Zm?|=^FGgG^JAXk2C`U;)im7`H&CRnj=J^|n2e%F9JuLzQHW5nWE%sW<6CK288)KVIGfZ~?1@<Tut=Td@X5Qzy&N%56a7Gk8zwL4RfAP=gK1;-oU_8eMfUJvG-B@k(#)x(_^H%9x<N^|7T3@gZkr^p+Dq7+_i)MoboWC4sp44kV9&%0e$g)dtLg4pEgRYt51#5=@A=b2^B1Z~<0|1rbs9<ttsDw)b#eg{6fp9R0<cFiN6F)SLek2*=%Bb%~Nl&P@vdJ#*I~ziHm+vZZ)4;Clh0kTH>ETDUJ-t4BJa+f-xrqv7?`Y$McK*hd+zQ|yYP^u^fbFj))Ps^(2;hV@1BwLpu(Fgg<-M|#($nEnG=Q+Ydaxmw1y*l3f3^#RYV;Ox^1NrtJWD1|3ZT#s%o8u=@Z+mZ$SpU8y5(ddE=5xeSCKv18~}T2qK(gUesZVCxfWy~<(#Fx3B+n|8WGPhKxFuBCk1sY?uV5@lS$N|sF=)oDS@R!BA`kE(I}$(-VpwyhJO+zX_n`9$W!<l4z;?0oHF$J2G+6tsw;HFi`LJg3Qx>di&3n77;ffo&j6AeV+sRw4C0EnOB&DcNbg53DKQeL-I`;K<nV>CG2{Rf`OY}hg7URtsJ5C73MQ%;obdk`LOAVdosX!jN~cqz4MI1NhhW*7(ECM)BVrv%E;o{`gN^0)1L2k8mDE(T{R?vhksbl*Vy6xRJVDSC+D4y(+VhodI7U`b&utpHyrYMXmA{NBzpw&W$$bP%#ccOh77e^uJCoxC6=K7L>)Kcm+r%=mS2$T$$spJ9BVJNSV;rJCmc0L`KKAAGD@Q(Ndv4U%2d@Ec!k+W)xwER!B(Z@BC4;hVv;7N97QDU4R(}?(72Rr-TiNDKv6;sK7{HaUmgkXr{pBPvJ@C5M7+q{a;z_b9^4=-GO>K{NMIBFWyuVb}rdc{Nei&a!g%{H7%gLy<nwkv)b8tuHlL1pQXyCE7-k%<!C<f{)p6Uur=hp3_c(gXPJf(iL^&K{M6MGv}%u87ySHQao0g&VHoyW>CJ)V2gL|k7;;@8U+Zx76`6&){I^b`&Y$%-b|*SlHJUp|ombJMuz*CW=t0qXjTg$6b6uL0Dx3-~<n%hAGyH%mwVKoO(fjbd*D)cMg8;~Ks!szP?|r*Gf=qg$!4jZk6*b(~}mqL_EyP-KyPcVi8z7$Q1V0a^6W7>4J$L;}3*X~s-ZjG~5J@PsEA>iisb<@_0e;%z5%61mtIRyhpW^g<enoH)Um>x7*^qih9`^;8tZ;8pLsJAvN55}gMpg|#ngSZy;49{W5FuPK38kDG;#;!TKe%JU~)N=W}w{}x!c=TNhdT7>?5LX%Yx`Yt;i&>^y4nR1ld5Kfp)ZuIoLhxy>}&W~Bi*#$jKPQza(HL0rkU=<552+JVc!{5NMcbVO~>;}dxlL`cr>kw`B5KGwThu0%@4Vsc}YNsF6)o_&zX1Zffoe*Moe7?g*yftH}jc=^Wh7Ww_-{{wGGXK5q;~A43?p!WX->zKN`-JN@5GQ_+14YU2B?3q4IwYBd#=xh)Kc2$Y-)<H<45M8@YUAstm>9xr26#LL0nxEPuj?lu>H5E5;hkB(cP?OPTPfndcmx4KnfU2iSnrk#@V0$o2Q+L<@-L1*gbEZ5bsp5-G+X_$pLouJBa^G@a+d%7ysl$PHzw>Gwle2Y?pmImMOq!Ub0cO@IL3FElyEVTfyfEKDjVqqLk5O$PynjHDh7(Y+klo24=82J9al(?5MnMq@JcKUFff8%0MeS}5|Arxhr<JYg?p%dU{T2Xo<YH4P?7aCQW_%6q=Cm(a)YkyRq3O~;5#n<@n)QOO07N3|72ZUdrrOi@O}p?LV9m(>Sh_1M62I|bRz#<g%3>5g-~<#m#-0bDl)LMq8nV5>ad$9Bcub%_bZsd5JojfDN`~QW@Je*hY4mK`qDs$q~c4SS{1^pfFm`tPKS(qN?&EaVy#o$=)UKy9R-0Y<`-Kh4enEU!y}kG;E8*T6?E-Apb}VZIyEsL^RuNsinBWS)gPy1tjKLK0z;sfDN+Cr>n)2+Bx5;(Vuomo4k{vkf|BO=#76_WneqoTr{bLMD!RnQR7H2iRyJbkD*uR+9XUNbC;N7F^wISbLk@L$k-PKG<7GLyCsZ6+ZGj8Cjv(*`3fQeTYXEdSV3p?;7}vMYrhG^X;{X}SsfP3wiUZ7D_Q@A08n;tedL5~~{BT$j%afRgi2R@_*~umTFv1<i0+AVl?FqI$0L_6`=-ybJgx8cg2$G7v3&Zw~Mw-Jp0wD7xySps2+FleF8;$>X-sqhXRVyp>MCVF~&{Ufm(s9#ypQD|HXu*u=zSSXPrrdhzp3{~}(1j);R64s#_PwIF+Zn`Zx%d#*PM!ZsjEIw)^llVRCM~(3AVy@6guj4*j0QJ$EMoRz5pwi05)Go^Prd%<A9gRZ<hZ7kwn$vAmZj6C87%sL*Nb~1EY|{N4~xa7mbWZ0EdMp3?E>n|k^zZ0#6;y|O_6yjjyIIXDJEJ}(G~^A5hCF08Vr(ZaUcm`c$^Zr;toU+779jD@ESqo_!dyIE-g<n*{h|}QDsJ0)uCLCf6H1yZ|no4ByE#tnaKE<0|84dQs5QcR&&^}KQBq2heT{jtjpVxY2_xBBjVOOt<FPpx0G6AT9e&ttPQhA{;iG>&TpoS)`YdKUX|9eK5-e5P4PanY^fMP<ilC&gh4x};MQg?VQB!L1GAIko<z8vbqSH*vj5fCc}G^K2jrZ+{jePRV=zt-&Zsnom^2~rig^1^e3X{Dm<iGud1Nqt$q`s!Q{0NaPy$|BgAhr>lTdLWeCO3<@n<X0ljy@TT=4=XrbZUp3uU{ksoPdLN;SIb;lOqvWtO4dMl{bXSPZeNV($EiM;C!>I-L_Q6=Nxiy%jkHV?UwEr(Kz8q}F)edWdRC;3o#5+tlH??2YnZUQYCks5vL5SB>q%TEybsziX_Jpx8nFb@j2qE{YA(*RaY5RIG!z;eezP5MP*qmzw7SG50;NSD0{!=u?9r*bi#-159BF%TW4?aj)xN`q~}(HwG$bhX8X`%3O~6Vq#6jUR?sBJ|LTYHNE+jF~3de;T*%mVPETRp<bj~elU<Tc=c{(creG_zBjQRYy&(!%Ox6c0vb~3msorB-DR+-06_n;Wl>dwORiv4n#K1<)_0spV9yv(P?p4dfDIv1-;<6-C`oqo|Dn0Y7R^@Ug4(l5`9fY2BtGfCTMIsq!<(&YuY(w<F<8!@kUMM+Cx$JV7v&^%`f@6nK5S}bb6f($<>nu_hIqIjs5e`MddSXe5mq>CHy*g&<|*>2_^zo)0JV@6W|-p+f|Ft)BZx(VYwod#Z<nO7wj3-_tI3ArXX{Raxp-HGG)5m)-i{`O3>enTeS+U%tylwtP;-MOKp-ya;|e9=<CQVN`6{vjoELL^H5ocB8-<%bql=s`eBs|TrT>&ZHxx6saw^IcZhP8ngMl7IibIWH)0#31u{f#XNyAKgu+ZzI)1hghHP1%%y(-UJkpb?QyK$U^nMnLJaV^qLuH!Ddj++b~48!xKK@C?9iu}m?q!=mJk=ND)N=$^bu|qYD9CDQ|jVxrD8~{&o!!DX+K}iIi7*7h^LD597YE<Pv_{%l(QhNl_cl0D{)6T6Ufqa2qM`<gGZ&ePku)J~ucOG9D6<iK$heofl1Gd}lsUQ0-Mi^-^1#D~O6q{<4Y#=JKrAn}?0*2joNKG|F5iH%4KRMvT28>;f|0gpcast7*q;I7XInfn+irl(u)%6mM$i1hyg_4kG`*lkYqe)guC)w!))sB6kt-kqQ0@G&Y$HTJZ8(PS%5_Z-Zq_VB}4ql9JxWrx$K$3WUTOcd_#v7Hnm3BAQOQGpuJsH8>qqna#kl|n+dgLx8-7u=i-hY0KU35$`3EsESDZn4Lah>H(l%WXw#sgu?6>#3KH~hf_EI=oSefKtNyrJ(8jTX&eI1-VtSTj$V*|Gsl1Y0S<$y8rI$R#qxkzWKP1T4@4Oy6m!0T*#++j~@^1o!6KIE}Q0!xzd?#y#O|^ZU1dTVw)X5-8Q2Cr7$|3SfA{)?RFiOOTkJCz$HtSs2EXsdJiMxZqZck6c8chpwr}yccuKQufoWrT_>5R7DEl7~3l|C<A%nOm|u!I5x?w0QLPed2PRUL<gamaqb@~Io(Bx?S2MbU3Cb84|%o5csc2=uv9}*%Np!+X@ZtPDuSur^bQeBz55q{a9%>|ZDF>5@Bv<jo6fRjp5kRea5PQw<%f-l-ji+R7{xBh`Q(RYGzt%}0})z+7T0CR_Zs^FapLNfv}G5~;>Qh0C@n%<vC1@o!aC|5<_2~k><-gcfRe;|Fp}4&kA-;|Ickm#c4(0PxK7!eLn|7_M@H9?<VRJ4G$p}W4sk||BcXp~rH9od`}5ij81U>6q7Y;!Gy(I6$5immPDj%Y8<_AeJQZx>*pUNH#{d0r<k!cuwEBE-OreN6CxgI4oVq)xunkygQDoY(AM8G?_yTrh`V0;l5%Pzl_2-=!80mu>2W29CX2gWfGjkXn<)*OUu27FxwK7AD@`NFw(?4t5a)FJJ8I`!70ma*fuh?H`OimbrxXc7<gDqxqL{`rTl3^tNCzEbRH-f34wq6Hwt^fPRGi|(<UA9GC3M1eaL)Mc!?2wRw^OU+Zq(4p4QHn;E%1i%RVo<{6q&qn|dqBe2F^hEo&W1J22xN;UYikn^C3{0u?_N_zV#R(Toq#bEi^D=aAg}n(&q7KQN<CnMtsla20a6Xc*~H^-V8aS6sp9y&T#dOFDRXW)Az(Iue-q{KC~s>#W2D}MmoSEfpq2C;Jlrv5-bD-6zJ*f{KxZAdf5jcrpGkI!<2Sx$+evBF4S<?SGdLLt5rAAi+`vnx3OjBoh0l1TdQTRI4<Ded3xSf7eF;+<hAsaG)$o78M5hf)SwO2gau92rpRi#){b3tEZD&%uPz2IskL76iE>JhZxM7<#-69oPL%W>~SMiZ^?G{%Hm_L^OaxS<)8&)u_!E_?g$=7%+g;zjZsqusuWMhaY(PIiia~K|>yQ_uELo?1O@kmjbLdKQ1SL#H7iJS}y?BGFXrr_UR1v@!NPfr~*CNoudTUndg*VlsX94nkgIZ`0xTnPl{<`WluZg7O9_-27kBk-J$+Jew~lqvj7@iZGdlT@^NL>23a#$;EZ*F5_doGp;TsH$xdl+@_?y6Nc9#9#Cn0_09ehRqXX-Lov)g?TSO!3q|FAO|J<oA^o*v~0QWCt|LALn#c49wYx@RTcCRf*3E!=q+*8<QZ|WhOoI})u1};^7>`Br>8V4|Ly`HNVNwB@3P?e5%$mnGN}h$Gdk5cNH;yG?Ive4&1|ODQ?oU_za%SFNPY;X%-vOI?X8wbJ!H4qqwa@yAOsjg%;KfArmJ6*to-ByE*A}I1?aXDR&Q68tIrw^CJ&5O2?EYT>Ds0OTXpEO2VdB2Z_U1xs`RNN+(7ig4N<b@N_!wzTYmHu>GeaG!Q;~_<)>K;SrJ2W!KX2%SCdB`3hFU5noq!pvtRkPM`N(xbsKxGzB2tLyC%zC<~BQ_G#+w~19om^M?|d6Hs(JsW($5TScyTeg^<@Gkp^&c{EnlW-2iV^K$*?;$0vNByhUyctKBoSxael!D(Dt2dsJCsgrQi22qAaqXRM3W#c~;Ukqzb~^eQ2?xpkXb$%R2{f9A?myqy^eIT4^zwiUB&LvzmfJqeEYSMLR9-j!kHb01oYg_dpsG_KD`g4&5#*NkP705Opf<PlVcx<k#|ga4^|O>QjJz%M~LHcnkBp!v|rSr#)IF_fu+m+{Y;Db3KOS?yhAhGG-&p>S0BA}5I4Qv+4sQsRyozEM&c9nan3q2@mB6e!{Ce(*rc9A~Zg5c!6av9mODSCtJT(@Nt)1LSd9;>vxxO#iAOR<(-uQ$qyvR~VY3A&COqh>m9cQLilJt;${e)F7R=iT)ldVEuT7qb_~rO#Wo7ICL3}rofyOh+7p`0EVwXPz2Alv_}pC=%60XF^K0Q3mdici$u*7k<mzTCjrkZ%5J9M-6-*~REqX~5nvoNBYRMVvh7^5q;Q#%o2+-<;npwEZC;Cc<^k=FF|0i@Oq|q#(3aD%$Hrq{zukiHzMW8(uClNun6`=gCc6A8v9)J(8{CE%F@AsAu6N=!8RHA>0JX7pU8xt3Hgs|V)Bo%bb-9hwsO@4mAfZQtR@n+P=EWkZ!OTiT`)d!OqH_3@sI<fP;iH6%{afkrv5)u7$F47AmF@nN%t9?(&F?2omz#k6i<t$}c-tAFJcV^T%e|TvJnNw5^*X|DFiNpgk?QkeC*vv%wwZHF7j4=gg~T2zri8h=Gie{hw;qcv1K{)ooMfV8q?QjZfdvrN9t={EGkd80?9};-Hvl7QxH=Ym{;}FvsI+Rh{p#zjdNii}4u^;nyZk~|H*6glIoO&J5ioAh*EW9QG-3)D!WGeahE((22qP;*m8wLnc|XFGtPd#8OG@%gPQ(JOS1FMEF&BbUuq=sQ!gsP_8i9bO_;B;of+=EFq$Sm_D9pDLxQWKf{d6>cR&oR_P?UUPMnB=oK7(*AUYrNL1^08U^E7k&#n1+hk_)-2CWAP|0=Db1*Nri*L(Hu)SDVwsR+SG`;7D)c{L4t)B-$C=daWp6v3~p}DwBEy*{cDHgHG`Uuok|Bvxg{*)z+h92B|zzc;}}{qqI*e5}5*4iC%MdFZIUBm=AV(IQc1c+}#|TB%`t{pud1**g+&sRkp0TZOk4gj-Pl(2|Uc7K_qzZv(AV)r>}<y5;kM&v}BnZ3d;#7aOf+O9syO>=L_V>0SdDGA1tscO&hRF#fj(&_vkdvO2PZK^yzHTT_Z@lyDK6JHmakrEBBQCl+OK>-~#ml*#QCqZM^~po%!I8r{2z8m|GU#If}k9U;i!rXxXrEQ)T)dW6I#ZNQX>}3ylp6#(O7xy!oso-Fxr+LI3yB!6&jvrY;M_n3}+IIdff?^wuHQrO*<$RoyI`Wn;p?08sITg8|qxW`mXVBxGXrg*90N96G(36$}Xr52cPT@@u#(pL~(m?ZWqd@aaAWUF_#_e|KRw!+#IHe%RLI?z@wcd*5)|9qz`Ka#>2~&pjz4Lrb^vn?@%iOn3$te+T%(elj|CybntGA0NAq&$WCQqk{L-G;|U^_zKQNcQ2*;f^!es4}kGWcPBl*iw?^7uS3M@jLZ%Uo)^rcLv<33D2w9oN~ct&z=Xu4qC`nBnyX2oeE~sy7FY+PHHyjw#X}=BO))l-P7MGTZkxqAejkSE0%?RgAM0|lnlWWc(t%*6lSN%))?%Z{)*OjA=%_WB#XOx6^;l|oLeyeS5@9JT+U#6B8%mlg2UeMKYcNT(0i#0Gq#<eoxR}#JbA8Kj#cfXPeb186$n;=xj80R9H0Ou{M76pu78a!0F)^lR!tem_h%P7$swej?9FtOkd`S6>!BjwuMb#Q61|IfWQS(834a(alCc~CnrZLn90b%MzS}y^)AX_j#Gam|d&H2DTsvi>wM4js*d7Cz<jtbsPFelRIno2rQQPN@3nHiD_ohF@*kVV0fBkcDNrE>xriiv%18M=KdW5Wvfy6u0?LHIEtLqbzw*(+Ui(&h72IPjq0I1Z5^cs*e`Do8LexM{P_zYrBPLxCxF0(-+G@`_FX70yUoC8E*>Tp3Ix0Hq~%fmlis5)TX#43pD<+DM`sj3fY+L6u~5*zexTeixm5b}v2%`SJ7f*DyvIp>(&;?+*4u`F<t4gz+CPzbN^keC}Rz?{^Bln`7SRX8-rm|MBDXZSSGM9-H&~ySV?JpFhd`cwawug%LV*625o%-In{EgDuMDe@-%t@U`d-x^oe-$Nshsr8eB}-nj0&93ww(5V;#v-pFv3-P>MN!jH?(+iMS+XsO?~SrXS>4iXJ>g2G|bz?B8_W@ctOl-;hVj7RK-)cjx*Gu`gSj7iFs&I^u^5YPxlw(7Udezru*#m|h}NQsz{#xMt&bUG*|4aG3mF1Q*6m=k-hqYQN!dF*T}LL!l<$w0Tu?e7QOKljKCF_B^5z=DB>jD9gbKacPITf*+=P^$NHab-VL7hg-q??o6F>}SNmrVOgSfT)MSU;ySUPfF>18Fj^UmwiN)H-?QV+tB!Cmj;b6X|sjtNHrat%#D|~EGtyelWF8IxyF-ZVUtL-Dw-E{e7RiLbina(J3~GbQ`MxQ;?hJqQQD<UFN!2G!7N;>V9+#?rHQU9qVx`^_#Ot7HWUL0oJ<CVgq=bR-T1+Q>47rx&@`Aj6C4{#Z*yQwE4$OXY#JgRkdPL=0fb^hu?;vRAe@72Xe^6$##3oju2qB6rp1(rQ4pj9@e{aD;E2fKzy+;y%>Urt=d%ywK+gSne~iuR5we@zFNEK``FH=CVY3Fp=bleTvSUzm>+#)L(t7T_p)Y8>nfYBi4TtmoVK=<7-6bS^EK6GaA-34_+<tWIewm-fdqb>_i0t|kJjwDCeWSnp2l!I+@Q`8Xxkl3upKIo~;Bn^+o1K$Tc^e9~biMAKH}2p1=h$havqs~3LozyoBzGEy{=J?2*SrV0mJj~{_FG7ZtI>R%<;@&@qjNZ%1<t~5w?9l!ocqVlc0ls&>y3yGJ0W3`kdW9&P;_|zePReYjO_R^Waf`=FK-6K=7C`W<vC}9!k)lMbOg(N>o7rix3HRt&4ywC0f~r+hm9s;<Dij95V6rb9H6WNg@OVNClT)PVB_$%Jt7;B=XyjWDAX&KY3L|ug3wTv%G_>~0s>utb|%oD4!V<qqZ@sQsaaScFu_@1%p3+}JT!a)A0HnUcA+d&`+%5*MMZ^jnn)XAP9p&v8w^6g2LmYp%?s46F+C%O(P)xJqBc@ey%64;7Mq+m*Df2<*t(lr-ooiqZ)#Z;>z&|EnVlUN7qPKrS=MX%mV;CV<HFmbJae&H6N%h+wy}@L(w_>D6=1-Dm0c$B!b+E_L<3ns5mRY7Haw)+sSvnC+#NIyR_PF-T%`t}lLnv!lYtvgRnI)}@WrHr<kK6VfQgBkl$2-*Nh9%8CPeO+qxv=}+xy!p_WRp$9!qs(taYR6%J)H8F6}K7Vw5^iit^s3lBb(jQ)OW)=_pKVcdn{}7->S`;}O!JqO7gzAM!k?hK@Kf(|~qJC54xkPcf#V-7FXOs7czGuG<Ccj?~OJ*=B~CW}8=R-B^M$9I_9|Or{od-YeCC=SV`g*7xjSbLVCIV+pz2UwV`rK^TaL!bnG!3pYkID-dV1A}L83TkHn4(L{5Oh%hcf2ih~e$UC)`luy+1m>wRK$f4!PItxnFF`jikO7WsTcVp*o%DN{{-6t2J?oO2uf67>7zHn7BeN{-OTTii>Ic;8U9FuvKxl~{}mRHWGy0%nLl`!|wvaHocxHPkn)<m%^Wmy)5F;`{GHDy82Z<PqkatxnaI+>Vhg;gjh8ya>^CFQ9RCS^_-+N`7jl#8e|HcQST0s;jj17a8;9ubH{B6&2;qAZPm<N}Kk$WUXH04WxcLP~~XG{cAj3JeU$3=D<|2uwQg$U<OjolcSmA~XdwfiHuE(3bKFoOf<9C@~Ao*y`t{j24!qmk7+Pm_w0r!^Q)pAi2*0?F}ig<Q?5ytO506Te4t-1)G*AK&R(%T~XO_?l9h_lCyxdiXu<Lr0;7-jwlp459E?1eiI;C93UVtKR@&L+g}J2o=aJHnmvVIw_QH&n)YJmnltT0WFDV*ft??w>8SQBO4Cy_^bt%K`E6Py$UJc8Q()Noke0=R(gwVb9ORNVgI;T;opChLRTY|R*mkhdW!RWzH8KJmr|17ZEl&h&Q=&48V!+FpF6cZd;+&ZLs}aSlWNJ^7EjWdQIwgC=vpVEGvCIU_Wb1|v_uSYZ><lrn9Z5dsx3_Z-nTS?quf+GaXT#>(^H1Ik1{P$K6-M43R+JN$POl;Yac~=u_`Am9lWG)^GqmF_FLC^-Ai!*<cgbUE2tDdYb&zu+2rQ5>{Qt%`-(l=4I9#pAR}%+B*9^Xj-BXToVRI&g!aCk+oaC83O@uVR#nvM}WxPCuztQ;k>=`Ff!g7qgliNB6R?KCTh9`khNWn<oCQ%xi!GYo^D+dj3FHY%=Ld>eS^tSVe(H4X-6>NJy)lGxxs&ihL;>(6D$j7*T2>lAtPABY5qz)c|biiP8QcssjS2=>4$_O!SZ)3CscuYH(eox|5NkJmPsWN{&$uH>5XT~c$KHTgI%PDriNRimY(S(kwXADMs^cX)UwH=aA29jo!-Y+le#k%#+CfTqn$#(y!!Mdm(UnZD9xjO-X@R>#*-ZhH<)Nm6zX`;gmwYtDloX?86HY%QZOUg)htq=0g5!9@FZg59ja(<9&DlFmb&EDANE)804TT@~NXR37dmtO13_t~vX#Rt0w0)$8#I;i$knM_n^6Mo)0#<ggl;~<~AWG_omy()mhP~LxNzlf5-oO1J=*|bHM3bv$ot3i=Rcs0Q%Q7FHic$c4UY~DQ|puds`N^FtgpuKXmn=KqZK#vrpk@G=Jwcqyb<wYY*e~rL3|F~+iPsI7<G22?JJcesJqRb^Hj)eU+%URBnwq9uvX+NpL9j5msf#6ROm>o18GHKFt6^{;Al}v?o%dedxm(KjxvwbVMq4DKDfs)!GWsY3GRpAVWk<oh&c{A<zK%Fqc5YvpnAPGxw_BhvOAqb0rr=;cF^aW0tMp*}IWKGd)&$fBK;uVe-g(uq=PztPWmR54EzRp6fj4s;}K9%BA7H%>SBa8BBNzU}-!vocYrlUr!RsrOkXA@-?tCyfJei}DTXhqx-kqfX74XOKVq!G;`{{rw)ED><qImJ64#QlgLZI{XU)@D6C{nY3hFb0K>7+M;%Cvp+fozDArnc&G&*=Hb-Q8}PTU+D6T%V=L;2xLyUcL2ted?CeClnBunni5jAD4!+3AUab9rO{9N4Pgoogi+v94oIKGuJVl0P+HX8tVn`;qYIKWkVFSW^%UteIuSBfutypp9v%rOsvDHTmQeCc;7TS0k4GT1g4zPE;|Xd-=w|#MuFX2&OxntNU0l;n_M2VGJ1l}=C$^O^1ZV`LtdA`m3oF~qGf~+i3ChvuIUvepgCn|27Veq^4-!2px!_6WlO=Rw@G59<k;(t7IGz?i%8*W^`2U%%#{Ws$*AgU(&#jjd?N1I*i{5`mGLO>r9J2K0ITjbu*<0USYOrl{UGSR3p~R@kCs5yg!3a7oF$hi=NYgGfZ(c-+hrOdO3UM(j7!B4(*cXtXT5cuXLPu;P23W?41U0iLl~MLZEVXJrAT_*VDZzPq4aNN+N#{6<TBB3g0&e|<VD%GO<N~>@0qi>|5D#oMajB=Xg{1;Ki~f$jbag7op@jmiQ+-GjrTPpE3HX+WROGoH6{bPRIsAHmU7+F>t}vn+Kf212nPH@&AXkqWV0BzpNg_%pa)SY8@a<Dz-UzMVm%*IUks}ocaRE)SDgg^119NVJZFM{K3)dBlf0!=E83>a~*L+!smOc}t!(MTzF*qQhk~2gR(P<-TQRSL#jv>v1x?)5-&T5UnG!YPsVY$ju9lC6DrO7;LoauDL%7l<TLS}8rnNYbn<}Emg*6H5_*f=h{$kx2hP=c1#a~R|_0FL7hEGALa+j?;6D47YUpwSrX-;s}M$@?gQT9qothsl`}d{Xvp-M90#Qw-j)6oUloRwiU1<qgp>lv2#iSyr$sYlD8etUTv6>I~R_s@v23;)mZ&lE6Eu4#+}<3E8}I=pbX}l`?L%3}LkBsH~5}L}3|pP36j|*{Kc}Lz8elmPo%ZEvv4@EiG&M5hq^=)dWu|g@$;?2#&SqO_8YCtDxh2<hopGf}X0cF!UO@^U9%Fl<c{HZzky%iz3jIiGRSnzC)hH1R<5gX&27Qy{AgL1Wjj?*z*tJZlXwtHFv=~Nqk@10W<F~91+O6H!Z^woAHhPDn7)*)xXgc3tOE)=%Yzr)2KFs`rt!lmFnDuNTOq%DjVN=oB%R4zMVy<n@Va%uA-WFsJVjJFitbTiEKcP@cXPvDbiX##WrV%I&<B0KaOOia92X3woy?r;WBvg5I;DZJ$nFQeeLeE^jquP4sf?iUAC9sz3M7Co;#H)>Cv1{;jDI0Ud~%2p&nNTTT+)=H9QGfGb*k?b&!uzGgY8ZU12xfEQG1TUPPrZZUkL?>h08$5vjJRvhpoINr4r;n*_Ppk7w6mg(9j>Gr=L)cN6VcR%srHgX*+d>blvw^++<9>5TEkDz+I@;(w>4`)(KCOr%C4ed_>aW(vguO|>)Jl(|a;h%@HwRUxSn%B(57LGjtd^f`<NE#r?7-U)nR!_HBX`%;A=0E6D9mlX>#$~<&>L#~C#<@_k|iBW=If~-a1o|-BxHE>rNa2=NWSm(0bfWud7`7POQ#^w8V)OwbN$zKA9+io+DJI&6x$BGhzzC%7}FYYR8s^tv)EQp^Vm0AFeuIKj8nPrEgiCkAVi_yDxL89rM^txS2G^5W)cnv{UUqHG6Nu_tY;@RQk0U31z3_xoy1z0NjKq12DnBg7FGWtLu%m>)GrF<O;{}NCKO1N}GV@dq;<AMex=9XK)5wXwF?K0>n;hID6;mmww_=oo+qO6s253O*BR$!$?YQX?)fG`}mR?ldOlzUF?cxu7(Z?3S|+!F<*4j(-}(4czwI0d}Xh}Gh9%z_g9H+vn;VK>F9Qk6`B%MrQjzd;mSwQsez>PM8^$8`;`k&ypU!T2i=%h3^Iz_fpO5iiC9mj4U|Di0HnIZhs6o9W9m3855C$?o#C{yL4HO*NySuH3r<u>};vIe?j0oI4!eB2swnD*AEeHqj?&1t^jJ1iw(=h=KQ)aXT-01U&q@Y8O^bD8!Kr2gE4bRJYo>FY_$a2Q`b=o?Q-=Q?|rrt{40=`kV@Va=!kQqolF<%-Hh!Q~Ob=W6;!%(iyYJESh6_mAz&#umO-q=EeUW;pDq)Wges8IDn&;OFT@<G&8!5qRmEwo3{U2t!iNbP9P4$tQ(CvGJVNroDjlks_P7bZ7}wlvqJ>;rqka^*h~E<ZTd}tm$`0lM|>nCl&e*d4Pb;_k#dpVn6Cx#oJZBWw3K`67S#?SfH!U+puV$ar&PfJb4q2*6j!hdt?;kLK~%qs3jP;u(*e$s#?rQ&l3st1uGM=mF~{fuyKR}HQSL{t5+cZ^77lQm_i7GST7~^r_TBThZv0agCH6{`*Uf{;^Ptm@`B?tuD+b;uh7U^oA@;N}K2M1QD@$*UxkAdoI>a573cG1mM6wHL-ddBa3k+tX=4}*__!P{GDM2curda)o^qKU2I>SmDnRvS?)LKNkrSg=Z*nONSj*QLxv<S3JtD2)rK!H=0bfvyb`M(+hzdf&ih^+MpSoU$~R&1r|p2{2ohdi>=;hCz4fH;b%Tr?=%Ppk_QGb9E-C~Bw14KfFyu68mwdBo6=5?6_Jd92qmIZ?418E~2M`YUCRLNca(|Gr*?6~qNA6@sJQ^PH?OE`*MoG$0gd;G(ib0Z-~;Au46$?z!b`Gm&Y9`8Ij%?Ll>C6wl!>V2Y7aACd-~W$g(IR@N3O^MuIEX-u?UfuUw8{O6jDmD0UK<jGNP`?+L<in_afy)9^aw9-UIfs&2^3=WlGo92Lz&=CKt{SG@T@+!JK{svwQ0}&E2icy@u|8=eb7|zM(@a8WgTkI;{gf5S5;HlKMy9018W93h?y$_YZ#U@<!pYT0+rK8YPAtLAnApxc6ZA(A%;=pt8TH3Et2hsUwkYa~-`4OpdXgF%a)NJbcLgnJX)x_b<2uBV?tUvLO=wtF7O=!3JkUIRL9xU-C)1<gcM6H&g>np~vsb_jh9aI$nUy7fac?65N51vBkpE@`hz>TnTUr1{9M!r(h>RI?o-StyXE9uwq*4<5);7q!{N0G#BC@P|eIdI6uaGQxt_Ni7Xh6>*Gi3izz{58JlbLj&3?>B^kC5Bqkbu`N6?jJa0x;Xd<X+=<$KVEbs+y`NXd#Lz?EDjfBW!)vkx5FD%O=}hU7!%eXC@xLfi|B&&vOE@^x~(cTapMZZfhK4g@YCzQ6b|DWG4zlRFbQi8ypQGW3nGx_l$1iCFNr4V{)NySgM70rmOruX8(SLzvDZtW!k@wO+70{9-C?0<P-7(~x!3i(-#z!_d|hUR$Hl}b9hrRrLS`p^{|8h)x!+C&3_{|kS(^N=fYI~OFub<G!Yy((%mdT?<}9_<wbb$X82l-dfj){n0jHtZoiWm%2Wd%_{(^wv@v?DF##gLuX<P{!kxNLNEjiD{PU(uwHWMMEnLd>mHWR@igmrgTPXw-~lIy$(ZF-0mQ4=d3N{TSu_resok%g9Tl^eH$V0v4U=O3x~pIAG~ykO3!10Jm&w!zon*CylNdkrm;0wXr~(yYUpVSY0GxO;7%ozP`%@_3B&t#<r1E=T9U8ELgk5hZcQxOS^ZsxV(M{RNNP!{$7Y!Me#u9;iLK&dyvM&7;g6EY3-ujlm-cB19Ckg1KlaGNYZ30zx(_ejygvt$HkEeeP;C7yG#i{E;yhX{xq3qrN57-SpAB7D#t$)O8O3I2;4t$bf@te_+@<>%0(0PonaQ2nS%77d6vZ47fh+8Z=n2l~vM;cvL%Hf{~!~ssMD<nQ4r!JzOkPEw<;sD`(O>*gr*-N{gXA$N(gOkF(cAP`VEH@+}dA>Gbt}?cLBBp<wPl4dk6e^ri>Y8s$DTj&iX=ZM24hcA_K~l9`<&L>5na(gC-v|BQh0zq8W~nelu`JFhxj(m7@Dt3kI>`z`)`IenQ66iC8;dH6E2NY7t2@ph2Bq?wX40%4r;qhMxYp(BEV=4K^=zuC9->8+1Lq4f8=YJ)>(_G=8073aP7ytgEGZMFlZV?)!Cc6EBv;0mS&){7pg^^PKOs*+T62B3_KOd~ox%&#B<d|lij{0Qq*-!P{=ueMH0L4@iHu#+nFcwTy3=Aw|#7k5zZHb5nY3@fo<MJr(v(Z~#tltKdz61kE}eFUKTe4Kw)nr5!%X9jFW9-ahYIM9A+rYsyqj&hRX<`?E%mrqD9^+z@g9^HW*EzA%$q||tHMv+d`@2Jwtv`XG8Kzol6DE;Q!T9$K}Op8JQ#<c_vN@FMaF}yyE@Pf92i)WU(OyTt@oYO2_XlldU@>r(YeV3c+i82<U^hnSg`lAQ0Z?IvJ!21IM>5Md=Zd2f9jNQs-A8k$OpyHg!QPq{GCJR~}wO06k737EO0LAT%JW)2dJoA<eHQOwkL5o%0SP$T|HL?vt=B#f*)q}4Fg%lm;p6}z;Kz4+<r*jq)@dsZpO=5kd$NsTNhoolnAQvyc?GirqUg+8A{s`ts=v@pCFWE<jQ)OxKZFrzfXeFsk!xudwy%xAb5A>+?JboEJ6dghjyZH@xV5*qnSXMi1I=kMy^}|RN;7s16NH0&v;QgVaehD#R58E?sEpq91^wMqT<K5BG)3!jb@Doc-?&YWt@Eav8=g>NQRgM49(JPFsEtw?!aN`v>1EZE6?u>8DUwzQT7R}d;nOw<ZEZwnJMn_FWc;&SD2+xt85SMmKmAOfW|Ay&rQrgKE@+l60S6s8gxqeT`?G0q}kqtS6&-*#AA&s2d>u7<LqE8ntB*BY|;XgEF{Leg!Lw2Sd=f~3LJ3#%~Z`FIuvam}~6>F}ou4{5;eArD1RrFP)it;u=`tI_4x|lD4jM@5iJp6;jxpZM38G$JqgjTB`PtT4AdO3`g<CB|31P+@_RJbglud=Pnw@wf7W5x`4qB^qli9s9+?_ZZGD8@*jP9RVBOpu?l7}wzaSRR6ImGSrxWM!f~#ONL}1<wJ!{4t~i48U5AAwWS<K7(!#>Mz}Ww){A%YiYx-#cKJJQzv{{`?_IUVv1n)>A6vJNsFcAXjSzkoa?7#h6IOW{=YuzzuTx3GFq?fbNr;wTA?>L6^VV!3m!=OfQ8i?$Bw{r-(|`N9)~@?Y#i29cE_!Iv81dDEP6M^pF|j$^mUN!*$UE2LGvy4tYseO>wE(l)(rM0Gm0VYp~!+({H?U=M9@8ze6oBgQ?JMi&Q*zK%UW^%f8vnnu1Bz5Je0&N!{hFTyZ_O62GtqZApn~!y#S+rQe&&EfV3sPun-yA5H`aUkKjsaaw!DW{obJEKau*F&}1>t6G08d>y1)A=g7*6H#9{MV9``ZILzs*Iz)#tL!ii?5ctl|H%^oNW)wbQ{hzU<t@sWivudyxt)qQ1qLDo#9K<88QSk>QiX56YfQtSPBgqO8mo<MI_`FKkQqoMrIfi#(Cv-tH>z*yefU?8&muvX<SbK`{_S!Fucg)xlTP>0*$wx`-=4d<YbhmL^m}BCxbJ5#4dlvF7s>h(#eE|+{O(Z5Z9CUyEr7N6HbOO+2@T5k5EJ8Ssg%vs$4&pq0XptcUDMRC*Lordn0|#AjC?IzN*k{+`Y%n^*f*A?wx2qjhhnQ&L$bsvdU|LuD31gKcs($8}ZKN9CO2cS}&U#*FzS?_s1Yr;&dC;_hoWNNa*)7vptK>z~aPyrHzW}j5kMD7nMYh=dM^tP`-mwAJ$SQjuJh&n3u#S(gVBEl4?g^uza*3WOLEb4=`cx9@f&K`)kCfxw)!Dw8S{2spRvBTdCiwZB3x`T%HgfLC8IQg`zk=(|df57P(B?dRhe#$~dWro!8+8^QhZ;`Z!%)zIDftys2AE$l-q_HS1$~K~X{Kk_4E<<6P(=@{c-%<J1hhnulDi{}5g7(q#~+eqEI#$Q)JpkZw=vVYc=}2HLj=9f#yOHG7|C<H-Bwf@Btt+*JHdTeWwC8izq2<&R+<v?I>Qcb4$Jk+_~sMPgG02@gLV65AE?3&YYc1BkqjG}s+kZ0b2+*tpw~?sb*IE8e^EXy+59{%%1c6oRW}BK-^9kCRd;-M&WL-VK!3;SUyKIJ7onV^65+5+!I_(+L#KlC(+olxOirn|y0Kj)IYCJv=7-Tllknp_-i=09;<ku)@{K&DCPumg^Rw*j{gu4AB;G5Gjd=VKdX+WAxUBs$Dl`yzLE9NnDYoZ+?RvY_077K)3<7o3PyWereCfhWPQ(c#y4dA5f8I(%Bv0#Y$`SXvYu?N&_hBZ6v`G!PQ>T6?10+75)o-kx-q<c<x`>Ev`(-k&1ATYMp~~}EKb?zB;DsqmV-pJYq!Jq^Y~In1g1cCZ!Hm2yMGiE;$LhcoYVG=fC*~oa`3JE%Q3H(mER*Yj(ILXsOF=RsRpHGzZ-{>k6yEUQs@^~mX4cPPWoxkq49CshuEAMJhDadqLa~Ze<KvplEA^W4Lvq?^l^!>YNT5hr#g@*lc<!@!bp7rm!70GV{xR8b$r)iE)7X8X+$L;anwM)<m&P^pwT&7GDPs&#9-Y{pS!~LvIl><B%tjEwMhwN_;H?v|vTo*w0!Wa6?Pw?q5caH;o+~QY=4<Y&1Lxm%@cWe1@|##a>M)xCOXg9=3Z2?=xsN!W$0|QjD?35V0{3yL=CV^pwT5DJo%>IgFTM2Rr|SG&O2X8%>A<dEm94hkFEyp!>09;Au3OTKcV=LF<o2_0oyojb<~Z=nJt@3%EMQ*GHu`VF6IqAB*~fyZ8V4caibc)AQsXQ&av=^EZK`fDYC*mMgTF<S7@z`k$ytDi1&UHvkvoH&L9=77VwS!x+Z~I>?rYnqqikq3+etVr@K+bo+6(pqSGA625~f+4f3+isbc3(m{^UzNtEfi9Tc%T!9RvF5-e-t|DdZIQm<mlRpGAe-)k>y4m8iCY3*#rgy?@(p#Ds6l;<>H?*8iT1wNs+rhjG1;`&V6VWBtR8H_F^9c#OlVkT_2PZF>tQMw-aPNAmFL(@#wFe<l}Fm&i%DZQvH+Z9~N2eOU<=6%Eq9@pUPk^(PQmMj5DG3Hn_FITn$fp=@yxkGAg|AvsBpSN0>PwOtwFmgFj<zDqMoFc9A@c3+4N^W<zu&=-Fklq$Or?jHq4BC!(wZ`lFcMg`ybtBD#e3azoz^|~@(capIqDW%UfL0q5%Q|_@;lbBQfn-Igk1#7)lZFn;dv`khPd#BXEFnyjfJk?49t<Ic;V&*=m<K6?io-9&m(Z3-v$eRWr1RZx2QQBGZL%vVX()}-Z{A?ZJGBbJ#h9^&2uQyH{gil2oS%$l4?Z6aidT7~|5@2{RFj#F>sGx37Bc09o_vTTG{V?2(ruEB2q6j@ur=NkU`A8~#$g#`qq0^00t%2)<7%ZhB0V$*)qszOCy#Aa|-#1Y#f&?^Gp~SPH#Xcsms!#$#x{F1M&F~>dqLV{oR$n%~eMKO3&s(&4Cq0?bnEU1{fOTWO@4V%<!V&21=3JbI;s{KbLX|wh;<aE+N2^Z|z4`Yzpu$4pu@kVmmuGD=tH(mda_LlJ{65QLJ*li*2r_F!PJcAT=R}qUBj-!o{eD@oZSuke$E~>lKf+5KblV2Y=Ti!#SPajd_h_-mB+$e`01m{&Ihq(ig#puMi0r|`a8Tl>s`sFFguyb1ZCsBy2trgNBmkg<D8Rj0ZPkwU+djjh%t*0!x)bN_osR{(bFH!SA&;`)=f5h1k$8l<01s8yNQ}Od#8UCOPn5`(n34Ig%tX|Tppx>ALm@Ks2adZJeYaQ4Z#@5zxXWXcB$B><-d5Q0S4Kk)rYQL*E5>@deLNf!P|XM+xDJ|T&#7?lNCHV<$!v0>4qM}7nuzH<C@Yj6e7oINnpRV5lq{k6OSY24o#_Sj0^EG>zaef7RB`3Yrp4S8c@I2~-`M$i#dZunl(v`{M8+E$9nWUYo4kJKz<}1z<_hUP9@}Zt@d>4zxARW5fa<xmwh6Bms%$Fb<5_nGpa{~s09xls2O8-(F7b;XTkggg)gM<=po=G$Oj^>iE*(13MxiqzVmm~x7;z%JMfb?Y!`-+s<}kqst6@O|38k!Y8JW<n^a}*{cdQ8JvshR9FCU&oR9|2?iq0~Nwk;I~Y~1lXWzrId1S=wV@Xb~$9_gnV0V@$$rCyTPXyah0^u2DLdn`pa=A6yjkAxG5%f=(mN6kZv#AX)C2g1voLy5Te4Kz@`dgixvI{+2hub%Xosf!8Rz#yn?k5WT(#Ze%-z35N)cb65b(+~L22iD{Gur;kK048<9&BxtvMOk|oeqm@Z*ItNx($0S`?y{#T)V7dS(9>JaW0hi~s4&Gc-_=IG!r2>;DL{m#f~@2_!VMcqWZIHJ6x<5GKO<4j<#;qvLUJc6!x*8m%H|A;tZDj%6@?0BMTnFtphfy1bqGA5(%w{>LByr@F9r2%4+4!H>BcjtJ&m*q4jE^n1vguz6uw&W@vGt1jd(-3Y@CeNn6@%X6D!DddaT;jKDxnj<_ESJg9H~wlgt4tL?4wGFhQc7)S+#_RqZl;g?IxrfJfaH@ucGx7Vs))_MdYd$Kv5ivp~L}Fwh-T^baMCQZ7xLx#V)<zIbpgCz0v}Qe8go_uLG!+5;-bqz!@I=&!%UgI#)2)1)560|j&2H4l-*eJ+H~H{&P92r7P_7f^KVEhE?cTngdXU>%^)X^$D25yNa!DrAQmPOA^IMAho)O4ct9PuF}lNL^yQr3_xgH~~fs<~=UVOc5Ka7;g)H+5q9IeTvonq4lrtSbc4mhQIAUH)1CEaN!-6Wh?sT_3|bVbBI6|vYqe%nWUTPt?Vrc(jjg6HZLWR!A$Tio8mE<P~dc95y0DS$>z_+#{pqwQvfK857QD-+{n&~!GevdnWI$}Ed$_>-nMD6I2g~9-TUB^2}$|HlJ-#`{$Dka^8&X}QQT=2%7R8YvOKLw*n5o;xUrbMFn0ym%Df0^yYwc|lJG~?l0il2kTJ-97}04Oy;?L)$@G(Us3K^y+P1}>;KzYe((m<1vuv>1;Ea;vp{~R#@S?e>RWGE5EngBj`nS1?1JoH_sNtk6e!=n0R-qrgcnZy8duWu(&9w|2I&rKg?yYcNG`|pzv*fck{xN9xk>ZaXB*;&qi<+N6mKih^p(?q9E@71FB{}*2o}M}!B#)Ctk?K_}PKrEB)DE7gbY`$+xXe<}(>|&eo|mc^qj|Wprj|NQ>Jc<)L?u0~)vo9lw%z)8TD}gY7{Y1gyQR+1HAaY?{P`)suiQ%Am6_6#QA>>&V&{DKfJCvzK(MPk?OqG3pI)#<Y_%vm$xMYQ0Gu=1C<VVNAxSjWL`e>Qm1Ja8Ngg2S8YDWEr*}{*z~<U{H$KM->9TJ&r{8~jXzOsAa$HX~TmG5qzcvO1m=gQ5aV+~L$lholSNK^7)_W};N1P&KaBSf$7q72Dl26W;Bo&kv7%+@JgXqTeH)v|;bN$G`_z9(lJ}qABh}0zc!V*2eCzO>-(9qVBNX#6mM(8+wTtWf|taZUMp4ACT&5_dKiDd_RLdhHAq{*`(w?;fEV_E3Npnq(%m7^hFX_-k~+)8Rb=T@6XDuY~ggAo*en_!HN%3j#`VdmlI1`Z+0p@M-;l*g6Ez4Yl_q)0<DK0U|L*g}VXLn;p&#VFcsXoiug9hn4mPSA9*%9fB^*qJz`jV~HR&{m7vbOE-bq9;e%HrmrGcj66D>)!W#dy#b>y6%eBL#{*vmV5iMI%y8wTiDKk{CS~&t69IGTuMWZIp#_>fB4`b{ehAMF|bu5t1^I8-bi%@3ZL*f!6mjcsN8bW*&SE$o*oWAH<}y{NcJJ*oUI&NEr#%YGKd?-lXL}C%}C&Koetix=V>+jRot#iG6edqenB{mjNqFS&J0PO&aQo&*#h=Kxt!6+l!W%K;)Zw(30TP>fOvRf@;+*N-N{AT&M{<TIaBqi5q#q=WHSp}jC_?j)t6x=@&aZ`Is?&x0x-|6kvbDKn|PZigam8Bd>$-}OwqzpM)@caT!rK@QdfV6K49X-Bs+`||8^Jk*bzEdniz~-@mYXl{S1}P?n-;<>r!R~{DE~jyRx-^r(7uuSFhIjKyB0lg<yRJJ)7U!mnW&}hQO<Odxa|u88e)yXvutBDn5bEa<VE>AL=V!AK&iQq)<&|l!(eCjRpR{{4k53A<?osRGGPwskBj;n{>X{{_n=YY%_dv6oEXgZNT%)?|LS5L5>~{vcq=RsQ|k3AJv0ez+T4=DXjQp;>PLjG2lJm8DG(xYY!Qq&`1h(6>~3pv;27ZmeN@k=@7+QMd{r}9YIe$Bbke73<Ro*<pUnJq>VC;@}twToQE2|ChiLWUe2wInfKo8=v@C`ppkkg3btmk)SiGssI1QctNLS;8J&3*x{*qR(V-*%(0V{5iMn9EM3ObMTrS90M`NdJ78#2GFk89@HaQCaOKv<uCfocac&*^8alOk{-U8~p>r_9Hr)*QB+?}v)71)F#Q6{JWBm7q!=oHkO#(40azhz`6p`*`7F!~}<oJW@Xp{9tRDJm+<0d4Ltk%F{KS4M6^^f*Q+MqPuuHCW5bPin9PG*$Dl%?gwXe&z&8i=@7H9-8Lk=OG<SH4?g%({z_SU<6*MakE{Zv=!|+3wG*9Km+N5CeI2d+3-0d>hQskI(2DnW#Z#|P9-i@5a6KkZfz0ASo+nT7=;-$tAU2QBEn}xWp(ssp)K)3qxRPCgG0(J%>o-my!lcrPV6%oUA>DT=$SS8p}9yw?I#Kz0~h0Y*1BkKU8U62{VHRA5vJwrG5O!xgcw%+_5sDij-(9@meo%U<2rbyes@vV(=CFyZnq&<7yJF_o`>mx1U=v(<m?}^^e>*p(A@x~Pxn9^NQ?!(dIS?6kt^Qath66pL>1A1^HcCF_2L~0xyJqdwpR&g4p7XsJ-O+FU9oL=f=su&5-QBV1?I4vT^elu!|VRHAUH<@sfTq$EQl<#r8((B&;P_Nzl|PaAfPGix*lQ?+;3JX-<qe@vW?R7Teth=C&~M*^Rs}A|9<(Z`vRy#xqK1fU`on(wlhotps7o`2Nh`y7~Ia`x*k^_-~jtoKaAb`a$UlP32-}%8?9+lq}au7<*DR#u6s}&U<+6XZFWC@QH~IPdHq6Jw#&#cM;a2r1(pzF0VC8G-R^mKw##nsL?I?O$VB!FMyUK&dT1a`!2#&W_<i5mB7S8*@1I~~w`y2gPS1I)-2>@^yw3Vvgtixm^V)~He?FHjC?;00cTNq*>!oI<d_Udeg7xf&)co#O;`>NRPCZ>T_L7*2MJ1~#Jx;i#@XgOm^eri(s<UW(tMqj|7<m|z?_+h(7ZT^@&NJ=aun6VLi{VZU7G8tf#5trY1qH%1Cw<m@Zq=@Xlf89jNl0m&Y%zkII!=kVm9*Tn)^WRwdEiYnXcrc`OM(LSI*S*~r9Ack{@PvzdbM=49)F}MuA?aQ7^t6C`l_gU+@bdkL*WgmAZAEFt@dw;6o+X!$GW0EacHw&NBjiJ5SvA4Ho1#0iYp#s9$}pg-931^*G<bKG9tsMZJBUf(J%Pr{EOaG8vtmIr6h3+RO_gF^M9b2lY;!UL0sdk0X-@7tv=g=kr9LAa{Ie<L2LvirH)0%hkUy)M^eh47-Kbe@^+ZwrqV7+gto0dkyPoQLq&iK^WLY-@@X6lf`99>IKv)_)P#IDU|0H%fN|#<y7acNKMXtrniy^w^cYx0kSd^y!LpfC!?Yj*kthrMm6e4TA#QezGqk1NJmLmfOiA00!WwYDvExirnnqN$U+WT_iJEYtKQA)na{e;vNZPS&c3Lf{UfzN1^_6-Y#1DApQ6-s0z4e8a`@?D$efw;PFm=08WBI*}s8@-VcW{`=l;jkV>cbUa*MFQWo$dG<4+j7%Rmqx?`w80&xpmflIe8KxcT|>x2O5*vOd6)khiY>Y2|n50J`KM|UYG_s_*$!P>0wQ&SMkIac?o0)R?-hLXY=NR3~=^aS_nTa*x(msXRkJ<n<X9^RLxR9=r2J-sQB95xbw9Ix&gzTuKXsiqKnkLb>WfkL#b7u7WQLs4siO0TTH2|1A<VeEcY2biUth1N|n7f%@P!x*!V108gLAX-GVU*v=u3;QT|wYu+p$pR~XTO>&nv5OGq!dDCv>kGoF&NNKu-Z$)3tQnvQTc()bM5O&xIe!JLz!I64`s8Ke_6Aex7B7o>Tr4pfMcR7#L}^=B-Od-|DvsR<Ymx<nZW%;pNV-hYUnOj7voO7!L_8ECc2yz0rgSt9*j@qTvZ#dP3Nk+>&}>lu*Y+17HS4ucjv+@jc!%-hJw6&S{bXc-I(9>f)XIdBs;JMKY|n^^2MOD(#ci_Us0ZMhGHPC~|GD%oFg&hUgE>JbfI8-xU&#ZEj#0j!4Yu^iHzYy0a2k}rCK(C$}g>k7kBkH8&JBHNKPUTu=gf4di`PpM-Scm=j2#sd^%|BAv@)aIhutxpj2-a#KY<_>mX*opuLd@q+If?V&tL?PAs<)u}QWq4rl``dn#g5xj0s73c1m2IeMM05jdJZbRNN#b8tZW+|h)z%IWI@hZ_vFPIFRG*s{<jTTwUd3deg)|%0Q=!1SzQ(C<H2a(h&SN2RNcvE+<rA)I!dA-g+ukkJ)S|8}L`D`g5+P<`d9CY=957Gdtk5af!8A}*2bZs7xQ1?HQwww=V&2?<rGEtN8*-k-oahqR1{eOPH}FXI$DWW8F_i-w$+#7M>x$$U1<B*58Sp#>6XZn2A2_Pf(|Rp?)%1R>8Wr(NZmYuxXe{qEPzzM5n6ePS%oUqET}hS<b7O>>3M?sv)+5$^$g#!c?iplN=t#0>up1sPqTQEG2J>RUMo;aIr?}06r(t~3ZgK8K>`EYLC*wS{+00e1f@?ysf*q4dn5^5*1r2dgbb51|6jxY?-Ibk#Smp^#TA_YpRTT2xdt{zqq1j5>Lm>lg^sxghE$FNI1iP#UC@3q!LWgiD(-5HLv;l)wJG3gn$FoCiV;^OYLC=7j>4dP)Vf{@dlCh8#BMXvDmxcoVnVnqu_xDL`&3z0;5hW%IevXOa5ZOBnbBZ*0k{-99uOHj}5cg-luQMBq(TIg2hF-p5AGe6xj{E~VYf{J`AnPTutNPj^dxi_wQ|SVe!D2Izm=Z%+y9HK&gNon?2v&Iz0~WoVdK4*HYGH&8a<Usn;ZmtL5t&zK!4Sl+ohm7X{N{i&w&F$hYZ7bMgHO(Vnmb=A@mW@;f!YK{QQda={>`Rkm|Co%`06OY!%pijUU7FG-bwpMXoQl0<F2vwqHz1eJGi|CzRqhSVGce)F!akd#=^1lhLV*SDDfi4ynDjVq^AO9HSnH4>-RM-b}vY?oGrb8Ns8GPb1)UWP76$ioS9(^$@fobSqHlWX(lTl^P4BL<0A^pqg?i4B2&Z(qrFV%L7wsR>Wh~ZL`}fF3c1{XZc>Xbc1iI02L5o$&Hh=ruSlLt7;mgZeUECZ=+WRW>v$|wh0O?cr)=pmPQOwKCs$__Ru{kY-akK3SpSi7CI;R&eIk$2x-TDFNdvSn_?=?96VwgHY!qvzL^0HAm4kyw*&yd?e5eee|79D@Chv`(1qsRwv*E@AP1OYD3$d~LCCUkA_ZHb{!ej%oK3b0$>qNl;TGaC>sijkP%H&52AH3PVYRpGpTAq`R@9`n{hM}U6ae0Wgkc#>g41dCxQc5%B&DDBlQgUdlx|a?I>TNSFf3;J>AOC~cUoF<qG-&4;3gia8i)liQpV9VZvlOw0*8`#2Gk31bO2dSaKRb#$3vOH_!Rz8NBqYXSE?7=Q5LBdU-(;i5$@KH@E~wC=U{yi!5PF8+&0NFwk@6i<?2@EbYO4mwSDeGFNX;5b;pD<_HL;8d84jWrR>B_0dl=C(A<5;M8t*}&Ul$9&Ko{!se43N!o53&XQ4~D{Ndg=~e{qpZbF{wO533t@5pR~Cf|YGq+cL$%PD)HZQ#~d1h4Bb9rr?yG{%LE5yWLw11<N)U6ut|dWbn&wg7vLyHH&8EEO(zusmA#&7bT!@91b2DnGqQ&=2KF<6tEYT^^W3`u67nZIjoAV|9^Bnz@+O4*!9Y4LTo~&WtHERS6?j+yu$dVWJmD;9_KY*q^e7F6UsX>sWr$ystJ|dL`|(9>Wkv~tO!?qDpid|ayL00G+SZ`w&})Qgh&4*>`_vki;<yYeth`N-wkm3c&_W!okH`EokL>v4HhSnu}8JG2R^b*zaq4mh?Y${1VBKMd$gy4<n8dy%lywQA&SX<h>?aLxhw@K<v@~bX`6A*+0F~M9Plr}Ka)m#5v(U}DDVVO3!9dDB3jayhqO962PD0o8Vd6F$iA2UbnsZ{VI{N~bfDlrbq=JMXhMrTB3X>w-@cmd2Wxy02Ui#fLL_5tKEILc55t;%4C43ntavE!@)Bn~X&?0i+K*o(@1usWIgN?T8{Tm>B~C+{WHgw^iD1t2IB5Vpq<}X&zzk~gIg0@c`3}%=ez?k7<4kLB6wiEj?7G0FtgU7CD}H2ySYCifzP53lb?u3QPL{T4{|fSUOjktSvk6OR3BJ7L{l1;ErjL-LO{Si*dbea~Wg%a#aETSpsmD|d<jWQSQsr=&3+sP3iLSqCr4x2bFF{QBo4Q)hRHg}nRFympyvBwDiu>HlsAnF{84Zs@JJJ|jAdUNP*n>?+fb(g@ALclfltUjWArJ2I$PqntFTE>+-=M+~4`<X~KN9+>fx@C8aafTQ%di{s^&wFP%*G}Fj6Td{$#+l<4nYj1n~ls$S|%#xqlK3~*Di09@8!r0UOGk%{Z8@EEd4X2GX0VbCyB%?s8eV#=AxBnpnGRw7nF7Y=C+t4@EGL~OYMwpxbuD_77q9&I(qP%GB+hnHyO2;KJW~@3_Jv%0HXkW02G;uR3J~XN=9{Vq&l4`AOqlmLBpWA%Y%mDE}91h7L20MTrMOelFG;!aBPUQD2mXv5XH5EfD+7y>PE(O&lJD<)ntW!SxTGYwsNgjQ(<ZTD)pA9$~<0G%UJzsGR0WhUHU-#e*r=2#9Vl02&f%$(y($<8zFRpAhEQTiErR8G~EqgT(ov!ND!wTiSm#<NSdg5h^7fqfZ#S#mut~ISt{I5_v~$kYIVQ5uV=5U^8RsoqHt`5=pZte4MwSp=-PCcPUDtbb^0_Nita!{bff7&^Dy1zVv(6fB;LvMRtQrf5;9>Lh-IcGAQ6l*C727PBZ84i0HY9$2tTj^V46mV1RCKMNopD?5C9T=rjKh4#AziXoY7_qMTk&bXk;Km(%MJ*h)yN|0B)K<K1xPz6)q62QUF6?Y$g?J71w(9teV`%Sa-iJUR`coi&=S-lNaW?Gi%+o`n{^Vxw@2jS93ou$9`R0t4u#1_gAYkJ8yF@|MkX9Wgkvren$iP<@BKEIkM!|QUX^s*~?pwEE_`{(Q&tfWqH3hGx1&js>=Sm*BP0;CKa*e$}#O+xpaSEVdVi1$C${Nf|~>nvTN(|`!d{K{)N4~$efpxaWl3i)8+qc*6X{nnXg{`zPp@_?ah$a_uA#YzA^ooZKftN#u&?f#vGH`cH=uTbZ7O<bd{fq|B1>Ho2mP2>~>|m`y3AAd_L==A8t;EJ^IEq_0#dRXE8Qx@D?`juY~u!<El!PV`vSMxl#>@P-)nS)uMRCK^mPXNOW#xSPH6aRx=Ht#BIWYqkoFRsWcFPXQJeD*>Q|OGNK`rR}(O6IWRLUk+y+QEB~k64T2iEISJrlN&SHlcJG;gDv3ae<cM8IK0>h``<a^SmtoQeP665{{|@y+K~)__(Qy!AHyn_!Mz<PI=fmPoM{Q)-*C0x7fV)jke~TM47$!FHn~MKKo^8Fa3Y>Zl^c7s^p@U-`JgBkN*e-=Z##u}Y8LzfPIIkSPPf#1ivpM-vo-&i-hr>&;tc#%IR;LRy2>xI_nv--oZ9?}@aSh+naQgw&2*u?B`SiKJ5;=l~6_iqA$+qAwZgi}IxkGz8p<o21S&~fj4@GLksifSHy`FVKO9Af+13P*6*@}DV@Yn`7MjZ2iu$8C@(z2n<5(|6qIN$=b7M~)YQCI|g&?LWKtCU2dCtKJ%fdScfQ&45xJp*S(L|eqh#c4olC+OdWUvf8HVL)uzcB7ug{7e+F87DY72|lse%M)oHIR^2}3WMv>Y88pCF#`@q=Gu!c%HeuS(iWCJ{k%JbE{sSx-UzPVY`z3$Jn+$ikf0~QKNs%yL1a*f+OvrV-Bh;;+LY1wkaa<1pYIU4%RL}CyO?{M0Nez5&zt|#nyn}@sBA*xQ3mM{@g&?E5JgFX7lBnumBwKfg;#DX%~Y=rB?=8A+rs`S1F)5k9zt>KKc27q%J_w7g?nhJyRs^}r6%-Q-5y59t|K^K^AqQvW;_&Oj|OKm^u#-<b+)ll$+U+sEJ2_Rn>Z5R8xF{?p%9inrj(Vq1#w?qRgf4IZh{1%x22Fu4rCr77B0QP<Mg4wz((h?A4(pI%r5omOI=7kGS}31%gnuPd`efGoeVv%G>t0%p#WGRXfi3t7D|S$JEgQ>8T*ZkP%WU0@wfVW26s`}t}ulE?|&56f9#x_och273J(V3+An)!cFj?bl?2s9p5aw^|AB+eL*7LJi};3h%^Z@~REu@!tEAI`PBCS&Z&>~1pJxN(D{WETKSL;kE72;;jwo12+l(9vH{fVD!pQ8gNCxN_k^^1cP00EhBgeQaZ6G^bY+T?Q<snJuk?KYsL8GzA{{(>OW-@1hwh-NQaETW)Xro->;Dg`L>Rx9d`c0~6qzqfhNw=t<bH9@MYduPQDDMu`Ajt(r{DttNjtkx?#EU*L8Ee$+jtRB5G>n&yp<YDfm)34gq^`vdgHWz;C%kEL7n1@D-iaV+H~(kzVA}QzR-pI{#A?pVIlF1z*R-a{6O-ldLK7evn4OcJmo#}HtCIFmM_(es1=5NP3#3_gb9CS_cl<>|#&epc8GhdeyA}}NLksgJH5BNA<}ItC3)NMFLgR1s)|P+{>gLkgjn>dhSdS5el~Tvr{#uxb;;E${PO6NRgNS|>Trl!QTp6`t7q;neYGtJ&SYsLMW%+kM@;l2LPzLgfj^|~v!Q-$Mjm3sIF}{;c_yEx<{o$TeBB+{qoM64Z8z+W^qXbdH7HswGe1D0N&N0=00t}nG1rk*Y*M<d=v4p1auj2M7@QVw=vGeGfm|BX^X4&CirQ;!a7oyG2`h|duZ*yWAM1O@aqPppkKoi89&CYyE-#~|fF4lQmsDrcF%FJS<yBA7~uatx%&|6pm?@N5ccQ4>lrV12keMUW3*Cx_@c|GI>q_$eP5uF44i>MxKfb!nC0X8-qF#h!B`bJ>iU{)H2tBgyxHE)@WuMqX>{_$CM^=GnmC~)v$fP0m|cFSb?ZxhAB<5cJSg?5V9rR$VD#mFTqn_W^i0>VWF4oDj_;mVB4pUK6F(k38|Pskz$*40LyOnccr*9Q^O27}x`Enz0sLY}6&O~FU$8?t&xs;aYXJwi~hv!OJ}KPg?cBzg-#g|vKj>7B%%lKNioT9qF*4Br(V<)=-Zq=dy5oRO~~e$%Qh9~FboNTfSO3Rp2AK?fm)n&=R<tDr=~<03Lr>Oxc7{2&whKSDD1e+ird;$RR2E8-(!AOI+Mu&bHCJI~B>82hHoRi@+<Gy5ed{4W@YAkfRI?p+u%1!N!G?TgV-1ht##q!MryNziD<-tE>!)4{k(Z#PAY@ich59o$BY95K=`OU}8+k+PlFSsXTN`|4cfJDv#qwk*m(b^N@LWVSJro7f)?cAMZSNq{}aj%*rS*}rV9Nwxi&CBUhQ=1n~F&2!afCL}XMDtJtQd2TR+{FEvWPsP?}H%XdCkWk^GwJzvtC=)e$;8Zm-&=pZ?zPDw>>Yt;f(rqzDL^jn}<kcgWX7Gj!T6JWVqY=5+ZZ`tBoA;&~(|3K+8OuJ$RGS8oYa(3IutG2P%a;#-l|%`Z88IgU#D))9Gga$?d4+iHU2>8rxG#m!w0?MM=Ykcd<Zd(<&Ze7EEf~Lx*4i|rwk8>45dJC**1YxXT|l*_PQX#?3~26UNhfk`bWGI!vb(6`h}N9V6RyhowDB>hJ%}<ZG$js2Rk2?v<%<`oMT8Q~FzOdKrhFz9(n;^L<$P-VAYK?;oLVS?(Nch;%zHnTArl9>om;LRowKB<BZ6J$hSl>K5iHWi++4<>OCyQ-J6<<q%o*F2Td0FcIjn^}vwecdJW_ab%5Ms>5T{LIndXEwR1gU=;t(Az6kQb}pjp3iM|`%fkiU)&qv=C~IV^0BKVri93&WmTh#cl;>w<8~9OldB;k_{tP<$cyHNb2PR6%4h$Y7rt@>1l+|L1$5@>01B02bZjcx$(0_rTXjkW}({j;m}gTBi@)=g58g<EkCL)%Z|~n2xR{TzQ;TKF|b?K;$#@u|mrOnaK2-4Xzx!tD^aWtL|U>1pCRp>02ybHo64Fh{y@EagzLDmm>-IutA-tqDX3xRdopTw}Pk7N(WFeFYdwLTA4kQV$m}<nsa27rIL!kyo>H}QL#%iFHy%QeBI@rpn6o==~Jk$=-%n*%Txh6<O68UqYx?a*a(oDW~W2a{)ZfHTt})4iZU8nF+(cO<KI&J0!!wjAX;EVB@i<XfvCi2a`Lo74Gjr<2dTaJ+AE=pS9~N0@?c6<3$EmFGkH6Bm<H57oal#;E{p{A)7oiM=W^qmJ!80QlIXZusNSLv!A6Db9!+jJgRJKU4cgfUTNvLns9Ij&h|<_piCF<EhOuJ^<vmXWRw``uq=c`}13PYclT;HYm>fhGQ%c9li#R{sUIo@1X|NK=nTy}RhC+BYn&l#p2NY9s(dcLIi|RH?&89eY(+Z`I>a4g+?qiAtuR9)K53T+)Z{SRaQ^%04mCEWHfhB2xe?v!K?W~E>LFX)T$!>0TRNqzg>rHkk#GwFtmpw)HZIC)EFP5;?+Zso2au!k@fkh80yXw~$+Kxj2!iZHAV<9EhY%3t!+tEOE<wqaE>79`3-sFkorP9JvOLG!#(ds4_y>a1m-keK&6iS|kdNSb7pE;|oT+o8vK&yn1Jesb<3_Y{w74Woq3)$-<7S-Bzy&-~2hFoH#cYJHHSq8N!N`#+<Vo5*sz{Wi>;-~OT`x!QpwLgy*Ityy!qE)TB*H;HQgi1118yAGv=9H^3Et$gvIq01?^oI1uc-&@fzQcIXAAt@hjWD2?SVFyR#i-ox$m@!D4`8I!lME19FiK-aVl}NS`^>)ZO8c`7sG^<j?ldC#Ps|qoFNU;LRU1tulaF4N{A;>>4nsH)`ffKP3;}TW!MhttoUtzcNV=OchU{+5?#JeVp?-XXu2vzjXp0Pir<G3=rK_MfwHz2Mox=;@Rpm{xMe`#5IUp(&@UJfFmQ$8$F|VW!!tdXjit#pDS{G4<K>uZv5x$^K&PuO-PGZw5>AggPwr()hfE;<KedOVt8wDw+`Gmj^k(3<SC7qyJ87(S<+_7%6AEZS6pj`WbRjmYT)2hh9NALiflcc&Lyl%u|t5u!I6fHVPID|kpWkp3|QR-=`h>m|3L%%(JfsCROhma14;HVz8HO)&90Kx$TgTKDl{Yi|ha%p6?og5;&T`_+8Si95iii>C2v@c|rz^N0wO1v!5-E78H^1LN_$|}^|jard~Q<$+mc_z@f0=bRLdU$1MBEQOvaQxyuXiN@ZhCvos#JB&~fzl}&vHn+}HD-#oIBGwlz$qNqBN?1x0Loqj3l*T7I+!gx3++b*)1{P2rj$f$|1V6c0IC400F((C>#!++gpG@g>WBU+{FdKN8mCxg6EyjRR-O4Vhb{@fYFy+_%%Biy$V0<ulUW>EE%SC_=Sf(a#Ub>OA*xLUX(AP!_YwW@UcDi)h(y!5lQ>ynIwK^e6ss{532K94j;Krem#Bgy7}fF+F)k&xMQLmL<ujfx`%+1JdSmCrA5|Ryb?N32Y-|CDHEHws5#S^9Q-!laK@X`JB_^m5D_Y1noHGy;C250|{3}F;H#Z((or*p}B&0_V+=Pl$pM>#vs3ABDy-rkQ>cY2IMwMLVBr^Lu5)JSNEmj)}6H%*-&f%w6VygJU)#c^YW_^4~BuGwch4pa+U}?HpO!tv@43VHIX!(o~aX53nN=PzKfhKIvLaItxF#KPGs-NJ7WS`12(wLelQ!=IEQcTJEloUT1#sfG)JQJ71cQ0_wQ<t-I?I>q4Gd--qi9|pzqx9AHUQ=yLl}3&^-dLk1Oi^@pE-98OF=U()3U{_SL-Br9im%pHYKlcx^vxe~_p?X%b8Dh`mZuSqpQzGZo0mq$DgQA<Hd)Fl%1f7pNIjD^pT0yM6v}9!BjXK4jdm=6y(stIg+0kIheM}s^r%(r3+0>>k)4K8MVt|FbyJSkBT$C`0|ma?f!P2naDtAb#stZP!qo4x_px)MRQZ+?k?{j{i}XT}r}kmgDH@hqC#%sq85-+3XIe{VRyG&YwHgezhTl(e+8@^HtBtyH6jPz0lD{w=Mc1hRu@P$3X(SR0vHiJ(Xp1vPb97u0A)+sLz(DFQDp8_ecv8n3;6(cuA&+=E>0Yf_ooWqE&2c?M!JPr9LPYxeIm(zgt0~f5Q)>|=D=+5UBheU{Mg1usOi9pT>82qgrR$qc(#m==!}ZgHEG2~ZtaFCD=`{y~g$Y1NBnk&gHCfO|$_L0jIK6~zjFDKm$LR5?(Zlu1z*Oa+ZDztA&YK9v@8`;3+;W#mQZ0PcYLc<x42)xKWDNP(=grHk5?W7Xh&R}#*o=i4ku$A|S~HMhT>^<iNFaR&e~iV)`bM?H{po8>if4d2{f*|sJ`0)o5>Jvb;MUDxR5B*T1Z`p7cWRM!wrH~$r9)&k7t_VamsxldkL(ev8HC3BgA21)P6%@cl?kGJn|V&28zB!3{I!eo|EtOAUd-(xy8`q6Q63Qa^e=IZPs87`$+C<kxs5Jiggn!08;S4CX61*}@y7WUgR#44jEPv?LLC=yo*|Q%zMHwyzMeSZfxOEx=PE3hyX1l8;Ep&Q-s=IQKue}qo818SpJ#&Ruv8qXy072%M&==RTT5=v^nK3QWrGqb&zM{rX|V7aTWH9}=8!qWgVZD+K629u$aI*prm1+aS%5r0NnU4WUAGM;$B?Jc@ujH1X#$~Mjt@&ZJgz!JM5Sx1@C2y^a6Nm=m`C+vL&1gKzEk{P^Vi^>ka*Y>;jQ$mNAMV9bKmVAjOF{t=Um)Bfg7Hepr=vobsAT(NsQ>!KK$9kyyS^Kn%&2iK{cfm7*c4bqVm=7o!u4qn<9&KaKXrOQQ0#6G2k=YSH9elQ&ujzLTA&ZeO3w7glPM^TqN$BlJXqI-)$QWavn}mv^g2m3KhPzB5o!avs(%0&Zo*U$by8+nmm@Bv4@;`1`xR7ox@u{&Mz+%iI9s#02+zRBx{9p_bzYYLeBnDb;ZuVN^`_#`B+^DY!hTJT;j#bdMD_k+~$P{<R;cWFZcyMTyuOr5<ZQl4e4>o!d;vr7pvK7(bmUlG0ipwUTqA!auwj*{Dz3Z2->Wxp}6<#gW65n2CrDod{p>e4^q4-O+aXBz8?fcARk<sML6G&m-)}4`C@gnxL7$Kd-BZ}hH4X7_EwVQVpWO^d7i)JjybJt+*$CV0}aC~JWG*5OX$(Lsb@C>ppfRwAf3ozMg!W+q1k4Ldo^nzl$tslAzNgZ;<LqJq*(R^&}FIl8uXL{9xZiCOKQEQEdDU>wC`*jy;QLtXcN~d6s1Eh;ES$*>yUu|uxKZ9=6t)x4hCn?To=Nbf_`BKU6`?3?gyXM2=?}xsvvYOxRN*UNA~62mLVt|sDzjWCD+Q)5P};{IZ(J#w(<ugh0Ac2@&IV!JqyWq{jV?r3Q^;mdyv!=Dr$e1lH8t<-{;4r%@y<7yMPdew3}O(>0TiM(N=dlV=@p8U5wREC-@}uRDV%E$o!Be;jxRNLg#Oi<ly3?|KZbwr36bA&r*XJRqB6maQO1$iYv$|PjrbrAux|A5T%7k%Bp>-^a$c~4!<MDW@oq}l|7G2nC>g@?f0VCfZQR)seO+9hI2EQoVESk2Ps=V$>HeXbWbLtpwS>E_N;ak{dFsrO2;l^XR{``9og32DA`qJ3nO&p%*jq<3bE*o)~vJON<$J+nG!tjMvJLC`EsngBbfaJ_;!q;M$n}-??0x3Z8qiWC=-;>6_1T2mit#-)Vbi48<TRKmsmrS<qLEBXdODWd@{Owj?oo*jlG(g`{s<Hy0cS`fS(Q<LGoaLg{z&Dn}z<92C#R8kuPta`I!xN0&VJ-fkfREhN3iuamr;m!^lmv0hmj70r0bY?G(f*$d#%fhKOmOJVYw|nILE*G*#j9&>f6n@G@JrCw>*C0HXfHVc_9Ct-^B1M0O1n4K=xf#L6igxl(H~sB@m-_8h>|XJIQP2RDuMoIl6JY+Efwgc-Qi5sH;o3McZt=(8b0Uo>?T5o8^z+MG6B>Zv&c9p}I34?DU!D11-GSuE1lwD<rmNXF4-uBYPbkqI{?$zJOLr--BKHQOrR0qfa%zI^LX`4)lh!;ZlWA<*p4FLUw!CqR`IU<Mqn$8z}#ShAVs=Er%y{KEc;v`ie4JA-nTZvo@sW!Aqyd;r!=_+_lvm-1ar%00+nyFX1RC%R8Mk01ASx$}e!{+1-MaQEX|-myl=-*s&WypH=)?V5Z8r`k8$C$+r|BhId8;|JjN^*<|EMV0;h@fSHc%7EH+>}S%x@Pkb@t+w@!__=j$B@88mEJt!y>50!1FSV=~=VeItc7`8kPz09g7pwFOzKaO65)X~d<vrtKNGE)2ugD08`i`!`B;3C$&)sj|Wb~;R`#jg*5kq~O(zJb0Ce3gH7(Yr-_Rb%rzviflo<7$<zc5(f=%!rpbAn4C9PBNsAUK;#7*pULj{mastNk&qNyQ)0pN>&^FS@?1?_Kp5j=q3;gRdChmCPfuJW%eH^QzE2GFG<_Jj}rZNTM=;!7NK2G`yDN^aM(n?U^EH!{mfl33LmLe%mdO%u5z93X@+l13{j1Mu2sqerJ0l=4b5$zdP-h%_i4b7(W5eRl|nRB4)WH*$x8=A!OXJj9M?>P7J*L+0tEbwRFVn^-op{#b-HD(`ca2E>qzX4(7K*Q<Z^g-jZNJCx(m0uhP{Bd=lVo1#S>TgMnL)kirhuWDhm|`%{F2xbRI4F6Zp9w8pT5K$ExDEE)x1d@$QbzoZ=sm@Y{HjyjffnPEwd-gp$>q!I0vr-sA%v0{QDMzrfD@zRnm*~*8fa`fB)aJJkC*gF;v-TMz0j68rL-CHv#02wPr$NT@%=XIy106_jBhu+d9rY-$LoB!X4mzV`+<zi=;pT!TT<)48H<q{UDPCwln=x(_P?G{1ypFyPC31^lwvkl5FiiC2-!}*{vyCh0*EYjai19tr1+uqn&$WQ{IkXWY|r>X%?77WTI-Tx|w+BRrm)2L@9T2<@O+4BFy9w(Ixw@K9)9NPS!)1SzGTV?ZsrdGm~7|Uj{j3<%QP|O{QmXkTnPtdU7B_gsI3e6>>{=ZdPAKxVw-joUHFTh~Aw6pww&}|o3kxpevh4N7Rk<Qg%@#!Q0cjn@1h*I<%{1dZuoLOdu0&U=<czvluj3<@J&BGZbU2H^2wPYE0w}n?wPs}_r*3ZF}<t!1A3*jr$lA7MjWzA+UVzP;o^7SSmff47mug(!^-p5HUVxvZMVpudAeG@Km`6)SCFl;<_JhhYCV#y$AYEL-paz5pJtJG^G&RO~%a77}?tYJ|slwe(jhC#6g=`C5(1iHnh5-_465d9Nmo6rmb)XM-W!EhHKAX%mZqpBi@njV3pXr3P0JE4?Prj$~7+wBAZLkJWBQ2|u}Rsl2fV_`MK4f*2o+JxoIDnc>;^Ki<ll)R)KGpqXD;RZ=*71pdQ;dpx4s5wW%lOXEb8Cf=)xa-em#v!L=KCUMe?pIN6ZAKhUsVXtj%}ce}Y0U9mI3w;&<auA7lEgTj3+G``#kphmOlhlepb~0b?$%~XC6!gg!+C8Iijwssbnl!Iq8W?S^v29MIG&xjKg&B8i~mz{YP(QO<YjnT?mCfLs&cc)d7tu3P3;#q-h2NvdR}F|iewnY4~>r46is7OETl7M)3Q{!9P&;IzbLZm_@HB`R+1r2+Y-4p)%&4YP0E1|BcV~k4kU+}+lks(A*S&Cs5KdvTpm}rKmIwwR3akzT~tIdx2#CS6D7G~_SIE#6q@iYVeuo6N0FRzB$5b^xF}f9%CC(j7e)<N@r?HtTUzD`R?95PUti|6J@th6&CEW6=KCB%eWf%Ck?-;j#=EII&&R~&R0|{_W<||Ks#U`xYgXJ?o7#QyllK)>Gb$9K@s!j$ml18|kcUNOx^c8csaNXp-W{tky+d_}hhiEd39ID8dNncjv_&bQh*azv(L@yKCSRRs%zO-@lt}qfL1{mWmtrF&mi&|0B>6uWQ(_AjnoIdUhA}>0mO?bnB6S%C^<PoY@*q=P)2f8jVr1&DTwWrn7OM5qsxr+@-*}UTzmQV&X$f^&w@8Q-ks9CP!;lQ;XQe7+jLfjr4%z<@U4qC`|5vW%C^woLCXpH^)fZKV!_VCLY$RTnY0jS{L7fb{Pm23ISoanYotZJDE~1FUM3szqxRaQEQaxL7hmY$}UEX74yL_g5P2o*0mPQwecEekSL~$~?RWa+rjuCw-sEURg$@`GBssHRu#YBxGeuXxUB8KzT5Zj8ND<mZb+lySa8T!&)swT2KjX9BvT#XaW#Hmk56!fOD2$tN&XSHnjRLt*aCc5}g(5UKttp0bO9Q|U1XcKet)sc-cO+;EbO)Vq^X_mR8lPdq|=%q|G-J)Tc7DePBthk*#CN&RnCKP^IqSGO%wIuJ`kWbv^eB9v3YNB3(=J#20$FGmnsH@SNQS)|0Qgdo<lQvaXr_KjCxh9gEDjYe`*0_YQYRsQ1sAjQ9M98ckBT?sGVu@Jh2{&{~4aZdXnZ7HNSZE^QDf`%jMh|ycB5{1Cnced@A$-|1sjadJNs)yb6%p<wl9NQ_K*QB3oQJd@rs#Vj<3Eb(p@>Q(r!voMLV^;+eu~O+AQBN>(y^&?H0!ND+JOy|gF_jGmyuMoKh*@SoQfG`{2WuSVlB9;U-^8SM$L>-_A|kW$~h{9PTmjV5Tsrln_Dxiv*MKwBdHI)pz&2rgEJ0<p44fiXbv{0h`knaB8iJg#EW{F4LBf*i3nn}jBUWdJ99M7(A)+JOdx?n2>@hpFrfkf9O|J76hIjyP=Gw_01XO20RaG3I3WNGG%#QQ1YU^XAp`_U5MUR801OTpTp&RN8hHw?3iMzYGDHx76wQaUikO&&1|q<q0fG$lAPAuW0|Xgd_<%Z~sRt|VfrAIckx)SeLv>hL2*v|<Ll_7e7C?an3lxBW0Sy=ya2UaX5ghDL0wkydDWHP@1(;w00S!Tg3|y#3HT)pbwHsV;kRfF@med<W?7WTD^36yaLZ6S^MdFD#5mi-OPsk%A)tJq_xK-1ML!xP0L$0?d(o!}W%B7~`>8Ik1GT^n>r(_$3%9EjS)J;X2_rY8_gsV*S5ql4r&Fxli@WePy4DqG*ma&IhRLLngm#Kd0Lsq>JdC+tC>^`aJuGreVK8c9X8Xtr7U~V8Hw$2#G8iy&0T*y<S%d}Lh680ONB3{#@U#F9W8#8h8)QcT8{ch--RGqmIuP9-uY2+7|aAl!}5MMghnv*GtS`vZ^-5mDUE&HDLMwldt?x-|OZ*6V@Ne}=NW&sQoiNbIc=7FSyt_K9;%+U!-rL&M65)L8*Aq`PPfH4LD5F$fE00M>$(GYW5J`_kgkjsKl=Dt`JB%AZ8u&E^!+L4P6l0|U<d(^J|U#y%iip9hQLY~EU);5&~7&@)<Fe3k<8x@^~)O+m_pjx!>Jka`q_-_XLv*b^I))^&BtWPJ;GM^=ORw(3ZJBtwllUlG2s@_nDX59gE9Os=OU@(2uV)lCYCR%;*%oPNM=TEhM8;Xv@xt7jf19}kw0*%pBbn*IVd7<F|;A-f(+M>8#v)Hc_unX-Dp9<R=8xgNb<e8-G3qzj7Od@)G*_^Y|-GK_%cn4>(n&YbFnW5&g2&w<v$Dzx*=B&u>Xu2lnc_m1dE7%THlmw$-ip#x&!RX+q-$KlRF81*PJCon6TXNxbKr@#=%0FGNuUFa6#O%`RN{d=Xi+r!{4+Z`Rm&*~sZ#B;X-Ybszo_y)qw#mrk$Z<%}#Sh+wQ*@-9<xbzZS%_;;fTy4P2WVi}Q;&||61q_0EWp|AQ6w1@EG#et3kssC0(D~!<Vj=7+kH(1F(3)eWM;b?3rRBIBBEd@bP?f($nqxxlKFEv{MP%=sqvrP?9*S9cm}LinQ-(&qYlA1SyM1BwZ}&g{QV=69VBs6qiBU%Pf53yw)fgoh)ZqMVf$t3F&QHJh}7I;zbx>DcQpItNNf$s1G1Sp&T06{tGJ=&-1_57kHe4s+%y?;!w8pZdc^~^Pr7B%72{o<ARCkzzs1v?5B*>@h_tbx(`4dWQI>95d5TW3>S~|b_%-2?f{chdL<*B_9t!X>qz#5YS(EMHV0;bd{YDT+i%C8X20siUL;S>MarA^n0_sX}e|njR#9{6<uUf=~Q-E;pJO!3cq<(~)^&`!c@&Z9%Qb@oi-5f?TBxd`Snmxf+EJA0G2gD8H^vPkon<GUxXj#YoFMTjhfKS{=yU9AklZxZ-uWi5`C{YV6%85{2kcH|iUdlXyTo#1-)^jLpazkz>d`I2^m6*TcJ(1x-I96Pk=r*-Cl_Nx$9EV`v5XqtTo!e9xL$IY4%zR`au<)PK=2<IZ?E~~Itj3E-`M*$WSRoH$osW!N<(+0ulkhxBaOIzopUT)F&oSoOt?cJho<fECXxd0u;>%Uar8tmumRbG~G_zwSS}lG*R|v~2CSw2Y^2>@`U4#}vFhr7;27t|4atzt<s6vvBsDRJfUm}4b3+kx_QFp6m#c3==B4zcvkr)BbER*UZ$I=0=a*a^tmF<bFH{Swq+GL+%p?D+b+T0?fqD%F=X@LV)vv9YZqk%d}ueK)muqnm47T&Fx+sMRg{vRzp{`P8h&4v~bKBZ&|q~3>EPVkk3XiSE@EzR-L0YipcxXO^tiuvZeXU)%T?eX-&4OOx(zY;Z*U$r2f{&h9KFJ~E6bWM&Dq;FB4ON`b}Q4x1Uh{n{$RXXq$*C2BXH!N_<6bw-U`FTR9Lz`>;&uCG`9p-?j)(5&T<QZ5q+@+^kx3uyfNM*y!`f1~t?E$Q935)khiwJLm5~xHrdBbE*)BI`7m%4q5vgt^BnO6k%`NIGTi?I!s#J+g+f3ss%8&}6nmTJ9%Z`RKRwhaj!-{$WK=Nc+|?R~ajp7&oWp0&5CgZp`>R6VaaNXU~su4AlS+>MtS;Sy~*gSd$QPrQ|nA1y=jW)X2!^t+p~Kw1(4%pPFWi}M{1IFWaALRax+@fUN{xWM2VXiZ~ISJ(w%cV#pr_j>l;+IJYCWbBh`b1r%m#Y2zy$ziA<bO5rv#OW4lRo0cPg+uioK(&bc`+&|sKto<y2Bnu;UA2roVhg+Ri1?$omATm8y9{<nOuQ&9fsUQNgkD-m$9;g~jq0!FgXMG)jkD(tSa$PtMx<5buY#XoSz1<qsOoqlaBr!xKUu7%%NNHFo9lnMEM3sQsw1E<%wNbhi;u&}Q1=L)!!>)El^J%7j_|J#?MaJLjyX}wW?e1;=6L671b^qDS;NQd<jt=~W$+w$A22la#Io=L223nqw-w|Q#<xM(5~abRQ&Uv^o(pj|zIKV{W$!(6p;2G+XWJgItDOP!f(C$=1?1)vNCYKZH7vz1>J(iw2U+X~Lf()_dGnml1y<?LdH-Kd&lM<wcCa9PL}T1vAYnBe1>0kE$vPLG@@40J6|xw>tNXU{>`bj<PeiTQq1CD&DP(FOiaTgLfq`@A**(6mE$eq@-7SEyeRs;Fey`_XU#6(7oC{Eq5uxyrr!(w_110z&9WlR(46UXODphGAI`lMQIIssr;v1|JoE#+KSKvLnOjapLV+Cs5_2wXYE7A<1%56C@J1VZc=&o;H%+P2?QZwGT8UA=Gw2s~|->b}-MRqyC>;G=M+n?~k_=OVrcDAB2fLBpcQcyR~f<>nvfK8Bb%fixYD1RKLMF7;-l(W<n%|GsnkeDc(*3;Y92A03l0j2v^nMj1&(1XQ=_ebZ>LOklhMMp^hnJn7bOyO(#A@<yzbETJw?eQ+LULrIRKNB}x2_miGZr>E&=8=xkK3P)xTo^rOl(~3{{Qr|&Mj1O-*ry0|4hS+z1>KtalS}4s2Ve{+QCR>8VHOt#g#h;b{RKRfQO>5;_4$cqM<<jA&7+W+ABt1+VTs_bGVqqwn!`H*r1T{LtAw@+<AAhZy=8y-?BlnH3<whUI?=uvMFOLDr4q-_zd7iz=|4l<jLXX10PIMX1g8sIIRU8`_3@{2&DkuRdDC=jCKd<gFICWWwRG#*F38s&aIR*5e(@>E;U*F(7lz+)zcWGgeD>WqqXO(Kp@rj50x2@>&~OlX((*axeazs+X)&Bd;`tRyq6f6gC%bzHu$odG<&WOt=WqgQrlM3{hNd+0@&8_!$~;U8l-Q4;WIF8Lps_w6pBeUsQ{l`OnPcc+3zS0!ojVIeSp&~y6B#jTF}K5Q0<fiblz@-3dO~?py9oe(Ia^}56%$NCO^FR#q9@$YSPLT?KDL~`^_3u4zT%H2?iBQ7Siwdo;>v7H{*)Hh=oyP_2xAXI9tZ2g+!Y}llasb&j>&)EN6#YXI$U#ANiK(_eXL_{>cyD@=|xixF7T-r%hg8fXthcxZOQVKz)CP@rKV69SI&6tp>nNBydugB#0d*$v8t<Z+}CekC?2>Wd6$l^*iKYndR8g4B>Vw*!|tVHkaSH*bSA$TP=l!u$k74%I1F+UKr_AEAp5R;BWX9RisczZ=_xC+`{;m;wANo+S8zc=xj!PT)37{2_}=5^#)X|PCz=^B>y82kq6G&SIQY4Nc_~E?{1!xiiWRacd44P$#MUCaF@_+7X$0L9%u^VtbrIm^FP$eQ3$m0C$(#5C^F^+e?jC(N7wWBqg(XcWp{?L)?eIVdY61p~Yd6Gb%;UX%`e02jz{0WijHRBL-H?yvrEciY1@>52lAQC_Q#I;g%^gj{LQB>tRlVf;7tN(taQEHp^cv;03Xorn2Xto)i&;qg7Y>6EXbP~+5?#ho!&d36rqX%y=DaeQRo&c3=jD%G>m0#S$FAfOXtvw%(+j0qL5pT%z*~TLMvbec9mkQT!_}N4SJvucZ6DrZ#&Y>xTFS4Y2{Jqt%=Y=pHL+nALB6Mx-B>wCEA3PTYP?aZ+0Ig0<?18$M?h8k&OdWlHrx#wCM_seO<EWR{BtvZ#O9Gig=0F+@pyPjT@^RymbMd$>;o{mChXO)W_|`nvGk6jLKBdDo-Ntg8s+}w3Sq@kYG9J>1&SWQ!qC8S+bZXsD0==(uiX2uuCnlwlP%<!grxdgH8DhZ3X>&qs(=Oo<-B-hTXce3@FDGF?O={v4@SdNe=S2B9F}lv9yWJ+A$dXZN~|d>w>)4h$}IB$MdrK}@NtgYJjA#xbbcF)GEbCmZgc?>-G*XE!$6<uSVta=;U<t;PG;!irZ2kmYUR=&C2D*1Saf(zw7Ub7M(n1{@KJPb%Knyv#(2n~chn_IZu<e~TUwUowwr*d$<y(9%`_?K^%^*cKngELH;*60EM-%3rAn&7l6YHfH%9PY(<5d<suOI=wpSxBS_(O`nakyjwGwm7NjyHR4Z@)>P+TtZ3Obn_N&bk4TQ2wOdbo><>4frJh8jqAI&`^rH*$Jh=t=q8G+3(}g(R64q0&KxAWpHoiBSfXY$pYTv12`%l#0S)WCZ67P@-g2)ro-@{yVFh3r~LT8w<B`X2J0)!XsfrC76U6k`;Zjp6+Ki&x-b)#tt~7mXmE}k)VNhz2Iz)BUAl%bf!Byi(?h6xt0Q0*-+BUD$B8=ypuKC)hBol-FLv*O#OH3HsTr`|Am40Wo$GAi#~N$P`gUO29xOa4_*=%lRF$tNDecbjIQ=P^+s?3vV3{?H3a#9TT2O$0%XfAlf`7(hoZIjJ!fp4E(bIdN{Ruj;IcHOwK$9|3RU*GB<Q@e0eT4xNgx0}?E~7kt{PPbkP--G0b=>V<JF+}x%^$al9V{1nOQ%gy)oW6I@OJ(8SzW|CZTVpwjM?ufMPBtN12LbfOS0On5X5vtKZL_BfKSWD&S5XB}7hq@soI-nbGP~V5X<WnH}C~A~gea>Oo5$DzfV&Dz*{ffs;>%jpHq;e}E;@C^4MA)qu~-B61oWWzr@N^47s+(C~!2pKA!)9vL7c6ARD|m?Eh_i_ugQK=7R?-IwP{uET!iCNltA*zXg82NUi1lCvL9U^sZ=OX}|$nRo<t&Cj5K8YrH-_7Tqk>7QmjqEvCx2{H@y6wRM$sd6!<Vz)yW|23Wp+GdP^^G-;zMj74<DT8&hkK#*RMkip<^!5S>Rjfx4qy52dZ5ZW#j(1Gx#Qu;uuc9ifIBmVA2;e2T!-6*Por{D}x}oM16=nA%Pbpvnj6i+Ri~@hoc>7j;gaeWXVo&OeoiTS!wJ!f914?u_bx1wEO-h*A_KJJV0AnAUWxa;O>OWLcSb2bN{ViYV9V7GNT}-q)$)nWkeyixXbR<oK4JTke|E?HbL;|pomnu_buD-8Y0NvOWpVOp2JTjv*9JRe$e%Vr68U)@g&9BD!L{)?z2v3&@u<x>)es2L2n6^F=;`F0|wA;txM4n@M=LF#*HJS1=X0N#U=e5xP5n^4J^|)cbx~P0E@WZ(8_(ehU5Lfp&>Xjk-B2}s}yX?M*rE{pB5|3~>wS6VrLG6C~vPl)AT$=Bu)Bf!aa098KyMyX3nKX+}GAd7Ue){n3+{!{9F!I7>A=JJ71+1`+*2u2SE){=NI*LgewLc+nR4}-23J!e~42h15b}&~9D0+8kn0zKAb~V<pnf{q8v;<CSZPdMz$z^m>7}@>7YQ*YO{pXvm=^rSP*PmqihYu@tXNu#;g{DtK?&c5k?2!%Mhbi|?|Mvx}8`A<0AIlvP;U)bb7R7($B0d(F2;o7~2PwT*ar|HLeU|t+j_`J}a{qso#{c3*?)!_ZG^`x{BWl*pgC>D-&GvF64Y~V(F4_U$ZFUC{e}2_(IM1z^PD;`Q1xI0;SUsQqMd@FMP#b7VXg~@IG*2tv=n(t;uq{An1MuuD$_3?aI0=;%1u0)jjtUbcn;{$#H<HEwF%hm5>YD=UeyfZ-{RBP)CEA!?u%1qNa@$)KS6(w;)v@fYgPCrkN@d}*KVzc^$cO|UN5QA9`3C1zp9ThS1O}wBfB(i;maMJrZv_0GttBf1N2x#%L%9HogW2M-$?RvidM7Jo$fH+I3fIkkRQ30?B{<8nn2a+wRb)B0ZK6Yru3N?fCk)URFo*hhF%b1@`FNUtnw(=pI*)uit{$y!xwN8T=4~!9;wra%W`NCVx3@v7EEy<ixU<LrHZTp)ut}(G`T%QoOK%(?O_yXbkeUusV_qon>hId-oU`2iVRa<tiHD`y!&o}we}JE_qKb`*Nguuq--U<gL4SZGK>jdy0bOx2>vW!+>}xEDRh$`V!iZhN=`z)8!#TSRFUVg?+=l@GD7png0M}IdE5MG)qJ+X~=Z*cR9br=?gKm4Tv;^cjmuMkWXjFg|G#v{R(uED>DX8d_V+eok7}^GV38_9__p;n(jRLDlA%B@@PH(0<TL?sFOBt;@n2n9;`vv{<#{zFy-z@QB1QydJRB+L>GN2#AEYd$Ee`WVw)`BX)5}lk=A)h47nGJO$P^~2cI8xvRWLxLQ-o~V7*=+P7DhFWtl~v6fzNT;Za^5><;?gdoV*_lhLXbJ$J3|2?59;`iExgjxywev&%~yhR$H{n5tj!^Q_i_y(+|qpxLuQtQTZB=&M!VOhuyiB)7pVxLwi=?@wS{OHjf+Bn(dq4}C_QmpamEM(;I^u5AJ&K=a5*32o=q-qo%SlQ70E?c&WAFowyVR_Oz#fBFqO!)2<`%q+IMB<T4<lvU2bh7m;~<9sZS)Az^<~4d6RijCF2?j+k>*)2tpl1HcLr&RfsDcJXPjr1G^t$x-GeU=PbO?L7@j8k^fE$c9cAx%r`wxOiw(hP@@$i6R%|C1aSO4FQuIA3QTMQYTNiFFtCWQv;pIQ$ajt`-eT|j3Jp{m@oR*gZ07vrJ#ShPl9U#1OKQT1n;SbjJHFYOE{g(E0ucf;x=1J*Q<OzPG>jHWJSH9nDyo;JU}}Sk3cGX&z~HWXN=9_VxkxGM)Xh#Hp%T?vhy@IgSZa|Z@CjOq4(M-8QpYelJ3}35SXC-TL}oP^tVLlC1%d$u!o%DccUI#@RWvt<$s-z3%VeXI+`KY&^R7f<VV6V`2#o^ori*dKi>saNbsE?GL+E1DHml5(+f+HK2u&mMrTBm#{exe)SrIg(x@@+qKT#0cJ|Y8^DP_w{+7r+lYi}<u_u%vJcTz!8c<-ZfEAbhjJ$E{t=hm&Zsw#<F9+kU_s*0&e^cw7p$jpjNOZ%x1AA$%9(jCiA&FnG}%bpMD^r#w7EaZLk6J0li?c>ljOMaIQdv~(?uU|&EZ{>ngAeQr8c)ZMU-P;CBUtCF|_{VOMC2q31!`0Wv5{WnH{Obsaylvw-kj2G^vDI6$m|0hf7!)W_TE~EnQfv~K&_yvpNg0f(6FQ*~I+0}An=274LMbSyIWZ}E<7w8dET9%Fkl2EV1*<EB5kX1Jg+PqJ0BA!M49&y*U_d}F9*;$mrm9t7m`0`I!ZIoqmWK#)v4lRVF#!V6jOn3tsRh~SgHB0@XE~TY4kQQB=kxhY2b%DimQ$IPKJ60%wM*sUfr0XYkOrg)(OlN52x%%IkXAw=5GX_=;ZRV7CMG~SIU(hMloO&cP+1@tN(ylrPKaeB6uPiw(P&jw5&;wx6B82whWc3g7&A;2E!9xXC`c`o#lX_)KtgpOLrIwQQW}*dLO_9#B=q7!M)>oRnUw|!sUhP)7s_*r=743)Nwh*zv48><1?K!z^b@TWEve&~5daj3HEBSABvFZhPE<4&m{~d11_}QQ`?c++A2;&rs1Sl)bUnbii8^n8z4Kw)$gAUvG3t{}MidkD{1Z!Vi=X58{~SBR_+Ep?yaY|hs^9B%sH&mTrkSM%H7~k=eln&QzcCp<GRxiJNnUs9`h9JDy)Gx$#Su~t10p=yIU@Ju_$Yf9w>y1pA>|tT!wBiR_QuZBfiObe{pR|5us!NMGHJb6r=D*}rF#h)Uh*~FU0xr1ee;U1QPPOV)DhLt0P%1LLh7M&uF2|fq?RP98K`ikfwhrN+l)r$T%G1?WJVko1#MK?fFbegw!t}!&}DSHDP#3xmiUVQB0~wet;=8Dh6RST%+jNS?Y$i(Tj-Jy#@9Ti*A@#7?Xb|$49<~Z;o-R`U%q_}u)#HC)=S8kczZUEE@$oqpM5jrLYJ|j!^ijdDmA40!iN3Z+zl*agc|z%_(8V7|FqZQ^5ApZahI2L+$eQxVhx!Vk=-}W^oG0ekifxVe|sgA(Hpw^Il)R_2PZEZAPh()YfU~Z3Z}cZe%mr`3xh}e|N7%&er#Z1=!PngG+Iuj8Ce$8ZU3er8HNsmZ5_1|3x(oVQH6wqW5mEzjyg5Fr_`{#ZAU~`Wl12xKw^P`u6eQ$VJHgjpfDPBD9gq|4Wdc<_@SYjKY|&dr!~1{4WrnWm7~Y4qc`||{Vi-Mmr;_!gc40D6Y|gvfr3cOy`2gk&-8dE&-8Q>7KDor#~sx)5{FWU3@4iNqOn<2r()CM3SiJKBua`T{w-lI=7nw;#l*yjVlWH_g_#)o5#dAv3tiEU`$1+{-c9f?<%|2PyTxymZuiTL@x6!6EPvlSmi>|YIsC}a@9!mivc2{R=||M{z8j!Z_xSpudxSAU{$BZDJC5A3H~w4CapdUZ$IxE_p>zk~uBA4rB|hfz{Kb9f67omr3(8m-<#&|tA%i<8-SMu!cf8)kx9&0u;q|N2y$of`WfvwFF1Kv&t&7ASd$22;jk>ZjWa#h@x_im}+t1teKNr1Tk((hBM&~44*I0$QSQf{}FFV5jZ`m8Avvlug2qE15mu~xgY}pb@Zf2P=_1oRJ&n<uH&{ukV%-sCU>dZp=;_2g~-#@~C=-7GvJx|a`tldrDj(2?%USC}q?u)$5r-PTx6Z_f<kbzJ)Q*)8;-1S?>?JdK8jq2wnxdNVv*LfzGpot>K)2aS#bJvc&Gqxl1Zj2QrHPNrTUSHo{T@49(bwXrrzKy#vIN2<GaD)pfYk40++3n9iBjaECcJH!u>+kjXvc}cHe^!3n(wpBp$L-(0R?4{W$^91_`aa0b@A|p#hL4gTon^>-3H%+#jS|Y{?S=cl%DN6No#UpB%9z+k+17o*rq<g<=^}<pniT4kM5T*|L5AD^ZLbkZMHVj0=~~M&B#raunn*;r@A<d;Up9loLTi&|{*LVa`8AZ@{MOq>wUqIBf4if{?I_*dzuOgI%jZ2GJlXN%0~=ACn+vsAyy_lM4-~`$a;c;VQc)PT@if0z%(-Tl8{6a)s}1TRjE3<<O-qO|=0Y|^5sDTx0g5aPqz=?N6$=Xsi5<rFwsE)r$oigq4q<c;3lC?(_FU_C^~T+JdE;%4NY{iz(uz$(h7brH1N?)`JkU>|anOZz{gv)po8#_=IFVURA~&KU(UKS(1i;$<m^)mTEsJU<S1Ecp`U7M61dV2b^vT%262^0pIF{$Av=WQFO1-6Ehu=2*DA@zdotG!}JTbW2aso{u4E9bSwlL!d{6GjFSRl6ibCJPTMB9b)oKi!Tp-9n$BF&6WV3o(qD(%9+#f(NclcIpa;2;8Iap*`iuU2TZR%uNo4kkWrM@`kltyM%(i?Kqes`}f?^=j?vzsQW;zT0FUiGJYcv(`TarSTI{t9{xhTDIaV$flsMaitNKOYx<=;|ZaTd8#)H@Ncqy)rJfQLWFa6%-ON+OEq|X+lEgQ>tTFtVr!D5X?i>)CY_i!o=>^B3d<rf%EG*{kl02tHz2B#8A+x_v{=+dZ9MC3QxDj*+)WS%hh|m|Aw`pz#Ajx@RGh%pMbs{&3rz!zh^ZrD^+Zi7SuCV`^G0^dma?m8<%ub2daqaV=89z!4Pdi2vjc$%YXaNdXi!xVZM~Y3GMNnqhWzZ!&flmGmSGIzF)bL{(XsJxY+y8$eq)lkBuf=&w`I);ZNttky_vV8miL+0tzP*YpJVQ1!+(vj+uK3c%+WVO7^O#r5w`Ya*bEmxKb5lOV*J|<hA#Q-Iuo0tsI-<!${GP60pmab93GPiBocW%AV*0=_YQO-O45lAB()eZ98zH&#E>NjAYed11O_5Nf&ed<m`KjB3i95c$uQZBS&o7RtLrm@FsdJivpHc`;p*jQl`wfMj&ZRTH`WGf1rgs!yu__#V%fbw0fk)ogjGk|HYjlTgjRb^YEr)(7At+6lfdv!VZUndS-xP#s;%j`G$@$Bqc=7?%R4KG9rw0UIp7XT^~=4>8<P^#@Qdtn;~unu{tQ9$A@}qGMNp64TJSt#7~D6=4P4P_<PgkLL!zmnN{N>$9m|z-nvrh|W8`&Ss{kAIsv(QOa$4~k4b-e8UAV4?<$f3xTxE@I<5E;`dGMb_%@s)!0iCbQZa*gn*(VTzwDKwj$Ig~tiXs7{<HjzTy9XTGdjmOGSCN}s6>zPUgNW$6G&sDm!m5=7Z`Vytgjj_{-t;;Lj7-3^RcBS1W^)k7d$iVVY@0n22XL}Rjg`^NO5eV1@c>^Q_?<6cg)3HncKNue4P0K4C-RU#&nB8aivji1F_jKS9g<UNu$o$g`y)-;;E^R;NaXngA<0^!J$FhPi3*$<8uSjc1SVJp=KnizW)3i0v_3w2H@11ZaY?YUgqn}o)R#YTqDnUbE`pujud55r#3Gs7JJ+DTX_gOZXG)N(qeZ8)YvhsRlwq2|X2m5ot-yw;nf$NXZ0_%y+BE%=!jk3f#OBlQFe*9j<ox27+p|v6pgh@-y)8P)x4c_3CEy0iXKcAeAbAr_RgyNX$C><-KDKU$Fl^{wg5!{G7M3ch$hbBhQ*&`^xJ5w-yS-qH$jr3;zwokVS7<ik-#64B;qm&eIvpcynS*ncuF5s27QIpmbYe|kEkvwrrVNfZa4X}-<!J3Z+F1Mr+9TGb1Oa)*M?NaDmYro~^hXm^)!nLo+UPkZD~Pey#>Bp%mKu}N_c=YHbqxLxT(ohgt{%V!XRS1onIMHApFv7=3c%oM47dSzYbzYPM7}k()7T1a+Zg~QP&QsjgLM8^v|1sE84jTB^XmT>JO><Tf5)N-E`15~ZO&<Ft#g`#m20$(z?yg<twwrwf|DcTgzzR2iU~hp1!<W?@S*{4Nd#nrFDZ$z;6tE59V)61xIn1BLOD^3<<hv>^?@Ey(Ulycj*yzt=5S*slv9DN4q@!giIA1ef%n0~0;3;UWe%`PN~X?Oo#!Q8Y*&>pDw0VN_~nWpR0zcFxtAvl0bieu&AWn!kLc?0_(nLR28@YjS;B84Ojy8ad6y4A_$Lqf(y9{rz}B9P_UOQl1F4`1@2cdhRNPMS4MUk!+x{h=nJrC3Lt5pNb#xB1Hpo99bAtPevl)OQEbGC7*j}nVt%xO3Nrbg9=(vTo`UW7NhP~7l{BnEHRgXgcA?c$Y&{f2N%^rw3@*yR*5p<Onz1C*kkuF1py(Dm;MkNf{k5n$Znd2<)Jj53fnq{>gIX|iEbqMX&R<=eBwQdz_vfh5Lj89+q*VUVL{1-(h+Zrk{I$NFT^^nB|A9I)NI2<IKye8uMCey?2%->HLFjQy4TOi3+w|;iR_FA@>%zOdTi-kbThs9!I4m^v$vu^|^@~lM>DY1*NA=e%&nELtfTSkh__3Pf8g?aj#fR@SY29r71M8m^YvVWeUdDIPd<Ycsv0)@S_u?I$0QgVmRzLOZ@hr(yG-){OdM5%Eh0`JC>u*yoL3<;a`MP6r00$zI0rzm7Q#!FQMlP771dpKj%2vLGOMIazMzoTM5V!gAij|}I;xi$r%P031enZo9R!0hm`YR5ucD98!vFfXNzfmlK`%xxe98Io*GPu|*IWGASih3nWRwDo9{yo-B75x@Az5|T-oVGacqQ|$)X^KE9V{Wgv&_ORZ5sq*Sw)s>AfC*PD<69?8ba{7Z*bRx~mQ;HOP0Ne!})W0AI-n@sa`iz$RTXt3@m)t=O?rV>S@@rCAk=*Rb=a>N7620`JC`;X%ehlkI=Ep0o(c{qN7}{jg;>g%d>x_!95)`+s#Wd>3QRN*@ao1_)(LfuRJOYui3?N0~9l=XmgIW1Tl}76j@Dm<aBZdg5C}mM1%OvaBG$3>~orX045U?IEC|6rRG}eb}rm8T1A?cXjhZg-qt@7U@=YVRGsPOxazb46KF$^|^RwYcx`8d_zUy&*M-hUZc-4)K$@55KsHGnpR=)v^J+bXjdD0Y{Y9pAg74MQgsYB~%~^@QO{Q<VdBM|j>SeiJM5@M*!Fb}(J^K`k(Hsyw!-<-#zc=27Sa!3%XaF~b_THiMwxJs%+)I`>KQ*}F#J$nD_l0qMxkJta3pJD?;6^Q9%csP$T5UZ`oAp$t2^B}*$LRNdS>G<O_(lA&uoxTG|&M8jJcVlTA&B(v3xS7S&<x~n<(C^2qj*-)Ktn)1n8BmMALig@C$&6F{Tql@@^LN{#cqMjc|Q|UWiEW8lmDl?W0R-1Mz&M!wEpYxknBV-#4G>3B@3NCI&P1zu*j@e_?(I4qeP19;U%<>5)tQWsINE^dk&=DUHr9v59CaqI_W*~f?I)-JBlq{!|S+K~=!gKKCi#^l$d-WP0?zDvDgb3glf%qE4yCwwr(V;A+9N}CZm_iXy5?dXHD7R0{RdsF8@4?y5pDGG-)|Coy#g`0cyXo=%Ld@Gmd7%6x5-Xikvx#_pj{HD;Rz5Ps+G}LBVhLNIsY-ccfs=S6UP72*%v<$H@ob_`8OK@~DWF~DZi{;<AyEi9EchejRlRv{3vZ|3wK=?#6321iwkOf1Eu&hYi`tIc2PBX|gEY<$AP7~wIh>uO3Nf{Wj=w!5en>$PJzC3)1B=~LbU-#TMAz7T{={CE1*H)RF;Pgx>?A&}F~pU3So;w5_A)-8#LerQots&;N7@xI5n@T6ln(%@EOkG&W+VOrcporG<z61RM6vNGYYq%I7s3+k7<z;Mh__#}2aA0U-<ksTSNj0yhd3|5O(#aWTjRvd)=7P7qqDl#<ez$*b74t2XC@QoV-R@Yv@o_~tOZod(P4ups+ex*ZP;+?-Y=s^<V&I3he&(e3CJXwCIT^+PA)BG6ah`XzyoaD=%?1S<C%prZpX0%aX>Jb%*@6B@NjZ>wBvO*XIz?R(T$KzOROu52o!XZd6GolK|+SGN5mFfqjd+ggm`8bu9--vyt=d6EE87o>mX3!Kh9Vc0M8OUM7@Axds>45&Y%C%Ouemnd!S;omN6nJxqKQ^f~|Y`ajtwbJ_D-AawA+hh9v5@(CjwdX7uI4Hcz1O|E3w~;E8JgC2e~*hK&qmAEPqz5Y{qd%ACS+J7l!}%9w>Jk8PH;%_8s=4VA_7q4~YEh(AxlW4CkgtW_plMP)&=#g8albAkbU&$O%b@U93|FRtnz)V(mUxRLCr^l$(&54T;S$?tbA^({Q)QrqrVTA~grXj!igdw}uqB3XFqb|10>k;*KOjvl};jkFVpr?_KxWSL)XG=BsTH_!AYcQv;wZ-|fy)navn#cO&R2(bY?ZA~OyG3BSdq{50q{PEc~my~|wlEi|k+3tQz`Y)SZA#)8YZDbE&OxilVWo%Lx!u5cI{8APSr0|`vKM2U{cTkEE2Xakc{tPfFs$YtT2)rbD3m8avZ7GpQH*N4H@O&y{Ra?{MxqrpIl`1yH&mA=C?4a=u1~=ym*h_dPW9=;LvL+m3vaqNgjBViO2QnxR{GxxLET{uQ2P=PDx%1mgbRTxxv80GDQ<e}^%+x$R<e=F^^WC0}{8OI)&}hVni|q{P?af!+;c(f5s5d<10Ko6CK-btyEcNTfP_Bksp)PFt$P1q;s;#NIqCz>Y$SWA=8~sHUg7Xe6w60i7DvNht15xcKZtwW?c*g#*^!rn(7e$RsPk2rB3csg~ZoWEOF;W*PMs+ka>!y-t@ZGuZaziZrPxJt397%AeVysEdOMZq_`eZ-Xj!GnK=$Jm8dLQcfZK##}r(!NNM;p_oqu*%qFdhnn&YZ_dLKl4#7K0Xz`KrqPX<Y+~VNH0ZTJ_~K@yw(j?Xr|eu@+}eKd!HS^bsrAfCtRuQfWrfZ=kl%($j-@02bbcX842o{s4bnLkGPw0elWL2PBv#hZfrnLxU~fIwKJTBmx31$2X}el#g#?*YnYMTKUQL*6WC%RETl9gq;fk*w^@S7TX_J2((ncCFo-g+X%1$(c>GZ@QAdq_*n;ddkQ;B1!^72q9Yft7Ya|J7ri4rY%|y<A|>FQERzKi)M6^VItGt7MBN8BI$W-d9h4mzIM<h)mxy8fydGVy){j;7=Lor$fao>=dgm6e3p|Kj$r`6vJSTqnchMIpzZ_#j0GFMgNj<Rx^8iQtE+6Ae7<-G|lui>oHvA(NeYk~1JzMf&pbc{3u8-=njefyy!w{=};Fv-=qfQg>V{}(qiK2c8_lG`Lj2P5<`6ZQ5lX#zFK=>@sgWYO7-~Vi}nGH3oGq{`8fT_WY;u+dj`=IucjWm*`PMY|wg}HhBA*4(NHryfX7*E)D%q$rId&8?Hu*BJ5jj`BcxOY$5{|r|#!&rO+v@gc>A#l|qcc2Cm2F~u?3IkBfrWvV<L~H$?NZmNfg6Q>7mDWryggW58W<Y&TW$$2}hD4T%?2M+2wLqio7;1NXJ<KE3Avi29$1L{qXV7j52g`^?2!EzveRi7UWIILtA?2Lyoe%u+^Z&Grd|=D{`K*4`ptYS=hd+Mg_o(OsUYGh03!isPU`K&#ixB1Ed}S)|_p-m<^ItSA4ezb92utXIWK!2F&N9&>!6hF+W~T6HbSg!fE6S_aSV_k~^%BE;^n5EBMi>ZFXZrQezr=PjUqGm0#>G}jX?>ms1hNwV!ANAi=ErSPHzQvrPTg}dh9svj6V=Jd1uG-Lm1!{u)l!&xEf-a@B}#i+K50T1<Cb5uscswkdccK7C7Bu}Y{WUSYg_uSPzY7)k;q6C0xVSeL>)lT0gq899DYwEQeP`)c=}pSGZl9=GvN7JlW|f`8Oy0zb7b#3ruk}i_P%!1rB;W~>s-IsGc#yM2TWCI;(G)&haw+eSDDVXA6`eh8K$i2`x>p;6C+5wul?5wd&Sm|-Ya3$;z7Qu3Y`-fJqwhZ9CLOG-$yC#;fm4bpsrs@b_J_=*R0Mn7CTq5%-DQXY-Rq;<_cb#=JqAj_kGq4x^NOLXvTr9k1nyR0u7_p`XP!LlBv;`OW~)+$q<18MfR|oRq+i^)uO#k3yIVG$HQU}v=>u}JL)p>Q6%-2Z3_h{Y|4<Luo8}(D;gQYWEa=@YuFD%3SUo3N(9)X7o>jq_v}4N?Uat&+x3;Ybo~3A*su)|?b{dncN5WqcK2HagAF~8i(helf5u|?k?^7~qng*y(AQK?&UFB_E}a0%O9KFY0`cql;2p!SkY1QSv4X9{VX%;vwEgW!S)WYZ{|V||XS7otH=9<9CKQV0rTTp6tUG+spa>k5A$qT|aMC#wWiTk%|HJWw3WM#riI!@qnDnv_=plW6?DAm5GGv8S(!t?A*_{ud^Q^ZTu9NCX5h!{IOnfSTDAgiesDQd3@IN|NOqdTcewc~@Lr^TP&Dc`$0Q~nnM%AC9mxJlF#N+reJZN5sb9?5r!=o;t>Ne`SBa(1l{sb~o`5_3#oED>K?u_<C*1BC?QpaLeY2JiFT+dk<VTgK?lq#~$7*v8WDfsFeMOT9t2hKAqpx}W%Tq#omklo}jY|SsVY`BP`Xm*AyFE)@N0xi!JSn|YN@Jtr*4;DUzS#KzQKJHO(LA?!8a|k?JmARQa(l%%qO5By|Jd7;_j1Jl+3*f=_=?R0*&t}T>fodjf_z2z`irXMS=%|%V4bySpISYh)Z*@1aOz5J?6?w@Wk(wbO?hr3U$ND43$RN_-vC88vd@4;V(<^0x>b#rN%fA11IUCU;9sx&+xW1{gtW>oE9<8W&r};v6@tL8_LEy?>1Sr*PX;7!h?Wt+ux5q9hGui1l>~tL9Lu3b8>!KV{nBBr`ATSWBC>t=baWBfp-$+75Sy83Eg_Bol@+-R~Av-DsWsz*er|fro7|`$a4Wt;+QhafN^&+D;I@T#Amc5Ohq(GCgHuiylea(}UQHfy}a)NF`qC_ydALFgu{wI%q*#{*zX0-P#Rt`9b*2X9ZVnIjum=x}#bdtk5H52orxsvM!N)=d<ssgNU_yK38_M<qLAHi=U^<kpnB5=t_CVc_-{y!ME1>dvZU$Ylf?$6P~Zkqmgw&(<d#yeAMvP~zX4%7qOABFi&Mp<1N*c+kB!`=FZKI(a+bnrJ~aO675KN)LVcztSTGaT$G0$HhvV>s7ZA0TW)g&WIHr5HA5$RQ|++M3zuZRD;M2}c}5LU+RY)2mX!lNN2<_N6gBU8L66Y#J#(*t*{@7OSV@b7CVy`T{oDk8+;nQIiD<7)pB6idSYHN}2@d$~pk|9%-#$?O~CSgl#m9w0HPQwTP~7OTr;muZci|3vKR~73a&#2$wd2HXH*0&A2;HBg1q-LB1&Q?hG#1wZx<rR)Y~!YD9#hq&f;JMn&BIeTpdYPQj^%tz2$Hf_qU4UTX1TVYeiiMVEbW?mdlR^*DtWaz_&o*y~~@xYQN*?e7IXh~*buBdj2w#Q7;_MIxVydKAg<+&qNSJT%t=*=eofF`dgA*3A^ccEb+-T`OS*W1%F{WF#U+y2b3osU$t%j(+9OUB=)5RiBor*1O9(Ri&r?>;rGuyWGX^6k?N=KyCBHh9TP#5FR3zC<F(?Nr+w;b#)r~x)`}gu0`~BSf9%@`|N<4_+I~9vv5UDNpo@YUw9vD5^k0iUo-Y<5nc`?7qv|z31?DnIEM}6Q~2_Zg!gLg2$wxcMxENvQh(qB;cy{D(6Whsj)Z4Mf#*Tnfgq`~*A*$q@R8F`g!(v#md6<4%Uo^1XO`q&0h!kdcGI!1QW^VPpfIaVgKq2m9pmhQZ->x2GE)@-xo%KnURemh*RdJxWehBHKZ;uY67%7z^iGECF;}!gVb9P{k&>^3imm*;t2;D5<PMiCNy?ueOSWSt)mS85hEll&vAbbIq*i!qz5>_0xtJAURhPjXRUdtO^-P3T7nCGc4IH78>MNtwIVKmT<{kvC*_7(y#qch7J*w0~xO`0K1n{L8h6c!xxu`U<6D*ZIBaK@!n%A{kZWgL;H);WdqYBULGGp!GSTdZL(Quew)p|JJwOM~^^!$bEO55<~4_TM&S<O(wd5aWyM}ArVzK}xEXHJP8(3vT#qhep{v}HqU+_`Mn=}^B{ryV;Oua)2Iwh#d(kQ|ZwpmSC1_6`dA63U1d=V>o;N{mt`NGUtj%8*4G5neYNnpG0G!?1%|n8Ov8^Q#00Gmc~#3bXufXv4cBGR2~#`7HXM6&UAO3gcW`m)vRxFEA$50FmS?7iHHAF6XCG*pgY2wUAr8M<>znnMEwC+5%Qv^CwXpoAX%CLHL1gipj^1?uh0<$?uhlfVGUNf>bgTGoiJiO(RqQOKv6s=#euP>SAx%K3^}O;4F2C4IsuPa<a=|pr8U4%yeGyCEsuSev|GBRFj+xpA&UaEbPH%{QZz90ut|%Rxrlr@tqn_H!9lrA4E(YFzN^X$}BL3_(DYo`TO4fXFqBxFLWKWebb3qA7Qh{!LtuW&D@{38Zgdl5@#pReX4Xxp~?@lQG?)yo6UvD6i~yRh`e>^s!CPXKt`w-n-CfTBn|-(Hd2CvE`Pj-3R1?xOR!OHWb;>=3GN8Ha`>uN`Uw?{?(MUJK#)$#x7mEDR+|ejc>^jFz=M;%=Itqvy<=F0l9nI3+DQX4(YI9S_8&FZI$N4M6AjGKGh>MGq#>du_%X|Qq1G=R=UAFSLkjXT`#a%s#KQI7Lvt5bdT2tg6%!DIS|~6*qn!*&|I5Z{1X7<~TmQ(YsX@NT70@JOq)_^;J>e~un#Dg(^IP+afSsC#CuC|o(D-h<uPn=tff*FN(=%qCl4|L;iE4|UN@kuAqu(E<4tYT|Bb{emJ<IAfK;W7R>OAY83bUP2dRh|Xd_(;p)O!LBn>H8<c1=-RBd5d|74mIE5pLcj(gmiUhH3;@jSJ1EFZnhB2PjWo$Yx`)#~a#D4DGxKyF&Nv`b^u7{&7YCT3*wm)EC5RSo`Xr(;PucRqfDc9VZ{$8;**vxE_1HHk+N2j21D1gN`9>W?7^Taz=M7eRah2b&FU<ne-f9(Vh^fM@PAKUnEP^T;`0r8vfL5aIPlDLjpOD;cw|k5tNAn4hgysD<+Z4*yY+j1?loD6QQMd=1}V<DM&LHlPh1X$O1&~i{=<Vx&*Dz5HkG|sSeI`@H~+V;?}sr?V(9_t`lhD_6XZLWkTvyH-PhfcamNJk{iE&!!A+TaoN=?g0k$k()Pbbk-Nc&${^zhFJ!zC0UkxUkd}Uo7}g(_E;$#){=rcg>rx&pW*k%{bD{21mezASMbD%nG^Np_YXD6e&Yp1>1x0}im9SN(oNI)hkP;#``0g1cN&;f6d02_;3!Zmz)Q(Z{Xxc4Vp&p``DHJVeubBRthv^iDyCz(Tv|cAIn-Wg^&zD;lSu$x^aD?kyKzhKA?}#$J%tQJo?J)fp_VrGwDv7u2b{o>cp!tkMI#VWCflumq4>Cm+U2($^293x=WhgO^TPsHgZ3MjiFCf|cL(_`u%;+6#(7|}c))3q6%zURMePY{r+iD_y#d`%~3LW1!#6VH;68NBnL1s#kYaPh8hIp!tK~Bdy&;7`6Q0N%S2j;j(^k==`B-JChj9dYjnm&86w61`5OyG{Vo9W}|HlAB#xWywbs1zr}TJ_e&BU;Kc$(y7+9QKf_i^rZ}O;M|_3tG^ZMu<j!v_#Vfao5;a(>i5EJN}iDBn859J!Dq>rLd@D3l)#lim0*%yd3-5nU}hRcdn5$Pf(n8FE*j4ED0ugcVLCH!3Ye!AoFS_2tY4l53)|#BhxGOPD7=Oiny-;>Lr`FQ;)?9TFoo!qVGpK^}H6sPp^8`i=iAsR3$!O?j*l0;)3H#bJq}rBP{G!x+faFj4W^%;O<_a=wnvC1)hj(6r6{ljR#{`ClJ#Py;v>)qn}!On+RK#B9e_$=JN$oJ+s|PBK4;l&iAsA-bP`ERL26DpcNPot8O)caHU}T$R$<rrXwhYwhaL(>5zWs-H*ji0bfDLkbp#Ub1;QAf=Q?fEh=#v)sSu@^B_G5dSFOqb@R15h?rBLoG6tU-fFgtm3N6YP05&ae%LDPxL-a}+|9$QpQ5r_k%)!|sYlzE-cFDS&-Lkok$38_W4F1D<qFtY>z}pmKVm&R<*mjot5lMz^NdY1AS)euPE$jfJB>*zCz<+IAr%qn*lk8jmks1I_I}JZB*uG%h*k!8TV=GhtG8T?YaLF5jQZQYgQT~w>*mWk<?IL!S`D`Br%!oVRW_95KZ89OeDvGUF7eYFcrH)i7}N*f6SvhM8DoI2FNdK1IRSa3CH8%nJVu-UtEDZit&*-f`jevA6(F@1j!GmW?;@pyGHO-4t9mv&)Dmd{3Wi7iWGB)lzTrJxi_Y39LZfm&<#HZY&{9Q{pCE8U(onW!gaTzXIb6HTen^0vlOTJ3voyls8L$s#_UZ_rWGm8_I~Gf-0-qxmxzLq6xrU_fvHxWR&IcGS_pLd%3u@|W+9ABL_o-A<v0<h}UxetH6RngUwb&#09hTO#$vhpV%2;v2pS*bi<1;SmbBh`;6L>`ccRr;AC@?lNY%8ckW7<-=+*4s?lKv{QbG<|RBd-#TnPSNPX*%nU%W2(p&NBh+IK`Pp&XxZBQfng}wvchZxQhZ<L9lh@?HopraF8qX4&o~$6s|C3)hLC=lj4WwxDR_NGkW<I{2rz5vKiD_W%(ZZ(WE(nDH-}Eg#ZA*b4GV~*XHO9`r2$yH|K#S%E!FR#($XcCN`}CEApx0@PbFJd97fMnyT@nJIr8CdiXUUR2=0wVu4Ab3MziHCw0Q+UEJ7)jq7IAXx4jRTPp)9irDZ#K%s^(h%bYo1{ri3xg#iy%N|j5f2CU4l^U}^`<qy583WWor!_o>_CfN1b4fu@m&&|6qa3|mtT9gX14pXW#uTRWG^zkmgO7N{jA%xEA%!K*pUJ2^3A7h(?k~s!<Tx+3Mg*!f1r@)Tp0rS@tY@N)QH6NeX+WLzQa^{K-9UUuV#ITAK;2azyMyUer)00LIgp(=(Qtvbi3>PvYfZZaDhP_7JI{VXYVPDRXd29m*~$LK2#xMR{%DNwf#^Xum4vwCu5a3RG?tI!XK5(URsqez5qd~aExbZFwn(%Hh{8>tM8aKRot%hz>YZ?C*F>PcZcN3y*)5S=i<GOr*0*OsNaLcs>WY>xY7~7(rFrkkU0NbHhxihh6s=PrH|%tVn)(pHrL{e7=Cpu9&JLgIqNvxaa+V`r?Iyy82otwO;LnWAifmLV$ph(Ok7ek}Jt<CPHkCGJK>L@@IYWH@6NFq9C(UKneI`ai4#!W=DCV9{EhV;-4|7T;^Gl<vhyVTFn<2nMZP^=16L>(mlo_vjDhk1ZuF8qFoeU8)CMmjaG^#z^VihNzI*Sun4aSzHX;L%r^Z(sWrHThy8@AMogJqFc@TP^9^}bT8ZL4@{mReyAaMRLr<t(+~G`Pei60QCl8XOSs%?=sZ_3eC<sA!Po%p01d0)3LpG)W7nEW{78AUXIq-wVTNNFNqCOmXxDnvOA#U&sWjrOr-D9;2q*FGe2^><DAndYGOhp$0)vVNXV%mQt^yMSXPDCcAfB1rc+d%td-zomlR2<t4)8S#M;y1*a(#6l`ox^tmE4`ne(qV78w`sBGuD5aI#}cnj)-rw=Yx1i_pFzO532={N$+RNBWyKufJH4>`6+D0s>SYpPN$G0UHIg=)2L)!^+W^Jt>Q*t4kDnJVG;#SRcrVJe1B@D`h`&-0~|1T9sEnVVyQcpxFCKpXs^HN#2Sw*2DqLOX)?OJOH&f6t4KVnzhy1^$@pOTmdi0Z>eWqylw{kQ<yg;t$*o_J$DuH4p?ir0eFNe@%c(YG`DXMaU!JigdNB8&-rnGF!m4qrami^%QrFv8lTX&3=5VO(ie0MKg>~;A=+-5f!0akVV#&$|j198n@-DeCdP{N)XQh@DhiW0#hb_+MFaOEnA>~wQBcESXZw^pXvXb>@zh1m5$cJ@UaVF$c7F5dPT=LV13GJs3ePyCjxI01arek__|-Ig*5TmYrveAk_EBM_^MUQrROFD^|)dBTdgAFMbiLWrIz%7RX-wtYWV>039haATOb)Qf2x6wGZ<%iEi>DhTo_(;_{tlpCH}>Hf)9P<XECfvw1w#3m!!~k$n+vYXHX-Pz1?kLZAi}_i<qWBic0&?ddQD~z<azH_U3?a2wmS+8%pl6*>M6)SXKQIWV3vlg%v`TSgY)z{2coGI4Bn<j%iT`_^!Ad_o=wgUZX9u=$azpHrMm!J*q1`G$BG?`b28)%c<e}2ypFVb@Tb1Na*-Zaw>|-heKOD$&n+RCS~bwpPrYNwixLvA)pwf!o6?O$UGGu2?{l-qZmu(%81PC%Jf^yRg+)oZk2WbsB~SfxcMCm-7hV^JOI<=8j!l$K<qHxVP^tA2Z_k^f&qHc6O|u(<<RLxK7Ww#C1z9~w&Qa8M@H<0d(T&Gpbf*or)y)e-jHB|sw)=Q4=(AS#f@SmTBX`l{$*WfXiKHqbe~V`9-uU#)Sd-|j~Q@xz==+U?6i+VT)OtXe3dVLn@8I-)y-hAHVw6Jbza)wK?|+o()G)7#6N6K!9Xq$$!hVD+=6<hY95H<??oo?AjJInd&yTPX#Dni9pp7K*Ciqmp|gw4LLVj4!<9nnsL(LY3RoAc>s!eQbYeQ1U9lJoZ(b|y?5MPzG3Jy6$=zvv42-fS3*~Y{^+Zi0*71u8e%UQiNa5V(OeT6r6ex<qa7ph6GePqB;2IEiuS;88o~8RCdg-o-6gB@I_2zFj^nUHxVb4oc`UdmvZ_V%(Ql%+C;^7ZF)Vw}E@x}u#SabsJ@02;8^GkBly_(1h#?0P-g$U#lUorcwaKx*Dr;b^GVc2*o?hP4FG;lblCkJR*LuMn0+g&Xli<?1*KqPjf@ZSH%f7H~9k4TGKnw6E6IdmBQ;-JsGhgg7i{IkqW8V}(V;SR9XJ6tI1ht;9&KLCeSpo0jbRh!%60v=aU5{3)(yPqL*LN}v%_ki)L2{DAw38z-Y{q*b==-Red!U(+bcBV}uIFH#o!)S7Am5<=*mrP;?7%h^{IZ0wF_4`l`43uCZ$X6q~O1{6?$BH)b^iBC0LYk^4!g$ZqM+#%DXj1_W{AZ2UKElzuu<~p463Cl1TAcejMI*ngal(9VD;$0a3(qh=Kb!MU6ClR%jeD5i&zKDRH8Dl*N=y5e=1%xAT3xHD4?0f__)t+Jg;%_mPI3TSLPHMve$)qZgPdSex|YFN26UIX3<~k!8+aMoLp5vUsw*%~mhT><bXwFUhkj{MClh&fo`ip8Ui1w#My0^I=v-pXwAh5iq3}iOfWUwbLFl-cDErgmFKr9Mk%Mj5mr6q-gw0uU`6-LkV{?a*Z^$J$!bBo_T8~PioG=ie!^J|pBgLc2|LP*wCS~0Vh*5BRiise(ls=Ag{>X1f{hu7{GwL-Uc%qgk$S0rv)06mf2k|7uKUdJjrlXI)GExC_T_CNs?I{#Sq9r*!8BZPoHU?jXmC3&=@j&X7G>=RQ69}MSmr?g7V+G)Uuu77?grWBfn6p_R@5m9=WxkD)5fRD~LK_ye7)r8={JfiuuSo<_gv5#aXO~Z8rilS!pf9x98?u%FV>wGgBGOqK8o>F#(ht#4>OopWeYf-h+7_3cQ}82=98RP}B>3lts9W8Uuk%Q!l$7rRiC`E`qf?IsoshtN3|4a%;#?eoCJ<3aYZTXHa5NPZ^P~K#X#r<eFy$~~F-Ln<tUXcb8UWXBX?w@}HF6fR|CP9)%ipnO)J#8Et1nb|O2A5@ZxE#nAZV=l_~3uX`!g6#Xlfm72tmb+7Jy?Y9eHFuOQe=e-2FcqQdSh4QdX*9J>~6euT%TD8#cOE78Vq3)F&a(o4s&TB&$uFB_QhI3G+Az?31wjFl|UFwe=1q3Kt+s2txg|OVnvYG%>q#tMy`RGPA_vF`N|lr&$EWvS`J$GfRm*#zTGfGs=C7YtN*x<OOpZ1^9_21Q6LzSRzu{6?u~5SkFe8T^s23M+f?IF_It|WBA~r6p}Hh7oRLqPdzqJ1t#Y@$&(h%@_}mFcEM4>F0XQ++7+!rV@1UImWpzQg_zut$7IWZim+1yJW=`lwi!pBkwM~`F7M}mB%MW<&+lks#WJUq*P-`A0zUq5Y34B1Tfi9#AEWTC%e9GNJQ9ibAuFP_%0oP@5mxTC%j>ana~YHP-|qB`@ajp|)e|8}Q)y|QfNCdQNLEa(B@))9OF%#ei5}*O=-L03o3SEOV<lSt?=>G>@wFX%6ATC0{xd7G!oCUe?}rqGDp(1{=i$mmQ_*k^X6Pok#M=%)UfP~dA-cD~csOM~(1N;u(H9<*hdINeCHmdDGyrW?sbuKBE6MRIvt4Y&WgO@a6=>6NZH;Q;-PHXltYw5O6USC|8khC^%8sMX1t1`0r={&UFcP{TB9|Wy{qb_i>foj!8{>gnzYGU36H-D5DU(RiAV`>5Vu)XAy~_d=7xammZb|V2lT%xzABb>Z=<@?pFy*d|9sVH-gJ5>!IP)4htHY8h*_m@7VBLexJu8`6ik+d+*d5)>Jh7M$Ok`k`Oi~Uh9`J?_lxq)gdbJ0%RQo(nUmjLEO?4swcIUXud#4`hAZsK>F=6Cqya%Cg^_Zwon+MNRzCU(+nKh&D+P2&bL@)7yuAs1;`XDq#VPLbWpl@6z1~BNx3ny!me9F-L)w0zf%+b1wwt@oEh59l^bu7*lyhaFP1TOXLpkCc7^e~)@UUz;!7~Ae25@b~J9s--@0IY}EerkjS?;ILjbfQWL2>OuOB++3KVH`#dA|(Go{>saGqjR&9g@)XIQR*!4wxqNuo{(y{#2dg6S}X+v@3*Wg+}Do6YXUA4M6@x$H*-pO#Sr(#nXua|e*c5HN>LML%d8}+Cu8iTYzrb*Wcc|qSy}YqfLV4WK~|=+f{X7M#Qvd@U)%~#u9;?hY4!~q&pqnxGy(YV<?Tm)X><w&o|em&(n7Bz;;?e<X7d4Bs{n>U`#wE93B@bJmxVesx)<Y#A+^X*;tBKEv29zwkULYou&tGVq%+dl#bbCB53fXlox@PZ7#&${Mo|t~q2KHAx--qa#@yW;N}osg#km3HaLofGp!1x1`YGv6$M4QLc8G&6PRQwCbSbWx#Ly{pPQv9px?Z;Eh;9HsEHNRGS@YEQlCbf<*bBT1%}=*PwAp(a1fpB<4txf@PsGB{ovqD>A&g>Is`*DbZNT#Eu8C1%{l{U=O7i08H*DAodd#2^VD52ChRW=#4My2|AbwhzG?f`eQ^tvT5<Prt7aqaf;NT-l@KHqU+6uKOAp=#@l)9o6=|m1k{qh+>oSI9rK6wxr7*y#AS^P}yRxZN=Q0Wm|wwKt1fF=AeZZW$Xi{@D<4&9Hx83V;51-4Qr4AT&T$di=k4hUwF)6)n6*X3i9D&-ZHkSG7`S+uaABpoCisiq`oHP8=fOSozy%=)3NcVSoVUC{7%6(e2c5ttlo>Md9rakH3&3~bRE<ph+L0uW7s31FW|p0&LK91#7R3BY9m2m9bYu4!Hm1;bkW3sAM3`l^SW(ru)Pg(y3iRXb3G2WXG8<xsaNl<Km@)o{I_`uYpsjKxfoN2o#2xfd>TjmWw#dq@LT<3OBNSWx<u^~yR9M;Q3jjF?g3lN@O?D~hEXhjKR~iOmrT0C$IU@Ako><8dOSJ85gtN&U*FCzc_(kQS$}ViAKo>h60Qq7YOKl0j`E2+F7t3+8JpAkPCCy}ws6kG44d0L7$S8WC_}B>!A!_OCLSQcDOuUZ{TB@%iLj2-9E<=A=ac{X}a)wVYk(46Drmt`bvolUm<OEXaK1h2IbS(`F@ZYkGJl7G$O<7@#67yVOggoW-!12&h2c8D=L-MSn*?@TjY9yLL}boga1lYRTy=Z+)ik&pn{YJyB`~>PpfAI*Z4S(i_Jd^J^S*tRh$BxETf}rGUr^{^K4C_>0jqgnNUca9E2E_@<^-9AMQ9!l~L*2J_Mi1u$=Oa3?LG9UJV!W-q>Y8YcpKw?Cmf(nsMh{O(3ITPy_#GkO(+fTY8GVJp;jZ6PM4#=S@3)dULk!YFnDYOs=86Kga>BdYJ$pseGDPjS7bf$|SgQ5|zc^Uoa-qfdX^c~aw^B!j78D_|OCxB8F~37G^!h&-BBKF8%mfDhx8(Y)%njS{+<w4YXn2{AFzLC6;7Oo3(K2vNFF`F3cPo+u8OB0kpoZodXQgXS?k?X=YcpU+fZv2;!M<;<@V_p8fq2^F+uZ0c>H;?xisyN5CM0`=Q6^hM_G*s2)L$hBi5$!^3i)O)=F+G>R>oEJpc_0Jo#kg`_|1*CF(E`Cu_^2FfC+jJdJDRa2L8WjMT63pN&Jbu>0%(Ky`-Cxy4hrdC9+KeVL){F4Exn2uP6ilQp^29Eja;A8u)9qoWJri`>`*)~17Q2Is9)beZ(}G9~n}t-kid?6%f*><81$s4uL|bXl8&6;z72s?bXo>7K;6WWyDk6m3Ni%_3s%=i<blLVbufW~~NbJP_W^xgTn+W2$Oq0nLmZl)zNLFO95~8#UobS|PXYS-;r{J3Af$~Xzm;7WJi6e9`Ktwz(?H3sKV*T)l|DMTa)rSY~3A56b;s8*<mDFoY<p9M}f0+!EK;O>lT+>H#Bl$JUTZ(2~Q)wIejUT-EWyKY&aLlhTpnI>;#JF4ldM16b{qQ`Gd2QBWPl-Jg^M^<Q`3}GmCd)~xYJfy6QePG}P!mpxD9o%=EXnzyo23?BQ|5~2&>^lh?vO=i%uJyuDVH7-*&77eCg}%w465dJrtyjUMC7M(#IQz?RG2^+Obh0e!cWk~>KIpjoGv1P+x+(45TgoA7+_pL;>8?O))qRj_x;qgU5oi|PaZ&B#ZUH;*`#OCe7^9rGQuE8XjP`J&0+hhFtgeG^MkY@gE#Hp*dEtVc_<xZv%m6Y;9mB$PJ5cq!*4xONZ4d7t?L>K)YDCM=`X76=^ecD>nP=DYzR_;TeTq4Ci%lL`i_W$gMnY4l|BU_`zv)zRvd5@p#=^<jl+&Y0);V=Odg_eLW$DI1MMZ8H)I01Nb&`oZU43MOk@S1t@Ku6WjyODyVGKb;N`J$UnWuZD><8}r)kgqH8y`x{`Hu*$@qVp7}7Z7-RcB>pASrIwS3HhYyCf>xIlVx3R}WDl%=QEf@x$+xgXYoZZLq)FeCA*jr}KJCQ|STF#D1-7Yn3`%1$2q%&RbQ07@|Mu6$}{Vc+1qspfy)MZ9hne||7F%WX1X%YxN-0$EwyM(t_Ct^&?zK2N}wTa#Fqkt-E<y?Icc2X8Q;4pz85c%>53E0O@W?3y2%E1~?anHu-6js-`gQCvf=A_YhQ*gH8<#&;YXJ^UI_*7Y8-H2$AP{xpXUbF5uD5Bs-rKQ6<LYT}xxyiib<IblbaGiNSm)|1s>V8fq;a7J(O))=weesv=iM6}>+<Ui+Tl;AM`5+M%Z4zH<`mc{m#z*FG~wI7L}93@rrus}(Pq5e^u(CwEYIYaHWka*;X;Gy?orch2@BZRys$FlmkA6A6tFqx?A8GVA*gr@oTtKAqbh!D5bxYl&@QS$GCgr|LQqO(9Y?p#Ob(V5+!m|e-TU#3oJ=s<F2!E-Q1*LoQ>A9N_F69Jx~E$G~$#Y}zRtb*Euk0|dkN#QT}3sy6puaqWtOXsNB{f&{SwD*%CWL57T*JSfgpjCul^dLGDpu0DmSJ_=<=Jbc<7t8JT1_8bcv4bFpqJ_-G)x*hD_f5WsKD91A9G)G?<^MRpQ~%2YfO<>v&0}A!gmPu*ul6}b!rGAb`%jAXJ=Q<hZpP3<p`@W;5BdH=xp9Npi<Ev1T0m@2yU=BU)cAs6Bp7cr4SO)4;!0Jd$ej%Z^A6OVbzpHfr0c^0+%j}y<m%B;VipqDs;iT^EBZk<5ygz2N}Avxn>4#cx%^$$UhsxEATUx6$vT%`Fa-8K(W2%>`pOY9FTpy#33O*`Q=;0%EgNYv!Twb~dOI?>z{{zJ|IG)s9jCOvSJ0@KlANuGcrrqaL4@Zn6U#VX&JSRSm++xUJoutX5@FeP+`hpOUdWFO(M*G?;}>yTau4Fk->cbl1|(KWXLWXa1?`-jfDLWap%J6N<x_$K+r;L_5)dLsqwV<;;lf@5EH4q=Bu0@?=*awo>Aiox#q410q)~8;N0hn^RHn+tpvr}Tl(x`?B#9_bZhfy@%#1TW^jts#mTLwq$T4V%m?=e^(2(ZR>k{BG6R_IHfhWjreLF<eaSK5P|3hj~agdio1<?KIl2KLo8TNc?qdZEV^p?L8n%e{kEyeYgcv)AvRXqQx3XOvU+pH>{uaQype%lL#@xYZ;RVbjlfuU4nHt_OV`dwj>h}CyUSBB40N;!biaZ=UUZ!I&tWpm=pnpu<Awuroshq%P`f-8@r*_8PB=)q$CE>bPCOEgAGcfpE~5n5f7r0f@lR!CGF&{-cido}`Y0#bBKyLrj~gYjyt9d>6eybmvhELEpnR{H53dj03%UyYVLVJK?CHJUYduR7-ft;_LOw5(i$pxB9+wd!!?Z88A-F&gG+rbw$)`p{4`Mi7)VSG%f!Btu>hPtMYm6hP1)e4ykfx%Q9~id2*=g4N9uY~$&6y0OpxfsY;1ytfSkOr1p}q)i~XCck7ys)NDmKm~w{nJ)q0cQo?47-F|M1#C0Nc(+XKx?3hZG)H#<N+>~!Cp+{Wl6^Wo5=@2WwL<dj*zsX)xm?IUKA9H{+Jr!aad*6`mxm-DEVoApucHsZ4gTXG&<k}KL?a#dxr%h3`I~|opeb`_N!TK%u@uOSGe$K%oR8YU8jP?3ZbGIY{wL$cnlRci`eN{GqMsrM&6FOYEjHj(bbT0LM@oz`L$i<B)Rm@>f?wy`z=B8<Rk@2_QL<UFw_&1_z_O&<6W}t$;yU#vvf4P?Xo#7*nEzalLDggjGNPJ^27xj0)B|wV$p?sZy1k7|Hg1EAb8S=POLiulDY{mV4RYB3k3$=6$8%ui#7r$Ce-LY_ocAI73shJj8-;rmIxjNdrpttOVUL5xwrzoWv3wBr@S>w^aOld&s}AiqPmPc5e{8|E9~tMQvS?$jNJax6lz%wD4OTkt=P5*!F!xgesQW2Bc|V2x^Z0ZAEgJZoT0j1;9P7sjji&ViLpx@Cfl$O6lCpSD<1(l_luL@v3Mpx80#Eef=iRR0ImH+upyr}G)dvzKT<mFi_TvOhTitXNC@YT!V-@;5;1uXvPGp=b#w})sS^11d-xnV?+*9YQ{Ox+t{d}r%k9}RodE*cCAF43C#5*4KowWn)TKPzfv^lIe1Y-nzpn-U~l`4>jM-#g}5}Sye<y1{_ZI?Vda`C8xA@l!EY*T@{EEH^NCf2#UGnRpJMK8@QPi}J$;cHyPISu}`UFCs#>cKPV&N!Tjvu@Xdi3nkbPqG3}&g3{$x|U6Dg%%Ti+%Sf$Wm3Y)1@CaZjP{F75bIL5!-QIc(VWxxY?Vg|xF|B7sR2zUB$`OXyBfC=^Y=!K0JoANiC-%bN1Ky&(F&xWJy0SoCBtuo0#a3w*4rRbeY{wV97h4;tT4);P9Ic<YKQAC6d0V^!7CuOqXeyea{b-(@G#ls7bTp7lwBF(+UZfvV3uykS17fB?G2hZN?<3GwY;PHs?rR$n;+B5h*?-Y^EWfVg_2Npzd@x_2t2&{!g$hE_n$g+Y6dEF$jEZfsRYq-%Wt1AO-73_F_8=Bmjn?8ycZt7YWg~Vh$Q)i@m7RpS66xz^9s_<A3-&z9PXi`4F%PIVp$Uf4M%IhJgYcdv%eF@9@6pb8f2Q_(_!;QNb|^dG_6jf=`j&8`@MFoMs^tHtS(8tCH;Uhp;F)!@iiqp@sCs_dTY`Scq?DQ$cz_JRSBkKsF)g26%pN`O7Lsb%Yy%i;u&h5)J?@}95}6AHhq~KS8f$YMhGuwFNudvAulSts4~TbPs;PZWCB#=-ERv@SUJ%u3a$3<KXZFA24$QCKUuQdoTTyeX9!rDxOqb-3YjIk7|LY=;a>@x@FS;Q91J3F0}r}dGO`A23*-wHBz*N3gML1}a5_si)D&>Db#X}{Nk%r8N^{Fq)WF4cbuyS%-2cQMLik2cNkYY)r@72&IsRhmgZ&X#x{hOGXO&YDo@sS&iWT^Jp%XhzeZ8?4@h*$&z$bozg6I8RpK?grWX#8xYT0f~Wz$JR&}$-WXuT4ERV5gEmRg2SPl}X4ftbCEra5r_I-LfV7UhFCKMlXH5Q<!IKVO(3;7-Pr?nb{f=H$l+h6!7Sk`$j(L@E<oyI_IFD)&N8pY}$L=;*UJddpW<l0=#ou9IQXwg#~Tf6TNqRcjAF{@Cd}NxzHpM6X{wUuRIyCNYTA;paCbJy_wipuB|he4!`sF`&WrrPQ?j#1su1iT8y=R;A#6lO%L5W_JEm%^U?q*8?mRJJsXT9Tv+RwH9o56S>wnMa@`mwwF2T=y2&G<oGi(hdan<nJsyb@rFh!lS0#^Qqgn~i~*6H3|`|3DS#y|K%e=F76fRe@YerKX}zQ!%TIg<hFQc7><53F?aa&@0mo(}5jB!O0^>>!DAz=p4i9e~B^Ie>8Y!AfoS6TcavG(Dz^%J-c;<j1M8i{neYJ-X6EvQ~{aV91Fy+3B7B|GKrHgdi=+ue}X<2l;yzMwBry<K-C^T3$?-TcNNQ!N1Dkq~3`puULI>fCSEHs%?dThO-Y1){BU3i@%SiwlK{K7%eFcB&?6>W7UX<Y*Mg>TBf{`S~{wBsKu+<#{{c4`4(8J%DZ)mO*5vTPD2guw{j=ol024z(A25Xv6YJ65(xUF2#5hvF*qCzSm%{|EJvp~y+qcHx~(6uzk4;3p$Pdr=q~v)mW^6fX(kr+&Im{^VBn@7K0CKH57s6g!jCP)pe{!+dnm_72{oKs=ck&Cc$*e8Mv+nig#K{KG^2<r1dO>G9xd@#nX((T=Ap_R5V^(+Un`Bmb&gX5%IxC663%JLuJGz0b^!z+m*OQ2x*3u{`<=@-7WbIOGu;;%JRq_5=aGxgSl^Pwnp~Xw@|!rthwun3Y<`t;R!s%9jB0|84FQW9ndeZmvlFF9@RzdXz#F{F06nE}Yr8oiR6=06P!FA+>Vqz;J#Vw(vwgR|Dtmz0dZ!O|45D`<@dHJ|RH@_a#nzF(K+zJZP$fCPM?1xvyWCo{7j^A`ALG-}OTVgDFE7Ziqu_COp+NBr0;=`+P1<b~q4GT&j`|rzurj-o{=`@?1D%1W_W5CX*cJGw|+8jexV?T(L2|Tu5w`<CXo}8XDH8Ac>b@2$~lNcP?)QelLGJKJ=AB3A?8G3&0=fzh4~9&cT*Mz5#22as`a#5J&`$cjS#s&1~0D#DapuQv4PN5QHIzR&)Gb^EZf4NH-t5s!>IXJ73UD5030K(k;^)yzAI+y054R(5s~nefq$i7!clv&_c$x^gVv-<EULhZfL*AB7<7X>0@p59jVk300bXgN=%@?NBjdc77F$2WhL=4bH(S9f!?-s*mGC5<KEeMhU&SZ>m0&-#n|fj#z1in!x1m<7n!+rN@`Hya}Pd=VQw7dzq_VKKjR*bQi#6f`}$fOV=EuU46pH70!0632iQv)GrkAF_$|0;U%zUi5f(nby(ig3VBhq03Hb8ZM17)d#RrRstsI@Bw{E|=BDfI+onntX_4UUDZ89xsqoj;j<{OBc1JBQe2p04-FXq$&@G~Z`t=fDmylQa1S^mg6L=zvdK%BT~B_{QpM;E5eIY`R*MdIR|_fo?W3!8aPW?z_Nj1c>wQN?@CYlV}fC9H|U0NU@Lq1s0yu<}M?17*o&!9c%3x4y|(rF4$N=6yYk=HH?hE^hs8x%~0L6Z`Q&hR#VF=7b&GpFY7q@S`bM7ZU`WRT)(tdMOsYrBg?7l<T{N0^r3U-p>r4c~r<TwA};X9hnX`bL%s{px&$h{RK74hJqhd+YkiesEoeM`IH^fJnQfqIFfR#%vA0Fb=WMe!w`Z1mOzfvD_R}@a2-WrnPhah?X+ka<pZK2lQ~iU4b&7vRKzRAngw0&f+%aKR*JoOXuakk(?T@AZV(q0;S>vOjRjfM>jaqa?Q>scUOr75QEDbbe$b&6*9on4G49EtaO#-foZIX$nqD5(unxhp&{*sCaxT;_XiQpPB~F`a1UK)GTlBZ%7ca7X4#J^Z1jtAwWp+b~&R`cau|%|$IZefCxY72^#s%NxRlXmXuxSRf6r530X?VnhoJ1PUb`)^qI(Kwl0$i?gWCEOJ%r|n^UZ1RX^J+7V5*8;mBt7hhHQ=*1a-F<p&k1rinU&5@IY-94gHE8savL`f%PZauNWzJSRH<)HGAY(QEpgrhrnuDq1>~y$)T&q=3iFFX8Z}=(*<a#s-@DuX<mT1RXnz2X?SEd`bJCTC<k=g6>2lHZf7QGCUC{4o5BdTjdScm`xuoiaE-cN|lk;#TjZRlCvRMRaBm&+H`F#VCG9ebZW3+673!VFdpRG2yP)nT-?6dS`UcA#Lt1%6f&`s|M7nD#A$gK_4NB`OVNT;xigohXXwY7EEgV|n|fARX&R<MvNKMl0Y-B3A>i?l0IM{NeNU3W~4Ic0_4Cdr#;4l!g40Nm0u8qC%fF239Q9KWJ>*+x)@+~(kv1!AwGFyi5L6wzTHFXc;R5KwaP9Kbb=9I=Y0q;ur}ZPNUaYY2cdoQ~AEk!)qkl#OaIC^TS*7b#yvMn6b+Y=)+-ceIf7N^xE|iClyYv`Ki{8<IE`<}y)Bts{1#R5?%_NP(T6c>Wc6%S~|KOwXZw_Em_cx~84H+zIE}bE1ZwsG(opC62AW7{|U9HC-G^7aWii!*;#<Y@P{H!cV_{Vv*IbM>JO2u;+G7bv7!WP^ns^T^ydfFLB{R#r}v$f=SamLPli30;jm6KE_gI!Iyy)CLNX-+*!kP{a#QV?nlM-4STS7jlv@z*}Qph3J&JX(<ODI;S`lRO)rL-V00M%m1)7KTs!AU{?1012=r{8g%~s4SNkU8n@7%x>#Y5uU`~xVB#DzlSd>Man^0tkimya;uLEOAX}`>nlBlA#BEi{DCBqAA^u32ORUVS#zzte*o-7ZjpgnXzd#NDWi+AG*2+Z+6bVA!hqEJ4Y&cxmcX>PgEh<zNm4S}*K@XR2UEe3!rYPt)L`egTmcG7+wVlz=K?Vg<MSl*l6q{~Y-SC_b5X<JCUCMUoR753=oVFI}z5oiz|V2hv_w6`!syO1+yx%bA!%qQFlLz@=@{yfcSyA)zr3NtSk&^J%Zjm4B*J6S289w)I7>l22=y!qv40xYHk3a2SZMKDR@bilwsJ166ayL^Fc^oX$lP5}SFCps`6ilq+(U+-`a?bA{^b-K7iiBHXfnYM;ZGNqJK<d-|`Ez81`APiJMDFMX<aRfsI8)tnQ)u0$_<=J!&>6dOit|$aN3FN7CI;^Y_h4i5l`q;njYN|VC%Wv0ust-ac%6KkMMIqf(RK%Eb5LpCJ?j|y7tNg#rY1GM?ugh8b)~@n_WH#enY}QO2zqe&gru?4B!(3)X#9L;z-TuUY8R2`c0pgH4E~JQ~K}5uXWA*6`uhQWT^-`=2DX}VuoI}UtMPKQVIwHlX8tRZ3gW!c~Tk4QXw;&AdtUxU#gzO#Lpd_})R)OLUs;>u%a?%PgDmWl;&+GS`UqQx`VNE(VDpYKG!bu1;nl_apIBvk><)lLbA=87?Awdp@!(mGS98n-N6ejLDbSiXMpn5VJrE&zr2uQ?)1p+eB0KqU(na$*)LZ#|FjG*%%Qi-`&id18aBU4$`{Ks5oSm}u-8}%Gi2A@)m9tY*fa2{)387c$SW;ep);po5z>ZMD$t&AcjnPBm>t*mssNk=l${7bV@vbqwL=F0cLpaGQ+L*_{!G3hYWM2C)?iTw>m4v^tx$bb)04~4>zqG1r_lN3h{iaei#dMY!I1cHqRAt5tubX?}iFrX+Z2_)Vm!UiG+WbG0N6$p?oQ=t$MaCsd`iX_>{D$#T543$zSIrFA3MgJ2S++bi>=&-P%@G7A6z!N<zj_N?zfz-9X3FuNqu&)Q0s!)3<l2{@}5hT5iicO@D6k$rJku<{d^rd>BX96cEYe{h42QJP;K@ZDc73Pq66AH{c+)OZtN#2K=U>l3`I1{NVGIPDolMpEq$p~&RHu-pyiA41=;y5xH85<TXD-;!&c`SoTK_RhFfDQwSq+pqs6v*&p23ck#v!VhsH}EkDCh>B@8jMWX%djvW4#X-JN5XkVBorJ$%Ef{L3Ggt?ybg;I9C;Yt#d{dYNHV<E?sWN`l4qLO$1-m{9URTXK&zx)hLw45LIQ%;wj|DtWfFDeY*h!j^4nUwMq1P8xPZ%AzB+4tuHV`R`g&w03}mQiW7EDik_;P<;{ih=VG|}%&buLhk9@B;#+<16yZ-LC_4g??lFXA;9T73Ce|O6lLUp&7*(OjRQ4~sNvazw@lZj=<nDccCLhQFi)h!A;<;Kqx)aK4z99e_VpmaW<{J$^d0mXXSi&C&?z`_N7$4iD|ffXtvQSlNi2WsPjM}-UokcCkJ;eBW%1sa`=2S&(*VX@KBEa-Gb-Yw3*T{`<>>C1Amh4pt^#&pY8?)ROh>4Fc-?fxC}n0FS*W+YJ-9SKsv1Q|&(FQY0bBphI(Mlj&hsi44#%w{9u03ID4kF*hi3YnrzD2NpBLID(&3dobB0xm$X(I|=oR7Qv>Sr-W$o=1UgB#}(i(l{axD2mkWYMY5{2gR)I&E@Wjlye5TcwH5>iqYkNr@?XTHKJya43rHbEID%yokm9QahQ;Rz(jKKq((iO(ZqWmu8Ry-=p=eddLH*OEizF_1mX>eBw<^bkWnf_W*g_nBPE23jYa{K(-ndE1-7LSbF=iJ(S@D{jXqR+Dtt_^Mj%jI%uH-FM8eHh$|$0?Enkpa+8|}v1c8<p3So9D1F=Jy3KG29u8Bvbq(0*V`gq(yo^+wYV<DmGh_Ak>tU2c0uIj#ZRb6i8=03M~UuMg{pX#cq&+5*~y7{IzYqsuw*|t|yrmNqb%dR=+{JL#j*IRO~vvcgf+SGqFGgCkLRbAKhS$pecZoO4#WT?;~nIx>w>#Su;P*JwIF(+$HJ)Z<aN>YON5>PC)L4h4qXe;gito6B*aqAR-;sAmpqXWU_;=<)&V<CXVS=@y&$!`BW3963>2pm{C&xP57qUG^qE_}g@_~rQ~Xlx9y00M&s3^3DWf>;w8NT!yT2Z)Dm=9&UECN!9+ea8GL;5jJW$k#)Pv44{137|s}04j>IeCCVnSw?t3GX?mii359;2yH~^U0kRRu5vgykRJ9Pwc$|gu?4~ug=DP<Z}J#Yu)uUm_7z3uuDV3Ib|fA6K9?%RP^6hB`m8AC3K)14I=m*>d8Ls)vq7_>X(@3a$ICn;_)tOrWFG4<Kn@M#eecEuE_=25ZmlkDr`3FzEf1JRrMuSIHN|O6W*{#?dReZ<+Pbz>#`+Hdo$oRtjn!ovt!w0Rw*F09mvgGx>r$mYD`PufFqey}D^{ruQX_Mg@5eOmpLDXcZ+C6As#42;doEk1hg`;}YbHgt0SmZ*vkBus0~3P@MHgCJDV@XQeP0~NMZUbcrD|=uG)t}ta-e5UPSj}F<#3*;+gUcXF?P$XqT+X3o0(I$^tM!a=_cxZZJ%%X*f2Ic4XW>B)pfBhr_O>=Z0&~!$82gBtJSFWdvcpc0v!W+1LZ1Eo9E%r#TSg`LT%4HSt^V=QPbTR*~$OgFH<&d7UqUv%-o&j!vB)CK)AF_mVFE(4&xX17z>7u`d4gS?5lA@&h>7ZoCV|FF}`iN-Dx@&EG%?z^OtlvnY5!IxAjzH>_Bv_55?={%e*aBo4dHp)}6hY+hX61yPLe6zDoVgS7xg!I$hRHTl*reVlPNh8ay~~V9_y8$;&Y|Y?_<vii}%%<90@UP4&gxzh$xfrP4=ogL;lWD0(GLZ$zOw84a?ZxK3z*l#|2aJ~1Zu@!`TKWOO7rs0{u*RT0mWQ_mBrVvSM=K&H>6*Q?itZdEr4Pa-My93mbG&!i2O4o`(yVqQ+tJjzgqgsMYT;`eIMw66(#3LgniwSx9U-I*1~o~%^xK@(4<^mOoLU=9;9jU*8b>RCju1AS>nKB$;O0@UMx5t3xmNr_<xM+JO1c@9cNL`YJDk{)cp*HMu^94sa{B#<J3L@RH5TaYGTL!rkyl<#***@1MiF)+<c>1n>mSA!A}ktmOS#fQ}M7aSeYPe?ok8ISV0o)0If@QY5d!o(UfrSX%o7<n*&2uuJ15&!@KU@`#bBsF;~D5az*QV*kMH#~~WyI@ouCI^TTuc%I*NTWm|7IWxK9EkwIaCs7n%R>yWVS_w@Bn}St9$0+53=SleB}70-g+^iklqjV5Ku$;Ibx?335D}2Kh`^yhP6joS1QL%U@iw?w2_&9U8a<Cc>;?bo&djYD;xJ!_-45Z6oo_p6llhq2o)h1*pSw9XDCVwOOPm?0H0h@PK=|oPtYtQ?W^3)0%k6cO!>GEnnDu5E{U*28-Sw>=9uL`HTqk;9%Z-k{dS2g}<&`zp7`kRE<Qg`Q#QH)OH@6mf1kgk&uCSVV1<Ss_J1L{K6Epv&7yedH260|H%j8V<O_R083uOrZsac%kw0J%%_v+e<SaVH@gbKMeh-RRs*sZV!Hc&<rMCQ63rjDJ-+)$})=2i7q4k#`$lF+T|hca3zecpw{#y&t`G8Lx;ryXUzzKh#xYj-u>#n83ahS=78b$YNUXWKQA!8p;881eR@JVJOA13Fegkzq}DbLX##fxzgcpD~-?zytyd`HFFNoLk&Cn}4!|6R9U=D&Rz^s5G0Dj-%Kya)xt7<zN}5wAv0$9b5kCV&RKM*$)=RFebe{RUvy?Hhf?UY3vZf8tnEZJ#7#VAuZJ5v|SyQ5Py4H&+ls7OxK>B-r8k*uy9gXm}X=sqsoj7b`MS?JuI&_X0EBifcvebyVsK2M$D;)qJ6e*D~xSAY#?PCF=wago!`2#gv^im+|?-^KLcXWMtT<+jk$Z#ALiS=W6ZsNPwkL>(XzUpo7&j#W^#9S<}RU)q?f9<=!rOf;7TD_VWKEdqp$KtFnG7Ke9BVT>#P+)hvZ2}I4I;i$zdWT4kvn?N@W5&8Lb$Zu&T0G$=!i4VG^Y)k|t!PM6qCO(v{X+2@FJvYsuZZExSDj8kiPf1c+t12{i^P>3<WsNOht~tjFUZRdepx7<m@2)9o}{GPbN`ncGy&Y51tvNuQ`ZnM#y<H;JZZu|Wg$@OTnb2gL6H9v)A^q=S-;J-5|v&%Y!pLC5tyJQ~V%y!sw&MHmmSKE8k*3XYv=1h(ppVhuGThnm^SOBFXVW{rdmKUV4D_3*BvI)1-Ge{O5(N|wvZ=?Z~bbu~o4Q7>mIQGvcPy08tcGBd|Ue+~`ZL(M^XA!0A+g(pH)?FG~em=|y<C@3h{Ns=|BZSM8mmLcV`t+r4`w5#hIBoe*LhzYo{7Bnv2i%1|z06_x+43AP64IdEeopfCn2MEWAg|k5sXG3QsqY1^J*$xx|B1RGmQI<3p(vu;Q!iX~DVIk_`i6jgO!-1nph@=yu@!o|C4qgVF7{O2mNFX5@!Js@a)Y~B}co~fj_k@6OU}Li$kSv&VI!ar=2NL+Iv8Ze)-pKp-K*d-$Vwwr^poqxkZ9r6;cLO0AHW<tw$Wl+Iff3(q+^OIC$?cy%IoGvnGUb1U&XcXO?{}O3s*I&Jm#vktOHba<?su$l<9qKr|7Xj(tGWEm88=twzU@ELb=v-$tl2x}&hy`ub)#-;TjqB6{MyzrZjQB8US(%ZcU^P)|E^!RdGl<)%$yzL=jO?)0TZN@Yv&O}l8o50GFEq+yPHxoE7e>Q0om;Qmd+VJ)0A|Rss6f0yV>Y&>GH+t<h+YcG1b#$tVWUQ%+&U(D~bQ$-kfY93REt$3*n47$X-*C(;{@a-mRQZq@WgM^vX~K*zfQ+GgzA*8@hMIY@PCBr>a(6D^gEVk7S`0$w5SeAq^k@IwC0UwcT5ZXiQmi`rN-hTf0R)t?TMb*x1|R_h+Zys=O)u52$t3!m06Gw>WEzt*Y1Cw~I;)36Z)p3VE93&K&DH&J0ZFnrmCegNae2+vd`us+_62YK+BU_+h=aPu<+ft}%-)gl^O2l$Yafy1dKn*m?CK4W}`?+`5xr=17huvw8~GMdf_m&bwV4g3~O2ab{yJDGt=qbDc)%5QGEL&6}^b{vE63#-9OYx8(P>%$iM%Y2Eg@rB_UyyS>}L#ljeGZu7ZOosC^<yOxX5+$M6GHf_uuKDQ?$o3g4Zek!=FRIT_#R@qKp2Dg*@T)LUr;PyXtNr)B5*?8MIxwUpTx8+DRTB5;spFw$kw$#X|?#ql@SGvv6WevUz&&6)Jt3s5lFRcozf<g(Re3E3rLV|3LpQUQ;ZQAE-45zm@KGisxv+^{L0urHkG!c+vS<wc?Ff-~@?DTi0$@E<citp#%O<cvFt0H#6zH>r7f4@QrBp#SJFo|G*hY2PE1)KMqU``1Pk7DHI`O2!g(>^GKu4_x(-gljpIf93Wcz#%4Y#O~LC&fZ!QrX@4A>k{_;*b)bg84`h#`9EZg9h0{?S~kWObN{i2?Y*bg7+T$;{H7`KZLVyjrm(3E*GAd<tNu3UZ-?vVZIQnKDDWxvxy)0q1z>pU~MbyAi}gVk+gU1oj>(-lv4|4+E16$U$B`X<GW~^-EY*e!}-e53U04XUAwA^&DgB91IDk?NdhQt8<e_i*pO~_bmg2n)|&FAHBZJo(T4k~yO^7qQw%u}FDhG`E-h?-*AwIGy5VlSP3*FzTbb3etSLY6W%Db63qcP<3u&~^qm+Fjm$I5BMd9MsIxkN<>BCO#cr`0$<O<X_(}qg4Vb5H7=>{#y*G`nk)ZBb>w!FJE<{x@mjJv5V56u0YItbS;jZMz7)5RYq_sLzBAsT~d_iS<Q+ca4+_SZ_h5k~Z&W840^&l!0yx>d$-%{6YuXVvt(HNtStm)5zulwS9rUA^^VpavOdr{r9!`mc;IAcxC^%00%ly<iam(QMQzw#1L~by`K^;2NafG1OWk+>V>wwQsFe`4?OoFo1Y~aAD8@0|?W@!vhEp9y~y}Fo^Kr!2$;hE)1{$0Vb2_K>~vXmj_b;9B{zWfWlw_gabgB6rcfv$;3dyWP*eU52gv1X@P?W4?J8LOqd8rfeJLBG<e{E0~P~ZCJj6+2QHHUP^Jk32$N~@5P@AUb}h7Cs3bQj#-jm%001-qqc8v%9F&O!0)adn4%0ADeguLERZ5Vf#4tG?iI@y>h5}>^5D0((3<LlW05FEpvSygUs#VZsOLMk>3tQgaNYOFB6l-N@v7)O(5ZeEI1B6@EG0Tz+%Pks`u730B6+C|d<=WIZ@lZhVlOd(nwgEb>1d)D!y|ko_;h|Xy$FOSklKTTr?xk^C1i<?%`y?-^d46K>2!6{RmNnID0i63Rm?SI&i^zyKNMo7i;aKTI?;WHJozG(4VAY{<FP^Ln|C0y`jGG+Vv=PmgJ#Phggpk?*0L#8c?uyT)#1ZgzMb#||X)+K1l<`A1A0JCrh`)Xah*h81EbiDnTf%_)6lhnP0>)yCar&X`*hUCRcel}7hpU8!;BlP#{9g<y+UVT?Imc450;JG-uS0fnvoE%IdU146fwC2JN4}GEl0Jo=gj?630fa;bH(zsLXFD8K^E=?-8BSoeH`HW8@bD0We8!AfY~aP$LYzsJhfOq#gwvVEVC*`aGj=h&Dp;grv#V^K(NJshD|RkDh~$Obwn);W7jzqV`2!lR+<yanr+))u-2<(HoYX27Dqj=ec6kE3*%8l}liDy?;xO>zq-Z^|XTs5fi+<dUAqH0UvM^ocUqMgGmr;2J!~A?mA|saFCTs@Qf+<j{YBt)l9y5Jc$(a~<oU4)kiblVvJ#GXNFm>oDnOg|OMc;<=zp8q)zzTh=7Ru3paK_}yBq|Sd;lg?7Ar_m<<K*AoL^#J?omhD@Sej;4;yJueg85qCTnDzF8JLQ(=IVJ6mdJRnwY4L5cXIUlQnmR)1mp=<A7s6eJUbn^(x6D*pPtvlR5c+6_GM*C2Cpn78@s_qcRi0%adRV7U8^)&!<iCp5;4BgSNOH+X7L(dS3CD5=Lu%OyBwndR0POmwPPRz$_XTYr_G=O!G~Pt#A1sr$7$G&&VrUpEGP>(!;*f`OkPjK=DxvDbE+?L%|{JtcIbY&rMSr!3wGtcyiJ_7`Fdka20`ac?~gKP27(K`K<xHkN$avZXOtvCC!lS;N~4-bebOrdJNodbMh4OJTH8&&;(CUo=~NOiLyyU_C(g0128RLU<+@VC!AO=)VO})}YHB>59#E1U3p$bPl+s#fL!<^=8g##3lSAXjVjjT53$f`+fGdzNtDFc>3z3@|)VhpeH#@QA%{K)(17kKfjpRiMx-H&4(A;2!hfjL8rSddwQ3y^CHA=v0?AC%F(ca!9H3o4QdFD->TxLUB^dkjf8^B398A_h?3C=63o8m621ZPKnP91b8$re<sjVEOg^(%3?r_gRF<2P&heEhIMNXX&%p{x?a#Q`M{*Q{JT7;sR)x`iu;Zt*pd{o%93?1?eW0Hq16pT7{H@!fQg>#>5tF=au?i5k!f`L_Owx}JaiBs-i~qxlc^eS6X6Qk3OwWW7tYXh{xqP-Ry7Nnms&T$I~{0W|RXfg6>N9^sv0M~}9H52ijGz%0;0oD9Kz6SK<mzH7C$FWiOIWcP?gZMZcu2)XnDDl~44T=WH1Y=k-u-5`FKjY?o4m-YQ=wrg4A{}RO4nNSF_K6>~tP**hq)GiYMXZDDO&T*i=5M=DgPO)QAa7*+E*ylSgvP|U4{;uQLEdE|W8zuw4dN?Pt89_;J;6LH9v+J!i@dLa&JP9DRuBwD^11%5^^SFmRAG<!-;zs009yE1A%hGdHm?C<g#+qMNCRWC-*YN)yqrR0WA9u1R8WhK=23f-NyFu;r%5auII2Q?q`@p#hFa5r>85p&&o7o4%)_i$R{LT0q@o!I{xkZf%ANMm;08xMS`<EU{B)W+y*FdAqr8fRt$9qzLU`UaUBoX_AL$OaU@P%qaPrt1g=$p=hvQ6sJ>th`DY>cCd;C;cZfx93Qs)j6D;V)KCTLd`|ZhnXm3~z}lpeO3P2qh3D+^LmrS`Y=!lfadgCEVgdBR!A>+mZe{jCeTi(}WI<G#VGO5I`-8d%E+$8*>P-fg@*&As1A&>s(A~_-Kb8&}?XYXNHXD(j;QNlZJj`!{YM1F#oqIERGyap|2?g?lviIq+$jMqjx|b3pF*m)qC1$^2zh32BZpS8gXv{V@?zrnYaQ1fcXOydN$Z3nFMw?Fu`;I`K$*FW8Jwxsx^6(FjL<5h&vLvw4@0upMDJ&?LPrF$q=O|{}%v9%&@gTtW8XQ=zP^%11Pd6h{Q(65jWryIF;2Vxh9}`*Jv-Jc|1-cqW;=+v-n0!VS^S{$!}gTBSEzH7`vOYyCpTcf{FJ<%l=pt9t$|uRp?EI^sI*)BL$6^2A@iD*Or{T^|56Yo+1WKY&i<_nApCbnAZLVy+IX9s*PD`DKw-dIYw*|Egm9d8g{LYxs!?Gf~KZ#R`Iqx?_B6g+43l|Nj$JK9D!XtfSiJWu6oxYF<%g!gB27kUk5UJsvrHUF9Fk*M^y9+-NBaCcWbG=x_~cSU$6|>u!Vf6@@XrZw{r&s7Zx`v7tRe}6&l)q5bi{+Kw-zK5C|jOpS8mdKBjePC~HbO;Dfa&Kagm3r+SE^O{M$s{ACiT3hr6Z!zWfG(S3{h8cp|;ZVx{kIl7GHro0Oni6~-)+8#vOSB%NEu&LBpqSnvi(evzf)7h<LsiFy{3=PZe)Z!jSQj|6{9}-^}?Ev$7{S83{q5}fnK6F~Io%YLn%5gL>$5?un!1aTG?2Q2d0KYV?O==?OB`0tYR8)~;s3)ig+6ys?XE0p&gE!GSIS{m0IST(#?H^{iC>b7`^CI|@7eFickl@2G7!^H;)Z9|6f?sytLHs4=WI2aQUCLZi5U)V<tTc=w?Y|Wo#mpg?!5-)sLVwf{{-nH1G_6TAPYu(?c7Q5_$T32M1ze&&?utZ|TJTIO^Ild5(ShfQW9hc|n$Q^iU@aD3-BaUrm#+M}+jvDhiBp-@A;nme43bYXWiD~E!lzcaxC1NKJWh#iauqP><1AF%)jAg4j<~GF?AQ3i%Wwj5{#}Szuxsr0Qi2O1RH}-fm6su(hTK5Bg+;HR=j+XwiU)!)eT-D^JKH-BZ)O++_Cy8&4R;m<Q%dMVIPidsLglH<IWt^0x5)u1?>%`Em*zI!kfDYo5h_FLm{hb$GbME7$^L^7_ucY{y+;K#>Dh*;BZ7W%?RxGlP~TFsqQ6AVW{9fTO99N7%45|&CD(GZuscHWiAc}c?&0|7ksAC_>F~Sua2Z$}!StS_Us>k;Ov%=P&XciRMikW!fwhCnG>f9NC6_VH^3_@8GJ6P<`-3z<C!ODuN(6dq*1iBz9PKq}$(oX%#ZnV(6S9%R<*5nr08jr0b)kI_S^hT``6OPxi#>n8vScX_Z9l0mIqP$_z|&S1F1@thhXDf$FBY-7!o+;6>U6==P-GWC$=~oq0W;k#jI_ubjQB<;r5XXx@0Q-r{rF+Il3G-7>A)}k{jeiFU#KKVa`_{4SgruNp7#Yv<8{Rp{M}aNb#ioi|Dw%@Pk(WAo-6^@Rj|pLhE8?+tU0UEoaDDqi&xuySY&#Bub^@)b^dJy9R-tj;rHd@aKL!5%rK49_g3u?{lrs<TW$rWcmHt3%tt}mtIDIIdI&R}>vf76U?Ys3DWoiFFY=RWjWUo}eClvSVK#DZoCQtdV1Xf{^@`}Fd~y^zG+jasR_mE8o<l5(Y{?4&UUhMYgZ6HOC0m?LKXnE^pQTY)dWU~az*)(%3fjn}T&}1T9^9qM+Pgvh44Fo?Vi{;RPYns|e{g;J&S)PcijGhS(MhFr)9(@=b;=k-X{t4=qi+HaGHI0MxaxpSMUD<qCi<z5rsy7xA22bFK_$H?7JbZVdCw<K7@sg|)wed{j`X_YW@$LPrknX59TZpXddK#*)rS)X9}=m7Bq_j=u$J_DAl|tKYX!5Ez`er`QXK-%ISwnq%?ASjbZc6tphB;Vue?Rt+!^E!3KbDqIP>#>V-|%Xn;zvKJv(ms4+IjRz2*fJHi^eu83t$V?sdaLbms@8BHE~Ukx8)1s75UymYC<|BZu6<THO2nCX6Rwcy58W7-KL%-e~z`k7n>z85C8+Qt>=cI0uS&Re2!vQqnlSP74TlSPM8uXO$cO9IR@GNcU;zFSaVEw*4u``3%Z~>gu85p{dXpcT4OL>Lj{jYnqSr#PiqtXmT~Zd}_4^UVK!jUcYOLYU@k;#>A{A2ZXppZu2kzyjf7%6uY96yI4{dB$bmDiO<!_qlm?MeBvs83pbUpm-S)`uJg%ELhAWpWA$BP7JHy_fP%ac>mJS?Zj&gKk}-GnI20H+&=o5s5&DlF1F@7OjHQ^7<J!}EwY-c2P#ZUWFvS!(EbS0I5<HA@-^y>CqFZ3CaLr>ot-WCOJ=z#KK{89|{L_IhojU>sucdG)((VRM#4`5$lQY$Kl&-?dU{p9%Y(~~7_;W#q;Z0D+xQJ({7zIhIw^dL06K6J|h!{*o6WBo5DjD`@Tx2q40#dL6B+Mh<jKp`s`4>_TBe7Ct?e;<sZZlTPEdCfk0_%@Ylk46f%k{j0PKMT##XJf`!86w$!IC7n>9Bxu2$XKP+$`_Niz&wLN;ar4?R80q8TuL#_%WI4s{y{)d5=vT)BF4;H4KgtUp<Qhj$bdEj4P-Hv->548&gJ7Ol||A@6BuxA+=Wo=Cs8EM2?1dWbiL6K$dFL<bKixAgM6e-|qM0P&h%cQIM;ipJdOY?>7lcU_V&f`WUq2xs9vI`W(OVo3dp`Wws4ivd|6TcLl6&j)~aFfzVXuFe%y#VLAp9GiFux8_3bd6d<DS2hzqI@#3EC$MSIcLeh*aDA7X5dGdr0Kh+5&Ds(ijL}`M;<Om*SW1}GgAd4aS8l%AX+s$w%Hq~?ht#jEweTOSJ>Vld7Ri{FvTjer)R4T@-?jjYsT-)||TpZ-y+2E*d;vUEUH8&x1Wu92ySfmBz?|FY^x3xueLBU+twqPS8W6US-W-75QU3^pyD|fH;Mht@k@|N{{<}am`<X$~Ud`zItnmEC<(LZu@y(gY@i|U~^MxuB%i7w;Yfpz#}LdmT&FOCYSs*03{=S{CZd5*fV(brv_5$A9V63XuJc^fBAT*`3Xg9uJm=;J@$rwgh${}$twhRPiV`h6xPllbkN=sjI>jDFw+-fQkVxsL}uR*8&z*w0)Q(!I-HQvt-<-cCsO?oP*<gL^5%7kJfi^0-R(`JYoLMWt~t7D=!TsPJLXy{M<$6!0N_qw4~X&t@f-4D;Wf%ETc-%fhkd@wPFQL^51}<W-Bf;^-wQh!NjvdOJ^`ewMr-VWafd(oNC<Qo~9GP)nGkm%#!kReW$5MIqxc@Ui(KlXw%eyJ8Oa`=-Q{80X|t!_8V<d7Yboq*VaPCn105s6}#+%8*Wh=@`wKTOPKIdu?uDgTr&H3k}8pHO6I;H|^?Bhc{UosyrwlCkM0>7~DN|ee%lQ;1gx%Uey$Is^oH5at034?jsCfR#h@y)q@)svsu&UO-w{cP0MtFT@g)KU?QVnx(D8d3WEY(3&E&j^6kIz3?^D`%hj(H2X4SDY%&j9ZkVAfnMH-wR<+XuXydZB{7kv{079aQX6u(+@L`~JE8ING6#fiXbSr?wk@BQ5<edz&1c5I?yCyLrugC*1BTys#H>X&I!r~fwEPovR;3Rm*3F~ZXglen);%ctd0eWsp(zpzD2tBYMm*1;J*8~bu`}`VboNvD&`L5c43>Y=rSVn$G!y<MxBZQfTV9)o)ay{?y!iNEiGXkM*p>crD#$~s7bJ84YG@Xr>CZ}HcZAYLXvc0@OJ^mzv?pqMMHx72}p)5HC(RZwX#_k(vY`$>z6*g<YtW^^clXmXtjSk_3C!HUUy4idTUuiTV=Ta%)-ANTz=G2DLHE<BSUrdk0on2EUFz(RBm`~byW6W76szH<6O8^_%R%r=eJrEw<G+cHW1IvJA8{ss77N17j?LafrEq-ur7R&3>wzuBrdMP_LzBfWeu*bW-)&#}MMcCZh4aWM!*L+i?W<a|C4}$1UH@ixvy)3U_NL=KITeS-h^$vdJke>>LNLXUZyqaks3q*2si1Q+La^~`6d}3GD(Ve_Jg1y`VCh4Pe1WSk0nm@=hj^;N<w(K*U$+2>8+z`8WpUkI+iJ;!*gCBClMfs!Ljg;kj6?LMG5=&VzPQ~#}77*sn2{y}aRP}xIjtJ!qAJyK$!#b#<^=>Hr9bl{DGIZyCSa9^M`Mh_EBV>+N*PKv`48>F)Vuaas*X7|*-Z4EV;`nO=)x>#cQ`D2Etyby<pXEOdI`+tag?@C2T^C?`2HKV37*F(_b&xL|@|r+YCfz<kR~{Vt;rq5A1Y8l-QAS3k2S5Tofsl$T;W;caFsHRa-oLx~&BaESgR6JV6Ho?d{rEEXiWj^25wN~^#!{E(FP)Gm@Jmoh*%iMaT*^K<t<Kj>llZd5;a5$O1OYSUHVv8q0T0>o6*W-wzm}89etw+~Bn${Ed_`P*Qs4c)PY%!%s*Ylo#km7aQpaN9`ba|X0QE(0`bba(i6k>GN`XuZzY1IO4j7PFDYKDFc$r4;P0rO@V{PldYECUO0kf``{*pEf&1>|rUsYpy<Iw1_%n8fFi|u8;`H=nbg6BFNSY}1(RUvR=H^gdjWvOPp<K;wYc+*_+_U1=Vh%G<#)L4`#$;FIJ2-}-_#!Zus5cxA1wTfLq+Xg&hOEP-2g$<eysnRF8i&YZ4wUTrnB&N1(anGXm@nHa{Ko8cl>hL3`;)L%n=y4JER_=;#WUPnm+IUdojLtl8{&V*U0OsVfe}2Yy)2%a|Ux<xEZE!v?9LkUAbxb!KHGtn0K+J0fvYxn@WD#RcAqlf&T;M~@r&dr#xSzs2XrpN;htei4KvXHx{lK2&qj%N``e<r33@`7L2fUW6N3JiBW35S<W5tu-%a~6WQbhZ?<H>xJ)~mSO)Qi?vp(I|kjUqh<xn;%gjgPw!mGSTdeOFZy*-|<b3zc^1T0x|))V~LgzwO8d%&PL&AR`qO*p1@m(ssKCx;G^v(9FanHIB%XWKD(tjw!g`D6Q?;VSIwO?IDF9mY8mNP!!B_X)l~mf(}A(N|tO!dSbU}O$c^*HpC8bmUarKFQx4#4;X)dt!!%f1Xp>LoHRdG*6-g_C}NW_Y@Xxu1hEV*8?==BIcpk2Mv|3?1?%>pP;WGv3$UG4Tg}LpkYz5MVP<}oldPyIf`F4s&Np6=k{jWf@pfpcV?*;Gvmx&+V*|tyLJY*zJw`cnEEM~d4<jDA2UMT-qG$3j#7|n^vLQ%i3UKM9zOachVZ%nRAmRROhe-hJtZ0r&7i<~&%`D7sYo!Py=5k1$A2N;;8-d`4faIjTgX>Eaf_klYj$#X&C=L96%D;sgK@RB8GzQ)op#`|NIt-}aPr>vsCW4IAyp`-0J8-9AAsp}9IS;y>E4FJXs1?!TZettV7Z}@+y0ZW2<`HZ4TO|`T>SQh^OT4k4_WkGLqbFHPN8x#DS+Zdy$wEAF9aX6a!*AvFM|oNoV9!gn)^oV6>{URzKU5m>vLi12`Kgm>)&W**^r`m?9PYi~qTyoBh(S^`uSF)$=A53GSVlfZg1h`<llwIGRA}A8T5~ml?qRiN1=J*<jSdhG00Y#gaA2Z;*sQ-cH@%e+H6ql$3sU|D%b8XGQBt7&IBD2wOQ&TK*@SL%Q;EzK8tn`Kwux7M8q6Sh)eT~>U2SJMPf8->u>ps1k$*Ebayd&=tCW~b1Dp)SRZp2g_<ghtkr4zbc3XV#&fN`a|COla&E=FQ!wpf6c7<!{gkB+<nM?f-1#wBjK0+NaI9-eva+17a@ne~f3W%E$j}w!Wh2fK*Eo~nVSMZh%z6U&#P=GizOq^yQFDw((K#NvakO^Ga0JSc=sp@LjFO|THdJ|~1tQT_%QCuCkj`j61U0iQ@l;+!=A9&_4xC%9S`gbY`bVX{C%As#C!C+X94*B5XC15@*;**YR1OLjd?9^kGtD)8;ir1Ju>esUrMyzy1i(v0ABCcC}ab<Ls(VVdewzN?{2F(Zfv~?FCqS4Th%W4_j{6V%N1;kCfrTx9|)>?I+aM4u(Ca_jO+Nz3#X%ceXMH5#<`eXv94EeEL^Z6E>(BB=)0fNj((+5cKe}MY?0|1g;%F$e`A3%T=;&d5}y|@qn>Rkh-Z|PoZIB%RaPw@lL{c@KCRW7owM)K}`g>C*4>AbL%@D(MHeliIbI<=JmWtWraZDCtNHpkawQk@LXQ+{sCDX?+l5~;`^?;Qa4Uino4f!5Xcqo4!=8cBbGVr#<Qgtq?)g|s^Axmh_Q=_x<A41bbT1#R>LlHG!Cn2$jw@d`fUM~`I8wo(Yudny7=?!l-lm}0USpa2v+m*Q(rQ#ObQ!-lKcIV_nsPD__8T!YIt&q;nyP8T=L$?A5{VuT#33a0^VlZCd=J`S8u#Ps*Y2s%huYv<rV3?RMJX3xl{k(nH;f=oirv2TEAJGOS^PRH&+9<6{qQBZ$+Jc_Vf;0Ui<w9*xw6{OMAbsWu}uYtv^)|mQ`N>;gr1j$oIQ}{PM<?DdCl*d<-e>T*7KCRN&&+8jjYeiroqFcUy86n*7yA9uf{sbl<WW?_Do-JvHS9+}5d89MwgWDM)P>}?BsL{sA0H@hh#)UlBd_ZPIp05m-M6tR2!fpAAn$WLGzCY+cKj(~4Q<b;fj}D=67ADErMPt#4@kV*GKha{VlUd?@!g_0Muj4kYAfr&v%~w2PoB(AUP~?bk@#9>D(|rVk%=QSUr7@QiK$e7>@<L=cO(U#O(3VNGQ_)3BUgO2zU9q(G;ExR!NvDp89EHG#S19#>0`w940X%8n#S@_5oPiBYJRWsdbhl;1k=0M7=8cGUy-_@qD)ku^ENA(u+7qr{!iM4B|25+a;&lS?u7B7>N`Egl1*AT7$_mgx+w7+<B85a!e~6w#$^(~FF(ASxW=A{MJ`pNtfHJNsGyEFw@Sv^-PRkOB!F~V-U~;w$M1h8*^Oe9Er_T!oZ7)aZ<}etGgH-5re4WsX7cEV+dTp61TxEb%>@mT6qjIVj;O`&4p0Jo<W0z2(sw*qkNmN53r|=W9al7tCwO`zuyteKSZF{Nt>ymksS?>oN@C*E=+}XHfi#N7JO63X_G&4UPSQ4B{&l3Ll;j;{=OOslDP=9#Q^GX3EAc_7o!-)6EePS+op4ozHcrrb7*U2-UcHKeWLa>BLve6<sKmJ_8qj@KGASm%jbhnjen=@TzjUu7BNg&cJJI?5_MFY^TCM)_WpG=|%WZVmUn_@4$Ul6aw>_~|zT@sYsMN=)}-RNkX^|6(ZI<=H+a3HluP*fO};Og29ot(4AE0VDO{z8)?scvsjxE(e<q~HNVpnMG7PT<CX8-z{y`xLgL()%MKvblR}wQ$*3!x%wji~}lz(rplxSFCXZ|65ZLrZU#frFyg&30XUzX@n9<D88mdjy)Gwjq?-%I03^SurpU^8>H-z?1@|EV@euVDUp1z5Z49I&A}f5x^CFWJ_%&2jX1ueC&$wizi*YKUM&30N6vV&89_9q>K~Hh>ljr%!wq=+Q!J)v;?Gxa^&n;jVByF&;WjI(y=RHt$bhc(i(-$OSby+~Zx@|RvWQ7fp+*LEWA;KznD_eiH$4iO?P|_Yr^-(et`M=%y25)R!{G#x2^z9U#n#Z7)?k6G;w9igT~Ges-L$fS3V6E>WSMo6ZctJ&WMAl#1dudS2ef;sw3W|N&eF&SDAOML#1!ywIN2%XSDGo@PZDeR<E$RJ7ifT<Fx%D=j>|M8_d7^3t`=>F++Ht40U=T|BUoXj+MxveQAT9;6jLK!m%|b^MDrb%O6x%!t<o|d4xnDi+1e<<`LsiHH+;3z_qJ-6ek+wy-lD}Oaf8!+&t9zBJtk99Bw@4j5@0!YpPZ3V3Pms^llM7b-Ycng<Jx1;#_Fq`OFwZPGkLG9f&k%!@&4zTEG|h=If?UieNT8_bMR7tB3m^3q!+0<lP_gNNk{KUZSly4h$aErU4V=noAP6J9u22AQO1!ckg`$<ZpLjE_H_oo8COCeDrfm<_iJ|<@45;CHA4#pg>*0xTt*~7dM-Jk!Or2D<bILqgxN3NJ#ZXX@b9oDdTiO-$>VYh+Ef4#L~!A4Q19X2yNxn=aa2#3&iXTjMQ4JQF2Y-X5|XaF+rRvFEK!6=xbI9tV%xXF2b!OmD~YrD!bU|N8x?flyl7F)Gc560QKZ!+VpOqWqq=sH*1YUuV~{fr%%cE^u;w6~;VJ0M!SU-pPZ%H&u<(#JaXr7Q$WUgK<DS>TQf+=qkcTbmZUP<-Ae*-uplR919qZSB6S_mAlstiC`NgDbGB*Ab^qY9t<m3syU~fffjfAnumbD)pm<+!nWm&VaJZrbirsS7Mn8L_~#)gIQBq7f+g#)jc)3znj!0?h0Mwk7DJVc%-dtssN_I^19S@vzrerhqW@XY5Z=Hd{m9HsufE%SZBqJ7ZhrkwHA2!}W*FD$r5*8EN5<tMZc@?^facW_V+HvxW|ff1K+`GOwaH|Qc@SH4-`%aUI=E+kaolxRE=Y+?41O3yZC8HeA^B_=Kw)7Zw|vYjHRmWoGm?q1YthV~G7j{INnX8Tg<Lg+wLMD{L^K*iwR69hZgdRC(360`Kyj|a~h@aoP;7N#Mian;%>{BB^En~+lO0-1Zu)%YDuEH!;_-kc#1RWW<fDFw=ehhjJ~HfM8$l0p3Eb(X})beJm<k+YWG8I)4m{jt7~R8`C9rY()~CzY~dme#5)3t=hMR@hLBlB&h7BH7MV=qw1T*I-pdk>VB*L7=|W8#Dc<mU{#KV2#T&WU2QAsnlIZDx-=b*6j)Uu|Oj6ndX5O6TYnzv;kTU#rT**hCuerf{txKZC#TKKc^hgW|aNd>HtB`%(OF}LY(OgJ#Ln?ruP<hSQ0Z3<jHH)C6H-cqZ$}~7I*VPEOnz4x%J+0pQ8nRf8jp7-X^s3$|shg%$o7s6$M|sbgf!bQrD#aO8~|b!a!c!#`3L*;ZFBEiGIK~LLWO6?W1-mZvj`kZt|9j5Vu>4x32}*yYEw%pb?a+9<F+E{z>Om*E%Xkoe-YlO5=u5790qA9#r{gTf<STBm4n`2VF&9L?<yJ!K~UE!G_!j(fc)r>yuDCflF_}9FJe?VE`A1E12nAC$6s<Kr<+<E^eGD9dmZ_4GulAb@HAUuZ<{=<$!b2(_%S9|2=BQN|r{Kgz=<szG7qFHK{{k3DTA{2~F(obsIE%?-K)+_Y9|kVa}ga!VZw+HwGS7BaIIgNbp77o;dUMwXzz8mCg9;%Oae?QYvmAD1<|2P9*|6Q4!B{2N+IPux!5=+S`Z!atV<KiyUinilUcCH~ZoY4y4apU)VDU(~{WBCm;Rr#bHrNY5p!F)4$mbbMOd*KwSl;y<pZ~_JvTh4r_M2``!z*JP=6-A}luumoyQ)F66uD%XBXZD(P*!@!i&H_ARo+As<lFC{S!Caebh_p=E#b3rx}$=~d56zoG45UMr5V<~^3S!!hHoV{F3YCh9%1IEHEquu?uffbnznrdb<{OrwbTxx(0)VQdUTMVx!y#SpOc^ZrGS;P*r(T>wR|G=4Z+%^5%^_UGxK=!&5(+R4mASW)j1wNuw_3D**%8oCB{xwh48)BD5*xekWYKBhnD2|}(MtNmZ;ka3#N8-Vcn<9{c_Y<a*RuToE7N?i&K4un*{y)9YFxu#*JjlR2!yn*0m#!FeG&19eoWwn^zqN_dM-z&1Dc_TsUN*v*&Vg0A&^+GaIe1*=l>4fB&7%7xmaYf<87<Z8(g427m22L_eg$OT1AC=yx{f0Cj49t?@9IPTK8KAePBL^ng>7&Um5GP3#+Q9u_<{^S-G0(4iSs`mJU#Di%w)SCdv&^`9yGUsji9godUca|1V^U}|P>0y9h28}#$?wBW9uiC<kP|a(F$Q#wmhXw4jjoH~Pm2*u^iHEQ1q;$X;VQ(6&PkDw-Ghm)iic4(@1-hVfomf<$H5vxUWYOeRwWc0xX6YBRP&k4inTLy#^3^-LuES*A)Cad??Dw$RF&``G1+|ayL}tZvYy?-0zcKRPsE5zISsOa(nE;L?I0G39xF<3@GYz8=}ld8rX0bE4DoY{+|K@j;Awb%ipG8l`@t#g-&ATealFPV-L5o6+RsPU0#Jwos~jvLJ~}$CVmHZEbUh_MD;(Bsr`Km&77oCjFD%D}{B2GJZP-6W1xW_=fs3PolyYmEB_$o-g2D26a*GBn)d?<%d?ZaurOJk`?eD8AS`E1b38dKqQE|0OFaqFF;HJ{BM$3>Q#hH{${64AE*^0cVX~`r()IW4ynRrC4X}q9Rd4*Jvo6<}aO^>!TH4_{yinj35>JYIZ7uUM?UNuWE|Kt~;8#&|114xa4hlEVJ()4mfz8CSRP2m8gXrZVbl+D@AZ9T1IH*sPK%4{nZFa_${5utZZDrlnScR*R_?{TB=L;BpU2v%3yTnx%2Y1H?JGBfEx3xxtyMbt|8cQYNeMH!Gzcs1{#YDeLJ#1$%Pc`1~whV^j!7W_AkTj6zB=Kyn|J3~o&^mO)&Gm89;T?0s;TDN>Dh?R49NyyONkt`Hg?PWZ1I#UaBEyZvpqd!?uS{HFvWa3C5B;!O%2QP8N;C@lF{gH0d0zhZ-E!{Nyv+TR}s^iuR40%;5rmQ}#gKLsUhM#}7cfi_PFhVxUF(JO1{2Y2nuv^?aGfGqi^B2?1*+_e?Jvv0R)V$a=#&)Kiml`0-D`?@O;UT1G4fh*?L)whTTX(PAxc9KQQDjwtQ<P<epQvQ~t}Ts>OvT}5D3EqBF#1dc07`iBaH6;vh|@A2Z~b;Eb)Yr{l}?1r>E5}*4I;{5lhP;bA06{Y6~nePlr57z)Dh=l>ED+_x2<FO&m{b?P_0SKgKoa=TIsGdy$coVVWyjEA)tUEP5_QxPflE?2CPdHptqDJ2P*%>zosg|YlguX48H3)Tl^FVfsvQO;iY!N@u%&EAEhomI-ikkXbSv40z0^dIHeOY@6Vwg8b!+%wFUD|LZJb<AR?2)t3!5dL-c=yN+5azbX74R0hz<44ah0`9c=&#=HQ?iHPZ;jEDDBdj^-jCQ|8A@TQSb=EtNFntEhHwYZZOm8{#`=nHo!w4Cxm?Wh3!E6ghorzPPaIX!vVTzaxel_HrjBkj-|hmK%>6ZT;W$nYQ2^I0L?>pA{wobFrpKCJ^YGj11!8IAtRUHUJd4gBbD381g#7nD71(k~{0~Q{u-?d4>EBcT83my;tRHmsV9KuX#^7G*Z#6(Z~*zT)q2)&j7(7cH}iQPnXT{P$*+hJ%a>EdoD*!+hgNcfzvm(PX-4tn^FP<h4BudCCTV_*n!adXo&NYzc)I~4jm~DS|;8@njGT!4u5&c9g8Ti?&H&od!NeerM;B<hoO>`-?3kVO7GY#+dwcl3aYzXRA~&z_!rS5WAQyHZH-^<BNzbzoF^m&7VmFYdTSzxLc(F;)|ekg38RrB2<Gz_<8r8&66u^Mb$(U(GS^NRJGD5XC+UZl5i0%6KxeN%mIg{LppHpDw|zm^Ylm3jD9M8{VZ3I7Y9`Nz4szL9WUf3;-~LzRb~%~95(La5q)t&ovD}&IC~;s=Rz6#FEkxgV5OUPw#SD{(wdapLtTZx|z<U6|2k(`~8p9Td4!IWvx?Gtcqhup<ltCotT3*56o3c9z!-r>a@ANC<p<gu1j(wgAY=#c_Ql-yLsV`uyV1rN}=*9JxF$cN-V1tRfY0z*n)>8Tce^(5s&=z}k(~G`016)jV9_zd^a#>y9T6QX0&g+%_#vCX!8G{poOQc1#<MxjOwrzqg23o~ksW^LT6^}N5KJ<9Vw~~TN;XJRzzUte8ui)VqXpg-On>efla3j^y^M@4Z@^v%`Ay~tbdzQPRY9<H3+ER;yTQz~e{$$FFxjoO$$Kh~UITBmFt*OY}@yKVpGaT{pQoK4?U6dr+Oj3<!?h8Y$ZQzhN?{iEfk>W%9mWs>sF;-<yzPpU<0*e07-_JIuTfRFYBZklYSZpz*mpo+Y_&gz{j7Uqw_CKX<qB-Z>ZD-O^+gSYQMJ3Q6S$F`r8eB}-<8iPtevuCQ;u=k92VFI#=mZZg$){{B>PX~j(0Mu~quPv)Vyc|wWlcO%;@*ZoQ>PMt)fMH&Sz5_#Bn_Arn4v;UUn?LCq&*tou_om}HY(r(sVpJ)=?`Q>i4ODUpVkx2byzvq#I>rtbJpmYVrpTLUNQt73~Gh8swNgbAj--L0bv|DR!)S{k55N*Vrt$m!bA{Ge3;#yGb81Ey=p440v;r>$Yx+fWC>!XCof(FJ`jP&8jK4wG?w>R{VYkI_x!9A@#7{~v|W{yH~s1T0_qvJQ=z#L;|Uf^@N6C)sTig`K}o=mC>T%RTbC5ytGQb|8g9;{Qi9_m;UO-@(UsbOrGf1X>3+?9E8`G2<NC)jKyRG<soVw`s5m9v2SYfgvlfq~Mv<jtZiM9|$WW||oTYQIy%bow4B(H(sgi5lG;;8OO$y+jq7gjn!O^0nDU*6rL-ibTDeo2nx4aN|FouBTh=>5ORAg5;kRWu8V%Ej6gVbtZjrg-UjP;>T5h-<1bF(Q~<v~xu21MKaN0~XnqTRtk8b*^PSF&CWk0r8z%mhg+Y)PMGw27mEk4At+k}<%&NgoAZz#272WGZMrs0LdJ8Sy%WK7_SQ2(g*t@5eMUq30{VArjP7ce)KX5{!nU?$RL!s04`olBYsQdAv(m{8gaF*PJ7Y8LM07#Fitl0sV|Z+vQXZb-7H{++`S6Oo}H8hQ2`G^MyN9s1vR--$$;V-Nm4k(d(_KcD8y<0LT)lPM+@?tPRw(WMc=2=qQLCSjK!U*+*9P#Y3_6vA2-SWGNrZra8Ac@Et8^H-$<u%=+n!K?gn^#K`Mric&vHG5}SPY%q0k0H9e=gEam$FE!X~#NQ@m8TWr_`TbR&Z275@00LuWda0iz8@QUR#qzN-?zcE9OnuHVtQLjX({sZ=d4}PM-(X(S&fHk_(7p*(w;4UYiuDwhC}GWVV2NrAZ5EhseK(fq)*+bzaEwrz*rv*e2>`mLp{0Wf@Nfx0XKdkEE*0H2*`Bw~WfQ;cfAdw*grT=cDf!Z0nidQ%>W#4PRq6pmsdU7J&CPXTvko_?86EEg0l#2=7y?iS0*isXlOopX6utx#nWLQ@p})STUl@sIhe|PPV%HO%P(6Ts=g*R?yow%G!<zxia0)YL@bXy^wP!F5Vy!qO;Ag<fxlq)2m~>V@a%2fgZ)(M)2&>fwV}Tw+>JZmdxC9@^9<)xOGbcDhI<YakAgCAj=1)8tuE1i7P5CPMVLC|&JBR~jSc6|W7J%{d%_s`sBPPOg7L>oHLIz};qOZ*d`cGt-=xmN%tBzvWW8A2%jc2kU_z+EhSg+$HG^%>R&xUbky`;B8J3*i?k=oOTN9UXZke8O=CzbbiiO-+k=3mP&+I*xGD$p`rK>z(LdZB=_r@P9$fky*kOp(^Cj<F25AAm4_C8p`2we|!8GI^scXcWG92{t}dJiIaUoc|qB2-KFPUi}LlglDPY??Tr=>Bi&#mqKo>%31fTOYv#};FP&^{JZcPacRWFD-?GH3{Jew9lt-)|CJ6G9$X!Ev#|Wx<#80a71Pk6Gcn=$onuBLE26<deaLBDTfk=>GGcUkH!0?G?mG9t1^Rk)S4P;d1giqI?H3**<*1jK0oy!{|AcP-xuNEfFwJYZ1Ywo8JOgT8s!>4n-2b<fp;it3R*Niw4Pj1k${+~2U_{jPlU(%hRWdG#PzB|&BZi&oO32-{^lHfFWP_%bv`zY=$NpVjXt;v>naBIjTVywPgeITt7#=SwxmC`Aic3U0Ve$lvW$(3VfZy1H#CRD9D=%IQ&WTk*aKJRyD5qQ7O0}G_DnU8AA*eAS*;TI%O7|ozrrvFc?2CqBVBF2>>1-J_Z}`vTI=%Ffc4o*}oSr6?k$c6;6Ka<iH)R9UxsEhuCUgma*6TwLP34hh$-?;<UQ4VaG!=ixOZ1K<LA1Xp5BzQzkw~oi52*oTO2!)vQK^W{;?zMT<1zc@rW{U-lATl`MP>?*uAl)dxt4oZfq4qmTUry9qJdPiN*%*gr9?tk3PR;@;NjRKFXSr)i0v6d|L9&5LsHC>9x2?Ex}`FugvQEO18>~zB-0~X2@xNi-N_ryw)hFawug~+3shp)^Z@K-r@!?%(b5gQ6g*ip=BXS%r1_~St{XZ!P5S#81jk0*t7NQO2QyoDtpVIt|DOiO3)|-eHhbF>uTOB)W8JcpAo~wluVJ+Ip>+XV2Y?knAo*ZIAjrmlr33q!cJGSKFiOPxTtIICj#b9J_mr_kAY1NE>n{(73Gx<vb*mXb{W=!n<=Mf6prSyA#^#R{G@918L76*Gh{D}vi)(LUugTL{Dy*Cx=&2UjL`~7((mC&ai<Zc>mBF1Ns3qype@4`;@pxdU5aWDw;TWFB+!}T})qX_#1x-p!umga`kB!k}92AS5d{W0)<$y)J>GFb-BGW<JtFE)S*wAyCfrKd`2%orl&nakhb%*5kl+TQoSO!{A5ui8jM4quGSOb#@iZf7$OW*op0wTqKSj@>il2rwEr%h5|eIjyP%08|_Dh)0&1mds;J><9-QerDajXNCe&q)*R5akx8@>wIeJkjryccI|71xdZTopL=aewE5d8o^r^1gM0Jto~}qJBfKxz`-Kz%&<Og)_Nf^m6X_(2i@9HYXiR6UyZ~0w}!=<r}2<3LR%LX3uQ;25FV~ut|VaICfNo-jKu&mO3R_9QzT_w3_G%6w7dQ^*Idq$EQx`CoIZ6Fj(&xRubCTrCS*LghBtY1K_=O!ca9k1A6PWPGvXB|Yd*ZTMA9P!9J)cQ38R~&%ray}#l~F*p>zSibe!4&-~_Qo$Fm}SBz?x`*42j~6j6j_O9s7WXR*nXyYFM82O&DeZ7zL17QtIB+V)zxu*CD2rVa0xmJ*L8F8azU8Y;(1ddbDV99G<1UN|6%AjmTuaXA=AcwGuRA@r^ltu8=!(W_^H3B2gkgfSpkq3}H?o)1Sq*HJvMU6$J^xCjhQliJO)g*%BsY9rv&+{mZA={+Ca^wVqoD@!3I0-qjikr14wg@F`YVVK<WTFVD2?JgUpRE#*wapFO#)Q+`1CODa?a0g-e(S%hQ4O9g7C!{H+SQrxfYX9CQ^07jfoE9;FqT*GaPu*Oe;k#l1A1yHaY4wv+Py;6XLGU}cD1`r%HfuPH0=p=1Mz~CG!X>{TlcT%aRJ<=r3dIFS6VCmOP(P@z0+qfk!bER`j;;c*k^1!SUAS-$i6Og7Rm?@AHHBzzH-DrC*yA{I;r7|6+BOQ9kB`ME{||+%APnNRRkiDFMk}qErM2)_I;DZ^wI)|VKA2PCFg4wnJpK<9mW;`jCtH`3uT_`3k>nRfl&tZ=7~M$P>?Z`pa|=Irjj_TU=bfd|bhJ#^kI3lL7Z6cq0%9Hw%$;@YV2#mXd8m)*!JB&ShA~7VWsCnbS;nwYnlYg+K2QTaKoZK?rtvC(m*}m6-pJHo>Ldd@AZu$+LAY~-L;F_UAZR;N8P~;DGKltw^?8y^R$CCY!^2zf@$ai2CKJCOqkJU(*;fm$cwSh7nxEvO?D_A@cF_!ObzKMDbteItcX2(z`%k0>;g9n#73^zmIT|q|+rgu68cO_)2IOC&$7gd0+^Hi^_i;wQo>J<Iaoa~ajKK%z#&7vSC{G>W{m<C&l}4neMkVe^7msm>;6FLfbtah0C9E#a3TBQj9@tn#(khHM3*tcB>|@Ir5qT<iG_}yeRiW1FLfgC4CubM13tD}7LBLbxN?_*netXuf^*n><dp$foLpY(Q!+YfU);qJ1<hfX%rbV05!3zU8%^AvK$m**4FwQ5eNc-(N2+FF+72eqiwAz>w30*zRDh%J{{u8hatm1)@CqF(atoeu)L3dF9>j1YjPBh@efKm4XIYg2UYkx30n&a@dzQ$1@D@~3#;R-RW&<KFp?N$TLX1qZlo08Vz?awr8ke{%|cvs_{()Oc*Fx?3P@C2;~5n_lK*Q7g^F4AP_I@%~Xp1EI>)(h#Opd%&ppdI=Cs<$HcYSubtG`5FK^kkSp$H$d0<QB&(_EBxJnf~WHnPADUpTjaq2BNaDg5A<^3pT<M5znP{@?)|{J4%y<Lt$<*1MNSzLr<YY=w0{2HVzJ<dxaRg!=xN#wS0zIC(SVx_NSH<m-#mOo+~Ycf?Njrub>krIk5~I3pp^_)ueP@ibo#LBvBWV3wjjF%hq?(JFz<Eje;k~`XdE!9kJi9I5f!}&-(W)_2s(24bE}&*uKai3NvYrD_+Ulv2ECE<L+gC*GuLtLVkZNqcD5DZaSxM`T5X7ja0Q^RO-)R1Cort0FkuN`((fkxLMc|9K16J;E03-5=kp{*ux+x@I3yI%vvggVPJE8>9^)PFF%QosN;K3)s!&Z*bekT<v15Xcjop^nk39))rSKEmb7Utl)zNGI3_T`Pmpw9SzNb0%&!gEW2(-CF;Ib&2ts<vS@3~I@k>jZ5^dFraP#Qyq;KvkX0sZ}Gbd{HAO?hOgtAi9z|G(b$@z^6@>;gT_;>pA81-ltl@x|eD{4d#x$O%^o!acspI~-e-O)gOVJaMs7PFco8PeQ=IUPnu@AjDk66hN6zzXjIpLwL)Vu)~4tS@l6Po6+Na$JwX%CnJX8{<v$(lp*PhT9Vn8)%>8d^u@JYPQ3OzB*A8!TU*5pG6K7@-F63bnV97YrO7H3MQq{>u~J~LV;{#wak?yOPHlk=X=c$8ITtNv=#y;q48`stIg56nWm0C6gkDN`AXdA3(=m<wp3l9JoGWocZ)?egm3asBs6oRPM*x>s#v+NGM;|&nXu>c7mgEJjIpGm)90@s=xx86U_rD!Tdy>zwK~Tqg)04V&__QD+RNvsjKH?pU0nmVcb<p;I>B-Y5Nn)>!ldHuXJ5xcxyy)I+&?E!d<>Ugr{ZNwU(iJqBOeJhjX`Ic0j~A|QY_f?mD~Djx5eAG74t#rx-ukdAb}wIjX+1q+Z7Z)@)XW~ao)|H>t--pC}<m$&6v_xIPX+evMwm(X<%>;`n>E|hNgn3t)+AK2B;W7JdU(HS8V<K^jNFK;2zLhzr|HyrI>0<{)=7A$#%*K>{qOcIB{1^47KGA2Uf_1x95?S1t_zAh`XpSg1DyQhMRtHDmJ@**<IkEk+KYj`%2<*0Bt?5p9#AW95lSVos&rK?ZN`Nde1;-VS_DHqnZzm_HWJRfZ(cR1q5YG8m$##)h)|me)04fhT4yrKXmfm`=X5j1GpUyp|wF;apWy7#??QJc<}jY?&PBis6($QBi+&=yG)cQGz+#VIOKI>Wz75ah$a(Kleb;tu8!GQtLdI&@YBB5B4^)B^K;`d*H-eHfgx7jtlDfZFX^NVpSKqDKTteCQmnllwOc)^DV0@@BAr3o`%|I*42at>mn9t}y2eVdUP^CjfaHv5xwWZF(YoMGivt--=ee#(3udrnRXtMX$&9(pVPUjYhwZ6j2k^hc`2}<!D(@s)oE*+s{i{I5pWp7Zz4)a<cWPIN6W=K}i5GolKIr7W0F*TQVdSp0oc4D(1@WyKs1>Q|p>UTkCHI*Lrl=qTo*YJn6!lHa%}`h<2gLpsOWPznanxn@EM3uOOClz~)&^w44XRY`dJY7oZzo_$HN^(t<KhV6G;9Pfa(no9fj0T~P5k2%UFZ%<os>#?OI$`ZSrE_Qh+KH<qr|Q}gEf*oLqrLBgd=VwMFD4o$3|QaE^J>2Uw;#KOt5fPT=WTtR_h;2_jM}^4ne6cT9#Kz#&pmfC=Pja-gi4%<UG)f-l{4WnA#bme>1Qmt=H7qp2HKg=>cvvsbedZ`dP$Ol1vObQx1lnky7Huf%Z|>IB^<pzom8UW;q)7>2*NHE%4iR)Vf8`XuWjqkHX9uNPjW}-M6WoJD{#;FwdXbNgEj`_JaEqbzhN>^eRg9WN+LFwgNtaLlxgOY`bE$>(jW~agmxT62q1@x1bq^t~NR>L=GWNU3OG1b&3W<KIa=KS0)bdn?3xY*`^SDNOGG3Om*E+8I7Y+B5%QwVocJ$948d1vBhNs846IGBV1r8K_YA8J&pLN$E>G%Ab^p-N=~<B6uCWT<t|&8Vnv-Uj9cu0(|7YPSZ9>g-2#fC$M*rS4-*or?4~kMh=&UTPYtnJk0|Ks4yS4UsfV!M?_@#H*sRKyG3%l%@^%e|<&SQgIlEwtmNn4T05PFBstb5>E7p54pUPE6PmjLn(fl%YF@;^Pm0+qFu5trxxI^H)^Gojec9j-3CCjPqxxKK)$`@f97msHrRU7|18=3S)-tV@t+K+mH)$!hdLFf{F^MLic1@vZ)&}y#&M^F^KOOwX*9tYEc>_lTpFg;5&oYj3lNt?0Z;B=&}c4gYosuA!jI57XXS@|NXda98P+}%2~{|ZStoSj_U(^Mla-5L}+@LbWSk_-Cuv>+3+53VlZx;OD2(L6ilP2Q9iTxw4STQ-=W8*UJJ?bbgx1<FV^Modi}IOt&EC~c?x`;qJf>`S}Bi-Vfhr7rQyZh{DDqrv&#LXLGt$UbSEf=sAR!l~tHNa1!jSDaJ3%eeuCJ5wOlR8we{lgxe8E4@4zNQob^H&~0w`fo;kO&f>qQe?4cg43TGo)|bJj};S^DRd%>9>}RyLT00$n$wD`aw%pAnAex6H^=sE&)u5Jq}aWZ5sSHpu5Hg<VE}=hYW_HNHwz6R4-SWq;xgi#@E7zS6188BR~P0DaAF4nNrmTRxs7TV_Y;{rmjk<^5DcGs5yR3nG=~%J#(wG(fIXF;d(B20r#ZWLRza<UYXu8g7Z~B8*0CrCf8uQH4%DkFOH-%NspX|q<}lG1XQ-x~(D^aN)S`Mq<+{#ArPL890A3bWO>hg(Zk$|LnePBo?W+Q&ivZKN2NNzm*)5<tZ^^{Q(Zo6`_rr#0V=I@WOlzr|AE)WxB_!*0`jX$?yeDre$g{J(vX2>8D43t>CicAn<-t}80+dn&=ATGb2s<UDsr?!3mOq<K3MV1B17%wQuQ2Wu+{2E~c<HN3LV)CB;!Vt8oZ$1u^oqY~*(5R%T2#%#K!^y1jE%MBAn6ECDp|*T?I9c_w29B<(OTG5<)q|{HnfIo+eQ?D{DG4fg!P5}<Paa1!YtR@YHz3a6vAAHD=|w5jz@1bb_PV4=9kcJjF0Qd|8VgH`z{0pLh5EBdzc&jQ~c0*{|{gWZCfT^n6L~G+y^yCaN!=>xN&tn5;*PvT1)1#hfx@4FFR!ibU9GP6xd)%7c-7s1f@PkXX4<?y*e=ftu0b)wU0-Jcx$tzJU4E4Rw4v2YQf!Pqr2K7MVjTQ2*aAy<|j<CT^i$rM_5|~mwa3l&6BM{vO%}LV^*K!@CGq%%8n+$v6e6+7CS`ZFadm#o-M}f<zBf0yvtsM@Yj43R(g&0Pha9bYGT?_u#ahLvOB4ec%T<Abp!(>2n_D&KsRvZZKk4kW8FFXsD}j1D?}!BJvd>-dhl7uQ;%J>y|c31+QQ$@(Ct>2IO|zhGK0~Y5=F-h93itPyR7*_5-=y_^NrtAC5{0Tm&+;$%-fa!z`ZukacRB`W$?NcH39iAdE+*q7rB@<UggMs^T-L0lPUfR?ED7mAn6?D|0;Bqq?;<S4+}%U--tWH<RmMQbwsQPZ{5PNi7W(_?&MG5ceFFPbx$?@pIf|ov_uy&bY$r@eXb$}r-VYFfoEA7T6J|=ASm;UGczW5-m#^&(IC-!zwWnHGp6Ll-yfKG#&GRuH^vri)L$H+b`qAwEg_5QZO{9v&GY`jgt5pDvFAYhrZ~{aRV!ozW(lL#i7P=*d}n-m=JF#-jz#5Dgbru-T(li(Fj-fQq6MPL+igkJ%jFP!VonrcW7AXs&?t>O&mVsx{RQxq0N-S(;qXx<<ip|#43K@EQfUg0(Xz$0>R3Z&ZFbcXyI=A(3)KB*b^MF=YrW=-h^Bfq?f`pQ-MFh~^2ra0trj5-WwITk!V%O=KuVh}>&3V3c{4Qrs{#r<IJa@kxYQ;GLBquBuy8}T9|0$%rOfwHv*O8~b|IdY-8D<4c99(_(`66S8%j5f{10kj{`vt9H$edaa&`cR(yHT7mLYVGal@{lRlb>v(|5l}K-8rU{fN_)ePsv71Jtw}1xj!7lt@O(NmQoaS>zgCSGJl{tBx6Y)^0SNq?g&$#<;6NB*ZmX7$uIfp1wN0<1boq3`zbfQd%urtu1{D#i=-ai$VZr+$_j<4i_G)hSypz0z?f%g+^k1);UqOSJ25HwF-7YGdo(G&lxDg_ycg`(k>VTT<(hv4+G!a#6B}$A@C1FMg2H)h2m%c1-CHh8H`FOfLgEcRNXrm9F}+Frqfzx=!XhEn9KlTi4VVUtKKiy$m#!AjCs4^4*0?1n?T(Gq}{|Hfe>b@dcI&kAkD5Yy9A;u)<oyplBwnAp8(G-zM~QRr^YVhYTQIFh_I_l8)m=TdQQTq;Mjy-BkDPqBJK8+h5VVSI>EGCsyr^;DlkOP*yUsBU2nC7NY1H?veLAwjD>mPu%w(LUTXC#f&k$i<62SYR|!lV$zdj5)qyLt_HT+y`E1GMMOC)}{)8mxtZlOCYQc^vDLDnq`3!|70Rh>Zw`0LRd4Fi?vC_OYctEe^gf?<YeCGCB$8G+6AWUY+lGJObZHfkRBuS(cT7Tk<T5+prbArFWZ(oG1pASkYd;#bM8o$TwO*`#_+;o`n0l9+K;h}^4{(^v?#z4pXrAY?WJzgl|`3GnK|Gdp8EAwN$fCRyag|fjLWFGN+*`)(v1oy_t>Wf1SHa`&ui>+wS#O?Y94*Ne6otPk<)xp`4lN3sg5*?&q6ldOI9e+T_pn#T=qKYg2+;1++sZ3NTLxdp>obxR)aF1}*E!kH|j)o%<!pB?WAx_k7LC7{$UZOL1g(^Vc8!X&t0qBW)pXhq2e)R-|<Wod(adyELAKfhHWS*|r4}xG*P2B6&@c>^ez08X>$o2BAC+cFa<&k0HNoyYIB*q<%!L@p(V94b6Y$j^?v0MWn^>aMBJ779HWSyA>@JuYIPK|JC&3Uz3ezDDgdv#;6<oqz8w>?({|7hm@l}ZD^cz(pe7f=G>yT8CsJ8YcgbD!;-{f=61>f+iozrdd(tk-qKngLQQDMtBdf{sVzqD%qnx!ik*lR0}lSA%UD_HzwnJ7j-Y)R;j<S-$Ff{EV6^AReVp{uk{U)L98@HNCYeLwngly&W<qNJKsg5_Y#N8=wgq6qAyl7?9XMCu4IsHckONrn0c7X=K9###=`!8SqPoR)6L#5De21p!oBx(Y<x>f+(-aKk+h2Iqo>kiR}%fKzfFq#?ECh$RD0jcx-ry|8&Cft!NO1hVLx5u{#>(opQW31&+!eUY&%HE5~IdJ5C1NN5vL8lY+|4MsQ!y@S+9AC8HV@Lh35Kwf&Ch;M%wx%gIWq1oW6v^cSHdKyge-^jGntNa4U{wvnK!g6hL0ppA_^d{aC`;+pGdcf`K2!0yuZX_y-or>~|^v`T~~4rT|cJQ>=H+(XWy=N@bYdujDpfizb&qaj$LindJc78X?r5psXc+$P+1fNjVclQ;pTY%1$wAN!9jfj8MqqRaH}`p;t#S7=90X@j>+GSr260w0gZDk4YquF2ig8K9XIu6RrtDzkHsZ8QrEeq1>DCCK_;Te<Ejq9*7y^7>BWQLP`YZB`VAw+cS)LvfU|{Q1luCfIVALshmzGkz{w_|z#A+MPok=piNfs#c4hxarDl>9QjR#rW{6yKQ-<%`Rs*``6aLX6@~TyJMJ=dRp+azSb9a@*n$ClV2N*>5o;tG9Uv8U}fCJVz}tM5(fb+;oOC07N~U3CR&YxoT<E0BC&Zpsw;vcSZMiLxeGM^N)s@mz6q9hbR0vn?D5lc?mT~i;;YwZ(BF_}zz|d)t<_n&l2|!#SyHhj985xZXwT|ls8odTPqiI5{F?D2J%MLIvnl=8!!uzQ(jpXLe6ekPiCmoQ9eeP1DvnTlH#f<T0|RA`sA+G#Y*>G31yQ4xM6O4i^<j$}8lFhUY!C|Ldvk)&B%A?s3$rGj1ZkQgN{SdT(B7usVE3hTeKFo*;%bGYG;@M+3nH4V(y3-jd>bLMPp{h$TNL}Ugm^I9PO$|lGv7sY?Q4(94;U|!>cqw1aYqt!372;q7>D^3ZsOojaaK-fdmKwdLY9bE8_?7%zv$uHmH1m`>(JqJ_QlVO+6atoFP>CLMEJnfbul#dv*P~ICy!id#ZE7>G>}$79rPAqSGzKJ>@vIeL9EZ@WFq&^B&gh9a<(l|ioU@2q#~c|{n_QY{9%H<<1DBT7+|Dss2z2Q$wr`mFUmg460~wce(Gl-rOy?^kyjP>MU9)1PJhk+rp4+5hK!wOE#-8N$z!9P9^|Aar5@!ME?VT=l;5J)G;+$>9W?p-GWZ}dM7Te;N1>x>B*tkT7F&KeKYeJsI;G%=Z>87xW0swFZV}0W=6l(-2uix*?}Q92($$R}sa+s^t}x@Oco~BqPYoA_RrUJVzHCPu4{MKOb`^d{Or^Fh>aLZYS}_hMgd1>YxGYbQd(b6pyVMWKOfDT%7yHt~lkh@Ki7mJnuY(#HbTni2RuHHr#?`V=QR<<vn2Rx>-u41=lgSD3s<r6aw^PMVMu3NuiUYoaOg~{NF%r0-0!!&mSF+%U(^rH7eTXo+tR#cI4f|p`fCU}EpGn{TONv(9+&=r*L=(2*9%37s!!-;lrM~X0<`)4_3|2if7E>qGxfKWzgy7v6coYw7A`OCN%V+q_&x)Z%H!jR!$Lu_fTI)(74+OY4T~=?f4g@Z*w+gXe#>=;;Zs$Nn4&hKSK^rB}XxY$1mr<BSUZ@fmCrfptfOb&I9*U%$V|6vo*=d5ae%ewGTw*Zf)r_B;#$@i}&!~V-7!S)7f%2m-SPu@+pH3r;e!c0LF&c@*Q2J3A6ez`%hkEwo(;ucThRDwR4o}Ot9Kv5JQGt{KJMWOaxD!z!V%ta+e*hA!Ku7VGB4#`ML*Fc#&nND#`RZ0l3HyJPkPU9pkz~U)!xGt)N4_$%uzbQ5DS?NPac6)zx27unKBGGc&Sl4SE=7SL{i?6w66?+#z~I4g*o0e4=xcc+;R{RcKC$Qr8TEnmXhtn;B81{sdk~(Oz>G%UwL>0!)?dV(iT+#xhw&umS#1Ed<3Q`9y8Cd0A|9))IiK8>#G*p>fP`Dy(G_Q_6-#>U_h+c{sXXBT+ytT9S8b0G4n$W^z^FGP@$#-M2)aih7|r35?|Qz^Q>)u<BMx2vmz55}<g>?(dwEcEdwnd(C>kk0@5EogzeX1%J%6=>2NRCD6-x8OnOypv0pLEmy@BIzaG}KCj%w#cANxt1qYhUZ-btRm*IRur;WA0eeDwd8rp~5|C8D_}pins#RX$u5JGfS2O@l0Z?@Xd>iNsSgcD(x|S#ioyj95+}xE3ri<N1=j13?VlaWf|_`EwJOmVoY65Yb(Hm6{5|F4^sOPW^M%u7krZy#<dLM(m^iiyjYymD=5CyFI!LLAuu*5etG?>L;cS!LH+C^)&f51^nI#E($uR@&6h(S~i>_EC2z0VAUqTA-MRG+v?@*s{s|zzrdaN4uGv&ssZrQ#hI38W(>o<OBq(8w-)R$^pkdR-*nEd9O+m)9P1C`u`V!><q;cXnJuuEP3;x`(*6cVox~$sDw7v8P@`91dJ$kGRT?1OfgU_WHi?ju6^0tn*n&g3X>YHG==Kq@y9SMmEALi+DZL|~=L!%hni7k~NI<(!Mg_S&kPjJDS#vsI&U;$E1bG4uAj1ckK5gTj4<aSdQ9@}#1`cJPmF$IJU5{@)dVb(D@dm-fx<{?{J4f^ZA6m=64whgD_B_yC_q8=*HZLCiS6SM1P_<Knqo!Nv4;6~@8hrc+gE+6XL35`4h3Zh8cDkvvDraBUuNO6b9Bf(8edU<IlNyjm&2;w-@Fp8U&SPaMR;DUp;>#IAz|VepTMe>HmUF*|bNdR_$lytcM6)uIHpN2^kU+|T{F&9zf8H}gL=5;YV5{R67`M7g^k5`IeL#4TwdyBRY%~(IV(G$LqN<k9w0(QaM2WA5@?7F*+Mu;=fs*eWD^(wHLyKAv2`}gxKq#}lHZ;$Wfi(jYYjW5N$LT9irjeFkRkrx*t4D_}bq?AAL$DCXVC}VGmV4EP=kv#kJ&d%|J%s!wz}yU4%CP5?W-o|X&w1fkXd@p@sJ`12<95KK`V%J<z^n)jg*g*UcxpImf|aolTy$(>sOCMBL~XxRKi_*bY|A#}(<g#%I16-&pGGp4r`D3EjA>*ob%F*me7}S?TK|3Xyv#w}=M}8ABG`H`M|Zjk7b!EbkjKcfw4cTz@6K-+I}dMIgN+VmwM;O6)F3Esi|QSx)FCa_@TJ!pg{fE4$~><tSb=T-;I?JnBB>TMoeRP^Z$7r=g$$HHk|N5yv<wwvn+E6g#O9hx{I;^Sg0EPXbook{xz|oEAM`W!i~SxGfNQ4qoZSBVhNGapRa2hVrzKly5I8)#Rn=z?*tiifLM~fHawbevjgDuKGvpsi5!FR=H`Ip)N28;H#tEPrK#q!Q_c`iPxVoGrvmlo!WD%=YZDLv@@A$WfnMUP&{kcd64j{y;vk^(d>)=Vu4}5>ZKV!6rDqzcc76NO(0_P`NSrXFeu-3+)f0XCj=nFSU{ISobPbn;s<?<>*#i$2gQgKuLER5xGi~l=l^+KFZC|o5g3ZDD`Ui}Am!Uc3|W<l_5rRYsqen^AnCW(6Ihp}a=dI5h{ro=(MUCqSVV@?ud5ba1WU}zK+L`2E0^C!P3-1a~EJhAWN5I%?*UO2bWY6VD~u}{rbr8``rnGL!b7pBb)Ugw?)+;)&C(S*9H+T><<a0s^<YDWT|!UNwRx|=7WS4>M~?7?|}#7JnCCgYEadLocO>&ydZf2yrXdQZlK0g0giw`e_Z;k40SW!)vxA7`r6$g}sTFOls(Zz0DfiW9)=VG&oPkd$44w7JXD`l4d`3sDSII)G5g?jkj@in)UC#yzMO#YV}Tn!MCZgjtbN$w^h6SZ*&=%Q&f)q#GTGabG5BEQ=nJMJ%D36W>JK1TI5g!GZ7Z4)kTDu9VR;!+4+}h2<<AE2BWwUr@;~WX^@Q!l7h>sv>1~VfL*<j>u*f{p72^RFoQB5?j}oFNvOhOORiv66e;qiaMJtz0S=QBhK>~PTyHlCYr~TEiIzQ>n-%e1TU&jOcIzw(LMrF0!tyfy)(T9Gk*>k!MDvrkhJYQC8aB6I4dBR>X9kN>h8dN;{)Rx8^>>C_)P%Z*iI<J%;4z%@njhK)I;Y134Z_uRQdS;9zz?68lJ@G2)EABNDbcdpu_2h06Z+#3nRCeGB81m+XQX9YDjZ=XST@{Yp1b9A+aF~rBHHbh>Xa7R|y}O>`^g`z?qdeJHBur9UjqODw`~=*}Ja9C2+qKhV2ofFW`9O`57BS-c1<z`{=>9iP458Ogc(2f7?+1avV=xV7^3Ue9=b~JJODzC8)KJ5`@l;lB=g9O0-n98(J2#!rukZ;k_iTI4jT87y*ZY)yZk%ziF|qPdB7;oDKZdkTK*xnK$1d08pV^y#OV$f@o5k`6x%k6Sh{#X!k-}oF(b4jl+T=p%CbtBvrAJDuEbN1>?8j)=X&mCa7%R9Z_fK?R&OV)b_5H6^(n4hRGL+*GgGjCq0g^7r}lFQ?C5`Z%F8CPqZHntK-3yj?;2^5Mk8lZ=aKK*(wT)Pfx_MF_D#3^3%TC4nn~eg6-{OXDt0S)WM>N{#Z+L$3!vcjtw@#*hy2rSe8h}gvX#ByQ(uYXxHyb0M;vaG5~>z>scxyZeb&DE3CsMlH5QxILJwg=}?%j?}f_HH&Pemj_z+guO}~rzdU83&4(iM321PMR|x)n4XwKaa|}!?a>L)RFR{9E;u&ZVawlfQhkHZNizeQ2;}Dq3HkTM1naz5=7>s-RKX<>)`@>Kv-FgqvSnR6%jfWvjwddQ?$1_J)dWr@mUFp0r3De9FeuoW&L%PTK?JHxq2~U%gBk+^=J60gXR7gO!tMH|6Y#&PT58z5l*2$5~PDiMeWK+VrQxHPaNURC9u6(TEMJ)bS7=hmj0`KB@e=Ne?aD}Ta`F^6ci8`#2%U955gbkK=p^uG2X@<YH7IeA0%qM4eETj6}0_jj>uqF9gpb{$FuI}4@E7gaRn+0Qf!yDpB0-9@xBB6l!J>Polkw%C4q`4Frig6Bk5^DN`9D-{E{6nW7QqpLC^J^KzF(XogDskV!?DnvEWTp)zMelI~<oBauLT-PFJhKLqsb6^)yImB!D3ja|>V~n?_=SbEgT&Qo;Tq-Rry_iqGEr3S>Zr#9!0;EgIuIl3Wl~zn5-NJ3B3{J96^C+%&YG=TUDtkOC|SpcNI1Lf@2hA;Mc5*K#EBy@B!C7&HrZdK2Rk%4e?gFUrzrc{IOivyPG=Ovh1+RFKmrTAwa22W2Jd^3Zx56wrkl1(G7OBg9P_~ftuDL%T^#mr<n!N^+jHZsB1YUtChrNCMNsh_sFZ-YhgDI98h*?oAmiS^nyWX8M_S;L4hd1|rbzGDXPvwJgZ0cL<85|*dkUY~3R)L21@^d)A=0>y;Cz5Th~*#p86h!AKjAq8=Wdh)D89MG1{5!JsPS@b5vMrS!Rd|cwpHMgakk;v%*u3b-o53s=*O0H%#kw3j3=w(dX}>!$1vr(_#_TB4TLdsoY<waxq(1S=b!?t??`c;CS{<FA&k++qIvumdFZSQ%lL$1?eO+b^xr|LLyIE@{rMAjZe14aJYp^K7P!P=Atb}eJfY`2CH^Y!f~QnZUd}Z7R;YR@2FJIZzErZDb8xGE7Hnmi)OTn`JbbF93pPfg-UdP<oX-l>RUFT#2c}~e2i3x>Pt`P<+T&5YxwS3OLZ8e$%S<ysB$TnITwMsN4Oa3KnLx4%tj~t5ohe3=K5m0aEer)XxuMCM(;hOE9j!(42P~`BVQ-<tHDl`Sh5yveJ}BMTq7Go!8uv#=T3JHzt0g`FEnjvnUX9m&%sRca)anx!+GY1Ra0M%Y3+wPdM}hqR9&Vw#8H~%QmqR41xDTXLQ_IldE7BM`99AW>>9hk%*t6=amYJ;+IzQQP=`h?m`|v31k3p`POcl$uUIa44f87B-wW+B33bAklmdCM>o-%y-|B8dUn?>-F$da(fnb~Lq!i?jLdrgDJJsHjz%5yL@;%HD3KKt}sTZSp&tPZo@^{mbIcJYaxw@MG=jFvrQgE2UoBnPSqrWyF%qCm9vD}!jzaHLGH5dKP%sRC^>od0Y?@}c-uq}kd8o;Yan4-=|%eS3*eD-|?+C(ep_J2)m3q^U&*>)SWz{y^fV4uKGli)|<n?=2MxMcT00`n|R;StflQ%H={A&TV?C00n@<^MX>UfWjz6inz~mXUGidY}BVl7<A004|qde*@hA>Qu|l#Szgwzq-X(|QKBq6YUGC&nm&=BZm!~;H9;gJa&W925Fa8%UnQDEBER~DIkSMIDCXD~ctMkBf*QmZ8WA2~eS|n1$>`I9*doW=Y{8M8iI+n0Z3|4apd(P=Sd>-pWCIc*asyR;{<Wun1e7H^jAn}ZLy6>&sUc@!rkmOCQECn%&t=1g5OzxD@TqIqb{4~7_z5j3Z=LRepV|HO%zzMNAh3VMJJ(dF&55?4(AabuHr&9GS<Bul?(jNJY+w@r>1h$NoPscykkqVdiLG#U403(Cs#ai?N_;Gs%Q>ZtbR2QIw7qq55&1+X+~_RoHPyQh7t(0PYrg{9aw&^p@h(jc^n#s|L&2VU!;7X22tcl;`~$EuAQ?1pFgl!DSy1i;Rz&Z=^rf}(muL@((ZiXM1eGV(_g^T%FnE}SR?Jv27722dp*7ztF5+b$#+8zGo&&aQek&Y0tYLa>Fn}X<V8%_i#g52my$+)bL39f_a|;G$;ZU3Dq~Kfp5@qAAF4nP!xTvW-#C$=!CaQccU$*O@?$fcsn&3GJvCwnUR>#u<;iJD!J-%)B`yMOzEy}Tq7Fk_BNCAM-xCLCnmwax%Q|}%f@xpr>(D9cIK2$w-i0ShrvD5YBwJ2^*w_C35Pn6S$uik)gLI{r(3mb~2#*K>8y;*<?EenQo7KGSburo1Qu$0kEtx8WletX-}Lo;Dv=&XEZmPBmUZE3kjDhVhkNLs(NDK43|5eRO8)6pz_ZW$s|XFVu7_{w+&T+CcC+gSow(JLjKAkk0LJl(cpQEQjZC}USx=W>WRss}b$ecc1cxU8#UFQ4Xss3Kv>ln~SkIph(WH3MH|0na(#ETc{0)0%M*H<<<}3@fG_D54X1p$Xs+n+qQe>2&!}xG$p3ML02x&~TyX9Imlk1uMDt>w`Xo3Ve2=!n&>h;1DQS>yMCUt~){7_{odXadqKlh4P;>9`hzPw@^Ei<WX;GNsqWJ=5g1hbv^-(QQ1^jz@K!*{2_41E$tqCT->Q4z8O;UgLF8IY~6e8y~b9Qs{x9_c3GQz;j(>YtObU&<~A-yO&Xv|xQlK~WppIK;}_uyesaI_VW(ON!G36+wsF^<%^bXSoc4)f5C#^o&h}3=xE>S={-$|WXrD{GV9++!5)y{597Fy3U&cI@A0YX@X-T9!f7(SCB$j}kvoe^X)R<t~J>$R22&e}lYOj)ijSf26tuT*91}Kuc4I~|xS?w&ZQES&Eo#37ZPY7O_plbf>7?jwcbZ8q-o@}_iMz-X)&rrd?ABqQoqE(s{{$z={_D0}zy~T79!_(Ht_%R>(RTy^d5;&7R#j&Il9Rb9j_3b(S{O9L3-B{_w<8Afz)=d!$qST9TN+>)_oy;R{3rs%L3S(oi(<zl)eV=j}Y4XA>-_ONZ=kI%!%6giooY!z3hms=<qpn!<Fn^8PLq4HpO^1D_hs@x7dzI#$D)AAz*&JFJrdo%)Ol6m3Fsy`zdt00iXPfkL9o3?(W=n=->xACZgW0>|O!Coa^GoVF&rE;K5#p;xIQG<S)g#7<6f3D?po>CD?fI^wL-F7{hbV33851!dzs>Tkg$ZZrxLjYDumWLN1Yq`_5dkZ6gcYp&pZ;D^(f6(<9LtzKacq_4(XDb-=N3yNK_YGf^LF#$*(0Gnf*B42Zj|OG1IIz5m5e{aQlVzpPkd{@E+GVuvnN}wL3@1JhcF#z{wab4ZMLW-hoHr|qqHbxe|rjP)`8}AZ@^@vTkRo1pu6o7ZMDWA7*G+22XupNsTD#OAhWqB8Emt37{h`IF4WLwMBy6~*-Tu?a=~v!|LpZ)?2|{V6SLAVjW|6weBmf}Yy3D8Sd&`7V<Xy#&n|*_CWkX-aN(FzNG>y<{x~A&*S#K)*cTKU!iHwcV=aGz3uAWqMaLUgL_#Qh+EUM15>=^|HiyIv;Ss%4O-aOYDs|{j_OT1TNzkd98H&1(de}<LiAGdJ`5{zJV7aCY@N`h!(VEbV(BLPRHHiYQo1VuFhTt39ViTx7Fs2IH<WM5{Qtw}kgS^^<qpM+w_@mu8@0#GaP-zI_76M+fu2?iL$U=O}zjH085tG>4Jhm%~0TF;nt0#Fm9;lA4V$YM!h{6)OU&*QrSg@2*9I_+EBDy;H@6|C{H9{_IHM(t~O<?AK7cyQQJGoA9_<ATjHvUXWa#*R@^7u^-LP)ITQlR70t>n~x#uxF<1_ErZ6oe*I{P}(knvIWtmh3&4!>*%ebIT6<<s|fb!c{Bj(@>R86g4E!NJ+t(<})Qd$nIq|>!sc-@4gaE;QyHnwSH&j3KmT=4@{Uv{O4w&Np$pND!@$0d)CiH8lJjWy5m9LJX_~lg{ADJ$?ad0fi4epL&nV0sV)jD>4Z?rRHREjQN^NRbx5bCkecRWTJTIg_UBnKCsL6?%UT=yy)(#+VQf%kUMwe_@m@#qnODqPgt58f0-OKdulBz*s(uzyxog%axQD0&tqT6MVM*H1%dqd(bjg-|C-kk;ifmq9>=e2kg23q<QHW}^@^PD4v~+;4n<e~(;^Wf+G9BA|WZqo{*S`v%qi4g2fy{%)0x~pg`=zG2K_STb7Zz_~({u@R_0SXsv4o7j&?X=YZms)ICKyOhFzCYw_F~+{V2oMi7ZLcP5-w^~6yzq0rFtv?S`Iqcg!7XWyZp*TT}hIKCWIc+zFdCDK4OJIe33RPG8Z09L8o;*{J<C-$od7OWWAP^^ax+OYYMUE$R@$UlE2Q8RE6945!O}bSzw8KjlY(J4+_p9ipLr|8VAuhYz!}_i9&nC5e!{+R$5xR8{8Zd5X>a4>bLm@tEhqPu0^n$L*|+z2z9Yh&vDV#tLU#ml`<a~Pj*3~Im;+`#pAPNC+$st?5yIUtOfT*@}X99j;2;<on=dcF*-))yYDp$3IwCcZY!_p>Fd<tIqjYn_015ljvi_aUG5$EK2zz+6G5NJY3f;s#We~gc1hP7kJBq5@|O5yAL)1YHya-SC`S;}{t?e5+wz5J^d>qTj~x*WOf2M7+(W~xFsd+RgcsI;Cvv;J44B?zox%%z8fq(WaarDkid=hF$f4+S7MQ??`YunP8y5_+X^2mw;_Ms+`YIOSl?fX){apAiO|)RoC7B-d;#mMC7d=h4YR>MEextDJ9gf)wYr1X-(>qM+c!hJH)hT@BiadTroVM!nBi)KoRrT~Asj74aB<R$5jYYo+8Rq+uZdfsa`)aoL(8}JhHY2!*B1dOA(S|sMPh2$DOf4ySQ2aN9K$|!~7#*{ouA%|sTZ`($d-0df@g$;|V3-7jz_cgrxw^<{QRHw|f7OCE3ihp&_-osQ8g*dQ;Y3eQ$3BBbm{wCFnRKSG=jHolR~;)&?@fjHs6RanLiqOY@^Okno=_eyi3z}GtW~b(^8@O72s1PVG$P-sgQvqJz3=HY-*_jzg!7HpB!#}8Y+d5qxyP9XfoQ!oO$I#lPflzSs6o<}@cKm2iDz&_g<_j8m!KE#?N6B7KZsVR1u|Y4u(;r~<>|(iUQdF*LWv_orG#e7Ht6yC8<K~an$HVkt`Sehx}*+nc>xlJ%WJBFG6Qbe{JLcr3&T&EYggDQzZdwBX%CPmjQt=TY>HFiDdFR_k828{LG$hgIPzvT8Srd)t&K0Jou@Mm0wN4-s}+P0VkeSsWQ<S%BlgpW0p$O&kE0|#{@i81gw)ng4S!HUGnbxt_Y~CgC5A<pETf~}klHRS8S-ZIlQ-}ZORKdNw0-IPQ+%by0F~sIG_&R;zqzoKOx_A{*O;9KP?npqOr;X&6V=+zQOqS2Vl8#klK(AUz^FB>lfBs78BNT1;nLXx|51kqhP?J^qN5boZX}h4D5Fa+y(C9NOQXSiK%Z6i*9m6}CPF@MXJLFef(96*3Uj0jp~5D#cmPra@TwEHE(ZfIl!hxxeE(?{{9JDNib2=wxM=@O&sezUgEVKpiQ*Gp!0}gH?!T5tVF`^n2|x2&k3nAM$I!;6O44aRNkxK|itJO`A~8fM0u0(0b5luyO>vIw%YqqZQ$+>D+o|WCNrQU<%h=AiGvlv-zRZVj1p%jUSb;L-B(eQnu2(hP=B12V36dYI(Zx1UoC-g~5ju=fLuI&;t=et<SWm2hPkE@0JN$zO6vxE_a${J~xmxV_(n9}Z_5EV~`@`nxUlMMoKdkB9YNtZ8z{}-rTB;^mZ64;OrlJc3Tw2iq5xiR)NI<V`s6Q2ShSwic+Hh!XkSjgHuToDjJL?wx>YN*~i3uXJ=KUNBb|Q=<zA)*h(>5AlRxnr%7v}`&9wfasV5Jc%r29CB{O;JB@2eXpR<hcs?q=XIVT#<h6H!cHqWt|FuOtf@&~k{UaXGD$P`>IO21!~w8GoFNIz6i{l*Pm~6$$cP>D^kRtO7jUv;13U<U&Uern}|qj2y$sNTKMcOmks^5L^pu?g^!4X^Hv*4U@PLU{U{CO-eP%fD7(PMitfkU*J8<R=^S@T_wSm!~Qxivt${Mt4P1D2Ie(g_oPQh{M`-L`Fs{+aFwI!r2B%Rf(P+Sq%sW+iJ44T1}W)qyUia`W4SPI_n7Fut_oJUg{Imb2Hq4X+oulMKKHZvIMi*4{M5>FBM1U;qMV?H`Ttt9A_u8Fo0KtpUEC>r^vwb%`B=i5*?@b|xNP@F_<9}fU0RP$JE>G9{lbu_pPpQcCbY=M;82Le457+uQ^)4zwsDU{yj(Ig+ZY$929%Q^1tFTZrcYoLU2r41qWLgMXoGr4g966o!-vUUz`%GhY5j^5PFaM$%hBu>@g?UIW)>e9N#1hppIs13p^8a@7m43OZrfaEl!Klo7HgMbqdQfNfv}P8%Xm{WsXY%!4E}1-wu@})kCFf@kD1mz2s+*VY#T<CEr@K`9I`2KiC=GzlO(M9@Q^)JpU_@m3#GQHY!V6Mf&Bd8`5Q+2qGOVAjE6pCB~fZ+!qI`<&l@&D)h}6`P>U~_cG?ko$;R;RCgA-Z&yI8;3wu~^fa2pHkNvJ0mI$NZra8CQ6W-Z{vt3V}l<D$R%5BT(-4D>QxhU7+Rj|@4>t|qY%G{J3R^rwyFvU6h;Rd^&Dak`*Jr01fVV3*;P#-`D*vsxlti3jywh2Ol+JClK(#RB0Lic~s(b;|)I7Y!&1=hG!*D3IwuA<D1J}^DbfLE^Izxmr|pY>hMNtXlir+OS1LDx+rX?FVkSVF!}P^+E+`$lOJ1lS})Mw9$~-rdq)P;waEr0mZg`2I7qa?|wsK5{Q&Hh9fy7;t3>B(QRTf17`=rI-K=F4{UarcVUDp8`-FRZ^)Auq0xmFRZ9ZdY`K365jrx+38)QM8<@otoK0wpO+>Y@$t<^x`eY=<x$m_lNYHHoKa#chcE6#TY^ogj!5mgdQ5Ob_f^2Ud*RleW^fJ`r+YgXqpy$aD)ljmWQ`(>gHjGSpt_M#ZOD-;teJ%Roj9cBBz1rZs_P5DR&Z?ONk>y0xObhWF(o=lE{rNa8#0-g)pbUtC*5MC_KrHv3D@zWkG;PFA_tM=gxN#(!ourZnQk#mg8AOg1K7uxfFR<KL(;9&JB#K!7=@CBT;NszV>SOdWlXB?w^9pL1|SogRGKe_(^<U|6XT&5@F>@b(><~HKMc|olc9f4a)HuC?Z##2FM9ph3t29nm_y#sKj+d6azsduC9a-BUe%4CD_?~iJFDMbkDDm;|0f43^v}ObGvrI4cp}yHJ!&mDV1jbH9ul=FY;K`vgd=}R>;NH2hhOT1w0r0xIEUpiPJ|4r^49HbyFCYIsd-Kzh@K>0@T&h{#uo!EFa>j55oLcaQO}%ScQ>r=$uKD)8FSk<eG1%e;xd8^<NL%}Lw(_|CdFxTF^4oTJ0@P#8h71pXmeVP1j;?RCIBL)%S{7TDW0cd;~2U`XFcAwMH}Jt-G0HkrT?D*)mC@=cq-|@0DMk+s2_IL94VKWu?^-`>o5ktGeE9Tn*a-v%)C@~CD35kbJ|Le-sZ;#<)y+Ieih=^9303J2~+8D{BfPUx#><zsL|vIHs03XcteDa%yvZ&h%V=>5k+t*Uew}qm3Ax1;Q*7A<}g1p;s|bGnF0ipMM?|EJjORU6bTu?nC0VSL|5T!oLj`rk3nb9aemdQ`HJG&(5F^C1TTicFN(McJ-QC?I>6Kc1U^V|xtrV&Ofp}t;-oZQ(osf>y1w&!e)2)JGh+EdAc|1av|GzzmkbFq$h}}587{&8=wdg|!yJPz%oNn7Bj?INR1MP&f)7`4U?z!*b##KeqUj!SU$3zFmi!{dDzxK&TcoK54Zs1;799(p1=NP7Sf`3r124vCp<rKM_d^_tQ@DbN>J5kZ@WT63qeY?n7#i%NzUiQ#$s^RidST7wpfazwZp6rgXHELEXr^$fDEFzRqs9~eypmFrur4S~GMEL27y3R`XnY6Wmyh`-FIF*+tr+eepSed@JLC@%%kHlBuqJeS&|)E9F?%VaubFc_Wa60{m#4H`Sb?;W)*4g@(pbAZ7faH!P`(lBz4^6=O%;&Qe@@jUus*n<^=AgYoiiZ1(Dsi27GiABoV=s4(NpZed&sqv%WNto`KT-)$|8^}(9q}uemRN(1ig&5mYvCL+_G^<f|jaV$}djqkq06S*iMV##r6VW?o+ViE<DQ<JeO3|fm{X0$X<5#-=x=gSU={?4~>DH16S&f%{3eqx2`qf1Jm;97J3lF-MvZF^kVhQb6eMhD?oeBsJ<btW&fMSwH02$eUC|%Ov9)1Fx()C$rEv63(}__YxES8p|_S?%csh5ZaUbYL+U$yM0Gs2umH43%X<p~ELWG%bEOECj~WV0?|y)X3*nyZG~x{r#j}KC0u;=lQM^~j1l7)=+|Xc2jKBB0uG>;Gc9WvSwd`4J>M5A)05)}s*iEt~OWTEO!D_8m%!{SRgNj)rtp&>A-B9IYJJZEBtq>*A@Wci=o(D*%Q%ek=c-SnZ)XM2=Jxa3i5;@c_j1nNUWAT!U4qYj!267#qP3cl>ET!%xq@j$?2vtR>A3&}-TCt~ap%1qgwYp$nB+AR}<NnAy3rL|csTpR68<QDckKt@G?ISkOTd7rQF}<6!WrHgfJ^c6o++ScR?=Kv!_^$gf72v%v)eV*s@@zv$Wkg1VI_xr#H1>Z*vA{ky!Bkkz4s^V(@Q*HS$?tOz=j=J3EQvT5#rGVhY1ECgcmPISca&D;1wD3jm^T;bD&k*8<J|)@?f?h!=v9hwD(wKsn#)EITO~YIq-fEU?UB%y3>EqbP-qiqa%#Jn2l;h6nFOS0a-mE5;WK(O3K_65+zDw9k}I5DNZ5Oi5H%W=Llg*F{ZA2_z;Be`6=igwsm``43gg)Zau^19^{K&BYV>2qC2qav4oMEy<}D;MyjN>zOx5;M?&`>O+CiGY+7pKs`4GWP3b85EYX5kB6Jc^+Y^5^Eq`dEdSuj+_RBYW9{@shT=?hCzn_0q$!AWK>_Jav<L>U;7aJ#ip=||lPQ2i<~fi1OXT^}2>Ek(nF#qT;epW_$(|K&3EDReyz9PCe-9p6Pdy}Wq*b~<tami-=enw3?ZxSeU))?+qQv_*mU>ib!%YK4_ZW;f%w)4yuV`>+5^;`>>&TwiRBPEc+2DWk#Y;4Ue^{33XO{jaCLP_&|Q+?%~m;p(5g1K!}nZ$!+Yw^i=~sO$?s;w>BoiS3mI`god}$v)UuqD53CDGqCndFZQrn9T^x|G9G5{3s~_o2&0zvPbUzGe88o)r0aN!cm_tZew6{@2XdmSoZnF!X?Q`nz<LWGt5RmEh{%%d^s{-S0VOAW;dTD3C!sS9n70lWs@;2Qs|rm*uyB_SV!K0{{erVCzhGI*mpV@AjyB8!BsNBPTl(>VLX{|XKM_pi7;5sRjv;0kg!3Kljv-3ZGW)(Xk(k-zQ6T)PsZ9yEWTlYP^Eu2&ZgHL_FpDxcQNhIpYU<g)ID^Bv>hI7teMD%=BD=b&GO5VE1F?J-yCm!6O3@*$6MRwGO4TlJ+U>i77S}`njgJ0CF(%{l&|db+1%`v#W1q;D)GLe0?_*$yT)Qvcu`29ectFIfPzef8KIRCPeLKG7zlQaZxv#tQU~;URVdDGBhhf6)Q%MCdeWoLMk?o-+oed{U^wqGeO!zjyOY)2+}P{M;w3cA<Pi?WPT|^QvUVmCnHJJ4a0lbya;kIe+!3c>j@|e~Xm_Y=zifQ=6_^Nth6teS?NeKMQhoK58g1@U1(uWzoOk{j+R8Zg=qKgIB8AU?0%SQlLC#`Mbh|)_C2V45#$=I5-m*rF^Y+B4TNt)UL)4e9jWPD_{3;J+55wnTMZ2ezXFz@2y4%xxvxOJfj0On1h|EjQeqo{Y%MvsAzU6w`c?WI(@eXp<DIUI&xBV3$sibWz{Alg@1eZE^WP+utJ>o*WP{bXb@!$RI$fzoXJtUEOsQ`i^kbV770|e_cIwUWCOPw=>jdM+P=tX)o$$ks{#DT*r*ytSTOv<g3JkiK?u`DE39br8xNZdDy=0$dePm?i60!n9lAAy(3aUhJgJZ^_fL?eHU+pUcCM67b&Ue->`RJV47O5^l%B5<QGd(0wtQ*jfZ)_bBk>U_+vx_*ci6;(dl_j*IdtgQ|k=e$Cu*YxZGiUXa4D9JJd@Z%dqYC7oArQ$4QWyMSM?2b}wofFGA3${q#MKTjLZFkRQU)e*LLd{F#UI?zzWE=BEvS1^ISBgeh&OJaRfOqUFA+%M8NL8BN?+M7(nTjCb$#6XY4(mh3F>jIvQF(16)fajBTBIT2KwBq+4p1NwR^i1c#(`p_6$h-}re>Q0yj+7+ZC;S;O|EuOBS{~dPpN2Oq%(UkoAhWYLy^X^k*z*}-?1L-f1;;qW%yvb00>x7UK195ZsI|{SiMHb`RDFn(jQFQaL)ONE4HA;M-(xHZnT&>^2zrwXJ>9GR*z$>q8dP9*{u>Ud@4cmcoZS+hZKT$j|Gw*ofEb>2xh)D$n5pDabh~Ac9*#_)u6h^qNpkl@<vFFIfWl|c_KZsvrQOg7c=VoD@xiK7x9Z`aHim@?lHj)Az1W%*BOiIwrsq&lE;RhbDk$E87s2?xMale(r05xdn0p!^{0PZy_6A}ZZo&bGbf=@Lsn~8p>BC{(`hI72c?POQqb&;krXXovVy)!Two3}SCu9a597Cz`hL#dI&jqOwS9L!JW|zFTRttfn9_}rZGdCNGXl`usrC+)KarcK_V%TYni#0tdk6LZ9cTyE*1~P`B1rGbzD@oUj?ULOm5B~0)|=0Xd5@!!w^Ve2UhSuWU24cdw4A+Tte4GOqxCDni-Qw+|8%<F_a_~^bts4_5+CUQSBd}yUm3&_wv`|fBRQcjX{nA&0>@v=V)ru|suF9U3}Bb8G@hpz%;d7a)WEEyDbP0sE^w(`mw>1D7q2uwAvX__KeDTHnSZ?=JZy%4SOQx?4qr@@pfM8H=-M<N8W*{SAxqnd0a>r}D>cstRJWQ%`zWkYG8;C<0%qCPzCoU5X^1&ZMrSPLn1H%@ToQ>-s!p6timm__af_LUO`jgzess%4Ot>LhBP(1P%2y}{TlcXs1am8$;x%6!ah=5V$sLiKCTabrKLpj(X`b_FuYGEo#I!4}Iv#*yz|i5F>vgT;!_U=c(9%@Z>Ali+&I%u(``-o2o6qC4N{Cjaxo@R;l2_$KtzPP{ByHqP^oW#_D9uKPNl#^qiQ>{|FTGyC<(wm$W+}j0P1I}Ihh<>qW1>FqQD3rAjrA>pa2(X7x7RzRf(m{MFe%-WWH0TKOa}@hmgYeru42CkN18P;6`8<zLod|>&rlW>AV_W`5+3>ipmTad3sUrLf;$@v3}66oSXVR8Ck>Y?jBd~zu!K<<O2&1XMKBCNA6jSK2WyBw?GS;nBBCTrHby9$=D}mJ!h1?M0e2lJ;8@?2lV&V9JhlO~ythnhK`kkA&IKk3fFQI}qiboI!N*&`9R@&WT07dAdy&&DPwN`$3TN5Gqn$wSWP{eZj_kcf?A<xg0=XcrvqL6qSW@tZvdODR?6eEjhIh{XC#<!iC0Gp1ETCPvT3!0p+GdwAs1w%OdrFsyvC93cLAfv7*?M7H$oaA?8skP~FxGCiWx>{&>uEm<hgJTr8aauarr3$G54ULu`5&+PeXvPEfA&1!px9pY1$2CwZ9Pyran@_8QUFJd)Upk}{x$P?E+W{pz&&vN&!k4jos2XIxJXs@nphWEGxiEhM#3+rsXn2t*qD}&82o_GjZNlSj1ujnLER;2MJ_f}cnWL@V0M_iEb)vgI{KwaV?SLx(!q0H8H=QhE#|?9ypC{f8@+C>4d?z)94fc1xwFFo2^mm<*c0-I8w?njR8#HIni4proJl(te*_j(M0rqQ|M@<NiW8D2N3a|SI)$>_m3(GCP*gGVDT>+;Ju11t7f4C3?u?%26I%L=-quG|kZLf~oTz5Icp_*UV)a_mY*wYD#5~>~b;~!R)RaUIdCa6SC>CFAyZF*7Ya~sq`T^_Cml(~upyort-vg5+i{IvT_0&lh9#}n;!Qu@vZB}03_R7~k4pb1)pyl!#f|a!q&i85vPW&2C_c98`3v9m01+SHAWPRB<;lLv0Opcb171}A0V=RHD8c{AeKLU5Jz_=2`63!Kp*O~1WH$mVlSpidF#3*{5O&rPPOA)`*Ut6W)5{K|j0pK*@2zYBDS=|4xK&J^0JpHj{eS}#)%(}Jgk6ltb!4X-g{ff<(+RD>DOTyIm?o6+&Se}qbnoZRkCC)_S3m|F~63<_ew=xq%1nP`z`VjzGe&o`DaLAzdH@Z54@IX8T5s?g1>$cJYtWrOZBK%<;w2eZPUmiT6(K;k7-?+cPaL_dvnX+g@xyRb$Va3#OaiE-G1ZDX%I>qy*`t#kKIWM&}(Yn@q3Cd%>x;S7%vqF5JkZzSc1DgGPb#5o;_4#0WrwlI72REGQ^3rLql!d`|I~dPGST;>*{HWu`XOvR{+6H)udqttVLc3NXhM_0Yg6M8C;tf%K<o{H$jh~ZyT-o^tXp!Pwl1X-wXXf_w0GjBbQwH8vs-M-Y>5ugJ(PfJng=upmiytt@;b3%8nJwE&YHI^ad-Y}*v?Y1669K56bjsMMo%ZREX3V`Kh&jc-ygBO3zU)<$9O_}>MA?w-4-VAAQR;8;>>pc!Oguv}Uf6?OZMfaH;*Ac=h{R=rdqgpI<QX+KEDjgd{sPKE0s}FuwoF^zVNJR(w8U)WLUM-K*qLYXt=ino|Fqpt+b8l5-_tgN7-SK992`*FBXhdR{+r;nadwb$py0KQad=g_$E3eusO*8Aj~aMJnlB^r4T`0-8F*9mP1UYk_KNOqIsIpGO3W|%8Vc6JO+;&2Qo91u$WdY5V3cpjkHbJvkA&F2wrBM}bh(b=14=@p<RMywIN?0BC?4PxgHHVCa<ip--N4fKMpJ0P9IGR^e4>#W?y%7aaUw!Dt9Xr4qRX#4nikM5nE2%k6u6nZq79-gI<#U0r(ZE>egE5w5P5@MJvj>E<|ABcGjf@zdyxjfFv{pD<?ZRlng1ug#%#dw>2vfh8>I{9J>$%e<z`d}VIHH!TwkJ@k))Pi01?4jJIYVxUaz*HZOD>*vKv9J<^B2i;u{WOzZG!D@Ph)GBBFz|_GwM>YF%+us&)V9J#X5#k0f|xq1L0>JYdP(YRMvI@+>>Jg0mDVfLDgr!b&BJ#;aMeWVvDOGp8>yJ;Jy{C~r~vr$)EDJ~i!w{T;P4QXUNMKT97a4@aruNoL#NutOf;p;(@l$t1W<(rwc<U?W^UsC^#Xg=k?67kLbyXI%FO`h-qrAC}@QdsYPTSDqM9dn5>s!yYwzk+TD;wD{W@R_-O=tvEBKzSc(5C#8|dP9g)J*Zj+vQ~C3kY}(v%j9#o<%Eh_b;`{^4HM-PAKbWC>SOs^ZAvmM+;0C}waEx<Q5uSu`H_WOt)W7R(m>*?R+$NST<y@6OD<(Ahl%aj)1M#vc*Kvkc3Qlmx_&jZy@Z;q4<~1+zGsLbh4Vzpjn96oHzsYm{atxUZZPVFha{)S&!rhK76QHPY!FqzjJphsQ*Y{v2)Nr}TqRJ4K9gryn2LgK4?+axhcQj=Tv$^jLoc9~nQE)C~p*jjL_As_W6Dgypz>I2=_hq?`mU3~8;l+2Kf9nfT|AIi_1$>&k(*hAdWm^!Jk1{mHT~4j6iRES7JcSM>QOW;42&=1KtwgF7SF>9!1j<OEmv&1eAU!D`WRFSUG#{*#rZz|XhM(LI9$lSXGkv@+9>ID}sd(86q(!^oF3;DR`1;2`#y~<KfIHXDL}k!cg^4*gT=SaL%je6^J!4tO#?|f?2hMCy@|ARubB*M5BB)G??;w<>w)|Ld&OQ*c4+S=qO0L!{C!bF$;FV*-XK;F17=J8oLR6IODOOFJ(3%2rX9Xo{?IMwH%X=bq3_)hIB4L<K3~m{;w?9LQSH!neK8<R+SyGUgoVg*b_H^u?VldC+d1QqOo#te+i|hD4UzH4KL$IcuuB6Bgk9UH_^ZSB0-|5VS!IzY|7KAJ=qP%`xWuxfFc@(@kA^w{hBtrTU%ljN4YD(BBZkir7<fN8hY0e}XAeXM2inS9zvv}bQ1?8?gbLeL}2yf4mvQN=LoL09yhb3-g<ni~&!zDp|#zv0hBrD%}<eQ<SxPm@km0BY)*AxsiRxVq}Z%uMH`wFIWRGsX}nf}`>F;Cpmdg+tkgkH_Po3!YFaV*w(2l@dU!`Xh^&J($jvM~vS<C+^#GZ6gwTLQG2o(yaB5Dko{@+h27QDJfS*%1TNwI2;sUF1zBpw{(;XIr@E<7#Z&D<zAGupD_PM%9gaIcTHZlYu@vC@PJv?_r|XGPjmousi|j-=`dfuUUMO&QgZ<roGV7HG79$2BMZF09Mt)s8?m<H8!~kwA>H|y@04mce2&?>zSwz0cOWnolXK|X<TTOM!algkr&6L4i27v=!iBcJw;P1Q|VRAIsm9bdVbU<p_OiFmL;3rFXt(nO*rWQd?@A$GfahVw6$l@TU^a(Z$}NpYQmIT_VCd5-EJ=>mpFACI`(Iw1o{_gf;e+1w?r3JDN19d|H{&sIr8yn`6-@3XL^ZkSp!&RVk$wODa)UgwYMXV)NAyAwc-c@e@&nI%2CkKy7CtYMiZi@>HXsNI!iF7MRzZb+n~-io`OS?S#*~o>j*zN!#!hY_)PO~9FnvP3<*KO>2?5q-#8(E{-P-?D8INXxlcIWR0B{m)5?KS46!)piH!=HAY6WwUmDjU{`Hju$F?;@7Hyb0S{Gfgf`E;4eysd4l0&Nq1mE>G285i`4g|IKZMb16AMi#oDoqYYJR>K6%H)RZ7oXuk`%;1v4dfsU9>)MuC+tgh!&P|SkU}#};3zMs0u0||Mdci20~%s}1bfjcs|0KaX1GXLNX65VM7!G5YLd@rHiuC53BFePnfSv;l5&zKOeBRsNnD80Jw{6kVaUo{L{e^5xA^+=w!UKbIu0Acvj>PB5G7xILH8O%NSr2R6Uek@AqWC`c1R#SVbyb9|JvYh<D5|9D)-~CTyb{|jd0AH$RndZdk)<W8Uq9{#QNbeqsOmLSksNK(bfhTOZ1<LzuWUK6<M_CBh-KbgK>siq!^QdHOYpUWVX0qsjdk1fZe}*46Kv{s-gi$Hvnyj+Wh}c{~vKQwvNG+_;(C;tRbp)M}cp*0000O2SfjGQ@WKqrIa$FHzgr;bZGwnhyFteEd*->Hw5Zbns~(7pF(!n-Miq+U#+4{W~4~LIA)q!WTpe7Dia7{izJa(X^T|Kcy+<$=Tu>&^_u~Qa|Z+r-nch^l`ebO_bSW^YOw?H^fsvHo`bpk^7-#`oZeIf)Y}ak!IOSb^;Kuv_xkOt>!!`|fT;RINrSweucdEMDgR*d|5Drogb$ysLU7?ef09CWU;3DvX|rnPx;DiRs%`hp|J$!uVcfIUgirl9pSoRsX2+6knN)UCrc0P<cDh-9%xUW8rcxN0i5s~=CbJ^rR##_T`d@-h*SSAct?o4lUxGY`vMN>yi=8&Jr@n*sQLj}KzRu^K-!Wv}XB|U^{jA#IM7bY0A`NIqCJ=glOKxEnTpR5Zgh^!bTs!}Ei5rq{7dsRiPpE!ZAFpettJ|Dco#)dC(d*@{5u^wb2~#Ml$<R4<{SEuQV>l7%zfQ1kJ3Duo{<%#*7lD$UOt55oU%$C@P5*hB2^z>u@Q|6{fy@L1WG1kP8U4Ucn|=Rv@~Whw2wt`qDdotY*9Hg(tSl^;B=_1(S<ZEh@=AFSz6AP1w?8YpcI~Yx`)>gz;$2ZvlGEiRR&5bU#4-DSZ&#nbLa21ysoshwSm-~v`&P(35kZ|$uPasi{##w&eHSnAeT#^7X)pY!HFwnZ`(yFKJE(@(r6Ge~eFMb%I^?RaZO-6+p<B0)-&<>S@IjM`qhbI82sj)EAb`LC4KPR?a4>N=3ShtiN&^f;7MN(0Xl~W+0~Lzf{HNZOK7arN92B?ECEfL|@g(wGGH?F3^qTWecNbkQ@NHzD+kN}(B!1EEbqbd|_x3&b66Z>pck4#=`YwKF4FXLT=mF(Ul~~<3&EE>}+46j@n(ni+`z=dg3v`!Mbk)J$?{TCeiTF#+mS}RkZ`cavVsgPsBvmR*<hvAFEV+q#*CtZ$0F_A(ihAkh9W35G(B7~ere!sCjlB$;gH@lu65+|4d_(`p%hiASj(76-b+*KDrqhSauI@b-X;lrvNl)~50fz$*5r+W`2~*)aslBAmdy$~(=j{@yueYxszugBT%KW)ykb4}A|5VTAck8>e=9Mh`j;z1`h_-E9;ma5Zv%V*lZM@u^*BMS^H1hqvtM|`68_%K;DLjc%-Y*jwRlL?5nNTS2eA1DAhR-mfPr)fHXdT0L3J|{cC@lB=;j#2jSMrnP$9NqiXG^6Fw_~@v+OK_E$J9kAlEo}i3ON}GgRv~KCrx3v$&z!6AudT3tdwIw7#N9B&?5>}^@ASh#m~8?-|ChjvwIP*G)quP0_OJ_?$YNEBMa$0$MZ)eugy1UwOLvWUDWcXYaLX+jkKwNK%4do<?!BOqv9W9UxWErdxUY<mq@LZQ-^$wb=z}y76gfP`uoogx;G~+;I<8ueY?Icvb^~ee@-S#ai)^Lgdr*Fsal8+WF#jMRFs8<1q4|MgSo^C5^+`2Rn_}u@+I1o`b1zz==0bz!s3E+QzP1=1xp1>ey_J}5*duDtMw3mY&?DSO%6t(n8}QWR7nn?2GAWq%9WBQdcY(^%g}~{Wq_1KOH@}jwbf?VSSL%wLqHLYg@XExfAB$TL!Y)5DO7OLE1~pg%-HzoIEC5oEr$=?J<XBsy9YT;@$oi%M3NI_mGDMr=5pJfFhqD@xK!lxJPMj7-bVt01&Rq}0YZh05aMg9G8xGtx`37jqAns*=8>#OOvyw-sJRfJ5@MU=%?RGj^I*i*FeKGT7^zW|v}A>}z^oV{F<E4!=>a_upQqsgg9C()mjE7RAw~h9<_OgdVTn+&l-g`I8=WLTd2yi;Bq&C3P#vgZr-*cjHqy|55S3pfJ0&R$2S!5O2}N|3V5wxVDIy}O))@h9WIQNRwML=PS{a`Q@<1NEF+L!V*9mFzeRsF+X@Gd7n81TbwWp65A@RXzuYUmrJx*wfZ_JP&1>wW?M8X>}5mp~;L9oGJg+LmfjwQxTHBG4;Dph=-7}w(|Bx-0@!wMjy$|ola*#Hq$PL6o-q@;LVE{|pDST3xkl!7J{rU}9kU05KGjzS&|Z4X)m$w`H#$myhV=;U*`m?kLRH(rPrSVn{iT0p~q0vW2IZ(Cp9whZ|cwkMJ7ukKU!*_V65ubrypRj{?U9iiy+XW!Hp!ewWt&MhL#-Q2HJZvNQyvc9ltq{953`>iP;SQe&Paum03VN(TN<vmGNB$B5Ovio)X{;Ae1&AMk$mph0!yAPi=Dc4(>)77V$VvF1fw`YkYt&{w(<v_isYM4(_`I1|MdcvwH1W@GfU>#(ffFL7e<6q=W-aGH+1cs7;upZ%X^hY8dp{#aCAjMz1<ez=NR7vv3ZLyxk@(JbT_?gu?MFP)#n^4Uv++2L!eV9-6Q(a~%k+7R6bY_sQ^xShVO-L1wrvg&(&7|kDC_w%qPM@K=iQ~tv|Ge#UZ+qWUSGTS0e4W1PHeCm<!NvXmv)?OkcdN6z`oDaNJ6l~EqLd-HuLI)Sy$|)(ZasL-HkgPOM*>T@Y!}|c!B9nBZaUiflemdwqRk8gVKlDzh!pA8A%jt@D&mj%rfc5b+}+>yY7E(9$m7c%(^ertc4+Dz-L0aC6b%lTh+CN@>-cq*-TLZI9J)Jq>jyW|>>aS7@@fe;J3xpk9)yLcZ7-2%g_}w0*WYrC8*o)w*tC>w<n3()3wf-Kjl}6hoQ{R{MplPn#bi;Lh_gBr7KMnyf~K~S{*Ce`j-Mr^{%pC_r`r#$`xfrEHih4NC*Z5xs=3<Mnc}bkW?>>Od3X`nA{Oah!&Yfxvd``HWBVrR7IJdM>qgwVJA(tc`rfV%_vt2V*1Jv9xx)L}ZF-Azd-x>fI9^yA&3z*=xnXXhOh)N?3|$vUA8cv_EnW;5puJ8q0f~f6YYzpBP?uMPL6a}X*77mBLk}sU0U|E|;D`wuhzb}IiVy<CNhE_J(=~VxqcJcv8jD6FS5?A)t(#ZfW<pif%fU<0?x)%|LTQcYc9z>W^1$ot?Hr6^CnF=P8-c3MomO@kwuRZNQByZ#==8yeSedk-&nLB%`_B&_TZOQjM)g@$azyY(tWs8HlEp&V`tE1nmUk6ODOFId%-jCD+b!6qasuRc=3Ha%CoYYE2p-iU53JAvL(_M>U<kf=;fYZI2_^?bD$ll`sQ?Ec@F*4HI%R$8+?k)f5>Pnr!si}7?Qi1U$WVn~V2BY7;-Mv4;mX2^i}1JO?g_;y50SRcu%9|^?XP{)M<*bMCd(w_GA-Ngrw<!r$j$dXrthw?Co3+m1yBYG!@eqf?icdErVMd_2$Q;n=Wkoif19qanKieQ8&ruO<~tsLb61A}P10}QCIA5s6o&%@CKy0v_o@!Ad+y-(c%Q!H?a+CvPaY)Ad6_=TcI!~2``$aI)Y)s4N<VEWz1^P~w4g($l!6%d{O``c9&v8xFBN8+y|HGh_S}12LP|+m5+pPT^ChUptqvJ6Dh8ZA;l6^NF#F}QSGqZW|GT{2yYhK6f9Ma&;BaK;OAKf!hmAo#;l6_=7zv%RWqMAXBxEYb6QJmu1GfW1SJ7_^DHAt|>>Dxv>JiDy{<Zd1W7Y_%Mp{j@vEH({YBftWlO?VuRnt`W;jFtIO0(0H?)@)pZk(!Ba^8W=J>)%I4VfkAo<mLL+Eh}k9E6&$9$6l4d&j_tw%1$roTjVxLj^)^U)~4)<`~KuW`x14<|l!biY8p>2_H)hm0x55^`kU1O_u02U9c%^+)MRt@-KDjUqP2R$jlhi+MGVDyw^CbcVXJ==(0_fDb#G$ie(3k#6^^!uB);TSqLXi!V-<B*H*Noigu6NeYtzx<7C&CwV8u#eY0Y816{lpp5&c(Kfs3lEKn#~asDTXw1>##;W>xz+WYW1(k}Zox5@y+0tiUFIn-Z!*vg&@-Q|N$wRyE&?lV7@9{YRmto*rj$F3R#16?(3?-7PK!Xhb--_?CT^w;HH)134;3r0e;%eiFKYBo!lOY|&>5CQVCcFG-e_TN+(N%=9|-OZ0MB-l0~Yi2~snUNFvBMO^M5jHZeA(DlR6EP{t$<T<fF(bpWfpEwf&*OZ(P2fYNRVrP93;)4piVSNlr3c$e0_Xvy{F&5VTANM3dJXirXdsJeA|#!Pb|*aQS)OvQz2{VA<H|m-UJHl5bwvq?wYJMto4P7OB~ty6g3Lu4-=E}HAtSZkzkb+)SW<?5@zH7*ODC2=G8AGFxy4YVEWUcI6Azs5iHQkH#=4Bp{pRe9jEoEhiS|M$ar>aI#qJ=`(O5m;uvG46y3)h(MAcm5_K1`OMNZ%AH*OADe`S!BNQns+=~jZGXRH4`T%Dwp@@&e~f~0;9k(8Z@r$Ez%=TQ*KsGlyY!-5Ms{%Pjj5V*QBSyR)Cn(@ERW%p429!hd7LF-|`B&o+-n?lk=j4F`Wj~6T#_9F?2_&n29h+-%{2x4)9QtNv6U}q0%UXP4Y?<*4_B=18)IXVuDM?nrsf<*C1EY$4EEKy@C#6jVp&<cf2HYi5#36`}Au|O@eng()#!ZCp_I;oEfXcA%Cuh={mi3QOvpj@R16Qa2JAPUl4m#(Ps2&1*9j||leqVgflCZ?uoK~dbS&h(^|rjEpvF{M%qTF)yZBMAv9Gh#;~Gdv|A&B6pGp|NCYG*RNwXfzrrI}@CVXOXfnaXJ$g3$x&wnsID^XtwTZnTFIli=!eWsSJy;BVj?<cvLC{LApTES5#EAxHO<t8j{9GqtR%djm*^u2hqW^XOlx56x)vtWGRYbnXo(--kR8Kn5DOZEHjk9drU~GnZxUP?U0XEvURuv!Yu7615@gC)OaPN@qVah5afv$a&oNZe^%+S<~Z$eI?a!XRMI-e*=!Q6wbnec_vmP7Y#xzorXi>dYKa4_)z(SThDJtkE;UJ+Ni#`rnkY1nV--GwP;?BU7K_W=ql1A=Fo)x*xZrR=Wb4+Cj8Mv!f=!p}Lh(rpLjWqRjxrz6^E};-L1?kF^<|$O0r4d8#3x>G!AT7cJxE&e5eOf&qR(*!E=z|-NmqQ35loz>1sBq{H#(dNOe3UsK?^8`$FaFYKnZ8B9}`sQA;<&@C}nf4!N*3Z28h_{4OUrHsZ=(F6Df5?g^Cv;s_R9PZ!3ogmV#c(V;WU(csds1<2iJs2;t#yD&&N-TGDs0NM(^1cIaeVjXI74QPFk6gy;ffp#p_shzvZr$&HjNYOhx-h(gA_@k;pI#LgzVPI90H@maecgoBY7**cww11(NED2K*_Ni;ZALn9?FF*eZHSQ<n$KwK8&j98hjIj0OYHg$hQ>N#RKC@_mXp+1ESg-lcXTq0;}Acs;4Ne#jzi6||Jq>zvzL_<Ltc0oi#r_)L1L_DqKL_00zL^?%ndbT5Nr=xZ$<w(1Wvw}^;slik3B<WKJi&(+aMqx2maF`j26};JOm_l+VIj$x(3J++hR8q#lB7%_d9ac&!f?d#HA!f#caM|ptD0;{qH9Pb;6(5aA5j9E?8Wa~7EiW7wNDWp-1{ATGv83gBM9zkVjm(P(GIfZ6Sf)%BGhIn~JO*(n&Vr<vaUsQc!2|~urYw?V=`_elhf=P6?^0wy%_re-K|(mv1(C!Bj*jApT`XzRmJJXwS|}(oti>1?>Si)|U20ZHcIZ+K(~-dtV*|uRF=$LUKrWip<RqVqluB8q$+8;Jn;g#L?k#=`y;3Trp&qOtW~zB08sdf2<YN&8!UKXJ`cP7f%h7xSLkiLidO*kOhNaV?Flk(vr*YH+we6+3NU&(2O9DATnG2?A%3yjfoF_AG=fSRWVvL<ms>5<pITzIw(jM_b=TRsmvi+#^))~qp0ss^Nqd)*09Fh&>;dnS4PxLtPKD6P;6pN4~#3(f!QehQ@GS(ntK!E`efPnx&0B7_!&ioBewzR)Yu8SsmU_#P)KuA>+z@oi~fQAABDPvH~exEojB!9dgqdFb}GIAGr^ACe+4L+~o$02#KD0I>~>7<Xoi@2C5XGwZ#4NuZ|{)sv`kvk#^ciI$!8}MO8q*<lPfqcjqF^C45%+QlVw7o=~H^dq}Av^Qp7`2;C6d_5Ss}$A+49BJ8P(`g9=!orJh>WI`a6CY(<Uhw=ty>KZz`KTXQQ{8;oTs9rzt;n^nOiNj_|Zf3_VmrpH!dzGT4Os<e(CX9YCl6i?cEe=EsNBp=5RUCGIV4!SwWgS?Bby<Y$@AV&;-?n{87!;lP9n^t(294+>1k`^{AfC2~6G0T)HZF5<iVHooQ^j8LI$8xjGqxE1nN1P1XoV1|c^clfAcUzO?iySSztg2;y%7IY`T19Gs*{XNKo;-(c_P>)hG?&96r2H@5egP^Hig07T19KsD9m!?5LTr7~JkzF?AYvJ=EWGb-K`g8bvDrbQEWuq5I(@F`*KS9;y{O_{=53NiT~y&b<2+<wN3G9nOxoHhxGo=WX=hD--su>&MS?EAJ|&Q5Zcr4~1z@`DJmp&F}V_1eE2Vxw!+RBGoGxg6$g1+uwf;(Og8vAmzkHiSVTS7#ooUk@?vc>^R&JH*CnhcF-F>B`V4Fgt4Y|Bv_(8!fnYg146=Dkjl>Ry}(!IHi{3iEffuOy5lDca4mZ*6BftB31VJh+Lz)SNu-+PFNB|hI2(v&B3Gd$_n~RKKBw0q{@3oXkp1MH^k2PAsx39d^tx>eweKVogF<~YZCHq>|C~$Ag&%m<Y5*wQ65{t0`XeapKPVB;4|>_5M_SO`|9_*-PQCe7k+RhQq_PC`t$y}=R5_Okkc9gi}kJLj$nO1C0+kVO>S!K4!ZZqQTOv2+76fVhk}?&WH6l`_zw0ri8!I)6?!oDF7pjkE2o6C=jw2uh9Q&m#cj~#zHHq^6)b28jmosI_8u2Ubg2BbZ>AH_Fqs&gUq%t>N1Y=)&hsfbl!KDBgtXD*gVW)qzZNalf>o+mwKbB^tat>^kAT`<&#Yg1k@AHVsHNu1ssqR1vYbHqkd<h?q%5Y~osn_D$-cTIXef?_Fi8j*DBn+lrgSiEPi+Rl#g?D4?KwzA#_FR47AY8lO!uv0-2r(qyi%yZfWlEBmtiz|;K4VFzvCRNJ_bL*qFs>{B13@kxhk^FwKYcnHmuZQiI<g4d{d+;HS4j~5I#Kx9S_&opt&OWhn90;<pP}j3yBw+I`CQNpDVecu*K_uQd)*0(R^TPI9L(lVzWMS!+*@3)h9b1!^5vWYg2Ly5arC$ysk`9HeX4aiv$}Y6-k`<hNWVkjiniB{^JV98W7C*wWDrTGj9Dv+ldW298JV(Hnw!ra=+qUaVA530^hmM1pP9yO-Aq51l1bwL>0<Q)6Kmb`L|y@AmFl1Gkke(y-QYZq8&i<WQX~&N_6&P9oO~R8b~x!DG$f~-K-O0j&IXtL3uYnn6AETk2TJ8(J{_zZWTQOo#$H!zCp$20jYdRHCSv+`rNS5#6t)GJa*zUQjc3HA<_`mHJ-!vIB9>g9eopilroWmWK5R8rXvB?n8jtPwQX!#Jg9Da9pHY)at{WC-1z>@nu#Px(caM-emgS8Ovr$k`v{z5%kJGavkunnkk$sFO1U9r6}e5d9YxY-h98$)#wqFJ_T>u2_&?F~HG(|#kp^m@6b?|)Zo0gL@cc&UqO@rAnAW0{#S?KlgyVfk+P%?!cH_pjdQaJ71Ha*S09;=Fq?mutlaSKR%l8^2nIZg>r-%PWm3HDTb_B=1Jl>^v_p||y1rEfL6%@J=R@Wk8)2oPrVAI<UAFj3H+m|cr2lVVVmD^*J{z8IkiF+sTy59kCly~;lCS_ncGKw@RJ106@g{0aj?fp+~`rn2YdX|ZRiM2Kaqq*8tdP?>HimEqpe|Z@izyj{{zKM`ytrnXju^O1u6iKw7$f4DQM23jFW>4Z=eAQRMR@oi5NH50g8KgO6r;Fc)n(;~HHLv;LfRqz7mM4=kZ%^jvg~~-oSSJbDvYBQlMEzBW%Oii#KCv)dRo>n0B~_xDMa{j=mnIuaXz%Mp5lCYY?g&y$D^f}|pZ3v9Xf&E|Y!`M?Cb-jUR2TBJWOYaPcM|_baHQrN_9co&#K@Hq3)8jhTlhvG3w2m0m7oKwDMNd3!EHgJw<usgO!4D7lE@$8(S5FnC)N~tJe>I-HePq2Z$^!`jv<_O4rDw-V{^B@QOkef+#j$<U!15XkWx*KG_G>lXYv*l^XhsRqKuyZ(wb%o6A%4Bs7xC^fSLn1U!jzKWMS^ShcV<s<QXAMgVk)bugd^ZGaK3)#DR$gPeekVBu;Pns57eJ7AnXSLuN}gMB)4}QP3=Zye;U7{Nc5%0)CMV3@cBFw&?}HT|(I*nl=260YL4*ipfuUPFta?YQ(=ej@1yEjeB1>`>FuAs(=L39bb2UOlQ0U5QpDW1A2{v4h(_5AoGZ*D7*vXjmB2%#vyb)3ChTGj1(&A+O}Y+jrM>p0=lM<jRjGq+9T|r92s=>-2PoH##;Hqa>#0?OOKLK#965U?!AP}lrNaNwb#po_jLy&>gj#5HgIn;fHamQ{0hrO^_M~}-A-D%7F1GqVB4mA4*F#}-gZ}!(G1R}v@BuBN)Qlu8assE5!KD=810NGM5m%ejU9ok$Vg<#`;;dTCcK8#<7trYgd^pk!hSc;f_C(!B2y7ke3p1ok%>gB3h%=UO50cDzh6%b#ydEhyvTN!;ixX{51mrnAG$982Dss;P12=$%ICGT4*1O`ebIco9FnX0ZMQ_2v6n=5J4Mcs6}=rJN#NxH0U#b}Wsb58=iJRuSqnuE;K?L888+l0rj3%F<xd*9WsfXDEPM_nXLl+Sp-!{+KGu?Q^$LGRBI2o@IA-K*Cb+mClIRA$Y^n52DFeium=64n|3#s;c7Q{FjWj!{(bl{h29@`68B5wyO-=CLG3b#lgq+-Il}zwRXQ+uyxdWpA$@ImU7R!De25IShhd3LSa(ZAaMF)WEZ&coNoV!{s1sZn1>074u0=rT&S|v%BNRe&xhw3|tqX%cDAwj+)xSCz7c&wU$ZtR14^*z`(^AalmWJzPD2M5wTltdS@%dNUlq|#!c!>|>RC2FcK!=RlCq`%<XfY!u4cxd+)_$F;cuxmxPE-e`kDfydP;X^6rwS|=v41#FR7%KXw9fV5*&ps6k=($j-y?eq~J1h#Sm6mka^z-Y7{Fd^m8~6o-*A2``AU0SnhP+kTv`Mrh<zNAaO}N^+iK@4ko}&UaB`P{P=7bvapqONpZ2m<?Z^kCCx_})mt>~O-n}}^4teNR<StXMa`n!<1mu;ND`<*1z?=qP!#|v((#5LG{G)rNBaYRH<G$e4ZU$O*Nr%Y?n=IEE?>!HGY>hd0Kby!#O_fJ-~3<GZ-R?@kXtCJ8XXqt}ONPB9B1V!DIE7v76H2rzLfD+Hze8N`y?-ZRDGmNQXGKT;chk|-U40Eb~h8RvRWa9E^KhSp5!Y(qDm96N<U^xid6tL}IOL+rJahe0qlxi;k4+^50nffub;eVNRhNlW4AJ!0W;j#&}!p3pl<5$y|^;HYjzqIV&t1B>8<xZ0K%Tnz_kw4JBLE6S`2^6z4G;v=tZd>*Ud}W~c2gB+017g-9tM&&eK)930oFq5#*p>Id&YT`l)>DwLD|d$k%l;7Np(e>LNeSvRKR0wa8CJ3HCj$dT=gMKYi?qS9pan=&$*lO5tPWMeILT^~@aMKqD+y1Yz&<oHMJcqZ!wS*0LuAzQCB-#G#16-sh3cl#d{FO5PY|Ce%M8<OOxZpY6;z*$Q>2dWQFUiES6RS@*Y!R<l{5s_4-k|M%^+v>x|y3>t9fD#It$jc^FTDdPa#tvN$+A=w@|-(+fwWo1D$ZO9afrz*L1;@7(a%~a8AHajfhaVq4luqv5<pvCgH?;_~lE&A2^3ob;9q=<C@|Z=WNee_64R-_Rv-QlAK&49YE07koR<#HCwVM8zs-5&KiK7?jt>h1x|BQtLP?+Gy`nSN!<lg4qz*~=mm(lXvmXT%shYeLm&cs-^!5g#zMlp5@osbSryPlGMeotG(j!c=-?A0*__B30g7B^P-Je`{YQ)dqDFr|drdOUpste#)nkNqj@6Na#eCkaujXsmiEL?}%Oy@Q(_8LBVg<VV!bt>l;fT0J-(ikS1nU}Lun7#*1y6^C#x4G>i{rLoQbRTLV2w%#r+AeFqW~s>?HkqG{tXj9JLP|16*^6Uq=sh%+KVK`P&&B#2HE4HsWkC^D#j#fe78gUExz+vXn3G`pMf4!#&0RDN1zx2n?)6b!mGON6aGOkZfeeHnOg`{L-wnQK?Q3%>Mjf_xKJK@Rg&vR1RQ}QXsge*i=aE^vhM4kHwOSa4gNO|S=B&M46gz_Ia^k^nB2M_8cj}7;d@n&VjsdEKLFXzM06<PVGSoo*6Esc03Mk?&uJ<9Ln*;Re3i}(#URukL(!aUZK;?kGpGOGLCRKqOj}RN1)nDLo@tGb%t@k8j-;Uqxl10j?NcOOj|H%?Tr>7#KI9#1zm<vfrZ`c{wbYcY=wc{XvBr62q#g}o)o1{p7LNbN9^40Df+n#bIdWMJMNbd|_Erngq%UPR(Sh`;A<Rlz(eb-qc~wK3MfBNV|G+KMGL9hfJhuR4zPg;QttfGd7|2HKp0>^oj-V7e@z9cFRjz*bOykv<{LYt+uQ3ek3Az5Ad4XWT|Ks&UkX`u2k6yb<?cxO-Nh|Fljw}r}VpV90b}mmKe(e@)A;J&qWF%z+tNk4gc#+aM1UdemsCJSr`kqmu4`~u)ewd32|BASXKfQKUS`x~VNKM-$SqFK2UKyCWF!qh$RNV5bZA5CN`&^+-g<)DIE|e3W&AeG^nJra*`8S3|_9e*<k}1r$G2<YBuPC7As-2_O)pfTdt}ZDri!yx#*5)hbwX~-uEo(;8JyRjT7%Ja8VNfX+5S|4FJm)YZkf(fP_a;u(b=1C8y#?G=bK9)E?W-MrOwKSB;0$+;&WWwR@Z}v!Fk<sh1?_v}x(nibR{x1}+|eCnXS7p9GcTi=<}4U^2hrHYH#}JN1n9@ouboeda^FCR%DU_Ku6%d?MaV($g7<j|SrgqilXX!enhZZavCy8GEEZYPLim;gj6!`OMwU6@F(Ba&In@TN*)>xGYBo+l^H&`rlYr;}`0p<}5cm>;8Cjpleh0y&ZbcgOyGsAWcEb9_mat4M;G7Ynyfu_c%f>})cx6&Aw9)r5G(HMHsMIoVj>$-e#eO|26N67=GM%51sh=;dOcob>pq>YZ9CB;-(A3|-@nq9{O1`ZTqXMPb5|rA$)=AE4<PK;Z0f|YVXVM6)`#spmGZQmvVzGYv4+McO5dq)CgozS-C}kjS3vW=wT$8x3mtJZ}7EKyj>6miL+vy;b<gm5EIn(>B8oVcHx17DrooFHMr+U6<SwXXXoz?Wsr$!sZfjWq`=c7a7vPAfIk}oO*KI+Z;pw+zofu3Hxr(*c9N*)d#Ae)Z>SB9GCnmEV7?hN;W%Q$&6jQ2p3zI-`iN|5_JC7&>}BX*z|mt3K+CPMYCQ!MtBiOhL$&uCD0^5Pz^K6p{sfhql$IHZTQjaCp)trG4x3{RT4Xi5NRWRcq^r>=@0LorjzxgaL!1<B{R25hvXB89_U$BSH@?C$s2K<?J76UJt_$brOI*6}c7o~^qs01M4|bjbm3D;~jogfRp|pwl9x{&U!~sFV5yXkNEiLg%2Ef01kY-WgL9u5ik=y?&a8z}i`CwsK1vI~YdGDlJsb;0KtlHL^7Up1;}H@&hKTFn$cI#@;Xv2kA<>$We$+y|giy(Rws|*jCy}?gyqiZE-NB=yrdzR2N1E3&vFiYMfA|p>Rc^bMgvlX`R$pe)?ABE!dc|9KnbWE>rV1ok)qOQb?1ZX(FBlJf=MpqNLUcSYqOHB6gHtmotw(4?!xKz!u!_bS0w*XGw4K*F&);mutMc%gC$y*f3mc1*Klunb{`O1c*ZmNk5XylKl4|TocI}#}*6HM8NjKHLU{#0=9<XFI<;hmJP{QYN-+Iw6ztmvvF3cMynaYPBS;vMw%tj_hHz`kL2*4K6otYMKt+{5lkU<kl|Jw#h%)kBdFt4Qy$nONGV-1x#~Zx&q(dskfsW^*Y$>nKCH+1*&cxvU^8<Vv_%7H!mxLMt!e1LeJdJ0c^KWg!(<+t^|;2G70A}z4gAX{gTXbOM(;FgO;J)928V2P)7)=+5U>BAt{<qF#o(v8f^d;_dAi(}=T{q{Ul<%C@+%a&b~ku6733-ZBU(GR*a|6Qe7sz2)kZ1J55rf+ZX2NIjj`OK_OH_Pa!BV}iE+3RA1Im=t%3)x3^f67E}bb-FAw=$d;<e|KB4goF^B~Q05T~<dtTA^^=0=SiK`m=2QoerC<u3j#~rbr8oFbK((O)F51m_r5BO)B$zE93+3-Ji8HBW-K<J)=rXWWI`W2JZ9*}PMDZOv`gc~9+=wc{<zi`w-_Nvm178$wNWK=X;$L?lKrvwN7&lM3BX)J)u+`)({gv03M{VA^6lAh6zLY{=(yTda<p!;eTvw=5i<B*@p)&$>4Y)gX5*cb-;dM>dL7~%sunc4@MGr=yYQ?-(>2Z<;l(qx0e(=TLl;HlhANp;E~bITxuz`biGbgVArxGi|~DI~=Cgc^eew-|II99}Izym#@;Z_sMk?12`&H0T~-UA#g<B=_cgJIZZMF{;*bIbcB%MjF&xoZ%%dg?9*T-?6Yk8la>RNHx&!t>&o=UXnE4KN9x3NY_uou&(zjJEnqpMjmZK<fqWASRm6&RSkA@*vN17Qzq79w5MWT*e=WQT1tT8g>`;RV!2C}|ARwlHqT7?sfkOf4H|^ku4DO6$9zeT)!_(oQ4Lw_C2sORc?{WzOR(z)VTwc`d8WK)@wogdt)uzEFCH=h8~cu9AB(P7SEI(6eJl!}QZ#-#THYveXmc1*$gnUk<aKYe%!PX+cWn;i7*rEjM|JQpnFK_!Kjaru=~C4~g&wi|E4}W{z{NLQy>y?(>QWFjsn9d_Tz?X@x)v#L&Tk*l9np%Ms<ZlX5ec6|?J+mA7H0I(TLfnTZF=rPaUo9F=0P*!8&)|^T9SI_6*z}K%=qw^vsm0Xu(Ykqsd$tsjuJ*b#WM|hLVn&WAbSxZNG^d@53Kx`KzX@vYf)kuj=dzuFS+3mpKXHK=b6}h=N2SVn@HX~C(0|jthHn^z5SAK9x1KxAsoXNO!SWo&S5x3-6krySz;3@tH{e69)j!|nx(5;Ue};)Zr1rj2qa@{)JmO#spTvn#JcG9PE;zughbzQN)$8mKniM6OnyjNM^~VV+YkgT%4FN0@`MU=kj%QbOV_*D%kr(Zx9Iu5T<5noRvh;q%?X%*jT_##We6SKcO%#ualT+td+vjlTL}3#J}!p<b|O#d3MbM35lswVi^MjXdeDCtG44ndW@tJgshx6A%US;*6^*4#suzFR01;J${!#=9YI+D0%6VyR+=?3oj~1Zv_^*i015KY6zr=GK#r=@to&c^|TWqrMv;^hbBMAuW#|VQoBanvx4peoBv;mk6;eq5paL#d3bEj%6O9||aj1lNciXeQZPh-Y2Vwvvn6M$|fzM7dAQ&Di??%v5CM6L6yjLL!Qf7DyF^_;$IiT5GWh`ILYDZR3EnIJ@-n$?G?W%pjA(1igERC@Wo?vL(JywK({LQ3%EBUO*<@6y>33}p%Jq1T{PU=8=Lxf+t;;^lHCG91x=pjhq|LOR2NSNkND#m_0-5<J-4Y4hlX{4>J*h8P9;m7`e{8qhNW^7D`k>;R`MWOQ4+=ZwI`Fz04!eSIUUwsi3rt(y*3iv~Zj09a<+(P;I-GFVRI9W$Qx*u#-_)$+eOxj2l+VdamVM-dY~B=h;gf)&S*EOmp9Nz-HLYRbZ!e*`(o=57{k=+35M7Y2vwDSrT?9_-O0tA;VIF7mZqFg_}dW$K0k;{!4T^gtsc;_?W;?pWT2=#uc#lWK$BEvNi&JsPb0EBGe9P6ux@#pDVf%mIvL$MI8T>6~ei>_&OINE}cbsm?E;flxOLX)Ns<yExH1H#V2V6l=ySkT>R#8M;kFl+Cke$Q^3+vhT+f07Q~tqSn{zIN0WI)YhrUWeF<@N3hpIQe9^^sCUqsa~mSc#!bl@pZX%H7;#q%85cA%qxXcx2pVs$452-SS#?u`^hc11dqFkKIJ+4P!&T><1K;6@T7-$>s6Q*^kQ83df`z_t){?aU;;pmdKdy0#q!=6Un$lQX<e-x}nf7b*11w|!J7ea62+MH)jM1wpk11V_NJ0C)vMlI>m*;!KhbNj^S?Nf4_2kcpf87;VmEm1@{!c22VB|s?*rn4pn8*dQN@GmZr#XLFt_bZBL}=%XgxIywv3D<<?eAslLm+7ptN!KoGRbtjuLRx3sGW%F9QCXfBouoiwo9C4S{nA09}(z8MkVSmu3V~ToW@heFIli-QR<Cl7uwar2h3gcY)1cL18(fcWzdUghn!G@gJ`K>u1P?hg?%ka1R!A~R&@EX;;|T0$rZw_$}9k%b-7tMl75qv(po}-nss196IyzeJDHNj)ILol$mf2V?}$uMM+q8V*J^g&^#Cc}KvVIdrDaioCcvI1h0N$LUCx3#G3zzfJN`W2_LoL#J8Br{K6y?`_~wgjE@Pfx-n@5=*@4tdXocW09Am;Z&I*=6K=3T_q6-b!6{?I+ABADBVQKDK;KtCdMJp39-FGCdTG!x$Jt8GW%(P3*LVaC1;j9T-&`IuN82G?6!E}EkZ!~WS${E?L<;PHp{sKb=d-UODO3?kY-B|pqKM5n6K|<Z5|KxQ4v>su53>{m5p7y)Hq`KFGV8a3)@L-=)9P?=aPvIb`uzPD;1EM*?F7}<o*Km-AnD2n|1_n(9fAN^S#0^7HjOD_avqdj=mTu*B6(5k9!sYe?)1-&(2^VdM^7h-%4IzZOo1{TlG^6S4*TOSZwaKscY?A<O&oJUfgjMCMST&!=_!)58a9CcHnYfUf%fvqc!uI`=F}*BpLG>0D$L78AjR-l+YsKuV{pk_gB}_lJ2nOYBGIN1%5=-b>&UQU~*DVIjw+#dWPA(l*$qJ{OG4cq(4rg^hCqm`CFG87jmper4Wb~jtOGY_<-&%~7;*W=&QOgd=1yzwXsu2x8o#k2OK&PFiD3CLdTD;R7=*c)yCDKSTT6>5K|NVqGM}B&L*q`tX@do6>#*=(MUb3=}zrk=u39|P$932!z-KAOs>s-tw>ivC0rUfMs>Uu&IIEpTy@dDAh432FDkgWaSE_~w>RJly8$PAKc2EYOddWnG)eI&1cigvRxjb8Y&PfLrUZ5_|Iz$JhXt^QGX;~6sI4TlbW9?kS{Qy%M$1??&uD=9!HeK^20*PsuluWi*eeI?@4&zHtg@okfK0r5mOkb8nUxkSk^oi8q@-tYHlIc-}O3X@i7WoHvC{bJcNkj2e;%$m2fdhs&TIA~CRN-Mjyb*@pOIRRpw@UakB`~x{kol4iDBnf{!f?0!{5>QA2S%I!G+);>X5tXO~|E)^#U{E!gFAfB$$cxTV`MDRO2m}!Yk<L>bgt2lUMz(X=8(^xS59mG?(y!2y9&$4?Ke#Hpo;Bi#r0GdTYK5t%y9p%Xf9C`@H{nDvS0m^Pz1kUhD=UaH!X|yjVOR*Bj@-FI(<^`jrT}7}l~e|5mHn@vJdwb1SU$D(bku)n5~$RXVg7U^y2G0gx0R8iTl~oG*>2#I*<58+w-A3OK(UuM;Ix5<VX9Fm(qdmW(Upj%gE6+Zu-iURG(cFu#Gq2^Qy$3)3Nk4vez;wFau4kfI_$p%k}02JgJI8*HwXr%N7-O<-bF%iGd^nyP4OxEFGiOB3j61+?_mpN+(aG>J2FlioBnj!RA<shw5p88#mZ3RQ>WL2whzrTYZmRUY8P^!|Kr?OV3&GeW;2N?N9c>!kJ7gThm{mfLv_%6EfL;&EpJLqg83UbDhr(e*Bx*Lx}9p%t2-TJZ4y(>Lhs-r?>7Xbkjo$#sc|%8Y^@q^kiZ%L79e|)Qq!6qdJfj^M~{kX=-_3yw1?H?;lRX5zX_*V8q_n&)jyS_1B2;)u~yu?(CD1p2J_+6lL4EOkd(Zl1Ki=f-E$goLQ5X>i0`_fVibbV6Ah3n`?>=guwHFB;y#r;UX3D*!c;=5l!u^2k_Fkr_5uY$UH@J2NEfc&01*gy=}+2vx@n8~0-aC_mtb!Qi0jlTVw-yPTZORd2duVU=u@z>CgLC{p9}4*e~zaKt#dDfUg3U6?Z+6-H<Hyi19nz7=H2k@WQop-(f5)$0v;g8BaIylHIRq<Om6%-)Yo7NE-w~nDPJ@cnGuPJL}pOUynauYrzq9p<SBOe1pbE+nl*Os?Te49xYO$X%~+Qw^OTRNCN5~l5qX4Pryn<IO(=i@E}+gb_)2<g!bSQX$2^dc)+3Zar~g>o@hDnX$rFGG*qGSN0HDUajBr)XRk)X^&JbuFoOuYKfqlCGL14;%^_DUU`Z$<U!ZSqBVrhFRyz}w0>9+pKaVG&fLT_Fgu2<d)BpvvgaG4_Of?G|xz=3ghLQ-bYBMplurb#SG^Nd^syqM^XTH#5%XJQgc5Ps|{t}f*%`Fq|E7t6`JGT2*)R2{wvcs-90Ef{Ndc$aj~tKpf7Bd+UEB%RGDf+Q?%hFKQ?dTS$Jm)C2n6H|<1Nfd4>_QlH6ujx#dUCeSlKBznOxoe#2n8Z=mqnkhm(g&e{1pJqK3g=|mDhg(_z@!AmOZ8BJD--fxQcYn7*dC$P|L*Z+FdK&=D|IGpQnTB8oqC%w2nc_2dB0xB0*aW^HU1@tc}C+$`sf}t^9Ldz&Iuju=CsQ6;Lo8E5E%5SsyVymvR3pn`=s}EHmS6YHDq9pV<j5h&dvQ2WN5<dCZqD_`gW%|9?&~kRXp`S;+_tGY=;iVb`fTR9t}&10R3W;{@xJyA<KIxgC_H^$mKJ+53|`SvB+e^%NtjW(RCpVH&82E#80DZx4Z9sZjm@9?YXz44%q#*8ty<lAQhP4Ot|c9{=wt-P-)sJp4CEV@S^wE9?PnYE_caBX?jco@}Cqy9sl8byA9lHLOTw|SPg&KG~I+}nQ}`*36#Ab)hH-Tqk?vb(il?-0R~C~D8qhc{r>k2kv%miQ+<_(@gEks(Q<T<k=H<ROAn<B490o}o`yS$cPw<Y?#LrjAvH==2;91MJmv84G<8j8;nu^dSiizAp)S8@08wO51^WX+M3Q0|9P6qxKE|!oI%?@%LQCZ~0f?*0pHRB5>}p=79-Cl#et?J{uTWnm4=Yf};Gw4WR&tQyxTwVDiQ+#e=iA~(Z12+fUmOxq3A{i{?)M0)HmuNnY+{<y3JyVuY6LdIYLb~)7Neo%#N@-y0hkR;=CDLH^s?V})|C}P10^ARtUqA*f~mrR)=&Z#mVkPGQz9bGd*)t@hpg^NJ-s+h1edB)fLwM78>jVb;eig|4x>5|rjLjVg->9)M|W*nxaqM!BXFm?P7YbmIaO)9_0eEaI)jd3QjC&7)szn378oJw^Q^~S9I}n?R~?a#*I<z^J|V~B{DA7`pmJD*9=Gr<lr5<R$)0E~sL>#6js#EdCb;H}m$86`W;s$1CUIgDgm_3L{?LkD0|`gucQ+@ss&*FVn`Svb6Fx#;5Ft4_PRr@hHfBLpO*vPW5DqOP@PR$df=OW(DiR#1B^2-JR&b)zc~Ja+F0Z57J^&(DV<lGpN1@}hG1gq@=kq!{0;Y@y0g7y`X1|2$MpULgGKM4uqwz@IH8!VuN({zuso)9$1i@#jo(ai%ph9S|ip(_6{Sjp6E+;jSD}MbCs#lC?#}K<`>yJeoB=#40>8hcM>>A3xlBKe`01(a^Sek6DgDncxcYKULU>}O9$V)?xwpU@M!yKNBxj>sEr?I_^SoaN#b~*t=2BAt1&|8mVmg4{xoMmDI@o;8p+c7@Rt!GuZyk8V<E`J<OOR5QPrXM!r(DF>cfQ`dJj8O{$*yFWGo~Y%&tA_t^BK>__?)4)|!Z)qE)RRM@;^DWEE5X)5+u_`cwVXFj@fCa!02jV9Ic)-OI|=@UOa3+Ky6;T=Bg>xnv~9tFNVe*~OfqZLE4CI5gc6`mORSsRDUiv__eUL1vh#w)xD3=Rg*z9DTo#1?)U=3!LIs7LYrA@2?nO|6=+u{5gPmd+*DfYfRF!acC)7rxZ6lHuT{91^6+}UZPrxeEaLbidw!L#_596qsU)QG?Bl9B((Rl@(MKqhdig)HzI4J|pM84zNB0Do0WACLMU@9e19c~=(=~7ko4U;weg@l_`z`r`)@4bLrw+H_e$7lM>>t)4eO*0&T0{ZMIw!<$QCexf_iVjCb3MgCwyYQELP#>h3s1kS`Z#K`=dN?>6{vQAN$2tZia;R7*>&i86<s@tm{!ew<AA*tu=Oq=2-{4*gA>9b<S~KvJ$FU~87O74|vAfyZk%uSc>w_*IpO7pFdwRL~l&7~-V>|l(i$4Q|^2b*PWv7p-ttQ<A(xZ&0rnr|f7b^o>I~$l5iljfzm>?YLsPuiiiXAu^!M=;OY&ckUy+!K<2ZVH6hw`>9T3Tk^X7LTS99*g`D5$WIkWV}EZFwi#6?JDDZo;{R-jZX@5ew}a$NHZ1D&bm+k=)^1MV#Zvq<ZQ52-bfpsz>+318&@n`a->yn*q5PZn&!DPwDPD<(hNCIg@&3sX#;F6+HDh*p*%LRN{aYVw#>-^DZ`>#{TsP2o#wU?8-#-_>T$Eg20hRN#OpeC%F~vFKAj5I06;Rh3OdD1*fN=<XUycK2P{(K#2A9N{L=}{ynAmz8>`Karcn2MR7-%#{ko&gwt#9Mzj6Z=}8t(6|~I|#odT$Vsf(w-MZ&^t4DwF)iCjpIYp=r&O`@)#0{m;Vc`IDIT?IZHNl{GaM1q*^6|6~<S+4FAh|(Ek81W-z3qo6Vc&aC^eNf|S_wlDtDx$ww=W-l!QD^fTh(CJ5-bdy)tvx@g|M}1r@L6>O=z)>F(z3=8r|~%oRB!;C?@iq^?*vt?{vGvj2ST*b&8gjdbr3Q2%`hnE>j<famGZLN;ZZh7Yk;MatU2kUO$u*lBMt=Yx|y+J0Ce~k&GZ7D{dHC?qQO;AZ`<oDQYMDk+4Q$?S~>v(a>9dP7M!-8(&#U9HjoD47SQ5paYr(IK4Vx@G0wgt+B3B4vOr4tn93R#5SbE9WK&&>9`y;(RVsgi`^%;#N^=B$FKYG6oRO)1Kx<tWV@_@E(oOx>ar;=EQU;j7%a5+M&S6aJI9b<Y2LK>Mq`QYvV`e=`k_ljz6^9$p+D4$*j>HmkZ^aL80P1SDGZ;y0RJ?;ILg%kIJ`1fPwR>xhp^+BVKKs(VYXfq0Fc|-NlI{oS`BP-6k!H#yb>r#>=6(MFKTCHfc>#A`G+BB!cMV-d~<G|%I@v7!q0c)I5P<+B;=LWc>lVZQwQkX?KD!F%0KFV?#N(==PT`rU@xXz4_w9`(SIt+d}IP0`QI#X{KYFUTw#^Q+<){)Jd-y_SK?k%tmsl1hf(-#Y7*%-<vt>YB>*R&*#!)GHST7KEs0f;hTjH`nY=T-2dY630zs{&c6c2`id>4i)5S)iG!^{&$>F`#2mD9#8IaynFY>pffsSIo@wDMt9w71K6Tp>ieU?cL%78WE!wY*#PFw2Uf8I3O#ckvEIABEJyc>4WYo(uMCN(75vU76goW$Ok$`^%&B2mW;T-G>~dw}g`1dRbB0H>_07Cpn$o(lQzYyS+#MZ!aQI#$^altUr^!JLNNv_tn?Q;xT_^|rmW6UTq$hhfWHM<r>Q^Mbx%mfwlIVWkq>vgx{-kBYR4ve0qAR>?1wJp`EW9$pLYCaAG?<)fATO9)J3|CVEF(AxGwwgcCo*zV9oL!3k28Ap#y;RQMxm{tFPaHe0&!mQd6>Sx(ZGbG;{lwl|~03fGud1T}i4nH(G@kGu1dZh`Y_~7tO`}$MDZ;Ilz!{(7lP?r>%(3db&RnvWjY21V}=T}qOW%dL0!?oqEDP1l1=rMUZHV5bv*Bn6?6j+Bg|1Wo;0TD2J&<<v}k7dt&*lu-&kGUv)FdM*=v*7_N`DK_dR_58WP*{kF3{%%zn{Dzgt^nS7+6@(lPoho@=n4IY2^%YnUk$<K`0VZ;;vfPXbuU-JZw#Q9#hQiJqEmtCeEv)W1>#>kfTgdr(w=n?_+mCUGCrirH#QnAEm!T2jg2WY#;L2uXa_~WP4xGZcl}|m)@G%GiHfI?*4*s*fwndxZzi00gq!rZqs~R_1mn%OYovE_AQT~y+<}P-I0aN;RDi69ND@veK#06W8CCJRua22bgUVTf8yJi~!<`)bp>n9zI>s`F?}tDax$K`-%OT2Dsr-;%2_qBzxzY&b2q%zAtO9ahq_ac($+(kuc#KPU_h42W=*r8LZbiB!$b}{eI|VI0Nq4_(8C3&A?=B?J5da5v8{lIj?=6$8!k@<f%Xia<JToO4E={#mPn86nRhAq(me|*^h?ZEj1IQAH2f@Y|SafsduDgb--~4e~vDZdD@JMiB(jH_$iU6|H^gq^9X^4}@(72ox>O>_CyRB^#lfBTSO{xkYgOZay`&@yCg<eB1be_(Db*Gsz{|g@JG*Dg;DK{OkkADMRH`BU01k9Y~+@kV3LlpdDiUv$}V|l-TZ3gzSy<D-H%m`MW;}XkqEf1sAS&qu)-L{xZT=z9qJk*NVfX2U5Ad8KEt(r}BD|*j7_KJ;C>Qabwf$Q3hswXy2KzyX?1dU-9d6sto*jyyz{F}HC%wc#@ur**V>#VArB8vcMB4-|9r5(DsVUno?wG<84d}uK~bJA`Tro@MaZ;;af!Dl)?uSIB4r(O%xvQ1>eBESI9F99v-lulSW6{cs#Ok6*9%O68&kBx&n5svz8Bq_+r=<Px_9>M;&ekaj07nKwfDd=g_BBr&49hMKQ;2(*VF2&PB3xkI)`4YkMu^?mes#PU!X6x8kUAjn1omUv|(n_p@psI@peEZTO8_;>>@@MSdkaHGlxYJ_l7UEbJHk*sDvOf&p84qjj5B5Cp3S(xa)TeG+3&bsY9uTeU8nbF6LvcHXgb)fkm*Q-XLA1aLVMUY$|1yCzKpBe8Vwo{@Wn<X|QQ_aLvrCy`9;*?bPANN|z(5KY@G~vIcNZEkEIj)Bza*hA$<w;fY`t9evEAlU2L<mvO!bCTr8d1j;i#Irojo?`?#j(ab(TUd61#}PQdnL@JN0~jNSMoVe=UGcbl~n9-HVB*+K2dEVPUz)DpHMD?6jLQ5k&uha_7!Vgc8%so@MQ&RAIj-b*}#W8FvpVr4>s#)I#kO_8Z&|CA#6+_48Uu_z8;=BMXL$H1-PU3Z{`annHIp(nNkN(flOIw~K2&5Swcc-G!beMrJ&Ri{1qhI)~XL(ym$Ek7htb;0~lIxQZ~3o3O?d<H!ec+a<fXD2U>WjI6+kg2LjVB%oSiEW>&r?aFo8F(F#EuV;IMd;nHlw$iW7>Cj6YLL$50SLL%tJ}}HSFZUq#%E9%piR6v>jQ$q#B)h<eTaql~?kE8*At^(F|NKSGmC4X5J<K7Y8#rOOHo>@%og9iViKIr}mdFrj)Ml44uNZa8_9eROP7&QKoSyG-olG^$V~}|M+x{sZF`Y}mTB?E(_16i+$F18hRZoJ<=2laqKOraQFI?11^7;aZS@3l68SXTJLaGi&lg~2dq=5Rbc~yN7!PGY}7J(w@%&$qC-<UE^JJW`+H%@zxD!Md_b?BHT5`BFL0R<$lM)yXvCC@2>-DJFO4lqzf`C|Xq-{oWHZX6rs2fsO;NSt1>0pV%s&6ic?`HfM&V(sf%(fsgr#i49ZK%nD{Ly$j-Br0O0OnRtWCWG$#<t@OqrjsC1nLCoAiFKS=tS~E+u`ZC$O*e-$=QuOE#Kz4AAw5(Q>(dBeGVr;qk&EY{Q5+ng?j3xp@?C&-d3^oRe&UX^>)6w=mrgeM0it>o1^WZHb76u^EK6Y_8|cxS3fMYgVu6eqa-aVf7<H3p%x!sQ9$Jh?WSC_lCAgM5TYuD{YoybfTh*$gzPMVHL$bB<h9TF;Ic=2pE2Q5GJ7VK!{!Ph&QR=Jm!=KG)qJ66&lx7a*rWqDABsrX;hS1~iA5g%VVNuY4Go?v>1$$oaDDM8WH3bZ~nr4FmJ@u7x%Efts@I+b-1>&h4Jg2st#_8?shJ7Tu0VJY3nJg+w=n$pX0wJJ#Kj_5kS1rLpNX|BwKu~yCA1g<0@cNvwcsxh11}P#3K^A>ToZ`&wyFZ(N|3zsrxffI?4GxxN9yBOkAZ-C$m+^CnD{7KlsTC@;Vz96daR4Q0zDXH9d9u!;0ye#`iWgXyJe5SnxHh&=_ShQC0Jk%9`+LlqgyPup#!xxDvvi)Jom%TnfCzuidF!Z4?<M287-qYuL*r@d<*ERM8AC?PW(?8V6jfw%7HQHZL+`=5nPW4c{G4Dr|KLW47>9!=4(nz1Cn3fnJ&BOr`L93Hk*LkHmC4Xe?A;VTwUZ!VArYK@pd8eFyY3T0z~4TIj7WQeGOZpC7K^o=5d5Rcy&U&`2p|)!bWXeN5}PZZeA<{>)@u5a<&PN%>|Tl(IW8O%IFs{hlrjg!G?5gQTL|jpcoZD>*-EIMe~y`bOyFbP5VfWb7A3mB)@mtxnY3~4h1moR0&x~OE-Fiu&;v!JcOQL&`fXP{D-U3&>0iaUZ!ZOC7<0UT^tru$DXGNDx{|FHNAkt{(fL^8AB}V;(5&VPl4EDjy||io&B8()M?=V^SbUrJ6h6*hQxUq$qw<*kz4`R2$0rkbx5YvNIR4zvUg;XW3^@ahWl#K>L>-QCl6E;bBPkt^kkaY>8Q1ZNi!NV6Q^Gc)bu!(o$U#5&#ZMUw(p^EbCN{lSRklix)h;-H5L32r0dPmW!6g9oBDb6#%CxeG&)5Wyt1~nlWPxhX;m^Uhb!obF6Z_umfvtb0f@3Sx5p-9(7-F1Jt6g%jbN<E2Te2FpkOf3lLkfvDay(sN0^I8`kNkoT&7;}$9t5gBx~Ct)83O6G^bQj;A<t9B>=YuRNFfTzQN$`gk+EN-i`9?klf#i)v{l=eWN5`2jx8lh)kJODEI~mDQG|kt|AHjaorwu1hcGcWX*WQNO?6^S2}oa&Zl?rEV^Boh$^lU45V~QPr;vofky`UwBus2@F$PLTqpcFwO)^5ZsGXjBHJ%3aD3r=U%GT2Z@B#%w-96YBP&V7#taMzvBgmCf^!ki7AfRdy3MzK|LkDow*-}P`ia0GOgL^_pGGhEUZ{kriKqtxXt@!bYh=WS`f_VrzcWP^*N!15S3``LvJMrP0cK?gBQqX=r1)`%rz$a?*s=&6wM=vHo)x|!#HI9z<0EJD8<!;{OZ)Y+x*It@>rKyNes;&npz>;9tE}6EEWthUKK0T}xf2HGk{`kHcCa4Y(XK{1+%Qx=aQ}(UY<c<q(geSq0ya4@R6fqC_=elyQKnxI(G9|OKKPQYR<Al9b5!Z}LVL7ytl4o_X-h90G23rRGit2j(n+&B|k^A#|YE~-piw8JdD(D3VC`$=hugqLd+Q@Vs-v_42s8s)_6^DZQ`-MW@rz6I;3n-YjqcdsKHd_7CoQkMAa(6=|1s^s}KUyus$IvNhvNSxjR|du>>~4?`T}SBF%MCju@}UPEZukptk%ijXV{$SogBXtxzD_WrY&Hl^7@Gp9+dXdH@;q$mv|VFj-^5ib{P<J!Cjvv7t|lt@h2B8DTSa0!_~^5Mz5;>Os^Eil@mPY3j>w#<_j4X}?yHe@ZociFIfTb3Lghj4vX>OxYHyTO!203xX@p+rS&MM(40N60YJFZK$K^ke$;muh`t0UxFx>zxPw*Q1l=?2iPZzYY<m|p1@IwJe*<&lJ_z42V;#g>^v6AJOOO85=A5fPKz7Pv>h!9GCi>vdH@fb;_%^|@2xOFnQrTZsMZPgjzmzaJkLQb892ddpxE4$zxhG!j{fY&Na$=rAj*rqg{medBvWEA_QwE<=Ipm%TnT8Gpi+a;VM);Dyb&Qp~-&Pgd&9%G<_HA0jNs5(CG9Qi;Z^Myo`-=F~qy;vzbk9KTu;B%rxZeg@2)?KiaJ{>q)>fUmebKCV<aUmp6qp;+~p9<eIaZn8Qa#9`VlvGc=fmc-J+O2mR1l!o^JjOe0Mriqw+H{xk#F*M`{@uiJtM(ACQKBLY-Cyr`XI^&;b_?<l;ai(wiI^_mpq2+bTMa~8rD?Mh3{JOWK_G4Qmu<{ArGWI&<ZIb_mYcJg^*GN_a_0$QJiTeGlaw0?8JCO*vCzXoLRU8&Xo^Ed)ial?i8$4{M0(sn1}v}LiGY9&hTwU@oytfx6>F9TdH#a_;Z?Ufny12&2%UkNv~j#+=w_;bq<7X7d`WR^1Nu`=7Q~um8b_62Lr_t7CV-w5&5VlwVQyEg;oqdRLdKGh<WG&7k$SHQEJtvKOtzyS)&*$9IxHf0m4LrAcjJFt8qEVZ-he6SqU|-r86pDgAwqk!StO((&gX29(~p6#vRNl$ZLKW9@y@|uTd^sx03g_)>7VQESj3lRN!%cmEUB(}^vlAcV!W2ws!0{<Sc`OMBdU~*04Au~_w}Gx|7fP4sWhhb!U6>XMfp)(m04J1!fPqiK7%Ml?y5i{cSt!zk-_kjKjjTUWxU=N&D5JvE5WYUU@Mk@jAdH=r+7S_e0p`pR30d8OSi!#H6?e`#crIXf_$*Ch8}(PWlgvklR;YAOqc)h51Jsw6r(}M^%r6BEZCS3A+IUc_+;U|-*{0a+825Fa8Goxr`4Xdx>R8d2b--oIB;=UdLP&6mj_!GM&eIn;Y#NX^1c|M8TEA4sejnjW{s6HB4!+8@Ve?<42IYY5?YH&Qz(Ng#g2i<5nwW|^XT#qR>A>39?TZEBY6n}>i`Fpl!H#37d7Jsohy^=|1gt<7WiK@SAv!H&C1-QBjI(>ka~p-UF^|bi^?&aPG=aG)&A&6Yv&xpmlXyIs+tuYcAh0EYY~mVW$6ZTb4W%S47nM76A&M-QOfkYb$;)nhC8Pl0;k^d?ByK*j?k#VP^(O*R-B6jlk4)vM!S`1=Y&x2`&TDlXf3w;siXGDL`n{|kqPr{-I~P&hUdps+FkjU@y4|@IVwbhQ6w$o;}~mP(#Wb;aITt_%bGPP)}uXa;W8zC6?Wi`aO9vr*eP<Yj{K~VCA6l}5QiH&gdLrlGnLN{ny7JPNHVLnSX3fsPHr^YQBllzyhy6T{3?A<uqQp@@o09rjah)uq&y0_uN98MzhLh+1>Vpjxzrc5d2$jNmq+r!8lu$C;0TNJSh&lT7%)pO{ABiwQ0HZMg4O<l)J?6j+Ov(`6*HiIu%xAj=BPl}CjSCBzR}YeZi7fAae}v5l;Bs&a4AB^6*ae-%9r@^^U2d5biZJb`EW7#C2YBROB1+bCZ~8Rw1`8H<q}~s*8z7U5A;L?y;z?AIF%x<xjV&-$0+=bfTfRvU&h5=4HMTt$L$IK>CA%3fxdAyhq4ioz~%uu5mDtDrH=odXhG_~9Vy%JGqt6Ug$lz#EON>)1;56h$DNUz8MuY{UZqN`)FK*Qo1*6+kf_Bf3U^0tyL?<~Sw%FJjBp=T^6yA@-_Oq(F)=cX?8LusT>9_OAjG*`voZaR-2*BKd)TQs6$)Tv^5Ryy!1^T1U}-gfKn4ryS4<QrqsLGTQt)GI>7&~%kb<YPhV@?tc=4g%EMSSeKARy1c{a<0KhN+0;4ej)O=B_HUhl4QzutRDbFClf0oZmdingU@8lJR#F1i+gMKJW3?-c(_y_c8kAca}rmT+keaFUMVFPgz!VRFf_D3Q|mIs)5drMwxlPJho1eqVM_WhW9CHH{DtxT_?pxD}`WdlNOyUI_^AO}dUo>;1x3dXFH;cietr4F*BGxv939r1g@}n|$V7eX_LWp)w_=0NCEi0RT+-Y+zn-s`Mh;{--YGpjR$gWg1##_T6*zXn(gO#<yPee2z`0h0OKKY#tGDO?i%d%}rpeuMnuVtjDr+aFszU(_x(`ro7Y`@VDeW{=uaW*K9>~*>?#up=3m&Fx;r~;;x2dg260CTx4<Xs?-wj_1%3A@bu|lww-9grHZ>e8_vpHD%OYpZxadjCsv9>jUYoKqe;}vq=<F5$c?Si<FrOOXpkV6#O~xsxyDC0i^zJ+=^}Vv`c(1ZLNNvftJ9Vm#nVYmEzbEa8+FS0pqu}#V<~>?mz%-PVG>Tr&#nwwmMO9>JcBS47m{o@<%*{El;>|CeS2l7eYP~5Ab*))3cuLWVi%E@*En@0VG9IlA`;z#|Mjs~y|t~I-ZywoK0RxT!*iu2amh`{0z!#Rw5twhC{h`Z+s}a!+|-)G)fux9H^}DklyeR&XLki?i~|tBM`2A@W1QJDNq*^^dhLr<WB4E!XWX%P^r>KBA$5zO#y&0w=XnJb3VMBP;xNPf*>k}q26i-Xd?@2%FdF*(kn11#vH-RxY+@HBkai_ZvS1lPcZGu(^1ZClmgL_C<N`dezVC?#9s#aJmhPDubd}KIo|l25KE3)JvbhH+xog2u(>aH}!vCULNnlj52)&7sUz6}H?qP;gs5eFK)E)t}vYmbd5ydCNK=+eQ5V#R-q1!MD<UX0D%=26xMOpw#JnxF{G^?HGY^eCtn+WHm1+O9?ymNYk9}}CaV*APJebh2TYgNFpmh(5sUA<;$>sx!a5r;ASk+~aS4A{hL)_y~_4ImYEdDjCNiC|ZVwnRstxRn)^aech~o|1)XnmcZ!@mUQ(p%sz(ATUb#?H~E(m$NC#5F!MlW;`GZ=OCq^{i?JX>0eA3O@%v(y7xxkR&f0Oh_}9mj|aj1gYXL>dnvF%W`jY<nnNloGj4k3P}^|xJ%k$#DZslEazV7<PuLwZE^BJrHj$qR9zkupX0Gz@k=Kz@nkBf*#C}8yfP{d>f%50PiL)RlxCPlLZS_ODawGloZxU^5n6_&+b)lbwa2swxi^O+#ElSu3IIyufaM#LWU2UOp$lGN|tOs`Uo*SX@Z(qJ?YqS#Fa9s2y%<A!Qe1%sNoBYPjO%-eh!eEeKesG5eIz@P{L!2W+U)9JS`M6kvx5hpB2VTw^(v4xJ>eg9I_Iv1t?v{#vR^;rngjHpTMQ58SB|N~YzhwgyaaeF1Rqgf1wp0_ID84(djLgTGdd;Q}@ripV-DMYeiJ(NjJFKmDbTc|maB(&GPo5zdTkfA@v)3&)dH$d|hLjT9^-MENOg9I~U<-^A9KIK0AqF^K-lXs*U9eUy%;W~?h>RotlI9Bl29InxwoY&jNQIsF*FkK&#$b^2=+L59tYxW18IG2W7>cFq2qL=ia7j{in5W9WLBpYa1iw4h)tL_xK|0cFv1Dh)Z_+78q|0C<<bmty&xPufJ`22CDTsNE+xJ7^!-}P0JY;lAYg$aSX7OR08hH*D8JXBIpJ&)WK*DU4v^(jkY0<AcdS+sSXZwoeiJn~&R~)VjAN!d(4$l3bi>8?dtGV<0Mn)6kdjdT~yQbQmdW#htGD@@p;(~llyi0R35ewZ<!B8<?jU!ZRHE7o1G{`C6(wzg@$R0_QwYYGhT6)JJLIl6fKyF~87*fIWV-?ZTN~fw!H|nHm$74>dHG*d*%3pezk?mcBtRM?66f=I=GC6S(wQ!&bvki)IC98u6V_}>)Ord-(O>K^)>BQIzkN$QhM=oYsL|111$=zfnw~=|13mJy&9mx7N4~L)>(+-^BBQdVT7<43o_H5C8EAK!wJ5qF1A&9!@wB}7sjJ`c|XH79FRN{!E@)Id0#Yw!|o*gLh1s7WIRNKuyAVYJ16fiU=F0{kW%22C=&(SIiyq?nnE0gbMXCR3l7l>Uo!0>OaBhGP6mL$ks?<-+3nr`fydnp0h5FAsr5~BK&_aDO$#t~)0jafB)@S_UmC<N<V{D>qphU~ZGA+HlOF8DTB1prP>PKu>O<7y#83;NZ2gGUJGVUCWNLzUwf*L-UlhzogRj}?*E_{k=9rhC3dca$r*vp|$t=ZL6zvFK20n)gO_Zg*g9y>FPccU)1zDXeEbPIkjqJRR8qm6bk+;wtlv4$VC7fF7d@zkgtZ<7qj)ChsYI!DXvf_YBuE&ZgsNfLkO>%ng7sK4oqIM-w6H?91mCiyqqAa|-59kt62IC6tMo;&BmnnJDJwK%#+cS0eis!H#D;6qdx)W=));3aCPOQF7eDY8_|O`wLy%$r%lSPUS)R-v<E`>`>ZDQ-<P}Ro=UlhT&H`;n#?N7ZQj_$)R}@GKG=LP%ap$q$(l<J|(v3NwD{yt&t7T&O%5Ac=yt2vh|R7(^AuQ1}T);<cHvgIpjDZTJ)+iYo1fPjlH7+|3z~qr<%L+GUn^sc5OaZA?FQ>w(;G@zOu((G`ic*tuvY^0Jo>3i4WT?CR+k+&Y-+C$u-#1Gf^KK?al=3KqUaVH)F8vb)4y{YGx;^AFH$#SHo4OL+u93RGWP5&Kvq98#T}dcsi)G@vClw{3b`-`|wG^et^vA4EOcHy9^u$>*lGo3b7^f{=dJS9VUn8J?>fz6Say=>Xu8Lna3@>c0>7WU5RTI0bo=w`CqHzOxhXW&iN_~HF7UK-Vm3AQ%lq{;H(Q720lmfNjBhtyB~)d$HZBmJWLc3ns~-h#nWK;x%e>WzCUokj|zVWUTXo}!vrnNsY*I%7C=%&u2iME5j1emC^tKU<<4QWiup67JJzhwwxx_JF%3OtvY~M)Il&u&<~-po+zzXNYrDM>Ir}(n6#{2~PA&IFuNNs?Bzb;-eIz3g>ijBC1TQ}Ahvp~k4w1?JO=;c1`~z-{_LUVGKvz-<Gw)QpEGchkxG7%2p<$+4dwk6tEhOs&8|cc4Mp*o0`q<4K4*^C|1Vxm!Y##k#wn3@|>+5lG9pVoGN;oLqOahAqACD9I@R{Qq+7F7}DhYb}LCrA=w+Du_;t69rmv%c&8m3BcCss}L6B5n915SV)D=NFV#SkYX_|CzjmreInvn}MXX;w+lo?SO)uNlp<f@)E1J~+|1CVhuopV8g7k|M&A@g+``(X>BXjZ`r3yWh@V<{(veC+D{T!=0B;Z?D`*;p&ot!~;Rr-Wk_Z7#so_Kgosb(OiS+k!$1z)~-dfEJG{2$Sj_ZDI59nCb`~O&Aj~%G7w_WgwDYYQ%7p3g4zl411e~eEIj8=6Hp#{ge0}xl_ci7OyTc-<V^RK(ha#tl?<wt>H2WAXBUL#asC*sV>uC|wqxS@c*P`LPb~a5Avh`kiO6CqD~wc+jgzHrdI*GM@s>?*bE~i3X1#VsS27`@T!@8?*j_`>uas!rorf7FH2py`RnF_CULa|p<1ao!a|4HJtDShj7DnrIhm0Zg=-(rL0AH{54kUQy_H>4Va0T)y<C132WRjH5bg|0)eVf{*m`kdnm8xkNneZjR&D^(QpuzYdxna)5Ja}-2T{%bEzon)fK{>Jz!v{7Yg!Lfcs(bc9SYfxlb#QjJ;w>=Im7F1Z2@+!yUT!<^YyLgQdWj<;5NT@vDs8(?h7e{64v$Yl_R~M9W{{yFUO6X{sqpg1{6bMOhs~ehSQ_EG=?iksA+-q+b(RwK3K5aNz_*k>WNYbj8sS@ffH{=nixK6>9G_V@%wpM6G;RoG$Xbb2rm3;E%sPmVy)g(xuMtt;3yr(|{}CC0`;&_9iL_aU9$Ocqzvm%e%<M>Su9z@T)n_aMVevt#j|)b$1IY2l1laMd5>ox~RIkOtRtdK7#(wUuoQZ>&D8^oW$S{-f6>DgVb|V`Q&4--y%En?NRQ8^6ksomXu+xgeTi%SJK1)X6S??T-(`Ee_i%<!cj1W-n#HKK!lhWabT!7~X)|iawU1x?SFAT8?&ev;`NiW=F;{-HrvAA+uK>jw-*D`)R@<QwR!^zhA^m?Y}PtaVcoXPT=X)ME@*(j+edXgf13&Wr*ph+QMZ^Kf2&t}HK0J}DNG7g7eSD!G!A<zoNIKph?mRMn`?zHw}?u3)cJRaoYRpAxD7FZ4swJOqFrFO5{P_5!plz({SrmvxUPFMfY$(qaDe{fYGhd2k+ebRc@2!E>W{3X@P3RGodSR)&a?>Ovv>DFdh)ZmCMj{yw`fF$12c`SJ^<~NuLg|2Dq-YE@iAjA%z7{9us7q(GiT(IhBYe03A`uhB)EX1C2P07rjunnk7KJ7<}97oV|->DSb*sah|l{#g7uhn$DR_#FER{16L?KNk0>VP}&R6MeXvL|Kl(u${xQt4XYYDbs$bL$YZ93pE|m){snK<EC--VBxKuU{iMtVoHpfa&7tF#6d1A0Z*@NwPk89^;u;0OnObK<gwTWPXC^5gKwDdpkYJubF$Lyb}bC^MU?>A0REd6)OT$ax39CnVHKKw{fKjird{lfMUxl6l$`X*j8yx<`!6Rmg(qYoeoLsVEvquE?fzU*BO+$9;u>8`gcSs<D=a~_0<h&pXGomg*K`m8KHF2cq#bcrAfUzf^SY5!~-#i^`gHNJqRJGD=s<5n%@`WaSDj#n|hd~FM3yo{WKK9V)U<55*Gc{V&!;2R#Vx3*@05U`xd$`&I7EdK8@v51}D|U>jfR^rj?;u5=PQJM+&_v0zyVprrTc~##N_`M7pHaxtri}1H50Y7=_10p(T**)6w~`-{hNq1Cq1w*Q$nOX3n`xSc7{@UpkXSXb&gDO#Li)SRb@Zba}#AFEl3yW84A2l#}GaT~-hSFFrQ&J1FVY-RW{p!YvBZnWtUK2N%+45#)PCz^)ZTqvvE`s)%?6QWE5-SkglU&k_)fmM3XJ9)~U{JKY=UPn+VNGAsieutmzH6V?wqet{_*8r-6*YGtN;DdD=A?a-<+><}?pwr!_Q!>peKqQ6rg*6EYw3x-XM0#mtES=2H0yN3>N)mLC63z9t#`%<69DmNStY8$dXU~(`-*?C0|FF7JuKj)9MIZ%taIxH1CTuhR&E)t0rudy2|{-l2Y;PJtvT{fDSU{nm$)zbo9KFqV(VoQbumdvEJdk6tc7pBpte7aHPkFEnHm(0&GjQkczPY3bZG~XpDAF>qKsA#kO>xddwf$2N+3UxI3xnyy5L4rUJpM*mqxIzPy3&j-ptxjt5mR4E0Fw7RzX&vM423hmqY>NOH@LRZb4o!CE4$}Kjq=W8hCOZZ?@F2u_M{Y_V2l6yXyIH)aLE$gf6eLC*7;h|Ngqf1mMtv$%gse^``IzuSRE%@BKi!*4IXrDC#*I8qg_0wQNP^Bt*_I?&I-5ZebZlXU`NdZiCU|H0ON~+#MOiYLiP*(!%Em28@#GZ2<fOq6EfO&*<}`AkfRmw#Gdx?NBvrJW6T!p|qh<jznw7+;&P^&1G~UV%MJ$a2bEiXe;-?9Oi8RZ`HGmk1Xel@~#VUFt&uEAebi}v{4^^~or;LszYOCO&CEEE7{-g&cHM-MAjd-*j7>sY$_w*{IF73>xNuUJri-_rfk71x;)Wg7|^`hacjn+X`nc&069dk*CTq7nAH(4eZs!hQ2d&r91qPa?ANI53P81n%$3MGPB4R)#m>C#Z%$Cc`3pjiqVZ}LGsmpppuQ;IhkZ78i;+7i^4*_7@w@MT&0r&cn?8$3ZQ#Bym?KCQ!lmQJd)lp@z}Tb2hx6aX$26f}?#%``F6wMaZ^i+B*UXjzs~wMgFABb?Mv<F6LuI=w7^UJ5m;s<nP8w-ss=I*C_M8LAKiH61$-Gle21@PwXd(R;AU)ZzoHPiV4S1r)jXoW)c^JlbvR6p#(B3RtITm4+znZpkqIRd^nDcJTnSaUW0G`WKoQi#uMsz=MlEVfIA`tJO28aLtZTdsXYIY==@RK|?(`hsUs13@5NHt5<z+&JCcJ4Job(owM=<?JZ!#dbV5uL%qmT!MzEmX~`TC)fFg<b92Oe*20pmqjn?YA;k~_Ze_RdRPR=@B<f;4Kh!Z*7q`Vmo3Zg(<0hUNNJNh^?Sz)<4f!al+EFTfMx$&erC_j>f)G;*4x3T{N`+q;&ch5AE@1zqXD~Yab}7}{^>T)+2k54cy<L7OoFtC7(Bgk21>?Nx^0vfA<?C^F4I8Wfpe!nN9px`NA--$(gz7eiJ^b9Pnhh~NY3^UhUUZ6Y{?xzll66?gLFLbi`JAUG!;C>Vt7%uVb)FR!ix`7GW--Q#WW{f<3o0G#78ER2a1Mlvj?8dgKhh*?*EF|DIJKli>*SeLtu_@}rv2Zt$d>rD;3&RJglb44v|;&$OkJcSW~AtCPsEP49(u6{L3r0~+iNo&+Qv$>vt#sDy>Xi>bZn%0sTOQnSwO>B<mE9fptP*mXvfsM;SM7irNroI;Iq;png$IMHGm12GPb;OC=Xykg&8Cj0v}^)NsOZo@A3%BY8Y;i4WV$r+kxe#P~|IMwN>(Md)`AAEkI-fz-1Ud!35)$IB0pt?9XaxCaeb*y21Y2#IQg?^pdwc%eW=kpnr>?yM&SF$)ADy<rsmf7kNr##b1(r?eQ}MmqVFdcn178k7f2bOBCiV;>`4X!th}O#lD6QCZ1Jr#$6g;>)-)l?bF-qn1Ga<MD={1Lns2(=o8qpsM<+o=b6UMvK!)vJX>E8F>aMoBCpYpwF)C^Q};Z~YO!>|V63R=I#cXlWER~BCDjeff+?}Too}^-hu#6EQG2XWi#0h_JRBhC*cagM<r38B^w0#3PXNLw5Ds^oUy&#TiLY>JGV38k#>~t(j?5XkL+TUr2-%M9n{DC@DwJ;M6G7lfHbPH}a4Oxk6exn)l5zMu8drkl>|kg(lalOp4U8%0nc`~&ljve?RolH&UV!RpwA{$!4sa(tPK(6_Ud<?p&gfK-gsC`V-s#qKey8pKsDWaGpqXN-h`U7ledCE8_kNFszxN5a6!x2j+$S24{TOJV$4CVM3`9Lti&|U->t5@7m_cv1F$mfsE@ofGPiYL+q;&NV*?FcwDT!pBm9jJ5i>>=)w;f@FF`qv&fkZ-z=eiFWb1a#2k#0T(?I;0Yn&!Uu)L{j%b$@;=m1jZa+grnrPv@9}f3H&yDc0Yo55Mg(&5nk>b01=GcJti?n!U`bAp_4bqzs4Cuad@9&0yABQb#I8G2Ay8Csbfzu8tR&+9@%iOEQJV%ow+2dJ}{|InER~-Fy?@(wl!7G%6s>z;=U7;@Ye>@5Q)tX>Gh=N&8jMhGTLp80v(uKjqibbuAci5Z<E3fv<j5A*j|tv6!YhESkVTTV6X8vTY{m0AkhHf8^qp39WwP;3{Rl$FU4a=c0*f-${2fouEfKZ+w^vWdRBnUf5ms8^fL;#f%Xye1A=-;X-)Xvd3uV_sdbHJdSOR1#(d^CzwL78s&rFi*Z!l2^L_>6gz#g*-KQP%BmQT0LhEz&`+B+OH-At3ukyDXek-fRH7nSu_A)RZ{dzSi?^(VZj&fRl3F^9l|^r>{;oE7pXHUgz)eaUcnFU+RaB1<KeG-Q%J+51xa@Rnp-sM)Q8hj6+?pd?v?t@&md}xDt@s0_4A00>2ZW}e<gBS23x-^WC~B{^R%M*Z$m)4w(aAt22SUsxvMA2;WDl2nW>$V95L^%9Km^MKVA;8sRXH&PcJi+(zN{D<&OB_+YlPC&`CVu@uGUw)BXjl_(JeS%oy&lZRATzO*9CImc;(^q^X%XRDSJ)&at_ys^`tOx2<Os#GT-D2EI=ayHJ)-wRj>SYd)Z67%C+$JkaBLY$)Ee<rJuBl>q|QZo`te|Xs+&BgLISQ#lZmHytw7KTSHZYA@a#+sM+<=HARsIr`}o{_)?enX7=Rxj4zPM5wNJ*M)QhvG`h2NT3p6cyt^NmOPOa_*zpEYL)E>OFLY9H+t<rV)pH2Yk(8w?<J+%Q;-_@pLgqM72(qw7GYFjsu5K6}^ms}_O!INa3H;+TcDF9$HV&Iit|Sicf|%7k$}Kyjqa>qP7@e8Rw4-%%df*~3RuI;vDG{=d3RL$C*B9b11$+=F37TlxQsS%P0$UzJsD8Z>v{xX`Ebh*Exfr9GDw0Y?nDX}&D8faf--+P|hS&*8zLb{hJlK$pf_iGM(`Ryx9&m%gb|69S3Rp|bD(7sTN=SZ{!A4<wO59isXqHa)(<sNG1v+EIn?#ns1z>k`{9XmA034#?PZ7a`4br2U6H@yrGxffB&LcxOWZ2PpDI1mMv@u)4oUsU1&jBj{O&RxddIzQGmO5$Df}hC4hVY}Dx}(p!lrie^mStyG3{5r=UTTMa4<JWG@zntVDUX_d(asW6TTJSSV5kzhMpr@fSE7x=kY}YPDv0wfdjDT~pN}N4j(3K^=_12YEhw0ia4$|-h-Qe$Jh=Z!x85X$z97yvV)ubB%vgtJ1+9L)XdNwv%gj<W=vD7f(zmDu@#D#me$hZ!-UShevS-{!LQUi50544(9CfaXYSb_FmezOV(yu&R+$S#vMFKL8Oh;ZRRQzrrS%`K~fm!egDu%%)hE;Eb6xTkIXIbS{LlHE-B6%Ysz&YI~GTPT>^o5*6Vx3~6Yr91KuiFR=(06==Yc`UhHgMuKpT#mzim3ExkI0xKQv>@ume>3-A{QnG+i8G~79<unRv02{XpB%TC(L>FVb*HSdcVHT1?lc1r9)3krCViuLKakdE>=LFEkxT4YQRiG9$cU%vYkfo8MyOKu-3&<p}1e&O|Sy8Cpv4vu_PcwWz%CAs<*v{vk)cV#7X^L;aS7-S>R&m;&J`o4BF!T=?2TBY#=f;1dm`aTZLt+2kn&H+6o0}?ZyNGS2$6-Y54|%Z`^#hb-4*N?w{tdX??jF3gF?S+IL<u!((IA;JzHh_9_{7kcyk6Fb8G#prr7MYF!7yLq2z%Aks0;{_WEn-4Do6a)%XCM=`q!FHDaxPeN&sBHUu)5hCt|+rA)SUS5Y~x7>W~F!7A(5<(_BEOva4a}rcVqw&nH>MZKQ+)^7FcikQaY1c%g&I{B5$_f7hPKB)W=#q4ZX{>juypIwnizXxr63CG?!W%pQ2I!UxN^W?2UJ&32C8Q=8T-S=IN$08^kvIIf%j)x*117p5?7N%T(yWovVYX$;x<&*P#Tn^|X-ES?5y~=s7F~h~W|Tu$1d)QBtrpCdZ^3XNI<zN(Dy%-ivqv0ad8}FYW!F|`XR@)21Dl~t#70K|!mO4dD`Lt%iAa`ysW@}v3xSp9q_!^zUQZ=H17ry^2@ef#M0JXze0cw7{nva}z<4TX*n5Yk-)+w)2~FUQ9>N`_21+8Ifwvq_^jIw<)L#gz(AOfJD(#Efht)8#%0)cWin=A?OGZoePvNGi1&bPq5*8Zp&}@OB53J--WW9;6@f3zsdaP7RyvACOUV`1peiLWWc5oWN;WkhDPe|&ebXRGGNqnS#!_!EpM`LYvq_!LP9mj+<Q`ny!M%@aS9YHcbj}&gQb~j0fBez;*$ztt8rPiXd#KBe!kIdBw7{ySNL`*Hjww~_2-I?0y7M3=`+QayK;0+0~&&D#-<#rLyDSj^HY(Vd4{SBl$C$bEIZ~+xJ&ss;n5R!!Wh8PVewT_sWTM@X;OKF{QZO86Ilr&?2KxFsog~!hcpG#2d!Tg~CDCi2a0UcB_x(roV4`{jkTwzv4YmTI+k(o!5C)e(tN&vWrIRI~togEnj0mtwwYx%;BU~bAP%kc%{c!xPcOJxc~y!4RQrPBIeL<-AIWhP3;IHf#EZl5vQ=QMRf<Z83m;|*6Y@`h_dCfcaI<syy)^5Eb_haAg9;|)Lz$V-{ufX-7gg;&&i5T-X8ZR?`X$OJCgbqNJnZE2?GS5}Rwg93H`-s5%at6>W^eW49uag1$myn%;rFd2lvN!!9AU^yz`f#TcQ{+H)<ph`C}t5%p<qGhAvaff=iV_0!}%s?)(yLe8=-c;pU`0?$Q`|Jn4^me@bz*6St6L_)PF-X=K+m|9g0WfDfjx+@v&?bakNx-&d!dZ|KE$*Ul+l8f=>VkCa^f4_Rt8;{&EW5ytB`w`KveYi8DN+lueWu2299oJrp}xx18A$!+_r#6CtER99JrK87q(Pj4gUeoZ3v%Rs*iK^=JQeIOYTK)93t3*{p~Td&idI>{Qw|SXN!j`G1I+@Z?GwofSCKChlAwU>j1l-?Ip>BH4-bcUJ)5$Jijkx(E+Bxs)LZAjkS~lE-6`zZ;*O=2F~XFnFAH~_R7_v~2k~i%615>DtJ(}67dH6zam&?28NBr$klv38B6JI1vI+j}x+cXW01Vn;HVh*j19sm#ro`2&9|4t!qKdyU4b1{!?2}kEHX$Dbh2g$5OhSb2XQEmQ;GqOR6ra!jKqsp|&d%JJZv$K*d%-P}bPA2-9GViW0A^7Avd^Z{!Mo9{4H%2L0Br(MYS9kAe|$_%7=rI;AQE%w`Y51sUTrNzZeUF1vchP`LYA5x_z$-$Nqj(lg)7UAa7I#h9P~=(%?bOX+5_G2vpGT{pfO#@P^qB38{{lb2UL@j%oaG74a82)s)fbzWGD*(B&dXVkwqSAsuG!>4+o}dgxvpE%FRabm+vf+>)bz~bncP$bLobPq)>q^?*K_y`U}%qdogKJd71eP0c@~OrV1;u!(Oc`d?cf)Ujl#n7aHiuA$?~obIaBF^<0m%7Eg8Whouu(1Gn+b#2FBexitpJy0|+6Vhm)J&}apYz(jkD3=7}z`^u#tDTRU#VA|+TB5gPF!K$PZwHVk~d$o4fgu3HEi=Mwq*c&GdiE|(uiZhsezh|50k#C==$S9|Ar~n1Q2rO;0>#35VD8u<Z%RxCmZU3-}$D<eh*SvpeCFTjT#(!I9qga2~{=BB`zm;LqJIeiD-R>qt<73av3J_(OBXf>d!?qX{Th>nB2yu+fV?az!l)*71=e*Fz|9W3%@9Y6o+JH6<@s+7yqTEvsg*G&jwNFm@><{}}xaqf^qmTt_skRw~xJfJxuYWCWFDFXIp~TyULm>hCSC*?kzip9p6B2RMn$JjA8tI_#{9X)tW>g@DV$7sHWi`|7%cqJR%ZcPR+f>-lhruJyAk2lwawr9iddCER8(O-Jn$7{JUfX5W+K`H0o@-V0=4c6Spu5cvichK$95^$?it#>ZAMhEJB>6hgwZgT9O-W7}hgf+GetiNW=b5W3X2)F79tnr#?FT)A%>Q|;{a$G=tpZV@5Z!;UvIIyDg#YT-VjFto)}x^ywIsfDr#zz}#fIxMW>ow&&S~B=s-95WF1-+z#VKuAmoJ{1*Z6kU3T$nTl*AnR!7}g@gf?$azZTnoS;)V`usupz?wl%Rgj04fn9NP4_2Q^q|EXT30zQm{o+aRQo7NOLhY4%eZkwMFj+dO`ogKQBvPXXnt{7uDnbNQ=msBVXjn}+AtyqRgFtk#^ePGA@Y}T+^+@=yJQtnxB4$c$<Z??jf1G#3Z(^VE4b6<dKT7<X?zfJ33=k8F~k3`yUq*wrL_Z#ac`egsco%NAade*njC8dNSG7o|s`h;CPY<!dPtM=G|Z@>XRJ!X3`gs7d8SaV@bv?&SM@1wsBnhs{|`fCjerk4B`tZ_lD0kU?ug{Qmpir^+|8v3en07fi%Jvigq8+P5P<kue9j;C=Tjnc;<7M0dxaibjqt<#mwq!kkX(<o+)fP(bqPx&0j(^Lj(d>*JAmP9(9Et7COPh0v>pXZF<wqgp6g02u`yo{gGXpF5$kRcpyUUVDgo-iUD+X$|$4I2K;%JZdbp<sNxFH1;#Sf$4XRI@Cr>`%)#^t!y&Lx+mOGM}*9<Xijifo9o%zoU!h^wgz1r!VIHFAXB2#LGx?!(Us1ZfWHc&QKz+GaB&-N?W~-Ib_1)LfpKf!CfIFoi4A^p*?HGj+9nWE)DMqQ@iFh-#l0<z-9{xO37q;v(Hbn$x5*dCCb#P&AfEOFg+U9B_|WwykM%PWocrlL{%@v>3na-OLUf_Fsj3vgYb_9mW1=3TyZ*hLL}V66UYVoY@oH}c=D0=mCUi}6u(HIu@eb$$I1!`uqs11^r)~9etH>cXpKU<d@$;6Ax^?HQ;Q)iKx82X(h5u+Hhn|D)71&~XL(HgdwcL&X39)4%>5DEw#Kd|mfc>^Lq+1!KR5u0SAk4AEy9BNLguvmD0~)cbHd1cEJ$hhu!%DZ<CW{nh7FF1e}ZCC+d$bYLvbz!a37?sMRbwxi^Y@mG>yAht?JpLT+2kkQ8%7q2vSrS!F5>arFnvkV;_gh#5ppoDma{}Kq4w*_`l#Y8s;QRKcz99HJO~_KpyF{55t$Di_J0DQruID`H!2l3LjzQlPx<9wA4#126{jKutoijO%s;+3Ue11eX3tZ>^|U>ITS7;L@tG~ObC0M7#j{Xlf!I`@If8p$T8zm7!3$IyfHk9r`mWSY!H28xxl()O5!fDNjE~B1};jqFclHwSeOeY#~sL{HT2$)9iiyUFhU|@H+jHxLa$s!^?m5C0?U;PP0VH<yU~vfRH+!NC!OD3Y}CASyV0}r!zkik>fr<zXSZc}TU70hmL$WnO_#zI8;-sXR<YN9v9^(DRt6~<4Rd&CSFz1Zv*U38LSWw%EBKvYNoE+XD}YSlugQ%&juMHTo$PPahYedP!(zZDieab^OrC^^GVT02Pm{$x_kbqLZ+R!D>I%&14e{}I;;ga}(|j@J(vyua>xPb=w!}<QWH*iZKP;{=!WZ=?8M7*23%ZR!HIh*igankc-~#^&M!K7f`h;><(1QY=%&o=3dK^}-u~a;UHsL?%dU}VUFq@ss7$lcu(}757j~vAkCWK_~XaAskEm;42K(lPaEkL^i$;(BGgS;bAqkH><UU9o!bk*G`3RRG*gT{p!$%Dkq#-3o2E(R?3hG#Z|I@a(UNt7`(zOL1Fa)^HCD|sfD?V6_7tY;OfQ0#I5LGV)%If?ClW$1hMzphV!Ah}~sHno#^coaGwE=p${sh5~%%nkyEXj2aI&kI^?{R|7CQDu^l1S$_z7H{X`*JxB*Ru$uC?LHR39s<-0m{vg&BL(k^I0=s3qne3`-3q^$NCp|IE6$CNhBR+eh$Rhgb6$N^1Ll73)kEy9(!q{5;epRH2c3sMk%mII3_L%1ts(|bf}x;l9vGtZbErk68EhJR`5Z^jS6LaO|A_s$k6>Lim6sQm&vlWXvy!Y0)?9(<qUTOBZ5pwl(?s}2C65Rj%+}YANr=dSBadR@>;dvEL-N3)Z&SFVrS&h^X=XVFB0_@6Us;@-XiZa>Da(FFx9Wwum;Mt*=3OMxtOBxakoGm<Y}xWMkyP#y!6!NXt8S5jEXlD^M@kS(9dE17my<_*u~}BI<4^DL{jrdVAj#~}r~}fY6309$N+7gW?GT(0l)xL4Uky;)X%z^FglJ4*CQBQ(2mo_kH{szUK-41&C;HK-l?zkgZk@{K+^H}gcLJKz4q;T%;%CiHv8R$<dZmY*Qckfi(5Pl83u9SfmvdtQb1%ASI6M3*%6yT_+Dx~b4=MtgKD86{0*@m*77{1!7~O?oOkstfFU-&n8u<@U+gV<xLI;zA*Z4T|(*=g(KrJcg)k}}kA=Z|z=A0lQsFZ?6^0bb#paX$nM17Cc>FRWYT{$5o2unJOZFPmrU4jh<d}y^_U);#@>P^`>r7dW-!0d4-o%b-I9Hg!1*&ToJCs@nfs-r>7GRW!rr;onQR~2uB*gFiEWz~J+R+Z@Gly=9M172p`wYG2jAfFPLpAf^8tvioz9n?B0Dql~Q24zj>^cGWAxRqak9So63SUjfMtzFl1>`2{&2dbbbK*Ss-_<KXfdHKWGV?F<>Pfj9Ms_qC(N@OMm*4bj)Hyr&C?=WT+sDl>w=q?tBU<g9MOAV$aJ(_Y)Z|Y|ZQD#j8>?N){Y||Wagocb424RQ;VcJ^jOPtd9csdNyQi_u}pJ&>NZ3(D1s|6*D7w|P|PsuQyI{_9`M}XuQgwTW{G;_$U(|Ry?G(RV0&saiW1`24>P}WdT=|s^15M2wLa43*(GbeYrL+xf$8wq}i_MT-BImnEhAr6~RW=p8+ng|f$9*O8SE(h)-g;}nO*#jtp{TUL{M42%HYJ~(1^rQA*DVFg933CE}gkU^}9}%9I$Xv4!TuhZH=(1P_1qsYvq~~PwT7U`><sz<5BloH~cczM9hn+HnR$fAH3ZOjryH%xY&}y>DJ1R2>yo21&7K<;FyrMyRZGYb1@`fmUXaBC_FB)Rmy@PD&mX6x83xznd6Jv0q^wqfXOtuPc&Oyj@9hkI6$8Mk0SFnM47+V=P1%*h><_8+7ipRk1P@p?2_+PnlNLZ^na$++}n%>0mjZM@z9*|-=t^f6kuoyRHxKQM{M?}c1@s_76rT+uj8=XPzGObP1_0NT&$%0I%^J573A*XlMw_~CUw&p<5Z>S3S7NwY_POGTC=QWAOm8&XA{(O88TBuVT&Zz8r8!_GYK~KM`gfObSgbl)tj>}v(hTGttqL_^`ZNCy@(-D>b+Y0J(1q_7q#Y$Gh#nmN&KOi|+@G=pt+Qt3NVi#?)d@C@5DsYGC>SV+ajU&9Znzo=NfE${bYoYSYv>}C@e<*5!rbIF1-lgG?=!AK{oGZRJJme-9&;P5|(OoQzDO=CFL(}np1G`j^|KhfnxLAJHdmgAY3MGj{m!)J2)Nnv{tI6gTody`Al;%c)1+nQxZUH8D(gNIPWuBLAbjh;-6v|fjvq!5)0_;XNVm0v66@|SCkg<hHwTm1u;hqOdH6->uYCs+Iu1a<3NNN}^)lv|d39_>;nZiyae;TG^U_eP(RZTN1uKJ-yvDto~^nEr43CEt(<eSX9m+&1C(V-{Je5jM@@qKE~M)BzQS7K@bS&|=Lj^AGyjPQPEApk`0p3I|Z+%Uw~A@y=%&)k<p739FQD(Td}-SOF`-GeY)X`6nx_)mKvzy}{`<$q_X9Z+=wG{e(wi3ots48fUsZ8K7Nvg&04KZej9w^OnnZ041=ODER^?x-Y1js!8nD?(D5n<%L<WLVTT(}OkHJOh{N#_IV~KIOs_^wc+%wUC%tL(fPDxb*3@SFBEJ%2i!0Yc9n3AkBb<tOQo_CHe30uwz^?6gilLBUwz2E;z3Z_Csmp#@w&$WO#ucZ7Z&cTEtip^g?^r53K);s>erw^HeCq3GS&xMf~10H#GD-x=F>Sbz{P;qMnykx){do3XZ9=;3H_8rfau1D+*+iWop<H_BP=7`=qp@>@YGAdTgWTTr5%;MpRPkUbYdx)fREoo~FP(wSNU9KE;t*)#Z`QPWjI?HN<Br&EvMgE%lj}P@_I=51Oj`{1h&Mfb<YQaD?jA8ObGBw*c?7s-tf8w4i7}zqOq64E;duCrFoLD+;qQ9=K(V-T+$yDg68Rw83m(EPjMeN=9&R>cJqjY!^Zv5P0tZuw<ZKzis+k-SJ`W;lpIZMEMB+od3d5YXF6PlEBGLgDoyhXY7}#)LD?hC^>X$D7td)J(C6DI$3EHH%-|423VvKsH9G@5;Vd;Ix0y(&0(&f^tHx0Q$JrUq7rRpCa{D2WPONL_3mG=E7bWR%m6fGOaIm-s`Qh<Mnhvy`SBFEkuTj-*@Zmq1CPvRPsl>V`^5sVd2h-o1t0AX<79{5<mAM7`|ahzv4V&1K92IgKFXw9;c-2|eK;UbX;v9w+zlG-|L=}2P^Va~B${>HOLZ-*8R3(F;1E6*>lf(G8Z?@nl<AGmsOVJWle!j1XYE>ECJ|vMcqVn=mK87tOJX^26{m?R?<8t>kj);Ie?gFR^1-tz1t@-+nK1gIGZW6GdB7SG+jR+eRu0Uix#`^&0s^t(5^uzqicVZFISFShMXvE>LLG&NJp9fOrZ(vCwNphN$Q8mYWzO}x+bODK_Na7<M-sH+HrQ_kI@4*Ea7AIOVA5I?nGX8^$tP|*fU6=vUv!-0c~vMdp^IBJKZ$$rmkjx@q2rFzp_AU;H~9}olT-t5B27PFH{z6N#@d(|k>MtoDd=!i{oRh@Q&<=+;g4gXgxvB{-NS{5Qe4>4ELG8CU>juqo04q^bY~x<GCoIq2_vJq8mX&6u`}|s>k;UCjXZC9>uaza+mYBR$HFC+OxC?!X%S~(b)l1EZrl&~*$aFbg5DIYASbBRfm0b!{s;ilu@IHU<6p`V5^b{x25sr~ZRqJ1x5RR$Z4pr77K_1Y3dHB%&QPGif3V(i_P4K>w0Qu7Zsn5Zr*|oAA`mQ5H&L_1`XYle#W!eqcG7E%7KkSV#<WXpqo`Pg?eN+ua_AN@*vuiJLRTxVtR-%>Z8OhqS;ASaeT}%$&r%=<9@z+H9C|xs;12?9O-l<zmV?q4-TH?PWgHy#qba+b%Rh)>b%YJiUdt3m540Xc(ty6NMu_XY^X1dU#G*7ND~+_CFm%n|O2XPe_U?}uTcnN?oyz`I6>&;a)iZ@b)_>Ob5Vnys<@RLeVGcOUsuriGvoAIeW0B5ws&N(qJ&N^4YxLPJXWJ*%TPE+l8XDCVe`9wz;6JOFh|0Og<p94pfcwv>0~RS_$>I;1F|!yc;DL4HC<{1xcAJ`XrzXb^WvH>Tf&#&%U^;Nc@VrZM0zBP3>aJ5^xEwF1Bd+jaV0ZT;7#0V4Gr~*3eF$3TGYMaynTQA-r&pDTZO#F^0#Q~sHMtrGa^Sa}Xm|@q?mQa^TA;Ax_U*Y|=Le7eBFV=l?cFswnb(XUO57K`&xlzq!n%PYR$qoBX(apABClC@v}_DdlW^6Pb0gnUA^X);>(j!HvyH$p@|cQLkk3q?*-7mc53p3}hZ5C|iD#94&yF8DohLqzCStc4{5^uMZSk4Qi;GO4vPelUFe6b#xU>Kl7Yz#SIs&V}nw|8*g^{(H<t2C6y>(3s_0I3S+1KILAKIsb7SWpg@?bMbiKYfGkb^%muXz}So8;`{?Kd7g-qz_iHdfJ5Ns+|Q7m!%nQ<Bp2Lub`QP7NY8PdM8OEQ(VN{+Ax@*WM<C$v5TdSzU+M7j)s$(1<Io{R};s3%F|y$*35r;;1p%v)R<fReBlt{%I_SLjA<&qoTV{_95m!@DrNyzfAZ?sTJ<Hze8aMDK$7A0y6I;sFJecWw>gtr}?R$R#LzZ43VEN4DZ1TE$$$Avx*tb=f7E7f6)uJVT@hXUda*SICoR`eJ9^T2F@u0z|yRo6nE7XN}qxxJF)j?Q*bC_^Q4f0tWdaIb5p20X$a&th7yCAGM~PEinto|2m&ZfrO<2=A7xDXizr#cb4@(Ff)NxrcAzvET@{~^$sG%5kUl+44BXvVrWUA{+3MMmK}lFIh4Jz%fjqn4yCnOU*t`j*SFbg#&`7D7XX^$A0ym99I-)y#+9t$9SlLg4a9`gSDqF>TJS)Bg5d?=?;3bf)VI>EDI#_z>1=k(*`^@l1m`inra!sln?OE>0xyUXaS8oFxWp20{IL>OG@)&W27E>~Y+z<@bSbbvgs&#0jc0)znJeXCsJ^CpLp5b0Tjqxv_fU&paR9CZIZKPftgd~bW)W46&;*e(j4;XCkDTfykV2vgh-cX=SSWo{LAt6a8MB6;N3kXVS?UP=I8hsMbfK?!47^qO=b6x4DX&BjR{$}d72Jn;_k<$S-$GEgzE%&<_`RNFFK;E{>TR|Jl1$MvWewX=1)k2FB-kHnonjCUC^Aa<o{oDeee&=%oH&~?$vuW1f^%n_FWEejfv}Baaf;>glUo{V+#X-?PP#Ej84dPkQhKa!C)g({@FLGF!*?n5fVhQ+VP3{ad(0n<HKpW@iTJ`93@<QB1U?!!v4+IP8EGimS3^j(g)UHn<xQ;|~E3kkrc|``zWd%~=omIE?+*5Ey(2}|)4ISY8i5M?n6^H49xIFf%@Va>CUqv%M?CfsJ8Oy+Oy|MW~d*B;jhtgxABrm+0AJ>b{fha$<CJuwxiVi+aP7hc)W2F^0JNsb%d?;gEf^Fp5e6a3mwrbDpqYESpt5oJq3<qFXt+SByDKXN8^R^z=Yc0$CykwCnb$X}?um(MZf`R^KEc=oGuiGf?1SeatL^jE>zNguOY0?=RqNru24wO2wG1F=(gw*>#*nt)Ag3?+7+aQwEH0Cwiox6F{pwP~>h?cM0f7;Y;&hQMRl|H*-*6!PX5o><Yh=|gpq0Y}jp$|;HR#6E{hO5J0>o=u7fA8wTyF~UGtNlZbW&cg|MnU7}G*n)khz<iy{Mn?e{=s-q!{)~<w;X%qC=CSrW=zFyWN~83Ojf@F`yk7W26k0=0#r6-DvW`$9(9%^TExrPk?m_ptgFAsffr*>)-n4*P>Om&u7S6qB;@l$M$w|RHQ`5x|5!6^7?cZ+j*qXs=6W&PaF614tPsu~wRPfSQo6{1=Y`FBthB+tvWr0Z=01^G^T`V2caNZ;=z@MZ_wpw7^+tLnVMUx!^Lo@1Lj8j2#`mS#ydE@5GK56iqC@KN(NYgx@|rLZ_H7$ZfVSRzx<zyo2gc~ZE%0sjtkV%es?)>0kePH@)N)HKS{KDxm12CnU)wrX*2n$*DQ=3r?B#gP7&yqh{U51#DR{2Y&@X4jfhp^N|M<a@6Ed1Mn_xTR^jB!|uTflKf+2n}=GrYy-WBq76yP5wH8?gM8tOi4VMaCfC0Mui6E@(m=KD}cFkqfGCe(lDU4=uchUd_gv*nTu<rk>P!wLg+msG)0<RUzznlFf&1%QBD6T9w9R~Bkh`e|_Z5->Ez9li%)gv;azd|63)687#_r7~wyf>j#eMhL@;S?5~C=gH&11xgWjATRO0VVe|$xIe@pzqwpadP@wfP{{uGcdxW=bjC2kdl2ua5v;l`RFH8KugZCS@+>MhKb%RWPlYASl)F))qumu0V%p!nNg3c>sxRP7yjJ@F^Gww*kTJdjTLbefgPXRNhUX>%c*?UyQwrS7HLmp<1Z4O5B3Zu#ZW-<R=}a^EyO`G9Zf_2ERC%`r9v*vpn8=9iNlQ?m9z)X$5QSRKxp2xz(hSMmT8`Vo%1%m@t`{4(9c@g_GO=|_utULc*2J@UVskY&X_eWjGxST@@sjmFN9)I8V@d|eQk4E}xdvBb+J`;(z=m!*0I=;EZ`Ko1T>@IvWENl_yH(=@!_3-DqX*KuTBM_bYx}OLS8lWv-*OVZ(eH#K=V%eSAK>5W(n$qr$rNx-&bV>XQ!C*JTlbyCHlo)P`A&Xc*%7sl4E|$6FaK*o(EkW7!uZ5L4~OUVTlN*2b?eK9asyV|)Z##rX|kp=dkuR7H3AF<9%26UKqNI>8e7^KWy`QCo~fRL*n=^g8ONgBG;6l46fwB4kTqQTybWuncP-qVKOD?Umm_?cm_UH|>=_euxFX9^ZXq{VsK!wWrq8{=piks)OtUvJ0vvWoO6<S@8L6?hI9{6cV!3R>Z#I+C^S;q60cd^BrH!S9k7vzy&65)x`J+rweBHel=JgR+sI0>DW}ygl@+I+GHb|W?h;?m#IfeT?A%;Lbe1NyI&MZafZaT6{LSwg@N>uwv(u&a*7b<K?eae;#!~mlP9@~H>9>pmRs5L$+j)NT7l=3(Rl%9Kz5BqDuU~2hxgt^MGU6(R7s?RCKq$U0n2Z8j4k`g}3p5)5Di;1!fwzR6G3wyWnDj?49(VK#$`%hT_T9<n5UFe9NtiuH(B}&!_LZsZ=Hb~yZV-=k7Jc|v4I1@K16e`P1+Q__)ZP0P=hfUx+fCqJw<~bGdu_MNed~96AmZu}Fa37EfMN!ZsM7Vt+w;U~0jG1<2jz&M;^b?T|7=k6RK^eDvGb@qyAPmWR8*b}5XHX?vK;s~~Fhpak02kp6XwnE*!T`u=9WJ|SR@$P`i$#E#4;Mn<;iWPRn9<(CtHPlRi4c#SI{%|z4rG?ag?eTDZIdZ=ru&WL#uvpaBIc^lhCJzv7B>**%4SXl*!Dh|2(BKNMLkkKa?_N9cIF+2=a9plx*h9Lgo<oG<v{Hf#C}>%>@yHok4&HVE9SRgHSPl&)?=KS_>N8ElIxFp!AUV)-xAMV>sE0rj{k+6gG^;6U=I3ReHA9LS>Fk_D~NdgAR04jV-H`*r|VJiX9jCcqz8?bfrBZM78&|?#`phCRQ7y^bck}IegNgcaY6k)tR9TIS5qfB%*S6BDkls)uqlF)Ob<%aoHH)GD}&sSO%PK1F)5-99qvVH2)H?DJ0@+`8+mr5Qp5;~bQp>@^EDEsvlQDD>7h-rJ;Oh?Og)e@FH<t_PQT~HY|w`vl}61S-GDNXvj{j)T}j%~<>BK~x!3%}f-j~;Qj#2a3k8T&{^1CsVAn`^EGI43N^!FiFjg&tDgKbqwY~5HTc%EM!42yzNEWYm2(7F=4iNat7KwAIDI3PX3a8`W271XAWYRN!GZ+R05jg|xArS&B4UejddI14-6h(-Ly5b!JXHy68HS6IZ7<}KQoZ9VJ!*E{))qlWwcB-1N(86x@Y2a%z#)*5_l#ss`-ed)cKq^oZ095=hYoCjT3W{Cv>kH|Kgqo%Yqlv$pfV_5Siw}G@&J0+nF|9UTWg8CFYU@u-){=$?XajC68x?eYECT`Zb9G=^b{#~d;Rh&ECJPG%B=<bbrUOvCClY9J&T;C%ChO~&T?#x%(7J!3fSzl(f!@^44BaZd@o?@lPm2@o&1u?iEavxi)zhPrq(qvE96?~74La)fJ2|&|o7k<zrwq|v*-sQzJ450X>S&g%Dxp;;#!J$rBb3-37UFm{5<ZJs$Pr>B`T7VV=^$&-sBXv1D!OI-(;&B%OH8zlvB(D~te?Y~mH{!oM5<8myPGxL1bQ#!AxoPlUTo!FCG1J|p5wDkVW`*4ge*)8E;!`f8CxP-lk@^-9Av%TFt`(G3~7{Es>oELd>1gRtEnnPvG7SXDJEfhEv6n;d$^%781b1ZDrO&)M}>p;iUAb4wRIgGShVHQe-nIS6MyZj9oO0Wb3f?k1#LwrI44G&iGOq-zsdHqYLK%r72s#?2LPBC$1x7u4(m2|YH?rA*@#6R%Zpq`7mS6TD!5y&7WOsk^dRWBlXs+!#&RS#;I6#pb7cZ+X7ac{3Mf8QUEkWna))0^>XtsH*M`3gS|47;OZGwDph=P&04(@nF_V(RazZlz>Ky1N?FB{4IM7>3kBz<D=Cv+lL|X>%=oEuy-;cT25>Q<e?L_YT==AX?VcwsrKvEObm4!O`v3#9DN;UMcRmE+Q?xS$_(MG<}N`xZiV@W6TQ_AaRn)l9#G;P_=xB^>ZBMQV5@@qw4Jqkv++0>BYY=}%d)t$z)q$^ybUy{i!$?9s^A7U6sFwPyl@dm=F(v~HliX@OQvQuk(!gvE3LX(}nBi>8vT(|3VNiLqcA2*lger43rIa&o!CcRTt)~w*k=-@%mE$g0`EaqF5s5yED8He3bAdi$U`bjBp#&WPEG9qt;><%`ccp7apF6aek6y={i#i<{}8<qJ@AID4}a5QlSt>Q;9J}3Zr@Q{+D(ba!S#>Q$Ryx$#obJL6=HIwny6Z^n+kIS&)yqh7$ca^!WBOpP75RPtlHKh+~U;n*+L@y)<xpsvuG8J_i9GG4y#abzkaD0=b{aIy*@bwz~0>%~9HXWc+P-$Xw@p4ps9MQ#|YY|{&gDEUcN{N$J;u3+i2G``vxKVnnCx^imVnFw@baX1djoFtC*)w%81RE97V#u8=;-xqO<8Rk;xnwu#Fo8N3P`2cv>FoZcMGuKae$GLxd9(w->NTTSy#Ndzzt~ZJ!|KS<Ys0_$zV_?B2nl#D__fDF4Ehp|>f%z&o-G66NI{n+H|&E3G+U#VbNgg{whroDv76N`n$(5>OKoH<>ER46iSv@DB=QAa6`H-Tg&_$X9>q@SzFO<{-1rd(<^3K8;78Pba9#4^U)>;#qL_(1c`pfmu?;EAqXu(<t9GcK0gPNOZ>DTF|J=W{M4)+&X)v<IKF2=t){YwCqN%?7WF$nwbY;a={&~2e8vLW-hpv_-6sGz6iVB!64S6)5U~6wi=s#V@T98cp=-Y`6I(LkSK?hDkie@_24O4Y6wKVK0gt^@m>e|GD6!W=or2>UYF|*t1j5aMKc9P5Ju+qKTwdIuFj@DwOLz-DjV2gtxavjWO4v*+<g^8U698iFhuDB7Bg~gV}tlK~*55|AIhy)vcu;zYQ67%=aJ^1AJ<vZzq2<4=IZ6U16Ev)h#&Qh{o;Tv=m!+E^==kkUwyf#V({V7pDsnH$TMIX323fA<lF9bNDCRqAwkC<^S)@im~c`33rvehUmHhMr%%aQ5khp>(W5BhVzo9#53oCWZsW9=c480O4$eE%O|fDvY4My^bT#0AH^sB;$6r1TGCWCjaXEm)vwuVNjM&q*$6a$5;N5_=0Fbn*)FUeG8PoG-vs5#)|RqJD1IpFudZiBA~j(%A>o(@F2v;c(0*#L)x9L45YFKPVF#p#>c7ok%Tn*YW~3zkn<s5@Y}YN<fqgCjgJ?0f2D*2;YK_<>0vp<jk~ALai|*Z^23<iEajU3xv}DPhB1es{pY8t^iI$-;%R&ZOEZCd?mK$@U#S*x&&Upd*gTIUaWJFYgjrQ&zTbBhZmx~48h!+7&Ok?Yz&iO?uFPy%WBqPZLxN&Y1Xrt$poXFbpCIv)7o}_(GULz;M%Usd85(KdG@Dg3*-ojusOl$+biK%c4Hkh%+OC)fBH|7a$cRp?hj25N@;KUk8x6{=HsiRq?{2_4pzv`8KsFO^+`VLma<0qJV()kqSh7E4iEk5-U|skk3(T<WVZm@K?rQejou)Rey<#bT=Ex1u^D0^cGCY5)pNI+TTBI4{IGp8m{D4(RH{>{$mcrHCHU;q1Xf$_t2=UC-rLo5)p&$%X(-B%Z?V){P!JBDkf1Cmru*&oE$x>0G?wX&0)v@IWRp~#!G)^QU}GSaqVyuq%2*>*QVi*&Ad!p9m*PDvC(bg8D|1~o<Jzv~x-KW*G}&&qb}uuG0vUdP$WiRL<B3C|B<+NPlvV*T)gKS*`J_+XzVu40bL%wC5gKe;4^34RpOe@rVE|_-8Yk$@NlKwmste26&2(GFQo6Df_lH9e><f)kSMCl~HQ%MaNF>oa=1&*LAD<<PX{4TWQi`nS9)7l;i|>yWf9$HMP}LDxXZ*<gP3w+K$dPUV_;|~5k$=mlR)^j(rxchFw)_cq$u^}^VOiSb$qKEJcrY#DKrC9G(0q=|)&zX*u$YGNy20JxZbXc+2P>=CivfK#9S;rUpl@<cVX&nu1`F8?Cq}jt?4o5*bShCbetT<>Y{79GeRHL9FISm0V0E{{uq@NGdjsxcv70@WrBYO<|9iEmY;S8b<eNB%A9FNOlXDV^YNQI>lOMJFXqt8(#>o1R^Pg=hWSxf(yStM9v6vbiN3xVvI`AC{GDmiD9<aHkr!jiYm9D^U8j|1gS(dccCyS80<ao+u0RR=Im2qrr+9A0bM~^cpp}&ZU&bI(VP|Qcr$97o*DsSv0Z?<NK4?k<nNwywB)H@w#nYL(Es44eC-$H1yF?w)h&}e(ldHNJU&#D?xb7e6WJENs+ui?Oc1!d^MbwLykd?ktEYj+eFBc%DC;>348X>3DouVxjIg9nzUyhX?_Q{B~F8Ob{AZ+8f4pK`nmu-jhnzm6Heq?mK(;JoICj&9-~^mO}%7<2T_0pK=l>d4tu@29`tqyqN}BuR&isnZCFh(H_hJYQDaf7z>&c={tF8($8+5YbYTdcYr_-#1696Os8yjb=?Si(9Bn7$7G}19rv?Mt$~!I>G=e3(;RT<n7}bdXoFmOhl9jis<StXnsR31#WS5KKhnN&~$lB4+GD%e4sik^oW59>3wJ08!KBgc*8O=(4439U>%rbh%d48#@&MzbpMZ~ISR!rfkz~b#EE>k@fdf8vgfb9Rx$EWz2QV(nBIE47AYDX$s_K{mMqa*#}oOoy|e<g3XctPrLz9S+2D_EG(T>4f~pEDF6C3<t__{o2blLe01saixUlkA!%sR>pb!HV6#r4*yng>aOLg_q<k7-dt9;z}-a`1B%n-Hp{yi&)CtI`eUO^I+ec?zYkzEr(xnf6aWMfkxe{Gb=gG2%h(sKx8vq~~-F8@L8VTve~pD;T!u*3`akdRx3KTXE5!JJ2Ko=WQ#eQjftP^da}!TWV$&hh}@ToUU36XF}fRi6$hkd8BF)A^{LKHgy}MxdvQ!ivVa_5ollB&N3kNc%*Q03y%Q%6k$VjXo&Gn?H1b$$e{4xZ<%!$3U&Bqwsvf=1BRLo>*)1|GiQPAd%E#m}f=uN&9JhX3-V|nnTanKFO_=F5sB(cJ}Yy38AIpXUw7~!S8j|G&5^Tdqt$1sMeDGyJxU^o9vq_fp|Mom2_FKHr7V-?QQTOx=g0GdSC~{r42LEDj0dir6}iV6dR5db~KJkx-}UREa9oK1V_dvQolK<-`w<w4Uvp&x<Vv^l?G`OFm@npEmZR}`nRNx)@#$y?Ht0#>1JReuXs(Z3)+W3%81LpxCC4ij*$Ax7EcZDg&Q3EJSk2VFs(GO+>dtz=>%V(H#1Q`+!;xWGv3IF#a7gFx~nKy$ln6x?)T{<>^e+%LN;OYKv1O+B~T^Ye9R$VH6CwacG-o`Rl?lLDpz~JugiiT5qUBaa8kiBZ06pEpFNT<<w4$c2sB8^!BN&<=OXh!(dm(7Ld|Dt0Tv6XCw;^eqIi^5*m17o{Lew|vg7JU1ta8zWMa!91b>^(dw)1_x7y6~RH)U`l>lSi*%cy4ac3aE!>d9iCi$Q>y2KGl=oT2Zj@NOkt<O>l$c-0Iuo&Xts_ix`NH35=6yywlH7AkbI}0Gpe&>$2>bresk4%gvi6t+aLKi1|C(6FPhlqvS^>_KCyExpdTh>q=^BzioIL$@L2~H*|`#5|{U?-MB;ONUXBr+aF_gy(l0+%`&bAg_o)=N|_YTm$DQB8KG3H9RP)N&D_ws=j3!l4OacrMa%R%;u(Non}7%3TP1i%YkNp+8O-Wvb<QH@@!ShRb;7dSe7A;FsPQdbsMX5*nAcjaVW6nu4wT-qUm2a_$oYR4%xUac2NJJByT(e5Hk#!Ea+q^HQ4@h;5nvBCo9@e<;33#fVg>DNkHv2`UP#M7)12II1!H(*Ko`cA=e>mP$<WoLS(8Gs_&gN&NEFn_(kHEA@F8>WPL)?`m9q#S{@|kyL?=6fBLmg=D_q<{iAI>%;cN<w^{4ZJ4TFK}<-hK9dBs#=qHShU(xHJv$^$y+g3}@#fG!K@U133buXBLntaOd3vsq3}`Lg`NqHftc5e9?`ZC$rJ^<BjxtVY_Zz<51z}Om2m%0~oaa{PzKsab_psY9BhNLM0F_f2WK7tHff~A$R`dW_1|OIalNw{WxBZdwqN(iQ1ueA)q|SX+h*Ge4d3w|cE4K_v`{?m92JMoCiagDpQVf&nAm3Ov*w9?q=9<e{J5cSW(hX3bBBPGK!$*M*^d*-qH#<G)uQLkPLRN?NWjIb*8ZLphi9hw#BR^7?Wy!LjZy1vm*%#vWBsri7g#Q6LRIU_<FWh9FEGB&7MZ-*(lsEy9r?k4}n9%2F;73CqR5JD<VihCUW7umq1Hx|<Zg4mXBD*>m<d>rZHZO$9!Lb7r=pdb#LL&o!`jZw0IjY_J<3LQL=%yV1g=|6U{2fVzMf@BOz1R>iJ7vdV+ySIpLGJR$`D%m^M2^|mh){8KLy97#QB+Z6Q7|lp>=;x;%Y3msh(hUh%_uLF)nId4Mh~y9$Yya0zQ8Mtr5;S{Ex;`y?SHq>71meuwV8yYsUrlKdQQm_*;_%qNz0s?G%gXD@Di?nDHH0G97i<fwITvZsRUCh?@WVa?YCgGBd7$#V`<qCyy(Z~V=I|NC&8W?KoETN?Ml2Yq7k14&6OIFfm{`qOv+c+Vu^g=-NZeA*@PPiKo=~u;4Y3|pMAVLTMmOdgM2w;d6cr$V^+p{FG=IB6~P}zvL)rTBzdy4FMZ)C`jg4%IHuLQHekFT?<p$7bAu~hOD~-w@`~;rdm(h9^{Y^38qErB0dq>&7q)f2H6OM6wi;B-SzNxQQ^aKODObpTbO6P~>63d$@P=BTbyR+YVI8SD<i|CRKJ_2wD<F`7Q##9+makuz$e|vu6CtXvCQgsv{n}MfryH9Htz$vTPS{4jupuM{;#IIE+Si5w)^GlsEuT&oq)=zoN?@B~5XIqfv&vb+dOq;z)8r}NZ?3TAz9$$#l;fD~3IOS-@e`<X5D<mk|G4v{nU0a(3<PFg8;p*?EFkAoZ|JWd^ja_u!<=ppPe=QKf)F0&BZW1mjG7}@4S?*;osG@1UWGqVf}y)K+q*`#lRh{|$h7~9&xJ0U=dJL4479OfxyBXCN}fP7M9xnMF~B`^<DAE9<^>(fK_NEDG2%_rin~qOv?Y+!f5r%noO!pTz5<|GBJpp>n)u4^(U;&;x!8J{|H~ad@AY1^u2ZY(8ep~juv?652ak*3V0tfK*0CK5YHPatN14HcMhCL_Z93CTs=E>6h>dn&Yh~fPG#aXYkbr6@Qdf?L(4o-LW@3oKBO@!k4**Sl_|eUSI>cv*d+;e9g<Pw24@$D#ks*|Lew`>vA|PKst(~)3I~cOb`shgnZBh=2=vg1kiEA)ko-+i>^$v!Y#q%G_>ETPs>w`;m7Epk`Qn$;@&*kzFN0X<%93!s%oI&^U4&_77smAdp6q%yMqM+Kfu`&iNEJ>g`1B{Z<ZiPOt^L!(GdUs)K*Nn1s7IHp!a;eY}<4pKQKk)bESpX1hmq?aFG`)*1B|5yXR?nmF`0Um5XB$DRo1V;{5e%%oTa{<1M`T;gDeA}f>{S`U9$4DpjEvKw2V8w`lSzS050S?^dznZ00mcF!FmC80)+;P=*Aenla_X`vERbZhMO}uG8ifj>`T^KX5Um*W1BCmq3)`}1z<ZYD^g%H(r>ce9^oOPd{&0uBEQnsz?KO(>U~ejW7mK>B`D!B#FUqogDdd;Blir*6rt;>Y(nZc&LtjrjOD7Fpr3)wWn1aDm%*$cTMP)n}3Ho(SdH%$LlrbWqFU%=bijZy#ziZIpmIl#IC352SWDk}YIFZ1!g4BhRgeR{hwrF=tbJ{a~KSi&2aeuZdM*K5fMnwYMeD0|tNJOv%3t;6XN?uCokl!hI+QkiP8HgMWPqO~^QwV-h9paYV6acJIr6`swAAzrOg>IxhCx^N+F<_$oSi%7=_4V}vTl8vZ37^;MsZRD0=GDx89WlfVEEyw|p#9`!{QaSz-mf$NR|kVs$!*KfIc$x%(o3T=a8Lu7-34S&S=r5wLw<;@hq6`o#d9<`KAFpiyBM;}>K5x?m*1Au;%4vkT`*52bec`;tg$cuWq%gw$x|$N(ou9Gg&0=>+)pp+s%u+AFabK21)y<ZD!`bJDPG7F7E1^3!k<}lCJ%2>2klzgYd}ZOvm!$4Xlv;4&De!To&!X&q>ffk-DpqsfvuZ{wX6xs47ys=Dugx?r-axAfb=vy^+Vb%mTaRtge;{~qD>3lZY89$g>%>VLPFgqMiP75TVf-(PkMN<b76OgW^A?}5W~@*ooH~q^uEFxVSE@f(emLGq^znP=J*AJB)Hu>XV*;Q5vkBZxA&Hb_}puAcjK?cIt@xworqq#y#>)Z)!StXy>%rv-1K3CDR$(bm^F{4zMEO|(m(@b>lhkHWL-tesl>~&jpF-(D!PxTrQl;`*o>5ti^gQkMd+)A5nOa6)}@fkj6U$JC~~ApPs8edpGU=+M67_9#ezkNIvDvXeG$)i<S}#P*KXV-^&$nXSBu;$`DrcNljjt={WOV<0XxLLSjl;G-G%8a>?gDi{=;hzof@g|F?ZFyI<(QThVK5<6RFh;MS7!fL@1=kMa^Y&Mv{`QLs3ip&tdd6d};Hmxe+aocj}1EOPvd5Bz!mW_mbm!d-quQ$*pWDV!w6W83|)We*yza8m@r_Oh92g_XHd9#T_0gaHAA`RXS`XYvSY`%@HQ^qewYbfd}Wjq}M$67ZTj8i!I_5hT;?X(77Xk$mLG62l~}V#7|Zm=u>e503l8;5O9;~V#8SjBW23HGFhH)O(90P0kS5=3X#u*X#Q5^X2|&lW0RbZ8sjqgo4cEikQG;X<yCQSDC(`ppkxvRjr^C)%APbMYP4W4SnQ_}(=<{lv8kY-hHKD>f()jPqll1@3WN_*6twGJ_C$%n;LDVRwr-3r|Et|q*>`{Es8@oPDa9;7m@*m~kXz!~ZsUVRS6)b)t{uac584a!@Byi4eFSHTg-Jw~iRnR0kfx2Ny$}6@PoIvDQ457SRDZ^q2P1lu;zDE5{%Dran4P#Etl`PLchRbpH4RtRTodz?um776#qmIzMyS1DMvnXF{*EfeCAD8oB%#U-WS&Pq*6q6A$ct*&gP)-1qci1X_tf?r4E_S{((!RRl-?$Oiq#W13#{9TZWdNySP<V`@|%~NYc@Ixv^|_E6a;Oj22*RHwt%@9n7+cp1o9g%aIJrw{h@Y(x40&`OX45z#SiU;Iu^vh2WEQK0v06*8w3VsY#Nm&SrbAgQO`GU$I#;LZE`LccVnOgxn}SM9v^z7y%`U2c)VV4B^+)M?X3@<Uoq`Be$CyC@H}LGmz!sQ&VGe{CpRM%M|stjjHZeoSHq4BhC^}h|0FIPDH~xZ3fi6qj6x?koDPMsEX9XszzK?TEd;@&U}pRDW0QvT3V{z@OAZqX0z}-(AQiR+ce$^37L1QGp^j#CW9A0P^X!GUPSVb6xoeWkZklG^fD>=1aTT4Z0H~vAV`#eK83HQJd>+{3Iy4-!T83HSGGD_pQ+ZQ`jMH=g?G7t^??YSh34_Pm(rdJa(E*VeahTg8gHh3M7BW<{PY4ZEwDbOxl+{Gk=(Y6P^2`&==s7-*aMBum-${7*7eAJR+^kQgyo)fsgzQKhbY#E$ix%BW5eTVs*J81VP!^P2sw|+$Zzg<k+#wxRQa@UB;lnCZY$x1tx<V>^Se-ABwF%+vfI?7}>6z4HqX1`lNhQ*kXhGs=37Ug0E(HVm86AW)q6H{MUx}8dCwh8-3L~p@HF<ncb%v!GyaVVL(lc6eM8MGKumtUuc21pDli3K$B*PgUWV~7_9vLM@v1LK;Kt{8R-G>{d?&y}C;GY?okpI&G9hC!)_90skIJs|h)g8*Ny)!HdW<#GhZa%A93A$`B(y_V=&ll-OCuM2uN$Ye3e1|34t;PZG&(eQd*r5e?tW$zuV?Y2aqM2NJON#-LJH}F)mKJ~pO^nvD)ETGyE-}$RrjwW}rl&Y0)H6$v4>x+SLn{07K~2hqvWv)D8%q&H*Tq*B=zOfps<$o#NY^0QLgf<R`OX8FyE#okG(j}^(p8q_*JWWXV@8+){Fcx;p`t9|!pRoMAssN}2TGMEk;5HqK|;&Kss|o$hxd%WE=o(N%uE+NgRyQ68qFr`POJ#qZp4CS9ED{q&77F$NH-h+Y{55waSH2}%7f_%tvXc}k=R9t`~x18?x5{YSM1{c<)q{>L?C@|CR%qZfYIvZNN~il+z%BIK+I*y*lLCjlt554>1Ys0TIh(Aw9xC~691tc^je5ka-?M38be0@vq0thT}AI%+i>4rwq!>(q*O@iUaR{#%KR__*LGcnTqLPMjxAXNUU%(fXO{K|QQjRm4XDV|XurLTX$+DPVHl!io5fKHAUFmZ$aMJR(-cf@j>ZT>FR335vSRUuAnD4|ugXgnT8HLQr0oH>?pYwXKy1u~7~&}83v04ZEa~_9<C-}wh-@192@{bQ?E6T>(}pk_R@{ar!X6E=^narG_*>JH8=LNFP)8B>JQ7dAMTF&%7*^)y!q&vTazx+3@Zx2Q0f47ozhkNl3-wzhkj}x_pY2u228-WIA({LZIilr3^+6HR4n5rKq)g+L5_6fSXaR^|f}b!o?m;B-y!5<}G}Z!$vJB@h3nnABUO+ZHz>2jRr&xJ<QJjLS4$<a;fUS`Yf64mbM8i66g8p;CBqR?Toy7pZD{&+=3Ho<vA8QlA1VQ6gw+ODm&T`j(;)Hv6FI|^<BE6;F6;V4k#uHyUg*(}4eCATDHb@O2W(&y%=RT)Ihf}eTo~K|d<Y+m!Tz+!Z6nupo#0Cg5US=7_rX=UIyxcSr`161z3Kl4uJAZS91Tzrh8jFOZZ=mhjyeUcwnvLdV10beDAqVbFFK#w89&Cz*BSB6a1VJN&p$EtlHNiS0m9s_)d7C>L2Q!qA-r1An62E-Il(dMwA@#}X`hPn3hHLnZDfUgk1YLQQviH<6(~B3m1h)$eJi<=~1RS_V%iz*9i1Jtc(`nYe9WGMhVc;=JtbFNtW$}1aWc&0Wi{{A}J*NsP>c-Z-cU9c^ET=$|)&afViI^I7XeINtWg`9lSrtW4%pD{!^-?!><=FS{>}DCgT-<)EWAQbCYjOXF4j!6I+xahvyXGn;E;c!giHx8XAC1(L3yF=V2_5T{*Jb^b1Vy$MBEcT}pjy>cjH2pNBaMN}J_}L(g_UF*R|3OoQ~MSbV0*>b&-}46uZ$c;D#e^$tSmP?YYwu3$>a+o1w5K<_u_E|-R?({pX~U@ib*Hyy1Ux)n%lf~m^_kkL)Ag4#ZG<mrI7I-A;7b~=*$c|$uJn=8oLdjzWOf>AMXrhh`0lQWG4fCu8jUpCMU?Yjfx-Un12?{zkTS}5I~$<I(@8!P#p3e`0Umxe<1{ClaK+%55n6r#A#MDR|iX>LkzLQOGJ>B$L{@esWN27kdh=0iF>I)L>1{l488GoiWSL>fbG8<7CGBO43>l@mONdI?<4gJ!V2jkdQKE0uVQIA1~>%%aa*`#!22c7D+TZJOMXr0kS)0Z*0$M?o)97q$qux7P|zk;HbDHILmfH!)4uoQH^~LVtqjJ>G<9L%LkVICgWKiwgbQKy`<gkc9>WfXvem2bOXvPT-+F-#G7hVLjRjPU7z-#*0VEnMCv_ntHCMRrvt=;KFpXerl7>5KaOR1!*_<QxI<tAs%(WecaQPc3n;$aeHrC`(l?~YKRZ*mz)(pWfIG&K1Ch@nf_XM`L(q5*{Yvn=~nugwYi$%Iv|2rVf6l)fGK%_mfmHxJj)d&b&4saq~xI_<<+OlZ^<@qcYOhsM{US&TM3?Tsfrk*v>LJhW*#P!hcK5hR;|IAczH=X#cq1V_DZFsC>XtB<;D-<N0+{jpsY*Yb>4Nyi0@DN^DVR49Det$7cnKQyVdO`qVT+>;0n6}Kr*KG2iW!}Xx=)OQM^L9*AMUp})0pD+c^A$CvlUeAhlK)8#79^P;l#IFi=XKJPIr-JmVdN__(WM7x*2Ysd<|E4wbP9G3KyHVT9EPygP)*(pwE%yDOQeU@%lj!Xlx>y;<yHUwkH)F?Po)X#5Thjzm7kVxbWHTw^j*KLhnp}D!BBev;YorV5fEger>%`%D{LjDZv#3&Rsx|KIc1&aO)TUSrDV%+aTJf!4uyKZQK;54$*qeCD)3iyZ2&lQ^Y*Qm0pcZQjWMjWMN$}~=>(y)+R?eFH|9Mu)yTwJpMg#W1^Uu%X}L%|ZYFHrEIrQ^!FWoNHWK<;)#keCksj4CJ>v=m;F^B9a4svCJV~qzu`UaN+y&w~!1}NGV1UhX-0Qx`Fr7|6Cnc0h^v{hV74thad_E;T!u?C9F|#Td>1JVMGE#$?^wwvZVvB@p9dVd&fB-T1ctQ;D_V0_%1_D5<5K`rZlIAzNGLg(O!Z^;LtzEL-GKMy!I`_+iei(d$rOgzr=sX{vSuPwdB7E}-lx=`QPF^;sSt2%R0dlw}3{Xort{ZSKCCek4(pt0mS}rIhx3sr>I<E*~n`ip``Un8@fmZVMJUXFy07_*1f$wVTpgl3CeTyXrpL~RJ*|($=Z;GG;t@tno_A{lygM+<A3iuxgJGRN@6sak5-4G^nlBQn9aD&?gyIeSyAEMnsy%{nCXAl*|&_Lls$0_xFdk;n1^EOUyzxYOYgEV0!(PW2jPwV`7r0=T_>OzN-6(*;CO@6Hkr3?!7EA2<#-jrU20OPz>?5eBy)E*JD<4V+CvJV{4H<6>vPgc6eYNv+CH8bc(6B9M=f}_nj?%4>v-os$gW@o$=Yw9H<YnoBabJ&l*PRr1bb{3ZStsn~8)fQY^cIC*CDO1PT4kB+d0IS>F`-jIWcMPu^W+#Te^kMmfNz^T7!ky&q0)Y7=T~b7$ho1l5TInQzJC)JYh07EwEak#P@{l1`Y@s3jM)~a6!MS61m7Ei0J63|q25_7|mQ+t30I7a@_itA#xcMt*X*bt1U3N+Xd2ZSy(&Cx-FB=l;*>u4RCGRUc&2LW(J5s8X+2Ov-oJp||r~V-ot{34ty`SRLitF`pzqz`N=Lyr?uki7SN{X$R;+VJI)+~E_F;dNGBz6~s#Jl9Hj9tnKSTpEM9s)PnBHa>KY`Ub;jEVQ_%@SypY_uM}XAb#K96<GPdsh^kn1&6RG0~yg_9v9VWr|G=Hjd>3$)p=H?ckK$3h1IFcF~7cn(+rC<Nz4gBC)J7ydJ>pXeI0I@N5F-6t&|#l~i%k)nE=xe}QO|YP?bRs(OFpF)+fDIl;iDn&1$=)^Z<QV0i&!3=63M#;L<UfxI-p?|1=*I_t~lEZ6@=Yn(8<iaL0fMW}Vly0@7zAwV+nrYl@O*u`#{5-2_PnFT`>jD4p2oQpp`?mHo|%)9Q)upEjQdPh&I{@AfimEB92ooPo-Kyq2)<<rxrM6Ge?M@b0NSxI-9l^1C%i>o(!u=Y@Ml{RsYNTq4)j0XnDsq$NdGv^y#xJ<1)z3D?D)HIV8ckq_rl2&>)Pi04yZOgB;%FKo){@vas)K>M|K$a+5@uSEv{aO+xoJ!RKlL3b4P^{4r!pzK$Pe?V>WA#WO=I0jauDqh64Sd;E1tl9O8q114TJ0@cA&g}OHk4KE-mnqpK7eg^&@}nvqUu$V7*5m;7DGShY++UCG!N0KkhM_t76#oA7@>hiAs56;3@RmDL>9Xj!u?oPs({K<Cgm^cJ3s~xbpQ`#plVooYEL!M`iT@K^y=^;#ndLgymSM)8oe?{;7+Kf18}opiul4WcKZR9a8QH8s|W-Gn+TW7z((t^b|~S0w&Ii{R&9*6T5Uwipb9ahlrp81BBR`CZ+BaW4`YlC&k#b_0xttb101dx^_ds#U^aB7#(Fe{c2T@*?b2viFmJNZ8S@yMeyFCrRTXK5Kxi7Id4)8N35JCW8X6i=hFa;HM&?a)LHO}++~<wCY>iF*gZn+MzJAHk^W|Am-74pRk@R9a?_dhTuAeU()h(N3j-6~wh|a8hqO{fk<HILnex?TvX$DU$I(`n(ttz3=<A$vcVUr!(!IjU+ZZ4U(-@a@S{%fxrZ@c$RM%TXl9y)_OyKGKk86Z^+ImvM(Zg#v*M(+omi|+oN<%14&-C>k*H?qo?&^ddo!0u8bd=1~*l@t{+gy6Hwf8MB1!hO&Ey9e2|;Xmij8%kVITn{ufngs}M<3LI>+P(F#O$pR2lT2$;21aKs4i1fav?k4avXWn1W{2`QdBH7h7evqrhER!GX2eGs=F<S<!@>g%4b=-PgCizP;8;v_JW*)Q`2jQMB||}i$Oi})h6IAhgkTU?q?uV|B6d!_Ciaf2=#z7havwLBaw1p&LAGhD1`Zlzum~FmW3Bj69kPUypY$$vr1>86HhW;2o45a?3vti(uiYDCtHlf9R-L>5V5I8^Kl{$z^OxE8&Kl~DB)<>&x8?EwyJh3HJvEllzSwj!nRq6$u+abFd+yk|mD=jY5Omr6=Ki<#$jjb%L;J4{V|;L5`dhf%{1NIl%XQx)o{uP@KFjFt>GyMQ*&jc4mi|7zC%5~pdlB+}R&qP_jxOr9bJy-U_#S*2+5Nrq`o0YFJ41h6$^6eFdvy0UM(G@6$PUVp3<pByegEyfpOX*&?Q;%3ySt3fpGFzwcfW=1+FN`5Imqr<VSMP!9v@tGE*Cn<?qV-S#@CfAx5btnf7@ejw=b@)LkOcTgzZYyA4b@{{T_1UcuFQm@AtTO!yY)%2W#kgs3646FM4mce#x=z+!-QCOvvVE+0nUWO9?*s&%4=mTsTKEl{s|=Uh%jz7S5%D2Itao=?{;D_KEQW<M|HI<s)TB10$J{i-O}Wdj+l8XePXS&~O3alBkeenU)_SBc7{+*;p0L!~~GaN8?fPP_Wo|K$qqSxhgy|AeyUF!J-0k<=RlVun<9_s0gWec))a!yml*H=A+TDfId7V6%PzNK14c~<)d<WU@BBLo=v5La}q@3acx{YppMK0OecfEgV%=p@2G%aJTxJmOsB&~1&KxjL}Q6S(rL@klAcP(V_@lS&R|5?RbV_i6RAle0D(UEfTN(07>5aof?|?fa}X&i;SjA3jp`cM?RD$`Z&f!v=hk}@e$b|dJP=WJCB773j=KHSu_(&u$T{o8{pst48++n31aO!AtCXBAT&;^jmXZyKn?)n~OWX^?t^FD!Z07Zay({0gK40d3GFsBTRreRwJ0ep_ebwVEvx|=vMhmP@_`Ro*BPP)s9m66-Mk+&=pb_~$DH&Z^b!Jl0xtbi93wsgVx7{zcc7eSln^kTq9+#5=2?Gx3X6PK3x4%Dn>%))HzxSYO#lmID>>m~QiG_3V!REd?9LWpYDaI6Qhe*R+UkP-SE7$pce6A$v0nHn+$=iL{)&=6O0^BaEzIO?Eq3`q8*W4b`nNW?+*%eCA1OX1R1QFAiw0i4Ymk`dKlFA9G2DTmHzgOMY0!1HL2tMn6uRBAP5-MBzZ)&KJD3C5B3laxOk~U0qTm7*<e{l3w)vFkMuTrB!Z|kC77-<wPTSvkP>9CD79aW7+W723g5sO?DRnQBS&@3`IaL)m25okm+Obit)M40f0{tzlCDkdf(NGJzI!`PpSMTU`oi%pS}+#BIs<fU+0|Hf?-H+_szngN%3)KpOrwcER!5g);nMbRJR_L7<XHLB|U>5U;^YZ{#KYxSEdhz)Mld+|w;DVmrdn6)uURVHF%H(Evmj7iz}X>QDD!e$0DgAArMRWp(dI@JxvHZzzMB1a)1VP`dcDl9%35M$1z9A%-nP0>VEEb3w8+hMgZZ<B>enw!&73DJm9vF+Pt!Kuo4Yh^rRs+ttja7^<t8CC(6o7A)rzi%&;bxn=fbWxoinTUCshkis%HCKjn(O1S^=+5Oo7o+5b{-peu&e7va^$;I?yvyG&#{QM^t>d>l@!WfN33i=~hx5)^qL_F;v2h`UrD)%l@b=jI6YiYi-@lIF5-vfLSBygV?Y3QNU9Rh*)r8SHvvu^Ep^H_f2S#fl7seDhe2w3Okm1V6TQZ~20X*>FCrfYn9^1kgF-UB<Ai2KS5kCJ1J)rIKG31U8zQ%C3Tk?AxxqZv<Uvtfq6UErRQAr={r12!uP)XEbp<c&u*`+tPk4RrvcH?(ZT|4L{p>@1dG1%s9zS{}(@wCX0@u*Y%h|dI)1Pzi@aY16kgmi&~fpQUx?A!)7W`WC-JVb!v%oqttr;?GP4hBd1t^Cah<|M^FQefyzE=;Uj3Q(A3g2F3gl&DxY!7jmF!O>x(j8GIRh**V<;Ar=uobRC4W+P+7q;e#6CIi7tn<k-wWPVrKdo$S#QB6k!j1N&I*}b+NSB!(YcXx@o2&KuzmcbyvK|+EcMIeg60w7+3!~mUifES~xzywrr;M{(6;E!KpnK?6>h}yWHPoyUL51}0Bz=Q>$y#Zq`Qp{q{njkC(4xHOd6(t~=AWo!8L1G#@i?Nc7uiFO2F4~B;5wQyl19Dk5sugyza1|CNTuf9DG60T)56AfhXH3XIAp->n2%TK0Ai~^gUZxR^1jj?8ET;;zi2#ABk<G|vQbss{rfOrOV*>)Dlf>lD?AZTyJ1Ez&$Cmcn**RuRTed=`09j&EvVPrXYsw&<%a+URxs;DF824H3CTfF&4EaU5PFjw^hZ3;sNF$~Zdkx=iM|=<>a3MsdGIz|`Au{I_Mf)t1rIjm2iA<3-z);oRxU7S1K)63Btp-$?z$Vzl00&?iQsu}@G(Z5%Nyw-NhlivW28#j+repJ=(GLs;Nk1-_2_&t6C<z5d5OQr`1R6Y7rehrhxj-W%mFGM(B9)8BwXv|UxB%nfz=U8nl?#sTz~BS3!F*8QQL*5;C|F<t2MN}}&CscUJ{1gjowMN<NC0h+V1fuAARwNO5lyAS0flHVfG`vwgW*t6K|^Mv2^p-ulI7|uhBN^Y5C8xr6&L!UKYW<14-qd)jCod*rh~IOTqt%y<W!@oX<3>$p^b8)_s_wX?b=1?ZaaQ|$7Y7o{chCNUuNyBFsA213q7c^K_`$XSxI7ygk)0W+ikCPC@i8(4AWv3M>`(Q<(aOlqexPx3i7dGt*;$H>ru?9_XQm;sGE+2ZbDMoH>hmV37fE;ApWB1B~zl2;ea|Spe!Cl%=y11vRHO`qnF+M_4hh!D49J(Be%0d0+H>#QKK_WG?}<%$DFyDl!@)kU}m5ig_Jj*M&7oLm>_SDcbX&-g{cnP(F#>*zh~-grQ9uogoJGsU!#E7S|lS=i)hwc2Ol`h%qIOdK_X@u3q86tY{Hn6Jzdoh4YyUPTM>J4r{9QC6JrwQW}2_9HK|TZIY1bBEQ>9s&Et9eBA5kgfMInY0qIC{(c|&a3RQ~fHg*ozIZEI7W3ZV<7i~6=+rQ?~>9%c=sXw{wy>`?GL6)PTkL?=5xXwL<`meotBBpHPks|ZQwZQ0|<H!Mt)E&MjAvg**;h=?456~_1H@LmK?U)zBKR<i*c+_K&==6XA29l;TVIMfy^p-)GayX1%-=;!gnQc)PVMw3368k9J&xbvKBAu#pP88ZwA=H1HkZUvj=Ws*V8<at5;kYKsE+&ddn$g9asuzmEVIEINqse5I8BKj=Y@&3g(@Uqq5*%uclvyeBrx<g_CT4Yr*vl$vs4A7rU%H(VTgKtvcA#9l*A$yND&v)rnAX&x-z}Od6`^=0omK=@%?qTX{DYm#Ma@~6F6v1p4Hr$t^1Ifw=E$UssDn=>dkX6?B56F+bPtzNFcH&;UK_0@MLjwr9-OGEq7^H)ZXVBM(wc|!n9?StRUVJ0u}zz($)fm-n4I=g71qh6yH&L2r804*h|a@o$P~F;PE|Bfkp_s_L4VTFK`9(u$>damx-=cSnJ8;hq8kRXOe$7LqnB>2P1Mne(%e~T$T=2$PLoQU8RATMiZE03(s^`1E*CCps-mg7U<;<msO0zfIU4~0005Iv02m-B6iLM4U^Ey7S(@nwB!bA4%Mc~xFfksdh>EfdGzt(H8Gr!<0T2L)N#n9ye7kT0u#h6;te-zwn00^ni)`1TJsF;%n#{Ngt?j-xte(&{Q?A7r09zhZ%F6VN!@FF_<6~K$;ka(!E!Z1Pl|9T36!&j36Rb&(G74oTu(7x#dBkyfRa;nqxSag=1}{vc5f|(X)cVSwe3dw`DSB7F0q6z|>WNQ|>jX#4rnT9&rIT>6TE@#>w5K9eu;Loa(17i6MSBS-n&6mCRIfn=eR!yuHy2Iw#rvX#+~N*E1{mQ^v(kEUWCq6k;?x}rfiLi5Ch=9ke~ZZ$W6U}(NNDX*r(?s(k;eJjYf2SyW{ZuwAvyG^w=*C~V>}3n>Ily(pi0*aA`u*%Fj)K8VjgJD&mdpi%GOwrfs*;x(M~wBF$FE84oKCIKo%y@S2$5iVu*_?PUFyEy9C4o)QwhP{EL|uVsxxRth+W%#e}2gI@~;4a%oQLECYU}&?1mM<Q8g=w|E4SV&u$`oTY<Z1lm)w-<6-LNs!F4aD-oS2}4guF->q3@MI8fy=UJZ{7e^auUgzE#RrBZ<0q~Bl44;)X%lJ2lIr{mPb1QI*gOFbE=B$quuJWe=cUb<<#;8{8M;ZZ;`dn9RJ&kk<@1*2Y;9-ddFH?ID5W<p+xQI8lR+V7i$F=IEg5+;B><KhVzNUQ^P0-oujQ@a2gBopR99x^i}>u~kMS_D>wMTS^Rg1Fn`^o_vsd0t6ST!bt{^@JjE+tG$>tdZ9fm|LN5=kVr|CoA5Zek;&lMolO_;!-+Im`Y&&@w&4rH4I)`xN;LuH<<!=hbB`So85mJSw})uPOPj}zUFv=DsTTt*!}XkZ7ymCJUvTk=HY{k|7<)thK%;s+xQJcOA52FLw!1D4TGxayE$kpoEl_%2_J^_vCdomn|t8nkKeU{H?NqgcER;-vwKzWnGIeu*jP5nBQd-PiX@29Icn#3D9qC-lF8RISzIXoMA5_m<J76dW61M}tXkO(g_YiP}0Qhv`GSqy@!D1!ccc!rPvFlZ7`<_(u};I7`bYcI|_P$=tRKyw{$?ShMgy|AYb5gk%W8*M%kG5@EQIAUJc<t<kmX%z^Nd{9U1Desw1Z%lxh=a{@~G3I>xjS77mINQO)pzVG_!1&#-Q#$b^u&166vcP;!u+p!LaCr~JL{o}sRLiJ(cQbbf!>WmOU5kHJV?}FYUqw$QeqQ3_Hq>akglW@c62dL3MOdZ#7n%)f%G{j9OeKpfn!?ryvGh|5~|7~wlE1uzU>t`DJ_($I{WuBh_yIN6H^_R5Txl?XnLsg9dfmhBJPTa>t$^0g_BBzDm)%hTX@RBF?^HWq*JRV+y+QzOg;#RI&&}++!*2y@H(Ew#Q@HPw>2Esp&z9XUidbmWG&4qtZXuiR!Js~b;X1CWz82`0qxELv@nXgb%DwNALYIu#i27fs?igbq#0Hpx`J<$?NdX{)QGbS_<M41t5OV*wsqq|Hs(x%<ytBuOJL);hphjZ8#aC^P?%_YMRYKON=h|O7El2&Fn;ecOm`}9Yk+t4orbbF-z)X4D2j%2jGP5cf?ZksJ@;8F!_>GtlJZgV{|Rs%x_wcc&99r7%fUG@H~QglhRHdxoS|LYqaZ@b13?yyeW?)o3(jnG`25sCaID#{z>CI)*cIggBSun#8~jeTud%AtcQU8$uA<-W*JC^LPU>eTMKT6G?@ORbt725>Ufd^c3h*|t8+W#BWK33~>qT_yX5i=m@9jAkSa(bINi>9&K`(KLP5msl6*m5ri5q+!O8lddg}`!-8!99t)wuZzCda+{OyZ3;cP>bHEddt$ww1uwPhpFlnvBQ9uDgtJE?_#PSU`kF^UiJG;<<ax<6sGH^u=ud6FfFh@2^T>b%0y(Zk*9=?2dIvzP0UC+fMpf2ac>n=5*aeOhlbL`>??CdA@F&4^l_W_BDy7Kmj?vH{4x|QXA`!logO20**Zmj=A_kWbOX*@DF$CdFXWr1Rb*ObQIf*hL#T~Nt*;$+k?_*G=lS9j!6k0+{pb;vVd>mWiYX{vM_7kU<rQ~fB3H9Qz)tdPJIal;a#V6ZUW>y`8i{Joz&X&dY4Q{Iw0oMlJVrhqs0_|HTV@;8V>l%g3veUY`(oSopl$hi-l_y?MEv9e!X$Y`hkM1X=B{_V`%}_P0vg}g3p`%L>g5ZDJaxx(CUo-trB9p!Rw#NA|oE^TJMHEwx0~#b)p+n+t<V#CTQh_JzY)y_*48}A6dC9rWxO^tlEjS+{Gc`1VV*-@4+~09A5Fg~}E~x&7tIdqKbAWkY-E<U~AD?_&cZ|c+hYlH%T$85YW<%(v3N4pI;*Ob(4vZfqYuI2p#@(~H{J#!pJc4$aEEx-1Q6Og?)0z-Vn`i<Pe@1=~aZ+4K!cxxOR7*S0xLwAYhNiMcOXXyA<T2#L@ZeXTk6VcD$T0$k!P$%iM8U5*Ra}+4nTwh!MX6}jOG>vVTUn-mGd$1;oWUA5W-!u9su5`&;4l97XvJ>|Pg(<TF`EOa`eu6=n>)5XphYGaxf5K88gO+m0P9h-)7$)N^JOz*qbwYvn357(?W_#Xz(R+=!f@aEudt5dUKRJZ1{{SJuv1=*$+_wvH7M8WeRb0R*6n4-NTqg;$K3wdqE4|2k<fY0VN`OPAc#>3Jf_n{rKc4D#VGD>nc=j1nelvP#;B7phqo_(SbU=y6gw!Y{X;|;m6O?;5i%RE#VDh!US*VPUoOYBwiwm{e7Kea0VdlpADwIj1gAr&@F=_Mu9h>exufo3x*m;^1Vm1}UMo~+fnoq+wD)6P5(ho#^3*5CmYZ9n*IWK<ayRM(pl6jDp9A(@toTHon7GH&(uDMRXG5YJ7Ct)LvNIZ;6FB0iJbs?MlsUc4*4sNLH9KM8=+anvu5M{@htA1w<C75EO9-r#kl8Nk6UZi0;M6d>dwAKTp2uN&`o#(0C!iztiZcYRM{xnPx=-Zi;dH_K;QmaHq5sqxapF4kSb6ODN*I1uOotNES17F}ZLJ-2VXH{XefH`rBB`yZrAn0Dx<~L91Pc}A)_*SvOF>ZFW%k(-K>g2vvcbYo^EVRF?4ez&#5n9a*yR;KG||WPs<D-IMu-KvT5?eG29DuZj&~K{Jp-$XE0GKw+P8SO>4QK3A*XwIOpFUlJgW)unEHNVB>7|Ru2=~1fmjH?I);Y;XH<1C@hHlFS^7c`xTc5*&LaqozavWhg^Sh1PLg&$dsjgnEuFu4t`N$wUOMP84L91rKb7BuxW2&*Bw@~#*v)A)W`O$LRO_f;aN2;!j#VkKaLD|zbPG4CFkRuDwK+d^7s!uJVhi_^R9R&7uKk#82TA6(_ct&-hc9U&dEU4V77WnJMDycbOjB&l)=|vFxx$r@p#3BZ;M{^YaPtOC7vkrw;=8G0wHN1ZZ;BnE!H)SBmo!si-`q2F76`K~#P7)PLigzPsSlPiCm}a@8QD@@j*GAT_h#7L6&%@-SdP-jU`QJ5Dqnw*<OP+jR!F*d{p3}lu^4(Qgr@kUAuAO)9OZNJCMWWF2{V8Tt_MQqsRfD=$)LiO9XnwUo8vcOn{aBCYY0A`y}*Gq;(C5f@06)QWWM~WF9A<|61mD|{gJ~8mjS$)C3MHn``2rBp4TJ_C^biS02J;)H?EwV_}Ib1Cs|#3lF=2zzZUZw#VuTcyWF!kI&_0&NOqg=3bpNzM;>il-C)stKqe$<iB$-jRdVcki=<4Vgy@u$$;|ksX9yxc2reknqtm%ezU&|hoOM{)XT&xgF+0OF|HZA8f-iZ`N!E*md#(5&0JsZw1NJY#p%@5z9sNYa$&n$1efMVqHeS^RwMOLjqqi+M&P;B=lR2P1PayXBqP#E&$RH@fAT;UaFp<F^1(ZzLo+(C<f}q&1M>(uqeNZdrbmypGSMR6|8cY><30|vFccdo55j)-&K6-O9XIfPF#pC~wes}2uV@AKT;tHzvoMp~%&=<wy7s_L1mseR}kFXk3bkv92S-sQdw$T%ApQwJ!cS)>{jcF~DO^A*v1p`}lQ)jbo-{ch(HN-@?N-=k~@w6tKcx;&$GhC9*7-xb#TcVgARHWqcR3Uin)Amt`1bn}$?K&;NskuJ>h5!vybE*gwT)i!F=SYlwX#j?Q9x>#htmN#5*#piB0wAj(SznXH(|OOOhd9Il3K04bm9SjyPdS&%y-j)$A)Ny8N+qZV{)?8vF_V1Gr=M9t?_Ti*S%KNTR;=bO>B4jG)nY-G?X#T~@8(k0uZ}^PV!M*A+zY;l0JC|%pRWkj^#SXFPb*ZXX9Su>B9dE~!nALoyf7C3-t<7ir4{@wR=21r7ZF$vDS{^9bSZg$qiRzD+K(c~i~xoY$rtFdr|(b-EVt@yLN<xwpA0<_7^py5q?Ly;v+E1tkct()Q$eT0K5o{R*%apxBhUS05lq=S0Jdg(8H#uwzL-DoesGdR!KNPGw1Tg3UMi{Mjf9)426aj%<0thPP>2)T@eTq2wk_kXrMlA>kXkL=EA=F4Qji;*E6puy$R`A=CR-a1ob0_AemJ<g1u?H>Cd2bD*4f`@zo>dVbLW6mgK~T~(L=4lxVKK$#hu)?6koJ&+qYUpBP~kY?XMBV#G)*ur;Ngc-##fCmzv8dB_vvO{$P|WM?7keF&{3qeZ;ohC?5-?%}(3cKxEkASKSOqz6ZuSN`Vc=1No&)x~OLz<is(Z@X=TxpUi1`S9JVu68`;@pwrWk4$pU1^_H|4pA_FZ?3oW{6L>FCC#3PQ7dHd>p0iz1tL=%CEdvDxbejUq6D2xmEhkD#yY&1x-EsJC8I&ta%3`)f{vRh^_ObJcK0cikerat<jc+{8mwUn)Ojw9uo1EJ_7~HGV(KJ_JKZ@(Z1uSl_=sc3<{<tSrq~76gF4ip!?4mN8I<U`7&FtS{??%t<^~$aGy}7++1Hlmu0R|`7H6g5P2@>1!D;12tQ?yy6EJ2KQCtQ8w<L2|kqp>@>HhypUxT(YOt0hbV1ZQu8T0DNQx{kF0p;5|a5*mrx#R~}K@w@D2coJGp3w!bx?CwiE5Z#gr_z5uN)JA|Tgc1xAf37A=W(wlYlpPzl=nkmxT4X=RBmtQygO)v*=__^8aM(%X9=PnXywKG&Pm#r7f$xy^rxUW!W8vDAVEJksETg~#gaxn-I0Bt}2Xy93$`$t4XUhb5O~hBhm6D&oH~VwxR70XXZE<m&nqn0`Ib~6mgg{mJlK*d`myZWu!*Ax{1O0e<xeu0iE`Y{=Nfw?S*14E}2ahJR&dFeD+v3bE-BN6?I9*fqOv6+0)mX|C$KIbf*1px{-UthN`hvy^_x|N8g+>y9|Js&7!5E7Ff_7k$+O-FT|946M1sJWq)3tu3mEfu8X~wb4W~=3EXZ}!G0#UjjfCzubvi?{J&W@L;RfJ9_^lx4Nuwr}SgCCPbn4x8A(aY9EH}DLpQKKQngL;iz6)kkv%X2tGHd+G`@bgIYpI)ujUc}Xb9Yd7%>9mjGJ^dmV0faE(tl!ezq?xK?CBIKh(TGvbP1%0Ub>B}8AXnamC~~@?S#N5g9f)O!PFu^2qTiTr9&uv%K=T8Ws5BoThnGp1y1aZ!5F46j!YNs$<D(K$rnxrhiz3wd3^0^EGnjk%wO`Ul(7V?Iwm4&_mwfJwv3ioA&#h`RMz)vh2oSJWf#w<C+vR3tV!YErGGA`zk28Ip2!Rofr_2OY*uyb=i+pI#YAFqJXP8f5L;*kA)P2JZ2nq0;U(B(q`(z`2A+M7Gvoh!AAis=>{xrU9#7>dr++wvIWl01ZC%{$F1LvY;Q3(iMk%K`TgDj|nVlE&&jtN|9sYr^1F@5v{+S3~8!QZ@POEPG&ftS(EZp>%Vw=(y{1hnq}xfJ?;k!1?xzqn8OmHuaS@gjtDF5a1A)e*uW4ix_rR0$aAZ!6$!k4eg3l>rS`3H@NbECX_G8k9o3uNI$NceJ+0{upNql!gtt4m5<EoDUcYa1x?jYj9ifX|g(Bj~uCfaa;*`B?#r!BRBk-R9_4J4573jkl(7#d_8h-K9?ARBJXrX=Rf|Wyy!kUMoqjIg})0(QrVA)MXorNNKBUC4n5mbw+9rqt=7n|tiO8g<y}W<y}K-V7rpd-X{=SftngKDJ7bEYyayflbNiZpANkF@%4}*p`3QfeVFY2n>+2^vB1fDA8ya43?#=p`<)@Jg&Yd&j+$;5~_QN5cocT#Y(avK}H}KQx^Mq^yn-FNd?Nx<4xw)*It>+qtI*@|ke(TouhGH)DE$bVeg1~?914PJXA_%_KAZ@M%)$1Z5j8V0Fo5>5cuZ~whLW=8ZbQm+P5Lv6)MVI5dB>;iUs#<wVt$T&KLNPO2S4j~^D@y@gs^^z3l5BS3`{*GXRjI6d_y#FW*9e-PjYbrGqr*hXpCF+-^%7odJrDC5Azl10!YxpcEpp*$oRCN5VMyX9C%$eLjY0!b!mF|@Yh{bl-yob*Gk#FrUC+F)tZqKPcskga5UYN&UsfpD;u(<@nIo1>mIoZ0sf0YVt20R6q6k+j$;X~b#1RKteV1Nps!H?S*F2mvX)FaLaO|#^hG6EK12qS_F6Wc|z;kZH&It_&g+YPNdaIQGr~e=oFn-obBY(jX+fSev$Fd^71=>UGf;CwRvQKCc-fLnuT~Yq<2Fs>XBSl23W2L;6+YB6xufJ{uzivT9Z{g0O<nS9&<FSau?zsG?(3!1cmIA$Ta;JJj$~y8Y;%v0QPYu2ja%1Pm+g_9bctaX_1BpVGzXx$(b4+D|gm;^ppEgj$LlUPCQaQ_`Og2Tp(ozQCws*h}v!K0F0@%BOFy8G828);#B9*&x+nj<nfy_Xz??s2>x1*`(O`e@&VnCq|Z?)=|!6!_?jcbl%I>CR?iZ9fIqv`1D7Y5?PMA*&3HHb3MWPcVq#^!<JP4FugT+t=Ava&gu|J63jQn31(m|nHF3GcPif_zGbSmzkO{3+ne+&GZ=%<W&iq@AC^ZAGqMd0)@GtBG3)O4u~LEj9R;qEX~2P`N}Lhl#^S_+mpafI(zO-Pq{6&*4mC>et@%f`QN8n6zx7n~$7vm{QI3z3Jid>t*wY;?cWeb1fSZo{63Qzj`lUFgOMaOz8o;FHQa866lvMmJJ#absT+P`rS_KePPnI=He=d6Q@vS#}E;#BqS`<MmAyfwma%4zkiO-SW6;-EyJ$R>{D~}AVfZ#pSv|!nHmAs%CS}{7Oz&jTvwG>GIg<)ahgrbeajf%TKY6dmAUs12bz>w?(|L7y@S6Gj#)6O2WFyZ8QB{W$;gxv-Se|A!3;5xslclmXf%+u^3tqu!$B}Nu34uZ?)itdhHArEx`+YHcmd_}c2?+}l=uCFOuEI&y`^$>!x_n;5KA;1i*b&&94KE?m9hiSrI9riD9e2Kq5m0--Hd__q8va#-W7gBB6`{W$aj5s)*NB5sSGoQOVVR_L*Q;apUJu<?H7czMvt6})SC=k$axrFTG#*Vr3pvi9YyS%0=LDpz+hG?Ajsb*d21OBxDtaLxd-O)COs}EXrC~GX$N%p%haOcf5vxVAr}^X400abah_WIgK==;Y{=B*`t8q~L>7ATv8|72W`x?()tb|Wm?h|^=GHXn7;pqN06=e=^d!gZ$MgJ%&_=th4+utg0ovfzfCVOeGv#r42t>u{QGz7pN;YWyT5!F1rTaYCTPZCCSY-r7<<%4S5RmQD1AjzvaFbAn!T%ZLE!G(6z$A(ssUBnnyfOgDL0HHG2K|Q6;V(L%%^ehG=Rbbk(sDB5<h0`Kwz`r@*s!!~WnIt-GTtjR{5O4dV7Rjc(WVBa5%Hdm;ksBRSomwn+|#!UMK4@}lo>Pv=j{s3)-SsV4CpgKlOR_cfK2FRm#;8dLeit?R`oq}c`rjuSHFIJ4}TOLw6byF2GD6`e$b;B=atH|N3TG#5JWXkhPphwobDvzbC(@B<E8#k4Sds0G<T%IS$TOC0cO>}_MDO8z`04d>%S95-`gw$AEN>WttyxWf(_kjfBUFVM<R``<9}&DgjO5rnwLPhjoytJRXYqADYW$7%0Zy1d>}wnIX(Ro6B{)JwdAMMTNp5+*&SbH2nJ!bQkA#|$VljD2Zp>kS7J(@V@Bx*^&DJ`Rnp+$qosQ4LwtLg-#lfW1M>GR4okj|!Yn(zH!Zo%TpN4LQ9u&{OLj=apQl5Rh(ikOYO7{7YCN;~F#%7aMR+!%e;6dIK3u`!_W_vCCV-@@8K7tG5oEeXDU93CH`4ktu?sIPq{hpXUZxcBX+D27grMYsKO~uL8ia4E_^A(h*N%}ugQTQsMv&6U5UWt)PHV&TaT+CON&>Y`cK);GCM3JqNzx7kmarsXa+%tya@A~-7{Tjs%5Qc*^!#8Z6DwOF@cMkk`&~L1T5xfgMGy+dvIhC5&@wqNVMIS?dU8+B_)g+NLt7F1J(cn!o1fsvp4}!X<8sqG?sH8qGOZf%>Yr&I=zktst#Y+)<JGBD|I1$cVY!Rv7F*Xv^iwyqTHlNu82viBb7diN2C(t<LTZMXA3BvM1uvho4}~V@6<dINH5nklT~kF}Fd?`93;ZK)na^=5Suw}%#a#YE5}MMIo-(2M%y?4-^f3<oTsRt;T^;Kcl72;6Wb^cSvRZ{WK_T&uGrs0bfc(ocY;2NEl(HtBj^pN^A?%FmmrAzKksxix%cvg@-70znG*Zha9a(aW8<pUYKbtfI1rQx+al%vnn$V<fygRh_*UbugNeB)@lESa~&EVeGJg-Ep;cSBcEUm3AHZMcx?(X#>fwlGXuNw~PY@cL6r1`Rrm^3K_rLh_a67YD1HaHX)=DpnjMFeh#N%RV-Vhzy}0PH4cpN|ctO>4=O;IJ9GFgCn|izUu-j}xspR3wiRqd>%g+Ttb7cWgKB<1(Xy#{OD|2&>-GKlM5!)wZ}4pKkf&HS3KNqo9O}Pl+@AKq!AhL3|;}UG|zvv#+}%2QrKyg+On`P`v!Bk=oc+Y)tR{^i_g|j4&nd6eZN);K}&R;s=M`$UC$67NTjyWmQ7U1bJN1NU1<mQ9()N0)1iZuGE?WBdJ8tDoP7aaU)rW8pH!)kZjOh^NE?m?INO38kkxg?onxf*d2T#MBW1^DW@=ot6gO|rKf2(KnXh)`wb3}TGS4P8+9A(5y&QuvYdzkt57%zo?e9udHA+d4k{gx8#BUzvy9i;7W9HVT@J~9;25}ykhDj=Mw#N2Qf{Y6u2U}DMzI3Muw_PSpsblKMqMaQBo*l(5FrQ+g1>^uN8XL1ymu7tx^-u*Vg@{N)VwV_IX2%=6Ko$`dnJQRmE=YBE=gAn#cNA4%d=On+b_X#r<zNcv5kho;A9A>-Qh6EZ>VnopLoJ@m<A$~#}wt{{vk;7Y><2WM49oJ{$UamQ_w3^_zh=i>dj|E)DfhBo{!=@*P(Ca`W3`TyNBrQ%UT;GksItWU|7LN30YlCq^cuJ?Dbg*dbP-yA%%|j#E*G?jG8sO(--XRKzT&W97JD<QG3BGYplzRz#g<fw%9tJcn{nw;X6vS`eaD!7mEX}?~Fk!kV+1g%w(16$OTmEyr!sil!+%4`w!+y$PiJ`KOoj_Z9q`7LeE=GDJ9krQGj&~L#lJP5C&9jCM5KU26gmp=;R_fG|ocTYdwiM15W_*-m;b8A-eYT5FOw{a`(Yf@2a>tyEe-<MrVi|S|he9!{15b!_RPso2H9tfyuEUfM@Bc42Yhtl#hkqD>$IXB~0)aGDCFXL><J|ReJM=qD_T4b`tmGiF!kTI6#SC84Z#_=$u;cE14gD(WfLnW}!KYHAbZSV@E;Oi*P*-z9SDj-y)^m5mY;4!A<fG7{1&X@2uvlP>{J24O*U>co#?}mxA?il|1>>_*d_!<;me%fp@!^H@g(1VI;<Q+IWsb2X-GLU)C;A4M&Qh4p;%kp9CxLCj>75PXb97N4RoUOk!?^yJKxDstdbV<ixP)_LuWJy6w*?X09DbEuS4AQJ%MHmp;fiHX-Ot23OG9rTOl^QieK;pzv$vb9@C`emf2-zS35oIah?BX5&KVvx@mRm$Rm_?J2^kVdGXr+HjCJhA#3mCf5wO!78BwmKayZDRVlTixHTfQDMnC)2ntdCxuJ>FEcl#aP|$!+JhB%&bKaLj+wc!7_B3Dh+F$s`m0#n1325@68L=xAtQ*0j4+e~&#mb~QeUJnRg~eBmCOLs!3%pw+VtvBuMC)%W^1d#%JyzrPpJInu&AF!e14VRl!v~QMW8;-iYciXqbczz21<@x{UEChJc7nrI#hLU?-%<_mQu=)j_7K7ZhVbtuJ@GiQz7m;MA8NtFPw<y2P7_Vh|OdiC^5H_jFjAF(iH7EHQRT`i48J|(TCRcasQ%JMmV#!yYQ(e=7=UW!SAU{C??dumV8h=JxouA5QK!Iikzd6SwZd07p@w0?N8<yI8^zL4VqWxVz*V22+p>I{w91h!#uY{hDXu+9f`gfy;)~D*9PgN8+{-Zz@1Pll%0MnV<e<wJy_vUjj-)<ek7P&s6au$4MocxgMGu?)N6;}D(eTRM$XuBi|y`LvHaavfmC8Mvd=NA2>nU(axw68$JmS4CcrwqfXhsZsSPVq4=+q?p#;J)TEs&`us><{2j~_dcK01`WffXf7SxD(&;#u0{@0u}ZqK0It0rEBN_UTyRpN|t_H}>}y0M9-&p@zxY|ge+Y)3`}?-fGK=CaaG%|PX~u;z1Vt*%>-K!Ib695m3T#%1aFK~l)=+h~=N!$ziy-tbajz_UPhl-ksK;^B0l(st<xSw255DSu3{u;3)Zk&77Ug|geX2l}S#Ugk!qCn27emzMP=v;(IR<qM}*0rfQR#e_y1K}qX2LfesxFXL|iaWjHqGV;$HI&pJgs{6h?aP54a$5WMG;D@BchdaT{?eH51W*8{ws*yI*$H0>FtTd)Ld5SIhjh$vPkjX+Mt#}XuaZ{YagLIr-IlPuS4srp7lHZ`Nf0_UEr1}%uOf|Kzx*^6*7-T%ord;8_lEXo}&B&IVX^arO0-5~uB+DsE+GxB+eL<-rS%G@*Sn8K&q)XBOImyPmnlY6iAIbBNU>a^Yp@KMQX&pdXJZ(;c%0`hP@vbD2YPJ<iY`=@kHFk=`c9R}pep}T9{x6%f6o7CrFu;%m6RMpVk+|tc*lwus+)8e=^6CVc9mD<T+8i8@C3jVX)l&#>&AfN;8HD6Qna)y`jk}m9RE(b^Ieam%P(#;;cCPTF$34y=J@;2(KubZ(wy*jm$v<@#3r2h-X#!9IQ7xCJY#eT=uDa_s-x`o4*l-5zf@+G^EH*)7{6-HL%o*~(Mq3n|)UU(f73_wm0_`FnpcE{%C~g8kIhDP7JRj8Bs+YuJqJk?;(398@v>4`i$xiG7DH}mt_14TGvN>u(Wv+O`m``?GNMsnX0HX5bIh5qJhP{%;D*XO`@4*ktJfaWN3HthFQWeZy3a&Y+NdRWYlg`zaeE#T_R_^tOMZ;wd&O}B7#1ih}&R!V7d=$IMr;K)Frx+$C>)7~AL3*V_ln*=m!u{+6$-Sm7Ufdj3Gj4~13N?s1R<lQV<*QIJMnO&}Y5xBt(`4W*G$L>q9l7e_YWVyza1UAAkXOb+DAb%wHEy?hCvY`HBNCiA2pc2QWP_{|l6@K$kQkY%hF&>GE$)uv3?1>;obyNg*VUAajB#L1w@zUFZH=vL6<`bNrzOS6>U6oR*%{imSs1zK=B=f=Y~*fppqX)+1_MprkuX=F$-dsw#HcM79?%zBMZVuJL@k5(LREf?29}tYyJf7Lv#EB9&Q`KtUH^swR>{cj^<1eh@glcA+DXW~IP&w4ccO@qYXu>s4u_l^YB$KMK!|&OM04bmFCqiqx7@x!V+bv1C81uICi0eZJM=1WUO&*re8DPHC?zbe>cuq!WbT7Tszw2DbzFBxDYL>AfF|TAp=#tHd1P;{+DQa1@oa$^@-YUWgrizK4Q$Kzam>^ZTZ6#YDM(h5OLTwN+FXducTh~_EHB%lW-pF)?pW=!s%lDRIy_Z(9eMRwrGIRss|6yIZoD-;OEw3*YFCTf$;w=gN|Bb3%Wye7Op$^K)p<g6+X?@Ux!JmC)Wcmp$IToFtgW5!D{w=RQZ|97cwMp`H~F@)_Me_r9qGNteZ;^~uoSg$Y*_ZyFja>0&sHnYW``cba7mWXfl06l{>%j#Ej|@Sc0|*IUA)Pksqj}UnYmV0z{-+U<R!Lbf)?Vw-&I;shraA%3JYL4+=|#%BX8f=Jv=QHLw)gM2i_fs3aE|^`>#tgi_B4=P0dXcmIBO($o@}7AY_o1i=cr^nC@{l!-T~Z0wG33uhZGBZ3OXtMG-oy$YNlbX6WiuhBNK8za|1<&tGqyFpiqUM~k|wjVzDrFd@c5J*CHX38}f#->IGh?Oj_fp%FS4S0gQbToh~`stKB9oWB>)pgkR_2BzVpFdb!3`)0yW$8L_eb6@LR8Cu<L=YIvxB0K!*<^tw_n9_x}-?pk_C*Hm}8SIaVfmhC1L$5k#IH4QsYzD(Q;oPI?3nEI($2$`B1qL3@xXo7QgN?g?C1fQA^sEuhdqcv6!YqFff|TwjlIjyrR3?*KYrl}#xgqz>=!#rZ6PSA1a0JafFmfxvtAk!<fSCr9)_1@_bHl;Z!d3ZR>zj;9Em`cvR4*pI*p}(kRWj<@L6K?)$8MSdZc9pf2`_+zSi=YkNmTBTQ!TzywIy%~)~I8dB$N7GewmP8iei7AtmsW9F5Bun>?BDws!0$$!(F}$Bm!mVR@R2Hc*yD?PKm=tGIL#(z?u(ErPErO-f+8GQD8Lo8>?k6yUXk`aUCZS)NGDSxW&9(?i~Ub4_Ax>?)q;ytYu`&;uWwY{l*Z{X8UmgXl^v;`2p-42WixKflDv4GO1fDFt#+(wUHgmJ4r(W{cR!Z>i5QqLyA#Npp!6~^Q?|)q0&KdEyrp-fL>TOOd~<ldMJpxM0&?-B&^lGn97^u7!@F?Ic=3WHa~L0fQ6DV{`6N@4vPV}=AxFpRR@65FdW?GmYV9UljSvZ4Tprxyww#R2WrZEeH}-a-(}^<>(&#*5wG)W1(UE2Tui?|55}}mJZxe0t#`Ut%QPb^h!YjL{D62PPhEQ=IWLV%^Bx5Nt-y6&4YUX;(E+nSHBb3wqig@sgVSZsJgnG5;63KEu5t+PiH0OwCj3k5)=PhCNXCUNV?dPtTRufgUru5}!&9B@jpxQzmW6Rx$#S-?v)x8^i^>Wp!7M|FoZ?Ye+-eRyj-x9EG!Ug5B&ZNo#byr8J1mTm5gOqf&;9^HAYX6;Q{Vxz5Spu%Q--WCIKTC(WV9pcDSKp`td(w_<svSLbB~<N7zF#}w<FZXBpAJ|{8DOY5ox3ON{gmivfa(yX4q=7r))p!=;dU}zbPlIc#hA0!$DARmX;<a819JSq$;5y%twEAA71f7yd@GrNGKZK7JWmLlT}}^?Oye3)KP<^fjFQQ;%ZC_(c6<ut;XM&q1hU~WQIBlAuz~2BozG~>OP%ZZANo@ECazC^MK}{;=i)H^bbY4QW^}~Tok9t8Ql>3dz*_;w*vxwj0t+4ZvJ}SSP$A@JP|!lAK}izzYL|{fNFSdRusNNW>vI3BI-T+Gl~-?F6p`W$01+O!9sw>YYvMg59Xc$a4nUr75x*DI6Kn}Y7j;)tgb<32KaD3d;<j?!zQd8Wccri`oxskJULDR*kuuTR2oHFZ9SEnNX6WvAWFC2R**K&$M5!ZAw>b%5{P^7F70o}(x}-j(UCO<T^(^q48ms7=*R|>-ZX)+*Vv7<O6^N**&D~}%v0nxt6>-0uYCia%z+rle)#^o-V(?6N>CLBK6aQ3VbrAY>}Tc_^Y5^Zb1<xwU|vev6mGkz83B~J1tMNc^px?9iz>O5CfknP%BVmVZ)WsvTZtdI2`knbLzG*n(6C*A-Wh2yjBKh^Q3-N=94kVw;VqD|<bxv9p;&yai88NuNd(A~-$8Pb<HjVwgz}53ki_t5B;a`kw8}mf<4t`_ksAsspxOv5GA_ivg$SGm9GAcO=I0+_iu*&!gl2sLFIKZqBD^S5xvL5jL14=o0}?NQvlQeNR9i`lcR&M~A4e`(r%p3o_AM{aXFFB1vHL`~f|q%W8kq%?no^iq+|NoOYeFi0GL(BI+6b{R|G%qVnFAQA)vj41zFKUBD9Vhu@ZVA@G>5Fh$V+sB-@{$n1L!T<%<ice(o_G;>BVE={vy^YC-E|2AL7p1lcp)^J8{BLnq5v?F)5wHorBgPkseGr9|!;S!`JX2fH{vTV8a03X(Oa9tnaMdHJ7~D(M&>S2Z=4N2Hm3@sPbY|=e>Kh=L#F0X0wl-uv4hZMcU9s-26$I^go%^-8X}wN4OYYS@1X3WpjF)Aah%?EmidS)ObwW2|YAB-6A_2dnjahzdC<_DGZcf7(eLvziCo*12b`9jlWnHJhJ2(sbNEauUrSEl3w9KfV0Y&5!}^BHD%7lM>mIl6nzi$hTR4!nijM%6J4}(k6KT1Xsu<Uxb=zaRRUE2tdvD)JZT|brSX^yck++^bOq+3j;F$Jk2ev|vz1Y2ub)$EweePi7-{sxHz$^hX6O-WFs`5JYWjnJX&lHJ09#L8C21>#L0-7r;Mq2XZ<&BQaU(&M#ou_@<dIF~$ThoKl*%bnG*#ZdXRBLvbdz?7&+2xFpCPG$OfsQ-uUUc1eqOV7INr83g)E~{7zjQoe~LT|_`}s(Tq?>EBh{Ip0%B%?;B^z35XtH;?KBA=8NFD8a6I4u&l6O}^pa&@xexj|B+#KbQfk9Oa1kHkVeOP7umj)}KuBPID^jaH!K*Pz-OR)AnfMl9$J%=Ee+wEb`9Wezw(^n_zEYY7JI@2Hi7H(mbL`xMO(NAY@B+>_>U)R5!(z7nA`odvCKIS~)&g5So0ue1PpYiwZQ>c;%H<O%@DnK9vZEEC=<?|vh`>fDSo`U?V;La`j=`OSYIPvEkOFd|68|=x+Ee>09nhw=sl4_4!PWQ=1UjE*M2lUp)(^OGxlImFy0Q|9ENe=1qN7{&6AMWhvRN|e@p1RCiODoV+X7yqW(=XgPepGher4sDo^F1M8Bzf<$@n!~yx3*k7AsgoDWJig+I^dH*=|Ozaiu2zfJq<)uN{IVQVGj*nH`i4x3>xqii($->Us(4Nse?K&>t>aZR-$#SunF_kAoXtZ*6Pnt5$PiBd09a!r+pjHZiu#3Kr#_A4afCK0eew+mjY2LC=oFATL10ic;fY@;W>sWs2;1nFxoHV@5`X`n(6h7<3aPSKaoepP$WgG}G7!q9g^u$xSBqB7#19Rr|C_nd4joQVqrp&NEg}oAm--Nuj@eODMT~jr#1t<Ie(DfrX8i5sQ^-{b&mKsN19-nX|hvK*|iJO+W5R#Gl71Qhv_?ja9f?#`;dNYv5Te^BW0+q*pjhg!8*}K?`5*-*q~8RdmAE;+HB&6ra6Ygm~<X`4G)}ug4}aa4SfB$p=hG0>=4Lyz!+c_Yz@zi4-Easq0OK0m7T%0F9g)*^fbDD~11m%H4l4L`=HHjl<eoK!Ohc{!FL~5kxfc%+Yg7i~#90updqlgeygCHy^O778}^c5K)V4bU^!X#>K79>{dlo;_HX^4bXqHz<@Eb014sD{uHi+iDZqmoV)Z@Q{M<Hte^zfO~4MW+CCG;<EAMjxE&_jP;U45x&iMZ@*n4XwsmuN<iH*xoG>?Wtube0!LfHoTw`i%Rf!u3fvs4>@5(vikz+Z~5C+DHcSyUzSnYONAs_(>S>lp`9`VNOhNm%Bs5=6mgP<*%viXuiP2}(yDCT)txV$dgf<bLGa?|cs*CULd(fcS@Q63rZSgNEzpKE$H$r?DnQzRNVsWq_g3P{PJ-?w#`E_507$2Q3m-N_R91j~XhHz_YiLV;Tf$$k(W7%j(3X;^|AtJ3)0F49^ZWwGGE&Di9wxXLL!H6WU(-bz5}LUH$$qXvxz=8s5)z%pxEgZ`_l4|MxgZ*n>WU<pJpJM{bdT*c<05OgpCG`g{4;<O^Iz|Qi>8sZwF<j%bDsZLwlAdGa27B?6a=pPx;Pm^awg#C2K9XO0vBw=8|LC|Kc5rb80!JVkOhe%R_<mgB**Zat8*CW7?RNwT8E0PdYV)@X?U{^}5ysF@s>;m)Om^(%&{z@UB(Y#N%Q2ZO0cC{6M+oUWQtRUcLv=EJBXSWvm!=ls<uI;n&&F15H;_>%vaDac-m5<n&c)z)(k>ZqXCgpg-lQR_O4%BB;B$HD8G$WeWhtxNyEL~#bE70$pQPST~IF7XpxPvb3VsxAsLqn(D#16YkKS;TlZ+J!IDguuxGtp|=$@r{1Z8?Lo2c^oO4dmWMq;2J@+#zOm&*JvC7lGXt<-{PkV0w(LI*1djv~{NJG%OA=Y86U)K&|7W)#MKu(-S{YcT*Ea2IYx^20i5$9aMa2$1>~%)jr!hZIi`g%Y^m|?!G0~E$|&ceq4*o&ClvBcK*v?!h4r6gI0cA%Y5tnFdgnoK(*o+^`ZAXTPwT&?Ez&TD!!4B@Ow`or!tBJZRmt^L>;t<1WJXE*JZYo4qx75lxrvVKoxiAQiF^<juEiV_g%`2n-RE-GJJ0Euh=tBCNZLv03#%PTuK&JK$+hh3;qI@OmDCnX)Hlz(bQ6MRuKNW-QSYTfbeHf)MkQM$+BUN5^O<hR-Gx~i(NGyu=)Ed-})-gUe2CMB5JPdT6jD&2-bCq##as9pwYR`Nuu4_?|&ZZTio?4ni5Dn#rh1<8FqC!5+8{=NZmh<B9<6-j|Nt#bdBXQQSuy{>;i4odJm~+nZAMsDu#T=wCQM&WFp5nDMdz@w6L5({y8i_uQ!yIidbOu6-?vqZa~Z$#uDZsVP?-i$|z(cki-{q5Sn~AsWMqL*JBW{C~Rss-v%R~usoG<<W)^ttZxGVLH%T)8c>?D!L{Cu^>c~l!#AO{JJ(BA17<e8p>IzN4}K-=;$k?+;S1pA?Zr~IIJd1UC4(_>3k;XK`~8M?L&8MzkR{_RpeQJ}^^$lSx(?G4pN1Apaq3HXGVMo#tHjZa^crVTlip$A$@Xv{X~)pY<^h7S)K{awI6st$qP`ir5pa+d2QGwdlMKR~HI_NBSuXfrW>?^{3+9Z$SB<ADg1VKtP;O&Ghg7%=;!Y>TGMP^2L8_TX(3nf%T}YVe_&JhKG>DA!TMNwZYO|d)H?C4Kbv*zNCc9)qNpRvp8ZRB_$=((zIHBP!qEh4mUN{KbVD6&Y2kn~4ln7=D<yE3QsAw?lV)dU3`DTBZv;Zx>uhrcFVTd{&8dg;hx%cv(Jb*Z+^Bbf+YC({;GZvxeLereJts>0lFgp;h!&Mms+iIfFRrfaK*7>&VlU1Glt`}(kr6n4#%#lXe@`fZ-BSUhO{D|%ByNUgQ8;>>9Jj4Mw7(zq-HH9ru>!CXhHbTqBWU)ys{CIN=sHlXxY{qub-D6N2o}LY{rj#pYetZT8VPCEf2nYw-yq~V+%HRO5BvMvZ>DD0>!$_fFiZ7Egz1stctppFpX@~ig-M_Yk@X5=|2Egt>Xi+B<IN4&Ji2a(2&{lE`HTrpd;796z@I?YB*fbIi@1Zk`aJ_@&+0-@;+R;M<w%l{zy}9DBa&m?Dt>2VzO`-zg{b3=o9I%(7NiLXFw1Dfbeqkoc`;+NFy2=#T7D7*`tm0+`+}KYNZAkGny`ole<)6HBEtFxcm1so_)w5NMC!-!AkNgF|jJWgdVr)OReJG#AVcjr65O2wt_7tK}A`S5>(kk-=v4!bM#)QmBrs*H9*7qeTJb^pAkE4rZi({lTuCl+vQlVnUJE$)0yHDTZZ*6=NlUy*?f*U*9zH*zyS#54~iNF!F^>!kELi2lB-H0PPB@k^APHc@Vsz+Ehv#S$R%TdxlVC29mVhsljL|C8@-T^6LhzV!O@`WKV$r_2O&xe-$g@JWh9u)l<I~$`E0e1F)*k_;Q4`O=N0;tQ#MVY*3%zH)`vK8hgRUf?CAl~R~PDCq3u1e*P-7MnsAvh@t#e6zj2xMptKLt=@`IP!8OASI=Ce}!J1)=QN=s<J9HoX<;e%Z9O3fKTMWK@fM;Lh!T`G0n*uL5;k?o61KQJmU+4R>{)r4%n8-oySPtawa`DO`y@Ij#^yiKFpsQ3*Q|VkVr0TrRa+--j-qh+a64({>go!T&x?3IWdmgC?XU#<B^hlGik%zyRit+Y>rdi{nk-$88K{QP88LabQ;34fVoy5L4OMEUM^`G01jW&r3*@(mvI1{aO_5x3Dz`SqN<#Wtm%1WL!87Lr5ie<1F?ZTY><zZw^x>4daks!i+Mr>4*oo!V6W^jG{>_mJh<ciWV;58|?`Sj#3t%Qg5;$zorCsYKl-EG33#;H^_o$3GwF-JR|{wd08w#_)r&j#Ke1GhdXW4Mu!B+p2m;^2~A9nV?vs$wvh)cM35gUzQz^vVI-VLj~^6Kj_&#tTEbP7n{fYsi|RG9DU=^;HgU$N3gzMF%xbkvM0xIvSwiDooDma5nx+65$(QQSOIkJRZUdrNe!iUFi)&S#bBs*Xr&3WWJrJ3Z^SL~xeWy>eiIWDo%j^AG2L*(J-eE`)jdvJ@fL((3M+r=GD-IBOzucv<q?Ll@ttp2W;09eapZOw`XmuDzhCQqKQX^Xb*V0-fEeY;t#)(P0>X6*0q#ZVAy=C_~yHwbMm|6Apaq24J&vrWN!l(~RbRp3{N7|B0(As){IA&!|{YFVC6N=AK`e3JQiWYg)z8r26_g=_K<b_yX-5HApa6RFUR+5hFe0utHoI(JM#ynO~_#Vzqu^5)dT~+nq>rqMl>zq=bWG(f7Ujkcv*<Q4*XPV2brP_E$DD*w(4d|QAYSfRu^OBF%)-p9W+a#HF@<UB0kRF1zyJl~RMZK^Ez|Gr!Sy;Spp=GlRHkEr6<K^>zt0Pi*Na=a#5Vh>?L?Tu}&UMbdGxf;CJ^^JYu>&?K|6E=!O3*Q-H0;w>P<S=+cZRtN#?2Coluy*LgdtX0ZN$5L=TWQ(6EP8<y2cM<z{R+$A)g1^DJuWaABc05&`;hO9M*}U*L~I9^y->A`#ml~1t+e^ac6JfdcDiKU~1gXSUV`=8=)W(@~MggqufD$M|#iAenP?8Tc>|4gyos9N1zZ~e7&g88+-g?h0_%_wBu+X0ObU8XM&unYt}arXrGs2`^Icgv>4oGM*!-P+GE9^|JRVrb-ez>Z`VY|Ve7H5@RcwmqioNg&F8SFq%`heqz?b4y;Aa+&q1yeoQJike!By8h*v>2$xsya6}${qF&m4Yghm}!so~Ywy`m2w_yE0Obbn%JkA)jF)uT=5Fri#ia}()maNhtlckSs|RXnvv-_W%mcw|o#fb{_~{JXz-nnC1?1ELVrpges2)Vw>O%%14lb~jn#9YDc(L{ZprC+18qpy7YewnU4s2lfZOVelv>t4CDNZ!3Vf*ZjK~4tGYnj<HpeKn#0D9C!*;X=FL~gyDcD6+PS|G$+!;O?-Q~J6i_Cl>V@Nffx&bfvP(0dc+#6q#oj&>TbOz$S1VSvUH#9@(}18YvL3l2Y9-gU}C@4W@KhRWL^YY01R}=7ad>jOmmuQIYQZH<hE*Vz5<9@OrNmAP-uF1PkXNQ8a^#NWQ~2UTl=O5Tlqmy)4Q3yFbBsw0vNFlte^Ue6!Vo+(BvXQF(>x9>@Ut?Rfi~Ph4m-v`V53-?HFP9)95GAIc28ymyk%y#sIO7X^Nx>BUyy^Cc&=R15nXtI6>*PX+NA$r3ps6YIj_@Gjh<gGK=2d8oGR}msrtrlwVopCiVZ#e!y-HNg$`<Kd}GxeE-k&U^tkBUJnlKMp2|8QkB8lNZcwru}rQoUW_ntC&rsDYF+M%mQup~KV}$s4y-cS7!x{PiETzvUQN7h9s}=692Ca9A{!8jcSh%smk1Ar@tTzZi0NMvW`E71G$lUmQ^Krq03=4`Uld*q<h~OHY0di-UfNBy<0Sq|BH)y7%~B$@?71m&BjC1ZV;;aaGeCz(rq7S~In1YK3h=%M6H^6Sz>ju6D!$87->q~Tx0P$4ntC7NSV0~WMDT?b>6TM7<6z~oGqw5}PJn}KFG%dWQj(F6&&$YvVV14Ps`1UT$;lTE&9ks!qg3p^7iDqlkdk|t%~rXjA14*7yL??Hd$E&0j){oCk~$<fc75X_0nNw{2Q_Xah;#*5O=42vQ*x+OwQvM^(YE=Odjzfe<LD{*%8hyH!z78W8tGt>iof8>Q9^MvA?z}$cWXSGA$j!bG5OX-bfZFS(B%=1F4tL2bc@<J9iXP3s{`3)Q*oam7^9f;Ha0=e;&g5!U)v1eoF*cF9R+<}n^2YOQcjdgmk2A)5!~WI0c0Xz1{PqJ$DAt3)?1p1SP?cwGr(X5TTQwsPa=wY`ha61h+8s!bI(?07p*r7)`-r&dKacZZ95NZ(XW=g!tr+?u-9DQ4x&p_g2TO~N!npN!5Lv?tR~7MHGK|I=%*P9M|XEreuv#>lkv(FCY}>jqk)tn0s5xP19v^>wO-0e)Uvztu&}xB2O^xuJhzUaqN)H+OXQofMpHW!{7!O12!z^x)3N=cp=!XSKOIT}A<a{~%9n*I1pql%%c<6SSL0GD999-)Ddcs{cOaz`7t%Y;B$krV_8HICdAIYebRM%;rMZ#w<|Nf$SP|ORb+E0RdAe#fhEW{lTe)(%{rjWKVLNtC(v@P(UZaXtyc`wX3fL-<e^RZRk=s$+1ULYydrO$TqWu;nO%lO@>`7j{*v8GNCK$drw>f5emEw}qI;K09O)z7q;c5U?_pVc{;vbjvaIVv!1!4Q=(6MCm#Rqj_;y_ULDiWpp{*3vqG5&_Wse5%Ywgxz}6`OrNlanrJ4ck_Z8ufHU&Dx4$9eShm$hA~DJczNI*24FPGWWzvsizxF^0Tmxz#?R-o%yWe=@k-9v2WWSu<-r1XcmF5JJom9>*lsglM;Cg2j%^-vi}KAIDdbUy}qj43-+RP6m>z+NBZ~I@}dJjnZM;%()dQJe{=lG2~SgX*<Zm1-X9;lY8!W6tn)=HB>BbhM`|&=sRV+O%T$t`gBy{|R93F|qwuDUL91py*oKIHBFt~VkI)=*Qv6O|Lxmfr@bcc&fZ!_&xg^6vZn$*Hu9wgB$xztFUo=)S)`r260?Oh2Y>>NpFdMi`EUN9_43HL8xN86JJ})I9-MSaz*we1W8YEchARcupFbmXIVS=rQWCywd^3>D->?`~>m%tgnJWlK4$47y@5bsVnjm_;UM)Hzd^FE(q{@fvOZ%jYA`BYW|DznZDBRV)90Hi|nJEWO{!qTEF#>zGf1wePEj)SuXhfo20P|{&^jTJJ{2x)p=jWac#JHJgRP;8&j$L(TdFh~_5GbN&%yd}JcxG{K(fl@K}y;3-8L8dFXJdB1p-=H<=1z<6IxNn(wy<jk?)C&8zNdx*&e&Kd`pknBIuwI7CW2Wf=p4eB|@Vyc{(W@bIA4y9NG}v`wTPQ|Yl%w*FEXA9?TVn2zk^AwXloW1dFT?4othF)bkx?m#_@egka9v?`uBI69r(+i>1wHZTs7h>qF?=1u#K|GeL_*RibG0ChC=DmX<?b{pOPnzfQ-A!F^nNO2q|^K7r;iac#16iEfE~AdDErriP35&(+9pmITPC;nP@S>z6M>jkl=b?B__R_v`uZc48A{48xbK@*pIrYPhnc6}6Gf&@Ze&#^ESt+O)Woo{nM$0V9-9i44S)9P0GXn?s;;XFLCAmNvsq!%hu+5}zrx5J)M2+8#oy-1AK#%^&bko(<L<;zEiV7Mm0)b>Zydf@-A0)Fm}6s^)VL?QFh|GS55m?b^(Dszs&W2pW+&koCvWD;l)7|c2$ksP^c_r!%1Zg-K`#4+!r?dSe-R>8o%VA?v2%>Oa%p~7!9^LaAFC;KpafK1MCEARMdnTg&ZFDY2q1u_%82=jxTx`?^ER||qaZBr367ynP8xtNjF<c$J_sFk{$)-`i4N~l?=J`yF4usjnKL>m(y0@aFyO@#=mTUpCm0auh>W^e*m+PC1jCD&gVU$W6=~mVWDo*p$R%822K(RqqrsRXO2n|?c9ON@n@c7MdD(lytxf&Sa|H!3U*glnc^t^QK_-6CNjuEmyHsF}vOyFXYizSQDToL;R<Mh1(yI4dKmlWKbTuK4Yd#$8YNE$`y7+GOx*lbv`7w7{@q#o0RV&qgEp5kAFfbt4rxjx@zCbQ(P{HW&GK;&RhV$vxr1((1VMl;}3F%hSeh?OCpHn8>)k(G_pFMQguGAn51H2`AiKskYKvE5-Mzwp`>eLFA9%o}KnEnE^k4b#WodgA`k8RY{SW5^Gs?b;(bWddp4-%4d<%8t$D+9?s)LMZsr-e9kXZWOwi(uY1e}fu8Y4Y-NfR~=Y%%VcRru*BgkSm9~$sENa?$TgB`;2KafFM-R7Aq^+T!V5e;ZF_NPex*7ZR0ha*IK3uTXU4?VAc2+vHvZa4N$|6jy_<0Wvam{EjUGjaDhZoPBevVDn!C~I14Ui8aG6<3Q0cJQ^SRroMOMe<gpj3pRAxDnV|;=BY!I^9XT`FJg)|bjR5Zu1&Or)Jd4{Ug?OjRlw*34U`@eiA#;0&3&7SSZXzA=*(9pdTxnVOn<XY(!;I-MG$nPwLARb%V`*8w_kyD(4zL0Sj*3uCF6go#we#R8yGVm;ISCF-f=@(LSehMxm@ZYSqiT;rKFHm&2WHFhN_EGCuW86^xiR1z+_X<(J?_IWl$o91+yQ2Tp4(PI9dkC_fLb6g&k5Zn`UOZBfepCs=TR(GGRP04qYSjv0Hrl@4_F?vQQ8&9Ab!uSNpn@cju$nOMw=fV99M!7o_6e#%;GdMwj<lw;eY?FD%!)B5`6VuTGJ)xA&A=P6U@Nn7KXl?vqk|&BByH#s>y(8m4M%k0mo7#yUxRl*CG8-D}Mc0PsuSuA60S4H7J{D90mdWSH~u-npCp_$a=gTDV^2;kXXI&u;R|KBJWR#i)V1T%|*3SzYQO*exQE?FQqa}ObT_YNm+XVr_h^P@0z*qU3VP6xSG~JP{rt0`s@jM;6~U9jEFqA(xLp;anhpaLR1(_!j&^Ra}vN*n)MK2#Ekl$qNX>aM?^>@&7x>FEY^bWEi=LBVhGhAqD#a+XoE7iFIK7cADP}C^a30taCdTY!a2EmV76NtHb|qu2Jnl&XyA`1-+cR)BExTPeWrDu8kyt>;7+zXs=2sIKcmzag)^o~G>d;X2`fE6Bas?8C=a66k1^kugt*b+hcPesqkN@rUjKMb>WgG!9Wf8+MD0;Vcc|9aZiAC)wEKaCVdI}k_WH0jfAN3f>PR$Pq+bQ8RJ4D0>P=ScJJgE2^J~R=HBf=2m2g=d0Few@6eekQZPrV9nPbU*DFHq|i9?r15%R7yBrf#=W>Q323M2q<m?>uRE4+2?#|Z|U8#2U`<z%C_Tk|QovC5f3MO^w3ldaQYe$t-|)(TUgwlYMDSSoO1#uwYZH+1jc_YT^()H`F<db)@@J~ik~OAv3f-9seNpK@-LoBe$6p7}mZNGtY)o4oYySJq&FH6ye-tEy;itkGp~6K@>$3I3U$S`)dQa;!c`B}i6l0Fh(9j00pKNL)J*3HFY|wY_0?npZrruHGjcLEvIzayh?2cD|we3dk@JDlU>cRzA5-;zQZk6aFK!<B9muMUa3;7GjDP8@QGer~p!;z=b*V&&0Jbq>PFz2s<5MSw&t2#<f{d<Vk`C#wfOoCQ1@((|ddbhGkY&8bpHiT!89T9N8gS21pe8$K4@enWn3-f!rSHjy*wHop!enIOiS4T;Xzp3*2}f$4dsxg~0rb%;1_Yv4v+ZA5=G+>9R)>|1A_A&@awlyG9NlZn}R9>FX8!EgUIR$E%@89l)(&^L~dpMBP{k!XuETM7qq75Sb9f1X;BN+JI+4%VJ^yu+!tc6a_KCb;sZ9;0=wl-Wr@39j_0#p%EjcmD&hBCQ4e4mt7bz@1w}yQmm%kJRp_}VajXpKt!@X+2nZ39HZGVfZR+-l;C0es|c|@IEU?9CUa;PLtS58N&e`eiDF{(3j4<Xx5BCo>*ixMoDoG_yYi+euYt2Qt<^!JVa)fx^mUgj8;F%Hzuh-hn7ySzUJ?YfY-<CnFMybYG;f5E|7z}XBwiZLz{YUb+4N~;x&%PE-MPypyqYb+yZH^q$xB-02V~Q|8jiJ2xa0NwZ_G2hvgu+zYGp(Hre$TZ1M|Z!L%q+uqtN~EVP1hcxM9u_cprE}<QyE6sPYSj0W$h}kM#hHv6H#o!d7}9Fn;Cb-1isAC)PNCQogTh<8Xdf96hJ#a@#^^Yk*c_I|8M}ndVlTmh;#2R?YqtNgwk%sN~ac`0qQa=3uorN=xr4DnMRQSdF}fz;ozSL`BL!5_r>-HS$I^2H@qv_FEBzUpidJsk08Nl)q$`tt1b%ayS{L%Q(U4<r?lU{os_|&V;JcSX_=`lvkCjv)P+WZ&f4%Cw2~y*BHlu&nq4jF^vYinr0xJA_87hkODEc1CFUJ1DNPaqcWS9R|l0wTdl0<Em@638i)EBGFrIY0RAB#d324d7tMu>;S0`E!oI(fGZ)Ab!6CSikM!6>A{o_Q{w+I7S^^ob!Oh-F*%wVjbK2sp>As-vQT!AKS$o;VRk*9g87^`s+nr@RNl=|-03+7xN5f`E8zNHYrMr7X1B^s_r^LFMQAkEu0+N%Q#Wixet0X)@2BN@72S*x!S;!!-Zx?n#pS701srUKuu{qLse?&^M-h)RtlEgZtwwqZYGFpf*6gKi{3Y@^<N5il{*BPGZ-&V<}$q9E(>nxX$%iW%7Ar>S#(;nDdE3!ekqQ|#zQv|d`fwGDXQSc%;Bz!auSdrjHu}A1(Ae8eezIn3g-n=FqVq-ILN-+9DZiBoAHjlMBC6}&l+(7$@9dH)qp_n>V8Nqx)_b|^TanmQwCP{0!Aq<&~e6|3}7Iw~RG=PGlx7nH$1QlSo@I9&F_{ts@X1NXL5QqRh4Hi4;tcvI$gzdbFN{MBvML_4W0fSq%D4xwfyVCQ=EYsGPE%t&$2>Je3IM>CQU85kbQ)s(D^=@~z>}J=^i1U~G>rj1LU3;@aNaZOe;SS~+nPJ+&>aQ=EX#kbFn*ypX75|8W$Zi1zT0rIQv5d>8$}T!K0Xr5&BOOs#?}j;+HSH^u?Cj%l4&?Jaz*yklT)tZ4d*pKByB#>-$sV~?+6fHX=5E5;1q{-x)@G76Ywy6q{OtwcbcC;8AvQVO^J{$p<qsUXHY+z0UdGcbEmD8(^Rb8Sg+mdk(cXj8h|D>GbC--vzMi0P%iyAaSXpwy@Gy~&MlkJ!uX2DZ(WFgZ);j>gCmdMG#dw?}*{}K+tkREUZ2_j(R~FfNS15K~Bv3Q3^1)eZb&e?@x^kZJDV@>Ywl!+lq4q@>=6V$JANS#s5FWwZ=QwZFnoTFAV`RGQnY?!Z^l;W4-sth+WXgV&fn2AY%xnNf;Q>#n`>UKh!5NtBCOKOFbj4rfY#@%+(?aM~&-n7{QOir&^!)IxEOih<QD6o?q5{Xp=MsZ_Wcf39v^mxDkuWn*7spQ%g3X-Le{w;m7y4Q7o6lX;QS%GQ^5{JJ9>L^M4*~6#$JCerr3~Fn_uZTmh>gll^Om8coPWw7DR&-)f9tO$7n;<}wedGHKtKk3-gcF5CzpuUawcRhxk^%1(wsyu$oi6_Xr8t9t_t}}lxKxulF8qi$J@!(THC);Otn~yD&Ul0GL%Z+xNmPCOp8}t6#-1#GFEI~Jj}ShDEP+4mNJ=?L-=vDTXIv>D}WbUIq1jt+|mc2oy<~afl!Oi_q;Keqo7WU`vFHhbjIKuW;lnGk&bMLG^V9v@OUw4)<Z=1H^^qJY@}y2W9EOLYj+65F7?IVDzzaq&2i(VofXdS>qlFOT>=p@I`(MDyEGgSn4rBA>eBv_q6oIW_P@|2CbTz2{ycp$$6)TH6h3;UmYv^7nrX|5{~0!j2DREH<}_|ile;M{kDCTtOHzbxw#{&oa-1OsxD1X7%vw;}@;{+pW)^%JFGi#VkHDzLUNY1$iNxYnoZ+SQjtPqgIX6*KDHmc%h0%X$L2jKk4}2skjaCzO5?t2936BqyxbSCb*c7}law;Egg*&UZC~sYxO1Jyrz$F@P+^Y@=hlqr)flQODxJj)Lb>*SE6XKOxLUZ+CfpWCXEx8hDGemE))hQH9CJbVw08+omBB@x7aMgY=nd3`zcAr?N2TwB|;4e*_O+aoG)}C}BYPHzqF1k4Zf^*|&=eyEBh117D#F;=@bkA*cajFe|PiafdAuhV(I>)&b7(=g#H+}2nv_HeHA@~Z(-Xqk$q8vbOK@5W+>~KLLb?FWVfQ8fNS|$XV7Oq$_=Nw^^+|e|S_pd3omv04Mp(<S)Oc7@|;R%AP<M2shqAzs^x$8Hri4TRNt%KB1IRHwGHKI5KCO;{PY{Od@nb0IngjoOrvjsg9>d!>CLgj_qI>ZiKpT&Z?mAtXXMMIWV4iix(`&QH38c;e)Sw`;*LgDPs-CnM_7E~gxiqH$4X3j^-aG-nxOWvt#rrm;DMAEgu(8XMX6^^gr9voMPaHi?3Ci~ArzPT4^rA3p^EF?y98w$@Si^}Ez%+4@7fiRs>#ZIsjK@@}z^vV9xC*{aMOUFmyfyky;-Jtax#(`(+_;K2%hB4>BJCh-GTjKGmHU6$+p9O^>!$TJ(eiiQ*_JK}3C(t$x%k#WD(^(v;D^pFN8K*^{DKS}Zr2Z-aX%!VS#EO6Bn35`p3rWlhMp%@DC-4x%PZDvP4buscq+czVmP7mblr?QL1c?5q?lnT?Op)G1up6o7EK>GWg8QanfDRG;TU<_N8){@%%Ertnh?7?^cV#Nt#EyNIjy$64D&4BmHFe5PfZt6TmOKYprh7-si%<(e3}xja&XE+gG()Ir+MLqVC(gmwPwe!to7Q2XZA)Gv=j1ZUqbLap$WUsx8`GEMW0Y!aUcY4Mlb)SRj&=efDvgA!TNwLXaN!qhHt1;(VJCG3tFSOz6F;!D7llHDhxJe}RlH=dFT<>A_xMMQSNxegE8w;Z6^bH7?Ty~C2mJL6%PTMB2WvDPDm3J-a^Z4pQZbDuc&V@>g3+NwHqQ!;G2V94^XO>wupY3rYiu(DN;>^zj1-IL!l%A|FM;UPeM&FT9H(lZU?L?t>?7sICGKYD66WoTU?Zm~>0hxDzy-n_Dby^@Hdf>oa7v{K>rGib<!$%a|Dd-Ga3(IHIsQrKk$^Dz?B=P4kKj;JofOih2NtZKKm#t%h}6A|6y`0#%w@VDiB_?sgjj5%)H%?%CBNt`gAMD@tM`}RZ~|T4PuY?WPd@T*sULL5*64@bv;jn>>4X}XKQV^gc!;(xMjEd=)gFF3RUw^FO3r)0DMT~Jp-L(o!nT$=gz=a}sVXJvT9e^)NCDYv+#(U!Zd>vZfo>Y$qO-xR2UZgCNT38u<lImRVv+M<5T0?G$dKS{z$bMVvts!pZi(V(aPUqLP{#GS@L0YTW9&9U&LQY>LWWa^^d*T7ysX2pLrKAwL6lC2?4SVe4?s=)Q#xW=m*3&nm8nIHr%2dgq#DhjE)<mKxW41Y$qHxXj2Svf<PjzSgeDMl_5~e&BuZGlAe1-Gw|}9qgpd@jMbXlOby7^D;VYuFxTw?w(T15Hj(p*S9UcZVD8+djZO1D>Q^@ik?0&L1RYVi>>&*{xf^74GX!1X8o8rQZVhqd`;-xR&loAC`I7+ld!+=#<`OGPn3+iE4MiQCAS5l&u4b~9BwhAXb_vJ<cP)#QkjZr}(Q-X)k>}9pk%d0|^2aY5mjLEX^0fEh&m!#}#{8o`6>c~W6$l0J#{wAa+laq|+yCI(1u>{G}vokiQC6?p1izEAlu_n)~HfF6{S5+LTmj)j6%;i9<wnrNMaL~<t3ow-f4$#Yu1T2p+UN)8A*1*~5zz!>$XN!}|c%k|3zEsv<OaSMc!S^#8^`49We6d27F~<K?WG=`89x0#<tq5QI5d8@nQ4rpVt!7&C*O+RUC|ZH0dI8a1!{=mmQU6vbX|mOOn}gKVHSMNXqE1J>0R9aF+cga)B&5-Sxo`ixhr_9LxKUd(y1GWtO>c$8S7gZVDocoJ=j1MeVfQVPDARCQ_z5<YhupQbroQr>-K$D4FuEqKn-&)8T-QZb(VfaG)0uN*YXro!5_+ho=cZ1D1QYeeVoucGpEQ@-ElQXQ^r8}%dA7#+!Zqc({SbafdiJO_IXCJ{A=T+1k-Jq8wv~`GWa<c_RkXH{xFBbc(f4a?r<j8c*Nu{voI5dDGJA6LmF&6~Y9*sE_NwH3mkTGFN!nXoOWC#d(GGU3HSoho7df3BJLm15nGs)tLU4SBBsSoxV20s-LT*Y0If`ukgBG<<LQEmsFso^=>I$m`OX<}7>m<}v5V86tep~|(UEP@h_}%CBjsO`xD#JK_KFAG3OJ<P4{Aguh*UFz18wJTC@;P&>kCs{AGmD<*6YXnD##1(i280H&+TeyO0586*xUDifuPJW+fhZl0;thL56ArGhHWd+BYg=dsVSBxb&SsK3Be(yi&_*w)V3gmAB6L|%`|6mIVd>!-1}z~v`-s#RA-Ta+DioS~xtR664ECEgPc(cNZ6ZcY;F8;h{bwBa<Av6Vg-lGa%Rp9@HDWROuJ{%>DDS-Nx+zQ^yt6X;7#(^pEiwi-uA%(z9fEkq&{|HYhc2<Gd*i?cRtTE27g3tEe{)CgLV6(npa_c#ffsLGb{?IfY6Gd2lf@=mXQiea9^l!A-#ff9Ti&{<)pT(1gQZGw)nWoUy=>UAP@WAAomsAnFZ6F#zlhG}ExbxDk?HHK6{i}f5#j@yG}&3iy;PrO=}^8G@XP79r|s+YNZ4~hvXXF_No3^fH<3U`L+|z`>GQFHeX*-PD`|2(nsF~=jZ(h?2yEirKW;W^1qPdHumy4bShASWwXlM{^l8|)x5Vc#Dl$V)FlvG^2C6z!c)KgvSbGIosUG-0W1MLf9UW2~vSToxs9UHsTr%l0JS)^DU))A9JPvRaBdNb^?<7K2C*#Q}MAm_Q|E>blzvZ_i?B=0pI%`a|ZAP-4e0yb^(!5AdX}ub=G$TI9*puCk|A$&X&&HfYXyy!G_Vizm{J&A66>=;(#-9^ZG~ezd^HkG-Vci=R1`GL^uH_=!|A~49!n;RJ#mp8ucu*b!ST4_V6O(Fg@U{?9MQ~s!(^XddX<sgEKXaJiVu{T=wL8%Q@Uz$vPIi!CgkWh*)>E}Lv9y_Vk<syociBHA+BdD`Lwu=hR0)TP4@d)27=7X_0oT?tAbwL-zdjjf_)(C)C(LYH(IutEq6<>|UcS#Xnawb+`#Zs9k+U-0Ib7<@xWAto30+RHR8n8=FiUy}c>qlS%VQH^h5n|-?lhFSM>9>MwwVqV-V~TMa<7QP9|vNteS_94oL9buKaWgptuky}u*kDobfd=!oe>{BVs>jFIa6|>&Rh&lgPJl6?{D?$Lu@tV9o$;JC^G0TYtqLBsI?XhXI9;`6FHVU5FgUk7AT7LNl--bb>glE$18k>k?^fhXTH;APK!7|#8qbZ!v(c{T~pb`M`4MrC0g~6Y>ES2FP=C;d{W90X)OW2^lu(nAo25^eZT@!jdyzF6wh=pS*`Yd6~!b_)(3mkD31#{j-_SPtD0AYKzavdnAEt65vfQrNYZZZi#^dJP;|{n!+z!*P>Vm`7n)3yCn$A~iOad-WfqGkA=O8;7rD1TKlzLAgyl5DG)IReFd_VMq#g_6>y;&|C96r6jNqSo`7{MV4p(awi*VfFad}Sq+0ft8K1f%PFo3eRcG2ioZ4v+wnvvtKh&Yq|&--iWUm!3hjb6USy;aJH!=Yj_8DG^ZuVUcEmNxWz?%A?kz_!uWRkY}b<u`{XhFbVCVqXy(D++DVG2F(vZAerU9*;l{f(za*ss)n?5j3d^N}Cjd{=N2G4Y;x01+KQ+=#yZJOSm7SensDL0dKABg8CSJ*uW|n^QH`j;o{wJ@?%B(XefX3s$Ze*3b=yX9V5cN^pru6?-|`K%I+Cgqht|nlwAPPg40@Z8Yk`l)lMcpeZL3#pyS^~X4{pR$;ZjWz8j&@B@^x!>SpA(95wGhQ=NK+Gh?3+pZ=U1@GfC<GU54)i%BHg>Rr!_Pn%49?5+}{65w}^e_?9`gsnuD@*W#Wu;fb4<ej_{aTge|ZZ#ytFoZDcvc<)pO2uH=lji|TO7eM?N8F~D3O;rCIBY%D!w)75wO$kD=)!l;U>@l7WOi<MNEU6p<#wI0{1zY~Je&cR+HO!~h(#7bZn<CWKAMy@DSDtNQiMaAO=#zWB%igT$*6O9Y)+tc37cjffmD#BZ#WtaFF{gHk$?MqU7KJ3Rjrt^0rD-N!rf{e%YQK1&!(~xGg3OA9_QeloFD{Am_Xe!;*PPS*&#?jMM|Uh`?Qx`Dv%LIIy4a6xT*CNGrPtfzJI*9uy_*M-&=;&=qpi09nR@BAAXWKMN?r<cA$}U=C(lWz)BQkJkddxqo5-g)6oPFQXu0<gvab*<>vul2v!0D!}ZgAvSyKnJBbV>N@!@fk09TZPOF7z;1wEwhf{(?xQHT^ko=RsD1b;RM;^nw6ZLuQb{K;=yPluSk74$%BjL*JVR=7AWsu9>@)ZTbyW-Hb35)nrC;9J-uLtZ<1_ta+73trMttf6YPqrghRhtR&s%BTB#U{&9T22074yt}`%1cJ!7XW0rLvfHV3oq?ZvV>YWw{}t6J)_|JX-I~zKCNs@{26J4NVtn&WU#&1tKvfa=Z1V>kg7yTsC#61%zI72AohcwRQ0KFjxp1SGnARQ$tMfwtJh#1M7c~@+M*tG^>8)~g(`SgvP#Xs*etX3g_IAbyhgaOQOVT}1zd7SnhmH?1tiv0oQD|t9_I^m4mZn38e(y6X>}Wl*#XMDk1L>_n&6t7x#Pgh_MgyZ6qb<`7k#$80Ao{U&=M0#Bc$NY%YTs*$1ZZKQ9qKo_MMg0%=TeR><H9n>0XPs4_ryS?|Z!)UEVK|ZOJxO0U(x9nSl9{u+OgfJQ3k`KqWd>DS66M$&}6Yd;eu;mO=tn_~Q<BDx~b5r2d|W)J+&hO54nFo)8K|8nv)u`Di`VB(%ctj{4$FhVqBE!3sjy^ueWJ2d}&xlEfBxh!4W$*x%%Zd%aXmSL>z0|6?eFretwr{9(*20$BK)oVvgp;l^n7duGZ+7W-#GtN2X2w&YV6n&64<@(zNfIq<VNV*6LTHYIlDvVz)<e)CYdcC6Iq(rpBfKI;c5HAR$*k+=9X(g2~R*lQb|cz#UnaACn3;baur2F^I|Z2s?pnN)U#>VI4=QSk7J8%LhWyJx8sd0H-<X*k-jNwxYRv1b%Eaz|X*mFdk*sG1%225dB4PFR<J8**|mD+p5(o#YxR-8kMe8Xh<W(4n%_;ul>zFOYc`xtAevq4k!IDO~49mB=1R2D&Fr^;Dqz*6va}_Xl~$w<6__xgDl3rCr`t=Z6F6kiu7oYxR)llqYq~O(GAxKNWeIjOT6`_-(;z_J;1zMY-sh9S~)z4{Qx0q?pv72VeP6V2Xe2D+5nSDa=iHiv<lo6C98Bu^ac21`?RXJqEa6sd!_}48_tiA@RUr5itQ{9cKp1N|rSMW;w%Eybe^vo=^b=2JpMjQ2kjfk1cc=R*o83cB*C^>ol~4R)f>(4M!4Ns-yY|Fxx_4O=F|?t`4nz#Ml_-KY(Ar)&$<-AuA{t5a7XnN}aI7DNVwx*-8eb09p#T%#609B*$X2DyI@eGQ%u*JDF^3Pz8Jw99Ddg{EOVhA+N|g5ln6b?+N5a^ncSWAMhWTL|iC6;aDn;$E`PAou`4<xCht66vNI@L-~#5)r<if|8nXDsv&cV_M#p5XFnC25FoBvbjA!}#7OJ@ho8kOe~OiBZ+{dom9{s*P46$SRA?}^BybvU_w7p@^Dju;jEynD`3(fx`4^mPC=hpf*H%B?S$Ln13gxloJJfsgR^9g3Oz~9AIwfw@YPvK?O_79pX4K2*!-Qm2Rc*n_$D~ZM(8jf1JfarDwngo8KCDO@_J+TI?GMAy30eicn(+f7U6z*Gv$Y^d7kSJ<RL9b@jG$;nBLQs#PUwLogIQmr0^i?nP=wl&3mTKN7BXOwenv}$SSF}KDOG!YQRAgV{n?FZm<A4uk7H2C)K|JtgCRWo02eozm;j&vlK}8T#6HY<!6x2HGqAQjSEgZBj@xhBM3E#p?vSwLq;OQNj;d}n?Ay92NmWa+*u35`3W*#Ssk~61BH{l#M{wh(F;XJku$bId#cvZ8r|7>TmqPjGj+t9!et-0ztAsMzmUOw}xL_xJDHKWRFeAMn;&i4tQB21PxmnqW{rgP)RG$v4gPW)k4#`M_8Xa!y%4Q?EOC?l{)QXraxmDe$vN@+nlB}uf5c!$wGM#LuWusjflY(F-4u+A%Aa~?8M-vg$O>Ip#Y{QA9js(ZUmcXbFza+YT3~`BbUBU@nCWS#fM8z^OWvVvj#135{KdWR)Xb7#wwd5;|@WtKbc%*Z0_pj&1^FoFS7A7n(NK`-(p+yeECW6x-gVUhFTl!8pY?Z@LacWIE%#cWe7MlzL;sXnry`$Z)@^DOLeETZ@NjzEcv_X%)3}sxE`*=Ts{g|BOlhLt@@|~s1jqcVmIk?XqX-rdByp)jNGNc01(8x$|CN1e)R6Xq6S9RRCGwD}~QPfUdCCKQQkgLpVu-x7<^ek^5GN!vQev6-F1B}>YgDm>)Tjg(kuoF^2yTCEgh)v2jhLEzc3Elw$tkWXqIPTe(H^z;-8VbR6kCo>~D49PwaFDpD-~xmTb<QVvL+}U@Q!>@eV5;K&&nUBbQAA|yHdLakQzOV^rjnBqb5gZZB009Anc27q`(o@bn;-9n^9>Ry^hz`U@Vm{|;_C-nXa4&^t(dUS-Io6!!e;TX*G!{a`4{#!FYNjHYu;^7ClVF7PbiQoND|udSpq^Biw&rx8LQy{3WFd37#5HS<N<j&AdaR%7|I7^VMkEPl0ykY1(7_AsW2D<5l5I&gc(3!2uOss0dN#Z;7_54cKp&%5j9(XKVXJ=G39QmvC>q81YJoQ4s8`9$mIAyf^lQ_**Kg3FAQB3Cs!(>Y^n5&x~&Dt;sF2UQ{~dy3P1=Rrf?#R$m}OxcWozv?Uc_$yogh^8c!U$Vy(=3PWN#eOE=t?gj}Canid$l83bBM`N?N)D2#>Wd_G3(s&xQSiTW^?s6Kt?yScv^9Wg)G%^0x7HWt^}@+Tn>x`-%6%L^AZ-;uED5CDx)Ne+0)ILU&5ELG+&DNJC30Mz7PPsUAfFG-Png&6O5h{WZT9bkZ0CYkc3Ej~EzrV>sog1~^6q;I0_b4`UfILng|4_D1wgRbDV9x;lRcNmDP7tcarI3tODXaS*qWNUM*xAj#}7^Kh~B<lkP=48E(H4Vq{a?D7_r(G9oGm*kQZ07;SGzuqI>{}L~c^DAryT_7MvUKLT79tyuabBl?1@Nht?nI$`zQg(#l#7Lo0a=vL0RPc;4sZl4rqQP>Bz1YoO1Sz%q1H=sfdXN5A_t@CNkVIbvKfu#3`1hcKJK721Evl#qqsK=d8<>eYk;WRZioC<@|VWN3!pa(iOPF-p>W5W>$y}`q>iV`K}85OFn@p!ZJOLh5PvnwX^yAgG3{RoFv$;f;E91U<VlxRn};|xVm|a08o?W=TneBDw#}&#|6swg##J-d&B0CZ53%UN%>dwjiM*hc4)zRQ%9R$J6Qzj48oV!+w6owDP(Z?_WCC6kMAs6Q-Gi|DkQkj4oPf>{osEsA0Pk7R8*Tq@;(S7o8p4`Md&(^jynb%`$g`W{%EC}zhMd>RYE;aZpo^gW27hg_+R+plU0imKdtxDXme@aP;Jd0NOuJoqU}ZN;KbaZpTW4LjA39oFvz68e0(7iJ9+ObS@Mu-Vc=OTxDtw}dxDV~wnHwBO95-|(iPa_%-91GR)m8}k5lv$ftfsLIX+(~;YZoE>9wKKxay$X4YSX;BhajSGZ?$PZ9C@XP+Fwau@p<r4&@eUQd<xqZuN{p)Lr!s?qzS{YDM94VH}ffY9M21v+5;?`uXU@i-jqs2voP@~J)dZ>_LBC|V6Mtr6_fgNMQ!Nn;pfp`)H*hFxa38u$3iLE69=I(c#5CTA||IiNph*fF`xa~fWftC(+gX*ZKlNgu~DUx+S4)PI&uCl`x?!Hv+$;p?Yc{-o%(bdTT9CpW3@xTWB0?sFbC7r{<krH`@G%?)J}{S%u2~)s!mnF8UAc~WX1#@6!BBht6%pyeZ-By8jI+1-~q>fgci(m0R0an+38S??<G#XuIrBzAtdUm;_N2P*t?WYFcpdTkMNRl1{BSk^vWp^F&g3+IH&L8Mfj1}LT90664kw$5Y6Vde@Dln<~#{%HfZjLT94Q@3FhHLAhLpGE6OU`ip~AWDgy5+e3L>wYC0BEiqC;m`Zg`9fb`52^Eb18v{J$fs0E*qkpK=RM5b2YeA=VaYXI4MU{_`Q<Gs($H^l#(4NTI)=E~Vx5=wm&K?IWhUkUg@3o0v~Il2nY)Uj@%xY^^_6hr&qtFppg0i+<LT%vZUBw>iXh%Z)AQf9!*36V&WT~pw?U0dHYd>{0L4Y=GykI}+8xP^d$Je1$uKWz+simj-tLuo@*oOv=-5y%`94gX~$Hufri9=!(d_%%bM{kS5kNPnFkY;+)O<CQdpl&Wj6DEq@UQ{Y^rbZk6OWmvs3lT1O>8h$>+GK7cgQr1#PCBZrz2Uz^B_q8a$^#ZATz$2tvsQ!4d72kZ}q0geXq}o}BeNUZoiXKcERD|@mMjmYvBZZ9VDlg{MfX>KmMH6Ju1}LkiHz8Owg(S0{uV$`{`<|_1q4wQw>Z<-mlQW7|q%0Z3$(zW-0Nax#$b+8x+dnyEi?;8cO>aXTHuyQ27`o`>oE7}au)PE^8en}U!BRXuh5kGiCcCnGbezy)LVN>Fhk?=bF{yo;D$*W+Ii~fZT5>=|ObkPSs&kX{1`IRk=K!3BI#hgs(6I0#XRz_BbOdt?PB{LHLhlXQMTZXLZx~>p#Im54U_(%>_h7KQiXlH%VvvWMqM176)-#~kBWBBFRD~Sad7}_ire!m@79fZT0-&mp$QscV5oA(uYW=8Rvgv4UuOI!MhnVn*4gU%c0PVLiiO#5yjB8R$6Cs*b*iLMi5yq_<tfgPwtPC!ltG8qVo`y!?&laikhZCkLCEsPuSwxKCt^MLPZ-Ii6>D`iOwsqwFd-K062x@S?^AhtM6H)b$pLU;Cz}qbfQxvy#!wEGexwnTw;9^<U#bv(*;Yll|zcG5Z1*XC;UU;Tqai$^q#c+^!WPr-1aRUFN(62}1aG_JJH?qCW+C4~R)rpQDKD2LjEL8;rDjFg7<K)WzJhk^{LQYP6oB}LiHi;nZJY5X+J~li__n`qUXC#{-JXJ412m$OSNe5zFu>UefOS$lP`bwxpgpx#vZG{;LW*W|c_}0mUfN|U==}dG95c+l2+Rs6>;xl`aj>N?|TY25#&IhC9T!i3!=#QL>>dyFbkMFqh`lQfim+T!6YTRLqddHHK>%kx@IUcbL&F`dcEkhM2Prduu>mG%uM1n{bqbU%!E&?PVh^8eLpsT=x^>2IuH6$dHlef1`Sb)SK6p9ie&(=!nkU-vh>a)Ff9V=5VW+Fm^e;Te*!JFw1=85u@*=W~xCKU)^Nl27qy2?v0jWR<~;B!qaC!_GeIde*(yhjc!&#z>{EO7X<9>*Okg?+zEaYdVlFF(tRJ}JK3nHUyW-sy(=yx-d`9!05Kiu2!PA7gO2u8e+mp`<M<g`NoYn|OmXaSM9aI+ma_7V}F|dhZGBaMR?yVLfClaO&9;^Jff1JubMn+QeLMZ-+Ld``PSClyvrr6=(Lqw|hI#YiXx|_K;*r1S0dny2Xw?bkmy9wVS;%P&a#}C{^NZ<bw|G_~#Ca9hLy_wxx4u&^KyN^8Niv9x1vPkSQr;a8*Fjp~OS>Ere40V1_mn5<4PXngxPP=?WJpC=_V~N2n$Ets;)>tvR523sreEPP~oOE}CGFk!G&fGUBs98GpMfCmpV_YK<&e8l#Q$M(U%hd8X*~oOUZ;SFd;f(#P#XN0y?3)$Ru2b8s}OPkH!Qx6`js-01ImtZ>K~bwyPla<}p|1JT`REfpqhr<khULTO<XdhX9`uqP+1sF=z3ZCL||K&{Z1LLq)7um(Q}c+7H<08E~%=|B*4kv7*9G-+a(W~_`YN%FAM3afCdIv3lHh=s4yBKy7D${X&KAU*c~Lu>RFNTq=_6Zm{gU)qO8F{fWLc)I~b{=Uz<JKUY^*W>I{XEebFQu;{dwVdF$kc?1$6#1P$5o$p@)4`*^Wa$mTAY^{mhB8O}w(wGZ>Km9)8KhmM!_-P*l4XuE`DXJVNNfgDJHGtNl5AS+F5F1yrUK>dl}naYu$Ur~lekFhJ_<r~{%O06)JdaUjPahSrZaeIELBNER*O~9Pm^1s!#!m_%?mAdtisl<pb+P#C=*Jk5TM7!TP=+OlbI7ajH*;lawtgF_xWULtL=35IuW=5$tnG|<XHJi#267$&ZbdPUFwM}ZIk<9{v88Ufb3OJ?F9Yr76#n)Or;LMm6Wk<sKt?{ya%>gpH<;7-~|OM8YC#eNF{&vo#1dmt~H2qB*9mr*GPnzbbm)@tJkGCkqt>*ERwmN%Vf1dtQ8{f05H(T?;SrLkWv`B`^=$Pf|mfCrGK<QqU@ci3y4goa@jF=H#X6CO1vTCm<oA#&z_!!Rnep#;DaF*q+1Ch9e;{xkTQJMbTbOjC3pbyim+;BGy!tmQ4us&UejFX^b{=QMHY&U7GoUd%4kcPT>4B0(6KS}fJk9E?lUU*g(ta9D8Xwt@K=19c4R64V<K4DI3A)j&-nH%u>#0dO}1~1rzQf(N<I9kC=@(R-3~*!Rj60bNf%D;QEnX!05YxGe&%p!l-V|T!33xXwI398^%vgoN6@J52X$5bi0gzf=!X}0&n?D<)@^~A7wO=*V>2~PHw@k2B0)&tpfQ4S0`hP(3GNdI3%gG;CAgFpeiSJvDynQpeU*X<a}z-HR%}KxONr3E=DafOUs8l|FsASG<U1jA%KMfNitdaq;nS|uA#mB0N)|q)+3qj<g-rKtV;7&n@tR~qyEPJM1_wraZk%;eS2m-yzrU9XoK`-p+j72lLRcFQ@~^F~t}Ex}oyQfi7<LzUvJ(rJ%nsg@4<~`dZ;#z#GyL7oYi1acG>N3pK!3IRbPbN&e8`Z7K#xa5x8%z_o{&2Qv<R}OsmQ!#*3Jn22rdx1nL55_<}8#Qh2!a}eM}aX<`crX{Qg7GCq=Pnw#yW@;*09GVf)z<oq9*YMZw}TH&!D<eoPd@lDnJOd&AN8gP_mXyHbPbwhcWFK#(h9hVAy~bR-d@y;sBJ=1tP3SdW6~C(5h6+l0khA0CM~jZ+#V*0lSOjeQzINHEvqgH9?KEKa)cz(FSocO1qQf|4ISFGDF3AFm_@7!_L@g7DFkzL#v^1$)N&a%VgUR;VdD<ULZ9k?QdZ!sVhwN&Zezp(XfDZjP!>3?eFa#EDp$86Im;mEEvQ7j%3_Yr{~A<&#$mhGn&d|L1uDg3OLDD3ro`eB>s(Q!KklY7Q~R0j)wag+l$~RunwYU2TSYim?VTTTg2f8H7AeTWfA}r^5f>**6Vz;uWj*PgnY+a-!gV9L&hxeHt?!!W;85muvF52arhO7FQG_0XX~am8Ljzx^+#paiwKgg-<2OO`u?GK(XN@@er-%8&>c4T<38st<1bqygVp48br{XwFtEs%wC&B)U|iHx)Dt2c5lwfZ$sIqI>NW3RX4+9=wD$Ye^F+j0ll>PJj(pN>sq<An3y(g6p9!aQ(+I(?qmcjJJ*dZ6sFA{$+dz8SQ9mqZ@a~hxRb+Yj!dz>sOjkUh~i1M|KlI#n$|^@5HJOH!_j(Ca-d|&2l)T&jxjZYL~@KQ8y7dYHz^wxayMx}yb)^fuO;yzhu0d+@+QI6=W10;cfCO1SP>j?K_}M(4wj@QIu1vQ^D+_-g*?$^_)FAea1Pk~H92I>P_zV)BOdG`zagt81pKYIx`<BUc*D;iwu<|mz`347rt5MsnirR9`qlx^PzaKN%-_*vd2e|r)D^l$rT%^JwC1p*i(BTwHjazx(8iRbJ6&FOch(U^^t9-^wA({0+n%~6;CZasCaE3K<gCHj7CE7n7?XbLV9P*S@TKSrK_5r;$eWfCNYKdm1~Ta28*w5m)~Qm0NfhzByTTHA-~NRkX0wf_4yVU$bZ&O&VY--Lu-T0L(Lv-3eK)oR8%yBCuqvr+LtS@_cXP5(9Lwhg06H;olT|r|n~dW73tSY+TbG|L#!^RgQk2BGp^l4dV57lkCGVD>&Fu1rJP%}RMC^>Ut4{)An=2>pwYxn0qhZzz3*XRT*831aH5mGY%V};lU(@)(them&r)n_kM)wJZ02R!7Z)@8r#MSi`-res>N)rM?p<4@#Grk(mWW&7c>H8*NSdSFIgbkv14YHI;BS^ueEe2)nxJuQA3&BWTLUyF_K=PsHBmPnP(DhE)_i@)a*Oi4!b#T~?Sc>gFFEtAK5qmNj*l>(Mf3Z%S1z|G@Ia@@uu?LOUu}fA)8^Z{3#&B8><5cQpP8KVK7z=t<?0<o2--r@|;{jpWWpiEezerET!SzuF0I(u7Ejy!#Ig@R6l}_DPd<{S)FM?Huqqs0GBTbg(R3Op_r=5F&n6>~;JzynUs#)6pFH^-^pw>-^(Y;zQyAt4!RjDP#I|j~Q-FnsgmlOI-mu+A3`9cnc&i~#*VLw#`94`;cZITp-9>At*bIT+wCQqqvX}N5}7CqV6Glp%7I_>$-*y3GQs^w~7MXl?bK(2`)n=k`%I>SDcR0$Z?zK;U|JZ?-sIMTGtOm>gc!C+V$jRNlhf=oM=Fm71F-UO$@Y21(L^mTx`Uu-^+cynKn<_NRt0=7CRUbadccZBjcR!0w)f#YyUH-k&U1N#Ts#w;0(mC%w4?Uv3hcx?$N@3P{^GT&pO`ue2~^^*IWphE65M7v@HCcs<6E)5{zd!k{B1dD>RUlzTLkKzGP)|c4EW^W0H33{jhL>+D{iOX;*?FG1@!XB@47D_Ap21lMb#3VKhUlJT`L^f_60-#c)R6+S!N+U-r?}B$%E=z<~x6yjU3(+s}gd+h?Zsz<U9&fA-REHdsIo%zt3>aX~bmVl;$(qvY`21Df@0HS$(uq+<(l49q=-X$a5WNozUM8RbhUWh-x7<DhiB&DD4J$FO^63TaXVU%=_Ld*GkYI;FPsOgD;RTk49-QVO3-lML@0xdJTHPa7_862S)Hs4W$T$^Hqg$*e*<m-?vLN9>#~u@wuW6Hy+}O7-ZXr+*s&1s%e4lIB8%j6)lzKZzfSGV@5kXFbk0mAq7cb!9a_DO8CyHnPO%z)T_^we+L6(z-_T~sMnS#Ujizph<Z#ic#z<Fvjf69TYI*^D%NzP*7xdEsYPALq!iTO-{3W(eTCXP>>@4)pZ%Pv)M4gY7>+36o;_XC35oCHE)nTJxWpV<uYDHkqHdwo4yh<W`kj*djf#B8Ig$!)x}gfv=0o}%ULpPfkXynE3@rmk|iS!jIU3i)~1{m(28@^K48<j0?U$&0WIRqdsi8x-`)h-|vkD%}4Wct4p4U&!fRyo)b<{cj<e<G+}=m>d3@H7s@U`Z&i<Hj2cT<a$(c2jejZPJJWz&+qa{pBd0BVV2~k^sF(=<us%(x4?AF%+{`e4hJdJxurWbN)=oVIpDAVzL_Q7zSr*?F^WS`;l6Ko(%+cr!XAP}rES=F2|v4(5NQZ4<-wO4Rk_hhfBWR@E!@hMD(qxxQkyla%g9OZ0bFQdWj@{7&m%FS{-tnX=UX+x7#Ot%6I-#UwHKk~BRb_q(XR7}%;}DCxqSJJSCzRec!3x%%(F$|Z6wFhS5*kG(s=kSfhNcq2~;jq70uo=DHu8=9UA!^fE!ol@yn2#0ni7*`70@;ObT!HMp1>;q;8{tO|g1|S5ru?*+MIvAb(diL*uW2YHwv@bE$2_hzbYrsCN{fsNLuyp%l3T$`Oo~Uo9F=NYIVp@**}At$doYSvT;rF4P|4{r*qVfa>YA23%h}C?u53<>^952L$Bd7vqs+AEohTmYcnKyWSiY0iohyHguV-Y2=B0AI^+cgj9)UwmkJWF$5B}-EhOg<{`h!ekMm?E&Y;68a?b8{4}m89x8w-ur;Puyd=PnrUW<|ZOp@lo|Ngy(Af~)LBd0Bs_!-jV$pZSwwPX8i0m+&@W*Phqz3>h8v102;jRTR$PvR2O(gjn2m7#=wmgC;p;tGjYhiS&E>6w-Zj+}J@P`AzEan!-i)jeD<b7!LJ#pidB~5;DT|(s$Lg*^AwBSq&5`sLERF^%6Na1n>gN=(KHdZ3T5vz1)dE99qY?vzH(^SYpGO+49ahdNBlTOxS?R_y?bl7U6hx-wBJ$QH!vy;BDQYLjHpTg5a3nIx;$*$IRqo$D)zl&`F<uOm2LhcADO8b_oXEFjQ;)Out*Upt*5&%8;#|X5+)MN!yl3`>r2SLHBg%(Ky?H5Yu>91P|LR8srB~IpX83K7q8Hl!YeFhy=6QA%%4CYmt>VpzvYBpPAC9t@nEJNos8KZ`W4iOhka%g)``Ytq@79u8Gt3I3MrITd=PZtEn_kHfl=bA<o8TzS;h<}K+v<Mba8KP4fLLcqwPzx;`{ka6bC1ugRhZ+3siLokvPP7`WdGw{>#^#Gmn*sZ_%I~&c@%Bm`Ehkn2c@+R2yyk<&P}rAH`)Uo^n*@jUT_A%y2QmgO5YD^Ygl0F3TN?gxS?ybXXjX8d01>aD?*Y|SaSLRWKIU{nLkh6=I`&)@ds4HSGqwdz)tTuE{K|=Wu)Rftq=wjjW;rIqC)KLG2P4M}Onx@8ae~1uwVI1m{N5rD`_YRe&sH1jii^J2vEAs|Q038tvp3;@jZy%70%eWGWwQSlbZ>J4oC7_lyFi5=t4q;NG}ywz;%u{}1y9X0{hq54Jo+%y(V&w9BoBW_5Xc*@?5Hb@C3YF>YJ%82=Vhdh4K_a`ggXmgL?1I_W<`k%29U_9siQ3}-$;M63r<Pc#Aj!^ZI&<S$Twym`G7?Ci8n3xj}+<xmE4WfhJ$YZS95oce9z7j|JS&qzxv+Vla!74=PsSc*z7w1^g(kRU(iY>Bzgw-KK}yZkux&eVE|rl5tkaM<QElmz28r2KmbpUK(5-P&BxnJVp?yt=wN+Bmn+nIY$%*2`-`QNAC{dodHHQE4fhGszKhfc^_<0nKM6ov)mXMW=;Bp1AHJsa=52jX;^PKm@yBS8Os<Xhkzb2MejH+j;X>=c0~nPci5=a2bj!i07pW&{?VAmV&F2oOM=x3ll91e9-RpKD^hANoQUSo7izcsL4+Mc%5uajeSHb4x>`o3i!?yktYOx{b)9L>=u-hsL!0shOzTB6rNRq|n!@P5+Pp%Y?psWB#cG{gdsP5WGhd6k%gXivLtgl$Fw&JL|#iFRd$|%W28{1TCLTaIL($XZv3ox94c;zI(-hjJaicn#c=b~zpmI2Bg=ES+++C!slE5VRw_9%7}U<7oQfxz=y8No0sS}Y3ffqh#F=W7J$I$mVPiq)Dwkj;~H@u-M44hJLX{Rus|!LK%8GSFb$HqX8-k-2b5K#p>>#FNcP%1Sgw%a+}tc(ZQFVj7~IkTLF9#xKH^)J<owYPL&GL<ty!Q;U_|0%rf{A(2QnBGGhmcj}J|YVjRNA63<&5Dop6ZEk!(P6PtF&~!!mK0e4{;P~Qh3n>6+F1g)GP60$%sfT4HZ$9zlEKrJg#M%Y%p8};~OW@YXozOWhFvtu&d2v3u%I+I~k&dR5uzO3#fdFO}$nM*g0#-g1X!bv+Dl`b@kSJnMjNtIa#VXB#kngrk^Ybui{*^I$uF@PW0WTu}YG|Gr5&+2F<v+r87|hIa$aGQ_vF1V|pqVf1Fav_CYjI`B=I{Pjm8p@tv~lKM^rQj11^uXVIe=!Zg#9cmG2eXfJEMlbFK%bVZ<%dDJphC}q}{Z=QDeVq;cSUpsCIVSU4a9zyR_aRkTV-)?y7vr-%a0aVWi>K{3c^r+!HMgE=1VCVui50*k90|2(&w9^PdEH*b~Epq|>(!<?A4rmmo)XC)9Y3LJ@qa9qWZqwOI}_e=3~!RLZP;uN?fRJe9w*6-y6%mJJp}NbC^=2%w8vPAQbuB6ut_KpZ6;!5hkta;g5HwkOlkhNcbF@>AOvAVs#r2Hz^0yasBbEJ~nMfn=<yNHg1wuQ^s3tgqOde8TbTZSl&JZGpf{q@!5tiy|)X)^-T3fii?=EogJXa=2!`;M_ru2=Fd*a7QXm6vP@Z#ts}NRW9qP3G!e72u22AuOnwl%8W4@`#J~0QC+%g97efON3QCA+I`J+uhNZliV~6CwDT%=9_QJ`3R?hQ%xz{W1C$=aTB`(v9cd$CSgSaD<Ot&!WKY9|97+R9+T<uq@Q_9w%)oNs8F+@&=h0eROmpBZRK7d8@;>meF5Om;;_XR+gMiudORahvQbYir!e^mRD(y|?DCL$?$`om(%(e~OiG5CF^SGJPr2=pQcLJ98l<r<WJ<Q3~WNqo2Qqi*idV(UuILvx)i+IwWhMh^@WrtVNL%RJQit42M#Nq~7?+!xd8UF&K268%a{iwt5jjkAASny(Tbn^BRBBKDv^EfuI@}JM|pYy}!0n&@J81!v0ufE<4xe^(87ACl^=UDvMB9VyB>tYEr>m%Lb@&jG#dTjs+#yqf*9^vTD?#Fptv`!!+BUfJ+jKG=3ZX7B#vi1XUx-2G{kU}0zc*S9L_wBw`cZawNbaPw~D(m8~;H9#<I$R$jeccm@O<Zj30U0)684Ai{f<N5J$$f9)QYa{^6{;@|vE+!K##yIz!7II)P70lchlHj7I0*QDe@m|TCL6jx_gjkn&$k%1vHmgI|53_@pG#UIktMoNVjL43>@7f#R82~`E(TD+MF^#o_R%h-d7#B;DgV`_i%9aLYTBLdIZlC{l7d3~e{1dgyBRl>5|YOtUu;gBB#>BYke??;V93b8lx|)7*}lQ95xb!Li_+S&^8d6dYh->5?k_JH9D}2A#u?wvz?jth{s6eTt7j;@_*mOU7c^coFrOQYD%7f#K+FLb8gt<Th-8q6T5)I~FoLsH$2vre=(qxy|K5QC12&itA>v=GD;Iq|8eI5LLzb!fg%P-g4=>u}1FdvRPo!!RR}3z|fLS2%ty{XM4jqt9&ISk83n~Z`#0E;RH0<Os5P|HxP=N~#%GoN&0CF})SkXX)3tpIDK@1NlP;G3$&W3f70i_UZV1qS-1RdO<x=wQ>%_NtSk_SGuwNl-umN$W1symF93$w}OVU^;Mkqe7L+NlF6b*)mV6&kY$^h?Q#3(ADDN>VN=DV&m0B0*{W7p+$%9ZsBdAMm7-`^;kEG|dC)1ndqkXRiWI#U@-9jF4eEuwM=3zQc@M4=H){Vqo;k)$YnAGk1i97%LwfvWbvo%Gm!Kc2nFtQ%}5^+2LAeH8Rp89S)^q!>te}Qe)gbX(r)`)VKSRRB+A<%@(j&*e&$J(nBbtpiqYsq|Pp0p}@XKz}W3VHr*-*wqwsaH;LJ61O7Intv?$|)d3_>l%SkaIJ!CRCxm&X4A0y=91?oLgS`h5f(PW0*S{1GisfMs3V%HR{8#sNnOu|Ws^Ei+4w1oE$O&W20|fb>nc8$mnm15N7sd<|G&=%;1BVnW>t5ITZ%aaAwPV*Zoa}YX6*9t&!N}Z~##*x$!~C?%jTy_q?^(v;x;VpPtYl!!_%I?-#Qu~LZvXKioe@In@ywr=jdt{T9#J@52q~rfP$)+<O4^iZeaC{O&+1_IuC<g;<5&4qbh-E57B^HPL@Q7=v~Fg7(ziF;dD~pGMY9|1qxn}&F1E+m^J?O@p^yGUO*Y9+O)F8^b))g_UA-rCZ%MPd*)e+TZ8ELD@tf+?rIhpMbDR%S?NK})p}S9!7-pN<iBV&>&9;%xn@hgtU&Hycbg_akV<p!3NwHI-{<d9_C}~Ht!I?F_t!`s&e$Lt2xi?bE*P+Z>rhWX+P3Pa{wk-G27~kn)__|E4LkoQR{b8LNmMjUW`kRjQc^9_Or%m@OnAQ5;X~FC8LjTC9nVRbGxn?Dk>3~y72;UaAk~A&e2tF0dOAV?Ju{cL9bqhy#T2bP|ePk;*gj!KI45V{rUS=$3J=&S*5C7-WFn%nb@HrdXPbPouyu~)0jrs({ASf#%V5%&0^Nq@mQ`#?~)90830@A0emqY74XLLK=ea^SG>1wlYCv-ZuIX%+fRvcaCq3Lg{UZtgzL%rI(L%0E*O6la)R5hhGHdU>(5-M}0|6B((Q-h=_V^fJqD`83wvQW`buJc&UDjBGu)TyNL-xWzHViI9_5z(Yb$!VHgQ0{5;btk$}s!=G^2(-bGbI_>7sNpE<Xhv}(?~?1Z0zIOmJ1i_*hvj7StXIG*fWo=i<~!7o8&2mxM2sjvGom>oq-X065cw=pDfupo?K9C~M%{6H`xpI^K!CoE+wrVR-i{ByRw{wqQVL6o6e&hv*or2gvR?KX7%_kU<2~iy_HK&{o#fG;G_!1>iwcw`x!k!oY2oGW59rf^1p2(`YS6tTjzWvYVgZ>8Fl*Ifi6=58E=s>-w?nrbyHKckI#lNUu0m~6Nz4ek$uy$WV&Zv1DJA&SGkx;wEhm;1-($8J_fD3Ti6)+!WOEbrYx*#C7?hTCU*~jj{@1zn<|w5q%tq?eN(q0?-!$z3V!F`vP8OF^Fw9e7Xm+I5S&`DmVCY3Q<UN~}U*ms7qHmSZ7Pk-me<D!~5p5V2a_S%59g`sW5n1`@{P+2PkiQB|R(x!--eiSXBv#$oL!mC{mq}*^84#-CK%|PZEENtgIEb!$BGI*0UptC0BBs*hf|YA=bW`!A(qcj%BO@#6{V{Xh7E{%mXF`rmZpP$h_!QZ){m!|IahDs4+T>;#Cov}&#4niJ;+}{gZ4FLfhnSH+q!)x3FW|(CP^`WjbK+*m-5?h?Yd3>&uP#=yJJRrOK7anD%4Z3|Ij^Zci~&|d1xii2rjc&Y>kU6HhbTTM<p10>r)@}D<z_?!ky=*wxAN!H*ZjlH#?`6Kx-mDuZJ<npDN87GRmeDHOg*R_MM!>02|L^N;6(PwO5I+SBMC!UzhkL<BU<AqYGl=bvi;$tql@WFer}7FtI}FEa<==+ZNm3nwvBURHKs<~Ht5f$8wz(kB>ksxS~=f)fI>JMn~jY^4u>P1tqQHBE5SNFB`US`5G^Dn4Za57PPsXho22o7)>)-SrRM)<)oAF+yeAr~nf1-5^qOewL`~gDYT;FeG&yzid9si!oAi*P1XL|ofgUZ+)@4-aJFMa5AFj;>T$G=ftxkQjAr0U9L1eBqtso>*`I|FqD3SlL#UB)^KO*cANlBMN-4Ck&f)a5lk@kqVGqr1_%l~B~MwEr@4ppN@qN0qCTBsBr$KoRbH&kPG_dlt0>fRJ;vWy#V>&V0M?h5^Fmqf#AFY3OEs^)C=(MHWVjlRXS+DBD*fBYlm{dBfkIrFJTZp|r?7O_fPKBv#8aW_r%iN~sxrfTUrvn-{&3$KexH7FJT1jiM9z>kI{F6ePRF7#kpEf{IMsAgj|@;k=o0g((aVG$j#iG0)2e<7Yk(ixv*9nRJF|8o@)YrfJ6MOL<>YOJvp*m3PhdMO8TW~Z%<QkT=8$`BFK=Xlg+7W27$Pa{_wr-eybJD1U^Jgvj>&O)->FY*5}-(O^Ou9DX0EGeyh?yId@2rZ?ixSY>XKBvAxORaTDDU1=$-`v`d{ys%|)TB$zAKl)pnwLKVq}Hf(n7Sn;C=#PU02~?*3FP5;G!_hIX_%-V)Zqx1iBANyU@0O_5fKD4kT{}<0t6s10}TQI%y2^ht0hw!z{OxgS_Wm>GcAoMbtrb+krv-w=SmpypPboSJD}qM{Gcn`G2Q|v6<FNQDdV}opp!75aBNkCyBq_HL^{yr!9-B}0VqM*G7)pFA#(6Wn(y=~dO)!K7^DMA&--6>V9|+(`oZqB77TWG2E~bbCE9?`3O<BF(;fcsP#5y=Am(NSRB9X#$8*4<WL)H>PZL8VP03GwBDX^{k>+rI=ouAR6*?H@L7`cA=jx!)5rwO4u~4X)TE%~n=Edm3Tpj~hT^fA-a04TU0@el-Ue)sRfTUA~i=eauw3BACdloh^Z*dLpH*L<iv&&&*PUAe-pPyCeB`}iQup7K=KVFh2zfL>PGFQgw2!XaZaB0d^Zfs~rkjGkUoL|*-wGdEjLROqps3NZ#ub;*>A!?;;4lL1Ijo{c<5=284;f`QGR0I?+pFw($m_W?P-~SCNj6`0)q9!f!oUGqPVdWmNh{L-&NTqFoVqgT}D3(e(dwN?$xLo{ltARY%(Ju$D+*GOez8)YN#XwIN{Jgfvd|5d`LO>d~>D*t{Q-JRCUjcK`j-rhPuSR$rM0&_)DW+7D8F>p!gf{ysvl6ZXH1DcrKsn+4rbZv=k?4Bps(`@q-4=l3o%0&Ey@;jyj0^{>`%Ux0T)Y#m(Rd3??8^QyF8{ZKh}L<%S&;8RF;o$YoP_ncB`R?ma?OOZTKDwwqY#~Y$UzRcWJeAbGr;j9DDG4fX!D|PJC#<?yA1`xGRd2TNU=0ZJyZ4tlzfu_xCWD3dFosV&>|modA%;&zI>+n+<@(AGdK+!jbK@a)$k~k)Ww!rM8hDfDT>db*|Ie3=AO1+s0^%!0>Rxa%Y)wl7+9qCH)mYwwTenH59_sP!2KFsu5MzU$t-MuU|dG;AZTx13O_uP0UpEVqPI+7Yd7HnLDY=q?XBa>nu$1%Rv1fwp-M!Svk?UaJK6w#=3{rEM8nPgf^*UlU<9A;x}_8&Z9RIQrU<e41@uFrJDk%toY~A^b1G#qZ?J*wvBfa!BqixMx0{X8w}MryU8XPnURx3Nr8k>j;*v45TU7`(qPn^go*|)vF2PBYvJD7Z)A3n9|KZ$t*KT-0#67i1gpJW$f@Fg}uf}fhHP;MeWvtdy+|+^^d+2Po4336IRDLte&3R#~2a?fY-oM0rw0=rNm%E^>oF-)OV4!VOB|tI<?dyDS!5E-KM2G+dV$8&c<a4k|VqY?eg6=p8lFs*y)*U`-$@xQYjn+rC6r~KK3H_dYZO`*A1DzOssokW)_}~CkDZ7=d#eYi?(f#5k_-50EFI+*LJyTJ=Pf!gu6tVx;hQ$JyQhuK#F|fc&MMf+c)VAhn5o<vE$CXdvD#ZXFK)UrZ4SYG}J3Zr_lQoU&7wQD^jI5`0Qci{zi}x}eA4>uzt=_yoRdWNwddf0qshyE|h<0SM?yqCfR47lZOLQ<6z<!?zn8;;zwBNtWXt~q=3Nss<jV*KK$H6qX@m{$hEsNce1FGdfYEpR?$|kultDhW8QA7P4_@Pd<zo9_9m&_~U$<JEP7wJoSG8-RQ_D%jr(j*h4ojER)hBzv63ylZ+xy7rgX)XIl$Z(}+9v(+JWnhLe*5oUkrd*zCBo*a*o;|jPoPT@knnVf);MMINR?He3Sv|@w(DZ6-$;I1Nq8Z3zUYJJsD{AP_#g=8K#x!6)eXn1FTEmDAd7dQ)Cv|j8j1M4ULH^gYnlFx@nRHC2gsyDWhr*jjC-2Qq;d4(|&wG{FR$jbeqouKg&CK%PQzsFYd}HG8=8H{}HO84w?Q>#FOf9ox)#$D0Sd}(u7r#}QcMm^uITYsfnLSlH;)hiN0V1R!i*20FhaB>ukapd4-VMm7?C}c0U3(R*yED>6$7%J50S0aBLWR`YeLa}HS2~2=Q`ez~-;f@)Oa6DG;}ef$y;?n8<ak%TwH8ZX8Ju_BkNGz1^`YC<b(Mj(Y#TvAvr0{7xPpbQl!WiR>`Se#BI9i+pA4b7+;whMz4ik&N;)3ebyAyk7>{=GCuz&BBl;(ZQUTpX#ATvGgxW&uw#F_cllU_og8yWRs}36PFz~5QY;s*Fh(iZ3xYfBE+l^z^wYuPK^P?EDT@ye(c&UvRcrP2FHLBbLkSL{H=i|drzA@}|ae2|GvlK)@QZo_m>%H&S_@4Mdx1rF#i)f3RF3h0@qc{yu?(&?AY6pxBHjre+K3(!+UuUH|%!`ioj>oRyr}8ce$Ea^rwk`qdlR12aUW8Dd9LpKytRn?5HaG;RLpX9ceqFM@beIi?Ht*Qfz+i8>*ZWMuT+QEl8fmcr^s$5`RSQ1)({#3%{*1YzW&%GY?K`8Nb}~F@H^d?EcH^o0_FEJt(Aa8=#Y_epV-;NV#$)z1#=0D6rB09s9w7F7XHh<2kejZj52{W3k;18#O(+<!BnG~kgpjBBf_szSC<9BNpaYOs-QI9NQMmiW%8)T@g}$N0huR5o0lCZCkX?G@ROP;ZC}CkW1Va*<=sW>vm=@QMOb7n&xDs1rTEBFCk;c$?FiJp+EaUw#C9Rcn_GiQUZCJ44qgyx-fwrLP-NUZ`#=o|x7WVr5!bHQfdvF+WNCuDw(eLtGjWmO#D$H-}j?ZLp2JxHMk`O04u)zo7GNmXGjM@n`xp?084V|TQr7ek+b7>Oo?6ZhTQ29zC<ez67_H$Ba2tHsN-h*__ZoyOK8-~Si-|E`l$iYjl9qgVxm&Z7s1kd}a9B33<b-3>@7NXZT5}90-dhY1Y0!ejIEE@#r*U<%t2)R(J)dV|xYITLqf9Hx;{h4i<WrqIbl;#se8C;3w@tcpC5}qbu&np|C9|!HwVtAsT$0QSYTu@<RJ9y7Z&TJ3fMkz<B6c0FaxgM;xpue_jlkT0%vTfL)1o%veecxK(+4K4CcUj+qcNmR&0lo}2ZD`{TLg`eEDlXmy$gS*i?;}QJhIBq0ek-#B(NZUe39>!OPW?0*+p$#yDzCV*=5D<~2aw>YzFe4>0#<oHWr-?z_s7UA?9+!{)!e008(f*i<@H2;-`v#`;dkE%3g1*s6S=)Ob-*MLafyv`B_NWEh`=%27iw8x2uFZ_fMIijZs*R~6;x?wH#8%VS2=>E24^Dxdq5BHHY_iKr@m?qoHo!89l;xcy6OY)+-PJZz!nQf2T0X9PBl*-WdF0@%N=Z|X;yD!t9>X|I)L?omwBJf=Cr1WCmB(pi-w4#e%d0xZcDTNcNX{#b$&{19HiMktFdk;Cv_Kc^HG7wZ|TGfrSg5mw+ra4SFl!_gQmM&&C#c1?(M*h^rYF5@`tG%`}Zvqu0amuNs6KdH*Bv8xMM}smv$jWvPPt~8Fw)T2QyOnaBQs0UW0AQb6QTWtP3-iQdUklA`tv_1Ui*c1cUObh)D6mfOl60oQ3wS3p@HQrM6#WtiXXV6<>a#xD7{r>KecFGJhpC>OnIBJu<1W+FC;-o1eG*O>SDIsf>>lsqi-KKN1v5BL>6N4DP!~N^)DHs3QuUp<OdbW%Lr>C_1$a4@k(h^OZX1@-Be55u#D;05)!?#@e0^SNjRvVzCM-mL@G7MDk=%aKGQmnC1mfunZF<&Zr75V?^BNAY~;}D2#=_I<P_2{+Kw&g3AO!9){jXi*sd?jHI>5<pf|$rm&~dQ!8u#zY03!?f#zz{p&y^GSGNnE<o9(qc3g;?bKEtD4+1@Hs5kuV0(*p=yawexUwTTpNwq+0>-(x(c6Oi8@mC6*-<eclZA*WC?eat1DYv$x+MIm0hSw6*BsDLUm#+XsLK^?pRK<`%r;TG4Iy&0*CnWCj`bS)elg0jt(fqF7Bh-o@+H0@QOisyT`>(Q9k_t@FhNc>vzU~8^K}+`3iIC68w(kUyXlShO<m+ny~!B^+3o7SP(tkrK2R*HVT54tGFBqNyu`A0IjE(yH}y|?YO)6h$V2vD1gXfoi8JBQf@u9SC{QU^Io?g>Cyy{$Q1o=@#kb!__B&alUnyl0cnWaR+W5tUM7Z$_*RVRvc+IgU$PZEX1Yv_(9fw9MZ`AjZfBf=<vh579a^M<%N11qAPcBL$)nOFAzgq#hUv70;!hR6#q|jOg(V`&fq;B)zy1z=HlwucZxd~1|7I02r{}6VgsYE%EEGt8A>QKxl{@Mmt25Ad5welRdTECHUE1NF(YVL_>;kbV!m!fq8+7k<>VfCa@^fuzl9Apcix+(n;M(P-J3b=PV?-5m98>1Gg3sChcDRn0`GTY3{Nl8a3!0N~kM>I#hASx7qeZr#S0L(7nxno`Op)NP&(0f4iiO>}l3N5q&<z%@xW*EWqRcUMk_giyN5C94RRTCe1ih+52tqCjYjG);uz7}y+oxO-l_STPinRmfqCm9|QP>Rv!rREYEGKFyZxQ-bP&@I2LPHoQ7FSj<%^M?FekQ4>4@Z`5fMiZ0STo;HddNWEZQPc@r-k#T{a)+b3D3D2wT9FuXyGR$_ediCgDLUZhk%t0?_LH><o(H)cA=RN$r?h#*O~MaL*L#}{Psryt7SsJawYH!U2&C9F6u&F|442zsT!g?$od<205glPx+EX#iOBuFzL0M>9={E?l7K-WzF}$7{$!HfLtRFC{5PG5kmPTV)?(dwKEKCQ`Fdx;jh6-La?TYac4{86W|Mh7E18@zy^@ojbvwjQM+D=eW@;A0lJF}~51SZUK{QooQ)@uAp&H6PgRdePQnR`K%L}rR<6jiy}y{RgZ%xeT(xyxmgC$wZ`pCP1=$D4U}xBFeAjm|u{U>Nb123yS<lrHP{WpRn$#`YI6sRQCCO(`RUqF3IwBvX+JPHb7dfj%ntNyp(g4RO@IusN*@XdG@*Df0qHByx_V6iWAD1{SA2$i9hs9*4%^`aKkhO~2-X_urbkYR^JzNu!20qtKN5q1}EH>F$8q=CYJrD+jIV!9~j`x0&+<^yfqBFSuo!4IsZSqdvd&&-T9r-`h~YS?M8<*(4RC>*<r|9~JS&V#dnDBWRVJMz09QI?Ek|eP;0Xi3nf-UuY`kAea^I0LYE<)I$6SO$Q8TNBRv53d*5U@%qFC8yjnYcetfZX#H4Yj}Zy;Hr0SeVLhmq;=2=Y8~;tNOdkPTQ_y(;hZyXojaV$+884(_+sO`~!k2)^Y0lSoJsD70hi)$@jm%kYTE{Nw45s^ri?(q7WLk^U7>Qf&p|an<yR)l{F8jr`?YYJP%;n_strro+W0w4XP(?;eO`F2N^ReIZiL2~SoSg#XX&lTt6^tZ;&0aEuclPbQaPitE{cp5}ySPa&H|Ss7Ax4~HubHI)->}2cqg;>K?Gz6}W2qE?(t!FVb2$Zs2pFS|AV=|oZsCnwiBmQlR-K)}*arqve>3ksR%?HT^(az>?RY;UZU9cR^6_th*8L&t%;wBU3c@RE`D!h>G0x>ZcZie6Wn4&g%>}|R(FOkA&NB{{dK;IO&)e{iOvb*D4|F86LLaq2Ep@gse!}^Iaue0gC~)Z{ST_^QI+Q&=2e%90W`&C7NtqC)*gLGcJ6c`2CQFfq1Ln`eY~yyB(J;b}*n?}Mx7FR>9YXOB*xhQIxW8p)UXj*EVVf9eHG*&q>f#3J?t}*f7&X9iWUmeD0iAf6WcZ2a5h-lt=_Fvtn5OSe_pKnD!_m{*b5%?-3-vz(hu|QMAmDns=_4q%7gr`=U&&Om@Ru&PU#!SMQFFnASuTnOGR$>}ht5A^@oUJY+*S6Z+t~p5LvC7eNZ|KT>Y$ECjB6JL@i2wS>G+*y;Mv@CB907uzknwv8SV`;8|+KG&O_?oC?vLPamjqnKv(9}>gVkAEJ!cae8fBcP(mC{bMl{yRyRc5ZqYQ*^vTxnlG&S-UG;EGiPZ&r!ej}OA`Yu(>kKU&q;Q6@`#OHc*dPzqDTAmxZHM71%JgB;#_26s05q`u8l#mSW07cDRMccZ1Pul8@@et!QcNRi7@`FEIM@~=D**v0K)eWD*%M~HRoXW<ITZYgfEqN!FU!l}W~>-_&xl7Dp3ig2_94bmDK5`^rGDOpVSX?StTLgD*yI~3?6Z3vA_Qw(F{4r3^51bWm^{Tc44k*p3d33Y2-Bu$ztM6-nC^2mc+(j9C=K%JP;xWHYU1f~z66Z2vNCsw+k&uSW~NQs<$_?BCs5fAT9W*eK;q@Ti_I7?9NS4Fzc55nBgP1ht9W9_C&G69(?^$G8A`Ks;bo-6u{fQ3F@9<;a=nlZVMuEP7Jt>oySMWma6>_+cw*zYn!&W(FC<r~rKjkfwz`o20gFqyR31LKl)?{&{AIi4?Lb-R_WfNX6nQ<!|JLRI>zvUwN|EtFMgRs`cE7)jK77>R(s+p}uwV3c_j6#!IT(7PT1U79UJM=H?l<U{$-+NI{Bc=qVTB%%f^>q~Tl)!8SQ%WbvKWIX=bT8n)W%COv;1L859pQ11R3_>-)PomQNj+$^t<x0qkItL_0c(#)ksU;Xtz*Z62yDpwh{)PPz<Mq=KJl><iN^*P1~$8eJSGyOO4zLZ<$6cCEA`nx^Yvo#Xd|Lnq8mKX)rTa8{sK!N7icAB_WRs={@~L1tR)U@26WC`0fMwo=YvT+J;c8Dp7_#@gLY3w@8wMv_^BxTl#WnH9q7Guy!DO;fQ_6b${-!by{i&|2DFM&q{}>J@Tn#&|&QVWbR$T?y7i)!NNXo=pXDQ9)Grq?Dx~WACN1{L_3ny2irxWV;rgoEadq1fuyp%YZ6FF49zik5V-jBWL{l?1yFwx2X4}KO@ZG66go<qB0`c5BFwT0ZJuK@<#9U(|1u6(8wH;gW}E2L;WwyV`BMdSz>7CYYk`pS+>U?pw~)P~%oJYh;XK~n^TgUT1-cS|GOjmXg)K8^Em4Nks4PyhYSap`Hab9vORkppVHLzUP;UvWU8Q8pGV74+h~E-?gw>5#ukZ(vziBepdd_{6khI_tF=%F-OuJEvZwF}Lvx7hyt1UoG!%TD9{)G54_`}6I9_8_vJ*Jn0kTDtjcgYCtF-^9=B_t`B>l6@`C#X<Be{cRK2ps&hX-^I`?}bw`hrq3C$&DgazqXfc+hj%OLl|cJ;p(ln$E?~P_uP<ORSILah_4OghIe_46<;DFY)iaQW6X&frwWtd#yE^^k~`GlNMrk$>s`$yN!uUQyC+OD=(s5hPv|idT*z@rWnaKcEf+D2R1$0W<@=^K6^wQ_P-)8qvDg~9Oq81euPR=<`3lxjf^{AH2K$Whr@V06I50{2yOIkq)cBCE4s7X-bn^CNHWcw5?Y}^BCc<I!Z}u<u&uw_r5tuZ1lD<Z7^uHjn+ZGN_9I4+=N7bP0-rHiDLMN9bJ+LC3x(+uj`j!BN4w6EXJN2FJ#=ZOmIauXGxpnJA#uI>2%D^ndA{=FJN(zdW(n+=@vLSR4_C<0AtSvm~{<#4~6{o`B2PlRU!1$*qb^PA7s?->$!owj6C!Hs7T22Xg&4g-PbG9=pj1?GDK>cTQ@PZxC32vT4SYj|uf4qdyCwGg8BTcV$zAn+W@Q1v))g#&H@nzj9WXPNtEffMxeRyy_Ce~uH!-{m^Gql=ReG(U`f%4x#;jOq1-+rTR@478f8;)N^jpZ&{q}OH^ZRx_7Hps(~a&mdxX5@6dgW^va{6En_8CyrxuZsrSsZO3Qc#gapLHkl+Es%{!O6EfsVnwruZ%5#<M~(Cjhj@)Hu#N}C0q`VO&V>vw-NM$@O%@Who}i-jH&in5tuXyjL6(Xo%2#JPi3EC~W)U+G3z+hSdbn?(jf__Yvxpk(=Z*4k%9Gq^?hdAmmfX-3cB2Cl=z_2YGzLg761I6yEs?zm>!8t!$`1yxsWRlasVUlv|69eX1opmKf!Fl~<M9qt?ofD1XV6c7Tv!;ohNNS_eA?ZLGHG5u_2KPkdI@T$7J{}lIia!n`@=gn$y{lO6THDtgyp1rV5GdG9HlY-utX_p$PJm`>da958?>q*eJR(n)V&>7=AtpLa?aE<i`7bq;lV`&mi?#UlbAXP@UPWg^>2A}(<hoEheC!!2HN3hD?6EL!8#0t!roL1o>P%O$V0*Rvz7kZNz4hPd3x`|7;$Tr9TzjtDdvdB9RFjPo^T?-a7eKgLfxD^566}f2JQoSmntMdc-rERYV1%&2x-;0XaZXcsD{n}g5TIJ`Ug##kaxbvZb^V1`sNqJFs2tgT=VV|gsWr*E3$(!B4?^v3O2cQJV1cJHUj8>@FtQ5K%hf0pK&{|vtaD3D+8x`=|dg49e}Pkgf$^*3ge6G+uXFSBf4-*%Z6IA(xFGK-&yw=aBaaAWf!19*G~*nI?6-p6}|x&CstnDLC8Nhxv-q@YK?4=isD3bh)5Bhj(}LgG_jNfm(-^8>=vMH7NIjqU>=47u0+MM5{iKK7wtN3ghWBfb#{XCj3YMcYjB|bBCrA5<tgxh7J-Uqq2#axBOGuuU>5E$%ZevzL8oGE|HOj8v`pSUPzagvg>I|*$Y|64{6E*x^Xx67szPZUEG&Mmm4~Cp+GqF+)+>ksG`GHxOub)kig<om+cS=WnAg@tUUFh?V-WhJYxf01v7uzcWQe)3e)r*=mF6l?Sy`-RO{u(IcV`iFtf_C+U3{z!%{!w|ffnKbt3uSDRQb9^3Ok*T);jbwI^q%l%n~u(I}(2vEWIL~Vh^#RC^K2(_sh^`maM{9)u=h#b-}?|6Hxm9J9_yRu1pgVgdcF71R|saD3<V6a~=Qq_-soWb=9v9`mR^%`f!IbAJ#V`l#vyVOFJ2V%k_aEH-)%60%hyB|Fnmd$2iIhC`}-FTcmNZg6-0n#pU5Om?CyeXD$+H<D<|d66Dsh^jhZ+@NJPzSYPNy%F)B<fVOPhINAk&46IQ;w_J18p=-7mj4VC~zdxCy!qR|%)9bHXTa8Q>R0x6L8`@TI!81kQ9Dk8Dq;1iM2GUsY_%5ZWwt?U}Nx@{H(}=K|=e{R7!-35TA?0oBrVzJrJD--TA}zI~B;Pi*sD_h4EPoIYM=UYDL*D0PrWC|_EE1JV7z|SyvG7LVx-T-OSh+Cl?bqEtn+=*ng3>U!Ww~hg`U+dCxi2Gw9iL*v9ydkVDHRCv_w3qsVA?4gD!XI2eP*Bw3fK9=PUar4B2Re^!N$2BVUUOCkK#k1^p8wa5uiX(wd&%oY@r_>I~>t1MfGJB1VWTp$`MKIK>rwPa?h@wdVjVuVHp*SUl!f{<(Nzaw(M~8i%>H2ONZJzxg>UW%He<?Zvz<o?3rEod7*%p7s+THj<2!#k%Kj*Hlf7`-M=q<B+lT3f7gnF*h~oNp3{TmB^vUa3DG`WbgN`S?t0JBn$Y*U*9;%lOanS`V5?l+Sl)!1)W~h?PgHi};}2vUrlYWvg5%BtzX#^?BPvJ8#}v=_X*fUEgJrm?KZwH@0{As?2vVU2f`pFg#AFTts_iV<LQ8FBs>?s%*Fb0a8!|Z|hDNnrVzAQ=sCSbWUV9^XG_j`m`b}P($sI*6@zk)S_Ud6VqMsa|P!5Hm5M3fukb_*jp_x7-waeSn>Dv-A&O;)*X>T)zs?74F9c!;+bAGkg2|>+aBJskn8JBK7-TekBO)>axP=3%>9!l(n+GJg~coeRM6o+2bJyC?RQ;O;>#cL;4LQ$vK1xz7ox}}s^x{E#aY|&}y1*)Q89$pfjeaX+<GfvEkXO1w(RP1M}OMNdd{pur&dGjmok*%?9W-@N(@X0cUcfueCL@e#ym(n;$fOg>+zW0ybv^bYI5mbG5Tj?emH!>$Xz2wlux<KpDhW12_tBV~;)tx!!Eq95sPH2O4BKniwAkDy18|CwJkQ@P#oRI4PK{;~a`vp|$>n$9b_ZPgi`44i-kR7OzDw_m)CWXk1>_)islk*1fNfH2s_or*8`j%|=`Rfl$3sXb0`Q7n>UFxzW*Hh7gVwRLjQpkX7cDj2Jh6saAZA5wyPsjVd=lU#E!uzD8_L<rc*E{O!#U0mAnRb?^2n(QuO?+kA>T0{pk;e||LOX3{`D8|^=wee)L{c=MzTGjI2BUSx>JT6(s>&HOU~&uI=PWW_l&jKgSFUXr+9@0imJnA#>xH~rogxh#(*Fav2mh+i8(ns|!*!I7%rQ>}HD$a|TyTE<Ss7p#LjQ_~=DuIN@TJNx>|Ov2ii+y93++&Ja9AL(rV#r1hIfkBtU~nPupOObL$Z=8gpT7PRYiND5Z(K@mVsXCDDvhY(v+p7V0a-foT=YpXafb-w<otyf^=On4~W*Pg3_ANPm(O;WdHwHscX@wC3Nz%xBn36r*e&Z6wD`J)1NhsD-sAUjrQof&pNJ5<uer0@e*`s3_LdZlZbWjZ>S2eF*AA-09JzIs0pFXu&E17_`@y=$Tp%q5Wd)`1NQVWI)Ria^v=;=(YYHV7dd(@NccxWj)W@m*eHJBg(IN5car=)FvoEZ(W8$3J$z$w=Xf%{{9h2ummll1GNU8~mcyuIsaGp6SN}CBvp_`YCgSXtJ0WMMtt}_mMd}Z(IYg+D27H+G`a`Bjy0R=J<9W^Qo(lT;a;LXU#*ebhrQpYT)*?~twB-)EaO$FZ`e;QURmoCtZ%C>hvF8;K$#AwodxLd@xM7UOqHU3DE5n$od|XV0hoZ~4zIwqp@p>=tm7EN;)H;aT0s7kdV}s{&Sw;gG>Ap_)BY#rGT5v*X7y-rvyI@;jr(wzqUy$ywy}CaC<ClMkME5vN4j2&M&}ieDnnS(2HC~P+cR#6Ddi&(XQ=<$hlDqE3robcD=RawPJ?|qZF1fk*_GtpZ$=;lP9c~=UYFPsiK*TAlrOPo!P|aFjHKWgh0lnl)dEUarD(uym4bN2(8p;nQxM$ksV*S76z-Q||!t2JU+&rrDGL30xl7n#p>RKR|$lHhl>J>FQW+RpHi$bcf_|Z~jS%|J~pKCXEX5U_@P1<)`zZwD`yK25GZ6>LyHYkpGu!QmaNV$p{;Q}DS3U<o}{XS+ptkH*SQnOqdtRnC=FQ1#fBBJp~*d`xHaq+ug)~dL3SIHmbkIMMut=}A43-T`@<)mEJA;_S}&JLGH-CCdKAl!+B4>}#XY1ln~?aZJ(yE(LCkmC0HqLwqe^ISZ2kzY%#l@RZsPZ%x4>@1_KUuZ@NecsbB8Rt}lie{<w2k`QXjCotqT@c1IRQ(_$<9$Cl<J4asogm9^4ED}lxqJ<&PNX})kL95OgD;nx<vzW6V7c-P(}gQG`0jJ%pC%o8BK~~iLT~ixCOqX#a0A8w1BBP`WnCGT2PZ^1^;|1bIlc^~2C`4N9OEEC2kxo;mC$mTcd%sayjM^XwXmkVS`v>gY_f(cg{`zvVEAt&fjW`W810BjR89fO3eYE3h<_XzIyO}8M{{kz;?Z06>X`8Q2K%${D5Wuq+tkRh5^j=KB04d?HDA!0LofoPz<3R#jqnYv@rm4l0oH2(NS<5!OQy+gN~n$-qEBO3$K-fEn{Lm6z-Rm~lQ?=J`iszbQU-k`$v)D7kV)EoU8H={2kN-QUl^oLimsVzv>Ln;c&}_Eg*cDvF&h2;ssLTAkZ?A4tajFq<XIXdfh3Os&Xm5FEi`t!AkafQMu@bQ&kYA2K}jrCn)3TlvHMjealc~;GaSzOzlG$3-t5(77dbzOJK#R4TNE3#b0yKi-#q*XKkwGy@0&k`L~otu{~w~uoO}2ZR6U*$-+UvPF^Zo{vw>ng8gekAv<$&#L{RIgfzxDdux*DR@<fiuK6Cxd1KQD&))p!dB~oxl0${RO*M@*};QB6K|Dj|KV9B1dc%U*!k8h~|(HrR1GcndjIIf^bCp7C64+?M3=QHCIk9O|n=GJgx78u$A1qpU236}^1#f(rNp+y9Vx|hRm!dyxZ1lk%wLZH@hB-|o-Ro&fPns+yzv;<lcpuDiW%eB2H(<Ym#8TzVdIs31N?Qc1}T-r%!!1C%S>9u3V^}qhrd7Udb>Qo`K!jw!HQmy3D{iS3&I1orJG<cNy)tgQuHof!CfDAL(ExG~CsvN-kZiSuZDkCO?GzN_A)Oh8k+gf8Yz~tu<9d)^w?}#TL;$u|=Yt4{3v2<3ouX!kvhLXIm4S0F)TB}%LRzpP!m)e4syovecaV)~5!_@kDp8QYx01)k<_eRI9HhVrW@y9+=zXndx!M}wwYHTAih92Flm+!wErV_;s%wd+$`76FP9huAnKMQ^AUuHkY4`x!8X!PA@GH?QEG~J~FvlcS?b*%|G<nc02?v0pM9<M9+qIZyL9!>*2JqI%aPvwgU{SMo4qD*)giYTU2?l9MsMI&!R%&urKD_&E3PZ{MUEEzQOGGU99g2qq~g5wK~fE`bqJ0SNR?%JRW8BBT<z5!T&b!?RzS^Uf23bK*XrmMpH6bI?<87Jq&TCquxG74%C9v^5v1kJ7F+o3fL;bYv9Z$PQzI2{`22ByHwU{YDxx#gFNAVqum`Log4>W12Htwen*41ndJ5mo!2WR}HPlpsYO?Q;gTppKKe^f<i(tHy&bV;6kU#f;l~;!+v^!9iOT?hpEHQ6u<_13`(9y3(x_ene<l$fStKh#B)hF`Hz_QJhWxOu9<VbNR$pL76u}ug9;*96V<m8=QHNbAkKe#XJ&=$FE|xzFk{U_{yW;k<>?+9u%7F&BaDVRNFR%ly9F0vf7E!TIrX>pn9j$D|Z4#2uq^za^<-}L$8-C`;Xh438eu80uDUXPmH^%i}LS+hT)Xb@~Y~JSuE2HgAW~Xhml4kqx!K?De*FZ=#?!F$-}C(ZSI|hQ43#`(V_V}wG)jh-N4l6E<4qHjmnH3_cp#8D-H4EjN4NelikBP*N9b#{(0-#CE)fdE)GD1Eq^dLAgrvF!L@C5kT8T5%09FaJz^WxT)1~%jm+>Q;+qOke!`1n)Pmy(WWyo6Eb5U;M(L(VlYa6fga|zX>=X$vISFJ|{4aE3e6%}}t|@VoP>#wqNlNVa7Oli1Ja$50apJ}S2a!aI4OSpx4EF%DYUbM(C$wCJ<mj{mr!Xw1ne2CD62Sao2w{`qr~!f}00_$6lOrBMfymX9f^d}+C8&QrNSB^OLdKHhXh&wfIIA1=B{sI;&%M(imh4_&x6*qCai{PmS1eJHgp}@3OrGNt2s_o@+SseZd=2HOeoPYEADzW6?x!Md-LS&^^dPh*)t3@b95AYQd`4ebp~rn-Gn6(a#$+7q_^v#Nfl^MPzY=khlasppLrm-KMB9so?8$*t9g@wKozt=O61BS1QZ<Q10Pr#fY@fz((}?#kT6ft3ZJrLyD1wbTgZ4tH#FxDo!bu1`wL#HXoXRkxJZ=Y6ij$QH{YTAiw~ES<*cN<kFvZW~^<>&krw_`>D}L{$<$W6~Jm_sadmjAunUz5#Z@AR^zA=ZUFVt%iJ!H{eM`TBVrb<$j^4&mfAIArubB;9tQTRcdzjoBBhl(01lwVIcm`sRs?w$K#K^2|8y&T@bpqZ$i0T}XZpj^Z2#OXstrb5z~ga^O}W3}Ys=FhVe%iu&qlAbWV3S5D|jB=SY;-6iF&xT3qOtJ{dP1`s8o=Ri$u{imt+PE~&%xr*dRNu0fZsvY`Rk#%Jq<g)s67&E9zp&7?lW&?fx8;4^)AYFP;1jT&5#+f1st3|Ht5z7Q>iqJdD@zs@9jU<X;bIp+ayt%-ghr~B+<dTi2<x`ig}KaWQIb_T!L4>nm4&o_7De+l(J5DY4HIsXK*e7%pt?n(8!fZLYyCh{cZImVD9LDMB5SD8zYG#{=zih0S+~PBg#+m4qFazZ<%hH~d-?XWvho@6TrMw*#9xTpP)f}Zf4q9y^<79P95&tPe^|5%c596U(8$FTnz2h|jgpDJ9RB)Gv!*?shFe3SUlg`WMR+3ZH>UzQ5sb;Ajucd+#sIfV6}`Q%G{X5=FaZ5E7);>(K#N~eKxBfo1mdDL0nY&?mqz#r>$B9v>OityW?;THK(J2GvTb$Nra}HSH8%tTHt_%jfs(>?GEj(sY6^0RH^@O%IatdjTCy69ST^8AJ6bAhohE>#?4T?rnrN&h1}sdn0tFqvwVo@c=TLqY)xhvCpjQp3d%H?RxpI_}tokH~j>XMdnW>(iQipTQQ$0kbsUX0$Pes+T=n-br2k>C@S^pk22lThFkx^fS7F~RCQ%Vf;89_Q+%NOxS_TB!&O@IYAT`~8y3Xp)Kcd-T~s4r>FsaiibqeF%0LI;=&AD>cfT>L)KySJfB>JjK#$rt<*w#W|k-Vy{XdH3l^JVC4}uK`cYpfw-*3@`U}u|Ls))7ANyjS=E;K}E8>`51cmB6$UzybCNlW1bI}C>vJiDg`nBMm92Io2s+)oKzf=kck5gG|V6}#pW|y!h{#@Z(t*K3-rmkZa5Cf3SPCp*J;u?PH5ni_^H2sG=CE(#+<9uuc+6G*EhRB)deu+eojGgl8?+39VmjJ)!YF5+=e>C)kE`+Ub9nIRkrOf{ip9dUZCt9kC|jPa6_T@^T<xMv0O19qK9$msHJ}8c+SH_@mkKX3V|fv{t7gCNIq}O5U0HL@6f!lc0^~VimWiSLx&mrT=V``;?;d=)7)gtMT(wNl`dFkcEYzo1wJa%%6#ez0mPaZRs)a6gtYx0&h&`4jW2v`Lf*YdvJDEyB5Xl7{g`R(h8#VeVX@FaWy4O>8(<nb7xL=+*X>e=CvmQ~dj-t15hLU{*3mN-GU6cbFni1zLl)1_hL-VKU4Z1l&1~e1)F>QXwOsunq$*gj8&VB^?KO6P2@#ufQ;~O5)7Zizil+ZZTck^os1Fl$#=TB*MnmD=J|&wkIUJ*Xvvkt|q%nMFaOCGLyrmd!cYYct{8?Y#n%nL_t>DEC74zJAnm|evtKOd)m`ht~Jb^lCO$S|mV$(sVWqAy0|0q$!gFI?ifT|L^u3t3!QrGa`xtG@4CN9swjNg5q|6O%d;y7EMjg<W|J6-XwjMERUSPeQLyE&j^MMnK3cW3kdW|M#aQ9|U6RQ7tzhI?~29D+tCmQ9Nvc4)>pR*J*r7>b#hX;HdM1mnC2z#%aH7k86$TNS%vih>1U4IIW4-hOqs-J3Yiw01L{o|9K#oj5LU7vT(&AXGfV$;)H0uw#cwykqR*_6gElFPpO0okQQ0_TXQx-ji070Qpnx5yM|OU&A}Y`z;{0X8Z}-Yn~C9CKUpQN%tL?W;yto)0CUX3-+wz`ZGw)#vsZE7uqn@o~H87{EK1RkAb~grKb<o;>oAlKl9C#+}&7hSkrj0pjTpgC{nk+&mkAO(sKekIB*Re8w%>vD!(x;nrCNNLfxe9eQoPAJ`nASzD>PM6tYl&9JPb^MCrLq`O?9;1Qd2)z%ec1e)rD>z^|qgX1i_DFwD2dp+cuqlgU2(EcKb?QX23*`^o%uYljEhl8y5cB{M=imtPv}PmqzxW48XCf{I`@7;h}_y;k{EE2I*cc5;x`flTlCKX|^c(DT5^DAEY@??1VqJyrqs;E;r#0NjBjVZD&~_dReYL$@+JsGb099|>53DXtZ`CLJOf-_`)ASPKe{cOHg)V9#0-(ls3N$69XoS?Vo=9;mS>Xoe&G-faUI-QjnryilRi#-}0jfjLh<nC%Q>AUMY#OifS*zg>qtf1-c~L?;CgE7ovV(|6=AzOs2MUB<i4EW0trT6<KtJ|6|g{6=e|9C^ShIEcMzeU0ETn#&?F)HS`SmF6dlhP~{eiW1B91tf`tF-q`KLUPg8ly=!qTCp4S0=u+0tOE%y6oXnRQAZ(5gXVuj)O01LvAqy;ji1OC!8L&?9J!NQk5B`-UdF$d<?N_$M}zeiXOZ2ge3$HP{g$D5sQMMa45SoJcMyU%0}(WpTD`px<gMlPlirRYL$Br)X59y^*V=(mKgNayfAb51UavbTZtpVxlNqvLe+L)}?ljsPZpgcspx+}D5GQ<t^Iy;Kj|gm_YaCqUvThL%TkJb=?C+Ht*L%>Qd+bOWP)j2zaMKIjEMtDA4KaWF31>mEC#Oa{$6kmQ6up?a%mFR3%doQzFnBq70+Y>ZVr7$Lm>Ymk9j0d$_(4mAVS~v!t*<DSb1HE+=VRDGAikHGLE4Ao)+e7^{>mGSnp~cl*@CJ{T>MrzEa#5H7hB>sn3+j_zpA)lLCEQDbBH7xIy>4ZLyw!bpHwGGxF0{r1=W~Xrw-BeN{5}`U+@81UeAEeOk4jn?$2gr8x-_jUeh@Nv(EnLMt)e~3F}8fu!Lq;VL65bWC#}98-E*I#BciCY9W6@+#g16S(b`(_|Bb0g&VLj&iP&Qm;=vJ$_n|}WG2yRtQaFY8lm#)#;(wSTA1<$Kul$7dgP~sM)_j=B(U^xecp&vjr^zzlDIFO-l#avfLW%Ik4_jM*e<#$?FS7^&>Vb%4HdXX$R>?<=@K1D^chM26Rp+eo?7xTn}uuu=YLL%Gv;=m<X!-RI+sL8$1<#nPM$3L_co0^XXH;-pM~_ZE)5!b`XjMXi&I~z?O$SV^jQ&+!eX#*|CnzAx$n@NtFlv-dE7vY3AArNAL#1F@QUKsScQyul&pz*K6M?Cz`bl7ykw~hX?xV&>ZI+&oN$mL|FOsb;Z6_+q@dy-2^visqu0z^%r8r6WA1B-09l~eW<QK4GRf$&YKW9*<mFP5ompXSK(I1+kXfs#nSnVi<|4yv$k{Po>3&tTKFq^*=>_i$Wsz@r6HWB#=WUOpR5M%$SA<SR1YwxH98e}Og~tWMk+uE52vC%n4@htEN-Q_%)#R3r$3PeDJ1`irvebf_;!6?F&Z7A!L#@#A^xr&HxAn@at1OyA!>>vlO|Z|qq*zLSFFQQX)=%h;_?_-&Q7#v>7@U=aGrLbg$WqS;@bkTe_<wpPkzs{1jl$YC{JLKNIxHH)25oqXc)n-{ceIqUq}D!Ohj%v^JARq~2h1{vnXQAKa)1@H+Ii23son4&UD5duiXq1j&^F3^H&#(-zAis#JE><RzaiCSo@YZ};9>~2y>G?$KS*6QwREyk3!D@@KCTFWO!~e)bTo7sxke_#WAKjn5o0lVduJGtUm9~0YaNR8*gLyJPD{^&Ks#nB-^g47(7Jw=eF`4YM$x%<2MQKGTGP!hZRv)eMF-!h2s^j0`}8Nnsf(xq^-1`t=RZq2z*g^cB|>947-VFD<&yg=tmta!p(97Uy0{qa(F!%_%7+0wsgurrF7{p9ReFTrjCzv)ZBS|pHgHYksiL2-FVZO;QMnpZ*0Y;f&EC@miIyh2b~{IPu&lyaMBC%3f`t0J4?3(!A@tRTod*VJ>g;p#6Bk$m*0|Uj2(+x|<PQ_}x~~;>N4qK1yoK?gsw0S#{1)ciaW(C77G7Uip0pa8Zb;_w_P<vXucV>|Q!K%nGZmQ_&aeoR^-sMk3@~l!Uh*~4{eH4wYfF|bp7AbD0;RHGIeaoQA*>?sj@uf!lffl@0N&4J^g4|l1v-+t6X49P73ab*myzny;Z0%%JlJi&ShuUq5c}HtUmK4pkyL>OPymm$IzM(f_3m7hV-cx$OlvoRHlZAYDC0<fj%)YEXbvr1Pee9366ozLG^A8&5!wkmpcPn3?wJ7!$F_OFr$HVA1DZ-*u#!uhuos3pNmOOq3hnmYg=Y0%5So2t$`hEz>TDAV0fj47h(5+5m<<KrTyaIG2dFt2F6CQpG$tB63O>Wa0UGQwqqp9k*&KlP6XU`0H1tMmmSI*-vkWKqE(k9L^gq$QZZQDb8UuzO&!CLC%Xb$d&JkNuW^SQr(Ql;EXli_}>If}DTVPYZR>3IyAS*EN<MR<)`gTKkA#10`q|Mn2r9U&wk(}>OfWD~uZd<WaiScz5(98`s`0m^&=eQQBYJ!BN=LtM{fC!I=m^C*^gOvv#S`-$>i8ww62Z4LE_&zHgKZ7MPtYZoHAXl+B*;CX=m`I4f38>#9T_Jm-X80Slfv=z4%rEcx1aCtmelYPlYjH?}M+v(rSL7uI5MqO>p-x@XI-p-H53{}rE)rSjg3}!l<i)&*n$S-$wl~{G8Fr#HzbRPQy1WN;57LEw_P*GrZ{N>xOjn3)i_E{VA(*bFGjJqQzD@Ay1)VDa^(V4-4_YfQh_!WsD<z89_+sI(deRz0m)(}V*1^)J6*p&P1ih?kNglH~VuU#baZyl@jOx+T^s$4G_G|2_B<^Ay&o@#p>JsQ@UNImbbZg)lKj<Zq{xu!nj`R9$13fiRi6=C-O&B;7f#9O~%y~Nk1GrPpFL-~YDNf)d{l5gA0-9mVo&lm$pxyjPuk)$~l3QuG{?Y~5dwxO7VG2qmaeh4z6jh_~BpjJdw!^tyP>NPpy!REH#d>kJHyZc{h2z{h$_@uOb5b=!d(*coyg0&A2`wvy2&3%YWF4NFT^r>hW^WuqsE$Bc28tkgOD4m%xo(Y7FK^$66;NDb4^J?4DoN!8HE20b=Vl@OTc>S=SexcsF*tI{-JDmtlmawGyzOAM$>bN52`n<Jxxo`|M-R1Wu0pXvK8g)|j|8Iw?`e^J5-H>VMIT8B3CELxsE@~bx2Y#gqP1%1&f1u#KuyT;Z{FRzlKSSFl*wpYuKZ0vGzzyUmq$IZ{{d%boue)Xz})At02|M&1%hQQC358q=8OtDb4xgL%=WS4J7yo+>GMa+O;+O{Al6#?H^<*C`yzvue|D<4a+=pv=6`mz+Vj7;Kk&7mtClFLa2YqqFkWxBh9{5Z2VKzY6@ky4ZTKKsd^P;}!T9uH5gWePgPayDL8=yG^_fXA@FH!~HIEApXA9|rTI5k`nq^&p1>tfRkvw@n<9SF?>sb`^63>|~@>Q(l_et1B1sSW9p*$1bWLwvH)bcthI;KBE(*@(1rYOLcrrkqX^8l{vSqORw@LCxPnb8Z5Z*1{_wrYq}iFu?@%0r&bDQXLrS-H*Hw36_BJCz{)+S#|Xa=V|uKr}h=3@I=9k%45Yy3bs`0<Cuh?=b38$M*$-GO(j(-N!`ODQ^1n1tUT4AP!0+j~aBfg<;S#m8rCvj`ZHtb7C@-gDimVd_m#IA|VMJ7$-W!6}sNMatE+{_H|Fhn7rH-6?cr;1Hn{urcu?LV3^~^Xe1Ne2qR8WH3C`n4|hQc@ng^xRb>&ItmQ3YbSf|kYXUSPcG;u1>;6c^5$^B#dd4bIF1DSql6VyWvg|z!A4S85$EV>Lwba9J&(8*#xSAX<RdtKFbJ1gZst|%&C4BAW=zeqs+0ACv*J6;siFb>BTZp=dej&e`Sqno|mce%n*I;Z=@D~FunB~%-;yG-(4%!)uDjj`oQywe}{Uq_L^>t5kXVT&@cUrD2J~_bp(eK21<t+_Z5YZizT+*M(c3L3JD6F6dRHNjHC+$^J-L+vGu^e|~1t%VSSIz5fs4wqDR6ppG(W*U-<YJ+9hQ^8G$4af0VrcI~qZeIv@fJEHMRj?<QHYIQdq7LoQhwOy==PDmWaNqCL^ar%DU?%`h9+os4xa<O<$6|Ibsc}&jkX4wsce3iBqCjBoJ7{IXZhlVC^qR}qjG?L2eE}DkDs%E&K&}hO49aa&~=<G5WvS8;X$HhF?fT;gKhUIH2wI4R<=6_?m@iSIG!vFtRjucW1;=&_<_-CDG=DH18(u#_bh-TNGjxOpraftDp8!9xS=Qr{*kfO7BB=kHZ92Z?w_8a-|_RGBbph&LLn5UD0DV*<;r;n@Xpkhn$X>85EG`a+BRPo%w{fIR0Le18ErK<Uf)dHq>xn@ffA?IXS&pCSc+tDFKM@Wbw-n>Vji6^LG=VO74k&4@rd=*zAB=r#=GSv|8<Su5k|`DNc7$N6BNN*S+Oyj_aa<iR^WOi!F`MMJ(&KsC^gfTK&gOTc@dA0F&d3YdY{kbFqn`B_^1H8Vjx`wT>lty$Ju~Q0~OB?7Ikei_2~B`kF9)>I;sC$ydQ;IJZR%B&3vOw_2-kzCeO3=?kh8}Hr&7+mpp0OP_huMtT|?@w&x*p4jQw`(R&w;-ceAd^vCrGNMV7%u~a?5(nE5@T^ll3L%C(V5|nlS3NuQIF+VDhj~!9`f=pv!8bPp9NcahSfGAW#z#6womck`IUVVKaS5EZ)Nb-fnq)Z!~^e0(&2sj$TSLQ^++F;%AJM~uyfsPaEb8<+>^%?$K^?N?53#s9gZ}R4(u}CotD=m~!#h2y{V?KXqOjvv({*PoA&}AW<(AH8k&tEV&Q#AjxqTW85xC^(V-Pf{r*E943kiiWAjtWl<6acAG#ogn(C$OI_oS>o0P|Ni6EN=nKZyZ(O5kkVgK7OOrL}{UU?e#|kQvuAMJbA!1dk40a=Q70UqVz1bLcdN!I80D+1o4z0G5|u5v3K0#f9Cg(lT}s~*wShESh_C#!I?zZ4hJ2bi%@m(u;6ikN=M&E0UDgyFL5B4=(BE;pi}p*IvZ6U;>_xzCxC6VHRS5l0emh>%P&g~JT2#$0If9x5SpuBM6I9?lncx*B|t)b<N8HrFZ*oZ6P!z2+1U5M_=#Sk@=|p45D4ExycyeYPxp*535^oBZXNR*oR>J(+{y81|5lB#xiH%UaI^yVp|THFz-O5?f1uAI8$D*A5V?Bfm;1ekeF1Tl{F;0G*-+iW+U`4|LEUkFuhRNr$z854npk&G=NGX=+n=z<x*t%QN@>0v(OA^+>~K7R`0fxP;s73PQ4knpCtE|)Gm>6S{(#u9&Nf<q93TM*2R$RqmvCbg<ha~o9)Dozr3*0Vob5m9*DxmMF>1$aL69P60yG*v5Xzf1Y*cFjY|b&v-1CC!G*Qr5+b`-zXABZ6cD2b|g|(O;<K((rU=A}i%8>a2qa`gabD`@r3|%7<>8aTqINs6pa^Oq*Loi$_06)@W+C?BZF~HzNszs6<R^yts5EPz1EFYl>s}J&72=xFfMIfQ;Q*E0NT04UtUSItK<ZzmGJhSRHX6=j6bcdoGwJbgnZj1*!?*KO`ZP>biPQ0>x)?aHg1ZWGx7jh7nEZ7Lv78Y>JBB(y(G53J(sL||EoqFj7_F1~;*o+vZa+vRIg&>0IKZ-+RI)MrWnW0`jc<UeazyLa)z?h%AOy61tZ+6q_B8I5scFgd_-@I6&(NZ;PdLgPcBeQ$OHOF18YUTPW-Pn2~?&_A$iS@)|UUT%s(@k@)qmMZ2iI>pQMl#nkIHo<yWMP+w!(9ma1i%qGy(3@nwnHhWU=p@8Q&JB9E2<HO*S<)xS2kpd>CZwMG~>iS-T=5x%ig^f5+o5r-y>3pFnV%miajbV`Cdiwy}#MEpI8m+;B%sY@+MQ*MiRjF3cg(kNSMPl9e@l@_lL{+EU|;sp*wIX&->Q36@{lWCg=Y>4*$1AUf&o4Y%+85D1kI6V&=M_nC&U=)edA=#`7!V4RfGt5NrlT9Poj=K?OF0(+O=+lewDlMz6XAme}y;ZSy5UBTvkLE>2+UqTBq!iuLSP-t0gZc-@E)2CEGknUckRYRUug10O#=lAA#Ne>b=$f-W-KI&tKd;=JyQYp{I;dv8o=9&_o$2=u$2xB2z#VXcr$><K=2eoL>g#rM4H^H=*?$UJYJqxrx~9O48dQH#Hl#qfNdn*3P2E%MbarA1}Uc-D>D9wrg^8?%0UwIp8JTad@?eT-g;s;--yrd$rXka~(PvQ?gi^mkeDv1NB~!_~UUV)3Y|YbXQR13n;Lm*c1h4@k8K>A@l&;2S!or6`L7RRHMzZx>z`eKDVhX<4QA=t$-ui`AVPoV4;9uwZMQ#>upq{mbhKvAcHC*3i7RT{1C-C_E(#2eMLN4>*q|AJ42x?)`o)i^|K0qvn=_weQHn6>)A}6^@*tYX^8Qh5xy$vD$(grUG*8iI11^6mGO-Oq7e{ob4?S!*f02JC9k7A2*|KQX1Mooumd-%SV}f_p>Ba)Ck5r5x$_nwBiptx02#c0jPr|yoW+lQU(@bb;G~h8Bp1^UN@PR=Cx(>;{*>lG+^(r;H~gvB7c+QN4<wWC-JhcH0{l1a;Y)KEy&#mG7n=XW@)r7XI8Pbj=;u^(Kmb)9e9@Sd4W$3f5s)G&@$v9Dl!&eH)>p&^UzS1pZivPSu(zyg@<E<?o4IRz`7VGiRJSy0-w?d#m@@@IQVlEkE?xvU&hWn(PdgVHDC+!L)No8E>Z>Z?^#Ykh2aMq9O0Hq;$!lyvBJ)d%k6DiyBN$AcsA@|JM$nQd9kv$E1TA^S)b9vgaY~AWXE<1A(#>}$iK#Dt5d$|6D$D~S3w};vgxkAE~4Qhxt^ruVkq3p+@WW^VQ-$jmW0#$?y@K`(<SaPX2836A=U_qyDuU=d)qawkk(KC3BawhS6k|E&KRDq?ay@|1<#-^MT;|@)pqtAcM66Vt6*ExTNLoTKs5{=tr$6Co;`Cck26)=Rou~Q21{^>)}_KK4e7`iabbCz3uen2s@}Pbi<={tkV1aHMqG%0pyR@TVGfJV;a?(4I$+f@uEh|?wY{VKkT!~I*4UX`$S+!eT<H5fuIIisqcrT&pfwmKP1gJ|JE%eq-BA7?8+pr6<|5rg4CWg3@`h-(jVCCh?mFV5?>x0|f9xvvQkuNkA|)1wgW?I7aA{Y@kc-TT``0Uzwx~yYOpuj{e*VmybG_CV3sR;e^tu5U|8L<-A19tH4ud4?4`A_xQ;FW2PuLTVSwv)3cfT*%rd1F~G?m<IJEq-gaBKbqW9ipAE_oMt8k?Sa7<o2TdhK2nL)J>;R^^K1C}yjyvZ;K}=8?0aJzl8gwsRC#(a{CW8nMA>Q?tz_jA^XkPWKEeVVKq5pXVKKPvNCAn8b%$2RMO<*Mj2Y2cbZE60<64h(kQq$+cf?e#DK$xb6GJzGm^@vhitfNVfI&)<l01T$&Sz`hyYUK$I2bK`3wP(!i{5!a*E$K^YgJo-`OP>ocNqu{5aq0`}Nraj^b}z=szseo*Eg62=-_uQ~Qbs^9lHo5Y&bVLU*pq)baGG~$r0LguM*96DJI&GLzWbd4|<Gde6wJP~J_6#5H`=95!@3+Jc{YcOkz{$4?H#zl9<T5E&l`fT+)-!zH1-Zd^zc(u9C$H1356+qQ0<sB0_l_+GSfGHlhoCXlW>tGhts+tR9)r3BkU07c^+uIAuJYb{^a?sf~u_<B=WieIgkRk|(xhuL#vMnTT|M%B#9)qtuU(3@Ej2|{}Ri@3+v(~(JEJysL_YpFhb-Ma|keq&_zays(+9PvOhm^qULx|4p^i0sCk>;od=m_@>)V>)3*9Cxv-I8oZZ3#A}sKjgnAQk_$<U8;SLV0cf$oAy%5j!-o9G?LP7bQ5tZSCtWKzsrZ9tD#7EVnyWeP8IGN46B#C*u_xm(E3snt?z;b_v1Mv+;{dl?!~09-2310L{1<B+%_E5JytY3H2p{RX-I&Z#YBKmq@p99)7afA&yvC^Y+CaC9$(pP>@GBO#Vw1Tcy?&2?Cr9yfPm-fY*{EEERoxP5W8ZFhLLG)tDnfCi3_@Zja$v0m0hR6v56glbl~)L_N9+bQT~=kPtu0ifo@mBtPsi(||?rCh5Phuu4J#iv?>9w921pXNUM@tq=prpcR5pYOYi!nkRZOCdk4;Bl=gn9i4ILY)q3^x=yZ4M_ph}sg8KU4ScHQfuuc7q{%qxWYAa%J!C)trxnoJ)k>1&ws4ep+s!7m-J<H~85-WFl#1XVV@N0=*dKtX2aL``WkjgjED%blbWYDZb?1pmL8H`9I{4~iFCJ*nE&c|`n0VRK8bfK4R8uMSMfi|EQ?m+$kkc^Qu_{qXXKRVi?X@JgRc+VO?aj7!ljJ=0RWecR;udBPI}&Jp?meS`*I#Y<`7i96s)8jX_9W<Y6)KKJA8(5h=t(5jRV{y=ZH9qK`J;`~yiW+A8rqb)ma;FAz`)piNmC&a)M5l=D(840sh&6ffO@};xEbK{1`qL0{Nw^@Nr}}bqZZ$s_%_vJXCdubIkezuKaZl_Fo%7*eSktyjK)a$(K^^Z0K&1)2^XFoEqXkgy%#Rhiw~g&YP!O9aMc0~a)xZ&0gwmQZ030}(Veyy>)h@o0H?qQQm-_x>Xeoqg}Q+@Pl+Og!Eq0~1Yv56I6cge4Fw`oY6IY6?~@hzjHb~bg)2$T(ICN&(up2SFbPu&6hyHK(nFv9$wHmxZ<>XP#F}0UojEj4NYoQD@PrO2$Ir@U0=o=nSpW{?dkt-r$`h6LTQ}g%Y5xkCJ*=yuq^BfKdvr?7;(#)RD)Y>x1X>5;+@qk8ofgXao2ujmXEMl49b7Z(B%~{uT1Nh#?%sD;EXgw3t$zCsh)8Z>F!arf=N^pYu&Qxw;}|-crAfripIq{Jls)zv;Jj71d`a+T|1G|YQLY6X!(-AFYCDh!HuY<FDSms?Ve;g@sYoq0WKt<QjePbg(MOtbu2au8Eu`VafFmERl1@LPnR%|+6(YE^DD#m5{KFaL8CX}X<FXfM|3iC^FFBKp6`CUjl86;-!C}f<Ml&`R!^m1S0dH?3$Jt~2EK)$i8i!UpY9c~m!BP)LD_HBd#_{J(eS!*CR7_sBl6H*gaf4m!w9JI|*T#0KXNuMPJtSa~i_8Ud-83T#Z90?`3!M%hZSqj+S0b2an8?Z$OTQcef}^u43vL(BOpwit<O9e4FGx4khCDO}p%(?vW(OGVQ`Kc^i*N)u0I^Wr)sWmB@#d64W3!amo%o^$ReUd8*@;AjNJ~^%8mb^j*jS8UD4>m_BZx;7pIcSGexlS#Tle)9W5TauSoWDgF{YII6BY?E*%J<J%v6Wly?<4mX<KQ^>a<ccK1SiLNw}1(N3d@*K2S*qlVFc!Q*y^n*8g$#f~+!nnUjY}yQyDn!uyBx30&@jM0HiZfEGBknCy&n8(%31)Ft)>-0uP1GBof;ycna+IICLtIA9^MOnVXhl+=}^z&7Z@j9<uQ2(~`@28)jT-ZaiICiCea>x4_kejntC3oT+EEJx|yec(=JI$&PtuD%BtUYP8(4{v!grGX0mn9t^qWp;hmF*-c8I1#(Eb9pNomi9wgSjh$V+F0N%|7<j*>(t`8B0TLCc1_ApB3*SlUg35WuG(RqwY6}Mk+v{)S#q~d60afsS>`zXLh3lDHF0zq&qlvL)Qsmyh8{hUl4@qS?1A$e2MG2DGkC4q!<-pKS`Dl-cIdRQXXq{ES%!8Eo0rH1^QR)cPXrQ-fe8Q~=c`cLc*T8KRjP(?cTgC<h9q(>12iHKT@pF2BA>2n&a@={&~>;8>!afd%!CI=8sMTV7KiQ5<_-z%FL25A6bWX<=jQfNhnKAkv@cs>=t#19ZO(Gq54{t{IvcnJQz#BQ;p&NUrU9trNR}-v0fZUveclpI#jQ)*drc~64f!KWlpLf`gJVrd6o4F>t3<H%_|^jcTcyHPfjO!l4kdYd@*p}PXkT}RI9$<!cs&X*A!i6{jF5Fa!6~0GB?YKy#cw|`;kdn&eWM&HyNp%NjS7lg2Yo}QTO)^^kHe=8k0HH~Fjq*D5awpVvdK9tor`ntc|caI)CM<a`u<7|{IS<vqyE0#kewht)A0H!=K@Ku#`A!IHI6H7X7Z=+AzfA;j<6zT6_Lmk`4P~z5<qk1YtWT{y-dH1DN!dT%pQr>^bt_Kk$EmD2A#w&jPW%b(!T*al?{#fWsF`651~2fJu-{|F@AU{wIYN<DAl4zS@TM!m-rHlUhm-lFbuf)V~wkzXv0JTKz+cw$Ym2m1wR7yfrQ28$Y*237966Xf1`PF>$eW(6r`%&aO#6Hrd1s}D|jZN8>uBlMr1=>hG|}VGSAtW6Nab`f@1WgxqlaZ8x*Gb#20&$Vf4Er)N=g3XiZ}vBPtT!sx2S*+ofkRKdig)51=6bvWdrPq@-JB6pki&XG0J5lBt}+2t?J|bgB2z1jRlXf8m#Wg6-6+;9wWoffBa%7ZHuMRzKx8Ct#O+%|f&7vkt$f+CQ)~D#|=dF?zF-!zxRZ@8%RlBY<32(I^u&d{{R46gXTtlJtuEI6|uJ``-_N!#n$^c0%wk&le)QEYAtbDy8JO{`+*s?zHW7Lw3$}9x|OFdviG6378%@aU*7&t@((zvSnyr4{&)(>3*Iyv2htesXKIVxXPf|{@%r}u%RMKBl@XBv$#jQhQC@+19TSFXpiNgteg&>qUS7dKco?0@u^>CCtFee!h#zLv(5)&3U$P}*EOZV;LuVQgVdRM=+V0m3!lLyL+uRn3zsN{V$pI{4aUqK6e)lsr<z!GD_OXyVgtZgy0b5!)u%7>^}4HdhRQ%feUEh0@6Ylm8Ufdo@yVCd8O=|A`ZSywDU99Rhovq$`Tjfd_hHv3;8I*HbA8Q-fkuw-L5h_7h{)%S2{UUvXJzJKT5+R6LNr$Y<Dd~ZO0W$$#~&CKph~0Y1TiG&l#@F%+4SgL6Vy%ZcY=2SaM%c0ND{#Q?HG9R2!{0n@3YvoND-tLXIOEd=+V-Bm(+2rCV?ud4v-h0I$GWp9Jk82v-&_Bt5jdnn0YzAqCB?7w!3{#n$K;Z6NCb$Od^pw>Ho&@M^F^?C}GXojv?~K)P`ggj+0Q=p21mFP)9nTLkx<hnY$GG8#)NXSr(C07KIF)?gtrz&toj&;==}0zGho|(j>qy<^<UT_Xwgusg=8<|J6Ank-|OZIeR_DK|OZ0E@s^C8Jbji&!y^De)JqxvbjCrSa^>B<30F)!oy$S@X33`)2wkm)fLg&vHnOLu*dod8F1n=`~(-sMJV7+@G{<mcsa+Ft$7|HMRd{{wGJfoNqfO7jz=$SpipwQzCE-37Uzx3)sCeHDcH2gX6tS(JZ>y<7UggO6TfzDTnbF=>z2Mv8cG3pF&;S_&zV0c^ZcT6ZcivP3VI@TBR-4ZQjo8)k-!MpRN#DicdT4ukqBj8pLGs~K+Wt@hzV%^qxzoVIYdC>Tji~n>_RYg(=L;9P5JiGcSIQ^^O`CBW5@WoB_|*jopp>w$(H~Jnvhf^{LM?m+LAr6sJ^;qr#AhTMix&;hPF*NpfO07Mckx!LPW(-^EaXSQl*(9Sl??IJa@D?#FAUx>u`GUl*bCKW-sV64~)C8<70zY#4IjJ#7&4^-W}XC$RKequC5D<#J1Wr>nV9iYTqk99uU`)0hF3PR*a{X+ZEyNX1J@3aXSv);F&H#cbnV2?p7rY%5yKqKlA5gL)nuIQjlHqZ}sB(7N@wGbpvG>uv4_;xLF!c{|cg?5obzo)U#}(SdAl;an{uaJ$eaB!rVKNK?nUb>&5X9c5?0=OY3;Vy+Q<Xh1wO;`?|?Au?~M<;^zf9ioGoD(BP>G`<3sTe4ry`xG`v8R=6~a?1Aom`37PbOANE64}~208gQ?ty|06M<?=Wm$9>TMl=l_>CLVhInTIxA2&R6YQr_3}vsJZWFKQq&ol~_jw+2fTKC;?Kp2Y&>`-d3Z$Q1Jqv@@Xqh1|nFKeY97PptB;QgV}f!H^QIp<;^10)DWkDR`eMns<gVn}|}oD;vzTLf)ip9kY99L|!fhelys^->x(}Dlp?A%U!Z*;6De$#g*J@Pk;oJ*<cJQUMqU;6;DB0;v6&J<+Ox!d_k}skQ$LT6=UkL({X<1=(&%!<P3XEetHCrkd3FdqYWFNFZ9JdRB>`~8T#iq%G#T7*{|8e!_CU?XSTS<?}?no>2|gmd61vWHj2@PDK`Y<o_>;bzA-g6k_81YoyBxSx4R#S!GhJLxJIIfet>Y6kN~}YSb2?9Sb!aQx+lA4nYk;zpVaY`*%WY|-IZB2u#4Sidj+X)%Dqt5NzuC$g%b_Jow;I=AQ@9;g`Tz3XpqoiLl=F^u7!$$Y&A!!!()Z&QM3^ly1?$OvXKNd>*wS^Nl|E&N>qA{;tB8I<4zt6`3NGmh)!~axF)}Ya;~>)7<a;@$ifnQo?`S6g>U|uk(^~OJPMKib&(`h7e~moBEV)2YhyX^`%qAq{Ys8|>}DOS(Vc=GL1A!M_Cz7WygjSp8XGem*<z}r;M)wuweV$eM5%=VVga^JS%H1w+aDx^i7njpje&+a5XpH&)SKG<&0~!<W@QJ&*)M~PlQ6j*Q37@I*h2RpEoivqz^!y`Bw+F_SFuQT$pL@4Ggh;<LC4ASDnc9Jf=GQ1bNoH>ryd=aj2$#~0V1PgrZB`3Zm5e=5}&K22jGiL{XX2oyN^Rm0(?wl(a^GTpNJl=w}DP+&3ecMDJzhfP(p8Sw5lgKko8j-Gkkd2G?cDZ=uVWmw3xnD3m(PX_7(|q(GzDms<*%ta!wo{{`b(Ylvp=Tilr2`hOx4k5bPr1)O)}rhP_QxN7BMmX}lQb$C*jDqDV>>!~(o_9mNxXdT|t5(l=mb+C<?DNb{uZAwr9+%!W$>V0#25#CpYv?|hj+sTQioVybUfG`Ki!OAP-5+RbZYxN67_mA;xgqGw?p#o6s~N)f25XTK7fg*q*k$W2|{s&I#>A0uyEz;+IGxdp7u1PM8z4H2!JtALro=7<cOWS@xb7$-T2=+qNuSHZ!J_gzkpDKLPwe6LOz4RQP|W`uVnx6DS<>~NB4!U_SxLzK{sNy8CImQwG!jngz>EAF=1b)SbFYUTbAk?K9c<TNQAUR=m<&*j!T+r^xb7dD~f3shtQon?X}p-+(ZVZQ8o>40jQXUk?@Qw8u0ENX>Ol!STyfbTz^@{^!vxMRW+DFXFRXaJyz2_~!A*q_3N2#O5QNg48U5i8H;^3{@7LGknCHClQueGgU@Wagecco9!Hu>XM|#Se3vOdx%%tta^a4TDDyGViu-X-6+WZd?rApx>&Nv=D_61NU!IJ83hpNVqj61MklhLW&rO7cqfb;xt$s?X=yls|qJjUYl*#>tZ2TS`LOC{z^KqZh{1R8-c=z!vd&kEQ%X?s^G4>U5XmM5g{fpUF?U3jzwgL^%+e|MiFDWow@3atcW(b8A(_WO$mb2A8e>6Hf-bQN@m0CuW-*V=-#f$IV875mqT<K7YtSl>10%5PSF8d@E!N9J8{gl5P58vSil#6%#l3mnCLq0XV=hgoBoZQ(Qmy4E+rJotglyn!R>n^%@N{Mf<1VZRP_5VEp@|iXw4j<4s~@SSvI(#L7Z$Rdh?4bla0Mlz|3~WabKE(sa`vLPn}$ph$)E)<Mk0_1dL}~YOO4oxIbWAa3<Z62*Y^5KxaJF_)2aH7fr`dd-KWCnFw*#gamRPqmc2;Kh9GjxduTSU8mUQ>8H`r0@O(2FR&7oSCHleE8PY=n``GVF8_a=`weM0*n_xUqc3heEg`iuM=j&9jd_Z<$7fr}NCe-j;Bbg!bsUy<ZsYSe_Aci<QjhUJD!wOAWgY)XIeAAYaCZhokBEaao|7Xh9H(aa9z{m-${k<ONaEk!GabbFl3+NDt=9MbU3Or>a-7RUg2gZL3~gjeh0}W=Tk=4B{*d>S_E`xKi#Z^XU*^F2SV|JCziKM>t}8${WB^hV+^5;qz{<%DEGOT&D53b1ajD+3R^&jU?nwp=@ubBdFlFr9T<#2+9=C3@`&S68_0JEFCjV+BYIl}zwMT4%3ZSMP0b#XVL^B7f_+&!^Ct}>6+>q;430ovQ<wy-DG=t({X)8}wLe0Zb5*d9g3&-<up6SI?ijqR#VaX)@(7v*xx671%IAi_+RlG$V$HQyty#1XC%x$a6xm59f^i$bxWAH)a&{;yf43WHzR4T{1%8>gfN5)1%0})R(6UUbz#hci7u+u_f&m6^VI!Y`+1pU4ANpFJOtHx9`@<RlpD0kzlVHxNt;zszP7;yY3|M4KS)B%pv(;QLXK(&w9kFR?yTHCh`pdaTS=ttM0pF1J(;Mo6+3ZnsjMpRbzWBCRPXBg?6fn()<u?_nvmt5Ert9*Dbe;+zEo7c7RP#EzxRs;Kr$L~(PV8)t?cU1CD=~C0U`6rnj$ketFAD?8YvU*x4h=&7p(uyNbU@*W5LnvIQyq<gN5Tb=Q#tk;}Bd>J)OOhx+5ua|#Q`tE7?Z><f9uN3O<RH8oY7Ede@7i<B&jF$CLOzg-gD+3JIK|Z{pz0dYl*5n9RY{7u$@<5+x+tn;oHZd6c~MR*xCFVs7aK9BVWW!W4H_d8`Q(UG+oeW8#f@)@tC@#<Tl(ZFW}hLJ(5#R*RjURJxCXAxK1560|C-9j!ext67?PVLCT$$woLpgSUc}Hv7k_X5udXSJYL1|IT$4Bb`|9=Nh!F9Gw&xUhqP@gd=0nE;hWkWs*Ly_(W~SY6y-0{T%Arkd@>fiY2*oxuuA8Oj2=<}vg9XBH)Il%&B><21k07)DF(pvU9x-Gk9IcTG6<HQ0c9&-z*M-Ni`ZWwB505C3^O3p991%Y$d}}@~8fjJ(y>Y9nV<^Hsz+N$Ed@9A+XlP~d7JiOsd_*X`Vdui-F!@kC&nb)U5#@6VX%9cTASJ1Mj*m8^v6CFt;&XI=vsGRy8jjd8epcWVs<kHQAH%`LN_5dA+V(n7opTPjg=fZDSY%|1S2&mP3JZZYzbf2d`fo9IY~t-=BPY25H^>-h^bGR~5*+(x6!l#xCn2&vF_Il|q_U>8+Jlc`IJVf?S}|<Zui0RJKx8!3`)G_XRmeH12OGL%z(aN^q-9=Qz0un%H1Kt|k8>i@Z4$C>U|y?-uZZW*GGTu9-FBR3>)95dns9@g5hsIb$9wvc@^}C7t55(`F2|uxSj$iZ7@y{q-bX-@3o^2T?`&E(PDfSOvw(l;l46d3BT$Vf1@IstM$!{@w)VG_UuuEfRJMZxTy>rXEF4*(iF+(+a|@;LZ>v>k*<E{_VU4dr1M^%QFvb{_dXN);bjXmwJP16zDSSn#5P8$ZoFQmRPR)`1L342;*9ZJ#nL;$X@FOD%X!vH5M0P+cwFC~OJ`_2fszD(KXJnlMF9e*8U%-wpa62NtjssTUV$Npr$PEfeW0HeUy_Nj*eh0fGRwZD98EDlU2;b8`ex|#lMP&neG$nMJ`?yCon&;UQ%OLCG_2LukfKM3Q25o-hQo-pV*aRA1)?K}4a5j1I?L=y}KZ7@e3ZdK@x&?cw+WjRDNMB1!@3HY(W8HOCtjv-BL`rfS@JAcfG{q1O<~bMHp0m|Pu(6NS<HM<p8Luch@Jf(OyC(DowA803t%Dd44Hsckg?Hs(*G4_lHH_g4;iRg};^U)fB2{6c!zMwDjiw{}jK!dw2g04uN1Oq5Qt>*thQ5g+-iYiWy?hyV0T5JO?JTA%)1YB6FO87_K$w;IszcmW${InZ++g+C;@gi4F9t>GxtH{4wv;Q@JIJFj+%^Inp@;M0ck0@g{*Sy*v1b4aaw3S<U^GLKa(SNF)(Zdy_kSyZuEtjKYhySc%)Q>-a-rqS)B=}kOE7}|K?7Gng}m{oE;lVSQ^AV#+@oyq%?qbSyDq8`Rj76rs3K#E2<#P#Yyq~v>I96L0!rSHB|8wSI2{0DZNe2!sw)BjWX;e+3*{f80zqVw#aV`VIlz_g`{UlbUnX-&DN{-*MKUR~nMouN000!AI7k9Q0!9KEJsMTaPO&rZOHkLlyEW+byYpC;eyei(yY1v&=5;B7wKnPWVf38!uHQyD(05MZJoCnxYQFSXOYoNf2Zs+8&E_CRKl-r!PHV~1vwGHa=X%qR8`DNPe~%J%qnJ97J%skTS>IPVActlTQrG<?*PzLv4VgHsdNIwfu8p>mDjv!cHmb4L9oxa2S>e_VtlET12|m{G8i%)Mc?MUhMlK#aD8FDhy<n(LO=?e9Tf?DBmHEdijKHoRl8T}!kU-NBN3IO2=HNB=nqU0}8&ed?6NLO`UH#Ls=DEh$IY-n5wo3Qq@~RvA>u!;NhGcKnKtrqZa1s^H$66mwRLlh7!3la?NlCspi961~LFUSAc|AIvr``9hmtFW<9&C;a2IpFVl=CI&>BkPe%-MD25#nl*lKsG;Hsr;^(GVf4r_-9bvUl2fuNl<;?$r~Q>r59i?#C=ULE7naFzv(&3Kg<ftAMDjJhsYPqZJRR)WwGdW?d+Z#fOt0FwO-gE?|L)7aw_nNek%J)x%_()R8_@c<rZyOJ#O?W#z_A5m<%ofFQ6C*o)T9<AUUCZdKt!6!=WM9%j2!peev!y`^|_uUB(3VAbcz0>!Vn1<H9%oy~~ss(?fghk;T{tye&H{c7-zQZGHci^RbA#lYyd`R+nJj~5*o&7GO`Hn)qA@Yb>&*M{EytEnO+98{&;>ZniXwLzAg;+{$QF3TiCM(;Mbcy#n&c1drxpBbmOle)qoB@H8qQKN?B1V<&${K7ic8d2i1;W|=nQe$<xFZI8^{(XKrpG%Z~{&#tL5%d!TJ)inL&QF`xv1dklGA|$Zi11`)x+_k0=I1WFokVe(6&T9bs<$8}ydYL!Ow*$*Xm!rdodPXmzWSz@nle_~yOl}mz&y?|thp_66w0bf5rm*V?`-v&br}tU)j>Lfj&)OR4U_wIT%xGin>8<vKGMSdbye1oH?5xc@q=8e%tP1sq1blyX$<ey)eH~;$2p(xuFjOV7P9V#-y2eH$P98@ZV0^}j^wv<Z*y;-ZE1J$^U4ngviC>&d`~{up!f6b*KW#Ap9gwa5EDrCDg67a18%<}G!<vr>sM*qv|0N;U95}O^@|wxqcs``oxOe3vaS2%`fV?(yLF6P>Pn)<Ybskzz?5lP0R_3yjbn`y1R-{BkB?&~J@4yU$8;x7-|OF}_^L+Q=};p)h$3i0th0^-p)wcv!b&8?HlT<RI6^Rq3l=0WCYJC>P=tG?g?3Ws&}~aPy_YC2J^jksP11iLDZ)qmBuSY!%joiQv@e3(vb4}Pe?PA?(@lEYkmMo<xeN$lfBTTAk1mX>hxYzL%eI4oy6^U57U!Rbv)N+j7Y`Osoh@a0f$X=5F^Uk;M0~_VgmZjyv{Y>aLn6V@*vJi#I1wSZa1dh$6j4uKo3;@m7j7$rGH|q4bFs*cmK$;7L1j&x%4(7U#{zNG!eq#x)J_PPFnGP(Mv)>Uk`apDbnn@`98yCflQJM4>NIRJX6xAdXU-sG$__GkaBLe#_o7j{Fc<qMPnn+6wyoXkH+k2qR$h1S7)PY0>73f;9`tsTa~HDr%5~La-q#0J*TPQb$a7=r&e%<lnWL&s`998d|5(IM*IQ<grE1uWpDS#~njDE844BYm@o36jGYJrWyL#L5a3#NzQJ5<vvaDSKTHZe7x|_qZj?TSb|6_`oL15aw_mIErAE=kh8i$>aM!lncy^kcyKH$|CmYJz-(7ye3yu1DlYmnz`U&3UKsIqLYaZlai^$v=|*)~uaO?DKMK|?XFA0d(>$_8R?r;!@HudJ7ChmvIXs&~k-<KtqzK8Rs~Nidd(hD0gMzJ3pa;bo)AILxh4q^h%5Z^llez=-UMEg`aT)Lrg>&ERvV(c;cC?pXx^&qL5huDxk$t`0ggPrSO`-tLb=-L3t2_n}arhaOX==IkgtL6J+3^lqBq#E+XH_x%1hrm)oR%g=*Qd+0sNgC74om3))oiy;ujL9l}z)krpM*swu;*nlh*N(BlODo|Lf57dGCRH0$VM8t6%4XXl$CM!_jn2?V_F<78wu|#EIfUzjYW5J|ivQ%U+Xl;oWC9z~!qUyjvKnF-d0X=o+`%c^Tv&IRjqD_%VWPqowllSwwte@xCm|>#(sxaZdqhYDjU^z!a{D?@R2nAm#DKC#*JN^2)K7I}tId&Pd_T%>Pvyrj{nfk}<DPAVw7j}J@IhDsM6@JB<9_`;B2{F#*OK(><q9AYfO>xRI=qnLwf+3N_jHv?$1<@!eC)pt-gp0}oc>%ye<lvaVl8+>kjRXTY5=o2;C<~R70DM1OVoWuu<OB~y;sXoE!GZ-M4@BTVgwU~(L1kh^S$HlQ7gdQ-T_yrVM2N;BUMx~WqFALP!(lZ_pooZoTH`n|fB_N$sF;wD3V^VTx1Z@j&y^oWl0=F6fv=x!y-RcV`;pv(J8{g?J(|62y>@qB+dadF?WKPlv~FA5y8C_X{I86k?$u|#^eO(%9PP8NRh?b9>h^AApRV=Cy1S*QL2uM?-B<mqu02JqvHSOO)1{FobNKg7H4f@2VGTTuQW=eQ=MLE+vW^WG0I<-3b@w&iwsSiYk_m|!F+$qjS2An&*8Vw-1NyNfBFTi5YzQH9l1{JSveP)#``=dPu!uVAUl5NyOZb>SU+2A*@mlKW+3Kd4G*D;ronFmZG7IJd2Z$&sScFK8QYj$XKV_0!<St2%^zb&_Wr^`_-SpBnDAQAu=w*PdKIB$c^>&S&^BnqplWXlPw^EWmp6YqtW$qa3F6a9kAQy3MG*MB^vgw0bY)NX7-hcZ@P=X?keu}usSC9^0t-{*XCM?IDR>9d_%URV4PMa`^IMvj2qE^UOA$3Aj<$!>ww%t*c>W1-%oXbG{L=&s>On1fTY1!NE_4hw}U)cIMUiV(VYyP@i>r$1md?F=?lbm@eLe?GWtk;PZsvr*LqN0I(JP{PJ>vzwvQZIAv+x{eX^*siibH3{I-`%!e&^`NQ_IUi9eK+0rR}t3?0i6D*bT)jl;(#6lQ2-PUkB!9ffIJ=%1*y~a0pwvw)X7mK#8@dF3o#J|Gmv3G5d|Cpkr^Rj0|BNJ<I6xA+qU*e9}GOaxRBP0{kWs|MSt+(BXiTsS1nf?q1=p8vVRnBL0B0ow)$3#JsN%Ug$>w(>orj+fVfV#R2->o+*X7-qlp8ew)92B371oh|0&yjuSyo%PKI35`oNA;i$=)?Xx7}u9b;3uYd5EBCCAT+%L2T=y}LyTV-jf2m@dS>>d80e#X%n+nDXr86t2SOGdS*i4&h0~M$AM0h<Wjg{RYrF-YMFkUA5eIYL~JeZa_;NwdtJdoc>30zL6wky92MBt#w*?y_8qPRGs&hRl|Ethl|^AxQe5?g3iNx&>s0!;l0qyz;)+-Z>LLMmG^$%V1NHC4KVZGSsJpHE_{Bkb|$gnj8b|)(Set^WwFLqUwdv{P{3bQb0;m&(yM)MGc?t0IVmJJ!?|pnN>=O>0ST12X@z#W{eb61McZgTDXSV+8q-YPs8vCPUnI~>S;FfzeLma#T=2*<%fo@@6Iq5_EjU-n9uuY)JOhE71Z1zbIegWc0{+hlTJDN?0Yl%=*ai%XeQqA$v)}6=8>gmM6W7sTZSbd~!F?wJNADp4p)XL|R{=36QUsy~Hb#fQC%{$MPf&&la~04S2w>qeJ|rcQM8Ye^$<saF`ra_-qFVAN^U|!*y4x99&N7#hzzovYkH+Y>IRR6ftoW>)Y)84HsJdvyj75y8wwO&0q->}Kp8&M$>Dk>w3q6HRDw3OS1jnWpf(&4R{9Wb9h5%dV1m7zbVb7A9{10RmS-+P&e;7f5fpY{qB7%Kr`v;1etu_VLl_8jdBBswk4aC!9x-wrVZml4AM}CZf>!k{<6hV^KHeA8K=G@MbolA6U7%k)NvoK$*<^7q27~kNJ6$5bwUI5(^h#7Pg!6j)Bn|w9Ds8(c|bbeE3x>Z67Q>e~^b79s7%%#qhz{dWRS|`5k6TsnIrLaIgU9}!k1o|spi-7UmT#kF}LNt3riH#d2yHZ)et>*LhuS43gbVoEp;kAXA`@fN}n&>pKOOX=@$xa!P8UIY*0_An1<X5!cM9V8+M{61|xdr(C8pp#sp$tOzad*uc07BaEM{;N0WukomN?7kudLi4#B(?HDKij57<354Q9HZg*v1>SlBd1(@DO-X~A)X>TqJ-byjYdBN69>$UVT!V3eM0f!-C<ys7-r4M3s|U*kX>v=tu7JL;YzY_eC2_2&|fU>*Yp-|Z3(u_Z%H!CVk4|%ukG;aQSqG&AuBO21@q;0rcth(*c;&beVK4UqVEa5(nluThtjsOO6!vBcd7j<3!N5!rOpVYQU3S3Tf_dMyAEKAd@z<L<r%qydRXM|{wJg|$?DRlyFFGg$o5xNwsbS%L&D+cB+-W+1x<uVCd8uiu`qgkFbl^8^kgGqyh)IFDEZ)4iVd-%Ze-|X6-DF*En>~Dr0O}jfQ-0@VrK&JE5N7SIATxatnnJ)EHJKT!BD%G&GiAx;c6)dt$W^W%KgIAzdn5uMjEJxMzQF!r`G|1E)T3{23NJB?Z3htBF`z5Z5K{-vPxK#T##haZQkV-$s-cPUa+ee3&?`?Ju0BanYeH@@dm+Nop1)XJ6w@vq_sPRDrUqY2}I|}w7fw<i?i^>w@7gInevrMrd%82P`#FV9_Gb5D{Ofk@393PY|w6w+^@|5*e$;%Tj6)Oy}!OwzSwRT7O_>tcym{;KH(Id5@eY04TxuVAX5>p$z$l&IE4-t6<?n$N?yXIGfM|ZKlph;v-}azpzw7WhaKJFtg_WMKJ=A!5B!_~Z=ek7KS;Nd)q=p6`-ZW1p*NF5C36vs=(YvWM`2?HS?|Ej`IQR^ADYiUTai?w=)(SdStWPgUcpPur#`S3k?IIesy~Z#C;T5=_P@y0lTi2fOE8ssG)VF&ioxi?K|ny<_?7_QmPU&n)2bim!04i5`tr#kaJ7g!2&!1pITOX^RiCd*4(9dg;U-&+qbir%Zi`QgPpjOE$Xu#O1>&s<PrNTXG?qSxAkTf~yRuqA&c}e@6M32M;b_Vs602QlHvmWm%G<aWXL<|7DsDT{BaZpo)D#sr6?J=_P0L+;_@&RgOp#`UULDG=O@TI!?6C(G{onwGFN*}7NDveP@9rtNIZmoLZ@|xpHVB(saSLZy>Zi@li6eHN|K`^Ftm1KyN!P_}GC=6B!@$t>?O!if=d)m;Az_#v!Ku}ywV5w(QJHbD?A!+P9g=rnM-Z+yUv{R-c}ng~&-27xzQ1kyJ@gAbkUvU-*Cz>6%G(kCQWhO?*aCWc`3D4v<&p<=3u~*rQf8wE>_KpJQ=~cZ<_DjyjOnHX%Pa{YQF12(v@m=8KE%CKe`4vX3wvKPD#mJY16h&*^yXi4VAMI6xxe%p+=4v7O)cn|c(Cmo%L%|>%|xvmCm^#4KTtZ~CD`o1b92=<O!(HmbFs;;;DptO`-Fxz!A{o&KC2NT$(Rr-<QS%p`w+k$9%ATPe#VOs5)?|`59Fm`9DxAQ5p@09d6a}*2b;{Kf-=9KJ5j+A77tKIlt9y)$JxE{Djxpffw$J3G2HlpTZB9Fc4oQhy+?f&J91wv!%*??*|Mo{Jhuj}@<iYoIQ<Eg!;4@@mp9EMv&al#39N+Ox@b3+siaz>@)_Q+*T79HYj$0yoUeh-TFUSsgSV(&19VvpBrJ*uhF$}AWpJAMzXq=9`x26fd^1Zg8RYs*BYgDh(3)aqWjw8{2E(PL>6_oInMtA}V3yW!ulNk=DCKsb=R9nmjozP45*mFun9algt`W4?HIh}|0u(!zcU2&O-X9<jN<w7(3v_l(dCy41qu?`AF(pGd0U4Wd&t44t)lk0@)&Q+Y4xyia<`0J{ll^A1Y1n>JHtx|k;Uf{bU~+lNq~f5S=>h1@Lqv&fZ&)Sq9tz$H&8@Y3go8sNh#Ek=A0%+T%=+Emq}aPk8YD??mrr0W8n#(SU^-%agl(j=Fn+)!Xod&*ogn&_bz<W_Er0*(DDS`_wtbpz-|59Lq%rmy*|s+S7GF03rSP}I<<JN*N^6aJDF?G>Izdg4b{F<3=v7%kgb$$9gH$IQyiHfF6jlvt(K=ESaYcf1jz-cXHz_Lm!Ah4wl=%q{K@-Fk&hao|H)%|E>S;8yGzySHBUw=aYMRhMQR78qaKYL0;rs%QySK213SXhzqQT%EU?(9iGIt<B`%2uk2d4HhH&W5AT8OTr^qre+N|$5>LY~plaM2xpDhGDfNSTp=30$6AZS^>lQFxnUk?*Sq59K51$<78HCO<nMbxEdxG<lR{44C{IQlNU%18S)=U;+UK`|S&GrYEh&LPUKYM{qz8h7c;UvTdT3X`$m`_eGEbwB7-toL@cF24StBHakRnXxkmW0!;hNGn=uLp$l85&03g(7TyWY|AEL#(#TtAEDW_Bq_)^iSzl$NS1W1hp%px;NU{TwA7Off|0C?7I|b;tQ#=LGS_vP*lINOI$Whl=Js_Yo^4wps{r8Cl(8Y_m)|DU$P+Oqv7&LLM#&|hpSQ_D@tgjB>x{N=|NdE6dQJwxM-$f~ip<EXD>a}bGaPVPCi^-UV0vaYytJCwJ?Cps$+nph5!YA05O%)3p3$03}w&2|tPzpG5<RX%fIUk^HwA*z%pS=#48Ebp|?py>F^y#t>Kqai-{5~Z?ZLKO6)|)tke8?ZpU@^MEEm%_V4}w{LCzt9MwQ3&-p&jUciX66eNGIUfR0KOKOhJS^8Q+W-K{SNYkIAOoAev=-gBD$y8XOJ}+11ekvSV<But-4dLOze$XwK)wL6}#7SpO>l{yi)#Nv;q*>tNsOz=xNlr=Tg?s_*&YZ^|LMX@~oJMAyn8?0pm_Uo=Bcb8&eu1>oAT0*>gE+VJjNVm=O4n1t&D5|Q+4R;y*vt{(dr8U>oF%Jy-J`d~2`32v3+P&<dS_wBENB}5o&xrFr)o0n~yTfy=1(q}s?ZnuOcMtmJ`r9&f}3V2?)lQsf5<Q6MH$I;AyAnQF;b}sw(-}e$(1(A2maFg}(q6%kG<=hMio+1%v=}WFoAxO$geVHWutR1K7Go?9BqSh8fk-Y~XY>E&%0V?E{DS)hy%^2qj9NJ@Pt}vL9SXMj4j9jmR3!sp-HmfaK)6O4ENf^+gZO|B|ZC_qLtmvR@?r|0wzFik*U9y4)VgWO7k9A3aP8-E_1MmN3z%eeP|1H;Pq^wN^eXuSkBQ>L<35u*qEQ(@`6^%#%7xmL(fkR7raNZm)mKij<C%<LQ7#e_6T&_IZJ-WJxJ3!m6O)U@{F@0kNC$crZ)eQHR3E10S!P0+lA=t`SFXx2gMMVic2R>~EBh__dwT;7P2J7}Y{@Q6^1dKwj3REVJIrwnle-Gn=5iV^GzA7tRX0z)uepUol@>RfXA@|4JC=-P7AL9J+bZ$~n;7YB(mx^G2QX=OeqK5m+6o~H9vsp;G4hB7i8mRn}oYS`nCs;eqe;esX#~Z}qH31EZ@IZm?^4AHv%<8(0aovyKz#1r^rDFZ~Ik_R!*6(!2VZH(dIt=r=w(wgHmDR8G1qSP#69sAfV$3W#xfyEATWT@5%9{B@V8Bjum|ReRZAPP|C^$wj#@l2*WWCnb+_0gCt??`es4WT;?01b-bh@HH?_8#Vq{r(Tv@*}pz=N?H#N_qLqABTK388IP6ohy9j0;AFQRlv6f#Hvn2Tx2O5kPvO&pk{={ZJX`H$h^<FMF#=K}1z-5)yg@?w0Ms!^%aIm?Us|T2gs}+z|y5Obsmy{GUnTbV;>=o6-G;5PsU;Rlq8`p+9@=#q^{$q|X@dq};b3g#Q?$UuEc1nPlL`k#EDdIYrdGkIM`W+T#X3gz6(<?2rw2h<t~=RzzmpmfZG-d*cn~;yR2p_2W@~kw8#T*zP1&7t@!+20*MvR9bvMt>yPwgNy;qIFrr?OnJjkA37E}cY~!5edZ(%%t-Ig5=^Vl7asf^1)u}Zkte_wEQ3(~f*o`}()1K+ZUI<gL?KGw*czBrA>#ABZfuXpp>GzT_;7hTSZ}nzb`fwU0Q1(jLo!hQ)oYB<#DspsyP_AdLer<5&<$Z$JKQVme;9u_wlRDNlP<qZ0i1+^_g)}Al2j%s5LzV=zw|k{$8ZkVM0@A?%LpOv)&HI6A4IuBWpNka%R@5yT7d;{xz|B1KkDq!j_T{|Y-<R*%fz0y>$)2upAh~jh@k5=2GFow`$jDlvzUFPX73Zb4s|EtF@M8>Hl4$-156kSoos;h*VGdgBpg;Vs2CsgL3wNmG3(?P`L>hY$h2#2IwLQQ*5Sc@4X;PrCsd_CSO&K02q4m+io(h<n9R7*R_z9ofJXd$u3f%B^I5RsLqJOeph+!F;;(>z|Jamu-U?V?shv=%cbLGH@+J>gZhW95?amC=P(D8=3f6j4_oy*_gf!<fzh47b_d?-mgrO=v(pKMB2TLDGKoxJe_4&d^fgn>=STk*EM@VOLH9td=1O_YPAb`{(X2S%SIwslK0D_V)2*^C6ILlg2O<z)=roJ3VFmAQ==B4pn!0Hjlrg`Ii`RYx9?kKWVDZv|T7!NV1$A3(OWi>(>1d1reUZtf(w!3X^%Bl&vB(yZ)M^yO?%hBbFLJu`YL1(!*7w1bR8gW+xk|i2aj>HOjV$xxX{fQ$!iRRQ&{EZk-nC3m)LRbB&*cKVo+5=(e1@@|6`DpgD^zW=<AL68JgG#(?#|7x1&V{E4svR5p>v=wqjM{ic;4vmcWvRY}`^6EanySUCmzNY2w#wv~@Wah+&qhrR$H#B`{dW5~{%%$Yc{@YWAPkM;1hoNXdZ8Xp^?-5FkifEV;xq*#<GdQOrWmQKvTWvU8gWafeg|82yqKG@`$%ut_lH`;GTvWeD!pO0&>P~;{&nfTt$&3^^sg%Bg#rg>4Jjd=^IoR&f5gYntbLP~F#F0Q;D<E-GX~tHVA>pa6)CQsQ3EnNn!JqfrL4J*_M9E*ZiX<|1*all56ZkcR8vBHXzor|q(_n_;`ao%#!&jtdX#2l(7~Ju7MjcMoSi#Hw-}ZJqH)Gv!DL@iVyV_$LX~B<dysFqF+7g#oVpN5x`UA?IT;(%#5+@B$M(y|vGHN^sdeL)m{5ri8zeyE4X!kWA$t#M;GfV7_J-YoDhkkfUi)z$W}uF9v>khrk<p+`@-YDq%POzqt4hggHo@+ib!cHtJigKKG$PJxq(ErAgImEbnYD5}u`p7@E%wW?m0O2{btKque~VP+uEc{>#y9&nJfG@lfF>K{o~E)!=~J^+eEEEj`Pf6lh0Ng?m<PM-bcufAwsNt7j5cjAl8T7yo39*KTbuqdYsGipt}8aI=uIJoBmYWXDbR3f`^;khtiiU$re6GMkU9gwrh;gfYPjho%%FPNaK~RfR#ShS_ldo=wjPg@tlZ%$N)=$IWwk`E@9(!~=so)ME3t4<`hip>9-XvXue$(L(yG5yReO3OuvOnewW^$>U8`sA>XEk0y{Z18ws#1*Zww8V9iY~*p)M{F2s>-nF^Yuf2tg3?=Gxs^`U_wVSGXR@xQMT-J*3o?h(_QTn!i!r-Y6=-&H^eWOPRxp5eza13f(V>zFt-^lCQ=JMTb->{vf}kQ^QXmjr#44pg-Fp<7O%9pzX~C#>^ONGQfFnSgIH|m9gS2_PXb4XUUL3flpwnCAO!Oodhi7L}gcCVJ|h{EiAS>h6ur$(F=#T_?kB1^Mm44l=YZFo5DKYE!0J8%Wo4m+JI9~d3y1joFUMIJ3T@ofdLDsjjcO{!}7e4uEIa?A^N(?O3*LG*(;rv?wByb0Pr|Swgig!f7+9g8`li9Gq0Zg`OOCs*#{iX62>7A?f>DWe-?tYi8U%lfjuxyNsjn~5$J5a0v1AihC;`ZgzO|g8VV<ZtS5PshBz1zJ6&4ivci!_S=%{|L>s12ij0s0P5o`yCllX!Qsj9P(?_4shVI$F*uwk!n8}zz&e@ZV<X4i&3jEIFpfV!_hcrx)9@-jLHZG>6v&q%Z!Q>FF;H79dJh!~<EMF3);y)_SJ5R7HjAK<k?Wu$kK%6}+u0T9ph$=>CUe{TG(&d%(>P%J0nRZAB#2Dwp1K?-!VlJ1I)kzR~T+f)2P;UTV%RD>Q{3-)L9@x4yfcW>doNTby>MCxu+c{^MACslQZD+Ve><7b_BQN#B<$h>~3Qw;ctfiMUrx(g8<>}RZ!dd*iWOi|#&Z&oRtXG97Xy>cc9qu!_yh`<E$7vLWQ)<TphFL(X@)97)i`-KS`L0|D856TY!e0?ltEkqtv!G5XLEz($HWn7bypcl7TB;Ie1<^vhJazy|sW81J=0U~EK=0*>vHYST5_JxXaCb*C-4M@C8dOm%l^I*y9WmhatF%}~I=EGd@u*+gwddv~p@Qw&kGo!sv1=4@a3%A%`gHJFv`rT1(6ib+2-N&NHN=B|fjKTif5PPEy}$uGzN&>*DP#7OXc80sn3@Xe6+{%O)DUINN`(SBt)`S@xk4>)|5RjkwaR-^?$hU6^jg@zree%Z)HQm=1LR_505Iwk_=F!pN{gQ)fJR~V)sePvR}9gmBFgw7KZzv(wwr@o3s>pySP1Bu`;ya_T^Bo!BvQIarOL>UMQWYDR#gVcuVM_*Z{on9pl!1jtDAPm>wPW$3*$rmUC|m7wM96TZHDNoBza&$Yq*EysUXo{IHx^hSeMI!j?2ST)T}}E?4+fQqsY#!6#ZPn=aD=s7GU67QNChPs0NPQScf^R0Yki5LrMTILtPO*>76Kb#CjaHx48HNm&obQn|RjJ6?vUc*7Dhm(x<<=wYDJ~0e2a`F>A&?`j?G4^X}6d@SXllD<)w1%&ANwQf->k%GS%u6j`)wGwm=^?W_%fhDxN^<GFw7rJef}x8mY;Z(49Xv-QYtd63$}wpJSa%}@ge?uOG5mab#yD6?6*ZqyCavC*B5d`|N65q<cLDE^K*F~w3owQSk&T+8SDPRSHaB{6r`N7k45Kc#X=2tt7!8iLpJ8i2EGHPJAA{XGzo1F(~Jkx?qj4N@A7?1SB(6fR^axxii0isWQA?tB=oUWKIvcWgEZ1g)4-JXCC_DZb7`szhc-JW+u5)9@ijE&T+l?nQm968r1A|6CDh`C~2OryOe0KDyI?3h4_R54<`j5I`C$e<?6fO_D<mp{tNETJo_vF=TIwqPf!&M9%>i=5vS|9LsAEdgag2D3;2zF~=Be<-7Zn{N@9@Z%_sP%m#tFig3hwXl!<yhApR&$E$Ps`<L(3zf}IRfE*Ve`_WjxF5688w40xJqGd^e%Wtpsz~41iUR>QOy{8Az1Xk|D8rM&ulwy$U51;@-IXUT2^wv)ByIVAWKQ3yKahExU)$8|&FTyil^$*of0?{;oKsr0Mo5CRlN`R@`i9jQ#rfHi^TqhB3VE_p^iGs1^E$98AvKm3{qy;Qcm7S0A{N$7tZEyr2T~okvi)Q2Y0(2y$sC0$n?;$^+Ui3J)!VpdM-!s{8IJ*yd8Q>PP@0+!%8QB-^C&=Qu*z2~J#MGA2d$RWFt!tsS`9%$&SLOpKr@%$C6qQ5h;0JP1bevh7Gy%c-;J*0yrid-^h7HN0p;^obWRdz-gIkKqKLXStH;|h*l^BLO%9!rUW(bckRRF2A6bfM~G`5nD578TAhJKa!9df`vDQ2wRFu7ojPdqF!+07<*F56kltD?PIV#j0e)TPWFn}+|gM=-{>U0lQzBaQSCDd^y^bFBKci8!{>#4YpDpJ}b5xKM5pO%3(EBsy`H<@hr<JH_-m0IgT``1?soT%7>@3({G<nS>b^TMyqLl@}i+hkzBn+#Yb_-zm1PktvQvNp8|VTyLLe$hFHLvg{apks;{T>|5E#e5aA23)4NOW9k`2C{ElIgYCHe2dY*&+9TG{c-Jhqqv;3Ev!@)8Wk_t%M;u^U_N7Rs5dL`t@cIPebA2E>ckn^M+G6UunwkR8Fh8D~i{GlU=lH47{P?&Q3}FbYwN?lVS!9ZfIAGvnq~TTaR)Ez9&%Mvd&zAd`)UEBKywTK~7SNid!97CXi*@{-&0P>m@A3^pSrN1F*w~8_s{^NKkhC{E{{!%r%k9F%K*9zBc|{p!2)q#~gMBKk)Ss*?puvU76b+K$b7D5az^cD&mthy!Nj@UBKq~^$E?P2bTMSdd3vfMj&S8NPw-?0~5N>hZ1aP4NaO!@~0rq~T3inKHf0()s7X}O#1OnzyJFox0zbWeRj{ftn(fC#r7#cKy0d5k@Z#%kK=f2yR0QZdu*SZ&=!p`$RG6!2iH#+i3!dNyXP2G(eYES&JJCp49s4s+1xX#0ym8LL7WjZ-Wene2<hV`t`5@88|J*zpH=l!c;2G1BOP!3azb&ZBIQUkuj89%cT7P#|m^`_|+q=pevC(a(VBZjfV?Xh)JcHm_)^fW-(RF>7*?ND9z*pikmJ-&u<R(I)L)}H<#%PrJ8ggZPo&fkE;D)%rCe(BEzp{BP~OAoZU&ofb79!1fy;lNDrX^83cBa`%Qv6@)=?_=5Vr%+pSd0_+s#Owt?Lc^dJm7ubR!#;R)NTq!APReJdQog+k<XOK`a*HB?sF8G5Pt`3&dBH9eGfJ5yADV;)jN0)eg9rBC4+^Wa@p{3^a~&=5gFnb!mrNR6H7at57aZM`kmVUz!HQiQ2en-0Og)_$MXnk5g_}eMDX{lEMo&-G-)cm~nubQ2{&%CoNg;cSp?a;cf>ACM={`9m%MnUakYXG=KK57%Tk|Til7b}cY6NLa(FZRNF!0ki&r6LCh{{p55r?5D4CW1_ATXFEyz<b%;{qA}&73}jKcuSKZo`O1y5qTauj^e3#L=4`qCX$uo<Q5KsqS}q{k)toBE<04fH`7D?HDjS@XHx6TlnD{>Bi~{i0HUomwz72_Qcl-L-|bLJ6xv)&+8Xw>JaACaXPCiO!zWd7>l`aGgx0(p&~v0vY#GRCIUlg(NOqfDd=lx>xt5XGEHPq)F7V?<=M@2c<UtlaKAg&KMhT^cc``6V1AIiKwvjKs7oP9HJ9NLX!7O>wO%M1qsO6kXu1{gz>kE9D~w#hHBIVe9Dqs{utl_Bf02>FqwQUpvXCbut%Lh)(=0uP_U9ZqRZ-#!eF`S%BVbe&WP-+Dzi0k0#7jX!EhY({#?5BC7Qqi3DYSgxl&|{m5J8QGTC?Z@6}5V!!uYtc>DmDz%SseE<v{y9zIx5dE%G{diDpvTwgpN<ePx6ZMX^3!K*yesv%Z6wn7a2tYorO6x%Y&jRFT9Mw%M`;YyXX9l>V7CZmdZ>NYJ#;#-}#UZeQo44F1Yn)tut$cPL7!st_4+vles(L2>&hmEvXXLSWB$0QZRzKS}w@wDQd;V~wO#;;|1m-!KAlSf)Zn8R^{(078Iv|F8uKh?JApOPuw<esHU(5jGs`ZxF}AyR;zY79|T*t<$ZZc0v49hJLymjUgRxbN#34d2IH|SoF2tOC5^o5Pn=+rA6WR7f)0bcmi7>e<g0&^`$`QjgQ@dNL#xV&D!$-Sl=poNo?~g*_RP?AhBF3^;L#}8`v83<)BmT*nNc_qAyxoA!6Tg`nL;jM*QPYX?UZyNe)Z*p?-rha!Qjfmu~31nGA+BNP;zpc^ywB|9coOucd+xsHkel-~@QAxC;Cd`Y)orYl3wRXjal7n7;9Jn-=~R>d9jyi=&R1d=+1dByivm+fk|qhD?@>48idT7db19sgj9&t?+BU8!(P|y3z$hSThYX!QT6`&^w>#3}~ntzyw}gEwN;1gaJVh)Kzw9N+>i7))3UO63LkzAiexZFh!Bm8h+?T^bI|osfLs%e|~#$w=Fbh!g`34;?171;SIam)DrhfOi$7VX$wA1ED$g1&Gj_FP)p$qXL244<zz|RK#{1dT%d1eA~shj7CQm!v;#N%6h5nf&tJ$l5Lpk{B`nG}6)s1p`VWrOrpwpk?~udP!WPN1ibM-aI-x#azWaX#tTQhxHKO>c9W}y@R=Y!uP=udGaG8}25&Bf!vIg25MR$zyzGfMZVx~lub{Am}5eyh`2ymdV&~SkGTFAZ`4ko}8DvgSp&mkAo{F*l)4R+dgd&3R{zC_I}Io1FAX`b$RAlypiCGtAi6apukQt&nSK5Ks4#}sr+8@nV+q7T^R*CFCPD99+zks2uRc22tZ@m<#&czV5&xJ2}=+QBK-kcuGOve@vi_CvDa#oz=^&;h`RQun-~`_G%-U*%*|L>uhP)bOHJq1jGxTtk>brd%i)`K#q7j^*Rd(v4*A_5wj<@sa~eR_HBh!<Qo%T>S1=>KELPnFvB$=As&7I2`J@&ObYm!4>&Db=?qE`lM=FZV;f=?Pw{-%X@{)X1J=mPs4F68;p-+)oXOTd{?<f<vDuD`ltTq2UOwMvXr%lb`qJ0iYSyA0tfV44p<nIETcKOZPHJDw^EaZMc^E_?e?^dw8W7H78gE_6=b}cx(&ko0qo(627Mk2VEbQ9djP2*#i}wGogq`5y;uFPui*MiMssV`sg2g>B4aAas=o7R<<|AK0=1HQ_5gXP0LYiopydiH+dZVU;fq36CN&s1nZv#s>Y9YTV|WXP@47zFA8#b@Dh8SbytujdetLd&H{DWFi%&|E!t={?lriBskKistdyhL|GR^Br%a6?|c;E-i^pQ}F0INytvZK!2sQk-y<)+y6a57v8XEAvZr4SB%WMi1O*mDoHeV3o4>LL3M4-qDX8AYJo?cBrO4jB6nQiP3V*r8-l<gi*$H1IfNgohbtw5{1%-^VIO+&by+MzYEvLl~_p_dgTVDgsD6amiv7NaldGUd*MPcCTiv1GzOIgXGuM;C*Pz)fhzbzTX(<!*?E3wvF_$8klk;nS#}9dwM|=T8i0cj3E`kt#)AQ>a+FK)N{Lm7RI&f(g9}=kxaVOrB5bLy&xdI_#v^bt%uP7?W$m)jQ~qHiddXVEuU5=4`XPAJVd#8yO97`F<WTRwcZRmQwl_hovkAr(N^%oat;#B5r28a(%EO85j=#^!Fq5;Td@gOve)(=_{6j<ZrZ@XAs8qF4nzg6tD0Z*Pv~aQ#nWsKh(Lkw80Z6=m7l{wSJ2Gjh8I2{k!SNVsb>hg+Sl086#!p4;r?-_j;e)cY#^7}!qrwOa4x!nOpaLtM6t@t2A<96UGuQ?M%xbOv1nbe-$i9@qLBpM=8n#((uz!ga?HEDYmh#r{kj1Ic2Lm>d9BQ@$KE;$zmgPrBxNmlB+t6mJm9zg^^%nmtxN-id8k%Xtx>2^aPl*XhwcQ~1Nv8FpUkxlk>W}FooCyDzSm2%Zw=LqD?frv>1ss_boMnvzsAFG{3ZwVWxL^FQ0;$|qNVmGIzq&bdp9t{m=pC&J)zS4-7{uHZ3uMMYdSZ@-`mQQWWiJ~Dw5OB=o_d}v}hl>)u*heVTbSSj9<r6ZYQVuM0ztd{CST3$>Kn6-;zIbwQnVGdr$l-Q~kwf_~ke<ZsU#0j7$Ktd12lk3?egUR&pMCpyYNySPCGrFKFxwolQx78I!T%f(VBAR*N<D19B{}ijR6iQ<#|LyiajwSP*ozTyOotQc`6889~23YA$y=AGfq4n&VMCW_b~Y-s?HRZsG&r;New1HjFqie2r-&t<KgrY?K_8q_boQ$jwpsS*IU+V)hl7Qu$tqA5ao?J~2I>c+YoEfN04n!#?QckNwjtqh#Qw8w)P6=!SLLJl_G6tuNJ}&7-UP(<)>*80CqZ{Vifn>r8n9#(dfO`xD-TkY<pI{5hgAt*y#dA$pyWuPbx9$}Gz*%`4MU%!@dcordf{;kV9QZ=;%~nd{0_Rn4!$_LVJ$eP^g=GS{;+1@9H7{@H!^bgF!QM>NfH-K!G-)YV;{#^oXE<pIn5nrw!&fv4fg+-#FGwq(YD0}k~82keHvRN&=z&L>v<`V|B;u$0-LTwfgy?jO)t@M30S5a!kBoSzm0v0&b5$r8^(9zws01a@2y@w^~6nF-qY-aO<H^RZI3A;*O=JycF#c8YpjqvXFX*9y>Jb~7PV>eyYb14QJ|aiC44O?G{F%VA4ISh(%CiIyYba-H>u)pv$%!Ue^av*;^c?TNu8C<HP05n`|q-{nG~(HZBdL|g|C0)uzotzTucOL}7ySKml%@>f6-6!(oJp&^&};JzhVVigG_g;7Y~OMX|*z9QUsGx)6>2%D4)Tbl>y{^c6`SF=o02CAP%<`2V>FZS8Suo*%ib*zxS!2mV5zGusAH{94wb;_@{u&R*{*|`7>>+P5qbu$ZGV^Rj{di<t{yFH=bLq`5xg@QlI^tSwA`^H{oKvq<uP=MhXw_74%Q{Se6GXrpEmIY*qPTXsChfVhpMi&fD8s+Qx8q1o4fo+vg6nCL4`tY3^o(7@jwLzbAhotzR8@E%7TG#bsQg@}ze!w>I-s(h`-8+k7;+N)JG0dh$`+>n~&nMEilg%r))odQqNj9#a=NU2j^PSVySsgnk2icGn_|hn<#BqAPst;f_{HTV<hH$IRFf3BdBJC6Rwjz^E`^4*ZYxoz*fpk(a9-Ml`$T&l2gA#h~N)bZ|N~HTFBsPlY0L*o)N{u!hsBnKf33JCratT<3H$f4}^7${*5W?O~pq-BKXX{7SExPDAN!JLtAT&@aCYTpQTr?+u;6tOh0vW{D1dbt@x67>F8s9S%deKY|3jE`aV>>5_4rqy*e@iGB5wl{_zmx-P#63QK=<eiRiaq0e7Fy>S<PH=B&g+aDeXg-Qb*eWWpe5j>xSo&9FM3}7Dr6qfQEnIWnn0>8kw8@J+yJ4r%3j*@jVgkz_`S!9z7Kay`xG>>qU+)(@>nDcMZ;Xeg{#yB*QWmef!TP(p_EB9p?e+@x^Km8TXw9B9P56yhq+;r+&ZF{A11lYsJ;-mVKu(f_QdA%58lr-aAJiTR(0x0edX0<LW(h)SQx7phrDD|$2l=qj+I-F4D;rRL>OZhIx$s{g0^XpSZ)pShmG@1ucOU_-t$(snsAT?_g;r8&wzgzbSVMjV&@z&nqbJfLTP1+r}AQ;o3kqGxqU<yNd9Su`0*L?iNXr&*7k?ki^B)fS2Shi8=niPgZ|s{?(-!>W{UQW!~bWWbB~}K^}(g5f1QC@n#r$Mb$*pC@HLoX8wVVpkQ7+%EJFjU{R`V<QdbMOtqU?m<E~g>=#Nrqv<$h7PdEyLNZ-@^B7|`*tRnoxu_ny-G%h$xfm!z|8N?k6IBPOL0c6SMu}sl|(*!&wwmhcxC%v_Sx-4MWEj3_>|BkI4kO>LkS%{v$iNwpWAuzKV7{~cLm?nx<d!{twS_auQ!!r34SPBy+xi7cW>!GWOcR3^23oKW}0E|A=A)hSng5W6sn28?=<6(T658p9f=6g^(95Fg~F_~hmIV!mfG3-LZK7N~j5sM++EiOwfQ<ZhDAC+9p6{<Au40dEFD?d{ZRek{&Y_?whHj3n`yTDZwkiM@n60u?((MAjMU}yr9Wsx7b7TTZay|yHURP9T<de61LoJ&Ejaas?dPGz<xtIT()eH|C2aPS@de-}VEp$maC4_Q^aPOn~ZU@DqgI4wvLhpXt0ppjkukt9uOj~{Zg^47x{cu~R2LqVwPFA5!Bk4xCS{bigsyS1*b_%W$|3QG9QHDI0JB3Ok3=zHeb!I4#fevI!G)@x$esEmab4IDWfBIxabXdxICRj6cqqa}N$CXl@E;*1kQx5FPi!`DXzKM2d_o-NU<g?mb1noY80^xa3V)iC=bj?9X_Lxqo|@r>@@y|agQ4Z#3IUhGB+GG6L;L7;Tx@V-ZHL8x30db{EwU{g2vj)Sv)vvC8=NGan$tV!|SgFG8Ogqba*16DmAH8AqY@5pG*?Esw02HAfBkwZWl=*>$QwxDC)N8`kW(;_)i09Yp4OiAp|d<4R+h%U~5X>8mFS+5g}WSgl9*tfhp&C?4kr|}+L@aMXk>{djBYJIOgM2Mlw_PQ1Mn_W8q*IZZKI_CW#tM5kO<+Y#R?m79>)#Q_GVQPy=m0?3d6NIkY2jDrK$efQ*do7=Uo?uz^L%8;@WLhhX7)o&d^8t^>4(<%Q6Y+&lqX3FB>wP8VKkOK)xFx7^<FJgL7R(W$NSrqy%ebHijmrEiYWy(0^VFPty|ab8MyMy+Pw%5q<WN0{C-_W!>A<47fkITlavH*uF)3U7%#2Sf8N@0_C0~y&c*F?%YO6(NrV1W17(B3b3K?1p`ct{keYCO4kR%jy$@NVZcjx`bkX|L+2C^3cxLQ|PIqjf6$x_*Xq-SD1u+s#^5lF537!s-7By%w<UKx3qEPW|>a|z6-lSy4AT_qO%foXRa&)?k+&k;Ov(!uGDxxzGY50pD2WP5T52KzuLCodr(5t?Zd6<N|;i%kG8Hd}=gr6ixi*PoChUy8QB$hZucAZDC}4IOf;$L2YUyha!u2em(_%t)R?diaYUAz<yu`(OZgD`>T;WM|sEyb>Tq_|871`Lq!eE-nNtO`VO9>YFhE_-*xYU}@I^)g`=-EDL%cYnM$J^ea=RQua!l{)wQ6T*6upVvfOpa@k<<a8ph&SSC;G2!faU8;J~+b!`^*k2K?(ZrHPA(5&YUKT?J(=W&;iERxP<b10x_+BNo&Tby@Bmg-=X62_`w(<dfq+pfHO>1%o60Y$5?5!rK;B3xy72Qn#T%&btxx}wqfM|S$e`ZrYS*luwSki8EyY<pxF!|J-T1?e;$^gnWBR$bL`JF~JVJ&=EONQ?VeNC}`oSda`;6W2Q`2u{f@p~6$t!4Bu6plA0p*GC_5lg;n)f{rur0QM$mgvZb?I4wqj7h*F!XmlZXd;MtbQ~{yj+UB`Ty5u&q(SQJ*Ec49{*0y}eJ$iZ<8d=>Mn6)iV$ML-1wAKw%b^kJdn9&chOo`PVm}rWLh(C3GU9r`7SAGVpAJKimyJr~=;_{lExm+nS7Y_lXS|mOf5v9hNy<8q&wg;(zv;me1-j(qpg&k+N-%<Ij{bUXfz>2VzgN<5{h#TC<h6i~M$ziu3;_l6c4K$WtK+H74mN0@-Y6>MZ2erC&P8nQ3Qe9jg#(sA(1o9_}ZqGrTdv43ncJC`e7UMg!2~<_W5(SI&_{d*KfpB}*7+Umr->K=Tr#`u6L|`U+m}3D4Q)15*DM6Gu)wOkY@WJ!Z{GS`Yvx|JQcD2Joz1U6CG7XnjvuzEvmG`1!6kpzit3pwucxleAZFEquh{7jZ7Lw9Qax4+alyO){9L12Q!;5$K9nuH5Fb=W7c{#}SwsJVq2b|0}cN7<+<y*k_w4}AaN0Hv$tP`ht)l--?tk!HW*;Pbwy&#}3T0Jh;mFLSZeQHbjlj2#X25${2Q6c1`(&4<_3xR%}gt9U=v`(W`WEHqMZQ0&5@e~k{tEspKs%z9@f_l>oE=HDVk@Dej4?iQJJi#@ODUT);yNpXIXr363$cBdXnKvHX8&D0=;)%I#tUahnhqi`X5ZExp&>;(*Ks?>+-iQveLjy2gu*gOb)T@hZGstjA_Zb^R_#SbfTe(HXo`?>e!%U6ph6P6km-JtO7X8t?j!$Vup>sc&4%svEw_3FYNq$ngh7@Br6{)Ia!LR~Nb!*8Dw8)i<2>VJs_0d}xXG)F&4kH<o%rEsNbX07z!E`dcdGk}Dv&jU$iJgAdrF7)w!>94uk&hJCeljFPAMpGsC@{gFW?9OTr6gN2U@d|1Ddng>74LSm28HG$7%_)+`Fyx&lJ!2vzVvlG+5-WO`v*X)Xu2pIx0=ZaFIA%5504AxhUt)gDlS1vTaW<*r-f#~2HL=IKS)M8n(-{D4UBR14H=*S_{M=5ROHC#^Z9=kzeL#uAYK%zLXxa;x{<Ef+Y<0y4<W>`hVaO!oZ3J5@>sLgR_7d>1d7k)w4gzX#DEe32~!$^PKj2HVfc6ZeQ2n4@mh}Y_!>>p^)S(jeU0T?_Bxhyl7|Y_NLwOpD!aj(CGD@OoH#0-`53GpPONNE<)pQ3(0<0~PM&N4;T0mz0^n7XZb^8PQl}n7lch(wac<R_41$S<F##G}#~<xPL6u1OcWDxowxtF|QVNs`6mf9hUcObQ+y7^QFNiIT*D)!eNIhx(pWI|gaeUUGOo}e!{!(fY!eWVSf@`yjdK7#Xze|N!XHqa~yx{!^Y)^RsJLGKg+VKP@VqcC?SLTkxJ_L(Y3W8DNEh#XLbfw}0l3cUtB6AxKuT@ozrfh$q;q9pmP(Fb>JPKmEV(wDr^p=z$Ck(7&;I`D10=@gNzkL=)+9WVwz#nT&r{fSpB8Taq%H~OBhW*I_Ii%?{k4&t^;kRSU{PFKUyim+I;e?As%d?L7Qk|=!RvZ=4mSy{wI#mX}edaVQqmOb$*Ja<*7iA}HBj2t9YZ99vpR7`-nge4Ux}?$RfHns7BTbA341WETYpp{GZ6u$K?KC?pm<!fXgAG_cu3+ALiK_*eQcm$4QG$Z)5@#2i2c=94T-;rCn4*LsLL@qK6CvUe>t-Z<Y|h|Mk8|I>t~!-;<hc_jn)8?0oz8Dk&-i%6fwSE0DIvX?)92Ey?o||8@nsM-nbJto9X1@>(x^K_a>cz}4CKXm&AX$UmiI4BT{tLU_YJ<aH@JSNH$GXAwdVG|;JDi%!3i+r_Rg?duvgA!cD#CBe%S{nWogEJw;I!_?}1oHARYinX<g&@<;h5oCzl?&dO+og@QjqrZhZ%oQr@DI?FREt1r#rwPL}o)P~(OwQ2d`2L#OGUXq{#|{bzw3p58R>&=U4J#a>iFuKA=n4k_FOBpm+0K>!!@uHYpq#S8#o97<U8{JV%Bp4}AlbwO><$kF*YJUs6w2Z$^(8*rf_F+~lp0j(&;=&P=QBQLWWr}es3c7f@KJFGfz6vd&LZS>ODOT+sCqvUVM!!<+JTLRQco>fKO^usw(MP}A~WeG(wl_ZXKS979I>3j@KpUYS4*RY#cmFfaP5S2O9L>nprNlZNXI$w2_O0Sr_iY)=Le{UIG#eFr21%!J=iQnAZ-bzRZqdY&X<x<5@Scpmmt6y5}+UzaH+iHzw3}_om_bl4(djH6yib6h7)Wz0Z3M0tzwq2trXbOtIqCvr}>+jxxb>1~TqNjo}B&P50OfXvjU9TDw9hI88mYJ);@u3Y_H29Ey2<*B2Gs?0AHiCZ5+!p#W94xJU2Tb@f^(loSLa!g5;XdNkfNR)K*$e_;T<-3&!vBWvVUV!PcR)P==*w+u`xYqRrU)`!Bp+=pB1QVV9Aw)3_g6@Lt57p}nw$<!#(;_TC2YJ*iwUPvz;zmPBx#$?Z~^3cZ}72MnZMdi_-NNs+KxhaCsqEC;g6pg5e<K(Y4|}&*Oa-ee~etyh9#4kn99n7VF}%*KCp?2phdm~!FI=izNpjxQBV3=*Vl^8)>n#EN+nS#qOrP}v;~HGG;?Kfth6@jqk@Q!Nq9Xo1EOzV3|r!caUY+5|7hSIXl6iU`BhVEECk%~PUlI!O|}T?yTEW)Cb2qL)cP_t2<U46p%h+l_|FzAk{Qe^jp3*58{1!jV+50q2%0-X)(FY!Y#^KaEc|0kDn{3(E5V1D?_W|(p73I8Mac1GLq@P%c=nZI``B>oboQDrxQGB|%dynpG`pb-U|7M~Qra_>fL<{MK1+J^N=OhBe@BIo+oI(DR%&T|v;kK~n|v9+%R&31>f(CKZHuU?kuP0#qNT9N?7EYDb0&80bv>?YIsp{l>(S-->(OCm*n&N-Qo|nCSFpYN$t7m&(e*y|Xi9Vaf2ddrwZ=N7l>d)Du6&DBP>`H9t)S34#PKPpjpRILTNK?2pKl#_fW*lw<ip@=3?jZ(Fp<)}Q@gj%&*ylLyOZ7H-tlM&l}Y9G-Lkln^7i*}K=0zs6w5^s=ZpMQ9k|Yf)uTx4dt^qYhh~`gS8tNd!*0FDz@zL-ex{wkorW4WZnBE5y0H0DjCKOr?%73!$&AbGkhfO#>6!`N+`V%YhAq2D^&$Y1H9?wJDHdYxXEqp8{pgeKo>j_?x_Au=tFA|c7;OtX<i$jeBUAxsyhG~Tg_==0rTU0}O>QRgbqN-k^XOZw0vODhpqelS2rgmmzAM(b5KitdW!RAYkJA>JQ-_Q+z6ow)9tqIbkcK?7bn7bJ^dm~;D@|3^O7fVyRk3D+la@a50u(?;94^M{f!7T?Rpc=dyn@}tLj-U%i0CWo@ThPg3c40R<;U!|4o)`#MJ%-k+7&TqGs_!)54;!>aH3_K>e~i~40>Vj$qN8hSF!t6Vd-JV;msH;%bf!h8|c{$#`*zIW(h@5&{!)-_0egp<%U#6=_tz(c&X>J;u72yhO32vXXbc+5`~9DXXS`!mWEw(inC>7GR=S)sIclZzimMaZS0)yNPB}%z{ZT=TII_v@1^GtKI2lW^O8ao5b_3ip$b>^C9%;eVoo#OXs^#|&6kSf8;t$9Uph|^Z&rV*F&?uozYZ43lT^UO%yWmqBo8HX4av~yivz4y``lN$ShW%2ba)u7z0=*;U~(4bwTWEQK}O%Zg_$gdLxDI$3!b&+{_YHZ?PWfY1HkTR$GuK)-dpune*pjY5BkYf5?eobZ1Z4{QJw3Q76E{nh`7TIfS%2P;<DFrq`V{JE`)=)&bwUjS+OXEMam`+?2|N06buFwW_e-fOFSJEaESpNfFODl`6tu5_7h%yvXEZG)@k4K)4Q{Joac%mYTotW8S#>n8SBTpli+^tcFo<0@ZUMQ@n*vL8kzQA<Y_CvGvdzVWQ+_^z9OU4N!Gy7f!dkw4NSqfLr@`J&%aPod93QAyhLfpr8B13EAM+z#PqQ^WgEIGnW<K76TVWMJ}I7zm`sd|YO<#p$Vi}om^!X1B%ogLb>0U8yvV<e!4t7jI+WHsSR_w~ASP*vRHbB|RkA8k9@&FlY-Jey=s!}B5DO4optNtxxWV&+iPEsq@<*uow!38)18XaEF%|D6LZ8J5*+9~)V!@ubc_vH}rKSwzt*qRy^s<Gp5Je+8nec=shgb>tS$xk#MW?3nG^c7{0`}Xv3it$<rGb4r1&`;H@a9~wA5><KsD9QRxb-wtN-yq8;Ip9mk3mNKVx3+JxQ>Y_Ov1HaEbG2P8Rt5=kEp)qYSJ6|D9f75K-6Usb!t^Opo#qTKv4NCU4KFMU>)YuNsn!QT_4fo+2J9ZF_Zi-y>$Q{#nX%(N>6@uhKECwYMI0j?^5`Tu&^Myi1y@Z$-bz>wSQARYsq;iH$AZf59vBj)EtVrB4%8;M;z=_04-mR3ngoGs6@m3^>F1S{rr{+6>bA`7#Vf1X~1f^KQk7u48SFwJN0^6Oo<=(PSry&=h$>ed*cY-;&x0|JTzX<Zzx_bI;0z{&sl<Gy=0I)TmMft!0n|4!98LRG+t>HHbhqu(Ghw^y<GVciIy*al~enfQNM?&!U10w;p_2FL;aJlD{h=`04)Q-Z0nAY>|C8S_#Nxwz<+z~&gFLJW^=zQOC;)2sed)nQ2h?0|4_Jaa*ylM!n+y?-LskEyxt}%`%h(+ia%YO@o213b|B_He&JRM9s^NGlyH>c71S#|><Z9|jVo~o?&EyZ0WELNhmcR?B-G{){dXZV6d6FVBl9QO&gD9?VOCaSR%$3PwxZ&P93<G+Wc;pTC^*Y8VB{SoVjT~u>5bTDC^@hSl*<Ahf7)LQ@u@hOHqW(xa^4G|_lu2hIx?LuJ}}#1CP<xttcI*;S?KlU{3BL*6DaN;Yt~{`wh<E)GhvF5q45FlX<TZa_imP82Qj5H_I>`F6tfw>5GZp1Bj~V#sV>=rXr1;#aR?yq<@42vV#nt$=<4$g<R`XwrP}t|XvJnz)FL~9ktCEzY<3!FK=IR|{Liv4J?IFAq@ycEQ058LvKLoLV92TowDiu%eruVIv8G+*cR(%x2dW?ZbLl&-Tdc2(32CQ5Q42l`IfVeB<&Ql*Cl$RgNrwQ*F_mwmU5XyP9pAr%2N+(73+c@f5(_CO&mOL-%goJ1so?WU3sh>Fx$V9OBsROfmh?r?vmtyq26<@GA1mJE^)RM<W)xGf-3ojm$zCN8i>(8ShJ7y;g5<m8goao}_0v;X?__d&I9R#p6aluzerb=HN(kTOI#Rw_odkL8sXCpIJ$UvWj@p|f+@DIFV*!D+U&#IJuo_^DOl2k-f{aJpGUmXSZDrhZUr`adqN6ai^10fG$*)b!nidDXp=#m6(mzauLjnD~ay&GOMTSLfING+aJ(_>iXMHL3>jQ8$r|7xXU>PD7y;(fKtJR4K)E_HE*7%l2Y`!9LW|v+jmAk_9I0Dghv?*&bf&1)(YN>f-gy}wXZ(YxL=x}U#T;i|tY(VQ_B>JFp1HyZj%V~`G6dXs(m!|orSzy8v+2AgNU)j|`l847)F7VKG;7F4yVq~Kd!k`4LCkdak5bPA0^*+$EE^?*`iy+aQI{gDANnGfhn*zoBH9-?W@|Pm#tpE^2yV|~FY}pd&THTu<5bD|m;|gXj?wmuav|jtpasCudVZ&~V8q>L``MZD-^)2f%2Dk68XKDXG{<gZAEeUMuaT4^-q#LxuIind`9~1!7CIj^m(N=NH95g~z`o96Nv)H*c9Nib67hU?Pt)H@o_83n$Mm7=CuVNR@eE>W)`w9|+zOVm#k&FY9E(*6bbh|Vr#??=Ue*v*>8#liQr)J;mj{;k!UU-6J!aIvh5bDvK%#lW$35CZBG+d-k#UeDKNIZ&?K49?u?<SgHcJ^=*3Rv1l9y!_Y$=Ebf_GC)bEUALA?daR#;!v|2xJj&|Nr#L>0BbWKc&C_91jIUgwGgf%zRy>oMT?asjzGNcpBKRXI1j0Ty@Kxt+^HH)=e@x6|0q?K^XEI$G25ItH*$y0m#!5I#EvhhHN_gh6}eCrj|4AW9fSQAU>eYogD(RlnR|Jm2kh2K67*h{zKt-|zEA0={<OY_ZGOK!DDnad6$Y3WcpYe3A9kRIq%_xMmxWYlo{AMPun#O-(RB~sbTF_;x;XDs>2v^3F>Fa`SHf{Ic%er0&>+;A=%1|zi}4mv4?B@$sukHJ2juGtb?_rH)H|rNKAv0cYPZeDB!AQA7!c@`4!(3Zh4xF?#@bsvR&14`g)<5qV~=@|$SERHAko|_A|;yYPce(&05Ct-JdUQY8rKPfF*YfBwHg`35tgt>6{_#n6?_;`awnqE2#tDf2HuaQsroe145Lb)4#||OHVIi>FAX;@62MtAMTzqVAWA1%KP8L?7$KFMp}RC~IR(%99)IXxG(rR-<LWwX6J#<8=4>FqMoHU+FF@`hUCQ!IKrPJ$wWP9q=a{)l!-nnjHlpfmZ_LSRq~QWlb_?E2h#2CSrR25QGx1`TGpono5~Fk=*5Efo3e}D`_XixEy2hH^(Q{U5IEI#Y$&qL*6*4&UN6$oA-lPC}Sa~h)f58rlPM(N|9!EW+o?tCLOwA9T3wNgJ&lD0-Qf&b3N4jBLp3llCilMd0dh#F9t5%df71+nZddJp3R$4g!%SXR1(GN21&Ir~<A~77)f8l{l46y`xW--sv2!5s#{1Sy5J{7zGSrQN7x2F<XUrSIgcH({|pX*XD;nj(Q1iI#GhE6A0<pMYPB*0F(k%*YYvZ-pxR6FT}dji0R_wBTil&>%q?ha}0IkVt1fVx8>Wg#a9Ou(&_siHN6k{%(QgRl{IMaNFXG33C^%f0&G7jTDzq7Mk&Z3@;Vc1hBaBJd_KQW|iNVy5I*VIPi3Fa1!=@=z7B0fl)LaxGJ&ipx)j)fb(6`CmI7jmA$Y2;5reKAt7(&^jfZ7d-n*jP*YS_BtgDKch5n0;LnCIAq0OsXUjFPsk2D2sv2TzxIqN)>JLn(s5edM_B&u_o+zJl-Cl*TH<YGw=;<<<aPHj@NoOtsEROBU%@j<pm78OLx}b;-+DksY#f>s-{Ur>R${s6nXgEAQDIjV3C{ieZlQ3BYR=(Kb+B5=#qBwWe}i+NV*>xl6L)=aLoB=26ID;p0CQCugc)YOd}&?r*$O^{)2S;*zaka&l(<eaInbkRnm)5<vAHt=%r895Yhv<+8$-iT8ZaAdw--tmP@r3KCxk{6=z!qDx!z9)|JZUuHivv634;*-2nj{n@>7SxAIsjZT2U^~cYrGSJBp@AEGA0P^+VJwgYp4JG#HR{h{7yz(eqV0bYu5s00`Ga<1Zs%ei?VV!&Q-BG4W(uE1zgL(U7MWJ&WqNV#`R*?R&Qz5zIM=NR+iY)-xI{ok=Ef&wn@-tS`7B<2;Y!!r*}4>Y&4s)nJ|Um;Rce6U~+Wz-{tipi{uxzE~^rhpC~twQNc=J9`XJLnWiL8eb-&o+%wrrP~?FG5qgBB&Z(nq%T#oUZE{|R=<qH<L*P_ISmP(ZPV$nO3Tq~cJR2kR?l|ivNnXSAy|CEDtf2)`@qC0fGWb@XrQgs4gw$ly*2&J2pi_W7`K($F7%H#d*}OwgnXOH{_w$eNjrdt8~lp;51)60+hICvS-F;Odw$Tk9PSr`o_JxH_SQD${OdcZ<v2RvTzQe*LR(dN=@?L}4%O3#eCb;lkFXO72T_2O?Ik0-6M^2Zc>&?1m!r4!xoU$#sR0)10O1iRR+G99gzR2&KeS?L;|FYsm3!v10Cm=Rnc}PLFsJhqafmgQs1;D|ySw|&ZU~)y?@LkWBS}HMo)ZhHAp42l*7z*gZC!nGzFUiO2}xe>fAeGt#fe%|iijzZae-5rQ!O*Vo#h}X!JZC}KD5}0Wo-R=Hr(Jk0~lYz{TY$`V}U;M_m|ECYDX~i^bgJ*@(ppvLhZ$U<*?pKas3P17Z@T_fqsA&4);NIgmrjNmf@E02}k^l>WVgWzhsNvQnv9d%)}Jt#qS+29%9p8rWUNbT!ZTnGo;V*6tE}ILA%==U{_VYM>atzq<uC!X6!0wfYGII@kBehl+E^32n2T?B+m)-X-{L>seW<dc)78#dl;kTrhVeu)JcMOVtNE+=ry^u>!m*<6xSbt^?WUvjjlDkigH{2`=hJi<0#%dtJF?GV_q@J;mzU&)-!(1`Y0N4&;X0_QG1Bs&7;?py2OafZUYcW!praxmXaU<@}4Yt?j29_r*?&SD0-T}9u8hTI06_G=Y?clf>SQZ$B-Mw;L|{U4fc_OLNGRQCtBg*Ag^v6X<Ff!gLFWJ6BO!_9>7?Gwpy{7pQu_4SY*Lb%FL%flVbq4eD*Q6kMQ2Fs^nuDVSSZ^Bu&q|E(p?KBYcu&+I3L&)h2Q3EXl&I0c+M@ePgkPQ<vV=01@wr&(&~5V}pVBX31+!XKWI`8FmrY^&+>bn4xLr2K4O~WRFwNKQ-;b@a6h;(-3)4BBo$AAgrARDH4FHYby+$fyB1x+k*N(Xn>pYC<kmx0cNk3G(dB6!^qBV>|Vl?1__8%RQ_i))U|d!)I_vwtq1$Uq0Izqd>dKWTihxw8w;XLRRplc1cm^J0Ez&VX3W*l3XS;8pTgI~33Fw`?|d&v+JJ87ax_3<gkRmp8QJfA^b7wer8wL30Z9uH)-xi>nbH5Ds5xqe0&_Fp_agt(Ny?ALA%fiG$y)mR`%6DikVr^yQ@&tVa9;eJ|L>~0n$O&ywQtD5HmFXjG3jN!QScJP<jP)D{HDLZ`<rBY0tPqV%fcAnggO6D8ZIHa$_3O@>LW$DH#mvXw=%{Qmbru4Oq+oZ0{F##MZYncvMi$=$8{~UD>r4ILatMjMnLhpp3TYr_Iz~HkM4CPhj7jFpVT_JZ5lv{%FD>elm8<xFimif9F%nj8a>hW(7JL*gK?dM82@P<BFC=q?X>1f@cX<^28}(G8_t$v2r1o~Y83J+^wC=t%_&76hNHW5x1W>fVR#VQhtW&5R7=yAN|NE?^E~eRHciwW0H0CBgGi!m_TxqF=^}DnRBcYHP0$Gzynato%R<ufv$gMNS><wc_l9=bO=(w~zbgWUS-INan@=e9pPR<AvW0Ctw(Y_rXSp+jO-6^R49g1Ae%V(GgD=N0)?8RM^6pk)xi7XnrsiU@HIOkE)*Sr`p<$e{z?H#t#J}DK2{I$Q^C!nnwRbHJUm;a_1`o98^QGa*uhfOv>M6UxmtV0?j1F5BuJ#(M1!{bSsH!3~T9*wdl}7t%KrFli_{b);LC$t`4r=9ysXHr&+V~tzpSzl(9A%E#taRJ<3IKC3030+#8V?HO;b=UXB=MYm70XiiS&1z-=}QQf099b(pOVKFlg*Xp7saxK3H$PiqjU<D&1$3BpcTTm-NYaz^n0;2O8_X{+7;Y9Obn?M=CXU(<(djhMZb~9!R1LoHq+cme{fLFG^g*m%tA-pnc)+Q4Y0|+07UCI8SnzKXAPaqwt<ZTNWYqq5&KQuC=RxFAYn7MM8W-?5uNIZnqx8!Y!TSx(n4fW{lx4v!0G@i(|o3m;)6Obtf72cM-^`k*v!?%R9qQ4&8gwdtRaBC8BOa{sk7uQk-<7SR<p5MvMeJ;&K($~z6>XF9Uy%anaTP(Ll7%_aRzDFPaD%PJ~W(7ujyj?Ydx}*Ei0&vX0Zeko5_@#Rq{Jl?T2xrVI*bZQm*z{i%3%-LXIRvOM4s~+dFI|@O#}{+4g{cmYon{k|#T~S{w!fSNM1<gx#K2C`;ac_t32vfRr<fy}^>Px$+1+!AV$zRF-+Ero!nG&NW4!GY*gludghiY*JEF^61{JNc1FR7c7+Yu?m4LDv=1$Vze6``t~f+KFPP5uRl|5!qQCR?Tm)CXjfBG%Pd)1RYLC?a|avsc+C>Rc|AqXf4`T|WOA$zXc*+s&fbPf!zU<#b(3QUE)XwWgBUNKa;|i9;sJU>wPv>Bc_Ea4xOe9<8OYx&o^$<D>sj0UK~?{~&!gWpEfEe6Lm7wRRThG6_WIJ&q`qSW%q1J8+dUVSDXvwl1kEE#I0pzp`9u8FuJ#olWK1t4Ea5Mhi(3Qis0b0V6}m`0BJa&WcGK~FuOtcbuWUy6=={CHL6O~Op>o-cfoNX2+snm(WJD_?yQt4!G@Tq|(g_v!cu1Fnm<^gW_xK^@{*3_MjLzq}`mx`EbTw4J(AaL?4`{Xxrhh&_Mx=@%aV^0#$%;~CwCb0tK-RFgB5`d1C!e{q3RfxhL+_89F0ySa(YVA{BUtg0k4vKMOr`JcVA(ID<GRQhTZXVARuq`@*;Y^1{|Zjfz{lUiuz~gC#S7VCyT-VOLxDktBM#?rgs@b=k%8g~hV~>wLZCXLbH<D$9(zQztYt|zC#?fmmxZpvS5OJ3^1%aqb8BQ^_<%@lM_zbKQlOssn<vW`OStAGD`mWily2kTq<+4sZkZ3kB{GM@@*$YiCsU}r;*#&Uv@qoyg9TL~T8x9~1<-mP(Tr)PaD_M#N&3+drIBa+t&Ck?M}bK(y|E3Lp{7UIk%bl9UW7{tzp16}KaYY09^Le1RSBqrhj~Fu)R$vZ^=!!O0@A^FKp$%8C1>1*5^N23=LC1<LoYTUOs(T;VQSZf#e;F@I*O~0l3-ANaBFvi!m)cv)Byo>*YOhR0p@xVjxnI|_j%^#cneAZ5iKU5_LVrJbgyo!yX9+p#XLG(;iG$rv~YqZY_UC>UUXS9#}P3pFQZ?+J-BHX!EUgoB(uA&EHShCEB?Nw*hp?>kXD)ku^9G|rEawNO{nwY;lbdNuttI1t&*--KG@#%88>eQb9Q=w?GAL|4aTTQp}^?jcAe)w49W@6Uc>#;iz9_~AD}2TXb8m1O^GxRoDTv|gJhQuf&9t@fndKOI0i+t6}^(plVj(OgzE{5?c;x|_I^#oOWk!}nw<20c(B1q+kpE&#e1}0P(aNLb}i_RS9=?)q|ankKITU7K_)yo9uLtanH=vJvy$1c!>kgvISD}Fq+Cm+oe+DWPA}(45lg6+yR+AW>#(@%=WLl<(`Oex7CZv|KI)9lgW03IuXkU!xlx=bxQDicERkzL6C*@m50XrLa3w8!s)e_Hc_|HpeB=cKl$u9_Qvr%M$Fq+;HyJEvc&X7g3^)$Z4Hp#GGsv}Px}HL|?;9a#S}zi1mPO8UZVi*pY^TzuHExzbpmkLu7#V6)oExy(5r9Rf#;tLPZqCP3v350Z0A|mmQ3rLw#?OiYR?aDfs%$1$BG1Rv--@LF)O_Q$IVI|<!IjMz6@7zz!l*W|yMD}BZZN&mvHO(m4X!@%iP!<-eJqZhAH0p`Ae4rKimzC*3vE&a5E1qul~1}dXUTt6aqY1qB*zZW3^&OBIY1UOS^(g#ky)0%#9z59xc0;OC+0W!x&tn<d#TG!BLYlG>E;_^A02J}z`Fr6^Kf)zxl>UW%Bo1&AU7nH%Q;X(O?|2)7ZtpCA2(ypc|e)C3&g`8RfCM%uC)FpE@y<K`A9xv$OvEO6^b%Z`-j+b8d2DK!*QZfo^*>yeAZ*yQ!*nc0*&3V9H~TFNF?V*q|npE=mD@wH51ovHxwRticUc?23PY=mhf!Lc9&0iYmf}xy0RS&bb9feV0X;_QG7yXyC@RFQ<)hV-OEL3Lej`6oV>();uvkUUi*=}@gszw!~)WfBW#%Pk>DFX*MxX(K%n#7F7a9wB-C;4<>(c3(a%M-vEGP!NL2^!q@iVCpZYL**@iX+LpDhOljH)rE?|e&N;YU@0r+iwvx~rZtGya(pa7wykq-J>YkAp5j#58V1uwoyZd9MF0hVkx7++>Zu5uQ0^UEfPl`|=q8if4V*Qh88qJ3NaAPE|@6tskL@mgbw^IE0AD$QuU{Sj@v<3G)t4cj}w%rpBTH93&cOklx%k@aY}mXg<C?+99s8aiMjeDU_Bq<9@^;p5Gg6#S@SeguUO$jK=C>5g=~U4tr4(<Y6Gh366!@^!andShJFrvy}pUR;C?2fuph7Q{L#d1f8N&pZTqFNr{}^O$;ODFQ<EJlGpAkH^M~^yIuvPN}JPgB1KBL+l;co=Z*iI^W{p5?V0@ZJrR*Z@=K%My-HX5-)1TF%qLHd~+yBPl>uu3H>%hE6i0TcOTtM=*f3O)IO~WLl95<?13bT{d+SL>-muwVFI0j;7J@D?Iq3Mh?IlcQyAY_=5beBs0E?Nkt&R+7z2bxQfJy4A8HYg#1`dGX8V?00OnLoncy*~DppBDr8<kS&7itCqJs6xN5#?^32HB*nT;|c3E0)2|9pt1c0CBY-MZlC&{4toIr*4?&5V9uAtUXU9Xk8H<n>IM--}>uS=ml^6wS8yK{%?Z+}Oc4re{f9UVaT!Wv`>uVk-M&W01v2(Nsn0yUtc9wm=>5qcw?QWi9b__l4*b2QUhnY;r^BYiSCIl@@i{9jeKpb$)_*UgSzA8B)f{q65|7!{O1YO+(5c-L|5Pvl$~0d)Q&b3LNa$Am^IgI$cFhu%>;h4#+A%e6Ixqa)TdO)3k%1ih(Y!tJnRMUK8wZ8!E}z_91#lC+@{2;<O$MR3^5<=w!~##8txJZ3j{yI_tY#=%cjjgHX7Lf`k8r(n0Nxv2ARbZG(4Xbow>=a-9Yn&ooKBaP`aq=vcb)3WX;0k}e!7TjIgB$!RhFukuQp!kr(u$;T{`%c_zCoK@4O-m$us0trw*1yr`%PidvCS^Xky1WXP!_K^uM`A+(gN-VwKW^L2i0v~tQGbUM1$<p`+@k<6AXXt5Ekj<T4U!ni+D~S%}&Y5@}+JqN7iA~{%QO%epcSybkVC*~zKGPxr9ZT-Q(LfEcEO%BfmHR`Bl{@EX9O{-r4Q?JLqjzE^^wGl%+o_ej4V-GeyuX8K^c8N+lkZO)>Y_L<#AMtkE<7b#NoUXvcit$@bsM~mR*Xy{i4qO|lh{(x$U#UjZxm<HEAIq~7P?7(0!?5ue)N!NU=BkuKm)>+K`W1dmpL;G75|sB1YI|X@f_l<W3)j8Yb}R}uEdo?RQIH$J1XR3Q9nzyUqbV`(4a|V3eZqjK-7g1F~1EH5#byK5f8C#qUZ{E<pYTf>u?5zh@MSjfv@VJLUdqSsT7*1+pjielZ?RXdI_Y61N%Y|_gElR(6!t_orp@AU(=|oz=+h)L`h2A8^uR@H&(f{5VR*>hNXIFL8D-sdkJQQOrCVqg7M|z&wRr<YEG!NJ)*diwMw}oMYLcfwP=}@l+c72s`))CsrI5HVi1z*%eHO*KlLd0NCE~_s_I)#iDnnkZqDwmj{O0=c<qSJm2{?GdnrZ@$hd42L<)5(n@3^fCVseNah;L*1-YA+9LQ<s96v=Lx(xw=Aasv-@<?E!fds<;(T@|99FAF7C?xWD@!vdDuyQ?%DiW$ftl)SANNnQZwi#Y-&O}O8aUgd)(`ruxbc!Qo0evQ-X@tmlMol+Ix>I~$DgpC7x)Bj0KxB(!$_-)Z(V>n8(eWSv<76yF8S=Mv2M+Gp_MM}v`!6ZTva<$xV65oNtaHvTyI3{Fiq)645{^*={e+8VDqXW>bXeXVAktzl;(M6+*iq<QG~z+pC;7aNQzHiiqBhKw;7-OnoF=GV36iM|15nP&P&Ko9QWxk}$z@cuHC5CdVIp=7M$T6knms?0<$x9;v6glo;9e`}@s~>U6VW=7&MM4gSZv6j_6(lU#d2lSMimlafvYm0R0;8CHCt{P(ugSe76%Z1CVs_t#{!dixx=7jMfsTdg(DS?Do8zb4W2bd-QYplRJDO9vtt1FgN;_xL^LfYB*(K+_}NonQ5Eflh7S_TO-dhD4k)2hi3enIQI9>Jbv@=9u9J1qB(&#_W%x})wR6%!Hv71Zp>pEjn?iR9#_?;`xU{yKnWNy~TpciWJd{$kRNNVN{j_p+84p(*0Lp!cfQ(27fg{+D*k(VLPSD3Loi)9<n{Y*qyax|t2UQrh{)r@eiqcW;!0Ax(sC*h^Y)#$hBY6^;WxOyaAWP6(%Y+(L03Teh)hqWfYp!p{ENcbBr8N*sT;g|Q51Fd)^Z{8mTgTG#y4=HD7=7#y=3K$J{xEt(gxt>~7kuA8QZ8XoV$$ZDk@#)W--J+R6Hv<lcO43e{KwIkc8IAzi*PrkIY+cdV)7}u_I%m?;hN2|=1#T*Cy9<IAFnY}k}`%VAdJyL0C@zOH)qyA72=}c{lyUs4R=716zJ^22lvhxV`)Ty+$z+xs<j`aY{_()#e{i5pwQPsMUjLk!!DD_7I`N3ovrHt>ND%}<4+ZCU=a2!#D`{5@18heTU(GqFHu#F^$D>gLc&H9A0ggz#z$pfEx7=ByGzQ+^MsS$^SM&}Aisz9{m}nU6<haRR#^yMtAdF#YhhZ_r~+s0?Lv+C$%dSAR@+NJ-KM#XnVUcu*R~0vqn$!_xHnKS98OO!*zY3)lLOpWI&#8jP(X-SO4+s!1QKdCl8C|veoC?O|2Q#B6*E%cFJq^)Ff~wqQPQeSAh|$jT$Nx$P;2-nc0ZO=6v>3nfn&YY<AERtcs<ZTme)BZog7P$VsLbvSf+yYoa}Iq0Q=(vd2}u-0ngdLS%im<;6K&KAu_Wqx~1Gu8N5MulJ#{Xf@1bI<Ph~0N@Cm#z)JOjKuN`o-uNy!|M}kt`x8>k^1}W@1SLS6JJs>r9ahoj6=R39K=rsMA;>3=u}LZN#>So?nAaq^;zuW)LBFPI!kLapT#D>cWIV_xETH!&Ah?eZVe!xU7}>ZY0Wr@`NSo@%Dih1V9XRyX2di&=X@beh)VaiAG@$L+H<1`W=-Vhp@T8<0b1@tqImMDgOIZ=cz}`wYKmRxcneXm#<YR-cvkdYq9`Jghh@8Yom{SPIvt>lt^9&?)PV_zaFcWD-(lb)xBcYCD5q?@Fp;Q($14tT_ZLC;qml1zRQVjBwq;vnk8vlFpYVT!NeyK3gix7%36W|v10zEj{A>{6Ui2UPyt;?x7tOfb<1o#R~@>$6ww_CYAUu%3`pf@ohHV{aJe<a6o6+j`?>gtDXUZ#Db7xtN;oLKP3N#EL0Scqe-j3I@ZObgS4rB_bV^X8m!a?SHN^uz6kbl}7Xg*ZKq?|kPo1he;1`;#>7AaFz41+eQU|L63!+L1CDMTqa(PgO=_g=7_(ZY%^9D*UGCH|cUY`gvD+dreH*VB-pBnTkow`bAB4XN=RatFBbkN4SSmiR?`?fr8BF3pO!6bW7JT`P6>~@5X}#6mlMl9stpEbVhckn#hqJx)l4|zJ>gPA^eTsMy~ZM(NA)qT=^jn!o1QvHG7v*9-1s~gClQoJYt9}IvAFLB9ORutk%l>nV<<(Ru~HAVRj4Z<Uqt%QQv;2gybgmu^aj%v}^scANbD?rkRa7hSQ{(LsxB$EtcD{Y>LOdSfWAfre<ct8&;cj&Ne)bz!O{4x;4Y~mE#x|uD_ixT~}9U7S?z~rdWJ{LGxC8IHEdj%4!|ar3s(>TS`j`WBx67X8S|nr82b9I)MQ3sAWFijFvfF82cIJj<8VzDkjlMv<<yt_S-iirG`moIQw(*z$$m~ddT3Hw+B5zk^q~p+LNqKB-$V>nt-{;0g19o(6}$I7%L#c00;q})b*A2$Om;JLb_t&pxs-34-M-~-+xQ~wV+TCS1c&i-8^BuE!kk?c*MNhWdi&}{@wOWudO!`Y|~fC{0>?eUIUN7*w4kF7wRQq*91Ta%I^pfHGl>T%_EkDqp?nt&%@x!f6hX89Qr<UcSt*uz>qP4=z-^$)f8$M-*Yq;JcC?V4_p!_;hv2)sEP5Eh0Nw*nrpPO6HO8ZI7qs_r`5jpl;c(|X4(`Yrz;0A>gPi2A6(aUq(2DsYZql$5ETHy8Fz0W1Hj~aQRpxk2w&)Vo(<RC+-h9(0l^&kP6loc)OKbix_4B-l@Xyb+vzLNBx~nP-%)vynR6$8$9da8?4$~qMT0=c{6C<olpP5~@2(srvX;_Xo#6gjbLY~O*3e~+(Y!R;M#@q47&6LMFA-XVS+sq6=ojQ<{7Xv^cpZ9+@*SC|87N0{M_cg~Vgq_tn@+Z!GWk+T%E8W^jwY$lWoGwaLXi*hGbh~B`f#9(|B^0DUl5uhbn9H)Km&0RY`~fKM<-c{EzXq;kJ&MviY;z#u3^(UYzw-j93W#ZH_HC=I6?S;mC7&kq(KLqn;`1?K3@BCEWs>e$~4A;3?eqYyQBd7;<=g!c6qt+jd{LyRB?dSp{v*H{H;4`US|S7q8<(Z3&uF#ry#8T7m!FW+XqQuX`=m#zm7QIhzVdZfqn=}j$y+v;s(*9B=J>-KbJI~MqKXUTPpE$cM|555d6~#_evBqkJ83_CaVr%%@cC;>($!d6L8blEH+`YU2+EYqXvr}+kGX}>~JlgfV*Y@xY#9+MkA0Qmr1r9F3H=QKFOP#;%~xhyqM1)0}cA=g>e!R_`bv^Po68){OUr^fhXzDk%*xI9DW815m@|4NsaLl4emZHpfkn-gLgF~?@GytYej5OZAi^XcJ9~h!dd?U7pS`gy_sBkfR?fSq;Vb21+n;=^#7@H`6z__J+SNRXB8$IJ|B8QS#`j<Nalw*Gj>pl>0bwh$xcpIRglo$-ZC1jv4!v)>W;jNakJg|`-o!jl+!<{VT->ucb=sPm6eNuvp(sHaD>uMB|4nF7^yPzuQpQpx1xQ+|D2Rr@5F~SBJS<A&x{a|c#Z*i4)X-I#X>c@k4gy-$w)Pa=nw*zABmVYW)Gv_Q$U|x$RrjD10KPK;tgspg`1Yh!cYewSa3yL13K9EA2U}jvGxpddJi4b_TkJ?GDlxk1&LHN0_0Tt-$`^+#9~E}*s-X~z*C4rhl0E7Y!Dc1<^<NVej!+?2KJyo3}7s(_Ey0ruLx7fuf!%hPoZY(EZd6r#0gDyIT=Lt8}CYdz7citm9MC0lPnjiv`VGtP;dK)Eu=GO3AuYt?OBrmm3!05%s;PK?lM+NBbfO|8B{zp%gqfF9N<w+y-QE`=Hq%l)P{;6qt-WExUwJVvKY+EgHmo)m7M9Tq{oPLkeJ}8GaxW395`nThr%kw^LeNvLjRam(lCJc9yH8Z6Wb!Cxja)Jf27>4)sp7^rangKiXQy93gE#j7|oha5VV@!&;%Zcm;}N*LIAp5Oi?p>`t*Wazj+rey<<BQyu6m<0o{GaTq>^75!`5%m=}R%$B>V481U8*dF<?B-B2^hA!Ilw&E?IDl)YQ@B$bpRy4sEPw;h}Z>XZsp%4ETk0W?q@jX-(brdhon5VB3Al+75GqcECZCv}>gF(yMd=yR(mdJOJNZ6{{MyoE+IuOA_6dosuRo^t8rv&41p!j-4NS%-^OdN4sLwofFuB+IEof<Fh0yM+|?mDWy&7FE77?uH!|T<fIkiadN3`ZIzHI4ZMPiX`s-2|M87&ii;XaT;wIGe{tn8g#wU2N)ovAayg|_c%$B0^E|2CA#S@@pQ)v%BwC(@xrtZ?<ntDWF5U1r20S|X{(?~4-f9O4|aJRqW7Chip_BJ3JlxF267wuMd{Fa6MH}0s&F4=+;jEENd4AQKju(?WyIPtyOFO$;;n_<dY26OYQvI<%!}TwDw1}iR1qUVoFL|;(-$Pok4n4b(OZe-Tvmh}s6rUat)^jvhq{Of>(ESxD4^5Eo!3UE8N`RQ76ZmcRf^ND_1RP2C>w`wCJ@&8dd$(C8Ok8+f(E612qji&xkO*V*}bx1lZ6}auUEk<>D;R?x1BuHJcbFuB-nLJ1+<(^!P1)2dPLI94?f``yAD^?R&atG>Egv)X#bWq92R=Wnf-WS93WgIoPVYgZu=`^vtY-%`+t3k+YDiADpMNBDx-%oXf6k-N;1~CK|nF{ge%1vaB_>Khs4E777S6tHIeeAqhat`|2W?VEF*<Dz_K*-2YnqxC^X-J<e+Vny(m2w5zZ+oh3goG2+BK3Vb*I5tTRk%;#}H)%k*ccJe~`&-Qhk9oW$ULi&NW~I>lk(u)K?l7gOG}VNwia4jnotA<XkI&xQHSo6awWh0XExt>8AP!F1@SU$H$wVs+#bi<^Nui5x+a@Es}~qKFD!!1J@%26Xd4S2w%!pfDWEXvjd-HYyPAlNH0g`Q6g+;^rt?%R@rMjWKgX4L#+q!kO=CMFqqGI*U*u<9Bri#Zc?G0;4#(TZDdP`5rN@CL@Fb2Mm|M)<+;9tGe-5%4KP?5Bgc>58agm>xDF`*PRgt4^KX04WW59iGfS&hYFE3O7`|3HAQUI|B$5g4tF(n+krf2<VE`W+oI^BQp0BVbKzr!0N_YjWM>J=5W$!aI2M57glic{{`Qx`{Yip9)WD_VK#78A0lYiJF=lr7RZjQ2nhEL6R`ECFJRk{U_CxrjefwL#KJ7?{<7<Xmz1Q>MgBl^}7K#dxfn^lSko?-)1cwA4i90DLu2DvS$E0Z}2NMwv<R#;SYu+xJ)wT5~Map=0lJhHcMoz%AZgmr9gWM($lhYcz1@uqsSeVc=#Dyp6@((J<d9uqtuUyU=4Kmj-PC?srWWel8Oyr)<0<(jcx-xNutzJYj3QRyCe@~*09?8_2PvjSrV0xIzh;G-@NO}f8ArxpY-w=ZaB1P16b>XPi!U$%D9;g`<)x3j414h@0$w_;m2jXY21n7hWUjO>5<iR?`0L+&QPjWd=cT}PRit%~(c5F<Zjfrb{hcl2qj*(7bFLG8!0wm)7AN^O1*OwA7*2u=DVp3HPyy4CPQ@|&jLX{yLM6Fwpc8g%@lCe&w=gFQZn6Vn^AANA^q%|xMPXmN_wSx?PIwIv3?a!Y5e$(&*)Y;)HN)bftDnRI-x3Cq|Q{Py)@|nVO%*%p*1sdoacnq$2#6gFuHw3QuBdjS#WU;A<xL%|JTfn)7G_b1cWtD^NVF@Fp`Ujjk0D?=?dLr6%%Oc%~0$@Ta<)(%lN?ry;yZp~cbrN)uylTqasxtb0umNReA^kgP`UU7?2x4Fib@`t0U<s;IS`i7Ln-@dY)e&GsiAm1NVI5wjvo)I&a6Vo)1&FtxH?^1`@U(A0s9>NIpf>3hZAkqSbHHfXU^%qFf8R2YpShc~-8yFK5Di=A{H5tEd*1WWf!79h)o4#hjez;F#sceGLxAilBgW47XKbZH@27r>V|L(CS<Pga{U)=Un{>$aBItr}hOY;1@&h3=tiaEnU4?<A5j~|Oa@CG2lNNi1S=f`8awnje+Z$NCT#QJS$iL88u^6n>w;G5Q?g`zc>&|GBJtU3(w%BKv!#1Z`-~$MR`h48*1tyYFwwDwn(Vjs}v;e$QC<)IxF$yq4J1<xQEjOi*?-@BP4d$#CK>+B)F)A~6y`tEKKRn=S7gLqw_(?7-va`POeBNoX!uop@Jcv@xm8Ie*;O9l$Ku8tw$p5{-yVnxFzL3#(dHzkGt9VrvJRRb$bnfEO?(-@YMLm&#H{qMAWQ^wCikt>B3X6D7Kj5%~>5JNeb6iEK+=99IC`9)S1ZAMw#S$yh0>cmT9|he6%r)M(TGpR0qT|Xt-JVC?=PMJLpA{&W?SQU<=<(ZRQA9EP^Jm!uj8XGyKSRHq@-<SDS?<T}x9$}ji`lr5RN<`kk-mv!Z+mwh7|o)#Ja>34AR`Uh`cjCO-FSyReU%fZ=Vi2a&w>$9;2ui`tiiX}FrXg@dd$mcZ+-<AyAAONc%QYZq|ju7&!w@qm9b^)9bsUg(#>=~-rb+eD+P*j1|>zY^Kx^`0yXn1$yQX-uNs#jHAK=F3E`KjnLA>S^eBMUlT(&b?)qYi6lP+8?UhRXJcDYWUp8F4)&$*75`|zdK5hal^tw1UaH~jw(VZ$+@M%$}Wvf?|ay1H`HPS;X@dOlgdU$>fny)}A+Dl^ymW9v-@i&LV(=p-n2qU6Dvq!cpPWU;xKm{ulF7nIH-<qv+-MIW&XP3fqJ+<W2Dm%l8?WdDez7e=qj5&fsl0>!M`T_x?`(az<|3Dl5=yPL%?97}{$h5jzFXS2;4G>S*Yvt2)PZzDneWuc))#Q+pXPFxKMs3<LfDJ^5bm@2OH4w#e(<|zMNFoT+zmN6V1OuL1f)*?T@jujfM1N468qz_PW<{p2cIif)NP(a&-DMq!0y8ms2!mKDpRrgP(!Mk9V7lZVULk=vAsUX(dK`X(Jq~*B-9FwW%;4b;9ayCH?ABj)+$uEdF&_w#f?cVvJ*BIP7pC@5HweiThwu*{<faumK0XL8(4-mki|Qux6?&3TWg)m>ZOb`dTw=p9_#!A$Oh8aVUZf}^KjXGdXI~iQjRNB@riZj0P1k40i2Nl8q4;4vGU|EYPE7y&V=wEJY0Ow>32V-$^xAFw#%*P6>D1{V*_<eFamz2NOleaEHG1#S5XI_%5B7SQU}=B2&x;Hphs!sv@zf$Q#ZaBim&RnhQ5wk@$>4K&-d<kV@hNh5EFWSe({LoWPe(WDC1PKfz2Hs<Y}8KIARDm{tfrJbNQtQ7Nvxxw)br7CRvm0Yb$1lJ7j0ciEUzr5sgbL4+L}i+dGZ)_m|(h~6Q6R!2+}&MJ__`=txec*b#@VVuB}$vb8H9+3HH|?EG1&w3FrUBV^zC{4#N&(f-5u7=i$dx{jU$-=X;i<RUKc*qi-tRw|2~3K9)nf(@hGBfUTs|y1nb(@eOI~tYZ)FE#eUC2O-pg`pJdq1Fn+rQ*>V<6C+($iJVb7!p+?R%ZOB!N*87BWDUny&DS$ItFz-u@m8m;CedNX*ZgAJzPVf4X=#+BI|>MRWl^fCHL?}T=t|wct?1xUgk{p0N+s{gkG}IT)dpUC&PPg|OpJEv#DGLc9vhu$jn9|yWS%ptY>B^iPYCfxC^b%CdZQ%otpwp`Ry*R>gIzl2o)yk*@PzLF0Z2SUbUzvv_jWLs6<b0f!CabbTtwh|E5pY-i0FgK(2QP$klPh9lgIoowBiI}{Xu!5X#4{JM_8L6+=+8scsr81=QHsbMI08(ys)x;i<$P|Pna6p#6=V10R=wbCXp8Wn_@b{m6ZE;g}TWdpa=~!dJkcs?w;O{RAOdQe4yYJiRUy;UzmlrDKW)6E7<9$*RfGd_MaGBbEj8VZ09b6!0;~mL+;(Y?z8@HM&kK`$N5ptWnK%>5$O+(;w;qBD2A^~;(FQEGuzaoi8>lu^~vW1lA6ULH|qnTpZP!&SGvQ~R4zNa#{IJD8`$Y-MyvV?Wxj_P^wve;JQ!L$$yJhBSqQUYWsh`GdK+*2CT7Ku6-3BKHbgc^<djQ8O?s|fJ$exi(`o@nu5C=e$YoZz(KJpsf>Y&-f*HE#Oa-#oB^uGL4jfxRm#&QxeG1G3dX*3}?9cQos~;osqzJkt;>p91%i<yaV{N^$MxsCQD55c!8~Knti)xf&wI>A+B2=L<W^WxQ8eN+Pl6KStU+i}<XwsJsF4aW1Ct8%>1mhNYV&*ZsyYZ}ma&5Js<+>z4bOCur%~Rci2bNzl*wLsdoKh{MnonHPg2oxNM)WhCt{(o47!cx*RO(<k9z|NrIY#Ih-vIU^lDTkj95sxRc5pP#JURh#TzOC~macZOCUy1GU&6l~hacBX!I*Qjq$D3a77l_#`VO?QtkE}jR{#<-_1V?Eb7?K7t<N`RHQaes2+sy>d>a$bume-C*lWz<W5IZXv;_cYzEOJV9j`qMnbARhK#M9>N)S`y<SVB7(AWGh!58o=*~8+%{hiPZRN3$SLvPOVB#VG9s$$uwz~h*pso;`YQ)S&TJfO9z$h})DeJOJPgbdJ>?Cf(5`(9_x)QSYgMt_e^laQSJvASK=satc^f5+P407*py#U=MFk(V5M$He+a{jZAL)}0f6T9tSvf&GR1mJtY>>Bf+6$<F5jBUzmxFkepiL2p)tSqZ|<i1C3=R|KHZbH1^@rE%dtgH!80hOSHCT_6#HNMq9SL=V~BGz#ZwOrsjjqQG<*9|&B$v@6pqM{IjK)#LJ5W^NdQgs6twN~@?V(w6Jm`!%D!mQ{O$a=LobrH<=_!`tW|mgbXggR7_jj?LOZ0#MpEK*&TiYm}d21Gdw^Kjrbt-p~7|ka_>jCaLUUIJAmpLM}^(5L-eNt3K00`T5d02#q9w|Ey4iqulqghj5XA_QA6Rb)$0XR(?l8LXn-7H5fBplGs)Qj69Wc7itz9eHI+t@7bBeJAzP1&~3%DR3hK~DFn_h4gq|Y0Ji_NGw^nk0~F=#Z!#Hp8@XGbE#P~xk_pU#T5*Mcy%T?!&o)arGcz-@6pcoJi7Xj-hOv#llmMRq#Q?jQ>xz%)m<-m~!7J@elXtZ`FIxKQMaMIIyI#$_UKzyv#DYO5WMUu^0)m7Cs=nSg_oCV9p|bI2cAM$nuJ!U%_cJ%gLqvV<Y|dNnt84biuBK<2jOu|DI5ZD15IQ3bG$XF7h<B&v>i>M_@1BRJnyPt=7w@h4(~*0nekT7XGk)H}Wpv%_^@UMOTQ^ozPy`<#1b8S9g|a|FI+GA)nJ9o&&gCP5Qeh<1sX$ecDi$sX08yZeeL|t69$+>TCSVeD_(NZ3>+VkfZDd8hT*dx0bAHZc)7Jy8VUf+$QSjkzJ<S@M`(1zCDe9j&svk&?J-c+qb#4BoZK=5U%Ia(R-Nx;FifO%yVLh<PaWDe%DZ!AbsK)8HuCJTfzt#MY^WS}+Gyi_=x9#dDdlw!$mR(d72x-viG|)IukSVE9QsH9b#j;(BdZ`?%k`7goKtwE2rB_wUDkVgC{45ct%(ZJl3q@%Z#V`O8MTM#rx^SdhCny38s45Dyl--yB0nOEic&X9HNN@4F;5s1E$^JqYP9=v67%@DX4T5a+<B=jbz^tf}l^rT{9Un^4@(iLb>JwE}wHc*OD<mRJi6lCUmPCRl7)U}$7OH|24uxW3si2@v%x=OEYXpK53B$)@07SC*GMoXAXM{(CCqV41j2=A8kr@~N`tLh$t#45u^R_*HuXv02r`?LWy_O1sU!Qds?GSHOkvD)8`)>6S&AtEe?(bC5b?QBn6CyyJ%>t1Nhq@q;Oilo-MNt=_qaf26iD1akzsZ13l*J)01Ei1%7ZQ*lOe8Fb_#sIgBwP@zMh&T+l#dTp2{&i3CF?GA6O9&@3l9-LBs4)u8#O(iOi;XaPo0VuMbb5_EQ?8o4ZLGpLNhZWl9VJVv<84$KwH?pW69yH0+k<xYH13FhNQW46~G_}ey~|5Ylej^7x=4?Vjj{dMfSyG$JzqLkvC4@GW%Gmb)a&m!cDQHHW#qKCV?t~7u%!ULE!tDz##bXci4}u&4vG<06aSby?Qdtun{Rvb-@K;9c$-;;05gcWW&(nIKvLzl&?cinNIhw>x~SB#3ZO~1>rMuXO-x~^NGm#FDl=dhkJGEvV^fq%$(!foK9U<ug9Vz0B({-^N-F)hCp$bTQ0xv&L>t+3}&*4MygedQ!R?X)@AD<dv;VB)xw9TEi`uf6tjk;8a3;8tJjc|d{|q{7UkV#^t1^6^iwjgFe?c(%z)kkfq@xU02JtkzJODtfTrhDJhV~tU$`kiDE&bAG`bng!l3RxNQ&2D?13|2RV4BpFJe)Zb%<-@DaqryJ7Xe}|H53BlH$kP5X{-G`oX{<>k->EEGUqf=LrAgJ#QkM<6|Ssu;wQ{>G;<|!V|F%;q{Ki7(V;Wq|}ao<Rz$;{w4jRnomOF2HY<uQnnwY?eR$=(84049UMNow4p`&re*uqxB@He-my(dC0%_iV*D{&daIksyC=@##tt!Pzn#olr;#c&svr*Hz4&9udYmz}pb^uwfYO=|O(WE2ywb8kNXZ!gsiwn30`UQzNXl1;Cl^r=E6Y;{Kg5ei_6c^ie+;)?TI1}(O=e4)BJYL<bI>16PKA_1ELR(aG2Wfq%QcR~KwSC&*`j1A;PK@u`!~wO2^p~6Xo_GxW6LVkFNWiU>M4_TWT|09VrT@BYeB}clm$8!qw2J~?wHToset3M;z$@$3_B%b|LLLt<@nRXgus&>m|eG^y?FHqI)muiLA=smvOOV(&j}xjhE~*Sk}8P&w_qn32JW7-k3xJxdo4(y%~x?^%IkheLaPnK#*c&?84YqG-|6?Lw-{j(Z7<deaa=Fzx;NF_w?ktfSM<!jUKB&*EYn`%gll1q19CD{1GU@cH$CH&%}h=MJ5v!%rw;JnN+PZVRfNdNtM83J_Be2Mr`lI!!4pkILNP52wFe)N8R^)3Fv)--cP^i0VK$JPQts$1X&fnWc|?tEhzi8;B1L)(>nH;e`_iy0V&gO@dfxSTzRJ~l(Q^a~!AiyS@4V8dp<Q2e+rQ4MQI-QFK~pxj*61*6sHyEm1&vFEk;8J$A_-&_+t4%h&pRH0e)e3>8t0vdj(I|lfT8?*1p)cL!e}VfIgAYN`6|$DckMB*IG83HWO4~SSuiw_I)jL{Dx@Yql)1s^6Cwek;DWwWK)UkeGL=2*1-kB{Sa^A`5gpY=N5QC(p9wU{*Q=YI3X~;d2q!YXKNedjdXB!rRT&Igwgv;`HuUzOyA+rpU5j0R6AuF!>h2U9;Qs=EKef%daGCwzR#d;WUQAOd3{+EcwxFoHYojMGv~OdKlf+f%z{=OCxkx@CI*p#j8p@<p5I~7(!c`06^r6&$-JrQ~P;lHv3m!CRm~86X^f`s0M-COBOD^KuW19p&!ce*_$SE$dy?M5Il5oHM$q7WJ86_urj+t~PqaOd>nu<|LjDbhEnNhHDi^ug8L%FSwa6@~-^cqhni9G=%V!Ip2#x5r_u$n?n3Fz2fMjA37$Q)rPbk10~6C3AZ-Q4iZzC;BOIa<c_qPlS`yu4!40*7MKDCpc8;GT|?pbx!0*IOIDS`VHUi2O<udr&9VO*)9Q6{n_T0)!`yWKHKN%cF(d9`6RC4(n>=j!o6!<|&dKIXRR0W*^}ohE0u#id1w*ltg{+G3!*gzF;+rNBG^H#3G`{OYr?SKDn29k_r*;<+6<vWDD+oc?Mr-F`#_HZ3!%v53y09+)E4L<(a`_KFgajj7h}@XER_iF3OTzB#7^6I(MK@4+Vfa1+t|eKH^dUAIR)0_MTO3*R(J)Qtv|e8VXocJlHgGACN;6?OB;2s#d$~WK0dl2N9LIHM*OsR$n(Fb%ti^$F6m;?|(!brWme?h8ULRb>NIZcYeK4?y8Hwtimb*d^ENuFt;FK?)Wm)p#z106oLeHD4}Y&m|e9uF<lPiNK5yCp$X7d!`t*sVRnmvq9SgWx>K*nh^z{CAuh-fyyIk=TA9Fp8e^JxM<$VELIigRZ`s9#sT!q8E)W=MDXb}!*s^TQV<^%_`&r>;sqc9OJcQK$`6uezxS4$Y5Y|N7Xl{@zF@Lm7V3&v@zV3*Jxu7`sNaD_?`D}WaL4$fL>M*40;kP%WHtjkZT%Ha3ObFzun2wtcd#KZC2!y}i{z(U-jX*Ul3R7beQ2pKIU6u6>7fSkhID?>3JdxYw88l+UarZ8RravH&oHceKH-RTP!N27iJuAy~4D{T_q2)#Vr)t{G+Rt>?5SAtYd$eKkk_XxMxzV77G3Yfg45x3YAZx6$7Q(=<7vW2gRE+&Pt1mHqIn}EzW1)KYcL*EeiMyEKb=e&b6Wb$$-)s~v0jE$_)tsI}XBBhuy_`wwAUY-?{J9yKCeef)alxFQDL*_ziU?RrL1iA`hYx}{JN)Zi-a<Ha2y{Zj_Y^d>?m(F}O%zrp8!~xhBxlzkGs!`;j*{cNf?CAdFI;jLmf4uw%yD@XlV)NdR#G6952#lBL;{o>fcg7j%R)%!KeX1jR_qocFMz-wn~rWD8QQ}M?<Rf{1wnBD1zhKIdBVrnuXR{o&UeeC^GmKhXh}v^G*ST~EG%RXlkjlyc59MEhYL!(6iU4`bVeiZNK|~bl{5zmD9v4$??<Z(E+$VrB%wh+cp(bdzIOl%k&5E7C{>77^nZof6K)l5<eRLId&~!Sovs1@CV;L%<g`Nd1xBo(f`JfhsGEcD{y9^5R1LE}m>gWJDs~y{ZNX}cj^9f@X`swUFa=#+Ln9b!0fhNTGYfMfOYUQ`j$nv{*L_!KeyP|SNd~2;WFX7Y)7SGCBshR8v?TpI-z=RXy4eLujBg67fG!}=C3Rfk$|HxIsOBmv;n0#x<=hY&mYw9HiWO2Ve1#H2AAZK^7w%ShAn5hk#bS>Qe1!9dUG`eM$9C4h#=<S_X)*t1{9%$UoU(uA!vN>Z4(;E`TgHy$Iwc3t@{y9Dj#uxL_Qf%Wqz@>AeSsEzg1o<@+c165g<Pr%4pS0-I_C<f5R!Fuzsfy({sc`qR@38!0zd&)VNb*{BX1dyDAg7o0qo_m()s7mn7{sOBFhCBR<_;ON^Ny){mP0y0xm^-!WPUL8!-=v@#=2Sj?cR0{K2_o!G(L&LtBr5{?@Iqq>$^5R02ViHq|P-swhg!a<;<#hDDSzK?)S+kP*M<^owC}&=*cml|A@F1oDOu+!q~Xdtni|M$uAJp_cy))23}{ky&4yHmt;i{PO*T1xr1dwpNUpcKPeQ!@$n`4K*b-|IL_I+!mer-|N)0%fB`4mLi*0NG}S{Li;nB9P?}0CXxQBoFzeqQNTMOL9K<KJ~{9w;D>}tYg)e#L(E+HN<iY8qCXl`k*5)!i+)d{seWVP(IgJ7ID}b{MUO?`K#$#Q9wk&<yZ4D*F7*suK!!(;A@TPCzu@--T4|8P7!V(58;}BI?~@{uT$_v;B>vDSY%U}R?9!Di`sy9H?avi$5y8sNsy*kM*OXqA_Go6TxHhx0s~=lBWH&HBgt7YJ**=L9Q1;QdSHz0Cf0S)TVf7IqFxS8)KvAr^AwMb(G>UhFu^Om5{S_Agk%YWaGexP;^`mtn_wazVjRsyaXCzljLgDc`i8z`Q36QjS0qCmGLr>+Oz;md8Y<i`fjZv2_h-tPL1@-p@5&H2Us>Y?~vDWfglp405m%>8S9k{zEjv6S`0_NhCNGf>@=#!?))oR{3wH~$fDN~de4)zJvXc}*0Yy6KKJ*Pu5nC_M8d7s?0iJv=MJRr<)JZm~QRzgFK61njN0UcQ~-^7mS$vkeKd(x=RZ`V;VP{atv#>Pf&_O_1kGV5@fP@Y1Q2PVAN4W&$Hq7v)q^JC~q?0@7dP;oBJzLX7d;)i6NkI8phz&iQZbBezYLvt!&wJG_gwGv<f{ym2$&r_K7{Bbtem7P=Tc`37r@i_+4?Ojc2UnD-QNEC6hOR?xPTefS`!w+m#1(K{vZSyOSLnN8>ew^+;a&vkd=}NYPELn%$_s<!uUf}TtGt{MTC+CW4hlCrEaUT1No4G+cS?z%fJ_}c?NwtO$YxH|pODDAFed1Mee7RaSEsIJ@kMjD!92Ek=MFDaPp+F@f+;r&@=NV86c%hP%eA58oSDo7vB>8p_oJ!)o>oGz3!B%po7Ij`U>)R|i8$VfaCbTpn!nL@lnjivl0v06`SwliqONFmkj;<<Jhi{p3cMfP^<q8Iq&!idG9bH2x4a+?!Sl0_%qEJJd5?Y-TX^!MYcf66!SJc!1QY(PI-C03iii=y6d5hc1l}w%n$ZOsb!_d3eaR~(c*wN8cKu+kL(E}SLTN(DZpG=Ve-)V(`4Z+Y^D*)f|{;N3erxFlK0SJL)4KpS7B7@&rm~Q+L3QPWQ{vY;0W6DN}DfSxV^9BiTy<&{sJ48X{MAPX80cCl^NlfjW7gwPjW8oy_4b&kJ1YBSCt8JJ{5tP@<jX<s?Qq!1zM9Wv6_Rn3diJXJcAZy{30JrbRmZAS#aV>nO1lRx;#pb+Bn=Bh2XPOzHw>ve^k?c^{^~5c*K9D&DULG5KT5umnoIapIecm1Fi<nPy%s9fY(_@tcy3+5N6ILWbVBhUq74*dW(<=vu5~r=U%Bio0noyw7+BbMg)hUZGrYx4L&VeU+Hg7%UhTtI3>-DDFqZ*rkve(2OQ9lIp!C%+NC^3*zzNMV)Q}}GmNjRSbpD&?ET8qYp9*A09nes^gGwRnLI4{d;Vu-LG6*fQ&uHtKiMl2Ce|EeIJzBo$%;l>zESXOG8G(~3STRqSuR6U1&8p1R*AkuHLG-Xa+OlpDYYc$$Ah7?klF~`G<GgR&%$<i`f{pyV^BbHXVDH-NVuSdD`EN9JMDZ8Cr(<-LKt*DEL74=W{&<t!$>~lvHEgFV|PH1PkyR=3dom>-f&$UUO*_hxkaAiQGn{tz{cfCLY!kfkYUFG@O8q-WQlSsMHorE>ixCnhaz7?`mqY@N$v<HcO$suS;c0dHVnjXx78KH(Vc)2tYk&gs)89*O(b_>V6(+u*&%3;I0cm@t)S?ydowz}lpnS-52XDsyGFfb0V+vrFaVNhzWV~!52RrVgrZtWY7ebLG9@lAJferr)_1n)<9p;kgO@FxbslYM4B>}Eb4hxhFSSkC(0x6Dg&Ud|;R{P6?28vQd!z;1}B4QPAjOXJ+FZVp}Y%TFFmk_Wvn*cYX3&)Nf8?f+`0avh*`jc9LVmCqgltn4LHc6ayA$nTv93HKm@MGyo5n1pfxGXoF<J_D3TJSyohzaAW}FGk`d7bbMkE;d5k+#*b<H$s%;15+D%0M+Nx9Hz-KO;=gm$yJD;Oe;(0H|_Vd!CdK!&+wg{5|{n|u%Sn%9$n%ke3ZnpOe(^7Xb%tliI6g4R?t{sC0BAK9E}GQ@WCbtpeV`%6g7fYfkQ*a)Kxd7)4@TZh%gHWir~NjWs!LxP!IFG(d$WGtW^{)ODbr#SQge*sk5{s!)5eq3|BRY0_N`I>@w>1NP{(p%aYwSmzB=CptCd)@@cFUUW=DBN|2OdMp(EYVcpB&V4r*4R9&vl`Ee;OC^Fi=X`w=O66zYdI^7LhNPaJtk!jbt9T60TK9tE!Mix@(G{QHMRXU0Zaz1wrzJJfXlP^M|xg1yH#_Ax}wLCPYbRJTBNE84z77CVYVdrovT#xSDy`8%1C@#o2EWjSgd8_RY?onf~pe7a38O9PJ8Br8PQPhP86%_SxF<5k`!qn+xNW_Qn8wLL3OH_`;ghWz0nMw7Cr<ff02_;n%QKzKB2s!;LFvNEq0Uz+ty#;Cp9M4@-%#ZZlK`?<oC93^^NYjyVLQd%c&R8Yvd{WBTQ~@R+Q9)IRBj8k^VFa=o0YHGthLf4RM*<04ESA349ySmyqR06P;OOYs_%!es8&D}8+uk-F2VMR~hU4Kh=lh>A1Q)2_vY7_JP&izmKv4k9!$1gXjIb$KNRSok9l%0@#nj>G$U1+63>u*EsZ9E$#aL>E9fAxj&^M)rC{%zBW2`kQz%$`Y`qn8R@s`%r>Rt$%ir5%Y)P)9QFhO85djD|N=Mz$=7S4aszs3n)toBv;o;$SDPKWa6l+t0WR8lFetTg(YZofL6(xdg45&pwz;me<}J}N)XDQDEcsQs7j)>bQDj1<1D{ytV~DV*=Y_vX9x_)p)?_vFK;rj@hK7acmK{(gFd^{s#WNxe4p?0b9>+9^NUDrJ;*#`t`Lm6z$`MxdCWAmK_MO`q{2|5-{!n~(lpK6e}K%ZNJu+4=Hml<=#ZHM)E&qsIte#)p+wOM6=D(IIBvt93qg3nzro-~W<n`=<1#0d{tji0~-?&Fa-n*_!n}{`KiAVKCMtk`d=Wn8b+>Mk`~#lt>Es=<Ju4lTG>k{!!UUzV);kRi2AM2`Evir=`1W$Pzx`7N!l^0y(d~$nVxw-4DLI)4&sCICkj#AoMpKbk*I#>EeS|ecBOP`Q$_Upv$C{_}#nnSnKa$Woh_$yqWHq|E8<1+wV~ytUAK!6U9q7Jzg*}tP{dX@v!$s#^T&$G?`?)r@+!&8qG8-mC129j!~O0eIhzu&1Zupf5e1DZETty6_!XyB%Sb|o7iIXBu|f!70$2y)v<@6%h_@=q?Fp1um$P7=_DDx=C|Bb1=S;Oei0Na9b8RO%GfeCuW_oNTFFc*T;<tZ;CxK@c<IPmH+~xGQa;G+6gX^8dY4AbXjC7upo4gCPJwkxt^YLmxgL^PS!T7*e=h$(K9}~fINs4&|GCgV_ooYl(_#H}Ydyc_SE|tnLTjndpVH@x-j%*-<Mc_Rdu=)WMOj~k7E=4~md^LDRLZYWRyiqr_CY8s^brMJPWbk#*GZW&!s!p%k90nlvQjoiuhn6k^3e>EM8cE3CQhqJ(8HP0z5Jn)NIrtOc#ZSkGZ>^>sb07DRFO<>!~GCx-P%=2w3P9}t~B4g7a3l9&GW%3Ru6h64p$A+uB(D9-L))iGVX3Re6UeR$8<ZS=Xf0T`&kPZBqRu+G*j0oYxT6gIAMF-2EzEs>&**t4N%api-PKYm|z12ndS@8ACVTDJ9@{<M!z^-wQ3Ol=U2~3(^ff`YQ^R;@x+S(Q{@u22d6KbvVk}rQ+yBzG(`|d&Ih7&|JR=V)>Flww1JwOK3-53zhCtRClaUVG^W$>DV_?D<%OBD%^GLCnA_Q)axW(Xucg{x(ZE#&&j&suN#?Qc2&IEjw}W9B9oXP{J|7+a4uF9C=<_Y?8iBvI8fSG5Qwte_ksczLi;I>V4&M$7ERjHfx)n8D2}SW-C#h_x(9#G(79ivMijuU_;5~m2X%2alLWe-yU-aiF4ERxp1WiRQh}-Fniww-6vyt0m8JPzKh6xWoMidHv$U)5vL!yZhi878xD3ozJbg08~nuaXnWK7(i(6~e)O@k^|1eyr78xm3O!~wYxruYA2$%h|ytA+TzX`g&iatnD_@UkkE%4|t{Uy$CQ2!4l&!#lin!6LA<D$?c3stX{XYFhUST`cPgVXTXVHBm*1P`&dA*U~I*q6ij#znY<?xv)cjhxQKhhCKeo4>k9oa}curGeVae3UvTQ_iSSYxm1(rLi1!Y0bMN6g`NQ6s$Br7tmlx92C7689hzv+gd_@GCYV6d6{1jIQDqXbpAB^1{AmdK009Es>RyPw>ta)~H`{I&Uk#H!6@DO`5^KzTrcrcGHPs_{Jr`IW(FKVj=0Y$P6YMT#EEW(5#Gpqd>9PigZ|%Cvulo?02X@_aw()p86DMn~Hc~d>^|-Gg0=ODDBW!Xv6YH=R@l+9u56dix%Q9x!#GCimG-D0ZgsSYy<Xcx(U5z^&rq{apb)JOI1G#XU1ycuW!i1}1!h}mSwTmi4oA4gtI|vCe?P@Sn>kb6~U@S-_J@n-Cde{S@?~%@~zV33Q`Y?$^l-3jxMKe__jIqXAV;v2%u7}wI3-0BiV!_lbuC9)&V{*+)=?jU1F;~FAVb#~s@$tAkv{1Wryf`jn5eCM^MP+5UpU;P_+dQzwkV_PD6NqEn3>d4giPJ%GlNu?sGCH+VzS?=*I`TzpW$%Jm)Rbm<v?$abtPSPj>ROx8lMn;K6<t8EGC+8aEiGP~s<EYRRx1B~e=#8R1%%E3VS2lnKGvkUni$KQE9>&)H|BO*`=~~9Cu=`<o6Dsu$e3L0opdd~){b+EbjtS+X1O0CTN6u#<*zx>NT-Ro4d*;9X+r(2*<i1{O4U)RO#UhwWSeCC3H@q9tw$Oku%&xv8CM{<VWzgx%#b!+i*vUt+BNWb({?$MhDtM{OBF2p{FE=go$f80zK-y^Z%Dnzk2FSU<$Dy83nhjy{^gNIzkFKOTX%6p2)jGC*9Hd;7PrMBVNIZ9jP4B5rSDM(`Lq%J82de*Dyc51>?{-x@hi!rZRtK3uBr<mIjOzKG`;J&2G^=F9arj>z>RHmNSqEPRACgXlF*||t6S^41y`QU(H!SfV5wT16ntztcf*^_h-2Rh_L1&GBJK7>0w&QcIXKj2GmWf-2ONCeCWARDY}1CKq@F<O%9Lf<?Mj9{7!bd*th$;r@6n`jKcqOJ^YGrNx+?BX3x>gW?kM6fa&$|`Xg-W#Lbt>lIv%w~Cj4f_bt(>(iIk5`91P1q*4cxR50XZffyp>&B3Zkch64lR;$phj14nzPE~xNiRpw}az@FqXYcichI3tUnISH4NWm%SuEL`y2D>7|v+ccgYV&dxJPX%&68lPx1ywB0SP+d)(P~ky@iwhMbP*_~h7bI3hAuKh==h)0t{xeT33d!aN?__$UC^9I7VJ~Q$EvIKX!uM-4UD)<nL_?Ap)M@zEAHp~-?bAh;=8}3Mg2KUr)*2cX#DY*L<-F4$^mGjGlFui9C#wfe)AXTqOw%OmWJV6tG*L{L{~)}W==Y1^z)`AOK}hi@zc<4bBJ-&AstaE4YJ2kSb9Xuwy|%M=e|XE)HHg7GH+Q>UbwyOtg{u#Q07xjN`@w>OJr}kxhuRHU6-3AiU0m>sJnbf?2q%IPY_I{9amEMhJLQ)@V|8(K_>DDQLXT3Km0z?|UfhMc1`qucuLf?aFs#s?(4Aj1TGcy@zj2q@dDoIB@xJ5Hr%Ob(Fap|HIoe9?NBqBp+xnizPrv@L<XSyOIzJ*#NNOehQ(~*6R@l@Zq=0XBgg@(h^|6%JN-9NtzQI8;@h~=qnU3eh>YhvDV}*p2cC3?rmHo6Ol%VJtH!$c@#ceixk=&&%xJgC;?Ue(}fdi4KC5DnG<4HDo=OG|W(!PY?H@{KM^KQi6NMjixu9hr*HiF9_+_>?J@Zgk{wu?>AqdiYU#)I#FLg}V+zn&N^d|b@!U@(^>P0X5(i#23aQ^Lo{EG#ZHiC&uivW#dDIgjE8yphp^ist*EEBbCoKRu(;6-=JxY3*s(WAVj&iDKwtEZm%oBfHsX!(nM+u|BkhmLikn(VymfGtFkip#rQ5s3f?#DH;I)0D1t!KmZ&Z5{M-7a5NYSq9l*>J#>NzlnM|f)G#HFLO?{Zj3dlAVgLaQ3}65O005%+4JI{v=eg9(Lo91w2C8s1bqjF{>8|&ZCl*|1g<!R2^(Lx7?~Q=BA&u*pbS1*(qa<kmS|%i&B2240E2TTZ?x9}-U_AiA3Mwpe`p}&9bsg0-*2w~TdFa0S2hVR}1(ZSJJC?dFT+cnU4c)!#YQ0Vth9N^@;#gRK!hQr!80iws>hk18le7Eh0IPSLr?6|o5~DboWvAhzce2DuV<&4liA7HAzoeR9>JOYa@j(sYq0#aCMQ=5~!-SurQyq7N;xMNEKGq;%c{3s`4u8^fiGa#|hTf!Z%NP^i0_&MkEYhCFZnP-or|o38x>yTj57O~M#h0M#;B`CEwMO)dquGd5crj#MwW0N&YCx(ogK3l0aL44UV+r7|k1W!=3`-GgOY&5tGt5PFMRc4BEFW02A5Ggtg*D3sX48So%{zH|Z(_dNu6oO;K!qAbaTd^{jA|kk`F&0z;iHX^W7=pCu5c}GlcBZnRUh9gwej<|NO~Pia-G$aVxfy^wME5b8PS6j`W`NobZs%9E|#MFsSi6nJ)Ijm?sF#x@CAqU*86GKCgAfffaRYhPb1Yoa$?xL_jzrBP4O_X<YJic0erKDSmy=EuHxsgiIl4TLB)P8!M*%3-@#cG_jrpkMct0h^OZV%{TQFyVpCP<5!UZMBW8i+EOqA>=iwP&83jaFMd)UAYqJV!&Grq=PH$v}bpMvwkBIFAy8Y3mC?u2ctl$3)o(`(P7@;P@V}}jpPNzpj%S>Qjj3In0wE*|WA%#r_CgaO6CoxRMfiz|MN?q(lXezBtQlDA0V`Wi|$z7k`nuk$02jk%PR@#L=v9M3xHnLUDdvegW+98xSz^6bO0%R?5hR@q!kE%8Uqu#K-NPogIV7xEJ5^L{2xe+-U%n{7(;c+N<YXfuM@I%+Rm)h6<3&##Qb#dsgNx|{eBHpGlvPKeY_$TqX0?nG7q#~+`(erMRS?6lVZ2s^bg9zQ80J3J@(v&QgQC|8Z)|jco<jyK;JPIQ*>OP9-@HSOkPGOR&K0x5-Qwhl<nBn`Hfh(*?%b$>9BT~y^TXCRsT{^ARM$|{}DZIU#N+@x7!)8c1IGp59fz2s<l@H1+*%89!ScGuoC8JU%?%4`0`e0^QiM(wfz~8TMRB)+GH4j~Zy-+PzD!qyZeZW`51XcpCNM-toaFT>%GHIZc`e4pP*m88I=DA|FF-KuZg>15SopmBLFtaD*$$8s(LzqAj1XVt_(XAE+O+{_ypif9e8TCd{yvVsh(|wz1w@S1-u5XR2eiG}5k?C9JjC8i95>Jk}H1?2;c2lVdybGWJ`FI!yeHhdL<?8tqBcui;Me2X58<AHEXjHe&zR||-8=Zcl@I{q>I-QTzVf}SESTHW9f6j@fw;~K*xV-8p?-o;wC{;p3nSYUFV>5@w3QS1W%kq(OJ3JHunLUXbX$Haex=Cd>j87Jm2SgJm@L#>&b{XK7MeuB6G4BoYCpWCzL%LE>gsU|Y?K;kF%b|zgLz5fEIeS2{=SKd+tI=vS!F9$h(d|EGtqw)N|FN$+>?Pd<m$+SZSBDTCpp`yx-*el6`IRL(15DRTJHF6#{U!)7A*q0kB8bKEi$!DlU-*tCWZpOi=Bfaf?S$(T0Ko%vtMoZ1=Y?wny9m%ZDZcKCa{*;@ir#=#3wSUjL8ogO68N13x+JubL1<TlKqrY1h+`uWn2u6#2}^<`PJ$KBmIZ^go3xQ~_uD6svM0C6?dQavQTD2_@f4~Ni;EZfmYuqlRu0OkAQ3G;Fq1?JsSfl!y)h7`l)q*`Kh2zUpwEtTP~xt?bl#(J2T4Woz0u3A_-|o+3-xo8DR8^P<W+%`EXM)>4euj<dX#y?VY|06`yo`*5I$Wbse?B3>(#)-Sy=bm)^Deh!Jv`v`y@2&F;K-k+o2)3q)}ypx85>gIsG4ACS2k_{_(bdi~ODZ+MDlOZMD&|a~}U#Yg$DCx{ScEM7J~S%Q=1%cqA%)pnG;M{4)b4E(m|{IbL<QGPwhBQrUDx1mj7&Uo9LafdwRUf~l1*LpWlS3MVo?q-=j_>$nBJfFz!_0wTDNny7Q!cClUHHW>ZP=a)<L4OwmB6IJ0Iq1=P`cgwywC61MyUsd?0f;Bb+D!69KOCTnU=XkbtjugOsDd5KbKD?{9X+jt3AthEM9Y~r$lO-h0FTTC5!@skS6?8DkO8v+UyDE8nQzczXbN?3@h{18qhzQLO&h_0Sf0Bzu%C1r?7tFJ<4G`d#QIVB@>#~<aV!4|>2`-iqEMXDZUH3>hzPdZWrv9-*uX{$9iYa4tTBU9spZu<;D1ey43Jw%zLEMEd#LxJtCHy|V(R7~jDGvCH<F{R&dY@b>)Qf>7bOmD?1Oa`$&-dmaZ{LW4GAUt6H$DL=A&GZIP8%Wk96a}}FHyd?Q0e{2VC;<sij8RJ!hHr*>Ix46nr?%dVJtMhfHUvo(634>L|nw1Qf?jx+6`KW#qDHdpDK$H@t#ryQPa1W{xH87VR&P(_L$xPqOnkn4=CB0VDHf<knPf=*66C?TiB)KA2@U&FNNJK-!DlQqA}5a)9TM~5HTsPylpoH>tKcqa)#w=u7EX{+F#f1hq$l4NrIS(Bx5V3Rc<E=UWb65sN>H~K4$0l>w|-CJip?haE+RYbU-i^+Xu_XL<87Ut1Vci`pPp%oIvvtg#rC_1r<s(SID<kx?Z@Yv3CWeq7`x=?(9FUQe%KK^{3G$^@AUJf~C&doKcQ>XP56XRks(nnXnD^wV7_V;tD&)#6*((2({%;(WkXmqRC=2Gjdc&IFoAM1)zND)bZ!5cF_LhORY8t%yWF2#+XAAU(q}*F;BIE5h0A#BU0S=BAhlB)WcQ_6G;lWseMi7zQqxi-%`DkdFj0X4JB8M<od_eDS-+5b?wbo`5nk1a=U?{lh=QHb<)YpoDGc_&Cy%jsRP9Tw<nYZYSTd1qMAML(QRPj{!=ZUn*6yRqO)t&kP{&Cw;y}r3R`NXr|y0990z*^OwsYDtTM;7NZ%I9sn<bv3-t0^0(t@!>IZB^b6?~n{m!uyU(Q({j<TBQj1m>>q{049>S=)HSHo8`P3XKf!1mm-ngle%8YTps(U9z+$Sb8PylSG{_vIg$K(mM`S*J%4xGt2UwsZa3J0Ake;;)<mhyGlEg)MAy>M0CdloHlu_XNUU>Tbw*T~5y6tkeEK;N8Qp35sl|=jAVhHLHF+Jo=+CHBc<L-T`8oo%b*~t=(zHXFlD4C?H|dalhEI5z*Ps$JtD~wdrDms}k!X4!jnkLL4VhV0{(gv0m}UMNkv-d54h@yA+jPUzV){n7%S!ts|jsCLV@ewyfrev>Q){0&Gj^1LcG2KG7I(Q<gBx<OJW`$-Nnbx)-F}UqP&!Zb#w|6@&GdF;;v@;65u;OxLs!&s_Xla^?32R@aa>Y35#(Av+y8e-55Dfq5!C!Xg`>7pYYlW9h|bQlT%I8C}XfAGcs1wa7${6Q09GPv_gasV-HbQPAQjMN#C*k60z6@|}}Awkl}Os6v#3Z|*dh#R%Y{Qbp`hee2KAI0GB+%}o1290_1A1sM#-g4aUynH!c$W`-y;laH}gg8ht~2tdfi-oC@Vb37cty_;R7cc`oAceJdz=gBn+P~Ehv)RNZ+#4Yr0E_20MTp$V4DpER+=KcKLmk&#5s4ds&rk@$YBJjQ3*svZyS;Z9x;DL2@)nXR}Jv3Q&3U52iFge5mcN`psSjM(lRWk8^cwFpuXZ0V_VF|NgLbR%@cy0BE%w^;7)ofzK)rpBLrzuYM_Oce{N#X;Ca1h2V8H;e#oI{RogS#-O;xh^fI+?nApnOH5DuYR%2y2yVgK?lN>WT|gS|>$I%J{ra<IfsgRmvM%yA@nQEDdVgurxem*Qb!Qx1$9vgkih-cM7FwMutPd)qJZ>Y;77P#H$`DAuFx{aR}l7+)-hnV6@1JIlc?QOQ*O4<lf4h;yL|Fw+{1e6@jlSli)Y@e9Hh=GN-&<O)QM3bN_pj%o{2=%5EbYJtoRaIt1+@FFc@;xM~y9#4<f0g*B-geMp{0Tsxwi3k;^&z5FE=vq(1veVF}r(8Iu|lzLrBlRMg&M=&G6Q_CB7jA=d#S*lpWYal`Z(AA1-kASQn&Z-narK$t+=L6C6#U2D`HKY__7%h!lBM7U<3$8FM<w#Sz9%=2=^TCi<SePfaj|V{(iOj=V*e;|F^FfbHBnZ*%2A~mhQHOQN9IG^3WOslp<cCyHs7t^8RQWfetsNiKHz1FOU8h=*y_^!ck31`t73|0ve{4e3s;x0vtZeF4C&r+UfFAf2)#jN5X*MJWtQIpAveLsS&;o-G^kD;;-Y&kx7B-itkpi4QlB&~+kV*Az!kD0h0SaE0&H%xa83Qc|u_MX3z4qe*uo_@VIf3XU?H#|Xi!GsTk=(xM(02G9H~~9;Reh+l1#-t&v0Ms6DB#Ivh|%EyNha<2p3bC<j}#lv*g=!=`mshN&yex4Pk&49(`%xm)f6Qo*VBLJZmT1KqR1a?cf<|-*LZ^;@9-8FwE=Sx%{8u8b1D_}j5i#Jcyw_V%zN>a31im!FI0&(xoWO-2jj8~&HxFZfD*>=Q)A$d``tEZATSj-?4=!;0lt7&LPfgY^BslXOg^5w&a>q4BOORZlz_Rnf}cZ79OdJ$30#adOw3nrexJ;9tU1!MHZ=;vHKT$@?vTU?y{)7WE^1w$*t*=5$MSYpsW8F6Hv|-td|D%Q!jDQ1R(dwlb2eV+30AFc)zgm4T7lsVSz1oL0^qLzw{d9KVP|^+-R@H-e3rVTiqv8KIvlywUh@u_Sknb|y`Fw)Abx~`h+vI^*Ir@MfN3vW#Od=j)=k>PU}I@Mfu)U`$91!e<2)x(#O~4r&Ja7!{NwjmkEHh;_Q+_Mij~8lt{8ZCmaH%l#}l1bt3z=7kX)xytX{V5(}lR`>q?h&JV{Tm1^|v!93+)n4GXB06J@|<v=0wtAbo^{e}k;{aucYp@P!bvg+YRlWmOO*F&>CDK|UtAsl^PuMvwtC#oo0bJU>ZTKsKs_P5N5STAU6PnPsM^LGdSbmJnvWmxO8El>vs9dbgqq0T!LO+qJSxmDr$?0Z<VdmN?6w>}f;&(n2O2@L~!_@XBOTCe%MLkpnL|(7(9Xb+#k~s?YL{RjK##@k={IrnwV#XfNxg!q2gr&0b*4w}-}{s2iZj92J7{0h2Qd$84f_mBGm}HtAkktD22#LK!S|f$n0EvShI~(DMX2f@WIqR@W*X83vU+1bB8B9Th_z-;AzWN)o_CbA&#}9t>*GoN)|pzE$RqUDa^-85ND?BpnNv!Vnks8-7VS+@5}1GELg7V(}x(kSWpc5Z5I@dU&N&lokJ5tH_T4YLk2Zw+<xsYWiR8CGUc}j6H<(WtObPQEiKSwBj+XkEYZxsG8$UyEikNs7H&3XyQU*md*wR?uf5Teg$ZNEVRct<0g}hK?-S1Zu|&q{st4J5`V{gfumCRP&PiN@2>|eVDbrvpGZp6cnU`}CA_(1JRFe@ZYNZ8_vA&@KLa~iIjumTS*RMg7~pu~>hBYTe2lmYYG^Wg=xeGSA0FxJfl*W&ye1%gDqu+zX=l;Ro?eB{Ya|Q=(t@1isnp$vnAAw<&e};JN#qx#otL>CE@hfUVl~PFynDx+Rc@vUW4cIq@8Q`NsvpaYAW}~7=7%MW*Yo?hjgNf>sjuX}!p>r6emLnx>lKD_eeA}v8A}EV#O7(mBV_BS&|)h876h&u?B0<H0h3x}aRjol##z@F#_ZsTQ<t<AoL;{T{P<A~B#&PgMXksX<RTz^8-cN6T_|E3v7#<c=0LAOrBu7Y9A@G1L8&!Rkpulho{w=U5P^E<r@il5q$d+rhxfO)K9kw^Jh@_v#Aud}lrrjmFajWk5yl`p$Q~EL$FDA;@J4hzyVML<RGwRDlIF(c4#j%YO3$WcC(x3~r`2sfa$lixNWI(pLmreL33X&;AX6N^gfsH}0KtT%$)fQ5r^U}xicyzz?8G?CF9dCp1sCJtfCNo^5?^r1tMRc=+Kx-F7oxF*4!5osX9<udOgL{PTwj=xn}W)O2u$zdEJ5FBZeza&+jXmx#2cU{CN!ytGeBu$I&{U`j8B3NEwe{!aa4gGOzmgWw+PeDO}1Jw^jOp61e-ihPB@Q{P2a+AG<%%^mo>r#sqp$2kxXp#7C|LDf$Bsgt%XhfpB(U4NtmxY926`EbayfpUw3r&v~;v7tC7ip!zUstf9kr_l)iu#3pbHFi;<e8;j;oyjd_})<{-lgsI~FEx%R=^<AUO!D>FuLf&75D(BQSB7)k?uNSz<B1vKJ}a@=`(mRoZq<QiJkV};t4LVK1%pvB8{)-^JvPqg);&NuL|RAc~htnpI2RO_YN#(_LrXGspI9v!%~N>NWv*#g1|Mp8$AL<1TvM5WU8l8`V7Ai196GHsb)i{6@@-b3*G=Nve%EpU}Vf~4&lPO=q&hq9Dn&%}NER$R<HG^_mF>=&XU5iQ1HikOG=(kpSCuxdAlll~gPrtnrPp-ep6Qt1`t#9!G%-QM@X?^aM7FMvbJLwTN#F3Xe-Yj-1~$O%yZ-#F`AeO2vB6&#{O5VxiZh9Hv&W5z&SvS0of&YT}t9vNg9(#;u!%(5j0mH|cT*{s|b%~h73svs{cyo|ande$K0Oig@B9}n7UO735{z(i|<<nK!nz+z9>DhmlgmTe5@)wCd(XQW1}K9z?0Vr*LS&Q2myzLyn<#*}?C!-x+ZtsZ+f9+U@|m@W<_w{^}s;o1t%RBEXy&wPJD>?So)iaQ;t$!^#WA8;Hc>lEZuJyS|uWrlQwWa%+15YJ)Yn+@5Sh+&YC!RS4(0a-;y<Vd3RgSB*f+$%A}nt8p*Zc1C+#D-q;H$-Do)m*B)%l%BHeO>o7UCpy_B@s>sjy7TVSyIe}(iySZI_dsGD9+&en1UTt8Az11Z=jn>#m^nwHsZsv0J^^cICvv%X`)3pr?a|UPD|6>jJ?jIo}Jsh8n)EW8b#u5e!;;&)-nupCD^q3y3@d7pqyJzJ45La>CN{7xQ~IDOv7}(<QCbI37n)ir%JQ>m#8$+{(&?d4J-wTe42c!TEh6|a>a<y5SXo)XQ2LiD!+-pt!W&AiVlS(zjXJs{xNhkk7{qbOY{NtopLFUXIGlE;|#$o4XSdc%<W&@u%QTlXZ(q!Cm;(>d+kDPqx`EPO5+c3N?D^(Hcw0%kO@>{zz6JCYoK(|!GC=>(*)2MP=HGw$ffREY}`dv&T1pY{7}YD>#{JJ{GSoQHzYYRvL>Srl-qafV`vr7>d&IGvRk&7ki&$q8KFD_Hc2~yGDL$iRAJBq$~tn&*F^``e)F24p>^MRE@215x4j~_Y$}6WGF4@TefbOjSv+Oq0#p17zOtJj0ey!5)<EHNx$h_Y{r6Ik;{uWc2_qt_ry69WlsM-3*Q<*xv0|=FuJ!qGhiHSzbM#Mpg$>z@%D0N5g_#ZdpXh~ysV<`y0S(IzEi&pjrtrY1mN8hAmAsE2M3c<&r3baG1POk#Eblap^V|fMAP2$^kI%r8Xa=luyZzHLuWOqS<XlX*4<)}-ITv@5IG08f=OS9sc4ODG8Q90U?3rwcpt+b7R}sk&$kTgsL3)xBWlG2d=^6U7`3JUUHHYV19eo7GzSl!V9H3`(-vFWt`+=hF>>7d;=_O#R$O+=?^6xG-R&=*>`u{+i2PEC0bS9c71%sb`^FS1vQyeWHO$VaPa!Sxg*5z^V@}(?IFK3&QBB1D6(QFgNa(X+9x|WM4kRt{MDMb+9YP`(ta9Np*TX{CcU*s6fDdZm=try|z3Ed`Lzm2aJ<a<v|b3EAWWvYmLjyaN{YGci3q3R8<1}zkg1jC|~9U>F$_hWt;6MKtI(!QU?jlF>dEoztuEj2tR#z@SG!8+lzNbH;yk6<>`F&$}0gH~H?R)Q6Ayez-^xcdiX0Gt#hTUYJu%R>S+Uk2C<O9WfaV7!zrW$EF+@AhYU0?S6u&<#x_tqsW{mVegRoOuiNYnakD2qz;vH?ppb3J3C!A9|oqPSTUxpF$3Rqpmg_I7v1iCOSUNOm&&xAwVx+EkebcEM@pb6|}*A)SXetRNXBv9SUUXOe79(@zm<qL2UVDGxO66J9U&Fr|OUm5;_TzRHwHNRXX8ry`KjKOJT+YK+koT&yXu#FVS_#QHrCh>U2|wjthK1Ux5;|x{{Y3(89EoK)SK#38Bz(AH6xEt&Tz(!_@d@4OCRkQMwTX=ynF!&^8MljC@*It3+7)cHeq)NjzCw2)d6$^s#Pg@G23E3aCs$$_YsN!~iHA1{C>i3gsJTE{CVUOHt6G|GU>>u_!$xbc@G5#w+>bW=k^SKR#nrbx(|}u*XT+a}hgTvnK(ve(Bhppqg<!j=1LKB~Q5rFu5&=@s>E!>H=UB+V3Op$hq6xi^9GO`>HN*DmkKtZ<~DO9{N|#?4?X%r3CGkn(Gi_j-oyP23zrxx*ppE`^Y4Wm6DL0qOT0!xcnPbU(bk!>NC`%^DiesV%dzUmR{z8Dp{<)%hkCcprC)$<4A7%wzbbGD~&zwmt@_d3{Yw9jZ&gumz^M5hhAEIa{>-N7hs(8*-D{k)IvBYMf0^U`yovnX~2rOaUS~tO#ytn?shc1zQhKaHhyVO33=puyK_3-8aSuUfkjG~#s(d9c~reg*ozDvnZ`+E!bC=<GwzNR7Fnc`R^`;0(M1&qR-4K9Z0w?pYX(l7!h(jBRfCbSN=U{fvZO*kRz!0^WY}XfK2X-G^(86i^&kTUDV=;|et>~WN|u^s7OKdL82wAkwS5P<^KSl^6}QH@G{gLs^X!FQ_L`$o7}>J@%K@Vbrw;ouLI-DR=Y?G-nNn-)-EIkZY0cOB1~Ok}DE}NgOdqXrssCHX<Sq%4f4z=>d5-zQq7U0DBIT4&w~yyupvxN6Yhx&n@j7E}1Ba@@8tvDqSmycF4BThh*d&awN?Are)+Q1xC9`JSwk+7$bp}-+KtY^nYaH7`mR#`wQ<b<nckHNBoQcj*)f|&}?Q{ls?Z}Rg0?h{z2N`>&;uk}Y))GF^6@MF+966mf&Qy$sq*hM8SBH0<ex#;Xu0KMaC$pZ(Qg7`D{5AQO{$O>epRfAZcxs_nPTa34FW~<OET?XoV~0My5H`GErEXo5s@K~F>QCz$zmCwlrsosKbs+3tyT)RF`4jkSQOgMok93>OXT(QUEywRt#o<{mxA?jy)Gl837Uxk{#0OmVJMFJja!IEtQo&C0v(7XHqV6QdfC|aB?OmvV(A>rcvn5(tv;Rj5E?}qvTf(pf`jyDg6EB*ev~XSShDivbsaRs&(~-iG7K;z@VZ-+I!$xRbUvp{X9z?&KIgsv!5|erU03{}|u=9?yTT;Pe>m5@_c)3BNA$q8uAG`*B&DINUNC3EUFc+qwn#(KXhUCgA2gX1VxSv-2bcXz|BL?<>%1Oj0;PHr|@uhXp7xAvGh)ID_7A|`P7guPE2k?CN3)KuUosN>~O>wC`E>^i6KOw;$<HWe31Y<(Pn0Ihv#d5%nrq4Y=duM&Ct5ePwEWL$T>%sN<VxTY!9OKrWYdflXXILY!)X>H1JO#h?(afV6Sb|XZziPz)n(|4^Ip=ecQhA>HwJVFn(`IECvPVpmlGMqu;cb`_Ogn=t;H$Z#>h`}^32*8M*=S6AqNjlT<Q=fLp&Pfs<Als;x5%($UG2~jsY0yVoW(v$l-3tJ7N@q1J?_0RSd+bbxu#{QiN7XYZWNshAC57#Mg|6KB%ekh;j149y>3`5#)OH&e0U+;8(X5}IFx=QoV0MfDG=hpT>UhzN#6MwW$!*ID>@fITr3P_C<d5ma9sD>Y6}HrhM)O&VA<TN_Dm&Q;UHr21WuL)&c=a2=i%k5W4QQMb_z<>VL<~)hb%FO&S=n!P9A*?!$8s*Eg1|3L+;t`z^)B%zz8AZw3z%_D+Wp3NKlG%3BrL!NkhEW{VLDVh>kc5P*<c(qos3eGcm;qLKfvhi3R6e){V!C++_c8iO2kg2$kQ{YxYq?Ud@gK+^SL^V|mDgdH2VWC`x)z{+k!qD^e@rvk~#9z)J3>s3ZXoh3p{_dy?1+XgC7w;B!n1JmUal)sAp5&~K*q3WVQf)B70|RUuj>3OVGwf`Xu_d!|Le^*g%pFbucIsND9X0F8}&$o@fkk4l`n(!^;iHW2rd%3Q>M_;zJA(&3yA3kb#eGwM(5$mdm>m3kyw5L}KVFH4yv%|<07eNb+J8&S49*!(M7{Q1@)=u?l#*h<6X$sGd|24B?O%FD{^wXoj{+(2v9=UBns={dgT5Kv;<_bs6_euSZOOVGjlmT2~*Ged8WXNRCX`xK!_9)1+sJ^uc$#pG(Lewlv-Y%Bq|04aM*M);$M)#JCCP-{*jA644$Wutq4-1=*hXa-44d$W)9z1)|#f?%GUi-DhTc?GG@C4_*v;Vll?qj0@*PSxtjHd}spW-aTcXJpaD3dAkU`JxR@Ee-@PfmI?ZkjzU{k-%hm8dy^We0MmD1su&s$Sb&UMc^ld4~U`Bejxv;A;7sAwGLy?L1~2pF%CTGgI9FNGPDD5_zZ;;;+V^Q02&LF9Yw_fRv^nkRj^byC*a0&7Lb53U)c{>z}M9!Fp>U@+62X*1hz+GE&b3!80q<4{EAQz^wL&47-bWBI@5w<wgLen65`kr0q#wk1{o3^L%70+A~c4Itr%5V;#Hlpdd7Rj3UCC8^c7YteKpYtYniV{t}2nw=iy@dI(m2dN_|mZV;88wN9wDjrIC8qpeN}dtl;0C|JN$O#w5DIb6t8}buJ3pn-RHufe-n@H2kK4_@6*(c~QvbN|d}D=uZ{a)DnC>nS7TGl1HaWm#s5NJS<WYSwt_a9$6@f^ilAzAmw2dW`+tW%s8)X>d!EVV{PT!kK-|aH~!(2pj^?DlKGw~Qt}!g<^jq9i!ULDkduAFu@&4G(K?W14CW&=!)&kas|rCBrX`wc*`*p{Pa<wL%}9)hj$ouZ&KoUUf+4Sk4JQz@Ewc278<!&${rb+8NJ9E`z6CR))7Bzxb@51qDctCw4mnR%r%NABW^VCl6+T*o6;C69T|aS))O)2}U6C0=GKm#Q5TrnYVsU<s%X@)8U>qD9R{?iqCk#{iWvT)YB(6mkuTJn8y&8wyXQrRCo`J&&kC1U|WZXivMeT)%?<FiKaqMn<=T07t^?0J*RfhDxaw!1QyMkbjYj+3ejVHn;R^8x9qr{RZ<Np9Pn*--Q2R3@=o{69CLW#|Z_Oz;7CcaEBa7fY+?gV{SkaFZ?&gj@^fcA^xG(om1(b0e1Veon1C&|ffm|T<^aB%G`mF-xg=l{|4I}jz2>Pj2zF=xJ#^SuM$yk;-q;7Fv%3JJ?rj}<it$ZlQW^DVv=1p>z5WHI@I(kuU~5dY42Lc~8xOt_!wBGihJO0y9Sohkri!(j(ADQC3!f=dahN9FQd2FuGxJ~Tt|qz(r$+@oR{hEPdTm{-oyeT4rI+{5RR&j_fP_=()^n2g`$AdOQ%O)ROC%BQ$j2mb~XSOT%vsv=4w{IME*H(SXgjXOdHF?o@=hr|%LyeQl(BsU63akC|VhwnJ$JPrX;AtmG~pC3fPj;{E&3nGYdPOjUy^$I&6;t|c)^=x|Ls0Wpn>+%;Q2fRHLaHVB-X<j(qa^>EI%XL+g`LV|nq1LC~FeX0cGiffU@XUP~9H1MPvr9c^>{C4!+46m&o8j$WT7VG}p45@~QFwn72Fb00lU71<^7w)_IUH_-Ao3U1(fWv({~coYw>llw#p|fXrcb>*mzCW)Ro3)zd-p#XhliMbicML;#8*ln&y@z~jps_pr$*43lzf-JSMjJqaWtmI2djY7f((+vGCcN^0BT3Wr-z5-guF6o`GF-glf%60mrfa8ut7;EULMd%=3o`~D6B|nE8-<AS2jG%f7f36r8@*7XU}9`4_ne_%2$t~)6Nul#oD`Pn_BrJpf5P@vQFMvt-^(FL;g<jfP9$h^Prp?j#F&{v)EzTPyx-+E~{-V_3p40ygE6_PB6Q(qNBcubCZ8W*f=%!hkRvE`D%n>@(do#h*{;e*9hN>_Pe1Iq_DPBoG$kcZywabZPtbCAdv+37UxjdjO?)#$n|@~WohXi0FBdMv(D&B<spFby*$m%(u9Ban!q18(S$#y$N;lK%F(Qautjkn5zSt7gme~E`=3mQ8*=H71kE3SQ2t;CbUCg4zS$Vwqmv&2C26>iKBN;=vo}!4gL;sl2C=zLP12ys-D(ySw9&cSS)FrL<du-N=_L1K>P7l1&yO3y_u)AyW&0{eaZjEpK2vILkZp4O+Ff89%Vqq)1<|huk37_a$|wrlD{o#5>GD-di+Dl+xWB4-&(4Zw^EWdKN2)wD1B^lcY2;bgpUgV}yTORG63X|wSgDD=QUwAJe~^{9&{EAz5((_n6$h~F+MF*zc0yc6C>x9{yoZfmG=V>e)>saw$UTMz4K2EG<gny|3O9C>>d!L%P1Qm-GHN368k%%P=ox*d)p+(2r20+ELF(o7I(Dylkd@v%gqkNQ9=~ABU|hh=o5mr7QP<6PV&~XcV{e=o4sS1_t$a2cW<WUb`6JLU>~I7^(JECRZl>;5u@w)vGZ?`@PU!7YDT-Kn;Fq0)-CLd>v;JJQhEpYBtfBm6H;!Jd%*b}rU~hM5cl1VjRRY&fqA(ebs945@C*WF%w^H<36i@7&hOf%+gMh`+pC-cKV5n3KYhcA>C+b~li_ErN390=gIXPKSQMm9cmT(RnGtJBuSTpNu8gP6LDcojNT87%Mix5U&%^g|`PK^f7Tj@$=GD(^>vrqi5N)Dyu2a%@@ssIZ$XY(o!wWa6Fln%V52WW9mJBNrFq3+uf67cY034c;K4AO#tokHlsv$^#B7WGgpyk?lxEx`T7|L<u>HF*u@qZIA|Op|(EqCLu$((}Zy)-%o^G?5guI6y-x_|BSi&7C@k#DA7pxQ#$d6e<Oxxa0X<)`Q^Yn3^l!@W3Gdu~cM|f@UdI5$KE@ld8Gmp`iqA7cT%lARjhcqv}p#-?{P3UP~s;`ie+6_0;zBVGt1xT?QUrISU_<UQc{yO!Vm_8g6@dvtLDu&UM-UF_F%|vZ}`9pI`R#C@&oyH5Ce{@@Cd3R$}E5B*{_vZDX=^eis{(AWWn8=Zbs2>e%E{v<glD*7Gs!4XGkEdVmvKSh%6pHEOY65K8F3EMvZY;op$GX-CL?twia4J>eEo;Gq9v<}P2P77j4(<zp%Y#S*hN{$?604T0(U^Nv2A9`s4cb4E2aE0UQb={%d&t)(NZ69V;LBYDf5(07m`G>YdG#lz{Lt{VNjOSRz{0zE0Gqd`>Z-W`D8Ydj5XdW)MaQpplBKsesyKXoUqAN^?rGjOs?#bHq?5CSFcJHk%5Z7#}b1l{_U_2+s-KwDMs5Yx8a(d~DW+Ob^;6WD4%J%f}%1#4#!%ES91@GvKw)FY@VqBEY0(}=%Ycg^7eenf=CttS;`cRiVEExw%!2)5k}KzcJ4BNra(2SDMNiPmYVp*^C&#zmp9+Q{{dF-9hHrsg|O8-a;zRu<`kPtvi$K1{WDwNKi!XaLY9v4agtkre<cef_O;)2Vc(^7kNkC{6s)u$94w?VPpHpAYPB8ObPqeJ2biX-(t}7)w_GHvanU1SN|Gt=8{J$mz$^KPWc9$=g6V2T!eUQ%^8(e1|hw6XreqNza(PUjN-ur+qA>4o6)7N9|?N16K1)Qo~siJGz;G$Yz2KUb~ESPZ}7RSydn7ZVHEZ!i5{`IlXHNd~duG8iTS0R|i_kz8;}Gr`O~b)R{pR1uEt-*N)fhp%(@L!Se6IzcX`NaR~$$Bd5_)yg^YY!mI@*B!io6pxeGB()F6ORO4)t@3U}+Z~kte3Kobu{E%Js+&=+QZ-D%2+vL;21za1u`{M-EzLe9c#`ju~ij<NMSnNvba2&v4&-jveG~kc#r4wwP{2`O(!VezaS-{)NJ$@RbYD%11o$};!|7y6?Qh+;VP*cX|i?xgLGn5-B**PEz!92*0)W~CD>KLxG8a{%2Ob%B`>D_jEuRbEUE@61JMCMF#x8WtMq}UBKQsrWm=K>fh`;3~NW4RnmV~*bBhja=9i=MhH^oEM|`~AEQi+q-V1y_Y+@G73d=pl+$@Tc#qH3(J#KhIqOqq#kfDuJ{Y-mArs&*J5y_7V|>mS}^iDlO1KM0A8gF=lMSS`x+f1$va&u3-pJ{kMVwF7$Uxy%k7R`>4(eMK@Ve&Yc!q9;e06eMY<cdjZDl%&;tp42zn+<z}nNr>bK9pgWYC4bR!A_xstY9TrX}-23T<J;)E$)283;kh1FSo@gK|QH%WW-Rq1ef9@4!`E&K^%G$5l`x#qWHsJ1%ttFxSIYK+f5iEJQ>8u>muGrIbq|9*QLEyyfz~EP(gB|uPB$-r}A*i(;gdcCg8_-#hF!x=fC;$Im-N`DFK_s9?Pe|<5JymS$F#orhLb;RhA+bw48fOqCIGw-ZtefvDEPfE*LGIF8)J|+8fS^oC4N&-VIV+?fx-pldnUnu}tY3Hh5a&y!MIyfefjriC6tkq=Z#p^@ijM$oIzzA-T%v?MBEULGh<%@sA1GxvSoRLw%OE}2C0+3BSTXC_*f!<j)RHv7)=TO7ItVary8uqT5*JP}0L5WKFkf(Lf;_z*$8@ZiatEdoL<AAzE2=T$c<|UU%Xbup?3<;ZePHoGV+{%rdpREoprRL{<4PlLGed?KncSC#C`uT=09wuo`7@dOhAiBW+G%l`z-&3@2%X6~DWvBspdl+!!*v-TFwr&}YlBn{mDgui{|Bu+zNcUYa)dt-&HAxQneW&5iE7T<WXX~lU_||DgdOaHhzpK4RlltbxVoaUD(@(ycfA8}XvzS>9+UcmRJc2vr6>c9&1Y>mb5C|nw-Bf=Vt;SSys1anR5g^3`lComLr)}@alTrjY0DUSdMaW9E~?%uHe=+r*Mw7bTG}E{5Rp==ekTcDXu>&^$A|nhj=?@BUK{5lm!Sm8D(q<m!Vp*v`WY_BJiI;btOp5gn%4y>5gNfq=D>DoRsn;FA|M}10qvc|iX>E>pmZc{$rvo7zbLC<Bw;vu6UO&Ocu;v;`r!BK2?dtR2TOy9Ku;&+D2C~|>&60f_JjCj`cK|qt#n}g%svpwJBOYj<_Px@noY2x^*mo1o;1a6`hGjE(X?ZIy^SnQ&&OUeIH94}1QIzI_8(89=_NnN1{S6Qr#)Sm0xL2m5U;3)YBw)p*F2<2#YnRgw5ciF1VXS?fJSE(?r8NEU;^!8c<`whdd;9srSIa5CGGyf=iJb2NlN8MsmElm&LvISnI!tTj&Ya0HpY38L0#9#j=nYyo4AMoaYSyg0{Q1>=wCmkT0_<6By(VAg;&2`R2M^9Un5k0?&?M;!m87&l1h{KSOMC)Dpk6MgBehq34@b31;fE+PR8N0Mn8h^cBBS}m(S`qQp6;2FBHICf`T6JND=(zikLi2oRRN$LVX9FsIaa2pNB{r+$1L3t$Z3z3E%nz^{nS{)J>kaXJ=`qJoX=q@vH`?FqlyJa^0UU*F<JU!GnHm*B`vcQ0bM%=Wwk{Ny4a*n%G=<S0>=#L7gbXOW|8@=M>DFJ=Fg1qshu^_^i81`b$wkseh)wh3_hkjORP($hu)qn6K`yuB9ck#h6`^a!5{g(e&rJH{h(vB<Qlek!-WMlq5BkXfy%I?}4Bl+zMXOyx}b2&_Wi-2><Otf#kJD@{QZoPy@9b$<!eVN<c~G7r%DdU-2O-n|f84dVdF0)j}@srJa*KG$zeXCTqlLe$*P>dyN1yJirbo`aP8@SZj82^(e&9bYRN3Y=~CL>-m5aX3{wJms@AJ*bcp+cx#OY#P2|aottJwKS4i@LRl`c@0Ww8T_RTtf<UkH>+y)(mW1SYW1`)GZpCw)6Z0y)5pITn!oxBfk%y0YK6{wRhDULH8V1`9rv{wV0SwOJw@m~De+QCW$y{1U!c+QkvjM{g9AyiiqWlP}i2F?Ob#r|f0JtkCrJ1{WwOj2;_=`)lZ?<o=0g=^OWC<1NX4gv^z!4MX`pA-bNGNFFG5~<`*FX2oW{U1hD<+v80^eH8N9I_}$xCusmB&prqOpY40`<YcG63P9_PS)+%!xS}#;Fs?LCcnpqj(883T}S8s*w1nBr8#%%+5d52QY4mAx!QJ7y+NL+=kE_-^BoCDY&Zoy)GA!%nG;CR{`t>dXlt~!HhP&bnM7@JBy<VK@;pCFcMi`u!x_bhG^hGf11RTyEZ($2t<Ps5-n_OFh!4)k+1XNG>T$)q2g7}^A1g7>Ed455We}K9%aK-hVzZ_OW}g!1ngQa#rb-zW0;%zV1xM2!!!H^Xa!VW?*@nQgZ`DB)<8gUtzf5#*&!15Tdnv{5=tIyr8q)F*_5oANU)&=Gg9EJ@AoHUeFjGXb_q)Qi;`Zt;GRrx87owb?`kM_<n-f*OVht(OQV}L91P8Jc0b?%KH@`jf2Wy1p60B6BgvRaOZo)~)biz;w?JD$CBFmX534uQ_d#D4ux$}~{b+E_HUYmDOfq8f&_;4lTpHeEm8CP=5Cv}-{(r3r;9yU>nm&eKpKQ)<(t7fsnGAbl^jv74Ou<eTV%JE9FG=lmr!Fr!8pPr`%>wj|>z|mS?D#&-8W&I-mftW7;9R`8EzO>USNz9GCD*bK5FL@d2-g^mMx%K11gE;79{~q+Q@(lo|7d8Pq~o~qo$QQEP$gh70J?op6RMt6Y&Y=$k35)B0G2GVkC~#94!yyq;DBL3LPeMKfgXA{`a*`~#<Rxol(K_o-vk5f*-E||dm*Xxf)^YE?{4>5enVqL|8nX#x-2^CuoxrBJ>g&&1Tnc43~DmY--sf>S*LB86xQYn3iCL^4GO{@6+Y3f>bu`^#wcm%kTh0)?->-}GHtkVpi{9<zm~y2Z=x_H1x^F}ySE`Y$lK{$a>blYD8_P31~8^{4j5fY&wX#@FZ(-mV?%~7Qpvf1yRB{e30VkZb%t2cX={}ZkTK^Bz#&@;t>`g5V#|ynODpE4I6DBnK*}V6#wwLvwv^&*NYhU;ESc4O6pl6>@OX(k81V3KUZ`6zbU?!PDuQrCsXw1GD+T^1DIanhE{Hi8RALL~VhnLIEdL-dwY=a$&L25K^S@9?<D(G>&}AsY6imS;=eZvLGVq=Ga;caQtR8QzOw)R_9F#sLiWnuCdc!e$?v{Jhx160CRjO1#q`<nVTm5N2;w$^t-w^NCL9u&O?^ydfSR0>3LXiymz#aV#TC*lzb|sA$fu5&qON;9|4n4?1fgs@TID~1)AG~ow;ZWj=0N9!oj1-g|=ye%QCwT&y*r{5GK!F{)v{*02Fm;8geDCWouhjhr0f?PBF8;jd(7^z)wStWEFFp@mc7Q8>D!b&?>%RyR1&yO|xX9+zBzTmuB)Se8HZMAE_u>`me0}0I_|bnuxY_oGIv#RT@FIwzDGce-h8hS^UpAGlr@XcMT$5P1v7OLwn;fAWk|O|ks_YBLrFm|#O8VN^Jc(Pc->{Z=RjWD9vXt`#KDP4FS)xl~jsX90mre+er=Q5q93$>2@iP@?T%O2gN4RW=!B3?1h-_@33UNyZHq>LQSE7@{rYU^z81upzDqh#|ZXlD8jq3$9#K%Ix(+cCUP&MDGI7KJTDcH!dyJ=g$r@)o<%Z3#hroz6Wf*kPD{~RO)R3<dx>DTv?5!S*QK%5`zP-3`+!U9&{&s$pkl=bHRlt4g4ruDly6N=uO<KvF4pnAQz4mVATF-$I*Tim<Zx9<HfNV*%3s!`)9{f}~<H}EFFlMig(pl<AVB|KDFkXo40i5<p&9Vh$lA6LtkGKwAu<#34Q{PtAm@;!OpT8w1Nk{OgC5q;E@HxS`Mg=~4`rS#b^b=Uk}I=utcu%WwhT8D2wP8KTwouUiPuQUt;u8~ebY>l11m7u20iop$C%f&7Xk@dH%MvT6=uOM@)^NNMRbS4GqVe&3P2fnrq>FAcfplm>0abT5c8#692>I;iXKuQVCbQ0Pj219aZWNQs9XU@({l}?|*xMe1vbO2-d`0n;7OJ7hKAlT=?H-g$v+8-==+lJUvdUcR;KYWGc>>mqN9rgD<YKe6w)oBKHH>8ukm<3k~$|ngB8(`xncZgt_mJ8Lqui*F%2fF$#$%{7u0y!4@j3Y9|W_Zz8pi%$lAfpD7_z7RD0f#m#;?XTtS5yAFScH!pC;m2Q8=+w<bM-n{1@Z+HVFjBGrhUrVbRz`C^#SnBjoxm7hP7OLEEffjttW+YN+=mNpyf95i;Bybm_W~}qfGgTc@RlZ9Hf^|H2ZzARrtV}@%}WQQJ5v5XcA^5ZXD8q!?Y*&p;d?7lzl?-p_FeIg~;6ngCP%v8=tAj;tX6Y^p?Hf)llARrtA;NSK9lV7p(?@0t46xO=}j8HKq9tCJZSiM^;&qbPu)f5lpw{vWjVI#ar}Y;Wn1G%%4>VbU%}qn1(e0n`BVlH;63_0~4k}B%X9w(nG0TBeoHfM(Q+OYJmL_AYjA;{bs@5L~cBj?7PAC16F^n-jL_}o4GQUMGAs3b?46g4x73zajf>gPAigTILh*<HRtg|@TaVQr1;Pz`{sd+6{)7~Ww5{XtPtf6jg3s6m`Nup${K<X7)D?FSW$;o>V&p3C#ph|{5(A6Vj5z3KQfo-G1HL=*w%aBNi7;^bue9-Rco%Va_az-9gpiw10K4SEDgz89`Zl|-B>};iORNlhLFBS>m<pkJFN6-*lCm}z&*d8bW`zzCxwP_D6l>PdRxlTU!W(YfAi38&sh7S!O`tiUH(OfpD1f7sXv=Ntu}>JGgC|#0xWKCo>^m3dJYeM%nZgW5(&_1b(MUR_8Q9iwt;|X*aTYYVT3Iy1bSOwOB6oIvqft`!=w-Nx0#Rp?he%@kii=VS6!XB8mF{`B8<Et@nF=1Flw`Z<Jr4}h?b@YIR}Q+KcMl54Dl(*F~iWCXoSq$qfWi<k3onMMs%32_SvP@3a^4B1$>)sL<&ku!DY_UCfd$_x@$7cFdbJ1k*rgkcCCO&Ts7L7r`ZHi&Cuv;m`Qs%nj7q(O&>_JoU$~CI4+8or9WQ&@7)G=J8uEa*wTDFIbYlLHjJ#@?U6e6sD;3zm+KZz5DX&xmF%)06y{cC)gW!ZTm@X-d|fELI%9Yv9p9owPx6kXg+l=ARo=u6Ge&<WS!-3&d2*tXK+`@|vK>Z09RhcYJ`8GXrwjmC)z`f6-O{B!+}49<<rL7~b9l-pMc_<zx@B3`0o|5=lQy?z&Qv-XIL<IbPs8(rl<E_3RVQNYsjnUW?V6wY>JRmWGNV5Yj$|(?jjgPd<1)Aa#W-Iy=$J{_&_pR9tvUX2JJAA=UeCNafjL_d7BWlFl`|QC#bn?h>dwGlO?4FBf4^Vvki@5FD%3y}<N!d~G6P3opOJ$N(E5V!J(+>Wg~z=TM!(|wD+Ft1bqn>2*aO8BvO8qLdx0L>eCul(?nHJC%O=zOn!Z>b;yrrJN%cSivIs7(xY}c1&gb@)5NYoc``O-5S<1fb6>TNeUaW#&B(7qoy*=%I%uVyUk7uvD@zvfoAbLg1cqFf<6B(1U#JlqOUd^r<5;86S@ap3`Eh#XVjs0Ku<w}!hxtNh5t;N-y>iKkY7_E#cAsQD*DjnP7{8A)Rx`s2g2%y1%Yyt!jNJUZRz4!m42CScwzhZ&vU$o$zEuKF2^uQ~*apjUK4{+6{Y@?qe_QYk5|E{O8p|a2V-wu;__)3WZCmqi>pf|;B=Zl_VW}J3=d}M^2*@n$Q#Eer=`oIswah>p&Lh2TRsAGmcQk8VbBq@j)Zwr<&B>sQ1SlpS0o1RJ?n8RL<?us46)mCz#pD0mt10mDj({ge8n}m336Qf)j6%k1}F5*9%A;V(9LV5Ljc<$@~G0lFX6GOes1$d%&J7kxnAu!Ze7nTcN^qnkjhytXU6Pd2~8@K6t=eKy@Q6T%xlX!fI{Kz<a$Xu(0Q+PMiO{0G;dh)49eNsAo?GpUyol@Tiu3?bKvk%aH3)P-@FWu{F_~q^&)m+-az(o^#<_1xpjr_*MGl?l5Qd7y%pSx3|2aO)QuQ8#!xUMfIO}&*(G0jCU-!IC1z4DHm5!0Q&2kTDsf<h-Sv`y|~(Mz~)xHK|<Ey6rYsv8c!#*OfpBeL4ukyJJHb1V|9alh`A`wnun<Wu7TicRuF3$^_Ug{Z>s2b|w5fKdVnaT?FZ!%vz8<E6RwDdE}8*YOSf24GH&d?lZ!=5rgNofF$%N<U2NiZId^Rc@A3(b<8mo<OlEU&SQW3|1B-r8D_?J>oLwt*DY^a?V9{71Iq?HPe@4Lr-@w!e0g<7R>b{Fos5uK59uUmMb6$#qwD?`&Ymp$QMG`;)+ZGs3#s-$8wu+8C43{eKIEIz)=cr)@QLrP_b-B;f*>FOYJoXEhR%q#s6Gfen?Ghe>DVrpGe}!?`YW?Q)m?$5lpMw%M7_rSJ8}Lg59V3!=-sm=E+|imBCyKumaj4qr95I1P8or)zTvm8<ow;lN|fdpHXhp&qa449a?}rWT(YCD)eVHtCm3<Fay7^ixKMc6r>Sw#gI=^GC*`$5K->|yPJX*zDBG24=Ct~u#dH({AwipD!;GDmnu?DU6x`$?R1yR2;N3%zsawr2ddaU1yrHl_%eYmgf-YCW&LWZeyno|mxZZNH!J4d8_$pdef<TUqTaoxYU$se_h>Nbc9^eJOhKoZ)W|KcP9&%*bZogtN+!>`C<xx$dGNt^RiHeFW4?M^yl`?^B({9DtGU~c3yFyqA3^^#mmQ+84w=WJshGuiHw5-1SpB<0@e6=VcV<5(cK_UQqxi}8a{Flrtmp%a7gI^#?%WEbI)sv18~)%BfPzKdRGV@}n+I<$a5p^AGP^~5<uvWWCrsb}6)SJLc|k{Qqpex<>xc!qYvdXInnLFljAqItZQ#(1T#)7QXZVE_@n<yE5;XJffL3Cw^yLln=C^mAO8Oj)tuc~J&KpOanLfFiu*AUfP_eqBr0)~I$5!s#%_zV2)01>CYSVx~zd++N%4hMfl?}U>PqmG!sLUDMfu^B=n*$}MZqc)zzLGP-<H~Hyi2R1SiT{Dda{|_4Nvu$0#vG<V8O9|~F64D|lBMsC(&6P}n?ph@9Fu(YcL~G}*-8p?b%EBt5mlbv5BMZ50R;%x0`-a}YJXRq8919dvEcF9H(qH53<Q<>EGV?M(rL}^bQbQl`<&fDvvOy5+#3R8=4f}!7I#p28flP`&v3JErTs<EeR2c_(^-izdaUC?KGP|3w+JzX#MFjv!>NP&MeQ8rND8ru&8WK9q74(c{L(D~z*a;hpl5|HG13(Z834Z>+<dayvm@7iX8AWDlFS6>mrl9I#qu@Z6nbns%isERv3L&zJaXV3;`GAEp_{BCC%oP?HOPmKO-+77yEYu4J$Y?a$#0V}thW7iGZJ8vX<_}Ks%4lelNz&XnRyNrHcd89P>LWR38t>sdv3z~&JugjD7)Zxwz19#DM`rkNE~6g2bDl($^l4_wb2m-!%@t~Y4LLIk10Ge)l_sNNHWRt9NoR-vuDOz5ZuC)=+2g?uBV<Ph8|0dtt^<43q2n#x;~hU1L*V7rkM<mPgo(~1c3!P4jm9V$O_u)o&>cFC76#swocr8`zhhgLbGI-FfcIf^m&71Ck!QAd=0H62$s*`d;kP<{BudTsRl2JKt&|CVQ}54{=ptcys~*s8Sge_nwd1?bUs{ngAzkl@RYSJnv2ft9So>Hi9tj=##5%4!EO^s7no!(x82om`53lP`8U!hxlAfnsbji6;7z?=M!s4VHn0^*)?T{C!~x7RoMX%pd?^ns6;&nX{ws`o=HgLR-p-6Ra*u;IqjzmdJvnSDx$)>Lg_R<H2#=|FQqmu+=DCDnhAvqV(q8BaXEywZ#-D~1V4D5qj&KDF5Wi!gz?daY!IAZUyg3H97?H}H@$s?$!OaaiC7!axwuk7v%!j)Cz~zcXY->WXEQ37dkCt`{KIly39+Ecgn0)FNuK=ruqw+8)Vzm|Mu+A2sjzz?(dy!?~{R%>%RFiuYWTu;9>ybg$JJ3Qmzn<GXGcf5-htqz?a<|2mW%pqzXHc3GxfCuNQKn!%ATJ4Oqg6OKL~;Q@XoUoPfK@=b-Y0$ANn=lZ>6`TP*@_jWIawviUa(2`JEsoHOz;#gJN-2noH^sJ4zrmNGCXwC>inAgUu%5O{e#yzouUFc8I@A7Wq6}rih%*%BWU@sKtZ5QT(+r5MW^449Es84mFxK%z{S5xJnp2tJB!b~|ANFOi3Uga3T}U=hK9Nf;hAQe_EOA|+6%7Mg#743tH|6?5&Dk@JE%)Q)rFYrQ->PL5Q^#!fwdsZ0E`8)g%@t$NStHp0?eM{aiI-6fl{2y9uJ&yNzp}ZG!R+23@3-F|0k?mwP3?LZjlV@iy4lN$>`2$T~Y3>Ce>rF@ukuyL%F$psiX)%c~|JgXY7839jIj)`t=gu{*61gwA{fTwnxpq(=)pd(r0RQ2+*vrJM5)PVf;VDn^F4#R-DLW_7mU<u#7{KIS`cD{kVbCGri6=%hME&v*5`Ba`<9pD-s{?B}beKr8-&cwO$~<K?@lb^7b!jmm;}Q&saF(<r}KUGTG`196LiM#tuWVt)^Z&a8~kb=KFzYBttrv+fEUVB2xgC+S7jh(-J!kn6ej&DHZ}O|9XGW_X+8marXaR$qDa6RnsHf1u{S^KKxruCu$lqHCr8=QH+M;UBcF;3|q96ef;>JW+3<RCH{#DPPXT&m;qbA+Q|0yX@Fz$W}vtm-|SVm)CsMS8ZW<HI)W%Xs6yP0Pc~mKi9H0>5H*<C=8=io)pn&(Ivz1{(4#L*UZi-LnX9@pw+~HuYKG6hc-<Ffn&`i~n5i#k18sEHo%%ARomVjSMKttSHd+C_3i=-4575!VNzuFj8ckN%AauqXhKNfdoi*!I0HN_Ze<PGa3os^!T>HzV^YxvOuF3B1(Nfw+Jrm5@-XJR!7=wYFNpQK60Dw%e3$bv#2krPw%<BfABY29me$##W$44EjCToj9&Ac3Trp5`6N671Rg+k*`$Q|GCo#BpmN`r-64iB=+Pxv5zEjm^0Nx*^eTC@2tM>l{QWP6?qc;GH4=5GDw$@H*0&EHVF(g1`vj_n3@od3{-?8Fts&o|cpgGgSOPGGNB1`Ti#?mD|ZHL4y5di1*EmdT&L+&ibStPj9vdYJG^PVA;>1zPfoM3_)p=6*p4AL`(`DtHldq>q_L;o9gXMZF46eZ2>wC}bp3fj%4-g))ZfL%(=6qBvJ@MpVqUqNY0_4_CGSmrA56K(N__K5qcrfT=u;avL9BDU{QbiZlFsL3w6kgFaPY|NTO0(H^k@$9ofyH78pLoBff<@p&wknLPe|W`0_lE=5;~PzavnZcgf8Ul*&CDWo3uMjSVT!j_WlzmC^g<h6uzr5hk%?3GK#w7_jh5C<I6JzzXFw3e#VdbpxeaQ14KV3sFggefE=D%QUR#|folEfx+-Q1tl~gl2xu^aDS!d#}-P&b1>Tv0<hOE?oS{k;^8tDG?3W#O~fw;Yx&sMn|boElVboP%#H~Cu8J?U9NXfNRgY$)&psA*x9mb5*3rNZ2R!OQu0>$5_BsQpv<U>gB;MS`<1C;__I!K9w#z}f`X(s(kU(cQJz3xB8{nxeszq>zL3mPdJ)${*MnoF5{}9GjTc=slmIBW1XRQ=z|(pYFT|e2OpilRi@mLgq7mob=+QpL6?JbSC}9-NNLbz?a5Y1dZ`xx?pps+NmqKafYzowmhn6zRWMZtawRhk1Shd{#ML$W9iR;Of5MTWV^p%m2iS&xO=*QJVYBhB&U*rZGJlJ;<99%R=IqA5(EP#Gc%HRr+jiPi+)b}Q<2*AWgew8I5#x=UDcTmFM9S^r7#k;>8ng}knR9q%8gR+A19A}D2SA?XW;wnaG=b>0x+XlfeKNK5Ap;Sc!3wl}04-;xzo5ov3vjEtC8~T(@05uIL0I-K^aqT`v^9jLz2#@Dqm**WseT@Hw{qA<amq8nZ>j_x!oi6M;o&YYfpnCqOQ>mk!^s3T^M-o2~qvd$0)=R%kDnH0lkoicG2z{gTrv^e@sVUk+sh}&}2%P>|=?y<YSqFGr4RKs92i*<$knlK}-0d3(q_mVXh4_=9iq~OH#c*Vb1c<9;vWcV9Kd9IPrd#RlxC6Iq-i7V7Ywi!{dRTfy-@j7Z44kK*2w@M_*!D!Sx_zZTf0z0@0S)&_8C5j_np0Au%|!M~4o?MZF`AY+hc`BG;0Q1NjY`CvIf7Tg&w|u_cbtUXQ=0+|-d1S(K{Yi!db){SW-Yavg-3w*%3v^DlaUP;1}{@T3~Np}Hd#o9#ZpXai2`78rQiCSZYY<?kl_|)!m(%m&x`Od;Ap2!yMK}sL{iRU)3dnCQzLsH*{O1KHpAUcc>a3q=laqe9028V@@vvEDZS7GATO*Q_v#=h3eVudKK184Fn8E$2SAzudtmH-k7>g#$2>6Nt}U=&wZ;O~BVtQeM7%O~f!!h~+jJ?!+6#jpXLk?!`$?$(lvxv4qAcZmHiZaMq`9dY$Y4XBe}cv`y;{XKHmpyq@ZGqjjzp4eJ-ta5E-{3|6O)>tgBbewAt<=R=klOG>?!VR-w6n?#a<eG0us8Op)9DfJNr~2Msa`}V0cfK+N=ff%Pn_i-L<iz+GJM8{Wc_I?LA&YlICfKm_8et@x&cci5U|2xuJYm2H$Gv#n6T-Q7c*bIM|x0UCm3lgj#A)cXdXM?XvuI4b`-q{g0i6=?OR$eyb%LDDm;llZDmTyOUkz^aMHti;DL$#uMMUdqP~vfUcThqkK3*8ajr^pBV5bRTYvez+C&CGo<p7z^55H$Cw))c0&Fb`S-AA;K>wH157w=3F_v3jB)_#*en0oxS=~}*8D(BOpzIct?};W75}QZ)TBx{sm?y3nPYhZ7X^4sgDnb7smQxIv_*FkQS^$I?@fPw0V-P~yR@{f5@arpNu@eW<1>#q>HjNR2oNhVo5h8|LpEFfMn+QRFTl795PxBw-HMcvwNr4f(SFi^5`i5fWU8=_HE|iZ6N$ksdO!KE27jUsqU**5#+Yf&(t6aTHJRuJYWl4FCIJr@AmvM_65G{Lr9ziu)9^~cEj%28NEh^<MHl~h6ffk0?ONsNgF6CXq@NIQBvdlq6pG*s3=94L@H-T2&e8YlL4`3oCj&@+LyQLr*bE@$GXu!7I#vOakIc7eUTaVj>}aBpBmoudYh~7#s5F2ypZ2hogk9y^+|QjHa==uM4j_Dg^0;4zAjn@@fNy~~2`3@hxg?Xg?&g5+zatuX$g=mt&({c>#ApHyAzH;bZg0(p!@4;kcO>`tCl!^k^`TD2{^*LlX`|L+4i8oe=HVAYRWQ*6=?R2c5~kJ+B0#f^q_#Es7K#*})O<Z(FCYL#ne}Tf&|bt;(zG4sxa<f{mPvkFIL1jmDhYYnk|}8RD&s-I7t;&!2(O9|YzimcSJ>MSbtaZqxZZ7n@@qP`DO*G)i&6y@{V21-?q8>^6>S%)Q}53F!G>F<PE<pyAT@F-C!pp81J)!#om?%(73_t;SdzPt{+?3IaWxQ+^w75Z&`hffme@#EbQ&J<!WauX-E+u~2y{#6aftvxD6$EgK8qGg6fFJ-KCjoAujDzMM5rJP9&}Iq2UfKHDEbhJ4;3F)q9wAVM>A&yz_@+^7_2=rV>E3+?u3w|^=ej4wM29-w0#K_My2#d!*CcpA;m7cK?<JiwxF&tIH1L#!%+ZdmQ6y51D^#iwDt+kgzF<In=&A6-Us6BV%&9rT(Qdr?WnQZ;*`d;frfoPd^KQ0`RfenR}2dYOz<-*j9jm1xkv_ch@m0ljKK;ek18paN3>;b=F*$}<Tq8qaQ^y-Qoc>}3REld7}HEcoeJ*)9Dd-BL+}tvy5sLQ-AqhqTcWCEX!K2`b4O#o;{}VIyx0k3ZX*YmYmmlE?Y#blohaGlxnBYfUoB@H3i@nxQ7w8hcXe+!-8$#3weD##FD=kmvXW;Ap{!SVQN`24%8gGh9ZX(hIM}DD6rKE^&bKif4A)j!%U*Sbme0FIFuaA)vY*w^IiQWy>@OlfYjzr0xERb5Yap|-gXy?7J9BskPHOVyR0ak2#zVS!=BDj2+9u|)eS^3EI}n+sc9xX(e$<=tdbY2FC*!>6QGj}ptZ5QDwU4y5f{H$N-VkP*8frC^mW($OViV1u7sp-HiHbmRRgt8}CStXCU30RQrGMVM$v3Bqwy<mA1<XA}T`;4BJz}`dVQPnpf8N9Y{Xc(@o39P56Uj@HJFHkv31egl#mOe9VA7J0ShK?_`mXPsL}cVI4-y72o}ryaxEO7G@&Y*zNzb$+pU>tYGCf9s@_&;w1A1VbWrALm;|zm$s(bP!E-7xIG_4XSQ6)gR`p_jCW6m(2tx_*HP%%VP_mqR95rKt>&{;<O?_x<;)=n13CPE5Z-yVOgu2Jugi088_iQpZu081~;QfjRmVRR~507M+~m46RG1zGb4HKLJN+^}k?Q77n9K>4D%faDd%UKcjzpC`04eCDo!!MVg$H%WA#5ZY%C*1tYWdxK{AG?-I&BDIUw`4UMdM0lDWXui{pMZPY{2om2l=sK>o;%=heyDdtLeOOv>P~Waq>65H$;hH_j183-5{DZ&>!|Zh=$s~(FfJT<xl`>Gz6jlX9O{z{~6I7Mrt3WFEHEYeDQ{fb1musp&nmmWb94XerHq>MHrBkNz2$zYQC>0Pa0xyh+rSg&%K+#y%8aSsPR`2<b!vVBWzd-~a)PShr+xU(tu-JcaCX9F@es;j)lHMDlxso6A-0PnoTmqc2Di}|ja3vQ_P6DkQoaNb)zYpX4Y?>AD5ntno6ktYWCIr6F#%i0GV^_(}4`s-Bvna}!`Ggb)MbIQG1-O9A_7i-@LYZ~Wl+m@tM%ZKUqXh~_tV?=3BlYBg38h$Vw`BBByKh=SUVs3B@(EY1XI`nKd10@kQwW8vPc-39Mj{|KwvF1wd=)fPz{I(by?**{`jVOR&D@%it3a+y6(pt3?#(7m>}yg#!K55N2BP}lGdmS|6X?6-A8Z_I!)oT~2XY>qggPXfw?h$tP)`@?#z`W{U_;zwUyc33%$2&9r5w`?A|`t<Oo#C))y5%i7+*;k1V?(w7=<m6oal@J>O_r#Ru~|iTC&{D7cjuH?6(O;h6})!y}EX_9*WXJFLc1JbRq`s0~r*h6se5Z-$vR3<4HV4YV0iHqsWAzVPdcK5Y8Af%&Kk8wsfN9%HfYi)UD{%IdR0jKRW}itA|275=!7?1pmJja7B>>^J^i9&9(FPu)^yB*k_T7H2{_ErwU@)hc<KdN6-pCcIQAFf2NTYnxe9xpnxORo#1QP_A3rAR)&icP$>oTK`_O0m7vnhfqqK((uH9k_R3NLPdY(kn6+5atJ1@NT4@MG_0npw!u@Hojg6r4OLgceq&e5gzzM-t^Mw0XLI7Q`O8lMGk{X6Z)-P}<UZG)ezo5!sWwQbw=ZN16%sqx}oo796T0a(K1SMKBWcJ;7_f8^d1~M4%CgWp7PuoHKBmX}}{uv`_6{3-taf<X?V(4~TUZknc-3RW%WJ*Bw3qjK+_m~w*q^^ay*@Vv9w4@xxELNzYV<e=a9>YV600M^!oThT_RQptL;2${%i(4I(274EM>FI?0b#AGEWu)|p8oaDM%hTh^)UnrzTs9hZIvYuaqXGD9#1Bo%$AfWg$0E|QQHUr-D1Ou`#dMC_*%r8H2i0c_#2gK*f)@-ad_%xs(pxaTIlu}tNRfBRD#+-=t^jh>&WIGNpynfz?r{dZE+e2=W+*;&o5rxHbg2W#gy~8ac)!ahvVj!Q2p@S9h%LcaY*=7%3PI)hJ1)4Uapvh&ZI~?914-sw{~pw@VeH#93Uch3aP6|@z@(5fCTxB_*ckv02ym)E;F(U-fK7jMw4S!9LL!*@+$W%8c(YTDofCq%_<Ua0izaXqI_&0gXVCH`_vN3$DsAYhef)|9hqDJ^@{TZ@Bi`XCbIvV=J|eJvwuIZ(_ZDFkei2Nw=R6n$pd-DBTzsA3c%Gm-ykbbd-(Zw}3`A7iz=e$%%%q0xp5PMzla>9C44a@!T#$}DrMUHh+FQ!I<K!*Q#DU9QBeo!?-sKvBYo=<L0d->00x>0ADqnh-^woI%6r)g*cqo69vq#n>lf$>94ZHO0nf6}f4hH{A1`q@`Y9d)MAxKXO8KB+2<}x6G&V-u5Hn-FW!bO_4EASn$^>?cE3Zi5F4qKI#ASBXZZWju|n~<XSZ;gg?6Nu&}*mhn6au61UHmg8dxyNMtc@W~H$1$hj7s7n?nC1hJdUI_^5Dn5V0#IY3ctBC>IS3S+6MKQ8por|eYY}COwe|EL;182ec~1QUmRT6PfOnQGhN%iN?GTMdkA_S$gx-`BIp?$t7&hHc-{=d|<k@jaU1&wIQ&X2>F}6qK1)JC-?t+N==4;@eHMq~az^Qgz;FA(Ybw2eV9y9$jo|Iphhf*&F7`k{&V{Y~M8fsl*XHnbwvWCQUPgkwGrHIdfK~9yQ>rus{u6O9oM{htAdCGJW57xGqlkJ8l7b<xzN<ly&a=`3oTHE}74!cZ&#xc-O2*6dfg<D31sMoxXf#?*~ioEkGt>i@!QaFjdP~aHg!t2Ibzlm1i)cYyvJDhXLM&r|Zel#G7#}WEw#vPZt=1=!!I{pa9t!6K%7dsCitz?kO-PLw{d0hV=!N|pXEhxm-u<qR`Jt=717}f_*>Cg`uE)CjnMs=`8NbKb15uvc*-b4Y5CtB1C%q<cJpC4`Flv&z4POfhRLuM|BYM#{`R*BamV4Rvgd&e`fybTV>CBWnlo76Th45Sh`E3BQibFOjY*MJ*9mx_vbs4qIC+t!IIF*DbOR2aQ)Z&#$p!p&~ef?m({Eg&Yr!-!7bmE>YN>KtkXy%uNf+<~A`uUeCh1Yxg#bOt#>C{hAR$>n$}JIV^+Y(b=g|172&!s~I$RXKG>FgO_UP(DCvX;aA2-pQXZDQYX*31ceKYE{rre>T23Vdx@v36?-Hp%lF-cZSpXLJ!|-y_DX>vPJ9d#t{N0z}f*SvM&(iVwrO8sqFgB7c?Y5=GSr2TLKbTYdBiRB1dLrCU+2M20JM9q@>p2tDo|3BP3YuA%8O)^YROy#1uHKCT3GrIJEl&JrJ-w@_GgAh((CqAs}l2R$d9F+BEzfDPBO*qm%p}b=?Qcg2*mxM31H^_zetW*u`KG?FA-0lY5-N;GCov7`T>m_M%uPRvOkoX%T^Za;07%qq~`eZ8Yr-a+Nl0GMs<k;BdxX{+)3ikjAi51#cyL!~~p=L7x%SQow*POq=$Zvjyjn(xo&J+U53BqC+FJUK7hMiGa3Fj#VAN4$X5`ShNDh1-$+s0n3RHDF&k!;9ba@?9-L6LPmLvvmiDcNc)RuXe=tVHNvp4NL((Jj~-yoKtA<-Gj71Mfj{TLC@XU|^a;{nh{|bi;w@^4$RiK&`y`f=K!+{-PK(WI#+DP`M12}l^(g;HDUbKg{AC#!JhI8KVB}!sLf?p_jGBbimryMZYz#n&1P|FPr*gxrvU1;KlP*}o%iCuXD{Vd*rC35Iv-_gr%W6Rktul4C&R&VP+2qct9C0(p7oC|<WCnfLD3L_&v4%Ae#$8@<HKetBBM0>v9mUKDpYtgz&aQ_SiE5YRvReP*smqFZ5mjubB$qgu9-U{5$5J0wP9UTbT@flWEUE=}hU#NaRd^Nk;~&~FDZ#PMM<4&vUDEQRKcd^v{2|m@{^nJmVAsOu#-|o$NJT0e1o;*<0Dh8di_YMf<vIMfPT8f8FpB{CmYBAlr%P^*cYIXn_m&LKWpDI_cbKL)=1Gr79!d=gzpMF;Iux11;A_>i3~q@WQsxUEXRX{e;%SW`*kF6hhK=*?n2Fw*MfIjyjfO7E4z4D{-F-(qNtK32qn)ubTG~b8<UO)_+>{dpIf;f*@4r5d0n!Nu;l?#)D8b0x&@R>iSQ(`0e$+3VAbV2k7d>iZB?^pHQ78(iyY+8h?ad0uD^|`bmK~7h3J0@;)&+_woGKc-fR-Igf>uAvW7x@3RN3%me`IEB0Fy@^@{(5esE=dAe;r4)^pw*np3}{Rp_?M2RsB9oQxJP9VXe1k<T)AGMeoe!JUL6~Q%ZjN!%*HZj2q<;eYoQyQCNtoSv{%2n~BzV8(&$@E&Fzr2n*UooSGDdg)jK<ySI#fUC0mk(APPkHPG}*uX#X(p2R&qw<)6KE_o^zuog>2b9TS>g5@{uO02m;sO#;~wIuXS^vv?NjCxe<e4WWimI`NNJ=*>1J!ZIU44tAeN6z!;CGh<g&8_Y}u>Vw2s^?H_<<dg265l5?7ibdp3I{N{n(dvSJ53&I&>tbN!bAfFcaS8YN!!Amk`idRYdK_(f(i?HyEX0#`PeewV+I^5B@SSe{%7P<oL%GY)4P_IWJz<Jg&f-qYiDKNXnAjjJv3cii1S5eu~>D66`d*;CAEp8;P#ZkPwLwN^g3g?GMLOsBs&BizJs?vflIe}R3!UYH^gr~kmC-rnd~%8z`mcp@+Syd2y2<ZfWgOhIZ)zijBBWwcYBN5O3Tu~x5TrvYR6xMec-iG^)k;nZp%5~U;$1I0B*Wv7(xbqpP8s!xfO2ybBS2N%-5bX#dVYTcPF>Xx8PX_Qzlvi2HQoP_O$(Py_w2HGTGX7g_|`L3693A;+N(D_gR@}iKmOCb<X3JoF{K{^0!MpY07wTi5nP#FsQ*ZZYp5&@p7$=1s1PAAW<Zb^S+ex=_KnK4Q-5M1}8dFMEXz0G6OFlh!8c#El#x>hBV{w-HQnTwU?2({DA5sR#Eo@c}Rxog2wDuKDt;JH}W(AawAfK_vI)cw(qJ)jw!EDPklORO>reESPspJ7r9fjIK|L`C%7fTO#TH*7fLpuCCkrF{RSl{_|L8Vb-`A(I@h(}Bcu4Hr>_6Z%-m!nl-WR<sK=cEez#tkLrQkL>5d2e*#3|ud^_IPp<P|fKHU=hq{~4L9NMe2;hyo7n;lfylDEQ1X)!4KOc-y)XyT`&wU>apo`EBVU6EF}g;)}H893Ikn@S_1eT|8h9<GPnHyupPR1St!A{#H>0KpL<FWT8=MCm-V$}O?iDa0uk_$_rDMY&uj%;zOb-bTgM2HBf$^<EO*U3ogV5q=~kpsz~fk4UJ?!^ANRR1Nu)@Y}Zhhanph{ju0_uTO#mPE>Su8RpM3e8xPr=kotH3G!Xl)sx6L`)J{qeURE-d@zMz;T#;8es5w&zttZ9BlW^#Yl3H{LhLLHpMSJ^+3_JZz+ED0+w(_zfZ!8l9&uHrPG=hDWbY7yq7U$hS-L^AF~U`Pvl8I7qhUD?p9YD8>k}^O^iBeIedSjhJDteeNF#B+Pt%M;g4)URz}lOG%rZ;0H&}r3H2zNeAC=no<6aP6&!!uqg31*%(UeTd7}$;D2nvauuvlkGCh321wx)U)ew$uEpb;jrYXg?_j52i{?SCRXbsB3ER+MtEIfT2KIbm<d=2*Ie1)l8y9Gs3e(?JhyV<k*F{;03b1)yoWDzw9%c=yJeqPs_JIYrYm_w@?92sieW^J~+la&;ZWsT54{ZMWe+xu+ZpXf@{1bZ{?fJ{^Usd%0*MiSGdL3ekAA7ihe)0}q+;TQQQ}@fsjkkh@NgAI-s+yAab2zGYaE%M?FeGp^y=n${RUH(ni|h10FBk{ojOA`iUgLyADc70=z3%*7|qakgWP<bqzrye!;RY(t%M(Nr^NO}IlREE-u%JfF$ZnFUWz{;{Q@ZYBV=X~ze(2Uk*KE@mIC*sBx(R-Vvj9fSTb$|ZrDZ!DnibP>1IY7fN@jw5?LZ>_5es(jNNzsD)O^U0V1Ec=Zr3jaek3=xuUg>nF7vMoWc3PQ=uZJZ(WnHF+=yqt(l*&WLE#Tjb;fgk)?SBQm%E7+(~fCA+1@R)U=DmDP#eAgSy&5g(g()L@DA#a;(Xr&NQOn6YD(j;JG?gUYvSCk-xbfFJ|(zItZ9Vt*}0MR{kA=DL#)m|&#*H=aYO1LGbLT!S>o)rXoLrvV`4-MGgXLC>}Xs>J%#bE|04wNzE@exhoo!v~ATwlrgTeQN$F@C_C)n5C2Furxo1`gQqu6JGCg)K?X3FV}>`;TqFtJVdaXON;8uMljMi5*RK!h-<JG4>pgPtClFmQC^G)mH1&?DmPRet8gcF=Jo<qF*EFxQfZRKpjn{mUHCQilyaHk6(wLJBvro_PV?OXt@RXnDAx2HTf*_YC)r~N<F4F6LzeFyMKmTCa`>&3H&OIJEXqZf5(P7v;E%5yg^uEkOo)eux2cJ`P60l7p$ofk+`mqL<H+afD6DIAeh7UE`hXRLqrGU0y5lRb;KG7R~%~j<hhVRqz-|e2GU5NVBH2e^9>9r;X!l?4|PLv?0qBWzxfFrbmiIY<+NLxW*+2L>d5u&3I=)-bGV)w(kkVYk)uqS8vE8MD-IK4JX6z>0%<BKaUTtmOWvT0Xeku?@=zuwo>eFdIP3Zr3D8)Zjo&encB~nwg*!;C!62)3GItbehe=!kPOyXnow4Xf$TVM`UB1dkXA2w2>B{@Gu;XhYVnA)m+shAkr@y-Nf~78WMb{;EZTc5$MMArE&Z9uD2*F;0d0YabL#G}6%T{0XM}##Baw$r}?-XPQ*oco%g)4qgP#&4-S{Ok}5w-*BiE4sn%mH4o`~d8=_;){~Kv=Ey8jiq)Oa<=tG9<AZh-D;P5##9?<Kq5Pc}|_8_+)rzZUv6H8S}5~1m=&RBq|D<nNPw%FmCAD!_S2TR%OBLdMH&n2Z;>~nT!UPt;kHtjw{+LGLh|GduX$4An_$Ch6ed#Z4lZ)%&c#(LmNEyhdBl#&|C+>68PT-F|PzadX@yn@bD5(=}R@URdI1kHohvC#-y-~Yg1X1={b@nYskvWNsDVUaV-SwaRAG<;0%gtAL#*TN0<Ue^mvnD4F$oSubQxX+gOd#<K6#`0nYUteeB1_l2mtJk!mk6)CyD`10ke=7U~=jIs93h6WguUSDNOeD{+nHkKe@^Lz3{B6^yN!2LKhikA!GuPfTTJ^trc|F*_&@o_TD9<ZLs?c|39+zsu{_4P+1BtqQY;KQ+d`CoHk=i{-Tb=tMv$&rxqU;)_0oF48R5(gK)h2t8VIg_o&at9s9LL^~1l__O?0wR11LLI1p}bFRJxSEE*5$g5^pmbp#kuPx6bp3|6|Z^KfrD6xrsRDpTkB@OID^MuH`m|}CqcyBQnU^_&I&>emAm1)@?=EhasVw0wm#QM#xK=^-#wtqC!NW9_r#Ag;S0=@TX5W@x!$a+Q!QM)r9FwU=>{5>HJvY758Dx}@dv49*B3<vV68LA(^Lq)oC1l^!o(u~FGE~7-_DCTd8WaIo7KeY4uvI6IX_lwEqH|MV%b3A;w=QvByx{*j3fx0G|tMYOxos@p(P4$KfR53^|9CvbYXHe@(jkt<u4Ysa41q`DB*<uz*H`!JYWD>@$zh~G~>JjS_UGYY)OUAj^-LawB*B^Z;<c1){@3dA+*-zY;hia%ZC~%RUqk}Dw)gmv2H(K*n^ntru-2>Pa$qU??7Tjo6fGA9Yvu95i4<*e&HM%l~hH#0`1<JA%`JYr!W4MkM@cZC<6U>X)bdmf~a&&U3POtOOk*Ld^FgpEH2v)b<!2xK2YUc10vHM9*g8B>3y;z}KPP9q@;jEr=t|?F7S4?Vv>u8C9C>^j?tLRc`0*8b{XvZBYThztNVtEp-Vr@x9>%6oS;T|;P+w|+Dc#iyYU*|^arFt1r5^gdQ@a85t@ci!<M5L=vEVrJ(r@YGS!6xg>)qm0MT5)*ZZ#OgvbHWJ*N`ZQ<yPQnYJ0U<lh?bhUx4?2(PQHHJcv6eCIF=vs=f+i%ZNr7p!Z{`Y+Cj?FPj_5=>}~%pG8B+$#;N%E$a}OyxTFL3&;&ONnlffR#Ms2#?tB>pF$%yLMAP0CVVsWGo@tRl_kQJ!M>j<IT}$mSxqjV}K(XjM%XY3kN0x{?A^R&(Ei&lZoIgMTXBxrvV&RanEwPw^?GmBLN%oQpE``8aR9D)nNOc>+J$SuA+Z5~>MT@YpR@s;gXsF26GhspGlFr%ys@R4$eHsONe@Rv!?g+;N+u1~^5{$G@yUHcCNH^v{F<l$DMr?>0{=s*#T{BFMjoftot_p+7{_~L=p5>X*oXV+Z?4(Jz+GqrrR%xefEcWUy^EF}zmkZ25j#v+OU@Mvc+90*-(s2)R();1FcVKoc4f46*+smh}Hd(Yrq(XCEE-k@@$Fr2gzTaT786utLL-=wKr%Xvx_^6b5j^dgtiGkoR-jWOE-=*ZcE6+8aVAUJ9o{lN03aC8>{BinZfVm%)<B+4SJMFqE?s^1<Bh)FKyn6ul@Ps4WmCU^FtGsBRj7=uJ#F_1;70)U)ue7H`r90lo>FSC-KDN+KK!jIM?Ei4)_JIo$Yb#BC_!+Vcv=pv;i(M;{<euwAUK3DsWnNi(XctRE&>usg^GOdN>)dJ<FKCHTSsWC@&csz_b#yI>QzOyz!$SK@2f$%i|A||viAAZQ0(6VF=#4kmYiVBWFy(4ikfpq~2C|r_U5@pme2ngy?Swas8`^4s8-dYM>{WXjwF)1275@mkmr<wgl|XnURIdT^1*{q9F?gEwYKhkfHsri+oIoxd4kUxz3n8{7DI0oRs=Ha(Xqo>H!P(0^H}ggg4{xfj3F2TGT{??!k|oeLe(=0SjPj<(yOy*c#ZTM2>;Il8L25n}`A}44$qg072DF2u&XHIZS;9y8xr~Oxr-EfI^?20cr|18?vFVo|txIH8cwKjzlp_JPV2{53HT(xW?+GOoScrBNuQ7=^s&;UEj!J}H>JlJ?dq#!G!O4A3;^+1A>RMyeWQ&SX3c%aJ&-myQlu>rc!^x)V0IRxHVRe)GuF=|@iqg$x@k<O5L0U3Ec{R5F0`%xJ(R*w$i4yB2>z$Edm}GMQppPQ)z`46xJp4)jOl+wT8|rYIhW54qvM56aMn!_f1rw`DE@lze;5-ofm%eS)fzCqhgeeK;-dP5ChX>h~G<-84NS*x8mC1ce4)k95a%f^$8rs#Bc$J?NZ?BY1LnA2}@3k}M5<sid^k|CjEe4M!GnDQ@AX^EX=@cWzV)+)ur;!l(U?MolL00tS)!p9o5hG-Ogdh347fr{BS?~7&m)-RBPG6B-8IxkhRtH=(8YMIr8K3uxR=y3hTTtLba`2<8(VnG{ElwEPYQ;$Vqm0OT{e9a29dNl0i=V|9BB&LX6iY?DAEN!<!5Ln?k=a}DQ;PKbq_K|dxCm5_d!2BNH7uSbu8Lob<d|j%yi*d;@D`!ziQxMQMF{8pAKWJ<$EsueBP@UX9KMbp=qv^#Qy2kVH6aLMffqFid!h8=#RFMfq>2KJjO+KHS&&LMUOtXF0f?>PGA=_r@jjUslOH4S3=~N``ST1!5(lznZA^Q_T!5lJq&UQbwmj(ndTa5gYzBBW27ibEC@wbLdwY+g^(j!~MV=!lQaVsa51LYT3X4WSLW+>{5uC(vj1Zhzq8PA=f1OvHBpZr-<onxrAcg>W@=z0&EaOi<rXvav@&A;<27l}1Y@VeCHakUgys)+l+6qWqFmsUM$m!PIkthYHOKepHMaVqktL^p((4mBc)PO%1BC^;AY^C0?8-g)Jd@F@bzK>BJ;vuWiyA*S_;sZNhDfCq6HdsL^{<V;n2D#2{I>O`7MX&ubS*s9l#Nj+Nss`8bz>sbSLcbZ?Y>&`C!I^Ne(_u{~2N*GP!y@*x%+5L=Dyop#v2UYdb3yK}{c~Grc&AH1E3StV0(dEZ^h_R}>PzT<VNCZiJ5Us84u2tN{oa(Zgt0R6ODPwk=q8=x<E0z=PmRG*vfEM&Ecela3rk4uW42x6ep06C2~d_mi2n&>ev|g^DIh#!&m_KF``*~bnYp<mQRJbV`21?L{2gcdB~PdwWRx{gz|qB_6z<R6u2aG?)`kOIJ`$>ki&_Xt@tgr`b_rtj$!C*;(4P>DL~g8?R==OrWnu16hcS#L5oN~sU#gb5qV^>1dWqeu@3uoaW+Y#y{K9l#6f~!8*8dvy`kow_ieI7ooMXD`R=RONs(i+Tl3EN$iv$QxIF&G|m!aXx|7h;29#z^2yUIOaoKpF^kQW7zO|KWDoxa!J=IDYC#htWB@SRB?8KroXcoker;rV?^q8>HLCbEEM4GzQ<Q~?vVOhR$$-idq%1^gLvH~Qx6hd`Zn+xJO8Wdv-}J^OG$N+j*=kDe!SI+rE{j@ve$&DzyabCgY%cAgn*tSUfLNCCwYi01JcF`g}PWxa%cZcMZ~a~8Qa28r)hX_PN9=%n>(HqmteGkl~1b5kS#WH}*G0ICif$KeCgFWhT@L=rIxEX#F@(wO<bcDdzU3y4%RkfjYcxnS6divhF9%_KuTcXxLwVI{N%x1Xn$k(@K-ltno5{#!6D*MQ#2oCm6@^hV1IohUW6-ho<7VU*(EH7#^P7?i{4z{!OV&_~hgwDQ(Q5YKlZ7J3=8KWj3E(`emvrq%XrbMVU(&H}nHXvz>1Z*AJO9g<eQqzm>$P63y0omx2r(mXO<0^J*gm3!z~f$q#qE7B!w#kDIxx~+@5>V6Gau1=7(L7mV}WnNa|`TM8&hlenpV8-(=3_)oO$mKMj_oX51w{dF{W<JeFis|Gp*i~rkfButfNhDhFQgOi>Dj?TLL;4lnuMr>nkqKe)AkiEcsub6+I06w285HborOoBmmuh{pVyKxlT(|KjzW_^F+I7S2`0rvtnV#8-eT{Ol52C@Wk%GW`b!@{fCJS9@3qX{;Ldrv_Ik&q)`Mc3n$n7o?MvU0IBXm>pnX&u>M5S(nP!tdvkDoI@1{-U-82G3>0+=%e4;%wo&K{+o!?|ePkmb|%Cav0CKM0xL9wc8c79aNG6Ui756Ck?5e3z(g0XEEU1++xl+qk?qGEAgV%tQS~c`EPtR+j-ur>e``4&cd0xqnR&ax#RkYS$68WuxGW!A3wSQtnhJlR!Yp=jH|L>o4gPT@$Z@VHEA<5ox%m2Ji|-g#|v;XA?mRiXaA;&t?_V=fm}{a~T=_(@XU6Ct_P72G_E-AJ${E>u*w9pOG{i1Pb>6Ek^K8hSUM@im&m+YQB~bvQt#K-ov*oFgEP0FeAnw<B@A%eI*zT8-up0BJml{g5>VN@sU!>BxOpnduQ9r<$mI@_|7oU$pX9rr~(-~@{nFSR3LuaktX0M37klsRSLs)F?OXLfj%BO=7qB8oaTo&X|{@KzJAEqk;mMRX*rb)AIf&NqZ&Z_(Mhv_=R+v;@o+1!pn}ei{_s@OLd8TI=vB>WPHax9icKD~svdkU5?EANEXPO1oSjQ`xm+%DVr(jt3mpWwxPbUnG*HSCKRqpvy*E5tGU~4zG(<A{nWO1}btZks7o?K3qF6lUv_Ms4a9|&l3KKx6E`TP;q=9%m)BxJ!sZcQ|fbd`?lnM|Od^W~fb>Z0Ek2&|EkrV<oDM;pY;Fy!ffgL6zk2!&O4L*c)8}M(7i*PP!*$l8Po4^PO1$;-|-%rA}Z>|Cz+XXxX26%u1zB_YrvH*+;$iN>iC1Gm+7O)J^Kzqx;122FBd^D8z4#5aA$hcMj2V5&LO-MBO2~#}41(<!JmckS!m&nc~$__*zVj@=r?w8t21#<c(nxG>N$$<t`+^q;8#9a^wV8Q@{Wa7Y5ltj&4ccFEh>URr(iVYez;x)xHN1;gG<aaB8ltzJgk_m)^piH8Sh%QE`V4~qmA|fPi(j?ixQOl%UmoNhaL%{4g7@y>K%q{udwI?y?-_yYa37~h<-?Qx4pVp3{>we6wwFaF9q;at$_)SX4z1}{0{C2)@kr5?y?som6Z2aC?z9wB}4kpj;{Xg%1u65-17|s^kIp~_49^psle-pNJ@*PKhQNGrCK6KZPpX@lDd#yRw8jRfyLYCY*y5#2<-?=Sq@g~1r`+F}va<}L0qC1Dp?H)6~hZx*HM)}PfMi{^Ci!#1{&M-ob8;g7kj2sbmLw5Ne+ehhMw!8RJK0AMu?nQ1Xm$J0iFFqJG5ZNk5qGhN8U@+K#W-K(DfxpzKY@cMmDoAY7fgiRP)6#aS)2q_aI_C2O%Se-I(_}oK`qnf_a5$VJ?tH|HfY2=RUl_?Z`Kmde5=8^WTPJ@gRD@gr<|q{6NXP50-(&yDN+#Kf2N56^f`bVPA~eV(Mz1mCk!uWH<9E*EYY7|12tNJ>Wq*4wI@n}<_}wx>f8KKAlMh1J{~RSE{70AYMaUgp_P_XCM)uemgzo;^^Y`rS#rCo}WG9<@kJ8;m_>!M<juJX3p*Qy&%XaU<_SO%hbR8Qu&}F)8Hb2yYW+$xTUS)FvfjWw1oT*`<0_)5Stb<8BGd6bOKw>8-5f3B@N*Yp1OhRaWR3->zEUIkyi)az<9o#r2@a$+>gGK|CO+J_fWFtCk@PZ(r5HDAa!j<{v?`h?lR^b}Wj$mtt{PE>_d+pM-=ZLk1{Tk*$sjRP{rLd}+{)|*QA#<aF+1)6SaF9(%SO^qM*a;qF6}-7`?ysAh_5J4VK!V2v2_{CnOHmZHl*hy*mn?;C5SyyAJ9UQCg7Y!EF(&PZz`_OQ2PKW<PHE1$dqLZ|W0+Q;OqZ(YyEQWt7u`Q_w*@&kmbpD5O;G0>A82&`m*k_n&}>>sB#cnReHz<u8sAIx=9<KYR<1FiDChE8wXkZ+=%3tqP7gn1V_BPLHrE@`>TUSC<q~vnYsN5Jgo*Dg(G;>oA&4OoiF7Nwp9*z{kj>2@u#wW|&aF?&_rz;%qMDF^T4{O}bYM_7v8@zl1F^8MkT5!+Tc?PAZCq;{xxvUX^Fy#*rKk@epaPM(pGesto-%p)8q6pVk_kslq))sx*X|sIco}2|;WF<g+qp7bbi=r?p+P)J%O)~=O8ae+*RIueE)$eOL=>w56j|x&XeHrD#(2(ZgGj@Ms+#ICJ*Gs2iHVVg3XeJ3i;D`q@Xx9=%{lt;xTsKz3X6=&#YNR%PQX4SkIY9eUOIqqP;o#(Ri!HYpb;&n`n;;#;yI^{G4ANSt^MX4oE>Jxf6ODIe`VrllGHuRaNRTPJR8wUd1HfQ7QzH!j6@snRxd^??QGVfnPoYf`S#LHP&Gf=CVgjZgP3KBIvK2Oy&9W48C>03P_LxhJZ~rooeV3jYG_}(4;72<x_hhwDFvFefhaI*W2^M7nc4S|V@qtMkKPJr!^%Drt2jpOa?IBxEaR|5Jcy8(>zO#BjhVSfGD|Ped~g|;i9{6B0RxRbMw@Zrht^W9cFP#|*k8yu^f9@cp1OHljfVP(m)$NTGA~fXAg>)BApQ~6^|d;lC24*tQfOj}E%d4^{TPuB;ig~<OR|7sE!aRI!tf|`nGK5afL6C%Xi%uHs>P6oDnOO!^2ntDyWrAjFmqxuaCj%l*G657J{QK-fsvWI?wXt>N&1|{uSE>W{p^7LQbnuYm+b3#^Jsa?=GU?3$Ko?`8E)%abC4$^epBR}2G{<S@=G_xem1+=e0=8Iu$dgHBI^UGE{y#^u8s`G$6<@_Jz%VApt32ORMr=>0`chY#RY^BLxuze#bXtuiHKH?;Lq{?MBhheR=@N$D^|`gEStL?SSB%?(AMNX=eSV5Uwg*RxuB?T>&Fz%p!+gh=)Uz`l-@P}c0oLg!Q49OI2;V-xxHb>f77!V4vcfl6C~=dy~O$BoEVof8HX-*d+BZCYs-xu-$~fZZua)Ikqm8DR=KTG^ZkrTa5Wm)8s`@JTCPxRpISrGhxxO44#y$-e`%I}n-Oi*rOd#nuU}Yjts^>082W=)JHBwC7#J8BQ&zS9#C1)6J|AX?H6OY;6B;zSAN{GhR9bBXc@M*s!#g=9XL`O5F$+?q9GnRQ<7Jw2$$Vz=%Oz@bGqe)N-WURNqk$pL&2wyus;s8k#juJ&gP|y`C@caGsvFeqa<^LMrMYO8+O?sFkV7c6s>|E4WHS7BI#{cNY*-x8YvUoq8|DD908EuI%}LU}3h?0Oq!v_dwW3(3U$!sqP19oVcv(Jn(=$Cw#Y+Vs0SrVijAJs;t$En#`to4<S20UbnAyR=b~0ep0$~}yy#V2p@wha`>e3dXd%0X8N#d!k+z4Zo``n`2_$KDWCY7MEOF7laKrQvrALbCql%@-&3$P3GnwOmycsw|Bv>Md~Bac`&P#Lk8lDef}coLH&5Xh=-DhR)94ob6QQ?cu&H$WI$$g6j|G{!2E?8T}}4thmgOVu=Y)dJOkB?%Ezf>E1{*DheNEQW!2ZZcj++q5nhM}^@ErixToLqr#ebq8Xdjyakg>bYQRWYf~2V1xDSNkc7BsL&<|$@QQirV0}tI0YF9Yyz!(^eP|9aFau6-Z3#jg{9NvHTQ?-9;HwifkfwE=|{}N;ZzvMGeJ6+jgeNCIVFv%+H5F{=^&!u*l@1N`BZ$wS3^cu9jwi~t`$vFF^a9AAS|1}unT8nZosCMMu@qM)ETpGVm=;Nq**~I6DVrpU?t1t6-=e_a;Pd&kG{3Jdp7|SVMfYsaW1Z^wZwz|k&E4X-T_hQG%~W(1L^C51d={|S1mt;Y)|nmm+z@Oo|pfv+~Q-XuPY+VLI*4o%Fr0}tYeRTIpjY!R=r5fkO#lY_Of(0#Etd8Z&=ITzd&5HA_&N;riRt{2!W#Oh(jtCo}q2WR2U76#tdOrucb&ruM)&v>OpLOR%>!Bev}-OywYel^gAt-4k<?#p=nUc&$S;swmT%V`*wuh;y--dB<nOe)Y3iz@q?1&ZHx2LF%G+SRh`4^soM=308p`E<guY;8TscYt^GMO)ZL`v$Qnp93$9_P6q#zJ5dZ)H0E0jP7#t)UN#xOJEDN(Z(vuGq;>VK7&BO`Ag`hNuiy)fe7zdzHzyTO2z(|t-A>hX0z|~5H<ReTg9C)ZmOzgF+J7-?Ip;-&US6e}c>fR_-T9sr#hxFI!np|9+yV?@c4|E!($#P(lqpn?~&&0R_Z2lolUbm)o&}}rvu4x^A#IzAmwiVM0_GD@2&kU6rAsRHUiuE*wI?v7~MNguet^Kw=0dL5%oFE|U8p@gKiYj=nwRO^ug{(2Q4~1)~F&<Gnk|Ue92xUF9KP9=`Nz0F&qYPS6!k(&_TWVH?pWXZRvu&m~o61U{jCI|j75bGQs66ya^=kI*^;OowA=G@?AOv#*34|R>;gdj%ZVi|A#;h@z4uNEv$ox}cO_qB^eO-PMZO8xLZ=sue1zl5_u|@kVY|MNpqNasHP3B>EPx#wH*7Hmi9kFKP2x&;9@-z;T*+UwTjaLcz8eN>Y-_8>vKIEl1+pAgbAIN8NJu!Pt>ZG-1I7`=syprluT`)r>3=AtevUp{*$;forNHJ1eVH|mUV%fLHqbRPJD}>qQ*YX;GEXvwD!oTU?Zka8yVs)?RPk)OmVwP6o6P(ZHIhOx#2nl`d(177Y{c=}C40)Wg<B$guFNGMDN@)(?B9w)MpWaL|q;^8;L}cZn7c4x3D1p<3Jfdp8L7v@lqM~dBDcl~(qh6(RFF*lCRTxOnRvlte#8uGigAO-Aw&lQhATXz0?-bb7m`+>H<|hy|l4%&Z$9biV^e3YyOn=XO5jDDa-$>Xw|H7ZOd!q2!CISJD_k{~F;&<6>?FGu0asjuBOfzfin_cC>UKB4m<yY!_YUnpLO&r<T2|r~N6D7yDTM@zn2!}Fg+4-p$&1CgLzw^th&YQaDJ?B?)ark;>1EKefVTzS!!Q>K)F{=#ZpdKWWH~TPZEMAuX`04%_%+lIo;lLftiW^BkGc9LK{}7OKM;G73Go2k5@Nl%qpaQ&IUB!9WK#8!)O%E#iSO3`ucZKx#f;I#?6_$4hJOP5+^`n(=$b>f0lBWRz&VPt>cRC^*s9>-!-HYO~M>q&)Vg+^A*gd=fZ3+-L3y2EyFQ$#${XwDkhCF+#o}Bb^8DJ<9?C^J07c#nCk$4N)RF@f0!zBU~A})cCW_`yMx(<?=r(yRMiNuRP--;YSC+KD=fFq|-TdaC~V_>ZqTL(Ll#!Um8S8!J~cBxzlYvYFd_mAV^$`%&c_U$qj@Bj;xt>QW^lyA(N1LDMTOKU;iI#5Zc&sK4kK}JJ72~X-h158*SSiIcz4*>wa80KUqXL@uUy`;M+s^S;35WzrN^QDF<E8WqUi>^FZDdKF2M9UzH>kOXrQ!TCiFdq&BSSd8!t_7U?3g$htR<IMyI02XebBTJwNOPlEH*X#2MrRBxhPAw`GU{D0k$Ja}7je~Ug{b6scew4;Uqa)(7v9a;r3p`4pH%o}ZRaRWY&kB4y}A5(C&nZ6JWW`N`-{{}0dHW8VSt*?A08Aa&g<;^A89F%LPTe2;|4gVl17XbxWvz?oK$5kQg%`;3w))xK0!<$4)hxnYeG(55LcE9T$);{Gqmg-tRAPvi_lFjQNJ3Y{4&V!$kEA5ZB$b6BY2=3?g7TV=r(+FLDskzXxG9C#%s7qhclW1*_&{T=$d4!`tRL-pc88n+*!AD%U##xE!A3mVqi^#Hw`$U9fMDT>To34TF0RqK@qPxVBo76aWM$WpJ=v9hZ#@7LcECROudexGrfXq#vM@e5dviJtOMAS(&%oQUMntjw0=}5g5+csvoH^=x{qm@NbdZ5?3v|g8M=Okgvx?NMc%qfq|e}mh1OGO@fZ{GzNbOwskG~w?#F9Z1=bo9cPHy)Xz0;NHAhG_?H5&C=c$jcb*?V$%#^#skx>*YuBIvR1$;&KkZ!S7)VwBEv{ht4SA#!xXSx@2-?$L4GhGeli@?tO%7LhHo74%`$`*3@TQ$l0fz&O>D03Q;8{^-CHwZ|*wXZz^Q*qfZiq+7rr)XC!59;Pf)e!ej6RpR6v>t_-d*8R^0I2`Uh9jU3^?&6D?4cqKeJjLxZ{=d~dCbPe(~|4<C*-iMeb*=2>kq!t)$FjR63E^fZ3UaIf>9tPkL5!|R`l+zaRy(r0Bz0v_j}z63q~a*xp2vFBv1*GB%u?3j!^NH*wQ|iUULM__02j9oGpj%%f~>pUX;Q=09E}}JgN{qh47nrYkj*N20HKT5%5f<2vEU4p=f0+6*$u^G5y&vVjoi4b4^LL=gOo2ZdOEoJ%S6UZj&8u(sYKnF?QA(S>$FU-~tAx_b;4Bi*kFy{iUS}28l<z001k(JC#mjbJKk!Neu+@U|pS@<AyK0(Yp@7+t}N+QzR{JS8LmxTTpO5;$?4f|2b-xK4XbYfzlEoIIYPlXv3^MVG$7l#>bq8!*HmUK@2RfNX#B3yPK3D&ovgOGf??JbyFl9cC>(%M1ML)I)8omE9gtXM3_b{0-R=swtlGWGt=D>q-+m5uZTB&PHLvtJ7SQ8h@7=jAU8r_hLd-;-~|vw0H$;Q7eaczX1x6J1Yj99F7GHNiF$yX%kt0FEaZTpk!}i)=Y0*Uz#}x>5zA!XIzJAx%g;)$pSe<ExX^+t8J^W|@NbvtZYx?6$(jNdL{VInbLoO5&XA#4%S|x~l5d8i@r56h$9JK~BH;zk0}WWn<rxq*7ndlpawu&s7!`KhOfm{L-(+`vaStiqNnG2kg&0;l4FFMn_b1EOmlN$yoNH8|)U;a@%ee+<HGs=xS1k~pi|=6=?{A66Q#mn-JK!Po{w4_}m);B`@6BzZD4(HN?>L>e4fL&K16>;t7jr2>E)}Pc%Me5R@0f1Q2aMzojOJ|Xwr^d}j!RL7AsH*0{B=f97ffDJwnTQ-q9X*Msd18$VOme;t0+_Beyr{@qeU?d;Gw#S99ypnEn0*Tua9L^0d=GQ2%Pn~tGw!H0w<T*;`pzP3**MY2i+iwTJ>G?(7EdlU>P~Q>?@qn2^5wsl5>Qgno`8Xs{Twa4i0V+3jYaT?1N*Kxneo0;8?K)Y&#L-xw}xLVdt5|tWaB3;Nw6s682a$X%o*inv692mjMcK@F_0?!Q68%1!c?%-l3UrG!c{|qn8l#(P7Sj&&mA@M%J|_Oa|z6p&k$TMyikh5(S2@S*a{4*)@j5_JWu--rz1_OOc4B@Zp>-{Cqfc&M9RCsU0xSoV-p&<}Fsj3gt7&KNlciE$J8!mrXzazWYnRRTbes@h#g7c>_jAHK=4*`)fmSm3FdH(oVZw90(IpW)^R<Nk-}l1}AB`0iGc3E$><^dXr@DY0!#zJL1&HiqY?LkKn&4Nz(j_5(yIv{rp;I#WZ<77ZJ<Rk9;trr+P*5&(P4Jxgv*je8r|lY7aJZ)FoR;ze6bFS0Rhwj%N`DW5<P+$Hg8WQ2NTQyD!EY+3fKITV_&$ZXh#qkaq<FD-Nf?Q$yhw+vg3>`|2U?AC4*8P}OE65<W^wbNsDT<GF_8QzOp_j~~q0k^Hatc?pkT)hrcSu1s5Fa?r+ZnQx4Bka{6a)bf!N7l7F$s^w1VfN}!v1K-C@sg$=ncd3Su1>Dyn`nb0W`jQiv+J$Ud1m|OCiQGx4`Os)EAE9pf!><u)iB%1SR$kRc`><MCLnn?=p&2Rd8qD=)2-Rn3kbP)8HXXm4>|4T^S^n-I-ZS22L0y?gB|pIE{ezw6Q`0CtYFzEdVL><UU0LkK7UM74X+B+HKZ~gO#6Q82kQkhDgzDVot|TbaMze*goNGWtoeDwqxB%j$=lV7)_n@C07Lx{LoNKp|WQ$ScpeFgqq16f<svI~VrefB`{xmmNl>@hmTI@A3zg39UGaC8yU&ODHIqlNO0682ga8&fKA+tdiE6r6aqsWSYEla=!|988c##z#|j=TuLEMDF$_4$=5X<!f!+`I~Bv$odV@iDX&07obk_z|S$`X`>ReuNTAk*6;^+X_9^hBV?C62&|kC(*{r_+6CqM|i_neJ@I=x@@z|lwf|eo=Jgt{n?zST|kft2%5L8!QZ9`01)gEKtwD5U(ta>%WRhhkHFwyZB3Suu<V|5F@yVK&w*SF#VOAc*KqV^$&32#R-pwH#;Cup#~YZKa3;eks%rl4y;cO^gX*DU<R#mjx?#E8$&L?<ViRj-0+A4$$8M0d0t&1fexDVw0*Sp`$}k}*2~M+^8qlj&R3X1V(<E(~+@TNy#-%v)2<Av*n@j74yY_vi6W(k-*yXD4HmBbWD{GG(U#A$r!MuVs%vv3Db*RaKXOm<U2w-I&X9#!=WU%pBM)pgfJm9rRW#6GC{qSi*JqeSnc@;km`2$SUDNYoegT6=lLi^MJs|f3g)9Nq8PwFA<YuH17*KnL>S_SI%s#A$h2|-wPV%sLlwzP&b-0O>SZjpJ$1qt9-IZJX>GW5vsmV%V#-n!&);b3YxDIO{U7hUdSbwiHZ;{$H}bmXh0CuT7$N53cWtJ`6vYW_}R+#ZQ$mY!KtesihGUmFS<VFcS2VZ1Xw8e~27PIWKY!&NC>Z0!I<?M^wp&~+9nx3!r`KU{e-t>LyUbs)Dge%C+hX{K9K;SavVLIEDS5pllGlSS0ZMh8jYNXD$R{w-i^rC$|nf(%BEI7g*yTx0ia*LX&)6+CM4$_<%HF8V5}Lc}{s?*+h7{braz-G7qo&B28Crk-dK&#)Gt2}|+Omn{^tnqOUyV(?*nt;jjCbXhkF+jXTKxT`B{VSzP4>vLa89MT4AYb_FAN;`@|t0uHiRW}Y=hXl9{rLNZoRDPQs^}?Q`-DoFG*K|}SCgJj9j`R{7*7_381hQaX2G7T*X9iknVlyyQM~TS{+dc~DruS~Z!;h*6Ks5FX(gLe^O}ar^XbM`E2!MX8)LGh99fF7FWd;fV<~*2ChAD;;yTFcz{US)muw4MB6|SZLlSW;vx#PGP!VH~AUPn94`>v0T)~qr*6*Gt<vhXJt=Y^Q5OSvBUy>9WxFrYX{h|rvF?&WNaG_m=P?xKpKko>=UHRJh_j<@A9;T$JverK+MzgpJJ*(BCnDp}IvpC_TG<)qPWW^ejmB5wS6KoKHi`0Xq)5J%(}5C{yBRKYy-Pm#86+Se!0!jTKbZ86sw@B!18y{DrFQ{@_Kl<QN&B5v#oY>A?~cQBvT_^u3o;ko&zo4Edj5fL8?4VifeqC0%2g?vpYDBvekp(7$wR_r!tZW4nco}Z||2N~w4C7e_>RBjq-@;YjLl0)fWS?I3W4L!GZ4><%Zf+6QUMTND}5MOc`;#<s9G}uR*Nu+&-9dvKO2DCwI4F{WjN>t50PakpG0A`IA1S`pn1;U$z{~<?%{1T#)E9)WXt?BC7a><-o?e=5^Pz}nxaIWt!Ri=3k%**4ro*Qh>+%Cc1(NXvW7?gQAs{~R?TwLS0fsPs&P~c$OLcX}}j&#Mk(*gjBa-2noKpy7FItM3Nb!)ki4`hK^WnA6tkJAwd7n=?D*@Q2B*IVbDEw=i#Zkf}>4@Dz-SkNzv4k=UX(Mb0-{J*7MH33znypb<8)BEV-;6Y*mH46o#3U3<EeRv*+(c@EBpEGhK8UAiKA=v4#IR=E9Cc_USIAwqTF%}W70?9lJlI13Tzc8R>n%WV9K>mQ!e%ToCK#q~HA}0whYb5;QoqvD&!1IJlsBx#{*+QK{DC!D<o>9%Qv&+PTt#lU-_0<?hN<d~QIe;aUT}KwWAH@dB+3bjb=W;?`UjM~z>{Qn)z~nB452CBzTwO~Ee_gZhzj3Fh@Ex*+)6iERZSgev<4>?ztjHMp{-r0QqM0oUIFgB&lj@F{)s+YEre^|d+B3sT_0Y|gE(aJn3|G#GnB<{JO@(3+c^gB|$#!BQ#Z74c#4SO^KjAu>XenMBntWHm+<oRi=aj7Sd|W2dGc}GCt{(e8^F?-96o4|%iHuH1ZMJZG#~m)hK+VpeQ~PhqP0?YLTaAy?*#Bw-aiz`UWb@J+QG{@I5f}#8^E}mg@#2!#z%8=LuKO3-eeLbL6>)gn9$H~KM=fGDUb3cBs<LJM60bFNuqn++d_bhg>S^0iP8eX13;CLmk49xhS*@e+Hexy{H`2?^Jg9gsZjEf92VP<BVMPMGNY6!O7dgcPC7+)v*C0M88vBSM^B#BqC7?9W>CI4tC})PVVm2l1Zn9G~gCR($>9jZIkc`=t&Hs<#!MRlQ2ndZAkQspg!V&bFU;t9?x}lGO9zEZHnqS?9ybcMt=O64>`mL5&#o+_$dlA;uylhc+b9l3(kS$SF5#IPWiTpLgoUnYbR6{sO&hII^tz%g)3ao_;6WDld7>qm1IgO=B;1&F?jk{J5js}jxYFjQv@HgkHBiY75bq#(mn)-L6<lRBBJ(VB~5$!L8MFJi_Lp!triD{&8S_}x{P}Hm3snfu%9|MAY6@W~hH+#j?FO?QidDkiW4j0HhEKRmsV@xu5V$d1pMSZydV6|MU^YzJJ!0n0HPkUC6W{J2YeB>))Tmkg*)geG^Q=D#RF41m`^~VM}!gmE}j+~@IxyBYB2mo;7IkpE()`RWiFqw*8XC6)o%1;?v+pg|bQq#tiJKN`8>LMsybBc5cDk@YdXj(5-w@Ft9G;fB{Itbn5fBF1qr@AMvh>i-K+Y0jzeuFOXG0`L2MSJd*e2Ss=fO*I9ZhAO$?OLZpUZZ3)Xkx(H<+=x0>Zf3r&RgqXhO`j%RKs$)|8B5p-0;W47-=-$%Igi94-CM1c#iGpHZN%pqQ=RFW0rZ)Ku%BpVQ)ZKo6LF*a@YLOd&3Ib#ATK&s!NWWl5#~bYZ{VW&$K|>0*ZLX-ll{Bdc-+}^?p_vH<Y93P0m*dD^-HRY^>Z`<!rS4P@$jk#O?{2m&Qr#@%V7~0mPOzluqOZ>Rsqaw`Q!i{<pn|o&A5Mh~(!#EU)d@*}=d#4j;rSWgwA*yK#b9-yFoxi0<!5y;A{)23MJivQ51Nr#tdBrfZ9qgxqYe`(ig*8EwY4U($eP*y;D}tL%QsSEL2>Df|5b81}8T)ihjBRsl6=0Bd+sDf05gVzuBx=(hdYdV4~D(jyXsy!$)1J^A;Oy`5Md$;SFr#Gl;wpbR;Mi<eER+_z6l8@ZM7Ig`T!R_Zcu0yH1>D8CElbOT((8%E+)@PE}y&4`Cm<bHLHzH5dJ`<0cT-86B|nc}6K$uVeMODB>1`X3Dwlj97*bR5hn>QPOe|K|jb4<Vecgm;vguM{{6Dxq`g8`gR#XP+x>o)t2&;4U217hksW;%yEvETq(VBibnX5~+Rw3rQF#8wc%?Wv)*~6s?=sWA6tM<31x?)2Cl7JG=a;h#-1^RzKOe-7rPO6mtS(s<J_QNUhMM7evGG+5b#xAts<cstN$271ngdp96*FJ-jbk*gg1TE*vlwS`tr%!#R@RB83cGH=ZC=A3Ix8atk|)5^FgjM+ibe;TTg$=^leSo|1X@wLY-mtuq3@l1FFdr4RfAna-3wXTAGX0KSx%^8t!UB!>SQA;=2>+dLA>5a74<VV=#dhQ24X*(k6mSH8?#f;!0S3wt}-T)`2J;qy8O6tc5u_j&_qeIGIM`nz!#9#ooUw>Pd<PDcp@JRg$lN}kXalnc0cs#2N8T!);?(T{WWS}7k+sA~i1_aNU&LMnWPrjs4Cmgx5T;MtowCCyu7<-c!$izMKr>jV^cXi(nb$Am>EO=6?|A;PONEI}v4Du~E+%5_@#jl?`$3MwQ?PupId-J=4~%if)?$c~4?ScVmqh_H*-Wc}_iIs3<{DGaGQm;sr=I(}6HDK#tDh_=&XiKz}SE^FDdZNoNa$Jr>&6-eD3v{4?DsWCZ9RRg(DTn6M<yUUW60r3Jj5L}rL&^a&<Kz$cv31Q1Dq_pX-e-DwG7}F}?HMXOi7Dr<aI(xg%4JAo_ZY(L(;aDZYS#4>jAeNZ2@oy?G2A|Gbj!!rI2TgX$jIAevYUS$yi-?!ke%G+M-UUc{)74@xh6jv1RDvH=*!GiHA7bOO&Mtleg%k)oH!*0gD99}*o7<FBX&9+QiSvXtSRsr@Ig3$tjgmd33q9PvCbS>l;wBI@ng<qd_(VqZTnuk;!nT^=8AXqSpA#G~q@-Vi5~xTN^cG;$jxt`xth~z+W1^H>^<Fl@gJ}jhKqT;AuV@0<WL^fA-~^U=o4_(&FUx3U{Qs#EL_~!*yxENRDb}B+`-o9*cr+UD)=zhE2CJuEvO5F(>xyz^XlWTZ5~)p3+0{?<bQUr^_I>oCCJzI6PxOAv9E;8O;LVD_*p9X1o@G@3$D9}E_<J+zyQ2*AYBc^LpT#pmsyvS>2LJs@x$is)3whF+h|42pQVJc5ME?@aEY{>)Oi<|>n%QN`pi-BVmT$_^$nLH>FxoMWr0MzQT%ZEetVICiOLno%C9>4Z%AxtyQsoG8?W+GTDEFF)AyZplPkz32F;MJTkZk83(l<ALaqBVvGP1{h6=U%E{&<h0aEM<i#H%o|jx@jq49FTW{jQ|QOD4G4rG%x_#n1*B$LUq5xy}%t<QuIaw%(mNcSO|t5M4H%q(ZkD{fmtVyI0EIjolDDSI-)hng4-#Gak!(i!IC|W=Cm2xf^qX3RH4Wr;ekDviLtcO-h0g9(>tV-*{}sY4x>SsSTj|;)v%xR%lF50V=WWM_wl531@<!oSE8oraNZ8IC>WY(I4iL(n=+<)%@`XKRk;X(ZKJx?J9OC+3p*jf8ve+675w*REFcU`76Mffn0Q@A*sHFR6riYa^I`T{rf}mCL?-eG=I+;$Qjiv%m&YTyR(L9jdPV%W1-L+k8j2V9zvRJx&Zt5bOpZ=F!%h5|3UpMu|WxX6ZOSmdMt#c{xqPUZUo%)L#aurT~b^AWA@NFc&SaT|Hev8-WyO@X@g)juBIFW3*j4Gn}wDj>{K4tbma)E1#QZX3<p<`ZznKiupvB`8ZI`efPV*8n2~}>HAI=RRb7jmeqh54xnXCo%l9jk%3@t54PuD%$vVv{WoZufV-Ah%17}&nC?IE_Qz#h}`HY-8mVodf6Ur+cW}DwxSWUpi&=AfO0;-8=EjU0bC~bzlpcgL+KI#2rnsp=gLiSP4y<SLz_a%e50Vxvn$lrvS#0L-%+itHHcc^2t*XLGDShx^WS6dncs#vyZ)&UvqNvcw2ucEiXIh6KZ!w!B33NVt>4v~qy=3x+q4*=iTe<x5QZ#jbym%AF4>}x$ntlSH7Me5pZ3oepe%hej6%G+Vn0eA*X2nbiDr<}^|F36FCONATTdT}*4n54NeChc(XmZXrzN{uoimSfIpK>(*r>0%M?%=ysD)B4Oqtr~nVOoeu*Xs(aECqY5@8X7G6-l-D8RS#-EKf<|1`vn!oqRMZ&a3Vg=ebppNDHz~bFn~?SgV9n8Hm*?zGO`bQ5cz!)Os0G3-(;T+JdOV5roL@bplari?HMWb0<GJ-Om+=;LJ#gf2ExWB@+gm+BhTg*k{oKrb~3znMDH)cQsa@JFHb<;j6n-<x1Af{254R6{tM(XM7`&Ml3QzBpCTdD<WI+kIeIj#{j;Z9F84NrhtO{N8+rP5p!<3NV9tR2=(`{r7|3V!eywD|L>fH;U)$)K9{A&`6`(Yl-f;U|Rn>JC;?3KQ7Jm+R3oA40nx{+h#;%FTqM~%LZxhYx@U<{2J{c2VZ2<S|0Ow|!r1q;<tq~v4rN$Qlg{mjP%Lfvt_jYe*f)D4S@C3}**`t*1G@Cl^32_w3<|GW8x(XG+0_|JW`0!}J>r*nu2R3&ZKzL!Yim;L{NgNHmD=CjfeZiZEz#9Pa*yX2IpBMVDb_5ARsxun(o==YcuoRI`jxR0XOauO(DJi<m15b7y^Bs-N*rlGt;AbK-TgxSpEs=_co5Fy`bS?v#ucGFaGS!y#fZ-4#%|R2Zgr%)iQ%N3iFOTi%G<R&W%{_t+5gdXJ1MHJ(@iQsLtrr@57~^`Fz3e5g4huCn@b;I-)x#oE>iNSuJG<Q@I>@R&Rwc?C!Ov5V!64bQ0lnd@FhrZgVl!lBclxf(Mo4dtDwPaY3Up44H?=$`oP(yh+|=`$Dhe{pZr_1druzSsN^K1QxZrBW8V|ZH7Jv1>gfZ1Ath>bF)T!%7E`8dWw5mC&PqJ;ln)c3Wxs~}#!k}FzEk!p#&KtPD;|;p;VyO|Cg@kT>1X?f_ld$hY8b9Tc$H)(d>4c-o*S{)sl;;K}6c}ik9GF(kJcN=XGnI2T0deFZ4bB{%vrsS!$jyGnD3TquOu~||t1?CsNBYz{je7*;CX2?RvCSSPIyXWe9FK*}2BJwi4ncX0oP{fAgF=lVdrxMbm2yNRQs|LMj63Szf)hfWqGhB66ZZgB;RAWo2og|mpr(4TrT{|R?e=VL7(}=Z5)s_IeWT}_dh2aM7NxPYG7##w75-)<0Y5A(hX}?F*WD!_o(Is(p4Umb(cX3rlQ+_#?(x)z*d-GKNjE6Dy3o_<D%3ByiA*h&Y2Hyn0$xy{dYVJc(^WWDkxYi6#Qer2j6ry)tqZQM`cQp?xC4!HE(nxypHk54`I-u`xV1>rHO}NVYNBI}T1L=2n&-q$bc)G3HHn?qRD``rI{Eb2teOl?%zEdF0HNr;A5`G+zRh>K+Yxiq5gCz!D@tcAO3HgS5E&z7sslWmht?|5YqV>us&#-neCA&8Rl(s#9%(ckFy&)^b#&`V>e^0@!b6v_vo74T-6(p()aAz$bhp!a>Nw3PjB#fZAnoBvAUwa3nOY3dUbBoC2wT7_LPNwf$xBpM({b=)KxkS$9R@8lE_a096>(Ia#geJ2ayIyRJOO?&Y1y7ivtbdfZ<;f(2FsjU&8c@FHGW+1vGbQ_VNK5A0T%9gm2se`aTtOa1Wo!|?wT%rx@i2sqWKCC3XYos`I%#y5USF`bE&egv)~K{15<OcgM`JB3C6{$J}E{Rvt+#vv6p^RE#!?rur%S>E<qqr{4K<flc`34TBDq#F}=%oYB`Wn?Q;<1(DKcVL#enQ!U*Ix`WIE)awGf7sbnQ}Up17}AhYXusyaD=*R}gsQsVxZ1TO`8Sftr5z%EuX6UvrUoYMxy0be$law;^nh}Y4w=}^|D5Z^5z#36;KhZ*d0*_cU@f&puM!h3g;cf@&$;es>q4Cg>INa=TSXc&%hp!iko=2C`weYhd9)f2wsB+Bz=0#K&<2hOEMW<z0lm3TbPa=*+AM#-#-Uk4*ZmIL(T6q-m1p7!ziBpm$d_bAG>n>lsg3G6NnR%TUq<+~d!r)<4^S0SPEn=)`JSNcNh8z9dRfpzdf83vW$lkO8*2m(lBNW%SV1HUyc7J785^(zjlR0S={;K9k5WU#EVGa+NhdV;Wf=}lljyRH`%co=M1QuwE#<-cs@WNY}`XVDksU~mBa`Y5*sp30>3dAX{cW{ocNBKRM*&!te;26kgxTxLuLKnqu!-^|JWz_<ge@cIdiX6k(D8@E=RGH7+0K8EtvSCq3!4zlq-DHB!ag;}iSn^#|mK$n6hjB6TpTYK!-k=%c=P4t?gW9OaazO9pl8#HH^7Nzo%HVmiEfVEq)3{N!28M1M{W{8jzFvXq@lt|VRlg5JmChlzJIB`C6p-S?Y2~)SJV-;~r-g3vm(!T&;YYJjT)0QKH2tpH$)g~qKUrdci_NSi70P@$QQj@~IpjGb4_`~%dmLs-zkWJ|~(?3#QM%8IH;+2m9ySxn*3{>@-X3GP6{fJSCt35a~m=e1AP7x=}pR+^5nU1s5X>t(96P^WTFjYhE{~`&akRXyBxq1h!iO!5%#tAdlc&SqnN|d=0?&(Iph0sKHgt*%Nw^r><ajxzoCJS?2HSzxgp(1)!Spbf~hj!BHIo@&{haEVR`;cELVvUe1<)lE*6$S17%tOTss#bmGzd&lLnLCVO_6z1c;d-!ObEtx2jSuT2tel+OjuO2mLm(6{AGIqR6cjPG=Kmonm*ikSZb!AQ?qJ014P`4B7`*VLT}O~8W|9#a*ihH!2L`7yS*!nG>6$F%oVf>xQEL+{;eZiz>d%SUtyD=A+JBeelL%t{A(>(H!d#L?&rs!X>|Y@h!j{@F1EszLchfOWQpdLlG9YYe5&~D1jCYAL1AwIs`yU=<I-Bj0EOVI#<_;2`(RVO<W)Kb9#=iJA#Qa5GzW$C-FGe*G(U@piuBzpT-kL8b?jkg%XWhd>M>L|bB1T*UU+0RIL9B%2X+eRM;EVXy3URa^I4Zc^@Q(u_%i}GR=_7e374OF{%oUF`p5`M)miRYu!z<bPBLl{@_{x<zKL=GO!yH|mZI7>N93iz|E@wy$cU_*Sn>u!|Bmr}|Vi%j<!8z#NE!&;uqCvuJK;Tb;0(oeYPBv+ZMU|E>8XKegM;6=qgO?Rby%;tD&yb|{+X?upz{*e!SPafND_Z@x)3_{$OO*=oZz1lC)KbA8H11_?B(4~3C9A}G+t~;Aj4&^dM;Mt@SM9_yqpQ+xPe3hLe2SE|MV_?ee5^NXp%r`i^Y!sCDLOBV=3JJP;e1WeMFaCY#JL`+m@?NT=2*j^7T951@fKTd@%&9_swRueZsr^zXOtj_>%_=oen<SI>-yqA%XPt%0Maf&<S7=vfd%$%e&hJu_TdKS%C%{BPe!^B4B;3EoMIjnU6rfo#wZ?cCgkzb3ZQ1W-i@+ExEE_XBlp9RzSyxGvIU5r`Lia7Yk)9!w~3_LoJ{2|p{A3B+MpbUbz%M==xZTf9NfZs+5H=v87qPaPjQVx@A}jmg28xX*;2Yx6!_YhIC@{E1uwG2Jxq%RiI46E`0Xqg_|swlHJr)`QmahKRxwzq4%i$l@?jzBpiLIfnxu=#Pw^=5$5@A$5eMn7wN<6DvG(_TGtjI|E_h$QEwjeFT}~kULwwnklrO6UA>C11vi$-optt~s3W&xsA<iBXZaNj*cCfj!0By@i*WtxCohfI93xa-n9hSyS@*@~w%7gliGHo6T2r>AcmwmSSxR~`CigU<Y(lIM)!=8iJ<Jy3H+tXFW726Y>q<be;p2(?9*OaA+>1a(|M$<2m))`Di>fn%<=xY~;XYgrW{z8Vi^DG_b0nXP6HTIgKZ3Da}3S}_Q!<~SN)KM{`J6Qs5gUs0z+#-IS`p`!fup>rIB}|mslmd<9#Q?_JNMxmktwbdtYcfb@LK*qwkNV8moOs%ltr^_7IJ>i9I&A~UjA|uNwLWd2jSRar!9!{*gE5uQvy6CDoFamLeKNm+^t^<n<1x0<-4{kw=^Eoj;4%v-*Y?lW6i4PGee?CH(rqggaJjd|&7+*3y`9Nvu4+NLe>~?Dz1oGmfLv!=Mgoow!Q}3pXxkKL$s@FH^$9Q%PRUrR`H{0LYNBqOxj$J5f15nOS4)JKz7tMFr#_my65MicCxlEa8O)Z0s$<@0A<@)WI4(a2F6a(`iTf`r|9*R$I^wnKbheMCnQT7*mq@jLRX3<Gtu>a?LbMe`%2~lrxfoyyzn|4v`7-(obsG8-7#n1*aBgd3P%QSviXRGF+tB?tM3lfh^})yv?ENZ~#?D>i&~VOCWHHWj1}%NGZt-95sc^8IG_;XG+ve~(gM2zn8)Xc~UVSPW+mME7<#$y5ptPAuK2Sv4nHwjjKW%9kbW6LQBIY8>b7knq*SqerG^Kg|i0~=mvC3MGj}6rVNzqEWv8##O8?h6$j4X}bLk5Zs)j<H%)guZnxKw{BR~f&c;{SaEznX#X)r_80NFqAXYH19cxz8pYZ9$<;f?il3mQo;~M)T}Sjms?{wMFaTQbZ0#ZDYAu)ww^@>U9uNPrFJI>*Q9_F>B2F2fa8C<N^%HI?4hfHw=h_PzaM0h7iGPW`dtS>8xv{eejK*;{Ub_r@sq7bAfFubr5`re`8ah!L1$A!0l%{NmA(BV5?Ayf|%4zAWfyQ*LQe80gP6NADUE!U<T3Ngnn2W*5RKvnhuti22k9BLn`J;fU$1_PMwe&7nrztbqKy!ExVuZggfqZf}197G+ZHE>&wB1hs(psu1m``{_ETKOfSR_Hq5LkQCVuR?a))Ayg<igf@$D5g4qAeTU&WlRWGK_VVOIJ9fpm7_v42vO8>{L85-XzJL~4AN5KB8y*rNB3N(krzoMN?_7xIW0aM~2igv3>2LcArY=X?7gUSXaevN4+&V<*679lml`8ey9CdAa@AYi%jD$w;Pah*VlTvxy#@C$quA)~!;0e1$t>kF?J9SJwHt9)?P8^I_F9b=|20q<Y7ZEm(`9_%U!qF0n@Pc2+B0y#+7P6i4>$_A|Af)p+hn}(iximtE(sXWOk4(EZt(?D7e&_h^c3HJOoJwQ%j3ZDJAWwSz|`_mFn6Io2`v$53GHGx)9NEAJ8>~waoF{7V<%W|EnM2~F=M@S=Ek-2-aWU!bgsFC?&0Y^$R)0%4tDtx25i1({;jw*Qs-W>KdqFC_PCdMK;Gg`gII*U<gFAroRux5wS`ir?<M{3>;C$#9BNdy=s&f(ID-yrU((@EIamt1Cfsn1Xc{dLDAw~Mr>x`AMcy1UI<#`0&N9Qjx!M)9>N4SZ<dYx2abgpUdUP}B^&F#k+3TL&bdA?~by2@7;`IjKb&Tk(D0L@li9VOl_V`8fe|E*PS|#Mp{rHN+y**&oX<2H*`R5gwF4W8z&M-?q&Yv!oM>KBc^ITTjpE6-FBlLxNrX$g0yxj%P?TZ(j>Oa;=|EzfX@m)N}*SN!}tE_6+$}T*6zd5ka&%&|tNPHzuDT4D@zvEkHqXr@RIS^(o$<pmUt*DN@g+AArHF9uO>_>ozQUWHBLNz3vqA^Bd@%1CY7zIXjQT<dww7HX6g2gpFu#ycn4K`0+5`7t>{lhI&Ho$6vh_7v}BQKzWdt&X(kx-aZ1hs0<PT%b<9YmlMM73bxpDk+sCG4OUqPxlv#qS4uj}m^{;`N%bo~$Z&)cCgWdj&%w^iWvU7Q%Ka*<^nJJ%eIA<OGUP<^4($OmZC=X*+Z5Q6z7e5<^PJv7Wz`2NJ80~&lG}Os-a%SWgzHp78UbfN(?(Xt6UT%SVip3A?Rycj{0`XVd@xt`iGnTynb<H%HP1%hSQT|#o+ee)W*MTjU?^rsX2R}ZUt{vM=j`nTX5J99X`o}RL@gaMhDe)<Yo)XN!I9m8eH}-30ykLj8&CuOVBFwd+byiCA0n0)+~LVVvZH#5H`5@I$*lbzz<w$Bo(qN%{5Md-P?jGebx_GX5$PeYj*GVBkYGn$OgcIRI$Lr5bo!uAEltt;S8*bB%4OD120J3!KmybgmzseGEk`j}Ne4?Cn!O}*g-b`xoTBC{gv_~%DLjIeOOPs}&W~P-kvIfixe)F8hYWptL#z&@0avk2N$5=CxU;ydl@TM~$V#J-+y+UnzoGyImsF1l0}%h@c(m(JX01AjSv9V4{(Kb<_0OKxJl6PzYoqDoSiwt%=yx-uOsX%hfFE>`9k3b=5p+!BlVjT9?*PJ>=>1L+cN;B&aRL5cUZE^osh2;ljGo0KkbtXL8bJ0#ujf#N1Hi5zaG6^PAO~&K9z377d@DC4r6!?7d1;VGg>Mr>sSr1{D2bS&EEd>-)lDP`!shw^Q$@N?U)&JOQEPfqXjykVChc@|Q!bB51<vJw&Rmx;GDfD3O!EiE17a|nU*G)qr?XR&m8jFM6->%mVvY?al_iSkfM{)5uD!=Rs%a$!?~0h6g5uoIpDAJb#Co@`aW>PFYpb&}USSRKJL#CE1mVN@85eLGW(*NU?LaeN+ZnIkvLkVW^S51aWYiS}zTN(w{p38E6!aaUQW5^SmIa_x&&?M{JNkW~$E6L!{~tBkKjovCZ!j=5quG_roD7M8Oc$~x#UFovDTF+Tyk8IlAjRhn!n*OSSSRzF%<GI>>1HaWGHhX>PM&krr<ORu+*)zp45R+dy2_Tji$d>;5f#H4^rC<>LSR|2wtso(VM1NGoVEd-0|y2kC|BWP?pUp;Z<kT$)gr#(_>{DL-<I#|<$&W_fokLtV1sh!I<seN2?%&%vRh2;c8~rUD~V4Bg+w}Bl;h=&8W{&_{;ADpp>_xzj6MLMRZEY-q$97elJpeA;y=Eb72czHBUPO+K!eD>D?ESUFHrz$$PIbuma7H!zlB0K*NYtvOyl`^H&ub0Zb78u>w?-~B}U@td7Q;*oVEwfLaghIZJK`mF|xhEx&nNTQN&I~0zM2%!#khG3Vgac{SSgCEacU)+ct8lGQtMrUdQ}`s{~ijPLVvHlO>wkl&eWL_H(W%D_9LC&>3g=*`gq-V~+Ul7HsE!=pY|Ljq2PH5cj9F1{>Yq0Fpyw5V>WTs5mwbry@UU^N72h8jTSUH57D#eZuS02UYS4hkyQ^;A6<(mh|7-hHAd*_6}M>T12W2nV_21=sOzc5P7!dE6&f-$_wpeMLPpT=r2_*rc1KMh2aj8_ce5<2a$eqcQ>Z>K0V%VBK2?)v$P^?h{&0`Alzx8mi>-FTuF}Qiv`PJ=~y*O8*{zx39D>w%4obKgA_QkVfkJ|+9OLYGkJ1LmahpuOFWc2hDo81`hYy+?#bk>?1Xewqs9Ryz4B>Uk!Bu>8PK4d_Thj^wqltegj=!jS6MEop1QRxfVcv2aH{Tsj-hD)a}BF}!3to<#2GKu(_^l(WL|}(y7R!2M4}<NpDjJ`Jd9>)DRe<$J<vk%jv>{~NIN?DN{0w^c7%kj&hTDHj2jF?mp?!O_>RcHe4E7_22=$|U>+Jy*+~M}2L?<e0>^79!g`JMpyAFul+BRE5YC^)I7kWO_PVwU(o=J|y{e<`35PIHK*+iC505z$V1U{`cQgJotU(T9nW2@8W1ME7FOCS4%fpoDa_2rx13{@jE9P%oXCqZ@3EQGzTupAh;{iQ|i}MJHF`s(``={M%k0yP2V=S%aWF|yhtyf>%$X>lAET!-V_w@Es`a`9adXhMhOz`TCW;Jn3`t<>^@-$`YVQ4D>j5h=@VKg`9IS{}bDLTe*3CA834}w+=FwQ+aT#Wbn0bnU1DEF{51`rAZ0t|F`<-=>W2bGw+F9RPT2aosA#k!z1r;V6B=s{=s*`VTJF2aFtt3)FEo)M8xyrar+N%n$mXUJ>r5}<!NvcGRPBJ-!kCnu^{g9<}#mIp}czPNLWlsXjxxbC;*hp0X$SI(1Ijzbg9m&5EHMC&tsN5)`u%$S4TU2>tc{DQ-uk)<tUWSmBUk-#&Ydlr7UR+v*TPV2mA?*t9A*q)-?Cze)YqRkxqxGc<{_2kjH&p(LW8`phxH#i$(H$ztx`cv{o{fjKjZ~=LP_~iCL(p(I#Jx60vom1M%fKj+CB_>yhI*Gg!rAJerlW6SD3>yvu@sbEKvhRLMiEhN*_Sh%+1|V2a&w=~@Nc1$*-&DVQwv5NwY!tpd?==#ELw_1MiU9Igy#=nW7EHa;#3;{1YKKWh0LW*Wzi>zla?_fRNqz<PBTu4cLg&hTT=RSdJG?>F!H`0y(dCGh?0+V7|G(;~Uj-)lY8_$3k3srlpu8_ACMUhwyUG;KSn%+sCeU$asGz;BNF|e8Prtu$pF*P{^VR<R5qnS~vCj0AUZ>QKcJE~L!7*u**?`20xS=p%B?dn0b2-+rkU9bBjowg0urum~bXD{eK1DCu1~to<zB_=<L#+wk4N^nyUa+N<YY!6dTbz2_I+tE>RGi3ET0EmS<l?m7>MnM>bAQg$zSv*?p)XXD`9aWwrm5?y_$7NmK>Q^b9E34`5Nl@{0oiP!wAooaKuI`)jos)oW;pJAUaz+IjGm}6`1Og(KDW`9>kns@sdnUktkaFP#<XJE(saa9`UZj${&v_lS9%6h1f$8VNxW^1_VBg0j}6py8eFL(-+)%7WWXcN%AphbiOR$9<|Y=b66Ur-7^fVbca|-@S8gK0DIuPefLGdmZKhF=0ybc#r}MzH=bUWAt6h$y6kMrSuK9Q9;Qbr@LoK`de0QoY8f!6$KZ2)sut12tqPs$p7}dT}$RMsLSREhg52cn<U?76s^w-po!bcYirN_A7`)ZC;d&r7hzx(?Yplbxhy9FDoBiX>JT?0)5SF6ZW!}=YnZ#@hRAek{;Hrd~aM6o?K*#NZ|=@HAISM>dX7yaAWI$q>o#LyG8q7}q#_~=145p<JU=q$CJ!J76WNf_X#jMI;gbT$+>e-TVr3*IhE_`K{{$-(Bw!IFrTYR(umnd=xIdXLd_x2JbR;yWVwqP*~(%o5-+9YSS>{Oeeu|8xBtnhRkbo_-x7zujDS%A>giLfmzb&R&@(%cZ4W(wwtIJmWd}kNRKg#iY3N?u&8KYGFJ&_Qh9w769(NX>q^V`KQ^v9m$2bBNg5`ksTb3Ihkv)#s1Jl9fUZoX~><;`;g%)uU<jEqV7&<)WNYXNx2W%(2<H{Q$RrACBskvAu*)B|4ECNW4)G=StLSQBjaKpQF?xx&bdk5@|WnOPCIYvk3cA6FY7r&2Gepi(U#E2%@#5a$EdP7uSIV5ouKmaNe=x@Sw|jg#QFYlbIRP#l7wovUg1l%vn*Zk53Xg?Q?5hf0j&J?Ie9;p&j+e@@Dl0(q6KQXgUU9`ebb@BMIwnNEaiAW@^RjzR|Of`!b4<%k+u1p*H{U{mJ8d${}?Z5SRrk(EJw!_+>1g(F)d;0IxEW0F?KDIqm_^fFw#a;>T+O0Ry|mrz9Ztrm=mA|(ik^;`3gDVzEg6LmeUFv5h%Y30g_|w1^V{!xk+;h7KQn1VEMcxCo+L9<Mf4UcU!%K7eHt{mnjUwY)|2>4CwI>WiMPg*}6O-5U#Fx$XJtw_OyKLOdW~A!Y2IKGJFiW<1x!c$}0QUs1<&E1eIg1VA3QBZC<U|F8NG(xYQ9i@1Oc@atwL#KXCca{m~jtXgJpgN-M>*`(eDLRwEYWt*+~7!F`FP>!8PNKL-`qO<Oj1AT9CkCf&=nx6Ud0D8NdI0>7^iPs^IxNzz0c9^3;9J}ZT&wZ$kAkV|Bjk_Bl^L5vu1jZZpCE-AB_Y90ugau45Vc)h6K(#qFA_3)kUU0U4Hp`l3>x{`&frp+w{!-VC70dUI~VboE0u39%pz1LPG|F-qO?;qEKqEj-3V1^zNvmg>Y_%ttTuonvrpkW_=(N0UyCY>5R2tR%^0#=j{)USSYBRaJB9k2oZpXwIn6Tgdl=+}Rj;sNq_(dY6G@<Iqe1{Z*%>+Yp`GMggjs6kKU&+Jd13AG3q`L<9QCf|avQQ$;g#w9DBlI2&`_);h(o>xY!<l>W8QV^N7U!eU)GFl6}qp(lW#}P7499e72qB2>J1lx@jdp8Q^^oMDK%NYTwL9Pu0ei0YwLYlSYm47kp_`WUEa`kmDFhJ!0j)1w&-IjsAC<NB`n|~j>zyn~VSUT{^`2d(!m106(?Cu=Zk?bW%L_#G25W2i{Vj7U4br&P%&T<H<Vn->EmOQf4Fz9nud&UoYEKW}v3k{MpU+-}6fRqB(Hm#7c2L;0&evWek1otBh(0ZTFB{cAZE(0$B(jS;7>oU~sKugif;d4GMOjZ$9fK8gFCv@9Gf(BacsE-uP>(gZ7p2YmjS_pPx<toIJVgZaEDM~BZ3RHTxTphTs^A-edNi4t{*T{iDAk{gL9Cp9@CK4)ONbGIqta6tG#=;dG<$!6i?Sw%zc6nZL;C@LM1_mKafb{Thbo8i>{_n!saWHd$w!K^xLHIbgj%(K_ip51?=WvW*E6CC!bX#1%fpIJbX~U9Fz_DYW%g)(`_^)_D!!%X-7oRepZ-O~mAVr;Yc<ns6y$<j+U?~#ZQ8r7f{2MCB|GC)XaOJvT9_TAUYjP3ljhq~1ty~)JbKY=hLhL9AIn+t$aw3ZMibU-yVCx7SVo(Plno1O>a~YB+voAaOvF)GkGzm#)aZo&{Q==6@*kCUXBel1962f=W$$h1)WR+KY)>+||(S}A@8HdOoTjEkLDH0u-eSFNS#m$abGt%*>PZayDEBEZK1EQ)r#ufqy8=%+7lf;Rbxh(>ye0)l+3IZ8A8v+B_R$pioPai62!HC!((bfMO1+6Yb6PTsaQ!98f<AxH07ziLtkC<4IDUI|<b2V`h6K?#PF&E?VI9^idjNjGI@_2G)S-Nm+<X!<(qSs2S{47oM$sNrsVdON@lKsk28}cIISnKmsy_2842M|i4(1*VPI`ps%yU#dQG$;qKaEO$c+x3)^8lWT<D>4C?8wy8uFsz;u60Ni|-J*%iN59a$19c|i)+MB|#>SV^N;4zgdDUcCj1Cu)oPOVK^)}TdeRJ75T=|07ul$n9_my$30zwi>Dg^>w8?D;<S7fLHUUORZ*ZcEmU@Q-~n}3xJPLrM#F(WQgyS8Q-wg{p0h?l{J(q5dki@k**3{%l!4<cyH;Lrkr(2c|T*a{m-+A#5QfL=fgiyW{F&Mfj$f(@1Ay^b20|JAOIZrSK=^%cZO+CmtSDri0S3sKFzS$;tR%)vB7h#^8K-n0&a(j&<Z6bNl_AIY%mOn-d6|C0PfmDHoh!!Xa{&`;48uha_6g6&Iwe-GgzGZicFdU@p>Y72xuyr%*NpJGeUHIBH*b13JdW6bmWjA32y_656rkXQEP37{z@rXZNqwPVG*#`m#TfS<96CkVzh9Jn;KL87JdK?Vb7^K#swT5tS=3TJ>(PZ6KSQnls$eguokDl8z4&IK`AMHD)~x}TqqtL4^tZBCMu8p19W)j5zEn6xopAj0d-su%M?T<tSh>&*zZWFo{%(1-JmgOqiIu;$t!sKbBeH%R<zQAbBxr0s;olC-#EGegI{cdiNp&zH!~fI%auh6gh3Fd;GL;F$(t?y8!ik<hR*t8(iMT-eJ0nCy%4gGH${Zb22t%0jx=Me&++!(;7Pxf#xiaO<(7AmIUOT~5H$ZnLtyD*IH(xT@{SVse2olD_&y;1!a?U2%^EvL`}tFyn0_veyfHRboemanx^7En=3MDMw5Ln!v=|y&B!d!-VvqV~f)8PddGl12XW)nzo1$9G9aP#OixewnDGE`LL4ZnLsnWT~!MCotWN#|A1)!%f=07@s?1){|eTk{fMosz$oUTSeRk>zzW5%f`*vsjgX!%cTJyf@EsFWn`fas^|PnW(wmb@X9`hL_mwuZlx}u|vTbbG(?D1Z@HHARRDM7SOw|=In=z)hb?OzA?3m8oHQ);8`#OjXuRvsz1h_Lw^)(nN9RMNrD~eRpXiW7!e9kP^fjfnrd<3FX)nRF{=v2gT@oWE_gy9U<&~(sQx}B3+Emo?Cr=6CMN)Cwc#6E_TqQ#JMd61SKJq2hWfGvHGk4BQ<(N4to%ZB(FoGhriQq=m`Z(R5WWPez9v7!aOwuYc`zjlQL@O-yta+$$m{u&9{V^+$skW?C?^E&(<!2Srgi)GpQ{t+{ED3C<|m>{kTM}p>ayJGWzZ*P_vGR}}m@<Krd8wIP5%M)#Qml@yr9dGq5l_NZ*Sk7PLObNF+RSHhz!IIP`USE9O8<_EwmG+n%OUpELoOLJg*KS8;132Bxik561!;cB9Dg&U!u3`>KF<hxFE$QieYnpVh{}DL5!hE>8_qzL=&;HPD$ws83F4+Y0;1>xcmhH%hm;|0_ygfaJSTN6EFTkaW2x0zG3%+R{Ag?o78bw$F3^>w?C`BJly{O2ufLjbabRXqr#|h|T_^qtk`$*8ZQmDr7Se1@mcCL%E9R!HUxPkddcC!R;Uq@O;w|I+^J`*oMl1*mO$15x7Gj8*b(6!<s)`{Kk_xD7u<*!Ch*u>Q9-1Gan){IZ$NpqzrLzU!h{T9suv@{$D6Km|<4UQF$(N-q{)yA<J0dCkm<bdR*s?Mit1^5R#thc!KIBb(!Vnx5eFoLU#dGu%v?tB6cRZ?J(;4EzNoh<ik3+Klbg56BV0_2ATo;YjGlLQRNgvQDJkS|YGQbro6AhW@AK|e4iPX)VtF!M89iFh;&G&-Yv?(|6bQIv-D6*6+P5V&;NoyJr1+0Rwuo;grZX}@-V7fbGb2m}09)}D)@Ey0qQyAsH!utg)v`hInt0gU#C1kgIEK2kWwO`Y_O_v_*>=FxSQJn(kjY6ltU?w8Urh{R{%Y02SMkGQ!XStuyXvWbo05x7^cwkB?#nb-?=xKAhW-|siMiaxO4ItyQWK{?PydkpOB`qEi<3b3G|amjLwm?{lao_7vLYuHI~8ZJtMkHV*>C?Ns;Tsa0b372;Sc9<>TD+HGRdX2Dn4)&yLp#UWIS|;chAVv2|qzU_Z%<ctt4G{MjWPr~Lwmr&lwFxhf0Z5;V$^cp5QwF&IR0cTulJkfWE?vcNgc{+jXoOAeZ76~M^_0!gfL=fb-ikaVOa4fw3E+$=;h=@X?~$2H2T4I4`>SL$f<{OLx2O@L%jWQljsp5l`N(5-4%i=$m7nkZvzGYM@S;fvzkLvVbYxvOc|Gy8RIUrgC7VMnMlEh-zjWfsJWCM)y_VQCe@g3rbM+VM06fQIpT^iLx|~;n#b1zZW?X}yTfHgX3}9HR)XR>E0ffv6VC^|*u-r<$f;c~GkG>^7nFP!-R_O<8&2g!>SQ^tD*O}}373eip0CAh}6nXYLOboo_l52JC7h6#cO=58NWx+3S+7FPfxz@7}v`(~AdO!DIT2Disx_QFTFPbzW2<eJmcmi>Hb#0@&I7}<1P2hn*BFQ}AO8^g;CN;PwR#b4N)M&hK3ipX_+XV-YZy93)f|>7S>Ha->#<ok%n+{MOBf70&S`y>U%Dh0DT{k|gY#MSadaL$+&GuD7>5o@239G1Engl*GPFeNZ%ET(fhZYpXMrvp6gjJBMRGEwg@kuEat075nZi0_z$Ik6lC0+d0F)TSa1*|k@LKk3!V4O6I{n?=_I9K)81zlmCuBsIjWI>PEc3Rq4z7~vKxHbjYGNceEClP)5uVRFI01z4KMHLEcTG*CoY70*XKYN|^qm9}~QaM&bzduM~sBLX)z`JEz_A7Rvg@u^Cp9@&1x)>P-(02a_+stV~n*BBD9Tb~U7>2e$+U5o*+vc+wzHJMs%2=Hj3{SaWd=4_d@5A)vn&O(o?8j>Y0dOrp2H#%`1~*60F5Z}xd+hm@#SXD|^2{M!m3<-6Vsasp)o5PX{=;9p<mkkVM?8UlpN;kS83zao_^6&QDH7W=3m57#R?pb$nhK!Q@hif+%)$B(mWH@0XSNLqL1!j=GP#)E#;wRA6fSdNW`?BaO5L&cgScT}3U!@Uk_^NGqyq1-qf@<bGxYr1!<po)pR6(58su_(;VEfQZ$1i~W932u0K<><+D;1I4RhSL)gfUVI04b3y7(Fj#z60NDGL`ygHQuo@zj-R)K@$V8xDX=vP)dYK^bdhgCrR13&ydYYUNF~0Km8CTj;^|MP*SqNFo*18UtDtH8n>jf=9JCl4Rw^KhNF%WkflU6~*{O6a`s!0Pme=oe8K9MXJ9iD&rz=qV7a!kra6muj7^UWCRf=US#kAzNF<jmrXCj<dCpS4v7Xu(MH=Y6<-=Fx%C}1ae7wml9d|2OJk0S(Ru^;z)S=M?g{(zfS{#n5TfA(%&@3*MF2|_Lt;FnUkK4Ex<5oi2xi)zU{>H7{mV5(y-A9yOS4PEB0E8$q#=he5AglL$SQv@olme}z?Aj?Y<1CIJmEhu)KUF~kq+h<|NOfVyRdG<`9XL%RLc-N$mb#YMg;?D4=^$?W<S~xfn@TXNc0gGQBQktDw;9$08=NeMy-;VolcTE!{p{kNsvGA|I6xhJMe$9ujD_$|HPqkD76`I)wPD;FBPe1+V+rTKfW#i8(@*=N_5ON(255sDdeP(H{FB-=`|!;S!kQH2z-#O5#z<fA}CH2+PXz9<uYl{U5^U%f=dl0^}*YJ-)1#hA#~l2Zsl<;kO~iLjnRja-7>QsuCE?84wS{$eCjD_B78&zasa_k&k@XYW6j|?H*QvTk}f&MR^Dj9R-WlG(K8Q?u81gw07=K*IY~ros4xC2?%aNWhV{jLESqWWchH>`;1LfmbFBsj8HbJ*<NRJxJQ^T;{`z13y>$rw1~vqP3%($Je#<Cm*a8hw;e+1z-I37zXuf+uLmpkr5b`tz*uHXrHAJnVg|)pi_#PL8>{VH*FzPx(rexXh&P%Oz6iNwP?2u(teT&ZbDTDb>sS^S@)Bfq~11s9c(MWn?u@nJ#i=AmB(ykIJlbMV~L1EIS1q<6Gr!0B;HHkzwC5eP$?rrUq;<V>AWH-h~?T_x#grCPv3T?3L`G}U%W*m<6g0xvqEa`_Du8S76drRQ!>vm&Z{1wQ{QZ8$4ii&{xLjGrxlC#bz!r*n2y$bSa1;EF>OIKyUSn+%+q~&JJ5cnUE3b)czK^nWKzJw?JXw({#B_`#$eQkK-Nqc}tqxr8p8_87R-ti@BWvK$@v|oVjUw3`$W{X~Yqivgrj{VVCrb*f_7t+m5JX~GrXsV;QekC@UqnWQ~v)6l46JRu084=ceydcH*-6y|+G_N07o~<V-*m+9s)3H&Q*`Wf1>R5iT)mL_coa-w++L#f+!z*X?9TX(C$>Gp!ks)jdAhK9|mx9ilckxnwoxZaPHCsdx#DRQ&Xp`<-OeC|a>Sj()Iy>BdT>DUpv>rX5A750?;gZ2LV$u0uwMImQNxJTkc+*gu<O$-xDoixGfU&vyWQBogfb?aKEu3(lUs-cxTIJ+#vq2FF5%V&Hg)9>XubdF=<>M3eT!HK^Sc|&}fs0A_3hyO-RV$hW5n4>xgX1E|)8x{Jz?(}CdFUBlqZj9?dVB2DdJiMUcmM;rP%<9*YE>0j5u^c>{CGf4J>W`V^&^6xM#X6d#3gvn7~TLymX3Kb?G>Xu5c8}((3YU@yvj0Wlk0p+a|3y{f++So>`y%udocc<x$CUobQ*MJFKP%Uft7c^T){c-U0pS^`$Flc&@Z;r6vWXIG@#bhnCNm4ThCP~C~<|C@Q;1E_GXEC{S)_T8}+LoK$G<ITK<#pbNfZu|2bj-5LBU`*Ov@n%<h~RVu}EDX#ujz2W1zVNXJg}tRhZ)iGL0XZyD-jMiPI-%t7PP4Ae;{zb9J|=9Cffp(Lvp!}XUWgl*J7uWIuC4;{(kFt=>nFvy((X@|qU65obfp7nrHSEby+`Hr}`**-<SRb3t(rx+$);qU?D$`-RLK!sIC2B&}B1RrKaR1Pav0u8^3q$Y=Dg_uy9pwcXO3SJ$%^2~w7Qm8ISx3=&(Ll}Rqypsg16rpV|53-4n(N;xAB?ef{jSYYF0+VM~4TBbC=dv<FkUauZIcE78Om5|0VZygUI`HnRpE-O!_Oa?8#v1+Z!sGaTT}2X>fv)BSvHssg)ax?3*GXZOB!bExSM+~+Cr^=68&>JV{QkKU-Gh&!`iu1oYcCSGsB@l*Xfno0UcqAPk)HNSJ6z|89K}h|7gcDN0903X`V(x#ulw$)te=UGG!lpq!s0R3Z{M>cwuO1U4Tex@nOe+h8ocUFOIpdug=`X&b)0fNgBT(e<1wQ{L5BR(<Uf=>`_hRDa^1RR@gl?NJmBkO{V9Zj{Fpz(GuHo~Rd>5t;A)1{={H2g(9pliYV|3+B*%)@$nf=c%@sNv;%0%~M?}=8^rX;1Z5?(Lx8Xb|(L@kg5@jtFl9~~jm;}LmhnxO{P_|}Sq9okV_K4GFZx|{2EPxDn?fL5hW}!=AopPZ)3;8B}=Ki7YUWU_;+?(A^z2=69jutI_r+(LujG#`XzEg`io#T3DKNY6jdOH<iLv1*SedqBv&?6K=^(N}LP076&4nkKuECO1grXTJ2gk1w$OwmsK!r^94Q5<L;CXyUP*yq0(<CX%td2T+L{J0#0p0$SWj{+C5HK}10wvb&TQr!45Gaf`pc+e-`9!C9EzAQuM#(kJDA5G1waO~m40-xvFD0T=ps1^_WS+}mX8(-Jvsw{w+0&Imq9+49jOK*8gi8dYDkSmhH8}*^rRnD3iiN;Ce`E88j^w9n4WF3tEinr*|0U519ZdD_8>r6wtUl&|57E8^4G{~3Za$6AlG`5G>mm1e2RoXmjd&C^91<VIXXj|xOJubi{^DT&}p==C>3d-VcSYXFYZ(38F#Kni`4C=VZNc9~@z6+DoutxqbatzL7uf9y&vqwZ6u8r=OK=)W#Pr*3L904{{sFA#E!UgMu8x)Rc1Z0g^lIe!m_EyUIya67U`5s9$tgQ8`F+If?h?F3AIoG(E<xuugY-W#8{ljfn*NXK3!_26gK)b;biC+?nz{s^GqAV=dm&KGbXftxQRZF8RC$jxB9BUs$!5O4)YYXQFAh;FYh8S(CeGs)GN-T~X5dsbh21j~?UMUxAIY93&w+pAnL;LV>8dcbvsp>dug=c%TibX2WoR?q7xa}-3!yFA-T|qMtsB3*U67MRzN7##jd3;Tcm3OEJf6}!f89V2FdL+U^gL8_yfM9?<RbDvrk(j&@ONc!gLUw+4Lh)(zv_dsxdHKaMN?Lt7dq1uhvEkjs(rv@)gKDsdCK~K7s~RKORUVDe0zG&lfti*`ZLw9)!GN)(+2Oz9XSJwHU{Qat>UvBSiE728lxF~6Vz}pw@-u1XbM+}T+;MFGe8%z+a3?*;P;z=L4g}ZM1%4}y2u`IHt~5QbypYHxy75(<@lFc4wD2M30Y?z$p;gDHY8lUtIzFt6<iw27tld9WGY!OHkCjbwT6Vk$(ULr8Wz4;xptSCd02RjYwHJ6l-e+NBgemPH3if)v3#n2IqX#o<C1nEPF9BOqR(&WIVgmtJVxfoPd)onmf3@fP8+mF=iUgW`?QK;G|E=R2-0xAUrF!^>VX<|^9yK^^)k=+O2${~Kj=qb#ca14qkWL_#p1QrDwfU(G*?v&y1qan<*2(Rfx+gb+*m`)cTh;0xJl>xqc}c+PMl^t@*|!|Zo)i9#1xo$BUsc!th*4d64Je&4S3{j6Mv_3kP}`Zljc)qLx^X+(*6pQ={VX&JekRbn2wRhyd_8JN3<Gy-O)TX<F`KjlM1cZnNDL@z$C5`NO;pctAyA#S&(0r>c*mtY*`(8v3Ii3E8Xc_~OR52Ii76B8XG-bhmzmxSo!PyXPO+{vP=+u#veN~@RAC7zN1SEkCMA3pSpPpAig_7ClRRAq4y0$;>gU-XA#w~w3;xo9iQNk`nb`(g*+w5(B{SC&%Lld1-iEuOKFyJbi<o6{517q-8Qwwpd#@}AT$Bczds!Mg5NHK<-gqyxh?jMq{#Wxdrw@prTl(`hj3jyG?<#wimXN;oS|~_Cu3LgmL_U0$92{4ngQq;MrX`x%6FFqDbH|xWY!(weLo=uHfb_NRG`SJac#j+&jW*eAQ$~Jv5K?HyCth&8R8#b=SY6qPL@uk{q8ZhZApgo(CI&9n9{-nBG-Cv_1}y`6esG&rD1*XKny+Egrt(fvvW$Q-{;F!ph999Rc$_^rK|j|ur)ieF+JyEjC*~($816<Z(jbT2;V@(D%+g10>p_TXM7p(^;qT;GMDHcklZc_+6ctiNWTwnIuCnhjWWI2Y=iI{rX2!?6p7hk^Rvj`5$*AeRt7f#VAq(8TJtr|*|5;L~3E&Ev4+qdU0qtK?OK)Zd&P;4P3#++hB^EU99xw4SZeSh|y;1?@jed4&DwbYU)s}?xxRV5}w9uX6OqaBIvv$bL6=!OuS#gnL5n4+MPo1YkDH5oMnH+o_EebSHmD-7CU#Yi0tQsk>)96MvY__rhC%WiZbb`=4Sz!o2qNDy;m&^1~VuxX5kq$@URv2~)1U|o36~I8&<|l<}gqH%VU3STTNkO1`3QEy>MBTkneH3?sE-pObz<tR5cGLu(AR&JYjA2(P808yYV@aqFo#ENT>6zC1!jloA9B+LxN(X~#^h%?-Yuu|*rjs=CHlplg++SQ^WNIr3xx@;L-|I_o@Fv=CATTTRqnncDdnQx+COA-B*ndyZT@qgl%;I&QSJ0#Q(Qf*QEPs0aoe=O;mHjp82WTKq3*1)a3STl*eE_v@?4ob#-^W3xb3U8)*wiiPsaj!VKv@4GMizE`5mW%+9W`f^8IMf$GT&E>g>xIAG24}ee1Cq~hcR$u2expVJU<G83_w4fv8Kc=-PYbXE?Yn^S+Y)CXr9apaA(D!iIRFbxWiPgSI)KXz0Yk-1<!|iQ7e#<53wZ*90>@*VI@Zp`(UIED+#F=im}3=K<ZTq9n1elOQ10j1(J<{{>10YG(fYA`VNBm{ZA)>0yGO`Ln7Kv96)ntC)e=o;!~!uCL49y(-p1CKa<a6Blc&q`H^Wl&}snC7^~dL^bggQfc#>D){$;iVglc<G?NgR(10dAjiedZK>SoKqFl_3WB((b!k+dgS>j#-|5ijL-x44OdT0fJCMc|Mg^L9r9Mq#qNInlP^{c1^E6i$)n=6rvG$a?PDzmOaa-3iCV4-EV0M4#?AjsH?5+y!7)#KB;KSS-SIh`s{PTFBH&-9}SGMnJ!#ze^qAky((=0vlF_B52l6nC7)4BUHph)st|v^|Z8k@^pcD5=LnV11DsiQvpv+A`$WL!p#MWX&u$Dz72Ru4A~Q5Tb69mD}{GYjlLB&b~#nAYo9x=5>K?G3{E*iWUe-J@ZxY=pTvK{HP?4iDrJ36$-#4TWE=oKFitvWK%wIyZm9Y9GTc02m+4!*d7!jP$yLqOBSMd%W9ZnrO&Ds1^*0&xT|V>E(Fm!Q;mdl-j@xcf_|c`!z@D)FIIhd=nnx@ulHA;1o}J5>P$|W&(IVK4BhOTNPV3Lp=NGiJIE_W^22^~N|?6ca)0VyTg14I3gDdAaIk2OQ91cI<@UsQ9U4KPg;eN<J<vU&VI_MRJYvhY$3aJ1FOp-7s#N8Bz-ca)-XimYP}w8Og&a<~hlud|QUx>XIpb&qIX0j&`Bsagh?=Q_B~EK%fsgUl^4$%ARq#0AEEi$%<QnT2fs6(BKpY{97ReH`f=L7`i!>lDF=0*06+nKN<)vXd0eZeM5$W(fAtSt<`4uU&9&nNIDKXk@S9sOlmiIUFH_^nwpQ~7gj{|XsqKMK-to=}`SJfA-wzPzN2B%XHca#j(CK!118U)ZCMC)FgO|=FeTAFV>DF?j}C3qs>NCi&OU4ph><X_DwT(1D)US66kYA&?|1Q^Cozx1zz!slF}``61A%0PLiPi17<&^UIvtWx#xZxqjqKw*0-P#nH$PEbsFEhjBy*IpQPB`hA~3xk=x)Z@q!_UIt1J6Hv)69un+M|6mGL{S2s=}czMDc>G(_d4-zuQQJ$bao(pu@I_C0HA_Xi87{BlL}#HcEojw6*_Xv_1%lJBU5$&dU4L$5ir)9scJ9xE2K4&GF?2qye{#{dXUFc5KPG;I3J#)w^z<P7%f8CHCdoz989e(7DUg{8Lqmp^+0sYAVPw7ax+xJluIS4?Sg-<8a$dzf~-v~@f-h;ycB4`iYTwxKwZzl#VoKAv9oK`M4x~n0<J}J6V@H>OKW+SYV{_7zre%0Ug3h<N=99_8(|{eA*Cz3B*^d)W|tm9H2T|q@ppI_Y0@0ubF4#W)3H8Ro>Q#onz<m7H9-$MZhtU%G?Z4VhmzvH)<ejXE~&`J#)$K{GR}e&7oKpYBPc!Wcy~A!&+z_qMWJwqTi21GKDniD>#^pS{h?ujWrD3s?ZBru!r}kJN9|04m$sgiF+il)Dr}r|l!^&}X$*e3H{;iE3g|BOOKVQS#7SVq7yNDV@QC6kAs0s8n)uHz5RLBfmLUfACpe^RqBf<BhFO3BR&Y+%{JTi^^Up1_dmFR);gtIpJRTJ>ZQ%@Rf~*H1y6t1=0pE}?FCj-$ySGptV2t>PsC0gqA{F7Yb3VbuQmpRbR!a}|8FAa)nHIbMDZG_iX}-nPM4eb3Nrn<)0!y4IYw?$==>lW3^(&bSCYy`HKzn`(QyLFvG7#>(Sp7F2)Zfue^|<#RRb@}sQ!260r3SaEn|MS;v{T-^U%$Q{W@BB<^R>7E0G^J2HEXF>_hj^J@&nIWa4>LJ-Az|#iPK4P=Sy<9CRJ~h6F5Fx9K+)ND!v87LQz%L=lou9nzBX?*abn(eLCW@AaZlDvU+$Sw};ArMWh%9FZiK?Jotgd4(e>YC`t%ksPLUgr<!V09IC|L=19nqPVqTSehR^V66?tM@mSzB0~GHqk%ML2GK&a=`NQyrSwIK0Dg)bNSdGsLEUSDlx1g{86+KB2&{Yr&!^R8)j?5LT=N)G0hT{uZIj;aRH^LBJ&?L#>{bG__EX9wZlhRxrBhHP*$aSHMxe-Yf5-Zxuv{xZhic`+fdII=tYOit0naui#BX2}flMl{_=Z1J)LoIn3>6ElR$0ra#OB><cu(Pb?^?n^mJ=nNlRE?XVh0RMXXrWJii9Jz2gsFp*mGkK$(Ql=NMZX=v-@wVXjCdj%Vor0r0c{=Ax!{$xz6R>nn(@xs_&GDr-%u!x1~y=cxc4;-40!po%CgB>bPHP9&Vi6VrSa8><N827r<MqP{5#!|BeKa?1rS<*^a~`}f6j=GsjiT-tf9|i7vHJ2j&%L?^Z=J2sZa9*m55)ZD^!@s-&O60VY*C6IltWBZ+y<wUrRzpI)tWgDDZSlW<%n8Z|}x~=FK_KA2w(3T$si64DV}}lB%iVX#>6zSkg*;!~&B`cAXRXU}=o)351d*0L81So;JyXlc;8d1^*RLNCZqhX$XKKhdcPVWs_({=spO0LA>@yEVh_2Yg{X14fS2lQs`0M7qME4517nFVI5%Gyx~)be@bRw>!j_VtKyZvD;2^=HtWqmn$IdCoUm3984>4&1J$4eUuG<lQ)pYPg5>)!SzDB|RYBJFv?l@uOJqfkHc-s!f>od}3lg<}ut7W4`FgYWrJZ{+FS?a?=0~tgL6$#C7%P=|(ij&NK>sQgXc9wYLP1JNPG^!xqA6vLtEfxTV}IKHBDv`-LdDwUFCnBE+^&(OS$BMXoj08&C^<cDI2>u;aQgFpGC-|35<(SjCPbMt3!i5~%uR(RgzI$>@bKkM0jxNNuQMTcx`22*Ff%dP66Cm*_L`9Eaz@1ueQ<@o38|C|68uj@T#`<#-N0|+w!5jpcO~(U%oG3N1)_WN&zl1<Hn1lfaXQh;YDxTA0^98p)*P<lv5Uk2w8u(K$gaMGGzgl5Kg-(E+^Wyff}q54lB)qFmzaEKRtNMk@fGon8A1vXtGA-P-e}$^#6|y5E{jGXx$;7ho>WJfQHY=#f2}C8glTEVuPcPvZZv`9%-lk_<&<wnkBwW1ossiv(qW~xQ2)PC<KPa>j76A;YMPuf!KRK`m7zWe2^<Y^4?-^FUrh*KoJ2|F=f(6xxR<bM%4mg%f^JE!_wOFsSNlyX^hfbOH!iIl#TKRKrs<i?uYn9`Tc`~ds)r6ILx;ID0=UNF28Yl^ReI%Hfg^!s=NiR$>w5@V5-+)2St#I5n3Q0Ww7}cP;!2$i`A$rNG{~=*uh61VOBUJv?+O8B=%e}bpbH80Mg&4isykOzH>qjqeT&)-2&|VTx|>2(n+(wctxFTQxbZebZVKzz{B}fwsKP^TrMyHm!=-^)=pMf_`z-wr5(t5x+Yj}$r3}S!W^&@w4U$OcRs{jY)=IJu8&q%Y$FvCOsuS!uW2)+`0h)w=ps@k0d~IE#0>}pNH}XPqKv!vkBvwmCpxH^T>zx|Q`~OqoY!NwR_I(wfGcZ!RfM(q2`zB#uj)?_F=2wnJ!G!76pwo+daY@P_bCc?kQiH;eWbS8xdt7NaESSayJhQuk$uc(m<x{`brPvN&q2lPuPgRCoHEAA%wO<kKxvj4)d#owj))ob+!;it8v(hYDB6U6eYLJm<5Y3F@jHMW-6Sq}IM~3lHuSLbHoPJn5tkXCu4N|;B?YjI`WAH*7V6%`vE6pN0O0Og-H*hQgA5j}r>Q}<7D;DXk8wwWAN1!V$Hbc=(dc_5Ls5IYpuv^)>(5e17gGPt)(X$U@;^zh%w2t?U0h#_c$I(&~^dmm0M>YyUrAz>7A12WsHxZ;e4lsv37@(imq;;~Pv(@8OGoHttkq%mVB3wb@ZATD^n?2vZ!L0B8dWc+)kHBs81aH<L-`?@5olU#w2*Mb1dP2C~x^VAwVR|-ODs*4Pcq4W3g&w|P=K4F!|E-ou9yK+IsV?P;(J6>>@hqxXJrJ?>;rr1Vi&Yn2qJizTZIP$YKp~XOSAl6kgKXghpyY9D8x)WNMJQ35(sYihGtMX<LHu(Pz%<2^OGeGxl~ObqvKA*b_}qFKedcOcjLt!x(*?cGBE7USu|@ct6WmgUoudcra9A6(=ElhYjRGW^1HMRrIg^S{e_*+<%p`|ER*nUd^O5>ZtD(oW0~yT0Z<YPyFOb4iMllxo3>6=6xz77|qi|?}O{%Z0EOw6+l;hAi7naRzFiRnG`tWfF{qAMU`%w5cd?vo+B6Pe%2s@u5mc0V7F~OQU!kZF&tydC~!Lx)W?vi1*`uJ1H-H!tGCynIePp0m-|A0MyfNs-wkiFtg#kC~d_w}roevc<B#aR!|)g}U%ub>r>Nj8dTCe$!*>Fb*3OkZl}VJ#gxXz?HB_t3mZ^D2}?jHYP?^?0mhnC<;Jt#oQ&*PakJcdI`7fXy<UA)Kcu)g}lno@}E5ha4+E_4K44!RpFEN|v$LH$x!Jl!|*D$%l}3h@j^P_5ymSvQq$>+#(nYY6%D#u{!SU4B)YfdcL~vjSwj=0D5bNeiqk~j<@!-Pc287P0PH9F56bg6!o#bED*ERnS=c9X${-#m;V*&2gD7<wP(JIwm4rE$b0U`RnlX*^CNx)(?HeNA{vAD@U=^9+5S1z{kO0_B?)tZ$J0c>1Yc^!2P5_#lp>j}*>U(p^Bw4WP)wUkQUjLC%o}`zW(BTvB#cDFS6Uq6VGh-UdDU=L$k_HeK}ct$mZ5bc))+*?*B1DUEI7+D>b3MJPPE^a-6>%8D~;WWDb3$qb2*TA?vNKx5VPpI%C@VlBCfkV%{0u3AJ8oEqrGp#|IZALk#tfPJ7>@@9gM6%x#db*(Z`&^KY7ot{^%>V&`kB8qV0e=$C#BL&AaIp3swpW#FpQIGC18NjI={qtb$;mh$PL?C$YpW&bA2uf{FW5DX=}31rYw-#a|16ps?wC0?hS7NO3*TbJU3uT|st40R9=q{YXSMC|(&SN=Ug-GOp<~i0zx=72`E@M<BI>suzAxpI_8tceA;Wi<**A+)-Sb8rMs4k|$*cY5N6Iq5{BM_V!d&7T_2N5pYnz)_}-u!n423IGh8kS)ic~y2}<}nIyB9x)LP?`@r>kx^A#c{|;iqVKL36M`+->P@hD(#jJv2x#ba1LNX7_>iyjK)MRf~ZhzcHm61y_;_>Ddk>gu7>L|avXVG|E+4$Njhjvovc?+tn#;^!Nd8apYP{4@6-X}y1|DP17`GL#yf-Bg84;lSn!|Qx}q@hSvBrd)=q*i3t^x<TbIe{EVrr9{G@+AY^NptiaMxH!?|7ixeN4Va@vSnW8iToC;<(4%ndR`FD65y~!?=|yC@meMlvsa+f;}3$15P0tvXoCn9$51GDI=*@<(F*f(J=-FKR)IVYr4le3c_WBc35QU*CwY5^tcWEHq=AN0PEsIpquB7Vg_Z)rYqW!_B<!QLUZswWZ%gG%LDN-V(5j&hsFf`c7g=}w4pnA;9bIh~Nfk=@s}*T23r##14VJX)EMid1PJ}2WI%AWcu~L%73X;z4iQOe$5d89BXdj7FSSnHK$UN1@hFsqq9BKz!FNp=cGx-N~{g~=|;um;&**~dMyZV_xv?7<FpAQ^sHxRW+BLvK;@Ta6Pho=(sc(8^lM(>0hb4B}$B5gL_g|9Fvl+2_hld&M6eLGOq+i%1kpSlyqs<~b#YvE|SAOthB0v!|&@p#`f^t(~(qSpYI$XD~#%Ru(*KJiOjHx9YH=t(QA4W1MH#v8l(O=pS4P!S#&<ioGPt9Gsu!m3rWg*<V!<Q%fw0pR3*gy0MA*yH5V3(E~Th{#@Q3|tVZTkll#rn|kCt)_9`Yn`AMCqdBJ>1Ms;<CT)DV^qpQeSCDBdIEx)R7Xz1@2A;afaXkn`g$C#x`{(`w=*#O?pym;pM)UhsZF5`1^3Y7BCJ;N62Zkx-%kJUk?;f&L+nALDftEFX9e}HjwGvwRRe4P%WYRwRO#)GQf*czK3zRi9PP9R;In{L%9ii31Di2QyhC{?5H8cT1s8gLh>jrWG2OeiOBg>Lf{wP)c*jO4J+c=0@0k=XONhXB{nn?~ObmI#l?a$$MCXK6H~qk(J#DGwjb3=F8u+ApUv$&2p5dHkg97#s@f{{(3?ybVTEItpy1hv@RM3~t2~>Fx-doGcwG7=~zRNTj8P+-RZ&;)v+>&S<jgxGrWEs%0%EXgxURa&-)~d{ybV8D|+L@$B{u;3Azb1Ra*K_9YfDjR>IwyWUj@QxI5q9Sp5eHs-=$MDuuKw60koeN{u<u^w@ce{Io0%QkcxNARfJ-GW=zsK&$PJnmVz->>uLYy-gWxt*_*iC<?blCL^VWt=v?);c&vwDl*I-^r;u{!@f#S)lS4)9T${TVZToD?Qe7;kLO4|AAc^t3kxZDk?XW}G%*0w>i(;{gL!X|);d(f60s!L~JK(YIdS3ygqO{xgerGKh(ZwPuc-i)F!9GF15rUfYD;~RP0I0}gI#c}*N77bOTgzd`orh#qM<TQwbiirmcmu0qYMGwelMmP2YCPG^so>=l8Gb`#6l?+{1#Y$c?U^~gt;Hr7R>S~e2*SH26rjGWoArGnwkwZ}cmdRl(mPQupJSAgJEToaerB=Od|A{y>NaGc}DLrT8m>1tG;w+tyaqQXj@|>v0^RX~_^boEu##2KHP@m%)A||a>5V{IJ81FHYYE#`-^6@!o$2L_j!Uk*Wv!mX_L~+7%xe$nEqe0I(LKECkLInc8n5EgIsQ-YK2<I9*WyAd&(m@IGyh&48Oc43#)YlV(`;O&{8~+M9q_33&uX#q8gJ9Rk!dna11l6toaVQ5iBw?%K;-DGr7esRWm+=u{rA>}+55rUD29YHR2)|qy_@l+@tbp6djAg;IOdBB3CexS(>m`aWbl%s`t;Q8r+-u@9YOM$+`hnHZm4>H^S`{Nu`NLpAD1`3P!LUhEVBNG_9JeW511DV?g(mYVX)7xLx>yPulwz*7m3(q*aE3bCNXcz6j`{Wa`RF*Cq`r%`(n*2>xRpSi@AfU0?m$Y<yUg6gDL#Q|Dn;1}2MT*>51$%K(2$_~x)^0;%sIDU;;64$buJILtq;npi|c_+E!6%VxcrHRN=o!s*n0SP1`wSzXsJ5Da3W-dEZBi)A>~K9npf-rW)?>;Co24RdvgeISAsGuQCBu<hHf&{VpXT+6ug!xNyIdx|3;Rz!K!!~?9t&u@X~$<CB?vIVtj<tr5|uOqVr?}e)*f<mX($4u6Ge;4#!O{Nlnkr`~#=CD1bKg-@mj40IeU;n9X0ggZA9JX`gthABDQ}Ij;$NnMxp^9Crm3qh&nekg#{+J{%;`^ElLKL&4F<^rj_&rX$ELa##6m3^Hh5bs>8WR~O)ffK5{^hU~qCt;_8>2o&yJRyFza#^TF|`rN+sRO)?)y6Ko{ufrRWFp_?>lqQ~A(6~SH708nz^+s-X@`aBT*gj;p0<O^N0LPls0+OK<Uq<keT)t`)^-dMpVmPziG6)vW#2Y${3fvD#1Mcr8rqW<00%uQiGz^?HF!<c(GO0H{BXjN(qjj$Dgc&!>huFpa{H{O5IY)8AE;HFaV+L{nN-5cn-b~q`v<Z$S9=xKm4?~M)KJHK7TW>e{uIUCF?vo<6#JNj!>i0}IkzPHD6>g{46E)@;<e0$@mO#FBScy8TG^*yU4Z~QiH5Xf&+H5r{se<mOX76+~>lXyT|6E#8&18uKEZLmtS<`$)OMqap*1L9EFl1$Q+4V-D#=_pEcTZis%d*E`rwy!ofjMsitJx_a*f>NQsv7j3d`V*HzoIc$-0jShx<c53Xwn1F)~NwiKZo#8)&=WN{}0*5-<f>kDqHsY#JZNQ9pX^zNm7%+aaA!M7950T^R~9*@~VmGK~_;eY&<mrqoC5tt2`tbnwjXW95e%-O<xApVQ9kuGDbVChrKYtCidlC>Z{Ba6?%kvD=)lvw1ME}nas7JGm_8B?^6sRx9)5(ITMr}0;R<d(VI4xQTe;Dm62{G>e|8b1EDTUsrgH(bd!0kjoPr#$)(;t7SG*U&^1Jg*|F-fDi1_JJL-;N-SgFPe4uDUdp0OWyr}IHFV-X9308_(0$c34W#2gWZ&^VP0Fw_Y+>xc%$StS9!FV{WDP!;1oM|SlnrmaKOy)d!aKjeB=8ER19CxfpjiZ15xjPk2FF{MqW=90r3{3}D<hzaTX0r<uBw6ND`6SG^WeqtbqnCh5wLIo5)}@`4A(3Y>06{B+lthhn3N<D%ikx-`mS25&_8dR`v4<1c`6(#4QY@A9cTRHlqk&y64=0nI0d=T|@ioLyU+TC{2nj%0JIJhDRJaQ0tR#S=u*L^w9_VzD79wbf5tovF<;lg#9wuR?WE=}-OUAWZ8HH0R87+s9W72Y95wVxQa~ABaZrEa~&xjXgQ&wzC$xB;fCTg3ULwmFYInyrM8H!3E5)VvM+)W3qc^>d~&?t-1OMR+9Q&a_EKTrqY^yq7++06+4N;9@d43Krh)7@GB3F&Ppcj)joXoPYw2dXJ)VLvA)A0iylck-*9qhjp90bk!+pPTGE4tS8eOZ#HNeraCZpU^$TMw3x@YxGgx#1^Z7+A*a?2IRIPl1-zA1p|EeKRr<oYD!FcXh>6%zdb?1oma)=%<Ur<*a`?`9<vi)os$55lO-gH>TYxu!=a7+a}#Z;=-)f&;;oM*I3rLyRHHTx;mF(CG5U1CyjG?CC<E4jQhl&bxb`f%+q|Yj)$V^K+sF1|(l6yl`cZM3OF3lL65VL`#p`A;=Vo2`!JVWLgiOC%x)r#2oe;H4k6bt;Z?gR@5v{?l(NpFGu`W+YZ}qs`?-6Jgm&Q1Q;Q?ppK$xEcGpqDYfm;+lKEnAcxBPVMHvrc~gw~^$_02FVXZwK$lwva`2;~K`*vZ)>lH;vihn^^I5jVm=dx$<lq-Ro+&AhW9M!pTZca$dpO{ShBNS}~o?Gw>bF+3e7E|c%!lr`gbpU^wCY~H>aBTJ`(BCotQ#VU$0@F(6j@pH3EjuZ$D=~%aajm`#O`3Np^2cxXP-YmNlKhGGkq=Lyk)N9T`9h{Z+89uA<FY>K4h%fc6jzfGa?dOs8y*BzIY+Oftfeb_B*1(C1lJ#`4oR{ZO!5soSy%_ROv0L9nd$C#$fEJGPXj6u%WLX9rkkeEM%vh%8;~4I2B7<6%N}f;QQei*i#6Belrz0ya20ESC!>%TX7enMM$69*Wu4`gNi|~*RO*M!?=83^zV?)~?K7lJ0afHVKx}wH6{nG>}2x7{f3|BF}lz-y$i;Ym9QHR|(NU)Qbjv}-|ZA|;SSo8^xh#Q@`z2*u{Q`Z8OL<@SZ(Xn)~^1eEgOcW4TjP_WSZ^)tY#O13P#-{RtW72$sEF5>&?XCo$1xD&qydZq6g##C)88@A<C&cdBOb2_P#e*-(w<>c)^b1Qt(fJm_Q+dH*fC62X0!E@zAW<>x7`sgk-ZNX3^T+(elt~E7xs9Hvt!FK``H4ajoLt5AXfu#$rybq)+oY`E2;dLf^s5UkYM(1BYYBQsR&O22?tSeV90o^7dcHWtkk~IUvZjwZnkdm^*}x3$=)!^lRq7-=XOgN==SXh1!2W~5^2^8LceA-zmt2U-&_^niCX#!O(a(5rz#%%d(MHte>sUHeef2e47ivv>JC4lM-%(xt%96!OJwqv^Wdeh|HL|d1u6|T#Oxz70y=KsfB{}|8+tCAmUq$Bc3yz%~ur9*s+!nVON!AW`mv8dAWe%<qS`ew609Au(zX&ZTZ3b^Nd-Sy2NxnOJgywD*2-3ABIY5LWPa;5Epxw9aQ>uXO#p+8HLo?q{g}7K%7glZDwK6&pQ*CL}D^W}d-i(6#06OE7bD({Vi^(yAHA1AVgf{22n7{1aLyd|6>o)F1L38kc+F9$5)mPWrlNX47lB-|dkUux>^@U-IT!Za_$sKcI-C<5yoce=zUI@Anj4{gaqXA+fY**gPPmhGx@ON6m&Dpu(Ylmh4FhC9osCM4fwZbgc=FNc@o`Aq5@8PQIa8t;5bhKLTp~ne;lhL{yrWqw^@}W^|!4G)As)+pfetx8O?c3JZ7|-=5t=A%!4d+z2)kt`>I1MonyWmY6Mkeq}jFO3<jR%OQLjMdlsi5Bo|6{usb5ySEtJ6@e9J64&)3DqkA4=rbjVJS;R65v|1fxDAyYiTOOScDKkSt#PIs003-L7Nc34V1eGy)-=of!YnyTv7LXM@eo_&n0V;UDXk&-b(jSk8ET0&H#9<uTxNYuSX=6*D5BZAZZBNCljsuU_|FoEdT_`l8?F0WRA&#l3in7UUv0me=)PH+%ufkj?=yMBg6vaTleR3x3QzC4XZ;yZ>YWVb^WHn<Tqcj~THPGizFQyCPMWg*S(bXebkM-DnsOTzjKW=?1nuGr7dyOw%#hiW^g8Lh+<s#QV+KVPd}X@I;UtRYGEfNDJVM8vZ=YJBlptCi+ug?_P9-);!RgL<hyA&YCeo9*)#d9_E{qI0xI1e;_OC&8anUpuySZE2?w&)<<j9+LL1LiL$Tl-~9H|2B{H)I(;A!O7<({GwLj}4XK|GWAuSFmifXVWS>#`D){lnV|PFgn-DG&8fhfuWGkMtIy~!|JmbH(3>ELz;o!kNlp#oNVPvswFo(g=1ba>I!nm#?zA!^}p;mJ!ssI|?syWTrXnreq_@IVx2Q~A=X2uQE#knC?<YTy~T>vAsFec~W-5?Hp;!@>3`Zd!E1n_j*GhX6a8aEGpwWp5n&p_0}+thx$r4~H+a?jsVx70MeXgzg14p9?!{SUyWS&Scj7+B6Nt~2A}!7tNPu>`SZOr8yj_iPA`19;;lLggSgZQlSKue%7-GHskW$rxKh4{%5v>66D;sd`ZQCWN8MM|15&C!CS2E^fkGGm?BWhboGEI-ZuVfuKR7S$Cs1>FKxV3jbH&rp^DjXn3BpYg5P?ikU#?3~>A2sqrg(l;}#Ms0edLkYte|i{CwMBqX)aTksNej<TGe51uK6Iisk&^tmw5liBv#mO^{u%x8ixAv;4rDyH$S&&Y@0$2R1WD_IUaV@2UZ;?XjzK{V^Dj^Wp`2Xk70pPf=@B2#&A%<c@|`OzSHMi^0g!l03D=aa!ZS4t;loI^<{Urk;D4*w7&@Swn~6Q3oH%sfg<ZcOl3e3uQ_H^AhK8@C?3^WYqc)5`L?8(AwaL7(@Xw#pNefeqojU4Zu7KR!$uH9U?)WiK^~y}>%%(Jn&TYH4u8sMx#f9=YFLb}NI$^ph;A)*O(mxtm91qOaD9MfRGd&qWa@P-jNM-=%S51y&nKUgZ&$y%;u{L1?i=%KSZJG9O6%z>MvV98{NlAH;oc_~9{N2=qJ^KHPw0s&c5z{<AgM%@qX|-CM(R^oJyp+yMRUoDYdV@F*I>A&+cVmLI+npoqO_R?_%KmoYRG6!~^hfi$<76@WQ1Z+pf!KN7)_iqjhS_5&rq!C^K3cK&`uGIfK#PWNE@I6IBKw>XGZl;678R3|YfgQK=tkg#%ni%0SvGGGbB7X$j#9412WOs1v{ERsb7NsiY?snOW<lOd+PfJ50;+}9gqZ)#}Sd~`-&tidwY^Kq*!w1T&VwxpesAvbN3Q?CWX;_zTmAxHv80#5=EbeN5$V>fV2&CaGmBxxFGG}43^!l+e%C?71*EWDwZcg{(nBZH!#xy^<_#)Ad{ngh%NjYFj}D;g*O>bb%IqW9jZGzh{paFAia;y{_KZZIZCg)a5U!CzBtQqVMu*$IPz+C{flMv_@D7eL)!OEQwguFIv_jBPo&`kgx^e|APQdDIh$d?FU}<K#bv?2sMx&c&!<VVxaI>7aw}b$8_*vd2o~ey{&cTy*@=!6)A2M80H7eD;p+(qW~Fldo{aA-;qT|6gPY-y^$x6B%Pwp+J6IO(Ij2>M8%4qZ;Kfan6$ZuVUnvmF|a*6i*_{ihAlnr#v>u6!+Xche}qe38W?zNx91ixgodrDwB8c$>^}9!>2^Z?J5p0s|N`gGUW~bMR)Jq?%-9Flu7mAl;=vt?_E+JT~^-1qe#~xbg-KpGdF*)#cBepIN{2Zkn)^j%Dtpek*c1*_g+J9kW$4eKCtsUQ%*uSc@7gPt8R+lvqKdrkzIa#{uIZp-@W+Xem~Xhh_SyNyJ{<TZQ_t&VJFX3k7wpWRZUnc2c`q|6U~UKN0@cw5Ujr4g%ko4akMiE(fF8(SXHH&G4)+!h~u(k(o#lA5^SDS;)NUgk<j1<Sxfuespi->N?J)S!_w!Oxf5g2h=}|HgF!-u(Igo2VHtFf#A^{577XTxW=fsXT+JjlEtpDZOy4M^DZVHo+CZ#JVqo1NQRtX$00Mw?`8hbIrQUOXSk$MMc(3wPs9=|$6e<)h%RUFtnd*<agBK#O9|<tzkB;$R-nox#b{D9VCfO25SXZGR6tP4oT`FQGy3Mwv`R_g>x7c5c1*?mTi;21RKCGHxn>9>HTdYKd2XT<qAc-8@!B|DtI-Qn4LU&?EwQ_EDSao-<)9FN)$%eXVhUnzkskt+^)y>oFEC;U(Hp$j5G}`Ai&TdN=kaN|%`1g%4W2gA2CNb#EUxfvKxTh$Y8#ad4Y+^Io#CwmBdY6>HA+uJtY|f;t!UUyBReHPWK)Sl1iDRkc!6s$v1A0hYnpjUBZ!ay?tfe2@Yu?m1l_Y9S84je=<jk9Mu%+~NVbZJvOwxiL`)<A5gA7dV)G;-UGM$Tc#9-3g2^BubqJ{}0nL4#PG#GB}$I}VIc8r^`wW5UmRCUa7!iXeHpDBC{42depQf(L#^Gr==^Poea)zyv(4b4fLgkwVbA+2XaBJ~iBwWN>DrZIq!h+tvi!NS5r^Y(t<96AQ|sMZZzw*>cY3n&HHD8s2CP|gM#_nR4xh=359!hav{=uwOhf?U5}npmUrZ=T^ijnqQ;5W2*K<Q<!gpZE9PC|xZRbd^{HW4Da3M4FTWMHF#KaeVGMyT?&M#36KdN(3B^g4r{~VT0{ddh&IP^c@uZ`ivsojueWZDC%^eOvntGAb}&zXgVm^N~IE?L*CKJW1G`zqne+(<}Ig3F;^C22Sh#St@WH@HmYt;3ZQ1uRVmtSOJzpy5KPIUk}S;3|6J4P&Em}?c9cE^0f-plwzTpWThB0mYW55rZvX~5x!0(c(Mx2r_ATA9i3mS4G{rtRB7Pkl9UPEFXOBc|7k6`n?GsP|h7Dz74OF9G<7n*I-<(ti`u6hDl0aSPq%<wB#M761B)b7hJWTOtHbXylI|;ruG+m(Ro@3|d^YaoHayT5=96JdII-DB&Jv^lLC>4aV@=JM8HJB5ER)cnfRg2a5BGEgk(P%o#FFzD6H$}Nq{~n*e?tc93^*2g~uUp3V9Oa&S6ny90i<G~8s%3N3i9=$TkSM78*W1c4**Fy9<S~~=eSaT=(c_64*FQo8=bE=0<fH1}kQ-7D<-+$aYJ@uwdEf&M(5HZ^7VX4F3aNt40}j*y{VD_=5QzYQf(4=wiAdFlM$|&aGDA4~UPhB!CS4(xX=3K2Y(+Mr?qgZAp%bC8h8bc}X%fK*M5_S{>_R|HIEW;O$~He`YiSVDZBiB?s9B`W#-p>Dki{()X3=*a%g)}@*r~zRY#eGyNX*M6k~kq!S7=x|9LjdIf?{&a&xJWNSjHLHXVxdC>%3S-mDjgbx;7_BSPWhAj=elM&R~R2QV&Xh2pxmqdo%Uwih0!Q=a^yX-UHL%F*6Nfp$JZz?4bZAvLEn72y8Tn1QISxJs!!kvFaCnebRYf+Js6ABFjeR-BSVx{F+*Tzg^Rh%ifpgx6p9}-Qhpy@1tvFk4)Gfn92EB=A(Y5!kQnkHAoEJSS|%g;^=dO$be>GqRnQb(NtVEoBy~HZhT$A>=pgquPxxB#rxJywHO_Y#2^9YF&I$%SFagMr;8{k)WwbQ!6=!KCiSohvB{to2*cxU9aU&T%%c}JNib#Hpy)Z%O4nmO)<wE73f+iQg3ux$FxYqgTGu%>d68bq!KPf_!sqS?AN$9Bdw-$wieg~v??CKJSxn@-r^7y24hJ!=lQY6(Axz@xL&dUM5vWg21e2?K@S(qd*A>VU;M#{SnHaY;2#A;<%LrHz3?3<xuV2Uae5=@zDHkJz{14LogmMQt`B-^(@wGJ6L0G+sV+UPGr0%VyPI++d;y)D8W)S5F))A~BNH8|_;W!<e%>f-;%6RLO?<y~bvG#78<-gAtbZcVTuzwTOh|UHg+nV5E91jCyo(-w9KG^(-K$ZaO5OH!3p*y4KOir`34`K+~Y}T^bY&Ze~8Cb=;s6u0tL`WIo0t9TVJFF!cP=@9L;(hDK3L3<tm}(Pa8;KTaXf&GWG0}4KbKE%`4#&j75oyy6$wM}{p6X4YkpN9;hNy#RxP0c^U=jq!YJ4IXXuw7`pn#1mfB_B~@PN4vRb*BXA~V85aI6LZY)n4g&|hC3C&mb)YP{&f-ay`tJeU#1@L{RReqWft1(g4vBqCm*=$PblVSSxNKLCR=U#l1FqMh=c@PCoepK?m+`;*T=;)3vCdHPY2p~ipES&qiFaAE>pI8eB0v*0x;-P=R`xELpkNE?LtQodAsCewLtGXhbtz0fSSK3#Ztv}hylYEEyoXV=8X1f!VPkNs6$tJ%JjHU*df*`Fj9WE;r`$b`hihlE}d6BFytpwBp*4Wf;xRCxI<k^q9B0K-rK93T@(q~TyN63N0ePt-jmf(TQ}&IM_)LP!`RDu`tq;s7%UFaQGtGBTS608*xc0g8eE`D{yq1~dAhyAUaP*%t)Mj}m5*c41Bcn}%Edk8Dr^G>OZPFg}qwgU*-HEy(8a4d7rWYTItxazQ5aBESdnt{kH2p$`Yti?U+ujJoXyz3ll7?xe`M#_oE{B^L*8{jW(+`+iFP2(r7nj&|P7d%({NegzSop7dzaEMfmP94JM`gL`JV`K`|2PgagFwt$>Op~@~SHcAeM_#k9*?TggH(?RG~$UdgIr+}=`@XT?<(dRbPj$0>V@TrXIi<;Jp5iYsOnUy<#$B2#ZPuQ58aHWj`O$~bQ^bMLkHTs3L$e~l2f(-Ey0xQ%7*j1rrlJN;#TxIHcuI3^q*a07HR@a>~6zG_&Bl2TIABO<}ogZR!#me?4y3SUB*Q@nU6Z{d2g-H7SWplq9+=eH99G(&WCUZNYAHmUcF@=aLjB0^K`tl{8FRCUUlym(6HH2?UCFwoB24e^cEH$u^MPb6mM|lbkCrxd4Mgw4>N0k|9@!7|>$SSMJ5w`magQz-qTP5I>QsMm(uos=6dBP8lEzAzEciHN=Be7I?<yBAj{M=t*6p2A2BCooW5>UlKtEJr`Feh|WC-bCwh2VXSI;QSNydvER@N@m{$dL>(;8cz{X28lYKvn7k{+Hxhc&dkj5Mk<*=zrBhEyg4EwI#I`HQMaBXu%%k9^}6rKYA&eHnzwkjxtQeC~hg<tDdO2kax<O$$QiP=$#;<+leIymZopkUDopDnysHdE-8<y5A8A$!ao=%b5nhq(cew&)+2L59Zu4}Q^8Nl8HiqKFqY{j;S1n%UCZtqDC@l0X%#UI*5;mW%Z-rH4KjuV8?Ft*P<)%HH5tAsJl8>w#frVfqNM@I#CBS4%Mu4n^j&z3#}bfx_Of9Od%_gVpGJ_fVLxcGNZ9-@MyCE+arajRrSK@^fTCpAZFKh)nUB;Udd`Ir{%slpXg=%52n2dA2JVa6ky^lqs*!zp9fKTTn@}AB(BE;ndfgV0P&!(2#t98*(SYh8Ap80o#*DXKfS!d}GgByi0ZVe2oEGVDa|QG`%@Fs_wBZkM6zT~9z`*S#4YE_0zAIOtg$_18gy<YCl7M)RDo8rIJE<7T$B5Ygogz_vp<hHDT81i{!J78AA`jajD)mS&Gl`b^>5cOlf%7!Ss)0m-LkGAaz$u=skke9Lh}3*csVFz6vjQ609jHm30`a937&wpBXzqXON{@0&wy0rICV}z43Favx&du5=rDKF*MEV}#qE;+eGY+f=qbWz9n3EeQ<L9KPapoYcMpyud)ijpmv%ho%g=n!(mn)D|lE)}Rv{A+A9c<pGP^G8v2%}MIM&Dmv`?TP}RqCIelP8=by%<-A_E@x867GilRfhP@60zTOfQ>F9j#WewIq#MD(c)odMWZ8009j=cuNc@}l319R(-kJL{+^1kYp12)W*&W^U^%KFlF#4Li8Y~2Vtu#>g~c1>RJ>DX>M)<a9&wQl{q&|vZNJ3PqK95tD&JHH4`v^{Za*m@Nq4&U=_Fdhzdq3a_0|yYaZ1jXG2Fr@;Qb!E*;IOV|5_gLUw<9dVIq1O1|cG0F<}U$e=7?u;lL6UIjNSpMpj~^Q}OEZgab(dY4$~jGc8)5<(g6pm2W~(x%HqwJ_zup@m@C6Ih#3`<vv#|^O`hv$cJoz(c4<#qqvnxyO41+&<n2-MiuOho2ezt?P+Nh^BH?2nnmnG&>D9BUJT*Ufg4ppgZf@E2uIi+I9Ka)J?2>sDyM>2BpTSMI6tWbk{IHGe5LsgyQIqgI2Kx)rZEUoCY;8@vPWnx-(s<+R0e|Q&{yX`-wVMnk8v+QV9!h{y#CBRXIbjx34WR12#d`;w=XRKqpq`^r9{1*yKi-7OeD^_3C)B~)kjRvRDA{{hTEATo-2KG%#esQnEr?Z`tXI@;VzGr5G+sJqPbe0$h3<M7J7p&!vX~&F`>DuP|=9oRcEK<F~C4#024pzrz9u18$#amH-1sjyAxbLA6TKA-wA!1dQ8bq|H8#M&1yC7k$v^8EmYx<BSNKINQ5o|vkt*B4U<a~R^515#2xp&f^@&nD+5A1g@}?#5XQSco%%C8`V7XzrTWlb7V15n={p`%eRYq9m+EUXQ1y{NRDGiH{ulO6A06bE(%NwCt;;7AsW<ge&T`+S<yv3)^5U>)qP(^jgT1*lA3|=8dzc}rqHkQLWGr-*L&KO-$ePGySDarfl)4pn8YnnFDx%<;x^_CJc|G!As`@H*GTh)lL(KANtsD~0=J?vunq<4#gA3VS5H1OCbEYBPuw%bNH0%|sh4pHLnOM9sTB`LyhYhTUP+>o`k2eWlyJ!AI`%H5hIQPvMnu2SLT@JcAQ;3nRk`e!_E)}_k6!}S&v<@s1+{`+SCSj7fHEhgIJs(S+leF3J(Sd%Md)glW-U(!OyG8(}#0P!c`o^^Q*q=ZR9x`*ig>|>$nzUEpl`%8~3&U8^=;pLlVqirInhL%kaM-p6_&ht>-AH`i9B}XHej>&JY?68uQHLMOZqk$Rdi0D%xB&Nlrp2Dv9Kj<zkugVrX0$3#&Vf9n_H)dLIwAYoEC6TNP5LSx`gsFnq#LZCRS>ugPI+^{@(n)%Rd64QMsOUjN9`_Zu*vIPusS!czt*-n(UE}g8Zuk|gA<^hCeS=OQPN^Kn<7^0E&*%&s5A#W>M5M~m@h}8z($gb56>Bh%Ov{C6{X=+6Qfn6(Mc%f1pla`8^X3JZiM${uSMwQe>A;09h2n}JfzkEE*Y=@hg{&6R2n0$e7FKZ5l>XtMN#qQszWc4sukV9w547TDr~omJFzPik9y}~4IFXIlq#!WE@&uJ(X^!mprwR~b?cZYA0A>HZ-?bc;KH-?faqb!9HI}h$+V1MqCR8oYB<7Im3gQiV*5@e{)fDcV7{2@=TJ>RArQEL4mLV=Bzwv7a|tVHRRI&e8LJ{Xm>a0x32F}S{~S1Z=F6v2g2t>+{0A5qYU)tdn$q8}ZH^MB9B7E5jnp-{YOel?90(g8oPh=;tF?>@L#P3=LKlcNL(nVf)1+h@rY8Ha1nw#%Sf-)KLWTD$^Q7U{#&&GOT_Q-TgHnW7KJ0~@6VY;eQ;;$jtx}k;CB8eN`zTQNGnLq7B7pl}v6uObfKV$SL!kH5@kmPtOb}yPBT%B$n%o`M(+Wo(Ie8g`Q%t0>AUrQlDpJyPex+db?5YVSH`_{k2P_9@-pZHFpgJK6RzQIS;LUdq`XgjJ5ncisqCoeO>EHa`I#DEQSf;d;*-tYFIXEiG)>#e>bMhpJ`78vX3m^JB-+!(OblWz9#YzFuu}n<29Ob8onJ5NWKi+K0WW>;UUGNB*YXHblVCq#*oT0g#q<K<Z8m3HWixCeAz&BQsA1vkt#^6m$!>UW`FJ=t|h<7QzZSk%nm3R+nU8Kt@LZE8^*PP*G6wL3{ntFR+?#d=+O@n86*nVu%q~X=0f&2NKnw`p~V6CABYLgkq$b#RnVG#rGpW^x{kPL}6Jl*WiH|Li}PEZsWERpzqAe&L30bt2bnJWo#7D#hZ!Er=)tl8Sr*7%zkun_(Hwk_Z;58u=FsrOkl=1jqrp|*<jgd)T~`b2yXT%z*ME-BP-G_LDmSc66jy1_@$gqRz|4camE#f-@?Cn!R`sAjWdCRI1DmADVd*kuXKzttm^5Y?v&MP|=<Hh{XDO9$VPnr!SQotc!W{d3=&*Qj4?I)A9vjscX#8+Y!yqgTaXR>N-Lw&nF7*cO<7-GT<}E`F?g_T{6u!!GIxKzR2y-ppDEr6P7sGm(7EQGSO}P?AeL$eI?m`-B_h=w`ONw4jw$33_mFZEIkKd>OS3R}^$COw*cs662Jc{zj9@>JFC0n~}MkI8yR}NzH92TKl_zeoRn(gk-l1;AX_j_Et!d=(qd+lxVl&CuuCB>_fhiD?>3Vq-68Xi#nwM-7J+^Vn7Ajb<0%^<2G;Sf_k1~x_)OLXjC09(xCVgtIKFzM_&FkC?wK=T@A~T(AmxO4!Yb@si@_RBZBe6s|GIhEd=U1Kb3SWm_se983iOZz?BM`@#?VER#H%V>WxNa1O_{L`VPG~i!uM3`c9h>*b?|V{XoAo7GBTTS|@rNW~iPV=iV~*U<AI(>&ZY6Z0pgZ41ouZQj}H=it|>IuxQwxXdMft`_@{|Z)0RV0TVqdr4S)M=1AB)$@WdJj3z(E$dEUVR{w)o6+qIyd5!>(duK(cc`}6bj3-Y)lFQU^Z35V6l)uoAiHE6H$33y?GV-66A#XX+Eu~N8Qf-6$dS};kYkv)SRLxbeU<c;v?<>8fcMZxh%`ghO!i^AM$(P=ePw?opjj=|v<E1;muy}5En=EocEDEil)?k$D-{~vIlC?{7T2#CzAtXXN&<|iBB$7b5oqpg|W(e*#{>)lN2Q!69J!C`Og<pv8Y9SW?cB(j?J-f=99JVaOmE80Ey_&BBO8|TQstGSdb?1QyD`OjuZtAKEGTIqbAnv!|OY=4ZEjz_+(MOvcW7sY1h6S<hpQL?w?@oU0|Fe2d7=EyHs7b!n($HUQMoR`hD`h~`OiaBgQ#&vjxb<3V=S`NhoB6{{vDLc#5a57(0k1Jr9`gSwU5~)wpXRyLBDNB<U8iRG+U@;;b#vNev__;JmB$HINe0M)DYnB`X}P2mUM~)8AWY7_fK3o*rxM(P9pFr{mdAlJe7iM@z4Fo_dR=9OumV<CTqHZz^WoFlg_V_`s%0)jpREe9DzLruA2e|B2tN@c5W(Yo?M!?##TH$0vx0xmiNmMeV!Bm*{{102zm1{;Ev~kzCl0GdG^e|u;0nWXT4;c^L;fXnt{{N&H@;Ogf|T@<WBZ#oRTmA&4lNjTjj*az(y)^h(ES=X?T_H)FCpL1`JIt^7d!4x=tT&Wg;dJA9%fU+t?kxXbHJD{ObWo$6L~ZQ?wsd~mVb&C2_KR@26H<?(Fee5MBrb2Sr;(Iv5M{50Ql<S?QBMt%1qcrlt*Sl(x)>p#`LZHvQJeu{`9xrcyHt;vnm7_sNfleL8iK9*6T6(EN~foFiJh=&0BH~=Z4GO4gErjazJezIq`W!`Ol$n{GNY%>mI6}Xql2Gem|1>7aIA?qDG-Ni~KLKRE_@;yZnG3V?;=c@gvE_0xT9tpgiQs-K4=Rtsrcocu_?fjT9)zpRNlHa$)rd876fld<g*5qT?=nWL-zo7>Y&`ku`{q48KhyX0E=Vv>B~rlv0L5ehHf4s-S&JK>RuD^$ej$oq@mvTd5yByOz^uHg^ie;d--NTJUB#z;KFHfx6dM^}|S2geWtg|IQSVnW6bhw<(B@ks+ufO>MdRN5A~%PpD8ij~0+X6k>4HURpuh^r&8+R}4s;XY~S-%QQ;T8a#W$$^XOcO%^KEy%dn$k8dL>@89uv{*0(VFfh05M`y0x$&`g8V@?>$!oGRve7v&|5rbmwrSuwNwm#u&yO)_MVXQFQAgc3dL>4j}OlX#AcBOP6Y~@-2i>d2Rzd5uVyUA#r4~ENZttRQ+22rtf<WUV^biq}CAoL6%OOB$fxGLxxhKB#PrZ;v|x2mcRr#YM*6a^*kV<QQ&Q&+6bI}lK8&;SHcT93U<d50Se>_0ekz(EzoC$&w>Re{u&18++NeM&;L9Nu#IaNFOXxucStWM*YY?GBtPxvvBSmSkhT57spd#w=?5VZ=KKK;j%vLayo3Rdpc9;JK~m@&8Nh7dN(DF3Nz^7uq~5(mZ)xx-w&Vhwr!@Mtqe9S$tec_|L0|Zc<{jj=&;Q)PruGY^$OU!o`=c&u4kR$&fH+^A?P9FTZ3U)gREM9!_F|?ue}Rj%1ysGV!H`<oBmnBfUVAgl_2l;~=tIo$a5*;5z$XHEcu(TElXD66}R~d1%`+>h9Lv)%j0=Y2bkt!2XI^aDEm<2S7zG6Ti}7O;xvaU*~C8EgdXL<vz~}K7URH$5)k#@NoQ#!J{OBNj>SCX#_yizvClD&}A@+D?tM#jb1%3Ddy+13fUkP3!gU_rE2IA{=zagyy6Do)Vq9z^odrH0%95gpR=klehx=AN~e4c@`5%ZhAj`^wN7zN!iI7r<-sU5T3L`E)$2258<{==`cXpK{x&FWhhVtsX_1l~F>NbOBW+nM+2EDFfl|(xov>H?7`R)?{NxV&@ZnNbqE$^5mM|RtbzxWWh@srSkddk-v2(1hAw~7rH`oeX+DOI=Lt^-9a3On4BzsVG<^1f=HQOQz{QGM1b9<&Jwk^Qcq_RD8kV->Jw*9CAMOl%k8c%l%!@g)Bn&<orXO~Jrsm$f^`u1(>;viJ0UfWsq-Z{(jBT{KCGZNn-?iS&q-vKu)WaYA$zceN01qkJRmg(KIUuQ}zh`XlhrFi2E6*G{nQp|ya`!x%E(Ho`+#~DYM!(A=P>eBtQmeoAyPF)-txgy8cq?ls+@Dy(}Ri9$^EZqrkkXf$C;cV*AgNtX0fObugk%|8KC_=1s1i)(txNupro>^SDkbwGu1{ZM#fHaK+NN<f)3UZd^jeA+%Uk#vI>-S_jiT^Z<UJV>zgo{RBEEAF){S#XbW}_hD==2M@Ogqg=FX(#mA>vqX8w}5|eJB|ioS|0<coLKTx}LTa6Dmpsi^PNe&A+7TA{PNvn?a&^%Q_24Kr(nQOSm~a>EmQj?v&J-RQE8iaO=-UA+%mTl%$sC_ReQVdD|JMz}?wI_V6bw1lcWTu>|PU>E{(_bAS|&uMM$!uEU!*&<iM}C=^r66$=3O1fJt~@#}fyomc+J_`EG#sTpM<bA=yYcsZwEeiV9lmoOSzSfY;WV8~H6B6)Z>VkX)c7E#|jjW$h_W+CGfJX5Dsa>X1u9+L)jtE%HB>GX&wsS2f#v;v<>cPSvS1kOLv=^1i44M{xF^_rA@5FppX^#@UrN=x-yE{VZC_NwB;1F(hI_N%xzVI?~&Ok1gkwZnqCrm91EGtPSW#DL+<o#5po<2eXZPl<{EhFO1juw@dQY}-XFb3khrpZxUdWRI8YJ-Kmt_R3CHm?wj)GYBD&OEZJc2{O?WC|_*{-eYHtSs186d)+g~H6leEBT&3u8F3K#Atj>^B_!M$k%QH^sGc$q4CqQ;r>;~l=yOqUR>L6c`k;*ho_89#Z;IEkqqO*|@49<iB4+?l_Cv|yYk#bXt@~s{|JQ!IL919zHbA*N-*Y(jM*`~a;={>Y#7s1RoC#uQCl{M{Ik}nh2u;>ItA&JD`Kevz=1OFqC62wEN^f1F)1Dgw{V0yCOG{u)4V5`Dg!|;LqP2bt)C3%p2!nI&!Z_lw|Li&BDSDEueg7uG-Ppybq~)TdPkuS4Xc*Dd6STMJe3or^k^gUG?26v$^`y!#wcS6?+GQ>-zm8Y0gHnNff_LZEE`Wp4_<W8~9?6%Xbq&sP^bC0`gTmU?YdBHYS&*zmdKzy9n@2**0CZY9+vSt-sGc9u`=Ah7#+H~t)uNgBjB(U7`0+_?*IBfjhN@!7)C;7PiDq<5k$kX0mOJxGxQ0er$HDa3v_xG^)nPa7@#kfRS(O!Tt3NkB^Up%o;8LO<i+P<bkY&YC*h$*jbe(YMT6-1N^$vJ*hL7?&Zih^Z!-nK)c|br{e*|7{9M`XuavoIFExNC)zu+4pb16Wh+|o$$VbQ8lQ8ZkE3D`JBzt8GMA2vA{+c9vO^p*&WccPHGWZ6{78CDi7!65gLaJrY%0O6Uhb;<_9<F7{jb|Q~3Lh#hm6q#BvgcI`FqW9TbbQo{;xYrYdQBdI!$>UhG@oIxwUU-JhrbUu^`$g^IpvqeD4%&-^$r%W4ptrG_LdYY+X8@TC`Lz%px6&^YdMfkHQ@B?qG_8%06kK7|6a)<cLII&p(thv=CMS>(rn!d)Zh9V_Zk!#_UNbu<Ia0n%C~^uyfG<ceC>$Nn7L>b(YZlT%O(B^xNG9tXkjXuUj-9-V(;<I~WG%UF(?W3-dx6rLIqJqT{ra7T7Wg~uTmhW|6=I9AdH}+e&?5qcG9-98F@yJgIW2w28=qjL;$bV3-bfEHUQiaXWT*8{Z%0y2ihEN2%JwcI>_uj!=(mL=oOX0Uf?Tt>2-rI239rpY&=cp$Z&UhYNoWCDa3>6;mi7}9cAM$VBhiCfIp~4t&ZPFPzxK~w_LyZpqEMB@W^dK;a<V!o2EBY9sKw6j9odzMm4mZZguDV{vb{hs1oSv7=s8S$p8pqX55oPdV#gwr1SBQnX<F@~F@AhRQ2gAmGlcDlJsbmSDYmh+nN_iIKUy9%z~~+F5vJyy1)u_;L_36?oFi6DCbhOH*oi~`aZnTq3oR)0WWx}U1JA#KVFUf!t7Nim2H{@Wwq)QHfYB=eAfJgZVadFC^L&uSnz|ug><Aan_!iuCdEQtS&>Qd~8)+jfO!8Hb7o#e(VP1kMQako}Z}i&-s}wkpN0+T#Gn?IZhng9`mrw_@0@v^A!%Jb2Qbt}p6FybWUCB<j8-0Sd`*sGlh&cqssNk0Cqd`e->4|<Z{@pBzQzQl+*FB-Iy<r86&Gs3xJ8tU(;NJc!kQ8+C4Ow(@E3QRUGqy3R#WfR`g9#aVhCr7VpN+`zH=pqaxRpKVoPGRKh}x?CJgIux|Lo^SWC7CMM6~ILs5jX3p&jXDqnABV65F7naU<Ayw<z+9Rl*tM0PjCI!SR+KH1Gi7aw*dHeH-p^@_1yXCe)E-ekn>VlF{u>MUxcg5+4W@3eaOBY$qY2Ax4C>&A_QAyt>vE%*8KqZe=-`a8nX;lYZT)79&XNp0`>6V>5@!BKimhGo9iS43wp$=MG>PU$OpriE8LZr0YMH_Xc?ls%FO{84=m`>q}E7U($aC)QQhWeGdG(H*y3$CX%2u>^@S^dSJ{1D7b$dziupIAj|{o(dh&EHiOg&ipxYp@$wPPfRQXQrs;ZIvr@xkq-sRe8DV?dINcK(C<+=gH{V4mZM0Qf?8p3~q%69#M0hZ7AbHjs2zmfw+q}pWk-m<*zvf3c5QA5sYU82qy((_mo5|<x68}mTXVrPyd{B~ZQHL33%LvZej{+g3Yd=HbrDur8jI0DNh4z`9dB5^pI68ZMvhZm|bQ;tfwf*kZ6Bc#8lhY9x0JPQdNl71^mc51Nd34nTAMZm74FkMV{LzI=A}f}Wu50&@QZuQVF=g+WW=IWlR^!=Ay6%{*VY(u6%1MuV_9hQDd1ccfY=3iQv?#sTW6h?EV^T(TRWug4XygWr#`RG~o`*Df^XLn`8TG-x=K1GMA(aM5CTK+*FM(dGVyRM?c;`r<@8Cv&f5u2cU41ayc~jH;KW8rasDO1)q_$s4?=g2}OV1m5T`=0D;Rz(OT!F<Mz>G7FL6;6U3Bb`}gw|v~oZt;YKF{peG@25fwJatx{#01?A2D;75qo|>k!i~X?<^yLPwu4nFzcz3Q=v}4;G$X>#6DM!;dhuek-v+JT8E*K$aFoRB7&F75_)VVQ@Y0vB_h_^$IxacY0-GKj=PqF2|>-~P2hQyMb~KwMCt2FqsgdNUO8_+BvI*<=MDHny~HB3_6LoY0q-%&fizV%5sB9oY<^z>PHK3SVoF@cbxy(ZGNqFGPT;a5co;vwNf&e`<`FzJQ{j^+83<ReZ~U9#9I7X(_Ajuu0G3F8og4uo1rOm%uLJJwpH-Hv#WXQKXdO9t3r}`~{sXwIt1lPG=pdNkIrUIiY-BC$%}(k+CP-dBOAQo{Bc*BZgb}8TJY0$~1G1Eb9wqoEqk}%BSa&-iSii8jb#F-~6qQKgWP3(0KOE4pYd!*@GOPL&@(4w814dMNpR)|Dw*4=E4cn1t0X?l>=1ZcDF4;wRJvik60${$K2t<v^^|=`eVzb1jKJ8Ns8G54}_}jdJQwksrAs93;R%RY0ur89b4L%&9${Sv}%62r!E9g+Iz6p~Kr%~U4*6K_q9@wVJZCk5Qwu&O;hQ!y}CP0HPAdvy6wT$Ni;mSofu*jT+RufKp<L10_m@1frO6;(UyOPtnBbo{TbkDDV1;mrq0JxXEIbBe&`|Gx5vVpa`?msIs)f(k4moO><O7tfsFT<c#*%B2xQ0v2RcKUvY9X5WCgZ8_7BqOr}J43*m)^#}Q50eVARGUJf@BO-!-n5T92FND9rDE>GbNMWjE5h%5d+!Qh6>0GoJOk=1NsQjy8c!bz`*8pI3C!ND(%MHf=?*VU!7)<?=|wqZuDj_DMLLv&!rf|&icuL+sJI*I`mf9d`mSs2!_tRmL9Z)~bc#<}Gj3;Wv%19cEseEwb$96`4`JrvQkAf2Ji%=^&!7dVN>+C~!8{+w`2z%hy}DE;4wgcGh5Z(DR6czh2_%j16qWN{j!krqZsS0b2j)Djc0a*aKFgebg3?e;kqg=3eFC7^_NAH|MW}e!g^-OX;05$RKLBPI33aM!R=xzh<AWbOK0EA{w2IQ70unN7VQgm*Xc}&Q=6r=K=CXt&UV&k3`Fab8Mp48gNdGmDI8F^?()WdoU!{}G-3EF>b4^KP9ENItQ)puEztq0I0_5J^e3pO&3n!wpOqhq&XyIhYU<Xejb$<IyxWJFokWui5Qd@*m%4>uzV@Nfnc9ReP&H@)7v;<w0evp^e=ZXd7Ev0*tgmrkyn#xR9RaQI}saJMoI>gkcC3$5l-EKp%%bI9~jYUO_Y*ufD_v0=A+}@Hf++MLXovo&~NmOLDiG?8d!!8QB9uc4uPEkD(JQctVOwyq=XVFpW4N&(&_4d@G#KE%Stq8OM%(~x=IN%>F2-a*oraXJK5DfwGT81chbCrCeW!i&8@@o<fI0v4nf^lIb2ROL9oSnL`{P|&?oDyc*YS1p-6qv8^SgdU>rwj}L7u%a6d>Ud*6+K#bA92umNyNjA{5``St<e=$E#YTgzneVp=}*Af$?yyrBg(w_fl3lcnXRKn6cbAvI@?*J>~t>Dv-u?{q{NY_i$US@0X?hRR@xL`+0QVB?*ziBtaKvqk16LBEJ=@tl0t7|$-zNjPQoTvBoX7bKuX?+Dy`v3X8t$@)jlB~wky<fcV<4uA44K5$u(m?>z_ZW5*v{fuNFA+Oo7x6X<eG&NQLmnZP+PDdy4fSC>zK+Jq%G)o7>8$oZdFfey1@7`YaqUzZD8Fx)ofy7MuYa4ZnSRR@bxTr|in-Uj+vitK*5#TKMh7uTENq=fUur8{t%SV8@O5h}8usVob-uE>!FyP00dl4+*BK?F!<2R}%~t0+RY`dPU(taO;$5n~wy$`1Lt7-qgbmEdvT0lN3DdLJ`A8c#n_YQxeyF>XFlbMiXIuU_rbjIVi<irx0B1kUCP|-rUka)hVRJzVbTNj!3=l4oT250uPQ&A!WZSeEs7>CvZq#o<$^)?#tFP&N|ySqu^gv5<C1i|Nb4^Q1oMIt~HSL>8QLP#k?w~rXk=})jNw2nUNn=Vc2l>o~GiZlJwD@MUzVA^UA2CQp{$0t_2wQC(q)PaxEq5{!30L917)!sXBr+ImUpxbo_Ja7RcdbFb*}`+2}&%GRROtgnV_x=v@O;DAHa(eBs2*345`U$$!DRIkKmUVQ=Oku#ls;-?4sjoJAfVX_q7~``{k+=gt_<w)Tj@*lf!{>UPD`8Dh!7X>CxK{XRDKynv+%ofxtlhPoo2OB|f|Ehs*VR{}-<(x<JP9adyouONd6<4B%3!pxAbAR?eeFBT*)-3V_Yi1iD366hO7)o5lxK8y(d5szfZXp1pap&M3HhA|p9qM3cN6X%Bugr{I}km7!hRcqQ@gN4h#HbTzTbs8ARc13E$?zRv?-2%3A<sATm%GS1`Cjz3T)9v&PiEvUpDv(_6?iJ;92tf)p+dQNA5%ABay;;_{oi$fE1<5?s3Xq>nCzplQ&)7E~BKubhoz+z|^%yl^attquUyr}Ui+T1YdKJ<>y?Zv)g$^~qN-_9Rv3jB)6;YXbk4~bg$?Uh~*oS`ZT08dQF*eXB@1dM!S-+AuJt{xz$Rw=Ih(!$M#<3mHv%)<`8ram0O(-rvdvPn(VmCP8_>L$6gjLyn_vYwc^%lYEb$zx^7TR*vgd45T*F9o&fy7P{eM#506=yc59LK*jNpD~Cf7c3~ICcmHXaJ&sCQjl4ZF=ZYnZlH|SWHMHpUP}T=0+-83?^QfCnpZ_WAInutJ1^>`i|y@27)UU$86NlYNu|DD)3~aKsA7k$QZ<LxQXl<rwOCLx*e?AXCQ9q`Vr7q8pJDsOL#OUCn0V^d<t~^e}DwKSxo^J`G9W)j6o)*%ZwR9@SP|sS`{X-@WGv*g~b6TBN(9<)4IIT3TPp~@qv?=wQ|d!9GiH`Fnp#N^TgVwe_%%Lj$OD_IEgImIs_=QC0ggMx~l?@aByFp{Ml_|gnA}aeeYay_qbGsTHCyO5uzF{fXNzR!v(2el%rO2e1JxyLO-h>c0{q*2_EnB6*b&L@@WNcBGtYtoqpRQ)h$;b5q5WvO>pd_^55_sg4DC;;)pzL5VyS4*&^!#70HXSz)zZIh?Z-Crqv`}14;mDq>J?N?xQ>l{W-g+&6nxV3Lv!tcf(KSEU?tW&^#HTlSw2bh><dVctH;UDN@a?*QktU7EGK>61im9E;Pt?s<)$ev}LWW8CfODV;Q*hF1ucceIX)cIf$!niO4Onu=kRd$@WrNz5w0doXg_k)HeuoAjTpXQZHGm`zoqcx#d%3_OTmG`-g9DiwJfD^Ud!Joge@%8!VD>0mrKf6fduky&fEjmmUY~Q`<_X0T3*NMIgJs6-Q)_4RnwPn8Z@ndzDS+d4Ps>-=wgJb@vC0He-zGgE+tzemDI79u9#&`HNXi<*dJALhhBvIK?F$uqdBHQjfWi1FSysj&tR)GN1GMluFy=)`nXdZX-RNFMmF%MS0z!B^i0C6`LVB_T=CKqAA<2J}-yg%fIFQ+=JbwA*r_NjI;BWXcIC?7AC!A_H5EKQyAG?T-Xm=sWpu50<$9oO{mz;h;t$2n#6xqv`*&phVW&Yqwg?&iMiL4UQFILnTVB};0;>9C^UZBAgvKa62bt{->Yyhg^#5?tTcZBb0}#ZJh~UH4kp40TSI9MZZ?@1P#cn8LP#Iu%M#@?n%QOS{VC)xs_22wZGA)3*8IBj5FfBnwm5a{u3&3fOa`#vcfS4=)1uW<B;|cm4a;ZzSS2UY2hMkopIB+mlN#!}i*Me9S-n3X;8{ZA-^F)*2R`rpoH}4YwlmO~w`@!x2HdWxD64x4!5LY4QpM_tT%u*lzA;*qyEDo$&CTwh;M4!w5uQcwTsTswHPyqT{E9hN{@LD>iwTKSbrLe>_53iH2>S4RCKBB3C99kz{tou!Y(LglfO42>@7q2D;hE;OHZ)EH4`e0o@<CA>(0GwDMrmx)!TKA+e;h9U_+S&sd(#;gtg7;wS*^**67H9U!>pm4+q<0uOjkH?dl|qrt4nLMoQyE86l=9t(MbsI+F~h+B&iJ#N73P=K6K;SSYyU@tY8F>x-vJ{?<BI=E)dx^I$@AZX^b*JweN|;rewmyl`aInY=983{D6Mli7Bu+$@A{FviT#v`vI`#yNY1H;;tcOX22N_(wQ)%WGr&$wt`9;xH*8A5t&iu^LR)M#sB0=b{r+20SXS(vAaSj&jrPV^*ZdqjJWz`t+%NG&{M4)1q#WBYe`VDdPyP3caf>WK^t+g{?!s0MyDt_yk|qfSM9;ZMAqEjhIP(UIGqz;9{4aO1j;9tX2K}z^94~2On6+i7tE{5v+$1dScm~SFbplWNJ8jmA5F_dcV9N+fL5fzBz)(Y$LHa+5PIXi@CEX!N2h#z#_*r8)^i?!OjpYj<s*S}L)7FZI{yu=xq}*X#wpXPW3`-g`gtSh3a5Cm(*J_)&KNd6(Z9d1L4|e-O+K~=0r#AZ{+gyo0qy^H))aBttJo~)1tcITr0TTEwk61kGBJ$rX!8mboYE0$(5wRr5{}8SLG$`$Moba&s}tD_F|(F7G=gjxuO>k=AcX3WrLZ&Y5VJ^r{7qyD8wfY|!hs1e{13Txs4>PzshkzgKtS$auJ7h^4A%=DT(UFX5)MBnO6lq{h(Wq2N}>3=8?>e3w61a=jo-R_WHhiL(y)Rod&NfDNYN73_;0$;{)Q*{0;s0XC}^>lA#Kj%HLqnZ>83(M3R|9$Yl9tK84cRbNeE_80;yd|z3zbNx-N7mx`g2Z{zQtFX5Mum;bdRJRLqVHMLT2RN!f_P^h>jXV08nhuCn|kAU-bTOx8+S^}YxqTQfwtGWV{VDx&VZY*NC5R-`G!AQq&=6BXf#JwVWl`bd!qgb{=T9wd5CL{wXQ?mdCEWsyn*EQ%zu<%ol-zaX`H5~)WwVMu18xy73-x)EQgVwMJYmQPSIM8#0Yv=4EBLw`sGPUC?Q4c5Cq7eaF+V|j57!wL40^$2|hU1=e)L6x>^(gIG50~(zO$h%5aXIIBI&{(jgbq#$fqA5D$F%=<>oFl1i*__cP;&ZzW(0d`xzoF;($3m8Ra6C?$tOo|?Bnw2(gB!bh<;aHv?{)gBrflKAyB69Nkm&SgI@W+Xwsw2@2#M(-t4QOA%Sy6~l7V|t<sDMf@FD`Hlxo^mKPG_WQl}qEgCs*5$sDf-7pY^|9Bv4XpMv3VH(5E%Y!P0)9S3zlLskq)n=SxHh?jADhlDt;TSaf$ApTO$4Y?AQEoWWAm%I@hx`rOLJ3eI(ub~Jql2A$N!e98e@2kHs)rnezL5?7QwCj7a!j<K_+;6DQRe&T>RcwKGVr;<;DMVX({2kfW^pNBycavqGM<g_WdzFa6l(*)<$aFK%pcz-h%86h{3WjBjE!|3Vt1G9Rfgf(h&*Ap{^n0Stm|YPrA*6Z?Z0MIEdCzrmQogtPHxELP+CQDJ9ZK5vX;EVR?kK3*eY|{x)j7z8FHNY!oKUG4ax9{#7<|nhg)hXz>(Uy`^l7k@P^#&@PNuIA6YS6y_tJ=84wOUQF=X&)2+E#Z$lFlbBzD3MRPv^?D3at$-}8^ZwKi$bg=++x;;JVBk;Rco2%#ESvd8k#(U!799lK?(Er_g0Pk_<>o_=Watv0?HSP3OM_nW||09<ZVUsKz6TYo_ZZ(5jf=!jx24XuDw`}q0MC|}Kuf-?9Feb=S!UV=ca^lcjWZT?sy1oC>d*z6Ov34zJ_VnzPu>a!I=Qmg2<qz&2k073<}ox{>ZR~-krQamQrX(bmPnNWgY<i9>RfrMBbThNNY%Nq`x0-P61;$15tPOz!I#|@W)%|ifNLU|2P^>bvP<ChT6Mli$1X0#O=87aqg1w#AS3P=Xalxvs8P2`$P9bi!l*DInI$S%7ax!hj)W5p(<jFc$cW&uB*t=C7~`KGm96!;yBObgBhmoWz$U9_82KznsC_&Id-r7QY?|I>rpYLT$h=}i(V*%R1flWH9&10pu@3wL*gK-8GbTxx=z54z6-jTrbl>Rd?yjpSlgd}@SRDx*=fgT9GM&;mq6N~j#L#4k?XDM#$}^#ZQ>1V&tRZbWU|2aHBq9?E1BH;O0Q*c62F5?PC>3>jaKNIw^VrMPqpSe2-**}<%niu6ARMY1VIkkW`dEOJ9dXdrPaX)waz_JMY;E-ZI<jYiH$5QD8!BSNbMR7}_@$Z}dP!s2gHSo+y056NOWiA0}UE$1@Ua#kPkkQ!ti@7XD(8Y5?Th}yroHbiS7G$g7r0a12pL*C8(0!H(-R{mbdL~z_h?oKiL+87fdtQkw<P-67RETQ|L<ot3dIqANNgG~GygeC8vFFwfh_0j$CcD?`Q2${hX5G?lp(5jzJLFMJmd+h-jyjQU~@CK>YUVcl2^kB{x!^BCx+@fLrpt@=0(?e|xHeHv7M)T3~OA&q7eHYT@<A4Z=91;k=BoxsE0<P|*hQOw-Y7;!XFXcdHoB`^QP&Ci<s!dUla<vy0avj{79yN*ulVcI#gl7@NQ%@?QG*7-&4=Qi~6e9kachhI&anPNIP~iBw=+F356zyWd{&;jMcLtjA<@tZ@rLF?HbQ+LCabc)WC=uWKn4RypI?O|vFUtJU|AKfjZ`&O{TJPJxcsf4<m>8Y!x{s3s=q&Y2I2h`94||@M#878D-U=~=5QZ|Y3gP9N=cDz#YRV?_>b!w;Xj|UNep3`LgOV@ecHdvEfwF4J(aT2%#6X_?Q(~EVNl=9jmpl@8{AR4K!W;xiX~#U#T1XMd!HZ#1+=v6Dg6IW$0X)4Ue!=(Xoyqywt`x=Zczub#?X;Zr)3~OYLS$acz~&)p<q`-z<74_l7V+TY&?{b_5u=4(n=45d298@rgjoAQu%y~(_#6sNds+Q4ndeA_A~>{7Uo*{9G5x}>w+ti!L*8u^CFExcVhO%fE+{%1%Xt=U+Ih27uA8l>JmkpQ)97iKJ(Bq&d)Hyc1Mng8_&O$~0AxcsoP4P2XkbS?935ZoA`kZ95v&u#cC4i%jw3^JIjqtL29H<DG950;8^7x!A3#dRRR-QzCX%VIQ4@%AFic3CQb8j8?ko~#)YPL^xT$ye`GZ~Utm0NS;>4l&z2c~S5Q0Z?5GFsCV&j`}i=M0P-d6TK72KU5zU>J#`4<v?x#6^A0vBA<cQ<Rs3sX(@${{(+IGe!Jn*MgkZtCf>%2)Mbd4_#U27kri>rFO;KwGCCQVoe=YHP@TwUfDZ6MR*NsJ*X#y~)J@w}CSd*1xrX-Zjw7^I^ms$Z#jkpj)1mVYbr~x-fUm{NLSCZiG>PW&`nxfnZZkNyg`^r6y)MNn3xfnW-}zkhELCjDh<7l@Gu51Kn$In#Gc#x=-DEOCuDk8kiccx4z@dLADD(lsOPj)}GXaIq{2gwi>pV8#@T(>UWV&S5_q5_l>2iEl7QpvnLZXiuH4Yd2(7+D@PmIxUYMZt0<+!FUZMW{C5nz+HG?3c$P~h(}w{D3015XmQFQ4Npu^y2i3ssF8$~o0Z4KsQ=@~6<6I~Iu}!e3bqDJN^)PZ3b0gKV{jrz0^iV5~BmA`PbUiCQ{NL47?4A>fN?;IgVkQCjQmc1HmWzV`*Wy1aV<BKAwNZFKVEa(gOeqyGdnBnNP=g;9%^-W_Daaq-I|&5S2QVYRJ8e;Y{tB@q2>A3ehL8Hr_hdl&Z&I~pKmc%I#R}ZGV>#Ry@745H$NVeGkFGg*uqBD3k8Wbc@#6ki?tK*g9n$Q#PTthwhZ%$EBQzLtoTXkR$}A;ar$Ef~xXL$Mmq{@5oM;*S+T1ziDiLSy+Ds=g3RRnnE<56kI*|^$I@#S8{dN(jL@M-hDM>d603%%s!i4krOrdQ5AS`n@Y%4rN(d_|j5&0JN{L=?I59xoZ(fOy#ZED}oK*1W`B+XYW>&$m$WG56tpCR&T#4hMF%*`qrtOD;AX4<AX<=l)yt)Cq)szHPo8uwGV5v^mALk<IU{tras&lh=U&Z<saxB3p@JXOxf%L)+bbjwo{qv0R`P=m~ia7_-oKiC^gBj(N0rz)UA-GWkjQH;Ax5m(1a=nGN6=8b1QtraVrACQ~nqE|qXYS8loHWVg#D1L#)PD@A$AQUj4WyRN-I_IHOq{Rpgsj>V(C{z0<hZ=(f@<gYl1l<s@hDv&<M-Sp_#Kb*VgvS=Bq}0-6h3tXHgMqJs8g)1%XHugNvQH0x^@jMt>S!#Qi-hYzLE&zZILAehJ>mTNn+II)AIX<+4KR^UYwQ7!7Y-qis1vEA2R=Le?#w%GzdkUe_yr8G;}ldJW+p+*qq{%^^N}bN%fXS9W(%PPoBM(FrUOmv6>qSp*r=d`F|<+^RM9K9W6UKbSv$@5*DNMs$Cg}oMJ2ItIZf;6UsqP8@{Na!E)+B4D$bWNq0oTyvP@mfsFrS`3(M7x5GeQ&4Dh;b6_Y^KgV~W7fnV+IDMcp={u*DJ#*P&jG()~!l)G8ZE1|;L%Nnq7WR!DB_mo6(su5_`u6D!Z?opf~!;jIohO1YL+bBdGlIfsQ($kMBQPY9Od#L2$J0&(->l^=-ZJGqW7kq`<MS8Fvb{yOSq8qa4N9VABj1OFEoL%7*Mg2Qx(W;((io1xiio2-+j!83#dwVhf5wM3yz&}(3HDPZO<GpHcta>3TKN8@RI9p_UVBO+`!2;!Ci#P;Ht2hS+<8m@(4hj9)Ob_|?FI?4;oPu=666N7`17F$`$w?D65QlQC&}YTqa$FTyr(@o|4Q%iUAJAl>CIs_<(C_OWCMI4a6}|F~^W1Nu5!DitU5aKyN=$TqPycST2!w7vT7$GAEAoL(xuF3j9OWk2`)7vsoTw(^%UIA}u8S)?YQ9vonZs^OH_hnr6n$kPG^8PRWfCZH*dEIV;j^<Q{SfW=Uo+d6r3T1cyPthnO@Qo@{O8ktbin~*D=Cspw^)~r*RxAcRUEVIlr`CI)l}v+1f?HwYJTQY_z<#q@Ge~=5wVa0ncGtkc(ZX;f4FemdGu5v(V|Yvr2V}p!i;0x{neY>$a39~rIr<juBse~3#85l%B_iSNnl&%R--)WBc<upZhq5(yC$y{gW~(o3M?TssSD2uVDCI{hX+UXR)>@6<AM}5bSu2klb@O5m8i=;6wXghj9z_EOg<8l#VWbG9I&z9HtWAxvDn6iw^bS8GxrHmZ-b<7dYE+K+~At(BR5DD?gk@FzQfTT$43C5rWH1f&4P8lb$7yj0_8?f$Z!2PYPDcg{Ld8%kHtb8`|*bui0A{O{v1qh%U(p<ho~|7<IxL2C`^$YVuMJTPY9nk_h5;+0Xiap>oq!h%;}XeLrGy*tg$kV4I|=Jm~($!4=;d2imKiY<XYU+bP^2TqKogMdnjzvogjAG&ze_BhjJh)T<$<VCr2DHpYH<r_+>h$aL>I0<^D_mISZ>5r+IytY4ZrivgzR;8zq=`R1)-1Zn4ZYb$0<Ud09>Q63WfPtF8~5_wGD^mNkg%LVbGH8&Csnq&}=%_G9bqIc8WxJ^;S<#x20uvp#vX&F^bIPq_$GgEx>{OhO{FXn^}RPZc=U?cDqRCH@>q70A5PQzlB2_MO11N2Sn^k9n*T^-7e94t>bHe2_o7BU#ZSv3GKIWc@TF-k&TBGCiKMvcpKz09yy1mFX-MciyFAh&@=}P5y;LU2WG_E9XS0Deyav@0SSo#}x|R5Uuw5KgqEGXkzdfj--R{e}8ld{D9(POa?qgKnaDz$qBR7k$pr9_;C)jbTVLQe`~@pi*Hh~tR>SW5%bJK8LR^@QMZc8{{^uIy1moSd5K%(7>}3IGjgkmM<*k9uGE!(-EkE%0|fa345KN<rr$Bs#P9JR?}z%50ddL@H^L;kXZ+W#F-4mZ3=+OMhK^91y1i6sz})NHF`yO#tPio`nA6#e4LJv$Lsv3G4jTKgtFlW41KI8I!WP-mFja3d(x3q-Wuef8(aka4A4Jbe8yRT;H$1$d=Nxfhc}7&N`T}~#iyaeo$4%EAU@ao?m{fKRZYQ$ng`XVuQyO#nCrO!)07P1lV04@$F-j;eBs(8JQ40n6s2wPDU~3-<wT|oTXm@<E^B!^iz2jXSGwwT;#C*8k&!!|0*yp+SCkG*l94Dj~!L1QY-8a?Xc+Ppro)8_Yw}^KvDWDOAsAY*r$jBCN@^zAj1&ImFoiB^5L67wRulOsYEi^$3*>y9~-sVU1U5}ip(=jp+S!Pa&H>m!-`rBYhshhm$A~%RTMW@*X!)+Wkd(kpj<HAuanr^M8Yk@R4!$&a*nbRJcb!|LY>E}1jcY54-H25WFvC(vb&Qhbf3!_h8X=U`jK}ge>D;+4c_*<X}g`7MkZJxhg0s-9u#c^;6H&X8NDa*-$y(7@IE|Z%Y!}5`$sbh6Ab&U~rHj0jq<z3(U4(p7*j`oVAaH`&j+@M>|p^k}pNbZ!OF!cTJE%uk@7qp%H6!e{vzMI>63UJqcc%@r6^WJQ>l^u08%bo=`#Q8$CKXsMC+x_yg^X3rAWr$X;WS72o(Cpe!istNJEogOZ2sD3eUP-}M((qepxcxVJ^I&ab>uAy{?|F?7E?pxS=kJruSsXWiris~S`>{{*RBi}+-E*1og$`p!$JDEF9H@ZK7{>Q~wPC^1$6A3CXZRYqjL_q?Uv|e+k4jLfG!g#|7;dHNn9q>X<}q4LxLs5!`4mQzDHAOgq8s6E2VmJ`CmY?g(dx3pYc)8yr-J8a()uLJ9VCQ?bFU-e#Zp8fT;u^WXnibWY-B}6Deo9d1YqcutEW59MWZm-Jpd-tC@Df0^f<cMrNg;Z|NLHpH$l#tA&xBGeb+$4(Sj#yUGLF^2We~2WdSr_igydCJvIkGt^Zj8LxmMAY^=b6RtZu8LE^=ZzSW{Dh{U{9d(cN21TgGP`Z%WuMkv<Z?Jv(W#@%h^*iAl{1uN&9)>t%8GrK%@mvf73<l9okFUr$fbK=Y3B{3e&4Hxu5A}-_M-=(92>}=NPSQ?zUOATe+2c1wyP=S6Ffyg-i>^te;dV#;+_H>8zqj*IOGp;A3W9EP?qu*rm?j<cxW?jGbm$^^&SD9Ge{uP9BxX=?w!5^w|hJ6DSe6cs<wUIqZZ5&v_>>@h-D<~2PmCd<wViJjV86T0WJexM#8cJbY)|<zyILJ!tMVR>+X-_8pVisC?7WN_*9M7e0u359Y{ks2}7J=oq(1uf;Q&&@MeSrquI&3QIXaTIp58BGSG0aq^+LxFKg|IPhti%Z*Di`@z$*cz^8{@R&$<Wb=P^8c&&j}0-j&eYn$<a31J-qz9&=7;s7GuE^w+%^h5r{?`L+{AVSATS3G^ojSV7Cpu!6ZHAQ;k7AE24QjW-k3r53bM^uxQI9I^r`9sHHTl0cGG2pvk@iEWT1L6856UmJ}gXvs$OXgGylT@&n0HL7firco-44mu^l8O4{VtAqwVGhm%=p<bO+@ctQdHvi03y8u?K+b#tEr0gmP+i@^eVnR&bm1~dDu1lEc?rO0KjSrfmXia2)*K-HRSg#qZsp2iQ}uL{g-SmkO3CT+gBoVQWQC@-+mNI^sRUl%3W<Ia?o0VkX^%&wSORQ4(r)wYX}%b4OQ^6-I$ee+j-$b6pJzMQJWSUjTy2A0-A|NUlJ`VGQpQ8?04$urv>*RceP{sARbnr*OKnle#f*z?|DL(oq76&jBL$vy;L4hFvfT?umv3*`c_P$-KFB??r{Q89#+soRk4IFYW8lami}(xS)-TXvhc+dmwz0lr+Uod}kF0L={DE`q}{(rmAcyMp|=s7ttE$)4QiOV(zUn?-*mvLg5qjxwHsm(40~0*Hq@R#1DSk<uVvW<f+X$mG5YZKy^Q1xh|~uS8Y(3NddR!LtGx8^f??qejLwG=eI=WZr3VvYLF4QfG?XvVo*4)xNUSkmqppbN^^VFJcdY@s@(`xWayja^s-&7Rpn^je|-dQWrB%%Za4f!-wWT&<BursO03|v=9c?nV~Y)4flc@_bBp(z_CK6%)1L4n5Uuv8trc?bMKu`p=w0-;?MTOEA7OAW>7m@9M|YMdD3{8fxg&^u;YX6d=V)xo!XepYD%0dyI)ofnADB=R-#z%t$?+CN*s}4E(LL64ka5zfN8WZo^(~t52q9W=*XtWbs!Bpv|+HKV;8|%<<M{qbav+GC>~K>g8mb{lpwkAn*+RqD+JbD-~)sO-@$S{8*FkogGYPa1xq-of^VK`BY#JNJdOecTxjqOURVOg&aPFa)0<`s^{<b4b^bjx_vZv-O92f?a^_moCS)Q$#Oc4wp+B*zfr2jlNA?gf`X3@DjNY4VwU97_X;~v)j~Ddk@1d#g--x{WqVr!vtKIB=(L6}7Ga&tx`ilbzrP(<3J4Vfd@bLRW?9@9-^hJ>0aqt_G&}xh&9TQm1gUG1kx<#iacNw*qcdQ4@6m-*TVDlmHEU=};y9u}evPPtmth45P8|t7BOAQcAZ6?WU0o<siH9eX~4WiwVU^3<BG?R&AZ--&V<NCb8e=6~W3s8#hv$d)31!I&Wb%<w#eAWyv+e$1ZoYX1%5hS8w#KNs<nOR7B>4y(@0THjQ@zE)L>u-5V&3(7BnN}1T*IVIC?fb+w3%tX!F}1KWmA=oq(Rep8Mt{_C)}xe%-HWt{S9jFGERfmDouJ;68rK7Bv#>v8uYMeSqt`6>&Nem2X7u2wZj2roPKX)$a(~3}ByHDj=pExdNYye|s}62#C@xgt_(%HC&9m<@;%nm(+O9$9T0l*8AY1f0#GR|}iIj%1a~9u2sG+`hbou~ELGyqUL}EBRZ+51&If{d!cm^7Jbaho+iBomJ*<HsZy>ez;D8N_TN(v(HGFlvI(4H9XYq-g~lnn)uB<=(=@rZ%AT=q<<f=I1A@c{U^wEZ0FbvBI_-IBbF<qMxE%#t5?=d_jA1;}nBPlK>^mAykp<ac$->=M;l`X#wf&SLY%^@2|(&Vn%Zz6(0{eO6jca#;i~o0M~>{qluom(*o=&BaD@?rFA7Kg{%cT>+rfPz>oK*h+}E>zyusN?DG{=YdP^>kHU;vXo}^N1u4jkS8+c_Ow|<jm*=6D7tJW0Ib4OBZ;HYx?N1_f-aJL1yK|~=|40@7FyWI@KSZGZQiUD?<3jrCyLliYM_x2S8r$5hx8A>=3drIC=<IBhMw4@cqQf4$u%Ih;I(0!gx$jr5uYb=*=|!ViBwVI4<EZLcSm|I*v2}>ZtXXKAI7kE#d&1{d0lFf?;;X)DEE%2|2c>|_18^zW>{TLmnW1;=Q^Iv*p_l@D>;g}dn2iZKXrLe@)-LhCmEOhGnzAC{p%p>H1Yw})Kk)QA-FqIV2a%JBdhDr_cyP_zY}K(@->Q9J4xt?3}xdLi;_Bts0l`~2#CS(j8-LT*u<vSiCtJ1p^7oBI*V+XDT_r+EAh6xL||M<u`oVK91*#&Q`$l2ew~SwXivRyWO95|9YT6YD#w_Aq+X|HuOKB<1d`wkbdCC5+qR6NjRT<-7)d~T&8W@`Jp6)YOg@t4*;g&Q6Uq9GD-fHb^nL552ZcNvJVKtn@^uaq0RqdToy~Tn3k|#WQ<MgHvDue=G_aGA{tQKiI@52{@syf5<O%Dt)~J<|h@>=XuAiseQL4L?tg;E|hBgYB9&~#UKV=Q#(*60^$UJ&KrBOq`;mFml)ZlIdu9nHK&xn<=8h3tQkH!rpR*k!ddoNFU>HzU}0euBtcy25|SrvN$m$BN?(T0VO<P1&)nzCRhM#7aAta1X#t6rO_#5>KN+VVjbMeJskFf0~XR{~IgvMEaDNc?u1wROQXCf7Y~JRRrki_1_F5Z_0dQ4_UQQ9Iy+wp5hY;xmr7vEiPst>qAgbV=4=KC)?@A)SyvS@c_EdpbBTLAKZYGV=jop#C%^#X8a_nxz=SLN;#X6u{60*P(JE;6RnRYO3KxY^O&OonAYKGPMF;p2dd%{j-yxi&2%zv-4#)@T>z9PV>P@oKjK1X8Qmbm`&TCwRx0bHaaR5B!BJ?X*vh4c=5Te3c=BUF}cUH4u9lRMYd02O?@~bm7_C}``sFw3`lE2t&Sgqt6ReTc0Dr2a-G~oZS<K4z4%t*wjPWmbpO2<60rmQs7VfU+rKI-K7*hRq$@a5eQWO5`(z_%6gnenJ3y7blRuM*$WnjkF>LuDmA^a#ZLp_Xpg}MG-((Xh)+wilAGsSI2SL5`0W1tLvkQ4C@v43_#X5}6{?#r7F=mix!yAx2vtP>X`T=n)@X|8Rz|o<q;WmB>LHG=p-)hX+f);we45fStW=54-rDd#87+(h)Tu=Jvex5Te5jZ<^WpTNg>BfrE9$jt!IMn%Q&x2;(GYZZcHj7uWM=0lZhff6mqfUFZ!$%9xS5_XupH%O7!N5PDd9P>LdhkARm&lXuc2m3}R*mppoRC@g`b24n9NC@~hv#O-SZLFeWoD(ve^KpWMl|7BfA4+ssWT{|_<*b$EKP}7mv&IxIF3>>;dXum$ITfN)NGum!D|(6NiOO7hE4AM9w0e9Ib8=bZgo%d?enG6Tq$!6K`yt(xX0kzD=CqC;~|H@+@AxJ(-H?>Tpv<Nk)_?{yd{AhTwbx!3~i?%QkawPLEVHoqPf|(`xpXbv0i#22jk~oU}1!dAshrk61OC6skv3Zo+s0;s_+K93JMAFnT_;5KqwU7HhT0g5d{IVzvdo*X&_}9qVn#9ZaPK{gqZY5oMZ=flR|(scyZh(-{^y)?){B`We8WMVYt@}i0A<+a=1>r=uK?^2cI~uF+6!?))PtQ^qYau%Ob3_2R6~};dwFK_vYRm($x)|LzNf*EX=p~L1iVV23^FD0l5c4_LJpokH|E7LTtl7*BO&k8_MuDQ%SXO=R@B<Z5X0Pg)F7Fb2Wf$tDuMA66cAzx4c%sW5w-`>IA+O!(1-juM!)!eqzu_aL$da(ndLl3^DU%bR`c#4If;JHrsK?vy|tgh$Ko^bCIbmlRoSTvP^It?1TrM&u-hxmjJ1FuB7><4+nSw6=>76RTei#?%{B`y(RyhaaMJOL`i9PDj)aVlYHTauUsQ^IIcIvx9(pKd^=CKC7yP}*%!e)M9z?l7V%M?pW_(eCtK`gg_x00UTXgS|0F%S-==eP4X=iD<W`5P7mQf};~2vdJq6kS3Uf$yso`YBsqwoqzwMiFyC@8-lBd4$hJtenn)I7tY%o)gbb4G{LEEqc4LbSS*z<6@0p77mQ&A_)27Z0b*Ty%RARVKs#8pI=0JbR@>)RLEGI6f}2fxGx5Dz2}R|y)?iU=0ko(JypDFOG}4i<r&6{4li89Bz$grY-Ip{T<WpF%u>2Jx<gRYOC|sHn?#eW$kO2|npMyy=M=ev@F8T~jE4Q?Ik&Ci!0|tLCbpOh)Alc_KV1Z~@sm?T0=-mJ$2nwSEfOS$RM`+Bvp?y#A5srmxa);YTfrb5EkoRj^2gAuv|gY%EUrtK)fP$ur&4!JY)$v8}J_ld%b}YD6<@2zwv`FpcG&&QMp6b)mA9_5|_8Oqr%+h3Fs_RGxKR=b_qouMMOK3-~wUwo-ZqCWF|Z$dLA(Tw)gDBGr|!^CRHahbKj~6uJxn#abDV$?@3=Pn!s9Id~2EwT3kt63%A-Y1h*@l)Cr`W6|9|lM9U5h|rQqV%CMWNwBKNRpqtUZ84KmOqc|GabVOKY8Ptoy?Ck6mt<6w762v4;uv2u+_W<e$Yp!GhohNaE+c}kn~)6d8FnNdP!sUlY5R4P+DYlO>muOwX&K4|w_~RC>^+frQA}|6NzlU^+B6TK>g|p*XdNJFWa=nj*RD&1-*cH7l<!R2a}xQK*jUhkacl%8dv+7QOO>w8^?tczY8b2FcDFp)JtM=aGZb~%0NSxu^wYe>u^lBqi#n#E<5_hhN0p5f8)6MYZm>iz;K_DB>&pX?q~Z`#yGiZ<YR!TBnrkz+N$ccOb?aF91#vMLz%i}#eRqa%jrniTKn0%H!<hC5z4}M2mjCZDS#BWNFL|XHn*s(l)19(0k5UR?i|&3;4PKVr;UMFe-bFAHsonu#uCzO_CID)&5D0q}XoTb!x7ytr|A`&ELl6KTR@pCjut&figVbjY<^>2ggR*#4403j+2$q-6!Vn;`y$5fQGXcHr(B-w8YL~O(6fmg*aPOr1(|XP`;X90D%?N<#ScLT#=WhnUe?*lxb#9iR0wvoUv<8fKC}Q8fGREIsML>dRUs|orVzCH$vBp3ht1B=K%j;<HurG(N>wGM3MH1h7Cm|z~TSH4rV<ce2yy-jOOaRlOgHj@&W>coWOXuA6!>vPX!ag&j_HzwJ{nV3^Vt@PhGwS3DQ*0xS8J0GJ^Z*|;KLfCO|IuipPp_f=bq%6#A3=mlEMQDgF%8{lvG&n?kz`JFzW(*wJBP0#;8YDMt6@kvmv!YE?f*Ut94c4<Yvq6`5qU2YkL|t|k#y})r=MQq8p(WU{-Knu;us~o^&40L2x2vYtoi`JW@Wtqt%lHbV9+2yC&$O1HC7bB5~dU!m4xmY9(ni3=oG}vU+g?f-={^9myB!F;V6|Z&_L5|5M<dX;`ubWc}<ol#*rr`*LB1k%`Vzqd7Hh5@wsO1j2aY;s5Pq?dLa0)&wsKH52&-jJ7vd{#;rCCrAYI#Gzzo<oh8ybaF|u^aav%PKx~?Ti^Xl@8xLW%6)TO@r5A!gCuPdRkU@TK`J!mLC_v#%6XrKzAlb32wPJW>dyQq-4h#0Jlu{7LS{X%n&#Ah3MLvdVA(y{R8p*3*cc_k*RGq8Z<E&P!F^tk0dozWguuKSf!j3=>IpCSPsgt|_#Zl){_SX!H=S>&wu1f};yHZT<Q+T!(ZZUgxz-$G6h9adF7!Wnw<k`h}uCp+W57gk8rtC?4al$T9lOfYX46y9>WCKrr3>2`4^+-?#G%t+=#c`@a1l+%wh^-zJM$F;L**Tg0S%`<O`FQr)Ak@1K$2RSY2jxytgIVZuP7RmS4;Xah4{NuV>xC5URdvsf)??{=UOU@RHqVpmT3C-9E-8!y_c4ty2?))+A%DK%)^I2NY1WfA9)`A1k;Ls%I)KMNu~3S+n}kgId|;GBlY((*`l>-uKCl<1Z^=P9DTT_5vQ7g6fqliy$D8|kzK~&NYw>8uf}5y?pnrzxCBUDX!bg?Rn<NY7r##6xGIks!55pJ)F(Tt7R|F7Ma{<iqOlp(HS~Cit%Irc8#b@=>)NYqh(SwBCd-4^4WdEMAB@_H=or6CNu%D@8AgF8nT2XK<^dk*|5c(cYDOxECZY5<cAG>67#$n5xSXzWM+{%LburQdoGw4x$vX;4PF=Mr02QJwa-H9H9DWiG@PDT~axOE`@A`g9aNA5A}brT7UKRs^z%5BJ`96D5W6Uv0OuaHc@$*6aSv5>x49XNb=1XEGB>bhU|7dMG|z>CUmUwN-PKVC(nFRoT3_IL|9fn_lGZE7CX{);Nfv@Cpt4wrCf3&!6&tZeon=v?AYQ9$gVB9)*$X}TNT!6aue{q|P^f0<xm@`t1L!bo}Sd+1O)NJ*dWCFY>ru%lHYgP#oPh=QXq-`=38<$z?Rrz0WfQ&{W@6P9=4MrhpK>8tZ4u*dc>^A3V-!4Yy;k$iC4rM$9(OJTy=f626Kx1l7$8)y~|TL6=4H_8lh+YH`@HD(^<yev^+7sP<mAO60;l%)<m-1k~BEL;2-$4vbol$2NBzosoC63>gZI>}5dg`W{&Ij%0ryXGH)h(H|to+!n30^&?7D3fmg39wvSZrAzHqpD{web%v69=D#{Q$$-FJTWMi(((;u9>XyuPni?i@fCX5j{6v<oG=oky>X!|=frfLNP)Hy7P62%BHePZTJEmz$}0BCsc$ozip>fa+_n0^a0AWJf8j5KPaUGMv#h2^R<LoziO=jX6sPJp^<RUR&%QvVaKMf?3W9BI`R!*@Z0%1*n56p2m2>=pgugE;=CzzrANrP6M5l_R@+dWDI$1^~(TA<_0ewhU2#UR=O!P4~!NA7}XFiK^n~4{rRH#&7<S~9~&!+~BUP_!FxORE&euA+)c7zx3JW%`!1#$un1B-w<=H56YiEuxU1BY!3X1*ix>iuiY(A19*eIQ-GcU|&Xt?hnX*=shyBkyw)G(vp3R3$4>c|W>XQ@vMZU>$BF(7GePli#|0?@FQvs-%=-J@_|zLq)~?({>OW25mz!xFkR@1Av^y=9Nc;7V`j%9S^ABZ}g5ci_$xJ!~k%WFdb_!ul-;vHPkA#5?em3>A9&iv(zVF0<MtBrIiEe9590QOlRGi{xo5q<nGrZwVH(!1$4HCQPh9IWUt#5Uv=7=FTw{h9hK6l5%G6R+cD$0zg?hxuyT&`1i$#~V1Ty>fl|OX=L(_xYzj3*wm~@e93@QP^}kCdmk{5@eTw)LTbNJF*IZg8S0BA><GC<`h_=6pEKs9s!Vf~yteX*0USwD7_5e#0`qa=?zr|Sxbse+p!*q{Afs_YDevbZj|8kMvB~OjN7i4;(CWU!48}0h(;R;>Jf?S;68T7($=J<XGPw_^qBFd5-nP`hwpeJ(|41<0^WlDiMZJ$tJzSdXD1rn$ofi<wbJs!~iBRH=a(wX=yNW2&BBk~FHhx31ojNWTZ2T`|0+eekW7Cdw6;XM{05!@O~Ng6GSua7IQm!PmLz}A~*9PT=7zGhs6s<?_|p-DuvS+uiP_Frcg<ts7h*t5_c*$BSycQ_dLjG@V}>y9)ht0@H(e2y)JK=GR=aMlAFGjH%CY4@3D7-QGBZo3hKV%oo$i6$QA{&l$^0hU0^9$k{)*Ic^t^)rm0<2HGvr~|~8tU3XAhpBoV2&~yJFD?Wi8UoZVB_E&Ce_?+D99~)>uA!fcnPM%J)BIz8^j=qnKAM!5ydFUfaTLg!$L%9q9x1`d9hAzB4km_O8tysnz_xmM)1P7fY(Wj&%N(R^Bn-T$^^?#r`UdeD`hur?i}|N)sVu`a@|gisQu6p{T|=XToNQ7mVcR-7ExUd1D{9{65#FHL_vjvtS^o_>JnF545?zu1X-IfQ5n{TjX+e$GQ&%rco7RR!%b_7L0AezprS-b~+d&M5`yyrroKP86BAkM(cI>enmD+5QolR{S70f11qnL#nk%b7sLo98q3M+^xJK6+}UKz5EVrt$}6~-7FkyrvpL%+mPXqSrLMxF76DlTz<f8J~X?IEA>ogr3mxH^?*C8;A3cuMjbb&y5r3jSzq0f;uCOK;+MIYZ(g^_bEi_M5hP^nx%${+QV#VH-{%5I<l<FL6BCbe-q!p}m``8V05<kn$an>@VEhO+{@5gZ!v#S1u(Sdr4@jIl6J0LhK;BOl(X{Zc}c0rv|r7HZ9d)npH)Etz3Hw-gn%O+bA&GM4??OE9sf9%R+ELPDMCpU0uAc4nbz*3-qs>M4dL(=t+i7{u|lrdoDuKRtQ`O<+c?HJuh4k>w3dS33n`FbxM_XhJ>4;r-j%Qhee_Q*!pCSd8pv|0EGXQ3c!Ee1{u~yM;RBINH$0E^J1z=1B8#Y)!Hsya;=tRhUovzDx&DYEw4c&1Nv8CDJTf$_ZHYxKzE2WIH7C*Xf0(?ux8v@p^okgyhNg0Lm>=zBwIPN^%GmPPU`0<aqqfsLWTcYmPT9^N6WR2^sg(Cx2xTp6&w1C<AU|;J&lpgpD~TP*@P$8;|ouhPNFo95sD1Y1#1@0P{-4*&VQf!OZ2$zd<i}6OAy6Pft#1WiLS!pSXCFYP$Rr`W~{yCUJ?SMV^DwX(leECXRm<*!&aOv!Hy{}+l62<)JC3?K_4K%OKh${;<N%QhZS$oVCHG789sDdf@)?en4u9HD6mVF9y`b#inGqCgp^)w8bD9GaChjK5a}+}h)~eI+@1R7PAOt!lXuhN_!k3#qeBa)QOrJG8JZ-A=SmmIw<(VWAAd45Zq<&Z=ia^tv(Uw@Z{@gEkNWF~@eOk;KkULoyg@^6EiJx7KxVrfB4E=la^qtgTieUC=9z8kaPqbFigJ!5Buu-RMH{_K{NmO@`JJ~e48Yw@57L9{`XGd8=e`+GV+tGs?PdQSA_nBx06M&!79bE=vK*BP8y()L#95S}uV0Z;rj%qVeS0220sx?Za{-Y7Q~^%`6!BWkhBuk|r5jyJ_R4F5Yk+}<&8fkKkCe56I}~YA$aieaj!N`K%j}F#DDknq(_B;%E#@KB(2;$Nj`V(!P>m-_{(GxKnZzfv>Oz*jxQVGq*}Y3-Y>6%zQvEb0p;_u&)1JtXUAQ6>!@{+;he&5qdCU_sHYc&z6hmQNP&lE4)grEGM<4Q;$8UFCW}31^OMU-dr<TN1`*FTni}}EY4uvRaKr_h@oy^Jj_H~$vrwP8kpuBrabc+=yDoJMUagAQcij=A`yl7~cK7%xr&_qm@K8y5aTr-zWO?*N0P({a7vy3*8ah74@N{MBP9^ndBIio6C4{fl3CG+_X4H@)Q^^2IHCAd(M(_uzx@t&$Wc0i{7*2LrG8HQGPWPuQmWJ+|{aN7>`ZjHzg2XK%AeFYWj7c<BKnd^cRT4sn6-~j=i00|_3fCLI)fB*smNN|7z2M{P=fCv=8uz&!E0|o#gLkI{|XTS=BfC?P|&=gWQjNk$bBp4t9E8rad!W<?rApi<81cPA}l9E5|GcUhZrc$W0a_AK}kk`zT_^!n1WN6r)=0*sS#l>+svxya=bgj*|pUj~?jtxz1NU{c`pm|I(a+Ln;a`{ALeWjI6O?~Jad$t@$s<>wAWhJl4fkwz!gJ(z&4IgjBGsCVvQZ*Ex<VefAZq0x1RU-#?k}D=+BqrgJH}Egz;TfC6nmW^|rzn}0%o3jQXgaG!A=EHyN|janMv@uLskQQz>rf0-QzBT8Hshj|hmoXFE3c}o5Mf<BmbG<E_$HTwK?kG#D3?zAEbk7f=#*D8Tt%Dq!Kl%wMxF7*ASH6ViduCU$%7}ss(4uB0}MEw&CE!<@L`4zqH_5(Z@SH4-9sj>S5$>Rc0a^vgK9{ErYr{~X0d~GtXIDGtY7UWs_w<jq>Puhnp0S6HR|L+hlU0oD9d@G3{ni2RJDwJ=kzZjQcbj##TB9}WOa<!qR^?F&#W%Q5}72V=Y)qrt*ZBRT5z>$7}aad#Q34zEpnx3{*vvRhGxnWawH}$l?zWnpYLQ84Rn>t!|+Q))z&^VkMa_a5V1=7V53AVT|<!>`Po`R#%w4ZWk*~|&Plv5x$Xz!fI)~t_GqKTJ%_&tyDX6;Vr=&+n#EI1@tGKL+<NB@its?yx<a^e90Mn;SSw1eDan!21ZB>cY2iSxB$D}Mku$S;-sID=kI;kkpU59%)k#r}h>2Drz9IC?DQ|^%Xp7Pnl*+J`X=9X3s~igXY%SL>Z<*ARM{F^TEoI>z?94=nL8|p+>hrXU>)5MV%y!4#DK^kUK2feGdZ}10<!a8To}rY9NQ%S_5^I7y2a-i!Q8#4}E~IMy$)uoFzu)AKD)pe!9cku67s}Xj%HxD2)zf6pRNWG3bf)xbdq-wdt|_D;;cJQ@VLLmA)6cs4FF``DmtAC;3^9w-{>pe6T!|m-hIywxRMX73WfSc>70X1cdT6Iibx3O86ic<t9&{MjI~iIeYE;T4SxUO|?eF0^H00@)3DG}qDe7st_&(VY#>hk(T$ve1(W&vbIPZ#5x9pMi<47Cg6G?LQukuY_O5{T#%HZxr!&8RWm_!=6Bc+=8#(cXq*4{FAyn@P^J9S;?2cb&I%o28Y%Jd|&j^*fm>9&0`2MQ-M<0PVOo5>m`BNDeJliC*dmvpU}WFh)8IdNoZI;mn&xRk9ygigDqRIuazZ$U2;g_{|^r3F2jTZx!5^I+vvCN5u{s`4@<d;T-#(S|rwswu7WipZOgv3sc$ZLUFxGgAD_j1VUbPs=z<-4xrtPDD9fHOuvUCh^)Hn&}%xhBQL+Iwa~_iVmzKj;w3E0YkI_3>b$B;?O*j<BZ6VJ?@DJu+ajz=@(r|gak`*t@jf10l5JxPEF^(8-|Hfena4DJE@0Ry5MFcvrYAVyi1bRL33XD<+Z}r_6OC%J$v18q|9`bmzv^hX2{x-7R+c}&11L2iyHP6ySjCQyXeEMfGDc5dlipxb&1wsfxJl(q~|FR4h6i3+ntxS^p5tgK#jF@V+YV*Lf1ukhkpX9M`Q$GDUH1f_GdLNm?yLkgT?#=SV9uY{9h+nB1Dnm2%Z{&sI)LBge&<Nf-0$-32F{PU^#w^Auv;XS&)XrtA)D(vXon_RY-*WNR`u|_6Qbqq6@w_VY^w1C}kp~u2le%?{S6}sWNQH4M(bdW#+xy<VE^|?Iq3f{=?dssKE}AGZ|^JsHpId4bbqD;M16+jfvInaI@n7UauO_Fdm4eT5%&(CDCzP^m39ZChGL6BZ{ou7~jy$X8*k1o2B8JHb01>x9g(c!D)z1eroiKCdqq;T=&;2@ngk{cKzrD?1GGx#d5yxd_9T0gIo~X=W)f6N$elCsd7`84$9s}VyqNiy(=0A?+OP8q))e$fr;c3n$bLQ5~>5TG?5lf8eB8nXc8JMGGX1>BDi4UN2O8uS0vT$$sk8lO-M6yua+B-AIbxZi<S{4K3wn%M;0*JAW3)J(!NjiA@1;*oc|w9rC-Ft8iRiKdAfg00Qo9+D#2a3f+uOyt}vmh`18Y?%2%JJ26do{zBi$!z`<1h;vfzjP1LH$t~x^^u6$HHh^|CSP)U7RW2Yj}g$j?2X;Ug8ZM2%ta}=zBRX!TL5=>PQHk1kSm}jH7BjWzH0o-83xfXAJk2a!f>P0Q%s_Sm<EEr&Bl442^0H9I+v59=<F_ev#Ramu?YvT03L|Z_l4pI@~i*^5Ybn+xmnskXj5O<W6bwr|(`!}jtEJ|Mqr7X#bNh2^@m0v`A>1t@7`pl_Or#m_j_(yP35u@suYmur#ePs#>GEOl0*#Sfqb)oMUbnaz_o}^^0{2@sCWAlGfP@=lyQ115}nZIBi`sCvMc4_q}qY7g7tPfpsI~!DCQ@zZ*kj&xIWQn@JLFpNBZWYz~`A81#g?4lj+6L-TJuZ57Sd@?*^k-R((lXedQ-5nqySn>0e~$D$vmMjHqr{3XD38C4gf36}Pv58>l&h*DMGia97vl)htA_Nc4xo<Cnvqh60JRLY!cYS!9tFrtLJ0stqjqwEbyDOIw?)}id=gp<eg?pSPAUbqsCzC48_KJT+QplQou)}zXpV~h{7XN*Dm4pNK;yqRE$M@Xk}^Ednn8g4Tf+y9IFBhj6vt%Ca`QJj__mVrx*L#$H?4SmlO>5xa`d}tnweN;z37M`p@b!jPByMoQQOU?glOkshSoSsvp+g$Z!Ws6iq`rBGTk?vAV*0GycdVS<@d%Yl|=qr?&~qsGX?@!^DWE(xd2P#zp8ySoc1>lya7zo(TT*X{-rKxbMDM`GDUt&3lGyxo?y*Zr#dTWlt2=-G7(|6Iz~q&u9a@Ij+ULr<o$-?IAzS|)4oK-st?MjH^4@O9#(c6{l5kfNN-iI2UdjDwqkF)06G*K+gWlB2xoSgWdFZIQTYeS3`?D~lT3_gj>=5@S3cL?$mZE637ZCkBTt5J*eOa0;V~zaPdT53s8uCqcX4&#NuZ4w92T_FV59v%4`8WR6eW1Tpn5ZqKnhB=s2{QeTpvt`PyapQ9w~4D_9X^oQXZpBSMqtYQQ(58gRgpWtxUj_;7H{*^Hb<n<KJ_K(Xxr+jL1POZr?NnMme$6OtU2|F(uegMQXN`np(bjl@O}*0$ge?5vNa!mc<9J38YZ2Ki8dDlH-TP{<H&TfN@CySW@)PaAESJmErLhwL{Wt9JnR3Sm1IY{>&i)AM(@W$);^K6wefJ<v4gtvj_S%Dm&{qeH#mm7`>-n31u)<Xa;1*B(y^<9Y7@{i29Ir$w2+&+DZ_NB0D$3dwBiV27ynA-XzPTj8B5fOW5$Ixa!tGudhKtR-vb+|EK?}bkEwmzY}clNKW|2xbLgfhSl2u$`5V6!Q^@~iG3jGHJMDp?@#5?$Nv;<x;y|nbNVUxX#nnDO}CwaPB2ZhHXQ&%GVPCIi|T=+Jooqk5~oik!s|Sjx#Hm;s8OLgGVs6<b=6}L{dxLiV1fK=%wuS{n+7~wA+mwI)`Ol75LoLkV(fO5!O<=t68VEfByUJZYtsuf04Liw;5DUW5xPX|1yUdxw1c}80MP;5C=`)WdY%I&6<;aU^TG^7!vT<q_%llyW4T=Ykuar`gxnS?ncqD{VIfktrgR0dl4H{~_`A&kkXbP@y^-=>lQY_|l4dZ)fJehmC6wk!HumZ3MjbUE1!`l{A37k+i<cjlrlBv;hn-`hZ|t+9*j|nNp8hnf9sM5JAhrulDUS`l+A{xUOcf_!0NC9_;EjAw6p}MxuCHXzFBkY7&GW*&YTtBNvH%Co$qHs?9tW4S08FJ#Qv^2r^F;Dd1LZ^+MEHt4{YbYx{`@2}0qb!sncU<D{bL2HBn>tC)f%2>74|nA7U(k35_kW~Gx>K645Ew*d47+xSaS`=X7gNtNaKn5OPL5{zQ5U6n4)nYzZ9B8V|@ybSYnGoWrVN#XHg=NA!I0|m-IyD<fDw|&nO+Fy=$@E2XBeGG4WqD%NCCIPPZbQ`Cx_c>5MPAciXl;SeJ6z8@tLTk>DR4L40GyD|5|w38b*=m%i+9_cpdGjaiIZ>I-v=_Ov!Xir%+8MBrK}zhh_6Y+h#nnyUwk7Dd_Sc;BM8?|}MiUL&g-TnAJ-2GXq^?&T8t5X#@VxqsSD8TN#n?lO|vC=RqS@4-;KxA6rxr)bdiim$NIE-6aB$~PJSn~YYH^$11BM)jvRqGwbk8R)OyYZr;qM$862cDe<FgdRaauboP@)u<bJ$E3`bM5MewrC$As8{qyQSr=MOuz$p4uQ*VCIcgC_gT4kgWqTD3+k5T2XSdMEp+W<ue7C-4Udd;iPU5XjN5l8EWmYAjT2#rvQZ3Vwt^+re)q6p|;Sc>XBo+3K;$u0qK;DTnvc<9mV1<8YHy)p0B~S3`3~fvBWwTyi0M;`BSb70`-^sn3f}0cZ-a17)Iea^r(F2h6$T)toM#bJLX!1}7;*6Wb%(%tjGs*;XkC~_1GP!73R(xSQwVInUZ5BiF^Vb*PDBI#dRYoP>D(8BhMYNOJCazufHYE4qkcz{%tYd`N6#9l!nmi$hzx1WO6<SHt9@8sdF>%zMGf5QFCzVmEfH(B)?<vHSU-#YFT$(;nBd~8tA|JID!eZ6YBU58!qK+%5y}h<<6X|PiaT<XFkxC{d5nt^aoWNMe+cx}r3zCt!$NmheS*;lf?jW4@6Um|=FXmVw{w<}jU98K_S(XZ~)vEC-N8De}LJ=_GEX4-a-;BSIXwf`5QOA`=Kfe2cn>;CM%Ui*%%=SFn%+EqEv^TAWK=xd6c^-ec%2N64ZUK?ewe841-cEUhHHtC-uYB7(b@(Wky3#VhDOR0FgG94ZqiX)3;-riGzFqnP&sGld&KIH(ESiNVENyO*3Tk-xCS|#9t5HQtEC(*;I~e9aI|zaQ7|U{kmP_feR@9t=BSDyeo{;Cs$L{D(lDwKM{%P|RUF%ex41+kH&+#IcQ#r>szDs50%0neMuak!bDljCNHWB^ki^y;g1O2Nn{Jz0uF`|QBX>ZkPEhZ>m5v2eZG*3loZ5T0t6spXL>e~3y*<IP0<5LSX%mVGh4D7g;*))}9jYMg%I6tU>aD<7$Xn5GcZq<8=6MsP~*KV++RsZGUVx#9Y+PQ!+0cQKzMc+CyxZbW_EY^@QO>!>&Yb3yYvFQ*s!V_9wgd)AWGqkIeJBE(w{QgSREtF(#s$c|~80S&g2CJq{)(f;b7eyHNJVJ9Qv-mx00j6?xerCk1;|$Us6BpzDI*p2Vv{?8sk5^4|s?Zd(+h9Bj`iRNT$3(=vGY<lS2Q|xRee4gBcVjp;uUVf%PV>mS@9-0c2*~fsk#^d%^ZGNn>G`~Sp`|!(Z_gpHaYC(0nCJni=aF!%zx*D+1&?43$O1k9_R3~a;+XS7Qrg6;9l)qq3lW5Vz~nOR()=^)^IquJ0jUi6_vp!gDBTm01fNWpWC)=F_4kRm=1pa!zkE-8_bGxtqfEB8ae9f;pE9Fpmj6uwZ!SX34}AyWufn9n_~Lg$<*`(59ks(lJi278-?tP_O8uE_x`SQuK|;*ACG$v%1hZ2ebp)%{&BkY@{uqBmos7GR-HCqX7{Owka9i%<48H%o>c6U<6zo8uKxRM>HgHa_!}P~Irl*@f%%Ex<RkG!5@|RU{PrHJ;EFpk~jui7svD){%HTX?Y2^b%@1SxlPN`Bk={s4eq)f9TLvZHp;0$cyG9&}q4zSDq!j2wbs;sKOJyD)^e&2=E6m!^|QNxa)kdrzoV+ZN~GZi(a!Eq+f?tNe6ZREkjH?@5+ntH`0QRY^9%0-A4aR>ZECy{<BVg%m%^rpk&GN9nakhH=crdp2l6ZgtVGlnF-%3y=)-)dFnwTI)$%S)lOtU+zISJ|@7LZn(Hdaq&j-odjwBccxnu20$F8K63H;wp8_+PouZaC9o5^`@c#J&Ahp}G6QytO0x|nUa}!L4U(EN3L6OXEf7LFbt@p$rYH3GY@%>vA8Vp;pxvqBUY6-Tou>;zOkd}IvEJMX+EXcaT33k#S$$wIYJtmF6`1|AB4}89azr)T+xdvA(CR>xDkhkPcgjV8W6a9v$E_BBRyCuZbnHOw|5LY<8hC9p1(2>bNy61G5h2q7RSD#^FPdVZ(166RoG$MTq{or)KF|<G2BV*)R9J^jCd#2PuC;bbl%PH&XhKox7KJUnL8}%%QKIAK<CQn1VRvt0ZRZu(imz$zB?1$xP_Gea2bK82IHS~}Epmk>kgRGe<>$2{R5ry@ZO>Vc%7;@8MtT4+P#-iGC%LxRqZ+UPPddW?DQyy;eWMk6c!LPfTI-bFMtc#!zK%zm;C}i-d{*8LpAo8G?S_}xQ*;6jK<k+NVwuVSzB;E}-QKFxGb9c@wvgSGXOO6>-L$=_@U690cu{#cZU9ZoKg7yqhmvJl9d}M~OVQgUpBllKzRt;xjj-xk3DJma!h1~&7bt@9qZKrVB0hO>ZP-xfjd%OCabFVE3fH~xa1)gMm<w+5RCMJ7<UYC<alsMPv|^*Sc+FC->=~M`lvci^6<iiI6>F@~S3vL@UhP}?`iOJhQB3E$koICq40DOOqNM6n)Q|+T@ZhmnFvcb)sIuOFusDGhr<b!uT*f)gQr6D>48WJ8g{&lZfK}-TZfg|z`^qtvrcny-zJ1U|7cZw(%D(@X1L1B2Sk#<Gmaf0cR+YVjN)qh@vpLYm*+hEXpg~k+uv$TgXU!R_>?4Dl&OH*iJo|m;892+L&!tkZ#w@}r<BqhkwGAwg>y>jjLOPZANLzcWqk*jOrz04EYV+9tW?tUGg&o=p^p+T~5TNe!^(u&7<`4($^OGR$>?)49Q=%Ho_YGo!dDYemm*B4jS1HH{MvQLS{d=c~{@HugkU&KV2&Jczqm_sRUz|#6Q~0d5fn53|o%zG9ZAqpN`jX+`kjvWIOPU1swGBU-gdT01yEMhP8`QSsD=1+@J5~3N8MFIg5rX<D_@QwpD90thund<FFP%~Ne9v?%x|y4Z4^P7kWW?LFyB%1y`MN&j(WD*QIsE{Bw_WK{Ja0l6!GC`&@J7ewogUd=S}`{uoX>fv^U}>UQs?qctF@xz<QM0IAj?Paok1t(>r#>Y0%eDOiSW%?HY!gOE8_K!Gc&a`e09RNBSs;bZ9>c-PH?0nmfBhI-20%rEuwLq3YKXuIbM%&4t7fIeJZ?I&2BA{c(yk4Gbr+D(f6q!GuCAkm~Su^DtmV&zI8gEr}|)bJS{eVP92p`dMblxW~JUde(<ZP^#3A!sE@S7(;YV_wH&f;+$nNvi>Y)xYNt5rjy<gophpc28jlMh|4}*RlWU#>ufL?wb=-)}-_ngs1*ceDXYpDC67SR@N)n2mx)BkqoMSGZ(1YdW0AC3q<_}2WudM$rZ<Y`dwW{_NIQ0{zPr#2Y)CNJ?u=GYm{^^(9pQzIo^9h4^)|N!WyB{VP=P3Q6p5WrwPgm2b)IHy?W2cBpk4~aGOau{UW0X+%V8>lQx#j?+24G8->i(dKtB#FR>|&DW@yXfkZl=$e^xUsGLmA0J<Pi;)g-^xOwBDbuB5rkq?OCk=1%OSqCL4y*k%(tDSs}eL)zRPb3Z_^oKMe7#rI+6IM_j*6`_p)XLbu7NC=M+?cLVfqR4!Wq5-zA@TDF)O*Y7k)XTd^e)qDqJV2@!bago<Wsi+`#1qOIGBzf^6#-p)fK-%dW#1nBdJGNlRE&LUpc-5%NT+Ce%qhuJ0tFl^q;>0(PTPb49qTnP&?8<N-l}AGt))t29l(Iif$+WpEei$(K4U7K=;3a6kh_3HKl+^*$)xijumMfwt*4H*PqAv^du4|F0L7|nLz!X6-#AyDT&<^NRw#*D^6eyV5Pa~OSvMc2jssQDYvm``Lu7nxU&<p+JkZps$emXX1h~oo$d@FOr)gvA9Zv5XVlDq?3IoEp#7*78DIEp$D=ZaMh>}7*W&<dnvk^y>PrrwOFW#dYtKWiTJ(3SlfU5d>pUh4)W(+yqV1H{bW-5x<wNE|@|pQ-pn9W8F-=aWDsBUQ`e%!6ECf6y$DG+!~m%(>&y`Cx8Jl4MIF!tP1(vM%eT8Kkeps#$*t`KXM@o_SXuZ|x{Iz|o#5wvhJ)0jag|b+Ijg@bOKPH)$deA$L{$$U0%szboAlrDCUC#9^)v%b%5T)-+*S2%tkyX|qo@)|Kg!U(!Xe1%}dOert>lpK;NVTG7U~^aC*#zeqro%P|#Z=sK4QF1H5p_VbPVdf#kRP_+LZ=eMTGtk8+Vb6KLmQ({j_?O4jmZAjN5Jd=P-|7=@-Ai^jG5rr8%L}B!(u8Di=d46SU!yd#;%^gI5n>7Yhd(~!Gi6Y6bS`&9Z`4b;2lE(mw!c<ATy4olt5s2>m8+okB0(^l0`+Lj{+yL4D+W@7HM5~f;JyCERBf>_}&8c-x{aU|x_vCNNEstc1Dn2D)+Bm|^NcNyVPS+}=WGZv%I7FVbX4@^oUnYvHZF{lr93c~&Vq|cGW##%}{JLds-=rC-6-6SN&LZNZE2>lxNu;PNSJ*Krk-I)qRG*E=J#E)$6&0G96i1;K#}vpV?L`^ZZ-)H2MP#~sT2PHd+h&UM$R-JAjzSV*mQ0n$YGCYdt1pRO&&DGjzH7&x7P8bKKaQttpoQ!XZKe>H+RFSzB&C}~;gzRzlPX?3Rasa@T7&S#utN5*j(N~%l>4#HbevGgX3(^H>HO*vwd?xKF<-HaL{y!4Myl*lXNnC!-Q=%RP5ESdq&V`x(G)j!MaY?+wasRS6z9I`O7l5E(cm~IMubGKc{i*duMwhaRYF-eRbfL_hts0o<<xJ}v`$M_p2KQ-NTVDj;+?Yk*ubc+^ND;=Yo-j%5Gf+^qPg;!u%C@6_y$hxL!?$@GRikJtWK3jkA*JJ#EdxUOAn9Za+wJdF~jY}AQI_i%0k-t(q$tqQlyF@r0Hfog{w@PiGI~n^2y4#Wa?xbUZb0-`IOYf@<<F%W#2DsVbnurO#M_X#hf1z)m!7vn8-sC8oO$kDw1SF+<u07dPI7v)z{_qlT<xU=|uAPG@`LhGcQUa_teDbxM-+NqsugT%``M7(fCp^i`lJrXr@=ujEpHNGMRGNRjQXKPjD!4cCNB+<uQ?-Xi<~N(M?%0rF-0(5%Q%dWHI8trkJ)mpCL0uRr^vAl}IAbBa_myI|fyGGWTSJmLY3oLh5{|6qib-)pkQ-8O1cJTu;LcTQntm=TWKBJl%YzO2V;cDzCXb#?MHrjNdi%8&&_Y={8q2U#;;q+jW{dzUUcGmHd0AX}S|#M%NT66K98PxT$0!i%Z|2ccwKB>NjGnBK${&_0Uk#i+udCJj0;Vs=`knuK2j`rXDF;s)#3K6psX|nweMq7*Wyom#az@v7E?^otBS`F^RbtXJwQntr>}Sqm(&Q66aUvUr)vHi+rQHKP*kST~}9FxX#RN=st6qdWjU7<d>?-Nxq8V8X`q&IcifQ#Y(&?gEUOY@?cxTI1#C~NxjiPSDk!nJ+&CWv>_SJTc1u*h*l)Qb#|(T0H{-jo4p@%l?fm~3?xJ`K^o|qD@hM?;2{FSAQr_!Aj#kmMKi=W;|L*+NF;$sAY_sUH7Or#BuFiC=Cyo}9i$->)62avYIjiqvCX?#Wt|&%&(|T_pCJ<1I>_8%2$yhv>a&0#a(H`kbJJLP`4>XGI=zz~?wSd`Ebko#$J3oybTACGibSY05IS(=O27VOGX}|cF&fKc(KRiC<uDhnj?K)GwgT_GYfBXDI>^%veN4OZ?}>2y0aa8|pK*Mwh2m!Hg%f%Sl$W9B>SxLtZ8`I%jStUff-R@4alBBvfm;m`;!HvQNMj;#-aI)7G9fn}h39A8RCWkz-3f*_OV!bqzI921`Z0jFo|*f+ve(#v7mU8LhwqiIbQUy!z74Why}Ks<i7z&8>BlLcLD}D)vdDy+nI>GIweVrfB5q5=!$D+_6})UF5JsL9bk4}L0>wvF*h;}NjT4n4G+(J;M7kPv<c*MdD{-i8MJmdUC?<`lRN?;^h&Xr{T$QBnQdBF`^FgV0a+lG@OYyJTn5}IG2nU==jV>IZ@Es-#y+)eLf!eG5vkJc8aER_%_7D9BX4kf@u`mkblJ*oBd%^8z<0B-@CCCPl4rL&wgC)s@C`JCY(@790LYP)e0Ez6!Eh#QXR-<L36_iF`FXrv@qKkmR`NsOVb-Z5RuN(*k<#<YKb7tQ`jKAoQqV*EzNGidb5+$JDfVCi|!UvTA|MrH?`u;cpJGgv>q({<Tr?(m13d+N*nn;1-;G?4ln0uUPizcm1oDLGm6x~rHJItHF#F$PM-+Ks#+~e8Feok8&K|{n?fpgtfC2^z7Emr^0{5)~6I)BT-elo=%0k)933KY=XBF>&KjLd96c%lf^Xp$6vx??iwWHrk3rDBLC8!h!dX(vc3(xafYIO&PDklL#ot-+U3RikfDK?j;WLNAcvpC$A6=m;(Y1`rD`zIV%9B^)Sz)yA35ai1~%;GQ--imU02cC)`BzCHX+uW8%RZhAg3N=Ot>#VNG&%SjItWRXt@6n2^9V0YY2FEv;|$L<II1Y8>l*W2C|(v@8=szWIw$@yS!h4}c03I7-TGnuR))Tv9T^B=fcLVg~8a)z-2@U%eVRe+8a+GD7({|@*qZ`}uT2m{<7V5WMXC`sC&&p*O`l^XpJAd~?wKZ_O`g1|Y93k|QL30?HJiAf!606#~QLeNyzfa#82$gB^O7IzDYTRXJpD<##m^QWYMRvop&6bZvKV*N;?R&esjyZ|%AcEkojyu>aCLtzh$1X6U5s<Qt2-L-tBpi-Yebkda@$kpgsE@+@EtJbN)gx*p*{VW(oG(2(oomi_wS?sj!pZx?)H@bI*s@VltaXnO!p5FxnY<kcVr?Bpl3$g#uA#FYv>R}%@4KApIpEQ1}q+zE3fCPo@Qc2i=xCcV88l!V6CJTDIqtC!)7GFYc&@ir`(TcMZH4)J4;|6JNbbd?00L0TbUBX9lpN;B2o;^BI@q<X?sY^6I=W>_UEx`3W=(kV8?v?IH13zVGM?9ehV1T_tACT6_ynkfAiYH+q+#8<Hh_Kz=3vh>y0RZIO89MygEV(_CsH`j8^BL4$qXiJW_&JiGp^`z7G!EF#Sd`gzdd*QEFCsMM5j)9$O81J&_K4$fa6uHuP)@!w^<`DqZ&3`#+S)6CC&PYeeR@gK-w9-(k9|)HTIr}Uy!C)opKkk>4-u1cKqF~dh!^|6KO-#f+%C9p8Os~wlLANiOgars^zmWPAkhoX`-=Ary~ZSiMLqVZ%I=)PvU+tsQ7~#%Md=SM-uKp>V}YPpY61*8@6d%25`HC;pj!p1nX9ifB6`7XUI$KKtwic7Uh}N%!o!pj!?TaBDb|ZI3l<aSKiDG_!}uwGH8bQyWjH*;a~f@hp9)VgG-AWg@C+5s9rA^qo&!<9+W8`(lFwJ?Fk=5bfL35<E8AbT`H1j8t*#5|f^j7+M<u!~);c{hW64szD|id9gt4Q(Jr9=we5H%Eiq)1}pai-f8$v^Be+-f{9)M05Sx*Ehp=->s@Qe|MaB*CZ{&rh}puN!4fb8abaG4Lzj|j43F(>HD3?QvliBKF!OVS$DD}3_&IggcyRvE-F6qc_eP;X~;S0vu6AVpuA@VF0yq7}E++HOGS(S*_a26I$YjW7y>lh+IeqKZS4L*c!k4*@NhaX&6}O;Zw$C!Xx$GYyZiLk|8%F%mC8Q55+vm~2>yXWY<iTM5;YUA5{NaoPdkzw&zM&$N%Z!Biv-{<Kf!mq_NF_8c^TfOphRDME-`1hgu}C_o;+r;4y!C1Il@#;HX=-2zPVQDCT$kR(|(+hCM6OqoFrC}r}(;C6OTpFL=+8NO-SyYdCh1N0tE?4ZTgt{#up(DYR>x`*#OCmJXRI069+&b+OOMh~y8A5bQw7zqwUxDSR<)e(Y-q>GLf_S74t>DA2{pw;UGdQiyRwI7J6H4uoqSsP+*3v}CUOf;KbbV?UbV)kWh2F+>>Zud2u^RClDnX!fR;HH*-@+D)zB-NDE36XUP+bNmV3vrjZuL_5E*(Ppk&+uscHZ%v9{_ztuBpLOMy#;lZI=_dfg{yab1#hSTJ0l=2)TLVdMh*W2iv$RM6jhV7-b7Erlx1`VAf+H5AyyyV_cAUUwJ)9O7vvi=RTLu6h%;5V2@LZQ!9^o^a@SQLzqj-R>3YVQRaFPF9oX`~k4~k<eOrga7r}vIS7EsZ`p73F@zD2h%OdmyL{e5cTXEf5zn-$KG-YHB38V(oDzP5R&@(k(T!p?2fLNINEg03Hw==kPjJ6q2g7o4Ihid5WwPFC$(W{a!+Yp}Xl6qgdxowO%loGG5N|Hr%MI}(^CIC1Zzao$Meg)y7QFS!6Egf#IXfm`Es4xXgUxVn<v(KSZlNPj1@$+YlCF?UF*?9`AQu|*XEveC5Z@i%GWBBO<*gZ=)Di4L<zgB?I`?b$GE?`Dr6cLmR8mo<f`||>Vw=rdrA&t4%F@4C_3zdhEXB!zRAScb^Rr%N<sLhZDz_5X1(2_99eW^K&=ZmZ0+}5rj=^hW%_nH<Q*zSc7f53Xq-Q}(Cx{t|eYP09aH>R$QXcLL-l%1Nz3sCD(SMw;3@8ng`?UJh)Y*LLez>#3vNO7bsKfo*&a^m*UA=r=TS&Y-u#-+n&o%rH$XyTr}h}a70(eV6fhE``hFHuKuZV~r1*4ZDx<R71Uq`&tE_KbvJEYioq2MB~K0dX_8Et9@_YpD6=?FwKbEaF##J(O!DSQ?mS1O4k<!^qwqLydoGu*gwN9j-VcqLLF^3GqyzsC*AfFZ8#Z<Gj3jlcM3y1rubAh6B8*^y3J(1^~kd$h08vYPt2*kZGine#Wu<`u^FajyiXpf<9*v^bsVdSXx@>8{WFV_k@J?)oLVM)N7hEtXyJgw<^{{aE&Co1>8Pv&H+Z^plxYYetLcTIYCj-HWNi&%sv`xTe1vC7gqW4tA^t3NQ@x0;#V0%V-1?B1c)Qm(gX>e5Ux#o9sdmR?P`~w%uJNO*{+6WJX6Bi;l|MASETsJ`(uFbohzPC*mDxMQ8Z3~k8iT2GCBF3V+qZ?+mor?fM#01WI!p23V$G1a7E5h$b$)W)R{yb{C;}Z(K&h8Ej1kUo)L!=+55pf2XB<~L}UsG;628!<riH{wP20&fop1uixF(crk8l2-wZ(8Wz0d*US!c2kP`ZH&l)YeUR$yy|K!m<&0bN6)4Q0UC0qs%$iI6o-=c$Kv<IE`enZ3R@Ky$!eWXI}s3T$yn0BUfin!wk@ryXE0IfXMCz}XwtsO`5i`-v<h#(d&mT}nVjuC*xB*NEc2dlV*6a|jX#8;yBdnGTRV|~y)>o>*-Pm=BolFRSGWee*Lg8EIhSB8pdun9JpRnDFjNqHKsk9p)Q7ID7}?$izlTq<Ppz)HOMG;K|zub5BpTgYB@2K`yySX(1&w6OheH#E|9^LecHY5_SB$L>Ma2VoeFAhfV`E{Fu+>sfJIjR3^^t*RNj8HD!<u-A4zHHv_e)19)w9up1ELf31y3f)|40ocdlieWZEp!1>wI0#TH3l6yEcMT!vVY8Wlux3DhPQ^;y4Gf_BI&Rtm-EK_B<Lcu47-U?ATEuEAMjeQMf%7HB7^3LEl=haxsk`qAZd9WgpYTSNS8N}G0$mL!pI)6wSSfXLky=9=x@RE%YDHGap1#(s3vdE_qXT*#{W3-XPvdl{>K8$!R)?SzS9hG<t$WiTO*Ht1dZ|ek*g@FG{&W>EiHwIdI|#~eW{4lwpjApKWs)iBOPTgwH4sWwRYjpD1nUAI10@6UBV%bs^zrTvFHGufL9`9sUvst@8OxD07H7Fh7TBths%p18ySskwqH|V0$C<dZcygTVRC?a-`Kd*U?7ZDM{`dA=^Wr$EXLxM?n!n}}5D_sVQ@PH$aqLY#?0yMV-b%Os?wA=iI58?wGW=Nh`Z2J3kFP!acMmqUzAT^nuH#r4UF!z@abO^D%M7ZA2n-$~A}F8&A!0)0XEd3!P4AfnEE^(ZQ~BM4h-BdAMy0M1)s?m)n>+KWw|3vJJA;SPL1ri4d)_#{cM&4Ge+!Hb3srt;itt62!LbG1`^fLnpR?<~_aJM};#j4Ry}Wnh@qa_+hwjn8MTQLf6B|0{kh^8Ser_K>xBTqO`kFWWwx9iVI42%xG#X7*?MEj&6C3|+@y2G~vqTF9g9n#38tF&{i)$1dr{F9K8Ax-p5Jq8I%EuzR7~w<rnjgpbJSXlZ%ZFpmUz$ZyjIm$ROa;AeFZ(@w{*g=-pW%b=&aKzJCP8sG=ce|(*gQg4i3hvAZj()9D4TFVF#+kbcl&aWA9Nl6amBG<e2Wwy@>w41c-nlTFV8vOd&5H1;_=RA_hUMc2G^mLhMF0sM&+Cuh=$#r8lIhfbA_>8$7a~jwQm2C8+U(me@!9+fXHjkH7?2A)SX4K{he<^CKO{U49mn;dWkMQ>4v12j~a0>HJPc)_e}c7s5{GGb<N|Mv+I2>wH-Is(`GGPH*4uXrrqY)5^3XoeVfJEKn$~yI-;y*%KOO%V<D1QGRVbB+g|4shH)-(bLsZE{paud_kz`s(9qDh=<VI8#1rTO;w*&UPYM~h2H!`QfB;A&GL)}5Dd9$1d#}M3o$MGTtOV$DVL???B0RjjfYCxyu;Nu5#j=rX+ruM~ZPmv|;)Bep>LQ{5iG}Z^Yw|gE_*gc{&i&o}gV0|>fA8|2Z2ix%Igi|8^p}mLOV~O}_oQrZ=epg?*rbC`^8338F$5Mc;`Xr^pH+@TITpueW`=_~)AV>$6T7M^G-p*9jSJP>2?B(T1cCz$+x#XFAV9c4Dz3J&ld{{Bw}f3dn#D|&$Fo&NGjUcm63v=$GLp=)u>5AF*(#IS2IbgJW;vL%CyIqiW+@V_Hq~w@K0QIcNj4we{V;~<vlbN4huZ0YVwwGvkaNOeBDx52C(N-!O{k3u8;?nz)p;(tSe^{mjH{V}xyBy52l0VFc3_BSzvyK(@Pz6Kf<!PFo6RN)fNJD;ZX{A&paGFHn)LpvV{A3(T$-Z!-1_D0J1CuqacbKdLu+Xuaa<i~Aek5p$`s96f#RdlLtP}oMj#>@P?k=Ivg`)Oglt8QN$a{051y10Nj@!gO!90wkuuGk9jw7Btgqhe?6{!L6cDwds9dBlfF2+cK@bpeK>;d<%>aXg3)fa7&j;&3q38w*V4Y5<1L<_2De<5YroL?oV=BcciU`7hWMr(Ws@v+qE{w8Dp=O0o0ybkIHjYIP5EKyxAn|aq)Lt+-jy)zsIQ)Zzq?q3s<ULl2p)8!JLfzvZ-q9$5Odb{_;DI8_K$!K+pxrj2yZpJBOEEL;>#do47I~o2bFM*d*}T>DI@j>Mb%YUJP++t}b|^(1NTxkzRzcJSPY2%dd~~MAKa^eYwpM6!UNGkXS_h*jB<OqxzhhL{-=Jc=z2pBs=T^pz?<B8t-}o4|*IIvb4?b@nyJK`N-O1Q4xk=d1qe};yd+jk~|LEd-|G3v=igeC>-#2I1hwt#?vp4rR-|bpU3>qL10Cq1wf6l$dCcQu6tsOJheA`8+u!?l!0tfy1u`}de_uXVWL+BlWf^;6;xm#qHu-%i*tx4tx;cNGzeA0dVZwc)E@%H8(Wb!@O<l9e2KWweZ<`XoCM4WRNnK`nPFG5J5?1X>(R9J<x_lL06y-GVBt*Q&QJSH8f!!|nFtSPq9;24xPD&G5dY_D+N^YhDlHxwH<5GP8#pigV;eD}e9a@qaC_uf<&cZce9Ksp^v88+7Oys|zdjROkR*R%|OjRp<+4T`ByPen5GS0Y^>9nUKjh*sv5$i_sGgi$)!Rp_oVT-uhY`zDE^$;*jGs~1E%NyB>0KK-rrJ=w@s@+z`$IJ(>9%AVd^Si2^V+)@#QS*~*P3ziH>GbqL|nE573xz|%QsU+33V3vYSQ8YTXEE-q)s_s)3a&@T;fs*F$P54(NP0&m9AM#TtQA>8esLXN_U6Dn{y4^mPG-;!=_KBO3P#H-3Gr8J&+0vxWBZ*eO+?Jv1jZMNm^`hc?i~W056>s7u|5Y|W3Cn8zOAay1)wC^R&|OPqxFS;a<_T0Sjm)Yt8kh^}_Vupbjy*{m->z0^+@+jNjYpHF-FlQczG<P4XPKd-(J*;%xHLJcok)$XS-tghs+iqcw5m-Fm75g@$D}TonZbeuZVs4MB1XAHnTa(qp&Q#f=jvYGHZ@nffwbdc*pfH#TrS_6O|(266^k1O|5Oe1VP-g)EPF0L46~!7Vs?B)?A^h3=I1`M1IblkEDn!S;fjca$i3NNshCsOwhpBdmaUQu6AlJvIjYRQ9?#;iPu#wnr6|VoY&CVJ=dvCDeJt8Y8{NzbX#;<gxxrysweVyq=Y;_{8x|H2&*d{$8L}@4bZb(mO`LDfn&caty`_|d+iDYuW^ov1lCmM{V3>um@XXtiO!{qUqz22RnWRN$DBWLmFJnF|mV$VGxYB4QMNt}McM(LQD0AwHL6rBMpHDUWO>Vw4dTUY<2E$<NoTdp9t!iCp^IlXtMV_r-nV6Q1rq%Ves;dnbtxzf(ee#L+c$zbDhgCY23217xA#<5%&+N{e+}Vj?f=-yQt5fs|tD;)d(oj5Tw3eq*nRGr_HrRjy1ql+ZIQXW~cr3?%gB~1EJam}0#=|aClLQPlpuoEl7K6`zFi5^lygAEb!C4)PNTcD%8>c9mRF$WqmrSPOeqK~79ty=f%Twu8q~+PwX&P%QY=)Lh91IJMW-T<C3{;_1Bo%a4l}UvK#AC6R`^44ysw{M+1;wGFsc%6vJ)%$2L~&SfaIA$x!m$`zflwI6oHGV1D1iz#0^Yt63vgf~0N4yL2m~sy+W`weHUN>E;X>G!;5i71-xlkDXJ>+yzz9yjAe#XQWJxeP5r-ZhXds#Zatz}?a55rFd<i<>0X=u}0Rn>(TRT8Jc<ue+CENq}fsaZ?brIq4-2;|*5dIt_Wr=7Fz851LS_3wq@j6DhKM`zjR3g3~T%t(`@#2G&a1A^M4n<1&5a9!dfixV>vP^hSc4!>&_#bd<082!V{J>m+7abf15RBkrVd3$B3}8@@f(Tmx;<g_)NC+Y;J<=WmhzAyaUm!XPw8YLQX1AHn!ccRP=}5ZQMkF~nv1@jagtFYFEM}igsq*Mx8i+<y={7_ZNSjH`C9%6fnVUBT6Dyj+hCs<GCeoaki_EQx>Dj7S4H~V3n1+f`^x0C@*{YbtR!pLD&*rmEYyw)wsi5j$B^st(W9ubrR%s-HVPX>#Twy4tFQ8*u4L<m!qriJ?fA@WD0-p+CfI;(9sZ>~{+K!9M?tXZ9rUZr4>b|tphq^>FL$sO9yg(F)NfwHX(Am9c1R@Z&wFvvgYVglV=j^_rjl4VeEyO~AIuHLJzhfwGwkED7#i;6`_Oam*Ncn@|F@w^+<}-=_5t$z+3ZMX8_~uAk)Gs}{R(EH?gH&OI<v<|-0|?*%0)Xg7BGGIe9nYG>UjE*>Rrwng`7<+6<~?GG+PSvxy)nC+sGm53Do|8>J!bJC4EnrBCMA2Y{rSJWn;-k$6DNJOSw~F*p_xst-zSaza6+-ldr9XrCnT~mW++*=Z{fFgjp=NV<8JC*B91%o*K>D!0}2_2X0)u4azx=ElS9#0kpb%IrgIBe#YV({Z>#cIc93$B7A(L9ZOX(SN@b_Xj<xn!`~Ng7HFBbPO!FM;rwqA8apIJVE|-gDwqKC7WUx?dD%!DL8cmUCP<pvdZS7)7^es})2eg$+<$X?;GQ-(n$$U1N`U`zL^J70Qb85CHm&=8M0a+0QX-$-BSe^^C(eW4<la7PC;nwCRVi-vC@OU~Fq-(3$xiC$4$>oCNxgd2W^bC+)jy`!4^~@#dY)oB9lDsGXXlgE?6y=06GN6p9F{qfRWH)*?6QBqJ^FRO~9*~J65_vcn1|g8<@jleShm?(t#YqIEkT?ZI6wM%_h$99V0Dyr&zyJUttBU}mGFL{`Fs*u(qA=?xp^ISrGBF-RQ9PLZ!AmNec&$6baaLyI*%!#HKn$D3?Y3oNP$=XfU&|vz*~ZI=3Tio*nKiby08Il*UWp@AWIc~<+r7>fZAqry>?(%LDiw&zcpz_s$2LFQ3$B5#fX{=-G8gzwx6km6E-GtPugt*YJsUf0&ZS54Y5OnC*sQN<7~FgVTGq*kLONjMPnW-uk<Rv5+1h_}$eT;F`14(bk4sJ*`S!||K<d%oCnNfVmA4{zvX4wXZ&#p7@LWp)Q_%=L8Vk$LrvOweXqPY4$NQW2lpq8g+1diG#G{V2jJWLRYhhdWbZuc=B09B_qcMubW@mhqxyFrbUSTytb!`UP;f)P^JBP8n{Q%Ga6TH_|fBU>*{@6Uow$~xda}8CBE~7QzXAo4>)Dy0BMwFe|Q>bqB_B_2)%YMI8J26svNd5rXD*KG%J*%yjKULR|Nw!6~VO7w6elkhP7#c~+M_KGcQ`u{WqV<FxNFZm12~&syRGSEYT;u-tnr)P9Q~QO!ymF?8Yms?m5Nz@*RnT85@|Q0$wXBY?<jBj$mA3Ymy)7H+q<1z6DJBGF{G8mDfEj~hkDLn{pDU=+CBBIp8S5pusx)kM+Ev=(yYllHgnh(xGK}jbD=m*bWiswUlL+(wmPV5(wxA7i9vj!DY5|r;7aHiwFsCoGKloa?GH?6T1o|e(&Z;G@wvzSF?L5bM#-<OzKG&1#Cyq_DsqV>6hude6J!gSz{^%Gpk>npgI7wM8xddeL3ix#NX_{rCU>IAoda)@Y5!db78Kvp5Z_R_S6^l4B)Tlu0VzEWP*2t1#nh2LjNEO$h?1prb<n^~*z$~u==OhU))AR&HqX{;qBJ95<#p8H%X~Kf+67kU`;;Wc#C(|WPLn_evpadj}B3NYN(m*nci_L@>_vath64nDJD@maL(vtIL2&`sVsV9xJ$HxU*!ZSy^%P}j2IVV_M8)1rlM?&d$6W=y7G_#*Y<s|}>mI8CmQ!w!(qCvPy<_sdz|L8>mmrx-4hsP2r&){E*VhVd5(jCIeZ7OWJjp_3LTl|Oq$H=7P0_L6Nh>{)o{TK?Z7ga=M3&+|MADY0~cMOg$=^lMY&PAf)OlV6VG?rW71U$qfhiRZCJ#Az9L2^*pv(j8|Ahu`Ix?^aU%OFT`%@7OzigpSOxnP)qr_h7Tff9X(ed2ENs)*xv^kn24w_9y`mh4e;ig7=^1g_1XD_MhcRjN6R{^T$A2aPNfE=rpV9G?-2y(i82LAj#gIWqt3yNssmQ&#01SKR00oTLFEOIVkNAPjQ3KW?FPvir*A=-XaP?<)LrsXRiz4L`b*+HL{M?uP=Aj$5fT<Tng>-zwZ64iFtzSCD=vpCAUS^+r(fj&L4RKvaKhB@1~0+}a;BI+a4EA7d-2dRm8dy;}z@4Zb_Ne%oP@^VFsfn9A}5WucBi@ec(G^R9>1jCP8%bhUz^+}^#B`Ydi(Mu3^w_OzX>9QDq!XX`UiY9O#dG~W6c#v*IrZzx*mR^;LXJ7&xTd7!yciSP+IXTcCa@!^9@m@GN2p0^v<el4GyUlCx*|I}M8E8;Ln-?Xzh8DQ{s<*Rqu-z+osW2P??#3y4{*cTw3jO_W;*xA66gNv}~GtCPpUSqh&wm818vk@xmxij34J`8Rhk7itiz31+g_?~_(OU31MDT`Z`Xx%GAj>u;fLtM1?VR66_OnVwQl{+5i*4!l~8eV)qlYbx6?g7yyH^yk9UOLD>mx8?86AiGaA|5%7XzATniOJIyVPSMGAIE?*g_DFMgWchb&Wt1~bVk^RVJ8vmcFvUA=h)DJu38udJ^nXaK*MIRqdTA<ra*K99^>t<N%@RI{8XI0fSM)dvN*+C*a3h7g_E~rso6;>^Z8(7KFaeIviCSR-w~yD)9KR>=W`CP_0|YY5XW39b|0Lm1|rSH@KpT#EwY9G1lBuf{t_Kv<DycBw4#<^5cw12Lxb}MOu0<>;;@w*lrXDk$cp%3R3OBbf=$)A3|i5-mira&`iSuCm+>Vk-*m({joOv#$Gs9+HrgbHzUPCczHYAKQ%NS$;3fTI9_K2CPLXS60}x%*uLTrI8P-tg&Rtct!B$2v=wKxJQs&hIxVEow>Q|edDr3sTa-J2W3B+YI@$`hucs5KNM}U+_*tiND^5CEJqlAQ!uCV%GZ%Mr;C5?io@J@@EWioWRq%S`;A*I!tyVS@pO-fPr2^4sDkT#!^Sx%7yD!|pVK$#d5llBsDFU&Ml^=g8WZ}F})#AcHp@iUM)ctHW03eA0<^66-YshvowmECftyJRz!5+rQ}LYeSz(qcjS6KE)ru6h`zf({8`j05~To*ackY#6QD%<jOVZo&fbO9FtPpbDdNcD@>v7~e+?8h#L}X>OYV5NrP(6Pl?#l%ncs(vi=9w}sfeuu@H;zZN=c7>TuxaUwsVoY>r~cYqSdQ|ZkY4z&bhmFOTTWnrMAvo1|13qZqnMG6~b48dl0hhp@LdONg4gRJ8yE2El1)?~8`u0w*X!NP-I1)qp3n*4q&p+(8`#$9lNw^TYQ0agf#WbyD~<2(dKwbCR|GJ_(a!vKEO8kBIV)PFUu`f58ig^3YJ5SLc0e0@{(Jbj@gBcT2%5F&ONH^qAbs7d@f)Dv3|czE~ZK(H;|)4XRI5bpBso3V9lufVleL{}GD!orqzGzt%HK`eDB-PudJv0z=)2Ir)&7K3lop6~LR(hb0`n_>}jN})dHW{ToMMW1w_2{a}J+Dq!b#4Q3a=ES^dRb!nIcPxXzel`*XP*pmvo(dtiTM#}Nt@QqzaN6bRljvRRbwt9E@|=pJ;Oo|#P=2GuV<!?`nm{^5lIPWSiG0iSIQ;`f2=?d-K!XiYim@~7Sv7lPNEfS2vwHb?$ezc2x*0E)*i&Fv^p8*ok>d^+tn&hOEu^Cd7u`@`!<{nDEZd@2dW`=Ho1R6PKKxQkR%YUuMPc4yT@T=X!xV6KBQPm%=BIcM*Ni}aAfzs*vJ_YZcHpgXdh;7!Y?1M}^>81ZYUXz%_za<6Lp3mIwu&LwR<f*C7C;7pL%#ZLZ<PG#eqF=+hws}tyrk*a<iqVGg<&3YVtEv3PR6b}ZvM3ZFxyLiBeVhEHw_j(E;(;Zp^)Bihy;fbM}7T%w`fJde(i|wzjmJRtyI`H+qFHIUUsMf!9yS|(woFNYecUdWlA7tDQz%jErRPEpOW2Q(GHGN`+Z(-8D$n_6KHaM?dYfp4l(eA(2`2|nx`{Pjf<RystFWsG-ILFv)>J>RQW;AYi;=>9so&d=I#eGYvn|wWom3`p~yhY<D(LBl;L7GzpvOR(2orOk{Ze35G1lJ@XDtZ()k7fa!K1?tPj{&Fy)E><7dm%z_VO-%TA}>(2$Oam_l7tO6B@|AH&>C@y=A~BHYOVyEWVTPMNvLk7bf01(V!p6W%C&6bP!2v1n1cM7E|71TWQ(a7Ey9sAjhTmKZOOm_a%rS>o`|He<V1-Gn*YXz2CI%4NE#NjX79fHXdNl-0RYGIz;C*6g?ZOW4IIb;r`*CSj>a+cXXy7?A;)MgqBzJ<4~7?yT}MO|u_5cyYru8doR%p+iSeosHSLkKDV&>BV||Ays-H*e>nJ67uOcGGmsM+8HR4Q=`bOA|X2O=Xpwnhvl?2o&m49ROy7HbA{HDya4_0<6sW^fVHfZ%+(Q6mw~tv*qFKu3H>XP`n?oyUzdyyR{(EXE-;3gjILl;r*<4{COV9W*PO0anY}!;$f4^b<|Bz%XLTbsy8WStbNj1Ek)fcII@FIy;n=QMHmJzI`zYVo7Ce=7i2lG~pG(F4`T5XnXy)a94AE^w<r(I3LWDs{EFdH9+tx%yhmRQ)4DDXc%%n{WfRL+siqttI=Q)QTr?~HGvCbx;HFr}a5ssLh8}s21*eV&872yTLSVRZj63WFX8U*!0D{hcMc!8An!iX2j+a#y@1@^^ULmA~ocR*sXm=8(pqUKXnBHoL4rH2+pDJ$J_s+DqYvJHst5tUT*3EO^Fmhy^<{qb(UV9v=69;m~5_>!f!lR_k-%FKrsvH1jrm$(%H5<$fJmTSzC?<vB|j#ZhdeMn}aY#sAbbb5BKxHGm7R_^RhmX`%}s?$dH_11y?WiOn#-ByeQiEvRhGM40dLAd>SGGJCqyTh(8<)Ia-yaR<CSdHSTGM!Dbtfk6-`I3DOVdE1PLTRAX(>Yzco=jw)kC~Syi6k)bFJqlb*i`kMX_2JCzb~f?>DQ<UUr&V^3xi$dapfpaxUUE00R}R>mZMy>kixK6nD<D8--EZyM-;{)T>ExH`~w-4iZQuafQ~4=mBnNA0@)|O@-=ds&WWDEmYJ8FqxC?AN=4jk+3?6T)xU;JVL$T3rhfEEA5yBLRVE1JUJ?}GB_JV+h3YovAP@6X?f>@=j-g@~^x&8~(dADTUGq<Jne`--c#FPMdrZg${@dxqJ;dWI@+)lH1}|1m+H8bf(r1Wd=#k8I_S&$d9bDd03ec8i@DDv+6b~u)b5!8XWaX(jkye@bC{m@b6h1s~VNlHa!L>l=CUlULLXZ_~58>KZT}V)cEPEs2Hn4*nSJVJ?QKnlp=A);imDJR~2HoGe7izQ~C8%+#D*15!4vr^f_PLayr4hs^D8?P(R~7u9dnGh6qQN7QL!Lym9Ibk#o5;OIXw#kAKU%}l5-a_>=yv*z07%6*VT~KXhbm%0AZm=6cuOK`UBPYIrVwd~ZQFSlAeUihX-ex#=W9rx(e{7{0xf$nx617kV{3K2j*twj%WARnIj#%QAGgck32Pu8r~w+x76KJ(8fpR#bAd!q_I;_e;EtF*%EOxcAn2Ilsr=xSHWl!x!pxOOW_36aqHr{;pwcaxFlVZB(2)<p!x>KV8(Xx;fYcrSaumW?EYQcFNGmDZA2UE=_))f?F}O6N7-%m(51p7^O>flNr8$Ed>H2S$J0dU~=(xFPKy`5juZAEs18F1V7J}pl2FF=p2hq?^0}K7c4t`|@_98&&l#QUzbz=nrsZeWpG{ur7BnenuC;zi5viA{zoaE6nFT!3K&#2!Yw$kW}lBM$*0cB`#QBq379|3|3sRm}7$Rpl>mwtZ8fA=pLl*Gkk3x>e3&6F7N3_|A$hdtDYK#*hYBocIbA6gD9{}`^pZ$W|mI$6H$>t^%LDx_q-i+%$qhN>EqmX3YC2{R+LI^%Q|*>X7P;)ZcMPi#jj1H4mey3SwN5uU`~uI0SWYu5!c*QH~BsN{Af;snV5>hw=DYj{Yo3Y7;VLJbG#KrYlSpYx_)Hf*_VUJRd>j*F$0M6&H(dKQm;7fMGKhc~~r<Fvw9Xd@6a&(0!|K*J_-uK+NnQVs!*^=tfuKO8s$y>US7=Mr83`sWE($A#Gy2UCtRbjAk*H2WX+2BSc2wx)|Rkj@`kEhfYXQWfB50QR%I8H$*P{69%=enW&S#-X(SXx>eDo@R$t?t&GJg74FMlg1;f(a32xQP-iT9Hntu4_lSy61tR7!RqsW#Q}{mRV;5a9n|7_qFt@T&t~e%8iC7*Lfszv=M+=!hLDj3S5Y;@8y>s}@lGTBzAkg<Rsm*y)&mCu&Z-5<r&A|TXv7^fvObG+yX4+^)p?J@=oh@uwD#42pvWNm4jbOUKwP$2;1Zxifd^gmsHPQSSzM)8b-~CaG87bI5zwHz9taM%M_`T}rbxIgaJK#u9utLN9-J$<xPw%!(FdNK_}!OzIR`9}DE;VSIV$^ca><g+x3LfXse4-V165SV0Odrd%f?V}nvtQUbiJXH%g2qD(gkJBNnh=snZ3bu(TzFg(`iesb1N!s3HM9ZR(8k1TSFA}crv(8m@7$tgVIHdB&^tSEb2DCbml5hF5wVy{)6K9P`tfdrX6aHx%9(a<2v|(W$4!->|o$NV{2(-S2IC?%So4$)hh)m6eXb)@f8?pkY!O`;7hFbZif@(E_et?YPw2~0%ZxUs4XTV?kPSskNHnBmD7@WmAnjD1EBDQ6$_>Jgg=q{4R%Cv0oOJ;V@$i((S{HP3(=r@s3L^tyA~xsOny#X9-xywo19Trg&0co1+zg;*w+{f8wl_PQpHDsAZuN4!@h_EYC?(h0QwB)<m~RIz!a(e-)2vriKWqdXeIiqj$%&8N9WxI^|eREfxDnr!$Y$3t$Zo=&#LA`@0fO*#yWq&?i^_0$=enI<;(EYLBU`X=Wh4dXE}<l)+ih%?Zd9D$(p+thC5(<Iwe!_FImAuMlY+5AxDoO5)WLDo3@f@fgn3HPzl2JVCF_|Y<6eVGmmbMYS>f~&feC~E7|GVL_YV*MNVON!3*h_lWDoq_lm_5(A*D2_%g<D_pBx3%{Rljycs8z$&|Q%2>xPW7L&YEjTdJfu0r7^331tRRt@sL5c<ptphf{qKBybF)f}UU%~>3iv|-z1$C3H^=nA`F7jz@^j)y(`3r%FaAvrai*%ihlds|jM!d^<zLFHF9xnr0ofqJmZj#@cm)1@J|h!~*xyP%e2Z$R>saU?mg%tcwYBGSlTbT|J(MR1&~um8&;7c$IXfjE~eAiqH#W~W!*|0CmyUIVzWpX}IfA3%}YYp4o_N&UCwC6l+Bpg?$DAKomFxuoh4;O#*J9}eGT6$F6WSgWRF+q7<<I0eWfOA9?z$|~48eItP06c~1E@^@B{^PU&bm;~CaH&k!%Ts4IrsEfUyQjRQKn;Cc!kl2|A%R(ux|E|f@P751u_tq(tPQyG>t^*LaiB`A3YJmmH5?;@CTpS5foNH2PIpSQMx6*K8N&Rr4e&x!I9>oiPPPf`wLK((Y?>H?R^M{<D@Do>i;}<e_MJ7HXBT%x|oQ<qt`DoY<XW7IS-=5HffIZY5ju`lP{}5~ZRxglc;-I1+XM;6cM5be~DV21XkEmVEX;n>A1>kU<5vmKv4#zb80V&hL@MjH#rdnBELeWgQ&U)Gg8v#asIi74e#FLEdw?%lS?Cpzmf*T6g`6s20j|SbL2Bm3B^wqG_Yb4Pi`Z}iJN7?~#1p?tm9w+BtU$4Up%F=oW5?eCym@vu@pRxH~Vy~40uX(zCb2$_gn(2jlfy*&V6Ia1R1eXFA=2}k7z$1VG*1I?S!XjzRCWI~C94-6WC|n#W`5q3?q|XxQ#t5-!PDn2-zs>Vn#52OC-0`WRbET3s)W*wTRMRBi*wVwSW?HW2ea~JE%O5;JqcJ>4=fm}QsJkPj(P9z5<!UGe8*tc&7rEh8*I_|WRZJZi!$k`C+O~7(fggq)NJw<1lONECm6*Lx@GHy?-o^RL>7W-l87dc@lL*l^tz^+QO92bosYLWwB*VH^N<@=7J%*j<NPg{R=ld#L{~dI6+q~r{E_zCr8tgKc=nNd)m`1W>ibP5!!A7IaV{(dT;vlJmIjgwFQOI5`&upGzzJ>hA-T#E5mE8WFjDre7am?fdR$LM;hD&j1xmXAq(@9P=5>gkM6uxcf-xpS|XluYmJCOEox1U_nq9}$;J}%3fId|y<d}zK41nu)^eeM-T+cPxo4zLE|-z+kHe9J%SY{<SewgP@B!nv29|CvFAB`bg-ZN-urKPV1dNIDNBA@slI@Tqb$PB^$ehJr5t6oK-@{KW**M|*|OA?4vYcz~nSx*2;eA~qthRT7=N>)(W^ZzPhg3Za30&k_i4{D=wb#8754Z!&We%-yFYdULHcdMv|;cmC*}PDcXP_XhIzL{1Xs%C18tAA_SFRuuNv&--Edb8_6_X%oJA)ndNw(Yz`~6=KJe3Bw{+hz7WU@kLC6uqiSP+CU4(N6NJiZOvROwrP~Odc2_=7>eZBT_SfllF(hKAK4;c(5+>{_xDv_*9jGiK#At;YeByRyAAsF`fp;eqS3-ZP=ay3kqo^_N{G@SF+a<3hSaZAKsz^+4P4~m#sPAA1#xBVa?*|V+Qcqs+Hmbo3Jhhu(X}1f+4i?t!n=kuU$|MpA}3GUrhU%75J#vYMA(Kf!NZz;ti6x4xw81pA4JlDS$)1Rio?t3nkS^6jBUYtoXq`W=cbzVl*0<l6^)1W9jh$1aTcib(79B>mhnC+H7=~tj$5;Y>CU=-^-tCAry*s{f4j5I1Dw`HjN3<{Q4=*gMwPu`?~VOl5aK~@ABPX;hKDl*I+Lrh9(&TVpAa<S2G{r}C0rh{6e+Klor9gNOz=aSzz_zPW|0dC;WVCP=zS36f`uCfT|?_&SVyJL>}X8}DsG1MQak(1N4wHUY5a2q<OJc#1^gS0Iy6=uD+WR{TP#t@>#oEbZz$f>Nyu?3+ERwvm(`9&A;CBfB0ciR24^`tQFPoAVngwHth#EXqPI7!whIT^UQ<9x;FCuPy&6rWn_+q<XiHRN(ugkB;^#|n_vE_mf9kp|=Ka0^0sA8c4r|hv4wu}1Qc(mH-*l>vAGPW>f16<hUF0=>+F_|y!ScQO>Xze{Zn?<tMzy*Z$O2!YHOhHA^c;gjb!?uHYI9Wf{GKeN_?b6eGaqz6fb~0fV|iPUk2IQk^bA!rLV}{ylC6`;KH_U!UN*QE#{;$qG@!mSbU<Fn2~HSMo7#GMz<l;uru+p9$E=Jr^ntM*!U`A7THeFX9~oP9PR#FRjb8Gw%{*f%`K&ucvlPUS3i6VfTWrmzG=gNDzOD&?b-E7a<3xH!P$VeLhRUGARFuaoUgp&&+p2t9?&P5bqcC-1XXlE-#LF>$Tu={Dm{cz^Q}e=P!tvIhyfE2Yh*+_#*QKx@DZqs+uy<vKbFW_D{e`LTk{mOh{!LH|LOqWnAtlK%YX!WP6j|o4st`&HZC(acP>O)OU$arY(uwF+l2b{@Qx%UQA_mWU(aNK*OA)U<<3QH`uXnkhPz5hznsE*$ZmeiIDjtsUJ|p|q^Ey81C3XZ6tqv<nWmceE8T5%*+>gFB`OcI)uUHB7dIeS0z6F|)f^<qU`u;By*Ee9Tj21k5Xhmom-JMgd{YPO#9DC7mX?k|-7%zL}i;4OWlK})BzEEj}^^Dc&ukMWlvmV6V{mq<7By&_WqnjBOeB$|CO~;Z1sBekHd%_GH3GxE$@%_BEI@D1Ov1W3&nxI%22pmW$sV~E=x|o^zXh8Ol)5YSNhj3hGAJ7%IxJe{dj8KszZUiwSTMZJ5Fn$^2DgYbdad#JLHO6l+H+nCTrgSTl=QfX7SQYQOU162w)oq2QI$Jw<tj?yW@r44}-{+3E7eI9VjAp@&q+P@V&+EFK_5A<1=QT2eW2KcZyZ5Q^w>OLt5Bu)<kD*c%8)30k)6(^b3luTuku8zSVSa{GFCb|YtfD|Pemi>Zc#S#=--a?p6VPJ^{pjXA<qsceQeVGOd+y4)q9!&civndYg0|OBHhyFkMlI+t<q98<l)r;6m4PX=OX_zy_V6q_PTnKlvxWa)vvR%(7H<++SghG3h-4>l7%SiWDC?PCN$c8_PB^Y=vSeFC-utAYRjVV|5JI{%V_%S2eEh*#p@>n)1>(#hV`O-pkO9yp#(0#$hBLUcY_>Q20WBLE#^aQV)9=;rK~!eZ9isZ-h$cx3zZ)ZDlxXl}kB@C~6ssN(cXAT!8C|W;xWgeZLY8AUiv^jmv~X@XYt-(}ymcJGRz}>tldn4vZn{L7UdRJeE|h+K{|VzDOb_jYc(iZD1B9y=msC&B{Ul)$v)9#VABGJYc{(_Z<}h!{>;{nL6sI_TY1P>eKb%~!T=2@#$KaC5SFfUCgCWA$g9n}Vv5Ulj?lu<e^kdiCQl2!dRF>kTMxcI2d3C4LN^kY6;D0DW>4tzW%vuzVG54efnGK9T04+#s(3a3#c@B*VJXCblK~2_Cll?3#W7CqXQR641Y^c-3&9X)^G<qq$Vu}m_$F*GSs4xmRXzoq@?LLqkLC}QMsLDR2kcu$3uXWAT*1^n#6y}BrFsP9E4Ffd;JH4}%XGSJ~o)~zdBVGu1OrmJya(&G1^15jr%wSW84ss_hmAT_m6LSE{1-&|rwm;Ht%~j*8`l|x61yVCoR*27wNgYJNL{w$OArV#R+sP48<yl9pD@SQG#BD}G{uc-XHxq(@sE#d%MpOY~1tY3d;x=-^LltaLx)LX@Zz8IL7*Q1z8z~DjL|J-^J8^S4@sB2>`ay}-F{9q`(_d6`Pm1ajc~P}~wyX)MK#<kc3X2im?b_(7arK{bty8*342bnzYEsp49y2n(*BvwbU^P(fifm#$kUKh;c<oI^lt`xyQhSgnC2-@}9*YDEtrE6Be0_wXw0J!YK$V{;yQw0my$Y#F@yevA3?<!$wh_s^X#_Z@LpiJn%Ph380J8)RFlRE8q<XS`)W>CunljLv(jZy6u&!tjkZBF)w3D!!^8F<Fb=UT>CcdxnR)mMTGE!7m3Bbgh@|Nuo7n1PnK_*KotkTcPx>XUchw+((a!L|Djbr9w1XYN*zSIPOt2~TOTLzR4cd(5Ub2;BDFb@U7KP<m^OxjT>_iPp636KtUIsq^fzl;e4Y4F?OqedkY;B?P?2xI5V$kXq-6%t3lH$okik%@#@ul0_WJ*c@mn$jR$1d+)v*n3jGpHo>lC2CLGZ#l)~-jcfax}^X{>sO2@Tmv)5<@(sZ7G&q{7<$a<=B~s-DGYs2);RiGI2ET=)K~QH<4zOU5wn2T5{it%M}27?6_A)xi`bTvJnxT{fRs2eRgIQY)otzse=^1E!-TTh+X#RC3&MIk?DEbn1BaLX>DXyx96|tXnM`tT7_91i_TTUnB^`MJfO4b$RNA{l+hc%7P?aP>?;wZ*3vT;g>d3J=wUdDakkh%d6@O23s^;X4E8l#60wI-0Le9PF6BidcmE85I(MsME;hkGD&c#Rp$E%|xb#~sB!ZpKT4L8f}TyMLt=?~Q04O$_)I$}VdxWBNXPB~XL%n@0WJ0e8gn=?ilsId)Vi58FzT-qpWqqp)b`6iK?k8~w!Asn4JjJ1%0Zh$9)an)kbyb#^-KzTD0Q0G~QEd2!4zS_>lqvommw06Qdo(By7cc`W|JbZ_wBnXBzZJ3u9$2NOOq=vBR!>R8_+X$xb9)`YBPpzf=MGQ!?06&W9;9)e0W`D7GCIN0z($m@ytxO+gS%30!8aP79#VfPpSkI^A^z;OFE$L7^I$`!`x|nEP25|dFl$H+C*=nVIq0*SnxFXzS0hmCx6pbq$0%Y8R02{l%@>o>KK&YJk(#A>!w%GZl>$IwefgROk*2P%flL|tQSu>DIJTag|22ze?lKb*<mPf1)M8~_V_=|4lVKSv^S)|1ihTK@pjU$gsX#I+hBQsoS^(6iw#uFhDW~%M19}UaNj{`V82r<0~YD^2s$s2t;S`rTv1du<JGpuk%!r$o>65s>o>h_(O3X7iWUvFhhDOz<t*KL%1uy8BYHn!_-Z03ZFgbidIXN>^~l<WrgoSpw&HETDk`me12)z@irVvH73_6U?`S~}-Yu^E@=brHgAzi)J)39RXnv7+c*He`ce^3Rkg=Wf7*3+PCY*z8)mPfk2X1T#peq!StCJJMH46clw5sH}~NUl@Dqlfnd|FrfDJN!9>}nn3o`cbKpIc-6Mh(5t^>`V6{Q5-mTN;Sgyj8ajBxF#5xWhp1B&pZjR}D&7A#7PT`(zo!3sTMal!F}<1tzBS>DEENQ4@HgBr7@ZjGP-zU*JbpV*xl!P<cG9^4grcqMC1QxsWZQ&g*8yUxpn=qhyB&C@)FomH0#M4`YLdTVuB0aEOyRVN($wmv8>_7|_rSoFir3{*GpSauG&hWniU~%B1Nm`wA^h0=u(&A0I~12Rz)eoEEw9Twdd%|wx}#|HGuMMOT=_ml0}k*rQtryCK--x&GIQ3(V1t5vzWNO6Lu~f;46IOJKVb$l1v#BUtSqsQVmGTTzVQOlgHz@U7`taT`4<t1v)aQW5EfttCgC81xPFG(ZVRI`1zDT8F)Em_{YHJlL^A$VlTk3N=r(+AFlgfc?9p~(;nzKVa3z`~_Ho?f_FR6F3<dBVrd_6@CML1{QUsQ@eat)Pfu^g~J!1k;lZeO$z5Ew@w9C~kd&Gr{U>J!Cx!BTXwr5F&`k)U&J1T)howtNPwep6`$f5p4^DfP!f->Q4+`FYR@c)n^!g&lZKGKPuT9K{?@HZg^?Fpmcr(!*=a0$J46cixR+hnhQf+{X~V^%Mz7%}cQcX!tyO>Ns@Gvo8aPKyn!wL~z?qAOPyfAe%~9A}T^6m=p5;8Io{5L~bLPe1(K$4jo9iM7rJasWk8&FDaCNhtHofu+Z{#YAW#an>!Y>kTd-tPX3vjq;D0<4__cR$|aXzYBOX;T#4KPj%%EtW&hTqGAuHkb7bFQp@8|_}vxm!Wy|xz)S~Kv-T!rGpYK%P$)488N>&JVP<QFdrM|iu$8cGY@h|4n1{od!N5{zjUy{pIoI>_q*(^>j8f;@+P!<)rWG|21-j_>%>_Nun5kN1l`i|oVF`aV*1@_*k)z36vToo6!ZXlhCDKkU-Mh1ZAy81qTPlDQGfqH^3jAyU+m>06Bdj_=-C!;TTS^ra86d(XH1JJAUT5;GU0i{8I4=O*dzLK=7mNcrmTNd#|LUVGt0(=CB<Kxf_c%yfVd-Ap*CguP)VAld0v}mDl7?7T<Rcy=0Qo5GxVKz7Pdkm4Tp`esMeO+!01&pv@3*rS4gAw6vgJ3=jDcj{*AVE*y#^pX*pL3Ar_Dh78<M!%Br$sMDj++S!6x15>rov8tVPyt#&dCf5Yo2I%158ytLL~^E&lRniGMxXQ^%LNA3g|CtRg0Sxtw?$sSpP~C#KNouseQE4;ik2uk@hKZR(hH^3@?#<RzPO4MH>QEsx`K_j}TVAZZG9EvC|4EVsgNAo|{Eg1V4_@x}etoIsBKfw$<@n?WZh%n=34Fu9dPo+lI^9EHD*TrY-VDy?viM<M`<n1S_Fiq$Q>=)A?ekqX1co`Q*PvGQ1<Z8=idHGR}yQF>nF+J7j&1@WrPFz$K+15Qhrq>pqkv_{HR|1$FS)9=`%Tb{PAS5(+p<xuDGzUkbGk_O|v2cNtz6=F`<XhK`qdLKdfQw|NJ05bO7j4rZz6AD&qo4bydr=~>ofXw0fe`xsyQIAB-6TlIr*T^z!-vTvsexebehEK+N3OM9{Yh2{KiIq8*%hnL2rm8e@2wB$UI|22kiYSBCgIr|kPDia8s6D{A7kT3-QTIYh#k}4PaMRaRVxY0+|5~H@N?Fc=W<rgP@|pV@Gc;jJ&%2KQN>;i?$F8NmJZ3OR1)Op3kU9?r_~h*4>A6_4ENX<I4#%n-g67up#qNdci`vzn$yO~zs-f(^B*y%n89rcOD`jv0NII3r%$(?4nDUML8M+CP5*QB!7{WrajJ<5!XubfHvr4Qr#Tlr_YaF&Ha}?F%m9;YoT`Xf9+{Z}<HZ5IAEuPJm)}=$E5LmtM8hfxypw6)rn|vQQ>Bq#RUg<ZwMs`|dMd`~wi6knK*>ZtQ#|}SN${FETfgmp{?=lTYuQs924Y%%+@1th7c%>a(H~eu*T|OvSxwK!b8bemutin>-Cl#s$d-Yt#lX}}0zr}A|07UJ|C})aq4SFHLn-xg(D=ReaYYKvqi-j6CWQ&dqrjep_n&N>%=BW)2934w&5}h0&>v#^Gb@|R|;vIo9Pwl)Zv`@M`rj&}*L)K<T@2P_B0Tg0*bEKktwes2?O2jcY$6XiBW26<^u4$oSv!pE*A&Ojl<Z0ezf2<;wJ|7OCZ*{<l6ZUJ#P@?ClXFvw6yt6s!K{YHq9rcOV4R0VIgJ#5<2?tI&7psPk!$zke0oFe@-ds&k=NR_frNCxz)|k;=PZg7O4RB7xCEY^qPd1YOC&{NIPC0gt@?{cf6n@QpH_AcSMgS@~{frKU@eoAPs>5KpD>ue36X?bfDz9cG&wt`$Q@w(xdrNkCk@a~>3hp?oG5@!F{hAg~ReTgSpuy7)_2aIJvYFmNwdK>WL0Kzg%f_ks@ViVB)>F<!R&<)#>O@E9N3cy*W!MIQsENARTgiro7pk)uuw5T$dyo}GU2u(2_c%WPMjX73Z_CLMo#y5*=j#N!67P(;gwO|z`-<Rkn{pdDH-h!B%s8JNCLv*Gt2g3`LrM{_(Nq>$6S;f>^8AD^*w<(2L<nI%oey3F#5mnKyuaaZ`;-usV<}~yu+w!De^x%z+}k|F%8e6RqFSz?DBJ(4%p=DizmtVAf(|X<Pumbvc%5Xg$zcPMtSv+ymB$PC9*n0O@L%cTD}-8x*eVb=;Og7pOmZUK)Z8(A;#0ANjXdjU-K||m;!AuGkOC_b`wTG6b?{ueYdNYz!b@d%JO75NF*h+Zta2rIfJ>_xb0H2O;2Vz^$BB*<ZzgYnetghA*51y9y_da{qMw+G--)>B&(_fH?b`6zwCzaVtWH>RQyRkk?H>iZgxsnZ1$iTsf*V!;dItubR8LkZ(Zr1LcJyZx;oIgOo$8mY@hILj-M0iB8SNox2eSaStOs@yHHR+fugUr2YO<~!6q;cN5hTdNLs0A<*{;vqr?~=%PH5wi7PdYP2+9g|!~k(dF&e+&>(b?gM8VlYF9w6lE#L=8A9+u8q==hPr5TplWFIlyrlnB9Ho{|&p?^Yo5<~hArCc+Lks~ZgHe-jQ`~YzpsS>t`Hs)4X?utk!UmbNcY7Rrxc}Cmiuqe0}_!)AD(W9`B=#LQSl^#>o-pGrTRE-xIQjGl|{w;{$jfzv#UMIa~YY-SO`HDiM2da_gXgfhV72rs0CPg=!x}9Wim<*XNxUO=x;Yo#i$8<v0&d2k73p~1lCJb7<X&;xo6JV@pYM?+jU|^Gh9B8N|u#Z;+d}=8=$Hd6qr$OV8W&?<3M)_lGSfagFo4G~bkGN-V)~>&o`$bh_to71g-oMR{ecr|x=n!&J#Neh8m?Pyl;kmfaTR-jivTwy<-JY2-ws!ht{?l;YQ~6*Uy&SVeDSrnC42L~gwBqc4wuAWfyvtZAX#w36bkN<Ni4~K^P4_vy3Lp7pXiFl2yU+@9fE6JSI6p&b_}KWfz{8e7budW_12U!fYeWw$58R=ZSagpc%YMUhqSq!1!Wr~nm#O;{pVp=MzAJF??JL<EgJZ%VMSY)W8LVyI(n~(?EklGrDCl0il{a@IKnU!O-tvq}jmM)0f-36c<ToxAL@Xh7pIU6yPD&c$k|ZnRWZqCvvjI|qk{OA(-_D90A$el`m=CfZ@K>f_)|!R23A(u_JyeNf!z&@P!GBJHeYgj+#;{hlMu1x#9WAGf98nZKx@07fNOQ)uUJRf-NW8@491=}{cwUCoz>3xr3yA7Q`yhI+JSW*|iZe&DdpH|mPOma!Xumyau}}6qX553b+k5S?;6U+aC#^KDlQckYA#W)&J#}4Zci1l_)5Jp>r(sjsi(tI8&7HQ%#=mNO;Pw@HeULo>^IVeC31Y{X-WMIp1qExC6ajZZX{IFaIK~{uVq=YSI@7~doQUdrKze)53_&gh<S1PaP|Q8>u)v)i3&&@l{(4*eH9{fQfglD1#gP00mAx>7_^?$>>UYqGvFSCY-g6{7#dfmw8!{%u(E^K(0s1@F!1Oh$aP#?p?;SuvJ-On;4FLv8%+}up?0Lv8M5CA?8raTL-+faRcr2Lt%(QY$Du9v;(^S1I>t*!Kr=re*k(HNNfC2|~3l(8m+6tWQai3E9P}mR-LOD0YjIHY`)v)I1R)*@9AVq~MLM#pqbxA9`b*6-YiqPwhUv>j5*+BIDIPPc_>gm&Ru!{lDK?f2{?|pjaQAoB8Tr21i7uK5AM^2yVkRRC(>#{>P6ePZdkm<wXiA|2;zZxh>)<wHLw^8=ztQHW)3}d=VILX`R?1n8JXAabk^+xY<0p&x=jB9bvoseF|FM~TN&B8|vGdyWo=%P@z0I=59GzZEUM-me^@r>79Yp^)+Z0fbvdr2NaQjR6@8;ObdRBA`1p`5O%sb%xj?gk7?g~T$VtQv43+26>d)jJ)nBI)3DVuedub!?g;^N6#6q7{vgQ@!S+63#8+l0{-m!j<X_=5DueNyS=d=3J%SKl@qE>z3LG<DP9{^j|;f(uP2ru;G|R!-|Iuo<xTppqXI;^|1xcMTOYr3+gIJ?e(W^f^yReFtemj!ZLY#-pwL<M{O&cK}%83PY)3CY05Fo-9S`tybq#QZecCPoa>{G(8jlZXo4PaKKHvesfzH>@9E)=LrHwu(b@=ex%JT9&839Er53<XYWVd$hMS_Vpq69-%jHntFv%LgMA1oP9>aKFy{~>1b%CULC<S&N0&K=%g`H`4EEXAY+AX=!uHko<TNb*z_l$kI)Lm1d0AMR@Q~U%qGxO3Zge@DaG|kcH><^X8EaubxjlbuHS-G&K4*Gxh88AEFLp>e#MbiX2<4M^Gxaxfk2MPLBWH^?AiqL;ok^E^9pu~Ze4F@!=MM2RXPxhynOr;2^OclJHJh#bEmjbp=&v0*Sh{)_IU!AWPjmYj_MVA|G(LLf*8=)_h`>&BpJ&NWS+mpSkj%)5f|EIL5xn425I>SL<E~Kn6Hie4FT`P-=sZvX&YD<73Y2&n9LlcoF0rpY(_O`A{Pd4#SbHO-2=IYxWv0JN8<1bfBLOAvjw6almU5o2v{*>69xb8DktZ9k;E0tb}0;$gK>4+Xf<=u4tdPI2LxDuPS_y<*0-G9ilY*q!z5v<}j^d(1#v(`}{L54tYHYnT0iA(Dkp-Y^Da2y?!>#QqSp7kTTCAE1oE;B~iQGuZ8a&E1yo;&!<=T#@TFfBtN+fG{tU>~+`wQ{gPB$wOW=<pm2wn80w`SlpkPn&HAH^U>cz<WV+F*fZMaRp1BTB{5zSC|>O4HP>utINlZ5}Z(9V`lu?MB<}bU^*|?yHb40;%zXyi{R<PDgmaJZ1Xpg?L#P5W&5x!IV>qM|E;sFd-_J{p$IF5Ob+8Trvl9lF;z@hc3x;$V5d>oZ+Ou=aQbUGQvMUnRGU12;%(xdq@ik4oA0~t1XI+gYMi1Vq-FWc6Q>);*T5`1{A^*MNu7cm5~tS{wn?*v!XaWsE0aTm7!*ih^8wk)1o(3&w#Qh?;($phP%@58R7iyz@Owo)n%bGw?twLgm?CUImx{+`X&@~shhIxe7wP5y35h<0Gp1m42h<nV_3f?(PJ;3A5O9w_7H|bT^%59XdA*22(ub@r^ej)`2e0|G07%1KlV!mDGI7)74gAwErD?4VN%xI`j|=dhhcA;M8AFM2Jf4vCg**2PS1zv?J}Db6VW8PIF#MHh8*u;Vxds?u1e_7Zi2?;eV51D-e$*Zo6l{)8o-ZB-J{O9hrDPx?WO_tr&7-V7m>T8OhG<-uUM7=+#NLeC**6UbupCN<$SgN$YiFa@!HWZPCuUc@O2HVZlV~noi->l`mvO0+GDnwxWdTYFZ38nD&txarIe3d0!$F-FJQWUoI^i87+`66cthe$hw-pkm!>I)Zb_|jNL~bIACJm)cRBJsx>;Q&G(}DU5Cx-!WC|(|;VYh0`$N?OaAeHrld(zSihKGVJs*5O<^lm5Oju-2?TV?-M)3IT*YWSlX0j3+r_=Q*1uA)Wwh(4qW!Pk|5zz-$9OM~CH#9&|HBS{cMvw;PA6z$v3cNEky?+%{h@v>|cI4s*5k={C~-B;XI@_jbKxDZyz5!pGOjMF*V$bpi{<~&&`PIY$}RZWp)1@34=GBz~QFIi1>3uV~p*R;S@2{&b>aUMy|#q;T7D0FCy{<|_;J^%caUKGqnh<LzP_3$Q`&k*z}yE;0F?7ol6M<oczsJ;03wqm%%CZ6tBc5#SI6oK2O#!bvDmN)QFnmTUhA|ms<wIrSyMKmn`73WYu#muZGkN9tA5n%}EA3nKFxZbs1Z{^Noe);-=4qpgutC!Zx!2}4|a9w@8$8EdAK>DfJk%!;*%Idr*mO%+rsPpCt5f)V=4Em5Vyu!3qe+#?AXo*-F5a}9?+hc0-ZGt!p4sgBP2(5Y`d@r%{{K%*`IPH&%LoNrL6Qi$mvX|~H+9&MAp&J{41n${oAz}x~tfz1cLzMd-QeM;Bg2QR)M?ymoQ0(8!9Mxt*j$0dKhVV{~6i1P1aHmnZi8Gp_^ff4(r3}RUgGi%4CZw}c=5UOxajwpq75F?<=d1nVodw9SgILcxi|F$)le*?y^+st*V-(Bv*R@58(XiLpmayK?VM$@j?LpdWxH)(x*0d*AzV?oQiL|;XgCv%9;$`E9#oDh7&Yc1xx5Z_uM;*+^c6KRQEyci6Y%fqgG^I;K%WYo5xIiiz1P`K&%zS}{K1YUjdTkv^X013gTw3uHdvJp>gzS9Ab}`Z32CV<zSoIEy7l<A_UsVdg_DD`O@Vl5lV5#FwF0Zy>3O)s_WjVnNv`Cz2mDe+W9pFv0_Pfnkn_SewY?v#mf)kLn1n@H0VRfbLydX3Fo~Lz)u)~}gUvu;TgT(<Z)VQRZk}LnIk)IAkpQ8j3BEBGZ?z0y%@qn=gX8_HN9np0DgG|H*pG3cA!+*{3GCs6nRn$OOgVpf~9#+mgACb3pNgWEm)z^b%FyxQ+oz!EE%#ezSRy<Kdl3&|bN<S#OYnWGm!~ds*e#B!iHzv8My~$40wyv#;y7hGoRz9I<2Vn~IiyaBX2z541jg1+DR1C60W4Fwl-e_;rC+LXF=ZgYAd~+1h&@b&Yb|b&4miuA80)QkdZw+#VQ%S&fJyYjY5B=4~LAO4)r7Vxqls-CtpBxbNK%-*73+eiW^?(=)h*3qE9oR)A;y8cHv9`&$llVe@KL-;599`4JC7D(-Y{@~56WiZ))Cf#6*)<>%Du#B61FiI9z;hoE#~$dNi@3f7=q%=L`aUQLgU+<l31q}zCV7=K3Mdv$UIXkCEvxiNj{^K=>Ye82T0)neSAPkM<$Pn&sU5aP@k;6fNGZs^pCm%#*jkzY78sKC^V<8$D`(S;_K@@f>S9lQtuvDCluPtTc39?dq9SH*>Gp>7U2#~ty&evPU&dk|G9ikr0(7VY4k6Qar}*^bw6|Z{<ZsZUbXdeStxvEE%!-6RMm$)>Xx8?Hk6#0Sn3j5_rGggS4B6>Y69p_S79A0p-S|WU_sQ3r&{U7Nx$==i!tMuI$MY=AhlkDO1{xwHr!eOlEN2Wjg0b4MLwOtP9U_s0RL#^71UbAVN(aIy+cp{)eE?B8Xb9RPHM<ZQV)Pjq#e?2R{f;DhBp9SwdxF?!{nzZ@8Nh-7RV|p&pqTXFbW}1<5wK<YPj>hfC#S#Qw^K#%TWx%}!<{;fcvzs&8+Ym$Ik3_-ho9u5+os|IfF#%hpMg||qPsm6MEP7a%vH^kcsLgAh1{jIE%jya`45aw^&Bf29pSf|kxG9v?>xU<Z6LKI?$kM^Ja~F9l1OFQr){#}g@&|Gpb*M$7W}|=Ix_%44#5p)E{ZU2k$D};8QmmRGP2zeG-+JEEdQS1gV9o`*G1M9m6Y=e{;rk-bwL%an+s;ev;L>#JN>%U$u%4YV@8vnc&9UBDzBmwgvN@#ksr3XRo>Knm&QzC#nkmGP5Y9|zxX2XBRGNz$RnsksWHuM6KaBV9<|)~{dmk#psO`QX{Lg<i;h<#=0upU4=<g&jdPM8)6*uJM1z~{7zr~%EiVJxq)lI5+V`!<M~<Q1$Y@r0FX@QD!nC1CTGMOpdF7=uv`2VQ91m&U)a|7sH(4-cKy~Y~M$R&1npj@U|4AlNZl1z8h#zI&!B_ekB8IbuYQk1-cAviZO2txP>g29kJ!0=dF&Huelyky>nZ<x+XGUwEK9Mk%NOT<GJm+{?mXPKo>zHQ&UmyoIUXh+$AST}bMM7>(jx>Wfpv&}B2#$vP0RtZG6Pu=K1_Hqmqgj>7V->N(EJo?2Su2fjSlhRsZHnXKcjgvo>z?vVE=o#-e*ptqC<c5)ni3G5w_y9iz=PycV;j<aTk^NBl^B6?si_u|rnVh)3HDht5%q}9mUYg-w>529C*dLno~;cot>0Umx0z#12wRTHK?l8La9gGHLSiJ2T%=lI0d0RR#cR639i(ia?V!f<-dTlpRvYhfhXlfB06cZW1N4*(AMM4B{A3xW`m|Nbe_vsUAO=4Po<(3AQo?LeX<6$2b0sX4NjT68r1dG9Ia-{D@;g)39`lkt_KJJMSN7B2JQ%{RmG#Suq{eDqZGcBwn$FDr>;RJ3YtVBg&7~!Q!8L3kAYs2P(!~!s%9)|OZ;^FZDUJajTsQ(TGU<kj^2b$Lf_~<y-7ra`a9hQv^KQ1JvAh7`7rqNy+XnzdyXVgqe(#q_s!Q(8TS-d#cQZSd#60Mcp%zS_lc{)3F@&kF3a+ME(giz-rQ|64&NhKc(@r3xQOfU?$5Ostdc|811Uwh}mX8m1Iy4aC52XB>`BlG$L3iueHl2gVf;1I=PGgK2f-Nxmg27+;2?$ketZLXS34C0%$0jMh=ZWr4qsFB6&NsH0kI96M6<<e>P*Y`n7wtTU`t-u-fx6AN_H|@`(}VDcjchut)BPtLwAApg7?st5Lq*4=KpD#*GCha4<cY;hzTDH|s8_5i>l}a-xXPZU0A1ieYE4<bP*~LK$^>ms+4IScEVW_NA<x5xL#vQ)v&Zthoceo0GKUB(ByJ=)_#hc>r1`G-w|1#9G~kg6@q`Mfc8m;qRWCC$q*lfXIcj9h>Z`c>m*ITuJ@Ejj#R>w5X|XzJYA!cv-zhR>J+jc6KwL^K%X<<AeNC$#;~BNYlBPeaoGb`^mc@jFFz7StajuRr2lJJmy=4gc@GOHqHUHV=)16Il3N>kqF5QnU2=PN{B|yVRyWBYl(Pcbn@1(yZ#OFE!yD8xF@S*~N13ZfBW`->P?A@jZVjP^@&r0Ckz3Yq*oU690qh7i}C%w{Ujs~UMFF8l>R1E}*@k}2i-g$T!=E64?Q*_*H@kq-!$5X8TWF(Gk$xIlpGH-EKzGg^yl?RqoC0L_Su{e!0k_(vI_y05D7Fd$y?eV4f<fcj|;wSZcAM{ah|8|_q<qyXl<TEd3*|w&1v11(n)C7|Vi1T*%qEu#}M3tG4-w{CwhMFgZW>LG<u+hqy&wAMcrbn%iEfdQ|L`st^B*_Y@$gY!*<+)$*|Me=P(i)vLAR%0+h7x54bT4}8wU^cH)H6m9dy@oS|7tHYzx7R2v}%n$T!d;ZzGLzL8oCuMB>Yy1stCk>2@%8;q$3WjdPX5wiuB*N*W|8prM{t6he~{k7E}07k;5_6l{1NZe;ESab*m2?#d653)lL)fHU!<~-yT132y(z+(hx`fAk)<iW_0o`ttHz!(nX+rwtm^(3A&+Wuz5KMZdq$SXk{_EePB`}^Hw_(KD)etKZ88H<A}(B(LjfyVovh=wLYkfU3{8kJS*`)xufqI1ol~(@Xv0eInIt%7;J)Va1<zUbDw(U9xZB#IlXaflKvjN&<`A6E~%mv!}-iz5JR!vk+Y$VXdY8=K*JF3PLg5c)PQYp_KfkO65U63e*6Ok-E_NY%@Fbh5Mv68TI-PCauA1^tdo`|PK}B%%g@WhP6(nIjJP7|X^Q(mJp(i<Ag;6YhC!5HgDYXgQp-WGCl?e_dm(xasmLR((?@&qS#j{dSQJfGt)Go5Ox26jWg-9zw_vExT&c{6;_p)Qnnxam`cM)6EG*qnigu2nheR|aJL<dZcYa*Z8HL|$)HKEHgM3+hAoFp?gCu4u<3g%4<<hkR0Tx{5bR`-z*g9?RTVB%BjjY7<gQA_|6yziXcE=zU6qgCNIPh9<F%u3>PRtxJ6G}TA6AUw9H1x;i+?;qrf@(X}IEAT;QUe@_N%B@6)+}{7D9AWfdAFEW;h0P&1l*>)CiisaTOIMQyO775tcQj(IeD5Jp5JL<8@h{+`Zyb$ZZ$x4zMu6ouF!J)3plRuVzCqM=_yE<pyqKVx&hN}8KK>IJ|O|sMpT5_!c2g75zx_ibk3?~f5}hurv!xCVn@~{gom)MBlG5t@}obsxjM()3$r`w@#**ty!kHKE1#@>v9I}3r*T@IgyN@>%m}O*Kr0sF7*vZg9rkU?(zgCFqIz^ZSUyP^M73!bj>2XO&24atCRa_ald>eRavQzQ!XL~;bBje~NRhI$1`45l8TLd%)w`_t5v@qZrNL`OMivqd?_hBaO=<m4gs3pGtR-<3blCnWo;gQ2IJ5Cn#7wc|ft5?!)&~nwd(}w%3<-#Y8j;AKIAn${m|T>gP~vn(gHO$9FO!PYxLK#9w&`Y^=8R^S+jxSp85o&%Fm+L=PE4&u4P;FMc3)G{8_VzWF)^d|Rgn2KLGQQ(Ul~?2Oj^nO1M>;A>FUtg&$B3dq<Etz`5Y!5t?M4bVNql*X!D7I%Sk*owTyw8Yxzys0<9LGAy9nMYq>PD7ObsAteh!jVQx7P<T+o-E1eBKhriFJZ63hB4nY+e`|kYtQG~bFl}g`EMYbl`Zvn-1HEyVEX}CSwf=9V<)gDWzeE&)ZSRW3FqG64pmRE_P_y>Dx>0h_H&8sV9IVD?$(~@$oSgkku40NCP+dDU#9`OKy%FGvrw=_}qe8SD#+Z~Cq1IRA(>c3Svf{%TZ@MjqTVNk?=u0AG(D%o|y&p<9tkTY>Gykr_dSz(+poX#ZU3A-D{#YvtpiB`|3JG#qU@{oK;2sr>ac+In^%`=1R#(cEpoTIE9BWh^kS72Xbni55<UbPgjilxBfheL5~+5We2oI*BzEbNg18RU>R!irY+kM_Jb)8K-`(kokHk_5^|@25)hbiRq+u=HrN)Vjl}xReiqZT^4V0;sANj+BQ2MLQE(DWaeUEhS^-1qE8_=wIk8t4UEB_peM0P#e6z&Dys*@qEo@8~yCk3Y>UmKIAnwo_OJiElPrPrr^p91TYX;3tr~<t!4rj3&HdP47d%QHMBH@3kfMOA;lvb>O)D^kYg1~C3+_Qj)+a|&Jx7z%BQ+Rw5i_{s=Cw?DeoUC{e@CUtF?z^tz?qLM$qitdERHPSP-1N2CJ=E&kLcSV?*<!lrB<@-*DFWO-DMX($GC+HCnUEBw`J6LHxqIQiCC#q!YBIT|B1y(qd0IisA1E()I@mt^3|~Zn3uf?NOmR>cXMt$TUKyIPctRCNiOWy+o=pcvs~h7AqQkedcDhV19(3jNF9&%(ef9u459jH2^EeIE)lbIpeJ=<kn?6n;X^k@{UGvH;>^%o34t^1uOb7>aO^Z$5<EbP!oBXwd@9KAl}yL2{TsS7Zk*%bb=(-@9&;@1jS*Srs`y5Opd>Z**XFj7h_m($1v(1q<F+(R>e<fou=>TheqFF1Y?Rw<h&iN;on_M{tgyP_Ch)NKJIQbktPHwWn<i)PR}_To5^DMnX@*l35QTN=`s01DIid#lY`&ZR^w%nGJdEJ2igY&U%HcUdYLfY<K%!rR6}aS-=kh^FbF-hw{tUmeWcz1ntGoXhl28BLdAItCc+&G?g%GI*tej%;liFzy<kB0ZD5t<`^}Pd-hU|Y-5(7nA)*#)xJTk{>0Esl4b!OdbH;;xbJNoK#g<A+JOBrKpTveoX|99iWD$eMmPOCM;eE9ozZq1;FWc14pk}QV_O~sJc!go98`)+!`b?Y+68x0pdOME%Iz81mUy}{6u-#GYMGHhJx|%47d3Q4nFbp8NInp8r{4kRgz9Lfr>)iR;9{<&)w{q<pgV(%CDlBf?!z<{IT|5Ai*Bn__%el(f<|}%K9fs%EG)b(}Ja++N1BCoYE64ov!M!*PjQAqPI%a8s(~ErbM%4#9x34w7Y*Qm~?(;8$5;jG<>_%c^M2JIf(O(nafvDoH<r64F50v{vL<^xm2?T95w{@(+BLIrv^z=t8X(3_h!~(KbhOoNP#dRqFl2AODYk8`ZP{u0KL)ngrV18wx@1({+pYxUDvN5k(R%QV^xTp@%Xe%rZG;WP!4}5_$OW+_(wqU}GTDCb0wnc*8X{vjPv);ukVfBcT6<G9s?K1B1(v~C)pt1u{xGmd`Txg`}yzdNdX~Ujd$21z~U(&E6o)^sl;k9ufHNRM?#JT1AsEYR%=O8$Q>(-SHWfmLP3L5^r8*hZqU%Pq{MJ@0qE7nd+=7E~ABVdU5i2E}m3$u3fsz${&F3r&^M?_uTU_2!@Vujmql_^uu!1@fGdff)TVFqAib$6?b9ihF@<vjwQNZjA`@WJtQDd<>0P%#}dIMI=qj&S(9K60h3YQP_Mddl3injv0S<^NC!d4Bkkyt(qlQ!d9*9KAgqZ5fVr&?=8?%!KjYvC4))cc|lvEms*zxKk;mKho8N(&FPp9S)8-+`EYt`yHx@H?h;7;$v0~q)B+is2W5+w^yh=Mw5M;>z;07P_F(sp#5rukHWo4t^2Cov%uh@KbN>q5A08sjtdZx{wD`~>|XC8mtyTNG$$nwOe9lzeRSs&lp{e<JI23Xm}6oL)MkY%3zd&VVnfH!Hzufd2SK=zkg6VUj!QPObY`XXWzJ}(AfAgkR_FLUx7e+^z8dImTEF+&!C8VmrAa$2R|7K+o&D9)lZrkf>?TglR%rFd#7&xI?I<AI+R>jDstsC`GBUh=6w)I$a~Zs|f2!ep{GT!$Un*u_F3AFEVaVFYJ%(``Ci4>FfRzVT5V6~af(Mcj6+^e*Qzgm69I_$e42{{Ea<mp-;!&lAKYW@U+ElX^x*JP>X!2~T-xn8HvKebK>>Wzcw98_bRL<`SDlwq4UJEku3^rJ}s1tv!QmeL_;Wp!&U6kIwLPin=V5c1uz>6`*8VIj2*dRB(ClXb}*|9;iI#a4mD#C{36uEeP%b2JoCoETzo2CFXiBfKHTS|owMlbY9=?e=2YA{el$(+oTN+jFEfVQK+E9W>&ufDypx)ot8yerIN>vdJRYuYr+H~12sFCQk<M;0%Ohm|Z5FpH4-X}qeeu{s^9Vm1TmUy>e;e^4Ghyn@6FeX99`KKNnAJ)^}$2e5`v^&B=J=f96ebVOo=z5R%Qs=g1*)rm9}Y|t#o77_E-lX?uc_W}RA{e<W^4-<W6X7iayPPBq}3U=>dx^Y*kw1YQhTrxoAb%87qm76|IwtcfDKZeiQl<J5ZnWwwlXfb<`*nrqxDd_UU?jsxpE=__h)01ExFYMSOA1FV1{^9xI3cniUYG449K;ezyfB?Z&G!8B^EiOlJdaxwv(_f(u!r)UCN0L~>KF}=l0>mz9U#eTEcsB?=#9E-2X;H%`dau(v*8d4&pZ*}gQ14Qmv%KIv*dPfm`$~3R(0WSs??70-yX9czXOUP|$jc9JT%?=0$B=C_RYY3mmhD|+e!l{(?}G>b2x+k1K(!}uLHq<l>r6T4bC-4nStG6@;3&HBD1)mr7!@EB8CVdi_|b!>5J_54`vA!UZ5nd3W@B{k>w{w+#FC1)GDC$PJK6B*)qd^Iw_}=;9t)`3G`S!~HwZTM?xH6!3aiGsTYB+r9ON)zM0#dk8vHUQ#}CwnS7FYJZ9L3CHPSik*6_rwe`Lw@Y=A0I-`B}_)JZiZP<uE)vyDYq>kQ2uioYVA;}Fr3;F=tdx|iwFdo~9Uk6D8+{I);Vqb1!|wx4lyZO-t;CWH>~Cr!DfBKd#?M!9lrA;-QuadGzBZbnRQF$=d?Q<WOzMVg)|dm;e#ZS8+2hkK<!tv3FQ!#R}AeBStk`@+6}iQQ0yW@>J}EpE2mHW`<+%*|!$QOLE>nxAqqq-_+IcPHyPk6ixM{yBi%7eKM@LIZCJ2+#N#=(SDz)toldWKC-Tq)8{Gt+RhbKc1W(#4mou`rW?@0Rx3E2>(M;Lo`Cq6AYWG3zskZNtH1S?C@;@D{IeMZq=V3l!IUCRed+z;ie9_!T%JS%+*^4-{7#4q@`#Fqk?hF%d(DBA0UKsk<^b>;t2&@+~c-~eRV{zKgT_|gX#U^jD0m1#2rY9gw)2KH55W^@Td1sYjH|=<8~!d@~0|@UcLNrW@~VUX^K|9w+KyYFXs=6Y4%<RTI}cqyG~$ZsG%`}qXrZfuUG`VIFw8m3xC$>Q*&}G5W75^wzRA+TL*S8e%Ae<<695poP)F)RJE3Jo3_QQ(q*>sDp*GueDcWigD(D~Yp_VO9`y%1$7`aO%EU6G?9cxCQ-b(l8FKv#TDVsd)G#=th==2lIvCAdwbTS4*rUbPvh$(x8*+|X88L#`S~XpFRN$w`2%3Nu4q)JbjW-QCsAEPeG62wl6#`4l5bDF>feFLrFijpC0MR2LjX`K-1UmmH2BFB5NOhAUxkTBfB=cjoBh4D|bKgnu2zCx25XWHk*Ocl7$)~ca&_yxJPSn=Rguwb1KZLZ~mPu|^*#FiwNb6n~&FV_762K#|uL+MU$#|rywh9}SBg%Qi&ID;#Deed`#*lGp8EVWsr-zV?bX3Bb0CR-{NOZ-Lx8RGuPjzaUB?@gEa=HbS<I%ty<F3N<r)A;4a*~&)H9MB&<-M>(Fy)@AhwW>gET?GBbL}9yP!(b>z><ajGk6dlT+ldztFi_lashb^s>wF-j!;uaA5<1dQe$f;IuNggrAYC2@nk5GzJE7q@TF7P9>@KqGN%-vU17oAh36N3%OV&Y`jTKF^&zIusBPe@42hQG#1II}hOt&qcv56CIiNX8zCRWecAd}DV1m-6eJKwJ9D)u_as{bC0-{~98S@NPj<nXT07y`76sN^Py7i#qJ$f+dve-Z?%PdTGUJ_V2Y=C0phTBifS~n-KGfY9{7@-j<qCPK_U?~})i;4?AmKJKK!5f+-OC_{1iY@%#WKauG#;^tbr=nsZ5+}DwTNt&Irm4vw6zCM=)^5$T2lb3(U>)p0s>GVx^zf~-jNsOV&vso^2u8@xX@o{4LZ#obfpDz0Y-S7vD}JSH<AREi1}pFzQAVT>?y_}&RazwWU~2>wjpZio$v$Psurv>jX3fhXan*im!rtT)5&$FUk{|3kja;h6clVc*JMPMDnorG`>=Q8<9wyenz22pzT}ZKBG5rXwY}API2+UQ)l?f}xrER1+=sU*m@5zm`238CW+}ctPmLGWTF{%h-P&PYaBKPZq{|OufFr!_ZniK6a6I4SCj0>1#4jIu(gUp#DbT-~|o4|cRwTj4g;wU{Of%2sOr~YU|kMK>{WeP#6WDT#fgVxPHvRT{Ga-#)bVy<g4VbW4Ix(zbumfnf@D2KF=qfry;r9MKQeXO%XnSnH*iT25YrCBi(#N^K%Jq8hv%-d-dE~S=MhX&;3>>L-Vs>5)C-bqy}Olz;+|ERgGms^R5oMY_E>C;8N&bqx;3S{Dc7OW;S*`ic#GaxLP1rD$zP?X0ZV_a*gUVHyN#|*lF*Vy~ok7gLxhLvmk=(MZn!E2{>JgixbB~uUG)gTs^=uFadg08iyLXId!Qy}p!el(qg#AtGx*{Gc9wNHU{_(N6XaR(n`Uddy90-zv!koXS?a0~?UdXRucjhT6-DWFM1y-I~hGJ2%)07+KXhuI;6NK`l)NSPw*p`3E)AJ115=(Rj(LmJep!i@AiPlgSh8c3pU;m%<vCc<Q?QgEq0rO0lio(2RLQN_cg_hh)r+Je<Wk;9lRE{}(j_QdGG`E@jJvml!?!%VFg3t;MWq%%@Fu5#lomQ7MAnu==+7u6#(tTd}6M<pXBPz_TBXDcd=CYKys!UI9l%)0<}Y%1Y1K{`Ms=c=eiN_a|88VpZmR(lzP)pv!n;q+$L5Cj|<$x2;OkjItx^d<)+^r#!GHh$_CM0&?f1A#-UCf*gb&>aYF&WUyX>Xk)7()9B2Wd})gS&;okVm2R48yf~|l0HF#z()vlfJPyChDH_#V)J;{o5|9nuOg$CnJWN6T?dO+-ZVtM`qmZdd1ua0^((W5O1$=mq}2ve-OY3~=r}hH53aygc&sgQxv5a6F8BSU<m)Oeh)Bc@LC=AiA7R%XWpe(80ZuhS<dD-^l;|$kTbyJc?a2RW4q615sg4?8P~8iN*@mTFGNmXnjH=JDn27<Nuv*talNmu{*-dwo-KSYq=kMBKfpBY`?II5f8D<--<nNGYAaMfU@I(cK$6@+Ef~*1O;-!i~A@@O-lk=d;@gnTsQ`iH_WE-Zw;=<jfV0;5B+>Uf{+9&w})U!HKQ7c1>Bv^k+N&AZ^(?}VBK&Uo8Rk1^?ba#EyB-IgH-B9V#Fsh|005(gr!bI|(&;_=vpLXf7f)hnk$;`w^VGN8TwkpARE>K(brJeu!OXc^GPjEOpbB3cg-FzAs7#ExQfb%&J+C@E=8{CjlBytRMK;-iHN|5iflVs&PedNG%9DIagW4WsxXE(JB9mv--#|w8OXagq(XlV^0x#)&oz1($N8@GC|%5CzDaRtnp@v@nPAno|E*uyTHhnwcuu(*;*Os00sIbD~z=yV8oYB02=-r4W<Haad=ns@dcK1kRM_=%z)%kGN<ItZM~NA2Jb3*ZOd$|{JG-mJ{lL&1t>nFAy*EN?C53lgK-ZbO85Yz=``^t}4l2#2tASxhkjLt#H1y1Y{Iobn1)05%!vVu=J9uZ0+kAJz`U5Z3Y`+y7-d%M=Zg+FCwj6t)T7n&O?6x}-o4&8XY#manyMppt_VTgnkiHEKtHz5m1y49^n^-P-qlRW&W2!FF^tu--%EGnG?)4EQ4Kz6Tj=YVeQS;-H|xC#FpDOnG1-|3?Ct-2p7%+uR8lzIwJK5-9N?1px<V-LVu5RUnb?y5R}OEjI80xJvU~0Qn~Ccy7nbA*C@xs;H0dpzm%!pP*RhU1(t$sSB}#o(MU|o(S74P)Ne!-cokml%ugkX)1g%V5SZfkVknQZjVMKSkW!8$bgY#8y3zrO7jnI&E}_$0$y_r@8qh02}eo?w-OG(*O~M%g~HcgLTuM_#b~&|j2dm;WGc2$U}4_yn_lPZa^x6z-~Agg(J#flpMb+e&xmD?4%t`u84@p1r)6tK76<=X7ckM1-B$;qXayXSd|fImrgpf$nuer5p{F8Zq_V<y$#ExcSQ^XN=9<3h4Q+WRR7&B;sQV;-#IgXC#oFrM1h>Ti19WRe+c-r~*pb5L_9miM+D9X9CYDG#5@RP*Tt~Y^pwq<L2`vW_8P2H<#fVE63+G>)cwxuryqRE~LJei0=g77IvEUN+XMw_?piU{-k#$^OuwHA!)OkGg)?1p9EGS#Bdn=#_i>jtE*%}J`UzbX}xNDXWiN1Va--odvU?Ee64QzTS`%V4Yd^dBIqzV&9Qc7MvU|tLj%%kRjsNW+H4b?`pOH+W--a3WT7}CDNzSUYL&d{1kqz)AMjqr<OoQ$<%0=k8__65S6hY=k<(;fC^Dz<Tt=7x&Cxv7Tv!To|(mYw5~(B>BJWwP^<d!#jWAnGw))KsPO*+J9VNt?vJa4W?gw#z7(_75E4^kTraJIdPXG}k2Cf!l&L9JIuy-nilMk3j8^r1o69=1m#1TILz*{F@4x0)M-GE*ee>?&3B0w{l~<oe+-0KIn-SY{_=}1#Ez}P5_Wdx>Ko{Hvhl{43xv>F0ey8g%?8dp#$gOl-+!?Uh=*<>K#D_C%V^uKohpzm9q6I{ml`|x=w{N=iyQw11G>o3s4Yp)4Kmj`$PEn=&pKzkt+hASeUS=mi#i9an)`xA8mUj5YX;c5Te^*#9DYV?jk0_jS4q_9EdGBgZ-466#Z5iOnJxF*@02zU`o%)-rDATiq+_G$0s?h$VwX&9_hCEjwz<BMa&N-ge!Bi>F)oqf>^Rub#hbVurB^^DN+&%p@mXZzeZ66FP$BC=`_*8O7b*3uS|||rK(!^L0l3_;mtsD6u!eT)3El8-k_Cvnqa_-!*kdo)dUe)yY>=4g_HCOK=Hr=G+Hgvpv0nD&<Bd%KD2H9VaPja)PeysL6chfg2b5Mj6ziPIW+BjkF(D0<UDlht?#b7Ylo#cQK7LBi27n}vilqPIRiX~*cJ>IF<O4V2K>M6^%DxcUYu)?LL8mi-xvPj@;fZMCxV{wtQ&Y9w}|Wr%Zq;xT;b{N#r9|BbO{43qe}tC4USWyL{dnNqv~v^gHUj=F}m<k+v`pC%QgH-kBY%V-t!KY6taePBpa^H{XoHt{+NDb=#0Pg1wVUROOD|$U)!cT<)G>n&;oV`WCr;0&qAt$#2C9^8~_X*D2WdMS0*N^s5-(ncH;YsP>-U_^<~B2$b7WKN`)br@48x*N5Vl0yk&sSqfRA(0HIS8`f)_QI@f7;q_AzOamF+AZdaVO^0p09db?uqG6|vR#l~p(bPOU+hEhnZcz09N-_gm~32k7)kP+l|K1<D@m%l}j`#=KgW}N|rNk`u~Vgb@@e<NpxmEX4>K=tDAlG8%ofRn~cCniV@wpTgDz3wvX%Y3XGJ;!4kzV9;farhFZjgYM>SRo)&%Ff)SXwpRkECKjw$}cE8bEPd_M8+hk5yT03F%n9bUv?LSAihX*R17i0TSGx<FkX8EtkaY&?)~4e>_e&iLyhv$F=wP@OdG&ibJJZ@yE((8wjkJ}o@=1+@bk(C9Dr%4kA)#WjlKkF#X!C?8?s$b>0spCrkZ%ANl%d3XD<I<<_tTA5c^xWr*F74Cn}f;qm2>iD(+ke%J7h2J07;2cpwDA`lBlq6-A&!7b4q|9WKB~Es+wQ&iE0>r$rI<F$WQ#fD5T6Fil;{JhbRfjN$d7--QUd@QxF-e=N7P?<HZv8S14kF|8@QJO^>6NC2*Xgaz0FUJ?Ol`KD(rlR(Npb%nccm&cPg|MrKO#1SRK&n(mGEUBAgb~o^280`18rA7FoBQTYzy$)kaNJG{{JY<EESEFIj0{d4}{8SLYcA=R>&jy4Zm=$)av?!xCn%AoC=F=8inim;Bcqt=N()lskdc)W!x4glFL*g_LFFX){#)Jo<CN*L+^jT6FFh_>(2sR>%*Zy22ka#+-D<ypp<?QqsBw{q+CDS*zDy}r2nFZ)~1(}Lvmgu`evvSOt3~~yo3PGaG3FKrB;f231ZO}s7@?k-(Mu^j7VKT6G>N2Ri*lwXSF$DboxhIhrJA4tFJ>hWnZ@{_lTVHnL`J0YdZJxb4Bg8ya!ImUcwN%sJg?9a)F&5hH<>UHax`P{37_z&j$ucG<IWIGH`G~9umj!wT-hHDjwn~j>pmEmjak=}pW7vvDj(on19{4y{17gnx2mFV)ig*4PAUhh;es9(1JtyJK&k6&T{c$%2LGs5isg?U406;u)z~+0D(Tv-QymN}>1Ae^UO&$_j6eC(7AkVN0Cg>EO^v*S@b19#$EJYdWUDGnpZgEvDYN3ru!l1+^y9sGVmmKG1L@<RZg>-NO68dTUIx884QWI?UL5CE@Vu6CZOmhxu;08E)=spaL#P@_h7f|h7CMb310Vb-!up87P8v01IS?tiD{R#7nI`M@zRL`ii^+TU952Qtrt5Zvb92@X`Gcf1%-XOpJ+?iIV>Bkcc4<}ZD9}<J8DUVtNP<to{5|V=p*H_!EZ-iFqhcQ4?PiK}?*ep^%7p%qhbv5DIXj*;TF=%0Pfx1^%Bn312M35@pAP<AvS}i9h5~k~_!WaQYLr9g*FvJ_2v?!dFS5~H6ZMAv>%0!K}>BcIrj<l?*mV&V>8`iKioHj2G5#Q35;(x<&xZaO{iT#XHDx$xe^F?YKLboC?ajpJ_{uHlQnp(2M2n?|m<wX`T%d~Dx;}LdqVy>QQSr+j$T%w`O`>t}rIwGE}`V%b^<LWlt1v}kM174a|q(q(^y#_?8d*cksD=o3%Hz;-s4}0HyJm3!GUE>WHm{0@jBDT1;oNblRS2y4%JukFd72p8;Ovu5*#^jZ?AiOmYH92o<FKnh?9MQ(lk0<Vx1yVWGjGE!{*Dw4`@V@Gq2ZHN`dUZe?0vE@*bQ7m97ktUEu2`CE%P!jfo#8`>d^pfI@t{5c;!e}=KOULwHDX<;Id=lH-@U$pWEt86W}2QhKb3dj{-QfkEDi9BgVMUf{Dw8U$ezV(kxvgvCKIymH8mabs<k&{%fmmhg+1GA#5~MmU(8JjoPcwyXpkWf4OWWsJ%Y&U5d(kwaPpBPq!9P1<=c&yBC->J9+-*RYeEaA>Og2eDl~tws+n*BWacYL*Ihh0nFWPmP;0?}K?|FO9Yqs|kcsf6CEotlNxtNo^m73;lZS|F1f1fAx59j)DDcPJr!nIN7Pse8^!b<vJ;L6{>N2m5gH~jKWXXr!36Vv8x8E9UN=A(x-*^hwt?)u0xIJ`ZN)Oz&13u0=*WtVv*fuE7_5us2i4lsB4;x#{I|)M25BJ;|)B*qj0zI-CbiYScD9dp^BmDY6^yj7KlV(vFja&K3GXW%jON#=>`Lhu#4QRvS^cF?0kO_x4ui#AGj!rbTj>+}h%zCg;r6S7DS7RY;ps-e7l&k)BsHDRt6I2?8mmbN3IQ};QBi{O45qgV<T92ZePpm7RPPwUe2ygu$BRFvSUyOC_gHQ}l<w*D7OZIfF-hm4A@26(h%yy{6<&b?2&y$91{C_d}meMkhc~l34Rn_N67HuNP$z~)i<9kP;WF(QG@6ksj$6gp^eXp))D!Pfn2}-^RrjooeJWdK`j&#}>>W2B~D>z@`;j{)2TcYV>O;Si!!-5k4630e_yo;t$ByPj-Xw((#D6cIZUbc$Q51`Nl5|VuCn$8{QBvdbYHwpT$tCTRW$SIF-n2imcpaBzxdsSUtKm<XDeHY}{-RW_y%;fxvDhn^v-9wD$T|C)F=gl8H@2n_mgNK7ClIs%X2y{>=Nzg^cEW`#491d-w_rmrB!-dphZT(6Qmk1NK=NeT>W6uP?((+1X+DxBhreo|}Z^x}^1(cCK?!{Zx(VBcW7fYT)OY#O&8%nigpQXQpki%=1Et`L(AM3Sn0-mFAyKa--(7!u~U~J(XjGOH=g;=h#4hoKY0HQhp(TX2rBgU0sT#48KQZ70A%ii{3_{F@j{nv+fF40>oj~X(G`+$2G>;Q-AfZDUj5v)^|oj;~)fJXW#>1A=8N5(62mXqi$YRr-5XN(^&RBzt`8k}ijo#ABw-4OhD-3>x>yQ&b&c!pZX3oC63f|4t$5dj*|T0%B4yGyR19`V5byAZ}Lb~(Dgfs7B~fHetfwMCwsf#`5EMNTc51P1VsH8tcUq-ltKNV8xKwBVw{Dg<+J$B&hAe)qTxyR%aEVHz7tEVXHU)MVbV*FhFIhV)x^CB7irG<uR4Y+=2ipEGBm#28esFUTKI+wsWqVm&8r4u$V2g!M+sYvT}C0L)7<Hj+QP2{9W`J?u98@RBJ*pHV(nNUK<Mm~%^qb$k16)j3U&Aj<gH8`i$s6B+1+`f5gtqm9k6C<bHzQ;LaRc5&5)8`ic@ZPgdKCg+>fr&^-2SuW-bQ{(&&`j`WU#p@4P^*d6z87Lg9Eusu)-K(I*HQAojnsJ3@x7kQk%Q`QHBe07<a?068_-*YFz&TZ#KF{nUs_a7Xdu`EBJ4KN%vxKZ{1qZ14Oyyi0NLEj|^K1Kiq2nsAqqs5<LDXYynPAue<?ZKSjhjR<y?k`3lOQY;3uGSq0~CGCma!!|dciE=Ih)%1Y;u-_J*@1iS2j6teC^s#Lb<ZO62nQdwu>40GyYwkrn~W}Wfts*1=yNZ3Y4+b3O$0-;YxYg_GVCU{D)3!j$(0^jW=X>Qnr^A;2v+F#U{D4m6v*LbU>Wv5S-0o<Kfd{k(th8CiAfRrU@h|v;Ls9r;rM*LME5?HM;FzKWr9Vz6_J-6w0_Ki>R;I1}?ZtVhc@Q-efLWh0Dmto0+!{NUS=nUiM`OIW|sZm{YO^d%)mHGuvZVJ@U!$kVlUa>Bjk}(ODvzf$dP%Y#czwUEuU^xN%)sQE$jo6k!ShA#<o*@KFcltHk-sCY1N$O!#?zjz<;V{k^Q(B_f)WF#MpR<*BtuE8ujDgD_lQ9%x{X<*I5r1N3JVrMCOA0exhiR?ZZvgbT*jqiIem`sONe!(>uo%74F2k4PN)!a$>PTP)npD47crmi3ni%)x6kxVVj>O~X;2Xapa#Uq45$cR#n^cnec2O##STaLILu{~jgIee7`OZy@9kiZm33D;La8e~-t8ClB(>j5s@^$8^iSl31N+srHi*rX9LH>TB*W$AN>JVNEauYvrAlZ$2psP;Fwe8dOo~veqiIPcC6p)tr;0RqEr>rO~@mef)7AF9IsT869O<2q{+-U(6CkWfuSB5{5cR`1C+ea#ASZL{>+&16(-)wrrC#@EUc@z=ob}5mk4b!$7tQQ2-R_Z5@$Yf^@e-w^Pj};61gslu}BW%G{Rr*#a~0n7Gi10EPg50J6@AYL!|l;xh7XD4*`O>E_ovj<pO9*%HET28HnRy1#SI;4rzg7lZ)g^^L)jR48pm({V(@H7K;p(R~-$z$NLAU1l5e&-W+&p&lE|@yto(wN*(7N$1Y_B6#aqO>VT{t!3vlN(7&4le@;zaN>yUX2GOO)jd<qaxYJ#^^WE5ebv%Kd9rm@^5OJY<I>N4XDQ?VKB#?%)z-Ru_OJHmypl@cEUs6jvemXpOSYW&ezsiuqvDdR^YgY}e~iF@qM}3~9DvF2DOjO+!3zH(T!E?ff@(7_$<u+J&Z{Z(eZ1Mkw9U~@vb@Ne_QyWXbPxQ&SyWGL=Yh9cyW}L24z=o(gf(a@P*Te}8QUhl8MK(zaZ=h?eRe(jJGNI<|Es@B#!?m8&zH8p;^>|36u0a9(_ZH~X^pPP)^CJlcQKw$T_ZWa6wH5ja#!(HakxHSv%ak9X5t$n&|Zq)HlwOA)9YvL%+*^PLfL5i{5U&0dhZRaND~vYZo#yCTyY@FtPl3gZEG))5$Rf;w8RUD3>FB(!oy2J^yr8>MZy)OcZE?g4hq6mfB;3v8W3UOOJTaLRP301A8pPp)+xp^^^OAc-ofD@(ZTUmSKa@w-shNire8xsQEU+l`@;Uoc?TvufR;^|Z6Zbh$Z2UsL<5~v)Xj-+reBG?_jel3)6Tcv-<3&MT%5fFj>)Lh8)i0w0&^e$3=9VaWrDe2K-vNZY2pXOK*<#ssR-?WE2w2SVk{6CAOIKuKmq^&f^V-Y4y~2s+_CDK@M89nuf@RT0=4`R_Z<=n)sP>cB|o1HTH@RrYZZlUApemPBPF>a*734>p(M(G1v2T2oVx-Zu3Vsxcqnm;K(OO8G5siYAj4J(lT9?Bp;TVnfvA^Qc?5e`9yqI|2UL_sjFa@<qor54WrExkK)w`Mzjr9;*#3zHmoWQwVj6?U^3JBl#k5LAf7b}=zhw6B$|PKbr-g<q{-V$BMl_B$mb1E=MvlkOMmF;z4KCo-(y<F{m+r}UcM3ZAKkar8En-6HJ9wJsU>?ChW)pq<A`0ScIG8%-%R&;h08MvJ3Qv$73$9R`))uslgI$OKu${`L<aA$kC<{Cz;2ww+)pweIVKdmEljTSnF@{8LD1bsg?W+wjfSMG|qQSBzA2TSQ#802GD#0CyUr?WbsUmv~q~>%Qls3(E0Ki7Xz@~W38X!4z`Rugz(lziS`y=|yXr$XiVjQgDvoO%7@x8HlY#wnkj=Ww(go^wIh?Me73%MgU=eT^9H4XX~jfyqvg$&!yoBhQYg7Zuo+Z1qsLFCq(Rvl0EdnYSFX{g%IQ&fflXt6p3_A>*+z$SFmEaqVVv!KmW!|}VpcO8VHJ*_lHex}WC<x;|{<{qiOp3`9Dmw?^B<MqU1xXUU8lQJ#--1ET)#H-G~is775=lP+{CYOc`!T^F)iGBXV7Jw%u!8S13;9V_Ij&qi6v`ew|J{%%ji#YB55y6y7&ucC1^=|eo`oT9Rm2#3WCg5A*-V`AAtz<J%PX}R!ghCIzH?0Sx!Cqv2{n*{9eG=%Zst0Vr)xoe&C&l0q;7;ZSGIX(F9wx38#0csmH=y86b#7RKP{ai}KU0`8eys94hLfUPI?@w4NsR%Q#zvZ&eztxiT%&~Sn}^T|Q2@c0+Kbi6=%6+J%~?OXbkO$bVY0l_k^K_>g%EbIgfMiVQ{EMS!3BXG|BvLx@Sag4bVb&ge9fCm!ZU;45mluyJ!WynU>ZT?dl%3Y^Dz}ES3SxtU2Yd-EPzUzQ_JLRa*nlByK!MWbjKDy&8B_hDKxFRV(=c>w^%|$fzN!o3d6SkVqu3(rAUEuX$e~kP@e*hk}7#ZTC-U4nJfeO!exkcu9l#9cILVY7#u#bDs_}{vx<<)+emh+7`{aahtc_0sUCU|O!LNqp;8vu5ximA{+hHDf)BG$lfOOK3Y4TE{Dgd1djW#7K$JZySR@pohD9Pz^d7SD6ct385Rm7}fjm=)%=8L)+v)#FGNR$XhD$sRA*|rObMrk-F9ce=H5`_q@gfb48LmefaNP*lmRxEMA3i6CE;7rZ=ljc{(^l&JT>1K#qa8k?IQ*us4<FPhn<c!$&{QzaWr0zUZnS=`sg>yOxdKm%jkDXFQ%|8_?*nX|O&RW;qBek<xLPY?VO5B`^~!W3IIEUqh59eL;Z7?nu8@!*$SXsFsxiS<UJU+_&Po|LfawSDQAa)rfbQ2(`x_<lI;#Li(x#>dU_(ux;dGX?F0gnm;XS^-#}ZA4@HGmE^(8wVmqm~PKi!<awl;Waj(BT2dHv=)`36q&(~}LekJl{*`J1r?ZKgEEP*fzgI8DhZ#cJs3hCL-8$m9lZ8p|w4ac8OY2`3w%#xKUXD1U;U<UDJIE)CD;j^c+zJ5y?fXwI^D1>vC?v4g+}K&2D9sDmX3rWv0+sa7#f0CQuUXS~X_gT5{H@^6gwxbrAQy7yYxMPvJ*xN<S{yqD7xo5Z<ECLu)Y4m0N=fOm2PMK}Sw0FiuB=P=p6;TKHOk@MWtI6mlb(%4c$60-Pi%OdAZ+qJ@Xw{8MLU5y&&2qEfquz#Y*EX4c|7xF5#Co;Ua=OH#T2itv)Zx<BefFZWc{OA-|gdTZkTQ+buC7VF4qc(3Z@C$pP&GFFq>a;87bowsRd8&0B_0Qg|6A7E9S*(eH-?rCk5UAN+sA?fPA!SY>!jk{TY(`}C@_ke3W5)YtULlo1*k<QYFl^R{!w%MgpRy^pz4o6?tufF!yEceQnlO#4DWe|LxTZUKW`X;hT*&!sOlTfYw`@Y#n`m`ho8n_HZ2R*n6R^z6sy=-vVbe0zi(>mOW-*}84ji0bkn7xCvlz@5>@@z<Zi{^8RuRln=6f3xgFlZq2QaeI5-Q_&SDEI;m76^gD0W#042ES9$XnYys^IM~RTtWiK%q~3F{juz6+*Dr$&X8EX+RmO|H5p3AE{9$CcIXw<Fo5Mz~>Pn>Wynm*h4|UbKen`32cM-p$84q+!$W-*)>lY&OUTAmUfxGZGJ5^MgSy119RsydzTHa8Q>#*VwgYZA^qn2Z10+gH`QkVeK;asYV^|Htvv5!0-$o3jkL<LWvNihhE$R^@2B7h-1)1Lhuj~wS!}qBKb4}q3Z=jl6vCyh_4t98VYxM@-E1nCgO0JG39%R$CFMzLy69Y(j{hTu!q?1ai14C@kT?&_?B$~<806#B7MNI1ZybLN3q+kk;y}!BeR>$^z#g@tQ(?%QSUxGYr@lnSJ6jf3>nL7_O0HRDl!mH2^z&?C)j|uS+Fpa%g&O@w_^DVum1`%opG}b4C44q;^kc?;C6#&$G^v%?TmuJ)UGNO9(zZ|U@knfgy*&?R(59#^HF*|d`0V8Q29EC+u<K8e6LPAp&LBI+sk0oE_=Yurgi}*l#VC~Zm`Rw`mB|x@V{An#m7kM(><mt+xeJ59|B<bYz^e;ML`%kgg%a?CYLQmeIgwn6B*x|jcrP6_QSKJkqQo@h%@T@5m~_n4BXH4XRp94r&zRLmIeY?MXKrzq7PmEnFb36nc`)?>MznT9K;Xh!!dC*43s_P6$qD^o!^#~rto`DX7gx_<yL|l3Rf>+0D4KkoA>#=OS{G^J@Z`S@`xEtOx<kT5w@wJPfcTvNsGcSexhG?#9Qtvq_$VL~zaAnFtrtwyndH+D%Xo*<(b9}x1|-^U?(17b>1F+k$(Z(K6LLpM;y5SFL76iH!ypc%)a8;LHcAR&6|p~p3kw9C5RO7FtV4_+A}$4Fj3==L;H!9gq*Bwn$dnYOWMdEnB3v6}kTZ}`mo9g>f)exnemFtD(Y!mQ?pstflOHfeknpFfq+`{UapDZG^_&N28oClo3#3hxOMh3Jv8qIZ(iU1k<_E!(<hp)Z^#5;L#$!=Z#H>26<^Uy4D1R0sy(3e5sc0*KNG(Kv8##s@^vR<63wiKL`?2>KUeW)~3W9~WhwBn1T)n7db@woqAcNQRGs*OnhzMAw-GE@lWnszKF}u-jusj5<oj+*4W5mfHrh7#<9vI?a-%?FFO0^^QMWo@TY#yazqUI&%N8s_vF|Kt1ukgREykfDm_H6vL=xAOlxi+Gz7b;%fK3Sc>Sg|#wycmvO_d=NJbu^$caq((k<QWRa^$eU>vAQZpRmTr9P4MPA5qK=&$LVZ|n@JcQas?|u@EcTV+R|ZaqY*L4hO#b9QvzR)Ra)9mqeW27OAMUGpn&j6hBS+%_nMi3#5+}dK8DMilgGEE5pu@LcaHQcxC?U8;dPX3_hqc$vrsL?R2^IeoYf&HoZMHufhw?{S1un(teiiBQ|(}Kr+gxq{w>+U!hF5+Grx3sr`8^*++T7dExKRaO%zX-k5vr)!s~>&IbUaJf4&cch9)vnh-52g)+jnfH0VBT+f+qO!P33|gk`t0FWt$0#U;rqZkdmes-Yy%*CC6EYMD^L+glYN&<2if*oE`m)9?Sqsq^UQelWs^GSYz`>xuCD0RT$u5sy^d(busoK1V=fmcYs5C;Gg`m5=*Nf5~x1)_#Pt9*CTt8TKKck~c-JsxkFWBgBlg+iS`jS3sY$Hv$o~(t`|+cE0U%k*tki*lM8fU3T_xJDvF<obadFjd|={x^2Q=`FS)7Ffew~FefYLc}#qXtGjYkfc_VSjPa4-3VAMRt(;t50~L*#`<k@3yo>){;Wr+`G!l;w5oshz^B=k&Lp&BubYEN}ms)|62BBs?Z|Wu_Sv$GLU&#4A_i@Zfuw@o20_kQG6Fh2KcK<s`TrWJmU|u_}V^${!5f)5pNCJ~kl_05w%OuMST~7KGh|Lsj&0`yS6UHrQV}*%J58KAU*4gOC0u}*G&-v6`;&AO#S2t}naLb2@`bL4=glamvYQN~P`-;4q$h~L|4lpX#Oc8rN8u_@70lqCAX|n$z&Lv}|DxEx|1Xc{HZSeA*u;JaEi{j(h?gIF^5%s(-HDF=xXBGsj-Gh(<^f4OejZg)&9#~dAQ61zNpjpPAHF9B1-cF;-<VMyH?^I)fkDjR#>E|t7=@sfai>=}sQ1Te*cryxY37r4iRN#7kMz~?;{ht3!XTBk3;fGtGbfaB71ZQ$C7ixOf1nN^D@)Q>E+u5riN5J(m{y9gGhpwq~@S0L4R{j0{xk%`i;B1CkZntBt!ePq@+BaTyu5ikcNr{4ef)!RYYOsJg#<&$M_3{AI2)`d_mRJru_58C$qyV`aQR3y4tS+v{iIPR}ivl1$(PbYz`MlV*_MNBTT1nMCns-v&hC0MX2zNCiCr;~y&)tOdl5Q$(V!*U%M3$5M+s_~%fk6J-Jie~ILdodIqYBwaWCIz=+|uVCML{mC33r#+QM`Z*Mi?&jo<zy&T+9wbg0?V|l9@iP+Ih#2`%9&x#02V>**Bq~weea@hdCpYVZso%Opcb2!u8E!8_*!H6(q5;fjo6DU#O{wmK>-IQ6OMI(Afp(h+`x<2nm6L$0boF92hzsiZjPb^siyys_Nb;7|<{=8a5knV#o=26fT9n!ewJXr9=U-u-W2#eZWn5?LfkS5)=V%pbfF<dLnrDzc*_i5W5@f3tKSOw#x_hj{yU-)p?AoR<Vgu`euenB!|rjCpHScSBzNtf-5T0{E|AR&*d5m*cU@AD@=5t1qK7-vj7KRT_LObRwxZ;F0po~TO7a19Oq;d+2r(M-bw(B6JFFsUmhvDx<VtBIyUR^BP5l(-R>vxtGRpamkOU3eRszR!HY_ZP!M70qNZar)PA?3{TGFEGkpHwt<36qDB(7aVwV4RDhyyrHJfWdSK;Pq4RFA$dEo(%51ccd1VxRzO#@BVj$A#;qfzU(gga(7orI_8OE%no>Zm>ZV_3Zy<6u`&Vl24b%usRHY^xS<c)Z`0IWO^m4V-?KT6DDeahr8wez{zs`O(C#BD6yJ)VVK12JgME$cD3uYriqp+=ROZWGxVc68g3bto_mJ?gA>dCbs>V7ru1EcH7Oln?*6eb~L$wnXANR1V>FV32Tr~&joI*S8JWGl<~pGbIYAD5@gMj>QYxyTKXR~+FgQ=LrLw(9jta_CDX0L*5P<$p9uu`D1B;57W>=_Xsa^JfP95dLerhs5oaVn`7%&6Qz;|*qaL4<{!`ipDGC2g<uWS_292z|y5M=P=2Kwf?o#g}FKS~(KNz^2(lBpdF0>#82s~72&=0zShLKHzi>@9lFl&Uuc0%aZ&%OZFxZvViVlXc%0M-x^>6lf&>FG9?&h~hvO^$YgRgVe`##;>)fs;^#y+fwD!^gBavMth_#*dc;gCMY@B+W8Cl;`jzDy&&a>?uk$5FOYZ*0YwIpr^z$U%`jZn2$!WtWNRXQZV@2uIX^5Lg&kKWnS%sKQ-Ht@zQqXNy?F?^?Z_$#QC=h1LT%s$I?6Fvi^Q?sSPfy?!^ETQV=sA4#u^-IfHbqySOZuK(-Ty*|k;YCtc{=XZt3D8-<aonL#2~kQmBcT7>fE0n%Jwpsxn(P}lZioXeA4r#rAYr^AzOJ9XL?Am$w}WRaBwto6jgFK?B=aMd-FG(<9jt=%4cL@(eSF|u6W5WDU^0KrY8%|U{}PVUl=OE=c>%#^DIJ#wDLX$rYj>t+Bc^0Br)CY?cnPcGis{6dnwi1wT_w`+@BFuYk&{tNU28(ID~%iRWk2Rv|C@?BaxVbAK}0F9~K8oKHg#(#5^J$X9R*d7!o+<4UWG^01ML$IXH_@2OQXRa}4Bu}R9>S!ixeKU1{@ZjK+;ALlill84P{q4i325#`IpkS|3(GXZUjp?B?4p57#TH;9ofO`(c?e~PoLSp9oD2a*XMTR6o=_MTvf=nuCdfu1~6u|!T%TiUyp-Hf6^5ccuA#Xe#dQUZ!sV%y`S_zV{D-Ji`m4INOZ{8#8XiD&Ctt<@Nwl(I06t>ApV-g_c1dN#sN?(B4yY(8M3`>MyXtG~I|B)8=5B`ryD9*sslzOEozmAdyzg^)-p&zH4-D436yQtCRyp4Tu9uH4tcx5c6OqTShT-7<ru)?q_;#)a*0Xj`4_}sW!vP;c@frjS(TN@V7@No!-voOYW8pu1C&sj>_<;Ta;1!4c19}@7`inD~sTuX}*z&J9VW7oVEa}38&jJ8v|L1Zu}1@ujnAXJ&Q-(+o?V9_zCh3=NHyISo+kLp8r)*aSGWy!VChAJ*r$7;uQgT*Pyf3W*^g|rR^f{r>@{pK$M+E~-R4pDKUwQFEda{H!0k~9#BO6{TIr4PceM%d2bcRifX$uC%w<A1z}LSmZtbzNzldW`1a<|~l}3x$Qtb{P%LNfhG2+#Y8TU(;45YdP%R#Hv9YTrVF~#AN+aBeUq=s!7EBn)g?WmZ+>kJ!R)G@u`VM-6t5t_qc?G_T<pQ*FcqnGH28Ih^B<UB#~TR0900NrkhIJ0BK#Zrh|>*<HvqWZ$wGWnip3k?;l6MHvmo(inx&oF1&)v_yfMdi_W)z5G;Wa!N$?<S?_PC+@=7DN3B%2kvl%(VGb#1aa&(yrc-qtJhi25<%|5c(#p$(+GQrV_hh9LO~%C0%;Bbc?PuX5b9z^$e}&eNt#iMktfsHBj}eBLpV)pA*_cFV*SOHy>1yUUnYI)w;c~#+VnLB%gBS9KpfjtdxMm;U`nuPIq$A?==e=X;W`;tlnITO2<ZFiP@g?o^x<jMjig_k(iBKYjMD9j=eaqGbS#aguHfX|zkeh0%yS~gefqzb$iYN-Zh1BmOp$YrU;VBAoL=1sd!+-XR>~hmI0ze%cBR<aui7H3tCl1i0P+`pPI~S%Z0&OU_e_6v@8=X=OkYh)<yZW?jZK|h9Irj~w(IbHu#NdUCm`N20gR{5=2^06fi!Cvbk1;R*9n9oZlqY50T6lLMqk}p|L(HP3E|E-!mJ{0A=h6EpZP9k~nhDS-H{3)kbO-3Urh;MPh9Q8ec2Ek*BKKEdp#_43q$!xwg_h8k{mRyd&lB<Gil;)vP|uV!l!Aiw07MSSu>JW>IjQ+4VM~ZV0(aF68#$xabuTD02UwH}<hd{cn#c=|z($#fBzC3>Kt&#UaiRhU=rXADp|bxxyW|@^o<eqguQ{#MX~V)tEFZu)e9$Vr9f;P)tAflwIHmU&NAqHdIj@sG?%P4l^-r%tQ+Sf<cU{D5(YyxHZ~R=$OVe;ZKy~;tRL%ORy({VTjQ9z=s5Fqj@pq1$4yIkM229v2HND&P#=W>UY<YMN9~zP52d|C0q%bOsfD9IIfw@TQvybfyH~`|CVz~#91Ny2(|9UE`(8m^hK@~+FP=DH7N<peZ?Y_VpO~;HQp^>oPi0KH6WF}zAq+MM?c;R{JL8J%SfaN;IqjE-XW!v0SYqli{rCyjoio;N8vwy=J#JLZeb4`<Q7a)s3KB{*#9SGX}9EMECbH?$Wf&BZEB!j+QEhp`J>+FBML1gHXP1MJ1%f|H??W(8S^it#tUU0uMegN%MJ9RlsS;pfLH4!!RVFqFH#FPezDNX?fTgv<Od$W!zE-2l5uwO_BnD)#%-O8!LOnT$hL+#^4e)Hs|icPe}B?Ck+*r4F^X7;@Xq0gO!e^M58)1t_#Y7*uiZ>hEJ0D)zP@nt_LKX(-)RX>-^d11$a+~!c5B(wEEVGQ(f>6!q|TV!=x9q^F@T+4{p;g$w;T_Z>^KA!_#)f)dOM&j4Id0sCl-H9up!-?e<?0DUAtSzwK#<LTR5Q!#DEAjO{ma4tbIo&?|a%s$^NU(!&<MGPob3XZ>o8*T)6rq=M)$mJ#fa)T>g7RUbQO<O+5yT#SC$NbeM9hCMfWjq)1-6=})fNyapuS=QCs^pYzD1{e4OLnFJUW|O=l6f&lMAb?%0^h}NsMF8<;|vlKA2JO66mFz`<_@LyhkCzM+Y_C^X>54u3;uGDT_y&yqD~P;e~7goM4pKWn|Zp2v4R5>oc%4vI?;iIb3y+Ym5l;al_R37$O%~)h5<8k0Q&ZUrj<p_)juSa<Ns1b774(gWJF&3Y+28b_mMh@z&^=cGmaS$*NbeyqT{ps()~3;_s~LD997Mo6JpZIUKVyiHLo`)OD(Rc7!CshvN#;zRhTy)6GL5D10j0y;d(&u()xTqzTTn!JJ4l1onwjZA<b4zzag?_enb3jD|rmKMu3$Vm{TD%0qZ;-?S$#FYk{CzTP_d7AVYp36|c?B6#seUR+<Sh;I$9it&;X8X+U`?j(1Lk|^Kjhk=w`w*&^vMsX254(&m^qz;5#wC9QlUqPZk?b}dTZspZXuac~8mpE?vs!2p8`WDoP*xW5hPrbm#W?&p=C`8~a00!L(+l$OGU>%|jC)fN?Xfln#XdVHZiy5aAfnDDX&4z+gQb&T}&i_eA+|@9w?bFy~g@6a+Lol1l3m3iO3J}EOneAZ;8p}AI)mw@wwc;=SK)yYO^u?MBKMZldeD!vP?-Q`R8<c_UDx<0-xt>dDyIfT=m8!MZI+OU{Fh$+|j8fW+fJ(R~;^sLC;-`eT1~8<|yZuRMjj>+Q1H(dW%`cDmigla2U4tZVDKc>loc3(|1xpcRCD27*s85d{z|1VDIhJYAR!3M6FZ2=)z$?13mGI7>AE==B1*jvPadX|4)VOmeq?YOQv}a)kcTcWGeY0!dT{3@`!KIoS%XDPguxM`=X=c~JROr)dAOyVij2)s`7z=0gT(!7phYoC>t=9{4DpZ}+EvRZxF^ZyZoO|xCAe)PHy%C9MDdVpG#KCHZcuhMZR(u+r1ZeUh1}lud8d2#<Rs2Swy}0Ze7P#U>abMG|9C#8!{5QpUX(J@*(pGTR?a+eSL$8?R!(Pj`8r?p=lq;0zF=GQ75DI4%NwgXA7emHAv*v%$uiJO~C+{435_0kwH6qo(lzrb}0BlX-P`9oM=MHq|%nX?~a_K_Hc166RACj^JkboEtA-H&gge2&f?Owe9PmxEzS<8U>!^^z8X^ANC9f6$(=BXx4{~J37r9L%mYftKRy%p1>@JDL^7#S4VSTN(|yVQuzi<Oa6HAFV@kIS(VgJHP0-NVslU<^hCaBR1L-^e{~J6ARDaa&Nav|@&K^^)c}=IVyO^pN<`z(ypDf$45IEd(<4LH|2FxKg2<;5zpSXFSy*36hUw_z2;s>qbh+n89;KWNue1Z5T4OS1|w1oK|l57Dk+L*Dt=gbW|)M4vtTV=Go+SZ65&aHUNANOx4b&EpJ=gkc#z8G0$>tE1zU#bj^FOjw9$fljT(JRI+x$&EH_@AGPdjWXksttNps^H5hKh{<L>*h3?4IS02c%ir2^Zlt+kp_re(1+JGs+W}z)8jv=LJxpy>+C9()2+tWEI*AIdZ=BV*?;>-APJvR;E79a3MN@bTVkOZ-{AR}7ItdZP_g#dU8#ye2p=s9-lhc0B-FGB6!pDXn#9~J!w0qjcnyOBe?2J9xOTIM0zAs0^zYL7`Dz09DbjLFr`qEQB70SR#@3V{bgT<f<^0F&e{icWQpB9qjQ<nV%5p#LMbu2_{6gQH;+W7#LjPWPIOJsVWqN(^7u@yhF)I}E58JDt|ol^1uZeR1)jsIz=$h9*a$70;_6h88a)SC*A&T=0a=hzFBEM8Scmj4gKo@geujNqS-5k5HU6LUdFEMjsZmF^tNF#<PLdCk0uP;(llhuV0T15~Vq2!VZK(x(fri9+CwAwmcbO60yjCT;6I<TYF@UQ=tV+#mW_m8$+iXh9+j4^%z>$ao2Z)#`>hzbwKaAXu_{b0G^gHJ(^!CN-E1jBGNlnlk}$c`7Fa*f2{M(83NfZ$o&VFh_l3nwxE5S=%U&K;f{UGJ=fzltc1<%BxvojQ7ufLCH6KhPxfPakH3D`%;&shOPux~bL0vmV&ql|+y#%KHRM!`Y{IB&pr!AAj6a#iw<_*^8%yC~KQ~+G$xpUQEn!X?7URFG$?q^sZDQ66>pF@L&K@>_^$C{r)?2bV1`8>RFhas;kt-P9li)4vWxx}jd11VD9kis8Hi6`a_^YYagA%+(09NxtEE`<|P!3NPG(e1i@_d3DehaG+*!zQ=aiV(>!Ld{1wB6*utNQjsU*Fpdm)g2=kF)SKsCDi&tVUg+U^s30AD5xu0S~m_dNB~7s=QHf-8a#TIz;dpRd7}`*x~`==*9<*4Q`2NC<Vm$Tg@^}AZf0<B^Va@O_azU2#**d39A?<taxO=0*Jwnx7JhAbK5fSl)WE3=_H~pu{I&i-AwLbkl;|eoBX%2Jk-p~-7=b6F97}}FnA48e{$<ZegG-h9hF5I{tlwD!&{y?ldqLvbq*(Fg#3b=6FCD&D|TRr!#{|*W~Hs;wUv1YW^9r}(ZJ8_S%u)D2h=Z>2f~M<9y1LcXk(otI>L;>3UU3!+EH}hA`+}BsqRSE_6p49P{Q`0-iCh$L={7nwjS<H+U2bzW%C5+9fpYTgDmy#WJ}#vKq-@MDQ#l2mWD7ApKR4}W79&-n-5~IH*!{7{4o-JnZ~mq;qtMg_tUrAD)~B;0Ye%qFHRxi>-J4Atx@O+D^`kn8+<2(R@^zzugDkE-G~1rX*mMB5RVMuO(OaXf7QI>R|wsOX<7`;K71uu;m!gZAaa)*P4B-d69(hj7VdB*`Cu#uVO$3$4b#&gg?>OXh&<xZ3obUYYV9?)U`C+qJ;^!_$t+P!rKq3F&&+;UkY2~oaLOn?*t-Y}4*vAJEDHpgap|0sLH#tmur2_|xSQPWU}aGbqg#`d5JFt*J19~~9)Z)_UdykWdh3b|x!Eujius4tc(6l8rv@r4^>~NAxSpNcJ{VTZnPbOf^AQ!VE~(nD)`;@GFU6ervIz+a1>^A8zS3Lnb!ni~i-bF8k`=_YnW=UeWFcJV1x=ez)$V`b-K@~i>{5)Rx~Nv6qHovrh8t{HVFPA>^KvU`EF!wxeY<B2&$fsfK?{*ElVO%iKqyQ!hmAR9Cp1$i;XN`!b;5D>efJVjn>?`Edi{Ef2Fqa)V!fQ>#E25S)QcT8lZ|1pjiPd9GD_>q2w{ZlKsi~9>4G%BPuU_6<}IX&8VqX7-FbHvRz{`rzLVz>u*P2tI#DP#X)j+gUw256=d~$OTEF(?Z<!g!6Yi7zx1=x&PGb6@ge^`)d=z`j_0JGGR8l__?hT%j4Fj0eFC;|Zz1>Y%am+xDMH>yKmBBXgtnFL!JUo-@IPE21n!gwNhjq%brX=;)t&Plv(&y08PCcGNK%(kjBzX9-X}8;UCFxVGDVqH&#Y#r*(%mRMk|Lu!SYh6->8C<dVWCx&SCQUvYZrA~w`fOrtWu+Zjzxt9SY8XPa|^IkCME&67()QMbo;H`$3-^?rF7%CO^<#jvu|8U;n_86NzG4POwSwm85*&6r&hMsfxec$yAcCU8$lx1r43FWe4<QkBxBK@*6Icn2kNpnDoQtaV!L{Y0nB8*8-AM5PAdp*HJGQV6B27&yQFXChLDVEPtu4eu$<0UWZg2TTD}OLrRpwsk)#woMAq#JN<?xyzZ0d`Cv5|u>CN`)_U~V~?7AEBfOlFG5Uw_ke8q5h#Lf84Y-DZ!+JiOPd@}&-d8Qj#FvS1Se9BD^56^RB%CX>DR#ZpcL+_D#M5rI7>2<RdV>+*$vb3<N2SjC>=8!mLX~V;Zkr?u!^4InFbd^TM#fIR9M`1m;{hUB}R&GURHc;8xH#*t778Ez9ZF{K8G9Eqb%!5I0Ojs?NvU#3@>wAp+GStKIhs0{JLJ`9Diug(sx5pW4G!g=m8r|Nh{wU6OY}D{!Y3}i<vk-D<d>16G6KCE(k$Ex@Y*tVD9)v^{0C6_wLdKm}5M$%ypLO*zi7qFz%Vt#B(>k(|T%{03M6yk6ON24c*7UxakJ2Oi|1_axn>W3<W;@HoUrK-768F)idz9}K00a7y;2J~#aoZgH|Np<6Y8zT*eh&{3Q+CQL#xWnBq3-^g*~`XIQTuJ?`Cdml5)6$pL(mM<^d`5INv6yul%zA1%R*HZsEQJ-0iFSc0a%74ZCI?)Y*aVvv0>9;Lb?&^V9O;%o1>=fhC*{nn0diWqUU%h)N)VYUly2`uY7)3Ah>`aBcs~sF;OkyTE=Q(CT2#l%Ajc`nvDX=+|UKXfnqUiN^?S+ZPVk?Y%4Sh!kD|u!1duP!?LS72sN3EWO@_}VtG&9Ei<v%xb0MSb-5{KmgYugPMgc-{iL)fManork;|+y&N`xzAny~xtkk{knp5HLVi3jLrWtl((yG3Nl?4cEQZ||{o=+FODQ2D9o|FmNA`7GxreKx!nG`y?^o5D$grcz<ed_$EFfQ)WMddJDWuq+fsCquMr_5YWX5E}Lttw0=o0-+3XzrX`Xo_JMMPUTf%!C)V*fz(5O&7<*@u&bCuIJ`NXd98+&1O@9P|YZVAu%yiRnqLvNrD4vpXVXkW8+`mNV{6aE(~q9rA<w%XwgT@pkU9O9?!+Y!FcBOxzH^@Fu#P-of$5FbA%3}ClyK8N{Ah(BIwdKBMHXb%(=^%&XZ_<gwWuEQH}=@2`6w6iQpjhtVd<BU~5^OV1$@vh4b)9l%8Nj0kSuKy^_5{`O4ZV42M36Z=^apTHm4d=sHlS^(g;#iv!Y7*|8qLXN85RP=c!<6>LZ3;PBDme>=e~7rP(#TN;1m^Y$PkVmabCBp8?;U7KM<Zj{fdoI0J!xz()w=$aPGvP3zh^NvX*5Tl?TP8}C)3oyV?xgfyQdUBDD`{a<RV_jXffwb0J^5BcoDapPD4r#%>jPCxmcc5tpn>v^#qLQ*`@9|kJ9SKw63>bmAE)%;tI5#mLw2es8<~lb$79+81Km#yp+ohck8$}XGQ}rXW(yk}kwr$(C{k&~`+uo)}c6{%Bn-dKMx`yA!Rc^Of$_S!l^*u?0u=V^Sx*Z}ax<dK<N~X9!d0dqes^b9?t>~L)i(FH0nUO)s$u%bJxW$!Sn&k7Kn(x;R=j1P`)DgR7j7Z?@@Bm@BQQ$@12KK$(f>CaBLO@9Muj@<ih1(t?{FmMju5VG?Ac2jz*4o}BW1c;_l<J*X4okknjg-NL9{nCv$gexE?N!H;G&&jAb|ez5s%U4GqdO7yr~|zo@fa2!Asi;UHLBPnF}^A_DeoNMRN)|kf$FlByOqe*%yO0Va-_1#Tbb=cjvf*6Pn}zbNt9{fX2h<trTcSKZb24ckb=Ln3Clu+8`rt7x1>NsAK!~)bBz9F(%l_O$WcOw^!Jg(CQ+8{i`E3t2M9#xk!smHBO>XK{nrET=iiWXjM1&bxH3jayL-i<JpH%eD_5gX^`9O>B7cOEpHJ*7f$I}UYr9K$&x3JC@9o_NeCC|H>oF+}7(bu*4EyE#$9ST<ih`GaQ3n*n;7{K>zi`1tgpgf5{<CywYHKxg=LZ|Z6wq>BG<6Nt$o=|KMM8)wC@E>}!)ZDP(SGaxE*e+k0^#@X=aad;vi0bmWm13Ft-_aF(862(8KTA{t^9w7uOs&FeUd(DooG?e+&q?e893&La#M%^X2~xlG=fW3qtp)(PMxG4{pyxnMt&>)L<#ra3*T~;9X*5VtNHV5yUcE?N>o*$KXm}{MO1E20z{RxPVtM+1EA*Ay&hQ@4k%C|V2RqJG>AtsX8KddzRb!pNH()bCQ72+;ODKXLH<qtRGcK5mJxlZ=}~D6Rx!2R-AJ1iS}|cnil7NW$3UiR_D-@fZueE}q9kZC`80W^_kd<7i83=BC6G#($%gA<r&Q{jB$QTD998d#Q|A-AC+wFWJV5&~CkcnbC0!8*umW8d*XM#=bE2ZW`yj<4iQ~~sR5a1YRSgjF#|4IAp9w`!ghkbE>$cbH927aWI$A`Zs@-}U?|nYN${=5AXs0MZM_}A9D*BdneS#28rIRg}CKre=&oNfkb7%tqH#asQ_?^gslIlsw;ZzrI_p@D9gz7jc6MhNCW`4*z3BnQ_G@~tq>FIU^5@`vgWMC#VriGTD9TKp7dP4fqz*4oN*F}Y$p-RcB#KZUdkB~d_Oks>)MQdi6>p$uI^7XGnUv70NQNCEjrcWCzK3MpZY>@c*E%t+j^WYb|y*WmSy_U4a@io5t!zQ0ed4DeD`>eBQ9u^n>=lp!sDVD46O*x4lWM_#)DaJA6(=azGhT<?WIRv5Bs5E+qa|8r)FaQ)5A`pn<;dnS6&axa(`vLR-$B~ksh?WJ;;Q}$P;&{dx1}HGV01ONa1{wgfFpGe28s-i=*ME_q1#1}czqlp12*Z{gX;3ku>Ij7TFRVKAagB|pl`8+W5pJYox-v^NYo14y0hzv8dDU;O`XNYHB;^RR*?0*+808bC>Q8}|N-k7@`dPVOwhVZ5tUDNn7IK{|JXtZug*s<C@N75IjkaEW&bF}a{bh<l-|UoE(d2>Nxb%HeQG&7xkZOulKL$@>)Uu0U)POf}mfw0+KKL0%CaH{N(QZu%)G-M|Uaoy5=u34DzlH7kV#OVXyo!;#<f_D&ouSaNQxon-h*m!sb53WfDmhA#E84QktJ;vTK_1_`*x_4iRJAAUfiYIcX|aSVDvXAowK+G3)9|^2lzu^uZTe`KDr>H-O#53;9#dJq?HLX3vR&y<k4e%t8SUlO39DBoFg{saIhaj3NrPPQPwvPxqHyGsWm!fAgWOEC;FgmslW}_{@1`DXN;(%Rl3{iFi%L<8LvcWQ<BO@`m<l$7<Z&1~LB}U5<4dJ3U8vJ!=y|beJ3v7=)agLOnMX}q&8%G@v476GUD`5n5_^ogM1LQ6y3u3|^sJ1&5?(8#HLF{dcbZR0h}F?_<P*4@9aIqTJx#*m5+w~Gskc$RM^l|_@bL4*_f!{SBM^UFapn}{`*hGr$t(o}+Qw#Z+dj!jG3ud`*sTLC%#LWs(ZP}iMwj&JnJU`;8UTvE3A!d?410i}L`Vfx-fy+2+sBAQv(9Gk?4QX~gP-Xqc|$&ANUa?OUz^gxluBH#Di=F>+(nxZbC0#RXf}GDHgx(R)<}s5bog?#gbos(&L<jp3uYgXH`4j1<G3$i+=s8;wx2p6g!a${e&^Dza>xWH7lC1c_Ov^vZZ<;zYuIYNALWx0>uk{r6)U6+B<B~GTz<A>4%TzBr0eObM!6U8uo&P=I}T~mL{&4cQ8@4)-Y~U^<g=_HIO{mv#$Npiyk<%@)Xo|>Lz1U5ZdOa@*;-0{i$%E^Y&$N1E{LQCsTz6+QR`F@(K+|&5QQ>N)Kf%fpX>w?b@f85o7a7Eg=TwT5mK;pQpkPRM5f8@@0np^@2jDt!31cS+T!TQbM8s+k%fQ>UJq)n!?Q1WqaAlO%+c|R-k<c?IC;4JByUAJUk{Q8pYGp(99a<=D$I}Jm}io95>aP|KoN3sGN7L%@1c;Rf1ODd&cI$$WB3{&P0g9ZT$L;7Y91;CQGzo&M%Ubd6I3MVH$I7)sV(Q~V1AQ){R|GgRYrwncs~>Qy^hnd?KuQUimS+9prOL0Lud`q;)^@tG)Dcg6HM5rL41;1sYaCr+h_q<jlvM1+tcIkeuaE3YYoT%GAndG3f~{pv7Ee<UX<;%l&qqR08^X5aw6%!V7WUr|KTDM1xH>PxpdUY))kJ!?|3yT?g<YK^~rJpmiiWkoo8~_o5~KCP!N|izFR-Qz3QYptxg|q3f^TP*Sb^nsJj4}nNrtA6(W`FOf;(6eF4rV6zzrK`gYHLX`V%PYsPmuw=@#a7)u7xW+iZPRtV^bO=LFgah2$Yc8D-t?~C>d*Pvu-|IZ{R8akJ<5TlykEICv{W?Q_J_r@~i<~bVa54?f;&#~Vz0OAWEy^W@De`+ucs-am8=*>kVF(@(>l$<}p-%$?x5rgFT0>9d~2gTOROz65#lSq{mjH>fGz<wgu#!7+Mm!-hXB#0N|4$|qBOEafUDj3=7vn&MnFI7vm4-#pPV~odFOIq`gsNsyq+J_2<1L%Bo_0VIkw4Q=I2^Jzs5nBgnr&0ua7fsPrk%UaTjUgIag@JUH`KOo_TyTwNjsb(8)UPWm>f5+FXNpVuQazC*&_M0W!dM&vzqXAp5ze&{c}gB!?+#jR;@MxnZs^GD(z|KzQib$<g?A4Oy#fx@RGN4LAz=uuk;RIdL`PouZ1j5}JMFB*t1e>Ld>E2L9}nK#NYxJ^0YDmx{?Fptov@a*p)eI8A{LrBFf=p%_0hzK88s=|vYU_~IQZRNI-vXRgB=%fe(2P9F^95*&N_o^Ng<y~zT@_xijkrvYeZCvBs-D1CRD(qRD`BX%KYL&am2ZwAp|e8u>^#s2F1c)M>&TZ76#wcgtM{N|Ccj^yauc()q--d8Nu#?-gb8CK4~q{knnb@R!}*O^23x<P!!HE{uX#N8Xu+i?tp)|&B^!MCx08Rc+tSQXUuGL1bZ-r{Oi$~m<WO^l=HE=U0AQlvJ5IzDGH{?YaCtLhnBtzot4zLBR-9`(1v@b!#eKWk8qv*EH8g^x{FP?_`wn*JFTJ#v2+fAp!Ih;&Fb8RflHautQE~SJgLTmaS@lMk#`nmWDzOl&-h&w8x|gfm;iI13gk3JiZxKs?Rw1CV@k?hk>oxPLe!pKz8+C+v_Tj3QmC&eB|h^@JGT2XOzU|RV4@#M#0`UEPeM_cKa)Xo{{q+$^Bj$1HibyHvlEh1Uab#DISsx)Z2m;t5qXb&&vEilIV{f*<9UHi{b8E?e-(1cK|pxrw=l;5ja@gAlBpKAt%&uK2~WPoKX$v}bvf?kB0V4~j!TpApj6Y;k|9K>d*7L_CFmbGWUs#X+!Pd7JLq^aU9RI-gFPCkbqZk@O6d@nJw0zocd$T-K;RwnVA5Nc(1G|2EM=(^Oa$Y#LSPr=Na#JIkB+GL5dc>je`qyNqM$jf$inN`|0!AJ9lh%-oXig3@=|4tQEadR?Cj;^l3v?AUS6<Hu$pYW19XY5mOy-$DLO$NN^aya#|Fs7t#~^r34a}+{!!xeHkX+`PB!fuEQj`gIOqWj7A^_OPIfG(!-|II!Mu%2Slbzx5M(mezS}1oX4G?vwBiSrd>iPL1=?O#8wWc#^co%Q5y`0H=X@jx73>B43uh;6_dG9zpYE*y$$wx8_t??oHjUg=4zL|_x$Vt3U8spPrXh4lpjv-;k-{&5X>Tt}R+i)Zq6|C3ZAPB@S<$hw`DuEq=;3J3_^}3msF!j^tR|+)8A_SX`diQJDv1c7BO*RfJ!$k4dqu}Eog>{I{Wn*^bT{N-MO3I|x6N%{!V&Yb^w=2-s)ws%D19?+QHz|>WBejdF{zKGf>$9?c1xjtgE#L=1QW9oix8gUFI?4p@U#PbEu^*Wb~uh}GWNIbJ&05pSiY0h(`}A@9i|cUdb#C%>53Q*UnHlr6lT>r=1j+AN}jG${t%u+XqzCoI&vW!0O3=Q!lILvhQ_kXIP;C*%uWXLM?uAcPtIWEbdxY%Wt=JP2ut)(-Bo=71c^LQ<CL*4Ig7c3SU)pbeLvR>o11CxcL(it7y{vj*C}%xT83_!Af74%u&+UtRGF*d9D=3mpEn3=`r0SHidAqN!~~WWR*>E?C9@o?KZWd8XA1I%?{kVxPA5}8+wq}#5&G@as^r{uvD>7MtTN<)`?Z_hBJFb?5H)KW)@0sSf0xpn%O2EzwwGyJGt{GW0zj7hyFh1hJF#fKt(#mp1P=XQO;+3Zv%sb|OHLyPjzU9_C)6O<{|pOEW)0zK@t04|GtXO<saVTO)rG~;@~eZ)GnP6yoVHDRXItuv2n{pZGa69vpNtN1a{r{->Fuz$F|!yQYE9SflU$}*8TPK`HN)CIV3BZdgfc*(lq!3N^C*b3%X0m^Kv+?H>A{`FvSg;RiU6cdipYBT&rh7&a0fbS4}sVRK`|z!v<h8z*Vq)nf-AaDfXiXeDpI~-IAifp>HVWTqoWqGu2E-HIX!O%I>rtM(J_O!86fe?Azbw(fzWy0SJej@3E%YEET5LdYS?RtcH|d0lm*)$E%~DXHBazo=n8UI-B`gtt0|P#mtwko<0bg3Bo%3NC-@6vgRI*ROoyzy96LxzrOFll#h#89yUsWAYWHj$(h7G-N_qx6tIN^13sOE+kasXMaV}QzP^KZIMh7QXXYM#RuC7a0=L0-_HT@b(mlcVq38Fgw{fH$zs~?*O$fK3VPScjtbDFAIBG(D36CsvSgua7C@Oa>(SoZhLFTtT)pNBso^|nxFE5;lhxH~)F;Nk2aHzH$?QdKHRr%LV;rtS+xi;%VfsAk$|AH;iw(@%{<RFdP={+ui8NDfiq1ozszZ>Q!EH!&cQZLrd`PVVJa)E@-to0^*~*KAX7GeniC!E-VsEm$-=vcgTTE@fmzJ%}}h*`|$8nM}QaW5l(Lz26l>mJx5+vP(2Z{`BuJ22M2_4C|k}iu2~5KEoGrD6Z8TKS?RBs^iKGz7P(#@gA2}%^4aEeTO42PR7m>aiE~O<4WtEAkSH`-SMpt_D(#s+Ck2x5#B+w=;K~PggyN{atN>(yBl`UpZzhHZ@;9ySXom=-WWo!6M+d3li}(TE*=f?pxwmbc(+HZPOt>OO0sB^31GT-=^Ozkb$Jj-_L~mJIx)RCp4I4X5?+l0;F)t`XUrh-YQPJkG3zg{;DY0O`y2({9ck%R4yW+ihu=B^LQjce7wQ*qezA5)<{g%U7Fms;enB)E^Y7sB-9<kDBhwnGY-jwj+<bdVj)YU>%`APyP=m(f3KyCM*VF79KJZ!qFX~${U5F&f=F(GEW0w3{k<M5zT<J?0tIrXbwJqFh^S8?5R)%#RpebW~3k)03!amZ-02i=c1ME}=6(`ntKJS$c<WB=V7X;jk#Z?QprOu0tBt{y}S_W7<gPav{!>8-Hfb}w(fCFYlR>&glaJV+LmBiG$n&^@`^mV_GV<|@NhLjk&i1RWt-fd6h&A|cogJW~$G1d}nQB}}T>{ta30Up?#;uXcbe<&O_>+e$MXkE&Zxq??}JsNfHm5S-&qXscq(764qeog7QCbEp9!WrqwrGhenz)IwDR#d7BEr`~~pZnFPqGrQ~7={WSR4xaCSJ1_^TET9qbcDq-og$wHql`MM=r=BlO4pp}POy0zJ1F!wwE`&B-zSU#r;|=*RFY+#)BvI_AmK#G!Pl5>ABo=DbJ+5Mn(`SC5p3y20v$HBL<E??>@yPxUFn6YCE4vqf3Qg!aPyfJG$Xe4Ksq4+muqvs{+t){BH?L%#*qHE*4T<#2Ydq0l&#7lG8|=48y{=eDKRzK)q5hrzR*O+oc;lGj{#HR9e9L6PnD>S<1*D8frNN6SeBrV@HJK+fw4IMGOC+>rvNG=kVs-db<)0gzZZwZ8Wu0N1LIf<B1tgF_(nfZKf7pZ6kd07N9h&Ve?{Mgy12AdWPONTiQ#+}CogHzrJY0Qnx<8n>xe+yt?LeK=<^7Z<TshIA1e6hmz9(T%u=Ej4p6+?L+O}2aK)SYI#jt`T2rf+SLMYE{vg?tUte29UV{168%lv4Xn&LAva1MH0gB2XcYxsyNqM`BmN>33u1y6z7^_(r{}e~>KqaR>Y2MHXn0*7DI2q{+H5KQbXnzwwaszWGT7uD_ACZvXut=g=?)vyWX>-&*sXu9wS&?kCL(wr0DAlSx_KVp9QY@2t5%0xQWdwV%b(m{yjyRi4Tq5L6Q60U6h&RdowIUsZ*@kRvZZ&^=e$K!f1=5?s%`<X~5qumO98L>m1dRsNzxrG40!@$b=^|<wxOm-%>`RD`%0L@v<368Z0B{z*I)etl6N%vT%$hLKUaNFg5hh`MS0QOuth`?03dW>Cd&xEsLF%3e+FP)2h`cneMv_pmcwV`{r?Iv+wR^t&y!TPNM)!FJ#A$mj#8EuhGKC)k;QzHHf!`00&Bl`R);e1lMM-SeERjMP&4Th_2S0{x?*r)lAU~HU$)`c(bD39seKY<Sw|4<T2)=(4&Xo;1YW{pb0-g))DK<rrjfa7s&;bYwakJBb&vXtrSO*eLK5v{_mcCMMf<D`pS5t%KU}3~Uz?EiOUYi@SZvX~bR=^p46&IQ%{Nr7@iEOUVZjk_-AX&;5pm(3RAmeKkCW3>hgFr7>LweU|VnMsC37od%Zv)3<e4Z89ytQ{5XapXJAkk!!^zd=)yk4+23C2hw2$nR@GYF}nx^S-?_NdQ6|AY@tocXuhY1)M!l0pR2V<r>~-5VP3TvjP>CkL+-zg*%Y8y{vpri$^nS1H7brR52u))<wR7tRr!jz<usrCO`51!_~661OTN+y#zRTqsURP=*NEe<8foM^@&1eIVbEyr@8Lv4|a1cpNt$qP37{*>tNt{x3wV65G()-IyfRJ{Gm>FF0%q^|J7(Y(Wif41!cb2u3eQa#SA%KHOJ8#S#UJ@X3Z9$}c&!NCwp?K?=G3Ypc<j5})X%Yn$lF0Eu81k7$as`PLS>7weFq3Qq7BiR2KFf@$yo4TrKha<n0YZq-qqa*0m*m$yDkN1LUX#ZmE~VOosjSqDptB@p3M5f?=oT9OYA#l>C`b!xgBd27ch8FAOvN<Lwm2-<1#vS`A}xmlEUkpMgh1dO-_Vs2Hdbh>|SEg1$c2G^jeo5O^D#?(I_j<XCUrZ@%*=X{?}q?L4{2=a(0txu99j^6=}8F(V>fZ>DuOj6a98Qe*okW1qz_|(9%ICA+71>`jc_?lle8jlqMpGE~K_;oFaNVNxr1A%r35D=AVk?tAETq9^A$AQq#9)T1Gu~#@9{QDOf<KUl+0Dcg=|EZy*is-t!tM!}}>w5HnEQR4+(};~MJdp&>B&A8oa>gO9uukqQtECj4b*p+e3#~Yb@j8vEk22{O!BC-lCP3@4#FIZkyVd&BJc793?_h36j)jloU|aFrAX`Gjruee|HjvAxtMybf?R>+CFFV?}&#RtT@q6Cg^~Swx)o9CiA+SW38NQYE6(+9~)xsR%OknPPnkqDBjv7RADpm*S^(N48=pH5c$RGc9qfNS1Swmh|La)ZpC{c{H*BhkI8uuN<imNB?ncRSX&wDsowOy#Jn^K^?ZqMc|D~Zqwjge&zym!xldDNPl_j<i~L$|W)AHD#F^EZrVjztR!STCX3C-Y3gczs-Db_r=)xPQO=raUz1kO*hy)iyU}0R}23>9DHRi~y^fnHyTDlZ{(LUwV{5lCZc8DOTSqK27yG$}|nYR2hyt4l0}>ML4vl{Nx0Iv5j0rSZ8_{+PF*Ub1`%gPA8rT9CaWVslSj<1;^U1<M;isD*Y@0WEIU=#{Ey}9TMd|pXm@1URn~?M4)Igu0+c3J9o-o{H$w{L_d)L67c0@!sEmVS$W!yN}9ug9ArLjPVexzA4YVZ@FQyN9%P3a@4V5dZeZVcx2_loU0TTQE23YHudmz><cEjvV7P8K%0p3;eq?4SegK!3Wzv8akc)*2$po%`Nr}92)rv^8zx!P6YHKkgL=_!UVsy@CGOPzAYfiH`<wW(ZVYOp+B31|rC!Aq;%WrdPeKlS4AfkqhD_1>y8?_U~#Oo0PjugQ*Rxgc<PbrbxBJ3TP>RW_2Bi(_5B=;-oGajm5I-A&~*VXI-rbSFA9Lg~i^esT*$#v_}&s8T2*C|qW$6J{Q3Idg<uEEd+BT^`<7*><8?_*qDQ06}h0RY-4UUddWzHiE&4&i$wfK6<|&~>9_L!5Wr-fb373G6>lQEvHGRxb@<cy3*POd&;Koei{|9mWmMlV$geZL_PG<!0<uW0B(j$x?*LkFZ)8k#+xwd#rlI0uep|K{c1?My|babe#S$*xedvg@p=xOM%Tq@(+kKH|h;V2I58M`S@o~JJ~P2aVf&%LHG=in!<jS@Iw$~SUiQOHVoWIvI+&1T!v!Az28kz(j&6rD>ZK>w^oqGt{Djh94Nvc0yNw!G(Wow%D99N)KW>vZ!LTKFKuGVUg^{$_=8z{>MFjw5LkHMKl8@gP>Ut6aq`%NL*VT3yGe60W$IkyLO`JA2(JG?TwWMpt#6%Yg`m>c0v@+BD&)n&laWbJ>REY?F2DheLrotLNftwP7fPUS6+|*OBB|iyX0x;cD!bEyrn+Q$IwsRy0mO8?u^cGx8&6CYN;;?pBY8#x_Yrvis$uJnBz|upkVw4-+%%%5^1_9|tTIXbG*af|C3gK#cB6#18Iz4qjvIF#roNCvLs)G>gaLp*iY~Vk-3f(Op-#NEH<Rcu7FG`_rnV9Qml|o(xk3cd`iahCpm;9g=-=i0!fOkiz)ONh`TggR)?hh;>V*zV6PdQwUjETn{yrMA%li4(j&6APnwW~+jYTXGYc1w=LQMIIE^hNRKP%N-H`xS@n(|ZL!_{FsdRp^#=XtET?bdt%rd(OJ9nCWy-z_7l(YgJy2S$IO)#8zre>a!-ft-xUWybuD%Hb&+6HNLxD#CY{CVI|>T~H8fa|^c*QKg-EEI5|=Dzo>3qa$`OUooR!g(p!Twh5Q&zf>IN8*V4HBL~jlNrtl^1U;uluzj{sfxFGOer%|`RDDjklws+8!E)nN4%ig|Y)E8;t8(~lsWsq6{QQT5LpCLzNtxt@OX#GR_%Nl|6;q;6OzQkDU0>+*0|!z%l_DTRI|5O}+K0R@UvqONQee((bSl@iye7-WS1AnupQx^<M%uF!KZ6vDz>*@N<o&B8UCOG#d5F#C|KHFX$^GRbzxnx{rssU(wEBFgMcs%xlAR#2nxcv-o(G8QGi=)K--PvZ&c5!nipLWwP|u0_>=^1Cq{`#t6GFtvk;*&cX*w`-dx6!h0cf?aEx0C32h$X++ZzxBDfxv?P*6*@yfqX?F>CYGLWc61em3Zcv7Hiq_^SYo6&I#Ow_8WOUf0dMT%={oTxOxzp%0r}$rqQ6CTv|7ByFPV&$LU_RYJZVhK|ekFBX~%o$7!i!;C16*H@Ag4h=W<&4a1+EO~DANKX>&f5y%1M3~UMO{US3k2wqF7hZ>`XF7o^-+2kZq}feH|7wB2=pfu3P>A)&6fU!QiiJ6;1z*mIV$4r?;2DS6sp6j)B0+N>DI9;<!La#cB`P&?f+>=CN+Myw8h-}Cafan!$AJaHIm!pX*VXOHs;9*neUp-d^6a5Z;K#CqSAiL7ZtE<2U^s|$eWf@%tt&>it|F6=GbNl!90BzLT%)C9cGKp2zF!^cL~Z0(A|@+f;{Z4H5J#wD*e%UvUquDe?Dxk7E5kSM*@fAT-zA~znOe^M$EMnUtWr;5+*`4ZRbdc1xpL%^lSy>7j*#lyuMO?CSA(}{k$V70g<+VmEZde}Hmw0VqWFV(EigEi?h+ab>X)hH+CIR+p5kPNO;yO>-mr6*dWuEXo+oist8v6Bz_-tC!~G#QmbzlsJi8^a4=9pG5@i?Ho0Rwy5j{t2S<JCj1ci>KcLtt7_lW0IGpIBk_%PzOd&-M6I#17|_EZdq*P+{_$Ta*d=cvDl@`f4RYQtpANEn7&?8jRsZS$af_%UMasvQ5joh>{prvt|Ij?=cpi1T3IaJLtLrI0biu~fTd`9N9=ODgMspbXdTdD*PQiL@sgYP0u6|C69iXb3x#=AY-i>IQ!S{VbP%l|g3O3ntkHg#m~31a3~-u<}6fX-0<UX$0b1Tp55nzG$cx=u`AyBiy$xmoYP=9oiK3R7nHM4kPqPvarmX^<I(ol#QQ_8C1AEJ!pqJ9Gy_jhnc*4wmNS_?RX@`KGdAjQN?wsL`*^D*+Y@&zC0dz8MIwB!F{QmS{la<et!nTkEYBlEO(IK($Rh5(_}&8@>xOHJj|!=;^4drv}81)6jA#IMi`dmMf?CN5X7~`jkYbH%qVyH5g1@1iLB4<a2xfohbJZd%*ID*X~_7sn=Fumi?Jm2sgkk9Uy72Cgvyi!5Vai}3O^)rX%A0u|58W7z4kGA4q~!O^v5!2%?zosYvxuQ3ufnPi%b$<PfYUIZO_e^zRD@6%XibC5L$6&0X<$)Or4Ku`K+O^9!Oooib5R|ej`B3J7;~ZNnp!aeAsbLuW*Qy4xZb&*g#4CLYa-^X3X-W@3fzEa=j4<b5qfrf5j0EcCm4v>YDPg!S)#)t~zT^;Bn4N0MOHanhik)+@@%*DI`LpPyh(+IKP@r<hXa}P^Qg{V+t(m#4bR#mu~uOGHMMW6dkQ}ZtG@Re!SaekaMF#0X7-mrj!?^0xe04;n#s2GixrIu2FD5;Uj}H$kvny-EVKE1sR%<xi#=LB&VU73sLfh;fczWPfu=Q-X=MjYb+m#6F-6=rf8|@?8Ohu2c~L5LKtlj3&(uJn2}?qckGzj1odVyPH9Om#U&u6wlHd=6!Oq!Bc+bxM9vI2VJw__ONLi4mN!<!Dbn^e_&WmKqc-@`JGbI95Dp>+ocsqdS;+<|IC63O1?zo>qL>PT+aGk7Q~DAuoGUu$w)$&$t%tysIk*C<*rDRJ7*2v}A$~Ij-=t1$90p1@{ZN_eNI+AU5tol#90O+tYM2LFpI7;&DD?6?EX@-REtGrS@BQ&vqO?-s*r7o>^1cG8;Z|fk6As6<BGLj^RPDFWvpd#PeMUka-XN1t{GTl3-FJ=N`HUKr0%_V$(IHDf$;6yxq}ARJgnLAXOe&?Xt$)!OltnMKc4vbeuKL-+Aqc|6CHT*5!B)|(MZXE(KVFLXDU(?p|EVC1^i>98XcxFE#t=DpmQY-OLl>LH#ND<)kIc4&#1_}8mq@TMVhB)Xrt-|K+4(hv{<|^Si1&bvz9J}wrgDT!a1Up8F9L4U?9^`2Tw(~Z!$bJwC8GpuX)g62V=7B`3LPh}WB#oGg*au~h2pJoO`4*2-R4;$F;lv3R;Q#=Mw=z&k-Et-Wu~R_tEY@*Ml&s%0}8$I&Qxcc5!1ac{p=+KB#^2bjGfh4@sR5r8IYm48Yv9<vFoY?9g_in!5!5uLrS&7z>|3>CvRm91vUhn>VoB(#7K<C2kUrXm;-A%c!BwNUQmoDn!PPl{exwUZ|<w4c(w7|{N7?orkR`NUOuO{>v{1Uvgn7{KQ38<(&@A;TqJF%_AIpK%a^rQ+;ol`CV)8dNU9=6Abx7I#22}OXLXc+<!I1_y}587E1SAy#~g-%SZ$8hW`Hq%@B$^sAu8Y}UK{|FzIN7s)2d5=ZgTzlln-$~x1*a{@6}cF1}d1R`qW9S2$=e_?MjGY>W80ukIUUz&-z>H2|g0#-Z|ZV_Y{IZ2~m=q#GVakIfz8ixc+RKBO8H&T`t*@6XwP76F|dADgxet_-<1>2dBoD-h89{LAC7;Q>A#$f5&_3I{=l0GD}$W7iv;qyj8f<;2{U@H`S~EFkEDl{3-3!;}|**bd&RMvbW*w&&trVk7eU`?L$1-dmwkF2us%x0xZRte*~g{-f}A0kGko)3LR3y)I#G}C*i(CyzzQvqiTT)TBr%{)R;}tvu-mCNk9wIbmZVQDKKXo61rE-3nbCG_*+1bRD(R`_!+*TcGu~Y&xrb3`r=)x?0~pgYqylJ_2uniNuh7`ja2r#=u*VPju2P_UtVJkWuH1ks7OUb(+m>n;ubBgo>A7?(1KTWa!M+fQ^MbF+70L>Ib|jNEUzb{(y>qQ>>*BCKqk}Bl|`2`zld2H_4B9^)S~*G<Cg?QeO=u9CPl7}RD*8tw7tj<4d;$ZtAE{n<RWoUD)hc&x`yFET7lWl?Af1<6Y^xCt8>0^@G5H{^rlT~Di?{=sP1=wuVUq4J(!Olldrs1|KJz5R&j_b3dFwSJ{(pbx^!XCkC~A`Uf=cv39L+F+QOnnfK)ds2;w^V(~?~eO5fT#^U4Wt?sm%v&sutqCk&aV)R$7)#Rsy4QLOCU!gX!j!$TwjyM8ZtA1i8v8{FCnv|?G;eGdy-2=A;p+~|8=J#x!v8^A9Vj>in|!2TY`NLmJ=Q|A~p<`MH*qFsDzp6+ppE2Lo3)tMH1vYsB~LZT&4lZc-%=90&_Ht(f-ZX#h4u_}d(JtEN`zR5qkSxds!f?@(}KXp7c4IQ0_O{)K|NlwNELB-&Bt~JzxB`%2~Sc-A+`k0u~tcd-Nsyb0CsN)q2Qet+byxMiT6)8ViAZC}1ArxYtc8Y!Z?oo!PsmC8MaFb2r4Nh_)+H!>%1czzS-2jt-|4Adx3*d8pYS078Ik2eK`4AsqM2?p&BOMH0yDAnm^CF29F9ES4C*ujV_y^5PHdn;%d$C4Mg0^i2j?!4{x<Kdgbw(9OK1P=#rY(_!@3zB{I}5`CHwt1D@88w!0k;g3j*@Pbs`e%G6(MjNy>208FyM(*O{vCFGG9zn8g&gF{*-NT53Ekb#sv*)?hYZqfCj<LX@C%%OgBrRk9lMYJ|Fwe#PKIV<rtyD2s2ik0M!WCvMY`(KwXR<xH1956yF-ZH025OzwxL{A}<QW0*!%=3CD~7QivypdwJG)eN6bqDcBm6l>{Aw`=^L7N{0JLbnkLi*Dvg6JdUR}yR*^#Dklln<dR5gri?K*T1%46Hl~Cp!Fr5i+(&9kpk1*HbH1&JHcoe*;az)~)ETQBbS{`L%BvNcxiG&pNbk-8#aP&_I9tsBFo~^Aiu2E<9Lls|r463L%{mEM`nES8kdtxTJeMvQZ7?(gPhriph}_Y?Xi0h)-_i18)DV&Eo{DChDw@s-VpE)B;F?t%t!RMm_W717|2R*`@Hi?EEg05lrTTqc*#!%ytLo^%!d%^<YUzKSK-`M`GCrq>-~NXFC1zhV><5UFHbkF(KTPsU!VR?AuMJJ;X4<S9{&&Cpt@uS)oqLqF$%gsMc=@tDpMcuTeJ!<0inWBaSIVo?K%2a#q8z?Y6KlGXrvU;viRrlA3nbZ)T(-AP!}QU+yT;SV>f2UMWCpzf&=(U+PQVU(1W^YLjXg*2T-|zeu&D9kX}q%gS8`2C{M0;Tn!P*l7ENUu!H*1=%6f9mPbpSyd_gjiqpcz~19w>Qk5Q2E#n}TC0dzZl1RF`Ai`QS$%~heW@#<z8$2n8)WZK^9*b8Vt`keIqf<C2_#|Pdyq;)R%rqXZ$J9obe7(9y@zMvT5Gz?&<&W<TAph$2kAD(W)Qdb2XebI){X};uNkHjHAV<U#O(a$E^5%QLLV`QwlEd@}O=1Uuv?1>M6g)7|$4Af|5Z9NK{J)Gr0v93OPWTZArNKiAcbTuaGe{9ve5T9T8p?GMv_ZFdq6VwPv->xO(-8{j16t=}m6<2W$xA%m4u@pm<5NidhOwuXLQ=c!hDd$2DDXmd)C_C$C@Ym-DeN}=Uo4F%)#|9C2_u}Xddt&9t<OS!{l9I;(bjp-^Ygi!~)ZDi;%Y1T-M~p7hN%um`x(_aV*o1hgcP@G;O^etvjYjw<%qxdG#l^h;w?10;LzN^r$t5L4>w6j&10l^ZCU>eX2R!Mh$9Z^p7qhi?afZ_%M<UlmAFSs3B!y{C#efbWnfoK%mQ8@d9+r_pUB?hq7l;K44#2RJ5X1oY(IFnKnO1{0d~*dYlD|4AUtl5VFt}KY{Z%>5x2BIoZd~)QwF?v}GtkH)h!-TKU`T;Sh!U?R9a`ZJ*oL@pT`p2}l(C;cJ=P}?0DNU`tBJCZ5~HY!6NEUkWiw`!aDyA@P*>Lt;s0q+P-m6_6Aw4s8`H4i^Uy9#Gzk{QgzE)ORPsPtdDXQeJdxDI&XK$VNceaj<4vQe8Iw8`0b@ie`V*8;bte{%HaO`;v3p`{p>#o^LMd;U_PZU<yS45suz6OG!NW3QB&{qQm(~$vTpLs~%aBgAlP%AUWvvL_oR_L#<yP!WY@Yw_MVBe)fnvlBn{L`*uff{yBDB#ovwYD98Tdpm2JkyeAW%S+^dg+H7Y5b)Uu9BBMJ@|~RWRj*^b>{7TJ%nCouQJgt}S@n8p6wwQ*Xp10W&L%(a>k?!aRetLxyUrXbQNv#|nK|#(*HQmYbBTq)`<A$ax*h2f{4X3!sJ|^-E1>>ky?_5Vq`ts4E4QgbACn`L_dsFLCr`(b(uIP4af8d2vR@830mqdz3O*%vWq9V*)Y}&j>U2np!1{AXw~?J-9(4u%hPjqi&c4`uDS9{1{c45!{eSm~{lc&mI~juD&Du13pwvlB$PbC0ImkYmc3lJeADuV08S474*~=9BQp`zVU;N9oxe|a$6g=2m9W;^Un3#e+qu#j8cuvzj0v?QQ8}QX==bDG9rxqyM?R<SrNs7h!)$M$SnrvRptz*1I_0O&EyYk%*|<z6C}*wq6T@-M?iH^-7_9sCXZ{(zq^6>5NU9SI3eb>LAS;{ERMbcNX&pwEDTDo2gM`gy90zV1qE+zz(O5Vg(5FOZ-~0@)H8FEY|b@>b;G3@*yf~GxO)UX1Q+pV;%q~J&P37Fj_5C@`xdP!$r6->5IWPb%*m7m=Om%`h#I5w=Mi0uJI+31x|Q3St{$)?824yOAZzd1BnWUB14f7P)2ie{Bms2wj?QCR!zQB!0ZnRL1<e?d)yUE>9``>otB8qbdvrV{-UL0j_U!I<w&q!6isHKFilMQ*Rn`~Y9;*T80jPjuGcey4O8RcXrtShSUH`Oi*gnK<x69>h!zq^V%|l8^;&n*5u&9>1hgu+7QoVk!yCKNd$%I40w-OQ43R^qU3LeAZBt(Ko_Ir|gt$iz6XCd@A0sm;Mv5W=@E=w8jD!;y-MAwXw<K`idyiviiGv52vAeG5&1H)Ea`5`%xG35;BlSLTYQDv1Sw#Q#%dTTsVMUo0`YE)jrh}lCSxntC&LY9(QW3b>;S9ZmF#Jrw47}V5O)peZG^<kqFf0_5H$P6qd5M$fBA7HR3-oTJiDvG2>=q)KSg%%Z6iilbgIp6VPzA9-{S_5}suCSEB=8-YC-n>(BcO!$?ukt`hHgFz=&sH=w=xaMWB8uU}M>KoUZX7}&xz5lpAOXqad!A|0Y;)?sO=P5`lkB~`JHnySdUk*JpjNa&9G-J(ZTBqv6y1~i1jqWpOsuoy0<B%>C`pk(nu4JT{4;#eC`H7p%y-9M&2^Fda9A)le~E~#rLbDyKpbCZ!K>l7d9W+6e=tktGU8!ULd-JeQz%{<;g^0bf&?SPxro^~kBA;0F&^}k2JA6-%-N1=sML%Tei$dM1<q&(jRNX*4ns>hw*_iG+(&lH0Zo%+0#kTjK{W4>&KJp`QC#@$WJCy3vb>8=*G=!#1@6HIv$}GXRH7&Nkdp(HBWgXThDpOY^5)3CHHzZ1p~hx3V8YWx>J_P;am5UhyAJIzV&oWsOi(VmV>>epY4iM=_QA&BFvAx`yRUM~N6ACkKLde)EY@#QS5DaO2MYz0yt|&Z@v%`-4pqT0N(>;j(3}@Rmo#L2#OkH)$?Vq%^>?ZTHbldfzL{6g@MGfKXcODoj!dH08+jF=32Gx)k|A>Qx~?bWFYdDSbYsSJ$mMbcpEheobQ&FC9MU{PAqx|(nKg-QAPnj*gn|0z>8c?gC*Mtyc+<&ct|PB?L^3`5!%MeHIZ)#YgG9h|iFVovJ$yulf#YtTWf_aPNuD+%rvd`=GUc=og5;r{gc=1(x*hNWKGn0;<8(957*};^DD2HYCItN`ZfhXVstK`@%vY-@^s;~?T|*FUEG3WSQ0ua|$~lb2Dp_b7CqI=WME!b&<vCWbo?SyUQ44_<cQk=a>HoH5uo%%xmy2wnqPL_&GZ}X`fh0;M4<xo&IGh;EL%DjpP~B#*8-O~6M4lU@{cBA>O?+@pm-K!qHG?>D8TXJ&HztW&{6He?f<*riC~so08Eu!OB)K{>-f~g4zBPA_4d<sgyenREFUT&4y4`6!5o?!0x>7aUbZu{dM5CgUfB8sqA+>Fky%LhDUn|HbfG3o!H+q!}fFPlxWs}K~<zb-?$cDd;k`0}fxwDel-WK22$5P#MoOuXH!cfdYRGyDzN8^|j#4fC?fILd4CA+zabao5Mu%{U&T6udiVs?l!LBKB0=o#qTjY*opH9K!80TT%J8<g~#{XhcK4$2L)dUqr$C27ImF+PoK&{+ZtYVk<#!^x4w0}Jmg*_46W0K6xtRf%zOveWiklaf8Yt4B-$o3Lvx)4odH(8U1r>5WBe@N!KG{TDdPG${<g3;))z)k6UzSfgr;)Oood*y($uYo-Jfo!XU(=MO1m0?R22bjOZ@l_z?b7&v9b2)k-cBka(~Zh=G;_{#qlud?G7Iamp$8cuoXuow{7OJh#6e1rt3LUptckXqzybZM#C;RL;09Ub!oz4%+#=*AfBHls=pG3MxPfGCzXFMvLy3)D^fiq+J#7h<Iz+@BH`^It9so8~PVf;o^Ynd_+6+q^M(Ug>nbYEvaJ^9O4%?A;2PNA0jlyLZ>_pDt2LheV{22!aPb%sYvI)|<9Cc$GtC@P^^`Si*^Ur^&<;NOlB!<nJ>jx@vG+{1YNLvCAYu!KVz!Pn296H?Dg~1no0O8ujsYLn`bfZ^83;%|eO8Ul2qgoHYFmR-iah6)8|UM!}+und0#1^|&$vCyodvNbErJ)xpUC&EpW6Uo^fb6qe*HbhOS+AT?^kE6ZzsW<AT9FYPoofpr@SB`e-A7GQX-oSSq2BHu2OR{x)8NzfYW<c91c_aiHJ$1F0YZ{h);Xh{p+3(5nPwFK$;=>fkCRJ5n42=<bkszWO4jG!8>@I6!|r(;WF4qxB5)nBfL&vHZtm^@>r4{_w6&eO_f=(^OuvlxT!J*n3(w{n+tN*aXX6^wIOdtqt1^?hW>_r4beARrNiSKJDopU!Xq)QrPyG!Rh2o3a@SsVSWyUG;X=t|1IA|HK~4{m{ll6}%814%^1yr3K1MVVksY?~iai%caC58AdvJdVYOT&*QV~Z0$6Bw8ELZ{N!;xOmk!dk~G6fwK$=aJ?01i<n$4)VWTA`%vpfq?68niHGFKdwbm#lJ>=(f7|R#%U3t;h3_^z*;{{O8E}=gWjLG_`{WL(=UNixjSi<-hRV|X~5Q_9pUJ#ti5HBT!pMiAz!(BZlWTJfERU}-XDVcmmf|Mvi9=0qrT|zXIY_*V4sjXPLNg@WybE4ABPH%W`1zfV3L+Zo=_7g1&glf6N{iHB)71=l;>k^xK!mtaWS2)jZ^5Pd!0|&`4-dR6fssi%9O$XbZ<FSID41<;pB^GnvC?#p-@v>ENW#O+mNq9^-f|4*s<n-8sa?}#zr1MT!NOm1Ka_t%GdKYwymk3H*$?H{vxLiY$Gz3uaZ?^*_BS8jZSRvHouQ4G)(1roiS%!gF4<9t-IvM?`$9l)m?-UAQUHLL5MEpfykL7=FAOD@7q-(2$G$<%U*VSpa(gO=NmKnHJ{WLeF(tF6n@8;t6=j+}=Nlz1bW*5ZaO3bI>j=;u~2x3O?MR@P-3|8xHNP7Z;Y>0p<kJPQYZ@4Vg7sAv&z9f%5M!HfIoa>{zGoBciE$!_x_cul1R`Z*;VQA$e;fi`Bi)##vL~b`a)ZfPdlgStGi}>UrKRZl+^vOl8f-!@v3Z-Sv&_H}~Pxw6`F!w|>*&$E77e%QI#1TgTNC??0D3dOIx)dU0jklN#+!Vhaab@u*2I7P29spaGR@RiRACH9}QoKzmD_rbu8vXJL*W%f_7Eg*0hFrVFWiF9>k};QG4}z~sld!uYlSqIqd~Dzlc;opg{F^G6F_ITnkExW+(am_{U1ny|GTrWdaCBy@F3I+N=`hnVP}vCPzN3h;ZtNQ@+QUI&x(AZ)_6gQ$AbR#{PA-JzZ~4gu0GON-`OR!ji~kg0@(Om)lL8CGQ&3Ybrc#*aML^%X)LKDa3l?bPB(5)mX8NDD^-<>9M`iW$$euxpH#&G4ZaFs&=@948riVVIfer!mwiH4{(zXQ2<#u;Q&EA$ozC7QSm`mLD#ZnDzQ0wltL>*xpVJ7>%^fL0+7Y<gPv5fL@fi)D<r-Yk*kP87^S-W}>u7&)_HP6NT=t5a!5F_sYj73N4y&0o_kkKVD5_HHoIxA8DiW$<n;VC@=rrz{j`5O`CCZg|#i5&Y+n4zm6yTTY^9Y<8Kx?x;>CX6#$d2QD0={rqY`(9UWJB8@v1Ql65y8q}rstPC8h;nQT$dADC@R^aThYtH)#`deK+gsy*YXbQAEVYU&Mk9;tQ6fr4#nr^7W>tex%LL}Vj0-?l1W<5<2k=Dtio6FNNz-mY*02RvmS*a}oXH-(@5v_Cxni2WstqgBrYF%+9BO-<VocP9Pd9(6efA_NqL(cPj<GLuyF`Yp#c2K$&m%Qaidsm~S2eOGy0MAppD|SeY8za!bVbq3+fi4A5_)tjly{+AcS$j3*8S2ysXrC&P4?;R%24TKhm<Wt9^DX0ZXhF6TtidwFf{pzctP?P3dm2}m)N^GV{4<+kOBI@#YC!s-S-H_O*Tsq^yix?a2DrCMM|_hwGb>AJbr>YMd2?BlVZN87?|bDdiWl4bU*2WW*f;<S;M4Q26dKsV?$Wi*QNq>IBHfn6}>H3wneLF3oSgAzR&d3CXB;j)z!|OE6addqZW6AdQ<v&mYZ6Pv8n%HN8hkcrD(=n$s>2wrW%ouPmzkevotctB?p@kQI_CpcnLQ@yhNvjm$boajLb-=8I+^xQq;D$kgL@N2L{k&HRXi0bUyW*N|ZFRag{jv%My}f*vA|dC#I8k1m;;Fwhb!77&2FFAaUQz@AF$xq%>#uW|`$fW0Q**SE&n*u#`GA!g7%;jjPsXT<`B%TpQ`k)Dl<pHjB9aF?cPwu7ki8JqEbe9uX9ZWt~;CwaSBBE`Yc7oEen2{2k%2npK{mVxaWw3ElT~84eWx%Lv->XuMtuMWs@4f|HACP6;)|3kD~!V2Z+wIRKzi4S<P<ZIZRK-(r~N`_unc7IXz+Nm2^gQ)I*~M7Mi0u>yOgAo#}&m(8aX>d*^hklsH%;ct^pAQ0Lc%W#?cKoza%jbl-9)80GSey6kA@YDqb#fiVbpaigkjpB?7`(9w_X=o-K{afo9IaXzMQH+SG31TA<RC<V(vcKJ1h_s*W$y2C&z*szd$^hf>^SUwEopp00Buq^GvhwW>ib&6fKIcH#65766()elT015&IjQvwJ=yb#}0>C#&SKJ<8$Nf5Nps_K4gmXPp1o<F0?U#$-st#?nVc5R^hCG5~PiTS{$jDpsHI~p(`#j(b8QKzW@5F_{C;=my1+ea1yM9klx)j<QxDCZ!h}R>&l4@r|yGbh}q;1?8Vo_6>sOf{hy<H@TyA`x80|pOTn!2-OifnrIQD6&g=;BFp%hasP`JnThnoJ(MQs|J<H>#+UQUT|;X>YSqGXQzm;RE`26F6!oTw@H^GTW3z7uQBXMibfr%sxD)t2_^*CLZKGfQ@GxOT;Bv9p{t4{+kY&4;^esv!ztWcazY|0odn`R?{X9PF^8RxE!i)>#cmn>EjW)CO>l+b|}G{_9G{{CA6pOA_9nU^@)h`_tCf?Msk)8fp7B_6M%8(tFTQkuVif+vE?%F#%xEAB1w^&mCxOR;)mfycOJ5Mqo7#~%<Lm5+uOx0V0nb7yiQlaP^bnEe9wl3L9+1_<Qs+WZ$_|z=`I2>1xeE0Q8obYZvTTDn857yBBZX0n84jpckb-y_8Z3I8Z$Y}*nDCQJvZd?ry>^W>rvZ>L+jKKSu6&$N1`mKoQ{H>CY2iPVW3E(N3=t#J<q(CC>(EbNHlb7CkaG585)uv5tDcj_$8Vi1v$jWsBh&<r~IRw$RAMihmV&<HF9e}s)XkEeLXD1AipgO3c&-n2VvH<D%#)<Rcyrt`|e^{TLnU*ya*kUC$0T^pd*wp`t5&a!|%33CC`guSafMJ6o##(UL!?aV=_Tw%*6yv<kv;}ARGXHUp}W_YTywD5dEHn0h*YV;~#Z;>1CW^`{G<{=$$q(aR7J;g5Xi`BLJ&o`L^{RL%eEv5ue3VSm4E!v=qJScKKt65~udhVaQ^bvU`AcfZ`gcp|xb={l>?XlsB1K*mC2Qqk9S28!l@M{`Ta2F^K~BhY@Et%!m_-A-GMn^w?Iu5v<ma=?d(p7U)Y*u}3GJDqkRc(AFZF*L>xRrYc6TWJXjDA6yHmDSf$1FPGreOC13|r$~0iN}NT>hy{vMFw}>X{0k+sIb)cP-5@sah_2d5up?vof$7J=7Q=RjZ4M8J<g58U5)Ab{usG;<Oy#IZ%IHFF$p9dymcW}uEhanch0f*lb}2xHuBz9t@MVafs)Ld2BnLh~#R$$Si1?<`XWJ+8Ko+~5ey9TxX`|sE4f0s7!Nlvj(6^|822?=bq3?*|yL8zpP1;(fH6*NUs(hIr%5iibFu>(CWHL=vI2A`_X`9=~G|#ags|UB+EQU+&v?O~S3-P|3oOs*u8O49!cQ-+>SJR+q9C^v*mk=WpZ$l!<s)e4yLAN`-I5U2?cx2d0DXx8iVIpT!ZH-sg-D_wE*KBgBfq=(j<|h&ucuH2UU<=II|F~yxb4xT0+AppN4+3EOkMvlfLm#m{pvPX|CuZzvr5AF<-lWtC&t~w~EFFx37RAJxCB2kGtq9@-0dhADdAN;JHA;%Fp|ca3K*aqP)Rr3JgSmQP6W1091AsezbaM#!-aoy#nvPn92!^f;S$_n4Qkl7zk3CFcI)iiSW<lAhOA90owEyzqIxt93aWY2{+|PiPu*YPD3FLZV&C&$nWbJwm_@t^$8exo2D}nQXD&R4NPTd6d9<Z~gcHfFmg8bezoo+|`vG}Ww&E<B}36&IQJirLnnCn8@oLn*H(8|`tqtJbaE%;7GHNcekVLnpq1H?4SUK<%}{g3ei`5T&_Y`=TOxS&oYLWUGB>C~9cl04Af@91VJGKs4(kJaf%c$xN46ay$Dcq{g9BWg;?e3uO^O1U*_wQ=Wik+J)w2dH8JU7{V+z&b>Ja|Czy5QA^hnANZ3dh=(<7JG=)VpGKNt4%r73$Hxb9S&e_m1~dV$3FXuG^>+2NfPi3VXzwrX=8ohpo)C?o(Y0Oy{3wgZZ?*U@MB&Du+0Q9nTSVlyITPBb%YDzlfEs9lwMZ<i~bT!;`1w+#Os$y#J<G<j-<5%qm;>ryI?9KO0UK-iIY$1-x$VpU;Z$StpFa!y8Fx`%YAZ@j9}OZ`n82#_nFSOk(A%qq1%VCbr$j5KGV3N<-tUKfJ+Q~d=c?=>4DjYvGBSyYW)~yS<F|D4yBTRu(m^I{u(pZO^m$W<+7FB#JFt^Lz*M77+=Cpm69FUfHV1*h&!Y&tOjDvs-<`h7^6O45_=!9UFD9(2V3WyZvJnp2{xA5$2U77ZFGdaGb3IpkUZ00s>w)HC=4BKW)UqxzUkQ{j2lK&8#$iINW4GV1U;)@{e5vf+^$R_Dl~0YnHI|yiyw@C>Lz4L=C^i-)|x!|kmIK?DxSv5fS)6Q?#)Rk5lVXq)pkjgb3zMI(^xC&Q+M8U5FAJqBclEm@kTMzQmcTX)oY{yzz5f{C%=n^BU$CtM2B;MbAs#`u9O96&GLmj6n>$F`)$5b_*CY6(*eOPV0Sd9@h+FdRhNQ2U<bbor^yB31|E|&jy|ib>)7<0TOiGaxz2|sJV&satU8(=5In*W58{s|43Yd4LpY7<`7VX9N{^$@1cAL1hlQKs71+#r(au#>kRlAsIZi?T8oVjZZc-YE${#;=ajU#Yjf~B!2c%DmDjYB28vZeQ2+P{3C(V(PdrJqb9@IuRDsmxeqkbD?KT{#fBAiL6Houg_CiUn8p1lYWAk2EP^P5;z%4y$_aAHyc=~~>9sj47rhw5&Y6N{LRf_P#|nI08?e1?33I38C<Dx+4P1zvMMNiA9TiSp7}vyrWm{kj7Z@RUhrm-Y#I1gyxt<U-Oa&X^+Q^8~x$NQuMn$}=^Vb?%$5D383!HH4Gijhe~;wzh$t0P(MZ*C4c>0P<XucnY=bdzvLwMcZ=mI5ND&oC&3#Zm6-*_Zcxz-GIM2f+{;wO{6|>J4+izl=353wR}#ja&RPhm6wpf5R4$d-hU^Du?bi<N_?)h$BX|+><OZuE+KLYz2N?fZO99&&^Q00=?%>M+W(~Yx=hhv{@}Z+R7%)WVs^lpOgzK8+T)mC=D%2t|Lnp9T;Uuck2&h>uISOMh4K>4GPk@_^!e|+aZ9B)j>m!C^^5)eIy?;ZtLk0Q)lLmKK#Bx_+p9`Vmg5?DRG1u=KRNA#f$HplUMFk`8~uQEN&y!mySzbIj+6lxLl?rrazG$Ytkv8jT=X;WK;002hhPptZK9ayZcZap4G^4e@C_l};6tQ1IYIye6gS-N;(-QeMh%fQ`>)A(i6bKjX$xuYPY@&skF0CArYr^>frK$kV&|;R5=vZOHwul_?0~#{DtRUSvEnvk6L~_iz~i2(rm$J{&1)Kz7g8GKjGY`0`u9CWVj_-A^00?;Z(FTGHcap-KOn<8-EuOh=Ud5rP!v4a6zK+b{Y!!og`Y!z3}MQA@%MUX8eXBye6f)VifBA2RYQXev#i3RbD?Nzc$ZJ%Fa}kmHyVf>FwI9j+x~ANBhFlgiwvq`t+bR`D^h#==gBE{!C|+cW!WOjEZb^2qT1fyT?QB>(iLU(0Xi!;d~7W;X$nrmk1c(*I;rghUpxrtB*T)YO7Flif2kp92bY0HN?jBjpr+nBU$PM6gP_d^IE!&#er2PgP(hLn80;SYbVH1BVJN@E^2G9)aV?tC5VR)%QTy-=!^qB@bNPBbH>l;@Y$Il#Q5$yTC6)B2N+<Rf1`pc^_o2gm#;K9de=n%((J+iOQ|$!cNLVNFG*2&5om%p3BGFjoOVvfQeJ?aFziE(K4KWz|6*0f#4|kXR(zW^9jgJ5Ff{Ric&t7aNNlK%dnJ^<R-}VavdGmN8rWp`NtOSJ*=q=Z8DHF-FzG$iIb+31Ufp3qDCODkqK)3^S5tp?(j)5Q!z^<Z6*inwD<_yq(W6Wsoyc?>pJA?b;zp(R;r_Gwu3HaNKl@}Src_(azg=2(JTFbQ;p0}zY<OcYxO#+ceAHN_XANSrxD6Qvt&ZS}KKbG`3kpKqFy6hXf`ut3)flb6WYp6XyY#~MXuK4ab$5m@pYXqg^?_b}RaqRyXp|Qchf9h6QSWIABT$LY3<3XCh7>%kk?A&}3I2Kzcerz|8x-<vS1z_`g7RcW%Z{ZoZv~!c_B`X%2;v?Gytn&q<?r7FuS@p<`r!AM(v7*>+zUD%`in<C@CBt8R&USORt<XWz<ux?I36h?nVx;93j_t025=G6V6F$B5Oh$?Z3O{#3b9Uze$Sye9$)t-<voJ+N`?3SgS`K0N&(yGF{UE57u-+%CM2=2Vb9=-Va=G`;u(nYwxZZ)f6<c1kEYk=D)F|;#+bM^qG$>RxaPd3r&rn|_-4rYu-d|YmqVy-&l{89tqKQvb$6#VI3WO90L*LlU%;C0kut4RXbnWH1$Q1|62Mp|l&IX`%N)~K^oTz_c3s%+;#ObZ-WH+3t<U>4GFy*_Jrx1LgG7gD@gaXMC;j!gxp2)FJqna8Q+A_rm*+SuZ9GK+sTB$%LNC|qUb()3a_EHO{szYIG*}9U;R5pT6A4)7!fGzn*Gy<$Qrh|?ZPz;P6C3P2Lmb5p}7ZLN{^<v#5B#La5s(iS*VmOU~z-&L_*vPefo^g}^iGS-;c{KzyeKVqF@LJ8J?|}Y0?L{+tACPdS$joL){m)#uSSzH+nq5tnn1k9L{0Obi3l(D-0hJ&o0+{v8uU8n{;!ife&8<F5VfAZ}Livh^Qj5|hCOu`<XQsaZM`yQ75wWIQe=yIXIerl1Wq$=9-OJE;x!o#Dpz}ffcCG~8{Wow63NsPjIT1^q=X$aPjn_BcU&#(!1r(|)8SD0qWb5sl-T^7B%=p{gv6RMo%T_U)Hv;D#(!-e!=@4RxpV5CuUzhoMy;*r7V^qSw;rE;gvv39y@>Us|;I#AJ@@hxVbEosQB=tE;l8K_g+>w@5`Owy@Tt`&6Oe2i|$S`N^=b{mmme+@S8OPwP<U4TS`M<X>#gfH?gc#fDpYYcxSG9qfm?ePbr?pz0wX5|Y>vXmbihciE_=VWskA0jB>IEx$;xwpjjjR9TIw6Q}5sYUc-vvTfS2FIDD%B`^(vXR+Nimo0eoS}1w33k~M`&-7_YRw3f;$Hdq<IBT6F-XT6>e)zrgq~P$z1!y-0p*q;IZ~sT$bp*b;=b~BG>c8TEl3c2oxKw*Y9X#oTea9Dq0p<*2$;5k!O%HvLL3hDM_v~l@x)o2`B`VMgCzKIsuOj2XD5cfnvO|cUHD}MH+?6y&4J$`<H@9AL59s3Y86MFI70ZB}A2ZFX6HEM!#WL2vVj~XUZvt!5avv=yo3bIKO7Q(?1}=pd0fW&B-SnAZR2Jqzhs_5hY%#ntT42_Pc#-$<7bS-vZ6x?)NPzmnNr6cz$rpOa|UKq!Zcz1t>5TGgO~YkiD*&|5C)NehbXBPcU<@HH`MAxE@;ky-9XSCrxNRD8k$}zb=kU>v{TiGOr!iU}4Qr^ypzEX<mm;{v7PTj|)y_b;XYsJU5fR(KzZ;-L9;4b0#xaM9(8YVs^o<`>CdSavX!ike;t$M!Q5$@au`eNXqw3Zzx5TWp0TmInwYD5ol|u{r)r7_pVLq<=jXms1a;ia8564a}xuujl_Un%DOS*k)l6D_^KG?R7<|*i$&pl@!FN-svEJn20hv=i0kWT0nb3k2udqkLQ2rO3ucLEEh+g`sGpN^VMEi*Ta;D|m#gSW9Bb~HCid-G0&;OjbgQ5b87tJO)5`WGl?&$}4asJ+06KCl?#_%LlQ*OE6BYyHEo<1f-YZ^aow-P5ZrV#@ti5TrIBUB<2M+#H*_)Pq!&PNGNPFs8I7DE`6FGla0oPmVMR_w+SHtd=ZjSG!0q-D*21td^d$91;69v*YX}jB`A=7HPEhPYI=sj=inxVDx*lml;zPC{f+n;WX+HIyWFQQM5S%9t|+Y38!AGDo&;E$6BO-FkgA;hj`ER^O)YhqsgCfQ7KG$DotYiZ}bhPlIJE?ep6Fg5vRo6PYFeG}Nty*N%MRs7uY#k$exNlpt#eS(C!w>W%}L`nT>e_O*fdYcG^c&cl{e`&+o-=%lew3J_U0Mx|s<PBIR3kBx!Hd2e#G_;VK$~xghWF0IIsx}Kj2vC8sQ})48sGeu}7f@L5PN3>Cc|xP$l$kW#g?PBKP2d-gt;P+|bcQs<UK<MIpgt&5om+08%W10F9p%oSzYdN_cSdk`z$=;Z#8+mtcM{U;FJzjeg74ca^_*l~GRigbe2WXk56o-MwzCF;_h_F$c7cH_InV0>`QzZ|75}`_kGmH~x_f#DSCj|On-8dWoL<4wrb6Si*f%cJ56K8yEqos~q9#G>IfwL{-32$1-^CMZ$zT4<u)l1-oGP-<Ed4`5WIEo+WOqCsKLws&3Ur}F5?BG7Qn3R8x)D<_tV<f(nW;zcZ8fGTbzaPr_WM2geb-R7fEm}pV@Hm{D+6LshY!Gt@fdCM!>gyG*2Iwe2E+xVYcPY+f<xM<Rbj1eV4U!1u3|53?;*oRW`ii0+0tKeu!_(exM3Bi0j)sgdkV5T7FsuX`qrwg5!Z(;-iqAwmgE-24RT%+DhoeLOH<*=r1}=#Y7tX)NL`OYjpIYE9%x(=P25@yo~;GN3Ri4hvR;k=Gd18OVo<n^-W>Mm8n7a|I3Y@Cv;8)<NLZ~KpMyp}rdN^at~lXUa>gNPn`6Sl3K)&Mp=ZncWmdCjO1iilQ%4qSZqc1K`6Y<E>lx2rda#g#c(&ruJGu$!28@Z#;n3*yq!9xt_{UEXEF-H&T@S`E_x$>SVgOusx~&HG6G}m_w?dYloDpEr;t2wHrAs7Gl+Fo;jQii!L{M>=76gSP7BwJVTKs%L$Kn=x+qM>2oZ-_XL|XYi+diG@QziVr{c70e{(I>%rtLdJ4Sv@uFw0Lyxtl}4b9P9*H{*v;;6xK!S~W8OX80{L<7E3;VHTJXp^@%0qqyL#tvEn>X$i%yn~|r|^~UV4=qVaxppJ|#$y5@Yj4$%fwLn1R5%4*a3&XLk48%vPlA5rgc<M^@0w+Fcvz)%=yE0a+%Vx&Uz5k<ev`%H;Z`*1cSpD-jLDMbos9{UuaE=R!<-GYIz=JYu7>31rHIbZT{xS4GN=8PH(9s9x%hiPVtqevF{!E17aT?PLIJHYIt0nngL%5{Wn*8uXGE5<nkmK7*r`9v<Es#QiQadQp1nl|Xg3xu;xz8Wmlq~Y&TG9*=-kV@i=}*;Lh;Vo`IWB6Emop^pHF-(+m1qL-d;NSH+;9e|24}?pPnpE?i`1E$@+80Q2g$`}D^=R&50cqQ+cVv&ow~>o>rYX?{kOjGJYhZ3uB|98RkaLohXA1A!AMF^P1q$-DN9pCgM<O!?w`1{K~Bsjh(os<i1{&hq5zQvL<sI<O7M3mDA2WVwMqS46VY`IdH;_}icUxX#k(bdN5&3??C~Wa6!hdCJu{#tH+wbq4?DjhKN(*ZN=qjz_iY&77&7loM7yUFH>J=P6;Wa+lYPW_o*TMurR#s)Yy}d)5z+_;ZDNGT61C@SuH*|s)9<@bV8t+De;)TG2`4I042KDtjXf`yZRhUSCYKd!q`zN#<{iY#@>%eh4-ssC{8v-=)Ie(a&9CYOhh%htAYG^1jkZ3Vcs5eHR+oW@AwRvgSDw~++L7(0ZlePBV4xupOuUurtYm5O7HaC@?5gl2j~~HHl(*izxUt9ilq&kx1zzH%0Y0){558$GYSPvJ<?L>);a0Q_=0>_^Fk06pjk?G*mSQ3gZ!vghTn`w~{dP)eMuR$!jI*2^jc&0lU3lz*<1*dkIM{VuHdcr@QNVSp^lerF%R2`wGCCJnaL2*1J2;M^NmLP<c&D5{ZdJ2^q+i%ZDxg}N&!j31W~Or$Ij9j#u$AjCrZ8mW*HcyY^{i@1fTF<%wHF1Kd}>TMC50`lP7bW*0|^w?NQz-O#cRQ7wLTVNwVy&sd#6x;trBzSikbeUX$Kscw`k%`uW%EOxl3>^Ie!yCz4qRjHV7-UdLW88=#6M1PF#07^__lDSzz4`XALn1{|6q&POxlv;h4rIjH3mzG1OIiy+kVJt|ZQqgY`gi6{~bw!P!V07`)L#dU34iJ6ed7W4ml!kS?nr^Yl}srz}r~_aNK+d@?U03}DP9TJv?$ol~uw_CEOaMr`;B$CeS9xlR1BXRhcRlv@M?iG#`-MdG;z0&>T<1JAlX4dGiMQ(e2atElu&2{=-HCF!P*ozqgl8GCoQ5G|Os8mnXjC}NNRHy#^_bLbj|I$bCHphkn0-SG>mz=Kv`DC`e4<xVogVV$`}JD_x=&R1bV2_+k2Fat5Bza0XIPViOgP%<=bt|rxX?@|8UjwKK=evk(tm5YM*taXIk8mSm@=^1d+0u%p<0?yiavQ$wO(7DVqyJ-ZFYFgN>*9QKqJ#Ta}HLhZ^fF@WY_yiURU`&lzzDWiY%RzJiJ?E)}=Mqp5qY+PIe|YA=GOiD<ACHJWeBIJ9TQ2O!$u6xlp-SKb6_|lZ07=;2+x;oP@kD?xW&w@~7e>dC1)Gd#G~dRjp%a6;Fzo_oQsMzJ91ymhvl9<R4uA`LqbAHLBoI;t2L;<CrR-b#wx$!YD!qZ;wO)0xJICj{z6`r1=2-g{<twm|59VgpRVG%r{PsSs|MrkB!iCo2Xd_=;8P(crc)ifyr(z-ZWGB;`T5XL$UsXEc)#DZZVn3q7`o)l8+6v=$?4jAb(>mmR<ZhQ^tVe84Ip!sW>DAzlp(uGnHQ&GedqV_~Jm18fH_LvVI^rC?32|L$Ewlq(k&yMk!9go(a6fT!BJ0Fak5<)1@vuF=rffv&M0bm@-T`CkEV~Qwq(IsVWbXq7i*e~Vu@pQ~o^~Zz1)R#`3$_5BpM*3;W3h0Ui<isvaBD9nlvHhFDa70_T6i{P;*8TQ5SBW>jWH^u@g`Y<tu1kp%Mr+}=vBB1P*a|#QuwJ4>Q;FV%FV!Pntp@$y_g^O=hi6|eZ-ztBP(YpwM`K{!W+||g;0UuO;1LG(LxY?9P-&Mz+DjCHS3%NPnRe~skKFEcyhYN3}>;<JC{#V5r-V@P$IbJR`mJd*{gFalqDG%XS98RGHWdDhTN^xmrl)E-K|_cjU{l=iu`0(Zne}@KyzOUf1nNCDRC#kRooaZ83`YOyDBIgWRC#VFKtW7WQ$N7<{cESf-JwTFD95GGbtYBd4h>pig=)_7s2mFK~}i1OCMfg(OV(a;$cw>luNfNaC%EAfi4a9sa=a^RYpL{Qh~a7ncSEC{aw&_Yj!5k6V-6(>ZCrh$cM8MNYO&=DjtfH$EVZ%0WponYD|<9gxWXQ=R3^VX>ZpDtMsYbwZ!HnXtuegN^jxhe;{hK_-dEcVbTj1#C4^@;kQDA|Bt=DVNQ^!x!>w4l!>p|P)hpA=;>y5@GlF;g73iUX9$odawyQ=A;a(H`N+vRbOWtdyEyuHbnn=F;1^)P>ib(_?{!TI%EU84^8t5;*`zD()_g-W*+Bp;>=RqTt1*D%MA%1BWEnDI-1y&P7{LUJ`jQGHd78YND?r4U{>b^Rs?QcMgU1^fP^8N*+g$2hUGRz=vDt~i`{Rdf4ua+r_lhbAm8rLWRRx&&FN$ZpV~hJY=ra~}9w(>(mGq2YRHRu)A^>P)TobrT8Lu(mjWya~l!j|bWi`{Jqh3xEP##e$I$h8_4id5!@S(Yj(tx@`2C2J`vWT<IHTQniMB(*yaYKH~2=jaDToSzm@O|Jkm=Zg8$X_<!ak5rGnlutJ1TE-}c;b*bV`e|ZvUV){r%m4%J%V%r<Om|^oN(A;N(R^@8|F+{A}zo$Bq(|doYZc*l;>ASgiwei9}Nz2MmZ7ZYxbD36f>mV@S>_Iq2yTTRcF?&u2x}Q>KC`g#<%L#m^EB8cA8Od)fsC&S?1LZI4N`tDas6FtqVM(5#fB7)&`7b5*;PS(g@2b_)yoCG`aWyeZP>_;=<n*D187BrZbW(EbDExtN4FbHer~;n1G0TcVtp&e4w*H?+U<mDxO&FGEH+Q!ju6oOKU$=_%)V7?MAum>pe0JzEEFwoa@Ujv4Xn3-+yq1dj{4JqkrSplmm(;#wHn!M^0)_3n>B(PdiALcJi5HS$dN!qkHfk0UJxqbX+voQDz22-EalY%hSE1mEfq~ia8j27l;-XRSGNfAf1qlPkL%Jd#9#r1O~a<gHR2Fh0n~x<bwRHaDR?QEu^#JvfV-Qztk;7h)=LZ!D)Y`Q-vB(Mes1B-(p~~8|XKHYNVP20H%J7oQwB3BL%D9k!<REoLDiMX~MnmkXxMWVfq}3MYUxAdX!Dv%<j`ctC$h54DxQ?IQ{!N%BE&BFD>dNMXNjw-$OK$jU?DJG;9_R_q;KRtvre&SW=oU;eC-rO^-!`OaEv7oPxJH-R3I*GT;#kgKXAvh>`r$)3d(*dGa!1s{z^ILXYU7Fv?F9D*!%-H=El@Zbpt@%W$0b8qs?aYh2)~Byz9whDp6qYH0t60+w_$v)42|nh5LUCZj$qgd}z>aC`WK^}H*Ol7DFo`^47*LURZejsr*WCRRjTmAc$rwV`E7JNKORW~0G3mxD4X_hL7wgP(%L*qaKqlY)7lB%_*F8KaA5EQCrvoS_}KPGp@vKA3V4nAvVhw_np8+HA(?dL#qh5+q?<zBI(K&i@mohf*-TG`<CWMYl{yZA%R>9lN-vp}{hI%1cQk4=z3X@NAP<xClTY;cv)Izw65nTzUbjMz9Sz@RF(nkT$3xBXZ?tO_v2PGZ|~|u{!Xekr?ilm$P@IQz5Ls4S@Njlqty+Df#>g&9*a<&EsZD1Iz%<0LlOrLX2Q3Uo(YkFUS?JS!SToJJ8Gjr`QZ2yyxQ+7}_C?vKMOzDPR6BDlnHADyd}5q?p+<MyDSkg_14^VK6f0p@fstxzX78bP8-s;M-y%fIScZ+p9_dN`RJ<kfCub4^QPZ0G6%Wj4vZ=mDKPx3WaJ%p-?ENl)oX5-iU~Z2!Ydficm==9FSGT>3?^Y@|Q-A&|hTA)lgD2m?@*OHJ9o?%SFn^7Yary)f)Edh=dgHaZa4;^7sciB<(#$`f}lXb+pxzlX(LW<V3Wp*l46-g+QE+0gr-F15JiYCDMdWNltQxq>h<KR>G8E^k|Y(>2#f)BmDl(y5!T}L`^Z1ne%f-dQu4^Gl^XvAe_@`RTF434$HmW%@(xbSWw8*iSj>wTy5KrJ`6za8*A+DUS>AIXTdqr^2LQ^TXlSnSw^-4F%fAZ4|g~ac~F%S_H9@3gru~RiG$@e+3I<R+!QWm<+Ism?B!MUY;g^+kRRj=4k9R&8n6oQy<xs8f{FMUxJ8GaBH)%lG2-RZ2_@!#11&#ztLC8Oplq)st9sn(pmZ(U2bRckeSLHnUn&f-HaF531PB-E60t&5*Ja&B@<>Q1l#`OWX*fU~jj2{^-9}1TTWhVom5uh<58E{v6h~jBWF6fH625GA6m~oiauR+-Cz=I<;J|)J^FlH*Ha04s=i#)fQQpT#XcWEvuR0%%j6?Qq%){Bx<(@>^X|?C|kOqQp8Ku+prJQ!TbV{D=Mt(+BMOB#)&VE0uh`UO|C*#Aoj8HH}D$?iE_8%{3t0319DvS|WcB+<_xzw#ECu>QecCi$PEhZ%<9VMcYjj6NYco~xHllp-5WdgX%fS2hC0*#i|O#+P&gUm<4212f$jOI5St4hK-3VoI<k+N;8wWqyIr<CPPrs}qCA(m8XDV^<;MRC}B1L8t%heAcw0_R8~L?GE~grjVDNhz9wQQT@;wX7PS;YViK&oc62=4vv>-$-}AVLN*aX||5{*wGuWHjm!F?sCS}wt;xF*zDh{n#{7DE=)DY?k-`t;iUXx#wZf`S7N1*-K>OqH%$T*0i!?w6d02TCBlF-6iJdWOoM*I(03t+oF2Jx+P&&Y6o5bG*yMEklX0nAn|k1;^7j*vpjoS<{KX68T_bg3zTFF22n4=s@{biT)Dfu=^?CNy$0l&Ce-TM#1m83rb?m8-&6VTXTx>~AC(TVtKj`rr+H6VvRtbq>lggH^w$c|=={i0_wt|tCfXQP)_7P7o2Xgihu8fQy=iL16Z*GtYpHy8qIzWwg2G&YGfg!Ywf87jL2<p_3PY=gFw?Y6GpARE!L#>*~&b}QIS2L7DOWX2Sde-T1=fe=<3Qto5r$}$z9H^g&HD2x(*bvWOf@%aKoWBhE<ao+U22zw7|A}a-CXAaF5P(ds8GKwzJ#Ryi1VupS<g?XTVtAmeA5U6IZnyULs#oCSD_rxI82H3QpKC-LluUS$O`%H*-RdVM@X5dfg$BM}UrI8-^RqJRPv^q`%F5zpaA8Lq?k<{35Oa1_XKx4$Qww0>AYefj;?rO|qM5qAJlf`k`w@AFZwf%o^xZs#r$=Y2eb=#b0>^aZaa5(bSZ%EUXtzlxf8pfVOscW`Dx0L^FY)B!on^1{09SMScKb%~drDFj9B(ta25z&SA%jAQxaVH5_rbG8a9J2P@zdacxl+kkbyKkXY)0LfR;<87ctO{{OS}yjhqj$QqODgk#?K@pGz+4QcD43(wx7;lTvfu-rvn2laJ7bopk5vD=18k<4zq>t{_D<GSpJ!6Qb#GE1t`EgpE!9BGsZ$*HSr_KiRT6N;T7AM)EDglH7f~^wEK=(?vtBG>>~aaM$azsV9!zL<R?m)-ZTGa+3g%jy@2F#cE{|RMD=5z*1hUylLDO|G3K2Si(qsH(MMT>7xs*`ftF6__x+s%(F)TtEqx6aG#MD$GAheW1Y9#7{J{RRPPas8w)ko@;cFb1EaWCu1AbT%{wqK-?;RWLRqW^d!>F+37i^=WZQeBCy4Ctt(w+dE3z@bm&b*>^>uWTBHOwO=IJ-E{tAmg<{ILsRe4y00`#$jFL#3lpw=Jopu@;)zlT6;AaadkbdZ3LjCo!Qr9vV3$%>lhKGcJ(UQ$^G}^-Ab(Gx^dd)Gx}Z;EV|#RQ0GT?JS)e|0<(sD=}-e-bVn{Vv|?8ia5sXy*%1Z9QFWP0NBl|LurtQ>D|SH-U-hgVlt2o_)JzM-JfAFJ?c66Ai8;ztYePTXUg#i=+(+|{7!-vJj98~4-PO%$f4L6D=-9jP;%+w4tnivzviS|Iht0w7M3QfNLq6E(MF8%Q1L<Xct9aXw#V$iLW|rLEmKUI5y(Eq-auRF=mUFg!V6%|ex0UIqun+!!MG-r&g4-bBVl^D@_YO{1z_z^r{<n7jOHhoWI5_ZsA%R8HlnujqyzWYHlnuIg)?|!kJ{H>#oQ%Za#R{@eMnT*(CD$*P-mThfp*O*R1nw(-(Ri4iGv!NVCl9Fd!}v)F>v-|8xT|q$`$hRW6c);*|8gl$cYH%uA@VgUQb^Zvo<;QSy`gd2RIB8@O2o<$`6L%7nX~VQ4{_b{=LIWNXG%SwgJU`Yl4R6fif&hYS}iprE%o@n&;iKJBJe3Y_Fy(T$7_XVLGR#kFqlQ^U_7^4#IJ7h2}~fa{x!^|Ne=kHE)0t!4`Z=5l!_7k~cqEoU3K<lD-18=Y3Md;|r+g*MEZmm)M206fh*H?l%dp3lBa_CMXMw<qxh>nzWQ7KmkS*D04zNzvmkyL*2`VqeJ%=#)D6iWN*x-SD?Y?imo53+op})ld*RFi1}n;fYfwyjYsPf&A!!>@C;@|m87>Lu;djvESyurZq9RlFckCgljyDrDDr);PDR$rSqO4gaBL^t*yY(qv9m8k*LB}(X=WWDKt^jZ>ZH2VC-gQJuazg{{YbS&*kYKwbX-a_em<vXP2lCP-?>rsQ9zm?!q7ihOwqpK!(vpH_43N=*@KUK6tlxvhNS~;t_tP^_~iB|2C^WDO3xsjQ4@_;eK9qBMUn|Tee8?0PGvIjrbSjI;ZiY}7MAs>IZaMM3<IoKf7*Z?p7CdsGt=;184CgMc`L(bFLz@!jI9zqFJa%*+vQp}$Bb~(e0`<;B4=z)ftfffPLN56Ktw{DJ_7|~f~{O?f@BFP^ZDN#Z}eky={j_i;g}!o%OueVEfEd5ot5OM2XwExb=H6$!l5lf-CWvvAJjI>3_cqd$<xD-CCI%P3sl>)x!tDoaVh||U9xyT#!`%791yqxH2lbenO*9`0VH(sT#d}jDhe|S|7qTC{@ST$dLBFn7`8F+=KBK3gPuFxxD90h!O$*A_ezt#pe@)Po+=9ckf;cJ$29{!%lV#U6y1?Is-ETbL{-HLZZeE}p7`^Er$)1hO^O7{HC*h2p2o<Jc8#-<G#7^dpZy@1!&5-Uyr8?zV`1iEix~vW;rr4D<7U{bmZ%>zi<u^B7W;<ks9*9CNzs8e*-7g}%79R|PTyCHd-s&G#KCyo<U&n9z~AaPV>3Uo>X3`LV!Vn(kmj}6PgIT05WeS00c|cEM1T0Z{-uCSz<e@QhAJpB8`pgBrz()aNNcbC)l#1f%8+D$#gb#bXboyoA(Trf^4v8wdpBNym(W5a`3~@l`nZMQL5IP#u}!#o)|&ZqCnLvW+G8kh>^w#msbqOKJ~vP4Y%#OKe}Y}|!F2|ZB9&GL6-EJ`F0L?Z-d}~4-3_b8D0Ox4dmF(M9MZyR_2W-LU15v8lpH?Ok$%RIQe>dQm#kmhS6ftdd~*y}-52HID<`4}RuhP{AaUVDny?CV3qG6xoWU%07|ud9Kp}Hdfn;xqx1=8ZLQCRi?UgG@nQrJ$=NaVBq~_^J+a%Wdx@q^5?olgCde4mpWzy#Fa~DeyW%vE3!=s_|k?^@WUMQAZAjF~waT`XJ_``3D=tbh1Z3{Un@WR=2>k#w<Y@^}i1(cSWQE>&S^I8R2%uJ{PHvXSSqH<%BY-i&^3W&mwrnEMUoXXbnKY|PmX+;^Q=$ECBRC*L1msDl<sd_g?79@yU`aCWL!P0~or);J)%^F6Tpgx-%L23Ox4^cV0N)Pd6jR+z<%h~R`E}ix9%)*nv(|80Uo%#-${t-rhWA-EGA)#+~^)CV+5lM_$HSiJNSubyUO1%K?Soy*h;bfeJoLH<{>6l9O0rDl#P>u>a%;}H;hmZk^kX@@#tM2Pb2N;hS7%B@BRBSi&dM)kZXlG%Eu=S@GYIHYS7>a8HN0{haC$w{=KNeo>I&G);drK3j2+|GrB{4sd?yYjzS$WJz*oxY~o^(J0VUSj4feVM{9gjCs|M_;{3W`9WK*Hz)QYb7!e<HL;qpNT6%ZKDj6E*;Fq<byBZ1D-tP8RUNSQ2xxJd!Lyy#>ArSlG(`PECTX+<N^^7RDE^z_CA;?wZrr1@|C+`~JdPQ^T!Nq0RUUJ2<rn6t(cvGJ!}wxR1Cz@u&}s9vr<q$bn^!TXV)IY;l)}Hqu;TZv6&fMCsxv^uI}}pZtk+sOR4+QJ;m}D}f##aY0>4t7rI#4ZA1By29cF-k3#o)o#Yr+?vCqc9{I0EgqJ3z#l=(753LL5S>hLiDf<CWFHm}78qE13GBq?z9Iaa77}!2oImda#)owz5!xnfrt6{o$}~59an7jr1u|{|%z}Hd4Iio@TVrwMrQ9X?AkCK;mi0}Hy6wygu_>5oqmjj>ptG&5pzF=wMt(zUV>Wcn^YKuw`2|Fy&LcNYsh(2u11ydfEE^&HIQ4Z0g|1`5cDJ@Q7u&DvJx}ERxEz@9XuX&3y$wyvH)pZ@X@a*NOODG!mZ@F4aRV%%Hkudf9eaq!;<L)}3DET361+fakCdEvrFZHwU2z_K3)LPG159Q(i$>qGxY_2mQYom^OsK`&5C{STDud`rfwPbMe=ndEa}gSS4k<yUa?2GW_I?maflio^{lWgRvlgauJLINcUj$GRV0rhI8^&GdL4Cyxj)Z^%k(3>N_Q~`U$W(H#-=tTd(2LU^HstBw6P)R0_w~Q#_4yQ98~1~Y`Z2?@jdAyPGcvO=0&N~jw`2mDQluNC{5NMVdRcE^g2B?$OzPu~@KQ?%=fc~_1K!2P>QP)2khHjX51i-eoUy}GPBa;Y&Qju3anjlV+u|4pKM5dsU0%#XK$XZgb&8Rwn}AC(qgJ8qmF6s0RueHwiD>m$aZpX%`q<AAq|_>?!8k@_Le=ZRKuk1R@mlDv_v_f0?_upKc||~f89Cjy%xw7qh>DN^5qm-YrU{hQih*0>vsBva5jgQGQcqc)mFPt9hx8d@xz5GIj2t&CwBqoEJ)?w9y`9c6KmpVi?<(pEWrL&+xUWsRHu&6@ZOw!^V(h<2>yO6fKmvT_!A&*KIw+N>t$&P!dogc4yq%jATIGD(GNf5{RjTea;E^sfTZjcYZ*VZA6v9pokm0?VJoZ2kl0cMZ1r4y!I}Vp=DiHU=2{!`^-u53Pqj!#|GZrj82GD<3<D)8QJ+m|_*1_cOAUOvX&><UIsCb6XmGE|OG*4det*Ib5?{kX+gFHLl$Y!g}GqnWR=6$H(+BUCO((?M)b!M<-+qtQh5GFy6|Fwh^FM!fnpDpZ^cM*<!7c=Difa6)+&lb?x=6H_ayX(!{v*+IOvVU=rSL@&D6+LW82}fRy&vnA{_`yR!ZlaxsEliT9!I+5m!bO8uo-DGITXP;+Fa1-&MS9=KFUM0_l##DbStJ6uv%xA=l|R28GVLtT9QWFgt8^z_&5xWtHyCS}d823(9981ta*bN(py6(!AO&=z1v5b3H1s22=&0(e#~5IJmXzSbQhv6AJA@)CBJA43lX(IH`OaNew=D7EojZUR5)p7tkn9+gosOzVzL{hv;`(Z8a&vT<A<}I!<Uo`>Ez%&In0&Aqy_D7C5VtUgah_~d^9Pk<0?}D+TMpUU33gMjgN%@mz?hC%;}2ar-vdz%ZImbYGIk?<=J63WpyFxjr@P>!jAS*&%CRSip&8g8(F_|QL#`?DjZoKmp!Nh1fQ@MgYfj)RaY8S@^^1k+B{tXov_HCa`P^6;xYb^w5s)+l6LfHoVZ)e8lNPcc?<ne=#kdfMYdcYov8hw28^=$(=y26|j^$m>=Xf*}OYI1e@M49CW#gh#i(=B3C_!8c>;vD|1QIbt%gxHESQB^fhHuXxKW3q^Sk+bO+I<b5`7hhoEIWq<AX^V}t>2ZBeioU-Z`Gl!pPTuB64O_T>n)g6yb3uwrA3~`)!EEx+3{;{o4y*Tl}!1yw2zFn)_8|8#q&gTr|&fFbRLjOg2xy{4T&Mb>N-YNimqxo85B2`F;-sR)Lk!BM?C8LogqH`Q}A?Oi$i<S8e*lHFGyP8&-Py|@0du0-(LIDXo%@;O*w-3lS!Y5LNpW)!Kj&71=H{4#VR(FVj_c$J+|UufpmG0%+xc!dnf$5G|7h%$YHV57|~3?*lTWTE4v!vENd%t5415(QNSCA6LoIX?z<yXXHdE9{=-5eQo-9vBS|>JhfXn9BPg>mPg9uF$3c+CDYE3nUwrdE5BI}nahhE`hL$M3q$#&bUYu#1jPJ20^q#RqrMqplU>}9OofSr0j=u_;bF`rfTL1KF&mc|LN8Q1eVF#URl4o02MP~`=aqX*Dnx&M%0CMn^N1Y%UBOH-Nm3|fY8AO~?%fng_kL?;8AQ|xSE?N&4<RJ{PWg*OCz=6F6d_0}}4WN#==`SbUq3$*%4eU!p9qYxn2jP|jH||A5ijMq&tuW!GOpsV1(<1EaHB_lCJ*)AAazTvP_vOxmDCs%#D0Z$$V6hFl;j+Drim6&ol8|JY6FDi>?;BbB`m_tTQcVcqP{-8c&!enx0nS^KjBQLcr9gkFUWM1%!HK&q3GLy*{bdVN$ok>3H_oSR)G$an;E5uR4QxPlipaz5Md-o7m$9=@dWy;z>=RpCbgdzvRD-hqz?#qtQ3nu^G~{u2^sS-nAq{v^bgk6z!&<C-)tFI83z(S#0DuP=4f#2&HSNO)IIJU=@Ga@$H|j@`NkTyA=7!K8EM)>6r+15T(dYs}>%)MqqH#G74#U$qSfpty?rqKSc%R4lO>RDVMrjUnnQdqHoWdIQ80^yWSdm-K#hYUn6%5(CJ4GB6ZyV+CO_R0W`}8EV*%;yrd4T_S#rokfe8|ow$*vCOVAM(loj#JFPdS0!B+*Px07#OKTerkQqD76B?bY8cS8<6`w4b<Ia?t~+uEV57s3He1bV*}m1fvNckA2Rx#G|!VdBK>aywHQ8;&2O1lmY>~!P0Cm7^$cN{k6ka;TfJBoyf)y-{g%n?bZnRY*yBT8SX%w)`W%i*No*3Ynn7ifj7P9=5ujJTIfn12TBe%OWuA=vb>pb5S|fjdS5(|$>|3P@L_<mj!K-y<OsV9wC52ofcwZuUBV7=@GcO!TfxJi*<|#4N>EI_#vWTnR#|2u5yXaZq?-YRRqkj)th%EmxemtIKsRCrWu<+oTVe`ePhG<az2eKg-dghvUM`~B>h%y@b2gSiv*A;w)`eq+4{1EX8vLJRc6&@XzKmffzd%Ld)2k29>Tw%qbXDE_Vtq8VW4m$+LN{BaJ*`z(1nQQxX&yp<P*cP~WxjBbfxdrk4cO@^mtZWVJb|H;xhy(6c*Fo`^|fq_gsGx}&ivP_a+*Wsdw}EIMgHv3rq#mv(@t@L&N)o5bNLTU<1tEqmGsFEF<(#q@Jrbyb?S7XS|ycz6P4^{(*Q@vHEi9`hmeEW(>$QuM=ZE)m{TLAOKM4yvC;%~2tCA%_C+H;SM6VXz`?!x2uIys_q2o{+MCi{R^fdieH^XFZfM!MK-+VhsOV2yqsSh1t6}vyh2oUs#(6@&E`b;tX##)yFg0Us9~*>Os9S2U6lF11g#nMBsm26d<#gel+t8W<%0GOFTC)=ck$VvtWuyn6l%gQ|p*M@uJ^kK_tyS;3>0}i8=gI#$!CN|EQV$)@DbKP@k7%az^@UEBE%&86VE;mPLME1eaHnMF#*&4Jh*K`|f*EidA&MA4e2^$%?};-a3m@+e>kK+0n{P{g+oRosFw$9WX8}=H9wbOY$=M$>2U<30@b?ZG7(9{tSy2&4zYh}b1T(BM3vg=3$|E;Im5Id@Ot}$J#Y%bJp1ft_^HdddxDu>}@RX(<gJYCs#X1`gvZ@<C5<TODZ24Pur`t?<j{`8P1k|K>WJO~z4$b?u4!%g3)+GzsdXbn}I>orDs&qc5tznMNp?J3wYxUgPsRfi*vs?mPQ-W8?G;7xof3FJ6^wPlbh$7hO1kLWG#Rh#XSaWVpk91Qp2ovs-bdw+Wab>}&L?w^^dA*=NoWr%{y>MsD<+b}XRK<6MI1G!ede?Z4fDss+aF3iZU>Kz6h^FC~k#Nd>uh{Xt>6cKj0bB;;cWo@pWY=LgPND5DkEk^GhD^eG-<6#JuBtBbVQv3&IJP%SaCMh{+x{!Dbr)-{j+dTu0p`BQlZZL}qx+$VK7;k+kr*_O2`F99&xEF2lq*FuEsZX*`Fe|HFR>t~X&Ox8`~SSux(PTBpXX_4n?SYZMWS~rIWL?xS|9wid`1aAw!KTl@{5=U^-(+-l59!!9A@gKSl>?TVp&(27HEnmU>37_Ul2LEb#`UBH=euG^d|f_zVt?|dPMOmgNv>0UA5x^0nFWcw>;N<KWStYmx=|t^0+FDQ&D&!ecg0dS(uNDcxxiCAcD|wJt^*G-H_@tN*jCdf|-8g2pBy`NdP0zKReJj02<J>oUdasxxHEp0a1E~5AanA?U*kChE=>6a~!>ZPw6_{|NaHd9aXw3o-}EQWY1+8pg+N#CJ5|`{T}?4Ynlf(`$7gBCVPW@CSF>8lgD7SM9tv|_cNw*F=U?cY}mE9J;REfC!FCRBuKhjv1kOgt<U1U9tH)6DNrK9L1<6ru0IVS+@i^JMN;=!wdsgM@y2q*Ju&1aBpAgRVDB3xCj1`O`{$gK5F$$GJrG2Y`@&*sMKID$3^zM%zP^M}Wgut^;QxSIk-PxmaepqY!TzD`42yda9$@|1hlIPwW)vQD3mc5)Gh@t;$D@CWcAm#F(<5*yc^}1Wu&YtJsZDs2F~?`DA_P0M+mOfGGJZ$VKNmq0=14}vx8JsOL%G@5433hlh``jadTTn!yelUYoQ^uZvdakcVN0u9mF=r-Cg%e0Jwmo^Uu$nBcLjpNXopwP5))I5sD_1=N5a9f9F)ZNOJw~esRF}tX8gbxeblBKY$D=VEq%Oab}ZiaVV7=~DpCJSD%IL)_Z_CBs5yvJr~%4UN@uqGWKC8;f1%h0c%q!7)Fi^Z=&t2(9FuD*zU{>R_qcQQj;JT`X171)lGp@g_@|pY<h+55M*myFq}$}CwuO<+SZ$$LmXYw#4k0t#^_TB*b=6*eEN)YXfVYRcQ01_Ggf-d+&oQ%uNdwBl_u)DVI!42eCuP%BEtbD#DFItNZPCuC^U{Jr3>zTZfi#>rxz#mtAyViI8*0^4Tu`inCL@9ej%p{niH}vFu4B2nvcnB86$#C^+7eMT5A6-0C+OtcqX-1fuOvd|@-<yUOt2&bRscWBV$;%86rc58bF?n7+Jrf+=?tZ`QNXC?v-K%spUJFL8-M|5tu{77ux6A;6c9CeVX^{}){Y88zges*InWKoASUXp>U4sgNAl8Io<;IKzI-+zG*~sC5{1o0;g!?KkkpJnmGu>mus!GrsLk{Y?b4u%g+FKx76prE@ldw*FDAS!a1F>?*7hfCCHbf@=~o}V*VW;YyV(kGNXxWQ8fLJubzY=Ndoo#XaNf1{bd3}TLSK>|0j%=ua+XrKJ?)o3-x_HTq$n~E?P;&3VyO7$9qjLAo@Z<-@ShAmNMW)%TJwVmDU;xSk15V|rLTn{kk09s-g+)Mnzp=?c;|yXe=A6vo9kDiL4I(UZA0HiX-27=(u01|K}XE>`D-Rz$Ov-P<wA6fI)K^*vb(UQU5_sdf0&>22qHbwJq9AsGYJA}W*;`2&qf6Rrn9XfHT3;v+M;5oX5xuZYe2tb=-m~2v7*XEyH&Xu8{OZCmR~=a;|33fv_3XIjHYG9wQUjFis3+}IIvtvoQQre6*TutbP2V#BM^dM)Gi|Ti6^(CaGwyhEf9ecZB_BK06nin2RrK*;vpg;iw#GSWKpxVn-&?#))q$YU9b_cyi~_(T219OBSB>oP);akEnbrn;hg2e1=thmxtigzGP@IPy+Fd4iThU|`d9ol86P%~B9!Q(M@H&FL;nY@LDr^-lJ_=nF+-`Ge=YcD2fk+qp^x^rjdh^`%pbTp2y3K>YUySs1zUSNgUy$TfMD}2W)H_M%JGzJZ{kETOkE_~W?AKB<UuQH6NWPC;?IvtIJ~?(=YJZUEU(Q=+S2(<$+wo06hM5lrAGS#Nz!ab@EU1}7GGNpJL7K|IfX6Fyd0q#i*1%A2;i6P^j-hdMgD7~QFmx<<-|<9*R0oEUiA9E-WJ@OLg&P0-D``9ZQm?C>n~_-PgeV+s-~l1_j$090O0oG<zOQN{o=n?FJ?K(0bASq#<*StH&j*RHh#k~JX5OplMucr%q_ZYQfMzS)FW(GlP;B!%Yvz+A%D>uX?-uCeS*ZMkU%978rwoKRx&5^_uh@fAk1Y3d#UFPxf3aT0vaX&;<R6e;s~%mze{(eO4S$G7&uAP{zKW*>?xe5#BZn>Jbt9+NBV{PL|{;KUK6O@y56U0^z#p&A~R6-<s8AB7T`qSJgL(o4T(xi<5f>WA%biy*5S)U(M}&4=R?frb;kmwPZc<QRNwdYZ3{{Va>2jlKuy3hO@BNWhKK&bzoSP%=t+M$;NzYwq}HLeR-16C|Dd3_piAYj(whM0j1At-<A$yu%$B*Q)siZ3N*1`QDSq{`b&GGREB@rVt%BO^W#XTo1`msQVv|mYOExpkm0?8~_}F6D+ZC{8Rjw$#4;(z~=9EZr(449zQU8zu%lSM9FcOCJo~LLG4+Sl|!A@fXw`HCPkuHLYL(I3v18?#YA7?&xgznSf*0X3hR1;$W+Uw1F$teg--86i!K-b?sAUg^)y3qT>%)Fe;kgtMUYf^i;+oI3VBDk-;UZ%!m0JNE^U#)y7uyC`o4Pc^T5U1U!k*{_%O({Z*8uhrmo_n>#)BfVUx4sO+Iq3J6;Q-&VN&zFvghdtCaUGnSG28SjGZGa1v&Mmh7FJd`$w4C54vhtab8xgpMIilg^MUvS6>urlux@+sef84<$LraylXsq$#G{oF!^^K{K54UpT&Ft>x(Ak@Xh+z`ixFS-i)Cz$kXTV!8Qlh#IY6v-DlvE@h*2Du1nO4wP$3Np&9rQ-VZmc$WX!rDW@qf>!ZqwDvGQa)Wh2^GVF9hEpqJ)bh2&P_dV<~6o^uHn56$8Y_uys}mWNYMPXW>*nV_ttR*&{~_~(H|3>uQ_&3RTO#!iP{-ulXX7Qr=EE8J2yDhL?SF0k^~da(=ucWaHp2`(VnY4166VqY)$=x;uyQ#(EKeC4}1IImc1Y0Z)>7f`R7y|~>jI2G%8mvTYZHJYIR$jDWb8IMaj`8Q)j26UU2YV22TO|oIZ{4u+|*bOdB$OWn}Rx7T_L%~=wecy%9&w|jLb@E<j=BR^s!3ee^mBiVn0mufcr}U|4!YFrw@^&GjPhxgg4e^O$e)2TdW(Wy^m%E4vA51som`T~gaFy_|x30}7#_Kn7`lh1RUVd!8@R{Ik;RX^mwjhjY<$aJd=b+X_8SGD*A8XDH7-vJ99jkO#ImvY$0<8eva$N)=L+Wd>7T<h8$E(M18Gpwfp3>D>9vHLDbX-<mZw9St<(?WGKuG?++4n?EJ{LTqeC=iLCB{jLGAs*_j|+v6Y-73(xU*`NAB^z{@>b^-T+_@61_Ex$bvBD+_9&D*b$<wi3p7BMV_q%~5ZU`{)PsyWm&Mb81D(~zYM54SFvZgWC&1?Xh^uf<h^rz~*OFDV02#l?V+r2pfox!)@k+YtI&|H_TkHs%Yp)?OQez3fwC72MV`&tqr?7g`{;n-<Y--m!Q0bOPGs4X?aXG*sTXMX&gfi)EkbW=kdu>x94RvU)RW80$Uby}W@SC%iZOYLmO|O&1#gJ=<sY&MvKAR*GJr=74x>L`bgaR>CW8OFEB#Mm9h?WO>e?a|QnBoq{O1t+z?d{K9X8`%M4`+I?`VI;0$AR+oL=r1k+PUqO)(Zx*gH`t@HN5c{`ZUIlsfX=yTUK%u*7vCn#o{UbRqufDQuFMjeu==Rmx8kTF-_IfVg9qsLlLB??)ZBNp#^Jh@$uuGTozG>ePK7uM8Ei+dXE9V;1P$ZR}X4=<&<ybK0(_MS-W4;FKf^_7Kn{Zs}1ZmEJF+<AVf15m%C)p_lZHtIYL<jEcy)i&dDFtfj2s#pm6c5m7Abfy)x>*PmbOf!KNy{S#MymRz$EwiYfd6gq&RHU4()NYd$L#=qK5%r1Yc1=EhnI0QdIsrsN)fD!i^A4*-HpKxp*?D_*9Z;XW<7Zl5LAO!BpQlqF&I-PM1#x)A^!mo8ERL0|oMDoy1Yz$Nfl9TAy%zD)zhBR~9hz?D_N=RyxVl(ROjJQhgc@>R9-Rw^MXgW?%p;`9VHFUS0djbjg_m1Uj!4?}rFvRnFUaHsS4#sH#f=IT5Cs{qfU_vY3RJxpvCAvHxDA^>le6{@H$195krSh|=2u;+s*OFu1N9bzHbVD||r<>gb3=<V6gsKLS!>pfqe8$vZ?1=p?9VNNM{6yFkyGK+OXSRjYm_gdKjucVteWewqb0BNk<YVaVKNb-24(uDzYni)_)(M}8h4mdju!Xw-p%iH+3%@AZ4hfM!cxHaF$T?bUHq1C+I5F5UKh62Ue5ta(b%Pd@V5!3Q9-Xb!H2$gB&Ksd_E0Mv-Hx?+Q;D_>3>lbPx!laW#ZtSr^EG7oP*@sxT4ST4!id?MsF`TRK)(u+$ANL}?e=YOq|5b+1T4?ssc)Q79$;R|wW13*_8<37B<gXrSIKT12B)X=xr=-8tK9xpY4<sQ$_9qM~pc)(7ChR$&MdgaJe<86_P9jeg&-<8ikNA}Rv!~j20EKuN1_8;21<Tyrv2(79%RZy}85y+F^yKOfN56|uc(@1oHYJ(0JKRNEPH1>k%xGQa0J!XPMAa43#OC8Jx`^_vMzqkj)IhUfga&6a|i}E9*cfv1TZG`GdAT7lN`e}rfUlU}PO9x$85I(zBfDgy1NqjForO&iRYo8x75sITyYN);+C$jt>1N}nvZz<1DYX&*0RAU+CXdX+->s#-==kw~Fu`O{z3V#Pa8-eqwjC6ey4DcS>o1HFFO!Z1<7T2iO&IH=8Z@H$3pviq=ZZZ})qCZc4Xhz+iOC_!oI%(W?4cE+|N1hFDGML9h4wFduv)c|N(<gv94P^<zfL^zt!jg{L1{E`E;f>f$Q;hdPWBSrB!P^M(?=Mq<gx4VsE-LrcVcdZ<{&kJGbOx>5{9`TFf%YpTUdP-f!!z#`C1M)Mow`NBri&M&1w*ug7)@_IyjU3H^OUg<(Si3Zq`?DIA(^-+AvGkllAkW6h4rYL2N-pY6Q+zxUGpHJSw-R3`j~zx1!sc_9&IL9`q`Ru`qk}n8b8f_uC3rqWK8+Vf(E#&8z?YIIvA*0tNsiT2ka`_=D`qjAB}HbE0%5rqnY<_d6cL(Oj1-wHkEBw%@4>B<=hp7YB4&sA)N+As~Q*;WbZm@Dd~n@pz*RukP1j|#eXGte4JuD+*kTRtkjpf8)%wK+Yq(U%fDka36#?(_~kKtTV#ahqQsG9j$@Er5Sf$!;(^fgXrl>Zj-^`EtWu>r-JS!k8&>~?q>Gk9Au+G%=+zT7=a~ndkjQG+$n5+$oB=3jck%8p*LP!dTaR^vFr&eVLwh9q@=4kD%LgyTbO3sZKf<1j3`e&UO9lVis+Jjoa0)X3i;un1VL;^x6$?X&Ld<4m0k|!agkV!#!o*d6@ZZuuhd9!BXxFSq!kv>Ul65{sM34+(!{wI<DXTv5-W&R8NjdRTZz}_V=?UTkxx(%@^6iWT<uriD=syj@F5g=thMCmzDK)C^b%li>!=0cVN~KyP09JX<Bm_pzxXCO{>!IZptXy3&YCxW^`a@SMx$G0WG<<=5IGQj~`U7X3)AE3c(1=rGRD2YYk)f2#olqf~6Gbb?dcX^l=B-d!C$C_kyI^UQNxLejaL{|GxP;^X^<GBg0DRB9=0%B8p3OSLce$l|3d~sSNvf&{ac|lchtTH6U3WIizc*XiaJ6hMe~$(d3%yP29-Osy+X53^GYr^K;*Y{M&I`U0MNLrMGgL@zvw_dS0Rm~FUJ|_9+%N%6w=fYgf^%#}sTc9nHD<x)ek!x>1atZ`h$>INa;0HtrfrG0$fUae#{Euk@_)DQQPh-D3NOG^CXdHV1)o#&yH$85>v_Zv;UoO9u<BofF-DptNS)aI9LnctINC1#6C1gaFTqR`t%AhahcDtwTMW>cn}Y#hjP9^%5UigT7YK14)%IcqhO1dE;t*|CGJtc*Rky-$P_BXKCEC0KDK5p@N^%ke%AyeKs{Q}xlIhjzjcuPaS*E7pc#8Z=%_HQ;v*rC=7p+XLvF{^`q<e>?gT*A^b)v2M)B*uLAzhu&z@o`|x1@1Xu0#G;OOX7-cZWiCZojS}0)seC4eDFU!FLBJfBrSu$5;$vw!jJTgF_lzMz#COWn_Z)ELaj>r~33jLuU_fn8ll=F@zj>6><bSGn?-r@r1?iibG<xzck0O`HW;H$G^(>{lkX6mAvW|ezezwh%*FF)O5cPi=XzhV^ry6jqh|+=nM^AkcE2nJ?Ai(F$GJcyP*rKhf31VlAnL4uL2+zdktV@J0BO?U5e4%BPmFlQ2BgaeuU;b2@BEi4nES?9#))Fto3F$0Sc9Yf#9dd20(_bud52N<kv~0TZVVQkw{)8GTKWQg!ErRL?a`jZjnwJvppKDx@?3^GB`Y>TS*oVsVDJAj8c^zo8vyxySD9oy@9=mse#3}F4G1yjhHg4*}BnT&AihoZ5%psE|7jC)^~=qIH$^63B|$Y%-U~85)IYui;MRpy6iCp$-N^Il-Brl?~A@XSZ3OZV$$^pr{0Hgw8lz9Y0}BCMN16wYt2!x|FlF$fQiC1AY7vXm+W%p^Ww0LIz<UoHgW30dc}Q$@cntAO(d~;+C)cEAt=$ZwL03wP@)z$(RvT(Cd&NUbE4lN$v9B?`mR4w1czVyDGEr-hT`3b;_r^FN5=4a*RdgE_^3e1P1G;${=}F1#q|J;x--8RR^1tQ`9=2v`b9yHdl23aSnd!CM~NGz02sujGX}O_bTbL<K^&EZfPzC-iXH3ZoplYyK-n6M?qnkf_K)CHbgrqXwFV;|ekdx3QG=27X)tQwR$rt{0`^5+nLojWB;+NYl&ijCI-Rhy+f%9iMEHGCxH^SDIbSZ3FPE@i+<MwXd`P71gZqDXS8Bi+WxweAU4BvdwqW2BJ<#hTYftU~Bbd0%)Kh}T$^*Py0748Z98lW<Fs&1r8QJlLbyXsIad(khQ@)kycQb1~1kj@J<zaZD`~f72A_2<7D4aLQlO#tos48E#59_?6_x9pKz{iLGfiwtvQO5;6jbi;f{b?x97{*7!Kl*;>!t+<(zs_+3deA$sjzD0i%jg&c;Ks#GDiHn-x<J41g3xQ*1&W}n@J296?;+3uu5n`gLYb}U7XX)E<KVf!Zv}!mkt--P&=eq2gg3nNjc+;?l91e`+T_Vu%$3h&0fg$wlYuc`)`Jb7ZkhsCH*9@!67yD|4B&>f<`M_MN$E%F4uMGQ3vB1EWxA6i8n2MSGM0D?*F30AXkb5!r)oqB-LqjWHWcF6ohP^XM4lNcU-w8Vjl_BeqGx7nVQ|_3wP!%1mJF&e1E%!ARECxu_J3j~t6u#W-GdrSVUri+PC^v}2e2MKlKMqcNp30?#XO+G*Yxd1vLvIgwK+YK;n#q}3t74g10g$Rv8nRql64zt@yi5V>z4IlU<%Z9=D`L%;tqovavSM9A*u+)-CHxjw@-q@<jFTsrpTG8plqgZA&mt???y$$D7rH2+ADs>o6_+N6qcL$s=0g0<jGo26UrGTu-==2@CWT$owqNUMWvMXxPw6`{-+djdNVneaZ2%infa@&>9wloe|K_>>NWAiDO50Reb&T{?aqIdBn_e$F)_8s%!Y?H#jq9<lahnDr6uY;lJeveDUX6jvi-%cOJTxg7wFRwd-P{igXrE~Fz{^73su)%xiz#~(auriFvktWXX<K+(i6;Op;-{$IP)vMH+`8QVYDdUN#Wxtbfeu;R&7}`7oQS}YlK!4RA7MLPLNjrm&qF_<fbi{>VGAeRkZTI*zKhaJZf%E!YZk&Um$S`GO~p)ra_BLlm-p<LByo++e`{JkIlQ%zrrCjQEi8?n-54#rDgjcoWWNq2!n3)Iq0$Upl|b`W)!{EJYkN~ltQkq&H6g*W)1p;P4skxmhQoE*RK^HgAVn3n?^C5!k0!U_%#f$(*CA<fmh2o+<a2-2JTsiXM`5mcD1s=VE3Dz-&1<n_qX|(-rWQ;rN^Z*rMxUyEmx(5y^No0zc3demjA?YP?*vGbISX%P8-<+hinD^=uUT)d+3jAp>f%h8NbM7UD8^r6d$dTG@@Srmk#HAPXNq}AEU51v8&bJ`$S1hrby!=;nrNX{f{G3P}-z>`O-twgE$6OUIt-((hM$RNg@W0A>L|Y<(dk;K)D*Y)FdBGGL(xfIQTRcRcYhIwlY%RjdW*<TrhyWVX%MV7}4@#mTn7S*>yDUmjI|xbU@Ml#?iC3t2x4jzYAziCMj{(VMDv!#GRrQdT7>7*Ms?@qv}l!2$z`gyors~cl&rpb&OQKAds)qiIFm97t{R22K67Dhsm!yao+f*=9bNae0VJq0aDC(?aa$yhJ&pIgOTetYE{rOT~!;xW_?{Ny-b0USzBQ)L}(S3Xn8ePm%L3($qRj@tlMZ);B)T47oK552Aqf8@hyq1hj_ZxB0JewCB>rV>d>aLuWc?Y6WT~b{zsspdw`&%uDS3PD(J`M`wGdEb7xm^P^t-UYQxp7Lm^BM2$btyCU(M~iCrKr{uE^#qcwd#x4e3_n5SCB`1|UZsoE@zvg=8Mh99<)u3l3}r>%ht)stSW-B^j33{Om)gTCfP63Vd|<VykoHp+tFA*;nX2E5$=b{DLTojmvSFH|7fa1LN+rNV;-+JPPdh{=S7Vghbl^v~=s0l9$;&hab)Om3SP$jx{N5xNR=l`DZ7LDA4W7^xl(dJfjDyC+R@wId!Vl5rR^5U1O+W0TwcL(8$k4w~~qc>#+_Kwqmg#|u#i##_gaNdr$xZ362xdgB-M0!?z{m{=RSNO2=d-w#rtR2bWKl0bFcD9X_$->IuSIWm|oh#sX4c87>oa`U&;bM2Olge#?B9(813^^Yv1F1i)58LWv?t&}vWm6xK~nBI}=8fL(3MwAADERrI(BtmSvjrpes6m|q{i(k~DP(2om)d+6J32|MQL%nu~r-v5pUbn4M?%+uX;@o6kl<9upc;P88Y4I@P{qw+)8Ho>V0E=~;i^RY~_JqIw2(tFke+n1LF#T_96IZ){;2Jt06rxtARkEXn$aQdvT+lAcee8pK53Riun@RJ3hX#fTMF1oDaFj^IU?IKY6w}F>akp@AK@8?>3GHQZ1N&+viiixSshxN9iGH3lI)npMo_-VQVS>FQxVD&|+HA>}!zOAvPp6t=6f?*fZbb{=y!_2r!sui;&2{h=qhDGznVZ!ngK5IUTiIsKlm+wE<y4IwpAav+B|0QD)lxvN^g`vm4I86jI&4y-Zli36CI893^%9B&4(ii!8n-j2BHsv}{SdiZTShdxTi4Th{?FU^rI=}<z>D_-C;_Fx1=^Vx@tjE$$I}*nj&FBN+DmIlcHLmpl%e?qR!B()=_A2F#x$w<o_-dLv|w-EF@v?y+}5^qyzHAD*_;17Imp=jvx%M@JPl)j)Q7)nmx6iBBh9%xM6!N3a8@hw?o>zMb#;7pELS&C?oYpfAEVLjF$jOPBA)S4D~7#4t>$7ew<>jkxwKMmW#}P$?IFjv3$YH#vZ^-hL2aXX@Of@6t@+@&uF4!&JC3?$(n|Y39mk?JvoWYvgp27-^Rubey2c`G55(7U^QC1&6*beGs-q&5JR>5uW8LXQ)DZ?r-faELyvsidPXkfuBiRx@se=|#d3r$|xpe-IsuztQH6oa6jN&*Me^udKi4fH<Zf9!izP1+g05hn$MMkN8tU03=tl_WoFwi^V`P;uIA3r~yhq3*orX{)A1K(Gfzl3nVstSzOjkh@}@=iZ)QL60ARhxDQ2Dynsh49R{jgXug098?5LDWRom4KCJ7~0|G6T(v&ykMf1mX@WCreD5UuT`gj%%qxicG)C@b2Q2|ngYdyA|Z)tfX0-!z|LAf79OT4$`g_?f-x6yq|1t#S)#w?wPo?Qg&srI^rP?CGt&fs)ZU;qvSn*tn!FW0EsuM%`%!_IWkjqt76x@8GG6*YBtmrKQcJbgcj4zD>UOYnW60_T#3yer0w>$><be7R;p8S~+!v@-BDox%{h^Gdu<8Ucns5JCpXQr@FhSemsI$=^z%mH4i7~4o?5?}A8jeaR26TlKQd^r+ZqsFL&(}jgn{PqC<}exN8F?6TzI`aJQ<98!BKV9#K-_}Dq~^5KjVj)cHu`1T4D@H$GU@3^n+HUMA}SU9Dn}Fcl0Th}OfFGeBXND0mO0zUD+r+dmK=IsH|TGWf}vh8J-stHMAJz5I&Xwa-UJ|X<i!1qPy@Y-f3A_>%HS5mF;$b4BU-c$${`iZS9=C@+M>r$FJWt>+}|bOU8s)~Ms*3s-j<Zaa|6960^=Mwba<Q1`cS_GK9DLtoGd0Thbv2JJuhW>_(S=i_JjRu+-!iO5;;7M2Frml-05`c%@koU4;@4WL^HkGe=Ogu=BvpprqYrmrk*?4<vZC`g@FZz1ueEP;*@j27s!#?gGI+iGw=R-U<KtZQLzaAkY?_e$l$t762nPHjL=$LbKr0800QpZ+|w1hWPpFhU>E@DQfmZ5;0p)H%L>uh_z`$|33Vm$qV+czsrh7OQqZW@iE04bs3N5yPc28@6G9OIl)I{Dqhy)-tjsct=ub2sQ~nI*5WD7B#-~_5%xo4dJ)YX<iAr*G5l3yMCj=(-mSp0V!UF&mnGxFi+T${$jCC=<oRm1gx-=VN9x&FV5XCb$-PQZa!vBczzG|m7&3^&08qihEVQ?tQ?eE#bC~<UcthJY}CP+l&dS@t`ILyh3)S=EZab7qhO8$sgA`<ul#4G^9M;IEQs{_A&`yV?Vh2QG>2a$VADbx5BEnmHm2k*Wed%s>6&HTKYX<!m3RM8dbmYHR{+0~j~Tz9+KNsh%L=s;Mo)&Q(#0hFp*Lh&$?KuySI8WlI&+UXE~v$s`M1K$RM9K7;ooc#@99!YW=yKr($<pV}O8Jj25CcI6GYAX+FBz_&w#`RjmL=}=2G+S)XZxv5SLsjV?h|ki&xzwQw#sYlSOj#Y*A-ta7fiLOAKKcSLf!XB!m)wV`fCeT2gkQvH>Ihsy9YbHbKH*Edp$WbdykrlstvL2b_kP~*GM{XJ?%6jWkq7(Z^&YE6%eL~<6a3bcnQE92U2%Xfvv53h1(b?*`xH0JjP6?u)`syLr;!osyZqJ_FMmmtM&`>AIT5~R{*hEg8vHf+<I@QHC-j<917j7WV&J05<18gA4?EzEqQM?qy~ks=?lD!+>k(%27aqOTTXVIGd$y1W_lZ3PM~nf_ui>tv7Ogzyj?e9*d7#zlkl=c|8OQDf31{h{>Y!Jto>iBkc?%m}5MgDBnB*cLtG?fJH(dG!d3gZP993QpHQp*2jjyFY*0=FW(V42vjd0fdhf<zjbdR4v7bw<Z@lU_a>99^QAnFYO5R$|n;HGjm-X;<nQs62#(Byq*ai-8zc+6H?J(65R+prkY{Z$k%M0OG{D}@V-)6PA=_BL8HCm~QM40D@ni+`Bnky8_j1<qdiB6ginht^lXC&zXxb^=jj{|C-x%&J?jNxm~s(JJs1VVk!_@{pKxgA%W|Ve)v3R!~aGaE`&loxhb_;3+zAY3A1<Ae2BBqC##mZ!-wh=2h%IgF+i#h)yc<LfSdj0Wn~SBiuI_g3&?%C6GhJGO5EeFAn24t=84^KLrOFgAfBLs*P#L9kmg9)Rd_>jUq{=Tr1ehui5Tgbd%MFxzao#1S^*@=dlg0p1<DA7$Wmr);&@3aL*~o?PWo3yezgsaP<$nxodVc7Vzmd58X|!MmOTvAtV#AK2(7RssWOR?xbFb&QpQl#YZ?;lu>YR-46tKXUK+Z85GrqEUX{yl}2%u+}mO{k3_pr@3^e5G%Qcyk1CW;Se`R}RG~1MTh6y)JCQJvm;A-Tw5|;>bNi{*0aatM_b2Rvgo(%|5GF`&Fu}lXJ=(i5%4-R;slWM^n3GFf{8h1S7^^Sq(y-3;D<AmUAf9ZkRDsg!e#y!OF~$sf>O)(2c&O2zvqIjsL8z$w4q|KQH}xpzM$<I5;hFxR-q^rxXSByLq#V|iWL(nBPz2aB33SLz;`DYai{E_1x_@3=zh`WbDmBV)TJN5ei<0DQKkK}$9TeL!!V>HIg;4#o2*)Gd%NLsw&qbth1`dS?s?l5t+y<0W#Wh7WLi7d8Ud5;APxWV|80b7{&c6k2&skf_P`Gmh_S5j}l-BfaO*gkR-_OHo)D{MtP*;i#foA3eZo(F=d3URX#Y{yPX-jpGqqN8J=ca8Fii6qwQQh*^PO^L`=TnHa2@jx8y|=maTeK&SB&I4<geDw19R6udWvG~uS2HV>645B9OC8ysfaAX`^H{1>35AsWn0q)Sw}wgoutP=PL2hAd?Q^$b^Aw*))K{b;byGnrlJ>r(Nq=hyfAInIL(#(;bSDU19e*-sEwX|w`jw#99yh+d^(GvQO)pQ+!=f%T|LI9{u*Xp++?9~~`nF}iY33u@WuyfhH>AX{<&Mh23*iCO8ht8kWsUpmCl9%Rz3lUkl`#4p!q{L)@!vP9B0yoaeR&``5K@D5##-Bh_&~zl*J(MtIKKE(F}QA!Cl|v+PZWW#SeOwE*U$!uS;tV|O93}zlo>96=wTe~7%kkYcrm^SU6l)5@PY=6F960CG!vky*zL~>5HfDA+$oa;gj*Gi0Wbh904)HW6R!6UKa`;=9eGu~Qw#)$1PTD2U?4jp5ld!g*S6&$&S4ZV2+cBN7{psqEpo=>`X*~?6oc4?Li~6ckvQ=1mxp+@qUSePLc&?Dw5vUH$<VDQQ6Zg<LH~sWhC;1eF)DItEQCI!p^1hR?__YsE=I2XeLR+h!>Equ`eCvXnyW8yBGnE%8pPARv7jEWCZn)gv8Wfkp+TEVm-KICs@@&a1QX8WH$oyNF0OiU&q0N#LxLQrBJI*7rRCx{1YwAlM0uDxA|hgXVwgk?Qy3!&2qB6PBOn4IFakmp5fKp)lA>A;4|GN)kQJOgDJn|iu%wir$r?*5qah2yb$`{1F)rYa%{>fZxT?4zlFD#PvZxKZsQ!-hsy4g+(P=uTWEcWTL+Dx8&6rgSS30qklVq=`!&XzBr=B8yP<`Ac;OTadg$?4mh(QJQEfiQ&+7@+UTdP|3G3?h-Dwz}#+oaT#tq?WVCZV!G3{J6FpnbkqYkqX$==FYU%m`{W@v7U1l?CCdtze6Buxh{JY_Jv;tAR#BO-s!dD;m6AzYqMIe^Xq5|JSavBk>Td_dt3LR%q}pU2%T?_3Og{DPfa4W;zMv;v_Vv_HqDsbpi_#k|ZYqt`|;qlxh(5t#_2D>?%F$^&9B7i!i?}=D1V=99{{+U+f+M01l{-Ai|o9N*SKvwtJMRyR2{zMYfs<N4elQ5EUO$XNAr7ME_UdE^B!604mf=J%}N*#xO{3j*q|g(V{oa)Dfj1Tr^w1{FwfYWaw5tl~WfMzxZY7=Ta<e92}m%zl(ywJ#j-<FjkXP`r)dzC!q}(_$o~l#l3?M)!_8w3PSoccj8w7rzS|f!G@WhHcN9MtW}aZruYIl)|%g6aq+Gt4?9IFFstG*Vsivf*Xz=SOJ(!oMoD^)mY3R&6EL3;QD}|Ckw1nvtSlOIVI#kvr>#)>656$**_$FrCb977E7w8S9=QvmXH%knU-cbVzTGR7c71VbbA29|Bsy6UBJ_w<hHF2#XMM3rVAO0&>cn6p!Re0_$JV2S&6fcVdeMK{#G%d_kx=bjp1_uw6X=pf2<b3#WjvIRqoxgq?Ip=~M?U1JD^`fWGX_-?EKo0*I`UbA5}E2x4vPu>k4LX&rM<H_SjJAeoeE<GZxj$94nZUUz)+1#$1^TgLtRup5zJ*q4h!zy{U+iQNvx@1F7z_o_13>iJfNqME`OoHvdhZAx>og9!A*+F;^D7|m0px5g6?zV2u?WV33UM4I47K)Mrsf7Tm91LiD3jx*i}anL@XIW6e*n^^I}Lq^C;8zArhEe%8EvqYgmYv^`%3Y8h?V3n5HjS73!oV6<mKEG#yV&dH94*OFwhc(^h+7;o!e$kL8W^vAZR#{4xs{*jICoAj~7SeCL*pDdd0MIwNt$i1~YZQxZ>T;j8(x^@cCvlaj}o(?=3O3W^xP*q*GrSJ_Sq<B6lN$4N}dT3?tp<#Dn#?y$_sEWIFH?_t+3)!?*iL*l3o$L2WQsS+!8Q;LuS*!G-XfYMtz;bH@UKE0R#xO%S59SPw@nshI4Rp)ljZ!DU3EpEPYf2TavTtz&H3&}YgmYSVd7>uPfSoM;@&VykvJFNaT1OoKqbn}Uypf4?CXj*@#=teTc-Z45?J&^Ei@8S_S#|iY=ByyE#u#+SCl*%#^YbYV+F|58r=<CAiB%C)m!J9`B3R>mXIeLW2y0c4V0SV+C5qtK<UuG{L?+^uutU1;B7$MtjX3<Fhq^^<Ytavr;B1{}i*RlqJC7iD{UjeJnl#W4QhA%`WTO)M{cCqa*k6Gh!#-;{}*6^k!dpgTND2W5y*jG_eP4Xv`57G51n)zfu|2K55SDfyC?sjJbFhR<q8M%SeDS>F+?v<Na&>1NQAXB(ifz_Xjh*gk=y1q>=jX8pekj+WQnIPM?)FJ|1uK>n<g&j~$k~UBYpfmq}mq13RAzGJQxoKw!T32GlEL&@Q0CWIw0KMPx$6Jx7vp@jNQdm{}g82pp3=NbKlc=t8Rp!3Cq8WD;RT4Haa|)^yx56!?C|Q_&UU9K?ivNWb-E{qlWn#FfVp@gCH1>Oa<VvxkHy~onP=_lV7JOrM@OZ}NsCK${=8Q(J%?=jbI=^34dMBBh7C{_Qd0SFk15&n4EB45D>kvIt=@H}O*dfu-%VlqH?(8)*`)mE8Tz8v};-F<L^f@v;GeMzjQ|$SM4`s00;qb#RJ^9pSS<u|bP;XenNb<GS8#Ie{bPT%iiYy(wGtr7X)8WV*{|awPIOJ)|O7Aw6HkB0Kt*kJ40v@wdSf>lME~1z@wfmT-INiP(6Hj-v>)B;oM?F8&p37%(yq0zScDKqXiOi6_inX^$GD<e`UVk%IWV1ZkdR`|h@^nNvb+7PbtUs-sa)wk1<FRg-{v#?woQCyAiTEO!KO<M`%!+vtqIiy0T@f58NMLX%1PoB%;n89t!h?l{00KY;gpq)NJb19+Zbcpp3<MY!aDak^0tOHmI8ey6=p0TE#7x!E=V<<86>$t0jG@7!$8uTx67^N1XczZ=RSAomUWg(TsF$Hn^&C}$S7Okn6Pd!Kcd^T)ML0E@Owor0X%M5IxG3qXid92MZ}PLOrX4G#N{bBLjRJ^osAN_y(*c150CU0s3<{qLqoJT+ShNPs<pI<Hh!hW)1P%iW0fH!C1_T9wARqt`02m-5F@^*n#A2Si!vH>)7ysGFS^HzHSec%X+<-WlcH4qwkURKzK>Dnd#SrSaN$`#O?><Gx?f$oe+I<xT+BiC0?tykt-L<8&C)Ab_l^SMnlhCH4uH!|PN`TDDz87i+YGZ$J8;9gN{}~^O-fT7jevGJLWSBU~ZZEOUC0n=0u$+6~?WKCC=n!V5Fq(=8D{SO;kDOq}r}OeW9m~wApK8NG1GJaLS{0SGlHQ7R{4r&ng@{mwC~?r@i>|<c3*w2@*@&7}D7@wOi@2-PZy|Rw$g4PBHnJdlH`gBO5J{ZPR+oC!6G@FUn&#wrC%_9qBBFY-MQW_j&h6frwvdS5cTIJENWN^2dItCM+nKziVS`>up6k;zea%*U5;ho{|C_dmj6A&wiVi>UTjpW8dGW8T+0~H$6m)_As9yTC2zu&US?6COOeyWk2wS)EdZnF!Md-jwCQP40#gUGN5n0SBF%mCEggl-)7B!3=PFUOnmNE;6jobrtWk*|2^2Xtiz);dSP-I&O5W|3uQkkXS{o9HLVaWzLH~RRE8KWY~*-lr8Q&$TsHSFc=4+s|?SvsmA44w~=G`m-I+cM?%@GEGKfPw@;^tn7)J(&K@yJ^$1T3zPs|8_vIQMphZEOw1&5ijQ3gFY~W1UKkLxn7fZ@ZnGO!NDmYZAttUp@@v<o1&9(n%GiUL)r)g+#ebm`;+5U)G)GJRL|oie373i4npvZZ%~7)Wv(K~=FV`t3a1>;ccbtQ&ugdQU__TQ@jy+@3c|xw5%Ye(SaNzI7W$G@)tHrTHF@D^Z0i*EhE^$}x>2cC{+$W3kwlJdkjIbmd=QVI9-HxTWWgmzaB%`{{O=ql$jIh7`MEd98f5WpG8ek-O7gn|cq7QHUgiM7>jD!t@i~NVPjG;Q16K^Pr@JX!>VPr>QH--@Yd?^QXBwhIGL|wKEy9i7tkBL@lPK7j`ZUqO3n8n4e-eS3x>EQrhoPnfWhs#=-V>W8x)1H<#Ar;P6s&=MI?MCSrn7<%2ynG-bF|8!gP3CGXyAOHv6ScedNNzONlcq2#<<b?_bMO8b9s~8w{UKI7)LMf-xwBMWvencf|NOXYIr9dDgdHjfnTtRS#9%X4+i<SC7TuPvBNFngS|W#2+3PvN$=cvs5r+5Ht`m7X5r@*RlymfXPMZhOeI_40S_&FGbB}Bqv>bmObpF1g$Z!yM7RHAHJp`R^EL0~d#(x~$yMWDt)oB&8|SHzm9il$+*33ij*F8c;b~YRV9Y#f;i}_nU!e>>V1*tRPeyu9qy&t1bqtDXlBC-*?cSY{ql}bz)O`^{lR(6)>g6a|$zw<zu?Z*EZ==D@R?SGm?Y9UH;%pC8%Hz=(<lWit0mi$s^1NYt`|$=TxFM3Y%C6AD8X`v)%2+uX*EtQ5I@j9htBx;?-G`v5FIlWceIi-6lyol2yJ$b2^ge={CSU9WEb`Y>g&;zy;fk@KuPlj&gSZ=H?59;L?9TBzPR1M8uu#zD+o_*`;}_Y58n;C5NsBp3*j#{kwSWSMP9PT1!)7QXavk;40Oh3U_a{>=hp|41XjaPn45j?9IAJlxxtxMSJ;o>hy{VuXvGIX?mgiykl8Oibgcv#r!W3U&@279o3)B41E*`=sKX7NpB`pR2We+1p9f19n3_FrtAMC%nDxZA5ygz~{>IML;DSxf#<&l5l!HW|TKqT}8=Nb*7?{1^!yULYEp@|(TsSPc7MpzyyZxr}M`RYkXqgf>|nj%`@7I*aWonNDiv*@pgq6uk3>QAWphg2nKrp(n!qG-mVgcG;><L2xyH^`WGf?qT$4<Zm`=c+GS;zo}=L~HzBsn<g}UBxEWv`f7TW=L%#{eg0x=Tf#rXdt3*8^~<<3M{T;SAZ?uFuqG1RXtY%MQz$2<Vs&5$@vfvg^=M=)~4mQg>1~ZK+ux$0Mk4>GhR#c(s<sD5hJn`Cp^->nRjqZL(g}Z$qcb?pMxNGUS@_bfKF60MUoVa!hOx@shfxqeh~N3fU2O<#zCA<RzJbRe;>ELLWY=oRKuMLfmfx!^6Gqy4QUmwrW8sP$Lwma*5P0ZV2LyV<_*o>30aUc@_qjPiQ40jIFSjWU8INJ#xue*+VKKPHIe!@B9L%Mkfefq87W9hD=wVldHUmF8l7h+TlM>BAzA96o92<6HV2}ohAg2Sg!4Od{crf%2>L)-(dIyi7d%x<r;RUdNDe!=yj$^A#;5#@vtt2oV?91UB*(CPJFst~tSyla(s0L!Zw;jIW)BluEA1dm(n;p&?cR+`r8uslo{Q<W=kq#Oy`CpgH)tR|=fG4$U0v8KJ~yS>5Fd$d$2^QOxD015cb04IB~7gwkl9{8iDr3m>B>nbAZ543-@1pEID@BpC)$#%FlqGido?H}pB6;EmMxrX8Z-`r0`be-?`GT8=0MlxQA%p-0yexpMmH}eI>xRCV+K<{-x5c<H?P|=l@Q`*Kd&`M88{fLQRvaBPCIr-qw@#mL_6*)&;k{d6zuE)R0mnt%|=jU<!RCAIE$IlRBkX3#ALmneA~1pcC_#n%?}t|KO6u^b-pot?lTgDxA#y2);{=zxCE^=N>2~HqG899OyyES!Zh8f0+hA6z9`~@V6`EZJbOYQKbv4m4*<6BP`jCh6yhtPlV1P+`v7(r2$Cf_#*2PLwoM+|Z@YkE;fkzZhM2>K=TOpifg0qqehE)?cIxbe>TJOeUY={eHMTvjyxXusWl}%hH~}k2sMb(m1o!RCfcy3*PTK*izvT(kmT-`Uq7}UYL9tpP|3#HR858)9NHQjJ)_$}S=<&N$$)Q$@=?KZW02i6YPLdDta(HMJAMv}<p4&c5^+9)-nqSCsRfxk1HaE>G`uxiZO0(^PUKsR%MAW$MYU@b-M5L*qguXZkpVCsL0uWV3aHC`hOkX52r}68xMAEZWFnCq7ksR(8l_Pb^(H+n>Sw7*&NCmyq3_S+cw(}R8K3&SozmLcFg_D65*(PZI+H+~MJ#R1Eb_8L~TV#%HH*`?w(gH9-6|N(JEN5*V3ZFR+KPI2_;h^3i+hX^jq)pDb7+2Sk7y?)ybZPSyVa}Rv#^#oMLR8_XY*H}~mUu*^$(r~RfK?4`X}nzH<(O#snG~H;NlDX5m5zhPEw3ott+4H}jR<(?qy%-BfsY2n<e#QZ^?=lz`G5P^2wooHwE?ZyEFv$<kHzzd(v=Afaz(rAxGe;Dq)@ajc|uMMA5ejY)dG;kX}WIiN7u7Ut%GsgT#xc|{JojW+2&V#DIK7$Z@OSZAO1zRDH#r$EM5KcH9annCv2%?#R)v`!0r}S?+YEpt7sUn&liE>#)$e=N9V+ACNE7l`gqp*5baG02<f6sFi;@5Khz<4=ee`n;tF-kQX5f@VhyZ6Zxy#+y}xDiU^<PqZMUGa5Kl{a^t?J`&%GA6NevqDIY&pmA^@>RP|`$lpGTGclFE#h;PF(n%BL+J>=V?opv#3X>BGxRiNZ$FFZ8VRJku(IEO{L27+hW!0WQ{$Fzv~ikU;aEFq98V_(0gF+y-SxhaS8Bucmjsf(_ZJ1@o1fKTeT$<kY&qwB+Wf@-6gaMcs93KDkXD+QBW6_5;NXqIZ_J$5AJN{Ac^p!3U}j7wm`{;xD7!h%cxF-XYp_E)~uIdkWgJPGVAmuzLfZit0&lqQf@c1>W&41MVF+joIWrcVHUp*7Oa@H&>~QV10|rBhbe)m|hQ(7?p->F5Dc9vfgu9-aczI!1YVMaffk;f65MieN$#$Itt&HiQn&oe6-q0fd^3^f3f_*>KSkwRAM%!AHhGG4>Sk4Bjq|f%Gume-+B`Ujw(Qbk6kZrf~3UcYU=aFv4m$OI3xI^RXq-?0cfE5lpqPsVK^E=v|A$uNRbJcz%M1Ig;3r$r}k`B<-8R4L*KKWw6x;%!oRcE`N}eZIU;gFJ3EQ3NT7-)`0FlC`5px(`w#a{wQn=|!0lJMTPu{N@E0|>b4z&<Vu6Jnk|CwosLubZwoy+Nyq0ClSyNkr)5Y41rVIu#%^40YWskMe0D7c?^ywkG?qsCw+Qay6U`(%OwW0QCYa1&W1wmSLJ<6eyZ-Z0k3`%x{I^R`3`dE^mT@WLdEUJarYonehI}s^n3?mLg1LVU$NRCdfAkns@8>fi@Qx`(5o^DFE!coZ7`-W1;x7Z;=s&dYy_Z<vDo{Wc9L7N(f2T?6e$!l&^4m@KKFHx{hPU33sxMT%`pE7oj_!$r&)H$zH58pmgAQf|4Yg_w3DBZPT64*L7-~8<~asGX3%Q=hRs4kq^yzYAZgt>b7U{;jqpnq&DNZeN*v;k)<tPR)^Eha#1J)1I6@55jTX5v+C&Yv4`yY2{C7%p3;&6<9Ye2xWW+5T3S7xiseKfHY)9UIA`Z^<=>5iW5@Tz-3!e-g$<7h13mY$zzbEwW_BN7Hr=Q13i)%UuV+?`A&L*6+?JFZDnTcYSi}2J^Pc+@;(Z9K8J=33`-6$Xscwd;p>JNItpR!LFeI{Al-qN#zYle<`hT;ewh%<rTFnVzn}k^~McD?z<KQZ9Evpj=ns2L(Mte5vsv?f`3d5S76$dOTJK{U`C@}DzT-%BE#&iT|h3mzTU9l4Pf9H$R$DZS4$xu0uIe<8X{e(#)(9};)w=dluQh=7Bxl68#+l;>v9w6Gw(gI<67kx{ig#z(EG5kU(BpVMCIz##c2>)Q5K5)y21`;g=e@(Y-=?u@vZe?Z<9FVIYG1%@j5G-C_q!g=$uOKZz1!xWn0Glso=Qt+Quv{o)*VBx{AhF6HlFD2e^R~ldPF6Un_|5F9HNaK*hj8r8Cp>B?Af|onAmVw26xj^8O}s{&?)Lr#duYt*)%&VZ)LNyhnl8V<E_vPc4UAYyR#<D!Cj1|4>1eZYFf6E|4c1`!t^^rX1S>T&G6j(P&qsr3X%W(qVg>AD8XGl(D31RjmPcX_d+oZY@rtu5&IDv}h6Jfmz(3q<IP+3YSsYO*6c6s3<VY`>(Yyr3y@~{_nHl)b8JtozzH;r37k|vKet8FuX}~&<Da=O4n(8kt$6{q%KoGSf(+jv7BQUSfvnwm135hKEA>t%0_|(TC5n^wb9^?Fb%yVT_iF0>kK07HYz$-B-vz_8A2`4m2c*iLhYN^L&eIChQXUjR3>3%`J5(L#GXC)^!1uMmUoIRI^ERBeG!We#GR$yxL{FalCqIoxG|(`uubIq!}rR7pl66*Wnb-ps!sGquM8HmiN;nxOw2+`b^9v+FBkO6d7vwDmbvWn+_DZR=3UNz^oUXf=AWL#1XgzaJUZlP+|DfMO@WzImdqE>iWVy^&&`}fP`XiY;d9U2pmW)OL?ZxBGtgFI@>V$@Ut1!WLC~FU0?`FZZAStpJ_>BJ2LX4wk`e&k>d8mb@g$>oHyLsK?%VU|G&ca~G0~g;_qf6y#)5C$ck%-zbTFf%uaw}Ylzi^}8QJGolyKg{-xoiDRznzaE{rmOR)373z_vq#1%?5S(lLiX3<GHmm$@E_%t1|O7?j!&bNpwPChOUq!*FMe4d{oJ-=kptP{US3IlZM^x1GHiPCdh$etq@>9QFm>T%oN$J5XTB7}ArC+5lGk-Sr>h3Mdz_1=>4k5qjLx=k6m&`?#RMIpD4&O{Cr+n9bcT`dRnl@fpq=EPwjuW~--59euraN8H+;5nBWfq78Vs_QM_`r!))z(USwC)mR)Fi>jlLEX*}D`_Hs50D(H7IxnqWIih2@fB$P+0Wt6+Ut3seI~M0P5zNW8VEl0T-LbXaFVk*9Ws7jO;=@<D$6yhKon2y^145P;7A=uxm};#(@&_#*+mUnY1X~=?HcC|cZ}$8rU6pyzaICurfaOZd(%NEO;d&09IHs4rKv@0;><Y%3CJTQJ%?5da5o__FuBHx<_8%dGEjl29fi69sq4f$x$t1uN*_`P8c79#+)-H6!-mWvXYiTP)p!Ee&Sw9vz@3t=Rt(Ht=oF=5?q*)~6Yu#d^i60WdZ`Rs;<qvFty05F3-aj<ur^bV_kBLVNwyexrRy)`5&<1a&5>&0b_>#T#A#?-+eMxRo9{H-KVr8urHc$#$_DgCErb(y>a8XYfB-NTZ<)U1Y2Pfh0jXM0`hbr^hvCYQ^dU3=dR6mpclCV)2y!h+B2M*FkiE6O^7Ymx+HpTI`9Hh*bQnF%bhAMPc`R*S$qg_u~JdD#30m;Psf2V17(GQ@OwcU`=tOnJW**aPI5U?RG@FDoNH&SUSBpupPp=|qf6^a)-5sHnO`^%D1@Op&2d0_@)EL9xEH?nZqFk)g*t2=1)Zm9*W7xMqnLU{hsx5ahqxuP}YFyXQGCi<=SDuHHN5`Y7xVPU;|!O=zzpMsEfuxLgb(}d{yr4bU_SCz|91#Q>#;|$wBN3JCM+?({1YV2&5+a;p8nznj+cSVBNVP){l;u%5DeN}S_HBNsHA~bL&=5g>K7~;L?2t>uUKLK)}6#xJL",563009),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
for _,q in ipairs({{"Airport",20230},{"Copter",47618},{"Guards",16821},{"Convoy",11461},{"Atlas",25206},{"Heist",44655},{"Showroom",20155},{"Yard",14136},{"Market",33938},{"Gang",35085},{"Perks",14514},{"Aurora",9288},{"Winter",14511},{"Armour",7314},{"Liberty",24394},{"Story",19570},{"Motors",24388},{"Region",57655},{"Dynamics",27658},{"Geometry",151582},{"Coachwork",28461},{"CoachMesh",16032},{"Peds",52607},{"Venues",15809},{"Midtown",99860},{"Shell",10074},{"Wreck",5982},{"Scenery",12130},{"Traffic",89424},{"Mix",24138},{"Display",29408},{"Force",31563},{"Cops",25333},{"Teller",19676},{"Life",49895},{"Hustle",20460},{"Shine",7097},{"Villa",38090},{"Estate",114361},{"Radio",14955},{"Guns",39183},{"Boom",14919},{"Lamps",6068},{"Roll",6068},{"Posts",3230},{"Dents",13927},{"Lock",13270},{"Ride",23753},{"Boutique",45994},{"Arms",92446},{"Skies",16472},{"Motion",13684},{"Photo",22362},{"Opening",3838},{"Moments",5081},{"Water",5644},{"Prompts",10854},{"Radar",10349},{"CabinData",56666},{"Cabin",46393},{"Chase",50296},{"Rivals",3109},{"Career",67473},{"Phone",67502},{"Rise",10341},{"Works",39053},{"Auction",20758},{"RoomsData",44402},{"Rooms",3190}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=all:sub(at,at+q[2]-1) at+=q[2] m.Parent=box MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
guard("winter93",function() 
local V=Vector3.new local W=module("Winter")local S=H.atelier.winter local ch=player.Character local t0=os.clock()
assert(W.on(os.time({year=2026,month=12,day=27,hour=12}))and W.on(os.time({year=2027,month=1,day=14,hour=12}))and not W.on(os.time({year=2027,month=1,day=16,hour=12}))and not W.on(os.time({year=2026,month=7,day=4,hour=12})),"wrong weeks")
report("WINTER93 season",G.winter,S~=nil,G.snow~=nil)assert(G.winter and S and G.snow,"no winter")
local shelf=REAL:GetService("ReplicatedStorage"):FindFirstChild("NYDAssets")
while not G.treeKit(true)and os.clock()-t0<70 do wait_(1)end
local src=shelf:FindFirstChild("r93_plane_snow")for _,p in ipairs(src and src:GetDescendants()or{})do if p:IsA("MeshPart")then local sa=p:FindFirstChildOfClass("SurfaceAppearance")local a,b,c=p.CFrame:ToOrientation()report("WINTER93 import",p.Name,tostring(p.Size),tostring(p.Position),string.format("%.2f %.2f %.2f",a,b,c),sa and sa.AlphaMode.Name or "no surface",p.TextureID,p.RenderFidelity.Name,p.DoubleSided)end end
assert(G.treeKit(true),"the trees have not come")
while not G.snow.ready and os.clock()-t0<90 do wait_(1)end assert(G.snow.ready,"no big tree")
local foot=W.tree(R)local star=G.snow.star report("WINTER93 star",tostring(foot:PointToObjectSpace(star.Position)),"tree",tostring(foot:PointToObjectSpace(G.snow.tree.Position)))
local x=shelf:FindFirstChild("r93_xmas")for _,p in ipairs(x:GetDescendants())do if p:IsA("MeshPart")then report("WINTER93 xmas import",p.Name,tostring(p.Size),tostring(p.Position))end end
local function at_(cf)ch:PivotTo(cf)for _=1,10 do frames(2)task.wait(.05)end end
player:SetAttribute("InParking",nil)player:SetAttribute("InApartment",nil)footAction()wait_(1.5)if not street.on then footAction()wait_(1.5)end report("WINTER93 on foot",street.on)
at_(foot*CFrame.new(0,3.5,30))local r=ch.HumanoidRootPart
local count,ballsOf,snow,grass=0,0,0,0 local t1=os.clock()
while os.clock()-t1<25 do frames(6,1/20)task.wait(.1)end
for _,p in ipairs(workspace:GetDescendants())do if p:IsA("MeshPart")and p.Name=="Tree"then count+=1 elseif p:IsA("BasePart")then if p.Material==Enum.Material.LeafyGrass and p:IsA("Part")and p.Shape==Enum.PartType.Ball then ballsOf+=1 elseif p.Material==Enum.Material.Snow then snow+=1 elseif p.Material==Enum.Material.Grass then grass+=1 end end end
report("WINTER93 trees",count,"old round crowns left",ballsOf,"snow",snow,"grass",grass)assert(count>12 and snow>0 and grass==0,"the city has not changed")
local pr=H.profile[me]pr.life.gift=nil local day=os.time({year=2026,month=12,day=27,hour=12})local cash=pr.cash
assert(S.gift(me,day)==2500 and S.gift(me,day)=="late"and pr.cash==cash+2500,"first present")assert(S.gift(me,day+86400)==5000 and S.gift(me,day+3*86400)==2500,"the row of days")
assert(S.gift(me,os.time({year=2027,month=1,day=1,hour=12}))==20270,"New Year")for i=2,9 do S.gift(me,os.time({year=2027,month=1,day=i,hour=12}))end assert(pr.life.gift.n==10-1+0 or pr.life.gift.n==9,"row "..pr.life.gift.n)
at_(foot*CFrame.new(0,3.5,70))assert(S.gift(me,day)=="far","a present from afar")pr.life.gift=nil pr.cash=cash
for i=1,8 do frames(2,1/20)task.wait(.05)end report("WINTER93 button",G.snow.button.Visible,tostring(G.snow.button.Position),tostring(G.snow.button.Size))assert(G.snow.button.Visible,"no button at the tree")
local id=S.throw(me,V(0,.1,-1))assert(type(id)=="number"and S.throw(me,V(0,.1,-1))==false,"no pause between throws")assert(not S.throw(me,V(0,0,0)),"empty direction")
local t2=os.clock()while S.balls[id]and os.clock()-t2<6 do task.wait(.05)frames(1,1/20)end assert(not S.balls[id],"a snowball flies for ever")report("WINTER93 snowball",string.format("%.1f s",os.clock()-t2))
G.snow.splash()assert(#G.snow.patches==7)for i=1,40 do frames(1,1/20)end assert(#G.snow.patches==0,"snow stays on the screen")
at_(foot*CFrame.new(0,3.5,420))for i=1,8 do frames(2,1/20)task.wait(.05)end assert(not G.snow.button.Visible,"the button is there far from the tree")
task.wait(.5)assert(not S.throw(me,V(0,.1,-1)),"a snowball in the middle of the city")
G.snow.midnight()report("WINTER93 snowfall",G.light.snow,workspace:FindFirstChild("NYDSnow")~=nil,"rain",G.light.rain)assert(G.light.rain==0,"rain in winter")report("WINTER93 PASS")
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
