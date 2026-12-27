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
local all=buffer.tostring(E:DecompressBuffer(b85("D77#Bpu^A~0MxYts?$|kRIrYQxDEWEe-*n^`bPcCCL}gHtW*SD+Rlr~;Rp2O!p$c)#RIC?B%>wJv#+>BNwj(qRrMvLxVV%;0spz&!iI=Mc6WC+h2C0h!t|%~r`nwk2WbVJ1)~KZY{DRm!7$pSIg^wU;<D9VOlulywhYF#Z|i5+TbW@MMcg7gq9lO}<Z7{OF@AmLycSoC-{#M<>u(694tU@K6A2}d_&`YmB$Or)N+Tu<lsYJ(L@kxUgqbu<854%7W4bVHP_^34t60S|gC!c@3D0AUmf5s*R?T9oYt^^bjLp=HzFM^z4I}T&w#(z|wQ$Du(wCaCmh_NWJMp!cM73*^vdXPgv`Z&_tj%h#*BE0-mWTC0f*${&>a@q1r940Z%OGIjgAogOLCyAxFaimUwbyxCdoScA$~0qb=U@H$vNWSuRHJkjwYct)9@2Yp{;Xj%YmBvAHA{9gO*Ndg)~Lo=+j~FDwqm=HHV>p)g!RoRre$oki)CLiI<bncee20zY1JBA{gd3h?yJ+<S*zGLcfQ=JuM;h{Z1wCd+xd8dbKN2eg%L_5NEpBa4lGb2QNlnegpvoPsf3aRN)<4nM17``vb0th_@GomX+$Xl115tBqag!B$At|l%PMwXq_z1n+bcw6(F++uPmS+=Z01@ml14Ey_76Y4uUQrEE!rcG_?U*#S+C8u+I+L76lN)nQWoNaog(Hev*6D%CB(H_oAT$Y)~xf@Hq#bUt8u2&R*N;JGv~ipV;a`5tm5o*RxQpK)1>86YAwy2$2$(zne^6DEL%&_f!9+VEZ_yxG+i)YGBQ&KhXw{C0|WKgW0>C2Bl&8nU}pXdYgX#{_czrh<Rz-;-k82M*S#evXFBt}EJX;{h5SBtFYUgqQrBx#Rhwy;PTD13G8k80FXAkb^i-mTg0E~lOfrq)*`h7t{=L4=HQcLn{(I|RTp!c2cI_r*itW{(Wmu+_@XgmPqqlWHu`-1gxTguX$@5GGYph+YEf~(1i{+wSM6~34&-Ogt5lN;_$j3RZ%fPd_kK*E{q4o}q-4`M?*H&qy#@ecCtav&j*Nwd9w~BwASF$(BZ@N+3JPw_)_s_=6VDH@gDB|N6(n)U{d4`#xn#k=#w(&Qjt_gjeG_r*p-+014GLcW;^3pTmyq*css6s9ha&fZ3sqWE6{I-yTi{8fBolU57d|N0SH^;-?*?bkwX77y&&PjpDV4${!364~?5x<Nr!RI8d^Ewr7A>ZrFQu`u`X~v?Ek8}=7`|RSY@toMi>HS*l;#svyuV%5mRl}<1Z5d?q^W*usVofc6s$FU`rqzyg57gJU^=Zxab*(vPTBfzGH`5y5i=`%g))Z0aOw%-1lFWD3$8RUS6nx)$-6l&aNhOBe26ofeO`Pk*2l4UFI8n`F3(+=Ftl51bnmApZmK<@EYSkEmL|R!WoXt~=xa!-+jXte7C^ApVh_gnYtF<|s(Ix4%IFa>rAzj#~Mm26i+}4RqjXk3GX?F3`oY^gs6t{H^>M8d2Ev?#qy)rv}_8+2B`}q2fLg}p*%^D6db#AIpcUN_IX?cqKLOrxVO<|v^iR8Y{^W1lS<VinzQKi{DQI6e*zeeTRaBfy6+{b0-b+!{y-<&l?rwV)bI2DEkjZY6bUbo0jr3neA4xF8F`|J+9m|~d<u4L_2Fih8+xnM3DzF=fB+Rf~(BKj4K1*0({y1Cv*UKBSk<UP*EP4}PeJ$&psBi`19eB3h3Pw2z!3?lbJzRC^zxZxdsgnu*4ST@IZc#D)2RdHU|v4lM{cAJNa@#EpfVOD!IhFsHOC?VOE$=f#Fn@nUiNs)WH$k#o_!X-lk<1ZRAFy2Cj2FGK-P{C+qWWIyO##;dKoX)|~_&n@FARhh*cHu^R{@FsRuXp3-3vs3|42?VtEoeXq2$XoQcTl|aQ(JSTI@gN9V0b#sQ@w9Q5LM%vk!NErWMGu6ph5~FD5)^L2vRVqkirV{03|pWfz4BA8Bc4qOlJ(k7Sqsx!?Hm`NT=bO{;gmIBv@etDOiC4O0=NF0uD+{kAji|O0b}Wf)togwd-}oHq$1}uFbU8JZY$8U@~ys=i55|`4TFH1E`?X0tJ+CfB{OVP;x<Oia-e!Oe|1ANdzSoN+p=)0ZJI4L<c2OC`~JrCKQxbD5ao8f>H-1DlmC0_007e@y=Ms*INvA+!l6W$bO5r=JR&r;&&nVl$|_m(9o!G;NIAc9tewl*pW;=^Z)bzyYiOr0CtP4<fQVcAoc?UxgQpg`T=&}#imT8)GT@{%0*XYe03GowBm}x$B?EA$FcGxPkFp;g!*dkty;UQ78sB+J+IUnc4_S*o0QOn>55^OMQD>`hCjpC%g~i!Yq2{m#@1Sz(&bELXrc24Rut3P|G%X4hTT?6Y0Y2R4J@opFU=S9;_HcBwsT)(%wC8_Zcj*4<Ud@ZDI!PiMK+pg(!;T$6FZTwrjS)F#g?JU^1+!%EN5LY3#B^IHdactjBl1*n`x#!R&D--IvLjbKa4(>YcVK>>W#%N%@>SJgUK+MmM;&ntu;TP{(akPN^{n#R<*_U2F}mdr#9rCje`@;={#@ycxN+;9h|`ZA$~@lvq3phaojei#ul+T-X7U-zR>0#*g5ER<I`{RA{)v6Y?0#}I&V`cb_1F5tn~4vH%r+<*WNUmX{}hj_P)ldy+W1FSZ4ZKotHK#R)`X!;E64X>lJ!hiM9_HskI2vYA41W;)t>uRfv;+LSFBH*-81j35T;m1H<g*q$nsVxNZ|^!i*U{*t_>!_Z=77B-gR<`JID{^b8&^gi*0Ux(^=84Hv&|ZsRs~jY*Lnio80pSCwUZ8;}oiGkGW*&r$*IEduO_JOfo##Ec41%4*w)`~rRn=Q*7I;>M(~Q$Cf!XlxD-L1;SMn~)MmE{c^)hlVkesgT<S2XY?rjgecZ*c=|B<YKj@)`Gal4)kog<?W?nv1~EqI|jJ##CaX#vsswq*E6zyt@wuhbQcYt!oa~b6zknxL|X=mit<+6L_C`fgJW_T-u4N*2C(nU44HHx3w*P2!q7&Dh>Kazx<!$HA;#V`rZ;&Kd<sLC|5XQ4$i0zea&Qo<+}q5n=iE9Qqlj5}bWlFb4O%9nkcSAs!D<Y*i6iT__TpT1j<Jh$94bIC@Kih8HX8(k36E7jwntuVk*i6&SWCrd3<D!yo2iz|1>=&9Ul-ZJ?jy2!I%BtmBbyM8X<i3I9`f;x#+-WUjvzLjNVlO#ws<|x^$eSi!`U9ov*s*w@6A@~YGSp`S?kPVjb&P`OUV<RrLCS?Xx*B3sA+d%)mE(KOLf**(^hMmVV!+n>x9H8Uu9uSIhC9iutx7i%CLn630n&(ni!6Xg->?IFQeMkSku?qS~Ur0YOlSzezqE4iK~gXmy9+^SgzZeVD~E+S(D<E=oZ1x=4JI>TCw%M)pXWhwbeAMT5DFbREjM|ueIpC7sXf0cKrB<i)<XUO2xn!*kX5I$kEt&TL?5QRJ$WNukjYDkMl5O=B#4(>WlAdJ29=8rd2M~6hbKjBa|qcbG;Lr*24DEI$N79t{29a)*G^cRO?QJ_>d(SHghpZs=uG-4Y5a$Ye*~^%NC4X*;jil_`!%02P&nodVL3K8n%|^6Dm+AP!geoTr0E@CS2gs5f~UjaYaVI0-#W$2mys#|7vebs=oTZhA&M?I={}D%#!7-V!>ESb=5LEk>x8-TI+?Z8o*U!STGigMMSGsGdsC(>zZs`Fw4alI%6lYf2r-PlyvhJV_<Z2bXZ+SN)Hc@PT0LX-_!Y!`mXaOeDfz6IhXvI;~cD?ZsZ)vWr?iwD>g|q@cOxC5Z~aU$SINI<_81^q!33QhB$_Mn+{`=g3?kW9{|Ne=xV9Pd3UhR>q@atHe$!U#tUiawBPDUnI8(}d7%!-*n8M14&i3mHq#7Enoiix$<~cIT;qb+4en_|{nB^eVDEi~!l(P|K=D7JkA+Z)*KL_rYF4qXq3yMw?_j_cY~1+9q*m&eTz-C5am7%QePP1}3>zLD|A8YiWuDd8Z6kGaTxEmPfuV}UI^Rk0T(x>EJS)axHRhhiUIcT4NkCUc00AZPV=d(C$jAsqfecV1(}?6DkMm_vyhF}G)P+nEtGCkn_4P|k+xB9yXgjmN^I}Y9Q+rzTi+YE0bzWPFrgLqYty<UXYgK>A?2?c1m01s}I@q^1o4UTOS!UU8P@|Z|Gf!DY%X_y;Up{`e?sCyrYdO=)T2+<Sx>Ri`E))=jD;Hm~`E?^o(+Qi0gmhA4K81i1C1`*Os1zQsLJKg3fmUe7>ib!q7quBimg~eAn^`=$5JWd*Xt2TAAZpYqV&@J+mkhdP#4l{9%y1Gzmg$Ygjmcpo>LG~M5%+uuP5<pdj9@m$eGx}oM`Y(e8wY_vAke3eW5?JX5C{YU^$ur4Wx(Z#+8gBmece(ay-^HlC?0~4pE;AKJ{>fPTS$TlApl`2@%S+7<X#<f$`hk-*6zZumBM{R*YQ*oY{@O$&^apJRvrgMu2Hh-Ox{L>nIjIb%S<qo;%6JhZ8O?5HW*4z38k^YJ^!hE8I)&|qd0w@_nOzdvI8l$nwT7VJ4lbq&|rcOdeY@_eV8FAl=P}#YcsyA7ilD#oTnzb_eI^-$i3z{9DQLyqM7yK0$(32MA=#wqwKO6m5{cGWNR>;7L#*Hi+LrDDo*$v_#Zj3lu*sfO6+_5(cT{tDRO|H1{E7ngbh@{10qZhcrXGA7@+fWAvbL=NZ1<9{vx(TXY@9nLGPii`RW_-h@%JbgAxcKknmtby*NJ>BM+IQPshxSq$WUt4yG9b5+x9nLZE@kgc1czC`}@ayl(?Ip(c9*@*y?tM<LDFLr&ry!i|3&hLNZFd}iFljazislFED=I2(EoEu#dHbz+==Kp+l+=yx1Ro$!I5PM9P>acaWg1H>qH9=MH&TjI%87Rcr{zRpxp6qNz^!9Tq-H#|CigJAG6c{J36^kH7TgLVhE2#~Bm-w1NpbHn=Z{}jICID$O&+vX{8qXL|CaZ(l3oLq;&M+wJ~>}p{#w)Mi<y_c>JVy~pzHh*)!bw>JEa?bf+e?IMwt5&r|z_BxDXMZETvpai+-~<AGaC!)aU`4VwsF9ZmKMgk2$Tdhx1oPn<BmX#vAqQV$ZuW=Q*jP!el`Z6GgsU}j6kBJde6|INB$}G7+T-SNG{5~PgnN=idN~@s6p6l%`$GW$WKM7s9|E|zi7Ein+9s+Es28iwW>aFtZ9II6b1kRNi2!gD0T3ssYL09puG<#VxAzy?5*&@)kKNaCI_{f38|3rx;W9=Vt?CWb`6bn|x{Wf^4qGFm!U3b9^}b-iT&DY36ymO}_I0*nA9-r_R%aQ>_I#WRw~*H;uDM>4jcc?@Z5?r@zhYqre)yM^Xie{Zdp&U!b~ay<F(ujdVvoi!O>uVZ*F`SW`4XJj49hewhI$9g*p8g;alU4?{-yRYi!YKrij?NMEo5LUm1-*$4O=oyGng!cFB!!YS1$MU4Hq$0)7nJ>SXQwX4w!H&_`<;iECvCCWvoTWGNnjlp!5M&YY80C%!Q&r355_!GOOL3X&AG&YK*JZ8fIy&H(#w{*kannYSr~#tg);!5~>8HQv@Xjs8BLN2>~TOF!}#{R;ePoxwKhd*XL=sdv~_i=HKT1t#x1CTDv{G=ARlXTSEb$0;KtkvOs==4>5$};+zx!sNaD4Iw84<imEgrF{DCPJggYI+#se3oM2xqu8ABsh^ot}&TVmVdz$9nB1TY|ofMg;B~FlF0tZSIBupHI;z>+&aKZ^AI2RPn5<{Dwk@PL-9XD%-9hY+lJnvOi9d>S^Wlla9wzJyO;%P5JC}H{wDW8g#95r22Cx>E>5W)z0^AL_-$k*m`QwLtM123#r*JXFUz--3u6erTdcfPYPNijwJ-MQc+oQ0jh7uVQ(bs5EQ+mMjDr0+oq`GSNCgunyS2_EcmazY>fOi3}`WkM(sPACBd4wR<XfCmx)p-)0Wz8ymK4u_}2Px#49%P1GdHp?)kfuaAnd)3ERTPp8FZMGQ04o+ERs7wnW_Q=PHUByY8$z&A&Nh1*v5C{bNzB|d5q|t+n6}(;+AMxD5LXk4$9L~urI~#BNN=Sacl%H<z5UfD#f(T$hi4%k!1cDT}K`N{FwjMIOv;g|uOFp0PT~5#z!F3?e$ZmkIXiAU>aPx0okYKg>Mq+683hW`rFVojM-Z-VKLU4Pd7g+?rT-&>BfEsuhbyO}1a+#j0vMO;CYD^y6vlu#Fa(mR_z;%8lbcfzkDss`ZH}_#m_KzFMmR43=WaD0Db3c*Qnlz<zUlVRypWe-$VcdHH+8}+pHps_)d<}hoUemi>GtAz7TL{O<=y;kbq3`N=TPMfudLb>YDC8wODoeq~kk>^`MQZcu9xEce>+qiMQxTf%yp<)zYP5;-g4azZ@)PPfp5bK$gKg#n7&JI63P|AqB`#Ct1S}}Q#^ix|X{{AU(sC^cTy3snXa)3s^gfk>1YSUWmOZAnUUlF3S`*4RyVqkGc1wpTv&4@z?OJ_``uucr8jaRy`WUL%snKXO7+)X9aT>>Q{5l7Jo*Fash24@tcjr{{w+`rywij&=zSMGN!Cqdf9zP7#;f9g(uzw*L8{dYJQ=2a2VPDuDINuTf-$Drdy1yVPZJpD8mM<@kh0#g5?7TMK*?3wqR|?%0`>E9U(k`lPVTBv~gft#gzLaf=tiJfFYs-;EHHD;H=qrD|EUw)#>aaCRhRupHY0Wmp4YD{7qHy+4KvL$J$?BhDDIyZ*dJ=~s;!rl|rMO9)7j68KBD?cLnIcIfGT9%Esy%v<I4Kn<;<cj4tFrp0+iKGSoE~2MPX+SPgLd&A9v+xwAwgSe3)c{q#|Mz}zQGW-BF3%r^^oU0-gz)Ifj}M|uxSxeG_W4rpm0w)50b|m`Hn5E(5fiahKJ5k@lEv-d8B^fLHh6#FDddislVtsn-?vtiw=_aq8~@j*~I@UrSl43qc0E-;^~hSk!z*}YFk`*;=C+8OyNsQ^kC_mYL69Xdhh^t9`W;`KHP?eNm)1>UW4oUw|zeQH|0KLb<r6@-f=ol6vOdC#s(KR4DQ2qHeqFMaev;^w@&xEiEG$AXnIwP&3iE!k93WPsae$~$=;xL^6$d+C7EP{T?QH?n<HZ*B&Gbiyfdp8lb+gwV@eJ9R&#2qJ$Bwi*J)ujIxXz16SW#guG$_7%@)NK17`@Fvz?c|AxqS3l&o4(f2D9+MWJMRTJ}y^DWt9Q@>F$BCKV_`BC<o>6JhDR@K8&smg3nHDY1G<J1Iuay4X_{(y_9Hl-+fey*V3jleq#zj-g^3VQea(t$rKyZINoL@zt_=v8UMQt5IDsYHdcfTQ~nk5z0djF7jne5fKrQjq@OW({&L|-^bTdUQ_ClJ2djc+#2Ug(y!aMa$dA*OKMNm$$dF)0i439lv3=KJ?qQ>000001mi#$Bp{Uv#ZviT*xU!yWsK4Y&ZLuA5`-a^G6p$g$iTn=00e*l06;f{oDP-I3Q*lTbVVw|wtB3g)L2m|{yUBL5C3F|ovt5YJnj>^&wX7)(O)uJ1merWunGmVv~&{v0JqDQJ4jpBvB%x@6{k*>W8JT+YwnO~4P*3HBHg~<<4d%5KF?V!8!nnH+YT`HZGlVSxaUv}A0tlq5gu2*i%RfAGxaU%3e4dv0^{Ke@qC0^{EWr%d@)x>s~(E}G#F|5uzVtbL@|@pegt#)%hzPRk~z%$s%**fy?|A{mX}f;__xN$+*M)Rn95Q@X?Z}B7N@-qF2si3lLMjwM66=f9cWS$0iYNT{5DQPlb-)rE?V0Ur+z;_nHjIs5M{3i;`4h;8y(a~p`VWKt+xRwo7?dmy!GFN@H-J7<PJ!;DhTuXGVYe6hb%^@13lhxub+&>e0i3vT`TP%eOhglS-?xejm$4Z47?36<;ogz2}zE_4Yvu)J)v}G6_Qlh(d|w`3+%}<2s+wu1K|ye)w})2w%j`y`6fu&hfYtsEcstsQt4s#acl>3vaYUr+zc7=3lOOv7MaJkoHjqB<HDQaP<P$Aeb=MZRILL;5Kz$85d#u7a_+N7eHuf50CWY^@=?s)ZMZ0+i&uZ|Gd<Z2y!>FSz<RKNp_eD9&+ylU6+a%n;h@y37fGh~`<PjLZw|ySL-k*W*!RsaPu0#NjrTz%>dkdE`#g^JYUVv{a%I%+CpcHz%G4VAxL`Mz8gO$9(U(hqn9c#31+<MP8+fw_YA3wZj#d=pS_UQ4Ip+bDwLSIpucajW%-(MH8}UAq%e<M;I1eyx?}dS*E{vh`xb=Z-aOcZ&sq5UPuy3E62(m4<D6f#e`4EX*HS}|Q<gY}X7=bbK-xBOMSo3gRYw~(iNqQkauIarGr1-g8M2>UKI!G&Ip(dQ3ZUsPEl`c%+R3OgxFLb3m8|TtUCgar(DAt%up%j6NVZSi%7%w9*+7#Te>gCGOJV$C81ZUHKgZ9HBIf3nfh?t`1wB7|nP1Q+wc$A>z^wy3KYD~D|+;l$;Ro%Oi{e|Asamy*>$C^VArzrh7+MhTf5s_gsJcgP?_#S_SNDN(T$RK02ica}XS3IR5ELCZNI&7YInRqM<1EI}#!6PD};84g;i?)^)H9A|d5j{8Z!buZ~QbyLWP<grV(ikP>rn7V5u7T62S74Qq6@)l{#q~<ANKU8hp-C>4K8?^=%F_{rGF8GAY{SbX{GJpua?IAKqJx(g0O+|;K0smZ@^ov%YnjUz=izy=ncjVWF}aCD9>{aEwlM-Ri$0Q$_EW29{hr&Bc3s6Rxrl+*sBdYtg!-EJA^4{c!C>I7`1A7Xm7GK6PN`|p+sPXVOqP*k%aZrQMI;+Wlmpckj%`}>+)GGiCJN9ejJh*iiAg>bIgSwf!BqmDI+$~9>7%G6x=OQ?eZw+yA2MmeUMtWX_~#?q+vs6;TFDi6OZyy(4ZU+f*s(|S&}4ZoCYNhpvpmLT9|O@x)x>y;SZO5>NdZ`qmnqbp-VDC!V~NX_Q{#T#odcOZx?XdWU^nkQFUUi1k7`q;l=qyKFk6&PU}lbQ+NW}B(M%o50&#kT{Z$tHqW}*z8P1{|(517el>VE;>a8i9+FWU<B~>qxfXEC;0}fh!wEST6paZ`QJ7G0!lmbf{%!kQ@gOG28lByx_rw~@fGs*FRFUqYdWpe8N9f-i=XcMKKF5W`kJfdJi>EC~#sX<Lss1KkeoYS5Q*FS@T-7p0`7r^~T;^1`t_hg}!ZN^VsO$5!ge{FLp$C6XyJPZ>9XS}KeKTzvqad*7m=+Pg1ViPc(&(3;nxk&AK<Q$L&{hY^Pl3a_JM@*qD5x~MCB@3>EDovF<J-8zPMAC^VL&;wf0WNZEkb#s}*G60_^{N`{A4)ByuK|U#xwjoKPpS$q_f4{=Zp^WpK@T_VmkqyW&etW8#TO9M!}HzE^{Y6nE!YBa$T!}EY@v(vv5gj%4D--X23elswhL@QP^8XY2Y^k+Xz(WgC~v}XK7JTGEHFy+TDQZP38;%&4Gy!~bwP>1)#m_G5g`GDHU}A;fIsaRNNt&>vaw^7Dym(Y6}xCK{mC_i=n39}3y#6y^q>4XDyW*R(t8zsNPQCkT?pEZ{f)cN-7Wz(FX~QN2%m>YoMzN;4H5=a1kmwvaSoz7P3mS~r(%GKlv0BixjEBv9~mmDUC}_{elxz@U1gNBe&KWkyNbat-TV6p8iaDXl`^I{9I9E3J-|3O+O}sF)+i<{fX^20qH>c(W{+bOSPvNC`u$6nDL|_E7F*md?AsF(Ng65Wz|#TN)dEoaOziq>;=0~^3*yN_HTLeFv|m#buXG-{J-Y{hlw#Y+Eo|yFfL3Byp;Yl5fXaJpw;|!!e5ktiU{#f1@_?(X9|ax7OnXmusYyb1>r6}A*EVakNnF=<Vc!l+`fL?>1F>Qt{EaG*A~uZZB&k^-RuxLosijiBMlC8WC3fsla&a~$fcZl*KsA`a`LG%a1Edd&D)FYMdG`SA0he5S28qc9mR@&auWgr924B*>jWX7W9~2HisMN^zPlR;qPdNNft+4Q$o4(B~GMUTA%O5=aBx;6z+$QCrEaSx!6FRQmAz&tzeEscDvp=h1<O{1dRt1O^osUDy74;pEIt0*~Kl3yoC%9s<z0Bl{CyB!XN0-NE#>#e9@mTXwd`Lv|@!AcW`KF7hVdqoyISzw*6naN3Xz1TlQ79V;L_Zug%~Pa;gf2;mlFTt~|GhB2{JjX@YkV$(@ZRa0mguqxJg)vs<S|2Y;Mn?6EINzFt#<U(#nQ4lMB|+)NYt16>qH=Gsn&Vah}hy$7mXNPOGPnz%;OB$OKidf%YMngx!sDNk;M4xow3X5Wct(D;~V+lfSj$R@ppL%(t(heW!LGbqAM!1p|`$cot;eII-p(GSLnXu`T=4c)EWwC*r~VR{d$mtIC>ChZM`SW;kw>1#7Bt&Hq(N6N|z^RH768~DUXz6Plw6fuBumW<tZWWvoW@}KdsKaDsLBA^^mgKhsBe2ub@Qnq%jSV!3QP3?6in-yF`VC=Ho{LUwUwu3BT3S=!Ghp*5Es_cJE9v6duJb`DhNNyM$4b`74;P@Wr&SIbCQY^Wz^2XQ3pAl5F>>ttqd)7RCQ%#T1zXBUsM21i1(duRX$PGk3eI;--Ifyz5j`Ln5Oz0X6!CT2w#LUl9A1m|4S7NHiH9siXqmW_aTL->&Ib+PGV-U*)~9E{C;qSyr|A_+B$-KjS+92|#|qpD1Sy^Pa|<*PYR#b1b1<ebR|FZX{kuyM#{XHHxHrMT;bCOD|F(I^m42z@{n`xNd8@E;<f)4R3v0q|U-@sfp|GjiVlvTKvjc>XGQH;d#W~U5>Y<c5myY#}ix!i9)zlB9<pD4_y)q#gCL6#2$|T39QWcDgpk1W$%i}+){<CQ>1kIY`rX^3Rq$SR9}<0ce4E_(6|#=MZ!vHl5Nl&0LDmq_W7_jv&uYDW)VfS=E*H^0IpoF_6XX`WIT$IZDuUbp}z%amipZ>f&~JhRiIi{7NP75@NcJ0z%9Jls4ELk=H9!Kt`f$9_33mvo7pQIu<UvhD&g(BnT#ebkd&fs>t+rMr&al(Hl*yT-4R}`@VLS>uPZT-1wGYGZxZG(Ty_(o*hWg;_|2v^#PeF+s=z8?ZXjsAb0&Ekj8KSYbo?_?5%tq0;#&f~KV1=kW8XN(TdsLfy(yc)bdHj*!4`3pAhj9)la9lX1HEbl<$l<o7sWXmzMi$EO$e$|d-djbWPq^l(3rGT{{}haSf^X9)VS}pslGwnoR3q~9c4ycPebi((4#`}t3d_a=gN33^)Gs7vW;dh9Y&P)t*Gv`-@ciw#Y-sOlFS9+bgcLk(@A`K6lBY&dw2k_!*G%J%*#OqYV2PB{;vWh_#Kw}Tv%Y2RN*oij%gjtKU7S6x!~?6$w!E@I%Z2}6u9FXjDckT@#`bg0#Z{<#Zqm~wE`&gve9+%N+ncW`K;*FH1vUYu)x`F`4u!+mfvO;rOXAq3B3@F<*bhNU8Cs+1Mi%Bc*qH^F6R<Vs4+gMpgo`uhLfdk`mUU6_5n?R9y$hdV;czH5c4VuT_-6mBMX<*Cx(}GN*Z}KHP2&D+l#2lt0T*DC-KsNPzpmmVO1%!=_;sPeB)KhnBQK<3?KnQ{lmJQUCY&Z2u<w44Q$hosFl<B1(UUZnp7d0!@#bKgUEf|Vy@w<ufn3A8dwG+mR5PGPKr&W2KxS}$R<iO`XfTATw9HdRYoI;S)}1zhml|G_z&nF+i$OublE4oFZ4lO9*&m;5aQwEr7EpBM;wjMf`-(w-W2fB24+!$GtLKwmP9@&XC1}$bpnw%sJxs6Ihh}OLDQ<V?MCRo2T2n}uvl!NS8K_O%Uj`CmNOl-N6P^9^EUP&bbJnceeq*yq46AJIsGw((Bz-{nin?z|NKYS%NGlP1gVg(+8TeCtDJ}yBpaZ?TIBpRi+;*Y8|*)+EpH?^?EsrXbpdfhZzSgIEQ6-rt^a#`*TH+;i<K^A@Y}DDQI6+LO?%;kIRI^qU*5V)MBuF+rRrTG5ZgC-CsrWs0Wx*@LED1eFLyxOUXnk`?ubE*U^f+woD4OIG-@Umb~L?Wf(RD8r5&RpB(zb`w8^GB@yKRVAIG02Hl1V#fn9Ku{A+9k0Tf#5QpE^Jj>eY=o%8pC1PFL=b2P17Xe0=swapb2y>J4W)J9V<;W_k1Dvy@n?L+>23OgMgLk5w1NDUVxqCF)PCS}#X|7M38CqHz+6cj)FHy>qD_ww0v_bo)lON5o!tt8qZ8wBp70J1XYiG&#_|LF~z$_Y=m+Od>6kXLxhWgr9eiqF|%AIoE!s<w_dAW+q@k^ZA$kSeb)8-45M;Ik5b?m6%}W~EaSc0!}VCkbHUG<<LY3#%!?y<`*58`ga5-U_PaPnz_GQ!UW$!AizIs2oyr)9J#q>q*JC!677$BwV`fWS4sjPgbD-==fa5Q@32H1(MX<Cg(L;n-F58ACZiT_<1i$TgZHUv78)CvZ%~vBLLJ`u1G*~CrKe#<Qxdn1)bm<M9J|ArNS?vG;vyKD<z$gwlzvS0DQ%y+j$J;IHOZ|Xqhr*Koqr#zMQE@D!$jLjr@YCLKH_<o58hb+}U19gIINc?i8U^2^+a1&_PFV;&fq&Q48{eU`hUs$~jITqlMfCGB9NAOj|%m#%E1P(y2>&2Z|V{C7MGMOTfY$wo~Sy&AxZvIdTZ=jwD_MN26PjU9<7HG~N4lEu=fW16+umBuzxMjt*xpqFgBWhO)#Re+bR4?t$Kj-P(-s0fDAQer1yfyxjQ|L;`DDNi9V8oARY;rmlE0_lGK0j^>U-C|Q;M3$Z*@b}xI9pB|N`75uo=t~DSyJIEn$UkJ)WBs3vCW%E|d$blUJJ=jPGdy&>IC;e-_QgW^cygB>DP(%#TQ<fu7`7Yt#-bH|pP(r89iu5I$lmNa$;R|S{`r5xK&gh<!3{g)8oWJBfgEUWYxn?|gIli^nstjvhvxJ6AOXGw1QMFN;Q~)oDJC|?A<9y&+{5kcg)J67=aLvX8`M^0JAT#htCK3Rw;&T-iJ?fLnJ$YOtN=G5+b>^);$KZEc3WPZYW_a=eVt{>q11Ym{`x#UVnu(!^>h-qL(OM<UJTgvlk@v+h$X`hEf?;G3Z*6X<&J|zl)e!9el-d64%#>*1^)d))wE%6~W+D>Am7?qzc3VSjw2V*lt5^*jR(^#~`I(Vx%kfy60yE`U_0epFSp+znLtrcwFe*~u1dHm@Tz4YtyoiQcV2e0xH|D-PwD?N9s%FN8BmUj%23&zafI7+V$~=O-{)@DoxnT~c10*(3d|PNrV`Ik_vD>?C99c0c>gKdGi3n3H^;=SLdxmzhcpidKwR$vp0U<rRiQ=<cF=u1H$N*xUJMRg*(i+yn-*8|ZS}o!^bY#Ecnotkot}yd#Dq%&NT|K;kF*Xu8`U61Zjs4x5Py7{7sAbTNSon~JG^ejwrC#GWixOY8B;4p-yqR?&y+$){T8AZh?Cjb=6d#zat#FuJN_TLtKqv5#QFjiEpo5G`I;^V6(|?ICrDzjUR{a&Fj^l#d#eF)d^_1!<r8jUVQpQ;}IXGnr?vvCcr^ERE*5dbM>{GGP)n!Nt)zHHWLKC0y!5gEr1l5gG1`k?NGTzU(U=gqxMpG}cl=@|_72?RWBc@8J%?t()PLD0z@r2=*ZT4AV`IH7uhu)uF7(`p)l6bsLgOHXEk(THUF?_8fi5D}(aDZoOE`150F99LBfNFgKbV^c{z?CFOV8wZ}tA$3JzFh9ni0orDE|e32L@NY^q?>bof9!lB2jv5BeHrIlL$IjV-sfFCnx@3IZ6R3!f-%MyG%U>NVB||<`R!I~ALSMcoWF^GLu1G~xjY{t)urzrw090gJz4MtCkvBGPZQssn-(_~!Q>~ZxL*)%AUJ<kB#|-C{J8yO<?ZGSTipu*^RC3sB)7b0=lCl6vWg5;lXN09b)s2SG$t1iw9Ic1)I|tvvj(aVuDbY3iOmZ+%xj_^&kX6LK%{9juPE;%jU$JqIFC-d>6v_ZDQ1}?i$|COvdI*`ll652bjw6KouZ8OP#Ffl%3)TtK3I$vVOS#ENyBfVjq}Psjz}PO??k6lK{Q1(lL|AkAk-aYd}m3iT@Fc5{V^Vag~e#gbVM|1?5wl{4Kn<3(WCG*#R9gn^T?L;<lbc(0jNF?Tis0=XJO^xUyhrY!mKP*$*(G*(PJ9H#0V1TorDKym~8ss;$VPs=+*khlYNsk$IDFyxKMb2G>CuKB{;&c5xm68317Cgd<;?VO5dSF3w+{3{^v-Z1A_;4l!1jh0^230iCm+`f8Aj_t*jRBJ;Mh!-cuqPy$_lxnHxQ|ckg#jo_{k8?FH_!KE}1Z?-GcQcM?0rBB)e_7kHfTU&84T{;UcU98kCj61I8N3K67)gUSj{Iall70-=e`2q34;WU|)`!)UOtnCo;dL;q%wHojP2f18-iX^jSnWs4b3#@+e!$j59?@nC)Nl)KUdB8yNe8iwjH!`r=#3@CyT<q&BmwK9|n;M#<py;?MjL83zp69^I)Ji+(@#duIeZzGmBA#<h^n8gjOR8o7fw1A=#I>kKaa*ayl(IGGhEHaAzGbgsRxG=bdQ_b|c&xUb5mk8V>KLf770KMDV`D%n`=-yzOEfoF=S}PE+nga-#I4<&|2rMSTZAZN&ih1cSn6B90u5GWZoC%D%uA>KyW<|c1<|f3NpZtyC#^4C1Ss$zQcLAjoFu%sDffuLUf>J6zx2*LZyFDwWi;*xyJ7v=WL?<nHou*OdbXEu}b&a^%t{w=V&!2FPS$D(a0J+Dsn!@?Zq3cexXnN0ryz{zjHoMJ`yV(3V+@FVd7GI3kRSK1&Q{4p(H(QbI?#gLX{o^)hc;JHEg;4iOx6wmhP6Fkq4njThC>A}0jHjSRIHit@XZqHBgN=u0QN$lxVLV5mMJoDADMlyxeB1y)vUw>OfrwV^20rk>g!FexG7}X)l76%@XHe`ik7I6&rbbyIxdn5bXnDCn7!6?IVUKiwJEA_8yH~>Dd68eISk4<E@J9n>g}MTIzi$vM$UqQy?1@-r4^h-F<3b`s#HAZ_6T5fsZn2fG0mXY+T?(T?6(6{x`$$=DjvEm{ne56c5!1lXQ~zF~Qumr2h`E)Ver`8EpP<eHmFoR6g<w>!uk%JoGY7r!MC5OMpxI0ZGLo<Uf|b#dA$l*@X;*6vw$=3hI5*-Shx-*)zl%B0j$Z>Q5rqBSkMTtjr1ukNN79yJ3NZLoR#1?WoH@gohkwI3UOq6233D$>=Ap~w74#&QR*8>tnDY-9(_MO{Y^)foo<YRQE--{<XfZvHCv%n^RgZ`&;1y$@B(oyU2O7mrxrO=H5%Nr<q~{te{~$G<^MvaZP7U83=2-$vz-J}+&KxDM+fR~XX?C?`IWq)vpH$}y&8wC`_%IoVE(7v#01f-(7=7=~AQj;_LO0@W+;N4@*bS+U#pV@t)V?c2ifIiT)Q3%5_iptdTUT1Wm%*=E*x1;MMZf=Q;%uDR8l%}W#Ww5J9@)9a$D9CgB>VV;d@p4VfzL@^8w4Z{u(2Q6o^dWG85vXxk___gN>Gynz1{4RfU5uu&gvTX`milIpmdp=<532{C^MzjM?>gwezlPb@`4WVLS|o+dP?pkh|ZhO)5cIXQv1NYMcmya=9#9WQw5?#9aT&H&F5VPPZSHDeT>-n1k}x3IK|QwD6o0gu*_~X2s@2lQ!mR!VU8J<x#L^wcY%_wg`B1ny>p<aqI_cwe5+K`G6)oQ=j(vDCI9Cvs*aCZAExEqHj32^;OZRqx4z3!hKKIl^%ojyIEEvN`3N{LYYT^2$TtklsPIgO%b$QLtMn&!%*INhB(<{1=nIY19Q#SF3k1JfEI#h3W_a=DQPu9NuHnVr(A7TM(j(p{Bt6$O8>F*}DDhXlwO}zrmm3R#fG20>9cFmkumufG&kyc2Fk%Yz#z>e8LidCKoEvLWs-(-bn+wn~&<mhH&5=uL=)$T3Q3Vm=R4O71&6_ZiFtNAN?w_Lx!k_Wl`lSi#wk(km$yVeW)Eh!X2n=A@QU4zkzGgp*nb9D=wxm#}Rc;`x1uQV-H2<0gZ-y9r$POwXMr690PFn6PEXizW;NAhMU}=K7JaL?qTiG8|%rJfWe-B8I?=Z;Aq>PDm8p%Q8FX2m0V}{RKw=*onXQCaLD?0%R2V+Acgye-(!;+rBrb)%N!2+cu<xsER4kFc=k~oNF+X(P!)R8%ZDIAuPD6-)v!cV-KmU?OfP)!dB*i=ESGY4pn!a1bMXQjD)VJBewOIEDLMjeF4DC7d~TuUm;^r~FI&Cf@lU}Kb_Cchu>p{PDzVT(!Wq?7iASoR+&o6vgIz6l45NIBOx`&ht(gmk(11RNvt`Quy6g;qfww`lFESkC|fNR8ndP2yOR-%680ta=q<>0v;g+df8W&CVuq0BG;ODe7f_5VKUB(vo$GQx9rG7ZJK#vYBaJ9v&bU&Bdg;ZxW84NTrg!-q%->s-VY1=0=ynCgtv7sf}fuFb%Mab5Vj+O*$rsXA~5E-2Y}kth=1*ak&BpQ2+w0tfN5}7x<<4RK>AY>k`B%T6~v>C8G1bUMgi=CsPCO%rtbImpKsZ)gBGcZhlxhvSh(k5NR-gXEP@_9*Ph3?Jd={1^ZTLh#O5lQTs%Zbp4|{4W&O=dqk|(%IE2Pms|+)nV@v6|DNQ)Nr{(Hn0W7RB8l26)e;{R6lWoSBopr&R;`>$!X7MnQgGI3sMhG3aA$4M!QYw*vZKeMwH9Su0O=}oC1oG|X&_%+ByIT#jJo>;Dr;@<@TZhE__Ks;rW;~vTmkt6*Ueb8+WKm|a4iC`Rv<FIL1YrNJwE?h09lYY<6_Kl-Wm0)p&yhdv~+?*!q@p>Df@-7M+em6Er_#^7zU04iB`M?(y-X|1#!c0e5svFnDFfD=hW}`mcX#3)T-_Z&iXCkc}Br#T#ury@E|1-VU!pyCeYR(dP$^b1=upCb|sEc$D5xvGIy=eksq7o=3&7qE$+mXcph2ovl6LUc<x5B7HzHW7rWLnsz8uV072<QtaF^uy$|~MwL4q7GdRqP6J*@&pcCkn<OI4mCs2tJCL2f7>471#I-fN|?|9$=fl<5^i4Dc|PCH<bTmybYhh*J1AalGHI?W8C(|WNJs|cTwlH+OK=D;(1N|)GSz>8Q@F)+KwH`aQw{#d=_p({mRDL8SNdb4iUY4*O55>l8ZTpH0ls%(Dd0eSVpj1jKt$hrWa->%ZQ@AQE;m?o|QwUdN4(;`4jBSIladT3hk-%GdX8k8FY<;vOV*zTb;jd)N7K4sdS5*Fp5v$@yyb}cRn{(6M7HN5d+pLE&*RC7DE<dG)_DLD)BiDH0Q$d6!Q(&SHn0r;Tx^S7MHBJ=a>a*KNhZK!n4e7jz6jnRh#jZ-eX%yOyLxsX)ydkH_Av@A&|E><<;Vj1{_f=HovmIDz(X1rq-*dKu9)_G7Uy~<oDC2zsb4t7WE;7B4nv+PI{-)2pv`hA6nE=?dQ7#QV-jmRRldnjfS)b-^vcf5ckj;3-kYXfp_RJaBghgLMOXlyq^lLNQY;7hfI`e(rVv=Nbug?8n;DFb9#y)5By4L<z6Kruh&d`)uw(Qty{1`X)GCGO^Og^bucH-nrIL+DFWy{EBQKTAz)KS`;h0&qh~$@Y)J1N(}lW+Z=N-w6fF;YrP4O55u*LUM4eS86V2nw?wP>9YkAXnb0*<rIpvXL3q%z<~M|DdIG!PS4P;RlebCV_(cXUd&is)6xz8l}2MSY~YedW@Hu-+!Lc8cpMNqezI-~;a?>bMes#n5D>nSYmxXVQGq4M4iOPKh%H`nD%}$M<e!Xg<itqv2ouDr$8JXrnj<;vvO;)c0Sijgok=ldxk5CfbR%XI+JcsxvPRk!-I|M+DRlRjj{)(LG?7?ECp)~I&ISO&*sb*l7=toIGcZ`?JWo0tLA|}Wj}o~xFJKuDk;-a?u=*3+AMV>Uf<)X;#Nc6f)v@7xHuqA;<k5ySu~?tH*kDQV$meKt0|C^S0ik}f*4UBtA1=<UD4JZ3?j`%)yGoZBzC^K+xTYZxNckF-y?n9K<*bWYRRh*SP0F-l%07m&rpcsXv^g0^#{B(H9%3MD6vDI?g`JLj0WkD%SQm5T{WXgBPl3)80%W4r7<HgPk(zE{UZARJSZfU0HOGsWA#7|t$Uo#26_X4ZA7tjSViDG&b4R?r&n;>>dT&umAeqJjerKtUA36Z>SQmZ%@6G>bX&zP1n?4T9{AxxtEC7)Wh&xysfM`xo$OIDPl;vm+PwJKdI%FWDGoxYu!vCXD_9s3p78u)aFWYAO)F)rkB(5FRz);#|=BBH_?Cj(z{?`7{IqB9tY6e4qv(bu#P%wqQ%$>nq90yvryy_~Sbp{jCPx{ui)PX%@zbD7hKzGZ+@4j4cD`unJpy}h>ZFBjfwKli19!H8&POwETFSmTsbwAy>HWE7j$01Nhd@m_XR`9Eh*4Yh|9-JGREJSFkmzhj_5f6Yptgh3`&n!$I{CI`0?I4k$xDr~XW{IZ;>oSOfEFjBZ&~*2a_p}-V>zsDVP_!}pz?%W1=KZUA0p40}k92zbu}LN5I8*r)V#g4YV+M9KTjHO@e{SJ%1j(x-@;zmNij^nvRyF6KqDT4!f(W1yjhT6dpl=eJ<<S_d1}He-I&k;m$GrqR8BnsmS3pp(j^|W;1N#!e>CUq&V4NAoM$7<&7$rNZugjY~#u05^s+rc9YxbNDnc`bGS0-cQc-}K{W^)$BGa9bY)Z>J2pqoSl9^e5{F&m;mM(p{+V#N*?5vDztcbHF}P{Rh%JhZ-)HZQQLz<JP13Ev}NT`Eu2@^tlN4+FQ`kTB~cSwGOwzQBRx%;6f8vo>2z1cur$A{!~IZokh+1xNs2O;<*BZpAk_2xhV^pU{kO;xa%R&?>9_cY|7>#cfME=P%l%>e&2wpeJ106W_PfjO4C8T9>U6xO{y5Obg+!8{7L2@nC-#`ql}fV&KreOI~GJ_5ja-$Rr*kZRPHMapj(b&tQ=DN1I6#U`>tlGei*r)7g%&v1MG*@o2u+<1?95Dqc^-;P1`Z?{tYzInA#0-vktfwoq7r)Q_k;RmiGw^bB+ahBC9u1)Zni^g%-zjAmlz*>L-Vsnq?xuDOH;of<S!NW&;W1ma|t7MR$|<`R_S9$;-srPDuD-Ig%<VR8gPef{oJ)im=~5&Wsbewdb^LWS7-*=Uw>zKEtr%%r{L?Tv~o)3=->DQG{Yov0CA^4#P^DiYtsENZaCP;Gx}5n8C;2|d3GmF~lK4A)OTzq=j-WC!3WvQR<!{RdF50f=ROrb5DBUNNOj_uW{<=o*}PSfi#6#AlA<7Tcm`Co}cB$D0(G%0roSs;ar~Pi}%GkO~e`4N0Ut-)4|e-1Us62kX_Pjps1s2F|{|8(H7537&8b1jcHU%$DcTCnai|EKrDpdw-(wMgot)u^Qa<nqeu6=a|EUZaq@e3M*15;DX*PGK8F??P`T4f~w{?DB^I0a0fUQKJMacmR9<14vji~YBXSqLW*lKQfAV`@;48Adjv2U?UE&9asgd+6BWc$c$xxOemYKTr4H=%XYA5=+Nm8=w+rtNtOEtL&XzspX;0+c2D>yy7KPqrSim;hvA4=)5|#(Vy-WERgv^{S5lmspg~ad8rTl^c<yf0sMvy0G&h7`H>Sz<Vk`H)MRbwVp>330XJAYkPXy(+r7%?l%d!YcO=`=PD2Tz~LcBQE!Cc^NWz*|)_Dii>~WuS8rs46jQ0&gc3qu0_IRDT5*8m@mHDbl#n59uB%vFH0wSs@<S4VJhRg5k;!wQ7L3+w-M1xp+jM<%^4c)j{fx?vTvB2<L*DDR`pdf%wHtzXXh$gRVmABeUkhL(t?1Be|=ajJG6!SVSJj6q28D&U2SGuCs6!Q$7rEW<`vGq?kNi7&J8>>cL=rGh2H`+jy24!H?;Ug-fJh?U2kvlPDCKNJnk&4u#R<gh<iA%y6raWP<VlZF2cj23`g2W=_{sF;);I7H?NWsqyC+wrtDBY459?w*+}@m!DAuCX$+6+FVqv67!(pJXTa|_Ci`X5KJNlG0q3X0{zldk-^2@P-mW-eA}CUk5xbv=?h=PepB(EXT)hnzyhfG5**q0Y`!_d=4$&wvllg*!c8@NHgnv3wD(x^?J!j0e>^N3l_(cfn*7eC)~RiW1?+%(j<Sx0>}oV<sM+;hW7PK+ZzZyqZjl94f5&gb9-7I&p!Mtd>Wwlp<7Sq^KZsB?NM=yvMRwBYzB0{g>Q~ja>gvBK9Uo9Egt1U-8=wV?o{n-_F7{jaLFAro+bqV5doqZrwvSkEV2|Lnzje#r8i|B|_1E%3gO-v^7^9hvWN#euCmNkC7_XE&0+Mp+RD2rT)kpi20EM0?6o8zrWw`&gs;S{Sgrg(OVDv{FVvJRI|8t7WCt<0KYS6HO$Rw~)DlCnv)$)BcoAagUf*k5AvRIhQ2}z|XwA<vMqF(riWHo@7RiT$afh?p+oqlY)fM*<j>~wxAxkP9Kpai+2e6{hmd(IjfAD6s!IWU5{-(|r2elujd9JA#ZkvK}tJUjDr53@zZrBDOFXx?r(;fbsT&mxk_Rk%XLv~G3_nnvqA1h0|;^i%BLwJC$J#|GD=@xv__b_gu7a1!JG@wcJ_*u;d`iZ6n-2`Rm(If}EX8nV)l)VSujfpt@|0Pv-_rnCyTN@MJygD&wiTdA9o*PR!{P0jlQ8@Ava&7OgH3_>uV`Y?EuShEIW3_?d&Y;LJJk?k#-bHN3zc4NtcNf5Pk&BrZJq<27UFNricb~+cdAT*j1f%AN5I-}!;m%iays<)kw7#({0IW!Qp2I2QdB=aj1RxZkLynquF;bhc3`ITIXgslk7$HNb44I<@`*mBAKoo+aSMj437Ng8xn2LqlD4A+RLjcc8*oSK}ma`AGWFS1R$B}Xq_QWQ2AsiqLl1XxLlBUU}rScaYDIs_v&^#Ulas3sPHxX@4v6N<{Rk500X@xsc^;_<g!bYL&GhX#x9Rgw>XccYiYub~gxce=6eh^T3cqV%CeVk4DXy7xLBx3cM!rcgTxSfKZ&r}l<@x&89B{z4VD;QD=E%ps!<F~t~05k+I{1w)SzoH6SZCQETxUOS=Q@u%b_G%G3bfK75wf2MltXyySmFdH-~`pKBO<Y_<4LTGHPyRg|o?5|G3@z*yetI-`}O<4L%_A#l((aR-(-?R=eG)D25VMX(SulV(^Uq#P(JK%|)Ad5cSH>r*>5w2s?+X^Eb^fudp{c}Z`x2KS3tqvn}Oh@DYzcG__&RL6A(SRF3L#K^)nxJ;rv1^^f0y~E#w;)_}AMk2cLebS<ZIXX@-h6<2M$lAI?4NThX3nT5fCN_wQ41vza~h(lA%YlsXT>ljedj_@y3UpAoiWN5I{NNNtas3l-V3h}M4?-qEzLAuh7iFJz;Y#~uHGDc{a{Cwqa_C=lt^3T>Cc7@1sejxu-rmkgaHx6xOy1#OPkAXeG3WM=!1dvLk%v<@&Qc^IYR`_aKe}OK*6<LFu$`-d&H#&jcFRfJi!CPAT;h7HjMd>H1xy1?xR9n@Jk6{CWI2c%;S)06m7FsF+p}cs)4QKO;NU?@>v0`kUpc>r)__DZ`h}CfjnBuvWPrz0SEe&f%$JXQNYPLfV6_DG5GkN(uJYE$QwJPbc6j$Z6sWB^*HsLOl?~?zCa52462YCIvn@H5sB^hgrcCoGqftc^~D34UF?bYh6U_*065Wx4rh0XXv}jmp)|!n6YWt;u9vXRlnZeSSb_`gT-BM_ug>6()){+ZKoWofk%IbRX`P$T3k7)^7E8AtN82LK3WWGKs+w(z7<XbT$wxbf4jDTkcX;49McWW2JcUJPcPIn|$U3Ra+A?6_h(T${P_RaXF^hl|A33MHNbWhdh&p;}DzvMrQ@3r8oM<LFBS=BJF!{Fy_5X$`m2VK$q3*V4%(Y5>0YcIlXai*0_l`oG2l&njDgfer_WPu&H_-$}3J%4%8l8H@&LUIPN|4-!ouriDBc?hGbpMhu1-1q`mc{~XVfmdf7j4|d9F`M=pvHNnyR7KR5-)}4MU@ETMy4hCV#$_9lG8m0FFT8f`*##Kyub=|2c+V(-fH08ODAI*bVT)Ds(50=gZ;LrhPm3~Wb@4oi?@_gn>w#%7iOO$E=WaDxo8T2J$+R%P#2w3GY)Y)-%MaQ62{xau|~4H_aUbw2P}rpBTJrz{x#Ba^c}$K^ha|P(@Da$ON5!U4~u}-{CXEk>QEyEgo{B;*q{}lNt95JOdKBXit`2_$UI8a#&3*Eq4macAMy6;PhL{I*oHBfOJw_($4(pE`G7&hg)(F9NTrC<DB!h&jOaK&;nQ1zi~#s{sGMG)%+E#EFcUJ|bKvwxvUqba6RS8a&2qFyW3VpLaLQqnl&Hj(JKt0#T)#2LtzU-or|rfK7M2oc#{g(CPk^F~!*3p?&b5ip_)>cLOi&jW3Lc2>vJZ!nu@RXdk3IZE`0}P5BhEQBaln&;-|a?s!Nz#3evZ#31yF;3t_A+?#N+1xZ1C1tppB&~&D@k+zE-MyeP`{xVfsUaOF>u*Ih{1e1zMdi5NdBmRQYOx8lKC^Lj=vdgz;Q%H$zKwv6(hF5xK$BykTK3epu;Q?`W6fQ+MNF+8rmennYCI#jr&vrjV#=k-+R8Lte=-A%4Z7CJLk4BBtwc{*(z#jDkP3k)9g*#wa#lBj=JvcFR$K-E<b64NN(mw3Bu3cYzRrhQgWJPB?_Ys*qME7pUKh5l*cu(;4r~CE79Yin$|8DK4}z^^$3?xDF!ZJo+vfZcM_*p)lke^m#oMZvHFNc26CbXS;L9#E1c;gOJ>uSb~KE1@=%StlD@Y4F1%B1{=@@dKe4MJ(C`tWhQxm4>Sk}!i@%IM;&n{QuBG5u%=TsCF=N1l*?dJI+%y&I6yw~{I3?x_-lIt_KqKInEtWYz(C&4!x|V%kcpKkfhFbkSz)UmNajXvl=Yds_&*z8lcpRTJ;Tj?yVHEKH|4-#T*gOdX;lC5H7GimhprzLuIkd-+L}j`{d#IfdtD?!xo4Fc^4}GJRH6@;X%^j_F%j>n*``{AyV-@y)R@-Gz#Kj}c6KTXtA&1fOq%g-j>dGJ|G<j989j@;l?u3np?h8wA9p9hgu_aBVCuq<Lk7pDBV)(grJoXy0ouEAE*=Y+LRda2k~#!w9F#XG9)&X*uWp3aDQc3v&Xy=rAD@|B|JDX~Wv~J~D}#(=e4-6h1jJ^yS3Hd|e?_~x%-Nm7b|=m3L6(rsCG%f9U5mJ9&IdmW8J*_RSkof-MGZdnue4!OIVz-JL_ZtX%a6Re#^xpba?b**qZ%~oKUV8=14a|Xiq#E^w9A#;Wrf+Q^s3CD7kR5YiDA)2*Xp^=e`#l9Xl`<4XjDY>08QNy&ip~<21VcQ-!9U|zhmKCccmbyFTFX(-~nB`dl9%aWMLcVFOSla^+8bIs4?24*oOwv_LmC{7#w2S@|hqUakk?f;G5cUC_biQ<7u@45V4;x;eiv1^F#**m|!RzRlxjJTL^mv)LIN@Pp7hjYB-H$dAuNGh*50PIftWHO~$IP=Kq>?FBxB^kQP?XHJHLtUo~oGi{U9Bo{1D6P%=|EK0}%Lj$S%{xN<!?_zGH}*HW5X6U}Dy4<?s+xYDY{oA3r|;_R8EvH+;2c)UZ7H}jVyfNHj(u^*dXJEX>NQOw2^_~itkBhk#~*o#}}2Wg={hII8fUdPbAZ)=22mo@(Rn{DlKZAJP}z+bUJ5Ixy(Q4;2Ch7hh2+<tLJSD<H7w$|%o63$O;MH!xp_rIxbU>=Z`)9hd)y(XN9`4?8^dW!w_8_^6`Gn^fKK*(=;GKyyKv^Bx>aonJqr>qGB(`j8RdUuSN;<L>7)nF`x-IX$p7Qcq>WfOW})0=+;TxAU=iTm{fUaHTv8s@|lCph)z(w>*zR21kC`jKb_)?)FHE0JsKfB|KafO@gi*gS{N(aIZbjEH}IiZ^3m(kcnX0j|d6%o@Y`=3c62_G`%sby#2G$#&1<N|gG#oY@>6(ya$rzIU$oqQ5s;v3n;)fdD1{$j5AU^Y|uVk6Psl1>7w)c#Z@HrH<dZR*TF3<cWdthPZUglxf@D$(GQK2liXvEneHfUKWY>))EYxm62YLn`dBd$96m4S`BXvQv4P+Zq-wDN)qif!pAerd@0rNoyg;DBxNvB#b5Q)rVRk)_sJb2>udOhwlJBeOBDiJ;!wQcT?Rr4mt*?h_kFm`oC8Vem`Ap0YVwDaG~$v(=T%UCTw<uIl|v<<hB6!JDMelZ_-0aEOKNrl_}Gx#x{iJs-9!clW#xwelaSp-BZ586s#tGaGK8fudTBD=-(-^7MKB4(ihrwPAA-L$8lY6d%ff?&<Ii-$>~|m+;~Q1KW|F?v^YeMVp`BEY=n{~sI7p}tev*Zxme!~zHKv_y+V*<=<sNU7nP-XpgYU%sZyGlBqN>^^dX}Ul8s^+c&yaH-ibAv_Q3E$r^60l$rQ!nF@SCa!!E1giZrgHCIVpFE08gKB7lb`Za+pnykBE3h&r#uYos&=M3mc1Y&~$`6y#f+aJ4tkfRu<Na28CPDI&nJGBd^yPs>^eja$hJ?!=ddK1~pEDz=w~+K)m+dsMA5!6a<>sE(6*GEWEWXi}hRfvc2bL+?1=4uG+icjfa2NyIY#|x$&*GPQx1-zbk=JgK3Zf9;*~6`J3B{&GYpeh8h*}_81zi5#NgjZfC$CCpbQ~AmZbPOx)c>^Y#vJwQxn+(c9IdjAW8(-ni}!oxeJtEmwdo?Dj)bf$<p`VwTQiJVz2b)C$9Lx}@S!H3~LINxHz2)F-<`Q5Do6e{6G$EBo?J0C$Ri)+!m|A@sp}rzC7CpBgj7zjcW=gGb2PIdD#*`O(yKxD|QiX=0@<H3!klSXK~*3mjFY;dMCU0R8$DHocK!+Q5%5r+DAHL{XxdOtgK*?dPP9K`$oyQ7^%Bm-kF_cVj<3sq7B70Z5hv3GHc>OKkbomD(BmgGk_4564ddC<*_Q?-*}JWHNU#6_Tbt3GI^@q}2{9TAg#@JFEmY!)ZU*_+z#RE#v!|=PjMidw3<ALlKb%$|;2ksK`l>!bLN#+gq2Rmn+1a-9IBMAE9~%@$x;sP7s<2D2jNy6%uNw7%2XVsS{*R8t=p1l2sPIVrJ$Q(X$TU%yUw3CypnEwE`2MJ3REk@zhKUL{g;{um*X2I1Wa+$6;!$piXV<^u}v(7@12SZS7hKne2yzM46=rLr&<KME!t_{4f#CCjEWIJlL?B!AC$8cxj|n`rDa|(#ifx7Z(A{22!R!ij5nOwj>L9@0l?D)d*J|J~3%E1wh`KFi_di^T|4MPr3i;(ZfY{G_6g9vB&z6fB{rIWWaNUfAoJ-n}B7l@m75Rb(*>4w~z%ihS^vHQY(DYn^tDJC5YKuFC-A*#wvo06NymEEz<$ss0C<(u?LI&iUgWH+4CT!P0<c)0?2qLRlwqy0ca5&Fj_fEl*xLxu)~O15`oW3#~}s7dDj#b40V6RMoQ7kf-6Lj!S58F8)UX9nA)EyAJKv<S-X4?-lxP6Y%RHqF3ppa0nT$ptkFQbcoW7gN$RdKM?xn-7N1$2K=HR~VsuC&%$BBv3g1(Im53G022_TBBaT@U39lKEE>InEJCm=6zSnsk_xM%JbrBE}*|fzK7Ve4s2%{JZ{%-xAXMuRi5MWD&VcPyG!!AyG@y*o#x2PpL@0A|T|8BZT%MyTI;oSV~30u;aZ0ZR8>%L^j3$wZT0Ac>t1SW_FOt3E=ow4KEMCRMCFH9Suv!{2ks1Z%8)O32&ContLUQx}$go1y*HbcTGemOC_(S1QFt)a}H6H^`mXjD%G7gS?Z6h^_$<3B7Rz@5tI=}+K8v*Xjz#t8Skuk@vN5~fp#E~s{06ynZiNU-Wi;9pBTb<YFwNxZ1U=Q!M&)_lA|kRjS)DHciK<#qg&b4xKc$nvtUnOHje#EdHCg}Lfw2xW}VTV(rlJQs19V~^j{A3IUyfl+R7ud&0cU?IxBU&M2a$e$ZkbGXz&{{~%7O%nro?8a5qiMRy%=nbe%p`zs%B{kG=rAP&kk#S%BbXceBIRbFe0e}IUv7QPx2kFVzZh%+hjxe%i?PK=u>NW$Vd1O_&3C@i990W42)((U+_jzm5Rgm!WS&wBI3oQc?nJl~Kw}y`h9FF9PKPSdK5G0`7$-+9v?KR!asER;TIz0oSYT6Xz6sN7TiI79fp*G1sk69CQUI~3%sd(Po#fIh~&DVgfcXM2!tefi|1ITXKTy$UswmA(Vf2|ZN{5a6L=g4`!on{-Shv5QXovP1p+GpCuvEtck9`k|09vvH*G*Y9@@3A_-D%ZcyqqQc|7gePVonk9|KacbsjN_{6l2Dt(PloDQil{p}8lcxX2c|+^(Th0mUwKcl1*{i}KLdyZtVxl|++pbZ9AQP2W=d53G{VRFif#fTU#4m_?cWmh*vZRaiN-OCU+EYGq!@?Tye0dxi=-7QBm}m4<_h!!HoEn+jpc!0fs>{(f$sMKvQFM#=vR@2un;rugs8hO9upVZZ_%GAg~Q^SkqE4}?(V!KQ9j}sJ^Nrp#0LH1gLQg7Bh0hRnA=M7{fHvH(=~?cd2t$7`oGxjbgrCtJrL~@Bef3If%7HV9_bjf?oe5l@;+TE;LuPdiG?tmT+&)0yON#olJB<^onh^<1Pxf)+A&$C+fnLQ)rC(^L3@I@)&ERtjm+vE!2z@0eU0wfal0lyVPOpBU8kLwIl^@w57@@Wdb6H+EW2ohp+{c6M<<hjG!CV{0w1rB?f7fjjf(4N$`OhvFy?S8V-jwPZUO}k&w!A5A$N{bOe><r)Cw7alTnTdO1CUw(JK@42VyTan`vj=uMu&-mi+KF?Y3?KPx`8g$o|KZsEwT$a83nU!31v-2%xqNM)SQ@Z!8KnjkQY6dXs#eFeIh`o!mNi+T>F21kb%h4hfERA-#qaMC&+17UZA0$&zE<h1LvwMVfjSNz@u2KA<dNg(GrS)RdV3tzo?rECgkOm*{)Ta5cHI_5aT0rv<+g*y_uRGH9dAmrC@W*BB6W&T;P5ND`ez-Em!{UPWklC4O^(1BiqwOa_wUC#1&iq)>@^EpNLG!$-p*|2CC1UWVCDpe)L<hvC|Evy!G|3GcB?*5T;+eKwD^nWzxRrYyU)w!^g<xB$c^PH^g4>Hs&izY_NVJju9bmaM2lLtPxXpe!+PqNa=#1p-*J)v8q*!6-4uDsAn2*?Yw_LMERrJSjFb;4dV}4D|~)xa!#f25wrkOoWGt98mhhgH;?pQm0jh5Bd)PN5ntT=y=BHv^AX;(d0C8SSjk)eaA<fGknS?KYMr}!3;Vwg?7PzhRYu|{X`@!wd*u+weKgei*Dtke!4Dlh;o8koad0Sw9#j{SzTx^8H0@Oq;z7=G3}o^2GE($Dz`@?9)roa2rzCR$#x9HSNj`Dzm#fnjwb<R=t6t4Y!oa#`N@<t-N_S*D+UaGRm-Ts&~VvX=nec@YKR9kU24`g=0pO9xjf+JJA`yH8P-NhiHm=L9@DXBh9`I9h<4^+YgJNo%D*HXPC?H1Tm~^ffa=y1T(E0f%6hYD5_=WMV4Krkij;1Uvh;=<LRN%xelgrvuUQ1c6H`Zd>X5TT>SWB|24Tt1g7S4LqWIR(Jy_SAXWoo))5!Ky@?I9}Ul?t<x)V*^tm9t>EF{`7&}RABTp+?jRi4QuRpDp-8J?`k?<5X6{|{^LSjP+^LE(cFkMO%wbKoRlYEgKBQR|JX_M*ve-<Hz7`h#UCfs=xsEChootQ)mrh!G|kdk7q}+>c%Gb_=?es)XZ}O-=O2tK(3HJh!Ggj(@8DA|}&AR0MeG%&Ww;&p*0~Kq>(lOuBz^TWn@Y8raTVHEErbnPJGrmU?T@<lvTdnIVo@CqPZ?_52+D?4l|<O&6NUC1IyE2kI@{i#yclk?w!f+`FO`$9s4XLM)j;ou-+E=2F9LrrP~@`8K>mmv`6G5|_tagt{BU_BqU`mfk!sbm_Jw1zuK>#NHyZZ&6siQ|zD7jZfO~=t2^;4q-9~(EqG;#r*KDC->|-A;;Adw@7w`q`kVdZEbsq?c6EULw4vc-HZ`Zm?sJ-F!@T^(CiNTr+TXG2QLV`!J~J2gqkKD1xsq1LPi%VJR79}R4I{-pBy*D=iXC?i#?d5i31Z0jiTVnc~U;#rB~YOBhzgZ$GYGn^vRwU3i-va3g3SqR&sm)Lo5>jeRI-=jld)Cy8XuW_s>ax0VF@q(xe-t3+X9MO0R?me4#3JtlnNiFQIpK$9DJ=;rxxgeHR1^ANtXn_<r))<%+^MzK4tXTE<a0gbOZk0P)DUg~y&i<$aAn)||em>-+3FXd<FgO;O}^vwKVH<g&=-^kd>Ut^PK#1df08*m35tCJDY>+WT(zA^Ul{t$;}W^S50-5Z>fPmv1rK;9llgH{~SPGv8oUAbzBV0$LC~HA~=f#yK#|P&2HDkXvddD`vu~Dz2)kD*ERF=|OzQG?9#J?YZCO+YR&s;{-6|!NErc2Z6t0_@ld5_Lfp)OUAzIM(G)5n1vXA0WSkM14jeZgrQU_%~FTcQ9-5nVQ5%)u1iyg?cBngh>mE+^}enfc5S^wGKr`i4~3vdje7)+CqTGjTtStto~vunMhPyv<))5QskhZF`?{BZalD}A$2AoSci;8pXO)+YX6(BaDk6dzz}*aEx(_g}rJHdv*e3uQkig>BQt4CnNp4d5a$h7w;pie+RUcVpp6>+>(HUkd61YFRZXPxAFucNWJYjX-xeFG8Mteay_mRmju73Z)OGEhz6)90IzyPPXmfas%ELatQAYPk`&X;nVVH2^U^F!A<@4jo@y1kzA)SOOD#DA;vhhRQ7qx<NnPerQZl<LtGBii-tnp~re@eu+<=|%1mCO&<7EY25Nsv9hO#<WE*tn}<C6Nkf9%9Sg&8J_d6C%1d)e*HM|R;K-?`ZCO>>Si@xnoLC`yIOW}T@;$-i(>tTqvl>+FW~j4eY?6J^A}cjwaj{Pe<UZ|@4qg);~}~YV~Plb@feDTY@Z_#b2SX*sc5notJ`-$Ne~5j=~NuC>Jfg3E|MR|l$a5yD}`R8aI9>RB%OrKPG?W|5tXEFE~E`oKa^Trx~<B~Th#(Z`vZP1iKOAr-m)90ekx0TA70)yf&@qJ!>GKn#K;-k8P#pOCpnzim$$cnoD||qx0ieDjQ#<~N{S(;5_1Jb;za~iAS=V43Xmj)`nx}dAE#ZF`)&OyouXata<i?bj&+a5?e<9rAM|&xDtvqpiKJt!n~^nE7^DtzfJ_Bd58{9zkn;CO`I&Wem7u4JAD`lA{)p4$2)ci+(8Rnd5J>zuAkLFWB+_-#wm*@PK_WHn#+9QdnLee@i^)9T=ySW4C@e`(Eb%eo<7;JYL{8Fq`a}#lUgSu2#%&ToqI|bFvs_qdDJlb+wsln2f#%c7Km!d@Yye!iV3N9K-*mf2Wb$Z89kr71uPB!3D+-QGe}e57M-WK_c#%FaeD_Iy2qXbM1wC|)VOWN)R4QlnTI{tfo~uCuSX*cUmd93~EOgl7fDe`&e0!D8IxC&p<*IcYIkn(h@wiAx70Ye%wVJ{5tk6NorvMB15JNF&G|bjQ1gvE=+Y1^R7&C9MQV@9)1I(6zLk}%Hg*y#K1|}5=kTkLhK>|}I88h^tM5Bri#1WCU3M)i<qtGLntk5Wir6@9mNYaG*tPezC5FA611D-ZGG9fVT&K^IHC89o%_<cU3=?i(*{yNsouKi|HqC=C~I*YYTXE@7Q>vYDQ*4w7DhB<4wjKdgPooQU|ww!fYrn#)^HZEIjIon};HLPuRvzfj*XE$pZr*T))R$uMfF1wf8?#+19?A6<~H{&dKGtQaQId4{LT-IUdxQn~3+jNJs4c|{O@0}whaHloA+1zP*v-d5=8h4q^_-0!78xtLx5m>|I_sICbWSzCW8T$<o5w|F+&kpD!@Z-2+1H6DODlu017udb%%99GHcILAMD?|k@<cs~u-j!CN#=5ONqF0D-L_J0*(&V{Q4_K@iAp{mGaFD?T?lVLSA2<sq-Q&RW1^AY7HA)p-RV2c`^8Lw0$@eG6?-Y(k+}kv+>onO1rrd<fHmz-3z1pqWJB)$XdvD?tXAmQmq#4^;&Th8znGwN6N<0L0QsLi75{4X->}t-xN0UE!occ9A7&^MFu!;z&gQm)nnk?k66G8v>=pKv1DW=+Xae>jTmOn%Dy6WG@uuQwOt7HXwl&4*glZ4~=BrQSGNlH$io#_|((MpD5DTbiUM;e*Pi*nye<+v^-^z<kCyO+{`NxV47@&L~C>sNNEBn|Tz{)tHa|Ep=W>lSA?>$XbBxurUDeQB;!n90ywL5(GcVP1Mb5E+&`tWu?qKWPj-r!>3xCS8@y0Ko;*1_~0;p~Fs$lI3}GG=(Xx9pgOn&h@s*lX^Hl%W8DgC(aFNJxR%u^r@*Fm7}Y8_4~_3`8s?2)USf7yM7*_$VHzDx1XtF@*JEh<zXAU6e}#TQb~lfN6N8h%s1>~(~(M1ZL!C**42d-o}!%2IIio1=Eg*a#|VwA|HDMeV(d0w%|B3NnE2RS{|yl%HXNj*L`6|6gq31sUY?KRN40Bl_i|YsrqRW^e?CcAc0i8J0smI`q4)_u_<~3!dR^a(lygG1C_<~7Ed?NahibLbv2?7xf6;MI$NXA1IboonffhG}DhCAxLMm`bPDPSG!w*S@AM)P|2Qcy9sa}Wx=^B^2**)Eg+Z!^1Pz>X6#bT|3F;>ZUPS+LJ7dw?$=cn=mBr7cyj7bjVILYBM2F>I4@YI~3+A-YO4QefxF_D6?&U-?f#kd$8qJDk8PL;XUo-3%!@9C;MvkWmjR_5{0t|MtBrD9JWk%ba^%l&*Gzo??Hi@K*L-O5Gz6)g&cU$PWIPLo9X6B3D3(JF;~f9WU`#^k2jGu52a9CeZGMP=EuxJd#-kFeuaU{_{%x>q^><dg2+dnO!`qdn5A+(jz+WaVJGN^4uE-N8S3>*R#2rI%vlr?^M8#HSbmKcr%lzLt2<r$Qg{P#&Ue4Bt@5qM^_ACmyY<mr`g7QM#h29#80k{<7TX08c2$g{qL2Q;2zq@|B}N7#;Ztvrv-1ko+mEY(^0g`Bo{;VM>BxwW}{n#u{f6wL$1bg+ifH%UItsm()27C1KB`%W4_xoM(r#&kaUcQGyBCau|2O<qR+`%P{6FOz6Pc4Vx<}K!G&=<>`G+7?y14B}GuAnFd%G2C~6vm9nuxL9oU)TObdjO>uLGlwjEDI@Oz9+diO|Wf?75?7c9qPh#T&@?}MVH8!Ks;IvF<u*KZHSMwuK6n&&EZh(}0!$C@vARTnit1w74SK~JCLDE8rL=mG^(1&(4Y{rrwO0(<QKc7*==bO_bKj4W!0V|j1S|LI4%XckH_64ZKyOit;l3G?y-sM!w(xTed>j}wv;<|W|^!(&`33&qal(F(96i(%Tn_$O&F&e@-8<q!^PBKfpp0KPDB72u$my<YQSIXp1l(;?lN5K)`1%eo)6v|P!07&(n!}r1-^eYICsOreqkdM?*$RbOy^Zk?8obPkK&-wHJPjqZ-Iyz@$x{S7-@|1>#&Uh+oU}S6=8cxg5p2B2U^C**zkB*EH1rQLDNr9oK&?C}QXr4j;kx)pc$}})&n}LDB$R?n{1dM^!WDE@)CML5tn1FQ#$7Qr`!2yS{7@KB;3?Pi*)@5WI@Zkj-x-G*<fP{_&K4f5EXkfC<1Q@8`Z5NrgiUX#1cI8+^n3Pl*nMjcZ7MGLO7OfULh~R>iS0qsS3a;3_^j1!EwN5jwZk3}$J9KKelGUv;C-t(+Dmlg6Ex9hX<hl^q?ge8PAz3c>m#%nC&qxH4D7`2kzN{oIaW3{LJq9Z*2uVt<wp=p-4Oo<}53G{iuo5-l@1+7-8+acQjbM6|de^Qz(!P`4{>!6ah{6|R*IBEWU&?92wK~<<I=0nb8mA&Sq?UNT^_E-)R3#+$ZAk(`QsUrvIFyp-1ATIc7bSN`G<i%&9*;ULkqA^yNj;S3g(4N31W|?^(BoFqC}hdWAHQ1iQYHTHl*yAk*4*^JrcBCRZtFn~;)sM)6{70#ozD|`iIJ$~Ee^l+l+Ro7uUsnm7g|16{aRbGzqq(1|HWl#xN5HPb6^I*_~;nnfsqU7@Sq1Q%N+RDWz1s1=}zm6U7%go7n^Ks-A4uq4-ChHBQQ)r0Sldj1vJc{VXFqaEr7vjBhVrOA7Zeq)o=zaP8b2-989o*0Ui8?9BKe<I5Iv)d~7m2vg;4=@W5z%BLb7LQu=zwiCX;zwW!v8ltY3ip$a#Jp9+y;=cLt<oG6MT9Q5K)k?$K#np%QXdrC;zp`dWr6^ufiP85oTD&3#>#^r+I0!0<StQRB{BcbHK9fc?xL}j$=#t-n2m-~d{Pvj-y_5-x6Uj8H`q*FmrtJ1}HYU%z#oDlr4s>(q>{G-IUfA(0VF41#%q0;a`104J?IpD#vG_X{#tVo4~MZDZ{fTd+JZiaTj2rM?p7>Qcy8yKz&(E-&Oc=|?*vlMj7U6s+2)jLfd#i5)yA&UFSw}&oNhT0R1>PnW07#Jhd;LPXzKI=ned~UNIWoz}v>av0w8RreZE=xL{t6++~A*=wbwpOf=S*&?T+8LX1iz}IeLkgmDw6CC2lpq{e_)+C}@h+az{iBPX?~;}x5heun(a1a3T6{4lA-Q88HAaH54)!E5Tv{XPSUMGaN0MaJa0bh+qnz}}9%Mvg%V>-hQmt&<8Ir>=d|hi?8N-i;qC68ERJ(2kXEtQ{aTja6#GKCM3JIL+>l9a<eJACv(+fk1u#Mkvi=y-joWrOT7AwMJ1OOBi0D~|9BtS?el1PMd@lX|hRAft%$xr2@*eFR;G^Y?^MwtPD0T37n0t5i2qfKaqC}N?4Tu{Z`7&?$X?F_J2TP~}tUvlT=Vc<@#G>Z%EmOz@=pw@U^%{8lhDozc=hlQ0I|I^2J^6za1wRrJ{(ob1bzG&(wF#5>!%w8hacxPH;cjRUtg*@Ev(1bQ9irX?WY(ktaN4}7TXvC1%-dh$o*SnK!zD9DJ!Jf0=X$y>EM9A7a&?l$oIw2~=3Wx*Q2_r}{Ot1BAh_&j#e)KTVU5bz58Hm^-aLGF?YX^p%Jj4?gllAcG#@fEhLHIl76yZn$!UdWbcS}MJR2Cp<lO!w;Y$Lpl@_q9zCdLLepvzb24S)@oa&@IIGhvJZQLFh|93?^^lr)q@VS@RN0@<h2=AW%}K8Px{?j1R5uB~$!(<TdM=BY_}g;mfMm9R!gviw_f(CgCW#D`)$UGa}1!TXm>fOag`N(wF9DilowGfEs5xo(GZ0dXj+ARiM*;kfyPbw}o>L6x2HlD)Ob=|seQNtNrF0x?!IO<TzB0M-})u@dw;YbJ==FBVs^JPycf%J5XEGv?(HQ`r0J*~Ui2m-b}!jT8?DZna{m`y*wsInAWXlC8sE&f!^|<~er@V>?^3ZQrZ}Ill%_FK19CK0OtJpOdl;VYwbgt_h-akoK{Ha8}AvlNma6jg17BI?7DycojWL-eTFl0H*J_`C}&^pzxN6{Y`U#st#IhGm4kNukVyR(gheOIvFLm7`SK)J*flV*$Bkz7)W>WQYsrWJEq$c?qVOZ4MU;G9Zg90vb?bB3~JqHcVuUy!~LCD!#WbNxQpbbv08|~!uzQtbK%P8ivX!U@vfc@x_pN~h2#tK<dImyWQ=yoY=qAvIjxcom@Hv>@pkCsKhy-P!ytzA125G|ccLN~(LO<0aOa5JTZfkbR76v57Rcc0n(J?IJFBqdB#iHClBgWJkeSg0h3i5{KxRbe6-*hix#dspo<1XRXcv8GZIqfokZ4Q>YBH1wpNP9m@^Yj<B#9NV7{VFiRlFE-HUfA2QNZ{hp;Sw{xIn^O!t@jHV{N+Bc>&xyC1_<T&x;DBrg#)rC4rhcTaCWZ^=bv8mtU~F8EFQ@b6t1C>x}ZaEr!$8+PZOsh9ryUtOaS2JkLDeoZ_#DZxUMh{~TuD#s7zuUq55zNAu>)yWu`y`C_zgIdH52mIBNFfN<t%Y(w0(Uf}_ga<m$3tLHl^_({0I&KVAo3EdU|F@RX?MilIVvrL|6OIUOP`GXzphf;<|a}?6&6G%lE3$ujV5Y{qSnxoarMx@>gS}!-d;IS)cljkJrL-vVJ$EYN#;LO@IOs;&DPVy;uW|{L3G1EYjYEbxdt4c}_$B}fR&6|VlKQ9QWdPBTwqRGMlWN6U$-t}!>v}iW%d|XSXg+U%2TDw>m3h4R81vCw3&hM^8kAi-faBIG%B49>omOixDVK2kyI7P^W*=1kpiw%H$!zE4WsxFBe19aUaz<8;`+7&Iv_K$RlwMWFw6F-eatTJJ6W~C@i9S@uV>1Nb!e2_p9SO((^$uJJGT@E8sAsXw<U^d~Z9(Guyk<}p#eaCh@=9fCj)I-1yo>U+cvw*TyV1ft+qpF0$x(<{&;WMRY1OmdBK*&6p)=_a*o~y)Yn#Fj@8l6z&>H}qyQ3g`}M#8<R>NPi+tj+l|CouuY`@ID3^^U}&A9Q4>@gcw%dNW=6F#L-dRXJf+p%R2Eb|{MK=B7q-i5k-1qny+~PeW?haIa2LMR7lU`z)HcirT=9Ff==u5Q+eSq4Fk;GtFZ6#0=K$AQ}iFeu$b~(A1``<RaPCYN2&`i}p#9)_}2){#|o%p=bakdD>}46zzAyr;_^l_Ft<NUV-}KlpFZ68f=oyM^{F#y~8+J$*F16**{1NMBQfp3Z8v@i0+I7KA1+TeQK;AMA$K+ieC=!5}?t!+yQAPQjw165uu9xL!W>KcdN8GN~+Nejacx8{h4D+YKVx!r41=yx&W@V{R55*oHj-h+=W!7P8WoT8v1mU`A|~ZZ12E%5ir_IFT>TY6)cCWbG@L(1Xz<Pdu9%g6|ztb*`88K;g{yFEb=pkY0V3&kBeVaq2>DY?BKzNegE_1f)<+@0YccEXb{*9DBPJam_fK<?~}6Cp?o+{$exb@JtQRSfiJKTP6a_|*i?gB)pX!}gf?wQq?;tx`WTKWSJu!eaj}|lG7+F`&K;u{C*d$;gUXAb8V=ePcLM~Y1sg-``!ZqTZG#x}Uy-E4V6$?!L0uc=m$Yz2ynG4F+b;`5MGps!dTfLMb?8pMmEc;W&;_mxap*H?5+OA(c1E39O7Ej=5=0sV=>|qDUkW}$JXG>f)exP}x5K8~%*MF0fq}A=phL-rP4rh7{ILB1jfbSD`<(3lu)YAbf>`m##e8TjmdRc|dVurP*eyn02~+*+!!|xp$x4^kQUXwHqqM@V^P3wSOUV+Ei_7cOeW}#6wSMAi*&h8X&6?Lpzq}L%7;46>v}1j8cTcHz8Xw9G@y;nzcD{HBx|4dQ$KPWrl0wL7<|HZF!%{3<F@~-e+q8#lt=$PX(O4xw$9pNOO%R`!ac4EUlP+F4(llw{6AgX*rjxjdD6#r#B`mQ5KZUFp=X=LTHeVi5F-9pB%9GorDWM-w(-NU-Gx#|fdR_N7jCg@H4%f=%8kdwOD1<cFEV-Cb8>4CLas`nTfLMv2u^WabQj1r#kAF2_<S`p91~@Upt74!gfNV*KF90msX#+ci-(B$~2c!{#1T=-I1jOKx2OqV(b7`e&wkXbWf=0yhjYv{ZtvvTfQG_mldjOy&i;bu5fyK&<55gW6O-yFoE3?V4F-v=ESoGWU`qcy7CtTQw00dBRNfIR&;u9`yjc7t0ESiYk%0Vl@MKx-tP0wUAHe04Mz8AElB_WUox94^x{MvO1m{Oea0usE1=4Psdj+DjNtP9E*KGKBI(d`awiHegQ)ZL|MR>H6aDP%ZAcVlmP69L_?DfY{z7uJXxQok*JIBN?~w|HlL2YnIp&9;s4<91vpyL1vaBUg4!M2*~Wp*@}cExzn#lRw2K0^>4@@LsTL+NP&;MaiGTGLS8Tgy9e3kTM8Vs+I*hPtWfq95>qg`K*G<88}9ka({l34=D3Hr*q}#l*5-PKQIbJTtvat%8B5bNl$`}a=)6?@FZ_Q4?t|TLlD_qJYw%^s_ECUbY#huSSKha{~}FPE{Uxt5&~cjmP9K3-vYj#SJRsAvQTwPp(yD<Xsn6C>+L@>Iydi@noU#>BC&*=pxD@<PCIP-`4Jux-E=nW*oG>QCNeVE=iM?-t70=QEhpxQKfu{{d_7MqSW2QP)v#heR_2LXBdj8kgW~#b#li}C=(#Z+M&o&+%)_r!Pn;;VZ#q(cJj5&=4b*2x&zXOi$du)8@lSXeq~fdTI+oTRfIk-lTf8Gg+mB?}I*Bn^4;t;QdcWqd-*~l$=?npGq`HPM0CYR8Z@1sgl*$zlsaQ6S@fpe0*3>z$V=nykNvdkA#a0C_-r51eOwlij3@;fQ#S}cr&|!@f`==M%cc}y30K{ubOqpkc6Q~9HL+YuRK%wnvZg@0Ya*2o0kPPf0X!24&=&~Y@gJ4dek7yi<wDWdK_WS4>#P&p$<wKu*`U**OW<QM&+%tt}Z2*<lLcuE|T^G2+IWQiu_5$~H*xj;1NlBNUd0fSyl?cz+;V3=bBq^`6EJ+r_HA4#mO16c}GXIXj$Z|5MgbIY5jNk<dSzejV<+^f(&u(6rVC9ANE2Q$0QoA{By#3#}`xl3(9_J?{$>i$tHF7bWEb_Bfw*Jp@N5pc>oEQsp{IaEZse{g?eLYe68s&E2`??iVw1={Xt6|Q1-pnNAp>Ta5UvG|gD&A8{xm97kvV;JvA<7F=LdjOV<c^<e2{+x3phieX&=k4K5vx0<N^%mExpJA4DnUZS@D#PU8`i6waBVzY9x~z}Op;!k$_{bO#}J87#BOX?244(+5GKT$r3i?ehihU8MNq=)6>uRg?_@q!7VTE}5K3g(&xs43x2FTo-h~dK(;XB6%sCPBY>fLM&Ebxw`ct^xJVT5T(3Uf4YF4sC1_HXNOcA-jnpAObo05f`p1b|`S9z`ABZLk9tB^FDwq_trhs1P)I}Vw5la!8un6BtyO%)Bim|^Dtm&81lb~2^j4|tjAADdS4fLTveD^k!6QYj}XE``RSjENDY4=b3RS29V_zAQYDVa+Z%3A@Rfk@|!)$Y0F9+H8TPD}-kk_M$@Em8d~OU^L0rRIbIweT|wdW_}0$il%pbnj7ROLO@3{1FqP9=+$iln#MdiVEvYn2vVZK)nB^F89t%^oLsi<2r<~)&na!)<XVt(0ADMg3X5MKpt2ESe!g`e-SR*T30wl{C5JX0ZYyTKXdHBjrheI75YK#UMeQM#sccuDwEv-rr+Abf9YHP?FTohjB5*WF3Xlw?uK28ikf0nKNeX@-rhF~s!osGE_LYnQ9HdjLxaEm;5=r*>IA4!H%6ydLmlprz-FWCOLbx_`9Yr+~(tlmUPs2m!O7m%{hv8bc@ZPLO3<&1P=bz8$BiG1g133Pa808=!g;3{2AMEZNCs%MTKzABynti#ES{kra)BkzrWa6N8zssSzGx8K+4BYuLTb!a*GFtZtRocUKoW@t;wC5&82}prbV?E;Gdb<!T8sEep=o!U7tiH<XmHuW#T0J31mavDYwXb>9(S-Hhc7b6k_ftKt_ArGk^%3T-EBdk6B<e~I<!XIb0(J)<uIfpuoKH?m2dh;VH7oifrBl<8iYKX-tsNvSl<BAUw?tO@E|>`Zmgw%oIGh%-&EWVTeNkheNB_O!nWw8GQ@{)yD@9F8ybztVC>isW?Xy790yI1Y0GWpKH8CK(Zh9!aKc6nCG+WK$_XRWB<XNA3GK|jq?^nblU2+)votYF&>m6<Aw9l5a)4EZ)-pB9*wm!hURDevE1rB6IL*RQ{QSb4Mjr|3O=qDm?e2PFnDDvKVV19Qww>qI(ZSM5Y29=UWcv`{$AOFRo(^(^YnISI#S5n?=5D!x*M@vRH)MBIZF>hn%Dw9P4MFo`jjm#zkM}|mypzbfj_+p&26x~a0sG9$B%>_N6vQY!oPMj#Vg9v;J8o_PAe|)})*8*bF$wbm><Yo1iIILlGrnE$t0zH)Y>V?08Abj>qeh{9h$9R?8dOe%MwT`^&BNKNt!1dk4pL-f{?>WW|49-DM(~II{4Sh+xr@RGm`U0WAGC=7|<ay2V7lBqoAOMB}z<s&@^%OSL6ErshvtTQPR`<c-$MRn!Dwupweu*Y1xf;64KSovTWH6&&?VBK)1W=Ine00k(G$^z{VcbrS>ix%l=8br=<)Y}Dlnb3$lVtrH!w*O2GCC>}4H;OGO|$+O$L_Gl;IkmZAF31LZ6O{S;L-6Zx}-{(NWS5sSQ{}L{Es^wj7OOsRdoU@8Jv8p_gAMFo_X0>(X+^|#jGyhV`bwZ=d!Vy-fnnT5aI9rj~EO#-CjE5KkrTL9XI1f&yaiHH_^Sl^u`sXg^vO*GDuBWw@pKq-GPf-&{(HcovAGiMRmH&k)pBBqi46?o?eSjZ7qw-AYLO=8UGqnA|*^vUj|zX6%TqpD)&zxkmM<WQ}lQ(Bf59hI{Xq2VUORV9MMCz4_4s&sKJAm59-0IEFt)?Q}1n-{vPEYpM^!}S49X0#5SwCBD!K=f!M1=Cx=G+8#K57#B=}`!OCUK0Xv66nJdh1IjLycc`q)@l&)I+9a-6eg_u>s6f|Fjys11dViZwnPo<{wF(tt%h44RN<vCzog-ly+2`dv*#p$e-0>eW-p#bli>+4W8Z9Ra2+EE?X2h_9x2p#uQgSl~gWF_!?bUkjF-n>GVf`Q`O@yCH0j$WDX2PRrgq`xbrFiVjZLi^Mc@tSiSnLW<^$E(43d38y*Q>KY^*@Gl&XV2fZ^z?bzu6@78PgZq}X3bne04(T|d1yIpk0>-;sW`#$c95_ARzl73%6`oP?d+IUPI(;6H+YF#{Owg?xEN6S)Uf&W&G?DlJ;Wdlhm#^q8d?dwm`=P*@~z`0p^E3)QH1D`l7p_PugD}yC;AbH5;n!(nOX*k!qx+EBgsa#gpr^wl6PE{`!vH*#*sD_=E`iRMlYC#&OxvXBGA)OW43EiK%DUvusE&WYAn~mV_U8jAbiYS86<BoEb_7P>bvMbH-+#lp)(h|m<4<4h24iKD?_t-vT5L&%}uyPKdH&o?g&T61@Ud0!17srkrCYS3@KD7O$qC)yxg1Pzs6=RGnH^V?L8m8m_@z;9)YaEydbI4ouYmNv%nc<*S6x^8gkeH|6vmYG`W)LR7b<DqC|GUy&Nv&>nZp6r%Qy8{9UytC0Ht~O?hJ1ip4LL99XGkkt!vgYy0+|i7!eqZ4eQ1HQ0>c7kACB@XW%~Ic)f-)w_#snKW^!NZi((5KRt~>tqlebz>ak+f2VsH}}-+Zk!$U<(dA3r8*RyjR@E4!c63ivW{y^V<9>f>w*f!z>p5dam@K@2U$i{Jvx_Wn(_hl5uaG}<8&dFM!Wdi`}=Rlu)VG43|eJOcjX}^TB5k@Ivon)9hSogW*JyE2?#5s7!(7458EUYp_x<|xX8f{v4EiJfC_hoEA5xH)at=p1Bs@hY=PJ6J@X6K&M!>NqPSg<v>k|9bxOuUp|rT$Y<Q-<)cN~MlPb=3a0F=*XfmtxPz&x0U|!xfA6auqOB};wx9Aq3e8A(Kw&n}JGDdrmEVo(Xqd=2_<1&1ykl}R3^G<cihg*RO_cE!xBy@efY8*f}0W*rw%XN__``dfiK+|DJzd#uOP^kr8Y-rR^I_SC1lCm;C^p*R1#N<K^V+UULCU`X})Adisu+fj5+Qknz*GMp-7!{x@%z9_pM6q&VY|j4cA1{+8o_~%_^mgU0a~AggFli-N*7tr8BA^ctn}IL(0RuHGbRliHz1;IHSkFpW@bQaooXrvJs3I7c(>@weYSVS|<!zz5bVgS<QWvDSC6Pkb09T&C+ZdMxh%+N38_+--S^tzbBlS~f4a>qaH;M0A?-3x*z#8i?*Y;{#wg`ZlTw<0&sbygv_dAKJ0HJEIIq83msv{XS60c)nGLE%3f%mZD+f7nU4LyJ1A%&_%Wcpfm#V#a;Fvq6H7Xwf;YNh!)&x8<z?P-%U+9>j&{nB<J*EUxwGeWMiAXWuwO%XI$D%6X~F!<YyIyCbv9Rkhoj{F%PfEN#8s)W#)7>o53_Qj)=VM#l`z`eko>`7?yGzRmGk#Xu%BiR;!HOPh@YX(odBG#O3h)E&E)0=nOtS}Qk;*HkaFG%Wxwg72pYaOk5>CFP0sknN35V;Q{FzkDOOIR)G5Xy;{r-A=q9G)~4C(N1<Cc+F2&XE4gNbIlP#n<J>%N3I))?#9=<ge4=){s+1wQ_Y<XVH8qsYI1KnQvpujkOE1z%*S~rK3sO{ZqS*)2k@ac#85Wg0`tH?x-Go0a<F*!xueYcK*L=|30X)<5C>qql_M);-&4>JO*}4k{Vm`>a}}2`rbi1#DRbx40VF^$AzyADb{#-0tQ!|iRh;opdBp8$ZdL1N_@XfQyj$j&m!+g1fNk?gsqg5-Z>s^js3EHZMGM3%0y<#J((YS6&3K1Ta(&rL^xi(y4S@Z@Ei1zaXssDs?$9o9pLr0>Z)a|Qn13t+Xa*uM$?PNszl^G7mXSWa?1p^3o!!p+7eCV;i?JcFLL37V7i{YIJ#Fag}#T<H!&emk}&;fYL9$hsWjQwQSdwqy!IVZeIA`YqD6(+E+3k5D@~Jo0ZH=tND#7E^0Ih(a1})!_}u7@Zo@kKCM>L#$1L~^*SKL=!1h_d<iYG}t=GXQB9(3iX!*7CS9Fx_+0t1#ScjRMd4(`78-PbgJ>`g9RRVlO*o2c=3y#I={LYcJTsF0kPC$%NIPWb=Q?QswhNDs(3K%(RC~in7F<gJ5lxPnu-~u1^{S(s(|D)BrsmPiwLx(TszB$%48<y`jyepz00Ea~Q!WPj5eFX{9YMl6kRt~2Th+~DoEFf-?A+zFNau%_^P8+}07Ay<a($}Zux1LHv;R5-1r4g6PIsXSgv^%PW2lTn+`SX)(NClU8{M<$}fhtP45Ibg>4~|Xwxn)X*2VfbRgz;Y}FQG2@zXGelvsFpYap<9$2_8!zA+Tm1eI}(>qVo~xEd*Q}>Il=A;Q089f#RaexGNQrKC?8%;CzQ~ZqIXg;T3%Pv97FPaQkQ2>zSay*%Q}0Lv=AK>C$GW<%l7*BG!mX0LfgL9m{4FNU;N6K@|@`U#X;#O2!pFM6;OXYQt;x1|AX!D&bX--@hNw=4!PfFW<J3|LMy&xkN5uL+>o|nF!F{qnT|_A-~$c{49tG_77)y91<!G1zuxS({=Jb=@^1|vjL3*_H{I^TsaE;J$WZhtP)$<Pz#OXb<aoehpu?^v*;zPl^lWp@M)&%3eNFJ&)>`QaKJj#rcHG1-Y(fT8Y8aI^5BeM<LG$w;j3VnRID)cfZ_i)TZe0OfU!8(t9ECzli3xQcX#b;0z`tYA1~7pV%OvP1B@_rL>rcU9gyHUfiEAFXo&-DU5;a!YvZEYH24R6$!~=4zAsVP>kd!~11~Zi7+n5Z-9VU3xJexi$V3NX^Y~3*i|H5yW4#M}7@3nf56I3J(Rav@0`QNgeC8ZRGLIAji5D^;iilsCzV=)t-Qyo<PEL9bo2VmaNKI2!oXS*?M+~X3J*#))E8C`E%&b;yi>Nf|js_u9cDnqRtWO7j!#JNXz{p2Gy6gmOP*CWMlgElObMogWBQ^F2qST2r&vnrpM~}T%9yn7V@hd4glQlu<BlmxObyFN9WcPlS!0@GpFB3;v6ZU*(^57wM?0du?YW}#C_YM?e;w|Fo$9K4+R{ofdlP$iOA1e?iGgLByhAf_hQD#U}MwQFaQ)WM4<i6r&wf)?BxW6=sn_33@X)UoNNX?48Zj7r}*3Lf&A6%Psi#sQH1+;lj36mX-B~Fi0iqLJ%)khUsD8Ly2<v99)JBZWMHj@LfNit}(+BR1mRGF$t9e`axNyqc@&c`YDlw(Si9NP)fk%$mxu3e0YF7*L1vd|$(_jcL&<p^V^`fLz$Pa8#V(m!4=(+(Lyr0T(W45oB$`AqCDmmz2rI$8GFHZr2$7@`3QUfajQ<wT0kq}JZOWKy(O33-PFanHW@-*8e0BYm?|K=oBpK6C|01Sm*UF%tf8jQYe6b~8MkY#?gQ*baSHX<gI<cbVeA*Mrz;MVVo@HD-hoA+&8$;sRx|aZLQTlQ7^5iaH?j(LwzL^QCCnXV2lQ2Bsf~e_snUd?^UEbzBhSZJC)iG$61nP6DNgt}7YaZhl}BzU&)C=*yPKYTJ}0G~^*E<A48x2e#zBhR-&nyz?i3j&K`nsb(l4*`mIYA4R<yGs+B!3I$wBucrsF57$bhPa-mgae^=?+FI5Jl2pM=R_sO|MzRYch31pdiKb9#%}IIQ_M^m?vtv1<P2qM13%;3S!xW$E<v$2gApyfqX;0-rOH!h;?7O4Xhe~ANzy8UfJhT?dqLhTtcMx;vvB?#CW+I7w$_T*AE)I^+;PiTj0-C;|0W2>A^DT$MTab$Sk~|hw@%t^AX8&*1?5{beyofOB1sio^(7CEFlzetZ|C7Zo<J5HtnK5i~{leHT;NI~ZSWlV~jj1T1sF<&yLn)E`UFC+<d<KNIBR1rA3}f=3oxSp>CV?4yeidigP=Wn>W1LY`A1(5xaf^)@>Q?|>4}wKDN#V`xZ%)<0Ms;4K8l4KC(UAzCgJs^?%AiH5st&FeLv|FefQ<$t!sFnQRnU6DZx7v{49N9!g3<qL>}$vvDEbjxt9ZUjn<dFgGz}(FcW?_4Ypycmfw3n<<X^DJF6_^f^RRrf!BlEt#UJi7(<vl&1S5V-c_%VUVHb#n7u3<1b!qCL!pF#tG1m1v)H_%Lw>kL?6JGcu6kRr?4!B&V#Wu))O#A}w<T`D+ok-?w3=mh91T$gj1vOQ@DiJy(fnksFhv)--W$&0Z9sS4+M-to>_wsV#1Mg!g>i^3rL@gq&6Up2~5l*8xUm!<3;y)IVtZhD<|Gyo%nUlyzFA-&^{Kz0Sj5$iAq35-lHw=LbI0>Mw^9T3&2$4N>8?LBAQS@t@2`scVvAEBDywu)B9*_>*&u^g2FGRRwIAQHQ^k;gBtGG{FFFV>6co3eL=zMefIT}oEigDqPw2Dxc_~4`BUn6+&eue?aKB%^#nWg>~bz|t^2tx~xu@VHZdj?l$XKkSO)hJIyP`POV#F)((W4WGbU8o;!w31$NxoVx0ZUBTD+~JNy*LF2s!qQ&SmvE56<cXDBiK=5)0IYS&k-XJL06<D;13>q3;Q2(g>~0GD0T37u6Zn%^+vueOj42ZKtIRKO3(jB>BzP8>T1#y~xnAwamkO1(U0`Z_qk2I_2r9TPns}NzqJ~SOH*q6nR=djse>yWP{n^LmQ^WVq0SoV7woPS{-wKD(&<d;cCt#q3C%(LaI2mF+ID0T;R97amz;Pb$Ao7BKP?lCqX2O8KJhci+<6Mz6ksy%R1~WVFg+5Fsf(;exf})-oTe3^_y!;1n4_Ww$yQE}W_7oh-KT1kB7EAm6!F$BF(IKU^Z$tJ$wfjE)N4j6|w6l$p<U!S({Bm)rV;u&Bm=x5^;VPL{OVko!{PI;pt_>V-?k2^e73JE+3GFq2aLp9Vkm!%{TfN+D0c^ttPNPLOUU)}GF|`ZdaoZBt1>Hb^?IHdNkj?o&{Ade2Y;*Q}`6)vAq)i|V2`ud_0wI+k`?xIHIU9M{gpVUUSV?0UMq4-*1@N=XGx;9@4<dHtN5VG2PsqKcYT$&#00k5dKgZ{#KbH3zZM$<EY7f-daO2r9D8X0<U1ewERa0DHu__m37|BzuAlw>}AQ6nb-VC7zVV|Nz;>qrjan)3AV#}Iace|Iszbr<9V&9aNK0aX9^O?AYaP}c^(%S=wYMm3FyyK!16A3v*gR5l14U?C(^e2t4p|nP!uzk$(AFyMq4y#K#_w1o%Fck9rGbtu>!>D$uXo#PPe_BA9YE%-Dq=2ni8GwMou6O+SVCGK%Y_eF0UbS3t9@f}~tCJ85iERNAMi<%w)!8IbQrgM^<q@VpUK(&<427deg$kigLOkpvkId_Z3<#<b94Pg1t~}%X{PEs9WM$COGgmyeGnxtdgT2}h5Ck0Fxya39k`_ku=4Xc4fGUXX#(CYLR}#<nKhUx`i>1|QR>vR+5!k<aX|A48tdRDYUvM1Hvofz#00bdpe2PFf9j%#OXs@$BrdPvmxCdS-%esf=|EOMVIg?3VDDn>M7yh`r`h>^rG2;g8Z4F<210h&5O>vXXX2+bJ0vJcP=m_esJRtdpf!K)%nD@{0PV<PhAyr(?Hx8h-p`L4~t+qmCeQ=Exm(;U1ogyK@ldal<44(3NfCqLiedAwWCL6IgX${3l2{QjpKNki;<q!d<1~vj<ky1~O740rq!njRTH_jDaf{Zv8x>#yBO`8x<lz~{=d9$0hBu}pN_!>O}dVQkXcPw#U(-NF~4RLHNL|Z6lT=n(hel7_{T>r)ipqq|M)^3y<aIF!9!~1C1X9li??~0ZuwRzc>^G-3w8Nd}5n1hfxRXz0NEw>j0eQ#fC3xk5CNCFPP48!8wXc|V=jwhuFIbKQaNPl@!Jajf(%r;L>65>A&k8Yoa5<)Bkro$lQ_u`Znk6!q;4#)uejh$0e!BbLC4^yA((hf7FAkH~=Rd4SB$Da<B*3-{QvCDz}yOIis?<Z9fjmHv0O4v&hv!j^3gP4_0+*ECI3=t_3oG+BtHh7h{jZu&PWuJORS)R@FDT_gvotun!ROL_s?|mXm{8XSI_WfH`MVj^j<^f2IChO*>Ub&I98+VRV+ER!O>z7q%+!kzbRO?%h@(>C=ckA8|1K4=I{>Sp7U-wY(!;#5hEcl+w5+$Fj`h%^`+5RqI&B5b0j>7SR3aPJ`(|ql@`x>~5iq6)7-MQGfY}oE;Ut~qC1Iy`JB(2-?aLD;vLJY-Y5$7CkRV5;fwjmCM>i-<y9Oy^xfQ%LS+?mCZ*^bD0f+l62bEeTQFTqq)UwNpUCVie8{{Py{_l(%taj&N{+}=V@q<n_b6M#3*w!Vvvm5K4P`LAsR4n!r}cuU5H9@VuyQeqa2Ae^j={W#Zd<WzyPFnd~2noof_XmN5i2Xt=5tMc>I2&piTc<fR=w2!j-y89!6$$?1m_-&Wm%Ii+OJ)-=eRHOqmY-;L_q>$mBpa|#ou?<74{L0v-ZE`lKs^H(3!Y;~m_f$B4F&mEOJ8GEDwI8d*K52L;Y@-HF5FjT~q90l$3UUsCXnF2gqpVo`n7iiB0=NbGtHM3=Q$xv$AX6a>$AY$XO9U+0>-cSM)>lvj@w>>F<*TX|B46-fd^L5<^3oKQzLQud(cDx<@5JnkUqm1p8=T~Mt*UmH?6s!;9peo#J0uM+ImK5{>%6G)GWF&Z2++WumDIX);akJo3s96`ZGVP0!~`$E@EAzBnSf|Yfi1g-8VOofLL+y1SJWoD^)NpbzpIoE7jq{>AYd&CH}2JB?d?-{4(J(yBC_7AbRa_+g;mfayyctoziP6-NUPZ(HNo-!9+Qb6_@`4EPCWmxDa$B&R3u`tnn1Dl#-BQ!Ks;P|5fYNn%Z^0HY|;z>Gak*b2LwZlO=x~D3Y6O=gW$Jg`J}<dSjnQIt8L^<0YJISEML7z>9iYckm>WlWiEY$d%G6Dr4$e~@NnNt*W|-_wNiE$?r_nT9tz;K-^a)636t!!Da4})2La%EXkx5nh4!wHl9zI9r{^nTHCqnGQMw!<EP*!}AHu8lLJY+g-t6+gPY~dfBT1`(f(eh48!MVGV2^|q$Oxs`jrcW2`NnpJ{>2!&4i$wO6l+l?I(d7b1#05O9D*g4^6tnVH|JJsj*>L!QSy#~F0xEla}_mO{PvxHfqty3a5gmiH`@t5YTie)WshO+=)#8VMlA+n9-uIL>dc!=+QMh1(I(G~<gN{EE^f&aH4(OTb1h*fG&X_Lgd`NQ0$*@U%L<XUw*1!=OQ{c*mjIjS4@ecP##zy`F7DJje0YZBO0o;JSW0s)_H-}mN@1jMp<&#eZuKp~UVU(Z_IpR>j#<xWsOY*YB*%Yna`iQCaG1<cX%DtGkuhVFGa^20g7c_1(p!6u8-~7phFwm;G70vwLbYlqdK!U`^^U}?T7(TEVjn>|c=1ZocrH34yvzl4^M)cmm8LAt`@T*Y+{?(#L2X-0C?^6mX-7c{L%}^kc-?iIcKTopKEycZuORnRG_m<`ThBh|rCf;|3$25i?7H+T*@m?=!T1U(?$8xCXqbMFon*+A?$w?ue4guQpUxEmz>v!RX7XHNXx~XzN%_=8I4<4jHfa>ozePJw?AN4%QUsZnh+YfelW%wXa!up>4)NaL&u){X$6XRb^$Og~nw#b^jXclQf(f<xQoEw4UV6lAIn`a#u#04R1BV}i2*^sVweU9tSyygTA?6ON!)FlVSpSsFOjNBtIF`GAvxlKAJm21FFjhpOajfBGFxcSnzcJwlSi{#!%1>>e^SKX!is8(C%8h5`76R7Qt_{gD{)mg$I_(NoTA%;T>_W=~=&CuY^Wsen;ggD@q(igpMbWQ$CA&0Zj}aVW+amC+r%(2PC}Lf{7NwK4U|5u$WN2J79c7AjLS@lnRD#KnuG$h2sc?S7Xz1G+y0x;pH(x(VkjtnMcGLCyd<(VCAh}_R-)DNu>N`0Wt7vq8_;ZsOT_DB{k?F6wF+lk`OIIE~R9ZsKmFwC;f#9<UW3o_&yfkZ_3%KhO=&Z{eCiosaJ_Fi`9x|M4;mXVL+>@q27!z2F@`8w6@x>A8pqTCV`>pa4JXr?lz)uzCQV=@_NIcT{6Vy@bZ+%!ZKjSHTqm7Obyc+P_eum=5X}qhyRD7UxTGnJadtN1wXH9cpn7BE4)?TLe?0c&NXKoXaD{p970LxUrfDtMMJ>-%|1*Bb;g{lP9^<{4>KLxW%p9uwwE^+(?o>2yKc2o<wlpCqtfrzZcH8^82PP$ck3+8%(nr}*P5MmKCLsXI?BEi~2Yj)iTIuNuq-_{hyIL%BM>P#VN^t$Qc#%C-VP~=APH%Yu2pV5{!V2RUn5mK&{1rb;BkKOI=3Edv0C{ZFTpS3LIpQDSwugmYp@p5==S(?Q8K27m^&uZ8xNh#O|_#=*Op67M^XJJ{l#zq^R6)U57{NCQ^K1dBHy20uYPm~9BEF8(!>;CFP&svrEcISl0QBzB$(RS^QPM%NYZp%%7u7|u9(2=HV4@rwuP<IylPedW1{~+d#aehhw1Pluh%y+UdRZy%>Sni)VG{GG~A>i1x0I0?J+=0&^cejGoGTX$|u{BmX4tFKBi0P7)y6*xIe-_nOpnNF)LJVliRHJUvHUwC}dI3io#)3466GZ6Qq+5<<p#azSQ1zi<gp`oAwn(mpEttZ~@BqTGEF9>bV#B3Iv3kE*VV|`lRJ*18Ms&ztZ7OmAD7Jv;Y?94IsN{&SkrgEbGx6z(K^XW)0#i8B$~!O#bkWBogw)E55|(4hN!M!~XVSTA0#G9rW@#1Df9c<D>cXq4yd<GKddzTCW7xLnI^v1Hp+3esPl_I(i&H*B6mFCF8x%(qj9egsUWw9A4nL%M{{`5dWrItEj@o1ozJqS|KQ@W5Ao%ua!*eFL3TfynEybcDaT)VB7!A@Sd-KtDM`5q#8Y~fbJB6y+6sb9HN?$B0B+s169Z+a)z+6|*QYIplvjM6Wxte;{XMG0p^7&GS1lTc$wKdq3=k5I!rs&Hyh8gE{Fr`ytFsK*yOvxw_ATqBL*Xc-;-nxB;Vnat&8C=L<ArUmTI!#|{*feb(8gVoqPbNz>mnYLdUWvxy<+upYzI?^T<v@SycF!K&A&b=knJMQuReWAS{Xe%%v0=!|=WQ#+n9CT=Z!<qy&Fa>AaJ-cr&v6)go+TqOZhFKpJ`zRj-KPgT0l;90i-iGc*xFR9P@)<dB=nYo0cmC4SKgh!S}AqfO=Pur5#ZeO9E8l5LH)x>O3sp%BL4#k!<g7huE)Bh8k75fCkqd+rYO$L5yBi%xLyjkmf)$o#!!#4LXoZ7-~x=-T}MHw9)#(d^-alKugmC~+FUtwwcJOUy}4GcD<b4Fz&<VxvMk{3O}&&JLlQl}O3=iQc>7S`BYT9GM-a1Ift*Q<|G(IS*<{O*`ea)qttQ(%KH=y<J>Gc$yLG{3KOMe!v|~jV048!TB{19xt$eTWZ4WDl-dqVEVi;u7e_*nyPf>(yCK49`$Q;eR;R@tL633;2V4IQiX(m<$*K4<q@x`X9T&}Qwko;@EM>p$cuC8&LNB$RxlNy<|Dx@GCG_1##i{*}4Pk0dGqR;5ueM#o2(hS74#D>{o>G-(CuzMU{4g#2vg65OmvZH6MKQx_Ap--k3SCB}E1r9?f7`5dvu*M4ZW)F3RGIS{8>Wk)Q<01-wguxE>hVcTIK?la;3gpZf!s!_NCYNsJYo@JUztVtis{Q_xu-dV&YVgS68*tzA#`;DELT;*5ldRTlQnG9Yk_E2JBT<EG;5rOg?5l6Ua}D9X{2YRk&4+{?Dw|pnblQ=q{L!)qxNvUttwPj&5@#CYAbn*+#u^t`Uc??5AT-h$<RibOWEJlqSnr(JMskO`lemuLl>eg&gD_WGlj1FBZy;CiybTbQ^v1Yvj600q*{78^cnGwl>L8KV-J@qqbBpOJo4edtnjN}8NOgDaloYa;k`bMcK9c5t>oBQ|IgQ>`@xi!WW>HVy&5m1bN%XDUwD+K!Dqx>t-DhojE6wk}&)%Z`_N8eGl~|!-jbmge(tYw<q9|M#$+OqK0w~-74)osA6yg7)({!wL|B4Hk4dqpPuzV0VO-RqoR79m~sm!sko_+r&xAl$Pz}P}1+i*p!EP;)pygZm`#IuWJ)TO5u{V*bM7vW!+J)qshuH!&N%6;#3yrtpBefX1DI&Bk?_6njEe*V=Ma7fuQoF1o78Hr1+Gxl(3bIMrUd{ZiBG)QY|zzay`g29qh3<NTeSWhnC>BP?h0`DcGl!7NHI&WB@4gw&MqC7xiPXGbpRx8I6w-Mx=N{fBw`?j6uGou{+G_5b74r)v;Sr`!j_i$bFi~!qDpjiuAylhI#;zG$t-r%aa3Ify|XRN4=J~jE);%)V=l|zgPtNVaiaihW^!@i4g?$Kde{GmF4{4}2G!;U(7TwkhrR(&wAMHcCgv|vUI>Q9iba&;CHa4`NtwEPX%9%{#603qAFO@8c7+NOjdG9KoW1)PR>N6KtFMvejGFY)2CZcMEB2yp(nk9>5=diB<rF5v(i1=n12PV`*Xj+hdh6-QM|n=%Vb$k#g2taS}c<G9PbbYMzKeF?I=T&Qe-uop^DM`M@r?}|hSy<-$@K1C{F8tt`8cK#YR#OJXAtN&U_eadZPgjYp#lE&BjTCW!58!MvG=){Pg*W08CJIG2Gb#hC3kF8MbkQkY?Q%7yzM%B{^*SRW7DAS5)t*;!K#@#UD0#XR<%{Z86o$0`XG6tjfu!1=cb71jc9k^~c#;hZK`Jl(li#mA{xvLO+zq=DS2kODug41X4^psLmC8AMfm^^P^7kw%UfU2)NVsnH~Q<}>AX1Z@um8c@(f^HVkmKDPUom?M&KPv_m^>w1u1jWaC+%C(>AvC^>PBJ4`_H%e-$m@W`jJloO(kLlu_lMd{cjdZ6c^3lo=`HJR2d&x>x=GxeYFT``Ev<NT$MXGIP)>Hq0CD<3_sMS5OFsX^#^*2siUOw>{UIe+n6WP#^t2X^HR#f8j5B3Tz+iBrGzOE=Xty#)|D#X~2Eja>sr?&ZWb*1Ipc|sG9CUU?C8c{DLxhQ<%rOZ%O)s6?f0b$M)(?qN&HcoDcBWdKb{fQr-3~Zp@cvaZRPOfmh2lk7GhKTpp=?WR{CBK0nR5wLbwn+iY(rz^mYNNEY3I&MZQ?e8@~?X`EO+LkH9%djoXnOw*lDZcs&s;l@r42YlF|lmoQN`C!NdzN-dp*R%M}faoA$<Fs$-aNcER2zO4Dq?RRrR?o3*r)H_DZ79B^<joXfz8CD!a3ycCfA1)EE@dt(z!B~4cH)W#t#l4Gw$+}g+U3g8~#&7fP*`m?+%BU5(G2i2+y+Tr3OS(mM*M;8s@enfr>a1m}C$J_w{y^yAe+Vuvxb3KX<K#E3*2wVUL|KA5g$5_9!VIPz;X;PMt_5*o!qsa7E!vxyw=crNbt=8^@pZ;+xyOxvT4N?BKIHQG$lM9Nezsv|`_CXM4C<P2mMfo|3szTHH!eB>aalvq;spX3TsGY%!?IRBRT9;o0fnQK}R_jjROGZZqII<YGULRU9BLWpq`(Z$uVOsePFZ%(BA^wJ=TVvLD0UWjAkh0W2=}vJiYPHBIO%sngG$l#6EpdVEf{{Rc_@8GU4o^nR3P+|UB|>2@X?4(3g|#5e8%!|HmZTdL$(j&0CSE|%|Du2^J$4o@%bn~gL?z}$^bZUfs{m-CI9d$7%n_FDCODJQE<wkVrzh}WR0@})``OfwMg6c9U69J5SG2bt_e3XU!;EbwXMSXeC_S6jFfanO#%=7b9M!FUyQ>8y#43o4>L*-~ZpPRq5k2=~&4ww1_2<{HA^`%%L5^Li!;Bv)<e#EE-S8>ks#VfjK=>7(kA%%DK`lt(#)?=3Kyd?(pmeYl`s8Me41fIAJ0XY}m$fp{fN;2hs*43zL!9~F4K#<3a{~JbsM_gh1yZjYP}Me(ekh_1Qp<hH32FjNY9Z|0M5YSD4Id>s$oyh&ikO6Q8)0kur$Sae$e{;dD~m98oKmj!Z#<FJBFnS&DQSUAxFVe)I@%->W<SJ`9OQa+l=-_#Q)=uYAq;@QvTGRLY#lO{z(Ac~jg@-va<2b~@<*}}55AS$!I=S^=loy{(fLQD*lw}uinZ*6AXf~N=V3lc?3O@#W+H!rD`(HwB01)tVvXwTJ-}4Z3z?>s;uz#6YOw+eFwM(h%~8_>#+f!w9HZ%Ko;)nd1!cz57-i)K8y_7srrcN`lPH#=z5NNY;SYL81}UJ%zv$aQY;jeP;a_?Nomp(uJRObqi4$!v$zcp{<v0(Ds|%mr&+@A70}1K<!c#FbkX$;@TX7SMaz0wj&cIkaOS)_&Cwf@ne|;u9<YhX(&*SOCW@@&=lIwLLn`HkDH4C%jYP=vNs>%;fRFN1>@r@Q%jO0Wl1UsOY^;O8CDMATcH`GS#P|i*4Ka+EryO%$SM8pt;{T{%#yh}E~FqTEXLxI5Jz0L~X!y8!QCumOgW9%7ZLdGi*u_-K0-=GNeF?qZ=OZO0770G@6mOtqL0bBtDg=MxcPqNqs9Q%&wG1?6c6+@GNUU&6mZbmEzxL|pap?0o%J84DRE9%X$dmk%x48m#c^0xdu#JM>X!`Ezgl9Xu)9)4R?`!v9oyo{6IWp?1P&b!2P7B`S@)ELNfT^3DcfyAOHu5`#wKtx1o?nfjEsZ?|q@D)|V98YnA%@05fhEX~buItB>{Guc&LBy1w;&CWlPmPv@;9{FqhYsH#w->Ouz!bpC)nTtgu2p8k<shTsvmKxec^w0sN_!uU9vbfwt4xvLY%0cFV6;ZyQvFlW=`2h&J?11X(%h*dZKN)~8OyrQ%O0zO!uQ-N<5fR~GAj;yOFiT(eiS|9JdSVEGSn4x_m#2EF^JOhoXAcA80$*_la-$ym(bIxS&kP=;&xiN+-sb&j?IR*#w(4rcJigKj+c=rY6P>%gv&v>6fQJQ1};H!y_?hYZ@Y3hP!Dv939uqbOA_$D^2+VnH?EP+W?>OX6sD8IY+gl@<oTC=>_%K3-mJCfHzCOQm?jBq!`y2SJ|x?~(70uy#q*`?tnxg)qQwT|3Ia?`0#64=Ahph=^XHp&Rh0^rFm-hMYwdx;6+8BQ-#UX72g8^$Jk#tk64%a%@3U7(@1?*dg>)PS3wwUWiEtv*zz2W7+Nft13QCjJjNA>J`<OKtHMVy`n7QIB@^b9Cmg&ZXvs{1drvyzK8#8@qoZ#Tq2jn)Q=y}L=&}m9VmSr!?nyi;r3_hJF=fP1^*a`Lp%>)#RQ*DHA)Kh_)?ARO3kq&ooiXUrijR1+;jQU?Qgp=M+o0_oOg9}$48Iwo6qzi~$z?iQyK&ts;$pC=wvLBPMwOFE(^#21K?0RBBfmUD{oh}sD!}natB;j*pT?|aY95juUqa@PaLYNh2=1~Q2oc1KN!Cp)_#04);R7gf|a7vxHCU7F<W@_bH1}<lsff)&2!)HOZqfih|JRehXCr|Dqd_aW>#4l=vMhNwuRvIN8eJ8CUSxG2bl=|J*iYXA<$PW%1a&X_D4@wlO6Xi6cSZl-TTQ&L0*m9m-tnjg#aogp~CnNk-D>s!UcFj%*aH?Obe$F`)1LL(9AW+d<2xM=&ozoeO;~A@A>CB~9W~hzMBa3*+Nf{aT14@Qqapijxev<t4(*aiGx1#79=;!QA@Uw3&L&|4rJKdlK!a?OZG#JOkhEz+)Z}Dkm2L+1V1fM(2^G|f^aBNLpE!ssU-qv=e68n_)gH5iYuHCLZ?lol-Tg<0Tq`%kTmul^SNFfKklahdg37dput}7^~D*kGzORs0rJ|@%TFy7}0R*Pqc$80ek#i6N+Bb}HgU^+BLrZea|Nv;IBjiW(Vo=y<dRe#Cc=B-epXBe*kwu*Tu?~G!&E9R_N#b%=R;P4Eg9w>{IU)MiU9JlsPKv9UN9VPpynVXCeTxc*Q`j@LiEW-WKMRoHrkkd3f7grvixaI<X5nN_V|Bf)aIucJ&NqeYMelXh2AZ+(#5iAxo{pwH&*Yw34OI&CNFyGEYf6>rm;Ffc<@Yev=Luj44?JkZe!=Tyu>nCRj-X^MEAjrCS1WhsHNY*mO97q{BXvlnWcx-9J7b7qNV^z3m(S8dx0(`SXsE*ZkdrM$Ssiyr&3}zt*<iLtv`6<>W;4Z!Ofs|<Osz8|U@{uW_<X(k`B;@1X75PX{{YUwHV7rY+?G2GKbvHWJBD<|iV{Q066i}8btwkbbOb}X3VB(kvawivMMO)?g)>iKaUb)uziX!Re><r+_<VwyRTq=`#HR0&7v(?zOL<i6#bvCdALQ!Bk3@1O!8S8`8SM7)y@Gx-{>lHklDfL27i16@zkbxde$r4t0T^OywP1A~lUF?Rc>p>P(lx2@Tt@1j}{3IrAK69;QPbV>Ns{Blwgt@1LbZ@~gnhJGrQqe*b`>&ycl|B1sIG3Sya*53~pLJr#&wzBJ-#OKW1qhyQS@jFwE5%pmw_UiOp(B<U+E{h3@KDCJqU1Ip+=l?wcy<U(5)qORvc3HjFsPE_v2IN&Q19fAvoo5HGny<*Q4am^DHN(?i*LD2p_riOQ9n9di!ii~=gZHC{k<&;gVvz)hgyZHVpaqp!Q(-=VOS)mM^VnqT6kDzxlMmYt(Pn#arZ;gls!Rb62iwes#-^(ve-{~R(<pI8Eq(J&@xSZDkQ}~_;X*jsFg2MNA^mh98t2K%njC;e>yWQib23({Zv*xpVt)ovR+%nP}a373EXxg7=eKt^+i3TE;GOqC5Tr2ZD#HJmhC3B@=C)WAXeHgA&R=7Nt7I5UVx>biV8VnTp^pNLT11j)bOXnAsYk1ps#RNtH2uwa5|vmd(L$$gxBtKI&0eFMPM(Yd|7NFC&(Gczou~&?O(7bu(_^-Co^{Q6y7BHV*Mt3`%Td9b0X4PwHYUth<`;;R>~16tSNKwJI<Tw3NQMjiYB0iL^Mc?c&p!T*x$N+j8)%nr{NF<lc9YyEXW5cN(W9`wjZ+qo563dyPv0G#xHKDsj=JnTI4o7u@djA={hSvPW_~0`7gudTqV+%FG<#)osCWVP6ntQVZEibISp-*<^UO!k;d253^VDJxoA9l6=W)?)dlICP%CV7rp!edKz1(BG}}-AYXGig|9_nZQ`VS#5|my?TmJYb^L@Ah9)FD>`rDzKW*pZ_7`YRty5V;WPDU#$un!e3wBxmAg=8ksTXc6+6&UQrlJSi2<8Vmn$c=|m2RFz_`@BH6xe`nV<m^a-ypFnkZY^if7~Hi<M~3&Z1%U1JP?y>rlOXWW<cIV&T8OFW&^J3etOO*I)-*in1_pN^KMcS%v9oX<Cq7|uOHxzV-B$~>dm)7kFs{S1u{}&|3Jy1A(L&XEVmuy$h`P$-WCJY?#V=I+N@d1GXiO+m;0i-`1?RtP|JvDBo51UzW$s+mz|wcd5T%r#CM9fZD0U-#CavWu&PGZG5-9w2>yMAl-YuVSU&_A;-8gC7>)UriQb)nk?@geVpdcFMxV(pOt}qMWU&l7=xBbqFVFW9UB!;qFHZh9LyW$wM5iboJ(4`rc1yfG>Iwni8i^pJ_?tGR!QBZ?_6V+a4f{%h3{ApB50bqTwg7pPiML5}8Q8;R3Ck(R-<zr;6rPmIBkIQ5SszXzOqyi^t1ZvaO`>$W{319$422RIF?_2-#<+lCNah>hK5u@BR?>JUqUS+!PCqNztJ1hX<m!pe^fCb7!5}TH||E%pqh=tujxj1c8w-gv4s9bM8xDML_7>xAEPr>^-z1q620hZ^c%pioC!EcTqcD~s{Q-BxYH?F$nK~L;y<;$_AO9~#_a9AKq&6<`86w)5!F)-sLUew<bHD+lGfcJOpIiWjsFL%N7o?4ku#DHSZLaML@my`W#Weo({7kd$7geuKRjj7!M6acTJQ`W@X5GIcPu)@sCLk6DEE=uKp&=(xQB^kQU<U2e_<Ih1Gq!;uTg;I+~=j*<RAxQYqy=W&FhF~}G(FZKzcy-z;fa3)oa8-cU>q9t*7smx(sYd{Gm^0P=&|&^=Xm3D(U~s!W%^dLaCs$?msubDi!=o0>{>@=pU08RX#mB1(&`_l+>h$k=FYqo+>JyOBNsCZ2t|7KSANn>Qb{mvkS63-e6}eso)g`${E<Re!Yf9EGLi40DluH>q*qkZ4x+Gs~sj2y)!}2&qcy-w2D#4@{VAEPQD6sEikQbw7Bvz{}ND)u>@<pTwykw5*v9K3aU}V7V?H4i6_&@Ryk?3*Pr2Uy1gChYp9s==T$^dc9+7;4l&2WeOjFOI=@>RccUyPHHq+esrC=9z*?NfmitJa>do{EAfLl)2+Z4qdA2WuPLyOY6w$^`Y3F^nx=qv7>9429rpZg4<~y_{_Xig0B|OQ065bHMBH3cMEZR(yk@Aq6uzM}>73;fQ0tM*aV)yW8*o?|9$$H3hwRi&QI~x?%nA1Lf-=Nu-oAiB!4St;f*5@p8NzodvH{Wdu(IUj!nfQU-%(q)o~nz;KC4%us@cona`@kTIZ;7YNkqV4V!(zz7V6=Y^i0JF=t6ER)`}IM8{?5BsEBIbMG1%b1P6$4&J@O==|3l0-=oe}5lVVt-1VPKpQ!VyEv*LHcMdRXDZR>xLI9EYB-M4NJb6^SG+#rsuWWON!_J%EnV?06gw=&Trj%#q>9i^XB`@H!#7z<i6W;ZaMsOUPLM@F$eB0O_#@*>+0rSf`SgioMP<X-HW~JT!sWjNbp(X`_}Wk{(Aku!wxcL1T{3kb7jT4{LH!M_wLMpW=z(TODRq6F-etA<bU#d(&jcHV!+4Fcw;lhncHQ&ARg$Dft8SPJ1~clZA-;aw-US58qJI3zsuUm%t=wx_GWo3Lo$A)jQ#dbefe|M`Z{TjY(-@-UgV$AZdZ|4>hb@rdaLC#FxO!S9<mp>d(n(TB*pRre{>uV&+dI9?mg0CtK8-~_GlS(YL-WGjyTyNHJz8uq)AK@H%;1?jZ&Z(cY7>-vUI`pqMuIgr>Se9tv(ui1s&WcElj``vNPaBiG2!vRyyl(KYqIwz2QqM)Es5CQkT_dQ<*=bO)tG19{tg_ynH*od9#|QyNs`W7Aq7`kpKcIPM8o0IRK=956(v80g_^cNCCN(;;}m<)lgqOm9>Y>d|32G3P)c@bE^f}3u@rdfeJxje!;z<u2$|l&U@~==g>A2RrtS?LSK!%HFDM{l$k^73+8lQwYKdyYt*u2$@)&7Z)AoW<R^ND<P$$^g})aA8Z;*M!1e33Fq4?cOpu@lhJWRp?pDiY@<m=;yJ?cF)sW#kI939~<^~yau5aa99H~XggOHhLS>|0v+nj5MdcO5FIs>}3`suScuW320+QxPu0Y>qCtOV6H*Y8|o&cECE<-5#TXQUSH@A+=!uqCy~9_K1apCz-4S$@50t7ktDF=K-nh^X40fZgmWNpHw&1!sNlR#`eV*Br!2D@%r2usv0nYOA!B){<oww9UlO3fa}W()@N82nt*XryS78?^koH@3eJo|4S+<1LVqb?`mIe^f7z*=Iqkr=}25ZTaVZ8@7?MdS|6)ECC^kurw@mi!b3C$h-j{hHOo#o5_vEe`N-p$y+<Mn1VIo4O{Q()p!sr`M2rRVgkLG-q45j>QH^5&t<23}cM~HhJ=Jkg=Mxz{{8F;qbrerjDRn|gDZg@dqEbLq$3xB!hK>}p!v@3y5F*?_(lS&4A$=oxvyc-Rj}jc-Gv^zHQb-TGL5CXhPR}#CP1161r{`%4?SNw#ev$<Vx=M<nmV;sn1UpcvoZbxzNpNqhC5nKFDXO~dQRyRNxKKI);qSgf+qnY-L=h%TF+}CJP^Ya>ntav=3SwYmDrIL*<r-FJ)!Q<%FdO@7*LZ{Z-mJ!qnaOcaF$1E9Ec29<ozkIkqlRyX*0GP_I$?^luCiEm1I4vtw5Y`D0>y&SuN_$VU1F;rQ+xGX>5c6=Z|1I!GSl8J|HpgS&RJfyv#UQjj6bf&#r3<~eH4F~rWO#jm9E~je?Mow;`g{Z@iunkTcp=&@1)(-)^fhquN!;xayXn??fvW%n)&IOC7sRO)tegwd(nXhE<2Yc7H>YD_%|C3$9qgcVfb<BS37O3-PHHx%P0M6t>vfpm(p|EEjH&YHLaKP)3>_XvhLcbOIH_5lk&R^mA9LFg?eZ*IdiJNuSefbuk)rjO4K7eoJYfc-aEg$;N>SLZeE@)v$p6?v&r~+oO>3Nc@MAZ>K@J)u-=W$So_tbw%SYdt&Fo|mblb*iQHfy7u|it!!uUvF4JlLHy+1+RQ<1E(H(Na01?g#FL4tZ-*B|nG<$@jIgzpC>oxBUwe-$g_itFJP=IzD34^I}2UfWc^N)L$X(3T3G%`_K(x=2pwlWzp3_}V((6&tyq)82va=RFfJmn?2X`8T3BDtw<6Z~mGw_x8EKk*}tFf96b6NK}w&dYX@G|#%n&?xLY#(0x5&%dm2dAV?4dD=~Z?V?@&I|;%;-zA4saiQLH6&gtNdw0iGe#NJS!VT@icUg+c-S@1A29Cg<@y4mN(_CK`xEC5Y!i4#yuwUg{uH^xDhehL*l24Mxa~$W&wd}Ul$Z_eo?4$$>FL*whw2r$v{@+?_2J_Wf{<m7^+hy6DpSJTut3UR*tLi>l=0ND*|6pyqo+V-5S=0P575hVxlwwaZX4vIPwwy?kxVNZT+|yP}dO49Uumwe$%%AVz7FC=E5`E6DW1Bo6NehuA38V7Fp<RBfzA+~d?bz5LO@k|qbB@KveLCB6;zfFNl&?^Qyx?m|WpKwmw%}?tY3-eIbwN4mVna{nJ?o)I>u4F73O(*9f6mjf9=b^G8)=&*nqXVhFk%K@552LP-&9RV%-UW4GJjw?U3(KdeU25+!M!$2Fw$6}Lg0gaSB{v-CkO&{Qixt8x>cmW{M3AJzD~Ozi7q;(vd~JJAS+R+RMW%Grju0KoAk;?GS;KDn_pKyZT&iNhb^6z^S>(=EDK3Mm?V*O@L`2X%3L@pO{u58tdQ%c6N0uG$3-MDQ5s4Np}MKv&iC%Jji5jw@}ZUXG*P_s-5al+iWT#t!X?N@CP@3n1i3gr8fO&eh(~^p&WZrg03w1NwqvtKD^yL)Qey@Q8W^zwjZAb7f*wrRK!XRc5;#y`ApiqnLNFtn7yvU?_6Q0U9*f7bVs<<MJUgnVgIQr53vX6!>`>}byJ((r6PGOs#{>!xJb!aeWJIto&s;Z1Nea%!Q*cPO3zbD~@J=bW=wj@sNU~HX0Tjxy&n#S;l_}140dDOR+MGZ^azKf_U939(KR<<upJzA441dO!dfrp4t*usTr(LBP<ENqU13Sjr|GSrIC#$KO82f97A%bWDd%+MXU<a9f3R7zJ(kAn(HTpTP@!)ueKUPTctw-h{+-AC{;INgoZm5%F7V5dAkKMH8#g;>In%}D}he~B!p;9Rc5lf(#IDMxs$8pT8%FFTYtoF)Rwq?$(UuGPhTBFgLtMQ;RpCws}EcBBQ`;>g6I;QEtm^>4-K|5rAVOS!>lk#{l>{c-(63r4;Dm9io;pZbt1IhapQ#+MKomLX5ly>TbsZvWNb1X;GVGqrDO?SJG?D^|&swQtXo7A^4hi;W`zFWyaBEA?mW_*M0l-?&MA1+0eYLZA8Fl5j$mc`QYY*KopS1x3rYFzcOTH4;*<*F0RP*6G>fJp-SHwwehBDoVVVR%6WC?Gk(4J!HQ0~V{*@@L5`%lzdlm<)wmg(|(WY{l!`rqTVSrM&jXGRl1-hao~6St5NW9CEOrqXtR?0tsNuPqtlzHYR#f=BG|ieJk1LN_9-x2?VjN+B<~uar}II96=D=Fu_z*_MD?snLd{#KY6%MzOqAbgP{C~o{2jJ<b^`{C*_{PDrS;nxJg{2G~2KH!<|SvFWcv-T}qzqZ^OTKd>fyCugug*>5y2VQg~M<8zvcp*<5G}cQ{ElG!!sYqXZH%XrV?A9mLS#haxgCB6EUOQVNOt)$)W=%lg?Lr{m}%+)wS4r=+;bNgdw_Be$b=XuC*Jg&3%`PfSisq-cIB2~TaA;`zdq4hj`I?UU%(sWVBulDN!jD>QLBb?D9dvQsF)c})zX8}w17TzWcYC&XpSQB<~yYbnu2@s!9B2+dFy@Y*W7qXL>FD_Mpr%`hBKOkBiX-rg(EPVM#RF3DsNOn^D1;Lgw#<Dt&ou`|BdqjzphsF6NW%8Mpiu*y-c8daaGa8V<Tm%J^Q&duR`P`gQ1*sXwNUu$1Jog~pV{`Pj-($;09cH;R7ts>9voV3`is9`B?Ew;OH-jppaKesxoCek)cx4<iV0k;!f_ZDAt)yA}Hll0QnE${7aKRb)Zp-SKa8ZWZ57wJtE#(QeD4o<@)ixZtF8wIo)Lmv5ZDZ7;|=az@*yN9JZCPJQ+5{r~K`>iLH2;8mL7VDKDU>?+2uh#c=*LEk?a(A|>$78EAZ~yPTr4DENZoS)KZYyoLk|=2$N=x36q#HUP<2&^~M_+pubE-=M#bn}f6-G+cW|1QYO6P8rKe_j2w~xK9(2era8Jlxn*`DQcwR6jwi=X2$K7BXjyyl!ga0Z7oYrSEz^Z&#y?`-*{9oONfG=Q91K&0ozwYSJ^rEja#6qP=<VFb~Np82X=F?{6tceqyX0&W?*!5{B(Icsh*DO|M3F15gl5(6|7g$Yi~JZhKg{jcM#+}O!pKUaK*5*TC3@y+(JG)ekSy=<|Vhlg97tt8lnLsI8^#+H-st&{>r5zZ!~FoAJIG$#<qvvxUWC;8l2jwE}2dFj9PK7V&+T(hos+IlH*8Q-5Z3tC8K65`n@5sR`|EY{!0ELK<lW(z81ZmWZyeIyl<zUv8|To}r!`%^ugQd$^V<bOtcPN_BFYegcO`MgxV!QLq;jC#I9cg6rARl=CN=+gGi{5qD+y<M7~@4*Vg!DBLcN7F!b+$ERsNu|DfNuSclOP%dFf>%@uu^q3@hKU>p=-|Md2+)BsNp)lc%sD`Y89);i$dtqeD@5{mq$%sTm>$zNdP(av*WGc)7>P<P1j^LvjYe6AXS7{tT#{zUm}y?TV4Ym(pasjcA@dlSr?$(b;mLs1HYju!E|vozOQAMr44U}a`<s|$x}+-vOYy2ZCArbFkEvqr?Ru%)<zB(m8#Vn*N<G@$m%dU*+qkm1t{wCrBTr0H+QrUoo2JfJ7j}c*>OM7>$z;J|uCx{AzF~4vC=cdyF&opePn)#zal^rljaCc{Eo={kDbKR`!7jQ-qZHCe_0#OM-i!0Rn#=y;_67-)O}l6#uC6?{6o;(t<G07pwJE+xiaEB4#Tv~}o=P5%tEOvzE2UM(<XH+T^BPJ4sf0Y6)SP6a^f3_B_Qs~^l0upvaNIl8A~^^ubwm#p3}68un2iAXXK%5JV5Ej&Uc#xxN?45aJT3%+CJl@jVuKx|Z17Vu(HDYxo3<-(Q6mL{3S!8S2jI@&L`L}0z??=1SqRiYjrPk#BL|ad#^_NBrIb|T=%{fdV+xBabd6jt60GB8+5j;oaGSu=2-2|w1b52xO-GT78{_CCN3QbtXi_JnXP78{9?xhrNjw;Av^VIgk^3YGg+@fBlxd`?S6`gLdkkSV^F%UNL}r>yV>3E;yq{GF5<)1ISeG?(9n!YC;8kaXAoo|(`V-fm8?4;b{6=p^@W>iwBX73+sr-nZx;9T0_UY{M2#5XUqF?{3<D!sQ>V&f+K^B)Nl$nUaT-LhobBsos%S0S;*$wi6@!TaN2!On<0hDgvoRCb(NVXlMe4<xtCILn#M7^8x7k7V$uwsE}Hi<|^gF@tb{C70-LA_1wsK#FFp~;%hXl%VZg5q_<3O2wP;RYIFU?GGPv}=WtoRrQ=;Kaj7IWM7y7pZM`F(i&v=ptY9bhP_zqBaDgg&|RtrcX6W`tegHKMoQ@2_nbO(veyWxjQyp^R{g!IQpTBJhuupj1_+N%5GMuQbBF2sJuEmKX2xX<usLsSuD4-tQ@nrxL+N`UvMvKKtW*`O;@*FeW@CiJnnzpzB)<e+O^c2<~mir*v0aOMAAvV-#jA-4KU|ioLX?bpUD*mS7!#Jf+I2w9LQ{?xpFI)|1u;)2kAH46WC2j(VFa@4|&F^%s=7|E%+mTL~6O!iPmj(+E}MtJA2Zc)Ho2*X9KaWx4NBl^3}<AxTUtem09-HKQ>v{kIM06-d3zpX3lbG*weYLMsJP&LZL*+JT!>FQX5V;D&?N~mismn$^3S>+UogcADGZ_stL-&6^;+Zg-&62KmKXvR5;E+0kWy6bT|4fqX8g*0Fyuf7#fgBMDmbKB9i6d2Q&i<(T5PEqzEOFiD-_(Fw!8Si~<8AFat2a004R%Z%=9bxIUU>pmgbV9Mj@pc-S&gi;TA-IS;wAKJ;9evsXytL*wK>e*rOdU!GKa)4Qdt2SxOyV5Ox+dz>W=L51Wa#^E2sgY#K<FAx)NP<?kHAZx^<MFKmoecvFG(x<gR4KM99m}fw@G(vmgn48`5-{>U8?nnxfS1V3Z3ngc;BijiDjti~1s3DmyoLhX$RzRmLKO7;_A#veIHnamAsM{SAy@rzsWpn@9`!TN$ULc9-WZq)P{3cWAJEh53zd4Da)ShPcF#MMmH`cX)@;KXFg`Y^mpNu>(@c!<p27^o`k68k<n&e?s7*SS~<L%X3f*V4l@K3(v{e*ViAP9NOM;vbrTK26%V>87qT3ae(7~5xoXvwk=?vq9YPm9aq^HQ?=QLyD3DT4DuEz}eunm`_+4GJKD43{+gITH9_A1hw8=GC3!V8J8c%GZf^^F9S@(?%k||JU&`hJUuB(k}5$@0pA}AV%(hU@SI)WkYowTNU`Ka|b8($PH#<0JFXsW0%FZtbk(l-5igQHAt){(&Z|ix1grYSEG<^0pJg^!4qT!6dR9ue9P_jBlohJUp8v@U;c4Uq8%G(E2bo-6&`$?63V=p=k+o3_k;3G9SKdv^Eg(MB;1M=rjYneMq@OEsAfMVBIa?4hq=W*X)lkDxV$Xg4_G!#b_Qn8B`p9h2$O?c{%6ejE!c9PvN<G$A)3i)@>$hqn#<r~TOv{DBe9B@NmA(=*C)Fadot2P^FbVHwZH+up@m(1m0Y;%VIav?lo!c27egC7dwVSokYRrO#*e$ajuqur+`8|Td-$LY>y7rgKWymCrm0riUSF)M%E$eg5S{snl93l5uq*(yN#O4>5pQ{C3u!9M9!bA;Bisw2T7FP?H-`3P(fIgw=2H}Zs+;W6mt=2k$SDH6I#$1FNw+lWHB^uZV7_YI(>hNWW%!aeq=_;b)?C$g=hFT-v??vw`F}i5JOgcA`eK(UQ4qVECdH|ZC|yJC8#i*CzwtgCm34PD_$lhwf&?aag)o@lBK|9KPl0+rrr+A#?+4B}qD=dj5dvkQ-V((94VW?;L?``3BXr$(#l}NRLx;hmm691Oom}JQ?X<iO?1l~?F2@NegN7{WgbfB}8#&{%p&u?FyXd@7uSAO+fiV~>I8riWNmsXpP#o*+ct24bmcxMaN$R(IR>YbYK(YWPgU)HS97M)Sv$FmQry=~GM&S()24VW&uqzTwS+&A+Z$=Llu|Y^2fjx2|DJBjq-~dzN-&3Frd0B(XkZ<L&3^`1s3-#|Y3roit^69qN!y=>vghLyETx2fh*JYX-iis~%olpP9XdT%UMyCEuuc{9ieV0|XNY_Q0OC{Y0_kv;Zk%*JcE0lB4g4&7^N3r8Z0pJjXWH3hcyZylAf5^MLFmO&hPgO@h)QUxV<&P}9@gYQh*Furs7T%v`ee)od#QEYWdbgbt1sUKbeyfUtHY^MQIY11^{Xy<O11hzu7xnzze_f4?hO;?9xa(Mh6~6Ofu=c$X_SC%aJ26!>Zva(voUXb)?CQhTPlwA9yVDBPSMAxNMtdn|g9;FJLQFbndM#J3_d?_9HOak=W~Nb8v4l>%{7D`VHACKK)Ebd<G{Svtb1bs4HEoaDEiw(unXy*#neRqroZeVcO}Lvl2!mY5S3jlzx;Ew>$roAiFtJ>(<&zwhu#><9DU(3}%Tb*SYosf*>~Oi{*r_Agp&z_FF#~1(((a^5k1tmIKuov+!ec-k^?hdkwhES^^?bWuv5+Y^tXO1%Z)$~psVZt80mu5pnlKmjt~y?aVE1y-VzKdr1#<mz@7i=LT&s)RJ~0k_Mjd}4J{W|3NXrO}F$P%P8+h_6QNu?-I~rYuj_GwiSu-|(n^x_@gX0IahnKzFc694(yrr|tHs`dg0aXVQ1|W_;6Y3oEE(L3ZLc^9(^b=fqrHd~}-f*8CN0yeh{9n6H)k}C6edZrlAlI!IEq8_-xTJ|PFu~t#kA1G&&x@x9>YBaTq91(DSio*f-sYm8ks%m`gwJRb{JYzp7)ECs%``gaE!NlOCi=&)<|O_8`UDo*j2b{Sh$+VBdb}3XaOzr*R3+6KY<IL089k4jLu|(&atF)()|VMgW|9?iCm~0-jf-?BdfR-v00q4!q8q?cg%*#5S&SR5horC08?3kR7`vd~`+MvM`g<5R1wSO9@x_X`%ksw!ma45w6~=08uGQu8fB%EEts%@<>sT1(x_y>B0KdP(I4})O(D0Q<AV6FjSLIexeLn0h?dv9|&tV>pxtNzNS;C84N4*DXaZepp`5k~!v@+-bW<@_GAp#ZQ%m-l?_FC5c!!?Q80y~M!L2N9(m)#H5aZki*<vw2BMU5{SmxO=0cvGVwjMy*k{oQud{tkTU@$!l5TW$5+CUZKg+l9>F#k0dIffrnXK?yHN>Tlo@P@JhX0VLCd5^6ehJ5_XxzZ0c>pnrwjQQ?~1S2c3R6+(U|Fht|yO+jG2>5(`B`+wqC;zDMW=1H6~gKs>I$dzT>`Y)qagYBLyNxwYCNofdsD7T+;v#D4qu~;@)EGEfgNK|D;jmMpr2bB{iMgM&*K(&7=BQQU6ry7zHq4same#NfTY+nF@HIOgxz*Z^gEgBBylo{?=>E^{dJkjxq6i(8h<NsAOPJz!a1Q!$0RBAcF3xrXdb374rA5htxIC7>qX`OonhiFT5o5>jcZ<BypbCQ2)^?ng6Kldr(hgOb!s&fZ2I7GQ!jcI-`8L$(-N%pGQ!&%Dn<yQBH!!nXv+hsn%yG5+enHWW&!=eI-)@>fIuib`h&=MI*+zw)iGra4;f-wguCYQ(Fr$GLs%w7UrU|#O}zbJgHj2-KAR_clphFJ9rFzDLh4o6CCe8y^-^o++35Ar50$f>GU_Kd`!sYk?NY;RnFSp{en^YMUui6GZ*l-vR)K064vy^4aW)6=!7R)1bI!6a%_zSSqdK}^`&JOUD`ART>a^}n)eo=2C-;m%*c&*S<=n-&uos-E85=`w=<etL0GsY?lTAU7C3S&?y_4--FfPmDas#HO=QO#JWX>&w?slm|}VwCZvCZ4P{R*s<;+F4r?*gvLep!_|3rPqtVIhB}5YM8b5>?<wNNzLc}LH=*OZ&`N#f`@75!;cybkZZDc+jCP{pWM<_F2v_y}Bn-2U@zl)cYHMk~pX%BwS31$-h3XV5p#|=rW8w5V4MASl@x%?$6=n_w#!B2nq_+e!TIwx8VC_SV?(7q_EZcyT+llfxl#b58m@}SE4>b0IADN^>mE+|zO4hrkWP<s2lWqrbm~a=*hM;vA9qbV9sYZ;D*yl{KDz(3S2pkU0HuWctH+@yK;-Zne<sV=cI+Cc&@FFtKtS(#ywHs(0RyU|t8~Ynq?LS>&(5g=XaMl3aLa>||4Hc&;obYVi6xU%+2<7NaxYNsaa^vBU-blu2HJua3Ey0yX!|^_7JBPGH*=oHY*K6Lmf0|)k&WIwhTpf*39?+;O)y2TZ#YY(Q9}2ueHlqXTL`Lw+DN}t(fs<?shi6v>iZS{I`?IZBkC%=jdc2MK3!(!wG>ba&ig~yk1)nrrdwS7B>;!ilAY<olT3<O>j)VIZ)T)mQcmUcUr_XJb2oo-FDRSyf-n7?y^H;2^-#d_X)F9ivWp6WlL~1%D&+XONm<)B)DLehlfULm{{8C!YXGz!{voqEx*4eNpFUd)1vi92{FG+#1;{qO6LAE1mb_OPL3$`qj2=8GfU6E`7t)Ber*0qV9*v)VyaIFfs8l(<OS2U3AOBuy=HhKbQvglrrrAJ5ACd}MuB61KO;6^sh-H$O!qCW&dL~S!yj*Xj>9Gh9dn8p#HAFvw;xEw^Wf%ou}aNGa6le2~TNH=JWTiHOllg-y<H?3`>km~v@f|v?b0-=Ie_`}pujrgRUo=@bU0Tn;KQJ2;!4W+|xB__@gS&^*&gUAP*gV`3U%yacXP{E`b=AXn>53TV4#IHmS6*0H)XzOe7W8Xx^6q-Ak&iSS!yQi|bO{)7*y~IX5tCP;M%Fp15onBIjT)>X!VnAsi5h&fd94+leZ)1*547~xROLM%zTP=I#tL8+2x?}TraKq@mbnWe(n66_|N4c8jN4=$^UQ(1%`zK1B-d;OX4hipl1yATzxKY|wb9?_2|4@d5t?NNqobSx?_cmo6^&C0ohou#!O&X28cBmh0shxhQ<Y+<aRbys*kYBz_m1p)P`OBDZciu6VDF|XM1Aoh4GUx4QrmjP@`6ndRn=EZ@e!!)}0v)1$eBR7);-!b|rP{)>lX@lEfVZ|C#6XCScS+UfP)hQnN!#c@C@09Jd)dT8#m(H7MC7<i3sRoNM+wM}(1}Wc{J69~PJM6>@5LWOZ8}-u?j$0y)I1&A-1`U*JB31qHNrZkG2Nz=Gu$gVHOnh`q>4kwsLLihM5p=fgaa0If_Tuugkr`Q%UPn!wW<%+GwWCy6;KlLhK^?SZCW4aj<Vu9e%*cCB{#o(MD`SWF1g}qi&#1y$;Adsz%Cc0D*=2t7wH-|_n}96?}}-$?@=4o9wSBNhj|phM$N;7@Bga@KCCnJ7JHW;z#5$QOEAg++PwqXCpwuOI)PUdL~<tOJT<Le*GbbaL6zMK*J<~kiZ+0G+Epl%u*fa^c0zNgy3TZY3NBVjHa@RAj!g}V6x(N}>(<=k1!k0(R?MHeSDTnYb2N{UqV7sr02h)d`p1Cl1h{qeBQpCO%o@pU=xFwSH{-VH;h=zZa-!pKGP_bB-*&tl^3DAmpJe*uojo+M6DsM&!g&hrM_26tJf@Q7TxftQ3UC!oDdboMi+Aj=2OmCzZ6W<+PvMM5;Ck#-E3zh<D>4{nU<O-TAJ?(nq#w2Kq?}$F9DG*U#m4j<?CXg|Ojm$$BAC0^LbVJgQ^JKTgFn{8%S`I+q6*IbOgz-lKdiqGf3@34-&+e^>&0tFqc4Zr{!}y0B>MHME~Wf}{OQnjwj*6BXHt+fm^JF4vAy<3y1J|YTB~oJSP5uzJFt==8yfD)=};H`L=BmcP)Oe406@v26uA}>y3JQWr~r<siUU1`UmCS0)e~7qK`4+nzRKxEJJI8}1_zjbsSqGfrrI?1WVuqp#2b6VF@4*F0Zk-Xb}kSH2gn<^!|Z7wJe-&*MJPcSNmznmq9uBFu}DNoCLJG1s{<D!+Dz$7K;A=X1zH^BuC;bB{Z=>C?Je>;+=(j2=}Ucl;+F~kWe@?<gube(43FRH=4`o94HlJ25UEgg9QCk5i3ZSyHk%$~`O0lvtyHw<^Q<i<E9WcV%0<N922klvb}w?UM&_ec^`F4qVQlt{INpRq^UF-kcxAEEh!A`0LC?dQR>x%kW4Hbc5kPTZc<HY9PFD0&Gapu7n^Gs4WRgi!-<uxMn<Pl_-0w_D^5^D>v|{0C5gwwAp2Qw<t^6UU$~a=zKJuUPPR2_=*-mJ9Fu}UdekfnhAWz0tOM?3)J@(7jDzA|pNSCmUOge2>@4k%iz}UqYviNUMXc@w`_;w{v7tX>a_(X(ZeDoF`n9tQku|G+eShV|@oW@niZ&9juO{4x>V6(`!?Kqt6E&i1lCZgLcF>lCRIK$i1XrrZ7{c>0#0M86ExKPNFR?G$5=!@*nx)7y*{r07)LM#R8N+CNnl0fq+(s+PafNb74DF@&-!Fk+oQL_9p%oWOTsqTN6%q{Il+T34XsxV%6R-%-{((O;6r2?|d?z0(8)j*dCKWK~=IetgrYgoy0z>0mZFM|Dix1CWIj6VFPpc5WFD?%(nk}SD|&9W@~8m71BvN=3ywL?EMUBY+w9XDVHO8$~~H#0t5uAEfM)y(OOyWCLsUUHBp>_+O2dgVtNs_xMM(;Ns1w?w7(nHu%gc16v?&cLFNS#768rxO$}X_{8beMik-2U75}EX1~Fo&~)l9?n7hQS$ocK_4_b=n}-&VmWD_h&<wYkx4&c7I3YkgHm^7!n9Qmf~{TdGf{g_uuDh*o=}VVq|95}ndZ~Siq@~5-SnP7h-^T$k5>MPf&4*-43*#fbdO=doPn?C&3f8AiMtCE5T4uqoCE#Ec^!!c_g#><eXW9ehbjP?(cCFZPN#8X(=!<Zw(TMzM_P%0_X*+7-0%B&Z<O?dSw3f<vD)A0XutLoRc9-KG9X3p4I>q^lpEuQH#mMMy{^-Rn?i7wlO^^8&6g4RL{w;fF)?oynRevn=jl^9(-P$~<B17e=`pThH{*3LOMw@5fv)Cm!yJ)L?VGbE?9K3cRU33O<2fEn@*0g-<SCZS<Iwt9LojZzvV;_bZ^N#=5htL(W+2UE9f`-HhDUMkw#oG68gFn=hE!d=N)fI)Enl22E}Vc8l>-lo^y`iwP_s7RA$O3`1cf@3&zlRN*m%7lPj4w$t%EppNl#rs8Z!63O_qOPx;2b=ca)ltZy;mPQy*f2vp^F@QgP9wU9fs?h?k7w2bqgF>VCI-3<|Sr9s~TlCP3*Sy|klTR(j(NCzz$k@}yG$#AaDM_RMp;dW*MpGqcyeRNy(|&xm%|LX9qCu2z%xJ77;*7?iW4N^5eBkTgTs{Xe;sCk#|g<qcfTYZ51k@&Yv3X%g<bmBmcOUlktRb&9w-%AuV;PB3|>D8e;c;J571EaA`7)QVi~%;jvejaUX0fCrj-#&;`KFvogaN$d5_Hri>9(7q9}%wbkj5ZJ0U*IV9d@iI-<e**lYC1!OktDqd~o!|D=FzM85-d6<liFMEq>N7SB^$+u;d4t79k|mV706q^#&|<`1t5}4`m-krnS!X<~unBNUSBucBwzfeMsj3Js`{q21#F;G;>-mfFth)k2^8ljvT78^O>`{`~JtK0{szsCKNVo#EBjVbA6Wfj-Bcj9KY>8RBvWDQPA`pVcJyuM^-AkCn&M5z>E>6cOUh-T`Q}{*wcPX?+u>oFBkW5{xy}q}!<tug|x(S|4x~2Ib!}SxuhTC^-TFlU#mtOr5cBF+6|1cVWl-S4&J^XUg{rJ-vTxZj65)tE-uCkZBE9jT}Yp>E$nc8>6_lu&H|A?6NC!+EE#AG=rv3{yOLDoi$&X!#Fu$O0nHYplhL#ep$inFTMf@>Ios}BrzdWl`axk`Bn{IKVg@_EC9IpgOwDX76+>3w$gl-HAD6&sOS4*wdzH$Ww>3<ng+yqM}|5{zus1<RO!391ehDkF;akTUl_lXz3^VyUqtz&k^^pUe=#XpR9*pW<Uct4CeKFi0Wo)kQVsi0`sS0bUPyCaL5M86B<=m0pfvuo4W`?J%e!K*_2u%Ly^p6-#Ny)Ht<pLSpsJPLP>tJHeE7g5;>YGwcHtS6%6$jh~+2k8y{{k4b$ECyc)ntTF}JkWm2jLTBDI;ZL3PKE&TkX`kq%yIvien?V!@Z4>&?5J(vDU$5QFaX~@|TB)Ig*x+guJRhkykIwlysaTC3_OdwU=z4)OxCJH2^kHSZv@If&DxJh<aEWz!PXncQ;t~|SfC!%QH`$;8TbNV~aE~SD3_R0xj0E--OdEoe!`Z)%bMgC9(&OrA5RZMofM#ot07F8SXQ^6G&u&)5ra?O>$Dj9scL;|30W^*l8+Q<(H%ryz&=MWj2_PwHzP4#B{vR1h<Ur$L_ai;n^2xE>HHkC@F8Qok{5|}?St{X0T3KwbLBLcW%!n>Lq-VT`jin_hOTU5+`?;?=Sz#IHl_O1zp?SoakbDx4s+S!zvc!76MX7)t?hD-l+%uYL=_k+k&5Cj|X3G$#d)_PKg<UjdkeOd+_2bhO_tfEg*fUJN@#J~`iSso#G>;||(0QeSJY~T<vyOYv=m2oFm;O3IgSKq=U(jhg_1mkli^`skR%PIxkOKRalp`3$ZiD;`6-^lyTgp7g%zVUQPhJOnL~}`V9N<X8jbS<Gn316w=L3+wV3u>_OpMJd8fYMZ!x}E<@m63Cu#ilkV|6!}NYy(5SahjD)2P>L^yGsFzzq8V3N>e^JEw+!-vze)$GfJ>E~!v40LWI7yZDlKa4;52q+QADC%Lc@ALxn~et<d8w;kCP;WaOipP3bxt${kDA2Gm-a5mPa0>n0TR@7C2Lw=@1&Lj9#zYmT2^poJljvsqCNf}HEg+NDMw(&_LP%3=!F;n|HX7(P10q2VfMpDoVxR};zg;f*$KS!k|o?Z6sU|}~*2bRYmZkx-G%+e{DX(CJP;m-;^9(geXE7YWs_UOB3og#0~sG9*z%S*#7bR$2Ef_7>j*<U|Up*{#qNh9A;F$`1G%APpbSle*t<)CA#&v3a8PNuUaH3?i$E2dh&Yv;sD%i!!Bwp$4P1EaFhm8Z8ObSWfc5w6oIPtu8crD>(;FJfr{aiw_S5*_SVt5(*6D<~a3V9iVa%Weow1Q<)Ibj^*AveCtMZiDm64j5w+AuYp6PCW9w$qT&gMyO?wNSc;c$0z!1xp?~lB|MrXMU;S376+5yGJW!JPZAzwwEyVmiM&qKu)K?}q(~jJ;yAzLY)?BfyGA}{DmY}_A%{?}OHXdOL(EB&-=y8lU;~6%e2j<6OYyhh(MeaObY!x1SE`|s{nVpS@$$KRoN;w$i#~&_`e~tSeOqY=XL3443Uoqg*CEE$yGymrd<O05X}S<jwqdTrnJ0uFfUjaY`)JT|z3q;FE6A$;v3Jyu<qnH#Ds!Rtb_O_S4CAQtbQ&8J53tx`1-a%f0z56U`sb3}EZm~yC(e-+c-PcqTQrD~l57Kr$JUunM!Ibx=2KeM6CD}KW|Z}F-JP0RKD)*)d{R8&Y2Z3)7(E5{7y`2@+l#yiffcU+w>tKJKpH=_4kKtnG^Hhag_NO_MCA~B>WGlM{qZg`1DY`HH{XQa8wcEh69~%%YDCUv^LSNMb3PddZ`6CjEQ9Z!`?fLnuz31zPwK)2KeN^Ba!M0oPcz+RfmstIR&`NiBG=u_#F`~^G(SpyWJAyxMOEXUlLm&`;fhWP!x;G+8)RzPON-Vo?I&+^m?{!ISJ`wgftcgADVR~pv1SKQe#2bKtj|=?#@Cbgw#}iy61lF>et2kJ=uF6r{rLynK`d_+BVy}H;JX432#Ld1T95)vo-$u>h&lD23JvDU9Ygw{<3VFBd#r0icj#y-$K9EbgG?vi6dUeVqv&|f&2w(2fGP;PY<+=WGvqYNVnu7mInI#ZtiN;GT>hNF$IK(f#*bq4u-QYXyz~c(n%p0<Ny~1XWTY^#D&-N6HCOJ1C;G!$$(o<5>1z94;H_#3P7tT5)?MX$Cg*RaxBe0v<lWY6zf}*8-fLHsJjflc=D#1LyfE{QSXvNa*m`jnYeCmwC=@x$<l0Dgz*nP2yc^d8FOEK*M%F`lP)hQ>DXhJ?fKhb%hqXSg93%icg501faFOi<JzZ`=IOZClAU8Lk>lcLXznCX6et4C0@CIJSdsn{FvF?|a$vxmCq3To?fVz@^@JF{KvpEWfoqS6;mW_$<%{S(0P)aAHWR42Zot;+(%)blKbc<o3DUW@oXAXQ5)aLCoGZgj(2Y!!c=nm|nsg$Zb?IfQ1{2~MbJL9t>FEC|^|NPyuA+8gzjne~A2KG9bT0}#|9#N{>1bQvNmle)V>)UQZT%mTmF_EW&v3J(%Wsh!c{M<6m>Rv~S9H)90AA@0OAn?i8&_GNWJC6V|6qQ#?7UletD7m9$CH=v)jyEWO`iFx$r^+v#nY!9=i|Jw!|DFWeOA>)VFi0Vg6ib!?@?JS0%OXS-g||~%)bcy0+EjhW@*wz#(H8yOi*hC1^*vgJOj`HT;XMcXjBAH!dRV(4CtQ0uAsdu#I|BrWjxNl4-U>X5yF(f(SuF7G=k8@)Mc|M}@Q&4xkK!ZKT9xbB75*{Ny44_(8h1NKA2fOLL&Sni9@q#>2hvgE)ZhwFm`+4cpCfmmjo>^xMr#DAYq2Il=z540mk?s;Y6f!%5Zhl6U|NNj3pM1mSSN69T0%j(1o=`pqP}T)0K-;5CWAFc%V7EG-GbF2D-qRtvrJy92VJ{OdHOVV*jK5jht<X?LSW{6x}WcEoQrt{&GRLXl;M^!c;9I)Mu6kFuq!A&6vcTg?$LxutWFcNe7u@&h8w1-ft6=ISTbxK3N%1jV4~WF`vo5FBhLZRK+rj|tDXqEW8*nw|3*lsDl5rtxg=zP$e<A%*s?(ow-*TiW{^<vnq(90@#E%DKJ6E4?dB<$ke~*vI6QMT0G*ICLAb{}x8a;p7W?ulr!<|G>?&Pv^6);|{q*H0ErV2H@=O-;hI(kP3Ee?5BtPRZ49wVt2e4GwznPgoV8C#&G33brFgOtK-LBy^NUG<iB`dsCg~qt(_UWb+4VYKbFMS$Mnt0tlGuRjRivu9Rhe-}NwM(WUo<znAxS8BPW^BS;|Cur}nKoGd!3#d1`0PlUVGB6}cL({M%$oE-!eb}Q9~71`it?fb4)*r}Z^5MwaS^GG4f8x2W{k*_(Jk5Vt1-1@lY*WH-#f78%CA4<W7}=Q0;MsfttoE{xK1s(H#SCp8$CYS;tl1fp?H-_NC)*`DiO4=um$Qgr0qGY+SrMW_dUEW7{aF&H_u`(>FEO~V%8HnVUx5Ql(A{fC?$v^<!NO)lIig6nEm)V>L(=pzi1N9(0vTfhKm6%&XiMQK^l$&nEas?i&vr3HV-Uu@|)RNm$?W>uz3q<XDi}{{rHgjeKY;c*#KCiV*{H28WMw+H}Be9&Nr=3JI!%?i^sI|)d@2ET(8tF%eiWWrC~^^)XKq$uuphA3!VWQR5T6<y!Y2D#l?`z37ajny<WPPHKtn0dQr}Ff6S2%$)Iz4>?L<aWTZf`i0KZ^mbOI0J*IRDY(TSQzNS@LDV>062$kE3cCMIaWNe9^+IqB~8g8l27#m4JRYwNu_}<0dVHfc>r&A6Wg(rr{fKyzZQTX7z#hWvx8q^G%X5^dO-nyq!1<`XdidI=NuB4<=J#`Wuv=?fY4e9&z+h+TBIHfqydTs<L@GT}7iCY(MB~;FIzivcG*4cs&Fy4Vrx+_-s*b1%VNSL&**3_2CVVhlUphxu+7P>1ItXz|O@`Z?!xweGE5J?5nz2UTj4<AQg<G>G~tMIqZwVQ5ut5#JLr{y@rrFy5R2?u*uSvaM8v_9FE59>9aK<(;{=R*iPH-|*;8uMNPyBZ*iO-Qs$d~UA~+^6~rpW|%K;+$qfCU#|h?AttDGq&V+V*3z+pf10MhFfdVVqc4O>&l)~>O_TDfG940HUuG`-hg_jTM<<lqd{$kDS2`bc;oVi*VJgG7bn!)%JWXQWVoCq1)6-*%wHbMtj;rMMr9^BB2CTM;_DKghJ}Y(X1y-hc$5Sk)FbawemAsoUOY{T#YKfk4YS>~^*jV{09K;qE8Xb6+-UsT18}5?I4TybJ+<LxrZ;~_a63~iX*70h&abw+nlW!^XCTd({5AonHl@3^Fv}mXONn~_=^Cukvog<1x#kg#41o}dwZ#F4+7yY`>yiv`m1?HvjB8*N=ht-tvYtUCwkmXQn7|lU%PTR|4pGpkGynbdyM=rB7Fby=DCkQxI0WD_-r<wL#gtAL7BN`41$`3|+$+wDor=A$cOG2|kIk@2u+(zdKc~i7!X~<`-9SoF))h3zXf3-hg-i{0mu2Nrzl(2+4_mbx=dhHow9kkj0q9T-%X!R6RzyaC18sy}Qn^K?l%<JxRNpS3zz=%`E%Gav__U8v2EVwzqEt>AAJWDUsBlgK#7r=G>mJHpHt8wU45WoO5MSW}`s5X=QwPNSi0dL(oln9%t(3mE4DoU@u!TrKmySGA8tH)TV#_~k-yPJ)2%-m4wLa1kZ0B>7FpRt17wdtL_qh)ERmll_@n(5yIl0r&PE*FJX;iv|7`vOUu_d^<sIO?EprDUYb^seWv0}+SfuGiNE0F8ruk?Dui$6-P^(0p{xF1n`+o9vDtguA0M4kwUkw2=q+nWen8#M06I_uT9lkb&lBW27u=%C&%1?|<4Dg~YH$6Pc4XY*l}HFr#WZWXDjgJP@N#bkRPvi2gUeHdv5DWE8V5`o4>IWKo?YDbPw0M_&?@74j_)!llACp+~dq6CqJJ>^7>z0Nt=w72r|qTy`4GIbG`&V%0XIQDm$SF**F;Gy0yhbX5dJbK($!$?P8H1TSXC4L~>%i5ersOGz(Y_iibR(f(BtGgj;%#QK%=xrxFgdq8Fa~j?*t^>GSAM?gf+G;nKvJ7ClF9@cyv4~Q)fp$bddUE<5F#+GnqqQ{ESl`~g$=$p>(vEzS2$qG%<1vki|G#Sg&i(|j61%e3q1C1PMR6@bFe_~hiXqb5YDfsdfQcbYsr|1{xEtIaUb|R_rt@@WPXBtWAm4VJ3qL3LS$k9}r!vvDay%dVHQE3T^laJ&D0dL(t)5NVO6mG=5%ux_FwOaF)%iZiO%I}uI_If#bY{Cg*va6wR~}oiv4i{^+Blr+0jZ9RlwyYd>o->4XuqHB%ExduG1H==^h$(siW+*lH3~IwAh|e<fm74rHTq@_nKNDOaHP;-cLD`ka`Gb#OwT0aN^#$9Bod*`CV&U=p+%?0g9CcbR^I7hkg3KPqW{KG@G#7f&E^1|OTH5twGI9zZ-QLc(zx6MR=6Os*Q{*yeRcE-yAN8YfJjcnKJGlWnZ|m1K}?eTs*|Q*;`Mr&`4skLsnv`Bkwl{m&KHenEYLFn=oVo`vAoMnl1BUP+Cb(ljF}de4oI+iN=Wg14S*$n#((?ZSDA&)%TnmW%NCRQ4;3slyTr$bwsdDGb5`JVhwm{Yxfrq<lb0pk^A=|qH1RnD=RdziK98BS%*44=Rf_K2StvD9K+~Fuv+H{rW(<nC^wyk<#o*B3FXe2M#^s-UA`x}_V9yqz_<GMq23v?GbGR1Wg*;=tEd}T9w~CfsXIW#XqJFdrNtDgIBUShsc4Zt9lwq~(A>R)UZsl0OPl_H4GUV~`AmlM-N9shNB5HRGMb1)#b>gQZnUy%-#sHY#(dPFaAx9jvM$xRu_i2$G6AG#e)j?=f^?mvBNGnI<;0v8E|3$kMEt`O~Qv~M?AR@EUl|bMNDz6<-fmEuZXbndMB)H~z>MRp6rZCi^n?V$qYn1mExzB0AbWhU5A;(4G2kG%=u2~UGrvI8QYAJtxyJ_Hy+ICTsaEL0)kCWlC7>7FkBt+H8p&9LC_d30jB}unuD0p%Yi_=$dIxVoP2yswFmnBkManWTx&2bl9;7}0-?bAt@HAEin)ot8Ehr4yA^+fvc*2tVZQGSJ@k6=s(P*CITWY@ksCKIJu?WdBkIY^{L{R4@QP|T9{%-hQU$GVJg26iZtfV%q(HbAms@9EAWSEH{UXuRw(X$@m{c`kys!6I3nQ~)T6{F1QYfsSrx4FZ4ie%4M>$*1TQihnadMPBbi5wZeFHI?UP{<I1$Su@r%)ewIDwG*HUpa_azNqET3p1(SFUig=Rs~OGbc8N~`0$0@2GmOFil|)47KkWJU8GXUQiW!wj?X>Q+Xj!+x^+ZgHoYKJPSWD?k^7Ww;r2#T<EKA(`*fm1Y{$@{N2g-TK(FlY*EFWjshb?ltZ_0<pLB1roj^D!zY&ec8^S;G9c*oFD&>Zm`XF0$c{ySELI#0b2p#k=v6doyiYSdc2DiY^o9@QyaoGaA)G>UkYN_Qu<j-~kE@F^H)%{eHt4nm`Xm%<LuWaidd61T^S3sl(?O&*6tL7Mx>uCp<Tf+3ZwPwDuotje(J@~Vevn?}VRD5j_#!#}@;soA@~ss#pD{Xl1ri_8zzuT)NO3vyMej0x4rF<1?;TaAkdqB1JWZ*tcFqGNxoz}x0zn|~Nom_?H2x?f7&I8)TR`0tYFVW@w8bh~h{G7o6f1DjCiEAN+3f0BWCbz<%Yf<}03kQ;{P7y`4rO1XN3whXa*qwQXsR1Mt`0XxC-_K+fi$HrHxAHr*{F`aaR)3)QWx~;Cs$Hz`prfn4I@a+CaFP|co6h~pAsx7lLp{;hZHA4NU#*c}0?ywfaEqbX9mx!&}&Dd!>dl}2D*UfDvKhbmYq7Fde_*QiigmR#^+KXvv?=N;PETihh^(<!$>|x7$?qqm6^+GkW2j)s<Z!%EKGGG+U=3rf5t-{u{^U>8&WXe2QQG5vAO28cQPl=i1762G5>J0Dv@zX0_O3L@RSAllZgMu>dZ~N|`2?v2<{{`3-a2eV{aCkyx1Hl$O#k_sLbzMM5H0D_U1K6DHBTCeTJ#z}NinL?marlZ?*t7~3a=I%vSQ$t`udqP&bhW}ED-q@)sKM`#Lm>tAa4^CC$eLn8d}KSioa?2~TU4@N<6F;+vu9>QnUrmrp?OVJD?7-JT*Ea#6&%L$KTSSo?i-IgDwPb0Fg9trr<9C0;dw^N#!zSJ&!Z5;;lMx_`{X|78V9kHPn;(X9yXI@)<DE06X0JDqa(91CFLJ|k;lMKs&)kG9{CGHm>tefg0Bp15E@+JH)B$5U`%dN!`}n$i+s~%#TVF)z0Fl9$FX~Gk(G-(4$B1=Mnny=jcn0trmI<8_!4-`Fgh0*RE7%bW?ON%1kwssJ#XMDk&?Yh{HZEexQZ6vZ45?2iT=zMY9Vux_n<Z)P~qV&&@dCsw{%vo*TZ0dt{|1Cx-}Q`&cyt-W4M|)*BsywM@;3)<m|Yc#yVkKE>dxgex1EMfTqB2A2D>Pv&uMFpmLqJLsGAq#B7bj{Qzvxw2B^I&uvB^7qRhF9E;F~;Q5+YFpY<tA*CfTu@86mllBgNk+ubwSfFilAgBEYL2L{wkF0(Jy3>N?Rsz66D0AGqAvJ_gVJ+&!W17Ehnx<sN<r>~DgNh`Jxg5J~&Q9Qsk(xSPhq{GOs*kPv<`=4=v%%uQ(c(sUgr4RLS{+CZYbxcQTa!~(NFIq{P1ul1=<1A8ANyuZA<Wp*&J52M!<sA9GEzIqUb$5Q_J2du2&*M|Cz~tziQRmE@^^v3H;g1CZJ{*sco=k_Qp837_7-B^JIG*!$v3p_->IiOyC53@s^4&Z(>t#J0AN~7=}LH+po0pj%uzYCWbRT^L82aX%<dPO;~_egfUM$7ENO*UoZ~X9d}#yZDE5vi`D<1qLttFzfwY^_*}${gkbaT+Wl`K<xWS!l8mEz}Jaa13bhm?QE2s7mwFS*a#>rGbW?xiZ5O^4C1%?*AV~nKyMSmGIthGK509KA-O!y$}gD{Lb1SM0SC1}fpC^U34$5Ub+0T#07ypQZQ+SdB$(0A)*K!pza`FbkhSy>|7;e0fv{$d=iHp2k^M~gX@hDTPbAKyDww(#3ZH49%QA~>+-Gfu}V4r>GmfOYHvReLs^c{b#yC*Vbv)%kzXw(<9gk%9y-v(5VtRMnQ@KE)+tZPP{PbN}&Zd_u$l=kLt^XfiJD^mUGLN$Tpp{5;(T7L%<(Gq0ZCB1yIS);O|<;d6w9*^%kywzh?5Huu^MkJ)Vr(_o3Cpqw5R?s-*zB-c}U=+(K*uKPteW)IIxb1;j)o3>?guZ6mn`4cc8x4kJ`V0AQ_wtK8*+ElD=Vh~8k%aO#1z={9PnIcnC48?-zKdnu;j>hvg8M_87?;D}jg@UWr779MO^$KvYEp94~7XxWby-vP|l6X1COaT;dfxq*GFHnp${>O&tAc&MLyTzctYfQ9_Xr0-9eH%8R3owfAAueXj`0#j46qxH0oNcP4&$`G-hEnN-6@)*#$>kJGPML&HNq?;lrye|L23nhB08kG2zy@?mAC*gmCrADCSly$_#T^PxU<;_cgO!$(RH{371pRS_pcM15d_KekH7IA-540Mtcz6uoWeaxyjJMelweY5Iw^^e0CyES^OB1{j_47PuWJWIE)1NC9j|48KiM^zH3s-5#?)=r`K4+w|e|=V>+0wdwk&L=X^wYp4-I{(wo5Hvd$=8zhJcRnqu|w;9)!}YqQ_Cqr=>Yrbfr{G}YodD>H7~#_LMBz}k;*<{a2+Ttw~9oNMg>QUo^Kx~3mpqMw59A8Q8UGB)?o~=)-sH8jjD=ndVDL2A*ARAFmK7Cu}G4G>emg)^tTTAWy8SKw5Kg>VEsJ+0)OP}vyrX#Tc_4mfrjSJp<B{&yv!wIOu3P;5C0her5R12P;WSAQ={8e5_8lI5_m<wfl`vAQ~(>ap8~4y_b-Dr^n9{0>U{$KqjVYCS4EalX2W|f!lZ!qY#H^L4e#HW1=_jTGB1G%0leTN9L!(ULjS3T1Kh7)rrzp&^XdBxmsTgUAmUcqg(q);ytlt<I;*HpZdnhqB(%5{dCfX(AP0J!cC`l661>Fe>c%~in~*DgV8DikhfAsVx0)cJYOLnOE4Ewmyg^=rSN(9nQxY%SHt^sVw}DsG=Wbb3OX>wBtu9QCl%gOc&Ix0q_`B_OoVo446gMPXFk0(!5ZXPkIC8LJGh^M}61n9CUqBxs{-Dyf3Kjyv102leYQ#MqqF5Hh1EAk1SP^U;ffSvLPp|+Ved2I{Mu7%0ia*dC3@1u_es53LCkSRFDV3xL?;yVW9trRtE2=Q0!22H{-IsHhaEega*(@&Q-q<r#k~$V*cNHi8rw{^44e?i2T)W?lL?k>*_Hs=76YdO-;)?Yv)VA~@sp8DdNk>GjafQdS6HP1^QtYFyJF$DVx4VS~Og-H>AYqRm7-f_qKs7czMN}iziEeNPZgk0>i)%<$UAA+&RemLeGIOQ2xBpM)Fm#k+7)+nd+#LfKM&gCg)1o`7h@mD>Nv_(=8kgU2dD>dzd=V$_0wiA8f}78(SqNOVDGL+8N~9??`^vmS-UcW+YmsxQgXlpZ0Evj}=K>(wM#6d0x;=n&HWN_8Ie_4uOt7=Xj9<)HW}ubWil3sqZT*8Llh>N~0KjNf)3*hFKHv?5B_Ieat#`0_ZZZ-wN*Bj*z#kde+6*mdvYPdEpg)LOAj<L?^Fnq5*<YR^8j0gGKjW6KqSku+in$nOO%Ho6P+DxbIUa$?=Ou?zXmAvPo2R3?_B_3iZuw^DhLb|!VHOZDK|<kmL2gt|8qcO&6&1@}0Eg8bcxzwQ(jj{B$?{M<(Mf_>hK^sQU*8ezfk{y{kT=Jc5_Y8f8yr!a3ZR0Cchj6E$Wud(rqk3Dh&lECw?Bk>)3I^+Y?ce#y~b<@$;Scz*?gdA#rg3BCqH5NB(g|pLl}_&#BbSAi<JB<$fBmxsu4L-ph2bS&Mksu2`x=HVaqwd@oPfBuqHj*5hQv!I=jvuU8S5b`?Lt{+Ov_fV9^`@LTs}ZKFIqIB7o*mInZb6M0B9Mq<qVydbG>J07`X81w#!+coVjm3UGVUQ1tOLKxbIK`P-?~0R@OjlGjXA!F-^<by+<8qhb$JW!`~NGpu_!&<Y`ELNN`GHg>5~%SGP;4E(+u7*NAP!;d2{(nw5WIHYrWEK$ZUL+k-&PCF7slsHj4Kom${6#f4~DH18VoKW@ag|v2xZxm1yBb1=A3ii1mF=;qeu@~Vm1!JtKC_#@E<UR=uRCo4)9&v_{u}Gk~V0!6f?jn5tLM+}Gr;Wb1!kfd`1RP}pG)keP5TU{+PKkdU0VCxP1@Jw1o4MtA;~oXiLPBN<2o*F0%<29`FXSQ7?vhjW;Z|8lb=O2x(pay~`ao!c2^)Unj?K$fFNO!sqN*#5hf%8>OJcDP!PQb>MoM5^w1$@WE1$=JA2>X^eG(mE6RkB`$wIOQ5Bx$NB=2C!5sj@3s4dpJP_>XN5{mAgfLrALpj2?B5ucMR4wyTEc4y3YYp06LTGPJP8EC2ucGM6oO)RD)Y(zAz5ZMj^A;$^N<2(gNJAVw<o?$%O2r?zWT&!X~x+tv>;VgJ$BL$}4Ei^4WKNZ2#s>&1NRkclMylxJAU!@YQ8pkt%f?m$V><<L1dVaCL0)JE`7Zp%n1=mI?GjNuxtOlq~VR6T@Yq>{onN&rCK!rTvkY;(n<pqd~@J~8WBV#op0#7joXEU?q>jCcF#~sieElfkiKUoUvqn2npJ`m(LqJS^6X~<wqf|I$1tjkK=&y=vmd|NuaM)Fg<rb-j7cqe5I%TOY+;B<2?#ki#0NeSPNKr@erQ5<K)+Q9hyV*Gbnix&__9oPq|J*gxUmXWP=wuh|C=W`chcBte?93H9WrHlNI01$dODg%K6pQxaqxD3U$ycQi_<UB7-Wu)pn#I6pEEqw4{H9DumvyuaQAlLaQ?k8c#(xK!uyQUP&a54v7cEg37g<ZU|3l8PI|1bfKD*a*|4xiNzM2oo%<9|Lff?gX39qnwicN;kpdt{}ontW9?SC#WH<00i<ny2(RAnFxESfjQUIEj{WaGxR2BE35^UAvS+RuI1HL?cC_e6GNFTz_^vAU$;Fz`W>Zd+`N42sE;v5>kcRIq%#$-3@B9c7F6ys_yjU2cIMr`A$ix)K?Ii%J~BFGotNvKIK?wLnINc16{@55xBtnB*4g4%q(3T#QM+3_B+_P`g<!X0#_4lpbwI4mT+X;xtxQlTqjXU(r-|N+B#f@{n_Pok4YIh4Py9IA-R~15(jtZ<m=tb(gF#e$llupEeoa*6O#6E+h{9V0XRQ{XoAbB3_(CkzK8LRhpVDl0Co3BPhnK$MruoWz`?WKAjc2Z4+#NfbDGyHjNoEQV3k`nBlh$Y)McrN*ikACZB0*QhnF7?i;{n0?(>fuA2f2!`6}RG*Y@A*Ck0%_#T+Uvw>!btySL<=@6xe#<4WTdl|+W<0C?V{DKRdgg{@hZ^VuIxfD%7=PXymA45a@7mkwJvUQOu*W;VH;Aspwy83p$EB@+yx{!rZQAZv^+<1T5Fs(NA0EA^(?n$-CL&W&#i{PZtmP`!zocUW@%0Hwols1`!1;`bvI2VHJrPS+whb7nbmj{d!i3TVY>1NPsb@9l?HL^-cILZLZI47lJCaFv`DwqSE@7QWq#1hnoK9`;7-##Y?uKl$;I_k967#yuWtD=(l27{Li-&C))3+dK-3R{$AX<Z`=sIL2SeJCz^Ep{PFN0alaV0uqw>i{`~-H!9<-=f*U?>;`~J2!&Ijds^N?iK=_nBiAKntDVHhp(KiqYs-Xf!2n2PQX~G8lLkO%HHnw#W5Y^6ABp6ELIbw)ThvI<u0_c0`yc0o@Ivb#PYFCZ5gLlve!)MfWv9%xS7(j)pP%?Z^_6Q7gZ4#drnunF{ma%;UqU0<C%A0@XkAuakbheyVeY_t!H_g!9(wMAlQVals~7oquGbS#CXO6Z)PP0y;k;p|xPE=C8a+492wVI%#pVtZ8&eL|63-`>u0G)_5OCYM(PCqA+7;cJ(gL`AGJLdW^ldpPcK^o-1PgqOxO-a6XRBPrz~e5fzakRyfBqr}AyUKSz|9*CPp#q@-USMsOc)ML)J57>h_L1*fi@05D*VZNTHI?|z&LV+Mm7el2^%BNkpSgHm1VYvY)Mo#a%lIe_KKh&vVoRVN6TI3d5tR+Xg!z0JgL0*V)%>78O?6+_6zaM>xQ0%xl+}iWTDe-9SEM>>@{C6SO=88DM}!VHc1P@ERUG0dtFF%bKt;<)FpO1`sr+L>O60gJzl_?;aD-ScQ6uDkd4KwU`W2<#~^G>?+<i$x4i#{2?gKGY;`!A#?Qt=EOC3$4-}zvkGwKAS~qnn=YxkwV^tA;A7Ezf9>D%r3l`>M`o#ND`?cpI4ohk*#j=P_-SWa(F@#Tv$nkuHW_+PE2d8pPYA|s9jTY&B1mKJf1joLyB`{*K?^XP7pczs+zVr^X$DroBv&?%i0>CKo4%o90x|Akz7b*}mzw(-i#0RG3?W^yv(zcI649&0LB7|8fWOd!hhRN()cqfqxM`NXOuF1jgMV0qpJv3oi?ZPV^MIAvGnt{!_%5q3Bv>k$Fc^Abzo}nCos}EJ6tHA~wCWGd8seU$HBXzz)u<ItE&57tnnMHg~G_MS45c8AyqGt^NS^MhL`hoi6@2kkgju>j(39sraYED7blq8Sat~IxuZ!)>A0<Vt}1t%Y9WGILAYtsotr0f3~V+DK*eL5_-Th`{&`A_LmtK2uRNzM{TX8mdh35|^MVf!+Qy2_NbxGCL5S~}p-lToFQEpc?dx=vSc-#EU-)HW|tB{$=TI=&a5;qOKiR<o*_961`YMm-yt`qWYBhovA76bZkJ!5UzzklVvVR<8bheql8=Hyfoatf#+0BPlL%pqW)e)x}WhI?iSgGEcBEe;qCnw1Pzr7g#kBoD(aWjC)-O`&I~Pv8|?Fvl-Ei<4F#+qhP{kl#9H5-{sZ^uJ7HT;Crwfr6=C48G`~-%1^_#&ToqPp4d`7B=d1hNVi03%qW2S*HU&Qhi5a@2uAN#A%53cod$*pf8wIXmXp3P)X|4japaQ0(lGQ^2*|mh62-RIhmX7E)Q@AH;6-FGXd`!s0czVg9v%QEuje-%##!;X5@96XyUf?I#OG=`II5gz^8if@{-i%yI#CIdu<C8#Cn;x)E7;9S;kpu#@1T?YNWH?Mbf*>mBonmeKlMV}T%*hklVS?fn68}_nl|#PlWt;tijK8fV&Nn<qJ0u-*CWouu#)Mg@cp}aqaIu<^D@UHJ#uY;4Q@9_c;l`uSBOqER;ve{k-tIsb;*=MP(pQ4R44@{OgCx5Q58U~pUi)BE53{iDiP3%C^O~|GQ+HcXx}#SF9pL^t1lJ&?=)#(#_Khnl~8$eVBlV}s`VWM)Y_{6dBU9mBWJKdQes`om39$zX*bRK;fb*xDjZ17WR26dX4&~4a{HEvYLF@$Ow-zYg^G(Jl&|D%QOd*7Qczk0ZhkRiqj7@Jf!Tn%M6D^cvq5hI8jIW8+5(X3I+Qpzi9qx^Iwx&Yoy7cc(uK`i+m3Lx#iL6h1H%=+m#M%#e1CPk;lMPE3XPNaR(R(LvOc8H>Yf8YlWCjCLsc8K(;mk{NExQ5JBme^;6B&GAYZ*!Fn$ew;zaz}6Vl`=LTgfq0<Ug>Y0MsYuCDPxLTQDa8*gd-M;Zd?H^s$&X}g!~)bbPo_C?TG2EPh7$#%n3z5GF_jG&WPxp)ygm~-Oji2>osfU>ywuHlKnD9Zm&urr(tT}79I1sw)_4XXs_3u{B{m>3iLZ4-QH>qg=8)?9Op?U<~&k|r-nL1ek%==}o)z`-!mf!JcpXk4r;ay(L=seBT!nrf2;bec~PJYr<*C-gwnl9)_S<KSC^(`M&rtmCxO#z%<G;H*;US8#=K>CUvNkNp%WIu;wxg!YiR;@xRX#V?-ZLM0MQNM*{pJe(~|5zLV-2Am|i|NJ8ayk`-#2N6b{sKCJ*@*bpDObk4&c)4Cer8lRxG88YTkQ^1^mk_ysh4I$z=|=@ewPYhz5~k+Hg^a-FFxMz&c%XR+hlNKv(H#%dAG~{5SCSoU+J*#=JC1iH6W{3N|I`u`Ay+=x4pL-efy|^nXNKcGw>#jIj!a)-P#NqN%ZzY>b6oDEI(N~lLpTnai8?L>aPyvb8fQ4>J-sQNR0Ol#uCq?*cAN4IefHqr9Cw@QWkufv6XYMaNospurpm-5WO<n8n6b03Fiy#9okzpgfAuZt^DmsZuAqm?a^r6p1<3bSrYegCI%?#PM66YUF8M4pbD6RtGXAI6j60nMj+_Y0(<ggoq3B#3qn2^(jhQiuoH>~Imo-i!SE(#PH0Oo8zLyrdCCdL+m-dL8*I%9HxPL)WyOl4XRhDf4pExhg0hdoU;?y&O&w5O%ojZNHU2vfKjMYmOroCsiYC(GiGN_e%0pbn>jRPHN9R`TAVphT_7)BwK;_6JMM))R0Mmh|}@?YDvG|?t&ToJ8N#gX~eW;_&-5aG*mB+gb?ocJk3^f$I!PRPC_GG-`m3ERF#lXFyMDe^PEhPda`{~}>zTfe#F^R(c8$ZFH_=&pcF<FP*thELle<~nY>sc{Eajun2!?R<8(C6-t56yUz)a*Cr;4;qy#trbo)rr+%ZaKQypJBd1O@O-aFw&PB-fN{b8UlZvQswIxess_O0P7tdFOZT!w5;-IYlZ9Kemf^JulGo&OQ*$Ey{p*)wI7NA+R<XqITM8j+rSI2PMTjYvHBoQ0xg=J0PBBKy7Qv@Zb7$NkTTUw`_a6n-)~_>z_tQ_?uRV~H_@n5mfB|1C3h4AWwCNDyJ{j>fnfW#qw9&0JohB_Uj&MK|qE1!sXqgFrp~sUff&Dp5Kb1Xb^l_e8HI%w|a&BD+3i%tzqVYA-H2;ZEB6DMTffL%wVordfM(?`SaTVS?-(6bd2n24d*2`W8qoVXFJ8yYD|LnIv%7IJo)!u>AJ!Tw!hhhrJ6|8Tr=;gDUatd-&h(ROI(tCl|D!&58#w2kg;14knlik6<BdYQhvhyS3`YL0ssJz|yJw;KGcY^eMU5T%ay15kB@l{s;*+$2<Y+`I5^Nz5HB?w0qJJicrXf!nz{uMv;4rUmK38S;WOBprEl{D1^6cO}Dc%Krv1+MdBk{U1MGRN!kj=Wk_%6ubHh$;Rr?~DJyJs}qv4|mn}A14@t4ktpfR%9CI<Vd9V?rEn0Cy<i-_DjEz3G>x!GfAg6954!}k{L+2WmMSRF9BH$3VsD9-0tT1nke)_!N=Wv*R7&U6d-WHJI}xIWT4l2o9MVOR(F{mQ@;~|Or5QjcTpuD^gQi`;K1%osGC8V-UQv+GE5bZmA+~c#ONeFk11M^LUhaI`*M!49`|b&$c^&JS`JzhC`Z>>wN~-0>Q+xOJ~S97qVoAvO~|0WAXuc6F^WGBPX%<x;>B6Ic=2)31i#=M8NZ;eYy5F`wTAjP!$<X^V~F`DafDOqkN%LmO2Y(`08i_!V$gF_6aH45@$~Z1mrqj$+eLPwJsdn_?iOOXv9LniF6Ml(tI366{vhW;YS(du<5G0cKyry3^mc|pxc!vZasjn5gOksJu3Nw~s<eVA!-&jV%(D1`SgdR};*-CVZ!Rbh6LS7Hn&*c}-dOq&=HK~b+F}$qSPUYQpHEf9+A{@Z9R5zC3RCO|P(;OtDAphG(0Ux|<rkL5v=ehp&s``6s`MN2jp<V{O1Ey#y@rlcM!53}kKuZ~>(u!=O9(Rim4$e1Jmw8}_@iq8y@TF$t~SUQ=ReLDDSILsmy?p0Gn{cwIj@m-6jS=;Jmr{f2jD)I0W!-l+x7JOji9HmTF+zSKat4E=Rr^ly^YBTaBIJt5+O_(ElaMnG=#KhuJ@L{`6z3FFf&xdH=fUVX)wq>?zjsbs=s=A59n>jVQs$GzZUi$`){`8mUN)#Wabt}yLrt(gWuHfLC@pHV9eH(#8Qu>T$ViuUuJU3zE;1nekm;;xOY(O7?^9Km10O_$;ku*X_lxd+DVpUflD-n(W+BQr7M80@dj?f5P)3U&FbxnV;`1-=}2{Y$$gFL8f=R^L1nt#A*8I;3%$Z2BN^UG!JMpuYrLMH>US6X4HRJ3jywJNS}l}l9=KYa_wGWz0fv5Z3rn(5S{bnc!l!ntdKFw;wPY6RMssW>X<S+iDyyTsu8jCinWYw}qw?2((I%GY8sQfrZYj_O6!4cSzo|B#7VP-6|MGJ+pCq&^L@9V{%ZW@4K!^sYmwKqD(u~%IzaQ&}wtx9y=~M!V02)*)OElm1QTdZTH#f%%dU-m^7uXr?_>Lyk8x=&K=c0y1OStA?^D&sZ8ZaFb@%^h}`gqEABZ}IErs)sd0K<@*_$G?@Q=B|lOQSi28R&##dT#wPNytiQQ<wxOCK^vaNPdnl`ge?L|3~Or$K*QsDT!Zku_{)N;fByX?>PrK>syzlW+5JXW?tG6^s;{#wAl?BuEie84m8M(DGN0^mT+wqErWbTB+!jhs>7I#9o(p$>@>R|-Dj5)HGum%UrQ$V>nJ=`3m~d{lLFzu6Y8tw%Do9N0$cZ6nnw@5CbEo}sjimQ@Uz=yHM%G6dmF9yp$9p|F&F{5A(q&~g;FxJ{h>ojLGDPPKbxMuSrLEgTV`Ly2|@fQpd-2e_sYa8FEMkv1uPjixV0kTPV$H%3Y(@-?Bnk@YJ?!PhuwjRrl!&{B$6hq)}!oM%mFwCcaGh}gT%5@L4dkC65cC%*6hb#MSeHITjl1#;N1NjJpQz<OqC3k^WQjz!~_9FyPQ-_fFNQH21nL5e!<IE(vv`;#qoo+eV6D?nYdqJeXwQ>I@17zged?Ig|mf4j&-OQu)XgEW@H?SAK<Olxs$B%2&{uF(`$v*FT!(`6c2d6S~9L6^&01k!++~0Sw@lsAm^!pW>rvgv8ZOBT*8PDN6WTdViUC7-lWk?6T+ug?JPA<ds)zm>469R&MLIrCy%7E2+}3;&6Wt1@j^%mlJ4lKf}O6igdp(nEF+s0OK}-VYwkssC;c~CkA|}k^0~IVsp`kTxkAuek|e@7^r`eMIbrr#>ji6cn-n>;^{?zVQ%M@5jY=Dy<KVwaDB4uQU>rn-U^2}n9NoX8=!WmO$2<H?uppa)9mIjfLX>wx#JP3q3__d<fXnh<fq>-2g8A;#@S5)p=8Ila$Y5jw_+H87=O?g|8z1-JVkak>AGwyCN4;$|A`F7LX$nQd2k>+$u-2q4ZuNHuxWP1ch8Z!-)O@p?bO0zf*ZxsEuWU_y@^UV4ug5SMC-Fc|Ze)9H<;Xh6awot4uK5}cJcr<<V$nq=2fiLzRSzqdAy!{Yt2!YokD}~Njll;xv$uNPBy(`uz4EWA7W3++Nslc(xxq?M##puPsle0LETUqLlr1x8cIi^&$On1<>Ja()_CDVu(fvz*)Z<8OdgcU9qlfbgFH?^~eNd=+a>rVwr^3Fip9v+je=*|`pXY{gz$LAz^WU4HpDd7-np%D0L94pfuiWH%R(CAcTv$Fju)qNg*TFDfmIs@&!LlB^j|`=p0&kAk|7~`5E@U51TM8KhZP`BWs7NnC4kU)+oXGD}y<HpMzRCZQn`$YU64jG1*Se^&EiVi;H_GhDQ2{NdUm~j791@zny+vapOz5Kgk=f{YUsxiE3&)H-f29yI{5CwZXuunAhrL>CYbgURl`#V&I1<u9H%cZ>;Sg-yj3X%kUbn=zyK_nf3p8_ro5@rJ0gPVE@d?6@s4Wt0@Qm_?S}yCU?VPSZwt&!fZc5k~*3*ue1z|zH{h<M!RDV)^;Z1355uI9c?Bwbg4CM^zsONb;iV{ah)4ZrN34lW1Rs_lk?>Qy!)xKn%#d>m&h@`UOpQDHphunD1^<rEkO#*L54NmcT64!G@J;MhfMKwCfxNs_ryQmn+f+Z`-JwY_UO@CcQ;*T1qk*R8vtGcey@vrOrrqV~jp@>~5d&*j{bJhf;!33w=5O(qYf?``ARG@8YM=Lk+NZ>0)z1%rvlG#D@H-H?=gWD<pYey$FvwssC^0gm_LMZ5|f%scZbelr@-bP8Y!=scKK<#t&rP*Tv_)U+LfD%~66FMGVzfH$K5<X0Ts_cazlBR873c;@0!DLMCq$qknfKH!6-oFt=Mk^-MWy?^1<lQimG<yS;vW&O3;NGe)JqSCT298Mko(cRh$U|$vMcN><aHr4fNW%;Qg9BW4>+oj!uP-j9l$SgdC9n_53yB|jq^nzGE3H5~LE__BhasWU3T@9?k_>%&T`B$7RS2IN3^ZX2iF>f8#d^(Jpi4$)sM5L5Tkd-X5w^jGCi~dCx%b03z3$iIkaW_e732MdWTp?ZV%oj|xoT$LBuscAB$|0VaZir5R$6HMe9I!Sg}ep?I#D+f5^V-&)6f&iGhJX{JQSO2W%0t8VC#Q^Ape3<N?boIc7cr)vA$-XoL6G|ka1C4B6k?~Jd}G9ngNR}@*2$OURX(w0n<SE?bQLc;0%GpYbZ%L`TxwXbrTmP8pHdY;6%seUA|;<Y6#m{m~jpc-usZW5n|`=HJsOon_eKKU@8l!rG}FP3@GXos$KnXSK&|9$kiU(K_d61+;!5nSBYG6J=sW;d3qgro9Ce;#vq>1ftJDubY$8~i48s-3UJ|h5;l-~gI(_eK^vvEsbyxnAQk)`K@4RsrtwFhi!b#NypG~EhGTjDJ|#(Qyr`aOS~CUr(FtB`;Hyhq5D=&<U_*SvB-Avt5mdD$p;!=pPA)=ANDAcW2c<X(Ai!6nX%SNKW9R3i2$FUf3JByPK%N>5Y5YzHS^llf4$_+tZex+8y%pgxcWErt2<?n&Th7*iMJNerfmFg=QoUjWXyD8Z4m2q%0W3sH+eF==UaNHeFY~sXYklZ`+Xr&5#B0BUU>{h2Q#wss1Qt7}ma!oHhqM-x|04o=d!R4Qd_Mgk@CJph;hyQm)rEb2!CH)tcs`~ZfZbWG8B5?diLbZ@+B9m$hJ%`475p?4o$h?1Vzj*~(dWBa2XV^^%-Y*JY*=bL=MYuWLAlGCYR^n~a|nN~_^y;iBqo0z7cXo$`DKCMOGkBN4$%^fJ7R`F{h$j=fyfMd6YzdQV6^@QMeulmGGSqX<!LLFfH69#o6KW&>wPP}#4U0loFuCMY)697Y*}o4#96^Qh(Yb<z?VXz*q2{3VYS1PAJBs?be#!xA3ad6u@Uk;DKO->Bg*bH2rjU=^WVdBl8Z=xH2O|#FC!`I3>;OT+Y&DfD0RNgx|roEK<U@%S(tJ<uM6a;IEM*r-%*oNVtXS*bd2Ch5rY`F{EDUZBZ7xUpXK0z1>_Wss=TsKAxA|#Qcm8>WKr!KM&P*+6u|eDL{36SA3E6Ok47FOTT@#;=r+}9C(;4JuX_Z>ww2HXJ;&okuirYo*5R+EF#{Mt+fYdjbF7Amhp(8+c3Aj)nRE+R^RLMSOJJ1(8Vb3b92!TgNb-F9zv!4NIX1X+G~k*75nLRw!`^`>OxBUR6A7#tJeC~^_0uo77`qnw&)`j=rFXP4!sURX$7u*Q-1DMU!a$iCbfCSmB?VJjS!VHS!Y!7{1sjuyk&VH~aOb)DSm$64ZrLMuI74I}oz|a-E)A(eBw*Utv`_P67d<>Hra2UhF6cTzTN6QW4S2IIJ9{tubc_?z&$J{j-CX`0r^&w(aEh+&t^`Y~J_F9H6!nPfGH98lTwdAU*F4H}s{MekHo?XK1R!fK=i;u$kyoA~wBQH02_dYU3Dua}mz&b#LDT%08!Xk8_pjg}yY#OVIaHiDfHcsL$Y_~~x)rF|+TN*ddSbV@0Auqu{M;yOx*}_}q6}_OM=u|5=B7to#pq+ZynWZlMq<OQPI*AIjMTqMa$rrdxzbrba`sKOW@Hm9ah(nZTk}vJs?aLw*|NK*txEsPaMd%JPUBjDitOO>^XX@D32X}s&lS+}fIF#``?7bdTkXTOk>bv6=^8vr#*if@T%B$D<mu6-!VJFRotc(&Lmwxn^bh8rQlB4$P_<-7CF!Hh{;U!n_4A_HkKcn6AfWaNfHXR2?0IB=Yy(>Dd?WX6!~^0Vf0^{H=2f)oYDt7=%m|cAtd3ka012mw{!o$^G@hT3-2sf}%}=6hYXD@n7{R!Z2CLnc5iAyFiZRn!{R;z*)duY;J(V^OyZ(JTyUoL`l(h#+k(j*O9JFsp8&1#ZWddt^Q?b}`)?|-@#C7R4P}NzQ`;x-6q~&1#yxZbcdMZ)0q%ff{dHF;zAj{VSMFhXYI)ex%z$y{9U0AANpxM<*3B3Fv>ywEq{IywRKc+qew7Yji3MNJ=M->G%{Hq^7Vpj@nDYTuE3*vyQF%vNg(kgD$?+N%0PdQZ6g_;5LK09Grko+;<3r{S@TJ@CQ#Vc(K9tbjB`i&HWFPn#-zm9=#{sL4U&6t5Wz5j8+66kV8*hz9>A2sUJ@CY9ml6r`h0@}NaGI+-baqpHW?;hlVFE`Q_v+-I>%T3YAgPP?cJ%XA^i<P)A6u@;G;iE+8o$0Je#-~>y4?y2Fr?7`JC^kM3Lf%vji8Pq{galv(G~&b@eE1)=CT7NUB9_wOl}=k3e*sq=9ssnDV9~**8D69#-6RJEmRa7`I~oJ)=)i6&V21X60|=pn3X+T32bQ(~8<?73V*_UbeJ6=qHTxw*&x83X5uRdM@pK|WovzjdtJ#_SGdXKf8|MV<o1y7v22t$*7%Uh*w*`ah?{Vr-=rXc!M|>#wC{LPoF;wpge6>apcsVMtA&Kcvh9}6D#p)}0ecO6Ge;b+=@HR#`^;9{~j*AnS$3*-4^wMqF{m0D_nT-Af4%HYB@swjMGzG#b<to_B!-v<zXbOy&_kHr!^uPB;MBxl=U4H!>!R$o{rAYdQxNup}HP>(Qpe24S^B`_8dxG{&CU0=4z(K7&+%Jin`gK8fez8~H$@PT-MifG5F4}1s`rViMAkDVjeJkD0qtZZIk#LwmntBK0tU(UYudMyQX_#QlFNM9H@yCR6J-r<atOCtRqr3_qd_^qwQ}05T>*)El1vak3(FmKEeU4@fh)Bq+3q7N%6^zssEM}iVTQTwxNjL781>3LI+D+)@YbcjjRx7^1g&~36bzGEGaBG|&z)N;tfK2BDx4{I4KH=#0p{`b5?#*=a&(^#7OB_a&-&Gl{!>YOOd6Ow=u7wpTam8_*1o098e4b+^kR!lMdu@X~+myHsXcO$UZ<&rj0AOa9M+XM_j)Ovj48lnBFwHm=;>!VwnGH@JD)WwPEqg#^B?D^fx%bfJFhost!`K83NT8|8imQGzoGtfah}j02hptj5;+*I*nqWFl<g&g=A}Bp;`=mq2${`v%gu@|ZG&(5l{hqp?MejL|DDg5ORt=KFOwFyS0%o=*R?oF}(-opQF+r_ldwWHvqCW$rwB*Ftf}zzm8#cC`eR7^M(;;KOb}dEIYY+e?{L#Ylzss;>rjyJ>8qH9me%Cx<4-i(EeMeZtH-egOlci^Sv{Gj#dXkEtb0N`!-0kwnvcP7nTz$A+p|S9C2+}Lv=~w1#t==~KpFKcnDhT;=SnwYV#33JG*=>Me8?3()CWd9V7o5d<)HF(v`mqnN#<fJTfXXwJ_lyqiL_h$L?N=VsQK!r1#ucCOM~lT0*#W!Dx?_6Fum@Uem{B0W4+^=Vz2(#4a2veU{|#>)Z<jKqY$*%(Qtd4vZdoA`dU5ra*rJg!FngdwP#ye_Jq9h$5qc812}k`4Nv{c_?Re~prWga_u=)F@(PEO6*$BF7_p@JB`V7|I4{HPy>kK*r(JU%5*3<UXIyk;)D1n9miDhr8Ro=NdneVgql5rp#{rop#ZJwwvQP9_C(pZ>)>}>#bAB?T(M5fJiX1GXkzKLHvUG#l1Z!R@}hd<0;VedqzDLAigXRFQ_jP`x5@MZ9c0U(K}Y8`5VWs<xveS+ZR<<e53fGxB^WOQK8kcYd_<|?Lk2hjON^e-oeeMd-jsnnT=89l#dI2~)itmDNRNW?S8^0SmpzVjQ{U^K1Jr;<qxS+`%9u+C$0V196a)AmwrP~cr-_(IWeVlAF6!2MI^xsb%1uDT&fz&6+6uOxvr>+%ygA^ntV?~0N9ltrMD`0*lJmsK@+H}Z-m7pokghNzW9(kRWNqSoRvn4hK;+Ns5v4tZv*aBB8@hSZQIKjOBq;TQXJ6Tzn|N3BQ|ZxZU^k5kw6eS>ur)|(;f^`q^j13B=y#%JM)W7xVwec>;({S%?l|H~R)h4I*wimpTr+Hzpl8hGZp#!G8Ah}f%q$Q<FYB<k0t3|o|oZ5k~#tvS3+;QaW|v~2QmsR>3$T&CixH|mivg|OgH^6EStAjX^f_*}jYt5xYcaUAH|!c6a7<lL(vY|7}I(Ad$Zk+7FuTFjxnOQl!04(8$Do@U>f`v}9?AywBCR$3kyVdPKa%I~t7p`oKd9@Fi0BG<vL_0{iXw2|P~x-geqElNRq9U`nef9~rt4rV}TOKPDDnchjF>7{}{5EHWwJ#jc%@G(6Rm_(Eop*JMPyR->4+{yE^4cE5{fUg~l`8J8=Xqu>tKU~hWrE@U$r)O83_fzQ)ZhDsv!aC;U6FBD{UBUn*gK!A6R$^}Wb9M}4JbZE{cA<vftM!~VK#2cQ<w%1H!G|@yEPt^p9+BwA4(Y}NOG6j<v2<JhFRMVydVP@q*UwQpHY@AgCFWbUS!WE_rJ$i&RO;N+EKgGwoav}2$aF+d45>S4Nd*~E_8zHus6M_qw4uY|(hfMI;{tqo^rl|zSEll1Y;gfVqnZI6d4k?d#N&Tp@$zf@bPCzQQA#F$3ZTlk<qUa;9#Cq_MAe^8iP<R=arWHjdSCwvb*hZNM1o)pn6n(=ej=&MZQ~e^_QCW-ia^@`WwJ{Bv^8Rq=CGo`UiV>-W>-##CpB5dhHSsR;BGKwriz%lTIy8Xf^(Ee)or=|^Bj8Gq>jZnJ)@+5Ihj}Jh78$%m_E>8yDr1fG+>_vsQ|OjV(g;q%Q7GF$aTt8M8AJS8aK8^bvZRm*`QnL?`D+AY$rvd79)?bVI{8$x517mQUoY1__F!HMo?zYrjg+~*1yVf9Sea;^wg_m{24A!BDqN%hOV8g7I7et-)<)uQ(G215~H$at!`D@QJ)InirO@NP`TcxC2+geQ}{@Sl4yyVb7Uqir>A*67~}RS9_yzf>TvccB=!XsZ4M(!^<%zJ@F9mcM-UhlJE%Ur23N|Y*4M%`7e^e$$k@|t?*<WYrcJlJ$zpftZ(bn-#;voScC4nY2J!e9Tp&7NZ;I|@xr-Zn`m+NaFmcn8`dSc5!}tfqe^zexi0h6qmo*X4I4@!(d$7HfeF>@%R@pyA1q~NBx_m}4wolc!iQLAl(N=kqC7(I2PM%{bTVQokN{1S%x-sJ<8=*wt@OU`A@_12Q9uF;q&EpE=Xy`;8EG=15WstE|mqy8x74M{a^-prSF-se{Gah3UUt$(7Cim{352-u+3{AzXd2M3ZN!lX$QfnH?$xZ8NC$rNjUf95Hj>n@MzBu`3bHw8{r-e;E@Z>kL)}%oLmD-aG^jPJVA43!cdGT}Cg0K^GbUMUg^vAnPKMP*Wy_5mkBzw&8p2T1)X1LLFTt}NW>(lo)Cw~nzUq6~7$1sufVwn~jmg=YIWP-eSO7quK`yoK$0MeG5y;|8S%-M@HYgEl%HXj$`n{LeB_E^(fuyqQSTeU<i?}-!Fj^QISM(U&K3Vcfc%@+`88MDj>xi3x_9GCxBkdQvEosb;fu9@#IB<Kg5@wy<EQ}YPHOD%Rmc&q()``;(pk*=!7@?qPB6K2&;T07TWuo>9Z1Cw+sR&an;w@t&ljRO)^U7W8-U+6l68#682qQMm(D}q5_hEZ)Y<X`OvT7DUtHWhQ5mKVS8xg&sHbqOr&|C^y<P^$oVEEuUGV=mm#g4ck-TWPjz1t8j}vr(O9Jjp~TE&#^&#;(0JwYxUw?7sb0E|`?`Bz@6RA_M4jw}RF<gI&lg8o{&e<Tq!)g28+HCbo7fTru=5wKBMEIWblWPCdX(MjZI}#x;!st^cWu`L1U%sTdhY2dy|`>`dno=>R}O&3Ql~{%?x<Hz6@qJ?<Ie-GC+c0+mTR&jO|}y6uUXrC2Q`Svc<FgkZr0`lYCn{?ZO(J+B48o;`yXZ02il&O4Vb!QCsbsbG@D2;A4zg^DdC${>mq$mA8{RR{vTEri(CCYJ&k=u*lqE6kOUB|lR%FSm0UMTc3C58kKOL7LBT3)Y4{?o{qBKY71!eYPs4;g%d?XetD=QnuP8SuOO*nP)7(0SjQXHL|<vQ&b31{(<dQDZ+lh626j|X8PHT0bTv<Y`nL$nMmj5PyKs93s&}iWQ<Pls*RXl?^*G-cZn4?GJb#`qK6X~@L=Vt<sZi6^36MY6$VRrZ~3ERpa)Q%Kw8Ay1`SK1NmO95_ws|uMz3p)F)vYuDSk7fTSbh^KOp3KBGQl>QEcSpZNQoqvDYiFgEK#Y2o_>ufOSjrnxdUp)C$~{WpJXoN8ybybRt@>H|d#3lLMFAR6?6|YZU>vti%DGk-9QPl1~Uq2<3Si;T-5dEca5ye2cjk7y<m!&&ttca#t1)=UW-lCF7P;byI#qd02pS@PibFawhu4;0b#)So-{?$I!4fCA^eI$6{b0IJunSq&6U%q#I0HP=k|E7VDctYg@*(_m`_eYS?PsTf$cdwWW>+-yE-mQl*gj6I*}dYr(K7{vB&#Me{dD-@x;DNlL^Ji$C6Ojmxf{WOorYXjRbl!^5*udINp!y$}L#BakDlo&6FZo3*KfXMIA6Rm0O3hHk3bqp1)Q{E~CI+PWE<P0)bc`<RZ{0||d7;bn^zGY)$EZHa;a#ezU~?^fz^KYW)?y!6v@o7hP39jUlV4z!d29Qa9RhQ%H~@8SJ>O|wSH{1~L9U3#e`nu!gm66)(Jv3MzaDyqWqRrb9o@p~8gy=ikfGX7dckqMN{ViveZ#t9nSIZ~^xJAFQgW^mODkN2m0N0wO%Poa9HIQ~Ht`)UY9HmPz7D}tV$n5fCLmWy1-H>2g_K&Rc*syQ9^x_%M-1}a<0cI>7a-_HPNF*U`iNQ-Q>V{kA;3Jld;4NzW@^h$F%&gSG}Fp`JwQ_qF)TVTbqihE7#6(!^2Bp|_2MUwzLScY!It3l_UpU`u5bY7jV!kzn3p>Mg2Lb*4r)xGugY)@-<@FI@DGZ|h(bXMJtN=<@rW1|gyg{q9<)+@F<+)CN8B1*NpE9hp#CK8S3**73T%J#+l%B@`BxsJ4flTf{$>7G=XX6Cor8qJ;n0B<3n^al3u!8mBkjBPk5{S;+1M%>X;-hp{K_d#fpKV?*>2d;b=s*yp*4typW^z(*9$CO?}`Vi;a2!bpnAt?mV*O3PqcuW;R21*XXFUsV37=c5kNUG|_tYsfs7NHs0UEx*yJhWj1){AQ>&se$0iKD2T4NtmRfjA!f^@aDG8;SIy*9y7!s@d>QM9CeA2}MWl=bONFgsU6CfLtw=9w<A~A~L$czyT~GdfF$V2r?@UK8#%Rn_=$nCtwcuw<7MLt*JyokosPYgasw{3Km!_7)<eZTSU24?U15%#}2Vy#MYov4et<*1Bv7x3ctey$`^6mnkOfZ5MA12sO5qMCCDc5;=PNsrT3M3(e-W6=E%3!1DU@NQk1iFm!EazM!*ALsE9vKmMSU_Lws5FXTYQ|hFCI+?!epe3NgG8TNUjpU{|oSf?FUWxYG}718iKwk01`*y3jakoEcQiO#|TA?)<AR#D8Op<pbg538+Q9Z!neu_&giDhSa6vFgLdGzhl<ZP$o%;4BlAOv?_DqbcT?t=^p^>r>0JOeQ*CgKN>^17pbgZ3x}9Ixs~n**hI1EQ6<+(W~$|~DqD+bsuc7p%|-FWgQ~zI0$|P$W{NoYL}D?6>3bPQ?feQyJ%d{><~SCQPB~J6XgiQcz2Fgxc_F3r@+JHG->xRmVzsT-QWV=0&87=|S-HlBy?940qU{QJL7v-J5X*-Ei>Bp73^DK2pfz|;(O6`3>68{{bYnO*C`ZNS(E^T%3cVp;zfvG$4ca7FExb)3X~Y0b{U6i#7!u1v?HQxYMjEmaaZew!q7v}-D;Ssx!%r$_W`2x3&;`Kwi*J=3$%qpf^W(Ag%!Xh=K&%5&R6bcBC-JUBZhah?&ElIBH<wjLZ!fj{vI9LQ4K;s`erw0phB<JFVlyjPqw9;tKS~GCw=ELC<u~ysZD~mA5pD5@rrpZFH_v)(?&(J%ff$yTa<nK0YcN&z7O-&8jEm%=VdREn63x&PQo3F;`#21|$PS~`>#7P{0%}syOrafs`W`hLvq7g9qbaiOPE-rDWm+VrfRq~u&VcN^A|b96V6M^_S^3{MC$=V7C2TR=azH3ZnVo)-P02!usVxUtnQIIRYWBN#NXIxNP!KI|1lVj7R-VJB7SVZDCia@44}yM_bMjTTv>kCR)}A{7hy&eeSb9KdEE7N7MbVeVz1|UZm>ecxau6!&IT(`>evEQ)xYK6>cyKbMTdUo!zpD{AgKIqbcBpv3>%0@PC0M-8e++#96KBLDR9DNwwtw@g?p{*-w<NEA8+Rszf7kznZWr_OvTN3Jsyz9?@K;*CP)B|0xnMZQ+1&hSHMzQuz88v~5qlwASdHat|A*s8{%}IaVL*(dJR-Oj0<X{)L@@p-%(JrF$1+Kl?KgDJyo&F(Gb`}nA^wR6I4eZ0Wc?7|*a)fU5D4u9s{=!btY_{B;)FId61BUb^87Mn979AAbWTV<D-^L9U91+tf(s^`vBvz3aF0(fhkhfagNzyIf@dHtDwNkto;as4`YDOni__92N40@jw%n#Nl5R-z94130>5-KyA#EfegWD!4Q)}0zV=o&T@q2BGDTQaH5|nV9A`bGQN%I}hzT}le-$T@X<s7ABKpihlD;2spKUXrB=fA4Y+|Gq6Je~pbE2TX9tED`SL({w#kUUOIo_Lroc5ISqE_2-3ZpC@QYc2lyq@8u$zg8a!*HnT#JFo?*?bs;l6jy!^fv)QirCeg{%i$yAl)6_%kU~Y~PEpR585gKSm$kSwz_0MSWJPdgOnR1wkepFsqps&6F20eL;Y%;c6h#bTTEqN`kCIN~_xWuVzJ7U<irJV>cD$)wKD_KBq*@HX>$IuyyJUufp9&>Lr!sATXDl_8JliF|@lZsPwH|gU(<=iHY&>NHf<8>!18FQ`U@5*8cM09r#TZ^rv3To?MSX+^{=kG+7+sg(2v}&qZC^`APiAg+i`8Vx^C5Uh_AZOJqTP18qs+R}^5OFc%7U#rp7^`l1xwzsgrqyj{%&6HDXh~wxzcrl0j`oUMMPc$_A+x~F(WeTOTn1dq&<5m1}bNJ@E;>+wviITp1`azL{gWY_&B<V-6G}cS%k=5xyR|I-Qo_U40}wBI)dFz^={qVkSa4^i$ofdfV=k55sPOSK&WOA)6a+^zP;0$-09B6T^_1J`K_&8-4quwRHN6NACpUzU%<d@X=j)5h)g(<Gg_!SE(@9m{x;cL6j_F6Y{iSPxgnYF{L6<NbX<K1M575rkmrVmPqfKRA?j}sJk@H|%_=DUVS`(kRXNhaO72A4A%wO{+SrIK@^aPvpXQj=4idF<^!qiIO-FtC{0i-jKJu&5XA6%>KxP|{m#Os3e*^amWauD%Fsd6vXr;DCGT2^;iN<gf>gTBBB!GFhN4}*P#uZ#3CL-vPryv%!p1*Sp0!5PnQf-Z7phK*Q+0#Vsq5zPJVJ?e%BXCwDN~-*a=j31+grMuoP*sW~I~<y6xFaU<>U$LG8%iCij?gR+KF32bwf32<4DOM5t{$A*IAzj~CZJL%S!ZCZS%QtBmHUg2t2PFxcxAU*a~PU}l2Z=_8PlBDLg)IXdkjaG%nyuE$_O*SGZ*}eb^*P_@887_aN?(aghp1~IWReXsFF=9*mT9DVL}SP2#0hr1d#bZ9#?b8!mH|iN8`JnN)HT7cd7VGoR^^-N#({fGRh~odc%s&u7#Kji1B66@TK87#RJKXiKqf0fh)q^T%}4ovjZdt+JO;y>Vc4D%q=pBYwS=nuLH!1K~Lic8F_r&OiO+Keuz33oL@VZjDJp75QL>>H<4`%U<2Vye_%PrCZYWaU53wh)&K$hih^CWlzcw12eK7U<7s6`$9xVF^>dwEr7Bot!Mk};)N9@=uirv($2icN?Z|-<c?(m8`LP?0|E-AQeX&7&LA(A!II#W{q1jS}>u=$nfZ`t9OW$9DIfYSae!$U%Vm3(1bBXfl7J--*UCX=O=^oZ5IzC@*=twMv${!$H7{dOGf)%e1NP!PUpZ?JHVkxQyl1%vIQ+2!Iq$||n&G}ZCIs)65k@h{*;V9NBZeF|-#v7<BNmvphW>>+X{Sd$)SUKtHimNd*c+jAssf$<~=Z{rqdvfbe(ea?vpy!DBp>bwBUyI-i^uG>v$^iv^y?>-gjSFcBX@j5H<DRl#yz$sfOwY#5l|3!IYScoBl30(tk5qopP;_c}4QP&!vWYc)hJu<7g-BE+^NF(x-?YInAyPFC(6zteS(6rfizVwEMDTEl`U^^&+M(898yx5eu$^%HdqxpyRrV&|uKLGW)1oW<6r+XBw#__an;tQ$ID9GwwF5*kd^kxqU@h%?bx^T0zC(_tLCA}oOVcLjB4E;<ERT=2%%JMg4|G^)OhSOV&`k(g_nl(o$`H8QL3c;Nac8>t;HgkwH6vy2En_qmi{fX!XGmwlRF#EHC>>HO(0fCx#}|Vm<SOYsL;00>s2$iiA@N6%qKNYrzxF;AK_7!g?~kw)o5gxuHI?f-4OR%gG*1JWI^VeZRq^Cv^JbnQibIHID{W8C-9Fi1Lh;Srx*e}PJSnZno?fOTrgh2J9=<G@3#k^{&%PMvGJGuf8cG0?>+~X(NO@odQ+ya=8p+PQz_BP8&GgZOpZg1a9k%m6i8*K;d(kUg%o8)_o{9BH>q3?EpO<1vS6|nqn8}0iJ6VG<<OGb>2+;p!tq_~HLXK!id)*K-Uo}y*FrW&OSrAs6|GF7S&YQiLs!io4NrFXE^*Yu;))l+vQ!on#DT92hhuW{MfiCU)=sI^2rWlurpC*bbG3WFy&fpBZooLo5#rv@)f<r2#oR&#00b98piZ}10H?o839xyd@81c}XqSkK)R{_UiU4UwZ-UAkTNWCi4h|n351%`>dlszoXzU_Pm^PJh@3B}(%uE);}3AITU+#UBlcoTe>g(BnGC^8~LjJ8CYu*aN_R4_rA8Letgmozt!k$p9|X5Kmd?N}hy>u}vMFpTNlPN{5w#)i&6=}SwJg>-Jiw4^eQM1#<2NN%Gb4S@L>E@e@xw_Du`yjlFWm;sp0eLt{fG=ePNwLV0IREr08L}h<0_CgAUsUh6j0q6D=Gt2piI?l123A4&i**@=!u*B_VdM&+Hc+7$zbx;hm0;?H-Zka<Mjco&+yB$5I^-#t5e=l%`vy^M;{i9Vdu%VDA00a*J^ZpGsOEx*8MhRT!w{UiUnCW5+&+p>t_<W^DdR$ZOjFak`1%dcjuei)%7@jT*Md1l%(tWAKRMll3dTg}T&lk#l0(@^|%m;&X;4LI%V>)@RTuDw5?tvGNx7x?(2QTI~#!4!t3;_w(?h?UsC8vl=%{0CBUp$K*$I!w7s&Gzplf?=4SgBR<s?<WeyL{%LY2{iBlgRwC6%-fa&%Y8+LW?}pvkw_nPxe7m+eaMr9tcVLfQ4o-GZUs(g^R0_vqr*m83Dw+Uh%;=cm9pR^h)Pp=VXoX{2zcAfvfvy!poWYz(iD`=DI=wyfS@B3S9snhf2I#N5i+qM_hGtcjg3B`5VITrHvzF-=@I8mzTB%u}IMX7gJG>04*M2JT6O_ZmM`DSLVDZ5h+BMBZ47|b&v95wT$#A?WQ{f>Bz|TXVel(`q?ZKWoK6KWnxoD#ckr@XruV$Hw`5^apKp(wcVDL>k&E0qntzU&T?Z+I@`!(&ANT@q|jkZsz&hQO2xYAL55&ZvI~vIgwPNUgke0a@!Mf6*WrvsJ$&V$F)H3&s;_<8z45?&$oL1P#B>u)X6R%)YZncRgWL1>xXe7eMTJsn5amh*x_diFtHo}Ou>++`oR&kEfqAb&&B1w3WajP>;zB|+RKtwF`gw3Gh>in2SUQgbp&xsk4Wz)3ESWweje*2IJg1Z30xx-z_}Ixm_@=_2!E;Im$};ewDrsYjnMOE-lhF=wE>;a!rUb+};=gCIBpPQhu;GS2-tnXur}!R@CVuQ`OwShZvNyI+Jp>MG-u2K1&P@_)RtWg=@n;ZsUdrH;du9^NElxKomKCbyxok%cYvAEuSz3_kWODXc<73vQz@tpZ2kAg`1eJg_o^P1%1;JuQ*O#3`jdmQ!N{p|U<-Y5#VH}0wROJdR+cRNu>?%@^o2e}mc*|<*DiqO%l^t`rSOK|V`|-2iGO6_mc$6gzo;8vUfPqFTh!4hjVD{3uMpXN1v1^kLzT|(j@bG-bb`tp>R<=VElRMx9hOhos&ucT6xgJv0TvieSJ@uC}Fl2$x4w!YH)nJ9>0*GG|zdI)&^Z-rZ!j}-75+(rPeaFcQH<fAFV$BPod2OgZ>Teo1)?lk)PREsg7}&V}oQ!I;Vb2At>`)GwL#A1VE<Q#>m`VqQ>NeG_X=`S|KsI$S2dQJZJTaP0_?F@LslrxM;3?gq&s?9I$O1tIxf2=bTZGsqFGRmFjBq5_BP`MqiLe2x53sUlph6A)@!%nVn0*sIXsos`49b<kAPj@jTZ26UQ4@KyY>AGo<ZCRW{ymfH_S&?-q+D24chKpcQQ_JMCz_P}EUQmH&DcI1I!mt{W)Z8;b6V=MiqRbyEVxc>Csk~-D+b*_>xzkdj?Z$%06KAC0mZCuOGktQ=&b8BivUe4fCnIP&u66r0S{N%VAbH<gG>}<m5+C4!v&pWVFy$jVWZDrF<Vun!Lu3me~-@310q1W)PH-~K+Jh&=)fe1xuNTfKFRw(`RE;*<Rx<ZA<*JRe)+g1=pgQrqoxy6o%V?x?u5gdxANJy-t9YzrL7HES0ac!KQjbmY1n~S%^-SF8$@ou(2mbBhhHR6)}s&S8T4fH_`(;<Dz)wr5tn~9l0;8~cSOR7I9E!TYerm6i9(Gic7f9q^+(e(|82bY%<fZBV(S1q8qkA&&tn{dO3<Rc5iNNf=6sVkwr(ZdI9cY<*_a(MW+Fbfxjp<NIC7;A>i!5YfepCtMBO);Fy5bwih#?ccelqepE89?MFpHTJ~$15M}M&E(xhqnCe1ibplW+Kq8__6+@Kf2eO)OWH9g{c4f!j6?6KS&zKNeX<VD2KLppfRfkCKNaitUiFZibC;3G>4WCg)izS+587nQW^=EDrc-Si)<AdC>#2QbHpwUj8rWrhQK`Vd^wKM@J0j8w6kF6_5hnj8itw41k!xq5}adlmouG0GmeLqEHrIj9vuO7(LCu46U99A#d1%-->v4#cL2uL91?8~`Z8tOo!ggr*Ka4i9YA=H3SV7KkT|THvEYA=V`TF)eL~#f?9@$y8;(shLg{tDxydA*7P_r%kYwPax-p-A1}ygAzj;Z3@tQ^#qM(sVuwpBT=VMwJaw0T#$7)l>}vjs3T@-RUOcv3(XK(fx8SY9Yn0vA!cXV#WO~5FhW5-52r8p9fwIyLtRZWn-0U0ch@S^Gw6xekRVF5I0jj*g<S>mgxzLXB8e#S@vnlN{F^Vktxu|L@XBMJAA`ULN9em?y*i=8&c5b_GAi2wtCb-^%oNFrAm)R`cI>VFy3M`T4lgGRRK%$rx?*aYbR^^}ox58%ck1GzJ$3FJZx~juhN|2vpr~~d@w58()I>2h5&!XlmIqCWak)@@nyhwBvkYy!e-<KQz=r=^hyHVc7!wi3WX8A1`h5wUj3c!P5{M-5MzOpm<b0@zi!dkU6t;zy3o>C~Rv?N7h#645hznvG{J!s2(c0NUP!(2aW`Y|fM4i<Xsb-7)BwKQOaSP3$QNjxeu&N+%Nf~_pn%r*?heXnrQ&?dGLavZBRM%NO?z8HH#g75#A}TeR)D$%SG<Q6v<VF|Dp^V$N5yK;>wkEQiOEMbVBUI>FG$AH*YBNhgM9u<MzVi_6TGtqGgP=#@TIkE<m1yJ}uqdO4rc}tmz{m_xu+?ch62~|dmE!=ZZ=fS-?uOA1#tS#f3jH)1P}YF$Liv`7fge~#L?v^Xj*+N5tdiok{F(32F*unvoOpFW46K1*xTQjj(sMrWExPauupZ=x$qFEh1{hz_WHL)z$^jq>r!V^n?XH@nQ?3MKyb?hz5aqkgSMQd}os;n-i-WsNS))p~a@e*$AdV&_DX43IP%VMys#y4_E8WBAD4=i#zu~~pFM_QFtbKs{rZGW$;`-~*-_Vq<Svm=fqb%s=eDVtxzB;%f$4e4j(c5HzP?gnF2NY#e+7T7g#2m2S(+j8+hmNXq*Egk7HN-VCRRCPe%4WK#?8;eZfLc7@E83XX&^PD!ciTxv_UY>0Ls-2)b_nAN{#O0E*u5w>F^ZEkL>vNmBG~1e;dK~^oUi^nb4IStL`3R=GM)bprQ#N4d$2KMkPVY6TrJ$xroiW3*w0a5gz5w!A3HAvu`9bnVC@=|K6%y(-GW)5T5!YcK%r%mQ)=4(@N0U|KO6STw~V3dxU;Ew$;^Q~);b}C#SHlJ6aO-N<8<%w{d&Dz&hIDPq5`M0S8b&zQw9iRjaqZdPSp$`ZTXGho_o-;_Izoeu{oq;o;NKRfGJ$GEF}-PV(Wq#`M?N+V;V>kumaQe#cnsTFYUE8n3W7G|8#Q$2nfQ`Wy`6ej6BhT1moAhATWS>z2)+^+;CFVN$oB6#j4ylt|a}Ngf<=F<HY=7mkBJmLe@0fLQ)OJw5;T6$-GdeAE`g8#-BO%&uDcd!Ne<R^S`3V+Md)sd|1Kn#M#C&og7bjPcxo&KXC?Gu!GGm@@&0uHJnxAfB?O~DPRwOub8|SLBPgOW63kosXLd`jvQF<pHs#uJJ?OtKa~(qWXxu)knaG)>K>p*GBLYNAI}gkBP*1(3G1gGJ)&4oF_S)Nrr9_V^u#8`op)l70B=F2<MQ-$baFqI)iDS0f3fMdi41};_n$Rt6n+)|HGTg?PaHAdY>_P8xgF-O((YW<sPePCHdW)`lmnxDGz`v$&uoM9um*Z3hnfx{Gpf4AKf`j*zq`M<oJcqtdmI|!u3(Y)b-L42j;=?RRJC>Hky9$p<o3wAHoAp^gO--<HVGtg#5XsQV25kA>Kx9Kv*VLqYMw>@3=A&8!+5(yIgsmg4c@}jlXztxMog{k6s7HWAMTcXM~T9KsL4107nZ-Vjmw-y59l`o^8Bs$NHHttfz%Rfe<vsdG3Za7a9u@UK~@cI`tWcz2NEQzAkT0>(h&~2v5K~LEwd=$!U;W4oDH>@>pt=WmRTmmjhKy5V*JniZ^SG%(bbP9n(^{yR4tqvuLMR2PnQ&4|I18!pP$*WfU%%6px%xsz4#pfGXhJcczS@%G-+;FPztozK0k^FQ?M1_Z*?cjBgXg?A)+vWGw2ZP*8vNka2?zM;{nS7qStp`&dnN*hxYhuGymX7a?pz1zVy2J65Gu6z}Gp=>%Wif&!<<E97}O`tLWM0%VC8VR_GGFm1!_JQ8Sb%&opsXU;Tfd^iQT}*QGw8BK8sbgefU7xo0H-1@Y6_dy<@pVkd<dYHdtzKLJPC`Mg#i`0^V>c%eP4r|BsDin#>b2q#2iK!~;;NACav43d%&6d$-=Y%$GUcIrW0#t-8Q4?s!`I6<lQz#kRVa2g(rP~(Lhe$e@PRu#ZTR)D17u)tpSJr8@HDaMz2_AIS7^y}64^60k9UB3CRcb&HPKM#o|g(}6J9a^&6-Q?X$D;GQ{vGQ;$&t7@3>v5!zIaA(d`&2viK7Y6RUR=t@Ug?MLyPYX6&;IU7p(sfaS-Dm&52bt<-mA~Mg?aQP*wB^Qy@4>DI~P-w%$Fm5#nz;GzAsar?0kOs!&~cTKF8SUH?an4cnO;QA}MxCZ~avsHIC9!<J$4alBt8eOWfz|auYeEcuD0eFQ;ww;l6d7g4IoeTjeAON|EnzU%fLj@wR^C1_^Dedw&jYaKi+&w-(Muqp!p>*A<2iK4klrl$nA98%O}*zrIq*R;!gUCD2Uaw{j_Fis&<CTV%>;0|!nBoUP({)@^GXp0xvG+l3`8fkG0U8HY((S{4tm)VsxE2V@i=!7bf-PObtdJZ_aPx6AHwZZXAjM5`CtN)cV`4$ua9HeLY8G||K{YM>STC{mDk{@vz~7*Im(Zx9WZO?b(N0R>D;NwrHV6>_`49;I`sr<Hh1p4_HZNjs;Vu9QkmMOtYaHCGI9tpwXhly*sGE?4IO%g?&Gl&6o!Gd&S_eiXBk>N7Wq%-!di3<*l)t5y(z6wrcU1Z3ledz}+V#*GU$Vzj=HGJB2#$t;ws@5G)Yny4`hg}WL~Bb}5(?Pc9t@$6R2Gb1QQ5ZGkd4zK8=a_}dnKM)jsc7|n3ul))-$=C!0JKbHc-espLAP*-<zB<?hWt|BEg|er!t@yKdZM_y>UA<CzEB5IB)tGuUV_IF~+ueIBwsmD|3?M<k1m|OfbK-;nn;E8L0DvGk>2^P<?d4)6OlqFY^{~I4_GtA^7Ql!NvV*Vw;c-2@%&j<ot(t-zitFy=EH(GrO1o@m3P?__8NYkRa^^tryUyQfYpcIUrq$}e!QYU%)2}yUcFPhg(ES4u9ykU&U~_jSYNO_dqFCG)l=Rpj5C}yry^mp^i26)kB#zZKZESjSyYpp@sDujiJHKA`yw0nh_v$*Uugw+L>S@odrkL8?eXXwX=hqs$uHEBnKhytOvBn+#YHRm@sdv5mk8Rfes$SRO>D95m9i=nGW-Wz<nBc(&TnDmN3xXqQr!e+Aw8^oRv`gz-OeV20EhMx;dkA|D^Al6TbXJZDf}ltw5@8?J8j6!#u4pe{Bw!c-*xoRCxmvO%?k$QXR%T3nbx&|4W1)I(^pY!{e=)}HyC-%eaeii1sHs8`QDk>f{cBq-cve(MBnpXAR3)t85c&B1UdI{*CG^Ov^|jWM-S41SDAo&0G^00HgEg0qI}fB^r-NR=o%kY0ud~_C-mX@CL%iu-sXb;3Piix^{@>3Q--~F`e@SjJ#n{g6J$ceekZZlVn^Mq%9_i9^{Mc`nBeaBMrb?Aj?T&b|Sl>t&(#4XQKv!*;I4leZ@hs;>Ga6?O=i0X#&u&Kk(my}yttb{T<fSjpbe#8S#<QEs>FRxt>Y2;Q=uPL^<NxjEI>s7~W?KAl9a{~j<5*6n*K*lk8GJQ1(|PueT6Fid?lDX$Kr4Y<?skBAhMegF(qsln&<30y?i)P?ijmFcE-KUG0ZB2_EH6n#Hk^50jjs16<!rp#d+}@??`Jo)_j-2Sq_@JT^EruO9A*QyF<=Gek>&iJH|_0Qb}XJXdSh{|7@j}1`160`*30!R?jj{Fe@aqomXy@ra{i0q&-AxiH*48$XEWaN*K6yg_Rdb$=d{K1TW5K8Hx{)Xt=0Nx?ILPT>%}&6c(dE4aqgNU4r#gPSj`c~nxpM$rZ#)sb#0}-Crhh#*AxG|nr2)reg-hd<?D85wyZClBK1zHvF0)g6dtd?d-e1&*4-;&(Y&@;WM|WNvuC|RWbu`h_)PF3wMw1S_7<Y;?Jiu!JN_btRJ_%(^BvnaQ;uqvi`=BkS<{0#T{<RDu2aLvO|9)XnXpS|>{dt?n5)nZZ8Q>nESCT4l|;iZIihF}DTOIJbZiktP92T1Q|a?Kx_OvN`HU8+Z4>jC4xAb@zFl-)(xtp?7q1|v^wQ~|RP=gahh1A_y)^Tne?#jfZ?@SinVG3#?y<8HSN3KkgTjNm)7u;o7A)=w6b76)fj|k01Pn+)AHT-haauoym3;z%0;c6PO+=LJm0=>aRO{|itUF!1UFof!FV&vs;qG;{wt60YjW6!J>MrL@b?!P3{|%HVtfaTeH6s!LAOMp<02mgKN5tV^JRXq<)Aj>lkz4^m=fR00sCVP*AG7%Wna@ihI}$)SoPkDCtGIEKR2ZhxQ158YGi~t8QloVa@B^gP*SB=ce7&6!wdn4we%<`Crc3_C!nzy&d+-aheTQp6HIL!aCwueq34~cQ;N&h1V4ZM=ZJ22<6jkbmmgA#N`HBc>uH(zhBgL#xB*{4PQI9_o)CE<ut=N=g?b2)l8M=nG{?hsLV}PlpQhrUWy(_Lgw)HE56LJT^a&JE?v7BmW#30-Y?az^*l%dVoQttMmkJ-`D_NhvoP5c0?2}o3OEAN7t@b37Mf+hyfW+1Jx!EiQAnR{Tz>aCg1?o2BO%={D4x%^>WX@pX<WQ0&u>E;kATb-Sl0s7UvkNdobzpKRJE>t?!m_8eB#m(UklHS$E4Glp`;!@BJQ`57v*jou9m4GCZ*?}|19(nsSRBUC~<4U=$aL4jH7EJX*1D;jQHY*DK$7S^56HhrgSyfCB7I;awW)C|8WiT#|-QXN<>KaRb$+^^>g8wL*x1vEPwK=ld(ixCuHSUnu{0k(2l|im8ohso)8<<H?3c3dkojRu=G_*(6ks?%~TbQ6%G5*8o%oS4Y2l)82A-%C&xy)q?%_j<=i=(WB4)#yJzYsC*Q}N6W(g6J0-9!rQR;F*YoDtiq!$m1n@CYVW{Q79Mqp`VCUw#R+shx%NtzD!Fkal^=qvh<d{9J@IjPuUR<I5aE9m5AgvCJw;j)k>-;j`pTnIFgXGU&8J8XheN#{pw+MJ<v+5#R`I@WJwBewva2H&=3tgO+aBkyw5Q^JektPdV;Sw!-lz`B9#o_VH0Z)r%sw3)*3s2}=?3{TR{VmHUW1A}$Lcz3UaI)KlS>8B_dB%u<{n07|SB_`nnDEmh5gyr*L3I@3T5LFp)F8j5FSjBNFy6E*N#X!3@+LCT^;G}==TWDtXc{nrOjb1n^m;o-*WDUJX{iPAjg=Y;$8X@XyfK7#dM)Zu!j7p+`M(Gi1fV~lkU_V7DL8Fe7h@b12wNtT2gHv`c-G)7EPstv@VugzEh2)nf8dP&Ckg^gf2(AV=3WMCuKo7dx(-c)h^PHw|9J_TAPI(d53h3M}k5E3*y33L@u-jepE{o3ZoD22#UY3>$5R&U*KM>H9d1rg_JK%ZsAG%r=x5zf$i2i&5e)4ls%H1y>-)3jjCxae>r3{LlR*pvJ}L&MxTvg_wX1hNXqX}7hYhC-d=MWat9;j#0pbxcIP<2nL^0L*Zylf<7<zpZJ-hGG*p4A1-2@OCKk`beQRg^)XKJPl(7<E$7~82Qc;`3CD4r4K3^jnbyike1n;1oBO}6DF|UF*KwODqx-O-8l?R>3tj|w7;I^zkR)ud#ODLy1yTij&V|+U$5M;6D)_)OTr_$ppIFs<Y{dLNx#vFVKT7YX4dH0AgXv2<Xz`<z&sR&#cUail^B^mDmd}!%`I6FzUZxQnxSsu)&x#zO94GNv?rke<amAgrBR0(5&$Cj#N))*?m=3@i;r&c>tj8-w3{CWDZ_Ds5A2E2kJ$E%H(cEwC{ywl^0P@`l_iSZn7Bdk#-Mz;Xpq^qerA)ICqs|gwqdSS55J_@M89`aNCJw`YlL|yQT80^g*zIc&@Y5!H6F%YUmtjTm=WkEHJ2gPbz+95*!DG5<%*zX%WeoWhWSbkjKZT0T0+g%;rA)RjDDfMChgR0q48;}myW+U<FkMrMpL79I|khk0C{zqqu`01j)a{g_YyG5jj<y45qac^+)WXd>w0^Jdi$)LeDaEijJ(wUfT9BczX;|-hhX_IRa&<@x`$Kh_7uYQP9((SW~P1xIqh+uIH&ho!Dx5<_w`KKA}yO36^LA9XpA1bK*CwV3I@(0ezbgVPX8pNFKK~ZaAeGEF2b-?L(~%CN`^HAYr!O7iy1x$Ofb@HWjqR%aIg?3N<NW<dtVZ2VV#BxPo(_(<aem^31{aj6#yC<*f>7nZN!&BYIaS1^Bx&fAIS+WDd+@8c(dB(+n*FZ2geNCmuFe$q7un=ndHWEU1+vfQ?lBLwUts8Bbi18Zqx)n|GXmi3>f^EsvG@Dqp}#(q`G4370V?%N@<qI?|`Mrm)C+N7`cYcXE-w3w?*i@D0ZGZCq}tqDd|!fzlbYDka0>uHr}DeH~HwlU~GJMmXMa`PlgFY=x^A6b^D?y-mO`EycBVw9;vA1scg`wvU~4|b{&@POl3$rX6(S0acQ5?>ht61Q~>ER;t_^kw3+TSxON3Ll>`sFViXdHN6vJbSz(;6O0?J00I-J>tw7(WxX-limM(aK!W{Ca&h#tl*I^jZP=E|fzZH2h3VENYkAa+n9Ev2br_?dXTh=ldxBiAd*E2oCWsk}5AY_%Fet0R(VR$WL_mq+Li6jNvJ1?8z^42)RB|ndvGp)j~$b`+vWx5gAk|99|Zw%|O8R*x1fY|^PmbF!xJ-IXVVyULFMvP<J9wNkLjY##kE$|^=2qCGXuv~I$kv5ab^n0Anq|}7Z+gPFmRi4+{jz5;zKfuYU>9@Wp2#JB)FXS_2r%#`)%NmH)FjOuT{mOWVklA<a=)CBu_|$$_=(=Ucje65LRL*D!Oa2rhWl6x-nDcI!$34~)fO$Nq);LCKWLXoOr3Bl5cM*XYsCf9N1fD=7(k^N-Q*pW~z4iupJZq3rMW}m+@}R=5CJzy;CUXC9YpaM5dRA{?i9j>qSrLicB%axaDJisQ4P+pN{knz-(cY5QNDhXAsIGnZr+_9w(dI+&JS3V%3)+)w1y;LhV_7byBt})O$|b4-os{LENo=mOk(%*TTy#fy1o0Ie%5phMw}UM2c>)POFyB>N9-yM7-gR;wbU>6y`PW!R^0vA+*t0Hw@VZX$gqCoy{&HekLtLxtBjkYYB{&n`NHpt*l-S#=LJP=+#oZ`?26iyTjd?E)xB&bED(ooqyo3`IAAydO$~usod^)f2Nfiuy=v6q`yzWSS!R@K6=F&WpJ#N=&$?X^sy?1!tY6hH?A86Ykp%P$sA`x3{X%O~$!*ag=#`bj;YeSDlgAPuWs1Vwg3aBCJHfmHx?ATHU54??eB`(m}iJx-h5)<aqm7V+tIm1D>0p{8x`_j-Ex{(mbwVIu;;J#sTp}>Cz+8^k@z#EWyYtJs@t@cj@4WX0T|ISknEdMYIWyJ%=5j2zrh-R07tpOlqi7K52)*4c@Y_64~7KJ&GruPFx9o$iDK#@Ic=Ch89SMq@HhX1m%*I-mCnT1A1*B}^^pw7W^C$czzpvCd^dyZ|&nNI}DsMSCq{BAu$90`E#KMd5^$}skgnNm|Hy>Ye_N6wf9GcW&H2@F4d_V}Z*U%3!5T45nQpE2>7R(by?Swc7ZohbS~_Ri{!X<Ri68;{rwq}OUqAl=I+L0DSJQr7#L%?Lw7M;I%cV;bN>kn&b58`v#pSQ5~mfeaEp7@WT;wIfZ+HLUGO#xFb%Wg%GpldW<kh7n#JbX~V%YhrHxjVt2aDpvqcn-cl{@J$VOHNqDy4$Hro>&Yw|{FZYqV0Q5=q$=`tL&>o`^A5qApoK(XDgWi@wYq9f9)^X~LV?H3twKOpbA=(GSjH`mzIrSHAhffT2+`0w71-{xzerYE!3|};B7VUBV=LI#cEWU!qsQnG3NZYsG~y?kIhR(=E*1YoWpH1ZCm<7~WY8j~8U&%B9nCi!CG1vcQR@afH-Yqb1nFvE!HNjLYSf)a5^~$eASs(nKw745!m>8PCjSuTtWe$%QErX~9_ao#5E21YPpnTg;0I}7lj3;<M500n0O$(mj<b14{R5@w)0R+hH`KS@$9tcB!E{TkMl4nWa~mZ_(L*R!hk9vOA2h;An*=OpI^S>{5f*>+D4W-$KK2fkJ)_x2ZUSo4Sd=AF;Ms2)NB6(#6cy3zD0~R1UFFoH67=Cbj7h}zYcPQ#S4)%82L}p}V(4qWYhBA|#p@@!sqhP)L<LDD9*=q++@;OoOE?h}5>8Z(>Rw+gFXxppQL9zZl}4Q9UFnwRNxpsch5x<^1ksq4J-@?YCPK|Nu=-(!j&?~pw!|CZnQxPKvmMJXDIFUYZgXH87tPOk<Rc*cWsC+@)*1sU8C1AZK)<Wl0`r9=_sWh@H&GuI*{qA)DXUVRZHGM<dmT!!S9p9>h=3(QrZ#~cF>nV8nOGcB^MF<@-f|Pg;GU<sJ*#5?)@4tzNwx6cp%e4?p&lfC&rm>vR5T{&?b-wnhxXCdg+dnSD&|Kx8^uLTVsh`2Xc8Aobg>&PrBC(n&FX4nRmG>T>CV@jaG~IpNccu%pCI=BQ`AGo+m)ZbP8oQ!Fkc{8^ZKp}A@@@GQz%)NQ8yel&ISTJ3P-6wdFaaTv-{?+w*=EB`X5zhQbHU@-C9Eve29d!;~)xV%I*NWAWawd9-<()fU364%v$=%DEb#{Z>ppH|JgI#1oW?FFgkzJB2=>CEt*cI{|}ryBud9><Jfuy>2q{4Oas0e4g1F5&>f+h7I!n^p-CQ(hb2AX<%+b<=1FWfAO}tU%#8y-&6Sl++mmb8Ic71TtGWn<(-dL9S(C{iLR!1I`o`pZ;GvT~CD8M0a<)b1M7~>xprWLMzLE0niwR;g8g095aF*D^QwyzSAzLtDz~nKXn^hBNA0xTxw>KS+c?{Sdi6NJBFauV{+h1eAO9H1$;ow3d4&kORnzv!3Hes8tr2Vn{Ei%!Ktn_5nP@*~5iFEpuJ{S@!5uY5bEa6OdANwuy3M78sJ8T02?7N(W|3uYUY?0@aE5)q9%7rL~i_BAR7~(zlEQk&$+}WTHm2t3&B)P6_BC8`uRR*jL2rt7^3w|;w1+Hu6#CQvony`p?=WfFcu%_;>10bX#U4&-Eg1OxQNRE|3LeHc`Il#<is+BF!JI%oDgGW`Ca|Np36RHdBvy1nGXSw);Mim1r7jHurpW-r5X2YM1C=rQS1_^hJCb)^-im6u#JQy<)_*eK$wQO#lfr=iDaB~($Cq|+<Bjyd+G!gTdy(hT#t;Afo@c1GiDjfaFF=fI3LnY*^_s6X5$4a{P6;Lny5wWtuB@P%<B5CSd9#wtPMEzXP*kL46M^2NiP~$if1tbv^mB~Tub;$|Woz}R%vO!0Ex=g^fpcVd}Thz32+`zxP?{OtnflFQsC(^Dhl8;4Z1HN%;lAlebzv7Gvz8*y`4SzjHwr9kVnKR?}D@PB|4FiDAm*CS4Jqe1>aqr8N0?RyF6{}&1Oa`MAAO~ji*|{(aB58TRt#z;ew|o;ov+8jZy^6RV9MXc4AI@bRuA#*^25?w-uynnzw^YHxg~e!)xAp6;&aKp4K_ZiO$VyE^J}B}!&0%oFwB$g|?mLJ<WFYmK)0+%jrMPhNQ^z?zalgK-)QNO6MC9(MdiGH08kz`CohvUQM3Of~0Il^8X3N8HO)B-dr5qBf`rILMw5oYz?2WerZT-b*b7h|9vEgM5=kWi(AKJzv*IBg9h^1YD-uTUYlnE|k3dO-=!jrzGHJo~nNII31i-a5l!I;f)3z&F6W8<I>sFc?@m{B5Lh{*omuV#>2;Vg7mWZYDX71aEr*Aq$p*wpU&ATwrdvRSBdEij%I?I8g`<lQ)x3;MR8O)uaFBDAS(LE|wgdvx$+<#}UrBy88cku{UMX(JdpZK`dKQ@~m&Y_L64ID}9-Cm|9c_=S$hj*jr(Yr=QenW=5!pb9ypmS_<mXWf&>0ZMr~UIx_e)FlC#f`40_)+|b4LDT(KiWsKZBh86X&?^fOA!U4Vz_jzEEi1a7lB8t!09FZBZ?&c;0z<O`5{beF{AmlEf!uPCfep4hfNf!9`12^($jKgkzjLM|N#~F_05Qt29ao#{shQX`CVx;X;_N8{fzUw{No(NR+8Xd_|Bd2mX{-tB^fncBh-w^eHT|}%O|4qiNvhI&jv~wcO=jvmjRytKT0&j+v3%6G$k_u-X-u00{5@xu4As!rhtKgZ6EE!CBWpf8I`NIxzrJh?;x(oOmS&SUUHWq$MMZ(ojHO`0+@B)fz$upq#7C$GupdGH?)%o*HKj<Stev%AW5cvJiByUC69btt!0DWwZsN&d*i#P0h$m$L_q7?{8o=qW`pp}RJzb6gf7%*@tq##vOhe&*8~M5@2i!>ckhI4k8bbk*u>)*BMLMf|rGQ?8`}-FWTgBtb4Pakjb%c{Q9RLTb#VbDjV#A3Z%N+P`Q4h*8ah`+&J-X?U;V1dTdR><yGJblQkweiGwNG0pNe6cPPAy|c<5#9D%Oh1$$Lum*Avh}a?d{Ty^eDf+9hsj+@VKZhI?F5sj5gIKKyJ`y%fq9Ru_l)>|LhPuQ=#z+6>H_{k_7>+{YN%~I(74;j2ohOOO$If&q76-N=hhU+xVKKw0At#XH_L7TtYfb+?`BxHrEz#O@I%2#S8cU&Ykd}^BVIvMKblZ*kaQ!tC=JGM$X58<1yN;s}YM{`64!om1h(Mb~Ef0*_@npVUvA}(XS_+Umn-Y^Bfn<079n9H?+SCN;}G!SR6=sfi)%*_L@|{WK>8Z2T<IMJy1+3t@$sQ!Ikq2DXYHN5`6VS&15z~y<s_Nf?QgOI0`A>c%xqCh>zb={L!_=zK?mF>>U(ohFy?J*X05XEM1Y%9m}{X6Zt8pRO)UjdxAp;f2*AIu%h1=qjvS_{EbJ~;il{=1cQomDGQ>ze5ryut^_PCKjhzsq1;o$5N5^$ZwolFC{>^#bF*Xn*<f%pQW@3_nFnMWTB}+p-(~xuagqkjA9p-6NPSUV{W7P7B;p!Nr;mR8O_t{->|8y#4i@gmOOC{xqCMt%^=2iSLQ&yuRK8<KOK?Gne`)E_uwV!~V6h&<aRp2PVV$H~5LKOsIEGkNu?vNbqPfnGv2Fp}Qz2X}g};sZ=>JIN9?N(Ob8=D(y206dijr=_o1Xa+V@~vkQMpdXv|DiVzeOP<mA{q7s6B8MYc^OM8v)AKmQVXG;!-Z!?)gHxb1PNRlK>AVmsp1?{fHhKY+2olfR<+X<1F1sOpcutYXn5+438QCy`88&DSw{SNB)b!BD0l%e6QJGj<CpYZANRc3Vu3}X7Q<LXR5@0Q}XLm-4!_05dFsXm&xkn5!Ix>BJ|GRzk4>k8UC9g9F!C{K7Qte9;`zO(;YzHIg14?0^GSL5!Vh&5hni8jto_ipuv%OR9rA4Q<ynqEhRUUFSbmkZ+u@TM<>x|%q<ZMn*WMRKp3Fw)0u~q!L+3_MHD2Cb)PN*ASp1KTD12OBG!N;A2`meUle!@@$}A&HG2>-2?|Ld;0Rpzw6;MmxBn4TLg<Y7k@r@X$!ENMrH$jH-|)aldM#<+OoKSti5+I*b8Yfq4`(ysYEZO6Yi0}gX%HW8b|-o)Deu+(f^H9c;$u}TY_wsSy-=dQin>dhN1oWB^*pfF1A6f_y(0w8H8zIcVc?zanob7|9Op0X#85rc;9909r9s-R!e~X>PD_1e<M2kQ-Y9<;x#Qr_O)aM{0x79NZ2HD9EJfK7!F?#2I&c<GUI^1(ceH~I(iIyqOk>O=h#Sz<-PE{13;LIdn!`;A&y2B&&G@64C~W?_KkBFLxP8jyyoAaa=?%cK#kB62fFffoVZUXr<TpQll?=7(sYw9dHw-N$-~gOaM)lG?1>8r!AHJ|hOLTuqSPpOpZka)X=TmD>-3yLOts}=T_kgI%KWb^0t>Md>d{Bsi6^b(go|!;XuN-G#5O>E}Fpz)2Q*z5x?~;Va$q|e>*TEfhbKT;i9Bgt5#77~Zn<avw#*XUZb=9;vNvAy-0-b$t5Yg6uaLfHl;T%VEUzJ`!>w|WTKo>()=6)~(kpXJDAMqE6seWkQJZO|8%cya*OX-Jf02*yJ=pj>wB;BorS=e>J10(qYp<0|{MUDyv#j7ra%}%B67TsWCLydVxg5AI}Oc6nn(kHrF3gKFhI<xnN9QBqd?Rtrb!H60zA&fvDin+2$5MQ}?7g#-wD&T{kejjQH!h9B@imf1gBPJS~S>)rbBOwZ!;oWi%bW;O>+p)<?Q<{$<N$f;njievsoAuOX-aRyOf9Qq2tWd?S=c)J-vGoCHN~F+JfC=|=ydw2Hh_qoHu>IK322`+jBwU4!Z=^MI1cg}a$0#CT)E#zAB{(2znNCGQlahj?Y=3{$^@s7WEZ1R8d`-90zjSd{+}gs9SI-doGTBuG=0~j(aPc6ehLdz6>ZeaI#a4=SfJYVUiXS{9so~OBKLZCe_D=|~X_u%>{r!%Z{aRlu(oOsvR`hCXHhG3|cPwV`36F1khTj_3JV2Io-x6$YQ%d!sq@ZVl6pNUVP-Xl+epva0hPCxdY2;4)&w9ICe}@&*)7)PVZ9l$$>Z$J7bKSj!jZ`LPRNW)|mAD7u@U;^fbN`SKIC*L#FZXT5G~KI+hBfhcH2U*jN8gx<t#$iSq|}S`o2+ke>Xl^e;hWE9jv%-*tK33*RA6EQ*E&$hr;sQSQGm>Z!TZR;vS<*%bWM0|66pvIEkU4AxR&)B1FnGcYkkf$_Ac*LikTAV%v8RVxKA#bf#nb|S_ZFyR&TdHC=?C&Mtrg#MVjoxb?xSnx#`#&C1;!CyBA_H@dL1dOW>;&`0?wf@x(Ax5`*lDWD^``!G(q;EZg|3MGI>RhnpvoSh>e}Fq0w}t1b1mT0GC)ADqiS^ET{I%Z0IR#1<l~7@0bARZ!&(F<{l`$Zv+oJWI3+CH+<-lN!g1224Y)bV*}0A=toP<<Kr+4&<@AljT8%iBafSN6_Y8Ks@X+i?TXi7OgsUADT2xYS&g+Pc+xxX~U6c;_SMn<q=ws&u5PAj^>rf{@E)D{=ruwR$IKw5fGL%ssQ>CY-Nd6fN*UI?p8+c;LGq!U{~bPZ6puJwSzTBwL}fVlk>bjuY4`CG;)?50hU~WoGlxGAH;OLS&k)!&kSnGrf_jKTvNOE&L|N4UBMsCcCUI8U+|kEXEQ^<9hifKj<G&}5<^yB#5t0$lxc6W*xW`H$dQe&)UH@9_l*`ZWEKCOu{yln3ffa2H)2W)MCr$|1s-t;^pSnQ%3hUP8+O-v6meaaPqOK#hV|#k00#Rbd-5V;pu}drZHRV~C3$p@VWrUALiWAOYe{l|Ud5#3fp(gL;5aR3>ONL?y{NA2tOm(Ny#%>XiE#VqRr!hXdFug2ae7YIpz)(yRQfIVDYCk4PJq8YG3Twy<bIv~A5JUsfFS5>_ee+5V_EM+_}EXT&iir6F9>SvS}BUiRg;>el^G&hrKEuXJP2_wzJ!#+s84%x8q)agNCyep#f6H1CX#N}3p5vVM})O_qSXL9*c0NIV#Xd+Ogl;-IZda4Ds?k@eEllnYpi+-M>JF~goWZ>Gqdx$y@=oY2=g6K>ueo_D~qBAL-y*W6VU+(dsqY&gQ>TGm(8GZc(KH}mj7Xpn8KrM^`-~VwVZ${6i3f2NWh{(4>+a5_Zic+1tZWl{TM^{j*{vO#EilZ+pa<e>Rx-KoqR`M_aiM-N)`0>%{A4l_+S9;5VwX?v1;A^QfzZ<VXl#DawhIiylg={goE)l44Mbi<HVFmc*-PwWotY>mJG(xfY_dp!KEDKF}&iE#s2^kH0hc244H4G;VP?fGeICBeoiugqks@7w|mKv{#n820{{EI$p6gXgDZoODzotBJ$i6ZpVZQLg{w!TH;=amCypU9tS;$^%ZDFpL1e$RZgy(uFLoz*cDTHH?Iy(8eVAcAa#Uvb1(<zm-kt7Fcl)`Pstc-{h}6WpHSj@WR-#F$sfy6wNBFN)r|<SdSMZL^#Y#hfq_g-U=Q(s*Wftg}Gd|8$5oQgF>q08#MSQpF1nr%(PnbD<g(Mhl!a+S3DLSS(4%)Zn8}8BjbNPmk6-CuPhb`sv@~vJc^&U&98__Uju7APC2z?43Y)3PtwloHAd&=va(X-^8o$JP92&c{hWuriHh>UAhjYMS@E}%(%zx8c&z*!v8oG*ZMAjI`(7TG{y{D)j=G;Do1*UK~~Cc5(183aX5gE>Rulab^B@_oQh9@7N(mVLuU$P1xg`#u_5>3hBjETW^HOattrn?={D(UCBC4s{8=q#T7D%JN*nQ^`{T)~26e+Vw=cFRjC1Oy130Dw~%Dt7j3_09Ko7`In>!U^AgXxEmomsDE$B_FL)P!N|TBy#RV?sarKf_*O%l*?toCp!@nKu{ywD_&<nUfIpBwVG2kOopHz+bPY`lBP|K8O`L~Rc5IRKK;iRf+&hb@p?QV>Qsn;s)bAh^l1rD)tUM)&ev|4{=jni(SLe{eaJrl<(d)iMVo=Wl++Pnvvzl+f7~L>)0_G6g%!zo$1&%ySX%^m4eNWo&7;=N}Hj)n}=K<NMkx@^{(f}+4TxH#{oB}itZpQzbn3{!Oj<X_{ZK=+%dZ(4%V@^|N@BnN)LxR{P<QS?b&V6`fCkeW^1NMDhRZ}rM9-in+@nmAwMd`;}L;`1hkWQw=Y>J{-rp%K=#%Z5!ntJsIN~Wn^2=raf8O8Q6eJ8SHMO3fZO*%H#Q><6(AP0mXZ?VWpk;G(mFT*hOO6!MM8Xvnzn#2zWPgF=?E>10n3GOL}?6L1dH*7mwH|(N==SvN}cP$98!QP`UJr_$B4ZVn^AA{Sy(fafQ{+@V@ng|vwK+Z{O$pKUM$j!g84d6fGv8`=o{nY#Nl^V@dG%P--_0#G$?kR41_OzhMWM)$^>Raj~JzSXG^dD5YD0B%ezgkTO@QPO+vAsy10?27{Vjl^5>eI<MMrRqfEuWTesUr1q+gt9w5MBQHK8Tb3V7G?BwfZ1@<@v!$hjgcM8nQ^+25#?z=~$&${|DnIf^hXb52Bp8A$QUuY|*TE;#2J);by3e7F`xhdF>57QHgUV^qVb8P&m)yDVk+$&SBkT7_$=fZhz9s?BuX3bXeX7-&%{XZAs7h(ju@lK^?n+Lc_F0Xucz$e999OyD!l>CzH0PHI?(x=(HjQGuw~Paf)u&W|gu$-Jp+PHrK0P#^$$~d^fZQ&=cnX&X~4B4!P>XR%Ni*W=QYETn6*Xh`DJn1j8<#6dGxVAI`-C%G+jCKjNPz%XK+^p3PSgSj{d>m1e?(QjTy~*J9}HKR7)%&nS!!B2OROZqt2iyI854aOHRvTpjaCM*|;~{kXlxo?o=_?m3$_%1E1D*NO|+#==GCNV=(lflbKP23=~xQpcz_)KZ(5MF+7UFzh$`#KXfKe6mK(rBVH+^cf^YdOh}Be*daP?84Zn4h$PjU33(#r`XzgU8IhJk%|eP-@vq#i`1ENe$cjie*!bnJ8q(?sz&{!8MME0@N?K~vFcpG86DY!g#%2usMXrrPyg#w&Q@gAgi{oNbaEi}pr`{lj8rKZ4da3cWX?ev0S7aMX4*g3WUNZNN<+73)keQtjupDTK+$EsGDkX?dP-<%(ed6G`W_k+-*NpB8{Cd6#Gi$TxiRwfz_>O_33PEDfWkFQv?RAO&r%vgqk3nx<@J|_HhdlTCXCA<;~tb&E6ye;SZ{L|$qtuoEBa*L)7CC6xC!{sdwQD`j`cKapD2CI>Hu`H&Lcb7jzkH{49R2El&O7bU@TI6=$%Vh*c5e*Ft*U=F@#mdaK?^}Q(Yy^o6%^GY2Xjc;t4hapLuy{$MK6kWXNFh0f~2}3WxDf?a0(>dq{IHU^8sA^;XFVLO}|JGV}{xkcx5`N?(xOUL<*Mnc=IBA-;__QTDrtFLdSNx$?XazVLl~>%fn&_h+t_qRdy(Zn0eky+8AHoLl4!%@_4iIfPxGnYo&sUWlJkHBDQXhnKak_ma<y0$Mh!(%5leWRgz%XXAbgDD!D-0yEf`vp~AeP_mM2%t{Ndyc~~C%+v7oev%+rHXZP)G!+7z)cRYoBD;zLTsM<Vk)r%;<z#|B>RdTk8&FQ9-3qt4<PY+mKnlC0b~e(7s-B3d*^ugJGDHAsjzPV$6YrP-dPBdZ?w^8Cqtu1KCB)6mwgB2dcgy>TG_W-C*Bd^^mVrDpmt-Laqgnrd%T8(tTSN9~4H?&wB)0piRfDc05gH$NdZWjX>Zf!NaBp$)+|(7LY>J(?1evv|VphU$ZG_WE<Ss-ZU6ZRj&<_$s^1OBU?}wsl@?9bCvgyBai&zko?Q_ci_Ey1nGe#|qQ>OU!{=;foZUy7D{I}v1OP0tS3eyI8NkT^XYQLb1JWsV3XM??B><XHT`xXfq9iS$&h9Q1jiV=-vem5eCi9u~i_`9BR;S^&3(Yc=9;ldN|_$@Vyb$zgZs4oUdR%;J-PST#??%;h-En$&QS}l{PEn8j;iq#lb#{#8y1P}g&zx#S1O8m?3b&sLwsATFou&8|kVtc>}kF(|0Z(w-3tWa(Z9h17CMohy4^lj;*MP4c>M@DcHYI1vK?JXr5rqL}-xjA<7#Sc$I4tKN8W}XyjE_efx8Ng(X&{?FRCOV319fdaA2WZ^F>VQFNbPh@i-Uof?eOEh?bZ*{gzeT$sRb$CZwRDVF!W8GBx}rtdgRGLlH?l(XWjv{34XrFMtqhtuPS?Tn&lN1R@Jv0xAlR`Uh;(p+dn^Nz-JV#&dQP%7_Td0I&UqAQhfPdXdf+ob`W;4Max(p%?u&qeU1bhhQdyIh<&^D}*1>cj=ILJQs!+<_$>>)IRf8=14gwe|DZ6a6FcPvFO%Uu!yiJJ76MR)J$r2jry|wx>p)N4*a!@eSVWYn%{=A=2>kjm7)a1Ayg5W+z6$Z5MjkJ88|JTfYDeE{NBqV9AvLL4kNeR2x@1Co#YY(L=NcHWk&_75uQ5aOb0*iKy78^2PhQpX5SC&kG+0P*{X7WmNRwmo5!nJS*bOl}eE9^`1op1)Hz3FdaZkB!oGDa&e>57N7k{2T{donAO-at0)Dh#hDSQz*K{=THx*|Ah_tjN%k%;aHY=1p@C-=W~oiWbt8B8gICf^NtZTFFy|CP7<p)U4R<yM{S9n`CC@Q1BC4nDXW-?7u@*8=@fE@1IqhbSHTT{|O%jvxu5^TBSY^YF>NfSf?{sA1b<E;^_}|1A~P9?u6w*b%p)?q1(5Fg-v~V-mpa<vkn_HDe=V)8h;2%#YyR!>{)Jp)HRzaGvAF21I9i8oxW+<7+B=q?Afx<j@o$tfO~MQmC3cbG|#zFY@3X6x?=mhmBwM3PFy@^#0L>F5}#v20;19?cjfE3`)jl##?9I-$;b%8OUq6MOYn2(2D_E+fZ11oN~Y^k9;(1>|DZS<y7|B2g04SbUr>nb&wFd%E~R*bXbxuA#fNOWYwLO!I3RvIUR6SmlJ0Vc$`xePtkctJ>AROA(Z%5eaynATgJ^AMx>5iu&QPpp-dWqmN+)!YWBB;dBBQ~bDF(`}^}&fqd6FAUP8}XK%IaQ(>SvdFd$-!S%uS!g-=nya3*uNV^43_ywb$kuN7ilZafxc9h_xqd>(AP{3Z)=fXFadyhxjLY5cV%6Q>g1AL@m>SVE$at>|8I7NrLPn$QnIsE#k*T2hg%(fUpV3D<w4MO)v`q;TY^k8};AjL<poD0tYh=e+>qD*Jr4l;<5<r*F6rF;Ca+}a7?HDGw@6#uYj-|<!Ok#A6HA-SQHA+P>d4zG*LS?zF+vxYWq}9&W8BCb?I^6G{}v58of><e<VXI8R;T?!VaUZpleOSfyym8xteK4*CA$OMeMw_mJj^hf#&A#qV_=oDErbP<pL9jmKqQfr{n~nL2}_dubFSopvN{<Ht&3l@)j5GTRh3Qca@TArs*<>o&d;v1$=bE*U;E7`zTfXZifO7VUl#dPUWiRCm0Zd@=pO&6AXOFf(KR8b?ut{5SCYg7Qk_wj1x)b^J#rbf&hNV3O{ZAsWN{=m3Xv98|xw}^JlclKeNUZA{{VZldP$LaZ4u&uzedBX#h~<LSPL&FN?;eVRL)R4u4qETOPZVd+e1>A{O^M2`pbQi@xtvCywt>`Vmi%ws~MR;%w##6V$-%>V}aj3&82FwkOy?17UIYLCB4_(qX3%=@dhx){VgT?^2boZXQ=x#>L4w<gQDtu_c0@>L#eo2=N)Vl=5q~HMQ(O9wY+-IsA__O8QJ$WNSdBdSyF+!$5D1LK=6zF|DKqYr9F8uqzvgAA<O;33WkGXP2_wg2O?aEtA}Q(C`9?^j+CytqR45^1~()hM4df0nykw%y+72kUU9?4%Qoyk}Zr-{D(LA8ROLP!rrfZt{m%=nGj-k`$YsU)CuJPqZU6-hJo~cvQ-i;1wW@8HOX$r+7wx8S7LdG>c$Wx_9rh_E;H}>xiyi)@*2XDfmuD6$;%vE<N8uW0%3mze@e2>6f^%(rfbltYbb?X`_xVYxP{f-@3%>LXYz*}a+&P@jbEWV%OL_4YNrrL6_~{T@C^Ia1eo`RvZkbnPIAXkz=-pnH+n_T@mkXdiXl{Lbs)mcNrWyXKykS%*j|kNXtcncs*o+IFx>{>Zz0P3$gZ9E4WNw@q0;VNV<eLRHdng$w(-Pm#_)hm(>Jw=^2Sc7Tvr}22OEEgZt}jED{^?%UuhI9jWl17i#ZZ|VsAkWu6(B0$jFNt-x$~T4jWxRth}&_G_Vyr4`F9W<+vNKT;&|cH%K7{cy?$iGF#{l!O52bQXp&}2-S;!Nr;Uyh|4>r1$#KGhrK5tI}g~0U~coXDJ0lZ?$N%+X&1$>41=XY?yvH^)LlU|ApHYOLI3YIb~a@HhBo~7xZH0!M522e-z+D!6#Ce5^{dXZBD89;WHew1DB@klo5r4&Xjs8|8zE5(nFEzS58>(2m#qe_$a%A7&S!b8;V`^1&@~so=$FkB*onfM9d!N0I$7Ttu)_i`T@m$lym*<=FwkeU39bPQNdWAdRay)vr0Iu{eUw{JeSoAL)pmEBxuFuxFB5vFqu(Mg4CVrTPpc$XFsr-NvPTxDyt+XS(?6w9ATc4pHcNdf@SFz_Au4_kxFwSnl!oM$d=^B{rtnk~Xi~`OXIV!l7KK(Z9hFDyuUG+1<QfNSEsr+H#K;bg7M=(j!yM@3?V<72>NBfMOPsO!;>>Bib$RAifc|_XN1c2)dhz5%C9F_u%kcF0bQ*glvi5+|=Gne(W60e%{9U;5uX@x&UlE-k07U(|SQ%|oN@XOl-NYR!G<yQykl>FDTrW4m`i&0BGR8L6p?JsqbaV*RZ(Rb1#>a81ZRyIt;55nI9bLj0to3JeC|DTdv0$ky6D&RogBq>%5#i%bs?vxn(M+4=AnWdrkix4W3TM~gU^sux7Yu7o=VMlWRAwdd`<tDwr?1S(DL@_D1qH#-&@L5nu!se#SzrMS!j$dfJSskwxw~{u?g;hDO>ErLL*E{n{gIzyemx|hE{bneDu2xTse?$EjPOw&=FGS4Q^Y0<I18vJLW3qzHU&bV)G8mly!IyA*yg1_>8~mSqULC-y+_srhO_dKN!jp8U=7RzdVHbVn|y_I1}Y2?5}JL!i!}0B``dr)XeqD3r~kT#y$tffYIdGRA@G`_62Pt3*Nf4FQPTDxD=rQJuR6@Xvp8|-JTxqOjbsxk>fszSg&g#cgk0PY?^$8&7#1H{N44Xz{wnEZ*3Po%lFdE{?Vk-sZ}xI_B#~9tByzEQ;u!#mTK#!8MF3vOtcu(7uOmtI_!ysC6e2K5M1Fv;v-%lA_U22Cz^ja`)sG<rHg}wGpkK?J9t%PM!RYny6%S`IUEZfkOf441-G$D%?JEde7O6wytWh?I7Tvj_(<~*R4j=s=OX={<L3*M3C@KK{hc;h}sG&kL%I^kCT>{XID%Ipk8sLSr0FP$`A?=r6F|5QMBS=V#dLZ^VO7#wKuRg}F7|4|jeVW{WZaXcs<+4=8B=&aI-2Pvz3IS8A>KhgXL*lF|D1|cT`aKfp2XUIV0FlZy&nBbLA?P4Im$$k48F(gcDGTB3-Gy{_-nct%D4ena?1%{`Z?9PGd}A_ZO#%bt!vJ9OK-335RM;7Ym<;kG@;<@eDc+f<y#604foB&zF_%6#D<)xJdZU(R!qlDL7jKXi@i}FR3=d%|s5tuADNY6pW9EabJR9cDY#jwMXwc|Nj`KIbFjoQZG@abiqS8#LAu3yi2+N1#NW1zjp~?nTXLg{R3dxi;a>+1)nh(5a-V^OjidhHTPEzFfmGUi5-|ijJQG&=6n_<37uJ@Tc(r`4kXBu9~fI_qI(`8reiPysy@(6d|xA1T?%JO%G9zLK^{FO!(Gs3H3yo}23#fV)2Eny`bS4PD_<?PNB;ydgiKr}7p6C5KlAXj_bExiagInZB6Ot3AR>pII1Vm*T#*2OXpwe>GX$j@>6u{8wE{zl7YZCt)WU|BYj{V8Z$-%ex<ioxT(aiB_WwL`I++|MLaudstmp;4@2ezNYYjwo~$x3K(*xJ5Hl_ZdY2ni-T1)TG0tjcW);cnill7Z9zT_EzMF1*SwwkkMzJcEn2GD)N-+`CgRfOO5u4qy{@y_nJ-}hFf(JWZ7Mp080i_haDn3HagPtKe+<zmPL7u9Q_EI3FFw$$g@aNv_}bF=`PbEy+YZ|!GZ>9C?pdl>^6jHC79w#sVlnKpmlj(CHlTyQAqr8xV4>&a865Ha~jFd^dvoPgmZ=P6c{LfE&P#y{r7UPFB=p?(ziqv5zx1X!{g<cfnNf}Dfuu3@>1$mz#>A*trjCeubK((!#J^oH;cxY8c)2mzDkBKLWH^j4!~`ZTOG#w)<5qbDtzud5tr;JpwcX6Bawe2x~)pVkoq7Cw^I*W?2g*vg4!>LSJKPZieTN-;SWD<Lt4|fWd{=H0=SEH_XsNst9}yxh)AHIA4=mRjlJfxl!@)Re%N*?NTy_8TJFG$Mdi+o^&;Y8>9%OzX~@I9!E!+qgs+lPJ{1^(NQjNm3lJZ%yR@H%ll1ADm)>;l01F7_^iWCE54B1-k@R_iPCXDpP{f*rfP7|D2<T=@v_t@wC&PJ2mvy;`l$b^kRPOjGW#K}LB=f5NM*z;i;M|P0WgmKRQ%#*;qa+uoBt0vjB$+A8m>ZcaDD){w+jij`Z)r%<N4eO-7p3ux`YJ~`xi^CDk?5ymk?aD5S^+wI&=o!~ZJQ3jAg$9hqz%}SjN4h%U~EiiT8PlB!=m5*uZrudCm0S+mSbw8obNWHOfsdEQYI@m8*$?z)xuaE<2wN_0c-)e6gts7!6urt$26o=7>P#nS~{8aq7<e|-G#P`oG#R=S1yW&5r;@cM1#^STW)cD)oDW32_DSXKfhHkms?F$R*UMJex70xjO5q!S-%_8C>X^m=&`ltS_)rsm9;VZYGBQS7)6)<1_`4!PBf7O6YXW!C;IXiop{QnDU$V>o1Q*;Z%@+%<k;f&wM$Wpsw?K6RuoTg{)h!4m<1&Em&>11D8&RWaA)zS+OPVBho5O9%hiy4MyUC!+}WC^q}ZuU3X3wM($DaPp%EAoT}YxW$|6k{v%YM_y}#v$+ZBO2L6GM6|2BkuW_o<{X!!JMrsJpj=F96!Wn1qHmS<mKyHu-eKP%-KQIV~=CHqo#OtCGN%4*qLac)o12}(m()XP~z(zsM8D*sJ`vZczJb=P;(pk0#)hsd$y0CkA?U%!i0D&<Sr>Ock2D0Qo1RaES8xT3DxXyAaL4-5ePI<84{K+V(Q<|O0k4-%_%En(_SJF73(S$ZSu@78_PZe`if`C7}?yq@)`hQFx~Yun8!(;=IVYL@%E%Jnq&vfDkuSXoQnGKN?M5LWMAo4BdTahM2q^9HGIul!akDgC`TdB9B;WjD4G1J%@%dg9_0?dE-~)0Z#X!WLgBD!;7Irj)^!6$s?#eAYPLUCGZWEE5*ruehFKuIriD*rKf$`=&q&pL8dHXnP<I@;v?foIteO3gvaqIAsmuR!?WD_7^ksy_Qqi2L$sswX*FK4M_^*+%=zRu2yn&D94s@x~J5=xPSh+bSX=+BY&%Ht2rUo*uJ|`Zt0t^UAR*o1FYDqjd(^j5{zslWosc)2jZDvgo9>jA_|CzXvc&pAOe%wSdak01`&j~V13!Uk);nhU=Mn|I+G67SBMZ70iP}=OUU2UnVp04Kzd*V5Ga5|_-N;L&TG`p*My+(KnCt1<H1A524`yxdm(e8x6{^}QixwHkuCDF4jCOx00F>32oi+IkCo8%+OtfrRqkX8mag{JO$agt$JXfgf!81(3b~bOGObVoAOKQdK3Omz;zU&12onW>s1V4&5&3|C%AlqU66J|M9I!!UAG2lG{(qtx^D81@Wb#0)*=p-l)ai6M69OBOCgGt<LUlMWWQXHCcqf?0F(p)_A$3C4FHM@n<H3<0Xj4K(k&X@vpp}wDhr`Ytj^x2n5#ki#Oq~sga~{)!EGHdoJMn<94h-OQ&#z;**^V>v6>&J(EUADtDwOidh*YtZN)gPesL()~RY4<lgsG3Du(k%Lj=Q+HXh1@RCmc38NpNKprcRUsH%&4i=%AY*3Zi*F8knHzfiUwiWoAJS<hekLh&#ed;=WEvX@CW200AHh6)X&p0Xo1UzyrZRLIRTmECGba^C*i4!$RN0s3_ap?c?%<RKQ>ymA<+yMnv4@I_a<1Q_d1%9Ik3DVoP!y3=YOiV6UD?Hhk@IaBMbr57dbsT~NB78z~sKq4c+6Obo|QbQVf&r07u%Mi6EtBo7i33>qvpG|X~|N78ZB=`^+^Cbu@|>d%P70la8>G%8w<(x}T&nMhF-21cShlGfF%k~K{h(Sw({u;6$y7ZvHiS=`3rR_0a)+PF~a;c##!PR0fHrk;(L5QZ?-ZD&grQek!uX?Doi*yopOeu}Lh-=|B%yUy5>rM6O+S8j_?+K?{Z?)AOcFZnq_+C=+H+c!xjVsol>vR>`ok_=}QJ7SB7Sc0nYpO4PZ?g5W(th81eJ}U+U3DZCTAQ};gBO-}Ro`!KC`vED=5bo$TGV6x+PIE_nOnp3{>6IZj7=1TPkN<98SxD_Ga+s6a9aoArP#H{-$9CLrSe0($gw;ys4F0JE>A5wcL6QB1q7{>lfgFo$$34`rujdu9YS$#Rs8LzKOX-)9L5Sit9S<-JL9AlSs^8LnI~El0QA0tJ&_yj!uBPILXry1;>@xr6Sy`EpzC<W3(zE9lQ3zJh&-9CwVX{|<6_6+#Sa~ZnHkv++?NOhAd=+R7>DX7A#Uu(?y(y4K>WU9$?R<*4Oc<|(n#Z0b<8U`GNE$++$TEzkQ+TbYW!Vvq#;i1HI`|_H7sd-f4cV-au@?(eH21S>``fk5!7Fn83!DH}B5bcOc7^v<!R5&Paa)XrZxC%ggjf$%;c#N8N60?WdLYt-L@PP6;=o9(g!if!FF_z%wN2hCd4v|^*;b)J8N?*l{mEHbT55$x25_w2iy-##hZA`k9cdc)nr&z_q=Rq^{4FaVu?UQo09Yyu^p9DWH!(46`6h*Rrc;KiPSUt-oj(4XNDq|9qDK&Lk3*r0QZ{pk1?EKPEBb3{2B0JlOBKBL*86ktw{lS2gy)bXEV+$ZeK!cxVXThX$pc9zkGSZ78y%)-%Sptt&V0A~<Pn%!dZ{nj(2wG-)l6Wwo~}ERA6&W{R(=G-@Lc_Yup{<cl=FXopckuWItni;53+yHErhw2RQ?9RkN-3I6RhMOt6nm=T=LSWJ5004>svzWnvvg42hWNd6vYU0AxHV^YOCQ_<(6Fzz)u-k)%2&`{3FCEl$E!`+<n)1KZS5a#`hhn<Dnv4_yje!`Awfr%Wn;u$=ly*6e;{u+DjiO!`bx^t{GM1tOxq4)sEx=M?)fdFoMW=u^^X6?`?(gwXT!byTYbb?z8hvfr7H9tSq@FwsNH%n&k+HB(aHi5eS>Dha)~GhC{jCTJ*`^JXwS}3^zm_efxk?;v@nDg&Y~J;vSflUiz_8|4El0F!$@c)2t<HKjkY2%ZGZ1J$L|x8!&n9my_-zU-!&~?&$u-ARprmgoHl|<QHlSC9{;etmodHP(m2Q0YzUS<^#56aP-;>7jo`X;XH#}P4X-VyWzK7g{XK61z;hM978!AX0}Jp|0V862~4ZUQVu^zUXBP^ukr@#6?duGV^T;OK2v0aCBQVa<UtV-%a^b|Zg^Ed7Is%qNZ-W)fgA9~r*fJeAa0VAs;~jyPa~zGHhEs{yzMds(}q^S{Cf?}{h9-)vS)s(bkxx%<>>uZVbA4wS>}-Q$ySHPQ86x(7A#eXXx=3)*Yh7ZDoTFiUmh-Y$2(>dtm?J<wZn$*=Kn>vCf2fNJ<+ej(FX5(-Y#dhZPtndz29}7WT&$~IEP?GUs8B+Tz(*|3th!u^?|;+Mr=kMQO_!tgil67+Ywqn0PYl93>u)a>1EJO0Xdm3Mhf&hbjBz4Pv&uLE%XcAxxU7UE*;&jDO{nO!F&6b2pqH1=|LqVSRSLr)wq!ntaR4(mqnmkDo*;?ou;Q$)sYwsvW?d1_511VB?Ed|>nqzwk?XEE&GNOCTWh*EkWpeFfh$6&z^Io*GR#YBge%2n%611PJwujV?-(g3NGBSA;e#d*A!Rof>RYN6wja7&#$Y}+$UPaSc&wd1e^n}$hXMm7@bXF=ij!V#*D(4IGX%ceLs0s>r$&yHI}3Iw)1PNWIkdacg#k~AOT=QE#8r6I{OwMM^9%dbQA{j-Eo-(GUSeNr{!phXbo>_fQIJC>a?$r3Kp)J@z|U#ajQgv!Qiljk+|+6ez^zW1UWxUy|EcxVeG0rVVeA<y7KrM*>xsJU8T^NJoa!`TF=}F%fo9Y*^$w~qA>1x3((whmAN1vmY2fSZgFTdsAW#&AE*>dYro1!waf8La>*kMZ*pdJaTxF!OMWfcsGVb*d%Q>ZTX`uP8FxALIkNeTVnjk7KPK{=`c4u<qfgpl4|KZu*oo_+P|L7986d&^(+;(Cmq(<f?+($o^9xBPOX_(@pMr<*9mWM2_EpGo;A;ul|OpUC0O1Nn=EMze(@j|hJZ<^X{cca*^V=;=qVxm1bi>XGd4?oi>B<@B={PvSPi2@ZY1Jbd8ojJwkonhNd=JRlzO=LC%T(VX2*h@Y@fAKdIJ&acG=bMZa{4DBkD9UGtzX!Mu5-w6xylME+67__WXeK_+Vyp_}I7k)Gj;eTZ;ME*bd^u(4{6qcidfP45y#AG)-E!Ls3CKPes28OY=o_j3NMZOh+;=4I<k>K4t072ME#=4!A@P*%Cv1ddt9PtL4hI0jhzY=7>O`UVOtj}fhH&A?Rmv5#Km;s{mOP%mp-76+C9&hU-`LZXScKXq0X-x|biCEYx&2KIR!?PI=j<fmK~;CBDD0OJx!g=0IMs_u8}lpJ#nI>)hdU4mi|?4g5*z<8d}ZVcl|(2Cr^S;@FMGj59IFC}{XuHddX6>i{RF{B1;7dv<8=??=pZtyFczy84shn-Z5B#+Km!~-ns5j<qAwq9cF|;r$8kv`uj~~6e#>a3L?@Dsg9KWv0{{_M0*>^x?0vwW#)f``#vYtE6>7;2e_8ZjB~J<>jalrTnFO+Bc@wm}F3-M`j8IZhRtu8K=T05X8w;UB+ijP)n}@m4vAWQ0ufIJ2xX$BEMs$401@cjFRT8~BI$$RWffixa{t)RxgQjKsqH-tfRweRRIpQ6DMI;~tS3ZK!4-x1uvNE|9FW_6RO3YQOJQsBCL8G??ph$H?361frtT;9_P<Y>!TB!y+RRaYr5HT2pxC-e#CEBvYN&UF^c>$CCw>$&4YKj#Nf=nX}t<;$cm2~UdkSzMrSp`Wnofsw8+K$5G2oylYIfNZF9i@^itKiGQR#rU*_A0B=D&B&!3WYDj$tnn-Rk&5HLYrnhwQ402=1!}KB(-Ww|EN|-f8qem1=XH;m6+O>Gvf!?pttvfv69+vr+H#kBz<2Zy$Da$*xMMPtg`*bKqY&b8yEbMha1tpU~RwWjsL&Mis7@A!{IVYpap&t0W>N~L=HnbFU93LShAxN<n`F|X<Ab<{#La+@(nc}QKUz4i%^Uk*ez}#ZP>7A$V0kGOf$(HK}lyWtLTWiZiadfi<c|)LewyLL!;%KP@xLQ&xEF=C5L$MxCwAd?R6eo==DtI#N0mxXN~V}oUUGDH=l{MQ0@-=xLiGa97BXMhK6|myz2Huewf9mI%xO@XRv_@Ez{)5b{`!TQFt+w<Y#|khuKM;<p{X<a%(&7g{0682;A1f2|CLY`d>;D2I)heG@@CO0q??1&Act&ALzox_a<@+fJ#&G$liuZk}qk^83WR_wgmA9+6?{|_t$9c(_I>`yy;O>_htXEP!M{q&D2K$>XRJX)Vg5DqgeWc#>oAFfbw#sY1Q^TJRv+0=ceSsw#<2M6sL9YLedCo2<3CIH}l?0yYOP++SR|Tz*s`_OFa~KqmY1m4$vwoIH{Cm^sXBew#7X|=BM&V7sy<98^mf}Fefc5^$U}u<;Y6;bc_hk_I!lQ8j&Enw}SwlQvMr}x?NieNZZA2FK*xp5=|z_5->o$i1_Sq57sisX@l`+L6(uyJuxn!w<ew4(fUPbsMIe+?so-Go{lyhS-WGh2qruIvWurYmg?~St>k2;>5DCyd&wxy1g*CP11PkIB?)=-f%#c^RUs0>NbB-XWp}u<c|56gd-a(`PgOJGAH;E&ILDST9LI#X2O6IK#PMKdP9C7x*=fiyBxI+5QSU*x1zVPATO<)eX_8Oc@0wA9<kdEWqo@1tNLPa7$s@JRq3>ttMaaD6Hv<PUGM?xtSnvE+i*_x;K6NsKTc-i2iOR;8Y6?Ybc5sAK)Shz{jUs0ev@|$t%ZgOqKJkbg^a$WLk3S$Sam$^Mhqopgeh_=OOW+4FcmYw1y~?sL^7bt@OU-uQ#X|R|kRC4W{_A71aHX&n-t0Py(v6=oMdCDgY*}BoF!!V<wU-3`#LOZqlDYlp!HHC=P`m|_C&$YLvjA|h5Qwa-4#<SUF#mv@Je(Q^Fl!g5vG_;eJ?gF5VL?48j32n0J~K%)xN3|X8)Ttz2RD{+qOz?fz2}u2{V*ieHUUMRiBUeZan=_Wkc{Guq^0xCk+WJ*QdI+BycvywUI54EwvBz`|6GFq7GB!1+7B6oBR8VXR_l)9A20ttir>8VLjY#A0tbFF(0k;cdOQ`K#4-#qy_h^CAqm9SRx>k!_F8Smd?Ey^dPi2R$F@TgCvq?0as$z_CNyM(|0I->+R+0u0_!Jmm&=jBo)Ufbr_FCoa<I8~*{b#d@Eql?dy3G(%5u)#3yQ2yy$MSeuMfyS6Tg%REI(Z^Y7W%UX#~3lX^=aQp?-QNdt32VFBuCmTTaAYvzge3N*)OlZe*TEZjU%j%?h)p|IhrXfsZ^YqL}9zp6Q(LwIFx66j2PFxj^I`W8I)75n^bAaOjDWwFC=sRwlKbyJJYSC2(oh0k@o$76L%K(G`wXb9$PO5a_lLx+|1lOHwqI4SG$f86x8z=EXl-PxT8KtA#Fl8Y%Mx(~NBMYAN73{|s0UD$(}m%|>eiZYHY-7^m*me9^IU3Z<_=unSProxnd*L3=qt$S_i5wI8dS097zoVO{4-#V`y;w<BoMvZ7paoGeBNyT}iMO|tkt)<ym6E(d2X5}{6NrPV!)n%v5T(s+i$jMyZa4FHi1h3OI)xc##I+R#D_jWl+2X2B0_%Eps3G23;LOzU||C)jRN*{cV_=^J1!t5F!7+lz#v{I%*{+L-`Z!~rlVTQ&Ez&4UMQAV@~C+m*+D@LohLA01Jzz6K5zYygqWjJ_~cM~<~Gt4>@YWzLI&2&72ewpNId{wNoUEwb85)Cl4bv(kxAL&%Khh%|7Xe%2X8K-ZOE)csk7oPOg0R9prK&fv}d0R^X`Qd>22FnBX=bLPf~ByM3KRWQTF2~K$FVXz)qLce24r`QJRVsRO}XZYd)r_AOAL0SA@Kep7{(zNPotdH;uQO;y55f{CxoT^#|v8{PA#FL;ErGn-kCH+isO7oCmKawb=UGLvQgyx_~-6Z1&Ru`;H>cO^zVDK?h{f7~04HhfhH%CGiCrZj`3#2@A{If1nN+%_%C+cro&wCst)x3;9>-ld;sIa>z9)mF6DhB`Gx?TokMC}AcpclebXP}5w!Vo0<q3Z;@HUSsKpCs0d<ItZ1SWp$%`B0VEVg++;bIAAJc*fs4oJJnJ^9YWAi63BlRoy(Yxs_1Qv@Zprpy$<n(Y6Dt^`t<aKe04*BD-Q+7UOX|yEWwyFjw2{4H+ZhLS<J=yp)kOUx6g;@+nURZK|v2l?qmDbj6jxqIO_3S27A~dnI(DtOH4fyj27Lz)pj~2B-zq1Q5T8gFAfi<ym#rqkybqFVa>214qcnEFMU2yNY7m@#!YhA&Sc)X6!zczp?6|Q+=+Q5i>F|E9xqwwo;ZzAyeKz@oso7DNGPW<2vz8hhP}nN$%9T`Aq`Zy2AoCW;&5M-{@+m>`$^^LjVXqB0^qwI=O5xB0o$FC|fy`ZWk$+#m6~5s`Z~N`WH~Ggk!&{E(iJy8W5AMUo#HQGRh><+J(~5>34OVYh7AMq`iz}IN>cbq|>>vgeg~}jFvIUx)PwmQ$GGjP7X-lBWqrBM(>6Vlu;0h1fK}UnHR|9`%N4E?1%SM$Wg4HW@O<QvRH*=d@~>D9>{V&0NZ^UaEgt+scybL`FIoCoSx3%c@gAk83K(c?I7b<(gFtmG4t8!T^sT7ssW5@OGA5CCFcF2xcl2Fss}!yVliQkQSwMQu+EW8o-w)Spx=QI`*APlEPhH&BDjm$>?I)UmHY^NtaMwUc32R%SYi7DT7M^38k++rZ_!IG%f(GuOmIK+6<Zx>BBRQx2*DXtWW`TtEGTG6M92k#z|^uZXl{drG9F&vExv^<`LhABcBKO~$asn{Cus1lUV^VZzAmwc;z%m@yk2Q$eoU<ts7g{r>a9D)8vI)gv*-E(6(qzo9If5Sd(p)Ze&?y8S?I0V0Rww|1)i(p6eOXV9*E$hfZz&<7c0ny0oxwf<`-@V5*!o^qb5Ns-c5ms;;MB`POWbX>;Uqs1l#;h2IwX-!|H+=D%?<dV}|cHqg!Nl;vbX&MfdtQ_^{ty_FJZE(xSE?)VRVs!-#<Dm_}I=x7Z$u4jIpZuN{l<(z?zG40uq}8F$qBLJZPDbAn>1`3GkvUq=JhGy&Pb+6C1qg#iXcdy%}j0f|DERh&`gG&^zU>cYevDa{qI<9vWL0B8YKG?b2nEz7+f4Z4{JVt%2rQr2)=-QW<Atl2}0;B%30iVJMe69-HlrD43EdgQJ%WeuD~ysctACI8X}@}!N7hVV2INN44HvA_@&(Y~k7?5(NoE8+F`*yA{?@<4o=CG^8GfKqOc=2}poX3sZ{y}KXy@LUO>l%ByK;Y=XFCfP^sq6XMRll3;>{mKVJh1$jD#V44ip5q$)IL{x}7^yt6%SD3B4Q}hTCUuEUt_O2<)WCn1oWoTofOn^{h`=B#5VI-$KO6!n99o(*=sUpu&JsyK2&+zZnhXEB?zBcPpax1M8KL5x0u!v*m#M!OC~s4UJmeMqVEIQ6#xQbFetj>V-U;hvyYtqJ9aF8aLjuu0W_NeceD7>|2KjE+iZAu{zchFyKE@9gyb0S3<EangKp0XKT$(y!m5E>1)M`qpzMhkTmCrhBFlg8;#z9$8-%dNV3hG3GlAX}}s9ROwqjhP07`?R8!V1PcG{(n8CvdLu<ERqQshu+l-b!x#t<WIsJKK28tgaG9R8an1)MV1(<U45ntg{i$c?OOZKuLXGNz}#cr0wIwgAS#>=;(qfAn>BSDI`PCm1%QQV4d3$KOrd8zVu5}L1nz=$fLhuR|@w}*L@&D1B-w92GU775Cg*4q3-M>*L_`qCm7|50`D&m&0_rje?W1-;=-I!jF-}&jl@UC194qB^C~x>Tdt0ODCpJftg_G9r;B4;F8V`}^bU#6IN1(~SE26WLk%Kqy8fFxP3h6SspR|Y{b?f0oS3a&@>%Ty;2;i!1&JmFOXg&Z8I%p$VpZ#xbMNs=#>&kmk74LS)a}gj@8f5OKE!HGLo{gZyFk2s=ZLS*K4bkrk3)3oGZ8qdBesOn{bZAIk#YSN>^QluF0lW1`f~kC&4Y*lR6RIUnX6#3Xpx57(L%MxE{e!}M{2!ADP)BiX}dKPJW^hS=E|f>C@{jNzS#*b+YGEyJQ?HCFs!UP38SP~ZGC$LHz->a#@X5>f;E8g+<bRMM%N7o3@YoJ3=gOnIJv^eBy+MahJ)IOr#VHX-{e=D9fJX`j_v^SjR`6WJv(>x#5=nW`9Iiu;QQ8*ZfLaR@AL<ea37@dVcJ~B?6T~4Kui6to^7UAw5M0PughN{UzxpgB8q#@v6E|!TltTQ5+ryq=mFGySO!9x61{DN`dKr0ZBQDcS$_uNSa(?9WpfqIZQH>Y&{ZLV0m$_ccYQ2XW#-|2{z<3w07S;*<s}#SmtG|CuO`N?WhVE2H%SENmbWNg7#X?MbWFXOrThTuY2?MKRU(7@knf@*M^hh^hi&ren}?<;v{G{s+da}mA)Oq!navkT2qe!Z{EuPV$~K;zAAoftd()f%EUBty<QrTyKOoXRNRlLiZ$6wnj6^~0F4!0>kl&Iag~baW!U=tIbj`hHwU*t*nG(s#ysxG$>xT(L>~DY#mL^sD9*_M>{%dxo8N4Z!!+Qjto@{xM3830c!Q2iT)bTm4GrR2$J&5(S?p1!eLI3IEAgF8DyPL?J-_Gx<tOJoHp-$BYb;|LNpwTnv!~<P4cillBqL+lo=GDB+K9rLMS~@%8v31Tird))#IZch!g-gs2@CKrz3dtkt*^M3u99n4hYfuzNVdF+m*!2;7-h)mw|D0%#bWJ>UNow+TcPcv-R6gEz=%$1+iQD1~k#7|&LK>at;MzEqVUVX?pFHzdu#kFykYRQdZ8(Jo@<<RMMmSsFpP+x&ugn-QF4yfC>s`a83GZ?<{;WxE8HXt`x6oOXa%Z|HGi$DFpI>$=G-eMCd_dHpO{41c>k3h5G68XUo-+4z`Vn2YaB4k)2$OYy@(h&o5vNxDzOi6iZ<%=^l9djtSdrn(_|k4%Ux!|)3h4~j?U&=$oHFv)egw-zI7=^Bi3;QoLA0{eL6@DZZ4MO&fgvCDhH>m227B@G;;oKym&t((!GVl5FqSyglta>q-sRPYeAcYIf*R$ub<756=^Lsx{hME^bsgetgQHGqG*pIPO{&^IzPH-Tn>R`pcxgUPmm}|jBYEcp&IRd4tZwTkG3(o8=w{yU(T82D<S(VSNGrwPUN?23*bGnk?H^m1s;b(n`}Vbjrr8X#)HvXKFwTFVR;jLdnTs~hpKs=K1Dz=KTCk~1T12K9i4gDrHK0+pht7pw|2CrSesF4)sLe@T)5AzUVj6+7wl~zyjPlAzEGQ(DQM6pRA#HQQV%|%VIv~Y@7C;%pWCt(51bBqn&1i{dX=!_k+gu;kN^wdCYb^?O$#C|&i~+j8#u@GYth`q!fVM4SR9I;MburZRVEFJCsu?t0s)kHwj^hdGi;hZ$4Z8`5;&zAW<S6J#)e#<kuD)MF7tF7#hgjSjqR#n9Xz#AW=w`aQZjhmeqR^R_gA4mwF6H>UkJIKvA7*pGB_amc4k=cE#W@tD&Cg)e2W(6zEhePegdYgMW1bF)zl9Fbz&#(*7dk7C!daf3t_&TmBom&|Y6iAEq9Zh(`c(U=A;(JqNFy3X8Yr?CrM3HzmXQN&4J5@W8}=ELVg9MFrI+j2#UxNPv>Q38G@3Ng0tQDjw1v1Na|M%XNoyi#@$tfwCSJ-MO=b<8db4u?R_e!uJW69C0g=T;w27<et}==}U2=hk1^%i~J~nb;R&kq|^k*RHnfq+IDsm!!7m${eI5A^Y-PW|;sHP<c*I|3ao=FCDSd^UluPNNyf-Nv>_U05q>NeQ~01;R?6Sg5<qkOh%juINB_D%QYXKYH3gwRwntk5SzK*JQDpdhh1QTkH@bD>6YypnNkKIZ=9a&~<a^=et$31&rkEYrnj2CNkWn52|#(o(^9Q#wc1Q6PiJRs$Q$jy<|Teatmc@`Bvhd?h$L5eKo*E%eNrjXmJ|XBg<8x&<B@%b#N44{jtd0wOSIcob!8*8S7zF0-%gq1$cEh=^-gF$;U``Ehf|Qo3_?-3eN_JWlOxun%XsAcq(g1x_uv#r{+SvdYFJj)S=;OU}RAT;4Obx^_*tXga0e&Z43pBLhXbmz|6+BFZ%WAw)_aQQ+vo`5@g4f$rBY2P^7_+%4=8`N68pY=YE;LjDd(`|js<P#j)wRo&w4u#p`F3-i+<+^)t+cvb2z#abYof4d1^!LbCLIEz)+e|d{QM~2v%$67`!oN8zW$)E~i&ng`<h!_p-l96+HIN3*MJJ}FlJ55%C&T6~>zd#k)UJ3C*Oxbs?jX*9B+0ZuX*`Z3Nk!n#L%gVjD1$4jaI4L=#02<h1a8KZ85au>aa6~9z(N(U*VP9D2s$#v{=_8q&U@65!HDQes-?nHU_*vVdni6MmYv_(8{Q=WZG0S4tCEufPbBw1;B2Ts+!U9I*cS+dGI-*akP1*UPfVuur768k;WwQ}Sr+O!%H(DO9b*pkh$xcl6uhKe*-{?HW^SUbl>cXuII5y7?Y|{=bYJkxHSb(*`dA^%wI8?4?V8<UKGeMR|lu!oasmw@jL{Rwtrw%<Aod`nSrx$7k&#a&L_vov39ogwS`2n4a7#Aq&eM+qNs$MXRENzJ?IPn^->5RQcd8UqV16&w8Zh{Sco48bF`Qi)Z4Hd)Nwy9pmP>WQc(Pp40p`Rmvp4A?-q?`;1hg?h=iCe0ESt{x?h|qHwaOoA4Uu#R=!&~B@WC!hgbHLtSpU|c(cbuqQ{Ki0w-1;j9<=hZ3lIw8@@#5XMV#=m;A}^y1tH-J5&Q}@uu&1^KiH{T#n!$<;Er~(GDhK!#&SQL!Ey#NNC^eV$FXFx%gB6ydmIc5m<1b2k&BAD0<d3aBnDJ>PnDT|MN_XQWFx^|A8zYh4_na+o-jM1+g2iP{#Qtdu-j(z1PHO7UF**xrFc*l`&2D9pv%0hcjFaX*4XO(l1xR_-1F;c^R21DljR$B6jAf<zrQTSpl7Ru|>l#?r?K#_v>1P=AI(!rljS~=%j0uz89vzm60FP)f84G`g533mFm;=2$Op+@Qe8Lj26tZG#VmRF+{mL+B)&_p3nO>%JaY_Fr^MPat>yE72LiwWHt`mWPyt9+Pjghc|;0&xPlHM~^zsR#ugFP?*Q+ZjorOv337VLCZmA_$!CQ`sQ<JTUW`}qN>9K^o{$t>eeWmZ6$AX`<Z#B)_bsxD4m;78uZoXXtYNo(MvrrJ?95Y`m^4nUtuv;}H1`?LoLF{a*e7bHw<;yST7{%f3ZWgKXz*H-JAc2aRzY_uM9R^}*YRU=S~CSE8V$`#<<^>^^h9PqK&Tx9X0{=fg=!MZY+5-NKMgBU@Z4FC+6Fafyg(u$RNM=QA7*c4X)=Ax=9TyW)hSE2YzWMf{*f45Mp<c)@wU#rw;Fr=WtL;ZM^0xXG^nj*K{QA!`$em{sVhYH$LAUf}b+pWQ0KJ0OKo5e>c!O!)KXD)t3J*1?uJa5nEfFdTKMUGW=W2S!W*&<lr5gh!>5D{VD&+N20%1|35q5CvvUj@>7(Ro3KFIe&MTtP`0fxkR5Uk2Uld<R@4|1g!Ivm6P~HD#n=a>5alS%+45Ui)(cwl8OU?TzJ@ihBR+3UJoT?qSFZfyl4t?4;{bT?&PwE$q18i};M$Vg=6?btrDwhP7jr@Ika14{}@Bpk14f(+PFqtfScz=7>NEp6Y6Ru*Nxf235Wyc^k^M%<mvz4>?>4w5144P6V8ch<#QEe8+@)yTFFESELHVyM-|{R!_itQ)<Q*<`MV65Tjpf=PbB^0@K`16WkY^v*WxGK^u_&F6J(Ps7k#Azp9{02^4Is%xi%mRWLQE9Q>Y7yW^^>q21wv73*l;1bGIBw|UEXWXHNrfDF|oU8fcr3l@%w-(<kLXJN0Q*cHYilEKa)xucV0=OO<S)dEgALVr%kxIv1Y)1I=(?i{~1swWka$$p)fumSQ9%vhFzYN52-$b76APo)HH_)iKdm<PCRUgUB7`9ezY+J5?x=}#ZGmmq#KFsT?Q+WBYG4`Gu+`&IJx+mI9utqGM!U}Joy!cO9Y%mG{oPq;DwYMTu|AMD7w6PxYZV1kh(_|yEDn81ql_653hip6V{0rzk7P?~-0+Gg#uJ%F{=4Ha*2Ndgc^`)Dy+BW!n7ey85Pi_+Sx_yT!6yoLWws4AL~ek**#%48RzuZOD=4S<~G-yFhqfz$t#f;6XAZp?Ddh(~cVfH_ep=b{6Yo7yu!B<EDWbkSEL87`2v+2aY2^(-yQ^n&KHMZYNe9luuAncG0|c&+4Hch^T3-;fObfVWVOj&)H{jQCne{VpWY%HAJwzb>fjrHWZo4B$zHXVDqJ80Y|q5lk&zFyF-v{&mrZ<^Lw;N><YF=Ygo0i0UWhs7087l7W++0NS1BBeAquRFI6cD=^T-!C2+#-vD76_uw^~X34)M$_E_5Ahli4^XeqcOIRQls^TQuFZ3s$wy1e4ydf^yRG9iwNQ*hwAZrp!`EKpcq8{ebo351FE*6d5{j1+7q?g?<5|u^!Wcj<_vk&)G3Q?bxaq}bz*GHC!yH=Eo{H2o=5<D%ID9Cz~b6&XfkWA;>pytO7erIIV!Fd(3JPCSTnjD){)pb@5e|*IFmXAnIMr4_Kd7$0yV*%mZ=Hp~OeNi%nC=Qf?k3G7#DHmVUK4z)pAQPbZu?IcK0&t<)LIE&1O$Y$_M#awnP8@(>00RdwPh)v1fU3_`_y#=vdyG$zrJacKOElF#+vbPUGS%a?1MlOf{?!4Bb<d;$fAc>si}h(7{i&~2nR-yYauWm6Z7hH;?q_q^PCn$mO!o)Anz09E_R_QSo`y^T6ex4GN;D{BwaA`Qim-rUnb20ReH!!$C|T;BZ{mXKC}#&0O7sxy*>X$p2L14E9N-biwNzJ11~H_^=vi2_!+F|N8jB2(vq){n2E-Q1qCOkQ6*A@)7Yb;Kh|$;0T`97(!-m?*BbMrC=oK@6KfDah)s^QPQF7Et`+UP@UVG;sZ1G;YOfzll5K2&@1HXKaqF6+86P)p>^N+w4W8zFetbOG!Nb$Vh<nzTr5860IJ;W7cJ1UwmAnHYAmA+&EN;!ZM8k3u@g0$a=LT6cd^3HXO*CF$3D?55^wJX*z?cGXs+Ejr0F8pf_lGr?@$*!a(35Y5ANCl;B^e3)BW($yDNQRXQLO@j}kNQ8V_Lu{Q10Z64fPG-iY)%XHRnKO-LVzETB_30>JEw0b8<}3*{Ic5T!rAvid2W?n2ok`J?)m;%+RBHb!zRJ(5=RIY=e+1J4AP?Vl7l>50czQNB|i{rY&rly5dh!{z0AhPx?tf%mGPH>0ssIM@{G>TNVB#^>y3#ogZRDFlsxAkQ%WhNlmxrNsCTph0DvmE0UrWA0!jjVo%`SH>JzJk;kh>Rtl9sp4Us<^eKS8yK0r39@l0G7$H8gRYTdr7%>1{{?mkn0b9ZDk8ae51Qe}ZUl_x?352!Ou^W47gy4}0C=1sYgkTf3-=u_oxa5deYi3}B4dzS3ao1N*L!X62Uc|8&p6(%P6l%;1k<|($%XYAbI*br@3$L)a%Q>|9s{Lb!;zuum!Q|s%8uD5Pzb*hU@F2BW_d;Q(A`<plBK5hIL(!WX|&qZ}{Dl9yiw5;Zb$E~$jw%yIg*-}SDo_JA7e54NNlgaRCE*C`v$GWTw&&Og}NsT7+nP!dUHBIMU&1c5Hw+!r|Pz7(5wxoasR>z89$|fdi;)H#yFsvN5BI@@hW1=cHQ}4(2PjyH9%x(SbKlwYiw#@W@cD&BKMHwMBQD-!gdoY)U)Entk0##@(4@KL{ef877_wM`S=C9b<t$Ez;TkFi@|F)IY8g|ZZx~kcIKD8?I=~mKbJ~?%^#YW@NK%mIzbW82Vo!Q@vyY7pv?PqIy<Y(<h{C>?mUjI#PoUHqbvC#S58Eg7Jg%JxI$_Lg*>gzA0n-&x?;kl}d3IpO`E)PW_qPP(!Ue)AmoS!%8;%8&`cRcU5pLngQzpH**^`4eHcj`V=pH!z;%<)8VFl@>O+n$mgt~6$2&!H5#eFpY7p@_Ls>=}bJ7#q;Vg|wVTsRD5_4O9dQk3@BWtcw=kOO+*YajFfdvy0~yR_3xm6r7Id0#y~S?HBVKg?$6aB4a_YI1^Qbhk0+)7V4@wW~Y=gG$2jKBLTsK$#tHXVKX-H6mjvd_^rKxY4`~x3Twim)1Xn-9D5}U&y~T1OrrZuie0kXh7`M&NFjv)NCU+zlu{!mx)f3>)5MBWOes;O`phPK;wNjmhYUd@ft`r|xQ+EqHkdgT9|@Cpxjwwk{MMLR+c~drSQrVNoQMoSVJj3I_+MQ28=gKus6ASHLb8VJ$d2upfY;ez9yC<&`nIN=|HsU!GPk2cG(r22u_aF?gPA$p)@H@;UdH9$eiD?MRH`zn3G1q`NX=+44TH^(JH0pi5g&vp99Vmu{jK4)7544*vRjoCb;AOul6e2BX?D8wdfsjO9jB;*pry<DN;S>m>Ehe=*Y`MYU44)FU1cLg>O@GIPKA+CO|;8qHf+4^-o7L`Y=CoB8Lrv}Gg~uN+21O*|3rUnA|DhsGEKqRRG0PM+OMCz-&`SN(i%izMOYZbpkgp}v+*^tbJ;7+b@iUxoR#f%>u+zEAL(Opc_yk3dtGd|jT7~nH){Uji2)l@P7z!%T{cU4P{+Estcv^FX4CH8PSwpGIY9({F06>l1EQ!dUW56~cJi@z^YQ(3{`~p7fCUmob#baHQy=4}&0Eu(HO*Y@tMFlA<en5na3mt&YBukPoxH!O&h&ekwO<#%HI-$TCOn{zMFvHcNvzu8wC$hzZF>Wk1dVGW!2yE+s-uB}6a)hWhAc!wf+a-6uo7~ah%igXhl$1X>2UZk5m`1!HY_M<R6FIi=DYpgnBCv1t7<H@b8mGk>Cge`*$QgjEj!%YSI^aK+lV3E^cIzcu~<qjK7H@CsdK{C9G_RNI}u=LZ92{LM2^Q#Y~{>Dc#g?QQW^|{ilp}jmy~RYH(S~I-g#};FIl><PDd_;7Sp}he%rr$;%3Q#1rqZ9L)87=2{&<9Hxw3|=l^}(^k&Oi^LwSu#$uW2%wNT<Q`z>iZoO2g<ME4WnOpAvUuK!xdYaP2L={poPb;0@7+0s<PsJ3(!p64B(~5uFG*md~c#y<WQc@C9QZkiHC9lbt%@A$yE3C3UcVo@Um+jB=!biu0LJH{9fe^AlplQN}bX-7WK(z@qT%$FfPvbf?_HdW=R9jz>p&`3pq}a71#n|y9g%qP00uCD5(Lv#XWWT$Bjt*{(pWZkfPeo&7#(vWA83!3j>S*R^CcnC@&Odu^IW>fwM8^U%k*JMWWlL4d?PTl>A#ur?sHh}XnSX~wDz>n5HB=msC&HrOPUqD<`N%YkRq0(W{#t9(WqxGxlri6(io@BE?|H);T=s4EY$_H=G@B$*aal~HUN&XX$H>Q5ZZ(7s$J60_GHZLY|A0QAYsLH>*~rbycd6s4xSd~X=aR*&RAEukVDW&$)BZum{aCi<=g8=3@=FV0Gc+Cyh#%A1F>Zh6rUY#sz+3HRU!w3tR2Ufjdw73hKm*IHFp8{u^F7sn*W2%#@AP|{v*l*0V&~?s>SH>lvnJ>3em^TtiMy?}6H^mUf3LT-U;j@>PT%F$+o;#_IorKv>;3m`qoXE%zdqufZ{jAdH&6MT-86sly!XUxci(rLe0rMQ%bVU3Kli=yJ|A;PN`X)f7?e2NI|B~~#(pVD*GmZmpRy8*$AulcOkoHy0Rwuy7EcRmg`ufD7sf(I=#xGF8dOzGSgTiM@!-SZD#FII6s5U15}?22XsU^a(7+BU&piOeasWeVz;LyYBu+n4#g+NYz>xSzppS*2$<P4$NVy;lXQDOIrP&}#oQlGONtHBRQ7s7q(n0YuXU2_@j02QWBnm;Pi0JA&C-ORC+dkf==h^UX7r7I^HRXoN?F@<d4YgDA!m6m5{@;|L-4B^DGaH+ERqnQ3s1=G?SPH~w^uQiQ9+wA*(ddN3aw34`LQxDv(}x9!4+{(|Fp3f}5yS_H<$`!=b)cvbOQGO!VU%c68BtWq)ZkP`AC#&vOO6~UP$`y+!-IM}>;qpOa^uqB@Nn|L6NCT-TqecfBa`DoB|<O@UMLUN!K4*Ulna-9K)C?$p%jS7!@`(H$Y|tYGy;(_@{lsRz)mhGme7SM^nfy&LYI^fV+cngEJcJBFoH<gV3rhz5C9UU3xqnrqM|aQMjlLn6e`6d^e}=*c}N+JCJs@B5yV}i04W#7VKO4(s3;SJ=nw{gVz~y_<zQmKhDZX;fyCkxi4YrZfQVLBBzPc#3N9xIP?v>j(7CRTbZw?ys(~oQM1*3fsL;4N5<DmmOhzC)0ze7iBVhtc02Yl-k8h}?k<O>BGXVes<FWuGB#lU8LWv|uA+_=WBm|7o2#`ev*^ojR$BZ%xhztx207eJ^00Kh=kE~gY;Od5^1dv&3W_k*P7?v2S$YZa%O;o|RVAxKIqA=sdFQ1i9MYyfNh%*}%4~%qk)ns3X;N5H%F3R*?p+p1UjKxk5-Pi!j%K?3^hr-RdGbL-fj&_!@WhJYslo={_U2?(f(A#CIbKih|%TrVanVFl=WwBPasRM*x5;Ux#(1|e>8uwhsYFbr6LDXOIuw!mPAK?^P?UJsJqiyDJ2Yhh8Le7D}xSQ}`0l0ETrV17RF<~Y5E8dbb@+3E#AUvw@@!5i9nX%H_Pe~x#6gHb6jN#hU8Ru<KH6?&d-YFw=7vpdx!9$Wwul#QKwC$iOX+s83O#_Qua<>5N5~#bxjY0EJ$*+S#pQdH_Zo0ChPWmqt;owkj%y@+x&8TH*SL-b*6E7K8%j%9$Ks*ix#(=wFg97fhlfl<A1)6JSdDDVvJXsgE^8&1d$`c81`!NbPkMqZvV~dS1E5?NzaVUS4c!3Mh-hGIvw4Czn?}@c7h$;D?MK)xB%B2}27O1drID8;9n?>SNlx{g125iCgw*r%I5Sdl!kVo@UZMEY7GXnOms!?@0*xqx4|KS=4oB+7MHwh<r81r94g@=X39&wE0+I3sDxO}ZcWPJ2U+lKLY{Kge#Bar;E-4Aoy@T4EKM}aD7wx!-57|s_HqI3&6NGlf4R9@L|EQ56Vy`U|5+Pwpb(o`{<3C4U0gw}b4-15!Keda${kMG@u_ryrW`8bwHgF}^EG(A2Y^AxAM-SQGStc3J(FbvXJQ$8M(hg>T1EyT{fGC-i+=`j*d8RvQ$ebqd!Q>ZyRknR=v8NehO!&o}3+oUJKzE--e@s~|1noL>L{&SWRa)pMt%qH0<8nq3ru~fzy%jQx@n@b$hnw!?DsGZ7dhs_)458kUN`zVT;V&x?hh(2s<f4>2jV`zWC0Kf3>B4tDz<LUoIL6~d09wjd(NSiPHhttFbg_;PLK{^)rF=4TUizRK(Stp3?#EVAfq__Aqilvuz{3O%k)AZlDU^@Q#y-*UOEwlI=>p*MY57DUX#I`Sh6unFJU;(qXDh%<?Eu3e)d&cIglZ<q^rBpj;eTSKkxj2SK<Mh7Xr&H;i7(cL+KnadN1vLke6#x%r$=h>zQi~*=MQV@*yy63RHFoIbA3EA4+XBfA`@uSm8}4L>vL$|tNPejUte{%(w7Pv(Tdu3p#uiC2@)!FIhyjrAuaCI<FN#vTN}#!!K5T+pXADY<8kjK^L+)?nRR*WCH;E?YV*$U3_k@Gk9Co{Q_K5x*M*pjL+c(jl=?;&Yi_DjGup_rPOE(}>Si(>P4|0%-AfsH=&u#ZKw*LvpsLCm}k{&MNdv`z7M1RB0-QV$Cy2n7qP{f(7{|&0v#_i>Y?SmVGg+9~9?y9KHrZ~`8XP;;Z^LB4lWze@E`szCBpr2uigs3I<b&1D^UEM?z*KOTWdUS=UY!oY$5uprJVNsUY_HoPBfLR0lweWjA3{6RRo*5a4#2pb4?6PWR7GrLqJ9T~U4x{+$LJJCzPVCLqd>J@PjYyBH<Z;n?4d%$uI-t#=r)ZsDK{;|qe87|tC5Tm?)og@`<tz^@(f}SZaTn5`Td_psp=W#Z>mcs6>$GzWNP}u00TDMkoCy-ys?`JN{IanKO^x+*+pb(NYH-H|g~=rdxZyK5{!P73JZP-mfUbLSI$hl1sd<OB1-Z0a76J^u;bN0(`(fQZB_xtvES-s#m~IYm1npOAbX4jqBRAd>g@69b6;PdaJ}7)0NgCeoeDEY$=J4`rk#R@X{5Of5ZF&t0JNQ5~Pr2ewYV-^HKQ%C?d|ivV$Xrk@QbFap+rH;az%GVI!G`(PE_=z|#CMMpy@_kevNB8{{5|-uI+6*#2pfbD$Z9M#lBGI<yzlNVylZq;T~io>rfPB#!ssqzL(1BBOiPpXE^GIaENn!q17yMaZ=2i*Rs~7oVImWdTxRD~9ix(G&P2ld1S3u5U-}q!6BSI0@JM{uZr_0WO<rBN18T4JpiSp@z}j#Cke@jPmx|XXQWNHnGiwYgnYEi$DsEu&jZ2@VA9x*qlysCcP(0NQelXP(oK@eM-dialtLA6(-(p7^g-{LBBe}XO!VElaCjC1UM6a7oX(kdedZMm7xgmL_b9;%?dzL0Dp}0Lp0DuH2u9}o*mdEyA_<UeHOA#rkK!G4QxF6!5CM>R^y-ujlR8OR{r~!slBV%X~h&acz1ry<Q?nHS>S>l$twi7O_Ei*<|K}Sp`=Y^VruI&p_stlPdw|KA{+8QtFMRv6q<=g}2F!{fJx-wN5Gx@y9qLX@lcS4I5DZ`4o+e@f;43!y-X$uspE~41VXCd$%5n0cm<m{HWCIdQrp?;be)w6@uqaj@^lQ0ZfcyB#x`Mqj6F!%&TuC_TFK=l6JFZWSt7{{+K@ZzJ|SYf!@M}}Y&32jN$B$~QX!VcMNr8H}r{$>UXq*Ke8fxtujibTKRgVl0Zc6&625<sTJT=^O*lZ&8bQ6*~uMw75Qk;tiGn+>>-!nTGlIwH^D0z1t!vh4L}XX!|X5!(I@v|QdUT0txYXx*a`zw``^{Av)%kvVj|z!-=yb%45x$kWj-qF>l895^AV&8pNq?aWq5S7Yb4jc3)%I-_FTc#HK`sRPvB4WXkZcR)CD>_H%Bq!YwaV*z(e<ER_s{@qi;z$-scZ*mwBo#08DdL=4&6Cz-f-1v>`qIMTn6dm>Ne?y5{xwyPs=MYm^D{JF2^)3L0Mo|UN8Q`gBRan5L2wkjG@B7aZ4USsP)O|%PYSWB)F)Ijeqge$8MNw}s<5!3q-b9rZnwcUa$>pkWNk+|T#WXy8B(IP27(&v+wN?svVzrA`do%n1S6SC}a}uz>SYMc&tNknN=}`~Pl#M~vm|@2B0B?~3V*()X=Y?;-ud-cnrp;<&TYMbVd4P0BpD)eY$Zy<(j7sf-E>lyIRXd^}w8$HLED`Z(UDMR08vr^dg?Aqx{tj1bD(0uYmr+8A)aU7`*fR>nl5-Hnl#l{(;MT>{x~RiY&M+IOJD`W9(pFMe&#|Qg?VR9Eg$4lxWNL9Ft3WtiFNFwMkH-A~dM;EwMNP$Fgb69;7KVD3=$WbdYkQnhIN&Z^rLvhzl4oy2(AF9=Ds!StQYB0^k4^EmUQ{a4E=m(&K4)Ef^Et|fE|}lz=yPHt00^pE-rz*O5pqy4^xD+WOK0Lh4U$Ak<C9`~W!P0F>lJRY!P2P!rQl!d8Cn+8EA;!SY)N~hsD>=Zkte|(I7%~|JeSb;Mj)&<iJLKh7gTgbSD(o#^0G<j!?c4C)Boh)@7g>8C{a7w&H_A*1=##RpI-#q@T0H9mm)#flY1>Af(iy@lveQ1aK*F?0#b3V!hUke?}l6Edy7fMvpe%^HxdpnlW(fHzgb2`G490~o0ZCupjqWCc`UZTFQ%9IY{b=|r7B;M?XZG;__q?IRhteavYoi1uB$k|C{QybfcP!c+^>5-MpI*yOO{-X2m9=pjG2FQU4X;@f05lEbC=5JQ^^(y|K@ZcF5w^Qfqs6_e_*tRxx#N8ss&iiTXI2qvJo<&m3L1DAZdaE_j-i^XI-~6TRlOB;)+{zUKQNCaW4tk4SzVJK%EJG96)LW>d2$;4;s!Z+a+^<M|+xdwI^yc6$v2TLFl9>YKkf!*&+pUToM8Hn^BZ!4ut`fNq=m;-|->s@$$%)(7?sWQOI%ad3YIm;noVAHWNT;VoUt!!)~3HVd4C;7b3|dS!}$?{!#Q{=Om-R3#-#PCRPfU&cz^zY2zhP`t73owy6fSYu!i+WPfKHmrYCd0!CchShpI5;h?RcL<IW`Ox(%J{B%C*{Pu0ph-+HNLN{yCG-81^xUbO*f5!<N7XfEe&_Nw?NVEH8bZ-Ovwp0`XP-IFVm#V2n50o_O$TxuU2pE!PThMg%>jE(1dAK@tfC#7l?ac^Q`c|NpdB1uR<wcNd=J4n-8K&#ZAUA#j&a4r<OhE4650p93!n0)p7i(o=ZVx|v9uV@bsYl(5-M`svV>2j6>^jk1$2M7p{grzE;(n$asB^zD6`3p&HXFZ8(}E?wP2rs+NGfPpGNfE9YsaQv#ZoLyKjVIreI@<kmOXub73FRR`j-RpmnZs!zRchnhy<pN#o>-*7u@~l1m;8rG*QBp+bjSZVlt&F&1$4OgfF-d`PESW2dGh>)`CQ-RX=~cDQ;e3i8?vkyq21yCmE}$M9fMnSyNCv8+C;6=yK#6hnANqPKlL9&{BhLGM01?PTML$CuaNeXSM-ICNEaGF?}UXhmqG7TUVWjRs8!exLAf*-MX8!C@N)v9acKylIY?9=HIeF^fuMnkhKXn1%gstBRAIFs<zXV05+N!C;0Qza#{rfWuo3>@CNrIf#&7k*t)-%%V^Q^LxNANi90F#-!+)55xG3gn;=baN2wSQ^0TcQ3}Y?K(wiWv#Qz#LZ79Ar4R8Fd@|I_>bVo1!cfm?()`^Y-wT5#l8PV|F)Z$uad$!gAAUf(|=MU@Bm<@^CKDPB_U=F7=6C%O&l8lflR|by!pD}31BuGU%ej=}vQIc%H%~aALDLeTtO5cdwiu@H&<U1uqj~En~BhcmTaobqGUw0;t#6$dUHbFl|AYj~w_w}%cz(~13SF>&l;&mzTSHLlsf}B`@n<gS&Mu9L13w^mvJkhw|B%o0mQ2vaEMltReh<L`Aey(<p#wg30KIGHANkdLI4Rs)vCwt>WVaf4sxGcE$<_5*l>>O<X2LL9mnm5)6e{k5<fNq_cK8DsZG#5_!ygJ$dl+ATt8cy1xFO?!{vxY6BccdP-takWV0>xoe&!9y3cy2S18z_=d3~1a)l(Z0^_4C#o`k5845a1A)%Fx1DoDntTOOVvwH@Ed?NHX&chmgX%AV0K(s3`G#JlGEhWXC0EbvRhcf7eUKaw*a0Vy}OOx3|m!zSZM$F+rpw^l9K6Id<B65GRI8imM!veW$&S)T91h{5D>_pOdblIx=&^m%dn1KhzpKpgKuj@9x+ks!9THZj=0m1JY-w5r5&hDhtNW%M%59ID1$Ai~a3R?yNDWAz;x*J)q|+H>BG9b=&2)^M+e5kAC3~Qlh_#-SapTW8lI245T)woFv(3|GLwi(Z96(ydOmx=ijA$30-jtl8?mjzWQoIGNN)Fi(@B8A#*V7gmRbbJ2DVS8J<iHDw4oPFFoR=G(0K6OTCC_Q%><@1sKsL(zSp-+4zC9eL#VQvg5@<_RGNYu{C=fMIQAxoBa#JUzS(JAV4pDTg?9E>XbN7Tz+i`w$u(c3UbJB@Y`#RS1z&cMz|3p3PXAzY-ywuFOvz234!qTTg=|U+E=smurDTX6|6;8dZI;s{G<)?%!h{JGRRhMA=<Cld@S&mJ4cRSsQ=@KaBMZ;SYj=<MN4oTYrHd}G;7e9Fc5EBnA^0UJ;c<09o!2y)s^0m=9d}*lLJ_A&^w-O1d_pVWrA`nStatjyXEGwFn$;ogFA*2w~JsW84_C%g2>wt$&b>2PE`&8kn&H$|L|tzMTgy(b@ua;K8f%3E^P#l?XEu{jAHhZ9Hzx}0pFbOqr)m!eRoD-URNZX(co@eI_nQ4+Hxo_91C?J7XBO?77S^;9$2W%$gkyR_)Q7<@a;9kFT&)zwkK!jDiC~4CWy~4Lm1JA!O#EG6A;qbl7)j&oe3T##@p%DRykALf<&gu*5WN?{MJXKUAztbmRjJR8*u-g8iyvI`5}dNVT~9hCPgsC02r^+9Kz-`+hUCtsJ*`L1$Glx0z?-DL`46+k)**KgaKkKIPA!^N@=cEmHX`{1FjZ$NoDivY+2|7HHwAnu=`}l{F$>X#=>Azs<RwHp-wR<q@lY=NaaM<zQef|@(IlihSCa4clr4dBUVpKRqbOkm7@P@Dm=9T?#ZL$zL^DQNBb|YCkJluw8C4PyDk&zJVhHAw@vtf$$(y(c9{u7nHP9Cy^+J~&br#)bQc*@qp6m;J6QL6OyC%%IL$C+ZL3i^Yh9{NZ~B85E9zx}H+O`fFG1*;D4nI^B$1%}6m`Q>Y~FXl|680KZPCL3_t+rTH^q{z?Cw04I#>mFM0D7b1I**cUU7JE&6@b8SmZ(s?Bw}VBk28b|2Sx^e;`qbZv}{L#E_nagDo}eq7s>uF_-BFFr+y}bdQ7K$`J~!Y%zm}b6|`~-nf9aU=)BOtf~Xm{FG8wANhiEcT%b-Qoj9f6YiSSUIm=#epBLX9$^2{huCO6K(%10Z}n4DZlYv6rJ($Q<jD*1Fq*NA<e^-`8s|xA6VnR;AvY>7g)A5)@DO=1$TLVh#ecyT2u=8TFl%&wuB)b)kj|INXW6un!E;8~?*|l`KegXS@GniOOdjdQ(8f(Gs=tF^O(|OLz^Jyb&1-^!manfB#Hcj~-Eile)QuJTliEG3EwT$#oCYy*Je{B=$n7#fqqsSz87|AYIMg=(&EbDq0p<q%HR&dc`|4FcUS0Z(D@+An8~=dcED!4vgNt~4{OG3L#@HGv>^<aSJaGi)6YkH75^Y%2#OX;>N<%r4fAmypRiU%Lkug$FmsK{vU^HJey~_uLY}?yjbR{~HxYcGiY`vIs5+c%xl~$`x&qkOP%@43hE=VEMsOP|;xT@CEA1QfkdX*8h>s4<sj3yb%dK@zDYK`V`$n3}v&BZbXCbV8Gadl-Y%Ic1I)X5blA%Vm;FVYMeaxq$t&#H8L%&EqaH71gHrY+5mXO&z`OfI&Ttbv~oX7i;_IlGey=g|EoTaV)Y<VJNU!+ck%#e%1eTOc}8PX9uL`>vdFZSBWt3|M9`-cG~bBxS4^8_<C3sK=BoWeZ%xX8oHv`@7>t$*$m5Zd~toKYPz7(-x!e=IokSR1@65>xU%@f8V2jia}2z!qCa_Y?7}pU;lWE3vz)7ZDb&`fo<o^x1s*Do8e;fqWKpTH-Rc96J!l1z(^z}-p`$O%<}q4hm5}XVTmO-XQ2)5umom_%WQGyslitDGUqGIzo7JrjSYy_m;vP7RI7zMN<aFHG|BpBSVskZWm<t?tvk*{1}-&8{=_Ih3BqYY)$nb0pA2p;D_iYRMj~@Mw9W&@&{ic~tFlQzc-E95bygnTifzj@n@=fW0*gt5Pm&7yZ^{fLp0wC{^g?DpL4uymc|T^O7kdXZ5@NvI5KuL@Bc8cH0~R7jt>b$;LOKm+QyM)EoaDsT8<4?aU6f4zoi|;2d1=*}<vqOZL<pGs{(y;e-fh=o+9TcxM=wa}v%xwT$ytN-UL&8RqhSvYjv{qnUqtpHzQH8hfa1|Qt4-9vU0ghZRYyklQVO9m^R3c6M7OBKIHOz|B9$eg1R{qUH`gFo4^A)(G4?u(1cw4@e^@c^HTdTdja?T<qD%SWL$Z7JGo?+tf2y_N)e0B!G2d44g=jbfK~7sbt$5Pn6Ndjmhj(Pty=FfN6H<qezAZ$t<RbIPt<pybd<b|HnS1BVF2-yxL{&8yb7Kr<b$**#)Z`FVRxXG%xpY_+2?o@oSE|%Z#ZERN)Jj~G>Q-EBtuwX--uDM^C4#;Hcoj{0Gzv>j&wWvcfsvdmEUBBvxqlEPa0vbb0losq`Z^|B?f;_?wvS2U{qbCtA|?P_VdBpFAXku0Yq;?5U-$zqm6TG}VT^zR^!zN5bW%D^TyG3Rwt%4}nLZuRf|`D2c0rdcK|zrJW<qtQg3|>U9dC7Qj5GZKWeH4iD3j)A)p^GukLWlQ$kNjCbOZ=4hhV@?&3wU_flzP6zBof5>r5dfsIP5#wiJUR-k`mGRmF;xq&UV;Savho$8<;%W+2$Hb+49eQY0`Nlt_T~vY-6?(}wiVxlz(UVq6YBkhS@FngZP$DXNm?T?tE<#A|Yv^`JP7P-nIU!jNjY?s3v{Hc41t!z5GAu#1BUl%Y4<-uIblu>Fztn}?@IG#dd^nVN2lLW=X(y~|4w5SCZ_Ll5Rsnraet3S|jiTzc=La}L-@2#mtN<311Br!9+S4eaKNdxiyQ!LrL`v79uy-KBreEGR)q$I^y7B#ZlY^*cf>1KwIA8$+zJ;xJafk;)*&QV06cIKd<36|IIqyx#<h>A`W(xC6IEwhGJRdOxl1DD0Mu+vxj4*}SkuPln4dt2`>xxF2G_wn6$PQZ%%r4bc}27@2C=?){VPrs{6N*Dv50&+bJK<ax#zIzUZ(tf-EIHmWF>UN;N=*(+TQ_uX;Kw7>!f6rYCl3bYK_YPCZPqIv-X;*vmXqzqwVuhx2oac7T~UNH}>u~rCwV*$VfVFH3Bg1SG<2{te+GG11qFfU_hwBMdc>uM4A3yn=N@T$6pEJcjcM)Cw=tXGi3mn4R5)qzJv@x?q^%=v@=ggJV(HP!YVMtd^GJw@^6o}|mJWHBe-+hG)82Nb*7FP<Kd6<ot|qqE>NPFvb4X0Cmf?ZuKlPYz^=*8tA+ScZ{^EUr30a{Uo+w~?634eNIV?6JNKps0<lXqyd0GW>z{f`|V7c(D|a*4Y(_MVP0cmcu0!w!rV9Ypas}GS13*QVV`lSBFm?4c595elyDkarBkA#r{YRaG*xFu4x;=@to^U)m;$P05qH%F-%GHPYdhc|8JAP)nR5%Zu9FM`?V|sO^2_x7BLKi%gb=0wx-b^+rX2cZ*Mk%xsSegW>o2&#PO41=2TVM-@rOsqMN#P#7#H}@leJO;qd&Kr<}|J4u@rVBJ=Jk*}UQ0szM<ACE6`P!ywc0)HMfxHK@`u+2yMRIX1Wbq~z9H+hRp^a~bGH&3ez&rj0YCXUiTo8FHOYFZEpEqcc;0D{z>F#ar<zKn+OL1g1+b-=(QX#H;by-<6N!Ek;Tq4OEej(t=bOq9U_qsEfDN2L)vIS6BhU%D8e_$@EkZYL5{TjMj`jYjb<$d8>~rEu6~0GOv9_zT&om*;UwdeoRGNZe68oQ51h@EeF%~)K_8>6r=Vov1s>7B~BTXWLYRj_6W=VmjjN`{<KugRD4x{t9gz0SEo4g#a$U^T~WJo5wP}EQ$dQ^Y+dvfaCmFZhX=w~L<Qq!^wcU4>E(dYrYL_9U_7pnaw#j~;PN6?^kjop`q?@y0bEtGT(KHXpi~Tzl!tDy2KK=Q0((Xq1uo~aFy+dgm(siYF4nI7YB`6qc1eD(oXiSy8NihQuoogd_*W@FA|WQDEAu>}hJb`I1Sf{baFF}1V=J!RL}3SXz+sy2SZj$(nVtAm0ajLIU{*a)UstR?fcScq=nF7`LTz<5uBoo304pT+V*zTkhPTwst?J#28E-+C1FT%p#Y2BV+e*ZW7^N!2w>--#AwQ&{7qXP^L2)(mj9!!%ur)wkx%AxvuPa|8HnaFHqK{p`vO{E(xnvf=&Wq}Dz`UIfC9nNKbu(zQ2<R81%d|VuDzfKd&uB>iVhoHdxC2fl6^K??6JIJ|B_X8iM3b4vSo`rI(3j1V8Ltns!s*ozf$O#64V~Eeh5a^GQ|VQ19PH#pQX<-wF)Gx-KkW9**L}le(TK{tYl0f`H$&S>jw3pb8ht%KS?d3)9ylbwN3@1k@)@CCq(!5E=a)XR*J>0^2!IHKM`PuBILdi)ssOivuc}aN<n<6^5pvM9Aeg%tcktlP!IxkLjaU8N*VSzo9vE#6xCBwgOZAJTh-Qc7mvIs+CEaBxJ84Ja<p8EMuseqwBp3Lk6W<jt<j2DI0#=TdRu}*ZS&8FPGN3*Jr9-@+&j!;sLsqSWCS7a}mw9oNrIw~n@)J?DYS<SA0#!BTK3r~GL?=OWEZU7yH)eOk6VHNin|A~}KCj9wu~@@Qd6f=)2lIVu@aXyWP`M#i1|<HVwR<ji-s>9wXvmSSX>RtA9P=1HhB4i;Hf1r-VR_$r$)0NA3^0px%2FQQm0<R&z2|+Qz~>HAgoXdQVII0aDEu9cRV&Q+Nj^-9gCeW&f*?l0;ZnJ@Q<cz7*J)bo*)V(rp_l@tz(YbPUAgBzt3AI>&Oa`k7sBCEvQM_pi!<pQ7k<3!@eq)?;-kovXD*0$-L_-VWmUWXuXUa>1%W==G+35WVuL-s8iik`WE4)&2mzeQHT5FGn-s%JR<tkd;t~{{BFG%UkX3r^4R+JJL4J(G4$pYvq*hWCR00@)-PqIG`#$2vVWO7SJz?&Go_VLWaFUk*QeTMGz~vOt?sPAq04t}!+bniNHv}#A1JZgk{RJF(XRPnK5<EXIdt1w*f?Pf`0szfIABMSWN&|)Y#xcPB8+Fh9G`6wz@^H$zT-Dycg(5b-qW0cB6A*%2CGtd{X;KIkoD*~q>A=?X@qiR?&KU*C@mCVOh|p(QM3AAhxW5V>SKVG$;cZBoI;C2)ky5caImM=-WotidzjvZt_!wHPyZ1_b(YZq9jf&wd^9UoR-gaS{Kgy`#r$icl7mc!WjIX#sPRy0ZEleBa^73<4p~cqn(>prv&TMzv1)1#4;d_0ntSWjEBs8YJ*ER(ut5&G*=x#{PTol{<J2h-rSB@=z`Vgb{&@JcUn>n6ypKB0BWkWaNs5B>Uq1~;7bO@P0wT5-usJ(HcR1Z$rFBS?6rz!kR>bE`k;OBmD6KK8z;!_YxFaPYU7~bJ{EN#Hs1J4=>2jmI>q_qp64XLW1lbca$55RCcwOX%KAkJ$`qZc4Bz7)J-sEI2E8Xdx`dsHG5)@tI2NZuoTBY4co+M3(Gwg6mImnoufZ!na3y(oNdJ?^5Z*gKyfC?!>^W&%U595j1W3m198l3W})ejnH1NAo|=B`0zACs_loziZ<ano_NE*xj0Ls$7y@5>DXe3{QH=?U0aJlSTxIezsHB*jp<-W(T9)B_m{o6y!GaM7K#>Bf}nH#&w{k4z2u-ttnPC_Kq0uXn@MYk21Qseo{3l09!;2rgt(1)6zTX+1k)h(JE0*!DjGLT_EU2^w}oD;;sgJW$^ttp%EC@WH3?>+b9GI)}D+Bf>PqTRKz0UX46TA#R)b#pgg3xU^qbeGvSpa+#qbk7eAcm&ShyX*0k~-HSUxBBmkPas}WKlu%>aG<{4-?y$c~xhMN@CzS~&%9kU*RyLzFoYyx!x$V5?_J}M`r1+rc51EGtE*pPtqKUeRTyDZ5)F_Q}>P{(p5Kh?_rZ`NRvv`3e<(h8H(iKC<xHB3tPhMU-P;(ZY$b%#g;pSW=xDSMvnYC5kfijvp{HdWR+CtR=?z*JFDerS0xNK^J$+*{qf4P<Gtb{yjb+jl||rSVV1AvUM6LHoLPTx>6s>!q7vG$Y)9%{4NSCT}{Ii7KQLEP()uQXB~kpe5;POTv|a9RN5di2#TIk^miUpR{h!zDz@3mA*t7CEwu5oPJa9R^%Na@(al&23La8%hVN%+x80Kpl})Q!_ez6d{;6ZBp-*WXj$EmDX$#n7f$9Ey@)zf4Pp1siFKbf^TMrDIWtp|f8ib<*f2vIN7EBVJvG!#!1!aL6DVyXZp(m5TRlSKq9Z7mXgJ7gV<TiF?aRq=lZ=}$E!zvc)H;0DLyI`H6r6ieMJdQVEv`sZ?%fN6yzi(WEwad8sZ^DQd8Mu`61$WT!^D(C--eX5$p?cd^5cl^sA<@e1%noLkDGkwt=%xXzNYPi=igWHk_@kts(AhW3;sC3fH>7O>0$i%_wg#e{)C3_(KuzahV5q>iy`!Za#vU5WHkipSU41$;MDvx4yEGGHWL!%4igf%{TFpW2}M7di7bMThd}uFL!gJ%L5H)M*lZ|X3u2F24fQ61hzP=rA-Fi09oV0D<b#<yM8p8`5q{!c9H_0X+)J^Qqrjc6D~zbiD}*$@;*NLP#ll-KOe5U#UYRF4G!73h|0IPEdT<^5ORz|JyAp<%RVb*91`&ePtWr_UCZ1(RHkoiQL4=G%*0M`9h^yHTw5$t0Q<@BNDN4Pygb?2Gg}?@&Kj#VmCP73QFAVOGR+gt19un^>5rIRc!LC;VWbsfqpk*Z=g)*5SH)1WGzdQu7MHnHmIzYrANH$Q=r;b28!v`|EY~@JIRFgr{hDBKZ7=e^-ue=&ho70T}LxY6fP^*WwsAFnkp9h1|2w;$5I#UEiirS<D!yr>);1IJ!W=dp4<icba12`~}@C>OLMyQwl7*9<$u%1qGEPRmo%XkDCw60Fld8n3q06G*wfMm}>heSLO=h^m!=vNw7Y7xIcWpKCT$KAPrAa*)nSi*%eg=0kcgT!-Siv`ciD<FCmbRlqA(3&&uhB@*N81K4i#7brJSpfZ;b;~gZ!hk=}@d#SMADP+@2r^hkxiE^>AO0|1zPh#MkTbt<KR=Nkc^h7^DsoDj!eV4z_CZ-UQ~uaR7P;?{=Ar2LS~Tnz*56|xdySu=^%N4HrKdJ4*+iz=q)7y=6fKKBxb08m?EG{6^ciMpWz^v2Q)uDTT5jVH{3t;=B`cv$fW|*4+Hv8Uy9Mc!*5{gVJ}XVSuk?;&=eBK^>X*bSaeD+gwPAc@_{~jy@cS;zbBYX!DaSGDhh<7sW_3n2GH)nd(JOe12NX4H+(>E!@=1qlC||O9LUWga2m#O-L3&MJD<w*X1StGKJN=`+)8hAbrE2^7j8(bHILe?}Xsghrnqi__<{9Pw9?5JO{)s&SLe^Ac1cQ+&II6tb<vFV8RPKLz#0Hzkz%xXtPU$}zjD#N}pqt9vgBD-1RjHRxuMc#Khjfg_eVNck9Kwq10sMCA{|mbgSHv7^aRUWYa`KtftLmwbq8!pgE5Ub2@wQE{df-fU@Op{oN%?;S25cNQ>BEtS;%CJC!e^s6%7UZ{<uj4uS)WxqAVC-s%s~7O;{gRE)OM_{kB81V4VB@{1Po*aw5UiUM1Vps0G{nHVy_J;oXB25wdKE1RV5Rzo>pq|3-B#(-)<jKFTVT>>n|v$j6mYd^=>qXIYm_uq@}*9GZZv8pC~Ij(4&hn`lLvpG}v?xxDo%pCR?ulKwgR{-(P+okFjrO4jd!y>OehTM})#1rP6OdA(ACCm<FN)CbZcPMnU}E!7V(>a6gD132(F_)c3|zuP}!t3mV*GJtx>P&j9x+Q)?#r!zEq@V2&B*f2&5~!Ghh$#vEk^VdB+g2MV#5K*IKdwW1RRYR%5RWW%~C-req&m5<~CS+{=xue1lDZ^_3T=P?2F{oaQD2h@VFenST-MUNURTIY=#$lQi%VL#%F!F}1=dzBMr{aYcoL!lC|I^N_Eie-tKcp5H}fq$mC%=$?DZq`a-NY+&f;;|xkX4rP84u^zutokaB4P8&F(<yFRT!HE1PfgOWF?lu7$ryrP&J#zllO*XDtApFe%5baLVCB>v`HGawX-trC`TTp)@Zov3LJtSG58m}Kq_=uCN`gm7ke)?CTTIwti}KzF`+_D<m!puy859@kA=M+z5bDbnbV=G2QJT$*t-nHf2)_TbD)h->|C54_Awi)nQJ86eK!ZVPq>?lqDr#jP9TfBc+lcgYLYWZ;mJ^7QBA+!07`1XW(~_I3%5w_~gJ?L$3_gU;ve>2u`0n<Mp{-Q_?Ah3^s4zmTaN~!;sIv~+?79uJxW@Vbu?uOtXpS|&q3X4+(=gZvByshr1TSdn_;dIri1YX1UPR#6Oc58B6S1ljM9foXc!+b~?z)csb3XDPU|9btZ>9g)E<pb`hgB1(O~7l_-q%rzVM0NpWn{c*@C17GHP&n#<%_Z1fQrYZt0A5tpI1Y8(8K%~dis;1ha_P&JmXSM0?{+k2GW&wt4~qC8QkDEIO=TQmJUtd&Rs&j4Xuzm?9RaYAG~q!Of<N`-*21^ZV8f>c7)0*_P0l{UV=^Qv6sX3PF&O13pIa*7w!uT+&%;aSo>B|jg!4v^iaA*D8U~=+n4d*rP*9acz++H#`}_j-JfcinbsO&eQ7Nb>vPstPF2>5%gvF&gIkhscQX0BrASA1K%gy*a1YJa*PJU>441AtQ%IjnZ_7_K*44WqTRo!*yV%!WZ+JY8CmH+TRg^fM9SJ?gtQJA@I_464l#2xkVQ>*R2~AW3pK1649Yq!8LK#X9ozBUQP`zSX;do5P;wU`j*x_Dv+ka2%Hm0x#LL)1<M4KuFmV_DvzLWsYx@o$Uy3PHaDQHd~)xFlkF5Y;~rC6-8iTvWhg`WFq2u|b5pX`i3I`fg8P+jWW4HlCD{WIdv&xDT&2G*I>BM~f>_rGTj+})wBtVArnPMzPeSSi$;>Rej~1?o||n=(W7FHR~6Ecfz5ccmaPlEDH8NH@?F_3yiFmH@okRf-hGzBsZIEZ1`HxAYPY>=?m&5JYN(P+Hl+(00RnNpKLFMJbjq<}V!gY3a8B&?o&!^5uo}&Z`}|V2{b7-qrnd3)<KY@<6bKCGp9JIzbfpcR4-4e|P^qsx6E;pChO?73sAEm^%WcFL+e}gd<GYo2gwHab!vCcBv%CSX^T6&%*5Z0^$Q8`YbV_jf5C=$8jKjysVEJnFV@C5NEqQ2Yny1Vmm+`-j{>G*v#%9UoA$7m!M24lA~Oh*U>Nq)g-y$=TY?0oi^l*apt_WgVbt>Aftio<j0#}soy=E68d7I?{nWR2J^eL7CQHWN$@_6d&>a=1WO3t%K%rhGldOWwaR4)sQ)~XxYL|h?l=xHd9c>@AnkW-E{V}IWnM#$*0QN!_@~4}24m02a^_(;C)@aS=vH)NrXniM${a6DMJ6D&=<7=J%@5-8q)lsAyAspf*C5E$Ho>I(Q@bS(6*YcEs)P9mGVttOkSH(%_*0o5shxQ0j345(era_FJing>709AlWnMa=tF?2BVQ=gdgkdJz*K~2gQ$AkS)yJ~3uVITQN|NU)yNuREm)H{Mp+x#Ljj8`|iMjNCQwwSxHNB~Je|xSr;>giczF3}xf>E-+nl3Li^cm%}n)2GRN@AO_waVRQi*T1IaJ{j%#*qWOl4H-i?JFNChSq^emX@jeHgPM*z0k&(WmdfRQ**Ie!`NW=)P8R~hIW_!_^pq^+r`5opTDYhD`N*`8$@0o+p1<h{m@f$5L{;jn@XCsaf4gr<zc~^vhHXtc_Ba58n<P~kM=ozZ|C-Wvu5+lF!wkmG)yT?9N0C=%>;W*ilpP9Su7_|h#5QU+*>+!zTM9TOY{pkWU<OLr6?whpR*UDV?nRZ+9>}#$NnZA=vR|UXkneWiDp+%5;tt9B$>v^{@$iY=G0$Q(eE)LX1J02n)RNcu@Z^Pfcam2#lahoZ|v7ZXIM3Snbv4gpjGKI2EtZf>PdR&**JJUBL=uq+#Tm>&UMP8PySu(U`b0@TnA|#^!GgOV7#p<*}_eYi%tA2uHplU#CrI`54Ez75zNlV9QQ^keF^hfGJ<^2Db8$cPH*!?5clu>@+kjG*|{oPFH2L$vdG*O!E_eLzcvo<mvrXpMTdxP!=pRP*~cR#Q=2<C;JzL|0@T`tZNnuqbFSq{UGsBHjJ_;TbwMKibP1isXjKjOWK=s87_Urmf1*H67JsnyX%a&b%#-!RDhYg*jb{yp%65}jBz|5AN+=hlNiQ@Iv*oeBPB=P{&cG)ELI~7`7Y~}_f*{@Hm(poK$iNZY_NOw6j6a=F#6tRveTWw?J;Arq?W(-va>uN;(KHk8eFPdN3l>mz5_q6PhFbo;K6Bix;daF`$CMv=0s%{zyHx=fpCL=ccqR&w^VI&-kOa`rkkImRbJ2}31DDBvA<PP?+J`dDp@~GbuK0gWQP9Le6lI&?2?EL}!RRR5U0t+P#|diO0VT^lD{4~66j}sMK`ZqJ)(}?Rb!hdWEawu^EyFa}P#$4ybMzhfB)_D;Y)Qg3frI%UKeAIqKx&@=<u<+<SMXjt$bAC+7$h1s$&X+@nBR~!Xb60|1)s!Me2>Gj>+S$J(oK=<v3=?khE&Lx2Zv9mSBNU`($oNcEtE7P_7Coml(QG&&%j~2VLViO(YAt?2r?9QPy_M!`U}B^8hm$v*)!rVELB$Td2;cYf^Z|<O24errSB6CFFOC2P+y4cp3OuV3&g+qjYGv>ujjcJ9#PddtVJ}At0u|oSkuC*!o375I_LT-nqZfAoDQo?DlLR13aU?duY_?seo#X64)b)hHWQ~!hKAU^?jT?*asVQ+H7PrNrx{DTmkM5LOy9Mb^{RQ*Qjp77Fz7b5l+UbwlBwo?<za8F!56q3ql9cApPqj6_ka`q*9*P4VSiQ?nbmvpEZX>iqst?h3FpvP;tA$8Z641sV@OiK-P`V&o+>rMDvLcQK1c95LOqlUgKVD;k;-OOGA*;C-T7m3w_At2Y({B&mNl!0cwMaF=@71NIjRPim2ge02M0lT(Pb^8uKj<putSuKTapq;;pn~=>MHr<pYMN~oEXV!1Yogi0}En}zgamb^E-rq(+Pgg^bzi)tM1gjo{t8)>+Z!2qjcZI1E(cR3?GEz(sK99MQ2fZkZ#2JmYcAF0VGm>;>b8!sw@DO0uNoP^+=Wx94>1GZhEK92pEfJO{p7$M+7Vu`{(WjJ!^YQ!T3DD?I*t1n(g$`aPGvfP<cPg0C=&34mMO|CU*EBeob8p$|?b@C!J*;&oJqQ+<);0YiZ7p5kh#g0`Y>f4th#w?m9nY`)Fj<h0MK4V(oFTWJetJR$i+wn+&+@A7m7<V<ZRCfO_+Yx57Gm*=H1yKEdJvq)Py2G+$o;UI1JG6BqT3wSB`I!4LqJ{=kL1p|epD=5LVDMk!pVAA@WFrN4*~QON}jGYljjT6^tcA3!OxF2)XBgTumTwoE<?lZartfjn@j2%aCCH3UJnj8f+wrhySid{*%T?KJ}3P=phot|A^`lpzp@#>Q0=Dv%XIkP<yuBS9%X(GbeuKpYV$x)*OM3vQ4>0^P4gCM+Q?VryFip(+X=A;nn^2H8dtY(|F(C#BbZHWA{9315B62)>pv0ej(95f@_}&KWkL%0n;+KYXv??yh{xLa5`AG{b!OL*=-A=AMCSL}2^CsAO0symt|(h)H~56`c&R-+>(asYYQOv3vfKlG|iR%K{gIkTAI~)6l@6!-Op+;#mkb5sS-XpFeJeU~piZn{%RY=9nPeXev-LZZ{35511>P?L~tpHZbDPd|a3v7#>Cln);pa36#0wgUEv|F%k^|5GPKI=krl!J4CQw-a_z-H$sq?WEeZv%T<=J1ObEFs1h70Zvr6#gycw)29sP;Yf`vql8dx)W=yIi>6ef!4Y`x+Ut~ki0Nig}>_Y()>Pf4%lQ&R2XXKt?G-ADWX$zlT^|N%G*+B3>?E$Q+-3-n#k|o_zvDyhG010Ql1hNxuFq4V7ZSETN_mRf#bo-~*TuA-UM8Q~3^K}%>FbCLY|G}}^wfddmX7;f6zpfdo^`FYh#;z!tv~X}N;f(>dTsVm{2xguO?9>9CP{!`O?kN}g${wcv)>6&i4h0;6zBo{=|FNglWI6<LDR59A+QV8)ZvyyiD6Se0RWWnP8GZHD&4USDQxsATu&04GBF>=pS8U*A#~0egQ26e-t(%$*2ZZDs!)^CsNnppyEekMcE5p5|zDa_ku^NV9b;_fTAP(R`23Z0=?-p$Tv2Y937GVBf#u6o+dc}L5qq!ud(SkGlM^@$K`XWzG7{sQf`QU(0W!+VYmgBxBhG;9?P@`kbT*6+7GxXNk$m2H2`hHsn+Zqz1{U0w1B6ISW0zR|udpkcDx~K5FMLa)8E7F1iPyerF2~4DU%wb#KTUM`)v6HqUzbRE6rPJWxPR^ay5-f<Aoo7#JIX3)sR^=T%bKQ-6A?_Rzrm%kUE>+$d0gy#{^ag5H(t}aR7p8QmZYfxyoga*C<J7k<p(tIQflP`G$*@6QH3Fig92=YKWJHO{$?Cz53?<cFdC&Dp2`E!DVR129Ota8X%T9TfSV%rMG9h@CUZGB0m;j3?P}d;u(Jkq1wY(y;*K5GrB0k@*2;%?cVJHxLWX1_jJ=yJ09&+GN@JXIm!*L{CLjlf}C(^T=V~}95AjQxUCb-#^#<9s$<uRbAL4?SbAZu(&HEX%OIdBQu#f@;T@@5fXC6~=-;eeQkTNQx<6F0eafr2o(bkq4(?Z{h16T}s%Hiu@h9Vh}%-qfpxBeyeONCDVbp_8#dT}j!E{%24ehfFXAPcT3rX*2dvr&Y1{DnD0Ip=U0{*yoG51%lNpnde9W#`T7!$y#E4W)YwLCl=0$c7P=TR8}@Vc3-z*R?b+~eJ-JO43yU;52z=}B96{bR9U@y4rLixtcH7emi+Ne+TMmKJRGY3*aY96Se_b6;eg!&@CGpK5zXMY2{>X-sqtM@{kaX3Tiv-+!vCIFNU1>L>kcA12%YZ+K6GLe!*=3WI4ps0P@dY#UG^B)p`t$(X)@l^Yr@e5<t+`XFw)-2z&ri(V>6t`0)euZ(CX8ln;;Lch?#rl4~q(Oc+|QBHXysr^~sUr1y2>nE65~8Y!`=wu^QxN|N1A0t#~V>1NAj5YbP_=3#1AG1@35(=9e}@OhT@I&Y`-{6*K3GD~o}YjWiemtnqxLX`Wy7S)o3sAISt9^yb*(@^yW{g`6-$OauG93$!n@&rJ7YI%KL7!BsBsEsKjLNSc^`)JE!D=O}_o`;qn27z_T|>F^Ss+{`hUASg3S8#xJp>k*E@(>}MLsivy*rzMV(OL0)9QW~cCy47WYYbBR+qp(P-fmKnr>|ixA5=(j1znP_4J&?2lK}RfQRL=UR3V(V<-O-;n1i{{v{lPLK%}Dv-RYjF%fv`!05Z-WLCIP~fZ<UzEP8u_iS;IkX>Px~zOhw|UG#Ok8K;+x9X@doIG7|@j1G!}zf?!0nxS$5Mbvz81m~08QGekS)i@*w}s*TCgGfgu&W|jl1FoNn#8b-DQ1@Vp|wETt6f#Y2xGen7e;~-$*dNyHW1GDp+3$yPhyH!uP4Tt-pDan%cZAl7&i5Aco0|V2ouJE8H7Ixl5{*PPW6sl1JQ}4)y^=v8C-#bF>rzl$r9r|7XzBu83cVSo)T%f~rk^%yG#EfB7HEK+jdsP5XWz^X+4W&t4M#3ROTc12p;AR$Q1>3hUipKA%y#~jVhIk_rBN{F%?U>npspT4A<|hp$O}$o)g7KOIh=K*yD-T3AOu|)g&2jYAy>?~+`}YMjN)>4qC)as7EbK=ALwX!xG%e%<LbzgeWO#-X|CBpyv=8(JaU^+|L+<g>g!34?EhU^~NSkZmM~{Q8$A28`gvV%HE?0S9=n><UiA<>3`PE7>UPv&DN!*|9p*6a6e_;!b)6<6^?8^lz!Fr3)azTG8m(it0KE!z{O{Iu(Y@<H0mp1#Co@b-q?1BOy>)p~#{8*0{^Kwz54U~U|4yC{}c=33O1h5gdPDl=0yo7}X5Cn1IC=46N2{``K5}C-f#TOB?y~geY-4hqWvu=!g%XOgBK=u?G&98okBZM7`M~xmq^-!+BlB4x5h}#Z5xZ2+01qcDgT;?_lu1M$;%V%*~E+L7WM;YsIke*`RD(Lh?OTw{x7Y4IN#m0B$q-ruAqO5TrI0vRuFO~?K@w(6HDvE;poziKn^*~yB>IdTr5jeK#q4v13UUTRejdi<XvM7{QtRiB8L6c<Af~pT=+iHnxp~l8fSq8##HTX35>jW?1&!m`8cf;&F271gt#7pv#q#j<?xD>j=RWR-CW-3+RW4;e$)QP_-FLEY4ft4W&xhOHT_ucJuHu15dceYWUw!XPlad;fdzMydno<3{~R*!1U;LAW~oIYrk+R^!f25}B@MZpYVi5%**_+Egxf66*a1dr+uw3(_>HUB{(_X;FVcD5WAjDZK7Cjd7lMMMBb07C%7FdYDf%A`45u(X3E$kz!HZxCB`Ob*xpBE$<}5(dkP<m0(7>-z{+;~{C3H8><eMQ{>%2tP5yp_d0g8ay{^Fi8hOg)G$$h{qP@E%8v_YhfYpFsBV)04$w6VG@HA!e1CAMCfAba9~(z21P;vodW^QksvI>Jk}n_c@Gy0Asb5&RtCTkd>lVvu7jMB9CdRNd?y5s*wV-39(Eieh)`k+ADveG?SkjzR8x!#S4_{a(=p}{>XM?U<3zYvBAlUa0bKY7zzRT)46+Eyh*kI{uezPk#d8SdALs~^!{xIWrwJpxe%OXZ`d3cyA|JXjf5~%d;tQlF(0P;31j=a1H<dCpCQ~sOWP$Chu{Fjs2BD0AK*Jb>tZLE$iCS?A3kpO*9wZ|z_VGtXOdXc3{q~SN=-TwUX79uxrVtS$BXlgxJI8bkv;``nieWdWtfK(`E+C3I`oi?bd_!7*IJCqX;(;W5uk_NDmHQ+yq2YP^NiB>qjT$Z?zvt#i!KWw;hBU8TYcIg0PY1S><gO^V%`RQ`*;}%$g2958AiB@ZxSt>}Ms5}El#;xlsov(iJzxu`O&<cU-!3_hIF$)yHEH;lwVU=%>Lms6Hp|3neqYf=Zd2dScpMqeq-VXv7OaZ)anOSh{&ZHZ#!6Ac9#DkRu`I;pB&{FcoF$q(;Q9t!_fVb0hJC`9`Nul%hqE#g*)Ws-hL%SW;RRUaUpvyA)ZRq$b-&KuDSgMsLmzu=Xb%5?I5Jn=;$ch<F9WQg1BLLf)_=v-#4{T_nQbaWj`$td%wNV&3X+@zJ=K5%*-v=Y30A0p4wf@{C*wkJDUkhOY8I|#fqs6*G%z$&b+H*u<cAUjv;FG|!g18y9J{qjJ?b&5@kY7HGEK`0ZeD;5h_N8n`HIvq97vcsA=gnm7x=*t6+jf2q2o%F6~aK>NfdgdImF%tHf~EpO!)=FbZV21I3>o%zvpAUX3y`9iU#~LN*$NtKzsvsF8f-f$+wfqO-Loqf%@h7Q4b%oE;|`45;AG)rZI7km3`2JUJz)>BN>zPFh|jqlj8tP<NyR-k#*$vQPQxmq^RYf5;P8yy{B%aYhMB0RnkYR|G&n$aZ$M{JNg3I_eG7+vV#vKMjAoW#&dL%I?%zX2(Gxo5hOUM+tM^oCp=#8Rz}SrXWh}g_q!n)hMo*62XAc%F8MNmE)Bs5_J4v+sB%>h7F_d2bA-aMyi2=T3W2V)m@r$v31EWbjYbq*>R-hWGl7WL=ulP}V2H|qv3cnOV~A6gbjv0f5gG-Wq2VbzWsYA%^3f-FsnE(R4e5kbJ$sTk_fQK>q+~XvLR-IDDNqQSF2j1!mY*E)J%(&d!oSNuF3uT)#`&l08*bnDG2D+p1nPU^nVuO@AkYrS!Nf3w4ZN^x1=)%Q&-)ZnKQlhXo~fO#R^u47px@WK#9T2*>mceuSeK2{$I!EB$<hMU+gM6tGg-iy=OLi8^=b{Lfn%0Lsh?{#Hix8)K8>*XX+dA+NUHWXBQ)HTR9KhxOtG1!8L|W-WKU2PBZL~??HPm2#822wdI7<&;K4Ul@aEq8dB6e27+LfImy|WyZyLYZl`;sV=;m@XAK=G}4Om{7NQ|+q{DK%J5si1Y1C%fT#?nG4Ae9>dVsntAz&a8I@CQRxP4*~M{A4IHl`kU_*_+6yVmzl5fJg#qH~=*OHvpoPa}L5`FW9%d_Ijp&mJUekanK5R&NWA(q74V*G|L74{~DXYCgy{DP_$t@SixKovWgchJ{YJ%^7yyzUN3cB38<hxQk{IC4k$0lZt-yzVUE=q95?@s^KUNRw>aMnXSt5u;|ne-b4^>9-tULO1Sk!z%OBX49SUGeUd5U}-*3^D;2HIjhYH;7@|{$h>zv1zm<Byk$Wz2%{(T>8IM5ddIGZ{5HmN>tE;^+K{3rM_YeM83i$rcZ2mV@C&2W6rl_LH%kQxGY4YoNitwL&QH!s{MnFxXIsG&BSENejs0bwZ2A%hSh#7TP6&}hm;(lA3LGE$ftg<%d)>GIRv6I8EPtcV60s<+6znoe%T7IYoDKo7bLn`j5`Mgu!y_#e+K7E^2GU1l1xTt*@GN&Q8S7#_6nyDM(Z#p!o!vQ&ifvDj3D*mQzVW$4-`P0kL`RS9dsd5}6CsE|gJm!eI3*)|Ao@y?Fq6BD&!3y1Bg{xosliuxU>-Lb+|J-kO1GL2nQK@3nZBs*i66oOP7wh}J_0?(q%>sVnY2@!S4atc<|teRLtE{PC+qX7XFB3{UfJ#e%J^aHci;HQMN$7hm}q#OpA=@uU|f4(JT0NYALQW8^%AKecI>Ty)E3turLg5)TDG3BV=oOACcbd#-XAXqq)YH}^s_+d27B0Lwvq$a~5dYCP)W|z{sBq#Es|F&fUGXX-w;L_tFNSxG4B4YFKvzZQ(h`!s{ih95o%OHsyI{jh;1!-By!xN?~ewL}C8pK65-2^U(W27YQPlMM{?~lXfQ@jO|!6LMO|IxI*&@jo3reArH2_6t4=F`QEN!+ktrbnVt5@yszN(LWo8<1N;-ID=kxG;J4BAZ-p>RJ`~nsch$>yH75BEzybJ%0LpAYttdOoyq!r@;zqQ{aqO2Se^Cr;U9oW=agr18l%-huqHk&GAMprPz`21&PdOKnA5j5V8~gf)KF~uNg*yS|GSVn0zlQM|yBfl8uUen_0}a#D<c&Qdq&Sgl4*Ugb$x}XxgKtXG~$JYAViTdm1Ar^B{r>e^2FEawB{+MXgMV3cOxiB^|`a8^k_NmEKhyEhtftuJe`e_w#B1JUvVM_vd1{9z@DUc_p_Y^d-c)0P4`t2k&SsbAlXLL@Mn0L=RcNE$X<yG$*&Nr^Lo7Ua?|<7fjGtovhk>I6S6d`1d9jPH&<1vYhW1!=d>Nb~%W{C}`Q(;Ud7TxP`^l?>aMt*}w>hX$d4}4sXZ9$eSu%O0H<BOs5dG_m6!hEo@f|lyktMGiI5X9~%ebIB3skL##rnv$w*fen8`R`1&y9U|!k+%hle-lj-y1sgbF10y)hB){D^i5qI;z1<X=E{P6E4v4%i3MaT>d;0HblWR4gi8w`8tG_@S}fmGt{7Nf5Lmdqysz$PJ0BwhY02Cg5t<SXoq)N%WP4qn9w$p0#jycRQ^AyQ6K7_SRtD||WQtU8<|8m~;_u0i-LFy6sOf1apf)1yHl9$-)oLGup?p)^H@mnIJ{h|g}^yg?_*5c@JOR!P{PF0ix+)DYcIgDJph8i6C%c%4Swgc-=Wp;_n8Bx>)EjI)b4wZ%o0il~29lRs`WeNIb|dw!m!V`2WwdVL_G@rChLL199#L3GC-yP1{%V7!x)n++gXU0Vmt<s#~SB|Oy}=-NCy<sE2t<<9XV<B@XXd2=`BUc=4QB?YWDC%8pYxc`FF?<^b=@d{ziPnbmk0}utgDRJ<N`4%oe#o0xz5Q4fCT>E+gptYxGSN4LdJWqBua;8%Cx=6tax)@dXKzsswz)n-u>)V)^J!sI*!qV;ob+8eYI#KdH<~RV5H$g3Fhu?d6VU}pQfoJ-WPvn9*5C6-3ncer{+2&S+sN4(}BhTmCIrxTOHG)=U<W!&gvx{e;HZ!j3`qQ7fKb;xAPqL;A7&aAK92ZT65eL-G0s7DkCOZIYh}#$dSg>I255Qs%8ySIb9T<+Ln+5Q{O*)%kk-4tTw3waqya1W9msWOfZc36XSKA$>{~!H_5_JMY0y_eb1SU9zs>-ZGOg(0Z9N{LVnTn?^ljXXL=VHs2r>a_<4LFF(8pJ4EtEz`{OZkY!O<x(@c;=XhHKsvSkmy*LR>5E}7))z4M&ikNV*xYR8xa{rXErfo6i;7y(-Hj-tLH9AJ(nXYIK94+^yVR_3}RS@i5Mor@qlx8{$rvtlTP=TC;QHkl9Xt4`~(X3t*R4){K-wvQ_h^6AtHK0Wej5q4}}7eYy$@o2@;7&0Z3N@+4U#fZ3hPt<TkM2ItB;VN)8+#k(UlE8v;jX&;($xF;VH%m{Ceon$e|@;T<%RIn$O*=R%R0KnQyho8#ySClFR3<UmX^iJi!an4~Aqgg8}1<`n=WoCRntj5T5`*`pevllDq1UHRDBf5!s~7!2v^v=Sf@%F~UBX(2uoWOUR2N~N{npJ5uD_vyVKTRucsAmVr`{l#-aPyhnN0oYn#sD3Ga1RxF#jsc?CFQrtmOSUB|uY&|fqnB5jHu5>E1PKosT>r0<QW!_AG^v#JN<1ABA`3j2&^hUx(td>KN^&}Y@K7ZT8qsXY0KtIB0`J(!KdYy^J2~f^v%Htn!E~o5RqHfFvo&r<_)f6(C#Zw8687k;{09jR5{CLXsxtbA8+k&q_H(%_6+Ow;#(@eA!^DmYeB!?w%mxav6C%kv)CRV}RKS3UgM<bSQ9~j~g-j?Q0RtF-NYz?Ap}~QGtZ_c3*kTAsguYg`gDKU>0S*4U;Yv~T5>$XpcucR<(u`Ev@Zhk30|!L^#8Tgj>(e+Xl~$4>fPil#F^!-)86GG=NTBbm$P;$L3nUyl=Z641O?&7Bw)$&%Jp+S_WVAPa-#S$ytX+X}I<!~9iD{%1SMQ9=n^AtzgB2MwXSA)gLqTcQ;Wh0;j{fzj@>DW)%){Ymqm4@iM{2AM4b7xw?u+uCFJvmr)3USfRA8#dJ$+r@y-Ou29e(8Ysq_rpr7NFw!&OZ03t&+dRm=8@EXf|}bmpUCn5++YJ^Bo^j<u|PgilylpMA6>@*?^;3*<5l`Zq<#n>6SGwYT|rf$rObUQG_Vw7lt<@ku*iCgTvLZ@P#^IX5WdWpJoUTWNZ8_*EVzS%0{S#1DObD3!*t!>i^d^pQWQ!OZK2Zp(PjeK=R^6wxv!G^48*5u-6I9y&W!w4^e+KB>L!G8)gri)n55()8J$t;ln-csy~vkhb+kRnG5B=*<^>X^NzZ6Bg|fi>|m>5(xv@BhTU@5-8+K-%a{z`#4c2sHE+TJ?V?K(&t)(4oBUEyveRJ@`^pyhvntY{C`)cik&IF$CxMhbY|>4V8xoVB|DZD`{n!`bp12=<cP6x4BhTk>hNCw_i&9MsW5)k>CH-#KVZ9#9V_^*&3sf;rWoVIjAKc1#(@vx!2CGKT^m7J<P^fNcC$jM=j{s>({0S4C3*M)B&k1_aX1-v0iSai7=7EpTy;jt4~!BsN@Et&7Ws;9MJK_5W+RCn9aqls<zJWkWm%eXT`(CoW!KBD=Q<VC(<NG;E|Z5<RaJGzrr@SUjU~ab+JhH+tK_iLlG7NcElE$nz&Hh$p)elQr8z<rIX+LlkGgriHE1QL&((Qxk;``-yQS*!EljLbEDtt_Vb9lAvQ~RfDq#P!s~>r{hvoZwT;B)2mv3_+J9?W!=o<9gxwA&go7lMWEdHKW`p9~F?(l>fls=RB_c$v3@v=#dZa&vHdKN1?+-HuqYY`9?HVzmC2yjkXkU8?7s!z`GV6i_q9O{#X=8JuDAGLIyS#Rt+B2xECeRB6>Ys;{avBVc$tUo~*T{95LjyjDP2LK7zU?PuNUg%raL`;v*L0EXQ2($bECY_rQRdg=PpmSAU9=XUIte<YqN)B0I#l?YrQdHRLc2d{*-na8~mS|m$iVcj5h$>?_!}`gxa+vD6vL{b4*K7)$J~f?X?9ym)dPH(;R{MlZg~ny^sbp$p_381!$<Xq!OF25r^?E^N>SE$lE^IVYvhuHq>uYksSVTXONLZo;T3S^n{n|fuXDA#|%@G_m%8zAq4Dv<#kbH;D)jEb#Mx`2aL_}g5Ow^3Qh#Foj(U$@n^{Mm|F!VoWsGv6{opW9?H?e&CIukc+0_(HxV#em{WDkFnoMatN?B2W6A;r*U{~8N>6wgb>db~JmZ-QPXS91HTd}N%8U8?9Wobw}}@kI~z`rv%7(pKfH(9VA<%{*DDF?JhCS~68<uYb$g;W<A~@To&wi52OcLgA99^*qs_#3a)4(pJNUdpdU|=Pa>5U9u0|+INec6j7I|Pa0H`FPi><VdM`>{wnQ>Yu$vz6<>7L27l<P_swLP=+z0iH=lEly=5d521bKit}53cjSP9(<Y?L1E5STjZ{WFxcXpO@c20)r=5mU<lu@0NYc67&++aaTOE6cKeSJzG+{u?Kn&Xv+qMWVN-#nnbzR;+Ot{PxNL&M{+3MZ>XtP*o~R)H3-EuQr%%Zi)LW@9yFWn@&ES7~4crFoR50eX1BA<(zy;J0j1QMsBEnhtM%U_cBbVi?Ra3IeOgxx67~4bdU7p&_m6h}Jmh;Q@pJ$?4&`o|$Ffgb<TFoFrQCk&!X8n9&jKKn7O8=ypu`v1!f6CnuA9KZ$YzIXQ{1{Y1+6lPvRJ*L7VN)h=`JPLn4hR)`bJsAo}<>%#S{nf1iFDeA)2P4(4znoL}Ff!O77RaI4zXk94iEb3(&D4`z4fv`zWpllMWT2ToV+nN@YvrS{0$t7kjqaqcts-mj4s+Le~QL2hUK?>EJ{8SXGY8jZylfbMiF6N4)t@)69crYJ@2d(9KKou>lw2r7rQ<Io8x^070Q&E0+&=ej}w=^^Gc)(4TZ8*=056UtRD0}W>tq?nHkFqWmIdRh)4u@(xU7BtJI7%&$g8BJbacr6Le^c`3?rl@55ZZ5Yx|9<2hxC6+Zw(=o@kY-zmZA&^{)-qt7hSdYwj9OQWU*1E%p+xmE-V*Nzu$TR-@_)3{=bM?sH1*fbgw;2hA-``^l62Ux&)(#?oubC`LMZ{+KXDPd6H(9Xe1mzzo*laWVE7Y>svJX`1tAJouH7gEC3z>l(eWsm20KRCV&FNKmaTv5=%ug@jy?Ll4B3F<4cuGP$Z>jl!PhAj3NvS07xJJ000mO0F6Tw9SmVTke<AK02&`uNFqWyl7*=pw}>O*y#C~5Tu+4+5r3@m?_&v!oCI+d*F6~dxC*%WER%+cyJ1-M#;xkH4h$I-vJqAqP3H<RFNI^$Gsq=9;WX(96WvV!VqQOG3E}I*Wp=Kg+LW{Hy9*-b1<wyq_|pOG+YJvE&PU+dIb)BQKn9<%^`danJ6`)JMl9Pq_+fJUm%g5o5ZD7-<VvdFUMV-=dDg@^tYhYX?xjwyX?gx!%6<!ZD;LgEfQ<JU{btX#fS?N+WOq&HM2ox8A#{G~G)T_{U$8Ld2eX>(%Kjr3kGty{A_?0*&(o!&lH{gBhF^@O3Z6H8*yTEJ8mjI4)UkPAi@N?)0D2#VD5MIsu;4LmoNAZQ0x2(v?3x_NryZAWTMLx=AjmD{Wu+~GO|=0HlG|m_Kj#3&P-l|CHsNmoFxpinmCaUe*-CX2Mi{bwV9p=LRHAW)u_c<Cv#%)Q2HSk!JVbS=O+M2PZTcDF9yV4Gvso9466?9{+g{iSOONq1&-Tu!Vx)~ra>ok0GJUr)@i<5!r1(bPMI8%82u?P968qLWS;K?B`Gj9o8Jl8(pUX`hKU{`)eEunRU>SOuq8g;_J%i(7_NseY(cxeUb7tAUg6SHF`2f!45m39Ow9;OzlyEyqd3H*qNZTrQWcMciF?KwoBQhW+hMV<Fkz{>M3XR3F3rVd&VHTHI;0d6EsQY8sZUFs}8YepGxGQ2)g=v4_IC!K2C8$a)`*0GqYCc@4>1sa2!WdZ|xit+}Ludq8@IaaePo7{Dc4P7NWEd=+RIeB5`vk2*#dlywt@25S+wr#tdtC!t8HWCZ<C&C0XZT&a{Rk^%jtS5ZhYG!Wh7qsb0En%JsCFjqyv3x#<fIel661+)KO_ZV26H)`@W^da+D6tua=D&1ud7>A@Qk%9=_aGf18&!wH8*M9hDDI(oD2Z3<Nc+J?q<)V`#_!m@ZrQ;#t3%U()K~lz}y9FJK^e(&#79nArk+FQAUlPk^FpkjCV=VD?EV}-SJRjc?driWmi@Nu?+YiT{gyb9*E0XAVUnRGwt({TLqAz2|p$}wt4Ipr&b(WA-y~%o+aW<HxEI4CX15AV&O3xv`oOyIuxDZrb+dD^72e=QUC!4g8HqWYG_Zf(tgNR?HTF%6sgVAio^K<+v#&dUTLzOY$4V=l`sz$b(T$sBM4^b4wzj5yhb-k;6fj|RZ}KwRvj>q8r=NcG>stggyC3v90j6R10|jNYvRa!Cs6G;B1`zdS?|E7m#$O;H>$^4D#=bnbzwt=fyDdGllWpy2x^@^H2KR9d+!EfsmAi<4xkO7P%s*P!TnIJPIAdx`mQl}_l>Jty^(VMV!@p&>V6d}aP@U;<YKjt+gOs$IN){f0o?@UQhUY?!Ss{E=OrT84>3sSI=$k$mzn=6))0Z}&+NZz6XyDer9S5MCxgO?M^>D87BYzpWLl!Wwa{wE{$BNT$GyXmA_diS-tg59*N&LNjI@>9#O+Mnj@i2<t=(l@hEI|J-df9c07F>aRL|@oF1>=?l7Xu?D%f>0GbzzD`xQGZ{ed#wNT>5Xw0=qj#|J-dNs-b>0&$(2C2=}N^frs_7Y1{_1naDB3CmbT-WcM7*V)CaGgBT$fA~j7pT(EL#m*Y<4?&(>zb!K?53BXVo3*`?&5-TsGTnv%yFx$QfZzos!V}Wr8}NS+pH=%y0OE{#E-P*GqGLFl3(xVx%6t!BL+Xt9MCC{B1<F_h;WD!^*lGi}x@0WY3WJJR8(V!)G>C^vLQ@9S-&<~d(vYE`la5WPW^xwu=?^lDAV;Ty1ZD;|RhwUaNgx$G3`vX>s`?>;o}~tmo|MI{GKYkys8}9Ck(9_Pd|i}V*C>W}*MeRV6(l`3+ZFN?=Rld`V}3{w9zvWSh9rLykbR<(%~yRq(x2*BNm5Ofi9*i3)O*<6C}g)1;vTOQFBpuBb{6sHc4GBDO7GnuG{!-A==vw^b~hkSc2b}VLA<bsX?fF;_(mRDF4`g@A)UVOUX|>Cf#<~|W24j;N1jqj1izvj#3F1A?*9n<TSq*0dp1ZkHG<{v5c^IrXsDHA8GUZzgJ1mSCC}{E=q_4wY9(i=d(My<tUQs)zt62}ty6UxXZd;>rL*{tJ6M%LTB3w%WMTyjIWGNYmgI>HH}gk<D%_)kZJPXEIWlKI7(se6{XeyW3jHBx``1}Li>BSHC$~SU=MeEGor=|@^V_f+85+P!OZ)uLI>Z7_R5UbXebsxx(fbK`;0xW<F%p4_l>tQ(mE>xzxUvwjEC4-evzLWdM^}qP(rkaytRA!UUG1NGM<)?0#XEEI=ElK_c-*g{vTV2-60K`N!A3bmo3LKo0x%ud-hLs^)V49Q<VCF?uYo5-<75oX-mL~qnz83SHJ=9+aUWK6cFQy=duc5qn*s`2_8ct6?5srjz`_n~4aqhfI!Ax&xX$etf*g||hlqA&<t2Pw4i{Gfi}i}-Pl{geFdI@}K~G_cWUS55JLj~VxYKI_td-pc1#$P+HkS50Rh`L*LxAj03WR2^Q2Ynly_Nl-D=+5~Y^9v<=Uvv<D85F8$FP2zn@|)BauNY-XB-0LHTalb4Fo*!IGlhygX;e#8Ift9O)`v0yntpX*72h^NuA#WE5xZHWf6Xb7l|JXix;y*th7x_>NfG9ZorVj7FchHd#%Tiug4cTsz5Nb%<XPlxZ$Zn8urQDmL4=`Z3aY*IwW9x_IZ-8-2Q>^i;Qfnx+|>WwmzXVB-(w^oJl#mpCLS>XUaLz38^i`0qu5=3@9tnurjk4@CEbB83r`^OmG;|w`M>docq)cE)&hgro%uL1+DHTn}Rx3>bDbxn>1qid#dKO#s>qi{!&@z1!;5{mc(fZSB{+OARF2-$@J?)$3nDy@SlY@Yw8pk0ARDz)VdZ@XKAF4qoLRxz>PjV_5^5(oeF2cPNyQNNnIt9l^rlVY|vAyM=&2)Ev@d|l5^O{Df<Z!2f2eAAu77TjOCiEb40=j`3Qq72S!5jq)B%NX>Z9~>Cu94EI5Z}DB881OX2;+P{1;mouTUCerV1#!e_UN=2kH*bhS*t4e}CJM6Rh|#cM52Bt6L^lzeXZrA>F#5p#f#oSy};QYgn&18hFoeUsu4YN)x1)j(|cR!DJ}dG=F4f2c6F%iWUtAsI$1`hqRMcXj5+8%qd@619I~V+iHu#ag9Jy!7q%*!Rv(9a&%`4Z$aV*ce-Awfk^Qu+&9YUe4jbOX{^LDj-Cl#v6uMlNf_@wA?XZ2|o@zZ=+18O*>UKVHps6b^Qc3IOZ}>Le5GMH7tqbC8WQ|N_IM837eurW*9RLSBcmCV)7mK0z7UW>|%pQ&;)gX?+`+kqeWc_K63&K(|Dbb?&VJ7hRj@5o;M0J?d41(_*LLSg+i`VtdW9*S3k?!Rdg}i3(RRWvfvS7?-^S-jfRnRuZP2_XW)$J(R>t0TCg&O#Muu`i_-T+^r95TS(?s0(8|`MRk7k6#!5c64y81UHo*s4aPa_ZtOATaNXxN=sfA(uuiAi#pS8z#RSZ%8>9Al})hylw@XXe<Gj0o9O63ORsD!JD!@)YTtkVhR2$JUgTnYoxo`7g%9Ea=3H&U#$d<nu35ki^qV?07Vjf^kW)5(g^1V7pqpyGDhiyUEMLp(Rzy)QH`ACt$yy9fYjSnU&>d)-5L(5{*Cab!evcq~T83>M&e*_%+L!K2=M@_Nj-fR1Uw$PfVm;2MQduamZFP6WCRC3(L!5j?B2xI@tpVMt!uyFuvu{1sK^&Z3zGVQ=^CUXcixQI{AJ>6m8xMP!%7R!I2hP^Pjkf8YFIvqAS)l7o>%KNFx8sQb~Pe%At<K}At@F|-LWzf6bDDGlZ@23h^Afk6jILH`JtrUa_{8HVHtqz&)Ya^T5{*Y?Hma6aP5KY2e779)s$6}H;S-7&CBF5qy?q#SE12d*~6xkI>%M?_PW(`mdJR5%S-fl7G&A-y*le8JzW-p7woo;y$y4na-S9Ge-Y#YbEPA;&fSwMg^z5yr4~3*Nt@WFjpOz;rj3FJ3*VI?nwcL7)>fJGk;`AdVpTbM%E*iC|A^Fq1I&JHk8=j0RYLyk#HWie8C^hEJ!iYrJX}q75-L1i_X4p%tsl1&kv~hk|Z^&K~1nu&Wl4jG;C>w|6L##G6KcLKfXhFgQ+=xTo9r1$;#}ngP3V3u}&*d1`_L)Kse_ONTIoW8OdYF>Y4>BotDSCc1x%@%rp9N+1r;(0@>PbRjv(;EUD|a=b!R0$bt0rbq&DI-%GsY6d{mG*dyu(32=L+#%@I?wK0S_A(`6O??1t5{@-%?&FFJzQq8Ox)l_UZjv=80s?lF&SPpz`G<Z$TW&=5m=OOSvuYPskw4yoU#~W+twj#*)`X!Aqh|qsOz(-f?f@7C04hmr6gn;zbXf!rp!$~MaZt)!Y$#wguG>_75V`s~g(KWTbCQzQ@p3cyA}=LTQu<aoWj@84VKD)^?aIJ?l$=M3PHQJ_L=V<i>!xuhC4^6Ra+BPeTGpudD~sfub0dtc8zeJ|hfayBk3nw<6@PhrtOj;E8qO+_{}QOOe3RWUS$RQPUvgR<JN7KZmbU^Ec_C<Y+jNm!1e{7A?-^D}3DFxbJ|vZ^tq7G78{ij3*h1tSTPEk);o=D>Kf{GOZ`)>6d1jz&*H?mU%c=Bgyg2Ci#WgzChDM90hK^k~Ddm)3?`FiYEXBK)pD7%i)5)s)(PG>MVRg3vi_MPvVU1tQ8Gk%@bGG88teMV-rXmIm{gLYOU{j$^6HEN*-i_Y7Q!^Pf54eKujwqn0!G!D?>~m1OXxdjwfXD440Zv)dZF|9WQAKIKyL4fHyQR^4;jXpTXAp*NT;A2Lp*dTf0UH`Xhwk!^ZN;F0#sKHdLbNJztbQB`pI{po;`ZpUt|#Zr-&-s%UCI~8FeQjRbc+UjmKg2B9aW>p4}x}sLHl?qqRY<Nm98k2j6rdNbBm}&JKXYDTozqyeC-`g!pIeiz*FQ(WJ`85nPLC+Db(|cw=@G?iU~ZcZpeOlft|${->hN`jl-`RIx%r1590#hd?IR;JYklPIp+MX)b4GJ$Gg<st*vIbz?v>BGX&f_nnE1zs~3-8QA7OQ3BZRz>)*~!jj`0}au{fZFE4Iar$r1rthD^V!GB!`dgv8;EZ)#<Vh}{FjKJ8zNfwx94u=LIxp>x^NmIdqB+UYrKNT4S&>|G-rA8eHyMh_exb70oJFkv~6)w!hRN;Hq`lz+mt*TwdkRoQhA>d|hEk<8+9yq#<6G+eqUmv1rxeb$1FrTXFne2FPMbl<h#FDs8PRg#~w#JOpfjs}fQuVn9WM}~)!W`wKMLm_%x;V20(w;^n%;j;b`}KX!<bh;zP3aF!*^n>!l<MHwgAzT(B9I9v6;O~-*f{mn3aTP#Ey@r&%?~vEARP*-3fwK?wmn_x869H#p=6()aY~DLeTXEPMcivu01wveZ$wUiQxuRj&an0~#@0mY*G@xC;IM*ER-v|r_pnq@y%?x`dSUMjs)n|28@Vb;O?Bn6G4WT+E*34@X_TjoYf(u?P^`N(Kf;ChQ1^B>S|}0;$oJ3~kaJRKxQzkiBs-<PnVZRu7fr-8RHV-iYDQF3EZr1HcudvO@r<nTVx$B&{gZ?6k;;ee0crn9AwGGJ#(AX%pIKo-;+M;)CGIR^PA81@y;3eXj$;-AVV9tg0x#+6K($+MW}yVi(K{nRUd;LO<qrnz3YQjioFWzkfrwUo+S<ZLDcIgeD|xgnUbTO*7P&uG?@+J}tq-)r$mB^ht_a&JUfYZ*>F#PoE4*3ozBoC?qM2#hd3^|nyN~{|1HcHDgid@7OGcU1N6LRVp+K_OjPvVTVK<}{w595I2$@7uhp1)GaHM-ggYe)}uDGJBR!ln}seAlf8rR%CR0lYv*cnq`N1DSdtS5v8K3@GXyVCZI-G4*6=M8xhDzLgKE>TjyR=3uw8Zm)v=yrxoPu}@a+>$=lzM&=$bK0;AR1xtSEyrFXy{=cTPX5wRDvij(geLHHtHckvoaZo1`B;c0x~qFqYwiXL^s*}2=_=r>A!Mk>PWk41bD&H&>jP~o1u-);3`tT#TzfHc*NuGy&J4&7=fo^Np>{ocg&5MJ)9l2Uo&wq@w1Pn>U~AMQp9lS1Y*Vy?NW|otX<fSm3N(E~@5W7N*h(?_VmDgUyc#BwQ$KbF1Gvn`3GGBtWGeTDE6*(~Lc#u3tWfl?(EE5e!wpv_at&vT1X50xTE~9tSh3{F6^LY2RX7ky=j2xBD5Zwqg<-T^asr7)^G{>K#8a$!<HZ)j1Wnrdc9Ia7l$UN`W~q@A-w7j`xFgv?YaZ-lFCeiQ=6F4un-oE%5$$qe9Adma+9utx<SR|GY}!#QL>tP)4WNi9P7!d-2`vRwx@nMk3yy(H&krn<giS{bLNX}Pn{P2P@^*kgGC9?pOk?<j1Ird&118H-(gbPYY>WcJk`1B~4rWIxJZAkR#J}xdbG{<5b9Z+x*#P;7Q)B_oH%^Ac2Rg_0snhijHwp5Tqs7!r_I)S?Z286IUdHXQj2`U{`A-n26rc!-zTgX&3?lCu=72Jw^UtsZVOm<erEXO$ipD<dn72eZ@XH|?lh)IWd4n>g*Za}C4a}=CHb)v%sW3B;%FsX<TXP3~HKJ7q>^{Oeca;3m4&pjM+bX(h09>6xcAS*)1RXAVLOP+ejs1n(;$u&Ms`yy6>={6hwoRu{T`}4kv22xtOgjI{WfZ2r0M@<)Zn$zhw0KI|uN=@$4~t)>F#@63@DY^}tXmKatc3dGyIU+Xd<pp^>fmA(n!ts{6Xm@$K1)?7=?=JopkEQzAbozv?=xhX7wDVF$_*wT(cB3uNd%j}^Sa4fn21m~%+)4WwwPnG=EPVS`-T9IrRLH4dBbFnire+v$(B){>uW2?PQ(w&TN1TiFH<3GCnZEe#Da(0L>33OkS{LG2hC)kv|>e47z+d&YsBUJC3t@+^mnMm?B&2mp(&i{&yBmFnQ`}Q<Q<<fmQ(*B721`?sqm;`9g5}L%{<OPE2@kQlM4svDX0tv|JGEXR%%;tgFc4i<44b>q{BET(DWt$Kq3sRL+qpL4>u{`S3w3wB<`U^e&gtqtlL}Rh?!q<&K2bV-H(7B$I!+>A?iM6lG>}e<Lt5nfZiGkGCWDdK$$w5v0j%poeBfD0$sbgfcfC~&zs)sJXWS}9jHo=e{>4Q$faH<@J{qW2&CqjXC6jtoB|;i2r8LM`%qLE4i!BJLQ_-0n#3ET#9@Z1<a{KK!=rcab45?XrV8hRm$3luH4%7sm9OgoyVxa8p4H!z47M7!O@lq{1UFo(7zvR9?5{r<IoyZ`_IZWrB2Fa<UeGQw@?S)Pn>a4j4Wg?b1x2I#(ZwhD`B_A*`UyD<EKF<lbPf1=!Zu=7^?&oceTLs&q+vwLTeXzW1C)~B%5hgfxs+L#r@q&KAr$rg!*Z7k98&{GY!%K9UTI3?DQo&>$FwF^&3Jb&G#PJ<Jc_}6S#QYSNM`@DMwtNLC<09o+dJKw8me+Vbx_V_0%M<!qcx7Oc|b)8f<{0d`M}}U={n@fu$>SVcnkYdxue3Drq^$A*n1nzBZiTH6;moZ9LFnW%wsL2^$q|HJ9g##L2ijM>`x(Lg|l!9xo75DKNtwS0Wzd0IO>y6Q$y@+Xr)rsLdnXUvIk`Mfv_kvi`y$>7OksE`HE+_fhVgH<9ncP6-2uCy|IM*d2C*UoGt)jOo;sdmFBh0db^2OO(;)Kur-6`EEn7kk!;4u!pr_|!vx@F6c~=e$QIGVSD%`J2Y$N<NoiP_FCtR)JNy8-$AfIcz2BceY|U2!P}LdD;P+A_mDj2PR9Yu{e8p;H5!{n|RpGr4SPt{mg=C~JL|U~8E`VZ&Klc(L^SPq7SnCs>rr%xT_<7*N2?RNQ`!en7$?JxI*qYf=Oe0_1k$r21x>nv<`9!b%tJ9)E5HN&Cw*WV2V;~JE4vXT)^WK1vs&nKMK*5`!DWQsb|BI=9JFyoW;<&<&2ye6Hox(8k++5Q$cZ`ZcmNG)j{GX)}&yj^0<lZUaZC3hIpBKeKd%N!E!Ad(L7Me*L1*I01Y&4&Jllijw<W)_=Y5vEoEr`K=_6VAwTFjh+E@RsrujTry*1}Z|&Z5#480x9Og(-I3k*x6hEN4))-2wg5%Ia9CU*3OE3zUAQhg3^?pK;jGKtToOA;H*fk2VPwl0*V<cK{~Sm3SBnaLHXlnc7frd!+Q4Eu=-Qagh-g)SIZ2P@_GK^N8d99~E|UosDMZ`RkTSS7eBJLRl)U0%yfFE;pMDgZ{BhY0cPVku?kp$V;HH`=DkVp58y&N+Gmp@uwzQSzeaP&7cqP{|rQN)FIdO9`D&U0o3OYQ20DLZMoSSyx%t=nUJ+PApBhCS`;VroVk`F`a&|6g?M+$3cb>xSPCa?vRT~Hj=PTxWy#y-=YLO;UIn!8X=5G~zj*81(1SEVk{XGjC<IsVifzmP;ezcvuS)#t2Gw~7;=?S|VSQ58drJK;I)CH<`y#3*^jHXutqIJODgG2+g)^gwMOMilN+X<xIICzd2&+mTp6EG#ULR?iM0fa^WrB{eETFOmbnwjSC!?t15-}|(?nbkW7|!(NG+*hf!+pq4G?tU7O}Ir{5dsC3VP!&0k4j3i4It8yiagaiCtQSa5DA$!CJq_J%OI|boxjWn=uvXQ_v!&dqvY9D<{7frqucgD#P)*WJ5wd~7Auvqt_~+?8%uAXbEYE$neljw);ud8GfG3QlAiP~<0o1~KlZu(<@kqw?<HbeFrLE$E58fT2U<IN!(BUvS(D#fSb>u=Vf^|I&y18l6$l~&i?FEz4pGi%QtJhTJaNH;$TFAEBhccJjcy)?gKURfAV#)5BZnHmMFXwju;BHOsl-bfMYXu>WE?Pw+TnQFN<TCfzXBO!%&5R-n{;S{uxT#uif!V)3w;&F)NB*=jOXx6@bDYjp7sl$cz1W`+)D-MJMwW3J2!CQcWbbRx<*J9TuWht`GGE`1}MTRgL45mtW2cT@(${xUg_`-4d7_6=x->*0?!pipPdAu1ib~oeC?SlBAj`v0;n<sxy(`$LC68e+^p0zs_IxyGQtvyVmR6n5`qA3T$AK@5a;Lil*TnM22#~5qa=u1d*(<!_5fMK4`LLutGJ(~jPfT@3`IyX=T*rF9TG2(1Oy$4%Jv%g|IYqNl%&y41|u&OXgJhL4|15H&+l7D%C9O)V_vju7A(A+%UqhVc4Iiv#+;@@?t>{j0ge%Mb-SuqgGc%@a#@^6wOVIR6_X<<M6^OjJ(0Ow9~Yjq9rCmFWPpb>dHCn$&j1_IUU8O9wO(&JQyv!Tg}Q>R-QeoCI~)i-in}l++2S^Vx(_H`k+&pY&3<1*dI&3FlB_$u7~mE`%Fs5FpX%B#O$-`~qOfoCnLUqcbhJ=BCjTN6C?)qZh!RuRTiHImW+6>33o1krif;O`BI@x6jT0XyS4sv6tsS)_g`~z!+*!%{YxS`|r^r9@5!*XPAwISmz#L}Uxu6@Vig*$zm@o{=9X4B6x4Tfnp$mFsu~sY7hTF<kc#6$b0>HqPebsrE)a#cg&3wh{=0-zfhXfu^tXRAggKexHugkA-vQa5i1~<)K9s7NMhLt1F-fvCnXVo+>D9^!>m2(5eCnU-fZoL)EjnX^t(m-BUkRYNM9Hr2m@{B|wC9?Vs>(jQy+q6AX<Z@Urib4P~f%cPIz097H9FIj@$&&cG=ZZ4}V*!?qS_^oYiFF68N$+|W8+5auh{_Y{xCcs$5pRH<T*bmfl*L&z$~Y+As?Bj!qM^T{BPvas(fLNvXajC^FD>~(PPC{#w{yRveU~LV?ZY;}lD^>b0Cw!Ode&k`viH>-qovM(s#Jx^qGMx(JkNpi+Ebcl%nQfn8g`X4Ijbn)bJ&UI&!_{^8llsTtz#>LdnBe8Qd;FiD@U#qPJ_fiV8FanQEG<Nb9Rl%d)r)dp-DzUfYdtLR(HIbdYl7hLd4IqXFuvtA?Wm|PrR{U=1WB`z_b%X@Iz|BeH&8Bgd4x&r{g;WY_C`nXCNW4ZF-8-bre{ThsSY{Y*k|Z<$77jTNB9Ifc1~?g8BpkPk1gI`yeAsyBh{(38_Hfc1Nvdffz~#JG^uWX3*5AQGfEJ!U;$43#Yr*^+y=ku@ny*#jKT~FurkIHa+p3Uq)lR$-M9N#qBIRfaQ`Fb-NF=oikduA)WY|GgJqjN)JX-KT~ZgHHHG#^H9X#|J=FoVR&<4_{NN%B4?CfGmJd74q{9{RHsOQ6r{xP<6*5gaIWoW+XC0V0|YmMHStrZ5ZZ0K@m4sd0|7Q$q7?TW@>Z1Qcb;q)X%4+iUGbd7k@iC4CmT8xUxHyu4HI54Z13~<f~6j8q1y>;GjqU5Ik0z^cf0u3Ku{37zm8W8o2gaURY0LYKn&#8aDmcS7<Oed7}vE&xG)#odnJAX^vBGeVJXWd1CWcTGvcvB;WGIH;3<neOi+L{NOwJFQj`r7%3R>85`nJd@)^=Tc$k`de^Ml1Put$qKVNQcXs9N!yoa$VA-gwr;byr4NRw|*Dwe;vo(}ZvLce+H%h8BC@pAW@q8JvC3aOjIIM=c7y|<Tu9g_=E{wOhpHnYUQ!=$qgN@<|v#CXY*eTB;v%mI}4)8-6FrMCmLDAOtayJO}{hibr*{7G#_L$7JfU=iCG4EH_kxa9XVs1#Rwo{Y%fT=7yL>8U&fYr@kVLva(Bn;{iuiV=XN^@<{A$UtOCVZkILs)~p=pel1@@X@N>OpF2IQ;DVvfi4X3J<;{B^+BwwOG?CWM}fywkKlN2j^7^Q@}f#FQtf!~csD1{3;i#aEeJ!lBLiMUF?Hi+jR(gQ5b}77@b=5h<oVOG95f?o)xf?(F@U}AJUKx`<BO^#(h;A34~GS@ykZ#9+YgzNT~FeVCzxSKA#zNZo)XyuGbd`l-4H2LC{0-ap<e;JW^ANrq?NoQ%wfJ~cNam{P>y2gp|Ouwjkz;QY;lEJ=mH3_GgWX2I#!+hbG)<QEX>>!TpY4x%Cnd5oYqpwxzKd#wc}f^o>%0%oxwKkh91J>C<D+DBmU%0-|NE5q$Rr)AQBnGAW?7@3<HOqcFeq7hjd=1js~&+W!4A(<?iJHN7$pXABk!Jv}3v(&7%JodIL{{g@nWmYO&VTz=6etrN8F6D?XiBGLUMln6Uh!sWVT-$%fT9#pH`Bno)QhF$PYqVIxr$$B_V*|B;|9Uf?Q1q;vuWs&QA2TA@h_QvDR)Qd>D3Szv@sg_O0yw3I~XjclM#Y8ZHyPDWm55Vh0-2VOB_HD8APf2I2zCt_3Lqu;Jf_c!r51GmXjP#&7-snn{|niNlCm6_%8Z%u-iC!M-jTi3Q8R9ahnC}c!N<NCaAQ&|AtFUHgkgZiBEsfF_l(;&VZ%$62oiP(15B@KR?{wKqZJJLTrALsH7jOD^lm~lloqvd0WVT+1a^xmJ~qt6q?D9CM8MT7Ar$4>*}a1HuO6?o;Wj3gnRgeC*w2(M&|H(QxrR-e{z?iWxq{j-o?xbMPDXj@5r*Nm!%J==k-Ubc91q(8GDu<ozqxica@yFT{myyjk=z9kl8t@IV5f668ayV9?*T7!D)7uCjqPZ)&usl)fajLhc&TGo4_MwOUmHMR_DvBht{-*6&vVF%Ys)5ok`rZq_MhE)s*T?f%+u_$dIcTWbhG?)v=y!1f4V3N<Y?-oJm;kvOXn1Vbm!|Ef(j;>!mZl@4cGE<NaSj;G8t{-J{F|m5aD!l_zK7gNnRoDCq+R@EC;f&#|kY6F9_<47YD{!1M$Vj)2b1;Ekc2`%Ad<S4X%Q+cvD%-RYEDJ31J8PJ)0BiJ;%W$=TOXfN&+r{_7+UJ`{%$@~sN&k%XfCI|Y)2H5nN*mEx!w^Tel!mAdIqmyM`7FHT60`5Ws|vy%%qw3_Sw|)iJXnI?klVqAPYj4m8D$H1x<50S3Ph%5(|Q8KhvuudqVa_wNSdu1KcvVzFDxl+X&#8fMtS$CV67?EDz-WmW~AeeyB$Q55tO1%*PH>aFFc>H4i1h{t6h2GH_~l^UA%Qe`bHxvZ>J2cp92sIpJC5~bS;ZF4V-g|CIBa1^&?VBq2Z-B;r1$o0K6Sz)ZZP7F1r?vfXK_ZiTP-{F%wUh!D29GZaG!7DQ)+<S!NAAh!X!9!4@#H9<VsYFgk5b&R|iN9`<N+p*8G{>Ra~cH^PBIFn6PL@T)<FRNHA!HFX_dcA9`RtQm#}=PQ-G98~&=os_XC*T1iQ4wOLIw&jBACpqN$P<mLy@!FGvmBiNnW%(5WDHcM56u1J#?_Q-+mD}cDhMD{J@R7cDp|~^KR!7Y71@g{0Z5Cfx`N2Y_jvFX0vr#Lw9oJlM#=ZdTu285x#&4-Hvd<L!td;*aB_Y{Bm&h`eSl3VtJ4ukZT>#>Hx<h^{z-bNGr1<_rrb6T-f>%l3dL?pVEA$k(^)9RHB_$&Fyy6IXDu?^)ws!8N959(O-3ivq^|NU8ZCMhOHmemLokw&~D!1y{5l5cNCha?T33lT;n=ued;@xhsth5_4D(F^P#8@vu^M>_g1P71aN~uFe(GF?+bws*hmm+&*@?+$nv&q41-$t$QeSk)rKtRcgB3?Tr^tK=%caLtM1~3qePEh)>Z5Dfjf&Y!p>gaGT#CAdDnlh_pz%UVcrPz>pN`59z1j12L)Jga(008=aJN*MAdb2`6qEljU)7iX*M1~~@^-)s&bGF)_+q^BZ2w#%x>frM#T?qwaczf#sY>F#+uSX-N&;?#F;f2%@o?f_&tNK7L7I06OR>b|RbMt%z3gnUipaCHD2|yY4l_PinZQ(+9qPie^>96u1|C(mW?+K3w9++|I4;7{|NR>E&gJU&(m}b&EM8kNQ@3CF>CaGl#>~lLo%P|O&@M?M|vZvl<m&tM-P3w(I3xZr!XGcb-&obM|+KM<De3IvfP2zKu2XhR2E=lKP95DukN4^6ITA~ye%5h}<{WZaJ&6TuY6HVer2J$TRAvCcqn?O+<wGrlqc%b|a^A>>W13j3Lck&NL=Z%z_qcL`9W{<A#!PoJK<U+U6<w)jHmHgUCER;hkA;vo!0Fu(f`piZ2?gk8Sc4SZpA{v@N@dt0>@lB-@Y=;?`u$U)y;1dOG%%NoDzJEm);CO<l&)tsQykm!N@bJK`TNw)2fQ2@S>?32qF42m$Fj85o;hILw{V=OP;<Qa8ZiYQj8PcbW80|b?1EXN>0v7rgD&^f)#%C1v#Uw8KXDwMSu9!NbK_(l{*x(6Sv239+MzF9W_XX0^BxXICST_+=zzF~6?cq8GBf?rEEYDT=?@P>-|5|q69(5^<fLjJ>PldX1O9m=3>lS6*s7Xh6+NV^S{M%wEZcoS12?qxOg0W+<O92FjwJIKvq?$af-3T1<h74H7O<IYi{(?@T$xy@^yh?+j>@%1J63r_2fP$^nk;|32s*2N|+0ej`DYO<Pz?mC8b1gn$m4)omeDVn>vlymarE!r+Jd&<qD0V<A%^iGr$6T+g3Km&oqmDr*8@DnbyhZ<y+4bQke2s0NjupGWL`icVDO*t?P<!}SNI?|`Y$&D62%&n9AhN|!fJ9aSWO)R`Q5rK_G>?(tzl|uZ4NFQO_`jq<Yn)ZEdD%ze89q@?9d)5>(w@f-(eqAGBj5(I@MyZ#6<H?6n*rVN-R4?vu9iH1cKtoKrl22lGd+Z9Q=+S_{VY+ffTwI_CiGp+V)SI^gfa*`LSy<C)<rYOP`XM<IYnxfd9Ut-stNWZ6$;?NFMjXe{(~KF5Fi5%jZ8LGwyn&YS(K9E=p4I3qmHLR#NUaHbG!*@e28!ar1%EYrrGl>4mDV%_hkxBrf!;zR;E?)i)|PC7L5{Du%d~57NjpQk-8KT5vkRvwQdT>Q0ouN7|wI&Zeha>vIN}A?b_Tch+q$Egp`AqCZL4+5h6BJ8YyzB#-T0D+K<`(ut*hTi;Nhrbe@~I)1+M-?m*iV8N*Q>MR{Fa;L{W}?LViw39~xl!54G%yc-qNCo=JabdNq|V5B!4)OFL@TsNCpYu&t=-Vey~AS57!Y}U40gnTrb$^Kjf@(ug8IuLHgsIKBoT7qi-NftJF%$I`=>IHN={MERp%1}=aNAZVOR#^e3Mm@53LDco>tQo!lS{}A96<zw*CU7Re0>?yHb60!86*E5RmG`&sWLW2uL&}euVNr;c5N*1#-LIV?HvwWgax^VK%G#y*-A7B<tFet&S8J+%ZFTL<UbbVC_BPgc#|p?Nb5vZdtr_Fr4`$oE22_rv*G`bvj=%(<Tl^01+uY7Kt6Q7R<YOcl$iD%%1;1$~TSD~q;3}hqqI*=l7};H{`HJvOl5BL|b;{i8y9fpIl)cnpH6N-?ZCzopHQHP`CPdB>Le5Q9r;USuHnZbv?2k0#{SDKDaVyXO<<mnec%c;s0GgF&<hvz{m94QyC8td$1lt0$A>Og+JL^MVfB(iJJNQLAC(5Zq7Mh!#oF6cw`67@FMKwB|I;L4dDrWC0W^frHJ{V^d57~3b7B$%PEkEuU@ZaatsM9Z25XyG!=SvbE`h&+z=D3XFoybZtje<Fv;i_zfVp_=}q)Q&BBgf+NMV(j8NL7;pKdD79YwgjNwoSZ{8*xDhh=1iT`#kR8N6o5pC&2fvfGmtCF1CIwW%+Rp$`Rsk^f=5FFuk*e0(xi%`7KBX-5=)(f>RxDhoPQN4%ln`FA~EhEz?+vK?01|m%Ev{y8($KQYqW&MS!{ckW7&X%Ahl!Q-)ncjAWg8om-SOTwN3&5h<Dk%VC3#nZi?%q0Oc-fm@ygr27O*O@NwS+E9Qr+hSPlGp9OQl`wn8)B=u2#31@xzTWMw`5IsHn33Z~O7*a&p&KVKC1-EE%a0}fOc%Sr32L-s%2p4CF&0V1VGdlhFLVgaD~C@+g#o?~A0^w3Uj{ucet7Rd>^e@C*6#0l7G%QJLO&^Axd{giyIus=nLJC(Q<%4NpjT7QQ_O2FrXySj#se6Qlpo$Y*{6eG>p5=uqD@Isw8ujQl$eY6zP`hFE11|sLrzaXl8#P<oc|mh=tshP#zE+EXAiZE-J8Fts3_qL7m*;<Kgx~uPV0Hwug2cG<jAm*gXrUg8dVg%Vf9ETgS{FK3Dyi+3bWsuM#jK}gaEXblWM;keaKQ&DUpb}^CN^f2!hA?P?OvO6Y;N=F|!k(R)iQ8ELWhH2u{YQ5j^P>8aK~gFa^nqw7<HGLL58cHOlw{AW~z@>ewJbiV}CsXc?}IzX$%s3t@1N1wi$6jxY~jYHj=Iy5zLlWe{gBBy~M5xiN8Yh=VoLYN<4Fs<NVr6zNU!{xXuA^f`kws^tK_{fD~oG9ix;LXg0B5C>o2*usZ=_ISb&Y`r^X9+egaqJM}sO8YcLbVRaBv@;s_f;M5s6y(zr?~l^i@0Q$K2FtRb{sO{j2NBLxWf9FiFn~D5{!|^u3S;vO3&H$kI}qmJra{b*v@^DrCCl7UnBzc+j*SD1`Q~37!J34Ok-Ql~K@@UOtwjrYkvY)y8J%thGkukW0m3<(9c?9%W<WlAC910$PAIU_<@GnlzGiiR#y&?R%<N?e770s*78`{HuuDRw5zh&RSszpc!ys{QY?f1Q{07_I!XNIHN~t^AX$Os|G^m3l+E;x@jtz6|Q?1gRfI77Xs;vJgbvhnMw~nCuoq^>~Lz$YBzFA$^p-z=`K2Xcu>B)(Mzz!6A2kV%EaaJ%XVl6`hk)J4mo0UY$aI(sbfCKqAj0aJ$xOpe=1WImn%mJ#g^dBt13QZfp;m=d|yKDb6!XWe7cTIX}pCIA45iKoAN@R=FQA2|!*HsiS6a^su0oDQi0g9O!Cjgv@V)Ou)I!3I_VUuEItP%j4poMG!RTL&$$a<G_<_yJd*0iX0V3>B~1OdRI8pdr_H_OHn%82R!u$aSmP6q?9XUmAWnoJ$0&IL$IZsfoy1VPeq?;ow<<70N3b5WOqgQqp2(CIWO7%&SDr;ac3Yq%_*e394f!uR*CAAHcoelGWS7j`rJ_u%V?Z9VS38#%f64Y%FlZfq%+rG)<6lQJ^2bSuAUbTUHBGr0Jx;1B!B=-BZ-DCK{A>^?r%@?ne#-Y?V8N%-I=I2YZ$l<o`8J#4Q4<CE@AdVCihl<yyg$L0B$7#*G*wt=Baku<8Sx^PR`0uc}qiVy|qG+PryyAm=0T40_|YZ4QVWWz#4Q8BiXP744Wx2?fCejo<Q6tWO`Kv$)5HDk&Y<bs2lQWSM<*^6mRzNUu92fNtE^P!(huTO_wtV<p&B}JQ_%4eh{YJy;uDYuMSni;GTQIv|R34k-_M#l8*!q%K_d3NujeCBoWTqr&id*4-v=!1$txkV{zQkqjkf<x6ZRT?xXO^n%@AFA^K@F8&|4y-5lDHl^>aXgUn*<zu9mIhX9pd5VIt5wYi@ii!Ko0bb(ZkM)HAOQlVno8>-945#Vi_Z&4QkmwA;2_lp5eY~hld0s58dVr0vq3?5MHmYY32wq6vH@PlEXRZm1B0V9>--CGK{FJfVq@4FD3VWfP9`+8O&}&s!BoLK0#tfpCJxGJvw2|HFwBf<BZ!U|NPwzBV~(nmj1K$VTiNfTlh5wO2O&Rxe*PN9C?k~a_W9kxekk9sWS21h!{rwxKa|hiYwrC{p?7o4``qmRKKeg?yuR%>EZAdnet#GD-}Cb)nIG@#$F49!hfc!x4!_%SzjLrf+5FE*h7rCNy+L;_LiX6-)}hpf``sJYeV1e8=NXZ^LFJ7MSJ}O7MJ4>W{Jg#PpopIOeVZY1oylR-;Gnr6Srp5gmwE9>cH62h8?hT!^8urn>2^ukQqDz3N9Y3p$0D2c+h#vgB8Btw;&v1*A8lbC67gV2P!?+GaM;oaFe&z2H7->}V`FDqk5Wmg1KlpSzaMn}+#|Drh>8OU77jF2^o#NNd3^8R5_Ug_QoWyxEBm3k_*y!CFT%)RK^_<%A9b*)1FI{h>Iq;l0CSWlrSz_7w8eCnfk>7&hK(uvW+v_H7dYt41Ag$-+qnw!i{d*qqL1e5|D_)(BMLWFrtdw+l)-(E?wB3Uh+;A7y!V4QpPi(8@0~yB|2{hSNQ@%6GErb>1}2EpL#X0=P}n5sNh6^^U}Q2RNQkO#9039KAko;!WKf=n3ylL~I@zV(WwY?`aCEfj4IC00iOsm!7;w%p%3K%g%g3^?T&u-In-@zcRv9QE2*p?69>Wt8a6{`H^FO!;0__XAkaK_DA7k@6gzRSb3*k3w{@uT3*qnjz`3K~Y>^KzNdVF`6yq<e+=nENdW`5T$Gcoc0VKuz5-C;1G>yj70h%f#yXy1Nx?0%VF#(O)ihKTI?6+Foj6n*2%e}FGD4-XlNo@X-s@VRDw3m<pRu-PXtleZ#KOV{h(S>yh%e~w*7I%hJjx1*wCNV2D)=-=DP|IGW4Yx(dWV7~=S+)M`KE^p@O8+~G8Vqs!ox7!~gB+mV#XFVbL_Vq$UhmFBdo6SbEk?`>T14R*Z7}@b-$jl($Ufv1=ng<33lIIf<5_Sb{(-16I6Cru)5FvTDu$c&rMnZwW1_I(ilY!7UWHt&QG?@nkl68<+P@rK1!Z#vl9NzZFV+48b$73U*Zm~;)M>!}1nQAhb+iglhAr5G#0{!WrJ0&Jmqi<kl78VFZOe`>F4hj_y4GZ2>FsTyAG_{0)A_POkGcO<%Iz>DfqDz7!N7(NlO6LSJ5)u2}GIaY^#)cE_b=&`(gYYA!Vw0J$?3FG$>GJs|APAIi;Pk0Cy)KLOQgEruPK*vGHomUwdQJawu)1_O-dE+9%GDZ)^qy@D^r19}f@239aA0L7kyv3Tlj^30C?SZ8(Wf*$69Og=cL?o*O)xwprc*{}BqO9?GH~Om`k5miu84$yfO-QI5D`(4kPr<4X&|2o$^Bkf-=<`Hf1AaAe?4xa>d08@M%9&%A5@e|d%K8Or4Y1|yf^CP7ByL*LOcoc+MTPaAy$e=0Bv++Oq8`%{X5=9)qoMFWggJdNy9;5rR7&_=|-urSIyFBx^5iS9jke9vdv3H%{EQ3bz>Q-aLB&nGMQe?d9PFlo*$U^>|nF!<+eYTkh}e*N6C?cad;$Xs0O9NZ6QsI!`ZY-T2jUhc2tcTY0eK)ha*DJAL>P3s`aEiqSwaU*oZ7zj*Kw~QSUtSfK=i|eeTB2-;{Mnp1M;mLfxe%9sZQD$XsE|V*0EOPq&WE%xUv-yO_+aONGMXdF6|$Yl`(%2y=g3*J=x>G;1I)N<!J{x-JQ0PU*BNW3DTT0R1+BxV+<YPa{kxY$D+?$}kgkQl?tKluW9l%}&|^C~c-N{jes4k-4$**L8^|IznkUP_FSTQ5Z!ct&(O%9akzQ(}ZvVayvUf5mQy9fuhn#N=ceYnVKS40}9tD7&47SX(UsWw5W6zJ4zw~0tF-kVi+VI5r{+*fiMiCEUbRig3FOekK>d8DU^!AB*ZbAVa5Og1OqZ60|^2G@M^dYL7)HH(F2fylp}aduQR5FG4L2XPR1O99%w(Mkcbz(WI^bJqQK>L?Uv8|qpeKX$ZcARL@D9~B4Rxa_>(t9e=5Kxk8|yaVKj2Fqc}H&VQW<U>y|l4_FDh@o+G5OqHC}Objhzlfs9`AeL_-dC?t1w<#t`gQcAZ)f^CLWH|~$L-q{B)7zj*}z~MmN7A6d-9Zc)_TURgBl#PQxTS*y2u*)en2}4aQ+A=1EQu={|;v<J(Tq4_2+^u>`9$9IE1|l$iySzoM-r4-Ee1PgoLM`z#!#?a4(lT45@@v<>td_PLKC0^5bRjz$6{I1?s@dCB^?ss|P04c;UwM(PzeG8dAsl(xA}<SZmIS;quIl}I68Fg7>jb!ds;;K12=k3E>A8tVsw^zx!#aqrRVTYuQ!U0+GQ}QW208T(NHTFp7SgIH4979X=WO1zqb}K*`Cv=aG%!f^rk0(Vbg{qz7Fnl!>)bJgrm}4X1R=|G!fRm<jJEL#HIIUQqm8{WUyGJjAJnx?XEKnTNHaIPs^83K$P~$my4OB0`*fugE3*dA5MK;91fPePNRVk4k5K#^QFT$3xB>FziqKC#0P{*CutiD$V08{8{%$%&m0!KmBeP}MtbPBvZa$?q^#3si>c<={iM5A%A<><O^pkIJhf^su5LDEHIj33uGYjkx$XXCHC#ZKIHYL=Nnp>3oRhUu<DQ#aL6krfz-vk2apMIJ!)!Ju_+bo_vE2vg^CcFd|)itY9c;9$Jl8z+mh)_>?jz_CPrj__eL*?%yRSJ}hD-R5XQwXlKhWvO0MOHAc;QB>^n8=Pg|G~HQ{k2)SqOXT**vSh;DHy_{6L#>85=IhDWy&VmkXl$bW?t#a9vvv9rgH#V1_r9rX=TBzNzlaF-SP+Wcg*s@I=6H>u`Fod@Z|qHvQs%2Wk@HI`2T5FWhEvB!W)wEGTFNg0VKl{M(^kAD@ewAZUzweCW{Nu*>)u`vqL(F22ZxkP-2>QHB#PKt{SwJ7)S{?C)KWW;ds*>lYD8NsK9ou;5zq_)C^7zEe8X*gQD4H8(1mz2T!uNi0o{YSdP{FBsR>&Qty7IKPvlSnWcC%1#c~Rg%JHw{wG{cL>+QD0VwG<c%nM<veK<^QhW)2cC4I!I{#NRuMR~1znbVe$^du|F>RaIR;E;=Eu}$x?(olgU82YwpVqqkV|1Z8I$@yFG_8702y;o=lGOP%R-d_?FuqN^`AC_+a-yEF03$>6C4ncz7<<mugh=k<+Ui{QBhD2yt;~$$%nCKG1zx)yT@MS=feF+k7>G85<sktjGS~hzZSV8wGL&PGL)?^V5L)z?WyIUyP}jeoi8b3_i-@NN*D#%4ne1SXR|t1ma~y#*#bY9=<l`4h!=KymBqyhKcG=RIUtT!^fYBZmk|avUksnVQ9sCCPBkISxcg_cQj(k)oSXHl+z)Z>bd|u+X-*nGcplAb=brs3$nn^C0qXOO1(Zhb#DY&0dP}VlEt4VgwgU}g>Ia!kr4~n0aH%WY0r~rN@F~ZE{#gXZa8PUA%n(xBsU?|{rCU{O1bVVY?>glPDD?=0Q9t&waRW9)^O;fHNdU8&V9PI#}iZhh{kBRGQ&%=?7<yErge2sJwv${U|S2*MvxE;YvbL(q#VM-_7FE~cvk*&di>T`!2ig_1RlJCO@nT!um>SOvN{DyC(;BI&)ArN<A+DRI&rMpW^_5zN;W6qdXVe$C^NB<^1$fEw=PHK#;Y8G@Uv%hO5oLzl5no<A=FDGn|4yllkYy(cTmZpBn5~s69`D}RLQ05D&ZP^-y&7g_A4Hdv+K`Ld{TI|g>XBu^O)^vk7lDc7|LZg9-Q-{)FJLaWbJT?o(0~TtE2GW{t{y&KT+OE6oy4XOgM5->XQ%s^#AxL3oHGfzfM@Ol8%ra1}vXWHuL{g0G+_6I7Ibfz#Fi{jvols;tXb7{n6h<F7W3Pu$rArr9*8<(DveNBOlE4-1ET`SC<5_%lagApapy2w(Zlc+FIO+9EQJpr?f;e00kLb)doyz)R?S95!@uw((wAq&L0jW{KOnE@5nZzydQ!!MVLPCik0>o~;YGOK}%#gC%6yux<p2JY$mj96Eo!BYt=^XgG#iTF<V9;uMVYj3rwL`O8=2~oB&QOvwF%SH*VBx@{>yV`d8#<+d%lEx$axMX_DZaFv--5pxrr+-b16cyNd5PAWb4kAUaXOngRx}#4NBNM>kFrxzZT#?)L4LwLwG=Y7pL0D8mQ76KUzceXadyA7tlsic<zkdjb{U{L4*>?g@R%+RG&o8>_1VY+jCDf?Kv*x!yu{RlvcomxCqEbyrVp?-AC|zf<*QM6k_enpLYcg<6|Ne<^bR47ZCL=e6RU{kFaJ;?1P}{Qhv5+de7NQ7W!)=pXvK%96UI|)9+a+41OtxUeKrm!cke$-Eo&oIE>T^<HdJ58z8!k3M}zJ5<3xI9(xl~|R&G51>}@`sDR#F&X-?eI$lddbS#VzD)`mqUB55CiYu;5t{zC=oH$k>2C}*NX&F&&@j0<>vGh|wMh;IfYjlyj>=*5tkge;I%(s~-Lw}XVUkekt~<Lh0p);h(xyka_qZ^fsuQWR*Atvy2MCdxQkp_xCR=6?(dfoCg_H}ld(<bhvO&Bv;WLiv#a*eb1<oK;)L%04RFduQsUSVXP59F|~{>zZGNK53ypnJ=Bul+=8RIku{QZ+;p(cpKo-uFR0k0fVMZYA+5qHvm`gKBC~yCW(4`M$Z*I8Zc%(C9gV}y9{}vpn2PnXp=IykpZy63Cbpm$GBk*3lGUm^g}p-L!E&bv5@UWSX2umS3RAC0g;cMPX7i93}v_X5dR4!=t?pgg_+D+ks!7|%ePD&rr&C-CFR??{b~n6G8*?-)IaNvQL5UTD#ncb;v$qn_}Pnph-_t?!&<2A<^szK_UY}Wq}P9S)XEN+B+BSDw{15^U&>`UrV`}r8xGz^Mlc6!S0(@R`(*f=YvGh#!U2$yx_P7IxmC|3b9aH4ioqI1#DjW#h}nz}6{a?_fDpD5B?kwmDF{me9n}OT_{?h-$MoELwYk7BsEzc}Q6ceid0uRAtfDO$_UymUOz%%WOBd(FJ5=~CMPyUbkO>Mn-49lo%%*oC6WtYYS<Tu;UQA@B>QxE-YJ9(?uKuxL`%}&`^+P`dE6sf?GbtVNkoqZ=s!0T789lr%gwR@jhHK1~7zjua&b5(=4@1@AC(&wcUav}o;aQjWU2~j^5JTU?upf(-VL|UwMf>X`|9THchaou>954ScrR+DLG5J~nvGOJe8_UQ~*^@%6P9t{@CPz>lO(o^qdx-ZCKtQAQ9EAdw)w^|-6nK#CfyM$Q1E#)6SdY(<L+aH)gBrN3$3z?4h*n2)!}zg%DKlMAe{N5)g}29$O@uq3)HGv;Lm|ZFG~}c0Lat-~T0&-ZigFddfqBP(*hk|u^^UDU9oGY-IVoPesDQruuL28vOu!5_-H%*804xeG0COU}KTUwbT<-fPWXF_UUjP!o{2y8|wXh?aw7m=GiKsalL<D%EgW<d-IEw|A_J}_@%q*J0JT<AQXSG2fvc$Q=NKFoS)#XrHB)jnpO^7BIwkkjNdXU7GPD}AB5zMOfHy~A0BN)^zb?{I?r4*BD<{s_$Sa=%dtlmLy*d5`JCzJ%4i^r#4yCWQ*`s*j0PSTIvTcMilcALOGVG%qvY%C<Mx|<;_xNSV(=7BBG6BXy^Pad@L@yPhXk(&ro-%kexRh1pH%(IrhJCMoRJSiu((uyL9$h^=(xK}ZHKh9nXG50RW3OGRpCcd|(8tN)iohdG7u%r651JHf1m*p%xOIw9&^2VOS<bZ>!@Y9`r&3WNP+*Rs)sWL;WwyDe8N5;PDDqGdyJ?wAF@JsbF%=_NGF8|Q7%r6uHS+A5pmM??xwMXbbsNa_&M7`Xz<hkzLy}Y?2^Xe%uJP#*6=g4d@&=*5C_f{%<n5phm=RurSAXI_h74{xXdV~kjtq}RlMxoB|fF)G%fxPlSm`uLLttCv3HkFRESazD^|7NPB(v5p>hH7#SGBU5dh)dx@&`4cb<G0H?F6LENWRi5ruFcfa#L$)!!6AIfS#4!bqo}w7jG@i`Sn;W&bBiQ8708pXDUqbLFsoDrN1UezBPk^!^8ar+*-d(ewJO3Pz{v;l<JPNdoTjhFM=}#P8x|9PSTT~Ha*w+PVw(PX|HR=T+PBd1*LY$&=lV#|o{%UB94ptYA{D~?#Y}yAu=y6SH;$Q5vqXYQ=5;2c;#L?j-x*vvMb-FK?mJMTOsl_(rUnih)VMsPh2q;{Wo|BGW$Lp9NpoVJo4~Jx=4^&h3*ru3Oy18s2yP&2c%!0o@=v!h3>%plRCBQscEGHmU}^hFT(3xRK<M&XXB;~w*VC>+c;FjtUtQh1bB9JS0F*B(fDLs9w$L@0iz&@wyRo|#g4lJ|8~T(A2C)ZW62fg9HOa#5;L5PKv<N1d>IL791M(TEnp=?mc-3JI$WwjTbWA?kbVX6`o5<?vI1-@bv*yasc-!zKP`B-=8G-Wuz0<plB=Wl0Sp|3Xi7>W4!h+NWkJtVsJm!M?vqg|RwhU4{s$detS4CcVFydxJ#0>MNH*LPqaplWq^Abe$w~YD-HW5N4OKv)lgtdm*V?ug8zHyRrIlAuJwF8C48xBXoDlQaoG^FM;(to6nvH!~J>Ue;7FVabr`nbK#2t`6VgtJ^Y1K?a(RQnAiBOhsD$YYp<YcBQBE<M=I-Ok&I<T$2nSW8R?e{l1KQ83k#O$iAXL+c><UCas*WeE%V*CC$ep?Ov7G)SMp#Fx?-j;CJ~DI4&}skx*e1{$x6D*#j#;_b8D%BklC=YC=K`KTK0e$;(g05TOYnd8d7iVN;hqWHf!FJ+Z4lRteCaF3lTK(lv}IfKqU2vwpLj9g}@GKF5B!UN4-gQfwdFWTpMS6$I>Cd$-#rK1MS(a#<v{)QThmfRndmyWi5d^QFCGo&`3&C%9`XDVDHB^0kj1zC`2aI8S@mvClXuBf{%>Gj6SJ5;$7sXec`{93GH$9naLJ^m{wFlTz^XR%y`P=Kk!xAa7?73~q=o;t-(+AjdZG;z?9IQt1R4VJ3ROQOHR*(GS|{-)Q^?axi6gt!<6Ua}!7I`Yyg+VEJkTO~f7DCV&A!!2CQo9Q{{xjzYolZ+lxKEYt$2Ly8>1ms)dh;_a9==b2-<f*#Abvd63`}sU`2KQsIw7TiA+R!q%_l%_H%qY|WKw{FbSp`dG#q10pXjRgazG~>xg&XV})b)Brt+?!dkNB{dHd2FWjBnmvFY%yui}~1$0k~#9mNc<fw}YDMa%FUk$tV4xF9q~aQ#pWH0q#eiMm?t{UaZ`(TDhEc+CY94mlMba5>_r4P5v*Fji@=dj-v&1iEg}bPJ*E34gO9cB|i&Rq?Q@}I6aioZYY#1br)%UuHw6TRczRDI~Dx$?14@3ndP+d<mjcRH*_!mnAgY(N(`;7p8&HhYDQC>$?HwDg=mb_KTy;&G?GL}ft{LK9CFCWvxSER+bWVefMve0E33<zCl&xp{jqkT*!dNJf|61nbv=lA*Mi2Bxwvlc&!aU&r3_dPVQVHyg7pN2a>r=w@?$&_Py@f(h`iLMrCn$SsJ~1%&h8{bWT!2X9m4s)PyO(4#PW!2g(*aw_;ZahmFAY3N7>q!45#XpU={|+6!<wwf46QaDz(J2-sl3XlM@79OZ4@xZ*SoLd(-Hz9h>@8FSiwU9tZ1D-#BKf>xInmwaHkOm*qN4s|>@%{Yh^&(WI;Q(#<y#X9)7_)1eBcSkviMZ)8iVPm!5Du}%r0`)#g%3d){90$&&w9RG%Up6T*=E6zwvJP}R87%PGx8nnLGJ@UDzf8=LsSm3oBv|oI52Xm9AVt`F#pimIH8+46@dxhZAuE`zARH(~w<i}i%`9eFm@#@F;;^`Bs3eKm1jD9!lOvxHjM|1)Ghq^|G0Y{+D^^pB;&^L)aeQ*V~FzpK4jf8(eVnl%2A8#}>9?_;W7Hai~!V~j@G6=bk#Q^dQGWw-=q9`W|ilgDQk?s`9VG|GfJ$4qGa%$cgO+n0~YIVtlM?laD)~Ad3;o8LSZ<##~e1b{d2N&9x_A;A^Ds+<6+sB$UB?)u}_5I>C?fPJ+wH2US_Fm&Hg><UYf8ucyaz?~+(z+F4i`d-ZG3Z151ZJQKPXL$%q2pqB+^Cs%I&RfhBifK~1`}o!*Pp5#<%bw8a1F{8n=vg$KT)wtdg$jhR*aO>w-$8>gR>Xe%-8!RTZAwh(LQL*jCbZ#SotkOcI=jgC;arCpacwlP~ZBwuJ4UC-eLwGQQH(r*`|U==Ip<)vv1*>9M?s`jlgM9pk1u;UQd+lNi7KY%9*Ww<p|St<k;!m*&Iv_yH(Y#FnNu&5&0^;hYFJ3e6INo-#+ue%GDhXx%H8d>$xmR<qh__)WjED8qwC?3@7MeQ9wtgeM`n9TorT5h}%;f3iNyHtXMZLeJkESMLQ{;{UogeG9qY%yJOyoOs1^szwHti-}t<F1@3vVOwqdVn@Yaab-hk!jzlCt=L!6ZOJq8d{7PJ({6D<67{;kTZ5w$VO)+7eArtqW<01$j&mS|y^N44NoBjfzpTx?^&|RsR<PF0O1(d;D<{S>7X<IZ?0J!4+FYHkXLTMR#OTyO*F$S@3(#9zD12VY?$30QNcu)HhNrQRNRvx|+8+0#+TbsoJ^&D=cZOixYpL$^r!~&~+gAy3Q$Vo?&xa>S)j2G*#R;Y&fhF1s`j_yFhIr;Vtk-Xs_?>l1yB{pgXs}E&ds2dp-EDd+YBzcOilW1?N2aug!p5>&D5XlcJ$HCU=cq5$fNf)}=cCV$<{_<D?wBe1yziWg*uRQ2XJY`O*tyAe~ya_q@@QT%Fc`cu}#&FRjnhf)39-d3l!K(7n>FwBOkKhALL76`}WFFZbj$e5G9d&oHSQ#^IV@gfZFs0S0pa2mEs3lP&3j$8X+@>}b^Wr3`7p4yJ$}i1>k;V$`e@+$WHBhzc!G(JRr3uH68YtV99*`ZFeSU*4C4})ydDo2vuc(_1VZN`|91PFX_EyO#G$O4a`6w1vHiG8nYN7Ja6H;aYMn@VG0++B!_Tj<4FEl6#v-sihHE9=^&^ynN8rrZg7Dt|<Y%;UxA)-0R#q|uBAa&#_q71@YzF;+u?g#YnDFJTKqzf>sS#g{zdazD}>ctFPzIzV)RIBM1!gAO{HuJ`q$BdG=xTTK1ynGj{{OeY>SuveA@lrcsmyOz0#Uvv440=ZOZp=@q{MQ@_8(oBtHGIQuIvq#XYx}OP+jF$cW^b5T18Gmlew^!i!LKsliC@r&$U8m(s^@IFf733Jle(Qx$Vt^!j&QC3r5v5Y&Ui8xXmaVZLOv8M;T4efwWuQzRe(wkM2KLKD29fOXNnp0I^HCarPgJ8q|7^?w!s6M4S%z>l~X{0z#%!i%j2(A3y<_L4K(pD1A_822<R4uzl1FnW}sn$=~%;#$$q-`p5Vdkb7}$OgBA>Dh>6_&wG)m^#8$Pw*=645uyhj1Owm-9Mbk)Zwn_$zHHt{$v4z!hdkPlE8-IBfdLcn{NM=@`nBL+EBiUdQTrKhRGf5{VnXZp5m#9T}6d;T8yFuU{{h$e46?D-y;W<${!X`MdjN{tedios;aqLSnLpi4rZ=&B5aiF$8t!z^bYddY?R_BgreU;WIpD(@_?B1KW=gA>R(JUT1kSe>*=^b<cHu*7Vs(y3px1Cdb>sh5G+))U|lCH0-uE?P}Hise+TtABI%`@c!wHjb@`)@92ww=5UwQ9nnabSaFjM)284U_31Dnskq;2pP-B}6&5Ypo|afaBz}{e*loK7*%e=!)QQ;Uy{vEPw0o?FPtq7T~3M=eXi*jLpzjaO(!fdxgKLJ|h>B7cG-csgNJK(y?JWb^~m>y&BbA#Vw?wKt5!iu$U7j(P*Y#?np$hC(6(jP&XNAY7YzO!5$VOqjYK_eH@UNa!D{kQ()4C*8K@TN+lU08li%~uWHU9S=*S%30jH>jgY@cO<~U{G!imN43qPNQd<lNvU)xm%oX*OSr@fGTrpF(<b}>lv_-T)>qXU=Ja~`#8z~UN<q9ziwLHu?ndmaO#{!8VY2#X9IeE{lWY&ijz>=Bi{P7#nV?R}9UbvYxBhLLho#$j%gE#wfp?tsC*um%h{~E3H_5CnIobTcV2d)*GwJWv<slT_N!vtAk$^uS2u}-WG;A+5^gZ}k^$ABuatPpw-GXf$R{u`u@xCFsPPb8jmgtmYK!)T>PaWI5YSEj2T9GmKG_3P>TrgIV51z@Wo1?;ve=iqosm9>W%)R>0pCCRMFbD#al=P~E|1i%FH8DvblkK?;K#CM77V10&MrssG8xp)8&lL^FwO1mwo>Q_!72^x^)XPLx$xHUNZ6s*lQV7NY-CT%Wa!KcYA9|psWd`QX<m*q1&zfm?5KZ4L88)wo;9>^{kwPd7&FV=Ij^o(L(?tee-@kF>D(;ANY_XTBV&l?-$%%+)W9{hraf)>)AYBc^tX3rY}-TE7<M2bBi?GNCqOEr~Svw)ttO?AIeRz$r4>hkwJLQ*ZVcK}7`*ElH25;t!V{T3y!9%<88FWn`SOO3@<xGvz1z^%{*A3^E-cl$h<#^e1J#<jG+7<ibk1l_Pz&KOdkzsyVFKNfZG`#e^Jjxe($_xIM+HD+J;u0<D_CEJ_|u^Z|k2{!tB!@d<W>IKo)93BZrLoEZAk}Yua2jR|DsMvO;E(_<PQqMW+A}+@flMB(K)MT8apkmMUzXX#dkOLtR_CYnj>VulRbu9pzczw`Qq*g<CNwpzdibB;w(Tigs3cd9U*g2=xKb`XEHvk#NLEaXc&TbrRrfzMXtLxBO^6=&_d^&wEM5m%w&{)o%Q?SBFS5>BgA=s7iPB6kG%B1^z5z*~hfMlZ0hAvYv;Al8(4$&@__95_AKK#M*MjbE_n&SU*P#L%m%lOX3e_S{^&oz9551=At9PyAoahkKJvVYq|g+bO7Ys_;WPj5guPTuqkGhs(qn5+#O7SFv?%6neAOzCPIZNzg5%uQZv&Vd(eUYe?cT+w4J&GUbnH%C>Ay%vb6$T8I?yLy?(V!SvW(UU6KD)>z%8iYy#AHcHyh+OFaf>8X0v;Yea-7klQJ42uo^CbtMumUv6Y>K9d@i-Yz9H~3EtCJbNFy>lc><`T#;R;zXF0FHZl9p6=Lg^B?+hw<d2vm5s<?i*2mL9m2KF~q9OC)A`c*cKVq{}Eq8W^XC9>*Xk*c`_8)6^+K*-Kr5OCl^33C9|E?lZCIm~>eBDn#Do(Oq%m^!!xh0Q0^uY($iaSGd)dA=>QUg<ePO{(k9i<I{ibKr@u=W?s6H$1lcrUg{<GOas;T+*#*=1Bh<ws(lG>VzTQ~7$jVjg>K@MPzMGKy1aMRSwv-_qle|(_Y&q6ka@Sj;@N447z$>=c8to-ZRi^G;)JI~tAU32-E&vL!<gwXs@DSf902+F<RAjP6Q8Zf#Pa_H!(Hrcb&nMXuf(AY7^H(^dU9RtxU-uQTtGiRwJ&57*e7^Ts>+ZFo)SI4dpN1K3xTt=tiTmwoS~w}Si#W`&z6^zQ;i${G})6@?ZjB7O*jQ`sV%ku6G9G}{3$3mW3?#`;izY0S!ZrjrUNGqTHzn`_0x^T4nPAeE{-Ae&`Gsw3Ru8>oqsLUorOkjbbH9@<HhYeL=clC3N?lhEuxKUd(}IdUDxbo&Yat8KRu1Oi_J78OKPKvX?i_-sl_qb2Ju&$op7wqhCk=6O@JZKqG{wp1G2J6`2$6*c_4_d!>-n1xLn`RY_1NKs4eZ@tD$Bb5{^LBg#Q#cI%fC*Mhh>lwZ%x#mQGLc04eBJ`=G`JP&fxSu6`(BgVq?pn=*^3MggQ8+~yzn`OC=MHwPut=CfqV`^&5ix?!P32Lxae@*#+U+i@}rS~FdCP7L<xJ4$k%Vk(vEWGqJMsrwgyP$Vm2`_RZcm4oz+=;rdDjkCRg+AEjC80oY;a6I>t@#Hg)IzY=Gm|o5fyS?uT11j40{cAvC3FCnd7TkA`FcQzhVjmtCRFw}jdmmrnW*n$N{P<s&6M^~D8t}3=?%4P(ul?@9;<Yy6`=v2+k=W#_;vTck-03FP%XEnS(7fPb8OvNEV#W%0Fs)O^Zu@r=T1wwFVT?cXq<Ygrba%`R3x*{}Ke+X`hdE8ND7?BfQNHAFs8b&gp+58GQ2xZJk!|-#dQ%lUwk3W}3rhi!krOxAaO07iO~_FstVS<ka@ntBPlv2h)KZP`#U?->ht;E4f!0dH%u%!)awh`tr0nduYt(P~QhlOSxVZ5Hb2|cY`BrhO@vYN2Vc~R<P$>`S6h$v?mIfsJL;~jpy79=VFVFpkO6?Lc3c6}p{-F966i9KZJ~<%A$?OVQsfpW=7jEJ*IVqNCq6L71lRIu`n8@0LWn4mun?|qb?uxyHKUfL8jZBsf-97sj8pAaUa@4t*OsD0E7;E10wk+&(BbiOSBvHga(haW=kLNIJu5%M_+`k*M@#ozzEHIT+Py5tPhb+8MPoafCx}(s@Q&Y;$m%xU6gS91Lw;;ma5g?<;G2Nj8(~nFcJIr^O6oCvl^Hxe^=E{$_OEc^sCPn2Mj)R4s-tj;P(r4>D*YvDF3=upjy~Fd}q~B6rV&#{Z*8yrW;RS`n{Yp4~{>&tgg~gZm|2qzbROBB6u^`c2tKAfJaJ`IwtZLPz*J~dS%I!uWyN)VR&Z5nSpp5}L%Yof9W_W-3Q*c%Mqhui0vaSUHk8^1=HmOWjo>1F7c;@K(5xxKvL=VAmgv5{T@Mti~%nL<fU7$!Y#7CJ<cw4mT0DLxJMHCDvZ>uI~mQb}+Hx96HBQ~H2j%lg)FstaUM<jfH8tUAC=b7_7rfCou1^5=ibQ-5ou=p>ciU$}~ty}@l47j71DC6(bov@qXp9;!WbxAl6Q;f8|q^v57JsI>dBAM>ziPuKJd`X7>`|~aq+9JCGhN2`KfLIohKS`4vm<fr@z?3TA&0!l6q>3Z>ZF7Qy#|_su4o;jiUo@S!LJfxIYTFImMJ5KWlqJORpP@Y6w~mv6zJuy(3=Z#cUacrTI)Hp0WM4Fj+wpLrsNKZ(C>1HZhl=x8y)}e6qO_`S%&Di2#WkF7dDg<ht*7mfWkW$5q<=;O@?VG(<OaW!OPK1&ho<MQe!`3rfwbZb78v42g3DCEzxp4Gz=~)LP2d%FeP3eQmc@<%vGev!Eo<4nHxZ*^rxX`_Hn5T>4g+Fs%yGL-suioEWzDfi85BOc7KyU*UEn2z3vq(Z_9A|oXqJZ&I;a@%bDf<DG_1&Z;Pn+~X~ClcyE^%M4hw}Gj+cU(@0FcZcdwRSk6_wSZ>z*C1iu#3C4HF;&@FZvibA?8d0PC2n{gKIA|)(&O@}pi<Grd#Cgm%<@k4*etPu9&6Cpo>ve&2M5K}2*)sR3J2!}^TALhHz27zPYt78-<nk6AiN~T#C-ZMau+@*E<s!INFjcMBl7-U%`+X~IKYD%ATAT4ypihnX0p8VtT<8L*0WzPSwl5~u<s`asq4>|oO?EE$sI*%;>!V^+szHu!Puk_hx81jgGLRyRJ{@?h#+O&vF{tL!<jS+-Z&S{MsujA3m=M2JTf_emX-k2NQ;$f#=QL4iY?0c|ClHP`Og$<(N;M6yzDKbYSPBws@yz+JKp);)k#h$iF+Y=BFT#I`zd}KK-dvl>iBWP$RBn3MK^F{o<K^+mXZ#ZFxO*}F&{Q?U`uq6=irkUmqsox6~Nxh(7@o2;oFuQ@J=LHU&#eWe&kBN^$KIV4<fiV=B&-SV3kG~8v`*XqXJH@I}F&&XL8@{8C*3%tnC#<fc@Mb5OUXG&eW%KF;l@?I`Ijn;CGha5Q1v~DkgHhh0d;v5P_&4L=2f7|0f*0;s7Q55cqR$5q4!I(j0w)K-Qkhx`E`ZXIG|1)Uh`+8y=<5k>lDgtRqLG^#V|g-_^Nrai_TUUl;!}1gYZ6G+Wx)qVZcY^pQ0;bChh>%5TQ14=9<E|?CFyxFK~&lhYycBAXnS{NNvS!UCmXZ~)ayE8VcxUkz)>(yuy&7Jw6fVD67VTIv5OxTBD62y&Rsy*jX2Hc0?*h~Jrin#A}$C;fY|R#Zr@9OM37hltNvAB>e*Y+;9?u?a_j&3G{;fAi&h-HJr6C(5E>xWel$kQj>#j3!OW_IW$?^xG862=*azU00`;=Rht6)Vb^oF#!u<J&TY8te7?itc%gSM5H=fH@gmHwsEB24^Czr}QXc2Z9qj8*uu7ip<+FRS(jg;ePf+HQ?k=HEB>10QXy5*ls4uqhchsRT5D471fK`GeHh$sTb%s>$1SE9GgTwB$FIa$l{KQnp@sDx2}H%(j%K@m)TAcRbkE8rCaZ?;~;2d68R)4`*i^d2fUs{j{nkKUOjSNvHN{T8GE(mI4zPzq$~U4qz{u#TOUb=>I@pDuTLoT`S*)3ED(NN;PNc_}l+ijtJcpdu%%9<poHozWRwT%j@#TxA9JWc|<xP5wXw+gGE-SB$R=fdf5-XCyZ~vx?rGsrxYi?hsy<iudN4zzVFtE7w8wVajgl$v`gCbp;MzsOCmDDE;h!4Oj?VkFW)0@ey_$efKFExl9IK_5H;UOzT#BK{$hGstIh!7X=ack2-x|$?`L0B_38MN1p)Iv@)8eYL!LG=QR)_{WwSg6MwRv7xd9#m;u$KizBbC{-3Wcp?#l>*19q7b$M>w#JT`9odw{(A4E{^QEIHt9%OeRg$JHj>v+{uepg`t^6Jk7%I!9L(H(kWo%53YBfpaN!5Hlwdp=^o+kzc-%lVv`px_c>c92`sfkOZyu;oBrpnK;buCV|}gDuIGSn|0?GpRTsoVdK}=K>%Juj9@UaqJz6KD+BY`q0XwDx0F<BZF(&w(%d;yFfz1Ca*1)x{?E4rYtZJ=&=H{M=#(?F)=-(tKkN`P?$C^(<%d$6xI}SrHR!H+^*0o49DIw8f6^!Ikv+e#gYpbFwtJ;>Hrw*ftwNVTqkyj2we}q4XEgFixwz+jdgjg{v=iJP#@S{Kvh6n`r;cAAnH}wHI;i>ySa@E?mn48F+z2;R1~j8juF#=xOB)>JxC!QOw^KsI8Sn=NXykL*ExoucG4fHj9gI-OOq9Z_U}2lS`b+BvbivbIuzkuS)f8-*+I)CJ#=%*r4i8{gAUOoT>T+Hh|7S}X4+AL;IF8Nbk)`6*=3e?B3Ap^drk=0N$6W<>boD-s8dKYMSfvnHU!0<QXrPHZf*Fg*UVWvE=^=`6-2wV@#KP5kXSh;V_%G=cL47lu~&NwJ@fIp$GXdpX!4n3BP&amBnMDgTkr?|6!E$<cJ9?8=lgc(>HJD^8?D;F%i<ZtadBKm_>ca9I`?y>TQa?r+R8oeks%-*f-tb0$m|+ah$#*u;1cUbs+4F+VP~a+{MM|o9+;c$(jU72Gxi?sobnZ^x-(oy2*kI0FEr5@A|=T$cZbQeQD$p}*&U*iNo<2sEb&Z1Lb%h+`yRQ|pMD2`u{u=VpIquEe^B)=B(JMBPquR=7eum<!Qj0pC@42Z<FO6!8f<w*oc2Q7(<eoI5eq_m7V|k`<orKK=0$mWx+IL+m`HruNl<-alv{WOSoMt0pg6s4q##f?$I7+9cTo0<*nv2Iln$P4o8}Pq3{5hb3*Q>m($MQ$8gs=w3K;)zBAj7-f4pwB@xKb*jQX=lhi3E97!?D91l9AGPIr`T4S=(Aug>vsqnIB93{jW^Y&C{KzEampTQobOtmxqTzDteHGU+L(#;u8B0XkdqWDhTtcm;82bCt}RY8;o_C{rht0P|4CYL{K3en#khn|VsmF)fPPxc1bIvq3O9RX<J^n3o~8M6bg9YW`^Sr^79qH^Xd#eVCJOS{3L-j!Pj&-fS+h!6J)sp$!o#`jAiaTM0G%bDMRPLC7|*!TOK4j{21E#(}m60_QE=y~PeyrV@nl>Gc+mUHK9d<*^{9T9^7DvnRn`Z?evPU%_rAd8FIJwPTNGS>SUdOVANvE2arFcQH?dw>Lx?bLspjZVSTE1(DN{Z~oOVgvp9Agj+$1MYf6LMS}67UGwwiwksGy^w6@MEqQ{zR;0Qq<{w#%bF)7f`q@|vQILUpEA24r3OZo_!42y%iV<QP{?Hpmd1ADL_HH3C5a|$HpaKy)DoG*CFf@_0o{RH&D6=`2S+wnrWWfO0t0~KWO)}@se*a{ufm-Go7e@Yq&6%lKK=#_WP9day5`^cRF4(`D7`K3a964JVvo;I77&6+>w`^<74w$j)P6{H$2Q5g$H7sx|+T7({hnO+cX;(Ls!YVM2qVvfHVk)j^5Xs4R54bBlDvk(90)y2|W<&ESDpX*^iOsw_6NUiV?i8RY%QqOGw58{?5bs%C9<1aX(%`1M5@!iK8PqB;iGsG^`f}bi!<e}Zx!%44FgupN_LVsM;bx>Fd65|bK<~a79Whx2dsK`g7H36tCWGF{hOK6kLE)jxN6})&{6?{8_!AF**~~sEA-wz7yLq4Ujy9#)yT)4LIgjCJRfcy)qWe`03R6)4?03kAo|c%YYSVLM`37o2t#`PfOh4j>;k8Wl{Mpzf3r5e%U({eOg|)7FNval}TR(X0e%3fN=l~73ub}#^+T1KE)D<$pxWF5j;)FP4LedU3*N4+2vi>CIoZJqD^>e`7?4pxUa--zs*-EINFL@7zdu4{eoD!((WucK>;78LkmOe~*omb!0#fM5!Kf6q)kv=4T5f?m|Z=RWI0%!D@84V+_ns~#^2W#Wc({UbL*i)3gudlVGHm-U?Po*%M8r}LMti9FVQAH4qG|zLW0WkK=*`DPZPlk~Iev;B+*6j+?w6B1tdGcT<U6+8NLs#;I0n8b&iWDY_L1*z5a9fpzuqbnpzQ}5e{kD`aPfRb?Xk^xOw2pugDwIX&6ULVkJ%^s59UA5z{T|Y?AGIK}TCafd1-flhA_k`?<PDuC>hlh(t^AepJkqM)wY(X<F`}kGW>~=*b$xK>?^J0x5&82cap$$V*gy>`RP09XYRpA&Dyq6w3hYf*jySsu@ZCiVEt69f6b~^$KxLk*3Sp_kA;s%^Y6ZChg@s;Z&3#jIn{>e(qq`=nF?o)IV_~KKuRI!~GxJkl2ZO3_e*HVOm>uXEejeWBBwF44Jveothj=Bx_ECaI<f1;7hW<y<jr-10ON)XPRMvt>rEm-oHqBJ~PQ%DN0=^X7UZ+3fK=MGDGHS)LL4v}I@J`bHvKyMd6{}|PQpe^9t@3zd%nPZk_X$Ca=U}Emh7a?BT>T3khh;jM`Wf}Yg;ox4Mb~mVx-NrB*YL3G8IZykL#83V;|)h&36AQ*!7j3FF#sO74PQj_;B@}woq|+5A?V}D$#0^()*R|fk3}s)tbewt#-fbiJ+(Dk`r6{8-@)SjViNXDQl%1+>59gJW)kiGJRGF9>FQ3{TF1_zurdZ~pUT*yQQPC(BFx{6*i1CbCiDj&pw#gii9qYi`ch*4un|4Qq$b3gC^ETqSu%B51ZaxQcpk|U{#z0;{57JH0#OLo#dOLWM5xJ4gXSX*?8`%99l-$!UXRHOvVLTyOJ+NGarA%^JPf)~U`d^0J*I~cI*(35AJr|F&lCtNcNGdQD3iWOV{N_(My}Ea=lvL{@Bge&6)NE+nm>s&iZZluzL4!a194ov3GE}jG(~Bog>)cjK*R}*&c~ZHKwwCWH$MQuF8MKIhJ_Rg@S_8{Kutx_%`mFueIvX0wOqDtjs5i>Il1^RU~?w7k(@>6xw<D-8?}E6f1?U3Qo32*LDi;w`Gq$;dbd^!5=WbkJtBJlUTO5wC|9DB8_p>_sVL2t9R#F$b@?-_e|AzzRWqW`8Z+NKQS)Ew5}jd8bCT70d78b(+6fdhmUmh$9?3Ik5gl;EVM!sD_fOdyG#%jckCAAmJYuS5(ye3|?((f8LU%8jEN>G_RSq9dn5$%xK1u@xpuFO+BZ?*8j`=S$k|?Hf6JVr1oZ#k!p@xPa8q&=GV?-_UeF|g;Pt?6V%E`%cgj$0-oW|Uy_=oEN8d%yB%9iI%Vh+^lMc(*=B#6>Sm{TE(?)%C*SahO~&o@6l?4$3lpR=P4?6{|=IVs_Oae7wKHlXY|>q0{lJCsFoP-hQHxswnYK(%Z{TXBXfg#ajF%JvORMvM*8Hp0nPX0-Vc4l!$Ea<G3JntkS%{)#jpDQYP<+l3!J9chd_{EPrL{jVnA)U*NQM$kfcI!`#~oNsgfVt7x`i<X2WC4$A!%0&{!7-NroIIRG~0G0p&ACr*#SJ&5~bRJ!7UUv$s=Xg4wB<<asBPA0?x7;2)opzfyyO!=^<CRX9%vSvYe~bzU)UU2WY^QdKp!`<I!rNYcgi#0rRWeV^o29jp6=JPfI1_VLm=$$qyW9q~ak-0PmgYu@sa7s+LtWQJVU`Jnav2}S;Y>_43D?p1GAU~yw80n#F7}D|%+iNhV|px%Wm%JCbvV<hwbJDugHf;Da~1`)=$Ku*&BP8g8P=*wg2G6YH-p>WXkxL+6iEu373yN5d`u=Bn=U4{Pyi;ArIV6|bOKCfg+(!^Lx5FYfK?zxqJy1<faI}rL578@7i5rpMif3GlAkDQR%|6eR06S3n^V-8AEb_H!$#WR0ntVz3+0*<M1e{n4*&p-F^<p&sdYld0NqwNj<aD7f)bIiPV`wHp*T-7Igf`0Pyl2w8jPk@84adYnhd67;vh6trfQw)x~_|I6cmFC3y+h77_~WqXtN+sw;^=-+^;!)Z}VgKe(xXkLH)?hlH*2ghVIb&{U3}CUw2u8I;$H!8c}TDkAC9Cezf=a0+~U&ZF^AVzFJTfYBxs7gCF5b5ZEt9W|lGjH*|FwHOs1VNt)zelC}_LO8m7#xN@C#TnP93rMmYY8NwH3WOw`Eid=L=sWDKh&BVE?)Fx{a&-ACD`-O}(EwuxOQl)m{b;|7#w$%Ri`1IRbCG_@{{;tm}xjn{x`3?K+OZfhMgx&4?`tYUti~ssT_~Prr=(2ZtRZ1!4ev}gGy6k_AP^CiX40jj0jjJqIU%D3C>px`a-Lcb=9T4b&806pa$f$4wc^TyS{O7qYY_vUn@AzJ`z87V5=Jjt<{(t1>&F#<cxwH5BdWHME^U8|rw$K{-H(2-zii#W{1kU_tQ)Uq@f)&K0s8UT+tqEY2I}rhHSPfe~GdIXUWcW3JefM~XEw|eg{v0JT{3{3rmI;yJuG`<5ta^FA`lu?Ne4^~&4=RzYLo14dFT25IRSlD;OP>>WrB6g;AYT`w-Z}0Lae^*3&47=f#F!|4Y(9(m-uPPOvz%J~o*(tk6_i2PTd%pe`It`yv>o!r{gm^D<bWX`jH*asO8k>=<Wu-6-gS7N6l0XJ6;aoo!S(~&YHl>?BNKEuh%NAzOg2tZ)<My+NKfAY_i0C3zdC{JJ_vTa&c-gT!SPVgCt!C+f=H5%RzyfUD2?<rPVdo9J!wF>nq$`hFGz5wEjUCd*x<)l_ndj$)({;xe(06Qj8nu#>(B$N11wA6JZR6~Cv8fK$X=?(PT(Nj##TgIaX*4&6jxcrn}PuaZ13#fn@{F7uF&GbZc$YBk5Y_*SWX&2j!v*IoU$H)udv79?~jc0=1cl8)FOQSye?A~RBFfKu&KRGWIfVarEItVCvpOh5fS$tM*{)>A7u&?#}bHBj6xEKgzloNFw)pj(C1MABU(7EeHWVPC3R6pQt(tc4-3+Un2M(f6o5?dXo^8*?7elr7L`rtw%TwV&|~9~->)cLh$#FPtnmbosH2N_#fj>kTa8VFWXB+CW$mqX!!Qw~$C793#w4E^L-JCYTUM6)9?kuZN4H5K6k}$*%amxyD=I!k(nrK{$EYG&D#Nx>R636qhaHrNIRt1re0U_%G+@IbK<+ZA`HI9v|6cKf<KD(An;j@LjWF`CfaQrB3M-TJHbJ(ppQNcdMDS7%iG6b_Vm-$gecNN4AEQD>%BicL1HD^nuex?wdDAg`I;mktRi5<S%K-O1DuS%Q^w}QK#e;U(LdSs3&glE4%+<+~{>GAV=X@uLwnQ9}J5>9>G}_dhaO^`4=>0Q-Q}l10S-O?i7B5L<d4hbQ_gPy|_rE*c-W2gBCc6ze5fiL9@Nb1GD%)8p**IxhO+%l|gn$~`Pyi2Z;6{H;CXECJ2Za(karj1IP>@VA?%gdhibor8n4%0PVY%Zq&iBxm7;o5v0KGo54;z;$-F{yBj-KS0P&9l{2u++l8;w7}=1a4j6_kMO+><5PuR~kVLn_i=Nve~~gOSZ42BkI&*D1)}B#Nfd<?=*>#b+`8F2$irIt74Q24+hfirHuAgX|`WG<`1CO+M+Ja*`e+H5kquY_wqInxDy6Bb7YA0K9sQ31UCt_^T&40eWCD8hr>jCLacKYNI+5f@+RwLfP<n)eKESAyh&${O2^7(-y$gx|$%d^9bYf4II(n1|r_$w@Qz`5s1PD@RM$`2Ot!z{;SE^A%;NPN6uD~dx5HSU2&_kg)#X+%$py?D<rcul^S9|+)0MFbq>f}wl*<*$pi5P!h?GtUt~ZA_Skg<Imq^0(6WrJ;En+Sl^c<7o?t4^J>Ab!_wzT6ef#Gr*4K$yRq@B&Tz=0l`G)Tmy~~Gms=Xzft_uh31_>9226_qO;%I0h5mF0rNHG2zqma|2^Gdg+)E)jpYP#~XR-A}WPhS@eyeJ_YfGBOG1iyeBf5x5iW*ZE(l=mN->u}CsLpYb??}{4Z1xOPSv0FEc`#O>h9xfa1<z}G%&RqJ+#wnV(q6d8ddKFrvw3>APtJSicL4~(=2D=Rx4C{X8ev}Bs?3J2@htaE(CBF^+>6N#AQ{Zlk8AGkO6eM}o!W1QjmD;+#brTT>X^$rVQKiFmflL3=k$ypV%t+NDBI$)iX;UTg9tCc7<D5Di@e$>MLujt-v@qfK64$O7stP0$!GY!cf8CWvK=jA_4J7*oo_SZWfFIS<4fma+%@%TFYj2(AIjYq9A2xYCNeB#JiJty*-tUJf-~=l=)4@B_MQ7oa`dnbcmGpD8F!Z6)jA9pgc-Mgir!a`XdIVH$&>%yz8(-8UOyHSd)MrSU{$c`>fO$&@ght}q$Q=PG_?W9q&b`2t=5dRWu#nWa+PX1n9I^1c>8u8cgb?_+_9P5lGXnVK*(&LzGc@92`9<`#L)4MQq(9fP%8u5fDEAE%%lhYM@2`};+T|vI-}G6#jW=y+rT;2E^3@MdeLE?=iAZ;f=)HDn*M^c&ae8t21Zjy})}Ozn+m`?0g?4gbaGEmr<W{x?K`v4)<FP}y#s~;k_zt3*$kwxu65#>@hBv}iNFo$At@&z}+H<To04JwPFn|XEe2xJ75eMMzZXrI2DEIm$|15EZ*sgX46b4Fr;Z)}$-jTm8&1I?`FT9cRNl~FD^T$04Nbr10vd^)-o7S4UDlRut#Yc06a%w-(C1<vIkm(E~GDNeZ=LGTP1_fA#oOIEYHvKxhetJQ|MdIj6WCT$K)R>Q^szjU?3)}f#^%3*>zPHOuoFCB9^dTfzPmAcN0QIykjJ-#@ac4M+{AYskBxuU-kVt(j8TQ;do7lx=(>+nW`uuX=@T*%WQQwH+B>;zrk-esBCm5<*(Y+-Ln}V0J2~Fb<5#2dJ#o4=?hne6Ep>7057tvU24b=uDLj}>QGNd)bJ)c8anb*k{iaZs}9S73238|tbb&qTpojoFFC;WuNxm3~kfT{u_U4b2k;#F1rEtEoeLT95`q8T&&@>&II(?&Wmd$y*f23Z7>!BM~kj&LU>eza5?qOuhSLHoJoI)^zTi92KyGi_doq0q!SZNtxH9J-`T%wNZtM2wlXEi0qD*4e97=gHq4Oy(g22UjZOi^Vu?BplHbYbfy_mq1?chIsEN6ahQ>l@IYzx&rJv;6@WG8qCXMb0D-5JE<xBX%l&apM4y{!L||pJ|E-;3Ww}M@Qk)JtyY^N`y#{Wi^;i5)}uAR@&KDi$#}Eq4#%31ubnqH18xgoQ5s8|MC<xtusPD8R$~h`lx2GKgYUz$Uo6^#tkfQ$PlaY}4hFB0Qr1@OhEqf#EvvH5U94UkfvuoQp7w<(w+mh6<|8WnM!EX`w_9inli1McX<U+;UsPoW^fyuh)}@qEF)#4rSu8#K%3`5^(M~Til@5Rf$t*Rxd$D0l1Fo9mcfRiWr(&g2+FdJBSIjsCsmGK891=)M>;F}mc+><KmD>#?X+wyS9apZa3tJhlZOO2qyKCJQ)ig2kI7Y8xp%T`N^3$}!H90k*(%zE<P#J!N3vI71T)gDheDfeiqyo`}t_2>ZK;4I-{uR=Nsh~!-8a6eyZk)4c47*+u4d<$PaL|wQquT7+C$~63=KlsQ03p)b?^%;tUN)kYY^t3p02L3D;s)?2Uq($e7%HW&;sHgPf+v+=1LGd4=R^(g<V;wcZUX`-M*^|(Yvxj~VM93lJYl&=K^^_dPy$>d+@Nnm)Kja5?#}pBXPukxVlabo;Pw3naHCa1IG>E^E7W<j^_2Q%Bk*?(urS2ZtNor>dLrCcG{h6tr&i{u6vFLV(lE+G_}|lowhgml7c-07`*v|aOn#PA-vIzfmn|CBSKDP71L<&yqnD?unk^f+>~;(oD6`WCIYG%&(+hbbUs4JE^ry#!*S0diAWo*ooLJ}5E`^f)@t(wv^Y_f9H3|TsNtq?d*F|}4eW><6w@EV1fv8_&UbX_AYXgEr#_-+l)L-h%25FCSsie<fMm;pDzCtEo-e^&ktqB81`|!mUFKaxRq*2X#s$Qv0gS*l?@^~W1oXXXh=fPo09u}Qf+ado)aopCK4<*m2c!3UthE!0DtWvLf5Ua;`stMb`Z;52GWN$=PSEDiGznajZ>1lHz&g~n4f_kL~IMyRd_K7*Me?n_)j`ow@e((5KrUid<Iw?Qk$c!+4a%z$k@Rg*%x<suGaKC-~`vaCBjt2%k`Cw>hxhByT?*g9S3Mwa|AohZQ#yS<~Bf#s*yS_z>A=aynY7#K#E-Hu9M2*^HCaB^I-}*<FzLOr0$P0N<o}@`Qtdn=~yt359?JHTiBqTCEr~!)jExeCR6q?M_>_ccAZ4yOxBd0E7j#M@z1l%l!9VVnk!4|Q@XDnget*d?>W3YkD$vU~yH9q5r+)fjHM(z*l0;$jDxT2~eN&(+1B6z>6#&55mSVs{eJpcqsIV!`kp~w=x08^X9*RSt}>J=4R<#;(Mlcr+6oLX$Q-F3mU2_u~Zdx7%>uhm|b18#PhEqY!~PRc6!?h3ME2RENF67x)_bpCFSk9!dr{*hnCdM=NjJ*Zd?N5|PEPDI`vT%X*--(;>Wv=0GO3yQ2Qh3Q?F!(DYrq2cEfq27Q#Avz?Q;;WZ^*!UhM8Z*j`x%s@{Y00JZB7&+Fw-sq1HjYq=lh>;aws-YVz|nL>9$7rQMNZvdhX!xzxamlTI`yUEpoiN$)gR!lq6iW&=R^#W-@gXb!>D8#&?Kkr4M+&gQ_lGP?-vJJ<{B>`6?D<48<k^sO+=WriZh7-lW2u_f#q*~@Hl%^-!)WUi3CCy-CSBl-|dulDKKk&W(xRIasyJLEf<OQA<hn^eLGM`TyF^yMU5P~ff{vLZ9@Q6ri?(QE#C{aiJ}`t!a(ONT`;v2aZZf<t3k!=VydU5t?1tH8GOXE9nw8%uBD77tqTnAIsK^A8GX_|IgAS9dQu7zXf3nV2<yd83g)Z&pTSu<%$kQQlzG!Bijv3u(M4$D03aZ$q~`Ix+4}1FXklou{P=o77uig|vdH>29rfc>hHw#43Z#(!eFICKndcQX2_k|E@d0sq3MlxkD2GF#g$SW_JD%}`%;ZE<!mRn}uO5UZ)=Pr$360O@&$uV<r5x+)WK#$BiaC!R^HRhV(mUZ@IecMfV4w=gT0_En-6;`zi23st&35jBwFRnB1xK%^BBFA-hUPq+`+^h;CLykG=zfUE)l{=hfWO69AFy#awUx`nx^|AViV3l9u>Dv9gaP9N`+IaoP+*2do;e*)BZD`FXO;jDfHM@z0IJcv7a4#pWH>+#UjS&hJIJL0q?9S8lt_t!Cg>o40d4_u0WHc@gRB%_L%;z8my!e{1KOYqC=+5#ki`_85-%S)AM%OJRefEyrymo7aQiFl**lqzSAU_X=wl*p75Xp{Q;q84VLBb+5R;l-Cn_pYqHl$ZD&KRmM}Cfjg+E9_Xqbo+TIid7YUL8$ds6qS!gh7pNp_G=LVERS6h<08hMP}W*s)Tq{)~w>oB3YljZOo#n`k={uHr1Q;lD7b_=(Ak+EaDLj4A0nq|S6nG2H4?u3bEf7aHM?xaGLK4qDQw`=gX?a3e8N8icWldBQR_S}J&uX>C#bte1+O)st}wp@qa3lN6=<bhDPDubLK>;w~s`hCgtSwba#yg!P=9kniM?r0&A>@eq|v#YpT5&iM#__6jRATG5DxQi|hS4Z|6eJJ*UavxCT>kQN?nnLmjt$gwC^hiGw=M%GNS^!p?G%JHN!c{)SBi9f110P3d9BgPOZ(Abekr;ozN^HU8UO+gRW$Q%>I2q{m8PYw_m8WIf&fgpf`!WK8#X)Yg)_0>FgIBMH)GNMOx-l7;gQgw-}?k{R4d}k_Vja)AsuUK8}HtUbsc33&hGSblzG!{!))>avUIwhY)oq|!9P%L#4iic$Ed^6;jHD{#SNeqR>Sd2Bh{N%6wtfVd_LKIFYhNdA>FT+qMD2)0aGA34?gzS)T+s{1&S(8pk8l2KL(Rx3^1J_$bnuC|9n2ob=TKn77aff2ci#1YbVN}A{u$!_&6qBz&G|{&H@{cl4X;V`{8oeyBB%&<b-OW1=#&{&y4>w^PYt)osc+8c3>15KvQx~nD9vkN=pmQhbLU#JfSz=okNvI)>GlWqSr6~F+<>tCb3(KZVQA*p9Jd5ay6muz|(Cl3MQgoR={PH7@=%r+7-MG`ZGJiTzq_<>F8q22o#}Kttb5-+6w}j0~x0(-M_G6xfWZ-xzLs7Ceq|i!K`O3ZV+oGEdohU+&k_x#D+<anNPBT~0X6!}#9}~qb!cod&XnE0NMax3^Y#d^%;+Tv0o?)#dWp<xSt&xQMzg&<KF>^m73R9`9ijinTsvtz3k^%))(M)7i@oXehw#S)@iIUB0o<t@TF&j$_jjV{3r;|3)dHNOOW!w_JOXTBbgg=GUmd=JNzV3QCq^qLEjWR|j3BMZQ>XVtwF>1VdR31b$IYPaROt`E^W~OnkA5U31MQN$1vSfrd8&dHxr;JH#$6-jr;&0}qOVlx49nwQK9Dh@gsM@$8?hHw!W}rH;e3vCNq&hGBI~%j5R}_Y#F7%vS@n%jm)1M_XW~MQjM|o+lDxQRd?cp{h;#0_PE;_7IC_nq+-PI-)Pj#k-t!pwB)3r&~aaHFk`YdW5k~Ko6R+^SV;*@S=Sbasgq1H`N*M2FPT8C&zRJK&~&`7;LY!Euh9vw!*%rH`NqC{5l?lUdKl21vkPWg!)wltzdBBI+ZDxw(oQuKF%qZXAom49kSQ5A}av~76lj7&WCpou$=shMVlkQy2ht)zHs$do7R%499;Fh;5N#%ekR@#8{gOi7z+f`prjkzHnKOu1?$F)7x($0Eb18Ch`jOl*Spgt(J8x9}lG^cy0TC``?)Jifv`=yjrbl2H5>-wdYW62<cz@^VuX=<%+i#y_jmn$=b#HIbD}iR;aB(-p-o_?>7v^%9ORL^9HNL4qI3G|1Y^JS%g>jVYNes%ms7h7K8hRridQnwWOT+Uxtzw<SbF5jCDh?&jiRf>Rdl^;i9ho%BeU6f!4`RGZ#zo9$Q(X%l=JpEDh^n0n^86Un51`7;Z%w$ysEgGy`-i;tJYeAwuHlQv@XRC30usx&THWbSBYe|wRKb>fg^(P{f%GP70~`fTj+#cwg68H*fh?IH4mNPXEBPFM|2grtnpUov^oMa9|7BjuPntIxx1l^&kGPtk)YpHVEYiN~>WMIwSTBa5>EiczSvOU};TBm<@iFi0SX;sHsO#K`6VRAY`&iVDTkcoYst5n)IoXaK+fKrk~iGz0>I0KiWVg7*)6ftKj<IMTzs?jChWc;^5CC(nJImqMssfY|6*rDLMc%8#Xw7?sE#<spUe4nfO5e~0E$|NV3dX5<O5VH?TYPercpANA-$h=`wp;IT{=LEu>@@c8el4u?UBJ(`EJKG(1wSAaKT?K-=_=5LmdMbX{F&yMA>s1JLm#apW8-Vvqe!9OGjG@eqA8;7VB2jP8)Gz{}X?&7=|?o9i~jINa6umTJXOl{0`T~AS4X_vQK4^z!yI2lAV${l}~bMWv2n;46~l8x1D*ycg+rdqyAY2#j4fQVa+tM3`d7(s`Fx)#}3t1D~&u;4P5Al@Z0cRL#T)`efrGGBo?0h9=Gxt-h}+B=P2O;zHIz2S}rT>3~0xyo_`w095GGp7U3AK~!K6(#1x06^RfL1G>>1Sp}I=3pj~Qg3B~b4xMRAp01Gjy&weHgczdnf>a!!nFxdN<Smn&bAHv7jlpluhdY%(hHmzF3m(>8PO`k;}&fjqbT=1sp}|m?X-?`mus}B{!m2kpxO2br>gN39jc`(tE!Ezc}vOw4o+psJ?P|7fA)bg*ss#NdC2H(_lEoPN<Olb6?qIQZ<ecW<BQo50`c0Ohquf2q8WNB7cD#2%>blAI(7+V_y8y~55e%$EG_d=e!HnjUV3eB+}TN+tH->VG|?(7IZ2<JmUFTSXepF)E!|pxCF`g*3A=6bp=DU!8htr!Vlo_j{ujX0y#_aQB!JmLaAEZRB^4CxBw(GP-So7gW(wn?_({X&mzh^(PL;(A@jFM_WyL*XtptjO*GiwYZ}lNj*f%5dQ72Q^$p{K0cUh>S9?C>zKOy;S`{=}ONKxb64SCC*p02P>|7zDo;pb_2YC8O`MAI!ZpG!d{`;r0=?DQ@o_&6+t4xd<nx-Y915iBUwzYE$dI5}W?EEMIe`fC=fK4E=Z#)X-?tOQK1+McS=0=EO1&C6q|&NMB~tN{>j<HSH-Vd0<e-)kusAlI_y?`EzHM<iXA&trwpCu`w#v!M$Ot;%EyB+x{0ZGZkt6SFXOCSV3PbttyG=T;gsnZ>-|r9@0ns7+#UGiwxmc2fUNfEBlVdk=7@cEhc#2Kp8r%T>vVGXLYEbvvCiwiU~Xe%n>G!X&szxwM{jj2hnEC@7izcjm2^+Ni+*gj=&?pmlzP3P2_`q0IJ$uL`spXo2tFg{&m!5~ni*TC~@!ak%!cq9JoY`)fd>thNFZ4~M|4Y82+`nk00++RVZ8o=m@A*&|>ikO4QRo|!~WYX&D?H^hkLQ_hX)*6o|#nK9M{xUw<tem_i18RD;NuKym;m%1~fJpkf8o)qR~h1qFfKFU<$AY0YL-`PFh^Wyf9fshbYfEHj!I>Xkz=_0ZmJZSgZGm7hRuUv2ipc*@SBzOSx7+<i)<P3HO@0^o5a~UHZwd442@1^zSqx-q?Ej<0bSx?*HH}Lc%l%ksbNoVLS#z63PR_-3-Ie2U{5Tu`w2!Y#dJVZX)_jE~!*e3b5<sc~v>O)HV^J=5z+|OUoD<IfcKhF!Tp^caZ0<R^&1c9^XQC+AEg&L*)R2NB}b~(}btv-60cm7uJc2ZxS1L-2!6LxaXA8$=%bBF&eLmKF9qPEL+SR{~!HQDN~S-`A5w~~@&7}NG>nV5I%i-@-YXZ&ob)Su4zo}oJSTCj(C3&Y@>)YmZqT(&2$;P;Qmp-Yg~Fwskxk|V<3)xo3uY)ng8jM@!$gY<l|3$KrAE_EFC3#Q)ZM#BX9*GJe~!fGIG2hJQuawXp5ZNW(G0{nLD)m{H`F4g}vSR1k49PCG@D#ZzYvd10wUg$)IQCm;FB4b#5`+>FS`*5Y(5FsCMAbn~RoY)X*g_gu^@{RKN-?d}+OFz_%St8K*D7OcT#iyT0Ae!G&{H)lmF$y(Gcv=+QbBu*V>FAd8YF?rEHy@~&w3+>3hoe3uzUXA}xeSue7b&49{!nyqX@Cbc|3f%n&l>)ARcJkeskNAUMUg9?pEt5p!GaI<0m3wUy7Dbh;IaM?%Ri(w1$UMoKZj^~Sgc{9fXEI^cRqj)%>N%AtQSw)2cM)Jb23Nz0gwxc^DDlFAVS}vS;J+VFRuR`y-%Rl%&A?Nti1N#cKpdU^1Gjt>U`x?n!M3^M`{wSdL4~G28(##XVH_T*k<Rikx^cCs`CJ$iloSF)4!}tVs&Qvn@fK^LPgDO&HzE(4w}r<+Mvt*?i2tzV=FhKsz`UYC`4ruL8eRTLd!|XX4Wx~+`ROEPYPEW2uuM!ek)9!FM%{c=NzjztgpJ9lIyLk46n(1^eB@5CLT9IM$PApg0T@fJlf*JZeG^%DzxST2<UE(?B4*2n+^M^{lCQDgthEr;0SpddF275O_|CiT-$yI)k#sxxUODFB3yUwN2|X>UkY0m=HQr0Q&lGC07!I!S=V_qWvl``1LpicJ^)d>?4RKNOT26w{vR2(KabPu%F<v0Gt>!>MN&4|Z~$_t-E4y$;%}(bu*8l5kn#>7k%w{9^8oL*TN+kES{R+hu{SVCMd(7Ytbdkp<a`G|O4T{zY>B_xTm+qwY3k?OD6IQ}VS!VX6Us_7>J%}llu`r=33!b5ED`erWM3mXzWO`agqfX|#TCbIuz;Nnvm?h_#@zr**Z8jzo)du6d?hUzgn4hywS(peAjFE@Kxnr<7~@qAxCe&|0DEdaI$V*Ul7j9UaJZB%u$re6Mu%Kd^MA7ylCWRt@&o}d%e<;l1T}&9m*dSzQ*&#bRBVl$(Pg%pR8L>6=qEiEcqki~w0teZyjq%SvIFWv=wAL$dxJh*%36#7n^Pm20S4z`MkJ}z5!J%1;z+j&2wKOvz2Kx?G|<k1^9Pjvit6UQomnuGcK4o1yw_!x7vPo^4in?vmt#vFK&P2)AsJTlP?E>6?K{pT_2XguW1><Cu%{thR=Qg>nVIvgLjkjE7roBLmti~vHiU$$t?-L~Y~f){-w_qSNc29J3;5U^uNk9urWD&G$K<xb<qVK}3bed&>?q(;(9xru_A&|oWT0utcY}7A?8_d-N&v{slXb9~il%k(@MeGRk^*;0-{um(WZyiB$u3sO9s<LrSy>XvqJt@sW%!O3zoXy@m45blCl-By<Q!hg^wl>g@bbts-bof6S;n)>rY{QVEFv@hUonx?lEs0s=t06~kQd-|=yX3vV<l78>G!=A>t(d8m32_&oOw82B7(N%3Sjl^DhJE~z*~<)U(OkBP?~E5`5@6z&isScei>S*f#%IWFz4e8<TiXE#j6BzbBNW9_@>(8`S<rrA^xiUvwH5;Xj3V?H1W{m2|NaL<mP@<a@xmVRm?jfGkUkSViqyrS~J_kbggzed06R{{i$aDB;K!vW}W313X@BAA(ffEjyqXAHd<+{TPy%8IK7CDU*rIdzqZQ((bAurYg`8y(?iy!!DftjcTw20S8SvM&gHHA%DEzzkBk$xP|OAutEs3Xm-ZZ)o0TT>#a>U>@PLcWF*6a?%He)sN?v#B@R(sU3JaJ%H;sd)!JgNQ<T~n1Mr{7yGvSCos>=d&zW+aYWrMsto`yB)Ww7X-JvnnRa)nuq9Mr4>@~m$xWU2%S(^Nm$dw|FRUdLdLU(cw@w;%_-BNx%=bk(8ubu?wwAAf@(ZD;Fz0t5*~t*65B{ZT*Jm@}qc->HEz`kvSqb{h{{OTP>rL~i^3Yb)lmaZZUM{7Ivx)474$^4YhUuomo>rp5bbg?X?icA8mrl;{k~pT&g)=x`6_JIn6Xz0(O~j|1*3lk4+dnWlUS@TpWT77M-L;cW}nY>H^Ux!f~uQ4`V}&1lC#?r{EvC`t#bZ5nsYwm7$$Dg(CCZs!eYM`ZD8BX?#(?7TX)yg}+$#X!wl#LizXMUsD!D$qzVlMDmSP3Cpsa+&?}b!VTvN<QLO{@8H{P<ng|mn&m6R|5L@o&E-`2PSs?ANG0<mU4!V8k9)W)={{G0T##3l*)T)5yS4j7|*G*3vo7Jp-Rm|PQ)V%8nV@KGn{{lZel&IuB>*P@I6|UVx;U<PK)9X^67WFlVx!t-|@13EqbAJOK;c8$W-y3sw|67VA-f7S$rRWA<s$Z=JJ?UW1BOcMJvOz!}fno;z_uqC-M-FC2#3`mF_TT#y}xtw0SYa_|96b9P__XEsJEvMZu^e?F*!i88%jFL($P2TUy~zM<I)(1Rxv4focPYo=Gex^yi_=%tG<HAm4jt+F$$>C}DDdw`<07JbmWA*TNJ9!X}$%@>*^VK6jwp_O_4o^n&-ms->eYhnCSQ9Yj827K>cG(-8c_PE`bjOWV3dq^pjRbDjqQ8+tZHzRxUz5!OF$ozCx`8a+(y>S2>h6}r&ranX3X1oghc%7<<^HKoZ8gg`p^X~LLmV*JILcGBjPX;Xm|<qYO~5}h=K0&EUZ1>KMSyib4sQ8;QXy%aS@^+yvQ+Iy+%kiVwCagkWs{ye4#l%A4w&+JsGFd)<U&=Eo!6SE?XY##EOE*0;6?uG9~A*3Z4FRA|?k(fym@1&YQdYDfg9(~&6lowHd(h_TZuXeBfw-tNWu{Q6{w*BYj3fI;f(XbG{5=hsXZ__yAI%a%pH^~;PH>FTi&P+Ws*Wxdf4`aD*Lmbq);G>QKj@XAqBI?8PRW4}dOMosD*hkPfk?J0|+$i5nm25AuSDH<j02gN+S!j`G^h%D&7OH$M_MG=kWpho~FCh3Y0eO405tMWWSQ9k5-#?+JQ3FszVfC{7m!BDnNFX0kGf?-%S9Wn-D>I*>i&-h_d;@p^5MKF^D1a}Kyi&n3BIgsX6Do&c5CkylRh0A49gbsUFx$W<O0^LTaV!Ex^>CCtcRg2-+X29#vReUI0}78LZ4wxy7uyVz4hZ7&vxObSO~v^%13@#v{m5U+9D(Y*I1)rb;oj@rsbc*d_aw%3)`nF(6{&fMLe0Nr_|N;9W&SKfzmk@-JvlH%!%)*G0k$IXM@#g2p6+udJnAu3X#>n6j$#BYUB0lcz@zwLVSf-R2_)edx!Snv+MlEBj0`h@)2171=P<Wnn@1e7^7$LscukPB{|8OofqcFdA(~=y^A_y45pn;AUK=O>oVk5`4t-l@E9FsXfwpSj%q!a$nsU5HVBK1v41f0^+4Oz~nMgUcm>-DR6sjnXVA(ZW102e}ap0&4WnSZWfs7w<*2WU+A1tt<y^V$WSa))?BjIv#3P0iYrepQ9hF_#>AHzUH$a>^#mD~8j;(ZxfbZE5tJ%OJ`P;B_@$FlU9-G$BP9Xr5C_5C`Oi61_VD_RMrKF%r_f_tq>jrVh}0UBeojV7w^V_*FUCExaKP1?^%VE%iPl3o5XyEad&=$mTz!wL~490YYM-avEt$HBe_6@;|OD>wz9!;dh_(57U#v=yIc|M?uvFNe<4I!X}#$Kn)lsc(e!UH#FJ<t*inK?-Y{9|(Wb7z4o#(7iAKrYSH1`%?TVXBxWNeAmB{4CKME5im565YBr623}mjkVbw`7;r_&0fFJ<5a#N6bJrW@;hJpU)d5~Bo{i8#APl?2^?%1K+MFzifvOPXZpcQze?xR7`wi3!!zUWRx~H9)9Z*Sr=6tSX)L$`RrqlcXMOWre)4T#Gn=Z~3YBPM$_@@L&z$^jAQ}BmiHZY%;GgHBtCfua<|8CMNQ{f!6ICt|16|u2U0@bZ{8CMkm$iY?E&*kk~z|2Srw7c`9YgV4R9^ct`jJ+SBHx_A%5eXw<vXI4DpnsHFV9i-cjUPap^Vls51>tObL}jBqfLuUwtTO<2`nvD6gKW&XP9=rK`8TVWPn`_$iQa7FKjDwd&9m|sjhcX6*#O4D^BpMHa-TB2@_VPZ<s{GwtELUSr3+EA<SYz@5al4S;>Ueiz>d&mbPkLG>Hr)4?`dD`%qk=SQ?9K5j~Sf+54v}g)%?G}gOag$?O;^EykG6z^6}+Am1o{WiLY*2V4xH8|0et)_g}Tq)6k7<+R)id4M1U$!0PFyr~W|((S*WnmZ<7u7${Q*vH!u+LL-<6_NK5;@w7XGUCB}Zba!MBJ3YDOH|13Hzd74BqyLtm>`a%dAEjk;8AI*T)hx({J8i%ad41GLj>lWcky=tt+NVKIF-n}--Ky}u^?EdKYrQ|7UfC@=x1e9q1X308a)xVGl9TKlUcMG3#53ZV?d!9UwmqJFQ5fp`CA&p`>Dx%j@lWf~YS@~wzg26dtv{zzDpSJo5CrP;-G<(`Jf@`{U>mcY5_gz|EV`tmEMO*v+oZwcE&ZbD#HmpYVEjS|OYmDC$$aINA`zx>1v-E$7P6~rU%*WXdw_MUwp4nng63Hz0~e%}GXMrRXA!WakOS;ANgz8nCCMflGRz`i0AB!M036TXHp|bUOAB>y%m}0XgpV;Xw|&OgAP&<|_ZXWN<rtX6zCf926<IYJRD9WivRH%U>w|K!-wYKmqEf6RI6CBIRhon3TLv?yzcAaO?sp^p3ofClFdU*pkOP@u15?C;@Up$Rm(dXqana)R#^<)duzL70xVgme3iAsbGdH<G9#I}5Kd?iG$>bhwch@br5=w?txDaAZjQ?te2@UD6;hhtPM_(96GxueLk#71uhK!VqOJ<zOGzRVi3o$j}Kn}*^#jQCG4gCc_x?s>odOplI1`wDeP&;l&mZG{4cuSpgMk2wOJo`Cmgnl?*sO)n2kf}_62ufy6h@BfnqX#Mz#7>t95~fgjxIWW0XlzyX46B0pmjr1<Cz7UczyKvE6cXf7&%TuwQbGzd9Nc{fsbyA~O2mv3yCEn+MP=g?oF+Dsj=gPP3sr>pfH5%tW1WGf5fq9MflS!-DWli2eKg}(rS~Cpd?&1$Ojh86NN7aAnhayG8<@n)2!fQTf*L<Ra&rO%f{dX^F-fU(!l+b<Vi-b%AfljAWJCfH2}Ob=B?U=3U|`GD$+F@3I}7D2(9cMco7$0}1=7{Qff)p`dKtPd3i3+Fvjx7r{>=#iFMyVT)@pJJ3cI`Mt`vkkSI-P1Q@ub?QWnWkh?)EjA&=hymRxke75S6#VDecNzLJ^XP`U?<6Czf9KoTHWqb(H=rQK`w{Miw)&1^i6{C+&kT!igi+&1JV7BO1_5<8uQUOlHhuj_cTYpOYX&a-_rI(LL=c3<-{y_q>UpkO&wRyW1qI6b)cJK5D(tboY(jbF?4Z|M*hSyj)2&>$sNNZ|4nuH$p?TXM4!B|8QWaf*mGBo~V>2W`z}OFI{{YI3zRxbx5gI;fqz3iZ$$Jigoq$eIehjg8T#OK>-8@WnAM-gQlsQ!1yH-wD7MQCNX|=DciLF$ey3&9!H{`FVE+>YkWU0BEaWcNH<O2_%&!N@Ewl#dN#+rd<L1QH2LI{&-wqr2c%t|2}U<9!E)m1-=Th;{LnnX}Ckei_s<PL+&r19fc}ne}IM~miu&Oz+$X90v55f8Vf>vYg;Ip!vRSgIKQ6VtNAssQFppJEr3|xwaBEX>bvjHM5}HUfQk|Igj!7}pau^c;32)WHfIc7(KJNlOABrJr#U>-28Jbm+MQrdfL!${JG6L0o=3J5hb4`~C{_WdIycsi?waBOMR%zC8t0?=g4g+0KZ8b^wXPQKgpgUm_%0?Ar7yDg?JQu;cv6yA=5QAbylOhZ3KamipaI}-Fm8^I=I+QF2%xb5)N4h&G`G3vhe?<Fkq<n*9ix|>y>&RXhLhZ+5+?W`gja~Qry*0sQHDVQ<ZQGvG^JnUhirFuYDl*hi}pUU-U4eP|8I)8GJ<%+txpBm=CNrsKG~l?7lC~Y;z^NW`7Mw{j50h|826kr>xqn(1OOLTnTMFN2Xs_<fGl<GL{%6xd-C(UN#QG_RD+!7?Gt{x4D_J6Rhdx%MAbS6R(Gd4<gKkKaS2eBFDV~%)XVPGmfmh8pN*}`f21ZRCL4Vyg2onN_BEsCYF6-{mylSZyp)v;$@@wEJwHI_A0hJ0tJ<%bS`wL~at3cH5w6QSR?{DFrq5pT@>r8SNhI7VnZLJtXBqV;`?Q$p0yd=3I?JDOqD+fj?6}9zgBN1SSdPSTIF!J(U@s5rNhFO#bq+kAKP?iRn;1~<M_pnWx?v6D-=;7zHj)$o(|18hoUy{9z5Wj&Fiha~Q~%&>81$<Aw9~yu+#(?jJZmSi2-ITo3m*ueAMaKGuUEaWa@`m&03@1VU~6T=8-mHiWz%6F`tEXl>v%mAt01%u*|I8v&Y!V-m;A=qiP4j}Y(|&Ml?A!LPYZ?Z3*r(4D@;nhtJykr^c~U3!L`US31kO-779|RQwow&IkaW5j$=2idFFv?DHzbFF330T{^tw3EDmrz<XK4olpU@>cwJ)U%9)r4Dp3%po14XoYAE3)5_FD0D_128lIbdEqO{O6+t3oumi5gUevr^7<lIa~fcXXu$jF@mx;PACS=?qy+aMEbeIpDS7VYwk?rF+uwJnsHlC+Rdqeu{-pz9wIJiv_voIL>cp<X2L(xeU87rEg7YeL5SRxM2-auo_pWcQ{N8_g1pqKIrFY^F3u08jv90Bho$_*Pl_ws-5P>;1*axX8T!dwF%fQT0c?<3&yF{jPm(TcY(P`?7Oe&ttjQ>GCe?T-?Z;pBCQgUd*|wxYniV-mO0m1)76U#z0*pT&Sg9VfaWXbU;PP$f&%c!&B<CzO701_j{BY_p%XD_YPY-Z_N13-|kB_Z+Y>;^{=k}rktCrxtewDwwZb`bN6+9ouUOjoxsALi-*9X(+x;iHZYP8jY)*W1pqU$nJO?Smy}9IbxI@)UQLem4isIcvzch~<|1F4tz8IVlL=`$oQ4!8f(d0bozjRWcrUu+5-Abmku)66^3^@W&=hjL;wVA}8>ARX07oN0fmo<aROLZ=J|v3~#wbj6sDn(HL)`MZ_lA2Q#dX@rtBnivX|u~d(_~glRW-}zr|t*DY-?tW_M_bgl)r_?hr77&J_QX73PVy-861fUf|aPE<XTEnDhvn0A%p=@5F<HCA%rx?2ZC@o3S%6ELJAVZh#^HpL_`9SAPSPCAcYS56N0o5_NtG(5D0mDtZuBz@2^x}NvZB;-Axu3zEmjOJ*iWqofFGPGSrg;?TF#V^3T_&jM$~aW*daou+RBM&^g>lHMu+XV7QDTzymer{1tGpCL2hkhI<f%W}Yf9ITMTq7}n0A_6c;@?3cSc2fax^QO&aq!)b$?Zy5SU$a8X?z55)QXYNGM#i<R^W$idZWA%{VuS7<^MxCt0zRbQ!&lF`8{GD~FpcTi?)%%&I;)CR<z|AR9Ir((gDIY0QK2WRj`BV2$5GeQmB%*QwOH?hNfsx0@5*|F=*d8CJqs^418qPY&W{W<9ydZut+U5i~!YTRq`io}bwuG#bnT>?$oF+}DW|SI=qLnZRX`Trvu%K+vQ3}EPycZETxj`s=LNNYid)@CWMQ6pmac0s)u%@v`V6^gxjxV$OVGjO!q(G8AB)6<{?<mUhxCOpjT4Kn`yzAL=!-v9q;1xH7-=ZLsNdHuLs@<`oM^GZ34`4zj+y7yonkqIH;HH<*S(`{6xHL$IWJIh+H?ahj)=_(mU5n$L$BS$_>}9lBGP;$8CRuuq@nsz_pQUz(s;KUd7`ZJ=D7UD%*V7oC(Sgo_>J*swmQ%RTq%0Np+zEop=BEZ&m)5n@#W>nPFC77-pA(b@3(}LNq2d2UtfCP<<BL587irK6l7gig6O}e}wxe)WHr#r3lyF>%U}T*H2Yz?R&P(T@Y1@|079rta5+9$#bfZ}#Y-?U-XBdzg^Q=WPbTUOJ=90s@mIahly|9`(2pixB+p#a{k0xCU#fn~`ek~U)`mJwas+_`Ib*I9GSVwgIrcn1>EI?Ed=UbVW-Y4{s{Sh<V^Nwve^7}dBfkA)lu=-}u!!m&^!=Bt&hNY9ETq4eHXi*qyh_1k+LJhwhaW6d((dK1Z!L)HKjFPslZ5FdUC){c{&_YGgk0^XCKr;DX0rdLMHT(yFgV4D##4`uQ<=yCR+#N%Cmuo1H+UF5KEd8^|p(xins+Mohlv}HVUZ7H&`3%~AZ@iNs8h46iya*eQH`);?$c6E-%Yw03wC8*tm@M5;)U`j_1G`&AEEWglk;j#nV0O$h0SX6OC05N>!y_x|lc0?@+K9m#6RC7)UQ>ztrimjGO7wCo(>|1<kSGph6dWSaxi+PH$dG7d2O`K;bH>*&=Noa3#3bMT7<^vI$EGK|LO&pPQU5>!`+Y}d&eQeh#jPJMF{J|mmQsDh2&89c@ghPw6X@!9DPR~$ek(EVIumieMJNHHumz_8&|wGdWsXJ}D*HOBCTK>0F5F1Z7|`NSae(}5???+~G&PhHu=gklb(`<|9`L%ryWfw9$WkZsCyw(bolk?Lu*d;}*FI1UKdOGL#ytkA$iRjCQS7<F!mfaYH-@q-I^W-CK$-<CF@v<PG|x_r{Nl(}9fY0`h;l1&ne|_<W)oc9ME1%P^o((~L>ZJTy`!)|*S9vMdLrUvwtzPx@d7Fi{mjlogNxVCMG;$43H<JYXuClaE&&#ZB#;7tO`F_JdgCd9`>?V9y{)alXM>Jy&uxK~xm7h^MK;2g1rvRU%`#^>asnF@R|SpHq~x;rn#$c@z+6<VM>mO*ljHA7&RWMXm|Aa81y(2;E}qQP7^Ps=;Jn$e{e~7!KL7jC%E~{rn>+YHPY<6QjVZ9!2j3CFya<LIfIxbj)ME!o$V|A}Alt#2FI&XT$$l<^9Z!B~cE;`rhCY&lc?(^gSdN<+3GG5g<Lnxr)Hvv;5ERrABw%FLX;$eRD}DiRLtTClAHfo;Qh22*$d9vl)S(xq<<+fq(YWhs2T_@J4=h9D`OR>5U^YtY;~@WvKP&!OD8I0o4y;84i|1BalrARtOeJF5oHffFM83J0a9H@%WfNs>g|7(8><?d2*gCe9PyvbyM(5diYE#I=3_y(aT5PobMA)2V9Jl_!a+n4Jfz{q9bAx%59`}H?_c50mL9`n3x!jAS6?B1+KPs+ss}`beEZ}KzvkK&P00yXjDB!T_0pb8hrF1`!W*F|2`(|x^PbU3|_;qbbBtlw9w{$y<F$QY{9CiSA0B-=^hl?@?!@leCJZ8@49M3r)?vX`LMuH#8aXuX1x5=ov&RRnQoj(k_t}Mw&8qu+=GNYmB8+VO+{+gscB6JN2&=Acf0KmSq(HbPV96*<luqtZGn<i%j3Xr4TcER_;CA^e0a!iDQc*q`d-kEPGMkvCr6Br#^{WFVXu|R35Sl;6|QIVjepI0Rh@4sw<qvW0Oc(zVQgD|2eCL=c)W|I^dMw6V>P-fG<?VHQ<I7RMA{?dCeoZ@*Fcx2Iu4w0=LpaZn`-r2zeb|hX&^KeVd{dsfCD3k@SkdO1Y54XjL`MB)!Jo`Q`5AZ)>J6RR=_$>jy97K9w0N1azdWydxI<6kV%bhAas~XW<{a)&Qa$KY6PU_a_sX?uN)}II!n0gwmCaSW2Z4_&*{t(Is-9W+QGCPFMF${*-VHXzxC8(Lme);7W9Ta`Nwq_MsaSW64l`$KSEXtNOHBJ-pI8}a8cS?IFt|G-0jv05N)&x#4*2tQEbaTg?YS(pBwf_3G))9@j@@h4tb(H`hJgJVu()>o&=9DKDmUOshV>|65wpOaCyqqe;b4G^NvwD>u?Av!mt)-~BFGX#&>U6D3*$;&&s6#7zHc6pIYZEaL93&ISgA#ctnnPe_(Fa3u;*n$&6N5UCMI>twaYRIfL;?{}kR(Zl1NhjKsQrhafU#pH()RWP#WKOsMd<J%IFt-o_q~4cyQUF=dFmJR5A5_DBkgdy7km^R>R>ED6Iy~ifU?6*>Z}gaBl)Q?8(8F9=txn<ha(o|`z`%BMSjA#A38Tf+0cj_wnq=&&Kv;7`)?!GBH}T~Eqwmt>gX0Hs{}U&D}-5Us6ZTJA&Yi2qdF7%(dNN2tSx$Nj1A^wDa?^r;B_2nD|nU##}PKo*h;LOA01uDe8}2bGXg_PE@o#UoxXy1%Q5Ey5f_lOe@+B57-H#R>Sro`li2b@rjr0WZ6>n4<8uD6Y3goox|XzRKn{qEUh{!sQ1vdO`Yi4qV1aymzFoMIfcdfwSAWIH1Q10#@jM{6`oCzuaRU*8JTf;hM*dQ?JS-4E6;4#3eLlSPc=*I+wL`cG(X_h(jip@!Ci?yadKO5hH1e;k$f+F6NOtpw=^wql+T9D~&=qK7ToEnXkAZ(5U><C94U{lM<I4t8Lfb$V{RW!ksCpopKbh_40|vUfoi9*t8e{8?hSGQX!OiF=QZa+6?lb{fm@#g)_$Bc%Xi&H)5+0|#pYkPRKwV>~M!~2me1&g4mT-jO?mW3@W-ItaYv=x{Sd0WeA<LB!&&_X=(`GzX<%<tee$*VfAB2zXkz=#`gsg+ki&sHx>~O>>yi-H<loyYGt^5(=V$%GPK_0<3co6}*l?Es>k7jkdJvK$2iD<_};f}G;x%Mc989$yY&Ot_57HV^8id2dB#vlNxfR^Tu$>F(m_}V0c1r0XU?8>M0l^($3(CEyuBAZVO$Ovr^Ut#!jg`6=$<*2mSEDcQbHCMIC7)+I9zhJ<98>zfOwoc%7B7j<7Jo`x#ItG#x6cqU`(*~@8|3x(GwrMMTQQ3%Z6R^pW;;$H?zi~fAO*GsMf-%;xv)?Bk6!=$KgNjgj;YIv(zy)V#3!)6mq!IZ@S_ODCkils;ejBAHWRp21X}7~z6Kp(ixRP=O2tRX5o2&YsBOIJ5Q!44achbKvS89orrqS6AGHjyJqH%fw{?|?#%R)h;Womr32ZpyfQ!{62TUb;?r*<uz$0&##qN4l|xpm+je_P6&VD4aa_Zaz13J2?8JfnP(9L%CtOtXbrNKzvfijkv1W!Fxkq5q`{=`hknRE1_!OoC98)50l7QH+*?%+6KboPba(Y1B>Xgl=Z5xe0tC>UGYdXLEM;bo3?Er6rv}(WgS#DYi{YQgM&&7OHF#+6qfJL2G%7NE(C3Gen6t=%k3sLwQ5B>Fc!{T0B@89dpC3V$MQq1)C<0gCDo(kq@Ys`KtyCQ-CfSCTcXrBsV2lzJyOE7T+CXS5k&tvDZ#6{&TVIj?Ex0(5GAmVi$F1{CNbU0yhItWl+A<639XoAkZq|iluWA7Q4ZAY~ZJ>`;F{}y@j8~LhvN~BPjNB%}&SO4Uz&k-6uR%kGQt^r!t3!$_*5{&MAYk=l;negs=;Gx(U_1$W}~eHSxEkPbO9JO@_!Ob{4MU`OLA|qbAYU{=Mie{(ATQ^<A`G2Xp*lbt_*zlt;{;>2z?b(L-ix%_s~R(z3KMy`K72Ib1ncF8*35ETwp1#6I6^gb1B`18Z!`_n!Y6zWK01QC?9tYL(QfNht~X#W5WnLm3WsVoD4Cg%DFCwi3fajX&K%p-w8Zo501-Uh1u>5=?SmY44oOG`5~UBgkOtajMyVKK$t)NReu&KuQd4@s5~%<aWXd)A>(nJ3WA^?V3F2Ad#I7tPFIq{UfqH!QP2oQer1Pk>|mkLRaL<PX-m{qcE!Ly~K}?dS7>kVVNmA?smL;c6ndq)-ALk&~@;KE*2qU%E(mgAme2C;XMW)Om4(YGj&&P<08xhVzgxN=_}#@t8##59v51oss-Y2_&q!)M%t&pL7gzO4mU8Ak~xfUJLkknWKJ5JlK~D4g^)toE6UVBk-IQ9x!1&%q^0LXlEwX}Wh?|g@5<#LAsqKlzSvx2Fan{iKMrpVC*ib$N@I@F&mZ-qY0u3DxQ2zWp`Pn+Wgpb|K$5#)?yo!Vhsq>8iE}lTJx442PRV3C6azuW;^L8<rgzT0+V|y#(1L-H@=FRzTSaJbDz>jPJpmI6Sm33Uptr|Fd}n`k^gq>b>`6>XPO6??4R5Q)%JPai0c-*fj{JAI(-6ssWA=D-7qsFeK}&28gSGH;C_cs9J~RZapp~leLBXpE->5|bm#s=~NC2);2Ae<cO3oKkpr@1Nx|OB)YY}=#i_MMDYH>VNtn7V2KP1{C@`ePA2Uhjk+*$;`zRZ33l4d@?Vc<t#v_$6tF&(Jjs38L>XYv^zVuDnw3KcS&Mu6!DV+|njHF6m2L{}Mm8#_C$iV{M^o5-|@oS%8}M=KFXxRZre6#+HpFNE|->qD6e&4z`kU%BU#uu&=*sXO=0*S=m5+h1TW2lEMLH`pd!U*i)VBq#+UxI%h;!-(VK1<uFB3ufsH1ZW*nNA_YiX5qhluE{!&$Z*%EG<7i484*+*`-ws3tU6Xs+#(*YD$vw`&L|h73$tZn4e_)b+IwVvK%R}tMDU_d)Qp~L+JTDu_LQ1C$}SOcBGyXaRJ7{CY4VsQKI_RvfkGouGbP#Pd#<~ME@<7pSKY=xEBg#(1hidSb>+P_$mSTCWTxRG-sf##^yMc9H+>H}za!>jMmA($emv1^(_Mtq|JVqOsFF9s!4v6xl=nQ%jIYi+hDA<PCaeqyCmi%~_g-@{;6+Fm=eBaIILHvNsAmqY32a(DImX?UFE`K7WNf$)sb3DEHy#w+=ekWUUSie~-*MD_es)-1$Rb+N`dmb9I8NOCB~S#d7_)znnMeH(fiw=`uD2)_)({0B76;z#+F{6m?#}(rdKn>VF4mO(tP9XJ(Hr4w*@xq^{8+?xt81Fmoa6|*j^P##;NHok2ipJ-96!sT>H5fy11cXX44$sOAjPh>AT1nZE5ZQhEjVi54>bd1c(d{2Q&JJ#XZn@~j6!VeUqDUh0Yq%Atj|^H&%wCRy+iaT(npSS9(vz^nhT;*QVjfhr&ic)`S~*gk0K4_2RYT9JC+SAthHp}c`lD~OGgb+r6}4=9;4nHhsjA$FCV5wilK_drg2yfVksNj(zl{0GJWUWM#%Ny3;Es7Yh4NECJY@a?2_hHTY<^bwm@jN+$dvWz#)1qQ*EWwfr{e1%BV&UKjBSESah+4PAbZ~C@Gv<8Kz3csG{8RN{Dd^;4G#EnOYe{PXH8)s(wE!j;c4T4S?ww#{K#fr7I6P#&SbE--&7D<%Rp#7qp3P(5Jt3d007s93=5X>iy?e^4MrCfVAT7!kbjFE}w>Zz@4$X9#sb&C2+;WW465#|1VUQmG+KO=0I)8d=PFinUm;WBW({mWxO-2xy$L@+l7zn+wXuxB0%E9vNS`Ti8+jL+7Z}39%ON=Gi#Kl>VYV8pfqjdsh<i=gKiUDQ9iB4xZzf~OV`w99shZKI`g0Dizxq;NJ+OJd>IW%WFGc|Y5u9g4fFIw<F$DkhQ;Hy`a$se7FlwIlce4C?;R^EO|ewXT0PC7)zG*0w0MXK;8l*gCQF(hTl&sX>mgn=!XzM#n%$6?w~iRyk0O;z9It^}jYA@5=uIBl?R6XFs9X?y@{%d;H5Vs5lsh>w{OJ%I9!@yFoFhrAMEC3PQ8jK>i=apcTcO~gmx6E1TLN2`c6?R=Q&joSOt7w(4p>U*3=<Yr33`;33<cyR(tEJ#;t(&dn*P{;mg|2uz2|<HlcNS)#c|6-({cn@`tO$S>7>)Cs*Q@Lx8Gmw=TTUd^)cz5+pVKi8m4ZdERjguj4=D+l@jkp?id}?gRvd6mQSL(8K9Qod75V#VZKV`B+JY&NQm7A5!gkJ2uih~(jmy~x+g2J%Zp%F{k{^6cX(}Y@|RXda5ZBg12qh)tJ=`3=ZoGe0+W`h3SJY~#{5M+9ZS7NL{~BFftucJRKE<{W=%2gb&l&1W3>1c!iMblGGFkxv;;7BM44Q@$HPdhkbb1lbyZHt$kA6k+WH5b=5Cl<b&WQV^e3h62HDCF142|RLC1iBh?2uE@VBNIk3eb4o<sm7%VhVeGLdR*oH0ocs|FzFl@BMF)USn|5`>4@2Ga8o9Qj&Nbh+!`o5VS?4;UfAu<Znpmw-B*=~L<wDs^ocBFTa315WT@sUt{IH)24BacS&n!BYb8R35iCGR)Eey0(ZOF3^f{asx$t4s<<4Xs<(Vm|@a6GfdMqpDuhA*_4!&<km|hA#3P4;0iAWFP<O;0>uHS0bW^^3<ED*Jc-)W$0Gy0w3(W`bMb<qFMD-|{@(9n7;G0^T^lvElI-6xu9K4;V#wxGoVc*_LVd)<#8#^4R(kSAB-+I1YW2}p9T^xrI5=RVB6IdzQPs`|WQz`qT{1`{NRE<{LW8zTrACENs-<C@>}K`w$Y>rJ6&06p4V-Jzy4F~dAL_QckxcrMxWW~o1C^9KVwwpQ4ULlo?LKa!rrMmVuthpKSKok`T*6o$9zdW>NGwyw$g055Oh`l#awC$sX5*46s6;_1=QtIEimL4ZoHfxR&?h|$A#IH}uQ2nnY4ARk{wn9jWprf>p~zXF5YaRzGr~Ys0O=rbQu@W%7KDVfCWVANAuR-CAw57L^3k+ik+N_;EYUeMtz9rUQUrp5nq?6HK~Xp>avI9ET0jcbD2@Y)zyJdkkVHi!(XQegER)t;C=paf5h;RD6{?|hbR>{)cTo-6B``q(blIQ?(6CFjQBLk;ttR5ut)>qT?g1ttgaZ&BtaKI%0{x&)V}Q1ToLlL?x#@SJj=>x=F=?0vAvGx?BOo9|K!ju}C_$3Sy#7?t1Wg6;bTlVtX%z4mOHE|2nurvNC704DK!8*<9}QGpf^q_X(!~_lJ+5x|_3Bi^WEw+tr-6w;In81Oj|ZGypwT%}1Q_g=DTH|aL=YaQJeul@?5WvHd9|u@#5$S6-$dqYg!y56{qdPIO;pTw#h%Ks8!rzXmaUZvQJsn|9_&vgh`Y%(I&EFgR+H{(ofe^Kw-M!>O9+Ha>NcaMljuws`jXbAgwTa^-?}A*2k*$8jjG*D8ypyvQqauB*3Z?Qtj<=G6XQLqQl{8<Vxy{`{yyrn-POG?y({C@wg5AIkM2fSR;cRw@sl+b{<)Lz?<p9tmcp&oWyRL6@H6T2{~xopZZ#gEk#zQxELBQAUHRR-R%LGbGbf<DlmstW=wp;waou0tVVuLEnG9pGUCx1v=f4%i-XoKC9hfEVvZcKVpB0xqt5I?qB={8IphH*VQ=3LVQ%tG5jum>eR4!MP94=jzn{AO)l&sQJ<%XNs6-T`fIVl<U-J)#7izUYvFIZ$^tPT+~t@dkbRFGzRR*}=3bhJA;42%v4By_9*O0MHlYe^x2d^qYjj!Gb*f!s$+kT}>n)tZymlG@di)@WFcB;zs=9Ofz&4;mL%*82OpP+iYO(uImMDVyn=Kb?6hT-KOaVQ5I0$@Z7)D(bVGxWwF_Rma0R!Qh|{3>9tI{00UFyq<M4My>=5Izd+|dp2MqK6Eq2kDXN2w~7u`o8dom`(`qR$i0$je=4u{XJ;=rb7qQ_NXdEpC2p<wy4`1O-+ll0%vNOVy7E(B@tYH`{Ey@0^lgee+vSc)9Ti6SXZe=6@bY8(GS4QteP1NGK=!Ql8Mim=a<(gRxmPCc^^Ci$`Dbb*QzsBrOlQgvx<IVeqtG#xDdu!>Acojg0td(K<)x=HVBpZ~yPBmoDz7fhsChN4sab7=`LD&C>B6NTjKsx~`ZAxFo9TOZD^q;7$#%8V-5s@?EmZDTrp#GtCcAi)5uYtS@=DumebJZqIWsjo^VU^%Koe~9@$k^zerL*5x3Ap9U6q`?3l<KfyPnpSh>Ht-eS7K1pQyGe(8x3yK*q`)S)l+K_v2_57uIXn`$ZX7D#mnW6=|n(wt<i*afLj-VBzQg5dwlqMzu><u3n&iCgMLPVirx~F2%(~#Y>e3O}g-zYEh*s$a57q7(A5KXOr=c9+5Dy-I?n0_Qgdv+hnVV$rdj6@nTx&-tz9e<W#nrjBBNCFKVABWbE;s88&}fVQBD%kq0&gXa+2^!1aTL!!h7qBU`Pf`G`2OOd3W3LZMkFXVN66K>+~rbUAZl520i^i)YXI5DoQ^u=Ik3MI$+8uZ@mG2E_TWbe@BW7coW-l8oy86jT81CguZmK9D0Sdq`XneHE;NkyMaKptP0?2u)5=Y_{f9FqsHPA;M`Fx&TSwL`Z_7NI=n=laChBAfiD52P75;kO!J5p_Dr3L*n^#MGxjlJxmit3CaZ}7>u?;hKs=@#OpR`uc}owNQ5HdA|fIwbw`NqMVcrn5hc<fl)e`*wO|20Iw#36VlkpuHi%o9?N(EO<_2kBCG+vXduto5ZJ=&CjKoEiu@3{O{aHOwdK~9zAsr9WJ<zJ0=%@s<9v38w14WihjtQr6KyXKC4W&^qngso&h$AF1YP10Kq+N|fL!)8VJ%Vx|%C^jN$pt7;G>XEZut=c7!L#8Y=@UKYSSHx6CVno2(&d_<mmlfL$a$C*oz<Lx5aj^iNF3NU4rm(+c?%F?#-(z1CZ{xM<YY1#4e8mrnwzbn4JZRa5*^J_aT^;PAsQJH7SXkWC@pbZqNHnZs+QCu;K)r~whFDT2opOKS5jo1&kNec)Eo2p{rpv5?XE6gn)!?G{%rsJUFl-Frl;)WV@w%VG$Tj_bEa&m)l8J5s1%l}UfTdV<3Io$9Fj={5`jb_h(SK*19T!wlFE(5!~iWCRk1V!4K;=!Kww}11|ncU03q;1zOXKI@flXw8PE$nOT27?@<7=BZy`uBgqQ2-!3Qy@9N1JDe~7wVgc9h<gDx?Np);zgE}DIX<LSX2B<Yz6(fo#!h&7rxA>rS~Xkrizfr=)=3{E@Ige5?NVe(P?{s9+H>r1eK>mg4KH+MCiN0hp94q=l{u@+eCFB9TUsj3Sd%Y7cQ5OaWi;IM#;o>rQF7GFvQDzNm1Dvfi?OnQpFObS-HLJk!mqHFGD3WHA2=WUNx;`I>l9yW9_&=T2^_`I)hO@z6@OP9WgeZ)VR7{W%Ato!-)O2pp+$ZSjD%fYq^gHjc9iWMAYl4)BNfz7XJB6($%{cj>=Oy1buc5^Wd>TtXPZNXVhS-V#znbQg;j+G>142>NkuA??sk>n7>he2iQgt!S5@_L~ma>8GFe8+Uc=w&SOwasBvdO5-H+jd{fB&-BXstBA^X5av|@3PY<BpK}Al@&pk)iP)R@>s9GXlJ&<YIM?REm|f+*7q71%fzg%)@qF?P<7<J*|r=>tJ5~oujVb-f2_QA<`|It#x)vOcM1%<x9Fav&CvV_uOj_=-)gs;YGu`9GDBFTs~hIZ$EZbVj`|kg&IYAIQBY(81nY^s3`Oo^V*l!tj6JPjlIAssG}ursyv1`m-EpiGTF5RWOb>R0a}SOM++ZmSLT6v>Ze(c)1fd|J4c)+*6C&=|@5>ibe#u;D%D0RzpC~!Fh054iE6iMxEn~NvK8)8rrdu#gCs;&*zQ#ax#>6Y?;tNiUMS?{^av>q`oIgL&A@p8o>#t9BfvjGkWKCH?w!p31KnXv5aqYS=45`yv`ufr^F{^z}!_9^wF@vjZ05f%ML%-vuXkh?XD^zxRk{pd2kBZmuAwa{E6yqEPxwJ$Mrss2ItlMpLT<pK_hN!CNdwy3GiYcD2#jH6vrxM9O*R)(f&W<ugKoHnjxS^Z{zVGIBxXNbKCH`0WB-^YFnnY?>ekT4hl@aCm+KK)MkR<5+oMH)6N_j$Tyo6f3l%sFqof}dEPMM->A7Es><Y}wuV+~?hk;3};aEj!XXCC*pljjk2GGqV)Pq^c@ylZBTV}xn6FaZ|f&I-ba0TpZPeq=djU73JSf78ub*$N}pqh`J076@Q{;x-t+z~CU0)BD3$f@D+?XVraBrpYLJ-;~xQ?G}H6MbIdPNv&T8|NZ;T0%i@+L00Do$HMpFV|57-RTDj&KJ?9GSTH}}-m-&Ccc5S>QZ1ag@UplCVCIUvu)FuN6_-LTd@nzUIN;%u=7|~y)1r5kKGoHEVaY)6<LCpv3*}*bGzmuop8)B7D1{{9$n)A~1;cL=ZI!iaLVSLB$`TdrP?#8ehIRlX+N;96!KNjrEOoRvOIr>4J3U)~4?Xsm>3%&#l3KCEga04m7TRT8;p*F!C`4dRwjKKzA^wD|Cbuqn`KsD0pL<^lp<;2R$`j&9X}mO~7^k{uD$l2!^wHt-E3SBlOhB5oojY3n%S^<F@n#W(Pys{zrA~U1MAmpymJ!zx;8^?rNX%l@j5mE|btAFt8fY*w4>dVx5g(3rLs^abn+X%b6H!@M`Ek0Mmu3qQnQ41E&Sx>hM0_b!CnN{1hLI<t`hp36jQ-9uf+#u#R*545mj_u;e<&$P_d%4>6PQxOrT0Au()l-L;VW>dAQj&e4`-Uvj9f4jHK9Df`YfrD&VA!WWIR|#E-q2705PX&<X0UXHb%)zRfl(?=vBOYIux&xQU~CflS#rVDUfik@(D0|>>ySMytGo1amDW5n?wIt@Gvm4OS<C%blcsm+cr_H*vW0d?EwRx@_;)U#nA^<JjWg+Nsat8LJd6tB(Ydh#KY{n;$Xw>96Dy31VL@O9~)wC7ofD$ecZ@OMQd^q)&Sz}L9K0xdbvy*xOB@H($1Cl93(&_m?SZOQ1K{$ZZ_O+s@b%ExzfjMr028e3{i~V%jJqv%>`290JCrKpYrYVmJiWU31Sy5mU$(BZqX4o|KYYud!uofx!BSpt=6pen((LQdN$mw&vG&$T}Bcf4Hxd@xWPk<l8#2J%&8B>qDx@!R`>3gADdp<d?Ah*<}f5j)~O-Twbt0DWk*o)%nx3~o-q3QO?*c$K$G*oG?5ArcOxfeR{-|Y(jCb-*G+&QbnJ8vvPBR%gpuI|R>OcP(+(p>!}UnE#ZV+3uWc4@V1z3*6CqWIG95JqiQYU2RQ_?HO944z0+`^jaI9)?41m}fOEXy88fO)i<qet1Bsy_&pb%v4m5H<6Ba*>yNAY2C?~^kb9Hb4ow>OTZd)|TO@TM{0B<f;sI}V#U`WPxIAG~E0QSLGmpilDgiHuwz6aom9tw<&bZ!x|ijay383DV&nJ;^r?*(6GYLZbephDa^A=mbO8Bj6LObzKny$6=jZ6)_=+g*@9H5dvjD8)SNQ*)|4cN3^6D<7?L9X1UV4q*yVOlfp0uQ_l<%heyO*klb*6$=6TUS2#RHDx*u3kFQM1$H{ZFXpAt(Gflq9HjB!ekud)~mgOP@?pza-nJ5CH0Ngui$zMhOR5VZ_amoAmh?~ivABib*Ff|9i;gTN2=8=%mU$*(vhuBlv5j}q}bA^an<mg!l0|QEZNAV9A^20lBF`^*3-1}u_kbdr$5h6~kJk|mPow-FK*&|(R=Q&gk3Rw}YSu^UF=Kks>yMHN<Q48_NaR>677(Q|BvUBZz_)kM^M&&|kA~MK;A0cGGcokUq!0O-|2(v6-ZRK^TO(ZdP6JR+QlS68%tr)F&cJ%{-i6)wI$nt=A;Ai8HBOvVzk(=Jv;zH`!T;kvGio*iGD}%NHmss;x3ZYz%Zh`s18`%-XXjiRh?5^aenk#Ua40%n_sEKKrparW!uO&6Hxxhbm^BnAVHa(umXty-}l&=lvPNu6sr>Sk=G@}VeyCiENN;>%bDz!m%)6-l0g752@A(j&+n({PpjNDmG*0h)<F+;n)>CgPZ5uTeo{7olVhk|}nYK#9VK6lOOe?N;qcs}_}rj>!woyTLLD-p@fz#=dqb>xRz^|YEH#zL=50jusp$Mqw!aIk+C%)Qbz^;;QX#PTE{3FZ-kAfjjssC)8J)9ws_$J>XChXA5K_jece)z{ci=0FaCEX8b5VjjiyVu@R~)D%IF5h4HMBd?0o56>g#>E7_H{XpSr0O+5zf#LuNo(4eLRsk0Z_Jh0<sH;OBm`91_Kd{}K3)q}AX;7{S{(|5bVH^Dgum*Zj4cEpyg7uO3+mywmKzr+IGihdF7U;W{WE#zNSkeG!4_<V*T%9{6JC#YRRd6=SC64pzX*02)EU14K=r;)nt__4A##Vh!MLW;deO<uA9MBh9yqUIH9V4&;ZkNdEuXN@<dsNM*G&B<hZrPR7aRJcUKEkHYCp_yJcnJd?;~X6F0c^OXF8`X2@X#@gc$eGOBZgKQx_H<`<DZ`Vv+&jM9I8N4pZ}^wyxF-Sd`28)^X`TB@~gMH4ahPn-nkm4$|MFmtEzv9P-n@|8V!y~AHTI%H;=%=6uZFAJIpoXg^gpWCMC-6eAP%xocY!mPx<&XCz<{m<632ItZ#to3%EiUuBPY?$&fy9!tPcKfa*;*P6<kOt`EqEILeIW@=Qr(jE%xLKsrMq3J=?4na$TvXf~ZRRSOli)=T8c^-xGj2l*-E0(P@$USzH=bg<lSE_iwh*44!>q)jIRlPQaCuX*4}p5Ld%$%6!H=L7l4CoR{y>IckAyPzT-kWf2RQz|_slicX=+WF+XabKwb{JAe(c=C%POXJ9Ox`cmqz+;Cur#YFJ)$PJf6wT?<3{nE2C`v%7)7pc9awV$b9r{bMgfIl_XZp$ieBs$8Nl(mFJ0+#Td<HgL$V3Cxk*Ge+g*%m-tzSW${d2NNW~Y25R*2#%FY9qV(lCFj-R<}q1+Kw{ujp-#<RJV2cCNu?-c5LW^O-7f>B6{T7vZe0QtKBm6F$`=ra4(H2(i+fs27y}hYd%<@AsZm7WVC~SYd+`MR6z6G*eh^S|a5*V>tzyBTlbw6xO3ddCGBqw4wrkd;UN_kH8<)IHXF8tb5tCjWkC|py?SLVn<ol+~2BB%4l{6n}_IoDR8ZLC@KQ=b`mb_2SAKnIGz@zX0Z~Q$7d(2nSVu}pil}l_4OyxuglJVy%3%y@x6v%#`vw+@cfx{8+iFRY*di%^Q{wf5f$RlzXG<9V(V9P7Dj&>EWa6%rPGI5;rEQ+333Iu{;~S4CJ#@F(SD(|fYUhB#WJ_mXQ>heRA=L~7#h;nVToFph^YnNM<8jdgmH>^&Q|qBVgC<rzY?kMh^m<~;QB?5vfluOwRD_bncC{g`091S#(F7llT1SgA|?7S(r?ubrvE*<V#S3lB5T@Dshhu36?8MWjsa9pYdvEEs8)~w3=(X_>!0Zu`bv9SnHpbiMHJc<(GuH}LZZ%P3;p^{-DhBd+H<qvq^NXCvaedgAM9l3JGF|~ZQ(pKCIg(5<h;C(k9I0UpC7g8zD$P8T&m+;^AkO!E5dfdFa|N8)S9Wz;VyOOch`Ba{E3HR`Rt~eju7CQ%6({SOcz?CN~wU5<1;6+Nk1M>MUSw87mb}7%2?=pMO$P(9~^hNK9@`q$M?i`jtcS5&ZxqO6tJz5jrtA(Km6(^C_<PSL%4NXaH0Y*`U_bAZ(T{9iCGbOT@=<y&Wd$I!pZp)ly%Rd5^$yP*5|CQqwF%Sc`1O&0|iWz@`7~&Ti80ee{Z4?T@=<Sq|N~4nKPD<7&=~(h5W%d4te!^iv8%lx4BT8A-0CV8mkbRnfPpzg@LYJt<+Q6GhhJ6Hmw2=*{AUsbcvX$hy|(&0oF#?v!P};BtipL%6)j}Ktn8$_r7ggsG6TolOggFHdl2L0SO`QA|3O^9P?<>gk_ba?kXzhR>mV`Iq%+$=_To)J0SKT9~|<is-M?4E0$FQY>csq)X;^ZEoVlmg}5o32B>QS(LvcWuMI7OUlg{M0nN^?VZ(8-47m;>RTqtj!UBfb-e6FRC{t=B0$r3z|CObRa!_k=3!PoIsV}<#r*TwfvPjPuT=q+344CkS1@esOe7?9qz3MoUJFhDxL3?YMR7R6_JogD?Ut=3((939qR73a9sOSuvCw9vvAIM|A``pM4mF>-=l~Ws(xAE>m?AF8{JLZAp(RRZ1C1>7axaUnVs?a8_9`L@!2EZz{!*EjGOut>q2e3CN@P}X~jWpN!fB3ddy{B8>GhXo6&ol}cG|kbr*!_(SxzjbWO(3LQ)id0$nR)YIS&jwy1KH2RZ+ug-Uiy{}R`eXsLPxKs-*`}7i`UtBgRPxFE>+!zvp{o%7}>Z`h56?w;G!L(2t}XzMjbVc-2ISnRTeC|gO~|q?G@}>l%s8DCev(-WV~jM{_??oOZ){bY#lig8!zem+l(X1`7ICsEE(Vo)*GLGW*&T)M0CsD0#+tcmm3YbScHUCXxiC3JC%kKJ!nhrEY@5JfmI7>`4@@K$CqF(Ct*5j1{<4kAWze<x{!|iYIye<T)tvr`iRv)i+LQ8W>IDcizr5Q-)_Q1+$5{Q=1#4aVMEVez5za0ypNAIjAp-(d#^EcIdE}M_Rb^;do4M^LtWe6?x$e}^L*oLx)9=_=iPFSETWGn?vU&yh<&<(p*g&eRRI+*>70phX}%LSp-Z5D7vJN(#6u@R*T~6`A&+cR1jhO+*$VeK89?phPgNpaHdIv=>eqb0&R!W`K1d;&bIEg?BQ~(Zj+O9IT_S%O3{Dg4Fvi;HgzG-!f+9-bFZF%yJ6m9=+V;L#w8z5nB^Bhtd6)9&O#*}K#Mh>>n#9ZfNgNF$Fp?KhwymEIhe>{T?$S=I><vp))B?c*1RfCHH$jAof>dcppcVyO9<*8nS&Ti?O2L+|v7e%!9Or;-eCg`Z-jYcQs8+4uEgh?*%Us<B+F896^iSu-j`K{vy&kj3tiCA9rNAdc^Mz<%`&b?r1*+No_Ph86=7ZflK?R^Zx>YN5f=!*GG+*t{Td87~F&qVv>MGfW#D5=aImeo5tW~;}Q7Ix~X{qvAjGsC9JSj|{u)g9wjtY;Wyvp@NtAq<QtEvvINmU}Fqve2wsdI#IWi}fMPJgBGy+W043!7s)@CDzJVNAeenJb7RYw?M*pQ6cRTb0}jve04(sHF;y>bhqAuzOE9$zTta)~+vJ+vdznaQ)jb`WMay+E(Guq%KKNTBg4a4^eo4JT?f>R|t;G>N)FN%F3bG9t~t!e2r;W2)lID+v2o;5%x1=kP_GT0J1K|SLcpGt{Euk8Ac%Nb?jtb>v4I$oa$2C4q5Q126_|M<Pd>3q6J*TV*Rw<-@ZApLkgunMCH4(p59$Z0E?~VvoHVbz&N|6<iWMB<U$m9*?y7(LHdgX%GM_=<#(*GyIK9~n777?&WXG$&eowe!mBO$NePZ9e8ig+;-dd=_HpS>LC8EVsz3TNP8E`ZK(VIQWi*YVVo`D{1f`D`j5P)9$o<;C!o1Y;ag@53xRPB5!_`VhXQt?i$#{wJYfU;%QN2yFD@fCeBI5^J)So||*}W_h4Cdqlrlo1z0Y4AK2m^L^fzdK!RTD4y**WSiPxnV_fvG%@FVNbilhA$Sp<oBdKIn}H0_b`T42KsmvxeY4?Q5d!<MPwSVcF(xc?x2<)1bEnT@~3XGn$N`W+)IyL%4<klwi`!AHz!*xv^9lJeU8BW2|Nbw}2%L-}}BFbJ2M3A09$PnxdTRkCKX&1&c6mTp1m_+|!GmZ3W^T!vIjc|4^k}(GQEhhC|m_@vu(dg|8F(+S+*M4D}?`<Zuaa1pQ*A$EgSnIrC+Db~bAm<LS-^*tV{~(FCl;5)ccuFp|kY2^i!Qob7~IXs>;~{NfY9HON?Djfn-jzVNwm&&6A7EvbS#zKHx&TYWH7dx6+@ds@cCd{~^c<(;gabx4Y*sV}N6hSQ}GY{1pim6R7jGVJ^8O$IJxfU28U%g3`=eLF{=)GJJaByQ*qnvA;Rk79M;0yAm>iN|G>Am4@p;m9!&R`NqRyiscj7aW6}A={xjh&)&!TbOC>x@d_KwDWno;_L0c4G|xDBvz?#`K}#G*%6EE+Q|pq&Jv`xYCC^xU+Y+IIEsA&eb4hv*xXCEwFu=cyq2*UWD!Ne88{_<`UR#>KagSc%r7G8G3d|^OzqV0mr}Tl(5{@o)QpHLr;dkQybgNITY^i0O@f|fpc>{imItj^bzd1HnIpq5ve5VsX~@O+qGc&Es|<qaANw(tpkZol=FB1A0hmt76J8MGjb^x*nCf*MpXLRgck7shWVv2H?&$8gz5wJm-_>ESc-{H!nhf);k?*$(Tm#Z>ZbYTl`GbN?+=!@-vR^2rqfQL&VR?K|m(T{MHP-tNCOA5%hPf2o@>8oaNCCKNMOH|o($xk{6nUP3_yR@1S(zAXQGRuy?;=fS#qV~M*d8!&Gp90<Pq<6Nb9<n8m)PT3aSS42rbsqu-DdU*#^qP$Tp(0gX^SVfG%}3U&sV4-7cW`l)t{)ow1;$jH!o9O9+m!g^>;;F*WV<d?z-*fR3&!4;s$3C2}bLa82^JzsAg1L;|Rnfgh!!DmE&vW7eiTTZ$Ho^(|EX9{X5!v&v;S>QI!mFxOtja75kqMLvYiYj;}1ITBoS{en%R(mdR8;7-W$33334o-1bVse5_MlJwMXZ7i=Yzd-26)h7aN9R!{hm8(_O>Ne_nBePj!zdPIaw>PAEa-?}$&pRd>i*5-c^8I^grqC|(rJ$40oOzf=gYJden3;WX8sgY}zP?R95a9vg{xy>llyc`>+^;)`zOwwNpg&MZhMzo<AD{HHlMX#TlDMWbtHM0L0i>K*gA^m!+XT|Q))L`h3Uh#59&=4>zQZGo$?~&J)zS9uHg-bm+WGUjWkj~@LTA&xjqMu<twOkp%PfmU3iv<&g6plE0@069D%EcqRwD6~}!b)qUkEA(Z<WYw?_L2^obZk!T0u+*sT6srp)F}qEMq&UdfBr4Nyn&V;8U|NkL}XQgu|p<j)SaGmm!G(pSGM4lI<K#S1t=CvG8mTEx{mv5z@`V6G<!m%pcL9r_~*n(`t`d)H=7C4laR`YG#IyNS{q>|q0;6->5T$}Zl?28IX#xpRLDHc+&kzgr@EY&R~Z)7qEOhcFKy1t_?Uu-DP+6f9}?b0#~VxCdPFS5=w;-cJIZ6qF5!(b#`|Ut&^z|kazd_coeBQd(jeq4=+<vF$>rm6W*vEM)`BcbQJpmPvSdnrTHwJ{Oc`lJ+JOBGOK|((ys<}iwucze76@9|Qd<4XXV-y}GZ2!jb}Vu*atBQpaf#v=D5sfl@E=U!XP=_7`fTXQU!pyrZS>8dz4n_lkZGU*7hHATQ&6oo7}gvw<o3(FkUO%43tuIV$I-W3X-w7dNebkC(-r}Oi1a9d9Nid7G1={^l%?uUbx<JmQXUMu$74-I%zQ%=>58tcQ@^LuFs0!nXyIx_g?>e<nQ$mrGjg2+HDBSoU2P@<<vj~wAo11o1UHc_XO>l$BNICisM>M0xk`5q?$`(gvdy;|N#!!Z?*mMBch>yd<#(zQ?JS^dVgR8J)oj*_f%qcCm6o0;_Dnm6ksFp}ULDY-rFL*vURZ%|#dV8^g5j41U?M;!KE)jBHd`Am5w!5}Ao;Z1FIdr*Zjsr$-XZ+TDO4hYM>dB)YljPl;pNIFgzZYjv7~$VYZ_rT>eS0L`sU4)zZtUfyR6OCa6e|@vb`4xOW}o{9JAb%`iF1D#Nw{ZUcV&v%rZZDsqbY5$*rO{%?4#~AWKHQNUZ^&x@p)QKiUL8GhKh#qvt{>IB;%O)2oP^@pg^00=J6%7yfT8w1TG8gvJBAaR<>#Ph`PGEJgU3@u=>Lf_1I(ZZgFIY8bY*L1o2ypKV?l@Kwb83j{rCc;l;i5j8~JVcybU6F&TrQrpO#aYijr{AQNo!$A5V4ExJ@NRozQmI6qZm|Y$PIig(*XB_<@hm<+Hmb#haq*UPxDAw4gx~@J%g%ixMWs)bsSV=d~F9&0&+QH134pHUC7VrHFv83hqudfE}qguvcRfbM$zD2tQU=yn$4T9%1K+US=xl_&*14&l>I1m+aTH*5Pi6J=Lv}VwP6GX<(ljmZBJT5q9U>%AxW`+HkBKO^z|H&9}0%6b?T~R;8wkheNZr{>`)t8>l{2|5|dRkS@vqIl)32hO=%nf%F37|rBDmfZ8C4ofO96?2FT{U=DEm1*slU6p}qv}9x=VGOGwTBNbdUFS{3?oHDT5vP6_>%J}l=M5N>tru(y@fi|Ku^@g8nI(%;OBO+U~3t3LJ_z8^q@y;Qrdi3r%IxR9Bm^?v-!cmvJ%_!D|8pi3cyQ=h(FN7D?dUNG5r0vKpqui{v&mDdb&Cn@)M@69Zg}fCYf7m)T#XD3(X84JTESrV?4nGgbVq)SSG8$7Ti|&X=a<D_(j40PQu<Z9^<}`>i)#J1Q3=+mXYlL=yvl}Y^Oc*vgRHjB52h)MO&6%rM7J=;VVYfPzlS`VAE|>u0whl5|`A-{_79%5U-M*y6SjoTGTBBI`hRRdBEqPbY)bI;|C9cEc+|&l~2bfikx|8*2M>-(7Uc|;%=$HY31RhOOKn=QzAc74BM5qe>~Ix#43#G_S{me@@c}ux-jl1?8QW+PJI!{6ntKWN0L5$zd0Ul5qb=>271<Ep01e~KV2GBJKI+wX1sJ66{^RvytV1GTPVm>O|dAMqLLb&ZYhAEE;}AjxY*iU0HWrIgr7wkr+g~Qyv`x3%2xSyW0yB|R~04E9{oUTs%(VUyVK-Zo?>J&_uK>qeAfLC^jOt0H@X{CA|X+MR^@otj8Np`I9JIoSCG6Z2}~&h{WY$J;Nl3G_2HO@UtqDC&Y&0)K(HN#@<gt9f}V)6@*80_kV)6IpVOPLEh%*fD)wPdXcfUVr8krZJqaJvmS@UC*L5#98RN*Ig&To>rj42}q=@E1KyjU=g_Zo7(!tcnmMtg9W;ESqL?sj_tx)nj6@~>LmJTeM!E{4O{Go<}GJw{|_X23UD=%#gsb$)|obBo5*uREdyKp_eOxR!SKgJ`!)P2`4IiW;hzgan$kB5kFI#WTS`DZ1fAj%7Dql~2cJQ0_Mk)m|!K6rSmt1Mna1I|T#J1Q1=AW(M$f?!i%(u=o1FbG^-UNtiz34yM<=DJ`U7~EybIa0`gj9*3{qmbOvu#;%hq6f^9Qt*%pRxPtoC!}-1eoW<i-!tnO3kuUjkXoU_EqDfde?aL714&$2luVuJa#SW9T>TibJ0zT4g_svgF2nu?z5Q(+1f3IyPv=4MjyfDw!0#Tz(I_LGLL`ta!0==~cMo1TaY^4<gl^tW>UZ}ct?SR6dfW-6cUG@RR92t#f*?kgo}>mj?ZNXx;}+q*umLGSzH%8}9Jx!SL$lDP^lyV(uCL)&T~&Wcxfl75=k{m-;AL^!lAAvkqkh)&IR-d3PF(^@k53Be;JrooILHjA7Yyz>k0?(p+mfnnWcg!a6Z2A*ux9GjFPgj;{=IN<kTY<>qEKT|fgxUEr0ZMk4x~*4^%6XZQQ{<5XGYgxj;UPcyDOxx_eHb72a2^`WDwOsPo^k@XKRjB0k`ZLThTLI3hgvg+r<H}>0AEU%lJrC_@ZZUJNiEwP8=`;h}PQnBy~a$lYJig;uGH{P$VaK@K4H9$7uZZ`WQ4eQn?cA`NmVA(d>;Q5k|10{t(?z;Xn0Irj;${gufS;UZ@jeedg1q32m3YGL}ur?$Z|^$J?W82y=LB)F<q11Rr8XnD2errvacM`#d=WvY`(Y<9e~<&~G4w#_wRU{-_tcYS}@EbXqKtTFvc6E0Y_Ijt?7sz~v=mdX!ZFT}+Qk{54G?u|;a6-bmO?WbIZk1jnenM?}%9Ejmvh<gWBEfE*BTfx#LbwEgM;k)Y`5Og8`>yPl@ogRQ3$91`S{L0Z<{)GAUfrM9=>Cf|>c+`L=s@$~YRczuanzi6U+39Pz@HN&tSRLhK@`>Xd#l*;kM)}BMd5Znv7$-+K(A7h^g_*a2RMd-QQ_~{~nwh~7%d%e#gWLQBgw`@7DZ(=IP3`1z(%5r;BP^xfMVnyeW&UFH){hO;sf~hh)Ye<_M^wO>HTqI>2LJ`Rl&tjI!ngG$$0e+}h2)Qn2<K$~aC9Y;uR&FZUDTHmo5ywVAQH(hBilUR&$f<B>JyRWn2L^CALH&oq(QdHfiJ+eehYCh_KhN=*Q2da4f!PE<G^GppbhN}YO^}~h>Z++@*Yfme2sb+b<IU%g=@`gF2!sMF-0Vd?X+2;vln6qTMlxXR$j6~neGE??AUbVKlZaQ>g*&)EDq17cU7z=6xy3<7Dn{DLL4{%jKq$j1^#^_Lz+p>-A18pYur@IXdTydh7DSc84X)x#I42lcFe6&b9ly9a37PAvs5VGE8M-&=d@@o>mV{#$p7MgdXWo(BjF-w*P64oL@^UC{7N>X1`jR52PfA!Os1xFbj0w8KEOTFg0G!{>0`xTc$NS%S=!&8=BxCPCfG-yV01i&v9Duiir1zbg0Ok=)sMTUkYy0MNZ6vliUfRHPW#APMTh(m=xLaLNP029Unb1NBP>pcv{5Y*XbigV3Nkzht5DMJ!mT5S-$iA0nB&I|>Wv#8yQa*<gZIQR`i~_ldUV^bW?|-c{`lF&?A>erCPAf*9Q{h<RD~d$oYa{yK50(WIl~NfTCs9ji?jZ!$@!QNlsO0EKj6@D!j)}+BHI400BG0J$YnTX!;XAHq!XOFNQrOT&bO<b|e?mkNHC>O|ua0^v!?1x0Z4PZ#Y!jzZS`wRPC7D|k95G0ZDb|>nTv#XTq1$gt9LIi5tgFhvP^xfwVbwZ`5h-Fy1!0&qg7Srrj;YRIH07&RuBpTVotmFsL&wN{C%25FF7mF@#38+k!k^L>8w@zSo$0m358l}5-C4+YWTQq3$=w{PykePp%A5d#;}z1zL034L(t)%YVzRBI<K)>#a>5ODq54TzFie!LC#zcWHA>*9u0)y>bT$Vos1OV7+ICjSA=r4k?|=<Svtwj4a@2a?9;bs(=|S|>KZOXPqao`v^^mZ3Xh-1)T6(Jljb@D_0M;5UxW`<!M)$(2OVg`&gKywrF0{bx6Rjnwf^6F-7I8p}B4Q(R7L>~*j!$F3C~(xBrT6BbOt8>&s=N)0<nOCd^t>I|rhx_lVGww}(DHd&b%d~tDI4!}7lo^7qV!e6v+ldHrY{Mp84S~eX8ICE!(Y@_w(WLN(|+z1>?6B9wS-=Dq|`;8=_WvXw*TyzAU)u`WSf}9D`7})D_4=`;JHarSQDxqBb(~EQf)V6D}vmZvgQ;_KDZYw8i*sf6n6b-U1jf{Q>;G?F%&eG><>Q=tT=SYv$X9x_0fe}3>)l}@_Ztr<OV`4yMDmWk?UJ676OaTgR=H2E2h2ICl`WR@g$d-*E@FNe-kuHH4D>-eve9!=kReA*kv7>NzB1Lp(R31xW}G#!BYPAAlgROkYwEwQua%xm3%=CAMvr2wOQ+3Cpio#cqj!$?AHjALl7xf;PKGu{Lg~3x8xOT_csL$jD{dzU{ER?CItreR5?w0cYu^)13s+ApT~E>4`XiFQ5S)*K8PY(H_m6gIsIRrnsH+qo|&=0S_Wpm2~9KVg6i<A9rc2|cY1-LGYuT}X<`I{2X<ArUg@OhQiaWwHl~XF5l@F;&|nT{#F34Ge15vXyD|5AxdZ>EE1`#+P!KI_|1?Fw1X`w`MlKUEBc$;;lNDB<QcXscd1VM^tvi7$h=sa5$9&rhT`XQ>6e<Po!GW+|-_^YsmSzu~&zM-(_ksUQsp7l;iw;RIHzH8Z-{UuvPnYrq5<MhKLq0Mh1hwfo2no2!U-Yt2H@@s(+K|`3MCE}>PSWkICnH*!wF{Ilil9O8ekicQ9YQfY1(9hHDqZ0xNV!GyYHkNQLw@{*mD!dXkyrh<jJ(zHUu0lh?eZ})-?I1zU8eMv`$kMli7wNjihZ4>+X<yTxjvOUL`_O0E68>npwS>Dlj-BCICKi#Zgl2QXhC=paa_5!sreug*g#CsUJ~#;T9M(TGkn3d<P2V7;9S9U$q4!uYy<MKNx!M9+}8DgCK?sz;_0%Ar`=Fs_m(q5jAp1dL_~g>(pBAK-bfX<#!Na9$^BOP=GlPWc;&7VP~n_M{S@%#*+c5O-I|MOmA_Y2rbNx!426R_<t{5(jUieR=>r^MiFHM0=bri_*{x1KZ)mv?jk-Ci&GDcaHXOCv^G1IR6}#^&W`tS4=u;&+*_3XL3B6WLBu&&mjtIP_?)*}!VT}pD6-x9tY-W1S$Oh0-i<A~%ErZkZh^7FWmnU@iR57>=<pMb&<fMRd#BN-8YTeQEJ<ZpOrbs6*j;_nX39f7UCDdns1&J!1lZ?;O?n`BjfJzF%8h_cHut8j6YcAu)n%7BDoaG-FH4GlHV*5B@?ivD}B(6M5A#x`1IE{bSUR_txyu7X;M6`e9EH~Dsw1b)>f&~gn0zyO1l3#5KbFOnUFPJ)-8)f}&l97Jt5o`!HdId}I-z+Gx;$HO02}5B4h*p9Gz<R<nV=onl^b-a4WO~4aeZa~!O}<4P=*GVosTQuUv*R+KeR$XFO|NW7Z(1Tr=7Sb=rWDF$kTP8qa5Y_JD*eBlnL!)V^v0G@$!3mdf=5`_H67R++Z;ipD=ZKCc)ZeaontV3`UA{Ws%awMnHAmBjqyaAxrHmkYM}0(<lSB@S^?68=FS&SP^n+x_5K1Zvm}}{{ip?CcZ-LZwlFK}A{p#T1WiULg2#OQIn%QzbN7Ei1g%`uN0&(2Ne%*L)a9R#XM<K6nUuMp#{nKyL!Ud&#WxLhcxGI5+|Lcy)0WeU&Z<RbAR;0MG&6|lCOCg&ng2J~!{#AghsD>rNXX2jK%qYGajVK32jj&gA|(wvUz03E6Z$(H4!^|;wQFW}+GbJbKu}Jdu3KM3u0MG>d{kxwv0t~a9l#f*9~wtg^N8L_EAJKIn4yq~6b3QBj>f@%U2q8iYH2DQ&9h(xm->B+o<?#Y)2d#d1rdCUKCn@{;Z8cC)d^gP!5-&cAl|;H5wiV_sFXl%0r9`n+iYD2Ko196nqii_uZVKEUHfL<RDSObfSN{w{&|mAfEpbB*3chu=u|=xEc~b}469_J6Apa!D@Sb&=HBwp(Gi=b?;&~8sZUaFYL-#JxJqH6l@VK+)GU+$%~Kx>KXKrPosXIqs6j}3LrxQ(j)%#Cm>?z83v-MBZOGG=@~J#wrJYzPZl;JGXg#lA(Ng+esM0tGE6U%oDmq?u^nJPIms9)Yjay<TcGIh*YN}N=By9Jj#NMrbXCIZwG}?kCM+do(cQ?v7@`rjXODIlY$+gnKAMIlP*^IEDNcO^^)l^3E*3V8M7ajz2n-pm)w?Fd<qGHXcv?Qd3jqiI%v>Pnyu=sC9^FKvZbxeC=@Bw;_c#YL}R2MIudn|o85m~Foj>tV8;Y^%c<v&*yS}gM}+Q)^eCxS@$H;Zn#iXUZl3_+hr<@LHRiS%(qC;rMB7zuLZ(C@`-Kp%rpunI!Vjwj=&1y)Vcpup*`@(I4XfX9x*`#{D6(NSSH7g`xwVc8Ax4Ln7>D*=Z_fhMVX?#z?WMHSv@-uss+csXpQp?AnaCA%16B#MK~p2O0f_up?>oBHysKz-JL5*L6=d#8*hudKuh)f6T}87SV{h@wO@RIb?4CS_Dz6P+g7*m1r2vcerK9n!C`-M!DzBp}zcJQG@M;T-xQr#8dkQ$mGe{u3!HHbB6L$tJSaW)Srv#lgY`apeSZDu=U=lbj`8v#jCGy?sfC4o1=n9$6t`Hi9Z;G16l~YBMZvk_&-%PBou(Kv3I%Pu{K^e{Tf8!Ys^zYr%{>5IY=t%%W69Po|3?;8quV4<RF<Oc=o|AQ7L(IFGa)Xp5rw!SL0V8<SU1-%3<*i>CC9c)cl<uZ(JP5mYt7+FBC3n(cG(qk{%%=QDcRq4V9Wd29e)Wiur6W@NAoMg18{zO%uMM`<eBSiY`9O}0=oh$f+^WvFyk(9T1|LEI)tvc`&mC_5>ELsyle0mB6Dd&t`gg8lir*U&7mT1}fme3f;NnhBI+BBe4!iL50GtH6XPoM6ZVS&`%gxCI6B^i1>t=%w_QVrA^>vJ?~zi1hEb3A)TS_FFca$Ut#W*Xt1%qkIBM<S92wo+95k3!N;5!QKgCY_%6=0ZUFVTE_tC6DVv6-L{wWTZ^gDCXr--0=mZmB9n)SMH{pHEfcoNbhXSY<Zw9!Tv2PtL#$j7hDjYjSL~6WU>4REkT(7OA%&S(w@v;JM*O+$auZB_HRQCn6gN+MrNNf~6*T`6@HE#XxQksb2ftqbC{L%(OfUf}M18T664#3)xM?ZQ_0m6-ql(Sf{i@S~BV0Xf(ypRUAp-UqQIyM}hky#kH&{6ZAxkeMQjy(h4w6h-qdE^maV~^(3p)srIMI1qTw*+33&fND4^Lqk%vr&PJcNDazyEu+!uK|2l@$@umSn3*yQ6b4C!TdXq9xp+-ynSvy^)h<Pf;NxFDdzNrz8LiutZk;^}Hvh&Mv7xe0qpVIIrjoJ?}IH4$@qa%$u`VR=oP5gH|5$iEy5w7*rdJntxB*mEi&wu}ht6L9+~wzndfY<_A7H3jqy#>*$1TQztS@GPqkWE45+pHM1oS2F+`Pu&=*&z^ehMkWj~$(Co~`OrDVYVA&&H6yPxtF+R8hD?2q=7O~6A!34CGWGF|d;U`JRl3sS#g!OOMzEbIEEVi}-YjB{KGPw%KsSe90mIF%v0~9NrB<5aYaW3jYmAL`$fwoUm5F*2+XZi0L?AZN@1E7F{etY7&hC1&JNS1#C@4C$DQxe7U(d(KXICAI#mhGn82^h$x@&o$Q@8KzXK+UrU5Ln;Jexu|B-k|kfKW7gHmC96w1U4FJ%q+T%))SF?hdTvT)YVy@XTAr0h~`fj=6{jc6~(Wcj*J;gIQePXVqcV9V6Tb6gK|KSh;qEdxqzK7j-?(Hfc|=Y<*M@6L%p~ODQDZ71nRV4%Baafe_=k}yvXpy%N-r&j1RaZ=kmXIs0b~PJYtf1XKWE8<<GrF1VTbR8Bm8`tiuC*@Zl5kTDaM`9fNjXgf21wXBjFmxkSI><_OJ7vTD*Px!7qsyMi5A(_egNgpqxGsfH1_^qhK<Hv#<kYK33cU<qP8z0fKM40l9#-6Z8BaJk+v!?Dk25(X2KhFO9@8bjf@W-8?vOdm4F3PiLdNoU<g++FX>oIK5NOc{%)w0(+Ya}2yhtWx9+w4Yxpx&(Nr3s${21icttAuie~S%KJw@04Iw13^zh=DyEP`aljWQ1bI0X$Saa`llD9QVJYO1ug%mm%jdD4Xe2KS}QGm9x#8cT3!=I_4_d<knn(<>{?|6-3XjhMc_0T9G~(EOL2_;?RD~AF6);A7<E0RgMHwcf&0Uh+<2U;db3gE_{$;DaS?HqSJ4M0a~yBRGTzO|mi4s|BiY@A!gkGDnIy><FJk^828Wsfq%*D$(eWe4#(%e`0`}mTdx4h?Wy>DV^FZWb0MBl;A&+{I)rr3XmY^M{B!$grMcuIXkOU*F93S2?ncfC5&XaNINw|qns4)qVt}L4^WHk*tqzWtwmL)3r!vZYbeGAp_$t13>!1v%6<qSz>gF`4%rUWFwZnkV2+Yl7oK5LmUNJJ<CYNC7{HXx0t4FC+oA^?C8ixsA=e!H!>Myp!<k9_g)r#EsBPmcjN`h|(m%HA3Iy=hbR;U~ZVAS@Wq0nP!!0h$erMdkuQ(CLgSm9S{7CT7nGi8&EvO9?pZtfC|^tDY`rr7<ERVuA}qIjveLfl8oS5>o6Ytwl%T3x?<>U4QL$u~0~uc4YBj*11@?a%nUg3JDw^4$s9Lr-GLu!-Y%`<_peTut+2p-s`2lupxs6vk(r`cH?E~WgsT(FJNqvG`U3OX&$Oo*;Ym?zDiT+Iaw)v(#q->Ut5dHP^S8mY;*!1Wv$i*Z!B27+mxY;>WD}>3N4GRjc&irCKXDDNs=<sXqm^q#$=Xxx5~5E$T*SaWnSjui%;#>F=qYcDwZjl+=*UtBqzZrsc?BTc0aCI$p$gk5Hgw#1>SHie=S5aOe3tGQ<e3mlv6qo#v`>M;tjOYdKJ?ERiw8NRYkrk8gCtrW6yQTqK(y~G2{{V5j#Xh8L18_t#?t9QkMorzAC;*VTHA2+iq)ygD4QAH1uwR273x-R?PaG3(l-JLkf-pb9^`~81@_(cWInYbSg0o!sycK`Y2hU8A=yTbIScCYOTRgiz-A?cU0(*uGYb@<9R5VOoq9v>YM#MK1%yl=Q*t@tEx&3nNMdcuB_@!_#%}opU3AbpI7fl8-v6c7*{v}lJ=HU$h*sqLRxust=7uL8Vn2!9}Jp{*I+k+wE}Om9f~`YTa$hTwt6checSF-RjKA+Gq*;$|6DZ9Dc86iW1L4|@88QPR^bZdJ<8@m{5I2440e4IIJrK9g|DAr%~m)SNI~gATY;Rn`Awzw(%tVn??%lGk)#oGBnT(aPnG5cje6p_GBP+9*b>WyuZI`6#Uf!)&`Drv3%tH94Eg(Fc#XO*7w+cpLkgsPPq4vgg8%U_*oK0aw~;n%Btdw@kOdPKmILhikHv^b@9~*u0xs#}-!*;Cwz|%)^SQ(#D)Hg<k9{_n2m#aG{>QuiE0he=r>vfXO<gu8LdmJip6(9%b*<iuZ&XzqpA8&g)zvAS{?uz#ftW^)YZ8#LjiZ_LX`~O%dkSDk5}cs47M&H#I!ARzT0tqBy=#oLS~X6u@gHV))R4Axr_Ai(d9_mO(P+Ru#u+7y5CNoR2&6M{CJu)~r%IF%LW@QUVFR(w0v%(7OSoGPA}yDdtP;XrQOla33@Za0kl7C)wN@G-6Bf>hIN=u-3ovYul}1<uc;ebv@MSN`b$N*AU^yE&G%g6ChjD@M5I`6gV56hq!03p;un6xhMDC2KZ5eEWwq=s|PPs<14MJ-odIy$TuF|cFE^Cc$d7CY}t3N7TttQ?6Q1^d?CX_MqgcG_YE3Kq=l-|&#$A1y~4-vGwB_djNcNOETJtcSJ|Bp}}_sO{CiHJlFEV;F5<Ru?UsreXO>5+EQ12k*$nZ8xY$9>w$-bsBNlvIc_?$vYZZ$fQbkHYZT5^B1pSkh07tb>tZ46u^YG!3W2P9LLMPtSvK@no>r&wnawfQ)6Mk2ifd8W+tp=d|ez8<kh?B3N<($M^J+AT&pFY(5fiHk%E67a9e`0On${e$vtSFa`@=c4>Bd<S`0WRCuA#v=Q={_R>t5%R=7X&a;M&<sUS6QdW<eku}%0g77_;B)a#k53T-)j<rd%KiP|a-5Z-|aL+Yu9<IMBU&dzeYGSP5V4e>%>rnIgb6LHP?`Rlut-%T%i}&ia<kR`7BaNo4&wH{I{WY)m>o1UC!FDy__qZ4YW$HloW{WAyZl0A#5<dRpgP&Rkfxra)t>3L|71e0}WPkf&QU=Z&ptvG99qVG3fVD^<C_hEuFnchZRDz&!p#QooGlhxoFl6VN)Os=u?Ag%F>h1JFt5%5zyFPcImXWQpfh;pR%#6*loeOJR7>0GCULiucY>xz`5t2a1$^|CiMMj5WvLBSaZ$*Vmt!1qFO3W?=hW;jOny+s4imkY_qIk(I{7D6)sIVOec7K~NiIh&tXE_XW$@}qbuJc7OlfKHtzsx9pXMl>eIlCnmWG#{KQ<dL#ti%5SClL(2NfnWOi}oL;&p*w0;l#qS30F92>NMn!M}wcIpX^ptI2T#RIKuytIMBqR;-Rnwf-)<YankBh9>!Vbh?MGU;^TAOp*-^RfZpBiy}!{HS&>Luj#!;5wX9}5pH?fB50LQ{NbScoEJ>qAwwyI0V8wDnCD~;$dN9DlhYtJ!0)PQb11!t!#4zlxYppGl>^&oIxqgCx`y|3a0cMFx+<#&Xv!aRzC$pPJ6(JALHSsT5CZ6BpBN~>~cP7etJn$b_fd0b)#ie5k9T$uQ8L+f$0rBQ@{l~KT-?We@wACWQ#=@J6F%ksjH<Z_~=0Q+?*BfJ$!PijfkJ-pV>5};-EH-r>SD$+r=cS8YH_1|X7h;l5rz2f@vpA4f{H?B3TGM0nb}5^}C_lcK$*5#F*}0N{2mt_-FaR7NC=!X}0f9V@vm}#u^g#(y3Qq)yV+C<ojHMySSb~fJ1O!F^Mg|%n02ngd7)Pe-Ehw5VMD=3JAKcZ+5Y{aoa(0!!(67x=^I-u&b5dCm2Xa8f<y3TKSyfD+o7c>D^S0A9hl&Eqhe*nzx(iqNB~iWh@I#-?tGPe&wMHve-j3LoefW|{hC1|=S61{@50{McmS!@O>Q6kzhhjMQXc{yCm&zCyL<Jk@-cA*!5xIf_ITJ6lCN=%xoM!#-PAkah8;VoUwG-*oxm_;jP`h{N$-Ije4DQU8uBg|X@F`5b*we)K+3gC)_81oNXMBLI%|5+s!)#|~tZR#=fA+T0os(P2oKE~~h3ShW{KtE${MQ>WEoD_f)*C?8E2H=j4;PV?Xa}%N!R<n|5RDsRs>mozthQ>4sOB9k{ss=mdf3;>QosALn!rmX?Y6X?1?h`rux}ve#PgjLk3186Ah#+52B7+cR_D-_+)#kSCQ4ht!4#f{Rze=4OGOs`tL=s{{qG)if=AtF)ADVLGXV<e6pAdo$ZWkr_D|N4J!p{%NUc4eq!XUyqU`><HR?|WYji4@6xYPf2;yv2xZt5-MSjcnXTqRIa5J5G+ro#Cq8x5|7A52uYP49BHvsXJL0hh8Y7DWEew15LCIs;>t4s`>pv^|1XV5b?6cQ1BsT~hSu9xhrO2l`8MuXd=kb?2Oq}#=)X22vdbnr}vGt;b3VOhisRg#tcE%yc&$p;rjv{X-R=f@kQSS!nC{vU)nh`wlY$z;Ij^h`=piAV!nAru?HeoyW=Hp;mWHJKtIt3IanWLv`!b~!8kZ!lxM570|cYE%bKP`c{=OtWi^lFkLcxV`$M?@urh=1voQ$EBb?v;hOJ(RTDnEE)lH@-pcGw+0<fs(w-=3UbBI^QvuM)NneoxvwAU8EX(2bnO(f$hJL#Mv&fXkV&1CN>o<3=#aCDe2Xq+{#=S?oi9rbBtzWwv85<<Mvlb2<e@I+ho7bobF1^Mh56R)#<S0Yf0G9p9TAM%ULz<`7BMGe{3H4AMoP!Vz&ph+28$OOObRvMGpu@uW1H9_&O?mGdE|;?q9#DUNXIrST(9*DwK8`nq!@e=To(Bu_W&l~xP%T!jxLSVg-YpRM0k`9WeXw1*OD41I%TrbR}eW89A{Y=Q(jA9p)YNS?xk?<l@k`X;GzS^rgTn5ZiW=j0skmYfetE&6PPdCk~F7vSv?{~MVYsMC<!W@$-IXR>pL9`fS$(ZjBhL(004b6pO%=_vG5QT7amCAnldXTtM1VBi*P8Ct7P(G!VS#^6wnEx@eT~q@KD_%-C{w;=bD>E#pKcruQ{Choxf09LJIjk#H-G-(XIe-$mK9lk@+$lza_X-11k6kDaA@{lvj-k4B_TO;-W|dRgN%Ds;LXEt|sguve;#)U~W6ZkYMm9d=h|r0p3x~=%J>~TR#4d5m4ykd0G(+SLh4l2Zzv)c4$-zISn&x2gPC{KMJ!3kX(5zwySib+0<r;teL~{2#gB}6SflJiCD1XMfRdYM6H5tp6ZWKAnJn-hn8Z#9fqdwQkw8c+>Q9+@uZ~xA0-U|Y^jkDkbz+voSH`nn1*5DL*^+Vgt_B>26NJYs{DOgc1W4`kEUF@Q)>!FLvl;V-S5J|l5w~R&z8{B^6>e1CDTt-^#^SF!2j^4dP53*cyvSw*CV2hm~YY{BA(2zH%>W^udXOr&v|YQ1$>Lq$zAawzk8%_YGe0F%`)e(@YzWCOz*nll(o`{ntngnlt7Qa8q}NMX!}Il^TQ$Gk^>mRwuYBaw1CuYD8+~)Ttd}1`;1ZDsgLM(i~>5z1>t}8_|l#h)ZyL?3+jsY$qyysmrDalzZl6c)Zhogu_2;#2A;`}+!=@NVebuMetHgN{t;ChU$iey!Y00PIOGnk34XK+{=6+y3i0AYZUj4lE|!sgN(Jh2>Pl#NA4+jnTT^+?-zzIop2%44V^=>vvSk*G$Q0y6r^;ao`lnM?F#Zy}Wiw~HWR0P=EWvse;B^<RNlh~MOfLJKBtB=KNpUfY-tHy}>^}Zx(eu@C7j{>9x3gdRk?y`DuR&0JXT`%B?Mg3JnNvTLoy%E>31U5Q0Qib-)G3^zO#}hmuWF<BBCaiw+ZOUR@BB6Z(ki1g0bu7z_49xf#o6x}`G(!!Wx$p7{DQ@We$zJRn~vC#BOQmsk@fI_b)Twk*5TF7P{UdtrPKRY_B%T2)sAeeRbCWAwla(%m;fV6MTd0H)>x2MnjuP6Mnpi<7##9W`<otuyMx33YFOkP18(_s<PNeuY=Vf<SeHnQ^mu3Kh>`nt`8cH7%pccW=ClH(D9J-1<F1%KYwMih9kp^fA>JY0e%Vh+aiL1rL$?@4Ma(86hhQGZo>p7TQ8wTbS0dQ45zK<S0~P1s#z9OZ^zkYyT)P%jQYF^ZbpQULT5(=A)Ikn{+Uq6I+}@rI@G!P_9O_(;!xaOpmd`<AwJczp>Byx09}tR~0Qar?&P@X6v0REpQ{6GWv>BT4J--k`gQO+e!XgQMH-nH_E#Zi^se+3?0TP!vP}w$c+?}q>$nAhH2~0VzwZ>hdX&>wtJ-WguvY<=WDb_`iSh3@|mMB~WDzWdn%M~TO%Lh;VBW-ZR90$EJarLP%++g=w5H2sM4<OWKUi)e1e-X{VT9MA1a-4|rEExIYRh73Hztw1eQs>AH7@LY_lva_%=DZhZAkH5WAcR?Py7M0lc(ivr{Cv|I<3<=MAWL2}kFnmj?{b7}J6KTtqzPp_3x;NAPDX@O9B?!M-eY`R6i^{j{d*?!+K#WRy?1-qX>7<%pSav`F3_3hq?A}1)zVq6;eO39L9a25BSOpU0|frO^nhB$D^y$YY(41GZvSO5idk|Z70EKIpLUYW42^iqULdh4gtOP#$YK2P#5IH%-FKXu`17+dhu50g%2$`laawtR5!-IyZL5EaBu}t&F5G({aF`d0Qvz3t=*#31Ddp-lM6D;-t*OS-wrguUH0CKZwzQec&&kwDKySNbip>YmI(0|SExXSQ3EFFH%E$^fE-DS8PJ>%5_>j=JyBI~NLaS<!2@_Hy>lyhBm5bs;<>s6c#z};$^f;jLc2M)5Pt|USiuGmqGnY)}oXfR{U{f76ty{WufMbSfw3M$Ni$sO&rN|l^C5GH-egXG1`WniEaZ6bNTGo@0vV1r}qVUR9?Ws8VRkr`5?4OFyU``k+)V2z0V`^J&N)}}#Rxo$!R#LT{wY)^}e?Y6Z4s}8pTf&RUlR*K9)9cDOa`w$uu(QSB93`;>e`Ga;#S^(bu$4j>zWbaR$Yj?vaRxC-iZO^g!VS+hzYLn9s&i0OpTVx$k1n3rM>G8g#EhXh-@x*PW6rn*)K$?OZir}mN0QakJ>FRHo-S_Xk-TV#Q>|6;I|v;00g<jEd-NOOIEiq{6VVmvcfpX*j_XhqlJaJ_6F_%JC}t>ngu840b#l5mldFV;P!{VvNI1i3=AK9n727}h{MG4`cC4<M4Kjyf9P?8v=&Q~OaaGs<$)WsbIDSNbs)laIG98#+va`ok++n})X_z5M^=AXdv4Z63?7+R4Shbjd&D8Ep1~>Dpq4+`(It6M9vz~#SnxXlY)xMIH(4~Y!sS1Q*lSb&zNLeSe!>KvKIn_%Q9pO2H8+yKwVN^Re!?#2J7#_^gptJJm+=Lj>5gvtwOT~spZ^`C7&E(T_WeG|gD)QWaS5{|ikY3>CDm9SPMwF719*pL3vV}wR_;FhjF@ZzXtf?7u#I;w!E3uHHnK%<Bn8E%XxnK)pl8T*vNojyL4h$eueKNgPfc21D@4%3``}mEEw;li<?N~C*pyT?-x54sHZFe4qAOTR*B<z_W-EE_~fytJR*E&eSVkngV2y|a7;4%nI7?m#2K)sl!0Il3bXuNz|HcrL8)0&~Wi<TwIP>M5zZqC2<2%kAS=)^@tUnTzMi%FBiGa3A6GeL~I*5NK8KughK&ks$l<N4)FY?^vEfj8z8zBeZ1ttGQ=bn_oa{qx1~IK%v(sy~+uq6(SzQW`<k9n}xT8r7(Vj;P+H>Mm%BHlTbWfF?L~bR7h)t77DEq<Tpu4_I96@U@Ioac4VUtqqoaBk<@ulo%DzRXtBLhY+*1nf1yMJ%de6GCd$PrCEv*vvFiHgWc=MNjev+k|vNHH_RI`5@tO|-^{)cqIBr3SyWpD?-9%Xi(5{!+82TQHVgbDi=*U)jNj9gLEirDaDBWoal>ir>Tut1P+1<Xjneu<H<>_Nm#}8)DI<0bS&fprT0+`wE!aY`Njd77=T!~ufD@Bf`EJ?7ODKvj*2yr_XeORW<Rl@rmVB{5nJ*mcUnPL)6|J!dv7+U<ECQe~5!oy3VJafZ=`>>y;Z*wkoKN%%rO-J;xA2ATGW5LMT?kI~l(`-dg~_M8;8Mwu$<7CRJCMY>ueLP&-T4yhuUMY}!y$LbjA$z_6=Z4Rvo;F=6TLZ*Bl>J2&Ux09yf7~Jf5?+ksNE>lP*>sddOQ?`uV_o(S@37+DSPFgMS(^jC^D1Y4|g~nq92YNMm(C85TTs(i=U*`2bIT55s+>5a;Z~zj)D;e{FLG~h?|k;2l^!0xG!}Iz0{3l8H(#F4r?#uhrkLHh<M^KX8esm7D(50;Y$7Y6QXvs!*W&r3tmIP;B6~^E;<xtKJII=FLy)vG~FEwy?#6p(}{4gq~HaUL#3W;jEd?yj$7(w!OS=QL%d{7x-W^-b>Qy#x7QcbdGtiqq`+m&bO<HH^oRZgx10DUL7L|hS$+esWi-Z&nVPI*csb_6JM9Tb8)As=$$=fV4Jb^=M@u9rYaoFAN>8y{PjOh87=K1#LAF$iElPbz&QCjnQex~BhK8v!8Snxf^<V&Jf8o?|G@@1=rNt@c<Aqe`MN+Ofc)+3S(<9oo*B;s{>?L)_t??PAGS_0}jDsA;dAtNb1p(OcfE_A_2E|_l`JNQSFa77_wzG6Ifym*Q7!gi98NSVC0Z9#te=(5<v!vFhT_rIGBOt{vSiGyrE)KE|->J{x>9jfZiV^a@^JCz$_%FTIpTdCy*+*4)!JsJsL>e3&N6uDf9pw_%gur*xp-cDg&K=WX(KA)<_1@{HiZQkVh%lRDfVe{o(vXGVY-Udhh+p;yArXla3LCwGJS3qyf7r;r6<c+PS-HZB+o4Cm=%%oU>#n{v+X!wpv_d!kfb!k>@h4q(rd&YAQ|-9Y%S}DU*yUP$AQwu5RZ%(t+!@&SfxwSxt8f<~Wu_-xnP8JL_DN6cH~wZ`5$iV1Xc=)qB%2^zpGJp;i-k7(ze)bcUJEclm|HN*O_FWFva`-?&6O4-geoU;FBOX<%QV?$sg&}A+qFGTvN>btVDNrEY^~eAmoP<+eX2kUHa1aj0EO@Nw1w4G&a?Hw(8z(uislted5uB?T@SZrZ9T@!Nkhysi#EKG(v+3X9gLNQRnc@IkbJ`Pv}Mo^HcaBdbo0uA-&@(J<}~@47KD@&S6!`S4h2T_rRf~s7tB*KyD5ES3p+4eYo3qSv@(NY^PzmFuwIR`92HOe7#qyLz^!Sh{g;#DwqV3?;Tr!9I@tRcrxwzTfL`Bv>3;}Yw?y0pcX&CCK}v@ebT(%>pxm2U?bkBnJ_l!r4L4(iOw$icaK?d4aPn><&>;?XC)jVVP!$4TVG%4)UPv!xSU;^6njF%?V7@&%uQftwgOc7_<Mg6qLpr84nv)~kJzzZ_@pSo~TM_6Lj&vBqeltfK?g%G(&T9SDno;%;IRi#(M?UmR!<!)ulYyb?u=^>3JI2y5ba;3bXSD(=qKVJvp^zr6B4w#>px_+VKTKWHJ=x1a-BhA3vEV?a=m0sP5CW?ZT7DJ6{Rh@PhKME499zo)ns2Ec6gkUg_V1m#LYT%m)Ypa5k#5PUqA)%jDhmpw`jbupS47Z^!-HYS&nBG;g|Rj3O+d{>7wZTU)8l3!zUmgrMvGmgk(;BgJ$i)0RS8@sFT70khBDkh4?KqYFeY|6qeaH`<aI=D9mrW6yo1FH;;GR$$Vh0uc)(C-<8Y7B!2;8jNprJKX9<&$LUDa-CHFpQfaBO%sL*-8pG1h`q4Ao2#VE1tfVOGdA2MieqbhawI$e<8YiVMTmd)1Cg@lwufKy$Ax3cp1Fns*>AwKL>?N7;u2}33iSgY$?7dfpQVgn#!6L{GE4UA%Ny}AKjhh2-?agbi05Kk$Ta0z{UbuSkc5{hF6Ps>yjY{xS`DkF0KM<*>OyfEW$2f1iXqIB22Eb}#-pEU%w8E+|dw_Qq}!|sw=2K1|)M@N$VPR_%|3<y4Q>W9cjwE^j%?tSwi&Yq3x+PX&94L|2v4};V8kgnc1Gx8k67(4o>G6_S5SwhNO*6JbwhC(&9t-`ao_wBi26MXc7E`z@w2VgXukOjFGk^%!sSwwR+KSX6nnd68+n>64T4*h6ei+;mVA$RVIN>|NAwW$)O8DJ%<0$hGoK}Vg_F{7Ik^ChwHe$wdJ&kwmK8c+m!)9r6&{1z~<2Q@DR>S{>giPBiND7Zdr+n`qLI$_28h|%$I2QjN?+@XTc)tFg3Qqm6nmizh>=}E-bM?lynga>w6M(ReIm=a|DT@dSO7YA+dGI|RtoGxzFQ-)5dP=RawMx_mN?m{jh0C~I&97%xYZs8lLB&48B*80s%5oCEqF=zm@sfYie;o?o#zf9527ma7Og%A<9?IonnX6ea^{a%MAR_lxUS~Gs;GK#`Fx*^_7Uy#o#zaOZL4qJ8UrZta5Ni3H1!GcT}gvTD%D0v-Gc(%Twj5d+?U?Vhc=nBphcVQ58wiB&TJ)mVnCyjREbde}bEzy~a>tVzY(!$n!N?_>>t8(u<g9He3_{8GhI(Z<%$|!izrB@!ljs&gUQvk(st5ZP~&yVCglC3SU@1%d!)0U*?+C|JG-Xa3ULj{}LM8<$mvJL+97~L)E9(#SZWJ6LJBJ)9X;Z?WKtJRy9apfvWiU!+Km~iAWqv~30iu!0#&YCp?K#kz8+%Zx3N`Mc%2sdBs!+r3Umh8FYK{X_<_E?-U@ZPjXZoaTCR;+9V)I90&U7+#v7JA>GDO<G5$s2y;7+!1o&!{E%0rGDL6pPhfGDJWxNwR>|uv(4!tT9pJdd6LM0Z<ELxT>1`wOUB3pJ4{Dj6sL!-==iu1ia&6N39Ia=9%Vc;(=v6lM9whpe-HR$BEvt;l6H|p}1ooW3HAWQoMxZ6BsSy9Es?9%Zhmhm90VXS$x*7A~k@8fRXBf$IPAB0_gw9o8)NaluvDRoDu}gf`a3ZRnuojtu4<PI!sG@GUI&^m<YWW_QV)Yr*F9`Kc!yiDN%=D1k1G$4{04suFdyOhuMJs?+DAJ?5=C&{+6_j{!f-Q{2EbniNyH|^Z0s3;wwFyIb&#;>Hv3fs4n?xSTPFs#JxApmh=KKs<rB=>LT7Ykv%`m-W+EqpGc$eQLp#R*w@@GZYi=qwrb5uNCt38oeL!^6wsepIm;ph-#KP&`@t8HL2*@<uP9(QTt~$@CV=4)S|b3t=^-K@7?<^-J^9lIl8Y|JIQ20U_X#Vj92{MaN_GBOn)!$rJIwmFuMCnY9S1Y!jrQn-CPUN>8i?DFU4@!)oA`_Xtbz<4ot~Myu>D~C5Sj*Sc8Y*do0aI4k^6$UBUqF^_?0Ti5^S0>q?iDu>vl8%#7rBKcFS`RCQ!lS0iDBUq7@PbfR4D-IopdG!my+S^D5xmqXLX|HIuAlX|q)mK!2h}2K^?!<7rxC8gW}Td@+&oQlo#kI1pFBBhQd<>E)VYHbJO!;g}T2qau(0I3j8Dnw_=WCkVb_1JvpZ<N^GJ@kP1l5b26b2$gRS>V;0fDl2MpGGz!6u9w-AMjWV8-~Kq44+qop4f;+M)5u?#RIEpdDXxR?i@SMZ!&KK66w}AZuz}17a6ocd9}NDwsd?fsgvWFI7L@e?0m~qtm(<A@EdNpo^1y>brhy(&N3tv3HIum1G6hcAATb+UD$Pr@e7~#j49e+qMeKdYR%}p70hma<(G&1adcJmao^Tq5xpe<8tMZXxNST|MRGS;M)$d1d9hzmN(ZZ(CZCaZaGik$R9?v~r(S*=Y94uc^l89IWw>&3mn20Vb7A2@N?n=Vg&m1D|ZXlJ-T*A}=Dwbd5N7&@}SLw*p?XXkgX>JksU(y=i+uWgoB@J<-L|MaJ8tVu)k<Vf7?RGDtP%rPw=F^q*&;Q+IC@Ns)4_!3XJV;^5;=fo}c%l(cb%1pD;Ntt4UGW4q(ESAp=IqVsR#^OTO+rmzDU}+DN<z%M#J!7-O7L?C`Or*L#R_C8kn*FDW89ZnU|Bs*z)uJ#l8^_MU3<d&vOs1$vAu=NHbl9^`ymC!kYhn&@#b$EZ6T{bi$P49a!D9@jIXBRUdg((7VdAuQk)0P#XD<fTMOID`wl2L{#LOCm<O{#QjTbOHCm{+trsozqA4~@QmFC!noI{$Zjg6Ju=cO(I{Gd~jJSC=NI-@fQ?{r{+)xM*--Yd6#xzBOLVrrQAXfGG%b$P@aJ}5W;>Flf!LT1x)C=q`##szM-{ry=9dmJ8MP+WxtPV5*;P2*u%@uwcGZm>!!ODIWn!xlt>&wVf_$e!##1}TgqQ~J;-vk{GK7fNwkEp3^m}L$<vS4?ss8EiqCRkY*{Hg`F!4@o$-Zak;2ycBp83B<pU?R50js}5dK<slLRA6B&;>bR^ZK8)Rlp6|+8ZgWhmDTT#T~m|j&{gc4C&jf7xcg)y0SAz6raDE7FNte_PpSa(fSlxz?YXdI4fd`!s}@WsgV(=d^%iRm`>DiLwJ_wH(P4Eey|b}U5baI&Ly0O6S*ME!(h!=@5JTYi=r^l;@Zd?2@JdL2A%W&v<I%-B-d?DE8&zxC%w|cOd*m9=Nv6PXhkF3rf*_XsBalnJ1Q#Z*NEC5ADo4awH<V#T39UYb#pKFlXj-#Mj5#5ly@6XZS#0>}#FjR3AFEUg80S^=(8=5fCgg$g%M)pZ1Oqw^F+VEiRG~m|u>gfk$f)zZh3(TYvr)?A({FgdY7$!ogY8qwAq9g5n>d{OYOrK(AikKG6hlG6+3M+XDEm#&m1wqVv3bJAPU>k#v@3ujkO7X#?x6ksurc>L?e<U*@1O0}5C_Ko9UMR%vS^GQMlJ{=3AFIch-f`{{&qsZ0s{!+n^}Ks(||$O{!xP~{`xh*lrz&@lVJBS`AGdb7XdDA7s|!2{@Di90X&mVbX$jyfs#wg5<Q*8i~`GF^LXqM+J`+`(YvK%j*GadSO^_#v>}i+`YsDo6!la2mXa6<e0E!XJ)bvFg%_EDfa^%2dN8z{GWR`%${j^KOwPXXeWlR%Hd|LDckX(o!9uM!EOBC=SPb}>)GY}SZ^z*FCus{&E&(e3)0fZfo2Ba4OYB?*$XswEAkfiyuLWPYzzUb4S%g-&4Or+9NjyxGn-}c4MxZzEf*7#+@N^ie25G&Ofm^%3;9w6lLQT*~cFz>A&kO;6faqi_;t3YzijfdfR9yZh(h!BsyJUdZ7sllIvq@@Qa)lk5-dGG+6#91h5Qg?w0=!LQx&o+WGm!z{JU#we$M4xE0Gk)mdT%@Y52Kdb#B$7(uLCDy3O5N3zy3S2ZVHdgTg3-^!J7(Nt-V_fPQIVwPBnrpiG<VnPF}MOmwA!7Ux9<cJDOQIW4yY}<(H{76ru>1&}+3+r<KcVJ(Y1f!n=!+Jk-Q**v!4w)E|9iq)1F(^G7M^+F3deQCf=$d&z*hoMwPGg1)cTuS?7{3<5qk&kB5~xds^A6rzysI28uX$s;-72X~#uJ`fm~Xd2>C>da3wAc)Qne2`q5<6ilfJL8X#dDl?#P5g1w0~T?`=KZS&LaN9{r#?VsI-L2ojSJ>{DsqX`Pvw#nP;AeY93<~3@dMZTt#6o9exZPqVN}RJ8zJa~_&oKjOq$ROAY<Ew9~nO)K${OiOAJo>VkXJ7YZ5acAU<=`Yb|SRB}n|iv=uu7#i99CjnK2K3q8vX#%SC1;~239#w8AQ0E8O8#~2qL5E|Kns^ns!FRk$NsUH?zKo;1{MZ&ZDgHqFX+g_S#7mVf#%k3}j5`{bQ^Hfq%24RO4NlTRI*TyC+rLia@Iy~R(`KffcdiQaw2J@e*=bfE}lXsOoH_A;ih^&||!=V5ZpC|F02`jz0(coRdjA}8S`&mBwN5lYq(?2rlIIaBdSj+dZ%D^jNweRj+(qq;o_f&`!CbFd@KL>b{Lm75FWZt<POnbDn;tby+*N)^l&Q6`Kge%oPrd7q+`3@Uy15v*Kuf)Uot=Rd|NrUNR_&OmXI`lY|jPGg$njqR~!C<_p7<XEtB`D1#jvtLwsd`VwH;L2*C-<n5#XlF>o>h=sf@G+|)F{xC_D(XtagvGp>r8|utl6D3{n1_09-TI3JqA$8kf3s3vMAv}c#WwYp?#K2WYob`9oz={kZJ4_{x2+Z>DLVhNw?ru+tc_>5n6+l{q1vAHka4Jt;PcaTV8@7d`^^pP-C!zPzPW!m4uTXBkf{yVNd>D%9Br3-7~QZL#^<0D}}G$qq(E##4wP`9k0?1Y5#p`PSNy1vI`FN9p-!bQcK|QIyX4iBcYWG@v%+jLWqDA6{jHPq1T?QThTF&V!kOgiVW8gKW9(?mwd=D)dk%&83in8Y2lP_=tGOe%^?ig`;^SY2V{{qeE*jh%$7qjOu@(T6VvUkU026-M-z^<soIS2r|LIlD+^5LrjGZ(VoFvNw!P%82b9D_9{-v?fWmZk)VDcm>X*aJp*K!kj%o<<=JgjJow7HI7qr*)LY5s>&W;3hM1FekxwY;P)7abCk%vU-C6jd<lF`B4{|%dLGFdhw-IFY{I$=X(Su||f1f=BT<s%&%VTa2bQG7w*vE1Xu(q!yT)N}G-_1c^XcV~vDx<`@~&G)T_{@WajigNN^aiB!Z^SR`vz#EWa)v@LpBR=OYZghI?kv#h9aTAm~B)Km|_yG6<Z1$YT;%}werU?q_PlwR<e5T+U-5H8byZzAO))!B5iJnubO>sJb?wOl@fNoByUM`(4_gnd$bwO4ql-kH2fgKq2eKioRy(yBx5&{&0TC)b6Jf(pnn1>m%7Wu=*N3PZZ8V;kA%6`Da_lG!pnwhErj+O5Hfic<v5B;<aK>-E`@B{o)wHmE;Ks}!)VEW=h?>A|~zh!DA%&|Q-=!KPDNvUHH9sb)JG_>Bu+Q<Y@lywDY;W<O1Q5EC*STUT=D$K60lwYLB8ElD7zkEy2??O984r2Yz=&_wG-zW#HMc~%#n!#-rC((v+<4~XORq`{b-x|4!gANsN=xdcy1(Jg}teFYpAvv7oxa|NBQCCuc&~vQMa}L@#-tX$7%`z;N>_-)#Y)p*MgjOPXr@t7E?C~#dK-X*WD;v2avJKfTgj+&NhGliGylyetfx-UfVQ&5_gs_SFFsRl0j*$6Bqhzx76_6t>t=Dg@TtwC8&TCP$AY`<X(D((p;pAUJH2iu2A!I{M+9a#|hdoUuWGVI}*YIW8dv$h^!r8o%%Yvc^dFUK|r3;*FBP?<ParFzEr58tAVGLwpX4CCeZfe#XJ~=NV!Nd+}<qw&~N2!A4k$X`X6Lc+zNZ(D@9N5zct^TC58N%@n*VG1SNa$7R?A>*KVA%*{wj+UHO%CP~S&nltJzQUxS0TY_76Y<@nmO*1&YuHx=XTfK8`ke+(NIDHxh*to1#Tg6DL@jLf9R}@T`O0+;xumyIgQ#kpYO;TvktBmG;7Tf$`845LPVD590N9{xMyfL`D~*`Z)q#IjU4_Cr>xr-@J~_d71loIN<u7%{~$_wVTY9?ibZHFEb5hZFuF613fI!O!-A|Z=oDt7S25M2GgAm7|M)CyL79e0mG_SXmz!aNO!YXxah*sEaLMI(xojCW-eorUQKcKPUFC*(uT45;nP4wUU$`<6_2@$rCTPtemt=YogSF~K<?14w284zIz+gu92;gNwbRW=FG47lNiu@mjhIbtC6`kcxrVnfxpwwa>bt>`@**gTDI))#-NF;G&JMxfVT?6Q1n^dS#2N_ya*PV`HlzcRh3Cmw|A#kdv?pnFOkRVj|{smW1anbuD6_|N9b8Mt$Qc$*r(pe7eN0>kmRQrOCi6bhi>8zoOK7qwOm4&XgBp2cHXqOvX3|9>}z`Z(zx)zQDMwq6#u40w17vsFJ`me>_7iS?4e^AI^*C3!H@xFKDEf9}^!7}x25EMK-YW;98q8LO!iS=>+u<NXum;MRO3{fiZKJUFzvx(p9t<){n_0jVPbTE0LE94UGb=LcGwjSvri8-Ma1JmQ&7VFTgw1?zo?ma}UgK*!Hl@8)eVOhP-Wn2-DXxs{=<xa%6(X1g@$(W8UdoHHLn5BF>)O&;19>Pl?Ie(5cBSR0|aJ@O!&#@W67&dz%7(xUoGzaa`IC%<Lzi0aky|z|yl^?bOveyu@dRM7B+E=icHOS=aXsMP=>_RqW9|IWX7Leu|hGrAfYqP{4Yi}T?{;=G!R3!6sob443MXuWziIAx5Z`G>@`jL}n7n;is!<D;ZVS*!>*3U*<FkgSVA1_99-y3pmDb`2cm99#X38=7BRZ@9v`^9Zu(+k=7<dC-+9W=PG(~aQh^vJ{2B6E$RMqvvMw*~83)=7@5QX2#v&hIn|)ghRw1^6Is>lU4{#Dq|!p;=TuPwF%6Fs_da0#34<FOGylpVP7wsm(*`CF~W}>*ENA!tI^0e->i*OsOfms%S_pOTnfV$I)(WlRBe#m8{8X;^J7r2Gp|lV(H>xX&#ccgL1Gm6v_%wbILwmK_bx|3=Wc>84{{Hi>D{v_ADh;c`B(#NfB<N2gPqj2{ce(yo7$oD{<8nIf27YI*kn#kzlJtyvb$GC;wxGPMVk1V+a?*;&xFhH8~iGA#(dh&%iqrA1aN!p-qM{cbD07{7qaB*I-y5Yn4$<4|;a~;F_ZA{;ua<6NJ96$DzjI;x|*F+>6j|JbNjx5|XwunF{L3nSr#nKO)7i?hy-#GzB~42z=ojxU{~0?O-_<;ru~hHFHJC=@5^iPLRcoV4S3)fGw}xvChI`a5<GChU+l?6`0X$h@1?apm<hV2Q=1PA_AdG{HbE~MXTE*8!Yug2s|LTCqRNJ+y$%4>|&25l*F4!T^`!f#?yGtAREI?mhNFwN$)~w8$BN-u4yK0g5az=H!`W-OE+Kn(;*G@-S!-4z}x;_#sph^CiJEXyo9~P(f{4m+QX``MbIqq8_1fjTB(z}d2(H@NE5JrpZ&yfFC@j?&}g-GT;H9U+#_4bK=J~wInZV~Dr8dZ_6iT&>-Fw>vUJicSFO&$TLXEJ0UR9+NBGn1-0=BvyW*kcm6(r~TAIF)^MR~Fp}_($TF&qJW#K91(tDjhpXyE8JC-g-WIAK~e4t!Pb2O757dVX?(qp{Df=k!zK~>lK!Y6bF*;Fubrk*l$;+KoC+RNLqoUm{PwfINxuHso%fLe_a06Ne$4lvOWn1&Y?p*z%8h<p`~MNoAWKD#kk<K1^~?0~lgcOPBv1g3<+94CoSEdss0Njkl6^i@)os3euEn>QYEY#+O3q@BO7^Qs^y^|?3OG2!gzy9XK|Jc82LZeZ|f&1vI}>bmx~C;hzqlEz7rr<!>S+VM@kpDtoSb$9Mppp-L_o#@=tXGuMCIv*m?b7<gYK!_z$^Z+hc;v1Hhckupz|MP3k4Ze&2F&Sp2z<)8gRwnFUSFez88zvO9qe5xf;@Y~chr<z~&CrJuji;?0DHV`CwpY;mPp?Tg3*TVzt;2@Y{;6@QuRH0#>(lO8uB@~1KqR#=>m+eJV6kRtp6BvYdxB=!xD6}VHB9%P=dj5yTm<d+@(xVqTmCY~8hOQ7346@1<;?co6VUsW)o`23QQ5XGOWPv;2usO}X!jbEp+ZjSgf@ArjC=}d5ne$n*&PI(WqG!98$_#Ml&vn0_54CH!LXv+KsO%AshZTd?*|~&bGGFK?m_s}LN}fnZ@fNh1#_UUXW-pw1eXz1HJ$<2R?UovNb0m<v+y0%gNxdG<7FlSQg6I@$<*>t-SM)~Tv&<_&Nc*H4jkF7^W<)YQ|j0SQW{$<kLh;`JGAl$d-tdEZ0s;rz#(TbkQ85mZrhYtgU)9xqXAOcTNuH4-kvz^&~Sn@*D}^YF~<BwpYkDMtT5TF=x1r^H0Tqz;(DI0x)*?<bF`_^=BzMnXa?H!3^1^M&oXyV{EshfUYLSnJ|auMfh-C1_XH?~bv|zt#zaiOs2Yy8Sub=Gf11<1`W;zFe=xShTCa2<s7BJfe{OPsPNWV(mvu@l$pe;m^SH@+qdduT=N##fy0_Wd&3L*Bpm+Vb1$lm1XdSq5JxDacH?ra-az#I*GLg92;=K=vmpc6yq&p+#oe|=&j`091OFv=tjn8OnCpOik1>V+j{}>3o^)?>kaX;+~3{ndBl=36z$5+4OvJ$B%7f%o^Q*Q*Poy+u|N;f_5nu|szmPPC<4&RAH<zB?3ORH@y39=~JrBVD!EtZJQClbB-Xq!!U+3SLB!2(WZqdpVPBU!uJ7W;WD?R&^qq7h!@9w2gIO#CaYwkjA>wZj*H;);c*r&#!e&-a5!^`Wb-Il(olfQcuS8AI<Q2T=%?&J&zlATSu#`-O@ALE&vhz3T(1+3nOX0U$Z_1=06J=}s+3$iZ&tlwEFh@jdot9&hE_$)aqaRRCaY@Tc(|>Y1b0e(WsJHdgHUs<qKhr^1eCUZb@`?Xt?(aiO=>&iS`Sdv=S()uKl?iUf6}LF0p9XZcU;29EhaRWgN9s}dRc)VRw%%OlW|Dd6r?OJY0%IT3b%Zi9=d#ygqg_K-sDO5*GsN_E>sA(ksdOh{efjUaG;vJ~0Erd4sP8z$c1OlZuH0!A~SQ1HC&!Tl~F7p!~e0ahfg0)MiJxP?S^hz~j%<Fn`bWVh+1Pc?*hzj}gi_1{ojJp%39+zPUiO(?1H7gj4EC@*t5J@U^eZ5F2lO*NQPoPG&==2gOjIfg`5noDdjea}oh&F9wblW#BQ|In`>rSwS3p<8Yq5sv|IiWZ2Y*;j4hspwm_R}J+`m^bnC+jAY%#vNt{VAkfLd`%?eviGQb%+J4r$^i%bHS`mIAY@1o9V%odw{}{%y#~mU2(5c(zt@MZkyI!F6~}M7W^bL{_ct9zbf|*Vq;JjtV2B_yUN4_8B?-O{l7l?6P#?M^ZqCdWubt7zO3Vr+wYxNokh%k5f3o`nvgBh;Ig{4Yr=f5GdqoMnT6l$#KlFZNT=IIXyR3WI4EW_lvVxGdOgErm2y|Se*$J)QZvxHIj$nl>nG<ws;%5VHwN>gQ&Y?ToImLP}*+#b^%pSZ&laQ$Ud#UXE?mk<U#>qW&$-;<R^yA%V@WNF`x474Ym*F{t#FfoGOZD&~AQ~4t$M_WML+COiNqUh?GMP;h_uD@U)%?nUr^XUJ*PBEuKvxqF{N`eU@uBO>yZ{5{Y7F#bs;c_HYtP-XG(dOtZ_q6#c6K}vmpI%v<cvD&b{eRtHar$L7!_%ib!lq1v6Wo8YV9WTl76>fiywES5sd`1#df4=zEFu$G8)MQ>HMIV%vlY-0zt|K>ZXDLUQ<DNzXS|a#}l^KWvQNv#TrZVN}+49WrP>aKb9T?#;8><?*rbdq?blWt|Foj{UjuGTtg3H?Tz5ht_21(y`4i+vm;PM!PG9xp*zH+r)0FtX*P>BR777&XQi^kh~RG!2H8?;$m3|!`RJS+`Ccg8g!>4&a@Fq1K7PO4&Fz{lr2tPg_$cN6eb&bRF%*knsunVET#A5oQ3DWHvY34A;-dp!tZK@Xv+Oec&LC$gh?E`PGVF35>0P41HV9(bF$o*#)%{QqGb$1|=t47SN<RO_Xue>E#sR?vcEw+-&t9Qg{ACPsmSrDJ>B<-{YeS17J4UZNLD=%Sjw}nU;noa%+MQ+vZGE~$4Mf4MdX-fyTv5=JPmBTNHb)}=qk6-4idOJygAPMbB#SOa=l)|`ttfFiOM1>$fTKnRdtLwM)cL^!A|STF=5f<grL-5Jl++}8Kzn^vhi{H|1@4pl%U)Bk=q~o^1|-2xiMe5J;{{E#q?UBF0{Q)DP{CGE34mE)Zn=@?>EY2YN#{gd-xPcn_m-ML%GkeL8vO1?w_K?7d+j+~4AvRAE#O5T><%G22j(U`FHl2u!-|?p=u|1;)1-~)v6kaWK@8;zJ^s(*KzNtbtXqekC+A`--3GB&x#rIlwGMMssb$_Mw_de@^#C^@u6gukdlASH#BbLUs#y<DBsOHMB|Fo$W?ZBXzTlsZk&$HS)(I`-@rHY&zP`vO?Z=hh$W7?<ch=pRFlUmGW1hmBp-ao<x0@O<b=wP9*4Z-n+GAXtx(hI`5%ICZKyw|;Uj9n4T1;~M-e<yLzeWr%BNcN(2`oFmwIxkUUt;z-&Y|4XXpOi+WlCg-MbA{l%_SZ4ivv8ZE@CVJG(q|va94F7N8Ki?oeJNKBD*%EBQal+<vab{YS|whMBEe$PKBAl;#u_K)-(w8CdA|^2+N*|Sr@P;cf@~@)Z#fuu#EfFS}&z%<o+;WQhGAb>#$e`iN8&>5-CcuL`xDtaxNs!U$r(j62z0wM?V4uz?v(&bbK6Y>is?UO`t~jQ@|j|Abq#R17N)Ud2sPX>ySwbNq&X!1b&N`XiDR@7Kei);<d7pmC`C}Pt58$tvWYpS3<bZ8fcTlN#<D*&gM!5STS$AZNQVvsN+XN^sI)VL}2#e4G2H<cgf)$@+XDuaSpDN4|eU<PNh?~5(=Zlc0?XVZ0)9`8!#eAcx-0<GxW0aGX-6RB-*%fCP*9z;)jXSHj?GY|A{_W?7ORxg=FxF6zq}?wiA+=TTW*1D28emIqtXA6-;YkC9e}$OgOfi^X){!<_?-o7`?E06q>dYSW-$pgGH<4$&(QPXiBFFRgKT55H*ARl19vtetBdO8v8OpMQu@!Zzf7fwx=!np3gm>++*vdX)|Hvg>PUK_vk(#h8nP}B`zpnN$#*?1f}4tJ*3UbCexe>Gh&FsMqI8KVBZ(k$4bhDCqwMt$B_7PZ9XtReiGM=^8GT2Ye;r7JUIS{5|;vVl4ik~!Qy~9SqU`tE!GTB^*+hu31O(?L25S~A|Z8$5kP_xoU}2$U^Pe8N|n8gkd*-;USTgBXs9t?G(rpCniyNOldrA3VJhF?$<Pp|hXeK{+oMTK`dmle10=}p<k2FwGQiJSiic}Kq!mno+`8#L8Z3)E+7!8R$8ZRuIe|IgowhfEnTTGqh_+H<H3QCkySEFeep!ctM3Z}T+4e;>r;jwkS3K<0KNykPFukffO2^FzLPwrva+XIl0JC9hq4efZ4mb-|t$wqy(5aUr)vS&eZnn-z-*R_Ucxe8_#nCHK-;o#+X@JxMy|pR48`Ybd5FIESWcF9QH}^kpBz+s*E4()7oL>)+29Z)Jwh)WnUrV0@=UT!S<?nrVKe>U=A8W}>+y{hEzV@itOx|1um%3$v9r!?K%|$91Lfh?x#q=81z(2)M@E+&R<GZDle`<!<^Qj#!_EA{rC;*Lew_Z9@^oLs}Rh@GO%TrT53C~fK;N~D~OHqoY`|^*}=j|@Qs<}ABBV`D2<Ehm<;S~2Fw$Gkb4IF;N^9Gk5374{|w+XS(%>n%_{)CY$UCDPko=_>3JyN$wrR~VF*tGLH^JUDt`yQUpnQWG%7c7@MS+2GO|AFNwg*EpN<WT+<3U23(6P-tR0N1iHF06`9D~vnOS+z@Hs|lC?qdtn`!P3W^d!n<5+uKhWiY8+?cv{Pj6SPv$-*?m3Q<4dXCTBK7^J0F6*j;JZ;X=(-w!r%)Ep#R`SEO+5dDHewoyqmxuAK>s)4+gD!})K61o};Tuqat^aAd({2z4Ex5}hLq4gAf89jM@19>cpr-%HHjh!Pw_Zj5PsypKc!Xkr=V17@I;BEHPX5nS#v_N(3jeZLGu|AngIh0)o-L852CMU6v~4r%x;65YPK=hdr>gyJktI>w)b2&sANofut?Fq^Q2tB4o+6mIncl7H{%=U8km(r8_3wAn=%KD!?oxoZ`m7quWf+*DZhyR?Pw(yP>roo4-`z!;bz5X{aMVX_>we<ZA$fuSENXk0xYmW|u^!QH~Gscu9*#{fCNNlqCn;AHi#eOgt%J{B-35mA09fK*LVwWghXe^Y_uFoe&lh#lCE<y#>t6nlz@<;&8J8=Et-!7YPGBy{<M11iD1W*Vx6f5fQE@X`0$XE8vsr7~({75$Q0#Tw>jZ>84J_prhID!(x+Y@sY86F!dPJFkv6pfP&NHfrQhxrKeK!~XpqVg+aj8gwu0O(Bm(X#w>8R+RpP5Wb%X;w)VS%OQvBv@HlJwpF7Q=M!yOvNeehKrm#IVhzNqEM67{P!{dZsQTHJ*0_377A&$8E!9=Xf&V&+Fy^LNWqztnT*<wFlwHRovkz%&yCC#elQoj%Qg^I|<rWq)s!0a3_{8+0Q&<0~AJ=0C;10%<ia`(Np7n1uz&NUI69PHL#<a5^sCmvW^>l0ixqOW;d>Y~tj+U5_pM|P_nA%WzUPqdvBuvzC!JRd5r2VwFs<yZN0cyrC%(BHZRF^n}JL)Vj#7<zX7`1HF;=<M8;yn2&tEk+&KAPHzd!Mzu@LUBlenNe!QL}W&LRXpTO>>2js}=>=W$sw$#KM?XbR{-<audgd62iHFh$nsaYU9!~jgOd5sqZ=E1>_!FeXliMR%MZ%W3~<<d<xN4Y}$D0s@0*?du9z~(ny+nR0Xk?j?&P{ZpDT3NC1tg2Qb8#NsuM^Sz}E$Fqi*k6rig}V&#aGZyA5!Wo|<&1w))<43S+=EJ!qqz|i-*>olS2#S|;GE$gIW=4Mavz&f`}D9cXv0uxg}bf&s})=9mVIN!$c|5e1n9{$yO7pOixqf7T+AESa;)13SQx;jf*0gkg?yW3FC3(v<Pi7cCm6e%YV?x9LU9?av|Aqnz;LI|b04g)sy0SF$z7Z0?cs>SW)Ro3Gr7+^l9;5n7VP<nKV*r-Eu;c}#mN+V}PyuN?qh_{CP(FVbBU6D*C5r&w&1}qpsx>X_p*JT<9U#@f%2!=~KWMo?(PhcKbnjMbTKxlsbP6zu(#&R1hQVLC?feOgW<J5ubM0S}nevPeUDPW{CALV1^qTw4}RF07~fJ>}<=ud0P%u+2wE+-53pm?x&q8*)D`|`b;)(}oULH0^G6R3`w9Gpq28IfebGdY%QfUlPT!SFFjk}hv>cPX;drY(mD-UB2J26l>F(Y*<HD^4N#2CwH?t^olN9m28nbZKS^J4g8MIOk-!O0YXDrQDsM5%eWe*vN9i9?wDuM1ue(t1xa|I63x-5g-^_ZH<7jNcX9Dx_v&rMHc6yoX0KE+%_0-Mz)5xCG}g@sp<0NXJgB0UJ}M_Fax2vze~u}&?yFm95DBsL73=>b2cUH3Rf?=tK|O@#(6F0V)a9iv7Y)y?B#1JB&)Y?55(q5N7e}1VnJ9(QJC?()Si6nC9F4YfdiOM_Fr`_q<>|JRsSihGz^$A(cbUdv@cjRJDP2Bl0wQ#wF9#7rOUL(-H)})jRf!rTRWptr1wBD@DLf>nkjr{#M`%&N!}8q5eAr#L!wEc3OJf7a0?|6n%Qiy%>2x+<$}L@y~-jvI6Zn@4GdJ0T&@Si?mub<yp{~y=u!mDd)L=ibL}Kah0arM*MMq*gxgo-4Y^jXj@{(HB+6nxxr1E^e^{=_0`bw1gSD&Nh$|EBjvQo0-??x&cEzu22%dF!DiOK_X5Lgmgls5ichzgCY_ZtHar#y>UX8U#B0wkG)Y#_SZS?kC$b+XXito}I3>Uw8_VTJ*+w^%wwrPWm0jM<uEe2HXb*Lk^XD9XE$59OysQa2Q+0C{oTNVmUh5To!h*7DsEm1L>fxz6wV4(v`68(7x8s@+>tJpvmX|iO|WXxc33^mI!%U`~IdX?^$`Uq=F$J$*e0mjMf&$<5jrdmGJjIqI0$J3`X)82!5QzK~xgjR>MA$c~$856K-<Nq&t(55+)T#=)&vQg+a<QW5T(7fMAS<jlK@eR%<__kOye_>wp+wZ1dX6z^&fu!BsRl<1*d&J}+&SUm)bi)At5*;VISxHt&oCw$AvD7hR4QDHIrQHOcj7V}UEp=USX!hldH!O|_&*-i?`_8ZhoFpZ>D&(zN*n~oZCOn|k!dzv;Avm5Ra<%7iIndCfP2X6c%_2h&?3DY(L{T2H8F>Eq1gakIYN~%Jy%yfmT05y=2_yNMO{Ff$zAgk><4_O+ON*=4)gxlAkJ91o1QrtH4^4@f0K}+qyi2+PG<*WuB>gW#Kxa7V!!Ya)==Z|v&JQl+S;2_@13h7WaHchN{?JAhs|D65@d@~Yp%Ej5kO5kQHKmkNN-1TNJMAr0v@~a#8v+sX0{H^_0^6L&yB61PuH^Sz*^Y(_J<)eB_4}XIF*_NP`}C6aU)d8I*%R;X&`%waF&TX=_vZTKcHlw<5p0NnA{1SdSKmcglE~Foz159;PXvf_oCVLbAVVb#8Fn#bl499?ExPV4?Tf?%iUy9$1QrVuOEiFp=cA9P<n+^@C&E$(3KKktE|7@QrI<z~4v-2KP@RMsJQQ5<Jrgci7GMy;qJf13ia-=Kp+N-H7nx8dyX!Z@E=*{U@{!Wl;))6CLBLayFc+F;!^)YomK)%SfII=XNCd!=1g`VNY0KA1XaECN9iZ+!D%L|m0oTlVELcbvOVm*Dz=5m>k}N5MhP0lgJgk(F5up@>$FmHA2PAtD=_%tb6FDL=ULrQw<EJnsWg4siY5XYC;sgZnKyXp@u#2aP<98Ey6qP<lLoy9d1xN^cEHMsw*2Tg!RF<amZU|fOw`!AbZ;Et6iT4VFMia?eQiz=@S-+Fr+UfG}oQKVIs#hmtA1+0I46x_V(OgK(l}+-6Q@oPBaZ&wmHumOUI&?*~WsOK85#)EJoHQLyIBV-8UzfD5LkLCf%in4d6GraKml{D6Rd=ZpWW19=TtEUMzzdQ%Pyn)cNGv9kmd^d#X*#P7<{M5`+n2hbNJo9@VH=FAo}OKp$lTa~G`k<=VK064iH7ETt@7@m?c-K>>QEJ0noY-3*?t~%FzjGan^47&3B;#^Co(EU_4ttlZE+_Pw(FEiQ)07=zR<S?a$&4tYGE!DNEQf0{gg%|c*?MS@vTeNT$+WJP+enU2$2xGFGrwj?MQVgOBeG;5p|E)i1HUfQ96haFX70$Bm!|siQUl_m9lDW(^LKs^pWJ9C7hkQ{FRFY4@ht^i%0J7@z|FzP3z=CQ`=x>zX-{AR&lCkA7X#x^LqDIt+raeYngefzAYV{^=5Uqh-i<w)T(Oi<upsQRZNm-FnQo$;*s{M(5ZU0Hieg$jJ9+Ww=QdqZEGbEmfn5*PoH)+>ytB0`pQp=wel(~3@&UI>*MjB_qIBw>Jq<9gpSQQn8jF}#{x&I?xyi0@qPcb-q9D@H|4Y_G5PYam!}0{X640yj3r_f;-Wh4=J~+Z!P4ol2p%cJ@S%7@fZ$zT=MpKgo{LfxY>0R+E-I33JWd71IU5_zvq3?@7>M!M<x&A12=P!vT&~iodzS7c!ed1wRE;y??i`5+)_N?(;^l>gnZ)<$E@t2M<3It3fk~jGT$jhJh9$=zHMphu1`(q#67t|uvu?ofJn&q0AFpp|lu@qFOS^10+T4=9;}y4SiCNvkh{U{&S4nHoz&LPt7)To!eG0&V!^6O1gT(c6?Zj<YR|_tT&Vj=+m#>M=VW~y~qKS`YunPpQypRGL+NQOnwTiP1uX)3}#ftegsxax=Qmr`F)*%xrRS?Z&LpEPeuB{ZRTbHL!)uZZQ7IC8SY*z6yyl{ZkH5qc5MAgN%#!p4tJJZix1`3%0GeA%)C?KZHV3@%!gIUPP$jHzLz2M~PD&J0J(qF62MCHwVX#9`D1jAtANC_@jcpeH1A}}<81raVx00NSd#zY5ZZ9<rgN`nUtAtJqI8oh~2h-)wqL?tf_1!mSbs{_@kSa2ZM;UtabIv}efS%5T-#zIG<LK}*Xh)YMh@H`nZJa{TFj1U@@7Fci*5duWwpn<&1Km-O)g$o;)k3w;P!J-;q@VHzO_C5&$2p8s9d4R%_@q~Cfbg;CP8!?-OcProV0I?4rERV$lV)H&!Pl1jKEE<a+4=O<}3WVUi-a}vX({@)sz5GSIh3dZS`Bvic_0MxhT<fs^dU2`qAD^b*uK#LXb3WYkXZMwgnRu!0-b<VD@9;a_7v|%#=dE4-i=WS(aqSxBVyEizyE=CM(*D(nn%L`5`FXXiE@ryp^{2c4I%ae8wWluDU+UU?n&`-RxcV3GGUEGUBL3xFUb;4?u2fGyWW+;PWL8`O${43m69gp)BCnG5fglx12qy{ct6D|9h7(A+3nwTVi}Ibi$ToAq(zarikMsdrZH8DQ|Hw*wvQSF+p^YL?G+E64_>}KRFX*F$B0PbZp^v0edQtXWqknG*ia63$I+~3}1F>JZ?3mtq4R6{fs>b)Xu9|CV^j&N;So_?`XZ&*<(_I<4*EOtSOK;ElPsLY=?CKg2rr}SSrFY3kof)DJ9x9fUXzS=X8js#{X^Kk4H<O$-l2RdbUsw6tyBATNL8O5NWfCD`p@2mMXflBi0Rn_cgouR%2oM-NU=UFN1P1VUKobTm7(^gI1aROWY9L|3AVL8mJP6Rh;sIGO@R-1Wg#-xDgb2jo0fYu75erBn!5r{_1`-V*IB*ax5P2vtQ4S&x07yU&iwF<sF_F-KL7sx>uhMSi-|on)R#8(`sFc}QoUHh5mnq!(ocoOB&h4^Y&zx^vw^=9BVotq|-ZkhvwvitX`k*_j@75BpyFL9i=H^2$L1gDDDM{XSjpu1EW-7OYiySySwmkBC#=-h9T+oxN^6toS_4hKyJ7nHbd^(h_b~j7`^GHb}Q2c0(oY);fl+MoY+^MD&q>H^VqQ1ztn2l$7-RW7l<&CJfdd&hVh20eDXcE0%#OIpc@%w33FUE_ANRB1bUJvNFR0U=;GAULA7Ur6V*<y5smzRZXd#Bo#Qm$$uvM0~RvCm(hU^q4<bnvlofgvXpi6r4&(qrK9f@_mgDcgQ4yUkRs>@n4{Z^xx%Hzz`q2=zJ@28SBP<st-khs2@7?k*36{c<3qf>w5$pB+y^kziz9C3&7C6nIP^fk&jJcX^JO^P2rMHyY%#y973xLrZw=+;1d(HRX6lLsiqTt~n=hD;j_0t=ChBB9TV0xt&BRQOWW0VX~#hkiLly)*Y=C9a^znR?dS>af*}7WusGF(lP4GtstIiE$@EcRr2j|?_W<My^Lr@ID#A;sFsd{Lx1uWXOen}t?L6CFz}*sp+W|QQ}Ll<9TOe=*&re5s@zQq3cYakqwBizTik9e9F&ZS?pQ0gQfJo<UrgM|yaThBjEjkpUWG3?;?-)lm^S&oDIL!4H64(4RIOuv#e6*uyJtL=%>l8qX6>{8BE-ZCnbS(5m*_+}E<?Mzr{62Wq+m9xM^&%en3}2k%9`j*Wn(3ox|k17-Ee-L?YSn;U`#{3-RJEHQ#K6Ude^zqyI$+04W^GTIT*dirti(ehKFr#R;}D$Q);VoFt>f`+^K69q>|oF*L6HCWZmU$_b5^c_gnldX|MGc_xo^7HTv^xqp`7<N6v4q4dJ*(MZ}~K2ej28I^buTZXcftKB4zhn0GhvhJI+~fa$g7vYz(h?rNttcwr+d)~vr*kof#m1naD+A#>`|MRlJXm|C%igD-9SQbo|5qB|-A6#+5}ntLdCIF1AoEVzDkV_TPcxuJBumFV&E+LKyO^(dao<H=w?WI$HWQaKe0%&()siL~sl*+bi7=T*7m%nbH*-ORI0>X)fm7MAZ}Bv)TYX2FF-gGU1o2M-AgOdb*m64tyAhU#5_fFw12#TUX+5fv$?3FQPSn2ddxo6ZQKDg_g#xK5JO8XL#clX&0*lx}y=(lJkw(%_uAgdN0bG$0QqoT%7(4EHgOh`Wo!xJcl^vw%t8-1AI0@)2kDg;brw%exnQM2SQcT9HHF6G!O&qQyzc2_r*|QA7K@AccIQligo%u{tTX;=@903_$USX#e)-CqXXhF_J*(_cwt&V!P1P{F_|G<k_@c7*@Bc^qjdkxPcUw%4!c)+Db&URom5Dq2ZbEaR3Qb?0iln{F}%QWy@@w9RKlGH)^DtZ>c`8Ej1l6m8!3<Ps=tKO~a+~{-Twh$tU4t#K5217?~RFqAEtY8Y4Q<h$S_i7nTg8DM6G;2AhOHQo@?*sFW3|x|S6XC<p-4KmZsRl*!~Fc{mtnc^v0^<blc+OHTx}P%RBMD9$kBz!-vo0RaFB00?m1l((Ux8owya1Xa-2z4zzh%y@T!@4#+<HOWMFS%Z?~j|5cGuhO4+l#qIz<mf}9GBRkP*9C^AWWF<w<EN4xGxWsR{*XUmSN3*9UV2w*dKjtn6y}X4d0OL{<*~N;F*Uf~<?LGb0VEB$rMn+MNe+d^h7iDw*Z0?zoK+wewemkeEhINZqve%h|2qne!Y>9WM9|z+&r8|n`nYhQnc50VKLKM)MK^7&OK_%YG)SpoTMGeEHl8Vchg=Z3)J+|@%pNTI;TmBQzzGyiRFCx4_!Z#+=8msI>A+riTePPjNstPo#?zl7gO#}dHvm|aqMK&)QvVbnByTv*D0zl&>}%M$c+TaZz;z1<58bDk$X4pK9PNo@ngJdY*j-L;<fyBuJJ(eOzjVs}nG+%)0n(a2BXtSf{d_yFSbO?|8UJADT^PZ}F6%C2(GVRdQI(4{N`diCxNvTR4bZOFhTN!(d4#$Ysy^Bz-~*eX!Y2!1O%?8|HR~<!Q>(4rc3u)^dJi(G4K!uIS{8C})S#12mhLCE$Y9y>9k_-XpG)gVJ<^a1zCXFqO4le=b+d0F>%+~*7F<yFqjq70aE|n!I{yL<G9PxvvQtXP?_Q#;fFHS2kv$zHL#|ZWw)XFl+jI@w-7uSC^E1)!sefY6C)DoJ6db(R@Wf4$T2&Ks0|Ac~6MGL!q+PG8bz|h0T{r`#b=q)LXNVrz#=kA=C#;<6owxsfr&@r>hC2z1h9Sq<5G;At*`Q8z4dW1iJYy3K_rOghUu$2|3W$SY!KaT3E9Mlf{wwe|+;6`}nng_|KJqhn0#SLf^q0DnNKT09=s=pC=HosPGC?tGGUPsnG+!}r=+mbUAFNXPEQE@O!gj_df28<&ecGY5jbT)^ydT_H-Ngu?D$t^2eGziniX!K4_S@(%TuM~OoTx7^Nkb^OV^ZAtO(dJ@02z0dDT&=y%ZX0b51k+OeQfWmN--O0$Crx`hyjaBy7M+$Q3yK1krTp@WvWPZE_7<R>BEm{k!`;3AmLsbg;;;%P9Wm51e)fT2Cu^X$XzHTJ*5QQCS8ow7)W@XAMLSJXMt`d%LGn7QF^ILs_<K*=LAeum6&`@002V>5azSkBtZar9vG!N?F`}u%zt;TDb-@d9%g{t_ck2~Z%W70$tPpOqxUV4PDO}-lsy()5%Vx($7U0I0qQrd`j}>s6@gebnud67PylXt_d3iPeFe-jAtccKYtYQ%|CGY^E$om#T)_+#*IuybUdiuPzPPUm?Ro+ESU_Q2QE#%^&iVslq)_O^!@NntZpooH99wE*X91-hEQj60i+Ya76xF-%#<Ng5H>MP&oFOe~H)6+Zu~^9LvMV^|&SQsNnkWFRw{QBqkwU`fSnn#EB<Y-a1?Kn7g%o7c>irA};=&C%l1|6+^=Bfm?)I-{6&TogT<!_c9dxU%!bdslf~dO=*bK#HN6}PU-fHsOg9Sn!BSDl47|%Zn4f8*ccOpe7@uP$ZgeCW9+HsPR$>;S-rwNEG%9?TwBqSDU*TCVSwtlj|%s?Z6du}}!WJOZIx3n(%G{{N(aNm&=v(rt9C}bouWa-@=fwZq4lLE0Bt8?_t57i^uGpR~v9LYep1ZA*^h8||o*V4xJA<-K~H(>_Qzh|I=!U1902bo%I5BWU_VjPXRV{AB!9{eCOdxH&cTRVJajMNymEI}33#hBT2Xn=nW7$pQOEd18%Qk|N~OjRyhe^l@cGkr?N;HH!jye9>41$PoW0~oUkF;Zi0b+4E?yLMUp{h92xL#1BXx(Z_d&^+meQHJUJLZj$7>>cbO+2B)AqduqBUeUBn(mYL@Hojq0$#9MlTb7_i;ki8$QS0Cto6d_?PqhP&B9`eM-c`XE_yGY}40unygH8e#6_Gt7{+(Xb562o(wl~Qk^Jy(I=Y`yS7!<6#LFKxqrldHzpf3zK3kg)MW2T+!<TY|%Beq_Khq1%ML-c^1wX&CPole262Ke2)?BRoCLd4UtXc~GxD~ze-C<v3g=GF61-Wg<=kpx&XF^DZRzaWRgMwW@S4hYpu0XpNlT5L07QTF@fsVd1Z-hf#{m;^$G)|ga&knE3y)D%Kb?v^3%T~v;_G#}9e@wz8>-*rzw%}HGpT{!AxhDuz^g4o7XWYrEsj>^py9Er}SMh}er{`keAr20|uaH#f>4AzdI^`69EPxC&cWJ^ZVlCjuAjLpu)+9k>)L{SZstDR<R)Y*`JIqJ9ivl}3NEy_br1UuiXBmiky?aTa@Rh^#=EGF75vbh46L*r<IJ9P~L4md#`@_&}{CA^*x!;lzs$=*g>6LtRN`*Uo?lD4*6io$+D2J9AIJhHl&*L?Y^!Ge|&_$)@9>hMJY;Xf{Xw8+wy&W4Wqj)ZORmfg*r_k*c)E!yYOu^0Y9u_O5}RLsbL`6KD{Z2{C?dkq4Qb-+ydC{`tEawa|U2yLFA(0Nw@7BXSTY8!Ob{j}z;MkPA+;?cUbVFM}Cb4UftIZEf>8t6zqK?}b(F3uK=2lE*=W%^DfI|MkfCUM9Y#_Zug+_h&EngNUAmWK<o{`EZ?(1nD-J4LdZR4J2cSwK!K{yXMEVJ2{HECfw5wZKs86-4xqKHC&J%q*eVtV7SBw|5uyvt-APxOT3>5vHS|3N4P`Pi+v@XK7VSx7fd4;;d}1EL!H$`hHmIAMR4}`p!Q=jg?`p_7$wRY(t{NYfgPSCN~p>{*O?APg2pasWmpuomvZ8G^LvL=o{99d@zO_okhTY*60tuZT`{^H&u}TNwE!16Q3w%eXMDz<by&+pRnOczL?}P>D|L)i)ey%ih&>SQ(Il~j*&sDzd8)iW28nlNeTe>Wz6)s=1GkgZ+4J2oVhmGp>C{vPyoQA3f!EO#@#XHEf;0i2=;iWh=EJb9X)xOj)fvH(lz4?0wE7Ifs|@5B7+)};QCgQH`ng2*04_9`J7Zp{v@!HgKq~_VF7uT^H~1~%dJ?#y+5>B9|=&8F7Pf(j9bYY)lVMN49h?UWnEb69zH7d14Us~9;zHU$+)j$0R$zW11w2r6-xh4mTCc!Iy81Kw$xDDuFG*XhCO$dc=-;~tZPc@iOg*u_bPnd(S7FQEaKtneZ+E&Up{$U53G2CP#uk~t##dpZEwt9EFTbX61fjH08mCj`BUtZPO@22QY2?0D+-@ORGu{!Yb_kt@h$9n!hYn%7SYbPaWhh;4(#glLJo4?OdkaM#9H_8<Neu0u<9ILw8x}K+&~v)rirY9ddluh6O`VIB=^ytR?PDC51^il=^12x#HZ2@K#}e|dj3VOagezMdxh&|CV0|X@8EtU^Qq@A7U<%+17p%!(?OAT&;)9Ona_7}B7I+{t1>P+Ma<C_#yq8kEtpdPlnOUizR6Ull+vYbg=&AA$ToVP!BBFd2g16^$~?f;8smHbBJ_cLpI@UZ3n>Fes=TYX8$?^$?5kyl{TO(M^$XL?wpr-o8d|UvHWCGhPb^2{o!@dQnuD7@s=9m$<zg;3Z;rgSit)6P8!1e_E*V+_d?SKLOs3}=pf5YBW2@TqKz`E<)1#zIOS=P(r!SkXR#4utQxn3;6@4j|@IXlaQlKJ2^m_t^&|)D5u5tfL;NKQZmxA2ZJ}m_1T^MxHKKmc6aDq~(&;>_SvJODs9gwj60WoO*7{=uJ!PQhf$2Xpaw`Cn!Mh)0d+zdf@1#F<l5823NXfEb3PK_GD8w0U5W--eR6wm0CJEHTGZp9q&aL@L~)Pnj#=8Uai(X+{UJi~`~?*tMn9StZ^nkS4Af;O{zH0U>&Wnw<SDEPhYcCeF7H5`Eax$H;33=|#j!L0bT>f6f!LJ$#DDmFA-33cz<ZabJ4qB*@Y$#vbRgUSC@ZsGtxda$suq6O^!=zirHHZUp*CvstJ!5&1$u(x@~t9iMa;{z?Md~;u6#BBIC-eUhV?@+V^z<(0CpkLYywq~4&`bX00J)B8bp<;@8p(#!>(b=Ojw$5pst6b>JnBy%f#(0Wt&-=D6NUPipK>mi+89@Ri2wZj#>}xpy;!+k94+2nIp&$J4oX+RPIkj?DdcyKJs0<QeUeSA|<XF?d_<554J;}CX){L7)&wT&*-^Hvcj7pB~A!r|1=*SrU%aeRb039cG4(aB+*^RMCMkbSH-U0bLjeryUM*jmIQks>>acE|Gsw)nWe-<7zk1vd=?vmkRk!a-{N+Y;d5ahXMa9|c!Kx22v;)+hvA;-hpG4_Ec7BWx`lpYNZ4x&){80^w~5wd#|fUcOD_<bgRO7dK}RAOe$8=}r-JW>=uOiGBzp&^7aq`{<GTViuEmxt|z-u*sea2&IG+)&_BW6Tt_$K#H4c&DYEArEHc6az>DV;c9&XT{TY3|Z$X{r0QF>f;Wi4khqZ^}SwI^0IQ{t#=V&Cf4m5XGOsL0#l=c>8`$ADzpe}G^!{@#{I_{pg_yb)rc<3Vq{^(_}~&`mZ3BuDkQTmOjn<;%YXYB<l^H4300J;U%~?)TCI!1O?^pXIUM<|91sUp63^)2WbefYLbP0L+(O<bXTXeTG194=5*8GT-|MmZa|{C~5f&$0v1u5pd28#dIbn<F8cUMo5>W^6aRbVYv1YR-17zD{Ej3O%^IaSRs%q4_z%u%H8lbWLjL_&b5Y<yRmT~&Y3oII}sRE&1=6*n|jSKM@H}SOTYUp}7jr4*Ic9IIBr4vQ=AV9KS-$LaPhahP7koZB&ar^HqsexAg#kpr;g9c37HF`O;b3rvaObJgyK0NMb4l!WexN*)!R`9<24Xz5V94FQFP{Ckq1_@Vo?IU210}dmYG<jpX$tvBaj&lUqFkE$veBVGwak}Bjr8F!9tF{r;0ko^L6t@F`oVu9OyV)SGr_JhmzonPUv8j0@+yqPFt7Twl_acB@^9|;&#UFH2yc9s4{!eDwon^ZrrTKohAV%Dh5iPzS-sBx*okKO$Ta!=@NyU2o$K|1j4sE<hUc9^d8K2frR&!^xAF-ZB16=xmyT;Jr+wGh@o@svbX5)T{v-LwGj*#vRdNOJcSBHAEHsDS!x{stc$_n~kLMI}WSW3kjDo&1BK*-8+LTA?2;cywg$NNj_?{M`$V5_Ak3E0T66nF3oo0MK^-u0b9Lgs&Q&2@w1Fj|cmq1|<xH|mh^gAx{jdTIl`Mcd4#zLOVPZSaB<<wYBG;z(c%J$#8R3b3sU@wj!wCf@Hp$f^$6OAu8;`wyZk4+?$R*g9P31rpTooZ`A369}_?f^3`7E;^kJ^7iibbz}A&4+_RL&ny|BgYgyTX-|2BM?hmH4U$d!xpWHI@0S23vMcf-3<EYfLCXV-m*%n7fvOvkxB}TN<c%c;1PW!#P1I%1A)AJS`@9+!r27(9btr=R^DvmW*}?&;?S_L&!X$VsbZ!huXe_EPWJBgeG)Sb}dBG9tr2Lh~l1I4#X*ZdL?!ZedzR!q^o7UTT|E8>4Ed*w9;%De_20b)OvHw70`OH&%gdvK_f|kB!f0WRS<_E$35U(=<K0Gm|K`vXjipYmF!tiD*d8-%Ep2p?}^!!&8NOIvw6C(B2aq^~NF0L$ik2-J{&E_YG*ixjP?h{7=k_g`<D$x*Q(xIpC{z~m(H|N-U6JQTyv3%=fI}EvjbD+!%t~i2TQ&gqQsnG-1wp7;sQSKhmMvVca8FSpvJ_nxYH8^Z{YvajQ>0t#4^I%-3yE&!V@K6CId5u5oQA2JKF?tFyx@CqmpSuh-0y2W}6cVQmghBN$Z7u<>ha%j;{3PkSOLyEy>)9|bdZ#kLYseiLcIgRNv;Ez1)USIBUJ=u&*hzhpxUJ%xsTX%wp;)|-jUqP(S#!ltqK`XZn}AGsdTsSZ0MSEY5$T_<6(s8_`}Y`soA>(Duc0I5g)q_%LruEvcKPUe+AV?REhgbRBEc%Es^&jjX}zOujbMinuphC934VZLx@kpGu$M~-;lwd?(2G-?WivvHnMh3thVpEw4LO%~x~5i&gOhF<Kfp5U#N!jxP4n;P`t9$eB$P5Ca+l_0aKhkHOOf=ay{1tml9Vx8ux<|?T|?4bz~N!t?)T`EZeWnt&#=#Ok`*<%2v}3eyL>RzlOzCu|75Q^!Zr`A4SD^#Apn_p*g(9(7)6_oWyxImLP^WbYZZ~lp2?sopYkKpQO}757-rHU*u>qiVV5^Z@K82`6S$A1!*%I38(O}51Oi@NiXUQ*_(bPnB{<p<i1$1sUiv33IE@#IBRM;_%{gfR`}>{$wi*HoSRh**J@OSRa&zjdTff8k0yB1fu9P{H>`L1=RK%LA{q$&qNyEFA2d?~y)f*ed&OteiEtUP}c9Tf;aU?<%X#fXfEd(fjRIEQ2t*K-wYMfrDsj1FFOMJGJBe`l496&ADqa<$Y0}o`~+MMKV>2qvBJ!PWUsi#{DtU6z&ct4}2e}RK}FHVacmp{=wk2i^LBk9EaGhm7YcquqfNTJqf48>e=(0%$^y(IR?Xv)d}Py#%lroEAHnp510@*5GDzl)Uh?GR>FmRHgb(|NG&H&1JC6SB9PiUa)Es2so+QasIRs3W;mH+Cz#Y{_zFN^sR<W)6{L{`K9+(ya1DDY-CqaHN!To-!F=04_4b@&&`Od->qa>~0|aMxvEBUsDnu?n!ghSU4vgoC?v-E_ER|h$9IMCDgIvbYWe|PqE^UAM7?NVB=)G_)Joe#ZyYQ_kTV9@)jpP@;n47aCS6I0r}86l%;gk-d9&-4K8>Ywa%(kiv$>am-P#pA7~4#gIm8-6l^EQ1|aEK?g)95ZLg?{{LG<k274-dnd-VixujOnIN~t87GSuq`dq@SmquAsy0+ABT1u{m2t9(=nmGS8Tw||!Ms=BMaYUz@#SyYnz!g5L5Oc;x{$Mjd1{fT|v^Nt*k??^0lND8NrZ3s9B;~@&_i|jTJ~H90Rt4;1tpMm%KgrG{<ot>z&VuwQcqSEvCGP!9_ldCUj^zZB&g|<048VT?Fn<8s=r9Rrj_3z~W`$I_3}oZHKm!z|0H%x_v8_07Iy6r>1CBm(bwZWZt#e9a_gj@V{}J?F*qmAx1Zh7Ic@594O7QP;&QQ8olmH2a+xxtW$nzx1ZNUYOGA?;~<a>(_0C8=<`j4P>`TQs+MgSO7RVdhaY;UgZmq9|Qj&oXRO!}LLZF)+KTegorQ~~k*NQzqMJIt5Fq{Q%<&g+r2?oJd!_0tM^lY7re5Yth{2V8-63S}Jjw0#Cy0c>!qR)r;!M$Jx{hEwGd;d!KT9Bcg$a}vbc(xeDsq%24Nuai@4pCXnVNJN7B8VVW;LYzyupx)7D%a34F7Q~qV<gp3;^2TKCB&Vaqfjk`na7ICK#pChDa$#b~yy!lJaaLJoQDSaI^V}vnW-WE<iBQRo*VJD!n$l5v{t}+^91ggK`m-O>>`EzF9QO&Uctu1LtzEuNdkAmz-JLgp4gwQYFjahd|0>O3>=EkY4}U%s(;Na)Nl+9TZ3))Y><qs=R~aJ{CeI>fmz-@be8R1u3<PQIfVM2^aYph~Wv{)9K5BCom*j*+V@a5U>-B~p>SC+2S@YG0)y=eBf147Rk?AP*fm1oo<aJ02IofLgvs6-j3k(*GML3-{4105+qS0sxp=sn6B(%0P+X=d8_iAWyyDK8DJ%ZR5L3WDJlO~Yh<P?{NKqq~~I=Oq=_wu7^oK|7r6OTRbif+D)K(QJ|snAAb;MNq?B~c?~My#q!bN%*gBLDtEH@?7Fkr4d-BRZrg^<o`>;ltH`m8NX7T3yU2v>G{x?YV#sd|wxXvPAJW{0aL*g_b<luu|9~Bsq-d+#=Za3>Sl)1P*}kY>7dEK#UFzqBB#RC@R`sUhU>=Fa(lT$kKev(6!kPHn)0Ru&Tc@0AB6Mz_+8a>|Q8tDAI?pymNiq-Yc24MN}IBr?5R_1Fp7-KwJ&nB;W#ertPJ%*rmuOCA<ib$QSb)Ilm#87CfwPq|5%Ppb`9(ZArX!dbYF259TlkS1q^vaK*4miJAknBhmiNW`z0%`ouDyXLmszo?o8i>l_{)q|rfJA>e~qQr5~KKhG|~p(!nPz!uXbQ8u2oxZ9O?tLvJ|Sjv+GJZBLYv&gjys8|iX$hfhxOc=;02Rtur8+*SPuf^EGOH6I}P>6zVPTjqu(U)^&(XW=tmJHfGA}GUrg6o^zw8=TMS+fMk-`j?0mgw#c%I&ZuRF)5m0?J43q6fSJ4kS#?-ygBHi{2lJ=qZ-3H?hmcpJAcKI;Y))5-lJSIMzU*Ra|r<Oih<&#GohZbC_gN8iu}UO0)>lC6(tI5bz~F4g{O%+P2|b9WsKrWf7yPxq5=+BYym@F*o<{2;{nGBm1qdu8mxI$CHDnS&ZRo9MlUvX9#Xu`)sTB8069R@q9vRgZMH$16xkSg$|6dg7wDVyKRoBc5EevG-J;07xgdkn4ShQ<4%*1l5_B6K`qC=`SwDV+V_s~NX-hFx3#=br-<(cu8>Tqj*{OM;1vX-33_FuvNsf+i?;wz)~0_@Sx+qFZq5~4Wpp<L0?p{q4ep^B68PCBj7a`eQ=3>9ZDn~fF7(o)k%14-F*v$Ktaz02za~FPPho~Xj@2Vmfkw@nW+j70$+Ct7a0iLU)y#H?kddM8T#L6{4u;V47^5B531*L7?)xGPOE}I^cx;r`|91kc1_>Ha55Q5-C}HYp61rQZYo`lq)$Y2tDi!{uVA3MTMW^TN#-L*|kynXU;YA&?Zx=J9cx5RhQ*M-DdMnALgIR2J6RXFZOK@<VM_gYC1;xq<Z~8Z8A~iYKX`X0ZP4@(=HAAd?KxTt}pY)KHGC9hOsMKahBCJPdbO#{00yy}2D=+vba`=)RWpr}_CvR2wW*pH1Q)h72<4Q1ML%v7v{#ci3V5@kdnK39Ra1ay0a^f-4^SG(zvk9qiKgsDh60eyCDmX6c-^-eafn^UOk6SLisQ|Q$;PwEa-pw!PO<Q`S37)Xw^-%~5xeJ`G^;;jC8A4;jZ@DGl61Der1QOfAIGjBdq%fp;?iELZ>>SCJ`{rmB=B#3gt4dNzm58Qe%8|q$rxy9LOAyG;AIy>^YR>SWsKAk{cb|QDAP_R~e4DtBzJ5h152ahrYe1;yX^IhHi-K<=CmesvY<+%O<l`#z>+zQh&|F$b;B$V_%r&{|zq0yy9yWuKdB{|`DA|R~n%da<Wn^feiK&et;%aLis}qhyao8dkTQ&(+CZVi=IcG4DIbE@lM%tGQ3SH<oxnuHd$jDuU!w{_#+>~H$Y-<gD4d``_{X`D&pOxz6-X=)@uxLP#R4U`23f+quYJ(ke9s9M3@P!aOP=d>Rjo!hh+*<;?g$a^|V)+Ze-ZwlDu=l=MKxD}m_k}hU-Xt0XgvOZNTj^pNyN=`V=2Dc4RU6y<WZC)=q?DJG<~ktVnL+7@Uqt?QdL;S!u_UHJl%Bn-jNCrB7dqmv>!G<s4T)xW>ma*KO|!Z)nx#XMtx2`E47U&I{T%2N<^s7^+g5q|ByFaC6K~Gshk!WadIk2%gzp$-8JkQv#9$DM;WdTCsg$NmM2uOh=q`F!68*ulSkxcOif4@)m*`~EHI?lnY_S>(8{W~V;H1MDW=@4hiy&m>R7IK*YykuWcS~Kz_5P{Ly@5&=cQxT$3YTPc0_*rQs%D3VqeDN{N~D;id9KCC(AMcQVk=Hrkr*Elfj>5;wXb|!i3WJkl+;(VU1EN;W?WoOt!FwYp5JO*B<U6wZDR1kjigP>1TtxR)po1P;wHa8vhfW??%#LtIofhuERJpcYZC1os;OsmQN4Uzq9EOFVUf#(1kyh*fb0oFu?O<@6{v~M*%<}gPrza)gnd*3<%QyE3z)pgBI(<8ymnH7nBC`x@;9Oo)kB!qQ<7?Rb@iiUYF&{wu5=*<@o;eUdC<c1nHtVnN7#i30rWvnL?`(`N+s4cLK*^Y4E}3It(GXB)CcglIUZ3<QGn)&E4t|%`MjSD1Ti^fR#cEFJtlVAPYx{$`;n(I{*E+^<*Jl8Rdu$6;~q!G#%iTg&3H0#4wz%#@yJDG0!d5c8BHAL{9M5o(Zm2iZ*%k;ocVKwhyh79%fNega}lIn2!4UC1kRlL6^C+~G;Fx*q6kN@l(zE$i$d9%3q?BoD&iRKK+MUi{aYx8#`ZAV-B*Ea28T6MTlG5hs269Cp!s?7<%mIfHOb^0Ns{G$9>vkX39igO*s!H<;HyePIZDAE+U~!Wg#c`whdti?<%ObQnrQ&RAwxG<6~XMA!25np_B<ete)B8EoHt8Si;AOUx2kO(;5vrSB4|sWtDAjMtkbIjhvw#wyv7P+&5V}ThGW>T^F)N{6KZ*2bPTu$Y$f{Cnp=5wqt%D6tMyS=UWDPA=`gsUCC)GJg4tpFvHnm;aCeYRvVm$|m!1e)?PI|F*z(eG|B}H2CxZsFonl2TkZSAfZWn5a%M42gxiYjRZ^O()I=Kc0)c!jU=Ls6Q0;#o=)0tVV%{QF$`Ffy}RC|P2e{zL_NL5rRG-wv0==O$JJh-OmrWrbXUvpGM&a_=hPoF)*E+C`DG>6GsG@iB5hj<R$mDkV_&4#t(lu|DgWb7;a-W8pYNPHj#ovBt7icEJdDv=Ytx7<M0V+cebP4va?eUi41@&RbGM8Z`lk`fCrTY4aDZ$EFeWP!N-{Gt84CuTSN_blZZx0b$Qt;OyX9NGplzT0YM!jdDgtx}L>3qr51+WVLjn*Jzzh%G~_f)&%#&i$WbC%(u94hAr?eeG^e#a5#$bx7S}BoMtT?hMQYY1eSoMG4ojsN1fxM0eN0iW+p=mBYq{BDwp~4S}&kc@g_16tnstr=eXtnat|TIjO+{qdNC87-^80q|P2s<(+sC(S>xa8zW*l1kbge{of-$2h{vx#Cb9(GEdSYbcTJ9g|ZVCVKy}Bv4*3)DNFE^0rQ;7+c*CgJfY1`>45zdN-ejk{4{acM_#&JVXB><kD>t~$OFPYYC?PpI+nz4lEC`&<0&&kj_oupZ0pWy;km+c7a0qOBCG@Wr#SLl3^zPEkn-DY76W?7(jF{URN8sSK%(RzVWDHERE=zC+g@K3qt!qzK_!|kM=B086U<k5%-X^<u+TC{rR<wE6HA}en%fN?;$SmDAgX*j@k}&Eozh+4s=O*Q_<4#ZqNe9(x<wP6Ey7lEX_bfs-Nwbbx3lA=4gXGhHv;HL45b_a4UL&}-1J(B5CP(GKcD}swS%yAwu23SPNH*2GK2EMisD#4zT89Ma?WbdWd84f*?INjoSO0ZUD5Ec^0bZ0R3^z+z7lfc6q!aZ6o5h0MS|wlJZg)gDVFeh-^bq$d&G;8sL=Al!gu%T;jMRCVC3Ac7H^FKkO}P&N@CnkSL{S*)B)-m;QQ1%QKuk{0KngWqk>&rfTv=Nr-@Tw?X7Dms!Afi?uz>V7}_!WJpv)wyek!aC`k;0#s4r6QJWS>3zP3|SMKpbd)k}At>0$ITd9bCea>}?)JLA*Kie<g^_6`oH~a)8Z93&bBc5%w@65LxhP_`zVDKi4ixtozTvGE5OgM&#X?J1Usfmj|s`XE6&7_2x(&iKIvB>K1F1!RsfJF{{v@CnUvXUoutzx7kmHUYyk&kHr%eM^x`QhN<B<ey3r(HdM`ZuH0f!bUt-P_FR!2O>aX4l}diZLqzn7w>Va?2QRiL`7Y22xBq55x1h5AL=e^gmSiAwJip22i^Bu&~mvG{SCStf4U7^o4-JbWT^e9(}h_yE?#nm$qUPC@n9j{}U}FGsw{lz{TL+uNT<jzd<gdjhK4K{f6a__#0rTsq_qo?b$UGjQ`Q^h-|o5#3SZ24mDuF*|I=B!Mw>>X)rFh$m9o9JR8hR_F<w+;Nb@R*)iw>b(xJDgcBjuYee#m1O7&2+la+w6qqDP&6kh)=L<)lQN=DS6`JIzXLB=KK)v=A?P0Tzl_jLi(igwxe!NcuIeoEwarg1pOMN<q3*6<@R*0JI=31tM)sTh%zGs?)m%|PCHff%fDCA->ntTSJZz9ri56jA!tr`F@c;BIfLl!6a_N)F8$$j#DQG(BzOCcw3ny9F8p<nxYSA+JNYt%<|SKVq2m5Gzv3q$BM$_yfGGEURlW&a<0XKbs-`dw|q=WJ;^ph(w{`i<<9fehBBGX7DK7)Jn<WY~k+aT9$s#0TK-6}=}AS2Y$|_VU(GT6vC)zk2zJMYOQ@afQ`@OL6uREoGOL!q99)*<K^|q5L>45S%{})U9Du=?{>KFMH2!Q6f>=O)vL!NCg7mCU2P_ceem|Yaci{0D|_dp&Qo9&PE21Q|A?iYN#cFL^mm_LiPPF*ABKETt(I5_a|gA|Ng<#H6>7%&7=-Mg8oLJ-}VJPzIM0^hg)t26aH<C=<lQ^&=#j2v##>c)l0~V4DP1vd1Bz~Md~UwlpLMebD9SiWhE;@`a+;fs_;TBUd*rnb6a@qq5Tl5<h-M6d=OT7@Ds%X5kj`2K<2SbkogFFW<HS889T3}Op_2!()G94_PhO6Yv`9d6_i`#7L+a!)KI0z4SX4hZe>K`Jzx;)oq#L2f6@?Jb<;q*sAH+=O|K9G>cUnfyXj8f+aS!<)UY^`B>LE0M;6`F^=p48I1r4C!EyvQ8)UZXCMd`MmJq@u6cnReJ>}6<&4+Xii3n01BwU-pVoiM)_&P~kGxs%2v)RSU8Eo`0eee1LZ(K(hcIHhs3gI&;;d)F=c96^j`974aFUA5{h#m)FF1(Gld2QnY*}LHqx@+BtaxdAd6R%+;L7W+7UPG-g^xwA3aXJD=uH-}nY3$V1o{z`u`s52WvR}_o#G)55s%-g!66YDTC$`v5oL-`25A_W~vgzFRTz%ugFUA-uS^^Glh=fpC{MpS{pf-8EYIWUnU5b<EQX3*gY%C1@<q#=?Yf2c&GcWo}*<i%2+8S&EjVdfVhE?U9JA2@|F@0-(D)~_Q;8&pCSvpAAu4MpWFo(J{t>Nl59QH24V>Kd58@6C*#Il0GUmu7rB~s>tzj`fbuA}ALhHG_Coy8{CvD0=DHJTZqMXh+N+909;qC_eQkQqmUa~dzDIbB%OSBv%2Sl-_Is}g_pK)Dhvy$qk8V1D$)$E)xPKj^Vy;oe7MiA4iw3kQ&Pd_}fOFq6wwAY}dN;|r+6ZTE*lNsP-&nAF+43XvGdLBS@GpAjIQa;t6?UsQ5O6rSO%2iZKr#my5a#>tjx6H9A$hA{D(zLjloT@SU&i#Z?;xb5w-&~?Z-B%DOLhVw;65o(jU71>MOmMPkuE}4$4_F{JJfxk?XDUrI>BmMo`<iRY9<*+0cbl0}8sqf{&s{uzY3HC-noj3x3n<LP2W=KFYDzZ=cUO{eVGr!1ZK@^GuL=7^ou=|0}bEXz80m7Y7q`wbAPy?dt;tL-Q%<}Hw@ZLs~Q&+~+<FS152g@m6K;~8w>-n$i46e`V$w>R4NQ#hi?DSFX#-~PoqB|9CAJh}R1S!1EVxPR0*+W$GC>^@{C>rFu4=e1;y}G4(x&hkEj=KGZ7*aFn^p}GTBl7q)?F6cZ8g|$^DJTWjEO16PX7C+pyKJFh*)CH8xC|pPCbewA&=l(veql?+iUcC_j>sp?|6-s?^?H?b)fQL408(VE(DOZ?%@SH^1;tTjgFt_{MF`$l*}YE5(!OazGN`E#H*Z(ON&<LV&|Xw76*7W{Dh9>*P(mM7d$Wx`vSt8cL>j0rGAv+IL8ax))QUdXs0dFc{X_0|DdGG2JW2T}*nkYeqJH`V1sjyMsz-T!dG6Z~l~A9%7*mPnHTg0yRNVIPL`+dH2~OLrx&r4(o!g9VTtz(uk90uIKA>s^hBl+lH}D!uDAbA32|!OMHQ1(>0twKlUC|;x0iO90fIV9ee8P&Z3fhg2oB@;Y-T#=Wvk`m2lVW2D_050=8FwRWd-a1NM1y*C+BnX2iC!N~ZaSFXLOY+ISA;OuVE|_??+l4`IrX{#Nv3S+_)uA=(_e{ZbC}u;?AVpyT97uu%<z##D}p32PlKPGl2ZvYOMUqS)bwlS0@=Md;YYHxa;`CIu}m^n|1z>1q?ckP!A`<hosi5N3YVRNl=17_g9b-%P3<#8No<^p;M6;}Jye>8D+85;Lxj@$Gp0T`NH=E8)!;n~e)$b%6xm2+CiG~Q=wH+70<wM)!odkzGm!!5Y%Ejn+-=x{kWuoD2WCU)H?sv6{*IT-r~(WUtQ=?SrQ#h51_XTxwfznT&!ucYUJ?WSs;l26lXU-ozm`?mjoc9Gm=)dK|9V-F=zY{@HkCF5W(|l<E3Vm`YZVb-00@5#u=#?08v@cySTFPl?!q57!&FpyTTnOvPS7V9m-Kmak%SP*Q^P%$u)%j&9^1b}m*qa^TwjNPn`;E84AgmS7}A(a6efNE{1=kmMb{;M8}tI8KU{QBeUvr}QCi{SUf}kn;qoL3j_1FBXRO2lPz_I)aF1bh9a0aLH40M9!Ix0y$B7jCd6$`SSR#W0WqceDYjeb~oMF#3H6RIH`WG5yLxL^yWefJNyx9w=sl`fRtmkIgQukRky?Zaa1~&T?GR~SxoeN&7rX|S<6<~>)Nra<l!)~dOl}3tj>Vm2v`@%{spOFmjiyp;wQfOHIeuj(x7hYt;IzoXaJErzUh4?D(Q1PK?rv+<*72I}wL^#^|0+^T^J*_qe#46o9VAs_sLtfjT)t72T$#-<aphm0YM=ful#1rh0dJm5>#QcDcF+^6oV$1v`yZ@#x@xmEtBSJ=~DQ{32U01B(pNHYnl;fF#QHW>C_NRcvc1yR7F6($8i-7~n<H5&$^nO6%XQ2@r_&q<7$OShb-UOY=fh!A9i7vF9Dwd;ySG_Y`C*e}{*FZqg5hFCvAo-H&6@NkzWW_fRDH=sJYg~hxc$CzNp+U?&4jRE8If0%fG4#(l`bX0>Jq72+%o63Mq!rWTM6q4@&hEy6Pcp%<mH*>of?WBk`W7<-aAJ6rjR0z+>$U=q+3C3+O?-7jiyz#{<HM8Feca|pPxag3iEfh9hh1<wuO%a+YP)X6+5ZocZFSsrqF($pCvfiWym;Bk`;29k)v}#DWH{)_FsWq_n1xvsKkGPUHX{f|f1SakOS`&5)kb%vM*})EWUSoo<yl5U;Pg&AKVOs!)0!4=c?%R+`JGz`<+Id;s7VP6jheq5!)P8qhvHg!w_*~Qdqcxxf$w=jyH?Hv42N1cqoLj`#Cuz!eRi!L7@#&=avMfHLv#y84=aY4f)`nM^yi8nc{iW)qlq|&!o(ZUGcE)6%M|~)up;;zTa-IC@c?T#w2=vc@m1GPT=g3IPM8vp9`FDs7w7`8t8WbCpPQLE01ztpdc%*%xCvTi14I%WC}qM7->`|xkrHp<3@b9p(gV3uEEgEUh<leRh;B%$!QO{B7?hwVI$VX6*bH%WhokXW(&QZ?JMUDOYJ_#3&^-BW6j^GJBo?<v`D=5ds@~E)EWMytm1pGXH!Kf8T%7`H7I_7>@o6(8E5LMIze@m^&<@5KJ>6fzzya(={+&nSIJ$WE3@#K@5q3fiOt)l`F|^TP+hj3JK&??57Jzb~Db(pP?auKUb5UR{75~=ghW_S=l%J!0rc%zipEezI;TFj~t1HaF<`Eu_1kSA`c79o=mmxSZf*4Pu$)`MivI2P!zd@*Dfzw>8a07@T8BqG1*#SwvOx{xXafFbUvPPJV*1%(R9=dCdRW1nK)Nx#Te<YxLFEQq_<uVNML%Pkyr<asonfR8?glN)=<?@b;@&H!9ImvOr5i<~M#B@K$DX<RAt}0#cT&oUvRdi9AWG*grH2e&}tTlZ{7*C-K&qyf5_b|_JT2V;mgG_T%UTKe8f%OPAsdD@zN9yFcHdS?0KM+=6Apyd{HnhNTe%Kg=JPc-1#%AlTfMSENVPfy-td08sSLGhoLou7lIK!=0Zim8Ah=xlHTf6w$axOecz1scS2sCCOCP#z`C~*JtSw`lt4C@aIO$GIb7={B5Kny|y2bWy@8qhfS@~BtN0Ek&_Gl0xS-DT_ct<F)vh0X|M4R88wi8<w$U=9QUp;j-VZK)tO(2n&YCXgJ07>ETaCArvXhR}NBmH*Ho^9n~dZus<(KF;v-MYjC+;A_6zY1p=}=30>xXlq+%d;^?oLGiZd(pdmJq@>dkY0H`OQVtYCci9#m)-Y2`tk=kT0FENKuW?|E-U@B^9|BWz3j^<}S7D2lo$aUzw=lXO8KkE#B$mvCWFA$|ofX?b1q1r>@XY8zPW>3e7%3c!aD5_K1}-wrcu5TssKN9ADI(dXfs3_ZsH}o0o~a?TlMEc7YM!13b4sN)8mlP=bM1v?oEMZ$JKCns=X2CJwzt#{#JGWfVP9C7%>DjzWs`V-zBX_@cxe^X{FcwWXYyROpEIDUYaet!cM@W}iv|R5hKd>(f1Ed9V0FTlqcqUCg?XG$8<D?JmhnsU{A><Z1Xkq9a@<2`K}9VyZfm3k-90he5L=!L%&7wne|AIsGl&$?D2YSo;$a;MY)<%dT~y|Bp06(Y5cotF)#bU0W)+5-sc<0P?6zZ$NM)iC4S`hM^-7hHiL`6#lf?y9hFGwO74VceEf}Kw<A9>SI>8|9{))rSa3bi5FpvC-_0Ck0<PS@a5~EES$nOoJ%@2wWoa^?AHqPg-^c24ivbJim3hzh)%_>#G)vq3475>2G-VRtIt%40$j1lO)ulZaoU|>cD(yzmwwK}mqP7G{(F93*0!I1jp?_6^qzLaZR62pq+bV*wVrWJexSV@Vzyw**I@aPr1EuM9zDJy;gN6uVr%H>0(&)?UbXo;z8y@U`$U2GJHyLHi_maY#C>Z}HXtuVY$b0rL^XFKwDO|u2TOQq%c(bzGvv^kiq0b@@FQ6rtW*qt6l)ASFd8%mpBSslx~E2zlV@^y#9P~R&&hlsZ}crO%pe64e^CdXmSKzr}@_>^owhU*Skp6RXFSYW@ypdDOW{tPqJW=91keCoYL5o}?Fi-MVBD1%N<Ho=k&Dzsqsv`N8uDYtAjlMK29vgqGH0A9dlzQMYG?4u`K_#@Sr9dYz4g4B_ZgATvO`f@LinkaK?6?No9VOE&qGOOhFs~-roah>INZH{?~nBPfHaheMMnS(5}d_J@wL8@~5s=AkH?&2mulGeJT*|@=zg=m5ibqE056eJKWX(iyHnchBBXN?vHQ)ctX@At<$r+>1bXr#rc``~oyh%ZV%2N~Dd$_rkYg%vS4@Cu|&(1Mb++G!L`>`TclXE9fL_<U{1gQ-Fu#?%KS7i$s*&Vnpj`7g<7A!zGyv79H5rMiZjF`G3=9&w@`thm6&&MSOEjT|$ukesg3I9?+!Y|Ncn4~UOWNF@cMX`>cnBT>)n=(_7Y9IU)Y=Z6xI6UYL{(R#ph-j|y@@P0#+`=*~c5Qlgi<F@b?_-sZxoVk(y<n}QU@h~KiRZc;p?&FzA_}v`my!?u{9SwV@2!Xi|Up`>eCVSxUvu94!KmgqO>W|6+z}{c;A45Cco;Tj~lk$KmbT1rn1)YO$WL^Rx$-pTpNJU;bZ3d=DV77$-IMMi@$7<tT_pbq~%OYK|YrYaUk3lp&re7d;`D>vs1dDAUl;rR>p@-W$xdDqe-E>P<!}jY}dBq=Rq43mPG|nhG^C<~}vzjbLi2Uwu^-BX*tH=9Vq|@&|u;>p3MdA5BMw15x9!pr;{Zhn}oM1--oFdjlOj394=C9)O-GppHzMJ50etJIB0p!7G$si?)85_rJUhv!CF;@HbJs`%F?7KM`cnK2kmd8wLx)LR8U}ruLNdSR}3>FR(dHvo0th^gj>cwD&NT84?Q~arK`8=#xiJ+jchC!5b0P97EWd;>Qk(Rdc9Ux!;cpRr1x{waD+#|VGgSbQ=-(FmGSL&;_s=r3X>}+R(KwuRr0Eg6<#PYYTX@Qem;q5=;7<fNR1QJKmC_&OxXv9r&tBU2fOLZ5hr>N@1p(K(N9YA>d>nC7$8V604x7S=!x;nXFQ|~p<S?6Fzs*uRtMVnA_a?H$C$qgjsrW-C25-KArePZ$a8M_+hQh|@;y>W4kMGBB|IONmLY2CcH*l{y}D8_mdP?wXBR=_QeF{<LFTj^ARz0mx)O{<XO!(-X@%!BC;uFh>cm+Kv_<6fpy@QttgicOAz&2$+J6NAhT3O$4SQCqK<*PWE&XLy2s=E)24idy%lqAF0iN%7RDu%AH<_ETEVF+@w4O9>tNuI-pqt<sC4;H-695JsO>qVDMyVc5)$UEK;ilO|d2te(G2qzl5aZs5FChul+#n&E$~^BJHWZjVb$);x@>T1~}Dd#e9Ado}rm?WbL_Bci2gNAC#>j8Vb$1zPC-ZIHV(*TleXa}pibHGPDo9%{F_ON)3Wa3+Hcei9!w3(p21_+2P_+9>X$eIj*IrU30;y`qDaM7_gC2JFwWtW@rA4uq+1XO$&=Rjw9@)61Dt_e$m|_vQUA;7K@rlVh9-_qyAZ)Fl&oXScYTT<{FG$}C3uQEru|!i+@C5b=CsL5j;rvDry8hKVkL+ukqrWo8MvurfR=N%Rv)TcDRXF7WJ!a3oVL3)`%avt=kYD4NrCdbd9cNAW<=O$972jqd+I7nM}AcBYdp@|0J!Bdcy%=|bR_ZtpO^<iJTjtJVfrBc-s$fnZTKDGZp0{<~g7U+|Yx{qdS{uTZyNUN04RwIMp|4R9cb(1%Gy`)}VC5>Piz7?K|24Oi?S<=8QF!ZJvfWMU@4<%7FPY=Sz16Dz(Ru#JZq550?Umy#M*kGYn1QqbI(w>I$jjx2^)1C~|s1#LA$7SdN1MpFdvb6x_s*SDB|kZs>0Vs-sq8FAAn!AT&E6iremt`+h%HflIZ40RIt$TctoYGuGVo<?XakIAO`z5w%I+`VpNRMV>D<6cw2VBva5n0M^br_bh;@QvA)j0^NbJqRBdy;RUwX*Lx~V;<hDkTu(CeJJSD98RwJ=fT6e;p8cg(^;2Ii-SP5+PAB4!UOf$Z0QA)vX}r}cPkKu5X*qZZ?SwY)YQ$M^KmOVpRQl?Zmsa;wMwU2geoy43g@}KJHKN3f?cI3Q?eH-dTy7mu`VNQVDzvsOl+HfXG!sN)Xu%mb^Vl10OGyDK&cpgYXR*G6kypN(bmcZhL8UA(I%~pJr2tXLdbk16L<CKLsw3IvfQkJgHxNj5-4H~?Hwsx!D9FanLu({mvfKpaCcAAXn0Sh0d}DAc2zid0^XS-)Q0DZwz6FLrzcA$7E`kOkn0|vr4Z+Af1Wm0Qo2+{8n%1!+jh7XGW(77+yodSSwc+3df*pM8u+4}vfGcoxUv+Dz>CjeTDf%@DZAZ4NTG%$em2})XVlc4_8ere1Q!gKr+Vv0caxhe0Bz3!6&{B-X||j4(VkOI_q*dW9XM(JtD<mlJ+Tk${d(hYRl+ScCOCQs_=!!4<cbo<vVJAQK!?oIN|<b%Xmf(nDuM(NOY_tc-Qn0e_gq&~4HV}qndq2%>a}g`wcjw1Tk6LN?{{>9rakO1ijK$>;g^CwKVdf{r_uans~t)#*`C|PZIswpxLVZJ?V1$OXDWgZOFf||oZq?esSk>&vgHQb{NY@E7aECbQ`uI`CChswbgdox@eqxxv^%XPo@K4nq4pe05$hyEbi_f>JFVYyi*}$M1T4hJ>!kDyP>=}nsaD*(&RR<@e9^-TYu*<=$d1>g-vbjaW$aE*ow$@{W5Q$|HT4;bX#RF3NygXm<d2T?-)?B_b^Is8y*UXaEw;95m!Xd>T-ogWc$)-#gX#oZGR%^c>(23!8z7`gNK+dk?3jP{m)t~RX#?d4E>1D6Rj}Y3ACRR4Y7OJ$^{GuXpB#T@)>V8}OQbT!Zn0Qc1%;MX69XkHLI^jq8I*zE109sHiAG6jCCgR&QgXu@vO%bAAw+!sz$*trr($SwjN?+<mFt1d+sT^)#)WXCm<kQb(Oa6zARg0vCA3>PT4HH}raS}^q4vzg0t`s}NkFl#e+potZClGf5~d9W@dH<Q;NTu$aZhQ13@_4^zD`wT4;~D(Vh1!79CIK^Qy`?gL(CPLU5AS+*fGfct548G!+<xg_~S8z-da8>mBxLYxkfaM5c(QB^t^hc!?O$(Vd=F}{X{OdTVLQ%$y(8HZHvo%p1`mt8*A3%O8ZF;8$^<(>eEDBa|sG^GLT3l5Evm6$KoBsG=B8cTM#ZGvF3Ebtk=u`>0uaB#Y`gu{+QtO2Gk!u3hq47Venak^><GrnHv}!Zd_?Vt4BRN!CZM{=u;sP_B;<(3OVGlbhg1rzOAkL{S2KzbqQe1(;5Sc3kaGIQ}2u*Mu4&wUKHo-&<x_sU)dV4-};#!2$XAOz;UmA6(~i@Xen*CqGkx}qFCJ~yr?+4=gFtw4FSY@oJ04Bbmy=qjOg2RUjU&i;7B6G;)GKJW6C=u;1p*JcS;cvPT7PflJsS~V>pFW(ayju2Gw+n++fqAwbnwKChgaVb6uqsC3k`=o;7ahB8t-{rg&Lv+Awi4Jg%#wzeEcB>bh;)m?^Jie=w(KJZLxH7@V|G4{%i5iC|gWganeuzGqc!;r#OnnJIr^7c=R5X`uU;vB?IaC5%iWuu8z0W~iPyFy^E@Dh~&AF1ufwF)<C3FXbq7>8LW<F6j$6B?b)k#fw(R*F*#v<`cB2`xEJ(03SPGCrg{glcXgou#nT_qtGhjOUs7bDw>AEwc)E}IDW~M;h@eRVfP==uLYM?!WN~jvfT{hIz2llI@!4532A4OZ9WIm1cc41ETe<m5pLEiAb`QSh+|ek%WD-q7BAf5UvIt@oTBzeY}5d8hNvHidp`5UsZz|?LWMeM#FB$^O(V!bE!eF&;dm4j7<SE$Ec~}>4FzAJbNd@uh1v48Se(NBVtCn)I()@B<^am@jz_jBI0fKka#19W$Z1oiNQ(U-ns+0x0a%wA(XJh0P2=0z6wOfAAac?*D2(c<OhsP_-qDR(jo2Rkmy6Sq18uQ=D88t@_z(gy#$L*(Ypn+^O1$f3dTJP+XoU1x`}vW*f&)JFRKSY1@6(b#yWbE;SI7+>ys><9X%`nc3O*KUo33YA;B8nqdg`4^o~3~aD7Y2SHW~_9TJQ3;!GjDODo=P5nl<$*h&XvPIT*39hDCXk?+v$4x~NVuhFkgp)G#J(f8i0TpsFh7({&84?uxB#AQZ*=)486OWcqLupi<TCXsUnqK6$O!i~M1-Qq?xh23n`jzEQznR$c)A^bZ-sCxilj*HpLCLbQr~39|yHeda_yMrFOymRNY}h)S>(yb0|@r+A%hc`3@TFagrdel3&EFF%-!$!Q^g#R5gN_IDH)?kT?O7*!<##2iV4vj}9yorE1bsi}&<^Qi<=0tvEy-tGl!bQ<6m{X{~m4QJ@JpwlMM!soo-n$Ri`0+D3i>8-}DxhYELa7|MdT4V59wc<G1td9S^Z`B5yuMo$PHwVTGIvgQWjcH;?%k(TK#O4Yp4i9N0-va=WG#)SYmvY&9mj`n&{x*a|C$xS{l0rb2KOkM$WTDJwgH(l>Tz3C*x1gt&e8$ZeLr9>`VBr?+?R2}g=dj;tAp{BSTdih|AW7jgujE37V}rZ`U;B?i39UCp8LE(g^7M&Q*`*X0GYmH1n{R>vSHRI+Lb<Aww56Gl#@^zMIT2w?7Pcu~iLRTK)N^(5;xO4QVA#bc*NwDqeS$T)K9Ff_Wg;}5)K|{gJ56j45`vJLwm)&pV`f&1>4-IazWkqs3Tma}ac1H{n)T^0<GBO#+m|T?5zo816ASqg*8mKCb4=YQ;Y+(yXZ-@klXX^4@NkCBr*-4G7;sQq9W4?%uL@|rr=4g3X1u>d(-0IBkmLD^OAx30X?_}xGB88<ths49s^zU18qxEmJ3e|}7a|q|+%%<#+mi|s95J{V8CFHW<B(Z<d+gpYAZnZVHSqUE0Gi8>vz8GzK8!Jj3K!nYCxErL2C2-3lxEXfYT?1?E6ODgLy$;wvCJO7X=5e9rEYz41BRXb#$><)H^<R}2Wl5`Y48jwPqs+A76Cj1Me`PDf&mDq{yCN5z612Kn`9AhY&RK>S=>_u`>v$$GQ+^3K$$rxk5BJBR9@mgm?*Wq8brs(koX@x<}YRGY8#x&AFd85fh$;LsubJ>+NM%XLes4x$57?6q2Z7L^y+$ZBLHJ{6}erF`H0y_Ea4=*R3e5+F;bdHI&d6QLdQD)JL(+RoK|3`Oc;Jx0@{4o!}5ixNO4FUSEBxf1o`E83T&JN3dF%nHvnyj+Wh}c{~vKQHjKfP`0FjK_(kAd!)gHl00006fZ~7qE8WVSQc4-oy=h4u9h(3Dq5n_<aRjFXj0D;eKbW@NJJ<P||F>Un%D88(37`6JK6TsJuH|QTEZL?>Ww$b2LQUs`?3A<onA6nF&6F-u6F0I0O=d-ct!WRsRn<|L{$J4PI`^lk)x8Gcuhe=Wujz6qYhsn4*lDu^_S8@5_erl+6TZ&pp5HNKO=+KX3>o%wYKIf$roa(#KwT!-kqLyJ-^;0tf=Z+P@?a8~yr$2!^KY1_A^CQ(L&5Qc>38+<x^}v{uF0#N&hu%+x)MV4T6rsk1wkTV3Pm*;I;XC`VZYaO3@0M}PslpKzU}NB=JL;R`ng=^B2coE36^Z{>o=FK=|4|XfdiTf9yAp|ps9cWO$8PaqaWC5vu|tuzfN9VEJYH$Y%fa6kw32u5Dz$6U~pOPwVAT4xvo)OC;vcs5WWQZgDUU#XJyx}y)|Y3F~~%`Dz3+VskEFbw^+4BBoW8*HM9TscJ=8iL`uh<>YaFkg|_~KyKjZu6A{#j^r|wo?>9?+tLw|T?_vhNZxOL7?S&t;=1$sve=J^jhtv?mG+^+jZ-97Thg@~FX&KxvbnEu<duy!@K4>yQ#ZfsRfdm{51QJMK00$T(4;V0UI0|Us0g3|+L>O>5A`@*A={D^`P@%ZZf9g$X1PD05L2)~Q573vcde^v@O(M@F^X7lA*PMU4y9k4UZzKEM?%QuCag27aQ>fgzx9`E1I8PisW!|lv)a$GGoizxw3W0K`F4kY^zG?olz6$V}@_eqE?z6M|ElXevbeB|gS++XZ`#p|SBoY7BY>6(8_YFJ2+)OH1aSpmjrc9a0S1Ghuk`whRPL$pODq9bVS}ErpEZ#xTj$u1|X;DpGV=u$zfZ15}`705gyvaB8kGxz}&i|+HcqflvXG<JsC#Tbg%&zV|7ind0u}=-cNl)~b0mlOm5yt@x2~**_)qbh-VirvOykR1B_4f7SxBFm3nLoD-a&P0}KhtY2zgyp(Icr|Y!tcoX`;Tbb#udJtfimiQQrX7K&3T>SgeD{3?|XXx+@tZRCsE2f238^y8CAU29GOrkzpQoAk)H4~e1;MI_fA1U>ln6EPzc|96qft`@Ob^xmHcG+F<yt|OzF~aJ9fLP{o1#6OkIQ`QOu&Ga6_{)7s?`g(iDc9yqr@E@wF;ACBJ|!E;5s#M-*!62SLz^pL0*Y)h$D2_aa_tmY_>Q=65oY{4-po&mTq>>pjQweoa=KZ)>%ADTXjfc~i9xDO*DxXK^YZ5U0H&IlQ;fsQACw*I+)@9%bD1C5~z9<kTTwW8L=L9rZwBo&Nqyo`fBA@3esHo1nwLP>-s{y{-2lD>FX`moD#4$^GhVu)02{@LRvOx|X%=KK@tC>YDEPkS+HFZseO&!cE;*Xu+#ga#daTl0P(=`SSPRB>(S_BFU(u;2<e?Lkg`blkKf;W}Hf>{O;QdsnnVsIi>1tM;GZ2=3}*JF7ndlzpHKxw_j6F*G<05m`ZUaXi)?Tv)@w=AG&**Bi(n8n?Vkj_;?#WBFTxeN_ZnQbGa>sv7RtMcwoR(JkOJ$%Z2xmcwm8IB3XD)A>)JinkJ2ASws;awSlAvkrg2yiHgLOOeBOG3;`)2#!249L`3j%o{QMp#Y&rXk()$GOUepqkx?;1;$pGd1A-tvPXh%E4iB1P0(g>z7zKcuBT_enC4x|)QsQtpoQs5u1Slg!PzVc(5FAnms@O|JIz$^~WITw;BP6@D(uLz9q3(ntx=OHAFxVv`BBs_E0cl`7C^EH1p^#D;p9k_l9=tI=AdlCHb@6?7x9(|xcve(^f+)48j~F5GqP>0w5{wg?;u|p*lpuWAo=A9O2EyutL9oGJg+LmfjwQy;bh%`5q)hRFVpNZ(kd(1e4Jv?)DW9~sSjYy5nDXL?5uRL$6$bNAmX76uQYj^9qPajg8X%$w7RaNckcUGX1x<q7NQEwOqm#*@lMg1sWrE^;<Ar#EVL-S*3~U-$03$W@bxODO<!#H5Phoo!$^Pm-WuJYyC;ZxJTHXX(dy5gF=<{da)EB~KXQ$5jJr-H+=6;=Wb9TL~F{~P?Fh`ER=YDIIX?7I1Z(-8}UFE%%DiX=l2ig5Pe*aQ4+o;XDXHb<J5N+)Kv$p=N%<1aWEU`uIgxj-Zt#y)rr3^^#nHuI>DPM9+$ytMX!l`KlP~>mG8jx`!f{YN2e~~wN@4TB67fC|bcR#}6=#NA^LRsyOK#IS1$v^vkscZS;wouPP`Gm4^{QMtjR_7E7JojxPHLGxQ@pboMzSK{3nW;qLCJLR|IwVMU=|bFdzb0~bt%}D}0jc<A>%k}rkiUr2XQ*!C__6ChZ~NTa-uKkiZL4lOU#G9SP1gYD{=e?C-z#r-tFycMzkG>1J7HS$h9u<&?(2Z~cJD)7wNn)QW*tmKYC{4`xNH~R!vSAzI@<b^xQS%augxq2Wi+Zxd_;<L>!8Ub)=K3)B(wGB5b?)+)2Xxek9m7@cYoWeF=US+k1u;nTg8Ix(9}J;+e8s58XPhaw=zrC@#`wP_0`pt6Nm23-TJ|eG<yeZsH|GT%9<S>L>2GBLO5-Ei9{>hY^7g+O?55Dr~y}#g<X`gjl8{;U?C5s!C4!fXrp6cy^+<SSaGo=O|+pp6cmMsf`TqhBVE(KQQpLDGk(V_sXtRL^}Sx*erVmdaKE)F{N7suU*%R!)wa$QhYm98Wg;$lcoEnl7U^EY)-^HN=l1%seG_#HIl1C>BW~TD;elNJOsd|l4)^IMY}UI?)49Uyp8adL>8;x@D|{<Cju(_hbJxgBa+pgG*FqXiQYczgkD*g;_D<KtBhLO5vcvA)maE{)SDhkFYF4CR95qcXGSiVsl?m(!17V9KkymMpOv-pw!R6<A6GmFU8*n&xM8M#Uw>N*2E_>MbD$EILu><k+Hl*jCgSnfDUq1hRj?-I;fU>t6Hi9SpqUxv4w(s@ZSJ&DaWZE1L2xO{M{au2R26;VSuWwN)|6ua}QrrWC51*|<aN$0GOCh@}jWFvmH`8X-%=Hl~TMGJIy>gxTKR<kI6~b;C)o0b^h~SObq^!)A#R4i*-~H^{@~*;_t3qmJ-uBnsj={c^6Ck@Ye`n4$_I?7>+DeoF2_g@y4J|Nq`Hm4F_~L~pMgb<6AP}iM+kU13AdtYLREX=8^{I0w=V$K(6wdB<;d2k4_IKgcz)*!?V2BY7;-Mv4;mX2^i}1JO?g_;y50SRcu%9|^?XP{)M<*bME|v)f=CW+NpFV7iAvfRmn7+Hlo~*#U7C;#&4Ew6^xnIctnli)zAh63t-NN&?E$6>|%?vfSlN;2<5Az+5zqza9fVTA8w+TSN1I1xL0uv3OvU^nr*FAUed%RCIA^hd-&Rc!*AZgAo8!yvm*=`+*bl-c&k~({hQt7AZv{!n&KQl-{hc2ZAGw%7{oqs*z+|FO7%r<*t%}njN_qxQ&r6fpb5avrrjawZsVoVJ<d&2z$Jz@6CWv_H|{{DA)y;tSy&F0OR`$K<F28Sa%UtT~eIcyB_4RVoi-$9d$gwEJ<c}~4Z$V`qWK+!h`ZU=_0qTd!$CT<ehH)j6TBa)Z>O6{k{tP#@9+D)XP-m<u9H%d1bOWaNBrm613S$8|qW-pg??|)%)<4mo~!FJvXnS024sv0sc=$=E(<l1y4P7XrNSC1?Yx4mCnMBD21+Vq^JtM)?$LT+DvhLL^XZ+?-SVRoWSMm0YPtW-4NLQnX3HB^3)1;m>CB-LClmgqHAuqkZZD)nyis}?ot(tm<3agdpDrnNbJSb49hw_cTLuOrMhRi==eHO*G7Sa!%rTtxZlx+V*eg>d2|EYV1MO-1TgMZ4!7xBGJUy2r_`Eo(CenfhkEXa}lzE&TH*dFR~^uwg$76pB`y|4Ab4Au@S*&f&ZEK75X}%YMySU|4N{fq?`h-W=+$J#1yqh3@h}r`o*QF87%qugCu0J12iG-La<z$v{s{+k2GZjj%|H<9Bu65B*iS-!!)#XURy2b~iAZw3^K;gNdFc5FkKa*6Wfx=<L6lGTh3K>F#cRbg^LDgsh1XDJMow=#MCDcG1wdhAayiCt^}^10w^%MhpxK2f`s^JdgABHh~Y7R;hFaF8l|ZDKxA_sk`N(U^`6!L6DL^TkV(PaQf44pa*6HQEU^JIV4?*b|*aPS)P0CJ*O!fSN2);S~&ErDoQ}iQJB)&E;DWFCJ2=%^+O3V7ish-`LU)~$SA4zub-5dnSyvJLyz#0Y7vx9EQ4SuBw0jGF%&6_7!l*sW1V>5gilONP%zeg?l))W!@$5`kZ3Q261NZ9;$+{huZt{izQmuC$x@u@@|Q3qB|TLO5rT~5M1o4Pu&{t2yD}L}tRN9rHC;8muO?rjUD_q}iMWu^=dopkMFh@GjcAV+EEO!@>uuX(k%T6r>PbC>9~w_zeRCs|pr}cVhEz!okOt5lV5LgQ6H&k<M9YwdgJpn}L`z&{>dG!{wb?b+izVVApvcBTA*Bb|Yy5)`QX2ZSwRk~<RteXm5o6<{;{p^F&y(On8THd;bx=@2$3M-y8v<8VCTr>P7^`ReuXEWwlD|h<ju)gJ7+h9*%(W@BCSr7f#D2VBxv(EeNW|xvu0j$+@j(!a7r0v0y9YaaP_ueyQhHaK_#k;7$<c9GJPC405*Ee7Bo=CRWtOP172=?9P-umMCL0u^_XLYYtwJnN)2OzAI3{p}PU<59G=Xs0ui!iu2?o(7*EL~66gM9vL7J;l6*nGTwD$CYk(xnLKBU=&rOQP@QRJx3<*i(oj>HAyl9Gbdv%<(oLSiLG^pt=!3lo^c#*(?&M2Tm!*=$yJCN?IXMQNimVWBb#s!KDD4G_)NJuS;vt)n(lgjUk97&{fwh6MFM<4Kv)gN1>juc(MxR2fjFjHU6}Y&M%mBXe~Z5@A3z;Muc_LmU*_4-RB0iDH?sJQiM57;1vUVV2$rrqozsB!BmqSgD!At9tE_k5jUBxC6p0?I{CG>2=gtCA9H=q-PK$USJo8YW`<kkM)Mr&PJ#CF_CGlV;h?gi$$Wf)|yB59-WK~&Lh$^1TRq;)N4bvbt}@y$OulAE=zOST-I9|>~f*lJdRcP3_{T{NMee`wP2ZhbTW_$=5Ra}7aR_VZ2icHq)a8)RJkq`pR_Oppi6a>`GB71Y38gQgOJi^4mw+3_Sq2-j{;A8;sv)F9D0zn<RcJ1Xhomn3S5>BjZ0OeASIYMZJ8KcNZ;1zY)oJpA-xJ>ATc}+4kkjv+3UvzD)bO!0tH;zTx;;L5vc*9(;cj`m@=ho3MX=PMTLqNA*$*{%eRw*1ZzRB<uQ#aI6NH-@$nowD?WHOHY(&~L-o>ku!u5QB!(S2*;b>D+khnII$=U|0kTkmA~D1Up5!EFrHa~X)d`}Yac{g5J~^?&iLR3y5QF%v-EScq7kQDb(}@zKHqs$EG9FB#!J!!$DS?U6K?cX-AOfQxXN1ah%{gVLv8nqbO3(4aL6K4H3H2#xC}>*R2LmC4136OC#-P<8Y)QnWB$7g6aUvumK^m4pL<4s^olf#b#22+2(O#5pM0$zZ<=M{KPA9EOy0LZ@=LMXIGlMU=m!(e~EaC-E8wJH&vBAtxtY8j@!xWM`$x*e{C_EsQGA)gRMf4!!JE&YLf@RQPAtr`;fZ?QwO%W6&jvlf{%?>?|BE=^oQbdg_B7-7A%LtAPmIH->0Yz+TEcu8V8WuD%BSes?L;H;)AeJdh%yg~CV-QE$P|%7P5mt;DOfbO0*0OXQV5B1@*S>ctFrem>aL6Db8!LlIA_GS!al|61b<vg$5HVUPC^W3a7@KQdsBkrzye>5>Bs)~4hUvgyh_L|zlNd5493YrYZgP?jW@Sp2%f+&)Jc{Vejg80MQ~VZsSEiJa9-JU%x_KZP;)UGgdq5CGA8AG9Xg-0V1Zf66pkr0T(&@a$C|oqE%+of~1GR01kzm<C7zOeIX)?H6F3vVc3c+kVnQ=Q5?CM60vD4|KI;`Emq^6Meh!;AKLLnGPDcDpATErYMKzp5}0ul+D)*cELp)PYG47#{-Y%Q^qAEUcF_E-@O5E&r>z!4KT5En2c6d?qNlL!VyrgQLK`|XR1&Bn6H$kmkaU+d;g?srUGY9>@otsJ}*?S86lBb3&NZfCiDBM-dJ-p;`&b}%xsx)G@A+-YT(VOyBJo8;Y$q0{FgvdyT3wmDL$3IKp00JAUv92yc1<l%TU98dH-@jjHnNL9>EMYKRE7@Q(`1{!LNQGjFs00a;K003;2FNgQu_CY_^L}=&c!oxHIKcpyjDlLuV#K7!wfNtGGH>-_z{m;e5F=OZ$E<aT<BbYcM7BHSwrR}VAjfNpl_)OV}^9GC-uX!-NikTl+iPR`WIsRqB1arJ%CN$6*p~d>5a>ud$c|zs5NDbW7;||*K$oJ;+C$teRCl8f?N`J#TrST5b4*}xrf-~u%;<@K<s8%~A>A9@K9U8`%?Oo`dE?1~Q3R&FH5`)=tqgte0bx}j~Ygd_0u3@TTbgqnor2jgP?Ksb`<ggu-Y`(9JQ|cKwEJn1bUke@rg!g(jyVROz2m=GJr{0Sn;C+4{RQG&qaU2*tC#RDSxe2ZpkVRmQgfyH3`ME9$4#kZi1Yj5qfA-^`2@M3;Q^zF0{`FI~xj#|~SbbJtkp@Fx1eNQgs6Zx$M`$+i(Qp&KH%vD@5G&i<-|-%-9fRgzQK`sg)NoMFL>1viw)LPtF|2wKY8gurzSaJnuk_fN3uhKVB}5xQX-)xtgyk@-5dhB5LXw7xh-U6upDWT|*lMb?lx9Yel0LB4IGEeGIHHei9J7Ktt5km{)4{LKz9~OaAo?Vwx$iQ&OnN1~RAC!IDsn_(HA|5{b)<3942f$vYhsu=mrt&&X5{n}*-0C8zD&erGG*ys%l(skmx6pJ4Sf4{=HSaGZtA$<{v*+Nr{z$(8g!|_?YsTCfjk%Y5ai3bYwKiHB-(KoPlmLbDny<rfz+~IJ1>bwGy{i|{8=lU@bVq@zrfRH2h&_#CcGXsUDb?$T2OJNW9`392tHRe>j4#XNhlW^aKe4q4E6yC0EBxKM^ztk@leMQioPeo<2VVu+1T@@aFjYG1&Pfq!lv^?Kr-vgRI3TGX&|uL<~+a+I+o@}3C`o~-v+0&fG6z%eE2QC2QyWIaQCrrl1+p+Zw9ScH@a3#Nh|%sfc50PtL;<6K34g0Y#G6#kM}BbE~eiT<73;%%S!P@LManvqrG%l4dMC1OQY1#dQ8_r>6RQ~4+tkll(c8M{T#)Ooy|Q3Gduo<Wg&2F@{hp$5rV{HO6M<Y@gTVc!nrhgc<okcb&qdH9Q&T|zIK;XRDfJy%T(G{pj+vTU(k3_3mOB<eA{UnNm=gk<w*R1&izq^d%PSXkx(sh(Fufs?ik(iJENc`b)1f!MY?<D1mqhc@6^fE{?CX0PflyD$V6a+i8BP<zS{U>D;ohtsZ9J?UJfB_uhIL4AxB*;Hl56BjOXBy1aqQBr6%NmgZN?g{N>_(d@Z`lwpojG8(z;Qngh^8@vBdTKEhq|JRO{{VWAx5i8=G>&@y@hxqi|9Nmw>QrUMAkR27nPQ4(g!V8~JR!B)Kdoou(Lxq=ge$>t&LL7ONF|2>!~I#R6_v5T5laWo${8b5?@Cv*c7JmEF!D8rhLx{LZd>wP20Qx_uso<t*6a+MEPb<~3?o)E}%4(k>t=)!6W)n-7zTu_%5h4Fu%`0=GA!b?12JXiXNHHn@XJS71euMRlHT*tiu9ZrJ-8UE0i(Y=+Z`+uSPgHO?M*!B8J!KRjuzFaO&-Wqmc{bio$Yv*qV!(sCAexP}#;Tk~7ff`?-fWB&BcDlzCq(J+O>Ys*6Y=qXO5v02fy%)q$!G6yr51gbSuaK$B@yac{tWN|@@oMhjsGTSj?BTq*=!t9Kg;aqPBI^%!JSS|^_(NXK?hxrT{>A{VcF4u#UwXbDx|pg93&ayFs_4>MRrk8^42J=QxCCk_b$r$RF>THcz*PUNKIpd{bf{2I3F(H2Hid1$xYra)t?j^3PXZJcj!}=Nu9>`6sWNORYCw@zMzRU}sP+Xudm)1?>*t@_;u9%<A`V%4QiPylbTBKsz`ahi$mI)Bw?^A|=)LYbMSXmSbOydn2AT#U*nnbnQ;QPZiMOt$+Zcg&2Rz%9?$AJ*-D7u!ZOcJr3XvrY(F=l=QKK25_o2Gk9;3*JxbRSvD6J!qi;P6nyib1uVZdwHJf3FpPMT6UV%Xndz~;Ohe2L4xLn@}_C@R`m;;qJcc-d?Frd;~#wHs;=9{&DqduF)AwIU+=P>YCY&3{~6@#!b&s&>_Q>(&8lvr%3&S1S)OX#gMhZRYZ2!gbGD=lG)DyraZ=K0vU!kM!$QmI;<?0hLXoxS#W6KPT%9c{sLzxD(wcO#}Hc1Bg}0p=5t|=D?tDYJZ-!1Z=$;%t)4cx=(yOaw-!++7IcO2?wKSc~Q!k(}|`=f1_YgLR(uEYyec%?8t<z!Spbw)Cu}5^>jNm{k_Ye7hQ<0oPd?A37Ae#x6RoDO#hK}t(g{)*=P*$h5nLyR4?Up=~;pffCGQnn8n2UN}zM|*%jKjU<y!HzW`#*1KpKcx6Rb6S5O?C%BO||rVMd!y-y~)k_&X>3<S`}$3CXlNcm_>T89OV5c5zS9g<z5>Odov5(^V9t@bRc6Tb{2>{PN5kk1EUCN8X}y+?uXrV+sh6y<e^&3K07s}H@2NfZw~n5|k^$JXhA*?;~HooS#Ulg=7Yu5+{wj6FKT`k)H5r0D~v|8&DI)%<aTs7Ua-Y3Ag;4Z0Sy`!m}$(%{izSl|nh!CEu_>b2*<CEb;hP|;xxAy?`!^82YU$)~sxD;y0Q)x3I52~wm2x+J4<3XNsqm!33Kk~Jy43(CFB;sjgoR7?FnEZJl)J-iZsVLMlsYTx3#5<OF3<6d$|`&k`zt;w0A`N$X0XY;5l?`W&i<&|%ScjYq-h=18u&?Im5MI6U8S8OA(pf)WIYvrz-$d93^A@fBikyb2)T}O9TGz^Jh+!T{r0!<v9)uU^egZJ|?+`N#fm~s0Nf}d9KkD;k;MQ;Yn$N#Z_h-MODf0n)`9r)2z8-idcfXIF;+_DYBX9hDoDB|)Vqqv3HP53xAZt-5iOJk^Abp!p^1YuBJp;^_}=3W7uxABVbK>H8U_M?5UcnF~7cDcBVJV}5mVTu1or$`@+DKewgJV*i2PUhz%Gp`c3?%>b^f?-PzuBWtzSe6a)EsbxU7jH?(kP_Op|6J{I&#=M19~DzFIy}eR-5P^HDi&@+NE3*gyGqn2m)up5+??ouD^xsr4116}Q+Q@p<u63J4)JrXaFN&SAr^f6ggz)M>L8(bde`{;u`I1-er@D0u%J@)KK0w>0;_?27q*4eE4K7Hthb|8m%tqu{LH)=^;$8v!G2;2Tvb+d#~~v7+Z(>3&)z}raM9hp{XwxW%9i0Vb68~kubIn~EdCht5*@ywwZvd_gS_D1XZ1*QHgw`$1^SX;VMJ$9bwa;-a=qN4=q&xJ_=QYQ?V+2vUHKecuF3mxm-l=sAKQ&C8%>_S&)Nk$;j5?&2^!vVt<X*GYGz}c)3yt04)7Ly(M#fb5wr&~+VkSk4+5m=eq=+?iP?mC1<IcD<tu<SIl4UUCx#237|2yb&L&Xg<OD@7t=fNt5wIz?x3qU-rXcG&NO&0|GR{$+K@684cx58K1|3E3=Ui3{3nO|TDkK2WCGkumOv6WnNklg!%0y2reGN7bRybJPL=?Svpa_%WD(f|Lpa(B#YQTio<uM9k5!&85J^W)ZN!}?x8CC(mks+xO#3_4mMlnDS0=-Eop|mEK+z&)X*`<%mV82!9R0$2i5IdjY7k=?uof|_aXR3*46NC;`z2?jRAP*)t#VN}(1R^2(RS<)UG#zyv1{E#1$DYn&0i=Q>{RmR=Exbh#sJRT#v+1<nh6#iJ|CZ4TzbKrpf+dX8w^EIRpbdedraxeMU>|xvq8DdtBJ!tjg8S``q$dw+K|D8qo}{nXpZWyLbKD0tq^?qX+*osRx@j@fWG4V11@)x(3~W8|C-{N}-eYxqIXn~kOvp5-kYnV5a2Tqj^NR<J$@Sg_-{0TVe7BU6AVZhelm<o6EQ<`36ia-yjFd%#SSuRfi_Y=)u*Wh8FtH)xksQz|N0tdvfVq`;G<~I*syYx>HQ2wBmKFcKIIncM*|j<w*Bcl?1moC%IL~>3nyId&Yf(z7BBt4hwN2XrkfR)hE;2|@(jg*h7EPSr$p-)G4cjvzul^z$kkM-ahENnlG!Wu9{?kgv{Q{p!8_tXSqYO6Cw`jJ6Q;%bR5*N%}gl!gU3}S1l@efo`A$O^rl%nE^*yx+15<N+i!1-aj6n?sM5!ZKV-Q^@SK){+78+V<U`nB-&aA5<*<Wp%USj-7Q#ojr8n+g?fnd;4=m^||?P{MYp6V1P&C?;PvJ)X>NzL2(wpcxVaHQP2VTUXI;NrAe=xP8pUGbL?Vu}w?6t!8t5ZCX7QmKY<wG4}%1<pAbq0Y1+O31j4`EoPr3j?A@tUo~X~+$rRaTzTbFIJ|4-&@G^e4jrApt{?s7;gd|nrXJ?n)6MmY!1*fvlXiYbugT8fT@kJS$YxpxZNPDm{1M;0GN>nrJ??((7*do;6GG75T}OB2H}fw|E_B9_Ux{!~f_*bk7o;T8@S_n6-I8g6ktHlbA2Gm)m~<j~nJbSd61Wg|+5q2NF={|Gj&5ik(IFBH=4S>6=rRhtz676@@AIgQ9o}mNBygvzL^@rZ+#}`%0NH8*oWsBJHZBQJA?Mg+(SUmEj{f$_d=Xw>fnwfZCnM4=|Eqj1rXH1Qt|tRVeWF>ixY4W4^B~V5pY9&6`nxv5*fb8wx667|kY>ww)Tw<CNiI(04yUF9mCT?YqbB&f*vyf21_u5_<t+EtK?DlK2n15vg%Y^7pn&+O_8_owfw+CCiQ1fxXy9l)596tuZ3?04<yHshNYs}};T?r`b@q;QqF9GQ?e7c174%WoT!W;6m{AA&ExITSR_8k3fAGF&;aaK6J4+MuTC9?K0#8d2BuqgE4}$hc0A<`*L}H&a6YrGv!o}dGIU?wRlumG2n@S1rIRHL^?;~~~HZDm*VNrzcTUS^Im5a>l;O1(OHB6Y5ZzXtf2n!YZFY%(YXd5zRiWTe7-$|Z?ksCE9P{glqshy}iMOGt(r?^H|0_Xnoc@SbtOI6Dfh)0IVm8UHtL^hDS_4tHwSq`FsL<`UQ^K74T0s3gRULauUTHJc(vtQS+ppGj<kDm=0`2X1b`~nU6XDpxu>v*N}YdUz2DITt=a<#L5%!UZSSu{c=g;Y<l*p^jWXq>?_FkQ#SYoa}QqmbMOyh9;|7|7Dz=-Lmil;SgN0X2GHU_QpMX!)?Iq!u|0HS5$)f<i*KEM{IMwKYt^`|22gPt~&ipBx~q<EeG?&{b4<1w%~#K!W9gJ~Uirrw}6Q*VE+MG|>$jPngdH?NMvA-BMhW&~E12a%PzaG^7FyY{A2yu9}Kel=KFZK$L%Vom1W21^DW&iKax1y0<v-x0TfyqM-^&LP=jF|A6qRiCB!|!-51MV8!#m!Uoj%y~A3n5e~H9IxaP_P8(0U>?GGp)e12qm}%ygpGi|AVa1K?y^z!(yU&?(`vaO>m^BlwJFb`%M{lKebOo<D)0F4?2vPwKNACY0mKLME9Es<Je*I{OjXbQD@slwECQw=Cu*OaSMG?N<IZ0F8|D9Zk=t;{FLVTS$_*q0W7L2m&>)q6UL3J=w2~_w1t+p{GWy8RZjBZ%BX%BOC@%nrg#cY3n`dAP$x$c^#_wsx=?$;j1Sm9i(W#;&7EM5Xbu9<(b*2!DukotBX^Ax?d?6n@EQ<CMi0p@upwz%;9s|tF#!ufV(Y@r0dz5V2^NP(fjl#KQZYKpYEjm#6@)ng-~no)>>3wkk-e;FFv3%>6W)_Xy~192ljdYei>MHdct$yo!Dlo|EhuA`Fcln6f5Kig(|>8cKvKhZr1Uq5%Dd!HsBg!B!G%vpQDg)*wFzNH0<MCQ=N{s8yM(V{(B(Oh7(?-R-lH0g_-i7^cl9LC8IMF+ZK0djK(4zEI%r;}3;tJ)tuO<WXtKD)pXo|`TQ3=A#@cr$_X+B5%6945vhh*OW@1H})ajh1hPs6h=|_<_(&f)&<OsiXBE6eW1xYM}7@Wr9?ein~)nr3_G90%QOQgl&fo{8G-=!W46^1Zh4_W4z$j72^oUdkfIwU3|vm)EWhQ%0veVL|c6{QvYHJ<vB+h4O>%5Z??DwEF{)T`|%bY?%Nd{NQ6*zENq?zv(gAn4baza^;AX-B&i8~B&09WC4JfLA7Ec%;%B|D6;Y??$N`JZ%^iS5=GH@**gZjIZvVpfTjbp+*@PDY^JC}=FM<9D4vP?a#vZVyf=aE*dpWoc-hVpwmh`Y99I9MYKZ~ox&Hh$C#%_rw$kl{?BeIa}Q{G!V8?T(!(c|$KCz+}aI~jhJMe#mbqmTbp7S#{(G=`2{qbb3(K-dySS~3=zbqsgvg8#r>B8NfdLI?7!CiuN`2x8hFLJg^0Q{jh;C6&n1sD_=}z}V1d?e&OW2O-30Dny;VeLn+GRM(d0`|S&?%g*!CPx`B8B>YW?Bdir}(WsA>LU4WGrbF~_*Kxuo44Q3BXpVC7zmlDI;9UG+&Pj;RL~&!x9_=|!C0weAI&t7rfcvJm%+I^b4p_5;<l0f{fd=9U_>x7g6D6AV+f#G#C3ojj+V5yAz31Q4XhoB<j%4CFwO<i>*0Rs^&W?nLNSVjiDKX3eD*_Mc79U@vHz9(XMRiMg2ZtGAw9GDxjOiQnkb$<*rCuJksv2*i?k3?;MF<@wwhFNKq7uJk$oD5-TGuUz4N$8B3q(#GT~!q~V+dNTxr8@dd4gGeL#d^UJ3Gw3SR2oxxAt<A-U?Vrvj33>$y9qd%f6XM81#N@!Is_mWy=EV&lX^zw0?tWIlN|P^68ntT=f5w&Fb4jMvNu^v=jjL8VMJSwLeR0Uk6=9ei0%^V=R(g1uz>#g`O+H+5rhZdI&h0ducLm<+JrjUbus@FgoYNO}Q2);=x0a%aC$UKtsbY!YM@Bg7Q2f2?+V~xT&HdrXk=RY7I|qpg0reUUHx!XZ~OBi)75~i88z~Bk5WdcRr)5)X6hWhF;ba;AAJX%}gxqG0<s{UX#y{TEl~p<N)-)FkkT+S#;MTGC-u?GyTyyZJnk6;9H(LH#k%&D|($F1p`Y|8uDGPA6-tj_~+P#+7Y+e)Gw}!rn6cY`Z6R$TqB=g8nj<q8ItMsr%TW<K5F~}{W**f5-bOv(<jLmu~XWX^k5f#XwK?F&Jtl%nV8~hS55O28dkC};kVKUc1*AqI=U^}b0=_cn{z)gKC(!#wsqqlL1GFIM1#Xx0KO1+7>z#yVVS9|uS=fxL)Vd%YWe$XxuDqUVbqS9SQLvghWUKF&5ECqEOiaQBsRHp8Ed7Tf2K!klWw3k6n;~|5f6t<ls~1Qo^a?9{@YlymN(n3seOu#<)jJB2`FtR>~V-%h|9YDvSX63)p<|_(5|n3>7CNN>rqhm<MD_2+AO>cCQ4nnc@DsoeZ-HRrG8C|*&?1-hzuLlX*A^mTJ%C_k>k<=+s#`qyT!aLNvtWgKrmIy)!1Qz0c+l!1n<!$Ns&Py7(lKB<8*!9jiqdd!@mwDa#V1K%mS}QkT*Iz(-<Ia+Jh%9)&PjT7FsQm-Vk>VDEFh|U4ZX=j^*ogHfYeXzUmb<@TOCS?9ZqX(%F5^D-MQU1fJ<j<RZCtM}o6r0QnLrHt0IoZ1qSxr%>8jB$<<wO)*Y`sFcP*GlzxLnX%v84-FxMS;Z}cJFL^aJVrzAk&Mn91{Sm#+1DT@ysSJOd<0e*m9;~{^H2VL{JmJ-+YF?_^B7XGfqGZuz(#a+V?i$1RB1^xeF|A&mKVP~!hzOjQP(bJbU+l%I%Co791sZ2dKJG&G%Ie$>kZJY!P<#h0Yqr3%R?nJa1Ez_8L7sbn5z_R->YQ!#bL7ut?2O-TuXi(i)cfNneuzI3RsK}+9VQ79k`mF@W5x1U0_0S2hnx~bK4YqAxF3^$h3s+;_0SiRd4v2N`HhKHyts4hI6~&Nb@GkMC)nOoG^gR5ouLd3CBvPrp}x+NYu}q@(7lwoq;rhH|T`am6ejU1L5C?6PGPP>y-sYMVS#qb-4&2C~~i(m-F*(v8PL^_XwTR{o&YC0xe$~_%)U_>^;iUcm#aSa-9%U8IL#u^EHbJ00}MezY0xvg|^C1pqjAPe}C~3z&#|k$;x!ahd;t(5DR6&eS8ihl6EPR--p<sxPO5b`f(lv1Mke5W?5;>ORHUievyqIfEjA&ueTbX1&3hcWPe1tffT6rCkY*Au#SGTOimQ0)>WL!khcZ)v>*MYR?r8DkvAy<Cf!5on5{@yD6U3@2b9_xmYK2+$1Kr~z4Sx`X8-6zFqbL@DxSfY`Sld#ZZVu9Tl9Hn>B5Fs{qvdm=WlN@`(d-aSE4bLx0g5sAO!q5D>d|(W~6#QTggmS4f%mR+cco<Wr<rVI;@;)P+kA1KYo9k!R&OElY&B;nZ~g};68^M)3wqgRNsE1MEYO3KHkH_jWf%&eo7tGgtyPF@SvkjHXb<7$%Furvziz>dJco@^%sQDC;w8mEFTOS*(Iq{haMg%wpN)!s3@s7n(~lRA6R#{rRrK*a3pL8Ad1J8Z=7Ao1+{zEh#?xjbe6Nqf=+==QQXczJ_Bli+=DNG6S7E%!imRLf2ASNET0e`HX8nOK@54a@xfm%u2ztPHUN)Ngor?uBluQiT8ev8(`8&@W|>Gd@+f+uuB%gWv~<D_FQhGa@RH7hWbK{Abz3xvbI9poW+P9fC>IJ)X+|D#MZz5lX$bG>C~4b<imV_F$uWLAUji}R)t^Wj-2#t<e3+28t4Iwu&0}bMm|bPUN)OOZpE;nxHK3C8lR)f<UP<ai{Y#^*DBMpQh+v_5nQsGi41LMbPC%ik3r<7^6!qeE1TD#55+}hjTC7zERc@ThthJUvi5HQE8ry&tlnN})xt@%6q`L3KW}5*1rvNI3fjuE52~YA>!Ck`(2^50EEa)(Xy97BExo75Jlyx#5JgFu#h{GV23%0G5O7v~@!XSJg0<wyO&#gR*z3FtiV_2*80b5Z-Dm6o?NhA~5Po~NSWT`mnUPCEGt>X0-tV1gJZy~|YPWU3`KL*`rZ|a3_#LuE8Z0?SJ8J6?ti1Ubl>H=`Qm5BPalFCZ0ctaE*PefS`J*Uo{j#^(>CM)$Z?9d)j<1i=0^<kuaQ!}zZx0^t5Ht4%m3p@M*jTU(qI&D&`f4lf<R7G0UktRwk@e43U!WY}RFV_w*8Ti3f8a++0oZ!!lZ94=?HI$~M-9Qh3TPc|mRctKB8S*K|2<vqrn4H8&h;}$MQ^hDg<0Q;LqQAm@-s~N_^2(d%fhOt7E3xS>V6y5WeT8UfRH;LQi<UZxCbSkb^R(n>PgSeLeU2aJ;|PNT<QZ$8wGQ4dUZrZ(ejHXKRSl7#)mH-Rdga`dF#?b`kX07?0?hhH>2y0+yJ~vw2s*B(PNM|JB{gpdCE>y#aOQ35%zUj5_-et@kXe8-Zc42=-EIzSy16|nzR;d!S9}lS$s=Wpkya5-Z8fONE53hnOX~(xx=LbfYr@xa>Ke@2Ur$2VB$hNqm+n7@6I{<}^9e2bpi|#9L!eIq6&;qrgW2vs=yUZhg?q1LplT^Fio3L4ZIOFhM|R(?-E%7dY5iy6<KXaQ13Hky>BigpEPjqT2s-f!S7vAksQT&?V4M1{xJu*pb*_F}aI)anPVf-yI2YSlaSlaEQ?r)6Ua|FB-A^8J8)>R<HtuZNF1&%+iAA&(we;W_An2+j_cU@a%0MFSGr2M8JRiTwPkAv!;`m}m1kfdR5-9=<^XQDD5Sl$EcbVI#ap#J04g$o7ExzF0ox|}>G>-XZPf<`!fbz)QtVh-U|7d|VGsYBZ17ep^uVnJ;Tp;T>A;ux;GHHS&`j0$WK?z{Y*4b?NHH#A<wC_L|3r>s3deu2JyY6S*3n9bfE{r@wP{O?gFPA<J#&c*|GQY+?jq2{E({G}%KXTTI6rFt=tcdo?S%D-xuobT7>~C<Vqzlj*cPu1j&mV)F<iIvy6=a^_serwRdSLUIsd9BqB@%=eu3UIgQA}o^cUMs6leG*)h$)d_Xu8zf5gG%GD-KPVfOvI1Q%6Nz9g4au8YPKDOSWQ4^gQ3Gk#GOk>n@1N!ZRicT^07nJmAOJ*DWs_S$`k2)%77Yk;6Da@Ong60EqPUP=MDja;&X+f@~GZWDLOs18Yn>WAoJz<oAzNfeE<N*(&{=`TaPPa8yF&q+=3?o%-l`o1qjCZg+X^UOe=AUq_e!S!fF;3!CII!>IiSrlDQKops;ba^o{`(iCf8B&j-mcAc*^sY!9t?DYpjZ@UT~%)~G>WZxi;tnXhMdalksd(fL7#v|}fcEQt%=<XlI$iC$;CoXPHFekkvdRQ!abMZ|ce&)$|2T#uR72(5%EEQ5@-b;KLht6oxMbc0!7FFfwv+sWJz9U5riS~RisR2BEts3UijgksXSQ22%oDakBe-!j~Gx4@`Hh7uzHC&w51e?3$Xm5I}{yqQ>6^tFH;lrUDK)8el9Nkzl{=#Wq2;DLR6v`6de;duH!!V-<B`wO5&m~|$#fCEL|1|Nj?}ON!RKn=?3oQ*OSh^W#=&TNgiN!4^)dVm=v+2)(ZVpzj%4o4vrihkKl&JV_{gNrhB);SJQ);Tr!p9=3O8px87`yz`7(@kT7DUfqRVpbz9Q4R!zUCQbE4vG(NqN;L$sp3j4h6USQdjjny?>{PDK!Ld5z(@Cgmh5Uf$&XsicQyul5gj+U0O3w75`y)7kK{_Rd1o-VddnfhAWkCG}L`YVw$8C+<_7Wgyq6Y?g?AguK~%qJkX8+_7Y5<v#hF;SpgpFHR?<QWf-ohKN{SJdSSe3G?j?mL%+W(PY5?Nx@U+a@9s(0S5MHc<SOyvTv)&y(;~L;B?sujsFn`XZOVnFC$Mynd~F)|)ajq`s`Du)he!aOR?XdXY&Wc(`8#?NR!Mx<$n-Z^jPUzP*1=x9o8E~Skc_1D(ua+#^9iRK3<bn416Mpn#BhtoLIIxxOOO-IVl^5H^y1<~WfyO}bTTe!xFiR`gL$9G1wBtz38CWyU_$O99?s9{g8QHG_$IWR%?TO`+>M+J9SySj_yDt%bC;P)ToFdCZ7Bf&mX%3Si~l<h3WFznXBG0|G|$c!fD*4#!vg`HSyM!b{Lilw1OIJE=;w&^6w&s=4R8k8f-!$?YAD2-M=_fmrm5v1s!MJ4@l!2kv@k#$xfsEZg1-suSZ_sFm3}k6%J4ln@MEsmBx?WaRp@UfqLETe#BF~(azfN$#qFK8RVva@CNJg{4;TWeRO52Awc>hHz_jCC_z(A3)9JjlVziA{DjmM%LF7WpOg}gocQk|$0h&>f-7+LldOY)e46?ic+%h@yZXl%cuA05^c}N0jrA7Us$L759l`3Ka;HD{)v%L0W0<hl*H{#ph_8=X<yUV|H-g}*uzGI-j_7O%&sW61_8KJn)@CylK(BQzl%y%U%=U=4wTsa7FO7JdTCfVDr34YZie_R^7;{jbrc0X9m+rq_K+xogKWw=$(-CEpo%8)ue7SP07hirhaKI)icXNeZ08c;Jv3omSPSv347phYat6?6h%dxU}6sN@RWPvNb7+ku1efiVMTtC)}KL!LL<*wM6ziWx+WKsf}x1hknd@b_7^Jv_inYE$+3x-`X5&3Q<C6iT&)=n%S^d*mTklI3<LdW>t$EMw6&bGL1uyp+-Zx#i%~FZAkLEvxu=30|rI4%c_TlLGGDMtPbzu1lJ)t3Ek{Wgrd|5MxI{9sVm!Jm%by=u4;w+?7z^ycQE5_36|_3BfBOX7i%><2aV_C;jK&_1%!%9m<OQHx~$^v*LL3KdN)@(5}RrSFKPi7x%K8cl&IwmB}e5jC-kCq~t}^Cs|B8mpUnQf86pB5XoTdY4^>iXmNiP+gbiU(J(+5f4p}cJ2eW|YC<|7k!6lW>Rs&QQaRZ5vVm8@K>FyNE`p+t<b2jv0T1A)hFxuiw!`YythTK<9MWxDnzv=r(uU|ZcW*GXp=nYtgc3hc$+sm=wli*LtLc?<EA?}fwT*Zec2QQ)nz6gBwGq)B1Utf+m%sCsA4wDqj-_thKQQ3dV`8wyD+La_C%H|kEL`tffKzrjhwU@5Bc}=)3RCb@*Mo_|>#22SR=bvf%A3fu)Mf{8@1mfFfACm;wug_&R%ijj7feB9kGn3nS&XJRzj+jN#zCxZEDTOG1hw5=j_#Ri;J^fz25Ctz-T!-6@tsB4@<4h>l2O1wxG?0{=FaJKeT$y<SCuX~NsO@t7sVCU(^TYUR^8zkIa!ZxaKU2YFjMr<%+911enbp*SwO@A!g4Y=$VEW_@_@v~6R_GxAZT!j%Cu#8hEHpDN%aP+QNn%ip6G*=-xd?*O{_xIcii;5!GrleiLI(JQVT$s$_+eD$jXFG;zZhFIB)h9>jE(z=hDWkETEBu@<lP#Z=ok>T}DUM9cYcpU8(Ecy3~nX_P}g{yIL@Xj+pxx{Zvz<%+Z(});NHCEBi~N<dLk2533;r&C40dSx5Qd!lb=&(o_ctAJFAif5+lBznmhL;13i_IKq60j{S#pWo|_9z@6<?@WgTAFMaf0+JWw+S-|O)2L>myp4ZqYl@Jj&WrF(btbT~iIf*(Z(gqU0>`bCJ6jrmjYoBXA;?>312zZLWsIQnaA_HvoK7VdPQUx_}ic{_`(?|r3WPO|Yf8XX98nCn%+WT?o<Q<i0y1$`x8If<nZH@FGZRqTdk1Ztlp63VoyMUF%C+{DJjdzQ3<pN%h-_0M`MHoSs^Ukmeg{C#Dt6L*GZ)apE_~ONeIJ+X4N;f71tR?yZ;6ep3e6gMG#G9}7Jfn*a#8H)`iU~NC$4hp2b;k*!k>;(SAu7^sC<i!PELda_%6IS|YG<H_*CFj)!d`2^9%tB}!fQ+NC_gn>0k|Qs=Hgs7?7T`N=s&{SD<w+iQ|{9*hFD3)fm1CvDX9UQx{lDnGS~^!aDjXe{7^20H`cn}Q>%-MAn$N*gKFS`K&x$w8x0YTbD0OO=N8i&+zJFg%7m}{wf)hTGP43ov`n`2L`OYtDGKzgM@aLt31H4PKg-hwWfTPs;Z@TSpeY#eN<lqoy^3xJfjZ1d;EdAo7#!wL=`%GG3-hIkMw*I0Z>ojD9HO?%E($kV%GJX*EW$rvZT|syiRCBa&M|Nc{tnwYdM2S-o_u2X3uH~RDUr({ne2o<KgE1A@^bf5JJ9&g{4h+-il>B}<=>nPS^XVNMAv%MFx%hNJXIvEC<`6$(JF&=@}Vqi`Vf4%Jo_`PD-$*U7m2{+2O}N|P1S7=!hz5~<mO2cz6+Y0OMT0_38$~_%00~;Jfyxlqm9oRG6u%Q+^B|XISfcTg<CY-NjPYP?$juU>Sw*5!|Kio>H;>u;<w967SvgD`~n}hkxND{HTjP-jT>=S9?eRWmK{QYqPAR4BC6$5q!U<UbJA_=nj>{V<#lNE|Goq1j(|x&?Ht3+SoWe1+f`Sfm{aMWl{qY99oQ4XyLgje1)gnLVNHVwmii(9cc)|JsPhsua+y++UQKOIbZKpLje5W$bS>X!Z}5=LB3E^R`4&870DZF9%z!k?{NEb&j|x#v2?_zeaMdaF*f_z;jsi<OP-^wD&}gX(*8Zf}7!1b4bk%_SqUh1Cem}Hpk(h7CUa4RMF@e%*lZ_sEp^XTTN9Ld59YF{7%!`#Y-u#Pl{gvRH9TNN>G06*6V5(~c$X<vf(WD9pk?b&|QVJf}CTky9i-N#S3ZsT`#~;6wA-M9`z03(4v9;t87KoN|2mlW&Z^*Ciq>1j7ee-WSKdF2bNX}Jsl)6@VF?KZ4puZ~~OaW$H#v4<W>Ci!J&cINsXr)Oof!(s|8KA7j1_`<o;NWTl#M;b(m@Sq2tI7lur5iZixJS!{rdm^X$OF7(DUQ3u`*QYsNx62uvc&DEZj6gXqiJxC*SPwPJZ^XVTIqqy5LEXcCzGR?(^HKn(X5q5Qvwbl6M;g9s3i0~)3*AzA0@VxM1Z(cd9vS_DflAOYioLF57l5@-%Jz?LmxRCj<?;#n<DJH&;=g5Hvqi}`ZH8XOr+-LlC%Vy@7X{wQB6L=&KDZ8%vwD{?XNs`rzcPwM(^8Km+bYkI8gNA<|<2S1@H(!V0&;~fI!VPtBEcm_d>R<*Rsayr+C5CE06?E&L^P82J5hz(3XE%;Q$fiPS(Z02?_BLVL7#Kb)A$43#zgRiERrMiO;MtUVfNHE=nz<)jSlj8lTDnZ#X#?A`IZ<DtiRYe80D-T2ZMRIkrZ*IEEFr3`m`wT7-M25%B`XwT!8{esEhrDJdBn{dFSd`gzP#$jR^RZ-(*$|Dt|p2pSq)7!x6s6wDFOKZm!L57Kg0a*{4xMBRe%&?;XdEkP|JnfGf|)U4d<7W%Htkrpi@V<|-JzQPH<>v4z?eG9Rm?Mi*N(Z537TQCy9#TLGZ>`no5PUrIku~G9AD{dz3mkk`otCdn)Ti!aFxTtqPRN1w`oFYT|cZ~JTDKNsg(<6h3u@kC9)Fc1;S2P$&keyZQJr&r-{{_|IL8bG#LB%xI-FrF@*trFIDQUpZssjct+$CA|``14D1XeO6^(@(XF4>i|LsBS)J6ozEn+Tt<RnuR!Y|`zOTNI=%1>_PR1qr(l0+sep=ldZ+A(vZv0s7E^?0k2RA5V54+TRSr;{GNLHaqP_X|3tZ_cy95UTiu`RDk?U?OxzY(mg#g_YV`Acy=j6Esap)u|F~8@@>KCts}b&4@VLX!lG(2X}D(YWZ8Z;-SdV#Ev0=;M7>nYCQ+fmh-x6>4q4F|dfLi7lflFoE{HQYnPX;qW4T%6!BIv$_FkE|SRiz6k3q?!KJc5J#|_JXOK-$l1u6vP5ibk@b;iMe7KmhSSeHo;(SrWECn#j5*y^(Iex0WSkVQs(-gJKrA1(NRgj)Lrt#?Gn{ZA#YaF8-mZOemo(KUP|y&(6f1g?T?-U>nF|7%|+|5jOIo`ePYglTOu#)WnPXlPP58{ukj>_($+0UJ}y=Iotc>buSa8T?4<)1Jo3q2@S7zi`36U%?{gcB!lARa{yBy^H_&H4)e9$WUgHN;7@`OTqKkYXJiTzX5|-$tum+dCG$w)d6=m&@zcsfY7(Xt3A{rNBu2~IJklnehqAfC)XNJXR18>vIYB`HoF<@3{3(VA1Fg1{;$Nm5um+j3PQDz@52+O=dACH|J!!?B6!FEquO)vr`GG!>X;z<EuHhCjnChBlvC_{{8mzbeO;GO_Nju<66p};PAUm=3@FVx!2L+D2mLq-_=c%T@I?8}xoF53XQC^87056Usb_c1;g8ec|1Vte&myFQ^(}cC>zfvR&ST*P)l3RqX4Hz#fYp>ppj;lGH~oL`$?p{H<uyxZzSCr|dPJQ8QafD;+5}$;VeFNpZ?DSgRVh%UKnd?FCSo8NJ7@^<X$#wM@yKwzkJRU@@R|RKO4y`eYdKY`=0(yKQQYM`S~v)}HOFbABvm0^g0bn(gZv+@4lt|lr!oNrSQZ6T$I+LL_N$AS-;%k>xi++UkpE!HocraBmN_4lB!Pl$(K~RvzlQgMB!f_4b8yeZf-zkE0u!E+D~U~h-U|A>>)+S_XOa+mkO+G+nOKovXavcYhJYSmA!x$wiYik#Jbx;IaR`ioE2y~PfL1bPO)32xq>KuZDS}y|O1ds6UhSZ?jCcnd>=HLq=#P80GrVXQIn4~D^%@{MYCh8i3p#H!;BJagfs$<Aq{4iYJqyO6^1eo1pn7@5Nnppd2Kw9%Ndq!)-Ffb9Pbi=Gj%{ct1IK5Uczjwjj4z*{<LcRQ9jemXp}0Y8xkxoMc<sJi7obkY$Vj;XK^Qh=*#Eh@vfRWymt!5)*r2(Qjw{>mAEN^@=m7U_*X!(0bc~5U$qTuYT39lk*ycN$HPcOm8q|g>I6DB6M9udQ;{dEj2zBx{5Uz`L_~|t9^agljG^E89njkX&Els!zfMHncxvSgm+rHo+s>_^b3*TVbWRj~>nAU9=br*aTaLJV$I7bToGx17>y$f|ZJSvA9Qwe|KLeI?VnRL*oBU^(m8D$joYu;v^$GVxfo7qpZhG-X2QJqZ3Ll1yl@}BM+FFr3*R;byj7Fbu*z2cN)NoGgEE-0e@i@0tp`;fvK%oWV;suTo~9{}b%t+|L}aBkl{&4tb+)EZ~xe)@VgrR|BssLZ5ds|xbF9+lCwk<zDEEk4=8l}?tO;X>+<_MGE*+yI?utoO*z?Azj)Ys1Y^9{EuOO{a5@)gmOQVzgcbfmC&fV8vLpXySe37dvJCxbG6oI$;N2oNX&TRy*M&Oz>=}26&_ce{&#%i$OUwq|@rFoOdHKR<NXlkVX7*hnx=>DmI-wC*W1`0I?>#;L{4Ms&7d^iNJ!g#l=GJntx&S1ieNzWVy(HfF_lmIiBG%Y`q=&qgkS&>hUsVJJFUOmM1@1Cj{BAL<`C1Li(pab229KvdV^{Yy)cL3S2)U+X$S8%HdjC=5i`P3BMvZL~kX+s(^~8yTpL<Cc{f6+l!PZxh8a&x>Wqh$qX^gTFaAd21);lWFVF2HHU&fW(`Z7srFYp*z9ST)}(hyQ8N|D#!L%#?#i@OKFUno{^j)4Tk|q7eiT-hSPJN|)fcKj3HTJ5BW?CVTPbIkM-Dls=pGg~G9MC2?^O&Rb%*rZ%C)tgjmR^UNxT1-oU9iPp90o4z9gA&72!Vda8PH@g`RCepIVB@RO7)COHoA0PCU=e-8*rj6g+&gKqua>*P<UUxQ!J*=%*JLsQ9yA1MjE|P%%rfg{w|-cD7=)1WFz9RjMfp=3)dzE(u25D>Xcpp-N~b(t}4rV2W5zk{%X#!u!T?mU{4I?zCAyxvx2AkiPhRJc+67;%NlGalA0E>i!-GCJKrm#&^#<*@kTfsac6t<T2)Cv9S4K4jfv0|4q(ZSUezffA<`39WZH+A2gtrPE(vDJv8ulp<_6}{z`~_lE+2q>h;uqA4p9`R}Vv_V;ZF4GuiSpPDu7VqBzq|or<Q<6Dlm{tGBQlS2PMz@?qoi(Kw*3j7U)~Z}HFvv3SH9E<`sGx_RY>Rmp{DoesC>g}2E<rFS#Qql^PhM+kRLIOI+n98QQ$2T&JKH~sQ+HmkJtVg&cQ>=iipQ{*$OTPmO)>JeCMLo2n**|GNOXZe?coaDo6TJ-rYER?rxO`MWu)pHY@e{J-+&25)R5u%w0)rj3JH7RP<VkxOXgyZ_sh}F`w2&Z;dpe}`*K~;@%yg3)ZouzFI9w(-|-sV$PXaNqGa*6d}izqGR$VPiG-~x}bhjfJf69+xQu?%rzq=}geq&rJJs+Xy=5KE$na7q%zFH&J#y&=<;Apley%XT!C+N&O0gvC{|#nJf7U60N)r&R?*#0?McXaQAgCnXd3b4<Zastvl45ssHu9q5}{Z{hQ!R#t<4LgYl2LD6%a=h;--lbN&fa6yI82!SgAsQ7|%q>fb27t{ixrE2sn_I&W^O2?uPY$SsE874<b-39OQ>0U>7ue`aOwOz?aosc}O!%67CDr=^|pkVYZC;hCR8Uy#O%C+d;HwdC!s|pzn#2iJNVEWS~=2?`r+j)00#Id~~Tz`p526Xq{@rJ}u7VO2yGqqd>$R&@syl>?n0<fB=wvy8dv?Olmj_H7=H9QLyMP*4UXVcf}J^7lmF7f!-D7kuQx}Om={A`(PurW7*wb<w}M#xb&{9Q$CBN}1;Dlkt~Tmc;ybeh&9av}_15+V2(j4^rDNU>(psd{Mn55^I(tv9T8<QO1OPj2k$xMwr_Pt?;ig*j1NhJb_d&(dqNG?ly+%o{3ZoTxr#LAI!97G|Q_3i^|$$z>$`$mLWij704<{>M}}kjbeO>L0mBU=2&>L?sGQbDc+=tMI-4#~bnrx&g?+1w$AQo8`6k%^Ku}h{D=dJ+d8q4Vtwf*4$;Gir4Z6+g023062^TO@Cf*pL1Uz%gD>2HLMa724IvFrAy+RdD(GO>Vk=2CL8bJ++hZ>URXc!UDGs3z33<lg4GqPE(TsK6!8)X^G_&9QF#?$wjS3r(#l|(%3u64f?zzn8_m`eM6D9LS5HzbRRGIy_gi~<qLHb8hN5^;Zfg$5n3~E3F)Z+o>K$unrH^>l94~VEL0Oxp@V}*lYe*sMZph~T07JA3856>nPDSLeDs1m(CJI4&yF3&3NAvclR*%+&)Yyu!zfA@+ayJ+6);eRrvCX_BzV-NFHQeAKdLs^_{)c}0$wk~<EM10((ZzgUS5NR2BnX2cWARuO%DSWO>=4=j9B>1UF1h@rIj{nmdwm|uOA_1_5>*qE0Sdob(8QwMWc>dBV-+@*e|xtQN;1(_s7`ue(TU!57aVt)sFPwDkNI?}5_QHRc9G%)fMZr~WPqAsqhAM2vrL@Et)XwW-c0!q`6r~I7NhP3isQ4K(ue4dG-|{%=PZf%#V8%>?ZYv2+Bz8EmFfEZba6Vl&TntDSD6E62(9pzb;@gTvD!~vHs?Ol$(a4<Jl`N7w0L0PqGF{-t8zKl#>HMG)(4D2sfa)pW#hs?6nF(k%~n>{s0N3R?86qWcLiK*qu21r&U_+#Wxs`y%=R_SY_(}z+yqSWNY)Z>P3oYH-^ZZjB*M(4R*BYkqFGW3ea5Z<DS6nB@V)H!`5KRv*;R@z1I(5BD|KItN`-g5-V2L^HAZsR7wjf+3T<5eN7zi*)GuCz<>y#Dl`95dO3?t#y@$%wd;A2k{{=wjX1%v_cD^n?RIIrD&~$`o`}rh*BZ;2*GlV30o$dvj@nQT*5^lI}ToC5wfB!-UelOk#<kAKiP7g<yDBC%gwCQ*^G3Bf|6Wd-86q%(=K6F@W;6R_mh_g@NFQ+Jk6JMw>rjokfSi1DtFkrd;>Gp9qnz&u{Z=M#+8#ySqawv--k{TXx6tQ5gQCE1KT|56TTvKHmq~@ykq^W8~AlzfYUuk@~ixt?+fjehft2uW{dDCGyQu`iat%_suG$4ug%O6R8^=1&X=l)p9H(;b&P0SD(MhEeKN|%0+vJfVh`_e*x5m?DZ?~+Pqff+`WU$_<zZm?(3Uaq+WWU$YKg+u`|dd$Qibw9SGWx#C%X?hYQ!un-|F1|?3f|ZEuvt4G$;c18S!x#<?&U>0^_E<F2>qV#BqoYL0(EIZ}Gys*!*hbbB6rc{zMR%rv3R7pKnPS8u_wt6sNyEz4C1}GqD7k0<HHyR&x-L025(zU2Qk!8jwa!Dy2514E9(cbKk_;-109xo(5Z-U;*nhCuO@lWVg!?AJj)oNk!z|rO5Cy5+4mt=`&^!0M^(Mo-Bz{b#8P`W%jBL~U>nWr4sPd<n*}@Yf!Df}YXu2l>tPgS3YU!$R-^IIxhIBjfo5t7W=a_Xm+gyH;=O72y3^-*28C;9|@B!BH_q3K0t_0vI-L4a*ADLQO3KuQ88Qy=)b!&EA_+7x2Ut&urj5N}v=oOSHgPSA{(=ASW-#P*OySvK)?v(!1RDIUqRqV@CcXD}#;=bqq!IJVvwP@jL5P?J=VN)w6m8}7&uJe^^oGQg);}L2lHY7ZyX*}CmURHMoH1GRLxQg$Cz0{wOUQX4qdUBjYmfaeE;@QpkX0QyqZb+xD>EnbW@;h3d3k}cL^j;Z;DX%J5M`>>ue2VjDy2QO2s>xgmPasexq{8Q0`rAbWO(!?wI&Wc-wm$*K`d_Pf)lRlG=zT}cQKo0{IMUa;gi5%Cs)Ce@#2l()gr{oSxUE7SaYOB-8oOXNU_-Dfcj$w#YW5ZY%b_Uav$kYb<3+D_w@jZo)ptv)-ev@lqQ+kJGqAiKfrX<Du#g5E+y(0j5&L*g>V`uN;)o@zb7XZGJ)^5JSRDe||Nrtu3{2esM!lQ-cT5;<u|!1r3RP;j!etW*lEw`%FFHMZA6z^TIoLN@`s&Q!{94B`Lk1E00O{%^as&YFZfF^t=5uIXFpOuGF{64rr=J%7fRo^#PqIC6<fiUU@C*TyZ67x<sECSFfNrQC(K^JIq)57tnv3$BqX&Zig+k$}^R2?w-o+CoiUR)ZKlR|y4j|V&GzP3<OG-?nxH_3RbFsF-IgIk(NWYtz$F>xxXAIOu<6@-)qE3!rgP+X3Sc<qLLLl%+joz9TYM`o6;vvOf{!yJm+ilee$lkPUwf~&0?ZMv=7n}QGJy51bve6x62&1SCI3R}3S>(VP^%Px_P+0CKr+<@TcA%Cv@ZSBAIK49;nu1nQ9Tc4Oyy52OB79u_IHmav2^wP6C;9Vz3dSZ1PH`tBcpsHWSl1mc%WG@CqxT&iA^zRrjMNsTCf(_55gcBBLlOd@7+~Sy;ynH0Bd`)Y0&|o$yCsIYnV|kRiMB<U)-$xVV2@O}KDUBJa=T6TBS;1A7zv!PYd2$E$7?y}+l83s1Hlvu*HgW?JA>UU(Bzv&-2D)<dR0wdsjCqs+sn<rj@%<O82P$D<RAdbBLIg58=Z*@HL?$WeXPO3BJG9+6H1>1G|Xmy_EjSmAHq*}jiT^IIq#OBxiWxl@`nE*FSbgt<v>;rUtrbM2p+gsRVOmbM(>po_--)j>?9W-SP#`*_JQ|!<BfP;wdEG}N5`j-u36!&g`El6rTlJB{BNcpr%8Lgis!Yr&P<!^g%oKE3}h(YkmyJpnZ$rKK~%el)<EjHlRaUI>3^Xl28O{;2EDu!OkB0lj-L=x8^V|$7#@AJFo@Mv>Roy?lRu{Mv}U%Zw{w?j*$<ZV<Ci)d=Xd$VVO=x%h>=Bldd(@*5d|Kda#`0I=0F~@eS18~{&n0zP0a}z_;HbN6xq{W3LQI&&dVAlgoa0-*4hytB%^?7--AAX!%_&-?IQ%N&rOLQeCjjY0)94Dr0?`ut9T+ryIDKXhDU4Gk9BmWMli#Yz~#p<n)>h-_#j#~6_vA?$Ayzai9Q2)z!`~u8$Ih*>78?#Dr5dRC2O<vI1~8LoOM^aX(t=)Z-r*_*9pWuL2@vZ>~C|-TtXTq6%<caQ67hR!aG~0^fqlD%-O0`@ol0^q&ErK4r&k-wZnxMY?<Aizu<Tbo31m<z+!ym*{MwzMtLR`sh;b!m95iRV}~9+lx5C_{FhO!)Fhe<*qA%l(#*9CgVP-d`0E3?jXu%?2V(KQtb$07A@rUVKe<PqasCbn9eoU<i(=Qlsk#2WC$y<wthB8-cT_e!#d5=n3ELwoEB4BTZewdiT5?Ez)2RmV%!vW-u(L7L%EC#siXeC~?O$W?YqN_3q&TbQ5_n$Qieqq=StoWs4^Hq!pS}MSZEs+A1Yl;YWT{;D^>b{_xC_)aE^8pQ9}+yE5O}lWkI>>60>2WVMPcBt{GDJWHAq^mG|WAEq{Ur1XaMhxmym9cdEHsc%Oh{g94Z?VPiE^oH6jxHJijid`0!m9xg<4$<8*lg6AI@BLy@Vy51hw9-0`0E2RCb`+*k>rsLXn_vig5yc4UrX#%DYIPy3+sY?@>T{21N;9ndSs>g9BDQB^Sxp2EeNAh$Cgo(P~p2$;-^a)g|vi;K3RqXdrGjJ!o&iS^2j0{X7Z%&XI&nek>LA>#>LZXPDedBi0_=OCONbGM!=q;jN*%c$UJgdmg_Pch5a8R>s*I_^A=K*2J3^H1X{dt!&*SMv5&3|d8&^Jtj1=u0h||GWBt*t#Mn8N%~d!K`C~R1*i|o&b!o<w>pZo5q3$h>kZ>sU(l-IE7saO8Qc@AVLnvYy|xmW>)!$6A?XJnkUaYb@07gfg?q8=U>g`kr_$?ZV?b9tIE0Au5ED9#<q_37p30aLw86{6v%Mj01wI*9^;#=4N;VT{<clRJmdP!)&rnO7znnQoPsZJQ!0-2S78vz8iU5R3^d$VIH%autZiFUKzckL{qqMu0Rxv!qr~BDEBGXX`wxEg>`x;DoFTJ5j#R=-hP$&tMozp2#9&QN63@f_ADCC06{^%7TI&BE=kkh3w}N#ju6+W;P{okM&CK{|cY}CxUpiFI`Sv)?UCvKUR?pIN%*L2Ee@SEJg1?KG+@n*9Kl;RkP-JSN-%+8$!EERuH#>i?<$gJy|J=Z94zGtD<En$1G}A1<gGAwzHFicygS_75c=LkX`c%*;ZiHQ<X8Mg*+G#ImS|1`yoFmrY9oVzE!=0?9TtQHd>>be+Rq^tiIzGC?ZM~FoesBAE_6H0zz4pUhTYU4h+sy>p1y2@`iqa)S?%x$_AXjx56x^bBNJ{`~V_#2Kr#<HhJ{yi=6Uk?$n+(uBm~q8KIYD}MU_293j)xqLgj%|u`yJ1L!3Ef-a&fbsBqCfp7~bqvmt`{^1p2UA=Nt44%5T9AdUEOFH0se0AhiC4VT7YLP1zf6{=KLACJJ$!hT{Q8fE@}cyDo2tFUI^1bXCmOtvWWDA2uit6Lih4Gen$?hF(x4w!F7#nFC)4@qC@#!Sy<#ecoRvs_eG>S+w7J@s*$*Et#`0>{$NykOqIlceX2~rr~8rjC6Lhtadu%NY<d0xlo|3%Y2~~8|qIzHm8%rkmNHei`R<KMyB*pu4l1X*xvy@n;1agsq_$QNcA3M(hff>^ql04wa*6gdgveoX3kAZH%Bt1_6d~#W)aK9sFJuS9*9%(LEN4-l|zw-ceiL(zQG!b1U>x4q0FH`Ro5jfd3M19t2IGIhfJ~4J8VnEh_vD^!7q#3lwgj?k^Ne{VAKWtbu!^z#~LC3w|K!cw35`ie5Acxc%Gfd0rE?83Yuye2>T&eCF1Fnv6#@|<VW^WeyvTOe8AJS*pVYl7wiBpnmn@1bdSpk)hYlW^W?{fG|8joQr;4d;g4lyladOS@kCJ4j5*MA5d(LC9$Ax~Tk5P4RWJ?tXRyx9S^4%anP=}V*TDI)Gf2$UhtLK=%aOodx<!7EiBU1yIJ7$4g@9BeJ~0q1zU}%kggieYx}JpE>KA2#c?=aN)lSIH!=oZycPq?}8|PwRVTWhY7i^sasFM=4Ee&{;5~H7mxJFH8&zAbNj&FgHpDvvxM#!ynC=A0;3hUxCx$?hHaXm{+^EL1L^$9))vmjttgYW|XG9UJTW{3lDMk=$Ld#i4SY>|$>JP-LXGsS|s!otd`AGAUQ#HY4>+!+x^KwgIlVuo);%&E}>^c9DdPTpdS4SUz+oDL$Q7|ZHK#+ZyfvA(`YsoDY;KD0;&NE!R6QU@5<<pC!SI#@C8#b$gW7G(;)duMKo^n+85W6X*YWjx@Pnm0V-SFMGg#1VYln3OU%&vl$MN#77uaA;glnb7-`O(vVemu0it6!JS9g^|X7MxM347*W|ypH{#r`W-ZPtYONu8`72m(`<C=XGuv*zRfi3*7%gK>V9A(z7GC4kp#GP*vBy=xIH_pECeLZ9+x_%TsALEi8}-RakFrDnezfC@pSM**h10a?5#5^hpheR8?sdniU=T*40d(8;px&nBpK43dt^@P<P_&HPEHqJU=q-^oe^X|T0h=5sMXQt@EwmmAAQ*z4<|=}ysIhduXxwz?Q==203cl$Uys)tXB`-2Xk$Sgy*Piffu@}2X8mb*RCtH)HO5WhjNRrLyUYsWb*O)zRw|36d#rx&)fGh8opFFxJcaAd)%5hr+Bv-K!>6K=)SMux{&!%aIM~+Z=*nJ-6`@d5=CuOs8+YmP)$wRgIFY5P+cyR+uakduB0{E?{gIF~QJ-VPJQ*2X_Sc7qP<ygRC_Xvf_Yi|;%A+u5x(Fnncs+U`JOi=%-j{^7S;>`7rUiNE;q<+t!7iN7VLtdKh;Fy&xXKJyU_lApoeM<4W|fA{wp8cU!uWOz(vantKD<wd+omwjrwooONX2{%B8W@^D0lk3BR_m?H}!hZZG!=35IZXuaW*4F^Rri0J_VbU(}mZ~eS?F8pyF7xlgJI(Cv{co=XisEv4mQY5kXgvvGhRi!LVlru!)TMIu=5u-^-9YKYKW(*k2wHEgx?w(l*?HAQhD|x3S>Rp^%<rVp+E`eDT_dyk}ErZ%7FLw=84($A(deQvw=XwfF-PJoFP3ND<p>a}j7M;}|=F4@5NiQh-A;EBw8xHOyR@bK%q_D$_|l?M2C8r)HHrvfngJBt7=55%tfh+U}skM0NN;5-Y+#77zC1gK;|l`Ktd(1GfvJY`opU;J>sN0_={7plf9$YyAv0#UziX)BttLPx`3f*)516c_LmA?5JDTwmyMAzA4C4^Rli1J7AywrT!@f4<uMy!V|jc@XUMq64cCDwVHsp?K-I??u+dl+^%F1sykI`5j<JDVDMwamr4Uw)`^)$=<2xDhU1O%k&G3WGOrg4penORM9VpSa*Yb3jSvsB4xpLiR!7wOqA3>IqApS^6fb^OuorAMUhR0lr%U&S)xCDtP0kEQXw?A(c0Td5S-Mw-1K3;_XQ-n1nqW-BphN6+w@5dL^3IgBkz)X6GNhX#<&Av7XQWRuZ?Su5%l@NH8)ArRb{;FQ(7;oW#nuII;=z<s5`p`M22L(C3G7>(RP1e9A?6}tj8Ly-6L$|;bNR^<0qnpJ;hs5E*o{d_lUj|6x~C;O*3<hSFAUElQhp`!yp;GndXSRm-&=D`j5;yiz{Lo>y<Xez=%?tnl*j5bz^_h>0|o_&j<o%G;#hIN@Cj24Ym2xax*nxKVs}ZB2{_WRGZ`ijI9*`nwSAcypIsC@W-z9JvX?-jUYY`Qn#3e~1Hr2KI&EW0nVgtva+Y`&yHLeXoRO(^GVVSm!}cm8Q*J7jqq$3VutAqO>WMvMn+TOdn5Z?r86@}$ie?007;WDt63r)iZ$~uBAyH!MFe-KaB2q1OUeRc?`R{dLNVGmpcuh$2vI2n_LQs`0@1pU7I&3(o4QW+5REf0`<2ZCI(&wEZn=oZy1<V-Z=7jMJm_6K;DeQr5@S@VEmE1Pwsv4bwH!-8ILE03`In3retKxK>h69`{gCK(@`a5ru2W6FC^o~yuZ$8{ye%KmHvrfzA>MqBRlBJPp(va?rNG{4kQj(TR)jAxauBFta1Y-UEWVu&F(Q+w*NJ2(TEG@Kq$VE^niX;Y%=kswi7_$~h>bU@_#KGvH6W_F~rb?rd`)i8jSe~1zC*A@UAHp?w>f}O`Q%+fz74@J+rf(XjL<>NjLKDRbKrxHElTsxtM+<<U0^Z;X*@23vG>mhcON8;S!k;ft7XEP&cUEPap{I#saqG2f0lBF5<+p{*y?Ucm*T{`(C-oMV0PUqpXppnQ!5EH^K`+=T>evOG@dEs^8(J&yz&(E^db>b<q}`c%WEP`Zx5<EMaSq|9>pqHjbA*5DHk&z8NE9-JVjF`JD!BIb2N$#c?kYGdsGO=T_t-|1>h-HmU_6Fu5d~$M35n2?`N+2?UaHLOh+OQY_KPpY%f1x*{Zb^#+($i}ddBTlfd6+70s8(qU#hbcMMLrfjOkz5E;1BG3E#Oy!EYob#(72L+b4|5?QsxHHeUZb6)EJS?_qSsf`P%ezTRN;F#73h2<!ed!3$%0H&a&yq}XF*7D7e`CO-o(Se`J4s|CSZ(<%nH<*EcYfFV9}#=x6;$sxIQ<VtebuZ$dst&XN9+4n0Y0_z86w{4u>t6@6%o~v0P_htH+bXK|RPv#<uXA*NA+6_rGeQ=6?T4#vEO6Cc7WZ?THkV?8c=Kx`?JZ4W8#?G1sKYz&WbEISb{!&wU)6T*z$trxC$)@sJS+7n8&kd_EwMmq!ya+yrMxn*}Hc=Iu<m)mDC7oZmGmQzC6gI2KSnV_!7^A{RI8|YM8k`z<;BksYG08H>GRO0L`z`O>3ya1A!ID4*j{qQ(Ll2&2UiC$-CQz}{`<fvq9Sh>4m#oQi3SSBNT)2epL#ABC{o!^*juUirMN<f`9%k7$GeXO7K~$Q+e-eySlu6-S`YmyZCBI-Q6pDjv|1Fw&k#LK7RgM?wO<HYjF|>bh(j$pc<GJA>59u~narnr2^8^S04g6rS2e0SP!dE!7VFlyVyP13~+nse=zbDqoTUwWr!{|c#9f2{QrHsLmx(w@JsuqLlD^q8ocgU^XGG4o-W!UhM;-DH7%<pAI|L(LL8^<?**DDYWcd}xc7lP)^#IVL_w)29`@JzP7z8x#04GTTa17}nTW0bSecUxdr;-u(y`&6)N`Mj!IDe)CJMBlcMnox<jW!W63JwJBchK06M-+X0d!=7v5Mgk$0x=^MBPatl1tGtE#9-FQwpbdMLE`A}*RZsM%m3Q&~#R+xe_FiKi#6KbuSee=FtP5jSIq%O6aU!ss)StVM5m;#xVs<?WU?}tHI6~p7;(AR<JyR@u!wybISWTu(hr(K{4F#xYipHAiLm{=pRup>_k8m?j!qq3gD%<h7W{_}FmWTb(!XH;Uuq5rpKqE-VGHvf}vg-23*mXOfRtg&f^P`sb=hpe-!MfLlhxF>t(ude~sLYOr#@zp5kK-PML)J{RhfNMFo4Xo2r@IPs95$F)G9cc9f`s9CKRCe+9BTx)y1bwo7`lHGwEc|BmTQ_p%(>~r98OH|$CvVo2XC5j%`=$YpbdRDWV=sN?#{fMlxNgx9o=|fk&$Da#DS^Cymb?xjiiL&s1eEg*D$QE%_}xV3{SHOY*J_G(X^ML(XK*bF7{DVbRlCa%(%Krsqayjfl=XTdSLl!{003LXPjT7dZoXlj2*WFGGkA0w^2BbORx98iP<4=$c&>XHI63z5eehR${l~VUov0o5~#TG%~Z&uRQeh$V=O5<yJyouRm1TMO&kQ<+rni`$J0D#pXXjLB1IdwU?#K#mta*<PH)R)+xU&~*(%&!vS<`iD`2*2(WO2S)^-#vw>S_SW!>P$UbHiZ^$8U+bdk)gUN^?&A--iu-z}EvlM>_NM;H{Otxg&Jl$u+<2Qp=tkg^4c>Qu}wv>abcUHkmBtrv`ia>(&-42AwrN9GQ^w?=Xr-sijpy4o^xGrzzCD=d!KTqanv6OV_rG6aA{iG@$U;>u@8)B|)xqqV09-O$A2u;S3?wpXarmxfhg13^<s2J~Jdje_f!htnp{)iOw#Ytq){Xxn7J0|U1d&hE+nu@)R1bQVBYQw@+gh-)s{GygJc{&u>ht%083nTmmUOh2(Fbz69n!|q?YGR5|>o0Pv}Nq}yPmF(jRO0^2XYwNL^+#iff(SE=w+tv`i^h*5Yxo>>_EM&-0OZ2zVlOik{wJc{V#duO=rwkT&=J7h6@-fuBGkFjf?odDv3r<s<Qx3>nYALnkw@WMV)5*N~J%TDn>{CYLr<2Ou8w&rh*Coo`e9U&9V-1k)W`4YWCTFZGgTmWnm-UJ+v4fcr%&3>B=ZIyhrFAR@;u9F75}vQ=R!f_TTk{>-C*orV78ocTnh{x|;S0s3El;#i9k7m|ufYAYa4)i+QPO2lm_|o-`CB^VYoy=;4NnruZ;d2KlCJT}vXz@neV04eXL!Q~7*t0X@QJ$=u!}HcH891ecFixi!-fQu3Ts#oG>hCWb#wjDV#<_=KjC0{3+zL4Fsl(s4!l8;L&59=6CtBmlB(@gId!`)Ty#&EWp+|^2pQG?q@caR<Kl>v&+#h&4oePn!$Cn*qHcwrq@S2GAwrvSh7ag;2?Fh%c-PLQ%rrT|z!W*+9*{&A710SY(5IS*yIu3zoiB_5BxXxl8(q!P#`z>Ax@SRjD(G=t=KURd|8Ji#*4_&D(qa*(2B=_zL$6zDl0c)9`RkTjy1rq|$JX>8lDUmwbjGOQ4I21rqV3rtFSA{P5TlAw*9x`8+`UtpZr3pX_5}!tQGgr-iEtO4;lLUka9C~k-V(kPC&i)e%gPe=VnWHWVLHfjV;u)-QTjc0b<2M|Pf$d0baU$_)+tEM9hj!2fe{-GLPL0|Rhj~QwS~)eN}K;li4uwNiw#%?GnSbBxG=D+?qc@k=!Ui733-%7R-m@`0g^pxPfNZTN^QG}*!Nha4uft0oZ+AuaFm?9Fz3`TrMc>oR6aMSdK*Rs0VOPhbMT>GiYQ8Q(kgv?mtlH(=J}sk6k6BJz=nn_&O^bnd1=iD_>wbec@B3Pig_h9K@PMq0c}%?NwO2nc*FgvUW9GhqDNwqB<nnY05-daFEqMBA?=CJO0@@ocZWU823iIgE)L^w6)_ASdZ*mc=GOAonP4MWz-RJ1`ZBOsQO~EL4u7EZVYPOfE_VK*4<38fI`U-(JTecB`N%Q+UY{okB>l#a$ph)Wu@sm?b9ZkNqH?YaMRLcu|899B3o{vc+{@(d1Y}2!mz^WRms1*qa&EbJ#*X{owyu&e&kMZCEjL?dOl0tHh4YRNmyF+zwZs}~boAK`JR-XAm&A>RNq@qi$`yhXOL2}sb?0XXr>>CRp40#_>G$q6dr&me)0B()1e&vECO_VYZMwCi+<Sp@B1jpzXq$p@@_O%8srl+@BS+-uGQ)V_HXz^FN&EJtSy-z~SsQoU{S!e=?W;`f8!(2@gtGk4+I2P|1~$_jB`jbCalvKz7R(CTKz#ykq+4nEt=c_QWhr%EcF#I@SdH(e*({6*Ih@B3S*oov?NdrgOse!&#(`VE3N#@n(R9l3|0;RNWNQ)&KZyKKyDXIRM;eNYxrn&P#<m>+@G3m|UN$~w)6@;mB&bV1qR_aI%L1giX+fl7g@6ipm6Er)fVG~YEdXjl%I9?yQ4*wP6j7f748>p&!>OixC=`F^IWQaY3f>q9CvlBm7;-h_St**pqJY@RY{ByJIMbz%(*WyXGgu3SIK7~FEIE^jY=3bgO`LirKBC*|xTrtM5m_AytFS-Rt!f1cw$(FN58{?gqcMGS>**G2tYN5BnCMo#&SLwKLf-+EUD|Y-&Lz8ykN#-zS;gL(=1J)EP|~3Tr-ZCl^TF?upok5lpP%w~H24c34O(MfY>AlN0lm)S%4lE<5myF9Tu@GwMx^(%0B_?{%{~m<$@xf3+I+JcdsqE|joW#?t{}o5YmjGA(BUftx*0QiN~%y-(lWo|9ws0t;}rHJ1LkF<)=zK5qcWpm_TW|MyF-w`Ox%CF;X90+=hCcfnkjZ6z;o4zy&0#>j~4=I4p#}JkoYSTQPAEgCE|TMDad`Ii7Zy&oOhuN5t%AOM3jw13hW)`CUSQVJ<dDCahX3MY}O#Gn(z>8KVN3`ifS5Ul0(x5T_ixCW+RI&F#^T5&i)AJ_8};2K?<}!YWEYt!I&@dZ}6<G3`x_^eXRrI<pkQbH>`lFm8i}j&MjAvSyGk1cW+}6h2=|6_Gv%1SD<@lqZ?%<v<^s)59tUJHn2*-l>YKHKPjr=<d#veBu4oSy<OLi+lo|{Igl(M;`HT6G^+{no8)DFdHlaQU9saLx_0iPB#`Y~u!wg(*>YwA4t@3|9D24o@kbX-iE(%+wH)7!>YHiJtH?0Zx!=yz1u(u#XByx^QFrKlaY@__0vJWE;IeN4(C?SBHF}n+YIxM`&^NgpHkH}Go?fc3l>Z$z4rMGCTR`6q-_U|%yBA!(4TRq>$5VXXSv&12@}n;=Gbaq8GLw`sb~C7_J|F)HxeQqJ)x(Y=M!#U*BczGCEi_Ttac<y$I;9pUwFN?&24|7cuoA@Av{OyZ07@9adDlvg*euO_r=ZgQF7>4Rz@Vqdb32lFAkX)sDN*}`1f|k@-tuE>qQFKmDy_IwF1OQM&y|n&#H{baw095CPx)pVKj;EclVU&X7~O*FhP^`_#yyq<8j&#%kuvY5qSY1M2UjUZ(X^!kj?-R<n}pdH`KI0|p;Dl;{&?z<erWUnt{RgDbIIa?A)m&i1|?(&^}zLvT(#8)rtq9K@z*4<*Q7=CztfpX{%HY)Zt^qX<`HNyT`)v@bg!)ZEDIQ_(GF*k;md`@#>*<a-ag6SMd%aA4jGk1Bdc_yW^Y$rznuhwHe<e)fdQJ(k&0jc_oaJ4$MC4%t!E)flM0~%iE=o;FEd)RxhL80FODp!ZX6al)$vXDB?miI@}!hnVIs=^C5#>crQE@4sZh5#=`f{LIMt7mTf)LkIQTa?9QjijJ2PWhpovN<13=C*C`j2kcnf3>;$UKVW}*7qOWEpNlFSPe(X*3umm4RQXEe1%TQBp1#m@t}Fu1~=e2}5<5V9mV116t;gLsbrkEKFvWvC9t7&jP=BTHt-t4iZBOB}y$2j{+{{q#hUkl6IDbSEtI+HN{&B?S<`Ss}(UxghU3@gE0b3F0~i3T$f=<%Ipa-~nc^+SuR0iJr{hz6@zUB;ZurQox1Gm63Bu8}4xUh_}UMlHfrp{oegXP?4cmaoSUc!U`HW+P8gt+RE@vIqAp5VV&~ggSIvyQdN+~Da;mtPl=#$@G*L0B}h;oT`M!(zl9{?A#1l_Iik0vRGr%H;bo-ni%M@&JzQ^l4=)OetGxE);pV0;;SMyO=UT!XM2UwsU^MBN$g@u?`J_H;01(c*Xj|K*0Lyd#w!SM`-VHP^NJ!&>zk_#riN3qvp0kg01}qZjM(g^0DQA<pCN_uOA57uD1@<@Al~i2Q#d`B03W+{4bbxzbs6P{8nXa`0L8B0OHD5gm01nJvj}$K<MyjoWc|zJqV2()vKifqgdyCv!t*@oiCazT@%Di3oL6+00iQ>30-hK1>m2QL|zO59+hAt&p<^l}E7kt!T?>u@iwLxzrFAh+8R8|2845hE0*rNAaMSW%HI~8bATv{rDZtS<x0@X}MhuQ7_C3n19<b^xzW>+JB>*q3;YNkqh+a&^_rp$K3d46OW#JU!<mZ{lmIreOj7Ug{pp1*;-=dd}&8JL4`J8ZOX6HMzFjb*<0%2-l<E<)EaZ1;$(J%YA&IVRgcP+pGnWUWz{V{SffhB2$t(WRIx3bnz1&}Rvn8O@fYbqxLN5YwUUj`@+=Txn)n_(a<bi<tU2(uN%e9CWh=6OBr*ys5-NmG%X)9%Tiu?gzZUO?tXJ-FAS=ruyEVhD5;H%fIKAJ&?X<4a%F;Z`LHrokx*-<L1y#L@gcIv|b>gVv`7*gPvy=v~A3%dY}~a(W6*%6@MPr68?;INrnzU*ZRldWMLNew>J};F&3?Zbw>DRZpLz`H{1Lsa7}Y``z~&{d+Bo#F;SokvB$@5MV5O*RcgRR=Vw+Wn;C(&A-QzmR4J|o4ZUE27{3r`q$2)HZxQ`xo#Na5McF^eKx5Ut(93QiJax8SI>_SeAIjUiF$&RHU9d;PrjK8KS1paR3q*VZBdA6kGp*Q@11@bVLJJV<)3%25KVT}X9NTjCDYJc5)MG4I%iI!&N?Too+ijva%+bx<zG^Vk(Kd;bsKnb|4mSE>MwoalV!59ur<c_85{4h=n3!pb#8T)mtkD3SwUu*UY^kK@l2*(~Eq3GqZ^s@hOx3Nha5&n^qLU4CV)KsHBL7nxA4D)hn`_q(>6qww2Fl9%x;NLMfaO@kcF~-ei0p#$vQVm=T`v@*EW<F?EQ+_?;b=?3X5#P_Sm1)3JK}_8A8y&}2B&}(tHy+-^`e}THR6vc+s4Qo4CH&IQv;iF`JNyh3+1&pO78iU<wPG9$PwwOapB_|tWk^GSdqZlf_xa~DuRX;O=wMAdZFF4qt^ci`l4o;nXD3nRgh`EBdmYPyAdHy4zBkIz@9e@Ikh_BDvFVp0_ug#0FW~&V?s}<)x)=7<diM1r}r)|?gr>Cq*$e1vq%m_d5;Q?h`xApECxN!9ZbYpq^Q3`PzI19Fy;+Q*Ii-~BctOXV_f3!cbEncxC~?n$J1!M7q(XsWVykbqTb?~W2Hs}FDl)*-9oBLM?si9Iw3c}tswEMvAY=KlQD+2<13k{I)~!E8Nn#}RDtIWMEhn7r$G891JP2)qDhCdICg9vWr6hIyoFxzFV#}hjq|av0B-!sH4#n3p&RbWH0~TxR6wJE-J$^`!uCHccckjbj-gT5{8P6?)yrUk83oPTS&N9;(vHEyr!knYU@krp+^Q2K!R#(a5&a*WuxW@C=XzSbIOrd;J9yVf%5TyQ!I#V5tgM1|<KUDZ?ThoH>d;Ph=E3kKF|BRkI4o&I`<*2I9f|}6EV1sKclHmxU5*Q?lnOGjzvop2FzxK#3XdPno(vRQIXe2#93OKGL$5p2%WX)qo~D@}j6&bRRZ>YSz|zS-pFZrs{4Owu&E?LpEH4cZh_bOwz&<NmmBVV-mrLG72V7Pw0F90Z_!g*RkkYLK3SN-XgI63jtB-g5og8Z;M;?|-U&>}4^?%dfEQ_0}_$e&v>TBBX7kt-`yW?cdmzP!zPrROFXJ}wZSZ3T=EMfw>KS)9YWcZO?$L!}-@p<|0f%#Ii$E(R`vAxHVL~b`yKdv%k{ES|DUS0~JZg4Y^ma$Vvzwc2%c`#C%y$oEm1gc7f4&%Pzjr<$E&O5u%RDGwn16oY&N&*IJI*_PDqnxIZn;0{O*kEPrz%pZ}^+h%CfEWAFvB?Q9?D+=iUZ$*&E+qd(#A@Kxz%W|!HmGJ`+zkQ*kOJ|sDLUgz9dHju_AhR`<ou@U9qfdmvft5>Xrz9aiNV6xnFr~iIo1ZYKK0IXVz?lwy(KBx_Z(@h0nmWOIY1yimHoiw+JTTQ5NtSNg62ADM1+q-31`z;&Zth#>fHn4@`ZdnpDcmcfhBn(g$v&RP6Dvb-Q_-3seP%A;TlN;VQ!bPEiZE&UlGG)`mU7b|AF!)JGXv=z&?r5KMugsv}26a{8fIqNXzO-2L=#?*t<;eBv-rY#%q@)1vjNYO1NOv>EcpRUpp-QJuqB>v*E|VFA1O#yOK^Nr4&n1!V|P=AyA*7#Bn_MLzA3`vcNtPf?gUlo!bmn$C&Frtz{oMqMk{-(yySc>|7&mof=+pC)2svjP#Or2#2HvjGLWeZzZdeO79A#e8s-tMpbDhjI9Z~PzD{C3+$#{)#25k_=_v1Y)006$OPf_sZr1ih#Wb(kluL5fEPv(QWT`Vctbzz&3{nBR&&`1omvXd<I|K+7a@)#R-_;<-f-9sp?_(;C!>_O(oGr(yh_g|4g~m%8W$<l)%nb>PLoQIM!M$P+7Fpyg2e|sz-s?sy&=x!GwE}RgP=WO>E!7;uZ*OAtXtos8h?IIus~d091UKi%R$fjbgpH*0oBG~V3(EfL_aoS5K~&3Vh((5R+d$~?Z<pdW&VShJ$C-{tm^JrCk*-WXemV2EZMYT$zqH0i^#z+i-b8P)xx{0zu}JKCY(z>ivpxgI)cBSx6TV6#$FcvSA}C*bH&=hGM~$y^=Ig3jGn{|G~u8sP{-%oyA%r;CJ6GyrRGh`qRglCraWVKWyUvvhw3_oZQAxgXn1&G@H27#q^-5T#LeXNC`W`X4>^fKex`4+u>nPAwLt%QLERRT3yp?zCls(4&7jOCTmlQ8Z>QtIrlVYal09On5+w9i<fU3d-O^V^hpTlh72!|_-)6?#p@96&V>MEKiP|2@TyoGiat02|q0A0N*UTnB<o>;I*tiewcM2O<ZL$YYfSofWAeS;@0wfg@VyH~*Vf`#8fdpQLKSHzn&X0J6NFumq8NTHpQE+Gd3<~o3l4;ne^HLEjT;(Dzokr4C^T90mLYtLl=UVxU-qeFi`I{T1)1cMLChI9Ph)mbHpKVw$Zq=h_y|yvk-&BXFyw1Lam@*!AjpcE&5qiojS|Js0?x#Q{r4(pfnWwD=NSA}4>N?2R8t@=LDen>j{Y4>Y&b|rRnoaj9D*BxZcSwH!tnk0{%Au`zb;gO!xG>*|**A92;CN7q<+%RUvLY<50qEMJLquiPJddZl(|>{N?P*ZEOl!Mz-B~vjbwPF?@?!@4fYMR*LBjf~MT&l<2I#pMVwSoZiO6=E#Ne8vvLw7RK3q<y%L8tx?B^dbvhP7ezYax;R^HZz6>W5F4QKWA#6>wN0jst#mb_8)Z|ee=D@GukFtl(5TUXa;e_&fVhbjAS8!Yamb6v6~`-%W#FavjfU0p*Y(3lo)McfuN_P*pYb9pPz_!&}Q`HZ4&8WQY~`zS*+#VyPG#{<{B!7Zn_c#T}+LEZI>F%9=DN)RRhV8;^*2Vb0XiKADBy%&nhu#+UFE=wepuvJKQU(4nYoCbJpg5^enq0RIHu~6NeTn6{CV@@P4y3Z_dab<`8*=(!03D{xS#A;@zD^hcmpKCA4OIN(cg#VpME<FAob$1=KT&3FFu}%XnNhwHY2if_`O<}B;KNUvDe!%NlwWpa?aCI_`Vg`G2{@peP`QM&%=bM_l2ZB3b{GqEFdbtzj<2&amNKxqcnZ(o$WS1Xrj*nj%LoHO5N1;kqa?|*+M>0a{W{JJylSCQhVcOC;^&Iz{Z1c=PbF8$;C0nGYmym)7KOOQvDYftVs!qJD;T+I8h5%V!>p^NhSp}=W$`DY??T&iD<78eD7@i$Ru48g!&?9IRlKg1WOz4ndYTJzStjQuX@Le~C%RYsdn;=1t`BS-?5;!jOv~_@!KwkUv>l8D)sx7nTn(*d%iL!K}8YX=Q&BqwRC`_BgyyCOWbpu*}G@{1bu?2#@ZAC^=8!#(^;n3!6jQCeg^}`4d7<pxY!g^)P?|W4-n-1^PP}6F#HDU42|3|l=xK@I9Rdl5koYT(Ssb*h;vSbAs+D^RVIDW}1Ex_+E3Y#7$(sM$zSr}R?vDO{7Q9!kYS+%Fl;GRxzEg?R&CbihgBjr8isnXOaoCPk^n|rrl$hB0O`g9&>D)RZMLyDHs1GsU7Dz9hBNv&IYhg;dBE-g(9!^ufMLq8h(PwCceMeSh5s~fTw8enG%DMI`B*Mmf$nUA$5C7_r(^`QLI_$<f|XuTW(z<D~gKMDQYZu9njfy1O7{()cIoCc`=0nqhJ1a2=4wrRnfv2RYgE67H$<mA*4b>$pxrxzrhtdJBp9qd&GSY#?kNgYQW%ttV-;t1B{WiJZTtwCDqr#?mEQ0ce>s31QU9|FhTy$E)-dww(-fHb+)-$H;qKXUQhQ2!~PiURq_mwI!%5JUT_&unTF67YD-F9@f@Scy{Oqk4jI+Tq_k@-Od}vw-{v=Vj?WKKNg8&7_d<_%y+NbVHuHR+(vc4UORazmF*-TFzIJ<#F5xY6~mEdnJ%K#93nf@^Xot*?6iTd9cF4M=+gfvIW5^qI8~kDQftrjN25%7%Y|Oz!gptt7Mgg=|T2Ds$+|vWQ;_f2r1y;Y0e?$@Jc+-4-Z%&#xkcH&-!>qX->gyk(!TcGV_95Q$@KslM&&J0kLhYM5v>D$V2!U0%(J-T{{)zfqX(3<;uAtQgn(=z>I)e<1F7*$-e%rjLmc;CtT^VDwsMfiX^ieAQ_K~M8yPe6#Wxrui8do#j913xP5;)TyQjWLpVJ@=>&a~O~C1yitwf-t6rBL8+>76vEgQ8vux=95jZ|!W0o%9A8jKAn0Ki_aUp^fU+ri*rRcHS2AO_4$;vyjvJa=k_z?#cH*l_|3#%cuGf*7O2*ka6TyccxtGh_sL25-~DXLqRb+<{fz!_<Et8oM|J~d=do+W$JyoMEY<+OSVC<9s+?Fk^=`(FythqzTB7>SQ=KW0tqam(M)vqde5=q>uw6oi!$JI{><jAhZ~1m2d}q;1bd;i{H2uyi`CM8<Lvn;5fFpF)L`S}NE)tI#X@34q6%0b@RjDs1<dodWV(G+{Fy5A||2uChjQRc$klx|M_z!}c0YP8UmEl7nm{ryF_`H~<ACY%wAPA}=THi-gugCn*k2z@xE}oC_X?VpluZ=yW`x*#%1)^wF=)u%T;ThMi4Y*3D$KXwCOj74NME94lrI{SoT}scTlJf_ha&B5I&|w#5Y9ep0skamqcM<YC_HERzsU@7lh=51YQu)<xqCuzQqQvu||qE@xLttluH;Jw-pNOaD7{IB#Evn0U&?%;f;RI6%YCX~&)vakuEc*7M972NsZ{esJ_yH8nz<8u1RLu3iR>F6GmKYtQrUhY4+9^W26y6~S3}xq5K_!E(FT4iLE*z?%VH7WYXLZNMb(fXawSmo&Y~P;4_DNEOI{Ro&DK6#Kwi5arskfin#X>sD`%VVv82=>d{)Y(nX-$>Y4H?o#4z@qGvEY;meRIAZlBlB9p^SG&CC&(X5dc$(;^&%w8_BKs`sVqbhlZUBT#(a;enA_Kr~?oz6$4k!KbLK$^CEugY*y5mRFnTgNTM66<?Xcyu4QhX}B*fvBiVN%@%ruC@O7FqzMWrfAH4s;c;ymyk8L`)i9s=s!wz^#;TdFNHW<{RK)fRxe|tw|vd=4mA^Ja_>C{!(boBYe0aWFOiVQn*uY>$B)6=tyFz2mH<U^stKiLCmT_QB#pxv6HX@i$^LA{M5z+wtz`6`Se^puj}Ia0t7D&ow$;-8wNdD0q#126e^~*IPy_;!#}n4MCrLSmOVr3#pjMnsZZG<w%a2T3OH9qc#=w|?rdv9A={MNqYnXKcaq~o4r>~`O6Jw<o}X@yz-^Z*n<EVAL8v5FKX{wjDa~heX3hR`2Vo&D9bT`*8{+J8u*;2TS)t3$$p>KUR!$YVN*E##RLOSKtBa{QJex$)yMc^v|Fv-!)Uj#^nPMRZzhe|LJ6Xt8lon51kyGhlHtUOz@(fbB;e8X2B<)7+21%&meVN=qL4&lw*2J)48_V#LX3tlIlMFY)dLxWC&JyIa1L`7izf|%js=f3zBZUU0uF5p!l-yJfln{vIwDl3&v$BW*62Hz=6t=qg@pQigEeJZSIIDD}?~c1gdX5HHn{{25%_EF1ouO1rs?7H+5z}0|i)UZj0N^v@Kn?IWo2MpYyadofj3H+Z24SrJ#G+~)_PZCkB1Sowkbd;&H`mL1?6^HQG*;f6g=!WU8>#w(P_0pj?#mGg64Gq)0psYE@WYGG^=QK34Y0_LdV220G?MaxxCKFX5yH=heX_KFsZZh$MgZAk9KSWD=(;yyhmq`aE2b_qK(Xi^V}r0cprq{z3%;8xPe)n>w3}Ah3ABO3vU}JudzkN6pcYSad+vrKj5Dj9WwgmHK<9V9H*gKB@i3cSe`m*%U@5v(x}Zx;ku0#zh_Va_wb(B=geoU}DHHMXIz5SCz7z;_!i(&#%xH+N$+XS*RY%qXG?0uOwWf{NI2`q8p1eTaL=Z;$?E!)aVV86oUWQu3TZ&nqLVO*G<yHbf=kj{R=5op-Ri0Jg_MExk&S+`5h7B9we2efeAP<KrhPbMsbmJ274#gLZeAuWhk~5sfa_v=6!G_^)vO}qCab;fEnICV6+5wFJSrY~7u@yP)C#M2nJqx7eH2WH1{xQlp9T{nP8@;T1P*C~D?&y}v!f2kyapE3=tId{SPZ=`spa0iVD1&(nk?F(q;11voh-q5ZMa|baPkM|}oN<yn6WKT$>!8eJizaexNNScD^`nTBp(}%N?^{;@y9?T~!mwi`w5IWEUU%;Err|^TvO-+`ZvW{^|2fHLAg%P#6~lH{j)qu|*hM4ydJj<H71)fdqQ);7#14Pz+{pTTgy%2sBHHIa`42Um{TJyQiw0q7Xy7NA9llr-c+(gCgMLGe!_yhk-0?+}G?4Ne&=tFf<3x^`Cfu(Kmu<&4tI~3wvT5`%hQReGL6R^PuQNx+Ttnin&LxL|U`UCKnF~SFd={j{PeW~z&x?#Qk=ABpPzR*7X7(%0HOU_zpLz}J#kb)eAuU}2nYR>q;)6uGNV~$zth7<7><Ykqv#iL_`D6k4?LkoTCaLmsVXt0a52{!CDB?iOYhj!aG!;xa<CjI{_0Cz65+vFzIz(pyE%pDB*MNa6ZQGCqXv60FEuxV)EH4jkCCH#UosMKuG+Tz*VbW6$B`mQ_Qb^G167*vQ+}2#OK5pNqs6zy^m(jJBzyVzD|3AP>A#sgGe0v5KnED;~FO-y=cqx$82TL2{z7{9{Zp9T$8NwsRSj1A(3n*U~R`^G+#vY4}CVOi|%zz%70D@t?69$D4?dU<KV!(!NXtjLL(+Y=tnk}G<&j3m?I4N)>7aaz2N~DUOj299i6={g8ss<stMrYkwS1f7k{4@^u5`*jdz4-;g2+zpX`LddnsCW>7HWdLtO*U-Y9U;_LV4hnkttXFF7hpx(L6U{`jbRcn;@%|Md+)wE(=9QiOj+sg&niuP(-{GTx1_rpe`W20P8}Sg%MzMHVYF4~px_HjeQHcT<b|W6XuE6LL>-C$J6-!K3MJ~?c&&&5;Mo*q^a~~fTY1QtDcZIc{M^I|6!vVTC`E;t8`p{v0SWVbJ*|obZn6gYmR20{_a9P8Scm&nz1t46WN(WfHPby8l8g5kYuMnCU`z$Dq}hr|L7SZAxJ_33Nu89gPcz77O>Et>@=#_5X9T)5u`%W*i}w<-KlXz5czG#|%~WQyrrRJ%gwk)Y*PumAtC^cmmZ6&-0Bn89%zB5YOJIwdECkr6TQ&ME5UrA}^bA^8LpnHcErXhQ$Sv8556<7|pPZ8$Hy7ZOoud<TXerMH*N&4*4F*S;9R?PAm=24`0`YqUQ4=^ai2D$#%wHY?@*}7mCRG1Kq~|pz_BC_%%BPFc^xa!&jE+z=%>og5joUy1kKKaXG5<M0l3o`{jdmuj?X21;T{OJxL1<#e?FmxLtdDg9p9%|c#3kdm2F=v7aOd^Ip|y0tL7?U11h}iuo}eQXSw_2sZ1Y0>M=4N!-~s~+k>8MJYaTf{>~@0vr2r%{8|#MAqDlF+%@+KIX)-<UcQq0K*4Mf8EIqS0wD~SOHYTM}iqqzMsSp5xMG{3!FR%DO7hCziC4JP1rdYhe?_QYA6GA)arw{Pr;F+Ze#V;bi_%zz46G}NxQVlFsPJI;$XI%`cVHAhssDj51ptnYHiUVYgM8$DZ2{xV{$FVWm!cxS8+IHC>-*zXja@hTnDRnwAY}hJ=f8f2Lq`Z)_C%m%HuvwOXEyx9-st=X=fY_s>68!Ar(jO=~>Rq(ZQ9W7F1S9o3S=-h~xp8ff_=xNZNaPoY4dkqg>oz#mpbV~&Ar635a>osu7$|rTkVVa5E-GUo##r+lnU^gqmt7G#U?U|o*d(VV{(@kAT9RVS0Em4WWAmj?L}tJ+O@U3y-123Xls-lnqVH`j*86ABML52Vv(mzl+E#&Q`UbQ@ge$oVNVN_xyCSn~f#{V*fEbqH;#63!fvE$Cy{eY7s1f1`!sk!>%Z<%a0WsH+&$gjbhn2rkZ``8zB0^g(HOOaRw0r_0RoUFD0DajfBZRA0Sw;`Z4ss2Aq20FQ$Q<PG%x@Q(C_=bxQaR|9f=N&Bi4ewe>*tu>VZr3@gGeknb_Mv3F~%hxB5H6ah4@-SJU1D)6tp<98*&Q@Z!^Ioa5TJEZ5x|+e{@?x?n~au+_AKB_`)z<kB<{HEb0Ip9JUOwU6DW!en3sW$lpW_=JUWIc4AX3@w0e!9Qp8QaFk7$Iy<^Pe&<#)1MxCNppbh)i4f<U2drk0|LFuF`Tw4RpP}<ZSHc6G2i?Z3v)+s9M|L$Z5+r?vqF=rSQR&3HM#fb1jEwqurcTe<o+&nWCosvvvUJ`bvWuFeWI(yj83J&i#Igp|RptKcC;ED^K9Z7D!&^uIfpW_qLB#ADCuXTBa;;7gzz4b-7>v({v{c&`YzWP81lqYwumySIHR!;XI^cKWt-SP^j-HZQlx%(;|E4yDP7X1yei+7;j1+<P#1%r3s25m841wTO@)7M3Mc|R5#HIrDHA8w3=6!FIQv*GQG2Hxt_Fq8GyBFssQ_lOE%2Cff3NP|kUXKF-R7eGCDaneMIrwufP(jfup87%p2{qRA;5FB~HsqZMr}Dw>#w`V_Yj@$M>;0k1thO{VWi7>fT-jjVvJt)ZV^LT0uaOf}(sfKAU3`F@GAAb#;J#-8`yS`xWsyLeb51jhHdzm4b}9Bjg0}p_t9s(W4Sc3{4uq@}#KXCSdHPAXnbT~)0hr%AsGg%GEktQ5nA?Y$TF^2A%2#u{6V-6dypuauIj*g{gJ%5akL-|B=~#9CE=gWGI*Q@2@W-o#<FlBnP~2sG1cP5-Z(G!r#G6gJwffWe+RBYgwD7a<Aj&A8v!!K@8edj+p_jY!X}SsY7UdC`HpfMs%AG7>7uoxa&om7~y@Lr^Z(4A5$YE!6M7AE&3p_YT=v97jm)sbZ9A>HMR-$_sFs$WNl|ZpDOq`S@VL}#DfvP=(pfQ;KnJN*pk2Ri!Kk$ml?#MREx&~NS^5|6^e5$i=ykf`S?EQI!wE=^+2nyO0lVjo=K_7W(OamZg|7J=yrkH(ZWdI?gLOHmDw?o|q?9}4cShOL!$OKKv*z!{~WXsL+cE(VDzkX?JH+3{UN3sF#u4+Ch6WCiOkG@iXonzN2qCJf7o~2~4^)dZp_(evju7>(tEd~v>M3FN%VN-IpoNfldp99zCLsVK`zmrY2B%7s!HC>3NUn0<lQzW#0jpmXBI=StM;MbSF!=3?q-XC|MHWT!ig+lyzI30qgh5&7qcaziYHJr_qr8inJ3r@MV`DAuV7r&VVz!_1dEt|WoU|VeThLMGMty-){n-v(F8b7`{S!Ac4X}*;7B{iH_CQ5Posik<Bfsq1P-RZ|0pj(%AqqI~c|BI1%ePhq@1{f!td;@pC7yV~Ix3){%@BlR=IfDyykB$yvs~}1#gB1YH?>!G!8};0C_k_EZv-ybn(lhL#=(Yp7QZ9(kqK`8!i;}5D-U!DP@qG1Z1nrnnC7gWFKO=NeKOQp}^PA?1nFw*T)E3s7!^}odfNjGAI!A+v{$VgSa5G~5JGpOyB4aRuWTf@1J1|Nve9oPBbHsQ6U~bC@49H92yt#HWwMJ#+e<_S)K}e7*XP72TC7UK|)4N%=R{9r?zmc?0p^O~9-Zr1ar1*kE;wptCEPmr){M83?$MN|QBUU|_+R{Kuv@;u*4ryzDO<)<*(kqZ0PObn|Vy&gqsq#(CzGBGU)WIOiRY>DU?tFVMr3@H<0&Ds9-4-BNw&b$ugkejI4vAzouRz!n-T_{zx>I9&!T+vdqbNVQwCET%KupFOoz3GI0(y#u3Bh=bQHW3N<qBkXDFZ<bL4Qq{_rbY0QLBYNY@+{-Sqxvv&5B~o^lZQec|F$ZK>=&0zT}D$iAQ(-&jR<7AqmWnV)u5Rsq^;C{D^|`e=kWPBOE%o^5(_cy5Sf_5s7RASW<qW7!f^3fA0cA?a(m*97VF23TZd~l(V!{l{v@swI17!`EZZAdC@q%d-f7qj7i6eQT}V(02zF3;fJ&?ISNza`=o?amxX*BpYRE6X7xT@DO`{+`ySefpn`C!M27$;Ig)vUb=RRf*myKT72Vu}B4Td>N{ZTkUx`D}qnJ68bw;r%8apeO@vxdWysPDu$A#8f${`J{qOrw+kjL1}W@zJ!_xVUK9lR<RuQfSXXki;kV}K1DkteGoT<i6XL(MNsBL5`c15JKJzK`4wp<EQNEr6<dz^W#PV^97neBYvC(;hGGb0MJ%u8rc7e|j@k$93ld(FX=J3O0(aZy5}zCP0!oav(Be>ogi%IWM9mvQ-Q!CNPeG!jT6@YGQkdInePMo9#3=au(=Eiv>dBG^m(qB>5kGh7tYOm2DwI^uZBa<vELK!g_%*GL8k03Kp>J)eK$aBb7^DHY+0#v+*^$khfK%a&$fqxr?4VMh6wxt`CoJ2pOe7goFd44<<M#Jw%670{jQ!2<`HeKsZ?<lFo<l|8kE+N(C|23+d*Uf@DY-t>z5#FRg+ew#1hUT&ZoY?4;!P0==1`MMRx;i*)mQZa&twk^_~6RCd(gcX~DPUr4#uH60!bD1I_F(7rU3N}Ra*uv{s1n#g`?maGPvIbAp#yxO{awt*bH-`OW^X+!-N*YQ}rtW~T9IPSB~Bv}m>5e1$^8mo@sSp3oBvwImj|3w+du0v)io&dB)mMA%4@096#BPxYuS1g|mAt3+&r@rLey_8G-BjD(w>X(JYG*|&BF+)3Ff0nF<aQ%?Q+A*<%xQlDHjR65IH&?3)h_r=p{qTGRpjDz9+vu1tt<Wm+IG?WkU$YeD^ajPx;q6#~aqxV{hnvZXFYY1q;zW>Ao>y8&9wg~Bn?fyxI|<ORx&+L-Uvma_;{3=Zyccg){1Ebb#_wmvj2FZO-IFR~n{WpSk1@^9@au5yv|@;*U^9=+R8@7_M=f7REUWZU$-{EfPtv0x(c$6cu4o7`|E+Ib)dpU=*|mx!QVUK9*1Cc@?TPr7iFh`J6oj!PEAYdZB6?V`2^a*IzPX4(YOFv~FjJewa59a^s0hPk{#Zz2`o`5p7Y1g)I!f+pSG33cqabPUJ#K-Ke9;g(wP$^SgqlC}grF^iAg6Eg`AbywMEE}<&IAWZKsXZVYM3e&^{t0<)k73)9)Xj`y-A86ySk>>-C^0ZSLx<3n`HklzWK%2E(nkkW3AV#CG5^<Tx)Dcv)sw0^rh9te-ZrutB;S>2&=tIZf_{s4gK_mBKXaL`DI-rYggjEjiz9{yF`zcb8{M32T!BDTBf8l2@PMdDFkWc%r1@3h1K<w=J^(o3J%TyeBoKLR!EDON`Wdriy4-n?O_!;#YoHM-B#>Io}pqAn~|=;#5>=g9jPZ$y9u(5Icpou6JPD0k?iMM0_u?z3Y2dIieRBWM$k-(s0{${(baG?F@$0WZo(CXU;)+5_%Ht3PksRX8^kM0W+V{L_KopxWBl8;2=2Or@9yrMQc_EjhzOrrsu|?!SL)5X1G@ty1TG)krtUDl>2E%cJ(;CTXZcZ5k3}P;d(Y`)gwVnFktvigc4U^&-+Oe%7kAQ0;eTxT_}}mMi!A-Iubfam_cx<#=SN#I^~dwOLMPm&P20_<KViG*{@ky(pOkWLOZgnK56UV3`y-S-HJp&@^F4R(WAyJ!I&Sx%VI97q=wX78zsK3{``tt8({=6o5lKwYcj)xz^QTWE86}MG-}z_D>ake0Zmpz^s30JYw2`)vwh;%?Kr}W!nR;=)trwvYeMFQbj3=D7S*yZD{TgC&u6}@YKp#1ou9p{N@#!#eg}p74xtjIapxD@51_JW=fIw8MJPj_Yf>1R|I3Kqp&7I30eR*pQ;nD~DCbb47ldg>U!|5gxnB?t17X<==E~<HaQhzPgXnvi#>S}i_*;MsRH$m6abKcyiPgPH{Y7JJFOtjjzvZI3%x6Ed$jrP6QrP?Nsb5d<$);^|KNv|K1Y66-}saGU^u_xDF@ye)-D~Ok2)ZOTpSkOr<qrMCVtVUe1A?6VT2oP4M`P=BRP)G%_Rt3RK`M=subP{F{mi3zDb}}+xM_3)!+I5qYCNbs`Zb(#<>Qb8Cc2;Y*)_iLzKA&sK>kw#P)hN3X743};2D#U%Ir%%{J(qY@wcZxyjL`GRV`BsKA$foz4$89}Qw8E`dv9W=VoR<|lhGz>ns}ybtV6Y|vZ$7|h+F;*Sww8J#p1JM2|~BcqFU6C?Y1Q53gYVVXjY?Ir9Ras#!MzNr%cAFYpPgQQl++HV{6;XF6DCJ4PDlX*j2pQciyfyb<!A2C8A+091~23<m%<xo8^t879?at9UxT*g%ZlJ_EUAREKs$cDoPEyr%2V^q(q;zD!z#YMRT>QL!z2X+UL`83AtQqh)d`aT`m{qlH?<F?SihZtyNAUq&0Wd;I!W>r%;>w6Nso?93jaAwX)jC8I`8GF4vp6I+d|!QS*ohX?n71RO{gC)hs|5bS`~Jz%BF^#1qomc5so~sG!O~wt_5cAkc<XJs%&OWzM*zov+qqjnSH=44a!`a0y*5j3beiCaJdMyKSll-&NZ>Y~a}S;$Y1;+PDz4_WjuG$1U**<H=-W?w8OgNxGerRMmR4r%&9Ut0t_P&)#!V(mb-nyV`Z1&Z%w?(n+jL!h~`{BmQRLaohi*Yp*2i5vz^m)c9F4wMv>~&)AWl;lyEVH_6zH&Sj-n(i9yPrv$dFT5E8*U8AJx&4{U5kVdR%6p0cd@KNb4U&jYGzW@8!Ozcj6{#MdY!~iT^0&5wO-}hVl(FlHTqN@q*hW2JZ1PH(Py{<kC&K8o;x8e7DE|*fdUM+n7%du{#h$M(GL>HnCQ512AZ2!LK3%x_Lk)k5iWQ0q1KKWcT`<4u|vRgAq^Ra2oFq>TrCPTttF4h<`W??aG1UI3A1{@nS_wj56RfB~K5GEd!4?d`%sF;|5Ah91PUe51W6DsgPST%_;^=}FD^qy$k!=CLVcN<%q7DM(FCyA0^?mPInN+5I-N!!Nei_#sW?*5{isBc)G^9bo&hGW34UZNs4+)**kNZEuG(W(t8qAZe)-f$QUF6v|hN_C@Qcx91RL(~u<Y9&#X(I(&YPEJ=t)C!%-m_i~#S4!$sOz2?9i&}f)i88s9m^4|{1SNYt&1xy_x!OV@?m3F}fdQGOi|r~YQ5dl+4A^|4>eMp0VLGbIX+lR~yi;xJRE^zKIBaT$x2t`54K70g*|`iRgHnl+Zcx6~-kfeb(?3T^wPQu~<AK`{)y#*BTwKVIk&(eH)4!uSf-b`nBikMx9ro<_Tzl{6HuyW;zGv_7hi~@AhtwH#4d_j$chvhJSrq5<<7n&AGO$AGrhn?Ff9Octs1ch=@q5z5IR+OXI+EI{9yYWXF15)HJ^I+DtWYTW%ikxZqd%Wz)5!GQqwf8&A$3#2=pudS-g!Sq=;-8s?Geh?b3%XAaTGNS2HT(A4ROSp=$*Zp&i7F^UFP{1!sj%~C%4~|lg{qxOCgo~{7nn~9^EP9%NV;Ug@p=268fVMde4nic8m-mN9k{0!pM)`O9>1V4l**_g$I1GM+n9<te|u?`Z!9&;#`DrvFYl=2h6@%Mcn&HQ;)OVpQMp#hF7h#0K!HzghIATI@>B81{WO{9AsqdVyG}&LV<#2!o-HdLbX;9m0C3{6(WFuc#x@p9)Q${7Lj3Vsgy<1wQfdgke!-OVwMc&Y9KUj3La1=p(zFp7+|#7q|;nXIJccj>M?>mH&KmU$>{xlsl31ULpV9)U)`Gy!u{_#f2+yf5!}m<VW&d*r|dN3$MHo=NBDe0|BQNsp$ETu6GHf*_|&=UuNX?G<8&K|M4p9BxbQH}7#}<HNAAe=_6*5K-(zhE-M{JW&v}O$!hJbslnv>NE!*GWl-uvL8NP?pF{xbWbT0hJvHeAl{+x0@IAf&!ADiQp-kqk-`+oA=et!HMS;i<Ko&H{g&--<>xWgAOB-HF(_kwoMRmdH|Mz71eke#FxMG!^U5LIN5;4l$c5NVj0wdu?o?ivL&qK5}ep0@@9Z6db0&_uAQ7psKn)ZnDhu!&@tXzmD18fAjwRnRF>(LCW#!oR}jlWyXfDontdg_eAH?pO`9*y_448g#No*IBfw-y)BSbh!x5!_vL}e)+1cek_KA!379LQRnzobgFe&hVQ+o@syFo(_u6RbdZQ1On@aI0!}~y(FVLPC<#P9Rs-gSv%!lVU9;3`!LX@kcRF*5EQArOfel0&0RAy(jpx*=7Aq;DYS4hWH7Is~`q8l63Q^mz>5Go&jPEukXVwz8VX>B>RXldBrZIslE>OTQ@gV?BgN}wD2FIXKL4^t`L_};P!vqj&H&rzx4@N?B!K_n>`dpIFhw@yWt4=z6Bx-|WBjU4?g!G_0HwgQmC2jUMKWg~TnZ31r`YXMH^r%tV9&SUgqzWiM`VwfnbBmAC*qWRjtH;vBfu&22lQz?en}kw=^Rs1bS&J`YH^+<-Ad<T79JO+Q)XG>#ibVO!sWyQ~voW~X-S63rqisaI7d7T%QD_q_LVyCa4efrgOe`P(jU!n0@_`a<MnhG>qr!1@V78;8A=(a&N(52GV?hxJ!AB+oA=r=rPR7E~EIl$G56Fsq!GKsAm&`R`!UPK{oDY?c%4K2r&>R<FGL;SqF4hH3rUC^Nbdb<2yMm4N=~&eJX*M1O5k4FwL;#_K!-KIb&F2H7;iF*yk)@)Mz`_R0g?ZK`gP~|NEM#ajI5fV46Tx-n?5J=c$48?>=>`KHizh?jv)kVUkGU`u;PbEn!-I^31<F{Sc7S*|nN8)YEX)Lj4(4KUDonUIAC3R;k*T;?JTRG!g$WhXD`2<)A)=`8P~iZ@=ca7wU@|D54i3n=TyW_C*<>gkR_0Q%U|pQcvS6kjm`i3ugY)6AP^fGy7etxaU<f%ZkIDt}!Le*CIx0Yz3=a$i0%+sfWkop_2fTpt|8A*(I9F6In@Hp$5O`o6bbu)+qSj#|qM(o>cF!YXAsuGLv2z~=y1&^O@P3!2$gheq;tpKh4+kJTcRA#B1l;HL$K}Qt#xs7tk@w=pZ`t!BydRL=4Z_LMbBa^VEJO*pKJF+P3~DgT*_n#}KHO;lIpw?eYx&FkE8%+6*uU|$`$sw}%CYyo_+Db6=tinLYTBJ=^o{t+Nr8S5k1_6aCh<LArOgNnU6)Qj9tvTdShgwkmO9PnRQ*uVXpzZ|{U4`u85)e}`_jvLvo#lpEWm(&m(OQ=KYTdfFO+aH7-N*X6)oGT`|FT^Y#5oqJfnR7%tk}K_agsI%_m<DkeA)BA@Gwn<=1dRr=q9<@6B2yc0>791!gw_xZ8JQn-2@-`dAz|8C(c{EDjriM2JUGYamda(Ae#w+iYW#s-ae`((Hz#$#A4h<{68YcRf0;_6zsj%Sv{y$EoqYx4=T~wUPMPD@5I7TWiqCZPG?sq_q?QF}T&Rgk)GWAC3v82@d#CD2zhs_GXa2d-37-YcF>`>i$0dE#s~nkq7<vJ$Jr_VUY;8vuo;ACsOMgqJ~(^%IP_mJh9!glhn_1(Oaq@Hu1@#H*3|2+K<qu*wp&F25L>s=q8`m704qwiK}8a0HJaBCM|T;gL%Vf`B(<iq>EZx+}{1b_*c}vip`c_vo=YsMW~n>U02dl=zeR}{<-ZSCF4}hqVlS(<8Y!!Nvl2#E-DMqXFZN5=hE4V-KlLm=O_F5r0;sM$>$5d?PPXc&_#DJx;J^-wVQ2Uq}?LipBtq|Yc^Eje10isGeaqt!T8T{Slf1SA~xOOY>H%%*{8;X?Rzq|NFOi-Pq3^i>p^n6Lnr&Y``Nu8K<Kc+<#3i$fwp?M;DQLViEIP$p-Hjbqpe2M9ByovMM0@g*~TuSPVK05R(7Y;pm*5T-C8AzeY#REj8~|&g;3)!<#X63Ddj^ZvJ@<;3`4DZq2Yv<MQXDus|&p~X|k!j8XL<cJoGy!mD={;)Y@xJYLx|RkWzC4MJ;U)QtleHZXIB3i;17(Pfgk^of(Tntt5_x@0dg_$b=(ptt1mwEucJsQEoIcQ>~UXL6EdT17lHOcU7zEsT0q#j0@v8IB6ChehjBFl-(v3iR9VLwN#xfXR9PiX`-yPs_EWwIFX2R98L6zs}o0YI2_k5Crwf{c~v6uKAbGyNM^eyP0gxmSdvDPY+|K9DoCb<9+fC2O>9F%wOA-^m~;q{cqOI`hGQ>js;-c|+J_Rcs?ah>xvPtD%&2yyHpJZKtCFPINK-?ah)b*@F-Z9$c~p%InMtA;l&Fk!6xT`W2-vYTrYch{yR1nXyR}(Z<G9Oqu(p^C2J?JP=eK<PD2zNO^_DME3L$+y-)y=bW|Yyp9e$kiVN)8LJ$6q-j_^GR=Z%G<f&4t8n22zqXUhjo@vmRv{hQx#;_;(^5ypq`Bp&@l;8s>j_}nhDl}2VM>B4QQ+ia$WGR>-&3+FyE7ZQ6iMk!r3o!%jpg$lp{2hg3qr|?bJa!w5r95O_2<NPV(gHdu||Iz5uf3l3uW%obz7@cv)b_t{7_o`uY{@Z9BbYyutkFX7euon7em+g<fch|udZqs)Tc`iT8vIMB)*Z4J?0RRA?0h3Sw7#<Uf1oCh+9uBi8%=7`|VaU@<kA=vwS}-&O;tXY^QJ}!UfCvmANCE&Q?piGusSl2^3yPuy=+L8_GoSR$w0fMF4_Lc$4k}(vw?z#zyKO8uWBtP@;QsI1L;_TyH3?1Y0uoGnVg58HI8)TEAeDAT&3@_eT~TL#d%4Fjsyj|(>%L15VI(bL@L6fFgMY@~IQ_JO53Gttu*hJ{K(06yEgQny!y}DQ;Ohu>iTg7PsHfWH=O}K&v-kte^(huc0)7_*O*$f=KshM6n{;qbA^}F<O4S!)db7i7dhmmww-7uTtho!Ve~8$1Xx=>jBk`rqGPB>UzbX2Bj=tY~p2s1f`YBTOHzy8aao|@~o&!Sovu!z>Af>7QliLChM?jbc7pNi62HRSZzqKyN*TQR9*r?|v?rjyXUZ(@V4o7N6L;1qNZ^i%&DDXdsHVM7$n<Ue0&Id#aOqX1Z5dy?v`vUpG3;p+5fAj@${R*3{(tPJejgR$hY5VP{>N{KjNcAi5(OWEy?GMhDV}ha}3R*0LUVGq8Je$?1rrl*(8_07<tCaG<a|lsAxA^<&DZ}!q!+kl#TUkL;D<}OMnDd-l_J4|Q#SW(ER=TG(KB{Ej(g73C{Z3A~vQ5)VYfeg|n|W(=^LuAjqC#i_nQoJvu>Q;DigT{LbcqD<Sm==dtNP#R7F$0~YuyULYhaM~lsVEy<Wo$X${W2JgD+%%UJxSN`%gw=86Pe0Z4T<}9?$N7W9IXc(-*2!gXuPp{a}|`4_gPAFCOR>^+0d8^)M%xAJt6Qex&wS_60m#Z26Yfo@qNg((RU(A+@HIa+MeiXh20#otQAxmX?9zzMS)#w~dxfxsJY9{ffwUAlabW=N;beo{iTtX!phjH=U1pRt1fWaF*xVCx*P-r+ENTLi+UtFRiYlrfxkqz?#~KL@|@*=8<Uy+#EMp7v^DMWQQMX*cZzTe6KYG$n@QTLEv~Ynu(CV4@9R4M+&w_iJpWsEahh>FdG^m4t_u@iEv@t>G+DLu9|U@V|WR5<rlFMA;@VM9_04&EU?9plg<Md?v5m&4H{}f(zyycw8*7KU1+HgMdO)R+LNL6XzgJ?z~hFy<?&-yHwO6D{O?ye6q!_Rc)_xTsmbW34hEffOR*i)Zi}IP-(q+aHn!9k1kXNp4@+(o>Irm9b|L7Nnq4vQd|(z%mAAy+bpK&tmVBg^_?NixsVAYTRS)cvp4x*A1A~;$IY}h(&cs`&r&@bmgDhNPVmqRm{VAsWfHq)TlNF4=+jHwNX|pE;xith)45SGFyu!Kd9DUA17vyh|sd#9D>j17S^jow@ADgEdH<uMrk<2V~_`$TFX?i4>x1x!>Zz?#|&>k|R5-3eFu_2O67KQ4N)SH=m2voh4){<#=NHb4~oM|0M2MY}(3>z|RvQ%fBrrVIQO@r2037R%sYAQ}za;ZW7Rn+cw#9g*5iCVEn1wB{qNC!D#8D3g|YJi|A^D<tO&KZHka|K?tUb)xg4A_G#RjB9@T>{`v*+)fZ&fJHyIRj_h*kVen^^4L@a994<)QY=4Pr~{WGg}6Vo)b~tHoJ|2Knv|cGAX!u4&#FI01TqYl()I`JuYP~k6Jg&MJmk|N;ETcS<JffVumrD|N3%^uM!(J=dhh47B_bA(2lwAg`_aX+kD4;w{YcqtQm>Uz5TJ%OVFq%93x65Yub%MYu3jb^}E+a_^&rgg*e|R8MB<Rw_na!g&;VJXA))bT^$0|>x^`<ixU3^aih9whi5d-X3bFKDBett;;3!s=+&}>b*O*6<wQ%W&C*BT<P?F#q3ZBzTU;RLHML`?8H}BOBM#x}GOpvlinu^gM4a;q8APHyxGu27ENyWM@cQVlT_19zm!jNOiToTCoNmp@ycDt9z_2tqZKQpO?$h+>ZCh>C=pEqLN|k#bd`ry!AX-=VIkE3a5l8pO9=wcO9v#a*zwz-y1Ta3Z`ollFXd2*`kr{H4k4~GcN*!vX^EeXtIdza(ajc;GC=vn26~!J%oIW@`Frx$VaUZG?13_{R5*{m_xIq~+4Sr*YQrV=9s)Mz{q_o)A7r(?w683~hx!QW`NOwVyN1eC{?<H`V3gx~V&|V8JgBCU$0OP8^NF>oKT4WUsLkgK)9iv54rmxoyxiY6HfZ|w70!penf$LD-Kd&5Z=T;nR{YcS9^KP1gfQm-4cz7~QHYJ`!2=Uy%MkptLQXK*dL45de!aq2aH1}MsE+-y^qMRK7>bVe9Bu=U&1mD;ZmA>%fH1R+0w9nt8Ku2rO({EMbGS}wF`YCbKN?5Y;{!qhDFcq|cb|GUv1&&3bep9w}(JvmEcJ5fsN_q|%NR|$iO;>zZyzn@DD6R#1;*)FPxKFCg*M)EUZ~zBGvUe|Fpsn2(_eHYa)z$+5cdLTp179c*Z9UsLf{F7X1>vdPCBpK#L2n!LV)zzf)mzEkgo4kPI3ivgaZtC8u@{&2lvvjK8A1xgfD7^MGd#KXEc;X%OF6!R65#+_Dj{dY%06l{Ot=D<Jxv%9I+A8`8+}!NZzJjjy<4kDc}w=ft6XVCkSkmn;nOu-Dr_C9y~$5)4g!4vmxos;EL#gzVbT~t0|{%vjn9y%y^W<imIEekiai`#n!<XhuG~pciO8W+RbSJc`rx_Bw*7%dRo6MZ**}3t#{O4=+<8n72&Z^T_s~%9L#L2An)fmB3*VW#pyb*MhkqAV22tFqYRWxHbFCY!lf<LhlVGI&+3nGivl<B9CS*TVqF6u~rz~rqJ4X&u;v)Y)ZJ%0Wd=oX9ky^+hGUKsAT`pXfCrX|iz&qBcU3!k4Dop<a_Eicqc|}gTRwO%Yg@Sl5|FIiwcL<;r&4bA!@3@_ZN`yQ@6q<<Lt5#X9J0XG;8mL3D<c19yju7d0s7OCKXAkL{4GDY5|B?=Da6QE2<Wr{MBnRmx)f9WWh?V*WwYLa(PBd8+bJR|zWtDXW@6|MqjF%PAt{dUw^q!;(WVHQa==~bSGkuB^qj<`2I@LB=qYQMUQoMMf7VLlC2mvib;+WQ>s7T`4n+@4;9=1LKEyo<LVvTJ~_nG!_bfQq)wHP-)H{15jz3{D>)2?0#7Hu=2H{k|i3rq~nvNGeG36r^{zSzMnA}vo_@phkT=q3s?BTLn>(=ksi<k=qFHz~qN4)mh+dc=hz8TJ<hDE)bM$hKG=$hBHWLG9tDGR26oP4S+sdrCd}Lnx+z`1>khg6_xip(v``e#A>+D3L$!TW|Y|(3-<=KH*g%R*-nFcqj>c^I11|4$@?J-1le=%CaA9Y1QIsN*`~>ASPJI?qaqDA4Q;8o{#gJgHzGM1mKg60`Sn|&SH+_JX4$Yjj&tE^07CCkkGP%fok@amvX^p%VCn~J{*uT<#JTEE717S9y1~%{B%g8S9%sgX_}%~;S#c*{Q>1=C<2_nN)A*K%FO7R0CGrhZFVY_G@xD3Fi)uBkABIF$SnF&c09wDdo@Ga(B#|Y59WGYZc$8}CO=;AZJe7-#Cs#~N1=W0|Ag>#j{y@Y+jio73Sga@$X2nPN<pf*5L>k;<o5;r<XrE1@{IgNu==pIZQ!r>)w(%&^eqssWt&`loF)E3F!KYbh&@m;c97FWD3`9rR!7CS|5J8xDYtdSWv5)(R*7k(xdhlTHlo`u>_VPwDopj_lfEZbgBo69DvL4)&^g#qivrW<3yC(5vOSyZE*R4H)?UdNxjivTu&5<t24iQX$`W_5oY_`c!VAfAWcXo-aQjzIG$+-u=z!i7{Pn#-$H__Zh~U}pEl(n!k9>;}H6O%ZG{71iA`X_64Pb%g6=y$D3xl{bge(*=dn7dx7j+eIgr6u}t?|&xPnhEEXXUOuDWmN58D05vS&JR<(dJjrD;Seps*pS7Z08`3plKzb>-TL1Fk!E00uBUe_X28I;Jh*fW16)4$bSFzig*h(hE(sSF6TZ|xi54~T=osXXmb;|WCJkeKubj9z@)WwCzQJz1SHlYrGLn`YO7g-1?zWRo$}|*cFjs-S#)(jkTQfkivQ3}I06V}-rz{5Tx#jRY!lttSGxw%NQ)hAL+H5QWu5_Hp#?4U%ICJrJn@up;Hm{6fk{%98M4BIW01DRniP2^-kpffCfyNtV-BxXdj+N(n1?d>`qZcKV>FGOqiMd@Wj_-dSTjGxkv{akqh5X;+l2)SA+9{;Ja&&+hh0zvfGxlgVJ>+|)h*y|t%E-76M)U^fSs?D`g&*X=M}Bizm|G6$o@se3_&@4rI*NWr2(UVgi;^M7%=sp%;T&8<gx7!d@jQ<*ne5}^*wB7a^8l;pp2R!!YABfgIh95Y_AN>r{+y-SWVq=l?NnxpK~ljtMR(Q3QF*WnyoA&EKn>PWuOs8+XIERwGr0rS&*FWI282rpI(YGy3&vp3*u?yIGAe;(^<<ORUaa~1e%M7pfRW&#sjh$K`94C6%h(Pp=JSv2y=6gkH66|gpKj3l`R7+dW&c9i#o0m5APLDtF^7WbkD&6S<ZDxY9B4Bsd}x&y~<PvT$Ur?%e7DPJzbKEej=sgo^Ba&(|K*f%DWMhe3q0A2Kb#E_S`TSKuZNn6gej7tm{K-1wUS*=($8YH2EqMYT0;UF(4gzv&0y*riSG$gP}MVLFYNBBCCLO1m9&E+GM}*g^J7o=Int20_;{JP#IwOJ!ly-BpbMPIu<9BF(&#F^iftDAO^tBi2yP?z_?iQ(Qt3BCI&k#ICMF}KaTO+K)8@k?lyQ(KE!<mSML{~)eo;&&{yBY6m`9wtRa#;!1BXy&df3SYs<&}LINivryIEEfIhtmA03bj`H&0*2dm6cRA;FVg(~vc$=MR8_zf!PibI${gp&X<mB8wh2~oA*7?})N!#^9!wLp3y$EED`R3~=q6Wi>=<skYlcF!ZYYz`pvfvOjTcR?E0TGg*d?R}AJgYUP<!+Z>ML{RvF=@$iU10&&W=S%q5Uip(hps_rpADtH{KufZUlsJBw$fxon-?q*u$uA+D#R|BNQ6NuFse#_29MbY?HWv9BS(EX-JfibBw!(=C!inC?C!MXte+G|2Y+AsndwJ0Cy<Gis?UKkPycOzvBp%<_xq*%$5%1`$;$=uGkd#=w#fgf_vH&#c=`nTm5PDlhO@agv=Al6fZwvGkO?bJ<DOl`EgHaKWx$Oa+U?)7<=ZOAXlTHb;!pEGODrzDDRvPLX&ij77pd(;~`NsCn{P=r=egyhc>L-71-ST(RE>`<7#ZN<vl4}Lm?0MfjUEGH_Yq2Q<U9&x~aI-d-6xn*bacBv?2zC(Pnz-Hb^x*QoP@zM7;~#v7q7p&yt%jw!C-<;R9pUJL-K(xiqTw)JKDMVwyip>}agCs6%@AD<)+~{c?I)EJkZLC@E>;Yp*)!6?Ze<KWovMthk9?Ua^OjP`(g&1A53>O$)F=C>(_jQuopg*(CqZDfVm;eyX-mAW(S7;VYq?bgnTZ#q^%Ei`AF59Hb!_Q|vQc*GCQ&Q8AQ2v;U0c86p7sw?80=XIqctir7^e}oy=c)t=WrIaz@#H?4(BMCHIN6I*Ho__nx`40tGLLnrTwvZ6LpY-e14x@GjQgdyKx@M-8T+`g**OPf5$=A7uGr}n=bkG+aO~uXyz(9c*p<+SMckp7k;X$wxUzRX?C+-V(|1G<2hY6Zi$<`T~bXRK^BY_ewK)}snP!r+1f^(>Z$rPSN`%EW<lu>{aT=jh*wv5HRkX{P&vm&vG{LGS=3x271F`hLq;jRh2P!Z5XnZSMRbg6`%^eViPImL^3)O3pkWC7dmwjVOO$vAis-6LkV)PO^RW*U^penN&J=F(P|AkxP{-8hXZ?;*Xl3YEpON21xskv=XK>yuWYXSMSLY%*6a)m)B)qh_<R86SUdzXwCPs6qcsCyQD~<qch&E@bQE(bsA>Rz)EFYaa!-)7{Bp$ek4Wb<O9HaF&V|(BXBYcNqKDwk)yTW9qb+}DleXIr(hf;fLIImXz$lpc9J_j}D<FhYQ>e)B9pX|9xMmZ|!mc6=y@8i$8-MeLo#ME@%iZCH7Qi@~(<&<US*SK=@FE%VgB&ayRWWBM2&cYfad7YO=c$g4JPN__c`|WysdIehN-n0prYP9+FdSpjuE@4F7Gtq7fSm5P5BG|F9lw4GB)TA%{)Hv#W3D?N`o#_`P$L%EO3lEvbpjR(tp@lv)laX>iA+<x&`amqo5mFrM{bCo$l9&%{F@Xy*v98e}v|x3UKo16Fnig=Xa%q*=O(C{;jI6>Y)8n>c3rvx@U`bkhOXv+=n7?Vo0U>Y9@A|3QMev`?hZv%C`7oJnBkavZo@|yt|N4)4*sM9SmEgT~G`?g8gPm5=4+@*-UL&I(pq%`-4QewnT~r3agaO4c1>N|n)P(WERNbyck5zfYr))i%%@Pej4xGau4>abf(i2{^(8z`g6V5*BH!iwpHz5WJAw`Lj??*onq7S?YFd<Vc@6Td`%Krk!$v!Z?oQff9F02kll?t5g)Z@8hfFlW9+S$~kR)61)YW5N2o7;YPG`Wr~6X>}lh}+v!{&$T=b&NqWax$~a5W38K7iAKK-E5U;d_F5xC?cb)ddMzIABGGIi#)R<e=&$bu{MA?b29Y@%4|#gp5)dtTzS;vs?E(=%bNurxh7JW(ox+{ZLmx8sA!Z<>6P@^3t<&^93apo?&6Zcr^g7!msmn_YY61s>2cWJWwx+<zXqNdVgF_fT)-jLhdBkv$q3W<tH%*55H6wzQp?1<pM;#F?Xw<avEE1r9Z}~f(|kJs$^cXFV>1st_Ztw0o9KX_gX+qS(|iH~)-AtEM*N)MB)h3sV2lba%`9s@od)#Y)Rli)7!MjNHv!()U{u6E^%#7a-380I?l4C9cA@Akl$^{kGyvICh{i&<+rS7l6K4^35;Z^&_Sw}`YinbG6qKspH!qLnMy#&rR7f4z^D84X{dQnN(6ku+5CRzwClz>)-qR!%L<2mTvOEa#;wDk5FN<|tmzrp)z)-hWu7?IA@)9V5a8;b`Qbx#u^^<Vgf00I|;abl=rXMz2Y%sg&uHMSueI!;#=Zvn%e;^=Y-fRRRE)l~QJ-jnO6$aF3Dg~p3gQ%&@HGvIse*H!g7SNQ+H>>7ZgqWg~l9rYGWY9n>F5Ns}$b{ZFK=)n0(toAL6gVhUc$klErwPGFSM{XSs(UHFdddz2<m{WAXMGWsGS8}SK1gUT&pl>QI2HaEH__S8v*9b^G&OJDY;Bb)0+Vzw0Z4{LTpIBq4DvIpZ_9A!yLg7h!n=z<o?h5<Y`XeGjH^oQNFI5|Mqa7|G#*WQtyx4j^Vd}<1d{_lkfdzeAWTxJOO45^I#vd%CMBh*OG^4IRv(F+TpPQ`DND{Y0a|z3Td!@~7<Tz5Q8$n#LRDk(o^LBqRg)wE4c<MJ&vaWFNMZyXt>_i-_rFC0yh#|qa0@W=Z;**a7gA3N+EML^@%)%67Wg^tHzXGrw^iuxE6V5D>;gZZ=QjI{i>0?;&o#niIwY>uA4dGpUp!j9n(1z!%wMU(maZ5fa}kdpfOi+Ar><%>v`cbe^-DbGvRwSzz;^YzSKl^M=O~jIY;I?3vJReBZ~5)rWPbp+s<K%@akk+?f<}ZI{k~IR{Tw?PQ~lRVXlF|@Wt}89W3N1*Pv^>~ocVvVk8HLpF#u^<hw?p2nKBhtkK%Ftn5`oe@gJVx*XA&>BGW2IB4hO1!Y&fURAh}z5=7W8>-qts?LZGAySuenkDQIp3rvvduTD&X0)IztqT<PZA)1&o?_BM<Y-|Osr%ne`0xR#_##EGd?m@F#Om8{=N3D4Pcz%LThP!b^(sJvC<8F1dYabv0Hu+_Wo)}6YLSq;Rg8TT~Mtv);<A=MqMFf@(Bk&5rRtdc&Wb|{L(!~ws&ssKlaLg$%`~xo$Pl+SYI7n&^m*OeJk`OVZ!0^)R9pA{qUE-*qZok;6fpxglHMJ<@{kCuMPuuO_r4N^iNvQ<sQxX>+2)u6~i!TPaOkdk*R<Vva@YEPu5potoMd!b|%l2pmXFfVmdlH<*4pZ7rnWIKeJc3U>zI=_D<j5RuZ<t0@=O@!lpb}5KQ!0TORWPe_!34d=6Sj(hp;01Tdm;QMpOK?Ujo4Fbppa^k^F;Xscu|m)14pasK&p8k-k;B=DDWyIO)ZQ>0)bM8QZ2W;S1L*EE`o!9LfZ~lo^Pk~XtPN<Sgm3B9u!`RRj>a7628@xLrT}wjS=C%UFJBr1*RZ-tB52j@B^-ZC0Egqqq@*aNpFUeE4!CUqiBN6%$Y$_mvw)OCoa$=5(_#kh;Uhk;4n${5hN7Z`=G-8Yj;*HCe9<*%^L_;$A<njdAfnyHW-vv`FdpM5^UB`uC)!b{>SSHl_ha{s^}zyZSGN(&_+Y8kps{IhcW}tv=Nr48IVJSrZ}a;8$p(56*)QL{oyViTELr>$E=uDAOD7CX%f5taq}2jpwAb|(m$ft<;WGl$fhMitZybb$WfQ6v&o3TfnMrHGFc!>Q?Q3%ztL$f<5v<c+;jKMGjG7Gs?SYe!*$Eom~xcf6^eR8##SR1Q4TCf+HK1%0H;O9)gstqWZNPml7Vr4T_)!kERMSWW=UHKXgx9zm4_c$J08)5LOQU7NwI>WXrz0Glv9f;5qe-XISX2&bBWc(!}90YBP81XOay2JZ*?rq(9A`O&78G4y!fQ&B|HfeliL@9km#!43v`In+#L+tajXJacJC8c$d>o4sgKxMcCic6{hNV5+`_Iu;P}j*7oO0s44Zjc%x98pOU0voT#*b|WIaQ!Kt*Mu5G%KNa@l4IlQ>B~6`~&Bp<+;~oUVgd2&1Uhf3MGq#qnS=(-Ud_`5I!9>9Kzhfst^c2hST%Q->!Nu5DU7XTjyc4$_)*3*J4&K%pRWDL}T&TnjI$Y+g!&=9WwOG~Z!wTgy8_x5726GjQw{lKA7&V?<^_8{IMehfHF-v`rkn3rWTbq&&~Df~UedL$*&K!8nDR$pSX!p7Sf;UN`A*!sVT~N-H5dqo-SSZbM4iAyVt3>m^)s6YXlTtbIF8=lo;~`n}|%;rC@&thf>cO@BgPLAAxkaBM6onpnHS9@)i>Ik@ZQb3mL#RP#MNTmtBAPfp8%pYs(Fi_4^h;Q(7D#-xeBas+2`WYb)Y>D?)ehm(IXi{rd-X;7Lyw}WZNoU9%!iE~o-8#@NcxnhKPCocLb!E#msQ}tn^1f$@$7|ES5WbOop9B!RWUz6%c@o%FHQFlbWOgB+r71>S;SbL#>IWs$MUs)XO20s-t;S5a_NyX>4wn{`uOc`$K!$8M!*kQC-K6F^gPpa3$mHF6KG6`$0s=;B4CuY4IAC{wKOHU$!zS{Dhk{&%2cGON<>+oU`bMjkc1ji|u%z)YwLCG$9+sq&qpOC}+?l~`jj5Ine?><0ZlwT3_YI~2Mnk#dcNg4C4-X*Lg6iJ~TRG@TGXCeg4M6t@iLCz*m?QkpX8x_@|I}IFRd<T!ytHx-zpppb`TSBZ8UYMa6w-mCY=m?KChlq0KJ);XSIxR-9DS^0CXodEtNvlw&=@1@Bo>BaAJFOnkWjxAEfYFem<uGG^og16A*SHF4fxfnstY+y#2&?128$w8NA|r_u&f-Hs;kz#OGVcg_(b~LcQRr}WQ;~CG1=E<fsTTT7D6K_sXo%<6bPWK!BBbrs6I=6whWdAnh!*;br0#?H$;0+HwL3~ptq_r8vn5CzJaf4|FTxZysfQm3@*W>-OL#w$xr2N~?AZ)1w8J-0C58DZF8QhJM<8%-Twe~pvk4+=7k;hv3!a(T!RgZ6hZK+pEG9>xmS+cfA{MBMF&%G~lg}rUe^db4m_+>TMKn;demTp5zM-X)dFShCai=ARU9XRJ*z3R2AR4Pu&--2^Y3L0o+2T92UAmy7?q(SmpZY8BM@u&|anAMW;Oj>kz)$j=Mdb(mfIBXHCwhN7F4;npZ+g5oQmx1EKKW@fb>|dC&o4g>stJ~tNxDuD81Wfr%7a;_wXj_9w-55($&#W6ug@HbB6H3PZM!ZAYrDhv!$F3~2PCiPhH}_NyJEtXWsItewO}X6Rmn0IllD<wD2=1k2rUQSsTS*(2f|$6z;aUiMxB^0Hb@JE0gi)5;l3$1$a81wc=bHY^t}zL97T}F+vJi8Wy>IizcWfF6EBIICJos9O{R(eFH*o1{3S5k$VluV)vh#6Y)nYVZ8$P-#dU;^oqXdzLjt|Feg%?^jTLG6OngYt{5lyNLhI0qv$V|48<`(&JRS;i1eiChp~4IsuFj*5Jqm`jI&NVml(NjW%5_rZA8yvbUwmL>Qc}){YA)-yE`+ES>#CR~AW24SxSDhUItAc@enFS(=z|Sn3sqd2Ta;EC*oz1YZq~4p?o%RB@-yTVITKNK-_&|IAClUNOPT|izt>43u_OT6MIiA^X0sbq-}=V8Xu|n0`%jm@{L&zgdt_Tsi4Bsf%D)^f4J|`0k~?>|8vZ05c=5G2XLaD6FEGF`Jh9o40>@8E6M*@tqf;or&jknS+6T?acHzd;GC^W>vVJ1ElOtl-4E+&hTx*!}M4$<czJolkK)M<$Z<DpYnn28Kw`B8~D_ha*T%BzKT7#TycAg97eig-k{4B)H;h4QDng7_+ii#+0*pXBKt-rXKLB-#y$zNGCA)h&2s&NA(&o3GvN+2unzTJ-Ud)4F?CmGiw$>b=v{1$e4)RJF=Xm|iod4qg>;P~l1%9Y@;@n|U|xaD&Kr~pS<ZvoCxMyE@;7RG63x*O%x(3=fI*=RV=;W+1MBcNirS~8xeSUz@QNKq~bF-QMU4#ltaE@MpnRfrr7*qJ{|eQl00^ZSqvHf9gG{s&jCS`m7De|7JehNAt`(~0wd(hhyETFsH4@^(let)3k0aS-1i<o5g#iSg6R;?gM3+_RuT7g|=7=wVYjZD(#NNT4!g6l2ak9m~q1)V^rdw5b`2-7j9s*9CCb>+X)FWC*Uhny1f%nn~x)ly&(rm1yOPCj;HXPaE4}mqKf`GGPh|WyVbY90a)DM1+O8gyhf5I@8K%?G+1WE=8i+BF6$8xR(BF7<8sXNL4r;K|NOBALHq(2$Ak?^)%Kd%cyBBk%iIeuSItlMRF7Td7lw1A|?dn3DG7YI!e;j&q!kdgU2Fsn|-jVEj53EZ;V#_Agov#Q+(H44#$~)O<7gS@~!ky6^_KBsPf3(e6ap(88RTaJ{ewnS{TJK*-v1bL@(NdCm_o40X5PDZGln9Bl_&r^J1}?lemJ>*U_S6;!q%3X43B6_lkRH`jV)eftMp19y<VeVTgW3t51FA-wvo9$fn51Ns#yCqe<pb7Q2Z#<^>&?FC*I}=`V;;@if9QM8l;Q+$^Ik!cv>~UQtJUWo<<;@T-n9T8+{J%fqLuvjd&U*V;2}2z$T*SNl8alQuOhNN}Wa7=X*6$jQ$Q;YcCZue6t#(!sny?kI$qp=13ltXQu9wnm|-Y?<!$g=-*wN3XSMNhx?unOhl}z|gQmp*y3p^^cEs*6mPVp}|>Ou}V(?Nn06w#A9vi+1Ls9qfX}b%VNQ`Bd!sv^c#j^wY9?c;$v`HbQ}z(CFWyT>*EFa2rb-Z4#Ni2Jr2n-77gUth=6=Ub%f4ve(~^BQZo{-Q+Z{k=c=w@A|ggfQme^DvP^(u37+I$T8?TI+l_~gVktf5v_d+G1B#p56{e}CRe?YW;pm+4fZkhrkMy4D#i|z!9PKm`wa1<ZHarWL;E#$^0w=-4x)Bjd-su`azIqbo5l^jeF__>cRa+ApGYC^|Bhzx0<C^&Hs*`VcGQC|*D|otg5h}Ph%B%oc`b2k<m4`bei4Es#!Rp9vUcstuvEq;C)@c`u;8_)sLynUzb9dTneI1L0=y{G$Fx0}`TRSx==U22CcMlXqlwJ2$DOZ%O{>Ek^yR}1N(Oi`S{*-pmMtSt3$V-KAbBx)6GHh`axv?zk@C1hj3cLkDyZCk+2ic|ApiBOmGq8>|L&2T0k@nRO%=7}wF&e9#^jUo#6M#FG+Q+s!h)T9dWO>FxW6f16G|%k}I~GzwJorCd9zYauJx8KFXEgv8hL^oT3-flGWa0d^BjrfE<6us7ogjjKnSbtaR&+qJg0&BY2*U1b{(ojZu45<GZ}6Qlt|*4>%zn!`Dg4%K1*_KGj4;_icwgz!Mo0#FIm6IZgEm^ZDRwru5UJ?ar3xaRdg(?&mqj|Pgk@w{-A4%-GfMS&jP2W&MQ@1+Fx`n{N=qZrDO;HVuH+y2a$6odj14Ia@B{_uHKtD1DZx5Z*|Lt!GMORj3HSx6EO$9k_AW~3Y~v9juTaX~=y2eGs>l+&?;v)A$Fz*2Q9_@#O+D!fX)mFPq{_llC9PN4SEa5{T(!zOkA#~voDvgTp&>1giAlZnbfVHu_?KWFVNWIm_Xbp^w4jJ`9IaQS9oQ(hWUq7Tk4-%Ik|TI8m^&+cVnRO(;j~}4SOo`SsZIuiQhAsJiIs#&>JPAJH%=4}N7@z=YUAN9;*t{KiW(Tsl~pmiP{sxTO)Xl8t|WL)JjJPbS@Xea=1;Y`6baZ_C^rp?<X;ntv|1;lA!~-*s4<7$7&!_6IC`m?eCdR1tIxT3J+Ywf(!p=7Q$k}E=v$IZP@V4G+Z`ftl5Ezh2>p@zNQNWcktlo*h{R*S7UE@D7^43Xz8>;`2IQ2=&HWb-IeYGaP!6T=-o`?&)toJWOsT4Ct@_y{1APtwffh{|&ecfGZunt)`!?}@hM-xqgf7C5UT2o!aXC~1{%i8^s3jFe$AGGAdW|c#L|*rP6f<tFkLzvmMG7CaCAEI`E^U&OL3BGOS~v*bB=8!vxM||BVlX>IBOx1Eebb}IezRM`EwyY!;w<R|nYnGaQMOO9rvV3#MvU_xHvUGF7$YlBt_p+1Mzn?eYcKrIIS6F#+*sK~7@&ffucr|0wukN$W<g*K?6pb{260SJg+r;6mD%YfAX0Be!EI}cf?EM`Xqlpw3ZFyz<32#Q2f3k9dw?niMy^xMN|o$%#a<Tw_(&Z^<hvhH7V$1I(|)E<NM~^*PclpR1zC}kG@e!i{n&s!*-zqr1Gs|}3ZY<1prDT9#|2y<=5(EN7aJS=$_rD$PoonW85EeXwj&e)b(vzf3V%T%3mL<Hyh6Vesvy)vsnRjQI0O5##Y_Hcr#**LZp_f)=fP>XJ61Qe;`9ER;{_<1XV@%Q2WXK|0-QdmtIoySd@~4hfg~}XtB_Qi)O?S^YF5=TA~$NhzkV<@aQlYY#7sfd!?->aQp8(_?t_^OsP-oeM*d6uRNN|k_cFIWX3&bB29Ek2pYX<oM#X@f!zA9El{rRdDY<<LF>WNoj+BiN0h;r`2dwdyuR{WC5tQd#5P89(9epRiS@zgaaL_WoP1SmjsxiBM`(78Rn$3#UhlO)AD}jyOogHS%_+ZO+x_ProC<)x!m>YjHwKn6<2}8$DZV99>L0=EnJF#opNpXaV<A!3ZRIJ~}DSl+AVWh2NAE}dyZOq*JG?<iGg1)3F5)2suIYG-xMINGwfc!ceFX*eiNM@#qe?@<M0~IFIn}7{=h%a!ICO*w`4X!5~+E#s$7v#t7q)in|cpfDTmAvRzh4TRBLqW0vVTc3oBaiR8M_n(Tnw8g^4xv+vZBVHGdNVyZKfD$zGaiI$u-IQNI2Ep7P6I+EfGbZSB^Q^n;{%pyaYyqZZDjHu7Ag2)2@da@$oPSo)6JWF1ZD~NKULxHZ_oufJYYM2wW_qpPYngyMooZoJc}DL(|Fc_j`6eUm!*4T4=U5BPzh)vkzL)uEvYOA(s=V}d`)za3HOl+B-zCIpZ2pU&s;V@TQaUOpCJCGZ|oeFu-wmuiDqAuf=n=>`+ZEpB4Y|EU;{ToMuGg-rLAZnUhP8dCR>T0WVo~)!~o$19E1+#9b)RX@-{PkKQ<Yh&wmLNmAqnv*}62Fq-JKI6zp^Hdn*IEUEkuBDN0*ohMG^bBG|xcB7;n7Qi`rucE;*8mZPGikBZU{AMNg<!_gf-h#^5R_!Akte}wx_gT1-TKk#R~U$S#)?3X*?<Nm-MvGL3qoqOKE?K~5t;}M@qj-B3}0Pr<>W!akC$(rzTL8|S<qI3U%@Z)uw!^X#YSJOl$0iE=Ey#^m)5kH`3&MjrDn3`<F6}hL#WcT;W&5qt}KNq7nQ3`2sPt3v1P`SGY*BV&!|Axsv6%Q04+No^(xeaJa2W?ggF#1JJ%|3?-{K;zCZ|FZSr3!cs?pYk)lcn)lvj;IZ1cWQT^8cqqo5MiaDzIgI<t)j%7e~dKCVw1+{q~d<vvBnwgU1ckmwg@KwRYHs-c@JszE&J_U^c?JVo*;2For6*4(wLcWcjp!3F&PFTCM`_c-xSVBga%^Sc`-M&CzTE=@KIr5gR$K%>+&^7M6w*CHy+yJbhv1IrPKzV{t<5;x$4+PAxjO8aL4)es&CoJy{=Xlc>8-C1`IXXX4U9ch!Llv)%f3_xh`Ct4Hz@Kg%{04%1oD0uw~j?Ca|~!Whii!t-8820{B)^w60*``Fgut7~2KaKlT{&*vhtrJmzUNBm{~Gfb#@sF?dE-GedkTB98=)u}!EP9(em@ec;N+jm18@LxPy@xb+>!*_ME0td^%>5pfC8i1sH5t$nMYo3FZ<2ZQ40;bA)1Dz(3S#hJqw2h9DZ*5@eU#Y*(XY!^Z2S@@8ktN5J!so$H`(v0yD?9U=J+Yd!k4zXu)YN7HOyYv@XFGVx6opjrVaf~f_W9S<Q!ncKk(7HohcU<r`H*IYSrKi`BJLVk8$8m{Q)`DM;aG#PO*IghpGRNL%+U(TMdN$daD<Gt&(jWJ38L~PT*`Vhh+h+`#u8GeuupVMyUyO^w-`c^)VJ4IdVJv!V((Rk_VM<cz`}JN5thd8qf<bHq~TjsT>_bP(;rLr=FB*IfZ*GjfQ~~TJ_jDZTYzTREV@VGB$8b!JJjbg$ex~33SB~&$AYAfg)Bz#_%~{FF|b<M^f|a||82)22k@XX%mn(nut~tw#7w?kchF(Xt{QY45Yup7iAV}#mIoW-tTlK14q*KT&HD(#Lu9vGDX}kIbe|Q{3Awhjt)?%770;sc^`2O5f{56FGkUJ^VBJDxurPWyS#bz2=#M+9WYd5PQJ?HE8QQG92ueUxgrr@MV?v$T0;;IryGYHjTA^7?UKD;2FFri%m#@y4cSViBGIkC>5AhPmi++QKpWR!pVFC8Rtc$2cZi84r0i-y~T$&(Td_8oc$gP5QpD~OYi#ffnzausSuV(JAopK8mDMRx&%5YFq?Lv?sF%g&Zren#J%_c?u=w2FsYX5n2vy#BINS%?R<%h#m%mg}*?e3tJpReCRqhvsfKcLJr;0L;>VYEXwGju{dEPC+L|Da%4k7Id}+p)h7oN>2lkM$>eNaqt28444FHlRxvQB%p)eyPl8Jw3g3Qv%c$^_I8bg5WV+broJ%sk2OFr)3;6s%ckxwF>EDy2~F>))U>9CypJAOiqms#5Wm$4kCEDlCMZZX+B4FnqxU->wxwPe2;LhTeuFO!dwd=n_$#iRQSulhxaJ1v3B(6o4I*DU3BD3q`|{6=%IJh2w6=2v4gK0Dx8>*Z(W}x+$%K$R04&kMI9pB1|T*fN0qj-OBUb5f@_KnLHWA#BX!Il(g@ha@t8Sx#;Dqk+V-4UzsUxw<cc$20-VP1p>1FRFq9g0tmR7~ncikKT3`vFMf)I2a6ypM?SIQU1EP|F1epnPfMw$xF_d>L0lFnri7k6PX!!33fBPkt8r{1*6`Ng0<?wu6ZS2+qjsG#!qETaA3H^7EUwv@cXV0$ZGfPa?1oe53It1A@o0n8%5L6T$PVO>$aSzH?>2u3$p5GyN0tYcw>n9Yh@k|Y>KN?z%PNXB{CW^6f#_43~((nEZz~_(zy2M~4mSe5aPcWsNdqC$H2@&R0#muKC&6vzc2(~ixE|dAtRQb1u(ZMnZxW1>_$ai1_(ArZOhrX&miggPBkpFb%N|vQo)x&O?fs{*#9X@bMp}9VFHGpOlQlI;X@hAp`-F3r3kHi4VeQJcz67V)JDA{-QT%5dA=yg0T4-XRA!@3h^TPWzW$v3=>IES%#pUMhGZi={`4EuY*5yEJ8x%RV2rq^Vcib@gGOaZ#udmwBqF_!no&+lTQIA@0T4-SvRfatKTBywW<-)H0tqLV$ZsUys@ZV|gZ?0HX%I464^5DHoCkhXt8tc%mP8q)<lfGg67qPd_NF62ws@Og5~0Vis>we0<l&5F&1)0oPc_5iVCvIH=qCCQJ6S1@*K$sRuHAwt7@P$|0s9%hi=U?#&Fn`SptF7Y1qJ*{MUFk$5G#o9j?GF0=KJP%qNSBrUR!Vux5l+YThV7q_ouplsx9Osh7p`%B95TIVkhBCuoG-p?<NJlp2IpQ7fDuX<R9>;&x`eZ3@8?H{$9)JMt|GafumzH9@Lz^{9%O2E3jW-mcj7QAey*=I^CT~`@=Ftel!AP_~zTzjVC_nz7)|g7KY!Y91)8o7}t5{S|yYMLQpx@I_SiC)RvBs1WYI>XlUeCUa@5l%a+!)_y%M~9O9zy|bN~2fAFNO`Ak{Zt_Wd<Cn11BI~a9iWkjJ`D)qBGrC9&p1QM~zJ;`LZQ82T`HB-+FO8kNsNvKy42IL|+1fJvF{T3P)Fo@UTzMvjA@kw8IqfSX<A*^Y)Npbw~^6Q0!DhYvO{j1GZks%yO=x*;tsQGp-B%exVv^2b8!#8fX=~7Gfq;E+R<<k-!0IZAiNGqp0Ft;gck}(3Mvqmor5@)iX2(&46@}(|TKP0GOKLzpS&EKQu@(SEKayQOA9eNdr}?ND}q43b-w(m*jJKP`FQ$QPDKLgV*|)l3FH6KmGUxf4V3{4$CdIFf1<Cf*ivIrp<ElWa3kBzZX?5;<q^Zf0Y+$69YPPu1iHn45~gYR{5UiNuZ82=qW*4ljv(wWGNqE6V0wpP$|!&e?X4|Wh6Zg@E!q4p~%lqq7k!=A9B(V^ka=M?8Tx<K^Vk)`+$f{Ruov$3*dVXC4Y`0s}$v_vH<(Oh%VdloOq9YAqT}{QXzodb|G0h$cYG5gj`91F<}?c6)iX&3Tb+}04RO13%{c9Kls$#Y+8fN#hDnVaRc%~6U}{Z3wJx6+cJUJJhI`aUU6`@^OyM7ld7Wt<hxvN3`C>y5HSsv<Q52*muuCBbzZoFM)N@Q>hX+Kiy(A19Y{s>a*Ro4GFS*(Y9o4S=}JcGnUhSmvXB+slQF)K>kJqo9xa8DO`MgyCL%h9F@F-hu`_i)oP1yW21FL89{n_lS!rdcY=ieQL5!`bicH2xv9l6h!L4NAlYgagZP4Z@uY(ZD=(Z(9p%|OO1vNt$bKlwmRo6m8v!gdPeUtWTWtiC<V5_dQpBt|xjvK0qaiL~-i$1sd6bW4T)}SG%e5Fumr82UC?@E>av?@Zm?K~1HMP;$sXz8W;Glz`B=($Wd5Xh0ZF2%%ZAep7JNh62+$oh;egF>Sq=S|E2RpH3P5n90yJj=(?ex4F+q~`&Jx})Pv;YCE1?WXvj*;F-frWeX-X{Qx4{X*XTa}WKrCPF+tqs5{LCC-USXHBCzBSE~fc!_<ZrQ1vq^O-MQxT01?JGGoawLmIDRu8_U`z(juX>Iz*);RPa8k71`7|<9foz$2>z#%oZ3qa4S{#gP=*o4;zB6RN9GIrCo(t5$2dC(QqPbeCQRx@#A(OgZ4wyhz9m5N%bwMBqN0+G`uBjS}x9AffJpzOS7PuE+JJVm#&CvEWj1J$!mTYYS47ZQ^>;zKTJTi64VfSAwLan45E5N$_M2HUqOV9BE<9o%Gf4f&s1Rv^{#ax>l{fDdk`TW?gf1Do~}O6&lz$30f$&WGT9E$>TM4NX$v@u(zz;hd5`a<;NW88<F1Y=1J>SLJe-Hi7#N5_)*_4)x9Xu=a1g8i+~Opk>UPO_2;SH#NC~Lh^$Ku(LOUMJcYoz{s0iS$Mk6{7XxVZKQ5<tg6oft3|}jkT$zM(Qh?;l`K`>Gj?wK&RnaBVS@QOVF#e3vXQ^mBN4|c|Jk#Opiod;*;!Q;$hP2EygtO<5965D`V$HdJrTyr@}UW?JK9<iJGdCS8gs*DucK0IM1;S$6ZXjmheP*}|MH`zXnHA7r<lbB%eW^0py{(uxn94pE+Hqk|KkpMDMz5=!f#Z;YK*SRqfvU~F+dd=(Od41#izkA(rN`I_Ez?!<9Gp&51??|!jKyw?HXZ4p(cn?J?(X(89gt1>V(-~!z`SoMo{V_{fot;6>Rd(;otwHmi%PTVWr@(0EK60lfW=8L!X)=F4TCJl)9ryTd86#AIrEdR~}NQ8p#K4&aa}K$pum5s(_-Fe<Te+_6+tkT$5oxV-1LIAmExCuy*|^<2^3gr#^e+)jO0uhXjBVf*J%!0OC=5)*pq%?Rnp@{lfyJD(+qKn9ueATl^hIRLz9gi`P*I0%JYI{?zhol|Z0knq=`=+8*3G4OcM$E{~uEV50lu!cb|-UxVbL_ebfhXZ4C2xwoPtZZ&~-X5qqSt23=~7Knte__$7C7mX}=HoX!ENJZ`ayWvJ-aX+>TUT7mzrtF5P7Fg8)APCb@zejBAN_s912mMJlVMii!oTYVS)eeFGv9RyY27&q2idk&2+kjEpFHjc03tW<}gVkdcomoDHEfGT7aJi2R+*h!fW$klL#T0Uq--HrZj|;z`4cW$ChHK$|!`5mD&bry8*K@G4BWQ{2pctrWE;bJ|)s0-F7xTLCt^MM4>nn-U{;&UOS9O?ie+f)dT!BubsYd646SrSNO<Mj03ZYEnOhi_1B<!z5z0CmtR52q4O7Aq-;e-KAkYRkgee2G8Q>2-QgtmrqK`~;P%;8}vL%+ZhlDKSc;9lC%59pW^2;@BakNp3Nv;Wsr7zQK@>w~jq<AOAtR3%5|+{dq-@cR`W&LWHW%VVN0$6anGC2-^(6f@j4PbGV{?Txq4itRxtKQNQh<d3zElrF3iBOB9-;}PgMDbXJc{mqIwhzTr_VSnwVw9B6k21=E2pjAdqFca(zWFU|O#m&3w3ER!y<AP95hF;*#*m7BFE#i>xMgZGN-#qYdX4j3}OlNo2<g`yELf{Ral<OcYg8yVxq|tG$_MMUIuV>vh;-EQ15qtI0=Jj{64N-J@3>oZJR#KnwSBm=J6EzcuUfh@R>@xtfu-(E56Sk&;a`N)IR_s+e2UAmax?{C!vR_FvDd${S-6x?!%UebirM%vjclM%)KqTZrpYLVuYJ!w;5^HL~C@>9F!nHb+u~LZuv8pK~$Zp%#@$V6qUXdr|%6|>m%O05cdDZ6<<0dC;q<N)Ia1=_nOKF;r4@8wGR+?t%o)UexA!c`ZlrZtysEH8K9;Xt7)LTVD)~S!~0%A)%GR&jC?pfk(d1UTqpr_ME6km;yXs=BMLSwSMQr`)i<#q&K;6YEAJCK1zh`WacDmn4xO{=WFn<_SBGlQp)#^rI*#yuseh$3|rGkx=byY!FN>-!|dsb853VW9La&-$3FgaLE@JGrNEuHTXzdeh1;ecn{(F`;1YP_R~+*CR##w(3o&QWSo5cZ92l3&De9$`l`zLsfH1e2O88rJW~f&+2vQm!qs@qR!Ov!uLi(K96;`&Q{L!7)}f38xlqvZWLWFyCLjvaM#b+Qq-0usHfxXPa^-*=ne3^MWq6;2$nS6wN=v*(-aO{8}sz!vF3MB?1XqHPxn8rB6eN&v%TT=E-2yS<E=F3v%)1rbt3jN-r5DeuOm-)Q5!#CWh-}`+qVko(oa9T$q+!Xc>%0aD$L=gTgtbJ8A&SC(tS&cn?W!^mVF*>zG!1f?b2Fs;nK=)9k#`t^aShT+=#|J8R-z|t^?Envj&b2b(sdtsPig`18?VE?$hZE+EQ)5%Ir2}#`;kuo;drJy<nn*r=+HSY)t*p-;7QQA7gK*X_d$@WtK^4wT9CauSPc<yB>Olw&vU}+3)(3QQU(kYup|Uh`W1&<>?xYM)is8EU<*CYS}*P$Z|!mDVAGY2*~^Gt%~I9Bft6qrpNi~5?jN-;-Fjxs6B1IB_y!FrP5#vn6YIH5d=?=izB=JI9O~wsML?^tnTk*q0Sd?H-7}G>-ks61@Gns`r_h2ALiM{l>=?Z#Ul?Y8ES`UJeyh;YzJc|PA!R642oo^T@S)JnHHX?zX+deKt_JYY#aSX-I@CvuH}Jm5JPa?g-n;>fg2XIJ+Z@)`UF-iQ60^k%xPtK^8KK=|7j5M(U`b7WG(2~yE1qXbX)HBqpZ6K3@O-2HsiRei?O#f<{e6Pqd?-d8L`bv{=r`0o)R@+jD<fZ5*1A%&!yFU2BT}=jt2#B$gJICGI`~#c~PWdpxhC5ZvYCPGI1!mtu*RGsup8&+ERZ{p5!$wQ)2?F?1}?u>@hww$5l~5#YV_InsjVmnS~iQLd-I+@QfJ86rAf2ULLLux`8*Q^l?pCEP;qmL$w%x4nyj7f!i1IUEv~&QHkdZTz91a2DyiFA`^^T9|lRyV^28gozMCU)1$QrDeeJ$;ay(hrH6=E(PF{((L1sB0Zohq-X{g@;`m$uD@?@c`i_L+1<)-`BG=pu0-V=e6%Nd^#}h(p-Q)66P@N;5RO?oat_-+b?IbfCP+)dP1_X5zqZ2=0fS12=y*;s18v0&em=V3G5G&q;2>Ehp5b)P$6EgID@SegbnRjr^WH*iG!P|FUno_@7VCrY9Yj2Y2FEWYM6{QiLIg!G&8l~6k^Qsla)wfEj5j6|6+>4#+wg@l&?QL4uf1sd8<(@rXmT&W=wf=NGhE#F4(>_{g;PYont<5PMTot&|7KA@7e&sGEjkx~!@+%0rLmeQypF6=RP5rwM)<zdPd*|DKPczZKdJ~KZ-Iewi7t@#!g>(K{m^JdL-TqNB_nWZY>B`FSMS`5ClCzUKEaRI|G^I{lOG1TopM6iEkSbe#7~*AE4dUMF-ai$B3bg(7RJiI^uw*wjsICpn2pn5i45kU3zo-c5`b~nL3gYsyCl)|K%bq{^isPabOxMWB=0^S4X_Ei($4MI33xtRNuXJz&dhTKl(}#z}sl$tZVaAPsc55ZA0{%1wNk;H~93TYboGoAynB!3;Tu^cv6vx;S(+6jZMk_hKrpTBH)O`uLnExtp2K`_R5Va_5eC5d+>dl5pR=UO>Ar_IiXB@%}G1=n*@A|HgCqaI_=Shnix$3E_8jnQOQsUT{<^d4FYs9ka(a@@W6|Tawy<ti+QKMGz_0_(f^>lHtfwEJ8H++lBmF-1bRFtK?7A|koGQ`%0qDiZFl=ud@z=JGslJ^v1hyh8~J6@!P>U28t|Kc#siV+1Nk$nz<bNw~JD#>lG!%U=BRzolxB6pR_)Am`a2x|Dchc~C{RNXkYsQx}7Kzy9@bYl|Rry5#s)AavFkYP3AG~_Uab{=$nsLCJGk5$(9eGFQ23%B6Q={i!y&40S9yNw3WVUqdR@=Mn|&sCDEHvP~lz9c#<W&Pz5n;J5SeH)+*SP2lc(KlIb4oB~mAbAc$qDTajRGl{D*V0X2TkF)G?^e7ZQqOC_JdqlHbkHu@mz{Sk#lkC2gSQY7SF*q6h`?=dzn6v@m*K3IB!-nRhzo!;U|$FS7z>#`89_)y&?bt}IV(dQ`7D&ZYy)*30g7-`5)m3asoJI0-JS4lPg9iy2ZgUfHtC@*0oLEdQy;?b=Cm$prE}qiHZML~FJQ<aOLh(}aVxKCJ(g?tUHExo1rx&9QB2lLe9sPpe&jhv-69s(3S|YntDxvZsB89~xGd!pUS$d)R3eI&A83^9?Qo9arKxe}<#^^CAkheqwepGa@Ot)eBLpxH8G74f>OdL)HfXne^e6O0^m~_R#|G7hQ)z*eWKa{}N4;d};k|6W2b_DvM#V(U2D_gdj6-YI=$@&G7>hnMU+1zd?AzSym@-aIrZ<v|9ggi*JxF!)gLq(){<7)7Arb_*P<BkPf|enF&x!aHHZl1!v1)P`EeCMu#!wR#nO^s85!OeV6yY*}91or`(F~{}dks+MG*Ci7%U;@(wI7QuhwKO`$WrHUDJ72=FsvezSLFQ(xjAg`J>}?(t8>AxX(IG_XRB9PO-tov%Q~)|1BXPNarIhX*I>0EffaXBf{0}FR(+=3ieOqt6%f@teyXJAQs@Xqh7JYkqEgg-8kQgMB;D8H@FG?eGCnqCvorES0@8m=v*vg$Ja5VHco(^#WMf|{#@iaa!9Q8gdymcU_aGhMmH<|JmhGJfnU9i6m$59hTd<eo@gf+w=p-DO)VPd*4}0R)kv}qJ-4hqu?r1{ntJEpyer`OiR>CR%qe*iq$tjGa$kg&oYReeea#T0U;Ye-B3%o}o2F1u-Qy)DW3yAc5PSY6iX-VO#@Q#^Gp7}OtgoXS+W!HYN#$3GDOigk<E_c@>J<tck6KwV{attI!-t`jWfEoy&)9PlqP68#vrV1l(TbUwLR^pxTFV5kY2%x3XJ-&loBX=cnlaErO!Lu-xn@I(G>n=Z6kT92(A!gBuoZ38ctXLPK({rTx>p!WswFS5&JGqAy5^$7D^DQy%i;n+!Zp*H$d($mdXqolx=mc9I(;RubeukRy$ju+zkY%Y<P9V9d0(jP0^C1AyP7_tih+bGJWf-9E*mS0?&KhHDavLN^KY#8)$MX0yr`J&u>f;xS$uJ41wZn&`0k!THmzp#&ut2e{H{n$Cru*%}{Wya{dlZ_O1T`EQ9OSQG345cSDOt15le$SHDI0J?3upE_5q{(jc|6F%1;MyZp1D}nj7VN4ERsphz>6Va--tV5xd9b+$<M(^HY<wMODw^V);reNH`Z=#zX_#5AXb<o5;&eSYFw6UIqb>^NufG^XR^aL#7gw~?R$5+h4;z`Uk(f0FvX2ATsb&1IzRom!(eft&q`Y{P$E%mSJ|r$)dgk-*b_$298R2lL}y?d3yQP%(3wLaML?W6L_<7~f1&U+khjAgS0rZj8NF)XO<+WcM36Bdhj1sfUd00#a_9nN&tgFfBIM~81r5zW$lvQQSWVJ+%Bx2pkL&`gVNR$eSzAB&RPc|l-WXU*Q)D-}tVT|^S4=ozLT>KiGI9Uf%ako=3kYKXW~35Ka=PsUnccS5x$UMzOB&Mu`xa>5enoVg=3*k;4P_7YI);%R;-q?2ZNX8Tyz*xX?}2_cEh$@Lt($KHIM~Wpa0`f=EHA>vuy->Ni@2uIf<_apP|Go`^=X4Dx1Mv%i1D&*l@5%%jgC_D#!KMQ_vr2*;Y9{P4VZ8&Dbmxl-oQ3f`yFhYuR)%l|K>SdTbnl2hX#P%FNjtSl%5}cA<_HPnnF>-Ie!JW%MCF{7)@YBljA#<3e4XTyvfk^zUdJU#)9Q~1@_W`R6{;-Y^5zPpM=NZN%^L#mBRVBO7r<y*Uv5AEhnvb`lw-xUd<BFgvn280=1W>2yc816rxXs>i@5(8o$-bP+CNvJTvl&XUy;#7k`~i#qH91Bw$ky!;mZoG7Sm}Yg(xYtJDn0Ax|ALkiX=f37^N-1f43TgBW$xd^;Q_f!<2j$>dmRTugFjG^)yCu^G!xPdCg!emlX`Yt%5z*tbL|XrTe(P1{tbynt5%A;o2Gu{hE#X%l#oR5|cI&VgtI)pS8rAoE1F#T8win~VYfoCg)%TGeNBFJt%uwSs3)s>F{Ai$oPjaryk=Lj=WWqv5}SXpALb#ZwX5JF~0CM0DUbY7N*0PMYF;-H^2fUEKMw7@QGIm?wDlW+b8P>B7#UxOeqtB^x4A=jBN7Q3^6%do#r<jL{3avlJC4`E^U{I8RALf(%}P(GHwC0KBk9=58k?3FSNce)#hT{Q-fJ2BxT&ynW*xK}lbF%8+UNhHx%H3BSzqDKNY(QXmb$BF=4il;1DCRMS1~(Cf=CSy-$*DMH*PS2|D-U%})-?yU41i2V)-Nr5K{bwt56d9Lt5AFvz54T#y<4-x<JP`(*;>VBnAx+Rt~P&#9J_0xmc1CmFv+DbaDYHr~FlpQpS=TMm7hZ(JZnC}6pN}`qLFK}{fu&*#=(*e;f=-xu|tezt%XxCj8rC^P8#EZI0$&D8F&;rRl1c#6d=wdMTlP*)N2EqBxCse|5TqXcIXB$x8g1-A!|92(qJG0zdHE!_+l9%KwOL<{k0_8PgLCipV3<_CvHp+OlF8z>E|6l&=nSOI!?^#9s@>B`r4*D9wVA_fmyk0L8nx^ao1Qb&$ey2gKVgw{Kf{NW^uFDOV{W;J9_9}{U`pw+?$DFj=&leOdZ?MN3*}k0_klkzWH<G@?ybgWa0f#tR*R9$$*<@R-EpFz6(T~;IQWDs}w+)U4J_2wGf-g?-;~(xw0KZ)P1OKQ^&lyQ~@l3tNC=O)*Jw##J`-W-2_oKUxNc=dF<F9Kfq%xr9r&*?b7`iCx(HCr{tgJv=mgr;;DT^M2!v`+g=W-h7D6tg6e}e4aN9ziv6GDrEJ|bjy+3!$Euu|eLHC{e`5Sxh}&Xh=^E&D#|FrtS2^K~hnz%=^^QHL+HSRLdmx#onfJEkJaJplDCtsZIVVTC#!C$Hjd7YG+f^DGx&7hV}Jb=@IDE1aOu?k4v45m#j@s9jd!ByxpUgesT;N3H0xb@NlRcn3l~r+^Ur$Po^pdL_+}WqB>}HZyF`r!+Iro!h3@#a>M%Po8u#MV%Lr<wIW`QNG|TN8qvg5o2jlM}cR(j)CeKU7-6U&dFh;&qM-9|LD(r3eQrUPK&|yzm<z6ZHCYwGEzm58T>>Fs1Jpg(pR3JB`+BS(^i^n1YXE`rsn0(+I_AU5|_ZF6~uAfpI_fQ%6WC)ilqV{Y{`j$$B)Uv$G#-%y*l8XkNp4#P|3_#1L*nKyB<#PKOy?nyrLlt%<TfQhH4S;0(uVpn4f!(P-iE3>Xa4^nytP?&8Z5~oN-&=ri4zGyt8ADEp_cY8$_gOX$Bp^Ofl=Zpd(~Sb9;8Po^Ecg2SuCd5Vl<2ik4MALMB4uhBrHlu4djVtW@O$^7wxY)DSM5IQ4xKd?$ux<Pkv}6_`o@SS?9HO4FOKJXy`=$~)XbRL&p@`ejQa(31U+##Yx96KspuM$`3gHF*4>kyvE>ql;s+L{b@N&Hx>Qb^?RQYRCJB(8`z!i@>fC@x!Ck)$Ad2H8dwt+v?+`388}}k>|nW2rZ>Ri&9)iz?4nb_a3k}5ChQtus5sV<`TAW`=Eue)gE|LVqrnGd;k-!hqgW63N{Mh&QlMUVmG;8HbhM#ss)0!EzP*ZuH1NbXLZ+0EK*ClR|qVUk0QBcR|W%!sM&*6O2qOJYqf&0^eglNr&j|ubsvm43noe{_$}ll)M5{?b2x`3Af&|_L4l!D4fDEVY4#a&4%#RGuE|T=;vAeklMaijf>W16RVjf=#{wV{)&1}M*1y2v?<Vjeu@~BY%`zmqOMs|$J)X|3HN&)#6c50D&#kvEO#7hou@Jafwqlz-&-w7=x=cEB!5(hDJR{7*TPcY_=Man&MG%5O?hCToeJSP0X*#u@91XW-l~PmdK+_o0aB=o#esUU_1G5*&4N8pUS@xm6O^rP5SCXDu<py(|ObRaQWkHje435XiLw-XMlQdKBS@UeIrcKG@nDMYt;x^E(T{dY8I0~^k);n;~9T60`!2-AKo#|dMnUZ`=W}9(SjEK`z1w}>#5qD<7P*WAsL*LA`WFnEwuN5*xJP!rW7YJta1ZK}LXf9+59HgB+Cz>w={Y{kWohU1vfg}3I!-4#bzQ7?hBF3UJ?7*g4XbneZ!Bex9>{^3I-`ef2R746bA#+gYd48q#i%OouJU7(#zU5ckefKOr;g)qLAgszFej+ifHxm6a<g^M>8iGMT|JWqo3Pid1E7*<>8XiFCNmk$fkP}Yy^r%Hb274DrSw?S0TlDklG7;ovG<EIKV74~wEcCam%6vz7fXWeZ<sr?nF_vOJLrLi5Cr#!uFCno;lBm-qI{npEbJ-U~kqxlBl}+{3*<=o%X0~m$eFSLkyIYQu!lf7qHIS1hi%>*se{FVm&FyKVLv5<%M5)s^K9BNrPC#3o^351){Eu;~QBxGAh?l&)UDm-9`KWFs#Mf!8pyt9Q`r;U(&4yj(3VO=I6)5Uq895659S=8vf{*cXcwgccx83FsLA9u+o_QeI+7x;q+)Em%2SiH%ELjer8mv%2B%qlDmhUUyB9zoM?Lh;?>L+v><uH35J{kYvS$=xQDhGS-++BP_xof3WJL9sqh+sq&U3`HQsK`{Tz)e1tNcM_>qMMYI*hS*o&e<f-zers<Nyz|<*a08K@(5VA)PK{#TNuPjqwjYY6f4yrWL##wr2ZenQw{My#xEtN`)v>~ha<9~Cyl*kLHo235N$@fx~D&Zz2(h(oMsYE6~k7D(x&pKOuqF+)*d@X(P}Tr<sqjF&~t!_W^!a;3)89p5GHwzBy6F5eq<~djzJF;LrI_zDY^KUUo|XA^DAqG&_WZ^+i^o6pXom}mIArk($<SL{x+&6)m<k2srUsvT#H3wX|}CD;cEwO7lsde<?7R?oKY~(pI4TU7Zn+H@iRW3NWmAX%H4i#;4e@Ufmz@RG$0m`+uC+8r%hM4flz9QZJ5C5NWn)5b;p+L<n1(4V#6RRhA@#q0|sZRn!~5m<F8cGaXF6aDR~D;fsL%_59&rxYvT~<#%(`q6~r@Wm2^gIk&q$?4)>clKdvVzEJX3mH4lcNbwU*lSJUy;<MaeH<GL>Lv_7az5rhbX>nNG!KRb%iGl*Mz6PxbqC1)f1H|)2y09UM+)h`-%yQZ>t<-9zA7(>P(dc}CjRovk|t;r{wYvBNC1_s(tnwrehzzPlPE<vKFVM&F#AvYrlg-Ix|e=PNoJh@m;SRLwHBWE-ZsIx5hLaNK|C?Owpgb?;;zeN!?oGFu(-t4`K<52?`K@_pBj&eN#A~QMB8veoE6S8h|HqZ1}En8-RtkT$4R&3()>=|Qc7T8tSjgjBLkDdY#JfV$wV@kN?nsOks+~)({>iPiSfF+qF`{){0jN7%bg7Vw?xd5(V;vI!$$3!Ez+3DZEdBY&x{Nvgy1c(=%auuCG@J0dWw-#CH^XhkQdWhH+szZ~P|E1|E#eWA%_NAtKO+NSV!q_XQE2?eDbB7nE)-<j8MaaF{5b&0;p5I-SA;FDqDgEZ$e#i<}UtMi00n5ihf9h2)UM6#DS7t>HWXloe5+`0N(Yaw_L6vPwvv5}do^pxjZodMV6*KsviN8l{XLu8F6+5-OlhJT4TND;qi*1oQQ1_4HgxnM=pZJ<D{;^~E7IvvOLFY*Q1uLOBc|cR0?g2y*WC4a0=e3*Zs9@?Gs`z53!s<ns!zZAEfxp_eBsNa5kS`zCm}c-}L(a{-CF_!|mP{(wl_eAIa=?;lxWra6*_V*f&<J^FwFFUjt-wI<o>^K&e&(b)NUb@zPz$4!^FHD345!|FM`^DEptH?VF^Nq~0>!=Bhe>KkruvE<SQ*gJ+bO*l&{(2t0uE(8+<$BXgsh!%$bPb=tCc{Tl=zvFt`@TqiINNRM*aL{Zgw4+4A6qE6B(S()FU@)p9RZ%uM~l+UZAPmJPBk`aRuRaDFD9MgxofyebdO3|8Z@&u4Qr0O!E|2O(^?i$$%3v3VnTMn;CMvT@dG)_J^wgeBw66+c&@*c}HXozKUxGzyv^x`)CMjEXJm>5N`T%uxz6*VPf}r93aA|g<^aNxBR5`?m2S>7Psi$-fRL$D&MJ>_`3rM$z;TerNM#eJpbK|;K1{-?~j4dHEHqE4D$cp9SP=W3zZY;;d*$Z?;P;QD3O{cBWPyrTX%>rfF4K{)P`^&1>&t|&dX_BEhMXRM6pq8m9gor0e-jP@ebo=%iA}#Hk~l>;QdnkRG2_sFSLOilxHKk<!mJD>)xA{0hY@-tDv4VeF62$S>EcPUE)nAAp<Z%+Tf=7Ih6M;{HN8|>i{(9AakX%WrmO`5}_iN&=!ptWl8rLf54Z!>T8sy#$y@xLc}Kj=SB_~x(~}`)<rr{2~2E(Vf{G7u`Khmu3)G2G|cWL!dFJ!#*ov+a#fiv%0E*()4p=--EmnOuM~gASu=}{g3}bqVWdJ-X`u@Iwdpb;mA1Jpo=)W>e>c*RB)Du}B!X0D9>slNJFwF~c0jj0GosYpJXdHsH{VkDk<`=>d_0Xer|c<d<v9x!P6@^L<Ry^=h3V3RwUeaH^uSjqKE)&d9OCF3xvh-x6Bm~cO#C?k)_k$Bz41q#Qe);0X#~H2qOYKMx8e*kNQI7y0yO|j!t-2WQfUW07veYzlFdYVM2K!tT2J2X54l5HlII=SCt5suwHU+6zF-(tf11;JVzve@Hux^GaQr+}KoI43ovM3gb1nNJ;pFhJ(tz+!H^M7`YJmmf7gY6+Cu58sBIbLi12$DUpE9u61rxqk@#k4)&4TN;PH=hSF4$6sU5zj<;-+fh&*_v(YSSHZT@um4H78Pen2G+7`9!h@gtD!pX+K?)0}-n{g)WU;DFRXs#PA?9hy`=kKu+t=Q*PU}OgI;!WK;`Hh;o7!;$ug;w#KMt`wN>HMj;v~wzFivVg2-2P)%V+`IIkrll`Jc0C)){YKhW}tz<i#4xcz;v5eXRilH0{YFd2z-Sct06r5oczSYa~xm(6v#04V7F`FNL)ZW+iP+h3%n7F*qmAqtA8ldZ_;|NtaYYs_kIsTl#xoc61$6)G#K)IHj%;~A5bud^=U3V&QyGE%9_J~y;?>APdTj^CLE*k+vhiGGh-3OzYnKW>uXG}o+EagCM%{e5)%{fqKeYmd|nU*KWbPqeXUy&KFMU#;KBV^0}9p*pzuy?{Ch0pW}9TqHM^zywPr}5>Lj?^}(Sxk`NpC0-!17Hr8HqvT7e)YH@CWCg^cuNalXIgMUPqa3bZdIVk0Ni0u;;v5JrTXUuFJuS^tVriM*En%o7;!GEcy-L@x5{fDLa?P0CZ#J=Mf_kR_@t|$WX8^#w(8>AwMN9WWAE0^7D>;oX~YZ(qQY|@h$lF~%SY{F(nLgB%9hfnQ1Ew$d?5y7Y^#IbrELgg$AVmEk%@P}??-=a8Ulj)qJ99t>f3qKQN-ZtZv64bYQ%}COY$nqV(w=54OTn1?0ZQUD5k49V%v38bEHT4bKIDk|1Af{$>$_b+D~3P7Jd3sjkR&S7jKAdBQYZ$Cu@?2gcz61*ZQcG$ZvIP-cvy}MoL2C^pHGN&X0ImvpLP-d7q^?QoCBC(TWQ+SnM_^?XHCSx%lth%_HNMn5BsqN)p7Vdg_0YucYJxqpw?Tkv<H0%({{VtEjG%SVr<heyb7*;Lu~AHB99JJANIuPTr#kW(l<^6XieQyFr!DXo}D5+>l6`?`Yw6LmmIVwoMQ^P9sa55>&^;5*=|E7T<^TbPP^+CvOgv)2BGV<Tj@HT&<5LRaXI7SfBwC4#GU*9h_2^afBOL3rdZmH{JXy4Nz9wO4sb&s|6G}d)dF`{~B#(Q`y;!2sQiW98jMBAofd`JY^j>){kswBmD$WzFv|iwxTdA8dTB&!r~27trsw2eDAUH=a%@zQ*XH6GZ-e!i(2b2M=#|6$#ZE5@D^%h7l(jkm<RS5RxdJA&qbR@yTXg$rK2?w?7*xf^4{z_=BHg?BG#h<@Aso#@=4KsqeM~(oI)E*BiVb;=lGL0N`)-(;Xfxw7rCV3Dt?;2su@XB4UP3qVlj`$)NWsoStS}Q?eYn(&t#6gT191H&p`bug8<>;(&L2hdXWbp;!E6<?@*Rn477@bZ-^~zM>0<~)mLoD2w|$URHBJZ7DEt&eI5_0EDk6y8JOP=$l#&c2EX*)z)-S*w<~UeMGboD!l!RYmR;Oh3{n-p+r~}8V2NOB^{QP){~ePLZlu69CzKW0YXicz8pH%$IMqMY7GdTL+R<j&ZY0Z+kiB3dLs_q%wJ72VeF&(lg2sU?Nn0}jg;p7TzEpQGuyqkOdAYh-8lD|GpaGG(&cgb^`w&2%dH%Lec0=m4p#oRsyl;$|byBK*GzeAy1XWylj+hLff(m0r=_gm?6ejBh7;Wn#TC$ahKsc{r`LE1GgGK8#6d}KQ@I1Amb0B8S&P8yRd$o9AV=XD*mAssz(%UcYSiWX<03<YK5g@Uow-Ug9pGa`x(WEP_)Pl-ZO4Dln-b5LsTVbTCO4^4!6&rR<GMC_p-Y1Z8m2GJZ3Fa!qraDuNJPNwBOHgK5jj{%q#$kuQ<`o}d?lYyP4qkM2*orq$9o5Um(Y?tl%j<A$UX4oO`42+~thBQn2pa|&93b{Xbt(_(SvgLthZ!a`s%%)xwTjxbE1LYhnv<WrzV3k_I|$~^V61DH+P=uh;b|whd75!P)>p=Ka#Vr)WDhWEC<=%nw#aE{1DvOtC^=B@%%*RNg}*g3vu8*S<l&t4#)@;X9~CShs^D?~>9@EF+2t9&ds&Q;!{v88@{J>mWWI1Dc#2>q?T9OpIlj#Zz1tzl(wRoi2}|37i`aWCmZq~rCnGKRUH$n4=mGjETP*vkwbf?F7vsD$q8EDDQj!SlK&V<GFzG<|ldY@<R0)&dxt+&BrTA6@KYIq+^{Ep`KkM3S0&1@9t7E6s%Kio?lG@3Bg7>+czf{KqZ}R>UVPbTKdq||bX{;Ow)_w%~rGioH)}NF}nOK0(|L7|N2T7@mO)zFQYjhe@fg|cWrL9);T$=zv?y+e%fLb^J))r;uKt$nzngXNpVcl*4O14$FsR8E}W~EODpTtk32nOEyN5POX!~ln^UWP}%j1V=IFvm0oXr$GqBmMfH=zcv`ouIBVBBVZ8W1_+ly=Dly2|{xRx3z`efr;-Q)(m;_;PdX4YbDzm&-;`>9SX+j!V{MgHc-^69we~HKUo+cGi3C<3KUK7A@RZg7nZvbA0vV4U~m)A6NDS_|4m(f(4=4#ae;b5k2I3J4Sj-k?+Ci%Pp8MdhN`3H%Kw$1aKm#^%3IGBM&{I`*Qa1*do9@pMY;T=oUdQyL1ow4y4F;TA$)_g3{)z=t!!#kXf*CDu*vo=4qQ1_!=t!CyC{QWEeo{W<baH!Kq(W9t^QzVVPd}3UXXA7>;BK>c1zjWi$sBiP>jZ3)5Sf(ki_tqtC!i#fKv4;*n$udD4<wzjBouqMB9to*6DL<$8!=+P&}v&gv<zpsM@UM3_l=JGdR^SnBj!<kJmv&c<40C*dQXOzo1ElQ&}L%VArUof_U*WQ$)T6B^t4_4KiMknzWV%#PW#hZ>#ohqs&XW__Mpz=ni-kO~;_Hsi9<;d&cA=9IuqC;qP%A5_<Q8aQ~LdsgMIi@HQ>R0_2Uy<n5!G?!&JlbF!p|VC^taTXGuws*rhJ4El!A0>tRSVu41n^n|p4LhV^OQKPJE>|%#Bm+iG57=56O)VLx9g@b)10P|IA6m%j)1%dHrcRs+_j&84m71_e`B2Sq`M)~c6-7R-^V%43dka+d+@*)!&0PP#c0J7e|S2gEpekjNwy}BlK-#9Yr*roy8+DRQbz{o%(3yRb46_|5C^r%h)a%6wBV>bk*2>xJBm2(09|I5aoL$A=b)Ld-9&78(JhpQ9ieB@&@piDJUsAdOfkfakkX+NXH)J7E}V9s*x;CAhl*iJpELf&ji>@e@Y#tM_)n2-XsXg?psvO7qIV`hHfX)n2}-ewqLWDEVGbC#wRz%zJP6>4Zso;`Le!x^siMIyqBTY2`a<BsE>iC^$2H84&@`nSy(b|{PZ>Khft9;!y4=!?)K%DC#$XeVcMO4eIG#@2Bjk}Iags;TgJDwmg8CeE(&*h91NaSHPqS)VO82zNn+htC(@FEhOTHGxhlkC%9lGo`3lbwSQK>igI4?~ABUT$*ekCD@u8KfQNxPLRo_w)(Cbm3ZV#%bZUMO)dqF+#cZ~OKXdrnUPK8h-52~J`xGhO)nk}&FPw96Y~#B=XGLy`DFk=Lre+^E_l+EX{__^#AAttf2yokP+&OzAR)8gl_>Am1Y3T)z&a!#U?>nj_^NCz2*sJ@hU}x7{&;stF@an!IxB9eLLUI9Lejl;l()y8C0^u-157srr&J#?<V`emjLF*8B4ovba|m3om(gOIKKX=xrY*g+*32-IwGL21>Jd<b$S$>B27K=`)3YF=&NybfcwVJl>9Nmi5$1h!p#}J7ti34Zz1J@&)-@UTijJE|$&vwf&(N!z>{S;gh8U?bI=EOH)kahH2=GchHJNszkmNv)e+*I-)X?QpD(8(Ad*jIPNFJ5oX&%zI5Qi~6M`k!OTXWEj3hYACk?fP}!rFA04(Y&~dJ(oZR3kb^9JY=k56+|iScI=;GdN~Ld27H9LJ@%|lG*y=a_J_*D|KTnehn@Ucd~4E(sx-fO99sLUg2SpiTK}qGg0K>oDsA*Y6y*h{;BtQS3@)F`2{ZA@2xb##Rafe_M7(t4o*?~J498Z=3~|4BJ|rEXO~6#Tzi;1R&ljQJ9JrpSx4p};7*D+!pxO#jc5O5bb94cJ0u1<JZO~d)`iLZfNpY^lBZd$J_2LO44KL_7|=qO4e+|3|2@jRQQRX@E`-P+naxs71pg?4d*7YJTc+7WsZbt#C0r=VU1K}MwXMS=cxkVigV^GO#_7^jp4TMpIH*v^9kU*kQp{((@P@_A4z5<(P@weU95v@*Gq2`94}02Kkk#yW;CR;$>sxiSVhBRDWM?Z~+{7bMHq=4lY`7ipSd~?A$hYonLp9qykah4mi?ZlmMO4zq^IaoP(nAqAoug-vzgGatq32F?@Ie_F5@yTXHF1iuf=_luGivgKuhnrWYUySf3V71Ki7dJnR%=}Q3exatDtBX6(d|&==#MXjGA;Fa_o{fr;@o>C^u|bmfL|+vL?Gk&du1-a8L@2QYl>CnC+d6m$2nIhs9e!EPC5gGx3fqo!&F*KG3Reg{V&-kA+bfqr)UZ2SU%L@QIVMnWS1vI?6(w!DSg%ddQH_MayQ?Vk_MukaZ6=R#+(h|h6Abc$d(M;S8wn}&}4#Aj18(krMcCJ<;`K#pG5{M*f6s+)-2@V1+Ol3w%9&wh`6BJL0t{QC>8vO`ReznqP6{NFgMf<xz%5X#OFH19AK_6COGuCDn!A2AM+5-ij&--gDV4?yE`AD?~&HpVy4Ww@N}VQZD-ILt7!LpVB%%7sIUmaojy6-txyw<$ffT=0yeWB*T9~s9FfLMo(zM7hfdwgle!ENZAOik#%JE$N6KqWWrA1f#_fUE+?T|Zg0qyTNyV^aXQA9skC(9JzB8bKtG1Mat){>DsInocIjzh!>|Hx3?WWO{R-dj%VSS;G5FFY|>|m|z^bmhR6od>}kFM{2o+3J2TKIl^+@T(cmh)SdN(*53KN*r<NP;K(z`zA<98jU)aB<MYO^Ua=B;OU)pbwLJ8vrSYR+ln1_Z+qP(U2+C-#)NdYk)mw?6pe<4L1rAayUAN><Ty7Tn;<1Cy1|u<K8OJK~y-jI0op@pE?>jbi2;u4w%}|wG#h<Y+>a5;(vu>BO@;g%At>ISdX*3129GfxsD#^N)hxTf_&qd3l%>qq?qaCL={=?H1wq_Crw>W=0)Y99-1rHZ1AG3=2)&}{PD^Z`S~e)2;QC86Jh$2C)^S+j$q3m5c*neo6*AE+!X<`nN#MAtgVl3`p+B#IWEz6@Di7Q>FzY5r+r=JvEl+oQwhc@>@f|}w|}#w34ls4f~BNp%Bep7JO&R~Itd1300E`V<gNrG5k=WN=xx-9EaZw|iB`EmEsT?VJ80q${jvvdAVd@_zThrS*@(O8JKMgS`bqM8XqKq#Qjank;Ju`myEfV1O~IDr!!p_2SQC2T2UORnG`DI{5XP&3)$TagjN|ojX{jQ*$$hjzs41>Ug7VlgOmGWpJUkw@g>!3gYE!Wqq!nkoN~7-jlX0z_h&X)2;uNQk^Bpc5aX`SM@=vKkPppGbu5osz{<d)ignw}4%*@in*WVVq)Z?0v5d~`^1c#58Z4~W0$G)d^vylDlY~?RsNDyPwQfPVM<6-WjoBpQ1r~5%bKFi(8Rcs>~S|0aTt{7Hj(W6_NJk|SVe-;#iauY;ATohfm!04#48-NSKtwIp&d^Tuy)$aHQk~*)XhJFC|SPphZqwhX|T39#?JMTlDj>7&0_ebo5$AW+YnnQavfW9|FY-|L+3M+{cbYP|Vo@ptS4mwEE+DQPPYc3d}tuUZ5GGhZvjVs7(dA!X~XMVh5z=x8nd8c5L8n7<u8D4%lW|P)gG0ijxtp@VC&$z4k<zEUvsESvj(Qhka;=?HYBl9VAv9&S$-zDtJ>u=Gz%bs2X9jnF1mISihWc-~ROgr+d9UdXOZ2fi@D8Vs9qeIz_HmzVLUC2i4;e<3hSt~`@=A%N`KM9~Qk&-io$bA&*Y#<I%1G!>_Z!&)>M}pl_)ZzA)xJIv$hjTSGK2{v>R`<BX=l-J@7Xos@X*Zm$^GL{)^}$EdXp?HRh~7ZyuR!TZp&7Uf)DZXgDfNc=0>*M9e6fl30WUa<!hk+b51pBZRahLo%aw2RSMp&lfF%kQJU=@db^Ae)=>--G)lQ3*CD4Z@`KTwrs2$@gIQ2SCR@JB9rdI$v$QAQNGUrY^K<Qyr-Nf_*E?>F?0Q$H@d^uFoR&>FO(*M=U@uV4sy)FjHG0*n<$)JgV`&#`}UTTFPYZ^|`@E=HD)tj)4C3Br2n09u+#e2^*DUf5&dAxDb=8+_T(T|TVH>4@nRouR-4f&C!bJ?5|sI>HBCt#$Oqe4`XnLOB#op8jk50J(W59_;~6TIz`@DI|7!4WOosQN?G`@4H}wlWI&qe+Dt>|M;>U98)@-?ma~u<Y2EPk$wK(l7PiByS>7>1XGy;j!nNrE>)@`oIYpnu3K>*Q?1jm!0vPJ;?pF?D<oZNEt39^ah+orHBt71&!1e4l73edE$1k=iM_<E`cu$sk1W@o~)KwMhja)tv&nsd)o13>Ql#(;Ga!kbSdy=c-~h8IfSQpFs!^~$*V9Y=6C8mZQO2^!B@31Obq;fcsjp$wti(d0)aIg5^!35J__<x2GBj&_BlkrK{n{jKO-F4rRHDE*mA72m)Yl4b*g*IkeQXTUu7IZa4cC73L$**ACi5zpXn{WD(~$RORD6+mI0&*8+)af#E^DSruyA{GHr$5jVp&7(bmr-w|mcWG`2pOixImRlN{C->nAP0&hp&NYUPt)9%SgW6|IBCzUcA(Osq$y*vLtTs1wQ2xa#SC%H>^kJg>z-<+Q{DjmxKU4vT(@zitZ4&?WDyW;d(*_y>M*^Qv!gI(VM75fV7svK@J?T*N6uI8vZgg9L@H?o~S#>);Sd))2FSuGah-#{K48tuFPoZ<-hpX{ix&qr(!RwRocJBR<72kuxQ`NV$Rp!>1%ld;7j*L)j;f3np-3riq4Vwg(8oX?=JcoC`g07*H1x*XIw3I0&Q+!45M@h5-n;eb$^^l!NE6NF_keB|&*@95DW|s80KVS0~iF+XEvCQN2=}Lc5a0?ieOw))YIv_QM%BRs0`LJO>&cY|4;JBGoEJCs6cd6Xfm(>ghhR$sLeMu5S*IQw~mZlCY+eBRJzo9ju(&;yzTZxmcb2B0VEjXae_$J9f<q8u77!QBlWVb9Jm(XFT;|X2CC`<w<Hp1<tD$y*KgGkPJbdGids0JZub$N$i!CFxFKwOxMSLJnCQzx;;6nyBOkC6^}MppB9)6z58dKm|`#J=#BUzE+ajjWG>@3HbBzd7BxmcI-tIOl-j=<CZeUq&V|@)*SUS{!grwlp4k}8diyay<#uOE*KcI(j1pi)2!VkPHC(#{xOOwnc7nm+Gk0))XQTA^YQjoZ<|{%rnVH7RYN6^X*FI1<=X?H|_dJyZM{(Z8N#P`5B3(O|I6x%0X+}V=-Xl7d$wJsv3jshMPF`fViA)0IA2Cu^09~uF*gsgrh*3F#pe4mXZ`D8?{q%A(1wMdplYBze?K0cWUA9D+h^w;URn#(cW$STSGFeg@`Hc*OJ&_er!x{GC%b!MOBulAyN(D6;F5Qfv#9)y+iue+eUHE2<;(pyMPplIEVoXU~ic+b|nQE)+*X|Er@k;t-N}Rm}Q@|z#xk!+7eEcqSg>}*<N)6NVLEDBq{0yiSRfOQG*diTR=CM`Cg0wYDD&>(-==!wwH40Lp)(RRqTEP$)eYG|6uFq#RvO86wxTosyK)ji1^%iT^Dz{$~J(D^AGFn+OK$|A3?I?7~kaQo^z2gs+t!9PL>={TkpQ9|L>q2ELs;B*Af|e1Tc_llBZrtDb!MIBTy{9MX-Ik|tG=aOZZd0&Xc+SK6<nCJCIo-UV(YwKvB$QMzV#_m_Q)}G1gEH{-9i&L$>%YLF|D${lH60De;*(vPq`c1fv8Hh5S%w+{tFtaB3IdDKcCpAEP>Eu7ltP4hJQ18+Ek4>fp9{dwAS=j4q@Q&1#~ce786?=r3d1EK;e2ZE9aM0$Y9#SBcU1(nL(X#<C==f8_jDStv0{t^I5j5Eslzd_TZI@S(V!<;iPDIm8?hj;c|IAB*kEv!&UN_K#e*`?1;rK%!C+D|TM&g^-G+30?zZ9Nl5-e!5a{C8W~sp0-1TLnXvFYwPUZGIUCg{Caybp*t>~=PYPkdFVnNgBZV)Rq6azV7cnh*at}#S3iZo(enh8Q;6Qs~I%=#Tl$z|RH&$RTRT1K2&GNs+&=6j^JRSy_EbCh0fHw;pUJX0IGm~0iD?zH%!(>)`9LZ_R&pmeOs$BndTuPv%O!HCS!b%Y*kE`5jV@c)x#8FD+GV7kjQy%gH%0CURXg`O76OBwB$*AdK6KRnK>1a^^slW1|=UF&KRK3XPD#tN=@hg?P@3MoUdx=UNu>xZ`rc|%puXA(m;dV^)ASCR=hZ6OYWpg-t)rC>ufql3S-=_oqH`KH-8PV-NvSdmriqa6}d0Z-raPY2%D@O^saa8&u}9&B%*c4l-|uh}>&V@CV*;GPqy8$oZ3@Lmg$5I(J1>>6&6xMNe23zEix(BFwp@0wKvwfk*#LCrr<>(il}y%#3YLWUZ6;eZdMW-0M&E|3~q6V4|fHSHdp_D$L$@A@ROz)cjdy1z*N^i<0kToJEg1slu(49EI10Lr(BLF|vQ<Vs5~WkTyl>#*8`6>9R<hFJe5l;N>SSoDmEF|4}DWBDp;_(A2>&x}`OXdNlEhBW#u0fQHGnXeVR04fc#CscBP<YGCob2r}@D;y&HMW))zum6=$639_*Wl)I)2r6U=Y|ZS5xk<q*Kdh^WyOML)0$Izv>HrU!m(+ygqWp)_(&?gMFqWZ%0(c5bi0`6r4#Cq5m++>gHcp(04;v0hY=Mvha_;ps-G^C-RvaqJ%S@9)_5zQbJ9z9TA$H_e<)kz=geM7iCQWxML$$ig5wwWoI?k9F6fsx5v56fzZUO=4q~jx*Tt<COF6?!=B>d1?HzP!gIZ|-m8WscoEC}TN3RK^;VKExK)o3%a5e*JW*=sF+i(+LOfx!t}g&Xp&mt%L9>i7pBJ5gHW9ppJ|8Z1)Ph<tl3()b?`8<}1Y_^hmSXdqJIkbRnen+ie;{T~_(YG?7LA>EWE*BF?nv<}Tjk*2_T-7l!h5UTP#v4GLG78brNM(u+CcV|vqNGXSogy@kM5<`JvgW;dTYHF}bSY{EM>Q59Bk&<Gv`{ri_y%#+O+_-0CB`hGgVL7)Fnpj~PB9T2w8^*Vnmu)nkljTh?G^E0#v4(NgZ12t+Eb_92pvi9m_Tj@{>q79E-mG<U^>_slF7vcJ6;hZ)IZxgFAolURe8iW+TEH?{e&WkQ*{%JBpiKn8%Ih5GTb>ZKPQlgIP<9x?)(*p$l5V}Fu+TOU#L&#0JnIdu5^!~WM?&{Q>lm7BZ4%<DX*}ZY#nnRzz7=a%*e9w<PrA|7q|jjXTf%&s_)5-mvO+?p%XDp!7E&xSfhYa<`4t_8VIea-8CJ+8rLE;+r>hDQS4cy)@+#xybLDJEa!<=+P9t%f2VzlR0Y$+1Cs(K^1F6M!QSMv^wmq9NS&2te5qI`gVk9K(08=+cip@#pO=n?E7&Zq%mn_H7W6gm2VI7jo2{?{6K=YL%{IYPpzn|p4_*E6B(~Qs!8J?^_|8oZ4#OB|aOK$|sijhb6ESox(zEER-!*)%EMq;!@3IoB^qOGQ8pYm7Z)Ee^fPOjcq4rb6Bt7mSnZS#1r);?&+q9wo=wNeG0>IO~OyIQ34%ua!Mt>eGm8L^wxcbH5kE)yMO(&pFwV{RCMVUoJlQI5v{&Rw#|gmn8Y8w(ke{qXz`C0x*4KF$B14K{Hx;jy_iCfNav{$34swoGgVNa(hgXXoZq#EmQuL>lJ&mKyUL8)OK8^1QTXVOt2XEc=Nn(A#Yy?XUz?t$6$aKv<b`!@9Vwm}4VW_Fpn~nz8|&$(K}OJTlwvmy-<ov_ov9r1lSvn4j2myV}w+w^-UiZ6t%<U83Z&?v=A3f`XASBpDmbxO7iZF1nPfe!6_#o}J<H*&WId<((KL1U?HYwaSjfC+h8GtDiM-lEotwlYpi&0O|2gqa}*PAvp&=3GOs1WUI;2;<J8W4Qu*DQ-fO_8k>h0Q^$5f5(};b0s7H6q`hXj<Yq{|cs@j>!bYUMaTdk?Gb8@t?}qk#VIhV<4AqQm2dVSZ^c050=!n7-5vZ@C)p8OUf}C=jS;;8<64xtP?J{)^BVVND=zwUudLy<75!|vvwjO-8$;v(ut_KP;SN_~~6+&7PpUv0AHkO+D#t5SS#0dJ^fb;}6J97$#I$Jp6J91{fRpIB(H6ryb5O|PT)HFD#fc1#d0?G?7107jad&8}{3nz4zVT>{@Eomi5#~lTixh}9j2Z=6T{dsTpvK>aDoHZ$bHZA3LmXe2YHpp(TzkK0ZD<6LRfGU?DiE?tiF|xf|N3f}2Q21mRY3R9Y-K48tlM7j-$!DQWLo$fl>~CqT8i0ULffMoKcJ^ShO|Bz#UJ&E#Da#XCyAor^otR<2&~44WP>TJO?mFmi*F<yZ&Sa|ONua2OUh@&&qXY(i>rAnfC*e3o#w-z{D!|RbRQBx)D#FVbr4Gr;&#T)MC*Iq^TL@5jmvmMfFD>-=+BK;YJZC}xkOV{F**P?*f=XdC0d?>Is4Gx+$t>8a!2d)RYYLgVtaUc^Ge6PET-)mMHS$D~EmE=YO?th7P1g)&(`*+9;%1FC?*Et^JQ-)BZ9pJgj}EJnUR0f3g)`AoUX?3uO2sM>t$dDkz{8Tq+Mvw<s5mKM2kzdsWNrcu2!`whXlF0tpn)KBp7LzCR#z)2Ysx2iR3s2P<1!xP@@mpV5&(H&03F%lvZHv4ahhZoOjGOnh6+Di(GdpVaO)*_Kn9PON;G!3)-4ePgM_6}*w*5Fp_`d?PyM>Xp31Y6Q_{dKwzS&GP;M4;y;-iFD?iyONo*%K%U&I{o4(;u9hPTIq~NCKFQ@+ZI~Y5pES$=+5|i6ToFZ6%AD_cXUw^&s6}Y35SOA;eQ~y5kf(ncI^@NBXLvBLPm`<Nn6)c@+VOM9QR%Eg(KGU!=65hp4f(cgyi0)(1W7qoxTy!n~fd2J~GSRF|$nI&rZB80323=4rFIg3afd<LN$nZ%d8Wo&VR*q*DI}Wtlv-uUg$N*bTo|>pxg=^9>=5UvrpdxXK9fo@aEsxMDtv;LYL~cr<Che`n|5v8i7JGfJCIHLLamGKna3>sYz=^Cm@a^;xg&OVJH){-G4Ua^t_AUJ2H$|ZUrYvH3PjS)UXR)^khyU@3-;}wt<JLjcZ6G2cX9Q+E18xU*&&08`5Uov_oHe64*LYVPUno3OoRWucbATYy9=)@Uf4Hh{cpX;qBp3hotaI(h^uM~wBr}w#VPfOgB+!ST6pv7U)-K5ynx&+X!T2o-LYU`M^NU!|Yo$goOv55E9l7%YWoA9rjSe2rfaQ`_zODuzYZ=tf${m5vEiPxZs*utDE6Kz>5$e8oNk=2rb4jxcOMI3Z1-)zvMQvHD5=WsD(yNaxHzojKx49^*k7Djva3T{LL!bM3VUN<Zli@p*x-tN;InvqH;r7shvbSy?_rJ|%G>zpl3f*5oCR!e{%!-W%6EuId$5n!leA#lEyzN*OQZ`s|KEtGX_W@Av=|%jHQ^7&MavCyoVd)a5!0p^Tm71CV?q9%2EO3(%UP!U8vU=}_QWcX@n0+hbmhsJ``o$Ukkb>$ZWQljhI2GzTY0<CUT@T`fiEey&`GHE$uGlV^pWNn}e=Do0I%uT7!-T}s`sy?+RS4ERoXJ1omb=*OViTsfgJ$noT5rfP|Jxsn4c;?w^u%#E4Y20;Nhvlhrr{_vCLvVP{`3;KOhw;=jX(LoC+Yqu?fgh?P5W^hyWxd~pY??Cc>pHbU#2V*9_7GHu>#;PEhPfyBx}KbD$T@6HNYH*e}AA&PB5R^3-&&Zp2a9gazgK{+^jULHEli@^S#tz4CAT5nxl?%g284)lffGpwh&)#U9K56M2iZ3B^;Dy*}Pis*#XQ9Yb%w}e00Ur50dK^x6G?Rx&mD{B+cCa^5<fnkFhF*t9jC#87x?=ht@|!)KBc#j*4yx(^j-2!y&oS#_xO7DN|ycrzpv3I$GLY9+cPO%A!J-9z;FV&PtoqM`W9g9fJY`pj7$VLTva_7B0b+)ol7y2&|c0#+~#KJX@>#O{4OZDrU>jlEX}-CS&M)_qVl!z75}xvQ+^Qso(0$g9+M6wV-e{shIDq=@`OzF%55(>cwRBNO??_EmBc=-4ku73+yTuvK^l-vFO9G4}3xBofTNV?9zKv`*839Hr&BnBwtrleQrq16E%VfD7167EGg{ekv$b<E$nf3)OZ9&5ug=WVtK^_$_bai6WvRMJL)P`k;>C)<uAJJ01X>;0bZkl3ct$GJ!7I>SVUn$FApMxr=8($2>i7;scJPfDHP9pz>G8)AlRrTHi8o(`X>trnvB6O`<0)=!pp~_9o6ZWlA*i^3HUISDg@`{9;3|*<)9M~mri!NyFkTMadzybYjrBi0qotOMad%KRP1I5x&e_YBC;i(+2TV2BBwWy$_$n{MB7VVW<#t-PvWx;4MoPknVpjG+{vUaU?G=&1GCn;Z64U~1?ouY3H#H$9XQZi_wdnx@@vpy5<?hpR;dN@35=Z0bz-Rp-3igP(>gcBw_th@8)C6bv&;&8k_QTzmP2b$q*8^3%Yb^7lCg4O?=RnO8d?FCm~}*pmx7pJ6x;gLP(@ywUfDl4=+M_DDe-smRxM)HT@~=}pSV3b+qLBv9QgcbFqg3p^TE<&8i255sME1odYj-2Gfy!nAF9CIy__i&Yncv!4t>(?z;m_2U=Qo-^x6KnLygb}z4d1|S0VMMLrK^PSOp_Z3l4sfsN}gQ7npoa1cqcZZ;Ce)s656A7is^!Hy3ffpL)*ia><s)11ftdG*|z~cwrat{EQObh;V@1!$U|orN~bNnV+Ek4r*oyiMQe6yq&Xbb=>+(A4IK$>beT!>)z5L8?C4q)8DD`a2U!n$f^!K?&+Ch%S|BL?P!I#oLSHMC5YkVotH4xhS*pX7Y1g81V5A&%)XlTzfOD*f@bh#f^3$S2nVD6lUDgp3FbHgo7CXbF(>_cmu_gCR>@tnO0SRFH@darH{-*}{u$ZHS0ZX6JUV;)gb%c;1Nzu}C`{mxIBhV@A%+=dn1THuFB$(Z^&b+6D7oJua^cgv4ITJvZ#GaLt<l=JOZ4N->1(h$zr_PBs#j6jy}4zk^p=T;<by#1WSGGbW?obRl>%o14ALK8`~Oq=IxKC*#?`ickIPrRucuAfaz^idldVlit<LmWN@<0tL{uA&^_#6zN}IYYaf~xdfsHNKI{VrF+)UdMCqF8yY^Sz1+n(M}(KwsE?6eg+tj<tkFWs{3Dq(jTr2QT#lPh+--Pn&-h4aG1B(x!2Y$|z}7wFqFE5VPlRo_*ms0djyh!W7Ho`vQ{dz8_hri%}gCf=yzLQnH|{%$u&>a&lwD!XU1f8<F^Dj`qg#A2#l%|FLj`x=NG*`Spk)u3Z6REk~ZR<M~x%<bNbsw#J7BOX`1N$w`P-1$6`i&vz$PMlJ%Q7_q!uEIin_+WVXJr*?)i7IVK3$*D3Y2~MHs*=B++yr4Xkxrhg!90f3xm<H)pL@BalBrK;x*HRx=Gx9a(@JOUZW4=yaCZO7`|~S;fQS(v3@EV);rMtIEFsE}HcChv8}IlblUg&$Ujx}$BUgp0sB5=jFi%HR8{JF7JL4DEZ%S?^ZU+5*KM_S$6?D+XSrW4=F|&w;%YHFp7RwrIHG0cfOB_n2o_H*K^J^^qf9V;2KDky6)%e44&GyUczYD7u_0O@b(fpGpFzD`&b3eA=pQjK<SFK2R;ul)k8jaPA+)JYP1Vt)c_u{yabb^=DRLk12pDix8$XblF5qM!PNG>ia<tk~v$PtO;bFQF=Q{pV!x@~SIsXUm$0S=}P5<H5d(d9;&S*zxLvx~(DbR!<DouDN4u<UBDF49TFBx?SI^lgL@Rw`lr__0QJYT<WRZvJkrZ$@$h9DK#q3qi_=47dvvRMl%MdgRaNGi&7bRn_Es@Uo4<FSk9DOI42#2x(Rc3x!cYn6KM$92Y542?`2F6WX=0v}4MRto#ZfRWBr}g+iVVD(wV9G4o}<6klc#HvwjlTY!nGC|J2TRU1_sIpOM(LQTa*wjiisgLRc!I4JIO73WeaolY%WwG@;DHJ|b8Qx&|jxy_%jUvNU~^anzKv$s>SsbtvgjonVm{oPs?2jy-}c8^jr>{PNteSbdG=R#?9pa5yj0x-zLA(jhc01`wl*$6wAj00^ZV{xx7`xBBQHOub1=Nb#k3enxIY-_#UeWWTvErX0fUG|}pDB==-5|kM-GVro(Xa3w2a*b96rB`!S{@UE%qP)w{?Xs%TWN<Tn{OC3WtA)6EKL9G`+Sdv(JXW?5#*7tP{S?L)YRyzY>jAdf3FHF;BRXhpOGLy7kt%?9Z;=cbumOb#5&mL5!Qkq>;Gu@=GBFG$w2D2%U=<NE(S08ihg34W5Q9aPM5nIklGsDyI#J*8(E%$4bp#4x11L}*>~}CAf%JgE0vI1=2em*0*zsY4j15Y_AVvxo&;X$V)5iz&_^>cEm@@(nY@leE;DZ}X*JUn+TMDK_BQbR{U7whbN-(t>Mhw&1Xw>24(oj$^?c>Qv8zGnK<kBK*?F563QPBd^GHOx5f^ospSXe|UEg3r|<CBUFk`-nWE-~j9rsA@!Lx=?OhMYC_yKL`TyLR*GL>o?LzyD#ne?3raNQ8)ZkYETUh>RZcgK|wMyDwK(`~OlQ(WEl9IqZ{(n=jWD*Be*RRt;Kaj;Vs~s2dW&O5;j%`8N9W{y_P0sZP_x0ML)`&R1ug^u^Gm0g=Bxl@>eO>H|9cXsbU%X(AD_fQk}{1%w&oc08P~!FkGQDLgQ6toKSt;Fxe^<t&^M#c7;U>u}tgSIkwVa#gCz0uMDfMU7UaAX&{SF@kizMm)MG+&)U8J0pY?G7B1k0|yo;>Q<L>XPc5jv1^WJAlciQDg{bo3&v&)Tbx;&Y3*g08#NZBd0*Fys%n=-LxyI?$Co*YC)Qs|NZq5u`4Pg&;k-X(qXl&uXu@|Oq?EEVp#;q+C(kykyBAINS7%`}yu34((r5H4eSR?a-urSrCqQrlbu%l+_mfTEb5QEIVOf2a!|H7O)sc(bG4kI{q#W~2cbG{I+0Qc3lw3JJcsJMPht6%Ny5|@>GW|BIe>g|&Zz<*bdyD_z%)G?u2;C*r>c#OMF>Wm7pd8X0M<spZ{=v03>0%ur1R1i%4vYN{)hWFvQA#;IHXj{dqubgx*7mxCayRCXQa<)v7JK`ed*k_jxiR%`V)xA$AL(XVRjJ&D81(5pLXjAXY)Yv1d)IlGhRv6~YusFhb!yFKeD726HoUMqGH!lT8+xmkXfz^0QjwzF7h6M{mj{B+1?Dn?EKV@zrk#!5jB3%5TAUbhBUg*&X=zbu2F`ztOAY1NL<x2%*gNf=VeC--@Hrc~SH5}maBFe23&blXt)v9Q1j}?$%`e@(jr1}rcXKhu*TqG4x!08iE{nt0dtc%Ta~OL3^p+m&BsrnW@0Cm|%qvu56Uy5`*xE<Oz?hLpDhGMA_dt~lGbnhi2wHKAaS)mWKpqI~D*g34`~S%U?Eq)hE*kR%5}u4sn#7!B@<av6dKFBId)a*K5go{dTUuH`6oOovfKGrIf-VtmB?n^BEOH*40FMx15$uH%!B#+zdLdqj37><$H~b(uIy`(t#E1}^5!}HZB1T9KWswr;FI-&YyDz9~qRW6-<TCXa`-UJepU4$?R3)!Sr+Fq4mGsT7Xa%-n#R$tfO%u}eF4w@AaUbz!@kif%xv*2-<ewKtJs1`xPN}*ZQ)%IC%pH@?OUR_-ql!)LO>q-q7>1R+0<C2g!y<`Bg^RK=*JaOT*PO@0?Olt;`<^^JGRX`G_Gko}6GQPh9u^Vw*%~Hw<=6_9#rImX8uv)pNo5mBoI-mv8j18Bb=q_ml$3K`|6Tm(^(j;5EaRNgvT^pbQbPX^vEdR0yz^9#L^TnMWpOI>JV&;UiqkFV@sCa69BO4ZdyU@te4Jg-NITR0eLgY8hgz1WXM5~!OPa{e$I3U~U&q}|`c=<}im#0*AElr|PR!S9X{lgie!d2plIg;gNEeQxTyU7d;d9;ld@gnJ%JGx=v?(!=aWOZksog0(V>6zSiGp&H%^o$?eR&hp)_7b~xf+$LX{6XF%kG@J8Fw4Q53Afu<79@Ul{DtQeBk5_RA>z|poa5~KqE#7@S$f)6jz-gHEysmmsE{gb~Tyq3PZ+qQ5as@@9&r@ALfDocT`>EOes_sm~dq_THma6-DOa2zj-q-Hs)rxlA4Qh0u2wcVMF1;UPgAO)@5<tt;C5}^CF#joKR30MZ}dvKAHkS3URai^OBGh;>&zPCist;mjW2p8k?9VJ9w^X;@Kbx@l~}`333$zBQp%ilhzJ6sSc<#xr!wTfFKByFaR7HkjTT~crX}@rfHg}AC!SeQwk6S$->2OWQ?O37LtS!Mi3|i0y7wBkN_}`vYWC_6T*7v@)5({P^=Iq==;8}&EYYB>u_4DC{sp_ywuQT;pBnN+-B|9N3)QXZVn~?S$i9u<#b^IRy>6^V(?#=!g*Y#&(>em7lMa+|G<?;-VdYwT(C{TeSe0l&NA$Ifyd6Ywe>kjV+6dMkS~6#@hRP0m<J-)j<{00yP<!L7+*0A;S=D1Ao%Ohz%6w2<*YE0r)hcu&33JLQMZNAEIQh3GG1?{MfNMfyb};0U`06M*K9UJVvIJbgD4vW_c>D8K=U3*5i}~YOgV6Y{t>?#rxu``0xV8=n;2Om7tqXjn?{5*<{&o)YYuUe`~CJ`Fw9T1HVQqf6rJb<DC%rTrL9`p)EN;W0R%!k5<C7VutTzdHzQ=z!@+r*C+2X!k3hgtF}u!2)L=7%_$3PS8x`IfSJ6h}aIYBnb_mFMGFByx1LZC?-1d~sY-%0yiTK4bBdk5YdbA%zhMgwpiYnkoL{S(XU60d@EN09~;nsi#{C5!Gx7swQ87^k7_l-}83_6}-JeeJ)A_AU843j(|NZF!B-VZOFK$u$-5KT;~P)4_YZJnUIjiDrS>E(Ps0iroX5nsz=aFYG~283H8Q#K#Mm$naIRhdj}Gz4<yLUw#onAhb0HlR7)rS{s`a@NO<(1jY2oTwo+gC#d=U~IqKJr_q$R&K7xF}q~+{G(lnA;2gdLxXt+m6?b;IllA==CRcBj$v$otZpxr5ZodOHh2R?3=?!Fs*#J=v&o*S;>*)l&Xv+qY_glw368Jmh1$k}0o(721z-q^ND>`jt-;hOWXWtla%Z$r1QD5tPn)vYzv*9*;X01MFtR0mwZx;G1zBucz%B7kf8RN{2ANE}Pjyc)=>;p^=sNakQBo2L>>x>A?!cYUgL?!MB)n<~fEZgRRy>iPQjAqYkT?o|1Nfwr;8LPw8|52<ZqB}Z&yjG;L&eV~09PX&9DGP(I{`-@3S>s#cdklt0u}Pim4x~81a3Y{zzf;Z@w+ATEQrCkF{Pj1-40^2lTe78!4TSdFwts5uM^yr2nKi9PGVKf+ra%H_p2L_tn}=x{6l1joM1sH1UGp#5CtGs`C<;#9dk{CdXK_Su19JBz7BLbF|Kf%aCCjw-4$&^0zYVR?n0=;He|tFU2LcldB~)y%d<*GPR##SoT|=0r<RtH{SdY8;t@OLl&65_D2brV0zRzek`}0s`1n?=EMxN9@jq^<QR=fWtZ^OI(OjIf|1kJnm@`OsvvvRTg#_3WyGQosESZUuOcko2$AQJ-t3Y)!>Rw1@rZd?B-Gv@CF>WN*3`_>Ih?+bUld^F5pWMVB4_=I%+`t!hiwj8d3%(`L(U1Z!tYuG8CwoJuLL(A&Q|us3#k!-VraB(~JN3H+W?!uU4}-ya@~)O5Q36kAh6R6RnABXypmV8xT9r|mFq6-4c$<;_jM^!mfKp9F(D>>?D>YkKSDI>m-!_E-^b+{0WaXo739?zNw<*eQp6r4}dEEFI(s-V_@496>9X&qFMI%w=0I3KJz49StkBg|68KNOC2Rw*oZi&w7?>I<LBbpOf9SO%&lwxgDI^oxXxib)Q-c&x%Ia!bp>$dN+{e<BOqXiPKuJ7n1ag{nL7ckGI6~@~D|8v$)7)~8=0Lc~N++^_lMAZl%+&1c6$dmL<+Rz@g<wGHWZA-OJFBmWgBXqVqej}Dx9)u@Do(jWVgkb0C8)6_%HQn(TBx~0ygIBrsf)83lIaAxRfy&J-1_B6dL$MDC43q;2geWx6AGf7q77UcYGUimbMX2Mq1mO8i#Hx-jL-OJjHbA-SY!;3=;5jcV)rmwMm$SlWm}~2}mtC9y-Jfiz$Sc$8IJ_G$Ae*%<f+0uWv_+>Y3@p+~REv}55IReE?t)mVkOC@AUxKXi>=rQHEJ7JbU|+K}Z&Vn2I+Rw;WJGr4uNuYP_v|F48b@+i)?irsRd55_<tZZueZr3qqckWO3_9TF066+E2QOX^O?TaI{wfPjX+&mYFd$m-1+P{e#&ho30FEllU`TsGs;YS402Y=f+j=;~@%=XZqx6c8WX%nklj+K@H~q{n@o!M*LiA_r;w2%sxUo|Y{@Oj`SR2F+nuIr{sP)#ILZyyLEgR(3Y%BHa(IFHCT5F`XYCfNYh93J-s7VXKz_OzBCv1weRkwE%N6V<<8V^DW;M88sq`rzz0QG@Rf9qAIsIW{{LjN-G1g^30nb&LnyG`@D7ANq&|IS$D!j2AB1nUpjM*?9|0$Y}+)%D{`ry$$XU0sRVgD&(+6<_f2a&wi<`vbEM?{z1O-*R_A<|Z%hhFGfm<)8K-^+a5J0Ya0UOh#TWRwyrx6<a>!a<OP(QU8}f+4!KJM1n<YnN|z-2MV`rN0l-(Lpe&nFtou8@0i*JNe%3PK8LBH)}ael3r0oej)NpVC&E(pz<~4|30jR76<l2q2eu;INx>6_Ht3*4;1COoes7Rf#zS}!6_T5^hc3y_&FOU!*5QbGCa06JSpm7pEy*Us(BkM%(+>o)mK3nJO^s@3GKj<RDB=W2130!uI{lOxV*M~;<enkJlq(tDuC?w994S`QX%@^BXOat2(P5-CY=W>{%C)bWwQK9^W$=ZOx!8k}>F`ShQx!hP+m@#m(hhKq_+ekip%23Dd|;Qj2fyNC`4Pd!Txc-lY4Jy-5h!=U<rE1NG|H|zZ>zWzTFnMV+?wL4z0U+Cn=sJ|Ao$Tg;z~=itCsWrY{QUcK$xY$^ri}MRf^6JQ%P9>5B0LUvNv~%*8x9o!3RIgs|r8ZqJX51895#{Q?dE!@|vRhStQYg@6UY<WpJ8m0gSc}D4eE>3Sy8%6R$v_#t*w4v!Bpk0hSdC4?TO$@L|m@&?^dCCETrI6S7O~<H7%l#%|dY11yEP9Xzq3-|Zavs69XOV@U68ZhSn2Ct2Wnsa1=o*1pgs7>b{lnQN?(W}2OZnYx6u&q!gKz!pArvjf4EdUC&tO;63JQazuUY{f?d!06#}>mD2vS0)5Z?!!)@?xF#Tu3>uE^+}oHigJkY6OtibT9>AtAw-+?BYkc3DF%57MSFP6iY6<~Op!(#0I-2|{Qql)pdBp<@xt!<mqbNO@AoCPj=}o{<;%kIq(qn0hTtlKXCJXde%5z-Pg-ffrEq#}EGAJIhkAt7Y1$N=oN}3UFn06L7I`)<5ZpAF*VTk4QSuX3#`mmvMovsmh5x3y#ZRfzxP63iH~)<uVY9T&m~k`eKUwm`;S9wnjp2jrG{(V3&@x1VeHZC9iIXc%%+!}|--SYFBQn`pEG`o3cYyC`Xly6~y6BRsBcqKloDQM7^QbePVEv-9N;B|1a-g5dSinM)<b*x2fpUcA1GZwh-<u7Z7XuEK^B>+{$ey%e%C`eHEQOk6=-ap~kfQ=HN$^2IwJudcvspp81hFvLs(xAJVlYZCbwPEYC#h>|0!&ts9-j-7aq4%Ep-IlB{=!fAeC2&2E`COp@Iz7>bf!+W>&;?maR>8rLpSppmY<-6ez+!WyIRT|$;a^#qf}3nk8Zw;bu|Sm!np*RTt}v(WLnGn7XUaBYCI4H<Sm?<vk15-3DWFuTHDUfFC0`awcJAQLtb=TmWd9G?W}vBUeKE_`;mN4YJhrRM=pibr163g;3S&rVt`%1{a27SQ7`erbC+M>8vq7aK5bi|;i5qjMZoU^65Q0e%{$x(%OZMi*w&+dL*^t|gkEtGlbqzOh;Hxse4sy$BFPRSem*6Itsn9N1%F#Y8yz1N&|~2_=elI8gsue(dMif%`I1IW_UA|Cbz(<b2eVK+Fb=i2l$UfTU>-0w9pFd0?J08+)!@bmt(d?nSi=d}u0VyR$YbLNMlAhCma4E8v)2y*V1<z1R1sZ<O;W*x{n<rlw$YS<pwC8Bwx>IE!Y)%t<_uiXp~gt|udlZf{hE+7Lgp}QfP63%N5B-qOnskl%B3H=u~d4oUwA~FGchLYzc$Uk+JH$)Zr2nN5=L9jeN|p=@GGY{Ktz=rP;y7<V4W|(nN#A6lssn#qTG>WKCI^YM>}`=RVB%ze&vr73<{opr+{2-B!SSa$m0N_MdC|o%d+U==0)}Gqvb=YKuduKk{XWyW_W4?^WK1XpWEQyFic~yvADC9fu&p?S8Ii?(S=S~y>K_h_k!p)NXDVI4r)w*afJ+HgOy{H*%++ReRS@F!d10?;FNV3Z=wWGU>lvCZsWyqyiM|U#lI&Sg6W4Dx+lOn$kj>VNgi#ai6~X>?wb#l<nBr8sosY3;>wf(`Q)zKt0~yz()_bO#EyN0nd_E|{;awLu(~%Pi8Hr|QL-$21n{Z;YW_qRhOW-)tNYYiM205vC7L%0u|>a{#O^tBNFil+X53NhazWF#-1^yyNBG0K<}qk>LeDF6Cdn011nPdxwOABa_%)Jtp+4UNQuV-(t|{6g`fi`D-TIl#4G6G(ANG6AJ^-KQ8ng-6rb<!q$Dx~ypNEt^)Ck5vnh^GlfARaoR!pOhg``$rG+0UC3$}c2{l!S*vUZdDfQr(*Y^AbyK9Al1>W>EFTBTn;wBGTrAmt>v^drc@6X@OVN8M*W(qYhvn5K0)W7BEkioL4If`jv9e<J1jJB*n-w&=SUe3Ac=+Ju2PmP%nH3(?6F(^%CGh5o#cgXs@vBY<O;Y6(F9FGBx*NOy`M&&KuO%w!2sMF1+ge5Jwbe#UHG_;U^kQr&T<oyPJb1l_M46z~MSEn%win$d+6_O<U5=bu0vg+%<G>_Tt*bQO+%Chr4=00ZDP{LQ*KEbnZNGSK7Imojo03em)%fPRe8f}GH&E-cvkM7^@`YlSp;Axej>!)-}y?y#9bT${F{i~`MLktFLxtiW(2AXdAbc9xS*EGhQqsC8^96&1||{3=0G)hjXK*fk>`GLKUBP;42n9ItWHjuLS;qqAlqt!YL`@Ph$gA4pyxqP0*WN0b5k8bs1(Jt&fOoXQxgSHsEENYn8XLu1o{7C^mx{u>~|M?_ImKMw%mahcgi-vA~_yW_IRHZKRE3OxSO3u9Sr%><^AF|Sm5K_gJcBY&*qrZcQ9kdN_)vpHZq&Uz+?*dWOzxiN62^laN}&u{Ei927^ZMu_s6PjSG%QL;+8rs_XbzPze%?NM5UVNY%UZ$9~mIJ=DO(&PtrEZo()C8oi~H{~75n1}XAFm20-Xgw7A%0A7X#S-ZZa1TEORg(!r8sf+rqj>DP>`;l*A=e;!l(9#y32Led&iPu+mi2$A9~@8h=6X8@w4s%><W=B3QfDor^vXBghJ`fi`f;tl2s8(k+n(z@o-;@*SEaw)^19p4@v9>o8A7oa8ujuAH$H;%F))lrn{%3*!=*C|RA2}67IqvLF7W_eN+>Pi2?HY{lfy-zxilIC`VoSJVLCa*xrNKO?thP(ACEdI26QAqrm)<-$h&T_Ho>!Il!wu>6fza#T7Xc^*>-&GD`p(!CU&~Iega=TzjFn-Y85hDObL7FwKZKjyq8RoLkX$1hGCqjeZR@sWGZ&X0?atWqCAjk<+wKkOI=N*5%Uuo4mNjcB;lppTElS31ky8k53{`aPKekCj2Kf872+9=)>C$5D++-!;Vle6VS`;=v7j$T@q~Ach$?-P3715EwT$Aj`=LAeH0ona+o@abBKvP_d@A}!Ao8=)Sy9m6LO5!?4mF1MZ8jpctQ-(UF(|h&*Xy23zD<ry8i5}K3HlefpXLV(yCoXEx|u*2JA-Dps(}1Li+<fQLR~*zrpUx2J6Rs*<zC1gq?#U&fq2isR|KK*Z=v9X|8b&Nd1wRnSFhGEhbfCv;%YH+(Inh@O;w+A>m@>yXcp#IdzSlS6hj1~;;Dum59|&wTavrR=&GPpoq)*z)`i8ka3h65_J@boDa~h!%_*i^EriSMx!=Yx0x8Y#1_f_lhBtxSiuhgJzKI)g-`HGb3&)9VoNbZ<^NvY9%ubkJ`U!~VVK@$r&d_c^*ILi%TW5glyX~lyK8bM_$ij^j8Q8cS=;kQTcWFl22^57VoQqvxiw?fRw~LX=SO?E-Q5ZdAxAjBt!39FF?fMd1kzGVQ*Q&_~$VkU9iby*#<odT~e=%K|n*3#DJD?s<L6^i=ObCeEh6Vn4khdV4p?+VE#g_xIxbNt#uK6}l!cGb%%r6uKbOS#^MRa~`CYG1WKUrPbX#4M1XrLIa(vh8oMYtnT_YmN@D|FpsC_NhYE(vu41K%Qeps$Z(G!`Y)g;n8{BIVU-5woO&8y1Z^)`yX-WUhYTT`8$=BlL;{9>TKfpf*dM2H2wJH+s-L?{pq@HCACt_RhjGAM$0M!M!?nS5_iU8siDo?Pl|w!;ILG=t2Biy9eKD#N87XVL*%x4yIRL4Rvu_T@4tbj<WlGM2BsooeMM0pOJMsNvzqD?kBFdlq)b8foy-o%dUImHk3j|zV1hfArNejf}HZ@CHsrap80|;#>b%(nVgbX9vh>ckyL{nGuKMe!sBIP7WcDpOMpeBIN1sW+Hel=F=T%K;sVP-NXQ&CaHWMMoQW?T$srpsA47OJuuVXi0#x7JeHv>7C=d>IQtYM1q}0~axLwqVN@(5O9Bo{s;?7Q^+{D=yGP!0Nyvptc_Sd|J;5+`8rp1IQqQdG9Y4R*EW3U71^WR?WzlQ6s@HSTqyH=vJK*w;qo-?c%d3rRivCT&Y{NEQAzdWOrc84kVWHZ9rY#9>}1mU~Jh@lwAsfQBnl9N1jha=WncLM6#!!+bb6&;dJmz~hKv5BhKY3G{kBmi`^0>GiVxDCYn8Lgde0e_DTGs-AH-TSgC7x!heLO9rVRD4j>fc6b$lvfo2FV>k7KtG^~=slzE1yS%3m8|%AU`r;p>2%P<ykfw`TV9}!;s;GhF>T0C@L3spCV)9L?u+5D;|q0Mp%-BN^%PMmz@!9~QbJy<ZO-vQcvfu<sIPo<m#uqRWuzifg>sJxcO>!poTF0~zMr9uZQBp;>}Z2jssR`l8=}{+4d<BmZBmgj;PlP#fS~U!&RmqLdDc7{INT^f2`#A*M)34eqLD`QvWufxBMH!Y!t|u&+U%Q29Mmy<%t<y%72R01M1T;k)xParCE*`>TeypO;2q!A0i6JWA6cO6RCZcK=kku0H~n6AI0J}p1UWE7DF(%>)guf+cCPVImZiWD9U-xMZrBAnzn%FWMQ`LlCIOe{$?+P6U>CU<uSR9dT5wn042>|_KT|-nH)oaW){hBye?i5;@w&Q24Ud+E#%ryv?p-{tpGa0Tv&tH>@Qq+{JT$#b+N{5^P4Sc~-BT7sPq{X^vnLDp^RHFQo=WE(!UL$d?cvo7<m;>_3%|=gdW21r@jnb8!OAED0li#2>KVVtYgD1=>s1&4C7=2DqGCV>V4~faih79siB5lsj9`pW9o4BwIt;f*D>~yMW&{<^U`G2(`7zXe8WwzLfe3JD32;D770*wXOCx{6dSyCwm26p9H!#f;;9n;=3FhI}CPYN#mpOz(hI4>gOi4L+GL7(nq~*UP8z6}i!M9BxEhi0rEF0vc9i{u)6W3;uj!<GpGaJu{EDIAuu<8hGEq%qrQ!76K*QoZcP*x51Mpq^8SB})&RXCoaqja-qnVRZTnBmm(l(?vz6$IA$l$*6o98N}h7!SgdmFfXwgZ}<X8KtUd(eHPGCCZ?G1j&ze<P?8o_xq10q8i*-k@?mtV1$ZH9c!tiR!kSB>P*~>PaC2x9iX>8KDck^m@Uzdx50hh3usx%)qZib$mnBomjsqPdV0L1AbROF7%q;r&*4pmsXYPwW7+ErJs+E3v+*bpft4?TTRp2J4OS)Z+Lp?gQQ)qkQS7;i0)s0r+a+W087&n}D*h8>;^x&7%Z5x{m?e$_#Df`?@Hu-Kb>g`$T5xB9uh$HTs0qp$4H2@RS}yfhzVQvNjB!>S(~1?>F8Q_-sI0+<D(NIZoX~eO1q-y6ifg3|{6h0#xKd;DvR;ebRplJ|cl*g=p3EZrP6cwZ9o(R2eje1Egbc*Z2gG4qM{3FOavUztQP!3-bcEoEx4s2Ep{0Hqv&Jb;%=@d~o#w5CqzWZ6H1j~RAH%%gMsl-{0GV%%x%|548K(;ZWGAe?RCr!x(wR?v5!qP$VKo^%CVw`Q;T&T0_U^(bXvn+N5<7x$?7|jgbI$A!8?w#mlf?p~D|dDh%mItrxll!yp>CJ*!jgQQOW}B)=@}s_VFInTkjVpiBeMs`81i|B*0zi*)CI)@GBerJr6jP{)iNS}2&I{03!)k<Ecd<yr+RYEQqfA>Rihhkl$WuUW~LEfKpuwf0k?RUk|qq*?Utq18yw^2Zqz+)kX*wL;uyyiF|oekA@Oy*@bC2&7n`jP(??WpzR=}PF9eE1F{=HkBA4b=<5BHLsvf%fSk*(5mZu-IEmAU#4SBW40+@-Ox_|oFAFbhQ@8}h{Wn7;789Do&_+8aa?(Wp@mNa#v;*JN7%7yU$OE~Br!HPhOiVTaB&mZR9?FWDQM;RiY_ontZvI1w>a8N}j7<;MY_t3?TOecpk0*x2wAJT(c9PqppKn)lR<8G}3#af1#qDHZT%Vs*qKe-N9wTVlF*3Q*#IQ#1DiBs@aJDiCK4&xb=d;U9UJ2K36i(?nyPY~dGdBCVK54z^f)llZ_A89pMA%Dtd#wvFFHAEuo-vWKjSn4hjY(}6dMnwoFeVV~ExWi~p!`^ck+d0SeG(l>5gQ(4dLK|TBG^5^`&loD949vSbJ^oOU>65BRu^*V^mdE<8A%zDbXmwo=9d+aU9K=G?cuw#Nnd_zVKzG1e<hP-PZlH%ms9u%5N7y<Z641WopLE`oKt2&)NBa}sWBc)@L^-7{p$|K-vvJF*cbDQddnBkAvyC&kDmexGtB4#mS(qaZ!hS&!xD7LW&o6oOZteVvTyNtDqC|=iuiyt!`KP-$IfV_lQ=n~}*F#wCS_Pn5v6^l2mV?o}+GO(#;k<o?<7PDz2?S}hh|N>Ti;j&w$gI#4;%{n`BFD%8u><#r*Z1R&u!{k*l0k4#Ol*bAbn7w6c{P||YoYw$9RutGKWi!EK5)pt>qN58qL&TyK#e6pGyIF_c^kk&55H~Xg$OEFoOmKf>CB?|ZgoB}c7g}|fd~a^^|xEv^EV2%L3DOK1b4XmYXIjj5$AbteTF}!vSE#lOnX*tec%-6_&I9B5qSUv9DOUtehsH%<YtlMT5+1yN<$^nioGz)%Iw?qCA36jVw5y#LUQ5kKI_^o-b*@kgIzv3tRYFz#Ui-U(H}&np?N2vZC!wAO#8%?#7{SX;5LG3or{@Qr%;y|FVo!1s&v#9M&Dc&XK}unj-%Rj{l#I>RKII5Ln-6$4hHVc@C8jhs~#%$KXPyVr1A`7nRbo^W%tzex@L_khO!~yAJ!lk=5<#O1@7lNV*ZgYtboYPoy14OJ1T$$4SV|l!Ow3i{)dH=ks1Vj#zBTti)`AnPw#YTf78^y?SU!3rXAC?=2^0cE4<)n8AG{TQ#&fKIScmvq>>@@+J$67(Rt5hKBSu+vVAy!!QIhYNH$DLN))f%@$`rursvA=Tc3ao45glyrU3m#l_+lFm+Wv$e5^!w$jNcZ!q26@@^(Z`EI-X`?ds%Qd=!pjxs!vFmbk5)nX#Z8Yf+Qa)Dv)XEtwozcZ*Sm+)bNDsLoippK}*Y#X7Lgz@z(O4?Bx5xaKzU{eV`ctpGH>%(P{(+<yc30DXjKW^~}v7*;UV@FT5^p{ZOL+e1PX>=@gXz70H?HB8#-6yz*6n?G1imTDZn*bcSB4eX8cZP&cE2L36C65~NbQ+}qc5D{q*i31<UU)9J|WWhX#-p$l`9L*FNxni{?uuLp|Hh^%v0kRsTM4)uI+i{zQey5H(VpQ8?OL{5%58ADxxh%mJTX3zOja%xJ13MBT8OiSxfQn;19TKcI%4`6~b56?}bA6uVyGVpOmDHSgc|;Y3JO|A9iv2xZ<PS+7m-?Bw2F;oN7Q98oHC2a6U;<fJZI<Yy7+kbp;)8=+ggu@%aebA{H{da`*S9_GUpq6rx=HZXf{Y$dY_Jcd@*5HmI_NlFXW)fI8|s)lX;?7#`6%+679&PT3BmvnsPcuNan~_UE!$$g-SKvb-6gVY0Y;(yM13L?+GU9%QhdqF>>#^<LLh*AF|?4Z_9QY`I4zAL<2T>g7q4{AUbHAoVY>u?_p`D<v`pA0`b3f2%Vb+K3N#Ce_C>5~m@7{x6D)^Q1OwjMUNhENRK6cVw=n8H*J2>c2qX4@7PRjR7?D{@h?>%+h^O}=0diVxx8-Sqd1ANiSKfHeAE1X{RU?}I@^1T}rXkA?3})+}?&x;yP_4NrhK9k5CGE}b$&oCd8C@gFUwr=$Wl|hgb!H^2wa%}gYxZPO^wiMO@*~f-{_V~mP|8(nhuyGfhA~nfl2ii125YqiMbBJ-74O<O&iT<M8yoEW3djt(J)~rq@;z5`(!5lDP_a@ku6_ew%B&I_#LUHfmNQEWF#9m2R@63X!O0cJi!Fjl%ZRrb8sS_<?vlx{CA`7?i1|&my}^v8B8{2kwU#1ln)N0o=S&%!pa(vbFJrzJxLxOE9~&Lv2=wIKfoNEj`sk)4kv2RcQuNQCo1O3LCU+p=REVh3KB;-?VZTHY82+735L)!XNRuP51dMnJvmYB8UC9weT%7d#=+_1v>S2N>^}4Q~Bfo3^Pmegw2$uX*2PJ}FBQZptp3Dyy44qOGLsfJde0F<OqJm$LX{Bm&Xc<wRk*sh$YkL-|RHy!^hj<YwZ1!r?nM2f{+I5R%vBUJcYaz481Wi<QQd$qM+}BmVqpAuuOyd2T6>uy(A2wr@xOzK03oS29m~jn5H)QNw{O_Ocm7LTW8^0ySxd>$9*^HyGY5$VlfPsxp*YeFv`LCi9d|XMf#RJyG=>XFKETbnQ8{xbH2Dq)st+JLY2cT;vbK6OL6nu#8PU14Rq$9-O-QuLvw49j7Hs}q~2xqQ#YV@@qe=P@7#Zwh;pg=&#wQMY{)8Hvkj)zh~zE*Pr)r9^;R;o&Wp4aYXUWguD7dvvoJ<vO3Xz=&6Eyi4pp!czqA9@Ffjh$W>@S^Hbs6bOS9xEB^6P9Y6(#zXy%XNAO9cdQfh1RSJO+g3K*xWXG8rUJFig89l1S3hoRoh}w5npO<hHLnisOHrMf5AetaFz$V{`fuAGt`<6{*`!WL5SYxnx%Mo(=0B|;qlH(mHOxT>xMv}jWrm}I1ZIEclmW8D;&YjWom?)?if<(O`Th9o~<^tV7Kf{`JDxp(4SXGg-6b*So#wu%E7GNgGt-p@0^5Z7%=8MKo9i$_-+SpClu%Fte_c+Z17*uc<h~9wmk*W>!bxf4_rNuf0^q|LdMGBl3NspaU#<`1|WgE@cBNCjzeOS7(=l{en76?n|x8!PMCtyO&U-?eHSBp5*QSHvjOW@DC?c~d_)_qksmnmIlE%J;~%$Mg0fxi8iWvEHQ>}WD+4y*dSTW-;vz8}y5P7Y0<$PAFcW$PmF*_mD3lYW_nU&|*0p#*Sw?5_v$5+Z9efA0z&h1-wj7INhitmOqv7~UaGSXQTT5;cP!I0jbZ}LH;lt~Mx+zhy&Ly)RxhH*WKpt_ax7e0Gq9TKp1*p<eOIno8u~C>Sj*BdO&uD8s4Jmf;mXXW`C2_aX;(V($U2TR|=T#U4<WCU^;|G}}(q66-0kRRjZRy!JVd8JOZ3w`j8V48YU=IAW5%4I=S<Tbd<e~$|wEtUmHJ}H!EZx<v2KwVi`b%CFb;)IE)L+B^wx=&_#V}<{kvNB*F%{kj5OrlGTe-ve*_7gduDF{NoO%1=3<DZ?NQ2`HhqCtqoZ(c>oelLJ+g|+SR3czXk+4x_Ihh<I&(;#J%;X;aPE>UXECXl0x#bB=e1fYn+MV<JFBYa7d$PqOQtexg=dt#_bkGY;RqGygq868d{U?`$>W>1H##r%YLJLGpUMLflqugeZxvU!;Xc~Q3-|0FV7Nqzrwo{wMI2b<l9B>E$j4;Ns<&i+U7>I%J@N|`Z&!ilyaa`-ol5(IH|M=T?qpzf%sU+oEE!mq}CLo@|d4%RHCfI)yl-fKyn%O<~YgQhhHq(cYQ7t9c(n>SqT?KVs+TJd|DNt^sct0&}QXc;{SK}SK`BwYF@0cjhxvOQV)A0kEp9Iuu!?x$XcWr+lEfM{EW?yi^yxtBIPaeq#gtxi-0-x~A;e+%d;PATx>-6DnIs8xluxYSF&bn=gZRWv{Ps66$98Yqjt<MLoi%SXI>Ui0VpdCjR>q+z(Zy<wJ)uNC{8_r*m&$y<3PZ*q(j}iIC<paYkuU*hX#T%7$H~sCV3%@hX8nqrZx(7PVdt5WvLeSO#fAA#bUoX&>=avZOZ*akE;E)!j4Ct)8qArZgwcD&$P$=@-9~BOf+zcX7$?Zdb%|}heUv<5FAXD_INIo;00*l_H-$B!*j^7ukXXq!-`iASKi`<m>1ttWpL0pVRRzT79H-^D6m04)19=XfZ;|XY}n=C)*PI5u={{#;2i4F_s`iEBzEz48C?tOX6%Q;X%7-NPZ*bJR%YMR4PU%Mekl0`Ja#VI;PxDKt37fJ}f3}R4K1)Hrk%pyyk0n4xkkw$1NK8~dEkEm#NEx)GD6c@^&yX}<(sY*9X>``JAacCkh8qn01qwO7hI>toR<Z!7BD+0iUp|A#oP)mox_gN0VkJ6T<VHQ^)!X8eftNq&($te0d{ev`&hBhqAmmTh5Z1{yc=35+=SGnSi&vYoXxQi+o`C6rP?52Nl+OA=XsP)@zZ6-nub1)xVU|{rPMeJ~03M`h>6q8)`pXs$lAkb0x(gP2pB!;JXRa1H`9UF<=D%^v|G58wKR5zMl-Yup7u+OLEc7KxNgw72e!H&ObX)D7(&=cFe2n6)E0w6h+%N0hU$Kq3gR#jd5bI%d&qb3=->j2UQJ4IISiJ*(-jGbf20a$W<$X3aZY`YQBlrWWBaY-V&b;d@x|6;8!Ub2=aVHGb2HYJO_Lt_4XV8#3hvQ&~VE4}~cOb5aS)(FBrCQTM*I1n7hs2WEn*I`aT8qYznvz6Ry=mAAW6T#3vzRkhx(NfLXsm;Uq)kzC5Gf2wulRmn3kk(BujySaW2&PZKYc?>%**;p>79E@a(|fLYA68!GitT$iMp7Y^Aylpfc>v#7Z8Zo@oCfhk6yF~C3c@ysv`y{6{m$r=ffl;w+RCv@Aj!&tw3azs+hN0=2mTq|E^vXg7Om`2Vn<XmkZHpcwOGSgJ8h!Etr}xQH{tMZOh~P%Wu531S?ZvaIW)waY~@He_ltoWS9;!MQH{s+CFXkO<Ptm>oW!W(5f5a*eLS$HE#VL*<pF6yzz{Kb35B-*R7{{Y;HLnCI|@BqxXF9e|AgMMNb~Ulz7Z6$J5X*$LhG~v%lC3hV!lscdVEyx$ut8&Lka(HYR{QY{lWrmXWdq<v4_mnoMv+r!MolY7()5!H`hngky!*uBlb+k9`Y^62GZmWWn1r+0<7a4X2ci<`8`3u-bB-;noj0vB%sPL)dX$OF(m5O8kchg;*EWn;va*hfoS=tb`T4aG8#JhkJ54>2sG5qno|S@g7vA9S=%L=9c)m;kwa{*&s^T>A+FLZqy{^iUCHxi<p(5IER<2<FHK5gzL$bb@az#kED0l^lkq8NwHWlxcTY3gGnM(lQ22{DAC{%vt!D3(U}#E!=Nr{v82%NgTBOJ&@7V^=L(Xks*@zC-EbG$SGaPkM^XN;ou)KDUOq3elw03qQ0vdo`u;mY^Nnldofn?>m$Z=SueAL^<PuCL;FcMBmq!QjtrO^KNuI7e7?wx<K-~9=?Vjw=!(>lNq=L)kkBpn@z+wo(EgGZiMD9j&5XgF1$*6~M=AA7kT9h`TSn(@gH$0^nx?vTAL|Jx*4U?$hJIHfFM4p-<fh1a-+fI5JYXD@y%3@Ra0vpm!n*ZgEom~;{jXfDPKvVX_XPn1f@mkf@80s+*B*TNe<fqRS>q0uXo+cnONlbOvL2zdf==E^Zpm$N;Mg;u8cEIU%=U_@725wtT@f_NM#BX8a9hknoDFCcr>1IA&3HpVSHrjZ9$Mm(JKDse8BBI@ccsKg`hsW2)s|Ece-)IquZjrIk2c1WRAF((rp7mpbw4snqx3PMJ9@)(*H{3vVp2bp0V%-s%SN+CcHH8f(hgboqLM=urgsHj#KEkKSAkpC(|jgc|QyPDT(V8)_}A+BsB6kLnjsLBG^kZG8iw1Qe|QLwrsBdU8dQWHql5))Gu0g)?(tL<jS9Jb8>L>3olEr~Fii>fI}bio4zt)}sC{*F4!d((TRvUmZQIx1bnZbkqTCaYpyX?->B2#8?t^x5)QPFMxVU?J3((-d}wE;zMqfehCSdVGD=2awx2D{OXK^Ozme1a<i0I<;;-^)#ki_U}MzDUIE_fH(0<_gQ_{7AT+>hQD_ZSr*KwtnGMkTLn{nRF6x7c1Dc{3_Dw;mzd`lh-R;46oY=_`++e&8bFGr>6jq0h0LLZ1|i{?7+wHf;b3l_J5}G}zHfGRbreHYaq@_L!*n1-(NI($o1Ut0&BL;gyJnhWtLTfw=JMWp$ZPGE;TV1J`qzv(@p8gets^cXeGnx`(n#jx8yxo^WoJ{(6UAL<RRI_hqu!@0cv|tDqcaa%>g1h6_@&p7^J}N>?^_u%I`mtl1lA?_$$bDIWZ~DIJdQL?Vi=7gn&L*AgqvcJN>}NzG3)#F6#%02Yz}mX4>Z-J88$xCxaz=Z1?eGkh^zz0vx1#hk5@3zs?*7om)O#-pz!B3&c)A|yZ;vD>)UdwPVy%Y8n~(IH8X>9DOvNicD#F?H@~tfnDf2H#%D<55FI#ADwaODfSijcn5z%N_F^$JJ+g`pO-LoE=%i>sj=?BEFj<+$ZrvQo^jp;(Az-j@ags3-*$=%u5F;19zl6EDjQ+0%XF<@SCt4>!Zpxgud|@k=&Di6QNhUop)#})TF4=H?S9{nn3=eySCvCu`SGWQCywa;*``TisZ=T3qq|oh*LQxBtvS4_%zz4Elym*|?OQfRm-?w!GS&4~c{x%hrZ%LlBIvP|ld>=z?Gu7UAPeXS*U69U<uBt0fJL&I)PBOAFaTl<4lUKPpm<=kk095#<l`-L(ChjJ=^3n@jWWvYpt&CI_2UQ>h2f(3P7LhG{UdR%!v?rg;Tg+(3wJKBWmA{L`(P>&{avL<fXUpz7Ok3;p+A_t7F?%hRh-cq=mP+7=G-+$<Qu*13)NxaWOnlS?>0l)?S?D3i<yGJ>X9RX|@lp|+yE=CmY+@?N+}>Qg<g0LJ(_<pJNL<0nr7w8yPrU!l>cVliC{E*{%{F3ci0ol0r|x3Fg{mOIp(i4hJRWfV!JNoRg(U!GCrRX?u!Je&h;RWo!JZh%IJQ1$&6Xs!CG$l~68JEncWz3p1Np<`o}5L!adGb7{ju(}Yn$PzhJk9V!cClcNV?CZQJS2|kDXuyHdsbq)l_r^VELvO__*-%?P5US8bZd>>jnV->MRUpA$709Z7sRtSs>tO-M{?$2)~Qz@Z{V^%ke2oLIw6zfG<H*@wZNd`6XbcJYS}9Q@z!Y6V!U2c}p&6TYg2fX6X3t!I4-=|M*z{8cS{ma@*I<bZ3Jp4u%7J`p%4ClGk1HAP%e8b;5HbHlskOH`&v62`)@qh3B6)+OjSW^l6j;tSbl*BW`-|`kkeqMgcANi_w?4p;x?tuxVA`LY44%S#X)@!{m)wkX_J-fraGl3%`+YWTur<74;7Tyf}OH&?wG<vC(bc7Ky0f+1{m9oB_YuP9Vpf?eJo=K5@zx1)djJ;QG;P-Job#&K!rescKPG*3qkD3C8-?rMF5wbm!~g4gJUqPHzpHcP{3}&34LycE5n`4ihK-_(u##fh|mmf0a?y0lQ~%ZBZ%LHpzMrb|IJ6v43(Qqu3U5p^3n9z5BYgFR`xy(Lg#)`30DFfMA8X*~obG&=^6PXRAXohHcc#A3<!lc!D58fdqyRduri+>`D_3HSg_tO2$(P<&bzG`(I<}ip(L3-j}t282VE-ZCM@Z@JX3-AXR`tM9LTf-y4v6{T7s+I(g;07+X@BV9vN%eJed{!k!H?x28;#{(f|rR{cKFba$@}T-s`wlKm-yZ>)7FN$BuEnEwzPZ<#8M>AmXGU1=YOxf&@7Z7r+t{N!6E808(dn{pHPyM|RhIvBGiDj4nk<Qc;lt*QV;F=53vX89+3SMhdp?!U7XFKsn&0>oavic24~6zR!kFV|rlazqZfU(NE=6_MksUn&md;yKA?u|^=-%h#+MYK`DUh#^iNI7QF`SD|ar_S350(HbQW$x#i;*cs}z!P3j04OHRTK@DDbpL&)SDsKd?cfqy}qTMxQEJ3|ytuJ5wzMR=)z1<Hx2vW6RS~|6oqwp%^bCveu+V%~ie+Q(}3v<)fVMz?<cu~@zLoAxRe*KM@&y&D|Pc-UpJUKfNp^G&o8-Dw2XkOc7kw_0}E}FjDvX*jy0X)@mRhP<^y+2Gu(YS>vx+GDqA#7JS1}0TC4#29#b_j|D!MLKMFR0DJC^kSvlV2hCN9>WA#1J|~MlI$Sx>tf;M7aIAso%7KuV~0EPZt<au&G^{wyB4mvtq0h_(>3dq!R09)h8r5^+gZLICt3A%SG>90$D$NVoCy3bWPfNMK#bzc3*tpn=$Gx;J{dzIcd~3vhkT$OaOpi9JrPg1F4{w*H}jYPv(EI;{*KzX*hTd!K7(xf9Ikg3Z!**72IdG?i2N6rvH2nQm)VJ-pjl64wzbF1tP4c-=s+Fzj(b}khRf!u*VEwjH`nL+Ov-6(T{F)IK5ncTCvK8Yn_$^sFU;HRhwPm=*SAsFVZrlolAu2JThnUJNdjNv}Qq30XOiF=G_21R4iiT$4}c#&&{nRG?15xIp!mgjlDx><L3<!TntpCH6wD*KH)?4&{20;AW=kmSyEQM{WdK5F^C}m7DbzF`N9;dh!VJ6uzH|W#(;K)C$7(d7zzxAWD7N&N;yZL{Yp1MWCv<dFvp!3jKf|ZkFP#8k}{oqZfm8w#uL8wsklp(W<DmTyf_(ZK&oUz$lwlV)D*Y3C&@W+@u;6R3!mCtyXp*$3Gb7Mio0ZNEJ{du2f&jA#x;;^gnFITn}jOp^n9vLJfVj)O8hB>uea66R}Ba5Z^{_cgc+?3lqLx^%~Jn_&-ephEYN|n(?NSdiAC##I|RMBmb_Zkb1h}w%pl=Y+f%nU)htHb@C@GTFRefB8Flg6X*+3(YAsc(TS7?F_s_LRnTo#Q7NalnO@prZT;t4&#!Ta<X!LBKpn$GXFx8usjvon>#O9vZG?3nL5fDa2lp}Y5I{E{g`@wdXfe$MlqABrH2@sPKsd17Dx!uEaqQy?OwAHRdv+H1m1a}|vI_l+B3~LyzbBe?4VC?{O%|38l{IrqlV<sV|b0sc5%rqESWxumm3t01ZGQ6U$JYN}^%Ya4qg)EF|%li}FnIx`P@D&lL8Oug`(DD>LDSe{b)8Q4x&aHFlK`|TFMfNfW00ac+Funxx=R{h0CH34U!JW_vGFLExN(=NKkrfw*{_Z)Pqq@>82@}Un^Eq8TG)^PxS+E%5^Oex^C+GH!5}!u^xA_Va15IU*zWLjDfR|08_#P&p`$^Fx$o7Q^ngNV*6RphSEG4`gq;qq%M$V-_E1O@M3>xDg^S*}-sFOSXk`yoU<EZX^po%9UW5@7qb?`E|;h0U&{+(`VB;l$WwT&Y^t1o3lTu&mKWTct2-we)M$>od8PWv(XZqVi0eKF9JGNF)XynwW?eU8HKHx1*=++K32Vb~@aSxCx<o)YoMS}S(K*`|e%ywH!VQkOkb2Fc80GP~}~Qu~{a_=Eq@C{N0@L}64jz}k#O;1PT_$F@TKr@&F=f>^|wsLN=?u9lZfxZW4;ozejc#jKWMAOX>#wM|Wg-d?aSe$pz|@&R(}qGGI|?uyEjmwnb1N<EHfY&*6yA#AttW%c}JAAnQ{0y*9DTc%DOo9CuZCdHH+(fMh=HbD*HiJU<}`{i*UjgHnqaIbjofiwdFSTXSb!n+~ugugj_R}}j;JIvRERbaSgq#~*UM2B8lZ!(RXPH{Tsu$X<}YXwzk=c()jr9w16s!WYIfLB5mwHfESjpH4}!@(yW|3*Jj)KAY7Vi)76SaG?alu)FXm%@eROpJ2E#4`q^!=1Z@RpPW@HLZ6rb2MVcV66c7C1iu+Ks1t737Sb^rey=6V~6m6;!uP9G`hw~$o!G12R7Ba8EF^1&Ie(1B2R&Y3DG~<VWW!$WkGpY<#&d@7nWN918)e4F_er(4CDKX5$U`BMKGwOaA<hePC(IRp|?q}(&!VYcf~`(IH4HWrw^)=Jvs_~_)WC5IODP0;PzU<HOZ)kC8N8=9&fzhw=+Jx*`(?u`uKruwj{8|_}P^~z!U65@6Nd7VScctx4LDO>~Ig$r=jIeK9U!lVmw#OX&0p0<o`*$U8kemfrnq!?&rsH3)5o2g^`yWFL#odm&TrD-~%u$<7_^QBXR^iI{AZ>AdWO-<B42{Zsd9f&KEi&JVyA)V6~y-k7zA55MPjJ)@=cyx5Q-`1Tb*LUalaU3c!9Mw$lgR3V4jN!qKUP+&>iOnUmgmGJHRu$jvus6s2@|cEkbsMAYm|-QzkV#Z7mJQSJm59w2G(Oz=1kN!*;P*R-$1UG6E$o+px<H#>^gS(yW0mTDLzW9-SE#gd%#l^oHyfiufOk#WXXVKispLq!elBc;Rw2v7_kluMPgT-lxB{(wOT<c}<^a*%l1a0ikZK(yLiLh+yyu`kJzg_~2@T_CUMhiyrlC!0xN2q3n5CJs3_YaZqcOxoFWV%_8lPh4lym@)=1v?6v(bkN+6W#1r!igw2O4y1*yT|JSfubd_q7|(bvJ;<yoftV}n&<-;zb~bS{s3+C${X9r4R;qkLn|{>Ff%({zL-F(Am>_I%XE~D(LrKi!XPspxH!5XQBr*7zs#-qx<c{N-l*mlc*tyVKiMvJX4~^C*xy(~dfT#by)IN1!^|Mem5QvxD0i7%<2>f>^;|pN~9e~D^W#_Mj9H2Q5JsAa7+wvK(Dk7LUq1-lh8N%Pwm`EI?_%ZP)Txt0HSR*=8G&vECQ6Dl~<lZnu1P?+>frP;#^}lw34vz0e(XVC%a2=47LREny{s#q+_;e_U<~6}7r1r?Mh%^zR0eyC_p7Ap$HAA=rMH&M-SimSZ<P7NKU5s>n>42}7=K20a%}XF7Z4rjAS$}NdOYfLpd-uo>;9G#1bEef4r1}d0CWIzZXA?hqsi`KyfKyFbu#~Z5fSS`sfBDCmV4Leb<6!FUL<v?2=!(YRRxD?oG^kFV&fc*Jvn=0Jr9PGm&(-9lM0==0!E(tc>gg2V7eM;<)K%kqI9fJn8gN|%nd-FrxLK*D{oha6;X(SSJ|UhA>DENn71EV%D*3g!Ha}fY4s#E2aMLyAAs^eaml&+i{ON%|?l$AuiUO>bt!sUqb(jfCx;(_0WVsRl*V9v$TMoqbBQ3u9+Kl=)tDh!1>K;u|{ng)?ySlJOd@K)-I~{CCpELgXP+v*(t9hAqZ@H3HXmCU7b;C@dYb)<sO)0bzt%75)KZPDLdM}s53pbc;*FP1oj>gax`BcR)lo-3nAzZ~t#_FwP;!RZ>01kegeWmpHebd)Nc<t6u2`AL2IDyOlsgL?6Xk-~{_<o+zHu?8hW6emLk@BW{O4-Smj~#O#qJILqCrq4cn?`J?a|98eA%1#Z@-!Y`+L4Hr%Pq6q%|pUetiI$y^J7$D+cl2eG%9X!N8b=cjA$SyYBPoD@udlXrS@)tLVZFM09mlYV4o`NaOMaaG#yTZ*o8E+<~--PrJ&@z>m=cgk&jC<(k`#sRL(F(G2hVg444Y5Oh@$*KUS{#3Q7l^&;O+On1F4Uhoy80)}Z$zr!sLB35G=b8@-?Pps3SQl-8C4@o&sUNf0nM<z0K2I~xUssN?qWJP^vcn@5tTZ!es!B9hEzk-@NgkTEbo$5>b>0`lL+DM<g182QDjruLv_-)JVYay$B|cG%LYu$p=9rl-gTFt3g?uX}TGG#R_+sA^F^D#n$~+@1+0yr;17o_qh~VJApj^4{5hL7z{8B6<qj|Au25wm(4zm}s^>!4SC~1zhP=#(Sohy;d>I^Wv4JGp(cb9uzha%B;o7jRHxeR@>I2_~akd{CQrjx%4vvpo)OD^i7oEcdp#<IsE)4aP(-<k4-^!NdprT6JoCD7!ONwCQiysx>C;nUE%ye-(ydRpAnST{*p~$80g#QJ-5@Hx|3LJp-a~vab6}6M7z}YFq&ppYV)#tC?duvf+c(}d5Z>As_#tZ`|@3}A4vf@=$(`5$KKkw7K{TAj_tB9N;b<HjW1Fq@=wbV9VW}8fa!$ixUGU!jU-->j0l@f!)B0-A`GI1D@PHhv3vjQ^f8;Fr$4R+Kh17hU0SRTEI2=SjCz$-gD&WTMCf2x+W0<nn>Xa%;u}N@?~dFv(x5@_l`h{<VmseLb&T~`D(Pr;33R+?1H?62KaUYFS0z&H=BOzlvzBqC#HFr0?=w)phDRm&oOv&zzYodDLS!prNWrU;W=gdHuczE*T7jy7Vz+LIxGFRrM4!;V^v-lGW9X8Q;wSW!d72N8&dOBZ;q)5Ej;4Ltto`v|v*S2qUx*!tZXF}p)OIBecmqt?=#>Lb&oGt;^s*F5RtZ+*-?ss0+ZSKjfY+V!5+ri-uK}wBW;87ov*qbmjyR^j!_OM<C}mAC5+YGA#s6~#JiWS1`q+FX9eg>MUSOItVBCBAb4z**B7^JuxzR~O(dLgFicDy2FINBA3~r5N-pLZ{C}gHgYtTVSB=aIx848sQr(dwHtaG)P_hX<D-t%Hpe)WoXtJF3}>lDrY;S5Q@(so65zgdWv1IF)JJ^Xnp%?<@-u9|oYjR^c_?9DNf1M;PjfRt{qG@xtqp8GKqOBv_**>O*Mk%(#ra|U9B$?cQ=LZ&J#{}lRJlG}ZWz1Dak4LoP#l09-W1oZD%;|?7-EH3^25l5kW6W<3mb&%dl_>InD@2NhKW5#dim}nkE+yGLP=>6j<cLby(lsslLFZp^ma-Dp@J{C8&=yv|dp9Rao^EEDdb^`>q#03caVP`k;<wE<&Sv;X&VH5iJe*eO!>aoDtMAz6=yG^Wh04qofV%_U{PfE<iu{c2$RAwNM1aUg$PpqrmC`ck4yijYAQ-LZ&8OrUcq7*04X|g&lmIKKnWi&}G>u-vJGSMF?fY|gxkiTyRaVHZA`Gv6brYEUQTvOq(4cgl^rH1y5tlJnFG90e0QONaQM{)xA@+?FOs#%y+*c>7KD}p~9lzQc$d!ZOixd$xw7@>k}xi>xZ$bvyz+4Gi+*n8#?)NH<KvK_Fakk?EO!}!>7L>=_Pvjr+sS(iM<rzuN_hJoH>fgS3K%1L=dV{F?Ii@hEZLCgf=+?0;=7c;GlDE+$WZW(@%1Zl7n^R}XGBy4gKSDho7F9J_b!=bYVh7RE;u0tE8mXbPZ)MK9&`}eFzkDjqdPPjoNg*1i2l;NrZqY#;Im4F()TD9Mi9@=yq+Si6}Ll!j)m)l9kFtu&BZz~-Sxg%5345cO9?u{%x5sk$x^oRc+ui;odi$;k*xQy*<HNw#x!)}r=W<3FGNc9y8qXz#MQOtUW51oj0YOC1neAl3tjQMjkQV+WaU}6~EM8=Wq9X4GQ!~8fS=|vSq$nsr)d)LvQd7&R<q3L@=WSPz=oMqE`fa+t>qK?yMHvtz@L9xbbacpW|-cZ62lUoGzO@{`%9bD7+kAiXYdMvM6d;me$nj_KVt3Ap=Q02=JG^$5L37ZA%yX~Ujy8=~3G$JF6z6xOW+RuP3xMx5-a1MnLArQV5_G$KU$dFIUNMAn2gY87~Ke4L{d{@7_ChMWV0G#Emb;62>V-2n6ikGRucs50dy-i}c5ctF1kZcwH2zCmJETyKpX-@woVw^Yq>r@^Ve9HZop49aTKS-u4@!~~hXD*5|+^!IfJlTXaX&3bn(2xoJ@7-o+9}{Kd*A2p&s<Fe&$ASeOfTCO>3MZI*1KwZ9yTKJSBOX%-Lq$OHiw58|A;V|2C;Jm?wn2dbR6#?+uSz-G<Qyud4PblTszzT=T4ci>1<kp)0WUHD2hPC>V*dfLO-7_23t>MWtHYq{(acb;U3Zkw$PLQSnRcd?o0e|?W#ICT=p^lrU5a~BM&Lbv!lj78W7!<IkM5PFs?5#oPpfT#_MGu>y(U}AiuJJVa3tg?%K}KS@|vPdIDCZmjy<4^o*_o^Zc6{LO)o^;ur97~Lx&=Aztu$3lBIZO-Of=*B^*TmftV~HqIH1D=}(*LX%5~vo95g4jG*1J3v##Hd5!>lq(ga~rtZ>gLOQI&m{D}MHhM?s)($M@LWlrQQY?`HczYxR0uwLT5=tM?bW`ylt@v9LfLmIKGN0FBEou8^y*cuiOE3cSC3SrNAC~fZGkW<)2(hv5CXt2JWg$Xa3Z?d|BBNrxuwmb}!LixF!W^m;A12kNH4)W|A36VD+8Yp#6XOy{7Oa;C{Z!*jTquMjhIc^YJjwX}XR6r%629Ji9Px_^&KkH0>Wx>D10q3v%M?<$xJmkfZJwL+AMrsiB<8@n=%-?7o@&!GSh#72LGo*V^9|zk;G&K~>=1g0jDwh1D>q~2M8uo(c>BV+1=~>g*SaT;$$%VH$!81_hz@sTn(yXolAJuX@Z=^o<T<o0kDf&nZ!6LL3{Xz&K4xpj$=p+=xtT%=GKox2JlH+JgD7qep2@UTXYlWj9}y~H$QkD>Ttj{sol5>jq*6`v;j)FlaVm-cq1$VD&?Scb<_ulIoHOpD1Y#aP&`GDEUUTHhz^bNtpCp-#F$Y7+91LQl1f2KE(eX;_R67zQe_4761l0-w9Jk?ObMYV(wKa^op|6Z3uKh3@g<flM)w7MQjE0=%0f=a02r_208Ws^aP<7lSZQ}Acc=Ackr>8dL*_SD?<`5Yaq@^vc6t&tKPo9E2TqYH}IVVYur;3`zYmbwe16qD%H(w{C0}3JxNc002d)$uK>W3wG*rd2kO6IbKdmPYeI~9YERa~Q`%HauoZF&ViQnm~S@;+8<aJVTt*7kU23AuB#`L5Vn7!mcO)TWcc;)GzmcR1+;s{Klu3MxH|(2juFztS(8UNqh^Kw1K~2@gR;q4DSTc+&bY<lbt$9#tgnD&N?YPKFv#`l|sM^bKgo?Kl{apy&clfESBG_L!_!HpDC=9ddRI5;WTS=9h^g_S(-XHiZHdTJh%<5KnGMJfpgayfH(m)qnu9JlYwRSW*~UJ1+d>w!@y@7RRSg$)b-@lL_VFKy6ay%M&*T{V+t{=wRz#K24NWc%$6#S)8&dCNQ;?+fF%qlby=svu`Sx-|#*XNE~wLK{eE*LEEHgytjZZ5aJ7CLoQ@|p}K21vZIUCY(3{Z{}^s&RZLp|L5g3bVJpXZ=~om-IqiWZR7iGwz`oF=n%;Z|CKH(-D$c!d9jV7W`jLTc$5`Do&6u+Pq2iAgo~P3#)<AAof_wkNyTmP4Y(5GLNh64%;*-Q)d(=0x6vj*o;2GUrvKl_1R~JClDbJ5fX;0s?dVQlql=#~6T!o(~5N$GZ#CL#2aOoKgt`S^m=5aV3iVbjz+!iA_5?m42ZF#e=bY{cy+d0TUaL1Cmi>D88-VWu+>~>8M;8KP7`%}CllR`yXxVAW#&)|p>id<!>VE~VbL^bnNIXju7L0@ry<j*n~bVdKU0P5-*im``Q`UYV?IdF;%?XZrEYay>63bbk18(^rKz@)ST#!Z&P-cK9J8$W2aDgAz?4)96ikhpdAGq?iTDrt2wu7F4XY5^4*Yi%D1#$9J^I8ble5Lq?*wxd;C9L=F27)+*1bznWsVqvx^mBoQ%|4$tsTLBnti6l4X2Bw=vpOwN&=Ga36s~+FwBwm({5no3ftWh;B(8muq$6u6jHMC!aYPL;$?3jms2ha{-rr>ji_c7UIYEO0tOFO)@y$!opCgt^b_;U{WEf?8fP*B;1UmD-fuEAva-D;fk>>*~U>g4#a?~XB~f5gvQAW8YRaq){A0A}mQ1xy%as6mjA>lN+Cn378;vY79@QH|r3D!9jj%W~6WqrXkS8?l@{hz6!|&z*JpJKNn_U=I}2;~HEQ0fB|=tWe}e7qu?oDKNg(ntj9zgR`%VYZik&7YuqdR$<2H+M+w;UXR`--npjmgxwH$reituK@%~RAN2<Zz&^};wAHl1g8P>e{zfsvzcJEeF2_@k_i*)FNHmq?MsnaxYbqgu#JTZ^t=$X6g<uQhAZobKBV-=2ivvDCIT%vQ`cLnZke38jfG|3vpqg?OeDBTA<L~CH>_=~egbr^Ru8@uMB<tWZ4qt@jU?Fxq&)DtXX1911_)>xmq0wzGtv4KJ+bTX-IJkWcc*B0s!t!Sb1lSbN?r(nLl$MtG*-ar$YgekW6N*@(xi?)WxlxQ)1bG5t=XHV|^DPT9W@&lJIoS=Kg}0FSmQmdr!F9zYU?yz)LIO0R9RM~=bROGf*Ru{2uV9cakIIP-FWe_$6}I4~1V`TZ7!c3c@ts44kU#W6+N(||N9ThspE#Kzk+r1JmtoOAvZ`yIMaY2-`W~o~3m*V#+!$Z5R<M~_czTKf)@;MHeO>|OpvXq?rC3@yD%X+^E3eLZY%Vz{4hM~NDqHSlA-Tw5&-@ib5)qBRNk}8b^;46x7XS+GC0BqNGP%TPgM#qPNjPRpv1Qqm9x+uMVTiA*L^a{N2;#N*;J%8zq=+G9m`A-vHD$(6>9L`TxS-m@+#+^A5vjwz{l0t@5GaAtq8r(q`Ni^V?MayoOD?4TdM>M}!4h>zrzRg2{AIf=|Ah1ezLlt)ABdB#Iu}bFs$A+lQTJ0}Eq$yRJylM%p*0ApM_-Ql5t$Kb_ip!WnBXRQuuE!NtLTVBSBNUThw7UJT0-N#R6zSwJ92@P`9UDA^Uw6#zX=1Kvhgusr?&GHQFJ476+rbnP4D{6eDqbc-OOjUkjzo`^ZyA1LWNi^%C*2+^HL;y9p}kQD(@OEft^aK$<oaHBZYlTAdH$!?SI_FeoE3d*D2*4Mr3rUY{v+MH<L8O(k0@P--8K9>Eaz|ksKz1fxGEeJh8l3;xTLMHTo5B*W2jQQiE+=2l2Kl5HY0K$1)HKaK|>C)qIK-K?l8_pUL`<fdE-=bq%y~Jax02G2E#O0lOu`9;A72L^O(wD@rem)H!hztZr!wdM48etQL|-IAg<{?l1}}zgs3HGwZSF7iCnji~$3;C7|(va1NRtEP?1=DkKs%mQ|(t!wFH!YbX$EP8{GeJu|d6FqlzfIm3*ov}+E^^?=#oOjnPC5cxgj2s=;~+wBPG%2uTjQZJh9D60|^eiW<1=8jn^U(~Uw5`ZOy5b2Myhn8Y*dl1!3m^7!-Unb25H+qu6c16YToyoJ15gb`KvYM~{)z1Y^yi36@J;=P&+%KCl%K;x39{Ngmo<;QBinEj8KB)jwO5A{km*h$>oRexq0Syv1ON3e625pG-?=hfBLF_$?MT;F)b8^(Px>?H%aoE^sVLD$SdZQTpO;kN0GzDkPL-BMFFFyIVUGF)EbLFs+GHo^!lvP(Kl&286{W|{iF$HNtQM&m29C^a0V;0kYP{6mPE3ppmhTz9;Vn0nAD?`p7-c211(_@2Ndq&W<77u-nqVn#ly(|lT^V#qT>Bapm(oQ~5GepkUGh?jQe&`;xf-GBU38gei58cf_Hl&Lj?G0WOdpAVxb+q>cqpFt!{}({IyWSdFduQZzqQ?Hh^NM2u9CK${49Zh7EZ#*l>J1@fFp^6Q14apl8duM!9PCd06{!PtY`@lp3Tw<iWSaH=;}@Eu!J75EUzogXephw)b60}iU5&3iIzO$EhYmILB5QFd-S))V&_7Rc>N5)ym?y8hgcJ?dehqFm!VoK~EqV!Ay5O;eqLOwrQ*yFctaI5+)(jTHn-aG6msmg9Xld+pEt}8P9xy-ld<=%+0Z!G}8-r_~P}&@|it(abkW<V?r!I3w@!7Q9V**Bu_-XC6eu*gbvv42QSlpKb@Hn;&Er9(2Tp}v9(;u{R7l-<VT|Zq3Cs7xHhS!oFdx{+eN0Hd|9IoTcfO&PdhmTT2jNZWxpYpN3Iymwj=#Hk60Ntwr-A%v!T2vOrw}QHI!X?Ndp1BduqpNzG%i&q!KC{pY%ZjN2q19W4;ur#&B1<*di&c%!+Ef5G4S1b8k+kvi<#1sd85T@Q^Qnvuv@_v7wX(w#_?n}}uGa?-Q^tQ@`4PV*3g}v5(pQEq53T_>1K7wUh!YD-KoG=pSm*7DT9HsYwspnf-aXp~+P8jxR}3m_u#prJVpY^@47C>#m{p!MFd+FO5p|Lmm*X16S-^?Bvg;jc5J&idh(=EyjG>`$M!&N$)G3sbSBIig5AwyyC@v*BY8qyujimRgSU<uH-XIzfVeIdUqJ*pj^D~nUlG<?%)@6O#l#!w<G=~j4RYo$*G}$gAbHf{xH8cNHccvE7Rs!<Ik%iiUssB0oLPn4tnE{Uk3x~c{XF?AASANlprn;{Kq;`sEtJ+?xQ-Q<Z#d)Af8Ym2tt>4U7aNtL-{!BPP=?JZYy-{I_4ie3J5_xtd=NILU^}<(m^H`~PO>Q)r^j|WN)H*Tj0DHTMwZ~fzxCEJV>_tz4_ofaeJXSMClj#N=0{qTEU!YV4DoLMUuQ$CQ>3zdxXy7Lk5vU}J-$h^qP<Auv=9)TT8F(J6deK-oz>G~`X__j*NstEg7bJ4f#;YCte}Hn>W%*ZU1B<+fc?(Z@|A|QNrPT$53PP?lc+H4gK$1`bD^^QpYQG8cKhBH0+nt~ZN%2-2D|X;rY)w_e&gQ&ow9V8qrDDr2Vnu>YCQ0;Lfd#9YDcBAF;8D5>V>hMGa-c-Cnb&6P_5%bfteLPeYbeueVn>S*+-r?W6a$&DW(<YIV-r{O*xOZsuc5OUwEc9dI_#3h3Dzuu8L{5|)?2&=ZlEB)Ip?z4!0iIgq~gXb2n9~e)QkQ(CSd3x$K&X2K$-I?WbFvIqY6-C!@VtJJY1Q~y3p=JB|Hhoxo?c_w$ymY*AkxFH!@ap|HaTf?+lGvHaG8x$Y?0ON7GG&j!<uu8kFlcWSE5?I)3RdP_b_+HB^tHQ}0(!y80NCz$wn?kRAS%L3?I5JSp`cJ=Afr2!6VH5x$&V*aQNgdU?SFF*waSVDEDLFTkW?`p8LFq6tAd36$6daX>INyiEx1%7B5<V7YV(9zUS>y7b%6j9F1XeiA%!$<M-)?y%r9st#T*;QaT`!HXs;<Fg*|$g%ZF%=W(c9XZ``2TyrN#-{8;mz3mOWEtT6ZlKjN)OZ5zVKjTAQ3xJM5REZ%1H!WUA`@U%<FeI-LCXPfga9=SB)a)@Yn!n2`4E0gsrR#Wm(>3QdB?7yaPHq>PINKE2o3&|t;q`QnJ$&Qm8T8&uM9KEIRHdQB16&@O?p058Wx3Z^?*ObC_r#8mr{@&Nyp~q*Sa<f*|5O}cb=2NMg{{pt~XCne-`f}0=d%8Y#S96p89DP{<dA^DFn|I1})tA#{eo<Hq$w~@KpCYPETI@O|_E7ZrH+4rAxrS$h_hE!utb%+O&_bBT_m%paTo^DETga#*7s7m?hVcm?V~5mTk8v8~MQbBKfvV75Sck$&Fib$;K}Er07p15c}Y6sdRj+?`#4j9r?h-Ir4>Is>FTB8Y-NMFeaKLqd-;6ZRa8@!xcRN<^Ct~kPl(72`L7^wG71%iO16qg;FfTPYx=qZbZD%7DONKf|)MJE7I_w36})7O*qm|%|q&KRmwx5#e1v-qdg=iG&8)SiO&$qNVki^>8={v!$xLE^KT<Xl=?WsZxahXr;(eltLb&g=~vo^(w8d{t6d2~$m2*|WuIlqO5%Z){KmhiWCbC|sjJ}nP?D9;2%^VKYcZO2JJqP#r4pwo^mxCTgHy8S3Jo^Fn`=gm2-uz9Wb^YQh;h(CK#-Qhk;Y_RSAn3B5ov^-N<&KHX(q}TNH>R_I$o`$FnW;;j##Mk!3aK%TZxYQhX8Z-)HID(1(`HZ2G&$fSgNOK=U^lFh-VxmdLG>GyYu}SXM7wI#ZNOk{#>p!?!kpMeP!>BqowgZNcV~8CD)m42tVBcqzJbjHTk(d8=*3~S4M~LS&51)g_H?@HWPz{z(Cl>_hyy^pT$nkTyZzOFbkl(q@s$vDb}dOCM)=b&`|Qvhsyzy9mTM*yWcchz_Zt1RWtIA%c}B;b{uv1s9uLyXpwBHHiQI^IF~}1Kr}A`!nmNQC2K%36Fh~rH<fH-4KmR^yQ3P4c8Wcn2%L^SrC&8UR&+Hmec1#t7eydAd}^rM1oPOxGk{(;&y=c70ssPHf>py4s-tivr5B?uz5vRbd8@Tuz2hp6Yp~)+!Z2Ve`DfV){xi?5gz_bU#u)B}ix8{a|E;sBQ7InJhGZ3sbG{xcXnhmJlSDd!$JKOR=6fH!Au=@VK?7pdFTrz`9;2EPGCR||xU){pv196PK=E>twPF47W{?3@#`i1JMYI0^545cu-rgwbYz(l$lgsC=ZW;j;40wP{MVPm;T3&MDQSnT6U&)-B<`mG$Ed<5YmobL_l{rbaF8N7k;IYB|fVQH4FlzYlN;q{-D6ww`7#R6>?riMkl5M?ZJ`NkXSn}wszwVMN*|Ap|HjC|&k@Qeog$(d54G+@;r8+!xRqukiM=hn9E;+Lbc;<q?aPA^_;U6j<90&z;`l;RU)N6D{{9V>($1y?_>SqmD)h)0Jfw^Edn6!1=7c&v08ysoSAwjUT+ZZ05uy<$-3GVP0EO_Q*f_151el}82*1|IB>LUy0;e851HO^+tu~Z&mtocri`X&4@UO#n#$>3?moFskAr=UAhOPFbI(GW~;%1CA(39R&=Ud!b+t^164;FCInvYkn@5*w|G)>n4w-e!H<_aJP-9mof0Gt57v5F28XdD@=ebxXNPEbt<n#4hhAD}LF@tbcpfn}kAip|Pb{Ie))+&B{=c?lTdbjl0%P=i8CXA2Re6=#abW7`$$d2gRMjcA5P3R7|w+cEAzi4*>(An~BB-Gl!w<lO503MHx<58nW8#;$0B&x^od1E6wR`^@=)k*EY|lbP6~L1q!^Bx#u>rtq+rASlGKwcyB1$K3Md54Ohx4x{5=#0jTk1I@3>V8gVWnc>I++Ib3FVQ~oTNVnn&O&oq&b{0|Bd`*E>@)HE$h$VOQXMKG9R@o~8#V<4Vr@OK9_9`0Ps70hEG-Ir;jNYt;ug3G?-6fyfFqWX@QfKb&OYp-YoOD^P1bjasOzmXVhz3BfUf9djfir|(&%hWq6tRYHKUL$6(cFho7!yk&ndOClLys9_#uXcWBC2X)$Gy43VDTW|ZEF=06h=rB7Y3mfrw~`7`#(2JU(@gnC^xcc)2b!pE<A`9^K*HAF=7~hntd!T9XD2F-pV$IU2g3&mS>BERPy(*~04Z4C!E5TxcnELc!Cd0a=XEJ1Iape>jfpkZz7r1{nN#hWZ|@2ytahss76S#z0D>AUBc0qn1pM`3ZSy_ayjwMC)~T>ueg;RDF)Gd&LRaFLUi24I=c?=;@j|t|nNr?9lpWQH%DPrvp(NvP4BPOF$_8lA2h}X(<<rvssR{Qsz_dw@L&4LSFFg(lL>U>KpswpDsiwu>auWd-Xte^%>XwG+!s{gv)h8fdB>QNXh`x(#35JyC`BIm>7+^?r!O^C1<Onb;0+RGNQu9wVa2J@Q^g$fFXeoOX2e{MFfh()vxt8qkK!nlE*Y8{$^}nlNbeDCdV~r}H%K}{NY&GE^(V-fdD`|8*RP)Iq!}k?V!cRc(gg8%TL*9*uKSH8NjyyRnAtqO7Gm=OTT%6nnp`y6r6W}@Y<nxhYMs<rzn?B(11fn2hW{X0m%y~393r=8LsXsW3Q8J_Bgg)3_gc)_HnyIA=>HKVWVj+lrYSF+nFo>9<I)}k5vmITiq?X;3Q_gM|U!yB=^?oYW;><=oR%An<8AoakPc{WleB{+eC#d)yKHYmucYVVUdHfq#F9dnzduczEXB(ERr#C=)>h5sPOePriY})>)5xK{{p}2cTVsRoTbif=}1$7Kq$Fx51@__?@4n_uMRK>u|1*?`H33a>t1GjC@mO8aenxz;H>9{z_4bzDp8qB!`0WUSw^APrvD8a&ZLOhQ!T67xTZScik5X<@+Fzf3rZc!!~QU&QG;}QtsVD&Wucp++8_4T{og(xFcU$3O{ZU$Y>RQyi<oTT&>;6?hScPtJG;!LL8$X*Et1w#!<T_-`C!|NbRAsPcpf;VFU){gic+}tl1Dc_JC`46O}s1fEr$3E7@zHIS$)pY18yE0`MGCo_l*vt1)7SeHgm1#rsHt6|_d3_eROnfPDA>@rFl)R3ueT5KXinVg|qxGO|Doh#CVn8d8J2M`8f1tm&pwPiIN-aukG_?G8W>y>v`N~QF*yzRr4l3eeXPf-;bj8B>NGk#gmN|}-#kkyz)p<(cwdF>f+cl}J#S_|dChIiIybG9vc*|rx+r((wmqYh4PF_s0wA_2(w(!;~ybnpXPr+<N=0AU-!AEZX6c!7o&gA%GiT4v{axCZKqnSFhmND}#zZ=PA8=d!Lu$p7O4b?Ocog+PWS=ax$W*<fVcxsIkD@m{h@_L5rG^t)TW_Ue#0$LvC0Nk1!cH{2Ne}u1W697S&YKU@uB@EJ*u)O2cNM8I6;LaP+_+hdStfjmst2u(G>EaqXD7&_b1a*X>wOE}$T(XZLN$N3F5FQfAw_Vwift(2q2WT@0Xo#Sz8{}P=k=B1<Ovcy$^iZ#wzxgRoK11PejI>B=>xD}LJ(Ef_AR?bcXadYoFC6Nu0P|5Ea>ILF@?@Oe>BDJ<yNhudwn>jYZzOGx4{wW};sN0r3?8DI4b7GWW;Y^HVI5L^g`q?sTxND6M`+#!b#E?72(6w`yTpsjUmHS>1gUPGg~Mw$)?J)~9E151cidyJ!Oui5bDwJ~Z`J1fB@@3_!IF|uN1CKx<kbMM?L{Guo);Xtp+K3=PL*ys<^tMF*90!ireDS21+2v!{gG3vEO60ahiy}Jm!V<IOG6%<1Va|ji@s_tXl9avFSfq}IWMFg!FZ8zUQh$OShummHnL?_!b2t-6XcJ*se!DwPbtO$C>&KcjaaCjYmW^j1Aj_OOe8o=xORa`D6x+vwt{Pxes~cBt09=U%06$R0z|`?jcU)bJQSJ%5MT`iU*&g<XoBAZv5&1{`_@t|=i!JQXyOQ$v#8J945`#}H3u!lya|C4iR=TW9^bODhmWop?NY`z09ziQ%;uKx*8wrMc@P9fCuH~uw1Sz=Qm#ju-23%JA-Vc}N}W9&3wjGeO+Nh+QB~s|%88cu{gDufBkPg%TB)2}sD2vT`^ro_MBjMUh<pgZJoAH)ywk`m#L99h)C`K_MQ}C&XccZd#^s`9(!A)Y=Dfkzr!jEVGuN|D6qHRKnsqztG>M$)NRUOYNXD7UGY_n>sp9>12wHz&rcV>7FsVsh`qDEd%oW;2DYvva&5W;m3*dtU;oKr~YUCgUr7i?+^x#xMywTP?_!A0*BF*H%O$m{5x{xnrWwlQ?Ua&vAWU(}GN`vA{hE@4n9ffak_H(!udlkuL>b{xTT$fo$xBv>Lkd#jcisu2NP=wjtu!E=?o4`n|S<Kcr>SH4GNqU_QM$y#yUYavk;cWS)Mpk8$EHn$F7td$g<82Jb(T8slpxrp9=1EgTjU={QDps^+`0rzMmXaxGgM^*%fMw!-iCH-SqY#XCp<>x2ZB}ngv|$yfBew)l>}%j@>XvK8(1<7Y4y)Es{1tr??&a*8sBL;s*8pL-gcO&K@4d59RFHy-20$sS0t~lxXuJRM*fJC+o0!|$HSniazZ;_L{=fS1`k~f!tZN>r61#G_Vqv~JL0<UP-B2h0TN|V?4CB0YKOOcXRJJrbxlC>v(PUrj&WvJ0{716}5A_=WagQwk-!Q;D&d6xp6F#V!zZ|ehj}Z(Wu`5*y6{hoU?^9p$4a0TkFuYM4qlq{4D29HG@D@97;wDf}In0XzD^7~ZPD@<yi&K7SERposqRLiG&@WDxAcn$zangzK^bO!X+$l7Vc9ekEo#xuZx=E{9!vwy`83p*E<6s7(1>Rv=HZJ`?lzmU!;gtF&>$q-C<)C%EXK2a8nNs8zdD2y<$RS4Iaw-OiFN$!kM51-Ebf|IM0ZSfMmmqtp)gZeV>p&6ocfyfQ*jSr<6#{vbx$k`Oi1JJETnl9<t!HI0^&p=Z(_fZa%0ESTTiZvCRi&1{sEmHun-_vYcZ7-5-=!3K6OtMiLlo#h^iAmj0Wb%Dhd@}E2G)9hJ&c0<*ef8fq;)u^VF(E|J9P^yA?lx-&MO0GhOVkogw4>XFV?|Z0GqtTGP1g}L8wfoPOvrXLBA^-OE{cHHELMspmnt%i?{dl^+GEWT*S0P^<pir>^KX;ffereeLm$AL?coq^llZge~1O45nT2%#C~ZA+i|2r;l8)4pWhCAC8lohw*MFRNUUnciKa<INC(q_5yT=(t*OEL5#Amt-v5Du<V<uRn(FC>S3E?43NsVhPz{&8*$ild5i-bhIWZ8Y{F}Q8=@8GdG=JsN+_&tx5OEp-A_l|%1720d{m6uNGp7fJRF3vUvF947QuBDukPFDxnNH%opA)--Z9#(r?Rx&4;VfyK)+zQLH5@ao_!*(L2tc<K0~QJPddq#bTHiaL%~*&k=lVTik<mv&l>!Rq@W|oaLn(Y~<1wI}uerdhIp7@ia=NH6z+*V5{U-%1r;z6C+%m%l=al^>s>_=`1k~-Q<)Hq<J>@ARg~d7uP>xkxws4W)1?e0nm{Y>*Y6Q8{%onIMv#|J;pd>XCq>3ln#pe(8Hx$8Xb2f4AOyainS3mNU>_01z);;l@$PJ2~y#NdDrqb|7=l@f3H&bo7vW)R-s|{GKtxct}vF_ac`WV=XBtswC>G<0w9U<|3Rp3fqOdxXR%XS<K1CCU)!7=&;>H>Z#eR<pNN1l9%ypOFmcyI4(Dd4-&dF>-=LFMde7{Y0~(Tqw`uxz2#%OL7v+$RL})qXx`&MfYPNdVk66-!t_7xlyWq+S9z+$lbO9}!n9=ZuEk$+d?o`POdcN6*n?Aku30jU|m1t9%HnUxRmmCNJ$Nhc9Okh>fJPw0}o$0g@a}?7HW6qR2$4j;Mm8J3f;$6c7XluhO4hX;;}VFOPqLhS2^Wa&7FG^|bi(JiuZAcJ~V-zwnZoD5>l6$nW&>$uGq7^Jg%GhI1$OuQ6_Ah=cy@kkNaC*;mw7TLZ1G35^Po5}q{NuvxX4Nk7z1Y8$!m>J8@&o)pH|b9KT?6lJrr-KfIEH*lT9ykwUJTQx1)3N5r^kCJ*khw6UIX&}}s!!zWHHVlPIVB|is#hYRZjTcu@WL5Xq-8=`T&=v6rK^Tc%E1?G;enkg}0U8IL+dO^AHP(Q9jc$pgZ%V2yz0v9a=}<y5Wh0AeRA-PeR0t)nf)c5_%cgY0iw+_=#$bnw561##c>0h<P8^_aMmfdm4*@FN9G)L$6{*-5P?Syg>VP~FxN@m1js$o-oPU6$DmN&M0s^|^-j#$tXmX`qB&&BE%#(Kk%^1e!8^p%~Ip9ixwF#P`Gmg+FNSfpBd=$Dmxa3AUTJK>TIUVr<<{(`iT<QY6e2N+c;8#`95De6YDnoIB!zXv6GzYTS<>KbQ#-!0PV?EJIp<4puhX7DjWi_w@fQ^@LV%=e2vz9}0(a-3cfr=2%)7kJsr;ESEl}XIsH9%EnNBYv1oO=;*Ah2kN;Xln8H`ko~5ZtBU^1<(nJSPRXomu`)xj7vI=&&)q)4k<kzvRNXR=3bF@b)^p;<O4P_#hi*aus1on5XX?t#3DL{;8i@*hH%ZC;a4r%%$4$z`htfakXiH=ilh_umc7ki9$aRezM~@FMvJToe;}8meYX1cKlcfVYFC1BC(;n`&3Zn`N|QU@)i8gtyp;(5pCd@RjEgdfafl{K0PqHMP&z%6W}zu8?TUG`>9|QbHC{~3{7^|vgQgCn1I5=kl(7DUt_M@8r2THLfxpXkmi+>uY776GO5^nr{efKwkVrtQh{JWq=QZ0mrM+C*w!3rpnvsjQK%qZ&ezO$C?0f#0Gk)tO|eB0>@k6%zs4b|&?-<tvZ@2vDKc1U9czY5W{T;__dk$)b!n%@$-oU)rd6JK4W2N`i%wN+!MDEoaeb0=>rxY2xTYA{42TC0(X@4B0SG%L)0Vc<eX>VW=rsnxBdapJlm+7_MHjO^ma<0cuQ3vW$O%0FZpH@=VVM?d)M_h3;mP>2UCl0)2eM*O2XcJT7`p%F_8I%See+JN5HF)sMnf&r{Y(*)o-C9<Q_<q=B&7(|<W;M10lFO5?^?#QOQVU{Nvj3NpQ?r8xHx^6X5(WI+Qt*Q_0_I`W|f5*+@&nlVtMN(AF#J2RDd8rtNh)q1X;ezkeUX}rjd(>(my=x#Gs`n6tDgkEO7$|ya7}bsqtw&-E_q~eq+VZ%ItT8p9y9axYT0GStG5LsuV>ObsAmw+?Qxy3y)-#>3FfN4GCPj-x7l)wM~SO^ew#B-Ri1lV~Bvm5-bH|`FUV&zJaQ|T(&x&3?vyoV$=y&VT4E*GMrR&5-^4di0I&`hz!^3fu|Ojc$T2QtiMIUjE}{m1qQ)b#D<+=9LIXhA=;a>EiTPAZG8798a&UH4?zjF0NWRVBsntPNbYd3*MRaSU3WdFJ`seo861@cX~Gz%c2AR%MevM3JMbLyHvaL2+k1<9t%yRT2?$*&cA!MPp_)b9f>R3F;Te|n_{<X<Y_sJ51G;2>vLKr?ju@{Ky`3&p5Pcu3RBIO~R9wBCY+Jicc|G_yt?T!88=pRZD>Ep>Y>{2kx9#O^e;Z)oj)@groHoI*-w;K_D~XOhQ$sb)Yxg<Z9|v*OYaN`JX+!n7=H_l5_R6;akhT@gEa>!r5ub^lwmh@>4#NwCBV$<&Y6>PJuDk{7g$u5a$bL40j1TSY+nwiTkeURtr31@QIpN>V6SG0LrIcU)T3F=ZZ><(W?RP#!*pc>?d>h+fnh$L7Z}Hb<S-zLlCH%-V2HUF@5Y_VYk_HLFJOu{Im$^~P^mC?SRg)-TNQ`~9*BEPugYt&0thO{vt9OtqKl&&ZpGa{c0Ciqcc8tD+z~^CG`VXc1d*whMh=}5djm^{S`w(EYFGXpDA6QQ<hfMh!&tQiXlW=SL!{97zm;g3;qAOr;Ixq~wFaW*dA{q>M9q~Mn_Pu#KNMMyI>r%>;Qc5X_l(~sX>uAX^2af=n0GI#}2n5mgUEEDypNk)(_P=9xzE5LZ*0vz647E0-?O$^!ZLj;&_kGd-+;;i8z9qv$t1~E37d72kqpMq0_l+^X^WsK#`rgl7`S*1evx!!?w)a?J$M??DJWz!T{P)#yk^GOGFVcY~YQm<?M9e`PNzojW#gV}QO#%~hAspx<ViQj;&VZBt_4|2SbP<!|NFu6Aii%evA-afg5$PZ#&LMJ$oWpwfIDVGIwl5V#sW+M11jR-{V=W|qgONrz|7XYB4i=-|c{fp=cQ$vMa+=4I7QQ=8CtgGnAOS`eTkzs8nEvQ3&f=GR-oLi%ejl*=wK%|BA>OpxX6Jdq$WB?CNiuC_oCY;emQgm3YK3<z-nP=L3--gto^FB$N{o#yj1W2q3gttCUf=t4Jw$0Xv!0cqsLW{Agr;g%QBj7<txy_PX;K+SDl}DgD;Q=fx}}VQEH%Z=?H{V?1PgIeMgv{JLu;w(dT_FeqKfj>jM)e?q0{yvhIBAWo-Mq95Q~%Ln2;gHpx<XbjO{lxGn(m+GM5LT#rLIdELWvT%>yA(=dP})H)v&kl^qig{IB2?=~_L3w8(J+{oJ+oHe0tdvKK@GC*X(q_5Am-E)M;>&mP;`E)NO|3#I_`-dQY`))hCPY&JRQT3w`ari=kh!I&VoklX0})b;CU=yn}CZ0K9sU5AqN+Tl@$6eWkv_dnuzzOV!f`YEe3uyG4~>K>F0<+%>Pm_SuJ3iv3;DN}SsHo*C10O>TdU@nB{V?8zph*0&#3Icukxs!&#tm8_Xw@GWmU=So0k_^QHkwi>VB!`Lo0on&em?<${`~>@9t~#8x8_wFqU_7M&j(Oq7KJN^CHJF<_rm21_)Hc_-{7CAxE3x$Ew5O|zWDG=06<SP9mu(dqbSWAM2K{#%FuAYvSp)vtxk2%lakd!uM42LVqd78X1CG2Jr9lF@W=KTFiWn_tKTwm6&OQK%w`rSd*UU<D18jqk<qhV&0Wm*m+!L{vyKq(ECYn9kFKep$%nmF_Y<%z-B=1BslmH1@*3k#&cvwz0U!fEA<#-oV&J%a1v2VWIv4_MpF$brNl#DGC`s*FGz_dqvis{RzO@;9W1^BRb>wWe3c}48?zf2OhsSmtx6~+JT)B)Z~E!9w@_QE!42_QE3orT2oh6RO>SopMU;hG~B3he{8g%UH=7aPPJ%w-zn%PF2(1<#wTp~8Nls9@R%^prkx8{@?yq{~dEJiB?dRYRwkl`!?4%C?LV|8sV4GWXAj3;DBl{y(hZxv!lo6K$fA&mi~b?*G-Uh#dlblZF{IEDZFj+^CuVy~hID^*~g>c^0B3Ic0D^o>+<t)z4)Px9BNcA>z}?kYFP*{QiuWzM>Dm8kTy#|0iiyfG9fm1vtd17IhfU@JAA_ey6p7Ry*yM&@CiYIyquSbid~{%{k$5vZk_q>8Db*hAL8lJGEX4cEhXVTz<^T%*JXYqoVBX*b2rQ+|#Bq@BdZp<nMIQp*#MP{r%Gb8uWcTT+D_MV0fOd4i5L|SOF?Z#47%`@H<~}k<GSdI+{;iEBy-pWS4o7pW57>upmb>ORNhxY!o8&hkd#8u_)izO7KKr({2NK)&_#e#O?EzGQ0GR-rgP~z4BcSsls-DfST)1VTR60Q(YH-WEKcokj6%A<GUZygbzFoM$_Lnz+1D&I*+@4u3&{GtBLPZUlIe%X<OwgB*$-tgZa6VQ<|ez9eNlRN>WSUze9-laU1Ie>j?tK$6eRjE`1&29O(T>wCOn?TE(uz8_-tjji9IeTN6u*uu)gg_)c&R-ok&NRqhH0@NCcnuG*T|JNBTgEOEHJEwx#Ph~1V--|Z3Ri2TF@b-MFeE+=g(6fYFBH7;KX?vU?mDVY8MdsiR7Ibtvkt3gCq;INc-$7&a1_(oj{+s0H3yIq$6FL*cXEnu@Ywly-_t0oG~Zh`Ts-M-O=k-0n+jRr_|ZAhRd;(ceC|C;&{98?Ds?s3;`?b3}L%F!sn%FNjrim2_lZ2<d8#`b9?KXVgUx?*0mqPvcLkPl^^0l3fK`UPF$<tJ3W8o3DJ8g%5Rxzhrq03ioQhWeb5vxV6u(xs`IJ#7R8RYPBT-0QKP3F>9~WTzP`R-+H}s~}{-nm_H!i&Lqiop$p&KLvJIpr6iacpzzro6zkpQsM2osAQmhti|F^rW9kvb@ZlyPab1rkh-!7$dfQo^h7L*0T|?R338d&rWKPyeJy<-OuDR_M_mkRkPd=-$Zv=d9IWc$^IK(a@T@d{xu^^yQ)=rQ9XM17ATDnEe}^nV<bECxQy3V^0pYtugVf9>XA>wYOe>9NmL7i8T#3qLS{NF?DC5_7Ry>7j$c$%Aak{R_3Bwt2hQrDvCEXH(DT0T}?I*1H<@j-SyJk=4$1MtlZOkxyiW%rli{I;8ZHWrWHkogX9iK_{8R9KpDYnj2V5<*1eM*TwfNBS<<VGx@a&%h)$nqY^WNH370=2t2XwZ@nnff`RDViYchZFxoyhA<L?A_Mci$@NwIk<PW@RSuxzGp3O0-28!{AM;ym#u^4y9~?xI!D5nUX*%6$e-n+ijsOsvYcjgIgXn=s@2-2Jd4~0gpM$E<><ai%x0;|g_6vsgT3Qcf=T@5>{Ei*L<+7<1V0jMV~Bw@aC|}uc$`oIB6rYRy#`C2u;*?nwo}|IE&I<d7sJ#R7Hiuw>72RjNgE<mj%On97k>fIlg|!)myJDmpwUzeu%)m`t_>s*%Gq@r7X5~c+>$;wG~(-R2=HN=P>K!gMg=;;$p=k#Le%Kreyu1@{=`<Re?8dQ?j8}o1~9L-EY5#CL9gHXZ!jB8zsY+GMOc{IEN+^I==-Xxz=X5k#22cYX3e*~;C8?pMAWX2f^!fdB%*{ECO5Ub*bt87`~YcENjI)V?dn%)bQoGwh*1twQtROnun@=vyaM!0!BMj}@1zX{O-J8Vjw+BZERH4%4A{bZ^x727J*W9?kZnW>58q(AY*rjI+t*`EC0-!BVE19RnbrhflH<fSG(^Pj|5)Tlo@pkDodqsN;YpA+P7~y;T$)eL)_-z!9V%rIrKKeMVs9Vbh6Wh9O}uqAH#0jenR+{#GqU>kRSqx}?*;#9@(MB=JxSp=ajxyLAVti$`VtlbNV-HkHMRwh4lSbL7dT$SUhY}paY|meGNGBnnqx+49D!t#QUs-bR1rxv#=u6d4Dh-3R0HsWTSaX_F(Zt*RK*ZssIY?zp1Nhe^paF`Rh|YLp$AhzmE{_0bz}ulxNp*l&M1PU;^5olAV-2MX~Z}&HRGX93~$i=Yt&1HWVTZc3LE`~HxQg!0jX##ZtZ20(ck|d&aTL+MTL!#QzNj`3DbV^SaefJsnOEVMx>Jpl-B)ykBKma0>rR=t26gGE<+XEZZ|ktV{<z#F$ed6Pv~qWHeupnM1Zu|sdSi;^y0|H0bq-fVUPcVLDu%tSvs2S{$~fD)`2h#rLA5rQnZU&=yA2$$zP+P<wAI=wSakxyL84g>v-WHkzShHpb#+Vs3>t=`uWSW0paZEn}1B)ENco{z4U3>x&&9KdO01N)|}Jmp;{*|Q468Vtz2KerQGU{ILwywPhDbjIkO@K_~D3L7C6Gor5Hfmi6b!?X^|<mbiHLb5Y`;%8YU*=*3=;-zi^$EgJI^yG~_2DxxF-GVVjG9{W(>_g{^T_lz9l_f^xLUYC0hiM`R^-nU@`FwS!vfypa`2{hmEYVGr>XJ;-J6;b5~vlZZ;B2Zb$x!ZcGK$)oWV6zv^4_U+Fb`>NL<RdkwUo-s~-8y~)qnT_kP2CZ3E)x<m@{zToE%MhC0)zEbt_5Ib+tXZRZiMEM6_qu#PEvNe$|COew4kN4%vlY;;%k3fqvd`^bRdh)OVNn4vU+=KN<jAa|T?+lCcxyVptj6vH_W7eMN%G1VFnuWU6F;GW`%$(LoLXTSw~|&Wxn)KdG@2X9x=^UKZZ36u6Y_~;*6?7`Skl{Ab8`^U5_{t~OITLt8s~NEJ9_U})eI>#lnoHqDP<V{Xl!A&>7JT#XjW~>KXaoiTM#~qZ6~nU18n^ApChqLYU;w2LOl#bVR*=}=%PRdi;@M(d-n)nR`tVQ7{pBm%?7{@=qT|iJsOzoYoS1)h7mMZXxT#IN!tqJ(izWjRI?Esc3|P@0CWtZUiv();Xvp@ANvgU33QNOUZyrC>6h9W=V>th%S+0SS48rgC*!aO+ky&!)3r@SsF(>a9wxr-0^lfa1X8Q<6loL36Cq@>`DdVXkqh4=6bd5kEo$3;7IX3-wPdN2xKrlpFzIsH9zetsj{Ne%Vb7*W%K!lziY-F5T&ap31tKP51V!lBqj5`g_bjtVFwElYY+ONAki%&|1h<6*a|4sGr(hDw!oCj#MhhW;41RhYEAGX|H<^nXK(;<kEo&&S)zlx1PkGpbrry#|KQLsp?_ED^j4<mL7-$=X&YUaShT0)i7YJBlIo6>TU6_v@gFM;7axEL)%!JiOM78_Ag}Y{zfcUFB74e2KBglRk_Ls3g9~vt0^{M+Vqz#B%R4{-z+Xg|(TJ{s}zBrMnZH#Tvhq^yL!PGz`igvqg-%URkOo+1YjD6(zLMP{!8qz0y*W}d&;0)=|%sfFwRZ&Np&ZJ8xgZ9@RB;Or}_b@I*zlms~^w)!U)>E0Ib}4Q98WmQu5>q&(tsW*Rs@|K`vJ@;U=hh-Yqm?L6&lm!9;gEOY-RzG6Qn)HLjaXaTyQN2Ov}tDt4=I&b!55tdnHc|{hz$!}%G*+qeVxWf(Xor2sEP*~1Yqz3H{ur-#{3UP;9dYHBVAkJALMk=SK2X%&;pWj(DuCs5!5#J8u=ZqX%lCcCHCkdDQTM?&?qp}J)3V=K+^tYbLH#twN^-{A2{T;msQuZ_%DS;=Ge&xklUny4UMD?g+~l)t<UcQ${TVrk@o2lpuhzBE&`J6uRLAsV}@&SK>Y86?mB>rq!ApNJFmv`9Pi9}3j-qU$1uFCFjqcNoi+o|bKsv8<tkH8mZzhmG^<(Q0-r?8j6fNWXKcMXoUylgObgkC@m?DHMb*lkC~rOG2-lagx6l*6;HjWzNC=Ik6sz-$5?zk#76`?#h^j*!g$w#0Z;Y!`*-=>doCwod5XRdk)tz94f6nRgB;+pnd<L~uI;G`9W^b;c;^?WC1Caa*hHi}2h|R6ri%>!nwT+7b1O?ZOlbW;9+#ZDo{WJK>;F&gnlT~10=l_omD~798Z28c-<mK~xrS5A-9DF#rtb2i%4yD|$ob9OG^hbqyQji2LMu*kxcc`0ZwZyj*phUJ|9<*CFv=`aM179m{)~$a(<o{3dvg!!z-;$HP_T{7Anh16VA<Pa^qCv|$1A$Od4KI#{Jj6EFAOTHOl>l&A@5?t0j5i*t_qSUi$nJpaIp{nM?W?42lomt;N=p)~N!@G@8h!EeY2y=}N*#J(&TR>mmK3!Md3@&@>yXiCNRGPaj6>BxOxY{jKwoP>4W8R(z(_`YY&(GQs`0-9DGwNJQ^#jg3puvA?rp(p9k}Ea!@GTE%~xysHLCueLU?WwEX|YGx|UJb5pAojprcGWbzgI;+aZ<Q+R65wi>fx1@NcOfXo?B^(3~LQY)edWF(rsD{_`iBkmML9+ZIU6eNtw^kyP$Kn`g*#0k6UPIBko-RY@}2qNmwgq5{EfBbm`2K7EmRbZ*offk+1dn0&tOyOe}lOl;(^+-~U>6IOVt5TICu5mAL<-gmUwSq??3c~HX)NsH*^fHga2#zF!KC3oz_uqBe4Rb$Ju>r&^&uVT6|43%X+jEJO|3eHJ+9dZCmUxBAR+*0jIe0fiU&BRGnIsq=JZ{surpvxh5kLfg8gP|HDXG=p^jg|VR;%(Re=a+)Jgrl%)aSI?s&aB$>he@#Nvi!>4Qdh}$5G=kd?%s@Rl(NzN61W?Y-sTu&<3QbFNP)1{=j>|+S*E8+zlF0JF=I|mzXrQBFk-$CZD5gz1%~@o7yqPvLez~Hj*G=6^0iVXuwQn#3Ug0G?gVuqU(m2PRO0iH1tYQWNv#NGz31)7#i2{a?_$uy!PgbiE)A_CM%QV|;Ugm;>Q|#hzfJ+u*13$kloi<8CEmX~5bhjsJrVwiUV;P+9k@F>j%%`f$wp*K7HU~BHByiQK~tiAI;OBvt5|l=!OuCANx7J#K~a$Bv!l=o3yB#FK=?{DEVd{CfB}0~W;}{X{OjM0CIFQ8o@^<!paR<Tz$iK(i#Qzsn38glz!(6)CPah(-E6QQg41BJJ}&xadjU(FUQyk9_qzH8GRc%uN|9R1?B^9I5(Iz&z<mOB0)YaOuW}Y)M(qgyHkJ|P`kxYUM6qlh^9QLfZ+dHXJPl?KrDJ|o$+ZSe?aa`dZq`d<^LjRZBw0xn5Y_l1s<Gz}?T=l=%5q*<)g}~5@7c$<j&5&p_EatFOo>N^45~dclsT3j8JSa)+NWlVbfn5;9m1NLPnnCboxTATMSH-3NOH7MCwtCRd+^QeM_kiezQz;<?i2ueq_Z6zi~Oc*Y}vbBkJp$zJUo*_UAr$T;5M_z98}<RAWp)f30W(oaq`kGQvm-a=(mCs^lp=G`oTTcxlC6<7<(txUsi_Eo|b>y;W{f&F1jRrx`Tn0HL4)3KsIz<;6ycas0-+E(Nu8WW@FQsbuw?b`Dgahoq4f?Lv5D&*zzw!Mhv_B=E99*A)x|!wF*XQ<(aB(5zVZCJf$!~E-nj0T`ocz)NpAqE)E127Y8E*F)nxkdA9nCXPU%O`YvT%rd#Uh-qOi)bKACTK=W~fX<#*=7>!#yiotJAGoM40_e{I|WsuuF&>mp^O6lgF7cW0-rmsT-wclI=)qKlFbyYA9rg>0mDQ#W89C)MDV}{4Tj11R|41Ps-80y=>_^{BrcNr@$y9kMH4Iek1oXzc;s3IiXOO?ynC`ZV%y_K5co=LSXiv?D7;ITm10a@mO9Z`1omMu0riMyhKlXjUnPCB^(Cps#Q8(!$^latsgB-t!5ELgQ&vzm$h8ET-BDi)AGQy*)q>!aEr$k|)pP5;!8I_ce29GZrCut0D)c$*ia70e1+SXfv!G!$;ChZE7N3x3Zhd9@c*<5%f9vkLxOVIO`<V@z%B6(q`)6<cm4@Ba@sW@_UMF12K<R#~+&NgtQTZML?^Q7D=zMGt!U&B*E_>MS&f&BpLPcZ^$Z<A=-t;qmknMf@zc89kbOBz@}InT(;1u<~vC`;dE98Go+r6FKBG)qFUknNyR(YoKwBqjzU7<(EFj{H!-ax%`&7w@sH{^Rp7}Wo_>DQI;UpwZ02OntaUrksM#2cklSGz2<LaPj0y`pXX&*5DrkLQ`Ys-2b;bkL@JH4SNuxb_K+c&aqH*WT&s@Rufu?b@J8gl-tOj6!=~Mn<5$+rcIwzROr1Czo~XQ-Y^?!Prey{gAO}a>rZYhg+HP*=aqA@Cr#+WCmg>;?&n-1wozjijMc<lkcQZ=Hei;Em6d@5pHPc3$20~>f>;#oS3Uxr?L|ErI5KLl%0umY167Wb+gnK4!s#CgtkkeF_a(b62E<NnI$xTXsASr@J`;wHbnd!ut)YXmjBS`mgx{^Z5>-;=phMV-tkmMo<xy*Zyz4->m$tTyPoh?YRI<s_4A!YjUkP_@x<!6>|{CONhR<_7&t!s}A7oW{mvh;Y&HR3${P81;`65$aO5z3+K4kzLfhaIY+Y8)ApNyY{Ta$uYZhXRZTj`IOY)Td{psRM!floKK!n&cJnxIm7E91aJB%BpB8D}oOl3)84|p+G??buhr;;dwcY9EuGRcOsNfptGWLr;%4RFgG|%%3wgU;Sdbo2s(%kNF=d$o!Z{j=F&@TX51R|?A`pPO6Sbwe(scUS$FlHtwRDBX9QjPi~gJCj$b1lq`TCnXj~byjx@_em!4rK6VUDY9q7=|P)Tggy$k0%7HLrSrZwF40Uw=9DUESg;><p`b+dKTFKaT>p=$j_b^a_`m+O_6J%)-Ov;EG;i7Rn1ATVJ8X{sGF3CzAOR<=A_L9b-;;o2Zk#x3zIuMRn8)^Ns->*i;Frgj;`h247wbY%`fJt~Vd+k`}vH_F$0BvBN?E}o#fOlgDk)t$Ok)%FNu%s10dNhZVgk%i$t-CAu7s-u}YP?^MS@}d+r^3v%Y5k{b0b{n|C>d9D{ey9mDtMY#9e1u>u&wm*TFjSMt#Uk05D0R{2e~8q__IYqbGR<yl6qwn}vzcwvC^96voQ4qC)=AZ6e`fF7rDJK=8RyKxfX5-oBiDYKTBm!xyVGiFb948T5HlzLsy-A7<k0W*t=Ca>f})ll$=x))X@7Yk_qe*ZrL4r=y3aqTIrL9?=-1t8W6CMD;=Xq_Kor-HgWkvDVxuCH3l}b2P#QQOONCM)K|+Our3oP)bWauhJ|-kh(^Oa$5+Yb3q2quA9CQYf0SmM&7DrhgE*8~*G;pw(EEZ_tp|QoWsENgb#Zey&7=QtqP(YvUTHR$+_DyF(l8|^T+CE&EBoavhpPW<k<LS>+89%<B4h4r)&wTjYn+hu%2g@}ToDj(*l1ONMQtkrLrITxG=dX7-r$d$PCO_`?(I{7XO!+T+waO&=v1Wp5tFor@tWtTF>uM80xSd1rT^dD~UNu#spl0SwX^OMgD&edrsAIh0NO*8$97mZ=YMU<AC3eqeSKo*6TcY^muDa7lkWUcw{mRP!^geA;w~ZO;$^3?=K_Wbeh}~*&d-okivy&(;(IP|jQuPbMVNtb#W05gUPuXt3>3YArDUdSO?xzt83TP%1$ALg8bP%9bgNNgwa;V@16G$8g7tMnP5J)DdzzN`kgM!L96{W!AvEiXAj-xyr28d7@2SOrp;dor&#ze8oM@B=_A%G$x0%~oYi2@KHKmdyg3F&|Ul&$hJJ@lRHFOnom#Ls(vw6QK!b$%rGPaT|sV1qDwY`j!eU6Y;fd(9<(9HdS;o3?ZP?R96#_F>j^#w(rD-n)@L>NvA8I#XFyqUb)C_A_Q?DQd5?=~P$9uGz`0sZ-S2c022~Tp2a4hQBw}G_rBRBzPi9Wj45b*<wHp4*R$;0RROsY^r{wn=&d(He@z9790o4=Dlzkcem#6HWuJtok%8#kAnQ(V@}G+)zfX-qI!4bWDS#KGxlfB@IC8qZT^>I;aTFy*<z+}aFC6nH@sRiWR{Bt4TuOSSVou>5Y3%3NiOP^BxxV%S#7DxFvFd?$t7)2hNmXM8UfSvx162X?Ap49nSMjAKe@(@E-NMF)2JR_Ro0Ge>T<2#fx&Q=MiUja3|l_b9BxT!5>|hGq$feqMm|LwK~Ky_uU4^iwFFkvO{-{B*J?B~fu<$kAaR+P*f?2%tpYOvCsl*NsHV(LD#h&r5;>QF_=zS~#aZfdqNgD%yJu&2=B<yD)AMnw?%lJy)}G68uEZz{s~sf7G`Ja;oX7YBo3S>IMJA@XU|2Lv$P+=)I`&qipb{%{&YQXes^&j?&biif>F({6Y2)>rGuK^^-*4vJQoUVCIw`1Q@6MXN$8t3vP{`nzMw-;tA}ZGfL!aW5>0LJEWL~bgx?FLtwsXf;BDF;4ls5O!tExWst~yoyu6oOV=>(l9sPvVre8v&<0uxaH6cCS1<l%roAQA;7)A#|zp~(?S(PXqxB^DS0Sq5bwq<{kkKmsB&Qji7$$;WWX@&xsYBfBtS@QMC^pk$12d-(eG0&!7DJP&CgF5pfl^b3#P6;+IKQDESRR&iSqD*u~<Zt$-yyt8EF5=$Az+j#q5&lf+wA0^2Rbox_^;Y9{ifj9|R8Z0k@kgP!>@@aG_xFTPO^Us|<RBVO1%+5FJ0<8^AvChcGM);6KCzb6n46lEcf?GJ6RjjKjlw91}5{zf$cHBb&u^SsUHq0nSrE>A~2ts=S?1<LESpF_0I-qFVf-z;^Y_&>q?$#yBy>7Cz2Z@k>?r#AGIx*$fw;!eDF)`}X8qm`V@WC3#!#k%8LicfJu}=VWee!pG{N8AswE;Im?9gg>+60U5%Hw)=GmFN-1Xnvof6&L=cpXlo+)!5bTT|lRIm4(#s&qzE2;7O4n89JXoVEVF_&}y%Ff1|LnA173P_s^(--<e`w$g)MqQ!&d5MEHrqPX8uTVexC;K4*SNh(;(_EH;#9r(i_cgi7Tq35O066oE`l(&Plp-}(qCTtT6j<PFxB+Y%mY<};z{+w}DYNA3-ZL0b6N<s%;79OmddjFqse?Ngd0V)oRQ?6Y9{8;g&>GDjnI6nbT2P^oP_SesQUnOz#UB<0+|Bud2WJDi`8d@z;FV({8@xdr~FVIWfipDFcl(z}?a18+~w&6zRj;tcB+@N!;`7>2LGXqnSP#}9}w((oyp-vESwlcM@7#tDkqqi_4!SBs{m&AjzWEZWQp`#S=8rGkiD1}uB)WckGxol;BFTfEXSYQS(Xth#*^c<3kQ}}K8PjqVZx9DXj67_EL$}5^Rk-&U$vRqk67bNnSfEp!RfHTEO2<}Rb6Y}4C3bT>&*<DpJD|S^Ny8N=T_catX%MjnZ1m|$NN-SjJZ(|7TYe~+-JdI?9CA@Atnec|S+s%9WYXLy?-rvMBd<}Q@ZFkCSHpx{lVMSnI*w<Q^Po=}1gc3%U@$8Npwf;5vaNVjy8I@qIUz8jjYh-F0AcTge1&}L200e!gb1U<TA*_vRkkQl8FVG+({ewmNb3=4FWm@z?ijR-8a*90RJz18(h?=Up{V;m(1ouF1IPa*C@FimX!5&F<O0LI}FH5_fx5<67jnxOb7`c?-HodfnEj0pxvHu+8*OIIL{?%6MYV*!V9UH834i0-?>}LT#byZkE#;!unfpta44Dj7rplh+0u%=>Mms2RVQT5oqWHzs-9BwKQCjwk<5*D8>KBICkm&~Fj6>@BXJs}ion?OE?2$}nsd=9UI+z|s#WEYbVh&1(~Tx+P(RtXS-2mu)>&Lk<3$Qq|D(=VC7<$h7gsAzHjJ8+qdr{DWLACl6<(JoPTT?abQ$Q64$&_@nnUZRNBi3Fn|gzFw2n`6c1yus;=$U)c`756j4%Kjv+d>oPa{53a@j}|kgJ9Y1_3=s6=FgSF5`_*7pJuD<>$?2sj=%~7MYv#+BNHZS6&R_GU;xpIRq2jX67v5AYPl=i7ZaQ(#_cuqscfBw^8cZ3Y31`;LjyU=%dBovX`V#yNg2WC=9x@ke*CNW`rKzjMWb$r`VP~}YVRbtb+?2R5XCZ`{eD(mjFgCxBwH`_dKC_;4FQ!LjR2w@zSTg9|j5i0LIs`2$Oy~D-NuczpjW;LWx_$eVfMnQFqejgM(+@WhG{|?mJ3H`GF6@#NnrpvULLpJ;<La|*zDt`}r0f2l)c8O$H$u)<43qT)zU#n@A!+&76Cp&RPysXN)p{I>0P+=d`s#eHqg}@jGs&)k;uUDB>An;XQ}$0d*qe2B&%i1k^ud8=dzXY;Y%4C|@yuGNZF=odU&W5xlQayGOp%OOo(dlF3W6@uSr!DEKTzlJZW#3C&1P&E85A$iDq)fZZJ1^1$xKuXBX}c&;GmUBgf7T1gFv~K|2)XBM}7=~+pGpti$X8h7zDR6P$o?p1lsAaJtP^T%~d+eVCB!!vZP}PjgNb)*py&3(U)STult+za%LhI3duIEBiSfL@1UT$Z+kXcIQz!;RddbfkCR=a997pS(Z40H>{xIeK|sAfP%uiOfBRnO+qJztqqVq|&uE?ABcbi+-@Vg--g^H*RF$Lz!4)J+LjPOKG6GOd_7P{%*#2v1+`GIVjYPQ6<njzwi-SGW^UfWL$T>D3VKssGcugyi?_=}Pd>jf!ZS~9q2|8Dn|IW#B4WBIyVy2I-Coqu>!*xJlYD5GSZLGAApwT3?hX;A$vxC?$l$Ou@b!_fBCAQ4Emd^IlH>53g-$Ps5?G_Jx9affh_!Xh1Vrp)U4x$&1&UyefVQCjuZO|(xAi^Sm5<v<nMZJ+jtyGK}<i$DyBOFe(%Q=5YL~7Ff`|%_)gNXl5J_K11SB&A|W;c;1`|N4YSQ=ZALXx8k0$rNWgQ)Q^U~qxg^EFQamEBtd4-H?Db<rR<4?2+$@-ufso?s;k>Q_~3nH$7#!OBH{Ru+WKMhdBX1?o6s8F0~inpY0Gc3T+_g9&44a!ux3PG@+V>mdKV6pxw0i%I?psv|$TLh4F318HK3WQ;fY2U6%AkP7q^N+x~<er)b9Al9DDgoViQc^uJTNf?5|E!L)qQYL{|o?Q?@!q7+uh=#w2RNI)9i>gXm1mcN~8Op%u0}I;}rVK@DT~^kDFjn$@H1mJREMQp35e7{=V3@qcvxn-bcVAx8V-@jejpQ9feyiybbdJ0}CqbZ-nJhs-&nloq7;mvDupHH^rWIPmt*4fIdzkR_Bt26kh4)eDl1ibn<JrXZ55~)f;qV9_%U<ii9%ugMK%D>J3ZOKg_~4wvvh9Tfy~ff*fVBx$ubA8>QNYyXh<-hzvAqcy)6<#GC%j%HoNta{WACbdDiXYEd8~l*OrAh8Hs`BTy>`0_0q3iEGh<E<{5uz+(np=(E2-o4n+Lm2siYOy&-!X7MsN8;2V|ITaK4*VoQUYubV{=NNm~1aLum)9PBF<I)}#+OG!-+v6*e`Lk%DYSx*$3=`+*bN+?AkZaGzEzofdY~lj*u@q2@8ThcIm5cnP1+Hk#^leh}znAlBa?z<A&bZ=DCCgAq)oKJY;X>VYjq^UC*(tT#o3ZcB>({f)J9)NsEAQ!9ceFt}dt0Rrgbu>#bZSv8s6nTmWJsxS-J$tDVz5chju?bVa%g$A)HxH>=1N=<-28L_`gGSp54-D~_cg-?hOa9_amz@7Jco1MV(pX);}Slk3c4+$P0P&a5qU1$#o5}t{`P!7XNt2mw*5W0ay#lUNR|LrevUJzSp4)3>q0#YGQRN1zGAe9KcvvfSyR-maos+S4bPu-5keMW7hlaScL4`+`6_?iL$op6TKGKIGl`Z30d6fX8y_!b7ING#M2dLq9R!G*zrwYXN>>82N7p6(;iMB6mF((;#A_pIm;WbRBB88CNUBy-6I50?c1>pfO20be%?^Zm>BhXMAu42G?vXICXF6*v}mIib|Mik9_RQm`mU#Yl8q1zZIA{|)F~Ne|1*;bNH$jb7w85VI%)k0~y5S366$fw+SsZP}>>C6Y;u1sf};$v%}^7C7YE1?TRS)&5}=imjpX@@ptiR1_A-Sk~aeR=U;La%1bWF}r<pw#Im{0bgbnsC*N1_!Hg#E=L+6+)J^1RS6oH&FV5%cR^aoe}T~){xH6oW<TS9jhp(B2szQfm976ltzrKP0{FPqSN!i5TH(@{c?8A70X?OwsQibXV`1ASSWKLMRqHp$n~ry6fsO$&JOkG+2rwe*x>&lXzcH@+&l~u62D((tjh}-W+HL(gXB^q-&cOX)a%Ky|$RWd{D}BkJ-Di>|jlm2Z5X5go4|z+JgQnKZ*fs&|GN{TYmu^yUyfiMKBv44d*5b!tL%PPSOAb(TkRezeWSHnVqCdNPru0SHE8+~qmTKUYvD3s<F>29d*VH1>4p@<gboh)DBO|2<U?9LS+sQk04I~1VUg&QRQ=uQK2Ku#>*w|!mzLbHNRhy&=9)Xqn^so{CqIFLaK%bU$oFKb!fdn@nElbAFWM;Z#7J-=2&xb5NZDE_ky5)wV+1d-yq@<wF$k0iD&<{FzjCogO{H9#wLgSdP@H<Zt`;6r>j|7RqfsX>}FJ$c4kUKTLbH-LAW!&oB_I1*D#Br-GGhKhY-he;|D(vV^I=dLHe7ZEmWkh9;4`^6^FM!)fK*L4L`9Qjy!Rf<>MYwo_9YvqTC0u4CjnWbrpwHJ3{F4Dd2W<ghq7j(#*USL?$jWn8a|<XFqX(4VXKQPcLd4;|ZUB#nAiP;F`0(h{p=I8|o<_JP5b@j460%tSjsgUj;=bSTw0ePBXgkX3XJO`l&w9=Jo8u2p$%V9R(%}~fpp*37t_#HP$aZ20(iZ~pNuNWSkK`ak?bQxnM3gL_3f+13NtCN)BR7YC;`QATD=;9JFCOFopw52e(!Z3>%XAOykO;eX-K-H>62cOK{JJj2dN6EfxzYJzKGDZO_DZtr;DSRSsc-mjW-t6YEFw#x>jgltCS_G<Ijp>(VlvYQo#G0FN2i;}i8~oYvUP&fnd;KG@5OyXuLsx{*Ggfg41C`aL?9M?)jI~nj+^B6ZlK3$#C7M|tp%D!g%y)?wnG6o)zUT%KkzS;&DqWy<O1X9q<sC@1n%LSJoroaz_8fwG+0A<elC=&^-k`|#q?p&oKgJF4q4p`hNqdKDvqYDK3*OE9!Wwf?%(w}gNuPgQB_cCx_M`9w$YV1g8~o+icNiC>Ji-n2tXb)Jw+04Sqms-A6Mke3{Xuc9HHhk%psxAq4l<=aW`O*k7GZ4bG}LRrp!1L+2xnumEAI)7fZ>P8xa;FLYW5?S;wBKlSI~X3v7Cc2~C~bcJ_-^01S=MMVkK)ra`evxtNQC%O{!@M1w|3G;)u86ta3!WQtkF8B1&BWHKmbXH7x$LFLfZy(-{126w@MQ1S!2{VQiOdzbkCuGsrc%1}~?LhU#q5~y>j{z0{GhQ5&J3CV!XGh$H2d;}72x7;tynd*Eko@l&eK{0nG$18q#LCUj_rG}vJdw;(ZKgZz7Dz?0RcW#CYM2Pp6BR?+k!`mQWyfkEQS)12yr!uap=W3!>fmRB5_f!$F2L{&hn%j2w=nkOoYXxJO{y$)1X=GjK<8~Wo@sy$#$|liQwql$MTX43a#M+z}w3Z7oK0dSVO<LmUOGm(IyZ<o`I4xo79PUb`xO<~!Yj#(7Exwn8mWH-9J38F%VlJlhLjKkc?+5IR5x{ggjc*@GDvak3+`0*A|ExipQQ!x2nf)}w=_ua1n4IDP0GNsY<lJ;!QBFwgF0r}5b|b&vS};7F+c~ljK)M5yCo35{!o&+Jv2)DkgZK1d=aZ>-OH9w_!!8(L_p6DG()13v4TvGFn{L>9Jkh|l=QTO^p+NN5ssF;39gYT@k!}k(e^7aiR+YH5*+e>1WiKnNiBvaArIG0TYcqsKd)$iM$k>VF>BR^DZr4zb{qRwr?nvWxe~a>&QCfo%vr!1Zm*<nY2B@h)ezcNn6h4Mq<*3s49uE;TT+|+pop|tsPM6-FxGyU<#L!lxomE{>(?%PKY_mFu46*nynsvnl3%n^LqvU_AmV!a-vCo1ip;6toK&~5k8pK&37=J5ThBe&QB?Q4}Hay~==&PyM%$t%g+xHO=Strt~7@;KuI}Lfo^HsAwQ{BT1UkRQSr8laJ`v_-DUql74*0Elvg6`?9wylmAs;A0*{IlM1<<GcfZV>uMZ|^AOUK$!``<dFkm%4bw6n0#oV~iKk_>I8m<}kX`?hAl9u5b#Hk^*1fJfzkw5e?62K7Yq(rKBc;oHc`#5yXZSqYgqGsF1iMf?nu&B-e)(dWFy}{=Q&Z6(Hcie+AjQvmYEH<NQ*TWZO>!M${Mw7+~}_s4K?h$~gBHz1(y4vt(4FK#MR_al%u`PWmk4q%th9;2!E^+XJ>&gNVw?q8ExdyESdM@}bD-l=Zm4XW@b0Ez;t(;$L$&62j@3RlRTnW(c!jC>kLthXD@ZjfI`OZVq1}R}oL@3DLDkP=GQ#URsv`F`~l&(Hvx9t`{*Rv1CXW+(flQubw^k`wk?6k8WfM*E!((L-~LKXda~Po5a)@*-z3AIjILmppXg>F*WS^TsS2OW5iKP5)v_}r`jY19Q=ywmbSh;>_~*h?F4?Jcy3XOqC)Nw{B1aKi|=DnPI!~)M_koY-Lv}D!Uy}9-%O#w8PG=3EXltJ{Ei@_l01b&NV-TIYAx!t`?TuX<R^3O5Jc<#Qq<xBw><1DUk#HPQL4#5Pe1_Uz{=-ilo$jMIm3<?h-Wa7t&ipbIt!v-KKoz2O+|&%4&Oiwm|r?5o*62}n?(JraYA|59}6bb>EOkg2W1U!GY91FN!?Z;{sAqw4ezyr!v=Oc$1?xpc@!x@A*cm?3kJhpP%rf=#r@L`bUeLgP)o1uPA`?q!PD!+#M%G7cIb3EElVFJ_bn&^_|dNeZMbp8<pr)cCFfI=Pt~Rg7$)(pmrFsCSLlnBOkTc)42ox^$G#>;0w_0XX9?~2QRORN)5Ic(7b}d`QY2xP1}&wRUj#r23$}SVKKieayw|SACKp8@F?tsJc1L18#50lxy`orZqJ^0^{rZXzkrWh`WE)~F?FxP!l!Suq!j)+>R)`sRYLodJc{*S!8lNpY^ey*}B{hFXHN-i;z!@i?KUXreULb@Wvu+{y87bw(M0`xDf>sF91$`S$jaeA7Kn}GjrS2vfEG$g^)Ms_W@qY^W^oeR=cG&O!F9Do1+vsf$oMK`D$m}yu6G>z{Ey752hGO4MSQf!u?L>)6DdP`kC6=knZk}`PyD|mGLa^lOtYp$vvZFGIG$GP~7+u67LF=z|#x42TGLGY$c3_Zhd$5az3wAqsTZoBs*GIoiP-A`?4o}Dkie^ueNAre^_bE?j5=}VPinhQmC$x^K!&H>6K|dU&wZu{M<yO`Gt;FZadv;l<!8JztidK<rQF0rWP1sI{_}{~%AUcJ*syvoEvFSKt996Wq+XF*l)K50?E=pI?IG@o=ZZb-^{wmwrOE?vGw;sbReEw)(UgXTl#6FZ2)Tl76Rsb$&r!QTVO0u0+oVl#*lttU`(~f)9&25O6cjGLSBA$Zp;(^nlR4p!+{iemfXEq=CHd0j!XuH$kfuv%P<X|SPz|v(XkkTYer;Ma9T_$%r4ctjuiMii!<LB>YkPM2H4<P$&e9`ieb*FT}rcz0FcZsa;(!ZAckYI-br5b`7R!xDk#4VNe{*9)W$N|2Swn(FwlF>y+s#J4ZQaKAXl%Bw#3^_S(dGWjhu2*4O26rs~3IxrUS~O%yr;(-3L~M!7gLvWrWYUrhIof&&RMQLfF+uj%#{R1Xq~-s;2pJ`q$YWCa{U^mQ_|^uiy#yD$U->JJv8O8Oa|p#55~fN1-*I&ZCo9coEwA+aB`|NTql#c)5IQ1%dZz$B&!zxlPRn;|Az5|^+kF@n_-745_bS56dZ^4<K4z+O=_xp!%l`lT?(kn4uLabh@v#bx!Rt0K8L*C+Vo=MH6qi%3^%#HGt3Gf|Sm_P+%P2s(Zzir!5TztTt|tx(Ah^ldUeSAgf;wUs`;Ku@os5snF@S*=A0twU{h>dUow&Ea`AVt3sokYRqFe$fBx4wmTuo!XO~5M=_HO_c<s=K{vbUJXh(c=`wSx%6?oxJ43`B$~XS8oYfRv!X<fg>N(F#c;@u$)eu6WP<pl9(I5f$Xoko<E92!FEsP*w+*<-Tv8q0iWSVdH~^V`Ij{y<k!ii}zH)r?=ETwD!ewPA?G^C@lenworN;oa1-@qIn`1UK$(%+2Fn;>)RDv;=P1!(F|EM1oA}fvcWBF$UhX+DMJyM_eWwFh>|hwlg;2g!c+&q?aDAxNTHEM+#G%0T4rdX1U7I6BWfev>gUNNsN~|)5R-Ona<30*?Wl?XlnpyBem|?Pu5TLDvqxiI0~QygU`!l6@`sKcl8;qidkn|MIAMh+{XMQaib!b`C07Xfl9IwnoTF%NUlcRxOtSv!C-jqUNO1@H<5wHfX5vp=YVIH`QhA}#y?9c=-THw={5w^~HA2OrW`!ghHzhn=kIXaj+Ab4WXpBAWA;`+@o9BoBPIX5YCJ0RTT4uB%9I##STJZMO)JN&aCDzaJj$Upz)1PG?tenC#k#PM-oY#iuNRbE-Ha%ke`h;NN`rMCXa1CvWOvO(D6R=zlHW%FLw{`T%(EJF!HV<JQtg9{Rg)BJqMC>#eHJ0jrd!4|~!8_wQAzz;prkQH{;ch&7vk+%<XK=&lIj{~6v-!Y7>07^HuvEm(9UFU4V%6XjwVg6H)c-cT;U#w5#9-Wjz%HT_F$CU;6N8x?I`HpcSHRMR$tZJEDb?i94FgMd;ajFI&_!N*ZGlE}MN~`X?A4)WAO@04^Bnp&aqM)ifcsoGiBYogQ)peBe(gEH(4VOqohfVJQ-cS?0Cf;(pFcZ&o#1^!QJ+uf@BBS>3_ilphyh94ytRJTcC%Xe?sDqzWg;B)Uf_zo04I5=T7nZDow;;VHl<75^#fux{=9!~jNeGcgwN?y?#)VYm;yJQz?2^qA%MnuN7J@oX}x?Fs58(05N+0G<O;MlkHo$P#Eeu)-z9`!7z9vmL0cVbdXEue%+iUUp?22d6<|V6VVm89ri=&;$eYTNT-jZink{J^O810(Z3uNw$;;a4ImoAl+K6yB`Nm%sum$D(%!4labD{6)#o7`hA=&4n3$?YOoCtA{B+6;1bo!M^dV`onmLBx+rg%{}@1S|c2-J=_g+aoGjvbYJ?jDXbcrzw=x#Qh+PAzzuHTo+r1C>%ZiX^N?>R6qiTT1eRHME$~)nW1>1T;X8{V(ZDvHz|nG^9<t3tqT*X#F4XA$Pmyq|s8RB41qtM=QCJxyb^`IjMo>G1L<*P~`f=FCaV;RDt#L>)d*3C{iPecxmW=UBCs1NvX+Ogw$(|>ILO&!^f6)Dvuy;3gT)e<;>qo_-h_SDk(g}<|FV!!{*HP#R8dn@hJi*0A-w7i*t(+QAq){VF{bfS5_%tf3HmJP|u9$!`@Y!WEs)!bWi;5yPmdN5|{Q6W#$q71sYyWHG#|5>>mvKK^Z~KHP2)Rv0O6&%EMgqd_Q~{H&y}?N|E99`{zN?BL8|TE}uz`q3gWhc|GP#9m3{OUT0Os+|+E#%3}UM2g?g9Jn88#*Mp)cgBYXqWYHg6Ie85{Dxz^vCZ-D<8YIw|r)&a(0ZuX%jtx>g|6vrshXkt)Oa;ls1VzJF_7oCM@-l3F!NG!$TnptfWgUVF4m1&`l$VpbERgGoq4ZwD1E_F7e({3kvwJxjZBHrdhrE83rdVRD1?Bi?1{N=<iqgN;!&+j-m7uCdp{eEgQ$Be@=m-*A%79XDg+?>T5rHv|e7!U{m9BOec%Vj2m@J%yT06;5AwOK*bX@}xV=3G@6F@?oZ%2~lG9R35AWNpSEr-a}zDb^$Mlp|(w%N{ye(r=hF*Sam)(BuQfTw1mRDlPazxEGn88vn$9UA`Y-~@g7v$2$o)8OkYDTDEOJDyW~e@8heRevHwW!7?AASk#$sYlOd7wWByM|DauGLw`p68S8RNJ`3*{BUfC1{$xa4%Ja6MZ!T35FkzIFrA$ye!VZL7#t3_I!*G1Q~ciIFu3aqv2Gcd7d6&yH7%*~r?SiG9I8U3v-pRs`Ux8|8GC$P`V!V<e@JeyT|J`cM@A^U3kZ=H7*@Gl*5>L8dSjvPK>pS)Lo?TV2zG;2^L4s4D>-8Xqd@{r<zN-}-1xe-J#rkq9qwbHN68m)LWq6uX!b41I>W{&=Nn$<c+5fE%uzF#j4Nl-iC$rK3Kb)aU>R#!hq;ffNdCo)x2>$eJTym@QFok>tf&M0a{ZyGG@4AQ2F}SeycTUd4kU+og;M?)ZO>6BC*vny3odX_h?67L!$BsCKk9<7F_*5D3@W9G#)bF=*o_fNJVQ$eBeYq;%mnX!Zqs|k=nMy_9wG!@jLpOn%nk#(ZK-zbkhN;)&9R2i#Y*gOpn**aBmp^!N~-<H8PT=%bi@s*ru=#J;$Ey!WdiEUCvBgdWD7LxDnv8iRk%aRLP%TGagvI7y=m5&I1c6XGkk7B<WSAq#|=eln&kq0GZnFU-V)i#xK7x?4TU0<8}R9n|Asr`0J|b|`Ih36hN{P>jcr2t()^t~%+W9f3$LPS;fYSwt{iTe7+~#y&>W5sKS(hgu||nx3P<D*gd^fs_GBY{Zrzf3!%At?B|zFN$&Xoz!%wwJsE7FOXC4VmASVYr*FuzUa?mzBp?r+F*?;$gT2_m30*2<Nd&3TdzQE2cId^}yYTowbfgnh~_oSDj<(U20ra(A%KX?DG#}w+8Mz+aTavkgv?GPzGQP2>_N`QoTyKr9wqU7Q?qT=|CT_vJ9v<s(D|EdUxmc=T+m=DRvc?w5$f)0F?HFf10zklBRf8ivXqL^TNM-7koQJYz|^ctfNZpyMl(R`n7j<O|p2i*vcAZ>@RaF7CaOyjHghA%C^T>M5;axAz)XAyE0M3?9aahB9^zkZZNf`sH#y!Zxl;`2yeo*_WoHMMOyP=3faXN0EUC`Oz^(~z#KRX@_B_|A?<A-B;(E<W3(AGQ)U%GR#!*3qpdQdw9iRXZSYY==b%N!{v?w+C8PUt&A6FcLWLOI`<UC$z-L!BdZBF_r|#``z1{W;fF&*y!}uW8t(f)pR?MdbwDIf>Av(br6YF1y2xMNt4l{TGei&MO|d=O7e{FTur&PdRsxQq&9ni02N4o8P(Ksh0S)4kji*)kd;<+1|#ijKzrx-7S7rA4b&goXx`-sgbsM2aep9Ez3tdhw`^!|68crIGKPfPBj7T)-{T-mCir?1@6nJH+*4uM*+{6yB+U|=Ak>K(c$@34+%3CgP7o`>EN)XondHzTKZq%UJ^#>i?_`5i;oC3p5HKmUSD9KJC;#m&%b@>3A*8bm2HY@Mfz<+D4Xd-hHNrDnpZi!Uo?9FJ-4v?~$_>#vdZ8;pl_G%OT1;XoN0I?p+cuY$_r03*4!JeZ4+5*J1$QJZSE~@ov$VT&lZRLJ<jye1YQ2=3pbl2++_Os>h9xvVV_d0K+-eidt3F%eO%=gvXmuR6E=0-iDafQ3UAiH1vln&o#orR^8opEwC|7L-dIRR%vA`mv)U&iwlbBxw^`TOUgErET6_bLWuDfRZw^D#lKyL+xlwN}$J#)~Q9PxiatjKQjOot(44HkILe!&3QCEJzDL2Rb=@}|8N&<_S)bNH!PyZZ7g5(*tmU2vPtv<Q^rI{<yNYeh^p^v}&~S%Ja_79qmCJS>I~4}Fbtx}x{Nl7xT622pMEjHD?xJCAMkoO6*fm=Pj7KvJrrY`}^%<Iz}RKa}lg+f?gP?OkkZ6U$DJOOf=sDlL4|l$$v(kKfmy(LQ5CBHOWOBwweI>x<tys#r;Wz?gCbcw|~#uX^mq0Bou#CEhY%2<}uFQ)i-_4LLP3`G>g|*<;y9(7rg@hX3MO@UBm`gUjQIin-#CnsJD=BGYk0(GpC3?b)x>VZg=X0cf(F&$+HvFlx2bbPyf0u>-Xm*fHi1fl{x9G&k)TDWe9$c-QMEnb!9<`=sAus{V;&jx+ia*C<@fac{0ODQdXF_XhKCvD8e;se~h=I<?K7W8;Z^$X&Wbe6CiJIvlW~6~;(*zhsFFtFh1iMmhy>{<(Xp2FuLDDvKvSl)7CYdPR=x12nF|XS*XWgD~b_++>L1)#6h>Pzp<I@*SU&6adW#?3?XvmP{9yn_P#B6y$T}4@dOef$4lZZ%06sTQALWObzV~=wy5oU&_HRRXJf?V61(OJtb+4t<T4}&?~EE$uyF_jw=0SPwEo0fHNiQo-;q_S9o5>^az7Jo!djSwZ-a#e%3C|)E7~5GSdw&N~~-HENysa2vhb;^~UBkQuwrL7!IFL<EDR$n6NujHqfQ7*-3rgn?R`<pQ3%vX`pRA*-DJ8GxF`+L05$}qovtqj_Nsmwo1W}4H|xHm9)3X7wT+zW!|g#T>~0(f4c7s^-QjMc3$vMb?UJ1JGG7*nBP53a{=}`Dcw4!%X5i5Uck#^Ym|HuRPdDe^PAm}es&*lFo83$fdOeKgqkY;;~8Sb@)9(`4c2uwi#w2ngUY&Ou)oagQM`j0!ujz(Kw)f6OTO{VIfVHtlAreKvLrFg4aT8wd~dDl5z}=B0OP{I?HzsD`X3QS@V_qapWTC*^F~hfvAd*D0?6SvK-<c8&rQF9gU>CzaB5Ue%TU7QiS-|?zS~{InH!ikNX4ruF}MMR<8#O8S1sa-2vPPr<4u)_@H$}#@$MV@Rpw|(PeQ5b8(}7o3dq(fYa~P*7nP^zTMVvL5yxO91@G$(xE-pogpD^7yK<1+#2L!AH9+|<*R*yu7nMgrf;2MZBToEdpEVgaHUu(`74kP&Vg^^0osQex2fJ0AGQrl*Pc>-W7(j;~c;t&#%o5v(KLf3?ep8&?r0U0#mwH!Z%_3!mTPAwI;VOF}C~D#;pgj9sm%R6^pUO6vof!~dy`A#$+1p{=M|2|$0%7lWU4@?|3<d^SLdEDpiT@~trvstpe(>dUr>lsl^4qDA)`b^Gsr$@k-)Wm%vO1B`etDwU*h}*^%xqJmGGMU(o<9mrfv()#WAhX#*%kOj9+9_Oy)M`B(`;vL@CV6;FK%(`8qyG}(hq(npDzWfajT~=EK<!PmWjQzA}ynRr~|q+!n$z?WQ{csZmDHt=7o@_EYvC>mwaL<;3Hj4!p|t~)i77J5i<Mhz`|{wCrULNfh9h6@<)-2**m#Ry%Dy0z}e|QKi!|Tx9AJcNh>2zjL|@HnIO6#FVQFg1dd9;jc=$x6Et0wiS?%S*7}|cDAs03P~eZd3fMWb?`%tC<6B1+D&C7pFj7vO5cd`ox|)CVPqldV*{04*Sv?Bahb+*YaE(o%&g8}ej{qDL&v{V&MUTT@e25dB={#d30%2nbEm2kUY7m7~cBwtKN;NPIBtDGk%l&4Gq@YtpCt-7uyhuzJ4WJ4aDg`c3Hr@G$^~QY;6(%<c9Y^F1eA~jdXIL31b`V=8jl<7ta!0SaCfQk7ec@`uYROH~o@o6ueOatj2O^z%!dJnPW<qfdOxFGc#>A~a#AALPb0sTAj^+tKFs`!@R`Z-)A$?$w=yVNwi3RdISk>i0*7KHGO=idzXSt)*6@kBFkmERvi^s8I^x%+fO76;3oO6qz(9Nn`&tfK0fvTq+m~f-fCP7wE`)S`{uMj@)ItwZbX?(V=4*Gw~-?;azs~Olg&itGDd3*#BNhP9F$A-qFn#ta)6ow=-dxs%04#fI|jFfXHvIYindTh|Cuv*j^ATvg=qL@!0DP3<`Gi1F_xC?{$v3LGOCUIS@qC;_L`1IE?7o5E6t@M(?5?e2shyTnLn@4geyAKMG3AUUF@h8P;1Enrth+bXb%YP@=4#1=h;6aF<|A@pt*bpJJ8m{9SI=BzTn0qB!H7yIny}`C^1(shn6WhxzM?5t0@j8=fY0<@HK!7o;;mJx=-z3-Or%C)cVEE-3eE3G@<td}J!f01#SWH$7HU~GC2ZsB2*f-j&F1o9vI~DzClf<YJ`cX+PT_H;=%%C+5rPF63QPJjrAty`n_iVye$ptPnLB)Nv?{*T@(c=H+aj(g$xo1c&XCZO@p(P1f3R%Zp4HSZ3YAl?2l-AX#3uJ3lm3cK9uI=nt$-$BIe}Dj@LzmSaMif>RIX!;GVXxd{^^iCu4%*I`f}0iyXqGhJ89$nBqOC^_FH#uNnOwCR*Iz1hJcpRDHrxw1Z8mIOm&=n<$q6X=H}|o1F578k3Ls$uXbXXK<T!$P_pn|h!$x8-RMCJehkt{W42X^a1^`4Gals^CHG$gu(xEsZwLV<UGk`mK`W4yG?Tv`yEcna>(>KW$Au=E;t%0l%A%vFk9p3l|`@Bs!HT2Ly0R#h`5pmyx7G>20i0Ife-U9m;I4b8y4_L4#EFNeE5LaA-QXMIMikCo|v(!V--(GUSlD<dHD)IB(Gv1yUa#M+n{vU;W!DxrxP3*C5v1dRUyIi~)NreJ9U1%eo*yYsBue$ZA)d76d$G)2ND#6<A{!xhEauv@>FW^sf9*yJAJ0JV4&OzILuM>*<&<*1C#YbosJiy<sW1w~XGe`t?^Hev~|Jyx3%js&8CS$+5#ad+um(T<%={5&=Kq1oqBYbYy=YXF;+36wV_78$ua|dzokGV8Y9?X#Y*6zgX?9*xmTT_DM6v|$_0IIlDo!vAn+-p%d`V}2FZxGXaf+9cWx-3keus@#%-)zyU$?l2b=`}|RO{ypM1ObmPTP!LWXdWs<gNE=BnpEcYSwv8)Q;5}aC8r+EeZ-La`r}20OOYHh40>QEg$&{gZb)>&=x7BWOC=YEpX*;(+<~`rA^l0r135PUxIUO%S-t}1{$LT16i8yLGT3q9QY!!oiHIFa)0983wmpo2UT^Ux1oo*Fl0qh3VUXy@zFE8|X9rVwj-ctJt3Ze4`l63}u;`4a%aemP;0Hnmc`}eh%%X{eNCP}=K?$(sO;y)Il9m=)s)-pTq7r+3i3o#4w~eU5hL}gZ$8#p~nw^duL=UWTKYSnQ0WAKnfDMs1i~$DFq1E=0tz}ci1wo2nJMSciX@db;Tqcp7K4VCYH>*T}+xy&#hR^^y1Y9GLg8Kp5*GwpZ)e}!wnx$R-$uMU^DO;H_*uZ$13Sse#DNYzHFi$if!DIg$2?>=g+kf^GH{(Y(uSPMz>UsW01kcd&aS_|BWoPqnh){NgSLsQyQr?*h^})<RBgRCVD*b|9?F!y|G!-MS2(9jj7{Ig?B|O9XlT9gOmeq`vh(_OWc1|1XpS{#Es>R7Md!f;^`MzNQsPj&{ri*k?`;nu_s2+3R`5XhWb`Pn#kDrt^3MxDas#crTql8sgIcun}Efc<nbGp#e{mk{#PumD1yd1H!(kceephm*dvo1Wk55n^SY7YeoPdKQ4v>{bMA1rDkij!`>He>uifN<*j$d0w0HG;q49fMM<+jh(t7MF4K>9^(l55xT5mN&c64C_>4RUAxI8DjFMfW59H-VE68ftQc?r{I8Rc>;0Cp3Yo!rOZWv(Wyd<)kQ>%@jNe=ftS-kib5NJwt~ME52irWndj)JT<(5qXhpLEsBL892&!;TNtHp1S6c*j%jWIQ>^8t5Sr){I7q-AgNTnuDLL0Faw5FbcAXwGF$kRgLu5@yqjiLt}lz^12Hp^+CGwCBIFrvyREKIQb9?ASgW_qq>8pb<%#+$C;luh$q{Z*R@PUaYQV2YK8{U||TooX@8zQzYVF8_z{g!cPQ#B<uhU9X(Sv_6658q*e;dV1HhFzYW5>Z;~dqmZ2E);6{jV2Hw)EnBd6RdT-wvo8&@Ej^0nXR2{v2G30xdu?!44x4)W1)dej2?uqKqSMVMbd-r?udMU($?5^j8jLk=IR9$x9j@2BTrQ0~5uEeoB;|9BXMGtE(V#+9p8OhZ*Rx&-Oi*(Hm$BY@(hVb}FILcmt<*$aKu?08-@2J(D^?ZMJu^}qbN8}6F5_oBG#<F-VS?H+RVm{iiq?~((c~b_<>oyXH${pqTK2V+jV;%j9I!P!gTO*&hYm|2?&Mitw`g~exd&i4S!6AUETW5y5Xf+w(HZX`4B@e0z{}Wx;m~<L)ToEeA8FZ<{)>F+kFRZfit{M8`oYE_I77x(55JJQ6frWiL%gY2Mhnh9+|SefBDdC}kzJMmxir-0c3~U+91%1|5^sZF%2uQ$J<Cirj~hWj9sOwgCT{$p9@(+d@DL9`jZP`F-5iJzJV9Dg%)5z129jo$pVEh_!<xe5Q{_?p7T9MR<`6oKV9=M6?DNb;1=brT71OlvunYta@1M4Qu!%2P-a-MR=yN+y9EX`1@BdR=Fk*Q?2FV3O$O8*$)8l?X#U3@{$yY;0sp|WefS+?PN(9)?j{yH!3l@C~undKoCf?TQ*<dH%HqJ|`JOwc<YIwvCr`*1dxi%ecTXiE&qxAxMlzM8rh(U^g^u&gMr9?M9jEUTSQ)u(@TJGfW<(Xu`k<&_P8f$9yFAwPi7!_)oZ3+Kh*&)Y-+j6`jb+oBlGUVG5Seab)^J?Y61+rXs0%;3|S0Gqu1p%QY-C6}b$QUuhq#Lh&&csGdoCBnSTrs42j)WeOFiolvWo=9CN0R2CRA7X;f3ns9iT+~nrO{A81vCjHhrbXOK`2%@4hjN_EE2h(%vOEa1pm&KybLBRDp@M{m!ZSdHU(B7kO1Wm*-K}C*#@5ANA)lQ>(-MNI8m^$isnxTKE)YeB3-Rnm?RTzI+VF;hd)eVqdm7jUw(UL4G@;R?eI8ylj%>HO<S^u4lqzc1LUjJ)Lt*#;D(XOf`NGaQJzY-ieP{>W-}$FGS@%(%?~J@9;RI@aro(^u0Q(vkM4>YHKuh{(Sm)%m!=5TNQ<u`cG+3~LZEt>-W;7?nmH&pC|}&6{h~Pb>XFqd_e|m`M$GyYs!|!*WBt}U9ni)=n%0%knAn`3QVQNE%NYsNx1Dg{2MhR9saXI^f-B^QqsP^tFXg_S!v~>Ymh|hY%!6L0g*Wcb$Kfc-i!hQ`<HRZA&30Q71DjKN{<;kmPkkJDLd2L>{0;8bmPe~{cRX;xL+(yb4!v39m+&ToDtcKp1BptvG9u}8_M&e|TPF{E#l52n<aGtA!i#Kbdeb!F;olVt*vge}a1}<wqDa9-+QJV5$DJ+-&f|))@Y&h+X+F++U6yBnlM<7kfXl{2Xnmm0Bj5`Uq@27+19oPl;&d*(NO?dZGL!Q>(uVFjLCPoknt|V@0?Kkug5KUVN)o<F(^*Dm(>+n>G*7yK1)_PTY-kBe*tZay(`WblNxoP9XLJ6_sDJ^$DOlb?=$ipZh0_hQmLx{p@Z6@jkqT<nj2!V`#DC0w@_<MhvlJKT8iUmEn!^g5D!-!JK%mQ1+rPXX%(}pY;tt&%NL_L0x{)i@doesPe@cypoNF^=-_C<NUF<UQHW_{kwm*;OD;bJDI7u9&UAYOBr|Ov@MOUoW-mshPD%BZ)ARrRJiME#~l1T9+ru(YnD;&jK5!e!F`g_~|Z(OLx7qDO#r2_MNb9qQNJ2#Zqqsg@6hRAURC$Ho_2ACh4Z8fg>8QaDzdlsAT20uDcMR`4u#UW#QfoCQgciu)(C<;n`LO@{}p?wD4wQVzE+tdqL^Jzyr6MPgv&s&Xor{_~91^HU7d`K!5&8v|HXdt@vXXLbaHeLvR?lJnZQWdZ}4>&_I^_c}l;I1#uKzxJL{#UK5viVc>=$!Df0-g=~VWp1rWrPO+QGvoH2D1gFBm|XQ2cQx5L~_D;Im&GF|GTh#yF|_8TR!Vivj$9vFWbMA6H_Ub0=H;XDoML^(#8Mv-iq<FTHJM;_-JM8jCX2pCky|Ob00A?Vl4jFbs&&y4J$Ls(H_y&92R!Wgu2aX!cv<D`|1)CtrhteMz%W?4o1EH$0DY4T<W$0tGvS&DO8n8CCrM>WGsNqb1F~b*g#RLkJX1h#^fW(4CvYpLfPtK(L4J6lT!2DV{bs@T1HdL{Iz=zgTE(>!A&IYZ-n8lB*j8_Q41lbCitsmKhwQIXdfUGIWw5zSi{e(J+!~VNrHKS2wE(c*x)I5Y71b4G+xG=RHnMFPKB13Z)Zr^^n~xzn8V0_0}UF2%G}Q-7Hbo`bFg>e%cU`(ARbHYoQ4QpWQQeB5b}RI1Skur_$=_$9Uwt2{hn2KM}|~7a_b|SG%~4tnc&Mogvjh-dCLii<W-|8hj)=r%H()w=qfU{Fx7pu!F1yF5Z;GQGXGdZ!S3EiH?;3V_ZFige=NcResom?KQz%?<tr-QiCRM!a@YT^Q&(ze$(%_#o7TsUAHrp>YA-yGX}QL4g-MZK@HEfKE9pi2>o^2hXIL<I;;?(kM-0(Cm)-cB#Gh6++k;7k^_GRWl0xo_pun-on<<G!5iN=jVh>z8;I^Zv_B~p3<hL^nc{;jDF01bPWTyVvsR!;L$x7pfRyeey&7Wg5l#sOa?nF4wxQc;tuUOCUW^fRKN8cmH*yX$z7g)FnGO$X95b^lT$Bt6?WH7VxxS<rUhk;eAMF`Qh*$%;xh_i><35sy&ojYzbAW~{CJl{+)>Ag#^2sv#(aD~QTl@rl~u}^SmwEM_d$1t4kR}pT=T@AKz<*A#%7BAd=n3uYs?@U2?0vh67)<rIrskl@7YGoomcGbhPd6!ltUT_<r44M}*>glz-x=DFkgsKoQ@qYmd3^MvU9UjLyP(g`h5h5{bS%<{UhZwW=YrBH-Hj})|?_(EZ9-R1|6Mf;~OG3}eJ#hpms(W|;D=eFKD7@M6khx1nEda7vAp0Rm5`+Q}bkYh)da9$_a*<RyEXp0wG^rypV#x-7>QfIxI&&NTBp^UBXLH0Imu7x!bHTI*W^hG}(<I*l30i4#VjyiYegYR|WZ5c%-;!6lXmG$%D;y48*g(ip<@66%CP)&eRdG&7qxfE1spAwRZtmDW5f~j+@n-u|?c*_f{kcMtJUIi_&w#j1ndFBt*J>+TZ#}@qwNDP!WmPU5r(KYVb)4>GtT@*=2Q-nfILM`ZH&!Ntz@f`+=a;d$(|v~8-hG#0$hQ09fLzJiJ(Hh-|Mi1|atU-=B6-aJo1W2+>-84|Fliz(1}XqX%qNITf#o=PhkZO12bn(amoByvzDNNANA)~PiK4;4uq<~0I|Dch)3y=N2znIr699_+iB&(Dkltx)<KASamu2ak7ZUe1?REBy=BJSv8{)kt<`HgV*A?Zym+Iz|(U>(F+rJg{?W{fH{vl&D2@!LGK;tB<;K6|kw%uH%kq<^$ua{m3SA44hC|-g9a+eu%^U52zC=-1=xw5mUO5IfZ*;H65ew`G9h44M&vh#VV9jP?eg<X-bkV^9^1Bid%b45NL9Xw7Or6XXyV<PE8R5wW{=x0i`t&&lSGQ=LVJ}LuPqR+Gf^PvLq1sY^S;2d~}CQ1S>%Q=ENg18$t269@TNqxM9v-_MX!UNH=k_EPFQ<X5)l#V=*F$r)wrGIY7LV`zBEa5>|4!I`a+hVg5xt-cRra7Yq4(#1#F)(g$E)BG_lVE139dAxSs-bd!94=>_!!5vR0yXJhfldW@s0R01FV>+_V17(TVTP_XXjw-g^v0+Y*%1ZkTr+wL(6!vP41{?WaU`v3ahoXQo)DCjrHx)t^H_)J6Q;N}zqCWNH#%@iKAs;nv<}cmant3YJXNSZ9PA}HvV`}p(1Ol+pCp9jK9_8dN>u;M)tV)xKsD%T9eYUqc_uydVAU9jJ=~)NZFzCJ5L2V$S2P5!hiWg~`&+R{z6}I8Qyvf-utDzbM&&J|P|{hTzN@NJG6>(9#tfzsTfwn+Vgy8hf#b@<#!K}Z7v@EA(S7k5Eg%^|@`0YI|1S(s;nJLNkNX3&S0YXuB6CE94L!qNuAn6Xr~QkjPS%Wa%?=9%`notUkarqzPcm)jdcIH5@*6W*aD--NPwR374R1^Px8`?hH2%-cp9NkDRhL@htI<#O%VqtuhYK(7xV8>|XC$Q0)<@^{qNvt?Qmdr@oc0;-)f$}!LU;EIeI?g15C=p_!5v<qEYc%akgh<wvIya0oMJiv7ub=Aa#~KxZ~ohV{bYuM2W;v{#glA(U5;$jkd2ykd-IMRQSTxr7aYiBhui}cKPwF|vOJ=Dz5LWvOWX^W99|TN-+qC367aP=VOnD@m6P*eK~G^aZ|cZ&OMJj<i6$sG0SRqc!Lu*!%a9{7$eSc0YHXF(geRpKpF2f{vYWW4`Q;%UwOIrf#Nf-w>hszZ6Jve{p??5t(y&z2=Zu5S&Qp-ttt$saE_7mzqH}lqTG@>Q{%pTe?cLf}=NGkD($p0jt`?{(pak4f{>=h8)wBp}(xIm!h;tUy;vjJ!suZ+@oksdrNIQl_XUNA(jsiH)MEH-T?}M>ez7i5rUoB8ALl;5-!K<a79Y(H55feTHQz{6)?RP<W3B~l6JhcGLIIfU}4$-lgoDQ)FqoB&%o=VH-|BD;!{<+QHe-@jSp-x)i=vfvYHc=jWM3B{clACB#KCCFV*vevGIC2-F*+Dy?u(0ot(5ZX}xX|zw_ByJ7buuGI4OVTPB7-|IBkhr)vU_^tj|-To9#cIsReq(YC$*VVueOr-+`lu^&hIP5Pz2_u8h*-mGcOGx#xv70I+Dt~>hJ^-(QZr_y$v%crYoJ)_+!M%N#vj@ss<#)_=i_`FA5#O8dXPL%v}l_c587c%u(O$H<6DXKswl58@vpe3p{fgU21i9z$)hpkvzWT37aP%a@eKUi@`_ndK`_Nj=KDlg{{5p18*Kr%eZq|tb02WFEzdi&KQsDfK|>KNa-;89b|9=f&yoO#)w!ECtL3EgrG8j<2T8M^fH&q?xMgvoffl(qt>B5G|6)#$ViAh$G<4z>E(Yg2HVJN!Ur<x0^2k_6V#qle?LGmiVJ>p!JwFr>-jmb$DBb0z!mN4P`t9FEfItb+XR78b_Syem~p<73Q{FEGC#NG<C?8)*;d$ePI*m{1q`;nUDwj2efR!@_VeR!((P_Z@ll<VfOjHn+|K%$7HfS_07NkvwU5|il^uD|)TzM#nu8fcMS`r<XX(EMqo2ayqi_g~`Tu3IM$Hha)xtRjz)NRe6{cR}<-ahIFx;@yvR^YC^9a>XF<Sw_*ftx#h?yp9^RohLrf~6um8M0jpCGz%0L;ORHul0dNi?ifrvnjMfT$8hGafJ}#9xmlz=u6dVh>A8l1C;Rz85gZf}Y%&nn_j2+m6HzM<P3Sb1?n&eyIs@h|@MTM3st39D!JbuZOZLW_%twErw4n5e2bPe_DX-$LUQCz;%4jcc+Trl;P!%Q%dQwl%4Ox#eC^mI<+`-%y6x|xE<gC52rYQh2?6q{G!4s^%|I%0P~Yh5qz0yGCk#mTx7TPo%^zp0KjPAEg_Zp^zZV|+9v0l6h(GGA#=b*q0>O~$HP`9((rW=g3mBCNTUl_yay&%H1?z1bagCZbIkhGV7ddWxVWTWxhM-%^6s(qf88|5sX6YSGQl3)GVMVpl8{=lgCrR~fKbXm>PbC<oegMimCS-d2RwPYKFk3DX%c+AgU9y!wtBsA@vyUPqJ=_*>t>G;h>=rNS0MG=dqGMq)qi4E!_r_PUNd(zmC(4_NQ{A4G+(Jn5Qj1ki}=Q<E8d8ea>Jlc2>nWKPRhBaqPo_jKBKB3ubSojy#)y!l!gHp5^$-RuEzQ44W-jrR3+2~7?FiwL1%2*ayw7w9yK+<sD=p0>eW@5O<=?%u%tHuN+m5HU*L_=Ps+}cw_18*YKdfnlLL5_MsG+XNaU-N4r9*4k#-HDCaq4>7AcHl{K#un&%DPfV0|AyVvJ%d)|h!lYNj0?G7~6tYL7LS0id(3q1!6&Esw{vFko<~9!!a%q)35_VSD7<_hOx7cBL{8X-aGCNeCuB=(ZeG33o9tLMkMm;bH))A2G%_dOvFp-B&Mmi~QH}UezR?3Y6!)UZ2(<iNt^YH;O(LqI->0o+R1;Nra`K^6Lf4W<<#ws-=sO7mH>BY#5a$-+sJc*=G-NeosZVj)}rqfkpF`QmY}o5UG!X1pa0!xK6p{3KmH`<nn@a;}XBcN?B1XQ}xn0?Y<;Gz{hJk7++xy`bfLqDK|Hl09Az$!U}5!e3DzSUPWzq=|@^mD$K}T{n;rx7&(~fdY3bJ8N_*(zy^2Rrp&ZSCP`3IV!J8s8F$YyMt%eA0~h<!L&Yo`(#XcN%rxm}x$ITk6n0o4!nwENYbUZbvs6lQ)<UcQ7g*QPDM@lQ5WmDn|Mg*?SHkRr1avMWosi8Ti*l3XxkC7ae&CEDxeL8(ftY=o`vsd`oT~d#wBnC?^5UF2xCACkWLtUc+|Oq@)u~Fg{q$c&Sp5hvBc(i!a=;*Fljj7^muOrGV&dVHDwJl+*R!n^b5zg~`&pbqVVBG~ijZnpk|i(})a5AWngL>gW6JCK9(rG%5nIcoqbdpH!9*Y}XNKTM7oS(gY=ygux*i_Hr}QYL65s7iHhR=b<2UwoHYYTI_=jiPH!+~##>6rdYZ4sW!a}h#3ItZJD$T+I4ULN@^!>%*9}88;RGKdWhrxp%A*V=fcbYN$QFwP<#3Oj#PN)=rKhhMjh3pEueo-{7pa_R)4u-8jM8+b&e+FPKFph5qx76^c{AEPu7Z&M0+$9n|PP_$ck2%pc%~PX&UY()XV`SqtLQ{^}>4S<AS-FmZhektJp5Sq-emIq_F90Dc?}2h5c0kNJu>Z*XVvqV0xiv!*9W-6U`7soMTM%shT4{8cjhl-ro07Ij$RY++ew~#im*K@Ik%gXmJKm0I>@h_0>a8b5th)Fmv|c>?QXL)xAB`uckZ=YYzzi4ylT!DF_vX6w+fgfRBeyod;tQ*KJ5TIG>80S*rYwg#T39<kL$h#L{IlBFY0F5CA~o)fD@Vj178M%wxqtyq_6IYz%k2PuX($p^c_^SG9H!|o=QSzQZBr*2-^2Yv?xC>~lYDK{aWueDN*6~b&XpV4Eo5R|O4<WvKr3?%oc?pAe|J2B|0Nt02Fy@kvIaX5sD4c~t0+Z2`aescTPjLjve3`~M&P|oQoIqemB&AHOL&vB*lNma&g+2ote^^(Z&*%F7&hV(YZFo{(5HWQ@UY$xrF{?4(<CKHLG6i27Fj{|0&lxF=G1K;?UPxyGmOMa3cde^bH)o3#oi0iS;}w$0?3@^F!Xkoy0`?ZIy^WCRQJuulaznB+I1qWbHYJ<gyLh_;_G*K&I4&jAm;RkGO*=ZamTQ&oV)6<bxCpM6Sfymi2Q+m@D}p+J+-JhJUG~JVJj<cj*QCj&(K+BfV5u<CvSyQ->9|!V!Qx=a9ahqU~}i1-b3WjX_hC!9$*LWwK;iRHU0j16Hp<f&r5&C0&>tYLLD(r&?HyE4WCk`aK|t4T+qg1MTV@OG8}ketnD5bv@w?aIFUk=;BAjbU<tiQ+J|1MVU%)xUs#+lOis~N0A-@|E&t2NO6=o&M2UUnF@@`TV(kNOIB&9^70&B+`p4(TD9XR~HI+B_y{1Ho;o^K7)?<Z>!rv$*`OsbXTm4#j<m;bK==;R>Oaa3gmIlt|Fox?wGC9HNToQp{JY(oz9%G<A68o@4`IPPGL>ER6@_#Hy&R4ilgkY(l>JP&K-5Le174hgN-io1JENGW9!t^J5jLe;FBgJ+$?0qxJL?$8YWiljvdf0Ogph;qiQ;*zsAm^(s(WXn9n#!?#$ghqvT*Lt{Bv|(D0Zqek4mj9&v+p&y>6yf*!!G){{?JzOV`whLqJ9Hy-{V@8Q8nToeu<9TG@QJfAP#3XCN?xd==(&a+f9d#x?%(LZQ=Y6Llz`2ilfz15lstY45Z~I*<;i4bLtQlAtYD6?u=+K<aeLk@~s(0BLaB8tIG{<Va@tWD|BW(7kxX4M7AQE<;V*N7IAupwjWHy!5@4d(yoaZ2BDTiBT|S{f9OF%JQWB?=`(+_I>@`Nz#QyqC>X@)3>%DkGf}|p8+@ih^Bt1-b1synB<p5;=zKjM$2oYKNsiJLo~ADnB+pOakylPM$>tCr`-x}ZRnWjFODe<>UUHkhtl=Ce6NPBhM*o{9FY@1Pt^yc;4Sw;3N6k~frj-`&2>ftBQk&sPQA3cwG@0G)SU5)+RkmNsoS7Y4cB_gE^RUmt@Dje5dvh`PSwCyp-V0I2GIP)5^LfN+%I<G$WXEI=g4Wzl)iwE%Kw^Y!I7d-$Uubzv9(RQhQU{r`66rNUzN`ZgpDKcskUP{m7ca{|dNwK$v%~oJLAFR-I$&zOMZSu!-)mWkfmr6SqJzxZ79~WCVB7bqw`_z<R9&tN<VlEr@x5|~%9jCq@@N=_u6QsY(-tOhq6<MOhP*J+sXwXcewP(EG}`oGUohFWDJMw}m8{W}<C*bLumtC6U&V&Pl_cl8k_McR^%r>b*&b5ULz4v)%eO~Rkqg3WjMO5>?OlimOWjRl#asZK)W~IzN$leP@I)CnLnO+Oy<p_)R1AT`BIUAfu}p~-A=lBh)#9J_Gz!_N?_g&m*%d>rG{9I<eB31^kkgA7cPee1hYUp^Gv-E}OnKLCro>7})^WS=M4Kq)Ai5G>MyA!g_6sLVK7)OZ$o32kPPa`XZs@QPkHY^huCmpr4U(ShSO_#bOVd0AsQ>GiVQMJ&xVv2sUaQkO$mxhtqsHZE3oI!(zIPXg-H*~i&`tbJ*(`{~BiD1=8cLn-4?m2!txAKxP;n;M+KpQvFq$v!;1GOyeG%Y65mS+>s2fS<Y)rvPN0XdCGUmIhMZ>=V?#bVI!yW}HUC^TrEJ^|9ZILrDk#oR+EklH4u0)^8K@ss%&1f`Jw;dI&Y0~!OutqJITwgP5D|?GuWq*-T%03v7L&1Omg#d*BT8CtxbJ0a9!`Tw0Pk68rq>`K%{SS_Mqh=;BH{*Ff@*hVjLD@!V;U@{KrN6(w^a2Ek&&N;scI=nw`qg>ycmBVt>TW)Bf7ZSt2HSN~t&ttp8Uv5X50fi<(a@Xz{_cO0-L<3iJ%bTOAIQeMdWiW)+eQa3p#MG;&Ijo9nS<g?i+%rH{9?bO*APz_hEZ<YxRu#;o3clc>$Ic|OuBw<_9pwgbJ0&PddHdE!83{XI+<}&)3OT*N{a}o%h>*teBczZQF05cAfqE~2dyi6G#lsN#d}$UNU<w?J)0}r^Eyvbn(<aeDfHnne+u7I2h5cPzw^Cc$#Xjy7U6?m0bl{fHi&MjrfQnjWReOYuj@8X%SO#{0g)aW!V+b%r(!5~XtIP{p_<KUv-!C|Lf79(YE?#7es=brta8!a7usnzrCn|Qt_B*7l`9UunfhxR%gUD48cv56>d07bjDXXk%CZP<zL$kDzMnb&#|)PaUF8yJfO<+@q$u|VFH!mwmH`+~_}81@BQvr+KRR|Qch}nR1yYq~a6pefUm2bJN?jPOj#vm^er=r>9JVT4?Ingbqgob?FRG#tiPmKStjQ!=Z}U;%+yx}N)C4(O(Ko1-BBt)F9g5?*s~JjBHg-^II9skUIO*P0*owRod9>!Kqlry9dJq)drF&b@7&;h^@2G^k_6h)VFaR7hKpc=s1oCJ&OQL+uJ~W}m%?J_1$b#m;_#6@tA{rFp7??ps6M%pbshN#3At?|VF%ca~!;V0TGFzo<)L~SIY0=IWkKQYF!MrP*(I`5<bP-32ZxW%>-;Dvtyn42mz<}htR(`vvD|j@WT{75&8Yw*_L_zGg?$gGP5bmEDe$42K*BL+NchWUd{YS@kVn1LlL1Frpw2XWdrN^}qrb%9<8TZz&l7h)$s3LI;fCJOqn}utf`Um&Na6`qmQK?(X>oZJSLc(QoJLBgL2Mg9^bVX-4W7(mx$a>n7;%KX<7{3BXHW0xcjuTctC=SmKyX|LOIuyX?IdOP~5khSNhb-R{BD5D7l9}pA!ufUF!2F0HS&ox#<e3bx?f~7323!fJ=NJjTVLIZYJ|N4W<<K5Y3Um|x=0*9!0xs~9bw1u)uiK~ufq%)V4xbOv5FHIS)rV?RpA1vsi~sPuX<-#J2CGqp{>MRS02-sxYleTOoJE{K>-)hdvJngW(@c%ej=)HIyu+=`jV3@>y@e-jFV2&UMQy1&c@&pkQi5H{(j`pYW`qVs(Z0N$D$53RUBK5d81GOG$?!zj5ScA_?4001zHYJQq1=v(HB)<D*jvV(<tRQsDrZpg@;2<I_5t`fqC^A^c=K}jK)f|W*hnA}-|EH0<);b*6<W9@=CAOK(o@|Rcgs8A6*K8@1s<a$(gG8jaEke8(CV`E!4dzIm#$yS4Q|BbYM<Jaq~fki%C$v-+>#%g5H)U=ytA5uSd9N<xfLzg2^)HpcrfUQH43;`S?MZ5$=!QEbCXX%!b%T(?jTCMAx;m83~)b)uBN#U3(9FqFa3Vkiz9^)AE+q>aR}gOtpqXf&IgsIwSc8VbUqS-r}i5;qz#Q;!8)jUn&8tTmXNTdJpR5a^6yeqwZ8i@U(yT61DGgngRqw}o}hkFDIw)p8p!UDq_??ifCi`X(LAoharnS^Y(bX<hIeSNk~m{WqY_p|Bmgl;xpAtUFckKyGxrG+%UG97VJHVTdoksFZN^pf*(sVVJVN~b>cEDC8O5dt*1s=zMWaN)o78f;OgssUn&|*bNK}3hN4!JYg-3oFEe(U_$ggCSy2OL7B5iNZquWM@9Z+Y$W&@foa2(q1TTsNGQ!n2Rn*-RaPZdYgHmj5wEizzpOC!35^qDrTIi)g?T2`fp5d*Om*#;2p$l5lhqSiP&oz6#9v6MdW!&GT9QwIe_bFqqum2)zy3iZJvaXy0NtqA*1Fc;sMQ?#xc0I?YjqOZ{ZMYXYX*TY=?4Q5!xy!&96$1kV&VE4T74h)!`2fU3Ak#-Hs5uZr1k+N0f3kZ9l&nI1!)4{(ft_^>L<l6yaA}pDN#3UED01ybLebAE%<SVC-w`GX;gieFYeZYNMs)}dR_y8lmc1Z=jK?k)z0d+xUk_V71IVy%gS#=?co*{YU^1%S2CMI|is|wz;kDr*&97@J2fS~U;XAnx8x_`wXa>k)fAFOwrteJ0JFv~<88RFk*dX3kcdM6qQNx`{|m->-*+(f3@UA+fzrX`8wBq9ZGCMO1%lkXFP+-}S=Fq%%;5eDzYF7Ux=Et`~lN})mWDeKDCXrS}O^Z#)T=u8BCS*e65vLsX)oaFb|sR~45Wz4Xo#d{)r6o=PJND?{wL{wn`f#x7=nBbVe37>Qc@z!B3f-YYMtqO?Lg~n~5)6hkIE!xB#jlw;tDtdx64;e-Qewe~+!|@;@MV0`j?!}@DR-(0N8x^tuvbK<UNg!uxuL&6_d~wpQ18`&v#Bp8as;wd7MXltz>l-yNlI&G{S?;s_vq&*AJSkQ=Ke!-*kd%G@t8+os+Xp_#SCE#ZmI^Cg<7{zWYbmfwoYos~wed2Mmp<OwzU*P12_-YiHcT_ohkN;~ue+8sYp`1hS_Kd~02aO&_O&VAkhJhx2QMkZsN%$Ig*eH{$f4<u!M)ul6sPH%M&#4m2@0Xb!0vpR3+qz?W{F<JV8aExUiuZZj#{2s@b|NNLEQ^7&<g-vkBp1>srn7}(~FDK(OY`9-XedgsrLmP`GWxQcQSj>I}y)+Mg%mW*CX0QLtfv$m~khyMy|4TQPaj~jylm(6zk6mT4LGH7EnARe5u&Ywv5nISPe`5v=QilJ2gQEk{mnVn^joPwcDT|(BD%iK`-=PqTESF9z>MF_->gWT!}+1LOdo_7!_iiCNyHVY-`l0#j7N7%KzT&n--CpQ!>nakI_M~>X4e$S>#mKq>D2r`1WO2+^n9UY(X@>%Lo~;i@|A7L@4H%3SkNt@t|v+TI1&ldZagF`W-7q+7&;z?Kf@ynlgH?fc05<o$d%^TTG20c<&e+PB&&D3OLVy{I;@}>$aGeKM`7GNmVq(dRE$lPq964z~}gZ3Wr(>z(3zK4$@|WZ{MlVaDf|gu$EZBM_O{y451brUgtNM=Zjn!8bE&NWIdB=Fxv3Q-=@h{kZyk{<1oiKYCViJV%3xVpo8wD;dd1_!M=Sf0Z?s#fv*h$a>H4z>7l_-`vYB&p;xgRu<_StG((c%?OW7lC#KCNq9iaDh>PuT*v#2PewEZ^-hpI@PUdcI^tyF@R6}+|L9qX1-9gPUV_Ou&wvBmXbdA^O>OieXo}GYj5PIgW@PH{~p}~21Ne_((ThQ}1wYA97ppb=6;jSCpSTl>9#_yysi+|LO3<TVYKtJfG{HnbBDP`JrxnH10m*mi3J2LSKzY{IUnnOx9W$?Ed1i9lZW72a<9p5*=ZP+z(hU!p3HW_w(1^&OPBsx%bj;;E$f+N&{5;}!rGj%cNz6<{*L-!R5ziE+H$Mp7nzwy4C8ii2s`@b#xKBJRE1C+Stk~k)ro+y$&diAg!)ronqtmVsZX_&@MSE^8IpE%Ho;^=K>EmOMgDS5feK}?V_Q#N>SKpXAVOd@6z4K_F_nxZ;L8F0lJ6qa|2riD`7wqQFj%N{)q>dIkgq4v(M4C3jg@WB4_<NwszY^V-`+73~$G0G9a*sep|S3BzviF-8Ca&pm@(a*GO3$1w(H%QGgy)^`%Or3WT*SDcs#0NwoQsmskm<zDU$0sU#Ru0M$xxga>zksL^+CW-ZB2Com_Z5RC&9Ty6tVx{3iWE^fOQ8y=7BdBk2$K1gn{LJtWuW<|lsX$XukQU^Wq%=PcfMYk>M0Vf0^8ipFe6p+-=oi1#tSBMAdXb?;7{){<vY#8N;;}sc}UV6FI{PlPm7^**yCQRpJ+P<zf_xRyYQ4$=D0^#4Tw;rXg75+yKuVsqt@9(3*Nc*N7R*UtN&Ojj0Pkq)Pk5ro!rg$8E(aIlk8j<H^0DnGn0dT+8OER^Fy~gOl^dc5l=FbtoSMfAuF>J6_kz5ojKM^zi0M^^MHUw?0-~&s(N2;qYWvoi6_}+oN|*JI8?)d#+;FFj}At~X|i~JCi2tBglV>?yGS}-d^jrs<sRLS#poUfjl<;jwlMBcpW!ne<ZX&$Db@n*`O#Z(jj_!2sX$~fap758gF`S@@G_eq=PpE64cW!IMB4x)V^RhR@5n;BE)eO?zCAFS_PdBrxF2ct3dco53uB!LAJ}n5aV{s~Ck_;fE0A%=1E__9L`;S8DQ5_%n$kR}v+P#!23ExTRTOfSA_$}S(-#vl>-niO0;Pr*m)jAE`>dnK#fs2R<mO1ak}&&5WJ6K6XUc6}mg_a`03hy$xuOqB^(E#k%@(UQV*$Fq#Q|k4gDr=(lVLLb`SIwi&z*eyd<S<bJS?Q1L=B!C4{q>mZ%V3-li4vjh_Vf>sfqg8pi#UsyuyE@gY)nrFq9#jP)1VvhH^kXx+GBrC)drfH^_gFI!79uz;IHu2Z1tlPebMAbPHK-4;w@MsS0)qsY@_Wan^Kc?RYjvTmxO)_P^1jGix!qGxWM`$xs*%UR#24Jp`5!sez+%<O<tto23)Y*yU_Z?|;p*x?&Onwf4G=%qd7xe5F`5=Lq(P@@M6%i%izk4Uo^1ELR46;RFC8NZU*dQbp9`FmQX$lZVfR=P<G}hRfAK!Ncs^?Htk*;hqM#@&3A||JHJkh_IyCA0l4M+aHEJ5h0W3kwN1|JB2(<Pwb}!$XNY0afLd|90<rV7Oz9a&VOLKfQ6p;vuL*|S2=<oi8)7d?ftO*gPbX`P$w&ak_;ls2l|+cn!1K5>@lM=p0*coxH4ruLWuUm`=dBG)ZD>z6<F-ThfJN{jbR}cg;i*fO0u6Txf$y+vj~%pK;teMij*X=hF!fTJI*uv@9b=K;9p;jxKyDN2Jkrx@zG2I8YE6gE;>kU4yr08FNG{3LUdXaA1ywtjE_{zS|S8w=5G8Xc*1G>`AD;V5J;nafBTD6xzH766)M5ODp)i#aL9s<JuqnBsEpxx*^tU}x4jy?Seu)&y6Ih9-zJ2TcFc6R?=mqQuAlm;->b370F+lVISDwZFm7E+y=9$A35Aa2t*}v+DWasCQ^IhWktBbyWU6V3pnL#QF=lYa1wwH{gAE}(+EQrsSlm%Gh7MrI!qp?Dpk>*8tT0(#w<eupNWfxnq&TtE3D%QhH#c|?!|6LZXJWvn>}`wiJRJOE1gtMIv@IGTY?uV^6?Q)LQy{|B>@`R<>S{^_+>7^K^`Gmzq8g22CbI(Yf3f!`;K!loF;pUa0pilBjsX-73)iSd9#<3lKu;jZI2>b~SI&p7sRCJElU<5maTvJoZ#4l2kjOC#>r&BpkZoA_eH0KhNXVd!XAegHlu1CWs1pJ~{q{0ZsJMe&5WoPRBQ6XuY**pS%TD$L+76nDs6$!Lx?+TnZ<;h0qt-~lSaOGu6~{1eSA;A4;|?=Fy2q^>8*0Teq_cQFwxEdI?8xL(5UF`66S;PmC~D~7x$KY+&Wf%08d;ii;n7h*c|j{TtjLgNptuO-c{UB(<=CGdF_HSo&beQwHvc)~p?fKrUsv#|g_WW#4fsU8a?e9{=-gdxEdgA=KEWwatp&+UfJvb0d{z=SF)T-Yt-L~*J`^H0`XiCGNbc&Y2!+$?x|MF;ojs!$R*pahv2eyoQrfY*kg--Gn?n7i1<}C<(i7{H9Nx}GbM_AkxcyulAou3btyA(TD0r6vb#dhQ!#3?`x*`7q*o6{hnr(mDSuz>HiSM=VMqaW)I*8{nR<8=JezEAczPTJ&d8fIx6Jr9H@Cr{LkqKq}A~?HO#$BwDZ$;D>w*RMsVE+9=^6(&95L>VjKc|+?-DI}^Ou&r?9hBtuP{uWge$W}gonBZD$Du1KOn;XP&8RR5j<WGR^JsiXrR2OvZe@NsdCs3w>yG;><w+dGuKf{-#G-1$*~Zhxw^g;)kDrMLp{GvgFwa}Mpc+Ue?t=Q31HVZc<Yn}vPkOtsKh7Zja~b{3M31?4{LRHxTS*IHt8G(j{ZB8}KQ(t5m$7?;(}SFuE58ko5Y{oO_WI`D9N@*>+`swKRX>GuaE(Hw5sOb1RJG!}5d~6Tmf)yoT9?FiLA6Hr;<`ke?Lz_)DzlB<b;=+`EtBhM_~djc<TJZE6h{dKCV`Z2H1t|M)B7T&9+uYRhUes$RUvlTD)Vy|TY7>`h0Ry<cAO#-^&lNh(ypw4h)mVexGguvBFX<cLaIp8{p>jMwQgoeiP%3FYA-+8x^?QipG5M{01EvOvY^Uw^9*yfWYa3=AWqfNL5>vbaiQ}TC4Un!;(68QchFR{JMasP#dEQf3$=w(Gy$BWWFFz(L1!RgZm!cB3#(&59+NBob53#Rpznb_LE0h)`wRw%9+-vsGexi1QAe}jS#8b?;m4hP_aho!nz+wd$bcTaIbN+tqKFWdgG3p4e>MA_&T#(4OzS}8ATt68`=!DD1vQn9??Xcl;Y2bVASB}+59A_vaW9J4#tiU<Xy&uA*v;FH=z3;w251sX-Vu0jPpRyU0W2_bDzk0B+GfcrmjNf$CNk67>Be!Slu8z+d}N|QEc0RTfI28UK#SgdnO<bg_(^F&Umd`mvox(KFLMayrCE=B2kkLvl&!x+$f{;hp6L-8AjkP%Nl-w?-C`NS0XGBCW38jD>Qu<#-UZXi3#v>;C}-vD*vF5Ff<l{#`HOj;o>%A0kj<BRrqpTFUFL`xNFhLIMIFcubnOeV0qVSQon*Q(x_;@-=7xsV*0?#a;o-H^7W9xx+rrF8$~ZhuqI?i#!OJ}Afi~wRE)~CzH~vMHU`*DZhF=&Ou}N&BdW0_?5o)l@)0N+tCvSIXQf3cmw@W`LE^6N1;Ce*e3jUWiV&LXqX!|c6A}O{HJ_X7~`*(OIJ7BK~V7LVaG+i>r3~I=EfIdnRtumBo(r}96-4p81@m8J0YRag8xWc{umd%&8@zn7OrLgu6IfHstJmCkN|3ey^Fxfsj-TkPE<q?jbac+9t6+a+K7XYs4lJ}u;kojwp@x~>2bJHhz+M)PU`5F!LrP9FEekS1qgzEW#G)f*ESL}`w!)XI;+<%e4p*0demgSNxew$EZoQMX;#39fTt(d`04av}{V{r+w!35=N#!s6+Y8NK@7aE0H6m;OZbh4Jg^rX4|0syfXPx^nV^6e<da1Y1&dZ>hn2K6CzC@V2I3DZ%`M6t^T(;OWXY@er`s3=rZ0~?v~;N&@A(PLyZ$vO%35k)?7`u8(zaR=b&yVS7;b(wki(^Wf<dY!n?;ay_{&uo14Se368)hqquQZ_uLKI|VK;-X-2HLyCz2zg3Z1(w_5aa2L&(3pYauoF=a5SO2<KsI&{bL4n{zM+t1UN{Se18<C5rnzR^w6BGs{)u4O0<QfIw)4julnc(DftcQ-NNjg+F_etPcT>?{#RDL}>7-iHm?DrX(%50lrGclFL&4(ifG~))CUZh+xupbGGvMgDhXI)=p<CTMd2N|OG(~L8c_K7}Vp)vuiT_Pjb~0YnE8m?=HzdlVn~T0z@NceANvTJqvshv!j-)^JgtX0mU_R5V<_!AC`3v5g^WCb3U@(0Ys|q2r+`w>$LlM;#zw~4`AC2M1mO_P;A@q3%uGEc`Dh4BOO7n~rsZ1|hdfePW;wh3g6cH-da`qYSD63@YGXy6hWz3Qw40gT7G$`$f1&m^`bl{f)Qu)?4NHcaLhPla#evn*SJ$T`zS(OH%OOp`f*Ml@BP>UllKzE9HCr6KN736~J-NorCw=-4BYySi^?RVsQ&W(dKNi+0}1XXs7=JASGZw+e4G;3HljN_n)5YEZaHRvKx4bHf}M4%!B5B09Q0F{AG!GX#InI-u_1&@Hhw{8To`aYmjo8TxLLn<eM?zod;yfelTbyF(0Rzi)TFB~kS!8i$<n%A>#ZF{H(4GY&Cy{{)OUpFPeNeNAG(ZYoZs$siQ)+M2(4goP;!}vk|v`=FU>Z#+_e}lDQYgxBWdalTGSD|22MF73zmr~?$`cII8H!gXP8xZ%Pp)i9Qsk{b5Z=6O31SYUI<FOpP6qJKoVzETAxct!_Z#o|FlC%=0Vesbi#xUy`W<hcy)X|X&npDVyU;9XMl0(sc-I8JwN3Uc}``9zzM&F^tZQev!Kcup_4_SoWy6UC<L8QW7<buUBZsFL-m!|2hWzhBRF7nm3B~hyvy(f62ZbRjW3r@5FnbXo2B26)`UE1hU(4s#p@c>m|jpgcQg!2k7Rbm#JxhIMwYUB1a|IiG0E3JFL*rk=??)5TzVj7ij_y!B%uCK?`a%PJo?AR;<zL-|3MY$AQ)x<0f!|5F-oc1yj7#(|mx|f@p=MaKP1lLa~u;p+H#>U?CaJZRAz>uRo14GtU7=auqdTcIvV+)wW0vhtSpYp`v({IDd=2SwnzmCm9#&zFgy$Rb4>ef8-gqao8v~WOVVWgVEbU=J&0ul(<Kf-7}FV2q+hbdX8t)ZR3`_kb#7_IJ|?+11b%mVrYbN-+K(h&+m6-X+!O?QuypojofiYZ)Rs1=l#x0Eod9@uA?Py%{Mj;-aN)j9(%8jJc&Dpk@jc$3wPc@&4yF(|xr@fGS%8@5g$bFN`=U4#;%Abka&fllXdENs!bZ`*8=AiUPYz0B$fGB^>%EbhIiQ|<^7#}`^SVIqocgXb3|L*H5JtDW6_a4>#lJk%kkHaTd{N$%Ud>F&~?U~||QribUbB*y(<Z>SQ_6`rRzD=G{#)>(JO7QfnOPz(`|D^iLh15nHRCf}pcni_c$I1+IUwtklbn2VOwzq&5VApE<eNL+U>ky$VNN@IL0WAMD>gV3;nXTvF6KSpSwSfh{E%Tm+2HTrM!cYWyA$!@1W9tgb%K_6P2>7mjjv-?o+p@IPTNl4^Yf**jWwF*=Rz(3(k#(n;^m%_!_>K|$*r{h$JcGd#W9f26re0Zsxiig&OXrQeg-e&Uv*E|Re+dTXB&i?Ayk?!Ja;At6NmL~|c%Uu|>+{Roixe$?2zaeh?LGUqKQVvifN)9}7O@l{a-45h&=7aQmy8x<d5ATu`_H>ece&`I;k!c-#6V*W?BJZ!$YLturKW+OXp;zNVNJsyxmLvNk{f}F@Y#1$$YeZ1c-*jX+e-UrF=f1Qy_ytj!=-a~lm=urzvJosLlJpU)Rrn;?pafuHW_r}*T0^RuZ9*l`)rF}Mi<9yrYMQ$6FKe_|Z$1ZV>KD~)f>a(l?eyd*z0kLZbFeVzgoLgBe^%_yI>bM0zVPG_E%+Ce6bnf1Wp5GK^EknAEef20ruaxYg?{vBQ47$W_dj}Hj5C!I@E+MXj4C?sj3w@zQy+X%9Xc`SD$3=?J6IHyE*UfH^!)5I3brda{e=&PIce1lz@h=-?Cu~#KAs?*mSX3%>>z&vF93{sf7T2IM6Uw$_SVkCKwnBE3r9w#B93`D;_uHI{a@C?woKpoDIXVr`!zzr7{p^!o8x*R3~Y*B^Ia^Jep%>(ZCS~XQq2M<h!?@jYGou^&I_tTq@ZDAP+6`a@04Yw2%-NqQuPJhr>mxuqamZw1RJn*3+c$j!WRt3AfSKDYx(Em0nJw@Sa&4g?!^dp^*R_yN|SSo9ZAzp(Z4xK=i}s4_~K%H*NO>n#`^|%1s9$GB|=1La@0So0ROPTY-oY+WXtC|v!S$IKW5fE?O9_e4B;%hUPquq+f?1EqbF#HfU&XG1v0K7Q1+B1$IkP!u2P`~d0TOk9Y{2}W^?suW)|@r4}rkP^aPyY+c7urfl#_A<^yLHhLOo`Juis_w*lqNiXB7vzR!od6Q40-6IkZO7%@-eukoxF23F*>8u%0e35`J4EyN_VOd0}--V-E;B+h_p5|oGfaz&jE)6XcOaAy(<X%Kxa0Gcb5O!b}^Sj_Nm3`+_ouuDPh4D^C2qqLMI08|Ydl_9-eiG9MaK5()w#<<Sim<wWe)~-D5n9jXI;YosrMru*nwb&MTCnDkoqzZ)VS1;snuROj`Mn-QN|Gv*niis6U8shXsyoI#gqf;tDJ;-1);c2Lxj-FXflsy`~%kk4IJNjVyqF8XAYZ`rbur5Bj=(_>s3QdAR=lyBH^AGu8LAz(>szs)j^~o2YAi6u9(ou)_Vk3QT1svIS(3vokKyI=)LocEKZ`dPM$p{I3`Y3Vyc*-+K0%rL%9uXS9Ei4YxjPxk9ug{zNNOqa;&H#@XmC7j%bbe%{Uv_#5u^KlDtNIG}3LziEJw+D+08n6t{tWC^?$tqHjBt89&S+=v+{-=;*)>gn!jj^369sCnG|Hmcv}{2tOfl%=1><XW^QRUkfTnn;l1JNlyS>Xst@D?~_Da$(RVzbkB-j|G@JsX0)3OfX27|gK!-qo#<?$|tpa`=(*fyx7&C^r^ab#;2)!HeX^69Msvxr3+3Vaur0B)@jAf->$Ku(L)^m;kU>s*aCXN{DcC2{~|4}m;6232`|mA*@F36{U;f)30*@b;L)G_;8D&!CYV%?U0?Z`fc}PUVoP@n5*L#W*e$HsYTLxO(d3ru#d?BH-3}&Ql6pwXLP#AW@+HuYZA{n?vGXcrJk#4u6HQ$nDGk6<BQp5LmGYf~XD<e@Y(nfikwvNHI{AyQ(SIc)l!tpb@p<+ND8oMY>RPWDvMnZWd-KGLo?2Oz&6tY&tw|X^;oYT<mW_9_=2~s^S7rg{C6DsMWU(BT^t`miMp@I>Jm%JtYxV$}=p#4Cw>vcc`uW!zU$SFWEze>v7;W*oW!8ho9J&FoVZDbl~K6RIRRsDTGLm`5uVqI+BXDZ)&4>bx1JOQ=*&VaP;8=)3k!lqX$q9;$tRykaf@CLP?HQrj47|wmkcBH1;nBKc}LJdI&!RtfFkcyxgO=G>r1$Li<JW!O@Op>N6yRzXXH?Y=V#(o(E`7_RrnyWesBbGuElY%Kenm-4?!a%Cbv3fgX~89|hiSNsTJAG<EXPTOB38=C^#Xy}t=|dk^<gWC$5P-zwx&ks4E^Y6qS6OxAO*Io8PVILBj~n#XoeiFZ4hBU@D(?r^LQaJT1?&9)eqR&^xOcFLF($!2X)rl=A8D`J%F`=HbsqoeY#^+Ij$s4o{?zA4%0^;Q$#RXG@D9Y=a<9(6u8UBHM>3(w$kO)Cy&?hkKm_rz*iT*tSSSKD(7k4(sF-wI%<Qo0k4o)e9$Ha|oK^%aOeRYza!B~uTv_`vmhmYS+T_(GFDqRqD+F?Xr6d;`Q1oqdkzUTV$Vb!U8spw7m57-$jKtOsYP#q^Sk(FZ&u#<rr{rc5kcBTLvAO%;694VDR2)f8PcIY<}|-sjdc#o*j=7<|BKvnG<rj&*UdgFY90olZv?)KLz=twlL1`(*5q(baVSzUT;)Ez3lhK3TZzq3;{9qQI-h`J&`ryVC9mg8{{Vtk3M<lD>>{^Bj+wN&NRNMTjQ|i{k{`w@vapEC=|k>ASW5Z6rPC88O`?o*?`sfG&srcZp#^vx7O^v1Jtr##mQ<(f@k`tLnEb5v@y}U~IMRN_m*4uu+UBu+k4x3)Pi>Mgo_b1tGjR8}mj&>Qv6a8HEj-!@Lk?#l?18=7g!qHnwnPytKdvKoi`de?OWo2TyVpU$M6{0rfk~?jFLX+&z5{X?JGQN~v^23H2;WUwE#!DNN<pRO$3H$=E=i{ikiNq2|>UAsJ*4@Nm)IiDt$%HtT<TM8+3>oxfEc^G*SWX5rW1z&dk;LdA(mqRVM`>ard}sG~9so;)u8(`XmD83W_#Cmm>FT77t0$Q_ohar~+N<@tabp{aif$=w53zICHG54sjV^UujF8{(y6^^bIV@itz&EM_H=g&;;L77-VTyz-=>zMdmj4;ch8w9w%oac0l_tp+RHENSaTev0_enV}cmu%L@wqK<aOHEdtk<{MRf&6pDuuOu-;jNh*y2__LbA=eEsX&%#PBaeQL75WYu@rIBG5B<2@XonUos<((%MK5?1TooE{x-R-eqiNSb(w<G=L;oxeny|~5OO*tdxhCbs!MLdqGaYzy{~`_(DArc%sa)6Phb55Cs6Jrt+#|$Z((Y*XFP&2D?wU`WX_5F0H)x<K@ao}k5CdxZkwu(kL{X&uIVVMr`UWsjd%SeAxBq^W=yf!<dK6WDa*jchSh`49(YiXRzl1i1hl}q@ft*vbOiMl}EW8TN$af$~S5nv8-31=ZR92x5KgVTGO+SLn*l_2)5T4B+g8L1x+G<L^O4l@tAHjI1c?6JYmb1IKjW>k}ndm?n&|9T#5+ufgq_3!lk1Q1d0^rxeVOzl6o)96bXaxYluJbZ2|L9s&t{WA54stYYT7oUBtbR-lXk93Zf17D4h2EH82ee~5`;z(B>(H1iL0}B~d)TQqlM_8w-M6Q%%T<4D)|P=yMfn}@Mv%}+j)OM?`=}S{zFP+)<O%weF9@u9NZERV=$YpXfi6|@0bNQ~2c`Hs5q_dKt0-9soM*&45vnc)Kx6*=g!-VyJ$(jU?mcF@mnc^xaa06;)Dr)P3DwW`dNLK|Hpf!Hwh%xSXOIm+IpWf!)08$(qq$)y15us8R$8H`UM?tAC3q@_Em(UUXu3M1rNlfH59{k6mdEAdT3PRWf@bYR0K(a7kTnsO8|53T=60GWPD#EpnXzLSpnpo@k}&SEEVR0?{4R?U;kJ~fO8cNf`5drwpxQ|Q|DSIqPI2GI1$H1|hX-do)hS)q`+OHw6-AC!J{8E_H+ZXw1)B=E-)pN!pK}1Y-{-8MyHTeMDPXovvmE3;z3@2$KU|qIJ-5yNB<A>p*SpeIlMZ%7TFoE49As{W(6yPv5xOa(<o`d4;Z;xpX<cg~#(o}s;~qt^KAmq2qM9p=k|6KaHa115*P7K^%w-qfPq0r?r&x+QP`y~3Cqw$vB*MHv1?DCL3O7(+%d+j?wfp8;3GYOpSzuMT25-Q_n4zdWg<c-nTJXkv4eA2|=Rjszh+v<uUYzrQh@%i?NUuE&>B(yI1RRccf*G{umivy>MV>4t&{s!Yn^S$h|47IlcM9G!8Td@9)B5tIaC}U0dha2I_fT^p4{*2|dv&#=!+Wq^BUgBz=wr_w^7ppBp1o1u??vqIr|1MmGItg-WGnSPzlVZD7U<=a9vEW6%Rvby1FfS3(7MpWUlg&E9{KXspl$}%bt}*L<#t&+A*U{nR0OqvksDKC>Gm4lausde=}Fl>eujXX{FIg!5fDflrtH=RY`WrX6LQ8Sk5k?QG^fbcyITBL>4Fn(6<nnPMF~jJSVXz5X1{>{^UTqm8eZV68|E4?{NfwWRH0c?2N{?uT?5&X4)J)zqyepS?k;>X5Q!J4rY#_RjT|QGu$OeAeA2m!WeIjn@?tvxDBy%oDkL8zk*JAr+v(n~4+C>9x@M91{E;=9Ww#eOZI>3EarYN307eHG3HZ}%MW@IqM!DlhUFkDpimwuMu{En!c7zKm7_?J!R(Wv2QxztYklzUIP9cKuu-bn2L}b5U-8tBY?&j=S5+*x?Sw+)()??iQ%!C9=Tp>S6pwJXi8vu&`gAE2Ub1|c0?s5l?#t!)?X?u0_KWnem3%wW38%r2YumBMx^Snm@dxLpyW$#QfBY%@bL<E}&FkX(AqYdLh1(pK^1lj}i&3}&>(nur2?->6X`jjvK=}YGqnf7EEpPh2Q!|wiu^T}_I@uP!al6F5crIY@1m$2#N*FGtgFun)hi_Mh1TXuZ!8}=0G#~Gh9WGVS|WQVgUw|A60cY3thpF<kIoz8!M8r>g*pzk4#)Cw0C85ZjED01}A_oGsZHtqcSA2W6OFrtutH1@ajhdn<|=WqJX?y%n*PC2RENGUr*jJ`K#Y{?Wt$j$A6S^DC0OWAQoj}3zD>=^r-vZPEU<bRUCoi^l`*ktO>-%Z)2^!AtkpmQR18vVZ?ck{b<^vHNi=6Blt=9H8+Gi7$~>6d)|h(a<M7#Aiu3)N-NKBEhEYvm3Z6(|`RQU@JyiSiY}FUfvDS2YP&Z%-PBON8oftF?~}m%+-uK%Y=zS?;YLf*?K^{lD@Rf(1Od&E0La4%LR?&pBQp$&~)=vq~#z{;#K{K5hjm*yjv@fdma185%A&RG?@Cpb>x@!36gGdb`VJXPS&UHH!(9lsRYFz6lh9O@1(P_XXkpQ%%+Cl5~N0L94ZsZO2(?yrU5SR9RLfDYG8ui<61NmE6tn!f8v}F};%fdXziP!ejyobZ`L-1EVc4yn?k38z@$q;Pin3d^vKrwv*EBTPsqQWl!<SK8Z*T8%E+M?KVu0EErFt>eLbo63K^}M(XH2zS^@SG8i>W1&ffuY~&Ce0mDdO7YqQF2Le_<a5VmODE8wQyjyUU5J^Vi66vf9gKTQkhYkptnsKkv>A<=H1%?L?6dH)2-1Ff#j59tdrG%5d?C2dCzPF_Cy%}kQAD>fijurDFPQbV_DvV(M3Ez_~qomX6GJ8AaH`^y$u;BSIoUwnpjC5T-=>1JS`uqo}lrPE|*&9CjP7%H0p@j_^78Q*JLT`T&PF|KQWsH+bf0J^Al+O7yLP(kJQ~Ca#!Z`mM{`98ZlY-JB_#iHP^f`>b(r5gBaIXBG&9CWW`3@n=r8EV-6o4T^!i8ai1P<n--KjH`QGUP2&h7EVhfvD*obvyZJE70XZ@$^w-A<!~GD2QD-~T<@ar$$97Zmr30+irl0}2iq8X7J%roVSHv%l$+(#SmNoRFK{p*!S_-%Ov36wZ!vp;HJWr7*^(kheefbV>Q4{J9kV;9C+TU>cD)%tfW#>bSCdMhP_+u0Z*X+j+Y|(q!v>@>Z0sW2%$}*8N?@E8mZsLS8Ckb5Hr-(|>-H@X-h1PspPQ@<-UTC(qas-(lnjX}gS%|K~*Ac}|8N|H%##3Z+TZk~o(|0zC~gs<oA%D3qS~*tj^a8M8rBskh53Stt_4fv6=WuD!lq7FDtTZecaPST{O6bS-(?T6~al3a&@uG>W?G<FYIYws*D4u)(;x0r9~`At6!?k#y!|X78gJHdIiUcL9?|+UY;3mh*XpD^f2I*4|q$dXy@NLoh+MEC^IBaRCSpFxzT`9hta%+d8jX)Y)ooP3oGoer!=2D=V+b@tBogA{CEY`v8gJhbzL_3gcfOj)>$90)Zq4fgY%1w|j2frXI>W$_sS8)LucEH}}5D7p$<O@I_}oI_urx!2sJ^9~~<G6{kn9AGPBFWvP_|>xBYw`Oqi~o)dgV6ij2g6CE9FsvQjDD1isn^BD<g+!3I_w{vU?cT!xT^}MFX$sEa~X_CS=`FIi&9~&F{98Rkt85)H`fvHlHR4G%3r#gxS1csH2;KTv%uc_%JrGfYO_2lBoixTo=!u*_{n>c7s@?_!(5$YYr8MpO=;waWfXye)#5o+63<UT?>A~aD-v<bujD9p!WLrBs^ijLB#lEXkDo1E>ry-0hd5v@)6YK3=$?P#R%Z+F9m>@3;2q94AAQeC1HeUMlY68{ttLplbfR7&M&OwfQ2Rsq2nFin#QrfCHihRg>JX{p_gPDrMsLxgEKPz4DRCJ%+_VV*a7n@L}>i^`y6u<cT5RMwR4vJ?)-v2Q&%>XKw&u1egpsqRRFZHU^wF>5UPuCg=~-_qxVRij_Jg_jqRB7=sCs#XpMtJO)A<z|c{^<v|K<LVbPV3>{~-9k5|x@j5`t`+0JtP?>|s6!Y`WkjKTmJZ+O=evswA0N95zJAZO`$s|1WHJ?``gD`3Rw5wrorq*bBohXkOU9*M8gn=pDmy!7UY2gU3l3Q(1KiQaI_ZwI9qk5<DNYodeOxFgqiLF^Y0@wOV;ZR&G`535>U20NyrK7%fo|`L$*HiQd`AaUnM~0akpvwfWojs9q)bThksD)!w_6H0frhR*FgwVw+l$yJsKAaDlb%4N>AYKfd=fDFtf2AzzwdMa3{+rD7<>hs4J@ocHXQ>3ST-C?<vkWyz~e&YdrLwDuHo&m8;}X<P}cyvLtu7z=<>DkILO~4Fqwu@jITTT2OY@3V-p<#9~~hyWLzBJ<9XnN=?*tT!@^spr(r=u>SQ`UV|&m61VBEPDBshM%bajO=pci9@i~-%0Wx%-(;MKaaH4F=8KCe!b#uD+!A=w-M$@DL0v$*c*o<B`jPr4Xk|l+)pL0)-&}SA4vXF>E9v56dSqxEVtH@HBpq~wNz3sCQR3ZWhR4Ir(t77pRZ=-uv&AKqjXTlGJ@v+55?s(d1N3eQ0R31?UiTtBZJ}@jAJI7ouAP}g5o|H&x0}0XBRh`9F%|x*3I@@?Q9*@Mywow~N7GV{sZzmhn51bKJshbLQ6CTPje^^#k)b^fbQrk4QW*c^4nkEWSnU(!_l~LB!Iw2M$y=%9<&U@%Q6Aks!KoU`1xL}1`xDX;;8&rquLbJnm5gvYARr4WT+sVM-qnc1pVx^F*p5~cIk?Lul*v#7MYMY=+NFq_kwH=}kjby2?hAnn27II-#YZ_=!EfN+Dq^oL_RkIJVLMm45*bPYs)*6NlnQFd}4H1jP6}mjuEso2Y$b*NC4XWx;Kc7#l>Lr3*ZDNT+t}<Z{wL`U*#0lwemFW`Fcb4@3&CY9A=bzImdll3~+i|TZv?Qucht;TBjow2K6sl;0Le+u7bM11uwV|#?rHdAddtX-%6n2BccAy|N-BgurRQ#xT8&!F{Z)-p5E~QU`T<m`CW4H0}$bh3#v3BqFd(QPJxs2cZ!7jCgx2kf%xU>~3ns=HBH^Mp3N;IME)r@Ftc@`?fVv+b+KKv!UcZ5|Fx^@II0{59W%bF!ZyFR3=O)jZkTwRRq$1AVOk$jkv!&zd%vQNi<-ZV1ruYBvS7f#LIF5RF0dl!@nB@IGvi(NWf94pHwjoC4^MuZ4~Rc$YqimC#?dD!hBsq#JPCZB60-M2lSNtsNU&0RV|cvBK~y6>9C^$H61?-wU);NoBX+S~eUl{D<4P)3~oVE&-f_wA?r#dF$|ar-GJi{INkLQ(0vB{lL?3|7F3DLwnlt%5E1(&WN+ft>c{^VUoqwfkT*yASOG4%ZlRdl2%A4!X(gV08YVHCwJj`tKXk2VM45(%LmU52Yad8dBAVk=HhnCHSJFthy~SAEee{Wa*+GMs^EInm0Hjgt5cZct>C^&Q(U03dd^*mB!L&q-e27F5@zzzhX;16zf&<8PUEqg+;|&Oo}0vMya5@jIf`Rn#SmTi%jto#-7{LHBW>5aX&UFrKC-18Q$?q=^K38nzo%VrXBIN=ODL)G)nS+-}h_8)1?WT7EA@hQJ#$k&d7y!kC03{>)NY5jpY9aTVn_euP1pHh+{ygo~WRU(0nlj%2ZbF+@A}6te#|5mQ~lMKNf!`ACK!(ad_QT{i%>YwIz=UC#34iw0dmCwos!Hgp^8-9iOLsk$U7Poq6s@e*W`KNTH-Vy}!Ey7|rgeN~+G;tkGtRo7v_O!iBm#LKxX}>ZWZrqvl&J*r)bn;;LJ*fK_b!3}@PGq!AsNkZILzI9g`HOWI76WG{5AMar_Qt_9OP9wuyM8D(wDct;XQ9g%p1Bxb)6Wm(*d7Y@2pM-%)!vlcL#Pup-|SJFUqMCP2Ryl8P9Duku--<ZU~ur^H}$ToX$qJ#t_!`>y$M0V9olkwnTV?(NyL}p1)956f?l{vX3ut%w_X)v2jG>*(W%bbPUk!4wyjWSs9Rck`p)N6A!sUt{@vf9TosUHnjG#{GdsA{09W?sNBp~8j+3>GdlIIIQ=70F4HZ1Zlut;z3hO=_ahZ+oy-qUS~4Kp_uwLwekgj9G`x)<&vuX*ZD!eQTi3!lv91db})07F8NcvKAB<5++;=0#Z$?iG=^LMxL;dH$3YfOWf|K2TGFk=?IY|>1QQ+2uYGIF2sHiZdhz{^&r7@P?d@x@s@Z-z&u$!%7RwAdA)D?T#Y<A&*ci+c(+8;Hr)j|Xl~o~vL0noP!f+ueJBKgav{|c8W+vu(Jrlpt{SSS2%##pvC&%OS!W?pI2E+O0}teT^ap3N{Ekjp%^CL9K>8v3OX7U&G`@%PkgS2|+mJtAHQ*#mgBH0Fvcqt&6}_UGq4&ml#7?`Vyo%Qyc8*-(jY0}Y<80nb>6El7y1Rnud{3k!Tm9O%IoV@VxW!9K*^U%CCtS%7UceXEVaNI2eC?l7%DkA5M`SV=7HuIbpkM7pjuganJkKY4tcrGwhf=Q3D0}|4+=mqx8+`-@Sz>XUP4kdAkImpJm<^UG377;4BGF13lz5&;t7KBvxYH3RNKgACv={rDF3+nIv`$>_5v-L|?a>M@o3yK4?NxX%{*+h6q$jeT_krWV*B#-z=$Na=J;O--sGX0G%8^K|X+o^_frE+<+e4<IQ6~wuMC#h!YZY-D`ACCxVl)9`Tb-~NTSrJbGKXa|sJzN^t>>zqs#&dBA`jJ%OIuD>vrJaA(T39`l}lA(KdfXzl8EeQTdkR9GvZ7;O;`~+J7S|l3$fYAZ8DBb<YL2x2_qdHt#yb&+ZqgsM)5-=%0NP)j3Z)0BARo3$TALxMO_OJOBB*9$Wlchi_ld=qK+zMCUpX9vUY!}Z}@3kU7_|~r0<`9yFwxrv?`0mQ!z_i%JOP>zMu%U2r0uNy7Is(w681@4=bZMOh8nusul96Dl7C+c~saXvPddW?YKg{TvfY76)vsW+6F64g(9{^EQ^RWB+}12bh!tegizJZ5%Q>^kO&8I*Nr+g@t`D;hHaHf1>{kIH0*^*qb?2;s(L&Lxj>Z2VnYG3)~KYn$t{`z0001hfC9rn02mw*$OPhWG#E;fAW$SfR3b{!N)ScVFeMa<K$2k@XOMx!fC4ZuAOi^k08{9K0RIA<>F4d(sjBdVX>VL#BpzWRFunw1huu^l<bxc=;WFm7_c-!zZQwspe%83c70$K)@4$>4T|Rx!QzU%#9F|o)4xey6|D-urz`4rsS{#}f&7K|!@9_->%?I6MgrGYlTIA?uGRe-3>PkisOViA8xqlU59YLSOrVNX*$Cg}N9HLHDLr18yg$dGB*qr^Thbx4Mc@&b=O0>zHtvK-fseUVJ+3TEr3Tf}g1+6l-FouB+9xT}@#&gP<%0Rb`O?M$&zafNkV;PlVb7wADc@n|l<K(RijQ>T2%fh9clpjzOSd7YQRq0i9<V(KdSh5l<MNI0VNaFxW=2QdCN*@TB23xFkCZB6zHV!RB)V(z;)>$_a12e;mJo($MD%cBjgFxj2H;QT_$OfrxPH<z8LOBIUxsW>xP3LW<z02b+s+AkM`-y5tjBeX9r{Zi)HBav2uG>S=)4X02zzjeE67MjM=};X^u6pt3lpmdkQZe~2)kWT$1T6LPX8UMN_{Nds6dpbyQ0McJyF=eD2OY=dWY9S!)mDU_BA53O<yT{B$yg-_Ekoee-nfeQK*gmFjwJTVuaggjBxdvqM}|Yo9kNNa+w2q9<biRE6O69jb-PfzWg&~hvGsdX`FA&b?j*V?D9D#oBpzwb9gXLMh{`06#60<c7U_2ThZp{uG+{NyEfy;tKTwC&C;)a=nG~&VnoE4CD$IuvHT9o<F6(n=6)09SIYXg~;*l@Vv3?E$1ff*GbL3;O(#B$U0ALifDfWNIpidPp@{Mr$9@S8w^k>j{#V*_+Y+Z)VO{6-OsLfM0JM?}`EkF^ygBqh{=Yn}=pVAJPgjC-KAtZ@#5_%(XZwxKs5{CrBguzNt?#G~6VZf_$c}WyV=E+Ts0dsQCXmX|0c*>zE;^GbYjZRHKzz5A~!Xh>hG1G<?e<6Cvy*w7CpuA=bKe#7#-Or8?P=Z8%>c~d}93=d#l7rx`Ox)<<s|p{kOo5LMGoh6xnsej~pm~q-;V5zu8&`W9^8zu+G~vf0lX5UZzncT4WMP-rw#GG;3=A5WzfX$ZcnnyKeLJk?0UHD?;welk9A{sJT4D3Oz8G&m&?0}6UqcJ4tF<;-w00i1edEER9qnitFEMt!D|4Oz?jZF}9|$qc3y($viwn6imX6uot+b4RIFldGB1iEg>93YB(}tQnOv0Slh$al^M}-sSCQ|lx+d8xZLXwksrv*g#A2s1y+;)DuGBoV;%fT<#?FJKb;k~NxRG{2o`gaTT;vknZI~6<S9}WQR5-I>%m6s?gjHmi6>5dexf8?|q2_Aa4xBa2ZiXp{UBvngD;QbO3&aa8RuJ+$qHWoS%QmcL-ws4lj4a|}-)q(#@0K~%QFA@S_K92F(Bvz8k$MvpYlv0iCXFCtz)^(A!ytUyJ3$&ovJ_$aSk?_I-+FgYsrF=c>03+hDv#5KbE`?~uDqN*v9-r(2Pf@^o3M+u4Jt?^hU9O)otC{d``}XQQ(N|2_U5@X$y#Fq<z)<f8*K`F1k_7>_B4L}5#VmD53^m9JYdZPFn1>|9C~~R`!Ef^j*nM&Fy@*QBMCQ2HWs#ADCea1NO(|a>6}W91)G<S;MF>!#ABPH5gClYjUYm9ENd#|}hh%Oi_dedNujc8WB8cMOVq%KPip~bzL5lY%p8zM#zQk9ny&PcCg&e_LdbA&1HFy~IT>cJ+?&anNj;Q;kc<UMy&~H-z3=SeD?#d7BRAL<*kP#PSc{MAb&Mo#<wfh<O6~9UlzXN9MMro7VNrKlVz&-HzLy(U(_zNY%A%M4E0iePT+E6-R8){UF<>MOz7=zUoS*2RiGfXgnCN_lu<$h~`5(y9a7Az+kPBzv^0r)6HTEt!VAGxWq*G%NJb5%cP*m*uC@&YYqG(VTz<(s0)?EzjZOv7J07j0Q|1s+Y}f_wj1w&fq`)AGaFWM@H+S}G(|3SD)1L|*sn_`+2pv_At(tttq_J2(xDF+spyJ$c$-PqiiyA^FuqT-*sDoYw2q!_I}4yo51opQ3Y<afEHHBAF(WeWO7s7SJP>W0a?rK=01A_U4`Z&U=WQa$v~E{nlO$+rG@1sk8J7loTWXrdS`zigIghnujIq+GnoZ1}5&0(QauIkbq`7gHcTZ8Ik`O?5S3a6f->`_0cm>*(+3mj=z}!o46KIL59js$RK;T5c2^7J_jmv9K#~oUF7tCYq9$aJFnyBYYlZqtqkm>iM|t@^Ojh*5lh=qxb512t5<?P324X~rcgM;&qC$dLhvgnYk>BI2N9UmX77<~$zw*~_=`uvQ}T&AdlFdVdF2d={|5mMS=hiOpfG6Bm9WNcAB3O#Zpbn&r^Mhq)9^oFVT0!;NZOuftG@<z#eNKq_#;4S@Jw)8fSBu@cdVS8)M?T)pO~zLAOJnPL2TI(!mQfyyVG#Oy6n?c!@I}|uQgF2?ocQkUqzs-{f%<LtBIB0AqFvDsrk-fIk*nS_{s*f4shZI@$g)+fEt3N-4Gqpxh+K>ARmbLv5lPNYl6B@D0KTC=PkY(LGZi3g5+;TKGJDeZmdz4tTy9;J5s5};MPK)OvZ0%m!F_(1w;OZzW1UO+3Cn?I1RN4(D{QD*KAr{q*gPwY0gihLJv8^tX4f4--4y99wVp;IK$<?<n5h9mmMgLg62rGZ4hhb`N`wCdsf8;7*&WJw7QanSqz>_WmdlrwAP<N)*0Tw-_`#%<Wyky^0&b_PI!w(pCONB^<~ak%D5Q+CV0pwdAcE)IjB7T{m}!m`TOTRBM%?cl}CI{rL?(Gtw*Q*lv;9sKs<n6;c^+y%LSI&w2IWlqv?7+DD#0kG#Ws6S`^bvvIzh8Uu@BXzod%X23m0cy02RA3sS93HbY^oqg*DJ%)l3_Ad&J}d8kiK2|uz(8^?1lf)rSCB}FY_#foxU6FF+xAb1L*O_e(_G5TqW2))0kNvCA~$Po_0h$RD_95pA-(V=+^gS32dzo~2ukw?fPOs&c!-zUQQF5O_9*Smn_36(I3g_1IKQ)d8XqFouv8;?T5xZ7caybo44Jk-%sNI9_+0$i}-cGCifluQ{J(t+0JTcKcU^JXDt_ec|_Se3V-I0wS501HKpA}jXvE(B3J{Tm<?RxV2OQ){|)XLPIR9AlYKf2;aA%D9rT#YwM;C3}xs+?%w!5rt#&HiG>zp;<{tSPs&r2h^M^??Reb*b~BcEr~uK0Zt?695ROxR@2jcPD$KZ7dM9Y5UlyY(Ljcjy11mt9F$}Rj<OV`;2`mkXa;JVSD`peLY#nf?R(cA=|N5ot`cmeN(K4DA63GOJwnoI=nKLyAc9=O%~X#`xWd4}Da+s5oJZ92F}Ng(cU$o|9)y1+q7GYOyHF*x9+ENnDWv`zuuROwha5a_t<rcPyTgN!9}crZU3&bt<=-rqc6@T&V0b)o0(QZ@<&?mB#9S&9vFB&VVo0Jt*-UTf6%S3@=^OM>*JE>xY7@FsHJk0dR{Vak7|Ijckimz%VFRJ(i%)bfHYZmj1vJQ&_e6&j@ano}ok$C9s>=S(;P3Dmt6GBeCMo9z4kY@p8sJJfdD72mbp?VuMOy7q`YT+}c8r73kPRd<22qE%+P$^9CLx38gUbfOrosWjq>8K0DbDW0#>P|dEXjD={Vsyk*nQlfrzPXX?2U94r^!gz^xxpS_MAWw>OEqRx<>zP)6iA#XbQx(ab0d3lJnF?CGdJiuu<F|3@2;GP&}2Zcy47Y(I_^#o?l)JIh=$JKtdp3gYiNY?1SUfwhgWe44iwpw4;B3ncy{Ck#5KNzQ%8w<6*7y>^(mWfs#Z)nDbol<IAMteYiu=$JhcfP`Mb~>aW7uJuM7Y>oZ*Q6rAJ^r4rfMO3Kormh;3ic3pWal6F;5Af(hG5VMd=nWhfn?Nc^N&tmtS9m+?}suS%dwPU(gfMTGKh2wn%e+}Yx6m3p+)^|4UUN$jfsU`)Ly7(7?L+vRy_bU^Nrtp&26FUaP-+B=7YLw>M>lrs7><brxf4=wKq-`ZO-p85Jw5RKF4JCPg(uogZcVhr&o{f_e`|mX(DM*K{WrE}LO3|RMb!P4??H<a>6`dj1A*KKE(di46h;n;gZC~^q&z<gfc%L#+fMXUvNJ_!oAgB~2WldzXNj;Eh`2-R`23hV2Oz2sW3(>I^0m<H$PeFjtm@A;Qj&OP2mJQ?-<Q4#U>b1}~S0$tfoU0CA;lZ4>r-ytq%d`Z;_$Nh>5N|!v2kkE_gW8ttY!zC_{&bR`Z3Srr+`{MwKr0QnoZUD(_Mv|5#0jg7nOef^W?K3a$_a)C@QMan4hOLgCZPs%$lqz9^<LS%>_{RuJUUSDWhX1V0(P_i1x6sZbXZJs0~ncSg@A{k21Y5GO_Wnvh%BZe-HZR$H=e4f$Wj;mdnr=pQ>Kk8&uLrHlXZ|S8mvtqA+$pP=8o{AVld>}y{i_Vhi}>Ba?n9M19=*P-p4IoW#93o8VJW)MXOY%WA73&lFvT50^y`O0B3fjeVbLxRb(S#;D2=zm;{;!s(|_6##PftK0-O3c>7<vATz7WmX*`JVAQX1O`vhL$$B!X-Nr}H9#i>fdJSJmb8NJo``JWoT0Ee{m5Eup8Vq0~h2wVt=YaLlKJni2(0NWIwlTRCA-+8yjQ_SwCr^>9dErBy9NX@-9#9^Cl34heNO}x17(6I}43^_{Q;6`Vf{(i=iK_mj*vVDX3OI<uxIur>$K$B}kU?l*%)`DbGP4qWy|UwjmtGba1^C44ZlI40mOv)=-e2Y83{+K(00U1=u%IdFyhFZ8m4xm*=?NqeeNHw8Wp1No?k&*3rBg8P?uUj)n*}$T?iAj=c>ad!-DCtM&P9}7ri5wo`Y(e?yw9ldl{}Q}bTsFObz5oo+fY`u-?*-^)S*BO9IbUlw(1@&h~aPfwrYU)R2vC6g<KZbBOB|lk9}mbgT0x$#9qYdP9MZCjcTxS{L)O+$}WN=M#QgnF;<2qB<2w-UUp^9!ZmkFrIMIKEB?JIwH8F=z&_*^kGG0@pw0Z;e7PKcWpaya0C1Z`lhsi@S%XDlOwLCYGJ;na(Wi$IvmiU-ZZ2X5Zx^w2qt*Xi>T@?L|5|DKbwK5Ao_f>m&ZgPT?<rH(>K==B$yG9J7TNa+5Bi^kW`n>$rlse|S=uIrh>E32`-1sTk)Njy!7k}Ai+7&%2;8}17ZJl55HwL&W9-rw<Ab|yJGNLdM0E)nZ+$NU<-I2aId2o{U-U^A;dJ5;rY|_lG2iHvr5^`7xmCB}9Yo#-nsyRr0B#9%$iH@>FC{wKvVU-Kuz^vQ1Sq@R0IsQnt3+RUs)a_sPJ<5EBzZc~-b04GL(mxE7`4vC3l~Di>o3|fvCLZpTkS;i`6oGE7#V2FQNMkg`Eq4JPd}iuC5`wRL}!WhgZ3phau(P+kxb`rg!Gykz|F;?De%s|)4F8%WWf^&Po=0;G2{YRZG1P^T#|d<q6p{eN)p^(UokE;gSNSq(qSLcRR(O)LVPA?H;89B{YO6m(lmHfq)>LWL5c+0v%Ji@uBVoYM1{5U1r(OJ4uEVVTym9aR=e9ckYr<*WRUIA=eE`g>S?|$CKyd*+A&JeM<a!()Wx<Xq(=jQrB1~r-D24?UbAzbA$YjpRM>D5x~zF4>8{~YyxQ?lawr}IgWOt)1Cv9u7R~|qLJ4vlyFrsj%!4_+F5OR<m2M7E{WX$J;r)`AvVOOP=oK{)|Gq-Fy)PYpSD@T4z;p_P@}!C`%lj)jwAY=`4)D8YeM7&h{S>DmdIWJ>eIAiZ5@AV;>Pt30J{D!}#H}iWj8k7lL+e>KD}iQ!oqE_e_r*byQllz}g(WScrl7HGj^I~MJSCggU^JyQU$_K_4ddqT>jpr?c(9@u(!?yAR?ygp+F+?_oaTHg#l~s9Y5Z@PM6-V{3p<VB;ARHk4*gR-W;7o33Y=zIO_bbsusGp>5?=gT;M7=6vZA^`;8YR&%z#svVR8Eq93^Y(pe$T7h0{7ELK7LhW>{X}hBR+Bgys~6-wimUQ^48-6?K{8MDYi^65hC1X^0iB^`f*X-53*lXdUTr7v;f*rNY<jXYbF$!L$CIXQVYboK9Ca4eSXe^#PsBG{hF5?yskDM$gA=?~2R7d21;^imHD%;F`CQWsOFl<PDC4d;jyMvUD?1RYr;DO&U8IbRzVCJGfU<V2W%hblwjwNC%Mhi@}8QI9*=987L;u;?|R#p-IG;%J%|5$M8!gH*{gR0BZ?O&#n|Et6?|iVl|>??IxRnAwd$)cE0JB@VXh5Vr*zm%oY$cjdne)RKS0u5dwkA8LD3VQoAPuG_6xVD$m=zj18!@l#AGWq}6mE9jwx7_~opE+aI}sK==R1_eWndF&W199E;lObzv2&^B*WnS>4IW9;!4jK)FVSIoX0Np>)u}f0t;cQPDAAQJ6IOr5>ML?d8^IwYtTWqkvB?WZ?q-pSpr=BKdVaoGf)Nt-qTAL#r$w(B#ir!?I0kYm;s>LRhimB-zoqewzGXfk97L)&Z|v&seDQn+F38?P<(&341Ufz#GwL8#L_8MAfFS4|2yu(X%!58pN*}IJ=3kL}|ir4KzNNWB+91;a&=0TtF#7!cGnDsWcfW^BHs4WltA~unyaNu2J2Sgt!o<OzNL66*jB~RlYq$qnJtJfB6E3Q(Ya71oVN_MU}P8L)(RT<1nxaKpEuIHbPwTP<|S)n-T!yi(%jwP8`Q3u%gC<e^!nKKq}bam4Ur~f@57<r;Ft!+h5*()UpZQdfmzk9j?4+r=8%~dN#k4SYAjb$#fzwH{dFgF$5qYr@VMTrZg!fV1*e5*lhl3T^^c~d9I3k#GA44StuNUoanw5`5)Uw=o3ntU5d~vrzfcB>rCb$PJ>o-w}aI1fGiKlOp!yBEqHx)z>cU`)@)j4FARtd-W@@tvMsZYmoLZ?y`0$F;sWSFM2!}SSWbT@$W*-0LvV?~3`!J|pvDW+`iPbDal2-){?j=I;e`Buhw3rlV-vXPr{4yv#al~{HLF9Xzp{$M=4g%tp*9BbEIE7P^&(y|j3BHiW%g%cHEzr=aflX|lPDKsGqJFRt0tnQb~S$)$+>J<LpRMBJ6*>EorkK)BaNq^)y^WEV6hzP^4Z_|zTgaWpQ2Lgs<nODNQmdl-1Gn*kINB^mx)Umyu96Z_nB6SvXP@ZJlEZB<ST0)u*T-$Yzeq)BDaATGr~i}s7k%<z&H3oW9Sq34CO|lPz?G}^)#$|!e5w~9UnCYF7ulQpch$RUm+t)ncrdzDX<T5CqJ~Jbk!4C1)KU74BV>&W%#8~fL_<kT*~WQ9gnm#eMdon&$kq!L)4+fPj*|0^Pn`KNHC<JXQ^q`FeT^=bk92q`gry_+NiH@yjMXHe7ZQ79!i91*^eAF(8I#M%4YPhEnaOwdhzdDb2O^LCWqcl0SMYT5rfYxV0imfW7$LyOMq8x>o8FlTnGxE!<Ug|(|BibMhWo-LMsF_{b2z6of&%ScD72pc|OL&Bj-LsBKQ-E@{E)QH3Z9p`U5Zd!qGzV$J?KMRdwti1sTZ2)iW1=x}8s!z_2L(T!%EXJ*0Ds%X67>k6ul;0OBo)RBLP5*nB7r!dJaNUsxzoSXi>J@~czH;cmP$nL#hdA8U`{!0t)p(@LuqYOd9dRxFy%H`uyK>YCk}-lNC?S1Ls$O3!8Ze)9jIOnag*QlB0TK!5TCPi$z^cWH1QD3opG+u)r&$y@&8GL9tR#H|@FY-+@LKb^(QP^O1y<Prrdb_-Fqj1%DOxd2yb5*Z3QIDR2uliK462Q{%fLW{$1Qnbd({mHr2;q@spXlfO}J*nlv?CnnHbZhLebq)ZGVH)Lfi_4=58{vHs_sE2i$YcW<nJRI2Cb2dms<(=^Gvhg`K#->0#A}?$X5|4Fr?4h1Wkt!<5dk87EnHFwh;77aY?|${e?L%$xb-Dlr#;ATf|T}eqQAvJg+b<K0Whk_*)aVum>mNdTPIlcw|O}m7tu@eTMpS9dI{CIN#UtwTR?7$qPP<5T^t>p`aQzzX8RnoA(Jr`=ugd8&RfcS8GzNFV?T|TO;P#>AWiO)9QfCx@TU+kU%2-H&_)oP>g4wEK`%1O#_4Yi4QpvMeKv4_L#&a0`G_T)V$ByFxh+ltT5Ty}3GF&eg6C!SlK(BYB+_UWuBH_dLR;gYt!T+G;xJVKe?*T(XCj(73{?T1I1C<dEDWChq3?ni!uEhf)GNRqdceqCQe5<}VZ~aev*+-ZQ6(_R$rn6)!0AWo$;j-FVE<LtGbMvtJ0pKhZ=^r09S*3hK7dr7iuuXiHRaj)|6k<P0e$PiqZh);r?}Zf+6*_Kdrnw~w9(6=hO{yJ;^GgumsDvZ_Ag7@|Nn1^%|ORK8Zor-HBgSPnHPtzdT#MGcJcLq*D6IWqiID9fP24Fs!C;Ad}75B*h#5POsweForE8#pw&a)bqLsiKJh*^vX<pv3J!&#>a_$h7RUvfp$FI6iMKSqIG#xyL{zc-_E{y>-z`NSEZb&#f3{5|U6)I9JwL?#z@R~<X9P{mEUF@CvKe-|NOtR)A7<~seYC?VlZK3e`=H=8V8(3B+{lDml!IgGA&ajD!wtuU(-Fjm5_4C+`YDL~+eZp{K$R!rliJvdp?y*vxQalm<Op1WAr?${yvZvB)B$+D{CjWqn!1hx^@gf68y8UB9X}y4lwxkYpoDQkl*nIrBlTdwx+X2~gKW-hR@_oN7RnkBu{Hzx^_4>**9XU~)zm^%gP2t2qReX~#^!C4-}=_fY8bF2CT^xRgFl9P3pD4v=eklkKaA|77wdR(r3medm`;h6lOqJhGjW)Ckj&#(^GT)If6oMO%J8Y-tM<fE0q*1?z+SCx+=j-uJtN#Aqbi#0ncj%_P7n$g%Tc1BWU*F0wJX;5?~O?}wB5@_EX$twYe#y+>0teE%)gHev~DEF7b1xmK#m#Pu-0RliL!rqA@4VauH^94-z09f@PsT7DBWDWJKk3wY+PKS7i^B@{DHWb6v|Lc(B<HwuBFwM6>J%E<=+9++}iWZW>^n)#4rnFQW`oN2ST6w%Y`0~^R4DALUq~#?Lr;0|LP&ES1-UmP#T8ABxSVZ`^L?W8rI{LHazjRvW&xGvdLP}LUki8KhY)V85*Tf@mk(jdCZU)QCRD`B2Yw%9log=Q>;qJq82<|$m6nNc&y#f{9g*>>Q6(cutXeOkbc9fflGqcu+-(5%+cVzY5OG3B2Fm3id(1#Qp@dZ1X?Sw8aD|lIS0?$en_%6NxB4zcbe#6-VO#<^f^)$yg3f5|1{(U&g)YCeK}O@uU2lK5>M4(KvU}8L=lkx-f;sQ218_w++<1t=!d*n{UyDFu2kK{^^|ToaQBzWE%^PQ{)uWVAei0~62;3o%Yi1tqc*5E^?cfrdM|rk3Nnk1Hk>&Wb$6@uNSR%>`5kP>;H?9rr7jAz{f7yQJ2DmSp{TEUp_P=i1=>qRzSsV_V}&lKoAnJM;GG0{KNDIIN8sJKL=94hiGEL=$%?k1^(TYYOay)Y@T-pbIP<3z^H&?^H@_|56$`*6#fe5zc$gyDkB4aDTZ4oAg!)&OvD&+=_Mw8K-AZDrI{Odb%ejRsNbw}A*!KxQR_uR%g>20AusEI&id&d-iUf{qaN>u7Txd2y!x&ChIBh|X&l4%s;*gRQxIJrugZK^e1adIba6Pj1k;7&d0A@ay86f_bz^7+E(1Q?u;QOXRuxF#yma#v7Nyfpq1IhTHr|!s#+yPWR6FH$lQ>Q1ut%2RqG#vbesdF#^FV(8l+o;WA^L6Q~dr=0QtPY=#^zr%!QR0<g>5ZNAmnwwrJ-^0RgwoOrthIvRHkpmrV7WU3N5{=3uCf<kf&MgzVxpUboAIh?WjNXj#~vmYti!ARYCP5fj`8MSt1SJiaT-dA{`w17xZ<BQs{ZxprTuGM-@ndiV5bQFD}zeAD!@Tq_(PcG4=yKI3!t1yT8rmSAAheBIh;@{B1;!99*d;0E_KE)22#&OJj-9=cR8|8Mbp!25f$C*>SC_*=-j%zgpm?O+frik3WhnGtCW~A3iTEQdRRG~QR%Q(J>te1G$y;OJ;41q4d!p=p9>0<fj)_epY%jB-T|UtT&5L$3E4}q?0~qU;6*eINHTeqM`+Y{Uq`CKaug&IO{u}9_u@{0-44K$2v!EfC>NJLy10ZeqYEca6k}UC8cQVbb`Avgj4MS<2y7vcz|Kp0tx>B3S|c2`Q7Z1RIi)%r_0nV?8+fkp|8cBKxfodfiQ`6fSLl@)RuK}ASfF$@EwK`;K^@ty2L3c*9F4pR{ct~FA}KEP3QRD>0a@I4f)sjPImV%_nX^)Y5+{U0vdy4zlh;wT7mL2Pw;|ZE5BSz&-k<m@hUoSD>3<PR?GL@OnW$?PN$c(Sr4#Snver?etD(yFK-lv@yboC!y`$!7w|1e%=0rnE<;*BPhYQGQY^XH{9}uJ*dzp)MRCQ&0QgN>$TUDcfgVSaAd5<Q^>n2S1S~UP~ZLXCqc#IbNWBzxVBasA`Ht~mv`N|V}ht7QaH{o>pNXa53eykoV)(KcXUC8Bo-AdC;=kPa}WOm1t^%Y){XlzyV?+p_MSL&g?;+5hyqCw&cp!&n1*(MJf!TR9>7wb{O;i3`soSqK~DMbnBM?7epcnCu%p%i9^XX!rIKdaf{TjVoRSBgMLZeS+k-lCz#6%asw>Sk3Pm*CDnGZmx2`&v4$)aaCWgV&lpj!|Q=p}`R$IPPpRa|Da^HLGCL0z}-9^k4FKj35v9BB{?4!}f|G8P3Px7n^?i#?X=L<^m<dD1u<HuGd-<N4c)->P1FDa)v)d!QLse*W1F8P>_39t*)!OiOCo!VojtP!o2=tK4OhQ$4d8QL_s$|@uen_u~&c8mYnZl?q-0?M55c2Fj*bu3)lNI8CbU<OIk_rlgA#&=y3iTB)bl=&03%8h3!Lkf16BHMM6<^czx=bavNB9s18gePT)L7M%57CQw$a>qIlc}@>~HxoO$je-fG02sl_w+^>!jvR|?0p0>vusImjqdnBH(d#z5_C`1IOvxe@MHT9p8f?(6DT`;k)y2JA{!ikAm-k~pxzJqmFov_J9`mS0j2hwE$ajmtyz<xq<8`^lC#67{Vp4B8zvpI%#Kc1J7y`|NA&w=7dUYO7+QnUQ>_&mbSQAU}vH4u@LXhABLBIn?%ev<r2c@v1wF4v&+4u*=NuB<OUvjBdtz5q9<(|4gA0fnQ@mXtrCyHe#v2_QS>(ul+D|3Q`c42&l`QD2+Ml<~Hg{`x}udm)GY|<n!@Zs!5+oB3xP$4lITC7hr*ONE9Lf;Gug8pwtsW>~-HC{O^%Jm&gFkhLnTrC&Ed^#h=o9#Te`?YJ23n9lB}R-{omO*gv9)rJ?(2`1^*<U>V##<$FoPMKm!CQjtllst>}41oN@Eii=ek4!#{|Ou%g6+eRG&@5@VF+h+Cmv(SsQ6wlu?f)CC(`EiSL7-M9fk$<KoXboAd#xDjTc=R?SzIPBUn~LJ0h)_8*{k~?(qenVJ#cC6tK%@A#H}4gU(QKT~X2g-ihvw!t=$DOdy!(UTd5`HOowOId{0f}ii6*834F!MLI~Uqtp$S|9%Os3zhhQY<Yxk)L3M146`<=rdDd1z~SO`_hoMt7t2il-9TYtC?ze%7%V>f~NS^R!e1wE(#Dq*!d=@7*aOR3Efc97?KPRlUr?X)O%%XyH6XP#3HVNz)Seayvh0yD!dC<HAl-<qB0u-3nEVm{v9oV9W|<uJqGRp<<*!+QurUfP+nNpLq)i~GsSRS5MODTJ1j_P)m;_;a>0Zr;7UdSceUkk;_3Y)>MTv~0uCyF_LbZi0;fzk5e-fnG($?@2^ji6i>UxF`u=m1wUNtSc}r&q4N8rDza{6O!uqs0cHeVwAbzfbWDurZ%zJwxa<Y50?l|Tu&6T|9d6HfM!NB*$Vt!6MY)+c)lgv{#39HU5E9Bds)C7T4xAwgP$gMT_~9({WY^KqhqB7I%Va_(|W7TgcLK=l@ru_`DG*mw$$TMoU&cp5JRN<NrVjZu>OSmsr-Qd2v|;Gr|`d6`Z5vq2BI#2P5PM^e_QwuA62bz4f~M-t_QPB^=zi)GL+1xkimx-=eTH!i+N&!dMfztN>Ar3bu!|TR;%#915l&RT!ysJhmgb^7DK|L5ST=GZ2L?U(9osA1U(qX=<Z8}UWU+?#TJ4O@Q1e0Fx_?JJGUd<YfGeUCl(1VrCN8sp7h7z5aBT{Z-~g!o5=5M_i<Fp`fQJAIZdd3Q(fynCWe`+tdx`XuT$=Wp%-#THI<7~sgpH|lUQedNs>0W%@FOw?_!@M2ygV>Z^b>99Gh6ztzvM8TwR`XL#ld8J)qhnmOYew?UdNBW(g*Fh+$hl{pX(*G&p20fTGl<9Xy00aG?Kwukv?i%MC{N@=0n9uOvDlfA?BzmB2hy0#2Xvn=Y_)#;F=)$Iy49Xv@+rHA%BhvD80{>@IWC=^%S(gv4zE3dbsSRfX>-ofzDZkfeD>1EO@f9Z<vPoQAsj7FQ?Is3lv<;keA->b~@fo__>#4I`x@uBapkEfV*o1W_Pt2KX)kSgn_hV{NmZp{jR|>1^*P|F=xH7~+JooKq>DOHy(lYd;;z*Za|aNG2Su7*T7ZbDUeY7oU~gHP8cciU@;S?;~c<;$`((m7OdE)4Ev>(whYjczCE)hr(peUI$b|dqjb~r-9<xq1$h8%uM!2&4ZtI7$$~UDN0u&Nyk_7!QS3!Y|);D9T3^aZZz0YR`6H)@f)G0Q=!%1Cqlqbnl$Oeb`3b&SusLqe|Ni+OQi@TtQZ;joS2gyi>d%#`~bHTmM<ErR{!^w)5E8KD)!)~qmXj$h;?qDs&<Xz9~r}%7f!<;bbjphD(_|!+8w4xoZbZgLf<51!-_Gz)f7t(q|Jo=v8ODEwH0Ld9Kp8vv_(5URxXf99Nhw3r$@%X6>WJm2Hr1j>((8u(^pJj&dE%2%XMZ4PX(&+%+11U$Drfa0V#>&@Vm`KE&~OJk&(5q6mM9ljBt>FKFKC#?dZnPepx>wE#;6g2_2f+vH8C=Fsu!{0^bv=-ozh9QVD>}X`9dP!UeDvTm2V%^nDSh7p3nlK$;;1C@|xzu7h=;vOTi^-chz37>eoGJc|!mvg>=kB(&(rFZc9RlBz*Awfe%n&}|RI)7Hv+${-ex&+)EZ6wENDff7XvqBZ709tc<-i@%Qcdg}05lgGtyo|FK#({Ab`USBQ*S4;e7y*p@L!sv<J;%2CdO$9B8{c>j1gc)b0r8MRma)1c27`S%UW%fdavmQ;bO^9BKWkQ-@{@d6ycsk1WNR^6K6sGUvHfUE{zs^mAL~=VrRRZ0v+AG(((E9Sh`_gQ*uxK->Ds^UWL=vHp_+o6rS`s}nF;<YsE@KF>{@{WF3N#i=y%k7hN~vzyq@PE8&yZZWT=f8jjm5ls(-J~gIHN4d`Xe=c#m&YecU4*WV+ts@_9<txZ$h+~1{bJ~cn?#;A~HWF`!-#1+m;t%_hhua#PagPzg-KuL-eek57DA`KdV5^zR%<bW`nUqwvZ@>774e+5@(6NOTUt%LTL|<k}}bY$G#IQ17@o;4{ab?M0?V$Pf!P1YT61$l)%P<#3XpCd;EXK^`scK<IL66Jw>v(7FV%}!6b~Q3V&L{J0dQE>9kK|!J+vJjeGN(FzBDtJAjrz7x{~g1`w1DsYTU)MfG4RXvvsoq|(XV1nbK@YR=8aXN!b?E73)U;wXkilM8tESpW>dX0T2P$x#$*pP(h90&P*saFCm~L8k`c#SZJb+5=3k=dMkPi<2N}*jb;Vr_mwzv|R?!s3i_@#qidKiJ(25i;pA>(O!?sNEE5Gfs(|Z5Nf=Fl+C5z5YXn4fC|BVv+c7_L^x;#f<nQ5$`=Jp=nLj})(9VDaw(`pyO$24?rr>5SHT?mJ2dw#QbS4N(qcUUPC0uC)yO(2K+h*e!$_jGi$#ExXk|xKhFlG#ZrtVntw20Vlf<k%2tScQeebL?ca!-E8Ru<Ae94T$iFy#oE}Vm)4BmvS`qe;bh2;%EDG_y=JK%(n0lYnCfveQe9pXxn@rBJ3Z3=e}<gj}o=*s=Sr^>tlSZrn+iv9jkRMMc6BufNeEm54$G47m7f;bf|z%>>*a@$G5X)7&lo(Jq4uwUPaju#tyqvZ-TgZjhJBd5*Ac#%s(0jQhyH2H7{EE^IU1~P37M^<Htgd)w{2^bFz-5BTCx>za4u!bU)4?PGC^?XG&oib1nN&AEt%V;FZQt)BXE<FlUNJ%~@eb!?*FZIm9auHZLh^y-ozG_Wr)NK|!CK!XzBbm694Xo|JF3>oENU3tDOxa5i7@=d1D^^Ctrdjr;SW(~4mcmij@by-yqxLj5w((~}uLfkHkznkIKAxuOr2|lhFD8HIqApBAV`NORuc(u1_pvOm^`tKqBSjL7tBKoyflyF@#<I=bA^j~n1h3}8FsJzbngLHe>taY1&Hh0ETo7z+P38Ghj}b=KWjc+WBy>~9?5eVDBVI(_$ZG|d%eEO$aj^u@i`?C$_K%FQ&i#O}#{TDkBEtF$FH%pUE)soWBTC?S_4H5#bir3Mqyc%O0U=(Ms-#Bl49JK82Pct+yIEB_oZ-WBemcTCq9+_vpY@YcL{Z}6DS$%<3c9c<Mab6`nItvwu)b6iYIn~{g@3C5y^6F4CNXO6-KAl@K(}Y61AAnm&clv-LY8JAZ->ZO+A6mca|wVC*ZuF}ipb1FelXEq;(>S!1yX6OH{f2xGlOIg#h)NosA^CQ6yk0Ct#7S@_#qRc#&AsWw92f!><OmGD<9EQi<!?dD3^Y<yHPsqrRr;@)wL!FZ!u(-aC#_+UF`hv`vw|oJ^*3d2HI_w*v6#X2fY=Ly8SiX!P3FQnogVr2U<u$8KKeMc}PBgB#nQtW@3)3Bgb}#3?5M8>d3F)Ah3jp%G8o;49&lYt7-r)kHq-Oy)z~lXs<Fr2kFOx*T7=K0}A4_)x*@bwRmb;Z#}e8Po~k^4H-IlJ*}PaJ&mJ^{5<IGeCQ1(-d;EY5glyXxk-R%LulW8mWLDjOgWe@I2mMvWHcMUKtd!RqmW-4$+f${_&t{t%e$i+z-$O-df42E4tz}Xw|5iS`0Hp$1Eq08u!)~Kn8KJ?=PLmr%aoMm%$+4S98lkKk+0*qloHh7V$Ba=(QzLIzFgI39^euMIcdaQqjq2UB<7t!?JLnY`h&>oq+7y#%D3xz062fUKZ&wP9ukqvy##?0{M_ok75-iKm1s+OH3z;T8&Td5bB8AFt>}WKTFF|%W`X)B*Z?5+0bZ8~o6(_7;yA>~ZO{qp(*s5o#0fL7ui66tlr%~ds2?tfcEN)in}kiBp+&&`EMo|L=({Q)MM_r*zxd?DBDa7l`YNEMfdWcvCm3>bVUM91udi`P1a*Sl19y`ff<^2y>Q%x#s7$MaGGy(<|KaIiP@v`N4YH&Gjp8~VQC$=V04iP;&pWISmK8wlhHm&lCD{!-f6iBtZ-z_q33_HZ4d-*J2F93$nhjEUp68UkmIjsJsKA1L2L@SL;j?7hJZ&`GT_imqTg`1G0n1lJlAE?E6J<6uFr#QV>tjAI`G7Gh99cq`{-R)!E@+);Kw|{}Gr1ZtJ?j0i;aBNgd2p_84M&hR*LL4yOTL`xzQ4QaN$zrXm`KLVr0xBpHPrI`8e^axER<g?qzYExNWTHPtALV#nAZRhFg;&}$XVP*{0}4~!?Joq7aHFwr$kX7Pn$pWOMruSlGzj){2F8<c2l&I4+mu;Jyu-)@u;oj6F(dwZsej}rFO-Ak=Gr)Cgb_eLV3I9&oEt#{e221E=zkzzt;<*T$K=)+_nUaOp<FP*Iwa(=?vN!Ov5Bd^Q2F8fiGmI=Mu3QME}ds(Mg-o@_p7B*^f$^u_|=co+b=QsrY2^AbW|Y=K!pw>DY&&{HC*Hz#`3H<R*VnJk5%xy#EnqM$hg!iLh1*aCFuz1_;QO#5FS&Sji$P9Cq(s@%Q}xkVRjA+H7>$e~V$EMxuToR9^@>xs?VgI8Nh^B79n>t$ZFfsbw7=trE;8fA48(xQg3SfZK8g#&PH<?JvK#KM1%VA8t&S_N|kyWrT^_6eeTgVgt<F8wGC48-|O<Ai7EMtdPF|WAe;_pup*E?yaf~dPFX=A+w9LS}xsgYcJb$6oj!Fo5zT-wJPEdoTobA@>>hljg8jZeI_GIvvjAPH$WjsnM$Z}zs;9vr8v9R1X({UP&+@Gjh+s8*nkNb@TA?mpxgCDK_YOAXv3}1Poy*{1rAIpA94&X2vtVP_6Ax{8HUGLzN%NN_5vL_MskEs<x)spvsLiSK13)lbWDL;&s+S&%i!JnZK(ed*gY&->5=tlb>v4j9Z?{eBH@?`cFPIfw_FMaEu9yp)5Y}EjmX%KSU>)6NE{kIWbAg<gRcD#0Ax)OBFUf~(C4^^qYZTrcctEoP@VU{jr!TZb~p$I!90FAP$bh(m^>8W=-|a^8Td-Cjj}>^?jxl&odgLp>AtYwegYl$G?6e$H>?C#0nFPXUVX=-0f=koxK#3<I|Nt)!ee{T{OBLr9tBPu^L8a#E1w%A2G)<(>Y~C^kI-4jlFvGC81d*>T~DYUIve+H@SE2LVSL*g0C<QK1<w==O;KBy?wf;dah)-mR(gZ-*7dngnQ&uDMUZWIWNAp;1mJ0WPD{Nu>cx8Di)V8x-IxD|Ezqly&N0XU^c4tW<)T-)m}D7!G0ibqARJSZlM_EiTvS?SaS;g)AtxhZxNM=@Pfx5z1Z|-#a7&m;)ib9C5)_Bct{TG`?1c}gcnyMnLPp;(E}*>bv4!BiO}W@YO}<sQDLO&Cu%+fwziq7n1kUI;6TV<fl6{3Za=_vLpCOfgKujYrVP8me01%57#9xe%JjCiT4H)<#;F7Xa*2DIvR9p)+#lJh4<@8?Skxkr+l*i2har0dvV!c%NY~LBab=|ih&2HR;IvVffKf;mT@OA>8SV`y&gkHxhX;WPu_lzvlX_gq`zn+4p_?WBZ_>7|B4OOzAN<V1X;r5=F8{?)Uv;GEUig!6R;(<^hl2YP4G9bwN?SrG=lG6(^%{Fv5H(H0wQb-kmj@c>b4=&z;;fP)kJ6~6yNYDnG#Vm(DEn+W_)5NE*bI;?LX5YCh9?{ZZI%@*CF!?U{3SYa->8KokVS1y^8SQ10(u|WD^^Hg+pkzXePC_5H9ueV;>=ndvhH=wW3i}M6@R^*U4oC~_x48H7;Gl4WpoHVl2%?!x|4?jn+dr7nOCc6{_zEgXBsf&;1W5eMpTJE(b>9IVgwlnum_<GY1*=F1>cjG*9J=u0<_>P&Z!W)K{#LI^#PViCmy_b~am-VA4B`3;80yIkQq@Q$emnvn(C21F!S~tfW{O-F>%AB@5n+Q~B*eDDRL>QAUvR){%gEd5G*P`)I)XB>59W7q^bs3q*mL}GR8dkKd8VikDV|Y4LfrdbRIJzY(*j)`z?9Qqo^>+cDsp)WXFmYj{{jx^_IVaGDyIb0D`DK?#<)Idr1tP$wd!yN^ipU(*!69!h+M287_zHy$!B~joe?XTo;L4yA<G<RBK?pIM9^>GqM<-UF#&UEFq`|a_RHU(+>m0(P5B%v9qropb;mVtRV;L=y{&mze8%Qg16uO~T{ZdJ(+wv*j1fcP#>dj1Ghu^4z(fv9I277BVi7SAq(0L{8UWav2Lc|$vnxnV49(wg@5sD(Nc3k2NuIys%#~tUxZW6JMDG4qJge(g=PLiJ&?sr5qjXPOa~i*Mf6DkrjtES8cSy;ZVrzmn!|<&~Hc<?1Y`NnJGjx(tz!QAHy!y@uD;cy-PiX6NT2-sZ&M*(G<Pd*)vm<mprhJ)z9}eFKz>Efx4u1TzijSf%1081BA>%q(*n@8Q(tuUvLmuLwgRI;xQJ@w}MBp20Ns^rA@0DKAcjM<t=bl$0z^Th%L1A&c92~8H-VJi}>Gh;Esd@0+GZuz9;jCHoslVNq69u~z-k(jZR+}~zEuLwtG>G@JXSSIEy|IIiGsgFdCq8DhL`l90xjrfz2ocy@cW`v6Td#H?5$L4?1zA3i%qBMn4HX|i-$%aX6C91_N#-;Z+^RYiG)4&-ij?vdNrF-9g;`ex&L>EDgSs?4aU5V&M}o$qQISsp3`>TdU?bH1k8<FZj=&*FnAA}V+9xA*QNt|6E_B{>gE=TussuRemXHMgv!Rx0sqDCDY{O*6>eq^P#8p$QNfetPvhYUd_)H4UF$CCwvkbJu0}MH3p-nmNzk|#qP>Ade2D?M~g9fFgk?|Y@$jc!9mZFCvDcGY9K@cL|U58^qLIhwXyJ@(>9;>V@r1OVi4i^%!3rk*|sle(BE^z5dNxHNED}eR)d*T8CApedOuqvHWrYL$QuFpXi{V{sY5V&;o9FV!4^51~fu7{Z4m#&lHw$x)%7B3!xiidqtl#;2=I?JM&PF4@Bc&#hI;nQh{<HTmjv!-7kRhe)vJQ3rc`ugGDG8E0{r;itf*Q(Z#CF9bATfU+jm%;*><9x3Iz<iQJQ#N9l5+Ba&rlLPU<o~>BE{5hw8-FJVx?<Cezqvecz?*2`Z`?W`{ok*PT}XoEKrMtuspJ@-Y{i5(FnQ)+<DtH={hp|w#|8hM42*tb`z!u0@FEKJYu;l+k?dN9@ZMR0HeUff2jX$uHC#l-&JYHZ^DyJ|+Amoy1IZ%Tdg5w>{j!?ddl^W3>%+6X(`9M-W$$H3s=WmTcawm3I_))u`x%?&fj&HYqm-}qeuL<})#i>EyGCbBdeFOaZ=#wln{Sv}M4_n0x2u{yn4SG!H-)9i8(z%uknH1X{lfD}5$uw_UUFp7NL)L)2l`SZ9bH4v@rD&6glvN36i9{h%zJbGkA_+gJ%2F?At2MjDz<p0_4FupKWu%%T+lF8h08VRIkrqlb9K0$ZidR>aTD(7Y2i#jF|f3FzIMH7T|3|M6b|F`>hY21I<pBkH&iwb9rh_Ch~_x~S`VqIM5Ff9`beeFAzfFT(BdsQw!kR+?asxs6UUfJQ8br*L0v7j&aO?`K`EkIZ|{<?hrIzrL2q)V)RvcWiOz>Lv4|h@7*s<sWSA@<<OM*5ZphlU6i>*Pk$$LTXn=cln+|tLJOhS+)dhOMFM2nNTUH3j<^;jE1jmrBar7a*??l74<OytkM^0j#jbeU5!HF&d=Efr-7oqvo1Dk<45ZSJ2E?iOe*Gb%Q_oXmD@vZLGYadLdeok|*nGM{kV{aD3&%owUOm;|2lPNV7PZ!<wTJ(4~gjY^X=nL0f6kk&SWm72fs3lx4_&lC6s2*JD2E&b2C3;Ix7#P8N`Q4)j{YhMpOnXjYo?ZGR7SK4#*O6ncAa|Ln{`_Vv5)Q0iiIcA;x&r4&aTUcXhKokLWfc!fw<;0N>{(#IPZ5}n=PTMO%_qQ1$@>&mvYS-%4WjNDR~uGHK3~r#qCz<U4lNVbZw~uqq<yE{tQFDONn%e(Z&8FGB~}|)qa@WphI%~$cg|a%vNdJiMU_e=;+dMMJdZ7AchD_=1LF-i>qjc12qJxHl2{&=Bqda7X9*@>4*!H+$k?onAJj$rL!RAQfhKuCMg6%?@#Xs%N_(@oj4i_N%pLvT%77S<UQ1|UHbN@?bKqh}AGiHaC1CUFUyf{wP+MacO#=nNUTv++%&VFb&2YA$XjMO5n%DF2^cRIP7+-+(d=D8l+zduWz>6$hj}rK#ELWbC%&c1tOzuDjxf7A0#l(a>DOO>-KYOui)zJV7{5x5UVboK*BfwdZzqDi={xYy)dO6u7K|^g}t@~1TP%kx)$cj?Q2+OY-N0%>!pqy&TYCqF-nNOCr;X+-Nvo$?9!LBVNDtfDy31ED$vq@|EtyDeT=aMRe$x<RJ1_a9oV*q`9j?P8xs;Bz<Z%<w{n7UB6`AW1?P)#@r!1724sn8{IkEF<S)-fUYc$f#vjjKk=bD-v{x{DV?mxX9cnKnS~c9=rOM0=0$c$zDh_{=NJW1jkIiwDqVoDR~9iqa85*6?Y=1=<tEdhVBAe$rfSf0WG%@L}<yvLrGwlM8iS;)Wp!0@@dV;;_7NUPdEN59nMF(0ZWtc_4Ygw5b9&Ot}9`9dz3Bf`{2g!*k}>(PT8`kz+(n1tF`zTd=0$l0(_$f=Nu!2wZ`5SAu4rmS81>oIAx<)xaL+r)+3JK4}yhTf0b-ZqYqjU}*8*!u>Wid=#N9PYRzCd~+1fZN~DGUE4_=IC6T!IvThxi}^+hwkFK=@=4u0Y1uqu7ifz7+;%5Ng?&e^-H<4kJ)!`EsH#gobJ4{74){4?*QNO3_zo1j;!+_O9BBZGxok$!VH~yMG(tc)CMo|R2Lh&S8CG+th_!FrG?)4V0PafwO4_v$cttb9%&Yg=ZyQin@ObhauaJZ=K_$!}$QpPn#G-9H7KD2brML0aX@VQi>J6b8WH+Af;*NLZl3M@rnPS$Uw4du)f*gUcb@uy|-Vm=QAerQk*BM#mwRmzxZ#Wc$4yg=Q&LugUP*d2w*7h)|$S++H05?-qqJFlq#54w=_tSneD4%Tf?KniAbo|ZLOGbtHWuzRk*amyjpO-8=ye9t5pgR@|mw-n)xJQ0n*jDJ2)nJ#{Yf2gTkY_73Zs<^N5S++f8zA1>SOcql{OyzuuwGh34(`wxOV+e~W37>MpqiLvvqz;M2nfrxYQ5)q2zbsLk)u{(x08%@jF3`JmPd*R1N5L0i%i#nV3}-uPspK^tK=?c>hbzurn<;9LZ5LekI>zV&G&d-xNr;S&^nXki%-*1uA7$F(o9N5F7<qH5&mFON1#`UcH5+mu)=IsH-h=(z;}5%6{|2JzU{j_6o3!_F}u6(#3zJTie~G(Bw}D{)aMPyotVqwf*BG|5FkCL|5zxP>CYvzrtEkb0G*QDgWwt{^$+Qc<Y(u#m3()YDI3wutrNaTgsQcyU|YUhG`Bpnyf*m$JW3R8`ln1igLO@SDX<@-e~ZeQ`m^OwX(7@eDdj4CqBC9}Af?`VjC=_v*&q*+i@lsS<}^m>a4nigOz#*{R;-%X{pXGQxr<y?MLOv=WaCF24aOqmhH~JY`{S9@+sY57pq#1P^W<MtbLfPb((YB9rRPvQ&c*#Gt{+FL0JHrci;xiuP=Cj!p4lNz!A<M`xp$0Y{iRHEsiS!RFPxjyEnahJw1)_q=7V4Pp@%CVMcj$iSq48tBJJ$Z;Gi?XJoLh}GwRe|RN#8Vq~bHhVztT9p&?rU2%++BAZ)<?6$XV9;hZg?HaDm8F-6wP(qf5UuWX)OnDnnhwErrBc_FjtH~{4gL^e*|)LR`l5zJQ#KtVgS3Y`axTmb2zQ4kdb4LqnTmCiZ|_hf?ffc+fc#tOhsR*`&zwhx|vBfRl6!9%!g_SeVYoP`TLTmp<x@LXHf^eV=`lkw&5(s%{I6cmt_QAq{W503<%4Z7mFNzjLdW1`N?wRHtSbcP-Eh#ldrT+=TKmVYSd(YkU*mVL(lR};fL8Y<Y!q4_&y2nuCLk~M|XUeFz>ZG5$+;zxhDo<{KHg0vsDK@kC!B4klZbg03_KdO5puQiAUz?;q%OyTx5aTH4yA3F3NR&6gCl%i?b_yJ&-6y7vf36Z02xk`Tp5oOiRJiOMCWLOVpIF^?T?%bzVxg)@-<<!PcL7(jGg!!dh&?Chzq0bK3{i->t%0j`{=j)Jb+}Xbg9Ng9XsM$L`+WQfGzHf(slJ)sv!oL*e|A+XyY<NV)8QPrk1%N+hKjkwA;bXKTggEKb>)1DXBIBqOJh_=e8mz$~XD&Xp5s>R^r=7j(1oDRpBQv1hK3QtnDmTg|)}r2g4E3BRRb8R(o*^UM-B4T6t2YpPP<h>aKk6E3>ds~8glfiR5Qckr!qz{ygh~UZih){<Appu>$q)a1RCGOk?S5Axf>lj4>e0JH20X`yM=XYqngUFXs)MsF_Xc~XyOok*i#FLG=Z<=#(H~z?PgGuSWflu$FuB&oRJTtp98))e3fgiCKUdUFxe8^3=Iv6(qOnC5ktYs=`ht+ABDw}?!)u%POcYrkEY+mr5z?rBd111(;zdHQ>JG-%Ddp(~K7V#_Uw9Gh0}ql+eN7BDqYKQbFRA=_yNrFQc_X_ll<2M3_h30jAdOUuex%W8GG>D;A72cYMHN}CS-<uQjko{CG=)mW@KeS1hfC-CpU|(#zW7IBU)nS$Rjc2~7ASCm0rQn${4oJ2GJzDLa=bsbqX9Fo%M6_m6Vm#N?)Q(U5*BsWE`p!)D(_5PCp;n|?`1iIPHpHwd`0cd3m&EnAi`zf*mC)KAM%i5h6$gha2QKB0MB#G6i9|N%CmzH+Hy_r*0YSFe(}zg+sQbM<2n-BJi+f)kch$#%7W`G!2O@4C<$W`yadQWHm#7m@aNAR)eXUzUZ1(8n!o1mon)r`frU;FBd?-}(VKzDHeX~-W>6dE|A=s@nyIUTZN!AMn0YQ-P{`z-*Pg$-dmu`2U?LCbr^C6h#t0z-3pgVN2?~D%oVE68x(jjO+V&q;xuq@%b{OpM7l0FlmkUrV$LA?UNP5ydjs_`+!$xn=PB->1T6j2062~PTn}Diek}|mFpLl+ghiQdZ$iFCN&^^<ooLrOxfvViikq-6^TX{$!jnEsRXfvC(WQvXl=f=r{5Dx9!0NuOuTrw2`)4xd^!aI&2`ZTRtQ=Kk%xk|CKmso<iNW#cTAz@H4>m+Cs3dhD+ILH8^>sOG~{2Y@Eq$uw_{f={#kAUcfnNj<2@c<Yvdx1+(beGpTpuG$i=hfs#Gb0Osd`#Q_C(I+g7Yk;e$?YQD%9bQ)@sMj|)tpsq1K;-T`%1Y}<;&3)SAa6>5aT+a^Zm@!jW_^MZeAA|uY!_(zNC#S{9#DtYf?w%jpjQzv*Al-DSHtIm(&S2R<TWHeNaaibxd7~j3z4LVR-t|i5KbTnx|_ha%2A^QRL3~fgV`QxFW6JMAAd*QsCq*($)-heA6n40+j@=z8VUWgYp!Bk{p!<_dmu81@Z3NFIE-YzwnW0*aUlAB_8<zqCGAWB1>JEi+;I!?j?}AevMpi^R4YWk%5bmqA3L_Q(B<6)K~aA%u&~hiDKWjRWvy9*@((=;W!y4DjE0{k3*5-E$WBnE2k7NF3m6)SV8rE4rEYNgcL%kE=I}nP?P|VVU93A&`l>&s*;(4vMivBNoeZ?@)q1Id|=^*!xv=$vmH19?hTj>c{xS%31B}UANRkO=iNm>2K>$am)r82<1U3$1)bpaT-ZIHV`8x=y#dKose{#km04~<5^q1&CBvuIquo+gev~G0HkD)su{F~R8kFQp&FjsBxDKyY!zuKIB|%vO{G$)?@yoGwfYV6WlLqhhQxi5V*G!>g;81N^SW{I{nT}f$Yso@W?DUT(_VDRedU)J{;Wh6{aN1>t|F=LaF{tm6sBH#U`_GKMU|HwiX6W7t=+-G^B(4eI`;rng5&M=LZ_{fmG?qC(K6&E6Q7`^!ofMxrYV;2}3%~msJZ*JP!8Iv7(-5PiglZt@>1I%wwaCycgadr43}PxZ8Qh^>_kni~vF?Q9l0q_@mZH8T(yj%&-lK1dxw%Bf%q`am%AOHDFS~)@jh%Mv{L>y#?dLrDIE$Tw8lv~1Hx-c6TPFpD>epjFt}odu7zn-FeGT0vJ*5u@%Es#0{*DDvao8U07ybqx=GtSfTAeE8)KQvJoR-J`;vVMmy#?%9EuO&ph%f+)xL4X=5a<YwHeLR++F|g!+1*qAJsGn<Evbp5C`*zzr{qB5(HtvLawRe4pDkl0uGTqiY|0WdceiBfXfXW5rxt0V79(1CBD@LK5xY`y0y=g``?4a4;}loA?<(^EzTifPgLKy!90jG+^_dnHK2ZtYfVg+ENab44erbj?D~lSd=|pC&({BSFYp>2zsy>-YWcQIlEI-ROjNKt|n;yz<YQU@pFAy59N>n@h1_$Gs+S&FGODL`e4p$gdHDCCFu69jp^N$hXeH9Gf)3sd<&p-}70U}xWOW*NaDpEbcFu_RiUS9CTO!=PRYceQRTiPhQj}YsQf#OmOXiHU3eg(4EPR<$bKEhr!L)S4@EDt-@Jm!oJ?ZGqYg~X2u3r&7A&S*Gm)9h4N8#e&Y@ijkAO>M>uqKonFyw!M=kZLqWIJs`0&^vcNfr~UeCdU;CyG7p6%q==yMA3X}1<`ja8;FcCvV%)ASi*+I^HeYc<iOw~l6!q(uneLowzDlQFp=h%*P78)4H!%u4N?%+GfQb#XYC<*b`(BofYiW_^EVoie`j`~OH2SF!{bzm`ZaR`U8OHDXQlxUt<TmH$;2(tu+GZ&bbBir#Jq&ew}Cw6l-T8|7Q6a%6Q4t{5-WXyZ+C8w=!GzNU#k>h?T!Gf`Vn*T3+tiMzHf#zG?PCUq~K7_IFr%+>(zxDgII=u9vDK7LG)W3gBT^-XAqJ({w9=bYGNHt3dtZN1@lZP>+gNXAcaf)wn}2rL-+pkPU2}`ifCjI0l~E)q`f%-3X9I`PMm}$h=8uS5<;^@;IrS+x;#?s2W-#IoGLNqhejwy>)epDSjldV`c27{?oL!?EO{U$OK|i@sI*Zi4cUW<1nxu&l`2?e!q|7iR6A4a1`$AqjfUEq{t3mRPHM)UuMW|bq0A1@Tp%H0qSwqB=9rHNzAlseydXZA5ZBv&!OwuujBHGYq*Mc#+DB6rVJ8Y#=qonv(mLUmS8)2asCBk_9b^l;kVP2{Wj_{C1e@RQ){5<Ai)j~U{+@ErmQPfs6}S$I&?S^P!3Lg59PzIP;)ZuH7B0@^zrRN%ja(0eTw~hsexeg1f+fMp%8d<=K-i6inxQ!1p9(}$8o5Mm6;?JO8BgAY5<Q1M(n;-gA5=1NQzGmjg9q?aF~QP?1S$6rSci)5$4abvw0K?@Lk#a?SlBbbMq>%`pM*SHugGi3Oj^Os*)W2_sFt2k7&dE&Q;^s#PJESS3(7Ud2(%V+UVVIKhb72v;B$D`XrJJQT}qO?nE)iW_d$wXV{jdmNbIskt8S@QfTgjQO_RDDzG|>ce|3fiE7lHmCio<(mg|2l0+PWNGBkWpjKQPClus4+BOaN1<<en4@0*H8=P%|^$_&$W!72vvWlSdxRp+S}phrAF4Z*WsbH}f3y_rp*y;^_F{n0mp=Z^k#$Ln`pc|1O31gi~~aL`D+6!OB(k*pZp1A>EUITE1IV1w#?qG!gcJCNxcDKEHoB#U<`jHb#J-G{)dzzT)1oF1cZ-0)Ih0%wM+`1q-e%lIdsHv$L4rAY4Y6}-^0I9&wSwJ-+lXN@@rb|a1Xf(Ou=3PzqTHnRi-WS;DqF0S47?RNmOCQB}P8F6IJ=iBxS+bUVx6g_rOc>DYU5k0koNNfJ1qLyAmTXQHf<corHpx%|8k<?9bM_t`ZQHCuXiiige&KgQh@ix{pi`wtVan}}Zq9AltkpvowSR%YGf30P$dERW?p3}(f$ccFxl09&Dm}xCPViLf4dh5nN&{6gN`v0=cS6$c11jXkaUhGwbF>XTj$%;_H!2LgBsl(p-pYNOwl9A0kw2ug%Aqb5er=qQB6mohzJ$mna8+bm<I57q(I|QW-AcM*;6VQ=yFeGyuTsmJOPC*T&YjvwQuLKy<zbM%lYvXxhRT6Ro#YXhhp3*rQffV8<tz|T67fZ^rw6GX0N!#v&gCK|zmEHk~LZ5Bp2;u_^(EO5(f{wb;5vJxgK;#&$5W6a<i#4XLqY{b5ovW5Ob7C?DRHQ%@@cwf=;KK6xkCb-iHe(qWWSC?RR7A&YncEXLMZZ4=^Y`(XQ(qEm8`V*f{!R#)&K@Ay`522$y-);2E`jJW<+WmB6317=c#MBoT7#gF3#-P7sI@fRK<M2WlCR2x<NzVq+eyTLK&C*pmc1oq6wVZ^1$0X4sKzFhDs}59m0X@{6`aCXS>Tmx_A&fCD~us2))(73k5Ngd5H%YX#Bfn6aNF{ZHu9HxjI;n`v8?vGj!zlOLvEH}Es{To{YM@UL4KQ|W9n|T5Cw%1HR2~Jcw8{Yh8A!1W0_i!BpXTMXRJNxX@^;&sL3;d9tR3C!j}UQ1g1@>LdXb+aYRaCKF}nDkuD>L0Wnfq$sk9_qy{J|F62Z%6%iw78ZAZ0N=4~sOrnLF{+ueKJBAGitOukS1$}cw9&lA5isb^_s_=QYHz!c*FfFqe0L!UQ3MbYxEh}jiu~+>mBymeAdUq!yt9KhgAMIHV3RF^{-o_AXfBZKco|$vZzctgVK(<Duo0QG&$u^zXB-|?n=Nw)VL`~eyj9KIji|@J~18}G*6dvJk$a%ua)JZn>A#0!d>NG^X8dqZYx00*5y>Q;zSPMeObnS@AmNiW8_|$6SkQ>CmH-iY~7&EpOwjfCY)EM@za0>(U=Qhi|_reKm+9RjHW8et3jG?t_<U_eyK86k+D`s&x-<qa~nc0<*uvQiK>r+IoXAzl+Ov4S+nXI42nV5B1wTf)ZjA)@u`u&HxrFwN~j(GE@n*mqTLm-}U4qO|_{htCXfrj|)HKoLs&6pol@_G<Dl2eBbOtJm03bFXm)==FGTEW%EJY>P23DeC@QOZ$-0HVEAu&8YN4~L(I!OIc~DNXpaIR)S=!DfnslN03}-X@MPOKqQYSB+tQ#F7?D@6OXoPmii|tHmzDp9U}&tEyjB2Nyw_ZXF$*kda~~+(%akXbxWg`B@jKA+~(|if{1}!eizblA*_y%?^k(N90^!<}$B!p0aV%(Pxn;2(2X_w&*pugA%za$iYAtnLdozX!D?d%>QxXXWY^%G)DJ01wau5LbuMm$S!y8MYw|^Q%33+lA1QLwMi=Z>QZqtaa?Z%PbrqsRj4u4NXVle-MSW`3BC%9vvTg#_eF52UmZdhtPZM!`HsF!osgf9TV&knl*pon6t`#HdR%EZ_P`>SU0|nUom7xD0Eu+&p~;6y7{BCLkdeYG97}<V-?qwh&vBUELSWj>7&QY_Pk?{%gjEXgVJs%SZj5pV7(#LmgYLdi3mE~~6+A_FMzE+egg)x5#2N5{837SChZ@>#Si{xQrLce<m{4Sjb6pII$)|`$?}$@s$%!p~(;kb%sVYyy$E9ex&!1jEhY7PLlhDughXBqs4CZZ2$=ml6=G}!TOl)!m1oG!sA7a1(U6soSZ3AkGJ%CwR@O3yPGlDtGeZt@vF*^m*oKV0E%;yCS07Wc`*cYaF&>BkaqcdxDd1%oFBItyRvsYpAw~d<{Z?GtJ&TWVI6CmL%!Q55@9$yM+5vaZAJPHCJ?1d8^zD|wtJi|JGXGmAn;C_8!N!)sH78|i}@{;X7`2ZQo%DUJ$C~`AIknS->x@DmDE|Yf$@m`uqz{=hJ0g+S2$u+EN28ql7iLz*HOo<egh@Ry2)xbk?UBM;sP`1gqm8{8<!~05<4d<yaZ5|DVmz&xJ1c3uJiL!-0zfxP;J^r~YMW8cEGuXbsV**`DQ`-uBEcW6SZ*{nR%-=PJ%Sy1|beOW&qD4+Hb`*eE7rb?Iwot@u<pUzkuob6OsF89*IpFq)TX>Hpr;$_wX853vqwvQGOejQe0nFG`3@D7Ob^--@wo#zKu!t0HE$rHswROM;_~QjNp2PTn1qShGuslmdVG2v8>kC2Ab6q+(^u|6Smw8$Mn47=@7W##~d3G@RF0_1kK~q<tLfmTsY*2_vNdrsy=HDFZ8pW8>fKhXUJrpj(O{^}Y$2NY(-~S84PwG`1X4fBcc!iH=L#%6jCgw8iSwn){d)0~&FXBD0#jVnxD782EQV+NJXb)&&uuL&OWes3CIpBG6WH+xxOz|o(2FP}%Y0YokA(tsQIR?>5JGiRY^qr0n_}aQ-kLYy47)AFmOMV|h3VW;w7x?i6Ue{~0nrNHTdOu3`T|h1ku?i4;4jPb*N6~#V&kdR7=OG4a@355A{NP@wM>~%pg=7GX?rML0d3^tjU~uCtD9Fs#un2CH&i?i1%(cKsQuRa5kUcjRP#umD5*u<8NGPnBH_;&DiGJ_`8xV_v50`D?)c8(4&LB^M%cmH`V$5~#Td}A|AfIwQ!H#D%>dhf|txuC9CQjRQzP<{IQdn!#=v<G+-oOo{j*7aF@D?J(ty?9ICC!`=p*VWk?`7`ZVilJzgUFog!$5C9)kU4oW|BHOrm~ntt`?{K+yREDR}jgjbg<Vao<V9N6fyrP**b4!XITM?wjgFUf39hxv-@yz738{OG&mRnDIY`yrzzyPIr)9&S?%LI;iQVReDv?rpCz81@X;c%gw)<K>lAfU?yPjavW9_L@=(`2ZP7|`+lXKjFbV;n8ATCfiOePLsaC!J!Yc`o80q$?RFF8Vf)4$H$w5qJu1^H|Zr6_<=#D!mH+dd35}#N5o!^XOUvlA-+rc<3&jD9KZtZ@99#~s&y)pnhE+B{Q5HRZTtq|fTYwrK1ke4QD>LmaAx^9lW*n%%NM30Xo3k*yh3dW$S`31(_?tKeku!_|esG)^AjqGnnoQ8E>X?sBbyHfv@Hzs6a1);eC?U@ZDjP&0(EFH#{zqL{bg)yuy!CRRcF-Pa)v`7wh70?rgX}3tzk#G)eTuRJRce(aTU>=0l0AuDwDB#-35m)cqp<dJqg{*){s5GFSWI6m}XrR>s<ptO#b^WM?$Y|U+OVfsfc7HK0r$v{yP7OSd#8${hM4c#`oWT|J{q9zAX@hl+CZkw$ko3tcXNWCn`QXPP5u7l4#4jx@1c7MH|Beln#pq52&yIvNRrk;PBc%uLT`LzcFnDAqO9_}`U;ub*#xlkiHr@#pe9|xghxWNT6zIH4hV~1aOy~p4@EmWPRIm0aJH;k&GPy4dz_Oamp<SoWv+SjOo2TDd{fMt}7ttw|h|J*W8l_z)n4@8ha=Xj>;UO&(J8~4U(NSbZFt9CU#Zi3t(^z}JMxylZEOl*&H<If1pK*!f&4x3m@fg*I)gm%Q$Y7D4GE8<$$_&lN9(V96(#9Wa$1s9JnR$8qD@2nPk*-CTGv=@0*36h!<?Y>-&kYH!TuqIlY=B|jVs6^Ph>8$zyQ2NK&IP59VO|XMjly_5o334UyfUFe794Qk&O3e7$3stX0Vo9?c?32nY*#BW>RPA~qx!1p4RDK2$|)G9Ico*m2*Ycvpi{c)7&hB)jhX0#S+v7c+ctV;S@XsR?(Sj46JVwG*jX$qdh=dvwY(p`r<ulrAYoy_@tKy*OoO<)LAbXSG=dn)Gen3p239^aG+{>=dH}WF5e8Az$U!;ACRPXn)V-XZU+wS}ZtbKHE0zU>%%YA`9=8`LI&hj~D0M@5=m-+mY(%z`?O<iY$8}`>sP%!0B-I~??T0_dhIhP=YQIxX95A0i7ZY!aNN4ps>_aK+sW4^tvXSSZfn6*zo11W!@aZYl=?~X&UyP`$IQn<TMTWf)9ke<?yEYRQb%Fk^oZFz=RdKgYM)=Jv#<&-J&~<NYF}wO4@DbvDC_QL$rPr831Ulj#_ApaQ%SnQ#;^;b#`NMw?G6_pP5tLYCg!H|)hue}&n&?%_zcXqbvGaAEk&G1%S3-*O>pcc~*;s&@izBDUqi42G`1bgo?-iAlA`ZpAD=l;;!N@Xm)fu-}!hnX+Y;OnMVc;Kw{)PivO6C^aK$7@u!-b_KB~)<$E+(oAu3E@@8@#LS<MMrvIdU+j2;NxrpV7f<b@zl*?Ao@^k}`25a;zS{AeWk~>)s6OqUj1{h@*1wqE&ynqLXY<QaMpAw<nDsWp55Zku#P}!eu{^GE>OIca78*TyUE`jAS23FMe<$yz{}CJ<K}?D(#$_|BawUR?CEa20p$6j}omhu0^)zy~d%i7%gD(C5D|<b^JvtGG7~omzlwP5M7}@K^s^A^#MSvdzq`qKy2J60#|OD&3_ysRyO~&uW7a5#PC&<1NFjqg4yE}d%)nai_@5#{x?udKEZLe_R7W0jzxl}@TxN2Ab}0bCm0XwMUXpZWg_P#wej<p=EY5GLo#lO8{P!L(BL`j8H_3OF87BFY_GOJqJSRfw3Tz>N!9{fEJ>05o#@Cw>94fHhTh9JLM$;(I;#;Xych@FU6|AG;xd{GH%&^yiMsqmFE#K7Xw<)gqNQ~~n9miE127$&C-DKXTdtOVOoa-ScznNA;tb-@*fS+}iiX1v9mduvB23R+h;X4Q<G5sn>~uY#WFG%nYUf_CsaEHFE!4%|zFCcHGBc5yj3CNvMw;K_E{nihPQ0R&?9OzfG5yHokR|{2-LV0dx=6}&OG+2Bj2u*JuaYY6Szd0|iOQD1S07i4LHTC_z^xb&e-io66*Si~;)s#_(gLp#%507URT`bqks@6;GMU4}S&_@AgE2kIK_VrxJmL*19Z~0X5=ux>m50{7r56%JwB*W)OC6Xf57r6uF(^yT6Jc%R+nZJOUfSL@x<5ohQ(LP*>Ac3UPeOh5iDP=26L~^7wuXpE+NbmVu_AEKnFLJ|yb|tw%sre(jmqu0V3VT?1P#^I(TFblvIn7k>~1eUoWfw?R5(n6ZepiXt34Z!D6PL?-;tRL^L#|WEfedq<B(g}!Jw#MuRhiSFoQC)$5q9eP7GX0_D&d-5&&J8_eN|RBbCw{KvAF_IF{qxX<#@Ydg266&mJ(%*KM`2uRVENx&=<*1PbdZ$Panuti4g2S+-Ssqcc!O#oyEaQ8~n5ju+we>Wn8URmzYe<7LLou=}ASI+5C90k?RWk^XcdpQ>H(+C*P!NjS`|Z6N6x9O|<B8AWz<8tcm#<pV4Q;g)H5*$J|dnr<-x&tBqU2JNWP1k_V>SQ#a)^@vhqFAFps8-_N~;N5fMZQ{ODqfODYg2&Y2oP-N9#p~KMd1JAT;{Oz6Oxx|tN8yu;6Hqp(tLeyJ=&FvI>G*PV!vtRmAXuV-Y7@}7<trX?lU>nByaqZzeo6j3Js28>FLx~@H}sa-TrRWx^qL+BOc=MZ@P2yrd)AO~bz{gOAvj^6UpZ2=8HCU0a4w2To=>*p!Q_I*h%qm8s!&71TY@H4ery&9XINaaGve_k0%n#@dh&fP4W*v|B#`w!j^(^Ai@DZ+9AFo(N-Vg{E=CSGVU(Q*o?%0qzB-F=s6=}pcAUG*>o&nU7)OX)II}()yd7mE$S&JprX(7HEG-+Rg`}Hp4xpAECQxERLNasXQ$nBG>awR46|ucGj}p8%L;L@z2VQF~A!4`|)m4gnv>hd0j5^5c4M3^y-*LR50eQLF)|33_ZIi0bDmoPtuEj<*g|c9#rmB^UlG_;=$`F(;T~KpN0m2CgZ3+ynSc|gS`|;cP$}{+fc1=~_)^=EE0zpR@$DQgg0sA{P2am$+wI<OWW{S(f@WWOj(Gsqrn`z8ZD><2u76x$THyCM3ST?5f*dlD;VjR@tGdy*BXOfzxxR&0W8rw8iUzh$ogN}l#LXhZFqrKIQ4A3|nWjHKP&2AL6I>jWbt<I^LO%hvr^C075#<KoJymm%H7DMr)c1+o1&e2aR7L!Ane_g@c#vQp^uND8}%q>%oO-Ac|-Lv%6H`hleEaT1u6-F|Tt#S8U&6Wv3UuJ?>Po`z-n_y1e@K4X*i_RMa=MGZSi5wQW`jM(GRe!-Z8j<?fwJ*_7S_Du491ofE&R#S?+I+}>iJZR-gR73{!)J;^l%9-*;9u$x`+Q#-31HT0kh9X0K-mtiekn9T^oQ6ra(*et&?;SdXT4nKrD<Es08RVuw^QK#7fdr(`DZPyCZVAkMUQ;li!x<JD*;I!##ASz?<N)Oze94xEnyMhMzJq-Wn%nUMOcHgV&b3zm$j#I4o1=-)_U5)GovLjz12GH&4b!u*j7Nsh8+TMR=Yqs%~#+^U*^%-LPzB^!F@u}@fAE`K>Ta&JHvyg+qyo3{guz5doFfs{Uu7ZgqgJiQSd*6AVPvAfC-ByN_+5;L?KZW5e_lPwNetfQ`2{VQi+5OuHXj+i^v?;!Z{m?z!Bh+s8HCztOkOm1HRWD-_?#YXSFtO_&P2ODsb2MAz9rcS>l2#0)ib^UfkJi4&(+oK4E<P?gpiD#-LDk8RJK+5fzhW#%;nV>l<1D7We8byJXRJ-z?2LH4;-aGL43ST9J|Cj=#~XGLemT?Ga(wBUno;1`SPSClJFSiXh*X_ZZsk|6Vi$&|I(t;~<Uu#2g_z=$Q+Kg@-O4u1Xc=x8j~HTfZv15|ctUwq~LNQHgXv10dUzMN5v2m}`wDjZSv9Wn;Kh22b*E1tC!|fW{tcz=;;td@F?Awa14l(cJyD7@#@Nu#chm*hHWBPTNRepu8F7Y?{oBlK+hs-VTV&{8@`jY!}lPw&tYrxJDlzztcK=lDRW0xT+ZfpgX(IplEC-rqrwGmv7%=rcfMic{FLsxn+)OsN@X%F5I+kAi#b1bIZP5jL|uJVqU#Y%p!}Uu-BJUofeI^G5XncoU!<pme)v5=t&YzeVIY6LV9KZ?S%2>&)5gA9d$tmbj(w|S@*5FI!kXM7rCaf%(W_qw#<k4PGkCcdmFvtTN68=3W$1lGw32TTO#MMiA@ya&Wz!MO#xqVFb)0{in2ZI#I@na#(|c^yA42rYk!98{$<lZF~ZRlKT(VbV6L1&+|)cE(2V+`wgOzwxcIX5H&n=*Kz&90EctDCkb@!U0WW8Uqz7&(gbf-JHt2wO!-P4LDUs9=$`06L<9&<8+u3WW4bEb3!kW#?2cVrYKG>M?xRyk^3L!Isbx$H!rQ}rJN$t*(DKFYq#lReK{CSw8$*rqxx-6bHwspxBFwO^rDp??{>%dGPDvX<T#fIs;NG$Ml!5guWOdGGe(L*!1{=cUH6>^_nrPe>#Pn_j%HH#k<=-W*dnJt^uh8E--EnHt*g27nrQ{jEc2b=~hAl6FL({2*1d}O^GlpqGm;p#s$#8Zhbh{8Q3E{c^JXzOUfesFwmVz8*Ci&P^e$1=S)H2OLn3G1q>q(e_3xVkM34!|;HGpU~l=90XT-(Pq$fD2_eV0~O%%<8if59R4geX2&gj;0^5+`yXMyh|bq%o7AkYu!=oL!)0V$deo>jO!WK^aoN|_CS)C(yxnWbwt$_=^st$^)i+aZgMk#91uL9G|4cyOdwJEY&~hG^p@G{C5M=+vjy1o@Fl&!-jEX>6;6;l1;JI@#V|=|!X|1#Y}L-vVmk-mtm((old4#Yaru)!cT*+l$z0(5S7TVfPSh+x=q~2t+U_utVJ4Zv)}rMj(WAwL%Ls7OCrr7ZNyDsNjZM$)&VNaeBmiy%n%=G$C-aCx+A@j2-mlC&x+coMwA5ab<BXWpiA6u&0CeedD1qDwAzp#ZBFNZghz6)nOdl{^fE`F%3QP2`T?<HklCLCzYgmK}cq_wIq)bV5D!f0ajtkMuh(&0&#@I+k9_VOmN@0<52`shIR`7-pecA@`zmQkIJz?V^*tx5c69nwDp2}laq*Yv_plFP^hW7Is{=sx{{WBCE)ZDzKm;6Dk{Byt?CTfMzR7G%Q><K1a%%dD(y1_lZnDuIO<g3I65EuGQ9;+U(z!nt&xFGP>tp^{*qzmt|_a5y$4c2kd*b}_2kUYB9qe45cAr0=r!5Wq{y^qoa5rPfoBmeT6Qve|iNKn@EOh0rKJcd(W*ri?!L>IEpXP)B@fNgF}@-(ZHN1&c#KoCx^W3c>DIwpBJeQ(#@w)-KV6rs6(<;ewb4>b-jE@1O6U*(qJWo?;6&z!57st8x<yy8A#=Q?+6hF?$a@kbYQ2)J<dD$0lIZhyjTF{z?shu<p!Xn4TCTij9+xA)vOd38(Ct^dk`qy29(gZ{&$oe%twvyNV~Tm@}-s&g<V4eUa$QmLbWsBx+=DL*U|Iqw0E$@<U7NKHEmfep}|ZP7dYQ{%$C*hb2gsvwJ5XB%W?sa`nNX8EzxXVzetG3Tb$z)So`%lNDGGHDgQv{C#ca4Mmy&J01QR#fi+Qv$Gx2*?yP>%TM?QcZ-uhM$n~tR0*U8W*)}y~Xe=d>Z#p*zB3(57D_NI5!fFcvx@h_y}^atUI0gA-E;*8SZ(#37G^Y;T4ZIB<U`dYp9>7&DEeN^08Jo$Zaa>Dzsxy4kIyES;E)(@fwZJ6LZVjDmQ8ospsFb$<pVacS<}+dR+s;L?ZzeWe;P2UqIJ=-m^yxSmNv|9^jq1v9`neyqE~R)Yt9luD=o%3h3wWAohK^;3pN(*tJ9)<d;2Hnt=78U@WW>t59^wA<3pv0jq$WJ$1TNuhDv+D&gk7_$5nDn3l}_Jp6^97J6tjVNP-}_899^;@y_vi)3Oa{tuea0aGws7zkHCLIBv16zcF54FHJ-YA8ciZ=!;@3s!HFgi}UbKzJbJmo{nDL7asGgCYmBp78<B;X$Q6Ei6NT)P?_WQ9l&bq3>-d2Mq(OjkkLVUO5u+OT{s1H0UJb{his7pmOo3Z6*&BW3Xs4M@bljW2@k-onm0b^|y*WJpz%>{s@sw(aKBix!e2g#<<xZ_DBBSL_IhG>b)G}&P*@CG&$^IIu^4)9dNnP7=@LP@x6Dn;B8lG@q(`>XHs<N?U|TtOv2i&R?>6}<=UPRzpprO0>ah_<5}DgnYcoMv-H&9M&$QtIKwqJK=$rFm7=G$wEPk57lEE*i4(3~hBaY{f&+`|oE8{DIt2<e93#B5(NseM3&L&wZ}!RLv1&v9u;Kq^A${tfbld@HFpPj^3WS5mo!2zUh@mv_n$Izh1FNFYBk%eIh}NXiv-FR1PT*uCx(v(E^d|82MRR;ao8giaDSu9aNR}XL-NwYzaSpiaFY6xRza78KzSdfJ=~^DF#^4?>fbTVl_x)a(qcs({@-XJG6dw+jMvr>=Tm?QOAp1eS_^7mk(QHJtP6!XI_J8oklLUrhoBIB)9IC)lKB812&9aE-18w{R=>ED=Xy)^~5qr;g9&jf~4h?Htb6XDL5<CwaIcnCrn}gC+(IpOBp_rT>EPOiwX`mE@=Rk5UsAd#@TcuvF8=7n)LKVR#CyP-L;!&*8YlE2)#8<l76eB678w{buf6Za9K{mNf>r05zB76KYsZ|bj#4FrS<NZ~KWeBqaQL-7Ee|q7c0F5-T!`=gw5*S|?&!X)oGjkOm;!+_~v6rDT<pS<wJ_6Tm7*t!j1nlKLd{KZ|c~Cm|c&lGR*Aio*-Wq|fKx>^BL8JI4%Or>?zaLB4P-=IYTpTYQ?>{v$XTds`B7bRSJ#r97aeLYhSoc90h9@Xv32Od_zPLTHM^yvNGg#mdjJ406eVdu4JIY4>m=hnL#(=*`MqKiQ7hj#;{|tn?NRYz4a<`kCFfhyHK#mVbb^4;V!K6t}-$JNL1J2~v1S>S9>XCG9tU-7jpsr=M?of9EST^@a<MO|vmN=2zByF<9ZXw=nC!H50I;8wkC;f7oqr3h>j5m2t3{0V_(0$37{=+2#EI?d7K1E6W7{>uXNKJU|*#5)e3-8~^e)W$s>4g0Sa$xAGq7FTT2HeK@BHvD(w703VZAWqEq8EJUR!PRQJj!hft}b|fT+LO3O|lm+{v!kjKF@35?k!VRTpHgg4>|*l>^TlWbHWgqt=)D}60kq@PV%xoEG#8`9sT3`l$y?jrk%srgy++L;ZSz8OqTwd8Kn_6(0!u;@nVRo^BPOfS}MSL2@$WJ;69TqcDM|Qk*(6gL|1pxn&nM~3xO$*wFVrG)8Dc*lPFxP!$#NeL7EF^1|SiKxJ{O2yohWMcwf67GS>p4>=Z;`yCoOYt3x;NTjXYyil4i?T^g|vwB|d|lf+0OGd0NyI`V$sVmhJG-pZ~YR8#lHnhPC{)YRdDznJPM#j9$X<b-f1SJt`7eL^4&rG9J1W``g+!jUhu80&nNR*$=BT~>zJc7~mPcS*uIcNvCF8N%Xid(6&5*~)L_7tgakMbFFiZ{;!w^QftzgryM%1w!SXxz^%GO3}1JMS@s{yzHZ^%lHZHr(ojh^bi}=1??sCGd5q}zrb%ZgfI+T?MplsY@swB<3iL=MbHop+i*YQAz$VLAgbXDGN-krpZ$~1D(soPiMULC6;^1ZA^CUZR~AS6VhYK4kiZxi+L|+3907ZWcoxTPY1t(1OVyZV<>qlUSY>nWevvd~J9k5-W4((fA^L<X#v$cPd=NR{&w_mGwJ3(&X4a<)p#nkn%Bkm}a?bq~h>t>3tk~Vg@L9Cj8S27}INOs?5S_X+fMP;mYknyJHCTVs#SljoaDaCn+^aDR5>%8?gEREH3M&uXTgmG6n!Cvg7J_}<qWFX#cTj-+cmwpg1-#7L)&j$jm7Qe<y?B?`ga*4Xidm>OcCpI~xq5y(0!niA+5w5Un!;B$GGh(V)ZlerZ;dFJAs7%v_LRsAIVZr013C+ajU-*V;8rjzG%!kgRSalF0Otg#3W^B}JL&_9z=&c<?VV4lJJpAj``>j5Jlxpp%<CmWmm=b5!D@rrPMTMZZu}IaMf}|eo!zSH`k}R2OrfPEWlmBBB52tsQv<{5U+9OGAe1ShA;EPf98cV=zEJFW<G{V!Cr_<vm611YpCmNp%`(OVSNjB8t8p9j_FmnH{qG$~_SPoIKN^7V&OqIXfk8PUlviiG(2!&NT*2aHhbxnT7RQCfeUn%RIG#?IPuGh~7lA3h%p}6iW(@QLL4}B0=usiW+V8BJlXa6_;$)8B$Xs>pcx{S4EwD{GeJCA$mq0@<7j(X(;z!n^8&unhFV$Khu~r2(3pTQVWy9r3ExfK<h2vnD!eOKYDqy{<y_mf7p~F_T$_W}M-4gt9S1PV*jtYn-8*cD}f#M{RjJXBXmM;k}kZSQDpit6r`wJ9H;Mr-|p=PW>-2$YC*YfX&YFKDAp5rZHp<0s|N>2%}-<?<!k&eapvdrp{2aQN)D{ce>husqq7h>TcVgCsC@!yq2`0Yd3KddN8PbU5q^*r%XBD@7GTk)&kOxO%=CNDlej%#u)s(}fKeLVe|lFbUCp~f$5{e_E+f}AqC5<?`UO^@wcWd!E<WoT<pbzTjPn7S}rrB*l7J8qmc2Rkfrkz4B4${Go_g~JRGE5*$N@^;q1WqnNJ04V)`2r5FM;T0jn3TgK1Al3dHP9VZbCuCn#h<6lG@F&an8k5F*NA}t0e@~BLF9qT36gHWaZwe<H8pc7_D><#s`&n{t6p48BhA;O%9v+D6&dVv;`+J~YG5bfIoI^g_4O<9S{Mdq})GwA9CsdS%KtvWM7l{D@5;gS<td#kjidTW!4ev@9Q>UWHrNx0dq-}QkMo3K;4Pb|MY?Fn6?5x4`BBRCIP1p<x(+-G8--PW+A$+F)P-WDNTGgs5${&SQ$tbu^m)nPjs?ZKvA%Qlo;^dCkfuDp{6o$edIXTW7;41eM?5LT&Y*Mv1%t8dOqjlZuYVNT@+d-~qnC;+&hV6-_ed86^I>!gJyIR9=s!e|MIw@POwg%?rgpmG+U(O|w;z3nQ;t0s^jmP#lz-|%87Mb9Qeu@;+l%e)e05u~Ww}ML}^txF2+!5xmb5lx3!%yQV0+-bmrVY{M1dpT$<gktc7O`;-`(wlHo6_?Mk7rJ@)*C#BbQFgwR_jVjU&?lUY;EPbl19lMAYnFTLzzZLL_@=QFRE)?BSyB%eRL-nRQ%C1o~pehfu5vTB2DK<5?y*i2f<J(^|AoD4TXX1h~W4b-jnNK`Or4FZ-In2P#%}R$pS;mwlhodNQHD(Ef9`zObFJF0tbCVkF@1UiYk3+GG8VV6W-)()DUV8XCSB%!UTAquNQARZz3h*_$M-eCwsU~Fgg03r_&6brJ6zL4ZUmKUCrl-*v8P`#QlNub9c%GSoi`k@osa6U3&$%E!5bp7fRM~hRc-TEXeC<+T4;C_S_isB#%_+aPu{Ex=79;y8Jzj4a;Q2AW$aW>avT%r;kzm*IngiL*L*|qkb@pNZEujG_>H*W4H2Gz%Q)!)Fz#_jTCd8pbAfDZT@S*3fyzTECWS1qC{`c(UK@Mqt@E{hzDSjHSmxyQ#m%W;&Hi*kHpsB;?S-&{p=8zc+NkG54+oK@UpuMtN|ha0CemwBh5!2&74W-ra%^5#l{G+>df%myj)*G9aUqU`g@T@mh;RWFpVdp1e?Zyo9`@P8G3&Fn_zPFxe^#?JSwgs<Ps}`8N{>|K+Wp{gt?Z1O>g|=(V)xY#unGZ!D{74o2r-j6k$4Yl#;pGG<<NvChVdjymW_)L{;5mHdeT0!D=Y9`Q9I6d9uf9xbipD+)H&y-H6w`WZfQQO58`-8FsTspcD%?u8=qp0apcpmqrP%E{nvBByWl_juamxLJKarKvI-WL3}T;vjr5&-2naqE?Wv>MO+HGU(9~pyl0Erwc)3XbT3L@LvD+-2WKb10rj-IL#)yvs;IlXGp5pvpCc;&*I3?EMb>Vl+S#0~UUn^r<^Pb1fn|6${#yzduVXm^Vg1@tmaQ)DW&NuJtX*U4$#YpG44_|%I5cd2BY`&9KB20|iuw&mWG}&uN%d)?dw>QF52R;GW1<5{6hW(03B7_fW>vilaS<HBE&WUr9^UvfGSh?`c{rIAIJi>}AQ(Pu)hUHqLO`-5w5D)G%R(F;Ll!rhoh#h(_AN5tXGs0&e{J6vB<+gWYA1@uBL+FU@;^1ec8Oud*PV%_7;Fy?=|DZH&nAK-8pODQ4?8@yUlEX+=B$&<<yFWmh18yA=(riRhZ>!@pzfR8PZ9{Sr{ItYwv36SPQJUkDjPcV5;<EH5<yS##3IieWQ2_|AfwUOAAHDl8oTYA=ps1*-%^FD=LbxK&L`f%N7?=vYT7+NXNvuoB?y2H+8(^@((e2E8iXRgM+Qa<r_XeP8=`F7c>TBSKINoh{mZ-hGTxWlJ+<W`Jl_7NbP$}WViMaa>~O%n)-(7iqfk<8g~(LX=NUS~F~;}mJ1G$IFv-rJoB6@SGSZb;GiF<nA(RB%M?pfc<13rM{Ow=o<qhicTENmP_>7eg>A`MPoyb>)HiBH1ksQUaWs=is%TnOH0&h9jUYup|EbTEX^JsA@CLOEAVXAUOAGk>IlgMD*01VoXLyJb8e_FN*S`jVqyntr@XusWkl+j)(zng$0C9gk$M2Gf+{e&m3U+Y)1(CHwP&M&!^vy_MoZW{}@!bcw2CjRi-wi5(t<O`}yLyD@jJ&HzcCYl;;E9n&!8*Q(Jqt<>Yj#O^jsDnys0}viYp`P@y?gC1oB$$0I82Zs&;P8Z7X&daa;m537lDbZ_a~BH6K@6<$jRGTf>Y2e>KIgvGrT<Q*0=pWvzV!r`--=zJ_BM(dgXH%TT$=lQ1UW&Mrqu{lEI_nr>55@~vSedSfJiWejn{pJQNL8|MM(xiXvhG{w9<QcK_n&vk=oMEcYefmO5>*XB;oIQsh})J>yk!X1;E3&TyHZwDi74ss3*k=H!Nq6UB&vG7CyR)p|Nfsr=O}@u}W;&XZL2`8~DW49~7|HhCIfvc^k_&XzaxVuP|b=9fY!P=Tlzi%s1M<r31?fv*&vTSmh&qQ^$MS@D9W%)m{*_7p%bw<|F-g)NWu9Vn~syLS;%$k#n-(6r$Ok`y~e2vq#WzaZ-<D3P=JhyX6%p7<oHE;#Au&th8%jrNqr)-u!h#6HUeYB%>Lrm3?%=`jx$T1Z>L199S@mXWR}jnO9X*UVL5WI(z}XK*z1>p%p~l5A#+irlYyxE~pTt#hHqCqZFmJ&AKzPwqSZBaEHQ8GLL&6z_bMwzi@NCv}k7YzSqzv_hnvHdjiBvoSoMkUCUSmrcFz2k+)58+Cz^Cx!NOV3y=L|T0=i(+9Csl#^ZMUR}txVa4=)q?yv0l=Y6N9otxIQ!o+3MMwg^8XzfpKoXrbmn|$7}vKRBn=<W3@LG3I5Hqr1WoWqJsYg*R}hPe02H)Il*Q2kMhj697(zRWwmUiBNplBO}oIFoWBi%z+~lU}>oR}{1vpzx;kTdE+m08w6#m16qHy{$fj!~jUJ4M+*pBqGJ-^@lMcU3<OvM*h$?tQI~V>>|0i{@yHZ7iCZ5i6Cuf&7SM;HG&sTdy^S?T+55urC=>ec^#x1Qp!FkSxp8DI5^_<x-+D1Ib|?Q=v{=F<_oY$XpwcpqhOZ4Y33L!vg=L{5f|`#H~!U3rmN80(fYRU;WBC)Q+)5AkwPV*3WjNkIGWQk$Y`;+(N*w@o&ul1Tf1PgJ~j1|QA4|mmlK%W|Ie&reK5$W3DbM6yf`pQsT}K4suOhw`#7PaNg!&W=3<dZoNT%JE=`vM-E2DbZfYs8DGC{C`1B*A>EK#da3MLrTrJ69)60eji9f0XoBO@^0;Jh^)~{Jsji*MHZybnRkp1f`H%GKyiQB7Ing%1b>j($_^6(;9lE{sGtz%*MOOCH759Z8+Z3DYeGt((EzK#}r3^j|fk<~&2=kx4Kwud<G;aq2BSx@VTLo1)tw43WRCo*H-pqv(YfCZGhvZrtf9z*q%GxM(CiH7QzX3Far7^L63Myq{$@i8M=4BAUW4Vop~%IQ07TNRg>RW(u|=W$1p<K2%VmyaAxdK~Xcj=3y3GP|p4fcJHPOn^h{aNDl@i&q7EKH{!<pcgm3C3e!v1E2gCuHVVd5kjob`mVeaanGA)pfY6TYWFWCC@D*n4#RU)m>d^%zAeP2szhwi<zR50aZ2|t1du0iI}*-T=Y~Ni@ZsuH?Z~^HCCU$QN-j@3Jn0d*%z}@fEZ7o2P-{w~2KXfx6%T?}PF9JMp4Kn`-cqq=EVHhPoes~-w}}QCSm6rBkYA=5H#^dX=SG$!DA>viOHt@co524jYFadTAsFXx^Bpy{2ND25-~L!Z=86l2C=-ag&V!#k%^$5TCqfK8r=N8ouwywQ)dI2VJ7LW(W#TgIOHbw!(cf9Y@`qrs)lu|!FnD!NC|Plg+%L#&vNrb3F5aM~79toYd@V44I8i=%1}cjE{VMnvWNvnb(67WS{!aNpMaQPoth2K0$4M-iwT65ZS9LaevO%Zl5KML)GKPQ6DX-5ua$GB9Q9JzvExF<N54(VKLk*)z&*7C4Kj3**hGuld3;0glc0*=Sy!6Y=nz8YB{geRGPlAKHWXJqoPr77%ptvdUvR6}}bu*)$QXMonU+>TbQhS=2yCeLfcc5Uvg8jjtu=_;_pxwS-LGP=jUdMAN@$9NrPDRMc&p^ePc`)PflyPxPS(nR>B2S{vymiA3fimQ<?hm(fR^)Hdzhp0{pGYtEgA6j#R1)Zqo|%rt7sgBogunlj;Qgc2A01oRzG=)9p#6aZhgM5~2%A}9--^LCVu-xKckwi#3gXcBAD~~dG3Hm7+jKTak?-BAzWfqh9&SGkt{EC|cjoL?rjy)>PfGoS##YA=@lcr;vK1;=6-Y=pJsHn?^+T41fR-t#W6YO$KgzYTyf%LwY~#PyInxvRD6JYR6q(egNycJGdL2%E(Qp8LqKu`Jqlvc-%Qds~T$}f%4KR*MoPj=_&rKNLO@Q=158&f(=}&3mSg2HaDW~gB%k1rFMLqFsD?|xQMPq2aS3LHGHrO9_4%S|y8*>;Np`K;<q&K6SPx1OP=wF)lFxb3|hFazFv_&HPtN=!=a*sMLdF*!ZZ0A{DhMsK(<|?q;$dN7{1ZwE9OflCVX18hQ?igGF{+o2<)A&V|YD@px*<AA%RZ+ymOk2JAu#<ec81Gvt1fSpCw_)DgvsH#HOFr8-+A{IKgy1&#9O$A`5=g~lVMTa_y(};>Mft>7Tu>$4x3n81neeSPS$dzpQI^i&04f7v1@}sdAw6I&n~$uyrdcQY%YPh3IjNP+lqBhFRAJ`JwB-dBchH(|Qt0KU6;KE0Rtho-s_nHvrfHPDoB$G~DKer1G7jN|Ev;^YrdFd0x1G@#)!RGQw}P=n=5W+PXTN#$33P%gm%bnm-nsRmmbvK_J*ujRs6o@+n2NuKPOnUU*&YY@eMVCotJJCESW&cfa@=<-GeMh`Ln#l8((a5Cd1f_zbeB5ybv$rzd-4CaVLz_fhnYgd-TrH08Hu?bHH%zAP;2Kq0%^F&loU4aU$^NWSVt-%DW9>3wx`!KB6Nt*oMZ&2JqB;@4jT~Iziy^rV^HQSn<|CN1qZlV965t46y>cjCev0Xmc0G%p=)peV&^LMW;|wd_zXO$<szvhIIfyFUWQU}t|{<?`oM|4_7w)4kWC6o9!;8vl2{4R5B6AHRz-m<{DksC{ni(YaeM5eebBkwd^x6q6qe=)-!dkw9k5>_N@mN_vNiO60q#(uA=WIhoyVo3=gz-RVTz*lsFVh|v9tHO($H~Gf)`DWA>x!@I@QuIV#;|$?d$^-YpK?8R$L;e<{whKb84ti@u|=8^b5hWpz#O6zzsC7hipnqHXio$28K7Y;BaPdOd8WaHN%WtvVXc=BUWKW>nabSc_<KF1HzH@j?;jvefsxdEKounOdSMj_UtT1;7o=(2Pg+I4H@TH%@V>r1HR@^(7qzdO25a7s_J`>*Eg2pc~mXWTuiEJi`5l#d1CicN|~fgk=~Sqnz6kx#@G->cmc=)x&o{Mm8u{9rurzT8ruPbOQgyl6n8j46!x%ZJwgoHiN%w^RR@vi<0V&+z{1v#{`gq6f?~p8GpkayYL(hujUrXcf&g6_SWsB-#s@{M9*m21xm;@9a4M4v9Rs+yh=3><Y_+jWP*+QI-WlFmGV8w?JTeTbrApE~)IN0CUe;O^3#rzMiUMOp`=D5O0KvKtqAp5veLj@{`tz}%X%!Up0R#w^P%K0!R0+wS)1GzNVCIin`7$kps#1{D+OSb6O@nKglt^_FiBEonLJauB2k4Tfj{y9(iF}Yqz`5l89VPJl2Pe?;S>Oa{00O={0~@3i1>`)y1^$vN3Do<T09L>S+TR5ncnAsr(oo*}f((2VFd*XyN+RMXP_qCQIOkNw6i0z_3H4ki-M|ALCX_z_pDVsppwz$7ge`4Q4J@GIkUs!nGJ6053WJ2w09VyiRc3hMdA#a}3;>D@9{doS;v1w;BysZ06(r?RB2hAlzzAhB>BEFGLIsJIFL`*7z{!(rA4_kel$}bBh>OTALOCOK51nhLn)L7LV1k6uL+bGz?b)E$&`H=GoqO*+2`!<F3ogljluFm^@2Agi|L5+)1;(V(T{rAF>2vYj(fFv-&B5dyjQ`QQBYZtwj84`!8$t;mtv=;XcOR>43h6^PU3`!4b$#iuVSKb_g)qJc;d^p+KPeq`ucuS@F3xw?mbUn#->^N#r#@Z3=nbbsm+cxx=UjY=!Tsl?|Gedt^B>1aXZ+|+PU$AcLf<0i#+2RCIsKpSCxuVj;e1Npx%)|BoUSS5%JO2z8RgVOHeO7`t0=%!fPu|eX!rvE=~Wv?>O8Zq`DlZSd{MD|*}~1NEwO7}KeWt5?LG}g^tz8xR76K((dn#Z)rM)(rp!4|l*1_3oShbLIO@dA70VY49Fu2bGqNrg7b{{4u%E;qX=RhJ1Vn@gLvSDwK?DX{L@7QeT?sxX;d2k6&)8JHO-V-D|6-g_K0051H=WX>x0JH~-HeFvKb^`rrR(XmKhEfMI-l=J>G1zWkMI1&`JO(P4$=qTCv}HYK6Megn^Zzcr9T*<qYYz}?XO=>3VXJEp$m24t$u7ph{KdtaksWgg+iXywoc8cpwK)OL-S~ps~8$QaS*{0ln01ul2ZnyRFfd8AC(89&5bG=9v|KVd?<NVS3R2c&}4+R2}rZJG-iWF=n{z>JL^%%GXFfrwOsQkT%+NVeC^Wxe9Hb}JB9Dv)cmpR_%ss5!rqeDO3Qlt6=H3@DklTO%u^EKV3Ux*5F(hs4<NP*v2v{Z3@eA7|G7JmK$_4%qQuNqRaIP(sy4ZVDe#MMEDv+tDq4%qNA2ExQ0w_Xg$4Dano5-GRBL6vu+7mmZLQF@TvhfRtC<O$@Eu$?CO0<Nxpv4jVWIPc*a`hJ$xnx(>TfN{v=Kods5Sn#Gd^8^@I`2>1-pW(f=)ADOtUDAe#+g|`f-10u-o^k4>m*AiW<(2c>^f<wZl+*gqaVq5hcP#BDoojM#~ju(7H!xyXOwzNvn+xA$zraOT-5yEQtmcPgJbXfnlKp_f{CrWnp14Z8{`mpO~I;;CpVmCn4;d`%Bvj!@O110RvPb8~h2SFY=Vh)A-~@iAW}s`QRQV)F=KPY==-r;wBx8z|H&7c2}V;`fV;`c#$Z1+k|dUdCyN0+j%YaTqLT!<^+3$AUtKBb;w$h4t1KV)ygpP$Y5D@NtIM1B1lM-Dkw;`#1|J7d*LA7iK?~qLAsz=3knO2%Eg7npia;}rVMB=o;rv)s5qdoyOV{%CDQb?!3w#^o+$#blE}&A;jJ`{dBZ$$Df9uOLr1+-mJLp_yMrHwthJ8kyD|)+hBl><#yi%GS!+EUw(Mr%4rl&7g|%W;&^~G(V*I3rVIvO*#;<wjwX>av!xwVJy0wle<h<il5<DC{@n&pi%nlWcFFSmVTA{5%)V|P!hVgvXK2|dvf4bRJ<LRTh($T;+P}M4~Rm>YTzDe6QEDsP55tTnwXQWXx7m3HihHVzA4lvUY+D4;^+MtC>A0@`PIEUACv4-q0FglMS*Vxx6bDHYslQC$jryM)Td_ig!>WWS6irwIF`R}qb*70ttpvoko9Of)Gv#|XMp?<lZa2D7k!30Z?VPdrTXk;|1>O*}(y!<Y7s1kK%y(wA|MaUXu4#_;U2{MfaQ!9p}<Cvl@<1B2=2$XHIO{OlxjDpxSZG@PMZ*C^|wL|*T9r1c+w6o~XC+1Dt#jX`(0V=_aYwX{H(oIS())9mrusv?&m+lD$ahSvT0M(j-Q#W=;80fOH4TG+%BeMayd^1Le4X;PFQCqG0qE@cYK3`l&IWb^FOia9HVUl?0brC$mpKSc;&aGz~A2u!MnYLAClD17wO6+^|qi<X&-?4pLx$cy8ejOdfZPK0HV~3I@{N9IidieZbc6}J5L537|IvC8m_Le<A)(>MgFc7kvAX$&^CGLLKit$XwC7k`9`s4ZAl&8;!R5m+Uxif}fZ2P*U+)FjzFIl6Zt$~oGvn3PFcB)r2ft&+zzSHq*|1S^QfA!(<I;9wxb@q!2`1+xz#7U1*qtIQr*v)3Mp*HI^Xfk{h1OhpCVb!6#BjKT02JKhP#afH4OWVnD-Kd=m6`fyd6_d3a9cr_QneJRNpP~G6nLA+>u>?AA3?=9JhxicLZMwfuqH*%pgI*_!2gQ4<n<!9-U;t`KB<fJ;*aH{6)5}=oAZieac$Xb}HkJ&>zsIBX!b<~lkj*q4F#Kr^QVT#`2~?$~ZrIK!aDbIs36|HY+*ZGEUtpvtt{^&&4%Scoa5b}q00I?&Xc)&>pqt{r6?XQ)^z&l4sw%)94$NX9ZF7+?KmcV(9@)-mT^?V{mrEv^CPzJ{Jms8}|4qm<)~Zn}A%nT{%EM7{_0yx~5+b;+I#Cl)6KEG|Rxey9_>ela#2MBEC7)U|SUR<*kSQ1<)h5Yx@miOA`k<U@2gh>0oX&7Ljjvztm+hPuUp5I}@cPuS83guZQI&ZsDh6(n@K7aM#leV|XJJkAgk0rdM9;p8T{3FJ!ng{?f?T5u)!HL9Pe(1)j{RgZW2+WV1RSkvQ!DC;f`vy#BpF0UC<_xHJc3L_d$5+5V&z2`uy!cVJ0u=ZU`tKnb9adT*@=~qYr=-m{?tC5j`g7~&qX6tTFX-FlwnyMPPM5Gqlpd9#6<0YC?4YMky+jbj8n6WM^s&Hf-P)F+a$D2(=Hv2ssTa1wK7D`z0$hFaBNsH9}t$QS{G$PRZSf5WXZgOv6f~HR%Pna_r8Y{v=OGX&auu#X1$Jx(jSsJ7^8PwE8#*)*nY0gAR0^?_o2n^<;6|S$DIDh`h1@L_qsQulN-A-!mw;`j@IOdq4U|9U;p#D-OJ?M73EtSXV@}}Tx<QY{?nQ^|K;)#kFF4ARS(Yi5KY(+zbY12Mcj_DFd3MPD#Gw)Op%Cw8%*X3Vz$5AN4YkCPOeeMQ;AvhTrHFq?Zy`2Wvq+7?Lgx0pw4NNJNK0S=D&>ns9UOTtff8VqMWGX#yU?O1GS8K7rNZyLe7u@02CQYBo;A+{JTgo{#r4hLuzU^wz@fojETYB=$7Re#dA(By*I`W8{9z+o1}k@1li9r6GTnx9}cczs1%u6r4axC004tP02mx3nn=XaXfPILaU>`o1Y(Jh$<4$G<CSP&h(#Hi;TT3FK>z|EAizMA0DSo>=%$Xm=Z-5n8($MfrT8Xem^%9i=(og3a+Q&6+=HR>W+Fz7i)3MrpYk6^Sjx6(oFs#x;*QWy^)F|he;6bQqf2b^OlL<0Og~yFr~sHw!NM3eP&n*C%K*ja)&Ff^wvbM`TpEHxwP_u~NJ!1CQc)fpDnQv_{D%ht*94KSA{`M$R4|{H?(>rDQ6C8RFrDri9)&l+g93zu1;j%B#jz!K{~PGNt)9KXXb=Fg2G~P7Km0Y-<rTV+NIZ_ru3fUMF?XpB;g`^{c>#WkyG(HAVQu#fQsTwCycIF?8>m7vmJ_`huX@_Xe=8hX7ao%1==S#ru4*=RwIT@XiHG}v9~VW-mi(~o-%0|WPz4Gfk+>HMu$WiH#L0t})<fPp@JS7!tzsL4RD*F6&eD78C#+E^y*&I6VMBxrDw!q^LZ3VCHjgK&-xrf0g6Fj6ySAxFx}y=7R(Uy6#Oaa<o&gpYGkD%FTw2%5J{-2QQaid`HmvrU&3jtyyH23z1TX_qf_p&08b`xjagFOnc?1?qw*Xc$>fI2LAz9hzaouC3u{3-2a0PbL1opjGwC4P$2@_bKNBHIyF+i<n8||cW&eyyXUkN=gzn0<?!fT;`kGN(Sy5{r42j!3RI(z>|P)di;JhQaD5tl<zW5Nn<!s1j;7qT`fYpIqO@>2dMP@s<r`q;$I!jl&`m5>DxO_iq~BH<3!C#Tel&@V2GdNqvvevl`eH#$~AByWuenrI$i?M2z?n+x5KdqKXIEEul`O_+f<4U)(Ync}r7tvcH~#6Ty4LU2Q!%<YM~CO1?I9WjIOA-p+jVr3HG3d)IuKA2?X4Jp{xVhaY|Nl_7l!v93IRl4EeNwPXH1R3nhPV|{icXh@o)LVoa44%aSyk}{cnZ{k*n>x79h7>_b5{a}h1gjcnh7-y4`HzLp3h;);mPja&V8uw*RU&UOc;Re4MG5z1LO1syXq~XiLC_)bA*s$>BjWDlm<~5RT`5fjQ_Yawxn{tn_o~j7r@1gi?r_XiW5rUMU%Y@H?H-aG>od&jN60&?2h<$kW9yVGlaMz!p9UIHgKee;+DZ8#HM~omU{l$mQQWJhS$~kaTa1#Y6uDXc?R~?C)O)ox$Y%N`J4Ue>+I1f7it15kj&-ZF1oF^w*+=VhLB99Rwj2<hWLa|r6mC;che2_4CPsUeyJN4cEY2GzT|6y0B7Z{s>e_jIpiTUtCLPG`cM=8e7(**CbnlBozC6~x5{69gg4*BU!3$Wq3VTIjCX$VXZEneyT&{{Tq6A-p<7CH=uv%4L@mQCvIfCrPD?1CrmY?iP-#~OMl)?c7RrOV5st~nWmpFz!gJT~C8r^ww@0q;`xPU*CBL1;d5T;vN{nNvUA~dGwntiqB<;76HR@C_Q*vrwnjXm7DGlRHUbk;K5xz9)l1&n-EUpP-F<uJniQC0<m8bq4|fYnAil^|m?(tVsp4FqghSCyQjgSFl0T?dXf_D=ojmlj8>wQZPNPyoQ_CClOfiU=>?vqU05X$5bb*01U`(yR=^A`$_{rI?4oaH#e}T&=uSnmxL?>&K9qYOF%%bNJ5crep!^cmXR9+<+PB{Bw;gC{OM~n8u>IIDHIlgjvzd%)18UZO1#0V_5wh)=Z~&#2^V11=mV}Isz~!0C~2-3xMehrgontq;0;M@$wt}f~7YuuacM~E;^#izT;}v`5@9}*ATo@ku^*N9@lh7t4UF;GvPc;ajv-fme4S^63tr)Z9u+yLv(w5fMrFZH8fyR5e1QQE-|C|OgM_QSQMk+@MidkFUCQ66%fiOqOjok$`C;=C*ZlcIN*sRjvHK{(t+iOZz2Bgd3M*Uc1U?dvfO6<&`P&+0EmikDY6%TTM@$ITx-zg8fOe-+5R98)VQqfszt_gQ7neB7qNK3+ZGc~2P8uN-!0_lGOb~l4x(EbwH=Bzi{lE~KnHR*(7haS0hi3qrTMmVd17e)8IwUvfQk9}B3Et;_l@w`@i}D()MG{bUuPiH#o!f%yU4DDJ3?wTHPBFetb(UABI?PwK&$(pXlqOZTCUQHW9X}j9uPsu>mz4XK&9&u183FWy^VD=v6agVb4=4F&iHfiK}C*4h54EC(D`x)@X<K7>?=evRh6fA$9jaHp;N?ssTL;}hZlYsMED)zrHArXx}22*Pu_|%ZCm*m&-sNSAFH;L<H}I|^<kB>3Q~-~Fm?rh(8GYHEvNX)fF`KkpO?WM_ne&kGG?RZXC~ZDMCHin5^_E|qVQ`m^AQ1)b<qiv8ND9V@qn|Ds_kE*P&p=7+C?Qxk0C(_+hz=cSRw2A^8=oJa*=|c&pbMZlrpw!-+Z2VicUp|D-mIX;#smxa{y4Bz>t*7;Gh4XD+jNtiv3R|E+MA7OiU#hr;>3+CPY#y?Yy|8ouFDA5FQccEFNcb3hIjFL9lfNcthG-jJQ~^np2C>v&MHT&nYnqqt9|~z`4;R*a(bDY!eH8K7U(g>W(1c!_<!&W22|N!ntQ?yxv@qXal|i6JTRLj*O(sZ0miwP{#v;EV7+@i;xAo1XkVyOMO7;KjYnfTi(b5fS<vcCJkviGGqR5*P)l<Fbupl6gIgaZ`i$S&m3%W%CZdsizZ>rIaj*P->NvCgN{!YdCu}kVHQR5f5Xqq^9WYHR2XucwhrimHb%&%WLQM%MZlt#Yo53OgH57xF;mwlXR3YRuiX@ta`V7lToS5?!`g~I?yG`YIe`UupN%S2eu^z&^PnU@Xae^mbQI6w8=-0<R6_~&Bel^M*E3r~+cGLVTat_aCiOEo+h^Ee9~zBK$3Z6h{x8kU?G6rm&bL{0D)W%<2N+O)C?r3qG)hl{t5skb6fTG4=Oz)L*~&~ves0A67HW><Xa6ZUa}$G?W_Gu`#_9pTX?O-B!_FnjQGmjrI-UtXsj0!uj^ohJQpKc^j&rTKBnf8}xk&gQIRIL*h$;s=#Dt`E(OYxFsdA`tQ8VP4PPf6I^_*Tl)E6=IMy7fi0U(Fx%T|SJUuD>HvC=}cLKj)#-ZF2QWoXfRnWZ&I>)^VZ)dGPsOPzYfEfE=J!_Dj92ywgI9bd{;pj3oP!H<9fBY{?YWjel5TzERLvkC91@|H%loka1J#W!uN1lNmlzUViItM{UYstfH)NeSj?sU}7B3wYKc_yUxifC@FbmG;|)5kL}zCPMt?9x4Q~J!xhH3J${7<ZTJx_ngletUQyQ&?G3Uyy>{cH*c01>br#stq?NCw!Pldz(o6*^f0Qbxwu!hwgewEk}jJwy0z(s=_^5Y87cwOa5KZZMCQS6Jc<<t;HhAKN*62Y_Obv&0g~e8G)vNe-uP05_Wd(8GRyu5g@7?GN<+^(jx_FHYBt>CA2T6-WAVWrpuXGGn08Xu9(obOV-N%8rCB$t4uaMpRV|>cnNa|cmHp4o#%q|t=B6>S576>}-9^s>_%CsTgi-Y*jFje83325!(o)xeQE)n4kNBeZ-@@u7hFhw2D8!E-$7{~`59YguWv!`|y>}lsOK#dE%(8@Yn+*7<HS>zEis#&p-80Tr1II#^Bqzw|MEtiXG-(v@PL381Ms1n!@DbSMjy6F5SIZ%Ld|0SI6B*M|*(^`WQSV7Wb*ots$luo(cdfk4Uo~rr-`r;ZYv)-bCD_&e6VKsjkm)H9^-f|B2Y&HXr3311cPimU<7TOEYv)2L_{)=9!^rK%Om5-$C4ID=*-*{E{@<nZ0vy?mbAG`S@u&qw2dUtujIAX0FWMqoS18yk4TLm;LS^Js6Cf)>aNWXCt>Ar>SMD;S1Vs~lXhb}M^wJs}b<zy$^0iQ?z4J`?iWnLi;u+R^H(|M{zEy={R_N+F6*E4J8J{_iOPBqxFs7}&1J`v0{99l$v_65A1|V&?b*&}gxv-<1Ywe(riQU3OcZkb~C^h_=wem};qk7PD^o_=80UKpyj1gKsX2g<$pGl<Rt|1FH{1^RbdUnv-DK3_wa1@(7a{IVe=ec*OKl~_80JCAgOBT4+Ytq!xa#J9?%r^qKTXog0Y_dJvBR><AP+E|WH=eSU#4beD-RFlJxDOSgp($XiM%|*ta~uz0Tn5Q8&`uy@_ruoOwv2W`hEhVx<P)m5KrkJY&q4>*t@gPGC<mF6zUc(JoUOS|a-PXu&!Q+`PjQ}eko}AukHAiFj)&5u&fEfiwW^s@Nah^*Y|>(%DMN~OK%-P<x%uC9+4#SJ5}Yx#^x4ZGeHmZCFB#BP!87Qel5V+adzc^&M~YC4&)gsI5k_AYm@XT$N{?Mbucxk!$j7dLA&M?)r}C+f?`rHUJllV|3Aj}lF&JR+k=cx3de7^$&Yukh1^=85<q*M*0z-okdkfnB{N!$Y@-SH1%2Cu%%1MhouOrNUnUsfhHP^Mx(DNMkkbHoS7;*>(s&J9U^*uzkrr=M|VDB^ViH>J@U3UR8pjfo#Tyg4Ca)b5mnH}c_cy=@)I7!AY{MGFJ4=H-FGWC^Q!G@q$psT0e{o1su^*I-<fOu1r6}UAGIAob-BQP(w@pfvkwa#T=Vk~%pJ#d0d%Ry5h{URjSnlxskfq^nSS_^sb$Gh)q0~SEik>hN!2vp5<w2t8<lMycmBY^0^v1FBQc7oFxgqw83eK-KnzU{5IE|RTIUbo?CvL^&1dN}Ksm<Cn&zos4c<tTuw255o^OF5U#$)y8_kN2CzQiB#LNs-<#G;@r3{Ikbrtv>(Ak=FertjcY2N;Mz^8&1w4VJ!Q*JZTXv3LjfpK-@g>+kw*{<Ea4)f}ICE@XNG-59Ao}71vd88IiD+zw?Qf{`#tLsWzr7uPmvn1(iq$G|tr=ue!`y*vf6;XtJI-QYe)rAKpD|SVG-8vWEK6eW9Ff2Lhh>*?)Nv-Nf*ty1o-jbt#`9y0Yf#3i#o#Kl=VPQa$DGE?ZBAK5p28fa#CtU?s8QL+Cq|o(zcIz9@hQCSrnGcg)wW+@PCYn!wE6vb|LGeXevFppi}E%E1VoJoNKage)TFF?3jMr+ZS?g#J(56cp|gZjp)7<FkE(?<yeYxr&N9EUOAX3W@ZHh+`E8#+=)H*)0njD)VfJ(FylvOSV4<!$sJ?-Dc2%_f5SiI$UV0A<zuIt&7iSr7dNU%^UPWed72bFwauyS@e?ig@e3y2FoV9vA@vnXm4*;#M$Ha5E0Wk$|q)nm^J;&Dm!JL|5`7bjr5#^Wr&m%PunZ1gaLL|$d|_S@GL9Jsy!;V5z{-dk!Eymg*xZrDrW=z;1%X-nuXC9>2+D$MH)R2s*9w`W5kC~#y;A--lOy{0i^~ybcG^xaveS^0+!Y8UUo<0H3YYtPEli#WX!N^KL5yKaGs3x1G4(!I&;5&Jq7*FFgT*SZi6JCx5M`}#;<NSUPnCK?+^Bus;MQ;>2L-0U7R&_QGQysaoA`Nmr-6-wH)iO68S4)4zhd)uV$7=YEE*}jc8e0AF#*_BVc7^1Ad5i&Tl-82CsQvTRLkW<Y-LAe~9HKZT=@8FfzFnJ$Lx2v0}WT&Xo?D?m7hF9_qt}7!2U?`>4YkK$%9WYB5kOz5{zjPBbU<`7z*~RqXgHawUMcg-dyvsCMs^)58UdA1Z@wx%_5NgT$b)%xHbH0Z_My9`N<`U%(@!<xkscQ)XExiTU!CG_F9ZeT5xB@KZpvYvZChG1g`q4hY}h#1YRe<(<n@@qrWIWIW3Dn#+1fxuncg<UR8kx}Zd{edZ>Zt|Tm`tH<M}@KP6NktdU-ORmmdkwWw;=A)a7Wk8#37=48<CS1$sV%n+xWsB(4LwZ|b3eL5t2R^DE*}Q6-yV<8mt36=M;qRuuw9&i-prg<T^{mHPnR%`DkdTTKmZdw_I?5r<iCU-hawFfpHeGf2gEdPu&~4>=gJvEE&|02j+q%t4+K=UNvYD7=Ei{VO*?$N(YQxRkIxBZ=1HIL;sycCLlcmrlfhmE|3!51pYu}<2ESh{}c-Y%ucutR4q{!aSuM@e(EAeFYDv6=$Z-$SRY?aVdi#94T2~XpD66A#&5^g?D5q=c0*AF$VxPf~VI!dk?JKz6)B0mcN5LHC{6BWyAaqOfSU>wb#J(Vt;$Uz)9F|6;A#GA|erA&lBU`N4KUQ)K*j=FZ{zSZdxqLh$ZJJ$&7j)oyN<EmHgfF_$X{rf8S%knV~c76yiU3rC$C*NA*reTxP6EKbjy#7xrB`Z>lQ=l%oo3^?*$eDSN^a#PA%Kdq5OaA>@-=dc1E3g((L?t(lsSH$w4w67s?(wEOwA}inoXPZnb-&E#10hE}KJOxPZjcc<9+CVPfWPWXv%^C#a=%jJ-p8?Fw?ZZ8w_?s2Dtajgevr2A`AH-}|1-m6GMeGhPL(;mJBrPP0MG+RZwO~P=N*0ID^-iuOjz!ZgS{RK?dR(J)K&;e7cz+pc3Zg&F-LG94z=Hip%kG<s!2kdDhrg|k@d()*C%mBt0eJ5y`PBvJ|lzaiN4@GyJWA+LH+=(9<uRE0Y;p(@<g)KZiD%d`tnH_M8k8~|IF7y%y50wDgXoo*2F@7EQ;wpyk%7MS^zdK9LTD)Xh?-OK9VqzLI~H5+aOe9i4{}*3!e*=*K&WY5FUbplB|$oc??diGwHFb`oOWb4tSU#&!tfcePA)jAWQe0|GzT~V5G!k9-wH7#LZtL5MKy@%OiIf0ybkG2AUya=v~LqR=w!zB9z%$XvcVEVQ)n+EGWVud|n3u#=sW!Sx+NL?s`UELqqOLwT`CQSv}Rt0Z{@qbdz+vlBc_ZlE)PeW{P;Jo{VXnlV_JpE8oC``V%01xbiuOyoGCMI&uSTiFcq65_>a0c3xjr{$~LAE&=D2PC&=o2I(k%60ztCBxd73M187&6LbQ{%#7Tl42uTd=r)H-V};c5#K`-V_edIgxg8S*p+mKmEQvy=!I|zgdHM{KTe|#m3iEUoX6ZB74YJ-aUbD^iYm+9H_&LC&5zHQlytiroK%;cvKpM35h6t2Q{N?Cc4Wy#tGOjNguL4>Ia2DXOkur}ba$q)q=<di8Q;oAwVyTl`1tv{wpDLiOwj&-FM{3UUdb@-VC0226l)P1<v`SP)ZK*&emVm_zaQ6TCSVe*|?>}gAr_91CJ+Z6GA6T?kUOQ>t_|`ijlbWuI{$kW~#Gz8VK~=^5B-0SfmUU|QPY}p}uv0Py&1pd<<WzK<tbN0XM3gwi0Ktl*=)lxU5i$!!vXtm*+t(2H7A_8FEod}e30pFva|4T`*{WO<*+vmw@M404x|H<XE5Ssfa^C`h+9vB`)H?5y2q%<sBi{o@f0!oL14M-XUPTjZJi$!BEGDp=+63?M`Vpg*qb(3DK~*X|xtj8LpYHr&*+-;#Gn7UXw|*LgGhKbG0Gup<A`l5z#+y$I5_)ZVURMZ5vs2CRfaRm-AoH;4?AhUm7_r!J5`4lJfwdg>4=?=Bob%#4N^g1l?kH<sjm28zvwucNndecBVeYRC_no)JLY{S|Ve*KXl;+3c@L%d*=rz(8yi~ffa(3w%^zV}L^Cp8d!`)p2wDz>KH@(R@w_JdbwKxEQ&MpOWiR=0(a%f&}p*Vshxa$8GDDch%$<&S4ld<1S&Nk*)kZk6vz?&PtX#1NxG2G)&730v!==wv6a3EqjfS64zN2+H722{rU{H}yXCet>%Y$D+3Vwga_T?M_F>+Hmnd_{{1TTf@8j)=pa!OJGKR4B!0{VhY{?lmWQV`>f2)#Qv8m=Dg}H4n4Ba!S}pPDg6%^R2tx38vGlr;h7JSsj=%CvPvv555dxu8?iU3;TMJw-G^ok)|DzEHqY9fNlUP(#7PX1R#KrmWgh~raL;Hv)+ZBNOtDZ87SYpd>%&;JS^KJP#3fQfZo_4VY^p8(u52G^E5yy3dm5t_S3HtW{;?&D+@^sEu_8%AgJSB&Fs-1DBIf6L$LZ=H;|)LvoI4j>;2ChqIKpitI{GAZ=v1{L_Bgj3wX`#Gv4(ow=jIksn3B5A<-V)en>=M9H#d|SSm9C^T|fsyg!hb0JSyEW?i%$p95nOx&q+Bl8g6a7gic?&c>=zj#5XEV)1765`+?!=o(luLTu0`&5;R01zQ^*rY0Mza;cFMldbztU<DbeHifkK)LrUYq|&_}X0{!6s@A}7c$Cofme@0k_=D}3R?o6H?HFKeJP6Tc-J?in2`92L>3t5SFhM{#wG&*`7_-h-J!~=H;%Rv5c@5Qkv}ST(D>ygfTcszLfv0pPWZQBhq@#Me&K(rO2LF;2xS6m99k=(iP2#&95W8*di=(My<Le_=U?6<qR#({#0<qj}qv$}4_N2IkXRm_#!8zjhOfZrng0MjnZikq_Li4a4KJ$lf=fAzEkpi4)fy*5qI_j}KQ&#R0b45(-Z;OlU*OI5kCs1_Qv>9B7_yo0;71QnHb{z!D!B647UKXZW6A4LZBRaBDG1h;;8#`X9aR5<2nE)*abBKw*SmbWGyJ_mQ1KXrlpC1!b@poLbwT;j~P;ibW28CZ_>bnH0E3(IpNN&;of(rAe@=ccy5g)2ojZP`0>SP3c@jN~ESjxdVYFv<!a+n;EV3lAn-Ah(CDW8ES>^F<Fw@olK#{7|p5iVa8y1jK~N?8?D1q)(R+gf53ZE)N7Y@?6^1b^6y%i6Bp#lnr6J<00jA=vv3a*lVdxdGa!>o)5Qkjv!gJuIwltx?_-B_otS4M%wH&BMB4Pfg;oxEVYHyXmHp)vrT7(`&K`6WB-Joo!(3u~aXuz6U~S^rU{R)iwPiX;({p+0k~x?F+BE-5Je+$WhwOoo+a*!MX-U0psPhAz4JI0@l8?M;*KEw&LS7F=+$fWS^Q>skv?s@~ky7h0dR;gyNNS!Ui6a!;ZKka9dMP^uj7&#?xP+jKHhw<U;5uI>bq&_;nSyKp)<>6!GE36R+<8j{=*^4s>~Uvr3C4jf>qG&y^JBMSZ!NNZcD;WZLNG-9A^Fymkb92pKpUQHnk}SOrj!PaZ-Gfc6>#Nxm0vzRjc5cODN02hLc<eqitu#WP#>%@lZ%<qv1UfQC|+VWqF4RFpEYWkx_Rt(<lqCRXW`Vyb~jKIdMK4rq-zo1=G+fJ4*>f<|TF1GV6dt1;N~z#gW$9yTAPnbl#}hW>&b;aT-C^(poKuzH={QZ`+B)x%+lQjXwvsHAB^j$y#jR27DhmB?>1RPdj^C}yLlHwP4ggH^8RiJHwj&!Q6vvRQ7sGewmnSY)>~;eu2BD@dj2hDcm+DX}J!Zp*?){x7krIyJjXWG!_H@yNyTcBZv8H|FyV>R0Oow=L8T<C8_TJ=IdAW5_W<%D3A96ffgyL=0;g=OecT8<>P;@u~5lJW61G;h0WwQ2*9c&!P}+V0rO?_Q-+hYsX_=awKxOXEz{@{Lob95cW3(qnTX6R~p55$7^v&3HQVn^1Rp$wH}ThL4#zGWziM90AJ^dP(DXWk=YX(mSC8`;D$^A>e(PD{viHSziOo}3KA_;;3P%?YA3-7eXD30qy$@hfB?e>x@e3DDA<mn`m(10X6`n+Y_b|eNC*;f!aTXrb6>p)fjBE-Xxc)A=7%0WCX&Dg3rph#V=?OP98Nr6Yi9TTNjjw8cBrj4(z)*Oq<gSSTnds7SJH2xn*>y-a&Qw4wNR}1j(QOQ0Xx+bbiq8G?1+qHno$wpHl|Sw!hLOBjd3N15(3s8D0JsSKp7>JLL|u7gpmGP3y?((PMk+g^rTU%7CozZ#&@DKnzUAv>Ud3+*qx*<PLG6DlR=YNQ-l#96utL@3Us`0^A&eHG~INJBhs!#P1T~b)XxT=(ThwKsJ8QrRtcm=<*};30~}|Wd%F`diLp1rpt*Fw9X)o=k-o=tZa6vk`7~qaZs8=`&!;C`x}Ic!?s{6O4(g0t82mP2S`(dw+y9NY#*86eyPx4cg)PuZ$bp#j@e*`hItF(J(@ZPNA!!lyawX_+Ph9#eRtRs`7>8BFla4O-A=^s5I2fb#o#G5EwsxvjPU`Vc<MjnThVY_USd$Zs$-<piIXKgO7(<XL!GP||c~g`ggwtZ)oMIe8f%>L^_&9NLhzDswZjac#<+d0MY*Wo+hqvY65eBLWC|mReY14Y0dk&;f;K<9tu{1T`F1SFT_3fjNbEQUrB_pR%Ot=1>!YdF_`y3Mj$o%@op#t|qPl4Qxefx>Hxa0<KDgm{+@5f4NWY!%|ue}r+cI_T<_PBZlGfSb9MXqByunSJiT(c=v;0wEf7-Nd;&?HJ<N5>|I3fdG3Yk`0FGzcNfApgro-qtA?9ym-`?wzFfaGoYya3*eH9%webD^C^;%Q2FuN$w|f%G}q73ldsA@eNCA%lH$pG6Rfp23i~qb;heVBlel;FXv#wORF;4*_f40gDX0kiKfO=m^q(}i9eHGb9L2YPF+XBcb5*8v#L+|u7S)cFi^f{AfX39t!C9KeY@*hk!L{EI@qL)V<KyZ0h45HTk57+CE*tNzz-Z33&NOR&;9ifiYn_^gWG8$89Y(;E|77vQXF<Kc+)9s*R4i{8J1pTEBJx5{Iyo9of^LK>G~pd7#u)93uPjK-;I>cOjfmoFY`iAg8%c3ycD>8U^u?bCEz3~Xu(+XoAAvETWw$!R6p@CGt4i2<G5m+9j!{!11tafs&e+uK@<K5Wugiu%xbN^$<2kly%c1@5~q=UYY&E<lFk0BiT;QecE+;YA3I4{p?!A2u2dsw!|=fbVV##hBNW|wh5-)G7-Gu=gxJ&V5c#&mw}IU~=E9aXC;qv)5K8nbVHPxX087Z^FYY*1!WW=nrAw>`%yOi{_R(&&%4t}BxvA9JU(gK7kiRAhn-um3t#Z%iu&n=Wa>PalS+{<(p*Qzsq&l)msaz#sPr}gLK-D6oxdmr$nQWIZnNw%RZay{}WO}mSIXk$x)p2%jCWqrk%Ciu>z}8&sPgI0a01?SfvP5TvqPRvL<K&DrYN{dxZZlU<Jlzbp5L(DUAX;mK)~X>Xt}UP7&>{HB#(xK)BJgTw@!a%>c0l^qZ8>&t2TsR*2(J{eDa1GBbg1WWfj*xtLPdkB;XCuhC&>a$A7i!sf;Bzif?KeWSJSb^^EwIcpGDl*i5{{c&@R+RVW3Sd6r4WIAwp8RUTmMZorb#PgJZKdMpm#$c=}`uj%f0SUwo7XKGgL&vc)Qs&+Q*Bx+ck-Gk^t9YvcsW<Ct4ff4<FbWe}r~@;L{e{EdY-M_I#KJD!2{Q02PtzrxByl3Mx(O3@u$)MtfQ=90#AKsd>yAg)?U-V4hNtSW8(e<YPvHruba%!?J6BSUzm$HVBUgJ>iedzf!qn+XIbU@Aks$YCfUnMyl!Y|S8`G{)0%$Z1UZqBM)!tQw6ai?|rN)*AfAVi(Dif?~b|1^TT;`Mf{atKeSn2(zLYfyzUc8O=vRPN4Uj-Qxj|B%CIukG#-trtg*h<TD5iq&N*Lb5H?QC#2fDy5;?=;u0bCYi_wn9=$I3P$vQGekB3>=!$J;dS^M}yj$v>=5i-t3Q^$Ct`HuT$zsnmYqv^^EE^lU@S|16Ac;*|WYwZx*jtgO&#yi33CIB0;HeFa2xHD2t$y`sT<o!qhPC)p631F_sTlO^{PH*Q{fxb8Rzj;E?Stx!uqMGHOp{bsbE5g(RpGqnUkm7b3Sn|a9_i$KO&@6C{CfFwrXdXmUL2z-?&(%NpDwxx%KS@l%S0-3%)KY(av123eS)O;Q{3x~XK#w7Y7AUt1CI@HP=YW}Cq@d}=aC2RJkMM1e~bVmxI{49*mxJFuouW+A>V!<&cCHxyRmyx-CdZ3aLklbjLf1ddlj82hhJ?qBag8FnC$5b<Ss&Hu~s57CpgkAIg&$`W2DIj)}nH)ASCRDl!-SduyP4J*;Qg8D63&z)&2(#Yas#-Zc(l57+`Z{MfmU(OGNcuAF(0m3rCiXp!<Wu5;i9K-aiu|+_;d3X?c_Q(7FL3GRsAK)u4n<Y$77L^(ons4}Z!I%LkksDnzx@h6UA{lmh)JzVrWY9b)$4AQW#+u!=V{-^GOln$73(`&_tX2vKNt6$tGRAI=@+%PK(%ci)!GwSX!>7Z9xi$Z$-EGh)Gwas@~@oL$wzTSU4J*j_)UnR`~45JaWd;b_bPpG*-p9@J`>*`}s|$Ikb>*#}ggek`@2I)~Kio30`$@;UH2F0sfTdUC6%vwXlIxz8ceNm#YTOc}CyI$FUOL7IX{Yc))X9K7Tu`nSQ?8GoB+%tE2U^DLip;uY)!h=)zFu#r>~RWX=1(w*Q@)KT>juUT4YgN*4QT$%qo@1Vmh0Q(r#Dw`-BegF;n#hqx~m`EKHi$a}3LSjUntuo^EU3&7pIYHVcTa&!Z;_$WMkD3X{9B{><dYgukz6`r@@G!EKu`!MA2amWaZxCa@O{U!ddHQ0>W{j-~IC_lBNHE4NWSJRg%HC~js0%Q<iuyWLMQ>|p@blY3;ZY9D{>pUFT-8GQezfL;a8(fU0>Nj?!USpp1d}T_(bC_dWslGT-bejNNGPSL`p9{nsM*&zGpb$)AEe{~5sD43O*b|X?f8hGm51xNolq~atY)@6z5=~!VRci>;kZDYJSZJxi~E37-~9HvIN~)tIol5=|7^eD@=z7)s*YA+T62(=L$qZdDL}y&c)|Tpfn!A~5WWbeJaID$3?5knI=K}K7t2b~J^6<*Y(D&rDP=rw@!*U@;dg~nvGdkABvf>ijSTRdK}(7DRXpT96~LAgR%|4^+Z^Tr!e^9dqrihq)TdVTHUxaF{My+-C?7M)>noxyjBc*@Y17UH-Ml+9l9?#rd?)(+^$xp8(r=#UDA0^}xU!bzBZHklQu35;>_p=Bx@=C%JW)Jb+5;=pG30_T_2AoaA^b}>X7W1&{uc(|)a2yRo6(CFND!TZjfM;x$g=@QTL9rrf(YOb%O~j5Xtr@9<8oo7w#Pa+#>k-`1-34l%J0wgyln)+)4e2dnC5*tl1&l+pheGfUVu5YZnuCqi~(^F3W1BX2(|N?^U%{LnyrRq8m-wX{*ZTR_II&hF0@;b4x%mb|1D}%Ft9@sar@by1d4nc5G>AA5VN#>tf`dJ{GCvE$CA|nLUj5QrWfs*)1jp^by%liF<V~jo01<~j$)qNjCne2>QilAKM$&RK!F1J`NLeN(+L<HX(NN{AX;n(|A}looGc(M4SZ%FT$t&4{NPlkUgFfEhHa*$CE@`(+@?C1j&rvCub{QXNLA(cbq>?tIi%sAK)s(oTp{>>TnuMuoVBGxj~V?}kLfs~D$wLz7R!1vS$P;Y31;DgFuT>|9GD28C5(K7TU0hO@v&we7}~TiRD|{+laDi9X(C7%_ZpU~sdBrDPh6L03SSRo0L#~-re0KDI4PZhR(;`$ir~Txa%DcPdgB&V+%X>t6O8F!xY0L@<{?;5g7}JZ>Z!#jBhY*c+sUIK+&7jPF36Q4p=fB^Q%rYKuRLjkSk427q=6=Vpod<`62kd4N=!}}6*l^DFPr#6qfU$Wi)ktQXJggj8cYM35Onku>~vLKV@7}et;#KBM~@E@j?^F`$}IB95)m;#P@D6|0#C}WMC%v?=lR~fh-+6#oiTZZqd7v>$VS1_ofxfzXJjjlh**@@UWlQA2rQze^$D2GI8t72xcQ<l9U=%baX!?E_kp-=qmuyaOF;~irM`PS=x;0~R|#p+bFO8f?5_U8V)+D6jx|^{M)}<aCVQ~ROW=)P3Ew~f9!Jga7YCgM)lv=c!kzV`ut3_&iFjnN757*}&E1+CVwxiy`FR9$-VvhGFxFMb8p6owEXMNB4Tw5VeQaZ3BHS`}+bBuQl1<0;DMEp6{XL^o7zsEe>CpOdm~RsUw?pf^DOy0vyngz0oE}-f=?3^tPJE2~2g|I`E?e9yf;ElM;Iu~_lkZ+U=<QGy@Je!<cnwJ7Q#ONwHk|_~*Pja>fYt@2;){H4R9Lh%i#)()xe3|l_sTtol-=Lc>pW}Z<+UE$ke<;1Z1j)t#qycR55{~iyDo(l>d9q4_Ig8|BX6B4_t3O-7APMI{D{+9WRO^Xyv0-foACDQXv;RUpyhULFsf1HR08t=B4q<<a?M^LWv@kn%pgp6GBxq`9IfhGrV0U|FkfZmeIMRMpH(v)f}BX+@%_yVLD#8*?ekkww?wGr3};_xq1wgXod<h>=Tq<By8ta{(RFHILk-zayZ9BE#BsWW)`z%f`#z6I+5sy*JIrDGY5{!$B5W9>=CM<GSQW*W=hinDW*I`i00`d(K+iZ5<Cs+4bKLjB<F`VnH1x4c*-RbJH+jUwTFp~l^T^;}rsK%E&N&2+0F~z-Tt4?j-C~&i=x=%YaiEYZJN-vPGmX4WBD&wR><#GN6Vot)g_?NSYDFg%EtibyNY8_3=F;vC2^Q$WiKDaK**5Rf=>(m$fXd!KsFR^n?hlDDEML%u8K|c&H3Ne#2XiQrzAtSep?h;tm(-Y<Sj`~_nFlVWWP%~!Nfo!0A3Y~lI0TU1WocNyHI(Cqm>gyyUZsip=?uevXL0VzSekFd(2qjz21UI70s=bOiXH<7uxv?_G1n@dRsG~tHD2bVP^+-@pWTO3xprIiji!mW3f>Cr_N@Ws1Gv2Ee$hiLn2YpN(D69?g=vRB2$ghzIgg5}+ei$IQt<Ebrhh~6kE_;m@d!HLDp~{B4<PK*hj8EzRXXmt&jI9rkJ^)SmzJ-YfKsY`lqe?#d8m7vgfA7cQ;XJ%DHgK8n6bJ{6^U%l)$c06QJ8HKIlfxc5@;!(q{MIc>1Owml<+!dgTC5|t9B?r{Zb8KF}@1}Gr#_>zdvK0nxvslF`!4uO5x<~QCcBU*aBbywcLM?ZdKDn0&^Cw{Y1sBpLwRR^-<`BR%2<VSJhVS54OUNiQidb{tM8E<)2V6qsWZTq5}=Zwv%7g>kf?#;_G&i&#1)-d<)+_dnO3_G4M1<CtH)~mKG4Ho&zq9*8RN<PpBC~dOvD>f5}I2(qQmhqgh^=IX;QNE8QqdiidjNZBBV`^?r#3ps&vzY3p9?-%gotG7tuIr9*-#6%z|xb*r2sEwx0XxZK)&GYsIb>L#}=S`_+url=CusFNb15fa3L`<Tl^AstHV<;*(f+$x}-qMS!W00YP(r(L7Y3xmjkOMz)Py#em)wGGaYh2zKrvJJ}XIz>k#2|4$~WU!bX?dSdwbrQP=Wsh_ZDL0pnnn)bjv{Rc_Sl~%;n0gHW0$Q*IlWt03C0*ypYIuB_70$JJ8?CymU<MIn7oI<zmjDAb^o2ZHm+yi7EJ3e3`Nd8J<{5roh$?rGZb7G0>w=(PiSaKgG0xf=>+gYc71ni}O-Dbl7#VM{2m*ZY!oFQI0iS<Lg>k-q1=+fFvH~H@KAG#E&ofo+#s+NGG1-DEZ{}-|QiPa@X4$6ZBQ;gVej-=If~vvXKjU<Kwj8ZGP#5<mnvJ6$y30exQ++KgaewdDs-yeEA-R<dl43gZ77oerQP83`-MGq`W9$UPAw~z|v%j_+&{8gz`WtqFUu(31B`}oosxrc1Lr950s`Cj|feC#VBOQ^~V|>LyF|90f5>HMA5Si!c3#7$qL)M5fay|0CI+oLe)KBg*%myC=;C+HfJtM>nK->or548(2&;M*W>=*?8&au2$Nn(i|G|duQqIXcC{O6{?#Y?P_f)5)u;x!}`Wa)n<sb<OgH9?{hd2-dDQs@&rcvU<YGWn^U5O_6?IY9p_pS%W&a!8>7BNU7N6j0yMc9Yw<)h_;`<oa)ZTg!L|7!YnuMfvC$SO=KO08t*S3sj9c9f`z|Y#~y`!(gdy`miKHz9jeasz(eSMq?BybiumOXrT$mP)n%OGH1T>FCt9s2vMO^x)<X824lhx5k#2OKvrc=U@?dRRnAVCD}&>VBmweWQ$`5@=241d9%FlGyEBhwGlXIYcgxZeWcj##q)ZCwDHLvh?<9D_l^ZDSa_+f<qMX?_K#dp1jL-cH7Hx4h)Yrx_Qg&Y)#goIhBmxO>YNU%-?$c^-iXBJ`Nl5HaRWWSu8^%@f>m8T+DO^%VczQFR@7=A2OOx_0F&2Q!$$W;mS`2Z{&7OKoSXLnp`OzU`@?TXi^?>Xknc%hJnl(d5(vu_Y>nWkb&_=>C+Yp!r(QeE+K>!w%<QTtDHhZRc5O86DvF-WcVi>3&I8p+}+{2zR@GuO>!LaR=k0L93%z^X245XG|cs9jX6r8O&`BVH<jLy;?f{LqWaR(k>CGy`dgEk$$npKAHWG^JlkdZcKf&Lto{ZzYwHh)?x>O@7031JB6@`#1*Gm29@0;v#aeZN<JqT_SEG9SV#9-6RpIb?be5T6M)GP<K<>K+X5k_FOoiSoSJ2L?uT!f6Byay^>0Wk^}Dg_~Z0YR!wb)zUDF?JLSXWx#47+DyQYb+P#qnFKo*`3H?h_qylq28Y1djp&Mswv{}tf089M3?LsS{y;rYH5Z9%`e-ala7qg@VBCQ*#uS1vi+d-qhz7nV=h&SYHjts5<)b<d<>^$WHhSk`){n`F&+Nqrbq=WilBCs`Zd3w12+?>LWTVpCdr%{}C-m>gVG5up>D++jY5+c2O|12qmUiS<MS_fX`3vuf*<0=TZ1PuhKlmYP2JKu~`<mw=?C@Tw2!K?18eQ+LB<?eP;m_vP|7GJzLTwnv&~fa3tdXk+QOBh3DQyPrWD_7>`5y$7F$&sYon$}BUFJO!`t&p)vu<6-+aCui4-8CW_Zp;9X;+1_CoW){{3MXTNHP^hAqE1|0B{k}v2Qv7Ie=l%K7b$lgx&&ukaSR*OhH;!U;0D@gacg@ynALtrdP1#9JD>G-Zwcl>vg{W;7I()RNr_W@6F;Ugsa2Yc31tCv-^O*{<nT1LFS*)qn@TN&El7&2Larh3_0)~xKUipGWK(|Me}6c{(ul+18e1m#+d8f`LuaO-?Mw7G~=(ID8eWcfLu2W(K6MhoMD}|y_ST2TrPbjmO>>Hlpegp_P)|HnCcu&`&S}T)>yz_g8n#9T_=T^`ul)r21*8m#H5@U5zeSQiJoFnu)1Un=X~U>!+s6=+<S`?(X!xLO9{wn_j|M0>JgF+2v$@)F#Y9|-92wNlw^l1b%{3r;jT5`qd)Mn2lwBdRu?N=J@H3^_w6mTu~!5^NYbU+w}T8KKLzV+LWQnW<Uk%sdN<vS8lZio%QEnIZt%6sahe{oikk3#u`%=-;qlU0V|AYptYR+Umzrx@8BMKI^6(yop^0#2K#@b@AvQEtiA~mJEQTMkJcLCGf8h9kAzsH@uSN`zKr6bxxDE6rmQ6S}T?!o`w=<Y&FMtGbvdW0}_<+vDzWHY-!dilMSw7@tPfP!7tQ;(@Te{ZXRV?!z^T#hR8t%6AHj4O;Fkdtzd<Ulrcu0j%Z5Y?JnB<1}4?uIF>;uTMLmIc6?okopD1rRH4s!p>{CK&v;DSdvOSCYan^RN&+TIbxo#%E>P8t)&V`)2m?bicv2M~)_D$hU7@9l_ih&xj8&WY^caio)ZgdO-tEb5SrlR$>t@bnQt@R^Z%wJ^oSozlR;u|U4hAOF=OTgj$OfWjriAQtC|Vtw0^asXrzmXfKFcPd53l^gl(Z_~)Jz`gmS$Wdn?mhQ)azGF4k(T0p5a$3rktkumHa(s++X7gri)r>nqj>~6i{f%EoJl2@@{WIs3xg8=Yqt9MpU}|T7U8Q@F%R;6+DB~Vj*}$EgGM1Z%#105Ast?iM)N)Y@r`2=Qy#c={fhFtYc=-2ma=vECRy36DslW`{;!Mjv1g)3GDZ=2G$>>-ywIH)cuM_w}=rM$zG?6(gLgxp256MvyB(@m02FTuJ1t4oP2B+^q$!yGth{18=NspC~cIKB72aT~-(8xduv7jizcP~(AQQ2<NlCDu$T!WoBKj5eeGB6%1Lhbgk_E-S+V6sf%LE0XwW*M+S=TVk*<+SkY3Awv8;04B-7?LdWy)wZ_47>4rNTrkEV+?r8EH6@0{bi%tF_cAcolA~MePW~Ys--UZ_49DaLvT=k>Q~P>n?-hp!y>mwo<N~trVq?gAk)5&_SUq`5SAyZuHOq+AyU^tE36Mk@36aM*q|T>;@wBOmTeC^r({t0x)KG?;}C<EHJwV*1P9~pfhBlW;+w(67)Hn?&z6!OH>OgE7*NL+{Xq_w*(@{v51HZ?-$<Wc)RWUnR(|TPYu!P2v13F-lPl`}ge%eJ))C`qqXz?!%NL;3@p-ix38byprAYoD>&)+0(qdQ#k3V6aJ^*DwpLEa)9{kYQ772iJU;JS^bigKUGD-@k%QOOll#3*~{pg^2=L8<0JAeOl&@xG*X8>W;&yvOis_Mmk%SGf$6p@TJU_@=oOE16hMb=O|*QYzvH)|%;+F|5ds46k}_P@Clob1UI$xbi_6FbZM6k-rjE5jgRfMmzqCtId8lHW*-9>#7W>{CLD|5@GQ+*MRyy&x~6(A+1ci67Wf$PF&fF=hgw4q`0|I7XbYvo>qFT)woSj(xM^ea)tOGk}OK9zld|=3E8>5&MJh_X>RMx|L*<Vi6uJrvqSF)!qmB)!n&UcG(Y?xSFAZdA^V-lWCB{7%uLw$KoM=6apKiou{$xbEe>oUmZ3$i8PGL3T8^Z;i7=Ng4SleLI#5Z+a2&q?Z(OS-x;9b{?5fD5P_}~=jiZr<;8W0Uv^ibSmg{%pw7>rk<funnr;)lt<R1I+H}+p8gmB|^}lEBgk|dlyGNlF@=4eLey|j4mCOYyy<F-am@H8(2v-t+<0s0<fjb}#!b;BGvHDsPFJK7sHk(zcF2jq3w>ZiX*YbW>AzZS^Mo?xTL{~40D5N@iY#Y5Wg%S7<f~PqcF+iJuJSjl<ShbGFv`xk0+GXc(nqzI_vk{UO*Wba&jY0a#88KjoW8ZD(^dbK5k1EFaD*1~^4<4Rizgw`ZlNSx1hfiIn)4#h!7ctbmRds(I6=V_F1|nZY5Bw)hO3-3xv-D_B7R5>~Rp00QbRI)&m)mu;D0D55%l2AC>MAfUEEC~W2N0O@!RcHJ={>W-F5~gwo`RZiB~<k(9z>$iMj~w3m%~VVTRa8fEeXwHT+I7~)zms`Y#A0buFAOHe9;nX{z#A*(iu-O*-AI@$(m7-r#SKGZRNO<?0Z1e`}<0(8nOX09dSvVJUq7r36w2&iC)$qR;Nf{;M?j84I=46<qa4S6ePOv1xIb&g#ZqxRKjTmVMW|nFcAY21nAL9F*3~?3^7-eEwbUhubJi|E|2fUj?Va8{Vb0srzlIOpBs57fWpvgZ6!ZTy?g-=F-w#<js3EJp3*}`M|ky~%dU6t*~3FDm+<;<<v<sMoVu}<fvl+Xgwg^T1jK1qR6=h6nB-Q%gat1k9H_;xS}n+<vh(yptvw%|pYC17SqW}hAvrJre9SAbjClF2CXpgL{6v!U`=-!Cs4n~@($>fd5X3&>ORViH?dc5=5~h1H5nmhrw)O0isDe*(66$aB=P~nGzJyy`D>tM{dU7d7{#d)}$|!6RTGRu1nypWJ4{QJMmbEavM2oF2LZw0MY=HoJNBr0dc{4Y1>IJm(U;$E?1vns|%pw&fs2)iM|Iq62-@G=ur8c|up&)K&3vSfaLF?gP$Yw4;^b6!zLMx|0`<)T8(RKz+kJ2rwXtlvzm(f{gmi^jn1&0$=Uyt6pd!D|fAB8q;zE*&cY&zum9SWx(2w4H`<&|@@T6Fp&H8nm6EVfAXBbSOK2L~T+@I1ejyVoU!Z`Z-?OqNYKaC)4+foW3ej{5H!=kL9OEMrrIAUwD1z^&;FQoC{99tLOn8%Gg}`o?c@a7K<2ICyUqF})n+$FUYxo)~Gw3B({8Q8sz&envZP6foyihXYgT3C7f9`a!P$wK3E|`q!J?Ud)fP>SODvH@j&0B*gAQnP*dj;l&_Sa>o)p^Pg)D#>xV!qaz;=yZ2!H?4+}v;dJj^T;&DW_rGC!zyaFuK&BYx<K~<vo6T`)#h_>;PFPu2sW<}{Ao4$yVxsgrS1O6^ry^$I5c$@jcs-Qiv0PAY=B`S7WjWd<JgQok-9GJxTlRUvpQTL4XJb($D<p{Ia9{+@wqZAx&T^7aBBTyx{4gTBI5GAT{^Zz4{pQ6|#VUAm#7v{fMVSr1qBZCzq@<i#lm=`0i7Ync2Oim2i-^_1Ii^B3cTb9L=oQ-zE6FJn2zF1YN@<!9-}vtz5B7hVIN_{5#!SuN|A)~~g4-)F5?vItXnBTug``+DAxs1Ikj_=Srq8|buL&UjnRK4|{x;imKnAB<1q##q#$8)Vmwb!dHl8f=wyp&D8i8a}ejozUz8s7e+)ht=%t~qRPM^GM3bOEhz14=7F_t_Gctw=zD)^f=06NwtiW@Veo+AIyJ|;;WDCl?65KTZ;x2=PPND)KyuSVn~v@)zV&#b6bcE{A_dr{>t?OJ?Pwjp9CR<Ju2F9xW~wrDx6r@#e*h@}AX;Sr}1?P+|!p%5q7j|<MAidq+Z8yC(2nWc4wVzdAl+R!W$wOtPZp1s=xdFCsGzjDTUH5=ww*mG#|9AZo;aB=44i>2C`aS=<PDUgKvm;lv<^YbS0b_Mo;Z^tY%<kbpx<b_UyjbJw%S3Q^Swg&F9Bg3~We#??0IOQz!S6!!sdrM`36F#*(=@Va%uNwk0p7RBM*5u0q8>%04r|N6lQTYH&H*-ZxJ;m@=f>xD5P@}7M@0nt{QnxcHtoc^7bg=vpFmr{m@RYA}_otdI{I?E9q|?-R6U+f!BtSU^4RAc*8T!PL%xuB@Mtk9*N_x2brRBwJ9zdy1%=a2$4=^C5)sPfHH1(j72W1vEFw%X>MI2tDk72KkwD%Fb;h|6|??kY4tY-Hwi*OJiLS_f%v*i9McmuX*C@kakmGlw!0wiTZi_TirgXP8%mgsVtIT6pq*7y5y;@<K%!Bd-<g6rIi`-=(3h2cr_fG9O3c^~nOjRVj!4kUtW*6apv6wWBXiNJ0KqFTkk><0OOWM8W>r!Wfej~ae%f#f(&+AXoYUtrh<*PK-3XwBV=h$3n&;Uggl*yO-0_w)(pJ5*tj)3JcZ52-g1n&t@+43ClHNY2rJtd;4V1|nT<FdOtY+GKUI%g5<_0+onAhk+($r_jyY@K3C0MqVKi^N!HsP`eU%GLap+!=!%>lvLXH_V;xb?+3yYz%{x%WjM!tNeoRt<WqkCa#`+vbrGu0{*?ftPufQcQ^N@;O^^M$h#T|hVv`4^j<@=T48r?917l5Mvv5R-?{7<P-j6KC6;{#2MydvWt5@qCM|Vus!fD;7TO!==ce{$-*e~FSkJWAt_|d<6Ane$vv+fG0#75@Ia(t004OIR&4oPchN+%jF9083Yr#Tcf0o{sojC=JF?+A?4{@~*fmfyWiSjvJO!?jRXDfL=j`UO#s5R>H<`%$)g0d(x3zanqo^8&Mr9PT&a1(g7#qoOhpM)j0|@IRG-1X^-YFw#j^afy%voE2Z))ZPu0=zXEEIlA|Ak<q>)lVnLCdTIjQHzknJ!U17qW;sk!uyB7>7&PKW5<vxOUUF_7<+`I_n<^hUFgqvv&tqlq?;VOb$d_L<Dv)&_s5m;ZqMQ7`B`}riRO7qosn1c1jK5zR!`){qgf=M-GR+_1{%b>jFC9?a$mwau09lta89|Gr$!JVML6Td&Y2OS)SgVw-^TdE8a}Rs_96Z8h?_Rx~%(QzGlBxL`Y%{>=3$@6*q;{<a4UX%~mwu`InyPo)W&%Z&{2nC+PIAeix@Ng8pcI|N;0Uuc8nD{WL#8*@-3K~Fw30oxd!UF(Lt1)1qg&8Lj)EeR5TaXp!8F8CKDNp8@38EdHi2crPLg?!mw@<GXCyp+PN~6VGwp(ocT5x1rf@vqZM#5ld}~`a$}yA7EJ&&cG<v%Pyy*aWW32WX<{UTPWX&<8NyGhxm3^b(i43T%xE6fX$$E=Zcsg!*OVgKcu_>#$wlc*F@zDn#ypg$CJ5M8I4l0MSAPG{wVwE=%G$#1aaAeh9HRa+<Bg4{!WnjfL6S|oVg3;P6Dqx2$>Rd%Y7j!3?uId{U<Q^YUXC1XobFHOzi`f*VDoDXkcq26NAFHwO1fWK!moX^-WMQ45>C`<P;Or^ur*XAxr$VfTgg>AR1J{~t?08GJ#7|9w4hyk;FA-=E^u?eB&{ACJ-}%v0G{);P+|h?4jkN`+))auU7B9o_U8b-xMsp0tz%9>UJ!F2;3)3f+;xdWZn|BHX(pr9RvOfik;5m}h@di!qF%_@;cBt-qF{k78!-e`=b}#O&1|lTeB>&o-N5?Q7&~x!0+E@q7*yK<!LABkIVz_-?xX|Gld&XWJ6clJnenq4;WPXGwZ-@(*IBiHMI^p(Y$<FllvLfdaE^`OI=p~g`>PoGh#SQAFP@qF3$-r31BfvX6x9Ww3qi3BT&csn)s>UGO<3~q~o<aoF8y=A0SovN6;0Qvpv7_U=5{~<)G-xr9*J*1NF8+T2V~g>16$c7ML)ZjmJaz3g(<~2z2M&SX;7j{BXo$BmM+s)~f)O$|w>$+~=#N`{X>_pNSBk>1LjvK%&wvJlqRzcR{;036Nmlmy=lSD56^tpeJb9l;KafQ=$L~R)GoiRck?q+IWn6?!)SbvJkRmVA>Ubrb3=i_ei##6S3qP~7vgloy9Ab9KA%37JYBQitd2kRW{mlkV41BI#67R?F((NM%t@AA(n2A*2PU}7oh*|m%5u;DQ7>f#J1n{94l8Zw+u!vTb{Sg|%;9(O7v-Z{KFUAlJPf}>zm|W6GR1*}sA98?lSd<&Ki{gewe}bXHr*s2gD`zwHgf~DL9gQvwOfW|rBe@$LMg<P452}Gfm7;H<HxH2!D)veHeF_6((r6<WBg}VVcSl^>C+$H#0m0CdPMzeswn~D0I!VF~lS3sX5f;HOFspk7!M|!>v8#fgg+rye)CT!g$0fnfFH+GE+e7spExVq4U=cu-w$1*`j#kCBNnwZ#Z@S?P(hHuTvJh!@CvZr%CKQdw1u2d;+PWRNq08*d-O-iBg3J9R^~JRR0<=QP6QS$kO2Nxjm*hM#BStSv_OS_j{e9hF9LN>gX0=gdkQfn(Dgp{$9~Wvn95oKlDY)6}RyuDOThZfKSa~MJM$csW<s+gL5RwkwE+i4{N_}y1ajOdvw6YiX2PT{5K2_U2piOuO=2~MJWH58Iz*2lg%e;bAX`aLt^6w*I+!^3OKwa>){qtKBK%Fem&;t*7U+y8e`7ya~fQJ0v@(}!J3`qQ!Kr3CVkYLDup}3GE)A03E35L4PoGFQFc-Nke4uMhvmHp@$McJbB0MX#QS?VNJ+cc^E-C)JZ&!NN>=3oV+WtoR(M4DQPHOUB;D5zNZX}eHYvLQ=8xhAd|vw0(>lSA7&rMT^BD2f{g^Zze->E!3VkwSZyJ@3L2!5NW*x*!dd4JG}6+jW8U>CY4Jb(ET{({~3+iZx`dZRbA_+JgExDS71^MR->?*~ySk2LhVvUDm>P$GYcJA(fk$LBW@x!geba7Nn8xQSyKGqlwilmY5Xew#ivFo|FjqjYe$U+2Fe6ZO0cV{-tKjX#)e^arNYzGA?@AjbLpe^6QUgCWddnC!`w_k$r8_(GW)1{gvo3N25BX#igT3rQ4VpNEaRZc&Q33y}zRaX(~W?`KvvHYv&1aB*#X@XWU{Z`eHegn_qJYa>Jg{`+ylyJG>H<@1X8tzvPUE6I_{v0}(+Ac)xTa@+2<))ahF}30PQ*M4X8ChgkH^MIT~S_-<&`lkSWg#<ka=2+Sq+{f>*4D3^v-BNjsctNV+H#Fy}%h&Me~Lp;?1a)lg?E@qmmov78A17Lb<)W!+xf3x*Uru86yCmR$g6qlFb5M&t+ymG3+UMfCOHx<a9Wi74}2wa4SYxp+Ui(<|vU@9(!Ngo&SNkb@o2*wj0u?L0WHKTi0eWRyNwazqQn5Qz9b0gzEZ@DS}6mhCx?8yUcDgmMx%VZJx7AlT9I9Y;n#_SD3WNDZ$qaG9Gf&<lBfj$cQ;iW8Nh`7%GwRRwnDClFqBl>y9`v<mfGj|>Ntqp^&lSPKe1X+3akn4r>-npyYyDyZE1pR_EcS0QGL4z($jhPV#@tM(<q!L$73ID*)xi^d9>mQd-+qYi@aX`|Kb@>kzKeyj(|Hr@uK#+xg-duzLV~FO&uvrACiWVSest8}ug>)>5r`zGgUwP3%!ur;eW|H`*%Q=V{-)cQ|^!T?00X1DBzk#eCHK@P2A!bJn9L(g(+ey_54zny9x4?O)sCKxJmH7X-WpWP~&{fhGoc|NIAB!d&_jQ+7o?_V35C;b!RyG=Q9Fa;g(l(9R@vT@zqQ_ZL31~h|<mx)mR>*{=2`U}IOW+kTuV)Tectdq>b!!VhX9)AB%{yt|N-=ty^B|)TB4IUbG!B5(By6}V7MLttH3X?BJBgLe1jnYvN~!X#Fj=2}#n8MJ=Aw6BbIsxVBi{-kXsq$=^c=?@)!WpWj6N|hzCRbI2KnM>tH#P$au;<yi9_SF+xj#(+aW|BQq-S+=uT%8)kL-)bL~ZFi@HXp9-E9M<rQ*ov7}wS(&Rr!kw!5ceIbdqOrToYsd8r{9^$*FQqWAiBO_532#a?y{nk%5+4kS{HjhvtGqqS94JJxXiv$Lf3)zavs*dnF_JER#@tD_*I(>ft`8pbW(@6y6GJ$;9AcUjct=I9emg{Q&lz-;TnCL%CcDh-O)vWO7H#91S=5&<}tj{i#92>VrW>I}N*Q;@en=*P|H&NfmlV}dA)2@8nhGb4c63JzY%UTj|YKEg?Vgv&_+;|g0Gn!?|Pq@M4BaY1oG6WWJ0GZdf=Pxe9p<5A*pF>IZwoUSE1!8e8qwdE&E({KV=7yg(6rE{Dq}GqhpshfC2eg(QuD6by6*<2g?uj5wr9NnM=c#{CTPOtR#of3~^*z|Q@2hsU1H?k&JVo&d+XA)(pq)s{A$m_y6-<n2?+1|yJ~w7BO96$R{<lmnQqD`yTJ878k&D>nRJiILWI+=tI#K%!4I=a&=#WOUL;c{IEJKlxewa-@nntT|58=damgh=PQX^)N7AO3(ZVuaxVAoQ^EYQR%+S&$5<a65STe75tG=pv;MpCdveV}$xS@T{3Pn|rS4Xrr6y7o9(2g7FJEjl(pVr$H+O4EWyL(&}81wYxvQqMnXWa+p}6hwL&+n4(bgX_^_+BDl9?H#BJI20tHR`vZdTc>CLFviqS9|Eg_g18%&eLd5qHRhAJ8j*ov4L5)kW_V<{Gf91F(0^629vbx5bCXH-(u>2dqf-+@k172ro@IG!8Z>P6mNRQ#kVClmaI-ETLcS%5Z+K;T-F7}Nz@u8emkvrQXZ~tvPc#OCpy1f8%Xqc5*j^fE7BkS~Cw6y;i}l@NeWv>{0NH*?eo3$a#Ar?Iy7aCuXep<sjn$>9{G%*LZ_98vR$<>fG-B_y3;SP4SS-A)18stSob|hMOO9p{3?2%DdprzYsm0nTpmHupim>rn*YJci-r1W`>o^O?GZQ9rky0|}r7_R}+pS=391W&c5IhK!Lr;ukx0T(mcFtlJUzfqkyS?l``L{tE9b7-Lh_GCbBS+n~Hh`y?FKmKH1bsw4M3fAnn%^nc<}`U)&}hK4{E`_Z6hE~bKdxJG;cf!at)8V&HQ+{W4eFBB6A;_g9xddehz%kZ8J~$0y;T>)oC?$ILcbzQwU8*V0Qgw-5~kFmdgI{aS&uLAbGnkE32NlJz$xAAc(AY0jJi4Co;+xy<W&9#0-M&YNoX|{PTgy0HI`fjgCQn*5ERkqNvgXv*brq8j#e)9s}5N87=avh(yfbv#c4v<x<5rtV-UyJ2t1*9*?E45Hujv^ZC?b1^L4O9u8d*Q?&AFfI;#{ziPElDE38)$4DRIfIhc(MNtq4*B^sMDiLTeeFeW`+i)tvoR|ALyxjh2k$QxUMWgX<}a+@3Y4;XvL{ro@`)x%c|Th<ka)ZkmIEm0E8%&t)bw2N1}K9?t`g_254YcHNGK9!5MzX^JWp>%&h;ayWP`$mXg4<8y+wc-H}jteR;XCQG&zcV-cmZofO;Xk853)lN+sq4AKC>Xp3r%tb{VaMIAPhf(n?WS)7n{Q-Y?wxJ_dwHmS7L0<233P^x?Svvfjjb8rxdgV8^0S<RCy|0a$(<S#o~6%Y6}Fuk#(l&cC>7fIVouGm<0u1olHEuWf(kpK`|6MhPXNj>Wq|!lDZimU^E9PlcE8gb*0qYwSf1OLE{shzk^(wSIU|oM;eW#V^Yl#2_~>)ee;wc=#phK&iGUH(F<iJHTsrXCge~|?TCnQ2A;8C|r&CF<AEY=#9Px%Mw2a|rbS@JpaJ|pY_zueNZG}WKp)EF#M``SVkTk%B@ICoOy#90fUtP)WLqLe#cBHqpMc|bOW|^zhNV?cp(;x-0YzeB0<W*(jc6@}!n?jc7GC3oj$ft;%8)2{*Au^WOKf|77jK6)S8>}DA`w-@le3Q*qWn_4F$@yo>#EXG*WQsn4j+C8%=Z^LOKx11G%wHL6Vc_Dg<G-T+GfhLwL_VPBHFpmLWmXuP|2isk&-x@(7J(M)&j&Nv@ROc`|FBmdM15V((G<0R)Pm1)9)AMjw;Q&NG}xFs36qT7?)S*B`iF()Kiy7da(DJ?MDHl-T?F24*Gk98J!7#Bw(NUQnZG#4gYIE9Z1=gmCq0R3Rfp_CGM-a%m2DhrsDs<Nr=1w>6U7wr1b~I+(*)t0pd2qQrMH)Z!xLLu!vY5m6Z9I~p2GL;HRuj#=Tf=$MjLi&qMP!rwr>GJbz*{Ay8RuiObBUnvkLc2fJ!xERY_N~2*#DfPyYP=DUGOyMLxcc9tRqDmZ~DpCW3t-CLJkVkkO-JY&J$f7+tg|ouCp=R^A8?*FpA}0%iL3w8H?dNQeJ+=iN?q1D_f7T1?22ct%Z+-*pAEO9=B{1VCRs(<ro_uybz|m23oG{}*0nIqThTM_u5VQYOd(5J@0|XH&lQHE`5;JPc31)BkC`?_t>&&FuGP=6c{+jh=Yq(q>nWW+I3#Uo8qVvwz{z^ywa{6-)47{3cw2o0+0r&Wp2d$BPuU0z_u)Vhf8G><AZ>lf*i;UF7el3VP%?+KPXo-Jc$?6Ca!!WxrBt1R8ihA;W5@D`N)rK2q(QRM9uX_rXzjkq=3GZ`|E~G9?%pgy3fuH^Qz}1r?0=4iGUu6C-D^%r`B@KM9zYOwGzds-It>#~e7a2e)wFIzJk+3_v=vv8KTutJVS*mu>7w7Rd<&QC4OJ{Gk{$QRFH;>~PlgN|4(3&*xrKa?gkC)Cxr8Pu&s)4+1iVypkitJ_!Efl`Pf!HC7l1)Hj&WXZas%2{af{AYn4lU;Dh9y)<j6?_ikUzjfA|muA`8G)LPYcxle>q^Te2K4stRWK;b2U6Ga7oZLOxY|TmXzoO|dPNqxauW~nwA5=HY_=^cxN3mFm399e(PD1>K+?>!DNe^5D?dzeV9NOw*+sLWHiKkE!;9i15T2Ui>OOOV7@VjhI^0~qZBNcoQxqB4`p+V5uzfe#X?a1^^UJ5PCS}r;(yH3DzoG(sAp<Op+!CmvQKnlzy34M5Sl27X^F5f>CJOw9t$YC*=N%1B~QG#I5l1pfak&bh{FP$xfI9#F--SHaZE$`)H*+e!=+f+nQ3aB|pQ9LZb`WBoc$OC8IqlZF)R(x@0`FDzk@)5>xc_6smB)_z^^w`LzCSmf?tQNQ~-@Ll0w^)BAT+!-_sS{lVd;i>f4e^!aJ#6L&t55)#%|c6j^jXUOC%E#7@A*Tp98$7*5CjzPv7Hn^piWm3%M_yclGU(drO#K5f`8V~!B#au7lN>GQ%zAik7r?`(|@8&uF9d#GZ1}w5Zr;Omz0M+3A89GrA$s>x)}Y#nn<@D`J-l<!k&g_jAV)Z`%0y@;SUT6dRv&2I4S_81X}nqG+=LhRC8Nrh7Jw?-a^W#hTU48&@d!>*&ng<%Hv?Yt<!L=ql$*g_vbW@0@)(-E+N|M&V?)y(Jzg#^il=Vy+31h1UWXKa-UWco_M^e0uoMZCV{VFttCG02Xp*!z;m$$YOP@Xf-Ym(Od#ryE~Ct16(JIV!+{MK)lASN0|ht!+VZ*woq#{TF{O0)?!ySbAk#+*mp%$cPDZkJZ-(%yvYhwz$1tCQ13#=-?i~kV;Yx|rDRC8|)LB(u4S(Ju1Pv#`AnrUeR1Gn3&ub9mbNuRFn9WBFzJ@j5g;5USAxg7!;L~b2MctdS{T%+)X5mr*{OK)Y;@VrOrZMWbm?nYX>!2__eep@Vu9^-Y*o|IU!3~X+E|^s+yZa;Ln~0<Ekg7fo-!>{JyrqgKH$vGBEiC@!ix-!@c#Q#{+G9yRf3W)WPE-!uJEGLIBPtu<nM&2n5sxH^ZX0{B)oZtM%m!(A4lO7t8K_t=Dt%COKItVaX-5p3SfNTsr0-sFJ7fg~K&kTq>!PvVr#^nUUm>j#XYb;PXS~Eu)(n5c0<HKg0q5`>4_Hl|o!%nHT!n>Guf(je#SG{<c-t%sJ3@_Prj~s0+H8gz5=M$nZP(*-hv083CCIepAHU3p$r*syS7zm<G5mT8To?rwKHuz;Wzk13v#N!Wh7#8Q_vN-cV`24*fWId22B9;`ZPlSJ;s5P_95Bp9DkXy1vWE!?7Y%r^e@?s}YW*U|^2G1ZYf`LGm9P|RyyhYZvQgbbUhFS}2SeE-KHQfRczmdu$&$L**r?mbmDDWAj$n%qn#B3Tjsg#d!whg|N)$@ha1?wM6q;KZX-@$Bmp`;v7@81w#XX$*jW8g7Zlhu*WYQ)R${4&Twi=I<k*4ApU>eUZy=KN3eh1xUsu!DknmDo6$OTX39UgJ~B;;*-+)3yBR?$Q~4l~3sc!Il=_0m%+=$QqmuQ}&}nt!86==^ig?4iee20x`)3!beaCWM@&jV2WXt~AIDo|6wL@Dg&bHAyVQ6BzhDB8tr4RUJh5cr2f=WCW?BIDF}Grye)xJ2M0KKclvyy)>T9?@@#<H;7DXmICKEQ6A$*8;KDkzUq&e1<b08bfe*Fw5Fac+~Gz@{^D@fd_Mk;6xAQpKa!P^wmw~m)qvVurJxTxioWA{^Dg-Mlg!dO#mz9|=0M&Z{|etyh3@gu%SrVa%ZC4f`OqD`I{2J0lZUzd05@;G#ZEN5op%h3{Yv}=R<8dlzR#YGI1N&R3y^|P&3)A3vOCh$%4Nm&NCsMRz(`0jx-H113i4V7i|MM1csYX*T(58ikv@?3rqHNL0nw4nuHYkAJNY34mkigD55))Yx&qwy1Q-7@<vL5=!hCSKUAjOAVpRt3bXYab3Q|$|tKC8k{uQF6h@`3@GF4$lQ;twmP^x~<GL&&!xz8)u=tdZSBP5bU-cO%P9!tYj)>39tgyFnEjNBKab0cz3NZrvgrtc?CNys*b?GyLAY5U<jXSk3^y!keh8erjQdOpPK0NOk+1FICQb9}HNT1pP@cCcAz5B}n>!?LFrXE9ol8Ctc;qQww;kC(VLCPHX)K(jLS8z%bQDLCl2i~a^e(@@2eE?9Gl^+eEC96A@lzSa|=ZcSd^+{W`+==oE{YBaDxaKu4hfeF9GylOSr!3Ed8Pp`)x>3T1*Mmo+F1X>b~K$d@1JH|xz_*MWaLP@IzNgB^JMaMKAa#m>)_2A+=_SX^E$$g9Y64ZX0<x>f=%FRQSkNlddU2q)C0w^nl`;f-Boix`15@4qx>l^Yto!8kwe7D)VqGWiJ4%FAp89WK6`?#~^nxtE6sxfU;R<eIuNgsh@GRci|q7@`-V{QV`XbE2N^<LB_v*6uVGs^M5BD@em37#~}fyjZKe5i?V5hJ<}>bVeID;A4E%t$<_l`&*}mvAfL=oO0?T8rO|&&8`YvTYpmDXBiCdardjbWrhl#fVBpGDkM&W{}MnIuVZVScuReu9XABN719qSS*LZHwz2V_hGWANVbH9kO5*ons18GKRIfnnB4=bNSiB21iV3_N9(+PH}LDXo{S!~<eiDmf>B{zu#Jq#$~@^i7iDOGmCiH}A%a&SU6NyoWJIk>{f?_hASs}DT9zWYZCk{^7I(};s2IGp5kp#cwEa5o;3FuRJ#IK-Y2P6E^Cd9w_njT0?{a#Gb<PQ3sE1Vko_feq>mVcGOFVH{aU}KALtN+rYI%TXFtR1cQ8ym;5YaEB${u})a&Zr_lnWyDCqgK5D46qV;>d0TX?Nfy-JGP3|1g#KviWC+SOyy?lZ`Gpk+qr-e`bp9h5~DDP(j#bl@Z#INsZ$0mxmMxngiu?ZHe=%&mjasxpSiK14=_Np~$Qb?#F3kWH*Y^KZLgafcDyRq5cpg`iJ_3nm>dlFC_XP_21<WAynJd$`q3(E$u9ooZ_u!4gDNk5|L(k<iF8>NFrj782y;OZ>cTR|L@Q^Fd11N5>2!zJgEQYXsfK&MtnmIM}32D2q%1A50RV0ErR^iSpA4k%~m3U5F$n(H%YFM-=p+3ziDYN2LBTy(&FTrQBBT->WQ%?$k=j=jt3s^_SjNEVb`S)*9g4#_;I06pM5J(2C(dkP-w8er)x_jLvG2!4{w5b2_{DXiuqV{=+2PukW6@#{EAYAb}3r2jQ{zZtzn90GmmW~!d`t4*;3tcT-~Jlqz_w715>banmG3~Sx;t&1+EL-V2Y8;0DlTw$xL&=3{e9hw+b!LnxWKqF)WXAOk6hYhkHWPb9h35-y(p~;X}wCXZ|ILYOTryifs$o<1~nA?U%5q(XkWkHkg3diDz2XKiAlxHeX3E-vF`&Al&^zJpijLZHd;BD$tZMc7>(J+<xzA+~5*9ME;qI!<Dfl>OjMsOaJO-U+(0BD;`ltX~D*{b|90Bb`w*%N<Qy;0xG@mBPZ`?c)dhv*f*G#d)yoa1%tB0`O{NRYr3!^OsF{e<v^7ounLn0Y40ndEqD2~g*|II+}e@=>hff`bCxuVXzs;_t;aHgiY7Yi*s*-Z={9U%A;NIg>}!E~#YR7j4C|C0_k<}UQ2UU-ssMPQl?5vho@HqMc1Ew5NIig;;AMLgvi2)m=@oDERx}G1C&kf4iD#qe#+c%YN~pyD7<>#{e|)NQXVAigU$Tlz`T03vgBIp}bx`X6jke|52n7$1Pm%~%AgG-Qs_(;O{M<zJxC0M!XyeMhpr(~48_V$_55h@$9CtcAD9z;xQf@nfVrBMxawD_u_t!(bJs*K^z!SW)L34YPlJLyG3mhekvAh8Sd+NfGOc#FHY)SF8D}Bg-mmu_@Fv3DKwWzmRK66q~lK@`Ibp@Sb>tbw2v3f9qnNjUVYlv4}W1=DaE33+3#Ti40m~scxa*k}7sB-G*x2@QIQvWEYPia&hRSw&8KDGee$&y(`Z7<o1J6Afzpvj9)YV31MWx<(izhVRi@)R!Uev3q3Eg}?zuS(FIGVBXI;J~cixHLC*8Son5+z#-LMC43bbixOg#HDl=ttNCVNV(qBxUB|@?K5y^#(S%zV)5w|s#@o<$Y(gngv)i@=QV{(Pj6EGw$^-i-GcJGg<c408s3cxU#A2h?w}%n*#bTaA%@QkZ-I+Y3MVy%Cx&MM*t?7>9`|k-UyUmXiRg~vKL3&dDTzMYa`zBG{fQzY`i#*1HX;F{&%Uem9ejRRubV6hJ?%d0=?jK3$xi#wvTY*0`SMf&$FI6b%4BxTSDn08{OJqtJgjHYLCgPOUMT3*;ESQ!PH$Sbg-+fDb+dJw6Qbuq7U~HRXSbzB$JxMYGKE7Gr9y%D^~8$~IM`eKsV63#8{=0Fy0Erhe;I_-OclF>$Vx;1jWj*S(hG>aN}K{v?&jH;#g_IU1M-V+Qefc!)a9=GWWtT6%yHQ_v{78=*J-g=>D2OwB5gT>kfKqwO;G{sUjngbrgYf-vNddQ(aWz8@etn>j-F`{+EPUoDesvu<~2R<&TsD#3>4J_ETSQG51%ZFWBVrp>c3g~DJ;qbz0$;m6LF}jZoINH;DK0x@{7agRo|gMl45#FhBPTx9^K&kcUE9QdxQ~BWKWADco?P<MP4yxA~M2ZCw9~Q8XzFRjl^OjIecvopHYd0S%xQdk1Lb+?K56G{P5D5#+cH`-Pq+oI^YPl!USE4kpp16?Fwwc8*w&6M0}3T61O?R&D($Gd+6Cox!F+$f60OoB6uu|+P1znD0L<e@7xcGLaUgW{!{rNaH<ioBGJ5Oy>f(<!Vb3UcT5d#d1gyHO$)gomWp^*bJQf_xn;wa@ZXQP4?JOOUt?7QKbY`u1wi=A`P~73bs;3UHt+!HM5E8kjv#_xfd_dG5ez84f|E<6Y${o>9Sp|yP0JL676>CS?UB&S5^kK|0tuki)S^XAXG+m1)SeplT$nB-6@cXL0{JL6pf-EEMzx-BBrXw_QSh38sx%?wyIXOn2dl@Up%!$NAKwf{W-kn)+?hY{j6F3Q!>E6UOdwTVa|sI#+*>G!qTKSJAWv?&9w?!f%k}CpZiJj%Fe`T+w@PKim?3!;+~Rz`Wji~{AMJVZj<)Q+29ZNM6nc2Assn2*f3ou${Nig70=-XIj2C`VX{{{owii4A6d&?NgYBj1`6#hFRS`;j^GHLH9q({5KIcSjNOrbyxcjLXT_kf<+Cd&>!T(Ao+(WtdKzPeM=;=(V@q7QQig6rs%PwJyyWPxV&g=e>7%o8t%pc}1LNSheS&zC^xS>#zF-kfVq9t*~J*y{E^a6QEDituhc;jyCh(Gwrlf2loE6ijLDY4*WD83M9%c^}i%ojpH?Vi7V!4|sKx-_X{*|(+o!n^63bGLJxFY5C%#<8-`tB2_`vyQ&lMZ$(sKxzeJl|>0>36Le7_gi9UXMBQ%5?v-s`dCp)u!D5-1!1=exf8-X2xLy80xXdzCCH2FK}9a>3l6a*uNNeP-UZKzIyg-AJ@JEFgxMRZQ?x=Q5Z{n<(9b7|{TN_Cq!|GQNBGmrnBU_V<YrI?i$=u>HO&>}6$RUDT+?3>Mkrm9mW-ByfKKq1iet0gUK4e!4sCP2il^=I6%iSk1-TtG?{B;lZfM>x;G#E|T#>OBQ7^A-KKg`F;<h+I>Ju&v;BoLAfcJ0No8K!+tZ@~=k3>Ey3w%VOTe4P-EL%7b_s5_^RviGx;YS`kVaJ}5%(*Z;YKBCr3-7`Ot-2+hmfLi<*Rs_#?|bbW^s1`uLtFBr*FGjzvOkROS*V{0mZ@%m6sFC{D={oIdjd>5_ordtXg<|Ch*w1lCOF?~|IX6}VxHWQw;|IHeJq6KEMBPi^7IYh@z_}t<(xaHHYJB+-fmE@>*#snFf-uxe>o3bid4PFD0RaMfv4+wmm^<$0PitqS*~@VKG=-y$2%Dh4#K4&8&P|Tj>`zMdK}^|oE66JAJBPYG$z;vrANw(K>G)U%MBtBrr%mqnu)cZKsEyAtmqJM;?3}|NX)k%3P<D@twud@y6D}+ZqIN~vr+r~Q@z9F84k^DMgjO}@V7aV4FUA!QwR2eg}0I!`-uqfmrqDcM$kx|xDeW_a9xrP;r1A%?tIVFMPy~NefDUp{w%k!8xw+%z^rz@^~l*(7hJFjf$+{Y{b7C);a2A)Z<z9uIy-Ie96-b&u!k2jN}JT5h6Iv*+6A`4?KYgjN2T>hyOJ5U83DoBO<w3gBpwAX_)%nRnb4*b7P|F<&1`YkH1qG*l@R7FSDm7%ulwha0sjM=*KFe(NREM`lvgjg@F>5=8}O;{4oQ|SdO{_ze1&LcjAE9%VeA>4WR$gS@i4fE$r2q1upp20vZJDOh9MLl-|=K($+B%IL|S#(bz%zPKy#RR6owN4I#(tK$|U3V`_iJd7}M?@I4})W%o4WS-&>0rK@&tG4$`#{mW0c!&x$YPGjtzRoP-FwIz0H#J1Rrh3kouDte~WKt(!4JBL{fj3hXRpY4%_5Gf*(iX)79PP%G69HUY5Mcj#qlq{8PZ)aD$5G;(BW^*I@!HA92QQ?Uf~JTLb`g0H;D5*-3w=|F0pZ<9QqA12ovG8W)?fs_FCIcj6Tq_rBZD<yE_sWZv3YeY-RoKq+E^d*&0VMjkZRB13##2PTS8w$(OKn6-^);iizfvgIX(QLBQWf?0GL5)ev;{7}5AZziwnW3_!LA2LdOwS?lJ3K^gOh(9|yWTKd_>3@LgGtkcw>n(oUUk2gp)zdT##U|JK{Gmcap&yGux5j$*~hn`!fjF%;v6K_|J_Tu_rU6G)XVfu%bsSLWDvAXrsx_h3yQDrd}+_Et0SyN+r($kS`iXug;ka-y-pQH9U~mcA4UjlBE*pp!6u0k{iZ$VxXtbI+!Wa05A0z{TUi0nWhva36jQV<nHHu43+iY>lKYK$rP+lzC#61!wk`}n1d)~il<(FwneL!TW%tkA3}g-kQz}JiwUPw?6d|pJk-R8I43Qsm&LPk@%Ei{4%L%tl8pZI6^+U~C2>+;D>k|z-x%XGi9r{NemYp<=sZY;vqS%Tdz<`LU@(Eo95!(ziIU*}eRG+)OfCvsNxrHU_cQ#X2M;yvx(y2V*pk>O2pw3L*D6KxR3P)K38(gTbZE^s$7#MMkj}u*b2M%}YJmuy|f8LoIC0^OZ#vH-vptnf?DeU>l;DPfh3h;G(@V5y7fb$2mbMq(Z;D^|FIvKB}=uk_G^YTECkP^t#At^}DXjy%^pgs6a#DVOF;ZXfH6!sC*JDvoZ4<he^7Ui>I&7k>Wt!yf|e1RJQn=AXavi%N2)3kOtC_$oX)%x>h_e&;FO5F>p*4qwwr(<SThjNrLlKN43)_`}dxj!Nj$Rk)fN{&N*1jjEBKF9+GrqD`+mmVGi&qF7MQ}7WnUu7WbwTO$waQ~KmuwSBC@6dW^kBB6$bN|Sg;!2tbT6_A|Fv{F$;?oE&6a4WRnSP%b4d1>KG5l;kWf#HoTjEfN^8keXGub>N6Xa)#ESUnmS<|2*5WI(Y3`AKUz89Lua6hiS<<sP8ts5HMmqcud;4VSbAH&U}5Y-zi>`pmq+{`n`#2gP^XMTMc#p-O@sLhKVwq~`)Gq%)$O;sDE5OqIc-np(>b3p(GXV{7iljQ@z$R<J0TJdOckisGyu~y<cm36HXUb(%|tXTL`$Mn(ru0b>o>P6<|7v}jjlw{Y9V0#ER)LrNf`r3)1ABM)Pv3Y0KbiuGK&=fL&HbS53e?H|Q`wK!oAs<=@et-C&wYnDf#k#Pr&Ein3NfOwDfw_#-m^nDw@~^ieJi>{NAS<drh<NHJqjysIuVN<|rh1}YaeM~6U%!lS!_eUmGVC<D3~STEX5!2J+%J`_KYE0o)&{(bNRFU?rgh9js5&D(t~^)DtB_mINlZ3_vIAEd*rBFrYh~1XR|*`Y<Un0JNNGZ7%e9pBa!JjO2jvb=kzDGh$D$m!7IY1PVs>n>?2(Ury2Hr9r|wxc93Skop=b{Z>yp#P6mK{qae~(iJ_0xPY|?5Rn9x^H0E9^e6|S}<Y2+3<pnE*rp_JWj6U#KH)`PW~Rc19$&$wX(u-U&kD%_6crN+?9f9~d7(@V%wbJNj)Hu3rZlwp^)yLoly1y(J?Dz6AVZAF1G9qSKZA~lbh(sk+JWk|>@25Qh+EoG&p%;B_2o++mp*5|ukp54b={}MQv4?m}(T@q1A3CYQ32OB8mPH>{%`C5m97+)<LdoKsfgdk){qJykrMEq4iCnY^SN_BjI=Yh_x(}Js^S8!?WS2$c8Y(5EdlW|Nt8zQdV2^1ftWW*~%jwCIIAXdB_owMlgu)+kXK2ctjjj>|4LN0fWS;N-uoadw2loJ-+9$0V!VSZp5-QBcr&2z)YM5ByFFSSVp8haH!`^|J<(Hq?<$169)HzQt?W(<)S;Oi1Ww^`2;2-^j}Lz8Rx2nGKRdR4M%^G`BAl)XiHdezQUW$VERzW%$W(@lA7@se?u275xcUtXLk@u$f{SZQ+OZUjHwCbljWmP|%k<k**1&TQ*y>}e?u?oAKa18#|lj~>$0&NnP%bLaJv&fO=(0+s}XkjJ3JSI3Zm-GmKEVjow5V$5jA`GKM>HUEqcYrORX25W@0hg;O<LAZvj9rK^UM(YMaKFUxKD3~8f3m4N1j!B<Dh=Fri^z<?6P5Q;1Tfb2^c8MIKup|sU`r-v2OuAWjZEz>yf{;md%THx({3b-eg@`U{nm2i)B@wSd^q?dYUaSie(r-NCyI`!&LMa$SVAvdnGqC&30LEwJNpK(G<8e3u%;TS~BL*0O5vl(0VtqY~oU;%&;02qpPpDZSi;<k2C7Eai^>Af>E{x+Kc@GiU0qFsj<S{Q<ESzs-6Qe60a6pKql7P5Yr2Qot5J?EfL1cb-undMVwGZ_?TQ=8S!OQZgSmouDq>P9njOPR&OdQcXlOwgNA?<zp7xoDOEHBR$uVEC(<wUgcaON2cB&izUhj5`ey@QoXJEspw{X)L=2;wV!tK$~m`us4iK2JadF^TI)A|UyQOd2>r$!jk*!1QT6Vxj}Kvq-=FDF*V5v=_U{0pN3-*F0qyDOhem(t>2A+E||ydyc8Loo(QarSGTjELK?0II(ca!HK(a7dx$G>|tL8NS7gUj1wX~ypXBNx<_~@fc7<rukoZ6*x2;$4?n4h6$0V009{d38sI?-3al`+ClgwXFN)vP`Ngj8GioAk;bdGVF>D(LVr=jO`n%M9!o$Li{@Pxv2~7{tg1|*fgD$)?(zfS`IrEWL#TAn)sGeWV%ky&TtJurX^I<qJjGKUC!If8%9<BsB0#v*je5Hj05>%i)-R2WwF+QiuQa_94Yv%>^Sw!e1xFG9%IfbWYLoq-jZg4?I`7IEsMs|!Hr&R8lb(h^^{tji5dWYWTPQa>X{W$7J)EG{#d_7vqWZD&vZc9p4R`{D8NGtt{k`}efl^SaaNN%sUg^KpRynuB;6COQFeUBlb73g72+dB9u(cIVS4V>t}g3K>9Dw{NLwd3O(Z)*c2M8zJFkMcKwx!AZ|NXOhGZIwJfw`pBzFgdhQx3wh@R=L-Z^icXJ*UTo===1H%WbmV{nsk@NN~Hw36cYMD+M%=_V)d`XRA_i#qa`%JforaA`B%rIPoI5=%wNe4l{+vwv(dTjZ?%!EO>lkQWKZQBTuE9GRGa`+eyY6*^x3o-JlyO7O>`$*ceFF$-khqeYYK6Ymx~~{K()Y8Z!71j0LBQ>pQRYM{FLYCB4H9%6^~mOhdAt7gige~mb7#dA47sS;|4o`oUywdAic)b-k8Cf5GkFb&2c0a4|?xiq#}598!uc?#5Eu;7U;M4eLn3G9tt$o!`E{tst!^5H(1eD=XDw6z&S_ZfTEg``tu>)Q{4-g!pP$%A^MZp6}-<+8!4?J+MFG&zIOVDFb3rLAZzC>&K7~OYHtoO@&qpDs)s9sBXC5{HPRJF4?O_`PWI#SZo1j0DTzigpnjALtK#<Y9sLLdwF52q&OqwVdauP1Hi&cRR_)<I*g#qK*qS#jd1L~1Zd68u`x;51`2OQNiP?t@@0Ba?&u-NL_9tkl7|9qI=`;kr$ORF(^~RIgMhYD4W&?5@YF(#s$%W&PuOk+(R-s+3$y~0;@xrzBqPw`E&J>Q%>D@iFxbrOh&A21dfuKh(ns4b@yDVpHKLM7y+wvIDdMkisHOMj|+_xhj^xGoNuwE}^?+X-i4hEx_3STbYHATL7iYU)=JgL}yPB;7j$+X0QT}0oq0&+*Nm$!e+44QvqfZoSi-LUSq-v#O2sz*%BWixA(DP0t*dmfv^UK{&`Tss=!#_EIgV><)GU$|UyK4a;auyON0GAYgbFJxS2?Oa#kslbGT99sd%ZJE#nICX}sJj{iPe0EbcC@_*=^p+Mim`|b&#kHI@gZLhfZ!e@Sp3WhT6cPQnq4!RQyqrO5WqGb>99;P+Yt&LFW%fi_xczQ^+q6M02u7WbOS~p53qwZ#_yPFzv*4I>VC}~j4vN_4UcZzd-&NV2>S39&Yoa5Kq*u0LbKS%H{ev`j7iXd3%{m+&+=BvzWM3Fr@b>61Fq&ZT=@KYiSJ|mjA~oobIb<q;>5(#>)7WUl#F2kc14IWku4;l)v`rV{jin-=H@kK*8>!_fIhRF)&`0K+LhqyBcdbB)Pq&TXC03<z8&KaJ)UjSDt<dVt?FY;$o(EsCp*f{!7>F0I(}2c}>*VtP0WxY9Lp}}zkbjHQWDGtm6Yo_QiPrG>v!UZa8#<x@KiY{<q2{LdHL#!ET~u49)ukvIkk(|d4Qa{sliyN08<e1gARl=)SEG=L`w-tvCXh9kG~e7%MU~Iz)AlzI714gycJx$xuokE!bOoN)91-b<=h@{!16hP}6X>J`6s<Q>n1z@Uov)}HVOChO85#2Y(o-|TQwuc}y!2;7mV^1=Cx!4X6qUtF7e;t8y=%$3;-Zf;KVBI_T^s=kRpYJCKsw1C+Az5=nPlJ@T1A)HiGo;7iLZ(}hD3`Cm=ghhtec^UiK50aTOp?C{Xu>ZVdS3(BQr12fkYJD^w8lWsc$U4a$F4R{?HSq*MY3#=Qu>>k)_==b^Mh=ZG-&{4z|gSpdP&H6&lsHYImKxtd)kL&)S|!WvzU`hWg&hf+DPc<_s@}J8)5%M*SX4u#OqCi@>r*X>J(B`|es;+{KmMYDZZk)E9}C9MG)^`G`zG{C1@!W8_4@g@F^4G$Y{!B~6V%tfom`B`0)V93L?@v{u@AYR{OQDHsqjs|H67ikI{c;)maufngXj=zUapxB<x_>(Jf*=fPliB^8uEZVmaTKd>NCR(iP8<w^W4j{-(G@yPbg3dAQ86!8|ZR9ZS3R^u$Gz=$qwm}Uj49P%Y#i8%irz`4Y!YWOC@C4T_1`M)}UN%33VtiNK9l0OujCcHWT#2PMe{W_fTSmS$A+!jA*U*9rIUPI9V8(hrn&vQA;Lu{5`_Nun!QWri$`0cmd*Dbi%LGWYDim}~+(ll&u*BXBcN0-c+yGYPHwd5k5NHDEJD7JTSCr3=_s1UhUL?efaX1ucNSDJ<=<E59oefDR4ekTx6W?<j>)9odfI5{?S;I21+oeVGxspEgb(igl4Y;UBC)z#JIj!F)(Ev{5=G*1yvn&m-p@}nKl?D`~)SPhP>JrIisu)mN@U#d%<IF6Sc!h_aP45G)|-!bd%TvR<eg13yRPe0bOvOJhbHJBpJnSe^(?2D1Q9mY6+E2;%YvB=jnc93+;PbkT7iBbzx0;F3)#fSFm&}2K&L}N3K&svCcc&?IFW`iOgtIO7}23EAtVcE%7ZxMjBh%D+-hFusIgYr~tKg`7h<r=5Ll@DCe?}csh#hN<7Y%+3ryp#9PUBTh)dSJ3ytFTfO#Pf&ByrzaCQF9WQA5Ec*X`^_$;Y$U|OvZ(;qP<tr$C7Q4a2>4AI$ICLLKvpi7RE$rqX#MR9+XJBj#yAvSj7GL<U9Q$ZDD}i7Zm|cd-@qDedRyCS-`vLf{DMCd)jaR2${Tj!+ULUS;4-yWB~qTt1CRcSb%~serQcNs{V!boo&MJ{DJ7(S<eG`^D{-P9i8Eo3q7=q>5I6aD!c;co3MykNouDIA2g2?tI)s^sfVE3;BlKktTh4eY__OICZ#*eHTws>op^0OVd<1)Km7DB3WIeJ1GW-yCDeU*5J?Q)tMD@|?2Ca5-@ICYN8ymdQUeob8D<F$6S#&nOJAvVy$JE4m5Eyat;e{Rs7&RqWN&2!qx6r!!FVgR)IKpDn!N3@RSq&K2OE%Omq1$}oLvK2^;j!I@JxoN4J?vH14)k8M~TL|;9eG)nW{xyO@UY7g*Kf=+*o6s5ty5)V@+pY`-u|5?oFF^Ms)8)NKQQ@7#4>IiwXgz0;B@B0&umi7&jpJpjTDTDQ2VUCba-!7G0g9UA9za<Q>7BC?b=kwbuMOrm>l&Sx3!5eG38*HK?(LLGLgd3rCi~H8?vP3elvIK%<!^)czwz0itw7FiYFO)^^T0VdH|bfVs`4!G!}x0hj{}1C69onH9|o0D7Z9farO5Dhz@!5;(Z9V3ANJs~d}{Q9&zhO46_T)+}Zz3<hEsU9K{a41>u4V)hu4nIg8jTzJjMDkm#;*A1ml&S)r)dL-#1QOu8%{@S<x=Ab(lBZh_T=9-l5-M`1o74L5yWsH^R-q=N+5{b0Q!*=laDABoQaw1(eO7zy;UbmN(7ax>3ue6H9C;ccAml6t$d`C%<ymyT4<4<Js3Z*^LFuurR4l*d2xNiOIk|tq{I7}Kg2k!rmuiwLt>>I_s<`yLpS&2*@_J4#T8-HW(RVMEK$=Kf*zEk46isXIb5lQ<7o8Q}evAw$`9f^`Mi8wUHzf~g7ThbKgk{6lC%5!)W=~#UC%*{Q2uVZBLkvM6U_uf-pj54|yX)?Zk{LP*ciIM2gy0PZnU~^9XPo88V{l7^fkrLl?NhQ7*f%3iA?xH*M{Y2(QjG1n3@+KQ`jO`@Sug%PbNMy2DJun}zpJ+;|Ew#l_N3i;K7t#kz)S{iyhsM`n)Kqnv7gOEE2DP|NuBp;hsl#b{Zj?@KKVv@;7>)hnX<s*FZaIU~PI4JK^mS(L#8@yOqVBL@kiRV0blCOZo`}aFE+`tz4$YK0r&;lu)}&Y(fk8Q&n5g(7h-d>fttN)Wx-m`In2Z1dfOMN{Xi$|l&)H$orWn$^+I&KVb@4f&f_`Oznqj?7jYUPAn%5#rl4UW|ZpCT^<|0WtNlXF|)eC8N8?#QB3$s$twH5Q=V{b9jq;n2T1INs;hlL`zX*Q1qFw%y=6C;qp9u!EpEcJLMPsVCr)b&Z%d|?tgF^DW1S2I%zAhgF61I^hnZN7MW`>sXb{r+4(kB+sqG@m;#R5xE4kLno;)$E9@VPfbecfvGr)Ej%)fL>rWn~g?O;j-Dd$CbbFafQ~p0(<jg47f<~oN+_;-5`Io-30bSf%eT~V>}pl&ZW&R19cN6nF0yxDDZ<Miv)FH#7HokteU2K_l&qH)|aCCNJT{jwH$k&rmA3hHB1OoYy<`OXpgD^5=q*9j6}ye9i~76cVb61(v6#BwcEK)r_+fplMHp#{7}lX6zgt{Rm_c=oz-Yn#iAr*6&URE7-yHK3dp(0tZ?s*f3Z}2kWK5G^{YV9K8>j;pD{3A5_`cUo_BocJ!$iXOtq3Fb0}RDsGlg+>FuTi>1qX08kJ5Qi_%qfJO`vFYBA+$=9OxyN<Fg2nxQkDCRkA!4x|*-tC@4pQZ~ClX(|LzQw6={%(!yz8Jb*bgJK$8I;+LeVoh`B>%U)71BH=G8)~(ov2fe*l=^448n0DV5wd)$y49Yth#*US>AQsmMAf5GWfs%&OigF=U_+tR)r|=lnv^~>h{lApV_MICMA{!1RW)^NHmt!zL<9;84ipv~Sab7p*54NJLB{-ySwc561{4Eqv^~WUD5nF>TC+DZ4dNj%eSge4b`;}-pjKy}sHV}iv(9jyM!5g}ltO$*NKDO<$@pQ%-n>ylrxxm4SM-rtN)0kmI$<J`TEZ5ed)?e?ae>tT-Ax$)hqGX|`O(i#e|nD@BonDi7WnpzqUgEla->iMMNy{%Wj^M|1QIyYjHYD4Rw|YF8tRTx9oeK9<o49DW=Xvo8j&*1m^dW+$|0`;jRa^;^FtkbXt;dl%vjTd#$sS#d?XDxV5JT$U?m1Lz<~oGFjo?hW+Z|%BkY4l)c}BuiN?(MFn>S3a2_Yd_)#@p)SoxsmZb+Xg6$m^PS*KC1u~$`{Xrn&<r3Y3d@gKnuh<A+(ACvy#j4<jy%V@!<hMhoP`#h@<q=sUDhLlM4?h^&YxL!4to9`&zCtqLs11Y1r0iz?`f)K*6p^yW>V>_KJCo^nV^dO&1~jp@LQ}16s)B=qMHz7`=5Pjkwvy<OSQ8T4vA(KR#cSP78v{sqtWy!yuMMQbLn1<=LjqS35)#|apuRYqm0qpN8KzUboMFQc&_F5o7-W}`LnJTeEZZ#!sd-~yxH>eV_BJ#&G=9m}T8h?Ijk(2Vu7C?XzhtWcGWd+6ks~{EQXA;oi%%8gb>GQ}+O|`hU3Ev28y@0muz6-Lv}3oUz!^i-1&Yo!c78rSFL9s4;XHHAK{)?YBRdDj#2zK`zLW<M3Fd^LszI4auu8ESpA@;18jYr-&1HxFHiobpx_5m2nE5qluD((BKV})<bI?8a;Jb6~McA(+v*Z?)(wG<|CI~V6HmfpAGR}lZam>o2y}oaK^mwAiZI>J&f^*!K+2f<y&foZ<zubTBqDt-I0}%*9@BsA*D8izZ*hnE=uzA3NHlVq_8UYAM5&$Mxpb3&RMLJYc3mMD&;Oui5Q4LXAeORc8nUt<dT1nl<Qq6`=gvVAxG(RjlMU&{G<p2hDA08weMAJiMxjkKLk>G=MMF?V+sk7neY$jxBi)C4K-F0m1^&ZAfj8#p>fmKAryj-G*^D%J+47GGPl<jDRiK#K!=fa#9E7J_iGuzbC?N+UfZZFRXBvkEtYK~lSaC&`w2j9!~f489b<`yuv4GSFh=da&u{>?q)$NkLz<U4-tvY(UB|NQc!dvp)_d*Aw{OK$wOC5P>LgF@sN9gOkgYj)i4zWic;gsopbw|4LR?y;ZCmhEHojt;_q@Ja5+&9UruQgXM)%}EmUXHJqXvU9K7`+dvq_YOV@;X8*Cw&xc6!6=)<7bQQ(k=Z$J$c*80C*5;U#&7M(*3uhtlrplfOA}f;`0#n93I8bly^PJA^YQ3DE`&~Ud;ch<!{@+3`R@|8Z!aI@<+45K7&P}dI_NPj!)9h)`OfUEu{JXt@jE>7-@R_pf#WAH7TlXPr!>^#Ng{znn5+j68Z;beIDjxHgvnws?bHjlfk@|u4hZp3K+eIj86S-Xj7C7i{SUYh9R(6t2QxKLfN_fk6Yde$i%KV^izX)2#f|ZOgh))3de+0{0#+UjuQBVWLhG5(^5|tz5ldHNQ1p6fM3-YZs>^g)6Pgj}1c5<7Xt3`3v94=4c@i&l&#?9Fdt;9OT7R6g=NBSfQOq;;4%B)ni-}zGl<b4ma1i4<IU`IK!X&ObM4F6L1JItF0Z^^(y?;M<$CYmre6{`!nHX1T5&$thwk4oq@Jx|>{5ZbX8;KknbTR%ncaY8}uqAThvEuI1RfVDMKk_E7xpyCtx>r@&6bIKXx<it3^Uwyd7-BJm=_A8Wi_@*i8ZYVT;%!sCt8FoBaWmUg?fbfVS4mKt<xgKFoy<eBY68#Vco^35WK5l^W6h4pV+*kT5E;}d=l|VnqBA+%rhQO@pv`72o6V*{V4h)Ba2Hk3$RH3>M!3Lvc(%B+7;*t!Xeu6_KVHBd9&C_NYeldKL*tle8#m{4b2uCgDy5L96j*sSk^q9B0Mk$a93T@(q~T~R63MbOPt-jGqR5kqjs<D4N-!$Mu?!1Ah5=^~FaQE0Ffx+{077Dm0p~Q<0(5J=5n+S5+P;XcLaBa@aa8oAXL*$Y4t$FC4)^Ou0~sY;TSwXT%5i$FIvfYQ``zmjR$9KQGP=`5b{ndAn(c@cx$~lGolG$B;i^0*%Lw^QOZ+ceWl^wup&f%jWfDR-cQ6InW+&;qV+v&_dU|d1T-+qL^Q&@gcjj@YmvP0zFl|x2p2U9b*07$0Rkr<>j>5RdY0DF&lrV%ASeMa^LHG{(TJeY-fQwH>#u}Oe|9_Uk4AU5<?<jQDkKt}teb6@2lY|c!kNR(las>FE=PD}m`LdxJ@S8nek;KA?D$1<8t)$5Cp?+nAmSdC!BIy{pH_QI$M9hR^C;-YCyYuEP6Ryq<oR*)8r_aS+M~Hd(By#7h`PbLoCiB_b4)>%^&4$fMikr6jll==b&DhSUw|8Ru0UbpyM!%ZDHQlp-JYt)<8{p9oYikQ?EmH--G*gl6kGKRDQY}Ljo-)AxwW^r;&0OY1uf@kdC5j*Ghtg4d!59*g2O9ABfliULr>@A@0Y#;H#~yWLqAKI=GPqmtC6#y&+9ER0s0#W&>jM#nBZ*}*e45KrE3~ycRb^|+Q~6g^OH5tmNa`p9@noFQME+)MC}vc-6Unhn@H!LJHAExb8Pv3ogsr&op{v)>xl~BxUj%ion~(<oS|YM3*Cg*J{QTt?*3T0AGT&7de---;1yv!$Th+u()pteW3C0;}iXgAVy-{CPzbNt(8@6Y{;MQ6U*h9)=L}n(*uK}j65xpg_DPRS%JtXJ}wxe>H5Jprn839EMVYh^m0FR~-^v7j05)qjJ$E(V<`DBqS>%fy7_$CRC-I{i*%%S5EPlxynLQqy+(A0-Z{#1cUZAMLBWUXfstzsYu>||3mIAxBA=WsZCPOm84?v}^HbZ$F-5;Bh=rkkC2j(NMeq~M^;305kYhKlUo&=hutiVK2)w1PkrRm@y6*co<Quv}~X3?RT+Kb7!8cu}e}Sl2SI`qnEuAIPLBtyv1vH;Am=OrF%_i-LngOFTowO2W0g5Gx^Ka0*yEAQ+{O6XYQ?H=(3pQ^O4rm<Ex$h2yc5(Y!JdVf-iqBsiQV1b~VaGGg9ln5^}H7J(6j(Jca@e$63AU#bGT06TRo2r$7^z(tHmyom_vQ{|Zn-Y6I}xt}1-Qi3b_h3-?Xyk!W<Tqz+$7hC8&rfrj}s$(|=kt9Ce%2pn38e<^ueydz<#e-|>R(}TgBEic!1$AIQ5$lG4*^-x5I3sfb-kF(Fhp}u-e009%`4W2eYb51lqu$o}X}YNu6HbS`D>6z7jfkGl)GyYcxcz3I<n3fmmq)EXiys2qw`uH)1UT1IL|(-_bDGNXNw%{u<V7Gq(~OPR)2O+Zkk9tEVY7Hwgxh+#fp@2-s5LJVE+|DCsf%_Xe4o?!=R~N|U9}!rABdix()~j!d>9gkY8lH<ptBywJ%R*iORCLVn^<bP&_cRu_GOhO>j!z>fzhG_&dx7v7jLAC-yK6ViKc?EuCpWamRl3Nm3)}M9$I+~MmBw1jNgM<dDKu&tSIp9@{_JRWU`<K!mcPY=^_Cdl>R&lBgw2V4I2wAN?p^Rt)4&9+SWn5vv8{hzt<SM7Hp;{GEJyiLyq92_%vda0W_T|m0HG(V$AoyyVoeH$@Wta^p`&;XiyLLzYDSC%f5nagH}Stv<vekG+=1;e`rHupoyFT3G{`wGbp2uTZL?HL4b91q88-aIvDswFCso@i_0NW4_zUZdeOg5RvP<g!wCd^!s}GzWAtKgr}M=zP5&t)<plgsU{+Drfs4295qR(59XZjNOsA)0VKm}~yDMZoSf4DXzrzOa$jS|h3#dpGR{X+}dU7Bv5Q0e!l@Vnb<rUqC;A2GfR4+a>jF}vP<GhfWo9dT5s8pttqb4QC2pvl~U#iB+b4R><e@?(;QdzDaXgd8Jp7+uudrRgVqjep)L1ZX8ey!$qdWVUYVXaSKX_f6Cv|0j7nhJ34c~Q(}sHS5<_U}g=f*dpjH2j#Eik0mcU1wk0ua~ty{{71!7K_#X73+SSy$vOPmh%q(MV1{Ad(7*tGliWi>|pMvE8cmy>%`MJ-!)L98vTVU{WoneA5580ooM8<OpQJkNFgn0opzTrhSx@H^gz4WgntXYpVjDQglQwF$H5y@0e8`&c3QPPcn3`jmUL{D?A<;3td7Q#JRe@YJL>+6|Ei5FF*t+?tM0-9%5cz903L>T3KIq2g{q<ac&}3j6Z?_pNcYAOUBM?g8i8Eem7`P6fE{AMS8`DOZ_)K2UDzNY!uU@jz^VnDLy=soElFV1XlBQr3^rr*;D5W+^il|E#6{{HWlWWU2UJ|tdZJ_@Ch3>W_@*1JcOp$o#d0G0-Z#-*mW0urB|OzGNVW&RLuGyr|A0((Q!yI(-%YfQ(wsTNSz&IfICAAA(MuDoV)~K&0yvs+wL7q3oi}-GH>R^|1JrF<o{&*S-o`d#Xya#E=_c}=p4+5bP1bY89K*%>sVe|n{>Zmwn^Bl(D-;HpBF_CtSt#T^(F%$f`$-|P!?$SFh@ADbDeG5Uc;=xL?Fxx0GVQdJ?ow~&gK~+U70`-*n07~-PyCS<89T<z5up~PHttgzX<xZvVTW$~Q~?LxbnbWPw?#szq9xZo5(hL4REOdX*WVNadCLXxSV-H+X}k};01_r1HXSCv04m}PYt)&Lcz_WKDusYE-0cbj()wjcO+^VHY^o43GqbgDkdUQNK+_aYS|Lhx<P_**Qmnom7pVn<(TWX@S9?cjbn~1_9Xs(%qp*G=b6!R0gq37fC?V>hBODSr#alAugqY_fwTNjpn&R|MK;z?L3zDZazLYuv99}ir?$>Z7^4#)ZQDdgey#3!OytNTWX$3yL;s{wj{yp6ExH$haj;9ZCE3f;Emm82YfKF76vtzq8k^vw9Vz49^{m~=nR*Us}VS&^)@+1O@wx<~F!b~28>a;=)CffBi`dp#r#|S4>*}8YmDB+x$%D4;Bp6@nGn{LXIl~LY&C-y6e%jo3nSOq67=bdCAtr=IsXf)Fa;D!ki79X}CJ1KfeL*ZuDlT*~=c0%V_>6K?F=uj1md;Zor(I-?V>%*L(w0nazkY;tJ;`!-I7Z>Rb?7^w2n-^kQEZ56R<xvX5^K4z-Ex<1%c_gycOhTy>*m^avpBN&YQ<K>&3_lo`pWXwSP30~wu!ZRbHs;E0DlyD}R3{Rg49`OK4=`yVq%2v<Nz2Yvv62)z6&H&q=158ud|!-=)1n$iB5Aoe$NDV#5D_{_3ITYodH(=)E*pDlQC#Y3vVqt+cIZHCNPfPx_M_N6lNQ0f8Hx&UyG9kkjU?$WFu-uBuV}pSj^!_*8QZvOUoY12=x}LOL9=?U9mL{G4<u{lfR3VvuH@`qEIf_dG^SQ+5;=f(k-kbOm0g}nuN@0bmZnPt=@5?OVeuoRmZ!SdJ(U49kI^@HptXkRnaTmo1?*<zOJ3QY&xtJ33&InVJfel&n%fIf*8-ev=U)flPTJSveWp^qZsLzZH#?xFOIM$l?Zege5Pwh4*csA8gE0bT0zG$9lDJFNDFo>$ve;giC!CJh#)ZavON4BJ*e7r9RK93L?W&V8SWFtK7>MN8?>OyrcLUnj$c>kj>+bZ8=kvYt<`30AEeul*{9hPqPP3tg>n;sHv4twH;D{8~3W*dX(6(b)re|NusY=B|CcESM73}w`O&O50Cp(l~+VYd}EAP)^&^}lacY|Mk=R@kHdtc<>;Ais6_69%4zk?qi^593e=YMPe<mEtvnbwxp-pbEHkuFyslNkDW6Poz(SJoaDy_DC|07f`B^8p#J@t!nERq#sAlmmsX575h+6mnbPva9E_c&0jLp2iC7N9!oK9SO(INndAqAW@N$HVg_e&k)&Z0$0AnwE00@QYSgb`{4Svm+|ZBxA_@xH%vS=kyE0DI*)jrrd5*PBAIG`&<h3DpsMg%Z7P5BDYk`zp*p+I9?>t{13<7$V`tZHj$1KOB{ToOkW$$eKv_R=lj_z*>H`8PfHarjfH}rO$r~yZD0+`FD<bH3ob^NkSnfb(?iyG5MDdqX0{d1)-{lTek|DF>8`f?v9nu2C79MFrF4Xv=QTlnSmOw)qG*y0qaQF%N@*Q^cmzdr>0N^Vkfnuovew;lDpd$$CWs**6coZi__;U9C?3kx)&L_dZ$c0lvV6=@VXHqw&syMc<!qCh;TELlLlRkY9)gA=Ip*<ncisaD;uf3V7`UWM2Ds0uFVJe63QEQnR1mX2`gPlXcRnQ7kbaX?$hWtk#=c(Xg6M#SeEom$GA&J%h`@?!mtF%ZS_1f-yjD+iXV58ZL5Bm*7Zxa9Hjn{DS2l*;8=p^hHB!E=V8$!<mZiI0&+9K`dr!+<R>DU$rcr5CGOFsYt4!%GRRvKeeK1wM;k&`Hvu_!M?^vwaEZWPEyBn6dJpXN@-3T02EQ>{i5apX%C4=^!w5vmlwr3EDK$HV~Zm^2Fy{Em05@;u~18t4HPZYDbH_GzOfGr|o>V_Bq;ygM-Su#$-FzJNFYp&P;cVk*v|3PAWEaPwX^8as0L(jRmQTa{P9T;PlmEIJqldbc5)1M~zP+#2TVs8W)QSsDCxGLF=qW!BWIzy8Av#i!iW0ID|9(%`D}`zKBj)|YS$8qmJA404cA(WF%_J_Caixumzrr@fdW?l}{IuaMH2UQG)n+c0LDi(B0Q*|O|K@S#JUez5eh7u6?1boHYk@4vOmV!l3T*M#$<pxn<KqUfn(W!=Sc%shgz$CM0VDYkcrljfMPkA;WOi(&-k4)DoW%FW2>d?8$@Mr9j>g*T-lD-Fgy1#6sL_2IQ}TOm1tRT2)Z_GMqH6GOoePzD3M4?ej=9bqRzkx0N~(7o*koN%^cibRHGCKxsQtH%ZgP9<sY0MYP+D?ww;`dL;uSK1l>SEPsY`$n)>3gkBzb-hebHN9SOd-H6*_&Ul6#mVb>qh;m_kjaF{K{Me&fbvHMrLL!$GNfApcu2>7V`BMXDleD^%PtK^IIZ(NYtWIr%fmA(@0zMKxzhT3mlDX<uE8#NhUfEOKA+Yo+swMFfMhk{<M4pv*i?fKFLei`_{la0XPW}H8WUW#%)lTExM4#}7QBZR_fzdOB&c`{v;Xj%79LfGqOe-D?Dv7T0t5}JB|o3tH&vh;ObXo<i3Q)f#-nG0g^B|FP4|0GOHI|tx~wz%mCaFB1R2_weaK+(;Z{vFSG$IH(WA3&8N-@I%iJc?iq=+cW*QV@h)Xo)hn(PTk)qmMsF`$|d9CC=kY+c;Fn?@CsaT{w+OnDbJG-fLOOg(nW6Nz!6VXilEdnTEBeK;mwrRzn+As0qi>9#?c86D0yDiEt?QP3aBYPY}_|({KQR}YNM0Ph;Y^kX1{x}a<<G0aMYc2Habat7;kbFtW{7onbd=(EFj9c41!`vVlgxkI5KqSR#LJ)LfYG8{o>&}8JUpg`bfvt;+aoOtrCgYUo&6YvIWL!?fk32Bm<TiAn2z#;gn9%!G$!@g6M+E)ytyJmA-#)ocQqgY18Hsg9S<7+B<>$!Cdup3QqYfGh-8mA#XFvrXS(ghM#@^`82?;%)ef`#J&?r1!%<=OlvmuY^itSkbgbNbUL@4!$Pxg|wO^57dW(~^{(&vp<1mia-B~$9Z5;O^?SrRvxLmkH%eZV%r4JkC^H?q|xq#!O$kH(NN6fuPQ3O!(pG5@9dj++sXeE1uWLdrBYa?jvGYkM2&y`Ef#Z<#}3gnxDZ$-p^mt4<{Y+FJTn6cY`uyrGq_@qJGw5KGoHxBAF$JY?O1i87gTB%0^(QI|Smb~CK3Urv~zls6a9|IvCXl%$;`azr3!Q57KvWeC`_vK(DXE-}L`VZcWI{zC6gJnUN?=!sR!i2i8<`R19Fls<{eTT9{#o$sVu{A<jAaW0R=ZMgmZ9?%;J*Wftt8AkXBoG)R%d^yeeMA%LwEo)?Do>~Nq@Dpcu0Yy|e?L({fYQ@z4Jw}>y#&!XxEi3r+N@z*P<-k8Bkx~zbP6}R<1_#{wuSRP{W9D@z5jMPa_-m0~Eo*rxs-mgjv-{ZOptTgPWRnN;t9kw21kBZDPdJPymItm_L7nXA{;Y{0^O->-AHa15X_}9q4Zd!BZ8WJfW|Osdza_TH<Jt$8?qYub8>P<y<mdI!ngrxcLvVVgQ4XIuIUuw^T(GIBr86e%bUVjk%0hEz;c!z;ZCxG>aF|+w*Q8P&_1{Z3v^e}*5-~N06~S!LF>2lxe1BMPpHjcC(YWW6^#mfx;Br97c8;nvGwIh%7zdr`y~;rXsDU$%3T~QBUZxnwL!%zPIgKJf(RA2auM$yR0p}LOmL2}|RW-jCbLHtmGo#Qi!-%*5C{3pnayW>>XLJJ*#l(%Y>FD-(s~m3T$1d~a^m(zJZW6|SgCy-PbV1cZ2L@JukVM|#wX(1<CONHL#pTns+EEB_@F(di`amqa$}#bIm<kaMV9zZWw1#SeRK#&gt#p431Q(E?_o0wH5&Z&FxQyNTbB_^%c_CFVO~ou~c*wnV&Ddt<JCg#8b7DkFFiAWEwCBg7SpAf4hZx+^qZ0&x6!CWnuxbQWI2MZbT)>$b>zz-eIW-fSh-%VI$dKv`glV|7RN6l-8w~=kmUutD$xLPf{At)iVePiKne%!yn1yr(C)`rE@kyD`JUF*hffV6?)pfKb^N18bCo^$)t{1L57=0puAr1NeNV2c_Q7|9Yv)%#uj~K6Nzb$sfVGLo2+z9ta!WS0cvCsrc>ugVhKP5DwHJ)@;fo`rqVLEo*T#pNnN5F9LwcuNVb4$cRETm&OTE;{)f>o}Yg>-mu8nG3|mn1)GWmTy(eW)>rg+W2?Qv}p4aj$r=D0R*m6O6h>=Gir!P+(V5%!SL%=JGo?%Yk}Q>{Qg<ugWn-DmV1c4v=_e31;%z2f87AA|v5YFB+w}duG2J<SoFYL6Nio0|n0DK!bF18~LoFejXCQG4|@E$(QL+a`H7ThsodJcBG4I%BBg($S-gsH0|FJQ38#~L3ku;|3^N=WQ;uv*}Y>J<HEk_+*4m_B9Rew8BA&08?&Lr*NJZeQ$iJC*3l6A(U6>ja!9kH)V8XuKv<n{0mfI?Nh>|HP|nGWIv}Rd*;<3GymjYeYfO*YDbj_s0MOwcz`&UlMO0N#U<|D>ZH;cornInHAN_uqx1fwl&W{Bu$j*49o3B(ru}~QhL{+o*a`HPIFaiL=O(zUhl#Z!w#8(B7Tn^-0I(FlIXY9^p^1~JHFI&!&LL1FWjoPg_-*Z^Pw#CT?P$ujKg2(7X`on^9wM0sAp9K5qk_Os=AdiY7Igf?E)R^59-7Qke(qJDeL|e@xiRn@o%Y)ys-2k0dT9}}HHH~Xw$y-f9V`K!GGX35T=1IINFl8q43JX-rLruocZ8j73E%)?AiFl+B-Q^)VHt3JYrm)fS>T={u=hN?XTpd+{jtCdiThEaQaP`{yIR=M0m}CeeBK$TiaxBp<nB}YGo}oFs?j~?o2&@3yXn|f?OpTKTA({&n0eF9<j+#n=^S&5!uUdC)l4|HU7JL&q6*jm}75nGFKpGDt2`+ikk&uRnuB9L68qs&IQjEP~Cu^+lSv-P2e=QUY*&%GItCZ!{BRmD~{Fz092vltHAnp^#B3T(Wf;zJ*EKbH@FG|mTwGv6Y7AwjaVS`TP%*V!abhX2rbhK1Zu<BRuvW>1$3-k$4+EQ&$Xorn)<H(efoWBKF9F4SH3}w^%{ftIW80z_G?aOH1()0s<;8I$bA`mTNfLUU3`1}j|44N29?uCO@?K-PtxiuUSt$yN<xGzHRO$;FpE^U|YsSnYP(C_dQtt|>d8fs0}u+S7k+gf)`!fsCjQa!nn4T^t(VoW4d@Ow7H@F=Bt(sQBJ0H>0utIU+VfGY<tLLs%PHU|{F(UPG-?{Z3&*3?LR0O@WaF8Y_<!yc(z4)Is7(C~sq-nVDp3F3>U<T$#!vtx==wWv6CSuMp$967%x^%rjVa5%}hEz`j*E2|iUp!KI7V_!exa4MBMzEhtmUcoZTD66U&v**MUVB==FI7hO<VGb^|8v(t20s*G(@1s$%TOxRJJ5aWlZez`Y#!Uj$^+iR&Q~_ynazJ`Zsub)9EpMVl%lp;9%(niXl#}SF#^{v=El0}O=ml>=rK8ia<uqv&*S@vn&~%0%t(1<qC$DvmmD7Ob`7?+zECVw2f>Kao-ESjnE1kTeyxK^t=)d<?s#WeHsFO1|u5R9E`3IzTk+THa!$2WV3i8HCElj@{^9yYNjRm16<jW-GklO)BJ6Z&u(GDJrPLzQ^%tLT)(RZK#DNli3W0nV0_&+ne)Hx2^JY}yKtfIJ9E!!{T<0mx6HQ29*jd#MDC}VbQVP1{%oXiz|y6~)sf!)i{16WcSY-)*|W(Q-&%E;(x-l{!mqhwT{->D>2QmTSnvGR-urJ5LX&Go!As8jhJ07(GPMCq#_ftuX$O~p$Q+j1eVm#3%Zk~7!f53P5@`=FLwriOpyOjR1J+T{}R(0X;ONPTUdYDJ!~#YHRFtB5YR!``}>(nG0+YJK=UfK&FJ@Z;0_2@G}IiJDi?%>RhB%@9_;-6F*~pfx;&KV5ZX$EyjS+^js?Y9|ZelR?*Ylz-!;DN$FWnP>?#ZcPrB7->yf=+gjo9hV_LVr<+HAC0^2@td@d0Dp**pm2@Q!A)+ej+YY5^-o?E9!WAebTM$!0V1n=qm2lo_potCiFaS5G}s~WL=CqzoJ*hsLV4o~KGrzb`=p}wXrBk$D(V+A$nLyYtZiT5hLnNv!)`8)5m`wd1@RTj#jjm-LFcrmNY0(HLEW41L?}kNa5HTZcITXO*nv-{6>k-MM}A%pryvU;DzSxx+p@2M7T6R-vuu;diF0j&adZa&%@6M>R(4wZJx;;RM`BPVb1}wGs$8^aSQGEr-Dhx&mh~ygcWmD7I^xt|QYfc(7ml+ogM^nOr0n&ZQ~;A)-9T^`&~!BDwIlRJh-zqa!3-SzYu<{dSj+f9%+Y0+3vfxl`>mXgk`O9T&X-R4$}$d`=ZBkiltMh&@_YYVG(?~=dSQcKKY29)(_|8_@{G(&QC3`$>9>^p(}K$KAk~C}_(+Rzq;D@P>aMGiiqmcl(ab<!<<SD`lOTlrQRoI<N<9%{ek)@#5+Vx2?OU76kqHwQ3dp*efs`}cU!-G1#6ldLgbQE<f;0M~sej`O2TOG}L&c_|n<n`Mx<(|Ff|(dDjT9snRg5Z%&^|B$8&{k78O3PhCxCZ5eoC`X5_$S83a?d`Z6f%?%CZp#aSvW}_re<>Mv<+f-VojdI_itC$qq9_P%Ws)>cEhUl284<Pi>2s5e1LCkK|qGt{jE&SV+pX;X+(8gU%)hiT}x^^w2@+DDh+2i+?8b9Bz2s%bKFLBO*kin#&PvA>YKxa7^m#VkDxVp(gx}Mkp3cdXQ-z3ZX*aQ733;EeggG5LPGFTL3qUJTQ(BJIbz<O>qu)l8FR4d2r7QkPc#j4nYJl+`|b=vf`)c$r_}ebx3V<SF~e~?&9DGPT`hL^lU&tp@b6Pn`(}HWla=-CkJ!`Jh4|`qsYXHXDnNQG)w3^ap4T<hEI(Ce8ilXe#jgCbkuv@S|h!kg&!-~nAm7L3#WI76jOy^DP7I>rX(D^nKfyPh0<mT?D<Eo$z24)W9C8IW`pR3dIGQzdMYAx60MjCLlsN=Z^G^$_2wBhaf>5*Aa!Q~xIM9bkOqO2P_(1soMJOtb?`%3oo2Bt?{}rt$udvs6ykj3D6AD31i_eiFQV824fz)9SxOACBS!#)1anpy#UgVAI(cwXxORE4KR$Q#{2c2ULU5Bkpn}xW^1QTto27w2GWbMclm}TxtL7LNQ0Xh9EpI1{i374#tzZf>cIbSLgPgDfY6?l&BM#)~<SJpDMgQ_FnTE~q^($#HmA(Q;e+8ago!AAI6qv1tpFFHNIK(ey!^M~164)+Nu+0L}1vq7kZWNqJTm>;@)NH29yJCtGkbS8}^A2Ifpa)`KVNz)3+HF(EXU6@9*1;m6FkgLQQdm>UArHxfqdw=Z<fO&XxdZ4ZkD(jU%8%l7z2%E-Ad(yQ<S*j#-k9Rd#^)-$Cskp2SfN^PKcm?N-ufVL1Ax_?Vy7!aR-N2vZB>89b^z7yHAJF=aYcEyM8GXx1d*B>>+?o%jzVa7yZ;=V+S+j#sdd_40qDkvG?MR0G&Leo9|H9eJF*TSy(3Xl`a$LWhWqpGy2x+6Bp>9R2Y{fu$UD$zpd7KwMHujX(f$kb4z#8|wQb<P)LqCVce+z{CXqA4#BPOI=`pyzQ=x5$Nu{<?#_D<1uB-_Z<Cm5jEC;jwF$tBdAH`G)L@9N7!4_=UhC$_*f&^=l?$@WZmZkW02fSruu>^I=HFjO}b#4fohcAt)v3kdh=%oC0yiebk{99oei%*$D2gdG@n4qDPB<%aWkMpx0uvr2M1{}vV8M_(?vlyn)5+Q<(lRkq4qi6uXNQ*9tBnt}z)Q4~|HQ0u%dK)?;a&HYG$U*}F*~paSyNoWwR8U;NKj{l0hr6>AA+`xZTz-NO4h7<1KRzz{sU0_{^1b13SlC6?KpjjznML1=G5pTU>MIblI86e^m+H$z=bwueg(LeLL*~=5IHJ&19O7pyD@9C1Yqm3s+dNnP20Tg<R?reV1(jFbev(RVj5>Pf^a7)R_W6ENmoKNq58`=?uKMCU{ISu7VOkY`G~)8{aAc(80DQ>)Y0A#9{7iR3P>1Oa^SSrgJK*kkB{{%KyPQc+IriQGo4nfT5PE;}k+dlA*kc)}ivuYmCsi~Kx@fQjMl<{1mq(<UykY1Iy)i|?f4BMP&5@P|&JJ3)!%QHK3JR(}8}9@e?K^}P;95J9U|u(mJ5QzQ@z3X%6rsRsLGbO}t~WTm^78DBG8YUR6!HY3E$c+%P6Wr958_LQQgrU<Kc{Z8Z%##mFdQ^nADXfO&z6XpwWNyd7|4kpGjbvKRdj6o=N(_-+E?!E6lq*3MngS@<)Zk2W*;A%8S*48$uCJ5HFDdoBCY<2csq4@ywEdIrc-Ekh|gk4d<=j)iI!wt)7-UaL<rNM2LeQ(r*TmGK$IL;O-xp5^~$-lA<2rUyl2!ODmaU9rayeNqj^t@4`de9Cbytnx%<rkh)d1FJ*Fh+vgz=ar)Mf@cfy-H<>6>xo6G|;5j^E7U4@r!$$(nIzDHn&LughxzW+kx0$5`Hb#ez3RUX36y$&S0e@<Dp5Yx2tptY;&E&KroeFxXF5;+$zA|e=GICr52*&d9q&n0K^Bd0H(=?0v`brR14NJ!wNF|M;sgPfs4Y7pPynn9XT{M@brmM}!qMzw(pMFu!=vN?S(7Y_3fH=iC-iK|`~SPNZ;VW(~y6!{y3Vt*E?2EFB3lB%t5U9L2@Q`W+~o=rr;1oV#sm_lPBhi+zrBozXQshf`h%i#;qWFA9t*P|Q48+0nH+${xRemQ4f7CykLILv*O%{(z!tXEup7t=?kMsX@ytA?3)V><)5iHy<+Ut~au1hsC5f$=Z65cGq#MCVe~D~E5jwO58-6F&=bbBf@ZIwDCWc4R=WtRczC5f=b4W~gHWqK`E|nXAgc0TliH>Roe(VO6dYpr>2E#^u15@I-vd{wEms8$$klS$$uS<%88leL};jfc!2|?bop-Bb{dKjOUvMVEC^lrlDuSnnK~u`=yb46Cp0rk0w**j@--VG`gaaPN?@+1*=d+mhcRYXAgJuE`y%tpb$a%k6mD{bCtGIqREx=`V<*GWs<%$ROWi*;UP@qiBRV4?x@fs1JPr5BitmGDd_aNEAz0d+F0lyJ4X)D&T9g#0NJd{3&~D2Teh8Jdet$QIk{975xY-tHxC-rL8>YweV<?&0NVLw!--y98cdvDHNPUV8*|WK280qQOv00sRem{Q);Zvf1209GqxU_3!o>D5bMQ&cv6{Nhvm3f1G4n>uMtM|u*R_z1p$maUtsS(Bkh-AG1IwfD`0x>r4-NafT1D`u0J@ts1mzhVnrP0?Y`%z#x%{Ciuf}LxzJdbcqJ)j7q%Spx6sP_)<=c1AuRtVINrOI-1Wu{D!zi7<XRw&}&(ii@0a*ENwz(t)3o4Pl73Lpnq<1pTK!x{9wK>;J%%B!)2o-EW2`xfF<&|tKGD=!@bdwtYG6K5;wgeqdKZsxObH%a!mfA!~usVd7nhZ@>`m88eWUo-sbd*vaOC%IJzum;e%bL@QXHg0iZr*Qa??)W6u1!g(Y;tyKdZ5!=^I>Eq%Z4D9v5SISk0|bBQ+S`KM1{zPdpb02S!b$G13(B-JtuW!;$RxQy)JDSwy|!?4!FVZVoi{tidN#(5YVTca;IEDCnyXN9)tV>g2R3pPn2c69Ku}+Ue4L~7gn!$7)P;$M*|yVrDqDf&_NcZn-VJn^i5_Ptq9M1W2_S)Etf|o`@AUj;iCLB+a4`e3u~nC!>1>TJUA>*WV_RI1}a8GQu8TQ$&ku+QlmR2t2lJuuy&$57yNtk&r|%I_tXSL;m`s)d0JladVrOiVLa%Z=B}*Tu^6H$Z4fLPl7}*awP7mfAVMcpo-5*+c3Zm2;0IJzVka}A#)5)(<WqmeY7UEyC}V;l5tihe@%#+Xzg3By$cj4|I3iP>YlmP<zu*99_|stm734`u?;Ow}kd3s4=wh2YrqNJkn_RytF?#yUVK4?53aa51P~DL@n?Pig?wd5z(CYokYd%*M9WcEvCSnJ~?`PGX7MfvC&NT!C*vi0;JIzOF7ksfXja9n{wr5=>d97Vdm@0M&q>#Xx>ac7(DW9o16l?}J4o_PjiO$5+&O@0V@nLH@P*?y`hsQ3e*KCCE{rEj4aprqZn;s2K1pR>m;*;c|WY;=1HDiZrPJMT?rCm|yW{ENL>-5qhHEzqTpp`<T9Gfa-+>!c!#}z+tY=oZ8fvoO5;4*MKUrVD>Sd~PI_`m;-0NhX{F7a_|AfeMy6+c9W6_#4eFRYevv`A#c##iOx4Yxd@3WExR!$B=NR0&Xk<xS5=DX4>V1E7CqVopQaQgjY=$?4j`QGR%;L)#`d8F0lUK(B*=Tuz3KQ0JZAI^^FVQw<UIS}%5=8qh)=_)y08jd<X19_xYmJJ`D;n^g?oGogT``WAOY>$lfg)&fPlbmV0U_gIPU%;P=Pk{I&CZ5g|E-xzfkusDBO1gXn@G8?;6ZfW99jAIT1UAgBH2PbY86hG#Lhh8ygZ@bO?bF|jI$RNl)5-Tuag5@i#2!PfLOcLmA#6kqUe&H_(X@(KvG;_y?9)i!?N79(wVkT;Z5-YpK82@N#b~Nquo8mH8T8Jay-><8*HGpfp$3<A%p>x}JTExmuO^sl>HQKdX7;9WX0YD06fmVz`fZ4d7$sP0J#A&Dq8~hOt?+?MjS<$nf;rs*~^3kTr8u85LMx6q&XEYJzL#9fKwh}WO^CZE3)S{(25np|b4wxRli=x)QF!7qsszxt{+?$?}4YMM44aicBU-0n+ax2yN@YR<P7!&KaWltZb?rg2M;!SQxEAN(as`<Z?ls&2i*3pi&tJ5roPE%mWQn~Hxc>{wNWOLpOkRzUh3gNzogHuh6D`7=;=e<DUs~lLc^3~7g*hT7HHPG4mcpr(yd%b~dPZAxuYujeeY`$z}Ava0<s`HP!h3;}sgsw~|M2WPM7#?jB{3s4#l31);NaUihHe+@px~*H_jMzL*P)ZrRJ>l!u&In@r1*9;+)#Lah^-480jnOv#WEE&11}7Qom!mhVh1pHeI;d@jX%nl)4X+>l9y>xY@8I%?#x5Aso0FshM?b5YK&0#7fE7mYeTjvUlMyq^1)0rdMFm*_?JWFf-(tKdJ-!VS@`bHl9=<ZrPr`g)BxdaZ`onrV4^!KrX*+{rX{!;uR^Ty{-I!Y^i+Pa%8D!<Ib2YfDpqX&kd?$0(ZGo>n3s)s^F0J>ttcFHyUciuy7%t<zmt%ukso>r8tGUJg(2<UxN;&L=mP`lle)E;)_#s8rlzAc{<ST`67=Y}plY+!)Ll7qrbW*KvU>Abe_H-Rdo@<R;G?j9Z6^{zhRWGdX^$bb)THyEtIFf<HfTg=2DC~)mpXGiUwdnoJ^y(H+vle&N96U>idfdmNPtnkvOwmM=vMJLbFY4hSwQY`meU+nUfypV+kOvRjL4(=ee><w9t>16W_&!k{iv}*btLr6VScqDdOTyJnU32zWaCqBgieJjNFKz)imvc@W+U96Zi?E0^;!6?QeevI_p$$|;BiX&u=9Rp+V+e51`eqb|js<|95@5G;fl*NfD;j?x6W;&|sUCao+0&}-18^mT#X)wT6-OLB_Q-!Gkd<Zi@l^+_X##h3x23SRccWN~SjX6x;a38!BHpB(Ngp<U^6OY_M##SeLjKku<Mo|7z*@<Tqy}=s1XxApcjSMr>OSXPXDaRP)`o9o$Bp!CzC7~@E$Yx6ny-=<sIeIsW=|#;B6Qi_N%nF-c`KYY=N=So8u+zUhdui|5Z#n8cwsO~v>!@ZgM~qA#)W|}8P5jnF3_4paHNW16meo!u5JP_JnCdhZ&Hw%jIjX&De>(hl^m0UCKE4pQ`4#iyv6-l8#(Sqaq>3;>-Va5Oo90=A0|M3z;d3nn_0UTxq5@ki97H)uvf|y9hDdlCM+@<ADAg0beSEG0#H%jri%7u-xi;2Z9z9oz3M|XJRh?&=q@`hW@5I*k3RKBF(S%ZBFFC=U|9Q4$tnoHS3v{g`&DyuDsn<a$H>!T1ikl98O0@pU%~j$@6hw^>QhH-WxIzvgX*9OR6$?uK4sBE66grPOFDA1NUtwbOpTFo%sa#1eQw!|#|{1KlkhHjT@^<H))dm4;m@GB@@`r|8B@sC39HZ^Y|rUnrPdVBVS-?9bh2uw;!pV~mx{<bic(J6t)w_Kz@7oFYr{#pHU)2jTOEEX_~~%Oyh&T2bY}mJJ|7)|Kc?9_%Ws<J2v}8!GAmnmvWTCvu+op6lbLU)S$BojgD>l<S@qmD<F|$JzV=u9rcFY8<Sxd)O_DyLIO?Mw>zixWCSW)&C592dsY{K<{u&${yBCoG02v06sK!v?s2+Z%SejfXxV0T@n2nADD=Fl!2Qj4<$NcerPBxQE@_uS?zOV_WSXXOEvKz4NwK`oaQWjhe)plIz7OpwKn}vCnK|SaZM`Qp6Pq`np%gA2`D%q|*9&~{`0(f0CYDP{?vu5h90qAKZj{*nj!_`UofxXreG<G5K!oiYwmi|dH4#c7?b;U;EhP8jRiFVwX4P2jRFP#ow{y}8S2h=AVC&iSVwnFrY6@HWI7mlm+F>5Dj{}X9AV{8QiNdhjlPpux*Wna!Rg0>+G3Xi$x@xZ9L(46*O?w@!VQg$F8`=?uo@z4WyB-T>bOi4g**g9E=jIA4+X{dpyO=S?(dcKps%LkIq1F~j9TPW{tG<&3@|EOLA*~|*9)NT<p9IvFmpG`=i*Z<@F6k!$#Y-1(_k}8>z2Dg3Lmg>aE7%t}AqXkNdI(m;#!~uCl$i!b|^C54>ssQxU#r#54S?CgtWHYI+(Z3narM5`w0-8=4%cV5`O`wDl2o?8Lgb9KSAm~5TZbwwol_g^!Od~L-)AYGFmq;Vr_nGa5h8&Gbb#WZTN0KGVF22^AZc;&@uG$Q3DY$kp+N~zilY=aV2P8chksNBWY_^*T#%}q7eyXz!_Q0l`p<-vit2cU5e^crq75Y8nV*i|RM$_8AlVn%|iOkpW#U<4*70lAV(3tHKlni_-QUsbY_kqaHzO-s?dSqhc8R<&iB?>cNeiyaXHcu^*<*b0Z=K^tOEu)_o0T9hgLp&w(+AyoyB=behB#=Rco|39!;aj9o4OasP!L=x=oTz{smq+jb==B7nsWoZ9CvscfCh)(dBykR#AA-IM!tSY4^^-_pp3cO<VviSH7_USNmj-H9NH`6|W2nDwsl@ew{-+9p;~(Q0P9#GYmUCjpT04g+6ztb}(8Gd`wp6h3l}0~l0VmBVjVfKpGo_k$*s<I+20LkZ4MUD-wEbtAh>&6uN`|bZRS8^#N`M`R3PVDA8N!#gh0Hx@rRVRIF-++!SV>QfT@&~U^Ard4E0xum><51*0lTXLDDGwx)&O{%mpb$jC{wn}NRwvZVcM7mjNONenyYDF%UuG`nr6_CsVR`N(+AE$Y9Nwi`n!cYqKm%s-B8Cx&M-wcC5y}q8T{=Y2T{UFhQ3OdZU9Hdmr><I!U^uNDwW!R;9_z^7>;E(v96Do?2QdA|6Xl7QrTzMP&XLP(j*;wVVJd}JG`$dN0p|7^zt83LOz-G>ee@?AZnsofSMHQ*c3Yb-r%;#L>puO4!+hg)8wZj%4MffB%s*1E<zCH={bP1-wYf|>ML92fNb?(sNLA2Q3-8zbx~&^_r_r#%=WMDC`y?S9HAH5qTkAf#D(yCPDrr#J-#gXcy?8LFo<=g<hkD<73<|4wh!P3(Cb{Cl^ni=P9+b8j>RI!h=Mu7SJ7wq8Wpb_;ebw1qmK*4CHgwS$U;g5L_4WYM?E-DJ-?#}#G@%%_GFs30h5!4&K;P{6K3g^6jFU256(l4qwEV;2;1n+JcCGgWD^4cH8|00@yuwK8BqteG6DuMEn^HYyFb_;Mw71og9es^5?}kJF<=86F(@glt?*}+ATmEK**$c=txNa&fCOiLQgyjubJu$YZ@=QDw{apuAej5MI{0Z=V&YSI<+h0S>5YkiyShuI@cv%)ie0I{DqIBPJwJd`1u!NW)wuQsPO(z(^6NB-3uM4h(#pIZ)j~l60gh8>4foJn&Q5`b%90v`EMZ(IvkS;AktBT^23zEL4RVC+$N-LCD(#KXYAcBOR_Jx4@bC(RHfah_hKnxOH>(4cYiP}`rxu1-iQa%+Wx0fWhw=!<cA^I<%Q|ggd#u&FG*bKGl@~?OAG>RT)-TY|4UZ0?n$%14sxD|PbhXiH^illNA6wX>dM8mgqoqH$5XGXZamNfuiJ$&j`Q!{z1ftK>d>KXcJeK>kU1HGYnBj^PjU;7OA=2cfsZ1a^9vc{y?yp6+RE~0z5-&M<r;hlv{{=YmaN4*?gpk@aF(Qp{y$8%Dh8Kr3wCVfFdw4AZV`Y4NMw)r-F1e+fEyIZt$<|<<L~;M$P->bS6qm+AVDSf3(pE{Qk-;N_^&_+&-hFd@dDJ)KO{BLLyQEw#oT9&?f@>Lc5hdPGi2Cz*9`cT<>Jn|#Y&l(M%NcU><f~B-dAFESvo><_L%@CTYBO3Sp+VFtARy|gHk7(KUQh^TYuWUL3=|wr<jpC>Ugu*dk2YhRI3<=HSC+sHshs;9iYDu>f~Z+<kZ?`<!OJy_B1pP0fB*Myj!`T;CE`#Ci1##-DH@)=gRd3<C-^FCXVF0pTQI^BIYO8p!dP+gf4A7VztL`*1NBf81A(uXhK$s-oTW&ASGo(ut%IPoGm!+Iufd9F1p${XriOM+ebwgM@{ap~w{wOE85?M=zo45TAft*6M9WoEpB^I=17l{jz?;e<C{Qmd2C1w*swev502IPZXx`;BGI5Zd_ZlmG^XSw6giX8{2g1Cj&kJqf_-6h8p!KW+*`qQ@+2_KrCk%(++L#2Wyt)aRGS_H`(Vr}%%r&ow50&~h<FWHywI|l{-AH9h0Xj=P6IRB+C1T+>Ch_a=<gGx=X2MX8YlM?xW1(c<r#$r~w|x)y+CwqrDeV8qconF8ahGubbqt~tONTx_3UUW>i=Vp0B*j5h1NkeH_@b1?iWTM`!>7CWaa#NASR(8oFvWKqI3J=%>4lN?PBaQVkR%25$5?WS!Q((2f5X#U`UQz?vIWaLQNsqy=*l4z3V@mE3vI;1Lx^6jenyOs3PxYa&J)6MKfw`ecLYmI#D=dz!7)RtpU#~c|9`lMn-KM!Cx7}W{#%X{EkiPV86|E;1^L6*E*Ahhr)YW>w0_<k)a#}rD%){H>=_6(_@oK`k-znF=mEYl*<WMQPV?Rn8Gc*$HKEukCGPoqKaB?JGCaa`l5WS635nwhyT4&89ioLtv~M%b%P8-s<IM*;r*Yv}KH-T3{5tA9QC>Gw5{HomvmYay#QEe1sbQZ94+;NZQBSLIi;p;T(Ct^j?}I|1BwsNrC2H*4Ce)B5!(B3JUsb{NJxE+W;U@o%K8-i3EDO=`m2urz+1b@9qg^-20n2F&{oTwCBRjGhcgw#{FZ(lsSuzl@2Vb0LQ`@$6GFPgzA9-7I@vGUuTf>O2HW6L*)xo!t7}^0g<Fox6|3k2WlW`6}Kye$^B{49TTV>Yn*TQyKYSZ+$JZg+Ec8~8OUUrzk$}7q8e5I<8B`4|T-&=EaMg($p>v2+$6aTd6M;)Pis7|v~Fm&9qdq-(8n2pC&xLWqzsa3lO>xyG|>Od4Uka{DVDLXt-^80Kuj2F{(5a{>2Sq`Xt3<daIqpKgD4l74Fm2pJ3@q~HOIuhL6*`=w!dlywywuxJ#%8vGj7!X<<a%OqzB{RXV03#SxpqE9DtAFB#H*kPn1LG|1M=b)A<*H63ok19994RYq!mHK=^Cxho*{zr)soLw0@iEgwc{#2wYaOzcm@wkwYf~}VPpD3TfjY*NA@U`AC@U@(SOGc-fz)UVL6PRk@SX<kQb{~er6OeUdv%1G@V2KJ^cL%w{Arex0A4Bs`~*D3ENaM?s7nI%dCLU8$F;s^k1UD9wm$<sf(sQvaC2|VdCSSJb@Cni_)|dK=3o}}JFXKQTcpRA(6UhY0k$2QjBp)=so+mM#1wz%If&1MU5Bb!inNXaG1Rdp#<mVzg7qo$?&x0TPEBAXfbg!Dd=hD>3ZNK}(9+l+rRS^7xWgrI=WsU9LXVe{%;5kt=e1fzI8A3$T=)Bf8m_~B;kh!M2LKSrW2a<5c7XGo+l`NYS9ZCbM@$+R`r&Qrw#M?(r&kWrA%#R5h_6H}9g&86twljC@H8_sX`j>Ajjbp9IlK@Cc>-uWM9mrFMN1w}GQj%}bB;eOAy0f(d17|UeF(>?vYEVLv_qm)Jf=v5qXB@L$~;Eb@N)Ao!U;~z8y`s3ffwp`lvdQK+zVZD^$A0tLcsw8J+o=e>f?Nt+_FEtLZ+(G%pYjz;DjIiY8%1UvnPQ4Vm|6B^ECDNkX7q;1d(2|?1bEz_$O5jiwRT``F;sX#KMNwgec1&yzI-w2*n8FEh9<2k*5{afuDsz9s}SIS0A7kflK!F;4(Ty4y2AIz+Lds4RDlk4B2zMB<=Zt*k3rn`qrs7ct>$yc*8SWcwFJ&!B-W`l1lP{3wYU=<W6S9&}1@TgqdYQw>vW_Ov2m^BF1|#Tv?;+sx;UL)wZDt1M_sHvsXKrsLBZyA{x`FvUGiV1s&sRT&T4>`G19D!X9mT9a%uz7ruD4?ttoI$dxb2b<v1n##C!~8DJLLwqI7xVvMxZaWt-6b5>%L8A8lnH%~D!QeiO<DMqxe@o!RGLt*3cC3toyOF;uM+~v^C=6i)zmAzyEwtMwN=W*5~@-wHv#_#GrN$%R?6iIIzU6%O%fbD^}%&AcaP2HwHY8_Gs_L5dbJ9DvPvtIvjwYJ*+;fpdX^pd5Adk5yERv>CK;M6*pDl)!`TO;qmR&jy9h88WsUOeOO<)Lx+R^gcQQ}`Ru7ZADK95n)nhRG&oc4A!DljK$JWk8Y4Y<Y?@+wHsT2^4F#97#y_{Ty_s%jr`%w75+%J?z`RMpP{s71Cu)%3CfD9KBCuikm1{92zhnm9%*0ufXtQ(;pmITNb{(Y0^ItOk1MgW>+pKxRO-y%0SL%e-kx|%i6umI_OG_n!u+Kbz4Lc<K1KJV$lcrOwZh~^ni}Kk}TmfLz_*O>cppo(cTV@E6we|)VP_`4VtbG^(dOYT1HajMeNWJ4&rtnD{9=_<uUbh**#A)zn8HVgt@2ZJGokrcZsggxPD0fVPH$898_;&FDopFBps?YS|L-`u-&?;1Z&t-Ke;?2&7lxnDB!_fx>9&!VGpcjs9;@e<Mx_yVX%Po4+{zPy2JOX!XUwlkHwj+N3@`N-JlQ7D<E8txbQ-dvH}0U=Z1;KHkzSEJj5hb&#Nh?)6TC=v>$^Cwu&fNh>VYhf#hbdN4kfHv*B9}Q`4vDuIQ|6Cr2eeW?JrVUhF}ef69s_(a$6{NX2lh#>Lfv4)hWq5}YxyZHzAY=1qO*Nr<w5kSwH!BzI{ES9Tv^18@Fsu*F7W9PPQ7001eGVI8|!ATeBbE)-)Z<9_{qXycdF_R8W<nEpIHnKn|0DPq@hS`7XRGR-YGHc}m8!bY@59}A&s%;gXkG-e(nzP9O#CFy%<Zx+`xrq*LCuMnm%!!9ZKX}k^Yii7a`{WJIpz`hw(Av=In+~_%JkvzI9(n|N|ecjz5_O|n%SC$U(6Y%sSCT`7;ID8-G0<Y)`JYhpTd__@Cu4Z%qtQG%({IQzzMzCw}v8Sg^v@A$@=n){5Lt68-r|*KUd)Ztes^@0=>O2e^aTX&$x*JS3L)}MfaZtK8N~K^f8H?-L`MzOCDF8h8Mr^>qT0nCK&Rc8lXMqHD>*xA_O!b>t3W4e1Q}sXV8~i?kkN$ay1(@{omPqzszh6Mu<9&(k!xhAe2>A9ycR#Q(-{oK4k;fiM9G9>iN57j9+f2)z0z?mYsb3Oh)ARNx26%dV(LtzVORcO&1x|*euC|AnYR+k@!IpV^tYjkW{1xEQAtDO<*9}?lSQF$iS0-Iw0DkBt)&o+E@hzZuWG7RIlU~ocn&~Zn_&-fh>d9cDom=I?w7<<WwiYU!L=<Lhb*xTg^1qel|Kr3G(y+dta}e%fVk~&3XQHy^keUq5Iq7=-@U<G221poO6_a_zrm(W6iGTLr>nr*tyT{CsG@MA5oIJ$lF-e+M4H8~B79}CZb$dw(fhqsFW4v1EQ$M8dLr>LT9?mQ}79Af9E1<|Zuo`aNL38nrVU#SsnQDUAYk<E`exJE@Kj{b`2wgVt4Zb;m;13fjbgtS(JvEiL?+tLC*FzL`?%g#AI9MdES1L)~ydyw*@hhKsBJrQLLgDdu1|s5+&}_{83NerhB_79rsDcB+6%QyHkkFoRwf5<pwPgDG<dXQ;e#V^wGjVsy#C(6fPmd%V-sh!1P#&SkTq^V{LavdOs?lq3I3KuDg$P2cT*NM*6#oqfh^-=u^vKpU-gHtiL}H4ZrZkHNmmUE=_x#m7n>%T4va26yB0u}e`4F99&9M`ns0={TZ>e5>H80hYhLrMR_HGb*irab@<lXo-+XOV&#KP1rnl!Jn-vUs>hG&$#GzV$UI!SqOl8GF}cUBoa8g=QlRIvp2wG61kf=~Xjh}{V}f+1>5VF!8y{!(dhM4p~fK6gW}{J^P#Vq&PmeVwDF%8FaXexY<tC^M*<SbkMG)w%NMU86IxjY8)Gde;mr#16pM;$Gz{JlPv0dwq-0s^d71^8K|bG`nl;kG;aTgH==?ioQc^PkGZ%0n;xKZBOhL+#6Np*~w6I^4Va7$cL@XkgEY~7qS<5u0!OLVI*HkQy#tp$7{n-G~53zL8{wKWN@^3#ZX^K+kd5@s_p328fzPP4v;4KyVsnM`!#}c06&QUi|ey?*fIs|K>Q2?_y$2Mv6ksqxIkt*BEJzFg6ed_;CC1J4QUP|ELjtBhA$6GU`MZ8%7B{;sUa1H5_507#jQ+-7#eVYGNYXaP^pqA=b(3iXNKN_&SBB*fGyj0XQNa#zR5crN{EAntC&4&O6a3ov8bzD@i~#$^JKY2OkfTOkCs^*v8%x3-7O@diuOu3=`K=z6fRx}K!b!xqSR$`xi8#l0s!nXoMt)xZ{>Jk$c`s3cx^r$2_B*!uFu3+dRqc57X0}c!CNTbLtg-m^~V4VQqaHX#&!f|Av9wU7!d2vp$mb4W#-%B5hdgy{9()LBE=&3xR`R<r~OQM+a+h#ZGv_^?>gnMnxj^vnc7FkJ6Cc>$t|6}R8CS_sC=V%Iypsvak&80-;8;*Fn#z}5nH1Z($Gj<0F$eHxT}sp1!T?$RKxrUKBWU182;dOZgA3!1ua;nef>=xrWIMZcSvGwFT;IQcKdp>Y|6Aht<LiBr3n8=FH8q1Y{{B|UvTgsFgCTk)>IR$p#v!l=H{oTF(Xl!A~F}Df03wz@xQyu(`d8$Ln+<MdLx?Eqgja~ewAl!do(d5z+e^6OF80gj2D5*e<^l9uA>jZqh)R>E+p8!NNlPBZ=gW{58KEr`6KJ`L8Ah?jFXzFW*jrB_O=XTFmXD@zZY2wH0$l1jqytRWT-VVnEL3GD*}rE$CZO2bA4cT-&8*@VaOA{#Rvt(wP{XrMMb0OS~5h|Po9jXJ?^@}_Rvlr!Jd_r2U^cSd|nTq>pAqS*mOB8E-TT6`0#)ZsD^*<8R!J$#_vE3t*Ji3W9MUAYo(g5R=9rPI@sg<0J4WD*^<XqN#Y9Y$Q_oFmho#*ChK!IWo8x`;1Y;nQ$+mb<!i7Ti9u~@aG%R69NqsYqlNY|^VS7GSrvZ**~_q$&1J5^iRPb*b?+85+M4YKCNhsb#X)!|E0C|fmD?YfkAd;3p0->HJ#J;1LY++2E_$&MJyRK6prBL-fJJAaQ&>4w4=+$NBMV=h-e=10<5%s~?6dCUSG-C_?<osYk(~%F=AdQzZHU2*!dy%Q-kB7+mMU0;hODa+xdubh=CLO0o=6Ttt#{f!dx#Doaze82U^Kh5E5(nsP$FOpg`T}oB1+X98f;OibX$Lq6FmeuK`0_8Pmi2XhMiO0Qirn}iOZhfiKGWA&_y9&5wRhoYvE<Kfvev*q+v?yK=KAvS!;&~J<`j^0^%o2RNrW>YpRH+o*-^uLxd=e<bi#eBgLwLo%!8~vqw#Iy?ml$O;q$;h&9?c#}#!TAA@5YwYiXJ#JT+v)3hlbH}e>k3K!b&MxnD*<!`AU1HS*K%OH`y#U23vK7mzkfL5ZD8oI!@z@K^)D%32PyO{sA4>--fWi(%Pt9@XJnB_;qkZ~SV1}2zC;RX$we9_L0e}O;Vyq>VJFpD;6(_ZrE?$mN}Dj&oIe`KHcYD)_=`?benGb|i#t^>*Kd6l==`nBU@e!jSrm)`3!8GlM#c(#_U#-8s6YI~GS1t<W~ZtpK%F%y)jZovpefIIQNP@-EtKdd1DpM&R+(P$dpZGSVR<7EQ5B+~HsC~)T0qfnsT(C?qjlz<dr!7X_2=Ma{1zy}!i(g7|14Q$g~29g_z3q0803M83GOFl*dDlQ%fFqd~ceZh>&&IVK&t?SQ=V^^%BBlClHzo--9&9oYTbk>ASTPP(y@}gfs!7^Lbj373=BXNir3I`F>j$Sm*Stc=sG_6306PjgV_T*5PT*%c(qm!yhoZ{^0=(;3$Fg`&QI*EgYlWiQ=J%|s4F!MiPda4IXHcCNq<7ftRLQ6R_>83z;BWy;c->ujl{?MpZUsx1aDeb1Ffo;~nk9JEd;GPgXq|BTt=z`1EaiC4jW}w>itW7KyX{$MpG{fbh8Zlu{chot=6PLTK#2T;VbAw}5vJ7{r)VJrkQ;XnZ?8-hi&y`sp93Ewh_)K_obaU5Q#6=f|kJBn<SbE71p0sWegN|&}KYg>;l0$+<>O&0sb${VQZ9gq;wzw1WHnpvHRS~Im+0me!j_$AHriX(lcGpC+!|r;5>+|f1pOT1_TJgx*j4cu4s|yDQ>Genk+PLhpM=u*Cx1-mTL}TV%_-F<_qwB5`JrH=IQ^(B>DT61Q#g)tk5$whK!n}&G3}GJ{Mxi3IVnBEBh+xD>^d8eInSh8lYPzDMv}bAlwKQu6V~1mYTju7zYYxWQdy(kf&?xLm1khm_@LGTgkk?~|!jEDdDVkeow4o#<_k_4FYfj#0Z00OU9B`S5=XTa*JepDfVqEjY6At#$Qi)ZM-jpAyO9nGMC^iXpbSEpGf^K=mLMg~SjjQ}sT|so*rB{#GOGuHM9YeTsl7?^S7x2L4i5#O?zX}!RyWO=(;?eT5gG_hAF7LWs0-?qG4B2=ypr#x1hdaa9&I(F>#iE`qqXr9LZ%pE^l+C!vBqlREv;pH{mZqv&{|u0pqn`c=mDrF9LLAqw@PgTQb!g<ehPz#l`b3&3UndsRhkYU%#Nn-d#Qv(z!Qh*wMyeQs|D*-k@C;DU%JkmE-d_pvs$3DXSg|`1z(lDK>=>I9mMh%d<Y4n;PT}B55|M~cu)Lk$miS<?<%3V;jfzLciC&1ic5v2h+%scGzT%nRuf^xyO5wucULiYmo__-U22S$b)BK^>VN=S|D<7RRE2g<#-eH-@KIK@6R#e?ZF0)LV^eq9zw#L(MlwCR@Bcf7NSWdq(UDCvo1j@RhGI{IneP;aT$PHb7%~?y#kSNBrlvI0URE|LnMU!A78H&;^i#P$p77|2Vc)xXtBR8=hcVZ`N7q_Bht<Rz^Gwa`oU?*M&nRqD|D=fx~(neiY?EUQ|OR)FgBx@CLoWLB7qzqX=<a{#PALZBI?@(l66`8-f1lS~hr`xB3XanQ3VlR=<*L}!;;RU-u^T|2XJ3Bp?KCz-FxSO;|fC<m83b~Mffl&7uSk5s@M6$4QtZW#dY@yuQzC=mh%cCdYM-DVH8f#cosMCWhlgAEtLqJ(Od85CU)JvsOseZ7x@QrZ?-b0Z~96HpZ`T*cF{HAO$fcF&{ks9h9*HB&&u4=9@PPum=ahaM3fyP!DzH*vQJghdvYK89{j<IRV*89V_{qwi(izl1;ZR#$sc#O4lt{N7%B*7s8a9g;EQ};T>!qh5f0}0i98JBdY=}BF}z@pwxmol?r?Zpz(-7T6TX1Y>wsyR@enj!?hH-PVCa{hA3D+e(ONw?PIg_Uz(I53&w_gZZjp>3D4)3p;~2+JLkcuZk3tqrsh%2v?)ZLRSIS(Ak=;J~Tk=^9KyRm<g$M!B}E&am5_RU{B#l*^5&t0=PNe0nWQW`@o0BwVFe!V$PbI5JNhSTi>Y69-ZqlY)2jUm^qb81VTtxj&gsDT-_gkLZ$%X|yuq;XcSEN2L(%=gr}uGp-dc9CuZ~EgCSAXFKbNi(L3&`}7g$hZB=Bq6#^?tr6F{X<09;uj98m#axQttGO((Bt8oF&XoF_@9eepOg=)lcKZ)FQm}}iB(}N!t+B+^1Dhe&0v++~KvO9*lCVz=O`*8~hkDH1{Y*$k{UMC8&VzXL1s|NCduD-FUtqugP00RoPLD%<H#`g)b^pUvD8!VPgihk#z|pkoI$FJ~T?w)<gU|*OCwm6Jl$+B7Vp_mJ%RI+iM1{I-d=P^7@h&5<(bx)FApKF4_TsH!SkOxLSjF$XfT*{Q@XzQwhy59Fnl}mTVqm6+s<eEfD{$pZCRsjJnuBFTkT%qP)sos!ty^WE^oXPG_0+B&6`qV;c{qRgaPf+P6OiUfZ+$v}Cxcx=zIRurB1BXp2rtlr@B@5Dltpq@v#dxxH+Eyvo1z^tI~qd~c@I3IBA@XW=-YY$<tj?b!z#SqQjK+q1Ucg@QIbjS|IZ#c=ZBzX6YR@fTd>vbVpq#8d9e>4iN(O?y05`ddz!7Cf0m{x$!Wmmcq{dZ%)TWL6218jD~W{d9D+MAaf`)AOcER_MS#!81dz$H9D(L?m4aM{JbCAJ59Zjq%O?Ag)zBicQ>7j($*Y0V5yXJtIN1faQpr+(qTUrvc8sco{kn=31(E$lm)HP7QhX5OXc7=b7DaxQ8o<uNWeK9^?nH)k3@5^#beAx)Q`;p4>Y6o<HYcxRK2O#96nN#Yk>U8)<Gmp_{Sy|ia5SZ6wrJSLXcLBmg_$EFxu>{h;PwuggLbl#Xt$hsmCo-_?-gTpf#>|(#n(Q{SUnGxa-cQOBOc@Io*1$%ma{$*QtAn-48NQ+!=yGsUpHYgZy`d3zFljBJaHPbTyNWnL7=RHvI0+>A55k4v4g+i+ncSf)~)+$IiR~LF@g38(TK!1*R53%itJy=n4g;}h3aScBdNj2PF$W_JT63BQPCt9K&lM6$x&cHfQv8-9?pNFmR|OtR?%)GeI|SxaStt`7_wFHCP(xL2XUOndZqYvNfgp31<}lS=iK<D`8}*~k<saM@04uoLh4xC$sylV>$$O?24fRhGcCf4Lv_sDOo_4DT)_(FGeK>m^Q-?K6X1TuI-y8-`MZ^ypgO$>E{%iWla&xcMRG4fJF-^|bL&neoF-GQya`kSVSqIj$r1yV<)WZjToK+FW9mm|%-Bl#hAem?i$^)0$9?xYMp$wMP6iC=ijUuo(=>4o$0CO-86<%yQ`yZoKxCgvGXc(K>8r>zs4TZ5<klKH`fR!O?G`ZtPm~TO2r3hzkuLeeSlgtBe)L)qoTUu~;>Q`dVhpVQf-KXd6!toXeH$_u=QMN^jb!=pVO6GMQ1H!7XBjy0KQi>n2e;4u3J%JYvmr<GjDH1$P1q0jEtb`R7cVZLV|UF(X*ArhFY+pxGdF!m!$mufNu&plGE?C{gdTG)czL)uPK}N)T2V5or{i)G48ZnZl{nylmoAC>%@ArOlz<&e{*<977~?HviR%?&3?gM7gbG=gBk*Gul+1(A=fy41^(QDw3AaG8>qkcGMq@*yCji93(POg}LQ^d4)&QluDh8c;NJ7o|kd5&Y`A!W4A_`t2a$2#63=IDz0b`5G_o5X1?ISw<57hwUpc(XFG?C{)?<TN1?Ns@~>y4Jlp%Z4oE@4M%irV96VAZ=+*>f}aqbz**ajb)H)iNp20u-_<+rt6PN6L?j$D1p`_B@h^XVT)V+MPb$)McbJ)40^|eEKhN!G%nuq=lMDBjzEvWkGPwCNyjDd#dV9!Qdnu&H|XD5F%Y|<jKtg@h8t*Z1RnrRPL`$0mJYOPyZ}+ze}~<M&tPg6R5B)S*C8#u@#>Tznl)#!QQijN~~Pj3A3_9papg8Lyl)}YaEPtIjzH*Lfl{+lzu0({fzbsv?cF0NMDh2ywHm?_a&<)uO&MJ_x}#wIxf_wtdm}+K>iBxh*jO7+yL2C=L#^+GqNpMfwRaH^aaKy<8N0WKKdv;G4qMvqc_uW59G@sGN^ucdi4&$GOX4Zx7%Bn1(aEcp;`Hr*gODeOMRr+eeym!{2dugc`Y`=@P*pI&E(C}0B{OVGDcPl7`V%{+ZMP23=%Urc70<Tl>$V|x=7o%tbZf3-B=v{>=5v>Xt-mv#yk#LuwF|VL=vAVPab~|zs??42**-UyJka={9NG@<S#QtODU_2^7`Jt(!~e@k}0VfQi&gCZ|S<|EsryReq->e4tS<EJ`{_A3~r<hbeLCx0OKF~7y4gH<vi!{sWeCm&qn)tgf)V_WvqS03sQ9yxxc8()#4cVcYo@dV}$|Wm2YO~OYg%7q|?@pL&YXi?%8Wh5hPlTz8W#yZng1Lv0fJ1w@b*?&!e|~lUn!pD`0rUQQ_#B#e4F*$Cf4_bu+XQBv|92nS*cLKP{%Bk?dcp+4!^;9Z^IIfuFx$H_@R$$ua9MYRr*{75)z3{piM6T{{e}{fOZcFKAUDKsSZJ9YaHwnf4mjL=mc=q2LqwLG~9qZIYMeW#ctpA+`P)c?KHD=r&3w8`YhjrbT0P@A4lDY{~Vh??Mj+<7{YogLDt0Zh;F{VjPiMtyu^FJRtbE`#U4V@W_qRgp0iRU3J3{;DiT|+DE^>&0!)9BxVI$xT)OGK1TUS2ZVYoxEM&BQdzyKzGRsUu1&-Vb6qvtYbY4IJW3fwzeNF<2$wLAn}Jw{x>_s5BL!_3!{aWH-%8y#VVTMtg_lm%wS(kYQZ4HCZ<BQl#ddkEqnN4&s+PHf6l>76wC2i8fg>#IlP7R3pvMq+?r*Y6?ybeOyClRl!^-ne7me4cs?J^MEAuI_`?<ETUa4ZF0zdbWQrjO8bu;$}zt!!BkVb>fz*U3tBpz$Rq0}1A^tcGfe|x@yC!bsjWaGeOjRsyX00_h-RVmBGZ~Ee|LkgQtGeviu%#<y}gRr@6_S!!6u8#5c^u+`0Oi@E9bZPLNOZx{5w(<~ahnM$(6qQw*;`8AnboMB8wzoF9$#wtNFbY))<KE3xqay)fF>km!-|#iusehU^qzyw$J5*5O_DXk3>R(Po;t5T%iJuR%%G`vqacHOyV5aBgi;~cBxtvsAXQb%UAb?@aKHJ!BDc&MyMAKS?bZFsI)F|3NBkdA+&I!y%^;DaLkJc$4bXw^>j>9X1JP2aw<E8Qfh`G4{>+;NRC1G0V3KW#t^&UdT8_KKQB=OM$EV-|c>Mqj#KVyMh|J6SSKQzETw__=ECe5@ZOuEotM+t&*9{y6)P!vF9%33}~N#!4hEjzI^32Eud0v5Y4n7C)?&iG`N-DL<ytn&^6vDmt^6}P91Hh6S0+M030fb!oy*w-Bzj}O#s7+3+)BTcVv3AvR+hpL)TRap26eJ9TL-W^6t`Wj^5;NB50kGfE<djpHOA(aV^3dr;o`MO&p6pbe0YT_0DETl@yg8s%Yk6h##-(y+>KH|O$18A$P@9lLqn;bf~_@{`=J7{Mm=)LqEMYlUiG)%vTFM+>SFn{NV2j{|UdGC9=q$Ehdp4A#_{{cIOHA?oALme4+6!fi@8RI%+D!s_mm-!S1;tKG{+c>DuxZd>b#3f*3Q<%9H!FH__SW`|Ql6EO?zG?8QhgpARw~=pNEW#Tl7T(6dq~aUO3}f32zJ@iX4RRi?tgs8#z(+p}U|>p<5_;J7S}|I-`1>}d$|^KCtUeC&tdPRz-J3dLn^=OF0em@JOQK(62Z)H59Q?XXAvXb_npV7*I{M_VWGq)v^PxxMo<;Sc#CG=B*KSS2wm9r!fLM&gSIgWCr_^F+PHD$i=V2drTB$kVB@lv<Q97i+bWR3Y^n1KHI5p^CH6gHG{LLsQocg_)jo93}BuOh2!wH<D{~W)LojO#@&N6o{Qo$yVlSyU=Hk_)`IDDVHfcpZh3I`M32rAop#4mbN7qdU{ouqD%E1IJiQu2Lao7b{xKk8dnJshvdOXjILQ{OV0N*|9ZAJ8RT1yHR@Qa6vewH#MWc=B0P-^_50R)tCxBaiF9%Y14;%S%b&fy*n;8bUB`V@CwS=@bh4PzZv!VIuoTh3eHUkqCFEaiG_>fd4x(uTlZ6SzP@@rw^q2nXpTi)!XjJmAy6teC0Vdfg{AXOCwPvD(}aVX(-661dw(&5nFfrcLU^>QTE8-p(!a&tS9J})ll`gf4U5Y!=ko9#3g}l{R8AoXkI@{Xz}C1*s2udlW|G#TUeG#AoS%|LS(GLdHd|B)JUq-ifQ@aS-Pxhp6f`yoX}S$_s|E@(eWVSr_StZDr$cJ`|gi9HKC{@3NUp^qo{tt^u2C3eAS6-zF;4)bhu|!qhsur=2#9>f4f5aeC0!qy^8T^$BefKVWo_3&K5#>ZVI)DO9bKkJxZ9cGrYWva3Q|S`xNvkrazx{R$bbwtB-7K;~5PWh_-7d3%)Y0-0Wkp@C418Km;!$yW;-dQktNqhI*8u&%CLtv1Eej#?Kk43!-z5{^$M`z=KMjYSJ6Zp2)`X8O??PTHkXET`C5WxN`*QO=;$Ue+N+_>Q*7~lAUIv?Q1|!mKB7cWZg2Qy`6R^DEzN=ImPk`RFohaSnV1QX#TdRhXm5F_$(%$n=nxM_40@9e~%cwnrSo49=$#U=`}ruQ89vw1*(->{gkAnrQ|y1MC&tp6#?5*rps~eVKbD&McO)XBo0lY6J?Q?z2fsao|G@<)b-xd_J~LD-GAo6xI+z1a=)}qJ6R1fK*7;ii3Ca%^OR3|z%S;FX25ozxr|Ee`ck$VouHWB7ZdBmfxe0_qrip@*wIfz5`Tb~z5ss)A?K7QFW`8P=PUbrK(begI|6}Hjs6$+0VoNFYvW3KA76sl!vZYVv8bid$Hfd%jo4`lZGHq@yM{g@lsK<PB2_R7HOyn(OIRK?fGInB%Z?N#25%egMTDV5_0LAhFk^2)2Dpa^ma_30c;ME@LBm`P-fGAZPgzJz?q^H;dC-Uq4VbMZ+ehn0`bfx?=V%+YMW;)dZGU|I^KQQI26lWf?$J2=ZwTO|-o7=_RUA)Q!|Ni%>;R|5ieCM;dVy_P8x}23hDG6u$!I2t)$JYx@iN>Oy=K74fl+1fX>YY-@p7-=W&?0GwZke`P261p7v3Yd5rQW>ZPXyF^r7rN4;;60!#bI%xm8tjWo)EU2^=+U5=XZ#(!Y(4@P#xj#a(}1cL0K+8OEoDo8xe(Ri0(7W4;h+^csyu7DWgA@ofcQBte%)#t|Sx;%Dj+zd>9TZQM?O$MpAWe9xtAcpQP4EhFN@r^=??H0jfaZpz0nFh#KFXG2taQ|BW8+k6?`$eF3!`f%(Ap{ZukjsFzl@FzG^>|S!40ZTqL_&M3csRrv@6&JRO(NpPt$1Z-70y8QK=~7wIfxd-R*FnswfR3yq&Fi)V*-2lZiMUgBI)WOVMd%dF$nII^vP*4+;RGFSds8fU;gqiH?f7^k_S&7&!kVF;o6Zv~HpRK3djNK2T45fF`Fz00{|Z?8uZRaI7~*V2ie|kM!o8fC+F^k3yKS|GOP9E-<z^B6KeLJmJs?Y95D6RqD*OTp!oJ;uNF~snh!0Na+IqB>C=@I+^la79lL8MU5wD@pA9n<%oOR;Fj$bEHZUe0B#%uzP3oPqk(@H$c<v>!bE7aT756(~;`mN@)`ZcDE5kx+twCZNplWVgJFEX7DG#(MEnZN{V_N2RxVNyK}Hg$gYxE}E(bnHtIf}7BnmoOQr!s1j_r@m05r1id7d-q-vlF?1Izs}M#_2ACl1O@hZoE>F)DKAD9f|=AtS;(Mo$p+#Wcp5-jS%Iw)Ry+$gr|<QdHJVS6J|hwcFo}&T-hovc>6#<*Uer~>_)~3ppyz~LM?`W~8bk8ORe&fLv43+diZExNxGy;V+rSOc5r@N7d>pS1n%+MC&Jy%*a;7iGpXju>wHxZWCD8-<>B5Cu@qN{k|2ooh#T&{GySBJ<P}N&Ys~ir<G_Oe{ZXmkIjRUznUzWB>@X4!$SJZU;NWv6icB3dl;+J0?b-(jjVXk*KCy*Ad%RHfjJ9m9RE%k7O&0fZ`mT@?MTB(MA<lPGA)G89Qx|VUz>95_qw&3<tEBsJ}7+;mPJ{iy<{dLz(L|koz+Tx@;CXH$V%7G+Dv2dZDi8&o$%g2^^y}evJ-A1F>HO9q{kQ)KPub7&^O7MSr#SF^~bf(x8AS{`Dv#i)8)=6}XH9Y5RL;fU}94DaqgEyJV*=6=ztNx@PJXxREKFq^XLp`FeNa9!CB3$DcqbVs4a?)tpIgmkHCSj)&8?O3MrTWtQ_j%ilZ?--v(L9**7Hy+{%iS`+N^xJecUm9A77o(p3zi(8H;{+w*a%O8rP8gbWp9ilF`b$|(`4%(b6f+s#~5EwKFjU+`gd9A*Lek8zcNF@K5J%hb~sYgjzeA0;pCq1(zX`QGpp!$-x_0)YDDv=@sT_{mQ1kBRl<<bg^ES+&a(s`6QwZh1uOUeIR7~-#H<~4PX07gHM*+lmDC}sD>En?191>NKHlUX9Q7TRwb<h;jMN{W9PjP%pp2_og?NthYitd`l39B>u+H>O*XAWwM7~!P)?W%Qq$QX{0-j^@GV9zoTnv59&1m*S{qa;p2zi{MdB_tJ1B93_l`=V8S16|lmy&s9u<9wSm&;l)Ua$ZdN(h`pC4uTi4DwDMPZc9ZkY4Rae&{M4ivfyLRAqu}ZB;HNl@KHmK`h+_*>eZq00AM|Fi(M|8`HT?CVT>Ajl`yg-Q$c>l_+MG34FL`T1V<9J8lSJU#ajnpF2pWb1MV_Qr;KPVnp#|(*9kLRuTo=N?>HItt)o11XIOklvBjo`5>X+T#6dVjywERY?&ycxZMgKKtT@Vk7ZZjESkB%UZ~NMIsr_W0Q!V14;g@|ppXL?dy%nccrQt)_O6JCL=k~P26h$k0O|ni01E;T(CmkC<+H!B?!XC+v1&#8urLzINE+IAfE980jCAJQHn12r6FxAh00E(h2(}6yMC?IiJif?^N-<FNK+*FFGr<qLA&WN1#48(zF@%B!tX8Xg?@+JNEi%<-3b6|xOA{WAq~e1N1Of~&=J#1}CsQ+cebIj?lUhXTW)i|j^%^WOqLOf^mzx9#K%lq?8hEf9159>2iti9!C6!s48T!J-F+6PRB9C+;3h}@ZG^lH#!QLOCOgO^uzd4ge=!-XVirLQ;A<BD5t@SV_6PA<nDwQYN%cgT0u`HNVM|vO|V)-D8iVIC!f*}2bxdi}Dfiv<io&?eK`YpbsoCoP#O(Gt0j#|4IYvP2{&tgYR-60zqQTcdqK&5c|MUVLSqp@_9hPs#+IDj8{vR9Qw#gJHgksAU<OwYny$d;8dR;|6a7h~X{kQl`#E?^Qw4htm?ogcbLsxMnACgvfR)~}tWNonb+;W?1t7SymWumi!v3OXWI&4V*B`rCr-?z$8It<OjtrcXQ}7{uV<1^YWbIKrN+vRrxz!{|_EaD+9>HysI-2Cp8co6#>#7@8Lrukj3eK<Y7s)e=Q`L?39vhS69v-2`%TI!x6ef^TsH<w*P$+qZ;7jKwV&BAn&9OPIe`lmx*%m2oWi6_II250N!~=%C1E*oQS#WSu8Qeytf8o}hE+Dw(=1F0_Khb3ZH$4p2t1CDIsfIrt&iU1h=$v{s*)H@nmlF6q2+hmjk|w4T6e9DZQpCa4oCpV)$x2xEL9f`P%T3FUX5MObLQ+~UvFgYq!>FWU#yR2-QgEuxC>4V)uBz7yyWDO4~|7&R7YVHlkSA5zEj^BqrGanPnEY>qiStPw-*0H?JWb2&OQHEc~NgycKuGl4wtt|Rm;&9hUzkkk?5SVTBNH%umuflwja#M6Jq_sk(56A=JheI)h?PbLyKsPNuO4Qg-39X>(2kh}0Xr5~jP;Ic5-tj3<RaaixOl5{Z!<3xGk6A?)vN+3#vZY`d)o#`J|9eHBPe2N#@Dp7G}Bf%Xd0V#JoP6K<5r(c>Gr-;~FQLyJpLwXD)pe{<$-KR0roiVZF|AH)0$U-U;6;;-VSP>X@&vIr@0?HyddqhwsE;!nSuTsUV?dKxn=czZY;~|FEc1T1o2*xBR(br)vl`>DD>JV0EluH+n(44Z0SQxkncPz}z`?)AgqY+4Ib;92sqPrswhexOrM~lgA3}e&@AW#%4hXcp4BxoWc^rIkx0@@%R$1)VpFc`y#A__qwVj?0UL21)A?w>8!yeni+S~TZRWVJ)GQ?cmD;buIY$b91~0#{vgt1WbNm}wx-*Mil((_}OXN7KwIs#Cw?U#?#dzH*GcpBr0WBj=de>4}@=*}z`EZ@pk~xY!y=)KH0I;#Y%a@0zdvM-6zD#GoE`xSN2pfg!YAm77YaDfw&@Or_Cxok8U#*6Sv4T{Y;-AIu<d&yF4-7?{ztpp2yuScPVr8%JfeYA^+$8`~+itpr-#`kLTa!YUPcv&2@aK4O%q`S>cRxMQ`yJ>2n*6xXKB?=~zcYs8t)0TcOwXyIvqN!nq97vY|Z6$0(}WALTpm(6<o^8J%*$6*JUw&1M}5+7pn27fyyFUg}rx;v1#qdqSt(g)FKv>}P23?);N<n*SI46RBhTJ$@lL{q0=OEXNnBYXCPgoB9~XOD42q$V_ZX(ADi^U|NKh^VeCbY;-NZ+N^W1SzUe1}5}F!WqC3)n$ot{xofVjAP`J%dU`)Si@&j=Qj{zdZ=`2+BnV4TsgDJPh8T-MA2@gog%zU(W6`#&n6F1WGG=iBad#|MZL5+B}@h#U}IAX&i~~PaEvgQ0<Z30drp4rbuqPB6=CY}$HBY2(D8b_pJqCP`~{(3O5sRjuf2$19|GyMK-#VY0HcEvDRt62%614tnF1i@6xs~o21wN~&emB<3qnP^7DowR0zc%z!G!x@E4Al6v!Pxt>h8xqE(%2oRMSut=ud=-Ps*Orppo0cq4y}nRbsKQW}WpEiSU6&hQ}Hms={P;++1)5&p%W4je!^5eLluNNgF|mz9@(Ii6QPq2f8dJ#$oic@wY2lKWLSx>>M-H5|L(fl8DbBbhvrEC@a$ycY-c}N|WrvfI&usQFuB13F52Y=^0~KY(~}@;5mWymcO#d?4bQ+qBnrGMI%ST?R=>-@|pApnXs}KHRtJWsvB54Ayr3cPl<m_W#U4zH9lOe#8K&xbhINM^N%+nCPM;hLs=j)Lki2~)D}Mf0~JE2@}FQ;_Er=aDmGx1r1#!Cz>1|-GjB`2(Dqsx^QV#j4t?ZbN@kdpw0ai+*Iu#wU);a;r9;o!O=KGE)4?3RAw@Bj=*gU<|0v0`<S4Ji`tFkn{4}6M1_x5D2-uSJO9S}jMNzZQj@LvYQANrNh32y(#C=;kL;ux*!oYEW;w2U`DH78|{m3Uv^k#lV9Yxi}a|+2Ehl^C2*`GtJNpR2b!9buEADKncurdwmC~M&LN&V1GRl*$Ag|k)K)R_vw5>=(+w^SP_7k^`P9~T3Sk(5mR;cvw9cZTJ-Xa{Pmm$?EGQg{%!AU_wN29l(9Xa<er8GA04&o0D&O+COzPLw^_noScWGUcB?+Q6&X9ks=poe!KAAIXt6J;lVxYDrF>i>osk>m;tBPTh``D2=+o?JR&=Q$&_1HM&P{&Q-nkPhI*`;vCBFBiF@IdHrX&N3L=@&~HwnOI3*I)5}8%N4g99_#+M0!Q?7_*}m&e=aRgQGR}jJJeU?Y12hMM{Mv&^Q1Gdoe*A#w36vlafzvyJpFG?@AJC4rPM(QYSOQ?w$o^}#Xzw58WA+0Sikd5-bLVTG%L4uj%@tbT3OvhX=pMT@x!=GHOQ-)fNYs)SWCPZW@CQNOTqC^$)V?(XFgrSBkgf%U&_C<dZ&f<Dg6fbCsI6Wy0GNeu06mlvX><v)3#45#AqOW30A>T6Q7AVN@Ba=6d#z&1r>!qWhXR18{xhqz8GX5SMNDa_kTal?2Vcz@P)MFy*7IbZRx*#UaDumP7&1!^Q&$3^Upd3rN+uq;(AqWl!~vxRo^iz#!=ny;q`)|eNP&e<j5+9OGy4#b^}bezz9Ux|0HJ_xsGX}nAhypNYd6*-)pv*&r0&={y?MBJ#@%z)bPRXjFu;~iht%jym=P;Uih>1vT%d*Fj&0MVcd!7?#mOYIa-Q#(7Qjc^)QVzo{^4+9TzsWb1OZ2p#ve%m!JoF|3Shkm$z-4o3OVhls4|#W`e9q6V|3nd9WA#dzGCKAl?TdW#f!`W8VL;dI2oIZ*)KPH?TYC5M9s4_l>EWP<@+29zl8&+OySs^=SNZ@OB^?_MmTAI0kwK(h{!@ZYd96=k|+ZsZj_R)Si#70A7&!dZMp4fHcdE^bh;<uEQ%Eb=gT*^_oc1#S{Doq1XU@GpBO6}6yt;(=H3b+4o3cEdu+SYjcp5^7^5Zi1>2%H)aHNiZs{|I&fi84J3d0jG~1#g{OhZuc1Dy<(z^^{e+|G2cn$5UkR+fmBUIgj+eWAx=85t&;2v8QCYwjAAVIi$kIdl~2T}vU6DK~*<NG$}FX%M!soQA10h71b8`V)Kqvfwhe0n{qPzpWG96@q3SM*w7tv3Qv;4z_FIu!Ki<hu4Z)0S8_PQg?oTM||3eFJZG-Vt!UP1X&MLgx2GX~_<>OaT5wQLGkmlT$}DRt6vVdqEl+qE(iTmQPJd=AHZeV18YNP9wrM^9%?iNorLxTUM>`QT$#kzNgPYzttW3W|$K74!W~2v|8RV7TJn92{6##nTE$BS!oTgQ1`DHZR~OI0<ne(z(6m+Kxf@c+Q6M)t!$k>Np@E!^Wb<^j%4E}J9Vc30?CIm4(HX08M!259A$o=KxRo>%REGDviO2Kv)vrXwDB)Q*Zq1yj{Xt{dCzFXs^uKBC>8Db8r)@0AK6<99Hsm|tWK5&Q(y&NX@Y^F0QduXYhRP5$mxyO=;o+>KFKZTCaGXhLKu3;e+qQ-HoyCzD(eGkBxNmm)}x5!3kfw2J2lcL>Xtz5XKmTp2sUn`YzIpGl^m4BU+obl5X`ZR4WHNofm^@F-4pB##MD|~@(wtpEu~kZ@SQoP?BC=RwunuRewH<?v5LpX9MQFTmL#?b*HLU9{)@mx5$y<|WA&H<?~lG;qu?j1ZpW>_43OE+1dU_K{R_zw?M2%ECVSc&!eD|Up31p*3n+kt)Q-^-hdjaq6cr+63%rQ!-GlJaJo_ak%^jy5s<93U^**S)t*+uGyXOUWF$_Gy43ZP3qPRkLQc;lGoCGQ$VIP}PrqH(As7R&dMq_>(xy`d%apm#EIJJxA5;xXua~hjIlPxZj2UBF}qkD3NH6hopWmkI!S~b0IXgu0WO74PkJp}Y!j4GcDDiL~}W$S33B0)tW;#byu)sQoN1rmOr!E7+1Nk8+YN~ee55M|=<>vT`zqLoQ2Wy^?s6gO2?Qk`F4O1Zmso_#o3l3B?AhXJo@)R`tGtc7EPvpI<Qe0bGmO!QpLl@3P6B~)1bom*v4gR_0U+2XE?)HE!T0`9<V`!PswFbsy<)k))Uwc14vrW#2CUnl_yWSW}j3&`DtZo7vzI}}0X_Z0uWg+Ka$35E*7Po@lej@2B<Rt$K3F19h=v<=O<1o@Q>3Z^U=C-{mXv(k0BF}latFjhealz4M4-<)jDnT+-LX)3{OEgywRim&mZ$vgMV<5EIF=p?OYqb@S63_{}?>v+iVhCHxN=vTbc?d_+8#G*nw1tyarHl1kOe_I?A)_sD_g8&r?hY#hwP6*g=S(5+|i<!f*&@snrstpgF5{R6OJN725b>6eZ{)r&%19rwYtF)cWog4J%7pKTFVzw@hKT5N0B!Rh*N?=07!T5cm1AkK{^s8j3ygte9L$4FgZ7^>uEjTldpXQ()psXSkNz#qDuK4e0dFeEZ*$9@eA8J3m+~R46=tW*2)_*Y_$E7}J<Gw?o_yXh2fRcD5r55=o9yM{*M%wuD)IH7QFGzrOMMXqUa!Rw9Q7DxAP=)WwL3LalEQOX9>LP^uU_<lMrZW9wYSR}sd&i(^Os{voG45MkaesCNyQCAK<d4)vTCsW!8&YO5c<DAv8DVZYl$^UYzrQ*E6@biKI)ACqQJk}UhmT`F;mU#&0&q&~(E{_|T^6rCe6npB$Cp0XLn0NsT>=U}K`CwBwRN{Ya&{6Yps1>qy0xJ&qSrN&4aK(5P@Ppl@DGbq57JseB9}cZN(l?v9)*X>74yi=#5;~P;ttQ|E!RP$jOADQy*c3=un@@yenPAtPHR<-YX=c;ILn>4r=JJtxkh(!i%W2lmoc9H2Tc@nAUtMKWLYkkPis}3K+tsB8R!J*@@CZ;8a+2xXLCxs-y#A)!Gsu2xf3BX!Kex#px36*rRokxq)rb}pxPJ39^lRw#ktwt9#^0F``J0&?1+hK0*tB7y+G@m-1@RQqk+|<Fv^qa%;u5*#$z(HWCiW3-HwQ4`(9toj<V$>q>6Gbh@NHu<i<?GeC#esuwFOLg9y3N6COZ5iS@Yc)taeD;x>W4(&S6TS30<nh*VqFiiZ88J~11T5`uvgxlgIs4s^%JOru5LDgcxUT8Ny9n`o?3b<|5#)TzAG#Iy7=!dA8cvMK_igogpIJ~36=EB75Fcb>bQ{8~M{#K&P3uqvRXV%M*Z{~+*Oa@3aVrpQ^<-{bdXM?tq#EJ8~{Jv#DwbrA?fCLl?u8}e$xSU~bah^e{L(TksCDg0~<?dZc}8lK(IDG5D;jNnw45VRfp!%6sTx*gh)fv+}}ub;;g=m*-^<f?L<xcMqM?fn2;#i`-Z9hPkgI-Wfwj%p_tCRH?H?F?Q9@5fDIyI2vi4`nUuO<Or3h#Pp`j(XEE!|98l5^NMsJ(lQ-xIy=|GhDVeL>H}DcH9p}9TzA6w_8lFy^Z|RfFrmJ-ot&=^4{F#%&CG@AAqc5A91lS+JR-%E@-lJddfnk!kJVDkTy#h0qz&;7F(_ne?Yi<uQnC=K*Eb1trkQaLME+yU<@0lxt?d2E6xmwS?dh4cs;4j4$aEi_!uIj$~mDeA|Vn-%g~jzk^dP0;wUYf#5Vg?%0{3Kwpi-pH#S#Lis-&$d>S`p=rCn%{=4^Pw+2`aWFyN??6QnylNOgm<i_kyJ~1E!E>q=pqeM|Vt;7wJ&P?X>ksID914=NS)h8A-Y%BYHv`Y~Jv#+YD5`blZOjzIRg0uk1PXS!P0Gguk6CO}kVL8}6h?~`2gxm_R(CSjAl#-Ms`-fJ>n6bhhA^{x%9s%`j?u^*;C|PZrOK7eU^N{i|FNs47omI<=*X7RLx<a22D@vqfDI(c$MVu-UnknL{6>V&4#x4Iv<!?l#rEQH?!J&UsG8uBoBm^pjW_mx>D~qVo>f#5HA^NtzWF56aBby9OOi0b^Ad@Oclq{M;WcGVMy_h2>v~)x+;>mkTK|0j(w3T8?B00B<Xh^OQMMp7Nwy6?NUz|l}LMx1z1(0TbzE@cpq0@+2il7nlvs_MpT-lzWA(yKy>ii4SYEO44Cv0d7H(x%n^uMf@q%BiPm1xDDW|<dHQ}bRzV&`*^;VttAmJl&mrBJ7avzWAdv79bqa%V$QTihw4rQ@k<5q=~-n<<p@zfojj*etoZl3`ixXY}Ml#?%x6>p8kl(#YGN<GRN&@jvZ_jXP*G8P_rXoNQ#Mm5|cPB#T#`V9S<QdBvR0gouip{!`VCxKixmbJC4nrh3)X_ER#E@<;Y3d&?R5M@wyMg%=9Tyy8f!<v~$sSRS8|y15JMaD7Nxs~VYcFOIZO#j}Vm<z=^0GK^=<syB=!$1ti<Go58to)k)=IGRKp#9C!eKZ(rDxM=108==1ug}5NE`6NWnY$oHKF2z@M(s!iQKTfitNshkZ@$7?%_+@iR5Y5o@>IltZl4qZm$V`>Q2%Y<AidL1jlGMe%#+y-0Qi+?F<O$J=G%}i~@fl$hx$+usqDR&xE=~1bWpy+!s_<(<hMRn3AI%(Oho!ZOsX6B!PEOPf17^=@*fajzQMta59wo=I6&)G>0(Tmd^YUwESX3H&syL<@ui`SsOwm}4+Up}FoN(1)3LEMOSr?N~ZJRQqAgwahME13KP1<QLclkWgiY8?IOw}>CzwXztCDl({Oca`4v?IZuD)F+ZNQzsc+!2*oFJGeA;UzRQ;i~W|5fNcbf1;%$k-k`Td0aM4v6GWbG&W5mdRzLsAkDaENrIC_fh|p1rHyN)(<?-;r{asXEc3LItLUGXf-{>}qb*XIV(LRK6Be#TVaai9h9+9DRBCXi)STqLtbeFe^!O&GG)r-^c#Bk#Xi^c8M2NbMN;4wEYB>q2>gMj|Bb|%XXCuV>M46Im&LTO_X*xTjs_YBDux92RoFWAyKmrE?NYH>JK>!ef0t4b8LCQP~Kz1NO<ZwYq=!C$7L}##+gf-?c0wx$L=yuou6oCMPVHy|+AYsD5!{RW&gaSU80KlPx2?I=k2ntw4U>-1`gA4>1AnE`>NrExVP>JBsK}#`GHMj;^%+a8LVS@xV*kA(-W|(1ugaHBo3jp}Q5I~p)Jg`9LCP@Ph1W=%O)eVIidp^_}k)Z(qMzEj)3MP<%0R&hUoGK^^K7l1@M1aABIv5s$6bgp%Km-=ZkAnvuSWti<0mIqqlpAtKO+`g0wSQq<Oewl%WYAPbK^4YlRCU#4?N$~|^{$|>^l@Hu1$v{R{g&LySaGo?uC*=G%85(*_eHARRZ8bf<e9WyBJ;5DA_bRfHnZ^13^IS#8ANX+v5Kf2htW`|p=bPhQvD^!wBm?QM=Si&+}Q~QNu23pCeuxzs{bz5F`}Z)u1c#&91~SymX0S9FHL1J`6xlDVf_>2rYe6;SiG``1BiX7q|I#$+zEOBqf`M56b6amKtULWijt|a2L$2Ak{y_ciU$UfAQcV_BPs~OA)GM)10VnZ5CDWhGkgwWHbeq<(<H%e-b1vXcXptpeh5gR$OBzGc|<3XQYAEV%yD884~Bi{ik{%!8U%(>YRLxeSCE<u)J@osu2GA?9W%jG<6TK6;Y=$?osI$03pg6D>8YcPM8X~ST-7|A^IeWuf*)GB9;CE3WZ_QsME37syLL@nDd0T2{E!AO9171K>~<n#Z-|rQ?P`S$!35)S@|$8Kl&q_YqbPtL`G6qoe~^k`^u7Tt&!!}ZWVk*iZtWP?in+inzctY?lHjojID`$xkI`YP9vmX>YL8z;U|Q@#E?zp85@a6*>Fc8lF=jj>oD~DnnapDj^gjhTkQa`=&=;7%$xC%>Xf>c*!PM0|Gkb1SrI<a;Gp6o%RkCwMLa7twkOfi_ty&>hGm}K_3K|xVjQ`SzYuo;0h5qZl#)r@Xo=?!lGdfS7fOtC(BqOf);ula?veZtI6YB!8=@_$sv$x=(hba?8>UR7>r7-TOz8Th1Nk43A6*Fk3k7S$=WS`ctP~(tPT34#%$u^Cig#ELH@dXgwnUh<M_Qqa+Y7BuocRZ&1Z9EGjy}~)Sg7u0qUz?U&bu$jDn~jvuukhZcK&;r!_(>wqGUz{Is1Ip#b?PwiGf`|o@!cTR(-eLQUVJQS(2QAo@(W^yt!mbNI6AT0jg3JF;QELOX4x2(Hiu(a7e9&BFA3L_qohu%R+HH56Ei+IYTUwIy@1F2>yI_=J8-MQ58c#iQ#u+@*a!b2t-_#E$pdU<w}&Kr#>tB-vbq?rp`6)W-}dYRa0#O6B%AgTGIp7R_H~ZNbw|77OLdE^v@IQKMv*!fPjq@Sr|fHsp303^nO8PR07TOLIAB-~RIRcO_B5hInK+{DDtr*a+T}%5{{Z=Zkj*R`J9>DmgbCkdkDiTj*Suq8B6@FO9yn0hNexzX<qaP)92MS3$4cNC$Euw9?FPPmSzw6%uRWh9P-*+3_+HRKF_E5ai8fw&TLBHCZ>&=6_DdVzB=M6{@s(ttjyJv)bx*5XncxOS$2HcZ&9)`X;e%bRGxTWg-yW85xbaC!h5HP)b4eAWLNe>{YjFN_!7gPJo5dbdga1+op2b92i2E10DA$!qRQOV6k7|?gU2?ap%^aW~Bti|p7rM~=j%8;WnbtDWp;6?4j-Zz{u6>wjwW5?DO&rkVJ%?A7RUZ(EF7VZ<^1Sfs_IX2Pm?CUN0JY^%CGfeztXK&-OWtGNOE|gYIctbg@zvig^8OO;I!c(phtP$2+PE}(IIE2i4yAhvprHvnmG8_M-WYIE@?-aN1APk49DJh^nBhX(EX`;R5`F8^JL)hImim+}jNNpC{)awI0A;IgF=ekBB?u{+u;vdrQV(i097J-$OogLoSQ^1hv+d`NXyMPB66Gyy8etA-!xvmQ@$j1&JyomPp}+$Us4m!wG`pD}7vP?sAA=ZPgOCej8*di#=S5f2P(jPCp2f%!P!!!YCI^l)wz~phyIIqkF?q=*YO%@Er3w2nOsT4=cv&di4jEbt%DpXvJYG7;$07?04P23Um~Dxf6*mcGb>P=~3*rLUs!7p!JMyY+A@i3<Xvb2>jP-J3kzirP&~uP4RhD}LuH-rld(a{gs7VGnM0pFgKI@f$5Ds>GGHu!i2mSLPjtG`)6Yd+9I9uM+5ShKWMEd~@M2T!;B@nLoQT6=R%!r?pE7eXc(-pf}1plQZZtM6lM~o?OX>o0c)x(Y|xp7#>uIPUv_`miRb>Ue@KP~%iMp3xu1?pJFXaGJ(S&1s=(QKsZaw<cFltqP2Quw(siD+kvh6m>oCBPe>gXsHl`7gY4mrYoQu+bvH=&H;*oc_%=HLx8=-j2llyy@5WDi#<Gvxj}0?4n)JJgVZd|Czg^gY9}7Zf`3gApPqX&R>znG&4tf^vJ?z@I!EW$~=r(25p1~-$udc8B@zvdnlc?!RM_$Sf)uu{e&ij35>uVVRc}aOSsj4)Yd9>x+9v}MwC|g!6ro<`im-+9Mz>{&RcgNl)&(xJ*mAaPU#x6W!L~#E&cAR{h^H2za81X9Q;Vfzmni-7Y@-3mkToS2k6%}`&hUa$<aQQE*mOnGoLJS##+Ynq@%tn)B!91oG3Lu?{uch6kAGb13|Xzm>KEYvyq|Ea_ZDcoBv(}b(Rq{E^j5pdQ~Kq`fmR!5uw|Gwl=Z!hA9gd&E6Rrb3qPD$`x2C4(tlIPy!^i89LwY2`8=OWdTYM2HG!)fJZm9^1!nu{DsZ|ErsbY#yQ&zmX2uR^-=2hfsB~#G%`Q%roN2X<Ua^2?;C|{kew8P5D+w{S_49}s>8!bZo&CC(SI!t;)IvwU^OI3vBw~2RghxJEfCprP{7PaBb~4+YLs%}544$9cA6T2^rfyy%#OB7M%t_<sP-thHmCGN;4#{g+8TH@LTY4)w&>7Xk7WuJ-e+`~FdhCftlnYil-zE0gb1fIe(gb+F8aR;5Z&XV90k0mUCz1rD#WkJUg>4?HdKt%Ty1pXA`B^8qZ+ev!jAddhELM^b-}%0Tb3xj?g=J3Xn6U_?<?`Ea__|Ms-7yU!$d|h{#xG(0QD#K``@|)kY$BPnL3=vepA^aDAhv;05(>DZ?}c4)+_R`Ij+Qkp~k3p!2Zs{eFOz5XxtyY!hRp|lC;a5f3P2?8df9}l*CYedP``C2ItNdKfFpPboIXtxINbKCutT7xg}MDzBqb+4Nghv#P|{Yd}vTB%vN32|6l=cI%=0GQnN3ALv3E;Btt`&W|}ouTI9|HV2dcc2CK1kY$Rmq%$k+fEc0i1I5$Od-^wyIS0f*%L&HT@<!#9XGE%nr*<NTg;&F<rv08^L)WTWswz<Xy%^lt74khUVjo@;kpxgf{0BjB#bS5kik;#=z?hR`BOew}bI1Vz;AAXkiTj_>f0pND+QUgzFwc&O$ft17Sw-$L&C5M4V@4apYa>EHDheivW#84AW&%RrN=0@BDiZn&M!Zp?%$!0MH%HtVy4&=HhZk)O)rMOtLoY59wmS;};R66E(A=mONM~V|(F9pB=`3e+>V@PvcJD#Rgnp4!tAYYS5Pc>fzgJv;+sL?&c6Q9+ev1hKy%6C_wal#r2*n-z)A_+8viC~2^xT0dNC@FTl;>nNKDJsg>Jiq-H&5CX=MQ=!YZwbjg38<s8@9izF3CF(I-tYt@FU>h$k{JIb0FcxkSDP@2O0g6rogF0d>6SYmW|!y!jnn!Qua1)s8Z8j!Hj^7<?6Dxv2@LBp$qQ{CQAe=B(95W96)yq3Sda|nZKqe39qWVTtU&UKoN%@_q{VBs1#m1|;E%)s8-Eke38PlBEqc4RifFV~vx0xni`=|hT!HmBgHZAQi+K}xiYQ_jb!4k(a}0loGY9huhUbm(rT&WM<YeP*K0~iG^4$*?H8B8YP|zSj9m7ldLUC^>9^sUm!w6>GWHww5=l^>9*~QbbX#PSZQds`e(Tfwo^E+I5RHNONN|@c9n|J_rSHK-t6UGj-^SsW7l#VXcf_wNxKm>@p$^RNUP@qulj7WnOmaHsnB@|B?n?I0m2u$MIn(vDVdf^LuC}aWbDqj2?yNaME3M)bCwg4%$cAVk^@wA19dQ&IQ{p47HSCvZ=2A~Op1nO<f!3l|k5J<IHnlQqHQF0W>k!pM5rK3sJq&4`-6&ZFE?2dsmbl|!qG<k!7L0vl99O-_Lv#D?-0*@$IfM;weeEoxfnOsejA5W|T*`&ujBqO#gmlG{Ls?|a+PFDo|^P-0^n1>g*QMAc{iT*YoIEWeN9SNntYK>~{q}RL#qjAm;g-Wm+Now7LAY&I*zBNn8M|<H>^F4l5iIP!TnQ4Y4P{Z#6f9$LSpCu2y8J{%Kw#t{SHc$s0OVGe+2TbzU*zl?(7xp7^DG3c4jNFlaz>;Sk@Qk$&OrReS87x%I0*D6Rflz4-f<(GBj<xXAkIK<2p;Aq#mjUvj<Z~C*AR-AOMcvJ6l)1&@_TqTc#Psf=TO2{>F{7!cv~WJz*WQ$O;BRRL9@3^7Z2kQA;86pAo;7{Q&B<zR?Id~iXS++zpMv3Cu>?1``}s_B8zzWL#rXjR*^le(tx=R`{2mC9uHML2@P-}=J_5>dU#cMLQFWDsW`Ov6rRvR0Pq3M`T?WDc5M#(S#j5#ZW5y|?$mUe-L0*Q8Dh~b-7w-#auU&zUC|RU`eEBP686!nwkQg#f7)tim*@4n(ev}9e>^CkMzHk_`?rO{x1de}B5)aNE4#7q4h0NF_XOkgIZ1hg~9(!e^00L5Cq}A+RUB-DT+FZkFF95*7)ZbQA0w3V0-v*=2fPu7)H`0Xb`R`SnpwVSjx-BF8Z5|~o-K#11ph4VP-7)DDUB^*2qkHwiV6qPAn(;>&{U|t!^`nXoP4Pt;i~gs80nA6-&{JR^i_<8aNKMJ}fktOj;F%tt;wS6A>Nmg|nkP;BXG5d?5dr3eJnfWyR^){*e@y)P;~W>7(UFMAKM!8jU;$SjK8F7`rhyzdZf_hfXnZl2$Afxk$@m&FHaxcPW4^b|=*TiG(~da@VWf_wLAQ7)T;<w^fd|sQ88}}7TQHB^>tTK%rI2A=Hsh{W!%9<i`nUP3rBDz}%A<$krkR5&K|ShU(k%&{e3Z1hJTHbHs&xl|Alf!U0@<Ahh;G6qZ;TGXoour{tWB5mSt}hb1X^D>1@Y6Q?|rrcc+{>xJ%-hG-YDuRuRV-4V*vO82=g(OhX30@V1Ks<k{|su?f`GY5im~XPFLuAlYx3b5uW!;GbDmP*d*w&6*Zn_o%-l}(b$qb2XFrr2$8>;`sW-Gpo(J#as;2{qw+N+{cCQC*Ye8h%}IZqzlyUplF#Z)%`-=!^Z<-rz%;h->J`?<OY$N`e(8Y%EBRJY6E#sf1;jx0&Q}hnI6-ZmFKb}m=@8OOP;2CG!Tn|4U|l$!LP@a)ao6}EZV|fQ;k*18R}lNOYV{Cuv5`psGM||-KZ~`iEhC2vRs(Ip8aLVz2SIv1uTomDHGEaA6Gz;71c{iCo|wHqy@~j{+KmY$Nt8`&G@g06S+E?8nn4$aIxLZ$zwlu1jDGp3dQJ2>qTK5y47F3TvYI5bb6E4th#L}9yRl8!amE06a=iTzythn%r-ZWA`G^Q3$`ShMul>&{REVmf`R+aMaIj%N5U_G7=d^@rVW@jM0><92_NM1;Tx!Ysxp>cAgolz6>+%B(8OEy9WHp5B67}yz`r^dL?d(SlwUW(Q8+@zbn*i7D#hF_IG1%t&9VKs$Y-3A6J+o&{8iC3f7WtcwqxXeOxVP=q96f0Xox4U7lyqMKQUy5v97^)J$rD$N2;&^~(Dr>r@fYbSk5t2Qs}AfdggZ%}o;Ow@LvxnVHS9{3dtGT9bl?-1zn%wigb{E}N-Ib;xd(QOAx`(mP=T{oFVSg0+7U1%AwB!#iW+T?sWn%w^)mU3tDB|)QBMgO4Z(UnzZg@y{#B=QUQMjm+FJie8!HaU%3f;+{P#L~ZJP&Et13XcrK<HH-XkzPTY^Bt;=dq@%<Iv8iXp20kiFX8NnT+PTvK2FX~SwXHe5-!jQx7_1VxK(uk;>n^R)#qpoyz>RtkYmMK>!uRI3rbf#&{tmG)U?wvZhx=aN5ZX`(KHXP=Xa5Z49TjJ?Jy8MXO<@1P8kI%<8%I#3Pyi0>A!g;LYOA0b+FuYJmoT8-89<btXUBle+fUDkN{M9!9EhDvD`NkVA-dP-x+tpp+2u*a)JJ~P@xo%_sW+^vFjUZwaj+u%^ZI&AuxxZz!MI9O{j3Y~|$x*$O$FqsM*K1#}_K!aI7@<I;kcEhW{oTYh@2Bz{z$16KTk^@X0={d>_Q5t#d-m^}PTVj#j3KCsx)|PxitI^0+dM3GK8(90#Dtg;*DKr&*mwY?<t7VTKel-+wA|+_w{7vu5Q{JE*0j3?&=2*fGUYYu%tYHq9NEv2go*XtiO=jdH!P1A)2+jdofOxMkx8TM<l%YyQuz=b?gpT6ZoCa{p{XfdKKrQ|ECQG|7UqwS$f+s?a>qL+hL^phl!rWL1-=m2b%2`#qe041JsEXl~JuQaol|JZlgR$smOC%lnXDv4%(sT_m)@P(m!_~_lJj-xs&=h~3TtdP4Nt4=fU)>=WhL6xjJ`l=K;`k_<@n5+p;uUOgx-J3S@LF&_`%r5dt4qzXR2GH0BoTrdO(xTODVi;9hb!He8iXG)>USX&pmc#lM3%SwZj$Lkra>bZ#FGq_tYi4oh1}h$jRqA#o0d}|@x0%3gB=vAxb>P0yj25=0|72W08NI}0o-Zl7xAzF2NunwBm$?RuqW!aCB?LA!2bmY0{(E!J{lz)pJqMqYq2tgTS_UDOi5PCwD;PO5|aMI>q7{k0^<VD0xsRTon)tCKS(t@M={G7VLvD-NWGW;?SQ>M-tHcZje;;b3hsx~ADwfQ^9K?@An$pU%q;m)P&PQAEQGa|zl_~Jl}6$1{bOu>@X}64ugjvbjY&u9w2Y2+>#Ai$UW-x&1$_UO?lmrahJJbPhGb*|ZKTu;`Z&kWcVS#eExW@A-<>Mk@9tC`&ZEO=%F#6r^a|sUtOW_xw;YDQr4$DSQ;dk?-91v6)LTKc9o?bxwip<@ktQ(h&9aj$u~j2g)oyooe+~Uf-z){+X5tRx$#U{j33|V0s1`}`^Y-`n-yM9-jOC<`;nF>H4xK+VI7o-g<vOS4u{-Kx_ft>>F7@``A2UZ6CB>0rBXrmLJNUgz=sx~G7+qUmrl9-o(^yKn=h{Vw8kh)fDuRo_0Rjex1`|{w93DV^Mw2<+1ivX@Dk5W>%Ku;kB!V|HE_H>duCx`(xihc2>-P=2Blt+Y$owb>p-cErHpus1alxrj<(DQIp==diWAVY4{4O0jyFP?4HU}+_ReIUXdov*acVzzPF8!V4$gw}N<BJ}-n`+qbEoAtXpM6=ObJutK*<X(nf`MgOmi4F()Qo?}I771#TBHR70fS2#g*0Ts@|?uRB{mE~1k%*(qg9xuDA*)FDdWcnn<2ZD&vW8$vT!`!{H0qYNh$j!&0G*{_f*4=&>xby<a31a-Ptu;=pHI==iJpoD4omb`T%1)*lsom3~dk#5)hC+d$+R(8OGQ0AzvHI#XCp=ARo4|k0;GX`tqC;zDM?<mW}r|yC2heL>@;ktC|(2rPOSeHLZro?oN?sZ|_{A?ANk6c6_egKgEu_-?>Bg00965y5}kx#q89*MY8>$Z$BXPVy_De#9n%dE&-|)4~60#=Bacl67wwUxMn-C6<RWFE-EZ*t!ZU4P=!*FOz6BS6N-w5r-Cu}iLZ5bRp?R`)uxK3zJh3ONS~ys(x}i_i-tsFFShcaw2L{XtcVdij=lJ-ZX~L~G&VCc8oZgN$D@|)>ze2dyD$@)QMl$#5fMxyiCE~^W;lt6h`2m1zP7THvfGolq+K@FVy4UE*(+mB)@Id`SZuP%NHR>qGMtySS0=L&)!0skEzH>yMM5RB6p3D%Yc&#|o*tSH?|!&r`fP;+^r?0(NG!LX57dNM03lxkYA4LHQ%$Oji452z59>geSTGO9>&CM}d#*u#3?u`Gynq{?{h}8Z;YrmK^nhS4G#X750M+R6TnOY6z=Q`iqe(NhzZ#>|8gucv^r8tLd*<yql_Y5-!icgx6hg|$t#b@9XA(#(Sw|8`Cgy@NMRQI_d{l0{2Wha728aZerPHY_o1rmdW6^8Uy6$6xC*4GnPfTBveA`W=&6<<L6WYW&>z|sP917}f0;!k8^`wLW^Z?NV0S*ONun}}DSUk5Xc{11q6pBWepmn&@d2~9^d|=Q9Q{i@XF|}%yL<C)2U|_7O>f6hrq1IZBvP!Au#3uooS&VJaycRJuNJKOkzyrfpD}cFqyz#(c!81Hi74v(0K*#}53R77&5rw+PIlQA%@|ZRhB!EF8$~?IBtf1`{qPv{skHuVxsqO2o+xrG#pb>n}MQ+M@>+5~5<GbtVBC?RUxM+{;QF>$?WNsH!S@2x&j)$W&J<g%cg12?TwQ5cQ%sBwZX_bTno&VyuluGrxs2Fc=`Ty{}rR2(g6z_9i2{}6GT)%rTLU%8_rF>5Lqhve9j*1OkI`yJ^&_RyuFQ0_)Avc>$q26;}_|Dn&<9mGhEZsf0`R?bMf*=w>fbM1J@VPtbDDQ{3>&NXm-+nS`yduqb(VrnZNA8Z#QSBU~cLNC23l!?9P|W<5NEru*1HDqw%A69aF;OIG6b?TM-BpfE-8OyiBvCYZYN8Qq_Mo05!eFychm3tsR<@PYugJ35=&qxd>IuFCwruj~Z52J3sa0-?a|#v=NHMC`FqjD^T0Pj)HMu0$v|zT1T~SoN#@3>ewXf<vWg%Cmlpj&z9Ks1di=>GHy+r>XKXno{#qU{_VNaq=Hu+ljTj&xet@P$Tax;>u<I(<&Vvar4(xlHLiC(|#mgDP{PQpDkt0aVs{hM7BaAHUOE7c4oOkM0>a)_B?PTg{cF54=@6cKy#1iILS47)NDFckDH>}9<zdy-bdW$seBTX~z7N0ZfWJ<2TMw9v=1%u$*UnKm?Bni|(mB-hxyAp1F8%x^2)<)+A9Z(bT2v$|Yn1ql+^Ei|n}jdF=H5DWrBGq!h5*1f!LYQ9zjJ@dqtz=`Mbt<gkmJsb+gPJ@4{1$~$~P9{@5mtn``a405+BWmw2wll-`nH`8?7sj#xQYuUVaS%N?ITnhkY+a{P2~(|-3X{#nW;d$Lz8(+Tuut5+nx1;WJbO)@>A7sje__)|8r4h+DT2ev%+Ro`T6i)=O$!5TGAb$_p37&ha%5+c_}HY7n>O#hImt)7L8g_29di?j#WoEyRSgq~I1R%vm2d8tWYTxck|LJLny8A-P`dx>Wei8fRuIpRWm&VTDofd4^pGmbocd}I<$Y&0Kc8zhoGejx&NO1PiY_o0JEv)SMC@V~+PoImPLXFPED+PO(X_hGR&_OU(F&!q(kF*#kEb^icUq-Wfq<rEX(V%jXwUS_$(@}Y5A?x<U7e&qU=$adm?goW9SURWsZ=JNlfe=p0t5&SBwAT`XIUGo@$Vpp1qp^u)1JVv%hlunf(Q_J*TF*Y*-wXL;=N&>iVf>jM3%*pS58qhxh_vdFPTi`{k&wN&hQV9LCgS01>>@C@c54bKfnfu3#iKC;9P`IIxKJuxWEM1(!m{WAVZ_#@a?GB03`$U;1+;OQ51uW3?2ruHXCMv@SeQDu><61z>Wd@AYC#8a|EDV@H#BefC^wZ&;bZb;PJLU1JOM+09nc*?HYJsVB_}$<byy<{Cr}5o9Qr2H7A*lq?=_#(u)(n<_A3}Q@fPK?6)ah8=Pi6EbG#ZL=;H7NzNs*JEF|a8-tM)PGdhJ)hH&?oZ6G^F^cIMqhJw@_C-wOY836Zl=a50hrQav^}fyL)u};1+cp!b3;W<O{aj;DwQiR}ARSYKfZz)wF<k+iiMa?Pq#gv`W&67?bPxDIAOaL<(EL;?l~%cyV{zGCjt$RrpmAE=m$v#;muOaqHj|kbhypdqLTReAdr=2KBGx$wyTwZI@KMkCeM2jGcP`w9jet5I{~^C)D(}W7zNYe4t-2m^92x$A6vLkm$Sq0>ozJL217yCOOaOtxH%IECe#+%*b$<#Nq=^V@fy4s_c;EmJJai$D$T<$@oAcOg&Wyu%ZdHC)N&ZZW$ILs#67_p-;k#q@H&x$_BWOaR;tX<=|7g(XT{enpFt$JcyMOOJd6chq>&QtWUcXN&`(xEA@FktkoDa#`nB%^M8{hSFO{aq%cUSNdZG6FD&)w|^5HbwSXjvoWNa8)_hN6(70@U-(=L#A{Mznx;tnyiYkwQt35F^@@i9eLePLp4Ay}|Y$T1;8g#DdL&)N2iuBfCgWyn4~)a<Qg+rg^MILPOE7HJi{B$plI-yUDR-EQ#J(k$O0wtyC)SbHbE4&I-qp`D`@x7y5W6$8yYRZBH(j3+3X$B1}eN6Rjf5bAd8Ae{nJCyto>6ZfYV=!#v!E$HQTevb|=9!Zh6_7YdSxg4CJOD?D~t`UFnYBQZ%QW9mYZ<URRE)3S(?q`FBH!oYwqrpkzZL@@!STBvk4iZ&Ba1mi#eARds30}^>S98E$T&EtK<;fK?Wjm3$?v{-Bk1SyzNgb`;57yyBRK+pgHe_gS3z20&d`xfca!xbtnb%CHGq#xi!^3lLg3S#fH#IDS?_70O+Fq^nf2EfCW8i)=G_r4iR-H0>1JD)!$B5H+g(0JYlW6O(1XPtZ_$+Yx<`ex(0a_S6759^Tb%@!(j?zc%4%=JAzQYbt<e!_~9ylYF^qXWteULAQT_K9`O5Oj~2#W|zyg8I*3jy|{b+*Yz3JrEqcXT7z#$CYT|*Sm`7)mE{b9o%9C$%48o)oH!&J;BZ?3o=5XZsIpw#N4Z}8yVKV$S+K=n6adD?oErTIC4nLu0UPoalGhT^Lg)OzG|_I?_O68%%{An><14|!u336?(AX70YuUF+2<+HvS9$0TPWYR+-4QWJcsH@?*faD+hR;F!Pn=Nc-9a9pm|AiD%&QRG}vuNNh*|-ab2{nkZeG7wtMw(8U|SCP?=2_5@P&nB@7=E_6+n=?#5^aUTEHb1cZ4b5hvuXN*FsWqyyL%KoY1+!P5Up`y9(;3PTcq1iVu>Dh=<iu$nMyaVIt_+_@;potqR62n0CH`q*~y0kxdDAI<uH7$qeR6y`i$cjWI2%`D@T0IQY-3*)?R)eeCDN1SRAriLWEecNY_H5u0z#NO=(wW=Mgq0>YBAztUy)?lC3q;XKBGQe=Y%0q90k6fgq_FCn+Z+7jB4OJ3C0MEqlB!^5*C_8F2f#gHu&n(V2-^#JR87IE#Rtr;_DXVa(QCUDHS8T2qe(>$AYeHG!Ayzn7P0rUQaZcw(0@Mb$Zo(_svmr<vTnKOIZu)cwJ(etv2*1NG^8{97I036GTL22(ex{yE3Q$L7Ee@-w2AeH{!^z06Cu1)WJm`N6hrN>VBpRbA)O@C+GJ{+Wh$la!g1xVaIb<FEhS}F0=~sIGLuIxxj3cxMtQSa;qv)RWPD0L7jOn?^lrK!M((KwcwR3MxQmy-x!hrXnO-ee;u494f3>7UT;4KJB!v+otb9i}#RY0L-_0BU$*X0iY4p26FK}`>abvr%9-YpL1Ig$({yA?}$$-~4NOxnK1Sa>0!lOhQcC>hJIZe*biTH%Lb23YS9brTSwF-k>>JGO!0=Yp^c#D+vqhVeLC{-sdVG|{J+CDg<ev~~a!vH*`4m#SNGoIMSyIufv<3^nc+&=$zqLSqjj(C;xl=2Oo})tf&E9JuvVk$JJ9(}0l<Ap~!<(5OHpRn`R-1Mgl@j7<ubU`P>2F}{nk4JpDw=5TN+gF~5XURMTJMX;^G^uVu!cf?gf>S`=;qaO9w-3J1IRKb*NRyT^ccX{!6zB2S`NXkDMeNok6c)#idO8PbRUj~?h&o)-!(+HHJwG}kJ2CGa@zvKo4@ctfeiCtEj;_5mzD+ec43=ecoyc2TN9Tzh<FFg&2Sl-<!Y#q<vc<m?CZN+QQu$enzu?d$>8ziTD>?mCdu&H#o_oUhd&%c28J8mX)0>oBp(1vrsB7X>BiejRo_+!un&`J?%TE$>uECF5o#mop*!=Dj?p^$vw8rcHKA04-2MT>u0oMDU#kpLbrz3OS&^sc+LCLuf)Pl%&{*``YPkkO)FFA_uz-ks{l^~zBq55c-}goA=ufAkVOz~=H|Rx^xAVs**ri$v3m(DXmF4(UG3Hs79DTEI}DM;MeM$0=dNbH=F6rb8=Nr*&dOYNC@}Rz$ngll^YgO4>Pnm>W=8Z-i%d59d+TR{$V0ijA{hU6(QyPetJP8ukeULDXq3NP@*ZEIdo63wMBbfT5loo$l$YW^%5;^Bfu)(*xs7w&IdT#;irk>TM9{=jna}<J}n4S2TP>x!xSaDIGQ^GvH2B>F1?EJC#(RxgERuWcx1)km6ywnHd}IW@_;F)8GWhD+KkThsY#|Xw>)MON(n1%xi{<5He3E%T(wZ?g9r?Z$0!X6-302^w<EpnbzGMpX-C)D6>A?K61T{o|65neFv>nY983TuY^zN#3-(x$X7LBt0d@6AR%4;r@$Ep%SEcRsshzby5E^~%J+k6&3<;CUc2BCk08l^$@_^wT@~Wh5|6qxnUEwVw4(YMWl&K+A53gi?gt(yrA8sa64+V|9M$>7+!=%7G^D{)+#uMjq2;#re`r0(&9h`#Q#-^a(cTjXnJQ~pY0w|~35E%oBDJrAB;1`d?v`?WPm00F^Lojb#4&a>3vbkR6a;k=cC-aIfvrFPp_gG}TtP@pYAIR)OVFMtf{4y1S&027{m`9~b27U=n!MVwr2*$8R<1$uUK^VpA1d9+%&F%gtNSa(OBhOuYvPENjJXg-+$8O*7U>1rL4t&)d$M$hCauhiNxdDZ3Ui}Xd)FD;hC@dk+O(PY9yy!DHxkW#5nXz~7cZfeH}bZB<T}sO0a^mlDeg#oro!megA<kNPRpt4JPTMusq!j>pjMVws6PByo!)J*3TvDxI&|FSCszW>a+lfQf92N>|7X?LyBoaX=BDO@wWrPK7W;Q{r@<!BVV!s)&DToV_mWl+x+sDfNk+G<uBFjkOq)30p&98RP~Hhn0upJGExyJIb=!9-k|bLao;4jIJ-9w6Q`>xhmg)Gsd8Z!Zmo|c&4C6^iVqn(<Bu_iG2cWj|p#t?GpH`!AwL$zN#5oT?=^TsjoVkylf?l<&Sg6suaidD)!LjpaiUU^IzDAh!l?z>)!i@}cnaxr(;wKrc)kg+h2`AZ_@FEn~e4V1B%W^Xf^~yBPYQ<_s{a&$EwIfD}a_-obh^g*uS!=BXR(8SG#Aw(av7uH^EIhQjo>v6+4^I0fC`WAuemqQyz?M|q<xR2iuJkc9HnYA!BF;q^6y)Rh4BMG!K1(>uh1$&B>)6bcSja>md>yQ<8ngTm1uy#46t&`HcIur)vU#8h*b7j$+lyU6hAxYa3_MFOC~m)=Of;)k+`oovc`<n|4~A+_r2#4epN{A->w@x!Q?_p<>>sruY!N`jlFoZqlnvYWXy(V2L;@oDZ<J0AXu7_|^e1U}-1l}Ng<{mW2Q#5|iU)GJQ8{Eu_ieH*!9<$Z_$C)Mrm+1A^Q($5!eA2OiGoQN7bzzlzjj0)7{L~{J&ZP4(s(ZT*S_|uSVL5bi&Q`AcL-ngK+yRD+(<FvJvCcjw3(tja$QYL&{-cZr9;(B^2L4cBzWXN8;V6&n=+0+sLVJ{czb0WBjXB0#__mN=8G%{BvHvzJ0(l!Eiq^3nDh_)dg;WR)#J~g6xf~wFou@2zl2??&)Z~f$y<7R6|<;1IMOsk(W+-uLJzpfhteB9Dk3v^e_~9fZ5&1lKb^Bw8D6Gf5VMq^8`!x)YAc1Vh!MLwz&5uYGDuwJplIO^u`3NMx_`U)$QDLZ<f&WHXlf^ePTcH^%dKmOYBW@-93M^**D!ARolT@m%X?W+Ae`Z;6po#H3e-l_gG-S^b|G3jA;~3j{Jf>Il&88##D+Ahdio7TP2U_<jf~IA8u!#bs^}<WSin(6)xoG`hT9^$LS8M~Ht#k-q6+8Ik=7^uawM2H@2Lf0m!in6V5%_|@ql{m(`o3V+}NBrONZ!7Hq5|$Igsg@0!%!*=^4|zsRG!!1OcJH`!b;sA0Yrt)td7|&_UvL`2nytMJkhp0c$EKz~RsgV;ygUZI(1Em+7v+Bbo#wX9&(`NYTGqR`;h2q+-nKgHwK)R)F=7-U0#O2WvxP-fKpc=P!P>9o^|oH=(%;NftGN^*6RVBw%6IqZ8DCEbx`ba4<EalR`u?;7z(|T>G#gJLubitcb;Syffo`CLquhQxM0sYNEST&PW(0{eba=-~mKYt5dp=m^o*j1@SWP_w7bO{az@gb(Gbd&tS9+JxeB~{%!v+xQ=RQZz6@^;Y0c7xG~_Rl3J0uII^fN&;wdGgT%Jzg27^!mtdIUElZP$j`oKZC?z$DF!*99@U9Z(d)##sfKNNnSFx2JGNJ00sdTRsP7EPbsx40!&*GMoZs-}eOJloN3|PDvXV-;>o!8Ui<F)DQf^;!C=DM-Uh%IgfBJO<o-(L4HwPtz!s`0xRIjTK?h8{zR@`E&IPsB#IO<n-?K_XdD$(;$?muchTb)wXtzT};2tIjXnL%U3IU^Z_OY~(S~eKmGt4nrw0J--b+&zij>{%>51{k;8)n*OA58)6;C#u1ep7?P0x0=oLInVb|+7+b|c52W=Ul9D&XuP6&NAo%zr*cp0@Pa8Wf5RR7PkV3*a6i_*wS9ALu#Il)-y%I*TcSQlEohYrQ$Z3daun44|(jm;Id8La71<9x|^hrMRzcDx~Mj3a94Zja{S1Wskn7TqE2v!5p3PVL~&P26TWbDV)x|+}ibuUb*<OpuxT)7=ptIbadp|rxSZdD%9bfTNqkO#}Sor}!ffywyQWsei|b)uR!Hy=hQW(dCn!Z%<Vzmb_M38<dJ11T7&_9V7h^q{-ClL&qUA?SDkU}1Gqt}o8!khxI9NKz|t-m+_Wi7iUj!SlwJwx|w4MR+FsE@@llq8Og0^xz+}D{IK(EHX@QW4h?8j?dbZiU0`=K#H@v0C%C~*Yud_6=|rX^s{BA{h*?7(}($qU13a%o<YYl<j!=>QH$a)0qT-<Z8IZ)Yl%_wV1@VL<k<2#=s5->fE9CqNj;r()X{G%5#*B`#}}U#b7x?%HPc~#GTG|j%J<c;qx6FTSRdY{;k&Aiz&VdF*PK^7s2?Ti-N&tHdzS6pxd5!J%tjuzjD2uykjpYl1I3OVMuV?l2h4f15V9)oXSNN{)DzroS&`rHsBs+1$!1HD$s6s6mW3WxbJ9=muhxg#To=+^9mXQcw#7yV&aMehWn0G+B%8ocgB9Q|+82ZXb^<1YEJDH^tGg8k06tjSbv|sT8B&uW)Fa6DXlF;^H&vD+6;4zcRQH~$87F8Q`_@_blMJTsj!nLMxEkUMs#Haif8EQM+<NS4ZvKyXwP_VO%67;DC18cy%vU?F@zkMYFN%Yk(S4SzYOE!x#-wTX)#P|{8-f9X+Yd_m5MF1zZO{m4^RWff3fW>$eRHG1CHMKit`ho^aMF0?=#aqv2<J?qx1$O+l63R872Hc2W;zky>5CZ4?$n^X(l+ZcFj8|#^qGZgK;!t1yb^}x&V!eXQ~V4U$7q}?lR;AdnEQ*>7Bm0KT35{Ydxbhr5@PO4Tj6KF0P~s^n@U0I7@^8TyZKQbL02^<$%ZmxRYzv^Mi1<Qy{a4FyG`uDJ~WZ(4GC;uFIRZo;ag|%5d)+gA9%iMlC#wmDo_TO9r@+6@;?pHMO1+o=fa*y_Kfq>fScrRnUQ5D5J<58$1p!q2f-n(!k*z(IoDtYH;+;90kH=$J3D`U`ws~fd#!PyZnEHu8A7oz&!K1;CWdT#r6%*5;Gpmv9^SqklcVwy2sNck2QwRbT~}69FwjO|HOt#J^>*lqumxUX_7Gf4VXNB%0hm&-=D2mAQZ={tBET>Z2vBcWzvp?%yn09@_H^pqS<tQTz)N%!ngy<>7c(&ZF8ZluN*eC)t&^wRhVj!`$7;8UShv=-z_+rbkjtHBj~o?r{R6F#o~tueQcWyi87@6<Q{`qzD26i{#`Yvo2G^;iamyzCAL#e_gbN<|^+RQ0g^$e$YSWtQ?-}f-3fsw7I3Z&8gpU|7z@6t2LxT4+Tah34&0Hp0LKL)a^clJ|WrhvBlBRu>+>s^?)&8prhxXW~>clZ70;G>jt_~anSOafqh1DX8=I=T!r>%%F9{HtJvbBC7na6L?0W?*%*U-6PSnK@9=Yx|*jG@3v4j=)jVQ0up;;MXI!tfL1fVc&&@I%naKUg6fqChiV#z{fKQD9wwj53)|<2*g|wfK|WY_;$781e$mbf{in@VeT>?Qj=SD)2woqV@~|1UA8%vBED#YmNJfV-vrog>sF;oQpc&+Xzj%m7olauo%t3_5#7%7{N=t5m~B?FE5G<vSh=w!7LnA8?tW*dVpRt8}+<c*+0+n_v3drg98a_Fcl9|e0gaZETXtvB|hN>Qf$g1H+tnhya=OenG0iB6aZhNIdIHZH7tjKL})tfqiSf0LJbQZl-ZFh&gCZ^l!22$z_N3P6D==K7JXqWVDdPYn0{9{oU>YqK~m=nt@j+$*KRy~U-{_g*phC29KI4IKp3WeIc0T&m!wOCF(+MvksjV6q?YHPT%1ZB6tQhAg>QTtIq*|W%K7A*PY>7q&mCGB+yBKlI7iTC=Bt6_oUCAiQ^qcLZ9$_o^b<YBltKr*w+-MUr0y$zIuX(fq{-X0lSM5(2_o}{hVsVZD3^raV|qZ)!Z6xrrUHQyq*3qSX*~MPW~QHW{%Phr`;tL*b}9-R-*O-{bsv_n0loBvWeJ#vf@Cn#`lJe5`ZwROigq|d<UV69bUIHFkZHv?7T8y5FMo#=PtU;%j^fA7aJ`5qMU+)3AsN=c3EZel62xk=B@RC=2#IlLB-S58S!e!r7Co6ukd|WnTMP0rgE3P3(S;Ztv0EP$gzW`6S<d;k7AYUrk5yT@vOj_U!)u?@beqm5l8miIBR1W<CZje&<VirkEjKv_yu#-8CxN8tI|RwT1@C`yrC?jbWySKQhg^3gC`Xzhxm1wI1xH%hg+n5n5v1MP$jJU$>Q0<$MGll)+`e)ZmSE>K$KL;~VJkw&L=wcF5IBa?!_k3)cX0KyG{>6zOI303X-d0E9#1%`9!|(gYk1Gy5U+iRK{Fk?*`<`I?Tw-Af}U+z2oqK`ocFJRPZlO)#7!IAC!0Z3aYEV#OYs2sKsLz7u8*|9*cYO}<->ly*eDJK5L<DuexljB?&%%N&rnSo>4^)&j;^>K`tNwc*xb25=0o`ls?$aVQHa>EOvY~YG1478^&>1*Gh{@%lfQPpwhzKumjQ0mhep6-wxFiHV(U3J#}y%1Q9p3_I2k&hDA0zkMuP82%YKxgQ9jowp;9*JK!IpdkjpNe&MrRqL!!V?flDXOg#sxYPcn2q2y(;vIVP^5^)Skl*oRWIMiXt$nCzNo|MO9?=%gHX!E!J0fbuO5AV+l<Ee|YqK0AACRD!=N!3p6g*T@#~fa-oJZSBhHqiIM4j_H7oY_Vr&*`4@dE{oMrcpv)sA&Ju4zfs+#gSI0sR}#cVS3=X&zS5W&gcDS$F(L{?7uVu%AUM)*yZyLsx97xCU!WB^hyjI~^s&QDX0)j=0%|X%s#iztY?s095k;31u2h39)ljeiUVZ-NxXdm6hk<=h);>%nX@ZIK*y}-$L%L|7@ML$?`T3Euka{+6xCSBYCob!EYh%3DAWvz0{dfvhNa7Ub)iMOr$${@{AJ0o%OY;FkNllLinw|g)vIDz-tZjpSdVIb6{1t~mU~wynHzZow4(|dNGA)l{hxwhYLnKBV#8a<=J+M5lF?=S6RkQcnkb2liroU^?hd_kK$*)C#8^Eqh@)7JbPI(d*%$Bz|X6nvkzYp{3BW@7iI9vK)-WD^p?_#c5%rq5a@VuaQ#Y`(NG8;^ona~yNU}iG*mRO<ksH<RaRW4`?;$_|zvIOg1LEttslP{;?WIcV#DPn;Pk7C?9<tRiDuay*$`KznGAA@OLSuQ9=McS{C-^3#1XfzR2VZd%xC`IsSJxAWXiNHoJAQI*1joGYt*(#w)%`m#&x>qDXE#!Mx#)}SVTW>{737~{V0BB}l1zqxG;wu9nk;tRcGh+tYbq5ydonSADs@}BP3FpsFVYu(oHSmXn5VoTosRvM`xux!O94sF>AOpuM9XU;paSie!IA6i2mtb-wO@O8-ZKNJpx$)Ia6~M-ZaovBwnW`N~nQ@1ixsP`~sll`uQ9#|M$lV<}Ha3d9K{D<CS!LHzx5*h7S5FX78EhO=)YNT30U2jP^lBjf=H5Mb%>x`>GYV+@-!~BnD_TyK1f$;HNDqTdMVJr+85N|5FdcGNyE<?iOcYH`BK?A;Nu@2#YhLB;{nET@&D(yZN}<i=1gOxKQsayQ@_WA|#upILH6Mm{D@lV8kIw5F9_un+;GV6>jBiLQ9;@J~sOvt8IPa;u=NOhs4Qv!;tBy+7|7R%@#3vgkF68`7u^QNlIST$xL<IdGrSpN1u9>8WnQ{@j$A^AoX{+)Fji^!?-KeGP<&3V0pDBwa1zZ^0%Gx#_uL_HmU@^#bkp0SyK?us2hxU5yG>4@fW?$zVYX>daFYK+kIGy0lAq<N#nFR0b6m?@o%AezU_L_veb4nY>^P6nnRwGNZsfMrAN;^b^ZZtmjVNxP<yFyBHBR7&Z!p2lfdLcK!mx|2;#|<~BLbXlLeDqLlQ;c^>bew6B{Rbw<gFX<|`6GghExfFZ(62;~*H3=7&6`{mTc5~DT9I}YopHx*W>nhG?q)19Yii+`I18Za#9V0{xp6Aa#?coqh-SLPK%>v&u1l1iI0^-k2c5><=YV(Lz~haPFNIXC4*nS1BeTbKci-&>O~fl4rp~W#3hm|^-3n+p{*9{JcS<KitY9!rkqx*E?$^sO!UvPlBtWhIXo1LpiyFJr=eJ3lY91%7K^EUZM{WFayz2hb5<pQapy5z7cY{A)XN`K1V<JaQl`Zps=NGvbc1pOZxDHtxAL{>*Momt!rci8l#;{zn=fqG*Uc^q*F?7xDR(d^vM?@JC#5J|pLb)seZ|;+^*m#kmi10<wkyU{zl_8Q(U;H)4xsEQg9bvjEK*x&1H?){)AflbvI`fhM5~6>D4yOgO0d|T;PUwT^FmI=MqzX2*bO?rmsf1@RH6q6W*`N+2rm08JwLuE*r%o<lPML!vl?vr}ozg-~ct$lu7&@a`(jqaOQLW<$>B?;yjpfbwNYnyhFJ`cSF{*>*D2-}Btd2&Nnz&iM_M#dTbWkOL$33IEIvUkD#2{U7Z-l?MTpCF)AAg~TR1uQsJ@)FoVk$^g<J3`2i9o7#FGW?c3M9yzT4hfHU(p>=H13TrQCE~Ii~&L4C2gvDM&d^1m%5|E4~hcUu6!ome+Q&g6SeMC*2x}DBk2dBrUZH{j<-`%f1BIVA+^f}w<jcM;Yb6pR;14!W);a(8Ny_%)aB3sA_ENG1_h2N6KbH$-ls+&5^#X~OzukZPxwbZ0gAFyMsz0;k}(%nDhLE5tpSpD{3Uk2gGqh;*Fx6L>crkk4NUY#g>{t@Ccvm~d4*_-q)A=f0Hx?Z@;T$TD&lp`oLZ=*C2?j<T+2olkly|>48VJ|Yvf#XfH4e%?MTeVIWOIL{TDwAJmVeBTT(r3weblMg84Xsi-_Ou1cHY)cdd=e5*fTyb03(nvjg&^Pzo1Pku2MFt&x#-iCdU2kb1mfp+M?ykOP8v>=%SHsm#x_D%>}<y!$(rf}~edMHZp@r&NgWGxO#)G+e^6Uyv&$O0=p^hPx7<N(%NpGe6j;1tXDGP16=Aw~up9^n}4;SnCvJKzv;32C2dPE8PHvrsSgsSs|nhEmidluBx|l1^8sXuTR6WD$4Q``4>>-?{M)>KMg$0`e!DmmT_)zYFwRU(J*o;^ywhXQ)#s1vF#6zhDx`W(g#=_NV$?EH{u|mzygB}u%7ZTP{qjr2jnE)O;28vLaO<W)5|a)U>GDHllpuobCe5~p4QBPs%s~|N_e)GAXhAjpJV83Qc=wPN_Y@3G3(93byh9%<v6L@;yErfM900*|K|<sEYi-23}!?ExfcVW_svZr4f)u11RJq~?Oqg=SI%6~EjidoZI)aU2NEQmFvd!dA`fuAsu2P6Yr;i0&nxdUG{AX2foyca<gB0|;6e6uo7QUDk^BTS|G`yT7O!4OMu|p-vJDe{iz1!+OHwuD;Xjd#NIIyd@0eo$;p0;1{_+g|SzCY9;lU4`?y|pZv6KLQiUYZ|&UCmQX;~NV6@8$8k~6Aw#G#cB%Yf58Hn2oV@ihJu5<*eaj|&v2C=!+{WV<zeouM#<&*UP+!h%nN87YFQcpOK$eE~Kg<Nm0lbPxfayVAaB3?yL{+XrgzhY35W$?XcVs3o0*B5m3t^?G7c16!o&3MFgiWf7lPED)!=6f33sw&6qGA&c~3!U$V5X7<RN4Y9uB=ZK=E*7oy%w1^_~!UVQ?%aq8RXyZUw3`0y6A%ST@XQ(Wu(b+uS6+le%G2A_<gfm5_aKZ<GsAG4c`7HW51>fGTjx?A#s#`iT#{%`$U~Sjnv4y6JNE;OAb9D;|tnKE43pM{KV68>)RlkygS2KlRCvsw`UX!5M)Ur1xVs+eS7e=67Tjs_!O_;m~LR&?nw4smB%mX5eI(7$|`anmV(B-ZrxN>%#-hW2gp?+l4?n&QNqF}yCpw>2KXwvW6XIm!F&46@X9}fT^`UHZh@BCQ#A<=E2)LVbadOhf-B>cPz!?9^6-E`3HFnYEEL{O=z7M7HBALV}=i`D4_Q`7h%TMcMPX8K)6-{M-^tPz5|<pSK<F~$tyt%@}t`Qm9xDY}TA^qxSVm>rl2ClPnEtuNO*c%CRqk*eZu&(0Wji92yj+FUwa@;&AXt45!%sF(mrS|SI=wrFh&43tL2hg@nxt`)@Q%;=+9z{E^Qes$ak<B5Kt7dc>XM03SxTy|{Hby?|OW{1C~VKgeu$%AyRd?uoi77!U|cV(&g@A?_>IenwrUO}I(K9KpTD|;&fTZw$Xs|KWkBK^Pmta3*&?!A)#^C9b@$;t&B)VxFjX2(Pj4dN;c3owsHIpCW0Fj0Z#StF%_e4qH33Z94{(qWi5af51!6b!Q@j-LkxyB(4}@_8WmU_m3?TH|Y<(0f5m3oY3T314cKK)Z<vMmZ=QOUQk<F8Tt()}Ws;k9a6DT7ll?RUQ40m}eE^!kL(4LWErYw2kfAq;)_T7y=?iBBA6gB}1`X%tSjhmuSXop6j{^FZx~#)foTD6ottNl<{xw5o-M=EP+TVDYUgQ8U{7cv6hSU-fUojC{vrg<^)Y%^0xWCq~3@%Z}8nAg0!@W2FZ-)2m-Br!O-r5frhdiFV5K$R`WRdw5*FP5bDvTCJxxuYnAg4t!~)muN>rBK?PbTMvwt_V9rUec@%&q{?p>+YPuP$k%4RMU9ebv$eQ1;iZs(hMX6X^f&QlpxL~>{3|_VCDhXhx1OuZM8mz*s%jWA9$lE%ND>lp;$BO|HH%GJf)BE#0szJdb5oI!f1%tw@+=%t)4xr$lB0LyD9UQ?ihkt^Cq0=h7R?e2XSJ{KK9Ox&S*0=A``}DJAjF%@w_{~_nd`yU1bS0N>=2((hoyWzt;~LSdT*B}1tHm=IY$Z^MEm6C(iy2bD{PZ257qJtj=mOg#fYdS>YhqjnA~rh2+IGmBB0_@94r%}9$TTxSwaaaI$NmD?j%Pu&+FEchW&sbq>Mt6PwYq=bnS_2rs*O=-;|JZ#dkvz>o9)JC*6&GHPHqu$S%yS_{P~Z4-D}IGa@@}2k?RO3Sq6hX8=YQ!g#32a^S6Dnlda3oOmUDb^&BE$>}yG(hu^a_dJ>x0##>TOqa-e5ycWlh6}zZ+oNbiAfJH*KkC{AfB}~4padk7tH@8&WhmLpkS&FR3$(MW^^~6`VilvXl7iP)FX-byh8An8p)EDm^?BOw0@Tm@*+V<sL=eN2V6nR$jif}hWY<c~jLmvcQ25DYst1(sUQ#l}pc4EohbJT@D%mePX<^po+`MgD^#6_K;V%8uGiODCf`Bb6M;3&d$$nYXTOxQ{&@tg!`qY;#*B2nEe6>wX8K2n2p`m{I+Vh@sAq0juN?6Usou%a1|$RB+v?;4Po#O&M^0tQJoprjLN4$d6O<o?p+r+bda%xC%Bcl{$_#wNix9?oVTR}^s=7Jc{_@)9-kiH#<3$$Iz*<<E6xA`Qrxep4>vD)NMvtsT{MWFLeQ0aTpv_aCA4mwP=Dp-KYB46UQXtg&0w;Q0-;R5jGUuxAd294QG#9!z3!!eyxQ1dXL0jT}FgMQSCXu2j~^VHG42S<mUnU;}FlGM+-fv5D&5QB;h_)d06hYbK&U)@-kRIA1x-84*gVaiE^*Ut<m_rcATzAWpKbYG|=*ujMg$MY`4*i+SAH<oYMEUQa{RVrNllAs-a1mcKVQ$QKCTS7B9){7k7@7OIbO=#n(}d3nhDpIg?wx``x5*=r{4bM=Go;-BL+VIzNdxMB!zWtrr%Ge@WkQ28o>ARGr)V%Z>Rg;h~R3`HZ>q!7`J%>C|7+%PEUB5Tp_t2AjYjZMn(SXbA>UkiA8r<^A6q(~#9CF;dJgDu%#l-1dnM`2W{|M=xfOfntbuVj0Kuw5c=Cg(CelinYpdmHX7W#1;v{&#vi*|z*KO7(qkSQ*N`h>yYL**v~h8iguU0(<_9*G;{76u^aGT|R`~)vU_2Z%uw-2@MMx^{XPe?kf$B$qD)zhRDVl|D;h~I#fZ0ekOp1YaSgj`V*ZdA=g}nj=ZjOzVc2<m}kAby}3{RJ+{Kdj)MRcvG<^S_tXb7j1#HN*t)g0`X%Dnio*Vb;}CMlHq^AVnpx7CiiE-;KJ3ilvO2&K8$Gx9>)Q`-ve$miL8vD@wZ54_ro3=Y-hdifcuM%hp&Z^7U<R4soJnX+IuBC~qR*x7q!X+HkjUwqL#J`}JXc`Ja<-BdtcI8f^9cT*T%uYW{;x;!){=Z4dCKJ~%Ks~o+VJabOgJ3GP71)r>DN*y>H$GStuXAFdnSYY*~r*<M0wt?jQlem8z4Nn^J*cNvRNgh49*>`G?scR)Zb(g4MhY(n~Hnw;J)H1ik=h?xjio_cCWQ2Tk4tG#4o4OuyEuPx}w0$1}i!YestN`s4Q*V7Bz7bdvUV;;Uz8$65#6tZDCFZnFY8QmyJh5cjWGMl5V*gnHi4$R0n6Um|5&GPY8LidtVDyw!C|joIY?$kui?$pga`zagmwg;)9G%kVQ$en_^FIIPZ)Qg#GX=oen)Sg!2JI3XGG<g&EQO0WL#gLzqgD7x>+f#9zQ`8YM%BaCPJOtiTg4l#%;KKhxOpmOpF(E`eZ0{24FEl&2(_sB`Q|qiZqbvG(zf-{Yp49uq5`__kAjhyX$s0`AzR-y~bp@|yMW310;=><g1eYqHcof&u0O3@JGfVGqG+5CqRRq^+b}62wC$cm4vZO1+6oSlu&Ai=KvaOkIXn$vSf2#z|T!-ZVghL45Lm_1@ybE<v-C)lW<dcLEd^(w1!Z^c&hOaXXkdL=uR+xQ6uk<jw#CBDV@SDZi1X;7*u-weTNL2ishib1|y{4D>f;e1rXd;R%xvJhlVEKyMGSp?r3L5yXT?Vn2|QLtMQ|2tay;<B^NsDR5Fq4t9XcC_A17-2(#k@#+HMy`$sV<WP&yrxAkEg%%NuI1J3hZ{vDjlaM!nlLE-2bH<qafykfmIW|&x6L6TJBBPEYE@4_k5^P<1j4@7B=n`U3|4>S6Heu$3Va@bd!-*pR{R!C$Yt#Py796)Cy5=+RT#ekrl$^)T)(H!Zd$|)~hx7m``-uE#00J>eHS7FsaV0^%p<FTcef*1gf=?!{sC^-+w$&l<UCH-{LL64n=6+#=jM*JSI8KUgw!EFT94s4IkN2+H8u9oHb)Gu)Rt(3p{=;}+0uqc@3}}UJ788(Flp@dwwqPVA6CLWW<y(wcOwev=gmt3c-q$ySAPxUV(^*+ebz4gHUdW_^2e`U3@3+1`X6K9`ftCG|EDXBOzy6bU541kyyheP}NXj8ea`Lzc&TCx_;!xZn%N;Q@7+ddDZa?&}uqSw78@QCPMLqums~8^5im2c44`4^R)Tej4Vr=n(7x1#|doWN;R}-&Ww2r;<38HP{eu<~m#R1m7;|!Z1>Fy-~U4_S2=-9!wULLf(@nb;|aDMcJPypBw5BNR^OV<NAw?ew3J4WiMJ*4ad*)~say%wDNI3#CqOW4Xf;QucJM(tb7G7bMNB|^XpaF%bGYj1prsD1-v`L$A`$_7Ghs(M)bK9#rtE$mP%7@546<O^J4k3vqvFbkRvpwiDWYX<JAvl61DKU**G0dfiP{b(_Z47D~|H_y`^ss`V9qRgz0M^va1=fMPG@Rc+V;Z{Zu-YN4T(wEmGog@-D$Gj;bgY6_yFvH{-d`)3IV}aCKjrJS?M>WU31f?lYX*Q0<xvJPb*G7OUah!3of6qrAC<6=QlQG*}lK9X#P~enhRSd6-8)@N^w>M=v_kaNQ1x)`~q98)2apjaofTz=TJXMN~53X_WW^wY;DanBIx#G`ZxQ!=!)O7MU3|5|$FYY{*jG60e?M6DIvB^Xg5Qc6R7o^7ACavIV7DH)T=&1QcA;YV)Ye`K#y!BaRvvVs}O%AAaAh#bu(Gq#_0U?=&pyX;fA3SWrt-T732Oa+ew9&QRLTrb4W|>fP-v!U}Pkl`)YKxxPOAM4{N!d`Q9RX}QXPZz_6aCXIMYD@3nlzrLzIvx>wo}*@)M+&){Q;eej8rFZ)>r1AUzDUH$y_ZljV1)eh2{)snh_g!-nTJDU^57Oww=r0V=i6z7@RmNSG0EwwpURiS|ZUsx3pfHx+x&seyCMQOf|vE5J<Qf%2lkwAYD@qnp)C180`S{$fw~v&eKP-Yp-T+Wlc~cdCzkZ2_KkZ1YNqNf!O_Rc^QjOZ_*P6tZ16a4GUKVLY3pIeSa}VhE=*mJVAQS9>1mk%7RiwtJLWa=nfKpwis9T66~$|WzWtfnfMTXg_LfPUChK7AlcHjIG~I#lE9aAPyNDN!&&K`2bpU{9P|i?vX=HdVN8^)A~Y;bo^)r8BpbGNi(%L$L=-<*Rh^51_j*Q%UfH9?Nk3j6<6Fm7XOj#!3!MB@tw8vn&O4uoCf)WrDhiyWdy=9-s0|keE@KNT#95k{KSQlv`kFNu&>72x|M|P_Y^c(R-9JJ#1Uw1{CMq95%_<12Z|mF!qdC~eNY{UdT$ON~y&BEzgUO{#cYE8-_&u&>bZ=1E_dL!JAs$LO{kI+XI-vp4d45=Kug4~IQum(5I!ked=EeE;yC!D~Hc#+%;EF;?j@i)K2y@GT(PhppNr{>o;FYEJ`U#R%!mr|r+=E1Is&AEOO{V(nWSq`nRItvkbQKNqwTqO(B@jVq$N@wP=ywpT>o}dMy4h~{eabC`ZtdM;FXp;~R7hZN&Z4G(52|S9sZ+6A#)LFkJ$JBODw9}*X#Cq~k54mt9jy)ueis=~EdNlwIV4BA9nHow=LyEkR1Mk^WK(3C+ktMQA6Kz%9@UU597Yl7fDE-B7WVNWXN|Q|icpo|l)cL)|6c0S()I#5?hy^uW?%Sy{(8<0c3)&|ytR!hq}$C#+aaF(e9q8=G}CPl;kLS?xipHL8vpYOaN+e59{4g+%o?>RrWib{GQXIhvvfbb3eYF*d^CTE$Ppz{|KSH)MPaCrOY`P7K-Tq7A+VKwt3iXarCVH<hg#7J0J{|Hl>QWUxN)_|bTCO$`<=Ws`_uN*buL3?xamICh@if)cbipzrmD*I&%?7S`h;RK7V~rTlcB6Cr;grK9AqAC98(ulFKsC-m<$g}8XkNCTo-VARu^=;GIL3d>nkGd7$>NV5yI9<(_QrPU5OJWwJx#9q#&vL8AB{#@nb|o<TcwnjAsrLdqVBIq<hr<QM*eHkl|G1rF#+PuxQ#naSh5XG*>|?AGI0zJ}7HqJC*e{Q*$c6R?_(Hh>7O4@ahnD?@To8i@AeY_6U$GERsN%%ho4aw&#OFL^cm|YW<U(@{b-|yHhWPJ|-tK1USu3Q7RA-4~k;asb`48W_7Z?f};q%iqRjEdh>0=1T+joD2fxc?2k`6A$)6^vL_Yc^o-LDq1V;V$l$>E`O3%=fS>V3Z~CV&KtlARwCyOHD;y5hv?}BPMLNX==y>>+O%#7(!Q<nRoH<l0jFkLj3eu#41zuNG4}dmiGJA>`H9rUz5Jbf`uQZ$rw5#dL(y#ZMpEpG7g4z`<&=&RABJc4|31<lL3<4U1qDr_vpS}c+^{-fBI%x(D6&O3Gui0mRT5i*j!$~K~e<g3!M2!A*%_~1@!S?$Ez_*|#BqLa}ij<*o-)Fyw!r?{{hl{JH8_wZ}D<}-KgQ)(-RPTeWvf0yunOfU0TNDi<%n8i!(?^}H7+~9G;B5-gI60)b?i~dv;f#1$Lp;{oAXVjSXBsc0hr*;v*KguFyGqM<TZe)`WtLC+c<so0aL$2Z67PCwwLZ?&DL_=${<g94<wy((1r<u!5NT*av}w&WJ`$ZEr`|2TcI4u`>Df5^)=?d=a7XUokiV5W@ms;LIM0wUAce9NtQ<~UmL%A;qqn2uj#Mg(Zc?a9p*$p$w_@+ZIgD+N**`)#VX1;);CozJ1DGhs8+XYl_uB82@A&8lk(<9!@un5(P^zQARO{sVvxTTm<bWOT2CYKk!jgi(3yY3Jp9&OW*S4`F2Z;8OW#};4vjy&8)L{i!8)f0X!c|L1S|3lpH9|X{SXEp<;7DkKSj|dg(XNb`1%e}UB9yIprTABse;5j<n6U!vX~R+E8o4J~33eM2hWjfn;58XH)j^ymBZK0(?}Q9hR<UH?z^R@LK1C?X;v?Ep;2S-#0e<2SE_=}*k&N%}-N?TU!iC^E{P8qVTxuqs@Ri3<l#DFk+EPbM>MTY!U>I>q-u@6#RJFGZ9^>Oj%w47DOd)nYtOkonZ|8<EyJrZqxl>#3R_Sl$x^un<7X;54gh;kqueUVu6tXm7zx&70@GE=zTx3T+!=XE?k0_peq)^GSqbHdxzKy*0Ek$iGZXq%WU06BDmP$8)B-Ws@jiPJ3!P5C`FVN$r(OL+Ud%K+Pjl4pG-2X@kdb#D7@J32rHrC$PeVASd>1CTp&>Vib1ME~G<0+D3C>7stQ&&q{s5nWmNC>S#iW7TDN8wE<c^iNwJ<sLHr%N*1cV_B3@uTU5#Kx4Z96+Euh!YBAPTKaAt&eeQ3f2|V0{@qX^>j@<uXr7Hw1ioo5k0<b5`BEF0GFDI56zM$Ik)W4Irh7%99AfFWE56o+ryK-b4b@j#LT|aMzsjF$|vg)OZHeM@p}dMZ}Ildcw%^Kt0N@kl#vaKEe{<3!8$T<peY&Cu>+fICIfO&Db*tnh8S|ffli)dvOTkG&G-Vmcm}k0G0&bT0rDp~HM!_+KLp%Y%R_fo5q;#XFb0obm2${Ev#W;wym{q2b=;ffrKVefqrAl8OMrq15_V2iRQbI#dNWY_xn?9y#&2Css4LN7e{#C*ct7kAUbUUqmTf%Dr!a;bb2Gjc)5`^xOlb&Z*lrT1{E|X`oJ8VBx`o5ofcV_MzVP1zL$;hb8$&i;PxAJ|Bn<9F{+c=OG{=khP=d3N0~rce=N^1mEoT)XHNO)OXl+&>%GJSu`Q3#uLT+UB#hD2BifSg+Yuo)$rR=zbDfrd>Z=FJ<d_q%h%S{;w!RcvhSrrG%FP*kR5kp`YrX5)Lks={t;Zv!dcr&z$yF7GstTSs}d@FFmmR~SmWc9;0$5jmd#r{Sw@}0W6S7s+XXuj#~e-ojS5p3jHE3VasUmzTS0d<Q`?omYbp}Dx^GSYAwc(-5h?JvPY)mX5u=*mEh<B(`l{dLYNEJIpmX<6;FFcVyLwBe>?|46Z82O&u;hSm}7r(~~p6!E{fpPwA~=;T-FW+5(b%y*;X%AxL*87UEloL~DK!CiDDKof(M#FO|@*sq}+2p}d>hvKIn1vVSSu+8&ni3X%l{n|*Cl?Rhf(qt9M3%Uz%#Wwp!l16K_oi789@u9Uh5PlDs%W0cyk#6gCg-f%_bGsla|MGs5FmvI_MWlk(WiCoQ+M0Fq4lIZ?Jd2ZK0!?K>s!0#fKqls$w$>B$4h3eF&sCmdS4V+q@$gn>wtG4m?7>o)T{~iSd@@{smkUgr849#Uw4<QDyI|Ux)j={)n~l!sXOlmn%{>B>=Ob~RE@B=)c|hjUh9c!I15`+bEOR}W=@|G0OZXDRW;GVpP}aCrwV<K-<fx-gcZZB^g*z}PMxrj6G3dH@`vQo<QGqCfX9OMn4=z!XfTrE{H3XjPzn)=bfCvGnYLQxlchQ97RxK2^zxnnj#CEqiok3Gk&A=(*(bZZNl{Vx<H0<Oms!4pqTIGTGA>Z3KWnh4WV2t??JvJC!ZYt1ZDUpq;ePM-y)My8@IOWQykI(Y&6>_Sy<Y-hDK891OILp10_|O;~sVlKfhZ<Wj<~Egx#j2TR<jxDdQaOP`5L{Y;13MpT0EUCXVx5sD#u!_ib$F$@33F-Ak|B5|f0au|A!iqn3|Rzc3UyUktnh5q`Z9}F^>wFUPcH<35{K#+K(AceK$uH3X}~?5B&LrReaDMh^xOQ*$sIyUUb8itd9qWi;TP614T?8k&o6ylsXE)0s!Hws@l8}8FyP1yjJ?5S?h91I8v6eUyj@eAEMl3$5`9*b?$o&U`<WKMsVO9GgbE|bC%3VJu1ya#_a#+Hi*m#V3c<)^CGyfZ;S5|GB}x~1%X>MQQapg8<c`6n1r@<1nDcT?a?jD(WCqUJg-{gN=A+Q4{|0p!Iq@TDP7KQJMpEF6ASN%C)9aHB&QjiKO!?JltwrpWDsYJmV=EAlV@BzySq2Q-`JV`b%Jo@}rjhbI!HWuX{f_4I0OsMsCMh+X7a;V!-$+8ObKz$o0`#(+_1SYUD<E7Vej=8Ynu9x^vH4cT_uq?n@~TntuGWfz`mCO8Xw3wq+dMxD1UT+?C`W{fq05spTRT%UCe3ywjoiO=qUC|Ha$_-czYPobl6oHjchY5Ps$yAFBPU%VNWPhg%ZmONV823oSZ%M$=k7t|TQg8fGD9&?rjF<oQs*W$4~Cray{d8u$vC<YdEEL1nmdVTujd(flSxG4p(Gv#X3c}O3U-)FlO~6ME-I4yw^&+}Xm39hS9vkj9DAk8zsf)aF;-6Ssui}8C}*2twxuwMEMa{%2`OT*2Vv2E$I%H4hvy0H3KxT8hycC+n(h3z5(C1Wfx4hkOHw!18&DVJM5wb5ae(;u8Y-Mg^U;&Qr;d$$h;eL;gz@hLqs@%&F|y8cDn<PRL>)!NCSgP?;BS^T*w3^zRhaIm&!hD0R?aF<+7>|Ug=r`j*r_S1eogS>KLKV*+M1hkYs2FKf45sbIuFid8VWY4mrMEDwR-}^KUZ5VQ_|98<YOsgJ;$HaL>7nzMkPNXayMT!t>NwD43ERITZo6v*Y1TFK`y@ny7kgIp!;!rn$i{GE=)!bYLFv}Jb|M}Fh~+d0oF7w*)Yx$CM$O~jFM5xJ?+jm&Pks?@O>9W5RE5gbRdGnPnEwI=jV}E3QwF?tUBG-m178^Aj1F6#U`GH?2nc)Q??Jmx0D4Sih&yxbXoQySt1x0(Q#&mIa}>Vq_Iw<)`5(`{rN=5e-|90cF2}&C1BG%a)68b>?zsNL@jm}FF&|D%r?9d{kU{LRg>GD5Fy>)35TTb*iJ6ZFWzgrflg>VJ769J@G^S!K}HquDFx2*rs`Om$Uzw#(q*q_ygUDVbZ-p`u}%(Vm8;jV(M*c*k|*ZQ)T0B06Rb!=3Uc2k1wiQ8w|qu3u^}nYs*-8&XW8%b{q6+~ld;`#>Ddn!Xar6wjm*oO<?H_nr+PJcrz{gFAxv*D?m&Kx7o~w5b=Ow)0ZF}6M2Gk%p<8OG7L5U!a1;ftcfe4X@K8icK;{t`Tn4-o-Yy+0Z&wxoA-H)nw)>~eglfe$S!AxX#N+2&ol2cBZ+t>K4NSu|L@wH~670%l;~gerC!foDYW17hR(C_($|T^s6lUMJe-6a{UsxV2-JEj}l$RIW<NR>N6-DBdVC0+p2rIRdwrTjG>YPZpU^dWI(f@cQdCGfLl+;?*EaI(y-8m%&;zS%CD&8zajyKD4Ln;GdIQl}Rc~QU}R%spNgSfVU%BNP-+{AK)N{J-JB!!H8S#A42lj_GI#GYMLG%#q*NeDfzAzpO@O4DBYz=o-;YD2mR7k<FNs?MsjIPb(osy7!(jH^!LezISny=_Q8L3X6r14!(25^J0!-D`feU>Sl|v6=!Ng1lF{JD_OY5tTscc#6|2a+gZMv8d+n{Hlyc6q^jkKms>Yo8v@wmWj;Gn81(ApnyOaq1Y-f>Fp}%M2V`OR)De{$s~HzVO$cug8sBjg~+bOY1{GGBaf-Z=eV>oJql`qv7^e6R?(l8q=OK+FBk?=bW0)hCU0%n$4|?@yRx0GX>6EAj=eHNY0>kYoh&t>bB?=4OaUTRx~%4AQuEJrieV7{w}DLJ;Ih@#TDmaIa(V=0$j(=G!yzFYYT-<VM|TTi*$`&{JKSx?CDHYmz#f$UkAjVqJN1|%R38AS%!+s4r~{xw>`t~H3L4C-V&JR<Z?J3{#ALL9p2(~z_wj-((4b(uh6>e&9G(sIgapeHhqG;7Nano(Fl;hhKEg~j!Ma=K(0ztbq{@f=<9Kb_swd`l15kVk3+EKKpGHw1riFIGd_>1YX~Yn-V;_7+@Ei8x8-HkLu*06+570TJfU!<Zt+4x0iKW<ELJk{P;tK}W;_a@5*>hqm1wPu$+7ya0*$!#jr_DHUk7tQzfCs!7t!CvoWb1FIvgaVZZiyWOW~k#p^1#7eJs{0No(XPe@CvnmCbZR@=YBsEXyZ5?@-xw&5-FFXx#U=aK5<oedS@4<2C{~eLZ&=S=j_rk0CKa~Z!x5bxYA6B6PvQ|?&;-Qw*)uvM4S8N6b*PvBAd(o?dd~HbT2lHn{6u4)x_4RMy{V0p&|S)P+Z*p+>YJp$f<9FVv(%qj#j%h=>pG<43VPGrB8u06R_735I{bbkyUdqv5W)6<-*mmqY)C4C+zTKuohBy`v=3WIO8rg?oM+Q8sCh!`6X|2dQxBvaNc`rtkF=yl9D6~&DZRb#e#W=YJ4U=Z7^kRvn~j`9thT3o<y0dBWmxL&*p{ZEBM=!Yf-ghuxej(>qxeN7n%I9Da+b6lp4DYtQ-42d!BkgFU6fC8bSs}LwrTx6cWI4Mt%*9lZH|RKz3x6lQLtpSpFb9T}~K>`Nn@SO+7k-^%Ie_|6-|~sU&e85;_^no4Wrj$!r2SUzBs`#hIOVX03H(CTnSQ^FayjfnJ9^mF}X~Gar47kx{i_mu6_O>BZGP&`GfJ9hmf!ehQ)*E~{C1nVTT!ou1$`wVGEw&&+#=EJlM-hbkkV1-s+aJbIj7FzG?M?qL&)oHmO#{T>(WH)J<`4ooSl-^hmws?C^+qWWV?pQ+j^;7WIO@+k`nOP`%j{wq`HoDz)w=&jhp?7KaHR5F(7=P9HY3$QEX$(`t7Yz}t;U9B}BYPM9NYuetW+$bs^OC**(pAMUN5SdD1T?K2WiXrynYt|;g4y+Pc9iy-&FGZ&gJ5L5&4;&Pl8`ApQKc(Jc1vkcmN{nb(G4}|EXmNW+5|I_M3*Z4ztW-i1%!$<VPzi-q#Ba8bQyNg2j;v{58E=dLhFg=2F=JLkb<DRwIhNuc-ncn|`6kizOj3@#0A~+L4~U*4f(rMagKaiDx$flc7V{hrfS>)M;U7W1!kh9&Ouj1Gj#b1sEPcr0%D$DA$uTps5`*l~^sMJY1{U$H8jn^VcJ_yh?9%vY0_sVf4b4w)=E*G;y~XG;_0;O<xx)AzVzB>A-J(xbSB{Vf)x;?lwi8kz4a!P}=xeuK0=a+5No(m-2^f1BEP&W}`=+(yWbxbq&Z7U+Q^m1(5@V2b4mQL0h`FAE)Vf%=ND$Z(-lz4<$*eO`ghGM|0Jw1<!Zkce!)2osp1b1d%g}sCz&o;nSW{=(ff*B?g2$Yfg)slzZE1B|Qfh~b)LslObO*+#JO5<X)$7tM3V+`CZlfBU;?&g!8Tmr(p7jCv>J!)L)8No)OsRw2)6!8J#Tt$*8Q5Bb`Ln-Nu7urC@Eijz)2bf(rxc~z9raH5Q#}2<BfM**r7NsWihF5s9WBq%x=%?V|M)vEIYq|ku6~e4Nx=Hfz`&J=F2UR(#hbs^QAW|LKLPD2paUMhHW)z6@fc8Jc;QllhT6-TZdOS3yU9tT-BGsq;A>vxb!+k#GOSiqIBu+;lM0N9Qe}z5P-`#@?)0l5``%FzLdQC3rD6MbK?jcG@WoU}Lm3kvBk}wk?vM(EYkZO(8y{CO<!~GZ0R9G%ssoRhyMae08Kak|6FSEYH$h`^bwFAY@+v3!hIb1{>7U{RI3~Juhtt_eR~DmV%6_xwJH!Ug$K(Mc7B83*>c6;VC7Owqxgt><5qA}QvhajcLf-10OBdL|4R#|Z7xhtrLF_@noqWUEuj>jRM(@NTD=3o~QR}#1Qg@-G>@dn-?9GF3P;uthFL+_m8;Hq@KUuO`cL|iZBc*`?Mc{yX^8WKJ-LBc9R~l;n%qs$Llu+7laH&?ohrjLnX!Zt*8Xhc79x^;eFPc~zE3XL!H_fUhlAER*-&nT-*p&r5PGJD>J+h`^imJ*|BvjeZOD`TFTiC1)m~F%kTf~pLu!SJ{%WFWK%$txY%6fnt=!g~|%*{Yp>mY|YYrlSH*qasVZC-o-<Lc{DpvA>KbPOGH$>Lmc&nNjRmcu*GgDuLjdkp<olg4d&Bn+^>yO4l<FvNe37EE~vBWY>eIA!fcJc4%a{Ph7*_-g_^%f2P9v7X!vXwUvID|`qd#Gy{RU>inT;_xmYjL-;Gcj^EB<-P|*GupyqgM|$TT~P$TT#$e_84_6*i;^0`kJYb1B0JhFf^=Xg_*7I$C56(<IebjYJ8GTa34nXGo4?|ycgk`rZSXb6NW16RL<!i(;!(s<s4#aBoV}!<zgIs^UHo9WP=z7x6jb3QQYdQ3i?oxg4IyC?!%+xO{a*4nnDII$*xD;f0Du%$hmZ^QhBer;`pwj}Cn0hg4h#8W@EzN;k+GI8dkn;1SSml4dU&kDyT;6ajGVH!;-8&l!<Rpx!uxP+^X)Iy%UL+7MZBzb&T0<8|0dBt3<vioDJ*xJ++5YD=LV-~@H!DeFmJ9Ok_{K(qO4-U2sW^UA$L7-<5S2!7#YIdW+PhM7aBZ|Or{@q<~r8+*DM=8tUA0<M;uO+u~5f7d_AjNsj3=qhmA;?O-EV8`zk*SDOT<WOUXZ1-aq9s9gPUvV}Y3A$_K6V!1o}m9Hbk$ub?IB=HZsBfc!P(rTRy<0?f7a=;-K(@0B-^#vH^$dJ_@r5Xn~%&7OqE$Etz#r+sD3W7q5(-ZtVkcH-&`L(8uw5LLL7sWq=s{Sges`QiTjU}5Og+}Nff<}h-w#14=Zx#!7Pxy_&BvM1epj8;{5il8-;H`+1t`{f*4a<DaPH?n|+B^ve|OO7(Z4j}}^s)Qtgcuixnk=lfqq9{P4<%D9rnC_tCJ+1(kn1a^mwP}^#<9=re%mfG;YoQ}%TvPYgUGE{f@9idJ&9d$4KMyzf%D00c)Ne<BS`aoQPs*(Csb5I1>r9UR&X#Qr7rTK<D!3JlMdy*_8-xL%QBZMvf?;Ay2-{fM+IkYvY|_sqdZJ{__xru%cQ1!GK%%HIlhYe*j*56#lEfbn+YV)ZS!+#<C9z}j?9}g-l(6J6LS+~r^M|$2UsV3{j5jejr4B4e`WbArcu^C-b6t(hgy9;*pj}A4EkQ<s48VLE6HE!)jy3LEVU9j-7EC0{-@J23w60UCT@?XYbFo}Jm}blv$%)*RxJy&&kW`gt+?Gl5!DkC&(mP?vFdFQIC_?y5`52?A42b0@rOLTC^s2kJ*RABmqP~QYcz#{6ib|Venh(CH7IUQ%`oVQLu+Mzywb8CiewwZ-lcm!W;M!(T{eRTM!V?+P!&uPP(5HDo=z|YyoHZ^U(ZC0UVmV@iU5osv#-|EA?9oWWsKSI`($Pp0HHBt@{S#x}ODd`kjUV|({E0>9^#J?K-PC6$==B9Tcp>4#;^VGlrM=mhd4K_4FCEf^NZpu2+1A-3{TTFWQ>r6wDSmEsvv|b6VuK-JnRC<+zg0Lw+@S;?bSc67c-bK%zm|Sz{qO6?X#5)J>udl{0<AZ!R1ktAwH%aAv{?Lo+P9HZU;lo)g?r}cE+A2!`=b|{7ZkoE0I9lYb)ZMswyFi#EsgqUqB0$wIaY&r|B!L0Ke^6%UO3}7NEFH{lO0^OH}m>;eJoMj@_h_iyrvacGm<wzXdp;rATrv6k#4$(+y5}XCjrw5!HfSY4X4)#{RFaBpg?(kht9dMJ2ObuNTnojOrbpLFx42F3Xr4>ECF$TjK)(3B<-ucfn3m5uYdbXFX>(;6OPr8l_#DJ&zgPgGE2CuJ@IE)$h0IqHdxn3`b4aDSeEPE$xkBSUX6CQ5(wOgi$h_=_&mBaczH}t9xf8Ea+ViOe`drq(kpz{?6|FSWl2wLfGV`!*KAydN%bX=<T!v*nCJdFLvsZ@D-r-4!d}JiB;euuCS9=4<_4zYZSj>>0Lb2F)7$FyGuce&&{2*Fp%nh4Ket>?Rq*;KpIjRs7VoF4R)_p*2x@X>VTz5al8shKJ28b1fta_~UJcnNHY#9D8x>+v4%t|g2w<@3(=S$KH;$W`_%}0)<KJ%0*(IfN^PhSQWl+%CUO8DP;tnfe-3GvB{HMjcgwF=hvA&Seb^_u8eu%Se6Ca*xHzZl(67b<ymF7#s$>qTS9Or2B`!ZOT_WKtl08)Hg=zq{S#2xiKmf^yF;ZC|xs&K-5FYG2Dcy%^$E4I;2ISdvn)yE?b*LQ$=HmF#uug}(ZdeBO;5UQ8x9gKjySSl|C06`$9EkRadM+L$~0@{1n$Gio{p}&WA@Vp;5$iAut5Pa*Oz)#t8y&0jR`?*|-GNx`Vv*Sd11~bBkP%mHGhYh+I;?T<B9id6xa^~`3+8-?9G78@(JM&{>4Bi-Vrwj^vkyvcJI06U9!UwUZ1eab`n=sEZYd<?#u(DXYR!2IH?IDaD5vmcL7d3a?El>?CbH+sc9p&^yjHe8|`XH}iAvJyIlbzt##4s1$0)6n$(DlK-_-F`e^;=pRch)_O5*J&>bz>bKGIvL6GKu$7w2f^8q0$doBd(0^L~Q*WI&oCMS)2$DK$fKf!@(exNqbPMEfpP$M!+h8C1!;6<?zmgNh_w=i4AP%;g{hcxB>z#M}UJ+KnhAX;Ua#bVnO2g`PGqMjoypzynY1M1E9z8+5HiM^+MvQy{b1+#M#Mi-Ng`?(c=fw-L_70cf@`lvO%OByO@J3sPvvkxK>L?R}69Llx$_#DF={8jGc$mAX?lJo{k~cDKHG0H>YEjjJ+$`5n$1|1F*U>?wu=P-w&5j=C7!YZwj6E#PKKa-hWr&KxtXJUwKB=(_W5cTJ~Np5KLJ+q=!G5C!Q@Dm91S)UD$;f0obPrfQEd+OLsIFdFs|;Y%W6IK|tBijS=D^>4P2uNh)m7M0es^c<FvgOA$(+`}a#)D6J~n<r4$YzUSy5Nx;6T==qi3vPcGJq99md@r0>kM6fF=LlzjC7x={jAFNeEPYS_I&eo1H_Q&(Zu35DmQ>uk>Q_DY54t;oE;6JO13{ie;26iOBRVwjARU~+N;^e6iD;`*E4<Afyc|fYQViwLj^$Bzdw!+ys!^fy*efksL8R($GjZls$qG=mSuq-14a&ZACqy=ngu&HLL<b<vT*aC({8O#UDIEh8T*;y=bbltw=h4Ds;Poc9=V8@8BBG;@qXl~@(>mUv?Zr9wV$Jf;}g5MS*vFlPG04>G^<LmwwF-bWd0C<90J~;-!ir;GD2IwP8LkalZ&*JJ@HkX$Jb*1&%3#i>ybfLF0CjT!q&eG}4Wa*c=ca8tFqP-me6q%$#X*%<D@}N}OzCT({OxzWv$(hPvviF0RcTAkn0(lpjcEL&Vil2{gs4)l1+nKBSEE7kpt8%1WzB}gDeb9~b4QyFp|7*)CmLKHY>&79BUN-e&qEy(2r39jSFr#-qHTGI16BJnt_XbRJL>Y0*235Et<T%=Kdjr29FGa*d98w-0UY>-^DTVC2BNRZWH-+H7#Gi56;V`;0#yo7Nr5$6?A@gNdCSfL`48Jvj&}|ssF^tNDH94uYs~PK$Br`*GW>8Kx29&J{7qpz0d!pVy*P$R1@k)B%sc^Nnv{EWS6xq(3F{bK?PEbft)yJFK)ayTL9PH&*QWVZ%-Q|F(Z?6-(UMmGC@;?huligKOHnlVmc+CP2OcREm><|I&d<n0(e}%A!EC^}5d^Jlmace?lwGDmRUG(89uC|`6aT`#k?cUW=7Mlc|#ASkZ)uKX#T8jE1X|ebLoj}EC9b4H*Ip<cQhS(vG!I@VdqQ<<M#?l1d!Vf|WpX1&b_wbsLJV#9rdM3r7xuBj^g=!c*>N+AxXUT_gkOy|u5e28VZj2~xI&3-j6*=gyJV4RW>s3`oy0nw=cU}!-Qn%2%trJr>xLgNZ9?$M;H=?Wtf;Gb9VeUQJTjjUgYoRk@40FrLL!@Ofnj4TEqZTy_I%K`blOvsh^4pkHTwI#IBwjPs&^ug2n=@>zt0X^MBBrenQ|o6*(t#$Ex^{%M0uGsG!4nHpva;uOR7&EcSVD@itpug`n^^37FvhJr3YWy`t*)W}H)eQNNTDE(F)PwO2?z{b9jrC@87hPV9w#{hzo(uRi^{7VNCW4gyMF4GMdNI}jE1s<=Uo<ezbyhz9t>+@h0!>qAQSE*RGyquc#|RjWni><vg40t=>cXWqu|W<gW&Z#BUWAjNV@{AQ|W!rq(MCvvlZ=kt!0w}n<BN<z@%Z-IV3!cf$h&zTR>^~iSjg-{YluDs}wa#Lv0AW2Ie&uT-)>K|MDO>MX=-uX-$+^5!f3bZypn{|M?KKxc*56h4N5+35dtRcPyErIE+Ts??A!C&?FeF<w4(#u<G1R@haVi-&7Sk6GY0uD?Zy~dq5d(+i=3bL!v?2wD;y4RDffpy=9XI9BY^=##r2ETMl9gRSgtDckN((E1&J3_!ftemx3T7SV3YG@TYxo7*G%CB%lT*I*MU+A0=&OqD(Jk#$coxe5vZqv6A4r|E*N#veNNN4_>JXQvk=8k_r>%IcN)ZQa^J`wF2adHuIPXTjUwolGrPvvb#Wf1E%5qHKpwLd9;^scBEupZ|(MJ;4p4&<`ncfP`|~5F1Nm+vPf_X^QVzf^-8XIgOen5?3AK`-w*ujyT<-XI}UGZ9y(-6Q<E2VkgP2hP@vUrB>A;$Tz>gaxNTSlzN)#wf#V9u^*Vi1BS_k@#>NWMHxJjEb>SsOoB@=YV_DRDoC_90m_i-jEEOWg*9%dGvj3<L>xK{dAc#aisokIY94xoCNNs@+%i@6##~6gHE>tE5@5O31WSl6S<gEqsoy2Bux8ot1dkrBMy}ABn$Y+->rSoRMy0Gs;m-Q)mM4k^9fVCr~Lm~mds}^J7$y)RnE?VN6?Xt9;3iPq$Rhkb2yf!7rWKjmHF1bRFKI&Fei?mue&^qCS{qRdlb-Tk+8!h!mg@^Y-7wG%2s@f^fFb+Kq<n%BheWBCpcD!**?_tYh8vOHGoFZschAG*2mJA%<-$+p1-2&>k#S#NU2hL>@t3d4dL5z&7>pcg<;H1G_g&t_QQ2-yD?lcYc$EW2x&ggOE({^M@Ir*r+`=0Fcl9VXj)dx3N>f%=Dsaft86X7@lIgqdzlx5fQISd0SEo@o@VyXi~=bheF_yVIDR;UkzGn&Zq2e@->*!jm>uK}sEfUP*wYe6btvLofAt!%09b!t6KTa5k%ky?9><{cM2KwHiA%#Y0!SQZ%`vDZ+#)E?pA$9W?b@uzWb6JTKUR4qH^Arr&TPZ{~^>Kr!6!u>yXP$k-=)5SopM4<3C{!6DMQ`gd8zZd42f!T;SuPoeMV9SZ7-Mb~VxsdO%(1N`aG@!7^w);FEv?PF1xwiFZo!jMp0adjk&p3@xu9(7bdpq4W@6jTdo7L4EiADWbq<*}_04lJ=g_aA6UX!W)WVoe<YwbTz>$_u=-Yj61LcM~>b3$8`T4RabS)e$mROfQHS{*;HAk^BHgC4)XRh$kZOZ_b*ebx?P$BNU~Ne$KgUrNQExoh1Jg>HUNT*Mfp;HZ^h0-K!G!cF2VtDFBafd`56rg|nheqQRY{)jLjY43@ShT@E*(-at?H_{&)Bge1YBU}I08SFNR-GH)SvwQItXOmWJL}}seK2(@%oRZ@+-Dq#-a2wm0ZOH4J+iRSk?=NVz%+<W$Y_-tYbpT|{p3*)NF-0aK*lVhKKC3WWyBm|(WZV*dWxG(!)c(N_r|AoHyID%D24SpU9GEMR<e&jIr?N~6Aqd=qY-QZFGvAb%)xw^==)W0<4gB=mHBEe(R=+seWv*NdcLW7-Sl;y%5muqQWu&Ts(V!&S&{Uegn;$a>1EIFm3(C+A9t+`j-GN(k_BfwdW_dq}rBtKiCme_V5EpE_v0Rj<{uTpZbv=)>#c->K182&l1^LZ$YK8oyf;IX05!WmbNKDsNRAXOM!{{f>*i)sMy-18pPA~y0X#88rSH?1>c88t9jhGuEAc%3!@dZ1q6wJ(w*}S^zSdLNQ-nZwd<=O^%*wv6YjQTrWV)dX6kKhm=PZJZrnan>RL}YTa)tz}*@3fTFK=P)>#=30%Ok1SUgoaT({W`~X^E%{bUZ>xNSA_TQO^|cePh8ca4-|(`BJ*9FQ(8P6ppj`cdQAk@1CL?58=mb+QVpp9M8Po;v^n(z6DkcBg=)3yw&aUy_<kJpQlsnjhbc2wqoxj+`%P*N3tCQs<AyV(PlpK7_m*^SWj?FJ9W`Jzc{?ohB)q{!fYFN;W8H7S-WlK#;<kVq#F+m5)8P#7g;6L4z0+KSCLERWps(`>@uRlv>xhr4v~DT)xX}_tD6jmnaBZiLUE9Q(&<}8N8TJJbVsK4SBpOJKo>FIiZhJK_pEPD8wf9Zo&aDik=Yl~`1NIJc6awdU<bSS_y<uU-L}P&W(HY0zWi-!Q^WpGE;%##;Ie_jJ{Tp_MU+JuQUdaA~+;v^xxzQ3jPS!{oB44?>sB-O?YI4L^FhWy98GS8K;|Tg{NlAqf(C4~{$VZ~#B=8ObjSw}GAkssp<+_!I_iF2DF;F3jsu>W^h<!-W)3RS1M0<6`&Or%*8gbI-_WT$m5EG@qu)f--CXl0piQ(GdzeYwh?aZ~C0XXFm6Aplg*Uc9I9437%=fE(S_V_`n8CG2Hd?ch7J14)iD1}4f5mZb{+PRE5om=!=>G+1?C_N8Q8>hx)%$-O&Ob)`VRAdDErs&ShN-)wrXiUQYDR5v=H|EMqUYv3D%?QsAd9(ycca_}*1>(O-8x<R6co-KD8gkcuZ|mT)#j5^WmwhO#f2aX~==g;~;r9?YjDArshC2XYFSeF9Y|<l8bolcu6o+xBuxP>%oucn&IvbVmYa43wQ}Q(Gx1r4-@1!S(*$ytBE@KiqDunyn^mMO_HSM?7gv*VQP$}*t5W-=x1gSlwZSg>y!}4zXD+h!?EiS5{7TbxnpTgEGIpxMrxHu>Zb1S%yfPyD!>zabT&b+Uv;u^!6B9?>*NZK6@*|(kBa_@CD<qYZQWlRe`pFV@v1R(I?4{ZTfp%KZ2hQ5r>mI)}Wo?PM1KT4v>xPN%T_~I0i@y^V&9!zQtvK<uonJo8vL(;PT(S%F|c(3zJB&1<-B3`o`%xmD5xjq)?u0acuuo@7dD7Hb`1MO<6a5i^@a0WPwxOMJErG`xHH8E}_9HG}GHWMtZ3yo!UYYRMBT3nEKgoGeMOkjbUl{nP!%#xzd*BN~G+KA>z`*Qj~@&~Ug`UgU!+Nq{VME6cermq!N5YoK}7GwVvj;uq|q$ctat5yY_L4^=Y5TuZ~J0=q;UKsiklPNSPAFS$pg_zYB^T@Y#*P;Hg-LKduYW9B*pET<1(6(&*gwUDBf$lzjWfqNFZ#p)&dCcUD66;evvsfFeWmTSBXy*TH8l&yZKEeNm1aJe*5GpoHoiV!tz3i0%NQgnWz3dsu-3M+_n$&-WDyM%Nm%rgV#!)oH$dk*c539MaBldW6i}}!I@K!uMj8sF{Z`fvZ>GV1EvuL1ef8=s3c>mm7hiBi*0g!|oeC!?#G&8oc|D3Y-`u-UBP45aVydzqb3y)~^@fG61?g1p^OP6$AQ*@I(*CDg=Ee>UvpPezGu${!_hUtt!Ne(U<ZJEMC0cG5f^?sU*&U;49X99aZl#x=b2~d!X)tpSBaA%bs3abhu5j+Lv!d{`vJoe~G(xA^7b|uY;rW^?ci^dSziNjo)$ndZw)qj?@SoB@<=o>4t8@80oWq~(0gjrZy3+T~7)oBGGuX=0X;Xegj)5PE<<=Kj0C=W%2OsEg|`Y}5RNnsfDEfLVFwHJqP*xOeh4=V+~swXp%zZMg*2g}|ejb;@}mlhTsHDvFU$kw3?RNIr^P*b6;5Jtc(9##e2F);|v4GU-Q%BnBAHnnZQ4AH!8+OaNMCB5HzrvP+i0~l5U;bsFuL`vEwi{WrEwf7U*#GXK!3iI#&sZVWz=+-aHPsMM)Pyeu`X(~I^#V}n_eq~j&%%{0Jj^bHqb@f!w&WP{WA`XS$t(6tl=k~0zxk*j4w{yT&u=(6n>ZS4``TfcJYpGG)2EkEAJ1e=v>9gC?s`ozw7Z)S18hZe^2{pW~V2gQ+nNJ3NwZlJ|F(A)^1E)x%2~{g>s9aIP!9oUtlz9@>MauWNb9(%~<-|R*JT6C|aHN_@_nRFPp064Oh2W0I&kl%X;7)RuZ-RDm@irMJRZ0`fvJh?8W%wE*1<rwrE!5u<oo+AuIx?AFIbx;N9QOhs*dM<&<YjmRMr1s#^^$i|sZpn2So(nra;0^Mc~NTu&W3hbQHu{XCVOHX4{SP0t2Hm^%%guXL0H@CMEpsqU+7;6`1!e22Fn1axs`%>52)wri6Y-V!~YOQ9TFhAFYJa*wC)qYEaZz?-RcU+<3O-Js$qt)_L*q4kJ%s+#&vn~WcFyn5U~ZSyoZ?3cNDxkTuyjHOa1Gce&&tWM3}U=nI}Y;#?uuydOi#f^n!2a{p2&AFL3owMXbquq$TXytjhvy4q6@n@j4$PPJ%4=>VDH1c`Zg{kZ)r%qpk2xCb+$H^R3r@<%2p-+PMq@Nt9|NSRfEaD~5a?tSs-o$XLIFb64*Qz(5e#^3{m+?NHrAe$QcoLkFFI-Zq~QZ>(_^%NLd@7xTAaDsb_>s3_5x8EK2SsH%p{dMJ4XKkA)SMZ3(+9x-Ot>=~-agYsumEPNkO(CUr~ilR4FLIECyQr_m&i{ubzfK9-?U7y8=-Y{D0MS}CG+Z8RQOi=rr7hiRk44nCIgvzZ$DAv|Cj6J34nXcL$`V#a(?%*0Cje(~;k_Y_9lv&jDjET+FXc@sg2?N<Mg61}?8Ki1gV6)cp9T|~H(wLz9sjNtLYJ=i=|7$EOFjFB6%8Y~`$+WUDY6_-_zBC4q!`9p@KwTn}R1PL6dhKIv*EZ|y!HF87w(KtN>Ix|`uVKhGL<_@`S1t<|>Z#!eB(4cWV|MCzUOmuoDEPpekoj**N_?)!Rv*ck>IB_$2L}mvTiv`Pf?d2m*-HaYm~i*cBo880wgyx)`6;|X0p>58GZ1+?06_NwZKHBI<B%{jNW+H4%v?k@Xe<z}tbdJaK<UPby`_{=%2XP8bo_>^s#XMmj{uYaivW{;Ps6&S;mk?nwY5klWOL_yuS4oq4DG~rDm5lpRO#GUYtRLH9kH7w5;wN)Z~JI0O)%@-%G`UZqddu!l1`~(-oH^_tWhVSe#z)k)4e1+Y5G*UJbmJhvcYR{%+)0trA|w0nI)r8#(u@vM=220<Ie^>nFe5UHLx5)PN<;l1K_^p4hkqBGIfJXYXTy1^$x6+7r|P6#46RHTE?Pk_Q@d`cA=~!^c^PCGD@|G@*Zp2mwlS)vU`E{lryWz4r$gav>h;pr&Kp8igafy&+HrOSX6Zj#rpZoDz%hj14y29x|=ARUoQ+clekDRQq^8gs@I2q=X{}AT4@<mwaC6Lks%Z6`d~1ETwr&gtX30#{}6RX(I0!vw&kDi2N&a>PB%JeercEg){0`S;=5gJWQ5H6DM>RE)6DpE_EP*WTWy(MIcsOGZc!o2KpyP#)7*sgUZk!HH8gx}(bDm81-p`2zw4RX*7|*9Fg>2Qlyko^%J{jDwcoJXT6fRR)&87MP$<yidbiD1+aMOP<HVOE%C$M_8O1s|Z_D+!1_&G;J_1$&6yu0`AK`h&xKLogxbW@%f0dtoYk6n-b+*RJ^O^$!!-inz;=BS462QV1%m(om0OGXtVIjc_=fpSDuRikq-G%eC^Odapn*!;Fi?eseL=)fKSxhTzQWvcHcRl+%ws))l)qiub)FkES$2<EgNbhu~V6E?~W#>9+O!#9f*WpnMk0_|5TXr>q0&^e$3=9Xwgz~{$GM56xfZ_+VfJ&50RYaDs6-qYB0SN{M2mk~C5C9+mj$YX0m@!7lh$yvt=by<Ll={Y3FA<VaZWqW{ZlxiqWzB2?tQJ+}@ymEf5GG2eO##PKN7}gJ-g{tgvFQyREhAzz4DR|Xb?k7QB30soHkd0wj}~ykm9T|!ki`OMvSh0(mk{ecD?)*+WxKW-jK!*ogTY*5TV;@n;YjjU>1<G7i_rqFQuN?Mn8qaQq@GzQf%OedEwHgsQa#L5m~68LS%H8Ev67UJX0JXdt3@fZ3MLZ5(v}Eerg)Cokcx_lD#Q+44j@ljAv1jeNV~DtXEN`jz;3ons0zR`m6c_`A<*Kk0p??v3N<WbIGt&5d;xDuJt#UPUECZlqdbSa=$}ItlvK0i%lA}t+Mkg+Fu0{0PH})I4vm}fXBEbvw7KiOpjbi(yjM&rCpm>p;qny<<vzjF5nSTJJk?6m>@a&}<^V3_wTflW#PnCah+|3`>W*G2N6?TUk64!aQe=`$VoZXN%1ZSefZqhjSOEzVr|#V`eE}r~oK^Z|(wz1ZVDH1vXBuR(3pQ(Zcw}E^uSF{!ah3u(eaVi$wIi6Ax1Rp*gdJXH?#lI5Y=7bI$^WQX+s}sK60w?Fd(O<6U{!j^1Wq2yOH=T9TK&*{#zvA8q&@s{+V&ZT+jds@&}}y2P>vAm;z|!<1U)w{X{y-wjl_5=OH-;Md`^sGH}WOT2*v{VC-%-oMIEplU^ej)2HUbUA;EQSpOG!s4)r!ow|})2<fz9WSqu`xl8tSlLrWX5C!rgkG*=|5<bja6JB-Xjk-d{S6tNbt5Jb;Ooo0ef3x>fh9nst2&67AcLx)+0=Na<hMR_WW%p7aiTE!i?#d~+zG)`?o^w+`cRBslD{14uF<=P9(%J?fXY&H}e`wZK@P>2E<;)MCHsk;$C62`J_;4qyw0anMO_P&PVdt7AXS@`zW6_2`S7khagb)4bPs@7Q}RIjsG9OE*)uk}EfwEMz7<6wBAIqife$;VcYXlY4*Q?;Ym`_;~ni$S1fCsOb*YnX@nbs%11LcA}{pZ#Y^Xgs^>pi;SYk=wLQy$j=FI~`}ipB{8Eya-IR9$!h<g}`p2)mZzqWM6apgVDzOJV-^ycefa;;bcRXKv_)U$ODqr3j&(EYm3SE1yAEIqPx!aoV3ANo_z0`81wUD<^V~nA)y|BU&_yVahKW21BD9<fneBp0@-WTwGdtq^7YdF*cHm+D>y}?sV%Fs&U>_#7Dvi`{UieU^GwZ}5bj>h7oYL>@UBP2s5dHOvN{xh&t0vsL}1&*4<IN4%~9{Q&93^C0qz4$V=gvR@VmCMu@pdJK<AL1fpr<xHIrhbFM}139(qW8Uvy}quc#h<^kF4Yq0y!G*u?ct1W2nK4M;Uv);P7)G7gpG_g)jogF7=-oRA~IHey3y1lUsSt07mI3hX^~Ag>=E2nJdUwVOKS#?mnfH05L!j~epbnr`h}SI3h_%)-FT^96V@4Izr8W^po7+zRwTY5P*M=^f&aIgx>9KXI5c+*=R)EZE)F<unKx_Ty&MKXp!I5}*QNnJ)I~rRW+LqgSdtsK~Q%R|_}Hn#~5w%lsLTy60%MQLf$4el;=w5_)Z5`tkaF#ZSEjDyfyYTLTVg6o`XEX`-j69Sz;!ysifhXj6Ej8hBP?_(sBi3>?vy<F4Wt9!<fn9z%A3)cp<>eTZiuxv42?6|c&!%}-e5%H)YVV@yTjm7hsH@&`k@P>3P*|A_7pzqS-fqNVQshT{IyYEh@^;E>#q<aTr8{aKGuUgIq8nAEh=W=F+B{ovHfk5B-~Dlqe~T`zVY5xy!FGH2WnEl!xRWelQTzMKL809*TpfPCRH!q;pB18k`A1c&~YVW7K5%-iDAGPuvE?vm#5VHyf26#aNzn(-<M>kw&TcxG`A`y2IJx(A2JVV$(JsP4xAuq#bqa9^Cv9OH4W_}D`xNj;p0)>oMAGf9NF%g_v^Z>haE15?!0+@(|zC7Sh@Oa{jnPsq`g<jeWJ2YuT>*czc<Qg;y8Y#vpytb+eQ?1!K^p>HVEux>a0fw*AEfPNBPxcihy=kWEeEG2~Lv@xLNB3u|`{26mm7b$mBL0$9df12QjUAF(&#86Znliw_5ii%5>rU6z_k>cWl_jv^r7`hNko20GWrOT=*Q<YGmoPrj}<UxWY8Q!Pm|5sWwwjw+sF-d%}19Z@YW;hx{ov_*qh?bdj>LmKskui2ipNyQp&<D7*?|q*M`s9SFuq+g5UiZC(|BFdhwMXFuIeJZ=NjOg-L_lPs8W309ZkFhrv(wv+AP?!Z^W)riv`P$ys=YNvf*KLBE$z0coNVrku;F6bJcf&jGA~C*faBj|oYn<F;b&U`l*Nkf`F?Ed=q;6pH_EoR6))sI*}cFU;W4Eo40~UzM40Y%3=k?2<(2oy)Bn|VJ3gye$SQ|a$Ny$3@CMou5G)b2bf)iS6-IlxA_@rp5mY4+xG@dUNCmRGYz{L;kk=zgizWnG<X3Y^1}<fABzz1m&0y(^$j(6GohH7<z~VjTv2BTm6tiwCM>Gx4g%9X@wItZyVy(znsPtm0GyDZS?l38w>ucLU2*978E}s$W&S%2WJ3zNnmI&tl4YTFLyxzIauRwX%qCH;j3v;vH^e=F`DDK<9TV+qoO?o$1b<Q}S$YCfz6A%$hvgMg|z=_?L==89IPDu^JQoeso3)pTfon(L2BuO-Gn~zErDY>98HH$53-yC(sn+gz^0WUXL-+dP+c}(mS@#tGW$P_?j&XcQF#nFC%0Hr-6-US!%M=Xo_jzBX@%E^b5d0w6?koA|Yo#R3>%m_u&B(ig6qE3AJs<B*C<HD1Tuz;0+ugn{7F!_0>b|mT&iz6}LM!Se_BjdFizy2=R-os8ubAwZc^Xv#(qL+G`@Rh$UnFK?Loh&6-In?6{TDi9?a|bNHaL5>stUcIsxYpR@QWYp^Ot3X+LUAt^`&-=t3?rQQ8KS$9BAOlheqwk;4B>qxjl`H{pt1P$(`2xQe5FoTtU{{q&BX~93H;20jzE;z;0H*3WBI?IB%BM+Em&;_xLM7F2nrpfMlP@unqnk%dYKIEM%Plj17nj!HS<J6Kf(|NU97;nps=$zSiK#67O)J!6rFF&B`(*FyL!_W32xdjF=_O3o1jFu3*t=&-!%1Z*^^Oq@Quh=IU=^zY~*8_O?_J((&X!hKoH((+r>ko@d~USs&4R3Jps%6dJc|{rQAsH`6K>(U7*35^~Ra|yLQAX<zlk5@*BPiZnv<k@KMdc^H>vO&s@1Mz<;OCWk@5tr`##?Lb0BSNIKmuAWRAJy1dGBwNRCwXug>Owi=wITV&ugzeQWIBfq_WFy_$^*{lHD2DQ`9>4GzjmZdfQ)C60aI5ILU=-8RNf}DU8%J|uQM;_EoHO{+~@>*5&Q_O`X-_q6vwFuh|uOiFp5x6dZSxw~3Nl1yneIgaCm<F}Egzv;R(s%-x_VCM~wZ{^%x93+RA_J(@2t<EQ8R}v-rj#rPzia^J6Up|$&*yP=-MI5+X)Ck(Kr<$)$EFU$2wAHUn;f-&cip*20O_vN1_{ihv0u*jFK`At5_9sid2{RfS4m`!JbFkOkpdu-xaHP_k%1h<CXijlv^WFFy=E>np4$@Y9LP>Z24C1nNu7^4wxnZt|I&8UHi7uN^9>d>_;`n?o6ovpnV`e1e@8FU`TB;o4MfOK7f+l-418WMo2ZF;mRwZ!RKQ_?*IDd?#Cjz801bhF$0$+8AK;y?iW`@etFH;O%IZ=}81Oa=hn=aQV&$xQu#`dt<Emo-RwA0%(QGlk9>_JWc3{Ln7jyu>*PGa^dkVY!SDG~)5Z(s(3$rrzww5aP-M^@rX<a8)MX~8p+A4+#Lk_!=P9zHUQ;zukW-BVv#Fs?3?`0Yb$S4Mv9x3+G0-1rCjZyru4iDxbSCcMSGLd_zGmejJ4nm|96FGY^=c=(|@AF1L%uT?!rDlpw9U_*XBZQN?!S0vkSIBnH_Ye*&O7Bh#!R9H<$ipw{L``ZHq7|$Z`iuN?bEH40DzEjZJGbE$vy+ggqyY9*<A4u}D45T-frBVdOAib_u*`J#Q#Gz_nwSK4<XV)wXi9P&aJ0}sBM=aIvhn^-M}6{-<JH@aEq3LJ?R2|wLt(n+TeUTZKYp9f`HKg7;0Bf2lq1qD@9czdbqT`QkG{J!(Tes{fcQ3Ku#nsL=<w;dc6$q(+wnDEj0?oAUlhxrZ;zHfF!0q{t?^G8Z>F=b-OiS~JBop%CQ#O3_|<NV5l~Z(!X@P6xB!Z^(OQXDN(^srE(02n#Im-eI_i~@l>P#vpxf?ss7pH-An7hhHoa}&x;GwKdn^H5WuYd~Vn^HyGI_(?Az!05I!(=V<2p&7FWaI?EG3X1g*_(fU!rYFN&>#|-Rg!}&<+t|<unhh`F7agx^!LSL$t2ZK@3XHQ1j-?h2KaGfr~0Nyg>_U7{DZA(NTlNVr}EyPJ(V%*~g-q1@gJ<7|cfnuA2&1a?JFThB}^0Et|Z%S-+fs)T0yA<k_MMx-S$@h|2UP{P>uoWQ!9M`HQmH4I;UNIm=;s7<2fK3bO1~?9E6|6_VKB4`v%PAyHD6uuuWtuur2<RxhS=sr(n*#%UeR+&S?S#jhQJpK9y~U5c(e`*_mMdj1)~aa60=0y$6Yxs*dLou>R;%X0IonkZn-6tK*q`?>g=eURp`K9}PX7IvaByOL@?r3-+YWZwwGF)}h}R!H&+a-sCeQ3!1wR*dn>_iDZbwY3+jycClAbTYv`-4Nrt6Ob)=sQ0vxGb`PIHBvSI$|@X&6I`u{hKdoZz0cE4>;Zj<k>z?rL3Ot+#BQ3#05Di%dRN%Ubd$T{Og>QP@A=_4F_62rZVw@4W2}7|m5x#%O-en3Uue!=ygl4p?%J0N_SUSG|E=_cD6-&fSoRyZ8}h)(#z9-%#G30-BQ)mCH+0e~;eXRpN_RWV!)_GgxiQrB*Nn7yTQJm)`MzU3&)oOUNFvkO>mW(kPctJx*iiFHdGDI<lEtkzL3Lsvr6+tI+pxE(X#00L<7lG8570|hN$seB_nr~BGd(5MoS6EKl_YO@+JX|7^s=vIL6-{rJnzSX0ulfD<*5o0yf(PnZCP;&$m>ie0;<Y=DNy#|OIq06aoG5(280296R|kSrh>+61!I7>VNn-wtxqm(Ol_3Y_%jd#fi1u=X<Y|b#=QJsJgs5k$zDK}e|ctHk+8L43K?vbM@mV9AFgRq=)~D(Yt{<lE|6&QTNwPHn^8=0cnKzEf;4HMTGt7OL5DHh+7Edkz}nM_ph)v-C2lq6_$iwF;Wk7(Q>bq`oVD?R`nukf(Fw%cC2t4QSK$BZTq5C_k8Mdr;Y_*Se(_R7$6ovvCyU3}5^*QX0V2Z$C8kf4452jj{x)d;fkx**E%jSMyX$Kg#HjXhXRKk(sVsKeR49>)(OK<#8%#V|ev)Uf!4>{CM`Bpt{1Cu{Rd;}h11BE129Of_8w!*p9ye;bXIFb4z+r7+#|}S_;pCIozygoI#Kj43XWz$8u6Uls=!Bcm62Vv~wvgIQ(oiGO5ogcs<)Zj&xAIoY-IkKr@C|W<@_`U@>;E*4qVrZk5v#A^zw&S*QAPALIS0<CSsF*5U<$s!Pi##XMLA!Cj2t92%;(#g4iK5Vl*<92ZpE8!JQy8ly24XBHwq7aq_>159BQe+iS_sXs|fgj<3xvIBg(kw6tu)3unvB;!^JvTg8K}OfOaoDz=@9jAH;Z+DOCu$XGbhdMg*;F%PUjqRH)OcWo=7X<fJG~S1PEjVS;Z<SgPzb^IS98H(hPNg(c?nLY0jaVMG4Tz4KU&T=jfBHpF^j*PF=KBwoAdLJ7&YNZ{m3Qq@9|!n_3mMMe$GNgo6)Uw!;FJNmZMeI{fE5qp37M44_Qhcwp=G3h;D1G1mC0t$AAzJka+inshI5l!Ogn$psrd+U}gMtNKrG*3hIn<BNI`fBs2H5UvO@ov6_MECKe3GSK0Q#3eg59U+E5BD4H@``DoDnJf;CgMU55|g~+DNdl-p`wSsk8YS&VQ3?4|0DwAGU@EX0GoE@-6@`yV^fuzv;iQ(svb%80*;?H^tS||HYWlnifQ!U;g;BtN12!W9ei?XktZ^5TX=EM(McVndb8+9-C3q%EqB`5<k9(B-7a=dnvJMYF5E0DY!c{>nrdOQ0FHo9O|3-DA{v?k1r})}B&9^<M$}Ae{gswJ96b>fu8s=dA-Y28Q35Mi$@CIPCbQY#YOCfjiCR1VIk<Z>6v+up-#x}m4$m@#VAX}q(3CIw1jbe!87=o3U?>86Ifz!0?jmwXM9lBu?7o|JxC%#o?sFP)NkfItu@9ZO`3PM)H%QUJS5-Ab;TG>CM-%xG^Izw@3JyWd{!d4R@4Au>UKi0?p1cO?K!H{YvMHU9PbI$As%Db6OASeWcK<|G)b@aIV|Na?gDwmx1MzHzoZh{90B=<rnrel^2aU+}!QdOW1z_YDfryr}1(rx#W=C#^a6pRhM+F}iNxZAF^4F#8Kp#Nx1667Ai~93)DF>;7I_c`0L8Hc9AlJfPjp>8MJ5#W9(w;6pUJ$k(AsRt8R^5ASP?^vOWdq!RHTbfnQtvRq%3&^fv!tPDh%a5qPMpT(9ywA6n(+2f<G?YlU>J6AJjX!$+4{#;@-gn~o!hKET4ysCA;gR>*@@cDwpv`5Xt(fm)o(DyAcOmf`GeMOgH!9nx-upo@e@&C9}>ipd8Sl@EI2JlVT;?ozgRX@alcZphssjI=)G#{1Fo|PX0jU3Jv1Db@tnt$*4RWhE(qYiko^(9Y0a|NB=n&qYIkPAHyMh2Rs$mUEHrM*3(&Xh3Sa9J;S;uE)abV<58inkWNkCVE=hyBtuVSdxso@msTWyaDg?%IHnr^Pb-1NKt}6undjO_^r&`ZH3ebRjmCqXw#7=|=bX;ILi5)?TWsL`_e~!vWNSJ9_iC6Z(X7fdt&x0!mIa6B+rW)=6ulIbirvJ}LT#*MP2<BEb%pwYCzDQ<C5Ob+=jG7ZRlGqE=3C>3jX{-VYkUt8l{!3_{%~m;~FiYW?6V~_K+oDr`pQ=v%T+XJ<@mYVo6P+smX(J$gzd!_Aev^@KKDtrw5GYd4<(`H_xFI3o@E|X}1GoFlUBjK12IA3O-ox!;!AnvJ95KqZW#s;m0G^EY2Z+E@{+VM9+=@BLWk|5(<BO?57ABWl)n=({VnLXzaWx$X`M+uC$i-G2@`d$m*4P^sH*B`4f<orO?%Q6DX_f|DmtC-`@usm>qke&*NxY*~hnv^)4t#E!<t#G0Cn8D$HmtL{R}c+=5a%pN)E%R-s&C#$Q1DZ^vGua>ktON7u$o|{mBoo<hA|&Lm3-tskiAq#KOyqrT5EV<j2%X$jQL4psweRH{iaj3^wK|G@dfNOSrD1HOAvTBOW;LFebM@{BCs`obZ!R~jHcm9i&K<QTArV=ltwo&%vY;87d)=(Ct67*gyFTQ6@mSN91f*!!?)Z;uVz^#wYoBnO+-SIy-J=o)JAsjO=zzACXG$=OlLrdN>%~HyJg!e-yHCUCJ!6<#2;k)C>;TcirMD)*{*{QaG|JgjD&ZdpJ<6A40F{$4Uw#Tc(^^T@~LFUMLjN<ph`TmJ5E896$hhwmED*v_gfX<ZBHtFY34!;j<|Nd!)5RV0;10rWkQW#Sk;pCt|{e!tLk2<5N~ZqB7YFm$n6i50+{ji625)7c}0Td$%uPA6qI?oKkQj!&{uqbfrzd7jjX%qng`zmkdT(LPFy#qEsY<?QoOCmUCm3A)8hejVJ@6|Z}D15%$(RlC?N*CQQ~gZ@665u6&+k)I^vCS%WpdxJMM(WGPQi|-<aX|6k1f4UA}#n96uenM9&h<T5KB@%-e3H*$5{UMtKe-^xO5*4i6Rv^cme%Bf2cnl}&3sYfz{BMWkuD8r_N^6z$^lkH7kaxTK3lD`HGptor$2K@Wl5v~ywQ)7T=w-G`u#!p~|XO3$y@7lrELRccs}iXX)to9@g3NC46QChgrCMIB+9Jg7HW%UD->1w}sEYZXZ4&GAdw781xhbI%|lp<q|Z(e}e*jKk(9Yu1x~e&69gLCnoh!jY#_qecx#v(I$OfHWiydh1tlYNVSNCeM73D-s&9tHGN7!cyh{X^i0s!Dl9@FUfvcsfrhW9(a_SmHMy0cRt<i(qRHW{qy`*Pa$|Tz=>lp$Wybn`lRx%XPwp_j%Zb|TTx6j!ezV~m#U*DwlYLjt<FZuTEVO?ScHRd_pq=_Fu;fo9O(?#x0{Z^_-ftRZcEXm)>on38fo*GTz~k*9%?`SZ1fIem~H^)8tiuYp`X)sQ7VBGI?R0zc2?s?Li~}$HG=N0-e@f0X7DN_g3%cZI_FHCE9ie$#(6h)%No|W%9L`p937W1g6k)Qc(&Fi+Xo990YLj`tlI5q8*1B9NCTd-SnR`_;EPQePv#9*J0b9STRE9`$FfGr&9A=nGHP3Eb;|1ys{QJx7ckt)p1wEu3U$ctuTAClJl7-cD<6v4@j|w4YZs^H!i2U7IC>`)m3zl5&POBo*xt;^r6D8u$(;6Xr*NEEU%Xx9))V_6rCcvtpEO{rDkBSs;uwh&C4YEc##d3m^xW$84XtE%CPKNrb=CURhf_a0V7h|+e&nF90pCepbqleLkxMtD_IaesU1wNQepv6c#*_h7z=F69h1mZ^+~+MMfE{rdb)Raan2HC;r=}k>@bs};S0GBV!Lc)8W+4OQ!@XYQ6g~86w-_$0|Ih1~YqY4S?1ADZPhLS$yEYD;QPMoj%uc?b70>-1hqf-OQ5FQ#6!46ip^%b=0A`?u%!s=y@uz!Yk{n@bs1*kq0UFgkqmu=7h70-7Ol>&76p_fJXb$b*DX&K*(XT_lF9g}aJ`J_KUnQxA{VG<NI;iJwmAI;Cj@H{(RmgJASl#cUz|cv7p=8MRJBOBbOnj$J(|ncMbRBP7rS-T=F8E3r^G5TctEW;~BqDvsYS0d8_rq~m=ug`IoHnA`#oK?hia73AYD?5i16}w%78i7oq&96gStP7wr)TyquWGG+W2|qB=Y#!x)BQ)g=6eQ~jJj<PFHcCqaE(kR1wM#2FehS!7DlWF;hV1kP*aUHQr**y*}{W;Zfa-BSF}oA!Z<Z7;@{Q`b~u<iVwM2ey5En8MsK3^IWg(CTfpmps62}_BE)C|PkG+1^VaEQKw+?z!er}O{Jb%40>F9x+f%E48vKk$a+_MLB)WvKW;|Kc;GF>#+ZWvaTLO*P-yhnBL^mM{VmFC2w<9!f!*8m7GP-dpwPEevGvTwTz3c^6{9RKpmg#*VQMk{&1KfWf2BuK0Z!5UVn~YIQ3;68hr4<!XJoH94`@m7<QE>&OkI>&(k<%C>h2s^$V0Zf{ksUxhK!}o9HJl)A76Utl4BpmWkCN{;ler=6y*jBP!?yp@h}2^Ua@Rl_L#@H!bPM`WJx{;In#+z5_+LPz9@3r|q8Ig4Qc&-hK??gFB4zitY;Gz)O0d>B7|2LDs@wRSQIHmOU^<S<8|tQ2wu;wz@${3?NG?SKocU=D1V<lmUTO#gj8pZ_+;phNUPly82E$f};ZM9AW#C(5g3X~>AA9agDVOmH8zu#>ff-;aSfa#ty64pA4REB*4(K}^Cjvuu>V3%8sVxv?O}AU)$5JhAVGKyNbp%10A<k=uIOMhS732LF$+_6^L`aanSnz1+E4QM*f-+us%Yw!@MEo4T4cD4DJ(>DyQE#AsgwTOIN%$4?B9)!^Uy`IF{0J+;6uu>**DxyQ#ecbXnV%*yQspD4L<{FE00YQ&d6@0}sS=#AJ)R*Ku2Sxm<uH%kfhlD?Z5P^i&Oy#0hvm7+ah=}YwPiMfYwuY6<PZ-S#WO|sT)?pSM+K?n7)X;w$;;jefuRDgzZ}^bWLD7UY{1vw%9ZsiAZwfO;0`=Rv9HffBjJIV%U8&y_WuY9Jnq^2x}Wi{IC6n5qOj+SQF+6eoL!bsveeN#@ZvJ;iuZ}?T_@dEWxFFSyl&#;U%ZHILNP()5R(+*9MB^1BEAw^u6M~rX?%=3c4QzRY6DoW3{#+7uOPZ@n`&nsn0;0t6<{iUQgbO*5c(hJTHFfzEle?s;HuoJ8$(3b0*Du@V8^Y~j@CgWs>wZ-lNt)fsIdyClnF5ket3mMsg4{k*?Irxpk{O6y<*=?XuuAO1`Clnt`t=QPaV1<XDZ=;xM@1x%o;#50=?F<3*ro}#cD+wLW+dcqj`xmk;e0GGw+;tEGs;@Jayu21cvs@g3KZmW*&~1#p|Y|7<O^$l(yP?&}(KgZ^}JD{<#!3!HuRfPGgIH#0?@=!U66=(^ABz-1}SwP0AJk4ExJHMDR1jy=XROd6{i<Vp=1yrMqhjghUTGISskPd}%uD7$CL?Xmv;dDYCUPyQL#TA-haupy5ObC*#S(AR2emw1DK1s!+5CR_ZF5xSL9&=*SjkcZ5Q8yDUF8O^1cLs3`~W-PG=Zk=<a<@H(Xqf!>Kq53tq-Skb1CDMCsEV8dq&+EmRe?MwLGAW7<`adRUbNN69uQl%YUYe1C0jbd$F;Bjljpq+EJDhFb>nC@%_<SUUx0+(9jGC0iiwl4GYr~7IgikWG%s}=Qn%d!7nCVw+&{%pVH)6*vio)*lnz7uP8uH_q0vqs2Mokq$;<7=lw%B%r}RX-KNGs+vxrb*hPM_l0!jj|;#@>e9mURfgmj^0bZZt{Ma)OQ!&1rMmEWSo8(`3&IjeVmme!Oc2<_QVR>OfW$4Sxww54B|h{gv#Mbh$2K~`l#UJS`n#1rN>Vtw*ZW?d(9DIM9xE5Rx7suK~rqg@Dh?dZNoV=f`sfSf3zNUU(r!vv|cx&lh)hrcMgcNXsTqwpr{S|29kZVx8icz|3e1L-0-mW6b*_>$Kr3OP4<-Bx9ek=nLeaHpi3&tdKk9d;yeGdkBeIINN_e7aebHk-8lbi)qp*T#aE^d9pwG^0!W}vqI@*LJzHfF+J^MAL@>Jb{o0xfy}L0YrhKFS?n=51FtLT5?ZV2Ky3!`hHARTPrH#L>v7Ph$*BfKLl2>+lXx^4Q+Db+awwB3X@_$7X*8`~!+?NK(iNUh1YObV`T2yOLAefZN>|oVc1Vk>3+8Q%H-Ltl3UzM3h%wcierZD8flgD^%UObjfNKO>Ag<gg(;%lSCJ*d1A1S(rww5{Fc#zHh{p_?&(7PBY=5sOC~+u-r@Lsx|jl>*z0%OXvdv+`$7$mvn#)V-R3eLW)#BR>j*=+pMU&ftcyS}`f*V`W<xfJPc>W3J1u;W1dkcmJ0mc}-$CzTf#DkU8<|_WRa=dNnVUJ!{Wu=E|NZb+y;#isu=gs}wt3r4W9sj22=NK+#1w@rDX~|2oA{@bfBd;ebnE_L%GG%hsBDp*Xpyiz1@~MSAoz>)GrmM#>3Tl{VE6A4t{jh1%7`6vKBm%--0NP|;9D22>D!Wq$&3a~hWGT3-cl>8=Bf!k`GIY&X*hxT&e^q7H>Og40Qj2kLohU@Vdz=dzBrug`~G=xnu9=jv*A6|GTXtWv+9=q6{4p-83-wj@96N}W#8D{u2)N>Ot~s3Ng|E=1VGefO8rY*XS=>B6&rIcwnzWtn97al4kf>X$0`FOQs>T8*(hc9vtSt-r}uYb|v>I-4Mc4*R_^bLODSn0UC8Kw&|F2MaV^{u>Gz_)E|yquJ<3XX(%P;`3=xZ(>UZqngPI$Yh@n8Mm8JgarMGjZ6q*TZ595Ru4`U1*RIQS?HW!Pq*K8*>h#ZuJbDd&J(4x02Q{j#2|o~jfd;**cRpEr!+4`-BDCPQ28Y3IQtCLauUS<L-}zkvOTnfQ%OaGu;I*gpikw!O;aX8i(>=iKHC9VZQ*WUw1iE5r1!Fk+5ySVx<+h538ON5WVyaLQA+ZKStl(N)W;_Q@vb)I>++GeCmDEgpebN>VA*s7X@4mx3nS8V$;cWe*!N4wQ_Xg4`b#thvg;TP6Ga0wGNENeGSX_Z;>-I1$GU{RIggiQj?uc58qF}MZm?2M#sME)NV|ke?jTSzZv^uM8`L%{lHaCT{Z%=JQ?3_0ONHgbz%)}JWdtfI(nN?5PBRyRNPnXjdgTc}-aju(q#8~alQN}Y9l~z4$~L9GJ2UAts(bvQ{|P7QU!Zv~J0j1ce2PJS+DlQyw4nrB7ZtAg$^H-^Jy;LeJIpqTrjbN@I3*1U401Ah2P%g)pg~g`V&+OY%J;Z5pA-0ZhtpCowW~2+iZeqF(oAXho+FoJ1Fp;24?7|Qibp}e8oha7I3&N32XlPhBY$wVf^l=8II3Pb*UZsK-U{a+>KtN3<c~0dwz7of$Dq%JSw5HcJd9@^DZXms<ucoAyo{j(I#wkvGm@P?N`8`FGKnrJPk%oKe3afRWB~&Tk%$^a5OJFh00000DaALI3$}+B0M;jZy`=T#zZcs5ZlkAxf`ImKx(!NLfc#{Gg80~L5@k(pDU(c@$lkfh7O|35RZRsr4ypl~0e%7emjveJDW4yf2QVHW(LSi19uw6Ru4SYqW@2WfG+>&EW&;6bZs>yfV6oRVqdB4FWYgnO&K}^f3CftetAO=kOT)6OItVqHj6`~r3Q~Db-7HhFvEjB;+12Hqm^qpnnJH~tHr~%kdr~3}M<{Zc6o)w-(M0bP!fZ4(-D}OM5&Yc?qL<6GY1ny13#p3{u9}o>62@~0qcg><bK8?5L0PjvN@2?NnHC+LT-w64Ioaq_=LeN>i7+Ua;VRoW9FMB!LtDzs^<>sf2~&!~XmDm`vDW6!2?nOuWl<DHF3n76U3+bBJeOo`JR6S&z~Opkt^}shHa4gasM#_Y6caO5qe!zmCkhUTeV%Xh;9uURO|4#51~wa;7*@gB2P0v@o{MLb(Vn?|F7%5LQ$p#^441z-LLbp{YLT@PVg@Ma*=&-GxiRPNW;##W{K(*f(M<<!1PwN5Avj1q>p@v8*IHI58I}XmtZW{>h|-gc){&uT9P<N%T?sgF*>tclpko83S<G`*neWA!@fi_FWmaUss9+wIjt$&!Kg}BiC}jn(1CSI*a1;au5h&P>$noI=#D8XjS1xux?yofd%FdLCxDARnGmoy#Fd{d~=Tu6aj^x~8)qb;Px5dKI<djPyffmz4sl$S00R|YT76O=9OD@uJmmDH>ys)m0(m+=0EqU-o>5~NFz#%P|m(e@z9AKKxC3P-MMCD|`-s7`cIuYgo*Wm=ly3ET0;oQWCz%*Kf&2?^i?1f^t!vZj3nWY^O+gb$CRE1h5+V!+7%d%`gFI&&Hv+0o?-+RyIL_>kD;rDTs+bfn5f+$&iFM6(?e?+&Vgm;DV`ISg<U-Bp=Qzrx@R?$6KbM=-aNK8_46Owk^;>sRL@<B=pp_=d44yWWVMH+R)ZW$vII6Fc>7;Yf&BJTqG-d@2dw>J(zIQ6gVOYeo-AtL;j-V&~7Eoz{+PFP!I?~*ak9$iZH&MZeI-{D5Yfek(SJ*bdhcV646P8FHxkg&ERkziCsJF6VsiLkd0^!mhK*F_?VG%D6;bVGGLJZylNkZy!JxN=F+=7?ddq0o#l^MaZD#zUEwdjbRM+`22G%nLUgyULdC&p~+wRd4|c{>~-r3K4Ex*z3IIG@^ZcugT`v{&A$cJCu;4gb?ZPo4h8C!`T-r$b$l+^9Z%<ofA#^WB=`d`}sHI9Ak9rFs_Ud5`Eh#4&|5rSy;K4g{r^w5EA(#l>A&`UkO~7KvvsL!h6nhakuyO?hc<h=k9vU$pnm_Pke^`^8I5x(H%9x%fH6K1Tpy2_s%X@fDs{NSC9WJ9h%ry4c+;{zAzhF&I_h)LN#)~zEBYm8U^JftLYp>`>p%CXj~H)2)}<nAC6m#<I$bNk@~xCUt$3ZU-@f@CZuTP|2upguYd27bP4OkYJz6wF~!5cF+Y@<LIW^MekmalT(TPFM+v7cQjczRM=m3O6~7{dd+&u`xyp{tf$NL;^JA;A|JY5{Xrd0#mpVgy5tZ9g0F8>)Cw}pHhG|OO>yd@BGk(32y+e7b$|wwnK8bIfIyze4q4nrMSZMVo|MrRlGNH0#J;O(Z4bX(3V;~Y|_DZrZZuiy8nj&Z-xg>d{*MMfGh%z%#G9isH6AzZfKB?3vNhqtHHmcqcrOqdIPuMR-gn;&AP89A0E3(=KumV{a*5`6rv!bHB`yjnqwDIs$G!+$1`=A79{DE;@*JnZvYFDE+Ti4+0bq;EdtBx1#L$z0L!+W0zs5Hoz9NH~5=n0HFMui)q8gpHO5Dlf1D~~1@h%e7EQq}Vfqyd1N8X6G%PG<up)RS<tp)lU=C$p%?6enfEAHmqn4_OyMNP>fA%RrExZbu+ZQz(T5rox1@mY*ODuzY$#`r*J*wWCq97{I8oGgK*Am4x_ykn<lQH^(^&V|*%BlLK*F|4HYUuYVo-a;wW|^1b3UUGi`t;=-TAL&VR2u_7*<2fx_u&9S4rUQ4>-_!{5+ntUeZ{kfFyv(AEfSX}&{pO5;)a`n9@7x9DaEQuz?c!qo&=0?R#A1dYtkB|=)-P$PjNQ|#KP0ITRC{;d`P=LB@<u1B%DpyG_$B9#UD>?g+qeq1N3!(C;R9c5`1O#(102CG?5QyX9csL%;q8w2B0py^^k4e!33*!dS02PW;Gy@q1C^3Wq7$6u7GywpZ+9&c^`S9;`eBL%$UH4lfNwwacD*;1N36;^UE)-|$TOE!iT09tBT&9lFRWGR8)FCiUKoRzF?>i2LB1n`Mj?S9d3Gr3+0>Ij9w4f!LYX}k&sd$nP_f0^ir|3V(eq+UzNQwL+puvLUV5H~D9Knb1NlaiqC_IK|PVIc{>uNa7^-5@U{>R1-V1Y?qskQAL5*B<H{QiT#O5BjnehgfEOxh!fraKCyA}4Y!@s)%T%60TdHA(RqU?shWj~<eK&J@X2VWO>BPbdQh&s-tH>FPOMrlDW_<a11KajkRZo8<pzM-5kk6g<PEseJE!EDhrxT7YTTik1j9BrhgK>k5TgR|%_e;GZ?cguIc^w_XRTRO$IW56I*x5P-T}ooFstgw(?EBm?YL=wd5;aZ$%xdFM#0Y@c$n8aV-;)`Mj$;(z*bu@te-X(tMb(K1>RQX}%Na7F<kueFNnhWt_<e!)WAveZ&d%6jYA<&p{FG>y+!nsAqSB223!AFc%NVj*|CQvsyEz>W-EL>Ui<vrEm!QM12V&p#Aw=5Rf~u$wr0Q6{5t^ahu71$IUli)iu^ILRmqq@fd;44c~}c3(U8rY>xXdxc9-@?igUk`oPuOIfBYT5p!&f3xIex=aKzGfezEhob$Z4AcRf@+t;E6fc07qlnO}5rnTsh8iG1j7B<8WNk`*H^NLqS^|<-@_T{Thr7pYOTbL1rcX~&#o?jqiWuM-9@xfT6f(~8ax)I(#h{l?KW%L$?8#r0tyYwUu<}x6x%Q1C&3%dSFuGCeTu9W<<1u28;T{Z~Z&g9Ga;DZSL0&Ekfv8YhHMNBl0lWXq(JW54CgnysJ**0&Nfgir6jrdk%x98-!Kv7<%M=8zysmul)IYPtpQK=*HbI54JOzI7jW6rX`9=)Gcv0-qYF4RdKQwRDH09D;AYRlqiGCqoprMxofHn&XCg)B=KsmD5vy(`L!)HcZO=J|!Q|#CEFE>9F5clyQCMv16V@S%!L%G~(TmjbgvOHMBA`-wv^Z$uv<X>0W`0!3ss+)fUHpm~pn?iQI@0!NZBFYa{eHSN`B{1U*a?1+k_%R;0hYCiPcI**NP=rp3I2loaLNXzmYEowOXN#ld{w}d|nGIMEm7=w4F+0jSB&{-dtwxQNJ<~@{I><9%O{<oWi_HjjS8yEgp1Q-ACdvrn4owx6tWh>jIkk_%IbXOXM5AGy_8wQW4!6(t{T75|NFiR-H~9?CgpOcuC*)rh9l=D<U7?(U)!0SrnjFiZNR@7a>73TleSB!AyO3o`{Y<*iXz}d04>qi`wfm9V$q(+}7Xeh#!o}n*G5Tt0PKd3^(NcoLosL;Oyu^<w?KW%0ghON1NINbHpjF1sLaw2aQnDRCe~KZ6?<0=I+^_yRU5sR{@56RIK=QGb(x9?)-31|XH^}d5967fAi)LL&t0-+hm&!YC-wI9Je6(*0NlU~igQcEip#U|P!KU(ptsmMPjUJm4%I%EXh$$<rM~p(wwtwV$;^9QShib&A^3YUE52VfRLPIBF+Uox*?2=<jcvY2!`5!b^+5nYIjZD5Gwq6sSEAM}77~*wp_fjrB)E0*&33-rLr_z*RV3_tyn6F~@4@<Jw{r`jyv}8NbdIlxe!Ph_(4ZLXz!M;t&3^#tZZxq~-z=}YII+tJqVy@dJQSc?MU{X*44M90kj@S1L)##82L1ARu_-U)j6s5GWVhFE(|0BzacT_B2Ve5801Ns}yxJI$@46qa86V@Qyy1cy8I;)!Q`3E37UG3%XUIw0^TJ=`saW@7C>RRy%O(Xo3p?>++@9meFe4JF;AC_Yo0G>w!7BDWKPIyvLR|!P3<aJ%g4NOxEr%<1avhMb2Fd6!s46pd%n)i)-3f~QLmybJ`-RLDc*%Ol2iXW>YLEP92B6oqE*y?$E>R#Q)K(K$X67I{U1KBhZQVv)R=u(M&aVAjUa?N2;NFKF*D@3v>1(Th<sashj^IK!=2@tbM>SyaN67i>*u3}$Djq_tA{?jexYFMpEm1`+|d_3NIHCNRU0hfsOLG`dvuk39f`*@FZiTZCWmC@b2zl?}hWw!*{yu1<SW!$VY7Jv^|w=aEjj8V%xqi_5oPa&zuQsBKvlocto)8NfriC|)8#3GZ=`-`%A5_lRJe9iT?9abrnOQZL<h<FfHOe|-RVbg6}eOgE(W^OX*e7P=$TPBvXJ}Hc!b(jqu6A*lIxAmcXZZbDpJ9R{Jd;nLZzL7;_MU2McdK(>E!Ed2d^N&J@8?~H4FRlHoxkH?})Dsr?;qoes0MbHEd;6yGOaDru1kKlsjeh{=3`3h~>32shb=Yul18E%mm%{iiQb&YZ8DRd}5lAt*iRSP`!aj&mSku?O;j63)j_8YEWvGJm%#^Ic!L}8$)l4bKe0!jCs>x}a@yPmzDk!0+r`9>nZI|69;>apHO9t3#b_=r58G$I?v0sx}{dD3>g&=!S`f1@<+sdSeiB90A>|g$*Nw=9rPt>~UheH74`)snWu^(b4rrC@)Ims%dBr;--T*vG{WJGRAIPL!ONj&o$RHhX&g;I4LN2?g4z@`l<!*(y6{f2cZ08s=p6k{}^H&9N5IaxZ{$earW+L&334s}yl-{(5xnKEpj?lqINeKjLRt{KWw!JR5gNX{ekvny}?>_FHhzN`gz_Jt_T6BS{>COXJ^!<C;17k2<+YY*LbgfJGB(v!B8z3tePhrz4=Pw2m4<SK@I6Zu*7&|E%J*3nTOkD#+Nnw6gS03A9W4p3r-S~DQ5mjgN#CNZn?OxD$#W0Y@w*(@iK#)>@MqDS%zyk)^kNlWu+t-6x@p<AKX6dOZc+L|s@wQ@`~qj(8^Jg7o0>IR>n*dXQZ2X;5?J~Af>ON?-a&#$Ocn*02GuS^`^>smPmmXbyb&x#y<hacvH1~Sm@Oz4W;=+kMG@>iS$>mo|!$1UC3)gu78z9zO!0%iswHGYu({{}Is&)Q=1TwGcgA%fbtJttAAhtYV#JArR%6pim-2-bBWlae*XOLZ-jYqJ4RR6H)^*~&Pk1N#n5IB1ag#|;SC70OEcC{_L3!VK~9B+5w<{;KIS)DK*y%4r)0B6@Xc^#b?Gf)PZV@CJQb0kc)JWA}l7WgC2!T9g-jLjQrBysC+(<r*w1%?!&jHHet3pamz@#Ubqkprs7Ts9JbafL3gSB$ufk|5&2K+55vs$ae#sMIq6cLt+2-F~Cx^A$bww<*3igse{ipd95uaC4Sr~Y4~|*xf;Mr!%Mc>tI~9Gx}%ZZ;fUcX*^jE$^8k$99}&u{1^v?YiGODtEeizrRRDLgvFP(&Q#y+gN0G;TCYj>wpbUC5m!EAzAHtn$HNyb_MnC}WWT^ebg~7%Q=Wn92sw<*uCxt}BO3V3V8r?_lx$l4%D47s!>jO8YccS^?1S_=J%F-ztC@AM7n=u2D`GA+|p{u~8!3Aga_Xz=j38pofBu-z}9xCey#d}I1v2MSr`E}SGGOtqzS!Df!I)P~1&%eImyA1tsL#UN&*>2-+;^)Jk9BD}r6Pfy0AO}U$l~^bh2%6c?Y+Mr$&1iy;xbUw~*ut!#o-$ptBr8weS@y!|eJSnrAi=s?!!0mxBe<T+jpxCLGAz_WHUkzBCM>}k?RqruPGy6`Xx(&pU{`@m80g^<g)g&ae7pO_lw<@8#DvS@VQwR5Ccubwohhka#^*?K?Xtuc>92>Y>#d{|{1Zg?)6N(BLXe6s>kSq%cd-H}#+aIzB6&BnDQpS$50AN&pbg1=4PSz_bRg*gZ!caUx*LdahmH3I;~bSoFEUf2nTm!+=`~Yjq?9y4m>{$xU#ntM63|5d=CO0qn`^415DAR2UCw$mc9Di?m;J-7WorYr42?sDq*X2}!z&oTRo2MPx1_28_MP0Xk46MCtEePi7Okt}Oh3HniA-SV5a|U-!NBkPPo<O6pj0TAHM5DIFMynr@<LTy#v_T8M;Ni%1J(OYp)felaC|%LD2WJC0K#u(9bKtXR7)P)FZscy)w$-8Cu>G9DttO2#4p!#zy6#TtB=Uj=8XOQxL((b`cXK?p8E}EF+05}XuNO7MGi|2YwIzmeRv)!$DDn@+8<!*?N+ZL47yT^RC1iBgE2_RCxZql^hg`F3Ky8sIVz({?eAky`G7<m3-(SL7jJrTK#aKNr8=;?Vi1%Uh?sA*D;Bf`Od<kwr}yA{Aa=<JovjNxZIPj`u${ylM#<?^GZATj3)aNEN*szn#A~(PxrU+6FuD3D)7|4%k6~fSN5EOlY7yg_+8;WLi5EBGrLO~y-(^y=d+CfD@58)oPl5~E6nP2eSA9_W=s-)79M`TQIT@hXB6(Z^4uQ*i&}iPFzPdIZAZJWtxz|q{cyl;8QAth14dDF^IB~k?7wU!$@nr40{74SW$MqhJgnl%Gd^jznQ#sDZZzda9Zc0Dtzzm8A%R=;nc|aX#?a;r_7VyD6sR!|(c&c2m7b2&*6u5*=<r5c3Ff1ncp3wMBV)$H<cQV_Ik<E+DpQ@iTB^N_hQ*b^@-&G2VN5bJ$5+6YwWC<MUR!2?KqmsMcTNW07oFMx~wxt5t2Ksek1ulSi;e}>U)LW6rOwjxaCO?n%P6UV5)wrrPoYgCSq1b^jFhGV_BZx3_*@xO^7TN=1>Qkc^a6Nrq7w~BycH(x=-2d=C=)vG0IVeGhtLQ2iqN6Pd_z91w&n-#)epqZyNH%RPn53d8RSRwjJ-}>sh#z)lGV-R^1bx`!=~7Sq^kAGWS;d!c{6|!K91@J6{H=CA%}J*w$oH?&qpdw<S_Hv944exc>0u#uR#N;-=K=}qNW#h4t+LCyNzM(soo)eToK_CH7#;#1X(#M7x|v=EVB~5^&hQW6Lbc?7yazXt&2`u<34jqK%ji=7juIE@eT^bXa42`E<OOa>@3IUC04YI%6P_^N1WU-LT>qXo`tgA>?Q01FI+^4f))D3QQn-^~wm}Gi2PS%6O$`BBtd_|hP2lj1@R2@jMU0p(F0>>mdoWRN;-8uMh9WnqI^~?H#e?xn5n^WJ=>=rk7|)PQ5eY_hd2G~L*VN^ibL7(TI7(frTGg3QZIVjdS~9{7!CA!x;e_mRh>(3OgqPH(`*?f}$?K#jyv3pnRCtG<kK^h|v=r2CgaeF(tr9k9O-xmlb{vb|`~`vah2koHI$TiYJN-y1C1mj3W9);ojhzLMG!C%voNU!YHA~K#995jDNiV)>+?aIc{Y%C<*v9juKapF-b2f#3cw0-2VtpPegF~WaBJTotU>!U|L!oTA80UnFtoqMOhS5oN<>zPVWy11lAo0hPCz59YOA9X$;Z{K|3N*|lA3GEmUMcRly6bf7xh>g<)z()&VMlrGn0UA}Va&NKN~uWTJg5SqxCR2ZTB~#(g14q14Bk7iL9e!lVLHZCXg&pL87@F|3>4(NS!1NPZAQ`35nrtJNus|4>>3z)?0}(z{0xR#%MAWfC!F#)UXvQ&E0C;z!-BkSEPSzC2^uJc047F-ZTPqs#8B-6h6CewNDPS5wfNL4&*WCnAMHS^BUD1R5BBMB1bpf*rWkvagapDNcKtj=sbS-L)hhOk;AJK$56SYvi=q*^vhc+dWsT_4k`bAexF4Hbp`4IX_|}#0LMB?wobwuusqK3bFM_7h<DJ0BV+kjJ$T+NJr};y1t=-YxuICFslweyCZi7%$keh<40Ng`PqQ3C7&CC!E!@lfj?LI+$V#Vpab?G;NS*>PL!V8~8RP6AVuJ7L%z2FUVBtODp?~_;2l{xAP(W#658Ni%)i=nfZ97BGR#v5sxtx5vqRSmsFJH?4|r99v8j@CFIp@Lq$Wvv7^z;c@yz^YwB)v_tP>~(84Z&>wBD>O!y5%95l2INs|Z{Drf8!&XMrh^zTVBB}Z+|IF@K|$jsZx0$%Ndi~pt28cgY?b<V55EKtoOVdZnfa*AO}U7H%t<;j1uG|j?k4Ak0rI3t>!(ZKGIWwKboML1Lw%ZfXN>7Zfr*Vc96YG(L#e}^y{OI!!reCQbzw2-4YW~bXV6QaKX@WB6VTVe!x(xmd@6pXhK_&tKdZ>G1pu{Zu4CNS6W>{r=i%TCk<hIrxe!B&9^(q6G`@5GR{qjj0a3IB2_QdIPR=^sOUNW9?l>~wwZ4N)2|@EaZvL<%`Pn~$sLhar=#^AddsQ9m?Jl3nrL*7MkPWr2TROhx<bHi=L~`#5Y`@VYN<T^DnE(+4K;4!x8*q(mC|+n#;3U_S3<H<15sADTjMc6-7qcm>!ctR@c6BD>vI4V_1dA1qOy8m~qd6&(b+B;gS?<O6D?+}t7WX{LXvj!uyB@JdaYcD}JtjgHML-&>2UCDbx7^ln9&*QjHS9H}I#BkZU$GtF`e~-)fYoB1W`{s*%6xAuhc`iAD<rNZx9%rby{2#_S^Y0{Wh1B$sGM~T9x5174`r2LF$ueIj8Yc_|3^vxK>O@f$7GOpPT9>P{E6VOi7g&lYV<e6N!R7wMm<---Of{vpKlHCrF9F@eQO?5&XZU(zuWOC<3{!*%spez{<cheZtUD-K@?%-0bw?*u<9kr+5nGxJbZ*ogjGP0n@bcUuQz_EeE)|5dRszQ_PemZ(%MYCv4W(zF*OvfG&?GokGmPLnPA|JYZD%QkY@nZMEli>AA&-L#VACYo8iVItB?jI*HMhP?z^d%KcX~zeaxFNxrkToX(OA11Ha!6p;=d<aoG(Ma!Ef>TO=XBwRmv9v@KKi7N?$pKb*BkSKhzNpu_v}b2rvbEv9*mvj-*|VrP#V5Sue8Q&y1+-vNUoU_Jz`cwvU`e#<i}0+oIi@L)S5Jnuz4x0sxTZp)k11sDg4Yx<ZPb}h(ma|jGvLnOn5NGdwH2}{V|%HAz#ze=XZF_{hpaIWKx!GV9@IA*eJ%0Xc;?in4pjlg@T8m>DM^y>?O<mxqZ(}>oV7X=(<lu6>Lk-L+Zg8Ef<t=?|~Og8o$Y&^S6Z6t@zfVHv+lLUU1;cv^T6t25Moy*hSOi*3eTRr52+G>VcYSE<o%Z!5c6N@L|Fz1gM?(zxXLV%rYkc43QEw7{X_7FvNpQcR{n_Fv;)T6J=KAH*6`XP`V9q3_!m?gW%79B0dFXnARVEG(e+**h;>-SveeiOv$?4*PRVF)1VzqN4Zsa5mPt?K|V%~>{6HP5F0?wq8?!0l&wVCn;1i)a4%cmBkWa%aI@+UIxQMLbJ~j)}T0M)-(n;<lM<3nF4IP2rwIR5_Su#IexH%N$;CcEoPZSN#Y=Az13e62cDs7r|jC`gT&Ca^S2_BBX`z=sCRv+pmq%`)wWY(}riN3K`+f8%u8kEQgxP6|XSmh6HK5Ds8;-SV3-tw0{T~pVD#s5g=~xZ3(>8YjT_t9p#i5Q~`BL-mNes{J`muPVJziM9T-F(L#rua=aerEbG9W*~nE6UwKWstFO{D0Q{&fOpO#|DP9LD_k$%uLW%p-COw>01N0C(`xL>UtCIW5MIPnfou<k81kmd9QHyd@>qt7C#cCo|R31Jcx`$zNu78t!KWF20r@cI$X9e|ynGeV~%MnSzW^xD-70>f<Tyqdy#O(#6?gyY%eeG-7Fo~I_KiyUeToCa%cLIUhvgN&@GKyK5uPwAGkLhPp4?tO0qK<zO&_9)J%Ky3bKgm1%+LYKW>*dlC(J}NVlV<vM*_`fnb0DcsJQ+^A99<<kN1^D**1ujLQgrtGkNh&CP>8<pc;WCR@%LP&wtoe))q(slTA%VQvjba8`f5$63u@+wk6(C-L_Oi8^g>S;(<V(ZR1DS&e0ml_R|b@CJlus>pgg4=oRp3)rbH>{)_BkvXTYi82aU5}uSUu&&vz_rG+8N1jhrAG$+s4naAv8TLFAZWZL*`l0`?q20etFeuu^E!;wF6)Awv=Eq1fcdI)+yP4Rviz%N`jHC|w^Z?oR89(brYdB*ad|GYLar?f^Ar=@@I;=-+Q`E_JG75jL4g46rTWCK=*nREY0}NF8hh!8D%zq14Lg@E&C_+l{$$x&;(-lK9xX|Bv(0E_AvT15Z?#5jeV%O7VN5F%}Xgo_p13yA9~sZ2;sp2U4*Z_8f29o|esIfL7WRpCAGTW$iB6P_TZPNv}1NK6Zy2?67fC{6&YIL#C+snD(51vs%*;*Bf7`-OTh`tGCpJU2}9xo*Gc3whk(rn{Q74C*nOvC}lBZtB6cz=6A9^0dd50t{L<+p2IMjv3ok58gw4BqvlWy->-wVNpVW}JI+zJ3GzlUyw&t%yinLxy2YO3?YnXSm+<Q~+Eh7`@5o!hwVW<6&Ub97C2pJ#`-Xva0hS;Y12UGntn>#$1z`!*|F{;eiD!vsB{fM+v}Tz-cHgA67Y%L#{d1;QDdFp9KFjf6R@GoD6H{Q48WaW*v|J#~+XfOZ1D=M`bO2WpPHUM#(x(?qs1ki7E;i!cx^Nm4jV5jwA3#i+G&>a3W6Q%bbCdTh+N=Iq+Wm0le%?uYL6A;oGT*EwptN!GR?v<oC}9xtlnyGmE(zxp1X%M>`g>@{J5B<(8(f~4ZD~&9kS`VW3Vu*}XTi5a`K?OsGj&QAI-Sow!n$GBxeF8LDbSMHm{Px=Y%s1csTbu3xPb)WEmrMITxUkj*N;+wIYeYJw@b~aOZL5#_5m9qsihD2wRS>(2l=ohWnCqs#pi~SuLY_p3m|Hd9g12=<iL!kxMQgw<Nn^1J|_ihr4RTdx|Dyi>_3Prwu1e*8V?N??<14M;s?mh+&#<TKjgcMm=L@;vv=o9EWS1|R<LbKBwS545G$%WCU+yCD`2$4)+mJ6DIToj60h7j>9{pZF><<u-u&W{1j!Q2!l&;Xm2?7eYdB`(qdA%tN3`~0!+zDZgJXj@S4Mo)SrY(|vsD6!r<ZFUf$hLWib`x|A~XgiEY6RUt1M!UbBB(Eb><LDf~8CDBF6UXrk~A;T0^~}lS=1)-Avby$J-3b+$c|h700(_@`dSsm}I*2YbD3bmW!6xD7l}a+UCqsb4r`;x0`7(j3(3DTBMArPK%i%D0#pTiMlN8lP58%O%B<vR_f#%7(t9OU5c1Js)y+VQ%#Hz26l*pXa4X~a>(@^JElh9-YASy>eHpT6Q$GyjM*qnAM7$5ns1%Rl>?``(y46Aqzx{-5&x<pldqe(qvpPBg95!j)v1NTQNn>U`XYvxR5}jMZ$Xs4_f;3AD+q4;AT>E<F44xhQuyFjzx<DS2)i<eD&V9Ys$M(cBsvK3gVN}mR8z;<QSwuWioYWP;=xR?tdERCIm5?cT4;Sm?Hd}<%jvOgo+z}y@p<3(N47)>rCP8fM(M<O1;XB~NP8wa?`s{UF|MfmxA5TTt*bgiLJ8&|FdvPdXjACE8++$0ZV(+LUQb0Ec|-#k8ZhFj#1CaZs)CGtrPHf`aS@b-H#PjuIu396Y#}0uZX!ilPyx(Vl4T2ngvZC!6glXV8QF6X3M2J~iI_P#+?(F-aXOdAUA|q4VLNeU4gaH?wvdPPVD(ufEGV(FwD(ZmGuy)yD0JhyM!YJT)@Ea=Af>q{E<p(wH-?e>p6=8|(Ny<2L}ng>d(B|2&`aIXq0I_Uf5|v@=)V=t5T`g@kaue|q}h1a&^%?NRZ16|N+mbTc%Nh)(x5#?%(VP{^(4Z~yfOXifI<eiXTHpa64N)Ae!Kw;9gs>-mo(Mc*C7`-GG*s@Y9rE+^S5eRAb=fU7iqNG4Impl3@|d!Yx`NoPhn%np`B~j07c^Z+_X;ED|2AS2Cq7P#1BfriI!~(1Rr6g<NLEJDqe3qSN?=sqG|YME!1ZM>Y7=6O;-D$^p72uu>Za;e;X1UdPfY6zq_+Kir)=>Dkhx<>q}NfWDq~3ESML$c&Bw7hu~<?#9mzZjFn|<*_rc)0U!P-9qG_IelQRJkVD5nM`kzxk-omxAKt1lpl)3DOPLR$d~Q2>YQt9-<_1z?o@7`fwdywYx%Qb5qs0%_dyf`6w3<E8w8wlTC*_?3sr0EW-K<4|c!_Ug=+c2it~dWAp1?YRCcAX&$(icKSv7z@Bq<L_iIf+3)5WQ6OKgXv9P(P7&cU)Hhr*!!ygLl#g@P>M`7bm>1I1Ut;K4e1Jh*<ZzQ1&lDEYY6QRf7lhx?O-X|k{po@>P-$F|$X@!5xL1!n9Tk0=0`5YQ`z(lhS`balUyB^+kg&FGN&Yb|mIItkYs^v2GWO(_PVr=cdUPK{}bUUfUeaE)3JLQ9TqS0Uw!!-acsULc>Hi-Q7!OimTT94CT4b<dHTWuGX&CDzob${LV~<L%H7(O=%Qh86Bha%79&1;o~DY`y}^=A{v9pl0fbd&*RJFwKC9%Wlr__4J1I8?C1*Pp8wio-+UK{ceE0qo*Vq=<*R#DslQunmwqbMF6rqT^evX14LrqqMmEA9Cg3p+1HZLt#ONckgX%@aQ67pr0(79&<Jj(w93%k=TRt*K!x5_rq39TxGTW0q%iv&;{<tGaHq*Pl;UQ?6P#&Nmj*_qFnTfGh2&P-mnP=mnMo?+aI)ye;VW)e5k`bNF2ViP1254h&v=3j&g<Aako3wVBet+L2S{S0l0Xbe{@K%Y=IQ53M=vV&=FnTrJS)PNdt#ZdqLzZ%E>XzP!dTV6>sZ%jJ3M3`*mZeI_A#e6+yKzt4cjfd?%P>lL3r1?$)gK=b<ilG(137|INqD#0+=W8j8rWW@^p>~HS?!<OM=L^?fxDumTC$%x;i6xPe!)~*?MUa5DoRy6Ib%+@FTr+gri96gs@5`D@3GvhmZEpiPn;^w4ew8+iN<W_=b-9S(~cEw=^fPLg@HtQrQ}9&k=>Bh`EZ1ITKl*(pZp%j+#4Bs;LMSYx=~1ue>JjNh`wgj3MR_8^cs2pc6g61itqO*{LTS7*FXLFUN2$C~S+u45tGZ-H<;e2>PV)``zGkJT)8u)EsUpd?X?tmLiAvCYPcF@2G+qn!k{Q7nk5qnG@58S}X$1zMIb0?z6FmDnVwov(3_EwlGjL9>}QeJR76?NI;r$9BLbm)NJ8U2#o>`#o)c5k>XXBN5|&=VwL+PZ<P}GnqC}`QpP}DSCi6bDiar=)UCSi8op#pL`-#E5$b}Imb>XhS71#r2U8$yZz*SYw3CCLg4AObhvL*pFc~9K#bjwEC#f~!(ij%C3s3{&rwy5a`3`X{F->_=^uODw%pxxYgoDPmW5U_Re<{e5<X)a=oIWN^^AyVr%H}9K^z~4|ttdGw=Fu*8+pa;_vpg2b@pntGdnP9X*5nLED)Yd}$!R%~&Fr1tPU5Ns65ATdz6E&M0rRh|2t(XRo#FkunNS$3r087tFFLIi$Xw`?Xpk7^fTxGd<J*1SFD7qhlY%KCQ_7h(D`^9{!p)!v9evx(B%mkbZi5qbAMH+PV4kQ=9a+C+0s8lOlA7Z?cs@owkZB!MPis>jocJb)wK$G}6NZ#Ipn&u3^Gizq;GU3%IcNqom|fBD{k~P3B@0hgsP1H8qT8cN>wjE;@QV`4U`@;U_6(6UG2>L&`$SJ|h(-F<!TIaiH;`r2HfQMaw(K|jg1>@U@%6L1*(fTI7o@lGEZMG|fQ!rpP8Q3ywZ!lCtapNe2E3%QLij#2)^sIL4+KIJ)2ZnmK(-;7$=v$PFu8Z{VX1MyZ~HDXr{E4iNfR3ruqT^>fC7jU`=ee(-TLpqp_i}J2+3}d6ikrmDSOCF@$TR++AGsYH8T7u>zOqVO=WK!K|zrats*N2u9xD~BNO9grW)V}hU~B{*!Tx&Eb>wUprm8t3Cy&ObJpF-VBU(RA5bs~oml(=SW_xz2R?mBX<KmUr6C%0!ssrrHSovqr8&eAFo0TmJ36!gkb{HJe7cB>Y88+eQd_Bxb_u^84T1c4KOs;gO}j~gLWX=F<J&3`QlJo}Iktu+2=PIt!qxWygEbmeU2kHXea}Lm*sC8qGRB)FI;we*bTta<|6BFUjBh&pxb5e*hsscP0_KE-sBZ~P^Us<+0<_7}3Rk}|<a;$+tb8cKh%Jo@m2?8~)Ccrt<+;#dxiwIYW&eI=C;I$tSM};4dpTow&meMjr@Ztgv(gdv3(Tn{NFImwlqucTupZIO=6;}CCJU-LBhO`Yy}r1T1K|K9gl5*Q9=_<|OpCyBUp&GFG4CDj5H9BazwKz<o2n$>kX_OvT3^zzAPDJ>vGJzrVDKbIJ<V~;;+ieJIUI_7AjvlZ`9MC`7Zaxm5<}w($xs^W77UbFEVGRK)x{eTvnVa#4HAqE@-YTP??Z4jWkMpni9}>HH-F(UV}X(HuqoY)r>}B??3(5fdB5hNx?O~kX7C_u6))<PI@kmrZ8XO{>3K38uow}k`m+c$QDz3J^)Pu7Eze<dTc}AEDnlSu?1TvNcqs<WC`W_XaU!F;LpZ3=;AK<GERS0e)*7>G_;KV_RW!{AWCHjFGpQs(T1DKo8JtL~iRD4`3SRh(I>v1bp&3_u@U)>ZH`bpZg{nU=aRk&!@9xSctSqHp3l;O^4FbN~L3_8}eML0Ssxc^7Mvf$w1>07tB_pvx(N-C<jkbjHnEAx@-rf0Z3N~-WPhxZa?^txHf}Z0AxM6Ti8~8q={jM_`N6IYcePFmwbiM(<8v-HYWYSvUlr_Cnz3eInNFGNQpuSkJ8EK{zy7u~`jKfrkO-m~a+?rtt)hQrq5}%ocMQI>rqcC=0?Wn9uKs3d^vPT}7?C3BMSIfQ0RkSzvDX3&f@bNkjbq9z+kanu3!FGsTP!vo5!RBgxB4T<#5FYL~rI#}L($!dl7ND1=U4G#>LRyjyQZoQ5Wt@8}c9t>gFcEu;=KHqvO6U+Qz5x@zu@zV$a~7j+^@+0kx!8XUkkklBNEmh<^1UN3jYbFGW&hC`S0`!gAyP6dxVp7xFjJm`2V5|U{_6yNbsZGdRmY|F^JB*e!azT-O~k{bOYaPY4vrMUU(BXd2bh1}C}a1~8y9H`<`Ml3H~RaF+@`MxHXtIGmQln22FD|FMzsSy$(8xV9|+;*5*sMElEDQK<kCl~>7%M-JeJEIhs3;h!-7MCaA#(O6l>wx8ftiYd<9C(fF%|I%4844<H2_a2rmY;Xs+-@9oz|pIvHb#uH}LE7G;saZi;6GOcT&9O0IA_20ksz`ZvV%Lx9vFike_VB3q4nv;<^J3<x1qWKXv!W0BjF{M{q`VbE_VlreyP_SWfU<k46ouO$I%hf^M|y*(sBfX^6^&6HoO0#F|dV4(uuX`D5rAT^w6hRiF_C?f$NrhZtD#U1@>>H2IhkdMWg|Mr*NbxvD8<MmNotkNV}<t=u;@G|*yxCFrb$Y!jJTL2nwrl9V^RJz_}-yc6j^-gq`al<7?7s>((0IgpK*3{J!-=Y3NP1@r3lsBZZ^&2?!!dBv?T^X!*0mUN)7Y~_uT+$2DYuqf~7Kl%)QsZKm#??6_D(7^itK{_sAiAa-c_9$V<c)&H7P7~y!77t88yMucvPW{~#`Km_DXEY!W2dzS*xt5=(&l(^MLG%Kw7xtI!()a5a>q=U3hClY8<Y}qU71T8m04ou;7VCoH6Nq;ygfv1{W|Pblo{9$AjT#zAl$Gh9?hWfDvI<+n3fbdffp53j)>X}L0|D><|~O;T06NgS6F(mSu%3#adYapV`Sv}Aszs41LINZvqDqrd~L5IqBER$Me`JGg-6Kx>kRh>(rG_%&NJ&>XQyI|BI8RclD&)GBitIjXBTTrYGoTlW;^GsEziPT(P6k>a9JPJ#QIAvNbQF%X^JF{Dj0^qW9Ji%aAUkG{jvN-oEM3Dqy>ZcYpJ)E!fN9}Z+<QG?*!ivK|7%R!K^6Dh!080F3gCX!eVKJ=k(hGNH9X2WGlycMCkFM@p)pJyw~Q$P6SlLx!#;m&xz7j;7mJq%&0ea_$=id79{o2#IBcvzB0)KOeMt&(TI@F@5uU56yURykx*)~wu|qrn;Pr#kHCcyzDhyLswYa2gUv@rKzq($ZO=LD>PWOT#-h`T8W}VY@f0??MFNR&1vi_%YPyWbIU<6rq~7$=6Eken=INUDw#H!M!xxYCRk@Z=Cl5hZ211@JcE==%obc{ESoCg@w~(}rvkeDXRG`IC4gv8%OIZXyM?{t<Zb^wkmTLCr@AL|0vbI<H)K+ijIdT7S7Ee&xxJ0Epd3%Fup^b1LMMUK5`hk#g?sDkqF<?w5GnWI|O{f_WjM1gED}X}MP(7P_?Ls&vWk{R)XwX$xKBC!A^0ev6_$np!b%aGdlkw8SG)-t)DP|;LLy2}pQV;U5VHn*FSz$(*{3JQanQKOLPNu0Ac9VRc)00+#NVjvY;DeKl_0ZXlGy1B`4Tbsh4@7`k5Fr~txN5XvOv=$L%C#6na?TWlxkSmzH`O{6SGg{uaY`22#^k3U5m8;Q$UHaIt6^7&CZ<H7#S2v+6Mt%3vX_jcq{}T^@XlS5qnV7mN+3xil;@8v8V;wa%fnT{T^ikH*bP&9g#e!$xc*uPpC&svhf8{wlo~*sa~T)GrIRaFZt;Z#&xJb&kr>?wv5NjW$w+c?W~FLU_GN^I9UHF3Jp3nKYd1)9hzg(Icol2cSqi1f+jO-zfP_dzt2y&1Zf*R9l(mvJRcfu>ClzxvS>G6yjDLdMuJ=vfWak0r=95hW2_7W{ooqDcFthCz-<ZeJE5k9dp@%UdhTRpT3S=xZ)O+%*yO0$~*(Hj?yuOQ5GEOd#Ur-ZDeB|vhirG{q6eM!_E1^?!*S*xa-|TnX1S&zWN#UWu*~|o{5I}*ES~?wxWa&r2b7%<meOhAffgq92#>rUKgHjVYxd9WkdhnjkHH#^LP^XEuCPVu8-hr6XBEiyJI{cL+p*sQ5^agfoAnTfl=NO<#a|#0#h3_$LwNcEm;ggNYv?ce8`{eU-Ia8lRr`-AF=|#$`kY)CJ-f=|1!4o{@1HNU3zq(qd(IE;Lsb3MXF#E6EM|^CMoIyfK^)H7#6afaNa@A}ej8-63LNxlJEt@*0fo96|d4;;;Opk^^uQ)7h6k@1Jt5J-X7?UnHuoSDD7hFC{3vgSW70W;|zF>)dFq;Y%_P_fnT=hHm$eip2C|8NsOI>qvP*i9&6eYa#2SdOx_6nIk^{~))pIf_A8>y!uY2rD5f`{BoJdK49XeboIOBNN6Gq7zBk~PsYOeXFi+4&^sz)p2zAB*g;b)xp465*ibm7riLgACK;V&<L$R{)8oooC6aKCU68!c+2wUhr2vlQ?_?K`_F}ddE`*coJ2g0;xC!iFl0SFr3??0t_5igztc72eMa(hy!d29+9+D<MQCJP-Y4dJ8?#K)P@w7*R*e4OW7}JHa7n1>J>`N(KMD=c<no9IRR11O(p&KpT|$oZtCPZ>?5&8R>lS`x~DINJU;zN3-T5mO05-@^t??^6myi5pFBi4OuHCPsnog<YSO>&6)FM8R@Jm}fuEHSc~u7%P`uXkv8VblCkL8&nqbCtmHQW|lIWf%#tw74<MM=vgTRH7amdi(Fq+T4F%<Hr?^XF15TUPx<<?F+J^;FNm_r!|%-~Ji#X^eEjFAoZcG9mA8ZQ6G9?Rs=hOP?D5{*sUwt7?xYp3@nwa`4!j%IV|3X+stLwvfuzJTWO)9h?nG<?h;O^W&<_I!Akv;^W*BudS<q4YLV3BYE06Yh%99TT%GJUV;h$w>>MY=f;0rxT6nIUR6$fZrul^j$-!r!}70le8Pf?+If}3~a1dq1W)Gf&96`@9V05pXt>i(;{vV0SgsAfL?nB`4}Jt_t4J-E55IK5Pzpc<|xUBqKLt<S?IXDj568M&#0QcSO(4_cKm#$j{C!JblQDfkR&E4(}4RWDhvd-+>QOD>c2`?q>y$tr>Y~_h0wdqXFqxIji^CcWEi|zKhIPJFuu*?Y0cwW1>boFEgrF$;oi@y3K~Va{%4fGQ@!Tq!=s)oXeDe%7P%%AIujaQ9C!lL;%kpadOTySy8z6(MDQb0@**>d+chk_pn&Qx+Z{TY)iNGHRYFt#f(8<zGuqH5W9%3XpIOM&7yl_)dcW%D7UGe0goRA#`ZHiwaI9b-`F%Yg*Rlv<CMer1th2Y$_ls<7z@V%8a&d|z_y~dHt<UMt?KOswGxw2#We~qBp(BkleQX$`k1B#M$n-MT;5IxX&&7{qNAFC@ioz94gMKMH5hmEj2fOy*d@DkUq088v!JJAHQSjEjKLZoGE~t++>z`JVRMci)Ty0o{#1^K*`%S#pOi}<vfKwjzA!-stu-vK=MjbM>0FVhu12c<*f#E}#K_vp22|4TSb;2?ujvj*F(z41>xN}JY7ZnNMU~9v`ZTagFSN5Msh}RqO!4!41Vx~-8@M!#y%r<RV;lyre^ug<5-#r`H@kzZfgxY6ZW+hUSyfOTGv@cfa9Cj{Zi7eRNXG4)do1CChcvES5Uh<gqm`>RS=1dQHm&Z)j+igP)j<%208sUCFos#MJTs9fG|5`+uLiP=S_OOtcu7H&G``9)Qq>s;<RDYu#w|uQA2qwd2evLb)bvOm6L|Hr3NkL=+6*_S*(|s;>5jOcnG*?iMf(6CDQCyfsOR-I}Kk&IcGO}(w(qELK3_YYww`@(ql*P<X*i%SBprh%`EdbDM#4RIbgq;jKx8@dZ-jH*PNvd!4!=edofF&-sR5(f)b|(1UdZ}>lOYUWzc*e(fDKQM4Q%Pj}kYft2#7ZrL3oVIrY2jimUAALq#5?6cJLgHYFhk&<k92uYg8T_RZ$(v`dx);%o|KPZGnl`tW-FrHKKxzZjb)#Mc)CuWJB&E4<47i)BSwgiAQx*TE}1ri{FSAR+r9nPR)}&aVJS~X7u?Ff>hz2akqvIe`)PSMK3$^9HsX|JY+&Ww-n{>N0mKC=s&`y5i;LMs3sF)k?jSZ5{9(ee3ED`aN&j_4O}!)D2RhSl=au@Nc!dRNhsES&ZR0oQA$vG~PexDO6+m>3HoX5dKAA&9P2GbMV>DPqbke8bv*#5u{Bm$EjVD=SYh(hgT=O&fo`Z=yM5|T|kx#8>eK_%9!kp>{fzn+4y86(}g~+RB2`oYuiT6+fcONj`Y<!6a{8jD0$>~|pn~EueKFUIWT(aF3={Plz!L-O3n%qPjAh8SW2T+YmEJ!(HWASOH06pVkIMu8Edn4l`o#g`_@qH0Gt3W781&ymVg$1X_|GOYG{x-N2`vethM!uYR^C3tZN-b-)mpPRkNQ}izd6`;l$j928E;@+2ZOK#7x1wb)w0aUy_T?4_>{ZnsjJs)7<<2KpmJ`QJt?CGca07iBPK~kVQU9Dl->~?WBIbf62o9?dRU#)%;l=o8S!Ir+4UP#_mNDsgiP(O;fR~JykU(ry$c(5Nl%nYx^tND-kJSZ-4xs7F%1O6$e)XI}lo;8%%AEWW5|TUY<GG3x-^u#}=DA<C2`R%UvQQl;^!M`h{1z37YkzXqb@|ZQWE<n^b-@icRY%sBE=FVH`e`t()#5C!qIG8H64y%4hq%@lC=^`L2Cij8lLD^WM+8y9vih^xN&=zFQu1?cGlt@Z$0N2^kH{mLD5#h{pZlCHYXK_rGI^Ffh~GdfF@q_C;1rRf(+Jh#ufb_*fuarg8Zk_chOx}UafzMmcNNxq{;A)&1?MMA=t^q-@Qm0mIvkHC24L?J!uq(;(tn=gOZ3wOq*s$S{CcO8X~ejq8O|v_P<Jj0b-XK%xr+zJ+h)~UJmDunS?L-KdH{u8DJI#?@70xNV|K#fzXhO?yJ`R^#ilVePc}k@iVe|1{&)8Zk<P=tFawz{7mJ-oJiu7~yn+Ze&|_H=NZ9(7Orc$B(bA+p)6dzmUZS0^8fE?zAb=9U5Yzt{*q#>VNg(1%04`>HB{wSj-2^jPaHRT8u^_+erVVN_zT`t&^$d&f-^wH4dO{_pNJh6@zEBW50-uVNkU4SVEhKKrqb0C2YJt=}X4mihpk0vdnaiV?GNRx}U|Kcw5Cg}~oN4gw4DpJla+*FgeSbDNlF;8RuN4gNFwn@U3rj(2(<=(aj%YF$EA4R;Fh$O|I!_MU<N|LP$DMvmMIp~K98pcZnw84|C?nnnl%sPECiG6(1_@l#w#k70HxLD8O=$nOedyev{S=~GlfPu8fPe=ZtB6Z-b!1Nh%Wo`fK09Iy)|rwW-$+6`2aMkxg!)aKfq+GjaGBWwT~87g{Tz?xwE5k^P-Ka>I-d^F<3hdGuu+8AN1qN>hwsi3G5ncv2p2y;H35ox!irn;)|Cv1<+fIr_c5+fMaZjoS?RMQC=xO4(N)4MuKj6V0y7Ix;?{$aI|3(Ms0%0lsoVp8qKjdAHoQliqxkO4e>O0?laEsfC+!%e{&?@pe|*mb-rBB0YF1<k>>YJ`Zbu6dIDoMLX#^W#HL@O~%TW~xsV|1w{u!-PV4Y-<(BbE1v8&T({3laEt4;&;9S!vwDYSUz5y@R8t3wz;w;~5Y3=%GiBpzh4@(I85(WDT9cUbie?;_oolnMcaVbk(~y{JZRpN~thf8W45U<~owvOHEia2<=bAy+~ky{qTQ9hh%0W|EZ^EXroEd->G5&;u&M@KwKv%{qRl9SUq_6g#6!6Qy8mE$KB^>KZc>G*-q=&_@0-w#PuVH~bQITBR-?V*k_+w^>3H!&MJHr-1I^)!Wy`r3S-k1rjHXE)W7Pg#i&-9q;hw|5%4xEhg$rM1`54xapQ8QqOo8DM1MjyU8$&$Emz5n2k`>Da?5-2)MtE-h|5NOgNmR+44etfbNZxRmqt@83~|7*!$PehBu}hkwhYE6%BeJ)o*OhR^*fFrr3hK)Jp6Tr=H}?qZr*XLUUq#c{G}1)Rk}}s^Ismg$^QEzUxh;6S~#G<v~TDB`a@P4j75goH8bQ{OsRC*YsJEl<eE6eFsL>g4AqHtWAVH3v7E=@0cpX0ZP7#_mO)V--*TKexa3PzwOw?(GCRokU9VjOR^X;)FUcZ;OoK!qPf9mSnx9JPyLWmc4T$FwyXM(4jSdQ+=qpC^S~CnSw74jB5tGkpBy|EZwT?a7P=Kb(1uF&btoB8yewTi6`i)o^o50`OXU{&nG44EB@<ldLne2s)^PDx&a%5rAM-f<k*hV0F^i$Hr51cowBGhRz7u)-f(Q1m=JuumAZr>0&7AMdeDQH)f^A?CNwv^YIEZ#fFV2YH-SZ4vDT=FKU`^x<KU_cSR(lPsRGqEFuOR5~bQy}mO-|9(GuVOx-5qlqTiwDrMR!@(1lkYq>fe|RQP>{6@^Bq{0gTwOcb948#h*)o0H)0nU9`+C650aTik6uvl&~a->J^lCXUP*ZM62n!_>OyWXu`2v+0xlU2!?#6r^mXs&_Mtk1a^K7YE=A72wM}JmKDKZxk74?AePD)e6`Z;B!(w&?rst&Ct+z}&;b0lI$XCPW>h#*7AgHFKo9;HnuLKkbI>fDkV%sJqr=<$wK*u(@F{WRJfQnSrsjN3(Az8QY}W3#FiHsC+l5nT>}eQ3*zri%ZsJs(mqE}75SqQBXcHxujyc59ns6A}wpb6Igjo$olCxTqgxmlzjB0G7ZejmtyfE{Ih9>0lwy~I*zp{i;eoq?PrmILt+6x=roJA{}Z|47<ZidHZ@0TdRGy><Ne;b0Pm&|q93=}iBvj#DE9^)8?{`7KHY$7o2g+l98d*?VEE+U3AQ3I8ZCB^5Pi0&&Q28$vQ$}r)~@foh<;CtS{&`_X*=Z8sv8)d7$`8&VxG|BTv#Yt26!SM?HvcC!lhi^t1;a5&P8_>r_Ea0E%lQM}vbh};vyt}qQ7M8LnaeL$HBjG;*O6-0klo-8*60xrq!4bE<KUbHI*vCs9u{SggN_72%297%n_Vt|)*ie;T|IO9(uHdI{gan^@Lca#fnX7qvD#_cOojZ6qtFwF|xtcN&9Tz6?`(I+{cUKX)|2mKc#=`8<*nLN9%Wq#hJ3LIj#@a}o2Byd@7#bDCOc!hbhDN7B4BwG~Uwso^EneNo2CdZIA~qrK@VFalD}V7?2&2~fNpv`3E6bfB5B|)#RYmxA7a&;}8gTZ$Tkr^PvLiw%*i^GwD#+BR?Ujy%W_Gq9oAk^PRy`xYPLAqGNenoQihQg5{a$7wu2*ysC3JSHJeHvqjBk&Bk`rZRg@%A9Q&k?rkZYniDjvejV4b6d?oCN39ZGr#)esK%sTJx>qf6LF8tt@0IbaZ<robh7t2@(DbwD{KHI)Q#saMm}#_oY5apY9ggCuZkQ+(u_C(O0yU%u3jLO^MQe_Q$#PANTa+BkOv3n$-iq{u_oUAFJ%Vew;n+Fh7ua1U8V@w0}yrc}RY3x3;}<I1)|e}c`IMWv-;;z2y(0Szj~;O<pyQWL3&OpFPY`5aLs2^?yI6uBvMvpH?gW8qef{$a@F5DM~<I;{O$q4LOOMiJ5xjtv#6p>Di`Lz<E5h7V-82fvJfFjL`fOX+(hBNYO7=y@YuiWmXCk<b}r$0!kf;=U#PT400B<~dr;9X}HhN9}rB2BP&)tz19k)!<aluKkqYt76KUSKH2#+z`{@ARbI9)Z_QZf5<n)F}X6nL~wO=@S6Q;%gLgh$QR0-ZQLs9ue*_etxPg|IZx1LU`6OlE~HCD8dFuiPp~)~sW^n<4zP{QozmGas(RkUg>XV}V_XS|o4|lrgSZIa)3#`9!1cKv^OTW~1DeIX$|>a%=VZ9%n+pYMI-s3!->*fWzZoENghX~EIMNVVphY+Eg!z7~!fno}ay?SNDx1h)9tOaEeUlTju^sFq>TRwy<%KZhCd)#XS`W!Bzyx;%<B%j)5i<dE;So&Ib=pa+>rbLV%Y&~`X@L+*;>>^>ka&`IWu0R<*_tvn8rUTWT;4f++;i0N>wj|fZUMD~H%5JTN<aT#M{a65_wkrzy*~8b|INdEd<D3R%yz;9$ABUs(f$$?z2yR8^dy|z`Aic(kfzWMqw9nzVbTvMrqquyXvrIB1xl&E7<?dXC<ly&)?n3u@S2_ql+aYdz%bJg?M+m)CEL^RsfKCN4YB4!=9O-~L1NAF3#d4Nc9$2_OY>of=+J+mj#oj7#REXd7(VR;8R?Pz?JOvZ+anwsqd}bd)1?BQ>#L?vT4gm*m+?brUc;<7J~p{bTrKb`r&J0p*81kP1w|c|h9$#LE^&GI$pSNRDdQdyMY(;fydj$>P|R0j(w%NJ25-~^$T&E%AD9&_0A8okWrXST`x}Pbo_^tG#j{>NEmK`>^aTZenw8SM;i}E{MCY9X$^bfEg||lVO7D{@IWc*0c^3XZ7)d<y<)bqAy|dE-UH799#(2zWMJZyprowDaFw7RFTu~X`eP{!Ah$M)zmxKNi72iWE3~5xP_`Z~;tU7r!4F4er7?BK1tCzxo?R#AzkYj%alqu~8Z_d~o-K&Qv`GD>v88|=UF~0^;QQ}Bm0E0-UKVwad(KM{7HhZz!Kz031X=vwVK&<{!43o1Hg(mZ@4ua6ax#c6FdA5ECWKF8The{`T3j^3_BUaerFH#Lz<$y&XsdgAelg<S2NU$aW-%?*89Vq!62vwWQ|JPk<*^6#VAr08o;Goq0!_2qvfq}BU<XZmiX7oRi;G(*XyBG6Pm2yP)G9@E;#{JrW-1B%LrWuG+D?#rE^yK=jGtmoJUrg$`?sY8i^6kNB;=?&^2p-f$wX7951`<*LwlOMUh5M#jGr;d8W+pTT-t1_Yj{L=!Sf96RMr%1IyrCE?3}X?8l&BUKoDnpME!8eEug!)Kfd6M732s98IGhO4?RS<-X^}2cSHF4vSgzwl(h&@n_l>>$`utH%_hHrAzzA|+ItSP#;iI2(lu@r5LLZO!{`$m-Gy9nJ;Ske)pIdQe=>sbQGQTQ~vgiWq=gm9A67$)?v4UDs<V-s5l2L$S0hHTQgb3R6w#ot3n44HvQ)aP_^rO3Io$u&$N3VU$c3p4$<M_0~i(-GoYp%K>>Jm+rmiII|_evaYBXg6k?Vl2Mjr<I-g<3kna~Bbm5HKjS_<+;tWu%mQ{t0DKXS_az?6Q>5Cta{6_fj-oM|`01@4(!DMw=yRAC$C&DP*F`AasH=x6u~*2&P?GYg?57_99cRWbq=a83ZVppv0B8{cw1}U{IBe``g}r#xat?O%6qaL~HVh()qAEm{A&XG{K`n3??F@WE7z=7QyD;9IibSETQ@TUyu?avhZME#BemhUl3|R#DtB@A$WCmX@d<PPE=LbI_pfx-*U2ogzt|!1=9zBu}2=nFbEhC=35SysT{>Htckxwmgy;wO%O)wjfps~zq0^?=z>mXo<_2~uQTDKKsan`(Kl&TP9U`JpT&{_sLe-eAcVbf9E+V4qPAWZ%ez?J!h3-cF)@d36pN*hp0!a5;0<;<<uo0H-5Mmjj9fY`8q>y@{QFAh)g93E&4}Tm*NF8n=k#B)V4CUtf5J&broSQIe&$86q?JNgyUC0{2*yV*nN)f~8_QErsk(jvt)BU*5r!e2l1(*9<~1W2enqE%yyB5-5zHc!hpcyQ>wmh(zk5azc_p>K$RoSl1Hc^VesIt3W#_zft7LMZ@&U#=A_s1MU+5MgGw0r!G)8!yRWdF4zHfWK64K2A?$ec5bNq&D;_(~O02Ef{_U*p6xYD|*W-+QOfip5h?q}NHA?p60eXvu4-Gb#<5OyLnknpGI_mmQa+ktYv75pYRwEf;ZXvglk!?BA=#GGcEjP}XgP5EW`(2c8Hg{a7wMs@-qlbp472Sz}XywcIjR1D5gFTp+j-=wItxnwsekFjtxP<Td#k=lkj&JsmqX)UkLs%yPut%I#g#hRiDbs-k^(;g>6y#k9$oaWlrP{n_oUI>ycIum2a_khral}tLNQ4MWR9`bWd0=dlY$F%B~HZjuS2<0YubYL^);f_^-EL6b*2fqt-9Bvmzuy!vSiAnpnymblR@>t8gk1UbgI!HQHVw8enIv8!*EFin$_3xP(Yf^BNS`~|urQWC1NHwIqDTs?`N&u#NO4^9A6^RptME(pCYQtkA!;{|;0tIMnQ~PROLO{#1QVl1<hC<~NKjO(%HN}Q5FID*ZCBO)DF`?CZW3L#J1}W21XWSe^hz&$^blVS}$*;-K?ceLbfW-Xb;^bIw8f@eQBE$qaQ4p^O%>(*}_OX4lWG7F_F(f6yF6vv_m&RU~WIb?;O@_Y#q~_a@(II*2DA2-T3G}*R{iU2$*#%~#PiW>&YZ#5ExExyY+XP`rXH(c_SbB3^x+{8luMu<Z;9gI-IRLsuojTJ<`gtAV{S(Mw--Dd?%7-Cs@-U@+d-I2<>Nc`g$t>Pn0Y9VS=vhF!JI*x?#PFCV2KxN^yolgm!S55Jn?Lv;G?lW?vUKW~Ea)_ih!T#dZ-860uWLf?Wv7=)_7!Yv32rYva-Ih88_ABBn2vQ!<0A#aHz94snp2=ZOJH2s6Bzq$Qn6|+dno9Kv&dinJZn4ybOwvYxV@qT>0P{(iAFZjFW@|#ObeSpDn|)?;<(O+phVj0?he6kj0DWXo!3nty?3k^lcxpj>r#W~?F}(xS5P}bzd*Y%LH5WH{|}G^@`g$D9*Qzs=TaipBuE;A(YxN_jv6#`0O*(QR9X}hvP!1Gwx_5f9|JQmk;8{oa6Knq)SDS~HSAvL)_6M&cmz>2KngzR8Sp#_H6o38)mpVlGtsVcBNPFo(6!3{OvKjikt(t;slCOqGyim^l~6GaSBM^u$OQC9(-#KfIcQ7nzymLjN#^ZoY>K^2-6>CuR)LD`H%09v*Cr_AG#>4h{q1ud$UgpIb(%a>ZRTK#L|oRETpc%|sQg57LkFltD$<e@h@f%?U`{T}V$y&5-{$y4Zv|{nNRF5gCv6Dz$+*jEdiq#h05zO=vK^esLL2XV8^mfg^p?j{Su>Q0;2A7os7z{tbU~%XPf2UDPz+Bs>kSk+fYpWgLc{LFls3$Ld{~1`&{QyCy&E7=W?q25)P-TBI;l+Yv|PN)2~)oWl<S@rBT6W>7BP;G_kb1|rckcElloo?LDQPmT3>)N7>U*;P_9pAk9g2@U~cB#oHY>MgFkYz3uvt5bg$<Z=M$p<a`IxJEB#jYR6={NB*5Ze;CZtE^$vz>L&K@aI8g9gN%bQ)!b%F?hmC4!(2n>c-IcqbMeV(dV%r4%OQGLv_Z(JotC{IpA-X%>Ws)3^H&21jmjYeZnFQ9rom}iVfNaE|8tY2NaHi!E{8^1rN*xk2#QuKI{EBQKTY@=tn6np0VSoWPz~KYbW1L*v-1zG0r8P5Ty?_t`#x$5IS}<B6wNUug?HCDOn=9$%?hWJEz}=t*Gut^V3TDwf=Qn)vYe1h+>3fP<T?;L%{16ta(NWw-Gfo1zS2TiLh^C<(neb5jnMN9Oq?qafY^x{tse{f*DV!Q#ZuQu+ISi`T+C*&SD^0i}3F&$;2F$DAh+)@+di&@B*b{8PpXdyNaUjlav#~2dU8VV41^qOyazd~8g;%Kt4yj{~wHa0>x2+6vwPdy-G$OjVkEv4^Ypj4>`Y}wz*!58`==5OO2XV#XxC2E5?WT#{OyWSr1*NfZ3;)<Wf^S6nAokc1dWReRI|jJX9nNYfuR|9EJ5`9*b2)+rw9-J~*A%q}?F$s{u`wM23S0=kZcTtKl&e{k2rM<GyR@iyLw9tGmu){Cx;Xu(Nv>M?p|*0}=HoVBU<7K!<bFo^GNbigr~$YxO3dOfGvnUPWu4uj-W&5nTOdNyTe_MlAZEDt&X}k@b5jfOi14lZ%*-zMpS8FRnpi^lq#Is)BM=#KcmIoYj)oBGk?3BOOtR^+xd3WC5b)r{^6+g4Be$(0d_b#MGNnTi)@6I)*u0MhK7I3SWk#_9s~P&@1`yP!INYAuzt~do!QIRWXT|Y84qIh`bNG!cr^*LuYm@=0p)cMmugXahAHy+LG7`5a9WO0sE*s&v;u1X^EEDF^X^b$^udQrht%*+@(sZTTax8}oTNIY)g6}6`TJM@$<Ov0GvC~aY0M`$e$zRSo=@qowWL17)8^I7kb`xBY{i-@CBtM2GYmF^>^Nd8gp5N<!d894;{c`>&x0(S+z)=|Bi!q4=i-eki^7P%7g*4%X7OAvy2bugN?K$6{Q$OYixQx7Nf2LlL@nYp^>r`|sty+$3#|fa#)0Bv;rsq<&0!355gY5s{&N9igA)Fsg=R=nmiJ&nTU9ihsAO+W4N?tEfOr;~+ev&uMBmcTag{PTe5eX!~-1Q`eBV&?6sPc;y;(C$*XEUbKo9X5Ko6Dc%8^(V@YDt)tPY=V9<KNy$Y4;e`ri$K<Vn|eoxQYXCLQQ8;LzjH-TmcT~cE51+5l#qEP~n}I6n*W^_8Wy_ux?B+<iYDn+DCEfaQ2_txIHDaZAb@ftg=>}gb&zS^A6c*8FH{V8X9ap{#DcQlp%}!=2n4%gCM$akXff^qb(gye2j=)tJgr}51>NID~P#I8_B(p)2skA_!BakJ6d^->Pw8>Vy=4eUCunY@y_sCB(28`Zcz68YO215zzcV60G{mlgG88xoP_HCe|BeUcolhrv6224khZ-^Fkdn`$)w1QFAm;(*8ujqw>u@D(O8{7${9UJoMUXQ3$MDnb(vUl-1A(QkrX0kR}{5``?iIEOE+H&8AHn|xNZTm8I)~EN#rb-d`G6CVLi~OmtM{h22e_8?h*(cX2FQyNT_6`*n;#|_E$2(=mThtJ(9HyqL<+7vKK9ye7Q`pC&64;R1YXf5|T6P%il060o$8jZOz`Y>h1k$O{mmAi@hHfVU~Yo^2Lr6QDpKNu<-tdbq)3|eqzyifXubmq8_&4R;3lZi^PlPZ1mzhy}uKU%o65o^KDS(5aq&G!P9F6M~5#Qlh$hExJ|Z)c-5;HPsLnH7H8pLI8a>04!Nz|a}W>)V{|xvaXk8NQU>v;q-?uQmvKKc-6>MbB~NDlAPYu5*_M|K6wn&&_%6^La;Q25{n_g!0VTq*<PnG&FP`}z{h>qT&BD0RsIr!kc&35C+yUvrlUPqf^je5S*G|?~RJm2cd(&SzBI&)IvlPr3dpcZ}7SLLYR-!p57?}X49tS3L$TbW&MJK#LjYgDR1$k6~Y*%1b><Tq+(=)@kK68V1`K%*dz6!G@G;EA#1}Y|LJ1mfT@GB|dWOTUZbg5|lGvzPaDSp^a4n;o~Gwu232!I%&8Zhx7IT;Nm)`?=6GJ6uM(hI1pWSiY&ViU}TY{c{iQq-PLnNBTe@j=LvB+`FU0X~;g3xHS2t;Hsb_M-*a7~w^Q8QfXaGuZ&2@#szY5v^Y~6s_Uwnu{@VvDQg3dv=y&gGLp|vKhJ>&=v>Z%vvHGgGTu3if|l%VSFBGM>F1i!Wm!&9lfZO{17-dC5IFPfq2_tJ8@I=09avfG{Uryo{%ErY_PSYD*M*oR*JM%r5IQ`Qi^Zhp|-w@mSIz3n%cJ_-<E}(Fn4BMEwSP1x0B=gx8Lb7oM=tP8_CusPz|i&?MBZ&B?~!{og5+6W^AzfQR#$NkD=ff*O&_GEo>NaJ&eP#7qsr(XdUqry<Hw-IU+e_m>?-ku2y#>ijpfRB5}IK+93i6-#6an&T>=xj`Z2&LcAgjEA1&)6|!E&=+Tl1@TV=iLtat-Y=VaKVBof;F30AyPUx`+nH(^72@AR)ls9X+V4emFNXENy@>Y<PfErB`5pWG26C`IWM~P@ujq&U-=`4lG(cQaF4x!qNvbN-}yLUL{Q0OWPLANRWK=V`}{!QYs+FRB_F75+fMFibdXo)+Y(G7K8u5OhdDiiy<X-5i*2NLz8Dcf3k20`|p3uom*X>9uJi1rPkD>^OMSdGM_l}q_y--RHYcBZs5!QH>3v#dido~BO;Q_D!HLqAY;W>i1)dA=1yo^sC(Ci3jy%7G^yq;POWr!=J6kk%-W6ckOX1cxgh5~}5&!xhY@Irko|cA4yAmP>5_HV3m51Iyq%5@QlvT^rt%arPtdQU!&C3=UBIvV(Fm5+m*NF4aPZYR)hy()<Qf9#i&FHfNp4I@5W1ezD=@s9q`$`{g|ywkDcWyB>vUf$nOS1!iKjC17W=uM}xf!2}1yA*HFS+JXbKO|(m|_ruPn^Hc^L(>A1$EN@6#jU#EPvg#uGNl?%`dN@!caW$sN4Wz0JM*fcB>=e!Y!MuH{!D?bz8=!49bEOY(Vp0&5EcVLP|8U8b3qkA3!l7@4nj<WGiE&PrsJWIE)F_MmtP>^BP&T5Q!QNm7)R@%+b3el%J|aWAy+bp4H)%moZlJ?0yqBA!NTD6a4*!i7@fNIKvqWz9HCJUt@zWYUN<Krrbj1WW-Vn2Ll=TyP;!*M%3p6z$e)zA8!_3Kz`Fq4wOw1FQ&?t$QfpifAY;XV3+wUadv-?Kic!@%agzr1O3!kJ8c9kk^?J-LJ{0MmmS-;{+a#q>T9M&)Y1U&g~x@Uei#w8f_$@fAJcvyh?eZ~y6pc#CE5HyX~3|w`D?+){g5$)KNX0%$eT5`NnBj1EQPtS_s*FKN7@>%0QnAW09p(M|svf4<w*=#?W+j!OV^aNe7TfcAwJ#clViO7LN4gMCG2+uoAT}s~(6jq>!JQ6t%aCE9HxABcJk55KfJFES>m%ei=hPey@5ybtRpyP5Q+UK8>RO4{TRgV8**d}~SJQZ2Wls#6F3Xyj-AL00%R|FB9YQ{WY>LVs^oTX}bF+5u5)o<)wu~yYt<1bE&P1&kcV`w<V)@n9db>*&1S$J0wILYa_d{NHM!~&rr5;=Z@G^5piQX2Kl(g@Y5mr&Q>JGlhnez%d*#X;dppnL!mrtPsT>?&?`T2zv=GN{J@My!|aE6Wtv*u-%G{RPZxr2S%b%@p8IWRP|*1!<QmG%}Y$gmhjW?;=@<zc?!6(Z>-hyr94D&l#NYm@%R1s#;f5_eTGuu1c26Gii6IwG;uNkXeRm&6hmOdP}qnAO!I7u|bI$Dav#8$ejPE_^u!}L=6hv3ET&f%ntS_n!6CC(oH1;PQ+aDVqhc7O*Yy_hRD^&!)k;OK!Y%P7dU456OA-IA%y@j+2`p0$k$dR{%kVJkp&h76bKD)1f>v-sbdvfK}P}D4K9NKBk*OEN`=TV6x?}iGAmRaH(}gH7fu$!+^z%N9y*Xe){@OGLvKRau%EbDWkn44ph>*PLDlz%<$zgU>ecSMhx!;+o!_f+bZC#oz;+&Jb616}4H77Dh(ukb{jz2mALB$yzneM$wSb;ksnJ;&Csc-jsyR#|xi@LxmJv)sG?M=#Wb6bVDWPyBM=e$i4TPXHx7j!v$*i8?Me-am50W?<?_H9jYou`V-WH|WpHSGcIm}9co9+u~9mmOtA`4@QUAwY}kH4OD?o=|B$9RT7t-v>w+Her#>a~qk%+*Iq-k}>>iL!JrD!d#8J-Q4p$1({U$NCAkLD{-f1GZB1=a=M@>eX#@k;hnZTE2j23+azUq)*%@nT$x>&E)tCr@euJV+3_<Kq>(x{4IAgJcwuo1RocJupsFh1lgk{NjS4Dbx1m8c~2peW!Xtg@u|Jv<NHwep8IxDi!Z>k<$+UrPLTL#uT)-6t753T{3HHwuz3V2f#k|5AxW9-UrP|%7PchtOAYp5p@{>DS+wMm&G|A!InVO|+nF>+HkF8ns9c=EJxT-$rFL8<kOavCc|j2qme%}-G9UIpPn2qp{B-6Kp3-zwbJ_?vNg|Gxp77PpxoKdsQWt)^P<V=M941^L7VcKF2H|bZO?DS|Qz8Bv^dvG_`KKX)8ANSw{Ogmx0DroXv!Nmo*67GNTZ;FYld8c*Ib@Da;&eKXDX-oG0x<d8!+=;f-G*n5fAfutWEzm?2MEYn1(+J}Wu1uBprBAES@V+(16gQJLqw^N<wAr3w)?S3Z@O>0o`n}I;~o=f;hiS5fLJj`xofl$aS%C+8I+r+D&C<ps3e|+2P}Vg(BPbPr#_adfDZIjl(6Mz<sMCeYL@B5J*FA_IobRe*z+|D?I3!3_F?TvYQVs*kd;|vBisvP9G|GmkkzO0_a>LX`Omp`<mpfm!s&-Uk$Rq)mpcNK2Ij*RH54!1H@;~vWDrDemB+Aw;n^75w0hu)$c>&=VBG!h&_qyJ)cf&?>>s#;*J#*phL*t&I(!8^44!GOIWHu?jb_X%iZ%e6BbJ1Ex4kkT`D0&cyBz=;jNV+>y%U;GD2rJZXlkZKBF~3<n65hPD$dT+d)~Z!a?WCa3lQ|r81f&2fWlIetA!D#yxU5Y#hj&Sw3&PMTS5=#3|s3tdGBWnriJv>&``Z@Z1(j0;EF4ha$mx10X_u>OaXo0O5i7|w}a3{Ldy%h(#!{v!CrWM$hEtBz8Q2iRS%sFt_p_vos{w;lun9!5S>oUL+KWBfH29iVU0KWaIG7mpb+G^Gv%4J#1^?zc2XeDN1iJsHDBP;z24LidyN*Z!58_WeA9)Z03KfgELQYKN4m!L=1gf_de=UBSQw8O+i%NFge7CoS2|cl&`XWrat=PYZb}iuc{1v*yR~HV#Vjh-GVnX>!Fva6i2>?KOb$8#v8V$av{fu+e^qR3@lU{5j8XgT@Be>zG^V&CA$w?n2>$<mmq>z0DP>A2G9=Rsu)7tis-RF20@VQ30NMcmG$=++u9q7sspQS1o7vL+X>>@TqzgVS=)CD@Y<P4O*p@)-jETVIKmhEoC;^xNEqj2Wc`6PM<um}9t(!;btkqG&*BI81VHoz5a%{+=mvVA)LV&cLP^t=q1G1t#9pgVs8J9Xc{O5eJ8cJTiOc<E0nN;J;Xrz3sxm;vfYuBqO4^F)2Ie9EABtGaFY4P1@luPHUqOFyj%quh3WSF+7#N1~ftYZ_yFj&PdNaV&cf!^#~hI!BQYh-4VWu}@6amtBwpk}+fSzW2ls`0`KrH~S7LxLXCqo?xeK0iB*9lO+|pC3)s<Rw{pj$9hW5ose!^0GuqJf~EuCMa=K?(J@AK^=|-eSA7x#^}*g+ZIJ03_$<u)w{cwnN9FbaHC}ni_Dg4kL)FmY*)e((n22w83}zb%nJXu!+cCKjl?ptyewNk@gX;byGi|Q{^`A(s-Ml*fC||`Y5+l@#BfQ7-x+2^p^)%+fmdwk2?Fj26Ct9EbV9kIuo6CmU@2d71ZykE6tG!dp#B@ECdPQ8_kxG-`M89Ien?&RUJW5-E1}A@72R2^snDd_TuNUgBo=0!T%nfA1ZA~o)>$e~MdeakR%&h8GB`jT8KzpRb=xSbw$@sEF&q7}Bka$>xH$SSE9<BO38U<H6t*Aua1wfivKFl>L9o%}nP6aSY+yWIh|{Wec_JboBL5m=s>4Hr^N@dAZX%owU+yWSomP|op@AT_boq3Dsi$8qosuWJlsFxQL189@vtOJwt0(U;4WIOPp-H)1q+sOFr)_+^psj*jlVJD)mb8RY^%99Rst=H-!@x&@s6hsYNu<$)Pe(s`hNJeJVOe1TSqZIlOdTDL$5APHWFoLWP5`GF@HkyTAkos=Nucq;fa9T{10mNBCnI(^QdNX=7y2qk8kM%K)vjeaWtB6TsxzsZNhZto(y@K2F7A5o4e*8B4#OOkEpSc+1x0185bo099i8aQb#bd{wW_K|hS8a2#|12%cQYrm$91~yDcH~N8%TTy>5bdB_wTs>a(ZgpK)fYy{@8RbYBI}yx-e_@?j~)x;iTMRx}P}5l^3a{2yfL!NNxjVe;rlzePwk}zE)ZXRgq$>RJtcm0tg5Iqc8vz7!n92!gw$g2_;#WCi?*tEf;i)z?cxm%m)-^CxE_mGQjDxZ&rilClboS?lr?2JHXJ;n_DMrN>|~84a~n5z!5>XfI^z6@h~FySNE!B6S)MW8xRyzh-uLW<cl63I%UOH#hqy}dXPtGD!Rquu?v86yCp#c7snye%-mOok|=slC+bVBc&HDoW&U-cI0FVF2~}b6Ce6ihL$&joP$Uq7&Ygze@fHeK$$Qm)y8YDbO-3_ss>^dTYN!eF5FQgR;rcm=M%2bVjt50e5XZsz!7^D7MU+vy)_Ck@)$Lc-RDQ}7WvIHZ#;#E4)e$eJ)e8Gz9$ewSy==mRA*f3CDW6*20lZ<0<K#(r)sP-cAVJRJl#)G>?KhSJ*RIem8g3rNWF9w@DHmzmC5H?qJuDw#>AdJbNlL`t6D-hb7$+HNsU(~uk9C#s9i(B^bL@9^%KO$a9hT8>UOMU~V_Bjv?3Ni0%sioOK0kL?7DHgozS`e8Ni$$so1G*AYUf3MO8>KtG(pSAe0{C)Cms_lR1{Xbk+8e`SCxqGjUQ}z7@ixBQFl&Yh#3C2J#>P*Ujy#4J#!NnY7cR7Q7P)rOjG;I87!#}XXKaX`?N|^@WGI&|85%3?>T;YP`5OAwxxs=V2kE?V$7==>t$b*!rJ%~^a)MS(<p>AyA*R~@`AFls@T0#iHDkOir*@P%AuSz2sHtHTn}vt&-Q#Mu(BA368A}AX$i0}M3bF(B#tmU<2>3K93DxD0A};IqqMnWnq6GyJK?bKO9ssbswY>C`O_Xu%%~3ebib8%V^4J8r2CCLKzc#>6z(8uxkWzdf_Vb43Hc=v$D$d+HIpkR&NPQ_&xM!eYRgoIYYk$u{G?@oA7PF$5vn)TB+n~U*!EB|aCQ;CBB3c(E)HakaXlc`PxaYa%kdKJvw>stX?W^^OwkV)C2OaYv38h~$^4Dsom>E>-w9vO_vX%&r!6SeHB^vGA6tlzdEmSE&k>`B(UrjPry)_)I<-+-nE#jcY|SJpahTrNgiYj5@Xf}~TwcNH28qqCVTOZT>cXOci22OYB?QLFNN>PVrNCU_=tO=$Vrw2_f_6O-ug;JiBFO8-vIxD<F&iuAhkb-BodW+3y=o<kA;N`+|7uj2e}~_6ZQZ1cK;iAuOyHu1iaqA+O8!o6{j_}_AzuTMd(^pC0-6L?=OI_q(Xld}_NKI~ZVd)$4qc=^E2vQ1SI2_@6ZF3udTHSdqlD^$AuUCV<OmvI!4{BeDPXei8u2rU1lg+$=p4va5x}*9VJ-#3f1dh{Yx0E}4?h#w#H#)Pua-u1%Ar!g+a!mTp|RhSik*Ql`7pj{{<1u1s3bY5-KJNsz|R(4$%x+e|KIzzb`ctL^aeqiFS$*)>x&=lDqT|>`~;PBaw!n>idS1$sD_@L`TJlj=Km)di3`AM|9;<bS?i)n&`^TUogA?Jvmv;h{XTuYd&Bb2&ai=o*4<c@Ow;@65iH)EC#L;~v}TQF=zIyTlmI+~Zhw8u_l#dcqkt{=MH;eD|MifHhiM<bMakK&OW6|+zUmKYRL0Ki1Snf7I80E|<O91|sIsU>P-m2iMyqz2w!WfJ0!DxPA*fSu=Cf%5Tlq||*k&uvTF-zgl42lU^=D9}=y~x<<}{1T{XITV8pC28ehD|2Vn7Me!x08d%_PTGeavt-=jiRh|2O0LWN0S(Lak$h91QW?^!zIH07j}%EssM1AU^Lk$3s?D?s5;!vxF5{d~%uRQtsk#7AMy=@c;UN4<?|KaCRfanH4+xgB&Kdj&Ihf`*dx<$@+dRaMfDqd6)TolfoF=TN%?26gA992h_$u8AS15qXhdv0z~?5#fEmiDqv>dpO?>?*mju&qGvxxO4G6sgBk%8NC=nRPi8fk3mg)r`&C9u(@=2-W~HV~q%Hy}aOA+&rfq%Fh^Wq7l=@{oQE2gKM-KCuZ&_h*dE4FuCqn{Z;~jf3kDbrYOO3ObOyL`T8#}(EgJNL8hCvS0$A-+2EPk4!gBZCVpgB`$$v}O-a178!(IRokYW;=BnY8%TW*m8*&@%wS*5?};3j9}zmPCH+euir*;DOh#v!r>!gNIQ~F`8AOLpo>bej?b|gix(ey4!S_Kxlw3%$LQPG|}i(%vGdqH`;wAq8G>vonDayv$HCrDo#RtF-rozTnakmeH6dI4PoIL{>qyW984a+aX7nt1e$JQj8`<6^9CnP`ZceL4(G`I!vLw^q@B|#FqIPDJYTsGT?B<z7(BU~>{P-0y?B?EQbCaW<hZgll)r+<>=9TWXH!4Wv~Pu}!Noge%S=T@%^{oPrHuR70RXIm3Vs7gbH%HTyWOJaWAzAhg><gmP`r(uU}*xeFGvk%ki1s_34`N_z!~IHr-ak#mLD>iG$A#WFbwc<u)nlx7GS~am&p+dby`QZOx^kp6DVUv(>E}FBRcB+q|w}HtxTH7W!*&}5&-`FXZ+aZd`vnr$0mwtE}QsR#J<HurOB%MI`I%?blc^Qf^~ML-#XL(olzVdZ-w}9i53&NItwcJ#LOcK!dBQv$3!=#Bq|#TP_XG-XiA~S2&x5|{|U(3P!XyO!2WXOUu9qZIM75pN>xXtM;zS}ee?vMrynS`3yk3GhWRUbP<xEJEz+24?@KxFm7eUbH4mjhnMM2W4??p>0tT4J(6+zl+1ol%7y4`E4`6K`ENOUxolKxLabnNGff)^)DS4|_QY*05LIzu4v)~ufF=kbK$D}I-_7_<Tbw_M5r%%Q`bnPfovcJ%y==Ak<{Tu>ga$Q>);-KP5b{P0M+(&yX+f6w2*4lN2w4fDUT}~7a)?br4`M<!63O$umoCCWQMQ-Wy{kJQgh$fau>{zQqCzdLSn4MbOL~ROW&Dam#OW?<VX}@NAU>OsEknx4?!qPM3GJj%{q!l&dW&jhZh!FNOWVZL}eWUT_voj>5^*6C_GE@vWao++RU@VGke}gB1G|pbUT6E^?;&mL$r}wmsb|R~YJH9{c$J|kz<V2e>aod3s0bYxNwkCwr2L2;(Oo!B0M|%@u{<pfzD(G{Y?$mG5!dHUfR!JmG6<shvlpApO+n>O3Jw_}P433dE+tD)-E8&&v)`kH|(Y?xyR}l=tO{IueUNH*io=x1<JI*yn<H>0I{O59op>tJ+SlNT;ZKf0_w&!?k!6H){Gf;TY8~e`<kfvYW;*0!dKG-&i5oi~iY>eBPmgCd6vKc2>gk$%>A$67(R8gCZB`~!-QGF(l0|yi0SlfZ5zOhoLt-%>}P0>4r@0;Lau@4QT@-ytq?Dit>SG_@hu^6fjI=8>BJsuzg#L*2R4V`{liXC<n*qJYSSG2K-ZArEMeB#ErR2W}uT`cxnK%UN@sp0aIJ8%7%JRS!rorv1|#IQ_UY`%J)WZ%9FZh$inVX5l`;w#d&LQUf(dS5R$Dx=3NY;6I`Fn1hWqMtd-p*6Ry8}LdIB@vk$09P<jLzNyLdiK-)58(u4%12wz`Vt^2(A*jUrteD%^xOp9s#yYFhA|Pfr|u<V%>pC`ut9s*P2_@}yDVgSBMow(=mU;#gE@T@K%!ha_p~Egeetb)L#O_i-g8-YX9IcOL!vEfgBPRh;j@DyX5PMVqrMTxa*mpAfdjI#BtA&>nW9O1w!U4W#AYJ!)I+So=M`NzO?XET;T45G7`ligNy?i(d|$0em`hH<qJJ>>lM<j7N0cPswv_Sqbpuka%T+r93PfsXuM8bX1+HxwJ{-C-aL$<>n>14TMt2egNWJ6i<HZ~`r43LF<Q@Tmrq$bWW#ZYI?1H*(&(hXG&vL0eiE;l~&RS_1duRw)d_M_xuL$v2O%SRXy0@xLqoJt``1k1wP_Z2}yCtYK^n-hJopyy?IS5^-H1G?YpoC71w2paP0caIxmzE0^KyoFX-<Nbn{I{2_T8$d2_v4T@j&{g^!0<i8p6@)tsniv2VWM6NjA0AmsodmfmA!Mzp5)7{Q=b>~RO!O7T@sdufrB<mS6H>Q)WJN<)65BB30ZMgGXS$C<n9@dZQ@)6>{zx$Zmzg9{bbteQ83gq9t-$_->cA+p`oBHR^SG_F9igL%*!SVRA_*dx_Oh4ohPs2x7VN&URM@*8{{Nkl1H1K2eS#O=OrlBv!3T9D$V<NI1-Mu9b#Jx5|jNJG+SwE23P5~+}0KRovB>I8=I*gT^S^u+v*|`9;=X#l+u#Y6y(-E>=J7viv8^njAobD!OQy(;hofDLI`)A8>6S#6a@Sl^ayIay2S8Al7;UoY=|J)SNTQINVrR=1LtXt-uIiO{}NH|;W$_Nq+h~znFveyN|#|ULTaI|H@m%6W!Qzxc>paZ8mj+(DORo66V`5iAP96Gqc*^3O8P@Ee_`u3N)0fb8B;j$N1%k@+6YDcrm;2kWUWo0AeruZgDo#CDhP%5FM=9nlEk@kr(#3NRgm0iy*`y<-PgHhd~$<TmPPGdN9v8ElnD(C16sY_=lYy74$3m@j8IOPgm<QNGYMFE0rq>(8%@YVchrxW?IvA&@3DL#8V*kc!E6xqnVwD<+9F39qPxk-)+EqnL-Z5EK@OxkLYYB!LoV3+4N)-`)H5~fz`}_VmWDt{hrYf<_8&Xz^;d%grMbm5(&LzLxK&=J5x4Y>6RMdX0Vx=JI^~{dhsY9fALZi6jJk5}b&6GT#I>jK)jBFIcjYX^0}dOiKZqG87+dT$lXM_dHeDZOpS-~TF2APzh$Uzp+O3jiVhmo)^clk=H=6o~>*9grm+O3HAbzPK>S5l%>-A>#pQQv?_V89q%EUCG4Xgs{%DyoTriAz0RHu_jOkXV|?6h%UTjeIFzUsD8u<iPh%C=FZGUh*TLu>kO)`G$T<&))%6=|@BC5&Jm|CmClR3;6@bxkuSj&jP?Yx7agC_i_I$_lk$I@b`fw6xZay63A?EEvPs7(3%nq_hDGzF-8w$fYK;=B1-V-ALnf5njNW**j_YWbGEsWclM@=<BU+Y)-lX$IRq2K4P|h)9uOq5JDHT!))x##59Z&c&i~W=j=-^(CTEil9ADvGe-it7N4cily=&Xc1U3XBAT4sVFs8$#FP%HViUQ{qP9R(*T*=>lPLmI;y<~$h4nn~XZ<$Ac^s6;&z3VIYjqrWd=|pPPpFHrCj<Dbu66u2mVFane%byYOv}lG^62T=)1Fy0c^`G~9u3XtR6Kddy6#j<WQ^B_Z&jVrD1$I(g0a+Di5l^vNTl+YH=)7AO>vnCdGQ#>SYRX%e7cMAn8Oe0jF_Y+ZXK|_FB3~%$DTUEBM<Ud%7VxayGhpzW<wm-@j<<ZKUW&1A}{5+{Kc+gUaLT#4co+_>cG^Hh%uF@_X*I24bha-bw+$&(F9fU-3gbm_q%l&<-Yc7EpDKE)|)4~I?GQq68bE)8qNw>h<}|vhQ~!#ZB}o7CWCHP^CT(q!JI?gu1`SjW(ObAmN91vC%el#JDB<Ss)j4&MkWd)Ht6{ADMp9o7oz8)D~*u}WnLDI0aU|*QBKQCH-ipY_ZC_vVmAN^Qu=ektq%#QjyQRgqkE<X6l;$0r#MZaEZA;}HqZx7%oFLr)};?pP(xk0{Ad!4kE(x$h)A+Rw{r-AApjFBoY6lo7lkeWBSNf@s}P>(%5l~Kv5AarZ7(c20<rK2PbR{{oM=ulcxJWvV|)P%Lynl@Os(=x)cpIg))(Q?@4hswB0-{gs6yuAkbf!(hL#Ql<NxC1Q)a)_rOG5RNb0LoTNt;df-BdF%TsWj?}<MXT**$%u}r79RJ4%E+JNA@m{f#`FQzB{EbyX@QqRNnMc|Gc+;7NJgAto1K_2_^X^DQV6^)B8Vre4Ap~Ac3-ij82X0S?0jf*N<VEskLSK$sl>88MJg7^-5Puo?FK+OYL124mgi33P*+h6@!E@aK4Su?)7d5$>AKMH}aB(hRc8?j_Lz+}*ybO-7<qTuc|2fXBTCfvPWrL2BsPe*)&VFeoFI0=9kWCSK*@n-k{5TR1R3!vRvOAJ%)#kBeR#yw?4oSlXc38Ukd?xIH(l)8-Tj!2S|o0E--#PrE}v%ao~DVtX7j&_uLOwVhrHA}EvcDIR_M)=%p)467MUyarx)(i)v5#U8QX-MboY{Efg<eUg4P;Q?feMlK1w}gYQ5;Ff`&8F^hF)NrP+EA=-l!A_2S7q-ViU=0edy`<53P&0Ghv|M3*7nsA8T*MRb?5{vxjGsiPH*Z?UWQz|skVjAK-Rr-K8MPJz)jty0X3v@Rfii1#p(9Rf$L+p;7vHx3zY!&$tPR?960&cFZWG%sY40XX$8HPtTF{#2~Z2PQ+Hz!B3R6}!UT0X1zmANs*MC0SQ`k;@5<QO?k(mdF>dI(qI=PcIv80=c<`ns#!;6bvX3vD(yd<z5lkzdC@r{`bPLHACH_;2YFSfly|AEiLkZl7gG{a;s=$=sZvb$*OobUC#l9_f_EvT5a@z-1ZD0Jk&`ZIrrd=3e6pj81_!dpBHE}`&!7n^eCMAg8s+!O)UCP<fIe<EhZ1N)BjmW;|&C`B83Z`)YN>M60XM6TWdS~kGOX~KVt@F2fApgR5PVx<SDJbO5haHBUK+_Zy$2f>JVi9pg{<uFe?=fV#h40+JWwdY_8!YvIi)MX~awvXLb%xPvpwcApf%`G<K;8x&t*?f;zfYR<Ryqqp-ev0<!Dt_ub$Jzk<-?BnXrei9R7`q(pruOg^?EnVeTvswuKaQc0&iR}4$*j4&f!@dSFPbT=&|1f(|;J#ZbkANx2z#13`;)(7s-Jbv;l9JXT5mtx~d;!^Doz*{#Z=+s!{@rbJ2>`bQNklJ6QkfhK(&GIbq8);KfwmruMRAhGlqi92qa>@qVSyS47{;f{$#&ubzqO_T<>jFFP?c$zwNJogYrzPNfJ=`JWsZXg~0}NMc|H69KAz+QzFwbX)@3$aeKJQ6f8?Y*cllvgq-kNliGs1dBf5@iD&8engu!Pb%qdG9uO5bD!`v3{LJZrBYLS9~+MDas}+})k?cFB({y^dP<{XNF>|)<+~Hkt5P6UPWQ`94vI5p6W7{@`(`E8&Fn;;zyUfn0J`@JlURk6y1a@gGI%mxM$jiFpwT?T5|e@`I|+-t!k|Rc>rH~aY8OFWLt@4m{=HJ`<iN#~JpZCyOR9S>Qf9Z`IoN3<d*M&X$9f=<w%hD5{TlO-YLpR@lI@8uhta#~>$cNL%CcSAX*4xM-xdpeUl0nq$8TSz?Y+C5+8nMrd};pYdS>Q!fl00b-6~mv2n@m6cszGkKY?Tww?SuJ&05u`slJ$RpEvzR9wtacyh0*C3`3|@O(}UW(?~TH<q^yALNnZQo*1$ghacl-pLQ@;OlTfgNneD$=N8peDI(kuLV&UqTG$oSZB}tL^>|qVIGgV@^Zf;XrWeQecmmUkfgrmqL(Ok3(f5X9lJ70cl_ZBvu&WBhT*%;ztYzA8bF5O-3r$#z+!<368S>GiL#$1?o?)-a6@Fn5!Xw|UTi5}(O}HMu0uOkYDU2h+@4XbM{ik^}p=3mplg%Wv&f(}a?y?)RarWlPsUf(8v-`mv6@9dHT(6{a?jai~;`g8xRnNl~wTuuvO$<5Kq6oX0m&<c71Sr}Ow-@(MLR~LFB1Sz#511D3PDP+_vJbtrgxVGY^NR;d*f*o71LV9vMRm`kMdJ~mwuO+A0qE7Lv({#Kq45FFm`hX=>1~m>+#Y`SsH4lf2}?ru)>m<(n7>>u*npuVZf2WW8ZtJeTjrIRMA@VEuAwsQqO-l#4bB#7c9WL_fls!J+jrgF<YIj+46?TsRWlLCh<_Nt)a%t&#cN3t|1A1-eFw&k%s_rIdXcJ|0RsjIWBQNW?AU?tLztMCl7(K0w7k`j?%gk0>pn=RL(@$enz-=$OZK9NrKAnGA$PRYqXT;Jvu66i`D@A|_7i7B;r8l%iiUvU&M58@4<*Jqi8%Sidn0j?{>Fp}^~o)+B9auZw!mGMQ6b(##0@uaG(1U5y%#s%+XxbnK8aWR9q@>9W`M^-OtJtZNV1hrU^{bSc*B+{W%IBWGhVa5$Sp=;)y^dHQrVyid=RMv`J6g(ylUh)Q>qI)Xw}Ja@$BbLW($TpsxkEwudM>{D|6{~9d1t*3DUQk2%=~edMukOD5b|ohz&e{i3l03i@GFCP($dY0JtbCSxXz3l(yhoX}Pi5=z>~xeoC#Wf>b<bi@Ql5TUe<Ya8)!yZyWKnCaXtuMdepv#so>*L3OLC7xn6M5HrQ>M1Iv<I(5!wd5s*<>U7(G5ll1=w)=0RFkJ=lRny2xij6<<`>O~sGiVU7lIclwsc^-g(;I@H64N_-X!z!g#~vm?3}i5yE-L#Z__i=<Tpw<T{xEnQvH}*CmfMtue>c=6a-@yS$!wvVcd65^Hf3qh7dD>&p}2M#NNK+P60U)sFlt{jAerC-Yp+x>D9(A6UwrA~l5HtF$`LCp3~#%&I}d)!&!6Pu8SJjCw6Fr{$neYMp7%f27WCu|IJ)PkK(+O9ojMwL2Pf7x4B3dDQ9_UOAeA`i{JAMVJPE=?K?J+V5XqyYQxjHp!pPH_@HwUo^Zp*elAgZDz*go=w35we!rmgZKmnY8_AY=Ue$Os##pe<%mDQluK#wx??G<*C9vMaYHsJzUWXKWRK7Sg-jd%;4ee`>A6L>{!?J~L@hA}Xm!O$h`;^}(?(FhuGSy;5)p%8>!I|w;jJg_wC@q}I*(h+9SE+kFGhMp_o@6K9%Ji_JYu$!Z%=VG~*(1HibwV46E%LY%o7Y$=+3!%Su`R#Jz%ZZ3C^=m=_NMRl}fMqc~za=<cus6Whi&6M_x_<~#UdI>6sbR`Uh&gsy$dLlD(uc?w)SBM-9pQ$I%#uR-3sL`h#D`P}InsW%FBKZxJP>pCX6=CdEWL*a<XWiCNbzHvKWxbYn*Xr}5=YDyE}Wo-WDm?XEby2{MjNA&1aV(oTn3O5o|s--3_QbA{k14%YfXMD(AJ=m8H6uvsjd4#GBm2;s0Jud5^Rw|Z+u-)aRKh1S8-S&ve7dBl=($X2lPl}ZehD-dFIwuPM$<~kJ$^a?zVqpnEpyKe;->5yWV?j)EZX4e~}W)SJOzZnv#N+-^7;g-|g)%v9$p|6~OKmGq7sIw)l6)*bR=`n<_GKzforFJ*&_>!Cn;&T%_V?(HAF_V|W-xfy+4M!l|2~RQHYReL&LQY~o$q-Z&Ak*h2XrowMV+|3+3J5HmA(t7odm6Bm698s@NVwLgb+B3O=2?DYy7;5FECknF7ep%&V+UkA)g=3x|L{YWeyf!KaxaIuB*uP{-<3Tac@;WsLti0okDC5;e0Q$LD0!`G=%VNrQ!V~2C9jkHzb(7{V@5zrF@7fTEcn>`k&I2FI`V=zA6cQ+_4kjv%i1I$30V}0vcalH9!|0Xc1N9Xx#6Rz)x8@W#P^~F*ytq=mm1&dS;OT7uMgV<n<pc~-)c&gByq}D*-DRU!7OsQBeX=oA5C@U%586ebefk}+))j+9&kMD3DardUgxf0t8az8S#?A2b1v$|1c#Opv10Xb=@Al9s+9kmT{SQO9Z0gQ*i=?oZ6_F+@YJFydBOnWL%5y_x}T0+bl;(;rPk5jiFb1Cwx{?_i%a31|r0JL$Ty;dqn0zeG|uZBdwkNb`S8@kj(Vy3*jjLEoxTr0Bn^4VA_33?*=<a${KlVN0YDmi?HD8o6l8l^*#(5KTZuK!ly=tYWbj0pF5K-WDI!_)?#-M7p!4L2U&x4ilHt+^92B5)S_t0OO*0^+v8sm^FYkk2p<$bI(H!rd5TL+L0jID5VwZPyX(zb2oC-~RxZQVs35XOEY8E;wJ0sZY};Y6%}{8lj0}4|wFwu5P976v#8MYNGVZh#(<y{p*-6(;h0co?&H+9h|@c0`*dfX<$Z7cepe#$D-(gH0)=mRnnTlJhpmK>#fmWveYh|o*l*9nMEfb5yVO{^p?u}t<N(&Uk&P+KezT<4PB(V#T)qj&77DXxOtqaq@6HA$xLd`4}XV?AS{6Rc&>KjSJ`0ryIUx(>&s{nS7%lGRJ%cgfU)7?mU-Ez<z8`w*2odSf+UXj=$`%iO3-V+`I4J*^lA89=<~jMO*%`94YRqDnl^jW=Xyb~SkH&lr4MYQ3GE{-C2eM+ZXPWEi(5P>zG<oPLv)ve4j*R`vr7uQK^SVbKviV5l0hE631HLrID~2J3;oZ>rZO{C_Kz>nY`gW0%^1U$7`l4qXDf<~&-0^nR|Cx>1MZkWNsY`*kIUQ)u^WwZY>4pAbVJ?@#O@lBmW_3DZzf?h(knSf!Vocl9~U$T&9p7#Az!U65T>mx?DNb-XoNU}&qh1N@PYzU@?dFWr9_pJ=dVLdv#RffEwDO%?GgCmf1pfxX&DCK@7VAu9V_MW2DMo-yYd>F(MYeng5jJ@@}<qbgw*8Kh)1N>UVbkdK1tD#WdZ7Wp?FA=m<|l?TvDkVu0LP#>^#gZGjk$BI4ZdY*W#ZZ#!XcZVpKSO15|TPmcxgaeVa!7&A1OD9?7L}lLIvwuc}oulj0eE6aa*NI4a!7$5o2#wVEiJ72^STe1O=z(GBlty!6Fi=iV*6>N;V||5`kZl)C(T?mVeG0*y*>4l8sb_*H6+4cl4=#cl}*M)o|-TMsa1OU?>=s63r7?Kk=RqT6&#CuZ_mIK?FXDX9JhIJua!%_HLE#;Z`)7>4-kg|v>tXOoUZYhblFb?Wt!P*4b!NAWw_5L+Xb^y7hM9#Hodc6-OwGw<t9yR~!gEYdn{#F^f!j6g%XaG)G{%7`hewsZ6<*J}^ip>%sfoLIb5p9<SC$zh6oBrDU7_6;$ITJ)4U-Mb53s7yO!Um`f_rMT$f)76+9W-PXO<OR{GqyN1W&~7znK7J@CDog9_gXDdka2Ls2@9%*$Bv+Cu{D7KJIc0abPbg{lQoH}zFM80E3q(a`js}9Hc0=@IEG#^jqq_^CK7*l}5?<LF5c=?V%jFNtfyX+TAZ+4Udz+x+u8gkVCyw49Fy2eP<=(1-txjOJR6_s)=4)msUj%Pa*nlP(D8KvCPif{3JR7_e0D%ALZKQoXzwr7oA^=P>0aX45ckvQ;hI_F@X9KP2S`ymoo{GZoUsu<4cozU2MHeaCOrH>z7E8Mhl)b<j#q^CHL~;hk^~i4l6L<|3aMq%ifpS(H^5ZfDWB!ST-Z~{%U0^(_3^^G<1%#L%DVfILA^J)a|MDnrc#y2$hBwrSxiJ8(y0-d`cdx;V>CoI-KvyC-i$|FfgH#1x$_fwER%m*74xO$|09Cv&ap<E^SkJcb8`%9oN_qX1AA0+dGitYa$LfpM=TE4HQp$L@IJj(*NAfMxkY;7eNDK5+`;2Gy%RTQV&S_KaLBO+lw;?=sCTwxpQ|X4FInfbRfNXaJ1CKP@0O7%Z8_RX<>&Z~Ai-RJ6DXf|AZ^;Km+0ZZCZuo=mw}6`5?s!3ENCOrw=}~9NHP$0Ct_YQ8j2s*VX!yalv-->6X*nXN&cdX0leJ16e^&l#N|%RkdRj{LG9W<9`|Zx-D>M8#NYKkl3!twmDeph1l2H5uKXfQpI;w}G0x=YFX+xbe4E8;UCt5U65Ri!OCLQ!?Xmt#gRI+DAzIl%{tbw^x#skJjh;%yA*L{slwca*3*?9}ze@Fps49Xs5O$??9iiOYIZT_Lp)*Lek_smt1=n4?q9>E0(PZ#cn@!r~vVmcE2dN0CZrYFbg_J+X~9rwg8_QXt3LWnyPwxpZcps^VR@{4AG!{$<M%jUvXwJ1Mr_d_}8s|{dX;fG7rLO-Js`s?2G@*_bPeZptcitgK}N&$4INzN3@U;7+SCc;luO4U03!9wQy5>SV&JY0f!YIQx3DkfJ**}BI<1=n@G_q-v^Gfk>aNTK0@Z$#j{qLJ?Fg8>#8?hVtcnU*k%YpJ$V{Pq7Jz9}Pdb(`F!WL_x*XapZk&ryM)(cB~rBv=V$uTF7gzXm4Gpfyj(TdMi7F<=rgF!U9I()#4KrXiRi1JJTIRO%A3U4;HhjJ*M?28;bZxMyFQAG}>A=lp^Ss`)$Ops*Uhv?kAu<A2l$QfJV_%{$&_-L>38k!{yDCC`{s6r?l)S>G1*_XaPv2!?+Q&<fQ0jm|Jb?LQ_tL`?5nKL?Kl(_%3VL~1yRk>6}eq2B;@%_0gKUYO}t;hYEYZ&o6|MsWIzR7Ey=)X{$V*H4u>K7X^#Y5Zx?xwfe`krDsD37Viq-ayew(h#z6E%u9N4$!*_=k^d(PL0q1Tw^!0l&0s?JgWQ~#!#q^5=S^0Oc3yZa@Gn&jy=l#?@mIXRs9PKf;*dGiYBKQ3=A%U`!tX?iszC$)J(DSEwChoSou?G9MA_Y+WNKWpMN5-5}43u;g`qc$;=3pi{edeb0~vSK_sKs5ZB_>L$z)(UMz)D^T|}&g0~m%cZ2Fn=)7n(>dEwE^xi#y2md7mPmrmcaNKl%>`Dui<!`(bnDlTw{Ts4~AgI!q<zcDFcDW?PndHH9F%uwb;*Fp&Mu4N*y|R#aDv81jSDf06e8&fo4rR6qKH=lTFs;`l*D=9U5lccr5?^>CKWOHI#-GE1SSngFCnKO|l$M^(M<lFIp<B!4XN0R(&(JOorBIenK<bAT7m<fl@^Mbw-3IwQm7kqnpN#o`Owh|9M|@&pwVb8dcfxL49Wv?v;h`;8I;3tDhnj>q6MwtR_zGEC%)!c~m0AP(YTaM{Dw1WN*t`{BuqH1uPey?Nje}ZytcOpZ>LS%g3l}7pJ+E^vvUU=*AUm04JW&$+6m!=Vybn@jTAZ{?mcjveUd1MH#MekN3J(kS<Zj-*sQqjf#^2@lZW?&-;ODLy2r1CCJ4cNIj>2x(EY08Kvf+f*yyE=~C_MB&+C+fX;cd$S>W^U%P`P=`+Y<DXxio6C>!Le}6p#V=95_I?CXgqCZZ|_l0cxv>h=FB$vk!hHP=CzAZ40W|a3^@^Ph(ekxpJjF77yHIZ{>>W(y9$l1M<Iy@3G&MSpp1<6;{_$t^%2qD{o;wvo()SRQRy|1FgD>e#t7Knl!H6e^mLxiz9LpK;<B};Y={I7b?h>eR?i^Id%z}PGjsp7%OyG-Ql~RQ2Q5gLzl@I{BZRGR~$kqFB#orvcYy-AkZy_U*f5lB=(Y`eW?Hl6fZ_@SoS}1m!#fSZ+K7Q<hC^3N|hd1ARlRee5xCS?XEW2-FyQt_Us<w2j=957wCM|{wfl14Cz_`2iqEZ9g`ONavkN=TSBLU;SmLC-I8t*(e@!ZO{s#{3lA|m5Yn)ay><}}YlRciH-Q<w6dsh8G|04eEl?xC&f2GkXPiAKywNL4V-PV1E7gIX>BLd+JaO|M<%VEwkJ8#v<cx$Jy}!1Y0E7d(Kw>rFH`+{r2tWkSKJqVG`j>jzL1#MootHZJxqu#4l*KG4fsW;~k!77A#Y)$Z2T(HM%6_7p?+Sog^vKZ3Hh)|v>nj#>v5b&<1<dE~`zkjdNLbjwyz@viv-&vKT~%z~<Qk^OC4z+h1eOhRqfQc{j+>QMW`}pGhb+=3655dkVG}S?#0xuAx77`u+2|jvD$(j6t%d)7yd+NX(M}v=?NZqutEP|CrEQC|-gtkTYMAz|Ico!UtR(Lv^%!Tdmc0CQwhoP8%aC0s)~&(G=hVB1P>jIXSmS^yNvgW-d-48>tv?nxxmSA>rPa9ZMf5gL7(+i%gztLPQ}5#(Exo1TG$9>K3lyh*tzJ=F-9XU>G?B+JA{^6D8SE1Hyo6{YL@5LLq<C*wum4^UzH2X{6qzX=rRW$LLKH2_eio%jVo9qMy>Zq`(e^DiMPN=z%AVZsn@GtbEPL%YDxk8Oil-4DV1H~ZH-<;JkKI<oe=r0?07=F>@cbdksBgfpTOb*4s{Fhk8L#Id8FOsxK`@E;(hx!v5yz?kfC1;a0Mt%0`V|#zhD8<#3ZAtWtEZEftZx|!mTwtn4@V&EAK|6wREM_lEu*pg5E_W@mQlFfGA1P-GHM?^BI8E$r@GKl58abOBVP<8N9_DLl!rgnGBWm4r`RFq$0$PQqFy4I)O3k`gOq)vUy5x@mDNF$jOOo0MsGdIhfmB&o|mkpR#3*H!6i^nxnyF#-oj}(9hA^bMm-BQ$-&8}Ke*iD<NqGSGd4Q{&HM}d$h2e$=|SQ6U%T+=o!wR0q#5(vY=0oXn$=L*&D@Njv_k@2P@Dcc0imIvF4f=zZz>+4nQm!s{n@(Z(M|2=78>8{<lC8Nyo7>gQt2sM?uJl5q?0??HUmUOTQ^?oRkUB9CC4tAign7W4UbcR{TM_A6BS;(Ko7V$W+3fX{ZHKOO?s*1%0dsT1ZHCreO{BgQf4AN1KuKkrB`zIhs3hb-J>co9<mfd*D3i1B!DC@qxj{(RVA)a232jH<W~`|Y_Q^Y8M|&48v|(zvoFUQhBTJ)3>ikscWpi{Q;cHvAQQYHH#2|KS3W?>;1IE6DsDZ2i)90-Z?u#w+_ig(AW5-4+QKIjuop&P9BiD@w@sOd4td%?>6Ar93CkyQzKpJ~{4>$wJ!f)da`hdkhdoo$yHK9g!ZW70Bx<pWb1N0T*j|naTOGt42C|do`XnK7FkMNpPEKqk-E3M608L|^nqbW^v~4}K+y!3wIahEQ7#k-DkCA)$`vATfPDUD@)L8UrN{xnDoo#Rr`;^!oUvv2@iAyoI1zGKCQao`9q9pA1Hb!Bl+J_BJZ=N`f^5O>K$N?AcnS#t#7<BTLz{7yeAz*O#&RW_9nlmM-SWhmaqc&gKDO^%hbO{rks#3~d!=9oo=~Yl0I}f;*2BbL3dy|T~dyFX7tk1r82FoM@v^+*P-cTDu0<@#3ca?Q0mGHZ&aF)$+S8oc_Jsxhe_|bE<p(lOdWm;n3S$ud}a!;c?)g|kM9rMO>AIbL<72KCE-2Goz+Z{TvM|*7l{7&L-#7KgZD@;OxN7@y<x*2;^Yb0vAJIaqstm}zhE3FW2P<AUVFIn~35+g<u1To)JUX6$sAYt5qFFy{JrHL{(<Lbu6KSbqfNWKGvy#Ti8aw$+%a&T5vVvJdX%Uc{NOQ6=;{IV1QneaL5`z<RXBIF@5gxW%;R}2h%0B8VP0GOVa0=%&IJ-A!#y&&pox&d`p!Er587hQ+rE)<!Cr$Mbn1_&t(%Vkmxoli7fB2EFMP6cYp<kTtEPEa-;32L2=1#PWKJne}T7%(2EHVGFNCxx5>Lx)J?xC2OWEE)}r2<6NIC4t&dG=Zr=YS%_aPM~2U<4$cX1mDbTSyHKcePaL1W7ItDY}Vg*&BW|5wCF}MM4II~P!t6`5k=-9_<&ehiPQwbAyFwMmS@iGea6pZ-&M_1{O)GEp7BQf9qArEx=Zlv_rB^L^E*JN6J4l<2ZRO(Y%SvwDX3*Wy1QICpCxlt4C6(%iW2kfvc-<szxK8JaC1{q{y*G&4BO}5{KhrDxQXxXzj+Z56Sj=f$7p)7)^6Qi%NN_-b<WnDRyPgmV$7DLZvExGjL4QQO-;Y0x_P-W+`iA7s*GU_Tlg$dyLIA`-T$6*YUlVyliB6GxKe6wUR`?FpW3P1DxvGQq?zn|shF8oJ5$E~6ZdlLWXo*gTYJ~Erfpt+R`uMas6l3pbAEbf&csGH|D3HXh_S3B`Wtg1DF~BL02CINi-aPXFdF1ImLriL_XQQSD2r#KyZwTnsrJAY?yxFg#o)jLPTSy_h1!@g&|Zdywrj-IfS!lmn@lg#%@*1!*O3po_Aaud)^|luph^{=ALQ&i@AQH64NiXkOrjg|=_oWP@6LbdcEakDOD0JO;VfJ!-j60tUw9oMR0c|0?)pLcqlwgtwhoM|3VM##ufQMBH3BdieH;=Pc4AA~yJu8&H(+YZOZU)Rwvz}gCcMA=qF4c=20d(6C_2M|0o|BBGYLsg)(<_7dGe6I{25cerh^{eELu-W0n~!FedUkUzKD#@=+i89Eop?m7jF2RbYtBs2k-Moby0f>itkYrtR0|A*5q1S5*mqxUZwk@xLqbi^S^^|4YZX8x%dH=VAHnVfTV*@r%cl!I8_N(rWgTm=50Q73V*IG_jZD>gspDI2)&JXwp>?5K+w)V7b7GID7OHqrSLt>Ywb{s*&-)e6wLwOy|TWedYljN{+Tzxf~0XmxhaA-N|t6<4)vQ9Po2m|j(*;2+`W{vK(wbQxwtRW|2FxAy)sh7!QyB0Q}O`l(SdK^zQNE%ddXZ!{GMjTsu80WP11^a8!1PBP<O0LQJTH?87yiX_5&N6<d;}4zD9pq#Ml#NXFDO5%uPrQMqSx(iqn{@jS{d;ihOd-2WWM13K7wnP@f{~-n=At<f;V^S+n{yy<%bilVNKzqwf?RY=VcnXobb~+*5$SdT5dYs|_8=rL73AxmaTKWJCZZqaMVkyQ8UyGuv{%sn6_2ocTBml=#ZL{chCruSlWNWgQr*tsAQ%3y#XAhmR!ob&)6$q^N@^WO1Bg3xyETc1|@(RsSyru((QnV%8k^ysPIW=!A?}C{m(4w%kJ+mj?~s&nkmyfo4%Ho-jku-WOqn8Ts=wCC2R<%k@OxRGZ(x{@xaRg<#?-pC;8}Kd~P)mwO?EgE&PafgQWXZqmSvuau7C$zKq53F(#|n;RrkZm-vGBO_Hm!7Mj&^I$GCq-)*~ahN#@OCEpDSeO7f!y^t?dS=&;y?V6ibnoI{v+87aByR!^Owfat>`rn=nY@B@W}GqWAuV6lg3qt%$MG62ui@l)D-y<b^eLC)Wb0}&AjGZMxJVI3QyH@=t{&?`M;a>trL_dFr@B*diO~3Kx~WL_7c{eiIox<wi(jW4jt%=TOBm&ctX9Sm^R%)~ABM9HO#B~;1SkLkmX=^>U;pIw2Bu<fWnouNf&>t)F!rh<|JrZPU3t_{pWYHw>czl#C^=?N+t&^46H&E8alUtBVVk8Fp=nk=<v8VMa_Y#`w?qYU0}-LSd@+>Sz6p7wwVPzu7@e8nLzdOK$VRqOaaA5(+FGNmf0E*)o-Wta2jcv5gT?>Ynf~c27{!~*NCN!A7p%NCo~l`ijdKE`Uo_%&noQ-;V^hw(=B9QptxfSnMwp5ASDnls_s*Au9)D#^c(>dp&#rN$6c;yBJrNd~_3i7^Xl8Tn%TddiTTs~4k6Iuu6s@ku<0aKhC<?AM9k=1oZM-!fVFDe`0>FU^6^t64*@T$|!Xdz@J9(v6!dZy6&8rKyRIN_|pUitiG4iY%?)m<s_#C6pO%9tGvjSXawRwnRefK*qI5KR@DdEosRuAUH{$HAmK~Xf)4Nw)vkOqt_bf`t>y5%Qr$z~{nVoFW!0UQ_RMarp%KiK$W`y<^xh(wMGh{qofNN(uLu4k^V89T8d0d&P=i5Yt2FfmZxvh-88oFuieH0W=d?^Yf8rakVT6%u5Dq8uzcBIOjWpt;*@6+Gat!W%;ELKzAbcPNgmIK(j^AM{9wmI^){uo?yQ_OPrh50ml7;0C``7_rkbQdhh+q6u=$!p=;9x~8ny82I@2U7@PAl?NN0?$&d8ATZHk$L0Oeu_us(PP$fA{Hp{<%t%E=UpBxaGHS=Ua?K!9cq8a?Sop$iKS9)G10HELLY*6pr==R}#_{jsJ<Z9D-Xs6>XpLBHXrCZd6pJ+ck>2w2XDv4n?!Ew8$<_}wN_}9yNvMXzc{XR+2y$mBb4in)QLdtSBrXvh#bV5YuOeu#qu4mI5=vN`HU)V{Z__|?R)nfBjLTPh`+16ocQi#U{Pv0~;!73v`{o5lW#vA}PLOKo|JfX6ww-^Cg;5A9Ai9#dzm1fK4C$lNIxhJjcnd~Qj*`*E09AK%Cb=-+=?Etuz&hDT17XokbCbPxLLmHktoz~?mGGMFbeR`Y%_|)cVpKW6dV?V-Etu;?4uPDgKfH!0-nfF)u=>(^gXd>L=z|nY&-rep#;?Ot>kV=sH?)c?Y~^cRO(;<0e9;8N62pjAP88hZFN!^YEps@8=rdYRj9!izrXbj#1vQPbxCc4jKY@0K<u<PJ=@dS<o2oWw#BD=Jr_m@;@5ML+<P+TqUpk*>_WQ-3ambXlxVQb`Vc+?N<y)?7ZL0_N5{IopTE+Jo-F79~Mg1U`Wi59Am7^i&e2R5!_<<gUTh5WU6_h6u*1T-Aiw*j=%1&R5QRNkTJ?o38Or&-}&>?}t1l4m=X>Vb4u0_|a{y7W9a`U)rFYMulp!#ANAch!YxiT{cFQnJf7h0|O7qkCyz{bH?t7xwmwz>D$?Nx8Zfh(4TgQOZzrWWO#>ol($TF@U*?l#EnY~4N@BD9Xb)Fobq(#t$00QhGjrgunLY$MRuEpv(Wql|4^sR4iU0A5Qylx^kKGVblz-(nd9o>;<PCKZ5P`y-KMiDa+yTr?bKTcG%W)|ji3+tCuRxaL?R+83VoDyBpKuypniL+Va?X}KWcoRxRkJ~x`ccEtncx2FHK*?e<8L0oLqIK#E<!qg2Mn{gR97HebVo2NE8p@)awYAFywM>Scd$u=c}CSle+r(XtZXSO6p#0e=K+<(wY@3F40mXOz@Wa>*r=#A5e>pU%~tS}Sy()Mz4A}Uepf+M3K;8>OA1zVG<c8RA!oFG<qUgJXy;;5oS(8XXY;$v3B-d0GA@2|o{D^1j_O4{&y8~`wC0^sFs(Dt2iQM;3OiycPmXGxTWrPD6?R+6N?IrOG}jEyeuUZO=ShVSWzlRJ>hQTAaA3Cp+Pud)8I$O+L>jY%zINW-m`Wre<g!FDk@t+cA2>165`pT#}%u%2?igwcc{@V-Q=vhr|@dsQIt8j`>_Bd6JdZ1Cr%>~6=3<Ig{m!kR;SEi>jDQ3h|vLWO|4b`>F}f?-CNioNm}3$CB=-#AvWLWm>tqF*Dr3X}MhILT-pR+pGL;9XfKEhw7}eL5Kb%NW;m;@*^QjKl4Vmoj&6%J8$d_M}n)2t%4?x|1sQfMI3mY6Xz!1o&%mAS|(-f^aPg3Arvz%-{rl4q!tjYClAD0~LSyy62hRM){uI($+b#SLxxrUC1u&V{Ir?7A6xe%wey3>=O?r_g=rU$^E8&Ji3HqF|e`5ieD9J7(hq(sPh-7hIM07a=&V`FWBv3vhZiW7UlGmjNhpo@^7p=E@aU$JA>Dko)p^J4b3JDwTGF{CKZyp(s?w4N9(=N3(h4)CUCW)knzw5_y{8`zs&=Fi9ns%g~^$ILm=jcHZ~a$ghb28Yp;;R>1kxoU_HPYjrChdlW*BNX<(w!xA?s<1UmSm)xk}!Sv^Iv-d*wW;vJW!1aUUE8K-b>o(6~YZ4z80*{wH68I^3}$P`k1xr)%lm+e!3T!JSAnPp<Mkr|a6s_(;6NGA0R!eN@I_K;kZ5`R6)3(5N{G@il>uAQ4-lz4=nAtA4KPgGeIA}S=XzRL{;gR6I1m5fO>u?(w&rrJ}tFAKh4bK~rW_)7}oM7z-n?kLrdWWz_BrOLLsZ+4$l=4-u96C4m9>kdc9|JQ^|6lOD;y!9^-M>4m*&%>>OX*_5@PllLPhrS5o%Ac}jV}U|bS^x@dy#PH^Abrpj+WMVeqTjg}8W061vzr2wugbbuAxPtjQxFSuQ^uorm>xaio_c0pXZ;g~O5GF=`qf;!g55}~7um5CMq0$rW;iaXXz_NgTD^DEKw(tqK8*^t#ex=Zf9<<ph8aaoTPdt<`mAP$q4}E0RxX|Qeu=%dnzp^Xa~|Eh%#x_-PpOO+l@_9%So4RyJdZhDm_YE(N8{0;Fwg&rO1~MO7PSX%8wG>HDR@=-P;J3NBlRb7{j$q$r0?uWeB?xWM4kTiAB=y`8fI3ysdYZ#L95v-K>a1H$dpKN>6gv;<20BlA27W<#G`sqht!8J1*|GG%PmqV6r*z}V>SJC&E*#eum)0^-AA6xoeR}Pc)+4w+c?U4GnidNg)^Bf{K1|b063wG2naDN*@$4tIw|}L2U-*fSn0CIEnvH&wSz<_83;@sz2)v|LyNV`-3&2$`(&K50A_7Ok4_B_OH6w2-Nq_mAG4wXvirR>`3jooC<|S5<tGoRe_bCYyYAf?Pd4>LqaNn(wX6z_#4N|oeAD15>{Kumly4(crRC`=_7L*x>uxMEV=7Q=Yw!zUl@0r}ybassuqN1=hgK)+hRYPd-5q$rvt`MkGOV{ICQ0Zas!D4KN4}_Z$ZT_JXk+B-nG4DBA|_(>qx*b(&?ecsxcDd*`gMKZkY~0#W{j&+O~7U=vDyxDgbD9ZtlI|JUEe`=_Hoh2D^t+2Y0Pu`py!qgbq{F%1Uh2driCH93TeP3z;5pcvPUZ03MNy%ZpgdwB4RS1ICCcT#YdBK#a)*#N&sx5@ZS$XUwFoV?VD_)!*bx{B+uL78<BMt0YYCYG62^dFxeuR5%4FZ02?kQ^#By-BzO+zt0eGmB#Ld^s6a=d&v>$&mDHeH^yaa>4mnd?iI95?KzXDC7%1&=oJW|f+p=Dhc^^6DU>6BZl2={}FA1{OElvJH7DxlFBZEmhZd2pW7K>g{SZ|m~HUX0-LsvhJOX<Cx3i=AVZ4M-0tvj+vwdov;6&AOSiw4mLf;ff4EYvi4K&rNbY$P14SWSCJu33MOE$b><mp4PH$g5GwDz!H#HjJSk>n@^oFhzN20BE-P;bKxKW8Wx$V?e9bq~(<yPt>T#6l1mFE*>PlP?4$Ey6_Zy?e6uSRr-oLiIg~(VKz#uc^{7is+?R^z|X_z86wl@Bep1u9bAzl<skq`5{0C?wya+edC0KFu*A)g+TVlOs{&bwTFF_ZY|S9oCsE*oe)0KP74C1b`cBTwW;s0QvM>P(7$-wEoh62s^irPmPIAJxF02#29iGtgFRo%Ue?<{Bpo7}TPL)XKfy7XlOz-iVE)LW09bj^~`QpM$q%t;*HUAVp?^Cf-Q{z@yPzPK)0|{fw;b32pw=~P9d6V4UHY!+sDt>Gg>;>ZpWH2}7?=4WgQYU*zGbI{0xp0Nbxs8-do^|*Rrn+1)Q<gY42p3ASM{q>@j#*@@IZJ+AI4wj*@AI>82;LT-PNufrBAYUTx&kVG1-3%y;-G{HFj{qJ-H$gEPaj_eIDju>TceE2&8F<&6IxCh9RSq|_Qlj}=YjORJEfg@bFCSe&ElSysAH22wS(B~%7Ank3qA|}VQ@Z-Pk<jI1@w|P52Dc2x#O+&hXHT3mUmtj0(IA`btiQ-L1}!>0_#ZHLC-9FQjcQ(Zi^G~W(jMA9&=qS7@$yV`{sxq*x4R7zm^d@MlOqMV$Xh?g6E-ntH`krcGk7ael<hX1qQHWwcqAQsxj^S8d#nS_D$!>Q}vR?ZP5o{*V5c#YZf-@S4Y)lB`KW7P`qf}k<nIn*D2XW{<rg8q*4AfZPSl@E5u-(Lt7;m!|KYV{{QNzk)0b8VI|7Q22q-@qB@q8Qek6@nmWICt|&af6KXD;zSLtfoqsvj^w*g&FgoJFb%nP+et4=9Luaw3w{f;x-=}-R47%TF90vTxe{#6wb3YCOulf_*+D0MhaFZpA*39jV&|C))t+L*!qR}};pqn!c;(Ixi@NS1!kh0QxViiH*pUaBl7Z0RARg|-DU2;BOL|LSHS^NnSNuL7JO?eCpk}<N5pkPssC&nnF8)E9qX5&v12AyvM%3rWb25l1{+K9dB`2!|-u@)x->W?&Gs}1wIthLQ{iwE!lQw=l>2BSD${;(w~<MGmVHQv|zi8Ts8K#AMcMhEx4-v%sB+3@~CbvQrgQb%w|6sdhxXv~phN7;jdR41Cje#5y!wxYzs{CUP4IgJ_sA_kjo4rlp|6}rpAqyrVpUdeT=jYug4yaw6>_Ylt(6Wr8Dko`WV!zRr1Lx?)>$%qhahAE`@n-fgtxjyZ?>er_6AH2<3{{mVXeIjW;0O#;pN|~L~9ub%-*Xci$Md6HOZqL-&S-z4W9bH&5(Yw1yxIiM<_B`mxX80ipahbB-A=lo7o_Lev_A?^Y?G5;f4f;ld7Nkt8^pEA3jCE8E)riYJji+rZXV{r!Yk1}G5=bdg<L^dIE}Hg|q{Qcg-s^!|9bCnQTjG7Nm<azIHa?jwehG+UmPbwEq8L6bLtg*zbuHXC#G;nGhNFX^_ZaG)O1F7Q7{sDOr|8nmuK>p?C0oDC&EhOApF}Zru&qE{gR-(agVhHMm1|)c1n6QFD3HDlmhBC5?)wP<)|3}C4T*^mbMBn<D?bikj6``cOcyl-f>$nM5KMS;tCe77P@=qpcScJm11${2nIFJk><L@r3(Vv9wJV(`s?B4^=JAo)tzb2cO9J+A3D)uW^y<i_<V%FITdUTMk})x5Wv*TXM54H|^2-H8;9?%;jb7$oEIHWH)~Q4uza(HcdrTho{>8-Mk|vm$ApnIH=3U4sFKh2Isto3w#KTruGoH<3SR16pD^A*4p`iuWztP*@&Yiyj(u!3}SBD78u2e2)&tHvZU$3d+YcXlk5(GETml82$4v(N5etIVN7f+F!pN-|(NAy)Fk`aqsvi4OyVP5d5LfNN8`!I!Vx2}G)0r+2q42Z<)Yk$K)G&Q;ja|m8s2$93S?)<oLhmtV}X)sS#eNA$%MIK|?6aurWpfzB{a<(`=a}rr<=(HtU%8n9v=uJJT6P3_3i51=iYeL+m8Vcmh=oLOR5sdbh$~_zp6QC`gv%`^}<NclS{uT~0ah2-CF&Anr=&`2q`SU{C{J|;9Lg*BS_`fuJiPZtm+kYs1`)M-?mQwC%*qh-Os%86MDX6B-oqA#8iaVzSCv|aejxRqE-yj%xed=GQP=eK*F$4Yk*x*Y-39Jr#u38TX!lI`IVUu^fAjhC*WoVJ0qUb#7xmro2z?s!HdRLM}vHhazIaK)?*X2<R;J`#rL`z#WY2iPD<^?si0G7Xq9Z*e@Hc$zmGyi{=Kt`t_T9;h8X=e#qS7OC1TWfy+cmQ+&UohXmfT4jhVj9&|uFBkZS43A)C1DdYr=Uu4E8K#G+2<7(Tc`M6SkX<_pI9b_iz=p7m`r28*GH}tD|!PW#te11!ePNTRtJw~Y>sNDduPsQ<l5|D(XI3Q6_HF$iy)4uye%oN)Yo(Cpt;_dh+$*ZQ6D{)sLfMP>)$HI9x*<S9ipL^%iiGJ*=uO_H-1sByG=)N&@#3QeU41eOi(D>6nnnmLm8}gIQ;NSPd;^77Bn|9)Em|?l6-CT2F;=!9fK~sB1^~aOtd1;bT~5QU*Sy&hdgar>D{K%rYR}BTUlZ9^nS}9Z$+NY0s%BjVO2GBq1HtdGpBYR^AxAsH)G=Ij`pdeo}X#YXK}oib^Ug?$|#A<kiCkfy+x8yDq$n<^*3WhHp`Q(=XJ6oPe+7xukd87Kdqc{hExgTv2K`nL}iH6u-+&UUnKsFT&*)J=0%9&=V;YQ**2}%Bj2q<^h_lWA~;YO5+pD<6aoe)@bGA{5aGeXLI43E1Hwo^Kps3;aJM3l5@1-s0SXoh7(ig)Kp||=Ih-H}5;Ijtr}@n);utU(LxV@pGCmC|QC~HRc5&ZVm9V(!g(yOSdKvmu&rvmaHJ!*5CcTSYCN09L(PWA~EJ%YG{lrB{UsbFcLTbXYns%&|DlIZ}H}aUB!g`3Zs8kki(*X$t0As=c3<@6#qp_f57_<f%%mdUw%1{SP!p1?RaNraW2mnJc01yBO01Ob37(xONLNU<YApjYem;daR`T`azo(pLOaBKl@+n$8nfR8GWzDX@(x;wTc5Ye41XM_57^xGG;ds)J?<u|$<<92DC3PHLDvRfruHLP%>K~#qX`rs2j09ZBqUQyF_8#}{*&10_C?)!&&JkJipekEScBk0F~bYI@NksaMvFINVb?yDVEx_p|mYoQ94Fy)khj^tDc=2Jx2#QPH}FbLfCZ^l-LvQ|&BV#uEeTd|O@l~MfR(bgT{F`$FvV(CRyTB{$+`Eg(z<n$;ghYJa-T&d|S!rq<V);**=4s&~{D(e|io7|ykA>dKVNzg(iP@aO66<5A}ZxJnosr|@ilf2Q7ZmjQdqraV*mK>B;nZj!<H9^1Bj2FW}^A5MCVMNA<xdkoC56t9wU8)TVEI#bmqlSuI_!Po!>0QJoMs2pQZx_}9yR!1u-@LxT1i~WnU6Tm|>!IRz+F=9-?UbmWj1fs5Pc?mqvA#1Icd{*K;Zyy7fbQnC6%<`loOXLCtq{z+O#(z=K&4b>@dp2mqCqc711La5e&-AZ$>nSVUHB{qh85e{%N^t0w%1v%m1IQzZzpZCS0lbPwNnf%97KY`n4n0wJQJE%KOW}O3g(+SGyES<E7-w&#I%e{PA66XLV(wYkJVtoYj<;snJUk*Vas`sgL7nX+1i#vzl<%9qLXE++fp}5+B8y;5mi{<mIDmM8ksZN<EEqyHqhj-_^e@gQC#PJ72#18G_+;c<dL4{yLaXop=M^2Gt_c}2+eH5zpRRw*ZzG%;gbyVn^oogZj~hs8Y3JP-7C!!!YW=3H=^9i?=xREQfN>O1o}aU&)|_4u{*vpY+`c%fQsER`(Zbs((EE9KgxnC$BBE-(*<*@lKftRv=)NN11((pov>NRF@6ezBa)g~fs;L@rchGjHUA&tnmUCaHkW6d(I`>MfIA;qWC`+FsM{6QeJjVpr4f!XiqsLjQjVIcQV^70>GUPAS5k-LeK#yYzm=O{BddGirkDBCSy*Z|Z2})!^SENSiCe4d<SkXZ4qZ7-8fKCPW>Qhou1s^NbxpS!9V8RfXj|Rm9>!PaSMFQV-pH_mUV@jQ1I4Ng3Pqy#lp4sA4(ov^SWG+EydJhW%7el2wk*xSCVFto7T9ad1zwI;TDmzmS$CX+m`!wxiF<sWbZ&6w_*$kO%EV;h93Sr@(hOjgH!Az_oyl%SXqeDwt7zkYctg^qH_Xkt6tAnoLb<B>D~uKhw&M&7S>pi0!heeNaFliO$C;+e1b{e?KKD>?qR%OV0WejM+mY#jLn#4R8?a3JVwa4p4D9btLMr_s{?cK@AQA{tQ(!q-PZ%9i(bcLG8?({DwrW#vxGxj|#5gl9NO^rUR(Rk4do0OXrV?*>vW1*h3c`wH$7QENVWH#5+8GP4(Vw%6Ok8D?Wes`dcBz4;P07OU%BNQOZ`KVY;G4cX+7FZ7LU^#rXMdFsd~{R@jVLwPFxKRi9qzRgHwpI2w0I1QD!j6lxlS@3O!Ud^HBT7JlC0I^mQU`15)q|CDL@bbC`6nLb|jE6=!E2o(FcaMl!|^c7%>)%`H_gTQu-MB{ij&MveY>X!6C5mRZrSa{mX9g0#LIsxA0$65pWGL>=TA5vclk?9_fX7wa7P~v?o7sXT~A*LPVPkBMR<>{mC14?3F$kOm(wd*?cMf2wqe*0Pk7~HvY>TKh_H^P9y-4;AN(3G-U7D#ufL?lt)4n64cIip5z%bedzoj`}FYWiI+wrUSOm|v>YN%O}Q|iw=NvhA8ix~c&tI{Qc$G~Y4Vb(9+@0Rm*E72D1j&i%ec`HmK#a(jy+Nh<wZgi*;ar;l(+*lLllkQk$Sz^rv|3U$+h}d0U*+A^g50>?<)2e92s@=<pMGi19qi*>}IfKJdB!fYgKKc7kASyAZ&ewpwCCd)8ULonH+)JI%JcdJwrEa8B9aunHjm7mnQD+gqV*n|Bg5Nk||BXG)}(5nQRdI`g4%Yz{~9U0t{zS=2B1DC)~w5eUn72<7eNY1F$bD4R^(9vU-Ld-p_LDD^Q5>@oGk?K!KY2E9=ZX+QhCxJe2A|ak$;vYFP%e0U{^GByTA6(_m(wQR;bvufzS~h(}weXIHxEHlDCAyW{;xH9YklC6MKxAf<vdYmAZ>0q(-!o#|J@K6?r$E9|e7g$&iFZfdXO3>FB*&}WI`(ET56ZsL2oc1^dP^+vcj;{{yRB5C3aJd#Jp_`_58?QvXwm2_2p+*t^*+gQ!L&7vh5RToMAHjU{l;i38%h%q2pkt@8}!<^RWB7|9Zk|n)eW2{pcvWhlrg6JL2@7$&vG&upwka=!*Q=wf&C+mFfPpc5m7aiV6f0XSA&nh~tP$!FdOZqG}Ad|g*63v~(m6$zCAeh~RoA7;Mc?R|BduTmb-lP%j-`PM?J~t3K8e6c{MA3{858~6gFU^J{n`>R$OX*u%bJ)zZo6f$N<XG8##*9k(s4ao7d&RXaQ*=5XkMkOEltF@VP$W!~)oJtZesz9;6a6mE1}&OFiDPHf7KMWPKO2Q4%hRIW#^KEzQW-OhASUa5{ob}y*u9DOny+LwNJg4uZm=<Y)iat3Tt20gX=r(#xDVbMea1w+A_*N!q)J+_3M;WwX{eRC#tFz}#9|}XUG|Mgel)?99)(TG_cpPRe}03|v+KNHD8N1wK?aeIE6`Jv+h#`oZMO$pyN~qCF6JQbIfTR0(XVTr3+e1jMGdu$;AJffwSODi99LdKSYeIS|1(aA6_kRl?+}8^?94ED`|W94K-a&`fU=+P)`jso0S1DUNy7b)TLQl(uq?7<g2P$(iHh0>h-F0%O)g<5qO_LgBA|1VY{FNn&LI8CV52FtJv3EfZxYP{PVzXRLTsI}C)=#j%>S<NG}l?si$o7-h-$h!F9YgFZ%xf06pJ&=`q(Nlnb2hfmy%%?>mu1WorUWNNikMY?^Qv^7HT%Fj`TEV&O}wHP%w~@=DgE1dg#`M<}a2!U1rJma*r>BlL<3fC1{@7Q`Kf-Xzy*;5@CG_YmQ?#ZBS?o0w`jY?kRzrlG;2GKHa!G3pnZHGdE5p_g!Baa{QZdypq-Qe8#m#=DW(A3%VHyx2O@Ko1@whlfg;i9`Tl}S@C#Sl?O_bj8?R~2l8b=(e#xR2AxRIv2TFqZqMDkZ%uDQJ444ap)O1Ck$_D8IanDU5a#ZGzpKCC_(k|!zzy20DPH!9#Vz&KRSJ#7(e7^37Q$SzKwDs4j)G4Nho}N0c51uN$#;*~k7KijP6i|2u17g2{(j9R!n_%tWpNR-2#w&-fBzEPl;#fVvYse=-F^t9lD0&$e*zPCpv;9&>^F}0Rp7^~#A}0M1rXI#N3X{_eO>}Lr||~-A;g+oAegQ)Z5fE9)le6BI}e=_B$w*NmQG5Q)B&&-gxnu8=`BljOVw&z+IC|(3t?HRNzZE`+vzpAHFRjKO=2ETMND9afT?w)lssbihjk1(!Xu_=kxxr9j0r+pkp99)^nr+(gRGT<UTE<Q*a(N<FZqHxzLs~O0Egz?hMZhk5+JmvEp|U+!4|KSA*3E_L%RX{)#a`WU?YdL=yZAg{x~5$aw><vv@L;Dc@{GIqVAfWdIGSPbEmmyAQc#-b(T8`b)B^O&n8v~ACW#U*a5QhU1*c(o2zEz9dI^1T$eKdn}T*(Cmxho*x@eTMHN$U{%Y&p1->}Z11>Ii(QMkEOEH~#Ya-?UoBL5l@4mmwTj0bq-=6KRMkW5X?~sGJtoNobZ<VL7a2+piYyb{%-r3>fn^(RVOP2c{&HI<ev#KEi@JJ2$L;VBB%76n<iR+l+1V0!)5G0jfS=ZSlXXlRi>rpUpLsLO=cGYqVOKO$78W4Xhmef{4DFzo>oi2w(ID7$PN@qgPoE!}Yn%@W_nEa%fz^&ufqEL>T)AOmTQhq5G>U~dyKhv`GMPBA=Y0AroyAXM-lbxWg$T2FKE7td&632N={5{+!tNpFyxjUMrMXZp~Zeiqvr~~d;ythLjr_>Wwy5D-!<f))ZvM3<6sRrQCWgRkl1B_vs$sGz{4^e4A>Q(`Ndf;C}GRmX12jy-Uq5tw~<NoM4NUc=&9wdv9{ewy}AAX&1Q1U8(zB~D7+>*#<K^O*AsR!c0V|%KYh-_wb5tp18azqdEWE0XL!7SM%CYFF%fK#hzeeA;L*P8S`;uI1sc4bJJnsW=egCTn-<MC3UyUxR-rwv<zo14&qr^v)V3ZB75vh5vLWnmtzV+RpGA%mMc;idJ^?&B3w!MD|wwGXn?-3%syKXVJHpI83Q|E9JCFnj67$*IZIeH=d(R|20-MU4_PYI{n>k17u}Xc!BO1j{5XM&H_cobox}*HDI;*t5pypGMq>JNhRKkS&^K%@&jnbU}%wKjr03_H9@{H9n9&8#%&q$%BWHf%8UOdSH@`2}67rGO&(H6vRp*`C-N`ZBquucgDU5t^lCF&!n!cTAhnu5H}o7`lQym=1skMUb$Vsc-txx(k;VHC)2WT;6}+-9+G-Zu8}%^6ygJ`&l@dy!I$F#g<1#YWn(9l&oc2k4jV?`EnCp)@gTqsP0{n_`i{Dmu6pDNVN48>z}C%Vs89jPVWUDziPQcn+R$FpVS94dBE=##z&=fowt_yk<PX&woF;&G=ued_L_6boQy}?o%mxA%D{7H~Dp?Yz+fqovRUdI`#{-{TYWT;4Z?Of*s$ZtHt`YUBJMB*gTBTWt5&6Y>xK%z6h~%x60ybf5yr3qeGp<P*lz7)NQ%2cMZCm*jr@zrMTw1^|=1%d({UUt~X7TCcl47U`e`_hp!EL~yI`$L6#OAaD>87D~;N?^vIB4ykPlmFh%afo+OvEM0P#I2y)I)rSHq~**>dt8$1kF*^-h0Gfw|t9inN+NpTF|c2S8@rsb6!CffG6dXw4=7E5J6PcphlzucdQX@XcP>|Rh^SU<kVl_<EZRCWr1|<Tx$TmRK<I?TZ>2-gy_W<%}w4s+JM)o-O|fLkq-R2VfAXELY!oNycX1H0+<?g-Dkq7n5x@%hLD=I5-0$rXXHv?!6x#Al2ogXbTu=XtZWL9x-iAT@_U2F67gAJc@7akE~b6@`~WXz4-#zNVr4bTjkxOw42oG&Dv8CuF{W#mswNh6$y&S2&>XZnu`hX4Xs$2QF;py;Y#64VL?ujEC(cKPfohj8pFTNrJ5!#PraQ+1xi4JT0dQsEH!dVf9x>8j2{+s+^9AL6n~ujhhQv9V_h+&X7%;69uxu}bV93!ZT=j{qNJ$xAW&K)UUMUAE!Ok+DfgM}+0LpNel?Q964goe!Pht#k=9T2)bge)?1Aam1lLRG`0xj3Bm4{_BDg;Xq)`%BO8Pg?X#zHhbfHPk6R?N25KFV}x3V<VsjZY7{u&1p~=g>#sH+w+f7FRkI@amrA1~}e_nz{)I?{`5wuPAd9gWeInA$;$X_9h8F7d}ZORVD;uVlAT3_h|T0m%L_wWw-fV-STJQ`DrGB*es;B3LF_|-ghQ$vfU;^lwp*|Zsrij!zey>nUX`f#cP^Ng9;3>G=ExkU_6sJqj&mj(D)dv?g^MUBWznN=LpJAVrMLK+S7A~uFtH&)uEu-71Hr%B850v1mtY|D*%GOxt>B?;p9rP0Coo%jUHc*hx)qebX*wcEFDKloKjN+_wR1ssO}y-J~{cl{Yc;7>w3DWW42ehzgz1WF)ExK8whs|i#>g#v^4-ik`B~WV?)wdupT+V=H$?Y5?iwXH0z+7d9&Th5pMnd`<iVbz`(0~Z(;fE7@QY3m?PJs`Qed;#}d7}OrHsr7U7qmh;QSM!6+(Ss<A~hy>|=ig^^AnaV@mX2o)Jy&GX=ejT2sQS5(b!cHBA?mf_TJblpRV<w#4CkjT2k^$a{irE2JcXQ*Da<1?5{z+Z|c0Z)R-v~Q&z?+!~lHveE5JD}S@e;IFWy~$8AMDXNlPIA75F)Vw_8zL5c*Zjq`j7lP5ebJn(Q;UGz`W6saBuDS3(Gxjuiv0CjU!92TyhKU~a_uVlD;wzSD-oOy9~x(Z$CqhML^4D|aAxHhnyKy)Ro;9K)v&HW>9ceMUSPYgwl%q^M`f(wVfBKeP;QnzBgO>BBn;oL*ApmXHSe5qOTNhmZ}GQC0uIc>4ZZAu=I4c8@Q4sj%H&CsZWJjk{*Vm@PGX~iXu#Qzsh{39{fM_Z(%nnxG%|Ec6&_Y~mlLe$kx$)x*a;qN$*AsQE;@HL2PDc`(-1AJrtu52m9Bh!*${^PAzrq}T-_)p9s8wX4*NXhz!wb(u(4@6ke&3-thKL4*f%dK02)gQyx>w6ZWTsE43bKvkD{m4>~?fb?C=Qp6a9>H9q`1ovKbTd*51dxxk4qrrg{SaE)Cplnob;7*@r$zyXs=k$geb<yg4<ZVFyM%H&p0EXc{>~2Ph}H$v&%__eqR)HX>RUvCx{{wAR>)((9gM@XY85spqv+Gto5ea?ULfa{T7$=s|Fz_mT;8+s&VLJdljyqy6KYs3=N}lZCv3$Ym@o84g*}F^phea&ZqkhN)q?d1J*KXh<pE@)f8Y^q}>x?N!ruv7?tTr`i_<q8m^giJZyEilb8LTbV^jQHHW+C<{jvJO*=yF9OiQ9$Rb(bkUFshAq5R(_|a@Pg}n_h5oRGQJPQ+(X}}<Q}*~!V}^wGAcm^!Y_a<bmbK7A7pq>kc6SW`",564063),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
for _,q in ipairs({{"Airport",20230},{"Copter",47618},{"Guards",16821},{"Convoy",11461},{"Atlas",25206},{"Heist",44655},{"Showroom",20155},{"Yard",14136},{"Market",33938},{"Gang",35085},{"Perks",14578},{"Aurora",9288},{"Winter",15044},{"Armour",7314},{"Liberty",24394},{"Story",19570},{"Motors",24388},{"Region",57655},{"Dynamics",27658},{"Geometry",153757},{"Coachwork",28461},{"CoachMesh",16032},{"Peds",52607},{"Venues",15809},{"Midtown",100057},{"Shell",10074},{"Wreck",5982},{"Scenery",12130},{"Traffic",89424},{"Mix",24144},{"Display",29414},{"Force",31563},{"Cops",25333},{"Teller",19676},{"Life",49895},{"Hustle",20460},{"Shine",7097},{"Villa",38090},{"Estate",114361},{"Radio",14955},{"Guns",39183},{"Boom",14919},{"Lamps",6068},{"Roll",6068},{"Posts",3230},{"Dents",13927},{"Lock",13270},{"Ride",23753},{"Boutique",45994},{"Arms",92446},{"Skies",16482},{"Motion",13684},{"Photo",22362},{"Opening",3838},{"Moments",5081},{"Water",5644},{"Prompts",10854},{"Radar",10349},{"CabinData",56663},{"Cabin",46513},{"Chase",50296},{"Rivals",3109},{"Career",67473},{"Phone",67502},{"Rise",10341},{"Works",39145},{"Auction",20758},{"RoomsData",44402},{"Rooms",3190}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=all:sub(at,at+q[2]-1) at+=q[2] m.Parent=box MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
